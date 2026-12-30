{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ADAC - compilateur Ada pour OS/2, Windows et DOS.
}

{
  ADAC - compilateur Ada en un seul fichier pour OS2-Zero
  =========================================================

  ADAC lit des sources Ada (.ADB, .ADS, .ADA) et ecrit lui-meme un
  executable, sans assembleur ni editeur de liens :

    ADAC [options] fichier.adb [autres.adb/.ads ...]

    /T:OS2        executable LX 32 bits (OS/2 2.x et suivants, OS2-Zero),
                  n'important que DOSCALLS.DLL (par ordinal) - par defaut
    /T:WIN        executable PE 32 bits console (Windows, OS2-Zero), qui
                  importe KERNEL32.DLL
    /T:DOS        executable MZ 16 bits (8086) pour MS-DOS (et la machine
                  virtuelle DOS d'OS2-Zero)
    /O:fichier    nom de l'executable (defaut : nom du premier source)
    /I:rep        repertoire des unites citees par with ; repetable, ou
                  plusieurs repertoires separes par ; (/I:A;B)
    /SYNTAX       analyse seulement (syntaxe et semantique), sans executable
    /ERRLIMIT:n   arret apres n erreurs (100 par defaut)
    /FULLPATHS    noms de fichiers tels que donnes (chemins) dans les messages
    /NOLOGO       sans le titre ; /NOWARN sans avertissement ; /NOCHECKS sans
                  controle a l'execution ; /STACK:octets taille de la pile
    /PRG          progression dans \SHAREMEM\ZADAC.PRG (pour Ada Developer)
    /V, /TIME     details et duree des etapes ; /?, /H aide

  Messages (comme CSC, lus par l'EDI Ada Developer, APPS/ADADEV.PAS) :
    fichier.adb(ligne,colonne): erreur: message
    fichier.adb(ligne,colonne): avertissement: message
    ADAC: erreur: message                  (ligne de commande, fichiers)
    ADALIB(ligne,colonne): erreur: ...     (bibliotheque integree)
    Compilation reussie|echouee : n erreur(s), m avertissement(s) ...
  Code de sortie : 0 reussite, 1 erreurs, 2 ligne de commande incorrecte.

  Progression (/PRG) : memoire partagee \SHAREMEM\ZADAC.PRG de 4096 octets,
  creee par DosAllocSharedMem ou ouverte par DosGetNamedSharedMem :
    +0 signature 5053435Ah, +4 etape (0 debut, 1 lecture, 2 syntaxe,
    3 semantique, 4 code, 5 bibliotheque, 6 ecriture, 7 reussi, 8 erreurs),
    +8 ligne, +12 lignes au total, +16 pourcentage, +20 erreurs,
    +24 avertissements, +28 numero du fichier, +32 nombre de fichiers,
    +36 compteur (change a chaque mise a jour), +40 nom du fichier (ASCIIZ).

  Unites : le fichier principal contient le sous-programme principal (ou
  plusieurs unites) ; une unite citee par with est cherchee dans le
  repertoire du source puis dans les repertoires /I:, selon la convention
  de GNAT (A.B -> a-b.ads et a-b.adb), avec les variantes 8.3 (8 premiers
  caracteres : GEOM-POL.ADS pour Geom.Polys), '_' au lieu de '-' et le
  dernier nom seul ; une sous-unite "separate (P)" est cherchee dans
  p-nom.adb (ou les 8 premiers caracteres). Les sources peuvent contenir
  plusieurs unites.

  Langage (Ada 83 et Ada 95 presque entiers, une bonne part d'Ada 2005 et
  2012) : paquetages, unites filles, separate, with / use / use type,
  types entiers (avec T'Base), modulaires, enumeres, flottants, fixes et
  decimaux, sous-types, tableaux (contraints ou non, multidimensionnels,
  tranches, agregats, others), articles avec discriminants et parties
  variantes, acces (y compris access all, aliased, acces anonymes et acces
  a sous-programme), types prives et limites, types etiquetes (extension,
  distribution, T'Class, abstraits, interfaces simples), generiques
  (types, objets, sous-programmes et paquetages formels, generiques
  emboites), surcharge des operateurs, exceptions (controles d'intervalle,
  d'indice, de division, d'acces nul, raise ... with, Ada.Exceptions),
  attributs, sous-programmes emboites, parametres in / out / in out, par
  defaut et nommes, boucles nommees, exit, case, declare, renommages,
  fonctions expressions, expressions if / case / quantifiees (for all,
  for some), for E of tableau ou conteneur, pragma Assert, Suppress,
  Import / Export (convention C ou Stdcall vers une DLL) ; les autres
  pragmas (Inline, Pure, Elaborate...) sont acceptes et ignores.

  Taches et objets proteges (sous-ensemble sequentiel, fin de la partie 8) : le
  code produit n'a qu'un fil. Un objet protege devient un paquetage, un
  type protege un paquetage generique dont chaque objet est une instance ;
  une barriere d'entree fermee leve Program_Error (interblocage). Une
  tache sans entree s'execute en entier a son activation. Les entrees de
  tache, accept, select, requeue et abort sont refuses (message).

  Non pris en charge : rendez-vous (voir ci-dessus), controle de
  discriminant a la lecture d'un composant de variante, finalisation
  automatique (Ada.Finalization est fourni sans appels automatiques),
  System.Machine_Code, flux (Streams), Sequential_IO / Direct_IO, Wide_*,
  Ada.Containers autres que Vectors et (Indefinite_)Ordered_Maps.

  Extensions de compatibilite avec ADA86 et ADACW32 (DEV-COOLS) :
  Put (Integer), Put (Integer, Width), Put (Boolean), Put_Line (Integer)
  dans Ada.Text_IO ; Put / Put_Line d'un scalaire quelconque sans instance
  (image sans espace de tete) ; Length, Index, Count, Head, Tail et
  Trim (S, 0|1|2) dans Ada.Strings, Is_In (C, chaine) dans
  Ada.Strings.Maps. Elles cedent toujours devant les sous-programmes
  standard (pragma Low_Priority (On) ... (Off), propre a ADAC).

  Bibliotheque integree (ecrite en Ada, rangee plus bas dans les lignes
  ZLIB_LINES et compilee avec le programme, seulement les unites citees) :
  System, System.Storage_Elements, Interfaces, Interfaces.C, Ada.Text_IO
  (fichiers, Integer_IO, Modular_IO, Float_IO, Fixed_IO, Decimal_IO,
  Enumeration_IO), Ada.Text_IO.Unbounded_IO, Ada.Integer_Text_IO,
  Ada.Long_Integer_Text_IO, Ada.Long_Long_Integer_Text_IO,
  Ada.Float_Text_IO, Ada.Long_Float_Text_IO, Text_IO, Ada.Characters,
  Ada.Characters.Latin_1, Ada.Characters.Handling, Ada.Strings,
  Ada.Strings.Maps, Ada.Strings.Maps.Constants, Ada.Strings.Fixed,
  Ada.Strings.Unbounded, Ada.Numerics, Ada.Numerics.Elementary_Functions,
  Ada.Numerics.Long_Elementary_Functions,
  Ada.Numerics.Generic_Elementary_Functions, Ada.Numerics.Float_Random,
  Ada.Numerics.Discrete_Random, Ada.Command_Line,
  Ada.Environment_Variables, Ada.Calendar, Ada.Real_Time, Ada.Exceptions,
  Ada.Assertions, Ada.IO_Exceptions, Ada.Unchecked_Conversion,
  Ada.Unchecked_Deallocation (et les noms d'Ada 83), Ada.Finalization,
  Ada.Containers, Ada.Containers.Vectors. Le paquetage Z_Rt est le
  support d'execution : couche du systeme (DOSCALLS pour OS/2, KERNEL32
  pour Windows, INT 21h pour DOS), sortie tamponnee, pile secondaire,
  images et valeurs, arithmetique 64 bits, exceptions. Les lignes de la
  bibliotheque passent par un preprocesseur (#if OS2 / WIN32 / DOS /
  LINUX then ... #elsif ... #else ... #end if;).

  Organisation du programme (parties) : 1 utilitaires, tampons, options et
  messages ; 2 lexeur ; 3 arbre syntaxique ; 4 analyseur syntaxique
  (descente recursive) ; 7 representation intermediaire (machine a pile) ;
  8 analyse semantique et production du code intermediaire (entites et
  regions, valeurs statiques, expressions, operateurs, instructions,
  declarations, unites et generiques, taches) ; 9 generateurs de code
  80386 (LX, PE) et 8086 (MZ) et ecriture des executables ; 10 programme
  principal. L'arriere est celui de CSC (compilateur C# d'OS2-Zero), qui
  est lui-meme parti de la representation de TPCW32 et d'OS2PC.

  Origine : les compilateurs Ada du depot DEV-COOLS du meme auteur, ADA86
  (Ada vers 8086), ADACW32 (Ada vers PE Win32) et les traducteurs ADA2C,
  ADA2PAS, ADA2DELP, ADA2MOD2... (memes conventions de lexique et de
  syntaxe), et leurs exemples SAMPLES/ADA (copies dans C:\ADA). ADAC
  reprend leur dialecte (voir les extensions) et y ajoute la semantique
  complete d'Ada (resolution des surcharges, generiques, types etiquetes)
  et les trois cibles.

  Compilation : OS2PC -Q ADAC.PAS ADAC.EXE (cible -COS2 par defaut) ; le
  meme source se compile avec Free Pascal (fpc -Mtp ADAC.PAS) pour des
  essais sous Linux, ou ADAC accepte en plus la cible cachee /T:LINUX
  (ELF i386, appels systeme int 80h) qui sert aux comparaisons avec GNAT.

  Optimisations d'OS2PC (demande 335) : directive OPTIMIZATION REGVAR,PEEPHOLE
  (sous IFDEF OS2PC) et 106 routines courtes marquees Register
  (parametres dans EAX, EDX et ECX) : lexeur (LxCh, IsIdCh, UpCh,
  AddTok...), arbre (NewNode, ListAdd...), table des symboles (LookupName,
  LookupIn, FindIn, CandAdd, NewEnt...), types (KindOf, BaseOf, IsScalar,
  SizeOfT...), tampons (BufB, BufW, BufD...) et emission du code 80386 et
  8086 (CB, CW, CD, ModRM, PushR, LabRef, JccL, Psh, Pp, MovI16...). Ce
  qui empechait l'optimiseur a ete retire : appartenance a un ensemble
  constant (IsDiscrete, IsScalar..., IsOverloadable : comparaisons),
  chaines dans les boucles (LexFile forme l'identificateur sur place,
  messages d'erreur dans LxErrStr, LxErrChar, LxErrPp ; NameHashOf et
  NameIdV lisent la chaine par adresse ; BufStr copie d'un seul Move) ;
  Grow ne remet a zero que la partie nouvelle ; LookupName ne lit plus
  qu'une fois la chaine de hachage (LkBuf, LookupNameSlow au-dela de
  LK_MAX entites d'un meme nom). Les executables produits sont identiques
  octet pour octet (WIKI, page Construction).

  Demande 386 : ADAC compile gwbasic.adb (clone de GW-BASIC de 7 846
  lignes du depot corail-RoyalBlue, ecrit pour GNAT sous Unix) sans qu'on
  y touche, pour OS/2 (LX), Windows (PE) et la cible d'essai Linux ; pas
  pour MS-DOS (un tableau de 224 000 octets, la limite d'un objet y est
  de 64 Ko). Bibliotheque : paquetage ASCII (Ada 83, cite sans with),
  Interfaces.C.Strings, Ada.Directories (recherche de fichiers par
  DosFindFirst, FindFirstFileA, getdents ou INT 21h),
  Ada.Containers.Indefinite_Ordered_Maps et Ordered_Maps (tableau trie,
  recherche dichotomique), Reference / Constant_Reference dans Vectors,
  Index (Unbounded_String, ..., From) ; unite Z_Libc : les fonctions C
  importees par pragma Import (C, X, "nom") sans DLL (isatty, read,
  write, poll, system, sig*, fopen, fdopen, fread, fwrite, fseek, ftell,
  fgetc, fflush, fclose, remove, rename, statvfs, usleep, exit, la
  variable environ...) sont reliees a leur version Ada (C_nom) si le
  profil d'appel est le meme ; un terminal Unix est emule hors de Linux
  (stty -icanon / -echo, touches etendues en sequences VT, poll sur le
  clavier par KbdPeek ou PeekConsoleInputA, Ctrl+C en SIGINT, UTF-8 <->
  page 850 et LF -> CR LF sur la console) ; un programme OS/2 qui s'en
  sert importe aussi KBDCALLS.DLL (par nom). Compilateur : boucle for C in Conteneur.Iterate (First,
  Has_Element, Next ; Last, Previous avec reverse), renommage d'un
  attribut fonction (renames Long_Float'Floor), X in T'Range, valeur par
  defaut d'un composant resolue dans la region du type, affectation par
  un acces constant (Pix (I) := ...), Float (X) arrondi en simple
  precision, agregat (others => statique) range sur place dans un grand
  tableau, chaines litterales d'une source UTF-8 sans BOM gardees en
  octets (comme GNAT). Les nouvelles unites forment une seconde partie de
  la bibliotheque (ZLIB_EXT), analysee seulement quand un programme les
  cite : un programme qui ne s'en sert pas prend la meme memoire qu'avant
  (6,6 Mo de tas pour BONJOUR ; ADAC tient toujours dans OS2-Zero avec
  32 Mo). Memoire epuisee : message "memoire insuffisante" au lieu
  d'erreurs inventees dans ADALIB (GetMem rendait Nil sans controle).
  gwbasic.adb demande environ 21 Mo de tas (OS2-Zero avec 48 Mo).
}

Program ADAC;

{$IFDEF FPC}
  {$MODE TP}
  {$H-}
{$ENDIF}
{$R-,S-,I-}
{$M 16777216}

Uses Dos;

{$IFDEF OS2PC}
{ demande 335 : variables locales en registres (ESI, EDI, EBX) et
  optimisations a lucarne d'OS2PC ; parametres des routines Register
  dans EAX, EDX et ECX }
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

{ ==================================================================== }
{ Partie 1 - Constantes, types de base et utilitaires                  }
{ ==================================================================== }

Const
  ADAC_VERSION = '1.0';
  ADAC_DATE    = '2026';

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

{ Corriger ADAC : memoire epuisee (GetMem rend Nil sous OS2-Zero) : message
  et arret, au lieu d'ecrire a l'adresse 0 et de continuer sur des donnees
  fausses (erreurs de syntaxe inventees dans ADALIB) }
Procedure NoMem; Forward;

{ agrandit un tableau alloue par GetMem (Cap elements de Sz octets) }
Procedure Grow(Var P : Pointer; Var Cap : LongInt; Need, Sz : LongInt);
Var Q : Pointer; NC : LongInt;
Begin
  If Need <= Cap Then Exit;
  NC := Cap * 2;
  If NC < 64 Then NC := 64;
  While NC < Need Do NC := NC * 2;
  GetMem(Q, NC * Sz);
  If Q = Nil Then NoMem;
  If (P <> Nil) And (Cap > 0) Then
  Begin
    { demande 335 : l'ancien contenu est recopie, seule la suite est mise a zero }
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
  { demande 335 : une reservation et une copie (meme contenu, meme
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

{ demande 335 : NameIdV recoit le nom par adresse (le lexeur lui passe sa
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
  PrgMem : PLongArr;         { \SHAREMEM\ZADAC.PRG (ou Nil) }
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
  S := '\SHAREMEM\ZADAC.PRG';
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
  If (F > SrcCnt) Or (Ln <= 0) Then Begin PosText := 'ADAC'; Exit; End;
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
    OutLine('ADAC: erreur: ' + Msg);
  If (Opt.ErrorLimit > 0) And (ErrCnt >= Opt.ErrorLimit) Then
  Begin
    ErrLimitHit := True;
    OutLine('ADAC: erreur: trop d''erreurs, la compilation s''arr' + #136 + 'te');
  End;
  If PrgMem <> Nil Then PrgMem^[5] := ErrCnt;
End;

Procedure ErrorNoPos(Const Msg : String);
Begin
  Inc(ErrCnt);
  OutLine('ADAC: erreur: ' + Msg);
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
  OutLine('ADAC: erreur: erreur interne : ' + Msg);
  Halt(EXIT_INTERNAL);
End;

Procedure NoMem;
Begin
  OutOfMem := True;
  OutLine('ADAC: erreur: m' + #130 + 'moire insuffisante');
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
{ Partie 2 - Lexeur Ada                                                }
{ ==================================================================== }
{ Les jetons de tous les fichiers sont ranges dans des tableaux        }
{ communs (TokK, TokLn, TokCl...). Les identificateurs sont mis en     }
{ majuscules et numerotes (NameId) ; leur graphie d'origine (la        }
{ premiere rencontree) sert aux messages. Les mots reserves sont les   }
{ 73 premiers noms (KW_FIRST + numero). Litteraux : entiers (Int64,    }
{ bases 2 a 16, exposants, separateurs _), reels (lus exactement par   }
{ StrToDbl), caracteres, chaines (Latin-1 ; une source UTF-8 est       }
{ convertie). Preprocesseur a la GNAT, en debut de ligne :             }
{   #if SYMBOLE [and|or [not] SYMBOLE ...] then / #elsif / #else /     }
{   #end if;   avec les symboles ADAC, OS2, WIN32, DOS (et LINUX).     }
{ ==================================================================== }

Const
  T_EOF = 0; T_ID = 1; T_INT = 2; T_REAL = 3; T_CHAR = 4; T_STR = 5;
  T_AMP = 10; T_TICK = 11; T_LPAR = 12; T_RPAR = 13; T_STAR = 14; T_PLUS = 15;
  T_COMMA = 16; T_MINUS = 17; T_DOT = 18; T_SLASH = 19; T_COLON = 20;
  T_SEMI = 21; T_LT = 22; T_EQ = 23; T_GT = 24; T_BAR = 25; T_ARROW = 26;
  T_DOTDOT = 27; T_EXPON = 28; T_ASSIGN = 29; T_NE = 30; T_GE = 31; T_LE = 32;
  T_LLAB = 33; T_RLAB = 34; T_BOX = 35; T_LBRACK = 36; T_RBRACK = 37; T_AT = 38;

  KW_COUNT = 73;
  KW_FIRST = 50;   { jeton d'un mot reserve = KW_FIRST + numero du nom }
  KW_NAMES : Array[1..KW_COUNT] Of String[12] = (
    'ABORT', 'ABS', 'ABSTRACT', 'ACCEPT', 'ACCESS', 'ALIASED', 'ALL', 'AND',
    'ARRAY', 'AT', 'BEGIN', 'BODY', 'CASE', 'CONSTANT', 'DECLARE', 'DELAY',
    'DELTA', 'DIGITS', 'DO', 'ELSE', 'ELSIF', 'END', 'ENTRY', 'EXCEPTION',
    'EXIT', 'FOR', 'FUNCTION', 'GENERIC', 'GOTO', 'IF', 'IN', 'INTERFACE',
    'IS', 'LIMITED', 'LOOP', 'MOD', 'NEW', 'NOT', 'NULL', 'OF', 'OR',
    'OTHERS', 'OUT', 'OVERRIDING', 'PACKAGE', 'PRAGMA', 'PRIVATE',
    'PROCEDURE', 'PROTECTED', 'RAISE', 'RANGE', 'RECORD', 'REM', 'RENAMES',
    'REQUEUE', 'RETURN', 'REVERSE', 'SELECT', 'SEPARATE', 'SOME', 'SUBTYPE',
    'SYNCHRONIZED', 'TAGGED', 'TASK', 'TERMINATE', 'THEN', 'TYPE', 'UNTIL',
    'USE', 'WHEN', 'WHILE', 'WITH', 'XOR');

  K_ABORT = 51; K_ABS = 52; K_ABSTRACT = 53; K_ACCEPT = 54; K_ACCESS = 55;
  K_ALIASED = 56; K_ALL = 57; K_AND = 58; K_ARRAY = 59; K_AT = 60;
  K_BEGIN = 61; K_BODY = 62; K_CASE = 63; K_CONSTANT = 64; K_DECLARE = 65;
  K_DELAY = 66; K_DELTA = 67; K_DIGITS = 68; K_DO = 69; K_ELSE = 70;
  K_ELSIF = 71; K_END = 72; K_ENTRY = 73; K_EXCEPTION = 74; K_EXIT = 75;
  K_FOR = 76; K_FUNCTION = 77; K_GENERIC = 78; K_GOTO = 79; K_IF = 80;
  K_IN = 81; K_INTERFACE = 82; K_IS = 83; K_LIMITED = 84; K_LOOP = 85;
  K_MOD = 86; K_NEW = 87; K_NOT = 88; K_NULL = 89; K_OF = 90; K_OR = 91;
  K_OTHERS = 92; K_OUT = 93; K_OVERRIDING = 94; K_PACKAGE = 95;
  K_PRAGMA = 96; K_PRIVATE = 97; K_PROCEDURE = 98; K_PROTECTED = 99;
  K_RAISE = 100; K_RANGE = 101; K_RECORD = 102; K_REM = 103;
  K_RENAMES = 104; K_REQUEUE = 105; K_RETURN = 106; K_REVERSE = 107;
  K_SELECT = 108; K_SEPARATE = 109; K_SOME = 110; K_SUBTYPE = 111;
  K_SYNCHRONIZED = 112; K_TAGGED = 113; K_TASK = 114; K_TERMINATE = 115;
  K_THEN = 116; K_TYPE = 117; K_UNTIL = 118; K_USE = 119; K_WHEN = 120;
  K_WHILE = 121; K_WITH = 122; K_XOR = 123;

Var
  TokK, TokLn, TokCl, TokN : PLongArr;
  TokV : ^TInt64Arr;
  TokR : ^TDblArr;
  TokCnt, TokCap : LongInt;
  NameDisp : PStrArr;          { graphie d'origine d'un nom }
  NameDispCap : LongInt;
  LxBuf : TBuf;
  LxPos, LxLine, LxLineStart, LxFile : LongInt;
  LxPrevK : LongInt;
  PpSyms : String;             { ;OS2;ADAC; }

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
    If NameId(KW_NAMES[I]) <> I Then Fatal('mots reserves');
End;

{ graphie d'un nom pour les messages }
Function DispOf(K : LongInt) : String;
Begin
  If (K > 0) And (K < NameDispCap) And (NameDisp^[K] <> Nil) Then DispOf := NameDisp^[K]^
  Else DispOf := NameOf(K);
End;

Procedure SetDisp(K : LongInt; Const S : String);
Var I : LongInt; B : PByteArr;
Begin
  If K >= NameDispCap Then
  Begin
    I := NameDispCap;
    Grow(Pointer(NameDisp), NameDispCap, K + 256, SizeOf(PStr));
    While I < NameDispCap Do Begin NameDisp^[I] := Nil; Inc(I); End;
  End;
  If NameDisp^[K] <> Nil Then Exit;
  GetMem(B, Length(S) + 2);
  Move(S, B^, Length(S) + 1);
  B^[Length(S) + 1] := 0;
  NameDisp^[K] := Pointer(B);
End;

Function LxCh(Ofs : LongInt) : LongInt; Register;
Begin
  If LxPos + Ofs < LxBuf.Len Then LxCh := LxBuf.P^[LxPos + Ofs] Else LxCh := 0;
End;

Procedure LxErr(Const Msg : String);
Begin
  ErrorAt(LxLine, (LxFile Shl 16) Or (LxPos - LxLineStart + 1), Msg);
End;

Function IsIdCh(C : LongInt) : Boolean; Register;
Begin
  IsIdCh := ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or
    ((C >= 48) And (C <= 57)) Or (C = 95) Or (C >= 192);
End;

Function IsLetter(C : LongInt) : Boolean; Register;
Begin
  IsLetter := ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or (C >= 192);
End;

Function UpCh(C : LongInt) : LongInt; Register;
Begin
  If (C >= 97) And (C <= 122) Then UpCh := C - 32
  Else If (C >= 224) And (C <= 254) And (C <> 247) Then UpCh := C - 32
  Else UpCh := C;
End;

Function DigVal(C : LongInt) : LongInt; Register;
Begin
  If (C >= 48) And (C <= 57) Then DigVal := C - 48
  Else If (C >= 65) And (C <= 70) Then DigVal := C - 55
  Else If (C >= 97) And (C <= 102) Then DigVal := C - 87
  Else DigVal := 99;
End;

Procedure AddTok(K, Col : LongInt); Register;
Begin
  TokGrow;
  TokK^[TokCnt] := K;
  TokLn^[TokCnt] := LxLine;
  TokCl^[TokCnt] := (LxFile Shl 16) Or Col;
  TokN^[TokCnt] := 0;
  TokV^[TokCnt] := 0;
  TokR^[TokCnt] := 0;
  Inc(TokCnt);
  LxPrevK := K;
End;

{ ---------------- preprocesseur (#if) ---------------- }

Var
  PpStack : Array[0..31] Of LongInt;   { 0 actif, 1 inactif (branche a venir), 2 inactif (deja pris) }
  PpTop : LongInt;

Function PpActive : Boolean;
Var I : LongInt;
Begin
  PpActive := True;
  For I := 1 To PpTop Do If PpStack[I] <> 0 Then Begin PpActive := False; Exit; End;
End;

{ lit la ligne de directive (a partir du #) et rend les mots en majuscules }
Function PpLine : String;
Var S : String; C : LongInt;
Begin
  S := '';
  Inc(LxPos);
  While (LxPos < LxBuf.Len) And (LxBuf.P^[LxPos] <> 10) Do
  Begin
    C := LxBuf.P^[LxPos];
    If (C = 45) And (LxCh(1) = 45) Then
    Begin
      While (LxPos < LxBuf.Len) And (LxBuf.P^[LxPos] <> 10) Do Inc(LxPos);
      Break;
    End;
    If C = 9 Then C := 32;
    If (C <> 13) And (Length(S) < 250) Then S := S + Chr(UpCh(C));
    Inc(LxPos);
  End;
  PpLine := S;
End;

Function PpWord(Var S : String) : String;
Var W : String;
Begin
  While (S <> '') And ((S[1] = ' ') Or (S[1] = ';')) Do Delete(S, 1, 1);
  W := '';
  While (S <> '') And (S[1] <> ' ') And (S[1] <> ';') Do Begin W := W + S[1]; Delete(S, 1, 1); End;
  PpWord := W;
End;

Function PpEval(S : String) : Boolean;
Var W : String; R, V, Neg : Boolean; Op : LongInt;
Begin
  R := False; Op := 0;
  Repeat
    W := PpWord(S);
    If W = '' Then Break;
    If W = 'THEN' Then Break;
    Neg := False;
    If W = 'NOT' Then Begin Neg := True; W := PpWord(S); End;
    V := Pos(';' + W + ';', PpSyms) > 0;
    If W = 'TRUE' Then V := True;
    If Neg Then V := Not V;
    Case Op Of
      0 : R := V;
      1 : R := R And V;
      2 : R := R Or V;
    End;
    W := PpWord(S);
    If W = 'AND' Then Op := 1
    Else If W = 'OR' Then Op := 2
    Else Break;
  Until False;
  PpEval := R;
End;

Procedure PpDirective;
Var S, W : String; Col : LongInt;
Begin
  Col := LxPos - LxLineStart + 1;
  S := PpLine;
  W := PpWord(S);
  If W = 'IF' Then
  Begin
    If PpTop >= 31 Then Begin LxErr('#if trop imbriqu' + #130 + 's'); Exit; End;
    Inc(PpTop);
    If PpEval(S) Then PpStack[PpTop] := 0 Else PpStack[PpTop] := 1;
  End
  Else If W = 'ELSIF' Then
  Begin
    If PpTop = 0 Then Begin LxErr('#elsif sans #if'); Exit; End;
    If PpStack[PpTop] = 0 Then PpStack[PpTop] := 2
    Else If (PpStack[PpTop] = 1) And PpEval(S) Then PpStack[PpTop] := 0;
  End
  Else If W = 'ELSE' Then
  Begin
    If PpTop = 0 Then Begin LxErr('#else sans #if'); Exit; End;
    If PpStack[PpTop] = 1 Then PpStack[PpTop] := 0 Else PpStack[PpTop] := 2;
  End
  Else If W = 'END' Then
  Begin
    If PpTop = 0 Then Begin LxErr('#end if sans #if'); Exit; End;
    Dec(PpTop);
  End
  Else LxErr('directive inconnue : #' + W);
  If Col = 0 Then ;
End;

{ ---------------- nombres ---------------- }

Procedure LexNumber;
Var Col, Base, D, Ex, I : LongInt; V : Int64; IsReal, Ovf, NegEx : Boolean;
    S : String; R : Double; Mant : Double;
Begin
  Col := LxPos - LxLineStart + 1;
  S := ''; IsReal := False; Ovf := False;
  V := 0;
  While (LxCh(0) >= 48) And (LxCh(0) <= 57) Or (LxCh(0) = 95) Do
  Begin
    If LxCh(0) <> 95 Then
    Begin
      S := S + Chr(LxCh(0));
      If V > 922337203685477580 Then Ovf := True;
      V := V * 10 + (LxCh(0) - 48);
    End;
    Inc(LxPos);
  End;
  If (LxCh(0) = 35) Or (LxCh(0) = 58) And (DigVal(LxCh(1)) < 16) Then
  Begin
    { litteral base : B#chiffres[.chiffres]#[E..] }
    Base := V;
    If (Base < 2) Or (Base > 16) Then LxErr('base invalide : ' + S);
    If (Base < 2) Or (Base > 16) Then Base := 10;
    Inc(LxPos);
    V := 0; Mant := 0; I := 0;
    While (LxCh(0) <> 35) And (LxCh(0) <> 58) And (LxCh(0) <> 0) Do
    Begin
      If LxCh(0) = 46 Then Begin IsReal := True; I := 0; Inc(LxPos); Continue; End;
      If LxCh(0) <> 95 Then
      Begin
        D := DigVal(LxCh(0));
        If D >= Base Then Begin LxErr('chiffre invalide dans un litt' + #130 + 'ral de base ' + IStr(Base)); Break; End;
        If IsReal Then Begin Inc(I); R := D; For Ex := 1 To I Do R := R / Base; Mant := Mant + R; End
        Else Begin V := V * Base + D; Mant := Mant * Base + D; End;
      End;
      Inc(LxPos);
    End;
    If (LxCh(0) = 35) Or (LxCh(0) = 58) Then Inc(LxPos);
    Ex := 0; NegEx := False;
    If (LxCh(0) = 69) Or (LxCh(0) = 101) Then
    Begin
      Inc(LxPos);
      If LxCh(0) = 43 Then Inc(LxPos) Else If LxCh(0) = 45 Then Begin NegEx := True; Inc(LxPos); End;
      While (LxCh(0) >= 48) And (LxCh(0) <= 57) Or (LxCh(0) = 95) Do
      Begin
        If LxCh(0) <> 95 Then Ex := Ex * 10 + LxCh(0) - 48;
        Inc(LxPos);
      End;
    End;
    If IsReal Then
    Begin
      For I := 1 To Ex Do If NegEx Then Mant := Mant / Base Else Mant := Mant * Base;
      AddTok(T_REAL, Col);
      TokR^[TokCnt - 1] := Mant;
    End
    Else
    Begin
      If NegEx Then LxErr('exposant n' + #130 + 'gatif pour un entier');
      For I := 1 To Ex Do V := V * Base;
      AddTok(T_INT, Col);
      TokV^[TokCnt - 1] := V;
    End;
    Exit;
  End;
  If (LxCh(0) = 46) And (LxCh(1) >= 48) And (LxCh(1) <= 57) Then
  Begin
    IsReal := True;
    S := S + '.';
    Inc(LxPos);
    While (LxCh(0) >= 48) And (LxCh(0) <= 57) Or (LxCh(0) = 95) Do
    Begin
      If LxCh(0) <> 95 Then S := S + Chr(LxCh(0));
      Inc(LxPos);
    End;
  End;
  Ex := 0; NegEx := False;
  If ((LxCh(0) = 69) Or (LxCh(0) = 101)) And
     (((LxCh(1) >= 48) And (LxCh(1) <= 57)) Or (((LxCh(1) = 43) Or (LxCh(1) = 45)) And (LxCh(2) >= 48) And (LxCh(2) <= 57))) Then
  Begin
    S := S + 'E';
    Inc(LxPos);
    If LxCh(0) = 43 Then Inc(LxPos) Else If LxCh(0) = 45 Then Begin NegEx := True; S := S + '-'; Inc(LxPos); End;
    While (LxCh(0) >= 48) And (LxCh(0) <= 57) Or (LxCh(0) = 95) Do
    Begin
      If LxCh(0) <> 95 Then Begin S := S + Chr(LxCh(0)); Ex := Ex * 10 + LxCh(0) - 48; End;
      Inc(LxPos);
    End;
  End;
  If IsReal Then
  Begin
    If Not StrToDbl(S, R) Then LxErr('litt' + #130 + 'ral r' + #130 + 'el trop grand');
    AddTok(T_REAL, Col);
    TokR^[TokCnt - 1] := R;
  End
  Else
  Begin
    If NegEx Then LxErr('exposant n' + #130 + 'gatif pour un entier');
    For I := 1 To Ex Do
    Begin
      If (V > 922337203685477580) Or (V < 0) Then Ovf := True;
      V := V * 10;
    End;
    If Ovf Then LxErr('litt' + #130 + 'ral entier trop grand');
    AddTok(T_INT, Col);
    TokV^[TokCnt - 1] := V;
  End;
End;

{ ---------------- fichier ---------------- }

{ source UTF-8 (BOM ou suites valides) -> Latin-1 (sauf les chaines
  litterales d'une source sans BOM, gardees en octets : Corriger ADAC) }
Procedure BufDrop3(Var B : TBuf);
Begin
  Move(B.P^[3], B.P^[0], B.Len - 3);
  Dec(B.Len, 3);
End;

Procedure NormalizeSource(Var B : TBuf);
Var I, J, C, C2, U : LongInt; Utf, InStr, InCmt, KeepStr : Boolean;
Begin
  Utf := False;
  KeepStr := True;
  I := 0;
  If (B.Len >= 3) And (B.P^[0] = $EF) And (B.P^[1] = $BB) And (B.P^[2] = $BF) Then
  Begin
    { avec BOM : source en UTF-8, chaines converties en Latin-1 (GNAT -gnatW8) }
    KeepStr := False;
    Utf := True;
    BufDrop3(B);
  End
  Else
  Begin
    While I < B.Len - 1 Do
    Begin
      C := B.P^[I];
      If C >= $80 Then
      Begin
        C2 := B.P^[I + 1];
        If (C >= $C2) And (C <= $DF) And (C2 >= $80) And (C2 <= $BF) Then Utf := True;
        Break;
      End;
      Inc(I);
    End;
  End;
  If Not Utf Then Exit;
  I := 0; J := 0;
  InStr := False; InCmt := False;
  While I < B.Len Do
  Begin
    C := B.P^[I];
    { Corriger ADAC : sans BOM, les octets des chaines litterales sont gardes
      tels quels (comme GNAT, qui lit la source en Latin-1) : un programme
      qui ecrit lui-meme de l'UTF-8 (tables de caracteres semi-graphiques,
      messages) le retrouve intact ; identificateurs et caracteres
      litteraux restent convertis en Latin-1. }
    If InCmt Then
    Begin
      If C = 10 Then InCmt := False;
    End
    Else If InStr Then
    Begin
      If C = 34 Then
      Begin
        If (I + 1 < B.Len) And (B.P^[I + 1] = 34) Then
        Begin
          B.P^[J] := 34; Inc(J); Inc(I);
        End
        Else InStr := False;
      End
      Else If (C = 10) Or (C = 13) Then InStr := False
      Else If C >= $80 Then Begin B.P^[J] := C; Inc(J); Inc(I); Continue; End;
    End
    Else If (C = 45) And (I + 1 < B.Len) And (B.P^[I + 1] = 45) Then InCmt := True
    Else If (C = 34) And Not ((I > 0) And (B.P^[I - 1] = 39) And (I + 1 < B.Len) And (B.P^[I + 1] = 39)) Then
      InStr := KeepStr;
    If (C >= $C0) And (C < $E0) And (I + 1 < B.Len) Then
    Begin
      U := ((C And $1F) Shl 6) Or (B.P^[I + 1] And $3F);
      Inc(I, 2);
    End
    Else If (C >= $E0) And (C < $F0) And (I + 2 < B.Len) Then
    Begin
      U := ((C And $0F) Shl 12) Or ((B.P^[I + 1] And $3F) Shl 6) Or (B.P^[I + 2] And $3F);
      Inc(I, 3);
    End
    Else If (C >= $F0) And (I + 3 < B.Len) Then
    Begin
      U := 63; Inc(I, 4);
    End
    Else Begin U := C; Inc(I); End;
    If U > 255 Then U := 63;
    B.P^[J] := U; Inc(J);
  End;
  B.Len := J;
End;

Procedure LxErrStr;
Begin
  LxErr('cha' + #140 + 'ne non termin' + #130 + 'e');
End;

Procedure LxErrChar(C : LongInt);
Begin
  LxErr('caract' + #138 + 're inattendu : ''' + Chr(C) + ''' (' + IStr(C) + ')');
End;

Procedure LxErrPp;
Begin
  LxErr('#if sans #end if');
End;

Procedure LexFile(FileNo : LongInt);
Var C, Col, K, I, Q : LongInt; S, D : String; AtLineStart : Boolean;
Begin
  LxFile := FileNo;
  LxPos := 0; LxLine := 1; LxLineStart := 0;
  LxPrevK := T_SEMI;
  PpTop := 0;
  AtLineStart := True;
  While LxPos < LxBuf.Len Do
  Begin
    C := LxBuf.P^[LxPos];
    If C = 10 Then
    Begin
      Inc(LxPos); Inc(LxLine); LxLineStart := LxPos; AtLineStart := True;
      If (FileNo > 0) And (LxLine And 255 = 0) Then PrgLine(LxLine);
      Continue;
    End;
    If (C = 32) Or (C = 9) Or (C = 13) Or (C = 12) Or (C = 11) Then Begin Inc(LxPos); Continue; End;
    If AtLineStart And (C = 35) Then
    Begin
      PpDirective;
      Continue;
    End;
    AtLineStart := False;
    If Not PpActive Then
    Begin
      While (LxPos < LxBuf.Len) And (LxBuf.P^[LxPos] <> 10) Do Inc(LxPos);
      Continue;
    End;
    Col := LxPos - LxLineStart + 1;
    { commentaire }
    If (C = 45) And (LxCh(1) = 45) Then
    Begin
      While (LxPos < LxBuf.Len) And (LxBuf.P^[LxPos] <> 10) Do Inc(LxPos);
      Continue;
    End;
    If IsLetter(C) Then
    Begin
      I := 0;
      While (LxPos < LxBuf.Len) And IsIdCh(LxBuf.P^[LxPos]) Do
      Begin
        If I < 250 Then
        Begin
          Inc(I);
          S[I] := Chr(UpCh(LxBuf.P^[LxPos]));
          D[I] := Chr(LxBuf.P^[LxPos]);
        End;
        Inc(LxPos);
      End;
      S[0] := Chr(I); D[0] := Chr(I);
      K := NameIdV(S);
      If K <= KW_COUNT Then
      Begin
        AddTok(KW_FIRST + K, Col);
        TokN^[TokCnt - 1] := K;
      End
      Else
      Begin
        SetDisp(K, D);
        AddTok(T_ID, Col);
        TokN^[TokCnt - 1] := K;
      End;
      Continue;
    End;
    If (C >= 48) And (C <= 57) Then Begin LexNumber; Continue; End;
    Case C Of
      34, 37 :
        Begin
          { chaine "..." (ou %...%) }
          Q := C;
          SCurLen := 0;
          Inc(LxPos);
          Repeat
            If (LxPos >= LxBuf.Len) Or (LxBuf.P^[LxPos] = 10) Then
            Begin
              LxErrStr;
              Break;
            End;
            C := LxBuf.P^[LxPos];
            If C = Q Then
            Begin
              If LxCh(1) = Q Then Begin Inc(LxPos); End
              Else Begin Inc(LxPos); Break; End;
            End;
            If (C <> 13) And (SCurLen < 8190) Then Begin SCur[SCurLen] := C; Inc(SCurLen); End;
            Inc(LxPos);
          Until False;
          AddTok(T_STR, Col);
          TokN^[TokCnt - 1] := SLitAdd;
        End;
      39 :
        Begin
          { apostrophe : attribut apres un nom, ) ou all ; sinon caractere }
          If (LxPrevK = T_ID) Or (LxPrevK = T_RPAR) Or (LxPrevK = K_ALL) Then
          Begin
            AddTok(T_TICK, Col); Inc(LxPos); Continue;
          End;
          If (LxCh(2) = 39) Then
          Begin
            AddTok(T_CHAR, Col);
            TokV^[TokCnt - 1] := LxCh(1);
            Inc(LxPos, 3);
          End
          Else
          Begin
            AddTok(T_TICK, Col); Inc(LxPos);
          End;
        End;
      38 : Begin AddTok(T_AMP, Col); Inc(LxPos); End;
      40 : Begin AddTok(T_LPAR, Col); Inc(LxPos); End;
      41 : Begin AddTok(T_RPAR, Col); Inc(LxPos); End;
      42 : If LxCh(1) = 42 Then Begin AddTok(T_EXPON, Col); Inc(LxPos, 2); End Else Begin AddTok(T_STAR, Col); Inc(LxPos); End;
      43 : Begin AddTok(T_PLUS, Col); Inc(LxPos); End;
      44 : Begin AddTok(T_COMMA, Col); Inc(LxPos); End;
      45 : Begin AddTok(T_MINUS, Col); Inc(LxPos); End;
      46 : If LxCh(1) = 46 Then Begin AddTok(T_DOTDOT, Col); Inc(LxPos, 2); End Else Begin AddTok(T_DOT, Col); Inc(LxPos); End;
      47 : If LxCh(1) = 61 Then Begin AddTok(T_NE, Col); Inc(LxPos, 2); End Else Begin AddTok(T_SLASH, Col); Inc(LxPos); End;
      58 : If LxCh(1) = 61 Then Begin AddTok(T_ASSIGN, Col); Inc(LxPos, 2); End Else Begin AddTok(T_COLON, Col); Inc(LxPos); End;
      59 : Begin AddTok(T_SEMI, Col); Inc(LxPos); End;
      60 :
        If LxCh(1) = 61 Then Begin AddTok(T_LE, Col); Inc(LxPos, 2); End
        Else If LxCh(1) = 60 Then Begin AddTok(T_LLAB, Col); Inc(LxPos, 2); End
        Else If LxCh(1) = 62 Then Begin AddTok(T_BOX, Col); Inc(LxPos, 2); End
        Else Begin AddTok(T_LT, Col); Inc(LxPos); End;
      61 : If LxCh(1) = 62 Then Begin AddTok(T_ARROW, Col); Inc(LxPos, 2); End Else Begin AddTok(T_EQ, Col); Inc(LxPos); End;
      62 :
        If LxCh(1) = 61 Then Begin AddTok(T_GE, Col); Inc(LxPos, 2); End
        Else If LxCh(1) = 62 Then Begin AddTok(T_RLAB, Col); Inc(LxPos, 2); End
        Else Begin AddTok(T_GT, Col); Inc(LxPos); End;
      124, 33 : Begin AddTok(T_BAR, Col); Inc(LxPos); End;
      91 : Begin AddTok(T_LBRACK, Col); Inc(LxPos); End;
      93 : Begin AddTok(T_RBRACK, Col); Inc(LxPos); End;
      64 : Begin AddTok(T_AT, Col); Inc(LxPos); End;
    Else
      LxErrChar(C);
      Inc(LxPos);
    End;
  End;
  If PpTop > 0 Then LxErrPp;
  AddTok(T_EOF, 1);
  SrcLines[FileNo] := LxLine;
  I := 0; If I = 0 Then ;
End;
{ ==================================================================== }
{ Partie 3 - Arbre syntaxique                                          }
{ ==================================================================== }
{ Un noeud TNode par construction. Les listes (declarations,           }
{ instructions, arguments, choix) sont chainees par Nx. Les champs     }
{ generaux : K sorte, Op operateur ou variante, N nom (NameId) ou      }
{ litteral, F drapeaux, A B C D sous-arbres, L liste, IV/FV valeurs.   }
{ L'arbre n'est jamais modifie par l'analyse semantique : un meme      }
{ generique est reparcouru pour chaque instance. TC/TE : type deja     }
{ calcule par une passe a blanc et son epoque (cache).                 }
{ ==================================================================== }

Const
  { expressions }
  NK_INT = 1; NK_REAL = 2; NK_CHAR = 3; NK_STR = 4; NK_NULL = 5; NK_ID = 6;
  NK_SEL = 7; NK_APPLY = 8; NK_ATTR = 9; NK_DEREF = 10; NK_QUAL = 11;
  NK_ALLOC = 12; NK_BIN = 13; NK_UN = 14; NK_MEMB = 15; NK_RANGE = 16;
  NK_AGG = 17; NK_ASSOC = 18; NK_OTHERS = 19; NK_BOX = 20; NK_IFX = 21;
  NK_CASEX = 22; NK_QUANT = 23; NK_SUBIND = 24; NK_DIGCONS = 27;
  NK_ACCDEF = 28; NK_RAISEX = 29; NK_TARGET = 30; NK_PAREN = 31;
  { instructions }
  NK_NULLST = 50; NK_ASSIGN = 51; NK_CALLST = 52; NK_IF = 53; NK_COND = 54;
  NK_CASE = 55; NK_WHEN = 56; NK_LOOP = 57; NK_FORSPEC = 58; NK_EXIT = 59;
  NK_GOTO = 60; NK_LABEL = 61; NK_BLOCK = 62; NK_RETURN = 63; NK_EXTRET = 64;
  NK_RAISE = 65; NK_DELAY = 66; NK_ACCEPT = 67; NK_SELECT = 68;
  NK_SELALT = 69; NK_TERMINATE = 70; NK_ABORT = 71; NK_PRAGMA = 72;
  NK_REQUEUE = 73;
  { declarations }
  NK_OBJDECL = 80; NK_NUMDECL = 81; NK_TYPEDECL = 82; NK_TD_INT = 83;
  NK_TD_MOD = 84; NK_TD_FLOAT = 85; NK_TD_FIXED = 86; NK_TD_ENUM = 87;
  NK_TD_ARRAY = 88; NK_BOXIDX = 89; NK_TD_RECORD = 90; NK_COMP = 91;
  NK_VARPART = 92; NK_VARIANT = 93; NK_TD_DERIVED = 94; NK_TD_ACCESS = 95;
  NK_TD_ACCSUB = 96; NK_TD_PRIVATE = 97; NK_TD_INTERFACE = 98;
  NK_SUBTYPEDECL = 99; NK_EXCDECL = 100; NK_RENAMEOBJ = 101;
  NK_RENAMEEXC = 102; NK_RENAMEPKG = 103; NK_RENAMESUB = 104;
  NK_SUBSPEC = 105; NK_PARAM = 106; NK_SUBDECL = 107; NK_SUBBODY = 108;
  NK_EXPRFN = 109; NK_PKGSPEC = 110; NK_PKGBODY = 111; NK_GENERIC = 112;
  NK_GFTYPE = 113; NK_GFDEF = 114; NK_GFSUB = 115; NK_GFPKG = 116;
  NK_INST = 117; NK_USE = 118; NK_USETYPE = 119; NK_WITH = 120;
  NK_REPCL = 121; NK_TASKDECL = 122; NK_TASKBODY = 123; NK_ENTRYDECL = 124;
  NK_PROTDECL = 125; NK_PROTBODY = 126; NK_ENTRYBODY = 127; NK_UNIT = 128;
  NK_DISCR = 129; NK_HANDLER = 130; NK_STUB = 131; NK_INCOMPLETE = 132;
  NK_NULLDECL = 133;

  { operateurs }
  OP_AND = 1; OP_OR = 2; OP_XOR = 3; OP_ANDTHEN = 4; OP_ORELSE = 5;
  OP_EQ = 6; OP_NE = 7; OP_LT = 8; OP_LE = 9; OP_GT = 10; OP_GE = 11;
  OP_ADD = 12; OP_SUB = 13; OP_CAT = 14; OP_MUL = 15; OP_DIV = 16;
  OP_MOD = 17; OP_REM = 18; OP_POW = 19; OP_NEG = 20; OP_PLUS = 21;
  OP_ABS = 22; OP_NOT = 23;

  OP_SYMS : Array[1..23] Of String[7] = ('"AND"', '"OR"', '"XOR"', '', '',
    '"="', '"/="', '"<"', '"<="', '">"', '">="', '"+"', '"-"', '"&"', '"*"',
    '"/"', '"MOD"', '"REM"', '"**"', '"-"', '"+"', '"ABS"', '"NOT"');

  { modes des parametres }
  PM_IN = 0; PM_OUT = 1; PM_INOUT = 2; PM_ACCESS = 3;

Type
  PNode = ^TNode;
  TNode = Record
    K, Op, Ln, Cl, N, F : LongInt;
    TC, TE, TEp : LongInt;
    A, B, C, D, L, Nx : PNode;
    IV : Int64;
    FV : Double;
  End;

Var
  NodeBlk : PByteArr;
  NodeBlkUsed : LongInt;
  NodeCount : LongInt;

Function NewNode(K, Ln, Cl : LongInt) : PNode; Register;
Var P : PNode;
Begin
  If (NodeBlk = Nil) Or (NodeBlkUsed + SizeOf(TNode) > 262144) Then
  Begin
    GetMem(NodeBlk, 262144);
    If NodeBlk = Nil Then NoMem;
    NodeBlkUsed := 0;
  End;
  P := PNode(@NodeBlk^[NodeBlkUsed]);
  Inc(NodeBlkUsed, (SizeOf(TNode) + 7) And Not 7);
  FillChar(P^, SizeOf(TNode), 0);
  P^.K := K; P^.Ln := Ln; P^.Cl := Cl;
  Inc(NodeCount);
  NewNode := P;
End;

Procedure ListAdd(Var Head, Tail : PNode; N : PNode); Register;
Begin
  If N = Nil Then Exit;
  If Head = Nil Then Head := N Else Tail^.Nx := N;
  Tail := N;
  While Tail^.Nx <> Nil Do Tail := Tail^.Nx;
End;

Function ListLen(P : PNode) : LongInt; Register;
Var N : LongInt;
Begin
  N := 0;
  While P <> Nil Do Begin Inc(N); P := P^.Nx; End;
  ListLen := N;
End;

Function ListAt(P : PNode; I : LongInt) : PNode; Register;
Begin
  While (P <> Nil) And (I > 0) Do Begin P := P^.Nx; Dec(I); End;
  ListAt := P;
End;

{ texte d'un nom (identificateur ou selection) pour les messages }
Function NodeName(N : PNode) : String;
Begin
  NodeName := '';
  If N = Nil Then Exit;
  Case N^.K Of
    NK_ID : NodeName := DispOf(N^.N);
    NK_SEL : NodeName := NodeName(N^.A) + '.' + DispOf(N^.N);
    NK_STR : NodeName := '"' + SLitStr(N^.N) + '"';
    NK_CHAR : NodeName := '''' + Chr(N^.IV) + '''';
    NK_ATTR : NodeName := NodeName(N^.A) + '''' + DispOf(N^.N);
    NK_APPLY : NodeName := NodeName(N^.A) + '(...)';
    NK_SUBIND : NodeName := NodeName(N^.A);
  End;
End;
{ ==================================================================== }
{ Partie 4 - Analyseur syntaxique (descente recursive)                 }
{ ==================================================================== }
{ Grammaire d'Ada 2012 (manuel de reference, annexe P) pour l'essentiel}
{ Un nom (Name) couvre les appels, indices, tranches, conversions,     }
{ attributs et selections : la distinction est faite par l'analyse     }
{ semantique. Les specifications d'aspects (with X => ...) et les      }
{ clauses de representation sont lues puis ignorees.                   }
{ ==================================================================== }

Var
  TP : LongInt;            { jeton courant }
  ParseFile : LongInt;
  PrefixOut : PNode;       { prefixe d'un nom developpe (A.B de A.B.C) }

Function Tk : LongInt;
Begin
  Tk := TokK^[TP];
End;

Function TkAt(I : LongInt) : LongInt; Register;
Begin
  If TP + I < TokCnt Then TkAt := TokK^[TP + I] Else TkAt := T_EOF;
End;

Procedure Next;
Begin
  If TokK^[TP] <> T_EOF Then Inc(TP);
End;

Function TokText(K : LongInt) : String;
Begin
  Case K Of
    T_EOF : TokText := 'fin du fichier';
    T_ID : TokText := 'identificateur';
    T_INT, T_REAL : TokText := 'nombre';
    T_CHAR : TokText := 'caract' + #138 + 're';
    T_STR : TokText := 'cha' + #140 + 'ne';
    T_AMP : TokText := '&'; T_TICK : TokText := ''''; T_LPAR : TokText := '(';
    T_RPAR : TokText := ')'; T_STAR : TokText := '*'; T_PLUS : TokText := '+';
    T_COMMA : TokText := ','; T_MINUS : TokText := '-'; T_DOT : TokText := '.';
    T_SLASH : TokText := '/'; T_COLON : TokText := ':'; T_SEMI : TokText := ';';
    T_LT : TokText := '<'; T_EQ : TokText := '='; T_GT : TokText := '>';
    T_BAR : TokText := '|'; T_ARROW : TokText := '=>'; T_DOTDOT : TokText := '..';
    T_EXPON : TokText := '**'; T_ASSIGN : TokText := ':='; T_NE : TokText := '/=';
    T_GE : TokText := '>='; T_LE : TokText := '<='; T_LLAB : TokText := '<<';
    T_RLAB : TokText := '>>'; T_BOX : TokText := '<>';
    T_LBRACK : TokText := '['; T_RBRACK : TokText := ']'; T_AT : TokText := '@';
  Else
    If (K > KW_FIRST) And (K <= KW_FIRST + KW_COUNT) Then TokText := LoStr(KW_NAMES[K - KW_FIRST])
    Else TokText := '?';
  End;
End;

Function CurText : String;
Begin
  Case Tk Of
    T_ID : CurText := '''' + DispOf(TokN^[TP]) + '''';
    T_INT : CurText := I64Str(TokV^[TP]);
    T_STR : CurText := '"' + SLitStr(TokN^[TP]) + '"';
  Else
    CurText := '''' + TokText(Tk) + '''';
  End;
End;

Procedure PErr(Const Msg : String);
Begin
  ErrorAt(TokLn^[TP], TokCl^[TP], Msg);
End;

Procedure Expect(K : LongInt); Register;
Begin
  If Tk = K Then Next
  Else
  Begin
    { le ; manquant est signale a la fin du jeton precedent }
    If (K = T_SEMI) And (TP > 0) Then
      ErrorAt(TokLn^[TP - 1], TokCl^[TP - 1], '''' + TokText(K) + ''' attendu')
    Else
      PErr('''' + TokText(K) + ''' attendu au lieu de ' + CurText);
  End;
End;

Function Accept(K : LongInt) : Boolean; Register;
Begin
  If Tk = K Then Begin Next; Accept := True; End Else Accept := False;
End;

Function NodeHere(K : LongInt) : PNode; Register;
Begin
  NodeHere := NewNode(K, TokLn^[TP], TokCl^[TP]);
End;

Function ExpectId : LongInt;
Begin
  If Tk = T_ID Then Begin ExpectId := TokN^[TP]; Next; End
  Else Begin PErr('identificateur attendu au lieu de ' + CurText); ExpectId := 0; If Tk <> T_EOF Then Next; End;
End;

{ saute jusqu'au ; (reprise apres erreur) }
Procedure SkipToSemi;
Var D : LongInt;
Begin
  D := 0;
  While (Tk <> T_EOF) And Not ((Tk = T_SEMI) And (D = 0)) Do
  Begin
    If Tk = T_LPAR Then Inc(D) Else If (Tk = T_RPAR) And (D > 0) Then Dec(D);
    Next;
  End;
  Accept(T_SEMI);
End;

Function ParseExpr : PNode; Forward;
Function ParseName : PNode; Forward;
Function ParseSubInd : PNode; Forward;
Function ParseDeclPart(Var Stop : Boolean) : PNode; Forward;
Function ParseStmts : PNode; Forward;
Function ParseSubSpec : PNode; Forward;
Function ParseDiscrete : PNode; Forward;
Function ParseAggOrParen : PNode; Forward;
Function ParseElem : PNode; Forward;

{ fin "end [nom] ;" }
Procedure ParseEndName;
Begin
  If Tk = T_ID Then
  Begin
    Next;
    While (Tk = T_DOT) And (TkAt(1) = T_ID) Do Begin Next; Next; End;
  End
  Else If Tk = T_STR Then Next;
  Expect(T_SEMI);
End;

{ specification d'aspects : with A [=> expr], B ... (ignoree) }
Procedure SkipAspects;
Begin
  If Tk <> K_WITH Then Exit;
  Next;
  Repeat
    If Tk = T_ID Then Next Else If (Tk > KW_FIRST) Then Next;
    If Tk = T_TICK Then Begin Next; Next; End;
    If Accept(T_ARROW) Then ParseExpr;
  Until Not Accept(T_COMMA);
End;

{ ---------------- noms et expressions ---------------- }

Function OpSymName(Lit : LongInt) : LongInt;
Begin
  OpSymName := NameId('"' + UpStr(SLitStr(Lit)) + '"');
End;

{ ( association, association... ) : arguments, indices, agregat }
Function ParseAssocList : PNode;
Var H, T, A, C, CH, CT, E : PNode;
Begin
  H := Nil; T := Nil;
  { argument unique : expression conditionnelle ou quantifiee (Ada 2012) }
  If (Tk = T_LPAR) And ((TkAt(1) = K_IF) Or (TkAt(1) = K_CASE) Or ((TkAt(1) = K_FOR) And ((TkAt(2) = K_ALL) Or (TkAt(2) = K_SOME)))) Then
  Begin
    A := NodeHere(NK_ASSOC);
    A^.A := ParseAggOrParen;
    ParseAssocList := A;
    Exit;
  End;
  Expect(T_LPAR);
  Repeat
    A := NodeHere(NK_ASSOC);
    CH := Nil; CT := Nil;
    { choix ou valeur }
    Repeat
      If Tk = K_OTHERS Then Begin E := NodeHere(NK_OTHERS); Next; End
      Else E := ParseElem;
      If (Tk = T_BAR) Or (Tk = T_ARROW) Then
      Begin
        ListAdd(CH, CT, E);
        If Accept(T_BAR) Then Continue;
        Break;
      End
      Else
      Begin
        If CH = Nil Then Begin A^.A := E; E := Nil; End
        Else ListAdd(CH, CT, E);
        Break;
      End;
    Until False;
    If Accept(T_ARROW) Then
    Begin
      A^.L := CH;
      If Tk = T_BOX Then Begin A^.A := NodeHere(NK_BOX); Next; End
      Else A^.A := ParseExpr;
    End
    Else If CH <> Nil Then PErr('''=>'' attendu');
    ListAdd(H, T, A);
  Until Not Accept(T_COMMA);
  Expect(T_RPAR);
  ParseAssocList := H;
End;

Function ParseName : PNode;
Var N, P : PNode;
Begin
  Case Tk Of
    T_ID : Begin N := NodeHere(NK_ID); N^.N := TokN^[TP]; Next; End;
    T_STR :
      Begin
        { symbole d'operateur "+" utilise comme nom }
        N := NodeHere(NK_ID); N^.N := OpSymName(TokN^[TP]); N^.Op := 1;
        Next;
      End;
    T_CHAR : Begin N := NodeHere(NK_CHAR); N^.IV := TokV^[TP]; Next; End;
  Else
    PErr('nom attendu au lieu de ' + CurText);
    N := NodeHere(NK_ID);
    If Tk <> T_EOF Then Next;
    ParseName := N;
    Exit;
  End;
  Repeat
    If Tk = T_DOT Then
    Begin
      Next;
      If Tk = K_ALL Then
      Begin
        P := NodeHere(NK_DEREF); Next; P^.A := N; N := P;
      End
      Else If Tk = T_STR Then
      Begin
        P := NodeHere(NK_SEL); P^.N := OpSymName(TokN^[TP]); Next; P^.A := N; N := P;
      End
      Else If Tk = T_CHAR Then
      Begin
        P := NodeHere(NK_SEL); P^.N := 0; P^.IV := TokV^[TP]; P^.Op := 2; Next; P^.A := N; N := P;
      End
      Else
      Begin
        P := NodeHere(NK_SEL); P^.N := ExpectId; P^.A := N; N := P;
      End;
    End
    Else If Tk = T_TICK Then
    Begin
      If TkAt(1) = T_LPAR Then
      Begin
        { expression qualifiee T'(...) }
        P := NodeHere(NK_QUAL); Next;
        P^.A := N;
        P^.B := ParseAggOrParen;
        N := P;
      End
      Else
      Begin
        P := NodeHere(NK_ATTR); Next;
        If Tk = T_ID Then Begin P^.N := TokN^[TP]; Next; End
        Else If Tk = K_RANGE Then Begin P^.N := NameId('RANGE'); Next; End
        Else If Tk = K_DIGITS Then Begin P^.N := NameId('DIGITS'); Next; End
        Else If Tk = K_DELTA Then Begin P^.N := NameId('DELTA'); Next; End
        Else If Tk = K_ACCESS Then Begin P^.N := NameId('ACCESS'); Next; End
        Else If Tk = K_MOD Then Begin P^.N := NameId('MOD'); Next; End
        Else PErr('attribut attendu');
        P^.A := N;
        { arguments d'attribut : 'First(2), 'Image(X), 'Range(2) }
        If (Tk = T_LPAR) Then P^.L := ParseAssocList;
        N := P;
      End;
    End
    Else If Tk = T_LPAR Then
    Begin
      P := NodeHere(NK_APPLY);
      P^.A := N;
      P^.L := ParseAssocList;
      N := P;
    End
    Else Break;
  Until False;
  ParseName := N;
End;

Function ParseAggOrParen : PNode;
Var N, A, H, T, E, CH, CT : PNode; Ln, Cl : LongInt;
Begin
  Ln := TokLn^[TP]; Cl := TokCl^[TP];
  Expect(T_LPAR);
  { (null record) }
  If (Tk = K_NULL) And (TkAt(1) = K_RECORD) Then
  Begin
    Next; Next; Expect(T_RPAR);
    N := NewNode(NK_AGG, Ln, Cl); N^.Op := 1;
    ParseAggOrParen := N;
    Exit;
  End;
  { expression conditionnelle }
  If Tk = K_IF Then
  Begin
    Next;
    N := NewNode(NK_IFX, Ln, Cl);
    E := N;
    E^.A := ParseExpr; Expect(K_THEN); E^.B := ParseExpr;
    While Tk = K_ELSIF Do
    Begin
      A := NodeHere(NK_IFX); Next;
      A^.A := ParseExpr; Expect(K_THEN); A^.B := ParseExpr;
      E^.C := A; E := A;
    End;
    If Accept(K_ELSE) Then E^.C := ParseExpr;
    Expect(T_RPAR);
    ParseAggOrParen := N;
    Exit;
  End;
  If Tk = K_CASE Then
  Begin
    Next;
    N := NewNode(NK_CASEX, Ln, Cl);
    N^.A := ParseExpr;
    Expect(K_IS);
    H := Nil; T := Nil;
    Repeat
      A := NodeHere(NK_WHEN);
      Expect(K_WHEN);
      CH := Nil; CT := Nil;
      Repeat
        If Tk = K_OTHERS Then Begin E := NodeHere(NK_OTHERS); Next; End Else E := ParseDiscrete;
        ListAdd(CH, CT, E);
      Until Not Accept(T_BAR);
      A^.L := CH;
      Expect(T_ARROW);
      A^.B := ParseExpr;
      ListAdd(H, T, A);
    Until Not Accept(T_COMMA);
    N^.L := H;
    Expect(T_RPAR);
    ParseAggOrParen := N;
    Exit;
  End;
  If (Tk = K_FOR) And ((TkAt(1) = K_ALL) Or (TkAt(1) = K_SOME)) Then
  Begin
    Next;
    N := NewNode(NK_QUANT, Ln, Cl);
    If Tk = K_ALL Then N^.Op := 1 Else N^.Op := 2;
    Next;
    A := NodeHere(NK_FORSPEC);
    A^.N := ExpectId;
    If Accept(K_OF) Then A^.F := 1 Else Expect(K_IN);
    If Accept(K_REVERSE) Then A^.Op := 1;
    A^.A := ParseDiscrete;
    N^.A := A;
    Expect(T_ARROW);
    N^.B := ParseExpr;
    Expect(T_RPAR);
    ParseAggOrParen := N;
    Exit;
  End;
  N := NewNode(NK_AGG, Ln, Cl);
  H := Nil; T := Nil;
  { premier element : peut etre l'ancetre d'un agregat d'extension }
  If Tk <> K_OTHERS Then
  Begin
    E := ParseElem;
    If Tk = K_WITH Then
    Begin
      Next;
      N^.A := E;
      If (Tk = K_NULL) And (TkAt(1) = K_RECORD) Then
      Begin
        Next; Next; Expect(T_RPAR); ParseAggOrParen := N; Exit;
      End;
      E := Nil;
    End
    Else If Tk = T_RPAR Then
    Begin
      { expression entre parentheses }
      Next;
      A := NewNode(NK_PAREN, Ln, Cl); A^.A := E;
      ParseAggOrParen := A;
      Exit;
    End;
  End
  Else E := Nil;
  Repeat
    A := NodeHere(NK_ASSOC);
    CH := Nil; CT := Nil;
    Repeat
      If E = Nil Then
      Begin
        If Tk = K_OTHERS Then Begin E := NodeHere(NK_OTHERS); Next; End
        Else E := ParseElem;
      End;
      If (Tk = T_BAR) Or (Tk = T_ARROW) Then
      Begin
        ListAdd(CH, CT, E); E := Nil;
        If Accept(T_BAR) Then Continue;
        Break;
      End
      Else
      Begin
        A^.A := E; E := Nil;
        Break;
      End;
    Until False;
    If Accept(T_ARROW) Then
    Begin
      A^.L := CH;
      If Tk = T_BOX Then Begin A^.A := NodeHere(NK_BOX); Next; End
      Else A^.A := ParseExpr;
    End;
    ListAdd(H, T, A);
  Until Not Accept(T_COMMA);
  Expect(T_RPAR);
  N^.L := H;
  ParseAggOrParen := N;
End;

Function ParsePrimary : PNode;
Var N : PNode;
Begin
  Case Tk Of
    T_INT : Begin N := NodeHere(NK_INT); N^.IV := TokV^[TP]; Next; End;
    T_REAL : Begin N := NodeHere(NK_REAL); N^.FV := TokR^[TP]; Next; End;
    K_NULL : Begin N := NodeHere(NK_NULL); Next; End;
    T_STR :
      Begin
        If TkAt(1) = T_LPAR Then N := ParseName   { "+"(A, B) }
        Else Begin N := NodeHere(NK_STR); N^.N := TokN^[TP]; Next; End;
      End;
    T_LPAR : N := ParseAggOrParen;
    K_NEW :
      Begin
        N := NodeHere(NK_ALLOC); Next;
        N^.A := ParseName;
        If N^.A^.K = NK_QUAL Then N^.Op := 1
        Else
        Begin
          { new T [contrainte] }
          If Tk = K_RANGE Then
          Begin
            Next;
            N^.B := ParseDiscrete;
          End;
        End;
      End;
    T_AT : Begin N := NodeHere(NK_TARGET); Next; End;
    K_RAISE :
      Begin
        N := NodeHere(NK_RAISEX); Next;
        N^.A := ParseName;
        If Accept(K_WITH) Then N^.B := ParseExpr;
      End;
    T_ID, T_CHAR : N := ParseName;
  Else
    PErr('expression attendue au lieu de ' + CurText);
    N := NodeHere(NK_INT);
    If Not (Tk In [T_SEMI, T_RPAR, T_EOF]) Then Next;
  End;
  ParsePrimary := N;
End;

Function MkBin(Op : LongInt; A, B : PNode; Ln, Cl : LongInt) : PNode;
Var N : PNode;
Begin
  N := NewNode(NK_BIN, Ln, Cl);
  N^.Op := Op; N^.A := A; N^.B := B;
  MkBin := N;
End;

Function ParseFactor : PNode;
Var N, P : PNode; Ln, Cl : LongInt;
Begin
  Ln := TokLn^[TP]; Cl := TokCl^[TP];
  If Tk = K_ABS Then
  Begin
    Next; N := NewNode(NK_UN, Ln, Cl); N^.Op := OP_ABS; N^.A := ParsePrimary;
  End
  Else If Tk = K_NOT Then
  Begin
    Next; N := NewNode(NK_UN, Ln, Cl); N^.Op := OP_NOT; N^.A := ParsePrimary;
  End
  Else
  Begin
    N := ParsePrimary;
    If Tk = T_EXPON Then
    Begin
      Ln := TokLn^[TP]; Cl := TokCl^[TP];
      Next;
      P := ParsePrimary;
      N := MkBin(OP_POW, N, P, Ln, Cl);
    End;
  End;
  ParseFactor := N;
End;

Function ParseTerm : PNode;
Var N : PNode; Op, Ln, Cl : LongInt;
Begin
  N := ParseFactor;
  Repeat
    Case Tk Of
      T_STAR : Op := OP_MUL;
      T_SLASH : Op := OP_DIV;
      K_MOD : Op := OP_MOD;
      K_REM : Op := OP_REM;
    Else Break;
    End;
    Ln := TokLn^[TP]; Cl := TokCl^[TP];
    Next;
    N := MkBin(Op, N, ParseFactor, Ln, Cl);
  Until False;
  ParseTerm := N;
End;

Function ParseSimple : PNode;
Var N, U : PNode; Op, Ln, Cl : LongInt;
Begin
  Ln := TokLn^[TP]; Cl := TokCl^[TP];
  If (Tk = T_MINUS) Or (Tk = T_PLUS) Then
  Begin
    If Tk = T_MINUS Then Op := OP_NEG Else Op := OP_PLUS;
    Next;
    U := NewNode(NK_UN, Ln, Cl); U^.Op := Op;
    U^.A := ParseTerm;
    N := U;
  End
  Else N := ParseTerm;
  Repeat
    Case Tk Of
      T_PLUS : Op := OP_ADD;
      T_MINUS : Op := OP_SUB;
      T_AMP : Op := OP_CAT;
    Else Break;
    End;
    Ln := TokLn^[TP]; Cl := TokCl^[TP];
    Next;
    N := MkBin(Op, N, ParseTerm, Ln, Cl);
  Until False;
  ParseSimple := N;
End;

{ intervalle discret : expression, A .. B, T range A .. B, T'Range }
Function ParseDiscrete : PNode;
Var N, R : PNode;
Begin
  N := ParseSimple;
  If Tk = T_DOTDOT Then
  Begin
    R := NodeHere(NK_RANGE); Next;
    R^.A := N; R^.B := ParseSimple;
    ParseDiscrete := R;
    Exit;
  End;
  If Tk = K_RANGE Then
  Begin
    { indication de sous-type T range A .. B }
    R := NodeHere(NK_SUBIND); Next;
    R^.A := N;
    If Tk = T_BOX Then Begin Next; R^.K := NK_BOXIDX; End
    Else R^.B := ParseDiscrete;
    ParseDiscrete := R;
    Exit;
  End;
  ParseDiscrete := N;
End;

Function ParseRelation : PNode;
Var N, M, H, T, E : PNode; Op, Ln, Cl : LongInt;
Begin
  N := ParseSimple;
  If (Tk = T_DOTDOT) Then
  Begin
    { intervalle (contexte de choix) }
    M := NodeHere(NK_RANGE); Next;
    M^.A := N; M^.B := ParseSimple;
    ParseRelation := M;
    Exit;
  End;
  Ln := TokLn^[TP]; Cl := TokCl^[TP];
  If (Tk = K_IN) Or ((Tk = K_NOT) And (TkAt(1) = K_IN)) Then
  Begin
    M := NewNode(NK_MEMB, Ln, Cl);
    If Tk = K_NOT Then Begin M^.Op := 1; Next; End;
    Next;
    M^.A := N;
    H := Nil; T := Nil;
    Repeat
      E := ParseDiscrete;
      ListAdd(H, T, E);
    Until Not Accept(T_BAR);
    M^.L := H;
    ParseRelation := M;
    Exit;
  End;
  Case Tk Of
    T_EQ : Op := OP_EQ;
    T_NE : Op := OP_NE;
    T_LT : Op := OP_LT;
    T_LE : Op := OP_LE;
    T_GT : Op := OP_GT;
    T_GE : Op := OP_GE;
  Else Op := 0;
  End;
  If Op <> 0 Then
  Begin
    Next;
    N := MkBin(Op, N, ParseSimple, Ln, Cl);
  End;
  ParseRelation := N;
End;

Function ParseExpr : PNode;
Var N : PNode; Op, Ln, Cl : LongInt;
Begin
  N := ParseRelation;
  Repeat
    Ln := TokLn^[TP]; Cl := TokCl^[TP];
    If Tk = K_AND Then
    Begin
      Next;
      If Accept(K_THEN) Then Op := OP_ANDTHEN Else Op := OP_AND;
    End
    Else If Tk = K_OR Then
    Begin
      Next;
      If Accept(K_ELSE) Then Op := OP_ORELSE Else Op := OP_OR;
    End
    Else If Tk = K_XOR Then Begin Next; Op := OP_XOR; End
    Else Break;
    N := MkBin(Op, N, ParseRelation, Ln, Cl);
  Until False;
  ParseExpr := N;
End;

{ element d'agregat, argument ou choix : expression, intervalle ou T range A .. B }
Function ParseElem : PNode;
Var N, R : PNode;
Begin
  N := ParseExpr;
  If Tk = K_RANGE Then
  Begin
    R := NodeHere(NK_SUBIND); Next;
    R^.A := N;
    If Tk = T_BOX Then Begin Next; R^.K := NK_BOXIDX; End
    Else R^.B := ParseDiscrete;
    N := R;
  End;
  ParseElem := N;
End;

{ ---------------- indications de sous-type ---------------- }

Function ParseAccessDef : PNode;
Var N : PNode;
Begin
  { apres "access" }
  N := NodeHere(NK_ACCDEF);
  If Tk = K_PROTECTED Then Next;
  If (Tk = K_PROCEDURE) Or (Tk = K_FUNCTION) Then
  Begin
    N^.Op := 1;
    N^.A := ParseSubSpec;
  End
  Else
  Begin
    If Accept(K_ALL) Then N^.F := N^.F Or 1
    Else If Accept(K_CONSTANT) Then N^.F := N^.F Or 2;
    N^.A := ParseName;
  End;
  ParseAccessDef := N;
End;

Function ParseSubInd : PNode;
Var N : PNode;
Begin
  If (Tk = K_NOT) And (TkAt(1) = K_NULL) Then Begin Next; Next; End;
  If Tk = K_ACCESS Then
  Begin
    Next;
    ParseSubInd := ParseAccessDef;
    Exit;
  End;
  N := NodeHere(NK_SUBIND);
  N^.A := ParseName;
  If Tk = K_RANGE Then
  Begin
    Next;
    N^.B := ParseDiscrete;
  End
  Else If (Tk = K_DIGITS) Or (Tk = K_DELTA) Then
  Begin
    N^.B := NodeHere(NK_DIGCONS);
    Next;
    N^.B^.A := ParseSimple;
    If Accept(K_RANGE) Then N^.B^.B := ParseDiscrete;
  End;
  ParseSubInd := N;
End;

{ ---------------- definitions de types ---------------- }

Function ParseComponents(Terminator : LongInt) : PNode; Forward;

Function ParseVariantPart : PNode;
Var N, V, H, T, CH, CT, E : PNode;
Begin
  N := NodeHere(NK_VARPART);
  Expect(K_CASE);
  N^.N := ExpectId;
  Expect(K_IS);
  H := Nil; T := Nil;
  While Tk = K_WHEN Do
  Begin
    V := NodeHere(NK_VARIANT); Next;
    CH := Nil; CT := Nil;
    Repeat
      If Tk = K_OTHERS Then Begin E := NodeHere(NK_OTHERS); Next; End Else E := ParseDiscrete;
      ListAdd(CH, CT, E);
    Until Not Accept(T_BAR);
    V^.L := CH;
    Expect(T_ARROW);
    V^.B := ParseComponents(K_WHEN);
    ListAdd(H, T, V);
  End;
  N^.L := H;
  Expect(K_END); Expect(K_CASE); Expect(T_SEMI);
  ParseVariantPart := N;
End;

{ composants d'un article jusqu'a "end" (ou "when" dans une variante) }
Function ParseComponents(Terminator : LongInt) : PNode;
Var H, T, C, NH, NT, Nm : PNode;
Begin
  H := Nil; T := Nil;
  While (Tk <> K_END) And (Tk <> T_EOF) And Not ((Terminator = K_WHEN) And (Tk = K_WHEN)) Do
  Begin
    If Tk = K_NULL Then Begin Next; Expect(T_SEMI); Continue; End;
    If Tk = K_CASE Then Begin ListAdd(H, T, ParseVariantPart); Continue; End;
    If Tk = K_PRAGMA Then Begin SkipToSemi; Continue; End;
    If Tk = K_FOR Then Begin SkipToSemi; Continue; End;
    C := NodeHere(NK_COMP);
    NH := Nil; NT := Nil;
    Repeat
      Nm := NodeHere(NK_ID); Nm^.N := ExpectId;
      ListAdd(NH, NT, Nm);
    Until Not Accept(T_COMMA);
    C^.L := NH;
    Expect(T_COLON);
    If Accept(K_ALIASED) Then C^.F := 1;
    If Tk = K_ARRAY Then
    Begin
      PErr('type tableau anonyme interdit pour un composant');
      SkipToSemi; Continue;
    End;
    C^.A := ParseSubInd;
    If Accept(T_ASSIGN) Then C^.B := ParseExpr;
    SkipAspects;
    Expect(T_SEMI);
    ListAdd(H, T, C);
  End;
  ParseComponents := H;
End;

Function ParseRecordDef(Flags : LongInt) : PNode;
Var N : PNode;
Begin
  N := NodeHere(NK_TD_RECORD);
  N^.F := Flags;
  If (Tk = K_NULL) And (TkAt(1) = K_RECORD) Then
  Begin
    Next; Next;
    N^.F := N^.F Or 8;
  End
  Else
  Begin
    Expect(K_RECORD);
    N^.L := ParseComponents(0);
    Expect(K_END); Expect(K_RECORD);
  End;
  ParseRecordDef := N;
End;

Function ParseArrayDef : PNode;
Var N, H, T, E : PNode;
Begin
  N := NodeHere(NK_TD_ARRAY);
  Expect(K_ARRAY);
  Expect(T_LPAR);
  H := Nil; T := Nil;
  Repeat
    E := ParseDiscrete;
    ListAdd(H, T, E);
  Until Not Accept(T_COMMA);
  Expect(T_RPAR);
  N^.L := H;
  Expect(K_OF);
  If Accept(K_ALIASED) Then N^.F := 1;
  N^.A := ParseSubInd;
  ParseArrayDef := N;
End;

Function ParseTypeDef : PNode;
Var N, H, T, E : PNode; Fl : LongInt;
Begin
  Fl := 0;
  Case Tk Of
    T_LPAR :
      Begin
        N := NodeHere(NK_TD_ENUM); Next;
        H := Nil; T := Nil;
        Repeat
          If Tk = T_CHAR Then Begin E := NodeHere(NK_CHAR); E^.IV := TokV^[TP]; Next; End
          Else Begin E := NodeHere(NK_ID); E^.N := ExpectId; End;
          ListAdd(H, T, E);
        Until Not Accept(T_COMMA);
        Expect(T_RPAR);
        N^.L := H;
      End;
    K_RANGE :
      Begin
        N := NodeHere(NK_TD_INT); Next;
        N^.A := ParseSimple; Expect(T_DOTDOT); N^.B := ParseSimple;
      End;
    K_MOD :
      Begin
        N := NodeHere(NK_TD_MOD); Next;
        N^.A := ParseExpr;
      End;
    K_DIGITS :
      Begin
        N := NodeHere(NK_TD_FLOAT); Next;
        N^.A := ParseSimple;
        If Accept(K_RANGE) Then N^.B := ParseDiscrete;
      End;
    K_DELTA :
      Begin
        N := NodeHere(NK_TD_FIXED); Next;
        N^.A := ParseSimple;
        If Accept(K_DIGITS) Then N^.C := ParseSimple;
        If Accept(K_RANGE) Then N^.B := ParseDiscrete;
      End;
    K_ARRAY : N := ParseArrayDef;
    K_ACCESS :
      Begin
        Next;
        N := ParseAccessDef;
        If N^.Op = 1 Then N^.K := NK_TD_ACCSUB Else N^.K := NK_TD_ACCESS;
      End;
    K_NOT :
      Begin
        Next; Expect(K_NULL); Expect(K_ACCESS);
        N := ParseAccessDef;
        If N^.Op = 1 Then N^.K := NK_TD_ACCSUB Else N^.K := NK_TD_ACCESS;
      End;
  Else
    { [abstract] [tagged] [limited] record / private / new / interface }
    Repeat
      If Accept(K_ABSTRACT) Then Fl := Fl Or 4
      Else If Accept(K_TAGGED) Then Fl := Fl Or 1
      Else If Accept(K_LIMITED) Then Fl := Fl Or 2
      Else If Accept(K_SYNCHRONIZED) Then Fl := Fl Or 2
      Else If (Tk = T_ID) And (NameOf(TokN^[TP]) = 'TASK') Then Next
      Else Break;
    Until False;
    If (Tk = K_RECORD) Or ((Tk = K_NULL) And (TkAt(1) = K_RECORD)) Then N := ParseRecordDef(Fl)
    Else If Tk = K_PRIVATE Then
    Begin
      N := NodeHere(NK_TD_PRIVATE); Next; N^.F := Fl;
    End
    Else If Tk = K_INTERFACE Then
    Begin
      N := NodeHere(NK_TD_INTERFACE); Next; N^.F := Fl;
      H := Nil; T := Nil;
      While Accept(K_AND) Do ListAdd(H, T, ParseName);
      N^.L := H;
    End
    Else If Tk = K_NEW Then
    Begin
      N := NodeHere(NK_TD_DERIVED); Next;
      N^.F := 0;
      If Fl And 4 <> 0 Then N^.F := N^.F Or 2;
      If Fl And 2 <> 0 Then N^.F := N^.F Or 4;
      N^.A := ParseSubInd;
      H := Nil; T := Nil;
      While (Tk = K_AND) Do Begin Next; ListAdd(H, T, ParseName); End;
      N^.L := H;
      If Tk = K_WITH Then
      Begin
        Next;
        If Accept(K_PRIVATE) Then N^.F := N^.F Or 1
        Else N^.B := ParseRecordDef(1);
      End;
    End
    Else
    Begin
      PErr('d' + #130 + 'finition de type attendue au lieu de ' + CurText);
      N := NodeHere(NK_TD_INT);
      SkipToSemi;
      Dec(TP);
    End;
  End;
  ParseTypeDef := N;
End;

{ partie discriminants ( D : T [:= expr] ; ... ) ou (<>) }
Function ParseDiscrPart(Var Unknown : Boolean) : PNode;
Var H, T, D, NH, NT, Nm : PNode;
Begin
  H := Nil; T := Nil;
  Unknown := False;
  Expect(T_LPAR);
  If Tk = T_BOX Then
  Begin
    Next; Expect(T_RPAR); Unknown := True;
    ParseDiscrPart := Nil;
    Exit;
  End;
  Repeat
    D := NodeHere(NK_DISCR);
    NH := Nil; NT := Nil;
    Repeat
      Nm := NodeHere(NK_ID); Nm^.N := ExpectId;
      ListAdd(NH, NT, Nm);
    Until Not Accept(T_COMMA);
    D^.L := NH;
    Expect(T_COLON);
    D^.A := ParseSubInd;
    If D^.A^.K = NK_ACCDEF Then D^.Op := PM_ACCESS;
    If Accept(T_ASSIGN) Then D^.B := ParseExpr;
    ListAdd(H, T, D);
  Until Not Accept(T_SEMI);
  Expect(T_RPAR);
  ParseDiscrPart := H;
End;

Function ParseTypeDecl : PNode;
Var N : PNode; Unk : Boolean;
Begin
  N := NodeHere(NK_TYPEDECL);
  Expect(K_TYPE);
  N^.N := ExpectId;
  If Tk = T_LPAR Then
  Begin
    N^.L := ParseDiscrPart(Unk);
    If Unk Then N^.F := N^.F Or 16;
  End;
  If Tk = T_SEMI Then
  Begin
    { type incomplet }
    Next;
    N^.A := NewNode(NK_INCOMPLETE, N^.Ln, N^.Cl);
    ParseTypeDecl := N;
    Exit;
  End;
  If Tk = K_IS Then Next Else Expect(K_IS);
  If (Tk = K_TAGGED) And (TkAt(1) = T_SEMI) Then
  Begin
    Next; Next;
    N^.A := NewNode(NK_INCOMPLETE, N^.Ln, N^.Cl);
    N^.A^.F := 1;
    ParseTypeDecl := N;
    Exit;
  End;
  N^.A := ParseTypeDef;
  SkipAspects;
  Expect(T_SEMI);
  ParseTypeDecl := N;
End;

{ ---------------- sous-programmes ---------------- }

Function ParseParams : PNode;
Var H, T, P, NH, NT, Nm : PNode;
Begin
  H := Nil; T := Nil;
  Expect(T_LPAR);
  Repeat
    P := NodeHere(NK_PARAM);
    NH := Nil; NT := Nil;
    Repeat
      Nm := NodeHere(NK_ID); Nm^.N := ExpectId;
      ListAdd(NH, NT, Nm);
    Until Not Accept(T_COMMA);
    P^.L := NH;
    Expect(T_COLON);
    If Accept(K_ALIASED) Then P^.F := 1;
    P^.Op := PM_IN;
    If Accept(K_IN) Then
    Begin
      If Accept(K_OUT) Then P^.Op := PM_INOUT;
    End
    Else If Accept(K_OUT) Then P^.Op := PM_OUT;
    P^.A := ParseSubInd;
    If P^.A^.K = NK_ACCDEF Then P^.Op := PM_ACCESS;
    If Accept(T_ASSIGN) Then P^.B := ParseExpr;
    ListAdd(H, T, P);
  Until Not Accept(T_SEMI);
  Expect(T_RPAR);
  ParseParams := H;
End;

{ nom de sous-programme ou de paquetage, eventuellement developpe (A.B.C) }
Function ParseDesignator(S : PNode) : LongInt;
Var P : PNode; N : LongInt;
Begin
  If Tk = T_STR Then Begin N := OpSymName(TokN^[TP]); Next; ParseDesignator := N; Exit; End;
  N := ExpectId;
  P := Nil;
  While (Tk = T_DOT) Do
  Begin
    Next;
    If P = Nil Then Begin P := NodeHere(NK_ID); P^.N := N; End
    Else Begin S := NodeHere(NK_SEL); S^.A := P; S^.N := N; P := S; End;
    If Tk = T_STR Then Begin N := OpSymName(TokN^[TP]); Next; End Else N := ExpectId;
  End;
  ParseDesignator := N;
  If P <> Nil Then PrefixOut := P;
End;

Function ParseSubSpec : PNode;
Var N : PNode;
Begin
  N := NodeHere(NK_SUBSPEC);
  If Tk = K_FUNCTION Then N^.Op := 1 Else N^.Op := 0;
  Next;
  PrefixOut := Nil;
  If (Tk = T_ID) Or (Tk = T_STR) Then N^.N := ParseDesignator(Nil);
  N^.D := PrefixOut;
  If Tk = T_LPAR Then N^.L := ParseParams;
  { instance de fonction generique : function F is new G (...) }
  If (N^.Op = 1) And Not ((Tk = K_IS) And (TkAt(1) = K_NEW)) Then
  Begin
    Expect(K_RETURN);
    N^.A := ParseSubInd;
  End;
  ParseSubSpec := N;
End;

Function ParseHandlers : PNode;
Var H, T, X, CH, CT, E : PNode;
Begin
  H := Nil; T := Nil;
  While Tk = K_WHEN Do
  Begin
    X := NodeHere(NK_HANDLER); Next;
    If (Tk = T_ID) And (TkAt(1) = T_COLON) Then Begin X^.N := TokN^[TP]; Next; Next; End;
    CH := Nil; CT := Nil;
    Repeat
      If Tk = K_OTHERS Then Begin E := NodeHere(NK_OTHERS); Next; End Else E := ParseName;
      ListAdd(CH, CT, E);
    Until Not Accept(T_BAR);
    X^.L := CH;
    Expect(T_ARROW);
    X^.B := ParseStmts;
    ListAdd(H, T, X);
  End;
  ParseHandlers := H;
End;

{ begin instructions [exception gestionnaires] end }
Procedure ParseBodyStmts(N : PNode);
Begin
  If Accept(K_BEGIN) Then
  Begin
    N^.B := ParseStmts;
    If Accept(K_EXCEPTION) Then N^.C := ParseHandlers;
  End;
  Expect(K_END);
End;

{ apres la specification : corps, renommage, instance, abstract, null, separate }
Function ParseSubRest(S : PNode) : PNode;
Var N, P : PNode; Stop : Boolean;
Begin
  If Tk = K_RENAMES Then
  Begin
    Next;
    N := NewNode(NK_RENAMESUB, S^.Ln, S^.Cl);
    N^.A := S; N^.B := ParseName;
    SkipAspects;
    Expect(T_SEMI);
    ParseSubRest := N; Exit;
  End;
  SkipAspects;
  If Tk = T_SEMI Then
  Begin
    Next;
    N := NewNode(NK_SUBDECL, S^.Ln, S^.Cl);
    N^.A := S;
    ParseSubRest := N; Exit;
  End;
  Expect(K_IS);
  If Tk = K_ABSTRACT Then
  Begin
    Next; SkipAspects; Expect(T_SEMI);
    N := NewNode(NK_SUBDECL, S^.Ln, S^.Cl); N^.A := S; N^.F := 1;
    ParseSubRest := N; Exit;
  End;
  If (Tk = K_NULL) And (TkAt(1) <> T_SEMI) Or (Tk = K_NULL) And (TkAt(1) = T_SEMI) Then
  Begin
    Next; SkipAspects; Expect(T_SEMI);
    N := NewNode(NK_SUBDECL, S^.Ln, S^.Cl); N^.A := S; N^.F := 2;
    ParseSubRest := N; Exit;
  End;
  If Tk = K_SEPARATE Then
  Begin
    Next; SkipAspects; Expect(T_SEMI);
    N := NewNode(NK_STUB, S^.Ln, S^.Cl); N^.A := S;
    ParseSubRest := N; Exit;
  End;
  If Tk = K_NEW Then
  Begin
    Next;
    N := NewNode(NK_INST, S^.Ln, S^.Cl);
    N^.Op := 1 + S^.Op;
    N^.N := S^.N; N^.D := S^.D;
    P := ParseName;
    If P^.K = NK_APPLY Then Begin N^.A := P^.A; N^.L := P^.L; End Else N^.A := P;
    SkipAspects;
    Expect(T_SEMI);
    ParseSubRest := N; Exit;
  End;
  If (Tk = T_LPAR) Then
  Begin
    { fonction expression : is (expr) }
    N := NewNode(NK_EXPRFN, S^.Ln, S^.Cl);
    N^.A := S;
    N^.B := ParseAggOrParen;
    If N^.B^.K = NK_PAREN Then N^.B := N^.B^.A;
    SkipAspects;
    Expect(T_SEMI);
    ParseSubRest := N; Exit;
  End;
  N := NewNode(NK_SUBBODY, S^.Ln, S^.Cl);
  N^.A := S;
  N^.L := ParseDeclPart(Stop);
  ParseBodyStmts(N);
  ParseEndName;
  ParseSubRest := N;
End;

{ ---------------- paquetages ---------------- }

Function ParsePackage : PNode;
Var N, P, S : PNode; Ln, Cl, Nm : LongInt; Stop : Boolean;
Begin
  Ln := TokLn^[TP]; Cl := TokCl^[TP];
  Expect(K_PACKAGE);
  If Accept(K_BODY) Then
  Begin
    N := NewNode(NK_PKGBODY, Ln, Cl);
    PrefixOut := Nil;
    N^.N := ParseDesignator(Nil);
    N^.D := PrefixOut;
    SkipAspects;
    Expect(K_IS);
    If Accept(K_SEPARATE) Then
    Begin
      Expect(T_SEMI);
      N^.K := NK_STUB; N^.Op := 1;
      ParsePackage := N; Exit;
    End;
    N^.L := ParseDeclPart(Stop);
    ParseBodyStmts(N);
    ParseEndName;
    ParsePackage := N;
    Exit;
  End;
  PrefixOut := Nil;
  Nm := ParseDesignator(Nil);
  P := PrefixOut;
  If Tk = K_RENAMES Then
  Begin
    Next;
    N := NewNode(NK_RENAMEPKG, Ln, Cl);
    N^.N := Nm; N^.D := P;
    N^.B := ParseName;
    SkipAspects;
    Expect(T_SEMI);
    ParsePackage := N; Exit;
  End;
  SkipAspects;
  Expect(K_IS);
  If Tk = K_NEW Then
  Begin
    Next;
    N := NewNode(NK_INST, Ln, Cl);
    N^.Op := 0; N^.N := Nm; N^.D := P;
    S := ParseName;
    If S^.K = NK_APPLY Then Begin N^.A := S^.A; N^.L := S^.L; End Else N^.A := S;
    SkipAspects;
    Expect(T_SEMI);
    ParsePackage := N; Exit;
  End;
  N := NewNode(NK_PKGSPEC, Ln, Cl);
  N^.N := Nm; N^.D := P;
  N^.L := ParseDeclPart(Stop);
  If Accept(K_PRIVATE) Then
  Begin
    N^.B := ParseDeclPart(Stop);
    N^.F := N^.F Or 1;
  End;
  Expect(K_END);
  ParseEndName;
  ParsePackage := N;
End;

{ ---------------- generiques ---------------- }

Function ParseGeneric : PNode;
Var N, H, T, F, D, NH, NT, Nm, S : PNode; Unk : Boolean;
Begin
  N := NodeHere(NK_GENERIC);
  Expect(K_GENERIC);
  H := Nil; T := Nil;
  While (Tk <> K_PROCEDURE) And (Tk <> K_FUNCTION) And (Tk <> K_PACKAGE) And (Tk <> T_EOF) Do
  Begin
    If Tk = K_PRAGMA Then Begin SkipToSemi; Continue; End;
    If Tk = K_USE Then Begin SkipToSemi; Continue; End;
    If Tk = K_TYPE Then
    Begin
      F := NodeHere(NK_GFTYPE); Next;
      F^.N := ExpectId;
      If Tk = T_LPAR Then
      Begin
        F^.L := ParseDiscrPart(Unk);
        If Unk Then F^.F := 16;
      End;
      Expect(K_IS);
      D := NodeHere(NK_GFDEF);
      F^.A := D;
      If Tk = T_LPAR Then Begin Next; Expect(T_BOX); Expect(T_RPAR); D^.Op := 2; End
      Else If (Tk = K_RANGE) And (TkAt(1) = T_BOX) Then Begin Next; Next; D^.Op := 3; End
      Else If (Tk = K_MOD) And (TkAt(1) = T_BOX) Then Begin Next; Next; D^.Op := 4; End
      Else If (Tk = K_DIGITS) And (TkAt(1) = T_BOX) Then Begin Next; Next; D^.Op := 5; End
      Else If (Tk = K_DELTA) And (TkAt(1) = T_BOX) Then
      Begin
        Next; Next; D^.Op := 6;
        If Accept(K_DIGITS) Then Expect(T_BOX);
      End
      Else If Tk = K_ARRAY Then Begin D^.Op := 7; D^.B := ParseArrayDef; End
      Else If (Tk = K_ACCESS) Or (Tk = K_NOT) Then
      Begin
        D^.Op := 8;
        If Tk = K_NOT Then Begin Next; Next; End;
        Next;
        D^.B := ParseAccessDef;
        If D^.B^.Op = 1 Then D^.B^.K := NK_TD_ACCSUB Else D^.B^.K := NK_TD_ACCESS;
      End
      Else
      Begin
        Repeat
          If Accept(K_ABSTRACT) Then D^.F := D^.F Or 4
          Else If Accept(K_TAGGED) Then D^.F := D^.F Or 1
          Else If Accept(K_LIMITED) Then D^.F := D^.F Or 2
          Else If Accept(K_SYNCHRONIZED) Then D^.F := D^.F Or 2
          Else Break;
        Until False;
        If Accept(K_PRIVATE) Then D^.Op := 1
        Else If Tk = K_NEW Then
        Begin
          Next;
          D^.Op := 9;
          D^.B := ParseSubInd;
          While Accept(K_AND) Do ParseName;
          If Accept(K_WITH) Then Expect(K_PRIVATE);
        End
        Else If Accept(K_INTERFACE) Then
        Begin
          D^.Op := 10;
          While Accept(K_AND) Do ParseName;
        End
        Else PErr('d' + #130 + 'finition de type g' + #130 + 'n' + #130 + 'rique attendue');
      End;
      SkipAspects;
      Expect(T_SEMI);
      ListAdd(H, T, F);
    End
    Else If Tk = K_WITH Then
    Begin
      Next;
      If Tk = K_PACKAGE Then
      Begin
        F := NodeHere(NK_GFPKG); Next;
        F^.N := ExpectId;
        Expect(K_IS); Expect(K_NEW);
        S := ParseName;
        If S^.K = NK_APPLY Then
        Begin
          F^.A := S^.A;
          If (S^.L <> Nil) And (S^.L^.A <> Nil) And (S^.L^.A^.K = NK_BOX) Then F^.Op := 1 Else F^.L := S^.L;
        End
        Else F^.A := S;
        SkipAspects;
        Expect(T_SEMI);
        ListAdd(H, T, F);
      End
      Else
      Begin
        F := NodeHere(NK_GFSUB);
        F^.A := ParseSubSpec;
        If Accept(K_IS) Then
        Begin
          If Accept(T_BOX) Then F^.Op := 1
          Else If Accept(K_NULL) Then F^.Op := 2
          Else If Accept(K_ABSTRACT) Then F^.Op := 3
          Else F^.B := ParseName;
        End;
        SkipAspects;
        Expect(T_SEMI);
        ListAdd(H, T, F);
      End;
    End
    Else If Tk = T_ID Then
    Begin
      { objet formel : A, B : [in [out]] T [:= defaut] ; }
      F := NodeHere(NK_OBJDECL);
      NH := Nil; NT := Nil;
      Repeat
        Nm := NodeHere(NK_ID); Nm^.N := ExpectId;
        ListAdd(NH, NT, Nm);
      Until Not Accept(T_COMMA);
      F^.L := NH;
      Expect(T_COLON);
      F^.Op := 0;
      If Accept(K_IN) Then Begin If Accept(K_OUT) Then F^.Op := 1; End
      Else If Accept(K_OUT) Then F^.Op := 1;
      F^.A := ParseSubInd;
      If Accept(T_ASSIGN) Then F^.B := ParseExpr;
      F^.F := 64;   { objet formel }
      SkipAspects;
      Expect(T_SEMI);
      ListAdd(H, T, F);
    End
    Else
    Begin
      PErr('param' + #138 + 'tre g' + #130 + 'n' + #130 + 'rique attendu au lieu de ' + CurText);
      SkipToSemi;
    End;
  End;
  N^.L := H;
  If Tk = K_PACKAGE Then N^.A := ParsePackage
  Else
  Begin
    S := ParseSubSpec;
    SkipAspects;
    Expect(T_SEMI);
    D := NewNode(NK_SUBDECL, S^.Ln, S^.Cl);
    D^.A := S;
    N^.A := D;
  End;
  ParseGeneric := N;
End;

{ ---------------- taches et objets proteges ---------------- }

Function ParseEntryDecl : PNode;
Var N, E : PNode;
Begin
  N := NodeHere(NK_ENTRYDECL);
  Expect(K_ENTRY);
  N^.N := ExpectId;
  If Tk = T_LPAR Then
  Begin
    { famille d'entrees (intervalle discret) ou parametres }
    If (TkAt(1) = T_ID) And ((TkAt(2) = T_COLON) Or (TkAt(2) = T_COMMA)) Then N^.L := ParseParams
    Else
    Begin
      Next;
      E := ParseDiscrete;
      N^.A := E;
      Expect(T_RPAR);
      If Tk = T_LPAR Then N^.L := ParseParams;
    End;
  End;
  SkipAspects;
  Expect(T_SEMI);
  ParseEntryDecl := N;
End;

Function ParseTaskOrProt(IsTask : Boolean) : PNode;
Var N, H, T, S : PNode; Ln, Cl : LongInt; Stop, Unk : Boolean;
Begin
  Ln := TokLn^[TP]; Cl := TokCl^[TP];
  Next;   { task / protected }
  If Accept(K_BODY) Then
  Begin
    If IsTask Then N := NewNode(NK_TASKBODY, Ln, Cl) Else N := NewNode(NK_PROTBODY, Ln, Cl);
    N^.N := ExpectId;
    SkipAspects;
    Expect(K_IS);
    If Accept(K_SEPARATE) Then
    Begin
      Expect(T_SEMI);
      PErr('corps s' + #130 + 'par' + #130 + ' de t' + #131 + 'che non pris en charge');
      ParseTaskOrProt := N; Exit;
    End;
    N^.L := ParseDeclPart(Stop);
    If IsTask Then ParseBodyStmts(N) Else Expect(K_END);
    ParseEndName;
    ParseTaskOrProt := N;
    Exit;
  End;
  If IsTask Then N := NewNode(NK_TASKDECL, Ln, Cl) Else N := NewNode(NK_PROTDECL, Ln, Cl);
  If Accept(K_TYPE) Then N^.Op := 1;
  N^.N := ExpectId;
  If Tk = T_LPAR Then N^.D := ParseDiscrPart(Unk);
  SkipAspects;
  If Accept(T_SEMI) Then Begin ParseTaskOrProt := N; Exit; End;
  Expect(K_IS);
  If Accept(K_NEW) Then
  Begin
    ParseName;
    While Accept(K_AND) Do ParseName;
    Expect(K_WITH);
  End;
  H := Nil; T := Nil;
  While (Tk <> K_END) And (Tk <> K_PRIVATE) And (Tk <> T_EOF) Do
  Begin
    If Tk = K_ENTRY Then ListAdd(H, T, ParseEntryDecl)
    Else If (Tk = K_PROCEDURE) Or (Tk = K_FUNCTION) Or (Tk = K_OVERRIDING) Or (Tk = K_NOT) Then
    Begin
      If Tk = K_NOT Then Next;
      Accept(K_OVERRIDING);
      S := ParseSubSpec;
      SkipAspects;
      Expect(T_SEMI);
      ListAdd(H, T, S);
    End
    Else If Tk = K_PRAGMA Then SkipToSemi
    Else Begin PErr('d' + #130 + 'claration d''entr' + #130 + 'e ou de sous-programme attendue'); SkipToSemi; End;
  End;
  N^.B := H;
  If Accept(K_PRIVATE) Then
  Begin
    H := Nil; T := Nil;
    While (Tk <> K_END) And (Tk <> T_EOF) Do
    Begin
      If Tk = K_ENTRY Then ListAdd(H, T, ParseEntryDecl)
      Else If (Tk = K_PROCEDURE) Or (Tk = K_FUNCTION) Then
      Begin
        S := ParseSubSpec; SkipAspects; Expect(T_SEMI); ListAdd(H, T, S);
      End
      Else If Tk = K_PRAGMA Then SkipToSemi
      Else ListAdd(H, T, ParseComponents(K_END));
    End;
    N^.C := H;
  End;
  Expect(K_END);
  ParseEndName;
  ParseTaskOrProt := N;
End;

Function ParseEntryBody : PNode;
Var N, F : PNode; Stop : Boolean;
Begin
  N := NodeHere(NK_ENTRYBODY);
  Expect(K_ENTRY);
  N^.N := ExpectId;
  If (Tk = T_LPAR) And (TkAt(1) = K_FOR) Then
  Begin
    Next; Next;
    F := NodeHere(NK_FORSPEC);
    F^.N := ExpectId;
    Expect(K_IN);
    F^.A := ParseDiscrete;
    Expect(T_RPAR);
    N^.D := F;
  End;
  If Tk = T_LPAR Then N^.L := ParseParams;
  Expect(K_WHEN);
  N^.A := ParseExpr;
  Expect(K_IS);
  N^.B := ParseDeclPart(Stop);   { declarations dans B^... (liste) }
  N^.F := 0;
  If Accept(K_BEGIN) Then
  Begin
    N^.D := ParseStmts;
    If Accept(K_EXCEPTION) Then N^.C := ParseHandlers;
  End;
  Expect(K_END);
  ParseEndName;
  ParseEntryBody := N;
End;

{ ---------------- declarations ---------------- }

Function ParseObjDecl : PNode;
Var N, NH, NT, Nm : PNode; Ln, Cl : LongInt;
Begin
  Ln := TokLn^[TP]; Cl := TokCl^[TP];
  NH := Nil; NT := Nil;
  Repeat
    Nm := NodeHere(NK_ID); Nm^.N := ExpectId;
    ListAdd(NH, NT, Nm);
  Until Not Accept(T_COMMA);
  Expect(T_COLON);
  If Tk = K_EXCEPTION Then
  Begin
    Next;
    If Accept(K_RENAMES) Then
    Begin
      N := NewNode(NK_RENAMEEXC, Ln, Cl);
      N^.N := NH^.N;
      N^.B := ParseName;
    End
    Else
    Begin
      N := NewNode(NK_EXCDECL, Ln, Cl);
      N^.L := NH;
    End;
    SkipAspects;
    Expect(T_SEMI);
    ParseObjDecl := N;
    Exit;
  End;
  If (Tk = K_CONSTANT) And (TkAt(1) = T_ASSIGN) Then
  Begin
    Next; Next;
    N := NewNode(NK_NUMDECL, Ln, Cl);
    N^.L := NH;
    N^.B := ParseExpr;
    SkipAspects;
    Expect(T_SEMI);
    ParseObjDecl := N;
    Exit;
  End;
  N := NewNode(NK_OBJDECL, Ln, Cl);
  N^.L := NH;
  If Accept(K_ALIASED) Then N^.F := N^.F Or 2;
  If Accept(K_CONSTANT) Then N^.F := N^.F Or 1;
  If Tk = K_ARRAY Then N^.A := ParseArrayDef
  Else N^.A := ParseSubInd;
  If Tk = K_RENAMES Then
  Begin
    Next;
    N^.K := NK_RENAMEOBJ;
    N^.N := NH^.N;
    N^.B := ParseName;
  End
  Else If Accept(T_ASSIGN) Then N^.B := ParseExpr;
  SkipAspects;
  Expect(T_SEMI);
  ParseObjDecl := N;
End;

Function ParseUse : PNode;
Var N, H, T : PNode;
Begin
  N := NodeHere(NK_USE);
  Expect(K_USE);
  If Tk = K_ALL Then Begin Next; N^.F := 1; End;
  If Tk = K_TYPE Then Begin Next; N^.K := NK_USETYPE; End;
  H := Nil; T := Nil;
  Repeat
    ListAdd(H, T, ParseName);
  Until Not Accept(T_COMMA);
  N^.L := H;
  Expect(T_SEMI);
  ParseUse := N;
End;

Function ParsePragma : PNode;
Var N : PNode;
Begin
  N := NodeHere(NK_PRAGMA);
  Expect(K_PRAGMA);
  N^.N := ExpectId;
  If Tk = T_LPAR Then N^.L := ParseAssocList;
  Expect(T_SEMI);
  ParsePragma := N;
End;

Function ParseOneDecl : PNode;
Var S, N : PNode;
Begin
  ParseOneDecl := Nil;
  Case Tk Of
    T_ID : ParseOneDecl := ParseObjDecl;
    K_TYPE : ParseOneDecl := ParseTypeDecl;
    K_SUBTYPE :
      Begin
        N := NodeHere(NK_SUBTYPEDECL); Next;
        N^.N := ExpectId;
        Expect(K_IS);
        N^.A := ParseSubInd;
        SkipAspects;
        Expect(T_SEMI);
        ParseOneDecl := N;
      End;
    K_PROCEDURE, K_FUNCTION :
      Begin
        S := ParseSubSpec;
        ParseOneDecl := ParseSubRest(S);
      End;
    K_OVERRIDING :
      Begin
        Next;
        ParseOneDecl := ParseOneDecl;
      End;
    K_NOT :
      Begin
        Next; Expect(K_OVERRIDING);
        ParseOneDecl := ParseOneDecl;
      End;
    K_PACKAGE : ParseOneDecl := ParsePackage;
    K_GENERIC : ParseOneDecl := ParseGeneric;
    K_USE : ParseOneDecl := ParseUse;
    K_PRAGMA : ParseOneDecl := ParsePragma;
    K_FOR :
      Begin
        N := NodeHere(NK_REPCL);
        SkipToSemi;
        ParseOneDecl := N;
      End;
    K_TASK : ParseOneDecl := ParseTaskOrProt(True);
    K_PROTECTED : ParseOneDecl := ParseTaskOrProt(False);
    K_ENTRY : ParseOneDecl := ParseEntryBody;
    T_SEMI : Begin Next; ParseOneDecl := NodeHere(NK_NULLDECL); End;
  Else
    PErr('d' + #130 + 'claration attendue au lieu de ' + CurText);
    SkipToSemi;
  End;
End;

{ partie declarative jusqu'a begin / end / private }
Function ParseDeclPart(Var Stop : Boolean) : PNode;
Var H, T, D : PNode; P0 : LongInt;
Begin
  H := Nil; T := Nil;
  Stop := False;
  While Not (Tk In [K_BEGIN, K_END, K_PRIVATE, T_EOF]) Do
  Begin
    P0 := TP;
    D := ParseOneDecl;
    ListAdd(H, T, D);
    If TP = P0 Then Next;
  End;
  ParseDeclPart := H;
End;

{ ---------------- instructions ---------------- }

Function ParseStmt : PNode; Forward;

Function IsStmtEnd : Boolean;
Begin
  IsStmtEnd := Tk In [K_END, K_ELSE, K_ELSIF, K_WHEN, K_EXCEPTION, K_OR, K_THEN, T_EOF];
End;

Function ParseStmts : PNode;
Var H, T, S : PNode; P0 : LongInt;
Begin
  H := Nil; T := Nil;
  While Not IsStmtEnd Do
  Begin
    P0 := TP;
    S := ParseStmt;
    ListAdd(H, T, S);
    If TP = P0 Then Next;
  End;
  If (H = Nil) Then ;
  ParseStmts := H;
End;

Function ParseLoopTail(N : PNode) : PNode;
Begin
  Expect(K_LOOP);
  N^.L := ParseStmts;
  Expect(K_END); Expect(K_LOOP);
  If Tk = T_ID Then Next;
  Expect(T_SEMI);
  ParseLoopTail := N;
End;

Function ParseSelect : PNode;
Var N, A, H, T : PNode;
Begin
  N := NodeHere(NK_SELECT);
  Expect(K_SELECT);
  H := Nil; T := Nil;
  Repeat
    A := NodeHere(NK_SELALT);
    If Accept(K_WHEN) Then
    Begin
      A^.A := ParseExpr;
      Expect(T_ARROW);
    End;
    If Tk = K_TERMINATE Then
    Begin
      A^.B := NodeHere(NK_TERMINATE); Next; Expect(T_SEMI);
    End
    Else A^.B := ParseStmts;
    ListAdd(H, T, A);
  Until Not Accept(K_OR);
  N^.L := H;
  If Accept(K_ELSE) Then N^.C := ParseStmts;
  If Accept(K_THEN) Then
  Begin
    Expect(K_ABORT);
    N^.Op := 3;
    N^.C := ParseStmts;
  End;
  Expect(K_END); Expect(K_SELECT); Expect(T_SEMI);
  ParseSelect := N;
End;

Function ParseStmt : PNode;
Var N, S, H, T, C, CH, CT, E, F : PNode; Lbl, Ln, Cl : LongInt; Stop : Boolean;
Begin
  Ln := TokLn^[TP]; Cl := TokCl^[TP];
  { etiquettes << L >> }
  If Tk = T_LLAB Then
  Begin
    Next;
    N := NewNode(NK_LABEL, Ln, Cl);
    N^.N := ExpectId;
    Expect(T_RLAB);
    ParseStmt := N;
    Exit;
  End;
  Lbl := 0;
  If (Tk = T_ID) And (TkAt(1) = T_COLON) Then
  Begin
    Lbl := TokN^[TP];
    Next; Next;
    Ln := TokLn^[TP]; Cl := TokCl^[TP];
  End;
  Case Tk Of
    K_NULL : Begin N := NewNode(NK_NULLST, Ln, Cl); Next; Expect(T_SEMI); End;
    K_IF :
      Begin
        N := NewNode(NK_IF, Ln, Cl);
        Next;
        H := Nil; T := Nil;
        C := NodeHere(NK_COND);
        C^.A := ParseExpr;
        Expect(K_THEN);
        C^.L := ParseStmts;
        ListAdd(H, T, C);
        While Tk = K_ELSIF Do
        Begin
          C := NodeHere(NK_COND); Next;
          C^.A := ParseExpr;
          Expect(K_THEN);
          C^.L := ParseStmts;
          ListAdd(H, T, C);
        End;
        N^.L := H;
        If Accept(K_ELSE) Then N^.B := ParseStmts;
        Expect(K_END); Expect(K_IF); Expect(T_SEMI);
      End;
    K_CASE :
      Begin
        N := NewNode(NK_CASE, Ln, Cl);
        Next;
        N^.A := ParseExpr;
        Expect(K_IS);
        H := Nil; T := Nil;
        While Tk = K_PRAGMA Do SkipToSemi;
        While Tk = K_WHEN Do
        Begin
          C := NodeHere(NK_WHEN); Next;
          CH := Nil; CT := Nil;
          Repeat
            If Tk = K_OTHERS Then Begin E := NodeHere(NK_OTHERS); Next; End Else E := ParseDiscrete;
            ListAdd(CH, CT, E);
          Until Not Accept(T_BAR);
          C^.L := CH;
          Expect(T_ARROW);
          C^.B := ParseStmts;
          ListAdd(H, T, C);
        End;
        N^.L := H;
        Expect(K_END); Expect(K_CASE); Expect(T_SEMI);
      End;
    K_LOOP :
      Begin
        N := NewNode(NK_LOOP, Ln, Cl); N^.N := Lbl;
        ParseLoopTail(N);
      End;
    K_WHILE :
      Begin
        N := NewNode(NK_LOOP, Ln, Cl); N^.N := Lbl; N^.Op := 1;
        Next;
        N^.A := ParseExpr;
        ParseLoopTail(N);
      End;
    K_FOR :
      Begin
        N := NewNode(NK_LOOP, Ln, Cl); N^.N := Lbl; N^.Op := 2;
        Next;
        F := NodeHere(NK_FORSPEC);
        F^.N := ExpectId;
        If Accept(T_COLON) Then F^.B := ParseSubInd;
        If Accept(K_OF) Then F^.F := 1 Else Expect(K_IN);
        If Accept(K_REVERSE) Then F^.Op := 1;
        F^.A := ParseDiscrete;
        N^.A := F;
        ParseLoopTail(N);
      End;
    K_DECLARE, K_BEGIN :
      Begin
        N := NewNode(NK_BLOCK, Ln, Cl); N^.N := Lbl;
        If Accept(K_DECLARE) Then N^.L := ParseDeclPart(Stop);
        Expect(K_BEGIN);
        N^.B := ParseStmts;
        If Accept(K_EXCEPTION) Then N^.C := ParseHandlers;
        Expect(K_END);
        If Tk = T_ID Then Next;
        Expect(T_SEMI);
      End;
    K_EXIT :
      Begin
        N := NewNode(NK_EXIT, Ln, Cl); Next;
        If Tk = T_ID Then Begin N^.N := TokN^[TP]; Next; End;
        If Accept(K_WHEN) Then N^.A := ParseExpr;
        Expect(T_SEMI);
      End;
    K_GOTO :
      Begin
        N := NewNode(NK_GOTO, Ln, Cl); Next;
        N^.N := ExpectId;
        Expect(T_SEMI);
      End;
    K_RETURN :
      Begin
        N := NewNode(NK_RETURN, Ln, Cl); Next;
        If (Tk = T_ID) And (TkAt(1) = T_COLON) Then
        Begin
          { return X : [constant] T [:= e] [do ... end return] ; }
          N^.K := NK_EXTRET;
          F := NodeHere(NK_OBJDECL);
          E := NodeHere(NK_ID); E^.N := ExpectId;
          F^.L := E;
          Expect(T_COLON);
          If Accept(K_ALIASED) Then F^.F := F^.F Or 2;
          If Accept(K_CONSTANT) Then F^.F := F^.F Or 1;
          F^.A := ParseSubInd;
          If Accept(T_ASSIGN) Then F^.B := ParseExpr;
          N^.A := F;
          If Accept(K_DO) Then
          Begin
            N^.B := ParseStmts;
            If Accept(K_EXCEPTION) Then N^.C := ParseHandlers;
            Expect(K_END); Expect(K_RETURN);
          End;
        End
        Else If Tk <> T_SEMI Then N^.A := ParseExpr;
        Expect(T_SEMI);
      End;
    K_RAISE :
      Begin
        N := NewNode(NK_RAISE, Ln, Cl); Next;
        If Tk <> T_SEMI Then
        Begin
          N^.A := ParseName;
          If Accept(K_WITH) Then N^.B := ParseExpr;
        End;
        Expect(T_SEMI);
      End;
    K_DELAY :
      Begin
        N := NewNode(NK_DELAY, Ln, Cl); Next;
        If Accept(K_UNTIL) Then N^.Op := 1;
        N^.A := ParseExpr;
        Expect(T_SEMI);
      End;
    K_ACCEPT :
      Begin
        N := NewNode(NK_ACCEPT, Ln, Cl); Next;
        N^.N := ExpectId;
        If Tk = T_LPAR Then
        Begin
          If (TkAt(1) = T_ID) And ((TkAt(2) = T_COLON) Or (TkAt(2) = T_COMMA)) Then N^.L := ParseParams
          Else
          Begin
            Next; N^.A := ParseExpr; Expect(T_RPAR);
            If Tk = T_LPAR Then N^.L := ParseParams;
          End;
        End;
        If Accept(K_DO) Then
        Begin
          N^.B := ParseStmts;
          If Accept(K_EXCEPTION) Then N^.C := ParseHandlers;
          Expect(K_END);
          If Tk = T_ID Then Next;
        End;
        Expect(T_SEMI);
      End;
    K_SELECT : N := ParseSelect;
    K_ABORT :
      Begin
        N := NewNode(NK_ABORT, Ln, Cl); Next;
        H := Nil; T := Nil;
        Repeat ListAdd(H, T, ParseName); Until Not Accept(T_COMMA);
        N^.L := H;
        Expect(T_SEMI);
      End;
    K_REQUEUE :
      Begin
        N := NewNode(NK_REQUEUE, Ln, Cl); Next;
        N^.A := ParseName;
        If Accept(K_WITH) Then Expect(K_ABORT);
        Expect(T_SEMI);
      End;
    K_PRAGMA : N := ParsePragma;
    T_ID, T_STR, T_CHAR :
      Begin
        S := ParseName;
        If Tk = T_ASSIGN Then
        Begin
          N := NewNode(NK_ASSIGN, TokLn^[TP], TokCl^[TP]);
          Next;
          N^.A := S;
          N^.B := ParseExpr;
          N^.Ln := Ln; N^.Cl := Cl;
        End
        Else
        Begin
          N := NewNode(NK_CALLST, Ln, Cl);
          N^.A := S;
        End;
        Expect(T_SEMI);
      End;
  Else
    PErr('instruction attendue au lieu de ' + CurText);
    SkipToSemi;
    N := NewNode(NK_NULLST, Ln, Cl);
  End;
  If (Lbl <> 0) And Not (N^.K In [NK_LOOP, NK_BLOCK]) Then
    ErrorAt(Ln, Cl, 'seules les boucles et les blocs peuvent ' + #136 + 'tre nomm' + #130 + 's');
  ParseStmt := N;
End;

{ ---------------- unites de compilation ---------------- }

Function ParseUnit(FileNo : LongInt) : PNode;
Var H, T, U, UT, N, Ctx, CT, W, NH, NT, S : PNode; P0 : LongInt;
Begin
  ParseFile := FileNo;
  H := Nil; T := Nil;
  While Tk <> T_EOF Do
  Begin
    P0 := TP;
    U := NodeHere(NK_UNIT);
    Ctx := Nil; CT := Nil;
    { clauses de contexte }
    While (Tk = K_WITH) Or (Tk = K_USE) Or (Tk = K_PRAGMA) Or
          (((Tk = K_LIMITED) Or (Tk = K_PRIVATE)) And ((TkAt(1) = K_WITH) Or (TkAt(2) = K_WITH))) Do
    Begin
      If Tk = K_USE Then ListAdd(Ctx, CT, ParseUse)
      Else If Tk = K_PRAGMA Then ListAdd(Ctx, CT, ParsePragma)
      Else
      Begin
        W := NodeHere(NK_WITH);
        While Tk <> K_WITH Do Next;
        Next;
        NH := Nil; NT := Nil;
        Repeat
          ListAdd(NH, NT, ParseName);
        Until Not Accept(T_COMMA);
        W^.L := NH;
        Expect(T_SEMI);
        ListAdd(Ctx, CT, W);
      End;
    End;
    U^.L := Ctx;
    If Tk = T_EOF Then
    Begin
      If Ctx <> Nil Then PErr('unit' + #130 + ' de compilation attendue');
      Break;
    End;
    If Tk = K_SEPARATE Then
    Begin
      Next;
      Expect(T_LPAR);
      U^.B := ParseName;
      Expect(T_RPAR);
    End;
    If Accept(K_PRIVATE) Then U^.F := 1;
    Case Tk Of
      K_PACKAGE : U^.A := ParsePackage;
      K_GENERIC : U^.A := ParseGeneric;
      K_PROCEDURE, K_FUNCTION :
        Begin
          S := ParseSubSpec;
          U^.A := ParseSubRest(S);
        End;
      K_OVERRIDING : Begin U^.A := ParseOneDecl; End;
      K_TASK, K_PROTECTED : U^.A := ParseOneDecl;
    Else
      PErr('unit' + #130 + ' de compilation attendue au lieu de ' + CurText);
      SkipToSemi;
    End;
    If U^.A <> Nil Then ListAdd(H, T, U);
    If TP = P0 Then Next;
  End;
  N := H;
  UT := Nil; If UT = Nil Then ;
  ParseUnit := N;
End;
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
    Node : PNode;           { corps }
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
  BufD(DataB, 0);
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
{ Partie 5 - Types, entites, regions de declaration                    }
{ ==================================================================== }
{ Types : tableau Ty^[1..TyCnt] ; un sous-type est un type a part dont }
{ Base designe le type de base (identite du type) ; ses contraintes    }
{ (bornes, indices, discriminants) sont les siennes.                   }
{ Entites : une par declaration (objets, types, sous-programmes,       }
{ paquetages, exceptions, litteraux, generiques...), chainees dans     }
{ leur region et dans une table de hachage des noms.                   }
{ Regions : paquetage (specification, corps), sous-programme, bloc,    }
{ boucle, instance ; Parent sert a la recherche des noms, FLev est le  }
{ niveau du cadre ou vivent les objets (0 : statiques).                }
{ ==================================================================== }

Const
  { sortes de types }
  TK_INT = 1; TK_MOD = 2; TK_ENUM = 3; TK_FLOAT = 4; TK_FIXED = 5;
  TK_ARRAY = 6; TK_RECORD = 7; TK_ACCESS = 8; TK_ACCSUB = 9;
  TK_PRIVATE = 10; TK_CLASS = 11; TK_UINT = 12; TK_UREAL = 13;
  TK_NULLT = 14; TK_STRLIT = 15; TK_AGG = 16; TK_TASK = 17; TK_PROT = 18;
  TK_VOID = 19; TK_EXCID = 20; TK_FORMAL = 21;

  MAX_DIM = 4;

Type
  TBound = Record
    St : Boolean;          { statique }
    V : Int64;             { valeur statique }
    Lev, Ofs : LongInt;    { sinon : case (niveau de cadre, deplacement ; niveau 0 = BSS) }
  End;

  PComp = ^TComp;
  TComp = Record
    Name, Ty, Ofs : LongInt;
    Def : PNode;
    DefReg : Pointer;
    IsDiscr : Boolean;
    Dep : Boolean;         { tableau dont les bornes dependent des discriminants }
    DepLo, DepHi : LongInt;{ numero du discriminant (+1) ou 0 si statique }
    DepLoV, DepHiV : Int64;
    VarPart : LongInt;     { 0 : partie commune ; sinon numero de la variante }
    VarNode : PNode;       { variante (NK_VARIANT) contenant le composant }
    VarList : PNode;       { partie variante (NK_VARPART) ; VarPart = discriminant + 1 }
    Next : PComp;
  End;

  PType = ^TType;
  TType = Record
    Kind, Base, Parent, Name : LongInt;
    Ent : Pointer;
    Size, Align, Mem : LongInt;
    Lo, Hi : TBound;          { bornes d'un scalaire }
    LoF, HiF : Double;
    HasRange : Boolean;
    { enumeration }
    NLits : LongInt;
    Lits : PLongArr;          { noms des litteraux (0 : caractere) }
    IsChar : Boolean;
    { reels }
    Digits : LongInt;
    Delta, Small : Double;
    Modulus : Int64;
    { tableaux }
    NDim : LongInt;
    Idx : Array[1..MAX_DIM] Of LongInt;
    Bnd : Array[1..MAX_DIM, 0..1] Of TBound;
    Elem : LongInt;
    Constr : Boolean;         { tableau contraint }
    BndData : LongInt;        { bloc des bornes statiques dans les donnees (-1) }
    BndLev, BndOfs : LongInt; { bloc des bornes dynamiques (cases) }
    { articles }
    Comps : PComp;
    NDiscr : LongInt;
    DiscrDef : Boolean;       { discriminants avec valeurs par defaut }
    DSt : Array[0..7] Of Boolean;    { contrainte de discriminant (sous-type) }
    DVal : Array[0..7] Of Int64;
    DConstr : Boolean;
    FixSize : LongInt;        { taille de la partie fixe }
    HasDep, HasVar : Boolean;
    Tagged, Abstr, Limited, IsIface : Boolean;
    DTData : LongInt;         { table de distribution (donnees) ou -1 }
    NPrim : LongInt;
    Prims : PPtrArr;          { entites des operations primitives (cases) }
    PrimCap : LongInt;
    NeedDT : Boolean;
    TagName : LongInt;        { litteral : nom developpe }
    { acces }
    Desig : LongInt;
    AccAll, AccConst, AccAnon : Boolean;
    Prof : Pointer;           { profil d'un acces a sous-programme (PSubInfo) }
    { prive / incomplet }
    Full : LongInt;
    Incomplete : Boolean;
    { taches et objets proteges }
    TaskEnt : Pointer;
    Decl : PNode;
    DynSize : Boolean;        { taille connue seulement a l'execution }
    SizeLev, SizeOfs : LongInt;
    Region : Pointer;
    UView : LongInt;          { vue non contrainte (tranches) }
    EnumTab : LongInt;        { table des noms (donnees) + 1 }
  End;
  TTypeArr = Array[0..$FFFFF] Of PType;
  PTypeArr = ^TTypeArr;

Const
  { sortes d'entites }
  EK_VAR = 1; EK_CONST = 2; EK_NUM = 3; EK_TYPE = 4; EK_SUB = 5;
  EK_ENUMLIT = 6; EK_PKG = 7; EK_EXC = 8; EK_GENPKG = 9; EK_GENSUB = 10;
  EK_LOOP = 11; EK_LABEL = 12; EK_ENTRY = 13; EK_ATTRSUB = 14;

  { sortes de regions }
  RK_STD = 1; RK_LIB = 2; RK_PKG = 3; RK_PKGBODY = 4; RK_SUB = 5;
  RK_BLOCK = 6; RK_INST = 7; RK_GENFORM = 8; RK_TASK = 9;

Type
  PRegion = ^TRegion;
  PEnt = ^TEnt;

  TParam = Record
    Name, Ty, Mode : LongInt;
    Def : PNode;
    Ofs, Slot : LongInt;      { deplacement dans le cadre, taille de la case }
    ByRef : Boolean;
  End;
  TParamArr = Array[0..63] Of TParam;
  PParamArr = ^TParamArr;

  PSubInfo = ^TSubInfo;
  TSubInfo = Record
    IsFunc : Boolean;
    NP : LongInt;
    P : PParamArr;
    RetTy : LongInt;
    Fn : LongInt;
    Body : PNode;             { NK_SUBBODY / NK_EXPRFN }
    BodyReg : PRegion;        { region ou le corps a ete declare }
    Level : LongInt;
    Intr : LongInt;
    ImpDll, ImpName, Conv : LongInt;
    Abstr, IsNull : Boolean;
    Slot : LongInt;           { case de distribution (+1) }
    CtlTy : LongInt;          { type etiquete dont c'est une primitive }
    Alias : PEnt;             { renommage / formel generique / heritee }
    ArgBytes : LongInt;
    HasLink : Boolean;
    RetVK : LongInt;
    Spec : PEnt;              { declaration (si l'entite est le corps) }
    EntryIdx : LongInt;
    AttrId, AttrTy : LongInt; { sous-programme attribut (T'Image renomme...) }
    PredefOp : LongInt;
    InstReg : PRegion;
    LowPri : Boolean;         { pragma Low_Priority : cede en cas d'ambiguite }
  End;

  PGenInfo = ^TGenInfo;
  TGenInfo = Record
    Node : PNode;             { NK_GENERIC }
    Reg : PRegion;            { region de declaration }
    Body : PNode;             { corps (paquetage ou sous-programme) }
    BodyReg : PRegion;        { region ou se trouve le corps }
  End;

  TEnt = Record
    Kind, Name : LongInt;
    Region : PRegion;
    Next, HNext : PEnt;
    Ty : LongInt;
    Lev, Ofs : LongInt;       { niveau de cadre (0 : BSS ; -1 : donnees), deplacement }
    ByRef : Boolean;          { la case contient l'adresse de l'objet }
    FatSlot : Boolean;        { la case contient un pointeur gras (tableau non contraint) }
    IsConst, Priv, Aliased, Used, Assigned_ : Boolean;
    HasVal : Boolean;
    IV : Int64;
    FV : Double;
    SV : LongInt;             { litteral chaine statique }
    Decl : PNode;
    Sub : PSubInfo;
    Pkg : PRegion;            { paquetage : region de la specification }
    PkgBody : PRegion;
    Gen : PGenInfo;
    Alias : PEnt;             { renommage de paquetage, exception... }
    Elab : LongInt;           { fonction d'elaboration (paquetage) }
    LoopEnd, LoopTry : LongInt;
    Child : PEnt;             { premier enfant (unites filles) }
    Sib : PEnt;
    ExcData : LongInt;        { exception : identite (donnees) }
    InstOf : PEnt;
    Lib : Boolean;            { declaree dans la bibliotheque integree }
    Ln, Cl : LongInt;
  End;
  TEntArr = Array[0..$FFFFF] Of PEnt;
  PEntArr = ^TEntArr;

  PUseRec = ^TUseRec;
  TUseRec = Record
    Pkg : PRegion;            { paquetage utilise (use) }
    UTy : LongInt;            { use type }
    Next : PUseRec;
  End;

  TRegion = Record
    Kind : LongInt;
    Parent : PRegion;
    Owner : PEnt;
    First, Last : PEnt;
    UseL : PUseRec;
    FLev : LongInt;           { niveau du cadre des objets }
    Spec : PRegion;           { corps de paquetage : region de la specification }
    PrivStart : PEnt;         { premiere entite de la partie privee }
    Active : LongInt;         { > 0 : dans la chaine courante }
    Lib : Boolean;
    Depth : LongInt;
  End;

Var
  Ty : PTypeArr;
  TyCnt, TyCap : LongInt;

  { types predefinis }
  TSFloatAlias, TWWChar,
  TBool, TChar, TWChar, TInt, TNatural, TPositive, TLongInt, TLLInt, TShortInt,
  TSSInt, TFloat, TLFloat, TLLFloat, TDuration, TString, TWString,
  TUInt, TUReal, TNullT, TStrLit, TAggT, TVoid, TExcId, TAddr, TU8, TU16, TU32, TU64 : LongInt;

  { entites predefinies }
  RStd, RLib : PRegion;
  EConstraintError, EProgramError, EStorageError, ETaskingError, ENumericError : PEnt;
  EStandard : PEnt;

  { hachage des entites }
  EntHash : Array[0..8191] Of PEnt;
  EntCount : LongInt;

  { chaine courante des regions }
  Chain : Array[0..255] Of PRegion;
  ChainLen : LongInt;
  CurReg : PRegion;

Function TypeNew(K : LongInt) : LongInt;
Var P : PType;
Begin
  Inc(TyCnt);
  If TyCnt >= TyCap Then Grow(Pointer(Ty), TyCap, TyCnt + 1, SizeOf(PType));
  New(P);
  FillChar(P^, SizeOf(TType), 0);
  P^.Kind := K;
  P^.Base := TyCnt;
  P^.BndData := -1;
  P^.DTData := -1;
  P^.Lo.St := True; P^.Hi.St := True;
  Ty^[TyCnt] := P;
  TypeNew := TyCnt;
End;

{ copie d'un type (sous-type) }
Function TypeCopy(T : LongInt) : LongInt;
Var N : LongInt; Q : PType;
Begin
  N := TypeNew(Ty^[T]^.Kind);
  Q := Ty^[N];
  Q^ := Ty^[T]^;
  Q^.BndData := -1;
  Q^.Ent := Nil;
  TypeCopy := N;
End;

{ vue complete d'un type prive }
Function FullOf(T : LongInt) : LongInt; Register;
Var K : LongInt;
Begin
  K := 0;
  While (T > 0) And (Ty^[T]^.Kind = TK_PRIVATE) And (Ty^[T]^.Full > 0) And (K < 50) Do
  Begin
    T := Ty^[T]^.Full; Inc(K);
  End;
  FullOf := T;
End;

{ type de base (identite) }
Function BaseOf(T : LongInt) : LongInt; Register;
Var K : LongInt;
Begin
  K := 0;
  T := FullOf(T);
  While (T > 0) And (Ty^[T]^.Base <> T) And (K < 50) Do
  Begin
    T := FullOf(Ty^[T]^.Base); Inc(K);
  End;
  BaseOf := T;
End;

Function KindOf(T : LongInt) : LongInt; Register;
Begin
  If T <= 0 Then KindOf := 0 Else KindOf := Ty^[FullOf(T)]^.Kind;
End;

Function IsDiscrete(T : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  K := KindOf(T);
  IsDiscrete := (K = TK_INT) Or (K = TK_MOD) Or (K = TK_ENUM) Or (K = TK_UINT);
End;

Function IsInteger(T : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  K := KindOf(T);
  IsInteger := (K = TK_INT) Or (K = TK_MOD) Or (K = TK_UINT);
End;

Function IsReal(T : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  K := KindOf(T);
  IsReal := (K = TK_FLOAT) Or (K = TK_FIXED) Or (K = TK_UREAL);
End;

Function IsNumeric(T : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  K := KindOf(T);
  IsNumeric := (K = TK_INT) Or (K = TK_MOD) Or (K = TK_UINT) Or (K = TK_FLOAT) Or (K = TK_FIXED) Or (K = TK_UREAL);
End;

Function IsScalar(T : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  K := KindOf(T);
  IsScalar := (K = TK_INT) Or (K = TK_MOD) Or (K = TK_ENUM) Or (K = TK_UINT) Or (K = TK_FLOAT) Or (K = TK_FIXED) Or (K = TK_UREAL);
End;

Function IsArray(T : LongInt) : Boolean; Register;
Begin
  IsArray := KindOf(T) = TK_ARRAY;
End;

Function IsRecord(T : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  K := KindOf(T);
  IsRecord := (K = TK_RECORD) Or (K = TK_TASK) Or (K = TK_PROT);
End;

Function IsAccess(T : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  K := KindOf(T);
  IsAccess := (K = TK_ACCESS) Or (K = TK_ACCSUB);
End;

Function IsClass(T : LongInt) : Boolean; Register;
Begin
  IsClass := KindOf(T) = TK_CLASS;
End;

Function IsTagged(T : LongInt) : Boolean; Register;
Begin
  T := FullOf(T);
  IsTagged := (T > 0) And ((Ty^[T]^.Kind = TK_CLASS) Or (Ty^[T]^.Kind = TK_RECORD) And Ty^[T]^.Tagged);
End;

Function IsComposite(T : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  K := KindOf(T);
  IsComposite := (K = TK_ARRAY) Or (K = TK_RECORD) Or (K = TK_CLASS) Or (K = TK_TASK) Or (K = TK_PROT);
End;

Function Is64(T : LongInt) : Boolean; Register;
Begin
  T := FullOf(T);
  Is64 := (T > 0) And (Ty^[T]^.Kind In [TK_INT, TK_MOD, TK_UINT]) And (Ty^[T]^.Size = 8);
End;

{ type chaine : tableau a une dimension de caracteres }
Function IsStringT(T : LongInt) : Boolean;
Var E : LongInt;
Begin
  IsStringT := False;
  T := FullOf(T);
  If (T <= 0) Or (Ty^[T]^.Kind <> TK_ARRAY) Or (Ty^[T]^.NDim <> 1) Then Exit;
  E := FullOf(Ty^[T]^.Elem);
  IsStringT := (Ty^[E]^.Kind = TK_ENUM) And Ty^[BaseOf(E)]^.IsChar;
End;

{ racine d'un type etiquete (type specifique d'un type classe) }
Function SpecOfClass(T : LongInt) : LongInt; Register;
Begin
  T := FullOf(T);
  If (T > 0) And (Ty^[T]^.Kind = TK_CLASS) Then SpecOfClass := FullOf(Ty^[T]^.Parent) Else SpecOfClass := T;
End;

{ T derive (directement ou non) de R ? (types etiquetes) }
Function DerivesFrom(T, R : LongInt) : Boolean;
Var K : LongInt;
Begin
  DerivesFrom := False;
  T := BaseOf(SpecOfClass(T)); R := BaseOf(SpecOfClass(R));
  K := 0;
  While (T > 0) And (K < 100) Do
  Begin
    If T = R Then Begin DerivesFrom := True; Exit; End;
    If Ty^[T]^.Parent <= 0 Then Exit;
    T := BaseOf(Ty^[T]^.Parent);
    Inc(K);
  End;
End;

{ type classe T'Class (cree a la demande, un par type etiquete) }
Var
  ClassOfTab : PLongArr;
  ClassOfCap : LongInt;

Function ClassOf(T : LongInt) : LongInt;
Var C, I : LongInt;
Begin
  T := BaseOf(T);
  If T >= ClassOfCap Then
  Begin
    I := ClassOfCap;
    Grow(Pointer(ClassOfTab), ClassOfCap, T + 64, 4);
    While I < ClassOfCap Do Begin ClassOfTab^[I] := 0; Inc(I); End;
  End;
  If ClassOfTab^[T] = 0 Then
  Begin
    C := TypeNew(TK_CLASS);
    Ty^[C]^.Parent := T;
    Ty^[C]^.Name := Ty^[T]^.Name;
    Ty^[C]^.Size := 4; Ty^[C]^.Mem := M_I4; Ty^[C]^.Align := 4;
    Ty^[C]^.Tagged := True;
    ClassOfTab^[T] := C;
  End;
  ClassOf := ClassOfTab^[T];
End;

Function TypeName(T : LongInt) : String;
Var S : String;
Begin
  If T <= 0 Then Begin TypeName := '?'; Exit; End;
  Case Ty^[T]^.Kind Of
    TK_UINT : S := 'entier universel';
    TK_UREAL : S := 'r' + #130 + 'el universel';
    TK_NULLT : S := 'null';
    TK_STRLIT : S := 'cha' + #140 + 'ne litt' + #130 + 'rale';
    TK_AGG : S := 'agr' + #130 + 'gat';
    TK_VOID : S := 'aucun';
    TK_CLASS : S := TypeName(Ty^[T]^.Parent) + '''Class';
  Else
    If Ty^[T]^.Name <> 0 Then S := DispOf(Ty^[T]^.Name)
    Else If (Ty^[T]^.Base <> T) And (Ty^[T]^.Base > 0) Then S := TypeName(Ty^[T]^.Base)
    Else If Ty^[T]^.Kind = TK_ACCESS Then S := 'access ' + TypeName(Ty^[T]^.Desig)
    Else If Ty^[T]^.Kind = TK_ARRAY Then S := 'tableau anonyme'
    Else S := 'type anonyme';
  End;
  TypeName := S;
End;

{ ---------------- valeurs sur la pile de l'IR ---------------- }

{ sorte de valeur (VK_I4, VK_I8, VK_R8) d'un type }
Function VKOf(T : LongInt) : LongInt; Register;
Begin
  T := FullOf(T);
  If T <= 0 Then Begin VKOf := VK_I4; Exit; End;
  Case Ty^[T]^.Kind Of
    TK_FLOAT, TK_FIXED, TK_UREAL : VKOf := VK_R8;
    TK_ARRAY, TK_ACCSUB : VKOf := VK_I8;
    TK_INT, TK_MOD, TK_UINT : If Ty^[T]^.Size = 8 Then VKOf := VK_I8 Else VKOf := VK_I4;
    TK_VOID : VKOf := VK_NONE;
  Else VKOf := VK_I4;
  End;
End;

{ taille d'une valeur sur la pile }
Function VSizeOf(T : LongInt) : LongInt; Register;
Begin
  Case VKOf(T) Of
    VK_I8, VK_R8 : VSizeOf := 8;
    VK_NONE : VSizeOf := 0;
  Else VSizeOf := 4;
  End;
End;

{ sorte d'operation (OK_*) }
Function OKOf(T : LongInt) : LongInt; Register;
Begin
  T := FullOf(T);
  Case Ty^[T]^.Kind Of
    TK_FLOAT, TK_FIXED, TK_UREAL : OKOf := OK_R8;
    TK_MOD : If Ty^[T]^.Size = 8 Then OKOf := OK_U8 Else OKOf := OK_U4;
    TK_INT, TK_UINT : If Ty^[T]^.Size = 8 Then OKOf := OK_I8 Else OKOf := OK_I4;
    TK_ENUM : OKOf := OK_I4;
  Else OKOf := OK_U4;
  End;
End;

{ ---------------- entites et regions ---------------- }

Function NewRegion(K : LongInt; Parent : PRegion) : PRegion;
Var R : PRegion;
Begin
  New(R);
  FillChar(R^, SizeOf(TRegion), 0);
  R^.Kind := K;
  R^.Parent := Parent;
  If Parent <> Nil Then
  Begin
    R^.FLev := Parent^.FLev;
    R^.Lib := Parent^.Lib;
    R^.Depth := Parent^.Depth + 1;
  End;
  NewRegion := R;
End;

Function NewEnt(K, Name : LongInt; R : PRegion) : PEnt; Register;
Var E : PEnt; H : LongInt;
Begin
  New(E);
  FillChar(E^, SizeOf(TEnt), 0);
  E^.Kind := K;
  E^.Name := Name;
  E^.Region := R;
  E^.Lev := -2;
  If R <> Nil Then
  Begin
    If R^.First = Nil Then R^.First := E Else R^.Last^.Next := E;
    R^.Last := E;
    E^.Lib := R^.Lib;
  End;
  H := Name And 8191;
  E^.HNext := EntHash[H];
  EntHash[H] := E;
  Inc(EntCount);
  NewEnt := E;
End;

{ ---------------- chaine des regions visibles ---------------- }

Procedure ChainClear;
Var I : LongInt;
Begin
  For I := 1 To ChainLen Do Chain[I]^.Active := 0;
  ChainLen := 0;
End;

{ etablit la chaine courante : R et ses ancetres }
Procedure ChainSet(R : PRegion);
Var Tmp : Array[0..255] Of PRegion; N, I : LongInt; Q : PRegion;
Begin
  ChainClear;
  N := 0; Q := R;
  While (Q <> Nil) And (N < 250) Do
  Begin
    Tmp[N] := Q; Inc(N);
    { un corps de paquetage voit aussi sa specification }
    If (Q^.Spec <> Nil) And (Q^.Spec <> Q^.Parent) And (N < 250) Then Begin Tmp[N] := Q^.Spec; Inc(N); End;
    Q := Q^.Parent;
  End;
  For I := N - 1 DownTo 0 Do
  Begin
    If Tmp[I]^.Active = 0 Then
    Begin
      Inc(ChainLen);
      Chain[ChainLen] := Tmp[I];
      Tmp[I]^.Active := ChainLen;
    End;
  End;
  CurReg := R;
End;

Procedure EnterRegion(R : PRegion);
Begin
  If ChainLen >= 250 Then Fatal('r' + #130 + 'gions trop imbriqu' + #130 + 'es');
  Inc(ChainLen);
  Chain[ChainLen] := R;
  R^.Active := ChainLen;
  If (R^.Spec <> Nil) And (R^.Spec^.Active = 0) And (ChainLen < 250) Then
  Begin
    { specification juste avant le corps }
    Chain[ChainLen] := R^.Spec; R^.Spec^.Active := ChainLen;
    Inc(ChainLen);
    Chain[ChainLen] := R; R^.Active := ChainLen;
  End;
  CurReg := R;
End;

Procedure LeaveRegion;
Begin
  If ChainLen <= 0 Then Exit;
  Chain[ChainLen]^.Active := 0;
  Dec(ChainLen);
  If (ChainLen > 0) And (CurReg <> Nil) And (CurReg^.Spec <> Nil) And (Chain[ChainLen] = CurReg^.Spec) Then
  Begin
    Chain[ChainLen]^.Active := 0;
    Dec(ChainLen);
  End;
  If ChainLen > 0 Then CurReg := Chain[ChainLen] Else CurReg := Nil;
End;

Type
  TChainSave = Record
    N : LongInt;
    R : Array[0..255] Of PRegion;
    Cur : PRegion;
  End;
  PChainSave = ^TChainSave;

Procedure ChainSave(Var S : TChainSave);
Var I : LongInt;
Begin
  S.N := ChainLen;
  For I := 1 To ChainLen Do S.R[I] := Chain[I];
  S.Cur := CurReg;
End;

Procedure ChainRestore(Var S : TChainSave);
Var I : LongInt;
Begin
  ChainClear;
  For I := 1 To S.N Do
  Begin
    Chain[I] := S.R[I];
    Chain[I]^.Active := I;
  End;
  ChainLen := S.N;
  CurReg := S.Cur;
End;

{ ---------------- recherche des noms ---------------- }

Const
  MAX_CAND = 64;

Var
  Cand : Array[0..MAX_CAND - 1] Of PEnt;
  CandCnt : LongInt;

Function IsOverloadable(E : PEnt) : Boolean; Register;
Var K : LongInt;
Begin
  K := E^.Kind;
  IsOverloadable := (K = EK_SUB) Or (K = EK_ENUMLIT) Or (K = EK_ENTRY) Or (K = EK_ATTRSUB);
End;

{ nom d'operateur ("+", "and"...) ? }
Function IsOpName(Name : LongInt) : Boolean;
Begin
  IsOpName := Copy(NameOf(Name), 1, 1) = '"';
End;

{ region R utilisee (use) dans la chaine courante ? }
Function IsUsed(R : PRegion) : Boolean; Register;
Var I : LongInt; U : PUseRec;
Begin
  IsUsed := False;
  For I := 1 To ChainLen Do
  Begin
    U := Chain[I]^.UseL;
    While U <> Nil Do
    Begin
      If U^.Pkg = R Then Begin IsUsed := True; Exit; End;
      U := U^.Next;
    End;
  End;
End;

{ operateur (nom "+") visible par use type T ? }
Function UseTypeVisible(E : PEnt) : Boolean;
Var I : LongInt; U : PUseRec; T, P : LongInt;
Begin
  UseTypeVisible := False;
  If (E^.Kind <> EK_SUB) Or (E^.Sub = Nil) Then Exit;
  For I := 1 To ChainLen Do
  Begin
    U := Chain[I]^.UseL;
    While U <> Nil Do
    Begin
      If U^.UTy > 0 Then
      Begin
        T := BaseOf(U^.UTy);
        If (E^.Sub^.RetTy > 0) And (BaseOf(E^.Sub^.RetTy) = T) Then Begin UseTypeVisible := True; Exit; End;
        For P := 0 To E^.Sub^.NP - 1 Do
          If BaseOf(E^.Sub^.P^[P].Ty) = T Then Begin UseTypeVisible := True; Exit; End;
      End;
      U := U^.Next;
    End;
  End;
End;

Procedure CandAdd(E : PEnt); Register;
Var I : LongInt;
Begin
  For I := 0 To CandCnt - 1 Do If Cand[I] = E Then Exit;
  If CandCnt < MAX_CAND Then Begin Cand[CandCnt] := E; Inc(CandCnt); End;
End;

{ recherche complete par trois lectures de la chaine (noms de plus de
  LK_MAX entites) }
Procedure LookupNameSlow(Name : LongInt);
Var E : PEnt; Best, D, RK : LongInt; HasNonOv : Boolean; U : PEnt;
Begin
  CandCnt := 0;
  Best := 0; HasNonOv := False;
  { 1. visibilite directe : la region active la plus profonde gagne }
  E := EntHash[Name And 8191];
  While E <> Nil Do
  Begin
    If (E^.Name = Name) And (E^.Region <> Nil) And (E^.Region^.Active > 0) Then
    Begin
      D := E^.Region^.Active;
      If Not IsOverloadable(E) Then
      Begin
        If (Not HasNonOv) Or (D > Best) Then
        Begin
          If D >= Best Then
          Begin
            HasNonOv := True; Best := D;
          End;
        End;
      End;
    End;
    E := E^.HNext;
  End;
  E := EntHash[Name And 8191];
  While E <> Nil Do
  Begin
    If (E^.Name = Name) And (E^.Region <> Nil) And (E^.Region^.Active > 0) Then
    Begin
      D := E^.Region^.Active;
      If HasNonOv Then
      Begin
        If (Not IsOverloadable(E)) And (D = Best) Then CandAdd(E)
        Else If IsOverloadable(E) And (D > Best) Then CandAdd(E);
      End
      Else CandAdd(E);
    End;
    E := E^.HNext;
  End;
  If HasNonOv Then
  Begin
    { une entite non surchargeable cache les surcharges exterieures }
    Exit;
  End;
  { 2. visibilite par use (partie visible des paquetages utilises) }
  E := EntHash[Name And 8191];
  While E <> Nil Do
  Begin
    If (E^.Name = Name) And (E^.Region <> Nil) And (E^.Region^.Active = 0) And Not E^.Priv Then
    Begin
      RK := E^.Region^.Kind;
      If ((RK = RK_PKG) Or (RK = RK_INST)) And IsUsed(E^.Region) Then
      Begin
        If IsOverloadable(E) Or (CandCnt = 0) Or Not IsOverloadable(Cand[0]) Then CandAdd(E);
      End
      Else If (E^.Kind = EK_SUB) And ((RK = RK_PKG) Or (RK = RK_INST)) And IsOpName(Name) And UseTypeVisible(E) Then
        CandAdd(E);
    End;
    E := E^.HNext;
  End;
  U := Nil; If U = Nil Then ;
End;

{ demande 335 : les entites du nom sont relevees une seule fois (passe 1)
  dans LkBuf, dans l'ordre de la chaine ; les passes 2 et 3 les relisent
  dans le meme ordre : memes candidates, dans le meme ordre, qu'avec
  trois lectures de la chaine de hachage }
Const
  LK_MAX = 1024;

Var
  LkBuf : Array[0..LK_MAX - 1] Of PEnt;

{ visibilite directe : region active et entite deja declaree }
Procedure LookupName(Name : LongInt); Register;
Var E : PEnt; Best, D, RK, I, N : LongInt; HasNonOv : Boolean;
Begin
  CandCnt := 0;
  Best := 0; HasNonOv := False;
  N := 0;
  { 1. visibilite directe : la region active la plus profonde gagne }
  E := EntHash[Name And 8191];
  While E <> Nil Do
  Begin
    If (E^.Name = Name) And (E^.Region <> Nil) Then
    Begin
      If N >= LK_MAX Then
      Begin
        LookupNameSlow(Name);
        Exit;
      End;
      LkBuf[N] := E;
      Inc(N);
      D := E^.Region^.Active;
      If D > 0 Then
        If Not IsOverloadable(E) Then
        Begin
          If (Not HasNonOv) Or (D > Best) Then
          Begin
            If D >= Best Then
            Begin
              HasNonOv := True; Best := D;
            End;
          End;
        End;
    End;
    E := E^.HNext;
  End;
  For I := 0 To N - 1 Do
  Begin
    E := LkBuf[I];
    D := E^.Region^.Active;
    If D > 0 Then
    Begin
      If HasNonOv Then
      Begin
        If (Not IsOverloadable(E)) And (D = Best) Then CandAdd(E)
        Else If IsOverloadable(E) And (D > Best) Then CandAdd(E);
      End
      Else CandAdd(E);
    End;
  End;
  If HasNonOv Then
  Begin
    { une entite non surchargeable cache les surcharges exterieures }
    Exit;
  End;
  { 2. visibilite par use (partie visible des paquetages utilises) }
  For I := 0 To N - 1 Do
  Begin
    E := LkBuf[I];
    If (E^.Region^.Active = 0) And Not E^.Priv Then
    Begin
      RK := E^.Region^.Kind;
      If ((RK = RK_PKG) Or (RK = RK_INST)) And IsUsed(E^.Region) Then
      Begin
        If IsOverloadable(E) Or (CandCnt = 0) Or Not IsOverloadable(Cand[0]) Then CandAdd(E);
      End
      Else If (E^.Kind = EK_SUB) And ((RK = RK_PKG) Or (RK = RK_INST)) And IsOpName(Name) And UseTypeVisible(E) Then
        CandAdd(E);
    End;
  End;
End;

{ recherche dans une region donnee (selection P.X) }
Procedure LookupIn(R : PRegion; Name : LongInt; Inside : Boolean); Register;
Var E : PEnt;
Begin
  CandCnt := 0;
  E := EntHash[Name And 8191];
  While E <> Nil Do
  Begin
    If (E^.Name = Name) And (E^.Region = R) And (Inside Or Not E^.Priv) Then CandAdd(E);
    E := E^.HNext;
  End;
End;

{ premiere entite non surchargeable d'un nom (ou Nil) }
Function FindIn(R : PRegion; Name : LongInt) : PEnt; Register;
Var E : PEnt;
Begin
  FindIn := Nil;
  E := EntHash[Name And 8191];
  While E <> Nil Do
  Begin
    If (E^.Name = Name) And (E^.Region = R) Then Begin FindIn := E; Exit; End;
    E := E^.HNext;
  End;
End;

{ ---------------- types predefinis ---------------- }

Function MkScalar(K : LongInt; Const Nm : String; Size, Mem : LongInt; Lo, Hi : Int64) : LongInt;
Var T : LongInt;
Begin
  T := TypeNew(K);
  Ty^[T]^.Name := NameId(UpStr(Nm));
  SetDisp(Ty^[T]^.Name, Nm);
  Ty^[T]^.Size := Size; Ty^[T]^.Align := Size; Ty^[T]^.Mem := Mem;
  If Ty^[T]^.Align > 4 Then Ty^[T]^.Align := 4;
  Ty^[T]^.Lo.V := Lo; Ty^[T]^.Hi.V := Hi;
  Ty^[T]^.HasRange := True;
  MkScalar := T;
End;

Function MkSubtype(Base : LongInt; Const Nm : String; Lo, Hi : Int64) : LongInt;
Var T : LongInt;
Begin
  T := TypeCopy(Base);
  Ty^[T]^.Base := Base;
  Ty^[T]^.Name := NameId(UpStr(Nm));
  SetDisp(Ty^[T]^.Name, Nm);
  Ty^[T]^.Lo.V := Lo; Ty^[T]^.Hi.V := Hi;
  MkSubtype := T;
End;

Function DeclType(R : PRegion; T : LongInt) : PEnt;
Var E : PEnt;
Begin
  E := NewEnt(EK_TYPE, Ty^[T]^.Name, R);
  E^.Ty := T;
  If Ty^[T]^.Ent = Nil Then Ty^[T]^.Ent := E;
  DeclType := E;
End;

Function DeclExc(R : PRegion; Const Nm : String) : PEnt;
Var E : PEnt;
Begin
  E := NewEnt(EK_EXC, NameId(UpStr(Nm)), R);
  SetDisp(E^.Name, Nm);
  E^.ExcData := -1;
  DeclExc := E;
End;

Function MkFloat(Const Nm : String; Mem, Dig : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := TypeNew(TK_FLOAT);
  Ty^[T]^.Name := NameId(UpStr(Nm)); SetDisp(Ty^[T]^.Name, Nm);
  Ty^[T]^.Mem := Mem;
  If Mem = M_R4 Then
  Begin
    Ty^[T]^.Size := 4; Ty^[T]^.LoF := -3.40282347E+38; Ty^[T]^.HiF := 3.40282347E+38;
  End
  Else
  Begin
    Ty^[T]^.Size := 8; Ty^[T]^.LoF := -1.7976931348623157E+308; Ty^[T]^.HiF := 1.7976931348623157E+308;
  End;
  Ty^[T]^.Align := 4;
  Ty^[T]^.Digits := Dig;
  MkFloat := T;
End;

Function MkEnum(Const Nm : String; N : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := TypeNew(TK_ENUM);
  Ty^[T]^.Name := NameId(UpStr(Nm)); SetDisp(Ty^[T]^.Name, Nm);
  Ty^[T]^.NLits := N;
  Ty^[T]^.Lo.V := 0; Ty^[T]^.Hi.V := N - 1;
  Ty^[T]^.HasRange := True;
  If N <= 256 Then Begin Ty^[T]^.Size := 1; Ty^[T]^.Mem := M_U1; Ty^[T]^.Align := 1; End
  Else Begin Ty^[T]^.Size := 2; Ty^[T]^.Mem := M_U2; Ty^[T]^.Align := 2; End;
  MkEnum := T;
End;

{ tableau non contraint a une dimension }
Function MkUArray(Const Nm : String; IdxT, ElemT : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := TypeNew(TK_ARRAY);
  If Nm <> '' Then Begin Ty^[T]^.Name := NameId(UpStr(Nm)); SetDisp(Ty^[T]^.Name, Nm); End;
  Ty^[T]^.NDim := 1;
  Ty^[T]^.Idx[1] := IdxT;
  Ty^[T]^.Elem := ElemT;
  Ty^[T]^.Constr := False;
  Ty^[T]^.Size := 8; Ty^[T]^.Align := 4; Ty^[T]^.Mem := M_ST;
  MkUArray := T;
End;

Procedure StdInit;
Var E : PEnt; I : LongInt;
Begin
  RStd := NewRegion(RK_STD, Nil);
  RStd^.Lib := True;
  EStandard := NewEnt(EK_PKG, NameId('STANDARD'), Nil);
  SetDisp(EStandard^.Name, 'Standard');
  EStandard^.Pkg := RStd;
  RStd^.Owner := EStandard;
  { pseudo-types }
  TUInt := TypeNew(TK_UINT); Ty^[TUInt]^.Size := 8; Ty^[TUInt]^.Mem := M_I8; Ty^[TUInt]^.Align := 4;
  Ty^[TUInt]^.Lo.V := -9223372036854775807 - 1; Ty^[TUInt]^.Hi.V := 9223372036854775807;
  TUReal := TypeNew(TK_UREAL); Ty^[TUReal]^.Size := 8; Ty^[TUReal]^.Mem := M_R8; Ty^[TUReal]^.Align := 4;
  Ty^[TUReal]^.Digits := 15;
  TNullT := TypeNew(TK_NULLT); Ty^[TNullT]^.Size := 4; Ty^[TNullT]^.Mem := M_I4;
  TStrLit := TypeNew(TK_STRLIT); Ty^[TStrLit]^.Size := 8; Ty^[TStrLit]^.Mem := M_ST;
  TAggT := TypeNew(TK_AGG);
  TVoid := TypeNew(TK_VOID);
  TExcId := TypeNew(TK_EXCID); Ty^[TExcId]^.Size := 4; Ty^[TExcId]^.Mem := M_I4;
  { Boolean }
  TBool := MkEnum('Boolean', 2);
  GetMem(Ty^[TBool]^.Lits, 8);
  Ty^[TBool]^.Lits^[0] := NameId('FALSE'); SetDisp(Ty^[TBool]^.Lits^[0], 'False');
  Ty^[TBool]^.Lits^[1] := NameId('TRUE'); SetDisp(Ty^[TBool]^.Lits^[1], 'True');
  DeclType(RStd, TBool);
  For I := 0 To 1 Do
  Begin
    E := NewEnt(EK_ENUMLIT, Ty^[TBool]^.Lits^[I], RStd);
    E^.Ty := TBool; E^.IV := I; E^.HasVal := True;
  End;
  { entiers }
  TInt := MkScalar(TK_INT, 'Integer', 4, M_I4, -2147483647 - 1, 2147483647);
  DeclType(RStd, TInt);
  TNatural := MkSubtype(TInt, 'Natural', 0, 2147483647); DeclType(RStd, TNatural);
  TPositive := MkSubtype(TInt, 'Positive', 1, 2147483647); DeclType(RStd, TPositive);
  TShortInt := MkScalar(TK_INT, 'Short_Integer', 2, M_I2, -32768, 32767); DeclType(RStd, TShortInt);
  TSSInt := MkScalar(TK_INT, 'Short_Short_Integer', 1, M_I1, -128, 127); DeclType(RStd, TSSInt);
  TLongInt := MkScalar(TK_INT, 'Long_Integer', 4, M_I4, -2147483647 - 1, 2147483647); DeclType(RStd, TLongInt);
  TLLInt := MkScalar(TK_INT, 'Long_Long_Integer', 8, M_I8, -9223372036854775807 - 1, 9223372036854775807);
  DeclType(RStd, TLLInt);
  { reels }
  TFloat := MkFloat('Float', M_R4, 6); DeclType(RStd, TFloat);
  TLFloat := MkFloat('Long_Float', M_R8, 15); DeclType(RStd, TLFloat);
  TLLFloat := MkFloat('Long_Long_Float', M_R8, 15); DeclType(RStd, TLLFloat);
  TSFloatAlias := MkFloat('Short_Float', M_R4, 6); DeclType(RStd, TSFloatAlias);
  TDuration := TypeNew(TK_FIXED);
  Ty^[TDuration]^.Name := NameId('DURATION'); SetDisp(Ty^[TDuration]^.Name, 'Duration');
  Ty^[TDuration]^.Size := 8; Ty^[TDuration]^.Mem := M_R8; Ty^[TDuration]^.Align := 4;
  Ty^[TDuration]^.Delta := 0.000000001; Ty^[TDuration]^.Small := 0.000000001;
  Ty^[TDuration]^.LoF := -9223372036.854775808; Ty^[TDuration]^.HiF := 9223372036.854775807;
  DeclType(RStd, TDuration);
  { caracteres (litteraux : '...') }
  TChar := MkEnum('Character', 256);
  Ty^[TChar]^.IsChar := True;
  DeclType(RStd, TChar);
  TWChar := MkEnum('Wide_Character', 65536);
  Ty^[TWChar]^.IsChar := True;
  DeclType(RStd, TWChar);
  TWWChar := MkEnum('Wide_Wide_Character', 65536);
  Ty^[TWWChar]^.IsChar := True;
  DeclType(RStd, TWWChar);
  { chaines }
  TString := MkUArray('String', TPositive, TChar); DeclType(RStd, TString);
  TWString := MkUArray('Wide_String', TPositive, TWChar); DeclType(RStd, TWString);
  E := DeclType(RStd, MkUArray('Wide_Wide_String', TPositive, TWWChar));
  { exceptions }
  EConstraintError := DeclExc(RStd, 'Constraint_Error');
  EProgramError := DeclExc(RStd, 'Program_Error');
  EStorageError := DeclExc(RStd, 'Storage_Error');
  ETaskingError := DeclExc(RStd, 'Tasking_Error');
  ENumericError := NewEnt(EK_EXC, NameId('NUMERIC_ERROR'), RStd);
  SetDisp(ENumericError^.Name, 'Numeric_Error');
  ENumericError^.Alias := EConstraintError;
  { region des unites de bibliotheque }
  RLib := NewRegion(RK_LIB, RStd);
  RLib^.Lib := False;
  RStd^.Lib := True;
  E := Nil; If E = Nil Then ;
End;
{ ==================================================================== }
{ Partie 6 - Noms de declarations, expressions statiques               }
{ ==================================================================== }

{ region visible d'un paquetage (ou d'une instance) designe par E }
Function PkgRegion(E : PEnt) : PRegion;
Begin
  PkgRegion := Nil;
  While (E <> Nil) And (E^.Alias <> Nil) And (E^.Kind = EK_PKG) Do E := E^.Alias;
  If E = Nil Then Exit;
  If E^.Kind = EK_PKG Then PkgRegion := E^.Pkg;
End;

{ Corriger ADAC : paquetage ASCII (de Standard, sans with) charge a la
  premiere reference ; vrai si une unite a ete chargee }
Function ImplicitUnit(Id : LongInt) : Boolean; Forward;

{ entite d'un nom de declaration (type, paquetage, exception, generique,
  constante...) ; Kinds : ensemble accepte (0 : tous). Les surcharges
  sont laissees dans Cand. }
Function EntOfName(N : PNode; Quiet : Boolean) : PEnt;
Var P : PEnt; R : PRegion; I : LongInt;
Begin
  EntOfName := Nil;
  If N = Nil Then Exit;
  Case N^.K Of
    NK_ID :
      Begin
        LookupName(N^.N);
        If (CandCnt = 0) And ImplicitUnit(N^.N) Then LookupName(N^.N);
        If CandCnt = 0 Then
        Begin
          If Not Quiet Then ErrorAt(N^.Ln, N^.Cl, '''' + DispOf(N^.N) + ''' non d' + #130 + 'clar' + #130);
          Exit;
        End;
        EntOfName := Cand[0];
      End;
    NK_SEL :
      Begin
        P := EntOfName(N^.A, Quiet);
        If P = Nil Then Exit;
        While (P^.Kind = EK_PKG) And (P^.Alias <> Nil) Do P := P^.Alias;
        If P^.Kind = EK_PKG Then
        Begin
          R := P^.Pkg;
          LookupIn(R, N^.N, R^.Active > 0);
          If (CandCnt = 0) And (P^.PkgBody <> Nil) And (P^.PkgBody^.Active > 0) Then LookupIn(P^.PkgBody, N^.N, True);
          If CandCnt = 0 Then
          Begin
            { unite fille }
            P := P^.Child;
            While P <> Nil Do
            Begin
              If P^.Name = N^.N Then Begin CandCnt := 1; Cand[0] := P; Break; End;
              P := P^.Sib;
            End;
          End;
          If CandCnt = 0 Then
          Begin
            If Not Quiet Then ErrorAt(N^.Ln, N^.Cl, '''' + DispOf(N^.N) + ''' n''est pas d' + #130 + 'clar' + #130 + ' dans ' + NodeName(N^.A));
            Exit;
          End;
          EntOfName := Cand[0];
        End
        Else
        Begin
          { selection dans autre chose qu'un paquetage : pas une declaration }
          CandCnt := 0;
          Exit;
        End;
      End;
    NK_STR :
      Begin
        LookupName(OpSymName(N^.N));
        If CandCnt > 0 Then EntOfName := Cand[0];
      End;
  Else
    I := 0; If I = 0 Then ;
  End;
End;

{ type designe par un nom (marque de type) ; T'Class et T'Base acceptes }
Function TypeOfName(N : PNode; Quiet : Boolean) : LongInt;
Var E : PEnt; T, A : LongInt;
Begin
  TypeOfName := 0;
  If N = Nil Then Exit;
  If N^.K = NK_ATTR Then
  Begin
    T := TypeOfName(N^.A, Quiet);
    If T = 0 Then Exit;
    A := N^.N;
    If NameOf(A) = 'CLASS' Then
    Begin
      If Not IsTagged(T) Then
      Begin
        If Not Quiet Then ErrorAt(N^.Ln, N^.Cl, '''Class sur un type non ' + #130 + 'tiquet' + #130);
        Exit;
      End;
      TypeOfName := ClassOf(T);
    End
    Else If NameOf(A) = 'BASE' Then TypeOfName := BaseOf(T)
    Else If Not Quiet Then ErrorAt(N^.Ln, N^.Cl, 'marque de type attendue');
    Exit;
  End;
  E := EntOfName(N, Quiet);
  If E = Nil Then Exit;
  If E^.Kind <> EK_TYPE Then
  Begin
    If Not Quiet Then ErrorAt(N^.Ln, N^.Cl, '''' + NodeName(N) + ''' n''est pas un type');
    Exit;
  End;
  TypeOfName := E^.Ty;
End;

{ ---------------- valeurs statiques ---------------- }

Const
  SV_NONE = 0; SV_INT = 1; SV_REAL = 2; SV_STR = 3;

Type
  TSVal = Record
    K : LongInt;
    I : Int64;
    R : Double;
    S : LongInt;
    T : LongInt;     { type (0 : universel) }
  End;

Function StaticEval(N : PNode; Var V : TSVal) : Boolean; Forward;

Function SInt(N : PNode; Var X : Int64) : Boolean;
Var V : TSVal;
Begin
  SInt := False;
  If Not StaticEval(N, V) Then Exit;
  If V.K <> SV_INT Then Exit;
  X := V.I;
  SInt := True;
End;

Function SReal(N : PNode; Var X : Double) : Boolean;
Var V : TSVal;
Begin
  SReal := False;
  If Not StaticEval(N, V) Then Exit;
  If V.K = SV_INT Then X := V.I
  Else If V.K = SV_REAL Then X := V.R
  Else Exit;
  SReal := True;
End;

Function IPow(B, E : Int64) : Int64;
Var R : Int64;
Begin
  R := 1;
  While E > 0 Do Begin R := R * B; Dec(E); End;
  IPow := R;
End;

Function AdaMod(A, B : Int64) : Int64;
Var R : Int64;
Begin
  If B = 0 Then Begin AdaMod := 0; Exit; End;
  R := A Mod B;
  If (R <> 0) And ((R < 0) <> (B < 0)) Then R := R + B;
  AdaMod := R;
End;

{ bornes statiques d'un type scalaire }
Function StaticBounds(T : LongInt; Var Lo, Hi : Int64) : Boolean;
Begin
  StaticBounds := False;
  T := FullOf(T);
  If (T <= 0) Or Not (Ty^[T]^.Kind In [TK_INT, TK_MOD, TK_ENUM, TK_UINT]) Then Exit;
  If Not (Ty^[T]^.Lo.St And Ty^[T]^.Hi.St) Then Exit;
  Lo := Ty^[T]^.Lo.V; Hi := Ty^[T]^.Hi.V;
  StaticBounds := True;
End;

Function StaticAttr(N : PNode; Var V : TSVal) : Boolean;
Var T, K : LongInt; A : String; X, Y, Lo, Hi : Int64; W : TSVal; R : Double;
Begin
  StaticAttr := False;
  A := NameOf(N^.N);
  T := TypeOfName(N^.A, True);
  If T = 0 Then
  Begin
    { attributs d'objets tableaux statiques : non traites ici }
    Exit;
  End;
  T := FullOf(T);
  V.K := SV_INT; V.T := 0; V.I := 0;
  If (A = 'FIRST') Or (A = 'LAST') Then
  Begin
    If Ty^[T]^.Kind = TK_ARRAY Then
    Begin
      K := 1;
      If N^.L <> Nil Then Begin If Not SInt(N^.L^.A, X) Then Exit; K := X; End;
      If (K < 1) Or (K > Ty^[T]^.NDim) Or Not Ty^[T]^.Constr Then Exit;
      If A = 'FIRST' Then Begin If Not Ty^[T]^.Bnd[K, 0].St Then Exit; V.I := Ty^[T]^.Bnd[K, 0].V; End
      Else Begin If Not Ty^[T]^.Bnd[K, 1].St Then Exit; V.I := Ty^[T]^.Bnd[K, 1].V; End;
      V.T := Ty^[T]^.Idx[K];
      StaticAttr := True;
      Exit;
    End;
    If Ty^[T]^.Kind In [TK_FLOAT, TK_FIXED] Then
    Begin
      V.K := SV_REAL;
      If A = 'FIRST' Then V.R := Ty^[T]^.LoF Else V.R := Ty^[T]^.HiF;
      V.T := T;
      StaticAttr := True;
      Exit;
    End;
    If Not StaticBounds(T, Lo, Hi) Then Exit;
    If A = 'FIRST' Then V.I := Lo Else V.I := Hi;
    V.T := T;
    StaticAttr := True;
  End
  Else If A = 'LENGTH' Then
  Begin
    If (Ty^[T]^.Kind <> TK_ARRAY) Or Not Ty^[T]^.Constr Then Exit;
    K := 1;
    If N^.L <> Nil Then Begin If Not SInt(N^.L^.A, X) Then Exit; K := X; End;
    If (K < 1) Or (K > Ty^[T]^.NDim) Then Exit;
    If Not (Ty^[T]^.Bnd[K, 0].St And Ty^[T]^.Bnd[K, 1].St) Then Exit;
    V.I := Ty^[T]^.Bnd[K, 1].V - Ty^[T]^.Bnd[K, 0].V + 1;
    If V.I < 0 Then V.I := 0;
    StaticAttr := True;
  End
  Else If (A = 'POS') Or (A = 'VAL') Or (A = 'SUCC') Or (A = 'PRED') Then
  Begin
    If N^.L = Nil Then Exit;
    If Not StaticEval(N^.L^.A, W) Then Exit;
    If W.K <> SV_INT Then Exit;
    V.I := W.I;
    If A = 'SUCC' Then Inc(V.I) Else If A = 'PRED' Then Dec(V.I);
    If A <> 'POS' Then V.T := T;
    StaticAttr := True;
  End
  Else If (A = 'MIN') Or (A = 'MAX') Then
  Begin
    If (N^.L = Nil) Or (N^.L^.Nx = Nil) Then Exit;
    If Not StaticEval(N^.L^.A, V) Then Exit;
    If Not StaticEval(N^.L^.Nx^.A, W) Then Exit;
    If (V.K = SV_INT) And (W.K = SV_INT) Then
    Begin
      If ((A = 'MIN') And (W.I < V.I)) Or ((A = 'MAX') And (W.I > V.I)) Then V.I := W.I;
    End
    Else
    Begin
      If V.K = SV_INT Then V.R := V.I;
      If W.K = SV_INT Then W.R := W.I;
      V.K := SV_REAL;
      If ((A = 'MIN') And (W.R < V.R)) Or ((A = 'MAX') And (W.R > V.R)) Then V.R := W.R;
    End;
    V.T := T;
    StaticAttr := True;
  End
  Else If A = 'SIZE' Then
  Begin
    If Ty^[T]^.Kind In [TK_ENUM] Then
    Begin
      X := Ty^[T]^.NLits - 1; Y := 0;
      While X > 0 Do Begin Inc(Y); X := X Shr 1; End;
      If Y = 0 Then Y := 1;
      V.I := Y;
    End
    Else If (Ty^[T]^.Kind In [TK_INT, TK_MOD]) And (Ty^[T]^.Base <> T) And StaticBounds(T, Lo, Hi) Then
    Begin
      { sous-type : nombre minimal de bits }
      Y := 0; X := Hi;
      If Lo < 0 Then Begin X := -Lo - 1; If Hi > X Then X := Hi; Y := 1; End;
      While X > 0 Do Begin Inc(Y); X := X Shr 1; End;
      V.I := Y;
    End
    Else V.I := Ty^[T]^.Size * 8;
    StaticAttr := True;
  End
  Else If A = 'DIGITS' Then
  Begin
    V.I := Ty^[T]^.Digits;
    StaticAttr := True;
  End
  Else If (A = 'AFT') And (Ty^[T]^.Delta > 0) Then
  Begin
    R := Ty^[T]^.Delta; X := 0;
    While (R < 0.99) And (X < 18) Do Begin R := R * 10; Inc(X); End;
    If X = 0 Then X := 1;
    V.I := X;
    StaticAttr := True;
  End
  Else If (A = 'FORE') And (Ty^[T]^.Delta > 0) Then
  Begin
    R := Ty^[T]^.HiF; If -Ty^[T]^.LoF > R Then R := -Ty^[T]^.LoF;
    X := 2;
    While (R >= 10.0) And (X < 30) Do Begin R := R / 10; Inc(X); End;
    V.I := X;
    StaticAttr := True;
  End
  Else If (A = 'MODULUS') Then
  Begin
    V.I := Ty^[T]^.Modulus;
    StaticAttr := True;
  End
  Else If (A = 'DELTA') Or (A = 'SMALL') Then
  Begin
    V.K := SV_REAL;
    If A = 'DELTA' Then V.R := Ty^[T]^.Delta Else V.R := Ty^[T]^.Small;
    StaticAttr := True;
  End
  Else If (A = 'EPSILON') Or (A = 'MODEL_EPSILON') Then
  Begin
    V.K := SV_REAL;
    R := 1.0;
    For K := 1 To Ty^[T]^.Digits Do R := R / 10;
    If Ty^[T]^.Mem = M_R4 Then V.R := 1.1920929E-07 Else V.R := 2.220446049250313E-16;
    StaticAttr := True;
  End
  Else If (A = 'MANTISSA') Or (A = 'MACHINE_MANTISSA') Then
  Begin
    If Ty^[T]^.Mem = M_R4 Then V.I := 24 Else V.I := 53;
    StaticAttr := True;
  End
  Else If (A = 'MACHINE_EMAX') Then
  Begin
    If Ty^[T]^.Mem = M_R4 Then V.I := 128 Else V.I := 1024;
    StaticAttr := True;
  End
  Else If (A = 'MACHINE_EMIN') Then
  Begin
    If Ty^[T]^.Mem = M_R4 Then V.I := -125 Else V.I := -1021;
    StaticAttr := True;
  End
  Else If (A = 'MACHINE_RADIX') Then
  Begin
    V.I := 2;
    StaticAttr := True;
  End;
End;

Function StaticEval(N : PNode; Var V : TSVal) : Boolean;
Var A, B : TSVal; E : PEnt; T : LongInt; R : Double;
Begin
  StaticEval := False;
  FillChar(V, SizeOf(V), 0);
  If N = Nil Then Exit;
  Case N^.K Of
    NK_INT : Begin V.K := SV_INT; V.I := N^.IV; StaticEval := True; End;
    NK_REAL : Begin V.K := SV_REAL; V.R := N^.FV; StaticEval := True; End;
    NK_CHAR : Begin V.K := SV_INT; V.I := N^.IV; V.T := TChar; StaticEval := True; End;
    NK_STR : Begin V.K := SV_STR; V.S := N^.N; StaticEval := True; End;
    NK_PAREN : StaticEval := StaticEval(N^.A, V);
    NK_ID, NK_SEL :
      Begin
        If (N^.K = NK_SEL) And (N^.Op = 2) Then
        Begin
          V.K := SV_INT; V.I := N^.IV; V.T := TChar; StaticEval := True; Exit;
        End;
        E := EntOfName(N, True);
        If E = Nil Then Exit;
        If CandCnt > 1 Then
        Begin
          { litteraux surcharges : seulement s'ils ont la meme valeur }
          Exit;
        End;
        Case E^.Kind Of
          EK_NUM, EK_CONST :
            If E^.HasVal Then
            Begin
              If IsReal(E^.Ty) Or (E^.Ty = TUReal) Then Begin V.K := SV_REAL; V.R := E^.FV; End
              Else If E^.SV > 0 Then Begin V.K := SV_STR; V.S := E^.SV; End
              Else Begin V.K := SV_INT; V.I := E^.IV; End;
              If E^.Kind = EK_CONST Then V.T := E^.Ty;
              StaticEval := True;
            End;
          EK_ENUMLIT :
            Begin
              V.K := SV_INT; V.I := E^.IV; V.T := E^.Ty;
              StaticEval := True;
            End;
        End;
      End;
    NK_ATTR : StaticEval := StaticAttr(N, V);
    NK_QUAL :
      Begin
        If Not StaticEval(N^.B, V) Then Exit;
        T := TypeOfName(N^.A, True);
        If T = 0 Then Exit;
        If IsReal(T) And (V.K = SV_INT) Then Begin V.K := SV_REAL; V.R := V.I; End;
        V.T := T;
        StaticEval := True;
      End;
    NK_APPLY :
      Begin
        { conversion de type T(X) }
        If (N^.L = Nil) Or (N^.L^.Nx <> Nil) Or (N^.L^.L <> Nil) Then Exit;
        T := TypeOfName(N^.A, True);
        If T = 0 Then Exit;
        If Not IsScalar(T) Then Exit;
        If Not StaticEval(N^.L^.A, V) Then Exit;
        If IsReal(T) And (V.K = SV_INT) Then Begin V.K := SV_REAL; V.R := V.I; End
        Else If IsDiscrete(T) And (V.K = SV_REAL) Then
        Begin
          V.K := SV_INT;
          If V.R >= 0 Then V.I := Trunc(V.R + 0.5) Else V.I := -Trunc(-V.R + 0.5);
        End;
        V.T := T;
        StaticEval := True;
      End;
    NK_UN :
      Begin
        If Not StaticEval(N^.A, V) Then Exit;
        Case N^.Op Of
          OP_NEG : If V.K = SV_INT Then V.I := -V.I Else If V.K = SV_REAL Then V.R := -V.R Else Exit;
          OP_PLUS : ;
          OP_ABS : If V.K = SV_INT Then Begin If V.I < 0 Then V.I := -V.I; End Else If V.K = SV_REAL Then Begin If V.R < 0 Then V.R := -V.R; End Else Exit;
          OP_NOT :
            Begin
              If V.K <> SV_INT Then Exit;
              If (V.T > 0) And (BaseOf(V.T) = TBool) Then V.I := 1 - V.I
              Else If (V.T > 0) And (KindOf(V.T) = TK_MOD) Then V.I := Ty^[BaseOf(V.T)]^.Modulus - 1 - V.I
              Else Exit;
            End;
        End;
        StaticEval := True;
      End;
    NK_BIN :
      Begin
        If Not StaticEval(N^.A, A) Then Exit;
        If Not StaticEval(N^.B, B) Then Exit;
        If (A.K = SV_STR) Or (B.K = SV_STR) Then
        Begin
          If (N^.Op = OP_CAT) And (A.K = SV_STR) And (B.K = SV_STR) Then
          Begin
            SCurLen := 0;
            For T := 0 To SLitLen^[A.S] - 1 Do Begin SCur[SCurLen] := SPool^[SLitStart^[A.S] + T]; Inc(SCurLen); End;
            For T := 0 To SLitLen^[B.S] - 1 Do If SCurLen < 8190 Then Begin SCur[SCurLen] := SPool^[SLitStart^[B.S] + T]; Inc(SCurLen); End;
            V.K := SV_STR; V.S := SLitAdd;
            StaticEval := True;
          End;
          Exit;
        End;
        V.T := A.T;
        If V.T = 0 Then V.T := B.T;
        If (A.K = SV_INT) And (B.K = SV_INT) And Not ((N^.Op = OP_DIV) And (V.T > 0) And IsReal(V.T)) Then
        Begin
          V.K := SV_INT;
          Case N^.Op Of
            OP_ADD : V.I := A.I + B.I;
            OP_SUB : V.I := A.I - B.I;
            OP_MUL : V.I := A.I * B.I;
            OP_DIV : Begin If B.I = 0 Then Exit; V.I := A.I Div B.I; End;
            OP_MOD : Begin If B.I = 0 Then Exit; V.I := AdaMod(A.I, B.I); End;
            OP_REM : Begin If B.I = 0 Then Exit; V.I := A.I Mod B.I; End;
            OP_POW : Begin If B.I < 0 Then Exit; V.I := IPow(A.I, B.I); End;
            OP_EQ : Begin V.I := Ord(A.I = B.I); V.T := TBool; End;
            OP_NE : Begin V.I := Ord(A.I <> B.I); V.T := TBool; End;
            OP_LT : Begin V.I := Ord(A.I < B.I); V.T := TBool; End;
            OP_LE : Begin V.I := Ord(A.I <= B.I); V.T := TBool; End;
            OP_GT : Begin V.I := Ord(A.I > B.I); V.T := TBool; End;
            OP_GE : Begin V.I := Ord(A.I >= B.I); V.T := TBool; End;
            OP_AND, OP_ANDTHEN : V.I := A.I And B.I;
            OP_OR, OP_ORELSE : V.I := A.I Or B.I;
            OP_XOR : V.I := A.I Xor B.I;
          Else Exit;
          End;
          { arithmetique modulaire }
          If (V.T > 0) And (KindOf(V.T) = TK_MOD) And (N^.Op In [OP_ADD, OP_SUB, OP_MUL, OP_POW]) Then
            V.I := AdaMod(V.I, Ty^[BaseOf(V.T)]^.Modulus);
          StaticEval := True;
          Exit;
        End;
        { reels }
        If A.K = SV_INT Then
        Begin
          If N^.Op = OP_POW Then Begin A.R := A.I; End Else A.R := A.I;
        End;
        If (B.K = SV_INT) And (N^.Op <> OP_POW) Then B.R := B.I;
        V.K := SV_REAL;
        Case N^.Op Of
          OP_ADD : V.R := A.R + B.R;
          OP_SUB : V.R := A.R - B.R;
          OP_MUL : V.R := A.R * B.R;
          OP_DIV : Begin If B.R = 0 Then Exit; V.R := A.R / B.R; End;
          OP_POW :
            Begin
              If B.K <> SV_INT Then Exit;
              R := 1;
              If B.I >= 0 Then For T := 1 To B.I Do R := R * A.R
              Else Begin For T := 1 To -B.I Do R := R * A.R; If R = 0 Then Exit; R := 1 / R; End;
              V.R := R;
            End;
          OP_EQ : Begin V.K := SV_INT; V.I := Ord(A.R = B.R); V.T := TBool; End;
          OP_NE : Begin V.K := SV_INT; V.I := Ord(A.R <> B.R); V.T := TBool; End;
          OP_LT : Begin V.K := SV_INT; V.I := Ord(A.R < B.R); V.T := TBool; End;
          OP_LE : Begin V.K := SV_INT; V.I := Ord(A.R <= B.R); V.T := TBool; End;
          OP_GT : Begin V.K := SV_INT; V.I := Ord(A.R > B.R); V.T := TBool; End;
          OP_GE : Begin V.K := SV_INT; V.I := Ord(A.R >= B.R); V.T := TBool; End;
        Else Exit;
        End;
        StaticEval := True;
      End;
  End;
End;
{ ==================================================================== }
{ Partie 7 - Production du code : cadres, cases, controles            }
{ ==================================================================== }
{ Chaque sous-programme est traduit des que son corps est rencontre :  }
{ le contexte de la fonction en cours (IR deja produite, niveau,       }
{ cases de travail) est mis de cote (SaveCtx), le corps imbrique est   }
{ produit et traduit en code machine, puis le contexte est repris.     }
{ Niveaux : 0 = objets statiques (BSS), 1 = sous-programmes de         }
{ bibliotheque (sans lien statique), k > 1 = sous-programme imbrique,  }
{ qui recoit en dernier argument ([EBP+8]) le cadre du niveau k - 1.   }
{ Valeurs : scalaires et acces en I4 / I8 / R8 ; articles par adresse ;}
{ tableaux par pointeur gras I8 (mot bas : donnees, mot haut : bloc    }
{ des bornes [bas1, haut1, bas2, haut2...] de 4 octets chacune).       }
{ La pile secondaire (Z_Rt.SS_Ptr) recoit les resultats de fonctions   }
{ composites et les objets de taille dynamique ; elle est liberee a la }
{ fin de chaque instruction et au retour de chaque sous-programme.     }
{ ==================================================================== }

Const
  MAX_TRY = 32;
  MAX_LOOPS = 64;

Type
  TLoopRec = Record
    Ent : PEnt;
    LExit : LongInt;
    TryN : LongInt;
  End;

  TGenCtx = Record
    IRP : PIRArr;
    IRN : LongInt;
    Fn_, Level : LongInt;
    Sub : PEnt;
    RetSlot, MarkSlot, StmtSlot, ErrLab, IdxLab, IdxUsed, ErrUsed : LongInt;
    SSUsed : Boolean;
    TryN : LongInt;
    Try : Array[1..MAX_TRY] Of LongInt;
    LoopN : LongInt;
    Loops : Array[1..MAX_LOOPS] Of TLoopRec;
    InHandler : LongInt;
    ExcSlot : LongInt;
    ReturnLab : LongInt;
  End;
  PGenCtx = ^TGenCtx;

Var
  G : TGenCtx;              { fonction en cours }
  ZRt : PRegion;            { region du paquetage Z_Rt (bibliotheque) }
  SSPtrOfs, CurLineOfs : LongInt;
  NoChecks : Boolean;
  CurStmtLn, CurStmtFile : LongInt;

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

{ ---------------- routines de la bibliotheque (Z_Rt) ---------------- }

Function LibSub(Const Nm : String) : PEnt;
Var E : PEnt; K : LongInt;
Begin
  LibSub := Nil;
  If ZRt = Nil Then Exit;
  K := NameId(UpStr(Nm));
  E := FindIn(ZRt, K);
  While (E <> Nil) And Not ((E^.Name = K) And (E^.Region = ZRt) And (E^.Kind = EK_SUB)) Do E := E^.HNext;
  LibSub := E;
End;

{ numero de fonction d'une routine de Z_Rt (aussi appele par la partie 9) }
Function RtLibFn(Const Nm : String) : LongInt;
Var E : PEnt;
Begin
  E := LibSub(Nm);
  If (E = Nil) Or (E^.Sub = Nil) Then Fatal('routine Z_Rt.' + Nm + ' absente de la biblioth' + #138 + 'que');
  RtLibFn := E^.Sub^.Fn;
End;

Procedure CallLibIR(Const Nm : String; VK : LongInt);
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
    { adresse sous la valeur : passer par une case temporaire }
    If (Mem = M_I8) Then TM := M_I8 Else If (Mem = M_R8) Or (Mem = M_R4) Then TM := M_R8 Else TM := M_I4;
    T := LocalAlloc(8, 4);
    Emit(IR_STLOC, T, TM, MemSize(TM, 4));
    If Lev < 0 Then Emit(IR_PUSHDATA, Ofs, 0, 0) Else Begin PushFrame(Lev); Emit(IR_ADDI, Ofs, 0, 0); End;
    Emit(IR_LDLOC, T, TM, MemSize(TM, 4));
    Emit(IR_STIND, 0, Mem, Size);
  End;
End;

{ ---------------- representation des types ---------------- }

Function MemOf(T : LongInt) : LongInt; Register;
Begin
  T := FullOf(T);
  If T <= 0 Then Begin MemOf := M_I4; Exit; End;
  Case Ty^[T]^.Kind Of
    TK_ARRAY, TK_RECORD, TK_TASK, TK_PROT, TK_CLASS : MemOf := M_ST;
    TK_UINT : MemOf := M_I8;
    TK_UREAL : MemOf := M_R8;
    TK_STRLIT, TK_AGG : MemOf := M_ST;
  Else
    If Ty^[T]^.Mem = 0 Then MemOf := M_I4 Else MemOf := Ty^[T]^.Mem;
  End;
End;

Function SizeOfT(T : LongInt) : LongInt; Register;
Begin
  T := FullOf(T);
  If T <= 0 Then SizeOfT := 4 Else SizeOfT := Ty^[T]^.Size;
End;

{ tableau contraint a bornes statiques ? }
Function StaticArr(T : LongInt) : Boolean; Register;
Var I : LongInt;
Begin
  StaticArr := False;
  T := FullOf(T);
  If (T <= 0) Or (Ty^[T]^.Kind <> TK_ARRAY) Or Not Ty^[T]^.Constr Then Exit;
  For I := 1 To Ty^[T]^.NDim Do
    If Not (Ty^[T]^.Bnd[I, 0].St And Ty^[T]^.Bnd[I, 1].St) Then Exit;
  StaticArr := True;
End;

{ taille statique connue ? }
Function StaticSize(T : LongInt) : Boolean;
Begin
  T := FullOf(T);
  If T <= 0 Then Begin StaticSize := True; Exit; End;
  Case Ty^[T]^.Kind Of
    TK_ARRAY : StaticSize := StaticArr(T) And Not Ty^[T]^.DynSize;
    TK_RECORD, TK_TASK, TK_PROT : StaticSize := Not Ty^[T]^.DynSize;
    TK_CLASS : StaticSize := False;
  Else StaticSize := True;
  End;
End;

{ bloc de bornes statique dans les donnees }
Function BoundsData(T : LongInt) : LongInt;
Var I, D : LongInt;
Begin
  T := FullOf(T);
  If Ty^[T]^.BndData >= 0 Then Begin BoundsData := Ty^[T]^.BndData; Exit; End;
  D := DataAlloc(8 * Ty^[T]^.NDim, 4);
  For I := 1 To Ty^[T]^.NDim Do
  Begin
    BufPutD(DataB, D + 8 * (I - 1), Ty^[T]^.Bnd[I, 0].V);
    BufPutD(DataB, D + 8 * (I - 1) + 4, Ty^[T]^.Bnd[I, 1].V);
  End;
  Ty^[T]^.BndData := D;
  BoundsData := D;
End;

{ bloc de bornes d'une suite de valeurs }
Function BoundsDataLH(Lo, Hi : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := DataAlloc(8, 4);
  BufPutD(DataB, D, Lo);
  BufPutD(DataB, D + 4, Hi);
  BoundsDataLH := D;
End;

{ adresse du bloc des bornes d'un type tableau contraint }
Procedure PushBounds(T : LongInt);
Begin
  T := FullOf(T);
  If StaticArr(T) Then Begin If NoEmit = 0 Then Emit(IR_PUSHDATA, BoundsData(T), 0, 0); End
  Else PushSlotAddr(Ty^[T]^.BndLev, Ty^[T]^.BndOfs);
End;

{ adresse des donnees sur la pile -> pointeur gras }
Procedure MakeFat(T : LongInt);
Begin
  PushBounds(T);
  Emit(IR_SWAP, 0, 0, 0);
End;

{ taille d'un element de tableau }
Function ElemSize(T : LongInt) : LongInt;
Begin
  ElemSize := SizeOfT(Ty^[FullOf(T)]^.Elem);
End;

{ nombre d'elements statique }
Function StaticLen(T : LongInt; D : LongInt) : Int64;
Var L : Int64;
Begin
  T := FullOf(T);
  L := Ty^[T]^.Bnd[D, 1].V - Ty^[T]^.Bnd[D, 0].V + 1;
  If L < 0 Then L := 0;
  StaticLen := L;
End;

Procedure PushR8Const(R : Double);
Var B : Array[0..1] Of LongInt;
Begin
  Move(R, B, 8);
  Emit(IR_PUSHR, B[0], B[1], 0);
End;

{ ---------------- etiquettes d'erreur ---------------- }

Function RangeErrLab : LongInt;
Begin
  If G.ErrLab = 0 Then G.ErrLab := NewLabel;
  If NoEmit = 0 Then G.ErrUsed := 1;
  RangeErrLab := G.ErrLab;
End;

Function IndexErrLab : LongInt;
Begin
  If G.IdxLab = 0 Then G.IdxLab := NewLabel;
  If NoEmit = 0 Then G.IdxUsed := 1;
  IndexErrLab := G.IdxLab;
End;

{ ---------------- controles d'intervalle ---------------- }

{ bornes d'un scalaire (statiques) }
Function ScalarBounds(T : LongInt; Var Lo, Hi : Int64) : Boolean;
Begin
  ScalarBounds := False;
  T := FullOf(T);
  If (T <= 0) Or Not (Ty^[T]^.Kind In [TK_INT, TK_MOD, TK_ENUM]) Then Exit;
  If Not (Ty^[T]^.Lo.St And Ty^[T]^.Hi.St) Then Exit;
  Lo := Ty^[T]^.Lo.V; Hi := Ty^[T]^.Hi.V;
  ScalarBounds := True;
End;

{ la valeur d'un type S entre-t-elle toujours dans T ? }
Function RangeIncluded(S, T : LongInt) : Boolean;
Var SL, SH, TL, TH : Int64;
Begin
  RangeIncluded := False;
  If FullOf(S) = FullOf(T) Then Begin RangeIncluded := True; Exit; End;
  If Not ScalarBounds(T, TL, TH) Then Exit;
  If Not ScalarBounds(S, SL, SH) Then Exit;
  RangeIncluded := (SL >= TL) And (SH <= TH);
End;

{ controle de la valeur (sur la pile, de type S) pour le sous-type T }
Procedure CheckRange(T, S : LongInt);
Var Lo, Hi, W : Int64; P : PType; K, L : LongInt;
Begin
  If NoChecks Or (NoEmit > 0) Then Exit;
  T := FullOf(T);
  If T <= 0 Then Exit;
  P := Ty^[T];
  If P^.Kind In [TK_INT, TK_ENUM, TK_MOD] Then
  Begin
    If (S > 0) And RangeIncluded(S, T) Then Exit;
    If P^.Lo.St And P^.Hi.St Then
    Begin
      Lo := P^.Lo.V; Hi := P^.Hi.V;
      If P^.Size = 8 Then
      Begin
        If (S > 0) And (Ty^[FullOf(S)]^.Size = 8) And (Lo = Ty^[BaseOf(T)]^.Lo.V) And (Hi = Ty^[BaseOf(T)]^.Hi.V) And (P^.Kind <> TK_MOD) Then Exit;
        If (P^.Kind = TK_MOD) And (Lo = 0) And (Hi = -1) Then Exit;
        L := RangeErrLab;
        Emit(IR_DUP, 8, 0, 0);
        Emit(IR_PUSHL, LongInt(Lo And $FFFFFFFF), LongInt(Lo Shr 32), 0);
        Emit4(IR_JCMP, L, CC_LT, OK_I8, 0);
        Emit(IR_DUP, 8, 0, 0);
        Emit(IR_PUSHL, LongInt(Hi And $FFFFFFFF), LongInt(Hi Shr 32), 0);
        If P^.Kind = TK_MOD Then Emit4(IR_JCMP, L, CC_GT, OK_U8, 0) Else Emit4(IR_JCMP, L, CC_GT, OK_I8, 0);
        Exit;
      End;
      If (Lo <= -2147483647 - 1) And (Hi >= 2147483647) Then Exit;
      If (P^.Kind = TK_MOD) And (Lo = 0) And (Hi >= 4294967295) Then Exit;
      W := Hi - Lo;
      L := RangeErrLab;
      Emit(IR_DUP, 4, 0, 0);
      If Lo <> 0 Then Emit(IR_ADDI, LongInt(-Lo), 0, 0);
      Emit(IR_PUSHI, LongInt(W), 0, 0);
      Emit4(IR_JCMP, L, CC_GT, OK_U4, 0);
    End
    Else
    Begin
      { bornes dynamiques }
      L := RangeErrLab;
      K := OK_I4; If P^.Kind = TK_MOD Then K := OK_U4;
      If P^.Size = 8 Then Begin If K = OK_I4 Then K := OK_I8 Else K := OK_U8; End;
      Emit(IR_DUP, VSizeOf(T), 0, 0);
      If P^.Lo.St Then
      Begin
        If P^.Size = 8 Then Emit(IR_PUSHL, LongInt(P^.Lo.V And $FFFFFFFF), LongInt(P^.Lo.V Shr 32), 0)
        Else Emit(IR_PUSHI, LongInt(P^.Lo.V), 0, 0);
      End
      Else LoadSlot(P^.Lo.Lev, P^.Lo.Ofs, P^.Mem, P^.Size);
      Emit4(IR_JCMP, L, CC_LT, K, 0);
      Emit(IR_DUP, VSizeOf(T), 0, 0);
      If P^.Hi.St Then
      Begin
        If P^.Size = 8 Then Emit(IR_PUSHL, LongInt(P^.Hi.V And $FFFFFFFF), LongInt(P^.Hi.V Shr 32), 0)
        Else Emit(IR_PUSHI, LongInt(P^.Hi.V), 0, 0);
      End
      Else LoadSlot(P^.Hi.Lev, P^.Hi.Ofs, P^.Mem, P^.Size);
      Emit4(IR_JCMP, L, CC_GT, K, 0);
    End;
  End
  Else If (P^.Kind In [TK_FLOAT, TK_FIXED]) And P^.HasRange Then
  Begin
    If (S > 0) And (FullOf(S) = T) Then Exit;
    L := RangeErrLab;
    Emit(IR_DUP, 8, 0, 0);
    PushR8Const(P^.LoF);
    Emit4(IR_JCMP, L, CC_LT, OK_R8, 0);
    Emit(IR_DUP, 8, 0, 0);
    PushR8Const(P^.HiF);
    Emit4(IR_JCMP, L, CC_GT, OK_R8, 0);
  End;
End;

{ ---------------- constantes ---------------- }


Procedure PushInt(V : Int64; T : LongInt);
Begin
  If VKOf(T) = VK_I8 Then Emit(IR_PUSHL, LongInt(V And $FFFFFFFF), LongInt(V Shr 32), 0)
  Else If VKOf(T) = VK_R8 Then PushR8Const(V)
  Else Emit(IR_PUSHI, LongInt(V), 0, 0);
End;

{ ---------------- conversions de valeurs ---------------- }

Function CKind(T : LongInt) : LongInt;
Begin
  T := FullOf(T);
  If T <= 0 Then Begin CKind := C_I4; Exit; End;
  Case Ty^[T]^.Kind Of
    TK_FLOAT, TK_FIXED, TK_UREAL : CKind := C_R8;
    TK_UINT : CKind := C_I8;
    TK_MOD : If Ty^[T]^.Size = 8 Then CKind := C_U8 Else CKind := C_U4;
    TK_INT : If Ty^[T]^.Size = 8 Then CKind := C_I8 Else CKind := C_I4;
  Else CKind := C_I4;
  End;
End;

{ valeur de type S sur la pile -> type T (numeriques), avec controle }
Procedure ConvertNum(S, T : LongInt; Check : Boolean);
Var CS, CT : LongInt;
Begin
  If (S <= 0) Or (T <= 0) Then Exit;
  CS := CKind(S); CT := CKind(T);
  If (CS = C_R8) And (CT <> C_R8) Then
  Begin
    { reel -> entier : arrondi au plus proche (Ada) }
    CallLibIR('F2I', VK_I8);
    CS := C_I8;
    If CT <> C_I8 Then Begin Emit(IR_CONV, C_I8, CT, Ord(Check And Not NoChecks)); CS := CT; End;
  End
  Else If CS <> CT Then
  Begin
    If (CT = C_R8) Then Emit(IR_CONV, CS, CT, 0)
    Else Emit(IR_CONV, CS, CT, Ord(Check And Not NoChecks));
  End;
  If Check Then CheckRange(T, S);
End;

{ ---------------- litteraux dans les donnees ---------------- }

{ chaine de la table SPool -> donnees ; renvoie le deplacement }
Function DataLit(K : LongInt; ESize : LongInt) : LongInt;
Var D, I, N : LongInt;
Begin
  N := SLitLen^[K];
  D := DataAlloc(N * ESize + 1, 4);
  For I := 0 To N - 1 Do
  Begin
    If ESize = 1 Then DataB.P^[D + I] := SPool^[SLitStart^[K] + I]
    Else BufPutD(DataB, D + I * ESize, SPool^[SLitStart^[K] + I]);
  End;
  DataLit := D;
End;

Function DataStr(Const S : String) : LongInt;
Var D, I : LongInt;
Begin
  D := DataAlloc(Length(S) + 1, 4);
  For I := 1 To Length(S) Do DataB.P^[D + I - 1] := Ord(S[I]);
  DataStr := D;
End;

{ ---------------- exceptions ---------------- }

Function FullName(E : PEnt) : String;
Var S : String; R : PRegion;
Begin
  S := UpStr(DispOf(E^.Name));
  R := E^.Region;
  While (R <> Nil) And (R^.Owner <> Nil) And (R <> RStd) And (R^.Kind <> RK_LIB) Do
  Begin
    If R^.Owner^.Kind In [EK_PKG, EK_SUB] Then S := UpStr(DispOf(R^.Owner^.Name)) + '.' + S;
    R := R^.Owner^.Region;
    If (R <> Nil) And (R^.Kind = RK_PKGBODY) And (R^.Spec <> Nil) Then R := R^.Spec;
  End;
  FullName := S;
End;

Function ExcOf(E : PEnt) : PEnt;
Var K : LongInt;
Begin
  K := 0;
  While (E^.Alias <> Nil) And (K < 20) Do Begin E := E^.Alias; Inc(K); End;
  ExcOf := E;
End;

{ identite d'une exception : bloc [adresse du nom][longueur] }
Function ExcData(E : PEnt) : LongInt;
Var D, S : LongInt; Nm : String;
Begin
  E := ExcOf(E);
  If E^.ExcData <= 0 Then
  Begin
    Nm := FullName(E);
    S := DataStr(Nm);
    D := DataAlloc(8, 4);
    AddFix(True, D, FX_DATA, 0);
    BufPutD(DataB, D, S);
    BufPutD(DataB, D + 4, Length(Nm));
    E^.ExcData := D;
  End;
  ExcData := E^.ExcData;
End;

Procedure PushExc(E : PEnt);
Begin
  If NoEmit > 0 Then Exit;
  Emit(IR_PUSHDATA, ExcData(E), 0, 0);
End;

{ ---------------- pile secondaire ---------------- }

Procedure SSMarkSave(Slot : LongInt);
Begin
  Emit(IR_LDBSS, SSPtrOfs, M_I4, 4);
  Emit(IR_STLOC, Slot, M_I4, 4);
End;

Procedure SSMarkRestore(Slot : LongInt);
Begin
  Emit(IR_LDLOC, Slot, M_I4, 4);
  Emit(IR_STBSS, SSPtrOfs, M_I4, 4);
End;

{ taille (I4) sur la pile -> adresse d'un bloc a zero sur la pile secondaire }
Procedure SSAlloc;
Begin
  G.SSUsed := True;
  CallLibIR('SS_Alloc', VK_I4);
End;

{ taille sur la pile -> bloc a zero dans le tas }
Procedure HeapAlloc;
Begin
  Emit(IR_INTR, INX_ALLOC, 0, 0);
End;

{ insertion d'une operation a la position P de l'IR }
Procedure IRInsert(P : LongInt; Op, A, B, C : LongInt);
Var I : LongInt;
Begin
  If NoEmit > 0 Then Exit;
  Emit(IR_NOP, 0, 0, 0);
  For I := IRCnt - 1 DownTo P + 1 Do IR^[I] := IR^[I - 1];
  IR^[P].Op := Op; IR^[P].A := A; IR^[P].B := B; IR^[P].C := C; IR^[P].D := 0;
End;

{ ligne courante (pour les messages d'execution) }
Procedure EmitLine(Ln, Cl : LongInt); Register;
Var V : LongInt;
Begin
  If (NoEmit > 0) Or (Ln <= 0) Then Exit;
  V := ((Cl Shr 16) And $FF) Shl 16 Or (Ln And $FFFF);
  If (Ln = CurStmtLn) And (V Shr 16 = CurStmtFile) And (IRCnt > 0) Then Exit;
  CurStmtLn := Ln; CurStmtFile := V Shr 16;
  Emit(IR_LINE, Ln, (Cl Shr 16) And $FF, 0);
  If ((Cl Shr 16) And $FF) <> 0 Then
  Begin
    Emit(IR_PUSHI, V, 0, 0);
    Emit(IR_STBSS, CurLineOfs, M_I4, 4);
  End;
End;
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
Procedure AluRR(N, Dst, Src : LongInt); Register; Begin OpRR(N * 8 + 1, Dst, Src); End;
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
Procedure Alu16(N, D, S : LongInt); Register; Begin RR(N * 8 + 1, D, S); End;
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

Procedure MovI16(R, V : LongInt); Register; Begin CB($B8 + R); CW(V And $FFFF); End;
Procedure Psh(R : LongInt); Register; Begin CB($50 + R); End;
Procedure Pp(R : LongInt); Register; Begin CB($58 + R); End;
Procedure PshM(Sg, Ba, D : LongInt); Register; Begin OpX($FF, 6, Sg, Ba, D); End;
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
Procedure Pop32(Lo, Hi : LongInt); Register; Begin Pp(Lo); Pp(Hi); End;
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

Procedure LabRef16(L : LongInt); Register; Begin JPatAdd(CodeB.Len Or $20000000, L); CW(0); End;
{ deplacement de l'etiquette depuis le debut de la fonction (IP) }
Procedure LabOfs16(L : LongInt); Begin JPatAdd(CodeB.Len Or $40000000, L); CW(0); End;
Procedure Jmp86(L : LongInt); Register; Begin CB($E9); LabRef16(L); End;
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
    If P^.Frame > 60000 Then ErrorNoPos('Variables locales trop grandes pour MS-DOS dans ' + P^.Name + ' (' + GroupStr(P^.Frame) + ' octets, 60 000 au plus)');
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
  If (NoLx <> '') And Opt.Verbose Then OutLine('ADAC: importations absentes d''OS/2 :' + NoLx);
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
{ ==================================================================== }
{ Partie 8 - Expressions : noms, appels, operateurs, conversions       }
{ ==================================================================== }
{ Expr(N, Exp) produit la valeur de N, le type attendu Exp (0 : aucun) }
{ guidant la resolution des surcharges ; la valeur est empilee dans la }
{ representation de Exp quand Exp est donne. TryType fait la meme      }
{ analyse a blanc (sans code ni message) pour choisir parmi plusieurs  }
{ interpretations ; ses resultats sont gardes dans un cache.           }
{ GenLoc donne l'emplacement d'un nom : case directe, adresse sur la   }
{ pile, pointeur gras (tableaux) ou simple valeur.                     }
{ ==================================================================== }

Const
  LK_NONE = 0; LK_SLOT = 1; LK_ADDR = 2; LK_FAT = 3; LK_VAL = 4;

Type
  TLoc = Record
    K, Lev, Ofs, Ty : LongInt;
    Ent : PEnt;
    IsVar : Boolean;
  End;

  TArgMap = Record
    N : LongInt;
    A : Array[0..63] Of PNode;
  End;

Var
  Epoch : LongInt;
  TCNode : Array[0..4095] Of PNode;
  TCExp, TCEp, TCRes : Array[0..4095] Of LongInt;
  TargetLoc : TLoc;          { cible de l'affectation (@) }
  TargetOk : Boolean;

Function Expr(N : PNode; Exp : LongInt) : LongInt; Forward;
Function GenLoc(N : PNode; Exp : LongInt; Var L : TLoc) : Boolean; Forward;
Function SubtypeInd(N : PNode) : LongInt; Forward;
Function GenRange(N : PNode; Exp : LongInt; Var T : LongInt) : Boolean; Forward;
Function UViewOf(T : LongInt) : LongInt; Forward;
Function GenAttr(N : PNode; Exp : LongInt; Var L : TLoc) : Boolean; Forward;
Function GenAgg(N : PNode; Exp : LongInt) : LongInt; Forward;
Function GenAlloc(N : PNode; Exp : LongInt) : LongInt; Forward;
Function ArrConv(S, T : LongInt; Ln, Cl : LongInt) : Boolean; Forward;
Procedure GenRaise(EN, MsgN : PNode; Ln, Cl : LongInt); Forward;

Function PtrHash(P : Pointer) : LongInt; Register;
Begin
{$IFDEF FPC}
  PtrHash := LongInt(PtrUInt(P) Shr 3);
{$ELSE}
  PtrHash := LongInt(P) Shr 3;
{$ENDIF}
End;

Function TryType(N : PNode; Exp : LongInt) : LongInt;
Var H, S, F, T, IC, LC : LongInt;
Begin
  TryType := 0;
  If N = Nil Then Exit;
  H := (PtrHash(N) Xor (Exp * 31)) And 4095;
  If (TCNode[H] = N) And (TCExp[H] = Exp) And (TCEp[H] = Epoch) Then Begin TryType := TCRes[H]; Exit; End;
  Inc(NoEmit); Inc(Suppress);
  S := SupErrs;
  If G.Fn_ > 0 Then F := Fn^[G.Fn_]^.Frame Else F := 0;
  IC := IRCnt; LC := LabelCnt;
  T := Expr(N, Exp);
  If SupErrs <> S Then T := 0;
  SupErrs := S;
  If G.Fn_ > 0 Then Fn^[G.Fn_]^.Frame := F;
  Dec(NoEmit); Dec(Suppress);
  IRCnt := IC;
  H := (PtrHash(N) Xor (Exp * 31)) And 4095;
  TCNode[H] := N; TCExp[H] := Exp; TCEp[H] := Epoch; TCRes[H] := T;
  TryType := T;
End;

{ ---------------- compatibilite des types ---------------- }

Function IsCharType(T : LongInt) : Boolean;
Begin
  T := BaseOf(T);
  IsCharType := (T > 0) And (Ty^[T]^.Kind = TK_ENUM) And Ty^[T]^.IsChar;
End;

{ une valeur de type T convient-elle la ou Exp est attendu ? }
Function Covers(Exp, T : LongInt) : Boolean;
Var BE, BT, KE : LongInt;
Begin
  Covers := True;
  If (Exp = 0) Or (T = 0) Then Exit;
  BE := BaseOf(Exp); BT := BaseOf(T);
  If BE = BT Then Exit;
  KE := KindOf(BE);
  Case Ty^[BT]^.Kind Of
    TK_UINT : If KE In [TK_INT, TK_MOD, TK_UINT] Then Exit;
    TK_UREAL : If KE In [TK_FLOAT, TK_FIXED, TK_UREAL] Then Exit;
    TK_NULLT : If KE In [TK_ACCESS, TK_ACCSUB] Then Exit;
    TK_STRLIT : If IsStringT(BE) Then Exit;
    TK_AGG : If KE In [TK_ARRAY, TK_RECORD] Then Exit;
  End;
  If KE = TK_CLASS Then
  Begin
    If DerivesFrom(T, Exp) Then Exit;
  End;
  { acces anonymes (parametres access T) }
  If (KE = TK_ACCESS) And (KindOf(BT) = TK_ACCESS) And (Ty^[FullOf(Exp)]^.AccAnon Or Ty^[FullOf(T)]^.AccAnon) Then
  Begin
    If BaseOf(Ty^[FullOf(Exp)]^.Desig) = BaseOf(Ty^[FullOf(T)]^.Desig) Then Exit;
    If IsClass(Ty^[FullOf(Exp)]^.Desig) And DerivesFrom(Ty^[FullOf(T)]^.Desig, Ty^[FullOf(Exp)]^.Desig) Then Exit;
  End;
  { universel attendu }
  If (KE = TK_UINT) And IsInteger(BT) Then Exit;
  If (KE = TK_UREAL) And IsReal(BT) Then Exit;
  Covers := False;
End;

{ type specifique (non universel) ? }
Function Specific(T : LongInt) : Boolean;
Begin
  Specific := (T > 0) And Not (KindOf(T) In [TK_UINT, TK_UREAL, TK_NULLT, TK_STRLIT, TK_AGG, TK_VOID]);
End;

{ ---------------- noms ---------------- }

{ objet (variable, constante, parametre) }
Function IsObjEnt(E : PEnt) : Boolean;
Begin
  IsObjEnt := (E <> Nil) And (E^.Kind In [EK_VAR, EK_CONST, EK_NUM]);
End;

{ valeur d'un objet sur la pile / emplacement }
Procedure ObjLoc(E : PEnt; Var L : TLoc);
Var T : LongInt;
Begin
  FillChar(L, SizeOf(L), 0);
  T := E^.Ty;
  L.Ty := T; L.Ent := E;
  L.IsVar := (E^.Kind = EK_VAR);
  E^.Used := True;
  If (E^.Kind = EK_NUM) Or ((E^.Kind = EK_CONST) And E^.HasVal And (E^.Lev = -2)) Then
  Begin
    { nombre nomme ou constante statique sans case }
    L.K := LK_VAL;
    If NoEmit > 0 Then Exit;
    If IsReal(T) Or (KindOf(T) = TK_UREAL) Then PushR8Const(E^.FV)
    Else If E^.SV > 0 Then
    Begin
      { constante chaine statique }
      Emit(IR_PUSHI, BoundsDataLH(1, SLitLen^[E^.SV]), 0, 0);
      L.K := LK_FAT;
    End
    Else PushInt(E^.IV, T);
    Exit;
  End;
  If IsArray(T) And E^.FatSlot Then
  Begin
    L.K := LK_FAT;
    LoadSlot(E^.Lev, E^.Ofs, M_I8, 8);
    Exit;
  End;
  If E^.ByRef Then
  Begin
    LoadSlot(E^.Lev, E^.Ofs, M_I4, 4);
    L.K := LK_ADDR;
    Exit;
  End;
  L.K := LK_SLOT; L.Lev := E^.Lev; L.Ofs := E^.Ofs;
End;

{ emplacement -> valeur (tableaux : pointeur gras ; articles : adresse) }
Procedure LoadLoc(Var L : TLoc);
Var M : LongInt;
Begin
  Case L.K Of
    LK_SLOT :
      If IsArray(L.Ty) Then Begin PushSlotAddr(L.Lev, L.Ofs); MakeFat(L.Ty); L.K := LK_FAT; End
      Else If IsComposite(L.Ty) Then PushSlotAddr(L.Lev, L.Ofs)
      Else LoadSlot(L.Lev, L.Ofs, MemOf(L.Ty), SizeOfT(L.Ty));
    LK_ADDR :
      If IsArray(L.Ty) Then Begin MakeFat(L.Ty); L.K := LK_FAT; End
      Else If Not IsComposite(L.Ty) Then
      Begin
        M := MemOf(L.Ty);
        Emit(IR_LDIND, 0, M, MemSize(M, SizeOfT(L.Ty)));
      End;
  End;
  If L.K <> LK_FAT Then L.K := LK_VAL;
End;

{ emplacement -> adresse (tableau statique : adresse des donnees ; sinon gras) }
Function AddrLoc(Var L : TLoc; Ln, Cl : LongInt) : Boolean;
Begin
  AddrLoc := True;
  Case L.K Of
    LK_SLOT : Begin PushSlotAddr(L.Lev, L.Ofs); L.K := LK_ADDR; End;
    LK_ADDR, LK_FAT : ;
    LK_VAL :
      If Not IsComposite(L.Ty) Then
      Begin
        { valeur scalaire : copie dans une case temporaire }
        L.Ofs := LocalAlloc(8, 4);
        L.Lev := G.Level;
        If VKOf(L.Ty) = VK_I4 Then Emit(IR_STLOC, L.Ofs, M_I4, 4)
        Else If VKOf(L.Ty) = VK_R8 Then Emit(IR_STLOC, L.Ofs, M_R8, 8)
        Else Emit(IR_STLOC, L.Ofs, M_I8, 8);
        Emit(IR_LDLOCA, L.Ofs, 0, 0);
        L.K := LK_ADDR;
        AddrLoc := False;
      End
      Else L.K := LK_ADDR;
  End;
End;

{ emplacement d'un tableau -> pointeur gras }
Procedure FatLoc(Var L : TLoc);
Begin
  If L.K = LK_FAT Then Exit;
  If L.K = LK_SLOT Then PushSlotAddr(L.Lev, L.Ofs);
  MakeFat(L.Ty);
  L.K := LK_FAT;
End;

{ ---------------- correspondance des arguments ---------------- }

Function MapArgs(S : PSubInfo; Args, First : PNode; Var M : TArgMap) : Boolean;
Var I, Pos, K : LongInt; A, C : PNode; Found : Boolean;
Begin
  MapArgs := False;
  M.N := S^.NP;
  For I := 0 To S^.NP - 1 Do M.A[I] := Nil;
  Pos := 0;
  If First <> Nil Then
  Begin
    If S^.NP = 0 Then Exit;
    M.A[0] := First; Pos := 1;
  End;
  A := Args;
  While A <> Nil Do
  Begin
    If A^.L = Nil Then
    Begin
      If (A^.A <> Nil) And (A^.A^.K In [NK_RANGE, NK_SUBIND, NK_OTHERS, NK_BOX]) Then Exit;
      If Pos >= S^.NP Then Exit;
      M.A[Pos] := A^.A; Inc(Pos);
    End
    Else
    Begin
      C := A^.L;
      If (C^.Nx <> Nil) Or (C^.K <> NK_ID) Then Exit;
      Found := False;
      For K := 0 To S^.NP - 1 Do
        If S^.P^[K].Name = C^.N Then
        Begin
          If M.A[K] <> Nil Then Exit;
          M.A[K] := A^.A; Found := True;
          Break;
        End;
      If Not Found Then Exit;
    End;
    A := A^.Nx;
  End;
  For I := 0 To S^.NP - 1 Do
    If (M.A[I] = Nil) And (S^.P^[I].Def = Nil) Then Exit;
  MapArgs := True;
End;

{ type du resultat d'une entite appelable (0 : procedure) }
Function ResultOf(E : PEnt) : LongInt;
Begin
  ResultOf := 0;
  Case E^.Kind Of
    EK_ENUMLIT : ResultOf := E^.Ty;
    EK_SUB, EK_ATTRSUB, EK_ENTRY : If (E^.Sub <> Nil) And E^.Sub^.IsFunc Then ResultOf := E^.Sub^.RetTy;
  End;
End;

{ le candidat E convient-il ? (Score : 0 non, 1 oui, 2 exact) }
Function CandScore(E : PEnt; Args, First : PNode; Exp : LongInt) : LongInt;
Var M : TArgMap; I, T, FT, Sc : LongInt;
Begin
  CandScore := 0;
  If E^.Kind = EK_ENUMLIT Then
  Begin
    If (Args <> Nil) Or (First <> Nil) Or (Exp = TVoid) Then Exit;
    If Covers(Exp, E^.Ty) Then CandScore := 2;
    Exit;
  End;
  If (E^.Sub = Nil) Then Exit;
  If Exp = TVoid Then Begin If E^.Sub^.IsFunc Then Exit; End
  Else If Not E^.Sub^.IsFunc Then Exit
  Else If Not Covers(Exp, E^.Sub^.RetTy) Then Exit;
  If Not MapArgs(E^.Sub, Args, First, M) Then Exit;
  Sc := 2;
  For I := 0 To M.N - 1 Do
    If M.A[I] <> Nil Then
    Begin
      FT := E^.Sub^.P^[I].Ty;
      T := TryType(M.A[I], FT);
      If T = 0 Then Exit;
      If Not Covers(FT, T) Then
      Begin
        { operande de controle de classe : appel distribuant }
        If Not (IsClass(T) And (E^.Sub^.Slot > 0) And (BaseOf(SpecOfClass(T)) = BaseOf(FT))) Then Exit;
      End;
      If BaseOf(T) <> BaseOf(FT) Then Sc := 1;
    End;
  CandScore := Sc;
End;

{ dialecte DEV-COOLS (ADA86, ADACW32) : Put (X) / Put_Line (X) de Text_IO
  pour un scalaire sans instance d'Integer_IO, Float_IO ou Enumeration_IO.
  L'argument devient X'Image sans l'espace de tete (attribut interne
  Z_IMAGE) ; vrai si l'appel a ete recrit }
Function DialectPut(Var Cs : Array Of PEnt; NC : LongInt; Args, First : PNode; Const Nm : String) : Boolean;
Var I, N, T : LongInt; A, It, X : PNode; Ok : Boolean; U : String;
Begin
  DialectPut := False;
  U := UpStr(Nm);
  If ((U <> 'PUT') And (U <> 'PUT_LINE')) Or (First <> Nil) Or (Args = Nil) Then Exit;
  Ok := False;
  For I := 0 To NC - 1 Do
    If (Cs[I]^.Region <> Nil) And (Cs[I]^.Region^.Owner <> Nil) And (Cs[I]^.Region^.Owner^.Name = NameId('TEXT_IO')) Then Ok := True;
  If Not Ok Then Exit;
  N := 0; A := Args; It := Nil;
  While A <> Nil Do
  Begin
    Inc(N);
    If A^.L = Nil Then It := A;
    A := A^.Nx;
  End;
  If (N > 2) Or (It = Nil) Or (It^.A = Nil) Or (It^.Nx <> Nil) Then Exit;
  If (It^.A^.K = NK_ATTR) And (NameOf(It^.A^.N) = 'Z_IMAGE') Then Exit;
  T := TryType(It^.A, 0);
  If (T = 0) Or Not IsScalar(T) Or IsCharType(T) Then Exit;
  X := NewNode(NK_ATTR, It^.A^.Ln, It^.A^.Cl);
  X^.N := NameId('Z_IMAGE');
  X^.A := It^.A;
  It^.A := X;
  DialectPut := True;
End;

{ choix parmi les candidats (Cand) }
Function ChooseCand(Var Cs : Array Of PEnt; NC : LongInt; Args, First : PNode; Exp : LongInt; Ln, Cl : LongInt; Const Nm : String) : PEnt;
Var I, S, Best, NBest : LongInt; R : PEnt; Sc : Array[0..63] Of LongInt;
Begin
  ChooseCand := Nil;
  Best := 0; NBest := 0; R := Nil;
  For I := 0 To NC - 1 Do
  Begin
    S := CandScore(Cs[I], Args, First, Exp);
    Sc[I] := S;
    If S > Best Then Begin Best := S; NBest := 1; R := Cs[I]; End
    Else If (S = Best) And (S > 0) Then Inc(NBest);
  End;
  If (Best = 0) And DialectPut(Cs, NC, Args, First, Nm) Then
  Begin
    ChooseCand := ChooseCand(Cs, NC, Args, First, Exp, Ln, Cl, Nm);
    Exit;
  End;
  If Best = 0 Then
  Begin
    If NC = 1 Then
    Begin
      { un seul candidat : messages precis }
      R := Cs[0];
      If (R^.Kind = EK_SUB) And (R^.Sub <> Nil) Then
      Begin
        If (Exp = TVoid) And R^.Sub^.IsFunc Then ErrorAt(Ln, Cl, 'appel de la fonction ''' + Nm + ''' utilis' + #130 + ' comme une instruction')
        Else If (Exp <> TVoid) And Not R^.Sub^.IsFunc Then ErrorAt(Ln, Cl, 'la proc' + #130 + 'dure ''' + Nm + ''' ne renvoie pas de valeur')
        Else ErrorAt(Ln, Cl, 'arguments incorrects pour ''' + Nm + '''');
      End
      Else ErrorAt(Ln, Cl, 'usage incorrect de ''' + Nm + '''');
    End
    Else ErrorAt(Ln, Cl, 'aucune interpr' + #130 + 'tation de ''' + Nm + ''' ne convient');
    Exit;
  End;
  If NBest > 1 Then
  Begin
    { candidats de priorite basse (extensions) : ecartes s'il en reste un autre }
    S := 0;
    For I := 0 To NC - 1 Do
      If (Sc[I] = Best) And Not ((Cs[I]^.Sub <> Nil) And Cs[I]^.Sub^.LowPri) Then Inc(S);
    If (S > 0) And (S < NBest) Then
    Begin
      R := Nil;
      For I := 0 To NC - 1 Do
        If Sc[I] = Best Then
        Begin
          If (Cs[I]^.Sub <> Nil) And Cs[I]^.Sub^.LowPri Then Sc[I] := 0
          Else If R = Nil Then R := Cs[I];
        End;
    End;
  End;
  If NBest > 1 Then
  Begin
    { plusieurs : garder le plus interieur s'il a le meme profil }
    For I := 0 To NC - 1 Do
      If (Sc[I] = Best) And (Cs[I] <> R) Then
      Begin
        If (Cs[I]^.Sub <> Nil) And (R^.Sub <> Nil) And (Cs[I]^.Sub = R^.Sub) Then Continue;
        If (Cs[I]^.Kind = EK_SUB) And (R^.Kind = EK_SUB) And (Cs[I]^.Sub^.Alias = R) Then Continue;
        If (R^.Kind = EK_SUB) And (R^.Sub^.Alias = Cs[I]) Then Continue;
        ErrorAt(Ln, Cl, 'appel ambigu de ''' + Nm + '''');
        Exit;
      End;
  End;
  ChooseCand := R;
End;

{ ---------------- appels ---------------- }

{ entite finale d'un renommage / d'une primitive heritee }
Function FinalSub(E : PEnt) : PEnt;
Var K : LongInt;
Begin
  K := 0;
  While (E^.Kind = EK_SUB) And (E^.Sub <> Nil) And (E^.Sub^.Alias <> Nil) And (K < 50) Do
  Begin
    E := E^.Sub^.Alias; Inc(K);
  End;
  FinalSub := E;
End;

Function GenPredefCall(E : PEnt; Var M : TArgMap; Ln, Cl : LongInt) : LongInt; Forward;
Function GenIntrinsic(E : PEnt; Var M : TArgMap; Ln, Cl : LongInt) : LongInt; Forward;

Var PushDefReg : PRegion;  { region de declaration du sous-programme appele }

{ empile un argument pour le parametre formel P }
Procedure PushArg0(Var P : TParam; A : PNode; Ln, Cl : LongInt);
Var L : TLoc; T : LongInt;
Begin
  If A = Nil Then Exit;
  If (P.Mode = PM_IN) Or (P.Mode = PM_ACCESS) Then
  Begin
    If IsArray(P.Ty) Then
    Begin
      T := Expr(A, P.Ty);
      If T <> 0 Then ArrConv(T, P.Ty, A^.Ln, A^.Cl);
    End
    Else
    Begin
      T := Expr(A, P.Ty);
      If (T <> 0) And Not IsComposite(P.Ty) Then CheckRange(P.Ty, T);
    End;
    Exit;
  End;
  { out / in out : par reference }
  If Not GenLoc(A, P.Ty, L) Then Exit;
  If (L.Ent <> Nil) And Not L.IsVar And (L.K <> LK_VAL) Then
    ErrorAt(A^.Ln, A^.Cl, 'la constante ''' + DispOf(L.Ent^.Name) + ''' ne peut ' + #136 + 'tre modifi' + #130 + 'e');
  If (L.Ent <> Nil) Then L.Ent^.Assigned_ := True;
  If L.K = LK_VAL Then
  Begin
    If Not IsComposite(L.Ty) Then ErrorAt(A^.Ln, A^.Cl, 'variable attendue pour un param' + #138 + 'tre out');
  End;
  If IsArray(P.Ty) Then
  Begin
    FatLoc(L);
    ArrConv(L.Ty, P.Ty, A^.Ln, A^.Cl);
  End
  Else AddrLoc(L, Ln, Cl);
End;

{ une expression par defaut est resolue dans la region de la declaration
  du sous-programme (ex. Default_Fore d'une instance de Float_IO) }
Procedure PushArg(Var P : TParam; A : PNode; Ln, Cl : LongInt);
Var Sv : PChainSave;
Begin
  If (A = Nil) And (P.Def <> Nil) And (PushDefReg <> Nil) And (PushDefReg^.Active = 0) Then
  Begin
    New(Sv);
    ChainSave(Sv^);
    ChainSet(PushDefReg);
    PushArg0(P, P.Def, Ln, Cl);
    ChainRestore(Sv^);
    Dispose(Sv);
    Exit;
  End;
  If A = Nil Then A := P.Def;
  PushArg0(P, A, Ln, Cl);
End;

{ valeur renvoyee par un appel de fonction de type T }
Function RetVKOf(T : LongInt) : LongInt; Register;
Begin
  If T = 0 Then RetVKOf := VK_NONE
  Else If IsArray(T) Then RetVKOf := VK_I8
  Else If IsComposite(T) Then RetVKOf := VK_I4
  Else RetVKOf := VKOf(T);
End;

{ argument de controle de classe pour un appel distribuant (-1 : aucun) }
Function DispatchArg(E : PEnt; Var M : TArgMap) : LongInt;
Var I, CT, FT, AT : LongInt;
Begin
  DispatchArg := -1;
  If (E^.Sub = Nil) Or (E^.Sub^.Slot <= 0) Then Exit;
  CT := BaseOf(E^.Sub^.CtlTy);
  For I := 0 To M.N - 1 Do
  Begin
    FT := E^.Sub^.P^[I].Ty;
    If BaseOf(FT) = CT Then
    Begin
      If M.A[I] = Nil Then Continue;
      AT := TryType(M.A[I], 0);
      If (AT > 0) And IsClass(AT) Then Begin DispatchArg := I; Exit; End;
    End
    Else If (KindOf(FT) = TK_ACCESS) And (BaseOf(Ty^[FullOf(FT)]^.Desig) = CT) Then
    Begin
      If M.A[I] = Nil Then Continue;
      AT := TryType(M.A[I], 0);
      If (AT > 0) And (KindOf(AT) = TK_ACCESS) And IsClass(Ty^[FullOf(AT)]^.Desig) Then Begin DispatchArg := I; Exit; End;
    End;
  End;
End;

Procedure ParamLayout(S : PSubInfo); Forward;

Function GenCall(E : PEnt; Var M : TArgMap; Ln, Cl : LongInt) : LongInt;
Var F : PEnt; S : PSubInfo; I, D, Tmp, VK, RT, NA : LongInt; L : TLoc; Ctl : TParam;
Begin
  GenCall := 0;
  If E^.Kind = EK_ENUMLIT Then
  Begin
    If NoEmit = 0 Then PushInt(E^.IV, E^.Ty);
    GenCall := E^.Ty;
    Exit;
  End;
  S := E^.Sub;
  RT := 0;
  If S^.IsFunc Then RT := S^.RetTy Else RT := TVoid;
  F := FinalSub(E);
  { un type prive complete depuis la declaration change le passage }
  If (S^.Intr = 0) And (S^.ImpDll = 0) Then ParamLayout(S);
  If (F^.Sub <> S) And (F^.Sub^.Intr = 0) And (F^.Sub^.ImpDll = 0) Then ParamLayout(F^.Sub);
  If F^.Sub^.PredefOp <> 0 Then Begin GenCall := GenPredefCall(F, M, Ln, Cl); If RT <> TVoid Then GenCall := RT; Exit; End;
  If F^.Sub^.Intr <> 0 Then Begin GenIntrinsic(F, M, Ln, Cl); GenCall := RT; Exit; End;
  If F^.Sub^.Abstr And (DispatchArg(E, M) < 0) Then
  Begin
    ErrorAt(Ln, Cl, 'appel d''un sous-programme abstrait');
    Exit;
  End;
  GenCall := RT;
  VK := RetVKOf(RT);
  If RT = TVoid Then VK := VK_NONE;
  D := DispatchArg(E, M);
  Tmp := 0;
  If (D >= 0) And (NoEmit = 0) Then
  Begin
    { operande de controle evalue d'abord (adresse de l'objet) }
    Ctl := S^.P^[D];
    Ctl.Ty := 0;
    If KindOf(S^.P^[D].Ty) = TK_ACCESS Then Expr(M.A[D], 0)
    Else Begin If GenLoc(M.A[D], 0, L) Then AddrLoc(L, Ln, Cl); End;
    Tmp := LocalAlloc(4, 4);
    Emit(IR_STLOC, Tmp, M_I4, 4);
  End;
  NA := 0;
  For I := 0 To S^.NP - 1 Do
  Begin
    If (I = D) And (Tmp <> 0) Then Emit(IR_LDLOC, Tmp, M_I4, 4)
    Else Begin PushDefReg := E^.Region; PushArg(S^.P^[I], M.A[I], Ln, Cl); End;
    Inc(NA);
  End;
  If NoEmit > 0 Then Exit;
  { appel externe (pragma Import) }
  If F^.Sub^.ImpDll <> 0 Then
  Begin
    NA := 0;
    For I := 0 To S^.NP - 1 Do
      If VSizeOf(S^.P^[I].Ty) = 8 Then Inc(NA, 2) Else Inc(NA);
    If (F^.Sub^.Conv = 1) Then Emit4(IR_CALLIMP, ImportIndex(F^.Sub^.ImpDll, F^.Sub^.ImpName), NA, 1, VK)
    Else Emit4(IR_CALLIMP, ImportIndex(F^.Sub^.ImpDll, F^.Sub^.ImpName), NA, 0, VK);
    Exit;
  End;
  If F^.Sub^.HasLink Then PushFrame(F^.Sub^.Level - 1);
  If (D >= 0) And (Tmp <> 0) Then
  Begin
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    Emit(IR_LDIND, 0, M_I4, 4);
    Emit(IR_LDIND, 16 + 4 * (F^.Sub^.Slot - 1), M_I4, 4);
    Emit(IR_CALLP, VK, 0, 0);
  End
  Else
  Begin
    If F^.Sub^.Fn <= 0 Then Begin ErrorAt(Ln, Cl, 'sous-programme sans corps : ' + DispOf(F^.Name)); Exit; End;
    Emit(IR_CALL, F^.Sub^.Fn, VK, 0);
  End;
  If VK <> VK_NONE Then G.SSUsed := G.SSUsed Or IsComposite(RT);
End;

{ ---------------- noms : classement ---------------- }

Const
  NI_NONE = 0; NI_OBJ = 1; NI_TYPE = 2; NI_SUBS = 3; NI_PKG = 4; NI_EXC = 5;
  NI_EXPR = 6; NI_LOOP = 7;

Type
  TNameInfo = Record
    K : LongInt;
    E : PEnt;
    NC : LongInt;
    C : Array[0..63] Of PEnt;
    First : PNode;           { prefixe d'un appel sous forme pointee }
  End;

{ composant d'un article par son nom }
Function FindComp(T, Nm : LongInt) : PComp; Register;
Var C : PComp;
Begin
  FindComp := Nil;
  T := FullOf(SpecOfClass(T));
  If (T <= 0) Or Not (Ty^[T]^.Kind In [TK_RECORD, TK_TASK, TK_PROT]) Then Exit;
  C := Ty^[T]^.Comps;
  While C <> Nil Do
  Begin
    If C^.Name = Nm Then Begin FindComp := C; Exit; End;
    C := C^.Next;
  End;
End;

Procedure ClassifyName(N : PNode; Var NI : TNameInfo; Quiet : Boolean);
Var E : PEnt; I : LongInt; P : TNameInfo; R : PRegion; T, PT : LongInt;
Begin
  FillChar(NI, SizeOf(NI) - SizeOf(NI.C), 0);
  NI.K := NI_NONE; NI.NC := 0; NI.First := Nil; NI.E := Nil;
  Case N^.K Of
    NK_ID :
      Begin
        LookupName(N^.N);
        If (CandCnt = 0) And ImplicitUnit(N^.N) Then LookupName(N^.N);
        If CandCnt = 0 Then
        Begin
          If Not Quiet Then ErrorAt(N^.Ln, N^.Cl, '''' + DispOf(N^.N) + ''' non d' + #130 + 'clar' + #130);
          Exit;
        End;
        E := Cand[0];
      End;
    NK_SEL :
      Begin
        If N^.Op = 2 Then Begin NI.K := NI_EXPR; Exit; End;   { P.'c' }
        ClassifyName(N^.A, P, Quiet);
        Case P.K Of
          NI_PKG :
            Begin
              E := P.E;
              While (E^.Kind = EK_PKG) And (E^.Alias <> Nil) Do E := E^.Alias;
              R := E^.Pkg;
              If R = Nil Then Exit;
              LookupIn(R, N^.N, (R^.Active > 0));
              If (CandCnt = 0) And (E^.PkgBody <> Nil) And (E^.PkgBody^.Active > 0) Then LookupIn(E^.PkgBody, N^.N, True);
              If CandCnt = 0 Then
              Begin
                E := E^.Child;
                While E <> Nil Do
                Begin
                  If E^.Name = N^.N Then Begin CandCnt := 1; Cand[0] := E; Break; End;
                  E := E^.Sib;
                End;
              End;
              If CandCnt = 0 Then
              Begin
                If Not Quiet Then ErrorAt(N^.Ln, N^.Cl, '''' + DispOf(N^.N) + ''' n''est pas d' + #130 + 'clar' + #130 + ' dans ''' + NodeName(N^.A) + '''');
                Exit;
              End;
              E := Cand[0];
            End;
          NI_SUBS :
            Begin
              { nom developpe d'une entite locale : Proc.X }
              E := P.C[0];
              If (E^.Sub <> Nil) And (E^.Sub^.BodyReg <> Nil) And (E^.Sub^.BodyReg^.Active > 0) Then
              Begin
                LookupIn(E^.Sub^.BodyReg, N^.N, True);
                If CandCnt > 0 Then Begin E := Cand[0]; End
                Else Begin NI.K := NI_EXPR; Exit; End;
              End
              Else Begin NI.K := NI_EXPR; Exit; End;
            End;
          NI_LOOP :
            Begin
              NI.K := NI_EXPR; Exit;
            End;
          NI_OBJ, NI_EXPR :
            Begin
              { composant, ou appel sous forme pointee Obj.Op }
              NI.K := NI_EXPR;
              If P.K = NI_OBJ Then T := P.E^.Ty Else T := TryType(N^.A, 0);
              If T = 0 Then Exit;
              PT := T;
              If (KindOf(T) = TK_ACCESS) Then PT := Ty^[FullOf(T)]^.Desig;
              If FindComp(PT, N^.N) <> Nil Then Exit;
              If IsTagged(PT) Then
              Begin
                LookupName(N^.N);
                { primitives (ou operations de classe) visibles ou du paquetage du type }
                If (Ty^[BaseOf(SpecOfClass(PT))]^.Ent <> Nil) Then
                Begin
                  E := PEnt(Ty^[BaseOf(SpecOfClass(PT))]^.Ent);
                  R := E^.Region;
                  If R <> Nil Then
                  Begin
                    I := CandCnt;
                    LookupIn(R, N^.N, True);
                    If CandCnt = 0 Then LookupName(N^.N);
                  End;
                End;
                NI.NC := 0;
                For I := 0 To CandCnt - 1 Do
                  If (Cand[I]^.Kind = EK_SUB) And (Cand[I]^.Sub <> Nil) And (Cand[I]^.Sub^.NP > 0) Then
                    If Covers(Cand[I]^.Sub^.P^[0].Ty, PT) Or
                       ((KindOf(Cand[I]^.Sub^.P^[0].Ty) = TK_ACCESS) And (KindOf(T) = TK_ACCESS)) Then
                    Begin
                      NI.C[NI.NC] := Cand[I]; Inc(NI.NC);
                    End;
                If NI.NC > 0 Then
                Begin
                  NI.K := NI_SUBS; NI.First := N^.A; NI.E := NI.C[0];
                End;
              End;
              Exit;
            End;
        Else
          Exit;
        End;
      End;
    NK_ATTR :
      Begin
        If (NameOf(N^.N) = 'CLASS') Or (NameOf(N^.N) = 'BASE') Then
        Begin
          T := TypeOfName(N, Quiet);
          If T = 0 Then Exit;
          NI.K := NI_TYPE; NI.E := Nil;
          NI.NC := T;
          Exit;
        End;
        NI.K := NI_EXPR; Exit;
      End;
  Else
    NI.K := NI_EXPR; Exit;
  End;
  NI.E := E;
  If IsOverloadable(E) Then
  Begin
    NI.K := NI_SUBS;
    NI.NC := 0;
    For I := 0 To CandCnt - 1 Do
      If IsOverloadable(Cand[I]) And (NI.NC < 64) Then Begin NI.C[NI.NC] := Cand[I]; Inc(NI.NC); End;
    Exit;
  End;
  Case E^.Kind Of
    EK_VAR, EK_CONST, EK_NUM : NI.K := NI_OBJ;
    EK_TYPE : Begin NI.K := NI_TYPE; NI.NC := E^.Ty; End;
    EK_PKG, EK_GENPKG : NI.K := NI_PKG;
    EK_EXC : NI.K := NI_EXC;
    EK_LOOP, EK_LABEL : NI.K := NI_LOOP;
    EK_GENSUB : NI.K := NI_NONE;
  Else NI.K := NI_NONE;
  End;
End;

{ ---------------- tableaux : indices et tranches ---------------- }

{ pointeur gras dans une case temporaire ; renvoie la case }
Function FatToTemp : LongInt;
Var T : LongInt;
Begin
  T := LocalAlloc(8, 4);
  Emit(IR_STLOC, T, M_I8, 8);
  FatToTemp := T;
End;

{ indice (de type IT) sur la pile -> deplacement 0.. dans la dimension D }
Procedure IndexOffset(AT, D, FatT : LongInt; Static : Boolean);
Var Lo, W : Int64; L : LongInt;
Begin
  AT := FullOf(AT);
  If Static Then
  Begin
    Lo := Ty^[AT]^.Bnd[D, 0].V;
    W := StaticLen(AT, D);
    If Lo <> 0 Then Emit(IR_ADDI, LongInt(-Lo), 0, 0);
    If Not NoChecks Then
    Begin
      L := IndexErrLab;
      Emit(IR_DUP, 4, 0, 0);
      Emit(IR_PUSHI, LongInt(W), 0, 0);
      Emit4(IR_JCMP, L, CC_GE, OK_U4, 0);
    End;
  End
  Else
  Begin
    { bornes dans le bloc : [gras+4] -> [lo, hi] }
    Emit(IR_LDLOC, FatT + 4, M_I4, 4);
    Emit(IR_LDIND, 8 * (D - 1), M_I4, 4);
    Emit(IR_BIN, BO_SUB, OK_I4, 0);
    If Not NoChecks Then
    Begin
      L := IndexErrLab;
      Emit(IR_DUP, 4, 0, 0);
      Emit(IR_LDLOC, FatT + 4, M_I4, 4);
      Emit(IR_LDIND, 8 * (D - 1) + 4, M_I4, 4);
      Emit(IR_LDLOC, FatT + 4, M_I4, 4);
      Emit(IR_LDIND, 8 * (D - 1), M_I4, 4);
      Emit(IR_BIN, BO_SUB, OK_I4, 0);
      Emit(IR_ADDI, 1, 0, 0);
      Emit4(IR_JCMP, L, CC_GE, OK_U4, 0);
    End;
  End;
End;

{ longueur de la dimension D (I4) d'un tableau dont le gras est en case FatT }
Procedure PushDimLen(AT, D, FatT : LongInt);
Begin
  If StaticArr(AT) Then Emit(IR_PUSHI, LongInt(StaticLen(AT, D)), 0, 0)
  Else
  Begin
    Emit(IR_LDLOC, FatT + 4, M_I4, 4);
    Emit(IR_LDIND, 8 * (D - 1) + 4, M_I4, 4);
    Emit(IR_LDLOC, FatT + 4, M_I4, 4);
    Emit(IR_LDIND, 8 * (D - 1), M_I4, 4);
    Emit(IR_BIN, BO_SUB, OK_I4, 0);
    Emit(IR_ADDI, 1, 0, 0);
    CallLibIR('Non_Neg', VK_I4);
  End;
End;

{ A(I, J...) : element ; A(L .. H) : tranche }
Function GenIndex(N : PNode; Var PL : TLoc; Var L : TLoc) : Boolean;
Var AT, IT, D, NDim, Tmp, ES, ET : LongInt; A : PNode; Static : Boolean; RT, ST : LongInt;
Begin
  GenIndex := False;
  AT := FullOf(PL.Ty);
  If KindOf(AT) = TK_ACCESS Then
  Begin
    { dereference implicite : l'objet designe est une variable meme si
      le pointeur est une constante (Corriger ADAC), sauf acces constant }
    LoadLoc(PL);
    If Not NoChecks Then Emit(IR_NULLCHK, 0, 0, 0);
    PL.IsVar := Not Ty^[AT]^.AccConst; PL.Ent := Nil;
    AT := FullOf(Ty^[AT]^.Desig);
    If Not IsArray(AT) Then Begin ErrorAt(N^.Ln, N^.Cl, 'tableau attendu'); Exit; End;
    If StaticArr(AT) Then PL.K := LK_ADDR
    Else
    Begin
      { bloc [bornes][donnees] : gras = (p + 8 * n, p) }
      Emit(IR_DUP, 4, 0, 0);
      Emit(IR_ADDI, 8 * Ty^[AT]^.NDim, 0, 0);
      PL.K := LK_FAT;
    End;
    PL.Ty := AT;
  End;
  If Not IsArray(AT) Then Begin ErrorAt(N^.Ln, N^.Cl, '''' + NodeName(N^.A) + ''' n''est pas un tableau'); Exit; End;
  NDim := Ty^[AT]^.NDim;
  ET := Ty^[AT]^.Elem;
  ES := SizeOfT(ET);
  A := N^.L;
  { tranche ? }
  If (NDim = 1) And (A <> Nil) And (A^.Nx = Nil) And (A^.L = Nil) And
     ((A^.A^.K In [NK_RANGE, NK_SUBIND]) Or ((A^.A^.K = NK_ATTR) And (NameOf(A^.A^.N) = 'RANGE')) Or
      ((A^.A^.K In [NK_ID, NK_SEL]) And (TypeOfName(A^.A, True) <> 0))) Then
  Begin
    FatLoc(PL);
    If Not GenRange(A^.A, Ty^[AT]^.Idx[1], RT) Then Exit;
    If VKOf(RT) = VK_I8 Then
    Begin
      { bornes sur 64 bits -> 32 bits }
      Tmp := LocalAlloc(8, 4); Emit(IR_STLOC, Tmp, M_I8, 8);
      Emit(IR_CONV, C_I8, C_I4, 1);
      Emit(IR_LDLOC, Tmp, M_I8, 8); Emit(IR_CONV, C_I8, C_I4, 1);
    End;
    Emit(IR_PUSHI, ES, 0, 0);
    CallLibIR('Make_Slice', VK_I8);
    G.SSUsed := True;
    FillChar(L, SizeOf(L), 0);
    L.K := LK_FAT;
    L.Ty := UViewOf(AT);
    L.IsVar := PL.IsVar; L.Ent := PL.Ent;
    GenIndex := True;
    Exit;
  End;
  If ListLen(A) <> NDim Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 'nombre d''indices incorrect (' + IStr(NDim) + ' attendu(s))');
    Exit;
  End;
  Static := StaticArr(AT) And (PL.K <> LK_FAT);
  If Static Then
  Begin
    AddrLoc(PL, N^.Ln, N^.Cl);
    Tmp := 0;
  End
  Else
  Begin
    FatLoc(PL);
    Static := StaticArr(AT);
    If NoEmit = 0 Then Tmp := FatToTemp Else Tmp := 0;
    If NoEmit = 0 Then Emit(IR_LDLOC, Tmp, M_I4, 4);
  End;
  { adresse = base + ((i1 * n2 + i2) * n3 + i3) * es }
  For D := 1 To NDim Do
  Begin
    If A^.L <> Nil Then ErrorAt(A^.Ln, A^.Cl, 'indice nomm' + #130 + ' interdit');
    IT := Ty^[AT]^.Idx[D];
    ST := Expr(A^.A, IT);
    If (ST <> 0) And Not Covers(IT, ST) Then ErrorAt(A^.A^.Ln, A^.A^.Cl, 'type d''indice incorrect : ' + TypeName(IT) + ' attendu');
    If VKOf(IT) = VK_I8 Then Emit(IR_CONV, C_I8, C_I4, 1);
    If NoEmit = 0 Then IndexOffset(AT, D, Tmp, Static);
    If D > 1 Then
    Begin
      Emit(IR_SWAP, 0, 0, 0);
      If NoEmit = 0 Then PushDimLen(AT, D, Tmp);
      Emit(IR_BIN, BO_MUL, OK_I4, 0);
      Emit(IR_BIN, BO_ADD, OK_I4, 0);
    End;
    A := A^.Nx;
  End;
  If ES <> 1 Then Begin Emit(IR_PUSHI, ES, 0, 0); Emit(IR_BIN, BO_MUL, OK_I4, 0); End;
  Emit(IR_BIN, BO_ADD, OK_I4, 0);
  FillChar(L, SizeOf(L), 0);
  L.K := LK_ADDR; L.Ty := ET; L.IsVar := PL.IsVar; L.Ent := PL.Ent;
  If (PL.Ent <> Nil) And (PL.Ent^.Kind = EK_CONST) Then L.IsVar := False;
  GenIndex := True;
End;

{ ---------------- composants ---------------- }

{ adresse de l'article sur la pile -> composant C }
Procedure CompLoc(RT : LongInt; C : PComp; Var L : TLoc);
Var T : LongInt;
Begin
  T := C^.Ty;
  If C^.Dep Then
  Begin
    { tableau dependant des discriminants : bornes calculees a l'execution }
    Emit(IR_PUSHI, C^.Ofs, 0, 0);
    Emit(IR_PUSHI, C^.DepLo, 0, 0);
    Emit(IR_PUSHI, LongInt(C^.DepLoV), 0, 0);
    Emit(IR_PUSHI, C^.DepHi, 0, 0);
    Emit(IR_PUSHI, LongInt(C^.DepHiV), 0, 0);
    CallLibIR('Dep_Fat', VK_I8);
    G.SSUsed := True;
    L.K := LK_FAT;
    L.Ty := T;
    Exit;
  End;
  If C^.Ofs <> 0 Then Emit(IR_ADDI, C^.Ofs, 0, 0);
  L.Ty := T;
  L.K := LK_ADDR;
End;

{ ---------------- emplacement d'un nom ---------------- }

Function CallNoArgs(Var NI : TNameInfo; N : PNode; Exp : LongInt; Var L : TLoc) : Boolean;
Var E : PEnt; M : TArgMap; T : LongInt;
Begin
  CallNoArgs := False;
  E := ChooseCand(NI.C, NI.NC, Nil, NI.First, Exp, N^.Ln, N^.Cl, NodeName(N));
  If E = Nil Then Exit;
  If E^.Kind <> EK_ENUMLIT Then MapArgs(E^.Sub, Nil, NI.First, M) Else M.N := 0;
  T := GenCall(E, M, N^.Ln, N^.Cl);
  FillChar(L, SizeOf(L), 0);
  L.Ty := T;
  L.Ent := E;
  If IsArray(T) Then L.K := LK_FAT Else If IsComposite(T) Then L.K := LK_ADDR Else L.K := LK_VAL;
  CallNoArgs := True;
End;

{ conversion de type T(X) }
Function GenConversion(T : LongInt; A : PNode; Ln, Cl : LongInt; Var L : TLoc) : Boolean;
Var S, BT, BS : LongInt; PL : TLoc; Lb : LongInt;
Begin
  GenConversion := False;
  FillChar(L, SizeOf(L), 0);
  BT := BaseOf(T);
  If IsNumeric(T) Then
  Begin
    S := TryType(A, 0);
    If S = 0 Then
    Begin
      { operande ambigu : essayer quelques types }
      If TryType(A, TInt) <> 0 Then S := TInt
      Else If TryType(A, TLFloat) <> 0 Then S := TLFloat
      Else Begin Expr(A, 0); Exit; End;
    End;
    If Not IsNumeric(S) Then
    Begin
      ErrorAt(Ln, Cl, 'conversion impossible de ' + TypeName(S) + ' en ' + TypeName(T));
      Exit;
    End;
    If KindOf(S) = TK_UINT Then S := TLLInt;
    If KindOf(S) = TK_UREAL Then S := TLFloat;
    Expr(A, S);
    ConvertNum(S, T, True);
    { Corriger ADAC : Float (X) arrondit en simple precision (les reels
      voyagent en double sur la pile : Long_Float (Float (X)) le garde) }
    If (CKind(S) = C_R8) And (KindOf(T) = TK_FLOAT) And (Ty^[FullOf(T)]^.Size = 4) And
       Not ((KindOf(S) = TK_FLOAT) And (Ty^[FullOf(S)]^.Size = 4)) Then
      Emit(IR_CONV, C_R8, C_R4, 0);
    L.K := LK_VAL; L.Ty := T;
    GenConversion := True;
    Exit;
  End;
  S := TryType(A, 0);
  If S = 0 Then S := TryType(A, T);
  If S = 0 Then Begin Expr(A, T); Exit; End;
  BS := BaseOf(S);
  If IsDiscrete(T) And IsDiscrete(S) Then
  Begin
    Expr(A, S);
    ConvertNum(S, T, True);
    L.K := LK_VAL; L.Ty := T;
    GenConversion := True;
    Exit;
  End;
  If IsArray(T) And IsArray(S) Then
  Begin
    Expr(A, S);
    ArrConv(S, T, Ln, Cl);
    L.K := LK_FAT; L.Ty := T;
    If Not Ty^[FullOf(T)]^.Constr Then L.Ty := S;
    GenConversion := True;
    Exit;
  End;
  If (IsRecord(T) Or IsClass(T)) And (IsRecord(S) Or IsClass(S)) Then
  Begin
    { conversion de vue : meme adresse ; vers le bas : controle de l'etiquette }
    If Not GenLoc(A, S, PL) Then Exit;
    AddrLoc(PL, Ln, Cl);
    If IsTagged(T) And Not DerivesFrom(S, T) And (NoEmit = 0) And Not NoChecks Then
    Begin
      { controle : etiquette de l'objet descend de T }
      Emit(IR_DUP, 4, 0, 0);
      Emit(IR_LDIND, 0, M_I4, 4);
      Emit(IR_PUSHDATA, Ty^[BaseOf(SpecOfClass(T))]^.DTData, 0, 0);
      CallLibIR('Tag_Check', VK_NONE);
    End;
    L := PL;
    L.K := LK_ADDR; L.Ty := T;
    GenConversion := True;
    Exit;
  End;
  If IsAccess(T) And (IsAccess(S) Or (KindOf(S) = TK_NULLT)) Then
  Begin
    Expr(A, S);
    L.K := LK_VAL; L.Ty := T;
    GenConversion := True;
    Exit;
  End;
  If BS = BT Then
  Begin
    If Not GenLoc(A, S, L) Then Exit;
    L.Ty := T;
    GenConversion := True;
    Exit;
  End;
  Lb := 0; If Lb = 0 Then ;
  ErrorAt(Ln, Cl, 'conversion impossible de ' + TypeName(S) + ' en ' + TypeName(T));
End;

{ appel d'une valeur d'acces a sous-programme : P(args) }
Function CallAccSub(AT : LongInt; Args : PNode; Ln, Cl : LongInt; Var L : TLoc) : Boolean;
Var S : PSubInfo; M : TArgMap; I, Tmp, VK : LongInt;
Begin
  CallAccSub := False;
  S := PSubInfo(Ty^[FullOf(AT)]^.Prof);
  If S = Nil Then Exit;
  ParamLayout(S);
  If Not MapArgs(S, Args, Nil, M) Then Begin ErrorAt(Ln, Cl, 'arguments incorrects'); Exit; End;
  { valeur (code, lien) sur la pile -> case }
  Tmp := 0;
  If NoEmit = 0 Then Tmp := FatToTemp;
  For I := 0 To S^.NP - 1 Do Begin PushDefReg := Nil; PushArg(S^.P^[I], M.A[I], Ln, Cl); End;
  If S^.IsFunc Then VK := RetVKOf(S^.RetTy) Else VK := VK_NONE;
  If NoEmit = 0 Then
  Begin
    { lien statique (toujours passe ; les sous-programmes de bibliotheque passent par un relais) }
    Emit(IR_LDLOC, Tmp + 4, M_I4, 4);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    Emit(IR_CALLP, VK, 0, 0);
  End;
  FillChar(L, SizeOf(L), 0);
  If S^.IsFunc Then L.Ty := S^.RetTy Else L.Ty := TVoid;
  If IsArray(L.Ty) Then L.K := LK_FAT Else If IsComposite(L.Ty) Then L.K := LK_ADDR Else L.K := LK_VAL;
  If IsComposite(L.Ty) Then G.SSUsed := True;
  CallAccSub := True;
End;

Function GenLoc(N : PNode; Exp : LongInt; Var L : TLoc) : Boolean;
Var NI : TNameInfo; PL : TLoc; E : PEnt; M : TArgMap; T, PT, I : LongInt; C : PComp; Ok : Boolean;
Begin
  GenLoc := False;
  FillChar(L, SizeOf(L), 0);
  If N = Nil Then Exit;
  Case N^.K Of
    NK_ID, NK_SEL :
      Begin
        ClassifyName(N, NI, False);
        Case NI.K Of
          NI_OBJ :
            Begin
              If (NI.E^.Kind = EK_NUM) And (Exp <> 0) And IsNumeric(Exp) Then
              Begin
                { nombre nomme : represente selon le type attendu }
                If NoEmit = 0 Then
                Begin
                  If IsReal(NI.E^.Ty) Or IsReal(Exp) Then
                  Begin
                    If IsReal(NI.E^.Ty) Then PushR8Const(NI.E^.FV) Else PushR8Const(NI.E^.IV);
                  End
                  Else PushInt(NI.E^.IV, Exp);
                End;
                L.K := LK_VAL; L.Ty := NI.E^.Ty; L.Ent := NI.E;
                GenLoc := True;
                Exit;
              End;
              ObjLoc(NI.E, L);
              GenLoc := True;
              Exit;
            End;
          NI_SUBS :
            Begin
              GenLoc := CallNoArgs(NI, N, Exp, L);
              Exit;
            End;
          NI_TYPE :
            Begin
              ErrorAt(N^.Ln, N^.Cl, 'le type ''' + NodeName(N) + ''' n''est pas une valeur');
              Exit;
            End;
          NI_PKG :
            Begin
              ErrorAt(N^.Ln, N^.Cl, 'le paquetage ''' + NodeName(N) + ''' n''est pas une valeur');
              Exit;
            End;
          NI_EXC :
            Begin
              ErrorAt(N^.Ln, N^.Cl, 'l''exception ''' + NodeName(N) + ''' n''est pas une valeur');
              Exit;
            End;
          NI_EXPR :
            Begin
              If N^.K = NK_ID Then Exit;
              If N^.Op = 2 Then
              Begin
                { P.'c' : caractere d'un paquetage }
                If NoEmit = 0 Then PushInt(N^.IV, TChar);
                L.K := LK_VAL; L.Ty := TChar;
                GenLoc := True;
                Exit;
              End;
              { composant d'un article }
              If Not GenLoc(N^.A, 0, PL) Then Exit;
              PT := PL.Ty;
              If KindOf(PT) = TK_ACCESS Then
              Begin
                LoadLoc(PL);
                If Not NoChecks Then Emit(IR_NULLCHK, 0, 0, 0);
                PT := Ty^[FullOf(PT)]^.Desig;
                PL.K := LK_ADDR; PL.IsVar := Not Ty^[FullOf(PL.Ty)]^.AccConst; PL.Ent := Nil;
              End
              Else AddrLoc(PL, N^.Ln, N^.Cl);
              C := FindComp(PT, N^.N);
              If C = Nil Then
              Begin
                ErrorAt(N^.Ln, N^.Cl, '''' + DispOf(N^.N) + ''' n''est pas un composant de ' + TypeName(PT));
                Exit;
              End;
              L.IsVar := PL.IsVar And Not C^.IsDiscr;
              L.Ent := PL.Ent;
              CompLoc(PT, C, L);
              GenLoc := True;
              Exit;
            End;
        End;
        Exit;
      End;
    NK_APPLY :
      Begin
        ClassifyName(N^.A, NI, True);
        If NI.K = NI_TYPE Then
        Begin
          If (N^.L = Nil) Or (N^.L^.Nx <> Nil) Or (N^.L^.L <> Nil) Then
          Begin
            ErrorAt(N^.Ln, N^.Cl, 'conversion : un seul argument attendu');
            Exit;
          End;
          GenLoc := GenConversion(NI.NC, N^.L^.A, N^.Ln, N^.Cl, L);
          Exit;
        End;
        If NI.K = NI_SUBS Then
        Begin
          E := ChooseCand(NI.C, NI.NC, N^.L, NI.First, Exp, N^.Ln, N^.Cl, NodeName(N^.A));
          If E = Nil Then
          Begin
            { peut-etre F(...) ou F renvoie un tableau indexe : F (I) }
            Exit;
          End;
          If E^.Kind = EK_ENUMLIT Then Exit;
          MapArgs(E^.Sub, N^.L, NI.First, M);
          T := GenCall(E, M, N^.Ln, N^.Cl);
          L.Ty := T; L.Ent := Nil;
          If IsArray(T) Then L.K := LK_FAT Else If IsComposite(T) Then L.K := LK_ADDR Else L.K := LK_VAL;
          GenLoc := True;
          Exit;
        End;
        If NI.K = NI_NONE Then
        Begin
          ClassifyName(N^.A, NI, False);
          Exit;
        End;
        { prefixe : expression (tableau, acces) }
        If Not GenLoc(N^.A, 0, PL) Then Exit;
        PT := PL.Ty;
        If KindOf(PT) = TK_ACCSUB Then
        Begin
          LoadLoc(PL);
          GenLoc := CallAccSub(PT, N^.L, N^.Ln, N^.Cl, L);
          Exit;
        End;
        If (KindOf(PT) = TK_ACCESS) And (KindOf(Ty^[FullOf(PT)]^.Desig) = TK_ACCSUB) Then
        Begin
          ErrorAt(N^.Ln, N^.Cl, 'acc' + #138 + 's ' + #133 + ' un acc' + #138 + 's de sous-programme non pris en charge');
          Exit;
        End;
        GenLoc := GenIndex(N, PL, L);
        Exit;
      End;
    NK_DEREF :
      Begin
        If Not GenLoc(N^.A, 0, PL) Then Exit;
        PT := PL.Ty;
        If KindOf(PT) = TK_ACCSUB Then
        Begin
          LoadLoc(PL);
          GenLoc := CallAccSub(PT, Nil, N^.Ln, N^.Cl, L);
          Exit;
        End;
        If KindOf(PT) <> TK_ACCESS Then Begin ErrorAt(N^.Ln, N^.Cl, '.all : valeur d''acc' + #138 + 's attendue'); Exit; End;
        LoadLoc(PL);
        If Not NoChecks Then Emit(IR_NULLCHK, 0, 0, 0);
        T := Ty^[FullOf(PT)]^.Desig;
        L.Ty := T; L.IsVar := Not Ty^[FullOf(PT)]^.AccConst;
        If IsArray(T) And Not StaticArr(T) Then
        Begin
          Emit(IR_DUP, 4, 0, 0);
          Emit(IR_ADDI, 8 * Ty^[FullOf(T)]^.NDim, 0, 0);
          L.K := LK_FAT;
        End
        Else L.K := LK_ADDR;
        GenLoc := True;
        Exit;
      End;
    NK_ATTR :
      Begin
        GenLoc := GenAttr(N, Exp, L);
        Exit;
      End;
    NK_QUAL :
      Begin
        T := TypeOfName(N^.A, False);
        If T = 0 Then Exit;
        If IsComposite(T) Then
        Begin
          I := Expr(N^.B, T);
          L.Ty := T;
          If (I <> 0) And IsArray(T) And Not IsArray(I) Then ;
          If IsArray(T) Then
          Begin
            If I <> 0 Then ArrConv(I, T, N^.Ln, N^.Cl);
            If Not Ty^[FullOf(T)]^.Constr And (I > 0) And IsArray(I) Then L.Ty := I;
            L.K := LK_FAT;
          End
          Else L.K := LK_ADDR;
          If KindOf(T) = TK_CLASS Then L.Ty := T;
          GenLoc := I <> 0;
          Exit;
        End;
        I := Expr(N^.B, T);
        If I = 0 Then Exit;
        If Not Covers(T, I) Then
        Begin
          ErrorAt(N^.Ln, N^.Cl, 'type incompatible : ' + TypeName(T) + ' attendu, ' + TypeName(I) + ' trouv' + #130);
          Exit;
        End;
        CheckRange(T, I);
        L.K := LK_VAL; L.Ty := T;
        GenLoc := True;
        Exit;
      End;
    NK_PAREN :
      Begin
        GenLoc := GenLoc(N^.A, Exp, L);
        L.IsVar := False;
        Exit;
      End;
    NK_TARGET :
      Begin
        If Not TargetOk Then Begin ErrorAt(N^.Ln, N^.Cl, '@ hors d''une affectation'); Exit; End;
        L := TargetLoc;
        If L.K = LK_ADDR Then
        Begin
          Emit(IR_LDLOC, L.Ofs, M_I4, 4);
        End
        Else If L.K = LK_FAT Then Emit(IR_LDLOC, L.Ofs, M_I8, 8);
        If L.K = LK_SLOT Then ;
        L.IsVar := False;
        GenLoc := True;
        Exit;
      End;
  End;
  { autre expression : valeur }
  T := Expr(N, Exp);
  If T = 0 Then Exit;
  L.Ty := T;
  If IsArray(T) Or (KindOf(T) = TK_STRLIT) Then L.K := LK_FAT Else If IsComposite(T) Then L.K := LK_ADDR Else L.K := LK_VAL;
  Ok := True;
  GenLoc := Ok;
End;
{ ==================================================================== }
{ Partie 8 bis - Expressions : litteraux, operateurs, appartenance     }
{ ==================================================================== }

{ vue non contrainte d'un type tableau (type des tranches) }
Function UViewOf(T : LongInt) : LongInt;
Var B, U : LongInt;
Begin
  T := FullOf(T);
  If Not Ty^[T]^.Constr Then Begin UViewOf := T; Exit; End;
  B := BaseOf(T);
  If Ty^[B]^.UView = 0 Then
  Begin
    U := TypeCopy(B);
    Ty^[U]^.Base := B;
    Ty^[U]^.Constr := False;
    Ty^[U]^.Size := 8;
    Ty^[U]^.Ent := Ty^[B]^.Ent;
    Ty^[B]^.UView := U;
  End;
  UViewOf := Ty^[B]^.UView;
End;

{ pointeur gras de type S sur la pile -> type T (glissement, controle des longueurs) }
Function ArrConv(S, T : LongInt; Ln, Cl : LongInt) : Boolean;
Var D : LongInt; Bad : Boolean;
Begin
  ArrConv := True;
  S := FullOf(S); T := FullOf(T);
  If (T <= 0) Or (S <= 0) Then Exit;
  If KindOf(S) = TK_STRLIT Then Exit;
  If Not IsArray(T) Or Not IsArray(S) Then Exit;
  If Not Ty^[T]^.Constr Then Exit;
  If T = S Then Exit;
  If NoEmit > 0 Then Exit;
  If StaticArr(T) And StaticArr(S) Then
  Begin
    Bad := False;
    For D := 1 To Ty^[T]^.NDim Do
      If StaticLen(T, D) <> StaticLen(S, D) Then Bad := True;
    If Bad Then
    Begin
      WarnAt(Ln, Cl, 'longueurs diff' + #130 + 'rentes : Constraint_Error sera lev' + #130 + 'e');
    End
    Else
    Begin
      Emit(IR_SWAP, 0, 0, 0);
      Emit(IR_POP, 4, 0, 0);
      PushBounds(T);
      Emit(IR_SWAP, 0, 0, 0);
      Exit;
    End;
  End;
  PushBounds(T);
  Emit(IR_PUSHI, Ty^[T]^.NDim, 0, 0);
  CallLibIR('Arr_Slide', VK_I8);
End;

{ ---------------- litteraux ---------------- }

{ position d'un litteral caractere dans un type enumere }
Function CharLitPos(T : LongInt; C : LongInt) : LongInt; Register;
Var I, K : LongInt;
Begin
  CharLitPos := -1;
  T := BaseOf(T);
  If (T <= 0) Or (Ty^[T]^.Kind <> TK_ENUM) Then Exit;
  If Ty^[T]^.IsChar Then Begin CharLitPos := C; Exit; End;
  K := NameId('''' + Chr(C) + '''');
  For I := 0 To Ty^[T]^.NLits - 1 Do
    If Ty^[T]^.Lits^[I] = K Then Begin CharLitPos := I; Exit; End;
End;

{ litteral chaine K de type tableau T -> pointeur gras }
Function GenStrLit(K, T : LongInt; Ln, Cl : LongInt) : Boolean;
Var ET, ES, N, I, D, Lo, P, IT : LongInt;
Begin
  GenStrLit := False;
  T := FullOf(T);
  ET := Ty^[T]^.Elem;
  ES := SizeOfT(ET);
  N := SLitLen^[K];
  If Ty^[T]^.Constr And Ty^[T]^.Bnd[1, 0].St Then Lo := Ty^[T]^.Bnd[1, 0].V
  Else
  Begin
    IT := FullOf(Ty^[T]^.Idx[1]);
    Lo := Ty^[IT]^.Lo.V;
  End;
  If NoEmit > 0 Then
  Begin
    { essai de resolution : chaque caractere doit appartenir au type }
    For I := 0 To N - 1 Do
      If CharLitPos(ET, SPool^[SLitStart^[K] + I]) < 0 Then Exit;
    If (N = 0) And (CharLitPos(ET, 32) < 0) And (CharLitPos(ET, 65) < 0) Then Exit;
    GenStrLit := True; Exit;
  End;
  D := DataAlloc(N * ES + 1, 4);
  For I := 0 To N - 1 Do
  Begin
    P := CharLitPos(ET, SPool^[SLitStart^[K] + I]);
    If P < 0 Then
    Begin
      ErrorAt(Ln, Cl, 'caract' + #138 + 're ''' + Chr(SPool^[SLitStart^[K] + I]) + ''' absent du type ' + TypeName(ET));
      Exit;
    End;
    Case ES Of
      1 : DataB.P^[D + I] := P;
      2 : Begin DataB.P^[D + 2 * I] := P And 255; DataB.P^[D + 2 * I + 1] := (P Shr 8) And 255; End;
    Else BufPutD(DataB, D + ES * I, P);
    End;
  End;
  Emit(IR_PUSHDATA, BoundsDataLH(Lo, Lo + N - 1), 0, 0);
  Emit(IR_PUSHDATA, D, 0, 0);
  GenStrLit := True;
End;

{ valeur statique -> pile }
Procedure PushStatic(Var V : TSVal; Exp : LongInt);
Begin
  If NoEmit > 0 Then Exit;
  If V.K = SV_REAL Then
  Begin
    If (Exp <> 0) And IsDiscrete(Exp) Then PushInt(Trunc(V.R), Exp) Else PushR8Const(V.R);
  End
  Else If (Exp <> 0) And IsReal(Exp) Then PushR8Const(V.I)
  Else If (Exp = 0) Or (KindOf(Exp) = TK_UINT) Then
  Begin
    If (V.T <> 0) And (VKOf(V.T) <> VK_I8) Then PushInt(V.I, V.T) Else PushInt(V.I, TUInt);
  End
  Else PushInt(V.I, Exp);
End;

Function StaticType(Var V : TSVal) : LongInt;
Begin
  If V.T <> 0 Then StaticType := V.T
  Else If V.K = SV_REAL Then StaticType := TUReal
  Else StaticType := TUInt;
End;

{ ---------------- operateurs predefinis ---------------- }

Function IsBoolType(T : LongInt) : Boolean;
Begin
  IsBoolType := (T > 0) And (BaseOf(T) = TBool);
End;

Function IsBoolArr(T : LongInt) : Boolean; Register;
Begin
  IsBoolArr := IsArray(T) And (Ty^[FullOf(T)]^.NDim = 1) And IsBoolType(Ty^[FullOf(T)]^.Elem);
End;

Function IsDiscArr(T : LongInt) : Boolean;
Begin
  IsDiscArr := IsArray(T) And (Ty^[FullOf(T)]^.NDim = 1) And IsDiscrete(Ty^[FullOf(T)]^.Elem);
End;

{ l'operateur predefini Op existe-t-il pour le type T ? }
Function PredefOk(Op, T : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  PredefOk := False;
  If T = 0 Then Exit;
  K := KindOf(T);
  Case Op Of
    OP_ADD, OP_SUB, OP_MUL, OP_DIV, OP_NEG, OP_PLUS, OP_ABS : PredefOk := IsNumeric(T);
    OP_MOD, OP_REM : PredefOk := IsInteger(T);
    OP_POW : PredefOk := IsInteger(T) Or (K In [TK_FLOAT, TK_UREAL]);
    OP_AND, OP_OR, OP_XOR, OP_NOT : PredefOk := IsBoolType(T) Or (K = TK_MOD) Or IsBoolArr(T);
    OP_ANDTHEN, OP_ORELSE : PredefOk := IsBoolType(T);
    OP_EQ, OP_NE : PredefOk := (K <> TK_VOID) And Not ((K In [TK_RECORD, TK_PRIVATE]) And Ty^[FullOf(T)]^.Limited);
    OP_LT, OP_LE, OP_GT, OP_GE : PredefOk := IsScalar(T) Or IsDiscArr(T) Or (K = TK_STRLIT);
    OP_CAT : PredefOk := IsArray(T) And (Ty^[FullOf(T)]^.NDim = 1);
  End;
End;

Function IsCompare(Op : LongInt) : Boolean; Register;
Begin
  IsCompare := Op In [OP_EQ, OP_NE, OP_LT, OP_LE, OP_GT, OP_GE];
End;

{ type des operandes de l'interpretation predefinie (0 : aucune) }
Function PredefOperand(N : PNode; Exp : LongInt) : LongInt;
Var Op, TA, TB, T, ET : LongInt; A, B : PNode;
Begin
  PredefOperand := 0;
  Op := N^.Op; A := N^.A; B := N^.B;
  If Exp = TVoid Then Exit;
  If IsCompare(Op) Then
  Begin
    If (Exp <> 0) And Not IsBoolType(Exp) Then Exit;
    TA := TryType(A, 0); TB := TryType(B, 0);
    If Specific(TA) And (TryType(B, TA) <> 0) And Covers(TA, TryType(B, TA)) Then T := TA
    Else If Specific(TB) And (TryType(A, TB) <> 0) And Covers(TB, TryType(A, TB)) Then T := TB
    Else If (TA <> 0) And (TB <> 0) And (KindOf(TA) = TK_UINT) And (KindOf(TB) = TK_UINT) Then T := TUInt
    Else If (TA <> 0) And (TB <> 0) And (KindOf(TA) In [TK_UINT, TK_UREAL]) And (KindOf(TB) In [TK_UINT, TK_UREAL]) Then T := TUReal
    Else If (KindOf(TA) = TK_STRLIT) And (KindOf(TB) = TK_STRLIT) Then T := TString
    Else If (KindOf(TA) = TK_STRLIT) And (KindOf(TB) = TK_CLASS) Then T := 0
    Else Exit;
    If PredefOk(Op, T) Then PredefOperand := T;
    Exit;
  End;
  If Op In [OP_ANDTHEN, OP_ORELSE] Then
  Begin
    If (Exp <> 0) And Not IsBoolType(Exp) Then Exit;
    TA := TryType(A, TBool); TB := TryType(B, TBool);
    If (TA <> 0) And (TB <> 0) And IsBoolType(TA) And IsBoolType(TB) Then
    Begin
      If (Exp <> 0) Then PredefOperand := Exp Else PredefOperand := TA;
    End;
    Exit;
  End;
  If Op = OP_CAT Then
  Begin
    If (Exp <> 0) And (KindOf(Exp) <> TK_UINT) Then
    Begin
      If Not PredefOk(Op, Exp) Then Exit;
      T := UViewOf(Exp);
      ET := Ty^[FullOf(T)]^.Elem;
      TA := TryType(A, T); If (TA = 0) Or Not Covers(T, TA) Then Begin TA := TryType(A, ET); If (TA = 0) Or Not Covers(ET, TA) Then Exit; End;
      TB := TryType(B, T); If (TB = 0) Or Not Covers(T, TB) Then Begin TB := TryType(B, ET); If (TB = 0) Or Not Covers(ET, TB) Then Exit; End;
      PredefOperand := T;
      Exit;
    End;
    TA := TryType(A, 0); TB := TryType(B, 0);
    If IsArray(TA) And PredefOk(Op, TA) Then T := UViewOf(TA)
    Else If IsArray(TB) And PredefOk(Op, TB) Then T := UViewOf(TB)
    Else If (KindOf(TA) = TK_STRLIT) Or (KindOf(TB) = TK_STRLIT) Or (IsCharType(TA) And IsCharType(TB)) Then
    Begin
      If (BaseOf(TA) = TWChar) Or (BaseOf(TB) = TWChar) Then T := TWString Else T := TString;
    End
    Else Exit;
    PredefOperand := T;
    Exit;
  End;
  If Op = OP_POW Then
  Begin
    If (Exp <> 0) Then
    Begin
      If Not PredefOk(Op, Exp) Then Exit;
      TA := TryType(A, Exp); TB := TryType(B, TInt);
      If (TA <> 0) And Covers(Exp, TA) And (TB <> 0) And IsInteger(TB) Then PredefOperand := Exp;
      Exit;
    End;
    TA := TryType(A, 0);
    If (TA <> 0) And PredefOk(Op, TA) And (TryType(B, TInt) <> 0) Then PredefOperand := TA;
    Exit;
  End;
  { arithmetique, logique }
  If (Exp <> 0) And (KindOf(Exp) In [TK_UINT, TK_UREAL]) Then Exp := 0;
  If Exp <> 0 Then
  Begin
    If Not PredefOk(Op, Exp) Then Exit;
    TA := TryType(A, Exp); TB := TryType(B, Exp);
    If (TA <> 0) And (TB <> 0) And Covers(Exp, TA) And Covers(Exp, TB) Then Begin PredefOperand := Exp; Exit; End;
    { fixe * entier, fixe / entier }
    If (KindOf(Exp) = TK_FIXED) And (Op In [OP_MUL, OP_DIV]) Then
    Begin
      If (TA <> 0) And Covers(Exp, TA) And (TryType(B, TInt) <> 0) And IsInteger(TryType(B, TInt)) Then PredefOperand := Exp
      Else If (Op = OP_MUL) And (TB <> 0) And Covers(Exp, TB) And (TryType(A, TInt) <> 0) Then PredefOperand := Exp;
    End;
    Exit;
  End;
  TA := TryType(A, 0); TB := TryType(B, 0);
  If Specific(TA) Then T := TA
  Else If Specific(TB) Then T := TB
  Else If (KindOf(TA) = TK_UREAL) Or (KindOf(TB) = TK_UREAL) Then T := TUReal
  Else If (KindOf(TA) = TK_UINT) And (KindOf(TB) = TK_UINT) Then T := TUInt
  Else Exit;
  If Not PredefOk(Op, T) Then Exit;
  If Specific(T) Then
  Begin
    If (TryType(A, T) = 0) Or (TryType(B, T) = 0) Then
    Begin
      If (KindOf(T) = TK_FIXED) And (Op In [OP_MUL, OP_DIV]) Then Begin PredefOperand := T; Exit; End;
      Exit;
    End;
  End;
  PredefOperand := T;
End;

{ code de l'operation arithmetique Op sur deux valeurs de type T }
Procedure EmitArith(Op, T : LongInt);
Var K, Ck, BO : LongInt; M : Int64; B : LongInt;
Begin
  K := OKOf(T);
  If KindOf(T) = TK_UINT Then K := OK_I8;
  Ck := Ord(Not NoChecks);
  B := BaseOf(T);
  If KindOf(T) = TK_MOD Then
  Begin
    M := Ty^[B]^.Modulus;
    Case Op Of
      OP_ADD : BO := BO_ADD; OP_SUB : BO := BO_SUB; OP_MUL : BO := BO_MUL;
      OP_DIV : BO := BO_DIV; OP_REM, OP_MOD : BO := BO_REM;
      OP_AND : BO := BO_AND; OP_OR : BO := BO_OR; OP_XOR : BO := BO_XOR;
    Else BO := BO_ADD;
    End;
    If (Ty^[B]^.Size = 8) Or (M = 0) Then
    Begin
      Emit(IR_BIN, BO, OK_U8, 0);
      If (M <> 0) And (BO In [BO_ADD, BO_SUB, BO_MUL]) Then
      Begin
        Emit(IR_PUSHL, LongInt(M And $FFFFFFFF), LongInt(M Shr 32), 0);
        CallLibIR('Mod_U8', VK_I8);
      End;
      Exit;
    End;
    If M = 4294967296 Then Begin Emit(IR_BIN, BO, OK_U4, 0); Exit; End;
    If (BO In [BO_ADD, BO_SUB, BO_MUL]) Then
    Begin
      If (M And (M - 1)) = 0 Then
      Begin
        Emit(IR_BIN, BO, OK_U4, 0);
        Emit(IR_PUSHI, LongInt(M - 1), 0, 0);
        Emit(IR_BIN, BO_AND, OK_U4, 0);
      End
      Else
      Begin
        { calcul sur 64 bits puis reduction }
        Emit(IR_PUSHI, LongInt(M), 0, 0);
        If BO = BO_ADD Then CallLibIR('Mod_Add', VK_I4)
        Else If BO = BO_SUB Then CallLibIR('Mod_Sub', VK_I4)
        Else CallLibIR('Mod_Mul', VK_I4);
      End;
    End
    Else Emit(IR_BIN, BO, OK_U4, 0);
    Exit;
  End;
  Case Op Of
    OP_ADD : Emit(IR_BIN, BO_ADD, K, Ck);
    OP_SUB : Emit(IR_BIN, BO_SUB, K, Ck);
    OP_MUL : Emit(IR_BIN, BO_MUL, K, Ck);
    OP_DIV : Emit(IR_BIN, BO_DIV, K, Ck);
    OP_REM : Emit(IR_BIN, BO_REM, K, Ck);
    OP_MOD : If K = OK_I8 Then CallLibIR('Mod8', VK_I8) Else CallLibIR('Mod4', VK_I4);
    OP_AND : Emit(IR_BIN, BO_AND, OK_I4, 0);
    OP_OR : Emit(IR_BIN, BO_OR, OK_I4, 0);
    OP_XOR : Emit(IR_BIN, BO_XOR, OK_I4, 0);
  End;
End;

{ arguments fictifs (A, B) pour la resolution des operateurs }
Function OpArgs(N : PNode) : PNode;
Var X, Y : PNode;
Begin
  If N^.C = Nil Then
  Begin
    X := NewNode(NK_ASSOC, N^.Ln, N^.Cl); X^.A := N^.A;
    If N^.K = NK_BIN Then
    Begin
      Y := NewNode(NK_ASSOC, N^.Ln, N^.Cl); Y^.A := N^.B;
      X^.Nx := Y;
    End;
    N^.C := X;
  End;
  OpArgs := N^.C;
End;

{ candidats definis par l'utilisateur pour l'operateur }
Procedure UserOps(N : PNode; Var Cs : Array Of PEnt; Var NC : LongInt);
Var I, NP : LongInt;
Begin
  NC := 0;
  If N^.Op In [OP_ANDTHEN, OP_ORELSE] Then Exit;
  If (N^.K = NK_UN) And (N^.Op = OP_NEG) Then LookupName(NameId('"-"'))
  Else If (N^.K = NK_UN) And (N^.Op = OP_PLUS) Then LookupName(NameId('"+"'))
  Else LookupName(NameId(OP_SYMS[N^.Op]));
  If N^.K = NK_BIN Then NP := 2 Else NP := 1;
  For I := 0 To CandCnt - 1 Do
    If (Cand[I]^.Kind = EK_SUB) And (Cand[I]^.Sub <> Nil) And (Cand[I]^.Sub^.NP = NP) And Cand[I]^.Sub^.IsFunc Then
    Begin
      Cs[NC] := Cand[I]; Inc(NC);
      If NC >= 32 Then Exit;
    End;
End;

{ comparaison de deux valeurs de type T sur la pile -> booleen (I4) }
Procedure EmitCompare(Op, T : LongInt);
Var CC, K : LongInt;
Begin
  Case Op Of
    OP_EQ : CC := CC_EQ; OP_NE : CC := CC_NE; OP_LT : CC := CC_LT;
    OP_LE : CC := CC_LE; OP_GT : CC := CC_GT;
  Else CC := CC_GE;
  End;
  If IsArray(T) Or (KindOf(T) = TK_STRLIT) Then
  Begin
    If Op In [OP_EQ, OP_NE] Then
    Begin
      Emit(IR_PUSHI, Ty^[FullOf(T)]^.NDim, 0, 0);
      If KindOf(T) = TK_STRLIT Then Emit(IR_PUSHI, 1, 0, 0) Else Emit(IR_PUSHI, ElemSize(T), 0, 0);
      CallLibIR('Arr_Eq', VK_I4);
      If Op = OP_NE Then Emit(IR_BOOLNOT, 0, 0, 0);
    End
    Else
    Begin
      Emit(IR_PUSHI, ElemSize(T), 0, 0);
      CallLibIR('Arr_Cmp', VK_I4);
      Emit(IR_PUSHI, 0, 0, 0);
      Emit(IR_CMP, CC, OK_I4, 0);
    End;
    Exit;
  End;
  If IsComposite(T) Then
  Begin
    { articles : comparaison des octets (objets remis a zero a la creation) }
    If IsClass(T) Then Emit(IR_PUSHI, -1, 0, 0) Else Emit(IR_PUSHI, SizeOfT(T), 0, 0);
    CallLibIR('Mem_Eq', VK_I4);
    If Op = OP_NE Then Emit(IR_BOOLNOT, 0, 0, 0);
    Exit;
  End;
  K := OKOf(T);
  If KindOf(T) = TK_UINT Then K := OK_I8;
  If KindOf(T) = TK_ENUM Then K := OK_I4;
  If IsAccess(T) Or (KindOf(T) = TK_NULLT) Then K := OK_U4;
  If KindOf(T) = TK_ACCSUB Then K := OK_U8;
  Emit(IR_CMP, CC, K, 0);
End;

{ element ou tableau (pour &) -> pointeur gras }
Procedure CatOperand(X : PNode; T : LongInt);
Var ET, S, Tmp : LongInt; L : TLoc;
Begin
  ET := Ty^[FullOf(T)]^.Elem;
  S := TryType(X, T);
  If (S <> 0) And Covers(T, S) Then Begin Expr(X, T); Exit; End;
  { element : tableau d'un element dans une case }
  S := Expr(X, ET);
  If NoEmit > 0 Then Exit;
  Tmp := LocalAlloc(8, 4);
  If IsComposite(ET) Then
  Begin
    { adresse de l'element : donnees = l'objet lui-meme }
    FillChar(L, SizeOf(L), 0);
    Emit(IR_PUSHDATA, BoundsDataLH(Ty^[FullOf(Ty^[FullOf(T)]^.Idx[1])]^.Lo.V, Ty^[FullOf(Ty^[FullOf(T)]^.Idx[1])]^.Lo.V), 0, 0);
    Emit(IR_SWAP, 0, 0, 0);
    Exit;
  End;
  If VKOf(ET) = VK_I4 Then Emit(IR_STLOC, Tmp, M_I4, 4)
  Else If VKOf(ET) = VK_R8 Then Emit(IR_STLOC, Tmp, M_R8, 8)
  Else Emit(IR_STLOC, Tmp, M_I8, 8);
  { si l'element est plus petit (caractere), l'octet bas est a la bonne place }
  Emit(IR_PUSHDATA, BoundsDataLH(Ty^[FullOf(Ty^[FullOf(T)]^.Idx[1])]^.Lo.V, Ty^[FullOf(Ty^[FullOf(T)]^.Idx[1])]^.Lo.V), 0, 0);
  Emit(IR_LDLOCA, Tmp, 0, 0);
End;

{ type du resultat d'une operation arithmetique predefinie : T'Base
  (l'affectation a un sous-type contraint est alors controlee) }
Function ArithRes(T : LongInt) : LongInt; Register;
Begin
  If KindOf(T) In [TK_INT, TK_FLOAT] Then ArithRes := BaseOf(T) Else ArithRes := T;
End;

Function GenBinary(N : PNode; Exp : LongInt) : LongInt;
Var Cs : Array[0..31] Of PEnt; NC, T, I, L1, L2, RT : LongInt; E : PEnt; M : TArgMap; Args : PNode;
    UserOk : Boolean; V : TSVal;
Begin
  GenBinary := 0;
  { valeur statique }
  If Not IsCompare(N^.Op) Or True Then
    If StaticEval(N, V) And (V.K <> SV_STR) Then
    Begin
      UserOps(N, Cs, NC);
      If (NC = 0) Or (V.T = 0) Or (V.T = TBool) Then
      Begin
        If (Exp <> 0) And (V.K = SV_INT) And IsReal(Exp) And (V.T = 0) And Not (N^.Op In [OP_POW]) Then
        Begin
          { entier universel ou un reel est attendu : laisser l'erreur au demandeur }
        End;
        PushStatic(V, Exp);
        GenBinary := StaticType(V);
        Exit;
      End;
    End;
  UserOps(N, Cs, NC);
  Args := Nil;
  E := Nil;
  If NC > 0 Then
  Begin
    Args := OpArgs(N);
    Inc(Suppress);
    I := SupErrs;
    E := ChooseCand(Cs, NC, Args, Nil, Exp, N^.Ln, N^.Cl, OP_SYMS[N^.Op]);
    SupErrs := I;
    Dec(Suppress);
  End;
  T := PredefOperand(N, Exp);
  UserOk := E <> Nil;
  If UserOk Then
  Begin
    { l'operateur de l'utilisateur l'emporte s'il porte sur le type exact }
    MapArgs(E^.Sub, Args, Nil, M);
    RT := GenCall(E, M, N^.Ln, N^.Cl);
    GenBinary := RT;
    Exit;
  End;
  If T = 0 Then
  Begin
    If NC > 0 Then
    Begin
      Args := OpArgs(N);
      ChooseCand(Cs, NC, Args, Nil, Exp, N^.Ln, N^.Cl, OP_SYMS[N^.Op]);
    End
    Else ErrorAt(N^.Ln, N^.Cl, 'op' + #130 + 'rateur ' + OP_SYMS[N^.Op] + ' : types des op' + #130 + 'randes incompatibles');
    Exit;
  End;
  Case N^.Op Of
    OP_ANDTHEN, OP_ORELSE :
      Begin
        L1 := NewLabel; L2 := NewLabel;
        Expr(N^.A, T);
        If N^.Op = OP_ANDTHEN Then Emit(IR_JF, L1, 0, 0) Else Emit(IR_JT, L1, 0, 0);
        Expr(N^.B, T);
        Emit(IR_JMP, L2, 0, 0);
        EmitLabel(L1);
        If N^.Op = OP_ANDTHEN Then Emit(IR_PUSHI, 0, 0, 0) Else Emit(IR_PUSHI, 1, 0, 0);
        EmitLabel(L2);
        GenBinary := T;
      End;
    OP_EQ, OP_NE, OP_LT, OP_LE, OP_GT, OP_GE :
      Begin
        If KindOf(T) = TK_UINT Then Begin Expr(N^.A, TLLInt); Expr(N^.B, TLLInt); T := TLLInt; End
        Else If KindOf(T) = TK_UREAL Then Begin Expr(N^.A, TLFloat); Expr(N^.B, TLFloat); T := TLFloat; End
        Else Begin Expr(N^.A, T); Expr(N^.B, T); End;
        EmitCompare(N^.Op, T);
        GenBinary := TBool;
      End;
    OP_CAT :
      Begin
        CatOperand(N^.A, T);
        CatOperand(N^.B, T);
        Emit(IR_PUSHI, ElemSize(T), 0, 0);
        Emit(IR_PUSHI, LongInt(Ty^[FullOf(Ty^[FullOf(T)]^.Idx[1])]^.Lo.V), 0, 0);
        CallLibIR('Concat', VK_I8);
        G.SSUsed := True;
        GenBinary := T;
      End;
    OP_POW :
      Begin
        If KindOf(T) = TK_UINT Then T := TLLInt;
        If KindOf(T) = TK_UREAL Then T := TLFloat;
        Expr(N^.A, T);
        If (KindOf(T) = TK_MOD) And (VKOf(T) = VK_I4) Then Emit(IR_CONV, C_U4, C_U8, 0);
        Expr(N^.B, TInt);
        If IsReal(T) Then CallLibIR('Pow_F', VK_R8)
        Else If KindOf(T) = TK_MOD Then
        Begin
          CallLibIR('Pow_U8', VK_I8);
          If Ty^[BaseOf(T)]^.Modulus <> 0 Then
          Begin
            Emit(IR_PUSHL, LongInt(Ty^[BaseOf(T)]^.Modulus And $FFFFFFFF), LongInt(Ty^[BaseOf(T)]^.Modulus Shr 32), 0);
            CallLibIR('Mod_U8', VK_I8);
          End;
          If VKOf(T) = VK_I4 Then Emit(IR_CONV, C_U8, C_U4, 0);
        End
        Else If VKOf(T) = VK_I8 Then CallLibIR('Pow_8', VK_I8)
        Else CallLibIR('Pow_4', VK_I4);
        GenBinary := ArithRes(T);
      End;
  Else
    If IsBoolArr(T) Then
    Begin
      Expr(N^.A, T); Expr(N^.B, T);
      Emit(IR_PUSHI, N^.Op, 0, 0);
      CallLibIR('Bool_Arr', VK_I8);
      G.SSUsed := True;
      GenBinary := T;
      Exit;
    End;
    If (KindOf(T) = TK_FIXED) And (N^.Op In [OP_MUL, OP_DIV]) Then
    Begin
      { fixe (represente en Long_Float) : operande entier converti }
      I := TryType(N^.A, T);
      If (I <> 0) And Covers(T, I) Then Expr(N^.A, T)
      Else Begin I := Expr(N^.A, TInt); ConvertNum(I, TLFloat, False); End;
      I := TryType(N^.B, T);
      If (I <> 0) And Covers(T, I) Then Expr(N^.B, T)
      Else Begin I := Expr(N^.B, TInt); ConvertNum(TInt, TLFloat, False); End;
      Emit(IR_BIN, BO_MUL + Ord(N^.Op = OP_DIV), OK_R8, 0);
      GenBinary := T;
      Exit;
    End;
    Expr(N^.A, T);
    Expr(N^.B, T);
    EmitArith(N^.Op, T);
    GenBinary := ArithRes(T);
  End;
End;

Function GenUnary(N : PNode; Exp : LongInt) : LongInt;
Var Cs : Array[0..31] Of PEnt; NC, T, I, K : LongInt; E : PEnt; M : TArgMap; V : TSVal; M64 : Int64;
Begin
  GenUnary := 0;
  If StaticEval(N, V) And (V.K <> SV_STR) Then
  Begin
    UserOps(N, Cs, NC);
    If (NC = 0) Or (V.T = 0) Or (V.T = TBool) Then
    Begin
      PushStatic(V, Exp);
      GenUnary := StaticType(V);
      Exit;
    End;
  End;
  UserOps(N, Cs, NC);
  E := Nil;
  If NC > 0 Then
  Begin
    Inc(Suppress); I := SupErrs;
    E := ChooseCand(Cs, NC, OpArgs(N), Nil, Exp, N^.Ln, N^.Cl, OP_SYMS[N^.Op]);
    SupErrs := I; Dec(Suppress);
  End;
  If E <> Nil Then
  Begin
    MapArgs(E^.Sub, OpArgs(N), Nil, M);
    GenUnary := GenCall(E, M, N^.Ln, N^.Cl);
    Exit;
  End;
  If (Exp <> 0) And (KindOf(Exp) In [TK_UINT, TK_UREAL]) Then Exp := 0;
  If Exp <> 0 Then T := Exp Else T := TryType(N^.A, 0);
  If (T = 0) Or Not PredefOk(N^.Op, T) Or (TryType(N^.A, T) = 0) Then
  Begin
    If T = 0 Then Expr(N^.A, 0)
    Else ErrorAt(N^.Ln, N^.Cl, 'op' + #130 + 'rateur ' + OP_SYMS[N^.Op] + ' non d' + #130 + 'fini pour ' + TypeName(T));
    Exit;
  End;
  If KindOf(T) = TK_UINT Then T := TLLInt;
  If KindOf(T) = TK_UREAL Then T := TLFloat;
  Expr(N^.A, T);
  K := OKOf(T);
  Case N^.Op Of
    OP_PLUS : ;
    OP_NEG :
      If KindOf(T) = TK_MOD Then
      Begin
        M64 := Ty^[BaseOf(T)]^.Modulus;
        If (M64 = 4294967296) Or (M64 = 0) Then Emit(IR_UN, UO_NEG, K, 0)
        Else
        Begin
          { (M - x) mod M }
          Emit(IR_PUSHI, 0, 0, 0); Emit(IR_SWAP, 0, 0, 0);
          Emit(IR_PUSHI, LongInt(M64), 0, 0);
          CallLibIR('Mod_Sub', VK_I4);
        End;
      End
      Else Emit(IR_UN, UO_NEG, K, Ord(Not NoChecks));
    OP_ABS :
      If IsReal(T) Then Emit(IR_INTR, INX_FABS, 0, 0)
      Else If VKOf(T) = VK_I8 Then CallLibIR('Abs8', VK_I8)
      Else CallLibIR('Abs4', VK_I4);
    OP_NOT :
      If IsBoolType(T) Then Emit(IR_BOOLNOT, 0, 0, 0)
      Else If IsBoolArr(T) Then
      Begin
        Emit(IR_PUSHL, 0, 0, 0);
        Emit(IR_PUSHI, OP_NOT, 0, 0);
        CallLibIR('Bool_Arr', VK_I8);
        G.SSUsed := True;
      End
      Else
      Begin
        M64 := Ty^[BaseOf(T)]^.Modulus;
        If (M64 = 0) Then Emit(IR_UN, UO_NOT, OK_U8, 0)
        Else If (M64 And (M64 - 1)) = 0 Then
        Begin
          Emit(IR_PUSHI, LongInt(M64 - 1), 0, 0);
          Emit(IR_BIN, BO_XOR, OK_U4, 0);
        End
        Else
        Begin
          Emit(IR_PUSHI, LongInt(M64 - 1), 0, 0);
          Emit(IR_SWAP, 0, 0, 0);
          Emit(IR_BIN, BO_SUB, OK_U4, 0);
        End;
      End;
  End;
  GenUnary := ArithRes(T);
End;

{ ---------------- intervalles ---------------- }

Function VKMem(T : LongInt) : LongInt;
Begin
  Case VKOf(T) Of
    VK_I8 : VKMem := M_I8;
    VK_R8 : VKMem := M_R8;
  Else VKMem := M_I4;
  End;
End;

{ borne basse / haute d'un sous-type scalaire }
Procedure PushTypeLo(T : LongInt);
Var P : PType;
Begin
  T := FullOf(T); P := Ty^[T];
  If P^.Kind In [TK_FLOAT, TK_FIXED] Then PushR8Const(P^.LoF)
  Else If P^.Lo.St Then PushInt(P^.Lo.V, T)
  Else LoadSlot(P^.Lo.Lev, P^.Lo.Ofs, MemOf(T), SizeOfT(T));
End;

Procedure PushTypeHi(T : LongInt);
Var P : PType;
Begin
  T := FullOf(T); P := Ty^[T];
  If P^.Kind In [TK_FLOAT, TK_FIXED] Then PushR8Const(P^.HiF)
  Else If P^.Hi.St Then PushInt(P^.Hi.V, T)
  Else LoadSlot(P^.Hi.Lev, P^.Hi.Ofs, MemOf(T), SizeOfT(T));
End;

Procedure PushTypeBounds(T : LongInt);
Begin
  PushTypeLo(T);
  PushTypeHi(T);
End;


{ empile les bornes basse et haute d'un intervalle discret ; T : son type }
Function GenRange(N : PNode; Exp : LongInt; Var T : LongInt) : Boolean;
Var TA, TB, AT, D, Tmp : LongInt; A : PNode; X : Int64; L : TLoc; PT : LongInt;
Begin
  GenRange := False;
  T := 0;
  Case N^.K Of
    NK_RANGE :
      Begin
        If (Exp <> 0) And (KindOf(Exp) In [TK_UINT, TK_UREAL]) Then Exp := 0;
        If Exp = 0 Then
        Begin
          TA := TryType(N^.A, 0); TB := TryType(N^.B, 0);
          If Specific(TA) And (TryType(N^.B, TA) <> 0) Then Exp := TA
          Else If Specific(TB) And (TryType(N^.A, TB) <> 0) Then Exp := TB
          Else If (KindOf(TA) = TK_UINT) And (KindOf(TB) = TK_UINT) Then Exp := TInt
          Else If (KindOf(TA) In [TK_UINT, TK_UREAL]) And (KindOf(TB) In [TK_UINT, TK_UREAL]) Then Exp := TLFloat
          Else Begin Expr(N^.A, 0); Expr(N^.B, 0); ErrorAt(N^.Ln, N^.Cl, 'intervalle ambigu'); Exit; End;
        End;
        TA := Expr(N^.A, Exp);
        TB := Expr(N^.B, Exp);
        If (TA = 0) Or (TB = 0) Then Exit;
        If Not Covers(Exp, TA) Or Not Covers(Exp, TB) Then
        Begin
          ErrorAt(N^.Ln, N^.Cl, 'bornes de l''intervalle de type incorrect');
          Exit;
        End;
        T := Exp;
        GenRange := True;
      End;
    NK_SUBIND :
      Begin
        T := SubtypeInd(N);
        If T = 0 Then Exit;
        PushTypeBounds(T);
        GenRange := True;
      End;
    NK_ATTR :
      Begin
        If NameOf(N^.N) <> 'RANGE' Then Begin ErrorAt(N^.Ln, N^.Cl, 'intervalle attendu'); Exit; End;
        PT := TypeOfName(N^.A, True);
        If (PT <> 0) And Not IsArray(PT) Then
        Begin
          T := PT;
          PushTypeBounds(T);
          GenRange := True;
          Exit;
        End;
        { A'Range(D) : bornes d'un tableau }
        D := 1;
        If N^.L <> Nil Then
        Begin
          If Not SInt(N^.L^.A, X) Then Begin ErrorAt(N^.Ln, N^.Cl, 'dimension statique attendue'); Exit; End;
          D := X;
        End;
        If PT <> 0 Then
        Begin
          AT := FullOf(PT);
          If (D < 1) Or (D > Ty^[AT]^.NDim) Then Begin ErrorAt(N^.Ln, N^.Cl, 'dimension incorrecte'); Exit; End;
          T := Ty^[AT]^.Idx[D];
          If Not Ty^[AT]^.Constr Then Begin ErrorAt(N^.Ln, N^.Cl, 'type tableau non contraint'); Exit; End;
          PushBounds(AT);
          Emit(IR_DUP, 4, 0, 0);
          Emit(IR_LDIND, 8 * (D - 1), M_I4, 4);
          Emit(IR_SWAP, 0, 0, 0);
          Emit(IR_LDIND, 8 * (D - 1) + 4, M_I4, 4);
        End
        Else
        Begin
          If Not GenLoc(N^.A, 0, L) Then Exit;
          AT := FullOf(L.Ty);
          If KindOf(AT) = TK_ACCESS Then
          Begin
            LoadLoc(L);
            AT := FullOf(Ty^[AT]^.Desig);
            If Not IsArray(AT) Then Begin ErrorAt(N^.Ln, N^.Cl, 'tableau attendu'); Exit; End;
            If StaticArr(AT) Then Begin Emit(IR_POP, 4, 0, 0); PushBounds(AT); End;
          End
          Else
          Begin
            If Not IsArray(AT) Then Begin ErrorAt(N^.Ln, N^.Cl, '''Range : tableau attendu'); Exit; End;
            If (L.K <> LK_FAT) And StaticArr(AT) Then
            Begin
              If L.K = LK_ADDR Then Emit(IR_POP, 4, 0, 0);
              PushBounds(AT);
            End
            Else
            Begin
              FatLoc(L);
              { garder le mot haut (bornes) }
              Emit(IR_POP, 4, 0, 0);
            End;
          End;
          If (D < 1) Or (D > Ty^[AT]^.NDim) Then Begin ErrorAt(N^.Ln, N^.Cl, 'dimension incorrecte'); Exit; End;
          T := Ty^[AT]^.Idx[D];
          If NoEmit = 0 Then
          Begin
            Tmp := LocalAlloc(4, 4);
            Emit(IR_STLOC, Tmp, M_I4, 4);
            Emit(IR_LDLOC, Tmp, M_I4, 4);
            Emit(IR_LDIND, 8 * (D - 1), M_I4, 4);
            Emit(IR_LDLOC, Tmp, M_I4, 4);
            Emit(IR_LDIND, 8 * (D - 1) + 4, M_I4, 4);
          End;
        End;
        If VKOf(T) = VK_I8 Then
        Begin
          { indices sur 64 bits : bornes etendues }
          Tmp := LocalAlloc(4, 4);
          Emit(IR_STLOC, Tmp, M_I4, 4);
          Emit(IR_CONV, C_I4, C_I8, 0);
          Emit(IR_LDLOC, Tmp, M_I4, 4);
          Emit(IR_CONV, C_I4, C_I8, 0);
        End;
        GenRange := True;
      End;
  Else
    { marque de type }
    T := TypeOfName(N, True);
    If (T <> 0) And IsScalar(T) Then
    Begin
      PushTypeBounds(T);
      GenRange := True;
      Exit;
    End;
    ErrorAt(N^.Ln, N^.Cl, 'intervalle attendu');
  End;
End;

{ ---------------- appartenance ---------------- }

Function GenMembership(N : PNode; Exp : LongInt) : LongInt;
Var TX, T, Tmp, LT, LF, LE, LN, K, CT, H, Lo : LongInt; C : PNode; L : TLoc; M, SZ : LongInt;
Begin
  GenMembership := TBool;
  TX := TryType(N^.A, 0);
  If Not Specific(TX) Then
  Begin
    C := N^.L;
    T := 0;
    If C^.K = NK_RANGE Then
    Begin
      T := TryType(C^.A, 0);
      If Not Specific(T) Then T := TryType(C^.B, 0);
    End
    Else T := TypeOfName(C, True);
    If T = 0 Then T := TryType(C, 0);
    If Specific(T) Then TX := T
    Else If KindOf(TX) = TK_UINT Then TX := TLLInt
    Else If KindOf(TX) = TK_UREAL Then TX := TLFloat;
  End;
  If TX = 0 Then Begin Expr(N^.A, 0); Exit; End;
  If IsComposite(TX) Then
  Begin
    If Not GenLoc(N^.A, TX, L) Then Exit;
    If IsArray(TX) Then FatLoc(L) Else AddrLoc(L, N^.Ln, N^.Cl);
    If IsArray(TX) Then Begin M := M_I8; SZ := 8; End Else Begin M := M_I4; SZ := 4; End;
  End
  Else
  Begin
    Expr(N^.A, TX);
    M := VKMem(TX); SZ := VSizeOf(TX);
  End;
  If NoEmit > 0 Then
  Begin
    C := N^.L;
    While C <> Nil Do
    Begin
      If (C^.K In [NK_RANGE, NK_SUBIND]) Or ((C^.K = NK_ATTR) And (NameOf(C^.N) = 'RANGE')) Then GenRange(C, TX, T)
      Else If TypeOfName(C, True) = 0 Then TryType(C, TX);
      C := C^.Nx;
    End;
    Exit;
  End;
  Tmp := LocalAlloc(8, 4);
  Emit(IR_STLOC, Tmp, M, SZ);
  LT := NewLabel; LF := NewLabel; LE := NewLabel;
  K := OKOf(TX); If KindOf(TX) = TK_ENUM Then K := OK_I4;
  C := N^.L;
  While C <> Nil Do
  Begin
    LN := NewLabel;
    CT := TypeOfName(C, True);
    If (CT <> 0) And IsTagged(CT) Then
    Begin
      { appartenance a une classe ou a un type etiquete }
      Emit(IR_LDLOC, Tmp, M_I4, 4);
      Emit(IR_LDIND, 0, M_I4, 4);
      Emit(IR_PUSHDATA, Ty^[BaseOf(SpecOfClass(CT))]^.DTData, 0, 0);
      If IsClass(CT) Then CallLibIR('Tag_In', VK_I4)
      Else Emit(IR_CMP, CC_EQ, OK_U4, 0);
      Emit(IR_JT, LT, 0, 0);
    End
    Else If (CT <> 0) And IsScalar(CT) Then
    Begin
      Emit(IR_LDLOC, Tmp, M, SZ);
      PushTypeLo(CT);
      Emit4(IR_JCMP, LN, CC_LT, K, 0);
      Emit(IR_LDLOC, Tmp, M, SZ);
      PushTypeHi(CT);
      Emit4(IR_JCMP, LT, CC_LE, K, 0);
    End
    Else If (CT <> 0) Then
    Begin
      { type composite : les contraintes ne sont pas controlees }
      Emit(IR_JMP, LT, 0, 0);
    End
    Else If (C^.K In [NK_RANGE, NK_SUBIND]) Or ((C^.K = NK_ATTR) And (NameOf(C^.N) = 'RANGE')) Then
    Begin
      { intervalle, ou A'Range (Corriger ADAC) }
      If Not GenRange(C, TX, T) Then Exit;
      H := LocalAlloc(8, 4); Lo := LocalAlloc(8, 4);
      Emit(IR_STLOC, H, M, SZ);
      Emit(IR_STLOC, Lo, M, SZ);
      Emit(IR_LDLOC, Tmp, M, SZ);
      Emit(IR_LDLOC, Lo, M, SZ);
      Emit4(IR_JCMP, LN, CC_LT, K, 0);
      Emit(IR_LDLOC, Tmp, M, SZ);
      Emit(IR_LDLOC, H, M, SZ);
      Emit4(IR_JCMP, LT, CC_LE, K, 0);
    End
    Else
    Begin
      { valeur (Ada 2012) }
      Emit(IR_LDLOC, Tmp, M, SZ);
      Expr(C, TX);
      EmitCompare(OP_EQ, TX);
      Emit(IR_JT, LT, 0, 0);
    End;
    EmitLabel(LN);
    C := C^.Nx;
  End;
  EmitLabel(LF);
  Emit(IR_PUSHI, Ord(N^.Op = 1), 0, 0);
  Emit(IR_JMP, LE, 0, 0);
  EmitLabel(LT);
  Emit(IR_PUSHI, Ord(N^.Op <> 1), 0, 0);
  EmitLabel(LE);
End;
{ ==================================================================== }
{ Partie 8 ter - Expressions : attributs, agregats, allocateurs        }
{ ==================================================================== }

Procedure InitObj(T : LongInt; AddrSlot : LongInt); Forward;
Procedure StoreTo(T : LongInt; V : PNode; Ln, Cl : LongInt); Forward;

{ valeur par defaut d'un composant d'article : ses noms sont resolus dans
  la region de la declaration du type (Corriger ADAC : un litteral du
  paquetage du type, ex. Ordinary_File d'Ada.Directories, n'est pas
  visible depuis l'unite qui declare l'objet) }
Procedure StoreCompDef(T : LongInt; C : PComp; Ln, Cl : LongInt);
Var R : PRegion; Sv : PChainSave;
Begin
  R := PRegion(C^.DefReg);
  If (R <> Nil) And (R^.Active = 0) Then
  Begin
    New(Sv);
    ChainSave(Sv^);
    ChainSet(R);
    StoreTo(T, C^.Def, Ln, Cl);
    ChainRestore(Sv^);
    Dispose(Sv);
  End
  Else StoreTo(T, C^.Def, Ln, Cl);
End;

Var
  AggCtx : LongInt;     { case des bornes de la cible (agregat others sans contrainte) }
Function DTOf(T : LongInt) : LongInt; Forward;

{ entier I4 (ou I8) de la pile -> universel, represente selon Exp }
Function FinishUniv(VK, Exp : LongInt) : LongInt;
Begin
  If (Exp <> 0) And IsReal(Exp) Then
  Begin
    If VK = VK_I8 Then Emit(IR_CONV, C_I8, C_R8, 0) Else Emit(IR_CONV, C_I4, C_R8, 0);
  End
  Else If (Exp = 0) Or (VKOf(Exp) = VK_I8) Or (KindOf(Exp) = TK_UINT) Then
  Begin
    If VK = VK_I4 Then Emit(IR_CONV, C_I4, C_I8, 0);
  End
  Else If VK = VK_I8 Then Emit(IR_CONV, C_I8, C_I4, 1);
  FinishUniv := TUInt;
End;

{ ---------------- tables des noms d'enumerations ---------------- }

Function EnumTable(T : LongInt) : LongInt;
Var B, I, D, S : LongInt; Nm : String;
Begin
  B := BaseOf(T);
  If Ty^[B]^.EnumTab = 0 Then
  Begin
    D := DataAlloc(4 + 8 * Ty^[B]^.NLits, 4);
    BufPutD(DataB, D, Ty^[B]^.NLits);
    For I := 0 To Ty^[B]^.NLits - 1 Do
    Begin
      Nm := UpStr(NameOf(Ty^[B]^.Lits^[I]));
      If (Length(Nm) = 3) And (Nm[1] = '''') Then Nm := NameOf(Ty^[B]^.Lits^[I]);
      S := DataStr(Nm);
      AddFix(True, D + 4 + 8 * I, FX_DATA, 0);
      BufPutD(DataB, D + 4 + 8 * I, S);
      BufPutD(DataB, D + 8 + 8 * I, Length(Nm));
    End;
    Ty^[B]^.EnumTab := D + 1;
  End;
  EnumTable := Ty^[B]^.EnumTab - 1;
End;

{ largeur maximale de l'image ('Width) }
Function StaticWidth(T : LongInt) : LongInt;
Var Lo, Hi : Int64; W, I, K : LongInt; S : String;
Begin
  StaticWidth := 0;
  T := FullOf(T);
  If KindOf(T) = TK_ENUM Then
  Begin
    If Ty^[BaseOf(T)]^.IsChar Then Begin StaticWidth := 3; Exit; End;
    W := 0;
    For I := Ty^[T]^.Lo.V To Ty^[T]^.Hi.V Do
    Begin
      K := Length(NameOf(Ty^[BaseOf(T)]^.Lits^[I]));
      If K > W Then W := K;
    End;
    StaticWidth := W;
    Exit;
  End;
  If ScalarBounds(T, Lo, Hi) Then
  Begin
    S := I64Str(Lo); W := Length(S); If Lo >= 0 Then Inc(W);
    S := I64Str(Hi); K := Length(S); If Hi >= 0 Then Inc(K);
    If K > W Then W := K;
    StaticWidth := W;
  End;
End;

{ ---------------- levee d'exception ---------------- }

Procedure GenRaise(EN, MsgN : PNode; Ln, Cl : LongInt);
Var NI : TNameInfo; T : LongInt;
Begin
  If EN = Nil Then
  Begin
    If G.InHandler = 0 Then Begin ErrorAt(Ln, Cl, 'raise sans nom hors d''un gestionnaire'); Exit; End;
    Emit(IR_LDLOC, G.ExcSlot, M_I4, 4);
    Emit(IR_INTR, INX_THROWRAW, 0, 0);
    Exit;
  End;
  ClassifyName(EN, NI, False);
  If NI.K = NI_NONE Then Exit;
  If NI.K <> NI_EXC Then Begin ErrorAt(EN^.Ln, EN^.Cl, 'nom d''exception attendu'); Exit; End;
  If MsgN <> Nil Then
  Begin
    T := Expr(MsgN, TString);
    If (T <> 0) And Not Covers(TString, T) Then ErrorAt(MsgN^.Ln, MsgN^.Cl, 'cha' + #140 + 'ne attendue');
    CallLibIR('Set_Msg', VK_NONE);
  End
  Else CallLibIR('Clear_Msg', VK_NONE);
  PushExc(NI.E);
  Emit(IR_INTR, INX_THROWRAW, 0, 0);
End;

{ ---------------- expressions conditionnelles ---------------- }

Function CondExprType(N : PNode; Exp : LongInt) : LongInt;
Var C : PNode; T : LongInt;
Begin
  CondExprType := Exp;
  If (Exp <> 0) And Specific(Exp) Then Exit;
  C := N;
  While C <> Nil Do
  Begin
    If C^.K = NK_IFX Then T := TryType(C^.B, 0)
    Else If C^.K = NK_CASEX Then T := 0
    Else T := TryType(C, 0);
    If Specific(T) Then Begin CondExprType := T; Exit; End;
    If C^.K = NK_IFX Then C := C^.C Else C := Nil;
  End;
  T := TryType(N^.B, 0);
  If KindOf(T) = TK_UINT Then T := TInt
  Else If KindOf(T) = TK_UREAL Then T := TLFloat
  Else If KindOf(T) = TK_STRLIT Then T := TString;
  CondExprType := T;
End;

Function ValueExpr(N : PNode; T : LongInt) : LongInt;
Var S : LongInt;
Begin
  S := Expr(N, T);
  If (S <> 0) And IsArray(T) Then ArrConv(S, T, N^.Ln, N^.Cl)
  Else If (S <> 0) And IsScalar(T) Then CheckRange(T, S);
  If (S <> 0) And Not Covers(T, S) Then
    ErrorAt(N^.Ln, N^.Cl, 'type incompatible : ' + TypeName(T) + ' attendu, ' + TypeName(S) + ' trouv' + #130);
  ValueExpr := S;
End;

Function GenIfExpr(N : PNode; Exp : LongInt) : LongInt;
Var T, LEnd, LNext : LongInt; C : PNode;
Begin
  T := CondExprType(N, Exp);
  GenIfExpr := T;
  If T = 0 Then Begin Expr(N^.B, 0); Exit; End;
  LEnd := NewLabel;
  C := N;
  While True Do
  Begin
    LNext := NewLabel;
    Expr(C^.A, TBool);
    Emit(IR_JF, LNext, 0, 0);
    ValueExpr(C^.B, T);
    Emit(IR_JMP, LEnd, 0, 0);
    EmitLabel(LNext);
    If C^.C = Nil Then
    Begin
      If Not IsBoolType(T) Then ErrorAt(N^.Ln, N^.Cl, 'else attendu');
      Emit(IR_PUSHI, 1, 0, 0);
      Break;
    End;
    If C^.C^.K = NK_IFX Then C := C^.C
    Else Begin ValueExpr(C^.C, T); Break; End;
  End;
  EmitLabel(LEnd);
End;

{ test d'un choix (valeur de type TS dans la case Tmp) : saut a LMatch }
Procedure ChoiceTest(C : PNode; Tmp, TS, LMatch : LongInt);
Var CT, K, M, SZ, LN, H, Lo, T : LongInt;
Begin
  M := VKMem(TS); SZ := VSizeOf(TS);
  K := OKOf(TS); If KindOf(TS) = TK_ENUM Then K := OK_I4;
  If C^.K = NK_OTHERS Then Begin Emit(IR_JMP, LMatch, 0, 0); Exit; End;
  CT := TypeOfName(C, True);
  LN := NewLabel;
  If (C^.K In [NK_RANGE, NK_SUBIND]) Or (CT <> 0) Or ((C^.K = NK_ATTR) And (NameOf(C^.N) = 'RANGE')) Then
  Begin
    If Not GenRange(C, TS, T) Then Exit;
    H := LocalAlloc(8, 4); Lo := LocalAlloc(8, 4);
    Emit(IR_STLOC, H, M, SZ);
    Emit(IR_STLOC, Lo, M, SZ);
    Emit(IR_LDLOC, Tmp, M, SZ);
    Emit(IR_LDLOC, Lo, M, SZ);
    Emit4(IR_JCMP, LN, CC_LT, K, 0);
    Emit(IR_LDLOC, Tmp, M, SZ);
    Emit(IR_LDLOC, H, M, SZ);
    Emit4(IR_JCMP, LMatch, CC_LE, K, 0);
  End
  Else
  Begin
    Emit(IR_LDLOC, Tmp, M, SZ);
    T := Expr(C, TS);
    If (T <> 0) And Not Covers(TS, T) Then ErrorAt(C^.Ln, C^.Cl, 'choix de type incorrect');
    Emit4(IR_JCMP, LMatch, CC_EQ, K, 0);
  End;
  EmitLabel(LN);
End;

{ type du selecteur d'un case }
Function SelectorType(A : PNode) : LongInt;
Var T : LongInt;
Begin
  T := TryType(A, 0);
  If KindOf(T) = TK_UINT Then T := TInt;
  SelectorType := T;
End;

Function GenCaseExpr(N : PNode; Exp : LongInt) : LongInt;
Var T, TS, Tmp, LEnd, LBody, LNext : LongInt; W, C : PNode;
Begin
  GenCaseExpr := 0;
  T := Exp;
  If (T = 0) Or Not Specific(T) Then
  Begin
    W := N^.L; T := 0;
    While (W <> Nil) And Not Specific(T) Do Begin T := TryType(W^.B, 0); W := W^.Nx; End;
    If KindOf(T) = TK_UINT Then T := TInt;
  End;
  TS := SelectorType(N^.A);
  If (TS = 0) Or (T = 0) Then Begin Expr(N^.A, 0); Exit; End;
  Expr(N^.A, TS);
  GenCaseExpr := T;
  If NoEmit > 0 Then
  Begin
    W := N^.L;
    While W <> Nil Do Begin ValueExpr(W^.B, T); W := W^.Nx; End;
    Exit;
  End;
  Tmp := LocalAlloc(8, 4);
  Emit(IR_STLOC, Tmp, VKMem(TS), VSizeOf(TS));
  LEnd := NewLabel;
  W := N^.L;
  While W <> Nil Do
  Begin
    LBody := NewLabel; LNext := NewLabel;
    C := W^.L;
    While C <> Nil Do Begin ChoiceTest(C, Tmp, TS, LBody); C := C^.Nx; End;
    Emit(IR_JMP, LNext, 0, 0);
    EmitLabel(LBody);
    ValueExpr(W^.B, T);
    Emit(IR_JMP, LEnd, 0, 0);
    EmitLabel(LNext);
    W := W^.Nx;
  End;
  CallLibIR('Throw_Case', VK_NONE);
  PushInt(0, T);
  EmitLabel(LEnd);
End;

{ ---------------- attributs ---------------- }

{ prefixe d'un attribut de tableau -> bloc des bornes (I4) ; renvoie le type }
Function ArrBoundsOf(P : PNode; Var AT : LongInt) : Boolean;
Var L : TLoc; T : LongInt;
Begin
  ArrBoundsOf := False;
  T := TypeOfName(P, True);
  If T <> 0 Then
  Begin
    AT := FullOf(T);
    If Not IsArray(AT) Or Not Ty^[AT]^.Constr Then Exit;
    PushBounds(AT);
    ArrBoundsOf := True;
    Exit;
  End;
  If Not GenLoc(P, 0, L) Then Exit;
  AT := FullOf(L.Ty);
  If KindOf(AT) = TK_ACCESS Then
  Begin
    LoadLoc(L);
    If Not NoChecks Then Emit(IR_NULLCHK, 0, 0, 0);
    AT := FullOf(Ty^[AT]^.Desig);
    If Not IsArray(AT) Then Exit;
    If StaticArr(AT) Then Begin Emit(IR_POP, 4, 0, 0); PushBounds(AT); End;
    ArrBoundsOf := True;
    Exit;
  End;
  If Not IsArray(AT) Then Exit;
  If (L.K <> LK_FAT) And StaticArr(AT) Then
  Begin
    If L.K = LK_ADDR Then Emit(IR_POP, 4, 0, 0);
    PushBounds(AT);
  End
  Else
  Begin
    FatLoc(L);
    Emit(IR_POP, 4, 0, 0);
  End;
  ArrBoundsOf := True;
End;

{ prefixe d'acces a sous-programme : P'Access }
Function SubAccess(N : PNode; Exp : LongInt; Var L : TLoc) : Boolean;
Var NI : TNameInfo; E : PEnt; I, J : LongInt; S, PS : PSubInfo; Ok : Boolean; F : LongInt;
Begin
  SubAccess := False;
  ClassifyName(N^.A, NI, False);
  If NI.K <> NI_SUBS Then Exit;
  If (Exp = 0) Or (KindOf(Exp) <> TK_ACCSUB) Then
  Begin
    If NI.NC = 1 Then E := NI.C[0]
    Else Begin ErrorAt(N^.Ln, N^.Cl, 'type d''acc' + #138 + 's ' + #133 + ' un sous-programme attendu'); Exit; End;
  End
  Else
  Begin
    PS := PSubInfo(Ty^[FullOf(Exp)]^.Prof);
    E := Nil;
    For I := 0 To NI.NC - 1 Do
    Begin
      S := NI.C[I]^.Sub;
      If (S = Nil) Or (S^.NP <> PS^.NP) Or (S^.IsFunc <> PS^.IsFunc) Then Continue;
      Ok := True;
      For J := 0 To S^.NP - 1 Do
        If BaseOf(S^.P^[J].Ty) <> BaseOf(PS^.P^[J].Ty) Then Ok := False;
      If S^.IsFunc And (BaseOf(S^.RetTy) <> BaseOf(PS^.RetTy)) Then Ok := False;
      If Ok Then Begin E := NI.C[I]; Break; End;
    End;
    If E = Nil Then Begin ErrorAt(N^.Ln, N^.Cl, 'aucun sous-programme de ce profil'); Exit; End;
  End;
  E := FinalSub(E);
  If (E^.Sub = Nil) Or (E^.Sub^.Fn <= 0) Or (E^.Sub^.Intr <> 0) Or (E^.Sub^.PredefOp <> 0) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, '''Access sur ce sous-programme non pris en charge');
    Exit;
  End;
  If NoEmit = 0 Then
  Begin
    If E^.Sub^.HasLink Then
    Begin
      PushFrame(E^.Sub^.Level - 1);
      Emit(IR_PUSHFN, E^.Sub^.Fn, 0, 0);
    End
    Else
    Begin
      { sous-programme sans lien : relais qui retire le lien }
      Emit(IR_PUSHI, 0, 0, 0);
      If E^.Sub^.ImpName = 0 Then
      Begin
        F := FuncNew(FK_THUNK);
        Fn^[F]^.Target := E^.Sub^.Fn;
        Fn^[F]^.Name := 'thunk_' + Fn^[E^.Sub^.Fn]^.Name;
        Fn^[F]^.Done := False;
        E^.Sub^.ImpName := -F;
      End;
      Emit(IR_PUSHFN, -E^.Sub^.ImpName, 0, 0);
    End;
  End;
  FillChar(L, SizeOf(L), 0);
  L.K := LK_VAL;
  If (Exp <> 0) And (KindOf(Exp) = TK_ACCSUB) Then L.Ty := Exp
  Else
  Begin
    L.Ty := TypeNew(TK_ACCSUB);
    Ty^[L.Ty]^.Size := 8; Ty^[L.Ty]^.Mem := M_I8; Ty^[L.Ty]^.Prof := E^.Sub;
  End;
  SubAccess := True;
End;

{ type d'acces anonyme vers T }
Function AnonAccess(T : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := TypeNew(TK_ACCESS);
  Ty^[A]^.Desig := T; Ty^[A]^.Size := 4; Ty^[A]^.Mem := M_I4; Ty^[A]^.Align := 4;
  Ty^[A]^.AccAnon := True; Ty^[A]^.AccAll := True;
  AnonAccess := A;
End;

Function LibUnitEnt(Pkg : String) : PEnt;
Var E : PEnt; P, K : LongInt; Part : String;
Begin
  LibUnitEnt := Nil;
  P := Pos('.', Pkg);
  If P = 0 Then Part := Pkg Else Part := Copy(Pkg, 1, P - 1);
  E := FindIn(RLib, NameId(Part));
  While (E <> Nil) And (P > 0) Do
  Begin
    Delete(Pkg, 1, P);
    P := Pos('.', Pkg);
    If P = 0 Then Part := Pkg Else Part := Copy(Pkg, 1, P - 1);
    K := NameId(Part);
    E := E^.Child;
    While (E <> Nil) And (E^.Name <> K) Do E := E^.Sib;
  End;
  If (E <> Nil) And (E^.Kind <> EK_PKG) Then E := Nil;
  LibUnitEnt := E;
End;

Function LibType(Const Pkg, Nm : String) : LongInt;
Var E : PEnt;
Begin
  LibType := 0;
  E := LibUnitEnt(Pkg);
  If E = Nil Then Exit;
  E := FindIn(E^.Pkg, NameId(Nm));
  If (E <> Nil) And (E^.Kind = EK_TYPE) Then LibType := E^.Ty;
End;

Function GenAttr(N : PNode; Exp : LongInt; Var L : TLoc) : Boolean;
Var A : String; PT, T, AT, D, Tmp, VK, LA, LB : LongInt; X : Int64; V : TSVal; PL : TLoc; Arg : PNode;
    NI : TNameInfo;
Begin
  GenAttr := False;
  FillChar(L, SizeOf(L), 0);
  L.K := LK_VAL;
  A := NameOf(N^.N);
  Arg := Nil;
  If N^.L <> Nil Then Arg := N^.L^.A;
  { valeurs statiques }
  If (A <> 'IMAGE') And (A <> 'VALUE') And (A <> 'IMG') And (A <> 'Z_IMAGE') And (A <> 'ACCESS') And StaticEval(N, V) And (V.K <> SV_STR) Then
  Begin
    If (A = 'POS') Or (A = 'LENGTH') Or (A = 'SIZE') Or (A = 'DIGITS') Or (A = 'COMPONENT_SIZE') Or (A = 'MODULUS') Then V.T := 0;
    PushStatic(V, Exp);
    L.Ty := StaticType(V);
    GenAttr := True;
    Exit;
  End;
  PT := TypeOfName(N^.A, True);
  If (A = 'FIRST') Or (A = 'LAST') Or (A = 'LENGTH') Then
  Begin
    If (PT <> 0) And IsScalar(PT) Then
    Begin
      If A = 'LENGTH' Then Begin ErrorAt(N^.Ln, N^.Cl, '''Length sur un type scalaire'); Exit; End;
      If A = 'FIRST' Then PushTypeLo(PT) Else PushTypeHi(PT);
      L.Ty := PT; GenAttr := True; Exit;
    End;
    D := 1;
    If Arg <> Nil Then Begin If Not SInt(Arg, X) Then Begin ErrorAt(N^.Ln, N^.Cl, 'dimension statique attendue'); Exit; End; D := X; End;
    If Not ArrBoundsOf(N^.A, AT) Then Begin ErrorAt(N^.Ln, N^.Cl, '''' + DispOf(N^.N) + ' : tableau ou type scalaire attendu'); Exit; End;
    If (D < 1) Or (D > Ty^[AT]^.NDim) Then Begin ErrorAt(N^.Ln, N^.Cl, 'dimension incorrecte'); Exit; End;
    If A = 'FIRST' Then Emit(IR_LDIND, 8 * (D - 1), M_I4, 4)
    Else If A = 'LAST' Then Emit(IR_LDIND, 8 * (D - 1) + 4, M_I4, 4)
    Else
    Begin
      Emit(IR_DUP, 4, 0, 0);
      Emit(IR_LDIND, 8 * (D - 1) + 4, M_I4, 4);
      Emit(IR_SWAP, 0, 0, 0);
      Emit(IR_LDIND, 8 * (D - 1), M_I4, 4);
      Emit(IR_BIN, BO_SUB, OK_I4, 0);
      Emit(IR_ADDI, 1, 0, 0);
      CallLibIR('Non_Neg', VK_I4);
      L.Ty := FinishUniv(VK_I4, Exp);
      GenAttr := True;
      Exit;
    End;
    T := Ty^[AT]^.Idx[D];
    If VKOf(T) = VK_I8 Then Emit(IR_CONV, C_I4, C_I8, 0);
    L.Ty := T;
    GenAttr := True;
    Exit;
  End;
  If A = 'RANGE' Then Begin ErrorAt(N^.Ln, N^.Cl, '''Range n''est pas une valeur'); Exit; End;
  If (A = 'ACCESS') Or (A = 'UNCHECKED_ACCESS') Or (A = 'UNRESTRICTED_ACCESS') Then
  Begin
    ClassifyName(N^.A, NI, True);
    If NI.K = NI_SUBS Then Begin GenAttr := SubAccess(N, Exp, L); Exit; End;
    If Not GenLoc(N^.A, 0, PL) Then Exit;
    If IsArray(PL.Ty) And (PL.K = LK_FAT) Then
    Begin
      { objet tableau dynamique : [bornes][donnees] contigus -> adresse des bornes }
      Emit(IR_POP, 4, 0, 0);
    End
    Else AddrLoc(PL, N^.Ln, N^.Cl);
    If (Exp <> 0) And (KindOf(Exp) = TK_ACCESS) Then L.Ty := Exp Else L.Ty := AnonAccess(PL.Ty);
    GenAttr := True;
    Exit;
  End;
  If A = 'ADDRESS' Then
  Begin
    If Not GenLoc(N^.A, 0, PL) Then Exit;
    If PL.K = LK_FAT Then Begin Emit(IR_SWAP, 0, 0, 0); Emit(IR_POP, 4, 0, 0); End
    Else AddrLoc(PL, N^.Ln, N^.Cl);
    L.Ty := LibType('SYSTEM', 'ADDRESS');
    If L.Ty = 0 Then L.Ty := TInt;
    GenAttr := True;
    Exit;
  End;
  If (A = 'SIZE') Or (A = 'OBJECT_SIZE') Or (A = 'VALUE_SIZE') Then
  Begin
    T := TryType(N^.A, 0);
    If T = 0 Then Exit;
    Emit(IR_PUSHI, SizeOfT(T) * 8, 0, 0);
    L.Ty := FinishUniv(VK_I4, Exp);
    GenAttr := True;
    Exit;
  End;
  If A = 'TAG' Then
  Begin
    If PT <> 0 Then
    Begin
      If Not IsTagged(PT) Then Begin ErrorAt(N^.Ln, N^.Cl, '''Tag : type '#130'tiquet'#130' attendu'); Exit; End;
      If NoEmit = 0 Then Emit(IR_PUSHDATA, DTOf(PT), 0, 0);
    End
    Else
    Begin
      If Not GenLoc(N^.A, 0, PL) Then Exit;
      AddrLoc(PL, N^.Ln, N^.Cl);
      Emit(IR_LDIND, 0, M_I4, 4);
    End;
    L.Ty := LibType('ADA.TAGS', 'TAG');
    If L.Ty = 0 Then L.Ty := TInt;
    GenAttr := True;
    Exit;
  End;
  If A = 'IDENTITY' Then
  Begin
    ClassifyName(N^.A, NI, False);
    If NI.K <> NI_EXC Then Exit;
    PushExc(NI.E);
    L.Ty := LibType('ADA.EXCEPTIONS', 'EXCEPTION_ID');
    If L.Ty = 0 Then L.Ty := TInt;
    GenAttr := True;
    Exit;
  End;
  If A = 'VALID' Then
  Begin
    If Not GenLoc(N^.A, 0, PL) Then Exit;
    T := PL.Ty;
    LoadLoc(PL);
    If IsDiscrete(T) Then
    Begin
      Tmp := LocalAlloc(8, 4);
      Emit(IR_STLOC, Tmp, VKMem(T), VSizeOf(T));
      LA := NewLabel; LB := NewLabel;
      Emit(IR_LDLOC, Tmp, VKMem(T), VSizeOf(T)); PushTypeLo(T); Emit4(IR_JCMP, LA, CC_LT, OKOf(T), 0);
      Emit(IR_LDLOC, Tmp, VKMem(T), VSizeOf(T)); PushTypeHi(T); Emit4(IR_JCMP, LA, CC_GT, OKOf(T), 0);
      Emit(IR_PUSHI, 1, 0, 0); Emit(IR_JMP, LB, 0, 0);
      EmitLabel(LA); Emit(IR_PUSHI, 0, 0, 0);
      EmitLabel(LB);
    End
    Else Begin Emit(IR_POP, VSizeOf(T), 0, 0); Emit(IR_PUSHI, 1, 0, 0); End;
    L.Ty := TBool; GenAttr := True; Exit;
  End;
  If A = 'CONSTRAINED' Then Begin Emit(IR_PUSHI, 1, 0, 0); L.Ty := TBool; GenAttr := True; Exit; End;
  If (A = 'CALLABLE') Or (A = 'TERMINATED') Then
  Begin
    If Not GenLoc(N^.A, 0, PL) Then Exit;
    AddrLoc(PL, N^.Ln, N^.Cl);
    If A = 'CALLABLE' Then CallLibIR('Task_Callable', VK_I4) Else CallLibIR('Task_Terminated', VK_I4);
    L.Ty := TBool; GenAttr := True; Exit;
  End;
  If A = 'COUNT' Then Begin Emit(IR_PUSHI, 0, 0, 0); L.Ty := FinishUniv(VK_I4, Exp); GenAttr := True; Exit; End;
  { attributs dont le prefixe est un objet scalaire (Ada 2012 : X'Image) }
  If (PT = 0) And ((A = 'IMAGE') Or (A = 'IMG') Or (A = 'Z_IMAGE') Or (A = 'WIDE_IMAGE') Or (A = 'WIDE_WIDE_IMAGE')) Then
  Begin
    PT := TryType(N^.A, 0);
    If PT = 0 Then Begin Expr(N^.A, 0); Exit; End;
    If KindOf(PT) = TK_UINT Then PT := TLLInt;
    If KindOf(PT) = TK_UREAL Then PT := TLFloat;
    Arg := N^.A;
  End;
  If PT = 0 Then
  Begin
    { prefixe objet : on prend son type }
    PT := TryType(N^.A, 0);
    If (PT = 0) Then Begin ErrorAt(N^.Ln, N^.Cl, 'attribut ''' + DispOf(N^.N) + ''' : pr' + #130 + 'fixe incorrect'); Exit; End;
  End;
  If (A = 'IMAGE') Or (A = 'IMG') Or (A = 'Z_IMAGE') Or (A = 'WIDE_IMAGE') Or (A = 'WIDE_WIDE_IMAGE') Then
  Begin
    If Arg = Nil Then Begin ErrorAt(N^.Ln, N^.Cl, 'argument attendu'); Exit; End;
    T := ValueExpr(Arg, PT);
    If T = 0 Then Exit;
    If IsCharType(PT) Then CallLibIR('Char_Image', VK_I8)
    Else If KindOf(PT) = TK_ENUM Then
    Begin
      If NoEmit = 0 Then Emit(IR_PUSHDATA, EnumTable(PT), 0, 0);
      CallLibIR('Enum_Image', VK_I8);
    End
    Else If KindOf(PT) = TK_FLOAT Then
    Begin
      Emit(IR_PUSHI, Ty^[FullOf(PT)]^.Digits, 0, 0);
      CallLibIR('Float_Image', VK_I8);
    End
    Else If KindOf(PT) = TK_FIXED Then
    Begin
      X := 0;
      V.R := Ty^[FullOf(PT)]^.Delta;
      While (V.R < 0.99) And (X < 18) Do Begin V.R := V.R * 10; Inc(X); End;
      If X = 0 Then X := 1;
      Emit(IR_PUSHI, LongInt(X), 0, 0);
      CallLibIR('Fixed_Image', VK_I8);
    End
    Else If IsInteger(PT) Then
    Begin
      If (KindOf(PT) = TK_MOD) And (VKOf(PT) = VK_I4) Then Emit(IR_CONV, C_U4, C_I8, 0)
      Else If VKOf(PT) = VK_I4 Then Emit(IR_CONV, C_I4, C_I8, 0);
      CallLibIR('Int_Image', VK_I8);
    End
    Else Begin ErrorAt(N^.Ln, N^.Cl, '''Image : type scalaire attendu'); Exit; End;
    { image sans l'espace de tete (Put d'un scalaire, dialecte DEV-COOLS) }
    If A = 'Z_IMAGE' Then CallLibIR('Img_Trim', VK_I8);
    G.SSUsed := True;
    L.K := LK_FAT; L.Ty := TString;
    GenAttr := True;
    Exit;
  End;
  If A = 'VALUE' Then
  Begin
    If Arg = Nil Then Exit;
    T := Expr(Arg, TString);
    If KindOf(PT) = TK_ENUM Then
    Begin
      If IsCharType(PT) Then CallLibIR('Char_Value', VK_I4)
      Else
      Begin
        If NoEmit = 0 Then Emit(IR_PUSHDATA, EnumTable(PT), 0, 0);
        CallLibIR('Enum_Value', VK_I4);
      End;
      CheckRange(PT, BaseOf(PT));
    End
    Else If IsReal(PT) Then Begin CallLibIR('Float_Value', VK_R8); CheckRange(PT, 0); End
    Else If IsInteger(PT) Then Begin CallLibIR('Int_Value', VK_I8); ConvertNum(TLLInt, PT, True); End;
    L.Ty := PT;
    GenAttr := True;
    Exit;
  End;
  If (A = 'POS') Or (A = 'ENUM_REP') Then
  Begin
    If Arg = Nil Then Exit;
    T := ValueExpr(Arg, PT);
    VK := VKOf(PT);
    L.Ty := FinishUniv(VK, Exp);
    GenAttr := True;
    Exit;
  End;
  If (A = 'VAL') Or (A = 'ENUM_VAL') Then
  Begin
    If Arg = Nil Then Exit;
    T := TryType(Arg, 0);
    If KindOf(T) = TK_UINT Then T := TLLInt;
    If (T = 0) Or Not IsInteger(T) Then Begin Expr(Arg, TInt); If T <> 0 Then ErrorAt(N^.Ln, N^.Cl, 'entier attendu'); Exit; End;
    Expr(Arg, T);
    ConvertNum(T, PT, True);
    L.Ty := PT;
    GenAttr := True;
    Exit;
  End;
  If (A = 'SUCC') Or (A = 'PRED') Then
  Begin
    If Arg = Nil Then Exit;
    T := ValueExpr(Arg, PT);
    If IsReal(PT) Then
    Begin
      Emit(IR_PUSHI, Ord(A = 'SUCC'), 0, 0);
      CallLibIR('Float_Succ', VK_R8);
    End
    Else
    Begin
      If VKOf(PT) = VK_I8 Then
      Begin
        If A = 'SUCC' Then Emit(IR_PUSHL, 1, 0, 0) Else Emit(IR_PUSHL, -1, -1, 0);
        Emit(IR_BIN, BO_ADD, OK_I8, Ord(Not NoChecks));
      End
      Else If A = 'SUCC' Then Emit(IR_ADDI, 1, 0, 0) Else Emit(IR_ADDI, -1, 0, 0);
      If KindOf(PT) = TK_MOD Then
      Begin
        If Ty^[BaseOf(PT)]^.Modulus <> 4294967296 Then
        Begin
          Emit(IR_PUSHI, 0, 0, 0);
          Emit(IR_PUSHI, LongInt(Ty^[BaseOf(PT)]^.Modulus), 0, 0);
          CallLibIR('Mod_Add', VK_I4);
        End;
      End
      Else CheckRange(BaseOf(PT), 0);
    End;
    L.Ty := BaseOf(PT);
    GenAttr := True;
    Exit;
  End;
  If (A = 'MIN') Or (A = 'MAX') Then
  Begin
    If (N^.L = Nil) Or (N^.L^.Nx = Nil) Then Exit;
    T := PT;
    If KindOf(T) In [TK_UINT] Then T := TLLInt;
    ValueExpr(N^.L^.A, T);
    ValueExpr(N^.L^.Nx^.A, T);
    If IsReal(T) Then Begin If A = 'MIN' Then CallLibIR('Min_F', VK_R8) Else CallLibIR('Max_F', VK_R8); End
    Else If VKOf(T) = VK_I8 Then Begin If A = 'MIN' Then CallLibIR('Min_8', VK_I8) Else CallLibIR('Max_8', VK_I8); End
    Else If KindOf(T) = TK_MOD Then Begin If A = 'MIN' Then CallLibIR('Min_U4', VK_I4) Else CallLibIR('Max_U4', VK_I4); End
    Else Begin If A = 'MIN' Then CallLibIR('Min_4', VK_I4) Else CallLibIR('Max_4', VK_I4); End;
    L.Ty := BaseOf(T);
    GenAttr := True;
    Exit;
  End;
  If A = 'WIDTH' Then
  Begin
    Emit(IR_PUSHI, StaticWidth(PT), 0, 0);
    L.Ty := FinishUniv(VK_I4, Exp);
    GenAttr := True;
    Exit;
  End;
  If (A = 'TRUNCATION') Or (A = 'ROUNDING') Or (A = 'UNBIASED_ROUNDING') Or (A = 'FLOOR') Or (A = 'CEILING') Or
     (A = 'MACHINE') Or (A = 'MODEL') Or (A = 'MACHINE_ROUNDING') Then
  Begin
    If Arg = Nil Then Exit;
    ValueExpr(Arg, PT);
    If A = 'TRUNCATION' Then Emit(IR_INTR, 26, 0, 0)
    Else If A = 'FLOOR' Then Emit(IR_INTR, 23, 0, 0)
    Else If A = 'CEILING' Then Emit(IR_INTR, 24, 0, 0)
    Else If (A = 'UNBIASED_ROUNDING') Or (A = 'MACHINE_ROUNDING') Then Emit(IR_INTR, 25, 0, 0)
    Else If A = 'ROUNDING' Then CallLibIR('Round_F', VK_R8);
    L.Ty := BaseOf(PT);
    GenAttr := True;
    Exit;
  End;
  If (A = 'REMAINDER') Or (A = 'COPY_SIGN') Or (A = 'ADJACENT') Then
  Begin
    If (N^.L = Nil) Or (N^.L^.Nx = Nil) Then Exit;
    ValueExpr(N^.L^.A, PT); ValueExpr(N^.L^.Nx^.A, PT);
    If A = 'REMAINDER' Then CallLibIR('Remainder_F', VK_R8)
    Else If A = 'COPY_SIGN' Then CallLibIR('Copy_Sign_F', VK_R8)
    Else Emit(IR_POP, 8, 0, 0);
    L.Ty := BaseOf(PT);
    GenAttr := True;
    Exit;
  End;
  If A = 'MOD' Then
  Begin
    If Arg = Nil Then Exit;
    T := TryType(Arg, 0); If KindOf(T) = TK_UINT Then T := TLLInt;
    Expr(Arg, T);
    If VKOf(T) = VK_I4 Then Emit(IR_CONV, C_I4, C_I8, 0);
    Emit(IR_PUSHL, LongInt(Ty^[BaseOf(PT)]^.Modulus And $FFFFFFFF), LongInt(Ty^[BaseOf(PT)]^.Modulus Shr 32), 0);
    CallLibIR('Mod8', VK_I8);
    If VKOf(PT) = VK_I4 Then Emit(IR_CONV, C_I8, C_U4, 0);
    L.Ty := BaseOf(PT);
    GenAttr := True;
    Exit;
  End;
  If (A = 'OLD') Or (A = 'RESULT') Or (A = 'UPDATE') Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 'attribut ''' + DispOf(N^.N) + ''' non pris en charge');
    Exit;
  End;
  ErrorAt(N^.Ln, N^.Cl, 'attribut ''' + DispOf(N^.N) + ''' inconnu ou non pris en charge ici');
End;

{ ---------------- agregats ---------------- }

{ un choix statique de la liste contient-il X ? }
Function ChoiceHas(Ch : PNode; X : Int64) : Boolean;
Var V : TSVal; Lo, Hi : Int64; T : LongInt;
Begin
  ChoiceHas := True;
  While Ch <> Nil Do
  Begin
    If Ch^.K = NK_RANGE Then
    Begin
      If SInt(Ch^.A, Lo) And SInt(Ch^.B, Hi) And (X >= Lo) And (X <= Hi) Then Exit;
    End
    Else If Ch^.K <> NK_OTHERS Then
    Begin
      T := TypeOfName(Ch, True);
      If T <> 0 Then Begin If ScalarBounds(T, Lo, Hi) And (X >= Lo) And (X <= Hi) Then Exit; End
      Else If StaticEval(Ch, V) And (V.K = SV_INT) And (V.I = X) Then Exit;
    End;
    Ch := Ch^.Nx;
  End;
  ChoiceHas := False;
End;

Function HasOthers(Ch : PNode) : Boolean;
Begin
  HasOthers := False;
  While Ch <> Nil Do Begin If Ch^.K = NK_OTHERS Then HasOthers := True; Ch := Ch^.Nx; End;
End;

{ composant actif selon les valeurs statiques des discriminants }
Function CompActive(C : PComp; Var DV : Array Of Int64; Var DK : Array Of Boolean) : Boolean;
Var Idx : LongInt; X : Int64; W : PNode;
Begin
  CompActive := True;
  If (C^.VarNode = Nil) Or (C^.VarPart <= 0) Then Exit;
  Idx := C^.VarPart - 1;
  If (Idx > 7) Or Not DK[Idx] Then Exit;
  X := DV[Idx];
  If HasOthers(C^.VarNode^.L) Then
  Begin
    W := C^.VarList^.L;
    While W <> Nil Do
    Begin
      If (W <> C^.VarNode) And ChoiceHas(W^.L, X) Then Begin CompActive := False; Exit; End;
      W := W^.Nx;
    End;
    Exit;
  End;
  CompActive := ChoiceHas(C^.VarNode^.L, X);
End;

{ adresse (ou gras pour un tableau) sur la pile ; range la valeur V de type T }
Function AggInPlace(T : LongInt; V : PNode) : Boolean; Forward;

Procedure StoreTo(T : LongInt; V : PNode; Ln, Cl : LongInt);
Var S, M : LongInt;
Begin
  If V^.K = NK_BOX Then Begin Emit(IR_POP, 4 + 4 * Ord(IsArray(T)), 0, 0); Exit; End;
  If IsArray(T) Then
  Begin
    { grand tableau contraint := (others => statique) : rempli sur place }
    If AggInPlace(T, V) Then Exit;
    If (V^.K = NK_AGG) And Not Ty^[FullOf(T)]^.Constr And (NoEmit = 0) Then
    Begin
      M := LocalAlloc(8, 4);
      Emit(IR_DUP, 8, 0, 0);
      Emit(IR_STLOC, M, M_I8, 8);
      AggCtx := M + 4;
    End;
    S := Expr(V, T);
    AggCtx := 0;
    If S = 0 Then Exit;
    If Not Covers(T, S) Then ErrorAt(V^.Ln, V^.Cl, 'type incompatible : ' + TypeName(T) + ' attendu, ' + TypeName(S) + ' trouv' + #130);
    Emit(IR_PUSHI, Ty^[FullOf(T)]^.NDim, 0, 0);
    Emit(IR_PUSHI, ElemSize(T), 0, 0);
    CallLibIR('Arr_Copy', VK_NONE);
    Exit;
  End;
  If IsComposite(T) Then
  Begin
    S := Expr(V, T);
    If S = 0 Then Exit;
    If Not Covers(T, S) Then ErrorAt(V^.Ln, V^.Cl, 'type incompatible : ' + TypeName(T) + ' attendu, ' + TypeName(S) + ' trouv' + #130);
    If IsClass(T) Or IsClass(S) Or Not StaticSize(T) Then CallLibIR('Copy_Obj', VK_NONE)
    Else
    Begin
      Emit(IR_PUSHI, SizeOfT(T), 0, 0);
      Emit(IR_INTR, INX_MEMMOVE, 0, 0);
    End;
    Exit;
  End;
  S := Expr(V, T);
  If S = 0 Then Exit;
  If Not Covers(T, S) Then
  Begin
    ErrorAt(V^.Ln, V^.Cl, 'type incompatible : ' + TypeName(T) + ' attendu, ' + TypeName(S) + ' trouv' + #130);
    Exit;
  End;
  CheckRange(T, S);
  M := MemOf(T);
  Emit(IR_STIND, 0, M, MemSize(M, SizeOfT(T)));
End;

{ composant numero I d'un article }
Function CompAt(T, I : LongInt) : PComp;
Var C : PComp;
Begin
  C := Ty^[FullOf(T)]^.Comps;
  While (C <> Nil) And (I > 0) Do Begin C := C^.Next; Dec(I); End;
  CompAt := C;
End;

Function CompCount(T : LongInt) : LongInt;
Var C : PComp; N : LongInt;
Begin
  N := 0;
  If (T > 0) And (KindOf(T) = TK_RECORD) Then
  Begin
    C := Ty^[FullOf(T)]^.Comps;
    While C <> Nil Do Begin Inc(N); C := C^.Next; End;
  End;
  CompCount := N;
End;

{ agregat d'article }
Function GenRecAgg(N : PNode; T : LongInt) : LongInt;
Var RT, Tmp, AS_, NC, I, First, Pos, Sz, AncT : LongInt; C : PComp; A, Ch : PNode;
    Done : Array[0..255] Of Boolean; Val : Array[0..255] Of PNode;
    DV : Array[0..7] Of Int64; DK : Array[0..7] Of Boolean; V : TSVal; Found : Boolean;
    OthersN : PNode; L : TLoc;
Begin
  GenRecAgg := 0;
  RT := FullOf(SpecOfClass(T));
  NC := CompCount(RT);
  If NC > 256 Then Begin ErrorAt(N^.Ln, N^.Cl, 'article trop grand pour un agr' + #130 + 'gat'); Exit; End;
  For I := 0 To NC - 1 Do Begin Done[I] := False; Val[I] := Nil; End;
  For I := 0 To 7 Do DK[I] := False;
  First := 0;
  AncT := 0;
  If N^.A <> Nil Then
  Begin
    { agregat d'extension : ancetre }
    AncT := TypeOfName(N^.A, True);
    If AncT = 0 Then AncT := TryType(N^.A, 0);
    If (AncT = 0) Or Not IsTagged(AncT) Or Not DerivesFrom(RT, AncT) Then
    Begin
      ErrorAt(N^.Ln, N^.Cl, 'anc' + #136 + 'tre incorrect dans l''agr' + #130 + 'gat d''extension');
      Exit;
    End;
    First := CompCount(SpecOfClass(AncT));
    For I := 0 To First - 1 Do Done[I] := True;
  End;
  { associations }
  Pos := First;
  OthersN := Nil;
  A := N^.L;
  While A <> Nil Do
  Begin
    If A^.L = Nil Then
    Begin
      { positionnelle : composant actif suivant }
      While (Pos < NC) And (Done[Pos] Or Not CompActive(CompAt(RT, Pos), DV, DK)) Do Inc(Pos);
      If Pos >= NC Then Begin ErrorAt(A^.Ln, A^.Cl, 'trop de valeurs dans l''agr' + #130 + 'gat'); Exit; End;
      Val[Pos] := A^.A; Done[Pos] := True;
      C := CompAt(RT, Pos);
      If C^.IsDiscr And StaticEval(A^.A, V) And (V.K = SV_INT) And (Pos < 8) Then Begin DV[Pos] := V.I; DK[Pos] := True; End;
      Inc(Pos);
    End
    Else
    Begin
      Ch := A^.L;
      While Ch <> Nil Do
      Begin
        If Ch^.K = NK_OTHERS Then OthersN := A^.A
        Else If Ch^.K <> NK_ID Then ErrorAt(Ch^.Ln, Ch^.Cl, 'nom de composant attendu')
        Else
        Begin
          Found := False;
          For I := 0 To NC - 1 Do
            If CompAt(RT, I)^.Name = Ch^.N Then
            Begin
              If Done[I] And (I >= First) Then ErrorAt(Ch^.Ln, Ch^.Cl, 'composant ''' + DispOf(Ch^.N) + ''' donn' + #130 + ' deux fois');
              Val[I] := A^.A; Done[I] := True; Found := True;
              If CompAt(RT, I)^.IsDiscr And StaticEval(A^.A, V) And (V.K = SV_INT) And (I < 8) Then Begin DV[I] := V.I; DK[I] := True; End;
              Break;
            End;
          If Not Found Then ErrorAt(Ch^.Ln, Ch^.Cl, '''' + DispOf(Ch^.N) + ''' n''est pas un composant de ' + TypeName(RT));
        End;
        Ch := Ch^.Nx;
      End;
    End;
    A := A^.Nx;
  End;
  For I := First To NC - 1 Do
    If Not Done[I] And CompActive(CompAt(RT, I), DV, DK) Then
    Begin
      If OthersN <> Nil Then Begin Val[I] := OthersN; Done[I] := True; End
      Else If N^.Op <> 1 Then
      Begin
        ErrorAt(N^.Ln, N^.Cl, 'composant ''' + DispOf(CompAt(RT, I)^.Name) + ''' manquant dans l''agr' + #130 + 'gat');
        Exit;
      End;
    End;
  GenRecAgg := T;
  If KindOf(T) = TK_CLASS Then GenRecAgg := RT;
  { taille }
  Sz := Ty^[RT]^.Size;
  If Ty^[RT]^.DynSize Then
  Begin
    Sz := Ty^[RT]^.FixSize;
    For I := 0 To NC - 1 Do
    Begin
      C := CompAt(RT, I);
      If C^.Dep Then
      Begin
        If ((C^.DepLo = 0) Or DK[(C^.DepLo And $FFFF) - 1]) And ((C^.DepHi = 0) Or DK[(C^.DepHi And $FFFF) - 1]) Then
        Begin
          V.I := C^.DepLoV; If C^.DepLo <> 0 Then V.I := DV[(C^.DepLo And $FFFF) - 1];
          V.R := 0;
          If C^.DepHi <> 0 Then Sz := Sz + (DV[(C^.DepHi And $FFFF) - 1] - V.I + 1) * ElemSize(C^.Ty)
          Else Sz := Sz + (C^.DepHiV - V.I + 1) * ElemSize(C^.Ty);
        End
        Else Begin ErrorAt(N^.Ln, N^.Cl, 'agr' + #130 + 'gat : discriminants non statiques'); Exit; End;
      End;
    End;
    Sz := (Sz + 3) And Not 3;
  End;
  If NoEmit > 0 Then
  Begin
    For I := 0 To NC - 1 Do
      If Val[I] <> Nil Then
      Begin
        C := CompAt(RT, I);
        If Val[I]^.K <> NK_BOX Then TryType(Val[I], C^.Ty);
      End;
    If N^.A <> Nil Then If TypeOfName(N^.A, True) = 0 Then TryType(N^.A, AncT);
    Exit;
  End;
  Tmp := LocalAlloc(Sz, 4);
  AS_ := LocalAlloc(4, 4);
  Emit(IR_LDLOCA, Tmp, 0, 0);
  Emit(IR_STLOC, AS_, M_I4, 4);
  Emit(IR_LDLOC, AS_, M_I4, 4);
  Emit(IR_MEMZERO, Sz, 0, 0);
  If (N^.A <> Nil) And (TypeOfName(N^.A, True) = 0) Then
  Begin
    { copie de la partie ancetre }
    Emit(IR_LDLOC, AS_, M_I4, 4);
    If GenLoc(N^.A, AncT, L) Then
    Begin
      AddrLoc(L, N^.Ln, N^.Cl);
      Emit(IR_PUSHI, SizeOfT(SpecOfClass(AncT)), 0, 0);
      Emit(IR_INTR, INX_MEMMOVE, 0, 0);
    End;
  End
  Else If N^.A <> Nil Then
  Begin
    { ancetre donne par son type : valeurs par defaut }
    InitObj(SpecOfClass(AncT), AS_);
  End;
  If Ty^[RT]^.Tagged Then
  Begin
    Emit(IR_LDLOC, AS_, M_I4, 4);
    Emit(IR_PUSHDATA, DTOf(RT), 0, 0);
    Emit(IR_STIND, 0, M_I4, 4);
  End;
  For I := 0 To NC - 1 Do
    If Val[I] <> Nil Then
    Begin
      C := CompAt(RT, I);
      Emit(IR_LDLOC, AS_, M_I4, 4);
      If Val[I]^.K = NK_BOX Then
      Begin
        If C^.Def <> Nil Then Begin If C^.Ofs <> 0 Then Emit(IR_ADDI, C^.Ofs, 0, 0); StoreCompDef(C^.Ty, C, N^.Ln, N^.Cl); End
        Else Emit(IR_POP, 4, 0, 0);
        Continue;
      End;
      FillChar(L, SizeOf(L), 0);
      CompLoc(RT, C, L);
      If IsArray(C^.Ty) Then FatLoc(L);
      StoreTo(C^.Ty, Val[I], Val[I]^.Ln, Val[I]^.Cl);
    End
    Else If (I >= First) And CompActive(CompAt(RT, I), DV, DK) Then
    Begin
      C := CompAt(RT, I);
      If C^.Def <> Nil Then
      Begin
        Emit(IR_LDLOC, AS_, M_I4, 4);
        FillChar(L, SizeOf(L), 0);
        CompLoc(RT, C, L);
        If IsArray(C^.Ty) Then FatLoc(L);
        StoreCompDef(C^.Ty, C, N^.Ln, N^.Cl);
      End;
    End;
  Emit(IR_LDLOC, AS_, M_I4, 4);
End;

{ ---------------- agregats de tableaux ---------------- }

Var
  AggF : LongInt;       { case du gras de l'agregat en cours }
  AggES : LongInt;

{ range V dans l'element de deplacement lineaire Off }
Procedure AggStoreAt(ET : LongInt; Off : LongInt; V : PNode);
Begin
  Emit(IR_LDLOC, AggF, M_I4, 4);
  If Off <> 0 Then Emit(IR_ADDI, Off * AggES, 0, 0);
  If IsArray(ET) Then MakeFat(ET);
  StoreTo(ET, V, V^.Ln, V^.Cl);
End;

{ range V dans les elements de deplacement lineaire [Off, Off + Cnt[ (boucle) }
Procedure AggFill(ET : LongInt; Off, Cnt : LongInt; V : PNode; CntSlot : LongInt);
Var K, LTop, LEnd : LongInt;
Begin
  If (CntSlot = 0) And (Cnt <= 8) Then
  Begin
    For K := 0 To Cnt - 1 Do AggStoreAt(ET, Off + K, V);
    Exit;
  End;
  K := LocalAlloc(4, 4);
  Emit(IR_PUSHI, 0, 0, 0); Emit(IR_STLOC, K, M_I4, 4);
  LTop := NewLabel; LEnd := NewLabel;
  EmitLabel(LTop);
  Emit(IR_LDLOC, K, M_I4, 4);
  If CntSlot <> 0 Then Emit(IR_LDLOC, CntSlot, M_I4, 4) Else Emit(IR_PUSHI, Cnt, 0, 0);
  Emit4(IR_JCMP, LEnd, CC_GE, OK_I4, 0);
  Emit(IR_LDLOC, AggF, M_I4, 4);
  Emit(IR_LDLOC, K, M_I4, 4);
  If Off <> 0 Then Emit(IR_ADDI, Off, 0, 0);
  If AggES <> 1 Then Begin Emit(IR_PUSHI, AggES, 0, 0); Emit(IR_BIN, BO_MUL, OK_I4, 0); End;
  Emit(IR_BIN, BO_ADD, OK_I4, 0);
  If IsArray(ET) Then MakeFat(ET);
  StoreTo(ET, V, V^.Ln, V^.Cl);
  Emit(IR_LDLOC, K, M_I4, 4); Emit(IR_ADDI, 1, 0, 0); Emit(IR_STLOC, K, M_I4, 4);
  Emit(IR_JMP, LTop, 0, 0);
  EmitLabel(LEnd);
End;

{ produit des longueurs des dimensions D+1.. (statique) }
Function SubLen(AT, D : LongInt) : LongInt;
Var I, P : LongInt;
Begin
  P := 1;
  For I := D + 1 To Ty^[AT]^.NDim Do P := P * StaticLen(AT, I);
  SubLen := P;
End;

Function SubAgg(V : PNode) : PNode;
Begin
  While (V <> Nil) And (V^.K = NK_PAREN) Do V := V^.A;
  SubAgg := V;
End;

{ Corriger ADAC : affectation d'un agregat (others => valeur statique) a
  un grand tableau contraint (plus de 4 Ko) : les elements sont ecrits
  directement dans la cible, sans tableau temporaire dans le cadre (un
  tableau de 224 000 octets depassait la limite de 60 000 octets du cadre
  de MS-DOS et chargeait la pile ailleurs). Le gras de la cible est sur
  la pile. }
Function AggInPlaceOk(T : LongInt; V : PNode) : Boolean;
Var AT, ET : LongInt; VV : PNode; SV : TSVal;
Begin
  AggInPlaceOk := False;
  V := SubAgg(V);
  If (V = Nil) Or (V^.K <> NK_AGG) Or (V^.Op <> 0) Or (NoEmit > 0) Then Exit;
  AT := FullOf(T);
  If (AT <= 0) Or Not IsArray(AT) Or Not Ty^[AT]^.Constr Or Not StaticArr(AT) Or (Ty^[AT]^.Size <= 4096) Then Exit;
  If (V^.L = Nil) Or (V^.L^.Nx <> Nil) Or (V^.L^.L = Nil) Or (V^.L^.L^.K <> NK_OTHERS) Or
     (V^.L^.L^.Nx <> Nil) Then Exit;
  ET := Ty^[AT]^.Elem;
  If Not IsScalar(ET) Then Exit;
  VV := SubAgg(V^.L^.A);
  If (VV = Nil) Or (VV^.K = NK_AGG) Or Not StaticEval(VV, SV) Or (SV.K = SV_STR) Then Exit;
  If TryType(VV, ET) = 0 Then Exit;
  AggInPlaceOk := True;
End;

Function AggInPlace(T : LongInt; V : PNode) : Boolean;
Var AT, ET, OldF, OldES, Cnt, D : LongInt; X : Int64; VV : PNode;
Begin
  AggInPlace := False;
  If Not AggInPlaceOk(T, V) Then Exit;
  V := SubAgg(V);
  AT := FullOf(T);
  ET := Ty^[AT]^.Elem;
  VV := SubAgg(V^.L^.A);
  Cnt := 1;
  For D := 1 To Ty^[AT]^.NDim Do Cnt := Cnt * StaticLen(AT, D);
  AggInPlace := True;
  OldF := AggF; OldES := AggES;
  AggF := LocalAlloc(8, 4);
  AggES := SizeOfT(ET);
  Emit(IR_STLOC, AggF, M_I8, 8);
  If SInt(VV, X) And (X = 0) And (Cnt * AggES <= 65535) Then
  Begin
    Emit(IR_LDLOC, AggF, M_I4, 4);
    Emit(IR_MEMZERO, Cnt * AggES, 0, 0);
  End
  Else AggFill(ET, 0, Cnt, VV, 0);
  AggF := OldF; AggES := OldES;
End;

{ remplissage statique (bornes connues) de la dimension D, base lineaire Base }
Procedure AggDim(N : PNode; AT, D, Base : LongInt);
Var ET, Lo, Hi, Len, I, K, Pos : LongInt; A, Ch, V : PNode; Used : Array[0..1023] Of Boolean;
    X, Y : Int64; OthersN : PNode; SL : LongInt;
Begin
  ET := Ty^[AT]^.Elem;
  Lo := Ty^[AT]^.Bnd[D, 0].V; Hi := Ty^[AT]^.Bnd[D, 1].V;
  Len := Hi - Lo + 1; If Len < 0 Then Len := 0;
  SL := SubLen(AT, D);
  V := SubAgg(N);
  If (D < Ty^[AT]^.NDim) And ((V = Nil) Or (V^.K <> NK_AGG)) Then
  Begin
    If (V <> Nil) And (V^.K = NK_STR) Then ErrorAt(N^.Ln, N^.Cl, 'sous-agr' + #130 + 'gat cha' + #140 + 'ne non pris en charge')
    Else ErrorAt(N^.Ln, N^.Cl, 'sous-agr' + #130 + 'gat attendu');
    Exit;
  End;
  For I := 0 To 1023 Do Used[I] := False;
  Pos := 0; OthersN := Nil;
  A := V^.L;
  While A <> Nil Do
  Begin
    If A^.L = Nil Then
    Begin
      If Pos >= Len Then Begin ErrorAt(A^.Ln, A^.Cl, 'trop de valeurs dans l''agr' + #130 + 'gat'); Exit; End;
      If D < Ty^[AT]^.NDim Then AggDim(A^.A, AT, D + 1, (Base + Pos) * StaticLen(AT, D + 1))
      Else AggStoreAt(ET, Base + Pos, A^.A);
      If Pos < 1024 Then Used[Pos] := True;
      Inc(Pos);
    End
    Else
    Begin
      Ch := A^.L;
      While Ch <> Nil Do
      Begin
        If Ch^.K = NK_OTHERS Then OthersN := A^.A
        Else
        Begin
          If Ch^.K = NK_RANGE Then
          Begin
            If Not (SInt(Ch^.A, X) And SInt(Ch^.B, Y)) Then Begin ErrorAt(Ch^.Ln, Ch^.Cl, 'choix statique attendu'); Exit; End;
          End
          Else If TypeOfName(Ch, True) <> 0 Then
          Begin
            If Not ScalarBounds(TypeOfName(Ch, True), X, Y) Then Begin ErrorAt(Ch^.Ln, Ch^.Cl, 'choix statique attendu'); Exit; End;
          End
          Else
          Begin
            If Not SInt(Ch, X) Then Begin ErrorAt(Ch^.Ln, Ch^.Cl, 'choix statique attendu'); Exit; End;
            Y := X;
          End;
          If (X < Lo) Or (Y > Hi) Then Begin ErrorAt(Ch^.Ln, Ch^.Cl, 'choix hors des bornes du tableau'); Exit; End;
          If D < Ty^[AT]^.NDim Then
          Begin
            For K := X To Y Do
            Begin
              AggDim(A^.A, AT, D + 1, (Base + K - Lo) * StaticLen(AT, D + 1));
              If K - Lo < 1024 Then Used[K - Lo] := True;
            End;
          End
          Else
          Begin
            AggFill(ET, Base + X - Lo, Y - X + 1, A^.A, 0);
            For K := X To Y Do If K - Lo < 1024 Then Used[K - Lo] := True;
          End;
        End;
        Ch := Ch^.Nx;
      End;
    End;
    A := A^.Nx;
  End;
  If OthersN <> Nil Then
  Begin
    I := 0;
    While I < Len Do
    Begin
      If (I < 1024) And Used[I] Then Begin Inc(I); Continue; End;
      K := I;
      While (K < Len) And Not ((K < 1024) And Used[K]) Do Inc(K);
      If D < Ty^[AT]^.NDim Then
      Begin
        While I < K Do Begin AggDim(OthersN, AT, D + 1, (Base + I) * StaticLen(AT, D + 1)); Inc(I); End;
      End
      Else AggFill(ET, Base + I, K - I, OthersN, 0);
      I := K;
    End;
  End
  Else
    For I := 0 To Len - 1 Do
      If (I < 1024) And Not Used[I] Then
      Begin
        ErrorAt(N^.Ln, N^.Cl, 'agr' + #130 + 'gat incomplet');
        Exit;
      End;
  If SL = 0 Then ;
End;

Function GenArrAgg(N : PNode; T : LongInt) : LongInt;
Var AT, CT, ET, Len, Pos, I, OldF, OldES, Tmp, Cnt : LongInt; A, Ch : PNode; X, Y, MinV, MaxV : Int64;
    HasOthers, Named : Boolean; IT : LongInt;
Begin
  GenArrAgg := 0;
  AT := FullOf(T);
  ET := Ty^[AT]^.Elem;
  { contrainte de l'agregat }
  CT := AT;
  HasOthers := False; Named := False; Pos := 0;
  MinV := High(LongInt); MaxV := Low(LongInt);
  A := N^.L;
  While A <> Nil Do
  Begin
    If A^.L = Nil Then Inc(Pos)
    Else
    Begin
      Ch := A^.L;
      While Ch <> Nil Do
      Begin
        If Ch^.K = NK_OTHERS Then HasOthers := True
        Else
        Begin
          Named := True;
          If Ch^.K = NK_RANGE Then Begin If SInt(Ch^.A, X) And SInt(Ch^.B, Y) Then Begin If X < MinV Then MinV := X; If Y > MaxV Then MaxV := Y; End; End
          Else If TypeOfName(Ch, True) <> 0 Then Begin If ScalarBounds(TypeOfName(Ch, True), X, Y) Then Begin If X < MinV Then MinV := X; If Y > MaxV Then MaxV := Y; End; End
          Else If SInt(Ch, X) Then Begin If X < MinV Then MinV := X; If X > MaxV Then MaxV := X; End;
        End;
        Ch := Ch^.Nx;
      End;
    End;
    A := A^.Nx;
  End;
  If Not Ty^[AT]^.Constr And HasOthers And (AggCtx <> 0) Then
  Begin
    { bornes prises de la cible de l'affectation }
    GenArrAgg := AT;
    If NoEmit > 0 Then Exit;
    If Named Or (Pos > 0) Then
    Begin
      ErrorAt(N^.Ln, N^.Cl, 'agr' + #130 + 'gat ' + #133 + ' bornes dynamiques : seul others est pris en charge');
      Exit;
    End;
    OldF := AggF; OldES := AggES;
    AggF := LocalAlloc(8, 4);
    AggES := SizeOfT(ET);
    Emit(IR_LDLOC, AggCtx, M_I4, 4);
    AggCtx := 0;
    Emit(IR_PUSHI, Ty^[AT]^.NDim, 0, 0);
    Emit(IR_PUSHI, AggES, 0, 0);
    CallLibIR('Agg_Alloc', VK_I8);
    G.SSUsed := True;
    Emit(IR_STLOC, AggF, M_I8, 8);
    Cnt := LocalAlloc(4, 4);
    Emit(IR_LDLOC, AggF + 4, M_I4, 4);
    Emit(IR_PUSHI, Ty^[AT]^.NDim, 0, 0);
    CallLibIR('Elem_Count', VK_I4);
    Emit(IR_STLOC, Cnt, M_I4, 4);
    AggFill(ET, 0, 0, N^.L^.A, Cnt);
    Emit(IR_LDLOC, AggF, M_I8, 8);
    AggF := OldF; AggES := OldES;
    Exit;
  End;
  If Not Ty^[AT]^.Constr Then
  Begin
    If HasOthers Then Begin ErrorAt(N^.Ln, N^.Cl, 'others interdit : le type du tableau n''est pas contraint'); Exit; End;
    If Ty^[AT]^.NDim > 1 Then Begin ErrorAt(N^.Ln, N^.Cl, 'agr' + #130 + 'gat multidimensionnel : type contraint attendu'); Exit; End;
    IT := FullOf(Ty^[AT]^.Idx[1]);
    CT := TypeCopy(AT);
    Ty^[CT]^.Base := BaseOf(AT);
    Ty^[CT]^.Constr := True;
    Ty^[CT]^.Name := 0;
    Ty^[CT]^.Bnd[1, 0].St := True; Ty^[CT]^.Bnd[1, 1].St := True;
    If Named Then
    Begin
      If Pos > 0 Then Begin ErrorAt(N^.Ln, N^.Cl, 'agr' + #130 + 'gat : associations nomm' + #130 + 'es et positionnelles m' + #130 + 'lang' + #130 + 'es'); Exit; End;
      Ty^[CT]^.Bnd[1, 0].V := MinV; Ty^[CT]^.Bnd[1, 1].V := MaxV;
    End
    Else
    Begin
      Ty^[CT]^.Bnd[1, 0].V := Ty^[IT]^.Lo.V;
      Ty^[CT]^.Bnd[1, 1].V := Ty^[IT]^.Lo.V + Pos - 1;
    End;
    Ty^[CT]^.Size := StaticLen(CT, 1) * SizeOfT(ET);
    Ty^[CT]^.BndData := -1;
  End;
  GenArrAgg := CT;
  If NoEmit > 0 Then
  Begin
    A := N^.L;
    While A <> Nil Do
    Begin
      If Ty^[AT]^.NDim = 1 Then TryType(A^.A, ET);
      A := A^.Nx;
    End;
    Exit;
  End;
  OldF := AggF; OldES := AggES;
  AggF := LocalAlloc(8, 4);
  AggES := SizeOfT(ET);
  If StaticArr(CT) Then
  Begin
    Len := Ty^[CT]^.Size;
    If Len < AggES Then Len := AggES;
    Tmp := LocalAlloc(Len, 4);
    PushBounds(CT);
    Emit(IR_LDLOCA, Tmp, 0, 0);
    Emit(IR_STLOC, AggF, M_I8, 8);
    Emit(IR_LDLOC, AggF, M_I4, 4);
    Emit(IR_MEMZERO, Len, 0, 0);
    AggDim(N, CT, 1, 0);
  End
  Else
  Begin
    { bornes dynamiques : seul others (ou des valeurs positionnelles) }
    PushBounds(CT);
    Emit(IR_PUSHI, Ty^[CT]^.NDim, 0, 0);
    Emit(IR_PUSHI, AggES, 0, 0);
    CallLibIR('Agg_Alloc', VK_I8);
    G.SSUsed := True;
    Emit(IR_STLOC, AggF, M_I8, 8);
    If Named Or (Pos > 0) And HasOthers Then
    Begin
      ErrorAt(N^.Ln, N^.Cl, 'agr' + #130 + 'gat ' + #133 + ' bornes dynamiques : seul others est pris en charge');
    End
    Else If HasOthers Then
    Begin
      Cnt := LocalAlloc(4, 4);
      Emit(IR_LDLOC, AggF + 4, M_I4, 4);
      Emit(IR_PUSHI, Ty^[CT]^.NDim, 0, 0);
      CallLibIR('Elem_Count', VK_I4);
      Emit(IR_STLOC, Cnt, M_I4, 4);
      AggFill(ET, 0, 0, N^.L^.A, Cnt);
    End
    Else
    Begin
      Emit(IR_LDLOC, AggF + 4, M_I4, 4);
      Emit(IR_PUSHI, Ty^[CT]^.NDim, 0, 0);
      CallLibIR('Elem_Count', VK_I4);
      Emit(IR_PUSHI, Pos, 0, 0);
      CallLibIR('Check_Len', VK_NONE);
      A := N^.L; I := 0;
      While A <> Nil Do Begin AggStoreAt(ET, I, A^.A); Inc(I); A := A^.Nx; End;
    End;
  End;
  Emit(IR_LDLOC, AggF, M_I8, 8);
  AggF := OldF; AggES := OldES;
End;

Function GenAgg(N : PNode; Exp : LongInt) : LongInt;
Begin
  GenAgg := 0;
  If (Exp = 0) Or Not (KindOf(Exp) In [TK_ARRAY, TK_RECORD, TK_CLASS]) Then
  Begin
    If Exp = 0 Then
    Begin
      GenAgg := TAggT;
      If NoEmit = 0 Then ErrorAt(N^.Ln, N^.Cl, 'type de l''agr' + #130 + 'gat inconnu (utiliser T''(...))');
      Exit;
    End;
    ErrorAt(N^.Ln, N^.Cl, 'agr' + #130 + 'gat inattendu : ' + TypeName(Exp) + ' attendu');
    Exit;
  End;
  If KindOf(Exp) = TK_ARRAY Then GenAgg := GenArrAgg(N, Exp)
  Else GenAgg := GenRecAgg(N, Exp);
End;

{ ---------------- allocateurs ---------------- }

Function GenAlloc(N : PNode; Exp : LongInt) : LongInt;
Var DT, T, QT, Tmp, S : LongInt; Q, SI : PNode; L : TLoc;
Begin
  GenAlloc := 0;
  If (Exp = 0) Or (KindOf(Exp) <> TK_ACCESS) Then
  Begin
    If NoEmit = 0 Then ErrorAt(N^.Ln, N^.Cl, 'allocateur : type d''acc' + #138 + 's attendu');
    Exit;
  End;
  DT := Ty^[FullOf(Exp)]^.Desig;
  GenAlloc := Exp;
  If N^.Op = 1 Then
  Begin
    Q := N^.A;
    QT := TypeOfName(Q^.A, False);
    If QT = 0 Then Exit;
    If Not Covers(DT, QT) And Not Covers(QT, DT) Then ErrorAt(N^.Ln, N^.Cl, 'type de l''allocateur incompatible');
    If IsArray(QT) Then
    Begin
      If StaticArr(DT) And (SizeOfT(DT) = SizeOfT(QT)) And AggInPlaceOk(QT, Q^.B) Then
      Begin
        { Corriger ADAC : new T'(others => statique) d'un grand tableau :
          rempli directement dans le tas, sans copie temporaire dans le
          cadre (224 000 octets debordaient la pile de 256 Ko d'un PE
          dans OS2-Zero) }
        Emit(IR_PUSHI, SizeOfT(DT), 0, 0);
        Emit(IR_INTR, INX_ALLOC, 0, 0);
        Tmp := LocalAlloc(4, 4);
        Emit(IR_STLOC, Tmp, M_I4, 4);
        Emit(IR_LDLOC, Tmp, M_I4, 4);
        MakeFat(QT);
        AggInPlace(QT, Q^.B);
        Emit(IR_LDLOC, Tmp, M_I4, 4);
        Exit;
      End;
      If Not GenLoc(Q, QT, L) Then Exit;
      FatLoc(L);
      If StaticArr(DT) Then
      Begin
        ArrConv(L.Ty, DT, N^.Ln, N^.Cl);
        Emit(IR_SWAP, 0, 0, 0); Emit(IR_POP, 4, 0, 0);
        Emit(IR_PUSHI, SizeOfT(DT), 0, 0);
        CallLibIR('Heap_Copy', VK_I4);
      End
      Else
      Begin
        Emit(IR_PUSHI, Ty^[FullOf(QT)]^.NDim, 0, 0);
        Emit(IR_PUSHI, ElemSize(QT), 0, 0);
        CallLibIR('Alloc_Arr', VK_I4);
      End;
      Exit;
    End;
    If IsComposite(QT) Then
    Begin
      If Not GenLoc(Q, QT, L) Then Exit;
      AddrLoc(L, N^.Ln, N^.Cl);
      If IsClass(QT) Or Not StaticSize(QT) Then CallLibIR('Heap_Copy_Obj', VK_I4)
      Else
      Begin
        Emit(IR_PUSHI, SizeOfT(QT), 0, 0);
        CallLibIR('Heap_Copy', VK_I4);
      End;
      Exit;
    End;
    Emit(IR_PUSHI, (SizeOfT(QT) + 3) And Not 3, 0, 0);
    Emit(IR_INTR, INX_ALLOC, 0, 0);
    Tmp := LocalAlloc(4, 4);
    Emit(IR_STLOC, Tmp, M_I4, 4);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    StoreTo(QT, Q^.B, N^.Ln, N^.Cl);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
    Exit;
  End;
  { new T [contrainte] }
  If N^.A^.K = NK_SUBIND Then SI := N^.A
  Else
  Begin
    If N^.C = Nil Then
    Begin
      SI := NewNode(NK_SUBIND, N^.Ln, N^.Cl);
      SI^.A := N^.A;
      N^.C := SI;
    End;
    SI := N^.C;
  End;
  T := SubtypeInd(SI);
  If T = 0 Then Exit;
  If NoEmit > 0 Then Exit;
  If IsArray(T) Then
  Begin
    If Not Ty^[FullOf(T)]^.Constr Then Begin ErrorAt(N^.Ln, N^.Cl, 'allocateur : contrainte d''indices attendue'); Exit; End;
    If StaticArr(DT) Then
    Begin
      Emit(IR_PUSHI, SizeOfT(T), 0, 0);
      Emit(IR_INTR, INX_ALLOC, 0, 0);
    End
    Else
    Begin
      PushBounds(T);
      Emit(IR_PUSHI, Ty^[FullOf(T)]^.NDim, 0, 0);
      Emit(IR_PUSHI, ElemSize(T), 0, 0);
      CallLibIR('Alloc_Bnd', VK_I4);
    End;
    Exit;
  End;
  If Not StaticSize(T) Then Begin ErrorAt(N^.Ln, N^.Cl, 'allocateur d''un objet de taille dynamique non pris en charge'); Exit; End;
  S := (SizeOfT(T) + 3) And Not 3;
  If S = 0 Then S := 4;
  Emit(IR_PUSHI, S, 0, 0);
  Emit(IR_INTR, INX_ALLOC, 0, 0);
  Tmp := LocalAlloc(4, 4);
  Emit(IR_STLOC, Tmp, M_I4, 4);
  InitObj(T, Tmp);
  Emit(IR_LDLOC, Tmp, M_I4, 4);
End;

{ ---------------- operations predefinies appelees comme sous-programmes ---------------- }

Function GenPredefCall(E : PEnt; Var M : TArgMap; Ln, Cl : LongInt) : LongInt;
Var S : PSubInfo; Op, T : LongInt;
Begin
  S := E^.Sub;
  Op := S^.PredefOp;
  T := S^.P^[0].Ty;
  GenPredefCall := S^.RetTy;
  If Op = OP_CAT Then
  Begin
    CatOperand(M.A[0], S^.RetTy); CatOperand(M.A[1], S^.RetTy);
    Emit(IR_PUSHI, ElemSize(S^.RetTy), 0, 0);
    Emit(IR_PUSHI, LongInt(Ty^[FullOf(Ty^[FullOf(S^.RetTy)]^.Idx[1])]^.Lo.V), 0, 0);
    CallLibIR('Concat', VK_I8);
    G.SSUsed := True;
    Exit;
  End;
  Expr(M.A[0], T);
  If S^.NP > 1 Then Expr(M.A[1], S^.P^[1].Ty);
  If IsCompare(Op) Then EmitCompare(Op, T)
  Else If Op = OP_NEG Then Emit(IR_UN, UO_NEG, OKOf(T), Ord(Not NoChecks))
  Else If Op = OP_NOT Then Emit(IR_BOOLNOT, 0, 0, 0)
  Else If Op = OP_ABS Then Begin If IsReal(T) Then Emit(IR_INTR, INX_FABS, 0, 0) Else If VKOf(T) = VK_I8 Then CallLibIR('Abs8', VK_I8) Else CallLibIR('Abs4', VK_I4); End
  Else If Op = OP_PLUS Then
  Else If Op = OP_POW Then Begin If IsReal(T) Then CallLibIR('Pow_F', VK_R8) Else If VKOf(T) = VK_I8 Then CallLibIR('Pow_8', VK_I8) Else CallLibIR('Pow_4', VK_I4); End
  Else EmitArith(Op, T);
End;

{ ---------------- intrinseques ---------------- }

Const
  FI_FATDATA = 1001; FI_FATBND = 1002; FI_MAKEFAT = 1003; FI_SHL = 1004; FI_SHR = 1005;
  FI_SAR = 1006; FI_UNCHK = 1009; FI_FREE = 1010; FI_SSPTR = 1011; FI_CURLINE = 1012;
  FI_NOP = 1013; FI_TARGET = 1014; FI_ROL = 1015; FI_ROR = 1016; FI_TRUNC8 = 1017;

Function FrontIntrinsic(Const S : String) : LongInt;
Var U : String;
Begin
  U := UpStr(S);
  FrontIntrinsic := 0;
  If U = 'FAT_DATA' Then FrontIntrinsic := FI_FATDATA
  Else If U = 'FAT_BOUNDS' Then FrontIntrinsic := FI_FATBND
  Else If U = 'MAKE_FAT' Then FrontIntrinsic := FI_MAKEFAT
  Else If U = 'SHIFT_LEFT' Then FrontIntrinsic := FI_SHL
  Else If U = 'SHIFT_RIGHT' Then FrontIntrinsic := FI_SHR
  Else If U = 'SHIFT_RIGHT_ARITHMETIC' Then FrontIntrinsic := FI_SAR
  Else If U = 'ROTATE_LEFT' Then FrontIntrinsic := FI_ROL
  Else If U = 'ROTATE_RIGHT' Then FrontIntrinsic := FI_ROR
  Else If U = 'UNCHECKED_CONVERSION' Then FrontIntrinsic := FI_UNCHK
  Else If U = 'UNCHECKED_DEALLOCATION' Then FrontIntrinsic := FI_FREE
  Else If U = 'TARGET' Then FrontIntrinsic := FI_TARGET
  Else If U = 'NOP' Then FrontIntrinsic := FI_NOP
  Else If U = 'TRUNC_I8' Then FrontIntrinsic := FI_TRUNC8
  Else FrontIntrinsic := IntrinsicByName(U);
End;

Function GenIntrinsic(E : PEnt; Var M : TArgMap; Ln, Cl : LongInt) : LongInt;
Var S : PSubInfo; I, T, RT, Bits, Tmp : LongInt; Mask : Int64;
Begin
  S := E^.Sub;
  GenIntrinsic := 0;
  If S^.Intr = FI_TARGET Then
  Begin
    Emit(IR_PUSHI, Opt.Platform, 0, 0);
    Exit;
  End;
  For I := 0 To S^.NP - 1 Do Begin PushDefReg := E^.Region; PushArg(S^.P^[I], M.A[I], Ln, Cl); End;
  If NoEmit > 0 Then Exit;
  RT := S^.RetTy;
  Case S^.Intr Of
    FI_FATDATA : Begin Emit(IR_SWAP, 0, 0, 0); Emit(IR_POP, 4, 0, 0); End;
    FI_FATBND : Emit(IR_POP, 4, 0, 0);
    FI_MAKEFAT : Emit(IR_SWAP, 0, 0, 0);
    FI_NOP : ;
    FI_SHL, FI_SHR, FI_SAR, FI_ROL, FI_ROR :
      Begin
        T := S^.P^[0].Ty;
        Bits := SizeOfT(T) * 8;
        If (S^.Intr = FI_ROL) Or (S^.Intr = FI_ROR) Then
        Begin
          Emit(IR_PUSHI, Bits, 0, 0);
          If Bits = 64 Then
          Begin
            If S^.Intr = FI_ROL Then CallLibIR('Rol_64', VK_I8) Else CallLibIR('Ror_64', VK_I8);
          End
          Else If S^.Intr = FI_ROL Then CallLibIR('Rol_32', VK_I4) Else CallLibIR('Ror_32', VK_I4);
          Exit;
        End;
        If Bits = 64 Then
        Begin
          If S^.Intr = FI_SHL Then Emit(IR_BIN, BO_SHL, OK_U8, 0)
          Else If S^.Intr = FI_SHR Then Emit(IR_BIN, BO_SHR, OK_U8, 0)
          Else Emit(IR_BIN, BO_SHR, OK_I8, 0);
          Exit;
        End;
        If S^.Intr = FI_SAR Then
        Begin
          { extension du signe pour 8 et 16 bits }
          Tmp := LocalAlloc(4, 4);
          Emit(IR_STLOC, Tmp, M_I4, 4);
          If Bits = 8 Then Emit(IR_CONV, C_I4, C_I1, 0) Else If Bits = 16 Then Emit(IR_CONV, C_I4, C_I2, 0);
          Emit(IR_LDLOC, Tmp, M_I4, 4);
          Emit(IR_BIN, BO_SHR, OK_I4, 0);
        End
        Else If S^.Intr = FI_SHL Then Emit(IR_BIN, BO_SHL, OK_U4, 0)
        Else Emit(IR_BIN, BO_SHR, OK_U4, 0);
        If Bits < 32 Then
        Begin
          Mask := (Int64(1) Shl Bits) - 1;
          Emit(IR_PUSHI, LongInt(Mask), 0, 0);
          Emit(IR_BIN, BO_AND, OK_U4, 0);
        End;
      End;
    FI_UNCHK :
      Begin
        T := S^.P^[0].Ty;
        If IsComposite(T) And Not IsComposite(RT) Then
        Begin
          If IsArray(T) Then Begin Emit(IR_SWAP, 0, 0, 0); Emit(IR_POP, 4, 0, 0); End;
          Emit(IR_LDIND, 0, MemOf(RT), MemSize(MemOf(RT), SizeOfT(RT)));
        End
        Else If Not IsComposite(T) And IsComposite(RT) Then
        Begin
          Tmp := LocalAlloc(8, 4);
          Emit(IR_STLOC, Tmp, VKMem(T), VSizeOf(T));
          Emit(IR_LDLOCA, Tmp, 0, 0);
          If IsArray(RT) Then MakeFat(RT);
        End
        Else If (MemOf(T) = M_R4) And (VSizeOf(RT) = 4) Then
        Begin
          Tmp := LocalAlloc(8, 4);
          Emit(IR_STLOC, Tmp, M_R4, 4);
          Emit(IR_LDLOC, Tmp, M_I4, 4);
        End
        Else If (MemOf(RT) = M_R4) And (VSizeOf(T) = 4) Then
        Begin
          Tmp := LocalAlloc(8, 4);
          Emit(IR_STLOC, Tmp, M_I4, 4);
          Emit(IR_LDLOC, Tmp, M_R4, 4);
        End
        Else If (MemOf(T) = M_R8) And (VSizeOf(RT) = 8) And Not IsReal(RT) Then
        Begin
          Tmp := LocalAlloc(8, 4);
          Emit(IR_STLOC, Tmp, M_R8, 8);
          Emit(IR_LDLOC, Tmp, M_I8, 8);
        End
        Else If (MemOf(RT) = M_R8) And (VSizeOf(T) = 8) And Not IsReal(T) Then
        Begin
          Tmp := LocalAlloc(8, 4);
          Emit(IR_STLOC, Tmp, M_I8, 8);
          Emit(IR_LDLOC, Tmp, M_R8, 8);
        End
        Else If (VSizeOf(T) = 4) And (VSizeOf(RT) = 8) Then Emit(IR_CONV, C_U4, C_U8, 0)
        Else If (VSizeOf(T) = 8) And (VSizeOf(RT) = 4) Then Emit(IR_CONV, C_U8, C_U4, 0);
      End;
    FI_TRUNC8 : Emit(IR_CONV, C_R8, C_I8, 1);
    FI_FREE :
      Begin
        Emit(IR_PUSHI, 0, 0, 0);
        Emit(IR_STIND, 0, M_I4, 4);
      End;
  Else
    Emit(IR_INTR, S^.Intr, 0, 0);
  End;
  GenIntrinsic := RT;
End;

{ ---------------- expression quantifiee ---------------- }

Function GenQuant(N : PNode; Exp : LongInt) : LongInt; Forward;

{ ---------------- expression : point d'entree ---------------- }

Function Expr(N : PNode; Exp : LongInt) : LongInt;
Var L : TLoc; T, P : LongInt; V : TSVal;
Begin
  Expr := 0;
  If N = Nil Then Exit;
  If Exp = TVoid Then Exp := 0;
  Case N^.K Of
    NK_INT :
      Begin
        If NoEmit = 0 Then
        Begin
          If (Exp <> 0) And IsReal(Exp) Then PushR8Const(N^.IV)
          Else If (Exp <> 0) And IsNumeric(Exp) Then PushInt(N^.IV, Exp)
          Else PushInt(N^.IV, TUInt);
        End;
        Expr := TUInt;
      End;
    NK_REAL :
      Begin
        If NoEmit = 0 Then PushR8Const(N^.FV);
        Expr := TUReal;
      End;
    NK_CHAR :
      Begin
        If (Exp <> 0) And (KindOf(Exp) = TK_ENUM) Then
        Begin
          P := CharLitPos(Exp, N^.IV);
          If P >= 0 Then
          Begin
            If NoEmit = 0 Then PushInt(P, Exp);
            Expr := BaseOf(Exp);
            Exit;
          End;
        End;
        If NoEmit = 0 Then PushInt(N^.IV, TChar);
        Expr := TChar;
      End;
    NK_STR :
      Begin
        If (Exp <> 0) And IsArray(Exp) And (Ty^[FullOf(Exp)]^.NDim = 1) And (KindOf(Ty^[FullOf(Exp)]^.Elem) = TK_ENUM) Then
        Begin
          If GenStrLit(N^.N, Exp, N^.Ln, N^.Cl) Then
          Begin
            If StaticArr(Exp) And (StaticLen(Exp, 1) = SLitLen^[N^.N]) Then Expr := Exp
            Else Expr := UViewOf(Exp);
          End;
          Exit;
        End;
        GenStrLit(N^.N, TString, N^.Ln, N^.Cl);
        Expr := TStrLit;
      End;
    NK_NULL :
      Begin
        If NoEmit = 0 Then
        Begin
          If KindOf(Exp) = TK_ACCSUB Then Emit(IR_PUSHL, 0, 0, 0) Else Emit(IR_PUSHI, 0, 0, 0);
        End;
        Expr := TNullT;
      End;
    NK_ID, NK_SEL, NK_APPLY, NK_DEREF, NK_ATTR, NK_QUAL, NK_TARGET :
      Begin
        If (N^.K = NK_ATTR) And (Exp <> 0) And IsScalar(Exp) And StaticEval(N, V) And (V.K <> SV_STR) Then
        Begin
          PushStatic(V, Exp);
          Expr := StaticType(V);
          If (V.T <> 0) And IsScalar(V.T) Then Expr := V.T;
          Exit;
        End;
        If Not GenLoc(N, Exp, L) Then Exit;
        LoadLoc(L);
        Expr := L.Ty;
      End;
    NK_PAREN : Expr := Expr(N^.A, Exp);
    NK_BIN : Expr := GenBinary(N, Exp);
    NK_UN : Expr := GenUnary(N, Exp);
    NK_MEMB : Expr := GenMembership(N, Exp);
    NK_AGG : Expr := GenAgg(N, Exp);
    NK_ALLOC : Expr := GenAlloc(N, Exp);
    NK_IFX : Expr := GenIfExpr(N, Exp);
    NK_CASEX : Expr := GenCaseExpr(N, Exp);
    NK_QUANT : Expr := GenQuant(N, Exp);
    NK_RAISEX :
      Begin
        GenRaise(N^.A, N^.B, N^.Ln, N^.Cl);
        T := Exp;
        If T = 0 Then T := TBool;
        If NoEmit = 0 Then
        Begin
          If IsArray(T) Or (VKOf(T) <> VK_I4) Then Emit(IR_PUSHL, 0, 0, 0) Else Emit(IR_PUSHI, 0, 0, 0);
        End;
        Expr := T;
      End;
    NK_RANGE, NK_SUBIND : ErrorAt(N^.Ln, N^.Cl, 'intervalle inattendu dans une expression');
    NK_OTHERS, NK_BOX : ErrorAt(N^.Ln, N^.Cl, 'others ou <> inattendu');
  Else
    ErrorAt(N^.Ln, N^.Cl, 'expression attendue');
  End;
End;

{ ==================================================================== }
{ Partie 9 - Instructions                                              }
{ ==================================================================== }
{ Chaque instruction simple qui utilise la pile secondaire (resultat  }
{ composite d'une fonction, concatenation...) est entouree d'une      }
{ sauvegarde et d'une restauration du sommet de cette pile : la       }
{ sauvegarde est inseree apres coup au debut de l'instruction.        }
{ Les gestionnaires d'exceptions d'un bloc ou d'un corps sont des     }
{ enregistrements de 16 octets dans le cadre (IR_TRYENTER) ; un exit, }
{ un return ou un goto qui sort de la zone protegee retire d'abord    }
{ l'enregistrement le plus exterieur quitte (IR_TRYLEAVE).            }
{ ==================================================================== }

Procedure GenStmts(L : PNode); Forward;
Procedure GenDecls(L : PNode); Forward;
Procedure FinishDecls(R : PRegion); Forward;
Procedure GenReturnExit; Forward;

Var
  LabelTab : Array[0..255] Of Record Name, Lab, TryN, Level : LongInt; End;
  LabelN : LongInt;

{ condition booleenne avec liberation de la pile secondaire ; saut si faux (JF) ou vrai }
Procedure CondJump(C : PNode; Lab : LongInt; IfTrue : Boolean);
Var P0, Slot, T, Tmp : LongInt; Old : Boolean;
Begin
  P0 := IRCnt;
  Old := G.SSUsed; G.SSUsed := False;
  T := Expr(C, TBool);
  If (T <> 0) And Not IsBoolType(T) Then ErrorAt(C^.Ln, C^.Cl, 'condition bool' + #130 + 'enne attendue');
  If G.SSUsed And (NoEmit = 0) Then
  Begin
    Slot := LocalAlloc(4, 4);
    Tmp := LocalAlloc(4, 4);
    IRInsert(P0, IR_STLOC, Slot, M_I4, 4);
    IRInsert(P0, IR_LDBSS, SSPtrOfs, M_I4, 4);
    Emit(IR_STLOC, Tmp, M_I4, 4);
    SSMarkRestore(Slot);
    Emit(IR_LDLOC, Tmp, M_I4, 4);
  End;
  G.SSUsed := Old;
  If IfTrue Then Emit(IR_JT, Lab, 0, 0) Else Emit(IR_JF, Lab, 0, 0);
End;

{ sortie des zones protegees jusqu'au niveau N }
Procedure LeaveTries(N : LongInt);
Begin
  If G.TryN > N Then Emit(IR_TRYLEAVE, G.Try[N + 1], 0, 0);
End;

{ ---------------- affectation ---------------- }

Function HasTarget(N : PNode) : Boolean; Register;
Begin
  HasTarget := False;
  If N = Nil Then Exit;
  If N^.K = NK_TARGET Then Begin HasTarget := True; Exit; End;
  If HasTarget(N^.A) Or HasTarget(N^.B) Or HasTarget(N^.C) Then Begin HasTarget := True; Exit; End;
  N := N^.L;
  While N <> Nil Do
  Begin
    If HasTarget(N) Then Begin HasTarget := True; Exit; End;
    N := N^.Nx;
  End;
End;

Procedure GenAssign(S : PNode);
Var T, VT, M, Tmp : LongInt; L : TLoc; OldT : TLoc; OldOk, UseT : Boolean;
Begin
  T := TryType(S^.A, 0);
  If T = 0 Then Begin GenLoc(S^.A, 0, L); Exit; End;
  If Not GenLoc(S^.A, T, L) Then Exit;
  If (L.K = LK_VAL) Or Not L.IsVar And (L.Ent <> Nil) Then
  Begin
    If L.Ent <> Nil Then ErrorAt(S^.Ln, S^.Cl, '''' + DispOf(L.Ent^.Name) + ''' ne peut ' + #136 + 'tre modifi' + #130)
    Else If L.K = LK_VAL Then ErrorAt(S^.Ln, S^.Cl, 'la cible de l''affectation n''est pas une variable');
  End;
  If (L.Ent <> Nil) Then L.Ent^.Assigned_ := True;
  If Ty^[FullOf(T)]^.Limited Then ErrorAt(S^.Ln, S^.Cl, 'affectation d''un type limit' + #130);
  T := L.Ty;
  UseT := HasTarget(S^.B);
  OldT := TargetLoc; OldOk := TargetOk;
  If IsArray(T) Then
  Begin
    FatLoc(L);
    If UseT Then
    Begin
      Tmp := LocalAlloc(8, 4);
      Emit(IR_STLOC, Tmp, M_I8, 8);
      Emit(IR_LDLOC, Tmp, M_I8, 8);
      FillChar(TargetLoc, SizeOf(TargetLoc), 0);
      TargetLoc.K := LK_FAT; TargetLoc.Ofs := Tmp; TargetLoc.Ty := T; TargetOk := True;
    End;
    StoreTo(T, S^.B, S^.Ln, S^.Cl);
  End
  Else If IsComposite(T) Or (L.K <> LK_SLOT) Or UseT Then
  Begin
    AddrLoc(L, S^.Ln, S^.Cl);
    If UseT Then
    Begin
      Tmp := LocalAlloc(4, 4);
      Emit(IR_STLOC, Tmp, M_I4, 4);
      Emit(IR_LDLOC, Tmp, M_I4, 4);
      FillChar(TargetLoc, SizeOf(TargetLoc), 0);
      TargetLoc.K := LK_ADDR; TargetLoc.Ofs := Tmp; TargetLoc.Ty := T; TargetOk := True;
    End;
    StoreTo(T, S^.B, S^.Ln, S^.Cl);
  End
  Else
  Begin
    VT := Expr(S^.B, T);
    If VT <> 0 Then
    Begin
      If Not Covers(T, VT) Then
        ErrorAt(S^.B^.Ln, S^.B^.Cl, 'type incompatible : ' + TypeName(T) + ' attendu, ' + TypeName(VT) + ' trouv' + #130)
      Else
      Begin
        CheckRange(T, VT);
        M := MemOf(T);
        StoreSlot(L.Lev, L.Ofs, M, SizeOfT(T));
      End;
    End;
  End;
  TargetLoc := OldT; TargetOk := OldOk;
End;

{ ---------------- appel de procedure ---------------- }

Procedure GenCallStmt(S : PNode);
Var L : TLoc; N : PNode;
Begin
  N := S^.A;
  If Not GenLoc(N, TVoid, L) Then Exit;
  If (L.Ty <> TVoid) And (L.Ty <> 0) Then
  Begin
    ErrorAt(S^.Ln, S^.Cl, 'appel de proc' + #130 + 'dure attendu');
    If NoEmit = 0 Then
    Begin
      If L.K = LK_FAT Then Emit(IR_POP, 8, 0, 0)
      Else If (L.K = LK_VAL) And (VSizeOf(L.Ty) = 8) Then Emit(IR_POP, 8, 0, 0)
      Else If L.K <> LK_SLOT Then Emit(IR_POP, 4, 0, 0);
    End;
  End;
End;

{ ---------------- if ---------------- }

Procedure GenIf(S : PNode);
Var C : PNode; LEnd, LNext : LongInt;
Begin
  LEnd := NewLabel;
  C := S^.L;
  While C <> Nil Do
  Begin
    LNext := NewLabel;
    CondJump(C^.A, LNext, False);
    GenStmts(C^.L);
    Emit(IR_JMP, LEnd, 0, 0);
    EmitLabel(LNext);
    C := C^.Nx;
  End;
  If S^.B <> Nil Then GenStmts(S^.B);
  EmitLabel(LEnd);
End;

{ ---------------- case ---------------- }

{ couverture des choix (selecteur statique) }
Procedure CaseCoverage(S : PNode; TS : LongInt);
Var Lo, Hi, X, Y, Cnt, K : Int64; W, C : PNode; HasOth : Boolean; CT : LongInt;
    Seen : Array[0..511] Of Byte; Small : Boolean;
Begin
  HasOth := False;
  W := S^.L;
  While W <> Nil Do
  Begin
    C := W^.L;
    While C <> Nil Do Begin If C^.K = NK_OTHERS Then HasOth := True; C := C^.Nx; End;
    W := W^.Nx;
  End;
  If HasOth Then Exit;
  If Not ScalarBounds(TS, Lo, Hi) Then Exit;
  Cnt := Hi - Lo + 1;
  Small := (Cnt > 0) And (Cnt <= 4096);
  If Not Small Then
  Begin
    { grand intervalle : others obligatoire sauf si les choix couvrent tout (non verifie) }
    If Not IsInteger(TS) Then Exit;
    Exit;
  End;
  FillChar(Seen, SizeOf(Seen), 0);
  W := S^.L;
  While W <> Nil Do
  Begin
    C := W^.L;
    While C <> Nil Do
    Begin
      X := 0; Y := -1;
      If C^.K = NK_RANGE Then Begin If Not (SInt(C^.A, X) And SInt(C^.B, Y)) Then Exit; End
      Else
      Begin
        CT := TypeOfName(C, True);
        If CT <> 0 Then Begin If Not ScalarBounds(CT, X, Y) Then Exit; End
        Else If (C^.K = NK_SUBIND) Or (C^.K = NK_ATTR) Then Exit
        Else Begin If Not SInt(C, X) Then Exit; Y := X; End;
      End;
      K := X;
      While K <= Y Do
      Begin
        If (K >= Lo) And (K <= Hi) Then
        Begin
          If Seen[(K - Lo) Shr 3] And (1 Shl ((K - Lo) And 7)) <> 0 Then
          Begin
            ErrorAt(C^.Ln, C^.Cl, 'choix en double dans le case');
            Exit;
          End;
          Seen[(K - Lo) Shr 3] := Seen[(K - Lo) Shr 3] Or (1 Shl ((K - Lo) And 7));
        End;
        Inc(K);
      End;
      C := C^.Nx;
    End;
    W := W^.Nx;
  End;
  K := Lo;
  While K <= Hi Do
  Begin
    If Seen[(K - Lo) Shr 3] And (1 Shl ((K - Lo) And 7)) = 0 Then
    Begin
      ErrorAt(S^.Ln, S^.Cl, 'choix manquants dans le case (others ?)');
      Exit;
    End;
    Inc(K);
  End;
End;

Procedure GenCase(S : PNode);
Var TS, Tmp, LEnd, LBody, LNext : LongInt; W, C : PNode;
Begin
  TS := SelectorType(S^.A);
  If TS = 0 Then Begin Expr(S^.A, 0); Exit; End;
  If Not IsDiscrete(TS) Then Begin ErrorAt(S^.A^.Ln, S^.A^.Cl, 's' + #130 + 'lecteur discret attendu'); Exit; End;
  CaseCoverage(S, TS);
  Expr(S^.A, TS);
  Tmp := LocalAlloc(8, 4);
  Emit(IR_STLOC, Tmp, VKMem(TS), VSizeOf(TS));
  LEnd := NewLabel;
  W := S^.L;
  While W <> Nil Do
  Begin
    LBody := NewLabel; LNext := NewLabel;
    C := W^.L;
    While C <> Nil Do Begin ChoiceTest(C, Tmp, TS, LBody); C := C^.Nx; End;
    Emit(IR_JMP, LNext, 0, 0);
    EmitLabel(LBody);
    GenStmts(W^.B);
    Emit(IR_JMP, LEnd, 0, 0);
    EmitLabel(LNext);
    W := W^.Nx;
  End;
  CallLibIR('Throw_Case', VK_NONE);
  EmitLabel(LEnd);
End;

{ ---------------- boucles ---------------- }

Function PushLoop(Name, LExit : LongInt; Ln, Cl : LongInt) : LongInt;
Var E : PEnt;
Begin
  If G.LoopN >= MAX_LOOPS Then Fatal('boucles trop imbriqu' + #130 + 'es');
  Inc(G.LoopN);
  E := Nil;
  If Name <> 0 Then
  Begin
    E := NewEnt(EK_LOOP, Name, CurReg);
    E^.Ln := Ln; E^.Cl := Cl;
  End;
  G.Loops[G.LoopN].Ent := E;
  G.Loops[G.LoopN].LExit := LExit;
  G.Loops[G.LoopN].TryN := G.TryN;
  PushLoop := G.LoopN;
End;

Procedure GenLoop(S : PNode); Forward;

Function SelNode(P : PNode; Const Nm : String) : PNode;
Var X : PNode;
Begin
  X := NewNode(NK_SEL, P^.Ln, P^.Cl);
  X^.A := P; X^.N := NameId(Nm);
  SelNode := X;
End;

Procedure GenContainerLoop(S, F, R : PNode);
Var Hid, ET : LongInt; RN, F2, S2, AsN, Call, Arg, IdN : PNode; E : PEnt;
Begin
  Hid := NameId('Z_OF_' + IStr(S^.Ln) + '_' + IStr(S^.Cl));
  RN := NewNode(NK_RANGE, R^.Ln, R^.Cl);
  RN^.A := SelNode(R, 'FIRST_INDEX');
  RN^.B := SelNode(R, 'LAST_INDEX');
  { type de l'element : C.Element (C.First_Index) }
  Call := NewNode(NK_APPLY, R^.Ln, R^.Cl);
  Call^.A := SelNode(R, 'ELEMENT');
  Arg := NewNode(NK_ASSOC, R^.Ln, R^.Cl); Arg^.A := RN^.A;
  Call^.L := Arg;
  ET := TryType(Call, 0);
  If ET = 0 Then Begin ErrorAt(R^.Ln, R^.Cl, 'it' + #130 + 'ration ''of'' : tableau ou conteneur attendu'); Exit; End;
  E := NewEnt(EK_VAR, F^.N, CurReg);
  E^.Ty := ET; E^.Lev := G.Level; E^.Ofs := LocalAlloc((SizeOfT(ET) + 3) And Not 3, 4);
  E^.Ln := F^.Ln; E^.Cl := F^.Cl;
  { C.Element (indice cache) }
  IdN := NewNode(NK_ID, R^.Ln, R^.Cl); IdN^.N := Hid;
  Call := NewNode(NK_APPLY, R^.Ln, R^.Cl);
  Call^.A := SelNode(R, 'ELEMENT');
  Arg := NewNode(NK_ASSOC, R^.Ln, R^.Cl); Arg^.A := IdN;
  Call^.L := Arg;
  AsN := NewNode(NK_ASSIGN, F^.Ln, F^.Cl);
  AsN^.A := NewNode(NK_ID, F^.Ln, F^.Cl); AsN^.A^.N := F^.N;
  AsN^.B := Call;
  AsN^.Nx := S^.L;
  F2 := NewNode(NK_FORSPEC, F^.Ln, F^.Cl);
  F2^.N := Hid; F2^.A := RN; F2^.Op := F^.Op; F2^.F := 0;
  S2 := NewNode(NK_LOOP, S^.Ln, S^.Cl);
  S2^.Op := 2; S2^.A := F2; S2^.L := AsN; S2^.N := S^.N;
  GenLoop(S2);
End;

{ for C in Conteneur.Iterate loop (Ada 2012) : Corriger ADAC. Le conteneur
  est copie dans une case cachee (il peut etre le resultat d'une fonction),
  puis C := First (Z) ; while Has_Element (C) loop ... C := Next (C) ;
  (Last et Previous avec reverse). First, Next et Has_Element sont pris
  dans le paquetage qui declare le type du conteneur (Vectors,
  Ordered_Maps...). }
Function IterPrim(Reg : PRegion; Const Nm : String; PT : LongInt) : PEnt;
Var I : LongInt; E : PEnt;
Begin
  IterPrim := Nil;
  LookupIn(Reg, NameId(Nm), True);
  For I := 0 To CandCnt - 1 Do
  Begin
    E := Cand[I];
    If (E^.Kind = EK_SUB) And (E^.Sub <> Nil) And E^.Sub^.IsFunc And (E^.Sub^.NP = 1) And
       (BaseOf(E^.Sub^.P^[0].Ty) = BaseOf(PT)) Then
    Begin
      IterPrim := E;
      Exit;
    End;
  End;
End;

Function IdNode(Nm : LongInt; Ln, Cl : LongInt) : PNode;
Var X : PNode;
Begin
  X := NewNode(NK_ID, Ln, Cl);
  X^.N := Nm;
  IdNode := X;
End;

Function Call1(Fn_, Arg : LongInt; Ln, Cl : LongInt) : PNode;
Var X, A : PNode;
Begin
  X := NewNode(NK_APPLY, Ln, Cl);
  X^.A := IdNode(Fn_, Ln, Cl);
  A := NewNode(NK_ASSOC, Ln, Cl);
  A^.A := IdNode(Arg, Ln, Cl);
  X^.L := A;
  Call1 := X;
End;

Function IterAlias(E : PEnt; Const Nm : String) : LongInt;
Var A : PEnt;
Begin
  A := NewEnt(EK_SUB, NameId(Nm), CurReg);
  A^.Sub := E^.Sub;
  A^.Ln := E^.Ln; A^.Cl := E^.Cl;
  IterAlias := A^.Name;
End;

Function GenIterLoop(S, F, R : PNode; LTop, LExit : LongInt) : Boolean;
Var CT, KT : LongInt; E0, EF, EH, EN, EC, EZ : PEnt; Hid : String; Reg : PRegion;
    AsN, Cond : PNode; NF, NH, NN : LongInt;
Begin
  GenIterLoop := False;
  If (F^.F <> 0) Or (R^.K <> NK_SEL) Or (NameOf(R^.N) <> 'ITERATE') Then Exit;
  CT := TryType(R^.A, 0);
  If (CT = 0) Or Not IsTagged(CT) Or IsClass(CT) Then Exit;
  E0 := PEnt(Ty^[CT]^.Ent);
  If (E0 = Nil) Or (E0^.Region = Nil) Then Exit;
  Reg := E0^.Region;
  If F^.Op = 1 Then EF := IterPrim(Reg, 'LAST', CT) Else EF := IterPrim(Reg, 'FIRST', CT);
  If EF = Nil Then Exit;
  KT := EF^.Sub^.RetTy;
  EH := IterPrim(Reg, 'HAS_ELEMENT', KT);
  If F^.Op = 1 Then EN := IterPrim(Reg, 'PREVIOUS', KT) Else EN := IterPrim(Reg, 'NEXT', KT);
  If (EH = Nil) Or (EN = Nil) Or (BaseOf(EN^.Sub^.RetTy) <> BaseOf(KT)) Then Exit;
  GenIterLoop := True;
  Hid := '_' + IStr(S^.Ln) + '_' + IStr(S^.Cl);
  NF := IterAlias(EF, 'Z_ITF' + Hid);
  NH := IterAlias(EH, 'Z_ITH' + Hid);
  NN := IterAlias(EN, 'Z_ITN' + Hid);
  { copie du conteneur }
  EZ := NewEnt(EK_VAR, NameId('Z_ITC' + Hid), CurReg);
  EZ^.Ty := CT; EZ^.Lev := G.Level; EZ^.Ofs := LocalAlloc((SizeOfT(CT) + 3) And Not 3, 4);
  EZ^.Ln := R^.Ln; EZ^.Cl := R^.Cl; EZ^.Used := True;
  AsN := NewNode(NK_ASSIGN, R^.Ln, R^.Cl);
  AsN^.A := IdNode(EZ^.Name, R^.Ln, R^.Cl);
  AsN^.B := R^.A;
  GenStmts(AsN);
  { curseur }
  EC := NewEnt(EK_VAR, F^.N, CurReg);
  EC^.Ty := KT; EC^.Lev := G.Level; EC^.Ofs := LocalAlloc((SizeOfT(KT) + 3) And Not 3, 4);
  EC^.Ln := F^.Ln; EC^.Cl := F^.Cl; EC^.Used := True;
  AsN := NewNode(NK_ASSIGN, F^.Ln, F^.Cl);
  AsN^.A := IdNode(F^.N, F^.Ln, F^.Cl);
  AsN^.B := Call1(NF, EZ^.Name, R^.Ln, R^.Cl);
  GenStmts(AsN);
  EmitLabel(LTop);
  Cond := Call1(NH, F^.N, R^.Ln, R^.Cl);
  CondJump(Cond, LExit, False);
  GenStmts(S^.L);
  AsN := NewNode(NK_ASSIGN, F^.Ln, F^.Cl);
  AsN^.A := IdNode(F^.N, F^.Ln, F^.Cl);
  AsN^.B := Call1(NN, F^.N, R^.Ln, R^.Cl);
  GenStmts(AsN);
  Emit(IR_JMP, LTop, 0, 0);
  EmitLabel(LExit);
End;

Procedure GenLoop(S : PNode);
Var LTop, LExit, LCont, T, VT, IV, HV, M, SZ, OK, K, ES, ET, PSlot, NSlot, FSlot, AT : LongInt;
    F, R : PNode; Reg : PRegion; E : PEnt; Rev : Boolean; L : TLoc;
Begin
  LTop := NewLabel; LExit := NewLabel; LCont := NewLabel;
  Case S^.Op Of
    0, 1 :
      Begin
        PushLoop(S^.N, LExit, S^.Ln, S^.Cl);
        EmitLabel(LTop);
        If S^.Op = 1 Then CondJump(S^.A, LExit, False);
        GenStmts(S^.L);
        Emit(IR_JMP, LTop, 0, 0);
        EmitLabel(LExit);
        Dec(G.LoopN);
      End;
    2 :
      Begin
        F := S^.A;
        R := F^.A;
        Rev := F^.Op = 1;
        Reg := NewRegion(RK_BLOCK, CurReg);
        Reg^.FLev := G.Level;
        EnterRegion(Reg);
        PushLoop(S^.N, LExit, S^.Ln, S^.Cl);
        If GenIterLoop(S, F, R, LTop, LExit) Then
        Begin
          Dec(G.LoopN);
          LeaveRegion;
          Exit;
        End;
        If F^.F = 1 Then
        Begin
          { for X of Tableau }
          AT := TryType(R, 0);
          If (AT <> 0) And (KindOf(AT) In [TK_RECORD, TK_CLASS]) And Ty^[FullOf(AT)]^.Tagged Then
          Begin
            { for E of Conteneur (Vectors...) : boucle sur C.First_Index ..
              C.Last_Index, E recoit C.Element (I) a chaque tour (copie) }
            Dec(G.LoopN);
            GenContainerLoop(S, F, R);
            LeaveRegion;
            Exit;
          End;
          If (AT = 0) Or Not IsArray(AT) Then
          Begin
            If AT <> 0 Then ErrorAt(R^.Ln, R^.Cl, 'it' + #130 + 'ration ''of'' : tableau attendu');
            Dec(G.LoopN); LeaveRegion; Exit;
          End;
          If Not GenLoc(R, AT, L) Then Begin Dec(G.LoopN); LeaveRegion; Exit; End;
          FatLoc(L);
          AT := L.Ty;
          ET := Ty^[FullOf(AT)]^.Elem;
          ES := SizeOfT(ET);
          FSlot := LocalAlloc(8, 4); PSlot := LocalAlloc(4, 4); NSlot := LocalAlloc(4, 4);
          Emit(IR_STLOC, FSlot, M_I8, 8);
          Emit(IR_LDLOC, FSlot + 4, M_I4, 4);
          Emit(IR_PUSHI, Ty^[FullOf(AT)]^.NDim, 0, 0);
          CallLibIR('Elem_Count', VK_I4);
          Emit(IR_STLOC, NSlot, M_I4, 4);
          Emit(IR_LDLOC, FSlot, M_I4, 4);
          If Rev Then
          Begin
            Emit(IR_LDLOC, NSlot, M_I4, 4);
            Emit(IR_PUSHI, ES, 0, 0); Emit(IR_BIN, BO_MUL, OK_I4, 0);
            Emit(IR_BIN, BO_ADD, OK_I4, 0);
            Emit(IR_ADDI, -ES, 0, 0);
          End;
          Emit(IR_STLOC, PSlot, M_I4, 4);
          E := NewEnt(EK_VAR, F^.N, CurReg);
          E^.Ty := ET; E^.Lev := G.Level; E^.Ofs := PSlot; E^.ByRef := True;
          E^.Ln := F^.Ln; E^.Cl := F^.Cl;
          If IsArray(ET) Then E^.ByRef := True;
          L.IsVar := True;
          EmitLabel(LTop);
          Emit(IR_LDLOC, NSlot, M_I4, 4);
          Emit(IR_PUSHI, 0, 0, 0);
          Emit4(IR_JCMP, LExit, CC_LE, OK_I4, 0);
          GenStmts(S^.L);
          EmitLabel(LCont);
          Emit(IR_LDLOC, PSlot, M_I4, 4);
          If Rev Then Emit(IR_ADDI, -ES, 0, 0) Else Emit(IR_ADDI, ES, 0, 0);
          Emit(IR_STLOC, PSlot, M_I4, 4);
          Emit(IR_LDLOC, NSlot, M_I4, 4); Emit(IR_ADDI, -1, 0, 0); Emit(IR_STLOC, NSlot, M_I4, 4);
          Emit(IR_JMP, LTop, 0, 0);
          EmitLabel(LExit);
          Dec(G.LoopN);
          LeaveRegion;
          Exit;
        End;
        { for I in intervalle }
        Inc(NoEmit);
        GenRange(R, 0, T);
        Dec(NoEmit);
        If T = 0 Then Begin GenRange(R, 0, T); Dec(G.LoopN); LeaveRegion; Exit; End;
        If KindOf(T) = TK_UINT Then T := TInt;
        If Not IsDiscrete(T) Then Begin ErrorAt(R^.Ln, R^.Cl, 'intervalle discret attendu'); Dec(G.LoopN); LeaveRegion; Exit; End;
        If Not GenRange(R, T, VT) Then Begin Dec(G.LoopN); LeaveRegion; Exit; End;
        If (VT <> 0) And (KindOf(VT) <> TK_UINT) Then T := VT;
        M := VKMem(T); SZ := VSizeOf(T); OK := OKOf(T);
        If KindOf(T) = TK_ENUM Then OK := OK_I4;
        IV := LocalAlloc(8, 4); HV := LocalAlloc(8, 4);
        If Rev Then
        Begin
          Emit(IR_STLOC, IV, M, SZ);      { haut -> I }
          Emit(IR_STLOC, HV, M, SZ);      { bas -> limite }
        End
        Else
        Begin
          Emit(IR_STLOC, HV, M, SZ);
          Emit(IR_STLOC, IV, M, SZ);
        End;
        E := NewEnt(EK_CONST, F^.N, CurReg);
        E^.Ty := T; E^.Lev := G.Level; E^.Ofs := IV; E^.IsConst := True;
        E^.Ln := F^.Ln; E^.Cl := F^.Cl;
        Emit(IR_LDLOC, IV, M, SZ);
        Emit(IR_LDLOC, HV, M, SZ);
        If Rev Then Emit4(IR_JCMP, LExit, CC_LT, OK, 0) Else Emit4(IR_JCMP, LExit, CC_GT, OK, 0);
        EmitLabel(LTop);
        GenStmts(S^.L);
        EmitLabel(LCont);
        Emit(IR_LDLOC, IV, M, SZ);
        Emit(IR_LDLOC, HV, M, SZ);
        Emit4(IR_JCMP, LExit, CC_EQ, OK, 0);
        Emit(IR_LDLOC, IV, M, SZ);
        If SZ = 8 Then
        Begin
          Emit(IR_PUSHL, 1, 0, 0);
          If Rev Then Emit(IR_BIN, BO_SUB, OK, 0) Else Emit(IR_BIN, BO_ADD, OK, 0);
        End
        Else If Rev Then Emit(IR_ADDI, -1, 0, 0) Else Emit(IR_ADDI, 1, 0, 0);
        Emit(IR_STLOC, IV, M, SZ);
        Emit(IR_JMP, LTop, 0, 0);
        EmitLabel(LExit);
        Dec(G.LoopN);
        LeaveRegion;
        K := 0; If K = 0 Then ;
      End;
  End;
End;

Procedure GenExit(S : PNode);
Var I, LSkip : LongInt;
Begin
  I := G.LoopN;
  If I = 0 Then Begin ErrorAt(S^.Ln, S^.Cl, 'exit hors d''une boucle'); Exit; End;
  If S^.N <> 0 Then
  Begin
    While (I > 0) And Not ((G.Loops[I].Ent <> Nil) And (G.Loops[I].Ent^.Name = S^.N)) Do Dec(I);
    If I = 0 Then Begin ErrorAt(S^.Ln, S^.Cl, 'boucle ''' + DispOf(S^.N) + ''' inconnue'); Exit; End;
  End;
  LSkip := 0;
  If S^.A <> Nil Then
  Begin
    LSkip := NewLabel;
    CondJump(S^.A, LSkip, False);
  End;
  If S^.Op = 77 Then
  Begin
    { sortie d'une expression quantifiee }
    Emit(IR_PUSHI, S^.TC, 0, 0);
    Emit(IR_STLOC, S^.F, M_I4, 4);
  End;
  LeaveTries(G.Loops[I].TryN);
  Emit(IR_JMP, G.Loops[I].LExit, 0, 0);
  If LSkip <> 0 Then EmitLabel(LSkip);
End;

{ ---------------- etiquettes et goto ---------------- }

Procedure ScanLabels(L : PNode);
Var S, C : PNode;
Begin
  S := L;
  While S <> Nil Do
  Begin
    Case S^.K Of
      NK_LABEL :
        If LabelN < 255 Then
        Begin
          Inc(LabelN);
          LabelTab[LabelN].Name := S^.N;
          LabelTab[LabelN].Lab := NewLabel;
          LabelTab[LabelN].TryN := G.TryN;
          LabelTab[LabelN].Level := G.Level;
        End;
      NK_IF :
        Begin
          C := S^.L;
          While C <> Nil Do Begin ScanLabels(C^.L); C := C^.Nx; End;
          ScanLabels(S^.B);
        End;
      NK_CASE :
        Begin
          C := S^.L;
          While C <> Nil Do Begin ScanLabels(C^.B); C := C^.Nx; End;
        End;
      NK_LOOP : ScanLabels(S^.L);
    End;
    S := S^.Nx;
  End;
End;

Function FindLabel(Nm : LongInt) : LongInt;
Var I : LongInt;
Begin
  FindLabel := 0;
  For I := LabelN DownTo 1 Do
    If (LabelTab[I].Name = Nm) And (LabelTab[I].Level = G.Level) Then Begin FindLabel := I; Exit; End;
End;

{ ---------------- return ---------------- }

{ resultat (valeur sur la pile) -> case du resultat, avec recopie sur la pile secondaire }
Procedure StoreResult(RT : LongInt);
Begin
  If IsArray(RT) Then
  Begin
    Emit(IR_PUSHI, Ty^[FullOf(RT)]^.NDim, 0, 0);
    Emit(IR_PUSHI, ElemSize(RT), 0, 0);
    Emit(IR_LDLOC, G.MarkSlot, M_I4, 4);
    CallLibIR('SS_Ret_Arr', VK_I8);
    Emit(IR_STLOC, G.RetSlot, M_I8, 8);
  End
  Else If IsComposite(RT) Then
  Begin
    If IsClass(RT) Or Not StaticSize(RT) Then Emit(IR_PUSHI, -1, 0, 0)
    Else Emit(IR_PUSHI, SizeOfT(RT), 0, 0);
    Emit(IR_LDLOC, G.MarkSlot, M_I4, 4);
    CallLibIR('SS_Ret_Rec', VK_I4);
    Emit(IR_STLOC, G.RetSlot, M_I4, 4);
  End
  Else Emit(IR_STLOC, G.RetSlot, VKMem(RT), VSizeOf(RT));
End;

Procedure GenReturn(S : PNode);
Var RT, T : LongInt; Sub : PSubInfo;
Begin
  If G.Sub = Nil Then Begin ErrorAt(S^.Ln, S^.Cl, 'return hors d''un sous-programme'); Exit; End;
  Sub := G.Sub^.Sub;
  If Sub^.IsFunc Then
  Begin
    RT := Sub^.RetTy;
    If S^.A = Nil Then Begin ErrorAt(S^.Ln, S^.Cl, 'return sans valeur dans une fonction'); Exit; End;
    If IsArray(RT) Then
    Begin
      T := Expr(S^.A, RT);
      If T <> 0 Then
      Begin
        If Not Covers(RT, T) Then ErrorAt(S^.A^.Ln, S^.A^.Cl, 'type du r' + #130 + 'sultat incompatible : ' + TypeName(RT) + ' attendu, ' + TypeName(T) + ' trouv' + #130)
        Else ArrConv(T, RT, S^.Ln, S^.Cl);
      End;
    End
    Else
    Begin
      T := Expr(S^.A, RT);
      If T <> 0 Then
      Begin
        If Not Covers(RT, T) Then ErrorAt(S^.A^.Ln, S^.A^.Cl, 'type du r' + #130 + 'sultat incompatible : ' + TypeName(RT) + ' attendu, ' + TypeName(T) + ' trouv' + #130)
        Else If IsScalar(RT) Then CheckRange(RT, T);
      End;
    End;
    If NoEmit > 0 Then Exit;
    StoreResult(RT);
  End
  Else If S^.A <> Nil Then ErrorAt(S^.Ln, S^.Cl, 'return avec valeur dans une proc' + #130 + 'dure');
  GenReturnExit;
End;

Procedure GenReturnExit;
Begin
  LeaveTries(0);
  Emit(IR_JMP, G.ReturnLab, 0, 0);
End;

{ return etendu : return X : T [:= V] do ... end return; }
Procedure GenExtReturn(S : PNode);
Var Reg : PRegion; E : PEnt; RT : LongInt; L : TLoc; D : PNode;
Begin
  If (G.Sub = Nil) Or Not G.Sub^.Sub^.IsFunc Then Begin ErrorAt(S^.Ln, S^.Cl, 'return hors d''une fonction'); Exit; End;
  RT := G.Sub^.Sub^.RetTy;
  Reg := NewRegion(RK_BLOCK, CurReg);
  Reg^.FLev := G.Level;
  EnterRegion(Reg);
  D := S^.A;
  GenDecls(D);
  FinishDecls(Reg);
  GenStmts(S^.B);
  E := Reg^.First;
  While (E <> Nil) And (E^.Kind <> EK_VAR) And (E^.Kind <> EK_CONST) Do E := E^.Next;
  If E <> Nil Then
  Begin
    ObjLoc(E, L);
    LoadLoc(L);
    If IsArray(RT) Then ArrConv(L.Ty, RT, S^.Ln, S^.Cl);
    StoreResult(RT);
  End;
  LeaveRegion;
  GenReturnExit;
End;

{ ---------------- blocs et gestionnaires ---------------- }

{ partie gestionnaires : la zone protegee est deja entouree ; Lh est l'etiquette }
Procedure GenHandlers(H : PNode; Rec, Lh, LEnd, MarkSlot : LongInt);
Var X, C : PNode; ExcTmp, LBody, LNext, OldSlot : LongInt; NI : TNameInfo; Reg : PRegion; E : PEnt;
Begin
  EmitLabel(Lh);
  Emit(IR_CATCH, 0, 0, 0);
  ExcTmp := LocalAlloc(4, 4);
  Emit(IR_STLOC, ExcTmp, M_I4, 4);
  If MarkSlot <> 0 Then SSMarkRestore(MarkSlot);
  X := H;
  While X <> Nil Do
  Begin
    LBody := NewLabel; LNext := NewLabel;
    C := X^.L;
    While C <> Nil Do
    Begin
      If C^.K = NK_OTHERS Then Emit(IR_JMP, LBody, 0, 0)
      Else
      Begin
        ClassifyName(C, NI, False);
        If NI.K = NI_EXC Then
        Begin
          Emit(IR_LDLOC, ExcTmp, M_I4, 4);
          PushExc(NI.E);
          Emit4(IR_JCMP, LBody, CC_EQ, OK_I4, 0);
        End
        Else If NI.K <> NI_NONE Then ErrorAt(C^.Ln, C^.Cl, 'nom d''exception attendu');
      End;
      C := C^.Nx;
    End;
    Emit(IR_JMP, LNext, 0, 0);
    EmitLabel(LBody);
    Reg := Nil;
    If X^.N <> 0 Then
    Begin
      Reg := NewRegion(RK_BLOCK, CurReg);
      Reg^.FLev := G.Level;
      EnterRegion(Reg);
      E := NewEnt(EK_CONST, X^.N, Reg);
      E^.Ty := LibType('ADA.EXCEPTIONS', 'EXCEPTION_OCCURRENCE');
      E^.Lev := G.Level; E^.Ofs := ExcTmp; E^.IsConst := True;
    End;
    OldSlot := G.ExcSlot;
    G.ExcSlot := ExcTmp;
    Inc(G.InHandler);
    GenStmts(X^.B);
    Dec(G.InHandler);
    G.ExcSlot := OldSlot;
    If Reg <> Nil Then LeaveRegion;
    Emit(IR_JMP, LEnd, 0, 0);
    EmitLabel(LNext);
    X := X^.Nx;
  End;
  { aucune correspondance : propagation }
  Emit(IR_LDLOC, ExcTmp, M_I4, 4);
  Emit(IR_INTR, INX_THROWRAW, 0, 0);
  If Rec = 0 Then ;
End;

{ instructions protegees par des gestionnaires }
Procedure GenProtected(Stmts, H : PNode; MarkSlot : LongInt);
Var Rec, Lh, LEnd : LongInt;
Begin
  If H = Nil Then Begin GenStmts(Stmts); Exit; End;
  If G.TryN >= MAX_TRY Then Fatal('gestionnaires trop imbriqu' + #130 + 's');
  Rec := LocalAlloc(16, 4);
  Lh := NewLabel; LEnd := NewLabel;
  Emit(IR_TRYENTER, Rec, Lh, 0);
  Inc(G.TryN);
  G.Try[G.TryN] := Rec;
  GenStmts(Stmts);
  Dec(G.TryN);
  Emit(IR_TRYLEAVE, Rec, 0, 0);
  Emit(IR_JMP, LEnd, 0, 0);
  GenHandlers(H, Rec, Lh, LEnd, MarkSlot);
  EmitLabel(LEnd);
End;

Procedure GenBlock(S : PNode);
Var Reg : PRegion; Mark, OldLab : LongInt; E : PEnt;
Begin
  Reg := NewRegion(RK_BLOCK, CurReg);
  Reg^.FLev := G.Level;
  EnterRegion(Reg);
  If S^.N <> 0 Then
  Begin
    E := NewEnt(EK_LOOP, S^.N, CurReg);
    E^.Ln := S^.Ln; E^.Cl := S^.Cl;
  End;
  Mark := LocalAlloc(4, 4);
  SSMarkSave(Mark);
  GenDecls(S^.L);
  FinishDecls(Reg);
  OldLab := LabelN;
  ScanLabels(S^.B);
  GenProtected(S^.B, S^.C, Mark);
  LabelN := OldLab;
  SSMarkRestore(Mark);
  LeaveRegion;
End;

{ ---------------- delay ---------------- }

Procedure GenDelay(S : PNode);
Var T : LongInt;
Begin
  If S^.Op = 1 Then
  Begin
    T := TryType(S^.A, 0);
    If (T = 0) Or (VKOf(T) <> VK_I8) Or IsReal(T) Then T := LibType('ADA.CALENDAR', 'TIME');
    Expr(S^.A, T);
    CallLibIR('Delay_Until', VK_NONE);
  End
  Else
  Begin
    T := Expr(S^.A, TDuration);
    If (T <> 0) And Not IsReal(T) Then ErrorAt(S^.A^.Ln, S^.A^.Cl, 'dur' + #130 + 'e attendue');
    If MemOf(TDuration) <> M_R8 Then ;
    CallLibIR('Delay_For', VK_NONE);
  End;
End;

{ ---------------- pragmas dans les instructions ---------------- }

Procedure GenPragmaStmt(S : PNode);
Var Nm : String; T, LOk : LongInt; A : PNode;
Begin
  Nm := UpStr(DispOf(S^.N));
  If (Nm = 'ASSERT') And (S^.L <> Nil) Then
  Begin
    LOk := NewLabel;
    A := S^.L;
    If A^.K = NK_ASSOC Then A := A^.A;
    CondJump(A, LOk, True);
    If (S^.L^.Nx <> Nil) Then
    Begin
      A := S^.L^.Nx; If A^.K = NK_ASSOC Then A := A^.A;
      T := Expr(A, TString);
      CallLibIR('Set_Msg', VK_NONE);
    End
    Else CallLibIR('Clear_Msg', VK_NONE);
    CallLibIR('Assert_Failed', VK_NONE);
    EmitLabel(LOk);
    If T = 0 Then ;
  End
  Else If Nm = 'SUPPRESS' Then NoChecks := True
  Else If Nm = 'UNSUPPRESS' Then NoChecks := False;
End;

{ ---------------- instruction ---------------- }

Procedure GenTaskStmt(S : PNode); Forward;

Procedure GenStmt(S : PNode);
Var I : LongInt;
Begin
  Inc(Epoch);
  If S^.K <> NK_LABEL Then EmitLine(S^.Ln, S^.Cl);
  Case S^.K Of
    NK_NULLST : ;
    NK_ASSIGN : GenAssign(S);
    NK_CALLST : GenCallStmt(S);
    NK_IF : GenIf(S);
    NK_CASE : GenCase(S);
    NK_LOOP : GenLoop(S);
    NK_EXIT : GenExit(S);
    NK_BLOCK : GenBlock(S);
    NK_RETURN : GenReturn(S);
    NK_EXTRET : GenExtReturn(S);
    NK_RAISE : GenRaise(S^.A, S^.B, S^.Ln, S^.Cl);
    NK_LABEL :
      Begin
        I := FindLabel(S^.N);
        If I > 0 Then EmitLabel(LabelTab[I].Lab);
      End;
    NK_GOTO :
      Begin
        I := FindLabel(S^.N);
        If I = 0 Then ErrorAt(S^.Ln, S^.Cl, 'etiquette ''' + DispOf(S^.N) + ''' inconnue')
        Else
        Begin
          LeaveTries(LabelTab[I].TryN);
          Emit(IR_JMP, LabelTab[I].Lab, 0, 0);
        End;
      End;
    NK_DELAY : GenDelay(S);
    NK_PRAGMA : GenPragmaStmt(S);
    NK_ACCEPT, NK_SELECT, NK_ABORT, NK_REQUEUE : GenTaskStmt(S);
  Else
    ErrorAt(S^.Ln, S^.Cl, 'instruction non prise en charge');
  End;
End;

Procedure GenStmts(L : PNode);
Var S : PNode; P0, Slot : LongInt; Old : Boolean;
Begin
  S := L;
  While S <> Nil Do
  Begin
    If S^.K In [NK_ASSIGN, NK_CALLST, NK_RAISE, NK_PRAGMA, NK_DELAY] Then
    Begin
      P0 := IRCnt;
      Old := G.SSUsed; G.SSUsed := False;
      GenStmt(S);
      If G.SSUsed And (NoEmit = 0) Then
      Begin
        Slot := LocalAlloc(4, 4);
        { apres la ligne (IR_LINE et la mise a jour de Cur_Line) }
        IRInsert(P0, IR_STLOC, Slot, M_I4, 4);
        IRInsert(P0, IR_LDBSS, SSPtrOfs, M_I4, 4);
        SSMarkRestore(Slot);
      End;
      G.SSUsed := Old;
    End
    Else GenStmt(S);
    S := S^.Nx;
  End;
End;

{ expression quantifiee : for all / for some X in R => P
  traduite en boucle for dont le corps est "exit when [not] P" ; la sortie
  (marquee Op = 77, F = case du resultat, TC = valeur) ecrit le resultat. }
Function GenQuant(N : PNode; Exp : LongInt) : LongInt;
Var Res : LongInt; S, Ex, C : PNode;
Begin
  GenQuant := TBool;
  If NoEmit > 0 Then Exit;
  Res := LocalAlloc(4, 4);
  If N^.Op = 1 Then Emit(IR_PUSHI, 1, 0, 0) Else Emit(IR_PUSHI, 0, 0, 0);
  Emit(IR_STLOC, Res, M_I4, 4);
  S := NewNode(NK_LOOP, N^.Ln, N^.Cl);
  S^.Op := 2;
  S^.A := N^.A;
  Ex := NewNode(NK_EXIT, N^.Ln, N^.Cl);
  If N^.Op = 1 Then
  Begin
    C := NewNode(NK_UN, N^.Ln, N^.Cl);
    C^.Op := OP_NOT;
    C^.A := N^.B;
    Ex^.A := C;
    Ex^.TC := 0;
  End
  Else
  Begin
    Ex^.A := N^.B;
    Ex^.TC := 1;
  End;
  Ex^.Op := 77;
  Ex^.F := Res;
  S^.L := Ex;
  GenLoop(S);
  Emit(IR_LDLOC, Res, M_I4, 4);
End;

{ ==================================================================== }
{ Partie 10 - Declarations : types, objets, sous-programmes            }
{ ==================================================================== }
{ Les objets de niveau bibliotheque (FLev = 0) vont dans la zone a     }
{ zero (BSS) ; les autres dans le cadre du sous-programme courant.     }
{ Un objet de taille connue seulement a l'execution (tableau non       }
{ contraint initialise, bornes dynamiques) est place sur la pile       }
{ secondaire (dans le tas au niveau bibliotheque) ; sa case contient   }
{ son pointeur gras (tableaux) ou son adresse (articles).              }
{ Types etiquetes : l'etiquette (adresse de la table de distribution)  }
{ est le premier mot de l'objet ; la table est remplie a l'edition des }
{ liens d'apres la liste des operations primitives du type.            }
{ ==================================================================== }

Const
  MAX_PRIM = 96;

Var
  DeclPriv : Boolean;            { declarations de la partie privee }
  TaggedList : PLongArr;         { types etiquetes (pour les tables) }
  TaggedCnt, TaggedCap : LongInt;
  SubAll : PPtrArr;              { sous-programmes declares (controle des corps) }
  SubAllCnt, SubAllCap : LongInt;

Procedure GenSubBody(E : PEnt; B : PNode); Forward;
Procedure GenInst(N : PNode); Forward;
Procedure GenTaskDecl(N : PNode); Forward;
Procedure GenTaskBody(N : PNode); Forward;
Procedure GenStubBody(N : PNode); Forward;
Procedure LoadUnitBodyFor(E : PEnt); Forward;
Procedure GenPkgSpecIn(N : PNode; E : PEnt; R : PRegion); Forward;
Procedure PendingRun(GE : PEnt); Forward;
Function TaskObjDecl(N : PNode) : Boolean; Forward;
Procedure TaskActivate(R : PRegion); Forward;

{ ---------------- utilitaires ---------------- }

Procedure ObjAlloc(E : PEnt; Size, Align : LongInt);
Begin
  If Size < 4 Then Size := 4;
  If CurReg^.FLev = 0 Then
  Begin
    E^.Lev := 0;
    E^.Ofs := BssAlloc((Size + 3) And Not 3, 4);
  End
  Else
  Begin
    E^.Lev := G.Level;
    E^.Ofs := LocalAlloc(Size, Align);
  End;
End;

{ case de travail dans le stockage de la region courante }
Procedure SlotAlloc(Size : LongInt; Var Lev, Ofs : LongInt);
Begin
  If CurReg^.FLev = 0 Then Begin Lev := 0; Ofs := BssAlloc((Size + 3) And Not 3, 4); End
  Else Begin Lev := G.Level; Ofs := LocalAlloc(Size, 4); End;
End;

Function DeclEnt(K, Name : LongInt; Ln, Cl : LongInt) : PEnt;
Var E, P : PEnt;
Begin
  { redeclaration dans la meme region (hors surcharges) }
  P := FindIn(CurReg, Name);
  While P <> Nil Do
  Begin
    If (P^.Name = Name) And (P^.Region = CurReg) And Not IsOverloadable(P) And (K <> EK_SUB) And (K <> EK_ENUMLIT) Then
    Begin
      ErrorAt(Ln, Cl, '''' + DispOf(Name) + ''' d' + #130 + 'j' + #133 + ' d' + #130 + 'clar' + #130 + ' (ligne ' + IStr(P^.Ln) + ')');
      Break;
    End;
    P := P^.HNext;
  End;
  E := NewEnt(K, Name, CurReg);
  E^.Ln := Ln; E^.Cl := Cl;
  E^.Priv := DeclPriv;
  DeclEnt := E;
End;

Procedure TaggedAdd(T : LongInt);
Begin
  If TaggedCnt >= TaggedCap Then Grow(Pointer(TaggedList), TaggedCap, TaggedCnt + 1, 4);
  TaggedList^[TaggedCnt] := T;
  Inc(TaggedCnt);
End;

Procedure PrimSet(T, K : LongInt; E : PEnt);
Var P : PType;
Begin
  P := Ty^[T];
  If P^.Prims = Nil Then
  Begin
    GetMem(P^.Prims, MAX_PRIM * SizeOf(Pointer));
    FillChar(P^.Prims^, MAX_PRIM * SizeOf(Pointer), 0);
    P^.PrimCap := MAX_PRIM;
  End;
  If K < MAX_PRIM Then P^.Prims^[K] := E;
End;

Function PrimGet(T, K : LongInt) : PEnt;
Begin
  If (Ty^[T]^.Prims = Nil) Or (K >= MAX_PRIM) Then PrimGet := Nil
  Else PrimGet := PEnt(Ty^[T]^.Prims^[K]);
End;

{ table de distribution d'un type etiquete (donnees ; remplie a la fin) }
Function DTOf(T : LongInt) : LongInt;
Begin
  T := BaseOf(SpecOfClass(T));
  If Ty^[T]^.DTData < 0 Then
  Begin
    Ty^[T]^.DTData := DataAlloc(16 + 4 * MAX_PRIM, 4);
    TaggedAdd(T);
  End;
  DTOf := Ty^[T]^.DTData;
End;

{ remplissage de toutes les tables (avant l'ecriture du fichier) }
Procedure FillDTs;
Var I, K, T, D, S, P : LongInt; E : PEnt; Nm : String; Fz : LongInt;
Begin
  I := 0;
  While I < TaggedCnt Do
  Begin
    T := TaggedList^[I];
    D := Ty^[T]^.DTData;
    BufPutD(DataB, D, (Ty^[T]^.Size + 3) And Not 3);
    If (Ty^[T]^.Parent > 0) And IsTagged(Ty^[T]^.Parent) Then
    Begin
      P := DTOf(Ty^[T]^.Parent);
      AddFix(True, D + 4, FX_DATA, 0);
      BufPutD(DataB, D + 4, P);
    End;
    If Ty^[T]^.Name <> 0 Then Nm := UpStr(DispOf(Ty^[T]^.Name)) Else Nm := 'ANONYME';
    If (Ty^[T]^.Ent <> Nil) Then Nm := FullName(PEnt(Ty^[T]^.Ent));
    S := DataStr(Nm);
    AddFix(True, D + 8, FX_DATA, 0);
    BufPutD(DataB, D + 8, S);
    BufPutD(DataB, D + 12, Length(Nm));
    For K := 0 To Ty^[T]^.NPrim - 1 Do
    Begin
      E := PrimGet(T, K);
      If E = Nil Then Continue;
      E := FinalSub(E);
      If (E^.Sub = Nil) Then Continue;
      If E^.Sub^.Abstr Or (E^.Sub^.Fn <= 0) Then Fz := RtLibFn('Abstract_Call') Else Fz := E^.Sub^.Fn;
      AddFix(True, D + 16 + 4 * K, FX_FUNC, Fz);
      BufPutD(DataB, D + 16 + 4 * K, 0);
    End;
    Inc(I);
  End;
End;

{ ---------------- indications de sous-type ---------------- }

Function NewSubtypeOf(T : LongInt) : LongInt;
Var S : LongInt;
Begin
  S := TypeCopy(FullOf(T));
  Ty^[S]^.Base := FullOf(T);
  If Ty^[S]^.Base <= 0 Then Ty^[S]^.Base := S;
  Ty^[S]^.Name := 0;
  Ty^[S]^.EnumTab := 0;
  Ty^[S]^.UView := 0;
  NewSubtypeOf := S;
End;

{ type d'un intervalle discret (sans code) }
Function RangeType(R : PNode) : LongInt;
Var T : LongInt;
Begin
  Inc(NoEmit);
  GenRange(R, 0, T);
  Dec(NoEmit);
  If KindOf(T) = TK_UINT Then T := TInt;
  RangeType := T;
End;

{ bornes statiques d'un intervalle discret ? }
Function StaticRange(R : PNode; T : LongInt; Var Lo, Hi : Int64) : Boolean;
Var CT, AT : LongInt; V : TSVal; A : PNode;
Begin
  StaticRange := False;
  Case R^.K Of
    NK_RANGE : StaticRange := SInt(R^.A, Lo) And SInt(R^.B, Hi);
    NK_SUBIND :
      If R^.B <> Nil Then StaticRange := StaticRange(R^.B, T, Lo, Hi)
      Else StaticRange := ScalarBounds(TypeOfName(R^.A, True), Lo, Hi);
    NK_ATTR :
      If NameOf(R^.N) = 'RANGE' Then
      Begin
        CT := TypeOfName(R^.A, True);
        If CT <> 0 Then
        Begin
          If IsArray(CT) Then
          Begin
            AT := 1;
            If R^.L <> Nil Then Begin A := R^.L; If A^.K = NK_ASSOC Then A := A^.A; If SInt(A, Lo) Then AT := Lo; End;
            If StaticArr(CT) And (AT >= 1) And (AT <= Ty^[FullOf(CT)]^.NDim) Then
            Begin
              Lo := Ty^[FullOf(CT)]^.Bnd[AT, 0].V; Hi := Ty^[FullOf(CT)]^.Bnd[AT, 1].V;
              StaticRange := True;
            End;
          End
          Else StaticRange := ScalarBounds(CT, Lo, Hi);
        End;
      End;
  Else
    CT := TypeOfName(R, True);
    If CT <> 0 Then StaticRange := ScalarBounds(CT, Lo, Hi);
  End;
  If V.K = 0 Then ;
End;

{ contrainte d'intervalle sur un scalaire }
Function RangeConstr(T : LongInt; R : PNode) : LongInt;
Var S, VT : LongInt; Lo, Hi, X1Lo, X1Hi : Int64; X, Y : Double; P : PType;
Begin
  S := NewSubtypeOf(T);
  RangeConstr := S;
  P := Ty^[S];
  If IsReal(T) Then
  Begin
    If (R^.K = NK_RANGE) And SReal(R^.A, X) And SReal(R^.B, Y) Then
    Begin
      P^.LoF := X; P^.HiF := Y; P^.HasRange := True;
    End
    Else
    Begin
      { bornes dynamiques : evaluees, non controlees }
      If R^.K = NK_RANGE Then Begin Expr(R^.A, T); Expr(R^.B, T); Emit(IR_POP, 16, 0, 0); End;
    End;
    Exit;
  End;
  If StaticRange(R, T, Lo, Hi) Then
  Begin
    P^.Lo.St := True; P^.Hi.St := True;
    P^.Lo.V := Lo; P^.Hi.V := Hi;
    If (Lo <= Hi) And Not NoChecks Then
    Begin
      If ScalarBounds(T, X1Lo, X1Hi) Then
        If (Lo < X1Lo) Or (Hi > X1Hi) Then
          ErrorAt(R^.Ln, R^.Cl, 'contrainte hors des bornes du type ' + TypeName(T));
    End;
    Exit;
  End;
  { bornes dynamiques : deux cases }
  If NoEmit > 0 Then Exit;
  If Not GenRange(R, T, VT) Then Exit;
  P := Ty^[S];
  P^.Lo.St := False; P^.Hi.St := False;
  SlotAlloc(8, P^.Hi.Lev, P^.Hi.Ofs);
  SlotAlloc(8, P^.Lo.Lev, P^.Lo.Ofs);
  StoreSlot(P^.Hi.Lev, P^.Hi.Ofs, VKMem(T), VSizeOf(T));
  StoreSlot(P^.Lo.Lev, P^.Lo.Ofs, VKMem(T), VSizeOf(T));
  P^.Mem := VKMem(T); P^.Size := VSizeOf(T);
  If Ty^[FullOf(T)]^.Size < P^.Size Then ;
End;

{ contrainte d'indices : T(R1, R2...) }
Function IndexConstr(T : LongInt; L : PNode; Ln, Cl : LongInt) : LongInt;
Var S, D, I, VT, IT, Lev, Ofs : LongInt; R, A : PNode; Lo, Hi : Int64; AllSt : Boolean; P : PType;
    Rs : Array[1..MAX_DIM] Of PNode;
Begin
  IndexConstr := T;
  T := FullOf(T);
  If Ty^[T]^.Constr Then Begin ErrorAt(Ln, Cl, 'type tableau d' + #130 + 'j' + #133 + ' contraint'); Exit; End;
  S := NewSubtypeOf(T);
  P := Ty^[S];
  P^.Constr := True;
  D := 0;
  A := L;
  While A <> Nil Do
  Begin
    Inc(D);
    If D > P^.NDim Then Begin ErrorAt(Ln, Cl, 'trop de contraintes d''indice'); Exit; End;
    R := A; If R^.K = NK_ASSOC Then R := R^.A;
    Rs[D] := R;
    A := A^.Nx;
  End;
  If D <> P^.NDim Then Begin ErrorAt(Ln, Cl, 'nombre de contraintes d''indice incorrect'); Exit; End;
  AllSt := True;
  For I := 1 To D Do
  Begin
    If StaticRange(Rs[I], P^.Idx[I], Lo, Hi) Then
    Begin
      P^.Bnd[I, 0].St := True; P^.Bnd[I, 1].St := True;
      P^.Bnd[I, 0].V := Lo; P^.Bnd[I, 1].V := Hi;
    End
    Else
    Begin
      AllSt := False;
      P^.Bnd[I, 0].St := False; P^.Bnd[I, 1].St := False;
    End;
  End;
  IndexConstr := S;
  If AllSt Then
  Begin
    P^.Size := 1;
    For I := 1 To D Do P^.Size := P^.Size * StaticLen(S, I);
    P^.Size := P^.Size * SizeOfT(P^.Elem);
    P^.DynSize := False;
    Exit;
  End;
  { bloc des bornes dans une case }
  P^.DynSize := True;
  P^.Size := 8;
  SlotAlloc(8 * D, Lev, Ofs);
  P^.BndLev := Lev; P^.BndOfs := Ofs;
  If NoEmit > 0 Then Exit;
  For I := 1 To D Do
  Begin
    IT := P^.Idx[I];
    If Not GenRange(Rs[I], IT, VT) Then Continue;
    If VSizeOf(IT) = 8 Then
    Begin
      Emit(IR_CONV, C_I8, C_I4, 0);
      Emit(IR_SWAP, 0, 0, 0);
      Emit(IR_CONV, C_I8, C_I4, 0);
      Emit(IR_SWAP, 0, 0, 0);
    End;
    StoreSlot(Lev, Ofs + 8 * (I - 1) + 4, M_I4, 4);
    StoreSlot(Lev, Ofs + 8 * (I - 1), M_I4, 4);
  End;
End;

Function RecSizeFor(T : LongInt; Var DV : Array Of Int64; Var DK : Array Of Boolean) : LongInt; Forward;

{ contrainte de discriminants : T(D1, D => V...) }
Function DiscrConstr(T : LongInt; L : PNode; Ln, Cl : LongInt) : LongInt;
Var S, I, K : LongInt; A, Ch : PNode; C : PComp; V : TSVal; P : PType;
    DV : Array[0..7] Of Int64; DK : Array[0..7] Of Boolean; Found : Boolean;
Begin
  DiscrConstr := T;
  T := FullOf(T);
  If Ty^[T]^.NDiscr = 0 Then Begin ErrorAt(Ln, Cl, 'type sans discriminant'); Exit; End;
  S := NewSubtypeOf(T);
  P := Ty^[S];
  P^.DConstr := True;
  P^.Decl := L;
  For I := 0 To 7 Do Begin DK[I] := False; P^.DSt[I] := False; End;
  K := 0;
  A := L;
  While A <> Nil Do
  Begin
    If (A^.K = NK_ASSOC) And (A^.L <> Nil) Then
    Begin
      Ch := A^.L;
      While Ch <> Nil Do
      Begin
        Found := False;
        C := P^.Comps; I := 0;
        While (C <> Nil) And (I < P^.NDiscr) Do
        Begin
          If C^.Name = Ch^.N Then
          Begin
            Found := True;
            If StaticEval(A^.A, V) And (V.K = SV_INT) Then Begin DV[I] := V.I; DK[I] := True; P^.DSt[I] := True; P^.DVal[I] := V.I; End;
          End;
          C := C^.Next; Inc(I);
        End;
        If Not Found Then ErrorAt(Ch^.Ln, Ch^.Cl, 'discriminant ''' + DispOf(Ch^.N) + ''' inconnu');
        Ch := Ch^.Nx;
      End;
    End
    Else
    Begin
      If K >= P^.NDiscr Then Begin ErrorAt(A^.Ln, A^.Cl, 'trop de discriminants'); Exit; End;
      Ch := A; If Ch^.K = NK_ASSOC Then Ch := Ch^.A;
      If StaticEval(Ch, V) And (V.K = SV_INT) Then Begin DV[K] := V.I; DK[K] := True; P^.DSt[K] := True; P^.DVal[K] := V.I; End;
      Inc(K);
    End;
    A := A^.Nx;
  End;
  DiscrConstr := S;
  If P^.HasDep Then
  Begin
    For I := 0 To P^.NDiscr - 1 Do
      If Not DK[I] Then
      Begin
        If P^.DiscrDef Then Continue;
        ErrorAt(Ln, Cl, 'contrainte de discriminant non statique pour un article de taille variable (non pris en charge)');
        Exit;
      End;
    P^.Size := RecSizeFor(S, DV, DK);
    P^.DynSize := False;
  End;
End;

{ type d'acces anonyme (access T / access procedure ...) }
Function SubInfoOf(Spec : PNode; Lev : LongInt) : PSubInfo; Forward;

Var LowPriOn : Boolean;   { pragma Low_Priority (On) ... (Off) }

Function AccDefType(N : PNode) : LongInt;
Var A, T : LongInt;
Begin
  If N^.Op = 1 Then
  Begin
    A := TypeNew(TK_ACCSUB);
    Ty^[A]^.Size := 8; Ty^[A]^.Mem := M_I8; Ty^[A]^.Align := 4;
    Ty^[A]^.Prof := SubInfoOf(N^.A, 0);
    Ty^[A]^.AccAnon := True;
    AccDefType := A;
    Exit;
  End;
  T := SubtypeInd(N^.A);
  A := AnonAccess(T);
  If N^.F And 2 <> 0 Then Ty^[A]^.AccConst := True;
  AccDefType := A;
End;

Function ArrayTypeDef(N : PNode; Nm : LongInt) : LongInt; Forward;

Function SubtypeInd(N : PNode) : LongInt;
Var T : LongInt; A : PNode; E : PEnt;
Begin
  SubtypeInd := 0;
  If N = Nil Then Exit;
  Case N^.K Of
    NK_ACCDEF, NK_TD_ACCESS, NK_TD_ACCSUB : Begin SubtypeInd := AccDefType(N); Exit; End;
    NK_TD_ARRAY : Begin SubtypeInd := ArrayTypeDef(N, 0); Exit; End;
    NK_SUBIND :
      Begin
        A := N^.A;
        If A^.K = NK_APPLY Then
        Begin
          T := TypeOfName(A^.A, False);
          If T = 0 Then Exit;
          If IsArray(T) Then T := IndexConstr(T, A^.L, A^.Ln, A^.Cl)
          Else If KindOf(T) In [TK_RECORD, TK_TASK, TK_PROT] Then T := DiscrConstr(T, A^.L, A^.Ln, A^.Cl)
          Else If KindOf(T) = TK_ACCESS Then
          Begin
            { acces contraint : la contrainte s'applique a l'objet designe }
            T := T;
          End
          Else ErrorAt(A^.Ln, A^.Cl, 'contrainte inattendue pour ' + TypeName(T));
        End
        Else
        Begin
          T := TypeOfName(A, False);
          If T = 0 Then Exit;
        End;
        If N^.B <> Nil Then
        Begin
          If N^.B^.K = NK_DIGCONS Then
          Begin
            If N^.B^.B <> Nil Then T := RangeConstr(T, N^.B^.B);
          End
          Else If IsScalar(T) Then T := RangeConstr(T, N^.B)
          Else ErrorAt(N^.B^.Ln, N^.B^.Cl, 'contrainte d''intervalle sur un type non scalaire');
        End;
        SubtypeInd := T;
      End;
    NK_APPLY :
      Begin
        A := NewNode(NK_SUBIND, N^.Ln, N^.Cl);
        A^.A := N;
        SubtypeInd := SubtypeInd(A);
      End;
  Else
    E := Nil;
    SubtypeInd := TypeOfName(N, False);
  End;
End;

{ ---------------- types tableaux ---------------- }

Function IndexTypeOf(R : PNode) : LongInt;
Var T : LongInt;
Begin
  If R^.K = NK_BOXIDX Then Begin IndexTypeOf := TypeOfName(R^.A, False); Exit; End;
  If R^.K = NK_SUBIND Then Begin IndexTypeOf := TypeOfName(R^.A, False); Exit; End;
  T := TypeOfName(R, True);
  If T <> 0 Then Begin IndexTypeOf := T; Exit; End;
  T := RangeType(R);
  IndexTypeOf := T;
End;

Function ArrayTypeDef(N : PNode; Nm : LongInt) : LongInt;
Var T, D, ET, U : LongInt; R : PNode; Unc : Boolean;
Begin
  ArrayTypeDef := 0;
  ET := SubtypeInd(N^.A);
  If ET = 0 Then Exit;
  If IsArray(ET) And Not Ty^[FullOf(ET)]^.Constr Then
    ErrorAt(N^.A^.Ln, N^.A^.Cl, 'composant de type tableau non contraint');
  T := TypeNew(TK_ARRAY);
  Ty^[T]^.Name := Nm;
  Ty^[T]^.Elem := ET;
  Ty^[T]^.Align := 4; Ty^[T]^.Mem := M_ST;
  D := 0;
  Unc := False;
  R := N^.L;
  While R <> Nil Do
  Begin
    Inc(D);
    If D > MAX_DIM Then Begin ErrorAt(R^.Ln, R^.Cl, 'trop de dimensions'); Exit; End;
    Ty^[T]^.Idx[D] := IndexTypeOf(R);
    If Ty^[T]^.Idx[D] = 0 Then Exit;
    If Not IsDiscrete(Ty^[T]^.Idx[D]) Then ErrorAt(R^.Ln, R^.Cl, 'type d''indice discret attendu');
    If R^.K = NK_BOXIDX Then Unc := True;
    R := R^.Nx;
  End;
  Ty^[T]^.NDim := D;
  Ty^[T]^.Size := 8;
  ArrayTypeDef := T;
  If Unc Then Exit;
  { type contraint : type de base non contraint + sous-type contraint }
  U := T;
  Ty^[U]^.Name := 0;
  T := IndexConstr(U, N^.L, N^.Ln, N^.Cl);
  Ty^[T]^.Name := Nm;
  ArrayTypeDef := T;
End;

{ ---------------- types articles ---------------- }

Function AlignOf(T : LongInt) : LongInt;
Var A : LongInt;
Begin
  T := FullOf(T);
  A := Ty^[T]^.Align;
  If A <= 0 Then A := 4;
  If A > 4 Then A := 4;
  If Ty^[T]^.Kind In [TK_ARRAY, TK_RECORD] Then
  Begin
    If Ty^[T]^.Kind = TK_ARRAY Then A := AlignOf(Ty^[T]^.Elem) Else A := 4;
  End;
  AlignOf := A;
End;

Var
  RecOfs : LongInt;           { position courante dans l'article }
  RecDep : PComp;             { composant dependant (place a la fin) }

Function DiscrIndex(T : LongInt; Nm : LongInt) : LongInt;
Var C : PComp; I : LongInt;
Begin
  DiscrIndex := -1;
  C := Ty^[T]^.Comps; I := 0;
  While (C <> Nil) And (I < Ty^[T]^.NDiscr) Do
  Begin
    If C^.Name = Nm Then Begin DiscrIndex := I; Exit; End;
    C := C^.Next; Inc(I);
  End;
End;

Function CompByIdx(T, I : LongInt) : PComp;
Var C : PComp;
Begin
  C := Ty^[T]^.Comps;
  While (C <> Nil) And (I > 0) Do Begin C := C^.Next; Dec(I); End;
  CompByIdx := C;
End;

Procedure CompAppend(T : LongInt; C : PComp);
Var P : PComp;
Begin
  C^.Next := Nil;
  If Ty^[T]^.Comps = Nil Then Ty^[T]^.Comps := C
  Else
  Begin
    P := Ty^[T]^.Comps;
    While P^.Next <> Nil Do P := P^.Next;
    P^.Next := C;
  End;
End;

{ borne d'un tableau composant : discriminant (code) ou statique }
Function DepBound(RT : LongInt; X : PNode; Var Code : LongInt; Var V : Int64) : Boolean;
Var I : LongInt; C : PComp;
Begin
  DepBound := True;
  Code := 0; V := 0;
  If SInt(X, V) Then Exit;
  If X^.K = NK_ID Then
  Begin
    I := DiscrIndex(RT, X^.N);
    If I >= 0 Then
    Begin
      C := CompByIdx(RT, I);
      Code := (SizeOfT(C^.Ty) Shl 24) Or (C^.Ofs + 1);
      Exit;
    End;
  End;
  DepBound := False;
End;

Procedure RecComps(RT : LongInt; L : PNode; VarPart : LongInt; VarNode, VarList : PNode); Forward;

Procedure RecOneComp(RT : LongInt; X : PNode; VarPart : LongInt; VarNode, VarList : PNode);
Var T, A, Sz : LongInt; Nm, SI, Cn, R : PNode; C : PComp; DT : LongInt;
Begin
  { composant dont le sous-type depend d'un discriminant : String (1 .. N) }
  SI := X^.A;
  T := 0;
  If (SI^.K = NK_SUBIND) And (SI^.A^.K = NK_APPLY) And (SI^.B = Nil) Then
  Begin
    DT := TypeOfName(SI^.A^.A, True);
    If (DT <> 0) And IsArray(DT) And Not Ty^[FullOf(DT)]^.Constr Then
    Begin
      Cn := SI^.A^.L;
      R := Cn; If (R <> Nil) And (R^.K = NK_ASSOC) Then R := R^.A;
      If (R <> Nil) And (Cn^.Nx = Nil) And (R^.K = NK_RANGE) And
         (((R^.A^.K = NK_ID) And (DiscrIndex(RT, R^.A^.N) >= 0)) Or ((R^.B^.K = NK_ID) And (DiscrIndex(RT, R^.B^.N) >= 0))) Then
      Begin
        Nm := X^.L;
        While Nm <> Nil Do
        Begin
          New(C); FillChar(C^, SizeOf(TComp), 0);
          C^.Name := Nm^.N;
          C^.Ty := DT;
          C^.Dep := True;
          If Not DepBound(RT, R^.A, C^.DepLo, C^.DepLoV) Then ErrorAt(R^.Ln, R^.Cl, 'borne non statique');
          If Not DepBound(RT, R^.B, C^.DepHi, C^.DepHiV) Then ErrorAt(R^.Ln, R^.Cl, 'borne non statique');
          C^.Def := X^.B; C^.DefReg := CurReg;
          C^.VarPart := VarPart; C^.VarNode := VarNode; C^.VarList := VarList;
          If RecDep <> Nil Then ErrorAt(X^.Ln, X^.Cl, 'un seul composant d' + #130 + 'pendant des discriminants est pris en charge');
          RecDep := C;
          Ty^[RT]^.HasDep := True;
          CompAppend(RT, C);
          Nm := Nm^.Nx;
        End;
        Exit;
      End;
    End;
  End;
  T := SubtypeInd(SI);
  If T = 0 Then Exit;
  If IsArray(T) And Not StaticArr(T) Then
  Begin
    ErrorAt(X^.Ln, X^.Cl, 'composant de type tableau non contraint ou dynamique');
    Exit;
  End;
  If KindOf(T) = TK_RECORD Then
    If Ty^[FullOf(T)]^.HasDep And Not Ty^[FullOf(T)]^.DConstr And Not Ty^[FullOf(T)]^.DiscrDef Then
      ErrorAt(X^.Ln, X^.Cl, 'composant d''un type article non contraint');
  Sz := SizeOfT(T);
  A := AlignOf(T);
  Nm := X^.L;
  While Nm <> Nil Do
  Begin
    New(C); FillChar(C^, SizeOf(TComp), 0);
    C^.Name := Nm^.N;
    C^.Ty := T;
    RecOfs := (RecOfs + A - 1) And Not (A - 1);
    C^.Ofs := RecOfs;
    RecOfs := RecOfs + Sz;
    C^.Def := X^.B; C^.DefReg := CurReg;
    C^.VarPart := VarPart; C^.VarNode := VarNode; C^.VarList := VarList;
    CompAppend(RT, C);
    Nm := Nm^.Nx;
  End;
End;

Procedure RecComps(RT : LongInt; L : PNode; VarPart : LongInt; VarNode, VarList : PNode);
Var X, V : PNode; Start, MaxOfs, DI : LongInt;
Begin
  X := L;
  While X <> Nil Do
  Begin
    If X^.K = NK_COMP Then RecOneComp(RT, X, VarPart, VarNode, VarList)
    Else If X^.K = NK_VARPART Then
    Begin
      DI := DiscrIndex(RT, X^.N);
      If DI < 0 Then ErrorAt(X^.Ln, X^.Cl, '''' + DispOf(X^.N) + ''' n''est pas un discriminant');
      Ty^[RT]^.HasVar := True;
      Start := RecOfs; MaxOfs := RecOfs;
      V := X^.L;
      While V <> Nil Do
      Begin
        RecOfs := Start;
        RecComps(RT, V^.B, DI + 1, V, X);
        If RecOfs > MaxOfs Then MaxOfs := RecOfs;
        V := V^.Nx;
      End;
      RecOfs := MaxOfs;
    End;
    X := X^.Nx;
  End;
End;

{ taille d'un article pour des valeurs de discriminants }
Function RecSizeFor(T : LongInt; Var DV : Array Of Int64; Var DK : Array Of Boolean) : LongInt;
Var C : PComp; Sz, I : LongInt; Lo, Hi : Int64;
Begin
  T := FullOf(T);
  Sz := Ty^[T]^.FixSize;
  C := Ty^[T]^.Comps;
  While C <> Nil Do
  Begin
    If C^.Dep Then
    Begin
      Lo := C^.DepLoV; Hi := C^.DepHiV;
      If C^.DepLo <> 0 Then
      Begin
        I := 0;
        While (I < Ty^[T]^.NDiscr) And (CompByIdx(T, I)^.Ofs + 1 <> (C^.DepLo And $FFFFFF)) Do Inc(I);
        If (I < 8) And DK[I] Then Lo := DV[I];
      End;
      If C^.DepHi <> 0 Then
      Begin
        I := 0;
        While (I < Ty^[T]^.NDiscr) And (CompByIdx(T, I)^.Ofs + 1 <> (C^.DepHi And $FFFFFF)) Do Inc(I);
        If (I < 8) And DK[I] Then Hi := DV[I];
      End;
      If Hi >= Lo Then Sz := Sz + (Hi - Lo + 1) * ElemSize(C^.Ty);
    End;
    C := C^.Next;
  End;
  RecSizeFor := (Sz + 3) And Not 3;
End;

Procedure FinishRecord(RT : LongInt);
Var I : LongInt; DV : Array[0..7] Of Int64; DK : Array[0..7] Of Boolean; C : PComp; V : TSVal;
Begin
  If RecDep <> Nil Then
  Begin
    RecOfs := (RecOfs + 3) And Not 3;
    RecDep^.Ofs := RecOfs;
  End;
  RecDep := Nil;
  Ty^[RT]^.FixSize := (RecOfs + 3) And Not 3;
  Ty^[RT]^.Size := Ty^[RT]^.FixSize;
  If Ty^[RT]^.Size = 0 Then Ty^[RT]^.Size := 4;
  Ty^[RT]^.Align := 4; Ty^[RT]^.Mem := M_ST;
  If Ty^[RT]^.HasDep Then
  Begin
    { taille pour les valeurs par defaut des discriminants }
    For I := 0 To 7 Do DK[I] := False;
    If Ty^[RT]^.DiscrDef Then
    Begin
      C := Ty^[RT]^.Comps; I := 0;
      While (C <> Nil) And (I < Ty^[RT]^.NDiscr) Do
      Begin
        If (C^.Def <> Nil) And StaticEval(C^.Def, V) And (V.K = SV_INT) And (I < 8) Then Begin DV[I] := V.I; DK[I] := True; End;
        C := C^.Next; Inc(I);
      End;
      Ty^[RT]^.Size := RecSizeFor(RT, DV, DK);
      Ty^[RT]^.DynSize := False;
    End
    Else Ty^[RT]^.DynSize := True;
  End;
End;

{ discriminants -> premiers composants }
Procedure RecDiscrs(RT : LongInt; L : PNode);
Var D, Nm : PNode; T : LongInt; C : PComp;
Begin
  D := L;
  While D <> Nil Do
  Begin
    T := SubtypeInd(D^.A);
    If (T <> 0) And Not IsDiscrete(T) And (KindOf(T) <> TK_ACCESS) Then ErrorAt(D^.Ln, D^.Cl, 'discriminant de type discret attendu');
    Nm := D^.L;
    While Nm <> Nil Do
    Begin
      New(C); FillChar(C^, SizeOf(TComp), 0);
      C^.Name := Nm^.N; C^.Ty := T; C^.IsDiscr := True;
      RecOfs := (RecOfs + 3) And Not 3;
      C^.Ofs := RecOfs;
      RecOfs := RecOfs + SizeOfT(T);
      C^.Def := D^.B; C^.DefReg := CurReg;
      If D^.B <> Nil Then Ty^[RT]^.DiscrDef := True;
      CompAppend(RT, C);
      Inc(Ty^[RT]^.NDiscr);
      Nm := Nm^.Nx;
    End;
    D := D^.Nx;
  End;
End;

{ copie des composants du parent (derivation) }
Procedure CopyComps(RT, PT : LongInt);
Var C, N : PComp;
Begin
  C := Ty^[FullOf(PT)]^.Comps;
  While C <> Nil Do
  Begin
    New(N);
    N^ := C^;
    CompAppend(RT, N);
    C := C^.Next;
  End;
End;

{ heritage des operations primitives d'un type etiquete (ou non) }
Procedure InheritPrims(T, PT : LongInt);
Var K, I : LongInt; E, NE : PEnt; S : PSubInfo; PB : LongInt;
Begin
  PT := BaseOf(PT);
  PB := PT;
  Ty^[T]^.NPrim := Ty^[PT]^.NPrim;
  For K := 0 To Ty^[PT]^.NPrim - 1 Do
  Begin
    E := PrimGet(PT, K);
    If E = Nil Then Continue;
    NE := DeclEnt(EK_SUB, E^.Name, E^.Ln, E^.Cl);
    New(S);
    S^ := E^.Sub^;
    GetMem(S^.P, SizeOf(TParam) * (S^.NP + 1));
    If S^.NP > 0 Then Move(E^.Sub^.P^[0], S^.P^[0], SizeOf(TParam) * S^.NP);
    For I := 0 To S^.NP - 1 Do
    Begin
      If BaseOf(S^.P^[I].Ty) = PB Then S^.P^[I].Ty := T
      Else If (KindOf(S^.P^[I].Ty) = TK_ACCESS) And Ty^[FullOf(S^.P^[I].Ty)]^.AccAnon And (BaseOf(Ty^[FullOf(S^.P^[I].Ty)]^.Desig) = PB) Then
        S^.P^[I].Ty := AnonAccess(T);
    End;
    If S^.IsFunc And (BaseOf(S^.RetTy) = PB) Then S^.RetTy := T;
    S^.Alias := E;
    S^.CtlTy := T;
    NE^.Sub := S;
    NE^.Decl := E^.Decl;
    PrimSet(T, K, NE);
  End;
End;

{ ---------------- declaration de type ---------------- }

Function EnumTypeDef(N : PNode; Nm : LongInt) : LongInt;
Var T, I, K : LongInt; X : PNode; E : PEnt;
Begin
  K := ListLen(N^.L);
  T := MkEnum('', K);
  Ty^[T]^.Name := Nm;
  GetMem(Ty^[T]^.Lits, 4 * K + 4);
  I := 0;
  X := N^.L;
  While X <> Nil Do
  Begin
    If X^.K = NK_CHAR Then Ty^[T]^.Lits^[I] := NameId('''' + Chr(X^.IV And 255) + '''')
    Else Ty^[T]^.Lits^[I] := X^.N;
    E := NewEnt(EK_ENUMLIT, Ty^[T]^.Lits^[I], CurReg);
    E^.Ty := T; E^.IV := I; E^.HasVal := True; E^.Ln := X^.Ln; E^.Cl := X^.Cl;
    E^.Priv := DeclPriv;
    Inc(I);
    X := X^.Nx;
  End;
  EnumTypeDef := T;
End;

Function IntTypeDef(N : PNode; Nm : LongInt) : LongInt;
Var T, B : LongInt; Lo, Hi : Int64;
Begin
  IntTypeDef := 0;
  If Not (SInt(N^.A, Lo) And SInt(N^.B, Hi)) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 'bornes statiques attendues');
    Exit;
  End;
  { type de base anonyme (T'Base) de 32 ou 64 bits, puis le premier
    sous-type contraint : les operations rendent T'Base, et l'affectation
    a T controle l'intervalle }
  If (Lo >= -2147483647 - 1) And (Hi <= 2147483647) Then B := MkScalar(TK_INT, 'X', 4, M_I4, -2147483647 - 1, 2147483647)
  Else B := MkScalar(TK_INT, 'X', 8, M_I8, Int64($8000000000000000), Int64($7FFFFFFFFFFFFFFF));
  Ty^[B]^.Name := Nm;
  T := TypeCopy(B);
  Ty^[T]^.Base := B;
  Ty^[T]^.Lo.V := Lo; Ty^[T]^.Hi.V := Hi;
  Ty^[T]^.Name := Nm;
  IntTypeDef := T;
End;

Function ModTypeDef(N : PNode; Nm : LongInt) : LongInt;
Var T : LongInt; M : Int64; V : TSVal;
Begin
  ModTypeDef := 0;
  If Not StaticEval(N^.A, V) Or (V.K <> SV_INT) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 'modulo statique attendu');
    Exit;
  End;
  M := V.I;
  If M = 0 Then M := 0;
  If (M > 0) And (M <= 256) Then T := MkScalar(TK_MOD, 'X', 1, M_U1, 0, M - 1)
  Else If (M > 0) And (M <= 65536) Then T := MkScalar(TK_MOD, 'X', 2, M_U2, 0, M - 1)
  Else If (M > 0) And (M <= 4294967296) Then T := MkScalar(TK_MOD, 'X', 4, M_I4, 0, M - 1)
  Else T := MkScalar(TK_MOD, 'X', 8, M_I8, 0, -1);
  Ty^[T]^.Modulus := M;
  Ty^[T]^.Name := Nm;
  If Ty^[T]^.Size < 4 Then Begin Ty^[T]^.Align := Ty^[T]^.Size; End;
  ModTypeDef := T;
End;

Function FloatTypeDef(N : PNode; Nm : LongInt) : LongInt;
Var T, D : LongInt; X, Y : Double; V : TSVal;
Begin
  D := 15;
  If StaticEval(N^.A, V) And (V.K = SV_INT) Then D := V.I;
  If D <= 6 Then T := MkFloat('X', M_R4, D) Else T := MkFloat('X', M_R8, D);
  If D > 18 Then ErrorAt(N^.Ln, N^.Cl, 'pr' + #130 + 'cision trop grande (18 chiffres au plus)');
  Ty^[T]^.Name := Nm;
  If N^.B <> Nil Then
  Begin
    If (N^.B^.K = NK_RANGE) And SReal(N^.B^.A, X) And SReal(N^.B^.B, Y) Then
    Begin
      Ty^[T]^.LoF := X; Ty^[T]^.HiF := Y; Ty^[T]^.HasRange := True;
    End;
  End;
  FloatTypeDef := T;
End;

Function FixedTypeDef(N : PNode; Nm : LongInt) : LongInt;
Var T, D : LongInt; Dl, X, Y, P : Double; V : TSVal;
Begin
  T := TypeNew(TK_FIXED);
  Ty^[T]^.Name := Nm;
  Ty^[T]^.Size := 8; Ty^[T]^.Mem := M_R8; Ty^[T]^.Align := 4;
  Dl := 0.01;
  If SReal(N^.A, X) Then Dl := X;
  Ty^[T]^.Delta := Dl;
  Ty^[T]^.Small := Dl;
  Ty^[T]^.Digits := 15;
  Ty^[T]^.LoF := -1.0E15; Ty^[T]^.HiF := 1.0E15;
  If (N^.C <> Nil) And StaticEval(N^.C, V) And (V.K = SV_INT) Then
  Begin
    D := V.I;
    Ty^[T]^.Digits := D;
    P := 1; While D > 0 Do Begin P := P * 10; Dec(D); End;
    Ty^[T]^.HiF := (P - 1) * Dl; Ty^[T]^.LoF := -(P - 1) * Dl;
    Ty^[T]^.HasRange := True;
  End;
  If (N^.B <> Nil) And (N^.B^.K = NK_RANGE) And SReal(N^.B^.A, X) And SReal(N^.B^.B, Y) Then
  Begin
    Ty^[T]^.LoF := X; Ty^[T]^.HiF := Y; Ty^[T]^.HasRange := True;
  End;
  FixedTypeDef := T;
End;

Function AccTypeDef(N : PNode; Nm : LongInt) : LongInt;
Var A, T : LongInt;
Begin
  If N^.K = NK_TD_ACCSUB Then
  Begin
    A := TypeNew(TK_ACCSUB);
    Ty^[A]^.Size := 8; Ty^[A]^.Mem := M_I8; Ty^[A]^.Align := 4;
    Ty^[A]^.Prof := SubInfoOf(N^.A, 0);
    Ty^[A]^.Name := Nm;
    AccTypeDef := A;
    Exit;
  End;
  T := SubtypeInd(N^.A);
  A := TypeNew(TK_ACCESS);
  Ty^[A]^.Desig := T; Ty^[A]^.Size := 4; Ty^[A]^.Mem := M_I4; Ty^[A]^.Align := 4;
  Ty^[A]^.AccAll := N^.F And 1 <> 0;
  Ty^[A]^.AccConst := N^.F And 2 <> 0;
  Ty^[A]^.Name := Nm;
  AccTypeDef := A;
End;

{ remplit l'article RT (deja cree) : discriminants + composants }
Procedure RecordFill(RT : LongInt; Discr, Def : PNode; PT : LongInt);
Begin
  RecOfs := 0; RecDep := Nil;
  If PT <> 0 Then
  Begin
    { extension : composants du parent }
    RecOfs := Ty^[FullOf(PT)]^.FixSize;
    If Ty^[FullOf(PT)]^.HasDep Then ErrorAt(Def^.Ln, Def^.Cl, 'extension d''un type de taille variable non prise en charge');
  End
  Else
  Begin
    If Ty^[RT]^.Tagged Then RecOfs := 4;
    RecDiscrs(RT, Discr);
  End;
  If (Def <> Nil) And (Def^.K = NK_TD_RECORD) Then RecComps(RT, Def^.L, 0, Nil, Nil);
  FinishRecord(RT);
End;

Function RecTypeNew(Nm : LongInt; Fl : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := TypeNew(TK_RECORD);
  Ty^[T]^.Name := Nm;
  Ty^[T]^.Tagged := Fl And 1 <> 0;
  Ty^[T]^.Limited := Fl And 2 <> 0;
  Ty^[T]^.Abstr := Fl And 4 <> 0;
  Ty^[T]^.Region := CurReg;
  Ty^[T]^.Align := 4; Ty^[T]^.Mem := M_ST;
  If Ty^[T]^.Tagged Then Begin Ty^[T]^.Size := 4; Ty^[T]^.FixSize := 4; End;
  RecTypeNew := T;
End;

Function DerivedTypeDef(N : PNode; Nm : LongInt; Discr : PNode; Into : LongInt) : LongInt;
Var PT, T, PB : LongInt;
Begin
  DerivedTypeDef := 0;
  PT := SubtypeInd(N^.A);
  If PT = 0 Then Exit;
  PB := FullOf(PT);
  If IsTagged(PT) Or (N^.B <> Nil) Or (N^.F And 1 <> 0) Then
  Begin
    If Not IsTagged(PT) Then Begin ErrorAt(N^.Ln, N^.Cl, 'extension d''un type non ' + #130 + 'tiquet' + #130); Exit; End;
    If Into <> 0 Then T := Into
    Else
    Begin
      T := RecTypeNew(Nm, 1);
      Ty^[T]^.Parent := BaseOf(PT);
      Ty^[T]^.Limited := Ty^[BaseOf(PT)]^.Limited;
      Ty^[T]^.Abstr := N^.F And 2 <> 0;
      Ty^[T]^.NDiscr := Ty^[BaseOf(PT)]^.NDiscr;
      Ty^[T]^.DiscrDef := Ty^[BaseOf(PT)]^.DiscrDef;
      CopyComps(T, PT);
      InheritPrims(T, PT);
    End;
    RecOfs := Ty^[BaseOf(PT)]^.FixSize; RecDep := Nil;
    If (N^.B <> Nil) And (N^.B^.K = NK_TD_RECORD) Then RecComps(T, N^.B^.L, 0, Nil, Nil);
    FinishRecord(T);
    DTOf(T);
    DerivedTypeDef := T;
    Exit;
  End;
  { derivation simple : copie du type, nouvelle identite }
  T := TypeCopy(PB);
  Ty^[T]^.Base := T;
  Ty^[T]^.Parent := BaseOf(PT);
  Ty^[T]^.Name := Nm;
  Ty^[T]^.EnumTab := 0; Ty^[T]^.UView := 0;
  Ty^[T]^.Region := CurReg;
  If Ty^[T]^.Kind = TK_RECORD Then
  Begin
    Ty^[T]^.Comps := Nil;
    CopyComps(T, PB);
  End;
  If (Ty^[T]^.Kind = TK_ARRAY) And Ty^[T]^.Constr Then
  Begin
    { le type de base derive est non contraint ; T en est un sous-type }
    PB := TypeCopy(BaseOf(PT));
    Ty^[PB]^.Base := PB; Ty^[PB]^.Name := 0;
    Ty^[T]^.Base := PB;
  End;
  If Ty^[T]^.Kind = TK_ENUM Then
  Begin
    { litteraux derives }
    For PB := 0 To Ty^[T]^.NLits - 1 Do
      If Ty^[T]^.Lits <> Nil Then
      Begin
        With NewEnt(EK_ENUMLIT, Ty^[T]^.Lits^[PB], CurReg)^ Do Begin Ty := T; IV := PB; HasVal := True; End;
      End;
  End;
  InheritPrims(T, PT);
  If N^.Op = 0 Then ;
  DerivedTypeDef := T;
End;

{ declaration precedente incomplete ou privee du meme nom }
Function PrevPartial(Nm : LongInt) : PEnt;
Var E : PEnt; R : PRegion;
Begin
  PrevPartial := Nil;
  R := CurReg;
  E := FindIn(R, Nm);
  If (E = Nil) And (R^.Kind = RK_PKGBODY) And (R^.Spec <> Nil) Then E := FindIn(R^.Spec, Nm);
  If (E = Nil) Or (E^.Kind <> EK_TYPE) Then Exit;
  If (KindOf(E^.Ty) = TK_PRIVATE) And (Ty^[E^.Ty]^.Full = 0) Then PrevPartial := E
  Else If (Ty^[E^.Ty]^.Kind = TK_RECORD) And Ty^[E^.Ty]^.Incomplete Then PrevPartial := E;
End;

Procedure GenTypeDecl(N : PNode);
Var D : PNode; T, Nm : LongInt; E, PE : PEnt; Into : LongInt;
Begin
  Nm := N^.N;
  D := N^.A;
  PE := PrevPartial(Nm);
  Into := 0;
  If (PE <> Nil) And (Ty^[PE^.Ty]^.Kind = TK_RECORD) And Ty^[PE^.Ty]^.Incomplete Then Into := PE^.Ty;
  If (D^.K = NK_INCOMPLETE) Or (D^.K = NK_TD_PRIVATE) Then
  Begin
    If PE <> Nil Then Begin ErrorAt(N^.Ln, N^.Cl, 'type ''' + DispOf(Nm) + ''' d' + #130 + 'j' + #133 + ' d' + #130 + 'clar' + #130); Exit; End;
    If (D^.K = NK_TD_PRIVATE) And (D^.F And 1 <> 0) Then
    Begin
      { prive etiquete : article rempli par la declaration complete }
      T := RecTypeNew(Nm, D^.F);
      Ty^[T]^.Incomplete := True;
      RecOfs := 4; RecDep := Nil;
      RecDiscrs(T, N^.L);
      FinishRecord(T);
      DTOf(T);
    End
    Else
    Begin
      T := TypeNew(TK_PRIVATE);
      Ty^[T]^.Name := Nm;
      Ty^[T]^.Incomplete := D^.K = NK_INCOMPLETE;
      Ty^[T]^.Tagged := (D^.F And 1 <> 0);
      Ty^[T]^.Limited := D^.F And 2 <> 0;
      Ty^[T]^.Size := 4; Ty^[T]^.Mem := M_I4; Ty^[T]^.Align := 4;
    End;
    E := DeclEnt(EK_TYPE, Nm, N^.Ln, N^.Cl);
    E^.Ty := T;
    Ty^[T]^.Ent := E;
    Ty^[T]^.Decl := N;
    Exit;
  End;
  If (D^.K = NK_TD_DERIVED) And (D^.F And 1 <> 0) And (PE = Nil) Then
  Begin
    { extension privee : article derive, complete plus tard }
    T := DerivedTypeDef(D, Nm, N^.L, 0);
    If T = 0 Then Exit;
    Ty^[T]^.Incomplete := True;
    E := DeclEnt(EK_TYPE, Nm, N^.Ln, N^.Cl);
    E^.Ty := T; Ty^[T]^.Ent := E; Ty^[T]^.Decl := N;
    Exit;
  End;
  T := 0;
  Case D^.K Of
    NK_TD_ENUM : T := EnumTypeDef(D, Nm);
    NK_TD_INT : T := IntTypeDef(D, Nm);
    NK_TD_MOD : T := ModTypeDef(D, Nm);
    NK_TD_FLOAT : T := FloatTypeDef(D, Nm);
    NK_TD_FIXED : T := FixedTypeDef(D, Nm);
    NK_TD_ARRAY : T := ArrayTypeDef(D, Nm);
    NK_TD_ACCESS, NK_TD_ACCSUB : T := AccTypeDef(D, Nm);
    NK_TD_RECORD :
      Begin
        If Into <> 0 Then
        Begin
          T := Into;
          Ty^[T]^.Comps := Nil; Ty^[T]^.NDiscr := 0;
          Ty^[T]^.Limited := Ty^[T]^.Limited Or (D^.F And 2 <> 0);
          RecordFill(T, N^.L, D, 0);
        End
        Else
        Begin
          T := RecTypeNew(Nm, D^.F);
          Ty^[T]^.Decl := N;
          RecordFill(T, N^.L, D, 0);
        End;
        If Ty^[T]^.Tagged Then DTOf(T);
      End;
    NK_TD_DERIVED : T := DerivedTypeDef(D, Nm, N^.L, Into);
    NK_TD_INTERFACE :
      Begin
        T := RecTypeNew(Nm, 1 Or 4);
        Ty^[T]^.IsIface := True;
        FinishRecord(T);
        DTOf(T);
      End;
  Else
    ErrorAt(D^.Ln, D^.Cl, 'd' + #130 + 'finition de type non prise en charge');
  End;
  If T = 0 Then Exit;
  Ty^[T]^.Region := CurReg;
  If Ty^[T]^.Decl = Nil Then Ty^[T]^.Decl := N;
  If Into <> 0 Then
  Begin
    Ty^[T]^.Incomplete := False;
    Exit;
  End;
  If PE <> Nil Then
  Begin
    Ty^[PE^.Ty]^.Full := T;
    Ty^[PE^.Ty]^.Incomplete := False;
    If Ty^[T]^.Ent = Nil Then Ty^[T]^.Ent := PE;
    Exit;
  End;
  E := DeclEnt(EK_TYPE, Nm, N^.Ln, N^.Cl);
  E^.Ty := T;
  If Ty^[T]^.Ent = Nil Then Ty^[T]^.Ent := E;
End;

Procedure GenSubtypeDecl(N : PNode);
Var T, S : LongInt; E : PEnt;
Begin
  T := SubtypeInd(N^.A);
  If T = 0 Then Exit;
  If Ty^[T]^.Name = 0 Then S := T
  Else
  Begin
    S := NewSubtypeOf(T);
    Ty^[S]^.Base := Ty^[FullOf(T)]^.Base;
  End;
  Ty^[S]^.Name := N^.N;
  E := DeclEnt(EK_TYPE, N^.N, N^.Ln, N^.Cl);
  E^.Ty := S;
  If Ty^[S]^.Ent = Nil Then Ty^[S]^.Ent := E;
End;

{ ---------------- objets ---------------- }

Function NeedsInit(T : LongInt) : Boolean;
Var C : PComp;
Begin
  NeedsInit := False;
  T := FullOf(T);
  If T <= 0 Then Exit;
  Case Ty^[T]^.Kind Of
    TK_RECORD :
      Begin
        If Ty^[T]^.Tagged Or (Ty^[T]^.NDiscr > 0) Then Begin NeedsInit := True; Exit; End;
        C := Ty^[T]^.Comps;
        While C <> Nil Do
        Begin
          If (C^.Def <> Nil) Or NeedsInit(C^.Ty) Then Begin NeedsInit := True; Exit; End;
          C := C^.Next;
        End;
      End;
    TK_ARRAY : NeedsInit := NeedsInit(Ty^[T]^.Elem);
    TK_TASK, TK_PROT : NeedsInit := True;
  End;
End;

{ initialisation par defaut de l'objet dont l'adresse est dans la case AddrSlot (niveau courant) }
Procedure InitObj(T : LongInt; AddrSlot : LongInt);
Var C : PComp; I, K, Tmp, LTop, ES, Cnt, PSlot : LongInt; P : PType; A : PNode;
    DV : Array[0..7] Of Int64; DK : Array[0..7] Of Boolean; L : TLoc; V : TSVal;
    Saved : TChainSave; R : PRegion;
Begin
  If NoEmit > 0 Then Exit;
  T := FullOf(T);
  If T <= 0 Then Exit;
  P := Ty^[T];
  If P^.Kind = TK_ARRAY Then
  Begin
    If Not NeedsInit(P^.Elem) Or Not StaticArr(T) Then Exit;
    ES := SizeOfT(P^.Elem);
    Cnt := P^.Size Div ES;
    PSlot := LocalAlloc(4, 4); K := LocalAlloc(4, 4);
    Emit(IR_LDLOC, AddrSlot, M_I4, 4); Emit(IR_STLOC, PSlot, M_I4, 4);
    Emit(IR_PUSHI, Cnt, 0, 0); Emit(IR_STLOC, K, M_I4, 4);
    LTop := NewLabel; Tmp := NewLabel;
    EmitLabel(LTop);
    Emit(IR_LDLOC, K, M_I4, 4); Emit(IR_PUSHI, 0, 0, 0);
    Emit4(IR_JCMP, Tmp, CC_LE, OK_I4, 0);
    InitObj(P^.Elem, PSlot);
    Emit(IR_LDLOC, PSlot, M_I4, 4); Emit(IR_ADDI, ES, 0, 0); Emit(IR_STLOC, PSlot, M_I4, 4);
    Emit(IR_LDLOC, K, M_I4, 4); Emit(IR_ADDI, -1, 0, 0); Emit(IR_STLOC, K, M_I4, 4);
    Emit(IR_JMP, LTop, 0, 0);
    EmitLabel(Tmp);
    Exit;
  End;
  If P^.Kind <> TK_RECORD Then Exit;
  { etiquette }
  If P^.Tagged Then
  Begin
    Emit(IR_LDLOC, AddrSlot, M_I4, 4);
    Emit(IR_PUSHDATA, DTOf(T), 0, 0);
    Emit(IR_STIND, 0, M_I4, 4);
  End;
  { discriminants : contrainte du sous-type, sinon valeur par defaut }
  For I := 0 To 7 Do DK[I] := False;
  C := P^.Comps; I := 0;
  A := P^.Decl;
  If (A <> Nil) And Not P^.DConstr Then A := Nil;
  While (C <> Nil) And (I < P^.NDiscr) Do
  Begin
    If P^.DConstr And (I < 8) And P^.DSt[I] Then
    Begin
      Emit(IR_LDLOC, AddrSlot, M_I4, 4);
      If C^.Ofs <> 0 Then Emit(IR_ADDI, C^.Ofs, 0, 0);
      PushInt(P^.DVal[I], C^.Ty);
      Emit(IR_STIND, 0, MemOf(C^.Ty), MemSize(MemOf(C^.Ty), SizeOfT(C^.Ty)));
      DV[I] := P^.DVal[I]; DK[I] := True;
    End
    Else If P^.DConstr And (A <> Nil) Then
    Begin
      { valeur dynamique : expression de la contrainte (positionnelle) }
      K := 0; A := P^.Decl;
      While (A <> Nil) And (K < I) Do Begin A := A^.Nx; Inc(K); End;
      If A <> Nil Then
      Begin
        Emit(IR_LDLOC, AddrSlot, M_I4, 4);
        If C^.Ofs <> 0 Then Emit(IR_ADDI, C^.Ofs, 0, 0);
        If A^.K = NK_ASSOC Then StoreTo(C^.Ty, A^.A, A^.Ln, A^.Cl) Else StoreTo(C^.Ty, A, A^.Ln, A^.Cl);
      End;
      A := P^.Decl;
    End
    Else If C^.Def <> Nil Then
    Begin
      Emit(IR_LDLOC, AddrSlot, M_I4, 4);
      If C^.Ofs <> 0 Then Emit(IR_ADDI, C^.Ofs, 0, 0);
      StoreCompDef(C^.Ty, C, C^.Def^.Ln, C^.Def^.Cl);
      If StaticEval(C^.Def, V) And (V.K = SV_INT) And (I < 8) Then Begin DV[I] := V.I; DK[I] := True; End;
    End;
    C := C^.Next; Inc(I);
  End;
  { autres composants }
  While C <> Nil Do
  Begin
    If CompActive(C, DV, DK) Then
    Begin
      If C^.Def <> Nil Then
      Begin
        R := PRegion(C^.DefReg);
        Emit(IR_LDLOC, AddrSlot, M_I4, 4);
        FillChar(L, SizeOf(L), 0);
        CompLoc(T, C, L);
        If IsArray(C^.Ty) Then FatLoc(L);
        StoreCompDef(C^.Ty, C, C^.Def^.Ln, C^.Def^.Cl);
        If R = Nil Then ;
      End
      Else If NeedsInit(C^.Ty) And Not C^.Dep Then
      Begin
        Tmp := LocalAlloc(4, 4);
        Emit(IR_LDLOC, AddrSlot, M_I4, 4);
        If C^.Ofs <> 0 Then Emit(IR_ADDI, C^.Ofs, 0, 0);
        Emit(IR_STLOC, Tmp, M_I4, 4);
        InitObj(C^.Ty, Tmp);
      End;
    End;
    C := C^.Next;
  End;
  If Saved.N = 0 Then ;
End;

{ objet : adresse (ou gras) de l'objet sur la pile }
Procedure PushObjRef(E : PEnt);
Begin
  If E^.FatSlot Then LoadSlot(E^.Lev, E^.Ofs, M_I8, 8)
  Else If E^.ByRef Then LoadSlot(E^.Lev, E^.Ofs, M_I4, 4)
  Else
  Begin
    PushSlotAddr(E^.Lev, E^.Ofs);
    If IsArray(E^.Ty) Then MakeFat(E^.Ty);
  End;
End;

Procedure GenObjDecl(N : PNode);
Var T, VT, Tmp, ES, ND : LongInt; Nm : PNode; E : PEnt; V : TSVal; IsC, Dyn, Lib : Boolean;
Begin
  If N^.A = Nil Then Exit;
  If TaskObjDecl(N) Then Exit;
  If N^.A^.K = NK_TD_ARRAY Then T := ArrayTypeDef(N^.A, 0) Else T := SubtypeInd(N^.A);
  If T = 0 Then Exit;
  IsC := N^.F And 1 <> 0;
  Lib := CurReg^.FLev = 0;
  If IsC And (N^.B = Nil) And Not (CurReg^.Kind In [RK_PKG]) Then
    ErrorAt(N^.Ln, N^.Cl, 'constante sans valeur');
  If Ty^[FullOf(T)]^.Abstr And (KindOf(T) = TK_RECORD) Then ErrorAt(N^.Ln, N^.Cl, 'objet d''un type abstrait');
  If KindOf(T) In [TK_TASK, TK_PROT] Then
  Begin
    Nm := N^.L;
    While Nm <> Nil Do
    Begin
      E := DeclEnt(EK_VAR, Nm^.N, Nm^.Ln, Nm^.Cl);
      E^.Ty := T;
      ObjAlloc(E, SizeOfT(T), 4);
      Tmp := LocalAlloc(4, 4);
      PushSlotAddr(E^.Lev, E^.Ofs);
      Emit(IR_STLOC, Tmp, M_I4, 4);
      InitObj(T, Tmp);
      Nm := Nm^.Nx;
    End;
    Exit;
  End;
  Nm := N^.L;
  While Nm <> Nil Do
  Begin
    Inc(Epoch);
    E := Nil;
    If IsC And (N^.B = Nil) Then
    Begin
      { constante differee : completee dans la partie privee }
      E := DeclEnt(EK_CONST, Nm^.N, Nm^.Ln, Nm^.Cl);
      E^.Ty := T; E^.IsConst := True; E^.Decl := N;
      Nm := Nm^.Nx;
      Continue;
    End;
    If IsC Then
    Begin
      E := FindIn(CurReg, Nm^.N);
      While (E <> Nil) And Not ((E^.Name = Nm^.N) And (E^.Region = CurReg) And (E^.Kind = EK_CONST)
        And (E^.Decl <> Nil) And (E^.Decl^.B = Nil)) Do E := E^.HNext;
    End;
    If E <> Nil Then { completion d'une constante differee }
    Else If IsC Then E := DeclEnt(EK_CONST, Nm^.N, Nm^.Ln, Nm^.Cl) Else E := DeclEnt(EK_VAR, Nm^.N, Nm^.Ln, Nm^.Cl);
    E^.Ty := T;
    E^.IsConst := IsC;
    E^.Aliased := N^.F And 2 <> 0;
    E^.Decl := N;
    { constante scalaire statique : sans case }
    If IsC And (N^.B <> Nil) And IsScalar(T) And Not E^.Aliased And StaticEval(N^.B, V) And (V.K <> SV_STR) Then
    Begin
      E^.HasVal := True;
      If V.K = SV_REAL Then E^.FV := V.R Else Begin E^.IV := V.I; E^.FV := V.I; End;
      If IsReal(T) And (V.K = SV_INT) Then E^.FV := V.I;
      E^.Lev := -2;
      If IsDiscrete(T) And Not NoChecks Then
        If ScalarBounds(T, V.I, V.I) Then ;
      Nm := Nm^.Nx;
      Continue;
    End;
    If IsArray(T) Then
    Begin
      Dyn := Not StaticArr(T);
      ND := Ty^[FullOf(T)]^.NDim;
      ES := ElemSize(T);
      If Dyn Then
      Begin
        E^.FatSlot := True;
        ObjAlloc(E, 8, 4);
        If NoEmit = 0 Then
        Begin
          If Not Ty^[FullOf(T)]^.Constr Then
          Begin
            { tableau non contraint : bornes de la valeur initiale }
            If N^.B = Nil Then Begin ErrorAt(N^.Ln, N^.Cl, 'objet d''un type tableau non contraint sans valeur initiale'); Nm := Nm^.Nx; Continue; End;
            VT := Expr(N^.B, T);
            If VT <> 0 Then
            Begin
              If Not Covers(T, VT) Then ErrorAt(N^.B^.Ln, N^.B^.Cl, 'type incompatible : ' + TypeName(T) + ' attendu, ' + TypeName(VT) + ' trouv' + #130);
              Emit(IR_PUSHI, ND, 0, 0);
              Emit(IR_PUSHI, ES, 0, 0);
              Emit(IR_PUSHI, Ord(Lib), 0, 0);
              CallLibIR('Obj_Copy_Arr', VK_I8);
              StoreSlot(E^.Lev, E^.Ofs, M_I8, 8);
            End;
          End
          Else
          Begin
            PushBounds(T);
            Emit(IR_PUSHI, ND, 0, 0);
            Emit(IR_PUSHI, ES, 0, 0);
            Emit(IR_PUSHI, Ord(Lib), 0, 0);
            CallLibIR('Obj_Arr', VK_I8);
            StoreSlot(E^.Lev, E^.Ofs, M_I8, 8);
            If N^.B <> Nil Then
            Begin
              LoadSlot(E^.Lev, E^.Ofs, M_I8, 8);
              StoreTo(T, N^.B, N^.B^.Ln, N^.B^.Cl);
            End;
          End;
        End;
      End
      Else
      Begin
        ObjAlloc(E, Ty^[FullOf(T)]^.Size, 4);
        If NoEmit = 0 Then
        Begin
          If N^.B <> Nil Then
          Begin
            PushSlotAddr(E^.Lev, E^.Ofs);
            MakeFat(T);
            StoreTo(T, N^.B, N^.B^.Ln, N^.B^.Cl);
          End
          Else
          Begin
            PushSlotAddr(E^.Lev, E^.Ofs);
            Emit(IR_MEMZERO, Ty^[FullOf(T)]^.Size, 0, 0);
            If NeedsInit(T) Then
            Begin
              Tmp := LocalAlloc(4, 4);
              PushSlotAddr(E^.Lev, E^.Ofs);
              Emit(IR_STLOC, Tmp, M_I4, 4);
              InitObj(T, Tmp);
            End;
          End;
        End;
      End;
    End
    Else If IsComposite(T) Then
    Begin
      If IsClass(T) Then
      Begin
        { objet classe : copie de la valeur initiale (taille d'apres l'etiquette) }
        E^.ByRef := True;
        ObjAlloc(E, 4, 4);
        If N^.B = Nil Then ErrorAt(N^.Ln, N^.Cl, 'objet de type classe sans valeur initiale')
        Else If NoEmit = 0 Then
        Begin
          VT := Expr(N^.B, T);
          If VT <> 0 Then
          Begin
            If Not Covers(T, VT) Then ErrorAt(N^.B^.Ln, N^.B^.Cl, 'type incompatible : ' + TypeName(T) + ' attendu, ' + TypeName(VT) + ' trouv' + #130);
            Emit(IR_PUSHI, Ord(Lib), 0, 0);
            CallLibIR('Obj_Copy_Rec', VK_I4);
            StoreSlot(E^.Lev, E^.Ofs, M_I4, 4);
          End;
        End;
      End
      Else If Not StaticSize(T) Then
      Begin
        ErrorAt(N^.Ln, N^.Cl, 'objet d''un type article de taille variable non contraint');
      End
      Else
      Begin
        ObjAlloc(E, SizeOfT(T), 4);
        If NoEmit = 0 Then
        Begin
          If N^.B <> Nil Then
          Begin
            PushSlotAddr(E^.Lev, E^.Ofs);
            StoreTo(T, N^.B, N^.B^.Ln, N^.B^.Cl);
          End
          Else
          Begin
            PushSlotAddr(E^.Lev, E^.Ofs);
            Emit(IR_MEMZERO, (SizeOfT(T) + 3) And Not 3, 0, 0);
            Tmp := LocalAlloc(4, 4);
            PushSlotAddr(E^.Lev, E^.Ofs);
            Emit(IR_STLOC, Tmp, M_I4, 4);
            InitObj(T, Tmp);
          End;
        End;
      End;
    End
    Else
    Begin
      { scalaire, acces }
      ObjAlloc(E, VSizeOf(T), 4);
      If NoEmit = 0 Then
      Begin
        If N^.B <> Nil Then
        Begin
          VT := Expr(N^.B, T);
          If VT <> 0 Then
          Begin
            If Not Covers(T, VT) Then ErrorAt(N^.B^.Ln, N^.B^.Cl, 'type incompatible : ' + TypeName(T) + ' attendu, ' + TypeName(VT) + ' trouv' + #130)
            Else
            Begin
              CheckRange(T, VT);
              StoreSlot(E^.Lev, E^.Ofs, MemOf(T), SizeOfT(T));
            End;
          End;
        End
        Else If CurReg^.FLev <> 0 Then
        Begin
          PushInt(0, T);
          If KindOf(T) = TK_ACCSUB Then Emit(IR_PUSHL, 0, 0, 0);
          If KindOf(T) = TK_ACCSUB Then Emit(IR_POP, 4, 0, 0);
          StoreSlot(E^.Lev, E^.Ofs, VKMem(T), VSizeOf(T));
        End;
      End;
    End;
    Nm := Nm^.Nx;
  End;
End;

Procedure GenNumDecl(N : PNode);
Var V : TSVal; Nm : PNode; E : PEnt;
Begin
  If Not StaticEval(N^.B, V) Or (V.K = SV_STR) Then
  Begin
    ErrorAt(N^.B^.Ln, N^.B^.Cl, 'expression statique attendue');
    Exit;
  End;
  Nm := N^.L;
  While Nm <> Nil Do
  Begin
    E := DeclEnt(EK_NUM, Nm^.N, Nm^.Ln, Nm^.Cl);
    E^.HasVal := True;
    E^.IsConst := True;
    If V.K = SV_REAL Then Begin E^.Ty := TUReal; E^.FV := V.R; End
    Else Begin E^.Ty := TUInt; E^.IV := V.I; E^.FV := V.I; End;
    Nm := Nm^.Nx;
  End;
End;

Procedure GenExcDecl(N : PNode);
Var Nm : PNode; E : PEnt;
Begin
  Nm := N^.L;
  While Nm <> Nil Do
  Begin
    E := DeclEnt(EK_EXC, Nm^.N, Nm^.Ln, Nm^.Cl);
    E^.ExcData := -1;
    Nm := Nm^.Nx;
  End;
End;

{ ---------------- renommages ---------------- }

Procedure GenRenameObj(N : PNode);
Var T : LongInt; L : TLoc; E : PEnt;
Begin
  If N^.A <> Nil Then T := SubtypeInd(N^.A) Else T := 0;
  If T = 0 Then T := TryType(N^.B, 0);
  If T = 0 Then Begin GenLoc(N^.B, 0, L); Exit; End;
  If Not GenLoc(N^.B, T, L) Then Exit;
  E := DeclEnt(EK_VAR, N^.N, N^.Ln, N^.Cl);
  E^.Ty := L.Ty;
  If L.Ent <> Nil Then Begin E^.IsConst := Not L.IsVar; If E^.IsConst Then E^.Kind := EK_CONST; End;
  If IsArray(L.Ty) Then
  Begin
    FatLoc(L);
    E^.FatSlot := True;
    ObjAlloc(E, 8, 4);
    StoreSlot(E^.Lev, E^.Ofs, M_I8, 8);
  End
  Else
  Begin
    If L.K = LK_VAL Then
    Begin
      If IsComposite(L.Ty) Then
      Begin
        E^.ByRef := True;
        ObjAlloc(E, 4, 4);
        StoreSlot(E^.Lev, E^.Ofs, M_I4, 4);
      End
      Else
      Begin
        E^.Kind := EK_CONST; E^.IsConst := True;
        ObjAlloc(E, 8, 4);
        StoreSlot(E^.Lev, E^.Ofs, VKMem(L.Ty), VSizeOf(L.Ty));
      End;
    End
    Else
    Begin
      AddrLoc(L, N^.Ln, N^.Cl);
      E^.ByRef := True;
      ObjAlloc(E, 4, 4);
      StoreSlot(E^.Lev, E^.Ofs, M_I4, 4);
    End;
  End;
End;

Procedure GenRenameExc(N : PNode);
Var X, E : PEnt;
Begin
  X := EntOfName(N^.B, False);
  If X = Nil Then Exit;
  If X^.Kind <> EK_EXC Then Begin ErrorAt(N^.Ln, N^.Cl, 'nom d''exception attendu'); Exit; End;
  E := DeclEnt(EK_EXC, N^.N, N^.Ln, N^.Cl);
  E^.Alias := X;
End;

Procedure GenRenamePkg(N : PNode);
Var X, E : PEnt;
Begin
  X := EntOfName(N^.B, False);
  If X = Nil Then Exit;
  If Not (X^.Kind In [EK_PKG, EK_GENPKG, EK_GENSUB]) Then Begin ErrorAt(N^.Ln, N^.Cl, 'nom de paquetage attendu'); Exit; End;
  E := DeclEnt(X^.Kind, N^.N, N^.Ln, N^.Cl);
  E^.Alias := X;
  E^.Pkg := X^.Pkg; E^.PkgBody := X^.PkgBody; E^.Gen := X^.Gen;
  E^.Child := X^.Child;
End;

{ ---------------- sous-programmes ---------------- }

Function SubInfoOf(Spec : PNode; Lev : LongInt) : PSubInfo;
Var S : PSubInfo; P, Nm : PNode; K, T : LongInt;
Begin
  New(S);
  FillChar(S^, SizeOf(TSubInfo), 0);
  S^.LowPri := LowPriOn;
  S^.IsFunc := Spec^.Op = 1;
  K := 0;
  P := Spec^.L;
  While P <> Nil Do Begin K := K + ListLen(P^.L); P := P^.Nx; End;
  S^.NP := K;
  GetMem(S^.P, SizeOf(TParam) * (K + 1));
  FillChar(S^.P^, SizeOf(TParam) * (K + 1), 0);
  K := 0;
  P := Spec^.L;
  While P <> Nil Do
  Begin
    T := SubtypeInd(P^.A);
    Nm := P^.L;
    While Nm <> Nil Do
    Begin
      S^.P^[K].Name := Nm^.N;
      S^.P^[K].Ty := T;
      S^.P^[K].Mode := P^.Op;
      S^.P^[K].Def := P^.B;
      Inc(K);
      Nm := Nm^.Nx;
    End;
    P := P^.Nx;
  End;
  If S^.IsFunc Then
  Begin
    S^.RetTy := SubtypeInd(Spec^.A);
    S^.RetVK := RetVKOf(S^.RetTy);
  End;
  S^.Level := Lev;
  S^.HasLink := Lev > 1;
  SubInfoOf := S;
End;

{ emplacements des parametres dans le cadre }
Procedure ParamLayout(S : PSubInfo);
Var I, Ofs, Sz : LongInt; T : LongInt;
Begin
  Ofs := 8;
  If S^.HasLink Then Ofs := 12;
  For I := S^.NP - 1 DownTo 0 Do
  Begin
    T := S^.P^[I].Ty;
    S^.P^[I].ByRef := False;
    If IsArray(T) Then Sz := 8
    Else If IsComposite(T) Then Begin Sz := 4; S^.P^[I].ByRef := True; End
    Else If (S^.P^[I].Mode = PM_OUT) Or (S^.P^[I].Mode = PM_INOUT) Then Begin Sz := 4; S^.P^[I].ByRef := True; End
    Else Sz := VSizeOf(T);
    If Sz = 0 Then Sz := 4;
    S^.P^[I].Ofs := Ofs;
    S^.P^[I].Slot := Sz;
    Ofs := Ofs + Sz;
  End;
  S^.ArgBytes := Ofs - 8;
End;

Function SameProfile(A, B : PSubInfo) : Boolean;
Var I : LongInt;
Begin
  SameProfile := False;
  If (A^.NP <> B^.NP) Or (A^.IsFunc <> B^.IsFunc) Then Exit;
  For I := 0 To A^.NP - 1 Do
  Begin
    If BaseOf(A^.P^[I].Ty) <> BaseOf(B^.P^[I].Ty) Then
    Begin
      { acces anonymes : meme type designe }
      If (KindOf(A^.P^[I].Ty) = TK_ACCESS) And (KindOf(B^.P^[I].Ty) = TK_ACCESS) And
         (BaseOf(Ty^[FullOf(A^.P^[I].Ty)]^.Desig) = BaseOf(Ty^[FullOf(B^.P^[I].Ty)]^.Desig)) Then Continue;
      { acces anonymes a sous-programme : profils conformes }
      If (KindOf(A^.P^[I].Ty) = TK_ACCSUB) And (KindOf(B^.P^[I].Ty) = TK_ACCSUB) And
         (Ty^[FullOf(A^.P^[I].Ty)]^.Prof <> Nil) And (Ty^[FullOf(B^.P^[I].Ty)]^.Prof <> Nil) And
         SameProfile(PSubInfo(Ty^[FullOf(A^.P^[I].Ty)]^.Prof), PSubInfo(Ty^[FullOf(B^.P^[I].Ty)]^.Prof)) Then Continue;
      Exit;
    End;
    If (A^.P^[I].Mode <> B^.P^[I].Mode) And Not ((A^.P^[I].Mode In [PM_IN, PM_ACCESS]) And (B^.P^[I].Mode In [PM_IN, PM_ACCESS])) Then Exit;
  End;
  If A^.IsFunc And (BaseOf(A^.RetTy) <> BaseOf(B^.RetTy)) Then Exit;
  SameProfile := True;
End;

{ profil de A avec le type etiquete PT remplace par T, compare a B }
Function OverrideProfile(A, B : PSubInfo) : Boolean;
Begin
  OverrideProfile := SameProfile(A, B);
End;

{ declaration du sous-programme dans la region courante (operation primitive ?) }
Procedure MakePrimitive(E : PEnt);
Var S : PSubInfo; I, T, K : LongInt; P : PEnt; R : PRegion;
Begin
  S := E^.Sub;
  T := 0;
  R := CurReg;
  For I := 0 To S^.NP - 1 Do
  Begin
    K := BaseOf(S^.P^[I].Ty);
    If (KindOf(S^.P^[I].Ty) = TK_ACCESS) And Ty^[FullOf(S^.P^[I].Ty)]^.AccAnon Then K := BaseOf(Ty^[FullOf(S^.P^[I].Ty)]^.Desig);
    If (K > 0) And (KindOf(K) = TK_RECORD) And Ty^[K]^.Tagged And ((Ty^[K]^.Region = R) Or ((R^.Spec <> Nil) And (Ty^[K]^.Region = R^.Spec))) Then
    Begin
      T := K; Break;
    End;
  End;
  If (T = 0) And S^.IsFunc Then
  Begin
    K := BaseOf(S^.RetTy);
    If (K > 0) And (KindOf(K) = TK_RECORD) And Ty^[K]^.Tagged And (Ty^[K]^.Region = R) Then T := K;
  End;
  If T = 0 Then Exit;
  S^.CtlTy := T;
  { redefinition d'une primitive heritee ? }
  For K := 0 To Ty^[T]^.NPrim - 1 Do
  Begin
    P := PrimGet(T, K);
    If (P <> Nil) And (P <> E) And (P^.Name = E^.Name) And (P^.Sub <> Nil) And SameProfile(P^.Sub, S) Then
    Begin
      S^.Slot := K + 1;
      PrimSet(T, K, E);
      { l'operation heritee est cachee }
      If (P^.Region = E^.Region) And (P^.Sub^.Alias <> Nil) Then P^.Name := 0;
      Exit;
    End;
  End;
  If Ty^[T]^.NPrim >= MAX_PRIM Then Begin ErrorAt(E^.Ln, E^.Cl, 'trop d''op' + #130 + 'rations primitives'); Exit; End;
  PrimSet(T, Ty^[T]^.NPrim, E);
  Inc(Ty^[T]^.NPrim);
  S^.Slot := Ty^[T]^.NPrim;
End;

Procedure SubAllAdd(E : PEnt);
Begin
  If SubAllCnt >= SubAllCap Then Grow(Pointer(SubAll), SubAllCap, SubAllCnt + 1, SizeOf(Pointer));
  SubAll^[SubAllCnt] := E;
  Inc(SubAllCnt);
End;

{ declaration d'un sous-programme (specification) }
Function DeclSub(Spec : PNode; Abstr : Boolean) : PEnt;
Var E, P : PEnt; S : PSubInfo; Lev : LongInt;
Begin
  Lev := CurReg^.FLev + 1;
  S := SubInfoOf(Spec, Lev);
  ParamLayout(S);
  { masque une operation heritee de meme profil dans cette region }
  P := FindIn(CurReg, Spec^.N);
  While P <> Nil Do
  Begin
    If (P^.Name = Spec^.N) And (P^.Region = CurReg) And (P^.Kind = EK_SUB) And (P^.Sub <> Nil) And (P^.Sub^.Alias <> Nil) And (P^.Sub^.CtlTy <> 0) And SameProfile(P^.Sub, S) Then
      If P^.Sub^.Slot = 0 Then P^.Name := 0;
    P := P^.HNext;
  End;
  E := DeclEnt(EK_SUB, Spec^.N, Spec^.Ln, Spec^.Cl);
  E^.Sub := S;
  E^.Decl := Spec;
  S^.Abstr := Abstr;
  If Not Abstr Then
  Begin
    S^.Fn := FuncNew(FK_SUB);
    Fn^[S^.Fn]^.Sub := E;
    Fn^[S^.Fn]^.Name := Copy(FullName(E), 1, 63);
    Fn^[S^.Fn]^.Level := Lev;
    Fn^[S^.Fn]^.ArgBytes := S^.ArgBytes;
    SubAllAdd(E);
  End;
  MakePrimitive(E);
  DeclSub := E;
End;

{ specification deja declaree pour ce corps ? }
Function FindSpec(Spec : PNode; Var S : PSubInfo) : PEnt;
Var E : PEnt; R : PRegion; Pass : LongInt;
Begin
  FindSpec := Nil;
  S := SubInfoOf(Spec, CurReg^.FLev + 1);
  For Pass := 0 To 1 Do
  Begin
    If Pass = 0 Then R := CurReg
    Else If (CurReg^.Kind = RK_PKGBODY) And (CurReg^.Spec <> Nil) Then R := CurReg^.Spec
    Else Break;
    E := EntHash[Spec^.N And 8191];
    While E <> Nil Do
    Begin
      If (E^.Name = Spec^.N) And (E^.Region = R) And (E^.Kind = EK_SUB) And (E^.Sub <> Nil) And (E^.Sub^.Body = Nil) And
         (E^.Sub^.Alias = Nil) And (E^.Sub^.Intr = 0) And (E^.Sub^.ImpDll = 0) And SameProfile(E^.Sub, S) Then
      Begin
        FindSpec := E; Exit;
      End;
      E := E^.HNext;
    End;
  End;
End;

Procedure GenSubDecl(N : PNode);
Var E : PEnt;
Begin
  E := DeclSub(N^.A, N^.F And 1 <> 0);
  If N^.F And 2 <> 0 Then
  Begin
    { procedure nulle }
    E^.Sub^.IsNull := True;
    GenSubBody(E, N);
  End;
End;

Procedure GenSubBodyDecl(N : PNode);
Var E, GE : PEnt; S : PSubInfo;
Begin
  { corps d'un generique ? }
  GE := FindIn(CurReg, N^.A^.N);
  If (GE = Nil) And (CurReg^.Kind = RK_PKGBODY) And (CurReg^.Spec <> Nil) Then GE := FindIn(CurReg^.Spec, N^.A^.N);
  If (GE <> Nil) And (GE^.Kind = EK_GENSUB) And (GE^.Gen^.Body = Nil) Then
  Begin
    GE^.Gen^.Body := N;
    GE^.Gen^.BodyReg := CurReg;
    PendingRun(GE);
    Exit;
  End;
  E := FindSpec(N^.A, S);
  If E = Nil Then E := DeclSub(N^.A, False)
  Else
  Begin
    E^.Decl := N^.A;
    { noms des parametres du corps }
    If S^.NP = E^.Sub^.NP Then ;
  End;
  GenSubBody(E, N);
End;

{ Corriger ADAC : bibliotheque C integree (unite Z_Libc de la bibliotheque
  d'ADAC). Un pragma Import (C, X, "nom") sans DLL dont le nom est l'une de
  ces fonctions (ou la variable environ) est relie a Z_Libc.C_nom, ecrite
  en Ada pour chaque cible (DOSCALLS, KBDCALLS, KERNEL32, INT 21h, Linux),
  si le profil d'appel est le meme (cases de meme taille, memes modes). }
Const
  LIBC_NAMES1 = ';ISATTY;READ;WRITE;CLOSE;POLL;SYSTEM;SIGEMPTYSET;SIGFILLSET;SIGADDSET;SIGDELSET;' +
    'SIGISMEMBER;SIGPROCMASK;SIGPENDING;SIGWAIT;FOPEN;FDOPEN;FCLOSE;FFLUSH;FGETC;FPUTC;';
  LIBC_NAMES2 = ';FPUTS;FREAD;FWRITE;FSEEK;FTELL;FEOF;GETCHAR;PUTCHAR;REMOVE;RENAME;STATVFS;EXIT;' +
    'USLEEP;SLEEP;ENVIRON;';

{ region de la specification de Z_Libc (chargee a la premiere demande) }
Function LibcRegion : PRegion; Forward;

Function LibcEnt(Const Fn_ : String) : PEnt;
Var R : PRegion; U : String;
Begin
  LibcEnt := Nil;
  U := UpStr(Fn_);
  If (U = '') Or ((Pos(';' + U + ';', LIBC_NAMES1) = 0) And (Pos(';' + U + ';', LIBC_NAMES2) = 0)) Then Exit;
  R := LibcRegion;
  If R = Nil Then Exit;
  LibcEnt := FindIn(R, NameId('C_' + U));
End;

Function LibcCompatible(U, L : PSubInfo) : Boolean;
Var I : LongInt;
Begin
  LibcCompatible := False;
  If (U^.NP <> L^.NP) Or (U^.IsFunc <> L^.IsFunc) Then Exit;
  If U^.IsFunc Then
  Begin
    If IsArray(U^.RetTy) Or IsComposite(U^.RetTy) Or IsReal(U^.RetTy) Then Exit;
    If VSizeOf(U^.RetTy) <> VSizeOf(L^.RetTy) Then Exit;
  End;
  ParamLayout(U);
  ParamLayout(L);
  For I := 0 To U^.NP - 1 Do
  Begin
    If (U^.P^[I].Slot <> L^.P^[I].Slot) Or (U^.P^[I].ByRef <> L^.P^[I].ByRef) Then Exit;
    If IsArray(U^.P^[I].Ty) <> IsArray(L^.P^[I].Ty) Then Exit;
    If IsReal(U^.P^[I].Ty) <> IsReal(L^.P^[I].Ty) Then Exit;
  End;
  LibcCompatible := True;
End;

{ pragma Import / Intrinsic sur un sous-programme deja declare }
Procedure ApplyImport(Conv : String; NmNode : PNode; Ext, Link : String; Ln, Cl : LongInt);
Var E, LE : PEnt; I : LongInt; Dll, Fn_ : String;
Begin
  If NmNode = Nil Then Exit;
  LookupIn(CurReg, NmNode^.N, True);
  If CandCnt = 0 Then Begin ErrorAt(Ln, Cl, '''' + DispOf(NmNode^.N) + ''' inconnu pour pragma Import'); Exit; End;
  Conv := UpStr(Conv);
  For I := 0 To CandCnt - 1 Do
  Begin
    E := Cand[I];
    If (E^.Kind = EK_SUB) And (E^.Sub <> Nil) And (E^.Sub^.Body = Nil) Then
    Begin
      If Conv = 'INTRINSIC' Then
      Begin
        If Ext = '' Then Ext := UpStr(DispOf(E^.Name));
        E^.Sub^.Intr := FrontIntrinsic(Ext);
        If E^.Sub^.Intr = 0 Then ErrorAt(Ln, Cl, 'intrins' + #138 + 'que inconnu : ' + Ext);
      End
      Else
      Begin
        { Ext : "DLL.Nom" ou Link : nom, Ext : DLL }
        Dll := ''; Fn_ := Ext;
        If Pos('.', Ext) > 0 Then
        Begin
          Dll := Copy(Ext, 1, Pos('.', Ext) - 1);
          Fn_ := Copy(Ext, Pos('.', Ext) + 1, 255);
          If (UpStr(Fn_) = 'DLL') Then Begin Fn_ := Link; Dll := Ext; End;
        End;
        If Link <> '' Then Begin Dll := Ext; Fn_ := Link; End;
        If Fn_ = '' Then Fn_ := DispOf(E^.Name);
        If (Dll = '') And ((Conv = 'C') Or (Conv = 'CDECL')) Then
        Begin
          LE := LibcEnt(Fn_);
          If (LE <> Nil) And (LE^.Kind = EK_SUB) And (LE^.Sub <> Nil) Then
          Begin
            If LibcCompatible(E^.Sub, LE^.Sub) Then
            Begin
              E^.Sub^.Alias := LE;
              E^.Sub^.Body := NmNode;
              Continue;
            End;
            ErrorAt(Ln, Cl, 'fonction C ''' + Fn_ + ''' : profil incompatible avec celui de la biblioth' + #138 + 'que d''ADAC');
          End;
        End;
        If Dll = '' Then Dll := 'KERNEL32';
        E^.Sub^.ImpDll := NameId(UpStr(Dll));
        SetDisp(E^.Sub^.ImpDll, Dll);
        E^.Sub^.ImpName := NameId(Fn_);
        SetDisp(E^.Sub^.ImpName, Fn_);
        If (Conv = 'C') Or (Conv = 'CDECL') Then E^.Sub^.Conv := 0 Else E^.Sub^.Conv := 1;
      End;
      E^.Sub^.Body := NmNode;
    End
    Else If (E^.Kind = EK_VAR) And ((Conv = 'C') Or (Conv = 'CDECL')) And (Pos('.', Ext) = 0) And (Link = '') Then
    Begin
      { variable de la bibliotheque C (environ) : l'objet devient celui de Z_Libc }
      Fn_ := Ext;
      If Fn_ = '' Then Fn_ := DispOf(E^.Name);
      LE := LibcEnt(Fn_);
      If (LE <> Nil) And (LE^.Kind = EK_VAR) Then
      Begin
        If IsArray(E^.Ty) Or IsComposite(E^.Ty) Or (VSizeOf(E^.Ty) <> VSizeOf(LE^.Ty)) Then
          ErrorAt(Ln, Cl, 'variable C ''' + Fn_ + ''' : type incompatible avec celui de la biblioth' + #138 + 'que d''ADAC')
        Else
        Begin
          E^.Lev := LE^.Lev; E^.Ofs := LE^.Ofs;
          E^.ByRef := LE^.ByRef; E^.FatSlot := False;
          E^.Assigned_ := True;
        End;
      End;
    End;
  End;
End;

Function PragmaArg(L : PNode; I : LongInt) : PNode;
Var A : PNode;
Begin
  A := L;
  While (A <> Nil) And (I > 0) Do Begin A := A^.Nx; Dec(I); End;
  If (A <> Nil) And (A^.K = NK_ASSOC) Then A := A^.A;
  PragmaArg := A;
End;

Function PragmaStr(A : PNode) : String;
Begin
  PragmaStr := '';
  If A = Nil Then Exit;
  If A^.K = NK_STR Then PragmaStr := SLitStr(A^.N)
  Else If A^.K = NK_ID Then PragmaStr := DispOf(A^.N);
End;

Procedure GenPragmaDecl(N : PNode);
Var Nm : String; E : PEnt;
Begin
  Nm := UpStr(DispOf(N^.N));
  If (Nm = 'IMPORT') Or (Nm = 'INTERFACE') Then
    ApplyImport(PragmaStr(PragmaArg(N^.L, 0)), PragmaArg(N^.L, 1), PragmaStr(PragmaArg(N^.L, 2)), PragmaStr(PragmaArg(N^.L, 3)), N^.Ln, N^.Cl)
  Else If Nm = 'SUPPRESS' Then NoChecks := True
  Else If Nm = 'UNSUPPRESS' Then NoChecks := False
  Else If Nm = 'ASSERT' Then GenPragmaStmt(N)
  Else If (Nm = 'LOW_PRIORITY') And (PragmaArg(N^.L, 0) <> Nil) Then
    { extension d'ADAC : les sous-programmes declares entre (On) et (Off)
      cedent devant les autres en cas d'ambiguite }
    LowPriOn := PragmaArg(N^.L, 0)^.N = NameId('ON')

End;

Procedure GenExprFn(N : PNode);
Var E : PEnt; S : PSubInfo;
Begin
  E := FindSpec(N^.A, S);
  If E = Nil Then E := DeclSub(N^.A, False);
  GenSubBody(E, N);
End;

{ renommage de sous-programme }
Procedure GenRenameSub(N : PNode);
Var S : PSubInfo; NI : TNameInfo; I : LongInt; X, E : PEnt; Nm : String; Op : LongInt;
    EF, AT, PN, PNm, Arg, H, T : PNode;
Begin
  If (N^.B^.K = NK_ATTR) And (N^.B^.L = Nil) Then
  Begin
    { Corriger ADAC : renommage d'un attribut fonction (function Floor (X :
      Long_Float) return Long_Float renames Long_Float'Floor) : fonction
      expression qui applique l'attribut a ses parametres }
    AT := NewNode(NK_ATTR, N^.B^.Ln, N^.B^.Cl);
    AT^.A := N^.B^.A; AT^.N := N^.B^.N;
    H := Nil; T := Nil;
    PN := N^.A^.L;
    While PN <> Nil Do
    Begin
      PNm := PN^.L;
      While PNm <> Nil Do
      Begin
        Arg := NewNode(NK_ASSOC, PNm^.Ln, PNm^.Cl);
        Arg^.A := NewNode(NK_ID, PNm^.Ln, PNm^.Cl);
        Arg^.A^.N := PNm^.N;
        ListAdd(H, T, Arg);
        PNm := PNm^.Nx;
      End;
      PN := PN^.Nx;
    End;
    AT^.L := H;
    EF := NewNode(NK_EXPRFN, N^.Ln, N^.Cl);
    EF^.A := N^.A; EF^.B := AT;
    GenExprFn(EF);
    Exit;
  End;
  S := SubInfoOf(N^.A, CurReg^.FLev + 1);
  ParamLayout(S);
  X := Nil;
  If N^.B^.K = NK_STR Then
  Begin
    { operateur predefini renomme }
    LookupName(OpSymName(N^.B^.N));
    NI.NC := CandCnt;
    For I := 0 To CandCnt - 1 Do NI.C[I] := Cand[I];
    NI.K := NI_SUBS;
  End
  Else ClassifyName(N^.B, NI, False);
  If NI.K = NI_SUBS Then
  Begin
    For I := 0 To NI.NC - 1 Do
      If (NI.C[I]^.Sub <> Nil) And SameProfile(NI.C[I]^.Sub, S) Then Begin X := NI.C[I]; Break; End;
    If (X = Nil) And (NI.NC = 1) Then X := NI.C[0];
  End;
  If X = Nil Then
  Begin
    { operateur predefini }
    If N^.B^.K = NK_STR Then Nm := '"' + UpStr(SLitStr(N^.B^.N)) + '"'
    Else If (N^.B^.K = NK_SEL) And (Copy(NameOf(N^.B^.N), 1, 1) = '"') Then Nm := NameOf(N^.B^.N)
    Else Nm := '';
    Op := 0;
    If Nm <> '' Then
      For I := 1 To 23 Do
        If (OP_SYMS[I] = Nm) And ((I >= OP_NEG) = (S^.NP = 1)) Then Op := I;
    If (Op = 0) And (S^.NP = 1) And (Nm = '"-"') Then Op := OP_NEG;
    If (Op = 0) And (S^.NP = 1) And (Nm = '"+"') Then Op := OP_PLUS;
    If (Op = 0) And (S^.NP = 1) And (Nm = '"NOT"') Then Op := OP_NOT;
    If Op <> 0 Then
    Begin
      E := DeclEnt(EK_SUB, N^.A^.N, N^.Ln, N^.Cl);
      E^.Sub := S;
      S^.PredefOp := Op;
      Exit;
    End;
    If NI.K <> NI_NONE Then ErrorAt(N^.Ln, N^.Cl, 'aucun sous-programme de ce profil ' + #133 + ' renommer');
    Exit;
  End;
  E := DeclEnt(EK_SUB, N^.A^.N, N^.Ln, N^.Cl);
  If X^.Kind = EK_ENUMLIT Then
  Begin
    E^.Kind := EK_ENUMLIT; E^.Ty := X^.Ty; E^.IV := X^.IV; E^.HasVal := True;
    Exit;
  End;
  E^.Sub := S;
  S^.Alias := X;
  If X^.Sub <> Nil Then
  Begin
    S^.Fn := X^.Sub^.Fn;
    S^.Slot := X^.Sub^.Slot;
    S^.CtlTy := X^.Sub^.CtlTy;
  End;
End;

{ ---------------- corps de sous-programme ---------------- }

Procedure DeclParams(E : PEnt; Spec : PNode);
Var S : PSubInfo; I : LongInt; P : PEnt; Nm : PNode; PN : PNode;
Begin
  S := E^.Sub;
  I := 0;
  PN := Spec^.L;
  While PN <> Nil Do
  Begin
    Nm := PN^.L;
    While Nm <> Nil Do
    Begin
      If I < S^.NP Then
      Begin
        If S^.P^[I].Mode In [PM_IN, PM_ACCESS] Then P := NewEnt(EK_CONST, Nm^.N, CurReg)
        Else P := NewEnt(EK_VAR, Nm^.N, CurReg);
        P^.Ln := Nm^.Ln; P^.Cl := Nm^.Cl;
        P^.Ty := S^.P^[I].Ty;
        P^.IsConst := S^.P^[I].Mode In [PM_IN, PM_ACCESS];
        P^.Lev := G.Level;
        P^.Ofs := S^.P^[I].Ofs;
        If IsArray(P^.Ty) Then P^.FatSlot := True
        Else P^.ByRef := S^.P^[I].ByRef;
        P^.Used := True;
        { un Float (4 octets) arrive en double sur la pile : conversion sur place }
        If (NoEmit = 0) And Not P^.ByRef And Not P^.FatSlot And IsReal(P^.Ty) And (MemOf(P^.Ty) = M_R4) Then
        Begin
          LoadSlot(P^.Lev, P^.Ofs, M_R8, 8);
          StoreSlot(P^.Lev, P^.Ofs, M_R4, 4);
        End;
      End;
      Inc(I);
      Nm := Nm^.Nx;
    End;
    PN := PN^.Nx;
  End;
End;

Function InZRt(E : PEnt) : Boolean;
Var R : PRegion;
Begin
  InZRt := False;
  R := E^.Region;
  While R <> Nil Do
  Begin
    If (R = ZRt) Or ((ZRt <> Nil) And (R^.Spec = ZRt)) Then Begin InZRt := True; Exit; End;
    R := R^.Parent;
  End;
End;

Var
  OnFuncDone : Procedure(F : LongInt);

Procedure GenSubBody(E : PEnt; B : PNode);
Var Saved : TGenCtx; Reg : PRegion; S : PSubInfo; Spec : PNode; F, OldLab, RT, T : LongInt;
    OldPriv, OldNoChecks, Composite, Keep : Boolean; OldStmtLn, OldStmtFile : LongInt;
Begin
  S := E^.Sub;
  If S^.Body <> Nil Then
  Begin
    If (S^.Intr <> 0) Or (S^.ImpDll <> 0) Then ErrorAt(B^.Ln, B^.Cl, 'corps d''un sous-programme import' + #130)
    Else ErrorAt(B^.Ln, B^.Cl, 'corps de ''' + DispOf(E^.Name) + ''' d' + #130 + 'j' + #133 + ' donn' + #130);
    Exit;
  End;
  S^.Body := B;
  S^.BodyReg := CurReg;
  If S^.Fn <= 0 Then
  Begin
    S^.Fn := FuncNew(FK_SUB);
    Fn^[S^.Fn]^.Sub := E;
    Fn^[S^.Fn]^.Name := Copy(FullName(E), 1, 63);
  End;
  If B^.K = NK_SUBBODY Then Spec := B^.A Else If B^.K = NK_EXPRFN Then Spec := B^.A Else Spec := B^.A;
  If Spec = Nil Then Spec := E^.Decl;
  SaveCtx(Saved);
  OldStmtLn := CurStmtLn; OldStmtFile := CurStmtFile;
  CurStmtLn := 0;
  OldPriv := DeclPriv; DeclPriv := False;
  OldNoChecks := NoChecks;
  F := S^.Fn;
  G.Fn_ := F; CurFn := F;
  G.Level := S^.Level;
  G.Sub := E;
  Fn^[F]^.Kind := FK_SUB;
  Fn^[F]^.Frame := 0;
  Fn^[F]^.Level := S^.Level;
  If (S^.Intr = 0) And (S^.ImpDll = 0) Then ParamLayout(S);
  Fn^[F]^.ArgBytes := S^.ArgBytes;
  Fn^[F]^.Node := B;
  Reg := NewRegion(RK_SUB, CurReg);
  Reg^.Owner := E;
  Reg^.FLev := S^.Level;
  EnterRegion(Reg);
  DeclParams(E, Spec);
  G.ReturnLab := NewLabel;
  G.RetSlot := LocalAlloc(8, 4);
  G.MarkSlot := LocalAlloc(4, 4);
  RT := 0;
  If S^.IsFunc Then RT := S^.RetTy;
  Composite := (RT <> 0) And IsComposite(RT);
  Keep := InZRt(E) And Not Composite;
  If Not Keep Then SSMarkSave(G.MarkSlot);
  OldLab := LabelN;
  If B^.K = NK_SUBBODY Then
  Begin
    GenDecls(B^.L);
    FinishDecls(Reg);
    ScanLabels(B^.B);
    GenProtected(B^.B, B^.C, G.MarkSlot);
    If S^.IsFunc Then CallLibIR('No_Return', VK_NONE);
  End
  Else If B^.K = NK_EXPRFN Then
  Begin
    Inc(Epoch);
    EmitLine(B^.B^.Ln, B^.B^.Cl);
    T := Expr(B^.B, RT);
    If T <> 0 Then
    Begin
      If Not Covers(RT, T) Then ErrorAt(B^.B^.Ln, B^.B^.Cl, 'type du r' + #130 + 'sultat incompatible : ' + TypeName(RT) + ' attendu, ' + TypeName(T) + ' trouv' + #130)
      Else If IsArray(RT) Then ArrConv(T, RT, B^.Ln, B^.Cl)
      Else If IsScalar(RT) Then CheckRange(RT, T);
    End;
    If NoEmit = 0 Then StoreResult(RT);
  End;
  LabelN := OldLab;
  EmitLabel(G.ReturnLab);
  If Not Composite And Not Keep Then SSMarkRestore(G.MarkSlot);
  If S^.IsFunc Then Emit(IR_RET, S^.ArgBytes, RetVKOf(RT), G.RetSlot)
  Else Emit(IR_RET, S^.ArgBytes, VK_NONE, G.RetSlot);
  If G.ErrUsed <> 0 Then Begin EmitLabel(G.ErrLab); CallLibIR('Throw_Range', VK_NONE); End;
  If G.IdxUsed <> 0 Then Begin EmitLabel(G.IdxLab); CallLibIR('Throw_Index', VK_NONE); End;
  Fn^[F]^.RetVK := RetVKOf(RT);
  LeaveRegion;
  If (ErrCnt = 0) And (Not Opt.SyntaxOnly) Then BackendFunc(F)
  Else IRCnt := 0;
  Fn^[F]^.Done := True;
  RestoreCtx(Saved);
  CurStmtLn := OldStmtLn; CurStmtFile := OldStmtFile;
  DeclPriv := OldPriv;
  NoChecks := OldNoChecks;
End;

{ ---------------- paquetages ---------------- }

Procedure AddUse(R : PRegion; Pkg : PRegion; UT : LongInt);
Var U : PUseRec;
Begin
  New(U);
  U^.Pkg := Pkg; U^.UTy := UT;
  U^.Next := R^.UseL;
  R^.UseL := U;
End;

Procedure GenUse(N : PNode);
Var X : PNode; E : PEnt; T : LongInt; R : PRegion;
Begin
  X := N^.L;
  While X <> Nil Do
  Begin
    If N^.K = NK_USETYPE Then
    Begin
      T := TypeOfName(X, False);
      If T <> 0 Then
      Begin
        AddUse(CurReg, Nil, T);
        If N^.F = 1 Then
        Begin
          { use all type : les operations du paquetage du type }
          If (Ty^[FullOf(T)]^.Ent <> Nil) Then
          Begin
            R := PEnt(Ty^[FullOf(T)]^.Ent)^.Region;
            If (R <> Nil) And (R^.Kind In [RK_PKG, RK_INST]) Then AddUse(CurReg, R, 0);
          End;
        End;
      End;
    End
    Else
    Begin
      E := EntOfName(X, False);
      If E <> Nil Then
      Begin
        While (E^.Kind = EK_PKG) And (E^.Alias <> Nil) Do E := E^.Alias;
        If E^.Kind <> EK_PKG Then ErrorAt(X^.Ln, X^.Cl, '''' + NodeName(X) + ''' n''est pas un paquetage')
        Else AddUse(CurReg, E^.Pkg, 0);
      End;
    End;
    X := X^.Nx;
  End;
End;

Procedure GenPkgSpecIn(N : PNode; E : PEnt; R : PRegion);
Var OldPriv : Boolean;
Begin
  EnterRegion(R);
  OldPriv := DeclPriv;
  DeclPriv := False;
  GenDecls(N^.L);
  If N^.B <> Nil Then
  Begin
    DeclPriv := True;
    GenDecls(N^.B);
  End;
  DeclPriv := OldPriv;
  LowPriOn := False;
  FinishDecls(R);
  LeaveRegion;
End;

Procedure GenPkgSpec(N : PNode);
Var E : PEnt; R : PRegion;
Begin
  E := DeclEnt(EK_PKG, N^.N, N^.Ln, N^.Cl);
  E^.Decl := N;
  R := NewRegion(RK_PKG, CurReg);
  R^.Owner := E;
  E^.Pkg := R;
  GenPkgSpecIn(N, E, R);
End;

Procedure GenPkgBodyIn(N : PNode; E : PEnt; Spec : PRegion);
Var R : PRegion; Mark : LongInt;
Begin
  R := NewRegion(RK_PKGBODY, CurReg);
  R^.Owner := E;
  R^.Spec := Spec;
  R^.FLev := Spec^.FLev;
  E^.PkgBody := R;
  EnterRegion(R);
  GenDecls(N^.L);
  FinishDecls(R);
  If N^.B <> Nil Then
  Begin
    Mark := 0;
    If (G.Fn_ > 0) And (Spec <> ZRt) Then Begin Mark := LocalAlloc(4, 4); SSMarkSave(Mark); End;
    GenProtected(N^.B, N^.C, Mark);
    If Mark <> 0 Then SSMarkRestore(Mark);
  End;
  LeaveRegion;
End;

Procedure GenPkgBody(N : PNode);
Var E : PEnt;
Begin
  E := FindIn(CurReg, N^.N);
  If (E = Nil) And (CurReg^.Kind = RK_PKGBODY) And (CurReg^.Spec <> Nil) Then E := FindIn(CurReg^.Spec, N^.N);
  If (E <> Nil) And (E^.Kind = EK_GENPKG) Then
  Begin
    If E^.Gen^.Body = Nil Then
    Begin
      E^.Gen^.Body := N;
      E^.Gen^.BodyReg := CurReg;
      { instances deja faites (generique emboite dans une instance...) }
      PendingRun(E);
    End;
    Exit;
  End;
  If (E = Nil) Or (E^.Kind <> EK_PKG) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 'sp' + #130 + 'cification du paquetage ''' + DispOf(N^.N) + ''' introuvable');
    Exit;
  End;
  GenPkgBodyIn(N, E, E^.Pkg);
End;

{ ---------------- generiques ---------------- }

Procedure GenGeneric(N : PNode);
Var D : PNode; E : PEnt; Nm, K : LongInt;
Begin
  D := N^.A;
  If D^.K = NK_PKGSPEC Then Begin Nm := D^.N; K := EK_GENPKG; End
  Else If D^.K = NK_SUBSPEC Then Begin Nm := D^.N; K := EK_GENSUB; End
  Else If D^.K = NK_SUBDECL Then Begin Nm := D^.A^.N; K := EK_GENSUB; End
  Else Begin ErrorAt(N^.Ln, N^.Cl, 'g' + #130 + 'n' + #130 + 'rique non pris en charge'); Exit; End;
  E := DeclEnt(K, Nm, N^.Ln, N^.Cl);
  New(E^.Gen);
  FillChar(E^.Gen^, SizeOf(TGenInfo), 0);
  E^.Gen^.Node := N;
  E^.Gen^.Reg := CurReg;
  E^.Decl := N;
End;

{ ---------------- partie declarative ---------------- }

Procedure GenDecl(N : PNode);
Begin
  Inc(Epoch);
  Case N^.K Of
    NK_OBJDECL : GenObjDecl(N);
    NK_NUMDECL : GenNumDecl(N);
    NK_TYPEDECL : GenTypeDecl(N);
    NK_SUBTYPEDECL : GenSubtypeDecl(N);
    NK_EXCDECL : GenExcDecl(N);
    NK_RENAMEOBJ : GenRenameObj(N);
    NK_RENAMEEXC : GenRenameExc(N);
    NK_RENAMEPKG : GenRenamePkg(N);
    NK_RENAMESUB : GenRenameSub(N);
    NK_SUBDECL : GenSubDecl(N);
    NK_SUBSPEC : DeclSub(N, False);
    NK_SUBBODY : GenSubBodyDecl(N);
    NK_EXPRFN : GenExprFn(N);
    NK_PKGSPEC : GenPkgSpec(N);
    NK_PKGBODY : GenPkgBody(N);
    NK_GENERIC : GenGeneric(N);
    NK_INST : GenInst(N);
    NK_USE, NK_USETYPE : GenUse(N);
    NK_PRAGMA : GenPragmaDecl(N);
    NK_REPCL, NK_NULLDECL : ;
    NK_STUB : GenStubBody(N);
    NK_TASKDECL, NK_PROTDECL : GenTaskDecl(N);
    NK_TASKBODY, NK_PROTBODY : GenTaskBody(N);
  Else
    ErrorAt(N^.Ln, N^.Cl, 'd' + #130 + 'claration non prise en charge');
  End;
End;

Procedure GenDecls(L : PNode);
Var N : PNode;
Begin
  N := L;
  While N <> Nil Do
  Begin
    If (N^.K <> NK_SUBBODY) And (N^.K <> NK_PKGBODY) And (N^.K <> NK_PKGSPEC) Then EmitLine(N^.Ln, N^.Cl);
    GenDecl(N);
    If ErrLimitHit Then Exit;
    N := N^.Nx;
  End;
End;

Procedure FinishDecls(R : PRegion);
Var E : PEnt;
Begin
  { types incomplets non completes }
  E := R^.First;
  While E <> Nil Do
  Begin
    If (E^.Kind = EK_TYPE) And (E^.Region = R) And (E^.Ty > 0) Then
      If (Ty^[E^.Ty]^.Kind = TK_PRIVATE) And (Ty^[E^.Ty]^.Full = 0) And Ty^[E^.Ty]^.Incomplete And (R^.Kind <> RK_PKG) Then
        ErrorAt(E^.Ln, E^.Cl, 'type incomplet ''' + DispOf(E^.Name) + ''' non compl' + #130 + 't' + #130);
    E := E^.Next;
  End;
  { activation des taches declarees ici }
  If NoEmit = 0 Then TaskActivate(R);
End;

{ ==================================================================== }
{ Partie 11 - Generiques, sous-unites, taches, unites de bibliotheque  }
{ ==================================================================== }
{ Instanciation : le texte du generique est analyse de nouveau dans    }
{ une region d'instance ou chaque parametre formel est un alias du     }
{ parametre effectif (type, objet, sous-programme, paquetage) ; les    }
{ noms du generique sont cherches dans le contexte de sa declaration.  }
{ Unites : chaque unite (specification ou corps) a sa fonction         }
{ d'elaboration ; la fonction d'entree les appelle dans l'ordre des    }
{ dependances (with), puis appelle le sous-programme principal.        }
{ ==================================================================== }

Type
  PPending = ^TPending;
  TPending = Record
    GE, Inst : PEnt;
    IR : PRegion;
    Next : PPending;
  End;

Var
  Pendings : PPending;

{ correspondance des parametres effectifs d'une instanciation }
Function InstActual(Formals : PNode; Actuals : PNode; FNm : LongInt; Idx : LongInt) : PNode;
Var A : PNode; I : LongInt; Ch : PNode;
Begin
  InstActual := Nil;
  A := Actuals; I := 0;
  While A <> Nil Do
  Begin
    If (A^.K = NK_ASSOC) And (A^.L <> Nil) Then
    Begin
      Ch := A^.L;
      While Ch <> Nil Do
      Begin
        If (Ch^.K = NK_ID) And (Ch^.N = FNm) Then Begin InstActual := A^.A; Exit; End;
        If (Ch^.K = NK_STR) And (OpSymName(Ch^.N) = FNm) Then Begin InstActual := A^.A; Exit; End;
        Ch := Ch^.Nx;
      End;
    End
    Else
    Begin
      If I = Idx Then
      Begin
        If A^.K = NK_ASSOC Then InstActual := A^.A Else InstActual := A;
        Exit;
      End;
      Inc(I);
    End;
    A := A^.Nx;
  End;
End;

{ sous-programme effectif pour un formel de profil S }
Function MatchSubActual(A : PNode; S : PSubInfo; Ln, Cl : LongInt; Var Op : LongInt) : PEnt;
Var NI : TNameInfo; I : LongInt; Nm : String;
Begin
  MatchSubActual := Nil;
  Op := 0;
  If A^.K = NK_STR Then
  Begin
    LookupName(OpSymName(A^.N));
    NI.NC := CandCnt;
    For I := 0 To CandCnt - 1 Do NI.C[I] := Cand[I];
    NI.K := NI_SUBS;
    Nm := NameOf(OpSymName(A^.N));
  End
  Else
  Begin
    ClassifyName(A, NI, True);
    Nm := '';
    If A^.K = NK_ID Then Nm := NameOf(A^.N) Else If A^.K = NK_SEL Then Nm := NameOf(A^.N);
  End;
  If NI.K = NI_SUBS Then
    For I := 0 To NI.NC - 1 Do
    Begin
      If (NI.C[I]^.Kind = EK_ENUMLIT) And (S^.NP = 0) And S^.IsFunc And (BaseOf(NI.C[I]^.Ty) = BaseOf(S^.RetTy)) Then
      Begin
        MatchSubActual := NI.C[I]; Exit;
      End;
      If (NI.C[I]^.Sub <> Nil) And SameProfile(NI.C[I]^.Sub, S) Then
      Begin
        MatchSubActual := NI.C[I]; Exit;
      End;
    End;
  { operateur predefini }
  If Copy(Nm, 1, 1) = '"' Then
  Begin
    For I := 1 To 23 Do
      If (OP_SYMS[I] = Nm) And ((I >= OP_NEG) = (S^.NP = 1)) Then Op := I;
    If (Op = 0) And (S^.NP = 1) And (Nm = '"-"') Then Op := OP_NEG;
    If (Op = 0) And (S^.NP = 1) And (Nm = '"+"') Then Op := OP_PLUS;
    If Op <> 0 Then Exit;
  End;
  ErrorAt(Ln, Cl, 'aucun sous-programme effectif ne convient pour le formel ''' + Nm + '''');
End;

Procedure InstFormals(GE : PEnt; N : PNode; IR : PRegion);
Var F, A, Nm, D : PNode; Idx, T, Op : LongInt; E, X : PEnt; S : PSubInfo;
    Saved : TChainSave;
Begin
  F := GE^.Gen^.Node^.L;
  Idx := 0;
  While F <> Nil Do
  Begin
    Inc(Epoch);
    Case F^.K Of
      NK_GFTYPE :
        Begin
          A := InstActual(GE^.Gen^.Node^.L, N^.L, F^.N, Idx);
          Inc(Idx);
          If A = Nil Then Begin ErrorAt(N^.Ln, N^.Cl, 'param' + #138 + 'tre effectif manquant pour ''' + DispOf(F^.N) + ''''); F := F^.Nx; Continue; End;
          T := SubtypeInd(A);
          If T = 0 Then Begin F := F^.Nx; Continue; End;
          E := NewEnt(EK_TYPE, F^.N, IR);
          E^.Ty := T;
          E^.Ln := F^.Ln; E^.Cl := F^.Cl;
        End;
      NK_OBJDECL :
        Begin
          Nm := F^.L;
          While Nm <> Nil Do
          Begin
            A := InstActual(GE^.Gen^.Node^.L, N^.L, Nm^.N, Idx);
            Inc(Idx);
            If A = Nil Then A := F^.B;
            If A = Nil Then ErrorAt(N^.Ln, N^.Cl, 'param' + #138 + 'tre effectif manquant pour ''' + DispOf(Nm^.N) + '''')
            Else
            Begin
              EnterRegion(IR);
              If F^.Op = 1 Then
              Begin
                D := NewNode(NK_RENAMEOBJ, F^.Ln, F^.Cl);
                D^.N := Nm^.N; D^.A := F^.A; D^.B := A;
                GenRenameObj(D);
              End
              Else
              Begin
                D := NewNode(NK_OBJDECL, F^.Ln, F^.Cl);
                D^.L := NewNode(NK_ID, Nm^.Ln, Nm^.Cl); D^.L^.N := Nm^.N;
                D^.F := 1; D^.A := F^.A; D^.B := A;
                GenObjDecl(D);
              End;
              LeaveRegion;
            End;
            Nm := Nm^.Nx;
          End;
        End;
      NK_GFSUB :
        Begin
          A := InstActual(GE^.Gen^.Node^.L, N^.L, F^.A^.N, Idx);
          Inc(Idx);
          EnterRegion(IR);
          S := SubInfoOf(F^.A, IR^.FLev + 1);
          ParamLayout(S);
          LeaveRegion;
          If A = Nil Then
          Begin
            If F^.Op = 1 Then
            Begin
              { is <> : meme nom visible a l'instanciation }
              If Copy(NameOf(F^.A^.N), 1, 1) = '"' Then
              Begin
                A := NewNode(NK_STR, N^.Ln, N^.Cl);
                A^.N := SLitOf(Copy(NameOf(F^.A^.N), 2, Length(NameOf(F^.A^.N)) - 2));
              End
              Else
              Begin
                A := NewNode(NK_ID, N^.Ln, N^.Cl);
                A^.N := F^.A^.N;
              End;
            End
            Else A := F^.B;
          End;
          E := NewEnt(EK_SUB, F^.A^.N, IR);
          E^.Ln := F^.Ln; E^.Cl := F^.Cl;
          E^.Sub := S;
          If A = Nil Then
          Begin
            If F^.Op = 2 Then
            Begin
              { is null }
              S^.IsNull := True;
              S^.Intr := FI_NOP;
            End
            Else ErrorAt(N^.Ln, N^.Cl, 'param' + #138 + 'tre effectif manquant pour ''' + DispOf(F^.A^.N) + '''');
          End
          Else
          Begin
            X := MatchSubActual(A, S, N^.Ln, N^.Cl, Op);
            If X <> Nil Then
            Begin
              If X^.Kind = EK_ENUMLIT Then
              Begin
                E^.Kind := EK_ENUMLIT; E^.Ty := X^.Ty; E^.IV := X^.IV; E^.HasVal := True;
              End
              Else
              Begin
                S^.Alias := X;
                If X^.Sub <> Nil Then Begin S^.Fn := X^.Sub^.Fn; S^.Slot := X^.Sub^.Slot; S^.CtlTy := X^.Sub^.CtlTy; End;
              End;
            End
            Else If Op <> 0 Then S^.PredefOp := Op;
          End;
        End;
      NK_GFPKG :
        Begin
          A := InstActual(GE^.Gen^.Node^.L, N^.L, F^.N, Idx);
          Inc(Idx);
          If A <> Nil Then
          Begin
            X := EntOfName(A, False);
            If X <> Nil Then
            Begin
              E := NewEnt(EK_PKG, F^.N, IR);
              E^.Alias := X; E^.Pkg := X^.Pkg; E^.PkgBody := X^.PkgBody;
            End;
          End;
        End;
      NK_USE, NK_USETYPE :
        Begin
          EnterRegion(IR);
          GenUse(F);
          LeaveRegion;
        End;
    End;
    F := F^.Nx;
  End;
  If Saved.N = 0 Then ;
End;

Procedure InstPkgBody(GE, E : PEnt; IR : PRegion);
Var Saved : TChainSave; B : PNode;
Begin
  B := GE^.Gen^.Body;
  ChainSave(Saved);
  ChainSet(GE^.Gen^.BodyReg);
  Inc(Epoch);
  GenPkgBodyIn(B, E, IR);
  ChainRestore(Saved);
End;

Procedure InstSubBody(GE, E : PEnt; IR : PRegion);
Var Saved : TChainSave; B : PNode;
Begin
  B := GE^.Gen^.Body;
  ChainSave(Saved);
  ChainSet(GE^.Gen^.BodyReg);
  EnterRegion(IR);
  Inc(Epoch);
  GenSubBody(E, B);
  ChainRestore(Saved);
End;

Procedure PendingAdd(GE, E : PEnt; IR : PRegion);
Var P : PPending;
Begin
  New(P);
  P^.GE := GE; P^.Inst := E; P^.IR := IR;
  P^.Next := Pendings;
  Pendings := P;
End;

{ corps de generique devenu connu : instances en attente }
Procedure PendingRun(GE : PEnt);
Var P, Q : PPending;
Begin
  P := Pendings; Q := Nil;
  While P <> Nil Do
  Begin
    If P^.GE = GE Then
    Begin
      If Q = Nil Then Pendings := P^.Next Else Q^.Next := P^.Next;
      If GE^.Kind = EK_GENPKG Then InstPkgBody(GE, P^.Inst, P^.IR) Else InstSubBody(GE, P^.Inst, P^.IR);
      P := Pendings; Q := Nil;
      Continue;
    End;
    Q := P;
    P := P^.Next;
  End;
End;

Procedure GenInst(N : PNode);
Var GE, E : PEnt; IR : PRegion; D, Spec : PNode; Saved : TChainSave; OldPriv : Boolean; S : PSubInfo;
Begin
  GE := EntOfName(N^.A, False);
  If GE = Nil Then Exit;
  While (GE^.Alias <> Nil) And (GE^.Kind In [EK_GENPKG, EK_GENSUB]) Do GE := GE^.Alias;
  If Not (GE^.Kind In [EK_GENPKG, EK_GENSUB]) Or (GE^.Gen = Nil) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, '''' + NodeName(N^.A) + ''' n''est pas un g' + #130 + 'n' + #130 + 'rique');
    Exit;
  End;
  If (N^.Op = 0) <> (GE^.Kind = EK_GENPKG) Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 'sorte d''instanciation incorrecte');
    Exit;
  End;
  If GE^.Gen^.Body = Nil Then LoadUnitBodyFor(GE);
  Inc(Epoch);
  IR := NewRegion(RK_PKG, CurReg);
  IR^.FLev := CurReg^.FLev;
  D := GE^.Gen^.Node^.A;
  If GE^.Kind = EK_GENPKG Then
  Begin
    E := DeclEnt(EK_PKG, N^.N, N^.Ln, N^.Cl);
    E^.Pkg := IR;
    E^.InstOf := GE;
    IR^.Owner := E;
    InstFormals(GE, N, IR);
    ChainSave(Saved);
    ChainSet(GE^.Gen^.Reg);
    EnterRegion(IR);
    OldPriv := DeclPriv;
    DeclPriv := False;
    GenDecls(D^.L);
    If D^.B <> Nil Then Begin DeclPriv := True; GenDecls(D^.B); End;
    DeclPriv := OldPriv;
    FinishDecls(IR);
    ChainRestore(Saved);
    If GE^.Gen^.Body <> Nil Then InstPkgBody(GE, E, IR)
    Else PendingAdd(GE, E, IR);
    Exit;
  End;
  { sous-programme generique }
  If D^.K = NK_SUBDECL Then Spec := D^.A Else Spec := D;
  IR^.Owner := GE;
  InstFormals(GE, N, IR);
  ChainSave(Saved);
  ChainSet(GE^.Gen^.Reg);
  EnterRegion(IR);
  S := SubInfoOf(Spec, IR^.FLev + 1);
  ChainRestore(Saved);
  ParamLayout(S);
  E := DeclEnt(EK_SUB, N^.N, N^.Ln, N^.Cl);
  E^.Sub := S;
  E^.Decl := Spec;
  E^.InstOf := GE;
  S^.Fn := FuncNew(FK_SUB);
  Fn^[S^.Fn]^.Sub := E;
  Fn^[S^.Fn]^.Name := Copy(FullName(E), 1, 63);
  Fn^[S^.Fn]^.Level := S^.Level;
  SubAllAdd(E);
  MakePrimitive(E);
  { Unchecked_Conversion / Unchecked_Deallocation : intrinseques }
  If GE^.Lib And (GE^.Gen^.Body = Nil) And ((NameOf(GE^.Name) = 'UNCHECKED_CONVERSION') Or (NameOf(GE^.Name) = 'UNCHECKED_DEALLOCATION')) Then
  Begin
    S^.Intr := FrontIntrinsic(NameOf(GE^.Name));
    Exit;
  End;
  If GE^.Gen^.Body <> Nil Then InstSubBody(GE, E, IR)
  Else PendingAdd(GE, E, IR);
End;

{ ---------------- unites de compilation ---------------- }

Const
  MAX_UNITS = 400;

Type
  TUnitRec = Record
    Name : String[80];          { nom complet en majuscules (A.B.C) }
    Spec, Body : PNode;         { NK_UNIT }
    SpecFile, BodyFile : LongInt;
    State, BState : LongInt;    { 0 a faire, 1 en cours, 2 fait }
    Ent : PEnt;
    SpecReg : PRegion;
    ElabS, ElabB : LongInt;     { fonctions d'elaboration }
    Searched : Boolean;
    IsSub : Boolean;            { unite = sous-programme }
  End;
  PUnitRec = ^TUnitRec;

Var
  Units : Array[1..MAX_UNITS] Of PUnitRec;
  UnitCnt : LongInt;
  ElabOrder : Array[1..2 * MAX_UNITS] Of LongInt;
  ElabCnt : LongInt;
  SubUnits : PNode;             { sous-unites (separate) }
  SubUnitsT : PNode;
  MainUnit : LongInt;
  MainFile : String[127];

Procedure AnalyzeSpec(K : LongInt); Forward;
Procedure AnalyzeBody(K : LongInt); Forward;

Function NodeFullName(N : PNode) : String;
Begin
  If N = Nil Then Begin NodeFullName := ''; Exit; End;
  If N^.K = NK_ID Then NodeFullName := UpStr(NameOf(N^.N))
  Else If N^.K = NK_SEL Then NodeFullName := NodeFullName(N^.A) + '.' + UpStr(NameOf(N^.N))
  Else NodeFullName := '';
End;

{ nom complet d'une unite (prefixe D de la declaration) }
Function UnitName(U : PNode) : String;
Var A : PNode; S : String;
Begin
  A := U^.A;
  If A^.K = NK_GENERIC Then A := A^.A;
  If A^.K In [NK_SUBBODY, NK_SUBDECL, NK_EXPRFN, NK_RENAMESUB] Then
  Begin
    S := UpStr(NameOf(A^.A^.N));
    If A^.A^.D <> Nil Then S := NodeFullName(A^.A^.D) + '.' + S;
  End
  Else If A^.K = NK_SUBSPEC Then
  Begin
    S := UpStr(NameOf(A^.N));
    If A^.D <> Nil Then S := NodeFullName(A^.D) + '.' + S;
  End
  Else If A^.K = NK_INST Then
  Begin
    S := UpStr(NameOf(A^.N));
    If A^.D <> Nil Then S := NodeFullName(A^.D) + '.' + S;
  End
  Else
  Begin
    S := UpStr(NameOf(A^.N));
    If A^.D <> Nil Then S := NodeFullName(A^.D) + '.' + S;
  End;
  UnitName := S;
End;

Function IsBodyUnit(U : PNode) : Boolean;
Var A : PNode;
Begin
  A := U^.A;
  IsBodyUnit := (A^.K In [NK_PKGBODY, NK_SUBBODY, NK_EXPRFN, NK_TASKBODY, NK_PROTBODY]);
End;

Function FindUnit(Const Nm : String) : LongInt;
Var I : LongInt;
Begin
  FindUnit := 0;
  For I := 1 To UnitCnt Do
    If Units[I]^.Name = Nm Then Begin FindUnit := I; Exit; End;
End;

Function UnitNew(Const Nm : String) : LongInt;
Var P : PUnitRec;
Begin
  If UnitCnt >= MAX_UNITS Then Fatal('trop d''unit' + #130 + 's');
  Inc(UnitCnt);
  New(P);
  FillChar(P^, SizeOf(TUnitRec), 0);
  P^.Name := Nm;
  Units[UnitCnt] := P;
  UnitNew := UnitCnt;
End;

{ enregistre les unites d'un fichier analyse }
Procedure RegisterUnits(L : PNode; FileNo : LongInt);
Var U, Nx : PNode; K : LongInt; Nm : String;
Begin
  U := L;
  While U <> Nil Do
  Begin
    Nx := U^.Nx;
    U^.Nx := Nil;
    If U^.B <> Nil Then
    Begin
      { sous-unite }
      If SubUnits = Nil Then SubUnits := U Else SubUnitsT^.Nx := U;
      SubUnitsT := U;
    End
    Else
    Begin
      Nm := UnitName(U);
      K := FindUnit(Nm);
      If K = 0 Then K := UnitNew(Nm);
      If IsBodyUnit(U) Then
      Begin
        If (Units[K]^.Body <> Nil) Then
          ErrorAt(U^.Ln, U^.Cl, 'corps de l''unit' + #130 + ' ' + Nm + ' d' + #130 + 'j' + #133 + ' donn' + #130)
        Else
        Begin
          Units[K]^.Body := U; Units[K]^.BodyFile := FileNo;
          If U^.A^.K In [NK_SUBBODY, NK_EXPRFN] Then Units[K]^.IsSub := True;
        End;
      End
      Else
      Begin
        If Units[K]^.Spec <> Nil Then
          ErrorAt(U^.Ln, U^.Cl, 'sp' + #130 + 'cification de l''unit' + #130 + ' ' + Nm + ' d' + #130 + 'j' + #133 + ' donn' + #130)
        Else Begin Units[K]^.Spec := U; Units[K]^.SpecFile := FileNo; End;
      End;
      If (FileNo = 1) And (MainUnit = 0) Then MainUnit := K;
    End;
    U := Nx;
  End;
End;

{ ---------------- lecture des fichiers ---------------- }

Procedure ParseBuffer(Var B : TBuf; FileNo : LongInt);
Var U : PNode;
Begin
  NormalizeSource(B);
  LxBuf := B;
  TP := TokCnt;
  LexFile(FileNo);
  U := ParseUnit(FileNo);
  RegisterUnits(U, FileNo);
End;

Function ParseSourceFile(Const Path : String) : Boolean;
Var B : TBuf; I : LongInt;
Begin
  ParseSourceFile := False;
  For I := 1 To SrcCnt Do
    If UpStr(SrcName[I]) = UpStr(Path) Then Begin ParseSourceFile := True; Exit; End;
  If SrcCnt >= MAX_FILES Then Begin ErrorNoPos('trop de fichiers sources'); Exit; End;
  BufInit(B);
  If Not LoadFile(Path, B) Then Exit;
  Inc(SrcCnt);
  SrcName[SrcCnt] := Path;
  PrgFile(SrcCnt, SrcCnt, BufLines(B), FileBase(Path));
  PrgSet(1, 20);
  ParseBuffer(B, SrcCnt);
  PrgLine(SrcLines[SrcCnt]);
  ParseSourceFile := True;
End;

Function LoCase(Const S : String) : String;
Begin
  LoCase := LoStr(S);
End;

{ recherche des fichiers d'une unite (convention GNAT : a.b -> a-b.ads/.adb) }
Procedure SearchUnitFiles(Const Nm : String);
Var Dirs : Array[0..MAX_INCDIRS] Of String[127]; ND, I, J, X : LongInt; Base, Short, Last, P : String;
    Exts : Array[1..3] Of String[4];
    Bases : Array[1..6] Of String[80];
    NB : LongInt;
Begin
  ND := 0;
  Dirs[0] := FileDir(MainFile);
  For I := 1 To Opt.IncCnt Do Dirs[I] := Opt.IncDirs[I];
  ND := Opt.IncCnt;
  Base := Nm;
  For I := 1 To Length(Base) Do If Base[I] = '.' Then Base[I] := '-';
  Last := Nm;
  While Pos('.', Last) > 0 Do Delete(Last, 1, Pos('.', Last));
  Short := Copy(Base, 1, 8);
  NB := 0;
  Inc(NB); Bases[NB] := Base;
  If Short <> Base Then Begin Inc(NB); Bases[NB] := Short; End;
  P := Base; For I := 1 To Length(P) Do If P[I] = '-' Then P[I] := '_';
  If P <> Base Then Begin Inc(NB); Bases[NB] := P; Inc(NB); Bases[NB] := Copy(P, 1, 8); End;
  If (Last <> Nm) Then Begin Inc(NB); Bases[NB] := Copy(Last, 1, 8); End;
  Exts[1] := '.ADS'; Exts[2] := '.ADB'; Exts[3] := '.ADA';
  For I := 0 To ND Do
    For J := 1 To NB Do
      For X := 1 To 3 Do
      Begin
        P := Dirs[I];
        If (P <> '') And Not (P[Length(P)] In ['\', '/', ':']) Then
        Begin
          {$IFDEF OS2PC} P := P + '\'; {$ELSE} P := P + '/'; {$ENDIF}
        End;
        If FileExists(P + LoCase(Bases[J]) + LoCase(Exts[X])) Then ParseSourceFile(P + LoCase(Bases[J]) + LoCase(Exts[X]))
        Else If FileExists(P + Bases[J] + Exts[X]) Then ParseSourceFile(P + Bases[J] + Exts[X]);
      End;
End;

{ seconde partie de la bibliotheque (Corriger ADAC, voir LoadLibraryExt) }
Procedure LoadLibraryExt; Forward;
Function IsLibExtUnit(Const Nm : String) : Boolean; Forward;

Function EnsureUnit(Const Nm : String; Ln, Cl : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := FindUnit(Nm);
  If ((K = 0) Or ((Units[K]^.Spec = Nil) And (Units[K]^.Body = Nil))) And IsLibExtUnit(Nm) Then
  Begin
    LoadLibraryExt;
    K := FindUnit(Nm);
  End;
  If (K = 0) Or ((Units[K]^.Spec = Nil) And (Units[K]^.Body = Nil)) Or ((K > 0) And Not Units[K]^.Searched And (Units[K]^.Body = Nil)) Then
  Begin
    If (K = 0) Or Not Units[K]^.Searched Then
    Begin
      If K > 0 Then Units[K]^.Searched := True;
      SearchUnitFiles(Nm);
      K := FindUnit(Nm);
      If K > 0 Then Units[K]^.Searched := True;
    End;
  End;
  If (K = 0) Or ((Units[K]^.Spec = Nil) And (Units[K]^.Body = Nil)) Then
  Begin
    ErrorAt(Ln, Cl, 'unit' + #130 + ' ''' + Nm + ''' introuvable');
    EnsureUnit := 0;
    Exit;
  End;
  EnsureUnit := K;
End;

Procedure ElabAdd(F : LongInt);
Var I : LongInt;
Begin
  If F <= 0 Then Exit;
  For I := 1 To ElabCnt Do If ElabOrder[I] = F Then Exit;
  Inc(ElabCnt);
  ElabOrder[ElabCnt] := F;
End;

{ clauses de contexte : unites citees }
Procedure ContextUnits(U : PNode; CtxReg : PRegion);
Var C, X : PNode; K : LongInt; Nm, P : String; I : LongInt;
Begin
  C := U^.L;
  While C <> Nil Do
  Begin
    If C^.K = NK_WITH Then
    Begin
      X := C^.L;
      While X <> Nil Do
      Begin
        Nm := NodeFullName(X);
        { parents d'abord }
        P := '';
        For I := 1 To Length(Nm) Do
        Begin
          If Nm[I] = '.' Then
          Begin
            K := EnsureUnit(P, X^.Ln, X^.Cl);
            If K > 0 Then AnalyzeSpec(K);
          End;
          P := P + Nm[I];
        End;
        K := EnsureUnit(Nm, X^.Ln, X^.Cl);
        If K > 0 Then AnalyzeSpec(K);
        X := X^.Nx;
      End;
    End;
    C := C^.Nx;
  End;
End;

{ clauses use du contexte, dans la region CtxReg (deja dans la chaine) }
Procedure ContextUses(U : PNode);
Var C : PNode;
Begin
  C := U^.L;
  While C <> Nil Do
  Begin
    If (C^.K = NK_USE) Or (C^.K = NK_USETYPE) Then GenUse(C)
    Else If C^.K = NK_PRAGMA Then GenPragmaDecl(C);
    C := C^.Nx;
  End;
End;

{ fonction d'elaboration : contexte de production }
Procedure ElabBegin(Var Saved : TGenCtx; Const Nm : String; Var F : LongInt);
Begin
  SaveCtx(Saved);
  F := FuncNew(FK_ELAB);
  Fn^[F]^.Name := Copy('elab_' + Nm, 1, 63);
  Fn^[F]^.Level := 1;
  G.Fn_ := F; CurFn := F;
  G.Level := 1;
  G.Sub := Nil;
  G.ReturnLab := NewLabel;
  G.RetSlot := LocalAlloc(8, 4);
  CurStmtLn := 0;
End;

Procedure ElabEnd(Var Saved : TGenCtx; F : LongInt);
Begin
  EmitLabel(G.ReturnLab);
  Emit(IR_RET, 0, VK_NONE, G.RetSlot);
  If G.ErrUsed <> 0 Then Begin EmitLabel(G.ErrLab); CallLibIR('Throw_Range', VK_NONE); End;
  If G.IdxUsed <> 0 Then Begin EmitLabel(G.IdxLab); CallLibIR('Throw_Index', VK_NONE); End;
  If (ErrCnt = 0) And Not Opt.SyntaxOnly Then BackendFunc(F) Else IRCnt := 0;
  Fn^[F]^.Done := True;
  RestoreCtx(Saved);
End;

{ region parente d'une unite (unite fille : specification du parent) }
Function ParentRegion(Const Nm : String) : PRegion;
Var P : String; K : LongInt;
Begin
  ParentRegion := RLib;
  If Pos('.', Nm) = 0 Then Exit;
  P := Nm;
  While (Length(P) > 0) And (P[Length(P)] <> '.') Do Delete(P, Length(P), 1);
  Delete(P, Length(P), 1);
  K := FindUnit(P);
  If (K > 0) And (Units[K]^.SpecReg <> Nil) Then ParentRegion := Units[K]^.SpecReg;
End;

Function ParentEnt(Const Nm : String) : PEnt;
Var P : String; K : LongInt;
Begin
  ParentEnt := Nil;
  If Pos('.', Nm) = 0 Then Exit;
  P := Nm;
  While (Length(P) > 0) And (P[Length(P)] <> '.') Do Delete(P, Length(P), 1);
  Delete(P, Length(P), 1);
  K := FindUnit(P);
  If K > 0 Then ParentEnt := Units[K]^.Ent;
End;

Procedure LinkChild(E : PEnt; Const Nm : String);
Var P : PEnt;
Begin
  P := ParentEnt(Nm);
  If P <> Nil Then
  Begin
    E^.Sib := P^.Child;
    P^.Child := E;
  End;
End;

Function BssOfName(Const Nm : String) : LongInt;
Var E : PEnt;
Begin
  BssOfName := 0;
  If ZRt = Nil Then Exit;
  E := FindIn(ZRt, NameId(Nm));
  If (E = Nil) Or (E^.Lev <> 0) Then Fatal('variable Z_Rt.' + Nm + ' absente');
  BssOfName := E^.Ofs;
End;

Procedure AnalyzeSpec(K : LongInt);
Var U : PUnitRec; N, A : PNode; Ctx, R : PRegion; Saved : TGenCtx; CS : TChainSave; F : LongInt; E : PEnt;
    OldNC : Boolean;
Begin
  U := Units[K];
  If U^.State <> 0 Then Exit;
  U^.State := 1;
  N := U^.Spec;
  If N = Nil Then
  Begin
    { sous-programme sans specification : le corps tient lieu de specification }
    U^.State := 2;
    If U^.Body <> Nil Then AnalyzeBody(K);
    Exit;
  End;
  OldNC := NoChecks;
  ContextUnits(N, Nil);
  { parent d'une unite fille }
  If Pos('.', U^.Name) > 0 Then
  Begin
    F := FindUnit(Copy(U^.Name, 1, Length(U^.Name)));
    R := ParentRegion(U^.Name);
  End;
  ChainSave(CS);
  Ctx := NewRegion(RK_BLOCK, ParentRegion(U^.Name));
  Ctx^.FLev := 0;
  Ctx^.Lib := (U^.SpecFile = 0);
  ChainSet(Ctx);
  ContextUses(N);
  ElabBegin(Saved, U^.Name, F);
  U^.ElabS := F;
  A := N^.A;
  Case A^.K Of
    NK_PKGSPEC :
      Begin
        E := NewEnt(EK_PKG, A^.N, ParentRegion(U^.Name));
        E^.Ln := A^.Ln; E^.Cl := A^.Cl; E^.Decl := A;
        R := NewRegion(RK_PKG, Ctx);
        R^.Owner := E;
        R^.FLev := 0;
        R^.Lib := Ctx^.Lib;
        E^.Pkg := R;
        U^.Ent := E; U^.SpecReg := R;
        LinkChild(E, U^.Name);
        If U^.Name = 'Z_RT' Then ZRt := R;
        GenPkgSpecIn(A, E, R);
        If U^.Name = 'Z_RT' Then
        Begin
          SSPtrOfs := BssOfName('SS_PTR');
          CurLineOfs := BssOfName('CUR_LINE');
        End;
      End;
    NK_GENERIC :
      Begin
        GenGeneric(A);
        E := CurReg^.Last;
        { le generique est visible dans la bibliotheque }
        If E <> Nil Then
        Begin
          E^.Region := ParentRegion(U^.Name);
          U^.Ent := E;
          LinkChild(E, U^.Name);
        End;
      End;
    NK_SUBDECL, NK_SUBSPEC :
      Begin
        If A^.K = NK_SUBDECL Then E := DeclSub(A^.A, False) Else E := DeclSub(A, False);
        E^.Region := ParentRegion(U^.Name);
        U^.Ent := E;
        U^.IsSub := True;
        LinkChild(E, U^.Name);
      End;
    NK_INST, NK_RENAMEPKG, NK_RENAMESUB :
      Begin
        GenDecl(A);
        E := CurReg^.Last;
        If E <> Nil Then
        Begin
          U^.Ent := E;
          LinkChild(E, U^.Name);
          { visible dans la bibliotheque }
          If Pos('.', U^.Name) = 0 Then
            With NewEnt(E^.Kind, E^.Name, RLib)^ Do
            Begin
              Alias := E; Pkg := E^.Pkg; PkgBody := E^.PkgBody; Sub := E^.Sub; Gen := E^.Gen;
            End;
          If E^.Kind = EK_PKG Then U^.SpecReg := E^.Pkg;
        End;
      End;
  Else
    ErrorAt(A^.Ln, A^.Cl, 'unit' + #130 + ' de biblioth' + #138 + 'que non prise en charge');
  End;
  ElabEnd(Saved, F);
  ChainRestore(CS);
  NoChecks := OldNC;
  U^.State := 2;
  ElabAdd(U^.ElabS);
End;

Procedure AnalyzeBody(K : LongInt);
Var U : PUnitRec; N, A : PNode; Ctx : PRegion; Saved : TGenCtx; CS : TChainSave; F : LongInt; E : PEnt;
    OldNC : Boolean; S : PSubInfo; GE : PEnt;
Begin
  U := Units[K];
  If U^.BState <> 0 Then Exit;
  N := U^.Body;
  If N = Nil Then Begin U^.BState := 2; Exit; End;
  If (U^.Spec <> Nil) And (U^.State = 0) Then AnalyzeSpec(K);
  U^.BState := 1;
  OldNC := NoChecks;
  ContextUnits(N, Nil);
  ChainSave(CS);
  If U^.SpecReg <> Nil Then Ctx := NewRegion(RK_BLOCK, U^.SpecReg^.Parent)
  Else Ctx := NewRegion(RK_BLOCK, ParentRegion(U^.Name));
  Ctx^.FLev := 0;
  Ctx^.Lib := (U^.BodyFile = 0);
  If (U^.Spec <> Nil) And (U^.Ent <> Nil) And (U^.SpecReg <> Nil) Then
  Begin
    { corps de paquetage : le contexte de la specification reste visible }
    Ctx^.Parent := U^.SpecReg^.Parent;
  End;
  ChainSet(Ctx);
  ContextUses(N);
  ElabBegin(Saved, U^.Name + '_body', F);
  U^.ElabB := F;
  A := N^.A;
  Case A^.K Of
    NK_PKGBODY :
      Begin
        E := U^.Ent;
        If (E = Nil) Then
          ErrorAt(A^.Ln, A^.Cl, 'sp' + #130 + 'cification du paquetage ' + U^.Name + ' introuvable')
        Else If E^.Kind = EK_GENPKG Then
        Begin
          E^.Gen^.Body := A;
          E^.Gen^.BodyReg := Ctx;
          PendingRun(E);
        End
        Else
        Begin
          GenPkgBodyIn(A, E, E^.Pkg);
        End;
      End;
    NK_SUBBODY, NK_EXPRFN :
      Begin
        E := U^.Ent;
        If (E <> Nil) And (E^.Kind = EK_GENSUB) Then
        Begin
          E^.Gen^.Body := A;
          E^.Gen^.BodyReg := Ctx;
          PendingRun(E);
        End
        Else
        Begin
          If (E = Nil) Or (E^.Sub = Nil) Then
          Begin
            E := DeclSub(A^.A, False);
            E^.Region := ParentRegion(U^.Name);
            U^.Ent := E;
            LinkChild(E, U^.Name);
          End;
          GenSubBody(E, A);
        End;
      End;
  Else
    ErrorAt(A^.Ln, A^.Cl, 'corps d''unit' + #130 + ' non pris en charge');
  End;
  ElabEnd(Saved, F);
  ChainRestore(CS);
  NoChecks := OldNC;
  U^.BState := 2;
  ElabAdd(U^.ElabB);
  If (S = Nil) And (GE = Nil) Then ;
End;

Function LibcRegion : PRegion;
Var K : LongInt;
Begin
  LibcRegion := Nil;
  LoadLibraryExt;
  K := FindUnit('Z_LIBC');
  If K = 0 Then Exit;
  If Units[K]^.State = 0 Then AnalyzeSpec(K);
  LibcRegion := Units[K]^.SpecReg;
End;

Function ImplicitUnit(Id : LongInt) : Boolean;
Var K : LongInt;
Begin
  ImplicitUnit := False;
  If NameOf(Id) <> 'ASCII' Then Exit;
  LoadLibraryExt;
  K := FindUnit('ASCII');
  If (K = 0) Or (Units[K]^.State <> 0) Then Exit;
  AnalyzeSpec(K);
  ImplicitUnit := True;
End;

{ corps d'une unite de bibliotheque demande par une instanciation }
Procedure LoadUnitBodyFor(E : PEnt);
Var I : LongInt;
Begin
  For I := 1 To UnitCnt Do
    If (Units[I]^.Ent = E) Or ((Units[I]^.SpecReg <> Nil) And (E^.Region = Units[I]^.SpecReg)) Then
    Begin
      If Units[I]^.Body = Nil Then
      Begin
        If Not Units[I]^.Searched Then Begin Units[I]^.Searched := True; SearchUnitFiles(Units[I]^.Name); End;
      End;
      If (Units[I]^.Body <> Nil) And (Units[I]^.BState = 0) Then AnalyzeBody(I);
      Exit;
    End;
End;

{ ---------------- sous-unites ---------------- }

Procedure GenStubBody(N : PNode);
Var U, A : PNode; Nm : LongInt; E : PEnt; S : PSubInfo; Path, Base : String; Found : Boolean;
Begin
  If N^.Op = 1 Then Nm := N^.N Else Nm := N^.A^.N;
  Found := False;
  U := Nil;
  For Found := False To True Do
  Begin
    U := SubUnits;
    While U <> Nil Do
    Begin
      A := U^.A;
      If ((N^.Op = 1) And (A^.K = NK_PKGBODY) And (A^.N = Nm)) Or
         ((N^.Op <> 1) And (A^.K In [NK_SUBBODY, NK_EXPRFN]) And (A^.A^.N = Nm)) Then Break;
      U := U^.Nx;
    End;
    If U <> Nil Then Break;
    If Not Found Then
    Begin
      { fichier parent-nom.adb }
      Base := LoStr(FileBase(SrcName[(N^.Cl Shr 16) And $FF]));
      If Pos('.', Base) > 0 Then Base := Copy(Base, 1, Pos('.', Base) - 1);
      Path := FileDir(SrcName[(N^.Cl Shr 16) And $FF]);
      If (Path <> '') And Not (Path[Length(Path)] In ['\', '/', ':']) Then
      Begin
        {$IFDEF OS2PC} Path := Path + '\'; {$ELSE} Path := Path + '/'; {$ENDIF}
      End;
      If FileExists(Path + Base + '-' + LoStr(NameOf(Nm)) + '.adb') Then ParseSourceFile(Path + Base + '-' + LoStr(NameOf(Nm)) + '.adb')
      Else If FileExists(Path + UpStr(Base + '-' + NameOf(Nm)) + '.ADB') Then ParseSourceFile(Path + UpStr(Base + '-' + NameOf(Nm)) + '.ADB')
      { nom court 8.3 : 8 premiers caracteres de parent-nom }
      Else If FileExists(Path + Copy(Base + '-' + LoStr(NameOf(Nm)), 1, 8) + '.adb') Then ParseSourceFile(Path + Copy(Base + '-' + LoStr(NameOf(Nm)), 1, 8) + '.adb')
      Else If FileExists(Path + UpStr(Copy(Base + '-' + NameOf(Nm), 1, 8)) + '.ADB') Then ParseSourceFile(Path + UpStr(Copy(Base + '-' + NameOf(Nm), 1, 8)) + '.ADB');
    End;
  End;
  If U = Nil Then
  Begin
    ErrorAt(N^.Ln, N^.Cl, 'sous-unit' + #130 + ' ''' + DispOf(Nm) + ''' introuvable');
    Exit;
  End;
  ContextUnits(U, Nil);
  ContextUses(U);
  A := U^.A;
  If N^.Op = 1 Then GenPkgBody(A)
  Else
  Begin
    E := FindSpec(N^.A, S);
    If E = Nil Then E := DeclSub(N^.A, False);
    GenSubBody(E, A);
  End;
End;

{ ---------------- fonction d'entree ---------------- }





Var
  EntryFn : LongInt;

Procedure GenEntry;
Var I : LongInt; Saved : TGenCtx; E : PEnt; Ret : LongInt;
Begin
  SaveCtx(Saved);
  EntryFn := FuncNew(FK_ENTRY);
  Fn^[EntryFn]^.Name := 'entree';
  G.Fn_ := EntryFn; CurFn := EntryFn;
  G.Level := 1;
  G.RetSlot := LocalAlloc(8, 4);
  Emit(IR_ENTRYOS, 0, 0, 0);
  For I := 1 To ElabCnt Do Emit(IR_CALL, ElabOrder[I], VK_NONE, 0);
  Ret := 0;
  If (MainUnit > 0) And (Units[MainUnit]^.Ent <> Nil) Then
  Begin
    E := Units[MainUnit]^.Ent;
    If (E^.Kind = EK_SUB) And (E^.Sub <> Nil) Then
    Begin
      If E^.Sub^.NP > 0 Then ErrorNoPos('le sous-programme principal ne doit pas avoir de param' + #138 + 'tres')
      Else If E^.Sub^.IsFunc Then
      Begin
        If Not IsInteger(E^.Sub^.RetTy) Then ErrorNoPos('la fonction principale doit renvoyer un entier')
        Else
        Begin
          Emit(IR_CALL, E^.Sub^.Fn, RetVKOf(E^.Sub^.RetTy), 0);
          If VSizeOf(E^.Sub^.RetTy) = 8 Then Emit(IR_CONV, C_I8, C_I4, 0);
          Emit(IR_STBSS, BssOfName('EXIT_STATUS'), M_I4, 4);
        End;
      End
      Else Emit(IR_CALL, E^.Sub^.Fn, VK_NONE, 0);
    End;
  End;
  CallLibIR('Finish', VK_NONE);
  Emit(IR_RET, 0, VK_NONE, G.RetSlot);
  If ErrCnt = 0 Then BackendFunc(EntryFn) Else IRCnt := 0;
  RestoreCtx(Saved);
End;

{ ==================================================================== }
{ Partie 11 bis - Taches et objets proteges (sous-ensemble sequentiel) }
{ ==================================================================== }
{ Le code produit n'a qu'un seul fil d'execution. Ce qui suit est donc
  une traduction vers des constructions sequentielles :

  - objet protege unique (protected P is ... end P;) : devient un
    paquetage P (operations visibles, donnees privees) ; un appel
    P.Op (...) est un appel de sous-programme du paquetage ;
  - type protege (protected type PT is ...) : devient un paquetage
    generique sans parametre ; chaque objet X : PT; en est une instance
    (X.Op (...) marche donc comme pour un objet unique) ; pas de
    discriminant, pas de tableau d'objets proteges ;
  - entree protegee (entry E (...) when Barriere is ...) : procedure ;
    si la barriere est fausse a l'appel, aucune autre tache ne pourra
    l'ouvrir : Program_Error (interblocage) ;
  - tache sans entree (task T; ou task type TT; puis X : TT;) : son
    corps devient une procedure, appelee a l'activation, c'est-a-dire
    a la fin de la partie declarative ou elle est declaree (pour une
    tache declaree dans une specification de paquetage : a la fin de la
    partie declarative du corps) ; la tache s'execute jusqu'au bout
    avant la suite du programme (delay attend vraiment) ;
  - les entrees de tache, accept, select, requeue et abort ne sont pas
    pris en charge (message d'erreur). }

Const
  MAX_TACT = 256;

Var
  TActReg : Array[0..MAX_TACT - 1] Of PRegion;   { region d'activation }
  TActProc : Array[0..MAX_TACT - 1] Of LongInt;  { procedure du corps }
  TActLn, TActCl : Array[0..MAX_TACT - 1] Of LongInt;
  TActDone : Array[0..MAX_TACT - 1] Of Boolean;
  TActN : LongInt;
  TTypeName : Array[0..MAX_TACT - 1] Of LongInt; { types taches }
  TTypeN : LongInt;
  PTypeName : Array[0..MAX_TACT - 1] Of LongInt; { types proteges }
  PTypeN : LongInt;

Procedure TaskActAdd(Proc, Ln, Cl : LongInt);
Begin
  If TActN >= MAX_TACT Then Begin ErrorAt(Ln, Cl, 'trop de t' + #131 + 'ches'); Exit; End;
  TActReg[TActN] := CurReg; TActProc[TActN] := Proc;
  TActLn[TActN] := Ln; TActCl[TActN] := Cl; TActDone[TActN] := False;
  Inc(TActN);
End;

{ activation des taches de la region R (fin de partie declarative) }
Procedure TaskActivate(R : PRegion);
Var I : LongInt; C, Id : PNode;
Begin
  If (R = Nil) Or (R^.Kind = RK_PKG) Then Exit;
  For I := 0 To TActN - 1 Do
    If Not TActDone[I] And ((TActReg[I] = R) Or ((R^.Spec <> Nil) And (TActReg[I] = R^.Spec))) Then
    Begin
      TActDone[I] := True;
      Id := NewNode(NK_ID, TActLn[I], TActCl[I]); Id^.N := TActProc[I];
      C := NewNode(NK_CALLST, TActLn[I], TActCl[I]); C^.A := Id;
      GenStmt(C);
    End;
End;

{ X, Y : TT;  (TT type tache ou type protege) : vrai si traite }
Function TaskObjDecl(N : PNode) : Boolean;
Var I, Nm : LongInt; X, In_ : PNode; IsTask, IsProt : Boolean;
Begin
  TaskObjDecl := False;
  If N^.A = Nil Then Exit;
  X := N^.A;
  If (X^.K = NK_SUBIND) And (X^.B = Nil) Then X := X^.A;
  If (X = Nil) Or (X^.K <> NK_ID) Then Exit;
  Nm := X^.N;
  IsTask := False; IsProt := False;
  For I := 0 To TTypeN - 1 Do If TTypeName[I] = Nm Then IsTask := True;
  For I := 0 To PTypeN - 1 Do If PTypeName[I] = Nm Then IsProt := True;
  If Not (IsTask Or IsProt) Then Exit;
  { un objet du meme nom declare plus pres masquerait le type : on
    accepte la simplification (les noms des types taches sont rares) }
  X := N^.L;
  While X <> Nil Do
  Begin
    If IsTask Then TaskActAdd(Nm, X^.Ln, X^.Cl)
    Else
    Begin
      In_ := NewNode(NK_INST, X^.Ln, X^.Cl);
      In_^.Op := 0; In_^.N := X^.N;
      In_^.A := NewNode(NK_ID, N^.Ln, N^.Cl); In_^.A^.N := Nm;
      GenDecl(In_);
    End;
    X := X^.Nx;
  End;
  TaskObjDecl := True;
End;

{ declarations d'un objet protege -> declarations de paquetage }
Function ProtDecls(L : PNode) : PNode;
Var H, T, X, Nx, D, S : PNode;
Begin
  H := Nil; T := Nil;
  X := L;
  While X <> Nil Do
  Begin
    Nx := X^.Nx;
    D := Nil;
    Case X^.K Of
      NK_SUBSPEC :
        Begin
          D := NewNode(NK_SUBDECL, X^.Ln, X^.Cl); D^.A := X; X^.Nx := Nil;
        End;
      NK_ENTRYDECL :
        Begin
          If X^.A <> Nil Then ErrorAt(X^.Ln, X^.Cl, 'famille d''entr' + #130 + 'es non prise en charge');
          S := NewNode(NK_SUBSPEC, X^.Ln, X^.Cl);
          S^.Op := 0; S^.N := X^.N; S^.L := X^.L;
          D := NewNode(NK_SUBDECL, X^.Ln, X^.Cl); D^.A := S;
        End;
      NK_COMP :
        Begin
          D := NewNode(NK_OBJDECL, X^.Ln, X^.Cl);
          D^.L := X^.L; D^.A := X^.A; D^.B := X^.B;
          If X^.F = 1 Then D^.F := 2;
        End;
    Else
      D := X; X^.Nx := Nil;
    End;
    D^.Nx := Nil;
    ListAdd(H, T, D);
    X := Nx;
  End;
  ProtDecls := H;
End;

Procedure GenTaskDecl(N : PNode);
Var P, G : PNode;
Begin
  If N^.K = NK_TASKDECL Then
  Begin
    If N^.B <> Nil Then
    Begin
      ErrorAt(N^.Ln, N^.Cl, 'entr' + #130 + 'es de t' + #131 + 'che (rendez-vous) non prises en charge : ADAC ex' + #130 + 'cute les t' + #131 + 'ches sans entr' + #130 + 'e');
      Exit;
    End;
    If N^.D <> Nil Then Begin ErrorAt(N^.Ln, N^.Cl, 'type t' + #131 + 'che ' + #133 + ' discriminants non pris en charge'); Exit; End;
    If N^.Op = 1 Then
    Begin
      If TTypeN < MAX_TACT Then Begin TTypeName[TTypeN] := N^.N; Inc(TTypeN); End;
    End
    Else TaskActAdd(N^.N, N^.Ln, N^.Cl);
    Exit;
  End;
  { objet protege -> paquetage (generique pour un type) }
  If N^.D <> Nil Then Begin ErrorAt(N^.Ln, N^.Cl, 'type prot' + #130 + 'g' + #130 + ' ' + #133 + ' discriminants non pris en charge'); Exit; End;
  P := NewNode(NK_PKGSPEC, N^.Ln, N^.Cl);
  P^.N := N^.N;
  P^.L := ProtDecls(N^.B);
  If N^.C <> Nil Then Begin P^.B := ProtDecls(N^.C); P^.F := 1; End;
  If N^.Op = 1 Then
  Begin
    If PTypeN < MAX_TACT Then Begin PTypeName[PTypeN] := N^.N; Inc(PTypeN); End;
    G := NewNode(NK_GENERIC, N^.Ln, N^.Cl);
    G^.A := P;
    GenDecl(G);
  End
  Else GenDecl(P);
End;

Procedure GenTaskBody(N : PNode);
Var B, S, X, Nx, H, T, D, IfN, Cnd, Rs, Nul : PNode;
Begin
  If N^.K = NK_TASKBODY Then
  Begin
    { corps de tache -> procedure appelee a l'activation }
    S := NewNode(NK_SUBSPEC, N^.Ln, N^.Cl);
    S^.Op := 0; S^.N := N^.N;
    B := NewNode(NK_SUBBODY, N^.Ln, N^.Cl);
    B^.A := S; B^.L := N^.L; B^.B := N^.B; B^.C := N^.C;
    GenDecl(B);
    Exit;
  End;
  { corps protege -> corps de paquetage }
  H := Nil; T := Nil;
  X := N^.L;
  While X <> Nil Do
  Begin
    Nx := X^.Nx;
    If X^.K = NK_ENTRYBODY Then
    Begin
      S := NewNode(NK_SUBSPEC, X^.Ln, X^.Cl);
      S^.Op := 0; S^.N := X^.N; S^.L := X^.L;
      { barriere fermee : personne d'autre ne l'ouvrira }
      Nul := NewNode(NK_NULLST, X^.Ln, X^.Cl);
      Rs := NewNode(NK_RAISE, X^.Ln, X^.Cl);
      Rs^.A := NewNode(NK_ID, X^.Ln, X^.Cl); Rs^.A^.N := NameId('PROGRAM_ERROR');
      Rs^.B := NewNode(NK_STR, X^.Ln, X^.Cl);
      Rs^.B^.N := SLitOf('barri' + #138 + 're ferm' + #130 + 'e (interblocage)');
      Cnd := NewNode(NK_COND, X^.Ln, X^.Cl);
      Cnd^.A := X^.A; Cnd^.L := Nul;
      IfN := NewNode(NK_IF, X^.Ln, X^.Cl);
      IfN^.L := Cnd; IfN^.B := Rs;
      IfN^.Nx := X^.D;
      D := NewNode(NK_SUBBODY, X^.Ln, X^.Cl);
      D^.A := S; D^.L := X^.B; D^.B := IfN; D^.C := X^.C;
    End
    Else Begin D := X; End;
    D^.Nx := Nil;
    ListAdd(H, T, D);
    X := Nx;
  End;
  B := NewNode(NK_PKGBODY, N^.Ln, N^.Cl);
  B^.N := N^.N; B^.L := H;
  GenDecl(B);
End;

Procedure GenTaskStmt(S : PNode);
Begin
  ErrorAt(S^.Ln, S^.Cl, 'instruction de t' + #131 + 'che (accept, select, requeue, abort) non prise en charge');
End;

{ ==================================================================== }
{ Bibliotheque Ada integree (texte source, emballe par l'outil de     }
{ construction) : Z_Rt, Standard, Ada.*, Interfaces, System.         }
{ ==================================================================== }

Const
  ZLIB_EXT = 1288;
  ZLIB_COUNT = 1768;
  ZLIB_LINES : Array[1..ZLIB_COUNT] Of String[240] = (
    #10#10#10'package Z_Rt is'#10'   pragma Suppress (All_Checks);'#10#10'   SS_Ptr      : Integer;'#10'   SS_End      : Integer;'#10'   Cur_Line    : Integer;'#10'   Exit_Status : Integer;'#10'   Msg_Len     : Integer;'#10,
    '   Msg_Buf     : String (1 .. 200);'#10'   Os_Error    : Integer;'#10#10'   Assertion_Error : exception;'#10#10'   type Word64 is mod 2 ** 64;'#10'   function To_W64 (X : Long_Long_Integer) return Word64;'#10,
    '   pragma Import (Intrinsic, To_W64, "NOP");'#10'   function From_W64 (X : Word64) return Long_Long_Integer;'#10'   pragma Import (Intrinsic, From_W64, "NOP");'#10,
    '   function W_Shl (V : Word64; N : Natural) return Word64;'#10'   pragma Import (Intrinsic, W_Shl, "SHIFT_LEFT");'#10'   function W_Shr (V : Word64; N : Natural) return Word64;'#10,
    '   pragma Import (Intrinsic, W_Shr, "SHIFT_RIGHT");'#10#10#10'   function Peek (A : Integer) return Integer;'#10'   pragma Import (Intrinsic, Peek, "PEEK");'#10'   procedure Poke (A, V : Integer);'#10,
    '   pragma Import (Intrinsic, Poke, "POKE");'#10'   function Peek_W (A : Integer) return Integer;'#10'   pragma Import (Intrinsic, Peek_W, "PEEKW");'#10'   procedure Poke_W (A, V : Integer);'#10,
    '   pragma Import (Intrinsic, Poke_W, "POKEW");'#10'   function Peek_B (A : Integer) return Integer;'#10'   pragma Import (Intrinsic, Peek_B, "PEEKB");'#10'   procedure Poke_B (A, V : Integer);'#10,
    '   pragma Import (Intrinsic, Poke_B, "POKEB");'#10'   procedure Mem_Move (Dst, Src, N : Integer);'#10'   pragma Import (Intrinsic, Mem_Move, "MEMMOVE");'#10'   procedure Mem_Set (Dst, V, N : Integer);'#10,
    '   pragma Import (Intrinsic, Mem_Set, "MEMSET");'#10'   function Alloc (N : Integer) return Integer;'#10'   pragma Import (Intrinsic, Alloc, "ALLOC");'#10'   procedure Set_Heap (P, E : Integer);'#10,
    '   pragma Import (Intrinsic, Set_Heap, "SETHEAP");'#10'   function Startup (I : Integer) return Integer;'#10'   pragma Import (Intrinsic, Startup, "STARTUPINFO");'#10,
    '   function Startup_Addr (I : Integer) return Integer;'#10'   pragma Import (Intrinsic, Startup_Addr, "STARTUPADDR");'#10'   function Call_Fn (F, A : Integer) return Integer;'#10,
    '   pragma Import (Intrinsic, Call_Fn, "CALLFN");'#10'   procedure Throw_Raw (E : Integer);'#10'   pragma Import (Intrinsic, Throw_Raw, "THROWRAW");'#10,
    '   function Trunc_I8 (X : Long_Float) return Long_Long_Integer;'#10'   pragma Import (Intrinsic, Trunc_I8, "TRUNC_I8");'#10'   function F_Sqrt (X : Long_Float) return Long_Float;'#10,
    '   pragma Import (Intrinsic, F_Sqrt, "SQRT");'#10'   function F_Sin (X : Long_Float) return Long_Float;'#10'   pragma Import (Intrinsic, F_Sin, "SIN");'#10'   function F_Cos (X : Long_Float) return Long_Float;'#10,
    '   pragma Import (Intrinsic, F_Cos, "COS");'#10'   function F_Tan (X : Long_Float) return Long_Float;'#10'   pragma Import (Intrinsic, F_Tan, "TAN");'#10'   function F_Atan (X : Long_Float) return Long_Float;'#10,
    '   pragma Import (Intrinsic, F_Atan, "ATAN");'#10'   function F_Atan2 (Y, X : Long_Float) return Long_Float;'#10'   pragma Import (Intrinsic, F_Atan2, "ATAN2");'#10,
    '   function F_Exp (X : Long_Float) return Long_Float;'#10'   pragma Import (Intrinsic, F_Exp, "EXP");'#10'   function F_Log (X : Long_Float) return Long_Float;'#10'   pragma Import (Intrinsic, F_Log, "LOG");'#10,
    '   function F_Floor (X : Long_Float) return Long_Float;'#10'   pragma Import (Intrinsic, F_Floor, "FLOOR");'#10'   function F_Ceiling (X : Long_Float) return Long_Float;'#10,
    '   pragma Import (Intrinsic, F_Ceiling, "CEILING");'#10'   function F_Round_Even (X : Long_Float) return Long_Float;'#10'   pragma Import (Intrinsic, F_Round_Even, "ROUNDEVEN");'#10,
    '   function F_Truncate (X : Long_Float) return Long_Float;'#10'   pragma Import (Intrinsic, F_Truncate, "TRUNCATE");'#10'   function F_Abs (X : Long_Float) return Long_Float;'#10,
    '   pragma Import (Intrinsic, F_Abs, "FABS");'#10'   function F_Is_NaN (X : Long_Float) return Boolean;'#10'   pragma Import (Intrinsic, F_Is_NaN, "ISNAN");'#10,
    '   function F_Mod (X, Y : Long_Float) return Long_Float;'#10'   pragma Import (Intrinsic, F_Mod, "FMOD");'#10'   function Fat_Data (F : Long_Long_Integer) return Integer;'#10,
    '   pragma Import (Intrinsic, Fat_Data, "FAT_DATA");'#10'   function Fat_Bounds (F : Long_Long_Integer) return Integer;'#10'   pragma Import (Intrinsic, Fat_Bounds, "FAT_BOUNDS");'#10,
    '   function Make_Fat (Data, Bnd : Integer) return Long_Long_Integer;'#10'   pragma Import (Intrinsic, Make_Fat, "MAKE_FAT");'#10'   function Target return Integer;'#10,
    '   pragma Import (Intrinsic, Target, "TARGET");'#10'   function Shr (V : Integer; N : Natural) return Integer;'#10'   pragma Import (Intrinsic, Shr, "SHIFT_RIGHT");'#10,
    '   function Shl (V : Integer; N : Natural) return Integer;'#10'   pragma Import (Intrinsic, Shl, "SHIFT_LEFT");'#10'   function Shr8 (V : Long_Long_Integer; N : Natural) return Long_Long_Integer;'#10,
    '   pragma Import (Intrinsic, Shr8, "SHIFT_RIGHT");'#10'   function Shl8 (V : Long_Long_Integer; N : Natural) return Long_Long_Integer;'#10'   pragma Import (Intrinsic, Shl8, "SHIFT_LEFT");'#10'#if LINUX then'#10,
    '   function Syscall (A, B, C, D : Integer) return Integer;'#10'   pragma Import (Intrinsic, Syscall, "SYSCALL");'#10'#end if;'#10'#if DOS then'#10'   procedure Intr (No, Regs : Integer);'#10,
    '   pragma Import (Intrinsic, Intr, "INTR");'#10'#end if;'#10#10#10'   procedure Os_Init;'#10'   function Os_Write (Fd, A, N : Integer) return Integer;'#10'   function Os_Read (Fd, A, N : Integer) return Integer;'#10,
    '   function Os_Open (Name : String; Mode : Integer) return Integer;'#10'   procedure Os_Close (Fd : Integer);'#10'   function Os_Delete (Name : String) return Boolean;'#10,
    '   function Os_Rename (Old_Name, New_Name : String) return Boolean;'#10'   function Os_Exists (Name : String) return Boolean;'#10'   function Os_Seek (Fd, Ofs, Origin : Integer) return Integer;'#10,
    '   function Os_Alloc (N : Integer) return Integer;'#10'   procedure Os_Exit (Code : Integer);'#10'   procedure Os_Sleep (Ms : Integer);'#10'   function Os_Now return Long_Long_Integer;'#10,
    '   function Os_Ticks return Long_Long_Integer;'#10'   function Os_Is_Console (Fd : Integer) return Boolean;'#10'   function Arg_Count return Natural;'#10'   function Arg (N : Natural) return String;'#10,
    '   function Get_Env (Name : String) return String;'#10'   function Env_Exists (Name : String) return Boolean;'#10#10#10'   procedure Out_Put (A, N : Integer);'#10'   procedure Out_Char (C : Character);'#10,
    '   procedure Out_Str (S : String);'#10'   procedure Out_Flush;'#10'   procedure Out_Line;'#10'   procedure Register_Flush (Fd_A, Buf_A, Len_A : Integer);'#10'   procedure Flush_All;'#10#10#10,
    '   function SS_Alloc (N : Integer) return Integer;'#10'   function SS_Ret_Arr (F : Long_Long_Integer; ND, ES, Mark : Integer) return Long_Long_Integer;'#10,
    '   function SS_Ret_Rec (A, Size, Mark : Integer) return Integer;'#10'   procedure MoreHeap (Size : Integer);'#10'   function Heap_Copy (A, Size : Integer) return Integer;'#10,
    '   function Heap_Copy_Obj (A : Integer) return Integer;'#10'   function Alloc_Arr (F : Long_Long_Integer; ND, ES : Integer) return Integer;'#10'   function Alloc_Bnd (B, ND, ES : Integer) return Integer;'#10,
    '   function Obj_Arr (B, ND, ES, On_Heap : Integer) return Long_Long_Integer;'#10'   function Obj_Copy_Arr (F : Long_Long_Integer; ND, ES, On_Heap : Integer) return Long_Long_Integer;'#10,
    '   function Obj_Copy_Rec (A, On_Heap : Integer) return Integer;'#10'   function Agg_Alloc (B, ND, ES : Integer) return Long_Long_Integer;'#10'   function Elem_Count (B, ND : Integer) return Integer;'#10,
    '   procedure Check_Len (Count, Expected : Integer);'#10'   procedure Copy_Obj (Dst, Src : Integer);'#10'   function Obj_Size (A : Integer) return Integer;'#10#10#10'   procedure Set_Msg (S : String);'#10,
    '   procedure Clear_Msg;'#10'   procedure Unhandled (E : Integer);'#10'   procedure ThrowOverflow;'#10'   procedure ThrowNull;'#10'   procedure ThrowDivZero;'#10'   procedure ThrowCast;'#10'   procedure ThrowTooBig;'#10,
    '   procedure StackOverflow;'#10'   procedure Throw_Range;'#10'   procedure Throw_Index;'#10'   procedure Throw_Case;'#10'   procedure No_Return;'#10'   procedure Abstract_Call;'#10'   procedure Assert_Failed;'#10,
    '   procedure Finish;'#10#10#10'   function MulOvf4 (A, B : Integer) return Integer;'#10'   function MulOvfU4 (A, B : Integer) return Integer;'#10,
    '   function MulOvf8 (A, B : Long_Long_Integer) return Long_Long_Integer;'#10'   function UDivMod8 (A, B : Long_Long_Integer; Rem_Op : Boolean) return Long_Long_Integer;'#10,
    '   function UDiv8 (A, B : Long_Long_Integer) return Long_Long_Integer;'#10'   function URem8 (A, B : Long_Long_Integer) return Long_Long_Integer;'#10,
    '   function Div8 (A, B : Long_Long_Integer) return Long_Long_Integer;'#10'   function Rem8 (A, B : Long_Long_Integer) return Long_Long_Integer;'#10'   function Abs4 (A : Integer) return Integer;'#10,
    '   function Abs8 (A : Long_Long_Integer) return Long_Long_Integer;'#10'   function Mod4 (A, B : Integer) return Integer;'#10'   function Mod8 (A, B : Long_Long_Integer) return Long_Long_Integer;'#10,
    '   function U32 (A : Integer) return Long_Long_Integer;'#10'   function Mod_Add (A, B, M : Integer) return Integer;'#10'   function Mod_Sub (A, B, M : Integer) return Integer;'#10,
    '   function Mod_Mul (A, B, M : Integer) return Integer;'#10'   function Mod_U8 (V, M : Long_Long_Integer) return Long_Long_Integer;'#10'   function Pow_4 (B, E : Integer) return Integer;'#10,
    '   function Pow_8 (B : Long_Long_Integer; E : Integer) return Long_Long_Integer;'#10'   function Pow_U8 (B : Long_Long_Integer; E : Integer) return Long_Long_Integer;'#10,
    '   function Pow_F (B : Long_Float; E : Integer) return Long_Float;'#10'   function Non_Neg (N : Integer) return Integer;'#10'   function Min_4 (A, B : Integer) return Integer;'#10,
    '   function Max_4 (A, B : Integer) return Integer;'#10'   function Min_U4 (A, B : Integer) return Integer;'#10'   function Max_U4 (A, B : Integer) return Integer;'#10,
    '   function Min_8 (A, B : Long_Long_Integer) return Long_Long_Integer;'#10'   function Max_8 (A, B : Long_Long_Integer) return Long_Long_Integer;'#10'   function Min_F (A, B : Long_Float) return Long_Float;'#10,
    '   function Max_F (A, B : Long_Float) return Long_Float;'#10'   function Rol_32 (V, N, Bits : Integer) return Integer;'#10'   function Ror_32 (V, N, Bits : Integer) return Integer;'#10,
    '   function Rol_64 (V : Long_Long_Integer; N, Bits : Integer) return Long_Long_Integer;'#10'   function Ror_64 (V : Long_Long_Integer; N, Bits : Integer) return Long_Long_Integer;'#10,
    '   function F2I (X : Long_Float) return Long_Long_Integer;'#10'   function Round_F (X : Long_Float) return Long_Float;'#10'   function Remainder_F (X, Y : Long_Float) return Long_Float;'#10,
    '   function Copy_Sign_F (X, Y : Long_Float) return Long_Float;'#10'   function Float_Succ (X : Long_Float; Up : Integer) return Long_Float;'#10'   function Pow10 (N : Integer) return Long_Float;'#10#10#10,
    '   function Make_Slice (F : Long_Long_Integer; Lo, Hi, ES : Integer) return Long_Long_Integer;'#10'   function Arr_Slide (F : Long_Long_Integer; B, ND : Integer) return Long_Long_Integer;'#10,
    '   function Dep_Fat (A, Ofs, DLo, DLoV, DHi, DHiV : Integer) return Long_Long_Integer;'#10'   procedure Arr_Copy (Dst, Src : Long_Long_Integer; ND, ES : Integer);'#10,
    '   function Arr_Eq (A, B : Long_Long_Integer; ND, ES : Integer) return Boolean;'#10'   function Arr_Cmp (A, B : Long_Long_Integer; ES : Integer) return Integer;'#10,
    '   function Mem_Eq (A, B, Size : Integer) return Boolean;'#10'   function Concat (A, B : Long_Long_Integer; ES, Lo : Integer) return Long_Long_Integer;'#10,
    '   function Bool_Arr (A, B : Long_Long_Integer; Op : Integer) return Long_Long_Integer;'#10'   function Tag_In (Tag, DT : Integer) return Boolean;'#10'   procedure Tag_Check (Tag, DT : Integer);'#10#10#10,
    '   function Int_Image (V : Long_Long_Integer) return String;'#10'   function Int_Text (V : Long_Long_Integer; Base : Integer) return String;'#10'   function Char_Image (C : Integer) return String;'#10,
    '   function Enum_Image (V, Tab : Integer) return String;'#10'   function Float_Image (X : Long_Float; Digs : Integer) return String;'#10'   function Img_Trim (S : String) return String;'#10,
    '   function Fixed_Image (X : Long_Float; Aft : Integer) return String;'#10'   function Format_Float (X : Long_Float; Fore, Aft, Exp : Integer) return String;'#10,
    '   function Int_Value (S : String) return Long_Long_Integer;'#10'   function Char_Value (S : String) return Integer;'#10'   function Enum_Value (S : String; Tab : Integer) return Integer;'#10,
    '   function Float_Value (S : String) return Long_Float;'#10'   procedure Parse_Int (S : String; Pos : in out Integer; V : out Long_Long_Integer; Ok : out Boolean);'#10,
    '   procedure Parse_Float (S : String; Pos : in out Integer; V : out Long_Float; Ok : out Boolean);'#10'   function Upper (C : Character) return Character;'#10#10#10'   procedure Delay_For (D : Duration);'#10,
    '   procedure Delay_Until (T : Long_Long_Integer);'#10'   function Task_Callable (A : Integer) return Boolean;'#10'   function Task_Terminated (A : Integer) return Boolean;'#10'end Z_Rt;'#10#10'package body Z_Rt is'#10,
    '   pragma Suppress (All_Checks);'#10#10'   SS_Size : constant := 1048576;'#10'   Scr     : array (0 .. 31) of Integer;'#10'   Out_Buf : String (1 .. 512);'#10'   Out_Len : Integer := 0;'#10'   Fd_Out  : Integer := 1;'#10,
    '#if WIN32 then'#10'   H_In, H_Out, H_Err : Integer;'#10'   function GetStdHandle (N : Integer) return Integer;'#10'   pragma Import (Stdcall, GetStdHandle, "KERNEL32.GetStdHandle");'#10,
    '   function WriteFile (H, Buf, N, PW, Ov : Integer) return Integer;'#10'   pragma Import (Stdcall, WriteFile, "KERNEL32.WriteFile");'#10'   function ReadFile (H, Buf, N, PR, Ov : Integer) return Integer;'#10,
    '   pragma Import (Stdcall, ReadFile, "KERNEL32.ReadFile");'#10'   function CreateFileA (Nm, Acc, Share, Sec, Disp, Flags, Tmpl : Integer) return Integer;'#10,
    '   pragma Import (Stdcall, CreateFileA, "KERNEL32.CreateFileA");'#10'   function CloseHandle (H : Integer) return Integer;'#10'   pragma Import (Stdcall, CloseHandle, "KERNEL32.CloseHandle");'#10,
    '   function DeleteFileA (Nm : Integer) return Integer;'#10'   pragma Import (Stdcall, DeleteFileA, "KERNEL32.DeleteFileA");'#10'   function MoveFileA (A, B : Integer) return Integer;'#10,
    '   pragma Import (Stdcall, MoveFileA, "KERNEL32.MoveFileA");'#10'   function GetFileAttributesA (Nm : Integer) return Integer;'#10,
    '   pragma Import (Stdcall, GetFileAttributesA, "KERNEL32.GetFileAttributesA");'#10'   function SetFilePointer (H, Lo, PHi, M : Integer) return Integer;'#10,
    '   pragma Import (Stdcall, SetFilePointer, "KERNEL32.SetFilePointer");'#10'   function GetProcessHeap return Integer;'#10'   pragma Import (Stdcall, GetProcessHeap, "KERNEL32.GetProcessHeap");'#10,
    '   function HeapAlloc (H, F, N : Integer) return Integer;'#10'   pragma Import (Stdcall, HeapAlloc, "KERNEL32.HeapAlloc");'#10'   procedure ExitProcess (C : Integer);'#10,
    '   pragma Import (Stdcall, ExitProcess, "KERNEL32.ExitProcess");'#10'   function GetTickCount return Integer;'#10'   pragma Import (Stdcall, GetTickCount, "KERNEL32.GetTickCount");'#10,
    '   procedure WSleep (Ms : Integer);'#10'   pragma Import (Stdcall, WSleep, "KERNEL32.Sleep");'#10'   procedure GetLocalTime (P : Integer);'#10'   pragma Import (Stdcall, GetLocalTime, "KERNEL32.GetLocalTime");'#10,
    '   function GetCommandLineA return Integer;'#10'   pragma Import (Stdcall, GetCommandLineA, "KERNEL32.GetCommandLineA");'#10'   function GetEnvironmentVariableA (Nm, Buf, N : Integer) return Integer;'#10,
    '   pragma Import (Stdcall, GetEnvironmentVariableA, "KERNEL32.GetEnvironmentVariableA");'#10'   function GetConsoleMode (H, PMode : Integer) return Integer;'#10,
    '   pragma Import (Stdcall, GetConsoleMode, "KERNEL32.GetConsoleMode");'#10'#end if;'#10'#if OS2 then'#10'   function DosWrite (H, Buf, N, PA : Integer) return Integer;'#10,
    '   pragma Import (C, DosWrite, "DOSCALLS.DosWrite");'#10'   function DosRead (H, Buf, N, PA : Integer) return Integer;'#10'   pragma Import (C, DosRead, "DOSCALLS.DosRead");'#10,
    '   function DosOpen (Nm, PH, PAct, Size, Attr, Flags, Mode, Ea : Integer) return Integer;'#10'   pragma Import (C, DosOpen, "DOSCALLS.DosOpen");'#10'   function DosClose (H : Integer) return Integer;'#10,
    '   pragma Import (C, DosClose, "DOSCALLS.DosClose");'#10'   function DosDelete (Nm : Integer) return Integer;'#10'   pragma Import (C, DosDelete, "DOSCALLS.DosDelete");'#10,
    '   function DosMove (A, B : Integer) return Integer;'#10'   pragma Import (C, DosMove, "DOSCALLS.DosMove");'#10'   function DosQueryPathInfo (Nm, Level, Buf, Cb : Integer) return Integer;'#10,
    '   pragma Import (C, DosQueryPathInfo, "DOSCALLS.DosQueryPathInfo");'#10'   function DosSetFilePtr (H, Ofs, M, PA : Integer) return Integer;'#10'   pragma Import (C, DosSetFilePtr, "DOSCALLS.DosSetFilePtr");'#10,
    '   function DosAllocMem (PP, Cb, Flags : Integer) return Integer;'#10'   pragma Import (C, DosAllocMem, "DOSCALLS.DosAllocMem");'#10'   function DosExit (Act, Code : Integer) return Integer;'#10,
    '   pragma Import (C, DosExit, "DOSCALLS.DosExit");'#10'   function DosSleep (Ms : Integer) return Integer;'#10'   pragma Import (C, DosSleep, "DOSCALLS.DosSleep");'#10,
    '   function DosGetDateTime (P : Integer) return Integer;'#10'   pragma Import (C, DosGetDateTime, "DOSCALLS.DosGetDateTime");'#10'   function DosQuerySysInfo (A, B, Buf, Cb : Integer) return Integer;'#10,
    '   pragma Import (C, DosQuerySysInfo, "DOSCALLS.DosQuerySysInfo");'#10'   function DosScanEnv (Nm, PV : Integer) return Integer;'#10'   pragma Import (C, DosScanEnv, "DOSCALLS.DosScanEnv");'#10,
    '   function DosQueryHType (H, PT, PA : Integer) return Integer;'#10'   pragma Import (C, DosQueryHType, "DOSCALLS.DosQueryHType");'#10'#end if;'#10'#if DOS then'#10'   Regs : array (0 .. 9) of Integer;'#10,
    '   R_Ds : Integer;'#10'   function RW (K : Integer) return Integer is'#10'   begin'#10'      return Peek_W (Regs''Address + 2 * K);'#10'   end RW;'#10'   procedure SetRW (K, V : Integer) is'#10'   begin'#10,
    '      Poke_W (Regs''Address + 2 * K, V);'#10'   end SetRW;'#10'   procedure Set_Regs (AX, BX, CX, DX : Integer) is'#10'   begin'#10'      SetRW (0, AX); SetRW (1, BX); SetRW (2, CX); SetRW (3, DX);'#10,
    '      SetRW (4, 0); SetRW (5, 0); SetRW (6, R_Ds); SetRW (7, R_Ds);'#10'   end Set_Regs;'#10'   procedure Set_Ptr (KO, KS, P : Integer) is'#10'   begin'#10'      SetRW (KO, P mod 65536);'#10,
    '      SetRW (KS, Shr (P, 16));'#10'   end Set_Ptr;'#10'   function Do_Int (No : Integer) return Boolean is'#10'   begin'#10'      Intr (No, Regs''Address);'#10'      return RW (8) mod 2 = 0;'#10'   end Do_Int;'#10,
    '   function Dos (AX, BX, CX, P : Integer) return Boolean is'#10'      Ok : Boolean;'#10'   begin'#10'      Set_Regs (AX, BX, CX, 0);'#10'      Set_Ptr (3, 6, P);'#10'      Ok := Do_Int (16#21#);'#10,
    '      if Ok then Os_Error := 0; else Os_Error := RW (0); end if;'#10'      return Ok;'#10'   end Dos;'#10'#end if;'#10#10#10#10'   procedure To_Z (S : String; Buf : Integer) is'#10'   begin'#10'      for I in S''Range loop'#10,
    '         Poke_B (Buf + (I - S''First), Character''Pos (S (I)));'#10'      end loop;'#10'      Poke_B (Buf + S''Length, 0);'#10'   end To_Z;'#10#10'   function Z_Len (P : Integer) return Integer is'#10'      N : Integer := 0;'#10,
    '   begin'#10'      if P = 0 then return 0; end if;'#10'      while Peek_B (P + N) /= 0 loop N := N + 1; end loop;'#10'      return N;'#10'   end Z_Len;'#10#10'   function From_Mem (P, N : Integer) return String is'#10,
    '      R : String (1 .. N);'#10'   begin'#10'      for I in 1 .. N loop'#10'         R (I) := Character''Val (Peek_B (P + I - 1));'#10'      end loop;'#10'      return R;'#10'   end From_Mem;'#10#10#10#10'   procedure Os_Init is'#10,
    '      P : Integer;'#10'   begin'#10'#if WIN32 then'#10'      H_In := GetStdHandle (-10);'#10'      H_Out := GetStdHandle (-11);'#10'      H_Err := GetStdHandle (-12);'#10'#end if;'#10'#if DOS then'#10,
    '      R_Ds := Shr (Startup_Addr (0), 16);'#10'      P := Alloc (65000);'#10'      SS_Ptr := P;'#10'      SS_End := P + 65000;'#10'#else'#10'      P := Os_Alloc (SS_Size);'#10'      SS_Ptr := P;'#10'      SS_End := P + SS_Size;'#10,
    '#end if;'#10'   end Os_Init;'#10#10'   function Os_Write (Fd, A, N : Integer) return Integer is'#10'      R : Integer;'#10'   begin'#10'#if LINUX then'#10'      return Syscall (4, Fd, A, N);'#10'#elsif OS2 then'#10,
    '      Scr (0) := 0;'#10'      Os_Error := DosWrite (Fd, A, N, Scr''Address);'#10'      if Os_Error /= 0 then return -1; end if;'#10'      return Scr (0);'#10'#elsif WIN32 then'#10'      R := Fd;'#10,
    '      if Fd = 0 then R := H_In; elsif Fd = 1 then R := H_Out; elsif Fd = 2 then R := H_Err; end if;'#10'      Scr (0) := 0;'#10,
    '      if WriteFile (R, A, N, Scr''Address, 0) = 0 then Os_Error := 5; return -1; end if;'#10'      return Scr (0);'#10'#else'#10'      if not Dos (16#4000#, Fd, N, A) then return -1; end if;'#10'      return RW (0);'#10,
    '#end if;'#10'   end Os_Write;'#10#10'   function Os_Read (Fd, A, N : Integer) return Integer is'#10'      R : Integer;'#10'   begin'#10'#if LINUX then'#10'      return Syscall (3, Fd, A, N);'#10'#elsif OS2 then'#10,
    '      Scr (0) := 0;'#10'      Os_Error := DosRead (Fd, A, N, Scr''Address);'#10'      if Os_Error /= 0 then return -1; end if;'#10'      return Scr (0);'#10'#elsif WIN32 then'#10'      R := Fd;'#10,
    '      if Fd = 0 then R := H_In; elsif Fd = 1 then R := H_Out; elsif Fd = 2 then R := H_Err; end if;'#10'      Scr (0) := 0;'#10,
    '      if ReadFile (R, A, N, Scr''Address, 0) = 0 then Os_Error := 5; return -1; end if;'#10'      return Scr (0);'#10'#else'#10'      if not Dos (16#3F00#, Fd, N, A) then return -1; end if;'#10'      return RW (0);'#10,
    '#end if;'#10'   end Os_Read;'#10#10#10'   function Os_Open (Name : String; Mode : Integer) return Integer is'#10'      Z : String (1 .. Name''Length + 1);'#10'      H, Fl, Acc, R : Integer;'#10'      Ok : Boolean;'#10'   begin'#10,
    '      To_Z (Name, Z''Address);'#10'#if LINUX then'#10'      if Mode = 0 then Fl := 0;'#10'      elsif Mode = 1 then Fl := 16#241#;'#10'      elsif Mode = 2 then Fl := 16#441#;'#10'      else Fl := 16#42#;'#10'      end if;'#10,
    '      H := Syscall (5, Z''Address, Fl, 8#644#);'#10'      if H < 0 then Os_Error := -H; return -1; end if;'#10'      return H;'#10'#elsif OS2 then'#10'      if Mode = 0 then Fl := 1; Acc := 16#40#;'#10,
    '      elsif Mode = 1 then Fl := 16#12#; Acc := 16#41#;'#10'      elsif Mode = 2 then Fl := 16#11#; Acc := 16#41#;'#10'      else Fl := 16#11#; Acc := 16#42#;'#10'      end if;'#10'      Scr (1) := 0;'#10,
    '      Os_Error := DosOpen (Z''Address, Scr''Address + 4, Scr''Address + 8, 0, 0, Fl, Acc, 0);'#10'      if Os_Error /= 0 then return -1; end if;'#10'      H := Scr (1);'#10,
    '      if Mode = 2 then R := DosSetFilePtr (H, 0, 2, Scr''Address + 8); end if;'#10'      return H;'#10'#elsif WIN32 then'#10'      if Mode = 0 then Acc := 16#80000000#; Fl := 3;'#10,
    '      elsif Mode = 1 then Acc := 16#40000000#; Fl := 2;'#10'      elsif Mode = 2 then Acc := 16#40000000#; Fl := 4;'#10'      else Acc := 16#C0000000#; Fl := 4;'#10'      end if;'#10,
    '      H := CreateFileA (Z''Address, Acc, 3, 0, Fl, 16#80#, 0);'#10'      if H = -1 then Os_Error := 2; return -1; end if;'#10'      if Mode = 2 then R := SetFilePointer (H, 0, 0, 2); end if;'#10'      return H;'#10,
    '#else'#10'      if Mode = 0 then Ok := Dos (16#3D00#, 0, 0, Z''Address);'#10'      elsif Mode = 1 then Ok := Dos (16#3C00#, 0, 0, Z''Address);'#10'      else'#10,
    '         if Mode = 2 then Ok := Dos (16#3D01#, 0, 0, Z''Address);'#10'         else Ok := Dos (16#3D02#, 0, 0, Z''Address);'#10'         end if;'#10,
    '         if not Ok then Ok := Dos (16#3C00#, 0, 0, Z''Address); end if;'#10'      end if;'#10'      if not Ok then return -1; end if;'#10'      H := RW (0);'#10'      if Mode = 2 then R := Os_Seek (H, 0, 2); end if;'#10,
    '      return H;'#10'#end if;'#10'   end Os_Open;'#10#10'   procedure Os_Close (Fd : Integer) is'#10'      R : Integer;'#10'      Ok : Boolean;'#10'   begin'#10'#if LINUX then'#10'      R := Syscall (6, Fd, 0, 0);'#10'#elsif OS2 then'#10,
    '      R := DosClose (Fd);'#10'#elsif WIN32 then'#10'      R := CloseHandle (Fd);'#10'#else'#10'      Ok := Dos (16#3E00#, Fd, 0, 0);'#10'#end if;'#10'   end Os_Close;'#10#10'   function Os_Delete (Name : String) return Boolean is'#10,
    '      Z : String (1 .. Name''Length + 1);'#10'   begin'#10'      To_Z (Name, Z''Address);'#10'#if LINUX then'#10'      return Syscall (10, Z''Address, 0, 0) = 0;'#10'#elsif OS2 then'#10'      return DosDelete (Z''Address) = 0;'#10,
    '#elsif WIN32 then'#10'      return DeleteFileA (Z''Address) /= 0;'#10'#else'#10'      return Dos (16#4100#, 0, 0, Z''Address);'#10'#end if;'#10'   end Os_Delete;'#10#10,
    '   function Os_Rename (Old_Name, New_Name : String) return Boolean is'#10'      ZA : String (1 .. Old_Name''Length + 1);'#10'      ZB : String (1 .. New_Name''Length + 1);'#10'   begin'#10,
    '      To_Z (Old_Name, ZA''Address);'#10'      To_Z (New_Name, ZB''Address);'#10'#if LINUX then'#10'      return Syscall (38, ZA''Address, ZB''Address, 0) = 0;'#10'#elsif OS2 then'#10,
    '      return DosMove (ZA''Address, ZB''Address) = 0;'#10'#elsif WIN32 then'#10'      return MoveFileA (ZA''Address, ZB''Address) /= 0;'#10'#else'#10'      Set_Regs (16#5600#, 0, 0, 0);'#10'      Set_Ptr (3, 6, ZA''Address);'#10,
    '      Set_Ptr (5, 7, ZB''Address);'#10'      return Do_Int (16#21#);'#10'#end if;'#10'   end Os_Rename;'#10#10'   function Os_Exists (Name : String) return Boolean is'#10'      Z : String (1 .. Name''Length + 1);'#10,
    '      B : array (0 .. 31) of Integer;'#10'   begin'#10'      To_Z (Name, Z''Address);'#10'#if LINUX then'#10'      return Syscall (33, Z''Address, 0, 0) = 0;'#10'#elsif OS2 then'#10,
    '      return DosQueryPathInfo (Z''Address, 1, B''Address, 24) = 0;'#10'#elsif WIN32 then'#10'      return GetFileAttributesA (Z''Address) /= -1;'#10'#else'#10'      return Dos (16#4300#, 0, 0, Z''Address);'#10'#end if;'#10,
    '   end Os_Exists;'#10#10'   function Os_Seek (Fd, Ofs, Origin : Integer) return Integer is'#10'   begin'#10'#if LINUX then'#10'      return Syscall (19, Fd, Ofs, Origin);'#10'#elsif OS2 then'#10'      Scr (2) := 0;'#10,
    '      if DosSetFilePtr (Fd, Ofs, Origin, Scr''Address + 8) /= 0 then return -1; end if;'#10'      return Scr (2);'#10'#elsif WIN32 then'#10'      return SetFilePointer (Fd, Ofs, 0, Origin);'#10'#else'#10,
    '      Set_Regs (16#4200# + Origin, Fd, Shr (Ofs, 16), Ofs mod 65536);'#10'      if not Do_Int (16#21#) then return -1; end if;'#10'      return RW (3) * 65536 + RW (0);'#10'#end if;'#10'   end Os_Seek;'#10#10,
    '   function Os_Alloc (N : Integer) return Integer is'#10'      P, Q : Integer;'#10'   begin'#10'#if LINUX then'#10'      P := Syscall (45, 0, 0, 0);'#10'      Q := Syscall (45, P + N, 0, 0);'#10,
    '      if Q < P + N then return 0; end if;'#10'      return P;'#10'#elsif OS2 then'#10'      Scr (3) := 0;'#10'      if DosAllocMem (Scr''Address + 12, N, 16#13#) /= 0 then return 0; end if;'#10'      return Scr (3);'#10,
    '#elsif WIN32 then'#10'      return HeapAlloc (GetProcessHeap, 8, N);'#10'#else'#10'      return 0;'#10'#end if;'#10'   end Os_Alloc;'#10#10'   procedure Os_Exit (Code : Integer) is'#10'      R : Integer;'#10'      Ok : Boolean;'#10,
    '   begin'#10'#if LINUX then'#10'      R := Syscall (1, Code, 0, 0);'#10'#elsif OS2 then'#10'      R := DosExit (1, Code);'#10'#elsif WIN32 then'#10'      ExitProcess (Code);'#10'#else'#10,
    '      Set_Regs (16#4C00# + Code mod 256, 0, 0, 0);'#10'      Ok := Do_Int (16#21#);'#10'#end if;'#10'   end Os_Exit;'#10#10'   function Os_Ticks return Long_Long_Integer is'#10'      T : Long_Long_Integer;'#10'   begin'#10,
    '#if LINUX then'#10'      T := Long_Long_Integer (Syscall (78, Scr''Address, 0, 0));'#10'      return Long_Long_Integer (Scr (0)) * 1000 + Long_Long_Integer (Scr (1) / 1000);'#10'#elsif WIN32 then'#10,
    '      return U32 (GetTickCount);'#10'#else'#10'      return Os_Now;'#10'#end if;'#10'   end Os_Ticks;'#10#10'   procedure Os_Sleep (Ms : Integer) is'#10'      R : Integer;'#10'      Ok : Boolean;'#10'      T0 : Long_Long_Integer;'#10,
    '   begin'#10'      if Ms <= 0 then return; end if;'#10'#if LINUX then'#10'      Scr (4) := Ms / 1000;'#10'      Scr (5) := (Ms mod 1000) * 1000000;'#10'      R := Syscall (162, Scr''Address + 16, 0, 0);'#10'#elsif OS2 then'#10,
    '      R := DosSleep (Ms);'#10'#elsif WIN32 then'#10'      WSleep (Ms);'#10'#else'#10'      Set_Regs (16#8600#, 0, Shr (Ms * 1000, 16), (Ms * 1000) mod 65536);'#10'      if not Do_Int (16#15#) then'#10'         T0 := Os_Now;'#10,
    '         while Os_Now - T0 < Long_Long_Integer (Ms) loop'#10'            null;'#10'         end loop;'#10'      end if;'#10'#end if;'#10'   end Os_Sleep;'#10#10#10,
    '   function Days_From (Y, M, D : Integer) return Long_Long_Integer is'#10'      YY, Era, Yoe, Doy, Doe, MM : Integer;'#10'   begin'#10'      YY := Y;'#10'      if M <= 2 then YY := YY - 1; end if;'#10,
    '      Era := YY / 400;'#10'      Yoe := YY - Era * 400;'#10'      if M > 2 then MM := M - 3; else MM := M + 9; end if;'#10'      Doy := (153 * MM + 2) / 5 + D - 1;'#10,
    '      Doe := Yoe * 365 + Yoe / 4 - Yoe / 100 + Doy;'#10'      return Long_Long_Integer (Era) * 146097 + Long_Long_Integer (Doe) - 719468;'#10'   end Days_From;'#10#10#10,
    '   function Os_Now return Long_Long_Integer is'#10'      Y, Mo, D, H, Mi, S, Ms : Integer := 0;'#10'      R : Integer;'#10'   begin'#10'#if LINUX then'#10'      R := Syscall (78, Scr''Address, 0, 0);'#10,
    '      return Long_Long_Integer (Scr (0)) * 1000 + Long_Long_Integer (Scr (1) / 1000);'#10'#elsif OS2 then'#10'      R := DosGetDateTime (Scr''Address + 24);'#10'      H := Peek_B (Scr''Address + 24);'#10,
    '      Mi := Peek_B (Scr''Address + 25);'#10'      S := Peek_B (Scr''Address + 26);'#10'      Ms := Peek_B (Scr''Address + 27) * 10;'#10'      D := Peek_B (Scr''Address + 28);'#10'      Mo := Peek_B (Scr''Address + 29);'#10,
    '      Y := Peek_W (Scr''Address + 30);'#10'#elsif WIN32 then'#10'      GetLocalTime (Scr''Address + 24);'#10'      Y := Peek_W (Scr''Address + 24);'#10'      Mo := Peek_W (Scr''Address + 26);'#10,
    '      D := Peek_W (Scr''Address + 30);'#10'      H := Peek_W (Scr''Address + 32);'#10'      Mi := Peek_W (Scr''Address + 34);'#10'      S := Peek_W (Scr''Address + 36);'#10'      Ms := Peek_W (Scr''Address + 38);'#10'#else'#10,
    '      Set_Regs (16#2A00#, 0, 0, 0);'#10'      if Do_Int (16#21#) then null; end if;'#10'      Y := RW (2); Mo := Shr (RW (3), 8); D := RW (3) mod 256;'#10'      Set_Regs (16#2C00#, 0, 0, 0);'#10,
    '      if Do_Int (16#21#) then null; end if;'#10'      H := Shr (RW (2), 8); Mi := RW (2) mod 256;'#10'      S := Shr (RW (3), 8); Ms := (RW (3) mod 256) * 10;'#10'#end if;'#10,
    '      if Y < 1970 or Mo < 1 or Mo > 12 or D < 1 then'#10'         Y := 1970; Mo := 1; D := 1;'#10'      end if;'#10,
    '      return ((Days_From (Y, Mo, D) * 24 + Long_Long_Integer (H)) * 60 + Long_Long_Integer (Mi)) * 60000'#10'        + Long_Long_Integer (S * 1000 + Ms);'#10'   end Os_Now;'#10#10,
    '   function Os_Is_Console (Fd : Integer) return Boolean is'#10'      R : Integer;'#10'   begin'#10'#if LINUX then'#10'      return Syscall (54, Fd, 16#5401#, Scr''Address + 64) = 0;'#10'#elsif OS2 then'#10,
    '      Scr (6) := 0;'#10'      R := DosQueryHType (Fd, Scr''Address + 24, Scr''Address + 28);'#10'      return Scr (6) mod 256 = 1;'#10'#elsif WIN32 then'#10,
    '      if Fd = 0 then R := H_In; elsif Fd = 1 then R := H_Out; else R := H_Err; end if;'#10#10#10'      return GetConsoleMode (R, Scr''Address + 24) /= 0;'#10'#else'#10,
    '      if not Dos (16#4400#, Fd, 0, 0) then return False; end if;'#10'      return RW (3) mod 256 >= 128;'#10'#end if;'#10'   end Os_Is_Console;'#10#10#10#10'   Args_Done : Boolean := False;'#10'   N_Args    : Integer := 0;'#10,
    '   Arg_Pos   : array (0 .. 63) of Integer;'#10'   Arg_Mem   : array (0 .. 63) of Boolean := (others => False);  --  adresse en memoire'#10'   Arg_Len   : array (0 .. 63) of Integer;'#10,
    '   Cmd_Buf   : String (1 .. 1024);'#10#10'   procedure Split_Args (P, N : Integer; Skip_First : Boolean) is'#10'      I, St : Integer := 0;'#10'      C : Integer;'#10'      Quote : Boolean;'#10'      L : Integer := 0;'#10,
    '   begin'#10'      if Skip_First then N_Args := 0; else N_Args := 1; end if;'#10'      while I < N loop'#10'         while I < N and then (Peek_B (P + I) = 32 or Peek_B (P + I) = 9) loop I := I + 1; end loop;'#10,
    '         exit when I >= N;'#10'         St := L;'#10'         Quote := False;'#10'         while I < N loop'#10'            C := Peek_B (P + I);'#10'            if C = 34 then Quote := not Quote;'#10,
    '            elsif (C = 32 or C = 9) and not Quote then exit;'#10'            elsif L < 1024 then'#10'               L := L + 1;'#10'               Cmd_Buf (L) := Character''Val (C);'#10'            end if;'#10,
    '            I := I + 1;'#10'         end loop;'#10'         if N_Args <= 63 then'#10'            Arg_Pos (N_Args) := St + 1;'#10'            Arg_Len (N_Args) := L - St;'#10'            N_Args := N_Args + 1;'#10,
    '         end if;'#10'      end loop;'#10'   end Split_Args;'#10#10'   procedure Load_Args is'#10'      P, N, Q, I : Integer;'#10'   begin'#10'      if Args_Done then return; end if;'#10'      Args_Done := True;'#10'#if LINUX then'#10,
    '      P := Startup (0);'#10'      N := Peek (P);'#10'      I := 0;'#10'      N_Args := 0;'#10'      Q := 0;'#10'      while I < N and I <= 63 loop'#10'         Q := Peek (P + 4 + 4 * I);'#10,
    '         Arg_Pos (I) := Q; Arg_Mem (I) := True;'#10'         Arg_Len (I) := Z_Len (Q);'#10'         I := I + 1;'#10'      end loop;'#10'      N_Args := I;'#10'#elsif OS2 then'#10'      P := Startup (0);'#10,
    '      N := Z_Len (P);'#10'      Q := P + N + 1;'#10'      Split_Args (Q, Z_Len (Q), False);'#10'      Arg_Pos (0) := P; Arg_Mem (0) := True;'#10'      Arg_Len (0) := N;'#10'#elsif WIN32 then'#10'      P := GetCommandLineA;'#10,
    '      Split_Args (P, Z_Len (P), True);'#10'#else'#10'      P := Startup (0) * 65536;'#10'      N := Peek_B (P + 16#80#);'#10'      Split_Args (P + 16#81#, N, False);'#10'      Arg_Pos (0) := 0;'#10'      Arg_Len (0) := 0;'#10,
    '      Q := Peek_W (P + 16#2C#) * 65536;'#10'      if Q /= 0 then'#10'         I := 0;'#10'         while I < 32000 and then not (Peek_B (Q + I) = 0 and Peek_B (Q + I + 1) = 0) loop I := I + 1; end loop;'#10,
    '         Q := Q + I + 4;'#10'         Arg_Pos (0) := Q; Arg_Mem (0) := True;'#10'         Arg_Len (0) := Z_Len (Q);'#10'      end if;'#10'#end if;'#10'   end Load_Args;'#10#10'   function Arg_Count return Natural is'#10'   begin'#10,
    '      Load_Args;'#10'      if N_Args = 0 then return 0; end if;'#10'      return N_Args - 1;'#10'   end Arg_Count;'#10#10'   function Arg (N : Natural) return String is'#10'   begin'#10'      Load_Args;'#10,
    '      if N >= N_Args then'#10'         raise Constraint_Error;'#10'      end if;'#10'      if Arg_Mem (N) then'#10'         return From_Mem (Arg_Pos (N), Arg_Len (N));'#10'      elsif Arg_Pos (N) <= 0 then'#10,
    '         return "";'#10'      end if;'#10'      return Cmd_Buf (Arg_Pos (N) .. Arg_Pos (N) + Arg_Len (N) - 1);'#10'   end Arg;'#10#10#10'   function Env_Addr (Name : String) return Integer is'#10,
    '      Z : String (1 .. Name''Length + 1);'#10'      P, I, K : Integer;'#10'      Ok : Boolean;'#10'   begin'#10'      To_Z (Name, Z''Address);'#10'#if OS2 then'#10'      Scr (7) := 0;'#10,
    '      if DosScanEnv (Z''Address, Scr''Address + 28) /= 0 then return 0; end if;'#10'      return Scr (7);'#10'#elsif WIN32 then'#10'      return 0;'#10'#else'#10'#if LINUX then'#10'      P := Startup (0);'#10,
    '      P := P + 8 + 4 * Peek (P);'#10'      K := 0;'#10'      while Peek (P + 4 * K) /= 0 loop'#10'         I := Peek (P + 4 * K);'#10'#else'#10'      P := Peek_W (Startup (0) * 65536 + 16#2C#) * 65536;'#10'      I := P;'#10,
    '      while P /= 0 and then Peek_B (I) /= 0 loop'#10'#end if;'#10'         Ok := True;'#10'         for J in 1 .. Name''Length loop'#10,
    '            if Upper (Character''Val (Peek_B (I + J - 1))) /= Upper (Name (Name''First + J - 1)) then'#10'               Ok := False;'#10'               exit;'#10'            end if;'#10'         end loop;'#10,
    '         if Ok and then Peek_B (I + Name''Length) = 61 then'#10'            return I + Name''Length + 1;'#10'         end if;'#10'#if LINUX then'#10'         K := K + 1;'#10'#else'#10'         I := I + Z_Len (I) + 1;'#10'#end if;'#10,
    '      end loop;'#10'      return 0;'#10'#end if;'#10'   end Env_Addr;'#10#10'   function Env_Exists (Name : String) return Boolean is'#10'#if WIN32 then'#10'      Z : String (1 .. Name''Length + 1);'#10'   begin'#10,
    '      To_Z (Name, Z''Address);'#10'      return GetEnvironmentVariableA (Z''Address, Scr''Address, 0) /= 0;'#10'#else'#10'   begin'#10'      return Env_Addr (Name) /= 0;'#10'#end if;'#10'   end Env_Exists;'#10#10,
    '   function Get_Env (Name : String) return String is'#10'      P : Integer;'#10'#if WIN32 then'#10'      Z : String (1 .. Name''Length + 1);'#10'      B : String (1 .. 1024);'#10'      N : Integer;'#10'   begin'#10,
    '      To_Z (Name, Z''Address);'#10'      N := GetEnvironmentVariableA (Z''Address, B''Address, 1024);'#10'      if N <= 0 or N > 1024 then raise Constraint_Error; end if;'#10'      return B (1 .. N);'#10'#else'#10'   begin'#10,
    '      P := Env_Addr (Name);'#10'      if P = 0 then raise Constraint_Error; end if;'#10'      return From_Mem (P, Z_Len (P));'#10'#end if;'#10'   end Get_Env;'#10#10#10#10'   procedure Out_Flush is'#10'      R : Integer;'#10'   begin'#10,
    '      if Out_Len > 0 then'#10'         R := Os_Write (Fd_Out, Out_Buf''Address, Out_Len);'#10'         Out_Len := 0;'#10'      end if;'#10'   end Out_Flush;'#10#10'   procedure Out_Put (A, N : Integer) is'#10'   begin'#10,
    '      for I in 0 .. N - 1 loop'#10'         if Out_Len >= 512 then Out_Flush; end if;'#10'         Out_Len := Out_Len + 1;'#10'         Out_Buf (Out_Len) := Character''Val (Peek_B (A + I));'#10'      end loop;'#10,
    '   end Out_Put;'#10#10'   procedure Out_Char (C : Character) is'#10'   begin'#10'      if Out_Len >= 512 then Out_Flush; end if;'#10'      Out_Len := Out_Len + 1;'#10'      Out_Buf (Out_Len) := C;'#10'   end Out_Char;'#10#10,
    '   procedure Out_Str (S : String) is'#10'   begin'#10'      for I in S''Range loop Out_Char (S (I)); end loop;'#10'   end Out_Str;'#10#10'   procedure Out_Line is'#10'   begin'#10'#if not LINUX then'#10,
    '      Out_Char (Character''Val (13));'#10'#end if;'#10'      Out_Char (Character''Val (10));'#10'   end Out_Line;'#10#10'   Flush_N : Integer := 0;'#10'   Fl_Fd, Fl_Buf, Fl_Len : array (1 .. 32) of Integer;'#10#10,
    '   procedure Register_Flush (Fd_A, Buf_A, Len_A : Integer) is'#10'   begin'#10'      for I in 1 .. Flush_N loop'#10'         if Fl_Len (I) = Len_A then return; end if;'#10'      end loop;'#10'      if Flush_N < 32 then'#10,
    '         Flush_N := Flush_N + 1;'#10'         Fl_Fd (Flush_N) := Fd_A;'#10'         Fl_Buf (Flush_N) := Buf_A;'#10'         Fl_Len (Flush_N) := Len_A;'#10'      end if;'#10'   end Register_Flush;'#10#10,
    '   procedure Flush_All is'#10'      R : Integer;'#10'   begin'#10'      Out_Flush;'#10'      for I in 1 .. Flush_N loop'#10'         if Peek (Fl_Len (I)) > 0 then'#10,
    '            R := Os_Write (Peek (Fl_Fd (I)), Fl_Buf (I), Peek (Fl_Len (I)));'#10'            Poke (Fl_Len (I), 0);'#10'         end if;'#10'      end loop;'#10'   end Flush_All;'#10#10#10#10,
    '   function SS_Alloc (N : Integer) return Integer is'#10'      P : Integer := SS_Ptr;'#10'      M : Integer := (N + 3) / 4 * 4;'#10'   begin'#10'      if P = 0 then'#10'         Os_Init;'#10'         P := SS_Ptr;'#10,
    '      end if;'#10'      if M < 0 or else M > SS_End - P then'#10'         SS_Ptr := SS_End;'#10'         raise Storage_Error;'#10'      end if;'#10'      SS_Ptr := P + M;'#10'      Mem_Set (P, 0, M);'#10'      return P;'#10,
    '   end SS_Alloc;'#10#10'   function Bnd_Count (B, ND : Integer) return Integer is'#10'      N : Integer := 1;'#10'      L : Integer;'#10'   begin'#10'      for D in 0 .. ND - 1 loop'#10,
    '         L := Peek (B + 8 * D + 4) - Peek (B + 8 * D) + 1;'#10'         if L <= 0 then return 0; end if;'#10'         N := N * L;'#10'      end loop;'#10'      return N;'#10'   end Bnd_Count;'#10#10,
    '   function Elem_Count (B, ND : Integer) return Integer is'#10'   begin'#10'      return Bnd_Count (B, ND);'#10'   end Elem_Count;'#10#10'   procedure Check_Len (Count, Expected : Integer) is'#10'   begin'#10,
    '      if Count /= Expected then'#10'         raise Constraint_Error with "length check failed";'#10'      end if;'#10'   end Check_Len;'#10#10,
    '   function SS_Ret_Arr (F : Long_Long_Integer; ND, ES, Mark : Integer) return Long_Long_Integer is'#10'      D : Integer := Fat_Data (F);'#10'      B : Integer := Fat_Bounds (F);'#10,
    '      N : Integer := Bnd_Count (B, ND) * ES;'#10'      Bnd : array (0 .. 15) of Integer;'#10'      P : Integer;'#10'   begin'#10'      Mem_Move (Bnd''Address, B, 8 * ND);'#10'      Mem_Move (Mark + 8 * ND, D, N);'#10,
    '      Mem_Move (Mark, Bnd''Address, 8 * ND);'#10'      SS_Ptr := Mark + (8 * ND + N + 3) / 4 * 4;'#10'      return Make_Fat (Mark + 8 * ND, Mark);'#10'   end SS_Ret_Arr;'#10#10,
    '   function Obj_Size (A : Integer) return Integer is'#10'   begin'#10'      return Peek (Peek (A));'#10'   end Obj_Size;'#10#10'   function SS_Ret_Rec (A, Size, Mark : Integer) return Integer is'#10,
    '      N : Integer := Size;'#10'   begin'#10'      if N < 0 then N := Obj_Size (A); end if;'#10'      Mem_Move (Mark, A, N);'#10'      SS_Ptr := Mark + (N + 3) / 4 * 4;'#10'      return Mark;'#10'   end SS_Ret_Rec;'#10#10,
    '   procedure MoreHeap (Size : Integer) is'#10'      N : Integer := Size + 64;'#10'      P : Integer;'#10'   begin'#10'      if N < SS_Size then N := SS_Size; end if;'#10'      P := Os_Alloc (N);'#10'      if P = 0 then'#10,
    '         Out_Flush;'#10'         Out_Str ("Exception non trait" & Character''Val (130) & "e : STORAGE_ERROR : m" & Character''Val (130) & "moire insuffisante");'#10'         Out_Line;'#10'         Out_Flush;'#10,
    '         Os_Exit (1);'#10'      end if;'#10'      Mem_Set (P, 0, N);'#10'      P := (P + 7) / 8 * 8;'#10'      Set_Heap (P, P + N - 16);'#10'   end MoreHeap;'#10#10'   function Heap_Copy (A, Size : Integer) return Integer is'#10,
    '      P : Integer := Alloc ((Size + 3) / 4 * 4);'#10'   begin'#10'      Mem_Move (P, A, Size);'#10'      return P;'#10'   end Heap_Copy;'#10#10'   function Heap_Copy_Obj (A : Integer) return Integer is'#10'   begin'#10,
    '      return Heap_Copy (A, Obj_Size (A));'#10'   end Heap_Copy_Obj;'#10#10'   function Alloc_Bnd (B, ND, ES : Integer) return Integer is'#10'      N : Integer := Bnd_Count (B, ND) * ES;'#10,
    '      P : Integer := Alloc (8 * ND + (N + 3) / 4 * 4);'#10'   begin'#10'      Mem_Move (P, B, 8 * ND);'#10'      return P;'#10'   end Alloc_Bnd;'#10#10,
    '   function Alloc_Arr (F : Long_Long_Integer; ND, ES : Integer) return Integer is'#10'      B : Integer := Fat_Bounds (F);'#10'      P : Integer := Alloc_Bnd (B, ND, ES);'#10'   begin'#10,
    '      Mem_Move (P + 8 * ND, Fat_Data (F), Bnd_Count (B, ND) * ES);'#10'      return P;'#10'   end Alloc_Arr;'#10#10'   function Obj_Arr (B, ND, ES, On_Heap : Integer) return Long_Long_Integer is'#10,
    '      N : Integer := 8 * ND + (Bnd_Count (B, ND) * ES + 3) / 4 * 4;'#10'      P : Integer;'#10'   begin'#10'      if On_Heap /= 0 then P := Alloc (N); else P := SS_Alloc (N); end if;'#10,
    '      Mem_Move (P, B, 8 * ND);'#10'      return Make_Fat (P + 8 * ND, P);'#10'   end Obj_Arr;'#10#10'   function Obj_Copy_Arr (F : Long_Long_Integer; ND, ES, On_Heap : Integer) return Long_Long_Integer is'#10,
    '      R : Long_Long_Integer := Obj_Arr (Fat_Bounds (F), ND, ES, On_Heap);'#10'   begin'#10'      Mem_Move (Fat_Data (R), Fat_Data (F), Bnd_Count (Fat_Bounds (F), ND) * ES);'#10'      return R;'#10,
    '   end Obj_Copy_Arr;'#10#10'   function Obj_Copy_Rec (A, On_Heap : Integer) return Integer is'#10'      N : Integer := Obj_Size (A);'#10'      P : Integer;'#10'   begin'#10,
    '      if On_Heap /= 0 then P := Alloc ((N + 3) / 4 * 4); else P := SS_Alloc (N); end if;'#10'      Mem_Move (P, A, N);'#10'      return P;'#10'   end Obj_Copy_Rec;'#10#10,
    '   function Agg_Alloc (B, ND, ES : Integer) return Long_Long_Integer is'#10'   begin'#10'      return Obj_Arr (B, ND, ES, 0);'#10'   end Agg_Alloc;'#10#10'   procedure Copy_Obj (Dst, Src : Integer) is'#10'   begin'#10,
    '      if Dst /= Src then'#10'         if Peek (Dst) /= 0 and then Peek (Dst) /= Peek (Src) then'#10'            raise Constraint_Error with "tag check failed";'#10'         end if;'#10,
    '         Mem_Move (Dst, Src, Obj_Size (Src));'#10'      end if;'#10'   end Copy_Obj;'#10#10#10#10'   procedure Set_Msg (S : String) is'#10'      N : Integer := S''Length;'#10'   begin'#10'      if N > 200 then N := 200; end if;'#10,
    '      for I in 1 .. N loop'#10'         Msg_Buf (I) := S (S''First + I - 1);'#10'      end loop;'#10'      Msg_Len := N;'#10'   end Set_Msg;'#10#10'   procedure Clear_Msg is'#10'   begin'#10'      Msg_Len := 0;'#10'   end Clear_Msg;'#10#10,
    '   procedure Raise_CE (M : String) is'#10'   begin'#10'      raise Constraint_Error with M;'#10'   end Raise_CE;'#10#10'   procedure Unhandled (E : Integer) is'#10'   begin'#10'      Flush_All;'#10'      Fd_Out := 2;'#10,
    '      Out_Str ("Exception non trait" & Character''Val (130) & "e : ");'#10'      Out_Put (Peek (E), Peek (E + 4));'#10'      if Msg_Len > 0 then'#10'         Out_Str (" : ");'#10,
    '         Out_Str (Msg_Buf (1 .. Msg_Len));'#10'      end if;'#10'      Out_Line;'#10'      Out_Flush;'#10'      Os_Exit (1);'#10'   end Unhandled;'#10#10'   procedure ThrowOverflow is'#10'   begin'#10,
    '      Raise_CE ("overflow check failed");'#10'   end ThrowOverflow;'#10#10'   procedure ThrowNull is'#10'   begin'#10'      Raise_CE ("access check failed");'#10'   end ThrowNull;'#10#10'   procedure ThrowDivZero is'#10'   begin'#10,
    '      Raise_CE ("divide by zero");'#10'   end ThrowDivZero;'#10#10'   procedure ThrowCast is'#10'   begin'#10'      Raise_CE ("tag check failed");'#10'   end ThrowCast;'#10#10'   procedure ThrowTooBig is'#10'   begin'#10,
    '      raise Storage_Error with "objet trop grand pour MS-DOS (64 Ko au plus)";'#10'   end ThrowTooBig;'#10#10'   procedure StackOverflow is'#10'   begin'#10'      Out_Flush;'#10,
    '      Out_Str ("Exception non trait" & Character''Val (130) & "e : STORAGE_ERROR : d" & Character''Val (130) & "bordement de la pile");'#10'      Out_Line;'#10'      Out_Flush;'#10'      Os_Exit (1);'#10,
    '   end StackOverflow;'#10#10'   procedure Throw_Range is'#10'   begin'#10'      Raise_CE ("range check failed");'#10'   end Throw_Range;'#10#10'   procedure Throw_Index is'#10'   begin'#10'      Raise_CE ("index check failed");'#10,
    '   end Throw_Index;'#10#10'   procedure Throw_Case is'#10'   begin'#10'      Raise_CE ("no choice for case value");'#10'   end Throw_Case;'#10#10'   procedure No_Return is'#10'   begin'#10,
    '      raise Program_Error with "fin de fonction sans return";'#10'   end No_Return;'#10#10'   procedure Abstract_Call is'#10'   begin'#10'      raise Program_Error with "appel d''un sous-programme abstrait";'#10,
    '   end Abstract_Call;'#10#10'   procedure Assert_Failed is'#10'   begin'#10'      raise Assertion_Error with Msg_Buf (1 .. Msg_Len);'#10'   end Assert_Failed;'#10#10'   procedure Finish is'#10'   begin'#10'      Flush_All;'#10,
    '      Os_Exit (Exit_Status);'#10'   end Finish;'#10#10#10#10'   function MulOvf4 (A, B : Integer) return Integer is'#10'      R : Long_Long_Integer := Long_Long_Integer (A) * Long_Long_Integer (B);'#10'   begin'#10,
    '      if R < -2147483648 or R > 2147483647 then ThrowOverflow; end if;'#10'      return Integer (R);'#10'   end MulOvf4;'#10#10'   function U32 (A : Integer) return Long_Long_Integer is'#10,
    '      R : Long_Long_Integer := Long_Long_Integer (A);'#10'   begin'#10'      if R < 0 then R := R + 4294967296; end if;'#10'      return R;'#10'   end U32;'#10#10'   function MulOvfU4 (A, B : Integer) return Integer is'#10,
    '      R : Long_Long_Integer := U32 (A) * U32 (B);'#10'   begin'#10'      if R < 0 or R > 4294967295 then ThrowOverflow; end if;'#10'      if R > 2147483647 then R := R - 4294967296; end if;'#10,
    '      return Integer (R);'#10'   end MulOvfU4;'#10#10'   function MulOvf8 (A, B : Long_Long_Integer) return Long_Long_Integer is'#10'      R : Long_Long_Integer;'#10,
    '      Min : constant Long_Long_Integer := Long_Long_Integer''First;'#10'   begin'#10'      if A = 0 or B = 0 then return 0; end if;'#10,
    '      if (A = -1 and B = Min) or (B = -1 and A = Min) then ThrowOverflow; end if;'#10'      R := A * B;'#10'      if Div8 (R, B) /= A then ThrowOverflow; end if;'#10'      return R;'#10'   end MulOvf8;'#10#10#10,
    '   function ULess (A, B : Long_Long_Integer) return Boolean is'#10'   begin'#10'      if (A < 0) = (B < 0) then return A < B; end if;'#10'      return B < 0;'#10'   end ULess;'#10#10,
    '   function UDivMod8 (A, B : Long_Long_Integer; Rem_Op : Boolean) return Long_Long_Integer is'#10'      R, Q, X : Long_Long_Integer := 0;'#10'      C : Boolean;'#10'   begin'#10,
    '      if B = 0 then ThrowDivZero; end if;'#10'      if ULess (A, B) then'#10'         if Rem_Op then return A; else return 0; end if;'#10'      end if;'#10'      X := A;'#10'      for I in 1 .. 64 loop'#10,
    '         C := R < 0;'#10'         R := Shl8 (R, 1);'#10'         if X < 0 then R := R + 1; end if;'#10'         X := Shl8 (X, 1);'#10'         Q := Shl8 (Q, 1);'#10'         if C or else not ULess (R, B) then'#10,
    '            R := R - B;'#10'            Q := Q + 1;'#10'         end if;'#10'      end loop;'#10'      if Rem_Op then return R; else return Q; end if;'#10'   end UDivMod8;'#10#10,
    '   function UDiv8 (A, B : Long_Long_Integer) return Long_Long_Integer is'#10'   begin'#10'      return UDivMod8 (A, B, False);'#10'   end UDiv8;'#10#10,
    '   function URem8 (A, B : Long_Long_Integer) return Long_Long_Integer is'#10'   begin'#10'      return UDivMod8 (A, B, True);'#10'   end URem8;'#10#10,
    '   function Div8 (A, B : Long_Long_Integer) return Long_Long_Integer is'#10'      X, Y, Q : Long_Long_Integer;'#10'   begin'#10'      if B = -1 then'#10,
    '         if A = Long_Long_Integer''First then ThrowOverflow; end if;'#10'         return -A;'#10'      end if;'#10'      if A < 0 then X := -A; else X := A; end if;'#10,
    '      if B < 0 then Y := -B; else Y := B; end if;'#10'      Q := UDivMod8 (X, Y, False);'#10'      if (A < 0) /= (B < 0) then return -Q; end if;'#10'      return Q;'#10'   end Div8;'#10#10,
    '   function Rem8 (A, B : Long_Long_Integer) return Long_Long_Integer is'#10'      X, Y, R : Long_Long_Integer;'#10'   begin'#10'      if B = -1 then return 0; end if;'#10,
    '      if A < 0 then X := -A; else X := A; end if;'#10'      if B < 0 then Y := -B; else Y := B; end if;'#10'      R := UDivMod8 (X, Y, True);'#10'      if A < 0 then return -R; end if;'#10'      return R;'#10,
    '   end Rem8;'#10#10'   function Abs4 (A : Integer) return Integer is'#10'   begin'#10'      if A < 0 then'#10'         if A = Integer''First then ThrowOverflow; end if;'#10'         return -A;'#10'      end if;'#10'      return A;'#10,
    '   end Abs4;'#10#10'   function Abs8 (A : Long_Long_Integer) return Long_Long_Integer is'#10'   begin'#10'      if A < 0 then'#10'         if A = Long_Long_Integer''First then ThrowOverflow; end if;'#10'         return -A;'#10,
    '      end if;'#10'      return A;'#10'   end Abs8;'#10#10'   function Mod4 (A, B : Integer) return Integer is'#10'      R : Integer;'#10'   begin'#10'      if B = 0 then ThrowDivZero; end if;'#10,
    '      if B = -1 then return 0; end if;'#10'      R := A rem B;'#10'      if R /= 0 and then (R < 0) /= (B < 0) then R := R + B; end if;'#10'      return R;'#10'   end Mod4;'#10#10,
    '   function Mod8 (A, B : Long_Long_Integer) return Long_Long_Integer is'#10'      R : Long_Long_Integer;'#10'   begin'#10'      if B = 0 then ThrowDivZero; end if;'#10'      if B = -1 then return 0; end if;'#10,
    '      R := A rem B;'#10'      if R /= 0 and then (R < 0) /= (B < 0) then R := R + B; end if;'#10'      return R;'#10'   end Mod8;'#10#10'   function To_I4 (R : Long_Long_Integer) return Integer is'#10,
    '      X : Long_Long_Integer := R;'#10'   begin'#10'      if X > 2147483647 then X := X - 4294967296; end if;'#10'      return Integer (X);'#10'   end To_I4;'#10#10'   function Mod_Add (A, B, M : Integer) return Integer is'#10,
    '   begin'#10'      return To_I4 (Mod8 (U32 (A) + U32 (B), U32 (M)));'#10'   end Mod_Add;'#10#10'   function Mod_Sub (A, B, M : Integer) return Integer is'#10'   begin'#10,
    '      return To_I4 (Mod8 (U32 (A) - U32 (B), U32 (M)));'#10'   end Mod_Sub;'#10#10'   function Mod_Mul (A, B, M : Integer) return Integer is'#10'      X : Long_Long_Integer := U32 (A);'#10,
    '      Y : Long_Long_Integer := U32 (B);'#10'      MM : Long_Long_Integer := U32 (M);'#10'      R : Long_Long_Integer := 0;'#10'   begin'#10'      X := URem8 (X, MM);'#10'      Y := URem8 (Y, MM);'#10'      while Y /= 0 loop'#10,
    '         if Y mod 2 = 1 then R := URem8 (R + X, MM); end if;'#10'         X := URem8 (X + X, MM);'#10'         Y := Y / 2;'#10'      end loop;'#10'      return To_I4 (R);'#10'   end Mod_Mul;'#10#10,
    '   function Mod_U8 (V, M : Long_Long_Integer) return Long_Long_Integer is'#10'   begin'#10'      if M = 0 then return V; end if;'#10'      return URem8 (V, M);'#10'   end Mod_U8;'#10#10,
    '   function Pow_4 (B, E : Integer) return Integer is'#10'      R : Integer := 1;'#10'   begin'#10'      if E < 0 then Raise_CE ("exposant n" & Character''Val (130) & "gatif"); end if;'#10'      for I in 1 .. E loop'#10,
    '         R := MulOvf4 (R, B);'#10'      end loop;'#10'      return R;'#10'   end Pow_4;'#10#10'   function Pow_8 (B : Long_Long_Integer; E : Integer) return Long_Long_Integer is'#10'      R : Long_Long_Integer := 1;'#10,
    '   begin'#10'      if E < 0 then Raise_CE ("exposant n" & Character''Val (130) & "gatif"); end if;'#10'      for I in 1 .. E loop'#10'         R := MulOvf8 (R, B);'#10'      end loop;'#10'      return R;'#10'   end Pow_8;'#10#10,
    '   function Pow_U8 (B : Long_Long_Integer; E : Integer) return Long_Long_Integer is'#10'      R : Long_Long_Integer := 1;'#10'   begin'#10'      for I in 1 .. E loop'#10'         R := R * B;'#10'      end loop;'#10,
    '      return R;'#10'   end Pow_U8;'#10#10'   function Pow_F (B : Long_Float; E : Integer) return Long_Float is'#10'      R : Long_Float := 1.0;'#10'      X : Long_Float := B;'#10'      N : Integer := E;'#10'   begin'#10,
    '      if N < 0 then N := -N; end if;'#10'      while N > 0 loop'#10'         if N mod 2 = 1 then R := R * X; end if;'#10'         X := X * X;'#10'         N := N / 2;'#10'      end loop;'#10'      if E < 0 then'#10,
    '         if R = 0.0 then ThrowDivZero; end if;'#10'         R := 1.0 / R;'#10'      end if;'#10'      return R;'#10'   end Pow_F;'#10#10'   function Non_Neg (N : Integer) return Integer is'#10'   begin'#10,
    '      if N < 0 then return 0; end if;'#10'      return N;'#10'   end Non_Neg;'#10#10'   function Min_4 (A, B : Integer) return Integer is'#10'   begin'#10'      if A < B then return A; end if;'#10'      return B;'#10,
    '   end Min_4;'#10#10'   function Max_4 (A, B : Integer) return Integer is'#10'   begin'#10'      if A > B then return A; end if;'#10'      return B;'#10'   end Max_4;'#10#10'   function Min_U4 (A, B : Integer) return Integer is'#10,
    '   begin'#10'      if U32 (A) < U32 (B) then return A; end if;'#10'      return B;'#10'   end Min_U4;'#10#10'   function Max_U4 (A, B : Integer) return Integer is'#10'   begin'#10,
    '      if U32 (A) > U32 (B) then return A; end if;'#10'      return B;'#10'   end Max_U4;'#10#10'   function Min_8 (A, B : Long_Long_Integer) return Long_Long_Integer is'#10'   begin'#10,
    '      if A < B then return A; end if;'#10'      return B;'#10'   end Min_8;'#10#10'   function Max_8 (A, B : Long_Long_Integer) return Long_Long_Integer is'#10'   begin'#10'      if A > B then return A; end if;'#10,
    '      return B;'#10'   end Max_8;'#10#10'   function Min_F (A, B : Long_Float) return Long_Float is'#10'   begin'#10'      if A < B then return A; end if;'#10'      return B;'#10'   end Min_F;'#10#10,
    '   function Max_F (A, B : Long_Float) return Long_Float is'#10'   begin'#10'      if A > B then return A; end if;'#10'      return B;'#10'   end Max_F;'#10#10,
    '   function Rol_64 (V : Long_Long_Integer; N, Bits : Integer) return Long_Long_Integer is'#10'      X : Word64 := To_W64 (V);'#10'      K : Integer := N mod Bits;'#10'      Msk : Word64;'#10'   begin'#10,
    '      if K = 0 then return V; end if;'#10'      if Bits >= 64 then'#10'         return From_W64 (W_Shl (X, K) or W_Shr (X, 64 - K));'#10'      end if;'#10'      Msk := W_Shl (1, Bits) - 1;'#10'      X := X and Msk;'#10,
    '      return From_W64 ((W_Shl (X, K) or W_Shr (X, Bits - K)) and Msk);'#10'   end Rol_64;'#10#10'   function Ror_64 (V : Long_Long_Integer; N, Bits : Integer) return Long_Long_Integer is'#10'   begin'#10,
    '      return Rol_64 (V, Bits - N mod Bits, Bits);'#10'   end Ror_64;'#10#10'   function Rol_32 (V, N, Bits : Integer) return Integer is'#10'   begin'#10'      return To_I4 (Rol_64 (U32 (V), N, Bits));'#10'   end Rol_32;'#10#10,
    '   function Ror_32 (V, N, Bits : Integer) return Integer is'#10'   begin'#10'      return To_I4 (Ror_64 (U32 (V), N, Bits));'#10'   end Ror_32;'#10#10'   function F2I (X : Long_Float) return Long_Long_Integer is'#10,
    '      T : Long_Float;'#10'      R : Long_Long_Integer;'#10'   begin'#10'      if F_Is_NaN (X) or else X >= 9.2233720368547758E18 or else X < -9.2233720368547758E18 then'#10'         ThrowOverflow;'#10'      end if;'#10,
    '      T := F_Truncate (X);'#10'      R := Trunc_I8 (T);'#10'      if X - T >= 0.5 then R := R + 1;'#10'      elsif T - X >= 0.5 then R := R - 1;'#10'      end if;'#10'      return R;'#10'   end F2I;'#10#10,
    '   function Round_F (X : Long_Float) return Long_Float is'#10'      T : Long_Float := F_Truncate (X);'#10'   begin'#10'      if X - T >= 0.5 then return T + 1.0; end if;'#10,
    '      if T - X >= 0.5 then return T - 1.0; end if;'#10'      return T;'#10'   end Round_F;'#10#10'   function Remainder_F (X, Y : Long_Float) return Long_Float is'#10'   begin'#10,
    '      if Y = 0.0 then ThrowDivZero; end if;'#10'      return X - F_Round_Even (X / Y) * Y;'#10'   end Remainder_F;'#10#10'   function Copy_Sign_F (X, Y : Long_Float) return Long_Float is'#10'   begin'#10,
    '      if Y < 0.0 then return -F_Abs (X); end if;'#10'      return F_Abs (X);'#10'   end Copy_Sign_F;'#10#10'   function Float_Succ (X : Long_Float; Up : Integer) return Long_Float is'#10,
    '      E : Long_Float := F_Abs (X) * 2.220446049250313E-16;'#10'   begin'#10'      if E < 4.9E-324 then E := 4.9E-324; end if;'#10'      if Up /= 0 then return X + E; end if;'#10'      return X - E;'#10,
    '   end Float_Succ;'#10#10'   function Pow10 (N : Integer) return Long_Float is'#10'   begin'#10'      return Pow_F (10.0, N);'#10'   end Pow10;'#10#10#10#10,
    '   function Make_Slice (F : Long_Long_Integer; Lo, Hi, ES : Integer) return Long_Long_Integer is'#10'      B : Integer := Fat_Bounds (F);'#10'      P : Integer;'#10'   begin'#10,
    '      if Lo <= Hi and then (Lo < Peek (B) or Hi > Peek (B + 4)) then'#10'         Raise_CE ("index check failed");'#10'      end if;'#10'      P := SS_Alloc (8);'#10'      Poke (P, Lo);'#10'      Poke (P + 4, Hi);'#10,
    '      return Make_Fat (Fat_Data (F) + (Lo - Peek (B)) * ES, P);'#10'   end Make_Slice;'#10#10'   function Arr_Slide (F : Long_Long_Integer; B, ND : Integer) return Long_Long_Integer is'#10,
    '      S : Integer := Fat_Bounds (F);'#10'      L1, L2 : Integer;'#10'   begin'#10'      for D in 0 .. ND - 1 loop'#10'         L1 := Non_Neg (Peek (S + 8 * D + 4) - Peek (S + 8 * D) + 1);'#10,
    '         L2 := Non_Neg (Peek (B + 8 * D + 4) - Peek (B + 8 * D) + 1);'#10'         if L1 /= L2 then Raise_CE ("length check failed"); end if;'#10'      end loop;'#10'      return Make_Fat (Fat_Data (F), B);'#10,
    '   end Arr_Slide;'#10#10'   function Disc_Val (A, Code, V : Integer) return Integer is'#10'      Sz, Ofs : Integer;'#10'   begin'#10'      if Code = 0 then return V; end if;'#10'      Sz := Shr (Code, 24);'#10,
    '      Ofs := Code mod 16777216 - 1;'#10'      if Sz = 1 then return Peek_B (A + Ofs); end if;'#10'      if Sz = 2 then return Peek_W (A + Ofs); end if;'#10'      return Peek (A + Ofs);'#10'   end Disc_Val;'#10#10,
    '   function Dep_Fat (A, Ofs, DLo, DLoV, DHi, DHiV : Integer) return Long_Long_Integer is'#10'      P : Integer := SS_Alloc (8);'#10'   begin'#10'      Poke (P, Disc_Val (A, DLo, DLoV));'#10,
    '      Poke (P + 4, Disc_Val (A, DHi, DHiV));'#10'      return Make_Fat (A + Ofs, P);'#10'   end Dep_Fat;'#10#10'   procedure Arr_Copy (Dst, Src : Long_Long_Integer; ND, ES : Integer) is'#10,
    '      BD : Integer := Fat_Bounds (Dst);'#10'      BS : Integer := Fat_Bounds (Src);'#10'      L1, L2 : Integer;'#10'   begin'#10'      for D in 0 .. ND - 1 loop'#10,
    '         L1 := Non_Neg (Peek (BD + 8 * D + 4) - Peek (BD + 8 * D) + 1);'#10'         L2 := Non_Neg (Peek (BS + 8 * D + 4) - Peek (BS + 8 * D) + 1);'#10,
    '         if L1 /= L2 then Raise_CE ("length check failed"); end if;'#10'      end loop;'#10'      Mem_Move (Fat_Data (Dst), Fat_Data (Src), Bnd_Count (BS, ND) * ES);'#10'   end Arr_Copy;'#10#10,
    '   function Arr_Eq (A, B : Long_Long_Integer; ND, ES : Integer) return Boolean is'#10'      BA : Integer := Fat_Bounds (A);'#10'      BB : Integer := Fat_Bounds (B);'#10'      L1, L2 : Integer;'#10,
    '      DA : Integer := Fat_Data (A);'#10'      DB : Integer := Fat_Data (B);'#10'   begin'#10'      for D in 0 .. ND - 1 loop'#10'         L1 := Non_Neg (Peek (BA + 8 * D + 4) - Peek (BA + 8 * D) + 1);'#10,
    '         L2 := Non_Neg (Peek (BB + 8 * D + 4) - Peek (BB + 8 * D) + 1);'#10'         if L1 /= L2 then return False; end if;'#10'      end loop;'#10'      for I in 0 .. Bnd_Count (BA, ND) * ES - 1 loop'#10,
    '         if Peek_B (DA + I) /= Peek_B (DB + I) then return False; end if;'#10'      end loop;'#10'      return True;'#10'   end Arr_Eq;'#10#10'   function Elem_At (P, ES : Integer) return Long_Long_Integer is'#10'   begin'#10,
    '      if ES = 1 then return Long_Long_Integer (Peek_B (P)); end if;'#10'      if ES = 2 then return Long_Long_Integer (Peek_W (P)); end if;'#10,
    '      if ES = 4 then return Long_Long_Integer (Peek (P)); end if;'#10'      return Long_Long_Integer (Peek (P)) + Shl8 (Long_Long_Integer (Peek (P + 4)), 32);'#10'   end Elem_At;'#10#10,
    '   function Arr_Cmp (A, B : Long_Long_Integer; ES : Integer) return Integer is'#10'      BA : Integer := Fat_Bounds (A);'#10'      BB : Integer := Fat_Bounds (B);'#10,
    '      LA : Integer := Non_Neg (Peek (BA + 4) - Peek (BA) + 1);'#10'      LB : Integer := Non_Neg (Peek (BB + 4) - Peek (BB) + 1);'#10'      X, Y : Long_Long_Integer;'#10'   begin'#10'      for I in 0 .. LA - 1 loop'#10,
    '         if I >= LB then return 1; end if;'#10'         X := Elem_At (Fat_Data (A) + I * ES, ES);'#10'         Y := Elem_At (Fat_Data (B) + I * ES, ES);'#10'         if X < Y then return -1; end if;'#10,
    '         if X > Y then return 1; end if;'#10'      end loop;'#10'      if LA < LB then return -1; end if;'#10'      return 0;'#10'   end Arr_Cmp;'#10#10'   function Mem_Eq (A, B, Size : Integer) return Boolean is'#10,
    '      N : Integer := Size;'#10'   begin'#10'      if N < 0 then'#10'         if Peek (A) /= Peek (B) then return False; end if;'#10'         N := Obj_Size (A);'#10'      end if;'#10'      for I in 0 .. N - 1 loop'#10,
    '         if Peek_B (A + I) /= Peek_B (B + I) then return False; end if;'#10'      end loop;'#10'      return True;'#10'   end Mem_Eq;'#10#10,
    '   function Concat (A, B : Long_Long_Integer; ES, Lo : Integer) return Long_Long_Integer is'#10'      BA : Integer := Fat_Bounds (A);'#10'      BB : Integer := Fat_Bounds (B);'#10,
    '      LA : Integer := Non_Neg (Peek (BA + 4) - Peek (BA) + 1);'#10'      LB : Integer := Non_Neg (Peek (BB + 4) - Peek (BB) + 1);'#10'      P, F : Integer;'#10'   begin'#10'      if LA = 0 then'#10,
    '         if LB = 0 then'#10'            P := SS_Alloc (8);'#10'            Poke (P, Peek (BB));'#10'            Poke (P + 4, Peek (BB + 4));'#10'            return Make_Fat (P + 8, P);'#10'         end if;'#10,
    '         F := Peek (BB);'#10'      else'#10'         F := Peek (BA);'#10'      end if;'#10'      P := SS_Alloc (8 + (LA + LB) * ES);'#10'      Poke (P, F);'#10'      Poke (P + 4, F + LA + LB - 1);'#10,
    '      Mem_Move (P + 8, Fat_Data (A), LA * ES);'#10'      Mem_Move (P + 8 + LA * ES, Fat_Data (B), LB * ES);'#10'      return Make_Fat (P + 8, P);'#10'   end Concat;'#10#10,
    '   function Bool_Arr (A, B : Long_Long_Integer; Op : Integer) return Long_Long_Integer is'#10'      BA : Integer := Fat_Bounds (A);'#10'      LA : Integer := Non_Neg (Peek (BA + 4) - Peek (BA) + 1);'#10,
    '      LB : Integer;'#10'      P, X, Y, R : Integer;'#10'   begin'#10'      if Op /= 23 then'#10'         LB := Non_Neg (Peek (Fat_Bounds (B) + 4) - Peek (Fat_Bounds (B)) + 1);'#10,
    '         if LA /= LB then Raise_CE ("length check failed"); end if;'#10'      end if;'#10'      P := SS_Alloc (8 + LA);'#10'      Poke (P, Peek (BA));'#10'      Poke (P + 4, Peek (BA + 4));'#10,
    '      for I in 0 .. LA - 1 loop'#10'         X := Peek_B (Fat_Data (A) + I);'#10'         if Op /= 23 then Y := Peek_B (Fat_Data (B) + I); else Y := 0; end if;'#10'         if Op = 1 then R := X * Y;'#10,
    '         elsif Op = 2 then R := Min_4 (X + Y, 1);'#10'         elsif Op = 3 then R := (X + Y) mod 2;'#10'         else R := 1 - X;'#10'         end if;'#10'         Poke_B (P + 8 + I, R);'#10'      end loop;'#10,
    '      return Make_Fat (P + 8, P);'#10'   end Bool_Arr;'#10#10'   function Tag_In (Tag, DT : Integer) return Boolean is'#10'      T : Integer := Tag;'#10'   begin'#10'      while T /= 0 loop'#10,
    '         if T = DT then return True; end if;'#10'         T := Peek (T + 4);'#10'      end loop;'#10'      return False;'#10'   end Tag_In;'#10#10'   procedure Tag_Check (Tag, DT : Integer) is'#10'   begin'#10,
    '      if not Tag_In (Tag, DT) then Raise_CE ("tag check failed"); end if;'#10'   end Tag_Check;'#10#10#10#10'   function Upper (C : Character) return Character is'#10'   begin'#10'      if C >= ''a'' and C <= ''z'' then'#10,
    '         return Character''Val (Character''Pos (C) - 32);'#10'      end if;'#10'      return C;'#10'   end Upper;'#10#10'   function Int_Text (V : Long_Long_Integer; Base : Integer) return String is'#10,
    '      Buf : String (1 .. 70);'#10'      P : Integer := 71;'#10'      X : Long_Long_Integer := V;'#10'      D : Integer;'#10'      Neg : Boolean := V < 0;'#10'      Hex : constant String := "0123456789ABCDEF";'#10'   begin'#10,
    '      if X = 0 then'#10'         return "0";'#10'      end if;'#10'      while X /= 0 loop'#10'         D := Integer (X rem Long_Long_Integer (Base));'#10'         if D < 0 then D := -D; end if;'#10'         P := P - 1;'#10,
    '         Buf (P) := Hex (D + 1);'#10'         X := X / Long_Long_Integer (Base);'#10'      end loop;'#10'      if Neg then'#10'         P := P - 1;'#10'         Buf (P) := ''-'';'#10'      end if;'#10'      return Buf (P .. 70);'#10,
    '   end Int_Text;'#10#10'   function Int_Image (V : Long_Long_Integer) return String is'#10'   begin'#10'      if V < 0 then return Int_Text (V, 10); end if;'#10'      return '' '' & Int_Text (V, 10);'#10'   end Int_Image;'#10#10,
    '   function Char_Image (C : Integer) return String is'#10'      R : String (1 .. 3);'#10'   begin'#10'      if C < 32 or C = 127 then'#10'         if C = 0 then return "NUL"; end if;'#10,
    '         if C = 9 then return "HT"; end if;'#10'         if C = 10 then return "LF"; end if;'#10'         if C = 13 then return "CR"; end if;'#10'         if C = 27 then return "ESC"; end if;'#10,
    '         if C = 127 then return "DEL"; end if;'#10'         return "Character''Val(" & Int_Text (Long_Long_Integer (C), 10) & ")";'#10'      end if;'#10'      R (1) := '''''';'#10'      R (2) := Character''Val (C);'#10,
    '      R (3) := '''''';'#10'      return R;'#10'   end Char_Image;'#10#10'   function Enum_Image (V, Tab : Integer) return String is'#10'   begin'#10'      if V < 0 or V >= Peek (Tab) then'#10,
    '         Raise_CE ("range check failed");'#10'      end if;'#10'      return From_Mem (Peek (Tab + 4 + 8 * V), Peek (Tab + 8 + 8 * V));'#10'   end Enum_Image;'#10#10#10,
    '   procedure Decompose (X : Long_Float; Nd : Integer; M : out Long_Long_Integer; E : out Integer) is'#10'      Y : Long_Float := X;'#10'      K : Integer := 0;'#10'      Lim : Long_Long_Integer;'#10'   begin'#10,
    '      if Y = 0.0 then M := 0; E := 0; return; end if;'#10'      while Y >= 1.0E100 loop Y := Y / 1.0E100; K := K + 100; end loop;'#10'      while Y < 1.0E-100 loop Y := Y * 1.0E100; K := K - 100; end loop;'#10,
    '      while Y >= 10.0 loop Y := Y / 10.0; K := K + 1; end loop;'#10'      while Y < 1.0 loop Y := Y * 10.0; K := K - 1; end loop;'#10'      M := F2I (Y * Pow10 (Nd - 1));'#10'      Lim := 1;'#10,
    '      for I in 1 .. Nd loop Lim := Lim * 10; end loop;'#10'      if M >= Lim then'#10'         M := M / 10;'#10'         K := K + 1;'#10'      end if;'#10'      E := K;'#10'   end Decompose;'#10#10,
    '   function Format_Float (X : Long_Float; Fore, Aft, Exp : Integer) return String is'#10'      Buf : String (1 .. 400);'#10'      L : Integer := 0;'#10'      Neg : Boolean := X < 0.0;'#10,
    '      Y : Long_Float := F_Abs (X);'#10'      A : Integer := Aft;'#10'      M, IP, FP, P10 : Long_Long_Integer;'#10'      E, Nd : Integer;'#10'      procedure Add (C : Character) is'#10'      begin'#10,
    '         if L < 400 then L := L + 1; Buf (L) := C; end if;'#10'      end Add;'#10'      procedure Add_Str (S : String) is'#10'      begin'#10'         for I in S''Range loop Add (S (I)); end loop;'#10'      end Add_Str;'#10,
    '      procedure Pad_Int (S : String) is'#10'         W : Integer := S''Length;'#10'      begin'#10'         if Neg then W := W + 1; end if;'#10'         for I in W + 1 .. Fore loop Add ('' ''); end loop;'#10,
    '         if Neg then Add (''-''); end if;'#10'         Add_Str (S);'#10'      end Pad_Int;'#10'   begin'#10'      if A < 1 then A := 1; end if;'#10'      if F_Is_NaN (X) then return "NaN"; end if;'#10'      if Exp > 0 then'#10,
    '         Nd := A + 1;'#10'         if Nd > 17 then Nd := 17; end if;'#10'         Decompose (Y, Nd, M, E);'#10'         if M = 0 then'#10'            Neg := False;'#10'            Pad_Int ("0");'#10'            Add (''.'');'#10,
    '            for I in 1 .. A loop Add (''0''); end loop;'#10'            E := 0;'#10'         else'#10'         declare'#10'            S : constant String := Int_Text (M, 10);'#10'         begin'#10,
    '            Pad_Int (S (S''First .. S''First));'#10'            Add (''.'');'#10'            Add_Str (S (S''First + 1 .. S''Last));'#10'            for I in Nd .. A loop Add (''0''); end loop;'#10'         end;'#10,
    '         end if;'#10'         Add (''E'');'#10'         if E < 0 then Add (''-''); else Add (''+''); end if;'#10'         declare'#10'            S : constant String := Int_Text (Long_Long_Integer (abs E), 10);'#10,
    '         begin'#10'            for I in S''Length + 1 .. Exp - 1 loop Add (''0''); end loop;'#10'            Add_Str (S);'#10'         end;'#10'      else'#10'         if Y >= 9.0E18 then'#10,
    '            return Format_Float (X, Fore, Aft, 3);'#10'         end if;'#10'         if A > 17 then A := 17; end if;'#10'         P10 := 1;'#10'         for I in 1 .. A loop P10 := P10 * 10; end loop;'#10,
    '         if Y * Long_Float (P10) >= 9.0E18 then'#10'            IP := F2I (F_Truncate (Y));'#10'            FP := 0;'#10'         else'#10'            M := F2I (Y * Long_Float (P10));'#10'            IP := M / P10;'#10,
    '            FP := M rem P10;'#10'         end if;'#10'         if IP = 0 and FP = 0 then Neg := False; end if;'#10'         Pad_Int (Int_Text (IP, 10));'#10'         Add (''.'');'#10'         declare'#10,
    '            S : constant String := Int_Text (FP, 10);'#10'         begin'#10'            for I in S''Length + 1 .. A loop Add (''0''); end loop;'#10'            Add_Str (S);'#10'         end;'#10'      end if;'#10,
    '      return Buf (1 .. L);'#10'   end Format_Float;'#10#10'   function Img_Trim (S : String) return String is'#10'   begin'#10'      if S''Length > 0 and then S (S''First) = '' '' then'#10,
    '         return S (S''First + 1 .. S''Last);'#10'      end if;'#10'      return S;'#10'   end Img_Trim;'#10#10'   function Float_Image (X : Long_Float; Digs : Integer) return String is'#10'   begin'#10,
    '      return Format_Float (X, 2, Digs - 1, 3);'#10'   end Float_Image;'#10#10'   function Fixed_Image (X : Long_Float; Aft : Integer) return String is'#10'   begin'#10'      return Format_Float (X, 2, Aft, 0);'#10,
    '   end Fixed_Image;'#10#10#10#10'   function Digit_Val (C : Character) return Integer is'#10'   begin'#10'      if C >= ''0'' and C <= ''9'' then return Character''Pos (C) - 48; end if;'#10,
    '      if C >= ''A'' and C <= ''F'' then return Character''Pos (C) - 55; end if;'#10'      if C >= ''a'' and C <= ''f'' then return Character''Pos (C) - 87; end if;'#10'      return 99;'#10'   end Digit_Val;'#10#10,
    '   procedure Parse_Int (S : String; Pos : in out Integer; V : out Long_Long_Integer; Ok : out Boolean) is'#10'      P : Integer := Pos;'#10'      Neg : Boolean := False;'#10'      R : Long_Long_Integer := 0;'#10,
    '      Base : Integer := 10;'#10'      D, N : Integer := 0;'#10'      Ex : Long_Long_Integer;'#10'   begin'#10'      Ok := False;'#10'      V := 0;'#10'      if P <= S''Last and then (S (P) = ''-'' or S (P) = ''+'') then'#10,
    '         Neg := S (P) = ''-'';'#10'         P := P + 1;'#10'      end if;'#10'      while P <= S''Last loop'#10'         if S (P) = ''_'' and N > 0 then'#10'            null;'#10'         else'#10'            D := Digit_Val (S (P));'#10,
    '            exit when D >= Base;'#10'            R := R * Long_Long_Integer (Base) + Long_Long_Integer (D);'#10'            N := N + 1;'#10'         end if;'#10'         P := P + 1;'#10'      end loop;'#10,
    '      if N = 0 then return; end if;'#10'      if P <= S''Last and then S (P) = ''#'' then'#10'         Base := Integer (R);'#10'         if Base < 2 or Base > 16 then return; end if;'#10'         R := 0; N := 0;'#10,
    '         P := P + 1;'#10'         while P <= S''Last and then S (P) /= ''#'' loop'#10'            if S (P) /= ''_'' then'#10'               D := Digit_Val (S (P));'#10'               if D >= Base then return; end if;'#10,
    '               R := R * Long_Long_Integer (Base) + Long_Long_Integer (D);'#10'               N := N + 1;'#10'            end if;'#10'            P := P + 1;'#10'         end loop;'#10,
    '         if P > S''Last or N = 0 then return; end if;'#10'         P := P + 1;'#10'      end if;'#10'      if P < S''Last and then (S (P) = ''E'' or S (P) = ''e'') then'#10'         P := P + 1;'#10,
    '         if S (P) = ''+'' then P := P + 1; end if;'#10'         Ex := 0;'#10'         while P <= S''Last and then S (P) >= ''0'' and then S (P) <= ''9'' loop'#10,
    '            Ex := Ex * 10 + Long_Long_Integer (Digit_Val (S (P)));'#10'            P := P + 1;'#10'         end loop;'#10'         for I in 1 .. Ex loop R := R * Long_Long_Integer (Base); end loop;'#10'      end if;'#10,
    '      if Neg then R := -R; end if;'#10'      V := R;'#10'      Pos := P;'#10'      Ok := True;'#10'   end Parse_Int;'#10#10,
    '   procedure Parse_Float (S : String; Pos : in out Integer; V : out Long_Float; Ok : out Boolean) is'#10'      P : Integer := Pos;'#10'      Neg : Boolean := False;'#10'      R : Long_Float := 0.0;'#10,
    '      N, Ex, ES : Integer := 0;'#10'      F : Long_Float := 0.1;'#10'   begin'#10'      Ok := False;'#10'      V := 0.0;'#10'      if P <= S''Last and then (S (P) = ''-'' or S (P) = ''+'') then'#10'         Neg := S (P) = ''-'';'#10,
    '         P := P + 1;'#10'      end if;'#10'      while P <= S''Last and then ((S (P) >= ''0'' and S (P) <= ''9'') or S (P) = ''_'') loop'#10'         if S (P) /= ''_'' then'#10,
    '            R := R * 10.0 + Long_Float (Digit_Val (S (P)));'#10'            N := N + 1;'#10'         end if;'#10'         P := P + 1;'#10'      end loop;'#10'      if N = 0 then return; end if;'#10,
    '      if P <= S''Last and then S (P) = ''.'' then'#10'         P := P + 1;'#10'         while P <= S''Last and then ((S (P) >= ''0'' and S (P) <= ''9'') or S (P) = ''_'') loop'#10'            if S (P) /= ''_'' then'#10,
    '               R := R + Long_Float (Digit_Val (S (P))) * F;'#10'               F := F / 10.0;'#10'            end if;'#10'            P := P + 1;'#10'         end loop;'#10'      end if;'#10,
    '      if P < S''Last and then (S (P) = ''E'' or S (P) = ''e'') then'#10'         P := P + 1;'#10'         ES := 1;'#10'         if S (P) = ''-'' then ES := -1; P := P + 1;'#10'         elsif S (P) = ''+'' then P := P + 1;'#10,
    '         end if;'#10'         while P <= S''Last and then S (P) >= ''0'' and then S (P) <= ''9'' loop'#10'            if Ex < 10000 then Ex := Ex * 10 + Digit_Val (S (P)); end if;'#10'            P := P + 1;'#10,
    '         end loop;'#10'         if Ex > 308 then Ex := 308; end if;'#10'         R := R * Pow10 (ES * Ex);'#10'      end if;'#10'      if Neg then R := -R; end if;'#10'      V := R;'#10'      Pos := P;'#10'      Ok := True;'#10,
    '   end Parse_Float;'#10#10'   function Trim_First (S : String) return Integer is'#10'      P : Integer := S''First;'#10'   begin'#10,
    '      while P <= S''Last and then (S (P) = '' '' or S (P) = Character''Val (9)) loop P := P + 1; end loop;'#10'      return P;'#10'   end Trim_First;'#10#10'   function Trim_Last (S : String) return Integer is'#10,
    '      P : Integer := S''Last;'#10'   begin'#10'      while P >= S''First and then (S (P) = '' '' or S (P) = Character''Val (9)) loop P := P - 1; end loop;'#10'      return P;'#10'   end Trim_Last;'#10#10,
    '   function Int_Value (S : String) return Long_Long_Integer is'#10'      P : Integer := Trim_First (S);'#10'      L : Integer := Trim_Last (S);'#10'      V : Long_Long_Integer;'#10'      Ok : Boolean;'#10'   begin'#10,
    '      Parse_Int (S (S''First .. L), P, V, Ok);'#10'      if not Ok or P <= L then Raise_CE ("bad input for ''Value: """ & S & """"); end if;'#10'      return V;'#10'   end Int_Value;'#10#10,
    '   function Float_Value (S : String) return Long_Float is'#10'      P : Integer := Trim_First (S);'#10'      L : Integer := Trim_Last (S);'#10'      V : Long_Float;'#10'      Ok : Boolean;'#10'   begin'#10,
    '      Parse_Float (S (S''First .. L), P, V, Ok);'#10'      if not Ok or P <= L then Raise_CE ("bad input for ''Value: """ & S & """"); end if;'#10'      return V;'#10'   end Float_Value;'#10#10,
    '   function Char_Value (S : String) return Integer is'#10'      P : Integer := Trim_First (S);'#10'      L : Integer := Trim_Last (S);'#10'   begin'#10,
    '      if L - P = 2 and then S (P) = '''''' and then S (L) = '''''' then'#10'         return Character''Pos (S (P + 1));'#10'      end if;'#10'      Raise_CE ("bad input for ''Value: """ & S & """");'#10'      return 0;'#10,
    '   end Char_Value;'#10#10'   function Enum_Value (S : String; Tab : Integer) return Integer is'#10'      P : Integer := Trim_First (S);'#10'      L : Integer := Trim_Last (S);'#10'      N, A : Integer;'#10,
    '      Ok : Boolean;'#10'   begin'#10'      for I in 0 .. Peek (Tab) - 1 loop'#10'         N := Peek (Tab + 8 + 8 * I);'#10'         A := Peek (Tab + 4 + 8 * I);'#10'         if N = L - P + 1 then'#10'            Ok := True;'#10,
    '            for J in 0 .. N - 1 loop'#10'               if Upper (S (P + J)) /= Upper (Character''Val (Peek_B (A + J))) then'#10,
    '                  if not (N = 3 and Peek_B (A) = 39) or else S (P + J) /= Character''Val (Peek_B (A + J)) then'#10'                     Ok := False;'#10'                     exit;'#10'                  end if;'#10,
    '               end if;'#10'            end loop;'#10'            if Ok then return I; end if;'#10'         end if;'#10'      end loop;'#10'      Raise_CE ("bad input for ''Value: """ & S & """");'#10'      return 0;'#10,
    '   end Enum_Value;'#10#10#10#10'   procedure Delay_For (D : Duration) is'#10'   begin'#10'      Out_Flush;'#10'      if D > 0.0 then'#10'         Os_Sleep (Integer (Long_Float (D) * 1000.0));'#10'      end if;'#10'   end Delay_For;'#10#10,
    '   procedure Delay_Until (T : Long_Long_Integer) is'#10'      N : Long_Long_Integer := Os_Now;'#10'   begin'#10'      Out_Flush;'#10'      if T > N then'#10'         Os_Sleep (Integer (T - N));'#10'      end if;'#10,
    '   end Delay_Until;'#10#10'   function Task_Callable (A : Integer) return Boolean is'#10'   begin'#10'      return Peek (A) = 0;'#10'   end Task_Callable;'#10#10'   function Task_Terminated (A : Integer) return Boolean is'#10,
    '   begin'#10'      return Peek (A) /= 0;'#10'   end Task_Terminated;'#10#10'begin'#10'   if SS_Ptr = 0 then'#10'      Os_Init;'#10'   end if;'#10'end Z_Rt;'#10#10'package Ada is'#10'   pragma Pure;'#10'end Ada;'#10#10'package System is'#10,
    '   pragma Pure;'#10'   type Address is new Integer;'#10'   Null_Address : constant Address := 0;'#10'   Storage_Unit : constant := 8;'#10'   Word_Size    : constant := 32;'#10'   Memory_Size  : constant := 2 ** 31;'#10,
    '   Min_Int      : constant := Long_Long_Integer''First;'#10'   Max_Int      : constant := Long_Long_Integer''Last;'#10'   Max_Binary_Modulus    : constant := 2 ** 64;'#10,
    '   Max_Nonbinary_Modulus : constant := 2 ** 32 - 1;'#10'   Max_Digits   : constant := 15;'#10'   Max_Mantissa : constant := 63;'#10'   Fine_Delta   : constant := 2.0 ** (-31);'#10'   Tick         : constant := 0.01;'#10,
    '   type Name is (OS2, Windows, MSDOS, Linux);'#10'   System_Name : constant Name := OS2;'#10'   subtype Any_Priority is Integer range 0 .. 31;'#10'   subtype Priority is Any_Priority range 0 .. 30;'#10,
    '   subtype Interrupt_Priority is Any_Priority range 31 .. 31;'#10'   Default_Priority : constant Priority := 15;'#10'   type Bit_Order is (High_Order_First, Low_Order_First);'#10,
    '   Default_Bit_Order : constant Bit_Order := Low_Order_First;'#10'end System;'#10#10'package System.Storage_Elements is'#10'   pragma Pure;'#10'   type Storage_Offset is range -2147483648 .. 2147483647;'#10,
    '   subtype Storage_Count is Storage_Offset range 0 .. Storage_Offset''Last;'#10'   type Storage_Element is mod 256;'#10'   type Storage_Array is array (Storage_Offset range <>) of Storage_Element;'#10,
    '   function "+" (Left : Address; Right : Storage_Offset) return Address;'#10'   function "-" (Left : Address; Right : Storage_Offset) return Address;'#10,
    '   function "-" (Left, Right : Address) return Storage_Offset;'#10'   function To_Address (Value : Integer) return Address;'#10'   function To_Integer (Value : Address) return Integer;'#10,
    'end System.Storage_Elements;'#10#10'package body System.Storage_Elements is'#10'   function "+" (Left : Address; Right : Storage_Offset) return Address is'#10'   begin'#10,
    '      return Address (Integer (Left) + Integer (Right));'#10'   end "+";'#10'   function "-" (Left : Address; Right : Storage_Offset) return Address is'#10'   begin'#10,
    '      return Address (Integer (Left) - Integer (Right));'#10'   end "-";'#10'   function "-" (Left, Right : Address) return Storage_Offset is'#10'   begin'#10,
    '      return Storage_Offset (Integer (Left) - Integer (Right));'#10'   end "-";'#10'   function To_Address (Value : Integer) return Address is'#10'   begin'#10'      return Address (Value);'#10'   end To_Address;'#10,
    '   function To_Integer (Value : Address) return Integer is'#10'   begin'#10'      return Integer (Value);'#10'   end To_Integer;'#10'end System.Storage_Elements;'#10#10'package Ada.Exceptions is'#10,
    '   type Exception_Id is new Integer;'#10'   Null_Id : constant Exception_Id := 0;'#10'   type Exception_Occurrence is new Integer;'#10'   type Exception_Occurrence_Access is access all Exception_Occurrence;'#10,
    '   Null_Occurrence : constant Exception_Occurrence := 0;'#10'   function Exception_Name (Id : Exception_Id) return String;'#10'   function Exception_Name (X : Exception_Occurrence) return String;'#10,
    '   function Exception_Message (X : Exception_Occurrence) return String;'#10'   function Exception_Information (X : Exception_Occurrence) return String;'#10,
    '   function Exception_Identity (X : Exception_Occurrence) return Exception_Id;'#10'   procedure Raise_Exception (E : Exception_Id; Message : String := "");'#10,
    '   procedure Reraise_Occurrence (X : Exception_Occurrence);'#10'   procedure Save_Occurrence (Target : out Exception_Occurrence; Source : Exception_Occurrence);'#10'end Ada.Exceptions;'#10#10'with Z_Rt;'#10,
    'package body Ada.Exceptions is'#10'   function Name_Of (P : Integer) return String is'#10'      R : String (1 .. Z_Rt.Peek (P + 4));'#10'   begin'#10'      for I in R''Range loop'#10,
    '         R (I) := Z_Rt.Upper (Character''Val (Z_Rt.Peek_B (Z_Rt.Peek (P) + I - 1)));'#10'      end loop;'#10'      return R;'#10'   end Name_Of;'#10'   function Exception_Name (Id : Exception_Id) return String is'#10,
    '   begin'#10'      if Id = 0 then return ""; end if;'#10'      return Name_Of (Integer (Id));'#10'   end Exception_Name;'#10'   function Exception_Name (X : Exception_Occurrence) return String is'#10'   begin'#10,
    '      if X = 0 then return ""; end if;'#10'      return Name_Of (Integer (X));'#10'   end Exception_Name;'#10'   function Exception_Message (X : Exception_Occurrence) return String is'#10'   begin'#10,
    '      return Z_Rt.Msg_Buf (1 .. Z_Rt.Msg_Len);'#10'   end Exception_Message;'#10'   function Exception_Information (X : Exception_Occurrence) return String is'#10'   begin'#10,
    '      if Z_Rt.Msg_Len = 0 then return Exception_Name (X); end if;'#10'      return Exception_Name (X) & ": " & Z_Rt.Msg_Buf (1 .. Z_Rt.Msg_Len);'#10'   end Exception_Information;'#10,
    '   function Exception_Identity (X : Exception_Occurrence) return Exception_Id is'#10'   begin'#10'      return Exception_Id (X);'#10'   end Exception_Identity;'#10,
    '   procedure Raise_Exception (E : Exception_Id; Message : String := "") is'#10'   begin'#10'      if E = 0 then return; end if;'#10'      Z_Rt.Set_Msg (Message);'#10'      Z_Rt.Throw_Raw (Integer (E));'#10,
    '   end Raise_Exception;'#10'   procedure Reraise_Occurrence (X : Exception_Occurrence) is'#10'   begin'#10'      if X = 0 then return; end if;'#10'      Z_Rt.Throw_Raw (Integer (X));'#10'   end Reraise_Occurrence;'#10,
    '   procedure Save_Occurrence (Target : out Exception_Occurrence; Source : Exception_Occurrence) is'#10'   begin'#10'      Target := Source;'#10'   end Save_Occurrence;'#10'end Ada.Exceptions;'#10#10'with Z_Rt;'#10,
    'package Ada.Assertions is'#10'   Assertion_Error : exception renames Z_Rt.Assertion_Error;'#10'   procedure Assert (Check : Boolean);'#10'   procedure Assert (Check : Boolean; Message : String);'#10,
    'end Ada.Assertions;'#10#10'package body Ada.Assertions is'#10'   procedure Assert (Check : Boolean) is'#10'   begin'#10'      if not Check then raise Assertion_Error; end if;'#10'   end Assert;'#10,
    '   procedure Assert (Check : Boolean; Message : String) is'#10'   begin'#10'      if not Check then raise Assertion_Error with Message; end if;'#10'   end Assert;'#10'end Ada.Assertions;'#10#10,
    'package Ada.IO_Exceptions is'#10'   pragma Pure;'#10'   Status_Error : exception;'#10'   Mode_Error   : exception;'#10'   Name_Error   : exception;'#10'   Use_Error    : exception;'#10'   Device_Error : exception;'#10,
    '   End_Error    : exception;'#10'   Data_Error   : exception;'#10'   Layout_Error : exception;'#10'end Ada.IO_Exceptions;'#10#10'with Ada.IO_Exceptions;'#10'package Ada.Text_IO is'#10'   type File_Type is limited private;'#10,
    '   type File_Mode is (In_File, Out_File, Append_File);'#10'   type Count is range 0 .. 2147483647;'#10'   subtype Positive_Count is Count range 1 .. Count''Last;'#10'   Unbounded : constant Count := 0;'#10,
    '   subtype Field is Integer range 0 .. 255;'#10'   subtype Number_Base is Integer range 2 .. 16;'#10'   type Type_Set is (Lower_Case, Upper_Case);'#10#10,
    '   Status_Error : exception renames Ada.IO_Exceptions.Status_Error;'#10'   Mode_Error   : exception renames Ada.IO_Exceptions.Mode_Error;'#10'   Name_Error   : exception renames Ada.IO_Exceptions.Name_Error;'#10,
    '   Use_Error    : exception renames Ada.IO_Exceptions.Use_Error;'#10'   Device_Error : exception renames Ada.IO_Exceptions.Device_Error;'#10'   End_Error    : exception renames Ada.IO_Exceptions.End_Error;'#10,
    '   Data_Error   : exception renames Ada.IO_Exceptions.Data_Error;'#10'   Layout_Error : exception renames Ada.IO_Exceptions.Layout_Error;'#10#10,
    '   procedure Create (File : in out File_Type; Mode : File_Mode := Out_File;'#10'                     Name : String := ""; Form : String := "");'#10,
    '   procedure Open (File : in out File_Type; Mode : File_Mode;'#10'                   Name : String; Form : String := "");'#10'   procedure Close (File : in out File_Type);'#10,
    '   procedure Delete (File : in out File_Type);'#10'   procedure Reset (File : in out File_Type; Mode : File_Mode);'#10'   procedure Reset (File : in out File_Type);'#10,
    '   function Mode (File : File_Type) return File_Mode;'#10'   function Name (File : File_Type) return String;'#10'   function Form (File : File_Type) return String;'#10,
    '   function Is_Open (File : File_Type) return Boolean;'#10#10'   procedure Set_Input (File : File_Type);'#10'   procedure Set_Output (File : File_Type);'#10'   procedure Set_Error (File : File_Type);'#10,
    '   function Standard_Input return File_Type;'#10'   function Standard_Output return File_Type;'#10'   function Standard_Error return File_Type;'#10'   function Current_Input return File_Type;'#10,
    '   function Current_Output return File_Type;'#10'   function Current_Error return File_Type;'#10#10'   procedure Flush (File : File_Type);'#10'   procedure Flush;'#10#10,
    '   procedure Set_Line_Length (File : File_Type; To : Count);'#10'   procedure Set_Line_Length (To : Count);'#10'   procedure Set_Page_Length (File : File_Type; To : Count);'#10,
    '   procedure Set_Page_Length (To : Count);'#10'   function Line_Length (File : File_Type) return Count;'#10'   function Line_Length return Count;'#10'   function Page_Length (File : File_Type) return Count;'#10,
    '   function Page_Length return Count;'#10#10'   procedure New_Line (File : File_Type; Spacing : Positive_Count := 1);'#10'   procedure New_Line (Spacing : Positive_Count := 1);'#10,
    '   procedure Skip_Line (File : File_Type; Spacing : Positive_Count := 1);'#10'   procedure Skip_Line (Spacing : Positive_Count := 1);'#10'   function End_Of_Line (File : File_Type) return Boolean;'#10,
    '   function End_Of_Line return Boolean;'#10'   procedure New_Page (File : File_Type);'#10'   procedure New_Page;'#10'   procedure Skip_Page (File : File_Type);'#10'   procedure Skip_Page;'#10,
    '   function End_Of_Page (File : File_Type) return Boolean;'#10'   function End_Of_Page return Boolean;'#10'   function End_Of_File (File : File_Type) return Boolean;'#10'   function End_Of_File return Boolean;'#10#10,
    '   procedure Set_Col (File : File_Type; To : Positive_Count);'#10'   procedure Set_Col (To : Positive_Count);'#10'   procedure Set_Line (File : File_Type; To : Positive_Count);'#10,
    '   procedure Set_Line (To : Positive_Count);'#10'   function Col (File : File_Type) return Positive_Count;'#10'   function Col return Positive_Count;'#10,
    '   function Line (File : File_Type) return Positive_Count;'#10'   function Line return Positive_Count;'#10'   function Page (File : File_Type) return Positive_Count;'#10'   function Page return Positive_Count;'#10#10,
    '   procedure Get (File : File_Type; Item : out Character);'#10'   procedure Get (Item : out Character);'#10'   procedure Put (File : File_Type; Item : Character);'#10'   procedure Put (Item : Character);'#10,
    '   procedure Look_Ahead (File : File_Type; Item : out Character; End_Of_Line : out Boolean);'#10'   procedure Look_Ahead (Item : out Character; End_Of_Line : out Boolean);'#10,
    '   procedure Get_Immediate (File : File_Type; Item : out Character);'#10'   procedure Get_Immediate (Item : out Character);'#10,
    '   procedure Get_Immediate (File : File_Type; Item : out Character; Available : out Boolean);'#10'   procedure Get_Immediate (Item : out Character; Available : out Boolean);'#10#10,
    '   procedure Get (File : File_Type; Item : out String);'#10'   procedure Get (Item : out String);'#10'   procedure Put (File : File_Type; Item : String);'#10'   procedure Put (Item : String);'#10,
    '   procedure Get_Line (File : File_Type; Item : out String; Last : out Natural);'#10'   procedure Get_Line (Item : out String; Last : out Natural);'#10'   function Get_Line (File : File_Type) return String;'#10,
    '   function Get_Line return String;'#10'   procedure Put_Line (File : File_Type; Item : String);'#10'   procedure Put_Line (Item : String);'#10#10'   generic'#10'      type Num is range <>;'#10'   package Integer_IO is'#10,
    '      Default_Width : Field := Num''Width;'#10'      Default_Base  : Number_Base := 10;'#10'      procedure Get (File : File_Type; Item : out Num; Width : Field := 0);'#10,
    '      procedure Get (Item : out Num; Width : Field := 0);'#10'      procedure Put (File : File_Type; Item : Num; Width : Field := Default_Width;'#10'                     Base : Number_Base := Default_Base);'#10,
    '      procedure Put (Item : Num; Width : Field := Default_Width;'#10'                     Base : Number_Base := Default_Base);'#10'      procedure Get (From : String; Item : out Num; Last : out Positive);'#10,
    '      procedure Put (To : out String; Item : Num; Base : Number_Base := Default_Base);'#10'   end Integer_IO;'#10#10'   generic'#10'      type Num is mod <>;'#10'   package Modular_IO is'#10,
    '      Default_Width : Field := Num''Width;'#10'      Default_Base  : Number_Base := 10;'#10'      procedure Get (File : File_Type; Item : out Num; Width : Field := 0);'#10,
    '      procedure Get (Item : out Num; Width : Field := 0);'#10'      procedure Put (File : File_Type; Item : Num; Width : Field := Default_Width;'#10'                     Base : Number_Base := Default_Base);'#10,
    '      procedure Put (Item : Num; Width : Field := Default_Width;'#10'                     Base : Number_Base := Default_Base);'#10'      procedure Get (From : String; Item : out Num; Last : out Positive);'#10,
    '      procedure Put (To : out String; Item : Num; Base : Number_Base := Default_Base);'#10'   end Modular_IO;'#10#10'   generic'#10'      type Num is digits <>;'#10'   package Float_IO is'#10,
    '      Default_Fore : Field := 2;'#10'      Default_Aft  : Field := Num''Digits - 1;'#10'      Default_Exp  : Field := 3;'#10'      procedure Get (File : File_Type; Item : out Num; Width : Field := 0);'#10,
    '      procedure Get (Item : out Num; Width : Field := 0);'#10'      procedure Put (File : File_Type; Item : Num; Fore : Field := Default_Fore;'#10,
    '                     Aft : Field := Default_Aft; Exp : Field := Default_Exp);'#10'      procedure Put (Item : Num; Fore : Field := Default_Fore;'#10,
    '                     Aft : Field := Default_Aft; Exp : Field := Default_Exp);'#10'      procedure Get (From : String; Item : out Num; Last : out Positive);'#10,
    '      procedure Put (To : out String; Item : Num;'#10'                     Aft : Field := Default_Aft; Exp : Field := Default_Exp);'#10'   end Float_IO;'#10#10'   generic'#10'      type Num is delta <>;'#10,
    '   package Fixed_IO is'#10'      Default_Fore : Field := Num''Fore;'#10'      Default_Aft  : Field := Num''Aft;'#10'      Default_Exp  : Field := 0;'#10,
    '      procedure Get (File : File_Type; Item : out Num; Width : Field := 0);'#10'      procedure Get (Item : out Num; Width : Field := 0);'#10,
    '      procedure Put (File : File_Type; Item : Num; Fore : Field := Default_Fore;'#10'                     Aft : Field := Default_Aft; Exp : Field := Default_Exp);'#10,
    '      procedure Put (Item : Num; Fore : Field := Default_Fore;'#10'                     Aft : Field := Default_Aft; Exp : Field := Default_Exp);'#10,
    '      procedure Get (From : String; Item : out Num; Last : out Positive);'#10'      procedure Put (To : out String; Item : Num;'#10,
    '                     Aft : Field := Default_Aft; Exp : Field := Default_Exp);'#10'   end Fixed_IO;'#10#10'   generic'#10'      type Num is delta <> digits <>;'#10'   package Decimal_IO is'#10,
    '      Default_Fore : Field := Num''Fore;'#10'      Default_Aft  : Field := Num''Aft;'#10'      Default_Exp  : Field := 0;'#10'      procedure Get (File : File_Type; Item : out Num; Width : Field := 0);'#10,
    '      procedure Get (Item : out Num; Width : Field := 0);'#10'      procedure Put (File : File_Type; Item : Num; Fore : Field := Default_Fore;'#10,
    '                     Aft : Field := Default_Aft; Exp : Field := Default_Exp);'#10'      procedure Put (Item : Num; Fore : Field := Default_Fore;'#10,
    '                     Aft : Field := Default_Aft; Exp : Field := Default_Exp);'#10'      procedure Get (From : String; Item : out Num; Last : out Positive);'#10,
    '      procedure Put (To : out String; Item : Num;'#10'                     Aft : Field := Default_Aft; Exp : Field := Default_Exp);'#10'   end Decimal_IO;'#10#10'   generic'#10'      type Enum is (<>);'#10,
    '   package Enumeration_IO is'#10'      Default_Width   : Field := 0;'#10'      Default_Setting : Type_Set := Upper_Case;'#10'      procedure Get (File : File_Type; Item : out Enum);'#10,
    '      procedure Get (Item : out Enum);'#10'      procedure Put (File : File_Type; Item : Enum; Width : Field := Default_Width;'#10'                     Set : Type_Set := Default_Setting);'#10,
    '      procedure Put (Item : Enum; Width : Field := Default_Width;'#10'                     Set : Type_Set := Default_Setting);'#10'      procedure Get (From : String; Item : out Enum; Last : out Positive);'#10,
    '      procedure Put (To : out String; Item : Enum; Set : Type_Set := Default_Setting);'#10'   end Enumeration_IO;'#10#10#10#10'   pragma Low_Priority (On);'#10'   procedure Put (Item : Integer);'#10,
    '   procedure Put (Item : Integer; Width : Field);'#10'   procedure Put (File : File_Type; Item : Integer);'#10'   procedure Put (Item : Boolean);'#10'   procedure Put_Line (Item : Integer);'#10,
    '   pragma Low_Priority (Off);'#10#10#10'   procedure Put_Field (File : File_Type; S : String; Width : Integer; Left : Boolean);'#10,
    '   function Get_Token (File : File_Type; Width : Integer; Kind : Integer) return String;'#10'   procedure Put_To (To : out String; S : String; Left : Boolean);'#10#10'private'#10'   type File_Rec is record'#10,
    '      Fd       : Integer := -1;'#10'      Mode     : File_Mode := In_File;'#10'      Open     : Boolean := False;'#10'      Std      : Boolean := False;'#10'      Name     : String (1 .. 128);'#10,
    '      Name_Len : Integer := 0;'#10'      Buf      : String (1 .. 512);'#10'      Len      : Integer := 0;'#10'      Pos      : Integer := 1;'#10'      Eof      : Boolean := False;'#10'      Col      : Integer := 1;'#10,
    '      Line     : Integer := 1;'#10'      Page     : Integer := 1;'#10'      Line_Len : Integer := 0;'#10'      Page_Len : Integer := 0;'#10'      Next     : Integer := 0;'#10'   end record;'#10,
    '   type File_Type is access File_Rec;'#10'end Ada.Text_IO;'#10#10'with Z_Rt;'#10'package body Ada.Text_IO is'#10#10'   LF : constant Integer := 10;'#10'   Std_In, Std_Out, Std_Err : File_Type;'#10,
    '   Cur_In, Cur_Out, Cur_Err : File_Type;'#10'   Files : array (1 .. 32) of File_Type;'#10#10#10'   procedure Check_Open (F : File_Type) is'#10'   begin'#10'      if F = null or else not F.Open then'#10,
    '         raise Status_Error with "fichier non ouvert";'#10'      end if;'#10'   end Check_Open;'#10#10'   procedure Check_Out (F : File_Type) is'#10'   begin'#10'      Check_Open (F);'#10'      if F.Mode = In_File then'#10,
    '         raise Mode_Error with "fichier ouvert en lecture";'#10'      end if;'#10'   end Check_Out;'#10#10'   procedure Check_In (F : File_Type) is'#10'   begin'#10'      Check_Open (F);'#10'      if F.Mode /= In_File then'#10,
    '         raise Mode_Error with "fichier ouvert en " & Character''Val (130) & "criture";'#10'      end if;'#10'   end Check_In;'#10#10#10#10'   procedure Flush_Buf (F : File_Type) is'#10'      R : Integer;'#10'   begin'#10,
    '      if F.Fd = 1 and F.Std then'#10'         Z_Rt.Out_Flush;'#10'      elsif F.Len > 0 and F.Mode /= In_File then'#10'         if F.Fd = 2 then Z_Rt.Out_Flush; end if;'#10,
    '         R := Z_Rt.Os_Write (F.Fd, Integer (F.Buf''Address), F.Len);'#10'         F.Len := 0;'#10'      end if;'#10'   end Flush_Buf;'#10#10'   procedure Raw_Char (F : File_Type; C : Character) is'#10'   begin'#10,
    '      if F.Fd = 1 and F.Std then'#10'         Z_Rt.Out_Char (C);'#10'      else'#10'         if F.Len >= 512 then Flush_Buf (F); end if;'#10'         F.Len := F.Len + 1;'#10'         F.Buf (F.Len) := C;'#10'      end if;'#10,
    '   end Raw_Char;'#10#10'   procedure Raw_EOL (F : File_Type) is'#10'   begin'#10'#if not LINUX then'#10'      Raw_Char (F, Character''Val (13));'#10'#end if;'#10'      Raw_Char (F, Character''Val (10));'#10,
    '      F.Line := F.Line + 1;'#10'      F.Col := 1;'#10'      if F.Page_Len > 0 and then F.Line > F.Page_Len then'#10'         Raw_Char (F, Character''Val (12));'#10'         F.Line := 1;'#10'         F.Page := F.Page + 1;'#10,
    '      end if;'#10'      if F.Fd = 2 or (F.Std and Z_Rt.Os_Is_Console (F.Fd)) then'#10'         Flush_Buf (F);'#10'      end if;'#10'   end Raw_EOL;'#10#10'   procedure Out_Char (F : File_Type; C : Character) is'#10'   begin'#10,
    '      if F.Line_Len > 0 and then F.Col > F.Line_Len then'#10'         Raw_EOL (F);'#10'      end if;'#10'      Raw_Char (F, C);'#10'      F.Col := F.Col + 1;'#10'   end Out_Char;'#10#10#10#10'   procedure Fill (F : File_Type) is'#10,
    '      N, K, St : Integer;'#10'   begin'#10'      if F.Eof then return; end if;'#10'      if F.Pos > F.Len then'#10'         F.Len := 0;'#10'         F.Pos := 1;'#10'      elsif F.Pos > 1 then'#10,
    '         K := F.Len - F.Pos + 1;'#10'         F.Buf (1 .. K) := F.Buf (F.Pos .. F.Len);'#10'         F.Len := K;'#10'         F.Pos := 1;'#10'      end if;'#10'      if F.Std then Z_Rt.Out_Flush; end if;'#10,
    '      St := F.Len + 1;'#10'      N := Z_Rt.Os_Read (F.Fd, Integer (F.Buf''Address) + F.Len, 512 - F.Len);'#10'      if N <= 0 then'#10'         F.Eof := True;'#10'         return;'#10'      end if;'#10'      K := F.Len;'#10,
    '      for I in St .. St + N - 1 loop'#10'         if F.Buf (I) = Character''Val (26) then'#10'            F.Eof := True;'#10'            exit;'#10'         elsif F.Buf (I) /= Character''Val (13) then'#10,
    '            K := K + 1;'#10'            F.Buf (K) := F.Buf (I);'#10'         end if;'#10'      end loop;'#10'      F.Len := K;'#10'   end Fill;'#10#10'   function Peek (F : File_Type) return Integer is'#10'   begin'#10,
    '      while F.Pos > F.Len and not F.Eof loop Fill (F); end loop;'#10'      if F.Pos > F.Len then return -1; end if;'#10'      return Character''Pos (F.Buf (F.Pos));'#10'   end Peek;'#10#10,
    '   function Peek2 (F : File_Type) return Integer is'#10'   begin'#10'      if Peek (F) < 0 then return -1; end if;'#10'      while F.Pos + 1 > F.Len and not F.Eof loop Fill (F); end loop;'#10,
    '      if F.Pos + 1 > F.Len then return -1; end if;'#10'      return Character''Pos (F.Buf (F.Pos + 1));'#10'   end Peek2;'#10#10'   function Next (F : File_Type) return Integer is'#10'      C : Integer := Peek (F);'#10,
    '   begin'#10'      if C >= 0 then'#10'         F.Pos := F.Pos + 1;'#10'         if C = LF then'#10'            F.Line := F.Line + 1;'#10'            F.Col := 1;'#10'         elsif C = 12 then'#10,
    '            F.Page := F.Page + 1;'#10'            F.Line := 1;'#10'            F.Col := 1;'#10'         else'#10'            F.Col := F.Col + 1;'#10'         end if;'#10'      end if;'#10'      return C;'#10'   end Next;'#10#10#10#10,
    '   function New_File (Fd : Integer; M : File_Mode; Std : Boolean) return File_Type is'#10'      F : File_Type := new File_Rec;'#10'   begin'#10'      F.Fd := Fd;'#10'      F.Mode := M;'#10'      F.Open := True;'#10,
    '      F.Std := Std;'#10'      return F;'#10'   end New_File;'#10#10'   procedure Register (F : File_Type) is'#10'   begin'#10'      for I in Files''Range loop'#10'         if Files (I) = null or else not Files (I).Open then'#10,
    '            Files (I) := F;'#10'            return;'#10'         end if;'#10'      end loop;'#10'   end Register;'#10#10'   procedure Set_Name (F : File_Type; Name : String) is'#10'      N : Integer := Name''Length;'#10'   begin'#10,
    '      if N > 128 then N := 128; end if;'#10'      F.Name (1 .. N) := Name (Name''First .. Name''First + N - 1);'#10'      F.Name_Len := N;'#10'   end Set_Name;'#10#10'   Temp_Count : Integer := 0;'#10#10,
    '   procedure Create (File : in out File_Type; Mode : File_Mode := Out_File;'#10'                     Name : String := ""; Form : String := "") is'#10'      Fd : Integer;'#10'   begin'#10,
    '      if File /= null and then File.Open then'#10'         raise Status_Error with "fichier d" & Character''Val (130) & "j" & Character''Val (133) & " ouvert";'#10'      end if;'#10'      if Name = "" then'#10,
    '         Temp_Count := Temp_Count + 1;'#10'         Create (File, Mode, "ADATMP" & Z_Rt.Int_Text (Long_Long_Integer (Temp_Count), 10) & ".TMP", Form);'#10'         return;'#10'      end if;'#10,
    '      if Mode = In_File then'#10'         Fd := Z_Rt.Os_Open (Name, 1);'#10'         if Fd >= 0 then'#10'            Z_Rt.Os_Close (Fd);'#10'            Fd := Z_Rt.Os_Open (Name, 0);'#10'         end if;'#10'      else'#10,
    '         Fd := Z_Rt.Os_Open (Name, 1);'#10'      end if;'#10'      if Fd < 0 then'#10'         raise Name_Error with Name;'#10'      end if;'#10'      File := New_File (Fd, Mode, False);'#10'      Set_Name (File, Name);'#10,
    '      Register (File);'#10'      if Mode /= In_File then'#10'         Z_Rt.Register_Flush (Integer (File.Fd''Address), Integer (File.Buf''Address), Integer (File.Len''Address));'#10'      end if;'#10'   end Create;'#10#10,
    '   procedure Open (File : in out File_Type; Mode : File_Mode;'#10'                   Name : String; Form : String := "") is'#10'      Fd : Integer;'#10'   begin'#10'      if File /= null and then File.Open then'#10,
    '         raise Status_Error with "fichier d" & Character''Val (130) & "j" & Character''Val (133) & " ouvert";'#10'      end if;'#10'      if Mode = In_File then'#10'         Fd := Z_Rt.Os_Open (Name, 0);'#10,
    '      elsif Mode = Append_File then'#10'         Fd := Z_Rt.Os_Open (Name, 2);'#10'      else'#10'         if not Z_Rt.Os_Exists (Name) then'#10'            raise Name_Error with Name;'#10'         end if;'#10,
    '         Fd := Z_Rt.Os_Open (Name, 1);'#10'      end if;'#10'      if Fd < 0 then'#10'         raise Name_Error with Name;'#10'      end if;'#10'      File := New_File (Fd, Mode, False);'#10'      Set_Name (File, Name);'#10,
    '      Register (File);'#10'      if Mode /= In_File then'#10'         Z_Rt.Register_Flush (Integer (File.Fd''Address), Integer (File.Buf''Address), Integer (File.Len''Address));'#10'      end if;'#10'   end Open;'#10#10,
    '   procedure Close (File : in out File_Type) is'#10'   begin'#10'      Check_Open (File);'#10'      if File.Mode /= In_File and then File.Col > 1 and then not File.Std then'#10'         Raw_EOL (File);'#10'      end if;'#10,
    '      Flush_Buf (File);'#10'      if not File.Std then'#10'         Z_Rt.Os_Close (File.Fd);'#10'      end if;'#10'      File.Open := False;'#10'      File := null;'#10'   end Close;'#10#10,
    '   procedure Delete (File : in out File_Type) is'#10'      N : constant String := Name (File);'#10'      Ok : Boolean;'#10'   begin'#10'      Close (File);'#10'      Ok := Z_Rt.Os_Delete (N);'#10'      if not Ok then'#10,
    '         raise Use_Error with N;'#10'      end if;'#10'   end Delete;'#10#10'   procedure Reset (File : in out File_Type; Mode : File_Mode) is'#10'      N : constant String := Name (File);'#10'   begin'#10,
    '      if File.Std then'#10'         return;'#10'      end if;'#10'      Close (File);'#10'      Open (File, Mode, N);'#10'   end Reset;'#10#10'   procedure Reset (File : in out File_Type) is'#10'   begin'#10'      Check_Open (File);'#10,
    '      Reset (File, File.Mode);'#10'   end Reset;'#10#10'   function Mode (File : File_Type) return File_Mode is'#10'   begin'#10'      Check_Open (File);'#10'      return File.Mode;'#10'   end Mode;'#10#10,
    '   function Name (File : File_Type) return String is'#10'   begin'#10'      Check_Open (File);'#10'      return File.Name (1 .. File.Name_Len);'#10'   end Name;'#10#10'   function Form (File : File_Type) return String is'#10,
    '   begin'#10'      Check_Open (File);'#10'      return "";'#10'   end Form;'#10#10'   function Is_Open (File : File_Type) return Boolean is'#10'   begin'#10'      return File /= null and then File.Open;'#10'   end Is_Open;'#10#10,
    '   procedure Set_Input (File : File_Type) is'#10'   begin'#10'      Check_In (File);'#10'      Cur_In := File;'#10'   end Set_Input;'#10#10'   procedure Set_Output (File : File_Type) is'#10'   begin'#10'      Check_Out (File);'#10,
    '      Cur_Out := File;'#10'   end Set_Output;'#10#10'   procedure Set_Error (File : File_Type) is'#10'   begin'#10'      Check_Out (File);'#10'      Cur_Err := File;'#10'   end Set_Error;'#10#10,
    '   function Standard_Input return File_Type is'#10'   begin'#10'      return Std_In;'#10'   end Standard_Input;'#10#10'   function Standard_Output return File_Type is'#10'   begin'#10'      return Std_Out;'#10,
    '   end Standard_Output;'#10#10'   function Standard_Error return File_Type is'#10'   begin'#10'      return Std_Err;'#10'   end Standard_Error;'#10#10'   function Current_Input return File_Type is'#10'   begin'#10,
    '      return Cur_In;'#10'   end Current_Input;'#10#10'   function Current_Output return File_Type is'#10'   begin'#10'      return Cur_Out;'#10'   end Current_Output;'#10#10'   function Current_Error return File_Type is'#10,
    '   begin'#10'      return Cur_Err;'#10'   end Current_Error;'#10#10'   procedure Flush (File : File_Type) is'#10'   begin'#10'      Check_Out (File);'#10'      Flush_Buf (File);'#10'   end Flush;'#10#10'   procedure Flush is'#10'   begin'#10,
    '      Flush (Cur_Out);'#10'   end Flush;'#10#10'   procedure Set_Line_Length (File : File_Type; To : Count) is'#10'   begin'#10'      Check_Out (File);'#10'      File.Line_Len := Integer (To);'#10'   end Set_Line_Length;'#10#10,
    '   procedure Set_Line_Length (To : Count) is'#10'   begin'#10'      Set_Line_Length (Cur_Out, To);'#10'   end Set_Line_Length;'#10#10'   procedure Set_Page_Length (File : File_Type; To : Count) is'#10'   begin'#10,
    '      Check_Out (File);'#10'      File.Page_Len := Integer (To);'#10'   end Set_Page_Length;'#10#10'   procedure Set_Page_Length (To : Count) is'#10'   begin'#10'      Set_Page_Length (Cur_Out, To);'#10,
    '   end Set_Page_Length;'#10#10'   function Line_Length (File : File_Type) return Count is'#10'   begin'#10'      Check_Out (File);'#10'      return Count (File.Line_Len);'#10'   end Line_Length;'#10#10,
    '   function Line_Length return Count is'#10'   begin'#10'      return Line_Length (Cur_Out);'#10'   end Line_Length;'#10#10'   function Page_Length (File : File_Type) return Count is'#10'   begin'#10'      Check_Out (File);'#10,
    '      return Count (File.Page_Len);'#10'   end Page_Length;'#10#10'   function Page_Length return Count is'#10'   begin'#10'      return Page_Length (Cur_Out);'#10'   end Page_Length;'#10#10#10#10,
    '   procedure New_Line (File : File_Type; Spacing : Positive_Count := 1) is'#10'   begin'#10'      Check_Out (File);'#10'      for I in 1 .. Spacing loop'#10'         Raw_EOL (File);'#10'      end loop;'#10'   end New_Line;'#10#10,
    '   procedure New_Line (Spacing : Positive_Count := 1) is'#10'   begin'#10'      New_Line (Cur_Out, Spacing);'#10'   end New_Line;'#10#10'   procedure Skip_Line (File : File_Type; Spacing : Positive_Count := 1) is'#10,
    '      C : Integer;'#10'   begin'#10'      Check_In (File);'#10'      for I in 1 .. Spacing loop'#10'         if Peek (File) < 0 then'#10'            raise End_Error;'#10'         end if;'#10'         loop'#10,
    '            C := Next (File);'#10'            exit when C = LF or C < 0;'#10'         end loop;'#10'      end loop;'#10'   end Skip_Line;'#10#10'   procedure Skip_Line (Spacing : Positive_Count := 1) is'#10'   begin'#10,
    '      Skip_Line (Cur_In, Spacing);'#10'   end Skip_Line;'#10#10'   function End_Of_Line (File : File_Type) return Boolean is'#10'      C : Integer;'#10'   begin'#10'      Check_In (File);'#10'      C := Peek (File);'#10,
    '      return C = LF or C < 0 or C = 12;'#10'   end End_Of_Line;'#10#10'   function End_Of_Line return Boolean is'#10'   begin'#10'      return End_Of_Line (Cur_In);'#10'   end End_Of_Line;'#10#10,
    '   procedure New_Page (File : File_Type) is'#10'   begin'#10'      Check_Out (File);'#10'      if File.Col > 1 then Raw_EOL (File); end if;'#10'      Raw_Char (File, Character''Val (12));'#10,
    '      File.Page := File.Page + 1;'#10'      File.Line := 1;'#10'      File.Col := 1;'#10'   end New_Page;'#10#10'   procedure New_Page is'#10'   begin'#10'      New_Page (Cur_Out);'#10'   end New_Page;'#10#10,
    '   procedure Skip_Page (File : File_Type) is'#10'      C : Integer;'#10'   begin'#10'      Check_In (File);'#10'      if Peek (File) < 0 then raise End_Error; end if;'#10'      loop'#10'         C := Next (File);'#10,
    '         exit when C = 12 or C < 0;'#10'      end loop;'#10'   end Skip_Page;'#10#10'   procedure Skip_Page is'#10'   begin'#10'      Skip_Page (Cur_In);'#10'   end Skip_Page;'#10#10,
    '   function End_Of_Page (File : File_Type) return Boolean is'#10'      C : Integer;'#10'   begin'#10'      Check_In (File);'#10'      C := Peek (File);'#10'      if C < 0 or C = 12 then return True; end if;'#10,
    '      return C = LF and then (Peek2 (File) = 12 or Peek2 (File) < 0);'#10'   end End_Of_Page;'#10#10'   function End_Of_Page return Boolean is'#10'   begin'#10'      return End_Of_Page (Cur_In);'#10'   end End_Of_Page;'#10#10,
    '   function End_Of_File (File : File_Type) return Boolean is'#10'      C : Integer;'#10'   begin'#10'      Check_In (File);'#10'      C := Peek (File);'#10'      if C < 0 then return True; end if;'#10,
    '      return C = LF and then Peek2 (File) < 0;'#10'   end End_Of_File;'#10#10'   function End_Of_File return Boolean is'#10'   begin'#10'      return End_Of_File (Cur_In);'#10'   end End_Of_File;'#10#10,
    '   procedure Set_Col (File : File_Type; To : Positive_Count) is'#10'      C : Integer;'#10'   begin'#10'      Check_Open (File);'#10'      if File.Mode = In_File then'#10'         while File.Col < Integer (To) loop'#10,
    '            C := Peek (File);'#10'            exit when C < 0 or C = LF;'#10'            C := Next (File);'#10'         end loop;'#10'         return;'#10'      end if;'#10,
    '      if File.Col > Integer (To) then Raw_EOL (File); end if;'#10'      while File.Col < Integer (To) loop'#10'         Raw_Char (File, '' '');'#10'         File.Col := File.Col + 1;'#10'      end loop;'#10,
    '   end Set_Col;'#10#10'   procedure Set_Col (To : Positive_Count) is'#10'   begin'#10'      Set_Col (Cur_Out, To);'#10'   end Set_Col;'#10#10'   procedure Set_Line (File : File_Type; To : Positive_Count) is'#10'   begin'#10,
    '      Check_Open (File);'#10'      if File.Mode = In_File then'#10'         while File.Line < Integer (To) and not End_Of_File (File) loop'#10'            Skip_Line (File);'#10'         end loop;'#10'         return;'#10,
    '      end if;'#10'      if File.Line > Integer (To) then New_Page (File); end if;'#10'      while File.Line < Integer (To) loop'#10'         Raw_EOL (File);'#10'      end loop;'#10'   end Set_Line;'#10#10,
    '   procedure Set_Line (To : Positive_Count) is'#10'   begin'#10'      Set_Line (Cur_Out, To);'#10'   end Set_Line;'#10#10'   function Col (File : File_Type) return Positive_Count is'#10'   begin'#10'      Check_Open (File);'#10,
    '      return Positive_Count (File.Col);'#10'   end Col;'#10#10'   function Col return Positive_Count is'#10'   begin'#10'      return Col (Cur_Out);'#10'   end Col;'#10#10,
    '   function Line (File : File_Type) return Positive_Count is'#10'   begin'#10'      Check_Open (File);'#10'      return Positive_Count (File.Line);'#10'   end Line;'#10#10'   function Line return Positive_Count is'#10,
    '   begin'#10'      return Line (Cur_Out);'#10'   end Line;'#10#10'   function Page (File : File_Type) return Positive_Count is'#10'   begin'#10'      Check_Open (File);'#10'      return Positive_Count (File.Page);'#10,
    '   end Page;'#10#10'   function Page return Positive_Count is'#10'   begin'#10'      return Page (Cur_Out);'#10'   end Page;'#10#10#10#10'   procedure Get (File : File_Type; Item : out Character) is'#10'      C : Integer;'#10'   begin'#10,
    '      Check_In (File);'#10'      loop'#10'         C := Next (File);'#10'         if C < 0 then raise End_Error; end if;'#10'         exit when C /= LF and C /= 12;'#10'      end loop;'#10'      Item := Character''Val (C);'#10,
    '   end Get;'#10#10'   procedure Get (Item : out Character) is'#10'   begin'#10'      Get (Cur_In, Item);'#10'   end Get;'#10#10'   procedure Put (File : File_Type; Item : Character) is'#10'   begin'#10'      Check_Out (File);'#10,
    '      Out_Char (File, Item);'#10'   end Put;'#10#10'   procedure Put (Item : Character) is'#10'   begin'#10'      Put (Cur_Out, Item);'#10'   end Put;'#10#10,
    '   procedure Look_Ahead (File : File_Type; Item : out Character; End_Of_Line : out Boolean) is'#10'      C : Integer;'#10'   begin'#10'      Check_In (File);'#10'      C := Peek (File);'#10,
    '      if C < 0 or C = LF or C = 12 then'#10'         End_Of_Line := True;'#10'         Item := '' '';'#10'      else'#10'         End_Of_Line := False;'#10'         Item := Character''Val (C);'#10'      end if;'#10,
    '   end Look_Ahead;'#10#10'   procedure Look_Ahead (Item : out Character; End_Of_Line : out Boolean) is'#10'   begin'#10'      Look_Ahead (Cur_In, Item, End_Of_Line);'#10'   end Look_Ahead;'#10#10,
    '   procedure Get_Immediate (File : File_Type; Item : out Character) is'#10'      C : Integer;'#10'   begin'#10'      Check_In (File);'#10'      C := Next (File);'#10'      if C < 0 then raise End_Error; end if;'#10,
    '      Item := Character''Val (C);'#10'   end Get_Immediate;'#10#10'   procedure Get_Immediate (Item : out Character) is'#10'   begin'#10'      Get_Immediate (Cur_In, Item);'#10'   end Get_Immediate;'#10#10,
    '   procedure Get_Immediate (File : File_Type; Item : out Character; Available : out Boolean) is'#10'   begin'#10'      Get_Immediate (File, Item);'#10'      Available := True;'#10'   end Get_Immediate;'#10#10,
    '   procedure Get_Immediate (Item : out Character; Available : out Boolean) is'#10'   begin'#10'      Get_Immediate (Cur_In, Item, Available);'#10'   end Get_Immediate;'#10#10,
    '   procedure Get (File : File_Type; Item : out String) is'#10'   begin'#10'      for I in Item''Range loop'#10'         Get (File, Item (I));'#10'      end loop;'#10'   end Get;'#10#10'   procedure Get (Item : out String) is'#10,
    '   begin'#10'      Get (Cur_In, Item);'#10'   end Get;'#10#10'   procedure Put (File : File_Type; Item : String) is'#10'   begin'#10'      Check_Out (File);'#10'      if File.Line_Len = 0 and File.Std and File.Fd = 1 then'#10,
    '         Z_Rt.Out_Str (Item);'#10'         File.Col := File.Col + Item''Length;'#10'         return;'#10'      end if;'#10'      for I in Item''Range loop'#10'         Out_Char (File, Item (I));'#10'      end loop;'#10,
    '   end Put;'#10#10'   procedure Put (Item : String) is'#10'   begin'#10'      Put (Cur_Out, Item);'#10'   end Put;'#10#10'   procedure Get_Line (File : File_Type; Item : out String; Last : out Natural) is'#10'      C : Integer;'#10,
    '   begin'#10'      Check_In (File);'#10'      Last := Item''First - 1;'#10'      if Peek (File) < 0 then'#10'         raise End_Error;'#10'      end if;'#10'      while Last < Item''Last loop'#10'         C := Peek (File);'#10,
    '         if C < 0 then return; end if;'#10'         if C = LF then'#10'            C := Next (File);'#10'            return;'#10'         end if;'#10'         C := Next (File);'#10'         Last := Last + 1;'#10,
    '         Item (Last) := Character''Val (C);'#10'      end loop;'#10'   end Get_Line;'#10#10'   procedure Get_Line (Item : out String; Last : out Natural) is'#10'   begin'#10'      Get_Line (Cur_In, Item, Last);'#10,
    '   end Get_Line;'#10#10'   function Get_Line (File : File_Type) return String is'#10'      Buf : String (1 .. 256);'#10'      Last : Natural;'#10'   begin'#10'      Get_Line (File, Buf, Last);'#10,
    '      if Last < Buf''Last or else Peek (File) < 0 then'#10'         return Buf (1 .. Last);'#10'      end if;'#10'      if Peek (File) = LF then'#10'         Last := Next (File);'#10'         return Buf;'#10'      end if;'#10,
    '      return Buf & Get_Line (File);'#10'   end Get_Line;'#10#10'   function Get_Line return String is'#10'   begin'#10'      return Get_Line (Cur_In);'#10'   end Get_Line;'#10#10,
    '   procedure Put_Line (File : File_Type; Item : String) is'#10'   begin'#10'      Put (File, Item);'#10'      Raw_EOL (File);'#10'   end Put_Line;'#10#10'   procedure Put_Line (Item : String) is'#10'   begin'#10,
    '      Put (Cur_Out, Item);'#10'      Raw_EOL (Cur_Out);'#10'   end Put_Line;'#10#10'   procedure Put (Item : Integer) is'#10'   begin'#10'      Put (Cur_Out, Z_Rt.Int_Text (Long_Long_Integer (Item), 10));'#10'   end Put;'#10#10,
    '   procedure Put (Item : Integer; Width : Field) is'#10'   begin'#10'      Put_Field (Cur_Out, Z_Rt.Int_Text (Long_Long_Integer (Item), 10), Width, False);'#10'   end Put;'#10#10,
    '   procedure Put (File : File_Type; Item : Integer) is'#10'   begin'#10'      Put (File, Z_Rt.Int_Text (Long_Long_Integer (Item), 10));'#10'   end Put;'#10#10'   procedure Put (Item : Boolean) is'#10'   begin'#10,
    '      if Item then Put (Cur_Out, "TRUE"); else Put (Cur_Out, "FALSE"); end if;'#10'   end Put;'#10#10'   procedure Put_Line (Item : Integer) is'#10'   begin'#10'      Put (Item);'#10'      New_Line;'#10'   end Put_Line;'#10#10#10#10,
    '   procedure Put_Field (File : File_Type; S : String; Width : Integer; Left : Boolean) is'#10'   begin'#10'      Check_Out (File);'#10'      if File.Line_Len > 0 and then File.Col > 1'#10,
    '        and then File.Col + Integer''Max (Width, S''Length) - 1 > File.Line_Len then'#10'         Raw_EOL (File);'#10'      end if;'#10'      if not Left then'#10,
    '         for I in S''Length + 1 .. Width loop Out_Char (File, '' ''); end loop;'#10'      end if;'#10'      Put (File, S);'#10'      if Left then'#10,
    '         for I in S''Length + 1 .. Width loop Out_Char (File, '' ''); end loop;'#10'      end if;'#10'   end Put_Field;'#10#10'   procedure Put_To (To : out String; S : String; Left : Boolean) is'#10'   begin'#10,
    '      if S''Length > To''Length then'#10'         raise Layout_Error;'#10'      end if;'#10'      if Left then'#10'         To := (others => '' '');'#10'         To (To''First .. To''First + S''Length - 1) := S;'#10'      else'#10,
    '         To := (others => '' '');'#10'         To (To''Last - S''Length + 1 .. To''Last) := S;'#10'      end if;'#10'   end Put_To;'#10#10'   function Is_Num_Char (C : Character; Kind : Integer) return Boolean is'#10'   begin'#10,
    '      if (C >= ''0'' and C <= ''9'') or C = ''_'' or C = ''#'' or C = ''+'' or C = ''-'' then return True; end if;'#10'      if (C >= ''A'' and C <= ''F'') or (C >= ''a'' and C <= ''f'') then return True; end if;'#10,
    '      if (C = ''E'' or C = ''e'') then return True; end if;'#10'      if Kind = 2 and C = ''.'' then return True; end if;'#10'      return False;'#10'   end Is_Num_Char;'#10#10#10,
    '   function Get_Token (File : File_Type; Width : Integer; Kind : Integer) return String is'#10'      Buf : String (1 .. 256);'#10'      L : Integer := 0;'#10'      C : Integer;'#10'   begin'#10'      Check_In (File);'#10,
    '      if Width > 0 then'#10'         while L < Width and L < 256 loop'#10'            C := Peek (File);'#10'            exit when C < 0 or C = LF;'#10'            C := Next (File);'#10'            L := L + 1;'#10,
    '            Buf (L) := Character''Val (C);'#10'         end loop;'#10'         return Buf (1 .. L);'#10'      end if;'#10'      loop'#10'         C := Peek (File);'#10'         if C < 0 then raise End_Error; end if;'#10,
    '         exit when C /= 32 and C /= 9 and C /= LF and C /= 12;'#10'         C := Next (File);'#10'      end loop;'#10'      if Kind = 3 and C = 39 then'#10'         for I in 1 .. 3 loop'#10'            C := Next (File);'#10,
    '            if C >= 0 then L := L + 1; Buf (L) := Character''Val (C); end if;'#10'         end loop;'#10'         return Buf (1 .. L);'#10'      end if;'#10'      loop'#10'         C := Peek (File);'#10,
    '         exit when C < 0 or L >= 256;'#10'         if Kind = 3 then'#10'            exit when not ((C >= 48 and C <= 57) or (C >= 65 and C <= 90) or (C >= 97 and C <= 122) or C = 95);'#10'         else'#10,
    '            exit when not Is_Num_Char (Character''Val (C), Kind);'#10'            exit when (C = 43 or C = 45) and L > 0 and then (Buf (L) /= ''E'' and Buf (L) /= ''e'');'#10'         end if;'#10,
    '         C := Next (File);'#10'         L := L + 1;'#10'         Buf (L) := Character''Val (C);'#10'      end loop;'#10'      return Buf (1 .. L);'#10'   end Get_Token;'#10#10,
    '   function Skip_Blanks (S : String) return Integer is'#10'      P : Integer := S''First;'#10'   begin'#10'      while P <= S''Last and then (S (P) = '' '' or S (P) = Character''Val (9)) loop P := P + 1; end loop;'#10,
    '      return P;'#10'   end Skip_Blanks;'#10#10'   function Based (V : Long_Long_Integer; Base : Integer) return String is'#10'   begin'#10'      if Base = 10 then'#10'         return Z_Rt.Int_Text (V, 10);'#10'      end if;'#10,
    '      if V < 0 then'#10'         return "-" & Z_Rt.Int_Text (Long_Long_Integer (Base), 10) & "#" & Z_Rt.Int_Text (-V, Base) & "#";'#10'      end if;'#10,
    '      return Z_Rt.Int_Text (Long_Long_Integer (Base), 10) & "#" & Z_Rt.Int_Text (V, Base) & "#";'#10'   end Based;'#10#10#10'   package body Integer_IO is'#10,
    '      procedure Get (File : File_Type; Item : out Num; Width : Field := 0) is'#10'         S : constant String := Get_Token (File, Width, 1);'#10'         Last : Positive;'#10'      begin'#10,
    '         Get (S, Item, Last);'#10'      end Get;'#10#10'      procedure Get (Item : out Num; Width : Field := 0) is'#10'      begin'#10'         Get (Cur_In, Item, Width);'#10'      end Get;'#10#10,
    '      procedure Put (File : File_Type; Item : Num; Width : Field := Default_Width;'#10'                     Base : Number_Base := Default_Base) is'#10'      begin'#10,
    '         Put_Field (File, Based (Long_Long_Integer (Item), Base), Width, False);'#10'      end Put;'#10#10'      procedure Put (Item : Num; Width : Field := Default_Width;'#10,
    '                     Base : Number_Base := Default_Base) is'#10'      begin'#10'         Put (Cur_Out, Item, Width, Base);'#10'      end Put;'#10#10,
    '      procedure Get (From : String; Item : out Num; Last : out Positive) is'#10'         P : Integer := Skip_Blanks (From);'#10'         V : Long_Long_Integer;'#10'         Ok : Boolean;'#10'      begin'#10,
    '         if P > From''Last then raise End_Error; end if;'#10'         Z_Rt.Parse_Int (From, P, V, Ok);'#10'         if not Ok then raise Data_Error; end if;'#10,
    '         if V < Long_Long_Integer (Num''First) or V > Long_Long_Integer (Num''Last) then'#10'            raise Data_Error;'#10'         end if;'#10'         Item := Num (V);'#10'         Last := P - 1;'#10'      end Get;'#10#10,
    '      procedure Put (To : out String; Item : Num; Base : Number_Base := Default_Base) is'#10'      begin'#10'         Put_To (To, Based (Long_Long_Integer (Item), Base), False);'#10'      end Put;'#10,
    '   end Integer_IO;'#10#10'   package body Modular_IO is'#10'      procedure Get (File : File_Type; Item : out Num; Width : Field := 0) is'#10'         S : constant String := Get_Token (File, Width, 1);'#10,
    '         Last : Positive;'#10'      begin'#10'         Get (S, Item, Last);'#10'      end Get;'#10#10'      procedure Get (Item : out Num; Width : Field := 0) is'#10'      begin'#10'         Get (Cur_In, Item, Width);'#10,
    '      end Get;'#10#10'      procedure Put (File : File_Type; Item : Num; Width : Field := Default_Width;'#10'                     Base : Number_Base := Default_Base) is'#10'      begin'#10,
    '         Put_Field (File, Based (Long_Long_Integer (Item), Base), Width, False);'#10'      end Put;'#10#10'      procedure Put (Item : Num; Width : Field := Default_Width;'#10,
    '                     Base : Number_Base := Default_Base) is'#10'      begin'#10'         Put (Cur_Out, Item, Width, Base);'#10'      end Put;'#10#10,
    '      procedure Get (From : String; Item : out Num; Last : out Positive) is'#10'         P : Integer := Skip_Blanks (From);'#10'         V : Long_Long_Integer;'#10'         Ok : Boolean;'#10'      begin'#10,
    '         if P > From''Last then raise End_Error; end if;'#10'         Z_Rt.Parse_Int (From, P, V, Ok);'#10'         if not Ok or V < 0 then raise Data_Error; end if;'#10'         Item := Num (V);'#10,
    '         Last := P - 1;'#10'      end Get;'#10#10'      procedure Put (To : out String; Item : Num; Base : Number_Base := Default_Base) is'#10'      begin'#10,
    '         Put_To (To, Based (Long_Long_Integer (Item), Base), False);'#10'      end Put;'#10'   end Modular_IO;'#10#10'   package body Float_IO is'#10,
    '      procedure Get (File : File_Type; Item : out Num; Width : Field := 0) is'#10'         S : constant String := Get_Token (File, Width, 2);'#10'         Last : Positive;'#10'      begin'#10,
    '         Get (S, Item, Last);'#10'      end Get;'#10#10'      procedure Get (Item : out Num; Width : Field := 0) is'#10'      begin'#10'         Get (Cur_In, Item, Width);'#10'      end Get;'#10#10,
    '      procedure Put (File : File_Type; Item : Num; Fore : Field := Default_Fore;'#10'                     Aft : Field := Default_Aft; Exp : Field := Default_Exp) is'#10'      begin'#10,
    '         Put_Field (File, Z_Rt.Format_Float (Long_Float (Item), Fore, Aft, Exp), 0, False);'#10'      end Put;'#10#10'      procedure Put (Item : Num; Fore : Field := Default_Fore;'#10,
    '                     Aft : Field := Default_Aft; Exp : Field := Default_Exp) is'#10'      begin'#10'         Put (Cur_Out, Item, Fore, Aft, Exp);'#10'      end Put;'#10#10,
    '      procedure Get (From : String; Item : out Num; Last : out Positive) is'#10'         P : Integer := Skip_Blanks (From);'#10'         V : Long_Float;'#10'         Ok : Boolean;'#10'      begin'#10,
    '         if P > From''Last then raise End_Error; end if;'#10'         Z_Rt.Parse_Float (From, P, V, Ok);'#10'         if not Ok then raise Data_Error; end if;'#10'         Item := Num (V);'#10'         Last := P - 1;'#10,
    '      end Get;'#10#10'      procedure Put (To : out String; Item : Num;'#10'                     Aft : Field := Default_Aft; Exp : Field := Default_Exp) is'#10'      begin'#10,
    '         Put_To (To, Z_Rt.Format_Float (Long_Float (Item), 1, Aft, Exp), False);'#10'      end Put;'#10'   end Float_IO;'#10#10'   package body Fixed_IO is'#10,
    '      procedure Get (File : File_Type; Item : out Num; Width : Field := 0) is'#10'         S : constant String := Get_Token (File, Width, 2);'#10'         Last : Positive;'#10'      begin'#10,
    '         Get (S, Item, Last);'#10'      end Get;'#10#10'      procedure Get (Item : out Num; Width : Field := 0) is'#10'      begin'#10'         Get (Cur_In, Item, Width);'#10'      end Get;'#10#10,
    '      procedure Put (File : File_Type; Item : Num; Fore : Field := Default_Fore;'#10'                     Aft : Field := Default_Aft; Exp : Field := Default_Exp) is'#10'      begin'#10,
    '         Put_Field (File, Z_Rt.Format_Float (Long_Float (Item), Fore, Aft, Exp), 0, False);'#10'      end Put;'#10#10'      procedure Put (Item : Num; Fore : Field := Default_Fore;'#10,
    '                     Aft : Field := Default_Aft; Exp : Field := Default_Exp) is'#10'      begin'#10'         Put (Cur_Out, Item, Fore, Aft, Exp);'#10'      end Put;'#10#10,
    '      procedure Get (From : String; Item : out Num; Last : out Positive) is'#10'         P : Integer := Skip_Blanks (From);'#10'         V : Long_Float;'#10'         Ok : Boolean;'#10'      begin'#10,
    '         if P > From''Last then raise End_Error; end if;'#10'         Z_Rt.Parse_Float (From, P, V, Ok);'#10'         if not Ok then raise Data_Error; end if;'#10'         Item := Num (V);'#10'         Last := P - 1;'#10,
    '      end Get;'#10#10'      procedure Put (To : out String; Item : Num;'#10'                     Aft : Field := Default_Aft; Exp : Field := Default_Exp) is'#10'      begin'#10,
    '         Put_To (To, Z_Rt.Format_Float (Long_Float (Item), 1, Aft, Exp), False);'#10'      end Put;'#10'   end Fixed_IO;'#10#10'   package body Decimal_IO is'#10,
    '      procedure Get (File : File_Type; Item : out Num; Width : Field := 0) is'#10'         S : constant String := Get_Token (File, Width, 2);'#10'         Last : Positive;'#10'      begin'#10,
    '         Get (S, Item, Last);'#10'      end Get;'#10#10'      procedure Get (Item : out Num; Width : Field := 0) is'#10'      begin'#10'         Get (Cur_In, Item, Width);'#10'      end Get;'#10#10,
    '      procedure Put (File : File_Type; Item : Num; Fore : Field := Default_Fore;'#10'                     Aft : Field := Default_Aft; Exp : Field := Default_Exp) is'#10'      begin'#10,
    '         Put_Field (File, Z_Rt.Format_Float (Long_Float (Item), Fore, Aft, Exp), 0, False);'#10'      end Put;'#10#10'      procedure Put (Item : Num; Fore : Field := Default_Fore;'#10,
    '                     Aft : Field := Default_Aft; Exp : Field := Default_Exp) is'#10'      begin'#10'         Put (Cur_Out, Item, Fore, Aft, Exp);'#10'      end Put;'#10#10,
    '      procedure Get (From : String; Item : out Num; Last : out Positive) is'#10'         P : Integer := Skip_Blanks (From);'#10'         V : Long_Float;'#10'         Ok : Boolean;'#10'      begin'#10,
    '         if P > From''Last then raise End_Error; end if;'#10'         Z_Rt.Parse_Float (From, P, V, Ok);'#10'         if not Ok then raise Data_Error; end if;'#10'         Item := Num (V);'#10'         Last := P - 1;'#10,
    '      end Get;'#10#10'      procedure Put (To : out String; Item : Num;'#10'                     Aft : Field := Default_Aft; Exp : Field := Default_Exp) is'#10'      begin'#10,
    '         Put_To (To, Z_Rt.Format_Float (Long_Float (Item), 1, Aft, Exp), False);'#10'      end Put;'#10'   end Decimal_IO;'#10#10'   package body Enumeration_IO is'#10,
    '      function Img (Item : Enum; Set : Type_Set) return String is'#10'         S : String := Enum''Image (Item);'#10'      begin'#10'         if Set = Lower_Case and then S (S''First) /= '''''' then'#10,
    '            for I in S''Range loop'#10'               if S (I) >= ''A'' and S (I) <= ''Z'' then'#10'                  S (I) := Character''Val (Character''Pos (S (I)) + 32);'#10'               end if;'#10,
    '            end loop;'#10'         end if;'#10'         return S;'#10'      end Img;'#10#10'      procedure Get (File : File_Type; Item : out Enum) is'#10'         S : constant String := Get_Token (File, 0, 3);'#10,
    '         Last : Positive;'#10'      begin'#10'         Get (S, Item, Last);'#10'      end Get;'#10#10'      procedure Get (Item : out Enum) is'#10'      begin'#10'         Get (Cur_In, Item);'#10'      end Get;'#10#10,
    '      procedure Put (File : File_Type; Item : Enum; Width : Field := Default_Width;'#10'                     Set : Type_Set := Default_Setting) is'#10'      begin'#10,
    '         Put_Field (File, Img (Item, Set), Width, True);'#10'      end Put;'#10#10'      procedure Put (Item : Enum; Width : Field := Default_Width;'#10'                     Set : Type_Set := Default_Setting) is'#10,
    '      begin'#10'         Put (Cur_Out, Item, Width, Set);'#10'      end Put;'#10#10'      procedure Get (From : String; Item : out Enum; Last : out Positive) is'#10'         P : Integer := Skip_Blanks (From);'#10,
    '         Q : Integer;'#10'      begin'#10'         if P > From''Last then raise End_Error; end if;'#10'         Q := P;'#10'         if From (P) = '''''' then'#10'            Q := P + 2;'#10'         else'#10,
    '            while Q < From''Last and then From (Q + 1) /= '' '' loop Q := Q + 1; end loop;'#10'         end if;'#10'         if Q > From''Last then raise Data_Error; end if;'#10'         begin'#10,
    '            Item := Enum''Value (From (P .. Q));'#10'         exception'#10'            when Constraint_Error => raise Data_Error;'#10'         end;'#10'         Last := Q;'#10'      end Get;'#10#10,
    '      procedure Put (To : out String; Item : Enum; Set : Type_Set := Default_Setting) is'#10'      begin'#10'         Put_To (To, Img (Item, Set), True);'#10'      end Put;'#10'   end Enumeration_IO;'#10#10'begin'#10,
    '   Std_In := New_File (0, In_File, True);'#10'   Std_Out := New_File (1, Out_File, True);'#10'   Std_Err := New_File (2, Out_File, True);'#10,
    '   Z_Rt.Register_Flush (Integer (Std_Err.Fd''Address), Integer (Std_Err.Buf''Address), Integer (Std_Err.Len''Address));'#10'   Cur_In := Std_In;'#10'   Cur_Out := Std_Out;'#10'   Cur_Err := Std_Err;'#10,
    'end Ada.Text_IO;'#10#10'with Ada.Strings.Unbounded;'#10'package Ada.Text_IO.Unbounded_IO is'#10'   procedure Put (File : File_Type; Item : Ada.Strings.Unbounded.Unbounded_String);'#10,
    '   procedure Put (Item : Ada.Strings.Unbounded.Unbounded_String);'#10'   procedure Put_Line (File : File_Type; Item : Ada.Strings.Unbounded.Unbounded_String);'#10,
    '   procedure Put_Line (Item : Ada.Strings.Unbounded.Unbounded_String);'#10'   function Get_Line (File : File_Type) return Ada.Strings.Unbounded.Unbounded_String;'#10,
    '   function Get_Line return Ada.Strings.Unbounded.Unbounded_String;'#10'   procedure Get_Line (File : File_Type; Item : out Ada.Strings.Unbounded.Unbounded_String);'#10,
    '   procedure Get_Line (Item : out Ada.Strings.Unbounded.Unbounded_String);'#10'end Ada.Text_IO.Unbounded_IO;'#10#10'package body Ada.Text_IO.Unbounded_IO is'#10'   use Ada.Strings.Unbounded;'#10,
    '   procedure Put (File : File_Type; Item : Unbounded_String) is'#10'   begin'#10'      Put (File, To_String (Item));'#10'   end Put;'#10'   procedure Put (Item : Unbounded_String) is'#10'   begin'#10,
    '      Put (Current_Output, To_String (Item));'#10'   end Put;'#10'   procedure Put_Line (File : File_Type; Item : Unbounded_String) is'#10'   begin'#10'      Put_Line (File, To_String (Item));'#10'   end Put_Line;'#10,
    '   procedure Put_Line (Item : Unbounded_String) is'#10'   begin'#10'      Put_Line (Current_Output, To_String (Item));'#10'   end Put_Line;'#10'   function Get_Line (File : File_Type) return Unbounded_String is'#10,
    '   begin'#10'      return To_Unbounded_String (Ada.Text_IO.Get_Line (File));'#10'   end Get_Line;'#10'   function Get_Line return Unbounded_String is'#10'   begin'#10,
    '      return To_Unbounded_String (Ada.Text_IO.Get_Line (Current_Input));'#10'   end Get_Line;'#10'   procedure Get_Line (File : File_Type; Item : out Unbounded_String) is'#10'   begin'#10,
    '      Item := To_Unbounded_String (Ada.Text_IO.Get_Line (File));'#10'   end Get_Line;'#10'   procedure Get_Line (Item : out Unbounded_String) is'#10'   begin'#10,
    '      Item := To_Unbounded_String (Ada.Text_IO.Get_Line (Current_Input));'#10'   end Get_Line;'#10'end Ada.Text_IO.Unbounded_IO;'#10#10'with Ada.Text_IO;'#10,
    'package Ada.Integer_Text_IO is new Ada.Text_IO.Integer_IO (Integer);'#10#10'with Ada.Text_IO;'#10'package Ada.Long_Integer_Text_IO is new Ada.Text_IO.Integer_IO (Long_Integer);'#10#10'with Ada.Text_IO;'#10,
    'package Ada.Long_Long_Integer_Text_IO is new Ada.Text_IO.Integer_IO (Long_Long_Integer);'#10#10'with Ada.Text_IO;'#10'package Ada.Float_Text_IO is new Ada.Text_IO.Float_IO (Float);'#10#10'with Ada.Text_IO;'#10,
    'package Ada.Long_Float_Text_IO is new Ada.Text_IO.Float_IO (Long_Float);'#10#10'with Ada.Text_IO;'#10'package Text_IO renames Ada.Text_IO;'#10#10'package Ada.Characters is'#10'   pragma Pure;'#10'end Ada.Characters;'#10#10,
    'package Ada.Characters.Latin_1 is'#10'   pragma Pure;'#10'   NUL : constant Character := Character''Val (0);'#10'   SOH : constant Character := Character''Val (1);'#10'   STX : constant Character := Character''Val (2);'#10,
    '   ETX : constant Character := Character''Val (3);'#10'   EOT : constant Character := Character''Val (4);'#10'   ENQ : constant Character := Character''Val (5);'#10'   ACK : constant Character := Character''Val (6);'#10,
    '   BEL : constant Character := Character''Val (7);'#10'   BS  : constant Character := Character''Val (8);'#10'   HT  : constant Character := Character''Val (9);'#10,
    '   LF  : constant Character := Character''Val (10);'#10'   VT  : constant Character := Character''Val (11);'#10'   FF  : constant Character := Character''Val (12);'#10,
    '   CR  : constant Character := Character''Val (13);'#10'   SO  : constant Character := Character''Val (14);'#10'   SI  : constant Character := Character''Val (15);'#10,
    '   DLE : constant Character := Character''Val (16);'#10'   DC1 : constant Character := Character''Val (17);'#10'   DC2 : constant Character := Character''Val (18);'#10,
    '   DC3 : constant Character := Character''Val (19);'#10'   DC4 : constant Character := Character''Val (20);'#10'   NAK : constant Character := Character''Val (21);'#10,
    '   SYN : constant Character := Character''Val (22);'#10'   ETB : constant Character := Character''Val (23);'#10'   CAN : constant Character := Character''Val (24);'#10,
    '   EM  : constant Character := Character''Val (25);'#10'   SUB : constant Character := Character''Val (26);'#10'   ESC : constant Character := Character''Val (27);'#10,
    '   FS  : constant Character := Character''Val (28);'#10'   GS  : constant Character := Character''Val (29);'#10'   RS  : constant Character := Character''Val (30);'#10,
    '   US  : constant Character := Character''Val (31);'#10'   Space                : constant Character := '' '';'#10'   Exclamation          : constant Character := ''!'';'#10,
    '   Quotation            : constant Character := ''"'';'#10'   Number_Sign          : constant Character := ''#'';'#10'   Dollar_Sign          : constant Character := ''$'';'#10,
    '   Percent_Sign         : constant Character := ''%'';'#10'   Ampersand            : constant Character := ''&'';'#10'   Apostrophe           : constant Character := '''''';'#10,
    '   Left_Parenthesis     : constant Character := ''('';'#10'   Right_Parenthesis    : constant Character := '')'';'#10'   Asterisk             : constant Character := ''*'';'#10,
    '   Plus_Sign            : constant Character := ''+'';'#10'   Comma                : constant Character := '','';'#10'   Hyphen               : constant Character := ''-'';'#10,
    '   Minus_Sign           : constant Character := ''-'';'#10'   Full_Stop            : constant Character := ''.'';'#10'   Solidus              : constant Character := ''/'';'#10,
    '   Colon                : constant Character := '':'';'#10'   Semicolon            : constant Character := '';'';'#10'   Less_Than_Sign       : constant Character := ''<'';'#10,
    '   Equals_Sign          : constant Character := ''='';'#10'   Greater_Than_Sign    : constant Character := ''>'';'#10'   Question             : constant Character := ''?'';'#10,
    '   Commercial_At        : constant Character := ''@'';'#10'   Left_Square_Bracket  : constant Character := ''['';'#10'   Reverse_Solidus      : constant Character := ''\'';'#10,
    '   Right_Square_Bracket : constant Character := '']'';'#10'   Circumflex           : constant Character := ''^'';'#10'   Low_Line             : constant Character := ''_'';'#10,
    '   Grave                : constant Character := ''`'';'#10'   Left_Curly_Bracket   : constant Character := ''{'';'#10'   Vertical_Line        : constant Character := ''|'';'#10,
    '   Right_Curly_Bracket  : constant Character := ''}'';'#10'   Tilde                : constant Character := ''~'';'#10'   DEL                  : constant Character := Character''Val (127);'#10,
    '   UC_A : constant Character := ''A''; UC_B : constant Character := ''B'';'#10'   UC_C : constant Character := ''C''; UC_D : constant Character := ''D'';'#10,
    '   UC_E : constant Character := ''E''; UC_F : constant Character := ''F'';'#10'   UC_G : constant Character := ''G''; UC_H : constant Character := ''H'';'#10,
    '   UC_I : constant Character := ''I''; UC_J : constant Character := ''J'';'#10'   UC_K : constant Character := ''K''; UC_L : constant Character := ''L'';'#10,
    '   UC_M : constant Character := ''M''; UC_N : constant Character := ''N'';'#10'   UC_O : constant Character := ''O''; UC_P : constant Character := ''P'';'#10,
    '   UC_Q : constant Character := ''Q''; UC_R : constant Character := ''R'';'#10'   UC_S : constant Character := ''S''; UC_T : constant Character := ''T'';'#10,
    '   UC_U : constant Character := ''U''; UC_V : constant Character := ''V'';'#10'   UC_W : constant Character := ''W''; UC_X : constant Character := ''X'';'#10,
    '   UC_Y : constant Character := ''Y''; UC_Z : constant Character := ''Z'';'#10'   LC_A : constant Character := ''a''; LC_B : constant Character := ''b'';'#10,
    '   LC_C : constant Character := ''c''; LC_D : constant Character := ''d'';'#10'   LC_E : constant Character := ''e''; LC_F : constant Character := ''f'';'#10,
    '   LC_G : constant Character := ''g''; LC_H : constant Character := ''h'';'#10'   LC_I : constant Character := ''i''; LC_J : constant Character := ''j'';'#10,
    '   LC_K : constant Character := ''k''; LC_L : constant Character := ''l'';'#10'   LC_M : constant Character := ''m''; LC_N : constant Character := ''n'';'#10,
    '   LC_O : constant Character := ''o''; LC_P : constant Character := ''p'';'#10'   LC_Q : constant Character := ''q''; LC_R : constant Character := ''r'';'#10,
    '   LC_S : constant Character := ''s''; LC_T : constant Character := ''t'';'#10'   LC_U : constant Character := ''u''; LC_V : constant Character := ''v'';'#10,
    '   LC_W : constant Character := ''w''; LC_X : constant Character := ''x'';'#10'   LC_Y : constant Character := ''y''; LC_Z : constant Character := ''z'';'#10'   NBSP : constant Character := Character''Val (160);'#10,
    '   No_Break_Space : constant Character := Character''Val (160);'#10'   Inverted_Exclamation : constant Character := Character''Val (161);'#10'   Cent_Sign : constant Character := Character''Val (162);'#10,
    '   Pound_Sign : constant Character := Character''Val (163);'#10'   Copyright_Sign : constant Character := Character''Val (169);'#10'   Degree_Sign : constant Character := Character''Val (176);'#10,
    '   Micro_Sign : constant Character := Character''Val (181);'#10'   Inverted_Question : constant Character := Character''Val (191);'#10'   UC_A_Grave : constant Character := Character''Val (192);'#10,
    '   UC_C_Cedilla : constant Character := Character''Val (199);'#10'   UC_E_Acute : constant Character := Character''Val (201);'#10'   LC_A_Grave : constant Character := Character''Val (224);'#10,
    '   LC_C_Cedilla : constant Character := Character''Val (231);'#10'   LC_E_Grave : constant Character := Character''Val (232);'#10'   LC_E_Acute : constant Character := Character''Val (233);'#10,
    '   LC_E_Circumflex : constant Character := Character''Val (234);'#10'end Ada.Characters.Latin_1;'#10#10'package Ada.Characters.Handling is'#10'   function Is_Control (Item : Character) return Boolean;'#10,
    '   function Is_Graphic (Item : Character) return Boolean;'#10'   function Is_Letter (Item : Character) return Boolean;'#10'   function Is_Lower (Item : Character) return Boolean;'#10,
    '   function Is_Upper (Item : Character) return Boolean;'#10'   function Is_Basic (Item : Character) return Boolean;'#10'   function Is_Digit (Item : Character) return Boolean;'#10,
    '   function Is_Decimal_Digit (Item : Character) return Boolean;'#10'   function Is_Hexadecimal_Digit (Item : Character) return Boolean;'#10'   function Is_Alphanumeric (Item : Character) return Boolean;'#10,
    '   function Is_Special (Item : Character) return Boolean;'#10'   function Is_Space (Item : Character) return Boolean;'#10'   function Is_Line_Terminator (Item : Character) return Boolean;'#10,
    '   function Is_Punctuation_Connector (Item : Character) return Boolean;'#10'   function Is_ISO_646 (Item : Character) return Boolean;'#10'   function To_Lower (Item : Character) return Character;'#10,
    '   function To_Upper (Item : Character) return Character;'#10'   function To_Basic (Item : Character) return Character;'#10'   function To_Lower (Item : String) return String;'#10,
    '   function To_Upper (Item : String) return String;'#10'   function To_Basic (Item : String) return String;'#10'   function Is_ISO_646 (Item : String) return Boolean;'#10,
    '   function To_ISO_646 (Item : Character; Substitute : Character := '' '') return Character;'#10'end Ada.Characters.Handling;'#10#10'package body Ada.Characters.Handling is'#10,
    '   function Is_Control (Item : Character) return Boolean is'#10'   begin'#10'      return Character''Pos (Item) < 32 or (Character''Pos (Item) >= 127 and Character''Pos (Item) < 160);'#10'   end Is_Control;'#10,
    '   function Is_Graphic (Item : Character) return Boolean is'#10'   begin'#10'      return not Is_Control (Item);'#10'   end Is_Graphic;'#10'   function Is_Lower (Item : Character) return Boolean is'#10'   begin'#10,
    '      return (Item >= ''a'' and Item <= ''z'') or (Character''Pos (Item) >= 223 and Character''Pos (Item) /= 247);'#10'   end Is_Lower;'#10'   function Is_Upper (Item : Character) return Boolean is'#10'   begin'#10,
    '      return (Item >= ''A'' and Item <= ''Z'')'#10'        or (Character''Pos (Item) >= 192 and Character''Pos (Item) <= 222 and Character''Pos (Item) /= 215);'#10'   end Is_Upper;'#10,
    '   function Is_Letter (Item : Character) return Boolean is'#10'   begin'#10'      return Is_Lower (Item) or Is_Upper (Item);'#10'   end Is_Letter;'#10'   function Is_Basic (Item : Character) return Boolean is'#10,
    '   begin'#10'      return (Item >= ''a'' and Item <= ''z'') or (Item >= ''A'' and Item <= ''Z'');'#10'   end Is_Basic;'#10'   function Is_Digit (Item : Character) return Boolean is'#10'   begin'#10,
    '      return Item >= ''0'' and Item <= ''9'';'#10'   end Is_Digit;'#10'   function Is_Decimal_Digit (Item : Character) return Boolean is'#10'   begin'#10'      return Is_Digit (Item);'#10'   end Is_Decimal_Digit;'#10,
    '   function Is_Hexadecimal_Digit (Item : Character) return Boolean is'#10'   begin'#10'      return Is_Digit (Item) or (Item >= ''A'' and Item <= ''F'') or (Item >= ''a'' and Item <= ''f'');'#10,
    '   end Is_Hexadecimal_Digit;'#10'   function Is_Alphanumeric (Item : Character) return Boolean is'#10'   begin'#10'      return Is_Letter (Item) or Is_Digit (Item);'#10'   end Is_Alphanumeric;'#10,
    '   function Is_Special (Item : Character) return Boolean is'#10'   begin'#10'      return Is_Graphic (Item) and not Is_Alphanumeric (Item);'#10'   end Is_Special;'#10,
    '   function Is_Space (Item : Character) return Boolean is'#10'   begin'#10'      return Item = '' '' or Character''Pos (Item) = 160;'#10'   end Is_Space;'#10,
    '   function Is_Line_Terminator (Item : Character) return Boolean is'#10'   begin'#10'      return Character''Pos (Item) >= 10 and Character''Pos (Item) <= 13;'#10'   end Is_Line_Terminator;'#10,
    '   function Is_Punctuation_Connector (Item : Character) return Boolean is'#10'   begin'#10'      return Item = ''_'';'#10'   end Is_Punctuation_Connector;'#10,
    '   function Is_ISO_646 (Item : Character) return Boolean is'#10'   begin'#10'      return Character''Pos (Item) < 128;'#10'   end Is_ISO_646;'#10'   function To_Lower (Item : Character) return Character is'#10'   begin'#10,
    '      if Is_Upper (Item) then return Character''Val (Character''Pos (Item) + 32); end if;'#10'      return Item;'#10'   end To_Lower;'#10'   function To_Upper (Item : Character) return Character is'#10'   begin'#10,
    '      if (Item >= ''a'' and Item <= ''z'') or (Character''Pos (Item) >= 224 and Character''Pos (Item) <= 254 and Character''Pos (Item) /= 247) then'#10'         return Character''Val (Character''Pos (Item) - 32);'#10,
    '      end if;'#10'      return Item;'#10'   end To_Upper;'#10'   function To_Basic (Item : Character) return Character is'#10'      P : constant Integer := Character''Pos (Item);'#10'   begin'#10,
    '      if P >= 192 and P <= 197 then return ''A''; end if;'#10'      if P = 199 then return ''C''; end if;'#10'      if P >= 200 and P <= 203 then return ''E''; end if;'#10,
    '      if P >= 204 and P <= 207 then return ''I''; end if;'#10'      if P >= 210 and P <= 214 then return ''O''; end if;'#10'      if P >= 217 and P <= 220 then return ''U''; end if;'#10,
    '      if P >= 224 and P <= 229 then return ''a''; end if;'#10'      if P = 231 then return ''c''; end if;'#10'      if P >= 232 and P <= 235 then return ''e''; end if;'#10,
    '      if P >= 236 and P <= 239 then return ''i''; end if;'#10'      if P >= 242 and P <= 246 then return ''o''; end if;'#10'      if P >= 249 and P <= 252 then return ''u''; end if;'#10'      return Item;'#10,
    '   end To_Basic;'#10'   function To_Lower (Item : String) return String is'#10'      R : String (Item''Range);'#10'   begin'#10'      for I in Item''Range loop R (I) := To_Lower (Item (I)); end loop;'#10'      return R;'#10,
    '   end To_Lower;'#10'   function To_Upper (Item : String) return String is'#10'      R : String (Item''Range);'#10'   begin'#10'      for I in Item''Range loop R (I) := To_Upper (Item (I)); end loop;'#10'      return R;'#10,
    '   end To_Upper;'#10'   function To_Basic (Item : String) return String is'#10'      R : String (Item''Range);'#10'   begin'#10'      for I in Item''Range loop R (I) := To_Basic (Item (I)); end loop;'#10'      return R;'#10,
    '   end To_Basic;'#10'   function Is_ISO_646 (Item : String) return Boolean is'#10'   begin'#10'      for I in Item''Range loop'#10'         if not Is_ISO_646 (Item (I)) then return False; end if;'#10'      end loop;'#10,
    '      return True;'#10'   end Is_ISO_646;'#10'   function To_ISO_646 (Item : Character; Substitute : Character := '' '') return Character is'#10'   begin'#10'      if Is_ISO_646 (Item) then return Item; end if;'#10,
    '      return Substitute;'#10'   end To_ISO_646;'#10'end Ada.Characters.Handling;'#10#10'package Ada.Strings is'#10'   pragma Pure;'#10'   Space : constant Character := '' '';'#10'   type Alignment is (Left, Right, Center);'#10,
    '   type Truncation is (Left, Right, Error);'#10'   type Membership is (Inside, Outside);'#10'   type Direction is (Forward, Backward);'#10'   type Trim_End is (Left, Right, Both);'#10,
    '   Length_Error, Pattern_Error, Index_Error, Translation_Error : exception;'#10#10#10#10#10'   pragma Low_Priority (On);'#10'   function Length (Source : String) return Natural;'#10,
    '   function Index (Source : String; Pattern : String) return Natural;'#10'   function Count (Source : String; Pattern : String) return Natural;'#10,
    '   function Head (Source : String; Count : Natural) return String;'#10'   function Tail (Source : String; Count : Natural) return String;'#10'   function Trim (Source : String; Side : Integer) return String;'#10,
    '   pragma Low_Priority (Off);'#10'end Ada.Strings;'#10#10'package body Ada.Strings is'#10#10'   function Length (Source : String) return Natural is'#10'   begin'#10'      return Source''Length;'#10'   end Length;'#10#10,
    '   function Index (Source : String; Pattern : String) return Natural is'#10'   begin'#10'      if Pattern''Length = 0 then raise Pattern_Error; end if;'#10,
    '      for I in Source''First .. Source''Last - Pattern''Length + 1 loop'#10'         if Source (I .. I + Pattern''Length - 1) = Pattern then'#10'            return I;'#10'         end if;'#10'      end loop;'#10,
    '      return 0;'#10'   end Index;'#10#10'   function Count (Source : String; Pattern : String) return Natural is'#10'      N : Natural := 0;'#10'      I : Integer := Source''First;'#10'   begin'#10,
    '      if Pattern''Length = 0 then raise Pattern_Error; end if;'#10'      while I <= Source''Last - Pattern''Length + 1 loop'#10'         if Source (I .. I + Pattern''Length - 1) = Pattern then'#10,
    '            N := N + 1;'#10'            I := I + Pattern''Length;'#10'         else'#10'            I := I + 1;'#10'         end if;'#10'      end loop;'#10'      return N;'#10'   end Count;'#10#10,
    '   function Head (Source : String; Count : Natural) return String is'#10'      R : String (1 .. Count) := (others => '' '');'#10'   begin'#10'      for I in 1 .. Count loop'#10'         if I <= Source''Length then'#10,
    '            R (I) := Source (Source''First + I - 1);'#10'         end if;'#10'      end loop;'#10'      return R;'#10'   end Head;'#10#10'   function Tail (Source : String; Count : Natural) return String is'#10,
    '      R : String (1 .. Count) := (others => '' '');'#10'      D : constant Integer := Count - Source''Length;'#10'   begin'#10'      for I in 1 .. Count loop'#10'         if I > D then'#10,
    '            R (I) := Source (Source''First + I - D - 1);'#10'         end if;'#10'      end loop;'#10'      return R;'#10'   end Tail;'#10#10'   function Trim (Source : String; Side : Integer) return String is'#10,
    '      F : Integer := Source''First;'#10'      L : Integer := Source''Last;'#10'   begin'#10'      if Side /= 1 then'#10'         while F <= L and then Source (F) = '' '' loop F := F + 1; end loop;'#10'      end if;'#10,
    '      if Side /= 0 then'#10'         while L >= F and then Source (L) = '' '' loop L := L - 1; end loop;'#10'      end if;'#10'      return Source (F .. L);'#10'   end Trim;'#10#10'end Ada.Strings;'#10#10,
    'package Ada.Strings.Maps is'#10'   type Character_Set is array (Character) of Boolean;'#10'   pragma Pack (Character_Set);'#10'   Null_Set : constant Character_Set := (others => False);'#10,
    '   type Character_Range is record'#10'      Low  : Character;'#10'      High : Character;'#10'   end record;'#10'   type Character_Ranges is array (Positive range <>) of Character_Range;'#10,
    '   function To_Set (Ranges : Character_Ranges) return Character_Set;'#10'   function To_Set (Span : Character_Range) return Character_Set;'#10'   function To_Set (Sequence : String) return Character_Set;'#10,
    '   function To_Set (Singleton : Character) return Character_Set;'#10'   function "not" (Right : Character_Set) return Character_Set;'#10'   function "and" (Left, Right : Character_Set) return Character_Set;'#10,
    '   function "or" (Left, Right : Character_Set) return Character_Set;'#10'   function "xor" (Left, Right : Character_Set) return Character_Set;'#10,
    '   function "-" (Left, Right : Character_Set) return Character_Set;'#10'   function Is_In (Element : Character; Set : Character_Set) return Boolean;'#10#10'   pragma Low_Priority (On);'#10,
    '   function Is_In (Element : Character; Set : String) return Boolean;'#10'   pragma Low_Priority (Off);'#10'   function Is_Subset (Elements : Character_Set; Set : Character_Set) return Boolean;'#10,
    '   function To_Sequence (Set : Character_Set) return String;'#10'   type Character_Mapping is array (Character) of Character;'#10,
    '   function Value (Map : Character_Mapping; Element : Character) return Character;'#10'   function Identity return Character_Mapping;'#10'   function To_Mapping (From, To : String) return Character_Mapping;'#10,
    '   function To_Domain (Map : Character_Mapping) return String;'#10'   function To_Range (Map : Character_Mapping) return String;'#10,
    '   type Character_Mapping_Function is access function (From : Character) return Character;'#10'end Ada.Strings.Maps;'#10#10'package body Ada.Strings.Maps is'#10,
    '   function To_Set (Ranges : Character_Ranges) return Character_Set is'#10'      R : Character_Set := Null_Set;'#10'   begin'#10'      for I in Ranges''Range loop'#10,
    '         for C in Ranges (I).Low .. Ranges (I).High loop R (C) := True; end loop;'#10'      end loop;'#10'      return R;'#10'   end To_Set;'#10'   function To_Set (Span : Character_Range) return Character_Set is'#10,
    '      R : Character_Set := Null_Set;'#10'   begin'#10'      for C in Span.Low .. Span.High loop R (C) := True; end loop;'#10'      return R;'#10'   end To_Set;'#10,
    '   function To_Set (Sequence : String) return Character_Set is'#10'      R : Character_Set := Null_Set;'#10'   begin'#10'      for I in Sequence''Range loop R (Sequence (I)) := True; end loop;'#10'      return R;'#10,
    '   end To_Set;'#10'   function To_Set (Singleton : Character) return Character_Set is'#10'      R : Character_Set := Null_Set;'#10'   begin'#10'      R (Singleton) := True;'#10'      return R;'#10'   end To_Set;'#10,
    '   function "not" (Right : Character_Set) return Character_Set is'#10'      R : Character_Set;'#10'   begin'#10'      for C in Character loop R (C) := not Right (C); end loop;'#10'      return R;'#10'   end "not";'#10,
    '   function "and" (Left, Right : Character_Set) return Character_Set is'#10'      R : Character_Set;'#10'   begin'#10'      for C in Character loop R (C) := Left (C) and Right (C); end loop;'#10'      return R;'#10,
    '   end "and";'#10'   function "or" (Left, Right : Character_Set) return Character_Set is'#10'      R : Character_Set;'#10'   begin'#10'      for C in Character loop R (C) := Left (C) or Right (C); end loop;'#10,
    '      return R;'#10'   end "or";'#10'   function "xor" (Left, Right : Character_Set) return Character_Set is'#10'      R : Character_Set;'#10'   begin'#10,
    '      for C in Character loop R (C) := Left (C) xor Right (C); end loop;'#10'      return R;'#10'   end "xor";'#10'   function "-" (Left, Right : Character_Set) return Character_Set is'#10'      R : Character_Set;'#10,
    '   begin'#10'      for C in Character loop R (C) := Left (C) and not Right (C); end loop;'#10'      return R;'#10'   end "-";'#10'   function Is_In (Element : Character; Set : Character_Set) return Boolean is'#10,
    '   begin'#10'      return Set (Element);'#10'   end Is_In;'#10'   function Is_Subset (Elements : Character_Set; Set : Character_Set) return Boolean is'#10'   begin'#10'      for C in Character loop'#10,
    '         if Elements (C) and not Set (C) then return False; end if;'#10'      end loop;'#10'      return True;'#10'   end Is_Subset;'#10'   function To_Sequence (Set : Character_Set) return String is'#10,
    '      R : String (1 .. 256);'#10'      N : Natural := 0;'#10'   begin'#10'      for C in Character loop'#10'         if Set (C) then N := N + 1; R (N) := C; end if;'#10'      end loop;'#10'      return R (1 .. N);'#10,
    '   end To_Sequence;'#10'   function Value (Map : Character_Mapping; Element : Character) return Character is'#10'   begin'#10'      return Map (Element);'#10'   end Value;'#10,
    '   function Identity return Character_Mapping is'#10'      R : Character_Mapping;'#10'   begin'#10'      for C in Character loop R (C) := C; end loop;'#10'      return R;'#10'   end Identity;'#10,
    '   function To_Mapping (From, To : String) return Character_Mapping is'#10'      R : Character_Mapping := Identity;'#10'   begin'#10'      if From''Length /= To''Length then raise Translation_Error; end if;'#10,
    '      for I in 0 .. From''Length - 1 loop'#10'         R (From (From''First + I)) := To (To''First + I);'#10'      end loop;'#10'      return R;'#10'   end To_Mapping;'#10,
    '   function To_Domain (Map : Character_Mapping) return String is'#10'      R : String (1 .. 256);'#10'      N : Natural := 0;'#10'   begin'#10'      for C in Character loop'#10,
    '         if Map (C) /= C then N := N + 1; R (N) := C; end if;'#10'      end loop;'#10'      return R (1 .. N);'#10'   end To_Domain;'#10'   function To_Range (Map : Character_Mapping) return String is'#10,
    '      R : String (1 .. 256);'#10'      N : Natural := 0;'#10'   begin'#10'      for C in Character loop'#10'         if Map (C) /= C then N := N + 1; R (N) := Map (C); end if;'#10'      end loop;'#10,
    '      return R (1 .. N);'#10'   end To_Range;'#10'   function Is_In (Element : Character; Set : String) return Boolean is'#10'   begin'#10'      for I in Set''Range loop'#10,
    '         if Set (I) = Element then return True; end if;'#10'      end loop;'#10'      return False;'#10'   end Is_In;'#10#10'end Ada.Strings.Maps;'#10#10'with Ada.Strings.Maps;'#10'package Ada.Strings.Maps.Constants is'#10,
    '   Control_Set           : constant Character_Set := To_Set (Character_Range''(Character''Val (0), Character''Val (31)));'#10,
    '   Graphic_Set           : constant Character_Set := To_Set (Character_Range''('' '', Character''Val (126)));'#10,
    '   Letter_Set            : constant Character_Set := To_Set ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz");'#10,
    '   Lower_Set             : constant Character_Set := To_Set ("abcdefghijklmnopqrstuvwxyz");'#10'   Upper_Set             : constant Character_Set := To_Set ("ABCDEFGHIJKLMNOPQRSTUVWXYZ");'#10,
    '   Basic_Set             : constant Character_Set := Letter_Set;'#10'   Decimal_Digit_Set     : constant Character_Set := To_Set ("0123456789");'#10,
    '   Hexadecimal_Digit_Set : constant Character_Set := To_Set ("0123456789ABCDEFabcdef");'#10,
    '   Alphanumeric_Set      : constant Character_Set := To_Set ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789");'#10,
    '   Special_Set           : constant Character_Set := Graphic_Set - Alphanumeric_Set;'#10,
    '   ISO_646_Set           : constant Character_Set := To_Set (Character_Range''(Character''Val (0), Character''Val (127)));'#10,
    '   Lower_Case_Map        : constant Character_Mapping := To_Mapping ("ABCDEFGHIJKLMNOPQRSTUVWXYZ", "abcdefghijklmnopqrstuvwxyz");'#10,
    '   Upper_Case_Map        : constant Character_Mapping := To_Mapping ("abcdefghijklmnopqrstuvwxyz", "ABCDEFGHIJKLMNOPQRSTUVWXYZ");'#10'   Basic_Map             : constant Character_Mapping := Identity;'#10,
    'end Ada.Strings.Maps.Constants;'#10#10'with Ada.Strings.Maps;'#10'package Ada.Strings.Fixed is'#10'   function Index (Source : String; Pattern : String; Going : Direction := Forward) return Natural;'#10,
    '   function Index (Source : String; Pattern : String; Going : Direction; Mapping : Maps.Character_Mapping) return Natural;'#10,
    '   function Index (Source : String; Pattern : String; From : Positive; Going : Direction := Forward) return Natural;'#10,
    '   function Index (Source : String; Set : Maps.Character_Set; Test : Membership := Inside;'#10'                   Going : Direction := Forward) return Natural;'#10,
    '   function Index (Source : String; Set : Maps.Character_Set; From : Positive; Test : Membership := Inside;'#10'                   Going : Direction := Forward) return Natural;'#10,
    '   function Index_Non_Blank (Source : String; Going : Direction := Forward) return Natural;'#10'   function Count (Source : String; Pattern : String) return Natural;'#10,
    '   function Count (Source : String; Set : Maps.Character_Set) return Natural;'#10'   procedure Find_Token (Source : String; Set : Maps.Character_Set; Test : Membership;'#10,
    '                         First : out Positive; Last : out Natural);'#10'   function Translate (Source : String; Mapping : Maps.Character_Mapping) return String;'#10,
    '   procedure Translate (Source : in out String; Mapping : Maps.Character_Mapping);'#10'   function Replace_Slice (Source : String; Low : Positive; High : Natural; By : String) return String;'#10,
    '   procedure Replace_Slice (Source : in out String; Low : Positive; High : Natural; By : String;'#10,
    '                            Drop : Truncation := Error; Justify : Alignment := Left; Pad : Character := Space);'#10,
    '   function Insert (Source : String; Before : Positive; New_Item : String) return String;'#10,
    '   procedure Insert (Source : in out String; Before : Positive; New_Item : String; Drop : Truncation := Error);'#10,
    '   function Overwrite (Source : String; Position : Positive; New_Item : String) return String;'#10,
    '   procedure Overwrite (Source : in out String; Position : Positive; New_Item : String; Drop : Truncation := Right);'#10,
    '   function Delete (Source : String; From : Positive; Through : Natural) return String;'#10'   procedure Delete (Source : in out String; From : Positive; Through : Natural;'#10,
    '                     Justify : Alignment := Left; Pad : Character := Space);'#10'   function Trim (Source : String; Side : Trim_End) return String;'#10,
    '   procedure Trim (Source : in out String; Side : Trim_End; Justify : Alignment := Left; Pad : Character := Space);'#10,
    '   function Trim (Source : String; Left : Maps.Character_Set; Right : Maps.Character_Set) return String;'#10'   function Head (Source : String; Count : Natural; Pad : Character := Space) return String;'#10,
    '   procedure Head (Source : in out String; Count : Natural; Justify : Alignment := Left; Pad : Character := Space);'#10,
    '   function Tail (Source : String; Count : Natural; Pad : Character := Space) return String;'#10,
    '   procedure Tail (Source : in out String; Count : Natural; Justify : Alignment := Left; Pad : Character := Space);'#10'   function "*" (Left : Natural; Right : Character) return String;'#10,
    '   function "*" (Left : Natural; Right : String) return String;'#10'   procedure Move (Source : String; Target : out String; Drop : Truncation := Error;'#10,
    '                   Justify : Alignment := Left; Pad : Character := Space);'#10'end Ada.Strings.Fixed;'#10#10'package body Ada.Strings.Fixed is'#10'   use Ada.Strings.Maps;'#10#10,
    '   function Index (Source : String; Pattern : String; Going : Direction := Forward) return Natural is'#10'   begin'#10'      if Pattern''Length = 0 then raise Pattern_Error; end if;'#10,
    '      if Going = Forward then'#10'         for I in Source''First .. Source''Last - Pattern''Length + 1 loop'#10'            if Source (I .. I + Pattern''Length - 1) = Pattern then return I; end if;'#10,
    '         end loop;'#10'      else'#10'         for I in reverse Source''First .. Source''Last - Pattern''Length + 1 loop'#10'            if Source (I .. I + Pattern''Length - 1) = Pattern then return I; end if;'#10,
    '         end loop;'#10'      end if;'#10'      return 0;'#10'   end Index;'#10#10'   function Index (Source : String; Pattern : String; Going : Direction; Mapping : Maps.Character_Mapping) return Natural is'#10'   begin'#10,
    '      return Index (Translate (Source, Mapping), Pattern, Going) ;'#10'   end Index;'#10#10,
    '   function Index (Source : String; Pattern : String; From : Positive; Going : Direction := Forward) return Natural is'#10'   begin'#10'      if Going = Forward then'#10,
    '         return Index (Source (From .. Source''Last), Pattern, Forward);'#10'      end if;'#10'      return Index (Source (Source''First .. From), Pattern, Backward);'#10'   end Index;'#10#10,
    '   function Index (Source : String; Set : Maps.Character_Set; Test : Membership := Inside;'#10'                   Going : Direction := Forward) return Natural is'#10'   begin'#10'      if Going = Forward then'#10,
    '         for I in Source''Range loop'#10'            if Is_In (Source (I), Set) = (Test = Inside) then return I; end if;'#10'         end loop;'#10'      else'#10'         for I in reverse Source''Range loop'#10,
    '            if Is_In (Source (I), Set) = (Test = Inside) then return I; end if;'#10'         end loop;'#10'      end if;'#10'      return 0;'#10'   end Index;'#10#10,
    '   function Index (Source : String; Set : Maps.Character_Set; From : Positive; Test : Membership := Inside;'#10'                   Going : Direction := Forward) return Natural is'#10'   begin'#10,
    '      if Going = Forward then'#10'         return Index (Source (From .. Source''Last), Set, Test, Forward);'#10'      end if;'#10'      return Index (Source (Source''First .. From), Set, Test, Backward);'#10,
    '   end Index;'#10#10'   function Index_Non_Blank (Source : String; Going : Direction := Forward) return Natural is'#10'   begin'#10'      if Going = Forward then'#10'         for I in Source''Range loop'#10,
    '            if Source (I) /= '' '' then return I; end if;'#10'         end loop;'#10'      else'#10'         for I in reverse Source''Range loop'#10'            if Source (I) /= '' '' then return I; end if;'#10,
    '         end loop;'#10'      end if;'#10'      return 0;'#10'   end Index_Non_Blank;'#10#10'   function Count (Source : String; Pattern : String) return Natural is'#10'      N : Natural := 0;'#10,
    '      I : Integer := Source''First;'#10'   begin'#10'      if Pattern''Length = 0 then raise Pattern_Error; end if;'#10'      while I <= Source''Last - Pattern''Length + 1 loop'#10,
    '         if Source (I .. I + Pattern''Length - 1) = Pattern then'#10'            N := N + 1;'#10'            I := I + Pattern''Length;'#10'         else'#10'            I := I + 1;'#10'         end if;'#10'      end loop;'#10,
    '      return N;'#10'   end Count;'#10#10'   function Count (Source : String; Set : Maps.Character_Set) return Natural is'#10'      N : Natural := 0;'#10'   begin'#10'      for I in Source''Range loop'#10,
    '         if Is_In (Source (I), Set) then N := N + 1; end if;'#10'      end loop;'#10'      return N;'#10'   end Count;'#10#10'   procedure Find_Token (Source : String; Set : Maps.Character_Set; Test : Membership;'#10,
    '                         First : out Positive; Last : out Natural) is'#10'   begin'#10'      for I in Source''Range loop'#10'         if Is_In (Source (I), Set) = (Test = Inside) then'#10'            First := I;'#10,
    '            for J in I .. Source''Last loop'#10'               if Is_In (Source (J), Set) /= (Test = Inside) then'#10'                  Last := J - 1;'#10'                  return;'#10'               end if;'#10,
    '            end loop;'#10'            Last := Source''Last;'#10'            return;'#10'         end if;'#10'      end loop;'#10'      First := Source''First;'#10'      Last := 0;'#10'   end Find_Token;'#10#10,
    '   function Translate (Source : String; Mapping : Maps.Character_Mapping) return String is'#10'      R : String (1 .. Source''Length);'#10'   begin'#10'      for I in Source''Range loop'#10,
    '         R (I - Source''First + 1) := Mapping (Source (I));'#10'      end loop;'#10'      return R;'#10'   end Translate;'#10#10'   procedure Translate (Source : in out String; Mapping : Maps.Character_Mapping) is'#10,
    '   begin'#10'      for I in Source''Range loop'#10'         Source (I) := Mapping (Source (I));'#10'      end loop;'#10'   end Translate;'#10#10,
    '   function Replace_Slice (Source : String; Low : Positive; High : Natural; By : String) return String is'#10'   begin'#10,
    '      if Low > Source''Last + 1 or High < Source''First - 1 then raise Index_Error; end if;'#10'      if High >= Low then'#10,
    '         return Source (Source''First .. Low - 1) & By & Source (High + 1 .. Source''Last);'#10'      end if;'#10'      return Source (Source''First .. Low - 1) & By & Source (Low .. Source''Last);'#10,
    '   end Replace_Slice;'#10#10'   procedure Replace_Slice (Source : in out String; Low : Positive; High : Natural; By : String;'#10,
    '                            Drop : Truncation := Error; Justify : Alignment := Left; Pad : Character := Space) is'#10'   begin'#10,
    '      Move (Replace_Slice (Source, Low, High, By), Source, Drop, Justify, Pad);'#10'   end Replace_Slice;'#10#10'   function Insert (Source : String; Before : Positive; New_Item : String) return String is'#10,
    '   begin'#10'      if Before < Source''First or Before > Source''Last + 1 then raise Index_Error; end if;'#10'      return Source (Source''First .. Before - 1) & New_Item & Source (Before .. Source''Last);'#10,
    '   end Insert;'#10#10'   procedure Insert (Source : in out String; Before : Positive; New_Item : String; Drop : Truncation := Error) is'#10'   begin'#10,
    '      Move (Insert (Source, Before, New_Item), Source, Drop);'#10'   end Insert;'#10#10'   function Overwrite (Source : String; Position : Positive; New_Item : String) return String is'#10'   begin'#10,
    '      if Position < Source''First or Position > Source''Last + 1 then raise Index_Error; end if;'#10'      if Position + New_Item''Length - 1 >= Source''Last then'#10,
    '         return Source (Source''First .. Position - 1) & New_Item;'#10'      end if;'#10'      return Source (Source''First .. Position - 1) & New_Item & Source (Position + New_Item''Length .. Source''Last);'#10,
    '   end Overwrite;'#10#10'   procedure Overwrite (Source : in out String; Position : Positive; New_Item : String; Drop : Truncation := Right) is'#10'   begin'#10,
    '      Move (Overwrite (Source, Position, New_Item), Source, Drop);'#10'   end Overwrite;'#10#10'   function Delete (Source : String; From : Positive; Through : Natural) return String is'#10'   begin'#10,
    '      if From > Through then return Source; end if;'#10'      if From < Source''First or Through > Source''Last then raise Index_Error; end if;'#10,
    '      return Source (Source''First .. From - 1) & Source (Through + 1 .. Source''Last);'#10'   end Delete;'#10#10'   procedure Delete (Source : in out String; From : Positive; Through : Natural;'#10,
    '                     Justify : Alignment := Left; Pad : Character := Space) is'#10'   begin'#10'      Move (Delete (Source, From, Through), Source, Error, Justify, Pad);'#10'   end Delete;'#10#10,
    '   function Trim (Source : String; Side : Trim_End) return String is'#10'      F : Integer := Source''First;'#10'      L : Integer := Source''Last;'#10'   begin'#10'      if Side = Left or Side = Both then'#10,
    '         while F <= L and then Source (F) = '' '' loop F := F + 1; end loop;'#10'      end if;'#10'      if Side = Right or Side = Both then'#10,
    '         while L >= F and then Source (L) = '' '' loop L := L - 1; end loop;'#10'      end if;'#10'      declare'#10'         R : String (1 .. L - F + 1) := Source (F .. L);'#10'      begin'#10'         return R;'#10,
    '      end;'#10'   end Trim;'#10#10'   procedure Trim (Source : in out String; Side : Trim_End; Justify : Alignment := Left; Pad : Character := Space) is'#10'   begin'#10,
    '      Move (Trim (Source, Side), Source, Error, Justify, Pad);'#10'   end Trim;'#10#10'   function Trim (Source : String; Left : Maps.Character_Set; Right : Maps.Character_Set) return String is'#10,
    '      F : Integer := Source''First;'#10'      L : Integer := Source''Last;'#10'   begin'#10'      while F <= L and then Is_In (Source (F), Left) loop F := F + 1; end loop;'#10,
    '      while L >= F and then Is_In (Source (L), Right) loop L := L - 1; end loop;'#10'      declare'#10'         R : String (1 .. L - F + 1) := Source (F .. L);'#10'      begin'#10'         return R;'#10'      end;'#10,
    '   end Trim;'#10#10'   function Head (Source : String; Count : Natural; Pad : Character := Space) return String is'#10'      R : String (1 .. Count);'#10'   begin'#10'      for I in 1 .. Count loop'#10,
    '         if I <= Source''Length then R (I) := Source (Source''First + I - 1); else R (I) := Pad; end if;'#10'      end loop;'#10'      return R;'#10'   end Head;'#10#10,
    '   procedure Head (Source : in out String; Count : Natural; Justify : Alignment := Left; Pad : Character := Space) is'#10'   begin'#10'      Move (Head (Source, Count, Pad), Source, Error, Justify, Pad);'#10,
    '   end Head;'#10#10'   function Tail (Source : String; Count : Natural; Pad : Character := Space) return String is'#10'      R : String (1 .. Count);'#10'      K : Integer;'#10'   begin'#10'      for I in 1 .. Count loop'#10,
    '         K := Source''Last - (Count - I);'#10'         if K >= Source''First then R (I) := Source (K); else R (I) := Pad; end if;'#10'      end loop;'#10'      return R;'#10'   end Tail;'#10#10,
    '   procedure Tail (Source : in out String; Count : Natural; Justify : Alignment := Left; Pad : Character := Space) is'#10'   begin'#10'      Move (Tail (Source, Count, Pad), Source, Error, Justify, Pad);'#10,
    '   end Tail;'#10#10'   function "*" (Left : Natural; Right : Character) return String is'#10'      R : String (1 .. Left);'#10'   begin'#10'      for I in R''Range loop R (I) := Right; end loop;'#10'      return R;'#10,
    '   end "*";'#10#10'   function "*" (Left : Natural; Right : String) return String is'#10'      R : String (1 .. Left * Right''Length);'#10'      P : Integer := 1;'#10'   begin'#10'      for I in 1 .. Left loop'#10,
    '         R (P .. P + Right''Length - 1) := Right;'#10'         P := P + Right''Length;'#10'      end loop;'#10'      return R;'#10'   end "*";'#10#10,
    '   procedure Move (Source : String; Target : out String; Drop : Truncation := Error;'#10'                   Justify : Alignment := Left; Pad : Character := Space) is'#10,
    '      SL : constant Integer := Source''Length;'#10'      TL : constant Integer := Target''Length;'#10'      Ofs : Integer;'#10'   begin'#10'      if SL = TL then'#10'         Target := Source;'#10'      elsif SL < TL then'#10,
    '         for I in Target''Range loop Target (I) := Pad; end loop;'#10'         if Justify = Left then Ofs := 0;'#10'         elsif Justify = Right then Ofs := TL - SL;'#10'         else Ofs := (TL - SL) / 2;'#10,
    '         end if;'#10'         Target (Target''First + Ofs .. Target''First + Ofs + SL - 1) := Source;'#10'      else'#10'         if Drop = Left then'#10,
    '            Target := Source (Source''Last - TL + 1 .. Source''Last);'#10'         elsif Drop = Right then'#10'            Target := Source (Source''First .. Source''First + TL - 1);'#10'         else'#10,
    '            for I in Source''First + TL .. Source''Last loop'#10'               if Source (I) /= Pad then raise Length_Error; end if;'#10'            end loop;'#10,
    '            Target := Source (Source''First .. Source''First + TL - 1);'#10'         end if;'#10'      end if;'#10'   end Move;'#10'end Ada.Strings.Fixed;'#10#10'with Ada.Strings.Maps;'#10'package Ada.Strings.Unbounded is'#10,
    '   type Unbounded_String is private;'#10'   Null_Unbounded_String : constant Unbounded_String;'#10'   type String_Access is access all String;'#10'   procedure Free (X : in out String_Access);'#10,
    '   function Length (Source : Unbounded_String) return Natural;'#10'   function To_Unbounded_String (Source : String) return Unbounded_String;'#10,
    '   function To_Unbounded_String (Length : Natural) return Unbounded_String;'#10'   function To_String (Source : Unbounded_String) return String;'#10,
    '   procedure Set_Unbounded_String (Target : out Unbounded_String; Source : String);'#10'   procedure Append (Source : in out Unbounded_String; New_Item : Unbounded_String);'#10,
    '   procedure Append (Source : in out Unbounded_String; New_Item : String);'#10'   procedure Append (Source : in out Unbounded_String; New_Item : Character);'#10,
    '   function "&" (Left, Right : Unbounded_String) return Unbounded_String;'#10'   function "&" (Left : Unbounded_String; Right : String) return Unbounded_String;'#10,
    '   function "&" (Left : String; Right : Unbounded_String) return Unbounded_String;'#10'   function "&" (Left : Unbounded_String; Right : Character) return Unbounded_String;'#10,
    '   function "&" (Left : Character; Right : Unbounded_String) return Unbounded_String;'#10'   function Element (Source : Unbounded_String; Index : Positive) return Character;'#10,
    '   procedure Replace_Element (Source : in out Unbounded_String; Index : Positive; By : Character);'#10'   function Slice (Source : Unbounded_String; Low : Positive; High : Natural) return String;'#10,
    '   function Unbounded_Slice (Source : Unbounded_String; Low : Positive; High : Natural) return Unbounded_String;'#10'   function "=" (Left, Right : Unbounded_String) return Boolean;'#10,
    '   function "=" (Left : Unbounded_String; Right : String) return Boolean;'#10'   function "=" (Left : String; Right : Unbounded_String) return Boolean;'#10,
    '   function "<" (Left, Right : Unbounded_String) return Boolean;'#10'   function "<" (Left : Unbounded_String; Right : String) return Boolean;'#10,
    '   function "<" (Left : String; Right : Unbounded_String) return Boolean;'#10'   function "<=" (Left, Right : Unbounded_String) return Boolean;'#10,
    '   function ">" (Left, Right : Unbounded_String) return Boolean;'#10'   function ">=" (Left, Right : Unbounded_String) return Boolean;'#10,
    '   function Index (Source : Unbounded_String; Pattern : String; Going : Direction := Forward) return Natural;'#10,
    '   function Index (Source : Unbounded_String; Pattern : String; From : Positive; Going : Direction := Forward) return Natural;'#10,
    '   function Index (Source : Unbounded_String; Set : Maps.Character_Set; From : Positive; Test : Membership := Inside;'#10'                   Going : Direction := Forward) return Natural;'#10,
    '   function Index (Source : Unbounded_String; Set : Maps.Character_Set; Test : Membership := Inside;'#10'                   Going : Direction := Forward) return Natural;'#10,
    '   function Index_Non_Blank (Source : Unbounded_String; Going : Direction := Forward) return Natural;'#10'   function Count (Source : Unbounded_String; Pattern : String) return Natural;'#10,
    '   function Replace_Slice (Source : Unbounded_String; Low : Positive; High : Natural; By : String) return Unbounded_String;'#10,
    '   procedure Replace_Slice (Source : in out Unbounded_String; Low : Positive; High : Natural; By : String);'#10,
    '   function Insert (Source : Unbounded_String; Before : Positive; New_Item : String) return Unbounded_String;'#10,
    '   procedure Insert (Source : in out Unbounded_String; Before : Positive; New_Item : String);'#10,
    '   function Overwrite (Source : Unbounded_String; Position : Positive; New_Item : String) return Unbounded_String;'#10,
    '   procedure Overwrite (Source : in out Unbounded_String; Position : Positive; New_Item : String);'#10,
    '   function Delete (Source : Unbounded_String; From : Positive; Through : Natural) return Unbounded_String;'#10'   procedure Delete (Source : in out Unbounded_String; From : Positive; Through : Natural);'#10,
    '   function Trim (Source : Unbounded_String; Side : Trim_End) return Unbounded_String;'#10'   procedure Trim (Source : in out Unbounded_String; Side : Trim_End);'#10,
    '   function Head (Source : Unbounded_String; Count : Natural; Pad : Character := Space) return Unbounded_String;'#10,
    '   procedure Head (Source : in out Unbounded_String; Count : Natural; Pad : Character := Space);'#10,
    '   function Tail (Source : Unbounded_String; Count : Natural; Pad : Character := Space) return Unbounded_String;'#10,
    '   procedure Tail (Source : in out Unbounded_String; Count : Natural; Pad : Character := Space);'#10,
    '   function Translate (Source : Unbounded_String; Mapping : Maps.Character_Mapping) return Unbounded_String;'#10'   function "*" (Left : Natural; Right : Character) return Unbounded_String;'#10,
    '   function "*" (Left : Natural; Right : String) return Unbounded_String;'#10'private'#10#10#10'   type Shared is record'#10'      Used : Natural := 0;'#10'      Data : String_Access;'#10'   end record;'#10,
    '   type Shared_Access is access Shared;'#10'   type Unbounded_String is record'#10'      Ref : Shared_Access;'#10'      Len : Natural := 0;'#10'   end record;'#10,
    '   Null_Unbounded_String : constant Unbounded_String := (Ref => null, Len => 0);'#10'end Ada.Strings.Unbounded;'#10#10'with Ada.Strings.Fixed;'#10'package body Ada.Strings.Unbounded is'#10#10,
    '   procedure Free (X : in out String_Access) is'#10'   begin'#10'      X := null;'#10'   end Free;'#10#10'   function Length (Source : Unbounded_String) return Natural is'#10'   begin'#10'      return Source.Len;'#10,
    '   end Length;'#10#10'   function To_String (Source : Unbounded_String) return String is'#10'   begin'#10'      if Source.Len = 0 then return ""; end if;'#10'      return Source.Ref.Data (1 .. Source.Len);'#10,
    '   end To_String;'#10#10#10'   procedure Add (U : in out Unbounded_String; S : String) is'#10'      N : constant Natural := U.Len + S''Length;'#10'      Cap : Natural;'#10'      R : Shared_Access;'#10'   begin'#10,
    '      if S''Length = 0 then return; end if;'#10'      if U.Ref /= null and then U.Ref.Used = U.Len and then N <= U.Ref.Data''Length then'#10'         U.Ref.Data (U.Len + 1 .. N) := S;'#10'         U.Ref.Used := N;'#10,
    '         U.Len := N;'#10'         return;'#10'      end if;'#10'      Cap := N + N / 2 + 16;'#10'      R := new Shared;'#10'      R.Data := new String (1 .. Cap);'#10'      if U.Len > 0 then'#10,
    '         R.Data (1 .. U.Len) := U.Ref.Data (1 .. U.Len);'#10'      end if;'#10'      R.Data (U.Len + 1 .. N) := S;'#10'      R.Used := N;'#10'      U.Ref := R;'#10'      U.Len := N;'#10'   end Add;'#10#10,
    '   function To_Unbounded_String (Source : String) return Unbounded_String is'#10'      U : Unbounded_String;'#10'   begin'#10'      Add (U, Source);'#10'      return U;'#10'   end To_Unbounded_String;'#10#10,
    '   function To_Unbounded_String (Length : Natural) return Unbounded_String is'#10'      S : String (1 .. Length) := (others => '' '');'#10'   begin'#10'      return To_Unbounded_String (S);'#10,
    '   end To_Unbounded_String;'#10#10'   procedure Set_Unbounded_String (Target : out Unbounded_String; Source : String) is'#10'   begin'#10'      Target := To_Unbounded_String (Source);'#10'   end Set_Unbounded_String;'#10#10,
    '   procedure Append (Source : in out Unbounded_String; New_Item : Unbounded_String) is'#10'   begin'#10'      Add (Source, To_String (New_Item));'#10'   end Append;'#10#10,
    '   procedure Append (Source : in out Unbounded_String; New_Item : String) is'#10'   begin'#10'      Add (Source, New_Item);'#10'   end Append;'#10#10,
    '   procedure Append (Source : in out Unbounded_String; New_Item : Character) is'#10'      S : String (1 .. 1);'#10'   begin'#10'      S (1) := New_Item;'#10'      Add (Source, S);'#10'   end Append;'#10#10,
    '   function "&" (Left, Right : Unbounded_String) return Unbounded_String is'#10'      U : Unbounded_String := Left;'#10'   begin'#10'      Add (U, To_String (Right));'#10'      return U;'#10'   end "&";'#10#10,
    '   function "&" (Left : Unbounded_String; Right : String) return Unbounded_String is'#10'      U : Unbounded_String := Left;'#10'   begin'#10'      Add (U, Right);'#10'      return U;'#10'   end "&";'#10#10,
    '   function "&" (Left : String; Right : Unbounded_String) return Unbounded_String is'#10'      U : Unbounded_String := To_Unbounded_String (Left);'#10'   begin'#10'      Add (U, To_String (Right));'#10,
    '      return U;'#10'   end "&";'#10#10'   function "&" (Left : Unbounded_String; Right : Character) return Unbounded_String is'#10'      U : Unbounded_String := Left;'#10'   begin'#10'      Append (U, Right);'#10,
    '      return U;'#10'   end "&";'#10#10'   function "&" (Left : Character; Right : Unbounded_String) return Unbounded_String is'#10'      S : String (1 .. 1);'#10'      U : Unbounded_String;'#10'   begin'#10,
    '      S (1) := Left;'#10'      U := To_Unbounded_String (S);'#10'      Add (U, To_String (Right));'#10'      return U;'#10'   end "&";'#10#10,
    '   function Element (Source : Unbounded_String; Index : Positive) return Character is'#10'   begin'#10'      if Index > Source.Len then raise Index_Error; end if;'#10'      return Source.Ref.Data (Index);'#10,
    '   end Element;'#10#10'   procedure Replace_Element (Source : in out Unbounded_String; Index : Positive; By : Character) is'#10'      S : String := To_String (Source);'#10'   begin'#10,
    '      if Index > Source.Len then raise Index_Error; end if;'#10'      S (Index) := By;'#10'      Source := To_Unbounded_String (S);'#10'   end Replace_Element;'#10#10,
    '   function Slice (Source : Unbounded_String; Low : Positive; High : Natural) return String is'#10'   begin'#10'      if Low > Source.Len + 1 or High > Source.Len then raise Index_Error; end if;'#10,
    '      if High < Low then return ""; end if;'#10'      return Source.Ref.Data (Low .. High);'#10'   end Slice;'#10#10,
    '   function Unbounded_Slice (Source : Unbounded_String; Low : Positive; High : Natural) return Unbounded_String is'#10'   begin'#10'      return To_Unbounded_String (Slice (Source, Low, High));'#10,
    '   end Unbounded_Slice;'#10#10'   function "=" (Left, Right : Unbounded_String) return Boolean is'#10'   begin'#10'      return To_String (Left) = To_String (Right);'#10'   end "=";'#10#10,
    '   function "=" (Left : Unbounded_String; Right : String) return Boolean is'#10'   begin'#10'      return To_String (Left) = Right;'#10'   end "=";'#10#10,
    '   function "=" (Left : String; Right : Unbounded_String) return Boolean is'#10'   begin'#10'      return Left = To_String (Right);'#10'   end "=";'#10#10,
    '   function "<" (Left, Right : Unbounded_String) return Boolean is'#10'   begin'#10'      return To_String (Left) < To_String (Right);'#10'   end "<";'#10#10,
    '   function "<" (Left : Unbounded_String; Right : String) return Boolean is'#10'   begin'#10'      return To_String (Left) < Right;'#10'   end "<";'#10#10,
    '   function "<" (Left : String; Right : Unbounded_String) return Boolean is'#10'   begin'#10'      return Left < To_String (Right);'#10'   end "<";'#10#10,
    '   function "<=" (Left, Right : Unbounded_String) return Boolean is'#10'   begin'#10'      return To_String (Left) <= To_String (Right);'#10'   end "<=";'#10#10,
    '   function ">" (Left, Right : Unbounded_String) return Boolean is'#10'   begin'#10'      return To_String (Left) > To_String (Right);'#10'   end ">";'#10#10,
    '   function ">=" (Left, Right : Unbounded_String) return Boolean is'#10'   begin'#10'      return To_String (Left) >= To_String (Right);'#10'   end ">=";'#10#10,
    '   function Index (Source : Unbounded_String; Pattern : String; Going : Direction := Forward) return Natural is'#10'   begin'#10'      return Fixed.Index (To_String (Source), Pattern, Going);'#10'   end Index;'#10#10,
    '   function Index (Source : Unbounded_String; Set : Maps.Character_Set; Test : Membership := Inside;'#10'                   Going : Direction := Forward) return Natural is'#10'   begin'#10,
    '      return Fixed.Index (To_String (Source), Set, Test, Going);'#10'   end Index;'#10#10'   function Index (Source : Unbounded_String; Pattern : String; From : Positive; Going : Direction := Forward) return Natural is'#10'   begin'#10,
    '      return Fixed.Index (To_String (Source), Pattern, From, Going);'#10'   end Index;'#10#10'   function Index (Source : Unbounded_String; Set : Maps.Character_Set; From : Positive; Test : Membership := Inside;'#10,
    '                   Going : Direction := Forward) return Natural is'#10'   begin'#10'      return Fixed.Index (To_String (Source), Set, From, Test, Going);'#10'   end Index;'#10#10,
    '   function Index_Non_Blank (Source : Unbounded_String; Going : Direction := Forward) return Natural is'#10'   begin'#10,
    '      return Fixed.Index_Non_Blank (To_String (Source), Going);'#10'   end Index_Non_Blank;'#10#10'   function Count (Source : Unbounded_String; Pattern : String) return Natural is'#10'   begin'#10,
    '      return Fixed.Count (To_String (Source), Pattern);'#10'   end Count;'#10#10'   function Replace_Slice (Source : Unbounded_String; Low : Positive; High : Natural; By : String) return Unbounded_String is'#10,
    '   begin'#10'      return To_Unbounded_String (Fixed.Replace_Slice (To_String (Source), Low, High, By));'#10'   end Replace_Slice;'#10#10,
    '   procedure Replace_Slice (Source : in out Unbounded_String; Low : Positive; High : Natural; By : String) is'#10'   begin'#10'      Source := Replace_Slice (Source, Low, High, By);'#10'   end Replace_Slice;'#10#10,
    '   function Insert (Source : Unbounded_String; Before : Positive; New_Item : String) return Unbounded_String is'#10'   begin'#10,
    '      return To_Unbounded_String (Fixed.Insert (To_String (Source), Before, New_Item));'#10'   end Insert;'#10#10'   procedure Insert (Source : in out Unbounded_String; Before : Positive; New_Item : String) is'#10,
    '   begin'#10'      Source := Insert (Source, Before, New_Item);'#10'   end Insert;'#10#10'   function Overwrite (Source : Unbounded_String; Position : Positive; New_Item : String) return Unbounded_String is'#10,
    '   begin'#10'      return To_Unbounded_String (Fixed.Overwrite (To_String (Source), Position, New_Item));'#10'   end Overwrite;'#10#10,
    '   procedure Overwrite (Source : in out Unbounded_String; Position : Positive; New_Item : String) is'#10'   begin'#10'      Source := Overwrite (Source, Position, New_Item);'#10'   end Overwrite;'#10#10,
    '   function Delete (Source : Unbounded_String; From : Positive; Through : Natural) return Unbounded_String is'#10'   begin'#10,
    '      return To_Unbounded_String (Fixed.Delete (To_String (Source), From, Through));'#10'   end Delete;'#10#10'   procedure Delete (Source : in out Unbounded_String; From : Positive; Through : Natural) is'#10,
    '   begin'#10'      Source := Delete (Source, From, Through);'#10'   end Delete;'#10#10'   function Trim (Source : Unbounded_String; Side : Trim_End) return Unbounded_String is'#10'   begin'#10,
    '      return To_Unbounded_String (Fixed.Trim (To_String (Source), Side));'#10'   end Trim;'#10#10'   procedure Trim (Source : in out Unbounded_String; Side : Trim_End) is'#10'   begin'#10,
    '      Source := Trim (Source, Side);'#10'   end Trim;'#10#10'   function Head (Source : Unbounded_String; Count : Natural; Pad : Character := Space) return Unbounded_String is'#10'   begin'#10,
    '      return To_Unbounded_String (Fixed.Head (To_String (Source), Count, Pad));'#10'   end Head;'#10#10'   procedure Head (Source : in out Unbounded_String; Count : Natural; Pad : Character := Space) is'#10,
    '   begin'#10'      Source := Head (Source, Count, Pad);'#10'   end Head;'#10#10'   function Tail (Source : Unbounded_String; Count : Natural; Pad : Character := Space) return Unbounded_String is'#10'   begin'#10,
    '      return To_Unbounded_String (Fixed.Tail (To_String (Source), Count, Pad));'#10'   end Tail;'#10#10'   procedure Tail (Source : in out Unbounded_String; Count : Natural; Pad : Character := Space) is'#10,
    '   begin'#10'      Source := Tail (Source, Count, Pad);'#10'   end Tail;'#10#10'   function Translate (Source : Unbounded_String; Mapping : Maps.Character_Mapping) return Unbounded_String is'#10'   begin'#10,
    '      return To_Unbounded_String (Fixed.Translate (To_String (Source), Mapping));'#10'   end Translate;'#10#10'   function "*" (Left : Natural; Right : Character) return Unbounded_String is'#10,
    '      U : Unbounded_String;'#10'   begin'#10'      for I in 1 .. Left loop Append (U, Right); end loop;'#10'      return U;'#10'   end "*";'#10#10,
    '   function "*" (Left : Natural; Right : String) return Unbounded_String is'#10'      U : Unbounded_String;'#10'   begin'#10'      for I in 1 .. Left loop Append (U, Right); end loop;'#10'      return U;'#10'   end "*";'#10,
    'end Ada.Strings.Unbounded;'#10#10'package Ada.Numerics is'#10'   pragma Pure;'#10'   Argument_Error : exception;'#10'   Pi : constant := 3.14159_26535_89793_23846_26433_83279_50288_41971_69399_37511;'#10,
    '   e  : constant := 2.71828_18284_59045_23536_02874_71352_66249_77572_47093_69996;'#10'end Ada.Numerics;'#10#10'generic'#10'   type Float_Type is digits <>;'#10'package Ada.Numerics.Generic_Elementary_Functions is'#10,
    '   function Sqrt (X : Float_Type''Base) return Float_Type''Base;'#10'   function Log (X : Float_Type''Base) return Float_Type''Base;'#10'   function Log (X, Base : Float_Type''Base) return Float_Type''Base;'#10,
    '   function Exp (X : Float_Type''Base) return Float_Type''Base;'#10'   function "**" (Left, Right : Float_Type''Base) return Float_Type''Base;'#10'   function Sin (X : Float_Type''Base) return Float_Type''Base;'#10,
    '   function Sin (X, Cycle : Float_Type''Base) return Float_Type''Base;'#10'   function Cos (X : Float_Type''Base) return Float_Type''Base;'#10'   function Cos (X, Cycle : Float_Type''Base) return Float_Type''Base;'#10,
    '   function Tan (X : Float_Type''Base) return Float_Type''Base;'#10'   function Tan (X, Cycle : Float_Type''Base) return Float_Type''Base;'#10'   function Cot (X : Float_Type''Base) return Float_Type''Base;'#10,
    '   function Arcsin (X : Float_Type''Base) return Float_Type''Base;'#10'   function Arccos (X : Float_Type''Base) return Float_Type''Base;'#10,
    '   function Arctan (Y : Float_Type''Base; X : Float_Type''Base := 1.0) return Float_Type''Base;'#10'   function Arccot (X : Float_Type''Base; Y : Float_Type''Base := 1.0) return Float_Type''Base;'#10,
    '   function Sinh (X : Float_Type''Base) return Float_Type''Base;'#10'   function Cosh (X : Float_Type''Base) return Float_Type''Base;'#10'   function Tanh (X : Float_Type''Base) return Float_Type''Base;'#10,
    '   function Coth (X : Float_Type''Base) return Float_Type''Base;'#10'   function Arcsinh (X : Float_Type''Base) return Float_Type''Base;'#10'   function Arccosh (X : Float_Type''Base) return Float_Type''Base;'#10,
    '   function Arctanh (X : Float_Type''Base) return Float_Type''Base;'#10'   function Arccoth (X : Float_Type''Base) return Float_Type''Base;'#10'end Ada.Numerics.Generic_Elementary_Functions;'#10#10'with Z_Rt;'#10,
    'package body Ada.Numerics.Generic_Elementary_Functions is'#10'   subtype T is Float_Type''Base;'#10'   function LF (X : T) return Long_Float is'#10'   begin'#10'      return Long_Float (X);'#10'   end LF;'#10,
    '   function Sqrt (X : T) return T is'#10'   begin'#10'      if X < 0.0 then raise Argument_Error; end if;'#10'      return T (Z_Rt.F_Sqrt (LF (X)));'#10'   end Sqrt;'#10'   function Log (X : T) return T is'#10'   begin'#10,
    '      if X < 0.0 then raise Argument_Error; end if;'#10'      if X = 0.0 then raise Constraint_Error; end if;'#10'      return T (Z_Rt.F_Log (LF (X)));'#10'   end Log;'#10'   function Log (X, Base : T) return T is'#10,
    '   begin'#10'      if X < 0.0 or Base <= 0.0 or Base = 1.0 then raise Argument_Error; end if;'#10'      if X = 0.0 then raise Constraint_Error; end if;'#10,
    '      return T (Z_Rt.F_Log (LF (X)) / Z_Rt.F_Log (LF (Base)));'#10'   end Log;'#10'   function Exp (X : T) return T is'#10'   begin'#10'      if X > 709.0 then raise Constraint_Error; end if;'#10,
    '      return T (Z_Rt.F_Exp (LF (X)));'#10'   end Exp;'#10'   function "**" (Left, Right : T) return T is'#10'      N : Long_Long_Integer;'#10'   begin'#10,
    '      if Left < 0.0 or (Left = 0.0 and Right = 0.0) then raise Argument_Error; end if;'#10'      if Left = 0.0 then'#10'         if Right < 0.0 then raise Constraint_Error; end if;'#10'         return 0.0;'#10,
    '      end if;'#10'      if Right = 1.0 then return Left; end if;'#10'      if abs Right < 1.0E9 and then Z_Rt.F_Truncate (LF (Right)) = LF (Right) then'#10,
    '         return T (Z_Rt.Pow_F (LF (Left), Integer (Right)));'#10'      end if;'#10'      return T (Z_Rt.F_Exp (LF (Right) * Z_Rt.F_Log (LF (Left))));'#10'   end "**";'#10'   function Sin (X : T) return T is'#10'   begin'#10,
    '      return T (Z_Rt.F_Sin (LF (X)));'#10'   end Sin;'#10'   function Sin (X, Cycle : T) return T is'#10'   begin'#10'      if Cycle <= 0.0 then raise Argument_Error; end if;'#10,
    '      return T (Z_Rt.F_Sin (2.0 * Pi * LF (X) / LF (Cycle)));'#10'   end Sin;'#10'   function Cos (X : T) return T is'#10'   begin'#10'      return T (Z_Rt.F_Cos (LF (X)));'#10'   end Cos;'#10,
    '   function Cos (X, Cycle : T) return T is'#10'   begin'#10'      if Cycle <= 0.0 then raise Argument_Error; end if;'#10'      return T (Z_Rt.F_Cos (2.0 * Pi * LF (X) / LF (Cycle)));'#10'   end Cos;'#10,
    '   function Tan (X : T) return T is'#10'   begin'#10'      return T (Z_Rt.F_Tan (LF (X)));'#10'   end Tan;'#10'   function Tan (X, Cycle : T) return T is'#10'   begin'#10,
    '      if Cycle <= 0.0 then raise Argument_Error; end if;'#10'      return T (Z_Rt.F_Tan (2.0 * Pi * LF (X) / LF (Cycle)));'#10'   end Tan;'#10'   function Cot (X : T) return T is'#10'   begin'#10,
    '      if X = 0.0 then raise Constraint_Error; end if;'#10'      return T (1.0 / Z_Rt.F_Tan (LF (X)));'#10'   end Cot;'#10'   function Arcsin (X : T) return T is'#10'   begin'#10,
    '      if abs X > 1.0 then raise Argument_Error; end if;'#10'      return T (Z_Rt.F_Atan2 (LF (X), Z_Rt.F_Sqrt (1.0 - LF (X) * LF (X))));'#10'   end Arcsin;'#10'   function Arccos (X : T) return T is'#10'   begin'#10,
    '      if abs X > 1.0 then raise Argument_Error; end if;'#10'      return T (Z_Rt.F_Atan2 (Z_Rt.F_Sqrt (1.0 - LF (X) * LF (X)), LF (X)));'#10'   end Arccos;'#10,
    '   function Arctan (Y : T; X : T := 1.0) return T is'#10'   begin'#10'      if X = 0.0 and Y = 0.0 then raise Argument_Error; end if;'#10'      return T (Z_Rt.F_Atan2 (LF (Y), LF (X)));'#10'   end Arctan;'#10,
    '   function Arccot (X : T; Y : T := 1.0) return T is'#10'   begin'#10'      if X = 0.0 and Y = 0.0 then raise Argument_Error; end if;'#10'      return T (Z_Rt.F_Atan2 (LF (Y), LF (X)));'#10'   end Arccot;'#10,
    '   function Sinh (X : T) return T is'#10'      E : constant Long_Float := Z_Rt.F_Exp (LF (X));'#10'   begin'#10'      return T ((E - 1.0 / E) / 2.0);'#10'   end Sinh;'#10'   function Cosh (X : T) return T is'#10,
    '      E : constant Long_Float := Z_Rt.F_Exp (LF (X));'#10'   begin'#10'      return T ((E + 1.0 / E) / 2.0);'#10'   end Cosh;'#10'   function Tanh (X : T) return T is'#10'      E : Long_Float;'#10'   begin'#10,
    '      if X > 20.0 then return 1.0; end if;'#10'      if X < -20.0 then return -1.0; end if;'#10'      E := Z_Rt.F_Exp (2.0 * LF (X));'#10'      return T ((E - 1.0) / (E + 1.0));'#10'   end Tanh;'#10,
    '   function Coth (X : T) return T is'#10'   begin'#10'      if X = 0.0 then raise Constraint_Error; end if;'#10'      return 1.0 / Tanh (X);'#10'   end Coth;'#10'   function Arcsinh (X : T) return T is'#10'   begin'#10,
    '      return T (Z_Rt.F_Log (LF (X) + Z_Rt.F_Sqrt (LF (X) * LF (X) + 1.0)));'#10'   end Arcsinh;'#10'   function Arccosh (X : T) return T is'#10'   begin'#10'      if X < 1.0 then raise Argument_Error; end if;'#10,
    '      return T (Z_Rt.F_Log (LF (X) + Z_Rt.F_Sqrt (LF (X) * LF (X) - 1.0)));'#10'   end Arccosh;'#10'   function Arctanh (X : T) return T is'#10'   begin'#10'      if abs X > 1.0 then raise Argument_Error; end if;'#10,
    '      if abs X = 1.0 then raise Constraint_Error; end if;'#10'      return T (0.5 * Z_Rt.F_Log ((1.0 + LF (X)) / (1.0 - LF (X))));'#10'   end Arctanh;'#10'   function Arccoth (X : T) return T is'#10'   begin'#10,
    '      if abs X < 1.0 then raise Argument_Error; end if;'#10'      if abs X = 1.0 then raise Constraint_Error; end if;'#10'      return T (0.5 * Z_Rt.F_Log ((LF (X) + 1.0) / (LF (X) - 1.0)));'#10'   end Arccoth;'#10,
    'end Ada.Numerics.Generic_Elementary_Functions;'#10#10'with Ada.Numerics.Generic_Elementary_Functions;'#10'package Ada.Numerics.Elementary_Functions is new Ada.Numerics.Generic_Elementary_Functions (Float);'#10#10,
    'with Ada.Numerics.Generic_Elementary_Functions;'#10'package Ada.Numerics.Long_Elementary_Functions is new Ada.Numerics.Generic_Elementary_Functions (Long_Float);'#10#10'with Z_Rt;'#10,
    'package Ada.Numerics.Float_Random is'#10'   type Generator is limited private;'#10'   subtype Uniformly_Distributed is Float range 0.0 .. 1.0;'#10,
    '   function Random (Gen : Generator) return Uniformly_Distributed;'#10'   procedure Reset (Gen : Generator; Initiator : Integer);'#10'   procedure Reset (Gen : Generator);'#10'   type State is private;'#10,
    '   procedure Save (Gen : Generator; To_State : out State);'#10'   procedure Reset (Gen : Generator; From_State : State);'#10'   Max_Image_Width : constant := 24;'#10,
    '   function Image (Of_State : State) return String;'#10'   function Value (Coded_State : String) return State;'#10#10'   function Next_Raw (Gen_Addr : Integer) return Z_Rt.Word64;'#10,
    '   procedure Seed (Gen_Addr : Integer; V : Long_Long_Integer);'#10'private'#10'   type State is record'#10'      S : Long_Long_Integer := 16#1E3779B97F4A7C15#;'#10'   end record;'#10'   type Generator is limited record'#10,
    '      St : State;'#10'   end record;'#10'end Ada.Numerics.Float_Random;'#10#10'package body Ada.Numerics.Float_Random is'#10'   use type Z_Rt.Word64;'#10#10'   function Load (A : Integer) return Z_Rt.Word64 is'#10'   begin'#10,
    '      return Z_Rt.To_W64 (Long_Long_Integer (Z_Rt.Peek (A)) mod 4294967296'#10'                          + Long_Long_Integer (Z_Rt.Peek (A + 4)) * 4294967296);'#10'   end Load;'#10#10,
    '   procedure Store (A : Integer; X : Z_Rt.Word64) is'#10'   begin'#10'      Z_Rt.Poke (A, Z_Rt.Fat_Data (Z_Rt.From_W64 (X)));'#10'      Z_Rt.Poke (A + 4, Z_Rt.Fat_Bounds (Z_Rt.From_W64 (X)));'#10'   end Store;'#10#10,
    '   function Next_Raw (Gen_Addr : Integer) return Z_Rt.Word64 is'#10'      X : Z_Rt.Word64 := Load (Gen_Addr);'#10'   begin'#10'      if X = 0 then X := 16#1E3779B97F4A7C15#; end if;'#10,
    '      X := X xor Z_Rt.W_Shr (X, 12);'#10'      X := X xor Z_Rt.W_Shl (X, 25);'#10'      X := X xor Z_Rt.W_Shr (X, 27);'#10'      Store (Gen_Addr, X);'#10'      return X * 16#2545F4914F6CDD1D#;'#10'   end Next_Raw;'#10#10,
    '   function Random (Gen : Generator) return Uniformly_Distributed is'#10'      X : constant Z_Rt.Word64 := Z_Rt.W_Shr (Next_Raw (Integer (Gen''Address)), 11);'#10'   begin'#10,
    '      return Float (Long_Float (Z_Rt.From_W64 (X)) / 9007199254740992.0);'#10'   end Random;'#10#10'   procedure Seed (Gen_Addr : Integer; V : Long_Long_Integer) is'#10,
    '      S : Z_Rt.Word64 := Z_Rt.To_W64 (V) xor 16#1E3779B97F4A7C15#;'#10'   begin'#10'      if S = 0 then S := 1; end if;'#10'      Store (Gen_Addr, S);'#10'   end Seed;'#10#10,
    '   procedure Reset (Gen : Generator; Initiator : Integer) is'#10'   begin'#10'      Seed (Integer (Gen''Address), Long_Long_Integer (Initiator));'#10'   end Reset;'#10#10'   procedure Reset (Gen : Generator) is'#10,
    '   begin'#10'      Seed (Integer (Gen''Address), Z_Rt.Os_Now);'#10'   end Reset;'#10#10'   procedure Save (Gen : Generator; To_State : out State) is'#10'   begin'#10'      To_State := Gen.St;'#10'   end Save;'#10#10,
    '   procedure Reset (Gen : Generator; From_State : State) is'#10'   begin'#10'      Store (Integer (Gen''Address), Z_Rt.To_W64 (From_State.S));'#10'   end Reset;'#10#10,
    '   function Image (Of_State : State) return String is'#10'   begin'#10'      return Z_Rt.Int_Text (Of_State.S, 10);'#10'   end Image;'#10#10'   function Value (Coded_State : String) return State is'#10'      R : State;'#10,
    '   begin'#10'      R.S := Z_Rt.Int_Value (Coded_State);'#10'      return R;'#10'   end Value;'#10'end Ada.Numerics.Float_Random;'#10#10'with Ada.Numerics.Float_Random;'#10'generic'#10'   type Result_Subtype is (<>);'#10,
    'package Ada.Numerics.Discrete_Random is'#10'   type Generator is limited private;'#10'   function Random (Gen : Generator) return Result_Subtype;'#10'   procedure Reset (Gen : Generator; Initiator : Integer);'#10,
    '   procedure Reset (Gen : Generator);'#10'   type State is private;'#10'   procedure Save (Gen : Generator; To_State : out State);'#10'   procedure Reset (Gen : Generator; From_State : State);'#10,
    '   Max_Image_Width : constant := 24;'#10'   function Image (Of_State : State) return String;'#10'   function Value (Coded_State : String) return State;'#10'private'#10'   type State is record'#10,
    '      S : Long_Long_Integer := 16#1E3779B97F4A7C15#;'#10'   end record;'#10'   type Generator is limited record'#10'      St : State;'#10'   end record;'#10'end Ada.Numerics.Discrete_Random;'#10#10'with Z_Rt;'#10,
    'package body Ada.Numerics.Discrete_Random is'#10'   package FR renames Ada.Numerics.Float_Random;'#10#10'   function Random (Gen : Generator) return Result_Subtype is'#10,
    '      Lo : constant Long_Long_Integer := Long_Long_Integer (Result_Subtype''Pos (Result_Subtype''First));'#10,
    '      Hi : constant Long_Long_Integer := Long_Long_Integer (Result_Subtype''Pos (Result_Subtype''Last));'#10'      X : Long_Long_Integer;'#10'   begin'#10,
    '      X := Z_Rt.From_W64 (Z_Rt.W_Shr (FR.Next_Raw (Integer (Gen''Address)), 2));'#10'      return Result_Subtype''Val (Lo + X mod (Hi - Lo + 1));'#10'   end Random;'#10#10,
    '   procedure Reset (Gen : Generator; Initiator : Integer) is'#10'   begin'#10'      FR.Seed (Integer (Gen''Address), Long_Long_Integer (Initiator));'#10'   end Reset;'#10#10'   procedure Reset (Gen : Generator) is'#10,
    '   begin'#10'      FR.Seed (Integer (Gen''Address), Z_Rt.Os_Now);'#10'   end Reset;'#10#10'   procedure Save (Gen : Generator; To_State : out State) is'#10'   begin'#10'      To_State := Gen.St;'#10'   end Save;'#10#10,
    '   procedure Reset (Gen : Generator; From_State : State) is'#10'   begin'#10'      FR.Seed (Integer (Gen''Address), From_State.S);'#10'   end Reset;'#10#10'   function Image (Of_State : State) return String is'#10'   begin'#10,
    '      return Z_Rt.Int_Text (Of_State.S, 10);'#10'   end Image;'#10#10'   function Value (Coded_State : String) return State is'#10'      R : State;'#10'   begin'#10'      R.S := Z_Rt.Int_Value (Coded_State);'#10,
    '      return R;'#10'   end Value;'#10'end Ada.Numerics.Discrete_Random;'#10#10'package Ada.Command_Line is'#10'   function Argument_Count return Natural;'#10'   function Argument (Number : Positive) return String;'#10,
    '   function Command_Name return String;'#10'   type Exit_Status is new Integer;'#10'   Success : constant Exit_Status := 0;'#10'   Failure : constant Exit_Status := 1;'#10,
    '   procedure Set_Exit_Status (Code : Exit_Status);'#10'end Ada.Command_Line;'#10#10'with Z_Rt;'#10'package body Ada.Command_Line is'#10'   function Argument_Count return Natural is'#10'   begin'#10,
    '      return Z_Rt.Arg_Count;'#10'   end Argument_Count;'#10'   function Argument (Number : Positive) return String is'#10'   begin'#10'      if Number > Z_Rt.Arg_Count then raise Constraint_Error; end if;'#10,
    '      return Z_Rt.Arg (Number);'#10'   end Argument;'#10'   function Command_Name return String is'#10'   begin'#10'      return Z_Rt.Arg (0);'#10'   end Command_Name;'#10,
    '   procedure Set_Exit_Status (Code : Exit_Status) is'#10'   begin'#10'      Z_Rt.Exit_Status := Integer (Code);'#10'   end Set_Exit_Status;'#10'end Ada.Command_Line;'#10#10'package Ada.Environment_Variables is'#10,
    '   function Value (Name : String) return String;'#10'   function Value (Name : String; Default : String) return String;'#10'   function Exists (Name : String) return Boolean;'#10'end Ada.Environment_Variables;'#10#10,
    'with Z_Rt;'#10'package body Ada.Environment_Variables is'#10'   function Value (Name : String) return String is'#10'   begin'#10'      return Z_Rt.Get_Env (Name);'#10'   end Value;'#10,
    '   function Value (Name : String; Default : String) return String is'#10'   begin'#10'      if not Z_Rt.Env_Exists (Name) then return Default; end if;'#10'      return Z_Rt.Get_Env (Name);'#10'   end Value;'#10,
    '   function Exists (Name : String) return Boolean is'#10'   begin'#10'      return Z_Rt.Env_Exists (Name);'#10'   end Exists;'#10'end Ada.Environment_Variables;'#10#10'package Ada.Calendar is'#10'   type Time is private;'#10,
    '   subtype Year_Number is Integer range 1901 .. 2399;'#10'   subtype Month_Number is Integer range 1 .. 12;'#10'   subtype Day_Number is Integer range 1 .. 31;'#10,
    '   subtype Day_Duration is Duration range 0.0 .. 86_400.0;'#10'   function Clock return Time;'#10'   function Year (Date : Time) return Year_Number;'#10'   function Month (Date : Time) return Month_Number;'#10,
    '   function Day (Date : Time) return Day_Number;'#10'   function Seconds (Date : Time) return Day_Duration;'#10'   procedure Split (Date : Time; Year : out Year_Number; Month : out Month_Number;'#10,
    '                    Day : out Day_Number; Seconds : out Day_Duration);'#10'   function Time_Of (Year : Year_Number; Month : Month_Number; Day : Day_Number;'#10,
    '                     Seconds : Day_Duration := 0.0) return Time;'#10'   function "+" (Left : Time; Right : Duration) return Time;'#10'   function "+" (Left : Duration; Right : Time) return Time;'#10,
    '   function "-" (Left : Time; Right : Duration) return Time;'#10'   function "-" (Left : Time; Right : Time) return Duration;'#10'   function "<" (Left, Right : Time) return Boolean;'#10,
    '   function "<=" (Left, Right : Time) return Boolean;'#10'   function ">" (Left, Right : Time) return Boolean;'#10'   function ">=" (Left, Right : Time) return Boolean;'#10'   Time_Error : exception;'#10#10,
    '   function To_Ms (T : Time) return Long_Long_Integer;'#10'   function From_Ms (M : Long_Long_Integer) return Time;'#10'private'#10'   type Time is new Long_Long_Integer;'#10'end Ada.Calendar;'#10#10'with Z_Rt;'#10,
    'package body Ada.Calendar is'#10'   function To_Ms (T : Time) return Long_Long_Integer is'#10'   begin'#10'      return Long_Long_Integer (T);'#10'   end To_Ms;'#10,
    '   function From_Ms (M : Long_Long_Integer) return Time is'#10'   begin'#10'      return Time (M);'#10'   end From_Ms;'#10'   function Clock return Time is'#10'   begin'#10'      return Time (Z_Rt.Os_Now);'#10'   end Clock;'#10,
    '   procedure Civil (Days : Long_Long_Integer; Y : out Integer; M : out Integer; D : out Integer) is'#10'      Z : Long_Long_Integer := Days + 719468;'#10'      Era, Doe, Yoe, Doy, Mp : Long_Long_Integer;'#10,
    '   begin'#10'      if Z >= 0 then Era := Z / 146097; else Era := (Z - 146096) / 146097; end if;'#10'      Doe := Z - Era * 146097;'#10'      Yoe := (Doe - Doe / 1460 + Doe / 36524 - Doe / 146096) / 365;'#10,
    '      Doy := Doe - (365 * Yoe + Yoe / 4 - Yoe / 100);'#10'      Mp := (5 * Doy + 2) / 153;'#10'      D := Integer (Doy - (153 * Mp + 2) / 5 + 1);'#10,
    '      if Mp < 10 then M := Integer (Mp + 3); else M := Integer (Mp - 9); end if;'#10'      Y := Integer (Yoe + Era * 400);'#10'      if M <= 2 then Y := Y + 1; end if;'#10'   end Civil;'#10,
    '   procedure Split (Date : Time; Year : out Year_Number; Month : out Month_Number;'#10'                    Day : out Day_Number; Seconds : out Day_Duration) is'#10,
    '      Ms : constant Long_Long_Integer := Long_Long_Integer (Date);'#10'      Days : Long_Long_Integer := Ms / 86400000;'#10'      Rest : Long_Long_Integer := Ms mod 86400000;'#10'      Y, M, D : Integer;'#10,
    '   begin'#10'      if Ms < 0 and Rest /= 0 then Days := Days - 1; end if;'#10'      Civil (Days, Y, M, D);'#10'      Year := Y; Month := M; Day := D;'#10'      Seconds := Day_Duration (Long_Float (Rest) / 1000.0);'#10,
    '   end Split;'#10'   function Year (Date : Time) return Year_Number is'#10'      Y : Year_Number; M : Month_Number; D : Day_Number; S : Day_Duration;'#10'   begin'#10'      Split (Date, Y, M, D, S);'#10'      return Y;'#10,
    '   end Year;'#10'   function Month (Date : Time) return Month_Number is'#10'      Y : Year_Number; M : Month_Number; D : Day_Number; S : Day_Duration;'#10'   begin'#10'      Split (Date, Y, M, D, S);'#10'      return M;'#10,
    '   end Month;'#10'   function Day (Date : Time) return Day_Number is'#10'      Y : Year_Number; M : Month_Number; D : Day_Number; S : Day_Duration;'#10'   begin'#10'      Split (Date, Y, M, D, S);'#10'      return D;'#10,
    '   end Day;'#10'   function Seconds (Date : Time) return Day_Duration is'#10'      Y : Year_Number; M : Month_Number; D : Day_Number; S : Day_Duration;'#10'   begin'#10'      Split (Date, Y, M, D, S);'#10,
    '      return S;'#10'   end Seconds;'#10'   function Time_Of (Year : Year_Number; Month : Month_Number; Day : Day_Number;'#10'                     Seconds : Day_Duration := 0.0) return Time is'#10,
    '      Y : Integer := Year;'#10'      M : Integer := Month;'#10'      Era, Yoe, Doy, Doe, MM : Integer;'#10'      Days : Long_Long_Integer;'#10'   begin'#10'      if M <= 2 then Y := Y - 1; end if;'#10'      Era := Y / 400;'#10,
    '      Yoe := Y - Era * 400;'#10'      if M > 2 then MM := M - 3; else MM := M + 9; end if;'#10'      Doy := (153 * MM + 2) / 5 + Day - 1;'#10'      Doe := Yoe * 365 + Yoe / 4 - Yoe / 100 + Doy;'#10,
    '      Days := Long_Long_Integer (Era) * 146097 + Long_Long_Integer (Doe) - 719468;'#10'      return Time (Days * 86400000 + Long_Long_Integer (Long_Float (Seconds) * 1000.0));'#10'   end Time_Of;'#10,
    '   function "+" (Left : Time; Right : Duration) return Time is'#10'   begin'#10'      return Time (Long_Long_Integer (Left) + Long_Long_Integer (Long_Float (Right) * 1000.0));'#10'   end "+";'#10,
    '   function "+" (Left : Duration; Right : Time) return Time is'#10'   begin'#10'      return Right + Left;'#10'   end "+";'#10'   function "-" (Left : Time; Right : Duration) return Time is'#10'   begin'#10,
    '      return Time (Long_Long_Integer (Left) - Long_Long_Integer (Long_Float (Right) * 1000.0));'#10'   end "-";'#10'   function "-" (Left : Time; Right : Time) return Duration is'#10'   begin'#10,
    '      return Duration (Long_Float (Long_Long_Integer (Left) - Long_Long_Integer (Right)) / 1000.0);'#10'   end "-";'#10'   function "<" (Left, Right : Time) return Boolean is'#10'   begin'#10,
    '      return Long_Long_Integer (Left) < Long_Long_Integer (Right);'#10'   end "<";'#10'   function "<=" (Left, Right : Time) return Boolean is'#10'   begin'#10,
    '      return Long_Long_Integer (Left) <= Long_Long_Integer (Right);'#10'   end "<=";'#10'   function ">" (Left, Right : Time) return Boolean is'#10'   begin'#10,
    '      return Long_Long_Integer (Left) > Long_Long_Integer (Right);'#10'   end ">";'#10'   function ">=" (Left, Right : Time) return Boolean is'#10'   begin'#10,
    '      return Long_Long_Integer (Left) >= Long_Long_Integer (Right);'#10'   end ">=";'#10'end Ada.Calendar;'#10#10'package Ada.Real_Time is'#10'   type Time is private;'#10'   type Time_Span is private;'#10,
    '   Time_First : constant Time;'#10'   Time_Span_Zero : constant Time_Span;'#10'   Tick : constant Duration := 0.001;'#10'   function Clock return Time;'#10,
    '   function "+" (Left : Time; Right : Time_Span) return Time;'#10'   function "-" (Left : Time; Right : Time_Span) return Time;'#10'   function "-" (Left : Time; Right : Time) return Time_Span;'#10,
    '   function "+" (Left, Right : Time_Span) return Time_Span;'#10'   function "-" (Left, Right : Time_Span) return Time_Span;'#10'   function "<" (Left, Right : Time) return Boolean;'#10,
    '   function ">" (Left, Right : Time) return Boolean;'#10'   function "<" (Left, Right : Time_Span) return Boolean;'#10'   function ">" (Left, Right : Time_Span) return Boolean;'#10,
    '   function To_Duration (TS : Time_Span) return Duration;'#10'   function To_Time_Span (D : Duration) return Time_Span;'#10'   function Nanoseconds (NS : Integer) return Time_Span;'#10,
    '   function Microseconds (US : Integer) return Time_Span;'#10'   function Milliseconds (MS : Integer) return Time_Span;'#10'   function Seconds (S : Integer) return Time_Span;'#10,
    '   function Minutes (M : Integer) return Time_Span;'#10'private'#10'   type Time is new Long_Long_Integer;'#10'   type Time_Span is new Long_Long_Integer;'#10'   Time_First : constant Time := 0;'#10,
    '   Time_Span_Zero : constant Time_Span := 0;'#10'end Ada.Real_Time;'#10#10'with Z_Rt;'#10'package body Ada.Real_Time is'#10'   function Clock return Time is'#10'   begin'#10'      return Time (Z_Rt.Os_Now);'#10'   end Clock;'#10,
    '   function "+" (Left : Time; Right : Time_Span) return Time is'#10'   begin'#10'      return Time (Long_Long_Integer (Left) + Long_Long_Integer (Right));'#10'   end "+";'#10,
    '   function "-" (Left : Time; Right : Time_Span) return Time is'#10'   begin'#10'      return Time (Long_Long_Integer (Left) - Long_Long_Integer (Right));'#10'   end "-";'#10,
    '   function "-" (Left : Time; Right : Time) return Time_Span is'#10'   begin'#10'      return Time_Span (Long_Long_Integer (Left) - Long_Long_Integer (Right));'#10'   end "-";'#10,
    '   function "+" (Left, Right : Time_Span) return Time_Span is'#10'   begin'#10'      return Time_Span (Long_Long_Integer (Left) + Long_Long_Integer (Right));'#10'   end "+";'#10,
    '   function "-" (Left, Right : Time_Span) return Time_Span is'#10'   begin'#10'      return Time_Span (Long_Long_Integer (Left) - Long_Long_Integer (Right));'#10'   end "-";'#10,
    '   function "<" (Left, Right : Time) return Boolean is'#10'   begin'#10'      return Long_Long_Integer (Left) < Long_Long_Integer (Right);'#10'   end "<";'#10'   function ">" (Left, Right : Time) return Boolean is'#10,
    '   begin'#10'      return Long_Long_Integer (Left) > Long_Long_Integer (Right);'#10'   end ">";'#10'   function "<" (Left, Right : Time_Span) return Boolean is'#10'   begin'#10,
    '      return Long_Long_Integer (Left) < Long_Long_Integer (Right);'#10'   end "<";'#10'   function ">" (Left, Right : Time_Span) return Boolean is'#10'   begin'#10,
    '      return Long_Long_Integer (Left) > Long_Long_Integer (Right);'#10'   end ">";'#10'   function To_Duration (TS : Time_Span) return Duration is'#10'   begin'#10,
    '      return Duration (Long_Float (Long_Long_Integer (TS)) / 1000.0);'#10'   end To_Duration;'#10'   function To_Time_Span (D : Duration) return Time_Span is'#10'   begin'#10,
    '      return Time_Span (Long_Long_Integer (Long_Float (D) * 1000.0));'#10'   end To_Time_Span;'#10'   function Nanoseconds (NS : Integer) return Time_Span is'#10'   begin'#10'      return Time_Span (NS / 1000000);'#10,
    '   end Nanoseconds;'#10'   function Microseconds (US : Integer) return Time_Span is'#10'   begin'#10'      return Time_Span (US / 1000);'#10'   end Microseconds;'#10,
    '   function Milliseconds (MS : Integer) return Time_Span is'#10'   begin'#10'      return Time_Span (MS);'#10'   end Milliseconds;'#10'   function Seconds (S : Integer) return Time_Span is'#10'   begin'#10,
    '      return Time_Span (Long_Long_Integer (S) * 1000);'#10'   end Seconds;'#10'   function Minutes (M : Integer) return Time_Span is'#10'   begin'#10'      return Time_Span (Long_Long_Integer (M) * 60000);'#10,
    '   end Minutes;'#10'end Ada.Real_Time;'#10#10'generic'#10'   type Source (<>) is limited private;'#10'   type Target (<>) is limited private;'#10'function Ada.Unchecked_Conversion (S : Source) return Target;'#10#10'generic'#10,
    '   type Object (<>) is limited private;'#10'   type Name is access Object;'#10'procedure Ada.Unchecked_Deallocation (X : in out Name);'#10#10'generic'#10'   type Source (<>) is limited private;'#10,
    '   type Target (<>) is limited private;'#10'function Unchecked_Conversion (S : Source) return Target;'#10#10'generic'#10'   type Object (<>) is limited private;'#10'   type Name is access Object;'#10,
    'procedure Unchecked_Deallocation (X : in out Name);'#10#10'package Interfaces is'#10'   pragma Pure;'#10'   type Integer_8 is range -2 ** 7 .. 2 ** 7 - 1;'#10'   type Integer_16 is range -2 ** 15 .. 2 ** 15 - 1;'#10,
    '   type Integer_32 is range -2 ** 31 .. 2 ** 31 - 1;'#10'   type Integer_64 is range -2 ** 63 .. 2 ** 63 - 1;'#10'   type Unsigned_8 is mod 2 ** 8;'#10'   type Unsigned_16 is mod 2 ** 16;'#10,
    '   type Unsigned_32 is mod 2 ** 32;'#10'   type Unsigned_64 is mod 2 ** 64;'#10'   function Shift_Left (Value : Unsigned_8; Amount : Natural) return Unsigned_8;'#10,
    '   function Shift_Right (Value : Unsigned_8; Amount : Natural) return Unsigned_8;'#10'   function Shift_Right_Arithmetic (Value : Unsigned_8; Amount : Natural) return Unsigned_8;'#10,
    '   function Rotate_Left (Value : Unsigned_8; Amount : Natural) return Unsigned_8;'#10'   function Rotate_Right (Value : Unsigned_8; Amount : Natural) return Unsigned_8;'#10,
    '   function Shift_Left (Value : Unsigned_16; Amount : Natural) return Unsigned_16;'#10'   function Shift_Right (Value : Unsigned_16; Amount : Natural) return Unsigned_16;'#10,
    '   function Shift_Right_Arithmetic (Value : Unsigned_16; Amount : Natural) return Unsigned_16;'#10'   function Rotate_Left (Value : Unsigned_16; Amount : Natural) return Unsigned_16;'#10,
    '   function Rotate_Right (Value : Unsigned_16; Amount : Natural) return Unsigned_16;'#10'   function Shift_Left (Value : Unsigned_32; Amount : Natural) return Unsigned_32;'#10,
    '   function Shift_Right (Value : Unsigned_32; Amount : Natural) return Unsigned_32;'#10'   function Shift_Right_Arithmetic (Value : Unsigned_32; Amount : Natural) return Unsigned_32;'#10,
    '   function Rotate_Left (Value : Unsigned_32; Amount : Natural) return Unsigned_32;'#10'   function Rotate_Right (Value : Unsigned_32; Amount : Natural) return Unsigned_32;'#10,
    '   function Shift_Left (Value : Unsigned_64; Amount : Natural) return Unsigned_64;'#10'   function Shift_Right (Value : Unsigned_64; Amount : Natural) return Unsigned_64;'#10,
    '   function Shift_Right_Arithmetic (Value : Unsigned_64; Amount : Natural) return Unsigned_64;'#10'   function Rotate_Left (Value : Unsigned_64; Amount : Natural) return Unsigned_64;'#10,
    '   function Rotate_Right (Value : Unsigned_64; Amount : Natural) return Unsigned_64;'#10'   pragma Import (Intrinsic, Shift_Left);'#10'   pragma Import (Intrinsic, Shift_Right);'#10,
    '   pragma Import (Intrinsic, Shift_Right_Arithmetic);'#10'   pragma Import (Intrinsic, Rotate_Left);'#10'   pragma Import (Intrinsic, Rotate_Right);'#10'end Interfaces;'#10#10'package Interfaces.C is'#10'   pragma Pure;'#10,
    '   type int is new Integer;'#10'   type short is new Short_Integer;'#10'   type long is new Integer;'#10'   type long_long is new Long_Long_Integer;'#10'   type unsigned is mod 2 ** 32;'#10,
    '   type unsigned_short is mod 2 ** 16;'#10'   type unsigned_long is mod 2 ** 32;'#10'   type unsigned_char is mod 2 ** 8;'#10'   subtype plain_char is Character;'#10'   type char is new Character;'#10,
    '   type C_float is new Float;'#10'   type double is new Long_Float;'#10'   type size_t is mod 2 ** 32;'#10'   nul : constant char := char''Val (0);'#10'   type char_array is array (size_t range <>) of aliased char;'#10,
    '   function To_C (Item : Character) return char;'#10'   function To_Ada (Item : char) return Character;'#10'   function To_C (Item : String; Append_Nul : Boolean := True) return char_array;'#10,
    '   function To_Ada (Item : char_array; Trim_Nul : Boolean := True) return String;'#10'end Interfaces.C;'#10#10'package body Interfaces.C is'#10'   function To_C (Item : Character) return char is'#10'   begin'#10,
    '      return char (Item);'#10'   end To_C;'#10'   function To_Ada (Item : char) return Character is'#10'   begin'#10'      return Character (Item);'#10'   end To_Ada;'#10,
    '   function To_C (Item : String; Append_Nul : Boolean := True) return char_array is'#10'      N : size_t := size_t (Item''Length);'#10'   begin'#10'      if Append_Nul then'#10'         declare'#10,
    '            R : char_array (0 .. N);'#10'         begin'#10'            for I in 0 .. Item''Length - 1 loop'#10'               R (size_t (I)) := char (Item (Item''First + I));'#10'            end loop;'#10,
    '            R (N) := nul;'#10'            return R;'#10'         end;'#10'      end if;'#10'      declare'#10'         R : char_array (0 .. N - 1);'#10'      begin'#10'         for I in 0 .. Item''Length - 1 loop'#10,
    '            R (size_t (I)) := char (Item (Item''First + I));'#10'         end loop;'#10'         return R;'#10'      end;'#10'   end To_C;'#10,
    '   function To_Ada (Item : char_array; Trim_Nul : Boolean := True) return String is'#10'      R : String (1 .. Item''Length);'#10'      N : Natural := 0;'#10'   begin'#10'      for I in Item''Range loop'#10,
    '         exit when Trim_Nul and Item (I) = nul;'#10'         N := N + 1;'#10'         R (N) := Character (Item (I));'#10'      end loop;'#10'      return R (1 .. N);'#10'   end To_Ada;'#10'end Interfaces.C;'#10#10,
    'package Ada.Finalization is'#10#10'   type Controlled is abstract tagged null record;'#10'   procedure Initialize (Object : in out Controlled);'#10'   procedure Adjust (Object : in out Controlled);'#10,
    '   procedure Finalize (Object : in out Controlled);'#10'   type Limited_Controlled is abstract tagged limited null record;'#10'   procedure Initialize (Object : in out Limited_Controlled);'#10,
    '   procedure Finalize (Object : in out Limited_Controlled);'#10'end Ada.Finalization;'#10#10'package body Ada.Finalization is'#10'   procedure Initialize (Object : in out Controlled) is'#10'   begin'#10'      null;'#10,
    '   end Initialize;'#10'   procedure Adjust (Object : in out Controlled) is'#10'   begin'#10'      null;'#10'   end Adjust;'#10'   procedure Finalize (Object : in out Controlled) is'#10'   begin'#10'      null;'#10'   end Finalize;'#10,
    '   procedure Initialize (Object : in out Limited_Controlled) is'#10'   begin'#10'      null;'#10'   end Initialize;'#10'   procedure Finalize (Object : in out Limited_Controlled) is'#10'   begin'#10'      null;'#10,
    '   end Finalize;'#10'end Ada.Finalization;'#10#10'package Ada.Containers is'#10'   pragma Pure;'#10'   type Hash_Type is mod 2 ** 32;'#10'   type Count_Type is range 0 .. 2 ** 31 - 1;'#10'   Capacity_Error : exception;'#10,
    'end Ada.Containers;'#10#10'generic'#10'   type Index_Type is range <>;'#10'   type Element_Type is private;'#10'   with function "=" (Left, Right : Element_Type) return Boolean is <>;'#10'package Ada.Containers.Vectors is'#10,
    '   subtype Extended_Index is Index_Type''Base range Index_Type''First - 1 .. Index_Type''Last;'#10'   No_Index : constant Extended_Index := Extended_Index''First;'#10'   type Vector is tagged private;'#10,
    '   type Cursor is private;'#10'   No_Element : constant Cursor;'#10'   function Empty_Vector return Vector;'#10'   function Length (Container : Vector) return Count_Type;'#10,
    '   function Is_Empty (Container : Vector) return Boolean;'#10'   procedure Clear (Container : in out Vector);'#10'   function Capacity (Container : Vector) return Count_Type;'#10,
    '   procedure Reserve_Capacity (Container : in out Vector; Capacity : Count_Type);'#10'   procedure Set_Length (Container : in out Vector; Length : Count_Type);'#10,
    '   function First_Index (Container : Vector) return Index_Type;'#10'   function Last_Index (Container : Vector) return Extended_Index;'#10,
    '   function Element (Container : Vector; Index : Index_Type) return Element_Type;'#10'   function First_Element (Container : Vector) return Element_Type;'#10,
    '   function Last_Element (Container : Vector) return Element_Type;'#10'   procedure Replace_Element (Container : in out Vector; Index : Index_Type; New_Item : Element_Type);'#10,
    '   procedure Append (Container : in out Vector; New_Item : Element_Type);'#10'   procedure Append (Container : in out Vector; New_Item : Element_Type; Count : Count_Type);'#10,
    '   procedure Prepend (Container : in out Vector; New_Item : Element_Type);'#10'   procedure Insert (Container : in out Vector; Before : Extended_Index; New_Item : Element_Type);'#10,
    '   procedure Delete (Container : in out Vector; Index : Extended_Index; Count : Count_Type := 1);'#10'   procedure Delete_First (Container : in out Vector; Count : Count_Type := 1);'#10,
    '   procedure Delete_Last (Container : in out Vector; Count : Count_Type := 1);'#10'   procedure Swap (Container : in out Vector; I, J : Index_Type);'#10,
    '   procedure Reverse_Elements (Container : in out Vector);'#10'   function Find_Index (Container : Vector; Item : Element_Type; Index : Index_Type := Index_Type''First) return Extended_Index;'#10,
    '   function Reverse_Find_Index (Container : Vector; Item : Element_Type; Index : Index_Type := Index_Type''Last) return Extended_Index;'#10,
    '   function Contains (Container : Vector; Item : Element_Type) return Boolean;'#10'   function Copy (Source : Vector) return Vector;'#10'   function To_Vector (Length : Count_Type) return Vector;'#10,
    '   function To_Vector (New_Item : Element_Type; Length : Count_Type) return Vector;'#10'   function "&" (Left : Vector; Right : Element_Type) return Vector;'#10,
    '   function "&" (Left, Right : Vector) return Vector;'#10'   function "=" (Left, Right : Vector) return Boolean;'#10'   function First (Container : Vector) return Cursor;'#10,
    '   function Last (Container : Vector) return Cursor;'#10'   function Next (Position : Cursor) return Cursor;'#10'   function Previous (Position : Cursor) return Cursor;'#10,
    '   procedure Next (Position : in out Cursor);'#10'   procedure Previous (Position : in out Cursor);'#10'   function Has_Element (Position : Cursor) return Boolean;'#10,
    '   function Element (Position : Cursor) return Element_Type;'#10'   function To_Index (Position : Cursor) return Extended_Index;'#10,
    '   function To_Cursor (Container : Vector; Index : Extended_Index) return Cursor;'#10'   procedure Iterate (Container : Vector; Process : access procedure (Position : Cursor));'#10'   type Element_Reference is access all Element_Type;'#10,
    '   function Reference (Container : Vector; Index : Index_Type) return Element_Reference;'#10'   function Reference (Container : Vector; Position : Cursor) return Element_Reference;'#10,
    '   function Constant_Reference (Container : Vector; Index : Index_Type) return Element_Reference;'#10'   function Constant_Reference (Container : Vector; Position : Cursor) return Element_Reference;'#10'   generic'#10,
    '      with function "<" (Left, Right : Element_Type) return Boolean is <>;'#10'   package Generic_Sorting is'#10'      function Is_Sorted (Container : Vector) return Boolean;'#10,
    '      procedure Sort (Container : in out Vector);'#10'   end Generic_Sorting;'#10'private'#10'   type Elem_Array is array (Positive range <>) of aliased Element_Type;'#10'   type Elem_Access is access Elem_Array;'#10,
    '   type Vector is tagged record'#10'      Data : Elem_Access;'#10'      Len  : Natural := 0;'#10'   end record;'#10'   type Vector_Access is access all Vector;'#10'   type Cursor is record'#10'      Data : Elem_Access;'#10,
    '      Len  : Natural := 0;'#10'      Pos  : Natural := 0;'#10'   end record;'#10'   No_Element : constant Cursor := (Data => null, Len => 0, Pos => 0);'#10'end Ada.Containers.Vectors;'#10#10,
    'package body Ada.Containers.Vectors is'#10#10'   function Pos_Of (Index : Extended_Index) return Integer is'#10'   begin'#10'      return Integer (Index) - Integer (Index_Type''First) + 1;'#10'   end Pos_Of;'#10#10,
    '   function Idx_Of (P : Integer) return Extended_Index is'#10'   begin'#10'      return Extended_Index (P - 1 + Integer (Index_Type''First));'#10'   end Idx_Of;'#10#10,
    '   procedure Grow (V : in out Vector; N : Natural) is'#10'      Cap : Natural;'#10'      D : Elem_Access;'#10'   begin'#10'      if V.Data /= null and then V.Data''Length >= N then return; end if;'#10,
    '      Cap := N + N / 2 + 8;'#10'      D := new Elem_Array (1 .. Cap);'#10'      if V.Len > 0 then'#10'         D (1 .. V.Len) := V.Data (1 .. V.Len);'#10'      end if;'#10'      V.Data := D;'#10'   end Grow;'#10#10,
    '   function Empty_Vector return Vector is'#10'      V : Vector;'#10'   begin'#10'      return V;'#10'   end Empty_Vector;'#10#10'   function Length (Container : Vector) return Count_Type is'#10'   begin'#10,
    '      return Count_Type (Container.Len);'#10'   end Length;'#10#10'   function Is_Empty (Container : Vector) return Boolean is'#10'   begin'#10'      return Container.Len = 0;'#10'   end Is_Empty;'#10#10,
    '   procedure Clear (Container : in out Vector) is'#10'   begin'#10'      Container.Len := 0;'#10'   end Clear;'#10#10'   function Capacity (Container : Vector) return Count_Type is'#10'   begin'#10,
    '      if Container.Data = null then return 0; end if;'#10'      return Count_Type (Container.Data''Length);'#10'   end Capacity;'#10#10,
    '   procedure Reserve_Capacity (Container : in out Vector; Capacity : Count_Type) is'#10'   begin'#10'      Grow (Container, Natural (Capacity));'#10'   end Reserve_Capacity;'#10#10,
    '   procedure Set_Length (Container : in out Vector; Length : Count_Type) is'#10'   begin'#10'      Grow (Container, Natural (Length));'#10'      Container.Len := Natural (Length);'#10'   end Set_Length;'#10#10,
    '   function First_Index (Container : Vector) return Index_Type is'#10'   begin'#10'      return Index_Type''First;'#10'   end First_Index;'#10#10'   function Last_Index (Container : Vector) return Extended_Index is'#10,
    '   begin'#10'      return Idx_Of (Container.Len);'#10'   end Last_Index;'#10#10'   function Element (Container : Vector; Index : Index_Type) return Element_Type is'#10'      P : constant Integer := Pos_Of (Index);'#10,
    '   begin'#10'      if P < 1 or P > Container.Len then raise Constraint_Error with "index hors du vecteur"; end if;'#10'      return Container.Data (P);'#10'   end Element;'#10#10,
    '   function First_Element (Container : Vector) return Element_Type is'#10'   begin'#10'      if Container.Len = 0 then raise Constraint_Error with "vecteur vide"; end if;'#10'      return Container.Data (1);'#10,
    '   end First_Element;'#10#10'   function Last_Element (Container : Vector) return Element_Type is'#10'   begin'#10'      if Container.Len = 0 then raise Constraint_Error with "vecteur vide"; end if;'#10,
    '      return Container.Data (Container.Len);'#10'   end Last_Element;'#10#10'   procedure Replace_Element (Container : in out Vector; Index : Index_Type; New_Item : Element_Type) is'#10,
    '      P : constant Integer := Pos_Of (Index);'#10'   begin'#10'      if P < 1 or P > Container.Len then raise Constraint_Error with "index hors du vecteur"; end if;'#10'      Container.Data (P) := New_Item;'#10,
    '   end Replace_Element;'#10#10'   procedure Append (Container : in out Vector; New_Item : Element_Type) is'#10'   begin'#10'      Grow (Container, Container.Len + 1);'#10'      Container.Len := Container.Len + 1;'#10,
    '      Container.Data (Container.Len) := New_Item;'#10'   end Append;'#10#10'   procedure Append (Container : in out Vector; New_Item : Element_Type; Count : Count_Type) is'#10'   begin'#10,
    '      for I in 1 .. Count loop'#10'         Append (Container, New_Item);'#10'      end loop;'#10'   end Append;'#10#10,
    '   procedure Insert (Container : in out Vector; Before : Extended_Index; New_Item : Element_Type) is'#10'      P : constant Integer := Pos_Of (Before);'#10'   begin'#10,
    '      if P < 1 or P > Container.Len + 1 then raise Constraint_Error with "index hors du vecteur"; end if;'#10'      Grow (Container, Container.Len + 1);'#10'      for I in reverse P .. Container.Len loop'#10,
    '         Container.Data (I + 1) := Container.Data (I);'#10'      end loop;'#10'      Container.Data (P) := New_Item;'#10'      Container.Len := Container.Len + 1;'#10'   end Insert;'#10#10,
    '   procedure Prepend (Container : in out Vector; New_Item : Element_Type) is'#10'   begin'#10'      Insert (Container, Index_Type''First, New_Item);'#10'   end Prepend;'#10#10,
    '   procedure Delete (Container : in out Vector; Index : Extended_Index; Count : Count_Type := 1) is'#10'      P : constant Integer := Pos_Of (Index);'#10'      N : Integer := Integer (Count);'#10'   begin'#10,
    '      if P < 1 or P > Container.Len + 1 then raise Constraint_Error with "index hors du vecteur"; end if;'#10'      if P + N - 1 > Container.Len then N := Container.Len - P + 1; end if;'#10,
    '      for I in P .. Container.Len - N loop'#10'         Container.Data (I) := Container.Data (I + N);'#10'      end loop;'#10'      Container.Len := Container.Len - N;'#10'   end Delete;'#10#10,
    '   procedure Delete_First (Container : in out Vector; Count : Count_Type := 1) is'#10'   begin'#10'      Delete (Container, Index_Type''First, Count);'#10'   end Delete_First;'#10#10,
    '   procedure Delete_Last (Container : in out Vector; Count : Count_Type := 1) is'#10'   begin'#10'      if Natural (Count) >= Container.Len then'#10'         Container.Len := 0;'#10'      else'#10,
    '         Container.Len := Container.Len - Natural (Count);'#10'      end if;'#10'   end Delete_Last;'#10#10'   procedure Swap (Container : in out Vector; I, J : Index_Type) is'#10'      T : Element_Type;'#10,
    '      A : constant Integer := Pos_Of (I);'#10'      B : constant Integer := Pos_Of (J);'#10'   begin'#10'      if A < 1 or A > Container.Len or B < 1 or B > Container.Len then'#10,
    '         raise Constraint_Error with "index hors du vecteur";'#10'      end if;'#10'      T := Container.Data (A);'#10'      Container.Data (A) := Container.Data (B);'#10'      Container.Data (B) := T;'#10'   end Swap;'#10#10,
    '   procedure Reverse_Elements (Container : in out Vector) is'#10'      T : Element_Type;'#10'      J : Integer;'#10'   begin'#10'      for I in 1 .. Container.Len / 2 loop'#10'         J := Container.Len - I + 1;'#10,
    '         T := Container.Data (I);'#10'         Container.Data (I) := Container.Data (J);'#10'         Container.Data (J) := T;'#10'      end loop;'#10'   end Reverse_Elements;'#10#10,
    '   function Find_Index (Container : Vector; Item : Element_Type; Index : Index_Type := Index_Type''First) return Extended_Index is'#10'   begin'#10'      for I in Pos_Of (Index) .. Container.Len loop'#10,
    '         if Container.Data (I) = Item then return Idx_Of (I); end if;'#10'      end loop;'#10'      return No_Index;'#10'   end Find_Index;'#10#10,
    '   function Reverse_Find_Index (Container : Vector; Item : Element_Type; Index : Index_Type := Index_Type''Last) return Extended_Index is'#10'      P : Integer := Pos_Of (Index);'#10'   begin'#10,
    '      if P > Container.Len then P := Container.Len; end if;'#10'      for I in reverse 1 .. P loop'#10'         if Container.Data (I) = Item then return Idx_Of (I); end if;'#10'      end loop;'#10,
    '      return No_Index;'#10'   end Reverse_Find_Index;'#10#10'   function Contains (Container : Vector; Item : Element_Type) return Boolean is'#10'   begin'#10'      return Find_Index (Container, Item) /= No_Index;'#10,
    '   end Contains;'#10#10'   function Copy (Source : Vector) return Vector is'#10'      V : Vector;'#10'   begin'#10'      Grow (V, Source.Len);'#10'      for I in 1 .. Source.Len loop'#10,
    '         V.Data (I) := Source.Data (I);'#10'      end loop;'#10'      V.Len := Source.Len;'#10'      return V;'#10'   end Copy;'#10#10'   function To_Vector (Length : Count_Type) return Vector is'#10'      V : Vector;'#10,
    '   begin'#10'      Set_Length (V, Length);'#10'      return V;'#10'   end To_Vector;'#10#10'   function To_Vector (New_Item : Element_Type; Length : Count_Type) return Vector is'#10'      V : Vector;'#10'   begin'#10,
    '      Append (V, New_Item, Length);'#10'      return V;'#10'   end To_Vector;'#10#10'   function "&" (Left : Vector; Right : Element_Type) return Vector is'#10'      V : Vector := Copy (Left);'#10'   begin'#10,
    '      Append (V, Right);'#10'      return V;'#10'   end "&";'#10#10'   function "&" (Left, Right : Vector) return Vector is'#10'      V : Vector := Copy (Left);'#10'   begin'#10'      for I in 1 .. Right.Len loop'#10,
    '         Append (V, Right.Data (I));'#10'      end loop;'#10'      return V;'#10'   end "&";'#10#10'   function "=" (Left, Right : Vector) return Boolean is'#10'   begin'#10,
    '      if Left.Len /= Right.Len then return False; end if;'#10'      for I in 1 .. Left.Len loop'#10'         if not (Left.Data (I) = Right.Data (I)) then return False; end if;'#10'      end loop;'#10,
    '      return True;'#10'   end "=";'#10#10'   function First (Container : Vector) return Cursor is'#10'   begin'#10'      if Container.Len = 0 then return No_Element; end if;'#10,
    '      return (Data => Container.Data, Len => Container.Len, Pos => 1);'#10'   end First;'#10#10'   function Last (Container : Vector) return Cursor is'#10'   begin'#10,
    '      if Container.Len = 0 then return No_Element; end if;'#10'      return (Data => Container.Data, Len => Container.Len, Pos => Container.Len);'#10'   end Last;'#10#10,
    '   function Next (Position : Cursor) return Cursor is'#10'   begin'#10'      if Position.Pos = 0 or Position.Pos >= Position.Len then return No_Element; end if;'#10,
    '      return (Data => Position.Data, Len => Position.Len, Pos => Position.Pos + 1);'#10'   end Next;'#10#10'   function Previous (Position : Cursor) return Cursor is'#10'   begin'#10,
    '      if Position.Pos <= 1 then return No_Element; end if;'#10'      return (Data => Position.Data, Len => Position.Len, Pos => Position.Pos - 1);'#10'   end Previous;'#10#10,
    '   procedure Next (Position : in out Cursor) is'#10'   begin'#10'      Position := Next (Position);'#10'   end Next;'#10#10'   procedure Previous (Position : in out Cursor) is'#10'   begin'#10,
    '      Position := Previous (Position);'#10'   end Previous;'#10#10'   function Has_Element (Position : Cursor) return Boolean is'#10'   begin'#10'      return Position.Pos > 0;'#10'   end Has_Element;'#10#10,
    '   function Element (Position : Cursor) return Element_Type is'#10'   begin'#10'      if Position.Pos = 0 then raise Constraint_Error with "curseur vide"; end if;'#10'      return Position.Data (Position.Pos);'#10,
    '   end Element;'#10#10'   function To_Index (Position : Cursor) return Extended_Index is'#10'   begin'#10'      if Position.Pos = 0 then return No_Index; end if;'#10'      return Idx_Of (Position.Pos);'#10,
    '   end To_Index;'#10#10'   function To_Cursor (Container : Vector; Index : Extended_Index) return Cursor is'#10'      P : constant Integer := Pos_Of (Index);'#10'   begin'#10,
    '      if P < 1 or P > Container.Len then return No_Element; end if;'#10'      return (Data => Container.Data, Len => Container.Len, Pos => P);'#10'   end To_Cursor;'#10#10,
    '   procedure Iterate (Container : Vector; Process : access procedure (Position : Cursor)) is'#10'      C : Cursor;'#10'   begin'#10'      for I in 1 .. Container.Len loop'#10,
    '         C := (Data => Container.Data, Len => Container.Len, Pos => I);'#10'         Process (C);'#10'      end loop;'#10'   end Iterate;'#10#10'   function Reference (Container : Vector; Index : Index_Type) return Element_Reference is'#10,
    '      P : constant Integer := Pos_Of (Index);'#10'   begin'#10'      if P < 1 or P > Container.Len then raise Constraint_Error with "index hors du vecteur"; end if;'#10'      return Container.Data (P)''Access;'#10'   end Reference;'#10#10,
    '   function Reference (Container : Vector; Position : Cursor) return Element_Reference is'#10'   begin'#10'      if Position.Pos = 0 then raise Constraint_Error with "curseur vide"; end if;'#10'      return Position.Data (Position.Pos)''Access;'#10,
    '   end Reference;'#10#10'   function Constant_Reference (Container : Vector; Index : Index_Type) return Element_Reference is'#10'   begin'#10'      return Reference (Container, Index);'#10'   end Constant_Reference;'#10#10,
    '   function Constant_Reference (Container : Vector; Position : Cursor) return Element_Reference is'#10'   begin'#10'      return Reference (Container, Position);'#10'   end Constant_Reference;'#10#10'   package body Generic_Sorting is'#10,
    '      function Is_Sorted (Container : Vector) return Boolean is'#10'      begin'#10'         for I in 2 .. Container.Len loop'#10,
    '            if Container.Data (I) < Container.Data (I - 1) then return False; end if;'#10'         end loop;'#10'         return True;'#10'      end Is_Sorted;'#10#10,
    '      procedure Sort (Container : in out Vector) is'#10'         T : Element_Type;'#10'         J : Integer;'#10'      begin'#10'         for I in 2 .. Container.Len loop'#10'            T := Container.Data (I);'#10,
    '            J := I - 1;'#10'            while J >= 1 and then T < Container.Data (J) loop'#10'               Container.Data (J + 1) := Container.Data (J);'#10'               J := J - 1;'#10'            end loop;'#10,
    '            Container.Data (J + 1) := T;'#10'         end loop;'#10'      end Sort;'#10'   end Generic_Sorting;'#10'end Ada.Containers.Vectors;'#10#10,
    'package ASCII is'#10'   pragma Pure;'#10'   NUL : constant Character := Character''Val (0);'#10'   SOH : constant Character := Character''Val (1);'#10'   STX : constant Character := Character''Val (2);'#10'   ETX : constant Character := Character''Val (3);'#10,
    '   EOT : constant Character := Character''Val (4);'#10'   ENQ : constant Character := Character''Val (5);'#10'   ACK : constant Character := Character''Val (6);'#10'   BEL : constant Character := Character''Val (7);'#10,
    '   BS  : constant Character := Character''Val (8);'#10'   HT  : constant Character := Character''Val (9);'#10'   LF  : constant Character := Character''Val (10);'#10'   VT  : constant Character := Character''Val (11);'#10,
    '   FF  : constant Character := Character''Val (12);'#10'   CR  : constant Character := Character''Val (13);'#10'   SO  : constant Character := Character''Val (14);'#10'   SI  : constant Character := Character''Val (15);'#10,
    '   DLE : constant Character := Character''Val (16);'#10'   DC1 : constant Character := Character''Val (17);'#10'   DC2 : constant Character := Character''Val (18);'#10'   DC3 : constant Character := Character''Val (19);'#10,
    '   DC4 : constant Character := Character''Val (20);'#10'   NAK : constant Character := Character''Val (21);'#10'   SYN : constant Character := Character''Val (22);'#10'   ETB : constant Character := Character''Val (23);'#10,
    '   CAN : constant Character := Character''Val (24);'#10'   EM  : constant Character := Character''Val (25);'#10'   SUB : constant Character := Character''Val (26);'#10'   ESC : constant Character := Character''Val (27);'#10,
    '   FS  : constant Character := Character''Val (28);'#10'   GS  : constant Character := Character''Val (29);'#10'   RS  : constant Character := Character''Val (30);'#10'   US  : constant Character := Character''Val (31);'#10,
    '   DEL : constant Character := Character''Val (127);'#10'   Exclam     : constant Character := ''!'';'#10'   Quotation  : constant Character := ''"'';'#10'   Sharp      : constant Character := ''#'';'#10'   Dollar     : constant Character := ''$'';'#10,
    '   Percent    : constant Character := ''%'';'#10'   Ampersand  : constant Character := ''&'';'#10'   Colon      : constant Character := '':'';'#10'   Semicolon  : constant Character := '';'';'#10'   Query      : constant Character := ''?'';'#10,
    '   At_Sign    : constant Character := ''@'';'#10'   L_Bracket  : constant Character := ''['';'#10'   Back_Slash : constant Character := ''\'';'#10'   R_Bracket  : constant Character := '']'';'#10'   Circumflex : constant Character := ''^'';'#10,
    '   Underline  : constant Character := ''_'';'#10'   Grave      : constant Character := ''`'';'#10'   L_Brace    : constant Character := ''{'';'#10'   Bar        : constant Character := ''|'';'#10'   R_Brace    : constant Character := ''}'';'#10,
    '   Tilde      : constant Character := ''~'';'#10'   LC_A : constant Character := ''a'';'#10'   LC_B : constant Character := ''b'';'#10'   LC_C : constant Character := ''c'';'#10'   LC_D : constant Character := ''d'';'#10'   LC_E : constant Character := ''e'';'#10,
    '   LC_F : constant Character := ''f'';'#10'   LC_G : constant Character := ''g'';'#10'   LC_H : constant Character := ''h'';'#10'   LC_I : constant Character := ''i'';'#10'   LC_J : constant Character := ''j'';'#10'   LC_K : constant Character := ''k'';'#10,
    '   LC_L : constant Character := ''l'';'#10'   LC_M : constant Character := ''m'';'#10'   LC_N : constant Character := ''n'';'#10'   LC_O : constant Character := ''o'';'#10'   LC_P : constant Character := ''p'';'#10'   LC_Q : constant Character := ''q'';'#10,
    '   LC_R : constant Character := ''r'';'#10'   LC_S : constant Character := ''s'';'#10'   LC_T : constant Character := ''t'';'#10'   LC_U : constant Character := ''u'';'#10'   LC_V : constant Character := ''v'';'#10'   LC_W : constant Character := ''w'';'#10,
    '   LC_X : constant Character := ''x'';'#10'   LC_Y : constant Character := ''y'';'#10'   LC_Z : constant Character := ''z'';'#10'end ASCII;'#10#10'package Interfaces.C.Strings is'#10'   type char_array_access is access all char_array;'#10'   type chars_ptr is private;'#10,
    '   type chars_ptr_array is array (size_t range <>) of aliased chars_ptr;'#10'   Null_Ptr : constant chars_ptr;'#10'   Dereference_Error : exception;'#10'   Update_Error : exception;'#10,
    '   function To_Chars_Ptr (Item : char_array_access; Nul_Check : Boolean := False) return chars_ptr;'#10'   function New_Char_Array (Chars : char_array) return chars_ptr;'#10'   function New_String (Str : String) return chars_ptr;'#10,
    '   procedure Free (Item : in out chars_ptr);'#10'   function Value (Item : chars_ptr) return char_array;'#10'   function Value (Item : chars_ptr; Length : size_t) return char_array;'#10'   function Value (Item : chars_ptr) return String;'#10,
    '   function Value (Item : chars_ptr; Length : size_t) return String;'#10'   function Strlen (Item : chars_ptr) return size_t;'#10'   procedure Update (Item : chars_ptr; Offset : size_t; Chars : char_array; Check : Boolean := True);'#10,
    '   procedure Update (Item : chars_ptr; Offset : size_t; Str : String; Check : Boolean := True);'#10'private'#10'   type chars_ptr is new Integer;'#10'   Null_Ptr : constant chars_ptr := 0;'#10'end Interfaces.C.Strings;'#10#10'with Z_Rt;'#10,
    'package body Interfaces.C.Strings is'#10'   function To_Chars_Ptr (Item : char_array_access; Nul_Check : Boolean := False) return chars_ptr is'#10'   begin'#10'      if Item = null then return Null_Ptr; end if;'#10,
    '      return chars_ptr (Integer (Item (Item''First)''Address));'#10'   end To_Chars_Ptr;'#10#10'   function New_Char_Array (Chars : char_array) return chars_ptr is'#10'      P : constant Integer := Z_Rt.Alloc (Chars''Length + 1);'#10'      N : Integer := 0;'#10,
    '   begin'#10'      for I in Chars''Range loop'#10'         exit when Chars (I) = nul;'#10'         Z_Rt.Poke_B (P + N, char''Pos (Chars (I)));'#10'         N := N + 1;'#10'      end loop;'#10'      Z_Rt.Poke_B (P + N, 0);'#10'      return chars_ptr (P);'#10,
    '   end New_Char_Array;'#10#10'   function New_String (Str : String) return chars_ptr is'#10'      P : constant Integer := Z_Rt.Alloc (Str''Length + 1);'#10'   begin'#10'      for I in 0 .. Str''Length - 1 loop'#10,
    '         Z_Rt.Poke_B (P + I, Character''Pos (Str (Str''First + I)));'#10'      end loop;'#10'      Z_Rt.Poke_B (P + Str''Length, 0);'#10'      return chars_ptr (P);'#10'   end New_String;'#10#10'   procedure Free (Item : in out chars_ptr) is'#10'   begin'#10,
    '      Item := Null_Ptr;'#10'   end Free;'#10#10'   function Strlen (Item : chars_ptr) return size_t is'#10'      N : Integer := 0;'#10'   begin'#10'      if Item = Null_Ptr then raise Dereference_Error; end if;'#10,
    '      while Z_Rt.Peek_B (Integer (Item) + N) /= 0 loop N := N + 1; end loop;'#10'      return size_t (N);'#10'   end Strlen;'#10#10'   function Value (Item : chars_ptr) return char_array is'#10'      N : constant size_t := Strlen (Item);'#10,
    '      R : char_array (0 .. N);'#10'   begin'#10'      for I in 0 .. N loop'#10'         R (I) := char''Val (Z_Rt.Peek_B (Integer (Item) + Integer (I)));'#10'      end loop;'#10'      return R;'#10'   end Value;'#10#10,
    '   function Value (Item : chars_ptr; Length : size_t) return char_array is'#10'      N : size_t := 0;'#10'   begin'#10'      if Item = Null_Ptr then raise Dereference_Error; end if;'#10,
    '      while N < Length and then Z_Rt.Peek_B (Integer (Item) + Integer (N)) /= 0 loop N := N + 1; end loop;'#10'      if N < Length then N := N + 1; end if;'#10'      declare'#10'         R : char_array (0 .. N - 1);'#10'      begin'#10,
    '         for I in R''Range loop'#10'            R (I) := char''Val (Z_Rt.Peek_B (Integer (Item) + Integer (I)));'#10'         end loop;'#10'         return R;'#10'      end;'#10'   end Value;'#10#10'   function Value (Item : chars_ptr) return String is'#10,
    '      R : String (1 .. Integer (Strlen (Item)));'#10'   begin'#10'      for I in R''Range loop'#10'         R (I) := Character''Val (Z_Rt.Peek_B (Integer (Item) + I - 1));'#10'      end loop;'#10'      return R;'#10'   end Value;'#10#10,
    '   function Value (Item : chars_ptr; Length : size_t) return String is'#10'      N : Integer := 0;'#10'   begin'#10'      if Item = Null_Ptr then raise Dereference_Error; end if;'#10,
    '      while N < Integer (Length) and then Z_Rt.Peek_B (Integer (Item) + N) /= 0 loop N := N + 1; end loop;'#10'      declare'#10'         R : String (1 .. N);'#10'      begin'#10'         for I in R''Range loop'#10,
    '            R (I) := Character''Val (Z_Rt.Peek_B (Integer (Item) + I - 1));'#10'         end loop;'#10'         return R;'#10'      end;'#10'   end Value;'#10#10,
    '   procedure Update (Item : chars_ptr; Offset : size_t; Chars : char_array; Check : Boolean := True) is'#10'   begin'#10'      if Item = Null_Ptr then raise Dereference_Error; end if;'#10'      for I in 0 .. Chars''Length - 1 loop'#10,
    '         Z_Rt.Poke_B (Integer (Item) + Integer (Offset) + I, char''Pos (Chars (Chars''First + size_t (I))));'#10'      end loop;'#10'   end Update;'#10#10'   procedure Update (Item : chars_ptr; Offset : size_t; Str : String; Check : Boolean := True) is'#10,
    '   begin'#10'      if Item = Null_Ptr then raise Dereference_Error; end if;'#10'      for I in 0 .. Str''Length - 1 loop'#10'         Z_Rt.Poke_B (Integer (Item) + Integer (Offset) + I, Character''Pos (Str (Str''First + I)));'#10'      end loop;'#10,
    '   end Update;'#10'end Interfaces.C.Strings;'#10#10'generic'#10'   type Key_Type (<>) is private;'#10'   type Element_Type (<>) is private;'#10'   with function "<" (Left, Right : Key_Type) return Boolean is <>;'#10,
    '   with function "=" (Left, Right : Element_Type) return Boolean is <>;'#10'package Ada.Containers.Indefinite_Ordered_Maps is'#10'   function Equivalent_Keys (Left, Right : Key_Type) return Boolean;'#10'   type Map is tagged private;'#10,
    '   type Cursor is private;'#10'   Empty_Map : constant Map;'#10'   No_Element : constant Cursor;'#10'   function Has_Element (Position : Cursor) return Boolean;'#10'   function "=" (Left, Right : Map) return Boolean;'#10,
    '   function Length (Container : Map) return Count_Type;'#10'   function Is_Empty (Container : Map) return Boolean;'#10'   procedure Clear (Container : in out Map);'#10'   function Key (Position : Cursor) return Key_Type;'#10,
    '   function Element (Position : Cursor) return Element_Type;'#10'   procedure Replace_Element (Container : in out Map; Position : Cursor; New_Item : Element_Type);'#10,
    '   procedure Query_Element (Position : Cursor; Process : access procedure (Key : Key_Type; Element : Element_Type));'#10'   procedure Assign (Target : in out Map; Source : Map);'#10'   function Copy (Source : Map) return Map;'#10,
    '   procedure Move (Target : in out Map; Source : in out Map);'#10'   procedure Insert (Container : in out Map; Key : Key_Type; New_Item : Element_Type;'#10'                     Position : out Cursor; Inserted : out Boolean);'#10,
    '   procedure Insert (Container : in out Map; Key : Key_Type; New_Item : Element_Type);'#10'   procedure Include (Container : in out Map; Key : Key_Type; New_Item : Element_Type);'#10,
    '   procedure Replace (Container : in out Map; Key : Key_Type; New_Item : Element_Type);'#10'   procedure Exclude (Container : in out Map; Key : Key_Type);'#10'   procedure Delete (Container : in out Map; Key : Key_Type);'#10,
    '   procedure Delete (Container : in out Map; Position : in out Cursor);'#10'   procedure Delete_First (Container : in out Map);'#10'   procedure Delete_Last (Container : in out Map);'#10'   function First (Container : Map) return Cursor;'#10,
    '   function First_Element (Container : Map) return Element_Type;'#10'   function First_Key (Container : Map) return Key_Type;'#10'   function Last (Container : Map) return Cursor;'#10'   function Last_Element (Container : Map) return Element_Type;'#10,
    '   function Last_Key (Container : Map) return Key_Type;'#10'   function Next (Position : Cursor) return Cursor;'#10'   procedure Next (Position : in out Cursor);'#10'   function Previous (Position : Cursor) return Cursor;'#10,
    '   procedure Previous (Position : in out Cursor);'#10'   function Find (Container : Map; Key : Key_Type) return Cursor;'#10'   function Element (Container : Map; Key : Key_Type) return Element_Type;'#10,
    '   function Floor (Container : Map; Key : Key_Type) return Cursor;'#10'   function Ceiling (Container : Map; Key : Key_Type) return Cursor;'#10'   function Contains (Container : Map; Key : Key_Type) return Boolean;'#10,
    '   procedure Iterate (Container : Map; Process : access procedure (Position : Cursor));'#10'   procedure Reverse_Iterate (Container : Map; Process : access procedure (Position : Cursor));'#10'private'#10'   type Key_Access is access Key_Type;'#10,
    '   type Elem_Access is access Element_Type;'#10'   type Node is record'#10'      K : Key_Access;'#10'      E : Elem_Access;'#10'   end record;'#10'   type Node_Array is array (Positive range <>) of Node;'#10'   type Node_Array_Access is access Node_Array;'#10,
    '   type Map is tagged record'#10'      Data : Node_Array_Access;'#10'      Len  : Natural := 0;'#10'   end record;'#10'   type Cursor is record'#10'      Data : Node_Array_Access;'#10'      Len  : Natural := 0;'#10'      Pos  : Natural := 0;'#10'   end record;'#10,
    '   Empty_Map : constant Map := (Data => null, Len => 0);'#10'   No_Element : constant Cursor := (Data => null, Len => 0, Pos => 0);'#10'end Ada.Containers.Indefinite_Ordered_Maps;'#10#10'package body Ada.Containers.Indefinite_Ordered_Maps is'#10#10,
    '   function Equivalent_Keys (Left, Right : Key_Type) return Boolean is'#10'   begin'#10'      return not (Left < Right) and then not (Right < Left);'#10'   end Equivalent_Keys;'#10#10,
    '   --  position de Key (Found) ou de son insertion (recherche dichotomique)'#10'   procedure Search (M : Map; Key : Key_Type; P : out Natural; Found : out Boolean) is'#10'      Lo : Natural := 1;'#10'      Hi : Natural := M.Len;'#10'      Mid : Natural;'#10,
    '   begin'#10'      Found := False;'#10'      while Lo <= Hi loop'#10'         Mid := (Lo + Hi) / 2;'#10'         if Key < M.Data (Mid).K.all then'#10'            Hi := Mid - 1;'#10'         elsif M.Data (Mid).K.all < Key then'#10'            Lo := Mid + 1;'#10,
    '         else'#10'            P := Mid;'#10'            Found := True;'#10'            return;'#10'         end if;'#10'      end loop;'#10'      P := Lo;'#10'   end Search;'#10#10'   procedure Grow (M : in out Map; N : Natural) is'#10'      D : Node_Array_Access;'#10'   begin'#10,
    '      if M.Data /= null and then M.Data''Length >= N then return; end if;'#10'      D := new Node_Array (1 .. N + N / 2 + 8);'#10'      if M.Len > 0 then'#10'         D (1 .. M.Len) := M.Data (1 .. M.Len);'#10'      end if;'#10'      M.Data := D;'#10,
    '   end Grow;'#10#10'   function Cur (M : Map; P : Natural) return Cursor is'#10'   begin'#10'      if P < 1 or P > M.Len then return No_Element; end if;'#10'      return (Data => M.Data, Len => M.Len, Pos => P);'#10'   end Cur;'#10#10,
    '   function Has_Element (Position : Cursor) return Boolean is'#10'   begin'#10'      return Position.Pos > 0;'#10'   end Has_Element;'#10#10'   function "=" (Left, Right : Map) return Boolean is'#10'   begin'#10,
    '      if Left.Len /= Right.Len then return False; end if;'#10'      for I in 1 .. Left.Len loop'#10'         if not Equivalent_Keys (Left.Data (I).K.all, Right.Data (I).K.all) then return False; end if;'#10,
    '         if not (Left.Data (I).E.all = Right.Data (I).E.all) then return False; end if;'#10'      end loop;'#10'      return True;'#10'   end "=";'#10#10'   function Length (Container : Map) return Count_Type is'#10'   begin'#10,
    '      return Count_Type (Container.Len);'#10'   end Length;'#10#10'   function Is_Empty (Container : Map) return Boolean is'#10'   begin'#10'      return Container.Len = 0;'#10'   end Is_Empty;'#10#10'   procedure Clear (Container : in out Map) is'#10'   begin'#10,
    '      Container.Data := null;'#10'      Container.Len := 0;'#10'   end Clear;'#10#10'   function Key (Position : Cursor) return Key_Type is'#10'   begin'#10'      if Position.Pos = 0 then raise Constraint_Error with "curseur vide"; end if;'#10,
    '      return Position.Data (Position.Pos).K.all;'#10'   end Key;'#10#10'   function Element (Position : Cursor) return Element_Type is'#10'   begin'#10'      if Position.Pos = 0 then raise Constraint_Error with "curseur vide"; end if;'#10,
    '      return Position.Data (Position.Pos).E.all;'#10'   end Element;'#10#10'   procedure Replace_Element (Container : in out Map; Position : Cursor; New_Item : Element_Type) is'#10'   begin'#10,
    '      if Position.Pos = 0 then raise Constraint_Error with "curseur vide"; end if;'#10'      Position.Data (Position.Pos).E := new Element_Type''(New_Item);'#10'   end Replace_Element;'#10#10,
    '   procedure Query_Element (Position : Cursor; Process : access procedure (Key : Key_Type; Element : Element_Type)) is'#10'   begin'#10'      if Position.Pos = 0 then raise Constraint_Error with "curseur vide"; end if;'#10,
    '      Process (Position.Data (Position.Pos).K.all, Position.Data (Position.Pos).E.all);'#10'   end Query_Element;'#10#10'   function Copy (Source : Map) return Map is'#10'      R : Map;'#10'   begin'#10'      if Source.Len > 0 then'#10,
    '         Grow (R, Source.Len);'#10'         R.Data (1 .. Source.Len) := Source.Data (1 .. Source.Len);'#10'         R.Len := Source.Len;'#10'      end if;'#10'      return R;'#10'   end Copy;'#10#10'   procedure Assign (Target : in out Map; Source : Map) is'#10,
    '   begin'#10'      Target := Copy (Source);'#10'   end Assign;'#10#10'   procedure Move (Target : in out Map; Source : in out Map) is'#10'   begin'#10'      Target := Source;'#10'      Source.Data := null;'#10'      Source.Len := 0;'#10'   end Move;'#10#10,
    '   procedure Insert (Container : in out Map; Key : Key_Type; New_Item : Element_Type;'#10'                     Position : out Cursor; Inserted : out Boolean) is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10,
    '      Search (Container, Key, P, Found);'#10'      if Found then'#10'         Inserted := False;'#10'         Position := Cur (Container, P);'#10'         return;'#10'      end if;'#10'      Grow (Container, Container.Len + 1);'#10,
    '      for I in reverse P .. Container.Len loop'#10'         Container.Data (I + 1) := Container.Data (I);'#10'      end loop;'#10'      Container.Data (P) := (K => new Key_Type''(Key), E => new Element_Type''(New_Item));'#10,
    '      Container.Len := Container.Len + 1;'#10'      Inserted := True;'#10'      Position := Cur (Container, P);'#10'   end Insert;'#10#10'   procedure Insert (Container : in out Map; Key : Key_Type; New_Item : Element_Type) is'#10'      C : Cursor;'#10,
    '      Ok : Boolean;'#10'   begin'#10'      Insert (Container, Key, New_Item, C, Ok);'#10'      if not Ok then raise Constraint_Error with "cle deja presente"; end if;'#10'   end Insert;'#10#10,
    '   procedure Include (Container : in out Map; Key : Key_Type; New_Item : Element_Type) is'#10'      C : Cursor;'#10'      Ok : Boolean;'#10'   begin'#10'      Insert (Container, Key, New_Item, C, Ok);'#10'      if not Ok then'#10,
    '         Container.Data (C.Pos) := (K => new Key_Type''(Key), E => new Element_Type''(New_Item));'#10'      end if;'#10'   end Include;'#10#10'   procedure Replace (Container : in out Map; Key : Key_Type; New_Item : Element_Type) is'#10'      P : Natural;'#10,
    '      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10'      if not Found then raise Constraint_Error with "cle absente"; end if;'#10'      Container.Data (P) := (K => new Key_Type''(Key), E => new Element_Type''(New_Item));'#10,
    '   end Replace;'#10#10'   procedure Remove (Container : in out Map; P : Natural) is'#10'   begin'#10'      for I in P .. Container.Len - 1 loop'#10'         Container.Data (I) := Container.Data (I + 1);'#10'      end loop;'#10,
    '      Container.Len := Container.Len - 1;'#10'   end Remove;'#10#10'   procedure Exclude (Container : in out Map; Key : Key_Type) is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10,
    '      if Found then Remove (Container, P); end if;'#10'   end Exclude;'#10#10'   procedure Delete (Container : in out Map; Key : Key_Type) is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10,
    '      if not Found then raise Constraint_Error with "cle absente"; end if;'#10'      Remove (Container, P);'#10'   end Delete;'#10#10'   procedure Delete (Container : in out Map; Position : in out Cursor) is'#10'   begin'#10,
    '      if Position.Pos = 0 then raise Constraint_Error with "curseur vide"; end if;'#10'      Remove (Container, Position.Pos);'#10'      Position := No_Element;'#10'   end Delete;'#10#10'   procedure Delete_First (Container : in out Map) is'#10'   begin'#10,
    '      if Container.Len > 0 then Remove (Container, 1); end if;'#10'   end Delete_First;'#10#10'   procedure Delete_Last (Container : in out Map) is'#10'   begin'#10'      if Container.Len > 0 then Container.Len := Container.Len - 1; end if;'#10,
    '   end Delete_Last;'#10#10'   function First (Container : Map) return Cursor is'#10'   begin'#10'      return Cur (Container, 1);'#10'   end First;'#10#10'   function First_Element (Container : Map) return Element_Type is'#10'   begin'#10,
    '      if Container.Len = 0 then raise Constraint_Error with "table vide"; end if;'#10'      return Container.Data (1).E.all;'#10'   end First_Element;'#10#10'   function First_Key (Container : Map) return Key_Type is'#10'   begin'#10,
    '      if Container.Len = 0 then raise Constraint_Error with "table vide"; end if;'#10'      return Container.Data (1).K.all;'#10'   end First_Key;'#10#10'   function Last (Container : Map) return Cursor is'#10'   begin'#10,
    '      return Cur (Container, Container.Len);'#10'   end Last;'#10#10'   function Last_Element (Container : Map) return Element_Type is'#10'   begin'#10'      if Container.Len = 0 then raise Constraint_Error with "table vide"; end if;'#10,
    '      return Container.Data (Container.Len).E.all;'#10'   end Last_Element;'#10#10'   function Last_Key (Container : Map) return Key_Type is'#10'   begin'#10'      if Container.Len = 0 then raise Constraint_Error with "table vide"; end if;'#10,
    '      return Container.Data (Container.Len).K.all;'#10'   end Last_Key;'#10#10'   function Next (Position : Cursor) return Cursor is'#10'   begin'#10'      if Position.Pos = 0 or Position.Pos >= Position.Len then return No_Element; end if;'#10,
    '      return (Data => Position.Data, Len => Position.Len, Pos => Position.Pos + 1);'#10'   end Next;'#10#10'   procedure Next (Position : in out Cursor) is'#10'   begin'#10'      Position := Next (Position);'#10'   end Next;'#10#10,
    '   function Previous (Position : Cursor) return Cursor is'#10'   begin'#10'      if Position.Pos <= 1 then return No_Element; end if;'#10'      return (Data => Position.Data, Len => Position.Len, Pos => Position.Pos - 1);'#10'   end Previous;'#10#10,
    '   procedure Previous (Position : in out Cursor) is'#10'   begin'#10'      Position := Previous (Position);'#10'   end Previous;'#10#10'   function Find (Container : Map; Key : Key_Type) return Cursor is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10,
    '      Search (Container, Key, P, Found);'#10'      if not Found then return No_Element; end if;'#10'      return Cur (Container, P);'#10'   end Find;'#10#10'   function Element (Container : Map; Key : Key_Type) return Element_Type is'#10'      P : Natural;'#10,
    '      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10'      if not Found then raise Constraint_Error with "cle absente"; end if;'#10'      return Container.Data (P).E.all;'#10'   end Element;'#10#10,
    '   function Floor (Container : Map; Key : Key_Type) return Cursor is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10'      if Found then return Cur (Container, P); end if;'#10,
    '      return Cur (Container, P - 1);'#10'   end Floor;'#10#10'   function Ceiling (Container : Map; Key : Key_Type) return Cursor is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10,
    '      return Cur (Container, P);'#10'   end Ceiling;'#10#10'   function Contains (Container : Map; Key : Key_Type) return Boolean is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10'      return Found;'#10,
    '   end Contains;'#10#10'   procedure Iterate (Container : Map; Process : access procedure (Position : Cursor)) is'#10'   begin'#10'      for I in 1 .. Container.Len loop'#10'         Process (Cur (Container, I));'#10'      end loop;'#10'   end Iterate;'#10#10,
    '   procedure Reverse_Iterate (Container : Map; Process : access procedure (Position : Cursor)) is'#10'   begin'#10'      for I in reverse 1 .. Container.Len loop'#10'         Process (Cur (Container, I));'#10'      end loop;'#10'   end Reverse_Iterate;'#10,
    'end Ada.Containers.Indefinite_Ordered_Maps;'#10#10'generic'#10'   type Key_Type is private;'#10'   type Element_Type is private;'#10'   with function "<" (Left, Right : Key_Type) return Boolean is <>;'#10,
    '   with function "=" (Left, Right : Element_Type) return Boolean is <>;'#10'package Ada.Containers.Ordered_Maps is'#10'   function Equivalent_Keys (Left, Right : Key_Type) return Boolean;'#10'   type Map is tagged private;'#10'   type Cursor is private;'#10,
    '   Empty_Map : constant Map;'#10'   No_Element : constant Cursor;'#10'   function Has_Element (Position : Cursor) return Boolean;'#10'   function "=" (Left, Right : Map) return Boolean;'#10'   function Length (Container : Map) return Count_Type;'#10,
    '   function Is_Empty (Container : Map) return Boolean;'#10'   procedure Clear (Container : in out Map);'#10'   function Key (Position : Cursor) return Key_Type;'#10'   function Element (Position : Cursor) return Element_Type;'#10,
    '   procedure Replace_Element (Container : in out Map; Position : Cursor; New_Item : Element_Type);'#10'   procedure Query_Element (Position : Cursor; Process : access procedure (Key : Key_Type; Element : Element_Type));'#10,
    '   procedure Assign (Target : in out Map; Source : Map);'#10'   function Copy (Source : Map) return Map;'#10'   procedure Move (Target : in out Map; Source : in out Map);'#10,
    '   procedure Insert (Container : in out Map; Key : Key_Type; New_Item : Element_Type;'#10'                     Position : out Cursor; Inserted : out Boolean);'#10,
    '   procedure Insert (Container : in out Map; Key : Key_Type; New_Item : Element_Type);'#10'   procedure Include (Container : in out Map; Key : Key_Type; New_Item : Element_Type);'#10,
    '   procedure Replace (Container : in out Map; Key : Key_Type; New_Item : Element_Type);'#10'   procedure Exclude (Container : in out Map; Key : Key_Type);'#10'   procedure Delete (Container : in out Map; Key : Key_Type);'#10,
    '   procedure Delete (Container : in out Map; Position : in out Cursor);'#10'   procedure Delete_First (Container : in out Map);'#10'   procedure Delete_Last (Container : in out Map);'#10'   function First (Container : Map) return Cursor;'#10,
    '   function First_Element (Container : Map) return Element_Type;'#10'   function First_Key (Container : Map) return Key_Type;'#10'   function Last (Container : Map) return Cursor;'#10'   function Last_Element (Container : Map) return Element_Type;'#10,
    '   function Last_Key (Container : Map) return Key_Type;'#10'   function Next (Position : Cursor) return Cursor;'#10'   procedure Next (Position : in out Cursor);'#10'   function Previous (Position : Cursor) return Cursor;'#10,
    '   procedure Previous (Position : in out Cursor);'#10'   function Find (Container : Map; Key : Key_Type) return Cursor;'#10'   function Element (Container : Map; Key : Key_Type) return Element_Type;'#10,
    '   function Floor (Container : Map; Key : Key_Type) return Cursor;'#10'   function Ceiling (Container : Map; Key : Key_Type) return Cursor;'#10'   function Contains (Container : Map; Key : Key_Type) return Boolean;'#10,
    '   procedure Iterate (Container : Map; Process : access procedure (Position : Cursor));'#10'   procedure Reverse_Iterate (Container : Map; Process : access procedure (Position : Cursor));'#10'private'#10'   type Key_Access is access Key_Type;'#10,
    '   type Elem_Access is access Element_Type;'#10'   type Node is record'#10'      K : Key_Access;'#10'      E : Elem_Access;'#10'   end record;'#10'   type Node_Array is array (Positive range <>) of Node;'#10'   type Node_Array_Access is access Node_Array;'#10,
    '   type Map is tagged record'#10'      Data : Node_Array_Access;'#10'      Len  : Natural := 0;'#10'   end record;'#10'   type Cursor is record'#10'      Data : Node_Array_Access;'#10'      Len  : Natural := 0;'#10'      Pos  : Natural := 0;'#10'   end record;'#10,
    '   Empty_Map : constant Map := (Data => null, Len => 0);'#10'   No_Element : constant Cursor := (Data => null, Len => 0, Pos => 0);'#10'end Ada.Containers.Ordered_Maps;'#10#10'package body Ada.Containers.Ordered_Maps is'#10#10,
    '   function Equivalent_Keys (Left, Right : Key_Type) return Boolean is'#10'   begin'#10'      return not (Left < Right) and then not (Right < Left);'#10'   end Equivalent_Keys;'#10#10,
    '   --  position de Key (Found) ou de son insertion (recherche dichotomique)'#10'   procedure Search (M : Map; Key : Key_Type; P : out Natural; Found : out Boolean) is'#10'      Lo : Natural := 1;'#10'      Hi : Natural := M.Len;'#10'      Mid : Natural;'#10,
    '   begin'#10'      Found := False;'#10'      while Lo <= Hi loop'#10'         Mid := (Lo + Hi) / 2;'#10'         if Key < M.Data (Mid).K.all then'#10'            Hi := Mid - 1;'#10'         elsif M.Data (Mid).K.all < Key then'#10'            Lo := Mid + 1;'#10,
    '         else'#10'            P := Mid;'#10'            Found := True;'#10'            return;'#10'         end if;'#10'      end loop;'#10'      P := Lo;'#10'   end Search;'#10#10'   procedure Grow (M : in out Map; N : Natural) is'#10'      D : Node_Array_Access;'#10'   begin'#10,
    '      if M.Data /= null and then M.Data''Length >= N then return; end if;'#10'      D := new Node_Array (1 .. N + N / 2 + 8);'#10'      if M.Len > 0 then'#10'         D (1 .. M.Len) := M.Data (1 .. M.Len);'#10'      end if;'#10'      M.Data := D;'#10,
    '   end Grow;'#10#10'   function Cur (M : Map; P : Natural) return Cursor is'#10'   begin'#10'      if P < 1 or P > M.Len then return No_Element; end if;'#10'      return (Data => M.Data, Len => M.Len, Pos => P);'#10'   end Cur;'#10#10,
    '   function Has_Element (Position : Cursor) return Boolean is'#10'   begin'#10'      return Position.Pos > 0;'#10'   end Has_Element;'#10#10'   function "=" (Left, Right : Map) return Boolean is'#10'   begin'#10,
    '      if Left.Len /= Right.Len then return False; end if;'#10'      for I in 1 .. Left.Len loop'#10'         if not Equivalent_Keys (Left.Data (I).K.all, Right.Data (I).K.all) then return False; end if;'#10,
    '         if not (Left.Data (I).E.all = Right.Data (I).E.all) then return False; end if;'#10'      end loop;'#10'      return True;'#10'   end "=";'#10#10'   function Length (Container : Map) return Count_Type is'#10'   begin'#10,
    '      return Count_Type (Container.Len);'#10'   end Length;'#10#10'   function Is_Empty (Container : Map) return Boolean is'#10'   begin'#10'      return Container.Len = 0;'#10'   end Is_Empty;'#10#10'   procedure Clear (Container : in out Map) is'#10'   begin'#10,
    '      Container.Data := null;'#10'      Container.Len := 0;'#10'   end Clear;'#10#10'   function Key (Position : Cursor) return Key_Type is'#10'   begin'#10'      if Position.Pos = 0 then raise Constraint_Error with "curseur vide"; end if;'#10,
    '      return Position.Data (Position.Pos).K.all;'#10'   end Key;'#10#10'   function Element (Position : Cursor) return Element_Type is'#10'   begin'#10'      if Position.Pos = 0 then raise Constraint_Error with "curseur vide"; end if;'#10,
    '      return Position.Data (Position.Pos).E.all;'#10'   end Element;'#10#10'   procedure Replace_Element (Container : in out Map; Position : Cursor; New_Item : Element_Type) is'#10'   begin'#10,
    '      if Position.Pos = 0 then raise Constraint_Error with "curseur vide"; end if;'#10'      Position.Data (Position.Pos).E := new Element_Type''(New_Item);'#10'   end Replace_Element;'#10#10,
    '   procedure Query_Element (Position : Cursor; Process : access procedure (Key : Key_Type; Element : Element_Type)) is'#10'   begin'#10'      if Position.Pos = 0 then raise Constraint_Error with "curseur vide"; end if;'#10,
    '      Process (Position.Data (Position.Pos).K.all, Position.Data (Position.Pos).E.all);'#10'   end Query_Element;'#10#10'   function Copy (Source : Map) return Map is'#10'      R : Map;'#10'   begin'#10'      if Source.Len > 0 then'#10,
    '         Grow (R, Source.Len);'#10'         R.Data (1 .. Source.Len) := Source.Data (1 .. Source.Len);'#10'         R.Len := Source.Len;'#10'      end if;'#10'      return R;'#10'   end Copy;'#10#10'   procedure Assign (Target : in out Map; Source : Map) is'#10,
    '   begin'#10'      Target := Copy (Source);'#10'   end Assign;'#10#10'   procedure Move (Target : in out Map; Source : in out Map) is'#10'   begin'#10'      Target := Source;'#10'      Source.Data := null;'#10'      Source.Len := 0;'#10'   end Move;'#10#10,
    '   procedure Insert (Container : in out Map; Key : Key_Type; New_Item : Element_Type;'#10'                     Position : out Cursor; Inserted : out Boolean) is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10,
    '      Search (Container, Key, P, Found);'#10'      if Found then'#10'         Inserted := False;'#10'         Position := Cur (Container, P);'#10'         return;'#10'      end if;'#10'      Grow (Container, Container.Len + 1);'#10,
    '      for I in reverse P .. Container.Len loop'#10'         Container.Data (I + 1) := Container.Data (I);'#10'      end loop;'#10'      Container.Data (P) := (K => new Key_Type''(Key), E => new Element_Type''(New_Item));'#10,
    '      Container.Len := Container.Len + 1;'#10'      Inserted := True;'#10'      Position := Cur (Container, P);'#10'   end Insert;'#10#10'   procedure Insert (Container : in out Map; Key : Key_Type; New_Item : Element_Type) is'#10'      C : Cursor;'#10,
    '      Ok : Boolean;'#10'   begin'#10'      Insert (Container, Key, New_Item, C, Ok);'#10'      if not Ok then raise Constraint_Error with "cle deja presente"; end if;'#10'   end Insert;'#10#10,
    '   procedure Include (Container : in out Map; Key : Key_Type; New_Item : Element_Type) is'#10'      C : Cursor;'#10'      Ok : Boolean;'#10'   begin'#10'      Insert (Container, Key, New_Item, C, Ok);'#10'      if not Ok then'#10,
    '         Container.Data (C.Pos) := (K => new Key_Type''(Key), E => new Element_Type''(New_Item));'#10'      end if;'#10'   end Include;'#10#10'   procedure Replace (Container : in out Map; Key : Key_Type; New_Item : Element_Type) is'#10'      P : Natural;'#10,
    '      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10'      if not Found then raise Constraint_Error with "cle absente"; end if;'#10'      Container.Data (P) := (K => new Key_Type''(Key), E => new Element_Type''(New_Item));'#10,
    '   end Replace;'#10#10'   procedure Remove (Container : in out Map; P : Natural) is'#10'   begin'#10'      for I in P .. Container.Len - 1 loop'#10'         Container.Data (I) := Container.Data (I + 1);'#10'      end loop;'#10,
    '      Container.Len := Container.Len - 1;'#10'   end Remove;'#10#10'   procedure Exclude (Container : in out Map; Key : Key_Type) is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10,
    '      if Found then Remove (Container, P); end if;'#10'   end Exclude;'#10#10'   procedure Delete (Container : in out Map; Key : Key_Type) is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10,
    '      if not Found then raise Constraint_Error with "cle absente"; end if;'#10'      Remove (Container, P);'#10'   end Delete;'#10#10'   procedure Delete (Container : in out Map; Position : in out Cursor) is'#10'   begin'#10,
    '      if Position.Pos = 0 then raise Constraint_Error with "curseur vide"; end if;'#10'      Remove (Container, Position.Pos);'#10'      Position := No_Element;'#10'   end Delete;'#10#10'   procedure Delete_First (Container : in out Map) is'#10'   begin'#10,
    '      if Container.Len > 0 then Remove (Container, 1); end if;'#10'   end Delete_First;'#10#10'   procedure Delete_Last (Container : in out Map) is'#10'   begin'#10'      if Container.Len > 0 then Container.Len := Container.Len - 1; end if;'#10,
    '   end Delete_Last;'#10#10'   function First (Container : Map) return Cursor is'#10'   begin'#10'      return Cur (Container, 1);'#10'   end First;'#10#10'   function First_Element (Container : Map) return Element_Type is'#10'   begin'#10,
    '      if Container.Len = 0 then raise Constraint_Error with "table vide"; end if;'#10'      return Container.Data (1).E.all;'#10'   end First_Element;'#10#10'   function First_Key (Container : Map) return Key_Type is'#10'   begin'#10,
    '      if Container.Len = 0 then raise Constraint_Error with "table vide"; end if;'#10'      return Container.Data (1).K.all;'#10'   end First_Key;'#10#10'   function Last (Container : Map) return Cursor is'#10'   begin'#10,
    '      return Cur (Container, Container.Len);'#10'   end Last;'#10#10'   function Last_Element (Container : Map) return Element_Type is'#10'   begin'#10'      if Container.Len = 0 then raise Constraint_Error with "table vide"; end if;'#10,
    '      return Container.Data (Container.Len).E.all;'#10'   end Last_Element;'#10#10'   function Last_Key (Container : Map) return Key_Type is'#10'   begin'#10'      if Container.Len = 0 then raise Constraint_Error with "table vide"; end if;'#10,
    '      return Container.Data (Container.Len).K.all;'#10'   end Last_Key;'#10#10'   function Next (Position : Cursor) return Cursor is'#10'   begin'#10'      if Position.Pos = 0 or Position.Pos >= Position.Len then return No_Element; end if;'#10,
    '      return (Data => Position.Data, Len => Position.Len, Pos => Position.Pos + 1);'#10'   end Next;'#10#10'   procedure Next (Position : in out Cursor) is'#10'   begin'#10'      Position := Next (Position);'#10'   end Next;'#10#10,
    '   function Previous (Position : Cursor) return Cursor is'#10'   begin'#10'      if Position.Pos <= 1 then return No_Element; end if;'#10'      return (Data => Position.Data, Len => Position.Len, Pos => Position.Pos - 1);'#10'   end Previous;'#10#10,
    '   procedure Previous (Position : in out Cursor) is'#10'   begin'#10'      Position := Previous (Position);'#10'   end Previous;'#10#10'   function Find (Container : Map; Key : Key_Type) return Cursor is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10,
    '      Search (Container, Key, P, Found);'#10'      if not Found then return No_Element; end if;'#10'      return Cur (Container, P);'#10'   end Find;'#10#10'   function Element (Container : Map; Key : Key_Type) return Element_Type is'#10'      P : Natural;'#10,
    '      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10'      if not Found then raise Constraint_Error with "cle absente"; end if;'#10'      return Container.Data (P).E.all;'#10'   end Element;'#10#10,
    '   function Floor (Container : Map; Key : Key_Type) return Cursor is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10'      if Found then return Cur (Container, P); end if;'#10,
    '      return Cur (Container, P - 1);'#10'   end Floor;'#10#10'   function Ceiling (Container : Map; Key : Key_Type) return Cursor is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10,
    '      return Cur (Container, P);'#10'   end Ceiling;'#10#10'   function Contains (Container : Map; Key : Key_Type) return Boolean is'#10'      P : Natural;'#10'      Found : Boolean;'#10'   begin'#10'      Search (Container, Key, P, Found);'#10'      return Found;'#10,
    '   end Contains;'#10#10'   procedure Iterate (Container : Map; Process : access procedure (Position : Cursor)) is'#10'   begin'#10'      for I in 1 .. Container.Len loop'#10'         Process (Cur (Container, I));'#10'      end loop;'#10'   end Iterate;'#10#10,
    '   procedure Reverse_Iterate (Container : Map; Process : access procedure (Position : Cursor)) is'#10'   begin'#10'      for I in reverse 1 .. Container.Len loop'#10'         Process (Cur (Container, I));'#10'      end loop;'#10'   end Reverse_Iterate;'#10,
    'end Ada.Containers.Ordered_Maps;'#10#10'with Ada.IO_Exceptions;'#10'package Ada.Directories is'#10'   function Current_Directory return String;'#10'   procedure Set_Directory (Directory : String);'#10,
    '   procedure Create_Directory (New_Directory : String; Form : String := "");'#10'   procedure Delete_Directory (Directory : String);'#10'   procedure Create_Path (New_Directory : String; Form : String := "");'#10,
    '   procedure Delete_Tree (Directory : String);'#10'   procedure Delete_File (Name : String);'#10'   procedure Rename (Old_Name, New_Name : String);'#10'   procedure Copy_File (Source_Name, Target_Name : String; Form : String := "");'#10,
    '   function Full_Name (Name : String) return String;'#10'   function Simple_Name (Name : String) return String;'#10'   function Containing_Directory (Name : String) return String;'#10'   function Extension (Name : String) return String;'#10,
    '   function Base_Name (Name : String) return String;'#10'   function Compose (Containing_Directory : String := ""; Name : String; Extension : String := "") return String;'#10'   type File_Kind is (Directory, Ordinary_File, Special_File);'#10,
    '   type File_Size is range 0 .. Long_Long_Integer''Last;'#10'   function Exists (Name : String) return Boolean;'#10'   function Kind (Name : String) return File_Kind;'#10'   function Size (Name : String) return File_Size;'#10,
    '   type Directory_Entry_Type is limited private;'#10'   type Filter_Type is array (File_Kind) of Boolean;'#10'   type Search_Type is limited private;'#10'   procedure Start_Search (Search : in out Search_Type; Directory : String; Pattern : String;'#10,
    '                           Filter : Filter_Type := (others => True));'#10'   procedure End_Search (Search : in out Search_Type);'#10'   function More_Entries (Search : Search_Type) return Boolean;'#10,
    '   procedure Get_Next_Entry (Search : in out Search_Type; Directory_Entry : out Directory_Entry_Type);'#10'   function Simple_Name (Directory_Entry : Directory_Entry_Type) return String;'#10,
    '   function Full_Name (Directory_Entry : Directory_Entry_Type) return String;'#10'   function Kind (Directory_Entry : Directory_Entry_Type) return File_Kind;'#10'   function Size (Directory_Entry : Directory_Entry_Type) return File_Size;'#10,
    '   Status_Error : exception renames Ada.IO_Exceptions.Status_Error;'#10'   Name_Error   : exception renames Ada.IO_Exceptions.Name_Error;'#10'   Use_Error    : exception renames Ada.IO_Exceptions.Use_Error;'#10,
    '   Device_Error : exception renames Ada.IO_Exceptions.Device_Error;'#10'private'#10'   type Str_Access is access String;'#10'   type Entry_Rec;'#10'   type Entry_Ptr is access Entry_Rec;'#10'   type Entry_Rec is record'#10'      Name : Str_Access;'#10,
    '      K    : File_Kind := Ordinary_File;'#10'      Sz   : Long_Long_Integer := 0;'#10'      Next : Entry_Ptr;'#10'   end record;'#10'   type Directory_Entry_Type is record'#10'      Name  : Str_Access;'#10'      Dir   : Str_Access;'#10,
    '      K     : File_Kind := Ordinary_File;'#10'      Sz    : Long_Long_Integer := 0;'#10'      Valid : Boolean := False;'#10'   end record;'#10'   type Search_Type is record'#10'      Dir   : Str_Access;'#10'      First : Entry_Ptr;'#10'      Cur   : Entry_Ptr;'#10,
    '      Last  : Entry_Ptr;'#10'      Open  : Boolean := False;'#10'   end record;'#10'end Ada.Directories;'#10#10'with Z_Rt;'#10'package body Ada.Directories is'#10'   use Z_Rt;'#10#10'#if OS2 then'#10,
    '   function DosFindFirst (Spec, PH, Attr, Buf, Cb, PCnt, Level : Integer) return Integer;'#10'   pragma Import (C, DosFindFirst, "DOSCALLS.DosFindFirst");'#10'   function DosFindNext (H, Buf, Cb, PCnt : Integer) return Integer;'#10,
    '   pragma Import (C, DosFindNext, "DOSCALLS.DosFindNext");'#10'   function DosFindClose (H : Integer) return Integer;'#10'   pragma Import (C, DosFindClose, "DOSCALLS.DosFindClose");'#10,
    '   function DosQueryPathInfo (Nm, Level, Buf, Cb : Integer) return Integer;'#10'   pragma Import (C, DosQueryPathInfo, "DOSCALLS.DosQueryPathInfo");'#10'   function DosQueryCurrentDisk (PD, PL : Integer) return Integer;'#10,
    '   pragma Import (C, DosQueryCurrentDisk, "DOSCALLS.DosQueryCurrentDisk");'#10'   function DosQueryCurrentDir (D, Buf, PCb : Integer) return Integer;'#10'   pragma Import (C, DosQueryCurrentDir, "DOSCALLS.DosQueryCurrentDir");'#10,
    '   function DosSetDefaultDisk (D : Integer) return Integer;'#10'   pragma Import (C, DosSetDefaultDisk, "DOSCALLS.DosSetDefaultDisk");'#10'   function DosSetCurrentDir (Nm : Integer) return Integer;'#10,
    '   pragma Import (C, DosSetCurrentDir, "DOSCALLS.DosSetCurrentDir");'#10'   function DosCreateDir (Nm, Ea : Integer) return Integer;'#10'   pragma Import (C, DosCreateDir, "DOSCALLS.DosCreateDir");'#10,
    '   function DosDeleteDir (Nm : Integer) return Integer;'#10'   pragma Import (C, DosDeleteDir, "DOSCALLS.DosDeleteDir");'#10'#end if;'#10'#if WIN32 then'#10'   function FindFirstFileA (Spec, Data : Integer) return Integer;'#10,
    '   pragma Import (Stdcall, FindFirstFileA, "KERNEL32.FindFirstFileA");'#10'   function FindNextFileA (H, Data : Integer) return Integer;'#10'   pragma Import (Stdcall, FindNextFileA, "KERNEL32.FindNextFileA");'#10,
    '   function FindClose (H : Integer) return Integer;'#10'   pragma Import (Stdcall, FindClose, "KERNEL32.FindClose");'#10'   function GetFileAttributesA (Nm : Integer) return Integer;'#10,
    '   pragma Import (Stdcall, GetFileAttributesA, "KERNEL32.GetFileAttributesA");'#10'   function GetCurrentDirectoryA (N, Buf : Integer) return Integer;'#10'   pragma Import (Stdcall, GetCurrentDirectoryA, "KERNEL32.GetCurrentDirectoryA");'#10,
    '   function SetCurrentDirectoryA (Nm : Integer) return Integer;'#10'   pragma Import (Stdcall, SetCurrentDirectoryA, "KERNEL32.SetCurrentDirectoryA");'#10'   function CreateDirectoryA (Nm, Sec : Integer) return Integer;'#10,
    '   pragma Import (Stdcall, CreateDirectoryA, "KERNEL32.CreateDirectoryA");'#10'   function RemoveDirectoryA (Nm : Integer) return Integer;'#10'   pragma Import (Stdcall, RemoveDirectoryA, "KERNEL32.RemoveDirectoryA");'#10'#end if;'#10'#if DOS then'#10,
    '   Regs : array (0 .. 9) of Integer;'#10'   procedure SetRW (K, V : Integer) is'#10'   begin'#10'      Poke_W (Integer (Regs''Address) + 2 * K, V);'#10'   end SetRW;'#10'   function RW (K : Integer) return Integer is'#10'   begin'#10,
    '      return Peek_W (Integer (Regs''Address) + 2 * K);'#10'   end RW;'#10'   function Int21 (AX, BX, CX, DX, P, KO, KS : Integer) return Boolean is'#10'      Ds : constant Integer := Shr (Startup_Addr (0), 16);'#10'   begin'#10,
    '      SetRW (0, AX); SetRW (1, BX); SetRW (2, CX); SetRW (3, DX);'#10'      SetRW (4, 0); SetRW (5, 0); SetRW (6, Ds); SetRW (7, Ds);'#10'      if KO >= 0 then'#10'         SetRW (KO, P mod 65536);'#10'         SetRW (KS, Shr (P, 16));'#10'      end if;'#10,
    '      Intr (16#21#, Integer (Regs''Address));'#10'      return RW (8) mod 2 = 0;'#10'   end Int21;'#10'#end if;'#10#10'   Buf : String (1 .. 600);'#10#10'   procedure To_Z (S : String) is'#10'   begin'#10'      for I in S''Range loop'#10,
    '         Buf (I - S''First + 1) := S (I);'#10'      end loop;'#10'      Buf (S''Length + 1) := Character''Val (0);'#10'   end To_Z;'#10#10'   function Z_Str (P : Integer) return String is'#10'      N : Integer := 0;'#10'   begin'#10,
    '      while N < 400 and then Peek_B (P + N) /= 0 loop N := N + 1; end loop;'#10'      declare'#10'         R : String (1 .. N);'#10'      begin'#10'         for I in 1 .. N loop R (I) := Character''Val (Peek_B (P + I - 1)); end loop;'#10'         return R;'#10,
    '      end;'#10'   end Z_Str;'#10#10'   function Is_Sep (C : Character) return Boolean is'#10'   begin'#10'      return C = ''/'' or C = ''\'';'#10'   end Is_Sep;'#10#10'   function Sep return Character is'#10'   begin'#10'#if LINUX then'#10'      return ''/'';'#10'#else'#10,
    '      return ''\'';'#10'#end if;'#10'   end Sep;'#10#10'   --  attributs : -1 absent, sinon 1 repertoire, 0 fichier ; Sz : taille'#10'   function Stat (Name : String; Sz : out Long_Long_Integer) return Integer is'#10,
    '      B : array (0 .. 95) of Integer := (others => 0);'#10'      H : Integer;'#10'   begin'#10'      Sz := 0;'#10'      if Name = "" then return -1; end if;'#10'      To_Z (Name);'#10'#if LINUX then'#10,
    '      if Syscall (106, Integer (Buf''Address), Integer (B''Address), 0) /= 0 then return -1; end if;'#10'      Sz := Long_Long_Integer (B (5));'#10'      if Peek_W (Integer (B''Address) + 8) / 4096 = 4 then return 1; end if;'#10'      return 0;'#10,
    '#elsif OS2 then'#10'      if DosQueryPathInfo (Integer (Buf''Address), 1, Integer (B''Address), 24) /= 0 then return -1; end if;'#10'      Sz := Long_Long_Integer (B (3));'#10'      if (B (5) / 16) mod 2 = 1 then return 1; end if;'#10'      return 0;'#10,
    '#elsif WIN32 then'#10'      H := GetFileAttributesA (Integer (Buf''Address));'#10'      if H = -1 then return -1; end if;'#10'      if (H / 16) mod 2 = 1 then return 1; end if;'#10'      H := FindFirstFileA (Integer (Buf''Address), Integer (B''Address));'#10,
    '      if H /= -1 then'#10'         Sz := Long_Long_Integer (B (8));'#10'         H := FindClose (H);'#10'      end if;'#10'      return 0;'#10'#else'#10'      if not Int21 (16#4300#, 0, 0, 0, Integer (Buf''Address), 3, 6) then return -1; end if;'#10,
    '      if (RW (2) / 16) mod 2 = 1 then return 1; end if;'#10'      return 0;'#10'#end if;'#10'   end Stat;'#10#10'   function Exists (Name : String) return Boolean is'#10'      Sz : Long_Long_Integer;'#10'   begin'#10'      return Stat (Name, Sz) >= 0;'#10'   end Exists;'#10#10,
    '   function Kind (Name : String) return File_Kind is'#10'      Sz : Long_Long_Integer;'#10'      R : constant Integer := Stat (Name, Sz);'#10'   begin'#10'      if R < 0 then raise Name_Error with Name; end if;'#10,
    '      if R = 1 then return Directory; end if;'#10'      return Ordinary_File;'#10'   end Kind;'#10#10'   function Size (Name : String) return File_Size is'#10'      Sz : Long_Long_Integer;'#10'   begin'#10,
    '      if Stat (Name, Sz) < 0 then raise Name_Error with Name; end if;'#10'      return File_Size (Sz);'#10'   end Size;'#10#10'   function Current_Directory return String is'#10'      R, N : Integer;'#10'      D : array (0 .. 1) of Integer := (others => 0);'#10,
    '   begin'#10'#if LINUX then'#10'      R := Syscall (183, Integer (Buf''Address), 512, 0);'#10'      if R <= 0 then raise Use_Error; end if;'#10'      return Z_Str (Integer (Buf''Address));'#10'#elsif OS2 then'#10,
    '      R := DosQueryCurrentDisk (Integer (D''Address), Integer (D''Address) + 4);'#10'      D (1) := 512;'#10'      Buf (1) := Character''Val (64 + D (0));'#10'      Buf (2) := '':'';'#10'      Buf (3) := ''\'';'#10,
    '      if DosQueryCurrentDir (0, Integer (Buf''Address) + 3, Integer (D''Address) + 4) /= 0 then raise Use_Error; end if;'#10'      return Z_Str (Integer (Buf''Address));'#10'#elsif WIN32 then'#10,
    '      N := GetCurrentDirectoryA (512, Integer (Buf''Address));'#10'      if N <= 0 then raise Use_Error; end if;'#10'      return Z_Str (Integer (Buf''Address));'#10'#else'#10'      if not Int21 (16#1900#, 0, 0, 0, 0, -1, 0) then raise Use_Error; end if;'#10,
    '      Buf (1) := Character''Val (65 + RW (0) mod 256);'#10'      Buf (2) := '':'';'#10'      Buf (3) := ''\'';'#10'      if not Int21 (16#4700#, 0, 0, 0, Integer (Buf''Address) + 3, 4, 6) then raise Use_Error; end if;'#10,
    '      return Z_Str (Integer (Buf''Address));'#10'#end if;'#10'   end Current_Directory;'#10#10'   procedure Set_Directory (Directory : String) is'#10'      R : Integer;'#10'      Ok : Boolean := True;'#10'      Up : Character;'#10'   begin'#10'      To_Z (Directory);'#10,
    '#if LINUX then'#10'      Ok := Syscall (12, Integer (Buf''Address), 0, 0) = 0;'#10'#else'#10'      if Directory''Length >= 2 and then Directory (Directory''First + 1) = '':'' then'#10'         Up := Upper (Directory (Directory''First));'#10'#if OS2 then'#10,
    '         Ok := DosSetDefaultDisk (Character''Pos (Up) - 64) = 0;'#10'#elsif DOS then'#10'         Ok := Int21 (16#0E00#, 0, 0, Character''Pos (Up) - 65, 0, -1, 0);'#10'#end if;'#10'      end if;'#10,
    '      if Ok and then (Directory''Length > 2 or else Directory''Length < 2'#10'                      or else Directory (Directory''First + 1) /= '':'') then'#10'#if OS2 then'#10'         Ok := DosSetCurrentDir (Integer (Buf''Address)) = 0;'#10,
    '#elsif WIN32 then'#10'         Ok := SetCurrentDirectoryA (Integer (Buf''Address)) /= 0;'#10'#else'#10'         Ok := Int21 (16#3B00#, 0, 0, 0, Integer (Buf''Address), 3, 6);'#10'#end if;'#10'      end if;'#10'#end if;'#10,
    '      if not Ok then raise Name_Error with Directory; end if;'#10'   end Set_Directory;'#10#10'   procedure Create_Directory (New_Directory : String; Form : String := "") is'#10'      Ok : Boolean;'#10'   begin'#10'      To_Z (New_Directory);'#10'#if LINUX then'#10,
    '      Ok := Syscall (39, Integer (Buf''Address), 8#755#, 0) = 0;'#10'#elsif OS2 then'#10'      Ok := DosCreateDir (Integer (Buf''Address), 0) = 0;'#10'#elsif WIN32 then'#10'      Ok := CreateDirectoryA (Integer (Buf''Address), 0) /= 0;'#10'#else'#10,
    '      Ok := Int21 (16#3900#, 0, 0, 0, Integer (Buf''Address), 3, 6);'#10'#end if;'#10'      if not Ok then'#10'         if Exists (New_Directory) then raise Use_Error with New_Directory; end if;'#10'         raise Name_Error with New_Directory;'#10,
    '      end if;'#10'   end Create_Directory;'#10#10'   procedure Delete_Directory (Directory : String) is'#10'      Ok : Boolean;'#10'   begin'#10'      To_Z (Directory);'#10'#if LINUX then'#10'      Ok := Syscall (40, Integer (Buf''Address), 0, 0) = 0;'#10'#elsif OS2 then'#10,
    '      Ok := DosDeleteDir (Integer (Buf''Address)) = 0;'#10'#elsif WIN32 then'#10'      Ok := RemoveDirectoryA (Integer (Buf''Address)) /= 0;'#10'#else'#10'      Ok := Int21 (16#3A00#, 0, 0, 0, Integer (Buf''Address), 3, 6);'#10'#end if;'#10'      if not Ok then'#10,
    '         if Exists (Directory) then raise Use_Error with Directory; end if;'#10'         raise Name_Error with Directory;'#10'      end if;'#10'   end Delete_Directory;'#10#10'   procedure Create_Path (New_Directory : String; Form : String := "") is'#10,
    '   begin'#10'      for I in New_Directory''Range loop'#10'         if I > New_Directory''First and then Is_Sep (New_Directory (I))'#10'           and then New_Directory (I - 1) /= '':'''#10,
    '           and then not Exists (New_Directory (New_Directory''First .. I - 1))'#10'         then'#10'            Create_Directory (New_Directory (New_Directory''First .. I - 1));'#10'         end if;'#10'      end loop;'#10,
    '      if not Exists (New_Directory) then'#10'         Create_Directory (New_Directory);'#10'      end if;'#10'   end Create_Path;'#10#10'   procedure Delete_File (Name : String) is'#10'   begin'#10,
    '      if not Exists (Name) then raise Name_Error with Name; end if;'#10'      if not Os_Delete (Name) then raise Use_Error with Name; end if;'#10'   end Delete_File;'#10#10'   procedure Rename (Old_Name, New_Name : String) is'#10'   begin'#10,
    '      if not Exists (Old_Name) then raise Name_Error with Old_Name; end if;'#10'      if Exists (New_Name) then raise Use_Error with New_Name; end if;'#10'      if not Os_Rename (Old_Name, New_Name) then raise Use_Error with Old_Name; end if;'#10,
    '   end Rename;'#10#10'   procedure Copy_File (Source_Name, Target_Name : String; Form : String := "") is'#10'      I, O, N, W : Integer;'#10'      B : String (1 .. 4096);'#10'   begin'#10'      I := Os_Open (Source_Name, 0);'#10,
    '      if I < 0 then raise Name_Error with Source_Name; end if;'#10'      O := Os_Open (Target_Name, 1);'#10'      if O < 0 then Os_Close (I); raise Use_Error with Target_Name; end if;'#10'      loop'#10,
    '         N := Os_Read (I, Integer (B''Address), B''Length);'#10'         exit when N <= 0;'#10'         W := Os_Write (O, Integer (B''Address), N);'#10'      end loop;'#10'      Os_Close (I);'#10'      Os_Close (O);'#10'   end Copy_File;'#10#10,
    '   function Simple_Name (Name : String) return String is'#10'   begin'#10'      for I in reverse Name''Range loop'#10'         if Is_Sep (Name (I)) or (Name (I) = '':'' and I = Name''First + 1) then'#10'            return Name (I + 1 .. Name''Last);'#10,
    '         end if;'#10'      end loop;'#10'      return Name;'#10'   end Simple_Name;'#10#10'   function Containing_Directory (Name : String) return String is'#10'   begin'#10'      for I in reverse Name''Range loop'#10'         if Is_Sep (Name (I)) then'#10,
    '            if I = Name''First or else (I = Name''First + 2 and then Name (I - 1) = '':'') then'#10'               return Name (Name''First .. I);'#10'            end if;'#10'            return Name (Name''First .. I - 1);'#10'         end if;'#10'      end loop;'#10,
    '      return Current_Directory;'#10'   end Containing_Directory;'#10#10'   function Extension (Name : String) return String is'#10'      S : constant String := Simple_Name (Name);'#10'   begin'#10'      for I in reverse S''Range loop'#10,
    '         if S (I) = ''.'' then return S (I + 1 .. S''Last); end if;'#10'      end loop;'#10'      return "";'#10'   end Extension;'#10#10'   function Base_Name (Name : String) return String is'#10'      S : constant String := Simple_Name (Name);'#10'   begin'#10,
    '      for I in reverse S''Range loop'#10'         if S (I) = ''.'' then return S (S''First .. I - 1); end if;'#10'      end loop;'#10'      return S;'#10'   end Base_Name;'#10#10,
    '   function Compose (Containing_Directory : String := ""; Name : String; Extension : String := "") return String is'#10'      function With_Ext return String is'#10'      begin'#10'         if Extension = "" then return Name; end if;'#10,
    '         return Name & "." & Extension;'#10'      end With_Ext;'#10'   begin'#10'      if Containing_Directory = "" then return With_Ext; end if;'#10'      if Is_Sep (Containing_Directory (Containing_Directory''Last)) then'#10,
    '         return Containing_Directory & With_Ext;'#10'      end if;'#10'      return Containing_Directory & Sep & With_Ext;'#10'   end Compose;'#10#10'   function Full_Name (Name : String) return String is'#10'   begin'#10,
    '      if Name /= "" and then (Is_Sep (Name (Name''First))'#10'                              or else (Name''Length >= 2 and then Name (Name''First + 1) = '':'')) then'#10'         return Name;'#10'      end if;'#10,
    '      return Compose (Current_Directory, Name);'#10'   end Full_Name;'#10#10'   procedure Delete_Tree (Directory : String) is'#10'      S : Search_Type;'#10'      E : Directory_Entry_Type;'#10'   begin'#10'      Start_Search (S, Directory, "");'#10,
    '      while More_Entries (S) loop'#10'         Get_Next_Entry (S, E);'#10'         if E.Name.all /= "." and E.Name.all /= ".." then'#10'            if E.K = Ada.Directories.Directory then'#10'               Delete_Tree (Compose (Directory, E.Name.all));'#10,
    '            else'#10'               Delete_File (Compose (Directory, E.Name.all));'#10'            end if;'#10'         end if;'#10'      end loop;'#10'      End_Search (S);'#10'      Delete_Directory (Directory);'#10'   end Delete_Tree;'#10#10,
    '   --  correspondance avec un motif (* et ?, sans tenir compte de la casse sauf sous Linux)'#10'   function Match (P, S : String) return Boolean is'#10'      function Eq (A, B : Character) return Boolean is'#10'      begin'#10'#if LINUX then'#10,
    '         return A = B;'#10'#else'#10'         return Upper (A) = Upper (B);'#10'#end if;'#10'      end Eq;'#10'   begin'#10'      if P = "" then return S = ""; end if;'#10'      if P (P''First) = ''*'' then'#10'         for I in S''First .. S''Last + 1 loop'#10,
    '            if Match (P (P''First + 1 .. P''Last), S (I .. S''Last)) then return True; end if;'#10'         end loop;'#10'         return False;'#10'      end if;'#10'      if S = "" then return False; end if;'#10,
    '      if P (P''First) = ''?'' or else Eq (P (P''First), S (S''First)) then'#10'         return Match (P (P''First + 1 .. P''Last), S (S''First + 1 .. S''Last));'#10'      end if;'#10'      return False;'#10'   end Match;'#10#10,
    '   procedure Add (Search : in out Search_Type; Name : String; Is_Dir : Boolean; Sz : Long_Long_Integer;'#10'                  Pattern : String; Filter : Filter_Type) is'#10'      K : File_Kind := Ordinary_File;'#10'      E : Entry_Ptr;'#10'   begin'#10,
    '      if Is_Dir then K := Directory; end if;'#10'      if not Filter (K) then return; end if;'#10'      if Pattern /= "" and then Pattern /= "*" and then not Match (Pattern, Name) then return; end if;'#10'      E := new Entry_Rec;'#10,
    '      E.Name := new String''(Name);'#10'      E.K := K;'#10'      E.Sz := Sz;'#10'      if Search.Last = null then Search.First := E; else Search.Last.Next := E; end if;'#10'      Search.Last := E;'#10'   end Add;'#10#10,
    '   procedure Start_Search (Search : in out Search_Type; Directory : String; Pattern : String;'#10'                           Filter : Filter_Type := (others => True)) is'#10'      B : array (0 .. 255) of Integer := (others => 0);'#10,
    '      H, R, N, P, L, Cnt : Integer;'#10'      Sz : Long_Long_Integer;'#10'      D : constant String := Directory;'#10'   begin'#10'      Search.First := null;'#10'      Search.Last := null;'#10'      Search.Cur := null;'#10'      Search.Dir := new String''(D);'#10,
    '      Search.Open := True;'#10'      if Stat (D, Sz) /= 1 then raise Name_Error with D; end if;'#10'#if LINUX then'#10'      To_Z (D);'#10'      H := Syscall (5, Integer (Buf''Address), 16#10000#, 0);'#10'      if H < 0 then raise Use_Error with D; end if;'#10,
    '      loop'#10'         N := Syscall (141, H, Integer (B''Address), 1024);'#10'         exit when N <= 0;'#10'         P := 0;'#10'         while P < N loop'#10'            L := Peek_W (Integer (B''Address) + P + 8);'#10'            exit when L <= 0;'#10,
    '            Add (Search, Z_Str (Integer (B''Address) + P + 10), Peek_B (Integer (B''Address) + P + L - 1) = 4, 0, Pattern, Filter);'#10'            P := P + L;'#10'         end loop;'#10'      end loop;'#10'      R := Syscall (6, H, 0, 0);'#10'#else'#10,
    '      if D /= "" and then (Is_Sep (D (D''Last)) or D (D''Last) = '':'') then'#10'         To_Z (D & "*.*");'#10'      else'#10'         To_Z (D & "\*.*");'#10'      end if;'#10'#if OS2 then'#10'      B (0) := -1;'#10'      B (1) := 1;'#10,
    '      R := DosFindFirst (Integer (Buf''Address), Integer (B''Address), 16#37#, Integer (B''Address) + 16, 512, Integer (B''Address) + 4, 1);'#10'      H := B (0);'#10'      while R = 0 loop'#10,
    '         Add (Search, Z_Str (Integer (B''Address) + 16 + 29), (Peek (Integer (B''Address) + 16 + 24) / 16) mod 2 = 1,'#10'              Long_Long_Integer (Peek (Integer (B''Address) + 16 + 16)), Pattern, Filter);'#10'         B (1) := 1;'#10,
    '         R := DosFindNext (H, Integer (B''Address) + 16, 512, Integer (B''Address) + 4);'#10'      end loop;'#10'      if B (0) /= -1 then R := DosFindClose (H); end if;'#10'#elsif WIN32 then'#10,
    '      H := FindFirstFileA (Integer (Buf''Address), Integer (B''Address));'#10'      if H /= -1 then'#10'         loop'#10'            Add (Search, Z_Str (Integer (B''Address) + 44), (B (0) / 16) mod 2 = 1, Long_Long_Integer (B (8)), Pattern, Filter);'#10,
    '            exit when FindNextFileA (H, Integer (B''Address)) = 0;'#10'         end loop;'#10'         R := FindClose (H);'#10'      end if;'#10'#else'#10'      if Int21 (16#1A00#, 0, 0, 0, Integer (B''Address), 3, 6) then null; end if;'#10'      Cnt := 16#4E00#;'#10,
    '      while Int21 (Cnt, 0, 16#16#, 0, Integer (Buf''Address), 3, 6) loop'#10'         Add (Search, Z_Str (Integer (B''Address) + 30), (Peek_B (Integer (B''Address) + 21) / 16) mod 2 = 1,'#10,
    '              Long_Long_Integer (Peek_W (Integer (B''Address) + 26)) + 65536 * Long_Long_Integer (Peek_W (Integer (B''Address) + 28)),'#10'              Pattern, Filter);'#10'         Cnt := 16#4F00#;'#10'      end loop;'#10'#end if;'#10'#end if;'#10,
    '      Search.Cur := Search.First;'#10'   end Start_Search;'#10#10'   procedure End_Search (Search : in out Search_Type) is'#10'   begin'#10'      Search.First := null;'#10'      Search.Last := null;'#10'      Search.Cur := null;'#10'      Search.Open := False;'#10,
    '   end End_Search;'#10#10'   function More_Entries (Search : Search_Type) return Boolean is'#10'   begin'#10'      return Search.Cur /= null;'#10'   end More_Entries;'#10#10,
    '   procedure Get_Next_Entry (Search : in out Search_Type; Directory_Entry : out Directory_Entry_Type) is'#10'   begin'#10'      if Search.Cur = null then raise Status_Error; end if;'#10'      Directory_Entry.Name := Search.Cur.Name;'#10,
    '      Directory_Entry.Dir := Search.Dir;'#10'      Directory_Entry.K := Search.Cur.K;'#10'      Directory_Entry.Sz := Search.Cur.Sz;'#10'      Directory_Entry.Valid := True;'#10'      Search.Cur := Search.Cur.Next;'#10'   end Get_Next_Entry;'#10#10,
    '   function Simple_Name (Directory_Entry : Directory_Entry_Type) return String is'#10'   begin'#10'      if not Directory_Entry.Valid then raise Status_Error; end if;'#10'      return Directory_Entry.Name.all;'#10'   end Simple_Name;'#10#10,
    '   function Full_Name (Directory_Entry : Directory_Entry_Type) return String is'#10'   begin'#10'      if not Directory_Entry.Valid then raise Status_Error; end if;'#10,
    '      return Full_Name (Compose (Directory_Entry.Dir.all, Directory_Entry.Name.all));'#10'   end Full_Name;'#10#10'   function Kind (Directory_Entry : Directory_Entry_Type) return File_Kind is'#10'   begin'#10,
    '      if not Directory_Entry.Valid then raise Status_Error; end if;'#10'      return Directory_Entry.K;'#10'   end Kind;'#10#10'   function Size (Directory_Entry : Directory_Entry_Type) return File_Size is'#10,
    '      Sz : Long_Long_Integer := Directory_Entry.Sz;'#10'   begin'#10'      if not Directory_Entry.Valid then raise Status_Error; end if;'#10'#if LINUX then'#10'      if Stat (Full_Name (Directory_Entry), Sz) < 0 then Sz := 0; end if;'#10'#end if;'#10,
    '      return File_Size (Sz);'#10'   end Size;'#10'end Ada.Directories;'#10#10'with Interfaces.C;'#10'package Z_Libc is'#10'   pragma Suppress (All_Checks);'#10'   use Interfaces.C;'#10'   function C_isatty (Fd : Integer) return Integer;'#10,
    '   function C_read (Fd, Buf, N : Integer) return Integer;'#10'   function C_write (Fd, Buf, N : Integer) return Integer;'#10'   function C_close (Fd : Integer) return Integer;'#10'   function C_poll (P, N, Ms : Integer) return Integer;'#10,
    '   function C_system (Cmd : char_array) return Integer;'#10'   function C_sigemptyset (S : Integer) return Integer;'#10'   function C_sigfillset (S : Integer) return Integer;'#10'   function C_sigaddset (S, Sig : Integer) return Integer;'#10,
    '   function C_sigdelset (S, Sig : Integer) return Integer;'#10'   function C_sigismember (S, Sig : Integer) return Integer;'#10'   function C_sigprocmask (How, S, Old : Integer) return Integer;'#10,
    '   function C_sigpending (S : Integer) return Integer;'#10'   function C_sigwait (S, Sig : Integer) return Integer;'#10'   function C_fopen (Name, Mode : char_array) return Integer;'#10,
    '   function C_fdopen (Fd : Integer; Mode : char_array) return Integer;'#10'   function C_fclose (F : Integer) return Integer;'#10'   function C_fflush (F : Integer) return Integer;'#10'   function C_fgetc (F : Integer) return Integer;'#10,
    '   function C_fputc (C, F : Integer) return Integer;'#10'   function C_fputs (S : char_array; F : Integer) return Integer;'#10'   function C_fread (Buf, Sz, N, F : Integer) return Integer;'#10,
    '   function C_fwrite (Buf, Sz, N, F : Integer) return Integer;'#10'   function C_fseek (F, Off, Whence : Integer) return Integer;'#10'   function C_ftell (F : Integer) return Integer;'#10'   function C_feof (F : Integer) return Integer;'#10,
    '   function C_getchar return Integer;'#10'   function C_putchar (C : Integer) return Integer;'#10'   function C_remove (Name : char_array) return Integer;'#10'   function C_rename (Old_Name, New_Name : char_array) return Integer;'#10,
    '   function C_statvfs (Path : char_array; Buf : Integer) return Integer;'#10'   procedure C_exit (Code : Integer);'#10'   function C_usleep (Us : Integer) return Integer;'#10'   function C_sleep (S : Integer) return Integer;'#10,
    '   C_environ : Integer := 0;'#10'end Z_Libc;'#10#10'with Z_Rt;'#10'package body Z_Libc is'#10'   pragma Suppress (All_Checks);'#10'   use Z_Rt;'#10#10'#if OS2 then'#10'   function DosExecPgm (PObj, CbObj, Flags, PArg, PEnv, PRes, PName : Integer) return Integer;'#10,
    '   pragma Import (C, DosExecPgm, "DOSCALLS.DosExecPgm");'#10'   function DosQueryFSInfo (Disk, Level, Buf, Cb : Integer) return Integer;'#10'   pragma Import (C, DosQueryFSInfo, "DOSCALLS.DosQueryFSInfo");'#10,
    '   function DosQueryCurrentDisk (PD, PL : Integer) return Integer;'#10'   pragma Import (C, DosQueryCurrentDisk, "DOSCALLS.DosQueryCurrentDisk");'#10'   function KbdCharIn (PInfo, Wait, Hkbd : Integer) return Integer;'#10,
    '   pragma Import (C, KbdCharIn, "KBDCALLS.KbdCharIn");'#10'   function KbdPeek (PInfo, Hkbd : Integer) return Integer;'#10'   pragma Import (C, KbdPeek, "KBDCALLS.KbdPeek");'#10'#end if;'#10'#if WIN32 then'#10,
    '   function CreateProcessA (App, Cmd, PSec, TSec, Inh, Flags, Env, Dir, SI, PI : Integer) return Integer;'#10'   pragma Import (Stdcall, CreateProcessA, "KERNEL32.CreateProcessA");'#10,
    '   function WaitForSingleObject (H, Ms : Integer) return Integer;'#10'   pragma Import (Stdcall, WaitForSingleObject, "KERNEL32.WaitForSingleObject");'#10'   function GetExitCodeProcess (H, PCode : Integer) return Integer;'#10,
    '   pragma Import (Stdcall, GetExitCodeProcess, "KERNEL32.GetExitCodeProcess");'#10'   function CloseHandle (H : Integer) return Integer;'#10'   pragma Import (Stdcall, CloseHandle, "KERNEL32.CloseHandle");'#10,
    '   function GetDiskFreeSpaceA (Root, PSpc, PBps, PFree, PTotal : Integer) return Integer;'#10'   pragma Import (Stdcall, GetDiskFreeSpaceA, "KERNEL32.GetDiskFreeSpaceA");'#10'   function GetEnvironmentStringsA return Integer;'#10,
    '   pragma Import (Stdcall, GetEnvironmentStringsA, "KERNEL32.GetEnvironmentStringsA");'#10'   function GetStdHandle (N : Integer) return Integer;'#10'   pragma Import (Stdcall, GetStdHandle, "KERNEL32.GetStdHandle");'#10,
    '   function PeekConsoleInputA (H, P, N, PRead : Integer) return Integer;'#10'   pragma Import (Stdcall, PeekConsoleInputA, "KERNEL32.PeekConsoleInputA");'#10'   function ReadConsoleInputA (H, P, N, PRead : Integer) return Integer;'#10,
    '   pragma Import (Stdcall, ReadConsoleInputA, "KERNEL32.ReadConsoleInputA");'#10'#end if;'#10#10'   --  terminal : mode canonique et echo (stty), emules hors de Linux'#10'   Tty_Canon : Boolean := True;'#10'   Tty_Echo  : Boolean := True;'#10,
    '   Tty_Opost : Boolean := True;      --  LF -> CR LF sur la console'#10'   Tty_Isig  : Boolean := True;      --  Ctrl+C -> SIGINT'#10'   --  signaux emules hors de Linux : masque et signaux en attente'#10,
    '   Sig_Mask  : array (0 .. 1) of Integer := (0, 0);'#10'   Sig_Pend  : array (0 .. 1) of Integer := (0, 0);'#10'   Intr_Cnt  : Integer := 0;'#10'   Pend      : String (1 .. 16);    --  octets d''une touche pas encore lus'#10'   Pend_N    : Integer := 0;'#10,
    '   Scr       : array (0 .. 63) of Integer;'#10'   Zb        : String (1 .. 600);'#10#10'   procedure To_Z (S : String) is'#10'   begin'#10'      for I in S''Range loop'#10'         Zb (I - S''First + 1) := S (I);'#10'      end loop;'#10,
    '      Zb (S''Length + 1) := Character''Val (0);'#10'   end To_Z;'#10#10'   function Str (A : char_array) return String is'#10'      R : String (1 .. A''Length);'#10'      N : Integer := 0;'#10'   begin'#10'      for I in A''Range loop'#10'         exit when A (I) = nul;'#10,
    '         N := N + 1;'#10'         R (N) := Character (A (I));'#10'      end loop;'#10'      return R (1 .. N);'#10'   end Str;'#10#10#10'   ---------------------------------------------------------------- UTF-8'#10,
    '   --  Hors de Linux, la console d''OS2-Zero (et celle de Windows ou de'#10'   --  MS-DOS) affiche la page de code 850, alors qu''un programme C ecrit'#10'   --  pour Unix parle UTF-8 a son terminal : l''ecriture vers la console'#10,
    '   --  traduit l''UTF-8 en page 850 (les caracteres absents deviennent un'#10'   --  voisin ou ?), la lecture de la console traduit la page 850 en UTF-8.'#10'   --  Les fichiers et les tubes recoivent les octets tels quels.'#10#10,
    '   CP850_U : constant array (128 .. 255) of Integer :='#10'     (16#00C7#, 16#00FC#, 16#00E9#, 16#00E2#, 16#00E4#, 16#00E0#, 16#00E5#, 16#00E7#,'#10'      16#00EA#, 16#00EB#, 16#00E8#, 16#00EF#, 16#00EE#, 16#00EC#, 16#00C4#, 16#00C5#,'#10,
    '      16#00C9#, 16#00E6#, 16#00C6#, 16#00F4#, 16#00F6#, 16#00F2#, 16#00FB#, 16#00F9#,'#10'      16#00FF#, 16#00D6#, 16#00DC#, 16#00F8#, 16#00A3#, 16#00D8#, 16#00D7#, 16#0192#,'#10,
    '      16#00E1#, 16#00ED#, 16#00F3#, 16#00FA#, 16#00F1#, 16#00D1#, 16#00AA#, 16#00BA#,'#10'      16#00BF#, 16#00AE#, 16#00AC#, 16#00BD#, 16#00BC#, 16#00A1#, 16#00AB#, 16#00BB#,'#10,
    '      16#2591#, 16#2592#, 16#2593#, 16#2502#, 16#2524#, 16#00C1#, 16#00C2#, 16#00C0#,'#10'      16#00A9#, 16#2563#, 16#2551#, 16#2557#, 16#255D#, 16#00A2#, 16#00A5#, 16#2510#,'#10,
    '      16#2514#, 16#2534#, 16#252C#, 16#251C#, 16#2500#, 16#253C#, 16#00E3#, 16#00C3#,'#10'      16#255A#, 16#2554#, 16#2569#, 16#2566#, 16#2560#, 16#2550#, 16#256C#, 16#00A4#,'#10,
    '      16#00F0#, 16#00D0#, 16#00CA#, 16#00CB#, 16#00C8#, 16#0131#, 16#00CD#, 16#00CE#,'#10'      16#00CF#, 16#2518#, 16#250C#, 16#2588#, 16#2584#, 16#00A6#, 16#00CC#, 16#2580#,'#10,
    '      16#00D3#, 16#00DF#, 16#00D4#, 16#00D2#, 16#00F5#, 16#00D5#, 16#00B5#, 16#00FE#,'#10'      16#00DE#, 16#00DA#, 16#00DB#, 16#00D9#, 16#00FD#, 16#00DD#, 16#00AF#, 16#00B4#,'#10,
    '      16#00AD#, 16#00B1#, 16#2017#, 16#00BE#, 16#00B6#, 16#00A7#, 16#00F7#, 16#00B8#,'#10'      16#00B0#, 16#00A8#, 16#00B7#, 16#00B9#, 16#00B3#, 16#00B2#, 16#25A0#, 16#00A0#);'#10#10'   type U_State is record'#10,
    '      Need, Got, Cp, Lead : Integer := 0;'#10'   end record;'#10#10'   function To_850 (U : Integer) return Integer is'#10'   begin'#10'      if U < 128 then return U; end if;'#10'      for I in CP850_U''Range loop'#10,
    '         if CP850_U (I) = U then return I; end if;'#10'      end loop;'#10'      case U is'#10'         when 16#2561# | 16#2562# => return 16#B9#;'#10'         when 16#2555# | 16#2556# => return 16#BB#;'#10,
    '         when 16#255B# | 16#255C# => return 16#BC#;'#10'         when 16#255E# | 16#255F# => return 16#CC#;'#10'         when 16#2567# | 16#2568# => return 16#CA#;'#10'         when 16#2564# | 16#2565# => return 16#CB#;'#10,
    '         when 16#2558# | 16#2559# => return 16#C8#;'#10'         when 16#2552# | 16#2553# => return 16#C9#;'#10'         when 16#256A# | 16#256B# => return 16#CE#;'#10'         when 16#258C# | 16#2590# => return 16#DB#;'#10,
    '         when 16#2018# | 16#2019# | 16#2032# => return 39;'#10'         when 16#201C# | 16#201D# | 16#2033# => return 34;'#10'         when 16#2013# | 16#2014# | 16#2212# => return 45;'#10'         when 16#2026# | 16#2219# => return 16#FA#;'#10,
    '         when 16#03B2# => return 16#E1#;'#10'         when 16#03BC# => return 16#E6#;'#10'         when 16#2022# => return 16#FE#;'#10'         when others => return 63;'#10'      end case;'#10'   end To_850;'#10#10,
    '   --  octets UTF-8 -> page 850 ; Dst recoit au plus 2 * N octets (LF ->'#10'   --  CR LF quand Crlf, comme l''option onlcr d''un terminal Unix)'#10,
    '   function Utf_To_850 (St : in out U_State; Src, N, Dst : Integer; Crlf : Boolean) return Integer is'#10'      K : Integer := 0;'#10'      B : Integer;'#10'      I : Integer := 0;'#10'   begin'#10'      while I < N loop'#10'         B := Peek_B (Src + I);'#10,
    '         if St.Need > 0 then'#10'            if B in 16#80# .. 16#BF# then'#10'               St.Cp := St.Cp * 64 + B mod 64;'#10'               St.Need := St.Need - 1;'#10'               St.Got := St.Got + 1;'#10'               if St.Need = 0 then'#10,
    '                  Poke_B (Dst + K, To_850 (St.Cp));'#10'                  K := K + 1;'#10'               end if;'#10'               I := I + 1;'#10'            else'#10'               --  suite invalide : l''octet de tete passe tel quel'#10,
    '               if St.Got = 0 then Poke_B (Dst + K, St.Lead); else Poke_B (Dst + K, 63); end if;'#10'               K := K + 1;'#10'               St.Need := 0;'#10'            end if;'#10'         elsif B in 16#C2# .. 16#DF# then'#10,
    '            St.Need := 1; St.Got := 0; St.Cp := B mod 32; St.Lead := B; I := I + 1;'#10'         elsif B in 16#E0# .. 16#EF# then'#10'            St.Need := 2; St.Got := 0; St.Cp := B mod 16; St.Lead := B; I := I + 1;'#10,
    '         elsif B in 16#F0# .. 16#F4# then'#10'            St.Need := 3; St.Got := 0; St.Cp := B mod 8; St.Lead := B; I := I + 1;'#10'         else'#10'            if B = 10 and Crlf then'#10'               Poke_B (Dst + K, 13);'#10,
    '               K := K + 1;'#10'            end if;'#10'            Poke_B (Dst + K, B);'#10'            K := K + 1;'#10'            I := I + 1;'#10'         end if;'#10'      end loop;'#10'      return K;'#10'   end Utf_To_850;'#10#10,
    '   --  page 850 -> UTF-8 ; Dst doit pouvoir recevoir 3 * N octets'#10'   function C850_To_Utf (Src, N, Dst : Integer) return Integer is'#10'      K : Integer := 0;'#10'      B, U : Integer;'#10'   begin'#10'      for I in 0 .. N - 1 loop'#10,
    '         B := Peek_B (Src + I);'#10'         if B < 128 then'#10'            Poke_B (Dst + K, B); K := K + 1;'#10'         else'#10'            U := CP850_U (B);'#10'            if U < 16#800# then'#10'               Poke_B (Dst + K, 16#C0# + U / 64);'#10,
    '               Poke_B (Dst + K + 1, 16#80# + U mod 64);'#10'               K := K + 2;'#10'            else'#10'               Poke_B (Dst + K, 16#E0# + U / 4096);'#10'               Poke_B (Dst + K + 1, 16#80# + (U / 64) mod 64);'#10,
    '               Poke_B (Dst + K + 2, 16#80# + U mod 64);'#10'               K := K + 3;'#10'            end if;'#10'         end if;'#10'      end loop;'#10'      return K;'#10'   end C850_To_Utf;'#10#10'   --  descripteurs 0 a 2 : console ? (-1 : pas encore demande)'#10,
    '   Std_Con : array (0 .. 2) of Integer := (-1, -1, -1);'#10'   Std_St  : array (0 .. 2) of U_State;'#10#10'   function Is_Con (Fd : Integer) return Boolean is'#10'   begin'#10'#if LINUX then'#10'      return False;'#10'#else'#10'      if Fd in 0 .. 2 then'#10,
    '         if Std_Con (Fd) < 0 then'#10'            if Os_Is_Console (Fd) then Std_Con (Fd) := 1; else Std_Con (Fd) := 0; end if;'#10'         end if;'#10'         return Std_Con (Fd) = 1;'#10'      end if;'#10,
    '      --  un fichier ouvert (sous Windows, Os_Is_Console ne sait juger que'#10'      --  les descripteurs 0 a 2)'#10'      return False;'#10'#end if;'#10'   end Is_Con;'#10#10'   --  ecriture sur un descripteur, traduite si c''est la console'#10,
    '   function Dev_Write (Fd, Buf, N : Integer) return Integer is'#10'      T : String (1 .. 1024);'#10'      P, K, W, C : Integer := 0;'#10'   begin'#10'      if N <= 0 or else not Is_Con (Fd) or else Fd not in 0 .. 2 then'#10,
    '         return Os_Write (Fd, Buf, N);'#10'      end if;'#10'      while P < N loop'#10'         C := N - P;'#10'         if C > 512 then C := 512; end if;'#10'         K := Utf_To_850 (Std_St (Fd), Buf + P, C, Integer (T''Address), Tty_Opost);'#10,
    '         if K > 0 then'#10'            W := Os_Write (Fd, Integer (T''Address), K);'#10'            if W <= 0 then return P; end if;'#10'         end if;'#10'         P := P + C;'#10'      end loop;'#10'      return N;'#10'   end Dev_Write;'#10#10,
    '   ---------------------------------------------------------------- fichiers'#10#10'   Buf_Size : constant := 4096;'#10'   type C_File is record'#10'      Used  : Boolean := False;'#10'      Fd    : Integer := -1;'#10'      Rd    : Boolean := False;'#10,
    '      Wr    : Boolean := False;'#10'      Eof   : Boolean := False;'#10'      Own   : Boolean := False;       --  fermer le descripteur a fclose'#10'      Con   : Boolean := False;       --  console : UTF-8 -> page 850'#10'      St    : U_State;'#10,
    '      WLen  : Integer := 0;'#10'      RPos  : Integer := 0;'#10'      RLen  : Integer := 0;'#10'      WBuf  : String (1 .. Buf_Size);'#10'      RBuf  : String (1 .. Buf_Size);'#10'   end record;'#10'   Max_Files : constant := 40;'#10,
    '   Files : array (1 .. Max_Files) of C_File;'#10#10'   function Idx (F : Integer) return Integer is'#10'   begin'#10'      for I in Files''Range loop'#10'         if Integer (Files (I)''Address) = F then'#10'            if Files (I).Used then return I; end if;'#10,
    '            return 0;'#10'         end if;'#10'      end loop;'#10'      return 0;'#10'   end Idx;'#10#10'   function Flush_W (I : Integer) return Boolean is'#10'      N, W : Integer;'#10'      P : Integer := 0;'#10'   begin'#10'      N := Files (I).WLen;'#10,
    '      Files (I).WLen := 0;'#10'      while P < N loop'#10'         W := Os_Write (Files (I).Fd, Integer (Files (I).WBuf''Address) + P, N - P);'#10'         if W <= 0 then return False; end if;'#10'         P := P + W;'#10'      end loop;'#10'      return True;'#10,
    '   end Flush_W;'#10#10'   function New_File (Fd : Integer; M : String; Own : Boolean) return Integer is'#10'   begin'#10'      for I in Files''Range loop'#10'         if not Files (I).Used then'#10'            Files (I).Used := True;'#10,
    '            Files (I).Fd := Fd;'#10'            Files (I).Own := Own;'#10'            Files (I).Con := Is_Con (Fd);'#10'            Files (I).St := (0, 0, 0, 0);'#10'            Files (I).Eof := False;'#10'            Files (I).WLen := 0;'#10,
    '            Files (I).RPos := 0;'#10'            Files (I).RLen := 0;'#10'            Files (I).Rd := False;'#10'            Files (I).Wr := False;'#10'            for J in M''Range loop'#10'               if M (J) = ''r'' then Files (I).Rd := True;'#10,
    '               elsif M (J) = ''w'' or M (J) = ''a'' then Files (I).Wr := True;'#10'               elsif M (J) = ''+'' then Files (I).Rd := True; Files (I).Wr := True;'#10'               end if;'#10'            end loop;'#10,
    '            Register_Flush (Integer (Files (I).Fd''Address), Integer (Files (I).WBuf''Address), Integer (Files (I).WLen''Address));'#10'            return Integer (Files (I)''Address);'#10'         end if;'#10'      end loop;'#10'      return 0;'#10,
    '   end New_File;'#10#10'   function C_fopen (Name, Mode : char_array) return Integer is'#10'      N : constant String := Str (Name);'#10'      M : constant String := Str (Mode);'#10'      Fd, R : Integer;'#10'      Plus : Boolean := False;'#10'   begin'#10,
    '      for I in M''Range loop'#10'         if M (I) = ''+'' then Plus := True; end if;'#10'      end loop;'#10'      if M = "" then return 0; end if;'#10'      if M (M''First) = ''r'' then'#10,
    '         if Plus then Fd := Os_Open (N, 3); else Fd := Os_Open (N, 0); end if;'#10'         if Fd >= 0 and Plus then R := Os_Seek (Fd, 0, 0); end if;'#10'      elsif M (M''First) = ''w'' then'#10'         Fd := Os_Open (N, 1);'#10,
    '         if Fd >= 0 and Plus then'#10'            Os_Close (Fd);'#10'            Fd := Os_Open (N, 3);'#10'         end if;'#10'      elsif M (M''First) = ''a'' then'#10'         Fd := Os_Open (N, 2);'#10'         if Fd >= 0 and Plus then'#10,
    '            Os_Close (Fd);'#10'            Fd := Os_Open (N, 3);'#10'            if Fd >= 0 then R := Os_Seek (Fd, 0, 2); end if;'#10'         end if;'#10'      else'#10'         return 0;'#10'      end if;'#10'      if Fd < 0 then return 0; end if;'#10,
    '      if M (M''First) = ''r'' and then not Plus then'#10'         --  un repertoire ne s''ouvre pas en lecture'#10'         null;'#10'      end if;'#10'      R := New_File (Fd, M, True);'#10'      if R = 0 then Os_Close (Fd); end if;'#10'      return R;'#10,
    '   end C_fopen;'#10#10'   function C_fdopen (Fd : Integer; Mode : char_array) return Integer is'#10'   begin'#10'      return New_File (Fd, Str (Mode), False);'#10'   end C_fdopen;'#10#10'   function C_fflush (F : Integer) return Integer is'#10'      I : Integer;'#10,
    '   begin'#10'      if F = 0 then'#10'         for J in Files''Range loop'#10'            if Files (J).Used and then Files (J).WLen > 0 then'#10'               if not Flush_W (J) then return -1; end if;'#10'            end if;'#10'         end loop;'#10,
    '         return 0;'#10'      end if;'#10'      I := Idx (F);'#10'      if I = 0 then return -1; end if;'#10'      if Files (I).WLen > 0 and then not Flush_W (I) then return -1; end if;'#10'      return 0;'#10'   end C_fflush;'#10#10,
    '   function C_fclose (F : Integer) return Integer is'#10'      I : constant Integer := Idx (F);'#10'      R : Integer := 0;'#10'   begin'#10'      if I = 0 then return -1; end if;'#10,
    '      if Files (I).WLen > 0 and then not Flush_W (I) then R := -1; end if;'#10'      if Files (I).Own then Os_Close (Files (I).Fd); end if;'#10'      Files (I).Used := False;'#10'      Files (I).WLen := 0;'#10'      return R;'#10'   end C_fclose;'#10#10,
    '   --  remplit le tampon de lecture ; faux a la fin du fichier'#10'   function Fill (I : Integer) return Boolean is'#10'      N : Integer;'#10'   begin'#10'      if Files (I).RPos < Files (I).RLen then return True; end if;'#10,
    '      if Files (I).WLen > 0 and then not Flush_W (I) then return False; end if;'#10'      N := C_read (Files (I).Fd, Integer (Files (I).RBuf''Address), Buf_Size);'#10'      if N <= 0 then'#10'         Files (I).Eof := True;'#10,
    '         Files (I).RPos := 0;'#10'         Files (I).RLen := 0;'#10'         return False;'#10'      end if;'#10'      Files (I).RPos := 0;'#10'      Files (I).RLen := N;'#10'      return True;'#10'   end Fill;'#10#10'   function C_fgetc (F : Integer) return Integer is'#10,
    '      I : constant Integer := Idx (F);'#10'   begin'#10'      if I = 0 or else not Fill (I) then return -1; end if;'#10'      Files (I).RPos := Files (I).RPos + 1;'#10'      return Character''Pos (Files (I).RBuf (Files (I).RPos));'#10'   end C_fgetc;'#10#10,
    '   function C_fread (Buf, Sz, N, F : Integer) return Integer is'#10'      I : constant Integer := Idx (F);'#10'      Total : constant Integer := Sz * N;'#10'      Got, K : Integer := 0;'#10'   begin'#10'      if I = 0 or Total <= 0 then return 0; end if;'#10,
    '      while Got < Total loop'#10'         exit when not Fill (I);'#10'         K := Files (I).RLen - Files (I).RPos;'#10'         if K > Total - Got then K := Total - Got; end if;'#10,
    '         Mem_Move (Buf + Got, Integer (Files (I).RBuf''Address) + Files (I).RPos, K);'#10'         Files (I).RPos := Files (I).RPos + K;'#10'         Got := Got + K;'#10'      end loop;'#10'      return Got / Sz;'#10'   end C_fread;'#10#10,
    '   function C_fwrite (Buf, Sz, N, F : Integer) return Integer is'#10'      I : constant Integer := Idx (F);'#10'      Total : constant Integer := Sz * N;'#10'      P, K : Integer := 0;'#10'      R : Integer;'#10'   begin'#10,
    '      if I = 0 or Total <= 0 then return 0; end if;'#10'      if Files (I).RLen > Files (I).RPos then'#10'         --  abandon de la lecture anticipee : revenir a la position logique'#10,
    '         R := Os_Seek (Files (I).Fd, Files (I).RPos - Files (I).RLen, 1);'#10'      end if;'#10'      Files (I).RPos := 0;'#10'      Files (I).RLen := 0;'#10'      while P < Total loop'#10'         if Files (I).WLen = Buf_Size then'#10,
    '            if not Flush_W (I) then return P / Sz; end if;'#10'         end if;'#10'         K := Buf_Size - Files (I).WLen;'#10'         if K > Total - P then K := Total - P; end if;'#10'         if Files (I).Con then'#10,
    '            --  la traduction rallonge le texte au plus du double (CR LF)'#10'            K := (Buf_Size - Files (I).WLen) / 2;'#10'            if K > Total - P then K := Total - P; end if;'#10'            if K = 0 then'#10,
    '               if not Flush_W (I) then return P / Sz; end if;'#10'               K := Buf_Size / 2;'#10'               if K > Total - P then K := Total - P; end if;'#10'            end if;'#10'            Files (I).WLen := Files (I).WLen +'#10,
    '              Utf_To_850 (Files (I).St, Buf + P, K, Integer (Files (I).WBuf''Address) + Files (I).WLen, Tty_Opost);'#10'         else'#10'            Mem_Move (Integer (Files (I).WBuf''Address) + Files (I).WLen, Buf + P, K);'#10,
    '            Files (I).WLen := Files (I).WLen + K;'#10'         end if;'#10'         P := P + K;'#10'      end loop;'#10'      return N;'#10'   end C_fwrite;'#10#10'   function C_fputc (C, F : Integer) return Integer is'#10,
    '      B : String (1 .. 1) := (1 => Character''Val (C mod 256));'#10'   begin'#10'      if C_fwrite (Integer (B''Address), 1, 1, F) /= 1 then return -1; end if;'#10'      return C mod 256;'#10'   end C_fputc;'#10#10,
    '   function C_fputs (S : char_array; F : Integer) return Integer is'#10'      T : constant String := Str (S);'#10'   begin'#10'      if T''Length > 0 and then C_fwrite (Integer (T''Address), 1, T''Length, F) /= T''Length then return -1; end if;'#10,
    '      return 0;'#10'   end C_fputs;'#10#10'   function C_fseek (F, Off, Whence : Integer) return Integer is'#10'      I : constant Integer := Idx (F);'#10'      O : Integer := Off;'#10'   begin'#10'      if I = 0 then return -1; end if;'#10,
    '      if Files (I).WLen > 0 and then not Flush_W (I) then return -1; end if;'#10'      if Whence = 1 then O := O - (Files (I).RLen - Files (I).RPos); end if;'#10'      Files (I).RPos := 0;'#10'      Files (I).RLen := 0;'#10'      Files (I).Eof := False;'#10,
    '      if Os_Seek (Files (I).Fd, O, Whence) < 0 then return -1; end if;'#10'      return 0;'#10'   end C_fseek;'#10#10'   function C_ftell (F : Integer) return Integer is'#10'      I : constant Integer := Idx (F);'#10'      P : Integer;'#10'   begin'#10,
    '      if I = 0 then return -1; end if;'#10'      P := Os_Seek (Files (I).Fd, 0, 1);'#10'      if P < 0 then return -1; end if;'#10'      return P + Files (I).WLen - (Files (I).RLen - Files (I).RPos);'#10'   end C_ftell;'#10#10,
    '   function C_feof (F : Integer) return Integer is'#10'      I : constant Integer := Idx (F);'#10'   begin'#10'      if I = 0 then return 0; end if;'#10'      if Files (I).Eof and Files (I).RPos >= Files (I).RLen then return 1; end if;'#10'      return 0;'#10,
    '   end C_feof;'#10#10'   function C_getchar return Integer is'#10'      B : String (1 .. 1);'#10'   begin'#10'      if C_read (0, Integer (B''Address), 1) /= 1 then return -1; end if;'#10'      return Character''Pos (B (1));'#10'   end C_getchar;'#10#10,
    '   function C_putchar (C : Integer) return Integer is'#10'      B : String (1 .. 1) := (1 => Character''Val (C mod 256));'#10'   begin'#10'      if Dev_Write (1, Integer (B''Address), 1) /= 1 then return -1; end if;'#10'      return C mod 256;'#10,
    '   end C_putchar;'#10#10'   function C_remove (Name : char_array) return Integer is'#10'   begin'#10'      if Os_Delete (Str (Name)) then return 0; end if;'#10'      return -1;'#10'   end C_remove;'#10#10,
    '   function C_rename (Old_Name, New_Name : char_array) return Integer is'#10'   begin'#10'      if Os_Rename (Str (Old_Name), Str (New_Name)) then return 0; end if;'#10'      return -1;'#10'   end C_rename;'#10#10,
    '   ---------------------------------------------------------------- terminal'#10#10'   function C_isatty (Fd : Integer) return Integer is'#10'   begin'#10'      if Os_Is_Console (Fd) then return 1; end if;'#10'      return 0;'#10'   end C_isatty;'#10#10,
    '   procedure Push (S : String) is'#10'   begin'#10'      for I in S''Range loop'#10'         if Pend_N < Pend''Last then'#10'            Pend_N := Pend_N + 1;'#10'            Pend (Pend_N) := S (I);'#10'         end if;'#10'      end loop;'#10'   end Push;'#10#10,
    '   --  touche etendue (code de balayage du PC) -> sequence d''un terminal VT'#10'   procedure Push_Ext (Sc : Integer) is'#10'      E : constant Character := Character''Val (27);'#10'   begin'#10'      case Sc is'#10'         when 72 => Push (E & "[A");'#10,
    '         when 80 => Push (E & "[B");'#10'         when 77 => Push (E & "[C");'#10'         when 75 => Push (E & "[D");'#10'         when 71 => Push (E & "[H");'#10'         when 79 => Push (E & "[F");'#10'         when 82 => Push (E & "[2~");'#10,
    '         when 83 => Push (E & "[3~");'#10'         when 73 => Push (E & "[5~");'#10'         when 81 => Push (E & "[6~");'#10'         when 59 => Push (E & "OP");'#10'         when 60 => Push (E & "OQ");'#10'         when 61 => Push (E & "OR");'#10,
    '         when 62 => Push (E & "OS");'#10'         when 63 => Push (E & "[15~");'#10'         when 64 => Push (E & "[17~");'#10'         when 65 => Push (E & "[18~");'#10'         when 66 => Push (E & "[19~");'#10'         when 67 => Push (E & "[20~");'#10,
    '         when 68 => Push (E & "[21~");'#10'         when others => null;'#10'      end case;'#10'   end Push_Ext;'#10#10'   --  operations bit a bit sur des Integer : 0 ou, 1 et non, 2 et'#10'   function Mix (A, B, Op : Integer) return Integer is'#10,
    '      R : Integer := 0;'#10'      X, Y, Z : Boolean;'#10'   begin'#10'      for K in 0 .. 31 loop'#10'         X := Shr (A, K) mod 2 /= 0;'#10'         Y := Shr (B, K) mod 2 /= 0;'#10'         case Op is'#10'            when 0 => Z := X or Y;'#10,
    '            when 1 => Z := X and not Y;'#10'            when others => Z := X and Y;'#10'         end case;'#10'         if Z then R := R + Shl (1, K); end if;'#10'      end loop;'#10'      return R;'#10'   end Mix;'#10#10,
    '   --  signal Sig produit par le terminal (Ctrl+C : SIGINT) : en attente'#10'   --  s''il est bloque, sinon fin du programme (action par defaut d''Unix)'#10'   procedure Raise_Sig (Sig : Integer) is'#10'      W : constant Integer := (Sig - 1) / 32;'#10,
    '      B : constant Integer := Shl (1, (Sig - 1) mod 32);'#10'      R : Integer;'#10'   begin'#10'      if (Shr (Sig_Mask (W), (Sig - 1) mod 32)) mod 2 /= 0 then'#10'         if (Shr (Sig_Pend (W), (Sig - 1) mod 32)) mod 2 = 0 then'#10,
    '            Sig_Pend (W) := Sig_Pend (W) + B;'#10'         end if;'#10'      else'#10'         R := C_fflush (0);'#10'         Flush_All;'#10'         Os_Exit (128 + Sig);'#10'      end if;'#10'   end Raise_Sig;'#10#10'   procedure Push_Key (Ch, Sc : Integer) is'#10'   begin'#10,
    '      if Ch = 3 and Tty_Isig then'#10'         Raise_Sig (2);'#10'      elsif Ch = 0 or Ch = 16#E0# then'#10'         Push_Ext (Sc);'#10'      elsif Ch = 13 then'#10'         Push ((1 => Character''Val (10)));'#10'      elsif Ch >= 128 then'#10,
    '         --  lettre accentuee (page 850) -> UTF-8'#10'         declare'#10'            T : String (1 .. 3);'#10'            K : Integer;'#10'            C : String (1 .. 1) := (1 => Character''Val (Ch));'#10'         begin'#10,
    '            K := C850_To_Utf (Integer (C''Address), 1, Integer (T''Address));'#10'            Push (T (1 .. K));'#10'         end;'#10'      else'#10'         Push ((1 => Character''Val (Ch)));'#10'      end if;'#10'   end Push_Key;'#10#10,
    '   --  une touche est-elle prete (mode non canonique) ?'#10'   function Key_Ready return Boolean is'#10'      R : Integer;'#10'   begin'#10'      if Pend_N > 0 then return True; end if;'#10'#if OS2 then'#10'      Scr (0) := 0; Scr (1) := 0; Scr (2) := 0;'#10,
    '      R := KbdPeek (Integer (Scr''Address), 0);'#10'      return R = 0 and then (Peek_B (Integer (Scr''Address) + 2) / 64) mod 2 = 1;'#10'#elsif WIN32 then'#10'      loop'#10'         Scr (10) := 0;'#10,
    '         R := PeekConsoleInputA (GetStdHandle (-10), Integer (Scr''Address), 1, Integer (Scr''Address) + 40);'#10'         if R = 0 or Scr (10) = 0 then return False; end if;'#10,
    '         if Peek_W (Integer (Scr''Address)) = 1 and then Scr (1) /= 0 then return True; end if;'#10'         R := ReadConsoleInputA (GetStdHandle (-10), Integer (Scr''Address), 1, Integer (Scr''Address) + 40);'#10'      end loop;'#10'#else'#10,
    '      return False;'#10'#end if;'#10'   end Key_Ready;'#10#10'   --  lit une touche (mode non canonique), en attente'#10'   procedure Read_Key is'#10'      R : Integer;'#10'   begin'#10'#if OS2 then'#10'      Scr (0) := 0; Scr (1) := 0; Scr (2) := 0;'#10,
    '      R := KbdCharIn (Integer (Scr''Address), 0, 0);'#10'      if R = 0 then'#10'         Push_Key (Peek_B (Integer (Scr''Address)), Peek_B (Integer (Scr''Address) + 1));'#10'      end if;'#10'#elsif WIN32 then'#10'      loop'#10'         Scr (10) := 0;'#10,
    '         R := ReadConsoleInputA (GetStdHandle (-10), Integer (Scr''Address), 1, Integer (Scr''Address) + 40);'#10'         exit when R = 0;'#10'         if Peek_W (Integer (Scr''Address)) = 1 and then Scr (1) /= 0 then'#10'            declare'#10,
    '               Vk : constant Integer := Peek_W (Integer (Scr''Address) + 10);'#10'               Ch : constant Integer := Peek_B (Integer (Scr''Address) + 14);'#10'            begin'#10'               case Vk is'#10,
    '                  when 16#26# => Push_Ext (72);'#10'                  when 16#28# => Push_Ext (80);'#10'                  when 16#27# => Push_Ext (77);'#10'                  when 16#25# => Push_Ext (75);'#10,
    '                  when 16#24# => Push_Ext (71);'#10'                  when 16#23# => Push_Ext (79);'#10'                  when 16#2D# => Push_Ext (82);'#10'                  when 16#2E# => Push_Ext (83);'#10,
    '                  when 16#21# => Push_Ext (73);'#10'                  when 16#22# => Push_Ext (81);'#10'                  when 16#70# .. 16#79# => Push_Ext (59 + Vk - 16#70#);'#10'                  when others =>'#10,
    '                     if Ch /= 0 then Push_Key (Ch, 0); end if;'#10'               end case;'#10'            end;'#10'            exit when Pend_N > 0;'#10'         end if;'#10'      end loop;'#10'#else'#10'      R := 0;'#10'#end if;'#10'   end Read_Key;'#10#10,
    '   --  Ctrl+C tape pendant que le programme calcule : la touche est retiree'#10'   --  du clavier et devient SIGINT (comme isig d''un terminal Unix, en mode'#10'   --  canonique ou non) ; vu une fois sur 32 appels de sigpending'#10,
    '   procedure Check_Intr is'#10'      R : Integer;'#10'   begin'#10'      Intr_Cnt := Intr_Cnt + 1;'#10'      if Intr_Cnt mod 32 /= 1 or else not Tty_Isig or else not Is_Con (0) then'#10'         return;'#10'      end if;'#10'#if OS2 then'#10,
    '      Scr (0) := 0; Scr (1) := 0; Scr (2) := 0;'#10'      R := KbdPeek (Integer (Scr''Address), 0);'#10'      if R = 0 and then (Peek_B (Integer (Scr''Address) + 2) / 64) mod 2 = 1'#10'        and then Peek_B (Integer (Scr''Address)) = 3'#10'      then'#10,
    '         R := KbdCharIn (Integer (Scr''Address), 0, 0);'#10'         Raise_Sig (2);'#10'      end if;'#10'#elsif WIN32 then'#10'      Scr (10) := 0;'#10'      R := PeekConsoleInputA (GetStdHandle (-10), Integer (Scr''Address), 1, Integer (Scr''Address) + 40);'#10,
    '      if R /= 0 and then Scr (10) /= 0 and then Peek_W (Integer (Scr''Address)) = 1'#10'        and then Scr (1) /= 0 and then Peek_B (Integer (Scr''Address) + 14) = 3'#10'      then'#10,
    '         R := ReadConsoleInputA (GetStdHandle (-10), Integer (Scr''Address), 1, Integer (Scr''Address) + 40);'#10'         Raise_Sig (2);'#10'      end if;'#10'#else'#10'      R := 0;'#10'#end if;'#10'   end Check_Intr;'#10#10,
    '   function C_read (Fd, Buf, N : Integer) return Integer is'#10'      K : Integer := 0;'#10'   begin'#10'#if not LINUX then'#10'      if Fd = 0 and then not Tty_Canon and then N > 0 and then Os_Is_Console (0) then'#10'         if Pend_N = 0 then'#10,
    '            Out_Flush;'#10'            Read_Key;'#10'         end if;'#10'         while K < N and K < Pend_N loop'#10'            Poke_B (Buf + K, Character''Pos (Pend (K + 1)));'#10'            K := K + 1;'#10'         end loop;'#10,
    '         Pend (1 .. Pend_N - K) := Pend (K + 1 .. Pend_N);'#10'         Pend_N := Pend_N - K;'#10'         if Tty_Echo then K := Dev_Write (1, Buf, K); end if;'#10'         return K;'#10'      end if;'#10,
    '      if Fd = 0 and then N >= 3 and then Is_Con (0) then'#10'         --  ligne de la console (page 850) -> UTF-8'#10'         declare'#10'            T : String (1 .. 512);'#10'            C : Integer := N / 3;'#10'         begin'#10,
    '            if C > 512 then C := 512; end if;'#10'            K := Os_Read (0, Integer (T''Address), C);'#10'            if K <= 0 then return K; end if;'#10'            return C850_To_Utf (Integer (T''Address), K, Buf);'#10'         end;'#10'      end if;'#10,
    '#end if;'#10'      return Os_Read (Fd, Buf, N);'#10'   end C_read;'#10#10'   function C_write (Fd, Buf, N : Integer) return Integer is'#10'   begin'#10'      return Dev_Write (Fd, Buf, N);'#10'   end C_write;'#10#10'   function C_close (Fd : Integer) return Integer is'#10,
    '   begin'#10'      Os_Close (Fd);'#10'      return 0;'#10'   end C_close;'#10#10'   --  poll : seule l''entree en lecture (POLLIN) est geree hors de Linux'#10'   function C_poll (P, N, Ms : Integer) return Integer is'#10'      T0 : Long_Long_Integer;'#10,
    '      Fd : Integer;'#10'   begin'#10'#if LINUX then'#10'      return Syscall (168, P, N, Ms);'#10'#else'#10'      if N <= 0 then'#10'         Os_Sleep (Ms);'#10'         return 0;'#10'      end if;'#10'      Fd := Peek (P);'#10'      Poke_W (P + 6, 0);'#10,
    '      if Fd /= 0 or else Tty_Canon or else not Os_Is_Console (0) then'#10'         --  fichier, tube ou console en mode canonique : read ne bloque'#10'         --  que jusqu''a la fin de la ligne'#10'         Poke_W (P + 6, 1);'#10'         return 1;'#10,
    '      end if;'#10'      T0 := Os_Ticks;'#10'      loop'#10'         if Key_Ready then'#10'            Poke_W (P + 6, 1);'#10'            return 1;'#10'         end if;'#10'         exit when Ms >= 0 and then Os_Ticks - T0 >= Long_Long_Integer (Ms);'#10,
    '         Os_Sleep (10);'#10'      end loop;'#10'      return 0;'#10'#end if;'#10'   end C_poll;'#10#10'   --  stty (absent hors d''Unix) : modes canonique et echo de la console'#10'   function Stty (Cmd : String) return Boolean is'#10'      I, J : Integer;'#10'   begin'#10,
    '      I := Cmd''First;'#10'      while I <= Cmd''Last and then Cmd (I) = '' '' loop I := I + 1; end loop;'#10'      if Cmd''Last - I < 3 or else Cmd (I .. I + 3) /= "stty"'#10'        or else (I + 4 <= Cmd''Last and then Cmd (I + 4) /= '' '')'#10'      then'#10,
    '         return False;'#10'      end if;'#10'      I := I + 4;'#10'      while I <= Cmd''Last loop'#10'         while I <= Cmd''Last and then Cmd (I) = '' '' loop I := I + 1; end loop;'#10'         J := I;'#10,
    '         while J <= Cmd''Last and then Cmd (J) /= '' '' loop J := J + 1; end loop;'#10'         declare'#10'            W : constant String := Cmd (I .. J - 1);'#10'         begin'#10'            if W = "-icanon" or W = "cbreak" then Tty_Canon := False;'#10,
    '            elsif W = "raw" then Tty_Canon := False; Tty_Opost := False; Tty_Isig := False;'#10'            elsif W = "-isig" then Tty_Isig := False;'#10'            elsif W = "isig" then Tty_Isig := True;'#10,
    '            elsif W = "icanon" then Tty_Canon := True;'#10'            elsif W = "-raw" or W = "cooked" then Tty_Canon := True; Tty_Opost := True; Tty_Isig := True;'#10'            elsif W = "-echo" then Tty_Echo := False;'#10,
    '            elsif W = "echo" then Tty_Echo := True;'#10'            elsif W = "-opost" or W = "-onlcr" then Tty_Opost := False;'#10'            elsif W = "opost" or W = "onlcr" then Tty_Opost := True;'#10,
    '            elsif W = "sane" then Tty_Canon := True; Tty_Echo := True; Tty_Opost := True;'#10'            end if;'#10'         end;'#10'         I := J;'#10'      end loop;'#10'      return True;'#10'   end Stty;'#10#10,
    '   function C_system (Cmd : char_array) return Integer is'#10'      C : constant String := Str (Cmd);'#10'      R, K : Integer;'#10'   begin'#10'      Flush_All;'#10'      R := C_fflush (0);'#10'#if LINUX then'#10,
    '      To_Z ("/bin/sh" & Character''Val (0) & "-c" & Character''Val (0) & C);'#10'      Scr (0) := Integer (Zb''Address);'#10'      Scr (1) := Integer (Zb''Address) + 8;'#10'      Scr (2) := Integer (Zb''Address) + 11;'#10'      Scr (3) := 0;'#10,
    '      K := Syscall (2, 0, 0, 0);'#10'      if K = 0 then'#10'         R := Syscall (11, Integer (Zb''Address), Integer (Scr''Address), C_environ);'#10'         R := Syscall (1, 127, 0, 0);'#10'      end if;'#10'      if K < 0 then return -1; end if;'#10,
    '      Scr (4) := 0;'#10'      R := Syscall (7, K, Integer (Scr''Address) + 16, 0);'#10'      return Scr (4);'#10'#else'#10'      if Stty (C) then return 0; end if;'#10'      declare'#10'         Sh : constant String := Get_Env ("COMSPEC");'#10,
    '         Prog : constant String := (if Sh = "" then "CMD.EXE" else Sh);'#10'      begin'#10'#if OS2 then'#10'         To_Z (Prog & Character''Val (0) & "/C " & C & Character''Val (0));'#10'         K := Prog''Length + 4 + C''Length + 1;'#10,
    '         Zb (K + 1) := Character''Val (0);'#10'         Scr (0) := 0; Scr (1) := 0;'#10'         R := DosExecPgm (Integer (Scr''Address) + 32, 64, 0, Integer (Zb''Address), 0, Integer (Scr''Address), Integer (Zb''Address));'#10,
    '         if R /= 0 then return -1; end if;'#10'         return Scr (1);'#10'#elsif WIN32 then'#10'         To_Z (Prog & " /C " & C);'#10'         for I in 0 .. 63 loop Scr (I) := 0; end loop;'#10'         Scr (0) := 68;'#10,
    '         if CreateProcessA (0, Integer (Zb''Address), 0, 0, 1, 0, 0, 0, Integer (Scr''Address), Integer (Scr''Address) + 128) = 0 then'#10'            return -1;'#10'         end if;'#10'         R := WaitForSingleObject (Scr (32), -1);'#10,
    '         Scr (40) := 0;'#10'         R := GetExitCodeProcess (Scr (32), Integer (Scr''Address) + 160);'#10'         R := CloseHandle (Scr (32));'#10'         R := CloseHandle (Scr (33));'#10'         return Scr (40);'#10'#else'#10'         return -1;'#10'#end if;'#10,
    '      end;'#10'#end if;'#10'   end C_system;'#10#10'   ---------------------------------------------------------------- signaux'#10#10'   --  ensembles de signaux : bit (Sig - 1) du mot (Sig - 1) / 32'#10,
    '   function C_sigemptyset (S : Integer) return Integer is'#10'   begin'#10'      Mem_Set (S, 0, 8);'#10'      return 0;'#10'   end C_sigemptyset;'#10#10'   function C_sigfillset (S : Integer) return Integer is'#10'   begin'#10'      Mem_Set (S, 255, 8);'#10,
    '      return 0;'#10'   end C_sigfillset;'#10#10'   function C_sigaddset (S, Sig : Integer) return Integer is'#10'      A : constant Integer := S + 4 * ((Sig - 1) / 32);'#10'      B : constant Integer := Shl (1, (Sig - 1) mod 32);'#10'   begin'#10,
    '      if Sig < 1 or Sig > 64 then return -1; end if;'#10'      if (Peek (A) / B) mod 2 = 0 then Poke (A, Peek (A) + B); end if;'#10'      return 0;'#10'   end C_sigaddset;'#10#10'   function C_sigdelset (S, Sig : Integer) return Integer is'#10,
    '      A : constant Integer := S + 4 * ((Sig - 1) / 32);'#10'      B : constant Integer := Shl (1, (Sig - 1) mod 32);'#10'   begin'#10'      if Sig < 1 or Sig > 64 then return -1; end if;'#10,
    '      if (Peek (A) / B) mod 2 /= 0 then Poke (A, Peek (A) - B); end if;'#10'      return 0;'#10'   end C_sigdelset;'#10#10'   function C_sigismember (S, Sig : Integer) return Integer is'#10'   begin'#10'      if Sig < 1 or Sig > 64 then return -1; end if;'#10,
    '      if Shr (Peek (S + 4 * ((Sig - 1) / 32)), (Sig - 1) mod 32) mod 2 /= 0 then return 1; end if;'#10'      return 0;'#10'   end C_sigismember;'#10#10'   function C_sigprocmask (How, S, Old : Integer) return Integer is'#10'   begin'#10'#if LINUX then'#10,
    '      return Syscall (126, How, S, Old);'#10'#else'#10'      if Old /= 0 then'#10'         Poke (Old, Sig_Mask (0));'#10'         Poke (Old + 4, Sig_Mask (1));'#10'      end if;'#10'      if S /= 0 then'#10'         for W in 0 .. 1 loop'#10'            declare'#10,
    '               V : constant Integer := Peek (S + 4 * W);'#10'            begin'#10'               case How is'#10'                  when 0 => Sig_Mask (W) := Mix (Sig_Mask (W), V, 0);'#10,
    '                  when 1 => Sig_Mask (W) := Mix (Sig_Mask (W), V, 1);'#10'                  when 2 => Sig_Mask (W) := V;'#10'                  when others => return -1;'#10'               end case;'#10'            end;'#10'         end loop;'#10'      end if;'#10,
    '      return 0;'#10'#end if;'#10'   end C_sigprocmask;'#10#10'   function C_sigpending (S : Integer) return Integer is'#10'   begin'#10'#if LINUX then'#10'      return Syscall (73, S, 0, 0);'#10'#else'#10'      Check_Intr;'#10,
    '      Poke (S, Mix (Sig_Pend (0), Sig_Mask (0), 2));'#10'      Poke (S + 4, Mix (Sig_Pend (1), Sig_Mask (1), 2));'#10'      return 0;'#10'#end if;'#10'   end C_sigpending;'#10#10'   --  sigwait : un signal bloque et en attente est retire en l''ignorant'#10,
    '   --  un instant (Linux)'#10'   function C_sigwait (S, Sig : Integer) return Integer is'#10'      R : Integer;'#10'   begin'#10'#if LINUX then'#10'      Scr (20) := 0;'#10'      R := Syscall (73, Integer (Scr''Address) + 80, 0, 0);'#10'      for K in 1 .. 31 loop'#10,
    '         if C_sigismember (S, K) = 1 and then C_sigismember (Integer (Scr''Address) + 80, K) = 1 then'#10'            R := Syscall (48, K, 1, 0);'#10'            R := Syscall (48, K, 0, 0);'#10'            Poke (Sig, K);'#10'            return 0;'#10,
    '         end if;'#10'      end loop;'#10'      return 4;'#10'#else'#10'      --  premier signal de S en attente : il est retire (sans attendre)'#10'      for K in 1 .. 64 loop'#10'         if C_sigismember (S, K) = 1'#10,
    '           and then Shr (Sig_Pend ((K - 1) / 32), (K - 1) mod 32) mod 2 /= 0'#10'         then'#10'            Sig_Pend ((K - 1) / 32) := Sig_Pend ((K - 1) / 32) - Shl (1, (K - 1) mod 32);'#10'            Poke (Sig, K);'#10'            return 0;'#10,
    '         end if;'#10'      end loop;'#10'      return 4;'#10'#end if;'#10'   end C_sigwait;'#10#10'   ---------------------------------------------------------------- divers'#10#10'   function C_statvfs (Path : char_array; Buf : Integer) return Integer is'#10,
    '      P : constant String := Str (Path);'#10'      D, R : Integer := 0;'#10'   begin'#10'      Mem_Set (Buf, 0, 44);'#10'#if LINUX then'#10'      To_Z (P);'#10'      if Syscall (99, Integer (Zb''Address), Integer (Scr''Address), 0) /= 0 then return -1; end if;'#10,
    '      Poke (Buf, Scr (1));'#10'      if Scr (10) /= 0 then Poke (Buf + 4, Scr (10)); else Poke (Buf + 4, Scr (1)); end if;'#10'      Poke (Buf + 8, Scr (2));'#10'      Poke (Buf + 12, Scr (3));'#10'      Poke (Buf + 16, Scr (4));'#10'      return 0;'#10,
    '#elsif OS2 then'#10'      if P''Length >= 2 and then P (P''First + 1) = '':'' then'#10'         D := Character''Pos (Upper (P (P''First))) - 64;'#10'      end if;'#10'      if DosQueryFSInfo (D, 1, Integer (Scr''Address), 18) /= 0 then return -1; end if;'#10,
    '      Poke (Buf, Scr (1) * Peek_W (Integer (Scr''Address) + 16));'#10'      Poke (Buf + 4, Scr (1) * Peek_W (Integer (Scr''Address) + 16));'#10'      Poke (Buf + 8, Scr (2));'#10'      Poke (Buf + 12, Scr (3));'#10'      Poke (Buf + 16, Scr (3));'#10,
    '      return 0;'#10'#elsif WIN32 then'#10'      if P''Length >= 2 and then P (P''First + 1) = '':'' then'#10'         To_Z (P (P''First .. P''First + 1) & "\");'#10'         D := Integer (Zb''Address);'#10'      end if;'#10,
    '      if GetDiskFreeSpaceA (D, Integer (Scr''Address), Integer (Scr''Address) + 4, Integer (Scr''Address) + 8, Integer (Scr''Address) + 12) = 0 then'#10'         return -1;'#10'      end if;'#10'      Poke (Buf, Scr (0) * Scr (1));'#10,
    '      Poke (Buf + 4, Scr (0) * Scr (1));'#10'      Poke (Buf + 8, Scr (3));'#10'      Poke (Buf + 12, Scr (2));'#10'      Poke (Buf + 16, Scr (2));'#10'      return 0;'#10'#else'#10'      return -1;'#10'#end if;'#10'   end C_statvfs;'#10#10,
    '   procedure C_exit (Code : Integer) is'#10'      R : Integer;'#10'   begin'#10'      R := C_fflush (0);'#10'      Flush_All;'#10'      Os_Exit (Code);'#10'   end C_exit;'#10#10'   function C_usleep (Us : Integer) return Integer is'#10'   begin'#10,
    '      Os_Sleep (Us / 1000);'#10'      return 0;'#10'   end C_usleep;'#10#10'   function C_sleep (S : Integer) return Integer is'#10'   begin'#10'      Os_Sleep (S * 1000);'#10'      return 0;'#10'   end C_sleep;'#10#10,
    '   --  environ : tableau de pointeurs vers '#194#171' NOM=valeur '#194#187', termine par 0'#10'   procedure Make_Environ is'#10'      P, I, N, T : Integer;'#10'   begin'#10'#if LINUX then'#10'      P := Startup (0);'#10'      C_environ := P + 8 + 4 * Peek (P);'#10'#else'#10,
    '#if OS2 then'#10'      P := Startup (1);'#10'#elsif WIN32 then'#10'      P := GetEnvironmentStringsA;'#10'#else'#10'      P := Peek_W (Startup (0) * 65536 + 16#2C#) * 65536;'#10'#end if;'#10'      N := 0;'#10'      if P /= 0 then'#10'         I := P;'#10,
    '         while Peek_B (I) /= 0 loop'#10'            N := N + 1;'#10'            while Peek_B (I) /= 0 loop I := I + 1; end loop;'#10'            I := I + 1;'#10'         end loop;'#10'      end if;'#10'      T := Alloc (4 * (N + 1));'#10'      I := P;'#10,
    '      for K in 0 .. N - 1 loop'#10'         Poke (T + 4 * K, I);'#10'         while Peek_B (I) /= 0 loop I := I + 1; end loop;'#10'         I := I + 1;'#10'      end loop;'#10'      Poke (T + 4 * N, 0);'#10'      C_environ := T;'#10'#end if;'#10'   end Make_Environ;'#10#10,
    'begin'#10'   Make_Environ;'#10'end Z_Libc;'#10#10#10);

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

{ ---------------- fichier ELF i386 (cible cachee /T:LINUX) ---------------- }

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
  { en-tete ELF }
  OB($7F); OStr('ELF'); OB(1); OB(1); OB(1); OB(0);
  OD(0); OD(0);
  OW(2); OW(3); OD(1);
  OD(CodeVA + EntryCode);
  OD(52); OD(0); OD(0);
  OW(52); OW(32); OW(1); OW(40); OW(0); OW(0);
  { programme : un seul segment RWX }
  OD(1); OD(0); OD(Base); OD(Base); OD(FileLen); OD(MemLen); OD(7); OD($1000);
  OPad(CodeOfs);
  For I := 0 To CodeB.Len - 1 Do OB(CodeB.P^[I]);
  OPad(DataOfs);
  For I := 0 To DataB.Len - 1 Do OB(DataB.P^[I]);
End;

{ ---------------- bibliotheque integree ---------------- }

{ Corriger ADAC : la bibliotheque est en deux parties. La premiere
  (ZLIB_LINES[1..ZLIB_EXT - 1]) est analysee au demarrage, comme avant ;
  la seconde (ASCII, Interfaces.C.Strings, Ordered_Maps,
  Indefinite_Ordered_Maps, Ada.Directories, Z_Libc) seulement quand un
  programme cite l'une de ses unites (EnsureUnit, ASCII, pragma Import
  d'une fonction C) : son arbre syntaxique prendrait 1,3 Mo de plus a
  chaque compilation (ADAC ne tenait plus dans OS2-Zero avec 32 Mo). Les
  lignes de la seconde partie gardent leur numero dans ADALIB (elle est
  precedee d'autant de fins de ligne que la premiere en contient). }
Var
  LibBaseLines : LongInt;
  LibExtDone : Boolean;

Procedure LoadLibrarySource;
Var B : TBuf; I : LongInt;
Begin
  BufInit(B);
  For I := 1 To ZLIB_EXT - 1 Do BufStr(B, ZLIB_LINES[I]);
  LibBaseLines := 0;
  For I := 0 To B.Len - 1 Do If B.P^[I] = 10 Then Inc(LibBaseLines);
  LibExtDone := False;
  SrcName[0] := 'ADALIB';
  ParseBuffer(B, 0);
End;

Procedure LoadLibraryExt;
Var B : TBuf; I : LongInt;
Begin
  If LibExtDone Then Exit;
  LibExtDone := True;
  BufInit(B);
  BufNeed(B, LibBaseLines);
  FillChar(B.P^[0], LibBaseLines, 10);
  B.Len := LibBaseLines;
  For I := ZLIB_EXT To ZLIB_COUNT Do BufStr(B, ZLIB_LINES[I]);
  ParseBuffer(B, 0);
End;

{ unite de la seconde partie de la bibliotheque }
Function IsLibExtUnit(Const Nm : String) : Boolean;
Begin
  IsLibExtUnit := (Nm = 'ASCII') Or (Nm = 'INTERFACES.C.STRINGS') Or (Nm = 'ADA.DIRECTORIES') Or
    (Nm = 'ADA.CONTAINERS.ORDERED_MAPS') Or (Nm = 'ADA.CONTAINERS.INDEFINITE_ORDERED_MAPS') Or
    (Nm = 'Z_LIBC');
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

Procedure CheckBodies;
Var I : LongInt; E : PEnt; P : PPending;
Begin
  For I := 0 To SubAllCnt - 1 Do
  Begin
    E := PEnt(SubAll^[I]);
    If (E^.Sub <> Nil) And (E^.Sub^.Body = Nil) And Not E^.Sub^.Abstr And (E^.Sub^.Intr = 0) And (E^.Sub^.ImpDll = 0) And
       (E^.Sub^.Alias = Nil) And (E^.Sub^.PredefOp = 0) Then
    Begin
      If E^.Lib Or (((E^.Cl Shr 16) And $FF) = 0) Then
        ErrorNoPos('biblioth' + #138 + 'que : corps absent pour ' + FullName(E))
      Else
        ErrorAt(E^.Ln, E^.Cl, 'corps absent pour ''' + DispOf(E^.Name) + '''');
    End;
  End;
  P := Pendings;
  While P <> Nil Do
  Begin
    ErrorAt(P^.Inst^.Ln, P^.Inst^.Cl, 'corps du g' + #130 + 'n' + #130 + 'rique ''' + DispOf(P^.GE^.Name) + ''' introuvable');
    P := P^.Next;
  End;
End;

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

Procedure BuildElabOrder;
Var I : LongInt; Tmp : Array[1..2 * MAX_UNITS] Of LongInt; N, K, Z : LongInt;
Begin
  N := 0;
  Z := FindUnit('Z_RT');
  If Z > 0 Then
  Begin
    If Units[Z]^.ElabS > 0 Then Begin Inc(N); Tmp[N] := Units[Z]^.ElabS; End;
    If Units[Z]^.ElabB > 0 Then Begin Inc(N); Tmp[N] := Units[Z]^.ElabB; End;
  End;
  { specifications dans l'ordre des dependances }
  For I := 1 To ElabCnt Do
  Begin
    For K := 1 To UnitCnt Do
      If (K <> Z) And (Units[K]^.ElabS = ElabOrder[I]) Then Begin Inc(N); Tmp[N] := ElabOrder[I]; End;
  End;
  { corps de la bibliotheque, puis corps du programme }
  For I := 1 To ElabCnt Do
    For K := 1 To UnitCnt Do
      If (K <> Z) And (Units[K]^.ElabB = ElabOrder[I]) And (Units[K]^.BodyFile = 0) Then Begin Inc(N); Tmp[N] := ElabOrder[I]; End;
  For I := 1 To ElabCnt Do
    For K := 1 To UnitCnt Do
      If (K <> Z) And (Units[K]^.ElabB = ElabOrder[I]) And (Units[K]^.BodyFile <> 0) Then Begin Inc(N); Tmp[N] := ElabOrder[I]; End;
  ElabCnt := N;
  For I := 1 To N Do ElabOrder[I] := Tmp[I];
End;

Procedure Compile;
Var I, K, Z, Pass : LongInt; Changed, Ok : Boolean; Nm : String;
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
  PpSyms := ';ADAC;';
  Case Opt.Platform Of
    PL_OS2 : PpSyms := PpSyms + 'OS2;';
    PL_WIN32 : PpSyms := PpSyms + 'WIN32;WINDOWS;';
    PL_DOS : PpSyms := PpSyms + 'DOS;MSDOS;';
    PL_LINUX : PpSyms := PpSyms + 'LINUX;';
  End;
  If Opt.OutFile = '' Then Opt.OutFile := ChangeExt(SrcName[1], '.EXE');
  MainFile := SrcName[1];
  { lecture et analyse syntaxique }
  StdInit;
  BackendInit;
  PrgFile(0, SrcCnt, 0, 'Biblioth' + #138 + 'ques');
  PrgSet(5, 0);
  LoadLibrarySource;
  K := SrcCnt;
  SrcCnt := 0;
  For I := 1 To K Do
  Begin
    Nm := SrcName[I];
    If Not FileExists(Nm) Then
    Begin
      ErrorNoPos('fichier source introuvable : ' + Nm);
      Continue;
    End;
    ParseSourceFile(Nm);
  End;
  StepDone('analyse');
  If ErrCnt > 0 Then Begin DelFile(Opt.OutFile); Finish(False); End;
  { semantique et code }
  PrgSet(3, 35);
  Z := FindUnit('Z_RT');
  If Z = 0 Then Fatal('biblioth' + #138 + 'que : Z_Rt absent');
  AnalyzeSpec(Z);
  SSPtrOfs := BssOfName('SS_PTR');
  CurLineOfs := BssOfName('CUR_LINE');
  AnalyzeBody(Z);
  PrgSet(4, 50);
  For I := 1 To UnitCnt Do
    If (Units[I]^.SpecFile > 0) Or (Units[I]^.BodyFile > 0) Then
    Begin
      AnalyzeSpec(I);
      If ErrLimitHit Then Break;
    End;
  { corps : programme et bibliotheque (jusqu'a stabilite) }
  Pass := 0;
  Repeat
    Changed := False;
    For I := 1 To UnitCnt Do
    Begin
      If ErrLimitHit Then Break;
      If (Units[I]^.State = 2) And (Units[I]^.BState = 0) Then
      Begin
        If (Units[I]^.Body = Nil) And Not Units[I]^.Searched And (Units[I]^.SpecFile <> 0) Then
        Begin
          Units[I]^.Searched := True;
          SearchUnitFiles(Units[I]^.Name);
        End;
        If Units[I]^.Body <> Nil Then
        Begin
          AnalyzeBody(I);
          Changed := True;
        End;
      End;
    End;
    Inc(Pass);
  Until Not Changed Or (Pass > 50) Or ErrLimitHit;
  If MainUnit = 0 Then ErrorNoPos('aucune unit' + #130 + ' de compilation dans ' + MainFile)
  Else If Not Units[MainUnit]^.IsSub And Not Opt.SyntaxOnly Then
    ErrorNoPos('le fichier principal doit contenir un sous-programme principal (' + Units[MainUnit]^.Name + ' est un paquetage)');
  CheckBodies;
  StepDone('code');
  If ErrCnt > 0 Then Begin DelFile(Opt.OutFile); Finish(False); End;
  If Opt.SyntaxOnly Then Finish(True);
  { edition des liens }
  PrgSet(5, 80);
  BuildElabOrder;
  GenEntry;
  FillDTs;
  CompileRtFuncs;
  If ErrCnt > 0 Then Begin DelFile(Opt.OutFile); Finish(False); End;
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
  If ErrCnt > 0 Then Begin DelFile(Opt.OutFile); Finish(False); End;
  Verbose('Code : ' + IStr(CodeB.Len) + ' octets, donn' + #130 + 'es : ' + IStr(DataB.Len) + ' octets, z' + #130 + 'ro : ' + IStr(BssSize) + ' octets, ' + IStr(FnCnt) + ' fonctions');
  ExeSize := OutB.Len;
  If Opt.MapFile Then WriteMap;
  DelFile(Opt.OutFile);
  Ok := SaveFile(Opt.OutFile, OutB);
  If Not Ok Then
  Begin
    ErrorNoPos('impossible d''' + #130 + 'crire le fichier ' + Opt.OutFile);
    Finish(False);
  End;
  {$IFNDEF OS2PC}
  If Opt.Platform = PL_LINUX Then
  Begin
    { droit d'execution }
  End;
  {$ENDIF}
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
  HelpLine('Usage : ADAC [options] fichier.adb [autres.adb/.ads ...]   (options / ou -)');
  HelpLine(' /T:OS2         ex' + #130 + 'cutable LX 32 bits pour OS/2 et OS2-Zero (d' + #130 + 'faut)');
  HelpLine(' /T:WIN         ex' + #130 + 'cutable PE 32 bits pour Windows (console) et OS2-Zero');
  HelpLine(' /T:DOS         ex' + #130 + 'cutable MZ 8086 pour MS-DOS (mod' + #138 + 'le 16 bits)');
  HelpLine(' /O:fichier     nom de l''ex' + #130 + 'cutable (d' + #130 + 'faut : nom du premier source)');
  HelpLine(' /I:r' + #130 + 'p         r' + #130 + 'pertoire des unit' + #130 + 's (with), r' + #130 + 'p' + #130 + 'table, ou /I:A;B');
  HelpLine(' /SYNTAX        analyse seulement, sans ex' + #130 + 'cutable');
  HelpLine(' /ERRLIMIT:n    arr' + #136 + 't apr' + #138 + 's n erreurs (d' + #130 + 'faut 100)');
  HelpLine(' /FULLPATHS     chemins complets dans les messages');
  HelpLine(' /NOLOGO        sans le titre');
  HelpLine(' /NOCHECKS      sans contr' + #147 + 'les ' + #133 + ' l''ex' + #130 + 'cution (pragma Suppress)');
  HelpLine(' /NOWARN        sans avertissements');
  HelpLine(' /STACK:octets  taille de la pile (d' + #130 + 'faut 1 Mo)');
  HelpLine(' /PRG           progression dans \SHAREMEM\ZADAC.PRG (Ada Developer)');
  HelpLine(' /V, /TIME      d' + #130 + 'tails des ' + #130 + 'tapes, dur' + #130 + 'e de chaque ' + #130 + 'tape');
  HelpLine(' /?, /H         cette aide ; codes de sortie : 0 r' + #130 + 'ussite, 1 erreurs, 2 usage');
  HelpLine('Unit' + #130 + 's : r' + #130 + 'pertoire du source, puis /I: ; A.B -> a-b.ads, a-b.adb (et 8.3).');
  HelpLine('Biblioth' + #138 + 'que int' + #130 + 'gr' + #130 + 'e : Ada.Text_IO (Integer_IO, Float_IO...), Ada.Strings.*,');
  HelpLine('Ada.Characters.*, Ada.Numerics.* (Elementary_Functions, Float_Random,');
  HelpLine('Discrete_Random), Ada.Command_Line, Ada.Calendar, Ada.Exceptions, Unchecked_*,');
  HelpLine('Ada.Containers.Vectors, Ada.Containers.(Indefinite_)Ordered_Maps,');
  HelpLine('Ada.Directories, Ada.Real_Time, Interfaces.C, Interfaces.C.Strings, ASCII,');
  HelpLine('System ; fonctions C (pragma Import (C, ...) sans DLL : fopen, fread, poll,');
  HelpLine('isatty, system, sigprocmask, statvfs, environ...) emul' + #130 + 'es par Z_Libc.');
End;

Procedure Logo;
Begin
  If Opt.NoLogo Or Opt.Quiet Then Exit;
  OutLine('ADAC ' + ADAC_VERSION + ' - compilateur Ada pour OS/2, Windows et DOS (OS2-Zero)');
  If Not Opt.Help Then OutLine('');
End;

Procedure UsageError(Const S : String);
Begin
  OutLine('ADAC: erreur: ' + S);
  OutLine('ADAC /? pour l''aide');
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
  If Opt.Version Then Begin OutLine('ADAC ' + ADAC_VERSION); Halt(EXIT_OK); End;
  If SrcCnt = 0 Then UsageError('aucun fichier source');
  NoChecks := Opt.NoChecks;
  LexInitNames;
  Compile;
End.
