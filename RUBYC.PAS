{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: RUBYC - compilateur Ruby pour OS/2, Windows et DOS.
}

{
  RUBYC - compilateur Ruby en un seul fichier pour OS2-Zero
  =========================================================

  RUBYC lit un programme Ruby (.RB) et ecrit lui-meme un executable natif,
  sans interpreteur, sans assembleur ni editeur de liens externes :

    RUBYC programme.rb                  -> programme.exe (OS/2, LX)
    RUBYC /T:WIN programme.rb           -> PE Win32 (KERNEL32)
    RUBYC /T:DOS programme.rb           -> MZ MS-DOS 16 bits (8086 + 8087)
    RUBYC /O:SORTIE.EXE programme.rb    -> nom de sortie

  Options : /T:OS2 /T:WIN /T:DOS (ou /OS2 /WIN /DOS), /O:fichier (-o),
  /I:rep1;rep2 (repertoires des require "nom"), /SYNTAX (-c, analyse
  seulement), /ERRLIMIT:n, /FULLPATHS, /NOLOGO, /Q,
  /V, /TIME, /STACK:n, /NOWARN (-W0), /PRG (progression dans la memoire
  partagee \SHAREMEM\ZRUBYC.PRG, lue par Ruby Developer), /VERSION
  (--version, -v) et /? (--help). Codes de sortie : 0 reussite, 1 erreurs
  dans le programme, 2 ligne de commande incorrecte.

  Les messages ont la forme fichier.rb(ligne,colonne): erreur: texte
  (ou avertissement:), comme les autres compilateurs d'OS2-Zero, pour que
  l'environnement (Ruby Developer) place le curseur sur la faute.

  Fonctionnement :

  1. Lexeur (partie 2) : tout le fichier est decoupe en jetons (mots
     clefs, identificateurs, constantes, @variables, $globales,
     symboles, nombres entiers et reels, chaines avec interpolation,
     heredocs, %w %i %q %Q, expressions regulieres /.../). Les lettres
     accentuees des chaines (UTF-8) sont converties en page de code 850.
  2. Analyseur (partie 3) : descente recursive qui construit l'arbre
     (AST) et les portees ; une variable locale capturee par un bloc est
     rangee dans un environnement sur le tas (fermetures).
  3. Production (partie 7) : l'arbre devient le code intermediaire (IR)
     d'une machine a pile, puis le generateur 80386 (partie 6) ou 8086
     (partie 6 bis) produit le code machine ; les ecrivains LX, PE et MZ
     ecrivent l'executable.
  4. Bibliotheque (partie 5) : integree au compilateur sous forme de
     lignes de texte. La bibliotheque "brute" (systeme, objets, envoi
     des messages, entiers longs, reels, chaines, tableaux, dictionnaires,
     expressions regulieres...) est ecrite dans un Ruby reduit ou toutes
     les valeurs sont des mots de la machine (peek, poke, alloc...) ; le
     prelude (Enumerable, Comparable, format, Struct, Set, Time...) est en
     Ruby ordinaire. Seules les methodes utilisees par le programme sont
     compilees (elagage).

  Representation des valeurs : mot de 32 bits ; entier (n shl 1) or 1,
  nil 0, true 2, false 4, symbole (numero shl 2) or 2, sinon adresse d'un
  objet [classe][type]... Les entiers debordent en entiers longs
  (Bignum, base 10000), les reels sont des doubles IEEE. Les methodes
  recoivent (self, argc, argv, bloc) ; l'envoi des messages passe par un
  cache global (classe, symbole) -> methode. Exceptions, break, next,
  return dans les blocs, ensure et retry reposent sur les cadres de
  reprise (TRYENTER) du code intermediaire.

  Le langage reconnu : classes (heritage, super, attr_*, methodes de
  classe, class << self), modules (include, extend, module_function),
  methodes (arguments par defaut, *args, **opts, mots clefs, &bloc),
  blocs, proc et lambda, yield, if/unless/case/when/while/until/for/loop,
  modificateurs, begin/rescue/else/ensure/retry, raise, catch/throw,
  Integer (entiers longs), Float, String, Symbol, Array, Hash, Range,
  Regexp, Struct, Set, Time, Comparable, Enumerable, Enumerator, format,
  puts/print/p/gets, File, require_relative (fichier a cote du source)
  et require (repertoires /I:, ignore s'il est introuvable). Limites :
  pas de ramasse-miettes (la memoire est rendue a la fin du programme ;
  sous MS-DOS le tas est la memoire conventionnelle libre, 150 a 250 Ko),
  pas de fils (Thread, Fiber), pas d'eval, pas de filtrage de motifs
  (case ... in), pas de Rational ni de Complex ; les chaines sont des
  suites d'octets (length compte les octets ; les accents des litteraux
  sont en page 850 sur les trois cibles) ; sous MS-DOS un objet ne
  depasse pas 64 Ko.

  Demande 372 (gwbasic.rb de corail-Red) : fichiers et repertoires du
  systeme sur les quatre cibles (Dir.pwd/chdir/mkdir/rmdir/children/
  entries/glob/exist?/empty?, File.rename/directory?/file?/writable?/
  binread/binwrite/stat, File.open avec File::RDWR|CREAT... ou "r+",
  seek/pos/rewind/read(n)/getc/readpartial sur un vrai descripteur,
  Errno::EEXIST/ENOTDIR/ENOTEMPTY..., ENV), Array#pack et String#unpack
  (a A Z x U H m C S L Q n N v V e E f d g G), system, IO.popen en
  lecture (sortie dans un fichier temporaire de TMP), IO.select
  (approche : toujours pret), trap/Signal, Gem.win_platform?, tty?, et
  dans les expressions regulieres (?<=...) et (?<!...). Tout est dans
  des gardes "if __lazy(:nom...)" de la bibliotheque : rien n'est
  produit si le programme n'emploie pas ces noms (les exemples restent
  identiques octet pour octet) ; IoExtUse et LookbUse (partie 7)
  marquent les noms synthetiques __io_ext et __re_lookbehind d'apres
  le programme. IO.popen en ecriture leve NotImplementedError.

  Compilation : OS2PC -Q RUBYC.PAS RUBYC.EXE (cible -COS2 par defaut) ;
  le meme source se compile avec Free Pascal (fpc -Mtp RUBYC.PAS) pour des
  essais sous Linux, ou RUBYC accepte en plus la cible cachee /T:LINUX
  (ELF i386, appels systeme int 80h). Le dorsal (IR, generateurs 80386 et
  8086, ecrivains LX/PE/MZ/ELF) vient de MODULA2C.PAS.
}

Program RUBYC;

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
  RBC_VERSION = '1.0';
  RBC_DATE    = '2026';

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
  { GTmp : intermediaire des affectations "Tab^[i].champ := fonction" ou la
    fonction peut agrandir Tab (Grow le deplace) : OS2PC calcule l'adresse
    de la destination avant d'appeler la fonction ; on range donc d'abord
    le resultat dans GTmp, puis on le copie dans le tableau }
  GTmp : LongInt;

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
  { sans toucher a SCur (une chaine peut etre en cours de lecture) }
  Inc(SLitCnt);
  If SLitCnt >= SLitCap Then Grow(Pointer(SLitStart), SLitCap, SLitCnt + 1, 4);
  If SLitCnt >= SLitCap2 Then Grow(Pointer(SLitLen), SLitCap2, SLitCnt + 1, 4);
  If SPoolLen + Length(S) + 1 > SPoolCap Then Grow(Pointer(SPool), SPoolCap, SPoolLen + Length(S) + 1, 1);
  SLitStart^[SLitCnt] := SPoolLen;
  SLitLen^[SLitCnt] := Length(S);
  For I := 1 To Length(S) Do SPool^[SPoolLen + I - 1] := Ord(S[I]);
  Inc(SPoolLen, Length(S));
  SLitOf := SLitCnt;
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
  PrgMem : PLongArr;         { \SHAREMEM\ZRUBYC.PRG (ou Nil) }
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
  S := '\SHAREMEM\ZRUBYC.PRG';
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
  If (F > SrcCnt) Or (Ln <= 0) Then Begin PosText := 'RUBYC'; Exit; End;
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
    OutLine('RUBYC: erreur: ' + Msg);
  If (Opt.ErrorLimit > 0) And (ErrCnt >= Opt.ErrorLimit) Then
  Begin
    ErrLimitHit := True;
    OutLine('RUBYC: erreur: trop d''erreurs, la compilation s''arr' + #136 + 'te');
  End;
  If PrgMem <> Nil Then PrgMem^[5] := ErrCnt;
End;

Procedure ErrorNoPos(Const Msg : String);
Begin
  Inc(ErrCnt);
  OutLine('RUBYC: erreur: ' + Msg);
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
  OutLine('RUBYC: erreur: erreur interne : ' + Msg);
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
{ Partie 2 - Lexeur Ruby                                               }
{ ==================================================================== }
{ Le lexeur lit tout un fichier et range les jetons dans des tableaux  }
{ (TokK sorte, TokV valeur, TokX complement, TokLn ligne, TokCl        }
{ colonne + fichier * 65536, TokSp espace avant le jeton). Les chaines }
{ interpolees "a#(x)b" deviennent DSTR_BEG, STRPART "a", INTERP_BEG,   }
{ jetons de x, INTERP_END, STRPART "b", DSTR_END : l'analyseur traite  }
{ l'expression comme une autre. Les fins de ligne sont des jetons NL   }
{ (sauf apres une virgule, un operateur ou une parenthese ouverte, et  }
{ avant une ligne qui commence par .methode) ; le point-virgule aussi. }
{ Les chaines litterales en UTF-8 sont converties en page de code 850  }
{ (console d'OS/2, de MS-DOS et de Windows) sauf pour /T:LINUX.        }
{ ==================================================================== }

Const
  TK_EOF = 0; TK_NL = 1; TK_INT = 2; TK_BIGINT = 3; TK_FLOAT = 4; TK_STR = 5;
  TK_DSTR_BEG = 6; TK_STRPART = 7; TK_INTERP_BEG = 8; TK_INTERP_END = 9;
  TK_DSTR_END = 10; TK_SYM = 11; TK_DSYM_BEG = 12; TK_IDENT = 13; TK_CONST = 14;
  TK_IVAR = 15; TK_CVAR = 16; TK_GVAR = 17; TK_LABEL = 18; TK_KW = 19; TK_OP = 20;
  TK_WORDS_BEG = 21; TK_WORDS_END = 22; TK_SYMWORDS_BEG = 23; TK_REGEX = 24;
  TK_DREGEX_BEG = 25; TK_DSTR_LABEL = 26;

  KW_ALIAS = 1; KW_AND = 2; KW_BEGIN = 3; KW_BREAK = 4; KW_CASE = 5; KW_CLASS = 6;
  KW_DEF = 7; KW_DEFINED = 8; KW_DO = 9; KW_ELSE = 10; KW_ELSIF = 11; KW_END = 12;
  KW_ENSURE = 13; KW_FALSE = 14; KW_FOR = 15; KW_IF = 16; KW_IN = 17; KW_MODULE = 18;
  KW_NEXT = 19; KW_NIL = 20; KW_NOT = 21; KW_OR = 22; KW_REDO = 23; KW_RESCUE = 24;
  KW_RETRY = 25; KW_RETURN = 26; KW_SELF = 27; KW_SUPER = 28; KW_THEN = 29;
  KW_TRUE = 30; KW_UNDEF = 31; KW_UNLESS = 32; KW_UNTIL = 33; KW_WHEN = 34;
  KW_WHILE = 35; KW_YIELD = 36; KW_METHOD = 37; KW_FILE = 38; KW_LINE = 39;
  KW_BEGINUP = 40; KW_ENDUP = 41;
  KW_COUNT = 41;
  KW_NAMES : Array[1..KW_COUNT] Of String[12] = (
    'alias', 'and', 'begin', 'break', 'case', 'class', 'def', 'defined?', 'do',
    'else', 'elsif', 'end', 'ensure', 'false', 'for', 'if', 'in', 'module', 'next',
    'nil', 'not', 'or', 'redo', 'rescue', 'retry', 'return', 'self', 'super',
    'then', 'true', 'undef', 'unless', 'until', 'when', 'while', 'yield',
    '__method__', '__FILE__', '__LINE__', 'BEGIN', 'END');

  OP_PLUS = 1; OP_MINUS = 2; OP_STAR = 3; OP_SLASH = 4; OP_PERCENT = 5; OP_POW = 6;
  OP_EQ = 7; OP_NE = 8; OP_EQQ = 9; OP_MATCH = 10; OP_NMATCH = 11; OP_LT = 12;
  OP_LE = 13; OP_GT = 14; OP_GE = 15; OP_CMP = 16; OP_SHL = 17; OP_SHR = 18;
  OP_AMP = 19; OP_PIPE = 20; OP_CARET = 21; OP_TILDE = 22; OP_NOT = 23;
  OP_ANDAND = 24; OP_OROR = 25; OP_ASSIGN = 26; OP_OPASGN = 27; OP_DOT2 = 28;
  OP_DOT3 = 29; OP_DOT = 30; OP_ANDDOT = 31; OP_COLON2 = 32; OP_COMMA = 33;
  OP_LPAREN = 34; OP_RPAREN = 35; OP_LBRACK = 36; OP_RBRACK = 37; OP_LBRACE = 38;
  OP_RBRACE = 39; OP_ARROW = 40; OP_ASSOC = 41; OP_QUESTION = 42; OP_COLON = 43;
  OP_UMINUS = 44; OP_UPLUS = 45; OP_AREF = 46; OP_ASET = 47; OP_DSTAR = 48;
  OP_COUNT = 48;
  OP_TEXT : Array[1..OP_COUNT] Of String[3] = (
    '+', '-', '*', '/', '%', '**', '==', '!=', '===', '=~', '!~', '<', '<=', '>',
    '>=', '<=>', '<<', '>>', '&', '|', '^', '~', '!', '&&', '||', '=', 'op=',
    '..', '...', '.', '&.', '::', ',', '(', ')', '[', ']', '{', '}', '->', '=>',
    '?', ':', '-@', '+@', '[]', '[]=', '**');

Var
  TokK, TokV, TokX, TokLn, TokCl : PLongArr;
  TokSp : PByteArr;
  TokCnt, TokCap, TokCap2, TokCap3, TokCap4, TokCap5, TokCap6 : LongInt;
  { source en cours de lecture }
  LxP : PByteArr;
  LxLen, LxPos, LxLn, LxLs, LxFile : LongInt;
  LxSpace : Boolean;
  LxUtf : Boolean;          { conversion UTF-8 -> page 850 des chaines }
  LxRaw : Boolean;          { bibliotheque d'execution (mode brut) }
  LxHereSkip : LongInt;     { fin du corps d'un document en ligne (heredoc) }
  LxParen : LongInt;        { profondeur ( [ : les fins de ligne y sont ignorees }

Procedure TokAdd(K, V, Ln, Cl : LongInt);
Begin
  If TokCnt >= TokCap Then Grow(Pointer(TokK), TokCap, TokCnt + 1, 4);
  If TokCnt >= TokCap2 Then Grow(Pointer(TokV), TokCap2, TokCnt + 1, 4);
  If TokCnt >= TokCap3 Then Grow(Pointer(TokX), TokCap3, TokCnt + 1, 4);
  If TokCnt >= TokCap4 Then Grow(Pointer(TokLn), TokCap4, TokCnt + 1, 4);
  If TokCnt >= TokCap5 Then Grow(Pointer(TokCl), TokCap5, TokCnt + 1, 4);
  If TokCnt >= TokCap6 Then Grow(Pointer(TokSp), TokCap6, TokCnt + 1, 1);
  TokK^[TokCnt] := K; TokV^[TokCnt] := V; TokX^[TokCnt] := 0;
  TokLn^[TokCnt] := Ln; TokCl^[TokCnt] := Cl;
  If LxSpace Then TokSp^[TokCnt] := 1 Else TokSp^[TokCnt] := 0;
  LxSpace := False;
  Inc(TokCnt);
End;

Function LxCh(Ofs : LongInt) : Char;
Begin
  If (LxPos + Ofs < LxLen) And (LxPos + Ofs >= 0) Then LxCh := Chr(LxP^[LxPos + Ofs]) Else LxCh := #0;
End;

Function LxCol : LongInt;
Begin
  LxCol := (LxPos - LxLs + 1) Or (LxFile Shl 16);
End;

Procedure LxErr(Const Msg : String);
Begin
  ErrorAt(LxLn, LxCol, Msg);
End;

Function IsIdStart(C : Char) : Boolean;
Begin
  IsIdStart := ((C >= 'a') And (C <= 'z')) Or ((C >= 'A') And (C <= 'Z')) Or (C = '_') Or (Ord(C) >= 128);
End;

Function IsIdChar(C : Char) : Boolean;
Begin
  IsIdChar := IsIdStart(C) Or ((C >= '0') And (C <= '9'));
End;

Function IsDigit(C : Char) : Boolean;
Begin
  IsDigit := (C >= '0') And (C <= '9');
End;

{ le jeton precedent termine-t-il une valeur ? }
Function PrevValue : Boolean;
Var K, V : LongInt;
Begin
  PrevValue := False;
  If TokCnt = 0 Then Exit;
  K := TokK^[TokCnt - 1]; V := TokV^[TokCnt - 1];
  Case K Of
    TK_INT, TK_BIGINT, TK_FLOAT, TK_STR, TK_DSTR_END, TK_SYM, TK_IDENT, TK_CONST,
    TK_IVAR, TK_CVAR, TK_GVAR, TK_WORDS_END, TK_REGEX : PrevValue := True;
    TK_KW : PrevValue := V In [KW_END, KW_SELF, KW_NIL, KW_TRUE, KW_FALSE, KW_METHOD, KW_FILE, KW_LINE, KW_DEF];
    TK_OP : PrevValue := V In [OP_RPAREN, OP_RBRACK, OP_RBRACE];
  End;
End;

{ position d'un argument de commande : "puts -x", "foo [1]", "p :a" }
Function CmdArgPos : Boolean;
Begin
  CmdArgPos := False;
  If TokCnt = 0 Then Exit;
  If (TokK^[TokCnt - 1] = TK_IDENT) And LxSpace And (LxCh(1) <> ' ') And (LxCh(1) <> '=') Then CmdArgPos := True;
End;

Function LitPos : Boolean;
Begin
  LitPos := Not PrevValue Or CmdArgPos;
End;

{ ---------------- conversion UTF-8 -> page de code 850 ---------------- }

Const
  CP850_HI : Array[$A0..$FF] Of Byte = (
    $FF, $AD, $BD, $9C, $CF, $BE, $DD, $F5, $F9, $B8, $A6, $AE, $AA, $F0, $A9, $EE,
    $F8, $F1, $FD, $FC, $EF, $E6, $F4, $FA, $F7, $FB, $A7, $AF, $AC, $AB, $F3, $A8,
    $B7, $B5, $B6, $C7, $8E, $8F, $92, $80, $D4, $90, $D2, $D3, $DE, $D6, $D7, $D8,
    $D1, $A5, $E3, $E0, $E2, $E5, $99, $9E, $9D, $EB, $E9, $EA, $9A, $ED, $E8, $E1,
    $85, $A0, $83, $C6, $84, $86, $91, $87, $8A, $82, $88, $89, $8D, $A1, $8C, $8B,
    $D0, $A4, $95, $A2, $93, $E4, $94, $F6, $9B, $97, $A3, $96, $81, $EC, $E7, $98);

{ code Unicode -> octet de la page 850 (ou '?') }
Function UniTo850(U : LongInt) : LongInt;
Begin
  If U < 128 Then UniTo850 := U
  Else If (U >= $A0) And (U <= $FF) Then UniTo850 := CP850_HI[U]
  Else
    Case U Of
      $2018, $2019 : UniTo850 := 39;
      $201C, $201D : UniTo850 := 34;
      $2013, $2014 : UniTo850 := 45;
      $2026 : UniTo850 := 46;
      $20AC : UniTo850 := $D5;
      $2022 : UniTo850 := $07;
      $2500 : UniTo850 := $C4; $2502 : UniTo850 := $B3; $250C : UniTo850 := $DA;
      $2510 : UniTo850 := $BF; $2514 : UniTo850 := $C0; $2518 : UniTo850 := $D9;
      $2550 : UniTo850 := $CD; $2551 : UniTo850 := $BA; $2588 : UniTo850 := $DB;
      $2591 : UniTo850 := $B0; $2592 : UniTo850 := $B1; $2593 : UniTo850 := $B2;
    Else UniTo850 := 63;
    End;
End;

{ ajoute un code (Unicode) a la chaine en construction }
Procedure SCurUni(U : LongInt);
Begin
  If SCurLen > 8180 Then Exit;
  If Not LxUtf Then
  Begin
    { UTF-8 tel quel (essais sous Linux) }
    If U < $80 Then Begin SCur[SCurLen] := U; Inc(SCurLen); End
    Else If U < $800 Then
    Begin
      SCur[SCurLen] := $C0 Or (U Shr 6); SCur[SCurLen + 1] := $80 Or (U And $3F); Inc(SCurLen, 2);
    End
    Else
    Begin
      SCur[SCurLen] := $E0 Or (U Shr 12); SCur[SCurLen + 1] := $80 Or ((U Shr 6) And $3F);
      SCur[SCurLen + 2] := $80 Or (U And $3F); Inc(SCurLen, 3);
    End;
  End
  Else Begin SCur[SCurLen] := UniTo850(U); Inc(SCurLen); End;
End;

Procedure SCurB(B : LongInt);
Begin
  If SCurLen > 8180 Then Exit;
  SCur[SCurLen] := B And 255;
  Inc(SCurLen);
End;

{ octet du source (dans une chaine) : sequences UTF-8 converties }
Procedure SCurSrc;
Var C, C2, C3, U : LongInt;
Begin
  C := LxP^[LxPos];
  If (C >= $C2) And (C <= $DF) And (LxPos + 1 < LxLen) And ((LxP^[LxPos + 1] And $C0) = $80) Then
  Begin
    C2 := LxP^[LxPos + 1];
    U := ((C And $1F) Shl 6) Or (C2 And $3F);
    If LxUtf Then SCurUni(U) Else Begin SCurB(C); SCurB(C2); End;
    Inc(LxPos, 2);
    Exit;
  End;
  If (C >= $E0) And (C <= $EF) And (LxPos + 2 < LxLen) And ((LxP^[LxPos + 1] And $C0) = $80) And
     ((LxP^[LxPos + 2] And $C0) = $80) Then
  Begin
    C2 := LxP^[LxPos + 1]; C3 := LxP^[LxPos + 2];
    U := ((C And $0F) Shl 12) Or ((C2 And $3F) Shl 6) Or (C3 And $3F);
    If LxUtf Then SCurUni(U) Else Begin SCurB(C); SCurB(C2); SCurB(C3); End;
    Inc(LxPos, 3);
    Exit;
  End;
  If C = 10 Then Begin Inc(LxLn); LxLs := LxPos + 1; End;
  SCurB(C);
  Inc(LxPos);
End;

{ ---------------- chaines ---------------- }

Function HexVal(C : Char) : LongInt;
Begin
  If (C >= '0') And (C <= '9') Then HexVal := Ord(C) - 48
  Else If (C >= 'a') And (C <= 'f') Then HexVal := Ord(C) - 87
  Else If (C >= 'A') And (C <= 'F') Then HexVal := Ord(C) - 55
  Else HexVal := -1;
End;

{ sequence d'echappement d'une chaine entre guillemets (apres \) }
Procedure LxEscape;
Var C : Char; V, N : LongInt;
Begin
  C := LxCh(0);
  Inc(LxPos);
  Case C Of
    'n' : SCurB(10);
    't' : SCurB(9);
    's' : SCurB(32);
    'r' : SCurB(13);
    '0'..'7' :
      Begin
        V := Ord(C) - 48; N := 1;
        While (N < 3) And (LxCh(0) >= '0') And (LxCh(0) <= '7') Do
        Begin
          V := V * 8 + Ord(LxCh(0)) - 48; Inc(LxPos); Inc(N);
        End;
        SCurB(V);
      End;
    'e' : SCurB(27);
    'a' : SCurB(7);
    'b' : SCurB(8);
    'f' : SCurB(12);
    'v' : SCurB(11);
    'x' :
      Begin
        V := 0; N := 0;
        While (N < 2) And (HexVal(LxCh(0)) >= 0) Do Begin V := V * 16 + HexVal(LxCh(0)); Inc(LxPos); Inc(N); End;
        SCurB(V);
      End;
    'u' :
      Begin
        V := 0;
        If LxCh(0) = '{' Then
        Begin
          Inc(LxPos);
          While HexVal(LxCh(0)) >= 0 Do Begin V := V * 16 + HexVal(LxCh(0)); Inc(LxPos); End;
          If LxCh(0) = '}' Then Inc(LxPos);
        End
        Else
        Begin
          N := 0;
          While (N < 4) And (HexVal(LxCh(0)) >= 0) Do Begin V := V * 16 + HexVal(LxCh(0)); Inc(LxPos); Inc(N); End;
        End;
        SCurUni(V);
      End;
    #10 : Begin Inc(LxLn); LxLs := LxPos; End;   { continuation }
    #13 : If LxCh(0) = #10 Then Begin Inc(LxPos); Inc(LxLn); LxLs := LxPos; End;
  Else
    Dec(LxPos);
    SCurSrc;
  End;
End;

Procedure LexTokens(StopBrace : Boolean); Forward;

{ fin de chaine attendue : Term ; Open (imbrication %( ) ou 0 ;
  Interp : interpolation et echappements ; Words : %w (blancs) }
Var LxRegex : Boolean;

Procedure LexStrBody(Term, Open : Char; Interp, Words, IsSym : Boolean);
Var Depth, Ln, Cl, StartTok : LongInt; HasInterp : Boolean; C : Char;

  Procedure FlushPart(Final : Boolean);
  Begin
    If Words Then
    Begin
      If SCurLen > 0 Then TokAdd(TK_STR, SLitAdd, Ln, Cl);
      SCurLen := 0;
      Exit;
    End;
    If HasInterp Then
    Begin
      If SCurLen > 0 Then TokAdd(TK_STRPART, SLitAdd, Ln, Cl);
    End
    Else If Final Then
    Begin
      If IsSym Then
      Begin
        TokAdd(TK_SYM, NameId(SLitStr(SLitAdd)), Ln, Cl);
      End
      Else TokAdd(TK_STR, SLitAdd, Ln, Cl);
    End;
    SCurLen := 0;
  End;

Begin
  Ln := LxLn; Cl := LxCol;
  SCurLen := 0; Depth := 0; HasInterp := False;
  StartTok := TokCnt;
  While True Do
  Begin
    If LxPos >= LxLen Then Begin ErrorAt(Ln, Cl, 'cha' + #140 + 'ne non termin' + #130 + 'e'); Break; End;
    C := LxCh(0);
    If Words And ((C = ' ') Or (C = #10) Or (C = #9) Or (C = #13)) Then
    Begin
      FlushPart(False);
      If C = #10 Then Begin Inc(LxLn); LxLs := LxPos + 1; End;
      Inc(LxPos);
      Continue;
    End;
    If (C = Term) And (Depth = 0) Then Begin Inc(LxPos); Break; End;
    If (Open <> #0) And (C = Open) Then Inc(Depth);
    If (Open <> #0) And (C = Term) Then Dec(Depth);
    If (C = '\') And LxRegex Then
    Begin
      { expression reguliere : l'echappement reste pour le moteur }
      Inc(LxPos);
      C := LxCh(0);
      If (C = Term) And (C = '/') Then SCurB(Ord(C))
      Else If C = #10 Then Begin Inc(LxLn); LxLs := LxPos + 1; End
      Else Begin SCurB(Ord('\')); SCurB(Ord(C)); End;
      Inc(LxPos);
      Continue;
    End;
    If C = '\' Then
    Begin
      Inc(LxPos);
      If Interp Then LxEscape
      Else
      Begin
        C := LxCh(0);
        If (C = Term) Or (C = '\') Or ((Open <> #0) And (C = Open)) Then Begin SCurB(Ord(C)); Inc(LxPos); End
        Else If Words And (C = ' ') Then Begin SCurB(32); Inc(LxPos); End
        Else SCurB(Ord('\'));
      End;
      Continue;
    End;
    If Interp And (C = '#') And (LxCh(1) = '{') Then
    Begin
      If Not HasInterp Then
      Begin
        HasInterp := True;
        If IsSym Then TokAdd(TK_DSYM_BEG, 0, Ln, Cl) Else TokAdd(TK_DSTR_BEG, 0, Ln, Cl);
      End;
      FlushPart(False);
      Inc(LxPos, 2);
      TokAdd(TK_INTERP_BEG, 0, LxLn, LxCol);
      LexTokens(True);
      TokAdd(TK_INTERP_END, 0, LxLn, LxCol);
      If LxCh(0) = '}' Then Inc(LxPos);
      Continue;
    End;
    SCurSrc;
  End;
  If Words Then Begin FlushPart(False); Exit; End;
  If HasInterp Then
  Begin
    FlushPart(False);
    TokAdd(TK_DSTR_END, 0, LxLn, LxCol);
  End
  Else FlushPart(True);
  If StartTok = TokCnt Then ;
End;

{ fin d'une expression reguliere : jeton REGEX et options i, m, x }
Procedure LexRegexEnd(K : LongInt);
Var O : LongInt;
Begin
  If (TokCnt = K + 1) And (TokK^[K] = TK_STR) Then TokK^[K] := TK_REGEX
  Else If (TokCnt > K) And (TokK^[K] = TK_DSTR_BEG) Then TokK^[K] := TK_DREGEX_BEG;
  O := 0;
  While LxCh(0) In ['i', 'm', 'x', 'o', 'u', 'n', 'e', 's'] Do
  Begin
    If LxCh(0) = 'i' Then O := O Or 1;
    If LxCh(0) = 'x' Then O := O Or 2;
    If LxCh(0) = 'm' Then O := O Or 4;
    Inc(LxPos);
  End;
  TokX^[TokCnt - 1] := O;
End;

Function CloseOf(C : Char) : Char;
Begin
  Case C Of
    '(' : CloseOf := ')';
    '[' : CloseOf := ']';
    '{' : CloseOf := '}';
    '<' : CloseOf := '>';
  Else CloseOf := C;
  End;
End;

Function OpenOf(C : Char) : Char;
Begin
  If C In ['(', '[', '{', '<'] Then OpenOf := C Else OpenOf := #0;
End;

{ document en ligne : <<ID, <<-ID, <<~ID (corps sur les lignes suivantes) }
Procedure LexHeredoc;
Var Squig, Dash, Quoted, Interp : Boolean; Id : String; C : Char;
    P, LineStart, BodyStart, BodyEnd, I, K, MinInd, Ind, SaveLen, SavePos, SaveLn, SaveLs : LongInt;
    SaveP : PByteArr; Body : TBuf; LineTxt : String; AllWs : Boolean; Ln0, Cl0 : LongInt;
Begin
  Ln0 := LxLn; Cl0 := LxCol;
  Inc(LxPos, 2);
  Squig := False; Dash := False;
  If LxCh(0) = '~' Then Begin Squig := True; Inc(LxPos); End
  Else If LxCh(0) = '-' Then Begin Dash := True; Inc(LxPos); End;
  Quoted := False; Interp := True; Id := '';
  C := LxCh(0);
  If (C = '''') Or (C = '"') Then
  Begin
    Quoted := True; Interp := C = '"';
    Inc(LxPos);
    While (LxPos < LxLen) And (LxCh(0) <> C) And (LxCh(0) <> #10) Do Begin Id := Id + LxCh(0); Inc(LxPos); End;
    If LxCh(0) = C Then Inc(LxPos);
  End
  Else
    While IsIdChar(LxCh(0)) Do Begin Id := Id + LxCh(0); Inc(LxPos); End;
  If Quoted Then ;
  { debut du corps : apres la fin de la ligne courante (ou d'un heredoc precedent) }
  If LxHereSkip > LxPos Then P := LxHereSkip
  Else
  Begin
    P := LxPos;
    While (P < LxLen) And (LxP^[P] <> 10) Do Inc(P);
    If P < LxLen Then Inc(P);
  End;
  BodyStart := P; BodyEnd := -1;
  BufInit(Body);
  MinInd := 9999;
  While P < LxLen Do
  Begin
    LineStart := P;
    LineTxt := '';
    While (P < LxLen) And (LxP^[P] <> 10) Do
    Begin
      If (LxP^[P] <> 13) And (Length(LineTxt) < 250) Then LineTxt := LineTxt + Chr(LxP^[P]);
      Inc(P);
    End;
    If P < LxLen Then Inc(P);
    { ligne de fin ? }
    I := 1;
    If Squig Or Dash Then While (I <= Length(LineTxt)) And ((LineTxt[I] = ' ') Or (LineTxt[I] = #9)) Do Inc(I);
    If Copy(LineTxt, I, 255) = Id Then Begin BodyEnd := LineStart; Break; End;
    { indentation minimale (<<~) }
    AllWs := True; Ind := 0;
    For K := 1 To Length(LineTxt) Do
      If (LineTxt[K] <> ' ') And (LineTxt[K] <> #9) Then Begin AllWs := False; Break; End
      Else Inc(Ind);
    If Not AllWs And (Ind < MinInd) Then MinInd := Ind;
  End;
  If BodyEnd < 0 Then
  Begin
    ErrorAt(Ln0, Cl0, 'document en ligne (heredoc) non termin' + #130 + ' : ' + Id);
    BodyEnd := LxLen; P := LxLen;
  End;
  LxHereSkip := P;
  If MinInd = 9999 Then MinInd := 0;
  If Not Squig Then MinInd := 0;
  { corps sans l'indentation commune }
  I := BodyStart;
  While I < BodyEnd Do
  Begin
    K := 0;
    While (K < MinInd) And (I < BodyEnd) And ((LxP^[I] = 32) Or (LxP^[I] = 9)) Do Begin Inc(I); Inc(K); End;
    While (I < BodyEnd) And (LxP^[I] <> 10) Do
    Begin
      If LxP^[I] <> 13 Then BufB(Body, LxP^[I]);
      Inc(I);
    End;
    If I < BodyEnd Then Begin BufB(Body, 10); Inc(I); End;
  End;
  BufB(Body, 0);
  { lecture du corps comme une chaine }
  SaveP := LxP; SaveLen := LxLen; SavePos := LxPos; SaveLn := LxLn; SaveLs := LxLs;
  LxP := Body.P; LxLen := Body.Len; LxPos := 0; LxLn := Ln0 + 1; LxLs := 0;
  LexStrBody(#0, #0, Interp, False, False);
  LxP := SaveP; LxLen := SaveLen; LxPos := SavePos; LxLn := SaveLn; LxLs := SaveLs;
  FreeMem(Body.P, Body.Cap);
End;

Function KwOf(Const S : String) : LongInt;
Var I : LongInt;
Begin
  KwOf := 0;
  For I := 1 To KW_COUNT Do If KW_NAMES[I] = S Then Begin KwOf := I; Exit; End;
End;

Procedure OpTok(Op, Len : LongInt);
Begin
  TokAdd(TK_OP, Op, LxLn, LxCol);
  Inc(LxPos, Len);
End;

Procedure OpAsgn(Op, Len : LongInt);
Begin
  TokAdd(TK_OP, OP_OPASGN, LxLn, LxCol);
  TokX^[TokCnt - 1] := Op;
  Inc(LxPos, Len);
End;

{ fin de ligne : jeton NL sauf continuation evidente }
Procedure LexNewline;
Var P : LongInt; K, V : LongInt;
Begin
  Inc(LxLn);
  LxLs := LxPos + 1;
  Inc(LxPos);
  If LxHereSkip > LxPos Then
  Begin
    { saute le corps d'un document en ligne }
    While LxPos < LxHereSkip Do
    Begin
      If LxP^[LxPos] = 10 Then Begin Inc(LxLn); LxLs := LxPos + 1; End;
      Inc(LxPos);
    End;
  End;
  LxHereSkip := 0;
  If TokCnt = 0 Then Exit;
  K := TokK^[TokCnt - 1]; V := TokV^[TokCnt - 1];
  If K = TK_NL Then Exit;
  If (K = TK_OP) And Not (V In [OP_RPAREN, OP_RBRACK, OP_RBRACE]) And Not (V In [OP_NOT]) Then
  Begin
    { "x = *" ... continuation ; mais "|a, b|" fin de parametres de bloc : NL utile }
    If V <> OP_PIPE Then Exit;
  End;
  If (K = TK_KW) And (V In [KW_AND, KW_OR, KW_NOT]) Then Exit;
  { ligne suivante commencant par .methode ou &.methode }
  P := LxPos;
  While True Do
  Begin
    While (P < LxLen) And ((LxP^[P] = 32) Or (LxP^[P] = 9) Or (LxP^[P] = 13)) Do Inc(P);
    If (P < LxLen) And (LxP^[P] = 10) Then Begin Inc(P); Continue; End;
    If (P < LxLen) And (LxP^[P] = Ord('#')) Then
    Begin
      While (P < LxLen) And (LxP^[P] <> 10) Do Inc(P);
      Continue;
    End;
    Break;
  End;
  If (P + 1 < LxLen) And (LxP^[P] = Ord('.')) And (LxP^[P + 1] <> Ord('.')) Then Exit;
  If (P + 1 < LxLen) And (LxP^[P] = Ord('&')) And (LxP^[P + 1] = Ord('.')) Then Exit;
  TokAdd(TK_NL, 0, LxLn - 1, LxCol);
End;

Procedure LexNumber;
Var S : String; Base, V, D, Ln, Cl : LongInt; IsFloat, Big : Boolean; C : Char;
Begin
  Ln := LxLn; Cl := LxCol;
  S := ''; Base := 10; IsFloat := False;
  If (LxCh(0) = '0') And (UpCase(LxCh(1)) In ['X', 'B', 'O']) Then
  Begin
    Case UpCase(LxCh(1)) Of
      'X' : Base := 16;
      'B' : Base := 2;
      'O' : Base := 8;
    End;
    Inc(LxPos, 2);
  End
  Else If (LxCh(0) = '0') And IsDigit(LxCh(1)) Then
  Begin
    Base := 8; Inc(LxPos);
  End;
  While True Do
  Begin
    C := LxCh(0);
    If C = '_' Then Begin Inc(LxPos); Continue; End;
    If (Base = 16) And (HexVal(C) >= 0) Then Begin S := S + C; Inc(LxPos); Continue; End;
    If IsDigit(C) Then Begin S := S + C; Inc(LxPos); Continue; End;
    If (Base = 10) And (C = '.') And IsDigit(LxCh(1)) And Not IsFloat Then
    Begin
      IsFloat := True; S := S + '.'; Inc(LxPos); Continue;
    End;
    If (Base = 10) And ((C = 'e') Or (C = 'E')) And (IsDigit(LxCh(1)) Or
       (((LxCh(1) = '-') Or (LxCh(1) = '+')) And IsDigit(LxCh(2)))) Then
    Begin
      IsFloat := True; S := S + 'e'; Inc(LxPos);
      If (LxCh(0) = '-') Or (LxCh(0) = '+') Then Begin S := S + LxCh(0); Inc(LxPos); End;
      Continue;
    End;
    Break;
  End;
  If IsFloat Then
  Begin
    TokAdd(TK_FLOAT, SLitOf(S), Ln, Cl);
    Exit;
  End;
  V := 0; Big := False;
  For D := 1 To Length(S) Do
  Begin
    If HexVal(S[D]) >= Base Then Begin ErrorAt(Ln, Cl, 'chiffre incorrect dans le nombre'); Break; End;
    If V > ($3FFFFFFF - HexVal(S[D])) Div Base Then Begin Big := True; Break; End;
    V := V * Base + HexVal(S[D]);
  End;
  If Big Or (V > $3FFFFFFF) Then
  Begin
    TokAdd(TK_BIGINT, SLitOf(S), Ln, Cl);
    TokX^[TokCnt - 1] := Base;
  End
  Else TokAdd(TK_INT, V, Ln, Cl);
End;

{ identificateur, mot cle, constante, etiquette }
Procedure LexIdent;
Var S : String; K, Ln, Cl : LongInt; AfterDot : Boolean;
Begin
  Ln := LxLn; Cl := LxCol;
  S := '';
  While IsIdChar(LxCh(0)) Do Begin If Length(S) < 250 Then S := S + LxCh(0); Inc(LxPos); End;
  AfterDot := (TokCnt > 0) And (TokK^[TokCnt - 1] = TK_OP) And (TokV^[TokCnt - 1] In [OP_DOT, OP_ANDDOT]);
  If AfterDot And (TokCnt > 1) And (TokK^[TokCnt - 2] = TK_KW) And (TokV^[TokCnt - 2] = KW_DEF) Then ;
  { nom de methode termine par ? ou ! }
  If ((LxCh(0) = '?') Or (LxCh(0) = '!')) And (LxCh(1) <> '=') Then
  Begin
    If (LxCh(0) = '!') Or Not ((S[1] >= 'A') And (S[1] <= 'Z')) Then
      If Not ((LxCh(0) = '?') And (LxCh(1) = ':')) Then
      Begin
        S := S + LxCh(0); Inc(LxPos);
      End;
  End
  Else If ((LxCh(0) = '?') Or (LxCh(0) = '!')) And (LxCh(1) = '=') And (LxCh(2) = '=') Then
  Begin
    S := S + LxCh(0); Inc(LxPos);
  End;
  { etiquette  nom:  (pas  nom::) }
  If (LxCh(0) = ':') And (LxCh(1) <> ':') And Not AfterDot Then
  Begin
    If (TokCnt = 0) Or Not ((TokK^[TokCnt - 1] = TK_OP) And (TokV^[TokCnt - 1] = OP_QUESTION)) Then
    Begin
      Inc(LxPos);
      TokAdd(TK_LABEL, NameId(S), Ln, Cl);
      Exit;
    End;
  End;
  K := 0;
  If Not AfterDot Then K := KwOf(S);
  { def self.end ... : apres def, le nom est un identificateur }
  If (K > 0) And (TokCnt > 0) And (TokK^[TokCnt - 1] = TK_KW) And (TokV^[TokCnt - 1] = KW_DEF) Then
    If Not (K In [KW_SELF]) Then K := 0;
  If K = KW_DEFINED Then ;
  If K > 0 Then TokAdd(TK_KW, K, Ln, Cl)
  Else If (S[1] >= 'A') And (S[1] <= 'Z') Then TokAdd(TK_CONST, NameId(S), Ln, Cl)
  Else TokAdd(TK_IDENT, NameId(S), Ln, Cl);
End;

{ :symbole }
Function LexSymbol : Boolean;
Var S : String; C, C1, C2 : Char; Ln, Cl : LongInt;
Begin
  LexSymbol := False;
  Ln := LxLn; Cl := LxCol;
  C := LxCh(1); C1 := LxCh(2); C2 := LxCh(3);
  S := '';
  If (C = '"') Or (C = '''') Then
  Begin
    Inc(LxPos, 2);
    LexStrBody(C, #0, C = '"', False, True);
    LexSymbol := True;
    Exit;
  End;
  If IsIdStart(C) Or (C = '@') Or (C = '$') Then
  Begin
    Inc(LxPos);
    While (LxCh(0) = '@') Or (LxCh(0) = '$') Do Begin S := S + LxCh(0); Inc(LxPos); End;
    While IsIdChar(LxCh(0)) Do Begin S := S + LxCh(0); Inc(LxPos); End;
    If (LxCh(0) In ['?', '!']) And (LxCh(1) <> '=') Then Begin S := S + LxCh(0); Inc(LxPos); End
    Else If (LxCh(0) = '=') And Not (LxCh(1) In ['=', '~', '>']) Then Begin S := S + '='; Inc(LxPos); End;
    TokAdd(TK_SYM, NameId(S), Ln, Cl);
    LexSymbol := True;
    Exit;
  End;
  { symboles d'operateurs }
  If (C = '[') And (C1 = ']') Then
  Begin
    If C2 = '=' Then S := '[]=' Else S := '[]';
  End
  Else If (C = '<') And (C1 = '=') And (C2 = '>') Then S := '<=>'
  Else If (C = '=') And (C1 = '=') And (C2 = '=') Then S := '==='
  Else If (C = '*') And (C1 = '*') Then S := '**'
  Else If (C = '=') And (C1 = '=') Then S := '=='
  Else If (C = '!') And (C1 = '=') Then S := '!='
  Else If (C = '=') And (C1 = '~') Then S := '=~'
  Else If (C = '<') And (C1 = '=') Then S := '<='
  Else If (C = '>') And (C1 = '=') Then S := '>='
  Else If (C = '<') And (C1 = '<') Then S := '<<'
  Else If (C = '>') And (C1 = '>') Then S := '>>'
  Else If (C = '-') And (C1 = '@') Then S := '-@'
  Else If (C = '+') And (C1 = '@') Then S := '+@'
  Else If C In ['+', '-', '*', '/', '%', '<', '>', '!', '&', '|', '^', '~'] Then S := C;
  If S = '' Then Exit;
  Inc(LxPos, 1 + Length(S));
  TokAdd(TK_SYM, NameId(S), Ln, Cl);
  LexSymbol := True;
End;

{ boucle principale ; StopBrace : s'arrete sur l'accolade fermante de diese-accolade }
Procedure LexTokens(StopBrace : Boolean);
Var C, C1, C2 : Char; Depth, Ln, Cl, K : LongInt; S : String; Term : Char;
Begin
  Depth := 0;
  While LxPos < LxLen Do
  Begin
    C := LxCh(0); C1 := LxCh(1); C2 := LxCh(2);
    Case C Of
      ' ', #9, #13, #12 : Begin LxSpace := True; Inc(LxPos); End;
      #10 : Begin LexNewline; LxSpace := True; End;
      '\' :
        If C1 = #10 Then
        Begin
          Inc(LxPos); Inc(LxLn); LxLs := LxPos + 1; Inc(LxPos); LxSpace := True;
        End
        Else If (C1 = #13) And (C2 = #10) Then
        Begin
          Inc(LxPos, 2); Inc(LxLn); LxLs := LxPos + 1; Inc(LxPos); LxSpace := True;
        End
        Else Begin LxErr('caract' + #138 + 're inattendu : \'); Inc(LxPos); End;
      '#' :
        Begin
          While (LxPos < LxLen) And (LxCh(0) <> #10) Do Inc(LxPos);
        End;
      '=' :
        If (LxPos = LxLs) And (Copy(Chr(LxP^[LxPos]) + C1 + C2 + LxCh(3) + LxCh(4) + LxCh(5), 1, 6) = '=begin') Then
        Begin
          { commentaire =begin ... =end }
          While LxPos < LxLen Do
          Begin
            While (LxPos < LxLen) And (LxCh(0) <> #10) Do Inc(LxPos);
            If LxPos >= LxLen Then Break;
            Inc(LxPos); Inc(LxLn); LxLs := LxPos;
            If (LxCh(0) = '=') And (LxCh(1) = 'e') And (LxCh(2) = 'n') And (LxCh(3) = 'd') Then
            Begin
              While (LxPos < LxLen) And (LxCh(0) <> #10) Do Inc(LxPos);
              Break;
            End;
          End;
        End
        Else If (C1 = '=') And (C2 = '=') Then OpTok(OP_EQQ, 3)
        Else If C1 = '=' Then OpTok(OP_EQ, 2)
        Else If C1 = '~' Then OpTok(OP_MATCH, 2)
        Else If C1 = '>' Then OpTok(OP_ASSOC, 2)
        Else OpTok(OP_ASSIGN, 1);
      '0'..'9' : LexNumber;
      'a'..'z', 'A'..'Z', '_', #128..#255 :
        Begin
          If (C = '_') And (C1 = '_') And (LxPos = LxLs) And (Copy(Chr(LxP^[LxPos]) + C1 + C2 + LxCh(3) + LxCh(4) + LxCh(5) + LxCh(6), 1, 7) = '__END__') And
             ((LxCh(7) = #10) Or (LxCh(7) = #13) Or (LxCh(7) = #0)) Then
          Begin
            LxPos := LxLen;
            Break;
          End;
          LexIdent;
        End;
      '@' :
        Begin
          Ln := LxLn; Cl := LxCol;
          If C1 = '@' Then K := TK_CVAR Else K := TK_IVAR;
          S := '@';
          Inc(LxPos);
          If C1 = '@' Then Begin S := '@@'; Inc(LxPos); End;
          While IsIdChar(LxCh(0)) Do Begin S := S + LxCh(0); Inc(LxPos); End;
          TokAdd(K, NameId(S), Ln, Cl);
        End;
      '$' :
        Begin
          Ln := LxLn; Cl := LxCol;
          S := '$';
          Inc(LxPos);
          If IsIdStart(LxCh(0)) Then
            While IsIdChar(LxCh(0)) Do Begin S := S + LxCh(0); Inc(LxPos); End
          Else Begin S := S + LxCh(0); Inc(LxPos); End;
          TokAdd(TK_GVAR, NameId(S), Ln, Cl);
        End;
      '"' : Begin Inc(LxPos); LexStrBody('"', #0, True, False, False); End;
      '''' : Begin Inc(LxPos); LexStrBody('''', #0, False, False, False); End;
      '`' : Begin Inc(LxPos); LexStrBody('`', #0, True, False, False); End;
      ':' :
        If C1 = ':' Then OpTok(OP_COLON2, 2)
        Else If (IsIdStart(C1) Or (C1 In ['"', '''', '@', '$', '[', '<', '=', '*', '+', '-', '/', '%', '!', '&', '|', '^', '~', '>'])) And
                Not (PrevValue And Not LxSpace) Then
        Begin
          If Not LexSymbol Then OpTok(OP_COLON, 1);
        End
        Else OpTok(OP_COLON, 1);
      '?' :
        If LitPos And (C1 > ' ') And Not IsIdChar(C2) And (C1 <> '\') Then
        Begin
          { caractere ?a }
          Ln := LxLn; Cl := LxCol;
          SCurLen := 0;
          Inc(LxPos);
          SCurSrc;
          TokAdd(TK_STR, SLitAdd, Ln, Cl);
        End
        Else If LitPos And (C1 = '\') Then
        Begin
          Ln := LxLn; Cl := LxCol;
          SCurLen := 0;
          Inc(LxPos, 2);
          LxEscape;
          TokAdd(TK_STR, SLitAdd, Ln, Cl);
        End
        Else OpTok(OP_QUESTION, 1);
      '+' :
        If C1 = '=' Then OpAsgn(OP_PLUS, 2) Else OpTok(OP_PLUS, 1);
      '-' :
        If C1 = '>' Then OpTok(OP_ARROW, 2)
        Else If C1 = '=' Then OpAsgn(OP_MINUS, 2)
        Else OpTok(OP_MINUS, 1);
      '*' :
        If (C1 = '*') And (C2 = '=') Then OpAsgn(OP_POW, 3)
        Else If C1 = '*' Then OpTok(OP_POW, 2)
        Else If C1 = '=' Then OpAsgn(OP_STAR, 2)
        Else OpTok(OP_STAR, 1);
      '/' :
        If LitPos And Not ((C1 = ' ') And CmdArgPos) And Not ((C1 = '=') And PrevValue) Then
        Begin
          { expression reguliere }
          Ln := LxLn; Cl := LxCol;
          Inc(LxPos);
          K := TokCnt;
          LxRegex := True;
          LexStrBody('/', #0, True, False, False);
          LxRegex := False;
          LexRegexEnd(K);
        End
        Else If C1 = '=' Then OpAsgn(OP_SLASH, 2)
        Else OpTok(OP_SLASH, 1);
      '%' :
        If LitPos And (C1 = 'r') And Not IsIdChar(C2) And (C2 > ' ') Then
        Begin
          { %r(...) : expression reguliere }
          Inc(LxPos, 3);
          K := TokCnt;
          LxRegex := True;
          LexStrBody(CloseOf(C2), OpenOf(C2), True, False, False);
          LxRegex := False;
          LexRegexEnd(K);
        End
        Else If LitPos And ((C1 In ['w', 'W', 'i', 'I', 'q', 'Q']) And Not IsIdChar(C2) And (C2 > ' ') Or
           (C1 In ['(', '[', '{', '<', '|', '!', '/'])) And Not ((C1 = '=') And PrevValue) Then
        Begin
          Ln := LxLn; Cl := LxCol;
          If C1 In ['w', 'W', 'i', 'I', 'q', 'Q'] Then
          Begin
            Term := CloseOf(C2);
            Inc(LxPos, 3);
            Case C1 Of
              'w', 'W' :
                Begin
                  TokAdd(TK_WORDS_BEG, 0, Ln, Cl);
                  LexStrBody(Term, OpenOf(C2), C1 = 'W', True, False);
                  TokAdd(TK_WORDS_END, 0, LxLn, LxCol);
                End;
              'i', 'I' :
                Begin
                  TokAdd(TK_SYMWORDS_BEG, 0, Ln, Cl);
                  LexStrBody(Term, OpenOf(C2), False, True, False);
                  TokAdd(TK_WORDS_END, 0, LxLn, LxCol);
                End;
              'q' : LexStrBody(Term, OpenOf(C2), False, False, False);
              'Q' : LexStrBody(Term, OpenOf(C2), True, False, False);
            End;
          End
          Else
          Begin
            Inc(LxPos, 2);
            LexStrBody(CloseOf(C1), OpenOf(C1), True, False, False);
          End;
        End
        Else If C1 = '=' Then OpAsgn(OP_PERCENT, 2)
        Else OpTok(OP_PERCENT, 1);
      '<' :
        If (C1 = '<') And LitPos And ((C2 = '~') Or (C2 = '-') Or (C2 = '"') Or (C2 = '''') Or ((C2 >= 'A') And (C2 <= 'Z')) Or (C2 = '_')) And
           Not ((C2 = '-') And Not IsIdStart(LxCh(3)) And (LxCh(3) <> '"') And (LxCh(3) <> '''')) And
           Not ((C2 = '~') And Not IsIdStart(LxCh(3)) And (LxCh(3) <> '"') And (LxCh(3) <> '''')) Then
          LexHeredoc
        Else If (C1 = '=') And (C2 = '>') Then OpTok(OP_CMP, 3)
        Else If (C1 = '<') And (C2 = '=') Then OpAsgn(OP_SHL, 3)
        Else If C1 = '<' Then OpTok(OP_SHL, 2)
        Else If C1 = '=' Then OpTok(OP_LE, 2)
        Else OpTok(OP_LT, 1);
      '>' :
        If (C1 = '>') And (C2 = '=') Then OpAsgn(OP_SHR, 3)
        Else If C1 = '>' Then OpTok(OP_SHR, 2)
        Else If C1 = '=' Then OpTok(OP_GE, 2)
        Else OpTok(OP_GT, 1);
      '!' :
        If C1 = '=' Then OpTok(OP_NE, 2)
        Else If C1 = '~' Then OpTok(OP_NMATCH, 2)
        Else OpTok(OP_NOT, 1);
      '&' :
        If (C1 = '&') And (C2 = '=') Then OpAsgn(OP_ANDAND, 3)
        Else If C1 = '&' Then OpTok(OP_ANDAND, 2)
        Else If C1 = '.' Then OpTok(OP_ANDDOT, 2)
        Else If C1 = '=' Then OpAsgn(OP_AMP, 2)
        Else OpTok(OP_AMP, 1);
      '|' :
        If (C1 = '|') And (C2 = '=') Then OpAsgn(OP_OROR, 3)
        Else If (C1 = '|') And Not ((TokCnt > 0) And (TokK^[TokCnt - 1] = TK_OP) And (TokV^[TokCnt - 1] = OP_LBRACE)) And
             Not ((TokCnt > 0) And (TokK^[TokCnt - 1] = TK_KW) And (TokV^[TokCnt - 1] = KW_DO)) Then OpTok(OP_OROR, 2)
        Else If C1 = '=' Then OpAsgn(OP_PIPE, 2)
        Else OpTok(OP_PIPE, 1);
      '^' : If C1 = '=' Then OpAsgn(OP_CARET, 2) Else OpTok(OP_CARET, 1);
      '~' : OpTok(OP_TILDE, 1);
      '.' :
        If (C1 = '.') And (C2 = '.') Then OpTok(OP_DOT3, 3)
        Else If C1 = '.' Then OpTok(OP_DOT2, 2)
        Else OpTok(OP_DOT, 1);
      ',' : OpTok(OP_COMMA, 1);
      '(' : Begin OpTok(OP_LPAREN, 1); Inc(LxParen); End;
      ')' : Begin OpTok(OP_RPAREN, 1); If LxParen > 0 Then Dec(LxParen); End;
      '[' : Begin OpTok(OP_LBRACK, 1); Inc(LxParen); End;
      ']' : Begin OpTok(OP_RBRACK, 1); If LxParen > 0 Then Dec(LxParen); End;
      '{' : Begin Inc(Depth); OpTok(OP_LBRACE, 1); End;
      '}' :
        Begin
          If StopBrace And (Depth = 0) Then Exit;
          Dec(Depth);
          OpTok(OP_RBRACE, 1);
        End;
      ';' :
        Begin
          If (TokCnt > 0) And (TokK^[TokCnt - 1] <> TK_NL) Then TokAdd(TK_NL, 0, LxLn, LxCol);
          Inc(LxPos);
        End;
    Else
      LxErr('caract' + #138 + 're inattendu : ' + C);
      Inc(LxPos);
    End;
  End;
End;

{ lit un fichier : rend l'indice du premier jeton }
Function LexBuffer(P : PByteArr; Len, FileNo : LongInt) : LongInt;
Var SaveParen : LongInt;
Begin
  LexBuffer := TokCnt;
  LxP := P; LxLen := Len; LxPos := 0; LxLn := 1; LxLs := 0; LxFile := FileNo;
  LxSpace := True; LxHereSkip := 0;
  SaveParen := 0; LxParen := 0;
  { saute #! en tete et l'eventuelle marque UTF-8 }
  If (Len >= 3) And (P^[0] = $EF) And (P^[1] = $BB) And (P^[2] = $BF) Then LxPos := 3;
  TokAdd(TK_NL, 0, 1, 1 Or (FileNo Shl 16));
  LexTokens(False);
  TokAdd(TK_NL, 0, LxLn, LxCol);
  TokAdd(TK_EOF, 0, LxLn, LxCol);
  LxParen := SaveParen;
End;

{ ==================================================================== }
{ Partie 3 - Analyseur syntaxique : arbre (AST), portees, variables    }
{ ==================================================================== }
{ Descente recursive sur le tableau de jetons. Chaque noeud est un     }
{ enregistrement TNode (sorte, position, champs A..E, suivant Nx) ;    }
{ les listes (instructions, arguments, elements) sont chainees par Nx. }
{ Les variables locales sont resolues pendant l'analyse, comme dans    }
{ l'analyseur de Ruby : une variable existe des sa premiere affectation }
{ ; un identificateur inconnu est un appel de methode (et peut prendre }
{ des arguments sans parentheses : puts x, y). Une variable lue dans   }
{ un bloc imbrique est "capturee" : elle vivra dans un environnement   }
{ alloue dans le tas (fermeture) au lieu du cadre de pile.             }
{ ==================================================================== }

Const
  NK_SEQ = 1; NK_INT = 2; NK_BIGINT = 3; NK_FLOAT = 4; NK_STR = 5; NK_DSTR = 6;
  NK_SYM = 7; NK_DSYM = 8; NK_ARRAY = 9; NK_HASH = 10; NK_PAIR = 11; NK_RANGE = 12;
  NK_NIL = 13; NK_TRUE = 14; NK_FALSE = 15; NK_SELF = 16; NK_LVAR = 17; NK_IVAR = 18;
  NK_GVAR = 19; NK_CVAR = 20; NK_CONST = 21; NK_ASGN = 22; NK_OPASGN = 23;
  NK_MASGN = 24; NK_CALL = 25; NK_SUPER = 26; NK_YIELD = 27; NK_NOT = 28; NK_AND = 29;
  NK_OR = 30; NK_DEFINED = 31; NK_BLOCK = 32; NK_BLOCKPASS = 33; NK_PARAMS = 34;
  NK_PARAM = 35; NK_IF = 36; NK_WHILE = 37; NK_FOR = 38; NK_CASE = 39; NK_WHEN = 40;
  NK_BREAK = 41; NK_NEXT = 42; NK_REDO = 43; NK_RETRY = 44; NK_RETURN = 45;
  NK_BEGIN = 46; NK_RESCUE = 47; NK_DEF = 48; NK_CLASS = 49; NK_SCLASS = 50;
  NK_MODULE = 51; NK_ALIAS = 52; NK_SPLAT = 53; NK_DSPLAT = 54; NK_REGEX = 55;
  NK_DREGEX = 56; NK_METHNAME = 57; NK_NTHREF = 58; NK_XSTR = 59; NK_FILE = 60;

  { drapeaux d'un appel (E) }
  CF_SAFE = 1; CF_VCALL = 2; CF_PARENS = 4; CF_FCALL = 8; CF_ZSUPER = 16;

  { sortes de parametres }
  PK_REQ = 1; PK_OPT = 2; PK_REST = 3; PK_POST = 4; PK_KEY = 5; PK_KEYREQ = 6;
  PK_KWREST = 7; PK_BLOCK = 8; PK_DESTR = 9;

  { sortes de portees }
  SC_TOP = 1; SC_DEF = 2; SC_BLOCK = 3; SC_CLASS = 4; SC_RAW = 5;

Type
  TNode = Record
    K, Ln, Cl, A, B, C, D, E, Nx : LongInt;
  End;
  TNodeArr = Array[0..$FFFFF] Of TNode;
  PNodeArr = ^TNodeArr;

  TScope = Record
    Kind, Parent, FirstVar, NVars, EnvN : LongInt;
    HasEnv, Lambda, NeedTag, HasYield, UsesBlk : Boolean;
    Meth : LongInt;            { nom de la methode (portee de def) }
    NumPar : LongInt;          { bloc : parametres numerotes _1.._9 (-1 : |params|) }
  End;
  TScopeArr = Array[0..$FFFFF] Of TScope;
  PScopeArr = ^TScopeArr;

  TVarRec = Record
    Name, Scope, NextV, Slot, EnvIdx : LongInt;
    Capt : Boolean;
  End;
  TVarArr = Array[0..$FFFFF] Of TVarRec;
  PVarArr = ^TVarArr;

Var
  Nd : PNodeArr;
  NdCnt, NdCap : LongInt;
  Sc : PScopeArr;
  ScCnt, ScCap : LongInt;
  Vr : PVarArr;
  VrCnt, VrCap : LongInt;
  TP : LongInt;              { jeton courant }
  CurScope : LongInt;
  NoDo, NoPipe, InDef, InClass, NoCmd : LongInt;
  CurFileNo : LongInt;

Function NewNode(K, Ln, Cl : LongInt) : LongInt;
Begin
  Inc(NdCnt);
  If NdCnt >= NdCap Then Grow(Pointer(Nd), NdCap, NdCnt + 1, SizeOf(TNode));
  FillChar(Nd^[NdCnt], SizeOf(TNode), 0);
  Nd^[NdCnt].K := K; Nd^[NdCnt].Ln := Ln; Nd^[NdCnt].Cl := Cl;
  NewNode := NdCnt;
End;

Function NodeAt(K : LongInt) : LongInt;
Begin
  NodeAt := NewNode(K, TokLn^[TP], TokCl^[TP]);
End;

Function NewScope(Kind, Parent : LongInt) : LongInt;
Begin
  Inc(ScCnt);
  If ScCnt >= ScCap Then Grow(Pointer(Sc), ScCap, ScCnt + 1, SizeOf(TScope));
  FillChar(Sc^[ScCnt], SizeOf(TScope), 0);
  Sc^[ScCnt].Kind := Kind; Sc^[ScCnt].Parent := Parent;
  Sc^[ScCnt].FirstVar := -1;
  If (Kind = SC_BLOCK) And (Parent > 0) Then Sc^[ScCnt].Meth := Sc^[Parent].Meth;
  NewScope := ScCnt;
End;

Function DeclareVar(Name : LongInt) : LongInt;
Begin
  Inc(VrCnt);
  If VrCnt >= VrCap Then Grow(Pointer(Vr), VrCap, VrCnt + 1, SizeOf(TVarRec));
  FillChar(Vr^[VrCnt], SizeOf(TVarRec), 0);
  Vr^[VrCnt].Name := Name;
  Vr^[VrCnt].Scope := CurScope;
  Vr^[VrCnt].NextV := Sc^[CurScope].FirstVar;
  Vr^[VrCnt].Slot := 0;
  Vr^[VrCnt].EnvIdx := -1;
  Sc^[CurScope].FirstVar := VrCnt;
  Inc(Sc^[CurScope].NVars);
  DeclareVar := VrCnt;
End;

{ cherche une variable visible ; la marque capturee si elle vient d'une
  portee englobante (bloc) }
Function FindVar(Name : LongInt; Mark : Boolean) : LongInt;
Var S, V : LongInt;
Begin
  FindVar := -1;
  S := CurScope;
  While S > 0 Do
  Begin
    V := Sc^[S].FirstVar;
    While V > 0 Do
    Begin
      If Vr^[V].Name = Name Then
      Begin
        If Mark And (S <> CurScope) Then Vr^[V].Capt := True;
        FindVar := V;
        Exit;
      End;
      V := Vr^[V].NextV;
    End;
    If Sc^[S].Kind <> SC_BLOCK Then Break;
    S := Sc^[S].Parent;
  End;
End;

{ ---------------- jetons ---------------- }

Function TK : LongInt; Begin TK := TokK^[TP]; End;
Function TV : LongInt; Begin TV := TokV^[TP]; End;
Function CurLn : LongInt; Begin CurLn := TokLn^[TP]; End;
Function CurCl : LongInt; Begin CurCl := TokCl^[TP]; End;

Procedure NextTok;
Begin
  If TokK^[TP] <> TK_EOF Then Inc(TP);
End;

Function IsOp(Op : LongInt) : Boolean;
Begin
  IsOp := (TokK^[TP] = TK_OP) And (TokV^[TP] = Op);
End;

Function IsKw(Kw : LongInt) : Boolean;
Begin
  IsKw := (TokK^[TP] = TK_KW) And (TokV^[TP] = Kw);
End;

Function IsOpAt(P, Op : LongInt) : Boolean;
Begin
  IsOpAt := (TokK^[P] = TK_OP) And (TokV^[P] = Op);
End;

Function TokText(P : LongInt) : String;
Begin
  Case TokK^[P] Of
    TK_EOF : TokText := 'fin du fichier';
    TK_NL : TokText := 'fin de ligne';
    TK_INT : TokText := IStr(TokV^[P]);
    TK_IDENT, TK_CONST, TK_IVAR, TK_CVAR, TK_GVAR : TokText := NameOf(TokV^[P]);
    TK_LABEL : TokText := NameOf(TokV^[P]) + ':';
    TK_SYM : TokText := ':' + NameOf(TokV^[P]);
    TK_KW : TokText := KW_NAMES[TokV^[P]];
    TK_OP : If TokV^[P] = OP_OPASGN Then TokText := OP_TEXT[TokX^[P]] + '=' Else TokText := OP_TEXT[TokV^[P]];
    TK_STR, TK_DSTR_BEG : TokText := 'cha' + #140 + 'ne';
    TK_INTERP_END : TokText := '}';
    TK_INTERP_BEG : TokText := '#{';
    TK_FLOAT : TokText := 'nombre r' + #130 + 'el';
    TK_BIGINT : TokText := 'entier';
    TK_REGEX, TK_DREGEX_BEG : TokText := 'expression r' + #130 + 'guli' + #138 + 're';
    TK_DSTR_END, TK_STRPART : TokText := 'fin de cha' + #140 + 'ne';
    TK_WORDS_BEG, TK_SYMWORDS_BEG : TokText := '%w';
  Else TokText := 'jeton';
  End;
End;

Procedure Err(Const Msg : String);
Begin
  ErrorAt(CurLn, CurCl, Msg);
End;

Procedure ErrUnexpected;
Begin
  Err('erreur de syntaxe : ''' + TokText(TP) + ''' inattendu');
End;

Procedure ExpectOp(Op : LongInt);
Begin
  If IsOp(Op) Then NextTok
  Else Err('''' + OP_TEXT[Op] + ''' attendu au lieu de ''' + TokText(TP) + '''');
End;

Procedure ExpectKw(Kw : LongInt);
Begin
  If IsKw(Kw) Then NextTok
  Else Err('''' + KW_NAMES[Kw] + ''' attendu au lieu de ''' + TokText(TP) + '''');
End;

Procedure SkipNL;
Begin
  While TK = TK_NL Do NextTok;
End;

Procedure SkipTerms;
Begin
  While (TK = TK_NL) Do NextTok;
End;

{ ajoute N a la fin de la liste (Head, Tail) }
Procedure ListAdd(Var Head, Tail : LongInt; N : LongInt);
Begin
  If N = 0 Then Exit;
  If Head = 0 Then Head := N Else Nd^[Tail].Nx := N;
  Tail := N;
  While Nd^[Tail].Nx <> 0 Do Tail := Nd^[Tail].Nx;
End;

Function ListLen(N : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While N <> 0 Do Begin Inc(K); N := Nd^[N].Nx; End;
  ListLen := K;
End;

Function MkCall(Recv, Name, Args, Ln, Cl : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := NewNode(NK_CALL, Ln, Cl);
  Nd^[N].A := Recv; Nd^[N].B := Name; Nd^[N].C := Args;
  MkCall := N;
End;

Function OpName(Op : LongInt) : LongInt;
Begin
  OpName := NameId(OP_TEXT[Op]);
End;

{ ---------------- declarations anticipees ---------------- }

Function ParseStmt : LongInt; Forward;
Function ParseStmts(EndBrace : Boolean) : LongInt; Forward;
Function ParseExprStmt : LongInt; Forward;
Function ParseArg : LongInt; Forward;
Function ParseTernary : LongInt; Forward;
Function ParsePrimary : LongInt; Forward;
Function ParseBlock(Lambda : Boolean) : LongInt; Forward;
Function ParseUnary : LongInt; Forward;
Procedure RequireFile(Const Name : String; Relative : Boolean; Var Res : LongInt; Ln, Cl : LongInt); Forward;

{ le jeton courant peut-il commencer un argument de commande (sans parentheses) ? }
Function CmdArgStart : Boolean;
Var K, V : LongInt;
Begin
  CmdArgStart := False;
  If NoCmd > 0 Then Exit;
  If TokSp^[TP] = 0 Then Exit;
  K := TK; V := TV;
  Case K Of
    TK_INT, TK_BIGINT, TK_FLOAT, TK_STR, TK_DSTR_BEG, TK_SYM, TK_DSYM_BEG, TK_IDENT,
    TK_CONST, TK_IVAR, TK_CVAR, TK_GVAR, TK_LABEL, TK_WORDS_BEG, TK_SYMWORDS_BEG,
    TK_REGEX, TK_DREGEX_BEG : CmdArgStart := True;
    TK_KW : CmdArgStart := V In [KW_NIL, KW_TRUE, KW_FALSE, KW_SELF, KW_NOT, KW_DEFINED,
      KW_METHOD, KW_FILE, KW_LINE, KW_SUPER, KW_YIELD, KW_CASE, KW_IF, KW_BEGIN];
    TK_OP :
      Case V Of
        OP_LBRACK, OP_LPAREN, OP_ARROW, OP_NOT, OP_COLON2 : CmdArgStart := True;
        OP_MINUS, OP_STAR, OP_AMP, OP_POW, OP_TILDE, OP_PLUS : CmdArgStart := TokSp^[TP + 1] = 0;
      End;
  End;
  { "if" comme argument : seulement "puts if x" serait un modificateur }
  If (K = TK_KW) And (V = KW_IF) Then CmdArgStart := False;
End;

{ ---------------- litteraux ---------------- }

{ chaine interpolee : DSTR_BEG ... DSTR_END }
Function ParseDStr : LongInt;
Var N, Head, Tail, E, Save : LongInt;
Begin
  N := NodeAt(NK_DSTR);
  NextTok;
  Head := 0; Tail := 0;
  While (TK <> TK_DSTR_END) And (TK <> TK_EOF) Do
  Begin
    If TK = TK_STRPART Then
    Begin
      E := NodeAt(NK_STR); Nd^[E].A := TV; NextTok;
      ListAdd(Head, Tail, E);
    End
    Else If TK = TK_INTERP_BEG Then
    Begin
      NextTok;
      Save := NoCmd; NoCmd := 0;
      E := NodeAt(NK_SEQ);
      Begin GTmp := ParseStmts(False); Nd^[E].A := GTmp End;
      NoCmd := Save;
      If TK <> TK_INTERP_END Then ErrUnexpected;
      While (TK <> TK_INTERP_END) And (TK <> TK_EOF) Do NextTok;
      NextTok;
      ListAdd(Head, Tail, E);
    End
    Else Begin ErrUnexpected; NextTok; End;
  End;
  NextTok;
  Nd^[N].A := Head;
  ParseDStr := N;
End;

Function ParseWords(Sym : Boolean) : LongInt;
Var N, Head, Tail, E : LongInt;
Begin
  N := NodeAt(NK_ARRAY);
  NextTok;
  Head := 0; Tail := 0;
  While (TK = TK_STR) Do
  Begin
    If Sym Then Begin E := NodeAt(NK_SYM); Begin GTmp := NameId(SLitStr(TV)); Nd^[E].A := GTmp End; End
    Else Begin E := NodeAt(NK_STR); Nd^[E].A := TV; End;
    NextTok;
    ListAdd(Head, Tail, E);
  End;
  If TK = TK_WORDS_END Then NextTok Else ErrUnexpected;
  Nd^[N].A := Head;
  ParseWords := N;
End;

{ ---------------- arguments ---------------- }

{ un argument : *x, **x, &x, cle: v, a => b, expression.
  Les paires vont dans le hachage final (Hash), &x dans Blk. }
Procedure ParseOneArg(Var Head, Tail, HashN, HTail, Blk : LongInt);
Var N, K, V, P : LongInt;
Begin
  If IsOp(OP_STAR) Then
  Begin
    N := NodeAt(NK_SPLAT); NextTok;
    Begin GTmp := ParseArg; Nd^[N].A := GTmp End;
    ListAdd(Head, Tail, N);
    Exit;
  End;
  If IsOp(OP_POW) Then
  Begin
    N := NodeAt(NK_DSPLAT); NextTok;
    Begin GTmp := ParseArg; Nd^[N].A := GTmp End;
    If HashN = 0 Then Begin HashN := NodeAt(NK_HASH); ListAdd(Head, Tail, HashN); End;
    ListAdd(Nd^[HashN].A, HTail, N);
    Exit;
  End;
  If IsOp(OP_AMP) Then
  Begin
    N := NodeAt(NK_BLOCKPASS); NextTok;
    If IsOp(OP_RPAREN) Or IsOp(OP_COMMA) Then Nd^[N].A := 0
    Else Begin GTmp := ParseArg; Nd^[N].A := GTmp End;
    Blk := N;
    Exit;
  End;
  If TK = TK_LABEL Then
  Begin
    P := NodeAt(NK_PAIR);
    K := NodeAt(NK_SYM); Nd^[K].A := TV;
    NextTok;
    SkipNL;
    If IsOp(OP_COMMA) Or IsOp(OP_RPAREN) Or (TK = TK_NL) Then
    Begin
      { cle: seule (Ruby 3.1) : valeur de la variable ou methode du meme nom }
      V := FindVar(Nd^[K].A, True);
      If V > 0 Then Begin V := NewNode(NK_LVAR, Nd^[K].Ln, Nd^[K].Cl); Begin GTmp := FindVar(Nd^[K].A, True); Nd^[V].A := GTmp End; End
      Else Begin V := MkCall(0, Nd^[K].A, 0, Nd^[K].Ln, Nd^[K].Cl); Nd^[V].E := CF_VCALL Or CF_FCALL; End;
    End
    Else V := ParseArg;
    Nd^[P].A := K; Nd^[P].B := V;
    If HashN = 0 Then Begin HashN := NodeAt(NK_HASH); ListAdd(Head, Tail, HashN); End;
    ListAdd(Nd^[HashN].A, HTail, P);
    Exit;
  End;
  N := ParseArg;
  If IsOp(OP_ASSOC) Then
  Begin
    P := NodeAt(NK_PAIR);
    NextTok; SkipNL;
    Nd^[P].A := N; Begin GTmp := ParseArg; Nd^[P].B := GTmp End;
    If HashN = 0 Then Begin HashN := NodeAt(NK_HASH); ListAdd(Head, Tail, HashN); End;
    ListAdd(Nd^[HashN].A, HTail, P);
    Exit;
  End;
  ListAdd(Head, Tail, N);
End;

{ (args) : le jeton courant est '(' }
Procedure ParseParenArgs(Var Args, Blk : LongInt);
Var Tail, HashN, HTail, SaveDo, SaveCmd, SavePipe : LongInt;
Begin
  NextTok;
  Args := 0; Tail := 0; HashN := 0; HTail := 0;
  SaveDo := NoDo; NoDo := 0; SaveCmd := NoCmd; NoCmd := 0; SavePipe := NoPipe; NoPipe := 0;
  SkipNL;
  While Not IsOp(OP_RPAREN) And (TK <> TK_EOF) Do
  Begin
    ParseOneArg(Args, Tail, HashN, HTail, Blk);
    SkipNL;
    If IsOp(OP_COMMA) Then Begin NextTok; SkipNL; End
    Else Break;
  End;
  NoDo := SaveDo; NoCmd := SaveCmd; NoPipe := SavePipe;
  ExpectOp(OP_RPAREN);
End;

{ arguments de commande (sans parentheses), jusqu'a la fin de ligne }
Procedure ParseCmdArgs(Var Args, Blk : LongInt);
Var Tail, HashN, HTail : LongInt;
Begin
  Args := 0; Tail := 0; HashN := 0; HTail := 0;
  Inc(NoDo);
  While True Do
  Begin
    ParseOneArg(Args, Tail, HashN, HTail, Blk);
    If IsOp(OP_COMMA) Then Begin NextTok; SkipNL; End
    Else Break;
  End;
  Dec(NoDo);
End;

{ bloc apres un appel : accolades |x| ... ou do |x| ... end }
Procedure AttachBlock(Call : LongInt);
Begin
  If Nd^[Call].K <> NK_CALL Then
    If Not (Nd^[Call].K In [NK_SUPER, NK_YIELD]) Then Exit;
  If Nd^[Call].D <> 0 Then Exit;
  If IsOp(OP_LBRACE) Then Begin GTmp := ParseBlock(False); Nd^[Call].D := GTmp End
  Else If IsKw(KW_DO) And (NoDo = 0) Then Begin GTmp := ParseBlock(False); Nd^[Call].D := GTmp End;
End;

{ ---------------- parametres ---------------- }

Function ParseParamList(CloseOp : LongInt; IsBlock : Boolean) : LongInt; Forward;

Function ParseOneParam(IsBlock : Boolean; Var SeenRest : Boolean) : LongInt;
Var P, Nm, S : LongInt;
Begin
  P := NodeAt(NK_PARAM);
  ParseOneParam := P;
  If IsOp(OP_STAR) Then
  Begin
    NextTok;
    Nd^[P].B := PK_REST; SeenRest := True;
    If TK = TK_IDENT Then Begin Nd^[P].A := TV; NextTok; End
    Else Begin GTmp := NameId('*rest'); Nd^[P].A := GTmp End;
    Begin GTmp := DeclareVar(Nd^[P].A); Nd^[P].D := GTmp End;
    Exit;
  End;
  If IsOp(OP_POW) Then
  Begin
    NextTok;
    Nd^[P].B := PK_KWREST;
    If TK = TK_IDENT Then Begin Nd^[P].A := TV; NextTok; End
    Else Begin GTmp := NameId('**kw'); Nd^[P].A := GTmp End;
    Begin GTmp := DeclareVar(Nd^[P].A); Nd^[P].D := GTmp End;
    Exit;
  End;
  If IsOp(OP_AMP) Then
  Begin
    NextTok;
    Nd^[P].B := PK_BLOCK;
    If TK = TK_IDENT Then Begin Nd^[P].A := TV; NextTok; End
    Else Begin GTmp := NameId('&blk'); Nd^[P].A := GTmp End;
    Begin GTmp := DeclareVar(Nd^[P].A); Nd^[P].D := GTmp End;
    Exit;
  End;
  If IsOp(OP_LPAREN) Then
  Begin
    { destructuration (a, b) }
    NextTok;
    Nd^[P].B := PK_DESTR;
    Begin GTmp := ParseParamList(OP_RPAREN, True); Nd^[P].C := GTmp End;
    ExpectOp(OP_RPAREN);
    Begin GTmp := NameId('()'); Nd^[P].A := GTmp End;
    Begin GTmp := DeclareVar(NameId('(destr' + IStr(P) + ')')); Nd^[P].D := GTmp End;
    Exit;
  End;
  If TK = TK_LABEL Then
  Begin
    Nm := TV; NextTok;
    Nd^[P].A := Nm;
    If IsOp(OP_COMMA) Or IsOp(OP_RPAREN) Or IsOp(OP_PIPE) Or (TK = TK_NL) Then Nd^[P].B := PK_KEYREQ
    Else
    Begin
      Nd^[P].B := PK_KEY;
      S := NoPipe;
      If IsBlock Then Inc(NoPipe);
      Begin GTmp := ParseTernary; Nd^[P].C := GTmp End;
      NoPipe := S;
    End;
    Begin GTmp := DeclareVar(Nm); Nd^[P].D := GTmp End;
    Exit;
  End;
  If TK = TK_IDENT Then
  Begin
    Nm := TV; NextTok;
    Nd^[P].A := Nm;
    Begin GTmp := DeclareVar(Nm); Nd^[P].D := GTmp End;
    If IsOp(OP_ASSIGN) Then
    Begin
      NextTok;
      Nd^[P].B := PK_OPT;
      S := NoPipe;
      If IsBlock Then Inc(NoPipe);
      Begin GTmp := ParseTernary; Nd^[P].C := GTmp End;
      NoPipe := S;
    End
    Else If SeenRest Then Nd^[P].B := PK_POST
    Else Nd^[P].B := PK_REQ;
    Exit;
  End;
  ErrUnexpected;
  NextTok;
  Nd^[P].B := PK_REQ;
  Begin GTmp := NameId('?'); Nd^[P].A := GTmp End;
  Begin GTmp := DeclareVar(Nd^[P].A); Nd^[P].D := GTmp End;
End;

Function ParseParamList(CloseOp : LongInt; IsBlock : Boolean) : LongInt;
Var Head, Tail, P : LongInt; SeenRest : Boolean;
Begin
  Head := 0; Tail := 0; SeenRest := False;
  SkipNL;
  While (TK <> TK_EOF) And Not IsOp(CloseOp) And Not ((CloseOp = 0) And ((TK = TK_NL) Or IsOp(OP_ASSIGN))) Do
  Begin
    P := ParseOneParam(IsBlock, SeenRest);
    ListAdd(Head, Tail, P);
    If IsOp(OP_COMMA) Then Begin NextTok; SkipNL; End
    Else If IsBlock And (TK = TK_NL) And (CloseOp = OP_PIPE) Then SkipNL
    Else Break;
  End;
  If IsBlock And (CloseOp = OP_PIPE) And (TK = TK_NL) Then SkipNL;
  { variables locales du bloc : |x; y| }
  ParseParamList := Head;
End;

Function MkParams(Head : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := NodeAt(NK_PARAMS);
  Nd^[N].A := Head;
  MkParams := N;
End;

{ ---------------- blocs et lambdas ---------------- }

{ corps avec rescue/else/ensure eventuels (def, do...end, begin) }
Function ParseBodyRescue(Ln, Cl : LongInt) : LongInt;
Var Body, B, RHead, RTail, R, CHead, CTail, E : LongInt;
Begin
  Body := ParseStmts(False);
  If Not (IsKw(KW_RESCUE) Or IsKw(KW_ENSURE) Or IsKw(KW_ELSE)) Then
  Begin
    ParseBodyRescue := Body;
    Exit;
  End;
  B := NewNode(NK_BEGIN, Ln, Cl);
  Nd^[B].A := Body;
  RHead := 0; RTail := 0;
  While IsKw(KW_RESCUE) Do
  Begin
    R := NodeAt(NK_RESCUE);
    NextTok;
    CHead := 0; CTail := 0;
    While Not (IsOp(OP_ASSOC) Or IsKw(KW_THEN) Or (TK = TK_NL) Or (TK = TK_EOF)) Do
    Begin
      If IsOp(OP_STAR) Then
      Begin
        E := NodeAt(NK_SPLAT); NextTok; Begin GTmp := ParseTernary; Nd^[E].A := GTmp End;
      End
      Else E := ParseTernary;
      ListAdd(CHead, CTail, E);
      If IsOp(OP_COMMA) Then Begin NextTok; SkipNL; End Else Break;
    End;
    Nd^[R].A := CHead;
    If IsOp(OP_ASSOC) Then
    Begin
      NextTok;
      If TK = TK_IDENT Then
      Begin
        E := NodeAt(NK_LVAR);
        Begin GTmp := FindVar(TV, True); Nd^[E].A := GTmp End;
        If Nd^[E].A < 0 Then Begin GTmp := DeclareVar(TV); Nd^[E].A := GTmp End;
        NextTok;
      End
      Else If TK = TK_IVAR Then Begin E := NodeAt(NK_IVAR); Nd^[E].A := TV; NextTok; End
      Else If TK = TK_GVAR Then Begin E := NodeAt(NK_GVAR); Nd^[E].A := TV; NextTok; End
      Else Begin ErrUnexpected; E := 0; End;
      Nd^[R].B := E;
    End;
    If IsKw(KW_THEN) Then NextTok;
    Begin GTmp := ParseStmts(False); Nd^[R].C := GTmp End;
    ListAdd(RHead, RTail, R);
  End;
  Nd^[B].B := RHead;
  If IsKw(KW_ELSE) Then Begin NextTok; Begin GTmp := ParseStmts(False); Nd^[B].C := GTmp End; End;
  If IsKw(KW_ENSURE) Then Begin NextTok; Begin GTmp := ParseStmts(False); Nd^[B].D := GTmp End; End;
  E := NewNode(NK_SEQ, Ln, Cl);
  Nd^[E].A := B;
  ParseBodyRescue := E;
End;

{ parametres implicites _1.._N d'un bloc }
Function NumParams(N : LongInt) : LongInt;
Var I, P, Head, Tail, Nm, V : LongInt;
Begin
  Head := 0; Tail := 0;
  For I := 1 To N Do
  Begin
    Nm := NameId('_' + Chr(48 + I));
    P := NodeAt(NK_PARAM);
    Nd^[P].A := Nm;
    Nd^[P].B := PK_REQ;
    V := Sc^[CurScope].FirstVar;
    While (V > 0) And (Vr^[V].Name <> Nm) Do V := Vr^[V].NextV;
    If V <= 0 Then V := DeclareVar(Nm);
    Nd^[P].D := V;
    ListAdd(Head, Tail, P);
  End;
  NumParams := MkParams(Head);
End;

Function ParseBlock(Lambda : Boolean) : LongInt;
Var B, SaveScope, Ps, SaveDo, SaveCmd, SavePipe : LongInt; Brace : Boolean;
Begin
  B := NodeAt(NK_BLOCK);
  Brace := IsOp(OP_LBRACE);
  NextTok;
  SaveScope := CurScope;
  CurScope := NewScope(SC_BLOCK, SaveScope);
  Sc^[CurScope].Lambda := Lambda;
  Nd^[B].C := CurScope;
  If Lambda Then Nd^[B].D := 1;
  SaveDo := NoDo; NoDo := 0; SaveCmd := NoCmd; NoCmd := 0; SavePipe := NoPipe; NoPipe := 0;
  Ps := 0;
  SkipNL;
  If IsOp(OP_PIPE) Then
  Begin
    NextTok;
    Ps := MkParams(ParseParamList(OP_PIPE, True));
    ExpectOp(OP_PIPE);
  End
  Else If IsOp(OP_OROR) Then
  Begin
    NextTok;
    Ps := MkParams(0);
  End;
  Nd^[B].A := Ps;
  If Ps <> 0 Then Sc^[CurScope].NumPar := -1;
  If Brace Then
  Begin
    Begin GTmp := ParseStmts(True); Nd^[B].B := GTmp End;
    ExpectOp(OP_RBRACE);
  End
  Else
  Begin
    Begin GTmp := ParseBodyRescue(Nd^[B].Ln, Nd^[B].Cl); Nd^[B].B := GTmp End;
    ExpectKw(KW_END);
  End;
  If (Ps = 0) And (Sc^[CurScope].NumPar > 0) Then Begin GTmp := NumParams(Sc^[CurScope].NumPar); Nd^[B].A := GTmp End;
  NoDo := SaveDo; NoCmd := SaveCmd; NoPipe := SavePipe;
  CurScope := SaveScope;
  ParseBlock := B;
End;

{ -> (x) bloc entre accolades }
Function ParseLambda : LongInt;
Var B, SaveScope, Ps, SaveDo, SaveCmd : LongInt;
Begin
  B := NodeAt(NK_BLOCK);
  NextTok;
  SaveScope := CurScope;
  CurScope := NewScope(SC_BLOCK, SaveScope);
  Sc^[CurScope].Lambda := True;
  Nd^[B].C := CurScope;
  Nd^[B].D := 1;
  SaveDo := NoDo; NoDo := 0; SaveCmd := NoCmd; NoCmd := 0;
  Ps := 0;
  If IsOp(OP_LPAREN) Then
  Begin
    NextTok;
    Ps := MkParams(ParseParamList(OP_RPAREN, False));
    ExpectOp(OP_RPAREN);
  End
  Else If TK = TK_IDENT Then
  Begin
    Ps := MkParams(ParseParamList(OP_LBRACE, False));
  End;
  Nd^[B].A := Ps;
  If IsOp(OP_LBRACE) Then
  Begin
    NextTok;
    Begin GTmp := ParseStmts(True); Nd^[B].B := GTmp End;
    ExpectOp(OP_RBRACE);
  End
  Else If IsKw(KW_DO) Then
  Begin
    NextTok;
    Begin GTmp := ParseBodyRescue(Nd^[B].Ln, Nd^[B].Cl); Nd^[B].B := GTmp End;
    ExpectKw(KW_END);
  End
  Else Err('''{'' ou ''do'' attendu apr' + #138 + 's ->');
  NoDo := SaveDo; NoCmd := SaveCmd;
  CurScope := SaveScope;
  ParseLambda := B;
End;

{ ---------------- primaires ---------------- }

Function ParseArrayLit : LongInt;
Var N, Head, Tail, HashN, HTail, Blk, SaveDo, SaveCmd, SavePipe : LongInt;
Begin
  N := NodeAt(NK_ARRAY);
  NextTok;
  Head := 0; Tail := 0; HashN := 0; HTail := 0; Blk := 0;
  SaveDo := NoDo; NoDo := 0; SaveCmd := NoCmd; NoCmd := 0; SavePipe := NoPipe; NoPipe := 0;
  SkipNL;
  While Not IsOp(OP_RBRACK) And (TK <> TK_EOF) Do
  Begin
    ParseOneArg(Head, Tail, HashN, HTail, Blk);
    SkipNL;
    If IsOp(OP_COMMA) Then Begin NextTok; SkipNL; End Else Break;
  End;
  NoDo := SaveDo; NoCmd := SaveCmd; NoPipe := SavePipe;
  ExpectOp(OP_RBRACK);
  Nd^[N].A := Head;
  ParseArrayLit := N;
End;

Function ParseHashLit : LongInt;
Var N, Head, Tail, P, K, SaveDo, SaveCmd, SavePipe, V : LongInt;
Begin
  N := NodeAt(NK_HASH);
  NextTok;
  Head := 0; Tail := 0;
  SaveDo := NoDo; NoDo := 0; SaveCmd := NoCmd; NoCmd := 0; SavePipe := NoPipe; NoPipe := 0;
  SkipNL;
  While Not IsOp(OP_RBRACE) And (TK <> TK_EOF) Do
  Begin
    If IsOp(OP_POW) Then
    Begin
      P := NodeAt(NK_DSPLAT); NextTok;
      Begin GTmp := ParseArg; Nd^[P].A := GTmp End;
    End
    Else If TK = TK_LABEL Then
    Begin
      P := NodeAt(NK_PAIR);
      K := NodeAt(NK_SYM); Nd^[K].A := TV;
      NextTok; SkipNL;
      Nd^[P].A := K;
      If IsOp(OP_COMMA) Or IsOp(OP_RBRACE) Then
      Begin
        V := FindVar(Nd^[K].A, True);
        If V > 0 Then Begin V := NewNode(NK_LVAR, Nd^[K].Ln, Nd^[K].Cl); Begin GTmp := FindVar(Nd^[K].A, True); Nd^[V].A := GTmp End; End
        Else Begin V := MkCall(0, Nd^[K].A, 0, Nd^[K].Ln, Nd^[K].Cl); Nd^[V].E := CF_VCALL Or CF_FCALL; End;
        Nd^[P].B := V;
      End
      Else Begin GTmp := ParseArg; Nd^[P].B := GTmp End;
    End
    Else
    Begin
      P := NodeAt(NK_PAIR);
      Begin GTmp := ParseArg; Nd^[P].A := GTmp End;
      SkipNL;
      If IsOp(OP_ASSOC) Then NextTok
      Else If IsOp(OP_COLON) And (Nd^[Nd^[P].A].K In [NK_STR, NK_DSTR]) Then
      Begin
        { "cle": valeur -> symbole }
        NextTok;
        K := NewNode(NK_DSYM, Nd^[P].Ln, Nd^[P].Cl);
        Nd^[K].A := Nd^[P].A;
        Nd^[P].A := K;
      End
      Else ExpectOp(OP_ASSOC);
      SkipNL;
      Begin GTmp := ParseArg; Nd^[P].B := GTmp End;
    End;
    ListAdd(Head, Tail, P);
    SkipNL;
    If IsOp(OP_COMMA) Then Begin NextTok; SkipNL; End Else Break;
  End;
  NoDo := SaveDo; NoCmd := SaveCmd; NoPipe := SavePipe;
  ExpectOp(OP_RBRACE);
  Nd^[N].A := Head;
  ParseHashLit := N;
End;

{ valeur optionnelle de return / break / next }
Function ParseJumpValue : LongInt;
Var Args, Blk, N : LongInt;
Begin
  ParseJumpValue := 0;
  If (TK = TK_NL) Or (TK = TK_EOF) Or IsOp(OP_RBRACE) Or IsOp(OP_RPAREN) Or IsOp(OP_COLON) Then Exit;
  If (TK = TK_KW) And (TV In [KW_IF, KW_UNLESS, KW_WHILE, KW_UNTIL, KW_END, KW_AND, KW_OR, KW_RESCUE, KW_THEN, KW_ELSE, KW_ELSIF, KW_WHEN, KW_ENSURE, KW_DO]) Then Exit;
  Blk := 0;
  ParseCmdArgs(Args, Blk);
  If Nd^[Args].Nx <> 0 Then
  Begin
    N := NewNode(NK_ARRAY, Nd^[Args].Ln, Nd^[Args].Cl);
    Nd^[N].A := Args;
    ParseJumpValue := N;
  End
  Else If Nd^[Args].K = NK_SPLAT Then
  Begin
    N := NewNode(NK_ARRAY, Nd^[Args].Ln, Nd^[Args].Cl);
    Nd^[N].A := Args;
    ParseJumpValue := N;
  End
  Else ParseJumpValue := Args;
End;

{ nom de methode apres def (ou alias) }
Function ParseMethName : LongInt;
Var Nm : LongInt;
Begin
  Nm := 0;
  Case TK Of
    TK_IDENT, TK_CONST :
      Begin
        Nm := TV; NextTok;
        { setter : nom= }
        If IsOp(OP_ASSIGN) And (TokSp^[TP] = 0) And ((TokK^[TP + 1] = TK_OP) And (TokV^[TP + 1] = OP_LPAREN)) Then
        Begin
          Nm := NameId(NameOf(Nm) + '=');
          NextTok;
        End;
      End;
    TK_KW : Begin Nm := NameId(KW_NAMES[TV]); NextTok; End;
    TK_LABEL :
      Begin
        Nm := TV; NextTok;
      End;
    TK_OP :
      Begin
        Case TV Of
          OP_LBRACK :
            Begin
              NextTok; ExpectOp(OP_RBRACK);
              If IsOp(OP_ASSIGN) And (TokSp^[TP] = 0) Then Begin NextTok; Nm := NameId('[]='); End
              Else Nm := NameId('[]');
            End;
          OP_PLUS, OP_MINUS, OP_NOT, OP_TILDE :
            Begin
              Nm := TV; NextTok;
              If (TK = TK_IVAR) And (NameOf(TV) = '@') Then
              Begin
                NextTok;
                If Nm = OP_MINUS Then Nm := NameId('-@') Else If Nm = OP_PLUS Then Nm := NameId('+@')
                Else Nm := NameId(OP_TEXT[Nm]);
              End
              Else Nm := NameId(OP_TEXT[Nm]);
            End;
          OP_STAR, OP_SLASH, OP_PERCENT, OP_POW, OP_EQ, OP_NE, OP_EQQ, OP_MATCH, OP_LT,
          OP_LE, OP_GT, OP_GE, OP_CMP, OP_SHL, OP_SHR, OP_AMP, OP_PIPE, OP_CARET :
            Begin Nm := NameId(OP_TEXT[TV]); NextTok; End;
        Else
          ErrUnexpected; NextTok;
        End;
      End;
  Else
    ErrUnexpected; NextTok;
  End;
  ParseMethName := Nm;
End;

Function ParseDef : LongInt;
Var N, SaveScope, Ps, Nm, Ln, Cl, Body, E, Recv : LongInt; Single : Boolean;
Begin
  Ln := CurLn; Cl := CurCl;
  Recv := 0;
  N := NodeAt(NK_DEF);
  NextTok;
  Single := False;
  If IsKw(KW_SELF) And IsOpAt(TP + 1, OP_DOT) Then
  Begin
    NextTok; NextTok;
    Single := True;
  End
  Else If (TK = TK_CONST) And IsOpAt(TP + 1, OP_DOT) Then
  Begin
    { def NomDeClasse.methode : comme self. (dans la classe) }
    NextTok; NextTok;
    Single := True;
  End
  Else If (TK = TK_IDENT) And IsOpAt(TP + 1, OP_DOT) Then
  Begin
    { def objet.methode : methode du singleton d'une variable }
    E := FindVar(TV, True);
    If E > 0 Then Begin Recv := NewNode(NK_LVAR, CurLn, CurCl); Nd^[Recv].A := E; End
    Else Begin Recv := MkCall(0, TV, 0, CurLn, CurCl); Nd^[Recv].E := CF_VCALL Or CF_FCALL; End;
    NextTok; NextTok;
    Single := True;
  End;
  Nm := ParseMethName;
  Nd^[N].A := Nm;
  If Single Then Nd^[N].D := 1 Or (Recv Shl 4);
  SaveScope := CurScope;
  CurScope := NewScope(SC_DEF, 0);
  Sc^[CurScope].Meth := Nm;
  Nd^[N].E := CurScope;
  Inc(InDef);
  If IsOp(OP_LPAREN) Then
  Begin
    NextTok;
    Ps := MkParams(ParseParamList(OP_RPAREN, False));
    ExpectOp(OP_RPAREN);
  End
  Else If (TK <> TK_NL) And Not IsOp(OP_ASSIGN) Then
    Ps := MkParams(ParseParamList(0, False))
  Else Ps := MkParams(0);
  Nd^[N].B := Ps;
  If IsOp(OP_ASSIGN) Then
  Begin
    { def carre(x) = x * x }
    NextTok; SkipNL;
    Body := NewNode(NK_SEQ, CurLn, CurCl);
    Begin GTmp := ParseStmt; Nd^[Body].A := GTmp End;
  End
  Else
  Begin
    Body := ParseBodyRescue(Ln, Cl);
    ExpectKw(KW_END);
  End;
  Nd^[N].C := Body;
  Dec(InDef);
  CurScope := SaveScope;
  E := 0;
  ParseDef := N;
End;

{ chemin d'une classe : Nom, A::B, ::Nom }
Function ParseCPath : LongInt;
Var N, M : LongInt;
Begin
  N := 0;
  If IsOp(OP_COLON2) Then
  Begin
    NextTok;
    N := NodeAt(NK_CONST); Nd^[N].C := 1;
    If TK = TK_CONST Then Begin Nd^[N].A := TV; NextTok; End Else ErrUnexpected;
  End
  Else If TK = TK_CONST Then
  Begin
    N := NodeAt(NK_CONST); Nd^[N].A := TV; NextTok;
  End
  Else Begin Err('nom de classe ou de module attendu'); NextTok; N := NodeAt(NK_CONST); Begin GTmp := NameId('?'); Nd^[N].A := GTmp End; End;
  While IsOp(OP_COLON2) And (TokK^[TP + 1] = TK_CONST) Do
  Begin
    NextTok;
    M := NodeAt(NK_CONST); Nd^[M].A := TV; Nd^[M].B := N;
    N := M;
    NextTok;
  End;
  ParseCPath := N;
End;

Var
  ClassSites : LongInt;

Function ParseClass : LongInt;
Var N, SaveScope, SaveDef : LongInt;
Begin
  N := NodeAt(NK_CLASS);
  NextTok;
  If IsOp(OP_SHL) Then
  Begin
    { class << self }
    Nd^[N].K := NK_SCLASS;
    NextTok;
    Begin GTmp := ParseTernary; Nd^[N].A := GTmp End;
    SaveScope := CurScope;
    CurScope := NewScope(SC_CLASS, 0);
    Nd^[N].D := CurScope;
    SaveDef := InDef; InDef := 0;
    Begin GTmp := ParseStmts(False); Nd^[N].C := GTmp End;
    InDef := SaveDef;
    CurScope := SaveScope;
    ExpectKw(KW_END);
    ParseClass := N;
    Exit;
  End;
  Begin GTmp := ParseCPath; Nd^[N].A := GTmp End;
  If IsOp(OP_LT) Then Begin NextTok; Begin GTmp := ParseTernary; Nd^[N].B := GTmp End; End;
  Inc(ClassSites);
  Nd^[N].E := ClassSites;
  SaveScope := CurScope;
  CurScope := NewScope(SC_CLASS, 0);
  Nd^[N].D := CurScope;
  SaveDef := InDef; InDef := 0;
  Begin GTmp := ParseBodyRescue(Nd^[N].Ln, Nd^[N].Cl); Nd^[N].C := GTmp End;
  InDef := SaveDef;
  CurScope := SaveScope;
  ExpectKw(KW_END);
  ParseClass := N;
End;

Function ParseModule : LongInt;
Var N, SaveScope, SaveDef : LongInt;
Begin
  N := NodeAt(NK_MODULE);
  NextTok;
  Begin GTmp := ParseCPath; Nd^[N].A := GTmp End;
  Inc(ClassSites);
  Nd^[N].E := ClassSites;
  SaveScope := CurScope;
  CurScope := NewScope(SC_CLASS, 0);
  Nd^[N].D := CurScope;
  SaveDef := InDef; InDef := 0;
  Begin GTmp := ParseStmts(False); Nd^[N].C := GTmp End;
  InDef := SaveDef;
  CurScope := SaveScope;
  ExpectKw(KW_END);
  ParseModule := N;
End;

Function ParseIf(Unless : Boolean) : LongInt;
Var N, E, SaveDo : LongInt;
Begin
  N := NodeAt(NK_IF);
  NextTok;
  SaveDo := NoDo; NoDo := 0;
  Begin GTmp := ParseExprStmt; Nd^[N].A := GTmp End;
  NoDo := SaveDo;
  If IsKw(KW_THEN) Then NextTok;
  If Unless Then
  Begin
    Begin GTmp := ParseStmts(False); Nd^[N].C := GTmp End;
    If IsKw(KW_ELSE) Then Begin NextTok; Begin GTmp := ParseStmts(False); Nd^[N].B := GTmp End; End;
    ExpectKw(KW_END);
    ParseIf := N;
    Exit;
  End;
  Begin GTmp := ParseStmts(False); Nd^[N].B := GTmp End;
  If IsKw(KW_ELSIF) Then
  Begin
    E := ParseIf(False);   { consomme le "end" commun }
    Nd^[N].C := E;
    ParseIf := N;
    Exit;
  End;
  If IsKw(KW_ELSE) Then Begin NextTok; Begin GTmp := ParseStmts(False); Nd^[N].C := GTmp End; End;
  ExpectKw(KW_END);
  ParseIf := N;
End;

Function ParseWhile(IsUntil : Boolean) : LongInt;
Var N : LongInt;
Begin
  N := NodeAt(NK_WHILE);
  NextTok;
  Inc(NoDo);
  Begin GTmp := ParseExprStmt; Nd^[N].A := GTmp End;
  Dec(NoDo);
  If IsKw(KW_DO) Then NextTok;
  Begin GTmp := ParseStmts(False); Nd^[N].B := GTmp End;
  ExpectKw(KW_END);
  If IsUntil Then Nd^[N].D := 1;
  ParseWhile := N;
End;

Function ParseLhsTarget : LongInt; Forward;

Function ParseFor : LongInt;
Var N, Head, Tail, T, M : LongInt;
Begin
  N := NodeAt(NK_FOR);
  NextTok;
  Head := 0; Tail := 0;
  While True Do
  Begin
    T := ParseLhsTarget;
    ListAdd(Head, Tail, T);
    If IsOp(OP_COMMA) Then NextTok Else Break;
  End;
  If Nd^[Head].Nx <> 0 Then
  Begin
    M := NewNode(NK_MASGN, Nd^[Head].Ln, Nd^[Head].Cl);
    Nd^[M].A := Head; Nd^[M].C := -1;
    Nd^[N].A := M;
  End
  Else Nd^[N].A := Head;
  ExpectKw(KW_IN);
  Inc(NoDo);
  Begin GTmp := ParseExprStmt; Nd^[N].B := GTmp End;
  Dec(NoDo);
  If IsKw(KW_DO) Then NextTok;
  Begin GTmp := ParseStmts(False); Nd^[N].C := GTmp End;
  ExpectKw(KW_END);
  ParseFor := N;
End;

Function ParseCase : LongInt;
Var N, W, WHead, WTail, VHead, VTail, V : LongInt;
Begin
  N := NodeAt(NK_CASE);
  NextTok;
  If TK <> TK_NL Then Begin GTmp := ParseExprStmt; Nd^[N].A := GTmp End;
  SkipNL;
  WHead := 0; WTail := 0;
  While IsKw(KW_WHEN) Do
  Begin
    W := NodeAt(NK_WHEN);
    NextTok;
    VHead := 0; VTail := 0;
    While True Do
    Begin
      If IsOp(OP_STAR) Then
      Begin
        V := NodeAt(NK_SPLAT); NextTok; Begin GTmp := ParseTernary; Nd^[V].A := GTmp End;
      End
      Else V := ParseTernary;
      ListAdd(VHead, VTail, V);
      If IsOp(OP_COMMA) Then Begin NextTok; SkipNL; End Else Break;
    End;
    Nd^[W].A := VHead;
    If IsKw(KW_THEN) Then NextTok;
    Begin GTmp := ParseStmts(False); Nd^[W].B := GTmp End;
    ListAdd(WHead, WTail, W);
  End;
  If IsKw(KW_IN) Then Err('filtrage de motifs (case ... in) non pris en charge');
  Nd^[N].B := WHead;
  If IsKw(KW_ELSE) Then Begin NextTok; Begin GTmp := ParseStmts(False); Nd^[N].C := GTmp End; End;
  ExpectKw(KW_END);
  ParseCase := N;
End;

Function ParseBegin : LongInt;
Var Ln, Cl, B, N : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  NextTok;
  B := ParseBodyRescue(Ln, Cl);
  ExpectKw(KW_END);
  { begin ... end seul : NK_BEGIN pour "begin ... end while" }
  If (Nd^[B].K = NK_SEQ) And (Nd^[B].A <> 0) And (Nd^[Nd^[B].A].K = NK_BEGIN) And (Nd^[Nd^[B].A].Nx = 0) Then
    ParseBegin := Nd^[B].A
  Else
  Begin
    N := NewNode(NK_BEGIN, Ln, Cl);
    Nd^[N].A := B;
    ParseBegin := N;
  End;
End;

{ identificateur : variable, appel, appel de commande }
Function ParseIdent : LongInt;
Var Nm, Ln, Cl, V, N, Args, Blk, R : LongInt; S : String;
Begin
  Nm := TV; Ln := CurLn; Cl := CurCl;
  NextTok;
  S := NameOf(Nm);
  { appel avec parentheses collees }
  If IsOp(OP_LPAREN) And (TokSp^[TP] = 0) Then
  Begin
    Blk := 0;
    ParseParenArgs(Args, Blk);
    If ((S = 'require_relative') Or (S = 'require') Or (S = 'load')) And (Args <> 0) And (Nd^[Args].K = NK_STR) And (Nd^[Args].Nx = 0) Then
    Begin
      RequireFile(SLitStr(Nd^[Args].A), S <> 'require', R, Ln, Cl);
      If R <> 0 Then Begin ParseIdent := R; Exit; End;
    End;
    N := MkCall(0, Nm, Args, Ln, Cl);
    Nd^[N].E := CF_PARENS Or CF_FCALL;
    Nd^[N].D := Blk;
    AttachBlock(N);
    ParseIdent := N;
    Exit;
  End;
  V := FindVar(Nm, True);
  If (V <= 0) And (Length(S) = 2) And (S[1] = '_') And (S[2] In ['1'..'9']) And
     (Sc^[CurScope].Kind = SC_BLOCK) And (Sc^[CurScope].NumPar >= 0) Then
  Begin
    { parametre numerote d'un bloc sans |params| }
    V := DeclareVar(Nm);
    If Ord(S[2]) - 48 > Sc^[CurScope].NumPar Then Sc^[CurScope].NumPar := Ord(S[2]) - 48;
  End;
  If V > 0 Then
  Begin
    N := NewNode(NK_LVAR, Ln, Cl);
    Nd^[N].A := V;
    ParseIdent := N;
    Exit;
  End;
  If CmdArgStart Then
  Begin
    Blk := 0;
    ParseCmdArgs(Args, Blk);
    If ((S = 'require_relative') Or (S = 'require') Or (S = 'load')) And (Args <> 0) And (Nd^[Args].K = NK_STR) And (Nd^[Args].Nx = 0) Then
    Begin
      RequireFile(SLitStr(Nd^[Args].A), S <> 'require', R, Ln, Cl);
      If R <> 0 Then Begin ParseIdent := R; Exit; End;
    End;
    N := MkCall(0, Nm, Args, Ln, Cl);
    Nd^[N].E := CF_FCALL;
    Nd^[N].D := Blk;
    AttachBlock(N);
    ParseIdent := N;
    Exit;
  End;
  N := MkCall(0, Nm, 0, Ln, Cl);
  Nd^[N].E := CF_VCALL Or CF_FCALL;
  AttachBlock(N);
  If Nd^[N].D <> 0 Then Nd^[N].E := CF_FCALL;
  ParseIdent := N;
End;

Function ParsePrimary : LongInt;
Var N, K, Args, Blk, Ln, Cl, Save : LongInt;
Begin
  ParsePrimary := 0;
  Ln := CurLn; Cl := CurCl;
  Case TK Of
    TK_INT : Begin N := NodeAt(NK_INT); Nd^[N].A := TV; NextTok; ParsePrimary := N; End;
    TK_BIGINT : Begin N := NodeAt(NK_BIGINT); Nd^[N].A := TV; Nd^[N].B := TokX^[TP] And $FF; Nd^[N].C := (TokX^[TP] Shr 8) And 1; NextTok; ParsePrimary := N; End;
    TK_FLOAT : Begin N := NodeAt(NK_FLOAT); Nd^[N].A := TV; NextTok; ParsePrimary := N; End;
    TK_STR :
      Begin
        N := NodeAt(NK_STR); Nd^[N].A := TV; NextTok;
        { "a" "b" : concatenation des litteraux voisins }
        While TK = TK_STR Do
        Begin
          SCurLen := SLitLen^[Nd^[N].A];
          Move(SPool^[SLitStart^[Nd^[N].A]], SCur[0], SCurLen);
          Move(SPool^[SLitStart^[TV]], SCur[SCurLen], SLitLen^[TV]);
          SCurLen := SCurLen + SLitLen^[TV];
          Begin GTmp := SLitAdd; Nd^[N].A := GTmp End;
          NextTok;
        End;
        ParsePrimary := N;
      End;
    TK_DSTR_BEG : ParsePrimary := ParseDStr;
    TK_DSYM_BEG :
      Begin
        N := NodeAt(NK_DSYM);
        TokK^[TP] := TK_DSTR_BEG;
        Begin GTmp := ParseDStr; Nd^[N].A := GTmp End;
        ParsePrimary := N;
      End;
    TK_REGEX : Begin N := NodeAt(NK_REGEX); Nd^[N].A := TV; Nd^[N].B := TokX^[TP]; NextTok; ParsePrimary := N; End;
    TK_DREGEX_BEG :
      Begin
        N := NodeAt(NK_DREGEX);
        TokK^[TP] := TK_DSTR_BEG;
        Begin GTmp := ParseDStr; Nd^[N].A := GTmp End;
        Nd^[N].B := TokX^[TP - 1];
        ParsePrimary := N;
      End;
    TK_SYM : Begin N := NodeAt(NK_SYM); Nd^[N].A := TV; NextTok; ParsePrimary := N; End;
    TK_WORDS_BEG : ParsePrimary := ParseWords(False);
    TK_SYMWORDS_BEG : ParsePrimary := ParseWords(True);
    TK_IDENT : ParsePrimary := ParseIdent;
    TK_CONST :
      Begin
        K := TV; NextTok;
        If IsOp(OP_LPAREN) And (TokSp^[TP] = 0) Then
        Begin
          Blk := 0;
          ParseParenArgs(Args, Blk);
          N := MkCall(0, K, Args, Ln, Cl);
          Nd^[N].E := CF_PARENS Or CF_FCALL;
          Nd^[N].D := Blk;
          AttachBlock(N);
        End
        Else If (TK = TK_STR) And (TokSp^[TP] = 1) And (NoCmd = 0) Then
        Begin
          { Integer "12" }
          Blk := 0;
          ParseCmdArgs(Args, Blk);
          N := MkCall(0, K, Args, Ln, Cl);
          Nd^[N].E := CF_FCALL;
        End
        Else
        Begin
          N := NewNode(NK_CONST, Ln, Cl);
          Nd^[N].A := K;
        End;
        ParsePrimary := N;
      End;
    TK_IVAR : Begin N := NodeAt(NK_IVAR); Nd^[N].A := TV; NextTok; ParsePrimary := N; End;
    TK_CVAR : Begin N := NodeAt(NK_CVAR); Nd^[N].A := TV; NextTok; ParsePrimary := N; End;
    TK_GVAR :
      Begin
        N := NodeAt(NK_GVAR); Nd^[N].A := TV;
        If (Length(NameOf(TV)) = 2) And (NameOf(TV)[2] >= '1') And (NameOf(TV)[2] <= '9') Then
        Begin
          Nd^[N].K := NK_NTHREF; Begin GTmp := Ord(NameOf(TV)[2]) - 48; Nd^[N].A := GTmp End;
        End;
        NextTok; ParsePrimary := N;
      End;
    TK_LABEL :
      Begin
        Err('erreur de syntaxe : ''' + TokText(TP) + ''' inattendu');
        NextTok;
        ParsePrimary := NodeAt(NK_NIL);
      End;
    TK_KW :
      Case TV Of
        KW_NIL : Begin ParsePrimary := NodeAt(NK_NIL); NextTok; End;
        KW_TRUE : Begin ParsePrimary := NodeAt(NK_TRUE); NextTok; End;
        KW_FALSE : Begin ParsePrimary := NodeAt(NK_FALSE); NextTok; End;
        KW_SELF : Begin ParsePrimary := NodeAt(NK_SELF); NextTok; End;
        KW_METHOD : Begin ParsePrimary := NodeAt(NK_METHNAME); NextTok; End;
        KW_FILE : Begin N := NodeAt(NK_FILE); NextTok; ParsePrimary := N; End;
        KW_LINE : Begin N := NodeAt(NK_INT); Nd^[N].A := Ln; NextTok; ParsePrimary := N; End;
        KW_IF : ParsePrimary := ParseIf(False);
        KW_UNLESS : ParsePrimary := ParseIf(True);
        KW_WHILE : ParsePrimary := ParseWhile(False);
        KW_UNTIL : ParsePrimary := ParseWhile(True);
        KW_CASE : ParsePrimary := ParseCase;
        KW_FOR : ParsePrimary := ParseFor;
        KW_BEGIN : ParsePrimary := ParseBegin;
        KW_DEF : ParsePrimary := ParseDef;
        KW_CLASS : ParsePrimary := ParseClass;
        KW_MODULE : ParsePrimary := ParseModule;
        KW_RETURN : Begin N := NodeAt(NK_RETURN); NextTok; Begin GTmp := ParseJumpValue; Nd^[N].A := GTmp End; ParsePrimary := N; End;
        KW_BREAK : Begin N := NodeAt(NK_BREAK); NextTok; Begin GTmp := ParseJumpValue; Nd^[N].A := GTmp End; ParsePrimary := N; End;
        KW_NEXT : Begin N := NodeAt(NK_NEXT); NextTok; Begin GTmp := ParseJumpValue; Nd^[N].A := GTmp End; ParsePrimary := N; End;
        KW_REDO : Begin ParsePrimary := NodeAt(NK_REDO); NextTok; End;
        KW_RETRY : Begin ParsePrimary := NodeAt(NK_RETRY); NextTok; End;
        KW_YIELD :
          Begin
            N := NodeAt(NK_YIELD); NextTok;
            Sc^[CurScope].HasYield := True;
            Blk := 0;
            If IsOp(OP_LPAREN) And (TokSp^[TP] = 0) Then Begin ParseParenArgs(Args, Blk); Nd^[N].C := Args; End
            Else If CmdArgStart Then Begin ParseCmdArgs(Args, Blk); Nd^[N].C := Args; End;
            ParsePrimary := N;
          End;
        KW_SUPER :
          Begin
            N := NodeAt(NK_SUPER); NextTok;
            Blk := 0;
            If IsOp(OP_LPAREN) And (TokSp^[TP] = 0) Then Begin ParseParenArgs(Args, Blk); Nd^[N].C := Args; End
            Else If CmdArgStart Then Begin ParseCmdArgs(Args, Blk); Nd^[N].C := Args; End
            Else Nd^[N].E := CF_ZSUPER;
            Nd^[N].D := Blk;
            AttachBlock(N);
            ParsePrimary := N;
          End;
        KW_DEFINED :
          Begin
            N := NodeAt(NK_DEFINED); NextTok;
            If IsOp(OP_LPAREN) Then
            Begin
              NextTok; SkipNL;
              Begin GTmp := ParseExprStmt; Nd^[N].A := GTmp End;
              SkipNL;
              ExpectOp(OP_RPAREN);
            End
            Else Begin GTmp := ParseUnary; Nd^[N].A := GTmp End;
            ParsePrimary := N;
          End;
        KW_NOT :
          Begin
            N := NodeAt(NK_NOT); NextTok;
            Begin GTmp := ParseExprStmt; Nd^[N].A := GTmp End;
            ParsePrimary := N;
          End;
        KW_ALIAS :
          Begin
            N := NodeAt(NK_ALIAS); NextTok;
            If TK = TK_SYM Then Begin Nd^[N].A := TV; NextTok; End Else Begin GTmp := ParseMethName; Nd^[N].A := GTmp End;
            If TK = TK_SYM Then Begin Nd^[N].B := TV; NextTok; End Else Begin GTmp := ParseMethName; Nd^[N].B := GTmp End;
            ParsePrimary := N;
          End;
        KW_BEGINUP, KW_ENDUP :
          Begin
            Err('BEGIN et END ne sont pas pris en charge');
            NextTok;
            If IsOp(OP_LBRACE) Then Begin N := ParseBlock(False); End;
            ParsePrimary := NodeAt(NK_NIL);
          End;
        KW_UNDEF :
          Begin
            Err('undef n''est pas pris en charge');
            NextTok; NextTok;
            ParsePrimary := NodeAt(NK_NIL);
          End;
      Else
        ErrUnexpected; NextTok;
        ParsePrimary := NodeAt(NK_NIL);
      End;
    TK_OP :
      Case TV Of
        OP_LPAREN :
          Begin
            NextTok;
            Save := NoCmd; NoCmd := 0;
            K := NoDo; NoDo := 0;
            N := NewNode(NK_SEQ, Ln, Cl);
            Begin GTmp := ParseStmts(False); Nd^[N].A := GTmp End;
            NoCmd := Save; NoDo := K;
            SkipNL;
            ExpectOp(OP_RPAREN);
            If Nd^[N].A = 0 Then N := NewNode(NK_NIL, Ln, Cl)
            Else If Nd^[Nd^[N].A].Nx = 0 Then N := Nd^[N].A;
            ParsePrimary := N;
          End;
        OP_LBRACK : ParsePrimary := ParseArrayLit;
        OP_LBRACE : ParsePrimary := ParseHashLit;
        OP_ARROW : ParsePrimary := ParseLambda;
        OP_COLON2 :
          Begin
            NextTok;
            N := NodeAt(NK_CONST); Nd^[N].C := 1;
            If TK = TK_CONST Then Begin Nd^[N].A := TV; NextTok; End Else ErrUnexpected;
            ParsePrimary := N;
          End;
        OP_DOT2, OP_DOT3 :
          Begin
            { intervalle sans debut (..5) }
            N := NodeAt(NK_RANGE);
            If TV = OP_DOT3 Then Nd^[N].C := 1;
            NextTok;
            Begin GTmp := ParseTernary; Nd^[N].B := GTmp End;
            ParsePrimary := N;
          End;
      Else
        ErrUnexpected; NextTok;
        ParsePrimary := NodeAt(NK_NIL);
      End;
  Else
    ErrUnexpected;
    If TK <> TK_EOF Then NextTok;
    ParsePrimary := NodeAt(NK_NIL);
  End;
End;

{ suites .m, &.m, ::X, [i] }
Function ParsePostfix : LongInt;
Var N, M, Nm, Args, Blk, Ln, Cl, ATail, HN, HT : LongInt; Safe : Boolean;
Begin
  N := ParsePrimary;
  While True Do
  Begin
    If IsOp(OP_DOT) Or IsOp(OP_ANDDOT) Then
    Begin
      Safe := IsOp(OP_ANDDOT);
      NextTok;
      SkipNL;
      Ln := CurLn; Cl := CurCl;
      If IsOp(OP_LPAREN) Then Nm := NameId('call')
      Else
      Begin
        Case TK Of
          TK_IDENT, TK_CONST : Begin Nm := TV; NextTok; End;
          TK_KW : Begin Nm := NameId(KW_NAMES[TV]); NextTok; End;
          TK_LABEL :
            Begin
              { a.b: (dans un ternaire) : on rend le ':' }
              Nm := TV; TokK^[TP] := TK_OP; TokV^[TP] := OP_COLON;
            End;
          TK_OP :
            Begin
              If TV In [OP_PLUS, OP_MINUS, OP_STAR, OP_SLASH, OP_PERCENT, OP_POW, OP_EQ, OP_LT, OP_LE, OP_GT, OP_GE, OP_CMP, OP_SHL, OP_SHR, OP_AMP, OP_PIPE, OP_CARET, OP_NOT, OP_EQQ] Then
                Nm := NameId(OP_TEXT[TV])
              Else Begin ErrUnexpected; Nm := NameId('?'); End;
              NextTok;
            End;
        Else
          Err('nom de m' + #130 + 'thode attendu apr' + #138 + 's ''.''');
          Nm := NameId('?');
        End;
      End;
      M := MkCall(N, Nm, 0, Ln, Cl);
      If Safe Then Nd^[M].E := CF_SAFE;
      Blk := 0;
      If IsOp(OP_LPAREN) And (TokSp^[TP] = 0) Then
      Begin
        ParseParenArgs(Args, Blk);
        Nd^[M].C := Args; Nd^[M].D := Blk;
        Nd^[M].E := Nd^[M].E Or CF_PARENS;
      End
      Else If CmdArgStart Then
      Begin
        ParseCmdArgs(Args, Blk);
        Nd^[M].C := Args; Nd^[M].D := Blk;
      End;
      AttachBlock(M);
      N := M;
      Continue;
    End;
    If IsOp(OP_COLON2) Then
    Begin
      NextTok;
      Ln := CurLn; Cl := CurCl;
      If (TK = TK_CONST) And Not (IsOpAt(TP + 1, OP_LPAREN) And (TokSp^[TP + 1] = 0)) Then
      Begin
        M := NewNode(NK_CONST, Ln, Cl);
        Nd^[M].A := TV; Nd^[M].B := N;
        NextTok;
        N := M;
        Continue;
      End;
      If (TK = TK_IDENT) Or (TK = TK_CONST) Then
      Begin
        Nm := TV; NextTok;
        M := MkCall(N, Nm, 0, Ln, Cl);
        Blk := 0;
        If IsOp(OP_LPAREN) And (TokSp^[TP] = 0) Then
        Begin
          ParseParenArgs(Args, Blk);
          Nd^[M].C := Args; Nd^[M].D := Blk;
        End;
        AttachBlock(M);
        N := M;
        Continue;
      End;
      ErrUnexpected;
      Break;
    End;
    If IsOp(OP_LBRACK) And Not ((TokSp^[TP] = 1) And (Nd^[N].K = NK_CALL) And (Nd^[N].E And CF_VCALL <> 0)) Then
    Begin
      Ln := CurLn; Cl := CurCl;
      NextTok;
      Args := 0; Blk := 0; ATail := 0; HN := 0; HT := 0;
      SkipNL;
      While Not IsOp(OP_RBRACK) And (TK <> TK_EOF) Do
      Begin
        ParseOneArg(Args, ATail, HN, HT, Blk);
        SkipNL;
        If IsOp(OP_COMMA) Then Begin NextTok; SkipNL; End Else Break;
      End;
      ExpectOp(OP_RBRACK);
      M := MkCall(N, NameId('[]'), Args, Ln, Cl);
      N := M;
      Continue;
    End;
    Break;
  End;
  ParsePostfix := N;
End;

Function ParseUnaryMinus : LongInt; Forward;

{ ** (associatif a droite) }
Function ParsePow : LongInt;
Var N, Ln, Cl : LongInt;
Begin
  N := ParseUnary;
  If IsOp(OP_POW) Then
  Begin
    Ln := CurLn; Cl := CurCl;
    NextTok; SkipNL;
    N := MkCall(N, OpName(OP_POW), ParseUnaryMinus, Ln, Cl);
  End;
  ParsePow := N;
End;

Function ParseUnary : LongInt;
Var N, Ln, Cl, E : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  If IsOp(OP_NOT) Then
  Begin
    NextTok;
    N := NewNode(NK_NOT, Ln, Cl);
    Begin GTmp := ParseUnary; Nd^[N].A := GTmp End;
    ParseUnary := N;
    Exit;
  End;
  If IsOp(OP_TILDE) Then
  Begin
    NextTok;
    ParseUnary := MkCall(ParseUnary, NameId('~'), 0, Ln, Cl);
    Exit;
  End;
  If IsOp(OP_PLUS) Then
  Begin
    NextTok;
    E := ParseUnary;
    If Nd^[E].K In [NK_INT, NK_FLOAT] Then ParseUnary := E
    Else ParseUnary := MkCall(E, NameId('+@'), 0, Ln, Cl);
    Exit;
  End;
  If IsOp(OP_AMP) Then
  Begin
    ErrUnexpected; NextTok;
  End;
  ParseUnary := ParsePostfix;
End;

Function ParseUnaryMinus : LongInt;
Var N, Ln, Cl, E : LongInt;
Begin
  Ln := CurLn; Cl := CurCl;
  If IsOp(OP_MINUS) Then
  Begin
    NextTok;
    If (TK In [TK_INT, TK_FLOAT, TK_BIGINT]) And (TokSp^[TP] = 0) Then
    Begin
      If IsOpAt(TP + 1, OP_POW) Then
      Begin
        { -2 ** 2 vaut -(2 ** 2) }
        E := ParsePrimary;
        NextTok; SkipNL;
        E := MkCall(E, OpName(OP_POW), ParseUnaryMinus, Ln, Cl);
        ParseUnaryMinus := MkCall(E, NameId('-@'), 0, Ln, Cl);
        Exit;
      End;
      { litteral negatif : (-2).abs }
      Case TK Of
        TK_INT : TokV^[TP] := -TokV^[TP];
        TK_FLOAT : Begin GTmp := SLitOf('-' + SLitStr(TokV^[TP])); TokV^[TP] := GTmp End;
        TK_BIGINT : TokX^[TP] := TokX^[TP] Or $100;
      End;
      ParseUnaryMinus := ParsePow;
      Exit;
    End;
    N := ParseUnaryMinus;
    ParseUnaryMinus := MkCall(N, NameId('-@'), 0, Ln, Cl);
    Exit;
  End;
  ParseUnaryMinus := ParsePow;
End;

{ niveaux des operateurs binaires (du plus faible au plus fort) }
Function BinLevel(Op : LongInt) : LongInt;
Begin
  Case Op Of
    OP_OROR : BinLevel := 1;
    OP_ANDAND : BinLevel := 2;
    OP_CMP, OP_EQ, OP_EQQ, OP_NE, OP_MATCH, OP_NMATCH : BinLevel := 4;
    OP_LT, OP_LE, OP_GT, OP_GE : BinLevel := 5;
    OP_PIPE, OP_CARET : BinLevel := 6;
    OP_AMP : BinLevel := 7;
    OP_SHL, OP_SHR : BinLevel := 8;
    OP_PLUS, OP_MINUS : BinLevel := 9;
    OP_STAR, OP_SLASH, OP_PERCENT : BinLevel := 10;
  Else BinLevel := 0;
  End;
End;

Function ParseBinary(MinLev : LongInt) : LongInt;
Var L, R, Op, Lev, Ln, Cl, N : LongInt;
Begin
  If MinLev > 10 Then Begin ParseBinary := ParseUnaryMinus; Exit; End;
  L := ParseBinary(MinLev + 1);
  While (TK = TK_OP) Do
  Begin
    Op := TV;
    Lev := BinLevel(Op);
    If Lev <> MinLev Then Break;
    If (Op = OP_PIPE) And (NoPipe > 0) Then Break;
    { "foo *args", "foo -1" sont des arguments de commande (deja traites) }
    Ln := CurLn; Cl := CurCl;
    NextTok; SkipNL;
    R := ParseBinary(MinLev + 1);
    Case Op Of
      OP_OROR : Begin N := NewNode(NK_OR, Ln, Cl); Nd^[N].A := L; Nd^[N].B := R; L := N; End;
      OP_ANDAND : Begin N := NewNode(NK_AND, Ln, Cl); Nd^[N].A := L; Nd^[N].B := R; L := N; End;
      OP_NE :
        Begin
          N := MkCall(L, OpName(OP_NE), R, Ln, Cl);
          L := N;
        End;
      OP_NMATCH :
        Begin
          N := NewNode(NK_NOT, Ln, Cl);
          Begin GTmp := MkCall(L, OpName(OP_MATCH), R, Ln, Cl); Nd^[N].A := GTmp End;
          L := N;
        End;
    Else
      L := MkCall(L, OpName(Op), R, Ln, Cl);
    End;
  End;
  ParseBinary := L;
End;

Function ParseRange : LongInt;
Var L, N : LongInt;
Begin
  L := ParseBinary(1);
  If IsOp(OP_DOT2) Or IsOp(OP_DOT3) Then
  Begin
    N := NodeAt(NK_RANGE);
    If IsOp(OP_DOT3) Then Nd^[N].C := 1;
    NextTok;
    Nd^[N].A := L;
    If (TK = TK_NL) Or IsOp(OP_RPAREN) Or IsOp(OP_RBRACK) Or IsKw(KW_THEN) Or IsOp(OP_COMMA) Or (TK = TK_EOF) Then Nd^[N].B := 0
    Else Begin GTmp := ParseBinary(1); Nd^[N].B := GTmp End;
    L := N;
  End;
  ParseRange := L;
End;

Function ParseTernary : LongInt;
Var C, N, V : LongInt;
Begin
  C := ParseRange;
  If IsOp(OP_QUESTION) Then
  Begin
    N := NodeAt(NK_IF);
    NextTok; SkipNL;
    Nd^[N].A := C;
    If TK = TK_LABEL Then
    Begin
      { a ? b: c }
      V := FindVar(TV, True);
      If V > 0 Then Begin Begin GTmp := NodeAt(NK_LVAR); Nd^[N].B := GTmp End; Nd^[Nd^[N].B].A := V; End
      Else Begin Begin GTmp := MkCall(0, TV, 0, CurLn, CurCl); Nd^[N].B := GTmp End; Nd^[Nd^[N].B].E := CF_VCALL Or CF_FCALL; End;
      NextTok;
    End
    Else
    Begin
      { une branche peut affecter : a ? b = 1 : c }
      Begin GTmp := ParseArg; Nd^[N].B := GTmp End;
      SkipNL;
      ExpectOp(OP_COLON);
    End;
    SkipNL;
    { a ? b : c += 1 se lit a ? b : (c += 1), comme en Ruby }
    Begin GTmp := ParseArg; Nd^[N].C := GTmp End;
    C := N;
  End;
  ParseTernary := C;
End;

{ cible d'affectation a partir d'une expression deja lue }
Function MakeTarget(E : LongInt) : LongInt;
Var V : LongInt;
Begin
  MakeTarget := E;
  Case Nd^[E].K Of
    NK_LVAR, NK_IVAR, NK_GVAR, NK_CVAR, NK_CONST : ;
    NK_CALL :
      Begin
        If (Nd^[E].A = 0) And (Nd^[E].E And CF_VCALL <> 0) Then
        Begin
          { nouvelle variable locale }
          V := FindVar(Nd^[E].B, True);
          If V < 0 Then V := DeclareVar(Nd^[E].B);
          Nd^[E].K := NK_LVAR;
          Nd^[E].A := V;
        End
        Else If (Nd^[E].A <> 0) And ((Nd^[E].C = 0) Or (NameOf(Nd^[E].B) = '[]')) And (Nd^[E].D = 0) Then
        Else Err('cible d''affectation incorrecte');
      End;
    NK_SPLAT : ;
  Else
    Err('cible d''affectation incorrecte');
  End;
End;

{ cible simple (for, affectation multiple) }
Function ParseLhsTarget : LongInt;
Var E, N : LongInt;
Begin
  If IsOp(OP_STAR) Then
  Begin
    N := NodeAt(NK_SPLAT); NextTok;
    If TK = TK_IDENT Then Begin GTmp := MakeTarget(ParsePostfix); Nd^[N].A := GTmp End;
    ParseLhsTarget := N;
    Exit;
  End;
  If IsOp(OP_LPAREN) Then
  Begin
    { (a, b) imbrique }
    N := NodeAt(NK_MASGN);
    NextTok;
    E := 0;
    Nd^[N].C := -1;
    While Not IsOp(OP_RPAREN) And (TK <> TK_EOF) Do
    Begin
      GTmp := ParseLhsTarget; ListAdd(Nd^[N].A, E, GTmp);
      If IsOp(OP_COMMA) Then NextTok Else Break;
    End;
    ExpectOp(OP_RPAREN);
    ParseLhsTarget := N;
    Exit;
  End;
  Inc(NoCmd);
  E := ParsePostfix;
  Dec(NoCmd);
  ParseLhsTarget := MakeTarget(E);
End;

{ y a-t-il  a, b = ...  a partir du jeton courant ? }
Function LooksMasgn : Boolean;
Var P, Depth : LongInt; Comma : Boolean;
Begin
  LooksMasgn := False;
  P := TP; Depth := 0; Comma := False;
  If IsOp(OP_STAR) Then Comma := True;
  While True Do
  Begin
    Case TokK^[P] Of
      TK_EOF, TK_NL : Exit;
      TK_KW : If (Depth = 0) And (TokV^[P] In [KW_DO, KW_IF, KW_UNLESS, KW_WHILE, KW_UNTIL, KW_AND, KW_OR, KW_THEN, KW_END]) Then Exit;
      TK_LABEL, TK_DSTR_BEG, TK_INTERP_BEG : If Depth = 0 Then Exit;
      TK_OP :
        Case TokV^[P] Of
          OP_LPAREN, OP_LBRACK, OP_LBRACE : Inc(Depth);
          OP_RPAREN, OP_RBRACK, OP_RBRACE : Begin Dec(Depth); If Depth < 0 Then Exit; End;
          OP_COMMA : If Depth = 0 Then Comma := True;
          OP_ASSIGN : If Depth = 0 Then Begin LooksMasgn := Comma; Exit; End;
          OP_OPASGN, OP_ASSOC, OP_EQ, OP_QUESTION : If Depth = 0 Then Exit;
        End;
    End;
    Inc(P);
  End;
End;

Function ParseMasgn : LongInt;
Var N, Head, Tail, T, Idx, Splat, V, VTail, Args, Blk : LongInt;
Begin
  N := NodeAt(NK_MASGN);
  Head := 0; Tail := 0; Idx := 0; Splat := -1;
  While Not IsOp(OP_ASSIGN) And (TK <> TK_EOF) Do
  Begin
    T := ParseLhsTarget;
    If Nd^[T].K = NK_SPLAT Then Splat := Idx;
    ListAdd(Head, Tail, T);
    Inc(Idx);
    If IsOp(OP_COMMA) Then NextTok Else Break;
  End;
  ExpectOp(OP_ASSIGN);
  SkipNL;
  Nd^[N].A := Head; Nd^[N].C := Splat;
  { valeur : une expression, ou plusieurs (tableau) }
  Blk := 0;
  If IsOp(OP_STAR) Then
  Begin
    ParseCmdArgs(Args, Blk);
    V := NewNode(NK_ARRAY, Nd^[N].Ln, Nd^[N].Cl);
    Nd^[V].A := Args;
  End
  Else
  Begin
    V := ParseArg;
    If IsOp(OP_COMMA) Then
    Begin
      Args := V; VTail := V;
      While IsOp(OP_COMMA) Do
      Begin
        NextTok; SkipNL;
        If IsOp(OP_STAR) Then Begin T := NodeAt(NK_SPLAT); NextTok; Begin GTmp := ParseArg; Nd^[T].A := GTmp End; End
        Else T := ParseArg;
        ListAdd(Args, VTail, T);
      End;
      V := NewNode(NK_ARRAY, Nd^[N].Ln, Nd^[N].Cl);
      Nd^[V].A := Args;
    End;
  End;
  Nd^[N].B := V;
  ParseMasgn := N;
End;

{ argument : affectation, ternaire... (sans and/or/not ni modificateurs) }
Function ParseArg : LongInt;
Var L, N, Op, R, Args, Blk, T : LongInt;
Begin
  L := ParseTernary;
  If IsOp(OP_ASSIGN) Then
  Begin
    N := NodeAt(NK_ASGN);
    NextTok; SkipNL;
    Begin GTmp := MakeTarget(L); Nd^[N].A := GTmp End;
    If IsOp(OP_STAR) Then
    Begin
      Blk := 0;
      ParseCmdArgs(Args, Blk);
      R := NewNode(NK_ARRAY, Nd^[N].Ln, Nd^[N].Cl);
      Nd^[R].A := Args;
    End
    Else R := ParseArg;
    { x = foo rescue valeur }
    If IsKw(KW_RESCUE) Then
    Begin
      T := NodeAt(NK_BEGIN);
      NextTok;
      Nd^[T].A := R;
      Begin GTmp := NodeAt(NK_RESCUE); Nd^[T].B := GTmp End;
      Begin GTmp := ParseTernary; Nd^[Nd^[T].B].C := GTmp End;
      R := T;
    End;
    Nd^[N].B := R;
    ParseArg := N;
    Exit;
  End;
  If IsOp(OP_OPASGN) Then
  Begin
    N := NodeAt(NK_OPASGN);
    Op := TokX^[TP];
    NextTok; SkipNL;
    Begin GTmp := MakeTarget(L); Nd^[N].A := GTmp End;
    Nd^[N].B := Op;
    Begin GTmp := ParseArg; Nd^[N].C := GTmp End;
    ParseArg := N;
    Exit;
  End;
  ParseArg := L;
End;

{ expression d'instruction : a = 1, 2 ; affectation multiple ; commande }
Function ParseExpr : LongInt;
Var E, N, Args, T, VTail : LongInt;
Begin
  If LooksMasgn Then Begin ParseExpr := ParseMasgn; Exit; End;
  E := ParseArg;
  { a = 1, 2 }
  If (Nd^[E].K = NK_ASGN) And IsOp(OP_COMMA) And (NoCmd = 0) And (NoDo = 0) Then
  Begin
    Args := Nd^[E].B; VTail := Args;
    While IsOp(OP_COMMA) Do
    Begin
      NextTok; SkipNL;
      If IsOp(OP_STAR) Then Begin T := NodeAt(NK_SPLAT); NextTok; Begin GTmp := ParseArg; Nd^[T].A := GTmp End; End
      Else T := ParseArg;
      ListAdd(Args, VTail, T);
    End;
    N := NewNode(NK_ARRAY, Nd^[E].Ln, Nd^[E].Cl);
    Nd^[N].A := Args;
    Nd^[E].B := N;
  End;
  ParseExpr := E;
End;

Function ParseNotExpr : LongInt;
Var N : LongInt;
Begin
  If IsKw(KW_NOT) Then
  Begin
    N := NodeAt(NK_NOT);
    NextTok;
    Begin GTmp := ParseNotExpr; Nd^[N].A := GTmp End;
    ParseNotExpr := N;
    Exit;
  End;
  ParseNotExpr := ParseExpr;
End;

Function ParseExprStmt : LongInt;
Var L, N : LongInt;
Begin
  L := ParseNotExpr;
  While IsKw(KW_AND) Or IsKw(KW_OR) Do
  Begin
    If IsKw(KW_AND) Then N := NodeAt(NK_AND) Else N := NodeAt(NK_OR);
    NextTok; SkipNL;
    Nd^[N].A := L;
    Begin GTmp := ParseNotExpr; Nd^[N].B := GTmp End;
    L := N;
  End;
  ParseExprStmt := L;
End;

Function ParseStmt : LongInt;
Var E, N, R : LongInt;
Begin
  E := ParseExprStmt;
  While TK = TK_KW Do
  Begin
    Case TV Of
      KW_IF, KW_UNLESS :
        Begin
          N := NodeAt(NK_IF);
          If TV = KW_IF Then Begin NextTok; Begin GTmp := ParseExprStmt; Nd^[N].A := GTmp End; Nd^[N].B := E; End
          Else Begin NextTok; Begin GTmp := ParseExprStmt; Nd^[N].A := GTmp End; Nd^[N].C := E; End;
          E := N;
        End;
      KW_WHILE, KW_UNTIL :
        Begin
          N := NodeAt(NK_WHILE);
          If TV = KW_UNTIL Then Nd^[N].D := 1;
          NextTok;
          Begin GTmp := ParseExprStmt; Nd^[N].A := GTmp End;
          Nd^[N].B := E;
          If Nd^[E].K = NK_BEGIN Then Nd^[N].C := 1;   { begin ... end while : au moins une fois }
          E := N;
        End;
      KW_RESCUE :
        Begin
          N := NodeAt(NK_BEGIN);
          NextTok;
          Nd^[N].A := E;
          R := NodeAt(NK_RESCUE);
          Begin GTmp := ParseExprStmt; Nd^[R].C := GTmp End;
          Nd^[N].B := R;
          E := N;
        End;
    Else
      Break;
    End;
  End;
  ParseStmt := E;
End;

{ suite d instructions jusqu a un mot de fin (end, else...) ou accolade }
Function ParseStmts(EndBrace : Boolean) : LongInt;
Var Head, Tail, S : LongInt;
Begin
  Head := 0; Tail := 0;
  While True Do
  Begin
    SkipTerms;
    Case TK Of
      TK_EOF, TK_INTERP_END : Break;
      TK_KW : If TV In [KW_END, KW_ELSE, KW_ELSIF, KW_WHEN, KW_RESCUE, KW_ENSURE, KW_IN, KW_THEN] Then Break;
      TK_OP : If TV In [OP_RBRACE, OP_RPAREN, OP_RBRACK] Then Break;
    End;
    S := ParseStmt;
    ListAdd(Head, Tail, S);
    If (TK <> TK_NL) And (TK <> TK_EOF) And (TK <> TK_INTERP_END) And
       Not ((TK = TK_KW) And (TV In [KW_END, KW_ELSE, KW_ELSIF, KW_WHEN, KW_RESCUE, KW_ENSURE, KW_THEN])) And
       Not ((TK = TK_OP) And (TV In [OP_RBRACE, OP_RPAREN])) Then
    Begin
      ErrUnexpected;
      { reprise : jusqu'a la fin de ligne }
      While (TK <> TK_NL) And (TK <> TK_EOF) Do NextTok;
    End;
  End;
  If EndBrace Then ;
  ParseStmts := Head;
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

Const
  IROpt : Boolean = True;

{ instructions sans effet hors de leur execution (supprimables) }
Function IRPlain(Op : LongInt) : Boolean;
Begin
  IRPlain := Op In [IR_NOP, IR_LINE, IR_JMP, IR_JT, IR_JF, IR_JCMP, IR_PUSHI, IR_PUSHDATA,
    IR_PUSHBSS, IR_PUSHFN, IR_LDLOC, IR_STLOC, IR_LDLOCA, IR_LDIND, IR_STIND, IR_LDBSS,
    IR_STBSS, IR_ADDI, IR_DUP, IR_POP, IR_SWAP, IR_BIN, IR_UN, IR_CMP, IR_CONV, IR_CALL,
    IR_CALLP, IR_CALLIMP, IR_INTR];
End;

Procedure Emit(Op, A, B, C : LongInt);
Var P : LongInt;
Begin
  If NoEmit > 0 Then Exit;
  { petites optimisations a la volee }
  If (IRCnt > 0) And IROpt Then
  Begin
    P := IR^[IRCnt - 1].Op;
    { code inaccessible apres un saut }
    If (P = IR_JMP) And (Op <> IR_LABEL) And IRPlain(Op) Then Exit;
    { saut vers l'etiquette qui suit }
    If (Op = IR_LABEL) And (P = IR_JMP) And (IR^[IRCnt - 1].A = A) Then Dec(IRCnt);
    { valeur empilee puis aussitot jetee }
    If (Op = IR_POP) And (A = 4) And (IRCnt > 0) And
       (IR^[IRCnt - 1].Op In [IR_PUSHI, IR_LDLOC, IR_DUP, IR_LDBSS, IR_LDLOCA]) And
       ((IR^[IRCnt - 1].Op <> IR_LDLOC) Or (IR^[IRCnt - 1].B = M_I4)) And
       ((IR^[IRCnt - 1].Op <> IR_LDBSS) Or (IR^[IRCnt - 1].B = M_I4)) Then
    Begin
      Dec(IRCnt);
      Exit;
    End;
  End;
  If IRCnt >= IRCap Then Grow(Pointer(IR), IRCap, IRCnt + 1, SizeOf(TIR));
  IR^[IRCnt].Op := Op; IR^[IRCnt].A := A; IR^[IRCnt].B := B; IR^[IRCnt].C := C;
  IR^[IRCnt].D := 0;
  Inc(IRCnt);
End;

Procedure Emit4(Op, A, B, C, D : LongInt);
Var N : LongInt;
Begin
  If NoEmit > 0 Then Exit;
  N := IRCnt;
  Emit(Op, A, B, C);
  If IRCnt > N Then IR^[IRCnt - 1].D := D;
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

{ fonction de la bibliotheque appelee par le generateur (partie 7) }
Function RtLibFn(Const Nm : String) : LongInt; Forward;

{ ==================================================================== }
{ Partie 5 - Bibliotheque integree (Ruby brut et prelude)              }
{ ==================================================================== }
{ Les lignes RTLIB_LINES sont la bibliotheque brute (voir partie 7),   }
{ PRELUDE_LINES le prelude en Ruby ordinaire. Elles sont analysees a   }
{ chaque compilation ; seules les fonctions utilisees sont compilees.  }

Const
  RTLIB_COUNT = 903;
  RTLIB_LINES : Array[1..RTLIB_COUNT] Of String[255] = (
    '# ===================================================================='#10'# Bibliotheque d''execution de RUBYC, ecrite en Ruby "brut" : toutes les'#10'# valeurs sont des mots de 32 bits de la machine (entiers bruts ou'#10'# adresses), les appels sont directs, pe',
    'ek/poke lisent et ecrivent la'#10'# memoire. Les VALUE de Ruby y sont manipulees explicitement :'#10'#   entier (n << 1) | 1, nil 0, true 2, false 4, symbole (id << 2) | 2,'#10'#   objet : adresse [classe][type]...'#10'# Directives : #!m Classe methode fonction [s] ',
    '(methode de la'#10'# bibliotheque, s = methode de classe), #!x nom DLL fonction (fonction'#10'# d''une DLL), #!c NOM valeur (constante), #IF/#ELSIF/#ELSE/#END (cible).'#10'# Une methode de la bibliotheque recoit (slf, argc, argv, bloc).'#10'# ========================',
    '============================================'#10#10#10'# methodes Ruby appelees par la bibliotheque brute (toujours conservees)'#10'#!u % * + - -@ / << <=> == === [] []= < <= > >= ** coerce dig eql? floor hash'#10'#!u __big_int __big_to_s __count __each_generic __fi',
    'rst_n __int_round'#10'#!u __rand_range __re_aref __re_aset __re_index __re_split __re_start_with'#10'#!u __round_digits __to_h_blk included inherited initialize initialize_copy'#10'#!u inspect message method_missing new respond_to_missing? to_a to_ary'#10'#!u to_enu',
    'm to_f to_i to_int to_proc to_s update each_char map reject select'#10#10'#!c T_OBJECT 1'#10'#!c T_CLASS 2'#10'#!c T_FLOAT 3'#10'#!c T_STRING 4'#10'#!c T_ARRAY 5'#10'#!c T_HASH 6'#10'#!c T_RANGE 7'#10'#!c T_PROC 8'#10'#!c T_BIGNUM 9'#10'#!c T_MODULE 10'#10'#!c T_SIGNAL 11'#10'#!c T_METHOD 12'#10'#!c T_F',
    'IXNUM 20'#10'#!c T_NIL 21'#10'#!c T_TRUE 22'#10'#!c T_FALSE 23'#10'#!c T_SYMBOL 24'#10'#!c QNIL 0'#10'#!c QTRUE 2'#10'#!c QFALSE 4'#10'#!c QUNDEF 6'#10'#!c FIXMAX 1073741823'#10'#!c FIXMIN -1073741824'#10#10'#IF OS2'#10'#!x DosWrite DOSCALLS DosWrite'#10'#!x DosRead DOSCALLS DosRead'#10'#!x DosExit DOSCALLS',
    ' DosExit'#10'#!x DosAllocMem DOSCALLS DosAllocMem'#10'#!x DosQuerySysInfo DOSCALLS DosQuerySysInfo'#10'#!x DosSleep DOSCALLS DosSleep'#10'#!x DosOpen DOSCALLS DosOpen'#10'#!x DosClose DOSCALLS DosClose'#10'#!x DosGetDateTime DOSCALLS DosGetDateTime'#10'#END'#10'#IF WIN32'#10'#!x GetStd',
    'Handle KERNEL32 GetStdHandle'#10'#!x WriteFile KERNEL32 WriteFile'#10'#!x ReadFile KERNEL32 ReadFile'#10'#!x ExitProcess KERNEL32 ExitProcess'#10'#!x GetProcessHeap KERNEL32 GetProcessHeap'#10'#!x HeapAlloc KERNEL32 HeapAlloc'#10'#!x GetTickCount KERNEL32 GetTickCount'#10'#!x S',
    'leep KERNEL32 Sleep'#10'#!x GetCommandLineA KERNEL32 GetCommandLineA'#10'#!x CreateFileA KERNEL32 CreateFileA'#10'#!x CloseHandle KERNEL32 CloseHandle'#10'#!x GetLocalTime KERNEL32 GetLocalTime'#10'#END'#10#10'# ---------------- systeme ----------------'#10#10'def os_write(fd, p, n',
    ')'#10'#IF LINUX'#10'  return syscall(4, fd, p, n)'#10'#ELSIF OS2'#10'  w = locals(1)'#10'  DosWrite(fd, p, n, w)'#10'  return peek(w)'#10'#ELSIF WIN32'#10'  w = locals(1)'#10'  h = fd'#10'  h = $__hout if fd == 1'#10'  h = $__herr if fd == 2'#10'  WriteFile(h, p, n, w, 0)'#10'  return peek(w)'#10'#ELSE'#10'  ',
    'r = locals(5)'#10'  pokew(r, 16384)'#10'  pokew(r + 2, fd)'#10'  pokew(r + 4, n)'#10'  pokew(r + 6, p & 65535)'#10'  pokew(r + 8, 0)'#10'  pokew(r + 10, 0)'#10'  pokew(r + 12, p >> 16)'#10'  pokew(r + 14, p >> 16)'#10'  intr(33, r)'#10'  return peekw(r)'#10'#END'#10'end'#10#10'def os_read(fd, p, n)'#10'#IF ',
    'LINUX'#10'  return syscall(3, fd, p, n)'#10'#ELSIF OS2'#10'  w = locals(1)'#10'  if DosRead(fd, p, n, w) != 0'#10'    return -1'#10'  end'#10'  return peek(w)'#10'#ELSIF WIN32'#10'  w = locals(1)'#10'  h = fd'#10'  h = $__hin if fd == 0'#10'  if ReadFile(h, p, n, w, 0) == 0'#10'    return -1'#10'  end'#10'  r',
    'eturn peek(w)'#10'#ELSE'#10'  r = locals(5)'#10'  pokew(r, 16128)'#10'  pokew(r + 2, fd)'#10'  pokew(r + 4, n)'#10'  pokew(r + 6, p & 65535)'#10'  pokew(r + 8, 0)'#10'  pokew(r + 10, 0)'#10'  pokew(r + 12, p >> 16)'#10'  pokew(r + 14, p >> 16)'#10'  intr(33, r)'#10'  if peekw(r + 16) & 1 != 0'#10'    ',
    'return -1'#10'  end'#10'  return peekw(r)'#10'#END'#10'end'#10#10'def os_exit(code)'#10'#IF LINUX'#10'  syscall(1, code, 0, 0)'#10'#ELSIF OS2'#10'  DosExit(1, code)'#10'#ELSIF WIN32'#10'  ExitProcess(code)'#10'#ELSE'#10'  r = locals(5)'#10'  pokew(r, 19456 + (code & 255))'#10'  intr(33, r)'#10'#END'#10'  return 0'#10'end'#10#10,
    'def os_alloc(n)'#10'#IF LINUX'#10'  p = syscall(45, 0, 0, 0)'#10'  q = syscall(45, p + n, 0, 0)'#10'  if q < p + n'#10'    return 0'#10'  end'#10'  return p'#10'#ELSIF OS2'#10'  w = locals(1)'#10'  if DosAllocMem(w, n, 19) != 0'#10'    return 0'#10'  end'#10'  return peek(w)'#10'#ELSIF WIN32'#10'  return Heap',
    'Alloc(GetProcessHeap(), 8, n)'#10'#ELSE'#10'  return 0'#10'#END'#10'end'#10#10'def os_ticks'#10'#IF LINUX'#10'  t = locals(2)'#10'  syscall(78, t, 0, 0)'#10'  return peek(t) * 1000 + peek(t + 4) / 1000'#10'#ELSIF OS2'#10'  w = locals(1)'#10'  DosQuerySysInfo(14, 14, w, 4)'#10'  return peek(w)'#10'#ELSIF WIN',
    '32'#10'  return GetTickCount()'#10'#ELSE'#10'  return peek(4194412) * 55'#10'#END'#10'end'#10#10'def os_sleep(ms)'#10'#IF LINUX'#10'  t = locals(2)'#10'  poke(t, ms / 1000)'#10'  poke(t + 4, (ms % 1000) * 1000000)'#10'  syscall(162, t, 0, 0)'#10'#ELSIF OS2'#10'  DosSleep(ms)'#10'#ELSIF WIN32'#10'  Sleep(ms)'#10'#EL',
    'SE'#10'  t0 = os_ticks'#10'  while os_ticks - t0 < ms'#10'  end'#10'#END'#10'  return 0'#10'end'#10#10'# heure locale : [annee, mois, jour, heure, minute, seconde] dans t (6 mots)'#10'def os_localtime(t)'#10'#IF LINUX'#10'  s = locals(2)'#10'  syscall(78, s, 0, 0)'#10'  x = peek(s)'#10'  poke(t + 20, x ',
    '% 60)'#10'  x = x / 60'#10'  poke(t + 16, x % 60)'#10'  x = x / 60'#10'  poke(t + 12, x % 24)'#10'  z = x / 24 + 719468'#10'  era = z / 146097'#10'  doe = z - era * 146097'#10'  yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365'#10'  doy = doe - (365 * yoe + yoe / 4 - yoe / 1',
    '00)'#10'  mp = (5 * doy + 2) / 153'#10'  d = doy - (153 * mp + 2) / 5 + 1'#10'  if mp < 10'#10'    mo = mp + 3'#10'  else'#10'    mo = mp - 9'#10'  end'#10'  y = yoe + era * 400'#10'  y += 1 if mo <= 2'#10'  poke(t, y)'#10'  poke(t + 4, mo)'#10'  poke(t + 8, d)'#10'#ELSIF OS2'#10'  b = locals(4)'#10'  DosGetD',
    'ateTime(b)'#10'  poke(t + 12, peekb(b))'#10'  poke(t + 16, peekb(b + 1))'#10'  poke(t + 20, peekb(b + 2))'#10'  poke(t + 8, peekb(b + 4))'#10'  poke(t + 4, peekb(b + 5))'#10'  poke(t, peekw(b + 6))'#10'#ELSIF WIN32'#10'  b = locals(4)'#10'  GetLocalTime(b)'#10'  poke(t, peekw(b))'#10'  poke(t ',
    '+ 4, peekw(b + 2))'#10'  poke(t + 8, peekw(b + 6))'#10'  poke(t + 12, peekw(b + 8))'#10'  poke(t + 16, peekw(b + 10))'#10'  poke(t + 20, peekw(b + 12))'#10'#ELSE'#10'  r = locals(5)'#10'  pokew(r, 10752)'#10'  intr(33, r)'#10'  poke(t, peekw(r + 4))'#10'  poke(t + 4, peekw(r + 6) >> 8)'#10'  p',
    'oke(t + 8, peekw(r + 6) & 255)'#10'  pokew(r, 11264)'#10'  intr(33, r)'#10'  poke(t + 12, peekw(r + 4) >> 8)'#10'  poke(t + 16, peekw(r + 4) & 255)'#10'  poke(t + 20, peekw(r + 6) >> 8)'#10'#END'#10'  return 0'#10'end'#10#10'# fichier entier : rend une chaine Ruby ou nil'#10'def os_readfile(',
    'name)'#10'  z = rb_str_cz(name)'#10'#IF LINUX'#10'  fd = syscall(5, z, 0, 0)'#10'  return 0 if fd < 0'#10'#ELSIF OS2'#10'  w = locals(2)'#10'  if DosOpen(z, w, w + 4, 0, 0, 1, 64, 0) != 0'#10'    return 0'#10'  end'#10'  fd = peek(w)'#10'#ELSIF WIN32'#10'  fd = CreateFileA(z, -2147483648, 1, 0, 3,',
    ' 128, 0)'#10'  return 0 if fd == -1'#10'#ELSE'#10'  r = locals(5)'#10'  pokew(r, 15616)'#10'  pokew(r + 6, z & 65535)'#10'  pokew(r + 12, z >> 16)'#10'  pokew(r + 14, z >> 16)'#10'  intr(33, r)'#10'  return 0 if peekw(r + 16) & 1 != 0'#10'  fd = peekw(r)'#10'#END'#10'  s = rb_str_alloc($__cString,',
    ' 1000)'#10'  while 1'#10'    rb_str_need(s, peek(s + 12)) if peek(s + 12) - peek(s + 8) < 256'#10'    n = os_read(fd, peek(s + 16) + peek(s + 8), peek(s + 12) - peek(s + 8))'#10'    break if n <= 0'#10'    poke(s + 8, peek(s + 8) + n)'#10'  end'#10'  os_close(fd)'#10'  return s'#10'end',
    #10#10'def os_close(fd)'#10'#IF LINUX'#10'  syscall(6, fd, 0, 0)'#10'#ELSIF OS2'#10'  DosClose(fd)'#10'#ELSIF WIN32'#10'  CloseHandle(fd)'#10'#ELSE'#10'  r = locals(5)'#10'  pokew(r, 15872)'#10'  pokew(r + 2, fd)'#10'  intr(33, r)'#10'#END'#10'  return 0'#10'end'#10#10'# fichier ecrit (mode 1 creation, 2 ajout) ; re',
    'nd le descripteur ou -1'#10'def os_create(name, mode)'#10'  z = rb_str_cz(name)'#10'#IF LINUX'#10'  fl = 577'#10'  fl = 1089 if mode == 2'#10'  return syscall(5, z, fl, 420)'#10'#ELSIF OS2'#10'  w = locals(2)'#10'  fl = 18'#10'  fl = 17 if mode == 2'#10'  if DosOpen(z, w, w + 4, 0, 0, fl, 65, ',
    '0) != 0'#10'    return -1'#10'  end'#10'  fd = peek(w)'#10'  if mode == 2'#10'    s = locals(1)'#10'    DosSetFilePtr(fd, 0, 2, s)'#10'  end'#10'  return fd'#10'#ELSIF WIN32'#10'  disp = 2'#10'  disp = 4 if mode == 2'#10'  fd = CreateFileA(z, 1073741824, 1, 0, disp, 128, 0)'#10'  if mode == 2 and fd !',
    '= -1'#10'    SetFilePointer(fd, 0, 0, 2)'#10'  end'#10'  return fd'#10'#ELSE'#10'  r = locals(5)'#10'  if mode == 2'#10'    pokew(r, 15617)'#10'  else'#10'    pokew(r, 15360)'#10'  end'#10'  pokew(r + 4, 0)'#10'  pokew(r + 6, z & 65535)'#10'  pokew(r + 12, z >> 16)'#10'  pokew(r + 14, z >> 16)'#10'  intr(33, ',
    'r)'#10'  if peekw(r + 16) & 1 != 0'#10'    if mode != 2'#10'      return -1'#10'    end'#10'    pokew(r, 15360)'#10'    pokew(r + 4, 0)'#10'    pokew(r + 6, z & 65535)'#10'    pokew(r + 12, z >> 16)'#10'    pokew(r + 14, z >> 16)'#10'    intr(33, r)'#10'    return -1 if peekw(r + 16) & 1 != 0'#10,
    '    return peekw(r)'#10'  end'#10'  fd = peekw(r)'#10'  if mode == 2'#10'    pokew(r, 16898)'#10'    pokew(r + 2, fd)'#10'    pokew(r + 4, 0)'#10'    pokew(r + 6, 0)'#10'    intr(33, r)'#10'  end'#10'  return fd'#10'#END'#10'end'#10#10'#IF OS2'#10'#!x DosSetFilePtr DOSCALLS DosSetFilePtr'#10'#!x DosDelete DOSCA',
    'LLS DosDelete'#10'#!x DosQueryPathInfo DOSCALLS DosQueryPathInfo'#10'#END'#10'#IF WIN32'#10'#!x SetFilePointer KERNEL32 SetFilePointer'#10'#!x DeleteFileA KERNEL32 DeleteFileA'#10'#!x GetFileAttributesA KERNEL32 GetFileAttributesA'#10'#END'#10#10'def os_exists(name)'#10'  z = rb_str_cz(n',
    'ame)'#10'#IF LINUX'#10'  return 1 if syscall(33, z, 0, 0) == 0'#10'  return 0'#10'#ELSIF OS2'#10'  b = locals(8)'#10'  return 1 if DosQueryPathInfo(z, 1, b, 24) == 0'#10'  return 0'#10'#ELSIF WIN32'#10'  return 0 if GetFileAttributesA(z) == -1'#10'  return 1'#10'#ELSE'#10'  r = locals(5)'#10'  pokew(r',
    ', 17152)'#10'  pokew(r + 6, z & 65535)'#10'  pokew(r + 12, z >> 16)'#10'  pokew(r + 14, z >> 16)'#10'  intr(33, r)'#10'  return 0 if peekw(r + 16) & 1 != 0'#10'  return 1'#10'#END'#10'end'#10#10'def os_delete(name)'#10'  z = rb_str_cz(name)'#10'#IF LINUX'#10'  return syscall(10, z, 0, 0)'#10'#ELSIF OS2'#10,
    '  return DosDelete(z)'#10'#ELSIF WIN32'#10'  DeleteFileA(z)'#10'#ELSE'#10'  r = locals(5)'#10'  pokew(r, 16640)'#10'  pokew(r + 6, z & 65535)'#10'  pokew(r + 12, z >> 16)'#10'  pokew(r + 14, z >> 16)'#10'  intr(33, r)'#10'#END'#10'  return 0'#10'end'#10#10'# ---------------- tas ----------------'#10#10'def Mo',
    'reHeap(size)'#10'#IF DOS'#10'  rt_fatal("failed to allocate memory (NoMemoryError)")'#10'#ELSE'#10'  n = size + 64'#10'  n = 4194304 if n < 4194304'#10'  p = os_alloc(n)'#10'  rt_fatal("failed to allocate memory (NoMemoryError)") if p == 0'#10'  memset(p, 0, n)'#10'  setheap(p, p + n -',
    ' 16)'#10'#END'#10'  return 0'#10'end'#10#10'def rt_fatal(msg)'#10'  rb_flush'#10'  rt_errs("[BUG] ")'#10'  rt_errs(msg)'#10'  rt_errs("\n")'#10'  os_exit(1)'#10'  return 0'#10'end'#10#10'def StackOverflow'#10'  rb_raise($__cSystemStackError, "stack level too deep")'#10'  return 0'#10'end'#10'def ThrowOverflow'#10'  rb_ra',
    'ise($__cRangeError, "integer overflow")'#10'  return 0'#10'end'#10'def ThrowDivZero'#10'  rb_raise($__cZeroDivisionError, "divided by 0")'#10'  return 0'#10'end'#10'def ThrowNull'#10'  rb_raise($__cNoMethodError, "undefined method for nil")'#10'  return 0'#10'end'#10'def ThrowCast'#10'  rb_raise($',
    '__cTypeError, "conversion impossible")'#10'  return 0'#10'end'#10'def ThrowTooBig'#10'  rb_raise($__cNoMemoryError, "failed to allocate memory")'#10'  return 0'#10'end'#10#10'# ---------------- sortie ----------------'#10#10'def rt_zlen(p)'#10'  n = 0'#10'  while peekb(p + n) != 0'#10'    n += 1'#10' ',
    ' end'#10'  return n'#10'end'#10#10'# console (OS/2, Windows, MS-DOS) : LF -> CR LF (les chaines litterales'#10'# sont deja en page de code 850, converties par le compilateur)'#10'def rt_write_con(fd, p, n)'#10'#IF LINUX'#10'  os_write(fd, p, n)'#10'#ELSE'#10'  b = locals(66)'#10'  k = 0'#10'  i ',
    '= 0'#10'  while i < n'#10'    c = peekb(p + i)'#10'    if c == 10'#10'      pokeb(b + k, 13)'#10'      k += 1'#10'    end'#10'    pokeb(b + k, c)'#10'    k += 1'#10'    i += 1'#10'    if k >= 250'#10'      os_write(fd, b, k)'#10'      k = 0'#10'    end'#10'  end'#10'  os_write(fd, b, k) if k > 0'#10'#END'#10'  return',
    ' n'#10'end'#10#10'# $__ofd / $__efd : descripteur de la sortie standard et de la sortie'#10'# d''erreur apres IO#reopen (0 : la console, 1 et 2)'#10'def rt_ofd'#10'  return 1 if $__ofd == 0'#10'  return $__ofd'#10'end'#10#10'def rb_flush'#10'  if $__olen > 0'#10'    rt_write_con(rt_ofd, $__obuf',
    ', $__olen)'#10'    $__olen = 0'#10'  end'#10'  return 0'#10'end'#10#10'def rb_out(p, n)'#10'  if $__olen + n > 4096'#10'    rb_flush'#10'    if $__olen + n > 4096'#10'      rt_write_con(rt_ofd, $__obuf, $__olen)'#10'      $__olen = 0'#10'      rt_write_con(rt_ofd, p, n)'#10'      return 0'#10'    end'#10'  ',
    'end'#10'  memmove($__obuf + $__olen, p, n)'#10'  $__olen += n'#10'  return 0'#10'end'#10#10'def rt_outs(p)'#10'  rb_out(p, rt_zlen(p))'#10'  return 0'#10'end'#10#10'def rt_efd'#10'  return 2 if $__efd == 0'#10'  return $__efd'#10'end'#10#10'def rt_errs(p)'#10'  rt_write_con(rt_efd, p, rt_zlen(p))'#10'  return 0'#10'end',
    #10#10'def rb_out_str(s)'#10'  rb_out(peek(s + 16), peek(s + 8))'#10'  return 0'#10'end'#10#10'def rb_err_str(s)'#10'  rb_flush'#10'  rt_write_con(rt_efd, peek(s + 16), peek(s + 8))'#10'  return 0'#10'end'#10#10'# ---------------- objets ----------------'#10#10'def rb_newobj(klass, type, size)'#10'  o = ',
    'alloc(size)'#10'  poke(o, klass)'#10'  poke(o + 4, type)'#10'  return o'#10'end'#10#10'def rb_type(v)'#10'  return T_FIXNUM if v & 1 != 0'#10'  if v & 3 != 0'#10'    return T_TRUE if v == 2'#10'    return 25 if v == 6'#10'    return T_SYMBOL'#10'  end'#10'  return T_NIL if v == 0'#10'  return T_FALSE if',
    ' v == 4'#10'  return peekb(v + 4)'#10'end'#10#10'def rb_is_obj(v)'#10'  return 0 if v & 3 != 0'#10'  return 0 if v == 0 or v == 4'#10'  return 1'#10'end'#10#10'def rb_class_of(v)'#10'  return $__cInteger if v & 1 != 0'#10'  if v & 3 != 0'#10'    return $__cTrueClass if v == 2'#10'    return $__cSymbol',
    #10'  end'#10'  return $__cNilClass if v == 0'#10'  return $__cFalseClass if v == 4'#10'  return peek(v)'#10'end'#10#10'def rb_is_class(v)'#10'  return 0 if rb_is_obj(v) == 0'#10'  t = peekb(v + 4)'#10'  return 1 if t == T_CLASS or t == T_MODULE'#10'  return 0'#10'end'#10#10'def rb_fix(n)'#10'  return n ',
    '* 2 + 1'#10'end'#10#10'def rb_int_from_raw(n)'#10'  if n >= FIXMIN and n <= FIXMAX'#10'    return n * 2 + 1'#10'  end'#10'  return big_from_raw(n)'#10'end'#10#10'def rb_bool(c)'#10'  return QTRUE if c != 0'#10'  return QFALSE'#10'end'#10#10'def rb_test(v)'#10'  return 0 if v == 0 or v == 4'#10'  return 1'#10'end'#10#10'#',
    ' ---------------- chaines ----------------'#10#10'# l''objet et son tampon sont dans le meme bloc (moins de memoire, surtout'#10'# sous MS-DOS ou chaque bloc est arrondi a 16 octets) ; le tampon est'#10'# realloue a part s''il grandit (rb_str_need)'#10'def rb_str_alloc(',
    'klass, cap)'#10'  cap = 11 if cap < 11'#10'#IF DOS'#10'  t = (cap + 36) & -16'#10'#ELSE'#10'  t = (cap + 28) & -8'#10'#END'#10'  s = alloc(t)'#10'  poke(s, klass)'#10'  poke(s + 4, T_STRING)'#10'  poke(s + 12, t - 21)'#10'  poke(s + 16, s + 20)'#10'  return s'#10'end'#10#10'def rb_str_lit(p, n)'#10'  s = rb_str',
    '_alloc($__cString, n)'#10'  memmove(peek(s + 16), p, n) if n > 0'#10'  poke(s + 8, n)'#10'  return s'#10'end'#10#10'def rb_str_cstr(p)'#10'  return rb_str_lit(p, rt_zlen(p))'#10'end'#10#10'def rb_str_need(s, extra)'#10'  len = peek(s + 8)'#10'  cap = peek(s + 12)'#10'  if len + extra > cap'#10'    nc ',
    '= cap * 2'#10'    nc = len + extra if nc < len + extra'#10'    np = alloc(nc + 1)'#10'    memmove(np, peek(s + 16), len) if len > 0'#10'    poke(s + 16, np)'#10'    poke(s + 12, nc)'#10'  end'#10'  return 0'#10'end'#10#10'def rb_str_cat(s, p, n)'#10'  if n > 0'#10'    rb_str_need(s, n)'#10'    memmo',
    've(peek(s + 16) + peek(s + 8), p, n)'#10'    poke(s + 8, peek(s + 8) + n)'#10'  end'#10'  return s'#10'end'#10#10'def rb_str_cat_lit(s, p, n)'#10'  return rb_str_cat(s, p, n)'#10'end'#10#10'def rb_str_cats(s, p)'#10'  return rb_str_cat(s, p, rt_zlen(p))'#10'end'#10#10'def rb_str_cat_str(s, t)'#10'  retu',
    'rn rb_str_cat(s, peek(t + 16), peek(t + 8))'#10'end'#10#10'def rb_str_catc(s, c)'#10'  rb_str_need(s, 1)'#10'  pokeb(peek(s + 16) + peek(s + 8), c)'#10'  poke(s + 8, peek(s + 8) + 1)'#10'  return s'#10'end'#10#10'def rb_str_dup(s)'#10'  return rb_str_lit(peek(s + 16), peek(s + 8))'#10'end'#10#10'# c',
    'opie terminee par zero (noms de fichiers)'#10'def rb_str_cz(s)'#10'  n = peek(s + 8)'#10'  z = alloc(n + 1)'#10'  memmove(z, peek(s + 16), n)'#10'  return z'#10'end'#10#10'def rb_obj_as_string(v)'#10'  t = rb_type(v)'#10'  return v if t == T_STRING'#10'  return rb_fix_to_s(v >> 1, 10) if t =',
    '= T_FIXNUM'#10'  return rb_str_cstr(rb_sym_cstr(v)) if t == T_SYMBOL'#10'  return rb_str_lit("", 0) if t == T_NIL'#10'  r = rb_send(v, :to_s, 0, 0, 0)'#10'  return r if rb_type(r) == T_STRING'#10'  return rb_any_to_s(v)'#10'end'#10#10'def rb_str_append_obj(s, v)'#10'  if rb_type(v) =',
    '= T_STRING'#10'    rb_str_cat_str(s, v)'#10'  else'#10'    rb_str_cat_str(s, rb_obj_as_string(v))'#10'  end'#10'  return s'#10'end'#10#10'def rb_str_to_sym(s)'#10'  return rb_intern(peek(s + 16), peek(s + 8))'#10'end'#10#10'def rb_str_eq(a, b)'#10'  n = peek(a + 8)'#10'  return 0 if n != peek(b + 8)'#10' ',
    ' return rt_memeq(peek(a + 16), peek(b + 16), n)'#10'end'#10#10'def rt_memeq(p, q, n)'#10'  i = 0'#10'  while i < n'#10'    return 0 if peekb(p + i) != peekb(q + i)'#10'    i += 1'#10'  end'#10'  return 1'#10'end'#10#10'def rb_str_cmp(a, b)'#10'  la = peek(a + 8)'#10'  lb = peek(b + 8)'#10'  n = la'#10'  n = l',
    'b if lb < n'#10'  p = peek(a + 16)'#10'  q = peek(b + 16)'#10'  i = 0'#10'  while i < n'#10'    x = peekb(p + i)'#10'    y = peekb(q + i)'#10'    return -1 if x < y'#10'    return 1 if x > y'#10'    i += 1'#10'  end'#10'  return -1 if la < lb'#10'  return 1 if la > lb'#10'  return 0'#10'end'#10#10'def rb_fix_to',
    '_s(n, base)'#10'  b = locals(10)'#10'  i = 39'#10'  neg = 0'#10'  if n < 0'#10'    neg = 1'#10'  end'#10'  while 1'#10'    d = n % base'#10'    d = -d if d < 0'#10'    if d < 10'#10'      pokeb(b + i, 48 + d)'#10'    else'#10'      pokeb(b + i, 87 + d)'#10'    end'#10'    i -= 1'#10'    n = n / base'#10'    break if ',
    'n == 0'#10'  end'#10'  if neg != 0'#10'    pokeb(b + i, 45)'#10'    i -= 1'#10'  end'#10'  return rb_str_lit(b + i + 1, 39 - i)'#10'end'#10#10'# adresse en hexadecimal sur 16 chiffres (comme Ruby : 0x000...)'#10'def rt_cat_addr(s, v)'#10'  rb_str_cats(s, ":0x00000000")'#10'  i = 28'#10'  while i >= ',
    '0'#10'    rb_str_catc(s, peekb("0123456789abcdef" + ((v >> i) & 15)))'#10'    i -= 4'#10'  end'#10'  return 0'#10'end'#10#10'def rb_any_to_s(v)'#10'  s = rb_str_lit("#<", 2)'#10'  rb_str_cat_str(s, rb_class_path(rb_real_class(rb_class_of(v))))'#10'  rt_cat_addr(s, v)'#10'  rb_str_cats(s, ">"',
    ')'#10'  return s'#10'end'#10#10'# ---------------- symboles ----------------'#10#10'def rb_sym_cstr(sym)'#10'  id = sym >> 2'#10'  return peek(symtab + 4 * id) if id < symcount'#10'  return peek($__dsyms + 4 * (id - symcount))'#10'end'#10#10'def rb_sym_str(sym)'#10'  return rb_str_cstr(rb_sym_cs',
    'tr(sym))'#10'end'#10#10'def rt_hashb(p, n)'#10'  h = 5381'#10'  i = 0'#10'  while i < n'#10'    h = (h * 33 + peekb(p + i)) & 16777215'#10'    i += 1'#10'  end'#10'  return h'#10'end'#10#10'#IF DOS'#10'#!c SYMHMASK 4095'#10'#!c MCMASK 1023'#10'#ELSE'#10'#!c SYMHMASK 16383'#10'#!c MCMASK 4095'#10'#END'#10#10'def rt_symins(id)'#10' ',
    ' p = rb_sym_cstr((id << 2) | 2)'#10'  h = rt_hashb(p, rt_zlen(p)) & SYMHMASK'#10'  while peek($__symhash + 4 * h) != 0'#10'    h = (h + 1) & SYMHMASK'#10'  end'#10'  poke($__symhash + 4 * h, id)'#10'  return 0'#10'end'#10#10'def rb_intern(p, n)'#10'  if $__symhash == 0'#10'    $__symhash = a',
    'lloc(4 * SYMHMASK + 4)'#10'    i = 2'#10'    while i < symcount'#10'      rt_symins(i)'#10'      i += 1'#10'    end'#10'  end'#10'  h = rt_hashb(p, n) & SYMHMASK'#10'  while 1'#10'    id = peek($__symhash + 4 * h)'#10'    break if id == 0'#10'    q = rb_sym_cstr((id << 2) | 2)'#10'    if peekb(q +',
    ' n) == 0 and rt_memeq(p, q, n) != 0'#10'      return (id << 2) | 2'#10'    end'#10'    h = (h + 1) & SYMHMASK'#10'  end'#10'  # nouveau symbole'#10'  if $__ndsym >= $__cdsym'#10'    nc = $__cdsym * 2'#10'    nc = 64 if nc == 0'#10'    np = alloc(4 * nc)'#10'    memmove(np, $__dsyms, 4 * $_',
    '_ndsym) if $__ndsym > 0'#10'    $__dsyms = np'#10'    $__cdsym = nc'#10'  end'#10'  z = alloc(n + 1)'#10'  memmove(z, p, n)'#10'  poke($__dsyms + 4 * $__ndsym, z)'#10'  id = symcount + $__ndsym'#10'  $__ndsym += 1'#10'  rt_fatal("too many symbols") if id > 12000'#10'  rt_symins(id)'#10'  retur',
    'n (id << 2) | 2'#10'end'#10#10'def rb_intern_c(p)'#10'  return rb_intern(p, rt_zlen(p))'#10'end'#10#10'# ---------------- classes et constantes ----------------'#10#10'def rb_class_alloc(name, sup, type)'#10'  c = rb_newobj($__cClass, type, 76)'#10'  poke(c + 8, name)'#10'  poke(c + 12, sup)',
    #10'  if sup != 0'#10'    poke(c + 48, peek(sup + 48))'#10'  else'#10'    poke(c + 48, T_OBJECT)'#10'  end'#10'  poke(c, $__cModule) if type == T_MODULE'#10'  return c'#10'end'#10#10'# tableau (ptr, n, cap) de paires (cle, valeur) a l''adresse t'#10'def rt_pairs_find(t, k)'#10'  p = peek(t)'#10'  n ',
    '= peek(t + 4)'#10'  i = 0'#10'  while i < n'#10'    return p + 8 * i if peek(p + 8 * i) == k'#10'    i += 1'#10'  end'#10'  return 0'#10'end'#10#10'def rt_pairs_set(t, k, v)'#10'  e = rt_pairs_find(t, k)'#10'  if e != 0'#10'    poke(e + 4, v)'#10'    return 0'#10'  end'#10'  n = peek(t + 4)'#10'  if n >= peek(t',
    ' + 8)'#10'    nc = peek(t + 8) * 2'#10'    nc = 4 if nc == 0'#10'    np = alloc(8 * nc)'#10'    memmove(np, peek(t), 8 * n) if n > 0'#10'    poke(t, np)'#10'    poke(t + 8, nc)'#10'  end'#10'  p = peek(t)'#10'  poke(p + 8 * n, k)'#10'  poke(p + 8 * n + 4, v)'#10'  poke(t + 4, n + 1)'#10'  return 0',
    #10'end'#10#10'def rb_const_own(c, sym)'#10'  e = rt_pairs_find(c + 24, sym)'#10'  return QUNDEF if e == 0'#10'  return peek(e + 4)'#10'end'#10#10'def rb_const_ancestors(c, sym)'#10'  while c != 0'#10'    v = rb_const_own(c, sym)'#10'    return v if v != QUNDEF'#10'    inc = peek(c + 36)'#10'    if i',
    'nc != 0'#10'      i = peek(inc + 8) - 1'#10'      while i >= 0'#10'        v = rb_const_own(peek(peek(inc + 16) + 4 * i), sym)'#10'        return v if v != QUNDEF'#10'        i -= 1'#10'      end'#10'    end'#10'    c = peek(c + 12)'#10'  end'#10'  return QUNDEF'#10'end'#10#10'def rb_const_search(sl',
    'f, sym)'#10'  if rb_is_class(slf) != 0'#10'    c = slf'#10'  else'#10'    c = rb_real_class(rb_class_of(slf))'#10'  end'#10'  v = rb_const_own(c, sym)'#10'  return v if v != QUNDEF'#10'  l = peek(c + 44)'#10'  while l != 0'#10'    v = rb_const_own(l, sym)'#10'    return v if v != QUNDEF'#10'    l ',
    '= peek(l + 44)'#10'  end'#10'  v = rb_const_ancestors(c, sym)'#10'  return v if v != QUNDEF'#10'  return rb_const_own($__cObject, sym)'#10'end'#10#10'def rb_const_get(slf, sym)'#10'  v = rb_const_search(slf, sym)'#10'  if v == QUNDEF'#10'    s = rb_str_lit("uninitialized constant ", 23)'#10,
    '    rb_str_cats(s, rb_sym_cstr(sym))'#10'    rb_raise_name(s, sym)'#10'  end'#10'  return v'#10'end'#10#10'def rb_const_get_under(c, sym)'#10'  c = $__cObject if c == 0'#10'  if rb_is_class(c) == 0'#10'    rb_raise_str($__cTypeError, rb_str_append_obj(rb_inspect(c), rb_str_cstr(" is ',
    'not a class/module")))'#10'  end'#10'  v = rb_const_ancestors(c, sym)'#10'  v = rb_const_own($__cObject, sym) if v == QUNDEF and c == $__cObject'#10'  if v == QUNDEF'#10'    s = rb_str_lit("uninitialized constant ", 23)'#10'    if c != $__cObject'#10'      rb_str_cat_str(s, rb_',
    'class_path(c))'#10'      rb_str_cats(s, "::")'#10'    end'#10'    rb_str_cats(s, rb_sym_cstr(sym))'#10'    rb_raise_name(s, sym)'#10'  end'#10'  return v'#10'end'#10#10'def rb_const_defined(slf, sym)'#10'  v = rb_const_search(slf, sym)'#10'  return 0 if v == QUNDEF'#10'  return v'#10'end'#10#10'def rb_con',
    'st_defined_under(c, sym)'#10'  c = $__cObject if c == 0'#10'  return 0 if rb_is_class(c) == 0'#10'  v = rb_const_ancestors(c, sym)'#10'  return 0 if v == QUNDEF'#10'  return 1'#10'end'#10#10'def rb_const_set(ctx, sym, v)'#10'  ctx = $__cObject if ctx == 0'#10'  ctx = $__cObject if rb_is_',
    'class(ctx) == 0'#10'  rt_pairs_set(ctx + 24, sym, v)'#10'  if rb_is_class(v) != 0 and peek(v + 8) == 0'#10'    poke(v + 8, rt_class_fullname(ctx, sym))'#10'    poke(v + 44, ctx) if ctx != $__cObject'#10'  end'#10'  return v'#10'end'#10#10'def rt_class_fullname(ctx, sym)'#10'  return sym ',
    'if ctx == $__cObject or ctx == 0'#10'  s = rb_class_path(ctx)'#10'  rb_str_cats(s, "::")'#10'  rb_str_cats(s, rb_sym_cstr(sym))'#10'  return rb_str_to_sym(s)'#10'end'#10#10'def rb_define_class(ctx, sym, sup)'#10'  ctx = $__cObject if ctx == 0'#10'  v = rb_const_own(ctx, sym)'#10'  if v !',
    '= QUNDEF and rb_is_class(v) != 0'#10'    if sup != QUNDEF and peek(v + 12) != sup and peekb(v + 4) == T_CLASS'#10'      s = rb_str_lit("superclass mismatch for class ", 30)'#10'      rb_str_cats(s, rb_sym_cstr(sym))'#10'      rb_raise_str($__cTypeError, s)'#10'    end'#10' ',
    '   return v'#10'  end'#10'  sup = $__cObject if sup == QUNDEF'#10'  if rb_is_class(sup) == 0 or peekb(sup + 4) != T_CLASS'#10'    rb_raise($__cTypeError, "superclass must be a Class")'#10'  end'#10'  c = rb_class_alloc(rt_class_fullname(ctx, sym), sup, T_CLASS)'#10'  poke(c + 4',
    '4, ctx) if ctx != $__cObject'#10'  rt_pairs_set(ctx + 24, sym, c)'#10'  if $__inherited != 0'#10'    a = locals(1)'#10'    poke(a, c)'#10'    rb_send(sup, :inherited, 1, a, 0)'#10'  end'#10'  return c'#10'end'#10#10'def rb_define_module(ctx, sym)'#10'  ctx = $__cObject if ctx == 0'#10'  v = rb_c',
    'onst_own(ctx, sym)'#10'  return v if v != QUNDEF and rb_is_class(v) != 0'#10'  c = rb_class_alloc(rt_class_fullname(ctx, sym), 0, T_MODULE)'#10'  poke(c + 44, ctx) if ctx != $__cObject'#10'  rt_pairs_set(ctx + 24, sym, c)'#10'  return c'#10'end'#10#10'# classe "reelle" (saute rie',
    'n pour l''instant)'#10'# classe reelle : saute les classes singletons des objets (+56 = 1)'#10'def rb_real_class(c)'#10'  while c != 0 and peek(c + 56) != 0'#10'    c = peek(c + 12)'#10'  end'#10'  return c'#10'end'#10#10'# classe singleton d''un objet (creee au besoin)'#10'def rb_singleto',
    'n_of(obj)'#10'  if obj & 3 != 0 or obj == 0 or obj == 4'#10'    rb_raise($__cTypeError, "can''t define singleton")'#10'  end'#10'  k = peek(obj)'#10'  return k if peek(k + 56) != 0'#10'  s = rb_class_alloc(peek(k + 8), k, T_CLASS)'#10'  poke(s + 56, 1)'#10'  poke(s + 44, peek(k + 44',
    '))'#10'  poke(obj, s)'#10'  return s'#10'end'#10#10'def rb_class_path(c)'#10'  n = peek(c + 8)'#10'  return rb_str_lit("#<Class>", 8) if n == 0'#10'  return rb_str_cstr(rb_sym_cstr(n))'#10'end'#10#10'# definition au demarrage : classe d''un nom C'#10'def rt_defclass(name, sup)'#10'  return rb_defin',
    'e_class($__cObject, rb_intern_c(name), sup)'#10'end'#10#10'def rt_defmodule(name)'#10'  return rb_define_module($__cObject, rb_intern_c(name))'#10'end'#10#10'# ---------------- methodes ----------------'#10#10'def rb_cache_clear'#10'  memset($__mcache, 0, 12 * MCMASK + 12)'#10'  return 0',
    #10'end'#10#10'def rb_add_method(c, sym, fn, data, single)'#10'  me = alloc(24)'#10'  poke(me + 4, sym)'#10'  poke(me + 8, fn)'#10'  poke(me + 12, data)'#10'  poke(me + 16, c)'#10'  off = 16'#10'  off = 20 if single != 0'#10'  poke(me, peek(c + off))'#10'  poke(c + off, me)'#10'  rb_cache_clear'#10'  i',
    'f sym == :inherited and single != 0'#10'    $__inherited = 1'#10'  end'#10'  if sym == :method_missing and c != $__cObject'#10'    $__mmissing = 1'#10'  end'#10'  return me'#10'end'#10#10'def rb_define_method(slf, sym, fn, mode)'#10'  if mode == 2'#10'    rb_add_method($__cObject, sym, fn, 0',
    ', 0)'#10'    return sym'#10'  end'#10'  if rb_is_class(slf) == 0'#10'    if mode == 1'#10'      rb_add_method(rb_singleton_of(slf), sym, fn, 0, 0)'#10'      return sym'#10'    end'#10'    rb_add_method(rb_class_of(slf), sym, fn, 0, 0)'#10'    return sym'#10'  end'#10'  if mode == 1'#10'    rb_add_',
    'method(slf, sym, fn, 0, 1)'#10'  elsif mode == 4'#10'    rb_add_method(slf, sym, fn, 0, 0)'#10'    rb_add_method(slf, sym, fn, 0, 1)'#10'  else'#10'    rb_add_method(slf, sym, fn, 0, 0)'#10'  end'#10'  return sym'#10'end'#10#10'def rt_mtab_find(me, sym)'#10'  while me != 0'#10'    return me if p',
    'eek(me + 4) == sym'#10'    me = peek(me)'#10'  end'#10'  return 0'#10'end'#10#10'def rb_search_module(m, sym)'#10'  me = rt_mtab_find(peek(m + 16), sym)'#10'  return me if me != 0'#10'  inc = peek(m + 36)'#10'  if inc != 0'#10'    i = peek(inc + 8) - 1'#10'    while i >= 0'#10'      me = rb_search_m',
    'odule(peek(peek(inc + 16) + 4 * i), sym)'#10'      return me if me != 0'#10'      i -= 1'#10'    end'#10'  end'#10'  return 0'#10'end'#10#10'def rb_search_method(c, sym)'#10'  while c != 0'#10'    me = rt_mtab_find(peek(c + 16), sym)'#10'    return me if me != 0'#10'    inc = peek(c + 36)'#10'    if',
    ' inc != 0'#10'      i = peek(inc + 8) - 1'#10'      while i >= 0'#10'        me = rb_search_module(peek(peek(inc + 16) + 4 * i), sym)'#10'        return me if me != 0'#10'        i -= 1'#10'      end'#10'    end'#10'    c = peek(c + 12)'#10'  end'#10'  return 0'#10'end'#10#10'def rb_search_single(ob',
    'j, sym)'#10'  c = obj'#10'  while c != 0'#10'    me = rt_mtab_find(peek(c + 20), sym)'#10'    return me if me != 0'#10'    ext = peek(c + 40)'#10'    if ext != 0'#10'      i = peek(ext + 8) - 1'#10'      while i >= 0'#10'        me = rb_search_module(peek(peek(ext + 16) + 4 * i), sym)'#10,
    '        return me if me != 0'#10'        i -= 1'#10'      end'#10'    end'#10'    break if peekb(c + 4) != T_CLASS'#10'    c = peek(c + 12)'#10'  end'#10'  return rb_search_method(peek(obj), sym)'#10'end'#10#10'def rb_search(recv, sym)'#10'  single = 0'#10'  if recv & 3 == 0 and recv != 0 and re',
    'cv != 4'#10'    key = peek(recv)'#10'    t = peekb(recv + 4)'#10'    if t == T_CLASS or t == T_MODULE'#10'      key = recv + 2'#10'      single = 1'#10'    end'#10'  else'#10'    key = rb_class_of(recv)'#10'  end'#10'  e = $__mcache + ((((key >> 3) * 7) ^ (sym >> 2)) & MCMASK) * 12'#10'  if pe',
    'ek(e) == key and peek(e + 4) == sym'#10'    return peek(e + 8)'#10'  end'#10'  if single != 0'#10'    me = rb_search_single(recv, sym)'#10'  else'#10'    me = rb_search_method(key, sym)'#10'  end'#10'  if me != 0'#10'    poke(e, key)'#10'    poke(e + 4, sym)'#10'    poke(e + 8, me)'#10'  end'#10'  ret',
    'urn me'#10'end'#10#10'def rb_send(recv, sym, argc, argv, blk)'#10'  me = rb_search(recv, sym)'#10'  if me == 0'#10'    return rb_method_missing(recv, sym, argc, argv, blk)'#10'  end'#10'  $__curme = me'#10'  return callp(peek(me + 8), recv, argc, argv, blk)'#10'end'#10#10'def rb_fcall(recv, sy',
    'm, argc, argv, blk)'#10'  me = rb_search(recv, sym)'#10'  if me == 0'#10'    return rb_method_missing(recv, sym, argc, argv, blk)'#10'  end'#10'  $__curme = me'#10'  return callp(peek(me + 8), recv, argc, argv, blk)'#10'end'#10#10'def rb_send_safe(recv, sym, argc, argv, blk)'#10'  return',
    ' 0 if recv == 0'#10'  return rb_send(recv, sym, argc, argv, blk)'#10'end'#10#10'def rb_send_ary(recv, sym, ary, blk)'#10'  return rb_send(recv, sym, peek(ary + 8), peek(ary + 16), blk)'#10'end'#10#10'def rb_funcall0(recv, sym)'#10'  return rb_send(recv, sym, 0, 0, 0)'#10'end'#10#10'def rb_fu',
    'ncall1(recv, sym, x)'#10'  a = locals(1)'#10'  poke(a, x)'#10'  return rb_send(recv, sym, 1, a, 0)'#10'end'#10#10'def rb_funcall2(recv, sym, x, y)'#10'  a = locals(2)'#10'  poke(a, x)'#10'  poke(a + 4, y)'#10'  return rb_send(recv, sym, 2, a, 0)'#10'end'#10#10'def rb_respond_to_raw(recv, sym)'#10'  re',
    'turn 1 if rb_search(recv, sym) != 0'#10'  return 0'#10'end'#10#10'def rb_cur_owner'#10'  return peek($__curme + 16)'#10'end'#10#10'# ancetres (ordre de recherche) : tableau Ruby'#10'def rt_anc_add(a, m)'#10'  inc = peek(m + 36)'#10'  rb_ary_push(a, m)'#10'  if inc != 0'#10'    i = peek(inc + 8) - ',
    '1'#10'    while i >= 0'#10'      rt_anc_add(a, peek(peek(inc + 16) + 4 * i))'#10'      i -= 1'#10'    end'#10'  end'#10'  return 0'#10'end'#10#10'def rb_ancestors(c)'#10'  a = rb_ary_new_from(0, 0)'#10'  while c != 0'#10'    rt_anc_add(a, c)'#10'    break if peekb(c + 4) != T_CLASS'#10'    c = peek(c + ',
    '12)'#10'  end'#10'  return a'#10'end'#10#10'def rb_super(slf, owner, sym, argc, argv, blk)'#10'  me = 0'#10'  if rb_is_class(slf) != 0 and rt_mtab_find(peek(owner + 20), sym) != 0'#10'    # methode de classe : classe parente'#10'    c = peek(owner + 12)'#10'    while c != 0 and me == 0'#10' ',
    '     me = rt_mtab_find(peek(c + 20), sym)'#10'      c = peek(c + 12)'#10'    end'#10'    me = rb_search_method(peek(slf), sym) if me == 0'#10'  else'#10'    a = rb_ancestors(rb_class_of(slf))'#10'    n = peek(a + 8)'#10'    p = peek(a + 16)'#10'    i = 0'#10'    while i < n and peek(p ',
    '+ 4 * i) != owner'#10'      i += 1'#10'    end'#10'    i += 1'#10'    while i < n and me == 0'#10'      me = rt_mtab_find(peek(peek(p + 4 * i) + 16), sym)'#10'      i += 1'#10'    end'#10'  end'#10'  if me == 0'#10'    s = rb_str_lit("super: no superclass method `", 29)'#10'    rb_str_cats(s, ',
    'rb_sym_cstr(sym))'#10'    rb_str_cats(s, "''")'#10'    rb_raise_str($__cNoMethodError, s)'#10'  end'#10'  $__curme = me'#10'  return callp(peek(me + 8), slf, argc, argv, blk)'#10'end'#10#10'def rb_super_ary(slf, owner, sym, ary, blk)'#10'  return rb_super(slf, owner, sym, peek(ary + 8',
    '), peek(ary + 16), blk)'#10'end'#10#10'def rb_method_missing(recv, sym, argc, argv, blk)'#10'  if $__mmissing != 0'#10'    me = rb_search(recv, :method_missing)'#10'    if me != 0 and peek(me + 16) != $__cObject'#10'      a = rb_ary_new_from(1, 0)'#10'      poke(peek(a + 16), sym',
    ')'#10'      i = 0'#10'      while i < argc'#10'        rb_ary_push(a, peek(argv + 4 * i))'#10'        i += 1'#10'      end'#10'      $__curme = me'#10'      return callp(peek(me + 8), recv, peek(a + 8), peek(a + 16), blk)'#10'    end'#10'  end'#10'  rb_raise_nomethod(recv, sym)'#10'  return 0'#10,
    'end'#10#10'def rb_raise_nomethod(recv, sym)'#10'  s = rb_str_lit("undefined method `", 18)'#10'  rb_str_cats(s, rb_sym_cstr(sym))'#10'  rb_str_cats(s, "'' for ")'#10'  t = rb_type(recv)'#10'  if t == T_NIL'#10'    rb_str_cats(s, "nil")'#10'  elsif t == T_TRUE'#10'    rb_str_cats(s, "true"',
    ')'#10'  elsif t == T_FALSE'#10'    rb_str_cats(s, "false")'#10'  elsif recv == $__main'#10'    rb_str_cats(s, "main:Object")'#10'  elsif rb_is_class(recv) != 0'#10'    if peekb(recv + 4) == T_MODULE'#10'      rb_str_cats(s, "module ")'#10'    else'#10'      rb_str_cats(s, "class ")'#10'   ',
    ' end'#10'    rb_str_cat_str(s, rb_class_path(recv))'#10'  else'#10'    rb_str_cats(s, "an instance of ")'#10'    rb_str_cat_str(s, rb_class_path(rb_class_of(recv)))'#10'  end'#10'  rb_raise_name2($__cNoMethodError, s, sym)'#10'  return 0'#10'end'#10#10'# ---------------- variables d''inst',
    'ance et de classe ----------------'#10#10'def rt_ivtab(obj)'#10'  return 0 if rb_is_obj(obj) == 0'#10'  t = peekb(obj + 4)'#10'  return obj + 8 if t == T_OBJECT'#10'  return obj + 64 if t == T_CLASS or t == T_MODULE'#10'  return 0'#10'end'#10#10'def rb_ivar_get(obj, sym)'#10'  t = rt_ivtab',
    '(obj)'#10'  return 0 if t == 0'#10'  e = rt_pairs_find(t, sym)'#10'  return 0 if e == 0'#10'  return peek(e + 4)'#10'end'#10#10'def rb_ivar_set(obj, sym, v)'#10'  t = rt_ivtab(obj)'#10'  if t == 0'#10'    rb_raise($__cRuntimeError, "can''t modify instance variables of this object")'#10'  end'#10,
    '  rt_pairs_set(t, sym, v)'#10'  return v'#10'end'#10#10'def rb_ivar_defined(obj, sym)'#10'  t = rt_ivtab(obj)'#10'  return 0 if t == 0'#10'  return 0 if rt_pairs_find(t, sym) == 0'#10'  return 1'#10'end'#10#10'def rt_cvar_owner(slf, sym)'#10'  if rb_is_class(slf) != 0'#10'    c = slf'#10'  else'#10'    c ',
    '= rb_class_of(slf)'#10'  end'#10'  d = c'#10'  while d != 0'#10'    return d if rt_pairs_find(d + 52, sym) != 0'#10'    d = peek(d + 12)'#10'  end'#10'  return 0'#10'end'#10#10'def rb_cvar_get(slf, sym)'#10'  c = rt_cvar_owner(slf, sym)'#10'  if c == 0'#10'    s = rb_str_lit("uninitialized class var',
    'iable ", 29)'#10'    rb_str_cats(s, rb_sym_cstr(sym))'#10'    rb_raise_name(s, sym)'#10'  end'#10'  return peek(rt_pairs_find(c + 52, sym) + 4)'#10'end'#10#10'def rb_cvar_get0(slf, sym)'#10'  c = rt_cvar_owner(slf, sym)'#10'  return 0 if c == 0'#10'  return peek(rt_pairs_find(c + 52, sym',
    ') + 4)'#10'end'#10#10'def rb_cvar_defined(slf, sym)'#10'  return 0 if rt_cvar_owner(slf, sym) == 0'#10'  return 1'#10'end'#10#10'def rb_cvar_set(slf, sym, v)'#10'  c = rt_cvar_owner(slf, sym)'#10'  if c == 0'#10'    if rb_is_class(slf) != 0'#10'      c = slf'#10'    else'#10'      c = rb_class_of(slf)',
    #10'    end'#10'  end'#10'  rt_pairs_set(c + 52, sym, v)'#10'  return v'#10'end'#10#10'# ---------------- exceptions ----------------'#10#10'def rb_raise_str(cls, s)'#10'  e = rb_funcall1(cls, :new, s)'#10'  rb_exc_raise(e)'#10'  return 0'#10'end'#10#10'def rb_raise(cls, msg)'#10'  rb_raise_str(cls, rb_str',
    '_cstr(msg))'#10'  return 0'#10'end'#10#10'def rb_raise_name(s, sym)'#10'  rb_raise_name2($__cNameError, s, sym)'#10'  return 0'#10'end'#10#10'def rb_raise_name2(cls, s, sym)'#10'  e = rb_funcall1(cls, :new, s)'#10'  rb_ivar_set(e, :@name, sym)'#10'  rb_exc_raise(e)'#10'  return 0'#10'end'#10#10'def rb_exc_r',
    'aise(e)'#10'  if rb_is_obj(e) != 0 and peekb(e + 4) == T_OBJECT'#10'    if rb_ivar_get(e, :__line) == 0'#10'      rb_ivar_set(e, :__line, $__line * 2 + 1)'#10'      rb_ivar_set(e, :__meth, $__meth)'#10'    end'#10'  end'#10'  throw(e)'#10'  return 0'#10'end'#10#10'def rb_obj_is_kind(o, c)'#10'  ',
    'k = rb_class_of(o)'#10'  if rb_is_class(o) != 0'#10'    return 1 if c == $__cModule'#10'    return 1 if c == $__cClass and peekb(o + 4) == T_CLASS'#10'    return 1 if c == $__cObject'#10'  end'#10'  if peekb(c + 4) == T_MODULE'#10'    a = rb_ancestors(k)'#10'    n = peek(a + 8)'#10'   ',
    ' i = 0'#10'    while i < n'#10'      return 1 if peek(peek(a + 16) + 4 * i) == c'#10'      i += 1'#10'    end'#10'    return 0'#10'  end'#10'  while k != 0'#10'    return 1 if k == c'#10'    k = peek(k + 12)'#10'  end'#10'  return 0'#10'end'#10#10'def rb_rescue_prep(e)'#10'  if rb_type(e) == T_SIGNAL'#10'    th',
    'row(e)'#10'  end'#10'  $! = e'#10'  return e'#10'end'#10#10'def rb_rescue_match(e, c)'#10'  c = $__cStandardError if c == 0'#10'  if rb_is_class(c) == 0'#10'    return rb_test(rb_funcall1(c, :===, e))'#10'  end'#10'  return rb_obj_is_kind(e, c)'#10'end'#10#10'def rb_rescue_match_ary(e, a)'#10'  if rb_type',
    '(a) != T_ARRAY'#10'    return rb_rescue_match(e, a)'#10'  end'#10'  i = 0'#10'  while i < peek(a + 8)'#10'    return 1 if rb_rescue_match(e, peek(peek(a + 16) + 4 * i)) != 0'#10'    i += 1'#10'  end'#10'  return 0'#10'end'#10#10'def rt_signal(kind, tag, v)'#10'  s = rb_newobj($__cObject, T_SIGNA',
    'L, 20)'#10'  poke(s + 8, kind)'#10'  poke(s + 12, tag)'#10'  poke(s + 16, v)'#10'  throw(s)'#10'  return 0'#10'end'#10#10'def rb_break(proc, v)'#10'  rt_signal(1, peek(proc + 28), v)'#10'  return 0'#10'end'#10#10'def rb_return(tag, v)'#10'  rt_signal(2, tag, v)'#10'  return 0'#10'end'#10#10'def rb_break_check(e, ta',
    'g)'#10'  if rb_type(e) == T_SIGNAL and peek(e + 8) == 1 and peek(e + 12) == tag'#10'    return peek(e + 16)'#10'  end'#10'  throw(e)'#10'  return 0'#10'end'#10#10'def rb_return_check(e, tag)'#10'  if rb_type(e) == T_SIGNAL and peek(e + 8) == 2 and peek(e + 12) == tag'#10'    return peek(',
    'e + 16)'#10'  end'#10'  throw(e)'#10'  return 0'#10'end'#10#10'def Unhandled(e)'#10'  rb_flush'#10'  if $__inunh != 0'#10'    rt_errs("fatal error while reporting an exception\n")'#10'    os_exit(1)'#10'  end'#10'  $__inunh = 1'#10'  if rb_type(e) == T_SIGNAL'#10'    if peek(e + 8) == 3'#10'      os_exit(pe',
    'ek(e + 16))'#10'    end'#10'    rt_errs("break from proc-closure (LocalJumpError)\n")'#10'    os_exit(1)'#10'  end'#10'  ln = $__line'#10'  me = $__meth'#10'  if rb_type(e) != T_OBJECT'#10'    rt_errs("unhandled exception\n")'#10'    os_exit(1)'#10'  end'#10'  if rb_obj_is_kind(e, $__cSystemEx',
    'it) != 0'#10'    st = rb_ivar_get(e, :@status)'#10'    os_exit(st >> 1)'#10'  end'#10'  v = rb_ivar_get(e, :__line)'#10'  ln = v >> 1 if v != 0'#10'  me = rb_ivar_get(e, :__meth) if v != 0'#10'  s = rb_str_lit("", 0)'#10'  rb_str_cats(s, peek(filetab + 4 * (ln >> 16)))'#10'  rb_str_cat',
    's(s, ":")'#10'  rb_str_cat_str(s, rb_fix_to_s(ln & 65535, 10))'#10'  rb_str_cats(s, ":in `")'#10'  if me == 0'#10'    rb_str_cats(s, "<main>")'#10'  else'#10'    rb_str_cats(s, rb_sym_cstr(me))'#10'  end'#10'  rb_str_cats(s, "'': ")'#10'  m = rb_send(e, :message, 0, 0, 0)'#10'  m = rb_obj_a',
    's_string(m)'#10'  c = rb_class_path(rb_class_of(e))'#10'  if peek(m + 8) == 0'#10'    rb_str_cat_str(s, c)'#10'  else'#10'    rb_str_cat_str(s, m)'#10'    rb_str_cats(s, " (")'#10'    rb_str_cat_str(s, c)'#10'    rb_str_cats(s, ")")'#10'  end'#10'  rb_str_cats(s, "\n")'#10'  rb_err_str(s)'#10'  os',
    '_exit(1)'#10'  return 0'#10'end'#10'# ---------------- entiers longs (Bignum) : base 10000 ----------------'#10'# [classe][T_BIGNUM][signe 0/1][n][adresse des chiffres] (mots de 32 bits)'#10#10'def big_alloc(n, neg)'#10'  b = rb_newobj($__cInteger, T_BIGNUM, 20)'#10'  poke(b + 8,',
    ' neg)'#10'  poke(b + 12, n)'#10'  n = 1 if n < 1'#10'  poke(b + 16, alloc(4 * n))'#10'  return b'#10'end'#10#10'def big_from_raw(n)'#10'  b = big_alloc(3, 0)'#10'  poke(b + 8, 1) if n < 0'#10'  p = peek(b + 16)'#10'  i = 0'#10'  while i < 3'#10'    d = n % 10000'#10'    d = -d if d < 0'#10'    poke(p + 4 * ',
    'i, d)'#10'    n = n / 10000'#10'    i += 1'#10'  end'#10'  return b'#10'end'#10#10'def big_from(v)'#10'  return big_from_raw(v >> 1) if v & 1 != 0'#10'  return v'#10'end'#10#10'# retire les zeros de tete ; rend un Fixnum si possible'#10'def big_norm(b)'#10'  n = peek(b + 12)'#10'  p = peek(b + 16)'#10'  while',
    ' n > 0 and peek(p + 4 * (n - 1)) == 0'#10'    n -= 1'#10'  end'#10'  poke(b + 12, n)'#10'  return 1 if n == 0'#10'  if n <= 3'#10'    if n == 3 and peek(p + 8) > 10'#10'      return b'#10'    end'#10'    v = 0'#10'    i = n - 1'#10'    while i >= 0'#10'      v = v * 10000 + peek(p + 4 * i)'#10'      i',
    ' -= 1'#10'    end'#10'    if peek(b + 8) != 0'#10'      return (-v) * 2 + 1 if v <= 1073741824'#10'    else'#10'      return v * 2 + 1 if v <= FIXMAX'#10'    end'#10'  end'#10'  return b'#10'end'#10#10'def big_cmp_mag(a, b)'#10'  na = peek(a + 12)'#10'  nb = peek(b + 12)'#10'  return 1 if na > nb'#10'  retu',
    'rn -1 if na < nb'#10'  i = na - 1'#10'  while i >= 0'#10'    x = peek(peek(a + 16) + 4 * i)'#10'    y = peek(peek(b + 16) + 4 * i)'#10'    return 1 if x > y'#10'    return -1 if x < y'#10'    i -= 1'#10'  end'#10'  return 0'#10'end'#10#10'def big_add_mag(a, b, neg)'#10'  na = peek(a + 12)'#10'  nb = pee',
    'k(b + 12)'#10'  n = na'#10'  n = nb if nb > n'#10'  r = big_alloc(n + 1, neg)'#10'  pa = peek(a + 16)'#10'  pb = peek(b + 16)'#10'  pr = peek(r + 16)'#10'  c = 0'#10'  i = 0'#10'  while i < n'#10'    t = c'#10'    t += peek(pa + 4 * i) if i < na'#10'    t += peek(pb + 4 * i) if i < nb'#10'    if t >= ',
    '10000'#10'      t -= 10000'#10'      c = 1'#10'    else'#10'      c = 0'#10'    end'#10'    poke(pr + 4 * i, t)'#10'    i += 1'#10'  end'#10'  poke(pr + 4 * n, c)'#10'  return r'#10'end'#10#10'# |a| >= |b|'#10'def big_sub_mag(a, b, neg)'#10'  na = peek(a + 12)'#10'  nb = peek(b + 12)'#10'  r = big_alloc(na, neg)'#10'  ',
    'pa = peek(a + 16)'#10'  pb = peek(b + 16)'#10'  pr = peek(r + 16)'#10'  c = 0'#10'  i = 0'#10'  while i < na'#10'    t = peek(pa + 4 * i) - c'#10'    t -= peek(pb + 4 * i) if i < nb'#10'    if t < 0'#10'      t += 10000'#10'      c = 1'#10'    else'#10'      c = 0'#10'    end'#10'    poke(pr + 4 * i, t)'#10' ',
    '   i += 1'#10'  end'#10'  return r'#10'end'#10#10'def big_add(a, b)'#10'  sa = peek(a + 8)'#10'  sb = peek(b + 8)'#10'  if sa == sb'#10'    return big_norm(big_add_mag(a, b, sa))'#10'  end'#10'  c = big_cmp_mag(a, b)'#10'  return 1 if c == 0'#10'  if c > 0'#10'    return big_norm(big_sub_mag(a, b, sa))'#10,
    '  end'#10'  return big_norm(big_sub_mag(b, a, sb))'#10'end'#10#10'def big_neg(a)'#10'  r = big_alloc(peek(a + 12), 1 - peek(a + 8))'#10'  memmove(peek(r + 16), peek(a + 16), 4 * peek(a + 12))'#10'  return r'#10'end'#10#10'def big_sub(a, b)'#10'  return big_add(a, big_neg(b))'#10'end'#10#10'def big_m',
    'ul(a, b)'#10'  na = peek(a + 12)'#10'  nb = peek(b + 12)'#10'  r = big_alloc(na + nb + 1, peek(a + 8) ^ peek(b + 8))'#10'  pa = peek(a + 16)'#10'  pb = peek(b + 16)'#10'  pr = peek(r + 16)'#10'  i = 0'#10'  while i < na'#10'    x = peek(pa + 4 * i)'#10'    if x != 0'#10'      c = 0'#10'      j = 0',
    #10'      while j < nb'#10'        q = pr + 4 * (i + j)'#10'        t = peek(q) + x * peek(pb + 4 * j) + c'#10'        poke(q, t % 10000)'#10'        c = t / 10000'#10'        j += 1'#10'      end'#10'      k = i + nb'#10'      while c != 0'#10'        q = pr + 4 * k'#10'        t = peek(q) +',
    ' c'#10'        poke(q, t % 10000)'#10'        c = t / 10000'#10'        k += 1'#10'      end'#10'    end'#10'    i += 1'#10'  end'#10'  return big_norm(r)'#10'end'#10#10'# multiplie |a| par un petit entier (< 200000) ; resultat non normalise'#10'def big_mul_small(a, m)'#10'  n = peek(a + 12)'#10'  r = b',
    'ig_alloc(n + 2, peek(a + 8))'#10'  pa = peek(a + 16)'#10'  pr = peek(r + 16)'#10'  c = 0'#10'  i = 0'#10'  while i < n'#10'    t = peek(pa + 4 * i) * m + c'#10'    poke(pr + 4 * i, t % 10000)'#10'    c = t / 10000'#10'    i += 1'#10'  end'#10'  while c != 0'#10'    poke(pr + 4 * i, c % 10000)'#10'    ',
    'c = c / 10000'#10'    i += 1'#10'  end'#10'  poke(r + 12, i)'#10'  return r'#10'end'#10#10'# division de |a| par |b| : quotient et reste (magnitudes) dans qr[0], qr[1]'#10'def big_divmod_mag(a, b, qr)'#10'  na = peek(a + 12)'#10'  nb = peek(b + 12)'#10'  q = big_alloc(na, 0)'#10'  pq = peek(q + ',
    '16)'#10'  if nb == 1 and peek(peek(b + 16)) < 200000'#10'    d = peek(peek(b + 16))'#10'    r = 0'#10'    i = na - 1'#10'    while i >= 0'#10'      t = r * 10000 + peek(peek(a + 16) + 4 * i)'#10'      poke(pq + 4 * i, t / d)'#10'      r = t % d'#10'      i -= 1'#10'    end'#10'    poke(qr, q)'#10,
    '    rb = big_alloc(1, 0)'#10'    poke(peek(rb + 16), r)'#10'    poke(qr + 4, rb)'#10'    return 0'#10'  end'#10'  rem = big_alloc(nb + 2, 0)'#10'  poke(rem + 12, 0)'#10'  bm = big_alloc(nb, 0)'#10'  memmove(peek(bm + 16), peek(b + 16), 4 * nb)'#10'  i = na - 1'#10'  while i >= 0'#10'    # rem ',
    '= rem * 10000 + chiffre'#10'    n = peek(rem + 12)'#10'    if n + 1 > peek(rem + 20)'#10'    end'#10'    np = alloc(4 * (n + 1))'#10'    memmove(np + 4, peek(rem + 16), 4 * n) if n > 0'#10'    poke(np, peek(peek(a + 16) + 4 * i))'#10'    poke(rem + 16, np)'#10'    poke(rem + 12, n ',
    '+ 1)'#10'    big_trim(rem)'#10'    lo = 0'#10'    hi = 9999'#10'    while lo < hi'#10'      mid = (lo + hi + 1) / 2'#10'      if big_cmp_mag(big_trim(big_mul_small(bm, mid)), rem) <= 0'#10'        lo = mid'#10'      else'#10'        hi = mid - 1'#10'      end'#10'    end'#10'    if lo > 0'#10'      re',
    'm = big_sub_mag(rem, big_trim(big_mul_small(bm, lo)), 0)'#10'      big_trim(rem)'#10'    end'#10'    poke(pq + 4 * i, lo)'#10'    i -= 1'#10'  end'#10'  poke(qr, q)'#10'  poke(qr + 4, rem)'#10'  return 0'#10'end'#10#10'def big_trim(b)'#10'  n = peek(b + 12)'#10'  p = peek(b + 16)'#10'  while n > 0 and p',
    'eek(p + 4 * (n - 1)) == 0'#10'    n -= 1'#10'  end'#10'  poke(b + 12, n)'#10'  return b'#10'end'#10#10'def big_is_zero(b)'#10'  big_trim(b)'#10'  return 1 if peek(b + 12) == 0'#10'  return 0'#10'end'#10#10'# division entiere arrondie vers moins l''infini ; mode 0 quotient, 1 reste'#10'def big_divmod(a,',
    ' b, mode)'#10'  a = big_from(a)'#10'  b = big_from(b)'#10'  if big_is_zero(b) != 0'#10'    rb_raise($__cZeroDivisionError, "divided by 0")'#10'  end'#10'  qr = locals(2)'#10'  big_divmod_mag(a, b, qr)'#10'  q = peek(qr)'#10'  r = peek(qr + 4)'#10'  sa = peek(a + 8)'#10'  sb = peek(b + 8)'#10'  pok',
    'e(q + 8, sa ^ sb)'#10'  poke(r + 8, sa)'#10'  if sa != sb and big_is_zero(r) == 0'#10'    # ajustement : q -= 1, r += b'#10'    q = big_add(q, big_from_raw(-1))'#10'    q = big_from(q)'#10'    r = big_add(r, b)'#10'    r = big_from(r)'#10'  end'#10'  return big_norm(q) if mode == 0'#10'  r',
    'eturn big_norm(r)'#10'end'#10#10'def big_to_s(b)'#10'  n = peek(b + 12)'#10'  p = peek(b + 16)'#10'  s = rb_str_alloc($__cString, 4 * n + 2)'#10'  rb_str_catc(s, 45) if peek(b + 8) != 0'#10'  rb_str_cat_str(s, rb_fix_to_s(peek(p + 4 * (n - 1)), 10))'#10'  i = n - 2'#10'  while i >= 0'#10'   ',
    ' d = peek(p + 4 * i)'#10'    rb_str_catc(s, 48 + d / 1000)'#10'    rb_str_catc(s, 48 + (d / 100) % 10)'#10'    rb_str_catc(s, 48 + (d / 10) % 10)'#10'    rb_str_catc(s, 48 + d % 10)'#10'    i -= 1'#10'  end'#10'  return s'#10'end'#10#10'def rb_big_from_cstr(p, base, neg)'#10'  v = 1'#10'  b = ba',
    'se * 2 + 1'#10'  i = 0'#10'  while peekb(p + i) != 0'#10'    c = peekb(p + i)'#10'    d = -1'#10'    d = c - 48 if c >= 48 and c <= 57'#10'    d = c - 87 if c >= 97 and c <= 122'#10'    d = c - 55 if c >= 65 and c <= 90'#10'    if d >= 0 and d < base'#10'      v = rb_op_plus(rb_op_mul(',
    'v, b), d * 2 + 1)'#10'    end'#10'    i += 1'#10'  end'#10'  v = rb_op_neg(v) if neg != 0'#10'  return v'#10'end'#10#10'def big_to_d(b, d)'#10'  t = locals(2)'#10'  k = locals(2)'#10'  fconst(d, 0)'#10'  fconst(k, 10000)'#10'  n = peek(b + 12)'#10'  i = n - 1'#10'  while i >= 0'#10'    fmul(d, d, k)'#10'    i2f(t, ',
    'peek(peek(b + 16) + 4 * i))'#10'    fadd(d, d, t)'#10'    i -= 1'#10'  end'#10'  if peek(b + 8) != 0'#10'    fconst(t, 0)'#10'    fsub(d, t, d)'#10'  end'#10'  return 0'#10'end'#10#10'# ---------------- nombres reels (Float) ----------------'#10#10'def rb_float_new(d)'#10'  f = rb_newobj($__cFloat, T_',
    'FLOAT, 16)'#10'  fmov(f + 8, d)'#10'  return f'#10'end'#10#10'def rb_float_raw(n)'#10'  d = locals(2)'#10'  i2f(d, n)'#10'  return rb_float_new(d)'#10'end'#10#10'# valeur numerique -> double ; rend 0 si ce n''est pas un nombre'#10'def rt_num_d(v, d)'#10'  if v & 1 != 0'#10'    i2f(d, v >> 1)'#10'    return',
    ' 1'#10'  end'#10'  t = rb_type(v)'#10'  if t == T_FLOAT'#10'    fmov(d, v + 8)'#10'    return 1'#10'  end'#10'  if t == T_BIGNUM'#10'    big_to_d(v, d)'#10'    return 1'#10'  end'#10'  return 0'#10'end'#10#10'def rt_is_num(v)'#10'  t = rb_type(v)'#10'  return 1 if t == T_FIXNUM or t == T_FLOAT or t == T_BIGNUM'#10,
    '  return 0'#10'end'#10#10'def rt_is_int(v)'#10'  t = rb_type(v)'#10'  return 1 if t == T_FIXNUM or t == T_BIGNUM'#10'  return 0'#10'end'#10#10'def rt_coerce_fail(a, b, op)'#10'  if rt_is_num(a) != 0 and rb_respond_to_raw(b, :coerce) != 0'#10'    p = rb_funcall1(b, :coerce, a)'#10'    return rb',
    '_funcall1(rb_ary_entry(p, 0), op, rb_ary_entry(p, 1))'#10'  end'#10'  s = rb_str_lit("", 0)'#10'  t = rb_type(b)'#10'  if t == T_NIL'#10'    rb_str_cats(s, "nil")'#10'  elsif t == T_STRING'#10'    rb_str_cats(s, "String")'#10'  else'#10'    rb_str_cat_str(s, rb_class_path(rb_class_of(b',
    ')))'#10'  end'#10'  if op == :+ or op == :- or op == :* or op == :/ or op == :% or op == :**'#10'    rb_str_cats(s, " can''t be coerced into ")'#10'    rb_str_cat_str(s, rb_class_path(rb_class_of(a)))'#10'    rb_raise_str($__cTypeError, s)'#10'  end'#10'  s2 = rb_str_lit("compar',
    'ison of ", 14)'#10'  rb_str_cat_str(s2, rb_class_path(rb_class_of(a)))'#10'  rb_str_cats(s2, " with ")'#10'  if t == T_NIL or t == T_FIXNUM or t == T_FLOAT'#10'    rb_str_cat_str(s2, rb_inspect(b))'#10'  else'#10'    rb_str_cat_str(s2, s)'#10'  end'#10'  rb_str_cats(s2, " failed")'#10,
    '  rb_raise_str($__cArgumentError, s2)'#10'  return 0'#10'end'#10#10'# operation numerique generique : op 1 + 2 - 3 * 4 / 5 % ; 6 <=>'#10'def rt_num_op(a, b, op)'#10'  ta = rb_type(a)'#10'  tb = rb_type(b)'#10'  if (ta == T_FIXNUM or ta == T_BIGNUM) and (tb == T_FIXNUM or tb == T_',
    'BIGNUM)'#10'    if op == 1'#10'      return big_add(big_from(a), big_from(b))'#10'    elsif op == 2'#10'      return big_sub(big_from(a), big_from(b))'#10'    elsif op == 3'#10'      return big_mul(big_from(a), big_from(b))'#10'    elsif op == 4'#10'      return big_divmod(a, b, 0)',
    #10'    elsif op == 5'#10'      return big_divmod(a, b, 1)'#10'    end'#10'    c = rb_op_minus(a, b)'#10'    return 1 if c == 1'#10'    if c & 1 != 0'#10'      return 3 if c > 1'#10'      return -1'#10'    end'#10'    return -1 if peek(c + 8) != 0'#10'    return 3'#10'  end'#10'  x = locals(2)'#10'  y = ',
    'locals(2)'#10'  r = locals(2)'#10'  if (ta == T_FLOAT or tb == T_FLOAT) and rt_num_d(a, x) != 0 and rt_num_d(b, y) != 0'#10'    if op == 1'#10'      fadd(r, x, y)'#10'    elsif op == 2'#10'      fsub(r, x, y)'#10'    elsif op == 3'#10'      fmul(r, x, y)'#10'    elsif op == 4'#10'      fdi',
    'v(r, x, y)'#10'    elsif op == 5'#10'      return rt_flo_mod(x, y)'#10'    else'#10'      return 0 if fisnan(x) != 0 or fisnan(y) != 0'#10'      return rb_fix(fcmp(x, y))'#10'    end'#10'    return rb_float_new(r)'#10'  end'#10'  return 0 if op == 6'#10'  return QUNDEF'#10'end'#10#10'def rt_flo_mod(',
    'x, y)'#10'  r = locals(2)'#10'  q = locals(2)'#10'  z = locals(2)'#10'  fdiv(q, x, y)'#10'  ffloor(q, q)'#10'  fmul(z, q, y)'#10'  fsub(r, x, z)'#10'  return rb_float_new(r)'#10'end'#10#10'def rb_op_plus(a, b)'#10'  if a & b & 1 != 0'#10'    c = b - 1'#10'    r = a + c'#10'    return r if ((a ^ r) & (c ^ r)',
    ') >= 0'#10'    return big_add(big_from_raw(a >> 1), big_from_raw(b >> 1))'#10'  end'#10'  if rt_is_num(a) != 0'#10'    r = rt_num_op(a, b, 1)'#10'    return r if r != QUNDEF'#10'    return rt_coerce_fail(a, b, :+)'#10'  end'#10'  return rb_funcall1(a, :+, b)'#10'end'#10#10'def rb_op_minus(a,',
    ' b)'#10'  if a & b & 1 != 0'#10'    c = b - 1'#10'    r = a - c'#10'    return r if ((a ^ c) & (a ^ r)) >= 0'#10'    return big_sub(big_from_raw(a >> 1), big_from_raw(b >> 1))'#10'  end'#10'  if rt_is_num(a) != 0'#10'    r = rt_num_op(a, b, 2)'#10'    return r if r != QUNDEF'#10'    return',
    ' rt_coerce_fail(a, b, :-)'#10'  end'#10'  return rb_funcall1(a, :-, b)'#10'end'#10#10'def rb_op_mul(a, b)'#10'  if a & b & 1 != 0'#10'    x = a >> 1'#10'    y = b >> 1'#10'    if x < 46340 and x > -46340 and y < 46340 and y > -46340'#10'      return rb_int_from_raw(x * y)'#10'    end'#10'    ret',
    'urn big_mul(big_from_raw(x), big_from_raw(y))'#10'  end'#10'  if rt_is_num(a) != 0'#10'    r = rt_num_op(a, b, 3)'#10'    return r if r != QUNDEF'#10'    return rt_coerce_fail(a, b, :*)'#10'  end'#10'  return rb_funcall1(a, :*, b)'#10'end'#10#10'def rb_op_div(a, b)'#10'  if a & b & 1 != 0'#10'  ',
    '  x = a >> 1'#10'    y = b >> 1'#10'    rb_raise($__cZeroDivisionError, "divided by 0") if y == 0'#10'    q = x / y'#10'    if x % y != 0 and (x < 0) != (y < 0)'#10'      q -= 1'#10'    end'#10'    return rb_int_from_raw(q)'#10'  end'#10'  if rt_is_num(a) != 0'#10'    r = rt_num_op(a, b, 4',
    ')'#10'    return r if r != QUNDEF'#10'    return rt_coerce_fail(a, b, :/)'#10'  end'#10'  return rb_funcall1(a, :/, b)'#10'end'#10#10'def rb_op_mod(a, b)'#10'  if a & b & 1 != 0'#10'    x = a >> 1'#10'    y = b >> 1'#10'    rb_raise($__cZeroDivisionError, "divided by 0") if y == 0'#10'    r = x ',
    '% y'#10'    if r != 0 and (r < 0) != (y < 0)'#10'      r += y'#10'    end'#10'    return r * 2 + 1'#10'  end'#10'  if rt_is_num(a) != 0'#10'    r = rt_num_op(a, b, 5)'#10'    return r if r != QUNDEF'#10'    return rt_coerce_fail(a, b, :%)'#10'  end'#10'  return rb_funcall1(a, :%, b)'#10'end'#10#10'# com',
    'paraison numerique : -1, 0, 1 ; 2 si impossible'#10'def rt_num_cmp(a, b)'#10'  if a & b & 1 != 0'#10'    return -1 if a < b'#10'    return 1 if a > b'#10'    return 0'#10'  end'#10'  if rt_is_num(a) != 0 and rt_is_num(b) != 0'#10'    c = rt_num_op(a, b, 6)'#10'    return 2 if c == 0'#10'  ',
    '  c = c >> 1'#10'    return 1 if c > 1'#10'    return c'#10'  end'#10'  return 2'#10'end'#10#10'def rt_cmp_op(a, b, op, sym)'#10'  if rt_is_num(a) != 0'#10'    c = rt_num_cmp(a, b)'#10'    if c == 2'#10'      if rt_is_num(b) != 0'#10'        return QFALSE'#10'      end'#10'      return rt_coerce_fail(a,',
    ' b, sym)'#10'    end'#10'    return rb_bool(c < 0) if op == 1'#10'    return rb_bool(c <= 0) if op == 2'#10'    return rb_bool(c > 0) if op == 3'#10'    return rb_bool(c >= 0)'#10'  end'#10'  if rb_type(a) == T_STRING and rb_type(b) == T_STRING'#10'    c = rb_str_cmp(a, b)'#10'    retu',
    'rn rb_bool(c < 0) if op == 1'#10'    return rb_bool(c <= 0) if op == 2'#10'    return rb_bool(c > 0) if op == 3'#10'    return rb_bool(c >= 0)'#10'  end'#10'  return rb_funcall1(a, sym, b)'#10'end'#10#10'def rb_op_lt(a, b)'#10'  return rb_bool(a < b) if a & b & 1 != 0'#10'  return rt_cmp',
    '_op(a, b, 1, :<)'#10'end'#10#10'def rb_op_le(a, b)'#10'  return rb_bool(a <= b) if a & b & 1 != 0'#10'  return rt_cmp_op(a, b, 2, :<=)'#10'end'#10#10'def rb_op_gt(a, b)'#10'  return rb_bool(a > b) if a & b & 1 != 0'#10'  return rt_cmp_op(a, b, 3, :>)'#10'end'#10#10'def rb_op_ge(a, b)'#10'  return rb',
    '_bool(a >= b) if a & b & 1 != 0'#10'  return rt_cmp_op(a, b, 4, :>=)'#10'end'#10#10'# egalite brute (0/1)'#10'def rb_equal(a, b)'#10'  return 1 if a == b'#10'  if a & b & 1 != 0'#10'    return 0'#10'  end'#10'  ta = rb_type(a)'#10'  if ta == T_STRING'#10'    return 0 if rb_type(b) != T_STRING'#10'  ',
    '  return rb_str_eq(a, b)'#10'  end'#10'  if ta == T_FIXNUM or ta == T_FLOAT or ta == T_BIGNUM'#10'    return 0 if rt_is_num(b) == 0'#10'    return 1 if rt_num_cmp(a, b) == 0'#10'    return 0'#10'  end'#10'  if ta == T_SYMBOL or ta == T_NIL or ta == T_TRUE or ta == T_FALSE'#10'    r',
    'eturn 0'#10'  end'#10'  return rb_test(rb_funcall1(a, :==, b))'#10'end'#10#10'def rb_op_eq(a, b)'#10'  return rb_bool(rb_equal(a, b))'#10'end'#10#10'def rb_op_ne(a, b)'#10'  return rb_bool(1 - rb_equal(a, b))'#10'end'#10#10'def rb_op_neg(a)'#10'  if a & 1 != 0'#10'    return 2 - a if a != -2147483647'#10'  ',
    '  return big_from_raw(1073741824)'#10'  end'#10'  t = rb_type(a)'#10'  if t == T_FLOAT'#10'    d = locals(2)'#10'    z = locals(2)'#10'    fconst(z, 0)'#10'    fsub(d, z, a + 8)'#10'    return rb_float_new(d)'#10'  end'#10'  return big_neg(a) if t == T_BIGNUM'#10'  return rb_send(a, :-@, 0, 0,',
    ' 0)'#10'end'#10#10'def rb_op_shl(a, b)'#10'  t = rb_type(a)'#10'  if t == T_ARRAY'#10'    return rb_ary_push(a, b)'#10'  end'#10'  if t == T_STRING'#10'    if b & 1 != 0'#10'      rb_str_catc(a, b >> 1)'#10'      return a'#10'    end'#10'    return rb_str_append_obj(a, b) if rb_type(b) == T_STRING'#10' ',
    ' end'#10'  if a & b & 1 != 0'#10'    x = a >> 1'#10'    y = b >> 1'#10'    if y >= 0 and y < 30'#10'      m = 1 << y'#10'      if x < 0'#10'        return rb_int_from_raw(x * m) if x >= FIXMIN / m'#10'      else'#10'        return rb_int_from_raw(x * m) if x <= FIXMAX / m'#10'      end'#10'   ',
    ' end'#10'  end'#10'  return rb_funcall1(a, :<<, b)'#10'end'#10#10'def rb_op_aref(a, i)'#10'  t = rb_type(a)'#10'  if t == T_ARRAY and i & 1 != 0 and peek(a) == $__cArray'#10'    return rb_ary_entry(a, i >> 1)'#10'  end'#10'  if t == T_HASH and peek(a) == $__cHash'#10'    return rb_hash_aref(',
    'a, i)'#10'  end'#10'  return rb_funcall1(a, :[], i)'#10'end'#10#10'def rb_op_aset(a, i, v)'#10'  t = rb_type(a)'#10'  if t == T_ARRAY and i & 1 != 0 and peek(a) == $__cArray'#10'    rb_ary_store(a, i >> 1, v)'#10'    return v'#10'  end'#10'  if t == T_HASH and peek(a) == $__cHash'#10'    rb_hash',
    '_aset(a, i, v)'#10'    return v'#10'  end'#10'  rb_funcall2(a, :[]=, i, v)'#10'  return v'#10'end'#10#10'def rb_op_eqq(p, v)'#10'  t = rb_type(p)'#10'  if t == T_CLASS or t == T_MODULE'#10'    return rb_bool(rb_obj_is_kind(v, p))'#10'  end'#10'  if t == T_FIXNUM or t == T_SYMBOL or t == T_NIL or',
    ' t == T_STRING or t == T_TRUE or t == T_FALSE'#10'    return rb_bool(rb_equal(p, v))'#10'  end'#10'  return rb_funcall1(p, :===, v)'#10'end'#10#10'# ---------------- methodes d''Integer ----------------'#10#10'#!m Integer + m_int_plus'#10'def m_int_plus(slf, argc, argv, blk)'#10'  retur',
    'n rb_op_plus(slf, peek(argv))'#10'end'#10'#!m Integer - m_int_minus'#10'def m_int_minus(slf, argc, argv, blk)'#10'  return rb_op_minus(slf, peek(argv))'#10'end'#10'#!m Integer * m_int_mul'#10'def m_int_mul(slf, argc, argv, blk)'#10'  return rb_op_mul(slf, peek(argv))'#10'end'#10'#!m Intege',
    'r / m_int_div'#10'#!m Integer div m_int_idiv'#10'def m_int_div(slf, argc, argv, blk)'#10'  return rb_op_div(slf, peek(argv))'#10'end'#10'def m_int_idiv(slf, argc, argv, blk)'#10'  r = rb_op_div(slf, peek(argv))'#10'  return rb_send(r, :floor, 0, 0, 0) if rb_type(r) == T_FLOAT'#10' ',
    ' return r'#10'end'#10'#!m Integer % m_int_mod'#10'#!m Integer modulo m_int_mod'#10'def m_int_mod(slf, argc, argv, blk)'#10'  return rb_op_mod(slf, peek(argv))'#10'end'#10'#!m Integer < m_num_lt'#10'#!m Integer <= m_num_le'#10'#!m Integer > m_num_gt'#10'#!m Integer >= m_num_ge'#10'#!m Float < m',
    '_num_lt'#10'#!m Float <= m_num_le'#10'#!m Float > m_num_gt'#10'#!m Float >= m_num_ge'#10'def m_num_lt(slf, argc, argv, blk)'#10'  return rt_cmp_op(slf, peek(argv), 1, :<)'#10'end'#10'def m_num_le(slf, argc, argv, blk)'#10'  return rt_cmp_op(slf, peek(argv), 2, :<=)'#10'end'#10'def m_num_gt',
    '(slf, argc, argv, blk)'#10'  return rt_cmp_op(slf, peek(argv), 3, :>)'#10'end'#10'def m_num_ge(slf, argc, argv, blk)'#10'  return rt_cmp_op(slf, peek(argv), 4, :>=)'#10'end'#10'#!m Integer == m_num_eq'#10'#!m Float == m_num_eq'#10'#!m Integer === m_num_eq'#10'#!m Float === m_num_eq'#10'def',
    ' m_num_eq(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  if rt_is_num(b) == 0'#10'    return QFALSE if rb_type(b) != T_OBJECT'#10'    return rb_funcall1(b, :==, slf)'#10'  end'#10'  return rb_bool(rb_equal(slf, b))'#10'end'#10'#!m Integer <=> m_num_cmp'#10'#!m Float <=> m_num_cmp'#10'def',
    ' m_num_cmp(slf, argc, argv, blk)'#10'  c = rt_num_cmp(slf, peek(argv))'#10'  return 0 if c == 2'#10'  return rb_fix(c)'#10'end'#10'#!m Integer eql? m_num_eql'#10'#!m Float eql? m_num_eql'#10'def m_num_eql(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  return QFALSE if rb_type(b) != r',
    'b_type(slf)'#10'  return rb_bool(rb_equal(slf, b))'#10'end'#10'#!m Integer -@ m_num_neg'#10'#!m Float -@ m_num_neg'#10'def m_num_neg(slf, argc, argv, blk)'#10'  return rb_op_neg(slf)'#10'end'#10'#!m Integer & m_int_and'#10'def m_int_and(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  return s',
    'lf & b if slf & b & 1 != 0'#10'  return rb_send(slf, :__big_and, argc, argv, blk)'#10'end'#10'#!m Integer | m_int_or'#10'def m_int_or(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  return slf | b if slf & b & 1 != 0'#10'  return rb_send(slf, :__big_or, argc, argv, blk)'#10'end'#10'#!',
    'm Integer ^ m_int_xor'#10'def m_int_xor(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  return (slf ^ b) | 1 if slf & b & 1 != 0'#10'  return rb_send(slf, :__big_xor, argc, argv, blk)'#10'end'#10'#!m Integer ~ m_int_not'#10'def m_int_not(slf, argc, argv, blk)'#10'  return rb_op_mi',
    'nus(rb_op_neg(slf), 3)'#10'end'#10'#!m Integer << m_int_shl'#10'def m_int_shl(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  if b & 1 != 0 and b < 0'#10'    return m_int_shr1(slf, rb_op_neg(b))'#10'  end'#10'  r = slf'#10'  n = b >> 1'#10'  while n > 0'#10'    k = n'#10'    k = 16 if k > 16'#10'    ',
    'r = rb_op_mul(r, rb_fix(1 << k))'#10'    n -= k'#10'  end'#10'  return r'#10'end'#10'#!m Integer >> m_int_shr'#10'def m_int_shr(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  if b & 1 != 0 and b < 0'#10'    b = rb_op_neg(b)'#10'    a = locals(1)'#10'    poke(a, b)'#10'    return m_int_shl(slf, 1',
    ', a, 0)'#10'  end'#10'  return m_int_shr1(slf, b)'#10'end'#10'def m_int_shr1(slf, b)'#10'  n = b >> 1'#10'  if slf & 1 != 0'#10'    return 1 if n >= 31 and slf >= 0'#10'    return -1 if n >= 31'#10'    return ((slf >> 1) >> n) * 2 + 1'#10'  end'#10'  r = slf'#10'  while n > 0'#10'    k = n'#10'    k = 16 ',
    'if k > 16'#10'    r = rb_op_div(r, rb_fix(1 << k))'#10'    n -= k'#10'  end'#10'  return r'#10'end'#10'#!m Integer [] m_int_bit'#10'def m_int_bit(slf, argc, argv, blk)'#10'  b = peek(argv) >> 1'#10'  if slf & 1 != 0'#10'    return 1 if b >= 31 and slf >= 0'#10'    return 3 if b >= 31'#10'    retur',
    'n (((slf >> 1) >> b) & 1) * 2 + 1'#10'  end'#10'  return rb_op_mod(m_int_shr1(slf, peek(argv)), 5)'#10'end'#10'#!m Integer to_s m_int_to_s'#10'#!m Integer inspect m_int_to_s'#10'def m_int_to_s(slf, argc, argv, blk)'#10'  base = 10'#10'  base = peek(argv) >> 1 if argc > 0'#10'  if slf &',
    ' 1 != 0'#10'    return rb_fix_to_s(slf >> 1, base)'#10'  end'#10'  return big_to_s(slf) if base == 10'#10'  return rb_send(slf, :__big_to_s, argc, argv, blk)'#10'end'#10'#!m Integer to_i m_self'#10'#!m Integer to_int m_self'#10'#!m Integer floor m_int_round'#10'#!m Integer ceil m_int_r',
    'ound'#10'#!m Integer round m_int_round'#10'#!m Integer truncate m_int_round'#10'def m_self(slf, argc, argv, blk)'#10'  return slf'#10'end'#10'def m_int_round(slf, argc, argv, blk)'#10'  if argc > 0 and peek(argv) < 0'#10'    return rb_send(slf, :__int_round, argc, argv, blk)'#10'  end'#10,
    '  return slf'#10'end'#10'#!m Integer to_f m_int_to_f'#10'def m_int_to_f(slf, argc, argv, blk)'#10'  d = locals(2)'#10'  rt_num_d(slf, d)'#10'  return rb_float_new(d)'#10'end'#10'#!m Integer hash m_int_hash'#10'def m_int_hash(slf, argc, argv, blk)'#10'  return rb_fix(rb_hash_val(slf))'#10'end'#10'#',
    '!m Integer chr m_int_chr'#10'def m_int_chr(slf, argc, argv, blk)'#10'  s = rb_str_lit("", 0)'#10'  rb_str_catc(s, slf >> 1)'#10'  return s'#10'end'#10'#!m Integer size m_int_size'#10'def m_int_size(slf, argc, argv, blk)'#10'  return 9'#10'end'#10'#!m Integer coerce m_num_coerce'#10'#!m Float c',
    'oerce m_num_coerce'#10'def m_num_coerce(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  if rb_type(slf) == T_FLOAT or rb_type(b) == T_FLOAT'#10'    d = locals(2)'#10'    a = rb_ary_new_from(0, 0)'#10'    rt_num_d(b, d)'#10'    rb_ary_push(a, rb_float_new(d))'#10'    rt_num_d(slf, ',
    'd)'#10'    rb_ary_push(a, rb_float_new(d))'#10'    return a'#10'  end'#10'  a = rb_ary_new_from(0, 0)'#10'  rb_ary_push(a, b)'#10'  rb_ary_push(a, slf)'#10'  return a'#10'end'#10'#!m Integer fdiv m_num_fdiv'#10'#!m Float fdiv m_num_fdiv'#10'def m_num_fdiv(slf, argc, argv, blk)'#10'  x = locals(2)'#10,
    '  y = locals(2)'#10'  rt_num_d(slf, x)'#10'  rt_num_d(peek(argv), y)'#10'  fdiv(x, x, y)'#10'  return rb_float_new(x)'#10'end'#10#10'# ---------------- methodes de Float ----------------'#10#10'#!m Float + m_flo_plus'#10'#!m Float - m_flo_minus'#10'#!m Float * m_flo_mul'#10'#!m Float / m_flo_d',
    'iv'#10'#!m Float % m_flo_mod'#10'#!m Float modulo m_flo_mod'#10'def m_flo_plus(slf, argc, argv, blk)'#10'  return rb_op_plus(slf, peek(argv))'#10'end'#10'def m_flo_minus(slf, argc, argv, blk)'#10'  return rb_op_minus(slf, peek(argv))'#10'end'#10'def m_flo_mul(slf, argc, argv, blk)'#10'  re',
    'turn rb_op_mul(slf, peek(argv))'#10'end'#10'def m_flo_div(slf, argc, argv, blk)'#10'  return rb_op_div(slf, peek(argv))'#10'end'#10'def m_flo_mod(slf, argc, argv, blk)'#10'  return rb_op_mod(slf, peek(argv))'#10'end'#10#10'# x ** y en double (exposant entier : multiplications exactes',
    ')'#10'def rt_pow_d(r, x, y)'#10'  t = locals(2)'#10'  b = locals(2)'#10'  ftrunc(t, y)'#10'  if fcmp(t, y) == 0 and fcmp(t, fconst_hi()) < 0 and fcmp(t, fconst_lo()) > 0'#10'    n = f2i(t)'#10'    neg = 0'#10'    if n < 0'#10'      neg = 1'#10'      n = -n'#10'    end'#10'    fconst(r, 1)'#10'    fmov',
    '(b, x)'#10'    while n > 0'#10'      fmul(r, r, b) if n & 1 != 0'#10'      fmul(b, b, b)'#10'      n = n >> 1'#10'    end'#10'    if neg != 0'#10'      fconst(t, 1)'#10'      fdiv(r, t, r)'#10'    end'#10'    return 0'#10'  end'#10'  fconst(t, 0)'#10'  if fcmp(x, t) == 0'#10'    fconst(r, 0)'#10'    return 0'#10,
    '  end'#10'  flog(t, x)'#10'  fmul(t, t, y)'#10'  fexp(r, t)'#10'  return 0'#10'end'#10#10'def fconst_hi'#10'  return $__fhi'#10'end'#10'def fconst_lo'#10'  return $__flo'#10'end'#10#10'#!m Float ** m_flo_pow'#10'def m_flo_pow(slf, argc, argv, blk)'#10'  x = locals(2)'#10'  y = locals(2)'#10'  r = locals(2)'#10'  rt_num_d',
    '(slf, x)'#10'  if rt_num_d(peek(argv), y) == 0'#10'    return rt_coerce_fail(slf, peek(argv), :**)'#10'  end'#10'  rt_pow_d(r, x, y)'#10'  return rb_float_new(r)'#10'end'#10'#!m Float to_s m_flo_to_s'#10'#!m Float inspect m_flo_to_s'#10'def m_flo_to_s(slf, argc, argv, blk)'#10'  return rt_',
    'flo_to_s(slf)'#10'end'#10'#!m Float nan? m_flo_nan'#10'def m_flo_nan(slf, argc, argv, blk)'#10'  return rb_bool(fisnan(slf + 8))'#10'end'#10'#!m Float infinite? m_flo_inf'#10'def m_flo_inf(slf, argc, argv, blk)'#10'  hi = peek(slf + 12)'#10'  if (hi & 2147483647) == 2146435072 and peek',
    '(slf + 8) == 0'#10'    return -1 if hi < 0'#10'    return 3'#10'  end'#10'  return 0'#10'end'#10'#!m Float finite? m_flo_finite'#10'def m_flo_finite(slf, argc, argv, blk)'#10'  return rb_bool(((peek(slf + 12) >> 20) & 2047) != 2047)'#10'end'#10'#!m Float hash m_flo_hash'#10'def m_flo_hash(slf,',
    ' argc, argv, blk)'#10'  return rb_fix(rb_hash_val(slf))'#10'end'#10'#!m Float to_f m_self'#10'#!m Float abs m_flo_abs'#10'#!m Float magnitude m_flo_abs'#10'def m_flo_abs(slf, argc, argv, blk)'#10'  d = locals(2)'#10'  fabs(d, slf + 8)'#10'  return rb_float_new(d)'#10'end'#10#10'# double -> Integ',
    'er (valeur deja entiere)'#10'def rt_d_to_int(d)'#10'  t = locals(2)'#10'  if fisnan(d) != 0'#10'    rb_raise($__cFloatDomainError, "NaN")'#10'  end'#10'  fabs(t, d)'#10'  if fcmp(t, $__f1e9) < 0'#10'    return rb_int_from_raw(f2i(d))'#10'  end'#10'  if ((peek(d + 4) >> 20) & 2047) == 2047'#10,
    '    if peek(d + 4) < 0'#10'      rb_raise($__cFloatDomainError, "-Infinity")'#10'    end'#10'    rb_raise($__cFloatDomainError, "Infinity")'#10'  end'#10'  return rb_send(rb_float_new(d), :__big_int, 0, 0, 0)'#10'end'#10#10'#!m Float to_i m_flo_to_i'#10'#!m Float to_int m_flo_to_i'#10'#!',
    'm Float truncate m_flo_to_i'#10'def m_flo_to_i(slf, argc, argv, blk)'#10'  return rb_send(slf, :__round_digits, 2, rt_args2(argv, argc, :truncate), 0) if argc > 0'#10'  d = locals(2)'#10'  ftrunc(d, slf + 8)'#10'  return rt_d_to_int(d)'#10'end'#10'#!m Float floor m_flo_floor'#10'de',
    'f m_flo_floor(slf, argc, argv, blk)'#10'  return rb_send(slf, :__round_digits, 2, rt_args2(argv, argc, :floor), 0) if argc > 0'#10'  d = locals(2)'#10'  ffloor(d, slf + 8)'#10'  return rt_d_to_int(d)'#10'end'#10'#!m Float ceil m_flo_ceil'#10'def m_flo_ceil(slf, argc, argv, blk)',
    #10'  return rb_send(slf, :__round_digits, 2, rt_args2(argv, argc, :ceil), 0) if argc > 0'#10'  d = locals(2)'#10'  fceil(d, slf + 8)'#10'  return rt_d_to_int(d)'#10'end'#10'#!m Float round m_flo_round'#10'def m_flo_round(slf, argc, argv, blk)'#10'  if argc > 0'#10'    return rb_send(',
    'slf, :__round_digits, 2, rt_args2(argv, argc, :round), 0) if peek(argv) & 1 != 0'#10'  end'#10'  d = locals(2)'#10'  rt_round_d(d, slf + 8)'#10'  return rt_d_to_int(d)'#10'end'#10#10'def rt_args2(argv, argc, sym)'#10'  a = alloc(8)'#10'  poke(a, peek(argv))'#10'  poke(a + 4, sym)'#10'  retur',
    'n a'#10'end'#10#10'# arrondi au plus proche, moitie loin de zero'#10'def rt_round_d(r, x)'#10'  t = locals(2)'#10'  h = locals(2)'#10'  ftrunc(r, x)'#10'  fsub(t, x, r)'#10'  fabs(t, t)'#10'  fconst(h, 0.5)'#10'  if fcmp(t, h) >= 0'#10'    fconst(h, 1)'#10'    z = locals(2)'#10'    fconst(z, 0)'#10'    if f',
    'cmp(x, z) < 0'#10'      fsub(r, r, h)'#10'    else'#10'      fadd(r, r, h)'#10'    end'#10'  end'#10'  return 0'#10'end'#10#10'#!m Float zero? m_flo_zero'#10'def m_flo_zero(slf, argc, argv, blk)'#10'  z = locals(2)'#10'  fconst(z, 0)'#10'  return rb_bool(fcmp(slf + 8, z) == 0 && fisnan(slf + 8) == 0',
    ')'#10'end'#10#10'# composantes exactes : [signe, mantisse (Integer), exposant] avec x = m * 2**e'#10'#!m Float __parts m_flo_parts'#10'def m_flo_parts(slf, argc, argv, blk)'#10'  lo = peek(slf + 8)'#10'  hi = peek(slf + 12)'#10'  e = (hi >> 20) & 2047'#10'  mh = hi & 1048575'#10'  if e =',
    '= 0'#10'    e = -1074'#10'  else'#10'    mh = mh | 1048576'#10'    e = e - 1075'#10'  end'#10'  m = rb_fix(mh)'#10'  m = rb_op_mul(m, rb_fix(65536))'#10'  m = rb_op_plus(m, rb_fix((lo >> 16) & 65535))'#10'  m = rb_op_mul(m, rb_fix(65536))'#10'  m = rb_op_plus(m, rb_fix(lo & 65535))'#10'  a = r',
    'b_ary_new_from(0, 0)'#10'  if hi < 0'#10'    rb_ary_push(a, 3)'#10'  else'#10'    rb_ary_push(a, 1)'#10'  end'#10'  rb_ary_push(a, m)'#10'  rb_ary_push(a, rb_fix(e))'#10'  return a'#10'end'#10#10'# Float de (mantisse Integer, exposant) : m * 2**e en double'#10'#!m Float __ldexp m_flo_ldexp s'#10'def',
    ' m_flo_ldexp(slf, argc, argv, blk)'#10'  d = locals(2)'#10'  t = locals(2)'#10'  rt_num_d(peek(argv), d)'#10'  e = peek(argv + 4) >> 1'#10'  fconst(t, 2)'#10'  if e < 0'#10'    fconst(t, 0.5)'#10'    e = -e'#10'  end'#10'  while e > 0'#10'    fmul(d, d, t)'#10'    e -= 1'#10'  end'#10'  return rb_float_ne',
    'w(d)'#10'end'#10#10'# ---------------- Math ----------------'#10#10'def rt_math_arg(argv, i, d)'#10'  if rt_num_d(peek(argv + 4 * i), d) == 0'#10'    rb_raise($__cTypeError, "can''t convert into Float")'#10'  end'#10'  return 0'#10'end'#10#10'def rt_math1(argv, op)'#10'  x = locals(2)'#10'  r = local',
    's(2)'#10'  t = locals(2)'#10'  rt_math_arg(argv, 0, x)'#10'  fconst(t, 0)'#10'  if op == 1'#10'    if fcmp(x, t) < 0'#10'      rb_raise($__cMathDomainError, "Numerical argument is out of domain - \"sqrt\"")'#10'    end'#10'    fsqrt(r, x)'#10'  elsif op == 2'#10'    fsin(r, x)'#10'  elsif op =',
    '= 3'#10'    fcos(r, x)'#10'  elsif op == 4'#10'    ftan(r, x)'#10'  elsif op == 5'#10'    fatan(r, x)'#10'  elsif op == 6'#10'    fexp(r, x)'#10'  elsif op == 7 or op == 8 or op == 9'#10'    if fcmp(x, t) < 0'#10'      rb_raise($__cMathDomainError, "Numerical argument is out of domain - \"',
    'log\"")'#10'    end'#10'    flog(r, x)'#10'    if op == 8'#10'      fconst(t, 2)'#10'      flog(t, t)'#10'      fdiv(r, r, t)'#10'      rt_fix_exact(r, x, 2)'#10'    elsif op == 9'#10'      fconst(t, 10)'#10'      flog(t, t)'#10'      fdiv(r, r, t)'#10'      rt_fix_exact(r, x, 10)'#10'    end'#10'  elsif ',
    'op == 10'#10'    fmul(t, x, x)'#10'    fconst(r, 1)'#10'    fsub(t, r, t)'#10'    fsqrt(t, t)'#10'    fatan2(r, x, t)'#10'  elsif op == 11'#10'    fmul(t, x, x)'#10'    fconst(r, 1)'#10'    fsub(t, r, t)'#10'    fsqrt(t, t)'#10'    fatan2(r, t, x)'#10'  elsif op == 12'#10'    fabs(t, x)'#10'    flog(t, t)',
    #10'    fconst(r, 3)'#10'    fdiv(t, t, r)'#10'    fexp(r, t)'#10'    # correction : arrondi si le cube est exact'#10'    rt_round_d(t, r)'#10'    u = locals(2)'#10'    fmul(u, t, t)'#10'    fmul(u, u, t)'#10'    v = locals(2)'#10'    fabs(v, x)'#10'    fmov(r, t) if fcmp(u, v) == 0'#10'    fcons',
    't(t, 0)'#10'    if fcmp(x, t) < 0'#10'      fsub(r, t, r)'#10'    end'#10'  elsif op == 13'#10'    fexp(r, x)'#10'    fconst(t, 0)'#10'    fsub(t, t, x)'#10'    fexp(t, t)'#10'    fsub(r, r, t)'#10'    fconst(t, 2)'#10'    fdiv(r, r, t)'#10'  elsif op == 14'#10'    fexp(r, x)'#10'    fconst(t, 0)'#10'    fsub',
    '(t, t, x)'#10'    fexp(t, t)'#10'    fadd(r, r, t)'#10'    fconst(t, 2)'#10'    fdiv(r, r, t)'#10'  elsif op == 15'#10'    fconst(t, 2)'#10'    fmul(t, t, x)'#10'    fexp(t, t)'#10'    fconst(r, 1)'#10'    w = locals(2)'#10'    fsub(w, t, r)'#10'    fadd(t, t, r)'#10'    fdiv(r, w, t)'#10'  end'#10'  return r',
    'b_float_new(r)'#10'end'#10#10'# log2 / log10 : resultat entier exact si b ** n == x'#10'def rt_fix_exact(r, x, b)'#10'  t = locals(2)'#10'  rt_round_d(t, r)'#10'  n = f2i(t)'#10'  return 0 if n > 300 or n < -300'#10'  u = locals(2)'#10'  k = locals(2)'#10'  i2f(k, b)'#10'  i2f(u, n)'#10'  p = locals',
    '(2)'#10'  rt_pow_d(p, k, u)'#10'  fmov(r, t) if fcmp(p, x) == 0'#10'  return 0'#10'end'#10#10'#!m Math sqrt m_math_sqrt s'#10'#!m Math sin m_math_sin s'#10'#!m Math cos m_math_cos s'#10'#!m Math tan m_math_tan s'#10'#!m Math atan m_math_atan s'#10'#!m Math exp m_math_exp s'#10'#!m Math log m_mat',
    'h_log s'#10'#!m Math log2 m_math_log2 s'#10'#!m Math log10 m_math_log10 s'#10'#!m Math asin m_math_asin s'#10'#!m Math acos m_math_acos s'#10'#!m Math cbrt m_math_cbrt s'#10'#!m Math sinh m_math_sinh s'#10'#!m Math cosh m_math_cosh s'#10'#!m Math tanh m_math_tanh s'#10'#!m Math atan2 m',
    '_math_atan2 s'#10'#!m Math hypot m_math_hypot s'#10'#!m Math pow m_math_pow s'#10'def m_math_sqrt(slf, argc, argv, blk)'#10'  return rt_math1(argv, 1)'#10'end'#10'def m_math_sin(slf, argc, argv, blk)'#10'  return rt_math1(argv, 2)'#10'end'#10'def m_math_cos(slf, argc, argv, blk)'#10'  retu',
    'rn rt_math1(argv, 3)'#10'end'#10'def m_math_tan(slf, argc, argv, blk)'#10'  return rt_math1(argv, 4)'#10'end'#10'def m_math_atan(slf, argc, argv, blk)'#10'  return rt_math1(argv, 5)'#10'end'#10'def m_math_exp(slf, argc, argv, blk)'#10'  return rt_math1(argv, 6)'#10'end'#10'def m_math_log(slf, ',
    'argc, argv, blk)'#10'  if argc > 1'#10'    r = rt_math1(argv, 7)'#10'    b = rt_math1(argv + 4, 7)'#10'    return rb_op_div(r, b)'#10'  end'#10'  return rt_math1(argv, 7)'#10'end'#10'def m_math_log2(slf, argc, argv, blk)'#10'  return rt_math1(argv, 8)'#10'end'#10'def m_math_log10(slf, argc, ar',
    'gv, blk)'#10'  return rt_math1(argv, 9)'#10'end'#10'def m_math_asin(slf, argc, argv, blk)'#10'  return rt_math1(argv, 10)'#10'end'#10'def m_math_acos(slf, argc, argv, blk)'#10'  return rt_math1(argv, 11)'#10'end'#10'def m_math_cbrt(slf, argc, argv, blk)'#10'  return rt_math1(argv, 12)'#10'end'#10,
    'def m_math_sinh(slf, argc, argv, blk)'#10'  return rt_math1(argv, 13)'#10'end'#10'def m_math_cosh(slf, argc, argv, blk)'#10'  return rt_math1(argv, 14)'#10'end'#10'def m_math_tanh(slf, argc, argv, blk)'#10'  return rt_math1(argv, 15)'#10'end'#10'def m_math_atan2(slf, argc, argv, blk)'#10' ',
    ' x = locals(2)'#10'  y = locals(2)'#10'  r = locals(2)'#10'  rt_math_arg(argv, 0, y)'#10'  rt_math_arg(argv, 1, x)'#10'  fatan2(r, y, x)'#10'  return rb_float_new(r)'#10'end'#10'def m_math_hypot(slf, argc, argv, blk)'#10'  x = locals(2)'#10'  y = locals(2)'#10'  rt_math_arg(argv, 0, x)'#10'  rt_ma',
    'th_arg(argv, 1, y)'#10'  fmul(x, x, x)'#10'  fmul(y, y, y)'#10'  fadd(x, x, y)'#10'  fsqrt(x, x)'#10'  return rb_float_new(x)'#10'end'#10'def m_math_pow(slf, argc, argv, blk)'#10'  x = locals(2)'#10'  y = locals(2)'#10'  r = locals(2)'#10'  rt_math_arg(argv, 0, x)'#10'  rt_math_arg(argv, 1, y)'#10'  r',
    't_pow_d(r, x, y)'#10'  return rb_float_new(r)'#10'end'#10'# ---------------- tableaux (Array) ----------------'#10'# [classe][T_ARRAY][longueur][capacite][adresse des elements]'#10#10'def rb_ary_alloc(klass, cap)'#10'  cap = 3 if cap < 3'#10'#IF DOS'#10'  t = (4 * cap + 35) & -16'#10'#EL',
    'SE'#10'  t = (4 * cap + 27) & -8'#10'#END'#10'  a = alloc(t)'#10'  poke(a, klass)'#10'  poke(a + 4, T_ARRAY)'#10'  poke(a + 12, (t - 20) >> 2)'#10'  poke(a + 16, a + 20)'#10'  return a'#10'end'#10#10'def rb_ary_new_from(n, p)'#10'  a = rb_ary_alloc($__cArray, n)'#10'  memmove(peek(a + 16), p, 4 * n)',
    ' if n > 0 and p != 0'#10'  poke(a + 8, n)'#10'  return a'#10'end'#10#10'def rb_ary_new'#10'  return rb_ary_alloc($__cArray, 4)'#10'end'#10#10'def rb_ary_need(a, n)'#10'  cap = peek(a + 12)'#10'  if n > cap'#10'    nc = cap * 2'#10'    nc = n if nc < n'#10'    np = alloc(4 * nc)'#10'    memmove(np, peek(a ',
    '+ 16), 4 * peek(a + 8)) if peek(a + 8) > 0'#10'    poke(a + 16, np)'#10'    poke(a + 12, nc)'#10'  end'#10'  return 0'#10'end'#10#10'def rb_ary_push(a, v)'#10'  n = peek(a + 8)'#10'  rb_ary_need(a, n + 1) if n >= peek(a + 12)'#10'  poke(peek(a + 16) + 4 * n, v)'#10'  poke(a + 8, n + 1)'#10'  ret',
    'urn a'#10'end'#10#10'def rb_ary_len(a)'#10'  return peek(a + 8)'#10'end'#10#10'def rb_ary_entry(a, i)'#10'  n = peek(a + 8)'#10'  i += n if i < 0'#10'  return 0 if i < 0 or i >= n'#10'  return peek(peek(a + 16) + 4 * i)'#10'end'#10#10'def rb_ary_store(a, i, v)'#10'  n = peek(a + 8)'#10'  if i < 0'#10'    i += n',
    #10'    if i < 0'#10'      s = rb_str_lit("index ", 6)'#10'      rb_str_cat_str(s, rb_fix_to_s(i - n, 10))'#10'      rb_str_cats(s, " too small for array; minimum: -")'#10'      rb_str_cat_str(s, rb_fix_to_s(n, 10))'#10'      rb_raise_str($__cIndexError, s)'#10'    end'#10'  end'#10' ',
    ' if i >= n'#10'    rb_ary_need(a, i + 1)'#10'    memset(peek(a + 16) + 4 * n, 0, 4 * (i - n)) if i > n'#10'    poke(a + 8, i + 1)'#10'  end'#10'  poke(peek(a + 16) + 4 * i, v)'#10'  return v'#10'end'#10#10'def rb_ary_dup(a)'#10'  return rb_ary_new_from(peek(a + 8), peek(a + 16))'#10'end'#10#10'def',
    ' rb_ary_concat(a, b)'#10'  n = peek(a + 8)'#10'  m = peek(b + 8)'#10'  if m > 0'#10'    rb_ary_need(a, n + m)'#10'    memmove(peek(a + 16) + 4 * n, peek(b + 16), 4 * m)'#10'    poke(a + 8, n + m)'#10'  end'#10'  return a'#10'end'#10#10'def rb_splat_to_ary(v)'#10'  t = rb_type(v)'#10'  return v if t ',
    '== T_ARRAY'#10'  return rb_ary_new if t == T_NIL'#10'  if t == T_HASH or t == T_RANGE or rb_respond_to_raw(v, :to_a) != 0'#10'    r = rb_send(v, :to_a, 0, 0, 0)'#10'    return r if rb_type(r) == T_ARRAY'#10'  end'#10'  a = rb_ary_new'#10'  rb_ary_push(a, v)'#10'  return a'#10'end'#10#10'def ',
    'rb_ary_concat_splat(a, v)'#10'  return rb_ary_concat(a, rb_splat_to_ary(v))'#10'end'#10#10'def rb_masgn_ary(v)'#10'  t = rb_type(v)'#10'  return v if t == T_ARRAY'#10'  if t == T_OBJECT and rb_respond_to_raw(v, :to_ary) != 0'#10'    r = rb_send(v, :to_ary, 0, 0, 0)'#10'    return r i',
    'f rb_type(r) == T_ARRAY'#10'  end'#10'  a = rb_ary_new'#10'  rb_ary_push(a, v)'#10'  return a'#10'end'#10#10'def rb_ary_rest(a, k, nafter)'#10'  n = peek(a + 8) - k - nafter'#10'  return rb_ary_new if n <= 0'#10'  return rb_ary_new_from(n, peek(a + 16) + 4 * k)'#10'end'#10#10'def rb_for_ary(v)'#10'  r',
    'eturn v if rb_type(v) == T_ARRAY'#10'  return rb_send(v, :to_a, 0, 0, 0)'#10'end'#10#10'def rb_case_splat(arr, subj)'#10'  a = rb_splat_to_ary(arr)'#10'  n = peek(a + 8)'#10'  i = 0'#10'  while i < n'#10'    x = peek(peek(a + 16) + 4 * i)'#10'    if subj == QUNDEF'#10'      return QTRUE if r',
    'b_test(x) != 0'#10'    else'#10'      return QTRUE if rb_test(rb_op_eqq(x, subj)) != 0'#10'    end'#10'    i += 1'#10'  end'#10'  return QFALSE'#10'end'#10#10'def rt_argn(argc, argv, i)'#10'  return 0 if i >= argc'#10'  return peek(argv + 4 * i)'#10'end'#10#10'def rt_toint(v)'#10'  return v >> 1 if v & 1 ',
    '!= 0'#10'  t = rb_type(v)'#10'  if t == T_FLOAT'#10'    d = locals(2)'#10'    ftrunc(d, v + 8)'#10'    return f2i(d)'#10'  end'#10'  if t == T_NIL'#10'    rb_raise($__cTypeError, "no implicit conversion from nil to integer")'#10'  end'#10'  if t == T_BIGNUM'#10'    rb_raise($__cRangeError, "bi',
    'gnum too big to convert into `long''")'#10'  end'#10'  if rb_respond_to_raw(v, :to_int) != 0'#10'    r = rb_send(v, :to_int, 0, 0, 0)'#10'    return r >> 1 if r & 1 != 0'#10'  end'#10'  s = rb_str_lit("no implicit conversion of ", 26)'#10'  rb_str_cat_str(s, rb_class_path(rb_cla',
    'ss_of(v)))'#10'  rb_str_cats(s, " into Integer")'#10'  rb_raise_str($__cTypeError, s)'#10'  return 0'#10'end'#10#10'# debut et longueur d''un intervalle sur une sequence de longueur n ;'#10'# rend 0 si hors limites (resultat en se[0], se[1])'#10'def rt_range_beg_len(r, n, se)'#10'  b ',
    '= peek(r + 8)'#10'  e = peek(r + 12)'#10'  if b == 0'#10'    b = 0'#10'  else'#10'    b = rt_toint(b)'#10'  end'#10'  if e == 0'#10'    e = n'#10'    ex = 1'#10'  else'#10'    e = rt_toint(e)'#10'    ex = peek(r + 16)'#10'  end'#10'  b += n if b < 0'#10'  e += n if e < 0'#10'  return 0 if b < 0 or b > n'#10'  e += 1 ',
    'if ex == 0'#10'  e = n if e > n'#10'  len = e - b'#10'  len = 0 if len < 0'#10'  poke(se, b)'#10'  poke(se + 4, len)'#10'  return 1'#10'end'#10#10'#!m Array initialize m_ary_init'#10'def m_ary_init(slf, argc, argv, blk)'#10'  poke(slf + 8, 0)'#10'  return 0 if argc == 0'#10'  x = peek(argv)'#10'  if rb_',
    'type(x) == T_ARRAY'#10'    rb_ary_concat(slf, x)'#10'    return 0'#10'  end'#10'  n = rt_toint(x)'#10'  rb_raise($__cArgumentError, "negative array size") if n < 0'#10'  v = rt_argn(argc, argv, 1)'#10'  i = 0'#10'  while i < n'#10'    if blk != 0'#10'      a = locals(1)'#10'      poke(a, rb_fi',
    'x(i))'#10'      rb_ary_push(slf, rb_yield(blk, 1, a))'#10'    else'#10'      rb_ary_push(slf, v)'#10'    end'#10'    i += 1'#10'  end'#10'  return 0'#10'end'#10#10'#!m Array length m_ary_len'#10'#!m Array size m_ary_len'#10'def m_ary_len(slf, argc, argv, blk)'#10'  return rb_fix(peek(slf + 8))'#10'end'#10#10,
    '#!m Array empty? m_ary_empty'#10'def m_ary_empty(slf, argc, argv, blk)'#10'  return rb_bool(peek(slf + 8) == 0)'#10'end'#10#10'def rt_ary_sub(slf, b, len)'#10'  n = peek(slf + 8)'#10'  return 0 if b > n or len < 0'#10'  len = n - b if b + len > n'#10'  r = rb_ary_alloc($__cArray, len',
    ')'#10'  memmove(peek(r + 16), peek(slf + 16) + 4 * b, 4 * len) if len > 0'#10'  poke(r + 8, len)'#10'  return r'#10'end'#10#10'#!m Array [] m_ary_aref'#10'#!m Array slice m_ary_aref'#10'def m_ary_aref(slf, argc, argv, blk)'#10'  x = peek(argv)'#10'  n = peek(slf + 8)'#10'  if argc == 2'#10'    b',
    ' = rt_toint(x)'#10'    b += n if b < 0'#10'    return 0 if b < 0'#10'    return rt_ary_sub(slf, b, rt_toint(peek(argv + 4)))'#10'  end'#10'  if x & 1 != 0'#10'    return rb_ary_entry(slf, x >> 1)'#10'  end'#10'  if rb_type(x) == T_RANGE'#10'    se = locals(2)'#10'    return 0 if rt_range_b',
    'eg_len(x, n, se) == 0'#10'    return rt_ary_sub(slf, peek(se), peek(se + 4))'#10'  end'#10'  return rb_ary_entry(slf, rt_toint(x))'#10'end'#10#10'#!m Array at m_ary_at'#10'def m_ary_at(slf, argc, argv, blk)'#10'  return rb_ary_entry(slf, rt_toint(peek(argv)))'#10'end'#10#10'# remplace slf[',
    'b, len] par les elements de v (tableau ou valeur)'#10'def rt_ary_splice(slf, b, len, v)'#10'  n = peek(slf + 8)'#10'  if b > n'#10'    rb_ary_store(slf, b - 1, 0) if b > 0'#10'    n = peek(slf + 8)'#10'  end'#10'  len = n - b if b + len > n'#10'  len = 0 if len < 0'#10'  if rb_type(v) ',
    '== T_ARRAY'#10'    m = peek(v + 8)'#10'    src = peek(v + 16)'#10'  else'#10'    m = 1'#10'    src = locals(1)'#10'    poke(src, v)'#10'  end'#10'  tmp = alloc(4 * m + 4)'#10'  memmove(tmp, src, 4 * m) if m > 0'#10'  nn = n - len + m'#10'  rb_ary_need(slf, nn)'#10'  p = peek(slf + 16)'#10'  memmove(p ',
    '+ 4 * (b + m), p + 4 * (b + len), 4 * (n - b - len)) if n - b - len > 0'#10'  memmove(p + 4 * b, tmp, 4 * m) if m > 0'#10'  poke(slf + 8, nn)'#10'  return 0'#10'end'#10#10'#!m Array []= m_ary_aset'#10'def m_ary_aset(slf, argc, argv, blk)'#10'  rt_frz_check(slf) if $__frzn != 0'#10'  ',
    'x = peek(argv)'#10'  n = peek(slf + 8)'#10'  if argc == 3'#10'    b = rt_toint(x)'#10'    if b < 0'#10'      b += n'#10'      rb_raise($__cIndexError, "index out of array") if b < 0'#10'    end'#10'    rt_ary_splice(slf, b, rt_toint(peek(argv + 4)), peek(argv + 8))'#10'    return peek(',
    'argv + 8)'#10'  end'#10'  if rb_type(x) == T_RANGE'#10'    se = locals(2)'#10'    b = rt_toint(peek(x + 8))'#10'    b += n if b < 0'#10'    rb_raise($__cRangeError, "range out of array") if b < 0'#10'    if rt_range_beg_len(x, n, se) == 0'#10'      rt_ary_splice(slf, b, 0, peek(arg',
    'v + 4))'#10'    else'#10'      rt_ary_splice(slf, peek(se), peek(se + 4), peek(argv + 4))'#10'    end'#10'    return peek(argv + 4)'#10'  end'#10'  rb_ary_store(slf, rt_toint(x), peek(argv + 4))'#10'  return peek(argv + 4)'#10'end'#10#10'#!m Array push m_ary_push'#10'#!m Array append m_ary_p',
    'ush'#10'def m_ary_push(slf, argc, argv, blk)'#10'  rt_frz_check(slf) if $__frzn != 0'#10'  i = 0'#10'  while i < argc'#10'    rb_ary_push(slf, peek(argv + 4 * i))'#10'    i += 1'#10'  end'#10'  return slf'#10'end'#10#10'#!m Array << m_ary_shl'#10'def m_ary_shl(slf, argc, argv, blk)'#10'  rt_frz_chec',
    'k(slf) if $__frzn != 0'#10'  return rb_ary_push(slf, peek(argv))'#10'end'#10#10'#!m Array pop m_ary_pop'#10'def m_ary_pop(slf, argc, argv, blk)'#10'  n = peek(slf + 8)'#10'  if argc > 0'#10'    k = rt_toint(peek(argv))'#10'    k = n if k > n'#10'    r = rt_ary_sub(slf, n - k, k)'#10'    poke',
    '(slf + 8, n - k)'#10'    return r'#10'  end'#10'  return 0 if n == 0'#10'  poke(slf + 8, n - 1)'#10'  return peek(peek(slf + 16) + 4 * (n - 1))'#10'end'#10#10'#!m Array shift m_ary_shift'#10'def m_ary_shift(slf, argc, argv, blk)'#10'  n = peek(slf + 8)'#10'  k = 1'#10'  k = rt_toint(peek(argv)) ',
    'if argc > 0'#10'  k = n if k > n'#10'  r = rt_ary_sub(slf, 0, k)'#10'  p = peek(slf + 16)'#10'  memmove(p, p + 4 * k, 4 * (n - k)) if n - k > 0'#10'  poke(slf + 8, n - k)'#10'  return r if argc > 0'#10'  return 0 if k == 0'#10'  return peek(peek(r + 16))'#10'end'#10#10'#!m Array unshift m_ar',
    'y_unshift'#10'#!m Array prepend m_ary_unshift'#10'def m_ary_unshift(slf, argc, argv, blk)'#10'  a = rb_ary_new_from(argc, argv)'#10'  rt_ary_splice(slf, 0, 0, a)'#10'  return slf'#10'end'#10#10'#!m Array insert m_ary_insert'#10'def m_ary_insert(slf, argc, argv, blk)'#10'  i = rt_toint(pe',
    'ek(argv))'#10'  n = peek(slf + 8)'#10'  i += n + 1 if i < 0'#10'  rt_ary_splice(slf, i, 0, rb_ary_new_from(argc - 1, argv + 4))'#10'  return slf'#10'end'#10#10'#!m Array concat m_ary_concat'#10'def m_ary_concat(slf, argc, argv, blk)'#10'  i = 0'#10'  while i < argc'#10'    rb_ary_concat(slf,',
    ' rb_splat_to_ary(peek(argv + 4 * i)))'#10'    i += 1'#10'  end'#10'  return slf'#10'end'#10#10'#!m Array + m_ary_plus'#10'def m_ary_plus(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  if rb_type(b) != T_ARRAY'#10'    s = rb_str_lit("no implicit conversion of ", 26)'#10'    rb_str_cat_str(s',
    ', rb_class_path(rb_class_of(b)))'#10'    rb_str_cats(s, " into Array")'#10'    rb_raise_str($__cTypeError, s)'#10'  end'#10'  r = rb_ary_dup(slf)'#10'  return rb_ary_concat(r, b)'#10'end'#10#10'#!m Array clear m_ary_clear'#10'def m_ary_clear(slf, argc, argv, blk)'#10'  poke(slf + 8, 0)'#10' ',
    ' return slf'#10'end'#10#10'#!m Array replace m_ary_replace'#10'def m_ary_replace(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  poke(slf + 8, 0)'#10'  rb_ary_concat(slf, b)'#10'  return slf'#10'end'#10#10'#!m Array delete_at m_ary_delete_at'#10'def m_ary_delete_at(slf, argc, argv, blk)'#10'  i =',
    ' rt_toint(peek(argv))'#10'  n = peek(slf + 8)'#10'  i += n if i < 0'#10'  return 0 if i < 0 or i >= n'#10'  p = peek(slf + 16)'#10'  v = peek(p + 4 * i)'#10'  memmove(p + 4 * i, p + 4 * (i + 1), 4 * (n - i - 1)) if n - i - 1 > 0'#10'  poke(slf + 8, n - 1)'#10'  return v'#10'end'#10#10'#!m Ar',
    'ray delete m_ary_delete'#10'def m_ary_delete(slf, argc, argv, blk)'#10'  x = peek(argv)'#10'  n = peek(slf + 8)'#10'  p = peek(slf + 16)'#10'  j = 0'#10'  r = 0'#10'  found = 0'#10'  i = 0'#10'  while i < n'#10'    v = peek(p + 4 * i)'#10'    if rb_equal(v, x) != 0'#10'      r = v'#10'      found = 1'#10,
    '    else'#10'      poke(p + 4 * j, v)'#10'      j += 1'#10'    end'#10'    i += 1'#10'  end'#10'  poke(slf + 8, j)'#10'  if found == 0 and blk != 0'#10'    return rb_yield(blk, 1, argv)'#10'  end'#10'  return r'#10'end'#10#10'# methode appelee sans bloc : enumerateur sur elle-meme'#10'def rt_noblk(x)'#10'  ',
    'return rb_send(x, :to_enum, 1, rt_one(peek($__curme + 4)), 0)'#10'end'#10#10'#!m Array each m_ary_each'#10'def m_ary_each(slf, argc, argv, blk)'#10'  return rb_send(slf, :to_enum, 0, 0, 0) if blk == 0'#10'  i = 0'#10'  a = locals(1)'#10'  while i < peek(slf + 8)'#10'    poke(a, peek(',
    'peek(slf + 16) + 4 * i))'#10'    rb_yield(blk, 1, a)'#10'    i += 1'#10'  end'#10'  return slf'#10'end'#10#10'#!m Array each_index m_ary_each_index'#10'def m_ary_each_index(slf, argc, argv, blk)'#10'  return rt_noblk(slf) if blk == 0'#10'  i = 0'#10'  a = locals(1)'#10'  while i < peek(slf + 8)'#10,
    '    poke(a, rb_fix(i))'#10'    rb_yield(blk, 1, a)'#10'    i += 1'#10'  end'#10'  return slf'#10'end'#10#10'#!m Array map m_ary_map'#10'#!m Array collect m_ary_map'#10'def m_ary_map(slf, argc, argv, blk)'#10'  return rb_send(slf, :to_enum, 1, rt_one(:map), 0) if blk == 0'#10'  r = rb_ary_all',
    'oc($__cArray, peek(slf + 8))'#10'  i = 0'#10'  a = locals(1)'#10'  while i < peek(slf + 8)'#10'    poke(a, peek(peek(slf + 16) + 4 * i))'#10'    rb_ary_push(r, rb_yield(blk, 1, a))'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10#10'#!m Array map! m_ary_map_bang'#10'#!m Array collect! m_ary_m',
    'ap_bang'#10'def m_ary_map_bang(slf, argc, argv, blk)'#10'  return rt_noblk(slf) if blk == 0'#10'  i = 0'#10'  a = locals(1)'#10'  while i < peek(slf + 8)'#10'    poke(a, peek(peek(slf + 16) + 4 * i))'#10'    poke(peek(slf + 16) + 4 * i, rb_yield(blk, 1, a))'#10'    i += 1'#10'  end'#10'  r',
    'eturn slf'#10'end'#10#10'# mode 0 select, 1 reject'#10'def rt_ary_filter(slf, blk, mode)'#10'  r = rb_ary_new'#10'  i = 0'#10'  a = locals(1)'#10'  while i < peek(slf + 8)'#10'    v = peek(peek(slf + 16) + 4 * i)'#10'    poke(a, v)'#10'    t = rb_test(rb_yield(blk, 1, a))'#10'    rb_ary_push(r, ',
    'v) if t != mode'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10#10'#!m Array select m_ary_select'#10'#!m Array filter m_ary_select'#10'def m_ary_select(slf, argc, argv, blk)'#10'  return rb_send(slf, :to_enum, 1, rt_one(:select), 0) if blk == 0'#10'  return rt_ary_filter(slf, blk, 0)',
    #10'end'#10#10'#!m Array reject m_ary_reject'#10'def m_ary_reject(slf, argc, argv, blk)'#10'  return rb_send(slf, :to_enum, 1, rt_one(:reject), 0) if blk == 0'#10'  return rt_ary_filter(slf, blk, 1)'#10'end'#10#10'#!m Array select! m_ary_select_bang'#10'#!m Array keep_if m_ary_select_',
    'bang'#10'def m_ary_select_bang(slf, argc, argv, blk)'#10'  return rt_noblk(slf) if blk == 0'#10'  r = rt_ary_filter(slf, blk, 0)'#10'  n = peek(slf + 8)'#10'  m_ary_replace(slf, 1, rt_one(r), 0)'#10'  return slf'#10'end'#10#10'#!m Array reject! m_ary_reject_bang'#10'#!m Array delete_if m',
    '_ary_reject_bang'#10'def m_ary_reject_bang(slf, argc, argv, blk)'#10'  return rt_noblk(slf) if blk == 0'#10'  r = rt_ary_filter(slf, blk, 1)'#10'  n = peek(slf + 8)'#10'  m_ary_replace(slf, 1, rt_one(r), 0)'#10'  return slf'#10'end'#10#10'#!m Array reverse m_ary_reverse'#10'def m_ary_rev',
    'erse(slf, argc, argv, blk)'#10'  n = peek(slf + 8)'#10'  r = rb_ary_alloc($__cArray, n)'#10'  p = peek(slf + 16)'#10'  q = peek(r + 16)'#10'  i = 0'#10'  while i < n'#10'    poke(q + 4 * i, peek(p + 4 * (n - 1 - i)))'#10'    i += 1'#10'  end'#10'  poke(r + 8, n)'#10'  return r'#10'end'#10#10'#!m Array r',
    'everse! m_ary_reverse_bang'#10'def m_ary_reverse_bang(slf, argc, argv, blk)'#10'  r = m_ary_reverse(slf, 0, 0, 0)'#10'  memmove(peek(slf + 16), peek(r + 16), 4 * peek(slf + 8))'#10'  return slf'#10'end'#10#10'#!m Array include? m_ary_include'#10'def m_ary_include(slf, argc, argv,',
    ' blk)'#10'  x = peek(argv)'#10'  i = 0'#10'  while i < peek(slf + 8)'#10'    return QTRUE if rb_equal(peek(peek(slf + 16) + 4 * i), x) != 0'#10'    i += 1'#10'  end'#10'  return QFALSE'#10'end'#10#10'#!m Array index m_ary_index'#10'#!m Array find_index m_ary_index'#10'def m_ary_index(slf, argc, ',
    'argv, blk)'#10'  x = rt_argn(argc, argv, 0)'#10'  i = 0'#10'  a = locals(1)'#10'  while i < peek(slf + 8)'#10'    v = peek(peek(slf + 16) + 4 * i)'#10'    if argc > 0'#10'      return rb_fix(i) if rb_equal(v, x) != 0'#10'    else'#10'      poke(a, v)'#10'      return rb_fix(i) if rb_test(r',
    'b_yield(blk, 1, a)) != 0'#10'    end'#10'    i += 1'#10'  end'#10'  return 0'#10'end'#10#10'#!m Array rindex m_ary_rindex'#10'def m_ary_rindex(slf, argc, argv, blk)'#10'  x = rt_argn(argc, argv, 0)'#10'  i = peek(slf + 8) - 1'#10'  a = locals(1)'#10'  while i >= 0'#10'    v = peek(peek(slf + 16) + 4',
    ' * i)'#10'    if argc > 0'#10'      return rb_fix(i) if rb_equal(v, x) != 0'#10'    else'#10'      poke(a, v)'#10'      return rb_fix(i) if rb_test(rb_yield(blk, 1, a)) != 0'#10'    end'#10'    i -= 1'#10'  end'#10'  return 0'#10'end'#10#10'def rt_join(r, a, sep)'#10'  i = 0'#10'  while i < peek(a + 8)'#10,
    '    rb_str_cat_str(r, sep) if i > 0 and sep != 0'#10'    v = peek(peek(a + 16) + 4 * i)'#10'    if rb_type(v) == T_ARRAY'#10'      rt_join(r, v, sep)'#10'    else'#10'      rb_str_append_obj(r, v)'#10'    end'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10#10'#!m Array join m_ary_join'#10'def m_',
    'ary_join(slf, argc, argv, blk)'#10'  sep = 0'#10'  sep = peek(argv) if argc > 0'#10'  sep = 0 if sep != 0 and peek(sep + 8) == 0'#10'  return rt_join(rb_str_lit("", 0), slf, sep)'#10'end'#10#10'#!m Array inspect m_ary_inspect'#10'#!m Array to_s m_ary_inspect'#10'def m_ary_inspect(slf',
    ', argc, argv, blk)'#10'  if $__depth > 64'#10'    return rb_str_lit("[...]", 5)'#10'  end'#10'  $__depth += 1'#10'  r = rb_str_lit("[", 1)'#10'  i = 0'#10'  while i < peek(slf + 8)'#10'    rb_str_cats(r, ", ") if i > 0'#10'    v = peek(peek(slf + 16) + 4 * i)'#10'    if v == slf'#10'      rb_s',
    'tr_cats(r, "[...]")'#10'    else'#10'      rb_str_cat_str(r, rb_inspect(v))'#10'    end'#10'    i += 1'#10'  end'#10'  rb_str_cats(r, "]")'#10'  $__depth -= 1'#10'  return r'#10'end'#10#10'#!m Array to_a m_self'#10'#!m Array entries m_self'#10'#!m Array to_ary m_self'#10#10'# comparaison generale pour le ',
    'tri : <=> (rapide pour les entiers et chaines)'#10'def rb_cmp(a, b, blk)'#10'  if blk != 0'#10'    x = locals(2)'#10'    poke(x, a)'#10'    poke(x + 4, b)'#10'    c = rb_yield(blk, 2, x)'#10'  else'#10'    if a & b & 1 != 0'#10'      return -1 if a < b'#10'      return 1 if a > b'#10'      ret',
    'urn 0'#10'    end'#10'    if rb_type(a) == T_STRING and rb_type(b) == T_STRING'#10'      return rb_str_cmp(a, b)'#10'    end'#10'    if rt_is_num(a) != 0 and rt_is_num(b) != 0'#10'      c = rt_num_cmp(a, b)'#10'      return c if c != 2'#10'    end'#10'    c = rb_funcall1(a, :<=>, b)'#10'  ',
    'end'#10'  if c & 1 == 0'#10'    s = rb_str_lit("comparison of ", 14)'#10'    rb_str_cat_str(s, rb_class_path(rb_class_of(a)))'#10'    rb_str_cats(s, " with ")'#10'    if b & 1 != 0 or b == 0'#10'      rb_str_cat_str(s, rb_inspect(b))'#10'    else'#10'      rb_str_cat_str(s, rb_clas',
    's_path(rb_class_of(b)))'#10'    end'#10'    rb_str_cats(s, " failed")'#10'    rb_raise_str($__cArgumentError, s)'#10'  end'#10'  c = c >> 1'#10'  return -1 if c < 0'#10'  return 1 if c > 0'#10'  return 0'#10'end'#10#10'# tri fusion stable de n elements en p (tampon t)'#10'def rt_msort(p, t, n, b',
    'lk)'#10'  return 0 if n < 2'#10'  h = n / 2'#10'  rt_msort(p, t, h, blk)'#10'  rt_msort(p + 4 * h, t, n - h, blk)'#10'  memmove(t, p, 4 * h)'#10'  i = 0'#10'  j = h'#10'  k = 0'#10'  while i < h and j < n'#10'    if rb_cmp(peek(p + 4 * j), peek(t + 4 * i), blk) < 0'#10'      poke(p + 4 * k, pe',
    'ek(p + 4 * j))'#10'      j += 1'#10'    else'#10'      poke(p + 4 * k, peek(t + 4 * i))'#10'      i += 1'#10'    end'#10'    k += 1'#10'  end'#10'  while i < h'#10'    poke(p + 4 * k, peek(t + 4 * i))'#10'    i += 1'#10'    k += 1'#10'  end'#10'  return 0'#10'end'#10#10'#!m Array sort! m_ary_sort_bang'#10'def m_ary',
    '_sort_bang(slf, argc, argv, blk)'#10'  n = peek(slf + 8)'#10'  t = alloc(4 * (n / 2 + 1))'#10'  rt_msort(peek(slf + 16), t, n, blk)'#10'  return slf'#10'end'#10#10'#!m Array sort m_ary_sort'#10'def m_ary_sort(slf, argc, argv, blk)'#10'  return m_ary_sort_bang(rb_ary_dup(slf), argc, a',
    'rgv, blk)'#10'end'#10#10'#!m Array first m_ary_first'#10'def m_ary_first(slf, argc, argv, blk)'#10'  if argc > 0'#10'    return rt_ary_sub(slf, 0, rt_toint(peek(argv)))'#10'  end'#10'  return rb_ary_entry(slf, 0)'#10'end'#10#10'#!m Array last m_ary_last'#10'def m_ary_last(slf, argc, argv, blk)',
    #10'  n = peek(slf + 8)'#10'  if argc > 0'#10'    k = rt_toint(peek(argv))'#10'    k = n if k > n'#10'    return rt_ary_sub(slf, n - k, k)'#10'  end'#10'  return rb_ary_entry(slf, -1)'#10'end'#10#10'#!m Array hash m_ary_hash'#10'def m_ary_hash(slf, argc, argv, blk)'#10'  return rb_fix(rb_hash_v',
    'al(slf))'#10'end'#10#10'#!m Array eql? m_ary_eql'#10'def m_ary_eql(slf, argc, argv, blk)'#10'  return rb_bool(rb_eql(slf, peek(argv)))'#10'end'#10#10'#!m Array == m_ary_eq'#10'def m_ary_eq(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  return QTRUE if b == slf'#10'  return QFALSE if rb_type(',
    'b) != T_ARRAY'#10'  n = peek(slf + 8)'#10'  return QFALSE if n != peek(b + 8)'#10'  i = 0'#10'  while i < n'#10'    return QFALSE if rb_equal(peek(peek(slf + 16) + 4 * i), peek(peek(b + 16) + 4 * i)) == 0'#10'    i += 1'#10'  end'#10'  return QTRUE'#10'end'#10#10'#!m Array <=> m_ary_cmp'#10'def ',
    'm_ary_cmp(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  return 0 if rb_type(b) != T_ARRAY'#10'  n = peek(slf + 8)'#10'  m = peek(b + 8)'#10'  i = 0'#10'  while i < n and i < m'#10'    c = rb_funcall1(peek(peek(slf + 16) + 4 * i), :<=>, peek(peek(b + 16) + 4 * i))'#10'    return ',
    'c if c != 1'#10'    i += 1'#10'  end'#10'  return -1 if n < m'#10'  return 3 if n > m'#10'  return 1'#10'end'#10#10'#!m Array compact m_ary_compact'#10'def m_ary_compact(slf, argc, argv, blk)'#10'  r = rb_ary_new'#10'  i = 0'#10'  while i < peek(slf + 8)'#10'    v = peek(peek(slf + 16) + 4 * i)'#10'    ',
    'rb_ary_push(r, v) if v != 0'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10#10'#!m Array fill m_ary_fill'#10'def m_ary_fill(slf, argc, argv, blk)'#10'  i = 0'#10'  a = locals(1)'#10'  while i < peek(slf + 8)'#10'    if blk != 0'#10'      poke(a, rb_fix(i))'#10'      poke(peek(slf + 16) + 4 * i, ',
    'rb_yield(blk, 1, a))'#10'    else'#10'      poke(peek(slf + 16) + 4 * i, peek(argv))'#10'    end'#10'    i += 1'#10'  end'#10'  return slf'#10'end'#10#10'#!m Array * m_ary_times'#10'def m_ary_times(slf, argc, argv, blk)'#10'  x = peek(argv)'#10'  if rb_type(x) == T_STRING'#10'    return rt_join(rb_s',
    'tr_lit("", 0), slf, x)'#10'  end'#10'  k = rt_toint(x)'#10'  rb_raise($__cArgumentError, "negative argument") if k < 0'#10'  r = rb_ary_new'#10'  while k > 0'#10'    rb_ary_concat(r, slf)'#10'    k -= 1'#10'  end'#10'  return r'#10'end'#10#10#10'# ---------------- dictionnaires (Hash) ------------',
    '----'#10'# +8 taille, +12 entrees utilisees, +16 capacite, +20 entrees'#10'# (hachage, cle, valeur ; cle QUNDEF = supprimee), +24 index,'#10'# +28 capacite de l''index, +32 defaut, +36 bloc par defaut'#10#10'def rb_hash_alloc(klass)'#10'  h = rb_newobj(klass, T_HASH, 44)'#10' ',
    ' return h'#10'end'#10#10'def rb_hash_new'#10'  return rb_hash_alloc($__cHash)'#10'end'#10#10'def rb_hash_val(v)'#10'  if v & 1 != 0'#10'    x = v * 2654435761'#10'    return (x ^ (x >> 15)) & 536870911'#10'  end'#10'  t = rb_type(v)'#10'  if t == T_STRING'#10'    return rt_hashb(peek(v + 16), peek(v +',
    ' 8)) * 31 + peek(v + 8)'#10'  end'#10'  return (v >> 2) & 536870911 if t == T_SYMBOL or t == T_NIL or t == T_TRUE or t == T_FALSE'#10'  if t == T_FLOAT'#10'    d = locals(2)'#10'    ftrunc(d, v + 8)'#10'    if fcmp(d, v + 8) == 0 and fcmp(d, $__f1e9) < 0'#10'      return rb_has',
    'h_val(rb_fix(f2i(d))) ^ 7'#10'    end'#10'    return (peek(v + 8) ^ peek(v + 12) ^ (peek(v + 12) >> 11)) & 536870911'#10'  end'#10'  if t == T_BIGNUM'#10'    h = peek(v + 8)'#10'    i = 0'#10'    while i < peek(v + 12)'#10'      h = (h * 31 + peek(peek(v + 16) + 4 * i)) & 16777215'#10,
    '      i += 1'#10'    end'#10'    return h'#10'  end'#10'  if t == T_ARRAY'#10'    h = 7'#10'    i = 0'#10'    while i < peek(v + 8)'#10'      h = (h * 31 + rb_hash_val(peek(peek(v + 16) + 4 * i))) & 16777215'#10'      i += 1'#10'    end'#10'    return h'#10'  end'#10'  if t == T_OBJECT'#10'    me = rb_sea',
    'rch(v, :hash)'#10'    if me != 0 and peek(me + 16) != $__cObject'#10'      r = callp(peek(me + 8), v, 0, 0, 0)'#10'      return rb_hash_val(r)'#10'    end'#10'  end'#10'  return (v >> 2) & 536870911'#10'end'#10#10'def rb_eql(a, b)'#10'  return 1 if a == b'#10'  ta = rb_type(a)'#10'  return 0 if ',
    'ta != rb_type(b)'#10'  return rb_str_eq(a, b) if ta == T_STRING'#10'  if ta == T_FLOAT'#10'    return 1 if fcmp(a + 8, b + 8) == 0 and fisnan(a + 8) == 0'#10'    return 0'#10'  end'#10'  if ta == T_BIGNUM'#10'    return 0 if peek(a + 8) != peek(b + 8)'#10'    return 1 if big_cmp_ma',
    'g(a, b) == 0'#10'    return 0'#10'  end'#10'  if ta == T_ARRAY'#10'    n = peek(a + 8)'#10'    return 0 if n != peek(b + 8)'#10'    i = 0'#10'    while i < n'#10'      return 0 if rb_eql(peek(peek(a + 16) + 4 * i), peek(peek(b + 16) + 4 * i)) == 0'#10'      i += 1'#10'    end'#10'    return 1'#10,
    '  end'#10'  if ta == T_OBJECT'#10'    me = rb_search(a, :eql?)'#10'    if me != 0 and peek(me + 16) != $__cObject'#10'      x = locals(1)'#10'      poke(x, b)'#10'      return rb_test(callp(peek(me + 8), a, 1, x, 0))'#10'    end'#10'    me = rb_search(a, :==)'#10'    if me != 0 and pee',
    'k(me + 16) != $__cObject'#10'      x = locals(1)'#10'      poke(x, b)'#10'      return rb_test(callp(peek(me + 8), a, 1, x, 0))'#10'    end'#10'  end'#10'  return 0'#10'end'#10#10'def rt_hash_rebuild(h, icap)'#10'  idx = alloc(4 * icap)'#10'  poke(h + 24, idx)'#10'  poke(h + 28, icap)'#10'  e = peek',
    '(h + 20)'#10'  i = 0'#10'  while i < peek(h + 12)'#10'    if peek(e + 12 * i + 4) != QUNDEF'#10'      j = peek(e + 12 * i) & (icap - 1)'#10'      while peek(idx + 4 * j) != 0'#10'        j = (j + 1) & (icap - 1)'#10'      end'#10'      poke(idx + 4 * j, i + 1)'#10'    end'#10'    i += 1'#10'  ',
    'end'#10'  return 0'#10'end'#10#10'# indice de l''entree de la cle k (ou -1)'#10'def rt_hash_find(h, k, hv)'#10'  icap = peek(h + 28)'#10'  return -1 if icap == 0'#10'  idx = peek(h + 24)'#10'  e = peek(h + 20)'#10'  j = hv & (icap - 1)'#10'  while 1'#10'    x = peek(idx + 4 * j)'#10'    return -1 if ',
    'x == 0'#10'    q = e + 12 * (x - 1)'#10'    if peek(q) == hv'#10'      kk = peek(q + 4)'#10'      if kk != QUNDEF'#10'        return x - 1 if kk == k'#10'        return x - 1 if rb_eql(kk, k) != 0'#10'      end'#10'    end'#10'    j = (j + 1) & (icap - 1)'#10'  end'#10'  return -1'#10'end'#10#10'def rb_',
    'hash_lookup(h, k)'#10'  i = rt_hash_find(h, k, rb_hash_val(k))'#10'  return QUNDEF if i < 0'#10'  return peek(peek(h + 20) + 12 * i + 8)'#10'end'#10#10'def rb_hash_aref(h, k)'#10'  i = rt_hash_find(h, k, rb_hash_val(k))'#10'  if i < 0'#10'    if peek(h + 36) != 0'#10'      a = locals(2)'#10,
    '      poke(a, h)'#10'      poke(a + 4, k)'#10'      return rb_yield(peek(h + 36), 2, a)'#10'    end'#10'    return peek(h + 32)'#10'  end'#10'  return peek(peek(h + 20) + 12 * i + 8)'#10'end'#10#10'def rb_hash_aset(h, k, v)'#10'  hv = rb_hash_val(k)'#10'  i = rt_hash_find(h, k, hv)'#10'  if i >=',
    ' 0'#10'    poke(peek(h + 20) + 12 * i + 8, v)'#10'    return h'#10'  end'#10'  if rb_type(k) == T_STRING and peek(k) == $__cString'#10'    k = rb_str_dup(k)'#10'  end'#10'  n = peek(h + 12)'#10'  if n >= peek(h + 16)'#10'    if peek(h + 8) < n'#10'      rt_hash_compact(h)'#10'      n = peek(h ',
    '+ 12)'#10'    end'#10'    if n >= peek(h + 16)'#10'      nc = peek(h + 16) * 2'#10'      nc = 8 if nc == 0'#10'      ne = alloc(12 * nc)'#10'      memmove(ne, peek(h + 20), 12 * n) if n > 0'#10'      poke(h + 20, ne)'#10'      poke(h + 16, nc)'#10'    end'#10'  end'#10'  q = peek(h + 20) + 12 ',
    '* n'#10'  poke(q, hv)'#10'  poke(q + 4, k)'#10'  poke(q + 8, v)'#10'  poke(h + 12, n + 1)'#10'  poke(h + 8, peek(h + 8) + 1)'#10'  icap = peek(h + 28)'#10'  if (n + 1) * 2 > icap'#10'    nc = 16'#10'    while nc < (n + 1) * 3'#10'      nc = nc * 2'#10'    end'#10'    rt_hash_rebuild(h, nc)'#10'  else'#10,
    '    idx = peek(h + 24)'#10'    j = hv & (icap - 1)'#10'    while peek(idx + 4 * j) != 0'#10'      j = (j + 1) & (icap - 1)'#10'    end'#10'    poke(idx + 4 * j, n + 1)'#10'  end'#10'  return h'#10'end'#10#10'def rt_hash_compact(h)'#10'  e = peek(h + 20)'#10'  j = 0'#10'  i = 0'#10'  while i < peek(h + 1',
    '2)'#10'    if peek(e + 12 * i + 4) != QUNDEF'#10'      memmove(e + 12 * j, e + 12 * i, 12) if i != j'#10'      j += 1'#10'    end'#10'    i += 1'#10'  end'#10'  poke(h + 12, j)'#10'  rt_hash_rebuild(h, peek(h + 28)) if peek(h + 28) > 0'#10'  return 0'#10'end'#10#10'def rb_hash_delete(h, k)'#10'  i =',
    ' rt_hash_find(h, k, rb_hash_val(k))'#10'  return QUNDEF if i < 0'#10'  q = peek(h + 20) + 12 * i'#10'  v = peek(q + 8)'#10'  poke(q + 4, QUNDEF)'#10'  poke(q + 8, 0)'#10'  poke(h + 8, peek(h + 8) - 1)'#10'  return v'#10'end'#10#10'def rb_hash_merge_into(h, v)'#10'  if rb_type(v) != T_HASH'#10'  ',
    '  rb_raise($__cTypeError, "no implicit conversion into Hash")'#10'  end'#10'  e = peek(v + 20)'#10'  i = 0'#10'  while i < peek(v + 12)'#10'    q = e + 12 * i'#10'    rb_hash_aset(h, peek(q + 4), peek(q + 8)) if peek(q + 4) != QUNDEF'#10'    i += 1'#10'  end'#10'  return h'#10'end'#10#10'def rb_',
    'hash_dup(h)'#10'  r = rb_hash_alloc(peek(h))'#10'  rb_hash_merge_into(r, h)'#10'  poke(r + 32, peek(h + 32))'#10'  poke(r + 36, peek(h + 36))'#10'  return r'#10'end'#10#10'#!m Hash initialize m_hash_init'#10'def m_hash_init(slf, argc, argv, blk)'#10'  poke(slf + 32, peek(argv)) if argc >',
    ' 0'#10'  poke(slf + 36, blk)'#10'  return 0'#10'end'#10#10'#!m Hash [] m_hash_aref'#10'def m_hash_aref(slf, argc, argv, blk)'#10'  return rb_hash_aref(slf, peek(argv))'#10'end'#10#10'#!m Hash []= m_hash_aset'#10'#!m Hash store m_hash_aset'#10'def m_hash_aset(slf, argc, argv, blk)'#10'  rt_frz_chec',
    'k(slf) if $__frzn != 0'#10'  rb_hash_aset(slf, peek(argv), peek(argv + 4))'#10'  return peek(argv + 4)'#10'end'#10#10'#!m Hash fetch m_hash_fetch'#10'def m_hash_fetch(slf, argc, argv, blk)'#10'  k = peek(argv)'#10'  v = rb_hash_lookup(slf, k)'#10'  return v if v != QUNDEF'#10'  return rb',
    '_yield(blk, 1, argv) if blk != 0'#10'  return peek(argv + 4) if argc > 1'#10'  s = rb_str_lit("key not found: ", 15)'#10'  rb_str_cat_str(s, rb_inspect(k))'#10'  e = rb_funcall1($__cKeyError, :new, s)'#10'  rb_ivar_set(e, :@key, k)'#10'  rb_ivar_set(e, :@receiver, slf)'#10'  rb',
    '_exc_raise(e)'#10'  return 0'#10'end'#10#10'#!m Hash dig m_hash_dig'#10'def m_hash_dig(slf, argc, argv, blk)'#10'  v = rb_hash_aref(slf, peek(argv))'#10'  return v if argc == 1 or v == 0'#10'  return rb_send(v, :dig, argc - 1, argv + 4, 0)'#10'end'#10#10'#!m Hash key? m_hash_has_key'#10'#!m Ha',
    'sh has_key? m_hash_has_key'#10'#!m Hash include? m_hash_has_key'#10'#!m Hash member? m_hash_has_key'#10'def m_hash_has_key(slf, argc, argv, blk)'#10'  return rb_bool(rb_hash_lookup(slf, peek(argv)) != QUNDEF)'#10'end'#10#10'#!m Hash delete m_hash_delete'#10'def m_hash_delete(slf,',
    ' argc, argv, blk)'#10'  v = rb_hash_delete(slf, peek(argv))'#10'  if v == QUNDEF'#10'    return rb_yield(blk, 1, argv) if blk != 0'#10'    return 0'#10'  end'#10'  return v'#10'end'#10#10'#!m Hash size m_hash_size'#10'#!m Hash length m_hash_size'#10'def m_hash_size(slf, argc, argv, blk)'#10'  re',
    'turn rb_fix(peek(slf + 8)) if argc == 0 and blk == 0'#10'  return rb_send(slf, :__count, argc, argv, blk)'#10'end'#10#10'#!m Hash empty? m_hash_empty'#10'def m_hash_empty(slf, argc, argv, blk)'#10'  return rb_bool(peek(slf + 8) == 0)'#10'end'#10#10'#!m Hash clear m_hash_clear'#10'def m',
    '_hash_clear(slf, argc, argv, blk)'#10'  poke(slf + 8, 0)'#10'  poke(slf + 12, 0)'#10'  poke(slf + 28, 0)'#10'  return slf'#10'end'#10#10'# mode 0 cles, 1 valeurs, 2 paires'#10'def rt_hash_list(h, mode)'#10'  r = rb_ary_alloc($__cArray, peek(h + 8))'#10'  e = peek(h + 20)'#10'  i = 0'#10'  while ',
    'i < peek(h + 12)'#10'    q = e + 12 * i'#10'    if peek(q + 4) != QUNDEF'#10'      if mode == 0'#10'        rb_ary_push(r, peek(q + 4))'#10'      elsif mode == 1'#10'        rb_ary_push(r, peek(q + 8))'#10'      else'#10'        rb_ary_push(r, rb_ary_new_from(2, q + 4))'#10'      end'#10' ',
    '   end'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10#10'#!m Hash keys m_hash_keys'#10'def m_hash_keys(slf, argc, argv, blk)'#10'  return rt_hash_list(slf, 0)'#10'end'#10'#!m Hash values m_hash_values'#10'def m_hash_values(slf, argc, argv, blk)'#10'  return rt_hash_list(slf, 1)'#10'end'#10'#!m Hash',
    ' to_a m_hash_to_a'#10'#!m Hash entries m_hash_to_a'#10'def m_hash_to_a(slf, argc, argv, blk)'#10'  return rt_hash_list(slf, 2)'#10'end'#10#10'#!m Hash each m_hash_each'#10'#!m Hash each_pair m_hash_each'#10'def m_hash_each(slf, argc, argv, blk)'#10'  return rb_send(slf, :to_enum, 0, ',
    '0, 0) if blk == 0'#10'  i = 0'#10'  a = locals(1)'#10'  while i < peek(slf + 12)'#10'    q = peek(slf + 20) + 12 * i'#10'    if peek(q + 4) != QUNDEF'#10'      poke(a, rb_ary_new_from(2, q + 4))'#10'      rb_yield(blk, 1, a)'#10'    end'#10'    i += 1'#10'  end'#10'  return slf'#10'end'#10#10'#!m Hash e',
    'ach_key m_hash_each_key'#10'def m_hash_each_key(slf, argc, argv, blk)'#10'  return rt_noblk(slf) if blk == 0'#10'  i = 0'#10'  a = locals(1)'#10'  while i < peek(slf + 12)'#10'    q = peek(slf + 20) + 12 * i'#10'    if peek(q + 4) != QUNDEF'#10'      poke(a, peek(q + 4))'#10'      rb_y',
    'ield(blk, 1, a)'#10'    end'#10'    i += 1'#10'  end'#10'  return slf'#10'end'#10#10'#!m Hash each_value m_hash_each_value'#10'def m_hash_each_value(slf, argc, argv, blk)'#10'  return rt_noblk(slf) if blk == 0'#10'  i = 0'#10'  a = locals(1)'#10'  while i < peek(slf + 12)'#10'    q = peek(slf + 20) ',
    '+ 12 * i'#10'    if peek(q + 4) != QUNDEF'#10'      poke(a, peek(q + 8))'#10'      rb_yield(blk, 1, a)'#10'    end'#10'    i += 1'#10'  end'#10'  return slf'#10'end'#10#10'#!m Hash inspect m_hash_inspect'#10'#!m Hash to_s m_hash_inspect'#10'def m_hash_inspect(slf, argc, argv, blk)'#10'  return rb_st',
    'r_lit("{}", 2) if peek(slf + 8) == 0'#10'  if $__depth > 64'#10'    return rb_str_lit("{...}", 5)'#10'  end'#10'  $__depth += 1'#10'  r = rb_str_lit("{", 1)'#10'  n = 0'#10'  i = 0'#10'  while i < peek(slf + 12)'#10'    q = peek(slf + 20) + 12 * i'#10'    if peek(q + 4) != QUNDEF'#10'      rb_',
    'str_cats(r, ", ") if n > 0'#10'      rb_str_cat_str(r, rb_inspect(peek(q + 4)))'#10'      rb_str_cats(r, "=>")'#10'      rb_str_cat_str(r, rb_inspect(peek(q + 8)))'#10'      n += 1'#10'    end'#10'    i += 1'#10'  end'#10'  rb_str_cats(r, "}")'#10'  $__depth -= 1'#10'  return r'#10'end'#10#10'#!m Ha',
    'sh default m_hash_default'#10'def m_hash_default(slf, argc, argv, blk)'#10'  return peek(slf + 32)'#10'end'#10'#!m Hash default= m_hash_set_default'#10'def m_hash_set_default(slf, argc, argv, blk)'#10'  poke(slf + 32, peek(argv))'#10'  return peek(argv)'#10'end'#10'#!m Hash to_h m_hash',
    '_to_h'#10'def m_hash_to_h(slf, argc, argv, blk)'#10'  return rb_send(slf, :__to_h_blk, 0, 0, blk) if blk != 0'#10'  return slf'#10'end'#10'#!m Hash merge m_hash_merge'#10'def m_hash_merge(slf, argc, argv, blk)'#10'  r = rb_hash_dup(slf)'#10'  return rb_send(r, :update, argc, argv, ',
    'blk)'#10'end'#10'#!m Hash update m_hash_update'#10'#!m Hash merge! m_hash_update'#10'def m_hash_update(slf, argc, argv, blk)'#10'  j = 0'#10'  while j < argc'#10'    v = peek(argv + 4 * j)'#10'    i = 0'#10'    while i < peek(v + 12)'#10'      q = peek(v + 20) + 12 * i'#10'      k = peek(q + 4',
    ')'#10'      if k != QUNDEF'#10'        x = peek(q + 8)'#10'        if blk != 0'#10'          old = rb_hash_lookup(slf, k)'#10'          if old != QUNDEF'#10'            a = locals(3)'#10'            poke(a, k)'#10'            poke(a + 4, old)'#10'            poke(a + 8, x)'#10'            ',
    'x = rb_yield(blk, 3, a)'#10'          end'#10'        end'#10'        rb_hash_aset(slf, k, x)'#10'      end'#10'      i += 1'#10'    end'#10'    j += 1'#10'  end'#10'  return slf'#10'end'#10'#!m Hash == m_hash_eq'#10'def m_hash_eq(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  return QFALSE if rb_type(b',
    ') != T_HASH'#10'  return QFALSE if peek(b + 8) != peek(slf + 8)'#10'  i = 0'#10'  while i < peek(slf + 12)'#10'    q = peek(slf + 20) + 12 * i'#10'    if peek(q + 4) != QUNDEF'#10'      v = rb_hash_lookup(b, peek(q + 4))'#10'      return QFALSE if v == QUNDEF'#10'      return QFALS',
    'E if rb_equal(v, peek(q + 8)) == 0'#10'    end'#10'    i += 1'#10'  end'#10'  return QTRUE'#10'end'#10'#!m Hash key m_hash_key'#10'def m_hash_key(slf, argc, argv, blk)'#10'  i = 0'#10'  while i < peek(slf + 12)'#10'    q = peek(slf + 20) + 12 * i'#10'    if peek(q + 4) != QUNDEF'#10'      return p',
    'eek(q + 4) if rb_equal(peek(q + 8), peek(argv)) != 0'#10'    end'#10'    i += 1'#10'  end'#10'  return 0'#10'end'#10'#!m Hash shift m_hash_shift'#10'def m_hash_shift(slf, argc, argv, blk)'#10'  i = 0'#10'  while i < peek(slf + 12)'#10'    q = peek(slf + 20) + 12 * i'#10'    if peek(q + 4) != Q',
    'UNDEF'#10'      r = rb_ary_new_from(2, q + 4)'#10'      rb_hash_delete(slf, peek(q + 4))'#10'      return r'#10'    end'#10'    i += 1'#10'  end'#10'  return 0'#10'end'#10'#!m Hash compare_by_identity m_self'#10#10'# ---------------- intervalles (Range) ----------------'#10#10'def rb_range_new(b, ',
    'e, excl)'#10'  r = rb_newobj($__cRange, T_RANGE, 20)'#10'  poke(r + 8, b)'#10'  poke(r + 12, e)'#10'  poke(r + 16, rb_test(excl))'#10'  return r'#10'end'#10#10'#!m Range initialize m_range_init'#10'def m_range_init(slf, argc, argv, blk)'#10'  poke(slf + 8, peek(argv))'#10'  poke(slf + 12, pe',
    'ek(argv + 4))'#10'  poke(slf + 16, rb_test(rt_argn(argc, argv, 2)))'#10'  return 0'#10'end'#10'#!m Range begin m_range_begin'#10'#!m Range first m_range_first'#10'def m_range_begin(slf, argc, argv, blk)'#10'  return peek(slf + 8)'#10'end'#10'def m_range_first(slf, argc, argv, blk)'#10'  re',
    'turn peek(slf + 8) if argc == 0'#10'  return rb_send(slf, :__first_n, argc, argv, blk)'#10'end'#10'#!m Range end m_range_end'#10'def m_range_end(slf, argc, argv, blk)'#10'  return peek(slf + 12)'#10'end'#10'#!m Range exclude_end? m_range_excl'#10'def m_range_excl(slf, argc, argv, b',
    'lk)'#10'  return rb_bool(peek(slf + 16))'#10'end'#10'#!m Range each m_range_each'#10'def m_range_each(slf, argc, argv, blk)'#10'  return rb_send(slf, :to_enum, 0, 0, 0) if blk == 0'#10'  b = peek(slf + 8)'#10'  e = peek(slf + 12)'#10'  if b & 1 != 0 and (e & 1 != 0 or e == 0)'#10'    a',
    ' = locals(1)'#10'    i = b'#10'    if e == 0'#10'      e = 2147483647'#10'    elsif peek(slf + 16) != 0'#10'      e -= 2'#10'    end'#10'    while i <= e'#10'      poke(a, i)'#10'      rb_yield(blk, 1, a)'#10'      i += 2'#10'    end'#10'    return slf'#10'  end'#10'  return rb_send(slf, :__each_generic, ',
    '0, 0, blk)'#10'end'#10'#!m Range include? m_range_include'#10'#!m Range member? m_range_include'#10'#!m Range === m_range_include'#10'#!m Range cover? m_range_include'#10'def m_range_include(slf, argc, argv, blk)'#10'  x = peek(argv)'#10'  b = peek(slf + 8)'#10'  e = peek(slf + 12)'#10'  i',
    'f b != 0'#10'    c = rb_funcall1(b, :<=>, x)'#10'    return QFALSE if c == 0 or c > 1'#10'  end'#10'  if e != 0'#10'    c = rb_funcall1(x, :<=>, e)'#10'    return QFALSE if c == 0'#10'    if peek(slf + 16) != 0'#10'      return QFALSE if c >= 1'#10'    else'#10'      return QFALSE if c > 1',
    #10'    end'#10'  end'#10'  return QTRUE'#10'end'#10'#!m Range size m_range_size'#10'#!m Range count m_range_size'#10'def m_range_size(slf, argc, argv, blk)'#10'  b = peek(slf + 8)'#10'  e = peek(slf + 12)'#10'  if argc == 0 and blk == 0 and b & e & 1 != 0'#10'    n = (e >> 1) - (b >> 1)'#10'    ',
    'n += 1 if peek(slf + 16) == 0'#10'    n = 0 if n < 0'#10'    return rb_fix(n)'#10'  end'#10'  return rb_send(slf, :__count, argc, argv, blk)'#10'end'#10#10'# ---------------- blocs et Proc ----------------'#10#10'def rb_proc_new(fn, env, slf, mblk, mtag, owner, lam)'#10'  p = rb_newobj',
    '($__cProc, T_PROC, 40)'#10'  poke(p + 8, fn)'#10'  poke(p + 12, env)'#10'  poke(p + 16, slf)'#10'  poke(p + 20, mblk)'#10'  poke(p + 24, mtag)'#10'  poke(p + 36, owner)'#10'  poke(p + 32, lam)'#10'  return p'#10'end'#10#10'def rb_yield(blk, argc, argv)'#10'  if blk == 0'#10'    rb_raise($__cLocalJum',
    'pError, "no block given (yield)")'#10'  end'#10'  return callp(peek(blk + 8), blk, argc, argv, 0)'#10'end'#10#10'def rb_yield_ary(blk, ary)'#10'  return rb_yield(blk, peek(ary + 8), peek(ary + 16))'#10'end'#10#10'def rb_yield1(blk, v)'#10'  a = locals(1)'#10'  poke(a, v)'#10'  return callp(pee',
    'k(blk + 8), blk, 1, a, 0)'#10'end'#10#10'def rb_yield2(blk, v, w)'#10'  a = locals(2)'#10'  poke(a, v)'#10'  poke(a + 4, w)'#10'  return callp(peek(blk + 8), blk, 2, a, 0)'#10'end'#10#10'def rt_sym_tramp(proc, argc, argv, blk)'#10'  if argc == 0'#10'    rb_raise($__cArgumentError, "no receiver',
    ' given")'#10'  end'#10'  return rb_send(peek(argv), peek(proc + 12), argc - 1, argv + 4, blk)'#10'end'#10#10'def rt_meth_tramp(proc, argc, argv, blk)'#10'  return rb_send(peek(proc + 16), peek(proc + 12), argc, argv, blk)'#10'end'#10#10'def rb_to_block(v)'#10'  return 0 if v == 0'#10'  t =',
    ' rb_type(v)'#10'  return v if t == T_PROC'#10'  if t == T_SYMBOL'#10'    return rb_proc_new(fnaddr(:rt_sym_tramp), v, 0, 0, 0, 0, 1)'#10'  end'#10'  r = rb_send(v, :to_proc, 0, 0, 0)'#10'  if rb_type(r) != T_PROC'#10'    rb_raise($__cTypeError, "wrong argument type (expected Pr',
    'oc)")'#10'  end'#10'  return r'#10'end'#10#10'#!m Proc call m_proc_call'#10'#!m Proc () m_proc_call'#10'#!m Proc yield m_proc_call'#10'#!m Proc [] m_proc_call'#10'#!m Proc === m_proc_call'#10'def m_proc_call(slf, argc, argv, blk)'#10'  return callp(peek(slf + 8), slf, argc, argv, blk)'#10'end'#10'#!',
    'm Proc to_proc m_self'#10'#!m Proc lambda? m_proc_lambda'#10'def m_proc_lambda(slf, argc, argv, blk)'#10'  return rb_bool(peek(slf + 32) & 1)'#10'end'#10'#!m Proc arity m_proc_arity'#10'def m_proc_arity(slf, argc, argv, blk)'#10'  a = peek(slf + 32) >> 8'#10'  return rb_fix(a - 100',
    '0)'#10'end'#10'#!m Proc new m_proc_new s'#10'def m_proc_new(slf, argc, argv, blk)'#10'  rb_raise($__cArgumentError, "tried to create Proc object without a block") if blk == 0'#10'  return blk'#10'end'#10#10'# copie d''un bloc execute avec un autre slf (instance_eval, define_method',
    ')'#10'def rb_proc_rebind(p, slf, blk)'#10'  q = alloc(40)'#10'  memmove(q, p, 40)'#10'  poke(q + 16, slf)'#10'  poke(q + 20, blk) if blk != 0'#10'  return q'#10'end'#10#10'def rt_dm_tramp(slf, argc, argv, blk)'#10'  p = peek($__curme + 12)'#10'  q = rb_proc_rebind(p, slf, blk)'#10'  poke(q + 36,',
    ' peek($__curme + 16))'#10'  return callp(peek(q + 8), q, argc, argv, 0)'#10'end'#10#10'# ---------------- parametres ----------------'#10#10'def rb_check_arity(argc, min, max)'#10'  if argc < min or (max >= 0 and argc > max)'#10'    s = rb_str_lit("wrong number of arguments (gi',
    'ven ", 33)'#10'    rb_str_cat_str(s, rb_fix_to_s(argc, 10))'#10'    rb_str_cats(s, ", expected ")'#10'    rb_str_cat_str(s, rb_fix_to_s(min, 10))'#10'    if max < 0'#10'      rb_str_cats(s, "+")'#10'    elsif max > min'#10'      rb_str_cats(s, "..")'#10'      rb_str_cat_str(s, rb_f',
    'ix_to_s(max, 10))'#10'    end'#10'    rb_str_cats(s, ")")'#10'    rb_raise_str($__cArgumentError, s)'#10'  end'#10'  return 0'#10'end'#10#10'def rb_arg_or_nil(argc, argv, i)'#10'  return 0 if i >= argc'#10'  return peek(argv + 4 * i)'#10'end'#10#10'# parametre place apres le reste : k-ieme depuis ',
    'la fin'#10'def rb_arg_post(argc, argv, k, i)'#10'  j = argc - k'#10'  j = i if j < i'#10'  return 0 if j >= argc or j < 0'#10'  return peek(argv + 4 * j)'#10'end'#10#10'def rb_rest_args(argc, argv, npre, nopt, npost)'#10'  avail = argc - npre - npost'#10'  avail = 0 if avail < 0'#10'  o = no',
    'pt'#10'  o = avail if o > avail'#10'  st = npre + o'#10'  n = argc - npost - st'#10'  return rb_ary_new if n <= 0'#10'  return rb_ary_new_from(n, argv + 4 * st)'#10'end'#10#10'def rb_block_splat(pargc, pargv)'#10'  if peek(pargc) == 1'#10'    v = peek(peek(pargv))'#10'    if rb_type(v) != T_',
    'ARRAY and rb_type(v) == T_OBJECT'#10'      if rb_respond_to_raw(v, :to_ary) != 0'#10'        v = rb_send(v, :to_ary, 0, 0, 0)'#10'      end'#10'    end'#10'    if rb_type(v) == T_ARRAY'#10'      poke(pargc, peek(v + 8))'#10'      poke(pargv, peek(v + 16))'#10'    end'#10'  end'#10'  return',
    ' 0'#10'end'#10#10'def rb_kwhash(pargc, argv, nreq)'#10'  n = peek(pargc)'#10'  if n > nreq'#10'    h = peek(argv + 4 * (n - 1))'#10'    if rb_type(h) == T_HASH'#10'      poke(pargc, n - 1)'#10'      return rb_hash_dup(h)'#10'    end'#10'  end'#10'  return rb_hash_new'#10'end'#10#10'def rb_kw_get(h, sym, r',
    'eq)'#10'  v = rb_hash_delete(h, sym)'#10'  if v == QUNDEF and req != 0'#10'    s = rb_str_lit("missing keyword: :", 18)'#10'    rb_str_cats(s, rb_sym_cstr(sym))'#10'    rb_raise_str($__cArgumentError, s)'#10'  end'#10'  return v'#10'end'#10#10'def rb_kw_rest(h)'#10'  return rb_hash_dup(h)'#10'en',
    'd'#10#10'# ---------------- objets : methodes de Kernel ----------------'#10#10'def rb_inspect(v)'#10'  r = rb_send(v, :inspect, 0, 0, 0)'#10'  return r if rb_type(r) == T_STRING'#10'  return rb_obj_as_string(r)'#10'end'#10#10'def rt_puts_val(v)'#10'  t = rb_type(v)'#10'  if t == T_ARRAY'#10'   ',
    ' if peek(v + 8) == 0 and $__depth == 0'#10'      rb_out("\n", 1)'#10'      return 0'#10'    end'#10'    $__depth += 1'#10'    i = 0'#10'    while i < peek(v + 8)'#10'      rt_puts_val(peek(peek(v + 16) + 4 * i))'#10'      i += 1'#10'    end'#10'    $__depth -= 1'#10'    return 0'#10'  end'#10'  s = rb',
    '_obj_as_string(v)'#10'  n = peek(s + 8)'#10'  rb_out(peek(s + 16), n)'#10'  if n == 0 or peekb(peek(s + 16) + n - 1) != 10'#10'    rb_out("\n", 1)'#10'  end'#10'  return 0'#10'end'#10#10'#!m Object puts m_puts'#10'def m_puts(slf, argc, argv, blk)'#10'  if argc == 0'#10'    rb_out("\n", 1)'#10'  end'#10,
    '  i = 0'#10'  while i < argc'#10'    rt_puts_val(peek(argv + 4 * i))'#10'    i += 1'#10'  end'#10'  rb_flush if $__sync != 0'#10'  return 0'#10'end'#10#10'#!m Object print m_print'#10'def m_print(slf, argc, argv, blk)'#10'  i = 0'#10'  while i < argc'#10'    rb_out_str(rb_obj_as_string(peek(argv + 4',
    ' * i)))'#10'    i += 1'#10'  end'#10'  rb_flush if $__sync != 0'#10'  return 0'#10'end'#10#10'#!m Object p m_p'#10'def m_p(slf, argc, argv, blk)'#10'  i = 0'#10'  while i < argc'#10'    rb_out_str(rb_inspect(peek(argv + 4 * i)))'#10'    rb_out("\n", 1)'#10'    i += 1'#10'  end'#10'  rb_flush if $__sync != 0',
    #10'  return 0 if argc == 0'#10'  return peek(argv) if argc == 1'#10'  return rb_ary_new_from(argc, argv)'#10'end'#10#10'#!m Object pp m_p'#10#10'# lecture d''une ligne de l''entree standard (nil en fin de fichier)'#10'def rt_fill_in'#10'  if $__ibuf == 0'#10'    $__ibuf = alloc(4096)'#10'  end',
    #10'  rb_flush'#10'  n = os_read(0, $__ibuf, 4096)'#10'  if n <= 0'#10'    $__ieof = 1'#10'    $__ilen = 0'#10'    $__ipos = 0'#10'    return 0'#10'  end'#10'  $__ilen = n'#10'  $__ipos = 0'#10'  return 1'#10'end'#10#10'def rb_gets'#10'  return 0 if $__ieof != 0'#10'  s = rb_str_lit("", 0)'#10'  while 1'#10'    if $__',
    'ipos >= $__ilen'#10'      if rt_fill_in == 0'#10'        return 0 if peek(s + 8) == 0'#10'        return s'#10'      end'#10'    end'#10'    c = peekb($__ibuf + $__ipos)'#10'    $__ipos += 1'#10'    if c == 13'#10'      c = 0'#10'    end'#10'    if c == 26'#10'      $__ieof = 1'#10'      return 0 if p',
    'eek(s + 8) == 0'#10'      return s'#10'    end'#10'    if c != 0'#10'      rb_str_catc(s, c)'#10'      return s if c == 10'#10'    end'#10'  end'#10'  return s'#10'end'#10#10'#!m Object gets m_gets'#10'def m_gets(slf, argc, argv, blk)'#10'  s = rb_gets'#10'  $_ = s'#10'  return s'#10'end'#10#10'#!m Object sleep m_sle',
    'ep'#10'def m_sleep(slf, argc, argv, blk)'#10'  rb_flush'#10'  return 0 if argc == 0'#10'  d = locals(2)'#10'  t = locals(2)'#10'  rt_num_d(peek(argv), d)'#10'  fconst(t, 1000)'#10'  fmul(d, d, t)'#10'  os_sleep(f2i(d))'#10'  return rb_fix(f2i(d) / 1000)'#10'end'#10#10'#!m Object exit m_exit'#10'def m_ex',
    'it(slf, argc, argv, blk)'#10'  code = 0'#10'  if argc > 0'#10'    x = peek(argv)'#10'    code = 1 if x == QFALSE'#10'    code = x >> 1 if x & 1 != 0'#10'  end'#10'  e = rb_funcall1($__cSystemExit, :new, rb_str_lit("exit", 4))'#10'  rb_ivar_set(e, :@status, rb_fix(code))'#10'  rb_exc_ra',
    'ise(e)'#10'  return 0'#10'end'#10#10'#!m Object exit! m_exit_bang'#10'def m_exit_bang(slf, argc, argv, blk)'#10'  rb_flush'#10'  code = 0'#10'  code = peek(argv) >> 1 if argc > 0 and peek(argv) & 1 != 0'#10'  os_exit(code)'#10'  return 0'#10'end'#10#10'#!m Object abort m_abort'#10'def m_abort(slf, arg',
    'c, argv, blk)'#10'  if argc > 0'#10'    rb_err_str(peek(argv))'#10'    rt_errs("\n")'#10'  end'#10'  rb_flush'#10'  os_exit(1)'#10'  return 0'#10'end'#10#10'#!m Object require m_true'#10'#!m Object require_relative m_true'#10'#!m Object srand m_srand'#10'def m_true(slf, argc, argv, blk)'#10'  return QTR',
    'UE'#10'end'#10'def m_false(slf, argc, argv, blk)'#10'  return QFALSE'#10'end'#10'def m_nil(slf, argc, argv, blk)'#10'  return 0'#10'end'#10#10'def rt_rand_next'#10'  if $__seed == 0'#10'    $__seed = os_ticks * 1103515245 + 12345'#10'    $__seed = 88172645 if $__seed == 0'#10'  end'#10'  x = $__seed'#10'  x',
    ' = x ^ (x << 13)'#10'  x = x ^ ((x >> 17) & 32767)'#10'  x = x ^ (x << 5)'#10'  $__seed = x'#10'  return x'#10'end'#10#10'def m_srand(slf, argc, argv, blk)'#10'  old = $__seed'#10'  $__seed = 0'#10'  $__seed = rt_toint(peek(argv)) * 2654435761 + 1 if argc > 0'#10'  return rb_int_from_raw(old',
    ' & 1073741823)'#10'end'#10#10'#!m Object rand m_rand'#10'def m_rand(slf, argc, argv, blk)'#10'  x = rt_argn(argc, argv, 0)'#10'  if x != 0 and rb_type(x) != T_FLOAT'#10'    if rb_type(x) == T_RANGE'#10'      return rb_send(slf, :__rand_range, 1, argv, 0)'#10'    end'#10'    n = rt_toint(',
    'x)'#10'    if n > 0'#10'      r = rt_rand_next & 2147483647'#10'      return rb_fix(r % n)'#10'    end'#10'  end'#10'  d = locals(2)'#10'  t = locals(2)'#10'  i2f(d, (rt_rand_next >> 5) & 67108863)'#10'  fconst(t, 67108864)'#10'  fdiv(d, d, t)'#10'  if x != 0 and rb_type(x) == T_FLOAT'#10'    fmul',
    '(d, d, x + 8)'#10'  end'#10'  return rb_float_new(d)'#10'end'#10#10'#!m Object lambda m_lambda'#10'#!m Object proc m_lambda'#10'def m_lambda(slf, argc, argv, blk)'#10'  rb_raise($__cArgumentError, "tried to create Proc object without a block") if blk == 0'#10'  return blk'#10'end'#10#10'#!m Ob',
    'ject block_given? m_false'#10'#!m Object binding m_nil'#10#10'#!m Object class m_obj_class'#10'def m_obj_class(slf, argc, argv, blk)'#10'  return rb_real_class(rb_class_of(slf))'#10'end'#10#10'#!m Object singleton_methods m_obj_single_methods'#10'def m_obj_single_methods(slf, argc,',
    ' argv, blk)'#10'  r = rb_ary_new'#10'  if rb_is_class(slf) != 0'#10'    me = peek(slf + 20)'#10'  else'#10'    k = rb_class_of(slf)'#10'    return r if peek(k + 56) == 0'#10'    me = peek(k + 16)'#10'  end'#10'  while me != 0'#10'    rb_ary_push(r, peek(me + 4))'#10'    me = peek(me)'#10'  end'#10'  r',
    'eturn m_ary_reverse(r, 0, 0, 0)'#10'end'#10#10'#!m Object singleton_class m_obj_single_class'#10'def m_obj_single_class(slf, argc, argv, blk)'#10'  return rb_singleton_of(slf) if rb_is_class(slf) == 0'#10'  return rb_class_of(slf)'#10'end'#10#10'#!m Object nil? m_obj_nil'#10'def m_obj_',
    'nil(slf, argc, argv, blk)'#10'  return rb_bool(slf == 0)'#10'end'#10#10'#!m Object == m_obj_equal'#10'#!m Object equal? m_obj_equal'#10'#!m Object eql? m_obj_equal'#10'def m_obj_equal(slf, argc, argv, blk)'#10'  return rb_bool(slf == peek(argv))'#10'end'#10#10'#!m Object != m_obj_ne'#10'def m_',
    'obj_ne(slf, argc, argv, blk)'#10'  return rb_bool(rb_equal(slf, peek(argv)) == 0)'#10'end'#10#10'#!m Object ! m_obj_not'#10'def m_obj_not(slf, argc, argv, blk)'#10'  return rb_bool(rb_test(slf) == 0)'#10'end'#10#10'#!m Object === m_obj_eqq'#10'def m_obj_eqq(slf, argc, argv, blk)'#10'  retu',
    'rn rb_bool(rb_equal(slf, peek(argv)))'#10'end'#10#10'#!m Object =~ m_nil'#10#10'#!m Object hash m_obj_hash'#10'def m_obj_hash(slf, argc, argv, blk)'#10'  return rb_fix((slf >> 2) & 536870911)'#10'end'#10#10'#!m Object object_id m_obj_id'#10'#!m Object __id__ m_obj_id'#10'def m_obj_id(slf, ar',
    'gc, argv, blk)'#10'  return slf if slf & 1 != 0'#10'  return rb_fix((slf >> 2) & 1073741823)'#10'end'#10#10'#!m Object is_a? m_obj_is_a'#10'#!m Object kind_of? m_obj_is_a'#10'def m_obj_is_a(slf, argc, argv, blk)'#10'  c = peek(argv)'#10'  if rb_is_class(c) == 0'#10'    rb_raise($__cTypeE',
    'rror, "class or module required")'#10'  end'#10'  return rb_bool(rb_obj_is_kind(slf, c))'#10'end'#10#10'#!m Object instance_of? m_obj_instance_of'#10'def m_obj_instance_of(slf, argc, argv, blk)'#10'  return rb_bool(rb_real_class(rb_class_of(slf)) == peek(argv))'#10'end'#10#10'#!m Objec',
    't respond_to? m_obj_respond_to'#10'def m_obj_respond_to(slf, argc, argv, blk)'#10'  s = peek(argv)'#10'  s = rb_str_to_sym(s) if rb_type(s) == T_STRING'#10'  return QTRUE if rb_respond_to_raw(slf, s) != 0'#10'  if 1 == 1'#10'    a = locals(2)'#10'    poke(a, s)'#10'    poke(a + 4, ',
    'QFALSE)'#10'    return rb_bool(rb_test(rb_send(slf, :respond_to_missing?, 2, a, 0)))'#10'  end'#10'  return QFALSE'#10'end'#10#10'#!m Object respond_to_missing? m_false'#10'#!m Object method_missing m_obj_mmissing'#10'def m_obj_mmissing(slf, argc, argv, blk)'#10'  rb_raise_nomethod(s',
    'lf, peek(argv)) if argc > 0'#10'  return QNIL'#10'end'#10#10'#!m Object send m_obj_send'#10'#!m Object __send__ m_obj_send'#10'#!m Object public_send m_obj_send'#10'def m_obj_send(slf, argc, argv, blk)'#10'  if argc == 0'#10'    rb_raise($__cArgumentError, "no method name given")'#10'  e',
    'nd'#10'  s = peek(argv)'#10'  s = rb_str_to_sym(s) if rb_type(s) == T_STRING'#10'  return rb_send(slf, s, argc - 1, argv + 4, blk)'#10'end'#10#10'#!m Object method m_obj_method'#10'def m_obj_method(slf, argc, argv, blk)'#10'  s = peek(argv)'#10'  s = rb_str_to_sym(s) if rb_type(s) ==',
    ' T_STRING'#10'  if rb_respond_to_raw(slf, s) == 0'#10'    s2 = rb_str_lit("undefined method `", 18)'#10'    rb_str_cats(s2, rb_sym_cstr(s))'#10'    rb_str_cats(s2, "'' for ")'#10'    rb_str_cat_str(s2, rb_inspect(slf))'#10'    rb_raise_name2($__cNameError, s2, s)'#10'  end'#10'  ret',
    'urn rb_proc_new(fnaddr(:rt_meth_tramp), s, slf, 0, 0, 0, 1)'#10'end'#10#10'#!m Object instance_variable_get m_obj_ivar_get'#10'def m_obj_ivar_get(slf, argc, argv, blk)'#10'  s = peek(argv)'#10'  s = rb_str_to_sym(s) if rb_type(s) == T_STRING'#10'  return rb_ivar_get(slf, s)'#10'e',
    'nd'#10#10'#!m Object instance_variable_set m_obj_ivar_set'#10'def m_obj_ivar_set(slf, argc, argv, blk)'#10'  s = peek(argv)'#10'  s = rb_str_to_sym(s) if rb_type(s) == T_STRING'#10'  return rb_ivar_set(slf, s, peek(argv + 4))'#10'end'#10#10'#!m Object instance_variable_defined? m_o',
    'bj_ivar_defined'#10'def m_obj_ivar_defined(slf, argc, argv, blk)'#10'  s = peek(argv)'#10'  s = rb_str_to_sym(s) if rb_type(s) == T_STRING'#10'  return rb_bool(rb_ivar_defined(slf, s))'#10'end'#10#10'#!m Object instance_variables m_obj_ivars'#10'def m_obj_ivars(slf, argc, argv, b',
    'lk)'#10'  r = rb_ary_new'#10'  t = rt_ivtab(slf)'#10'  return r if t == 0'#10'  i = 0'#10'  while i < peek(t + 4)'#10'    k = peek(peek(t) + 8 * i)'#10'    if peekb(rb_sym_cstr(k) + 1) != 95 or peekb(rb_sym_cstr(k)) != 95'#10'      rb_ary_push(r, k) if peekb(rb_sym_cstr(k)) == 64'#10' ',
    '   end'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10#10'#!m Object instance_eval m_obj_instance_eval'#10'#!m Object instance_exec m_obj_instance_eval'#10'def m_obj_instance_eval(slf, argc, argv, blk)'#10'  if blk == 0'#10'    rb_raise($__cArgumentError, "wrong number of arguments (',
    'given 0, expected 1..3)")'#10'  end'#10'  q = rb_proc_rebind(blk, slf, 0)'#10'  if argc == 0'#10'    a = locals(1)'#10'    poke(a, slf)'#10'    return callp(peek(q + 8), q, 1, a, 0)'#10'  end'#10'  return callp(peek(q + 8), q, argc, argv, 0)'#10'end'#10#10'# objets geles : table d''adresses (',
    'sondage lineaire)'#10'def rt_frz_slot(x)'#10'  if $__frzcap == 0'#10'    $__frzcap = 256'#10'    $__frz = alloc(4 * 256)'#10'    memset($__frz, 0, 4 * 256)'#10'  end'#10'  i = ((x >> 3) * 31) & ($__frzcap - 1)'#10'  while peek($__frz + 4 * i) != 0 and peek($__frz + 4 * i) != x'#10'    ',
    'i = (i + 1) & ($__frzcap - 1)'#10'  end'#10'  return $__frz + 4 * i'#10'end'#10#10'def rt_is_frozen(x)'#10'  return 1 if rb_is_obj(x) == 0'#10'  t = rb_type(x)'#10'  return 1 if t == T_FLOAT or t == T_BIGNUM or t == T_RANGE'#10'  return 0 if $__frzcap == 0'#10'  return 1 if peek(rt_frz_s',
    'lot(x)) == x'#10'  return 0'#10'end'#10#10'#!m Object freeze m_obj_freeze'#10'def m_obj_freeze(slf, argc, argv, blk)'#10'  return slf if rt_is_frozen(slf) != 0'#10'  if ($__frzn + 1) * 2 > $__frzcap'#10'    o = $__frz'#10'    n = $__frzcap'#10'    $__frzcap = n * 2'#10'    $__frz = alloc(4 *',
    ' n * 2)'#10'    memset($__frz, 0, 8 * n)'#10'    i = 0'#10'    while i < n'#10'      poke(rt_frz_slot(peek(o + 4 * i)), peek(o + 4 * i)) if peek(o + 4 * i) != 0'#10'      i += 1'#10'    end'#10'  end'#10'  poke(rt_frz_slot(slf), slf)'#10'  $__frzn += 1'#10'  return slf'#10'end'#10#10'def rt_frz_chec',
    'k(x)'#10'  return 0 if rt_is_frozen(x) == 0'#10'  s = rb_str_lit("can''t modify frozen ", 20)'#10'  rb_str_cat_str(s, rb_class_path(rb_real_class(rb_class_of(x))))'#10'  rb_str_cats(s, ": ")'#10'  rb_str_cat_str(s, rb_send(x, :inspect, 0, 0, 0))'#10'  rb_raise_str($__cFrozen',
    'Error, s)'#10'  return 0'#10'end'#10#10'#!m Object frozen? m_obj_frozen'#10'def m_obj_frozen(slf, argc, argv, blk)'#10'  return rb_bool(rt_is_frozen(slf))'#10'end'#10#10'#!m Object itself m_self'#10#10'#!m Object dup m_obj_dup'#10'#!m Object clone m_obj_dup'#10'def m_obj_dup(slf, argc, argv, blk',
    ')'#10'  t = rb_type(slf)'#10'  if t == T_STRING'#10'    s = rb_str_dup(slf)'#10'    poke(s, peek(slf))'#10'    return s'#10'  end'#10'  if t == T_ARRAY'#10'    a = rb_ary_dup(slf)'#10'    poke(a, peek(slf))'#10'    return a'#10'  end'#10'  return rb_hash_dup(slf) if t == T_HASH'#10'  if t == T_OBJECT'#10,
    '    o = rb_newobj(peek(slf), T_OBJECT, 20)'#10'    n = peek(slf + 12)'#10'    if n > 0'#10'      p = alloc(8 * n)'#10'      memmove(p, peek(slf + 8), 8 * n)'#10'      poke(o + 8, p)'#10'      poke(o + 12, n)'#10'      poke(o + 16, n)'#10'    end'#10'    if rb_search(o, :initialize_copy',
    ') != 0'#10'      a = locals(1)'#10'      poke(a, slf)'#10'      rb_send(o, :initialize_copy, 1, a, 0)'#10'    end'#10'    return o'#10'  end'#10'  if t == T_RANGE'#10'    return rb_range_new(peek(slf + 8), peek(slf + 12), rb_bool(peek(slf + 16)))'#10'  end'#10'  return slf'#10'end'#10#10'#!m Object ',
    'to_s m_obj_to_s'#10'def m_obj_to_s(slf, argc, argv, blk)'#10'  return rb_str_lit("main", 4) if slf == $__main'#10'  if rb_is_class(slf) != 0'#10'    return rb_class_path(slf)'#10'  end'#10'  return rb_any_to_s(slf)'#10'end'#10#10'#!m Object inspect m_obj_inspect'#10'def m_obj_inspect(slf',
    ', argc, argv, blk)'#10'  return rb_str_lit("main", 4) if slf == $__main'#10'  if rb_type(slf) != T_OBJECT'#10'    return rb_send(slf, :to_s, 0, 0, 0)'#10'  end'#10'  me = rb_search(slf, :to_s)'#10'  t = rt_ivtab(slf)'#10'  s = rb_str_lit("#<", 2)'#10'  rb_str_cat_str(s, rb_class_pa',
    'th(rb_real_class(rb_class_of(slf))))'#10'  rt_cat_addr(s, slf)'#10'  n = 0'#10'  if t != 0'#10'    if $__depth > 32'#10'      rb_str_cats(s, " ...>")'#10'      return s'#10'    end'#10'    $__depth += 1'#10'    i = 0'#10'    while i < peek(t + 4)'#10'      k = peek(peek(t) + 8 * i)'#10'      if pe',
    'ekb(rb_sym_cstr(k)) == 64'#10'        if n > 0'#10'          rb_str_cats(s, ",")'#10'        end'#10'        rb_str_cats(s, " ")'#10'        rb_str_cats(s, rb_sym_cstr(k))'#10'        rb_str_cats(s, "=")'#10'        rb_str_cat_str(s, rb_inspect(peek(peek(t) + 8 * i + 4)))'#10'     ',
    '   n += 1'#10'      end'#10'      i += 1'#10'    end'#10'    $__depth -= 1'#10'  end'#10'  rb_str_cats(s, ">")'#10'  return s'#10'end'#10#10'#!m Object initialize m_obj_init'#10'def m_obj_init(slf, argc, argv, blk)'#10'  rb_check_arity(argc, 0, 0)'#10'  return 0'#10'end'#10#10'#!m Object extend m_obj_extend'#10'd',
    'ef m_obj_extend(slf, argc, argv, blk)'#10'  if rb_is_class(slf) == 0'#10'    # objet : inclusion dans sa classe singleton'#10'    k = rb_singleton_of(slf)'#10'    i = 0'#10'    while i < argc'#10'      rb_funcall1(k, :include, peek(argv + 4 * i))'#10'      i += 1'#10'    end'#10'    re',
    'turn slf'#10'  end'#10'  i = 0'#10'  while i < argc'#10'    if peek(slf + 40) == 0'#10'      poke(slf + 40, rb_ary_new)'#10'    end'#10'    rb_ary_push(peek(slf + 40), peek(argv + 4 * i))'#10'    i += 1'#10'  end'#10'  rb_cache_clear'#10'  return slf'#10'end'#10#10'#!m Object define_singleton_method m_o',
    'bj_def_single'#10'def m_obj_def_single(slf, argc, argv, blk)'#10'  s = peek(argv)'#10'  b = blk'#10'  b = peek(argv + 4) if argc > 1'#10'  if rb_is_class(slf) == 0'#10'    rb_add_method(rb_singleton_of(slf), s, fnaddr(:rt_dm_tramp), b, 0)'#10'    return s'#10'  end'#10'  rb_add_method(',
    'slf, s, fnaddr(:rt_dm_tramp), b, 1)'#10'  return s'#10'end'#10#10'#!m Object Integer m_k_integer'#10'def m_k_integer(slf, argc, argv, blk)'#10'  x = peek(argv)'#10'  t = rb_type(x)'#10'  return x if t == T_FIXNUM or t == T_BIGNUM'#10'  if t == T_FLOAT'#10'    d = locals(2)'#10'    ftrunc(d, ',
    'x + 8)'#10'    return rt_d_to_int(d)'#10'  end'#10'  if t == T_STRING'#10'    base = 10'#10'    base = peek(argv + 4) >> 1 if argc > 1 and peek(argv + 4) & 1 != 0'#10'    v = rt_str_to_i(x, base, 1)'#10'    if v == QUNDEF'#10'      if argc > 1 and peek(argv + 4) == QFALSE'#10'        r',
    'eturn 0'#10'      end'#10'      s = rb_str_lit("invalid value for Integer(): ", 29)'#10'      rb_str_cat_str(s, rb_inspect(x))'#10'      rb_raise_str($__cArgumentError, s)'#10'    end'#10'    return v'#10'  end'#10'  if t == T_NIL'#10'    rb_raise($__cTypeError, "can''t convert nil into',
    ' Integer")'#10'  end'#10'  return rb_send(x, :to_i, 0, 0, 0)'#10'end'#10#10'#!m Object Float m_k_float'#10'def m_k_float(slf, argc, argv, blk)'#10'  x = peek(argv)'#10'  t = rb_type(x)'#10'  return x if t == T_FLOAT'#10'  if t == T_FIXNUM or t == T_BIGNUM'#10'    d = locals(2)'#10'    rt_num_d(x',
    ', d)'#10'    return rb_float_new(d)'#10'  end'#10'  if t == T_STRING'#10'    v = rt_str_to_f(x, 1)'#10'    if v == QUNDEF'#10'      if argc > 1 and peek(argv + 4) == QFALSE'#10'        return 0'#10'      end'#10'      s = rb_str_lit("invalid value for Float(): ", 27)'#10'      rb_str_cat_s',
    'tr(s, rb_inspect(x))'#10'      rb_raise_str($__cArgumentError, s)'#10'    end'#10'    return v'#10'  end'#10'  if t == T_NIL'#10'    rb_raise($__cTypeError, "can''t convert nil into Float")'#10'  end'#10'  return rb_send(x, :to_f, 0, 0, 0)'#10'end'#10#10'#!m Object String m_k_string'#10'def m_k_s',
    'tring(slf, argc, argv, blk)'#10'  return rb_obj_as_string(peek(argv))'#10'end'#10#10'#!m Object Array m_k_array'#10'def m_k_array(slf, argc, argv, blk)'#10'  return rb_splat_to_ary(peek(argv))'#10'end'#10#10'#!m Object __raise m_k_raise'#10'def m_k_raise(slf, argc, argv, blk)'#10'  rb_exc_',
    'raise(peek(argv))'#10'  return 0'#10'end'#10#10'#!m Object __lineno m_k_lineno'#10'def m_k_lineno(slf, argc, argv, blk)'#10'  return rb_fix($__line & 65535)'#10'end'#10#10'#!m Object __ticks m_k_ticks'#10'def m_k_ticks(slf, argc, argv, blk)'#10'  return rb_int_from_raw(os_ticks)'#10'end'#10#10'#!m O',
    'bject __localtime m_k_localtime'#10'def m_k_localtime(slf, argc, argv, blk)'#10'  t = locals(6)'#10'  os_localtime(t)'#10'  r = rb_ary_new'#10'  i = 0'#10'  while i < 6'#10'    rb_ary_push(r, rb_fix(peek(t + 4 * i)))'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10#10'#!m Object __platform m_k_pl',
    'atform'#10'def m_k_platform(slf, argc, argv, blk)'#10'#IF OS2'#10'  return rb_str_lit("i386-os2", 8)'#10'#ELSIF WIN32'#10'  return rb_str_lit("i386-mswin32", 12)'#10'#ELSIF DOS'#10'  return rb_str_lit("i86-msdos", 9)'#10'#ELSE'#10'  return rb_str_lit("i386-linux", 10)'#10'#END'#10'end'#10#10'#!m Obj',
    'ect __argv m_k_argv'#10'def m_k_argv(slf, argc, argv, blk)'#10'  return rt_args'#10'end'#10#10'# arguments de la ligne de commande (tableau de chaines)'#10'def rt_args'#10'  r = rb_ary_new'#10'  s = 0'#10'#IF LINUX'#10'  p = startup(0)'#10'  n = peek(p)'#10'  i = 1'#10'  while i < n'#10'    rb_ary_push(',
    'r, rb_str_cstr(peek(p + 4 * (i + 1))))'#10'    i += 1'#10'  end'#10'  return r'#10'#ELSIF DOS'#10'  # queue de commande du PSP : longueur en 80h, texte en 81h'#10'  psp = startup(0)'#10'  c = psp + 128'#10'  n = peekb(c)'#10'  s = rb_str_lit(c + 1, n)'#10'#ELSIF WIN32'#10'  s = rb_str_cstr(Get',
    'CommandLineA())'#10'  s = rt_skip_arg0(s)'#10'#ELSE'#10'  # OS/2 : nom du programme, zero, puis les arguments'#10'  p = startup(0)'#10'  p += rt_zlen(p) + 1 if p != 0'#10'  s = rb_str_lit("", 0)'#10'  s = rb_str_cstr(p) if p != 0'#10'#END'#10'  rt_split_args(r, s)'#10'  return r'#10'end'#10#10'def r',
    't_skip_arg0(s)'#10'  p = peek(s + 16)'#10'  n = peek(s + 8)'#10'  i = 0'#10'  q = 0'#10'  while i < n'#10'    c = peekb(p + i)'#10'    if c == 34'#10'      q = 1 - q'#10'    elsif c == 32 and q == 0'#10'      break'#10'    end'#10'    i += 1'#10'  end'#10'  return rb_str_lit(p + i, n - i)'#10'end'#10#10'def rt_spli',
    't_args(r, s)'#10'  p = peek(s + 16)'#10'  n = peek(s + 8)'#10'  i = 0'#10'  while i < n'#10'    while i < n and peekb(p + i) <= 32'#10'      i += 1'#10'    end'#10'    break if i >= n'#10'    a = rb_str_lit("", 0)'#10'    q = 0'#10'    while i < n'#10'      c = peekb(p + i)'#10'      if c == 34'#10'      ',
    '  q = 1 - q'#10'      elsif c <= 32 and q == 0'#10'        break'#10'      else'#10'        rb_str_catc(a, c)'#10'      end'#10'      i += 1'#10'    end'#10'    rb_ary_push(r, a)'#10'  end'#10'  return 0'#10'end'#10#10'# ---------------- Module et Class ----------------'#10#10'#!m Class new m_class_new'#10'de',
    'f m_class_new(slf, argc, argv, blk)'#10'  if slf == $__cClass'#10'    sup = $__cObject'#10'    sup = peek(argv) if argc > 0'#10'    c = rb_class_alloc(0, sup, T_CLASS)'#10'    if $__inherited != 0'#10'      a = locals(1)'#10'      poke(a, c)'#10'      rb_send(sup, :inherited, 1, a,',
    ' 0)'#10'    end'#10'    if blk != 0'#10'      q = rb_proc_rebind(blk, c, 0)'#10'      a = locals(1)'#10'      poke(a, c)'#10'      callp(peek(q + 8), q, 1, a, 0)'#10'    end'#10'    return c'#10'  end'#10'  if slf == $__cModule'#10'    c = rb_class_alloc(0, 0, T_MODULE)'#10'    if blk != 0'#10'      q',
    ' = rb_proc_rebind(blk, c, 0)'#10'      callp(peek(q + 8), q, 0, 0, 0)'#10'    end'#10'    return c'#10'  end'#10'  o = rb_alloc_instance(slf)'#10'  rb_send(o, :initialize, argc, argv, blk)'#10'  return o'#10'end'#10#10'def rb_alloc_instance(c)'#10'  t = peek(c + 48)'#10'  if t == T_STRING'#10'    re',
    'turn rb_str_alloc(c, 16)'#10'  end'#10'  return rb_ary_alloc(c, 4) if t == T_ARRAY'#10'  return rb_hash_alloc(c) if t == T_HASH'#10'  if t == T_RANGE'#10'    return rb_newobj(c, T_RANGE, 20)'#10'  end'#10'  if t != T_OBJECT'#10'    s = rb_str_lit("allocator undefined for ", 24)'#10'   ',
    ' rb_str_cat_str(s, rb_class_path(c))'#10'    rb_raise_str($__cTypeError, s)'#10'  end'#10'  if peekb(c + 4) == T_MODULE'#10'    s = rb_str_lit("undefined method `new'' for module ", 34)'#10'    rb_str_cat_str(s, rb_class_path(c))'#10'    rb_raise_str($__cNoMethodError, s)'#10'  ',
    'end'#10'  return rb_newobj(c, T_OBJECT, 20)'#10'end'#10#10'#!m Class allocate m_class_allocate'#10'def m_class_allocate(slf, argc, argv, blk)'#10'  return rb_alloc_instance(slf)'#10'end'#10#10'#!m Class superclass m_class_super'#10'def m_class_super(slf, argc, argv, blk)'#10'  return peek(',
    'slf + 12)'#10'end'#10#10'#!m Module name m_mod_name'#10'def m_mod_name(slf, argc, argv, blk)'#10'  return 0 if peek(slf + 8) == 0'#10'  return rb_class_path(slf)'#10'end'#10#10'#!m Module to_s m_mod_to_s'#10'#!m Module inspect m_mod_to_s'#10'def m_mod_to_s(slf, argc, argv, blk)'#10'  return rb',
    '_class_path(slf)'#10'end'#10#10'#!m Module === m_mod_eqq'#10'def m_mod_eqq(slf, argc, argv, blk)'#10'  return rb_bool(rb_obj_is_kind(peek(argv), slf))'#10'end'#10#10'#!m Module == m_obj_equal'#10'#!m Module hash m_obj_hash'#10#10'#!m Module include m_mod_include'#10'def m_mod_include(slf, ar',
    'gc, argv, blk)'#10'  i = 0'#10'  while i < argc'#10'    m = peek(argv + 4 * i)'#10'    if rb_is_class(m) == 0 or peekb(m + 4) != T_MODULE'#10'      rb_raise($__cTypeError, "wrong argument type (expected Module)")'#10'    end'#10'    if peek(slf + 36) == 0'#10'      poke(slf + 36, r',
    'b_ary_new)'#10'    end'#10'    if rb_test(m_ary_include(peek(slf + 36), 1, argv + 4 * i, 0)) == 0'#10'      rb_ary_push(peek(slf + 36), m)'#10'      if rb_search_single(m, :included) != 0'#10'        a = locals(1)'#10'        poke(a, slf)'#10'        rb_send(m, :included, 1, a,',
    ' 0)'#10'      end'#10'    end'#10'    i += 1'#10'  end'#10'  rb_cache_clear'#10'  return slf'#10'end'#10#10'#!m Module prepend m_mod_include'#10#10'#!m Module include? m_mod_include_p'#10'def m_mod_include_p(slf, argc, argv, blk)'#10'  m = peek(argv)'#10'  return QFALSE if m == slf'#10'  a = rb_ancestors(',
    'slf)'#10'  return m_ary_include(a, 1, argv, 0)'#10'end'#10#10'#!m Module ancestors m_mod_ancestors'#10'def m_mod_ancestors(slf, argc, argv, blk)'#10'  a = rb_ancestors(slf)'#10'  if peekb(slf + 4) == T_CLASS'#10'    rb_ary_push(a, $__cBasicObject) if $__cBasicObject != 0'#10'  end'#10'  ',
    'return a'#10'end'#10#10'#!m Module < m_mod_lt'#10'def m_mod_lt(slf, argc, argv, blk)'#10'  c = peek(argv)'#10'  return QFALSE if c == slf'#10'  a = rb_ancestors(slf)'#10'  return QTRUE if rb_test(m_ary_include(a, 1, argv, 0)) != 0'#10'  a = rb_ancestors(c)'#10'  x = locals(1)'#10'  poke(x, s',
    'lf)'#10'  return QFALSE if rb_test(m_ary_include(a, 1, x, 0)) != 0'#10'  return 0'#10'end'#10#10'#!m Module <= m_mod_le'#10'def m_mod_le(slf, argc, argv, blk)'#10'  return QTRUE if peek(argv) == slf'#10'  return m_mod_lt(slf, argc, argv, blk)'#10'end'#10#10'def rt_attr_get(slf, argc, argv,',
    ' blk)'#10'  rb_check_arity(argc, 0, 0) if argc != 0'#10'  return rb_ivar_get(slf, peek($__curme + 12))'#10'end'#10#10'def rt_attr_set(slf, argc, argv, blk)'#10'  return rb_ivar_set(slf, peek($__curme + 12), peek(argv))'#10'end'#10#10'def rt_ivname(s)'#10'  t = rb_str_lit("@", 1)'#10'  rb_s',
    'tr_cats(t, rb_sym_cstr(s))'#10'  return rb_str_to_sym(t)'#10'end'#10#10'def rt_setname(s)'#10'  t = rb_str_cstr(rb_sym_cstr(s))'#10'  rb_str_cats(t, "=")'#10'  return rb_str_to_sym(t)'#10'end'#10#10'def rt_symarg(v)'#10'  return rb_str_to_sym(v) if rb_type(v) == T_STRING'#10'  return v'#10'end'#10#10'# ',
    'mode 1 lecture, 2 ecriture, 3 les deux'#10'def rt_attr(slf, argc, argv, mode)'#10'  r = rb_ary_new'#10'  i = 0'#10'  while i < argc'#10'    s = rt_symarg(peek(argv + 4 * i))'#10'    iv = rt_ivname(s)'#10'    if mode & 1 != 0'#10'      rb_add_method(slf, s, fnaddr(:rt_attr_get), iv,',
    ' 0)'#10'      rb_ary_push(r, s)'#10'    end'#10'    if mode & 2 != 0'#10'      w = rt_setname(s)'#10'      rb_add_method(slf, w, fnaddr(:rt_attr_set), iv, 0)'#10'      rb_ary_push(r, w)'#10'    end'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10#10'#!m Module attr_reader m_mod_attr_reader'#10'#!m Mo',
    'dule attr m_mod_attr_reader'#10'def m_mod_attr_reader(slf, argc, argv, blk)'#10'  return rt_attr(slf, argc, argv, 1)'#10'end'#10'#!m Module attr_writer m_mod_attr_writer'#10'def m_mod_attr_writer(slf, argc, argv, blk)'#10'  return rt_attr(slf, argc, argv, 2)'#10'end'#10'#!m Module ',
    'attr_accessor m_mod_attr_accessor'#10'def m_mod_attr_accessor(slf, argc, argv, blk)'#10'  return rt_attr(slf, argc, argv, 3)'#10'end'#10#10'#!m Module define_method m_mod_define_method'#10'def m_mod_define_method(slf, argc, argv, blk)'#10'  s = rt_symarg(peek(argv))'#10'  b = blk',
    #10'  b = rb_to_block(peek(argv + 4)) if argc > 1'#10'  if rb_is_class(slf) == 0'#10'    rb_add_method(rb_class_of(slf), s, fnaddr(:rt_dm_tramp), b, 0)'#10'  else'#10'    rb_add_method(slf, s, fnaddr(:rt_dm_tramp), b, 0)'#10'  end'#10'  return s'#10'end'#10#10'def rb_alias(slf, new, old',
    ', mode)'#10'  c = slf'#10'  single = 0'#10'  if mode == 2 or rb_is_class(slf) == 0'#10'    c = $__cObject'#10'    c = rb_class_of(slf) if mode != 2'#10'  end'#10'  if mode == 1'#10'    single = 1'#10'  end'#10'  if single != 0'#10'    me = rb_search_single(c, old)'#10'  else'#10'    me = rb_search_met',
    'hod(c, old)'#10'  end'#10'  if me == 0'#10'    s = rb_str_lit("undefined method `", 18)'#10'    rb_str_cats(s, rb_sym_cstr(old))'#10'    rb_str_cats(s, "'' for class `")'#10'    rb_str_cat_str(s, rb_class_path(c))'#10'    rb_str_cats(s, "''")'#10'    rb_raise_name2($__cNameError, s, ',
    'old)'#10'  end'#10'  ne = rb_add_method(c, new, peek(me + 8), peek(me + 12), single)'#10'  poke(ne + 16, peek(me + 16))'#10'  return 0'#10'end'#10#10'#!m Module alias_method m_mod_alias_method'#10'def m_mod_alias_method(slf, argc, argv, blk)'#10'  rb_alias(slf, rt_symarg(peek(argv)),',
    ' rt_symarg(peek(argv + 4)), 0)'#10'  return rt_symarg(peek(argv))'#10'end'#10#10'#!m Module private m_mod_visibility'#10'#!m Module public m_mod_visibility'#10'#!m Module protected m_mod_visibility'#10'#!m Module private_constant m_nil'#10'#!m Module public_constant m_nil'#10'#!m Mod',
    'ule private_class_method m_nil'#10'#!m Module public_class_method m_nil'#10'#!m Module module_function m_mod_modfunc'#10'#!m Object private m_mod_visibility'#10'#!m Object public m_mod_visibility'#10'def m_mod_visibility(slf, argc, argv, blk)'#10'  return 0 if argc == 0'#10'  r',
    'eturn peek(argv)'#10'end'#10#10'def m_mod_modfunc(slf, argc, argv, blk)'#10'  i = 0'#10'  while i < argc'#10'    s = rt_symarg(peek(argv + 4 * i))'#10'    me = rb_search_method(slf, s)'#10'    rb_add_method(slf, s, peek(me + 8), peek(me + 12), 1) if me != 0'#10'    i += 1'#10'  end'#10'  ret',
    'urn 0'#10'end'#10#10'#!m Module method_defined? m_mod_method_defined'#10'#!m Module public_method_defined? m_mod_method_defined'#10'#!m Module instance_methods m_mod_instance_methods'#10'def m_mod_method_defined(slf, argc, argv, blk)'#10'  return rb_bool(rb_search_method(slf,',
    ' rt_symarg(peek(argv))) != 0)'#10'end'#10#10'def m_mod_instance_methods(slf, argc, argv, blk)'#10'  r = rb_ary_new'#10'  me = peek(slf + 16)'#10'  while me != 0'#10'    q = peek(me + 4)'#10'    rb_ary_push(r, q) if q != :initialize and q != :initialize_copy and q != :method_missi',
    'ng and q != :respond_to_missing?'#10'    me = peek(me)'#10'  end'#10'  r = m_ary_reverse(r, 0, 0, 0)'#10'  if argc == 0 or rb_test(peek(argv)) != 0'#10'    s = peek(slf + 12)'#10'    while s != 0'#10'      rb_ary_concat(r, m_mod_instance_methods(s, 1, rt_one(QFALSE), 0)) if s !',
    '= $__cObject and s != $__cBasicObject'#10'      s = peek(s + 12)'#10'    end'#10'  end'#10'  return r'#10'end'#10#10'#!m Module const_get m_mod_const_get'#10'def m_mod_const_get(slf, argc, argv, blk)'#10'  return rb_const_get_under(slf, rt_symarg(peek(argv)))'#10'end'#10#10'#!m Module const_se',
    't m_mod_const_set'#10'def m_mod_const_set(slf, argc, argv, blk)'#10'  return rb_const_set(slf, rt_symarg(peek(argv)), peek(argv + 4))'#10'end'#10#10'#!m Module const_defined? m_mod_const_defined'#10'def m_mod_const_defined(slf, argc, argv, blk)'#10'  return rb_bool(rb_const_d',
    'efined_under(slf, rt_symarg(peek(argv))))'#10'end'#10#10'#!m Module constants m_mod_constants'#10'def m_mod_constants(slf, argc, argv, blk)'#10'  r = rb_ary_new'#10'  i = 0'#10'  while i < peek(slf + 28)'#10'    rb_ary_push(r, peek(peek(slf + 24) + 8 * i))'#10'    i += 1'#10'  end'#10'  retu',
    'rn r'#10'end'#10#10'#!m Module class_eval m_mod_class_eval'#10'#!m Module module_eval m_mod_class_eval'#10'#!m Module class_exec m_mod_class_eval'#10'#!m Module module_exec m_mod_class_eval'#10'def m_mod_class_eval(slf, argc, argv, blk)'#10'  q = rb_proc_rebind(blk, slf, 0)'#10'  if ',
    'argc == 0'#10'    a = locals(1)'#10'    poke(a, slf)'#10'    return callp(peek(q + 8), q, 1, a, 0)'#10'  end'#10'  return callp(peek(q + 8), q, argc, argv, 0)'#10'end'#10#10'#!m Module class_variable_get m_mod_cvar_get'#10'def m_mod_cvar_get(slf, argc, argv, blk)'#10'  return rb_cvar_get',
    '(slf, rt_symarg(peek(argv)))'#10'end'#10'#!m Module class_variable_set m_mod_cvar_set'#10'def m_mod_cvar_set(slf, argc, argv, blk)'#10'  return rb_cvar_set(slf, rt_symarg(peek(argv)), peek(argv + 4))'#10'end'#10'#!m Module instance_method m_mod_instance_method'#10'def m_mod_ins',
    'tance_method(slf, argc, argv, blk)'#10'  return rt_symarg(peek(argv))'#10'end'#10#10'# ---------------- nil, true, false ----------------'#10#10'#!m NilClass to_s m_nil_to_s'#10'def m_nil_to_s(slf, argc, argv, blk)'#10'  return rb_str_lit("", 0)'#10'end'#10'#!m NilClass to_a m_nil_to_a',
    #10'def m_nil_to_a(slf, argc, argv, blk)'#10'  return rb_ary_new'#10'end'#10'#!m NilClass inspect m_nil_inspect'#10'def m_nil_inspect(slf, argc, argv, blk)'#10'  return rb_str_lit("nil", 3)'#10'end'#10'#!m NilClass to_i m_nil_to_i'#10'def m_nil_to_i(slf, argc, argv, blk)'#10'  return 1'#10'en',
    'd'#10'#!m NilClass to_f m_nil_to_f'#10'def m_nil_to_f(slf, argc, argv, blk)'#10'  return rb_float_raw(0)'#10'end'#10'#!m NilClass to_h m_nil_to_h'#10'def m_nil_to_h(slf, argc, argv, blk)'#10'  return rb_hash_new'#10'end'#10'#!m NilClass & m_false'#10'#!m NilClass | m_bool_or'#10'#!m FalseClass',
    ' & m_false'#10'#!m FalseClass | m_bool_or'#10'#!m FalseClass ^ m_bool_or'#10'def m_bool_or(slf, argc, argv, blk)'#10'  return rb_bool(rb_test(peek(argv)))'#10'end'#10'#!m TrueClass & m_bool_or'#10'#!m TrueClass | m_true'#10'#!m TrueClass ^ m_true_xor'#10'def m_true_xor(slf, argc, argv,',
    ' blk)'#10'  return rb_bool(rb_test(peek(argv)) == 0)'#10'end'#10'#!m TrueClass to_s m_true_to_s'#10'#!m TrueClass inspect m_true_to_s'#10'def m_true_to_s(slf, argc, argv, blk)'#10'  return rb_str_lit("true", 4)'#10'end'#10'#!m FalseClass to_s m_false_to_s'#10'#!m FalseClass inspect m_f',
    'alse_to_s'#10'def m_false_to_s(slf, argc, argv, blk)'#10'  return rb_str_lit("false", 5)'#10'end'#10#10'# ---------------- symboles ----------------'#10#10'#!m Symbol to_s m_sym_to_s'#10'#!m Symbol id2name m_sym_to_s'#10'#!m Symbol name m_sym_to_s'#10'def m_sym_to_s(slf, argc, argv, bl',
    'k)'#10'  return rb_sym_str(slf)'#10'end'#10'#!m Symbol to_sym m_self'#10'#!m Symbol to_proc m_sym_to_proc'#10'def m_sym_to_proc(slf, argc, argv, blk)'#10'  return rb_to_block(slf)'#10'end'#10'#!m Symbol inspect m_sym_inspect'#10'def m_sym_inspect(slf, argc, argv, blk)'#10'  s = rb_str_lit(',
    '":", 1)'#10'  p = rb_sym_cstr(slf)'#10'  if rt_sym_simple(p) != 0'#10'    rb_str_cats(s, p)'#10'    return s'#10'  end'#10'  rb_str_cat_str(s, rb_str_inspect(rb_str_cstr(p)))'#10'  return s'#10'end'#10#10'def rt_sym_simple(p)'#10'  n = rt_zlen(p)'#10'  return 0 if n == 0'#10'  c = peekb(p)'#10'  i = 0'#10' ',
    ' if c == 64 or c == 36'#10'    i = 1'#10'    i = 2 if peekb(p + 1) == 64'#10'  else'#10'    if c < 65 and c != 95'#10'      # operateurs'#10'      return 1 if rt_sym_isop(p) != 0'#10'      return 0'#10'    end'#10'    return 1 if rt_sym_isop(p) != 0'#10'  end'#10'  return 0 if i >= n'#10'  c = pee',
    'kb(p + i)'#10'  return 0 if c >= 48 and c <= 57'#10'  while i < n'#10'    c = peekb(p + i)'#10'    ok = 0'#10'    ok = 1 if c >= 48 and c <= 57'#10'    ok = 1 if c >= 65 and c <= 90'#10'    ok = 1 if c >= 97 and c <= 122'#10'    ok = 1 if c == 95 or c >= 128'#10'    if ok == 0'#10'      re',
    'turn 1 if i == n - 1 and (c == 63 or c == 33 or c == 61)'#10'      return 0'#10'    end'#10'    i += 1'#10'  end'#10'  return 1'#10'end'#10#10'def rt_sym_isop(p)'#10'  s = rb_str_cstr(p)'#10'  ops = "+ - * / % ** == != < > <= >= <=> === =~ ! [] []= << >> & | ^ ~ +@ -@ "'#10'  i = 0'#10'  n = rt_',
    'zlen(ops)'#10'  st = 0'#10'  while i < n'#10'    if peekb(ops + i) == 32'#10'      if i - st == peek(s + 8) and rt_memeq(ops + st, peek(s + 16), i - st) != 0'#10'        return 1'#10'      end'#10'      st = i + 1'#10'    end'#10'    i += 1'#10'  end'#10'  return 0'#10'end'#10#10'#!m Symbol <=> m_sym_cm',
    'p'#10'def m_sym_cmp(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  return 0 if rb_type(b) != T_SYMBOL'#10'  return rb_fix(rb_str_cmp(rb_sym_str(slf), rb_sym_str(b)))'#10'end'#10'#!m Symbol length m_sym_length'#10'#!m Symbol size m_sym_length'#10'def m_sym_length(slf, argc, argv, ',
    'blk)'#10'  return rb_fix(rt_zlen(rb_sym_cstr(slf)))'#10'end'#10'#!m Symbol hash m_obj_hash'#10'# ---------------- chaines : methodes de String ----------------'#10#10'def rt_str_check(v)'#10'  if rb_type(v) != T_STRING'#10'    s = rb_str_lit("no implicit conversion of ", 26)'#10'    ',
    't = rb_type(v)'#10'    if t == T_NIL'#10'      rb_str_cats(s, "nil")'#10'    else'#10'      rb_str_cat_str(s, rb_class_path(rb_class_of(v)))'#10'    end'#10'    rb_str_cats(s, " into String")'#10'    rb_raise_str($__cTypeError, s)'#10'  end'#10'  return v'#10'end'#10#10'def rt_str_new_like(slf, ',
    'p, n)'#10'  return rb_str_lit(p, n)'#10'end'#10#10'#!m String initialize m_str_init'#10'def m_str_init(slf, argc, argv, blk)'#10'  poke(slf + 8, 0)'#10'  rb_str_cat_str(slf, rt_str_check(peek(argv))) if argc > 0 and rb_type(peek(argv)) == T_STRING'#10'  return 0'#10'end'#10#10'#!m String l',
    'ength m_str_len'#10'#!m String size m_str_len'#10'#!m String bytesize m_str_len'#10'def m_str_len(slf, argc, argv, blk)'#10'  return rb_fix(peek(slf + 8))'#10'end'#10#10'#!m String empty? m_str_empty'#10'def m_str_empty(slf, argc, argv, blk)'#10'  return rb_bool(peek(slf + 8) == 0)'#10'e',
    'nd'#10#10'#!m String to_s m_self'#10'#!m String to_str m_self'#10'#!m String -@ m_self'#10'#!m String +@ m_str_dup'#10'#!m String dup m_str_dup'#10'#!m String b m_str_dup'#10'#!m String scrub m_str_dup'#10'#!m String encode m_str_dup'#10'#!m String unicode_normalize m_str_dup'#10'#!m String ',
    'force_encoding m_self'#10'#!m String valid_encoding? m_true'#10'#!m String ascii_only? m_str_ascii'#10'def m_str_dup(slf, argc, argv, blk)'#10'  return rb_str_dup(slf)'#10'end'#10'def m_str_ascii(slf, argc, argv, blk)'#10'  i = 0'#10'  while i < peek(slf + 8)'#10'    return QFALSE if p',
    'eekb(peek(slf + 16) + i) >= 128'#10'    i += 1'#10'  end'#10'  return QTRUE'#10'end'#10#10'#!m String getbyte m_str_getbyte'#10'def m_str_getbyte(slf, argc, argv, blk)'#10'  i = rt_toint(peek(argv))'#10'  n = peek(slf + 8)'#10'  i += n if i < 0'#10'  return 0 if i < 0 or i >= n'#10'  return rb_f',
    'ix(peekb(peek(slf + 16) + i))'#10'end'#10#10'#!m String setbyte m_str_setbyte'#10'def m_str_setbyte(slf, argc, argv, blk)'#10'  i = rt_toint(peek(argv))'#10'  n = peek(slf + 8)'#10'  i += n if i < 0'#10'  rb_raise($__cIndexError, "index out of string") if i < 0 or i >= n'#10'  pokeb(',
    'peek(slf + 16) + i, rt_toint(peek(argv + 4)))'#10'  return peek(argv + 4)'#10'end'#10#10'#!m String ord m_str_ord'#10'def m_str_ord(slf, argc, argv, blk)'#10'  rb_raise($__cArgumentError, "empty string") if peek(slf + 8) == 0'#10'  return rb_fix(peekb(peek(slf + 16)))'#10'end'#10#10'#!',
    'm String chr m_str_chr'#10'def m_str_chr(slf, argc, argv, blk)'#10'  return rb_str_lit(peek(slf + 16), 1) if peek(slf + 8) > 0'#10'  return rb_str_lit("", 0)'#10'end'#10#10'def rt_str_sub(slf, b, len)'#10'  n = peek(slf + 8)'#10'  return 0 if b > n or b < 0 or len < 0'#10'  len = n -',
    ' b if b + len > n'#10'  return rb_str_lit(peek(slf + 16) + b, len)'#10'end'#10#10'# recherche de t dans s a partir de st ; -1 si absente'#10'def rt_str_index(s, t, st)'#10'  n = peek(s + 8)'#10'  m = peek(t + 8)'#10'  p = peek(s + 16)'#10'  q = peek(t + 16)'#10'  i = st'#10'  return -1 if i ',
    '< 0'#10'  while i + m <= n'#10'    if m == 0 or peekb(p + i) == peekb(q)'#10'      return i if rt_memeq(p + i, q, m) != 0'#10'    end'#10'    i += 1'#10'  end'#10'  return -1'#10'end'#10#10'def rt_str_rindex(s, t, st)'#10'  n = peek(s + 8)'#10'  m = peek(t + 8)'#10'  i = st'#10'  i = n - m if i > n - m'#10,
    '  while i >= 0'#10'    return i if rt_memeq(peek(s + 16) + i, peek(t + 16), m) != 0'#10'    i -= 1'#10'  end'#10'  return -1'#10'end'#10#10'def rt_is_regexp(v)'#10'  return 0 if rb_type(v) != T_OBJECT'#10'  return 1 if peek(v) == $__cRegexp'#10'  return 0'#10'end'#10#10'#!m Object __regexp? m_obj_',
    'is_regexp'#10'def m_obj_is_regexp(slf, argc, argv, blk)'#10'  return rb_bool(rt_is_regexp(peek(argv)))'#10'end'#10#10'#!m String [] m_str_aref'#10'#!m String slice m_str_aref'#10'def m_str_aref(slf, argc, argv, blk)'#10'  x = peek(argv)'#10'  n = peek(slf + 8)'#10'  if rt_is_regexp(x) !=',
    ' 0'#10'    return rb_send(slf, :__re_aref, argc, argv, blk)'#10'  end'#10'  if argc == 2'#10'    b = rt_toint(x)'#10'    b += n if b < 0'#10'    return 0 if b < 0'#10'    return rt_str_sub(slf, b, rt_toint(peek(argv + 4)))'#10'  end'#10'  if x & 1 != 0'#10'    i = x >> 1'#10'    i += n if i < ',
    '0'#10'    return 0 if i < 0 or i >= n'#10'    return rb_str_lit(peek(slf + 16) + i, 1)'#10'  end'#10'  t = rb_type(x)'#10'  if t == T_RANGE'#10'    se = locals(2)'#10'    return 0 if rt_range_beg_len(x, n, se) == 0'#10'    return rt_str_sub(slf, peek(se), peek(se + 4))'#10'  end'#10'  if t',
    ' == T_STRING'#10'    return 0 if rt_str_index(slf, x, 0) < 0'#10'    return rb_str_dup(x)'#10'  end'#10'  i = rt_toint(x)'#10'  i += n if i < 0'#10'  return 0 if i < 0 or i >= n'#10'  return rb_str_lit(peek(slf + 16) + i, 1)'#10'end'#10#10'def rt_str_splice(slf, b, len, v)'#10'  n = peek(slf',
    ' + 8)'#10'  len = n - b if b + len > n'#10'  m = peek(v + 8)'#10'  tail = n - b - len'#10'  tmp = alloc(tail + 1)'#10'  memmove(tmp, peek(slf + 16) + b + len, tail) if tail > 0'#10'  poke(slf + 8, b)'#10'  rb_str_cat_str(slf, v)'#10'  rb_str_cat(slf, tmp, tail)'#10'  return 0'#10'end'#10#10'#!m ',
    'String []= m_str_aset'#10'def m_str_aset(slf, argc, argv, blk)'#10'  x = peek(argv)'#10'  n = peek(slf + 8)'#10'  if rt_is_regexp(x) != 0'#10'    return rb_send(slf, :__re_aset, argc, argv, blk)'#10'  end'#10'  if argc == 3'#10'    b = rt_toint(x)'#10'    b += n if b < 0'#10'    rb_raise($',
    '__cIndexError, "index out of string") if b < 0 or b > n'#10'    rt_str_splice(slf, b, rt_toint(peek(argv + 4)), rt_str_check(peek(argv + 8)))'#10'    return peek(argv + 8)'#10'  end'#10'  v = rt_str_check(peek(argv + 4))'#10'  t = rb_type(x)'#10'  if t == T_RANGE'#10'    se = l',
    'ocals(2)'#10'    rb_raise($__cRangeError, "range out of string") if rt_range_beg_len(x, n, se) == 0'#10'    rt_str_splice(slf, peek(se), peek(se + 4), v)'#10'    return v'#10'  end'#10'  if t == T_STRING'#10'    i = rt_str_index(slf, x, 0)'#10'    rb_raise($__cIndexError, "stri',
    'ng not matched") if i < 0'#10'    rt_str_splice(slf, i, peek(x + 8), v)'#10'    return v'#10'  end'#10'  i = rt_toint(x)'#10'  i += n if i < 0'#10'  rb_raise($__cIndexError, "index out of string") if i < 0 or i >= n'#10'  rt_str_splice(slf, i, 1, v)'#10'  return v'#10'end'#10#10'#!m String +',
    ' m_str_plus'#10'def m_str_plus(slf, argc, argv, blk)'#10'  b = rt_str_check(peek(argv))'#10'  r = rb_str_alloc($__cString, peek(slf + 8) + peek(b + 8))'#10'  rb_str_cat_str(r, slf)'#10'  rb_str_cat_str(r, b)'#10'  return r'#10'end'#10#10'#!m String * m_str_times'#10'def m_str_times(slf, ',
    'argc, argv, blk)'#10'  k = rt_toint(peek(argv))'#10'  rb_raise($__cArgumentError, "negative argument") if k < 0'#10'  r = rb_str_alloc($__cString, peek(slf + 8) * k)'#10'  while k > 0'#10'    rb_str_cat_str(r, slf)'#10'    k -= 1'#10'  end'#10'  return r'#10'end'#10#10'#!m String << m_str_co',
    'ncat'#10'#!m String concat m_str_concat'#10'def m_str_concat(slf, argc, argv, blk)'#10'  rt_frz_check(slf) if $__frzn != 0'#10'  i = 0'#10'  while i < argc'#10'    x = peek(argv + 4 * i)'#10'    if x & 1 != 0'#10'      rb_str_catc(slf, x >> 1)'#10'    else'#10'      rb_str_cat_str(slf, rt_',
    'str_check(x))'#10'    end'#10'    i += 1'#10'  end'#10'  return slf'#10'end'#10#10'#!m String == m_str_eq'#10'#!m String === m_str_eq'#10'#!m String eql? m_str_eq'#10'def m_str_eq(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  return QFALSE if rb_type(b) != T_STRING'#10'  return rb_bool(rb_str_eq(',
    'slf, b))'#10'end'#10#10'#!m String <=> m_str_cmp'#10'def m_str_cmp(slf, argc, argv, blk)'#10'  b = peek(argv)'#10'  return 0 if rb_type(b) != T_STRING'#10'  return rb_fix(rb_str_cmp(slf, b))'#10'end'#10#10'#!m String hash m_str_hash'#10'def m_str_hash(slf, argc, argv, blk)'#10'  return rb_fix(',
    'rb_hash_val(slf))'#10'end'#10#10'#!m String to_sym m_str_to_sym'#10'#!m String intern m_str_to_sym'#10'def m_str_to_sym(slf, argc, argv, blk)'#10'  return rb_str_to_sym(slf)'#10'end'#10#10'#!m String replace m_str_replace'#10'def m_str_replace(slf, argc, argv, blk)'#10'  b = rt_str_check(p',
    'eek(argv))'#10'  if b != slf'#10'    poke(slf + 8, 0)'#10'    rb_str_cat_str(slf, b)'#10'  end'#10'  return slf'#10'end'#10#10'#!m String clear m_str_clear'#10'def m_str_clear(slf, argc, argv, blk)'#10'  poke(slf + 8, 0)'#10'  return slf'#10'end'#10#10'#!m String insert m_str_insert'#10'def m_str_insert(s',
    'lf, argc, argv, blk)'#10'  i = rt_toint(peek(argv))'#10'  n = peek(slf + 8)'#10'  i += n + 1 if i < 0'#10'  rb_raise($__cIndexError, "index out of string") if i < 0 or i > n'#10'  rt_str_splice(slf, i, 0, rt_str_check(peek(argv + 4)))'#10'  return slf'#10'end'#10#10'#!m String prepen',
    'd m_str_prepend'#10'def m_str_prepend(slf, argc, argv, blk)'#10'  rt_str_splice(slf, 0, 0, rt_str_check(peek(argv)))'#10'  return slf'#10'end'#10#10'#!m String index m_str_index'#10'def m_str_index(slf, argc, argv, blk)'#10'  x = peek(argv)'#10'  return rb_send(slf, :__re_index, argc',
    ', argv, blk) if rt_is_regexp(x) != 0'#10'  st = 0'#10'  if argc > 1'#10'    st = rt_toint(peek(argv + 4))'#10'    st += peek(slf + 8) if st < 0'#10'  end'#10'  i = rt_str_index(slf, rt_str_check(x), st)'#10'  return 0 if i < 0'#10'  return rb_fix(i)'#10'end'#10#10'#!m String rindex m_str_rin',
    'dex'#10'def m_str_rindex(slf, argc, argv, blk)'#10'  x = peek(argv)'#10'  st = peek(slf + 8)'#10'  if argc > 1'#10'    st = rt_toint(peek(argv + 4))'#10'    st += peek(slf + 8) if st < 0'#10'  end'#10'  i = rt_str_rindex(slf, rt_str_check(x), st)'#10'  return 0 if i < 0'#10'  return rb_fix',
    '(i)'#10'end'#10#10'#!m String include? m_str_include'#10'def m_str_include(slf, argc, argv, blk)'#10'  return rb_bool(rt_str_index(slf, rt_str_check(peek(argv)), 0) >= 0)'#10'end'#10#10'#!m String start_with? m_str_start_with'#10'def m_str_start_with(slf, argc, argv, blk)'#10'  i = 0'#10' ',
    ' while i < argc'#10'    x = peek(argv + 4 * i)'#10'    if rt_is_regexp(x) != 0'#10'      return QTRUE if rb_test(rb_send(slf, :__re_start_with, 1, argv + 4 * i, 0)) != 0'#10'    else'#10'      m = peek(x + 8)'#10'      if m <= peek(slf + 8)'#10'        return QTRUE if rt_memeq(',
    'peek(slf + 16), peek(x + 16), m) != 0'#10'      end'#10'    end'#10'    i += 1'#10'  end'#10'  return QFALSE'#10'end'#10#10'#!m String end_with? m_str_end_with'#10'def m_str_end_with(slf, argc, argv, blk)'#10'  i = 0'#10'  n = peek(slf + 8)'#10'  while i < argc'#10'    x = peek(argv + 4 * i)'#10'    m =',
    ' peek(x + 8)'#10'    if m <= n'#10'      return QTRUE if rt_memeq(peek(slf + 16) + n - m, peek(x + 16), m) != 0'#10'    end'#10'    i += 1'#10'  end'#10'  return QFALSE'#10'end'#10#10'# mode 1 majuscules, 2 minuscules, 3 premiere majuscule, 4 inversion'#10'def rt_str_case(s, mode)'#10'  p = ',
    'peek(s + 16)'#10'  i = 0'#10'  ch = 0'#10'  while i < peek(s + 8)'#10'    c = peekb(p + i)'#10'    up = 0'#10'    lo = 0'#10'    up = 1 if c >= 65 and c <= 90'#10'    lo = 1 if c >= 97 and c <= 122'#10'    m = mode'#10'    if mode == 3'#10'      if i == 0'#10'        m = 1'#10'      else'#10'        m = 2',
    #10'      end'#10'    end'#10'    if (m == 1 or m == 4) and lo != 0'#10'      pokeb(p + i, c - 32)'#10'      ch = 1'#10'    elsif (m == 2 or m == 4) and up != 0'#10'      pokeb(p + i, c + 32)'#10'      ch = 1'#10'    end'#10'    i += 1'#10'  end'#10'  return ch'#10'end'#10#10'#!m String upcase m_str_upcase',
    #10'def m_str_upcase(slf, argc, argv, blk)'#10'  s = rb_str_dup(slf)'#10'  rt_str_case(s, 1)'#10'  return s'#10'end'#10'#!m String downcase m_str_downcase'#10'def m_str_downcase(slf, argc, argv, blk)'#10'  s = rb_str_dup(slf)'#10'  rt_str_case(s, 2)'#10'  return s'#10'end'#10'#!m String capitaliz',
    'e m_str_capitalize'#10'def m_str_capitalize(slf, argc, argv, blk)'#10'  s = rb_str_dup(slf)'#10'  rt_str_case(s, 3)'#10'  return s'#10'end'#10'#!m String swapcase m_str_swapcase'#10'def m_str_swapcase(slf, argc, argv, blk)'#10'  s = rb_str_dup(slf)'#10'  rt_str_case(s, 4)'#10'  return s'#10'en',
    'd'#10'#!m String upcase! m_str_upcase_b'#10'def m_str_upcase_b(slf, argc, argv, blk)'#10'  return slf if rt_str_case(slf, 1) != 0'#10'  return 0'#10'end'#10'#!m String downcase! m_str_downcase_b'#10'def m_str_downcase_b(slf, argc, argv, blk)'#10'  return slf if rt_str_case(slf, 2) ',
    '!= 0'#10'  return 0'#10'end'#10'#!m String capitalize! m_str_capitalize_b'#10'def m_str_capitalize_b(slf, argc, argv, blk)'#10'  return slf if rt_str_case(slf, 3) != 0'#10'  return 0'#10'end'#10'#!m String swapcase! m_str_swapcase_b'#10'def m_str_swapcase_b(slf, argc, argv, blk)'#10'  retu',
    'rn slf if rt_str_case(slf, 4) != 0'#10'  return 0'#10'end'#10#10'#!m String reverse m_str_reverse'#10'def m_str_reverse(slf, argc, argv, blk)'#10'  n = peek(slf + 8)'#10'  r = rb_str_alloc($__cString, n)'#10'  p = peek(slf + 16)'#10'  q = peek(r + 16)'#10'  i = 0'#10'  while i < n'#10'    pokeb(',
    'q + i, peekb(p + n - 1 - i))'#10'    i += 1'#10'  end'#10'  poke(r + 8, n)'#10'  return r'#10'end'#10'#!m String reverse! m_str_reverse_b'#10'def m_str_reverse_b(slf, argc, argv, blk)'#10'  return m_str_replace(slf, 1, rt_one(m_str_reverse(slf, 0, 0, 0)), 0)'#10'end'#10#10'# tableau d''un ele',
    'ment (argument)'#10'def rt_one(v)'#10'  a = alloc(4)'#10'  poke(a, v)'#10'  return a'#10'end'#10#10'def rt_isspace(c)'#10'  return 1 if c == 32 or (c >= 9 and c <= 13)'#10'  return 0'#10'end'#10#10'# mode 1 gauche, 2 droite, 3 les deux'#10'def rt_strip(s, mode)'#10'  p = peek(s + 16)'#10'  n = peek(s + 8)',
    #10'  b = 0'#10'  e = n'#10'  if mode & 1 != 0'#10'    while b < e and rt_isspace(peekb(p + b)) != 0'#10'      b += 1'#10'    end'#10'  end'#10'  if mode & 2 != 0'#10'    while e > b and (rt_isspace(peekb(p + e - 1)) != 0 or peekb(p + e - 1) == 0)'#10'      e -= 1'#10'    end'#10'  end'#10'  return r',
    'b_str_lit(p + b, e - b)'#10'end'#10#10'#!m String strip m_str_strip'#10'def m_str_strip(slf, argc, argv, blk)'#10'  return rt_strip(slf, 3)'#10'end'#10'#!m String lstrip m_str_lstrip'#10'def m_str_lstrip(slf, argc, argv, blk)'#10'  return rt_strip(slf, 1)'#10'end'#10'#!m String rstrip m_str_',
    'rstrip'#10'def m_str_rstrip(slf, argc, argv, blk)'#10'  return rt_strip(slf, 2)'#10'end'#10'#!m String strip! m_str_strip_b'#10'def m_str_strip_b(slf, argc, argv, blk)'#10'  return rt_str_bang(slf, rt_strip(slf, 3))'#10'end'#10'#!m String lstrip! m_str_lstrip_b'#10'def m_str_lstrip_b(s',
    'lf, argc, argv, blk)'#10'  return rt_str_bang(slf, rt_strip(slf, 1))'#10'end'#10'#!m String rstrip! m_str_rstrip_b'#10'def m_str_rstrip_b(slf, argc, argv, blk)'#10'  return rt_str_bang(slf, rt_strip(slf, 2))'#10'end'#10#10'# remplace slf par r ; nil si rien n''a change'#10'def rt_str_',
    'bang(slf, r)'#10'  return 0 if rb_str_eq(slf, r) != 0'#10'  poke(slf + 8, 0)'#10'  rb_str_cat_str(slf, r)'#10'  return slf'#10'end'#10#10'def rt_chomp(s, argc, argv)'#10'  p = peek(s + 16)'#10'  n = peek(s + 8)'#10'  if argc > 0'#10'    x = peek(argv)'#10'    return rb_str_dup(s) if x == 0'#10'    m',
    ' = peek(x + 8)'#10'    if m <= n and rt_memeq(p + n - m, peek(x + 16), m) != 0'#10'      return rb_str_lit(p, n - m)'#10'    end'#10'    return rb_str_dup(s)'#10'  end'#10'  if n > 0 and peekb(p + n - 1) == 10'#10'    n -= 1'#10'    n -= 1 if n > 0 and peekb(p + n - 1) == 13'#10'  elsi',
    'f n > 0 and peekb(p + n - 1) == 13'#10'    n -= 1'#10'  end'#10'  return rb_str_lit(p, n)'#10'end'#10#10'#!m String chomp m_str_chomp'#10'def m_str_chomp(slf, argc, argv, blk)'#10'  return rt_chomp(slf, argc, argv)'#10'end'#10'#!m String chomp! m_str_chomp_b'#10'def m_str_chomp_b(slf, argc, ',
    'argv, blk)'#10'  return rt_str_bang(slf, rt_chomp(slf, argc, argv))'#10'end'#10'#!m String chop m_str_chop'#10'def m_str_chop(slf, argc, argv, blk)'#10'  n = peek(slf + 8)'#10'  return rb_str_lit("", 0) if n == 0'#10'  p = peek(slf + 16)'#10'  if n >= 2 and peekb(p + n - 1) == 10 a',
    'nd peekb(p + n - 2) == 13'#10'    return rb_str_lit(p, n - 2)'#10'  end'#10'  return rb_str_lit(p, n - 1)'#10'end'#10'#!m String chop! m_str_chop_b'#10'def m_str_chop_b(slf, argc, argv, blk)'#10'  return rt_str_bang(slf, m_str_chop(slf, 0, 0, 0))'#10'end'#10#10'#!m String chars m_str_cha',
    'rs'#10'def m_str_chars(slf, argc, argv, blk)'#10'  r = rb_ary_alloc($__cArray, peek(slf + 8))'#10'  i = 0'#10'  while i < peek(slf + 8)'#10'    rb_ary_push(r, rb_str_lit(peek(slf + 16) + i, 1))'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10#10'#!m String bytes m_str_bytes'#10'def m_str_byte',
    's(slf, argc, argv, blk)'#10'  r = rb_ary_alloc($__cArray, peek(slf + 8))'#10'  i = 0'#10'  while i < peek(slf + 8)'#10'    rb_ary_push(r, rb_fix(peekb(peek(slf + 16) + i)))'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10#10'#!m String each_char m_str_each_char'#10'def m_str_each_char(slf',
    ', argc, argv, blk)'#10'  return rb_send(slf, :to_enum, 1, rt_one(:each_char), 0) if blk == 0'#10'  i = 0'#10'  while i < peek(slf + 8)'#10'    rb_yield1(blk, rb_str_lit(peek(slf + 16) + i, 1))'#10'    i += 1'#10'  end'#10'  return slf'#10'end'#10#10'#!m String each_byte m_str_each_byte'#10'd',
    'ef m_str_each_byte(slf, argc, argv, blk)'#10'  return rt_noblk(slf) if blk == 0'#10'  i = 0'#10'  while i < peek(slf + 8)'#10'    rb_yield1(blk, rb_fix(peekb(peek(slf + 16) + i)))'#10'    i += 1'#10'  end'#10'  return slf'#10'end'#10#10'# mode 1 gauche (ljust), 2 droite (rjust), 3 centre',
    #10'def rt_just(slf, argc, argv, mode)'#10'  w = rt_toint(peek(argv))'#10'  n = peek(slf + 8)'#10'  return rb_str_dup(slf) if w <= n'#10'  pad = rb_str_lit(" ", 1)'#10'  pad = rt_str_check(peek(argv + 4)) if argc > 1'#10'  rb_raise($__cArgumentError, "zero width padding") if p',
    'eek(pad + 8) == 0'#10'  k = w - n'#10'  if mode == 1'#10'    l = 0'#10'  elsif mode == 2'#10'    l = k'#10'  else'#10'    l = k / 2'#10'  end'#10'  r = rb_str_alloc($__cString, w)'#10'  rt_pad(r, pad, l)'#10'  rb_str_cat_str(r, slf)'#10'  rt_pad(r, pad, k - l)'#10'  return r'#10'end'#10#10'def rt_pad(r, pad, k)',
    #10'  m = peek(pad + 8)'#10'  i = 0'#10'  while i < k'#10'    rb_str_catc(r, peekb(peek(pad + 16) + i % m))'#10'    i += 1'#10'  end'#10'  return 0'#10'end'#10#10'#!m String ljust m_str_ljust'#10'def m_str_ljust(slf, argc, argv, blk)'#10'  return rt_just(slf, argc, argv, 1)'#10'end'#10'#!m String rjust',
    ' m_str_rjust'#10'def m_str_rjust(slf, argc, argv, blk)'#10'  return rt_just(slf, argc, argv, 2)'#10'end'#10'#!m String center m_str_center'#10'def m_str_center(slf, argc, argv, blk)'#10'  return rt_just(slf, argc, argv, 3)'#10'end'#10#10'#!m String split m_str_split'#10'def m_str_split(s',
    'lf, argc, argv, blk)'#10'  sep = 0'#10'  sep = peek(argv) if argc > 0'#10'  lim = 0'#10'  lim = rt_toint(peek(argv + 4)) if argc > 1'#10'  if rt_is_regexp(sep) != 0'#10'    return rb_send(slf, :__re_split, argc, argv, blk)'#10'  end'#10'  r = rb_ary_new'#10'  p = peek(slf + 16)'#10'  n = p',
    'eek(slf + 8)'#10'  if sep == 0 or (peek(sep + 8) == 1 and peekb(peek(sep + 16)) == 32)'#10'    i = 0'#10'    while i < n'#10'      while i < n and rt_isspace(peekb(p + i)) != 0'#10'        i += 1'#10'      end'#10'      break if i >= n'#10'      if lim > 0 and peek(r + 8) == lim - ',
    '1'#10'        rb_ary_push(r, rb_str_lit(p + i, n - i))'#10'        return r'#10'      end'#10'      st = i'#10'      while i < n and rt_isspace(peekb(p + i)) == 0'#10'        i += 1'#10'      end'#10'      rb_ary_push(r, rb_str_lit(p + st, i - st))'#10'    end'#10'    return r'#10'  end'#10'  m = ',
    'peek(sep + 8)'#10'  if m == 0'#10'    i = 0'#10'    while i < n'#10'      if lim > 0 and peek(r + 8) == lim - 1'#10'        rb_ary_push(r, rb_str_lit(p + i, n - i))'#10'        return r'#10'      end'#10'      rb_ary_push(r, rb_str_lit(p + i, 1))'#10'      i += 1'#10'    end'#10'    return r'#10' ',
    ' end'#10'  st = 0'#10'  while 1'#10'    if lim > 0 and peek(r + 8) == lim - 1'#10'      rb_ary_push(r, rb_str_lit(p + st, n - st))'#10'      return r'#10'    end'#10'    i = rt_str_index(slf, sep, st)'#10'    if i < 0'#10'      rb_ary_push(r, rb_str_lit(p + st, n - st))'#10'      break'#10'   ',
    ' end'#10'    rb_ary_push(r, rb_str_lit(p + st, i - st))'#10'    st = i + m'#10'  end'#10'  if lim == 0'#10'    while peek(r + 8) > 0 and peek(rb_ary_entry(r, -1) + 8) == 0'#10'      poke(r + 8, peek(r + 8) - 1)'#10'    end'#10'  end'#10'  return r'#10'end'#10#10'# ensemble de caracteres de tr/de',
    'lete/count : table de 256 octets'#10'def rt_trset(spec)'#10'  t = alloc(256)'#10'  p = peek(spec + 16)'#10'  n = peek(spec + 8)'#10'  neg = 0'#10'  i = 0'#10'  if n > 1 and peekb(p) == 94'#10'    neg = 1'#10'    i = 1'#10'  end'#10'  while i < n'#10'    c = peekb(p + i)'#10'    if c == 92 and i + 1 < ',
    'n'#10'      i += 1'#10'      c = peekb(p + i)'#10'    end'#10'    if i + 2 < n and peekb(p + i + 1) == 45'#10'      d = peekb(p + i + 2)'#10'      while c <= d'#10'        pokeb(t + c, 1)'#10'        c += 1'#10'      end'#10'      i += 3'#10'    else'#10'      pokeb(t + c, 1)'#10'      i += 1'#10'    end'#10,
    '  end'#10'  if neg != 0'#10'    i = 0'#10'    while i < 256'#10'      pokeb(t + i, 1 - peekb(t + i))'#10'      i += 1'#10'    end'#10'  end'#10'  return t'#10'end'#10#10'# liste developpee des caracteres d''une specification (a-z)'#10'def rt_trlist(spec)'#10'  r = rb_str_lit("", 0)'#10'  p = peek(spec + ',
    '16)'#10'  n = peek(spec + 8)'#10'  i = 0'#10'  while i < n'#10'    c = peekb(p + i)'#10'    if c == 92 and i + 1 < n'#10'      i += 1'#10'      c = peekb(p + i)'#10'    end'#10'    if i + 2 < n and peekb(p + i + 1) == 45'#10'      d = peekb(p + i + 2)'#10'      while c <= d'#10'        rb_str_catc',
    '(r, c)'#10'        c += 1'#10'      end'#10'      i += 3'#10'    else'#10'      rb_str_catc(r, c)'#10'      i += 1'#10'    end'#10'  end'#10'  return r'#10'end'#10#10'# mode 0 tr, 1 tr_s'#10'def rt_tr(slf, from, to, mode)'#10'  r = rb_str_alloc($__cString, peek(slf + 8))'#10'  p = peek(slf + 16)'#10'  n = peek(',
    'slf + 8)'#10'  if peek(from + 8) > 1 and peekb(peek(from + 16)) == 94'#10'    set = rt_trset(from)'#10'    tl = rt_trlist(to)'#10'    last = peekb(peek(tl + 16) + peek(tl + 8) - 1)'#10'    i = 0'#10'    prev = -1'#10'    while i < n'#10'      c = peekb(p + i)'#10'      if peekb(set + c',
    ') != 0'#10'        if mode == 0 or prev != last'#10'          rb_str_catc(r, last)'#10'        end'#10'        prev = last'#10'      else'#10'        rb_str_catc(r, c)'#10'        prev = -1'#10'      end'#10'      i += 1'#10'    end'#10'    return r'#10'  end'#10'  fl = rt_trlist(from)'#10'  tl = rt_trlis',
    't(to)'#10'  map = alloc(1024)'#10'  i = 0'#10'  while i < 256'#10'    poke(map + 4 * i, -1)'#10'    i += 1'#10'  end'#10'  i = 0'#10'  m = peek(tl + 8)'#10'  while i < peek(fl + 8)'#10'    c = peekb(peek(fl + 16) + i)'#10'    if m == 0'#10'      d = -2'#10'    elsif i < m'#10'      d = peekb(peek(tl + 16)',
    ' + i)'#10'    else'#10'      d = peekb(peek(tl + 16) + m - 1)'#10'    end'#10'    poke(map + 4 * c, d) if peek(map + 4 * c) == -1'#10'    i += 1'#10'  end'#10'  i = 0'#10'  prev = -1'#10'  while i < n'#10'    c = peekb(p + i)'#10'    d = peek(map + 4 * c)'#10'    if d == -1'#10'      rb_str_catc(r, c)',
    #10'      prev = -1'#10'    elsif d >= 0'#10'      if mode == 0 or prev != d'#10'        rb_str_catc(r, d)'#10'      end'#10'      prev = d'#10'    end'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10#10'#!m String tr m_str_tr'#10'def m_str_tr(slf, argc, argv, blk)'#10'  return rt_tr(slf, rt_str_check(p',
    'eek(argv)), rt_str_check(peek(argv + 4)), 0)'#10'end'#10'#!m String tr_s m_str_tr_s'#10'def m_str_tr_s(slf, argc, argv, blk)'#10'  return rt_tr(slf, rt_str_check(peek(argv)), rt_str_check(peek(argv + 4)), 1)'#10'end'#10#10'# intersection des ensembles des arguments'#10'def rt_trs',
    'ets(argc, argv)'#10'  t = rt_trset(rt_str_check(peek(argv)))'#10'  j = 1'#10'  while j < argc'#10'    u = rt_trset(rt_str_check(peek(argv + 4 * j)))'#10'    i = 0'#10'    while i < 256'#10'      pokeb(t + i, peekb(t + i) & peekb(u + i))'#10'      i += 1'#10'    end'#10'    j += 1'#10'  end'#10'  r',
    'eturn t'#10'end'#10#10'#!m String delete m_str_delete'#10'def m_str_delete(slf, argc, argv, blk)'#10'  t = rt_trsets(argc, argv)'#10'  r = rb_str_alloc($__cString, peek(slf + 8))'#10'  i = 0'#10'  while i < peek(slf + 8)'#10'    c = peekb(peek(slf + 16) + i)'#10'    rb_str_catc(r, c) if ',
    'peekb(t + c) == 0'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10'#!m String count m_str_count'#10'def m_str_count(slf, argc, argv, blk)'#10'  t = rt_trsets(argc, argv)'#10'  k = 0'#10'  i = 0'#10'  while i < peek(slf + 8)'#10'    k += 1 if peekb(t + peekb(peek(slf + 16) + i)) != 0'#10'    i +',
    '= 1'#10'  end'#10'  return rb_fix(k)'#10'end'#10'#!m String squeeze m_str_squeeze'#10'def m_str_squeeze(slf, argc, argv, blk)'#10'  t = 0'#10'  t = rt_trsets(argc, argv) if argc > 0'#10'  r = rb_str_alloc($__cString, peek(slf + 8))'#10'  i = 0'#10'  prev = -1'#10'  while i < peek(slf + 8)'#10'    ',
    'c = peekb(peek(slf + 16) + i)'#10'    if c != prev or (t != 0 and peekb(t + c) == 0)'#10'      rb_str_catc(r, c)'#10'    end'#10'    prev = c'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10#10'#!m String succ m_str_succ'#10'#!m String next m_str_succ'#10'def m_str_succ(slf, argc, argv, blk)'#10,
    '  s = rb_str_dup(slf)'#10'  n = peek(s + 8)'#10'  return s if n == 0'#10'  p = peek(s + 16)'#10'  # au moins un caractere alphanumerique ?'#10'  alnum = 0'#10'  i = 0'#10'  while i < n'#10'    c = peekb(p + i)'#10'    alnum = 1 if (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >=',
    ' 97 and c <= 122)'#10'    i += 1'#10'  end'#10'  i = n - 1'#10'  while i >= 0'#10'    c = peekb(p + i)'#10'    if alnum != 0'#10'      kind = 0'#10'      kind = 1 if c >= 48 and c <= 57'#10'      kind = 2 if c >= 65 and c <= 90'#10'      kind = 3 if c >= 97 and c <= 122'#10'      if kind == 0'#10,
    '        i -= 1'#10'        next'#10'      end'#10'      if c == 57 or c == 90 or c == 122'#10'        if c == 57'#10'          pokeb(p + i, 48)'#10'          ins = 49'#10'        elsif c == 90'#10'          pokeb(p + i, 65)'#10'          ins = 65'#10'        else'#10'          pokeb(p + i, 97)',
    #10'          ins = 97'#10'        end'#10'        # retenue : chercher un alphanumerique a gauche'#10'        j = i - 1'#10'        found = 0'#10'        while j >= 0'#10'          d = peekb(p + j)'#10'          if (d >= 48 and d <= 57) or (d >= 65 and d <= 90) or (d >= 97 and d ',
    '<= 122)'#10'            found = 1'#10'            break'#10'          end'#10'          j -= 1'#10'        end'#10'        if found == 0'#10'          t = rb_str_lit("", 0)'#10'          rb_str_cat(t, p, i)'#10'          rb_str_catc(t, ins)'#10'          rb_str_cat(t, p + i, n - i)'#10'       ',
    '   return t'#10'        end'#10'        i = j'#10'        next'#10'      end'#10'      pokeb(p + i, c + 1)'#10'      return s'#10'    else'#10'      if c == 255'#10'        pokeb(p + i, 0)'#10'        i -= 1'#10'        next'#10'      end'#10'      pokeb(p + i, c + 1)'#10'      return s'#10'    end'#10'  end'#10'  re',
    'turn s'#10'end'#10#10'#!m String to_i m_str_to_i'#10'def m_str_to_i(slf, argc, argv, blk)'#10'  base = 10'#10'  base = rt_toint(peek(argv)) if argc > 0'#10'  return rt_str_to_i(slf, base, 0)'#10'end'#10'#!m String hex m_str_hex'#10'def m_str_hex(slf, argc, argv, blk)'#10'  return rt_str_to_i',
    '(slf, 16, 0)'#10'end'#10'#!m String oct m_str_oct'#10'def m_str_oct(slf, argc, argv, blk)'#10'  return rt_str_to_i(slf, 8, 0)'#10'end'#10#10'def rt_digit(c)'#10'  return c - 48 if c >= 48 and c <= 57'#10'  return c - 87 if c >= 97 and c <= 122'#10'  return c - 55 if c >= 65 and c <= 90'#10' ',
    ' return 99'#10'end'#10#10'# conversion entiere ; strict : la chaine entiere (QUNDEF si invalide)'#10'def rt_str_to_i(s, base, strict)'#10'  p = peek(s + 16)'#10'  n = peek(s + 8)'#10'  i = 0'#10'  while i < n and rt_isspace(peekb(p + i)) != 0'#10'    i += 1'#10'  end'#10'  neg = 0'#10'  if i < n',
    ' and (peekb(p + i) == 45 or peekb(p + i) == 43)'#10'    neg = 1 if peekb(p + i) == 45'#10'    i += 1'#10'  end'#10'  if i + 1 < n and peekb(p + i) == 48'#10'    c = peekb(p + i + 1) | 32'#10'    if c == 120 and (base == 16 or (strict != 0 and base == 10))'#10'      base = 16'#10'  ',
    '    i += 2'#10'    elsif c == 98 and (base == 2 or (strict != 0 and base == 10))'#10'      base = 2'#10'      i += 2'#10'    elsif c == 111 and (base == 8 or (strict != 0 and base == 10))'#10'      base = 8'#10'      i += 2'#10'    elsif strict != 0 and base == 10 and rt_digit(',
    'c) < 8'#10'      base = 8'#10'      i += 1'#10'    end'#10'  end'#10'  small = 0'#10'  big = 0'#10'  nd = 0'#10'  last_us = 0'#10'  while i < n'#10'    c = peekb(p + i)'#10'    if c == 95 and nd > 0 and last_us == 0'#10'      last_us = 1'#10'      i += 1'#10'      next'#10'    end'#10'    d = rt_digit(c)'#10'    brea',
    'k if d >= base'#10'    last_us = 0'#10'    if big == 0 and small < 10000000'#10'      small = small * base + d'#10'    else'#10'      big = rb_fix(small) if big == 0'#10'      big = rb_op_plus(rb_op_mul(big, rb_fix(base)), rb_fix(d))'#10'    end'#10'    nd += 1'#10'    i += 1'#10'  end'#10'  i',
    'f strict != 0'#10'    while i < n and rt_isspace(peekb(p + i)) != 0'#10'      i += 1'#10'    end'#10'    return QUNDEF if i < n or nd == 0 or last_us != 0'#10'  end'#10'  v = big'#10'  v = rb_fix(small) if big == 0'#10'  v = rb_op_neg(v) if neg != 0'#10'  return v'#10'end'#10#10'#!m String to_f ',
    'm_str_to_f'#10'def m_str_to_f(slf, argc, argv, blk)'#10'  return rt_str_to_f(slf, 0)'#10'end'#10#10'# entier de 64 bits en memoire (4 mots de 16 bits) : x = x * 10 + d'#10'def rt_i64_mul10(m, d)'#10'  c = d'#10'  i = 0'#10'  while i < 4'#10'    t = peekw(m + 2 * i) * 10 + c'#10'    pokew(m +',
    ' 2 * i, t & 65535)'#10'    c = t >> 16'#10'    i += 1'#10'  end'#10'  return 0'#10'end'#10#10'# x = x / 10 ; rend le reste'#10'def rt_i64_div10(m)'#10'  r = 0'#10'  i = 3'#10'  while i >= 0'#10'    t = r * 65536 + peekw(m + 2 * i)'#10'    pokew(m + 2 * i, t / 10)'#10'    r = t % 10'#10'    i -= 1'#10'  end'#10'  re',
    'turn r'#10'end'#10#10'def rt_i64_zero(m)'#10'  return 1 if peek(m) == 0 and peek(m + 4) == 0'#10'  return 0'#10'end'#10#10'def rt_str_to_f(s, strict)'#10'  p = peek(s + 16)'#10'  n = peek(s + 8)'#10'  m = locals(2)'#10'  poke(m, 0)'#10'  poke(m + 4, 0)'#10'  i = 0'#10'  while i < n and rt_isspace(peekb(p ',
    '+ i)) != 0'#10'    i += 1'#10'  end'#10'  neg = 0'#10'  if i < n and (peekb(p + i) == 45 or peekb(p + i) == 43)'#10'    neg = 1 if peekb(p + i) == 45'#10'    i += 1'#10'  end'#10'  nd = 0'#10'  sig = 0'#10'  e10 = 0'#10'  while i < n'#10'    c = peekb(p + i)'#10'    if c == 95 and nd > 0'#10'      i += 1'#10,
    '      next'#10'    end'#10'    break if c < 48 or c > 57'#10'    if sig < 18'#10'      if sig > 0 or c != 48'#10'        rt_i64_mul10(m, c - 48)'#10'        sig += 1'#10'      end'#10'    else'#10'      e10 += 1'#10'    end'#10'    nd += 1'#10'    i += 1'#10'  end'#10'  if i + 1 < n and peekb(p + i) == 46',
    ' and peekb(p + i + 1) >= 48 and peekb(p + i + 1) <= 57'#10'    i += 1'#10'    while i < n'#10'      c = peekb(p + i)'#10'      if c == 95'#10'        i += 1'#10'        next'#10'      end'#10'      break if c < 48 or c > 57'#10'      if sig < 18'#10'        if sig > 0 or c != 48'#10'          ',
    'rt_i64_mul10(m, c - 48)'#10'          sig += 1'#10'        end'#10'        e10 -= 1'#10'      end'#10'      nd += 1'#10'      i += 1'#10'    end'#10'  elsif strict != 0 and i < n and peekb(p + i) == 46'#10'    return QUNDEF'#10'  end'#10'  if nd > 0 and i < n and (peekb(p + i) | 32) == 101'#10'   ',
    ' j = i + 1'#10'    eneg = 0'#10'    if j < n and (peekb(p + j) == 45 or peekb(p + j) == 43)'#10'      eneg = 1 if peekb(p + j) == 45'#10'      j += 1'#10'    end'#10'    if j < n and peekb(p + j) >= 48 and peekb(p + j) <= 57'#10'      ev = 0'#10'      while j < n and peekb(p + j) >',
    '= 48 and peekb(p + j) <= 57'#10'        ev = ev * 10 + peekb(p + j) - 48 if ev < 100000'#10'        j += 1'#10'      end'#10'      ev = -ev if eneg != 0'#10'      e10 += ev'#10'      i = j'#10'    end'#10'  end'#10'  if strict != 0'#10'    while i < n and rt_isspace(peekb(p + i)) != 0'#10'    ',
    '  i += 1'#10'    end'#10'    return QUNDEF if i < n or nd == 0'#10'  end'#10'  d = locals(2)'#10'  if rt_i64_zero(m) != 0'#10'    fconst(d, 0)'#10'  else'#10'    e10 = 400 if e10 > 400'#10'    e10 = -400 if e10 < -400'#10'    fscalex(d, m, e10)'#10'  end'#10'  if neg != 0'#10'    z = locals(2)'#10'    fco',
    'nst(z, 0)'#10'    fsub(d, z, d)'#10'  end'#10'  return rb_float_new(d)'#10'end'#10#10'# ---------------- reels : conversion en texte ----------------'#10#10'# chiffres decimaux : nd chiffres de |v| dans buf (ASCII) ; rend'#10'# l''exposant E (valeur = d.ddd * 10^E)'#10'def rt_flo_digits',
    '(v, nd, buf)'#10'  t = locals(2)'#10'  l = locals(2)'#10'  m = locals(2)'#10'  flog(t, v)'#10'  fconst(l, 2.302585092994046)'#10'  fdiv(t, t, l)'#10'  ffloor(t, t)'#10'  e = f2i(t)'#10'  k = 0'#10'  while k < 4'#10'    fscale10(t, v, nd - 1 - e)'#10'    fconst(l, 1)'#10'    j = 0'#10'    while j < nd'#10'    ',
    '  i2f(m, 10)'#10'      fmul(l, l, m)'#10'      j += 1'#10'    end'#10'    # l = 10^nd'#10'    if fcmp(t, l) >= 0'#10'      e += 1'#10'    else'#10'      i2f(m, 10)'#10'      fdiv(l, l, m)'#10'      if fcmp(t, l) < 0'#10'        e -= 1'#10'      else'#10'        break'#10'      end'#10'    end'#10'    k += 1'#10'  end',
    #10'  fscale10i(m, v, nd - 1 - e)'#10'  # m peut valoir 10^nd apres arrondi'#10'  i = nd - 1'#10'  while i >= 0'#10'    pokeb(buf + i, 48 + rt_i64_div10(m))'#10'    i -= 1'#10'  end'#10'  if rt_i64_zero(m) == 0'#10'    pokeb(buf, 49)'#10'    i = 1'#10'    while i < nd'#10'      pokeb(buf + i, 48)',
    #10'      i += 1'#10'    end'#10'    e += 1'#10'  end'#10'  return e'#10'end'#10#10'# relit nd chiffres et l''exposant : egal a v ?'#10'def rt_flo_check(v, nd, buf, e)'#10'  m = locals(2)'#10'  t = locals(2)'#10'  poke(m, 0)'#10'  poke(m + 4, 0)'#10'  i = 0'#10'  while i < nd'#10'    rt_i64_mul10(m, peekb(buf +',
    ' i) - 48)'#10'    i += 1'#10'  end'#10'  fscalex(t, m, e - (nd - 1))'#10'  return 1 if fcmp(t, v) == 0'#10'  return 0'#10'end'#10#10'def rt_exp_str(r, e)'#10'  rb_str_catc(r, 101)'#10'  if e < 0'#10'    rb_str_catc(r, 45)'#10'    e = -e'#10'  else'#10'    rb_str_catc(r, 43)'#10'  end'#10'  rb_str_catc(r, 48) if',
    ' e < 10'#10'  rb_str_cat_str(r, rb_fix_to_s(e, 10))'#10'  return 0'#10'end'#10#10'# Float#to_s'#10'def rt_flo_to_s(f)'#10'  x = f + 8'#10'  hi = peek(x + 4)'#10'  if ((hi >> 20) & 2047) == 2047'#10'    return rb_str_lit("NaN", 3) if fisnan(x) != 0'#10'    return rb_str_lit("-Infinity", 9) if',
    ' hi < 0'#10'    return rb_str_lit("Infinity", 8)'#10'  end'#10'  r = rb_str_lit("", 0)'#10'  rb_str_catc(r, 45) if hi < 0'#10'  v = locals(2)'#10'  fabs(v, x)'#10'  z = locals(2)'#10'  fconst(z, 0)'#10'  if fcmp(v, z) == 0'#10'    rb_str_cats(r, "0.0")'#10'    return r'#10'  end'#10'  buf = locals(6)'#10,
    '  nd = 1'#10'  while nd < 17'#10'    e = rt_flo_digits(v, nd, buf)'#10'    break if rt_flo_check(v, nd, buf, e) != 0'#10'    nd += 1'#10'  end'#10'  e = rt_flo_digits(v, nd, buf) if nd == 17'#10'  while nd > 1 and peekb(buf + nd - 1) == 48'#10'    nd -= 1'#10'  end'#10'  if e < -4 or e >= ',
    '15'#10'    rb_str_catc(r, peekb(buf))'#10'    rb_str_catc(r, 46)'#10'    if nd > 1'#10'      rb_str_cat(r, buf + 1, nd - 1)'#10'    else'#10'      rb_str_catc(r, 48)'#10'    end'#10'    rt_exp_str(r, e)'#10'    return r'#10'  end'#10'  if e < 0'#10'    rb_str_cats(r, "0.")'#10'    i = -1'#10'    while i >',
    ' e'#10'      rb_str_catc(r, 48)'#10'      i -= 1'#10'    end'#10'    rb_str_cat(r, buf, nd)'#10'    return r'#10'  end'#10'  i = 0'#10'  while i <= e'#10'    if i < nd'#10'      rb_str_catc(r, peekb(buf + i))'#10'    else'#10'      rb_str_catc(r, 48)'#10'    end'#10'    i += 1'#10'  end'#10'  rb_str_catc(r, 46)'#10' ',
    ' if nd > e + 1'#10'    rb_str_cat(r, buf + e + 1, nd - e - 1)'#10'  else'#10'    rb_str_catc(r, 48)'#10'  end'#10'  return r'#10'end'#10#10'#!m Float __to_s m_flo_to_s2'#10'def m_flo_to_s2(slf, argc, argv, blk)'#10'  return rt_flo_to_s(slf)'#10'end'#10#10'# format d''un reel : mode 102 f, 101 e, 10',
    '3 g ; prec chiffres'#10'#!m Float __fmt m_flo_fmt'#10'def m_flo_fmt(slf, argc, argv, blk)'#10'  mode = peek(argv) >> 1'#10'  prec = peek(argv + 4) >> 1'#10'  x = slf + 8'#10'  hi = peek(x + 4)'#10'  r = rb_str_lit("", 0)'#10'  if ((hi >> 20) & 2047) == 2047'#10'    if fisnan(x) != 0'#10'  ',
    '    rb_str_cats(r, "NaN")'#10'      return r'#10'    end'#10'    rb_str_catc(r, 45) if hi < 0'#10'    rb_str_cats(r, "Inf")'#10'    return r'#10'  end'#10'  rb_str_catc(r, 45) if hi < 0'#10'  v = locals(2)'#10'  fabs(v, x)'#10'  z = locals(2)'#10'  fconst(z, 0)'#10'  zero = 0'#10'  zero = 1 if fcmp(v,',
    ' z) == 0'#10'  prec = 60 if prec > 60'#10'  if mode == 103'#10'    prec = 1 if prec == 0'#10'    if zero != 0'#10'      e = 0'#10'    else'#10'      buf = alloc(prec + 2)'#10'      e = rt_flo_digits(v, prec, buf)'#10'    end'#10'    if e < -4 or e >= prec'#10'      mode = 101'#10'      prec -= 1'#10' ',
    '   else'#10'      mode = 102'#10'      prec = prec - 1 - e'#10'    end'#10'    s = m_flo_fmt(rb_float_new(v), 2, rt_args2i(mode, prec), 0)'#10'    # suppression des zeros de fin'#10'    p = peek(s + 16)'#10'    n = peek(s + 8)'#10'    epos = n'#10'    i = 0'#10'    while i < n'#10'      epos =',
    ' i if peekb(p + i) == 101'#10'      i += 1'#10'    end'#10'    dot = -1'#10'    i = 0'#10'    while i < epos'#10'      dot = i if peekb(p + i) == 46'#10'      i += 1'#10'    end'#10'    if dot >= 0'#10'      j = epos'#10'      while j > dot + 1 and peekb(p + j - 1) == 48'#10'        j -= 1'#10'      e',
    'nd'#10'      j -= 1 if j == dot + 1'#10'      rb_str_cat(r, p, j)'#10'      rb_str_cat(r, p + epos, n - epos)'#10'    else'#10'      rb_str_cat_str(r, s)'#10'    end'#10'    return r'#10'  end'#10'  if mode == 101'#10'    buf = alloc(prec + 2)'#10'    if zero != 0'#10'      memset(buf, 48, prec + ',
    '1)'#10'      e = 0'#10'    else'#10'      e = rt_flo_digits(v, prec + 1, buf)'#10'    end'#10'    rb_str_catc(r, peekb(buf))'#10'    if prec > 0'#10'      rb_str_catc(r, 46)'#10'      rb_str_cat(r, buf + 1, prec)'#10'    end'#10'    rt_exp_str(r, e)'#10'    return r'#10'  end'#10'  # mode f'#10'  lim = lo',
    'cals(2)'#10'  fconst(lim, 1.0e18)'#10'  t = locals(2)'#10'  fscale10(t, v, prec)'#10'  buf = alloc(prec + 400)'#10'  if fcmp(t, lim) < 0'#10'    m = locals(2)'#10'    fscale10i(m, v, prec)'#10'    n = 0'#10'    while rt_i64_zero(m) == 0 or n <= prec'#10'      pokeb(buf + n, 48 + rt_i64_div',
    '10(m))'#10'      n += 1'#10'    end'#10'    # chiffres a l''envers'#10'    i = n - 1'#10'    while i >= prec'#10'      rb_str_catc(r, peekb(buf + i))'#10'      i -= 1'#10'    end'#10'    if prec > 0'#10'      rb_str_catc(r, 46)'#10'      while i >= 0'#10'        rb_str_catc(r, peekb(buf + i))'#10'     ',
    '   i -= 1'#10'      end'#10'    end'#10'    return r'#10'  end'#10'  e = rt_flo_digits(v, 17, buf)'#10'  i = 0'#10'  while i <= e'#10'    if i < 17'#10'      rb_str_catc(r, peekb(buf + i))'#10'    else'#10'      rb_str_catc(r, 48)'#10'    end'#10'    i += 1'#10'  end'#10'  if prec > 0'#10'    rb_str_catc(r, 46)'#10' ',
    '   i = 0'#10'    while i < prec'#10'      if e + 1 + i < 17'#10'        rb_str_catc(r, peekb(buf + e + 1 + i))'#10'      else'#10'        rb_str_catc(r, 48)'#10'      end'#10'      i += 1'#10'    end'#10'  end'#10'  return r'#10'end'#10#10'def rt_args2i(a, b)'#10'  p = alloc(8)'#10'  poke(p, rb_fix(a))'#10'  po',
    'ke(p + 4, rb_fix(b))'#10'  return p'#10'end'#10#10'# ---------------- representation des chaines (inspect) ----------------'#10#10'def rt_hexd(d)'#10'  return 48 + d if d < 10'#10'  return 55 + d'#10'end'#10#10'def rb_str_inspect(s)'#10'  r = rb_str_alloc($__cString, peek(s + 8) + 2)'#10'  rb_st',
    'r_catc(r, 34)'#10'  p = peek(s + 16)'#10'  n = peek(s + 8)'#10'  i = 0'#10'  while i < n'#10'    c = peekb(p + i)'#10'    if c == 34 or c == 92'#10'      rb_str_catc(r, 92)'#10'      rb_str_catc(r, c)'#10'    elsif c == 35 and i + 1 < n and (peekb(p + i + 1) == 123 or peekb(p + i + 1) ',
    '== 36 or peekb(p + i + 1) == 64)'#10'      rb_str_catc(r, 92)'#10'      rb_str_catc(r, c)'#10'    elsif c == 10'#10'      rb_str_cats(r, "\\n")'#10'    elsif c == 9'#10'      rb_str_cats(r, "\\t")'#10'    elsif c == 13'#10'      rb_str_cats(r, "\\r")'#10'    elsif c == 27'#10'      rb_str_',
    'cats(r, "\\e")'#10'    elsif c == 12'#10'      rb_str_cats(r, "\\f")'#10'    elsif c == 11'#10'      rb_str_cats(r, "\\v")'#10'    elsif c == 8'#10'      rb_str_cats(r, "\\b")'#10'    elsif c == 7'#10'      rb_str_cats(r, "\\a")'#10'    elsif c < 32'#10'      rb_str_cats(r, "\\u00")'#10'      ',
    'rb_str_catc(r, rt_hexd(c >> 4))'#10'      rb_str_catc(r, rt_hexd(c & 15))'#10'    elsif c == 127'#10'      rb_str_cats(r, "\\x7F")'#10'    else'#10'      rb_str_catc(r, c)'#10'    end'#10'    i += 1'#10'  end'#10'  rb_str_catc(r, 34)'#10'  return r'#10'end'#10#10'#!m String inspect m_str_inspect'#10'#!m',
    ' String dump m_str_inspect'#10'def m_str_inspect(slf, argc, argv, blk)'#10'  return rb_str_inspect(slf)'#10'end'#10#10'# ---------------- entrees et sorties (IO, File) ----------------'#10'# objet IO : variable @fd (Integer) ; lecture d''un fichier : @buf, @pos'#10#10'def rt_io_',
    'fd(io)'#10'  return rb_ivar_get(io, :@fd) >> 1'#10'end'#10#10'def rt_io_write(io, s)'#10'  fd = rt_io_fd(io)'#10'  if fd == 1'#10'    rb_out_str(s)'#10'    rb_flush if $__sync != 0'#10'  elsif fd == 2'#10'    rb_err_str(s)'#10'  else'#10'    os_write(fd, peek(s + 16), peek(s + 8))'#10'  end'#10'  return',
    ' 0'#10'end'#10#10'#!m IO write m_io_write'#10'def m_io_write(slf, argc, argv, blk)'#10'  k = 0'#10'  i = 0'#10'  while i < argc'#10'    s = rb_obj_as_string(peek(argv + 4 * i))'#10'    rt_io_write(slf, s)'#10'    k += peek(s + 8)'#10'    i += 1'#10'  end'#10'  return rb_fix(k)'#10'end'#10#10'#!m IO print m_io',
    '_print'#10'def m_io_print(slf, argc, argv, blk)'#10'  m_io_write(slf, argc, argv, blk)'#10'  return 0'#10'end'#10#10'#!m IO << m_io_shl'#10'def m_io_shl(slf, argc, argv, blk)'#10'  m_io_write(slf, argc, argv, blk)'#10'  return slf'#10'end'#10#10'def rt_puts_acc(r, v)'#10'  t = rb_type(v)'#10'  if t ==',
    ' T_ARRAY'#10'    i = 0'#10'    while i < peek(v + 8)'#10'      rt_puts_acc(r, peek(peek(v + 16) + 4 * i))'#10'      i += 1'#10'    end'#10'    rb_str_catc(r, 10) if peek(v + 8) == 0'#10'    return 0'#10'  end'#10'  s = rb_obj_as_string(v)'#10'  rb_str_cat_str(r, s)'#10'  n = peek(s + 8)'#10'  if n',
    ' == 0 or peekb(peek(s + 16) + n - 1) != 10'#10'    rb_str_catc(r, 10)'#10'  end'#10'  return 0'#10'end'#10#10'#!m IO puts m_io_puts'#10'def m_io_puts(slf, argc, argv, blk)'#10'  r = rb_str_lit("", 0)'#10'  rb_str_catc(r, 10) if argc == 0'#10'  i = 0'#10'  while i < argc'#10'    rt_puts_acc(r, pe',
    'ek(argv + 4 * i))'#10'    i += 1'#10'  end'#10'  rt_io_write(slf, r)'#10'  return 0'#10'end'#10#10'# IO#__reopen(nom, mode) : 1 ecriture, 2 ajout ; STDOUT et STDERR gardent'#10'# leur objet et ecrivent ensuite dans le fichier ; rend slf ou nil'#10'#!m IO __reopen m_io_reopen'#10'def m_io',
    '_reopen(slf, argc, argv, blk)'#10'  name = rt_str_check(peek(argv))'#10'  mode = peek(argv + 4) >> 1'#10'  fd = rt_io_fd(slf)'#10'  rb_flush'#10'  nf = os_create(name, mode)'#10'  return 0 if nf < 0'#10'  if fd == 1'#10'    $__ofd = nf'#10'  elsif fd == 2'#10'    $__efd = nf'#10'  else'#10'    os_',
    'close(fd) if fd > 3'#10'    rb_ivar_set(slf, :@fd, rb_fix(nf))'#10'  end'#10'  return slf'#10'end'#10#10'#!m IO flush m_io_flush'#10'#!m IO fsync m_io_flush'#10'def m_io_flush(slf, argc, argv, blk)'#10'  rb_flush'#10'  return slf'#10'end'#10#10'#!m IO sync= m_io_set_sync'#10'def m_io_set_sync(slf, arg',
    'c, argv, blk)'#10'  $__sync = rb_test(peek(argv))'#10'  rb_flush'#10'  return peek(argv)'#10'end'#10'#!m IO sync m_io_sync'#10'def m_io_sync(slf, argc, argv, blk)'#10'  return rb_bool($__sync)'#10'end'#10'#!m IO fileno m_io_fileno'#10'def m_io_fileno(slf, argc, argv, blk)'#10'  return rb_ivar_',
    'get(slf, :@fd)'#10'end'#10#10'#!m IO gets m_io_gets'#10'def m_io_gets(slf, argc, argv, blk)'#10'  fd = rt_io_fd(slf)'#10'  if fd == 0'#10'    s = rb_gets'#10'    $_ = s'#10'    return s'#10'  end'#10'  b = rb_ivar_get(slf, :@buf)'#10'  return 0 if b == 0',
    #10'  pos = rb_ivar_get(slf, :@pos) >> 1'#10'  n = peek(b + 8)'#10'  return 0 if pos >= n'#10'  p = peek(b + 16)'#10'  i = pos'#10'  while i < n and peekb(p + i) != 10'#10'    i += 1'#10'  end'#10'  i += 1 if i < n'#10'  rb_ivar_set(slf, :@pos, rb_fix(i))'#10'  s = rb_str_lit(p + pos, i - pos',
    ')'#10'  # fin de ligne MS-DOS'#10'  m = peek(s + 8)'#10'  if m >= 2 and peekb(peek(s + 16) + m - 2) == 13'#10'    pokeb(peek(s + 16) + m - 2, 10)'#10'    poke(s + 8, m - 1)'#10'  end'#10'  $_ = s'#10'  return s'#10'end'#10#10'#!m IO read m_io_read'#10'def m_io_read(slf, argc, argv, blk)'#10'  fd = r',
    't_io_fd(slf)'#10'  if fd == 0'#10'    r = rb_str_lit("", 0)'#10'    while 1'#10'      s = rb_gets'#10'      break if s == 0'#10'      rb_str_cat_str(r, s)'#10'    end'#10'    return r'#10'  end'#10'  b = rb_ivar_get(slf, :@buf)'#10'  return rb_str_lit("", 0) if b == 0'#10'  pos = rb_ivar_get(slf, ',
    ':@pos) >> 1'#10'  rb_ivar_set(slf, :@pos, rb_fix(peek(b + 8)))'#10'  return rt_str_sub(b, pos, peek(b + 8) - pos)'#10'end'#10#10'#!m IO eof? m_io_eof'#10'def m_io_eof(slf, argc, argv, blk)'#10'  fd = rt_io_fd(slf)'#10'  if fd == 0'#10'    if $__ipos >= $__ilen and $__ieof == 0'#10'      ',
    'rt_fill_in'#10'    end'#10'    return rb_bool($__ieof != 0 && $__ipos >= $__ilen)'#10'  end'#10'  b = rb_ivar_get(slf, :@buf)'#10'  return QTRUE if b == 0'#10'  return rb_bool((rb_ivar_get(slf, :@pos) >> 1) >= peek(b + 8))'#10'end'#10#10'#!m IO close m_io_close'#10'def m_io_close(slf, ar',
    'gc, argv, blk)'#10'  fd = rt_io_fd(slf)'#10'  os_close(fd) if fd > 2'#10'  rb_ivar_set(slf, :@fd, rb_fix(-1))'#10'  rb_ivar_set(slf, :@closed, QTRUE)'#10'  return 0'#10'end'#10#10'# File.__open(nom, mode) : 0 lecture (contenu en memoire), 1 ecriture,'#10'# 2 ajout ; rend un objet Fil',
    'e ou nil'#10'#!m File __open m_file_open s'#10'def m_file_open(slf, argc, argv, blk)'#10'  name = rt_str_check(peek(argv))'#10'  mode = peek(argv + 4) >> 1'#10'  f = rb_newobj($__cFile, T_OBJECT, 20)'#10'  rb_ivar_set(f, :@path, name)'#10'  if mode == 0'#10'    b = os_readfile(name',
    ')'#10'    return 0 if b == 0'#10'    rb_ivar_set(f, :@fd, rb_fix(3))'#10'    rb_ivar_set(f, :@buf, b)'#10'    rb_ivar_set(f, :@pos, 1)'#10'    return f'#10'  end'#10'  fd = os_create(name, mode)'#10'  return 0 if fd < 0'#10'  rb_ivar_set(f, :@fd, rb_fix(fd))'#10'  return f'#10'end'#10#10'#!m File __',
    'readall m_file_readall s'#10'def m_file_readall(slf, argc, argv, blk)'#10'  return os_readfile(rt_str_check(peek(argv)))'#10'end'#10#10'#!m File exist? m_file_exist s'#10'def m_file_exist(slf, argc, argv, blk)'#10'  return rb_bool(os_exists(rt_st',
    'r_check(peek(argv))))'#10'end'#10#10'#!m File delete m_file_delete s'#10'#!m File unlink m_file_delete s'#10'def m_file_delete(slf, argc, argv, blk)'#10'  i = 0'#10'  while i < argc'#10'    os_delete(rt_str_check(peek(argv + 4 * i)))'#10'    i += 1'#10'  end'#10'  return rb_fix(argc)'#10'end'#10'# -',
    '--------------- expressions regulieres ----------------'#10'# Le motif est analyse en arbre (noeuds de 5 mots : genre, a, b, c, d),'#10'# puis traduit en programme pour une machine a retour arriere :'#10'# instructions de 3 mots (code, x, y).'#10'#   1 CHAR c   2 AN',
    'Y   3 CLASS table   4 SPLIT x y   5 JMP x'#10'#   6 SAVE n   7 MATCH 8 BOL 9 EOL 10 \A 11 \z 12 \Z 13 \b 14 \B'#10'#   15 CHARI c 16 BACKREF n 17 LOOK neg fin 18 ANYNL'#10'# Options : 1 i, 2 x, 4 m.'#10#10'#!c RE_CHAR 1'#10'#!c RE_ANY 2'#10'#!c RE_CLASS 3'#10'#!c RE_SPLIT 4'#10'#!c R',
    'E_JMP 5'#10'#!c RE_SAVE 6'#10'#!c RE_MATCH 7'#10#10'def re_node(k, a, b, c, d)'#10'  n = alloc(20)'#10'  poke(n, k)'#10'  poke(n + 4, a)'#10'  poke(n + 8, b)'#10'  poke(n + 12, c)'#10'  poke(n + 16, d)'#10'  return n'#10'end'#10#10'# genres de noeuds : 1 car, 2 point, 3 classe, 4 suite, 5 alternative,',
    #10'# 6 groupe, 7 repetition, 8 assertion, 9 vide, 10 reference, 11 regard'#10#10'def re_err(msg)'#10'  s = rb_str_cstr(msg)'#10'  rb_str_cats(s, ": /")'#10'  rb_str_cat_str(s, $__resrc)'#10'  rb_str_cats(s, "/")'#10'  rb_raise_str($__cRegexpError, s)'#10'  return 0'#10'end'#10#10'def re_peek',
    #10'  return -1 if $__repos >= $__relen'#10'  return peekb($__rep + $__repos)'#10'end'#10#10'def re_skipx'#10'  if $__reopt & 2 != 0'#10'    while $__repos < $__relen'#10'      c = peekb($__rep + $__repos)'#10'      if c == 35'#10'        while $__repos < $__relen and peekb($__rep + $__',
    'repos) != 10'#10'          $__repos += 1'#10'        end'#10'      elsif rt_isspace(c) != 0'#10'        $__repos += 1'#10'      else'#10'        break'#10'      end'#10'    end'#10'  end'#10'  return 0'#10'end'#10#10'def re_cls_add(t, c)'#10'  pokeb(t + c, 1)'#10'  if $__reopt & 1 != 0'#10'    pokeb(t + c + 32,',
    ' 1) if c >= 65 and c <= 90'#10'    pokeb(t + c - 32, 1) if c >= 97 and c <= 122'#10'  end'#10'  return 0'#10'end'#10#10'# classe predefinie : d D w W s S h H'#10'def re_cls_named(t, c)'#10'  i = 0'#10'  while i < 256'#10'    ok = 0'#10'    if c == 100 or c == 68'#10'      ok = 1 if i >= 48 and i',
    ' <= 57'#10'    elsif c == 119 or c == 87'#10'      ok = 1 if (i >= 48 and i <= 57) or (i >= 65 and i <= 90) or (i >= 97 and i <= 122) or i == 95'#10'    elsif c == 115 or c == 83'#10'      ok = 1 if rt_isspace(i) != 0'#10'    elsif c == 104 or c == 72'#10'      ok = 1 if (i',
    ' >= 48 and i <= 57) or (i >= 65 and i <= 70) or (i >= 97 and i <= 102)'#10'    end'#10'    ok = 1 - ok if c == 68 or c == 87 or c == 83 or c == 72'#10'    pokeb(t + i, 1) if ok != 0'#10'    i += 1'#10'  end'#10'  return 0'#10'end'#10#10'def re_is_named(c)'#10'  return 1 if c == 100 or c ',
    '== 68 or c == 119 or c == 87 or c == 115 or c == 83 or c == 104 or c == 72'#10'  return 0'#10'end'#10#10'# caractere d''echappement simple ; -1 si ce n''en est pas un'#10'def re_esc_char(c)'#10'  return 10 if c == 110'#10'  return 9 if c == 116'#10'  return 13 if c == 114'#10'  return ',
    '12 if c == 102'#10'  return 11 if c == 118'#10'  return 27 if c == 101'#10'  return 7 if c == 97'#10'  return 0 if c == 48'#10'  return c'#10'end'#10#10'def re_hex'#10'  v = 0'#10'  k = 0'#10'  while k < 2 and $__repos < $__relen'#10'    d = rt_digit(peekb($__rep + $__repos))'#10'    break if d >= 1',
    '6'#10'    v = v * 16 + d'#10'    $__repos += 1'#10'    k += 1'#10'  end'#10'  return v'#10'end'#10#10'def re_parse_class'#10'  t = alloc(256)'#10'  neg = 0'#10'  if re_peek == 94'#10'    neg = 1'#10'    $__repos += 1'#10'  end'#10'  first = 1'#10'  while 1'#10'    c = re_peek'#10'    re_err("premature end of char-class',
    '") if c < 0'#10'    break if c == 93 and first == 0'#10'    first = 0'#10'    $__repos += 1'#10'    if c == 91 and re_peek == 58'#10'      # [:alpha:]'#10'      st = $__repos + 1'#10'      e = st'#10'      while e < $__relen and peekb($__rep + e) != 58'#10'        e += 1'#10'      end'#10'    ',
    '  nm = rb_str_lit($__rep + st, e - st)'#10'      $__repos = e + 2'#10'      i = 0'#10'      while i < 256'#10'        ok = 0'#10'        al = 0'#10'        al = 1 if (i >= 65 and i <= 90) or (i >= 97 and i <= 122)'#10'        dg = 0'#10'        dg = 1 if i >= 48 and i <= 57'#10'       ',
    ' ok = al if rb_str_eq(nm, rb_str_lit("alpha", 5)) != 0'#10'        ok = dg if rb_str_eq(nm, rb_str_lit("digit", 5)) != 0'#10'        ok = al | dg if rb_str_eq(nm, rb_str_lit("alnum", 5)) != 0'#10'        ok = rt_isspace(i) if rb_str_eq(nm, rb_str_lit("space", 5)',
    ') != 0'#10'        ok = 1 if rb_str_eq(nm, rb_str_lit("upper", 5)) != 0 and i >= 65 and i <= 90'#10'        ok = 1 if rb_str_eq(nm, rb_str_lit("lower", 5)) != 0 and i >= 97 and i <= 122'#10'        ok = 1 if rb_str_eq(nm, rb_str_lit("punct", 5)) != 0 and ((i >= ',
    '33 and i <= 47) or (i >= 58 and i <= 64) or (i >= 91 and i <= 96) or (i >= 123 and i <= 126))'#10'        ok = 1 if rb_str_eq(nm, rb_str_lit("xdigit", 6)) != 0 and rt_digit(i) < 16'#10'        pokeb(t + i, 1) if ok != 0'#10'        i += 1'#10'      end'#10'      next'#10'  ',
    '  end'#10'    if c == 92'#10'      c = re_peek'#10'      $__repos += 1'#10'      if re_is_named(c) != 0'#10'        re_cls_named(t, c)'#10'        next'#10'      end'#10'      if c == 120'#10'        c = re_hex'#10'      else'#10'        c = re_esc_char(c)'#10'      end'#10'    end'#10'    if re_peek == 4',
    '5 and $__repos + 1 < $__relen and peekb($__rep + $__repos + 1) != 93'#10'      $__repos += 1'#10'      d = re_peek'#10'      $__repos += 1'#10'      if d == 92'#10'        d = re_esc_char(re_peek)'#10'        $__repos += 1'#10'      end'#10'      while c <= d'#10'        re_cls_add(t, ',
    'c)'#10'        c += 1'#10'      end'#10'    else'#10'      re_cls_add(t, c)'#10'    end'#10'  end'#10'  $__repos += 1'#10'  if neg != 0'#10'    i = 0'#10'    while i < 256'#10'      pokeb(t + i, 1 - peekb(t + i))'#10'      i += 1'#10'    end'#10'  end'#10'  return re_node(3, t, 0, 0, 0)'#10'end'#10#10'def re_parse_atom',
    #10'  re_skipx'#10'  c = re_peek'#10'  $__repos += 1'#10'  if c == 40'#10'    if re_peek == 63'#10'      $__repos += 1'#10'      d = re_peek'#10'      $__repos += 1'#10'      if d == 58'#10'        n = re_parse_alt'#10'        re_err("end pattern with unmatched parenthesis") if re_peek != 41'#10,
    '        $__repos += 1'#10'        return n'#10'      end'#10'      if d == 61 or d == 33'#10'        n = re_parse_alt'#10'        re_err("end pattern with unmatched parenthesis") if re_peek != 41'#10'        $__repos += 1'#10'        neg = 0'#10'        neg = 1 if d == 33'#10'        r',
    'eturn re_node(11, n, neg, 0, 0)'#10'      end'#10'      if __lazy(:__re_lookbehind)'#10'        return re_parse_lookb if d == 60 and (re_peek == 61 or re_peek == 33)'#10'      end'#10'      if d == 60 and re_peek != 61 and re_peek != 33'#10,
    '        # groupe nomme (?<nom>...)'#10'        st = $__repos'#10'        while $__repos < $__relen and peekb($__rep + $__repos) != 62'#10'          $__repos += 1'#10'     ',
    '   end'#10'        nm = rb_str_lit($__rep + st, $__repos - st)'#10'        $__repos += 1'#10'        $__regrp += 1'#10'        g = $__regrp'#10'        pr = rb_ary_new'#10'        rb_ary_push(pr, nm)'#10'        rb_ary_push(pr, rb_fix(g))'#10'        rb_ary_push($__renames, pr)'#10'   ',
    '     n = re_parse_alt'#10'        re_err("end pattern with unmatched parenthesis") if re_peek != 41'#10'        $__repos += 1'#10'        return re_node(6, g, n, 0, 0)'#10'      end'#10'      if d == 105 or d == 109 or d == 120 or d == 45'#10'        # options en ligne (?i)',
    ' (?m) (?x) : appliquees au reste'#10'        $__repos -= 1'#10'        while $__repos < $__relen and re_peek != 41 and re_peek != 58'#10'          o = re_peek'#10'          $__reopt = $__reopt | 1 if o == 105'#10'          $__reopt = $__reopt | 4 if o == 109'#10'          $',
    '__reopt = $__reopt | 2 if o == 120'#10'          $__repos += 1'#10'        end'#10'        if re_peek == 58'#10'          $__repos += 1'#10'          n = re_parse_alt'#10'          re_err("end pattern with unmatched parenthesis") if re_peek != 41'#10'          $__repos += 1'#10'   ',
    '       return n'#10'        end'#10'        $__repos += 1'#10'        return re_node(9, 0, 0, 0, 0)'#10'      end'#10'      re_err("undefined group option")'#10'    end'#10'    $__regrp += 1'#10'    g = $__regrp'#10'    n = re_parse_alt'#10'    re_err("end pattern with unmatched parenthesi',
    's") if re_peek != 41'#10'    $__repos += 1'#10'    return re_node(6, g, n, 0, 0)'#10'  end'#10'  if c == 91'#10'    return re_parse_class'#10'  end'#10'  if c == 46'#10'    if $__reopt & 4 != 0'#10'      return re_node(2, 1, 0, 0, 0)'#10'    end'#10'    return re_node(2, 0, 0, 0, 0)'#10'  end'#10'  re',
    'turn re_node(8, 8, 0, 0, 0) if c == 94'#10'  return re_node(8, 9, 0, 0, 0) if c == 36'#10'  if c == 92'#10'    c = re_peek'#10'    $__repos += 1'#10'    if re_is_named(c) != 0'#10'      t = alloc(256)'#10'      re_cls_named(t, c)'#10'      return re_node(3, t, 0, 0, 0)'#10'    end'#10'    ',
    'return re_node(8, 10, 0, 0, 0) if c == 65'#10'    return re_node(8, 11, 0, 0, 0) if c == 122'#10'    return re_node(8, 12, 0, 0, 0) if c == 90'#10'    return re_node(8, 13, 0, 0, 0) if c == 98'#10'    return re_node(8, 14, 0, 0, 0) if c == 66'#10'    return re_node(8, 1',
    '0, 0, 0, 0) if c == 71'#10'    if c >= 49 and c <= 57'#10'      return re_node(10, c - 48, 0, 0, 0)'#10'    end'#10'    if c == 107 and re_peek == 60'#10'      $__repos += 1'#10'      st = $__repos'#10'      while $__repos < $__relen and peekb($__rep + $__repos) != 62'#10'        $',
    '__repos += 1'#10'      end'#10'      nm = rb_str_lit($__rep + st, $__repos - st)'#10'      $__repos += 1'#10'      i = 0'#10'      while i < peek($__renames + 8)'#10'        pr = rb_ary_entry($__renames, i)'#10'        if rb_str_eq(rb_ary_entry(pr, 0), nm) != 0'#10'          return',
    ' re_node(10, rb_ary_entry(pr, 1) >> 1, 0, 0, 0)'#10'        end'#10'        i += 1'#10'      end'#10'      re_err("undefined name reference")'#10'    end'#10'    if c == 120'#10'      c = re_hex'#10'    else'#10'      c = re_esc_char(c)'#10'    end'#10'    return re_node(1, c, 0, 0, 0)'#10'  end'#10' ',
    ' return re_node(1, c, 0, 0, 0)'#10'end'#10#10'def re_parse_num'#10'  v = 0'#10'  while $__repos < $__relen and peekb($__rep + $__repos) >= 48 and peekb($__rep + $__repos) <= 57'#10'    v = v * 10 + peekb($__rep + $__repos) - 48'#10'    $__repos += 1'#10'  end'#10'  return v'#10'end'#10#10'def ',
    're_parse_rep'#10'  n = re_parse_atom'#10'  while 1'#10'    re_skipx'#10'    c = re_peek'#10'    mn = -1'#10'    if c == 42'#10'      mn = 0'#10'      mx = -1'#10'      $__repos += 1'#10'    elsif c == 43'#10'      mn = 1'#10'      mx = -1'#10'      $__repos += 1'#10'    elsif c == 63'#10'      mn = 0'#10'      mx',
    ' = 1'#10'      $__repos += 1'#10'    elsif c == 123 and $__repos + 1 < $__relen and (rt_digit(peekb($__rep + $__repos + 1)) < 10 or peekb($__rep + $__repos + 1) == 44)'#10'      sv = $__repos'#10'      $__repos += 1'#10'      mn = re_parse_num'#10'      mx = mn'#10'      if re_',
    'peek == 44'#10'        $__repos += 1'#10'        if re_peek == 125'#10'          mx = -1'#10'        else'#10'          mx = re_parse_num'#10'        end'#10'      end'#10'      if re_peek != 125'#10'        $__repos = sv'#10'        mn = -1'#10'      else'#10'        $__repos += 1'#10'      end'#10'    e',
    'nd'#10'    break if mn < 0'#10'    greedy = 1'#10'    if re_peek == 63'#10'      greedy = 0'#10'      $__repos += 1'#10'    elsif re_peek == 43'#10'      $__repos += 1'#10'    end'#10'    n = re_node(7, n, mn, mx, greedy)'#10'  end'#10'  return n'#10'end'#10#10'def re_parse_seq'#10'  n = re_node(9, 0, 0, 0,',
    ' 0)'#10'  while 1'#10'    re_skipx'#10'    c = re_peek'#10'    break if c < 0 or c == 124 or c == 41'#10'    m = re_parse_rep'#10'    if peek(n) == 9'#10'      n = m'#10'    else'#10'      n = re_node(4, n, m, 0, 0)'#10'    end'#10'  end'#10'  return n'#10'end'#10#10'def re_parse_alt'#10'  n = re_parse_seq'#10'  wh',
    'ile re_peek == 124'#10'    $__repos += 1'#10'    m = re_parse_seq'#10'    n = re_node(5, n, m, 0, 0)'#10'  end'#10'  return n'#10'end'#10#10'# emission du programme'#10'def re_emit(op, x, y)'#10'  n = $__recnt'#10'  if n >= $__recap'#10'    nc = $__recap * 2'#10'    nc = 64 if nc == 0'#10'    np = alloc',
    '(12 * nc)'#10'    memmove(np, $__reprog, 12 * n) if n > 0'#10'    $__reprog = np'#10'    $__recap = nc'#10'  end'#10'  q = $__reprog + 12 * n'#10'  poke(q, op)'#10'  poke(q + 4, x)'#10'  poke(q + 8, y)'#10'  $__recnt = n + 1'#10'  return n'#10'end'#10#10'def re_patch(i, x, y)'#10'  q = $__reprog + 12 * ',
    'i'#10'  poke(q + 4, x)'#10'  poke(q + 8, y)'#10'  return 0'#10'end'#10#10'def re_gen(n)'#10'  k = peek(n)'#10'  if k == 1'#10'    c = peek(n + 4)'#10'    if $__reopt & 1 != 0 and ((c >= 65 and c <= 90) or (c >= 97 and c <= 122))'#10'      re_emit(15, c | 32, 0)'#10'    else'#10'      re_emit(1, c, 0',
    ')'#10'    end'#10'  elsif k == 2'#10'    if peek(n + 4) != 0'#10'      re_emit(18, 0, 0)'#10'    else'#10'      re_emit(2, 0, 0)'#10'    end'#10'  elsif k == 3'#10'    re_emit(3, peek(n + 4), 0)'#10'  elsif k == 4'#10'    re_gen(peek(n + 4))'#10'    re_gen(peek(n + 8))'#10'  elsif k == 5'#10'    s = re_em',
    'it(4, 0, 0)'#10'    re_gen(peek(n + 4))'#10'    j = re_emit(5, 0, 0)'#10'    l2 = $__recnt'#10'    re_gen(peek(n + 8))'#10'    re_patch(s, s + 1, l2)'#10'    re_patch(j, $__recnt, 0)'#10'  elsif k == 6'#10'    g = peek(n + 4)'#10'    re_emit(6, 2 * g, 0)'#10'    re_gen(peek(n + 8))'#10'    re_',
    'emit(6, 2 * g + 1, 0)'#10'  elsif k == 7'#10'    sub = peek(n + 4)'#10'    mn = peek(n + 8)'#10'    mx = peek(n + 12)'#10'    gr = peek(n + 16)'#10'    i = 0'#10'    while i < mn'#10'      re_gen(sub)'#10'      i += 1'#10'    end'#10'    if mx < 0'#10'      l1 = re_emit(4, 0, 0)'#10'      re_gen(sub)'#10,
    '      re_emit(5, l1, 0)'#10'      if gr != 0'#10'        re_patch(l1, l1 + 1, $__recnt)'#10'      else'#10'        re_patch(l1, $__recnt, l1 + 1)'#10'      end'#10'    else'#10'      fix = rb_ary_new'#10'      while i < mx'#10'        s = re_emit(4, 0, 0)'#10'        rb_ary_push(fix, rb_fi',
    'x(s))'#10'        re_gen(sub)'#10'        i += 1'#10'      end'#10'      j = 0'#10'      while j < peek(fix + 8)'#10'        s = rb_ary_entry(fix, j) >> 1'#10'        if gr != 0'#10'          re_patch(s, s + 1, $__recnt)'#10'        else'#10'          re_patch(s, $__recnt, s + 1)'#10'        e',
    'nd'#10'        j += 1'#10'      end'#10'    end'#10'  elsif k == 8'#10'    re_emit(peek(n + 4), 0, 0)'#10'  elsif k == 10'#10'    re_emit(16, peek(n + 4), 0)'#10'  elsif k == 11'#10'    s = re_emit(17, peek(n + 8), 0)'#10'    re_gen(peek(n + 4))'#10'    re_emit(7, 0, 0)'#10,
    '    re_patch(s, peek(n + 8), $__recnt)'#10'  end'#10'  re_gen_lookb(n) if __lazy(:__re_lookbehind)'#10'  return 0'#10'end'#10#10'# compile la source ; rend [programme, nombre de groupes, noms]'#10'def re_compile(src, opt)'#10'  $__resrc = src'#10'  $__rep = peek(src + 16)'#10,
    '  $__relen = peek(src + 8)'#10'  $__repos = 0'#10'  $__reopt = opt'#10'  $__regrp = 0'#10'  $__r',
    'enames = rb_ary_new'#10'  n = re_parse_alt'#10'  if $__repos < $__relen'#10'    re_err("unmatched close parenthesis")'#10'  end'#10'  $__reprog = 0'#10'  $__recnt = 0'#10'  $__recap = 0'#10'  re_gen(n)'#10'  re_emit(7, 0, 0)'#10'  r = alloc(16)'#10'  poke(r, $__reprog)'#10'  poke(r + 4, $__regrp)'#10,
    '  poke(r + 8, $__renames)'#10'  poke(r + 12, $__recnt)'#10'  return r'#10'end'#10#10'def re_isword(c)'#10'  return 1 if (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95 or c >= 128'#10'  return 0'#10'end'#10#10'# machine a retour arriere ; caps : 2 * ',
    '(ngroupes + 1) mots'#10'# la pile de retour arriere est reutilisee d''un essai a l''autre (sans'#10'# ramasse-miettes, une pile par position essayee epuisait la memoire) ;'#10'# un appel imbrique (assertion) prend sa propre pile'#10'def re_run(prog, pc, p, n, sp, caps',
    ', ncap)'#10'  return re_run1(prog, pc, p, n, sp, caps, ncap, alloc(1024), 128) if $__rebusy != 0'#10'  if $__restk == 0'#10'    $__restk = alloc(1024)'#10'    $__rescap = 128'#10'  end'#10'  $__rebusy = 1'#10'  e = re_run1(prog, pc, p, n, sp, caps, ncap, $__restk, $__rescap)'#10'  ',
    '$__rebusy = 0'#10'  return e'#10'end'#10#10'def re_run1(prog, pc, p, n, sp, caps, ncap, stk, scap)'#10'  top = 0'#10'  while 1'#10'    q = prog + 12 * pc'#10'    op = peek(q)'#10'    ok = 1'#10'    if op == 1'#10'      if sp < n and peekb(p + sp) == peek(q + 4)'#10'        sp += 1'#10'        pc += ',
    '1'#10'      else'#10'        ok = 0'#10'      end'#10'    elsif op == 15'#10'      if sp < n and (peekb(p + sp) | 32) == peek(q + 4)'#10'        sp += 1'#10'        pc += 1'#10'      else'#10'        ok = 0'#10'      end'#10'    elsif op == 2'#10'      if sp < n and peekb(p + sp) != 10'#10'        sp ',
    '+= 1'#10'        pc += 1'#10'      else'#10'        ok = 0'#10'      end'#10'    elsif op == 18'#10'      if sp < n'#10'        sp += 1'#10'        pc += 1'#10'      else'#10'        ok = 0'#10'      end'#10'    elsif op == 3'#10'      if sp < n and peekb(peek(q + 4) + peekb(p + sp)) != 0'#10'        sp +',
    '= 1'#10'        pc += 1'#10'      else'#10'        ok = 0'#10'      end'#10'    elsif op == 4'#10'      if top + 2 > scap'#10'        ns = alloc(16 * scap)'#10'        memmove(ns, stk, 8 * top)'#10'        stk = ns'#10'        scap = scap * 2'#10'      end'#10'      poke(stk + 4 * top, peek(q + 8)',
    ')'#10'      poke(stk + 4 * top + 4, sp)'#10'      top += 2'#10'      pc = peek(q + 4)'#10'    elsif op == 5'#10'      pc = peek(q + 4)'#10'    elsif op == 6'#10'      if top + 2 > scap'#10'        ns = alloc(16 * scap)'#10'        memmove(ns, stk, 8 * top)'#10'        stk = ns'#10'        scap',
    ' = scap * 2'#10'      end'#10'      k = peek(q + 4)'#10'      poke(stk + 4 * top, -1 - k)'#10'      poke(stk + 4 * top + 4, peek(caps + 4 * k))'#10'      top += 2'#10'      poke(caps + 4 * k, sp)'#10'      pc += 1'#10'    elsif op == 7'#10'      return sp'#10'    elsif op == 8'#10'      if sp ',
    '== 0 or peekb(p + sp - 1) == 10'#10'        pc += 1'#10'      else'#10'        ok = 0'#10'      end'#10'    elsif op == 9'#10'      if sp == n or peekb(p + sp) == 10'#10'        pc += 1'#10'      else'#10'        ok = 0'#10'      end'#10'    elsif op == 10'#10'      if sp == 0'#10'        pc += 1'#10'    ',
    '  else'#10'        ok = 0'#10'      end'#10'    elsif op == 11'#10'      if sp == n'#10'        pc += 1'#10'      else'#10'        ok = 0'#10'      end'#10'    elsif op == 12'#10'      if sp == n or (sp == n - 1 and peekb(p + sp) == 10)'#10'        pc += 1'#10'      else'#10'        ok = 0'#10'      end'#10' ',
    '   elsif op == 13 or op == 14'#10'      a = 0'#10'      b = 0'#10'      a = re_isword(peekb(p + sp - 1)) if sp > 0'#10'      b = re_isword(peekb(p + sp)) if sp < n'#10'      if (a != b) == (op == 13)'#10'        pc += 1'#10'      else'#10'        ok = 0'#10'      end'#10'    elsif op == 16',
    #10'      k = peek(q + 4)'#10'      if k < ncap'#10'        b = peek(caps + 8 * k)'#10'        e = peek(caps + 8 * k + 4)'#10'        if b >= 0 and e >= b'#10'          m = e - b'#10'          if sp + m <= n and rt_memeq(p + b, p + sp, m) != 0'#10'            sp += m'#10'            p',
    'c += 1'#10'          else'#10'            ok = 0'#10'          end'#10'        else'#10'          pc += 1'#10'        end'#10'      else'#10'        ok = 0'#10'      end'#10'    elsif op == 17'#10'      c2 = alloc(8 * ncap)'#10'      memmove(c2, caps, 8 * ncap)'#10'      r = re_run(prog, pc + 1, p, n,',
    ' sp, c2, ncap)'#10'      found = 0'#10'      found = 1 if r >= 0'#10'      if found != peek(q + 4)'#10'        memmove(caps, c2, 8 * ncap) if found != 0'#10'        pc = peek(q + 8)'#10'      else'#10'        ok = 0'#10'      end'#10'    else'#10'      ok = 0'#10,
    '      if __lazy(:__re_lookbehind)'#10'        k = re_run_lookb(prog, pc, p, n, sp, caps, ncap)'#10'        if k >= 0'#10'          pc = k'#10'          ok = 1'#10'        end'#10'      end'#10'    end'#10'    if ok == 0'#10'      #',
    ' retour arriere'#10'      while 1'#10'        return -1 if top == 0'#10'        top -= 2'#10'        x = peek(stk + 4 * top)'#10'        if x < 0'#10'          poke(caps + 4 * (-1 - x), peek(stk + 4 * top + 4))'#10'        else'#10'          pc = x'#10'          sp = peek(stk + 4 * top',
    ' + 4)'#10'          break'#10'        end'#10'      end'#10'    end'#10'  end'#10'  return -1'#10'end'#10#10'# objet Regexp : @source, @options, @__prog (programme compile)'#10'def rb_regex_new(src, opt)'#10'  if $__recache == 0'#10'    $__recache = rb_hash_new'#10'  end'#10'  key = rb_str_dup(src)'#10'  rb',
    '_str_catc(key, 47)'#10'  rb_str_catc(key, 48 + opt)'#10'  r = rb_hash_lookup($__recache, key)'#10'  return r if r != QUNDEF'#10'  r = rt_regex_make(src, opt)'#10'  rb_hash_aset($__recache, key, r)'#10'  return r'#10'end'#10#10'def rt_regex_make(src, opt)'#10'  r = rb_newobj($__cRegexp, T',
    '_OBJECT, 20)'#10'  rb_ivar_set(r, :@source, rb_str_dup(src))'#10'  rb_ivar_set(r, :@options, rb_fix(opt))'#10'  rb_ivar_set(r, :__prog, re_compile(src, opt))'#10'  return r'#10'end'#10#10'#!m Regexp new m_re_new s'#10'#!m Regexp compile m_re_new s'#10'def m_re_new(slf, argc, argv, bl',
    'k)'#10'  x = peek(argv)'#10'  return x if rt_is_regexp(x) != 0'#10'  opt = 0'#10'  if argc > 1'#10'    o = peek(argv + 4)'#10'    if o & 1 != 0'#10'      opt = o >> 1'#10'    elsif rb_test(o) != 0'#10'      opt = 1'#10'    end'#10'  end'#10'  return rt_regex_make(rt_str_check(x), opt)'#10'end'#10#10'#!m Reg',
    'exp escape m_re_escape s'#10'#!m Regexp quote m_re_escape s'#10'def m_re_escape(slf, argc, argv, blk)'#10'  s = rb_obj_as_string(peek(argv))'#10'  r = rb_str_lit("", 0)'#10'  i = 0'#10'  while i < peek(s + 8)'#10'    c = peekb(peek(s + 16) + i)'#10'    if c == 10'#10'      rb_str_cats(',
    'r, "\\n")'#10'    elsif c == 9'#10'      rb_str_cats(r, "\\t")'#10'    elsif c == 32'#10'      rb_str_cats(r, "\\ ")'#10'    else'#10'      if c == 46 or c == 42 or c == 63 or c == 43 or c == 94 or c == 36 or c == 124 or c == 40 or c == 41 or c == 91 or c == 93 or c == 123 ',
    'or c == 125 or c == 92 or c == 47 or c == 45'#10'        rb_str_catc(r, 92)'#10'      end'#10'      rb_str_catc(r, c)'#10'    end'#10'    i += 1'#10'  end'#10'  return r'#10'end'#10#10'# recherche dans s a partir de st : tableau des positions (Integer,'#10'# -1 = groupe absent) ou nil ; ancr',
    'e : seulement a la position st'#10'def rt_re_search(re, s, st, anchor)'#10'  c = rb_ivar_get(re, :__prog)'#10'  prog = peek(c)'#10'  ng = peek(c + 4) + 1'#10'  caps = alloc(8 * ng)'#10'  p = peek(s + 16)'#10'  n = peek(s + 8)'#10'  i = st'#10'  while i <= n'#10'    memset(caps, 255, 8 * ng',
    ')'#10'    e = re_run(prog, 0, p, n, i, caps, ng)'#10'    if e >= 0'#10'      poke(caps, i)'#10'      poke(caps + 4, e)'#10'      r = rb_ary_alloc($__cArray, 2 * ng)'#10'      k = 0'#10'      while k < 2 * ng'#10'        rb_ary_push(r, rb_fix(peek(caps + 4 * k)))'#10'        k += 1'#10'    ',
    '  end'#10'      return r'#10'    end'#10'    break if anchor != 0'#10'    i += 1'#10'  end'#10'  return 0'#10'end'#10#10'def rt_match_new(re, s, caps)'#10'  m = rb_newobj($__cMatchData, T_OBJECT, 20)'#10'  rb_ivar_set(m, :__str, s)'#10'  rb_ivar_set(m, :__caps, caps)'#10'  rb_ivar_set(m, :__re, re)'#10,
    '  return m'#10'end'#10#10'# Regexp#__match(chaine, debut) : MatchData ou nil ; met a jour $~'#10'#!m Regexp __match m_re_match'#10'def m_re_match(slf, argc, argv, blk)'#10'  s = peek(argv)'#10'  if s == 0'#10'    $~ = 0'#10'    return 0'#10'  end'#10'  s = rb_obj_as_string(s) if rb_type(s) =',
    '= T_SYMBOL'#10'  s = rt_str_check(s)'#10'  st = 0'#10'  st = peek(argv + 4) >> 1 if argc > 1'#10'  st += peek(s + 8) if st < 0'#10'  anchor = 0'#10'  anchor = 1 if argc > 2 and rb_test(peek(argv + 8)) != 0'#10'  if st < 0 or st > peek(s + 8)'#10'    $~ = 0'#10'    return 0'#10'  end'#10'  caps',
    ' = rt_re_search(slf, s, st, anchor)'#10'  if caps == 0'#10'    $~ = 0'#10'    return 0'#10'  end'#10'  m = rt_match_new(slf, rb_str_dup(s), caps)'#10'  $~ = m'#10'  return m'#10'end'#10#10'#!m Regexp source m_re_source'#10'def m_re_source(slf, argc, argv, blk)'#10'  return rb_ivar_get(slf, :@sou',
    'rce)'#10'end'#10'#!m Regexp options m_re_options'#10'def m_re_options(slf, argc, argv, blk)'#10'  return rb_ivar_get(slf, :@options)'#10'end'#10'#!m Regexp __names m_re_names'#10'def m_re_names(slf, argc, argv, blk)'#10'  return peek(rb_ivar_get(slf, :__prog) + 8)'#10'end'#10'#!m Regexp __',
    'ngroups m_re_ngroups'#10'def m_re_ngroups(slf, argc, argv, blk)'#10'  return rb_fix(peek(rb_ivar_get(slf, :__prog) + 4))'#10'end'#10#10'#!m Regexp inspect m_re_inspect'#10'def m_re_inspect(slf, argc, argv, blk)'#10'  r = rb_str_lit("/", 1)'#10'  s = rb_ivar_get(slf, :@source)'#10'  i',
    ' = 0'#10'  while i < peek(s + 8)'#10'    c = peekb(peek(s + 16) + i)'#10'    rb_str_catc(r, 92) if c == 47'#10'    rb_str_catc(r, c)'#10'    i += 1'#10'  end'#10'  rb_str_catc(r, 47)'#10'  o = rb_ivar_get(slf, :@options) >> 1'#10'  rb_str_catc(r, 109) if o & 4 != 0'#10'  rb_str_catc(r, 105',
    ') if o & 1 != 0'#10'  rb_str_catc(r, 120) if o & 2 != 0'#10'  return r'#10'end'#10#10'#!m Object __filename m_k_filename'#10'def m_k_filename(slf, argc, argv, blk)'#10'  l = peek(argv) >> 1'#10'  return rb_str_cstr(peek(filetab + 4 * (l >> 16)))'#10'end'#10#10'def rb_nth_ref(n)'#10'  m = $~'#10'  ',
    'return 0 if m == 0'#10'  return rb_funcall1(m, :[], n)'#10'end'#10#10'# ---------------- demarrage et fin ----------------'#10#10'def rt_class(name, sup)'#10'  return rt_defclass(name, sup)'#10'end'#10#10'def rb_init'#10'#IF WIN32'#10'  $__hin = GetStdHandle(-10)'#10'  $__hout = GetStdHandle(-11',
    ')'#10'  $__herr = GetStdHandle(-12)'#10'#END'#10'  $__obuf = alloc(4100)'#10'  $__mcache = alloc(12 * MCMASK + 12)'#10'  $__fhi = alloc(8)'#10'  $__flo = alloc(8)'#10'  $__f1e9 = alloc(8)'#10'  fconst($__fhi, 100000)'#10'  fconst($__flo, -100000)'#10'  fconst($__f1e9, 1000000000)'#10'  # Objec',
    't, Module, Class'#10'  o = rb_class_alloc(0, 0, T_CLASS)'#10'  $__cObject = o'#10'  m = rb_class_alloc(0, o, T_CLASS)'#10'  $__cModule = m'#10'  c = rb_class_alloc(0, m, T_CLASS)'#10'  $__cClass = c'#10'  poke(o, c)'#10'  poke(m, c)'#10'  poke(c, c)'#10'  poke(o + 8, rb_intern_c("Object"))',
    #10'  poke(m + 8, rb_intern_c("Module"))'#10'  poke(c + 8, rb_intern_c("Class"))'#10'  rt_pairs_set(o + 24, peek(o + 8), o)'#10'  rt_pairs_set(o + 24, peek(m + 8), m)'#10'  rt_pairs_set(o + 24, peek(c + 8), c)'#10'  $__cBasicObject = rt_class("BasicObject", o)'#10'  $__cKernel',
    ' = rt_defmodule("Kernel")'#10'  $__cComparable = rt_defmodule("Comparable")'#10'  $__cEnumerable = rt_defmodule("Enumerable")'#10'  $__cMath = rt_defmodule("Math")'#10'  $__cProcess = rt_defmodule("Process")'#10'  $__cGC = rt_defmodule("GC")'#10'  $__cObjectSpace = rt_defmo',
    'dule("ObjectSpace")'#10'  $__cSignal = rt_defmodule("Signal")'#10'  $__cNilClass = rt_class("NilClass", o)'#10'  $__cTrueClass = rt_class("TrueClass", o)'#10'  $__cFalseClass = rt_class("FalseClass", o)'#10'  $__cNumeric = rt_class("Numeric", o)'#10'  rb_ary_push(rt_include',
    's($__cNumeric), $__cComparable)'#10'  $__cInteger = rt_class("Integer", $__cNumeric)'#10'  $__cFloat = rt_class("Float", $__cNumeric)'#10'  # reels litteraux (objets statiques du programme)'#10'  i = 0'#10'  while i < statcount'#10'    x = peek(stattab + 4 * i)'#10'    poke(x, ',
    '$__cFloat) if peek(x + 4) == T_FLOAT'#10'    i += 1'#10'  end'#10'  $__cString = rt_class("String", o)'#10'  poke($__cString + 48, T_STRING)'#10'  rb_ary_push(rt_includes($__cString), $__cComparable)'#10'  $__cSymbol = rt_class("Symbol", o)'#10'  rb_ary_push(rt_includes($__cSym',
    'bol), $__cComparable)'#10'  $__cArray = rt_class("Array", o)'#10'  poke($__cArray + 48, T_ARRAY)'#10'  rb_ary_push(rt_includes($__cArray), $__cEnumerable)'#10'  $__cHash = rt_class("Hash", o)'#10'  poke($__cHash + 48, T_HASH)'#10'  rb_ary_push(rt_includes($__cHash), $__cEnu',
    'merable)'#10'  $__cRange = rt_class("Range", o)'#10'  poke($__cRange + 48, T_RANGE)'#10'  rb_ary_push(rt_includes($__cRange), $__cEnumerable)'#10'  $__cProc = rt_class("Proc", o)'#10'  poke($__cProc + 48, 99)'#10'  $__cMethod = rt_class("Method", o)'#10'  $__cRegexp = rt_class(',
    '"Regexp", o)'#10'  $__cMatchData = rt_class("MatchData", o)'#10'  $__cIO = rt_class("IO", o)'#10'  $__cFile = rt_class("File", $__cIO)'#10'  $__cTime = rt_class("Time", o)'#10'  rb_ary_push(rt_includes($__cTime), $__cComparable)'#10'  $__cStruct = rt_class("Struct", o)'#10'  rb',
    '_ary_push(rt_includes($__cStruct), $__cEnumerable)'#10'  $__cRandom = rt_class("Random", o)'#10'  # exceptions'#10'  e = rt_class("Exception", o)'#10'  $__cException = e'#10'  $__cNoMemoryError = rt_class("NoMemoryError", e)'#10'  se = rt_class("ScriptError", e)'#10'  $__cScrip',
    'tError = se'#10'  $__cLoadError = rt_class("LoadError", se)'#10'  $__cNotImplementedError = rt_class("NotImplementedError", se)'#10'  $__cSyntaxError = rt_class("SyntaxError", se)'#10'  $__cSecurityError = rt_class("SecurityError", e)'#10'  $__cSignalException = rt_clas',
    's("SignalException", e)'#10'  $__cInterrupt = rt_class("Interrupt", $__cSignalException)'#10'  $__cSystemExit = rt_class("SystemExit", e)'#10'  $__cSystemStackError = rt_class("SystemStackError", e)'#10'  s = rt_class("StandardError", e)'#10'  $__cStandardError = s'#10'  $_',
    '_cArgumentError = rt_class("ArgumentError", s)'#10'  $__cUncaughtThrowError = rt_class("UncaughtThrowError", $__cArgumentError)'#10'  $__cEncodingError = rt_class("EncodingError", s)'#10'  $__cFiberError = rt_class("FiberError", s)'#10'  $__cIOError = rt_class("IOEr',
    'ror", s)'#10'  $__cEOFError = rt_class("EOFError", $__cIOError)'#10'  $__cIndexError = rt_class("IndexError", s)'#10'  $__cKeyError = rt_class("KeyError", $__cIndexError)'#10'  $__cStopIteration = rt_class("StopIteration", $__cIndexError)'#10'  $__cLocalJumpError = rt_c',
    'lass("LocalJumpError", s)'#10'  $__cNameError = rt_class("NameError", s)'#10'  $__cNoMethodError = rt_class("NoMethodError", $__cNameError)'#10'  $__cRangeError = rt_class("RangeError", s)'#10'  $__cFloatDomainError = rt_class("FloatDomainError", $__cRangeError)'#10'  $',
    '__cRegexpError = rt_class("RegexpError", s)'#10'  $__cRuntimeError = rt_class("RuntimeError", s)'#10'  $__cFrozenError = rt_class("FrozenError", $__cRuntimeError)'#10'  $__cSystemCallError = rt_class("SystemCallError", s)'#10'  $__cThreadError = rt_class("ThreadErro',
    'r", s)'#10'  $__cTypeError = rt_class("TypeError", s)'#10'  $__cZeroDivisionError = rt_class("ZeroDivisionError", s)'#10'  $__cMathDomainError = rb_define_class($__cMath, rb_intern_c("DomainError"), $__cArgumentError)'#10'  $__cErrno = rt_defmodule("Errno")'#10'  $__cEN',
    'OENT = rb_define_class($__cErrno, rb_intern_c("ENOENT"), $__cSystemCallError)'#10'  $__cEACCES = rb_define_class($__cErrno, rb_intern_c("EACCES"), $__cSystemCallError)'#10'  # objet principal et constantes'#10'  $__main = rb_newobj(o, T_OBJECT, 20)'#10'  rt_iobj("ST',
    'DIN", 0)'#10'  $stdin = rb_const_own(o, rb_intern_c("STDIN"))'#10'  rt_iobj("STDOUT", 1)'#10'  $stdout = rb_const_own(o, rb_intern_c("STDOUT"))'#10'  rt_iobj("STDERR", 2)'#10'  $stderr = rb_const_own(o, rb_intern_c("STDERR"))'#10'  $__argv = rt_args'#10'  rb_const_set(o, rb_int',
    'ern_c("ARGV"), $__argv)'#10'  $* = $__argv'#10'  $, = 0'#10'  $/ = rb_str_lit("\n", 1)'#10'  $0 = rb_str_cstr(peek(filetab + 4))'#10'  rb_const_set(o, rb_intern_c("RUBY_VERSION"), rb_str_lit("3.3.0", 5))'#10'  rb_const_set(o, rb_intern_c("RUBY_PLATFORM"), m_k_platform(0, 0,',
    ' 0, 0))'#10'  rb_const_set(o, rb_intern_c("RUBY_ENGINE"), rb_str_lit("rubyc", 5))'#10'  rb_const_set(o, rb_intern_c("RUBY_RELEASE_DATE"), rb_str_lit("2026-01-01", 10))'#10'  rb_const_set(o, rb_intern_c("RUBY_COPYRIGHT"), rb_str_lit("RUBYC - OS2-Zero", 16))'#10'  rb_',
    'const_set(o, rb_intern_c("ENV"), rb_hash_new)'#10'  d = locals(2)'#10'  fconst(d, 3.141592653589793)'#10'  rb_const_set($__cMath, rb_intern_c("PI"), rb_float_new(d))'#10'  fconst(d, 2.718281828459045)'#10'  rb_const_set($__cMath, rb_intern_c("E"), rb_float_new(d))'#10'  fco',
    'nst(d, 1)'#10'  z = locals(2)'#10'  fconst(z, 0)'#10'  fdiv(d, d, z)'#10'  rb_const_set($__cFloat, rb_intern_c("INFINITY"), rb_float_new(d))'#10'  fdiv(d, z, z)'#10'  rb_const_set($__cFloat, rb_intern_c("NAN"), rb_float_new(d))'#10'  fconst(d, 2.220446049250313e-16)'#10'  rb_const_',
    'set($__cFloat, rb_intern_c("EPSILON"), rb_float_new(d))'#10'  poke(d, -1)'#10'  poke(d + 4, 2146435071)'#10'  rb_const_set($__cFloat, rb_intern_c("MAX"), rb_float_new(d))'#10'  poke(d, 0)'#10'  poke(d + 4, 1048576)'#10'  rb_const_set($__cFloat, rb_intern_c("MIN"), rb_float_',
    'new(d))'#10'  rb_const_set($__cFloat, rb_intern_c("DIG"), rb_fix(15))'#10'  rb_const_set($__cInteger, rb_intern_c("MAX"), rb_fix(FIXMAX))'#10'  rb_const_set($__cProcess, rb_intern_c("CLOCK_MONOTONIC"), rb_fix(1))'#10'  rb_const_set($__cProcess, rb_intern_c("CLOCK_RE',
    'ALTIME"), rb_fix(0))'#10'  rb_const_set($__cProcess, rb_intern_c("CLOCK_PROCESS_CPUTIME_ID"), rb_fix(2))'#10,
    '  rt_init372(o) if __lazy(:RDONLY, :WRONLY, :RDWR, :CREAT, :EXCL, :TRUNC, :APPEND, :BINARY, :NULL, :EPIPE, :EEXIST, :EISDIR, :ENOTDIR, :ENOTEMPTY, :EINVAL, :EBADF, :ENV)'#10'  return $__main'#10'end'#10#10'def rt_includes(c)'#10,
    '  poke(c + 36, rb_ary_new) if peek(c + 36) == 0'#10'  return peek(c + 36)'#10'end'#10#10'def rt_iobj(name, fd)'#10'  f = rb_ne',
    'wobj($__cIO, T_OBJECT, 20)'#10'  rb_ivar_set(f, :@fd, rb_fix(fd))'#10'  rb_const_set($__cObject, rb_intern_c(name), f)'#10'  return f'#10'end'#10#10'def rb_init2'#10'  # Object inclut Kernel'#10'  rb_ary_push(rt_includes($__cObject), $__cKernel)'#10'  rb_cache_clear'#10'  return 0'#10'end'#10#10'd',
    'ef rb_finish'#10'  if $__atexit != 0'#10'    a = $__atexit'#10'    $__atexit = 0'#10'    i = peek(a + 8) - 1'#10'    while i >= 0'#10'      rb_yield(rb_ary_entry(a, i), 0, 0)'#10'      i -= 1'#10'    end'#10'  end'#10'  rb_flush'#10'  os_exit(0)'#10'  return 0'#10'end'#10#10'#!m Object at_exit m_at_exit'#10'def',
    ' m_at_exit(slf, argc, argv, blk)'#10'  $__atexit = rb_ary_new if $__atexit == 0'#10'  rb_ary_push($__atexit, blk)'#10'  return blk'#10'end'#10#10'#!m Process clock_gettime m_clock_gettime s'#10'def m_clock_gettime(slf, argc, argv, blk)'#10'  d = locals(2)'#10'  t = locals(2)'#10'  i2f(d,',
    ' os_ticks)'#10'  fconst(t, 1000)'#10'  fdiv(d, d, t)'#10'  return rb_float_new(d)'#10'end'#10#10'#!m Process pid m_pid s'#10'def m_pid(slf, argc, argv, blk)'#10'  return rb_fix(1)'#10'end'#10#10'#!m GC start m_nil s'#10'#!m GC disable m_false s'#10'#!m GC enable m_false s'#10#10,
    #10'# ---------------- demande 372 : fichiers, repertoires, console ----------------'#10'# Ajouts pour gwbasic.rb (corail-Red) : ouverture avec un mode entier'#10'# (File::RDWR | File::CREAT), lecture de n octets, deplacement (seek),'#10,
    '# repertoires (Dir), attributs, renommage, console (tty?), environnement'#10'# (ENV), commandes (system, IO.popen), pack et unpack des reels. Tout est'#10'# produit a la demande : rien ne change pour les autres programmes.'#10#10'#IF OS2'#10,
    '#!x DosCreateDir DOSCALLS DosCreateDir'#10'#!x DosDeleteDir DOSCALLS DosDeleteDir'#10'#!x DosSetCurrentDir DOSCALLS DosSetCurrentDir'#10'#!x DosQueryCurrentDir DOSCALLS DosQueryCurrentDir'#10'#!x DosQueryCurrentDisk DOSCALLS DosQueryCurrentDisk'#10,
    '#!x DosSetDefaultDisk DOSCALLS DosSetDefaultDisk'#10'#!x DosMove DOSCALLS DosMove'#10'#!x DosFindFirst DOSCALLS DosFindFirst'#10'#!x DosFindNext DOSCALLS DosFindNext'#10'#!x DosFindClose DOSCALLS DosFindClose'#10'#!x DosQueryHType DOSCALLS DosQueryHType'#10,
    '#!x DosExecPgm DOSCALLS DosExecPgm'#10'#END'#10'#IF WIN32'#10'#!x CreateDirectoryA KERNEL32 CreateDirectoryA'#10'#!x RemoveDirectoryA KERNEL32 RemoveDirectoryA'#10'#!x SetCurrentDirectoryA KERNEL32 SetCurrentDirectoryA'#10,
    '#!x GetCurrentDirectoryA KERNEL32 GetCurrentDirectoryA'#10'#!x MoveFileA KERNEL32 MoveFileA'#10'#!x FindFirstFileA KERNEL32 FindFirstFileA'#10'#!x FindNextFileA KERNEL32 FindNextFileA'#10'#!x FindClose KERNEL32 FindClose'#10'#!x GetLastError KERNEL32 GetLastError'#10,
    '#!x GetConsoleMode KERNEL32 GetConsoleMode'#10'#!x GetFileSize KERNEL32 GetFileSize'#10'#!x GetEnvironmentStringsA KERNEL32 GetEnvironmentStringsA'#10'#!x CreateProcessA KERNEL32 CreateProcessA'#10'#!x WaitForSingleObject KERNEL32 WaitForSingleObject'#10,
    '#!x GetExitCodeProcess KERNEL32 GetExitCodeProcess'#10'#END'#10#10'# constantes, exceptions et ENV, chacun seulement s''il sert'#10'def rt_init372(o)'#10'  f = $__cFile'#10'  rb_const_set(f, rb_intern_c("RDONLY"), rb_fix(0)) if __lazy(:RDONLY)'#10,
    '  rb_const_set(f, rb_intern_c("WRONLY"), rb_fix(1)) if __lazy(:WRONLY)'#10'  rb_const_set(f, rb_intern_c("RDWR"), rb_fix(2)) if __lazy(:RDWR)'#10'  rb_const_set(f, rb_intern_c("CREAT"), rb_fix(64)) if __lazy(:CREAT)'#10,
    '  rb_const_set(f, rb_intern_c("EXCL"), rb_fix(128)) if __lazy(:EXCL)'#10'  rb_const_set(f, rb_intern_c("TRUNC"), rb_fix(512)) if __lazy(:TRUNC)'#10'  rb_const_set(f, rb_intern_c("APPEND"), rb_fix(1024)) if __lazy(:APPEND)'#10,
    '  rb_const_set(f, rb_intern_c("BINARY"), rb_fix(0)) if __lazy(:BINARY)'#10'#IF LINUX'#10'  rb_const_set(f, rb_intern_c("NULL"), rb_str_lit("/dev/null", 9)) if __lazy(:NULL)'#10'#ELSE'#10'  rb_const_set(f, rb_intern_c("NULL"), rb_str_lit("NUL", 3)) if __lazy(:NULL)'#10,
    '#END'#10'  e = $__cErrno'#10'  s = $__cSystemCallError'#10'  rb_define_class(e, rb_intern_c("EPIPE"), s) if __lazy(:EPIPE)'#10'  rb_define_class(e, rb_intern_c("EEXIST"), s) if __lazy(:EEXIST)'#10'  rb_define_class(e, rb_intern_c("EISDIR"), s) if __lazy(:EISDIR)'#10,
    '  rb_define_class(e, rb_intern_c("ENOTDIR"), s) if __lazy(:ENOTDIR)'#10'  rb_define_class(e, rb_intern_c("ENOTEMPTY"), s) if __lazy(:ENOTEMPTY)'#10'  rb_define_class(e, rb_intern_c("EINVAL"), s) if __lazy(:EINVAL)'#10,
    '  rb_define_class(e, rb_intern_c("EBADF"), s) if __lazy(:EBADF)'#10'  rb_const_set(o, rb_intern_c("ENV"), rt_env_hash) if __lazy(:ENV)'#10'  return 0'#10'end'#10#10'# ouverture : acc 0 lecture, 1 ecriture, 2 les deux ; fl : 64 creation,'#10,
    '# 128 exclusif, 512 remise a zero, 1024 ajout (valeurs de Linux, celles'#10'# des constantes File::CREAT...) ; rend le descripteur ou -1'#10'def os_open(name, acc, fl)'#10'  z = rb_str_cz(name)'#10'#IF LINUX'#10'  fd = syscall(5, z, acc | fl, 420)'#10'  return -1 if fd < 0'#10,
    '#ELSIF OS2'#10'  w = locals(2)'#10'  if os_exists(name) != 0'#10'    return -1 if fl & 192 == 192'#10'    of = 1'#10'    of = 2 if fl & 512 != 0'#10'  else'#10'    return -1 if fl & 64 == 0'#10'    of = 16'#10'  end'#10'  if DosOpen(z, w, w + 4, 0, 0, of, 64 + acc, 0) != 0'#10'    return -1'#10,
    '  end'#10'  fd = peek(w)'#10'#ELSIF WIN32'#10'  a = -2147483648'#10'  a = 1073741824 if acc == 1'#10'  a = -1073741824 if acc == 2'#10'  d = 3'#10'  if fl & 64 != 0'#10'    d = 4'#10'    d = 2 if fl & 512 != 0'#10'    d = 1 if fl & 128 != 0'#10'  elsif fl & 512 != 0'#10'    d = 5'#10'  end'#10,
    '  fd = CreateFileA(z, a, 3, 0, d, 128, 0)'#10'  return -1 if fd == -1'#10'#ELSE'#10'  e = os_exists(name)'#10'  return -1 if e != 0 and fl & 192 == 192'#10'  return -1 if e == 0 and fl & 64 == 0'#10'  r = locals(5)'#10'  if e == 0 or fl & 512 != 0'#10'    pokew(r, 15360)'#10,
    '    pokew(r + 4, 0)'#10'  else'#10'    pokew(r, 15616 + acc)'#10'  end'#10'  pokew(r + 6, z & 65535)'#10'  pokew(r + 12, z >> 16)'#10'  pokew(r + 14, z >> 16)'#10'  intr(33, r)'#10'  return -1 if peekw(r + 16) & 1 != 0'#10'  fd = peekw(r)'#10'#END'#10'  os_seek(fd, 0, 2) if fl & 1024 != 0'#10,
    '  return fd'#10'end'#10#10'# deplacement : rend la nouvelle position ou -1'#10'def os_seek(fd, off, wh)'#10'#IF LINUX'#10'  return syscall(19, fd, off, wh)'#10'#ELSIF OS2'#10'  w = locals(1)'#10'  return -1 if DosSetFilePtr(fd, off, wh, w) != 0'#10'  return peek(w)'#10'#ELSIF WIN32'#10,
    '  return SetFilePointer(fd, off, 0, wh)'#10'#ELSE'#10'  r = locals(5)'#10'  pokew(r, 16896 + wh)'#10'  pokew(r + 2, fd)'#10'  pokew(r + 4, (off >> 16) & 65535)'#10'  pokew(r + 6, off & 65535)'#10'  intr(33, r)'#10'  return -1 if peekw(r + 16) & 1 != 0'#10,
    '  return peekw(r) + (peekw(r + 6) << 16)'#10'#END'#10'end'#10#10'# attributs : -1 si le nom n''existe pas, sinon 16 repertoire, 1 lecture seule'#10'def os_attr(name)'#10'  z = rb_str_cz(name)'#10'#IF LINUX'#10'  return -1 if syscall(33, z, 0, 0) != 0'#10'  a = 0'#10,
    '  fd = syscall(5, z, 65536, 0)'#10'  if fd >= 0'#10'    a = 16'#10'    syscall(6, fd, 0, 0)'#10'  end'#10'  a = a | 1 if syscall(33, z, 2, 0) != 0'#10'  return a'#10'#ELSIF OS2'#10'  b = locals(8)'#10'  return -1 if DosQueryPathInfo(z, 1, b, 24) != 0'#10'  return peek(b + 20) & 255'#10,
    '#ELSIF WIN32'#10'  a = GetFileAttributesA(z)'#10'  return -1 if a == -1'#10'  return a & 255'#10'#ELSE'#10'  r = locals(5)'#10'  pokew(r, 17152)'#10'  pokew(r + 6, z & 65535)'#10'  pokew(r + 12, z >> 16)'#10'  pokew(r + 14, z >> 16)'#10'  intr(33, r)'#10'  return -1 if peekw(r + 16) & 1 != 0'#10,
    '  return peekw(r + 4) & 255'#10'#END'#10'end'#10#10'# MS-DOS : fonction AX avec le nom en DS:DX ; 0 ou le code d''erreur'#10'def rt_dos_dx(ax, z)'#10'  r = locals(5)'#10'  pokew(r, ax)'#10'  pokew(r + 6, z & 65535)'#10'  pokew(r + 12, z >> 16)'#10'  pokew(r + 14, z >> 16)'#10'  intr(33, r)'#10,
    '  return peekw(r) if peekw(r + 16) & 1 != 0'#10'  return 0'#10'end'#10#10'# unite d''un nom "X:..." (1 = A:), 0 sans unite'#10'def rt_drive_of(name)'#10'  return 0 if peek(name + 8) < 2'#10'  p = peek(name + 16)'#10'  return 0 if peekb(p + 1) != 58'#10'  c = peekb(p) | 32'#10,
    '  return 0 if c < 97 or c > 122'#10'  return c - 96'#10'end'#10#10'# repertoires : 0 en cas de reussite, sinon un code d''erreur'#10'def os_mkdir(name)'#10'  z = rb_str_cz(name)'#10'#IF LINUX'#10'  return syscall(39, z, 493, 0)'#10'#ELSIF OS2'#10'  return DosCreateDir(z, 0)'#10'#ELSIF WIN32'#10,
    '  return 1 if CreateDirectoryA(z, 0) == 0'#10'  return 0'#10'#ELSE'#10'  return rt_dos_dx(14592, z)'#10'#END'#10'end'#10#10'def os_rmdir(name)'#10'  z = rb_str_cz(name)'#10'#IF LINUX'#10'  return syscall(40, z, 0, 0)'#10'#ELSIF OS2'#10'  return DosDeleteDir(z)'#10'#ELSIF WIN32'#10,
    '  return 1 if RemoveDirectoryA(z) == 0'#10'  return 0'#10'#ELSE'#10'  return rt_dos_dx(14848, z)'#10'#END'#10'end'#10#10'def os_chdir(name)'#10'  z = rb_str_cz(name)'#10'#IF LINUX'#10'  return syscall(12, z, 0, 0)'#10'#ELSIF OS2'#10'  d = rt_drive_of(name)'#10'  if d > 0'#10,
    '    e = DosSetDefaultDisk(d)'#10'    return e if e != 0'#10'    return 0 if peek(name + 8) == 2'#10'  end'#10'  return DosSetCurrentDir(z)'#10'#ELSIF WIN32'#10'  return 1 if SetCurrentDirectoryA(z) == 0'#10'  return 0'#10'#ELSE'#10'  d = rt_drive_of(name)'#10'  if d > 0'#10'    r = locals(5)'#10,
    '    pokew(r, 3584)'#10'    pokew(r + 6, d - 1)'#10'    intr(33, r)'#10'    pokew(r, 6400)'#10'    intr(33, r)'#10'    return 15 if peekw(r) & 255 != d - 1'#10'    return 0 if peek(name + 8) == 2'#10'  end'#10'  return rt_dos_dx(15104, z)'#10'#END'#10'end'#10#10'def os_rename(a, b)'#10,
    '  za = rb_str_cz(a)'#10'  zb = rb_str_cz(b)'#10'#IF LINUX'#10'  return syscall(38, za, zb, 0)'#10'#ELSIF OS2'#10'  return DosMove(za, zb)'#10'#ELSIF WIN32'#10'  return 1 if MoveFileA(za, zb) == 0'#10'  return 0'#10'#ELSE'#10'  r = locals(5)'#10'  pokew(r, 22016)'#10'  pokew(r + 6, za & 65535)'#10,
    '  pokew(r + 10, zb & 65535)'#10'  pokew(r + 12, za >> 16)'#10'  pokew(r + 14, zb >> 16)'#10'  intr(33, r)'#10'  return peekw(r) if peekw(r + 16) & 1 != 0'#10'  return 0'#10'#END'#10'end'#10#10'# barres obliques comme Ruby sous Windows (C:/REP)'#10'def rt_slashes(s)'#10'  p = peek(s + 16)'#10,
    '  i = 0'#10'  while i < peek(s + 8)'#10'    pokeb(p + i, 47) if peekb(p + i) == 92'#10'    i += 1'#10'  end'#10'  return s'#10'end'#10#10'# repertoire courant (chaine) ou 0'#10'def os_getcwd'#10'  b = alloc(300)'#10'#IF LINUX'#10'  return 0 if syscall(183, b, 300, 0) < 0'#10'  return rb_str_cstr(b)'#10,
    '#ELSIF OS2'#10'  d = locals(1)'#10'  m = locals(1)'#10'  n = locals(1)'#10'  DosQueryCurrentDisk(d, m)'#10'  pokeb(b, 64 + peek(d))'#10'  pokeb(b + 1, 58)'#10'  pokeb(b + 2, 92)'#10'  poke(n, 290)'#10'  return 0 if DosQueryCurrentDir(0, b + 3, n) != 0'#10,
    '  return rt_slashes(rb_str_cstr(b))'#10'#ELSIF WIN32'#10'  return 0 if GetCurrentDirectoryA(300, b) == 0'#10'  return rt_slashes(rb_str_cstr(b))'#10'#ELSE'#10'  r = locals(5)'#10'  pokew(r, 6400)'#10'  intr(33, r)'#10'  pokeb(b, 65 + (peekw(r) & 255))'#10'  pokeb(b + 1, 58)'#10,
    '  pokeb(b + 2, 92)'#10'  pokew(r, 18176)'#10'  pokew(r + 6, 0)'#10'  pokew(r + 8, (b + 3) & 65535)'#10'  pokew(r + 12, (b + 3) >> 16)'#10'  intr(33, r)'#10'  return rt_slashes(rb_str_cstr(b))'#10'#END'#10'end'#10#10'# un nom de la liste d''un repertoire, sans . ni ..'#10,
    'def rt_list_add(r, p, n)'#10'  return 0 if n == 1 and peekb(p) == 46'#10'  return 0 if n == 2 and peekb(p) == 46 and peekb(p + 1) == 46'#10'  rb_ary_push(r, rb_str_lit(p, n))'#10'  return 0'#10'end'#10#10'# motif de recherche "rep\*"'#10'def rt_dirpat(name)'#10,
    '  s = rb_str_lit("", 0)'#10'  rb_str_cat_str(s, name)'#10'  n = peek(s + 8)'#10'  if n > 0'#10'    c = peekb(peek(s + 16) + n - 1)'#10'    rb_str_catc(s, 92) if c != 47 and c != 92 and c != 58'#10'  end'#10'  rb_str_catc(s, 42)'#10'  return s'#10'end'#10#10,
    '# noms d''un repertoire : tableau de chaines, ou 0 s''il n''existe pas'#10'def os_list(name)'#10'  r = rb_ary_new'#10'#IF LINUX'#10'  z = rb_str_cz(name)'#10'  fd = syscall(5, z, 65536, 0)'#10'  return 0 if fd < 0'#10'  b = alloc(4096)'#10'  while 1'#10'    n = syscall(141, fd, b, 4096)'#10,
    '    break if n <= 0'#10'    i = 0'#10'    while i < n'#10'      p = b + i + 10'#10'      rt_list_add(r, p, rt_zlen(p))'#10'      i += peekw(b + i + 8)'#10'    end'#10'  end'#10'  syscall(6, fd, 0, 0)'#10'#ELSIF OS2'#10'  z = rb_str_cz(rt_dirpat(name))'#10'  b = alloc(320)'#10'  h = locals(1)'#10,
    '  c = locals(1)'#10'  poke(h, -1)'#10'  poke(c, 1)'#10'  e = DosFindFirst(z, h, 55, b, 320, c, 1)'#10'  return r if e == 18'#10'  return 0 if e != 0'#10'  while 1'#10'    rt_list_add(r, b + 29, peekb(b + 28))'#10'    poke(c, 1)'#10'    break if DosFindNext(peek(h), b, 320, c) != 0'#10,
    '  end'#10'  DosFindClose(peek(h))'#10'#ELSIF WIN32'#10'  z = rb_str_cz(rt_dirpat(name))'#10'  b = alloc(320)'#10'  h = FindFirstFileA(z, b)'#10'  if h == -1'#10'    e = GetLastError()'#10'    return r if e == 2 or e == 18'#10'    return 0'#10'  end'#10'  while 1'#10'    p = b + 44'#10,
    '    rt_list_add(r, p, rt_zlen(p))'#10'    break if FindNextFileA(h, b) == 0'#10'  end'#10'  FindClose(h)'#10'#ELSE'#10'  z = rb_str_cz(rt_dirpat(name))'#10'  b = alloc(128)'#10'  q = locals(5)'#10'  pokew(q, 6656)'#10'  pokew(q + 6, b & 65535)'#10'  pokew(q + 12, b >> 16)'#10,
    '  pokew(q + 14, b >> 16)'#10'  intr(33, q)'#10'  pokew(q, 19968)'#10'  pokew(q + 4, 22)'#10'  pokew(q + 6, z & 65535)'#10'  pokew(q + 12, z >> 16)'#10'  pokew(q + 14, z >> 16)'#10'  intr(33, q)'#10'  if peekw(q + 16) & 1 != 0'#10'    return r if peekw(q) == 2 or peekw(q) == 18'#10,
    '    return 0'#10'  end'#10'  while 1'#10'    p = b + 30'#10'    rt_list_add(r, p, rt_zlen(p))'#10'    pokew(q, 20224)'#10'    intr(33, q)'#10'    break if peekw(q + 16) & 1 != 0'#10'  end'#10'#END'#10'  return r'#10'end'#10#10'# console ou peripherique (tty?)'#10'def os_isatty(fd)'#10'#IF LINUX'#10,
    '  b = alloc(64)'#10'  return 1 if syscall(54, fd, 21505, b) == 0'#10'  return 0'#10'#ELSIF OS2'#10'  t = locals(1)'#10'  a = locals(1)'#10'  return 0 if DosQueryHType(fd, t, a) != 0'#10'  return 1 if peek(t) & 255 == 1'#10'  return 0'#10'#ELSIF WIN32'#10'  h = fd'#10'  h = $__hin if fd == 0'#10,
    '  h = $__hout if fd == 1'#10'  h = $__herr if fd == 2'#10'  # console : GetConsoleMode reussit et GetFileSize echoue (GetFileType'#10'  # n''existe pas dans le KERNEL32 d''OS2-Zero)'#10'  m = locals(1)'#10'  return 0 if GetConsoleMode(h, m) == 0'#10,
    '  return 1 if GetFileSize(h, 0) == -1'#10'  return 0'#10'#ELSE'#10'  r = locals(5)'#10'  pokew(r, 17408)'#10'  pokew(r + 2, fd)'#10'  intr(33, r)'#10'  return 0 if peekw(r + 16) & 1 != 0'#10'  return 1 if peekw(r + 6) & 128 != 0'#10'  return 0'#10'#END'#10'end'#10#10,
    '# commande : interpreteur prog et sa ligne ; rend le code de sortie, ou'#10'# -1 si le programme n''a pas pu etre lance (MS-DOS : non pris en charge)'#10'def os_system(prog, line)'#10'  rb_flush'#10'#IF LINUX'#10'  zp = rb_str_cz(prog)'#10'  av = alloc(16)'#10'  poke(av, zp)'#10,
    '  poke(av + 4, "-c")'#10'  poke(av + 8, rb_str_cz(line))'#10'  p = startup(0)'#10'  env = p + 4 * (peek(p) + 2)'#10'  pid = syscall(2, 0, 0, 0)'#10'  if pid == 0'#10'    syscall(11, zp, av, env)'#10'    syscall(1, 127, 0, 0)'#10'  end'#10'  return -1 if pid < 0'#10'  st = alloc(8)'#10,
    '  syscall(7, pid, st, 0)'#10'  return (peek(st) >> 8) & 255'#10'#ELSIF OS2'#10'  zp = rb_str_cz(prog)'#10'  n1 = peek(prog + 8)'#10'  n2 = peek(line + 8)'#10'  a = alloc(n1 + n2 + 4)'#10'  memmove(a, peek(prog + 16), n1)'#10'  memmove(a + n1 + 1, peek(line + 16), n2)'#10,
    '  ob = alloc(64)'#10'  rc = alloc(8)'#10'  return -1 if DosExecPgm(ob, 64, 0, a, 0, rc, zp) != 0'#10'  return peek(rc + 4)'#10'#ELSIF WIN32'#10'  s = rb_str_lit("", 0)'#10'  rb_str_cat_str(s, prog)'#10'  rb_str_catc(s, 32)'#10'  rb_str_cat_str(s, line)'#10'  z = rb_str_cz(s)'#10,
    '  si = alloc(68)'#10'  poke(si, 68)'#10'  pi = alloc(16)'#10'  return -1 if CreateProcessA(0, z, 0, 0, 1, 0, 0, 0, si, pi) == 0'#10'  WaitForSingleObject(peek(pi), -1)'#10'  c = alloc(4)'#10'  GetExitCodeProcess(peek(pi), c)'#10'  CloseHandle(peek(pi))'#10,
    '  CloseHandle(peek(pi + 4))'#10'  return peek(c)'#10'#ELSE'#10'  return -1'#10'#END'#10'end'#10#10'# environnement : Hash des variables (ENV)'#10'def rt_env_add(h, p)'#10'  n = rt_zlen(p)'#10'  i = 0'#10'  while i < n and peekb(p + i) != 61'#10'    i += 1'#10'  end'#10'  return 0 if i >= n or i == 0'#10,
    '  rb_hash_aset(h, rb_str_lit(p, i), rb_str_lit(p + i + 1, n - i - 1))'#10'  return 0'#10'end'#10#10'def rt_env_hash'#10'  h = rb_hash_new'#10'#IF LINUX'#10'  p = startup(0)'#10'  q = p + 4 * (peek(p) + 2)'#10'  while peek(q) != 0'#10'    rt_env_add(h, peek(q))'#10'    q += 4'#10'  end'#10,
    '#ELSIF OS2'#10'  p = startup(1)'#10'  while p != 0 and peekb(p) != 0'#10'    rt_env_add(h, p)'#10'    p += rt_zlen(p) + 1'#10'  end'#10'#ELSIF WIN32'#10'  p = GetEnvironmentStringsA()'#10'  while p != 0 and peekb(p) != 0'#10'    rt_env_add(h, p)'#10'    p += rt_zlen(p) + 1'#10'  end'#10'#ELSE'#10,
    '  psp = startup(0)'#10'  p = peekw(psp + 44) << 16'#10'  while peekb(p) != 0'#10'    rt_env_add(h, p)'#10'    p += rt_zlen(p) + 1'#10'  end'#10'#END'#10'  return h'#10'end'#10#10'#!m File __sysopen m_file_sysopen s'#10'def m_file_sysopen(slf, argc, argv, blk)'#10,
    '  name = rt_str_check(peek(argv))'#10'  fd = os_open(name, peek(argv + 4) >> 1, peek(argv + 8) >> 1)'#10'  return 0 if fd == -1'#10'  f = rb_newobj($__cFile, T_OBJECT, 20)'#10'  rb_ivar_set(f, :@path, name)'#10'  rb_ivar_set(f, :@fd, rb_fix(fd))'#10,
    '  rb_ivar_set(f, :@sys, QTRUE)'#10'  return f'#10'end'#10#10'#!m File __attr m_file_attr s'#10'def m_file_attr(slf, argc, argv, blk)'#10'  return rb_fix(os_attr(rt_str_check(peek(argv))))'#10'end'#10#10'#!m File file? m_file_isfile s'#10'def m_file_isfile(slf, argc, argv, blk)'#10,
    '  a = os_attr(rt_str_check(peek(argv)))'#10'  return QFALSE if a < 0'#10'  return rb_bool(a & 16 == 0)'#10'end'#10#10'#!m File __rename m_file_rename s'#10'def m_file_rename(slf, argc, argv, blk)'#10,
    '  return rb_fix(os_rename(rt_str_check(peek(argv)), rt_str_check(peek(argv + 4))))'#10'end'#10#10'#!m File __mkdir m_file_mkdir s'#10'def m_file_mkdir(slf, argc, argv, blk)'#10'  return rb_fix(os_mkdir(rt_str_check(peek(argv))))'#10'end'#10#10'#!m File __rmdir m_file_rmdir s'#10,
    'def m_file_rmdir(slf, argc, argv, blk)'#10'  return rb_fix(os_rmdir(rt_str_check(peek(argv))))'#10'end'#10#10'#!m File __chdir m_file_chdir s'#10'def m_file_chdir(slf, argc, argv, blk)'#10'  return rb_fix(os_chdir(rt_str_check(peek(argv))))'#10'end'#10#10,
    '#!m File __getcwd m_file_getcwd s'#10'def m_file_getcwd(slf, argc, argv, blk)'#10'  return os_getcwd'#10'end'#10#10'#!m File __list m_file_list s'#10'def m_file_list(slf, argc, argv, blk)'#10'  return os_list(rt_str_check(peek(argv)))'#10'end'#10#10'#!m File __system m_file_system s'#10,
    'def m_file_system(slf, argc, argv, blk)'#10'  return rb_fix(os_system(rt_str_check(peek(argv)), rt_str_check(peek(argv + 4))))'#10'end'#10#10'#!m IO tty? m_io_isatty'#10'#!m IO isatty m_io_isatty'#10'def m_io_isatty(slf, argc, argv, blk)'#10'  fd = rt_io_fd(slf)'#10,
    '  return QFALSE if fd < 0 or rb_ivar_get(slf, :@buf) != 0'#10'  return rb_bool(os_isatty(fd))'#10'end'#10#10'# anciennes methodes sous un autre nom (prelude : IO#read, gets, eof?)'#10'#!m IO __read_all m_io_read'#10'#!m IO __gets_raw m_io_gets'#10'#!m IO __eof_raw m_io_eof'#10#10,
    '# fichier lu en memoire sans descripteur (File.open "r" etendu)'#10'#!m IO __memfile m_io_memfile'#10'def m_io_memfile(slf, argc, argv, blk)'#10'  rb_ivar_set(slf, :@fd, rb_fix(-2))'#10'  return slf'#10'end'#10#10,
    '# IO#__readn(n) : n octets au plus, nil a la fin ; entree standard,'#10'# fichier lu en memoire (@buf) ou descripteur (File.__sysopen)'#10'#!m IO __readn m_io_readn'#10'def m_io_readn(slf, argc, argv, blk)'#10'  n = peek(argv) >> 1'#10'  n = 0 if n < 0'#10,
    '  fd = rt_io_fd(slf)'#10'  if fd == 0'#10'    s = rb_str_lit("", 0)'#10'    while peek(s + 8) < n'#10'      if $__ipos >= $__ilen'#10'        break if $__ieof != 0'#10'        break if rt_fill_in == 0'#10'      end'#10'      k = $__ilen - $__ipos'#10,
    '      k = n - peek(s + 8) if k > n - peek(s + 8)'#10'      rb_str_cat(s, $__ibuf + $__ipos, k)'#10'      $__ipos += k'#10'    end'#10'    return 0 if peek(s + 8) == 0 and n > 0'#10'    return s'#10'  end'#10'  b = rb_ivar_get(slf, :@buf)'#10'  if b != 0'#10,
    '    pos = rb_ivar_get(slf, :@pos) >> 1'#10'    k = peek(b + 8) - pos'#10'    return 0 if k <= 0 and n > 0'#10'    k = 0 if k < 0'#10'    k = n if k > n'#10'    rb_ivar_set(slf, :@pos, rb_fix(pos + k))'#10'    return rt_str_sub(b, pos, k)'#10'  end'#10,
    '  rb_raise($__cIOError, "closed stream") if fd < 0'#10'  s = rb_str_alloc($__cString, n + 1)'#10'  k = 0'#10'  k = os_read(fd, peek(s + 16), n) if n > 0'#10'  return 0 if k <= 0 and n > 0'#10'  poke(s + 8, k)'#10'  return s'#10'end'#10#10,
    '# IO#__readpart(n) : ce qui est deja arrive (entree standard), au plus n'#10'#!m IO __readpart m_io_readpart'#10'def m_io_readpart(slf, argc, argv, blk)'#10'  n = peek(argv) >> 1'#10'  fd = rt_io_fd(slf)'#10'  return m_io_readn(slf, argc, argv, blk) if fd != 0'#10,
    '  if $__ipos >= $__ilen'#10'    return 0 if $__ieof != 0'#10'    return 0 if rt_fill_in == 0'#10'  end'#10'  k = $__ilen - $__ipos'#10'  k = n if k > n'#10'  s = rb_str_lit($__ibuf + $__ipos, k)'#10'  $__ipos += k'#10'  return s'#10'end'#10#10,
    '# IO#__seek(deplacement, origine) : nouvelle position ou -1'#10'#!m IO __seek m_io_seek'#10'def m_io_seek(slf, argc, argv, blk)'#10'  off = peek(argv) >> 1'#10'  wh = peek(argv + 4) >> 1'#10'  b = rb_ivar_get(slf, :@buf)'#10'  if b != 0'#10'    np = off'#10,
    '    np = (rb_ivar_get(slf, :@pos) >> 1) + off if wh == 1'#10'    np = peek(b + 8) + off if wh == 2'#10'    return rb_fix(-1) if np < 0'#10'    rb_ivar_set(slf, :@pos, rb_fix(np))'#10'    return rb_fix(np)'#10'  end'#10'  fd = rt_io_fd(slf)'#10'  return rb_fix(-1) if fd < 3'#10,
    '  return rb_fix(os_seek(fd, off, wh))'#10'end'#10#10'# IO#__size : taille du fichier'#10'#!m IO __size m_io_size'#10'def m_io_size(slf, argc, argv, blk)'#10'  b = rb_ivar_get(slf, :@buf)'#10'  return rb_fix(peek(b + 8)) if b != 0'#10'  fd = rt_io_fd(slf)'#10,
    '  return rb_fix(0) if fd < 3'#10'  p = os_seek(fd, 0, 1)'#10'  n = os_seek(fd, 0, 2)'#10'  os_seek(fd, p, 0)'#10'  return rb_fix(n)'#10'end'#10#10'# reel -> octets IEEE petit-boutistes (4 simple precision, 8 double)'#10'#!m Object __fpack m_k_fpack'#10,
    'def m_k_fpack(slf, argc, argv, blk)'#10'  d = locals(2)'#10'  poke(d, 0)'#10'  poke(d + 4, 0)'#10'  rt_num_d(peek(argv), d)'#10'  if peek(argv + 4) >> 1 == 4'#10'    w = locals(1)'#10'    f2s(w, d)'#10'    return rb_str_lit(w, 4)'#10'  end'#10'  return rb_str_lit(d, 8)'#10'end'#10#10,
    '# String#__funpack(position, 4 ou 8) : octets IEEE petit-boutistes -> reel'#10'#!m String __funpack m_str_funpack'#10'def m_str_funpack(slf, argc, argv, blk)'#10'  o = peek(argv) >> 1'#10'  k = peek(argv + 4) >> 1'#10'  d = locals(2)'#10'  b = locals(2)'#10'  poke(b, 0)'#10,
    '  poke(b + 4, 0)'#10'  memmove(b, peek(slf + 16) + o, k) if o >= 0 and o + k <= peek(slf + 8)'#10'  if k == 4'#10'    s2f(d, b)'#10'  else'#10'    fmov(d, b)'#10'  end'#10'  return rb_float_new(d)'#10'end'#10#10,
    '# ---------------- expressions regulieres : (?<=...) et (?<!...) ----------------'#10'# noeud 12 (sous-motif, neg) ; instructions 19 LOOKB (neg + 2 * (largeur +'#10'# 1)) fin et 20 ATEND (la position doit etre $__relb). Produit seulement'#10,
    '# si un litteral du programme contient "(?<=" ou "(?<!".'#10'def re_parse_lookb'#10'  e = re_peek'#10'  $__repos += 1'#10'  n = re_parse_alt'#10'  re_err("end pattern with unmatched parenthesis") if re_peek != 41'#10'  $__repos += 1'#10'  neg = 0'#10'  neg = 1 if e == 33'#10,
    '  return re_node(12, n, neg, 0, 0)'#10'end'#10#10'# largeur fixe d''un noeud, ou -1'#10'def re_width(n)'#10'  k = peek(n)'#10'  return 1 if k == 1 or k == 2 or k == 3'#10'  if k == 4'#10'    a = re_width(peek(n + 4))'#10'    b = re_width(peek(n + 8))'#10'    return -1 if a < 0 or b < 0'#10,
    '    return a + b'#10'  end'#10'  if k == 5'#10'    a = re_width(peek(n + 4))'#10'    return -1 if a < 0 or a != re_width(peek(n + 8))'#10'    return a'#10'  end'#10'  return re_width(peek(n + 8)) if k == 6'#10'  if k == 7'#10'    a = re_width(peek(n + 4))'#10,
    '    return -1 if a < 0 or peek(n + 8) != peek(n + 12)'#10'    return a * peek(n + 8)'#10'  end'#10'  return -1 if k == 10'#10'  return 0'#10'end'#10#10'def re_gen_lookb(n)'#10'  return 0 if peek(n) != 12'#10'  w = re_width(peek(n + 4))'#10'  s = re_emit(19, 0, 0)'#10'  re_gen(peek(n + 4))'#10,
    '  re_emit(20, 0, 0)'#10'  re_emit(7, 0, 0)'#10'  re_patch(s, peek(n + 8) + 2 * (w + 1), $__recnt)'#10'  return 0'#10'end'#10#10'# rend le nouveau pc, ou -1 (echec)'#10'def re_run_lookb(prog, pc, p, n, sp, caps, ncap)'#10'  q = prog + 12 * pc'#10'  op = peek(q)'#10'  if op == 20'#10,
    '    return pc + 1 if sp == $__relb'#10'    return -1'#10'  end'#10'  return -1 if op != 19'#10'  x = peek(q + 4)'#10'  w = (x >> 1) - 1'#10'  c2 = alloc(8 * ncap + 8)'#10'  found = 0'#10'  sv = $__relb'#10'  $__relb = sp'#10'  j = sp'#10'  j = sp - w if w >= 0'#10'  while j >= 0 and found == 0'#10,
    '    memmove(c2, caps, 8 * ncap)'#10'    found = 1 if re_run(prog, pc + 1, p, n, j, c2, ncap) >= 0'#10'    j -= 1'#10'    j = -1 if w >= 0'#10'  end'#10'  $__relb = sv'#10'  return -1 if found == (x & 1)'#10'  memmove(caps, c2, 8 * ncap) if found != 0'#10'  return peek(q + 8)'#10'end'#10);

  PRELUDE_COUNT = 329;
  PRELUDE_LINES : Array[1..PRELUDE_COUNT] Of String[255] = (
    '# Prelude de RUBYC : partie de la bibliotheque ecrite en Ruby ordinaire.'#10'# Seules les methodes utilisees par le programme sont compilees.'#10#10'class Exception'#10'  def initialize(msg = nil)'#10'    @message = msg'#10'  end'#10'  def self.exception(*args)'#10'    new(*args)',
    #10'  end'#10'  def exception(msg = nil)'#10'    return self if msg.nil?'#10'    e = dup'#10'    e.instance_variable_set(:@message, msg)'#10'    e'#10'  end'#10'  def message'#10'    to_s'#10'  end'#10'  def to_s'#10'    @message.nil? ? self.class.name : @message.to_s'#10'  end'#10'  def detailed_message',
    '(**kw)'#10'    "#{message} (#{self.class.name})"'#10'  end'#10'  def full_message(**kw)'#10'    "#{backtrace ? backtrace[0] : ''''}: #{message} (#{self.class.name})"'#10'  end'#10'  def inspect'#10'    m = to_s'#10'    m.empty? ? self.class.name : "#<#{self.class.name}: #{m}>"'#10'  end'#10,
    '  def backtrace'#10'    l = instance_variable_get(:__line)'#10'    return nil if l.nil?'#10'    [__where(l, instance_variable_get(:__meth))]'#10'  end'#10'  def backtrace_locations'#10'    nil'#10'  end'#10'  def set_backtrace(bt)'#10'    bt'#10'  end'#10'  def cause'#10'    nil'#10'  end'#10'  def ==(oth',
    'er)'#10'    other.class == self.class && other.message == message'#10'  end'#10'end'#10#10'class NameError'#10'  def name'#10'    @name'#10'  end'#10'  def receiver'#10'    @receiver'#10'  end'#10'end'#10#10'class KeyError'#10'  def key'#10'    @key'#10'  end'#10'  def receiver'#10'    @receiver'#10'  end'#10'end'#10#10'class StopIter',
    'ation'#10'  def result'#10'    @result'#10'  end'#10'end'#10#10'class UncaughtThrowError'#10'  def tag'#10'    @tag'#10'  end'#10'  def value'#10'    @value'#10'  end'#10'end'#10#10'class SystemExit'#10'  def initialize(*args)'#10'    @status = 0'#10'    @message = "exit"'#10'    args.each do |a|'#10'      if a == true'#10'     ',
    '   @status = 0'#10'      elsif a == false'#10'        @status = 1'#10'      elsif a.is_a?(Integer)'#10'        @status = a'#10'      else'#10'        @message = a'#10'      end'#10'    end'#10'  end'#10'  def status'#10'    @status'#10'  end'#10'  def success?'#10'    @status == 0'#10'  end'#10'end'#10#10'class Object'#10,
    '  def raise(*args)'#10'    if args.empty?'#10'      e = $!'#10'      e = RuntimeError.new("unhandled exception") if e.nil?'#10'    elsif args[0].is_a?(String)'#10'      e = RuntimeError.new(args[0])'#10'    elsif args[0].is_a?(Class)'#10'      e = args.size > 1 ? args[0].except',
    'ion(args[1]) : args[0].exception'#10'    else'#10'      e = args.size > 1 ? args[0].exception(args[1]) : args[0]'#10'    end'#10'    unless e.is_a?(Exception)'#10'      e = TypeError.new("exception class/object expected")'#10'    end'#10'    __raise(e)'#10'  end'#10'  def fail(*args)'#10' ',
    '   raise(*args)'#10'  end'#10'  def loop'#10'    return to_enum(:loop) unless block_given?'#10'    begin'#10'      while true'#10'        yield'#10'      end'#10'    rescue StopIteration => e'#10'      e.result'#10'    end'#10'  end'#10'  def catch(tag = Object.new)'#10'    begin'#10'      yield tag'#10'    r',
    'escue UncaughtThrowError => e'#10'      raise e unless e.tag.equal?(tag) || e.tag == tag'#10'      e.value'#10'    end'#10'  end'#10'  def throw(tag, value = nil)'#10'    e = UncaughtThrowError.new("uncaught throw #{tag.inspect}")'#10'    e.instance_variable_set(:@tag, tag)'#10'   ',
    ' e.instance_variable_set(:@value, value)'#10'    __raise(e)'#10'  end'#10'  def format(fmt, *args)'#10'    __format(fmt, args)'#10'  end'#10'  def sprintf(fmt, *args)'#10'    __format(fmt, args)'#10'  end'#10'  def printf(fmt, *args)'#10'    print(__format(fmt, args))'#10'    nil'#10'  end'#10'  def p',
    'utc(c)'#10'    print(c.is_a?(Integer) ? c.chr : c.to_s[0])'#10'    c'#10'  end'#10'  def warn(*msgs, **kw)'#10'    msgs.each { |m| $stderr.puts(m) }'#10'    nil'#10'  end'#10'  def then'#10'    yield self'#10'  end'#10'  def yield_self'#10'    yield self'#10'  end'#10'  def tap'#10'    yield self'#10'    self'#10'  e',
    'nd'#10'  def to_enum(meth = :each, *args)'#10'    Enumerator.new(self, meth, args)'#10'  end'#10'  def enum_for(meth = :each, *args)'#10'    Enumerator.new(self, meth, args)'#10'  end'#10'  def <=>(other)'#10'    self == other ? 0 : nil'#10'  end'#10'  def display'#10'    print to_s'#10'    nil'#10'  ',
    'end'#10'  def caller(*a)'#10'    []'#10'  end'#10'  def methods'#10'    self.class.instance_methods'#10'  end'#10'  def readline'#10'    s = gets'#10'    raise EOFError, "end of file reached" if s.nil?'#10'    s'#10'  end'#10'  def readlines'#10'    r = []'#10'    while (l = gets)'#10'      r << l'#10'    end'#10'   ',
    ' r'#10'  end'#10'  def open(name, mode = "r", &blk)'#10'    File.open(name, mode, &blk)'#10'  end'#10'  def __where(l, m)'#10'    "#{__filename(l)}:#{l & 65535}:in `#{m.nil? ? ''<main>'' : m}''"'#10'  end'#10'  def instance_variables_hash'#10'    h = {}'#10'    instance_variables.each { |v| h',
    '[v] = instance_variable_get(v) }'#10'    h'#10'  end'#10#10'  # format et sprintf'#10'  def __format(fmt, args)'#10'    r = +""'#10'    i = 0'#10'    ai = 0'#10'    n = fmt.size'#10'    while i < n'#10'      c = fmt[i]'#10'      if c != "%"'#10'        j = fmt.index("%", i) || n'#10'        r << fmt[i, ',
    'j - i]'#10'        i = j'#10'        next'#10'      end'#10'      i += 1'#10'      if fmt[i] == "%"'#10'        r << "%"'#10'        i += 1'#10'        next'#10'      end'#10'      flags = +""'#10'      while i < n && " -+0#".include?(fmt[i])'#10'        flags << fmt[i]'#10'        i += 1'#10'      end'#10'  ',
    '    name = nil'#10'      if fmt[i] == "<"'#10'        j = fmt.index(">", i)'#10'        name = fmt[i + 1, j - i - 1].to_sym'#10'        i = j + 1'#10'      elsif fmt[i] == "{"'#10'        j = fmt.index("}", i)'#10'        r << args[0][fmt[i + 1, j - i - 1].to_sym].to_s'#10'        ',
    'i = j + 1'#10'        next'#10'      end'#10'      width = nil'#10'      if fmt[i] == "*"'#10'        width = args[ai].to_i'#10'        ai += 1'#10'        i += 1'#10'        if width < 0'#10'          flags << "-"'#10'          width = -width'#10'        end'#10'      else'#10'        while i < n && ',
    'fmt[i] >= "0" && fmt[i] <= "9"'#10'          width = (width || 0) * 10 + fmt[i].to_i'#10'          i += 1'#10'        end'#10'      end'#10'      prec = nil'#10'      if fmt[i] == "."'#10'        i += 1'#10'        prec = 0'#10'        if fmt[i] == "*"'#10'          prec = args[ai].to_i'#10'  ',
    '        ai += 1'#10'          i += 1'#10'        else'#10'          while i < n && fmt[i] >= "0" && fmt[i] <= "9"'#10'            prec = prec * 10 + fmt[i].to_i'#10'            i += 1'#10'          end'#10'        end'#10'      end'#10'      if fmt[i] == "<" && name.nil?'#10'        j = fm',
    't.index(">", i)'#10'        name = fmt[i + 1, j - i - 1].to_sym'#10'        i = j + 1'#10'      end'#10'      conv = fmt[i]'#10'      i += 1'#10'      if name'#10'        arg = args[0][name]'#10'      else'#10'        raise ArgumentError, "too few arguments" if ai >= args.size'#10'        ',
    'arg = args[ai]'#10'        ai += 1'#10'      end'#10'      sign = ""'#10'      numeric = true'#10'      case conv'#10'      when "d", "i", "u"'#10'        v = arg.is_a?(Float) ? arg.floor : Integer(arg)'#10'        sign = "-" if v < 0'#10'        body = v.abs.to_s'#10'        if prec'#10'     ',
    '     body = body.rjust(prec, "0")'#10'        end'#10'      when "f", "e", "E", "g", "G", "a"'#10'        v = Float(arg)'#10'        code = conv == "f" ? 102 : (conv == "e" || conv == "E" ? 101 : 103)'#10'        body = v.__fmt(code, prec || 6)'#10'        if body[0] == "-"',
    #10'          sign = "-"'#10'          body = body[1, body.size - 1]'#10'        end'#10'        body = body.upcase if conv == "E" || conv == "G"'#10'        if flags.include?("#") && !body.include?(".") && conv != "e"'#10'          body << "."'#10'        end'#10'        numeric ',
    '= false if body == "Inf" || body == "NaN"'#10'      when "x", "X", "o", "b", "B"'#10'        v = Integer(arg)'#10'        sign = "-" if v < 0'#10'        base = conv == "o" ? 8 : (conv == "b" || conv == "B" ? 2 : 16)'#10'        body = v.abs.to_s(base)'#10'        body = bo',
    'dy.upcase if conv == "X"'#10'        body = body.rjust(prec, "0") if prec'#10'        if flags.include?("#")'#10'          pre = conv == "o" ? "0" : "0" + conv'#10'          body = pre + body'#10'        end'#10'      when "s"'#10'        numeric = false'#10'        body = arg.to_s',
    #10'        body = body[0, prec] if prec'#10'      when "p"'#10'        numeric = false'#10'        body = arg.inspect'#10'        body = body[0, prec] if prec'#10'      when "c"'#10'        numeric = false'#10'        body = arg.is_a?(Integer) ? arg.chr : arg.to_s[0]'#10'      else'#10' ',
    '       raise ArgumentError, "malformed format string - %#{conv}"'#10'      end'#10'      if numeric && sign == ""'#10'        if flags.include?("+")'#10'          sign = "+"'#10'        elsif flags.include?(" ")'#10'          sign = " "'#10'        end'#10'      end'#10'      s = sign ',
    '+ body'#10'      if width && s.size < width'#10'        if flags.include?("-")'#10'          s = s.ljust(width)'#10'        elsif flags.include?("0") && numeric'#10'          s = sign + body.rjust(width - sign.size, "0")'#10'        else'#10'          s = s.rjust(width)'#10'       ',
    ' end'#10'      end'#10'      r << s'#10'    end'#10'    r'#10'  end'#10'end'#10#10'module Comparable'#10'  def ==(other)'#10'    return true if equal?(other)'#10'    c = (self <=> other)'#10'    c.nil? ? false : c == 0'#10'  end'#10'  def __cmp_fail(other)'#10'    raise ArgumentError, "comparison of #{self.',
    'class} with #{other.is_a?(Integer) || other.nil? ? other.inspect : other.class} failed"'#10'  end'#10'  def <(other)'#10'    c = (self <=> other)'#10'    __cmp_fail(other) if c.nil?'#10'    c < 0'#10'  end'#10'  def <=(other)'#10'    c = (self <=> other)'#10'    __cmp_fail(other) if c.',
    'nil?'#10'    c <= 0'#10'  end'#10'  def >(other)'#10'    c = (self <=> other)'#10'    __cmp_fail(other) if c.nil?'#10'    c > 0'#10'  end'#10'  def >=(other)'#10'    c = (self <=> other)'#10'    __cmp_fail(other) if c.nil?'#10'    c >= 0'#10'  end'#10'  def between?(a, b)'#10'    self >= a && self <= b'#10'  ',
    'end'#10'  def clamp(a, b = nil)'#10'    if a.is_a?(Range)'#10'      b = a.end'#10'      a = a.begin'#10'    end'#10'    return a if !a.nil? && self < a'#10'    return b if !b.nil? && self > b'#10'    self'#10'  end'#10'end'#10#10'module Enumerable'#10'  def to_a(*args)'#10'    r = []'#10'    each { |*x| r <',
    '< (x.size == 1 ? x[0] : x) }'#10'    r'#10'  end'#10'  def entries'#10'    to_a'#10'  end'#10'  def map(&blk)'#10'    return to_enum(:map) unless blk'#10'    r = []'#10'    each { |*x| r << blk.call(*x) }'#10'    r'#10'  end'#10'  def collect(&blk)'#10'    map(&blk)'#10'  end'#10'  def flat_map(&blk)'#10'    r = ',
    '[]'#10'    each do |*x|'#10'      v = blk.call(*x)'#10'      if v.is_a?(Array)'#10'        r.concat(v)'#10'      else'#10'        r << v'#10'      end'#10'    end'#10'    r'#10'  end'#10'  def collect_concat(&blk)'#10'    flat_map(&blk)'#10'  end'#10'  def select(&blk)'#10'    return to_enum(:select) unless b',
    'lk'#10'    r = []'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      r << v if blk.call(*x)'#10'    end'#10'    r'#10'  end'#10'  def filter(&blk)'#10'    select(&blk)'#10'  end'#10'  def find_all(&blk)'#10'    select(&blk)'#10'  end'#10'  def filter_map(&blk)'#10'    r = []'#10'    each do |*x|'#10,
    '      v = blk.call(*x)'#10'      r << v if v'#10'    end'#10'    r'#10'  end'#10'  def reject(&blk)'#10'    return to_enum(:reject) unless blk'#10'    r = []'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      r << v unless blk.call(*x)'#10'    end'#10'    r'#10'  end'#10'  def find(ifnone',
    ' = nil, &blk)'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      return v if blk.call(*x)'#10'    end'#10'    ifnone ? ifnone.call : nil'#10'  end'#10'  def detect(ifnone = nil, &blk)'#10'    find(ifnone, &blk)'#10'  end'#10'  def find_index(*args, &blk)'#10'    i = 0'#10'    each',
    ' do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      if args.empty?'#10'        return i if blk.call(*x)'#10'      else'#10'        return i if v == args[0]'#10'      end'#10'      i += 1'#10'    end'#10'    nil'#10'  end'#10'  def each_with_index(&blk)'#10'    return to_enum(:each_with_index) ',
    'unless blk'#10'    i = 0'#10'    each do |*x|'#10'      blk.call(x.size == 1 ? x[0] : x, i)'#10'      i += 1'#10'    end'#10'    self'#10'  end'#10'  def each_with_object(memo)'#10'    each do |*x|'#10'      yield(x.size == 1 ? x[0] : x, memo)'#10'    end'#10'    memo'#10'  end'#10'  def inject(*args, &bl',
    'k)'#10'    sym = nil'#10'    if args.size == 2'#10'      acc = args[0]'#10'      sym = args[1]'#10'      started = true'#10'    elsif args.size == 1 && blk.nil?'#10'      sym = args[0]'#10'      started = false'#10'      acc = nil'#10'    elsif args.size == 1'#10'      acc = args[0]'#10'      star',
    'ted = true'#10'    else'#10'      acc = nil'#10'      started = false'#10'    end'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      if !started'#10'        acc = v'#10'        started = true'#10'      elsif sym'#10'        acc = acc.send(sym, v)'#10'      else'#10'        acc = blk.c',
    'all(acc, v)'#10'      end'#10'    end'#10'    acc'#10'  end'#10'  def reduce(*args, &blk)'#10'    inject(*args, &blk)'#10'  end'#10'  def sum(init = 0, &blk)'#10'    acc = init'#10'    comp = 0.0'#10'    fl = false'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      v = blk.call(*x) if blk',
    #10'      if v.is_a?(Float) && (acc.is_a?(Float) || acc.is_a?(Integer))'#10'        unless fl'#10'          acc = acc.to_f'#10'          fl = true'#10'        end'#10'        t = acc + v'#10'        if acc.abs >= v.abs'#10'          comp += (acc - t) + v'#10'        else'#10'          com',
    'p += (v - t) + acc'#10'        end'#10'        acc = t'#10'      elsif fl && v.is_a?(Integer)'#10'        t = acc + v'#10'        comp += (acc - t) + v'#10'        acc = t'#10'      else'#10'        acc = acc + v'#10'      end'#10'    end'#10'    fl ? acc + comp : acc'#10'  end'#10'  def count(*args, ',
    '&blk)'#10'    k = 0'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      if !args.empty?'#10'        k += 1 if v == args[0]'#10'      elsif blk'#10'        k += 1 if blk.call(*x)'#10'      else'#10'        k += 1'#10'      end'#10'    end'#10'    k'#10'  end'#10'  def __count(*args, &blk)'#10' ',
    '   k = 0'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      if !args.empty?'#10'        k += 1 if v == args[0]'#10'      elsif blk'#10'        k += 1 if blk.call(*x)'#10'      else'#10'        k += 1'#10'      end'#10'    end'#10'    k'#10'  end'#10'  def min(n = nil, &blk)'#10'    return',
    ' sort(&blk).first(n) if n'#10'    m = nil'#10'    first = true'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      if first'#10'        m = v'#10'        first = false'#10'      elsif blk ? blk.call(v, m) < 0 : (v <=> m) < 0'#10'        m = v'#10'      end'#10'    end'#10'    m'#10'  e',
    'nd'#10'  def max(n = nil, &blk)'#10'    return sort(&blk).reverse.first(n) if n'#10'    m = nil'#10'    first = true'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      if first'#10'        m = v'#10'        first = false'#10'      elsif blk ? blk.call(v, m) > 0 : (v <=> m)',
    ' > 0'#10'        m = v'#10'      end'#10'    end'#10'    m'#10'  end'#10'  def minmax(&blk)'#10'    [min(&blk), max(&blk)]'#10'  end'#10'  def min_by(n = nil, &blk)'#10'    return sort_by(&blk).first(n) if n'#10'    m = nil'#10'    mk = nil'#10'    first = true'#10'    each do |*x|'#10'      v = x.size == 1 ?',
    ' x[0] : x'#10'      k = blk.call(*x)'#10'      if first || (k <=> mk) < 0'#10'        m = v'#10'        mk = k'#10'        first = false'#10'      end'#10'    end'#10'    m'#10'  end'#10'  def max_by(n = nil, &blk)'#10'    return sort_by(&blk).reverse.first(n) if n'#10'    m = nil'#10'    mk = nil'#10'   ',
    ' first = true'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      k = blk.call(*x)'#10'      if first || (k <=> mk) > 0'#10'        m = v'#10'        mk = k'#10'        first = false'#10'      end'#10'    end'#10'    m'#10'  end'#10'  def minmax_by(&blk)'#10'    [min_by(&blk), max_by(&',
    'blk)]'#10'  end'#10'  def sort(&blk)'#10'    to_a.sort(&blk)'#10'  end'#10'  def sort_by(&blk)'#10'    return to_enum(:sort_by) unless blk'#10'    a = []'#10'    i = 0'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      a << [blk.call(*x), i, v]'#10'      i += 1'#10'    end'#10'    a.sort!',
    ' do |p, q|'#10'      c = (p[0] <=> q[0])'#10'      c == 0 ? p[1] <=> q[1] : c'#10'    end'#10'    a.map { |t| t[2] }'#10'  end'#10'  def group_by'#10'    h = {}'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      k = yield(*x)'#10'      if h.key?(k)'#10'        h[k] << v'#10'      else',
    #10'        h[k] = [v]'#10'      end'#10'    end'#10'    h'#10'  end'#10'  def partition'#10'    a = []'#10'    b = []'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      if yield(*x)'#10'        a << v'#10'      else'#10'        b << v'#10'      end'#10'    end'#10'    [a, b]'#10'  end'#10'  def tally'#10'    h',
    ' = {}'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      h[v] = (h[v] || 0) + 1'#10'    end'#10'    h'#10'  end'#10'  def uniq(&blk)'#10'    h = {}'#10'    r = []'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      k = blk ? blk.call(v) : v'#10'      unless h.key?(k)'#10' ',
    '       h[k] = true'#10'        r << v'#10'      end'#10'    end'#10'    r'#10'  end'#10'  def include?(obj)'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      return true if v == obj'#10'    end'#10'    false'#10'  end'#10'  def member?(obj)'#10'    include?(obj)'#10'  end'#10'  def all?(*pat, &b',
    'lk)'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      if !pat.empty?'#10'        return false unless pat[0] === v'#10'      elsif blk'#10'        return false unless blk.call(*x)'#10'      else'#10'        return false unless v'#10'      end'#10'    end'#10'    true'#10'  end'#10'  d',
    'ef any?(*pat, &blk)'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      if !pat.empty?'#10'        return true if pat[0] === v'#10'      elsif blk'#10'        return true if blk.call(*x)'#10'      else'#10'        return true if v'#10'      end'#10'    end'#10'    false'#10'  end'#10' ',
    ' def none?(*pat, &blk)'#10'    !any?(*pat, &blk)'#10'  end'#10'  def one?(*pat, &blk)'#10'    k = 0'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      if !pat.empty?'#10'        k += 1 if pat[0] === v'#10'      elsif blk'#10'        k += 1 if blk.call(*x)'#10'      else'#10'      ',
    '  k += 1 if v'#10'      end'#10'    end'#10'    k == 1'#10'  end'#10'  def first(n = nil)'#10'    if n.nil?'#10'      each do |*x|'#10'        return x.size == 1 ? x[0] : x'#10'      end'#10'      return nil'#10'    end'#10'    r = []'#10'    return r if n <= 0'#10'    each do |*x|'#10'      r << (x.size == 1',
    ' ? x[0] : x)'#10'      break if r.size >= n'#10'    end'#10'    r'#10'  end'#10'  def take(n)'#10'    first(n)'#10'  end'#10'  def take_while'#10'    r = []'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      break unless yield(*x)'#10'      r << v'#10'    end'#10'    r'#10'  end'#10'  def drop(n)'#10'   ',
    ' r = []'#10'    i = 0'#10'    each do |*x|'#10'      r << (x.size == 1 ? x[0] : x) if i >= n'#10'      i += 1'#10'    end'#10'    r'#10'  end'#10'  def drop_while'#10'    r = []'#10'    dropping = true'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      dropping = false if dropping && ',
    '!yield(*x)'#10'      r << v unless dropping'#10'    end'#10'    r'#10'  end'#10'  def each_slice(n, &blk)'#10'    return to_a.each_slice(n) unless blk'#10'    s = []'#10'    each do |*x|'#10'      s << (x.size == 1 ? x[0] : x)'#10'      if s.size == n'#10'        blk.call(s)'#10'        s = []'#10'   ',
    '   end'#10'    end'#10'    blk.call(s) unless s.empty?'#10'    self'#10'  end'#10'  def each_cons(n, &blk)'#10'    return to_a.each_cons(n) unless blk'#10'    s = []'#10'    each do |*x|'#10'      s << (x.size == 1 ? x[0] : x)'#10'      s.shift if s.size > n'#10'      blk.call(s.dup) if s.size',
    ' == n'#10'    end'#10'    self'#10'  end'#10'  def zip(*others)'#10'    to_a.zip(*others)'#10'  end'#10'  def to_h(&blk)'#10'    h = {}'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      v = blk.call(*x) if blk'#10'      h[v[0]] = v[1]'#10'    end'#10'    h'#10'  end'#10'  def to_set'#10'    Set.new(',
    'to_a)'#10'  end'#10'  def reverse_each(&blk)'#10'    to_a.reverse.each(&blk)'#10'    self'#10'  end'#10'  def cycle(n = nil, &blk)'#10'    return to_enum(:cycle, n) unless blk'#10'    a = to_a'#10'    return nil if a.empty?'#10'    if n'#10'      n.times { a.each(&blk) }'#10'    else'#10'      while t',
    'rue'#10'        a.each(&blk)'#10'      end'#10'    end'#10'    nil'#10'  end'#10'  def chunk_while(&blk)'#10'    r = []'#10'    cur = nil'#10'    prev = nil'#10'    each do |*x|'#10'      v = x.size == 1 ? x[0] : x'#10'      if cur.nil?'#10'        cur = [v]'#10'      elsif blk.call(prev, v)'#10'        cur <',
    '< v'#10'      else'#10'        r << cur'#10'        cur = [v]'#10'      end'#10'      prev = v'#10'    end'#10'    r << cur if cur'#10'    r'#10'  end'#10'  def slice_when(&blk)'#10'    chunk_while { |a, b| !blk.call(a, b) }'#10'  end'#10'  def chunk(&blk)'#10'    r = []'#10'    each do |*x|'#10'      v = x.size ',
    '== 1 ? x[0] : x'#10'      k = blk.call(v)'#10'      if !r.empty? && r[-1][0] == k'#10'        r[-1][1] << v'#10'      else'#10'        r << [k, [v]]'#10'      end'#10'    end'#10'    r'#10'  end'#10'  def each_entry(&blk)'#10'    each(&blk)'#10'  end'#10'  def lazy'#10'    Enumerator::Lazy.new(self)'#10'  end',
    #10'  def sum_of'#10'    sum'#10'  end'#10'end'#10#10'class Enumerator'#10'  include Enumerable'#10'  def initialize(obj = nil, meth = :each, args = [], &blk)'#10'    @obj = obj'#10'    @meth = meth'#10'    @args = args'#10'    @gen = blk'#10'  end'#10'  def each(&blk)'#10'    return self unless blk'#10'    if',
    ' @gen'#10'      @gen.call(Yielder.new(blk))'#10'    else'#10'      @obj.send(@meth, *@args, &blk)'#10'    end'#10'  end'#10'  def with_index(off = 0, &blk)'#10'    return to_enum(:with_index, off) unless blk'#10'    i = off - 1'#10'    each do |*x|'#10'      i += 1'#10'      blk.call(x.size ==',
    ' 1 ? x[0] : x, i)'#10'    end'#10'  end'#10'  def each_with_index(&blk)'#10'    with_index(0, &blk)'#10'  end'#10'  def with_object(memo)'#10'    each { |*x| yield(x.size == 1 ? x[0] : x, memo) }'#10'    memo'#10'  end'#10'  def next'#10'    @buf = to_a if @buf.nil?'#10'    @pos = 0 if @pos.nil?'#10' ',
    '   if @pos >= @buf.size'#10'      e = StopIteration.new("iteration reached an end")'#10'      raise e'#10'    end'#10'    @pos += 1'#10'    @buf[@pos - 1]'#10'  end'#10'  def peek'#10'    @buf = to_a if @buf.nil?'#10'    @pos = 0 if @pos.nil?'#10'    raise StopIteration, "iteration reached',
    ' an end" if @pos >= @buf.size'#10'    @buf[@pos]'#10'  end'#10'  def rewind'#10'    @pos = 0'#10'    self'#10'  end'#10'  def size'#10'    @gen ? nil : to_a.size'#10'  end'#10'  def inspect'#10'    @gen ? "#<Enumerator: #<Enumerator::Generator>:each>" : "#<Enumerator: #{@obj.inspect}:#{@meth}>',
    '"'#10'  end'#10'  def to_s'#10'    inspect'#10'  end'#10#10'  class Yielder'#10'    def initialize(blk)'#10'      @blk = blk'#10'    end'#10'    def <<(x)'#10'      @blk.call(x)'#10'      self'#10'    end'#10'    def yield(*x)'#10'      @blk.call(*x)'#10'    end'#10'    def call(*x)'#10'      @blk.call(*x)'#10'    end'#10'  en',
    'd'#10#10'  class Lazy'#10'    include Enumerable'#10'    def initialize(src, ops = [])'#10'      @src = src'#10'      @ops = ops'#10'    end'#10'    def map(&blk)'#10'      Lazy.new(@src, @ops + [[:map, blk]])'#10'    end'#10'    def collect(&blk)'#10'      map(&blk)'#10'    end'#10'    def select(&blk)',
    #10'      Lazy.new(@src, @ops + [[:select, blk]])'#10'    end'#10'    def filter(&blk)'#10'      select(&blk)'#10'    end'#10'    def reject(&blk)'#10'      Lazy.new(@src, @ops + [[:reject, blk]])'#10'    end'#10'    def take_while(&blk)'#10'      Lazy.new(@src, @ops + [[:take_while, blk]',
    '])'#10'    end'#10'    def drop_while(&blk)'#10'      Lazy.new(@src, @ops + [[:drop_while, blk]])'#10'    end'#10'    def filter_map(&blk)'#10'      Lazy.new(@src, @ops + [[:filter_map, blk]])'#10'    end'#10'    def take(n)'#10'      Lazy.new(@src, @ops + [[:take, n]])'#10'    end'#10'    def',
    ' each(&blk)'#10'      cnt = Array.new(@ops.size, 0)'#10'      dropping = Array.new(@ops.size, true)'#10'      @src.each do |*x|'#10'        v = x.size == 1 ? x[0] : x'#10'        ok = true'#10'        halt = false'#10'        after = false'#10'        i = 0'#10'        while i < @ops.s',
    'ize'#10'          op = @ops[i]'#10'          k = op[0]'#10'          if k == :map'#10'            v = op[1].call(v)'#10'          elsif k == :select'#10'            ok = op[1].call(v)'#10'          elsif k == :reject'#10'            ok = !op[1].call(v)'#10'          elsif k == :filter_',
    'map'#10'            v = op[1].call(v)'#10'            ok = v'#10'          elsif k == :take_while'#10'            unless op[1].call(v)'#10'              ok = false'#10'              halt = true'#10'            end'#10'          elsif k == :drop_while'#10'            if dropping[i] && o',
    'p[1].call(v)'#10'              ok = false'#10'            else'#10'              dropping[i] = false'#10'            end'#10'          elsif k == :take'#10'            if cnt[i] >= op[1]'#10'              ok = false'#10'              halt = true'#10'            else'#10'              cnt[i',
    '] += 1'#10'              after = true if cnt[i] >= op[1]'#10'            end'#10'          end'#10'          break unless ok'#10'          i += 1'#10'        end'#10'        break if halt'#10'        blk.call(v) if ok'#10'        break if after'#10'      end'#10'      self'#10'    end'#10'    def firs',
    't(n = nil)'#10'      if n.nil?'#10'        each { |v| return v }'#10'        return nil'#10'      end'#10'      r = []'#10'      return r if n <= 0'#10'      each do |v|'#10'        r << v'#10'        break if r.size >= n'#10'      end'#10'      r'#10'    end'#10'    def force'#10'      to_a'#10'    end'#10'    d',
    'ef to_a'#10'      r = []'#10'      each { |v| r << v }'#10'      r'#10'    end'#10'    def eager'#10'      to_a'#10'    end'#10'    def lazy'#10'      self'#10'    end'#10'  end'#10'end'#10#10'class Integer'#10'  def times'#10'    return to_enum(:times) unless block_given?'#10'    i = 0'#10'    while i < self'#10'      yie',
    'ld i'#10'      i += 1'#10'    end'#10'    self'#10'  end'#10'  def upto(lim)'#10'    return to_enum(:upto, lim) unless block_given?'#10'    i = self'#10'    while i <= lim'#10'      yield i'#10'      i += 1'#10'    end'#10'    self'#10'  end'#10'  def downto(lim)'#10'    return to_enum(:downto, lim) unless bl',
    'ock_given?'#10'    i = self'#10'    while i >= lim'#10'      yield i'#10'      i -= 1'#10'    end'#10'    self'#10'  end'#10'  def succ'#10'    self + 1'#10'  end'#10'  def next'#10'    self + 1'#10'  end'#10'  def pred'#10'    self - 1'#10'  end'#10'  def even?'#10'    self % 2 == 0'#10'  end'#10'  def odd?'#10'    self % 2 == 1'#10'  ',
    'end'#10'  def zero?'#10'    self == 0'#10'  end'#10'  def nonzero?'#10'    self == 0 ? nil : self'#10'  end'#10'  def positive?'#10'    self > 0'#10'  end'#10'  def negative?'#10'    self < 0'#10'  end'#10'  def abs'#10'    self < 0 ? -self : self'#10'  end'#10'  def magnitude'#10'    abs'#10'  end'#10'  def integer?'#10'    tru',
    'e'#10'  end'#10'  def finite?'#10'    true'#10'  end'#10'  def infinite?'#10'    nil'#10'  end'#10'  def ord'#10'    self'#10'  end'#10'  def **(e)'#10'    if e.is_a?(Integer)'#10'      return 1.0 / (self ** -e) if e < 0'#10'      r = 1'#10'      b = self'#10'      while e > 0'#10'        r *= b if e.odd?'#10'        e >',
    '>= 1'#10'        b *= b if e > 0'#10'      end'#10'      r'#10'    else'#10'      to_f ** e'#10'    end'#10'  end'#10'  def pow(e, m = nil)'#10'    return self ** e if m.nil?'#10'    r = 1'#10'    b = self % m'#10'    while e > 0'#10'      r = r * b % m if e.odd?'#10'      e >>= 1'#10'      b = b * b % m'#10'    ',
    'end'#10'    r'#10'  end'#10'  def gcd(o)'#10'    a = abs'#10'    b = o.abs'#10'    while b != 0'#10'      a, b = b, a % b'#10'    end'#10'    a'#10'  end'#10'  def lcm(o)'#10'    return 0 if self == 0 || o == 0'#10'    (self * o).abs / gcd(o)'#10'  end'#10'  def divmod(o)'#10'    if o.is_a?(Float)'#10'      q = (self',
    ' / o).floor'#10'      return [q.to_f, self - q * o]'#10'    end'#10'    [self / o, self % o]'#10'  end'#10'  def remainder(o)'#10'    r = self % o'#10'    r -= o if r != 0 && (self < 0) != (o < 0)'#10'    r'#10'  end'#10'  def digits(base = 10)'#10'    raise Math::DomainError, "out of domain" ',
    'if self < 0'#10'    return [0] if self == 0'#10'    r = []'#10'    n = self'#10'    while n > 0'#10'      r << n % base'#10'      n /= base'#10'    end'#10'    r'#10'  end'#10'  def bit_length'#10'    n = self < 0 ? -self - 1 : self'#10'    k = 0'#10'    while n > 0'#10'      n >>= 1'#10'      k += 1'#10'    end'#10,
    '    k'#10'  end'#10'  def step(lim = nil, st = 1, by: nil, to: nil, &blk)'#10'    st = by if by'#10'    lim = to if to'#10'    return to_enum(:step, lim, st) unless blk'#10'    if st.is_a?(Float) || lim.is_a?(Float)'#10'      n = ((lim - self) / st.to_f + 1e-9).floor'#10'      i = ',
    '0'#10'      while i <= n'#10'        blk.call(self + i * st.to_f)'#10'        i += 1'#10'      end'#10'      return self'#10'    end'#10'    i = self'#10'    if st > 0'#10'      while lim.nil? || i <= lim'#10'        blk.call(i)'#10'        i += st'#10'      end'#10'    else'#10'      while i >= lim'#10'     ',
    '   blk.call(i)'#10'        i += st'#10'      end'#10'    end'#10'    self'#10'  end'#10'  def clamp(a, b = nil)'#10'    if a.is_a?(Range)'#10'      b = a.end'#10'      a = a.begin'#10'    end'#10'    return a if self < a'#10'    return b if self > b'#10'    self'#10'  end'#10'  def between?(a, b)'#10'    self >= ',
    'a && self <= b'#10'  end'#10'  def __int_round(d, *rest)'#10'    m = 10 ** (-d)'#10'    a = abs'#10'    r = a % m'#10'    q = a - r'#10'    q += m if r * 2 >= m'#10'    self < 0 ? -q : q'#10'  end'#10'  def __big_to_s(base = 10)'#10'    return to_s if base == 10'#10'    n = abs'#10'    s = +""'#10'    dg ',
    '= "0123456789abcdefghijklmnopqrstuvwxyz"'#10'    while n > 0'#10'      s << dg[n % base]'#10'      n /= base'#10'    end'#10'    s = "0" if s.empty?'#10'    s << "-" if self < 0'#10'    s.reverse'#10'  end'#10'  def self.sqrt(n)'#10'    return 0 if n == 0'#10'    x = Math.sqrt(n).to_i'#10'    x -=',
    ' 1 while x * x > n'#10'    x += 1 while (x + 1) * (x + 1) <= n'#10'    x'#10'  end'#10'  def to_c'#10'    self'#10'  end'#10'  def rationalize(*a)'#10'    self'#10'  end'#10'  def dup'#10'    self'#10'  end'#10'end'#10#10'class Float'#10'  def zero?'#10'    self == 0.0'#10'  end'#10'  def positive?'#10'    self > 0.0'#10'  end'#10'  d',
    'ef negative?'#10'    self < 0.0'#10'  end'#10'  def nonzero?'#10'    self == 0.0 ? nil : self'#10'  end'#10'  def integer?'#10'    false'#10'  end'#10'  def divmod(o)'#10'    q = (self / o).floor'#10'    [q.to_f, self - q * o]'#10'  end'#10'  def step(lim, st = 1.0, &blk)'#10'    n = ((lim - self) / st + ',
    '1e-9).floor'#10'    i = 0'#10'    while i <= n'#10'      blk.call(self + i * st)'#10'      i += 1'#10'    end'#10'    self'#10'  end'#10'  def __round_digits(d, mode)'#10'    d = d.to_i'#10'    if d <= 0'#10'      return __round_neg(d, mode)'#10'    end'#10'    return self if d > 15 || nan? || infinit',
    'e?'#10'    s = 10.0 ** d'#10'    xs = self * s'#10'    if mode == :floor'#10'      f = xs.floor'#10'      f += 1 if (f + 1) / s <= self'#10'    elsif mode == :ceil'#10'      f = xs.ceil'#10'      f -= 1 if (f - 1) / s >= self'#10'    elsif mode == :truncate'#10'      f = xs.truncate'#10'    el',
    'se'#10'      f = xs.round'#10'      if self > 0.0 && (f + 0.5) / s <= self'#10'        f += 1'#10'      elsif self < 0.0 && (f - 0.5) / s >= self'#10'        f -= 1'#10'      end'#10'    end'#10'    f / s'#10'  end'#10'  def __round_neg(d, mode)'#10'    m = 10 ** (-d)'#10'    v = self / m'#10'    v = ',
    'mode == :floor ? v.floor : (mode == :ceil ? v.ceil : (mode == :truncate ? v.truncate : v.round))'#10'    v * m'#10'  end'#10'  def __big_int'#10'    s = __parts'#10'    m = s[1]'#10'    e = s[2]'#10'    v = e >= 0 ? m * (2 ** e) : m / (2 ** (-e))'#10'    s[0] < 0 ? -v : v'#10'  end'#10'  d',
    'ef clamp(a, b = nil)'#10'    if a.is_a?(Range)'#10'      b = a.end'#10'      a = a.begin'#10'    end'#10'    return a if self < a'#10'    return b if self > b'#10'    self'#10'  end'#10'  def between?(a, b)'#10'    self >= a && self <= b'#10'  end'#10'  def rationalize(*a)'#10'    self'#10'  end'#10'  def dup',
    #10'    self'#10'  end'#10'end'#10#10'class Numeric'#10'  def step(lim, st = 1, &blk)'#10'    i = self'#10'    while i <= lim'#10'      blk.call(i)'#10'      i += st'#10'    end'#10'    self'#10'  end'#10'  def integer?'#10'    false'#10'  end'#10'end'#10#10'class Array'#10'  def each_with_index(&blk)'#10'    return to_enum(:ea',
    'ch_with_index) unless blk'#10'    i = 0'#10'    while i < size'#10'      blk.call(self[i], i)'#10'      i += 1'#10'    end'#10'    self'#10'  end'#10'  def reverse_each'#10'    return to_enum(:reverse_each) unless block_given?'#10'    i = size - 1'#10'    while i >= 0'#10'      yield self[i]'#10'     ',
    ' i -= 1'#10'    end'#10'    self'#10'  end'#10'  def to_h(&blk)'#10'    h = {}'#10'    each do |x|'#10'      x = blk.call(x) if blk'#10'      h[x[0]] = x[1]'#10'    end'#10'    h'#10'  end'#10'  def flatten(depth = -1)'#10'    r = []'#10'    each do |x|'#10'      if x.is_a?(Array) && depth != 0'#10'        r.conc',
    'at(x.flatten(depth - 1))'#10'      else'#10'        r << x'#10'      end'#10'    end'#10'    r'#10'  end'#10'  def flatten!(depth = -1)'#10'    replace(flatten(depth))'#10'  end'#10'  def uniq(&blk)'#10'    h = {}'#10'    r = []'#10'    each do |v|'#10'      k = blk ? blk.call(v) : v'#10'      unless h.key?(k',
    ')'#10'        h[k] = true'#10'        r << v'#10'      end'#10'    end'#10'    r'#10'  end'#10'  def uniq!(&blk)'#10'    n = size'#10'    replace(uniq(&blk))'#10'    n == size ? nil : self'#10'  end'#10'  def compact!'#10'    n = size'#10'    replace(compact)'#10'    n == size ? nil : self'#10'  end'#10'  def -(o)'#10'  ',
    '  h = {}'#10'    o.each { |x| h[x] = true }'#10'    reject { |x| h.key?(x) }'#10'  end'#10'  def difference(*os)'#10'    r = self'#10'    os.each { |o| r = r - o }'#10'    r'#10'  end'#10'  def &(o)'#10'    h = {}'#10'    o.each { |x| h[x] = true }'#10'    uniq.select { |x| h.key?(x) }'#10'  end'#10'  def',
    ' intersection(*os)'#10'    r = self'#10'    os.each { |o| r = r & o }'#10'    r'#10'  end'#10'  def |(o)'#10'    (self + o).uniq'#10'  end'#10'  def union(*os)'#10'    r = self'#10'    os.each { |o| r = r | o }'#10'    r'#10'  end'#10'  def intersect?(o)'#10'    !(self & o).empty?'#10'  end'#10'  def sum(init = 0',
    ', &blk)'#10'    acc = init'#10'    comp = 0.0'#10'    fl = false'#10'    i = 0'#10'    while i < size'#10'      v = self[i]'#10'      v = blk.call(v) if blk'#10'      if v.is_a?(Float) && (acc.is_a?(Float) || acc.is_a?(Integer))'#10'        unless fl'#10'          acc = acc.to_f'#10'          ',
    'fl = true'#10'        end'#10'        t = acc + v'#10'        if acc.abs >= v.abs'#10'          comp += (acc - t) + v'#10'        else'#10'          comp += (v - t) + acc'#10'        end'#10'        acc = t'#10'      elsif fl && v.is_a?(Integer)'#10'        t = acc + v'#10'        comp += (acc',
    ' - t) + v'#10'        acc = t'#10'      else'#10'        acc = acc + v'#10'      end'#10'      i += 1'#10'    end'#10'    fl ? acc + comp : acc'#10'  end'#10'  def min(n = nil, &blk)'#10'    return sort(&blk).first(n) if n'#10'    return nil if empty?'#10'    m = self[0]'#10'    i = 1'#10'    while i < si',
    'ze'#10'      v = self[i]'#10'      m = v if blk ? blk.call(v, m) < 0 : (v <=> m) < 0'#10'      i += 1'#10'    end'#10'    m'#10'  end'#10'  def max(n = nil, &blk)'#10'    return sort(&blk).reverse.first(n) if n'#10'    return nil if empty?'#10'    m = self[0]'#10'    i = 1'#10'    while i < size'#10' ',
    '     v = self[i]'#10'      m = v if blk ? blk.call(v, m) > 0 : (v <=> m) > 0'#10'      i += 1'#10'    end'#10'    m'#10'  end'#10'  def count(*args, &blk)'#10'    return size if args.empty? && blk.nil?'#10'    k = 0'#10'    each do |v|'#10'      if !args.empty?'#10'        k += 1 if v == args[',
    '0]'#10'      else'#10'        k += 1 if blk.call(v)'#10'      end'#10'    end'#10'    k'#10'  end'#10'  def take(n)'#10'    self[0, n] || []'#10'  end'#10'  def drop(n)'#10'    self[n, size] || []'#10'  end'#10'  def sort_by!(&blk)'#10'    replace(sort_by(&blk))'#10'  end'#10'  def zip(*others)'#10'    r = []'#10'    i =',
    ' 0'#10'    while i < size'#10'      t = [self[i]]'#10'      others.each { |o| t << (o.is_a?(Array) ? o[i] : o.to_a[i]) }'#10'      r << t'#10'      i += 1'#10'    end'#10'    r'#10'  end'#10'  def product(*others)'#10'    r = map { |x| [x] }'#10'    others.each do |o|'#10'      nr = []'#10'      r.eac',
    'h { |t| o.each { |y| nr << (t + [y]) } }'#10'      r = nr'#10'    end'#10'    r'#10'  end'#10'  def transpose'#10'    return [] if empty?'#10'    n = self[0].size'#10'    r = []'#10'    j = 0'#10'    while j < n'#10'      r << map { |row| row[j] }'#10'      j += 1'#10'    end'#10'    r'#10'  end'#10'  def rotate(',
    'k = 1)'#10'    return [] if empty?'#10'    k %= size'#10'    self[k, size - k] + self[0, k]'#10'  end'#10'  def rotate!(k = 1)'#10'    replace(rotate(k))'#10'  end'#10'  def each_slice(n, &blk)'#10'    r = []'#10'    i = 0'#10'    while i < size'#10'      r << self[i, n]'#10'      i += n'#10'    end'#10'    r',
    'eturn r unless blk'#10'    r.each(&blk)'#10'    self'#10'  end'#10'  def each_cons(n, &blk)'#10'    r = []'#10'    i = 0'#10'    while i + n <= size'#10'      r << self[i, n]'#10'      i += 1'#10'    end'#10'    return r unless blk'#10'    r.each(&blk)'#10'    self'#10'  end'#10'  def combination(k, &blk)'#10'   ',
    ' r = []'#10'    __comb(0, k, [], r)'#10'    return r unless blk'#10'    r.each(&blk)'#10'    self'#10'  end'#10'  def __comb(start, k, cur, r)'#10'    if k == 0'#10'      r << cur.dup'#10'      return'#10'    end'#10'    i = start'#10'    while i <= size - k'#10'      cur.push(self[i])'#10'      __comb(i ',
    '+ 1, k - 1, cur, r)'#10'      cur.pop'#10'      i += 1'#10'    end'#10'  end'#10'  def permutation(k = nil, &blk)'#10'    k = size if k.nil?'#10'    r = []'#10'    __perm(k, [], Array.new(size, false), r)'#10'    return r unless blk'#10'    r.each(&blk)'#10'    self'#10'  end'#10'  def __perm(k, cur, ',
    'used, r)'#10'    if cur.size == k'#10'      r << cur.dup'#10'      return'#10'    end'#10'    i = 0'#10'    while i < size'#10'      unless used[i]'#10'        used[i] = true'#10'        cur.push(self[i])'#10'        __perm(k, cur, used, r)'#10'        cur.pop'#10'        used[i] = false'#10'      end',
    #10'      i += 1'#10'    end'#10'  end'#10'  def each_permutation(&blk)'#10'    permutation.each(&blk)'#10'  end'#10'  def shuffle(random: nil)'#10'    a = dup'#10'    i = a.size - 1'#10'    while i > 0'#10'      j = rand(i + 1)'#10'      a[i], a[j] = a[j], a[i]'#10'      i -= 1'#10'    end'#10'    a'#10'  end'#10' ',
    ' def shuffle!(random: nil)'#10'    replace(shuffle)'#10'  end'#10'  def sample(n = nil, random: nil)'#10'    return self[rand(size)] if n.nil?'#10'    shuffle.first(n)'#10'  end'#10'  def assoc(k)'#10'    each { |x| return x if x.is_a?(Array) && x[0] == k }'#10'    nil'#10'  end'#10'  def dig(',
    'i, *rest)'#10'    v = self[i]'#10'    return v if rest.empty? || v.nil?'#10'    v.dig(*rest)'#10'  end'#10'  def fetch(i, *d)'#10'    j = i < 0 ? i + size : i'#10'    if j < 0 || j >= size'#10'      return yield(i) if block_given?'#10'      return d[0] unless d.empty?'#10'      raise Index',
    'Error, "index #{i} outside of array bounds: #{-size}...#{size}"'#10'    end'#10'    self[j]'#10'  end'#10'  def values_at(*idx)'#10'    idx.map { |i| self[i] }'#10'  end'#10'  def bsearch(&blk)'#10'    lo = 0'#10'    hi = size'#10'    while lo < hi'#10'      mid = (lo + hi) / 2'#10'      r = blk.c',
    'all(self[mid])'#10'      if r == true || (r.is_a?(Numeric) && r == 0)'#10'        return self[mid] if r.is_a?(Numeric)'#10'        hi = mid'#10'      elsif r == false || r.nil? || (r.is_a?(Numeric) && r > 0)'#10'        lo = mid + 1'#10'      else'#10'        hi = mid'#10'      end',
    #10'    end'#10'    lo < size && blk.call(self[lo]) == true ? self[lo] : nil'#10'  end'#10'  def cycle(n = nil, &blk)'#10'    return to_enum(:cycle, n) unless blk'#10'    return nil if empty?'#10'    if n'#10'      n.times { each(&blk) }'#10'    else'#10'      while true'#10'        each(&blk',
    ')'#10'      end'#10'    end'#10'    nil'#10'  end'#10'  def take_while'#10'    r = []'#10'    each do |x|'#10'      break unless yield(x)'#10'      r << x'#10'    end'#10'    r'#10'  end'#10'  def drop_while'#10'    i = 0'#10'    i += 1 while i < size && yield(self[i])'#10'    self[i, size - i]'#10'  end'#10'  def slice!',
    '(*args)'#10'    r = self[*args]'#10'    if args.size == 2'#10'      self[args[0], args[1]] = []'#10'    elsif args[0].is_a?(Range)'#10'      self[args[0]] = []'#10'    else'#10'      delete_at(args[0])'#10'    end'#10'    r'#10'  end'#10'  def pack(fmt)'#10'    map { |c| c.chr }.join'#10'  end'#10'  def s',
    'um_floats'#10'    sum'#10'  end'#10'  def none?(*a, &b)'#10'    !any?(*a, &b)'#10'  end'#10'  def filter_map(&blk)'#10'    r = []'#10'    each do |x|'#10'      v = blk.call(x)'#10'      r << v if v'#10'    end'#10'    r'#10'  end'#10'  def each_entry(&blk)'#10'    each(&blk)'#10'  end'#10'  def step(n)'#10'    r = []'#10'   ',
    ' i = 0'#10'    while i < size'#10'      r << self[i]'#10'      i += n'#10'    end'#10'    r'#10'  end'#10'  def deconstruct'#10'    self'#10'  end'#10'  def to_set'#10'    Set.new(self)'#10'  end'#10'end'#10#10'class Hash'#10'  def value?(v)'#10'    each_value { |x| return true if x == v }'#10'    false'#10'  end'#10'  def has',
    '_value?(v)'#10'    value?(v)'#10'  end'#10'  def to_proc'#10'    method(:[]).to_proc'#10'  end'#10'  def flat_map(&blk)'#10'    to_a.flat_map(&blk)'#10'  end'#10'  def each_with_index(&blk)'#10'    return to_enum(:each_with_index) unless blk'#10'    i = 0'#10'    each { |k, v| blk.call([k, v], i);',
    ' i += 1 }'#10'    self'#10'  end'#10'  def sort(&blk)'#10'    to_a.sort(&blk)'#10'  end'#10'  def none?(&blk)'#10'    !any?(&blk)'#10'  end'#10'end'#10#10'class Hash'#10'  def select(&blk)'#10'    return to_enum(:select) unless blk'#10'    h = {}'#10'    each { |k, v| h[k] = v if blk.call(k, v) }'#10'    h'#10'  en',
    'd'#10'  def filter(&blk)'#10'    select(&blk)'#10'  end'#10'  def reject(&blk)'#10'    return to_enum(:reject) unless blk'#10'    h = {}'#10'    each { |k, v| h[k] = v unless blk.call(k, v) }'#10'    h'#10'  end'#10'  def select!(&blk)'#10'    keep_if(&blk)'#10'  end'#10'  def keep_if(&blk)'#10'    keys.e',
    'ach { |k| delete(k) unless blk.call(k, self[k]) }'#10'    self'#10'  end'#10'  def reject!(&blk)'#10'    delete_if(&blk)'#10'  end'#10'  def delete_if(&blk)'#10'    keys.each { |k| delete(k) if blk.call(k, self[k]) }'#10'    self'#10'  end'#10'  def transform_values(&blk)'#10'    h = {}'#10'    ea',
    'ch { |k, v| h[k] = blk.call(v) }'#10'    h'#10'  end'#10'  def transform_values!(&blk)'#10'    keys.each { |k| self[k] = blk.call(self[k]) }'#10'    self'#10'  end'#10'  def transform_keys(m = nil, &blk)'#10'    h = {}'#10'    each { |k, v| h[m ? (m[k] || k) : blk.call(k)] = v }'#10'    h'#10,
    '  end'#10'  def transform_keys!(m = nil, &blk)'#10'    replace_with(transform_keys(m, &blk))'#10'  end'#10'  def replace_with(h)'#10'    clear'#10'    h.each { |k, v| self[k] = v }'#10'    self'#10'  end'#10'  def replace(h)'#10'    replace_with(h)'#10'  end'#10'  def invert'#10'    h = {}'#10'    each { ',
    '|k, v| h[v] = k }'#10'    h'#10'  end'#10'  def values_at(*ks)'#10'    ks.map { |k| self[k] }'#10'  end'#10'  def fetch_values(*ks)'#10'    ks.map { |k| fetch(k) }'#10'  end'#10'  def slice(*ks)'#10'    h = {}'#10'    ks.each { |k| h[k] = self[k] if key?(k) }'#10'    h'#10'  end'#10'  def except(*ks)'#10'    ',
    'h = dup'#10'    ks.each { |k| h.delete(k) }'#10'    h'#10'  end'#10'  def filter_map(&blk)'#10'    r = []'#10'    each do |k, v|'#10'      x = blk.call(k, v)'#10'      r << x if x'#10'    end'#10'    r'#10'  end'#10'  def count(*args, &blk)'#10'    return size if args.empty? && blk.nil?'#10'    __count(*a',
    'rgs, &blk)'#10'  end'#10'  def any?(*pat, &blk)'#10'    return !empty? if blk.nil? && pat.empty?'#10'    each { |k, v| return true if blk.call(k, v) }'#10'    false'#10'  end'#10'  def all?(&blk)'#10'    each { |k, v| return false unless blk.call(k, v) }'#10'    true'#10'  end'#10'  def sum(in',
    'it = 0, &blk)'#10'    acc = init'#10'    each { |k, v| acc += blk ? blk.call(k, v) : [k, v] }'#10'    acc'#10'  end'#10'  def find(&blk)'#10'    each { |k, v| return [k, v] if blk.call(k, v) }'#10'    nil'#10'  end'#10'  def detect(&blk)'#10'    find(&blk)'#10'  end'#10'  def partition(&blk)'#10'    a',
    ' = []'#10'    b = []'#10'    each do |k, v|'#10'      if blk.call(k, v)'#10'        a << [k, v]'#10'      else'#10'        b << [k, v]'#10'      end'#10'    end'#10'    [a, b]'#10'  end'#10'  def group_by(&blk)'#10'    h = {}'#10'    each do |k, v|'#10'      g = blk.call(k, v)'#10'      (h[g] ||= []) << [k, v',
    ']'#10'    end'#10'    h'#10'  end'#10'  def each_with_object(memo, &blk)'#10'    each { |k, v| blk.call([k, v], memo) }'#10'    memo'#10'  end'#10'  def __to_h_blk(&blk)'#10'    h = {}'#10'    each do |k, v|'#10'      p = blk.call(k, v)'#10'      h[p[0]] = p[1]'#10'    end'#10'    h'#10'  end'#10'  def default_pr',
    'oc'#10'    nil'#10'  end'#10'  def compact'#10'    reject { |k, v| v.nil? }'#10'  end'#10'  def sort_by(&blk)'#10'    to_a.sort_by { |p| blk.call(p[0], p[1]) }'#10'  end'#10'  def min_by(&blk)'#10'    to_a.min_by { |p| blk.call(p[0], p[1]) }'#10'  end'#10'  def max_by(&blk)'#10'    to_a.max_by { |p| b',
    'lk.call(p[0], p[1]) }'#10'  end'#10'  def sum_values'#10'    values.sum'#10'  end'#10'  def eql?(o)'#10'    self == o'#10'  end'#10'  def hash'#10'    to_a.hash'#10'  end'#10'  def to_a_pairs'#10'    to_a'#10'  end'#10'  def deconstruct_keys(keys)'#10'    self'#10'  end'#10'  def dig(k, *rest)'#10'    v = self[k]'#10'    ret',
    'urn v if rest.empty? || v.nil?'#10'    v.dig(*rest)'#10'  end'#10'  def filter_map_pairs(&blk)'#10'    filter_map(&blk)'#10'  end'#10'end'#10#10'class Range'#10'  def to_a'#10'    r = []'#10'    each { |x| r << x }'#10'    r'#10'  end'#10'  def entries'#10'    to_a'#10'  end'#10'  def to_s'#10'    "#{self.begin}#{exclu',
    'de_end? ? ''...'' : ''..''}#{self.end}"'#10'  end'#10'  def inspect'#10'    "#{self.begin.inspect}#{exclude_end? ? ''...'' : ''..''}#{self.end.nil? ? '''' : self.end.inspect}"'#10'  end'#10'  def ==(o)'#10'    o.is_a?(Range) && o.begin == self.begin && o.end == self.end && o.exclude_',
    'end? == exclude_end?'#10'  end'#10'  def eql?(o)'#10'    self == o'#10'  end'#10'  def hash'#10'    [self.begin, self.end, exclude_end?].hash'#10'  end'#10'  def last(n = nil)'#10'    return self.end if n.nil?'#10'    to_a.last(n)'#10'  end'#10'  def __first_n(n)'#10'    r = []'#10'    return r if n <= 0'#10,
    '    each do |x|'#10'      r << x'#10'      break if r.size >= n'#10'    end'#10'    r'#10'  end'#10'  def __each_generic(&blk)'#10'    b = self.begin'#10'    e = self.end'#10'    raise TypeError, "can''t iterate from Float" if b.is_a?(Float)'#10'    if b.is_a?(String)'#10'      x = b'#10'      retu',
    'rn self if e && b.size > e.size'#10'      while true'#10'        break if e && (exclude_end? ? x == e : false)'#10'        blk.call(x)'#10'        break if e && x == e'#10'        break if e && x.size > e.size'#10'        x = x.succ'#10'      end'#10'      return self'#10'    end'#10'    x',
    ' = b'#10'    while e.nil? || (exclude_end? ? x < e : x <= e)'#10'      blk.call(x)'#10'      x = x.succ'#10'    end'#10'    self'#10'  end'#10'  def step(st = 1, &blk)'#10'    return to_enum(:step, st) unless blk'#10'    if self.begin.is_a?(Float) || st.is_a?(Float)'#10'      b = self.begi',
    'n.to_f'#10'      n = ((self.end - b) / st + 1e-9).floor'#10'      n -= 1 if exclude_end? && b + n * st >= self.end'#10'      i = 0'#10'      while i <= n'#10'        blk.call(b + i * st)'#10'        i += 1'#10'      end'#10'      return self'#10'    end'#10'    x = self.begin'#10'    while sel',
    'f.end.nil? || (exclude_end? ? x < self.end : x <= self.end)'#10'      blk.call(x)'#10'      x += st'#10'    end'#10'    self'#10'  end'#10'  def %(st)'#10'    step(st)'#10'  end'#10'  def sum(init = 0, &blk)'#10'    b = self.begin'#10'    e = self.end'#10'    if blk.nil? && b.is_a?(Integer) && e.i',
    's_a?(Integer)'#10'      e -= 1 if exclude_end?'#10'      return init if e < b'#10'      return init + (b + e) * (e - b + 1) / 2'#10'    end'#10'    super'#10'  end'#10'  def min(*a, &blk)'#10'    return super if blk || !a.empty?'#10'    c = (self.begin <=> self.end)'#10'    return nil if c',
    '.nil? || c > 0 || (c == 0 && exclude_end?)'#10'    self.begin'#10'  end'#10'  def max(*a, &blk)'#10'    return super if blk || !a.empty?'#10'    c = (self.begin <=> self.end)'#10'    return nil if c.nil? || c > 0 || (c == 0 && exclude_end?)'#10'    if exclude_end?'#10'      raise T',
    'ypeError, "cannot exclude non Integer end value" unless self.end.is_a?(Integer)'#10'      return self.end - 1'#10'    end'#10'    self.end'#10'  end'#10'  def reverse_each(&blk)'#10'    to_a.reverse.each(&blk)'#10'    self'#10'  end'#10'  def dup'#10'    self'#10'  end'#10'end'#10#10'class String'#10'  def ',
    '%(args)'#10'    args.is_a?(Array) ? __format(self, args) : __format(self, [args])'#10'  end'#10'  def lines(sep = "\n")'#10'    r = []'#10'    i = 0'#10'    n = size'#10'    while i < n'#10'      j = index(sep, i)'#10'      if j.nil?'#10'        r << self[i, n - i]'#10'        break'#10'      end'#10,
    '      r << self[i, j - i + sep.size]'#10'      i = j + sep.size'#10'    end'#10'    r'#10'  end'#10'  def each_line(sep = "\n", &blk)'#10'    return lines(sep).each unless blk'#10'    lines(sep).each(&blk)'#10'    self'#10'  end'#10'  def codepoints'#10'    bytes'#10'  end'#10'  def each_with_index_ch',
    'ar(&blk)'#10'    chars.each_with_index(&blk)'#10'  end'#10'  def casecmp(o)'#10'    downcase <=> o.downcase'#10'  end'#10'  def casecmp?(o)'#10'    downcase == o.downcase'#10'  end'#10'  def delete_prefix(p)'#10'    start_with?(p) ? self[p.size, size - p.size] : dup'#10'  end'#10'  def delete_suff',
    'ix(s)'#10'    end_with?(s) ? self[0, size - s.size] : dup'#10'  end'#10'  def partition(sep)'#10'    if __regexp?(sep)'#10'      m = sep.__match(self, 0)'#10'      return [dup, "", ""] if m.nil?'#10'      return [m.pre_match, m[0], m.post_match]'#10'    end'#10'    i = index(sep)'#10'    r',
    'eturn [dup, "", ""] if i.nil?'#10'    [self[0, i], sep.dup, self[i + sep.size, size]]'#10'  end'#10'  def rpartition(sep)'#10'    i = rindex(sep)'#10'    return ["", "", dup] if i.nil?'#10'    [self[0, i], sep.dup, self[i + sep.size, size]]'#10'  end'#10'  def upto(last, excl = fal',
    'se, &blk)'#10'    x = self'#10'    while true'#10'      break if excl && x == last'#10'      blk.call(x)'#10'      break if x == last || x.size > last.size'#10'      x = x.succ'#10'    end'#10'    self'#10'  end'#10'  def between?(a, b)'#10'    self >= a && self <= b'#10'  end'#10'  def slice!(*args)'#10,
    '    r = self[*args]'#10'    return nil if r.nil?'#10'    if args.size == 2'#10'      self[args[0], args[1]] = ""'#10'    elsif args[0].is_a?(String)'#10'      self[args[0]] = ""'#10'    elsif args[0].is_a?(Range)'#10'      self[args[0]] = ""'#10'    else'#10'      self[args[0], 1] = ""',
    #10'    end'#10'    r'#10'  end'#10'  def squeeze!(*a)'#10'    r = squeeze(*a)'#10'    r == self ? nil : replace(r)'#10'  end'#10'  def delete!(*a)'#10'    r = delete(*a)'#10'    r == self ? nil : replace(r)'#10'  end'#10'  def tr!(a, b)'#10'    r = tr(a, b)'#10'    r == self ? nil : replace(r)'#10'  end'#10'  d',
    'ef encoding'#10'    Encoding::UTF_8'#10'  end'#10'  def unpack(fmt)'#10'    bytes'#10'  end'#10'  def unpack1(fmt)'#10'    bytes[0]'#10'  end'#10'  def sum'#10'    bytes.sum'#10'  end'#10'  def each_grapheme_cluster(&blk)'#10'    each_char(&blk)'#10'  end'#10'  def grapheme_clusters'#10'    chars'#10'  end'#10'  def to_c',
    #10'    to_f'#10'  end'#10'  def to_r'#10'    to_f'#10'  end'#10#10'  # expressions regulieres'#10'  def =~(re)'#10'    return re =~ self unless __regexp?(re)'#10'    m = re.__match(self, 0)'#10'    m ? m.begin(0) : nil'#10'  end'#10'  def match(re, pos = 0)'#10'    re = Regexp.new(Regexp.escape(re)) i',
    'f re.is_a?(String)'#10'    m = re.__match(self, pos)'#10'    return m if m.nil? || !block_given?'#10'    yield m'#10'  end'#10'  def match?(re, pos = 0)'#10'    re = Regexp.new(Regexp.escape(re)) if re.is_a?(String)'#10'    m = re.__match(self, pos)'#10'    !m.nil?'#10'  end'#10'  def __re',
    '_aref(re, grp = 0)'#10'    m = re.__match(self, 0)'#10'    m ? m[grp] : nil'#10'  end'#10'  def __re_aset(re, *rest)'#10'    v = rest[-1]'#10'    m = re.__match(self, 0)'#10'    raise IndexError, "regexp not matched" if m.nil?'#10'    self[m.begin(0), m.end(0) - m.begin(0)] = v'#10'   ',
    ' v'#10'  end'#10'  def __re_index(re, pos = 0)'#10'    m = re.__match(self, pos)'#10'    m ? m.begin(0) : nil'#10'  end'#10'  def __re_start_with(re)'#10'    !re.__match(self, 0, true).nil?'#10'  end'#10'  def __re_split(re, lim = 0)'#10'    r = []'#10'    pos = 0'#10'    st = 0'#10'    n = size'#10'    w',
    'hile pos <= n'#10'      break if lim > 0 && r.size == lim - 1'#10'      m = re.__match(self, pos)'#10'      break if m.nil?'#10'      b = m.begin(0)'#10'      e = m.end(0)'#10'      if e == b'#10'        break if b >= n'#10'        if b == st'#10'          pos = b + 1'#10'          next if',
    ' b == 0'#10'          r << self[st, 1]'#10'          st = b + 1'#10'          pos = st'#10'          next'#10'        end'#10'      end'#10'      r << self[st, b - st] unless b == 0 && e == 0'#10'      i = 1'#10'      while i < m.size'#10'        r << m[i] unless m[i].nil?'#10'        i += 1'#10' ',
    '     end'#10'      st = e'#10'      pos = e == b ? e + 1 : e'#10'    end'#10'    r << self[st, n - st]'#10'    if lim == 0'#10'      r.pop while !r.empty? && r[-1].empty?'#10'    end'#10'    r'#10'  end'#10'  def scan(re, &blk)'#10'    re = Regexp.new(Regexp.escape(re)) if re.is_a?(String)'#10'   ',
    ' r = []'#10'    pos = 0'#10'    n = size'#10'    while pos <= n'#10'      m = re.__match(self, pos)'#10'      break if m.nil?'#10'      v = m.size > 1 ? m.captures : m[0]'#10'      if blk'#10'        blk.call(v)'#10'      else'#10'        r << v'#10'      end'#10'      pos = m.end(0) == m.begin(0)',
    ' ? m.end(0) + 1 : m.end(0)'#10'    end'#10'    blk ? self : r'#10'  end'#10'  def __subst(m, rep)'#10'    s = +""'#10'    i = 0'#10'    n = rep.size'#10'    while i < n'#10'      c = rep[i]'#10'      if c == "\\" && i + 1 < n'#10'        d = rep[i + 1]'#10'        if d >= "0" && d <= "9"'#10'         ',
    ' s << (m[d.to_i] || "")'#10'          i += 2'#10'          next'#10'        elsif d == "&"'#10'          s << m[0]'#10'          i += 2'#10'          next'#10'        elsif d == "k" && rep[i + 2] == "<"'#10'          j = rep.index(">", i)'#10'          s << (m[rep[i + 3, j - i - 3]] ||',
    ' "")'#10'          i = j + 1'#10'          next'#10'        elsif d == "\\"'#10'          s << "\\"'#10'          i += 2'#10'          next'#10'        elsif d == "`"'#10'          s << m.pre_match'#10'          i += 2'#10'          next'#10'        elsif d == "''"'#10'          s << m.post_match'#10' ',
    '         i += 2'#10'          next'#10'        end'#10'      end'#10'      s << c'#10'      i += 1'#10'    end'#10'    s'#10'  end'#10'  def __sub(pat, rep, global, blk)'#10'    pat = Regexp.new(Regexp.escape(pat)) if pat.is_a?(String)'#10'    r = +""'#10'    pos = 0'#10'    last = 0'#10'    n = size'#10'    ',
    'changed = false'#10'    while pos <= n'#10'      m = pat.__match(self, pos)'#10'      break if m.nil?'#10'      changed = true'#10'      b = m.begin(0)'#10'      e = m.end(0)'#10'      r << self[last, b - last]'#10'      if blk'#10'        r << blk.call(m[0]).to_s'#10'        $~ = m'#10'      ',
    'elsif rep.is_a?(Hash)'#10'        r << rep[m[0]].to_s'#10'      else'#10'        r << __subst(m, rep.to_s)'#10'      end'#10'      last = e'#10'      if e == b'#10'        r << self[e, 1] if e < n'#10'        last = e + 1'#10'        pos = e + 1'#10'      else'#10'        pos = e'#10'      end'#10'   ',
    '   break unless global'#10'    end'#10'    r << self[last, n - last] if last < n'#10'    [r, changed]'#10'  end'#10'  def sub(pat, rep = nil, &blk)'#10'    __sub(pat, rep, false, blk)[0]'#10'  end'#10'  def gsub(pat, rep = nil, &blk)'#10'    __sub(pat, rep, true, blk)[0]'#10'  end'#10'  def su',
    'b!(pat, rep = nil, &blk)'#10'    r = __sub(pat, rep, false, blk)'#10'    r[1] ? replace(r[0]) : nil'#10'  end'#10'  def gsub!(pat, rep = nil, &blk)'#10'    r = __sub(pat, rep, true, blk)'#10'    r[1] ? replace(r[0]) : nil'#10'  end'#10'end'#10#10'module Encoding'#10'  UTF_8 = "UTF-8"'#10'  ASCII',
    '_8BIT = "ASCII-8BIT"'#10'  BINARY = "ASCII-8BIT"'#10'  US_ASCII = "US-ASCII"'#10'end'#10#10'class Regexp'#10'  IGNORECASE = 1'#10'  EXTENDED = 2'#10'  MULTILINE = 4'#10'  def match(s, pos = 0)'#10'    m = __match(s, pos)'#10'    return m if m.nil? || !block_given?'#10'    yield m'#10'  end'#10'  def mat',
    'ch?(s, pos = 0)'#10'    return false if s.nil?'#10'    !__match(s, pos).nil?'#10'  end'#10'  def =~(s)'#10'    return nil if s.nil?'#10'    m = __match(s, 0)'#10'    m ? m.begin(0) : nil'#10'  end'#10'  def ===(s)'#10'    return false unless s.is_a?(String) || s.is_a?(Symbol)'#10'    !__match(',
    's.to_s, 0).nil?'#10'  end'#10'  def to_s'#10'    "(?-mix:#{source})"'#10'  end'#10'  def names'#10'    __names.map { |p| p[0] }'#10'  end'#10'  def ==(o)'#10'    o.is_a?(Regexp) && o.source == source && o.options == options'#10'  end'#10'  def hash'#10'    source.hash'#10'  end'#10'  def eql?(o)'#10'    self ',
    '== o'#10'  end'#10'  def freeze'#10'    self'#10'  end'#10,
    '  def self.union(*pats)'#10'    pats = pats[0] if pats.size == 1 && pats[0].is_a?(Array)'#10'    return Regexp.new("(?!)") if pats.empty?'#10,
    '    Regexp.new(pats.map { |p| p.is_a?(Regexp) ? p.to_s : Regexp.escape(p.to_s) }.join("|"))'#10'  end'#10,
    'end'#10#10'class MatchData'#10'  def [](i)'#10'    if i.is_a?(String) || i.is_a?(Symbol)'#10'      nm = i.to_s'#10'      __re.__names.each { |p| return self[p[1]] if p[0] == nm }'#10'      raise IndexError, "undefined group name referenc',
    'e: #{nm}"'#10'    end'#10'    c = instance_variable_get(:__caps)'#10'    i += size if i < 0'#10'    return nil if i < 0 || i >= size'#10'    b = c[2 * i]'#10'    e = c[2 * i + 1]'#10'    return nil if b < 0'#10'    instance_variable_get(:__str)[b, e - b]'#10'  end'#10'  def __re'#10'    instan',
    'ce_variable_get(:__re)'#10'  end'#10'  def size'#10'    instance_variable_get(:__caps).size / 2'#10'  end'#10'  def length'#10'    size'#10'  end'#10'  def begin(i)'#10'    instance_variable_get(:__caps)[2 * i]'#10'  end'#10'  def end(i)'#10'    instance_variable_get(:__caps)[2 * i + 1]'#10'  end'#10'  de',
    'f offset(i)'#10'    [self.begin(i), self.end(i)]'#10'  end'#10'  def to_a'#10'    r = []'#10'    i = 0'#10'    while i < size'#10'      r << self[i]'#10'      i += 1'#10'    end'#10'    r'#10'  end'#10'  def captures'#10'    to_a.drop(1)'#10'  end'#10'  def named_captures'#10'    h = {}'#10'    __re.__names.each { |p',
    '| h[p[0]] = self[p[1]] }'#10'    h'#10'  end'#10'  def names'#10'    __re.names'#10'  end'#10'  def values_at(*idx)'#10'    idx.map { |i| self[i] }'#10'  end'#10'  def pre_match'#10'    instance_variable_get(:__str)[0, self.begin(0)]'#10'  end'#10'  def post_match'#10'    s = instance_variable_get(:__',
    'str)'#10'    s[self.end(0), s.size - self.end(0)]'#10'  end'#10'  def to_s'#10'    self[0]'#10'  end'#10'  def string'#10'    instance_variable_get(:__str)'#10'  end'#10'  def regexp'#10'    __re'#10'  end'#10'  def inspect'#10'    s = "#<MatchData #{self[0].inspect}"'#10'    nms = __re.__names'#10'    i = 1'#10,
    '    while i < size'#10'      nm = nil'#10'      nms.each { |p| nm = p[0] if p[1] == i }'#10'      s << " #{nm || i}:#{self[i].inspect}"'#10'      i += 1'#10'    end'#10'    s << ">"'#10'  end'#10'  def deconstruct'#10'    captures'#10'  end'#10'  def deconstruct_keys(k)'#10'    h = {}'#10'    named_ca',
    'ptures.each { |a, b| h[a.to_sym] = b }'#10'    h'#10'  end'#10'end'#10#10'class Symbol'#10'  def upcase'#10'    to_s.upcase.to_sym'#10'  end'#10'  def downcase'#10'    to_s.downcase.to_sym'#10'  end'#10'  def capitalize'#10'    to_s.capitalize.to_sym'#10'  end'#10'  def succ'#10'    to_s.succ.to_sym'#10'  end'#10'  def',
    ' [](*a)'#10'    to_s[*a]'#10'  end'#10'  def start_with?(*a)'#10'    to_s.start_with?(*a)'#10'  end'#10'  def end_with?(*a)'#10'    to_s.end_with?(*a)'#10'  end'#10'  def empty?'#10'    to_s.empty?'#10'  end'#10'  def =~(re)'#10'    to_s =~ re'#10'  end'#10'end'#10#10'class NilClass'#10'  def to_s'#10'    ""'#10'  end'#10'  def ni',
    'l?'#10'    true'#10'  end'#10'end'#10#10'class Proc'#10'  def curry(n = nil)'#10'    a = n || arity.abs'#10'    __curry(a, [])'#10'  end'#10'  def __curry(n, got)'#10'    pr = self'#10'    lambda do |*x|'#10'      all = got + x'#10'      all.size >= n ? pr.call(*all) : pr.__curry(n, all)'#10'    end'#10'  end'#10' ',
    ' def >>(g)'#10'    f = self'#10'    lambda { |*x| g.call(f.call(*x)) }'#10'  end'#10'  def <<(g)'#10'    f = self'#10'    lambda { |*x| f.call(g.call(*x)) }'#10'  end'#10'  def inspect'#10'    lambda? ? "#<Proc:0x0001 (lambda)>" : "#<Proc:0x0001>"'#10'  end'#10'  def to_s'#10'    inspect'#10'  end'#10'end',
    #10#10'class IO'#10'  def reopen(name, mode = "w")'#10'    m = mode.to_s'#10'    if __reopen(name.to_s, m.include?("a") ? 2 : 1).nil?'#10'      raise Errno::ENOENT.new("No such file or directory @ rb_sysopen - #{name}")'#10'    end'#10'    self'#10'  end'#10'  def p(*a)'#10'    a.each { |x|',
    ' puts(x.inspect) }'#10'    a.size <= 1 ? a[0] : a'#10'  end'#10'  def printf(fmt, *args)'#10'    print(__format(fmt, args))'#10'    nil'#10'  end'#10'  def putc(c)'#10'    print(c.is_a?(Integer) ? c.chr : c.to_s[0])'#10'    c'#10'  end'#10'  def each_line(&blk)'#10'    while (l = gets)'#10'      blk.c',
    'all(l)'#10'    end'#10'    self'#10'  end'#10'  def readlines(*a)'#10'    r = []'#10'    while (l = gets)'#10'      r << l'#10'    end'#10'    r'#10'  end'#10'  def readline'#10'    l = gets'#10'    raise EOFError, "end of file reached" if l.nil?'#10'    l'#10'  end'#10'  def closed?'#10'    instance_variable_get(:@c',
    'losed) == true'#10'  end'#10'  def binmode'#10'    self'#10'  end'#10'  def set_encoding(*a)'#10'    self'#10'  end'#10'  def external_encoding'#10'    nil'#10'  end'#10'  def inspect'#10'    "#<IO:fd #{fileno}>"'#10'  end'#10'end'#10#10'class File'#10'  SEPARATOR = "/"'#10'  def self.open(name, mode = "r", **kw, &blk)',
    #10'    m = mode.to_s'#10'    code = m.include?("a") ? 2 : (m.include?("w") ? 1 : 0)'#10'    f = File.__open(name.to_s, code)'#10'    if f.nil?'#10'      e = Errno::ENOENT.new("No such file or directory @ rb_sysopen - #{name}")'#10'      raise e'#10'    end'#10'    return f unless',
    ' blk'#10'    begin'#10'      blk.call(f)'#10'    ensure'#10'      f.close'#10'    end'#10'  end'#10'  def self.new(name, mode = "r", **kw)'#10'    open(name, mode)'#10'  end'#10'  def self.read(name, **kw)'#10'    s = File.__readall(name.to_s)'#10'    raise Errno::ENOENT.new("No such file or direc',
    'tory @ rb_sysopen - #{name}") if s.nil?'#10'    s.gsub("\r\n", "\n")'#10'  end'#10'  def self.readlines(name, chomp: false)'#10'    l = read(name).lines'#10'    chomp ? l.map(&:chomp) : l'#10'  end'#10'  def self.foreach(name, &blk)'#10'    readlines(name).each(&blk)'#10'  end'#10'  def se',
    'lf.write(name, str, **kw)'#10'    open(name, "w") { |f| f.write(str) }'#10'    str.to_s.size'#10'  end'#10'  def self.basename(p, ext = nil)'#10'    s = p.to_s'#10'    i = [s.rindex("/") || -1, s.rindex("\\") || -1].max'#10'    b = s[i + 1, s.size]'#10'    if ext'#10'      if ext == ".',
    '*"'#10'        j = b.rindex(".")'#10'        b = b[0, j] if j && j > 0'#10'      elsif b.end_with?(ext)'#10'        b = b[0, b.size - ext.size]'#10'      end'#10'    end'#10'    b'#10'  end'#10'  def self.dirname(p)'#10'    s = p.to_s'#10'    i = [s.rindex("/") || -1, s.rindex("\\") || -1].max',
    #10'    return "." if i < 0'#10'    return s[0, 1] if i == 0'#10'    s[0, i]'#10'  end'#10'  def self.extname(p)'#10'    b = basename(p)'#10'    j = b.rindex(".")'#10'    return "" if j.nil? || j == 0'#10'    b[j, b.size - j]'#10'  end'#10'  def self.join(*parts)'#10'    parts.flatten.map(&:to_s)',
    '.join("/").gsub("//", "/")'#10'  end'#10'  def self.expand_path(p, d = nil)'#10'    p.to_s'#10'  end'#10'  def self.size(name)'#10'    read(name).size'#10'  end'#10'  def self.directory?(name)'#10'    a = File.__attr(name.to_s)'#10'    return (a & 16) != 0 if a >= 0'#10,
    '    !File.__list(name.to_s).nil?'#10'  end'#10'  def path'#10'    @path'#10'  end'#10'  def to_path'#10'    @path'#10'  end'#10'end'#10#10'class Time'#10,
    '  def self.now'#10'    t = allocate'#10'    t.__init_now'#10'    t'#10'  end'#10'  def self.at(sec)'#10'    t = allocate'#10'    t.__init_at(sec)'#10'    t'#10'  end'#10'  def self.mktime(y, mo = 1, d = 1, h = 0, mi = 0, s = 0)'#10'    t = allocate'#10'    t.__set(y, mo, d, h, mi, s, 0.0)'#10'    t'#10'  ',
    'end'#10'  def self.local(*a)'#10'    mktime(*a)'#10'  end'#10'  def self.new(*a)'#10'    return now if a.empty?'#10'    mktime(*a)'#10'  end'#10'  def __init_now'#10'    l = __localtime'#10'    @ms = __ticks'#10'    __set(l[0], l[1], l[2], l[3], l[4], l[5], (@ms % 1000) / 1000.0)'#10'  end'#10'  def _',
    '_init_at(sec)'#10'    @ms = (sec * 1000).to_i'#10'    s = sec.to_i'#10'    days = s / 86400'#10'    rest = s % 86400'#10'    z = days + 719468'#10'    era = z / 146097'#10'    doe = z - era * 146097'#10'    yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365'#10'    doy = doe -',
    ' (365 * yoe + yoe / 4 - yoe / 100)'#10'    mp = (5 * doy + 2) / 153'#10'    d = doy - (153 * mp + 2) / 5 + 1'#10'    mo = mp < 10 ? mp + 3 : mp - 9'#10'    y = yoe + era * 400 + (mo <= 2 ? 1 : 0)'#10'    __set(y, mo, d, rest / 3600, rest / 60 % 60, rest % 60, sec.to_f -',
    ' s)'#10'  end'#10'  def __set(y, mo, d, h, mi, s, frac)'#10'    @year = y'#10'    @month = mo'#10'    @day = d'#10'    @hour = h'#10'    @min = mi'#10'    @sec = s'#10'    @frac = frac'#10'    @ms = (to_i * 1000 + frac * 1000).to_i if @ms.nil?'#10'  end'#10'  def year'#10'    @year'#10'  end'#10'  def month'#10' ',
    '   @month'#10'  end'#10'  def mon'#10'    @month'#10'  end'#10'  def day'#10'    @day'#10'  end'#10'  def mday'#10'    @day'#10'  end'#10'  def hour'#10'    @hour'#10'  end'#10'  def min'#10'    @min'#10'  end'#10'  def sec'#10'    @sec'#10'  end'#10'  def usec'#10'    (@frac * 1000000).to_i'#10'  end'#10'  def nsec'#10'    (@frac * 1000000000)',
    '.to_i'#10'  end'#10'  def wday'#10'    y = @year'#10'    m = @month'#10'    if m < 3'#10'      m += 12'#10'      y -= 1'#10'    end'#10'    (@day + (13 * (m + 1)) / 5 + y + y / 4 - y / 100 + y / 400 + 6) % 7'#10'  end'#10'  def yday'#10'    days = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304,',
    ' 334]'#10'    leap = (@year % 4 == 0 && @year % 100 != 0) || @year % 400 == 0'#10'    days[@month - 1] + @day + (leap && @month > 2 ? 1 : 0)'#10'  end'#10'  def to_i'#10'    y = @year'#10'    m = @month'#10'    y -= 1 if m <= 2'#10'    era = y / 400'#10'    yoe = y - era * 400'#10'    mp =',
    ' m > 2 ? m - 3 : m + 9'#10'    doy = (153 * mp + 2) / 5 + @day - 1'#10'    doe = yoe * 365 + yoe / 4 - yoe / 100 + doy'#10'    days = era * 146097 + doe - 719468'#10'    days * 86400 + @hour * 3600 + @min * 60 + @sec'#10'  end'#10'  def to_f'#10'    @ms / 1000.0'#10'  end'#10'  def -(o',
    ')'#10'    return (@ms - o.__ms) / 1000.0 if o.is_a?(Time)'#10'    Time.at(to_f - o)'#10'  end'#10'  def +(s)'#10'    Time.at(to_f + s)'#10'  end'#10'  def __ms'#10'    @ms'#10'  end'#10'  def <=>(o)'#10'    @ms <=> o.__ms'#10'  end'#10'  def ==(o)'#10'    o.is_a?(Time) && @ms == o.__ms'#10'  end'#10'  def strftim',
    'e(fmt)'#10'    days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]'#10'    months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]'#10'    r = +""'#10'    i',
    ' = 0'#10'    while i < fmt.size'#10'      c = fmt[i]'#10'      if c == "%" && i + 1 < fmt.size'#10'        d = fmt[i + 1]'#10'        i += 2'#10'        case d'#10'        when "Y" then r << @year.to_s'#10'        when "y" then r << format("%02d", @year % 100)'#10'        when "m" then',
    ' r << format("%02d", @month)'#10'        when "d" then r << format("%02d", @day)'#10'        when "e" then r << format("%2d", @day)'#10'        when "H" then r << format("%02d", @hour)'#10'        when "I" then r << format("%02d", (@hour % 12 == 0 ? 12 : @hour % 12)',
    ')'#10'        when "M" then r << format("%02d", @min)'#10'        when "S" then r << format("%02d", @sec)'#10'        when "L" then r << format("%03d", (@frac * 1000).to_i)'#10'        when "p" then r << (@hour < 12 ? "AM" : "PM")'#10'        when "A" then r << days[wda',
    'y]'#10'        when "a" then r << days[wday][0, 3]'#10'        when "B" then r << months[@month - 1]'#10'        when "b" then r << months[@month - 1][0, 3]'#10'        when "j" then r << format("%03d", yday)'#10'        when "F" then r << format("%04d-%02d-%02d", @year',
    ', @month, @day)'#10'        when "T" then r << format("%02d:%02d:%02d", @hour, @min, @sec)'#10'        when "D" then r << format("%02d/%02d/%02d", @month, @day, @year % 100)'#10'        when "s" then r << to_i.to_s'#10'        when "%" then r << "%"'#10'        else r <',
    '< "%" << d'#10'        end'#10'      else'#10'        r << c'#10'        i += 1'#10'      end'#10'    end'#10'    r'#10'  end'#10'  def to_s'#10'    strftime("%Y-%m-%d %H:%M:%S +0000")'#10'  end'#10'  def inspect'#10'    to_s'#10'  end'#10'  def to_a'#10'    [@sec, @min, @hour, @day, @month, @year, wday, yday, fa',
    'lse, "UTC"]'#10'  end'#10'end'#10#10'class Struct'#10'  def self.new(*fields, &blk)'#10'    if self == Struct'#10'      keyword_init = false'#10'      if fields[-1].is_a?(Hash)'#10'        keyword_init = fields.pop[:keyword_init]'#10'      end'#10'      fields.shift if fields[0].is_a?(String',
    ')'#10'      c = Class.new(Struct)'#10'      c.instance_variable_set(:@__fields, fields)'#10'      c.instance_variable_set(:@__kw, keyword_init)'#10'      fields.each { |f| c.attr_accessor(f) }'#10'      c.class_eval(&blk) if blk'#10'      return c'#10'    end'#10'    o = allocate'#10' ',
    '   o.send(:initialize, *fields)'#10'    o'#10'  end'#10'  def self.members'#10'    c = self'#10'    while c'#10'      f = c.instance_variable_get(:@__fields)'#10'      return f if f'#10'      c = c.superclass'#10'    end'#10'    []'#10'  end'#10'  def self.__kw'#10'    c = self'#10'    while c'#10'      f = c',
    '.instance_variable_get(:@__fields)'#10'      return c.instance_variable_get(:@__kw) if f'#10'      c = c.superclass'#10'    end'#10'    false'#10'  end'#10'  def self.[](*a)'#10'    new(*a)'#10'  end'#10'  def initialize(*args)'#10'    ms = self.class.members'#10'    if (self.class.__kw || (ar',
    'gs.size == 1 && args[0].is_a?(Hash) && ms.size > 1)) && args[0].is_a?(Hash)'#10'      h = args[0]'#10'      ms.each { |m| instance_variable_set("@#{m}", h[m]) }'#10'    else'#10'      raise ArgumentError, "struct size differs" if args.size > ms.size'#10'      ms.each_wi',
    'th_index { |m, i| instance_variable_set("@#{m}", args[i]) }'#10'    end'#10'  end'#10'  def members'#10'    self.class.members'#10'  end'#10'  def to_a'#10'    members.map { |m| instance_variable_get("@#{m}") }'#10'  end'#10'  def deconstruct'#10'    to_a'#10'  end'#10'  def values'#10'    to_a'#10'  end'#10,
    '  def to_h(&blk)'#10'    h = {}'#10'    members.each { |m| h[m] = instance_variable_get("@#{m}") }'#10'    blk ? h.to_h(&blk) : h'#10'  end'#10'  def deconstruct_keys(k)'#10'    to_h'#10'  end'#10'  def [](k)'#10'    k = members[k] if k.is_a?(Integer)'#10'    instance_variable_get("@#{k}")',
    #10'  end'#10'  def []=(k, v)'#10'    k = members[k] if k.is_a?(Integer)'#10'    instance_variable_set("@#{k}", v)'#10'  end'#10'  def each(&blk)'#10'    to_a.each(&blk)'#10'    self'#10'  end'#10'  def each_pair(&blk)'#10'    members.each { |m| blk.call(m, self[m]) }'#10'    self'#10'  end'#10'  def ==(',
    'o)'#10'    o.class == self.class && o.to_a == to_a'#10'  end'#10'  def eql?(o)'#10'    self == o'#10'  end'#10'  def hash'#10'    to_a.hash'#10'  end'#10'  def dig(k, *rest)'#10'    v = self[k]'#10'    return v if rest.empty? || v.nil?'#10'    v.dig(*rest)'#10'  end'#10'  def to_s'#10'    nm = self.class.name',
    #10'    s = nm ? "#<struct #{nm} " : "#<struct "'#10'    s << members.map { |m| "#{m}=#{self[m].inspect}" }.join(", ")'#10'    s << ">"'#10'  end'#10'  def inspect'#10'    to_s'#10'  end'#10'end'#10#10'class Set'#10'  include Enumerable'#10'  def initialize(items = nil)'#10'    @h = {}'#10'    items.ea',
    'ch { |x| @h[x] = true } if items'#10'  end'#10'  def self.[](*a)'#10'    new(a)'#10'  end'#10'  def add(x)'#10'    @h[x] = true'#10'    self'#10'  end'#10'  def <<(x)'#10'    add(x)'#10'  end'#10'  def add?(x)'#10'    return nil if @h.key?(x)'#10'    add(x)'#10'  end'#10'  def delete(x)'#10'    @h.delete(x)'#10'    self'#10,
    '  end'#10'  def include?(x)'#10'    @h.key?(x)'#10'  end'#10'  def member?(x)'#10'    @h.key?(x)'#10'  end'#10'  def ===(x)'#10'    @h.key?(x)'#10'  end'#10'  def size'#10'    @h.size'#10'  end'#10'  def length'#10'    @h.size'#10'  end'#10'  def count(*a, &b)'#10'    return size if a.empty? && b.nil?'#10'    super'#10'  end',
    #10'  def empty?'#10'    @h.empty?'#10'  end'#10'  def each(&blk)'#10'    @h.each_key(&blk)'#10'    self'#10'  end'#10'  def to_a'#10'    @h.keys'#10'  end'#10'  def dup'#10'    Set.new(to_a)'#10'  end'#10'  def |(o)'#10'    Set.new(to_a + o.to_a)'#10'  end'#10'  def union(o)'#10'    self | o'#10'  end'#10'  def +(o)'#10'    self |',
    ' o'#10'  end'#10'  def &(o)'#10'    Set.new(to_a.select { |x| o.include?(x) })'#10'  end'#10'  def intersection(o)'#10'    self & o'#10'  end'#10'  def -(o)'#10'    Set.new(to_a.reject { |x| o.include?(x) })'#10'  end'#10'  def difference(o)'#10'    self - o'#10'  end'#10'  def ^(o)'#10'    (self | o) - (self',
    ' & o)'#10'  end'#10'  def subset?(o)'#10'    all? { |x| o.include?(x) }'#10'  end'#10'  def <=(o)'#10'    subset?(o)'#10'  end'#10'  def superset?(o)'#10'    o.all? { |x| include?(x) }'#10'  end'#10'  def >=(o)'#10'    superset?(o)'#10'  end'#10'  def disjoint?(o)'#10'    none? { |x| o.include?(x) }'#10'  end'#10'  d',
    'ef intersect?(o)'#10'    !disjoint?(o)'#10'  end'#10'  def ==(o)'#10'    o.is_a?(Set) && size == o.size && subset?(o)'#10'  end'#10'  def merge(e)'#10'    e.each { |x| add(x) }'#10'    self'#10'  end'#10'  def to_set'#10'    self'#10'  end'#10'  def hash'#10'    to_a.map(&:hash).sort.hash'#10'  end'#10'  def eql?',
    '(o)'#10'    self == o'#10'  end'#10'  def freeze'#10'    self'#10'  end'#10'  def inspect'#10'    "#<Set: {" + to_a.map(&:inspect).join(", ") + "}>"'#10'  end'#10'  def to_s'#10'    inspect'#10'  end'#10'end'#10#10'class Random'#10'  def initialize(seed = nil)'#10'    srand(seed) if seed'#10'  end'#10'  def rand(*a)'#10'  ',
    '  Kernel.rand(*a)'#10'  end'#10'  def self.rand(*a)'#10'    Kernel.rand(*a)'#10'  end'#10'  def self.new_seed'#10'    __ticks'#10'  end'#10'end'#10#10'module Kernel'#10'  def self.rand(*a)'#10'    $__main.__send__(:rand, *a)'#10'  end'#10'  def self.format(*a)'#10'    $__main.__send__(:format, *a)'#10'  end'#10'  d',
    'ef self.puts(*a)'#10'    $__main.__send__(:puts, *a)'#10'  end'#10'end'#10#10'class Object'#10'  def __rand_range(r)'#10'    b = r.begin'#10'    e = r.end'#10'    if b.is_a?(Float) || e.is_a?(Float)'#10'      return b + rand * (e - b)'#10'    end'#10'    e -= 1 if r.exclude_end?'#10'    b + rand(e -',
    ' b + 1)'#10'  end'#10'end'#10#10'module Math'#10'  def self.gamma(x)'#10'    return (1..(x.to_i - 1)).inject(1, :*).to_f if x == x.to_i && x > 0 && x < 30'#10'    g = 7'#10'    c = [0.99999999999980993, 676.5203681218851, -1259.1392167224028, 771.32342877765313, -176.615029162140',
    '59, 12.507343278686905, -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7]'#10'    return Math::PI / (Math.sin(Math::PI * x) * gamma(1 - x)) if x < 0.5'#10'    x -= 1'#10'    a = c[0]'#10'    t = x + g + 0.5'#10'    i = 1'#10'    while i < g + 2'#10'      a += ',
    'c[i] / (x + i)'#10'      i += 1'#10'    end'#10'    Math.sqrt(2 * Math::PI) * t ** (x + 0.5) * Math.exp(-t) * a'#10'  end'#10'end'#10#10'module ObjectSpace'#10'  def self.each_object(*a)'#10'    0'#10'  end'#10'  def self.garbage_collect'#10'    nil'#10'  end'#10'end'#10#10'$PROGRAM_NAME = $0'#10#10,
    #10'# ---------------- demande 372 (gwbasic.rb de corail-Red) ----------------'#10'# Repertoires, fichiers, commandes, pack et unpack. Les gardes'#10'# "if __lazy(:nom...)" ne produisent leur corps que si un des noms sert.'#10#10'if __lazy(:pack, :unpack, :unpack1)'#10,
    'class Object'#10'  def __pack_items(fmt)'#10'    r = []'#10'    s = fmt.to_s'#10'    i = 0'#10'    while i < s.size'#10'      c = s[i]'#10'      i += 1'#10'      next if c == " " || c == "\n" || c == "\t"'#10'      while i < s.size && "_!<>".include?(s[i])'#10,
    '        c += ">" if s[i] == ">"'#10'        i += 1'#10'      end'#10'      n = 1'#10'      if i < s.size && s[i] == "*"'#10'        n = :all'#10'        i += 1'#10'      elsif i < s.size && s[i] >= "0" && s[i] <= "9"'#10'        n = 0'#10,
    '        while i < s.size && s[i] >= "0" && s[i] <= "9"'#10'          n = n * 10 + s[i].to_i'#10'          i += 1'#10'        end'#10'      end'#10'      r << [c, n]'#10'    end'#10'    r'#10'  end'#10'  def __pack_width(c)'#10'    case c[0]'#10'    when "C", "c" then 1'#10,
    '    when "S", "s", "v", "n" then 2'#10'    when "L", "l", "V", "N", "e", "f", "F", "g" then 4'#10'    when "Q", "q", "J", "j", "E", "d", "D", "G" then 8'#10'    else 0'#10'    end'#10'  end'#10'end'#10#10'class Array'#10'  def pack(fmt)'#10'    out = "".b'#10'    i = 0'#10,
    '    __pack_items(fmt).each do |c, n|'#10'      k = c[0]'#10'      if k == "a" || k == "A" || k == "Z"'#10'        s = self[i].to_s'#10'        i += 1'#10'        if n == :all'#10'          out << s'#10'          out << "\0" if k == "Z"'#10'        else'#10'          t = s[0, n] || ""'#10,
    '          out << t << (k == "A" ? " " : "\0") * (n - t.size)'#10'        end'#10'      elsif k == "x"'#10'        out << "\0" * (n == :all ? 0 : n)'#10'      elsif k == "U"'#10'        (n == :all ? size - i : n).times do'#10'          out << __utf8(self[i].to_i)'#10,
    '          i += 1'#10'        end'#10'      elsif k == "H" || k == "h"'#10'        s = self[i].to_s'#10'        i += 1'#10'        s = s[0, n] if n != :all'#10'        j = 0'#10'        while j < s.size'#10'          a = s[j].to_i(16)'#10,
    '          b = j + 1 < s.size ? s[j + 1].to_i(16) : 0'#10'          out << (k == "H" ? a * 16 + b : b * 16 + a).chr'#10'          j += 2'#10'        end'#10'      elsif k == "m"'#10'        out << [self[i].to_s].__base64(n == 0)'#10'        i += 1'#10'      else'#10,
    '        w = __pack_width(c)'#10'        raise ArgumentError, "unknown pack directive ''#{k}'' in ''#{fmt}''" if w == 0'#10'        (n == :all ? size - i : n).times do'#10'          v = self[i]'#10'          raise ArgumentError, "too few arguments" if i >= size'#10,
    '          i += 1'#10'          if "eEfFdDgG".include?(k)'#10'            b = __fpack(v.to_f, w)'#10'            b = b.reverse if k == "g" || k == "G"'#10'          else'#10'            v = v.to_i'#10'            b = "".b'#10'            w.times do'#10,
    '              b << (v % 256).chr'#10'              v = v.div(256)'#10'            end'#10'            b = b.reverse if k == "n" || k == "N" || c.end_with?(">")'#10'          end'#10'          out << b'#10'        end'#10'      end'#10'    end'#10'    out'#10'  end'#10'  def __utf8(c)'#10,
    '    return c.chr if c < 128'#10'    return (192 | (c >> 6)).chr + (128 | (c & 63)).chr if c < 2048'#10'    return (224 | (c >> 12)).chr + (128 | ((c >> 6) & 63)).chr + (128 | (c & 63)).chr if c < 65536'#10,
    '    (240 | (c >> 18)).chr + (128 | ((c >> 12) & 63)).chr + (128 | ((c >> 6) & 63)).chr + (128 | (c & 63)).chr'#10'  end'#10'  def __base64(strict)'#10'    t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"'#10'    s = self[0].bytes'#10'    r = "".b'#10,
    '    i = 0'#10'    col = 0'#10'    while i < s.size'#10'      a = s[i]'#10'      b = s[i + 1] || 0'#10'      c = s[i + 2] || 0'#10'      x = (a << 16) | (b << 8) | c'#10'      r << t[(x >> 18) & 63] << t[(x >> 12) & 63]'#10'      r << (i + 1 < s.size ? t[(x >> 6) & 63] : "=")'#10,
    '      r << (i + 2 < s.size ? t[x & 63] : "=")'#10'      i += 3'#10'      col += 4'#10'      if !strict && col >= 60'#10'        r << "\n"'#10'        col = 0'#10'      end'#10'    end'#10'    r << "\n" if !strict && col > 0'#10'    r'#10'  end'#10'end'#10#10'class String'#10'  def unpack(fmt)'#10,
    '    r = []'#10'    o = 0'#10'    __pack_items(fmt).each do |c, n|'#10'      k = c[0]'#10'      if k == "a" || k == "A" || k == "Z"'#10'        m = n == :all ? size - o : n'#10'        s = self[o, m] || ""'#10'        o += m'#10'        if k == "Z"'#10'          j = s.index("\0")'#10,
    '          s = s[0, j] if j'#10'        elsif k == "A"'#10'          s = s.sub(/[ \0]+\z/, "")'#10'        end'#10'        r << s'#10'      elsif k == "x"'#10'        o += (n == :all ? 0 : n)'#10'      elsif k == "U"'#10'        cs = self[o, size - o].unpack_utf8'#10,
    '        cs = cs[0, n] if n != :all'#10'        r.concat(cs)'#10'        o = size'#10'      elsif k == "H" || k == "h"'#10'        m = n == :all ? (size - o) * 2 : n'#10'        s = "".b'#10'        while m > 0 && o < size'#10'          b = getbyte(o)'#10,
    '          hi = (b >> 4).to_s(16)'#10'          lo = (b & 15).to_s(16)'#10'          s << (k == "H" ? hi : lo)'#10'          s << (k == "H" ? lo : hi) if m > 1'#10'          m -= 2'#10'          o += 1'#10'        end'#10'        r << s'#10'      elsif k == "m"'#10,
    '        r << __unbase64(self[o, size - o])'#10'        o = size'#10'      else'#10'        w = __pack_width(c)'#10'        raise ArgumentError, "unknown unpack directive ''#{k}'' in ''#{fmt}''" if w == 0'#10'        m = n == :all ? (size - o) / w : n'#10'        m.times do'#10,
    '          if o + w > size'#10'            r << nil'#10'          elsif "eEfFdDgG".include?(k)'#10'            b = self[o, w]'#10'            b = b.reverse if k == "g" || k == "G"'#10'            r << b.__funpack(0, w)'#10'          else'#10'            v = 0'#10,
    '            if k == "n" || k == "N" || c.end_with?(">")'#10'              w.times { |j| v = v * 256 + getbyte(o + j) }'#10'            else'#10'              (w - 1).downto(0) { |j| v = v * 256 + getbyte(o + j) }'#10'            end'#10,
    '            v -= 2 ** (8 * w) if "cslqj".include?(k) && v >= 2 ** (8 * w - 1)'#10'            r << v'#10'          end'#10'          o += w'#10'        end'#10'      end'#10'    end'#10'    r'#10'  end'#10'  def unpack1(fmt)'#10'    unpack(fmt)[0]'#10'  end'#10'  def unpack_utf8'#10'    r = []'#10,
    '    i = 0'#10'    while i < size'#10'      b = getbyte(i)'#10'      if b < 128 || i + 1 >= size'#10'        r << b'#10'        i += 1'#10'      elsif b < 224'#10'        r << (((b & 31) << 6) | (getbyte(i + 1) & 63))'#10'        i += 2'#10'      elsif b < 240'#10,
    '        r << (((b & 15) << 12) | ((getbyte(i + 1) & 63) << 6) | (getbyte(i + 2).to_i & 63))'#10'        i += 3'#10'      else'#10'        r << (((b & 7) << 18) | ((getbyte(i + 1) & 63) << 12) | ((getbyte(i + 2).to_i & 63) << 6) | (getbyte(i + 3).to_i & 63))'#10,
    '        i += 4'#10'      end'#10'    end'#10'    r'#10'  end'#10'  def __unbase64(s)'#10'    t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"'#10'    r = "".b'#10'    x = 0'#10'    n = 0'#10'    s.each_char do |ch|'#10'      v = t.index(ch)'#10'      next if v.nil?'#10,
    '      x = (x << 6) | v'#10'      n += 6'#10'      if n >= 8'#10'        n -= 8'#10'        r << ((x >> n) & 255).chr'#10'      end'#10'    end'#10'    r'#10'  end'#10'end'#10'end'#10#10'if __lazy(:system, :trap, :popen)'#10'module Kernel'#10'  def system(*cmd, **kw)'#10'    r = __system_run(cmd, kw)'#10,
    '    r.nil? ? nil : r == 0'#10'  end'#10'  # ligne de commande (avec > et 2> pour out: et err:) ; rend le code de'#10'  # sortie, ou nil si l''interpreteur n''a pas pu etre lance'#10'  def __system_run(cmd, kw)'#10'    cmd = cmd.reject { |a| a.is_a?(Hash) }'#10,
    '    # forme tableau (sans interpreteur) : programme introuvable -> nil'#10'    return nil if (cmd.size > 1 || kw[:__ary]) && !__which(cmd[0].to_s)'#10'    c = cmd.map { |a| s = a.to_s; s.include?(" ") ? "\"#{s}\"" : s }.join(" ")'#10,
    '    c = cmd[0].to_s if cmd.size == 1'#10'    c = "#{c} >#{kw[:out]}" if kw[:out].is_a?(String)'#10'    c = "#{c} 2>#{kw[:err]}" if kw[:err].is_a?(String)'#10'    STDOUT.flush'#10'    if __platform == "i386-linux"'#10'      r = File.__system("/bin/sh", c)'#10'    else'#10,
    '      sh = ENV["COMSPEC"] || ENV["OS2_SHELL"]'#10'      sh = __platform == "i386-mswin32" ? "cmd.exe" : "CMD.EXE" if sh.nil? || sh.empty?'#10'      r = File.__system(sh, "/C #{c}")'#10'    end'#10'    r < 0 ? nil : r'#10'  end'#10,
    '  # programme dans PATH (OS/2, Windows, MS-DOS : .EXE .COM .CMD .BAT)'#10'  def __which(prog)'#10'    return true if __platform == "i386-linux"'#10'    ext = File.extname(prog).empty? ? ["", ".EXE", ".COM", ".CMD", ".BAT"] : [""]'#10,
    '    dirs = prog.include?("/") || prog.include?("\\") || prog.include?(":") ? [""] : ["."] + ENV["PATH"].to_s.split(";")'#10'    dirs.each do |d|'#10'      d = d.sub(%r{[/\\]+\z}, "")'#10'      ext.each do |e|'#10'        n = d.empty? ? prog + e : "#{d}/#{prog}#{e}"'#10,
    '        return true if File.file?(n)'#10'      end'#10'    end'#10'    false'#10'  end'#10'  def trap(sig, cmd = nil, &blk)'#10'    Signal.trap(sig, cmd, &blk)'#10'  end'#10'end'#10'end'#10#10'module Signal'#10'  # aucun signal n''est transmis au programme (Ctrl+C l''arrete)'#10,
    '  def self.trap(sig, cmd = nil, &blk)'#10'    "DEFAULT"'#10'  end'#10'  def self.list'#10'    { "EXIT" => 0, "HUP" => 1, "INT" => 2, "QUIT" => 3, "KILL" => 9, "TERM" => 15 }'#10'  end'#10'end'#10#10'module Gem'#10'  def self.win_platform?'#10'    __platform != "i386-linux"'#10'  end'#10'end'#10#10,
    'if __lazy(:popen)'#10'class IO'#10'  def __crlf'#10'    @buf = @buf.gsub("\r\n", "\n")'#10'    self'#10'  end'#10'  def self.popen(cmd, mode = "r", **kw, &blk)'#10'    raise NotImplementedError, "IO.popen : seule la lecture est prise en charge" if mode.to_s.include?("w")'#10,
    '    if cmd.is_a?(Array)'#10'      kw = kw.merge(__ary: true)'#10'    else'#10'      cmd = [cmd]'#10'    end'#10'    t = (ENV["TMP"] || ENV["TEMP"] || ".").to_s.sub(%r{[/\\]+\z}, "")'#10'    t = "#{t}/RBPOPEN.TMP"'#10'    r = __system_run(cmd, kw.merge(out: t))'#10,
    '    raise Errno::ENOENT.new("No such file or directory - #{cmd.join('' '')}") if r.nil?'#10'    f = File.__open(t, 0)'#10'    raise Errno::ENOENT.new("No such file or directory - #{cmd.join('' '')}") if f.nil?'#10'    File.delete(t)'#10'    f.__memfile'#10,
    '    # mode texte : fins de ligne CR LF ramenees a LF (comme Ruby sous Windows)'#10'    f.__crlf unless mode.to_s.include?("b") || __platform == "i386-linux"'#10'    return f unless blk'#10'    begin'#10'      blk.call(f)'#10'    ensure'#10'      f.close'#10'    end'#10'  end'#10'end'#10,
    'end'#10#10'if __lazy(:__io_select)'#10'class IO'#10'  # approximation : l''entree est toujours consideree comme prete'#10'  def self.select(r, w = nil, e = nil, t = nil)'#10'    [r ? r.dup : [], w ? w.dup : [], []]'#10'  end'#10'end'#10'end'#10#10,
    'if __lazy(:binread, :binwrite, :rename, :writable?, :readable?, :zero?, :size?, :__err)'#10'class File'#10'  def self.__err(op, name)'#10'    n = name.to_s'#10'    return Errno::EISDIR.new("Is a directory @ #{op} - #{n}") if File.directory?(n)'#10,
    '    return Errno::EACCES.new("Permission denied @ #{op} - #{n}") if File.exist?(n)'#10'    Errno::ENOENT.new("No such file or directory @ #{op} - #{n}")'#10'  end'#10'  def self.binread(name, len = nil, ofs = 0)'#10'    s = File.__readall(name.to_s)'#10,
    '    raise Errno::ENOENT.new("No such file or directory @ rb_sysopen - #{name}") if s.nil?'#10'    s = s[ofs, len || s.size] || "" if len || ofs != 0'#10'    s'#10'  end'#10'  def self.binwrite(name, data, ofs = nil)'#10'    f = File.__sysopen(name.to_s, 1, 576)'#10,
    '    raise File.__err("rb_sysopen", name) if f.nil?'#10'    f.write(data)'#10'    f.close'#10'    data.to_s.size'#10'  end'#10'  def self.rename(a, b)'#10'    raise File.__err("rb_file_s_rename", a) if File.__rename(a.to_s, b.to_s) != 0'#10'    0'#10'  end'#10,
    '  # un repertoire ("." ou "D:/" par exemple) dont les attributs ne sont'#10'  # pas lisibles est considere comme inscriptible'#10'  def self.writable?(name)'#10'    a = File.__attr(name.to_s)'#10'    a = 16 if a < 0 && File.directory?(name)'#10,
    '    a >= 0 && (a & 1) == 0'#10'  end'#10'  def self.readable?(name)'#10'    File.__attr(name.to_s) >= 0 || File.directory?(name)'#10'  end'#10'  def self.zero?(name)'#10'    File.file?(name) && File.size(name) == 0'#10'  end'#10'  def self.size?(name)'#10,
    '    return nil unless File.file?(name)'#10'    n = File.size(name)'#10'    n == 0 ? nil : n'#10'  end'#10'end'#10'end'#10#10,
    'if __lazy(:__io_ext, :RDONLY, :WRONLY, :RDWR, :CREAT, :TRUNC, :EXCL, :APPEND, :seek, :pos, :tell, :rewind, :readpartial, :getc, :readchar, :readbyte, :each_byte, :sysread, :syswrite, :stat)'#10'class File'#10,
    '  def self.open(name, mode = "r", perm = nil, **kw, &blk)'#10'    f = File.__open_ext(name.to_s, mode)'#10'    return f unless blk'#10'    begin'#10'      blk.call(f)'#10'    ensure'#10'      f.close'#10'    end'#10'  end'#10'  def self.new(name, mode = "r", perm = nil, **kw)'#10,
    '    File.__open_ext(name.to_s, mode)'#10'  end'#10'  # mode entier (File::RDWR | File::CREAT...) ou "r", "w", "a", "r+"...'#10'  def self.__open_ext(name, mode)'#10'    if mode.is_a?(Integer)'#10'      acc = mode & 3'#10'      fl = mode - acc'#10'    else'#10'      m = mode.to_s'#10,
    '      plus = m.include?("+")'#10'      if m.include?("w")'#10'        acc = plus ? 2 : 1'#10'        fl = 576'#10'      elsif m.include?("a")'#10'        acc = plus ? 2 : 1'#10'        fl = 1088'#10'      elsif plus'#10'        acc = 2'#10'        fl = 0'#10'      else'#10,
    '        f = File.__open(name, 0)'#10'        raise File.__err("rb_sysopen", name) if f.nil?'#10'        return f.__memfile'#10'      end'#10'    end'#10'    raise File.__err("rb_sysopen", name) if File.directory?(name)'#10'    f = File.__sysopen(name, acc, fl)'#10,
    '    if f.nil?'#10'      raise Errno::EEXIST.new("File exists @ rb_sysopen - #{name}") if (fl & 128) != 0 && File.exist?(name)'#10'      raise File.__err("rb_sysopen", name)'#10'    end'#10'    f'#10'  end'#10'  def self.stat(name)'#10,
    '    raise File.__err("rb_file_s_stat", name) unless File.exist?(name)'#10'    d = File.directory?(name)'#10'    File::Stat.new(d ? 0 : File.size(name), d)'#10'  end'#10'  class Stat'#10'    def initialize(size, dir)'#10'      @size = size'#10'      @dir = dir'#10'    end'#10,
    '    def size'#10'      @size'#10'    end'#10'    def size?'#10'      @size == 0 ? nil : @size'#10'    end'#10'    def zero?'#10'      @size == 0'#10'    end'#10'    def directory?'#10'      @dir'#10'    end'#10'    def file?'#10'      !@dir'#10'    end'#10'  end'#10'end'#10#10'class IO'#10'  SEEK_SET = 0'#10'  SEEK_CUR = 1'#10,
    '  SEEK_END = 2'#10'  def read(n = nil, buf = nil)'#10'    s = n.nil? ? __read_all : __readn(n.to_i)'#10'    buf.replace(s || "") if buf'#10'    s'#10'  end'#10'  def sysread(n, buf = nil)'#10'    s = __readn(n.to_i)'#10'    raise EOFError, "end of file reached" if s.nil?'#10,
    '    buf.replace(s) if buf'#10'    s'#10'  end'#10'  def readpartial(n, buf = nil)'#10'    s = __readpart(n.to_i)'#10'    raise EOFError, "end of file reached" if s.nil?'#10'    buf.replace(s) if buf'#10'    s'#10'  end'#10'  def syswrite(s)'#10'    write(s)'#10'  end'#10'  def getc'#10'    __readn(1)'#10,
    '  end'#10'  def readchar'#10'    c = __readn(1)'#10'    raise EOFError, "end of file reached" if c.nil?'#10'    c'#10'  end'#10'  def getbyte'#10'    c = __readn(1)'#10'    c.nil? ? nil : c.getbyte(0)'#10'  end'#10'  def readbyte'#10'    readchar.getbyte(0)'#10'  end'#10'  def each_byte(&blk)'#10,
    '    while (c = __readn(1))'#10'      blk.call(c.getbyte(0))'#10'    end'#10'    self'#10'  end'#10'  def seek(off, whence = 0)'#10'    w = whence'#10'    w = { SET: 0, CUR: 1, END: 2 }[whence] if whence.is_a?(Symbol)'#10,
    '    raise Errno::EINVAL.new("Invalid argument - #{@path}") if __seek(off.to_i, w.to_i) < 0'#10'    0'#10'  end'#10'  def pos'#10'    __seek(0, 1)'#10'  end'#10'  def tell'#10'    __seek(0, 1)'#10'  end'#10'  def pos=(n)'#10'    seek(n)'#10'    n'#10'  end'#10'  def rewind'#10'    seek(0)'#10'    0'#10'  end'#10,
    '  def eof?'#10'    return __eof_raw unless @sys'#10'    __seek(0, 1) >= __size'#10'  end'#10'  def eof'#10'    eof?'#10'  end'#10'  def gets(*a)'#10'    return __gets_raw unless @sys'#10'    s = nil'#10'    while (c = __readn(1))'#10'      s = "".b if s.nil?'#10'      s << c'#10,
    '      break if c == "\n"'#10'    end'#10'    s'#10'  end'#10'  def size'#10'    __size'#10'  end'#10'  def stat'#10'    File::Stat.new(__size, false)'#10'  end'#10'end'#10'end'#10#10'class Dir'#10'  def self.pwd'#10'    File.__getcwd'#10'  end'#10'  def self.getwd'#10'    File.__getcwd'#10'  end'#10,
    '  def self.chdir(d = "/", &blk)'#10'    unless blk'#10'      Dir.__cd(d)'#10'      return 0'#10'    end'#10'    old = File.__getcwd'#10'    Dir.__cd(d)'#10'    begin'#10'      blk.call(d)'#10'    ensure'#10'      Dir.__cd(old)'#10'    end'#10'  end'#10'  def self.__cd(d)'#10,
    '    return if File.__chdir(d.to_s) == 0'#10'    raise Errno::ENOTDIR.new("Not a directory @ dir_chdir0 - #{d}") if File.exist?(d.to_s)'#10'    raise Errno::ENOENT.new("No such file or directory @ dir_chdir0 - #{d}")'#10'  end'#10'  def self.mkdir(d, perm = nil)'#10,
    '    if File.__mkdir(d.to_s) != 0'#10'      raise Errno::EEXIST.new("File exists @ dir_s_mkdir - #{d}") if File.exist?(d.to_s)'#10'      raise Errno::ENOENT.new("No such file or directory @ dir_s_mkdir - #{d}")'#10'    end'#10'    0'#10'  end'#10'  def self.rmdir(d)'#10,
    '    if File.__rmdir(d.to_s) != 0'#10'      raise Errno::ENOENT.new("No such file or directory @ dir_s_rmdir - #{d}") unless File.exist?(d.to_s)'#10'      raise Errno::ENOTDIR.new("Not a directory @ dir_s_rmdir - #{d}") unless File.directory?(d.to_s)'#10,
    '      raise Errno::ENOTEMPTY.new("Directory not empty @ dir_s_rmdir - #{d}")'#10'    end'#10'    0'#10'  end'#10'  def self.delete(d)'#10'    Dir.rmdir(d)'#10'  end'#10'  def self.unlink(d)'#10'    Dir.rmdir(d)'#10'  end'#10'  def self.children(d)'#10'    r = File.__list(d.to_s)'#10,
    '    raise Errno::ENOENT.new("No such file or directory @ dir_initialize - #{d}") if r.nil?'#10'    r'#10'  end'#10'  def self.entries(d)'#10'    [".", ".."] + Dir.children(d)'#10'  end'#10'  def self.each_child(d, &blk)'#10'    Dir.children(d).each(&blk)'#10'  end'#10,
    '  def self.exist?(d)'#10'    File.directory?(d)'#10'  end'#10'  def self.empty?(d)'#10'    File.directory?(d) && Dir.children(d).empty?'#10'  end'#10'  # un seul niveau de jokers (* ?) dans le dernier element ; pas de **'#10'  def self.glob(pat, flags = 0, &blk)'#10'    r = []'#10,
    '    [pat].flatten.each do |p|'#10'      p = p.to_s'#10'      i = [p.rindex("/") || -1, p.rindex("\\") || -1].max'#10'      dir = i < 0 ? "." : (i == 0 ? "/" : p[0, i])'#10'      mask = p[i + 1, p.size]'#10'      pre = i < 0 ? "" : p[0, i + 1]'#10,
    '      if mask.include?("*") || mask.include?("?")'#10'        re = Regexp.new("\\A" + Regexp.escape(mask).gsub("\\*", ".*").gsub("\\?", ".") + "\\z")'#10'        names = File.__list(dir) || []'#10,
    '        names.sort.each { |n| r << pre + n if n.match?(re) && (n[0] != "." || mask[0] == ".") }'#10'      elsif File.exist?(p)'#10'        r << p'#10'      end'#10'    end'#10'    r.each(&blk) if blk'#10'    r'#10'  end'#10'  def self.[](*p)'#10'    Dir.glob(p)'#10'  end'#10'end'#10);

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
{ valeurs de 32 bits pas encore empilees (au plus 2) : 1 immediat,
  2 variable locale ss:[bp+d], 3 zone a zero ds:[d] ; la derniere est
  le sommet de la pile d'evaluation }
Var
  PdN : LongInt;
  PdK, PdV : Array[0..1] Of LongInt;

Procedure PushI32(V : LongInt); Forward;

Procedure Flush86;
Var I : LongInt;
Begin
  I := 0;
  While I < PdN Do
  Begin
    Case PdK[I] Of
      1 : PushI32(PdV[I]);
      2 : Begin PshM(SG_SS, BA_BP, PdV[I] + 2); PshM(SG_SS, BA_BP, PdV[I]); End;
    Else
      PshM(SG_DS, BA_ABS, PdV[I] + 2); PshM(SG_DS, BA_ABS, PdV[I]);
    End;
    Inc(I);
  End;
  PdN := 0;
End;

Procedure PdAdd(K, V : LongInt);
Begin
  If PdN >= 2 Then
  Begin
    { la plus ancienne part sur la pile }
    PdN := 1;
    Flush86;
    PdN := 1; PdK[0] := PdK[1]; PdV[0] := PdV[1];
  End;
  PdK[PdN] := K; PdV[PdN] := V;
  Inc(PdN);
End;

Procedure Push32(Lo, Hi : LongInt);
Begin
  If PdN > 0 Then Flush86;
  Psh(Hi); Psh(Lo);
End;

Procedure Pop32(Lo, Hi : LongInt);
Var K, V : LongInt;
Begin
  If PdN = 0 Then Begin Pp(Lo); Pp(Hi); Exit; End;
  Dec(PdN);
  K := PdK[PdN]; V := PdV[PdN];
  Case K Of
    1 :
      Begin
        If V And $FFFF = 0 Then Xor0(Lo) Else MovI16(Lo, V And $FFFF);
        If (V Shr 16) And $FFFF = 0 Then Xor0(Hi) Else MovI16(Hi, (V Shr 16) And $FFFF);
      End;
    2 : Begin OpX($8B, Lo, SG_SS, BA_BP, V); OpX($8B, Hi, SG_SS, BA_BP, V + 2); End;
  Else
    OpX($8B, Lo, SG_DS, BA_ABS, V); OpX($8B, Hi, SG_DS, BA_ABS, V + 2);
  End;
End;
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

Function Mem4(M : LongInt) : Boolean;
Begin
  Mem4 := Not (M In [M_I1, M_U1, M_I2, M_U2, M_I8, M_R8, M_R4, M_ST]);
End;

Procedure GenIR86(Var I : TIR);
Var N, K, F, Sz, L1, Sg : LongInt; Pend : Boolean;
Begin
  { valeurs differees : seules ces instructions savent les consommer }
  Case I.Op Of
    IR_PUSHI : Pend := True;
    IR_LDLOC, IR_LDBSS, IR_STLOC, IR_STBSS : Pend := Mem4(I.B);
    IR_JT, IR_JF, IR_LINE, IR_NOP : Pend := True;
    IR_JCMP : Pend := I.C In [OK_I4, OK_U4];
    IR_CMP : Pend := I.B In [OK_I4, OK_U4];
    IR_BIN : Pend := (I.B In [OK_I4, OK_U4]) And Not ((I.A = BO_MUL) And (I.C <> 0));
    IR_POP : Pend := I.A = 4;
    IR_LDIND : Pend := (PdN > 0) And (PdK[PdN - 1] = 2);
  Else
    Pend := False;
  End;
  If Not IROpt Then Pend := False;
  If Not Pend Then Flush86;
  Case I.Op Of
    IR_PUSHI : Begin PdAdd(1, I.A); Exit; End;
    IR_LDLOC : If Mem4(I.B) Then Begin PdAdd(2, I.A); Exit; End;
    IR_LDBSS : If Mem4(I.B) Then Begin PdAdd(3, I.A); Exit; End;
    IR_POP : If (I.A = 4) And (PdN > 0) Then Begin Dec(PdN); Exit; End;
    IR_STLOC, IR_STBSS :
      If Mem4(I.B) And (PdN > 0) Then
      Begin
        If I.Op = IR_STLOC Then Begin Sg := SG_SS; K := BA_BP; End Else Begin Sg := SG_DS; K := BA_ABS; End;
        If PdK[PdN - 1] = 1 Then
        Begin
          F := PdV[PdN - 1];
          OpX($C7, 0, Sg, K, I.A); CW(F And $FFFF);
          OpX($C7, 0, Sg, K, I.A + 2); CW((F Shr 16) And $FFFF);
          Dec(PdN);
        End
        Else
        Begin
          Pop32(A_AX, A_DX);
          OpX($89, A_AX, Sg, K, I.A); OpX($89, A_DX, Sg, K, I.A + 2);
        End;
        Exit;
      End;
    IR_LDIND :
      If Pend Then
      Begin
        Dec(PdN);
        F := PdV[PdN];
        Flush86;
        OpX($C4, A_BX, SG_SS, BA_BP, F);          { les bx, [bp+d] }
        LoadMem86(SG_ES, BA_BX, I.A, I.B, I.C);
        Exit;
      End;
  End;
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
        { coprocesseur : exceptions masquees, precision de 53 bits }
        CB($DB); CB($E3);                         { fninit }
        OpZ($C7, 0, FpSWB); CW($027F);            { mov word [FpSWB], 027Fh }
        FOpM($D9, 5, SG_DS, BA_ABS, FpSWB);       { fldcw [FpSWB] }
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
  PdN := 0;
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
      If P^.Frame <= 8 Then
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
  If (NoLx <> '') And Opt.Verbose Then OutLine('RUBYC: importations absentes d''OS/2 :' + NoLx);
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

{ ==================================================================== }
{ Partie 5 - Production du code intermediaire (IR)                     }
{ ==================================================================== }
{ Representation des valeurs Ruby (mot de 32 bits, VALUE) :            }
{   entier (Fixnum)   (n shl 1) or 1, n dans [-2^30, 2^30[ ;           }
{   nil = 0, true = 2, false = 4 ;                                     }
{   symbole           (numero shl 2) or 2 (numero >= 2) ;              }
{   objet             pointeur (multiple de 4) : [classe][type]...     }
{ Une methode Ruby compilee est une fonction a quatre arguments        }
{ (self, argc, argv, bloc) ; un bloc recoit (proc, argc, argv, bloc).   }
{ La bibliotheque d'execution (partie 11) est ecrite dans un Ruby      }
{ "brut" : memes regles de syntaxe, mais les valeurs sont des mots de  }
{ la machine (entiers bruts, adresses) et les appels sont directs ;    }
{ elle fournit les classes de base (Object, Integer, String, Array,    }
{ Hash...) et l'envoi des messages (rb_send). Le prelude (partie 11    }
{ aussi) est du Ruby ordinaire compile avec le programme ; seules les  }
{ methodes dont le nom sert quelque part dans le programme sont        }
{ produites (elagage par les noms).                                    }
{ ==================================================================== }

Const
  QNIL = 0; QTRUE = 2; QFALSE = 4; QUNDEF = 6;
  TMP_MARK = $10000000;
  { sortes de fonctions }
  FC_MAIN = 1; FC_DEF = 2; FC_BLOCK = 3; FC_RAW = 4; FC_REG = 5;
  { disposition d'un objet Proc }
  PR_FN = 8; PR_ENV = 12; PR_SELF = 16; PR_MBLK = 20; PR_MTAG = 24; PR_TAG = 28;
  PR_FLAGS = 32;
  MAX_LOOP = 64; MAX_TRY = 64;

Var
  { symboles : nom -> numero }
  SymOf : PLongArr; SymOfCap : LongInt;
  SymName : PLongArr; SymCnt, SymNameCap : LongInt;
  { fonctions brutes : nom -> noeud (def) et fonction }
  RawNode, RawFn, RawConstV, ExtDll, ExtFun, GSlot, Used : PLongArr;
  RawCap1, RawCap2, RawCap3, RawCap4, RawCap5, GSlotCap, UsedCap : LongInt;
  RawConstDef : PByteArr; RawConstCap : LongInt;
  { litteraux de chaines deja ranges dans les donnees }
  StrData : PLongArr; StrDataCap : LongInt;
  { contexte de chaque fonction }
  FcKind, FcNode, FcScope, FcCref, FcMeth, FcDef, FcFile, FcSing : PLongArr;
  FcCap1, FcCap2, FcCap3, FcCap4, FcCap5, FcCap6, FcCap7, FcCap8 : LongInt;
  FnQueue : PLongArr; FnQHead, FnQCnt, FnQCap : LongInt;
  { directives de la bibliotheque : #!m Classe nom fonction }
  DirCls, DirName, DirFn, DirKind : PLongArr; DirCnt, DirCap1, DirCap2, DirCap3, DirCap4 : LongInt;
  { objets statiques (Float litteraux) dont la classe est posee au demarrage }
  StatObj : PLongArr; StatCnt, StatCap : LongInt;
  SymTabSlot, SymCntSlot, StatTabSlot, StatCntSlot, FileTabSlot, MainFn, RegFn : LongInt;
  RtAst, PreludeAst, UserAst, PreludeScope, UserScope : LongInt;

  { etat de la fonction en cours }
  G : Record
    Fn, Kind, Scope, FileNo : LongInt;
    Frame, RetSlot, SelfDisp, BlkDisp, TagDisp : LongInt;
    TmpUsed, TmpMax : LongInt;
    LoopCnt : LongInt;
    LoopBrk, LoopNext, LoopTry : Array[1..MAX_LOOP] Of LongInt;
    TryCnt : LongInt;
    TrySlot, TryEns : Array[1..MAX_TRY] Of LongInt;
    Cref, Meth, DefNode : LongInt;
    ClassBody, SingBody, ModFunc, Raw : Boolean;
    LastLine, NParams, EpiLabel : LongInt;
  End;
  EnvDisp : PLongArr; EnvDispCap : LongInt;

{ ---------------- tableaux indexes par nom ---------------- }

Procedure NeedName(Var P : PLongArr; Var Cap : LongInt; K : LongInt);
Begin
  If K >= Cap Then Grow(Pointer(P), Cap, K + 1, 4);
End;

Function SymId(Nm : LongInt) : LongInt;
Begin
  NeedName(SymOf, SymOfCap, Nm);
  If SymOf^[Nm] = 0 Then
  Begin
    If SymCnt < 2 Then SymCnt := 2;
    NeedName(SymName, SymNameCap, SymCnt);
    SymName^[SymCnt] := Nm;
    SymOf^[Nm] := SymCnt;
    Inc(SymCnt);
  End;
  SymId := SymOf^[Nm];
End;

Function SymVal(Nm : LongInt) : LongInt;
Begin
  SymVal := (SymId(Nm) Shl 2) Or 2;
End;

Function SymValS(Const S : String) : LongInt;
Begin
  SymValS := SymVal(NameId(S));
End;

Procedure MarkUsed(Nm : LongInt);
Begin
  NeedName(Used, UsedCap, Nm);
  Used^[Nm] := 1;
End;

Function IsUsed(Nm : LongInt) : Boolean;
Begin
  IsUsed := (Nm < UsedCap) And (Used^[Nm] <> 0);
End;

{ garde "if __lazy(:A, :B...)" de la bibliotheque brute et du prelude
  (demande 372) : le corps n'est produit que si un des noms sert dans le
  programme (ou dans les methodes du prelude qu'il appelle) ; la
  condition elle-meme ne produit aucun code et ne compte pas comme une
  utilisation. Ainsi les ajouts (constantes File::RDWR, Errno::EPIPE,
  classe Dir...) ne changent rien aux programmes qui ne s'en servent pas. }
Function LazyGuard(N : LongInt; Var Live : Boolean) : Boolean;
Var C, A : LongInt;
Begin
  LazyGuard := False; Live := False;
  If (N = 0) Or (Nd^[N].K <> NK_IF) Then Exit;
  C := Nd^[N].A;
  If (C = 0) Or (Nd^[C].K <> NK_CALL) Or (Nd^[C].A <> 0) Then Exit;
  If NameOf(Nd^[C].B) <> '__lazy' Then Exit;
  LazyGuard := True;
  A := Nd^[C].C;
  While A <> 0 Do
  Begin
    If (Nd^[A].K = NK_SYM) And IsUsed(Nd^[A].A) Then Live := True;
    A := Nd^[A].Nx;
  End;
End;

{ ---------------- fonctions et file d'attente ---------------- }

Procedure FcNeed(F : LongInt);
Begin
  NeedName(FcKind, FcCap1, F); NeedName(FcNode, FcCap2, F); NeedName(FcScope, FcCap3, F);
  NeedName(FcCref, FcCap4, F); NeedName(FcMeth, FcCap5, F); NeedName(FcDef, FcCap6, F);
  NeedName(FcFile, FcCap7, F); NeedName(FcSing, FcCap8, F);
End;

Procedure Enqueue(F : LongInt);
Begin
  If FnQCnt >= FnQCap Then Grow(Pointer(FnQueue), FnQCap, FnQCnt + 1, 4);
  FnQueue^[FnQCnt] := F;
  Inc(FnQCnt);
End;

Function NewRubyFn(Kind, Node, Scope : LongInt; Const Nm : String) : LongInt;
Var F : LongInt;
Begin
  F := FuncNew(FK_SUB);
  FcNeed(F);
  FcKind^[F] := Kind; FcNode^[F] := Node; FcScope^[F] := Scope;
  FcCref^[F] := G.Cref; FcMeth^[F] := G.Meth; FcDef^[F] := G.DefNode;
  FcFile^[F] := G.FileNo; FcSing^[F] := 0;
  Fn^[F]^.Name := Copy(Nm, 1, 63);
  Fn^[F]^.ArgBytes := 16;
  Enqueue(F);
  NewRubyFn := F;
End;

{ fonction de la bibliotheque (Ruby brut) par son nom ; creee a la demande }
Function RFnN(Nm : LongInt) : LongInt;
Var F, N : LongInt;
Begin
  NeedName(RawFn, RawCap2, Nm);
  NeedName(RawNode, RawCap1, Nm);
  If RawFn^[Nm] = 0 Then
  Begin
    N := RawNode^[Nm];
    If N = 0 Then Fatal('routine de la biblioth' + #138 + 'que absente : ' + NameOf(Nm));
    F := FuncNew(FK_SUB);
    FcNeed(F);
    FcKind^[F] := FC_RAW; FcNode^[F] := N; FcScope^[F] := Nd^[N].E;
    FcCref^[F] := -1; FcMeth^[F] := Nm; FcDef^[F] := 0; FcFile^[F] := 0; FcSing^[F] := 0;
    Fn^[F]^.Name := Copy(NameOf(Nm), 1, 63);
    Fn^[F]^.ArgBytes := 4 * ListLen(Nd^[Nd^[N].B].A);
    RawFn^[Nm] := F;
    Enqueue(F);
  End;
  RFnN := RawFn^[Nm];
End;

Function RFn(Const S : String) : LongInt;
Begin
  RFn := RFnN(NameId(S));
End;

{ routines appelees par l'arriere (partie 10) : memes noms }
Function RtLibFn(Const Nm : String) : LongInt;
Begin
  RtLibFn := RFn(Nm);
End;

Function IsRawFn(Nm : LongInt) : Boolean;
Begin
  IsRawFn := (Nm < RawCap1) And (RawNode^[Nm] <> 0);
End;

{ ---------------- cadre, temporaires ---------------- }

Function LocalAlloc(Size : LongInt) : LongInt;
Begin
  G.Frame := G.Frame + ((Size + 3) And Not 3);
  LocalAlloc := -G.Frame;
End;

{ N cases consecutives (adresses croissantes) dans la zone des temporaires }
Function TmpAlloc(N : LongInt) : LongInt;
Begin
  TmpAlloc := G.TmpUsed;
  G.TmpUsed := G.TmpUsed + N;
  If G.TmpUsed > G.TmpMax Then G.TmpMax := G.TmpUsed;
End;

Procedure TmpFree(Base : LongInt);
Begin
  G.TmpUsed := Base;
End;

Function TmpD(K : LongInt) : LongInt;
Begin
  TmpD := TMP_MARK + K;
End;

{ emplacement des temporaires : apres les variables (fin de fonction) }
Procedure PatchTemps;
Var I, Base : LongInt;
Begin
  Base := -(G.Frame + 4 * G.TmpMax);
  For I := 0 To IRCnt - 1 Do
    If (IR^[I].Op In [IR_LDLOC, IR_STLOC, IR_LDLOCA]) And (IR^[I].A >= TMP_MARK) And (IR^[I].A < TMP_MARK + $1000000) Then
      IR^[I].A := Base + 4 * (IR^[I].A - TMP_MARK);
  G.Frame := G.Frame + 4 * G.TmpMax;
End;

{ ---------------- emission ---------------- }

Procedure EPushI(V : LongInt); Begin Emit(IR_PUSHI, V, 0, 0); End;
Procedure ELd(D : LongInt); Begin Emit(IR_LDLOC, D, M_I4, 4); End;
Procedure ESt(D : LongInt); Begin Emit(IR_STLOC, D, M_I4, 4); End;
Procedure ELda(D : LongInt); Begin Emit(IR_LDLOCA, D, 0, 0); End;
Procedure ELdFld(Ofs : LongInt); Begin Emit(IR_LDIND, Ofs, M_I4, 4); End;
Procedure EPop; Begin Emit(IR_POP, 4, 0, 0); End;
Procedure EJmp(L : LongInt); Begin Emit(IR_JMP, L, 0, 0); End;
Procedure ELabel(L : LongInt); Begin EmitLabel(L); G.LastLine := -1; End;
Procedure ECall(Const Nm : String); Begin Emit(IR_CALL, RFn(Nm), VK_I4, 0); End;
Procedure ECallN(Nm : LongInt); Begin Emit(IR_CALL, RFnN(Nm), VK_I4, 0); End;
Procedure EJCmp(L, CC : LongInt); Begin Emit4(IR_JCMP, L, CC, OK_I4, 0); End;

{ adresse d'une variable globale ($nom) dans la zone a zero }
Function GlobalSlot(Nm : LongInt) : LongInt;
Begin
  NeedName(GSlot, GSlotCap, Nm);
  If GSlot^[Nm] = 0 Then Begin GTmp := BssAlloc(4, 4) + 1; GSlot^[Nm] := GTmp End;
  GlobalSlot := GSlot^[Nm] - 1;
End;

Procedure ELdG(Const S : String);
Begin
  Emit(IR_LDBSS, GlobalSlot(NameId(S)), M_I4, 4);
End;

Procedure EStG(Const S : String);
Begin
  Emit(IR_STBSS, GlobalSlot(NameId(S)), M_I4, 4);
End;

{ chaine litterale dans les donnees : [octets][0] ; rend le deplacement }
Function StrDataOf(Lit : LongInt) : LongInt;
Var I : LongInt;
Begin
  NeedName(StrData, StrDataCap, Lit);
  If StrData^[Lit] = 0 Then
  Begin
    BufAlign(DataB, 4);
    StrData^[Lit] := DataB.Len;
    For I := 0 To SLitLen^[Lit] - 1 Do BufB(DataB, SPool^[SLitStart^[Lit] + I]);
    BufB(DataB, 0);
  End;
  StrDataOf := StrData^[Lit];
End;

{ chaine Ruby litterale : rb_str_lit(adresse, longueur) }
Procedure EStrLit(Lit : LongInt);
Begin
  Emit(IR_PUSHDATA, StrDataOf(Lit), 0, 0);
  EPushI(SLitLen^[Lit]);
  ECall('rb_str_lit');
End;

Procedure EStrLitS(Const S : String);
Begin
  EStrLit(SLitOf(S));
End;

{ ligne courante ($__line = fichier * 65536 + ligne) }
Procedure ELine(N : LongInt);
Var L : LongInt;
Begin
  If G.FileNo = 0 Then Exit;
  If G.Raw Then Exit;
  L := Nd^[N].Ln Or (((Nd^[N].Cl Shr 16) And $FF) Shl 16);
  If L = G.LastLine Then Exit;
  G.LastLine := L;
  EPushI(L);
  EStG('$__line');
End;

{ valeur de verite : saut vers L si la valeur au sommet est nil ou false }
Procedure EJFalse(L : LongInt);
Begin
  EPushI(4);
  Emit(IR_BIN, BO_OR, OK_I4, 0);
  EPushI(4);
  EJCmp(L, CC_EQ);
End;

Procedure EJTrue(L : LongInt);
Begin
  EPushI(4);
  Emit(IR_BIN, BO_OR, OK_I4, 0);
  EPushI(4);
  EJCmp(L, CC_NE);
End;

{ 0/1 au sommet -> false/true }
Procedure EBoolVal;
Begin
  EPushI(-2);
  Emit(IR_BIN, BO_MUL, OK_I4, 0);
  Emit(IR_ADDI, 4, 0, 0);
End;

Procedure GenErr(N : LongInt; Const Msg : String);
Begin
  ErrorAt(Nd^[N].Ln, Nd^[N].Cl, Msg);
End;

{ ==================================================================== }
{ Ruby brut (bibliotheque d'execution)                                 }
{ ==================================================================== }

Procedure RawExpr(N : LongInt); Forward;
Procedure RawStmts(N : LongInt); Forward;

Function RawVarDisp(V : LongInt) : LongInt;
Var I, K, P : LongInt;
Begin
  If Vr^[V].Slot = 0 Then
  Begin
    { parametre ? }
    P := Nd^[Nd^[FcNode^[G.Fn]].B].A;
    K := 0;
    I := -1;
    While P <> 0 Do
    Begin
      If Nd^[P].D = V Then I := K;
      Inc(K);
      P := Nd^[P].Nx;
    End;
    If I >= 0 Then Vr^[V].Slot := 8 + 4 * (G.NParams - 1 - I)
    Else Begin GTmp := LocalAlloc(4); Vr^[V].Slot := GTmp End;
  End;
  RawVarDisp := Vr^[V].Slot;
End;

Function OpNameIs(Nm : LongInt; Const S : String) : Boolean;
Begin
  OpNameIs := NameOf(Nm) = S;
End;

{ operateur binaire brut sur deux mots }
Function RawBinOp(Const S : String; Var Op, Kind, IsCmp : LongInt) : Boolean;
Begin
  RawBinOp := True; Kind := OK_I4; IsCmp := 0; Op := 0;
  If S = '+' Then Op := BO_ADD
  Else If S = '-' Then Op := BO_SUB
  Else If S = '*' Then Op := BO_MUL
  Else If S = '/' Then Op := BO_DIV
  Else If S = '%' Then Op := BO_REM
  Else If S = '&' Then Op := BO_AND
  Else If S = '|' Then Op := BO_OR
  Else If S = '^' Then Op := BO_XOR
  Else If S = '<<' Then Op := BO_SHL
  Else If S = '>>' Then Op := BO_SHR
  Else If S = '>>>' Then Begin Op := BO_SHR; Kind := OK_U4; End
  Else If S = '==' Then Begin Op := CC_EQ; IsCmp := 1; End
  Else If S = '!=' Then Begin Op := CC_NE; IsCmp := 1; End
  Else If S = '<' Then Begin Op := CC_LT; IsCmp := 1; End
  Else If S = '<=' Then Begin Op := CC_LE; IsCmp := 1; End
  Else If S = '>' Then Begin Op := CC_GT; IsCmp := 1; End
  Else If S = '>=' Then Begin Op := CC_GE; IsCmp := 1; End
  Else RawBinOp := False;
End;

{ entier litteral hors de l'intervalle des Fixnum : valeur sur 32 bits
  (modulo 2^32) en Ruby brut }
Function RawBigVal(N : LongInt) : LongInt;
Var S : String; I, D, B : LongInt; V : Cardinal;
Begin
  S := SLitStr(Nd^[N].A);
  B := Nd^[N].B;
  If B = 0 Then B := 10;
  V := 0;
  For I := 1 To Length(S) Do
  Begin
    D := -1;
    If S[I] In ['0'..'9'] Then D := Ord(S[I]) - 48
    Else If S[I] In ['a'..'z'] Then D := Ord(S[I]) - 87
    Else If S[I] In ['A'..'Z'] Then D := Ord(S[I]) - 55;
    If (D >= 0) And (D < B) Then V := V * Cardinal(B) + Cardinal(D);
  End;
  If Nd^[N].C <> 0 Then V := Cardinal(0) - V;
  RawBigVal := LongInt(V);
End;

{ double constant a l'adresse au sommet de la pile }
Procedure RawFConst(N : LongInt);
Var D : Double; Lo, Hi : LongInt; S : String; Neg : Boolean;
Begin
  If Nd^[N].K = NK_INT Then Begin D := Nd^[N].A; End
  Else If Nd^[N].K = NK_FLOAT Then
  Begin
    S := SLitStr(Nd^[N].A);
    Neg := (S <> '') And (S[1] = '-');
    If Neg Then Delete(S, 1, 1);
    If Not StrToDbl(S, D) Then GenErr(N, 'nombre r' + #130 + 'el trop grand');
    If Neg Then D := -D;
  End
  Else Begin GenErr(N, 'constante r' + #130 + 'elle attendue'); D := 0; End;
  Move(D, Lo, 4);
  Move(PByteArr(@D)^[4], Hi, 4);
  Emit(IR_PUSHR, Lo, Hi, 0);
End;

{ appel d'une intrinseque brute ; rend False si Nm n'en est pas une }
Function RawIntrinsic(N : LongInt) : Boolean;
Var Nm, A, K, Cnt, Op : LongInt; S : String;

  Procedure Arg(I : LongInt);
  Var P, J : LongInt;
  Begin
    P := A; J := 0;
    While (P <> 0) And (J < I) Do Begin P := Nd^[P].Nx; Inc(J); End;
    If P = 0 Then GenErr(N, 'argument manquant pour ' + S) Else RawExpr(P);
  End;

  Function ArgNode(I : LongInt) : LongInt;
  Var P, J : LongInt;
  Begin
    P := A; J := 0;
    While (P <> 0) And (J < I) Do Begin P := Nd^[P].Nx; Inc(J); End;
    ArgNode := P;
  End;

  Procedure Need(C : LongInt);
  Begin
    If Cnt <> C Then GenErr(N, S + ' : ' + IStr(C) + ' argument(s) attendu(s)');
  End;

  Procedure FBin(BOp : LongInt);
  Begin
    Need(3);
    Arg(0);
    Arg(1); Emit(IR_LDIND, 0, M_R8, 8);
    Arg(2); Emit(IR_LDIND, 0, M_R8, 8);
    Emit(IR_BIN, BOp, OK_R8, 0);
    Emit(IR_STIND, 0, M_R8, 8);
    EPushI(0);
  End;

  Procedure FUn(Id : LongInt);
  Begin
    Need(2);
    Arg(0);
    Arg(1); Emit(IR_LDIND, 0, M_R8, 8);
    Emit(IR_INTR, Id, 0, 0);
    Emit(IR_STIND, 0, M_R8, 8);
    EPushI(0);
  End;

Begin
  RawIntrinsic := True;
  Nm := Nd^[N].B; A := Nd^[N].C; Cnt := ListLen(A);
  S := NameOf(Nm);
  If S = 'peek' Then Begin Need(1); Arg(0); Emit(IR_INTR, INX_PEEK, 0, 0); End
  Else If S = 'poke' Then Begin Need(2); Arg(0); Arg(1); Emit(IR_INTR, INX_POKE, 0, 0); EPushI(0); End
  Else If S = 'peekw' Then Begin Need(1); Arg(0); Emit(IR_INTR, INX_PEEKW, 0, 0); End
  Else If S = 'pokew' Then Begin Need(2); Arg(0); Arg(1); Emit(IR_INTR, INX_POKEW, 0, 0); EPushI(0); End
  Else If S = 'peekb' Then Begin Need(1); Arg(0); Emit(IR_INTR, INX_PEEKB, 0, 0); End
  Else If S = 'pokeb' Then Begin Need(2); Arg(0); Arg(1); Emit(IR_INTR, INX_POKEB, 0, 0); EPushI(0); End
  Else If S = 'memmove' Then Begin Need(3); Arg(0); Arg(1); Arg(2); Emit(IR_INTR, INX_MEMMOVE, 0, 0); EPushI(0); End
  Else If S = 'memset' Then Begin Need(3); Arg(0); Arg(1); Arg(2); Emit(IR_INTR, INX_MEMSET, 0, 0); EPushI(0); End
  Else If S = 'alloc' Then Begin Need(1); Arg(0); Emit(IR_INTR, INX_ALLOC, 0, 0); End
  Else If S = 'throw' Then Begin Need(1); Arg(0); Emit(IR_INTR, INX_THROWRAW, 0, 0); EPushI(0); End
  Else If S = 'setheap' Then Begin Need(2); Arg(0); Arg(1); Emit(IR_INTR, INX_SETHEAP, 0, 0); EPushI(0); End
  Else If S = 'getebp' Then Begin Need(0); Emit(IR_INTR, INX_GETEBP, 0, 0); End
  Else If S = 'startup' Then Begin Need(1); Arg(0); Emit(IR_INTR, INX_STARTUP, 0, 0); End
  Else If S = 'startaddr' Then Begin Need(1); Arg(0); Emit(IR_INTR, INX_STARTADDR, 0, 0); End
  Else If S = 'intr' Then Begin Need(2); Arg(0); Arg(1); Emit(IR_INTR, INX_INTR86, 0, 0); EPushI(0); End
  Else If S = 'syscall' Then Begin Need(4); Arg(0); Arg(1); Arg(2); Arg(3); Emit(IR_INTR, INX_SYSCALL, 0, 0); End
  Else If S = 'locals' Then
  Begin
    Need(1);
    K := ArgNode(0);
    If (K = 0) Or (Nd^[K].K <> NK_INT) Then GenErr(N, 'locals : constante attendue')
    Else ELda(LocalAlloc(4 * Nd^[K].A));
  End
  Else If S = 'addr' Then
  Begin
    Need(1);
    K := ArgNode(0);
    If (K = 0) Or (Nd^[K].K <> NK_LVAR) Then GenErr(N, 'addr : variable attendue')
    Else ELda(RawVarDisp(Nd^[K].A));
  End
  Else If S = 'fnaddr' Then
  Begin
    Need(1);
    K := ArgNode(0);
    If (K = 0) Or (Nd^[K].K <> NK_SYM) Then GenErr(N, 'fnaddr : symbole attendu')
    Else Emit(IR_PUSHFN, RFnN(Nd^[K].A), 0, 0);
  End
  Else If S = 'callp' Then
  Begin
    { callp(fonction, args...) }
    If Cnt < 1 Then GenErr(N, 'callp : fonction attendue');
    For K := 1 To Cnt - 1 Do Arg(K);
    Arg(0);
    Emit(IR_CALLP, VK_I4, 0, 0);
  End
  Else If S = 'symtab' Then Begin Emit(IR_PUSHDATA, SymTabSlot, 0, 0); Emit(IR_LDIND, 0, M_I4, 4); End
  Else If S = 'symcount' Then Begin Emit(IR_PUSHDATA, SymCntSlot, 0, 0); Emit(IR_LDIND, 0, M_I4, 4); End
  Else If S = 'stattab' Then Begin Emit(IR_PUSHDATA, StatTabSlot, 0, 0); Emit(IR_LDIND, 0, M_I4, 4); End
  Else If S = 'statcount' Then Begin Emit(IR_PUSHDATA, StatCntSlot, 0, 0); Emit(IR_LDIND, 0, M_I4, 4); End
  Else If S = 'filetab' Then Begin Emit(IR_PUSHDATA, FileTabSlot, 0, 0); Emit(IR_LDIND, 0, M_I4, 4); End
  Else If S = 'stacksize' Then EPushI(Opt.StackSize)
  Else If S = 'platform' Then EPushI(Opt.Platform)
  Else If S = 'fadd' Then FBin(BO_ADD)
  Else If S = 'fsub' Then FBin(BO_SUB)
  Else If S = 'fmul' Then FBin(BO_MUL)
  Else If S = 'fdiv' Then FBin(BO_DIV)
  Else If S = 'frem' Then FBin(BO_REM)
  Else If S = 'fsqrt' Then FUn(INX_SQRT)
  Else If S = 'fsin' Then FUn(16)
  Else If S = 'fcos' Then FUn(17)
  Else If S = 'ftan' Then FUn(18)
  Else If S = 'fatan' Then FUn(19)
  Else If S = 'fexp' Then FUn(21)
  Else If S = 'flog' Then FUn(22)
  Else If S = 'ffloor' Then FUn(23)
  Else If S = 'fceil' Then FUn(24)
  Else If S = 'frint' Then FUn(25)
  Else If S = 'ftrunc' Then FUn(26)
  Else If S = 'fabs' Then FUn(INX_FABS)
  Else If S = 'fatan2' Then
  Begin
    Need(3);
    Arg(0);
    Arg(1); Emit(IR_LDIND, 0, M_R8, 8);
    Arg(2); Emit(IR_LDIND, 0, M_R8, 8);
    Emit(IR_INTR, INX_ATAN2, 0, 0);
    Emit(IR_STIND, 0, M_R8, 8);
    EPushI(0);
  End
  Else If S = 'fcmp' Then
  Begin
    Need(2);
    Arg(0); Emit(IR_LDIND, 0, M_R8, 8);
    Arg(1); Emit(IR_LDIND, 0, M_R8, 8);
    Emit(IR_INTR, INX_CMPR8, 0, 0);
  End
  Else If S = 'fisnan' Then
  Begin
    Need(1);
    Arg(0); Emit(IR_LDIND, 0, M_R8, 8);
    Emit(IR_INTR, INX_ISNAN, 0, 0);
  End
  Else If S = 'i2f' Then
  Begin
    Need(2);
    Arg(0); Arg(1);
    Emit(IR_CONV, C_I4, C_R8, 0);
    Emit(IR_STIND, 0, M_R8, 8);
    EPushI(0);
  End
  Else If S = 'f2i' Then
  Begin
    Need(1);
    Arg(0); Emit(IR_LDIND, 0, M_R8, 8);
    Emit(IR_CONV, C_R8, C_I4, 0);
  End
  Else If S = 'fconst' Then
  Begin
    Need(2);
    Arg(0);
    RawFConst(ArgNode(1));
    Emit(IR_STIND, 0, M_R8, 8);
    EPushI(0);
  End
  Else If S = 'f2s' Then
  Begin
    { f2s(p, d) : le double en d, en simple precision (4 octets) en p
      (Array#pack "e", "f", "g" ; demande 372) }
    Need(2);
    Arg(0);
    Arg(1); Emit(IR_LDIND, 0, M_R8, 8);
    Emit(IR_STIND, 0, M_R4, 4);
    EPushI(0);
  End
  Else If S = 's2f' Then
  Begin
    { s2f(d, p) : le reel simple en p, en double en d (String#unpack) }
    Need(2);
    Arg(0);
    Arg(1); Emit(IR_LDIND, 0, M_R4, 4);
    Emit(IR_STIND, 0, M_R8, 8);
    EPushI(0);
  End
  Else If S = 'fmov' Then
  Begin
    Need(2);
    Arg(0);
    Arg(1); Emit(IR_LDIND, 0, M_R8, 8);
    Emit(IR_STIND, 0, M_R8, 8);
    EPushI(0);
  End
  Else If S = 'fscale10' Then
  Begin
    { fscale10(d, x, k) : d = arrondi(x * 10^k) en double }
    Need(3);
    Arg(0);
    Arg(1); Emit(IR_LDIND, 0, M_R8, 8);
    Arg(2);
    Emit(IR_INTR, INX_SCALER, 0, 0);
    Emit(IR_CONV, C_I8, C_R8, 0);
    Emit(IR_STIND, 0, M_R8, 8);
    EPushI(0);
  End
  Else If S = 'fscale10i' Then
  Begin
    { fscale10i(d, x, k) : entier de 64 bits arrondi(x * 10^k) en d }
    Need(3);
    Arg(0);
    Arg(1); Emit(IR_LDIND, 0, M_R8, 8);
    Arg(2);
    Emit(IR_INTR, INX_SCALER, 0, 0);
    Emit(IR_STIND, 0, M_I8, 8);
    EPushI(0);
  End
  Else If S = 'fscalex' Then
  Begin
    { fscalex(d, m, k) : d = (entier de 64 bits en m) * 10^k en double }
    Need(3);
    Arg(0);
    Arg(1); Emit(IR_LDIND, 0, M_I8, 8);
    Arg(2);
    Emit(IR_INTR, INX_SCALEX, 0, 0);
    Emit(IR_STIND, 0, M_R8, 8);
    EPushI(0);
  End
  Else If S = 'sym' Then
  Begin
    Need(1);
    K := ArgNode(0);
    If (K <> 0) And (Nd^[K].K = NK_SYM) Then EPushI(SymVal(Nd^[K].A)) Else GenErr(N, 'sym : symbole attendu');
  End
  Else If S = 'rawsym' Then
  Begin
    { numero d'un symbole (non etiquete) }
    Need(1);
    K := ArgNode(0);
    If (K <> 0) And (Nd^[K].K = NK_SYM) Then EPushI(SymId(Nd^[K].A)) Else GenErr(N, 'rawsym : symbole attendu');
  End
  Else RawIntrinsic := False;
  If Op = 0 Then ;
End;

{ appel d'une fonction externe (DLL) declaree par #!x }
Function RawExtern(N : LongInt) : Boolean;
Var Nm, P, Cnt, Conv : LongInt;
Begin
  RawExtern := False;
  Nm := Nd^[N].B;
  If (Nm >= RawCap4) Or (ExtDll^[Nm] = 0) Then Exit;
  RawExtern := True;
  P := Nd^[N].C; Cnt := 0;
  While P <> 0 Do Begin RawExpr(P); Inc(Cnt); P := Nd^[P].Nx; End;
  If Opt.Platform = PL_WIN32 Then Conv := 1 Else Conv := 0;
  If Opt.Platform = PL_DOS Then GenErr(N, 'fonction externe impossible sous MS-DOS')
  Else Emit4(IR_CALLIMP, ImportIndex(ExtDll^[Nm], ExtFun^[Nm]), Cnt, Conv, VK_I4);
End;

Procedure RawCall(N : LongInt);
Var Nm, Op, Kind, IsCmp, P, Cnt, Want, L1, L2 : LongInt; S : String;
Begin
  Nm := Nd^[N].B; S := NameOf(Nm);
  { operateurs }
  If (Nd^[N].A <> 0) And (Nd^[N].C <> 0) And (Nd^[Nd^[N].C].Nx = 0) And RawBinOp(S, Op, Kind, IsCmp) Then
  Begin
    RawExpr(Nd^[N].A);
    RawExpr(Nd^[N].C);
    If IsCmp <> 0 Then Emit(IR_CMP, Op, OK_I4, 0)
    Else Emit(IR_BIN, Op, Kind, 0);
    Exit;
  End;
  If (Nd^[N].A <> 0) And (Nd^[N].C = 0) Then
  Begin
    If S = '-@' Then Begin RawExpr(Nd^[N].A); Emit(IR_UN, UO_NEG, OK_I4, 0); Exit; End;
    If S = '~' Then Begin RawExpr(Nd^[N].A); Emit(IR_UN, UO_NOT, OK_I4, 0); Exit; End;
  End;
  If Nd^[N].A <> 0 Then
  Begin
    GenErr(N, 'appel de m' + #130 + 'thode impossible en Ruby brut : ' + S);
    EPushI(0);
    Exit;
  End;
  If RawIntrinsic(N) Then Exit;
  If RawExtern(N) Then Exit;
  If Not IsRawFn(Nm) Then
  Begin
    GenErr(N, 'fonction brute inconnue : ' + S);
    EPushI(0);
    Exit;
  End;
  P := Nd^[N].C; Cnt := 0;
  While P <> 0 Do Begin RawExpr(P); Inc(Cnt); P := Nd^[P].Nx; End;
  Want := ListLen(Nd^[Nd^[RawNode^[Nm]].B].A);
  If Cnt <> Want Then GenErr(N, S + ' : ' + IStr(Want) + ' argument(s) attendu(s), ' + IStr(Cnt) + ' donn' + #130 + '(s)');
  Emit(IR_CALL, RFnN(Nm), VK_I4, 0);
  If L1 = L2 Then ;
End;

{ condition brute : saut vers L si faux (zero) }
Procedure RawCond(N : LongInt; LFalse : LongInt);
Var L, Op, Kind, IsCmp : LongInt;
Begin
  Case Nd^[N].K Of
    NK_NOT :
      Begin
        L := NewLabel;
        RawCond(Nd^[N].A, L);
        EJmp(LFalse);
        ELabel(L);
      End;
    NK_AND :
      Begin
        RawCond(Nd^[N].A, LFalse);
        RawCond(Nd^[N].B, LFalse);
      End;
    NK_OR :
      Begin
        L := NewLabel;
        RawExpr(Nd^[N].A);
        EPushI(0);
        EJCmp(L, CC_NE);
        RawCond(Nd^[N].B, LFalse);
        ELabel(L);
      End;
  Else
    If (Nd^[N].K = NK_CALL) And (Nd^[N].A <> 0) And (Nd^[N].C <> 0) And (Nd^[Nd^[N].C].Nx = 0) And
       RawBinOp(NameOf(Nd^[N].B), Op, Kind, IsCmp) And (IsCmp <> 0) Then
    Begin
      { comparaison : saut direct sur la condition inverse }
      RawExpr(Nd^[N].A);
      RawExpr(Nd^[N].C);
      Case Op Of
        CC_EQ : Op := CC_NE;
        CC_NE : Op := CC_EQ;
        CC_LT : Op := CC_GE;
        CC_GE : Op := CC_LT;
        CC_LE : Op := CC_GT;
        CC_GT : Op := CC_LE;
      End;
      EJCmp(LFalse, Op);
    End
    Else
    Begin
      RawExpr(N);
      EPushI(0);
      EJCmp(LFalse, CC_EQ);
    End;
  End;
End;

Procedure RawAssign(T : LongInt);
Begin
  Case Nd^[T].K Of
    NK_LVAR : ESt(RawVarDisp(Nd^[T].A));
    NK_GVAR : Emit(IR_STBSS, GlobalSlot(Nd^[T].A), M_I4, 4);
  Else
    GenErr(T, 'affectation impossible en Ruby brut');
    EPop;
  End;
End;

Procedure RawExpr(N : LongInt);
Var L1, L2, L3, K, V, Op, Kind, IsCmp, W : LongInt; S : String; Live : Boolean;
Begin
  If N = 0 Then Begin EPushI(0); Exit; End;
  Case Nd^[N].K Of
    NK_INT : EPushI(Nd^[N].A);
    NK_BIGINT : EPushI(RawBigVal(N));
    NK_NIL : EPushI(QNIL);
    NK_TRUE : EPushI(QTRUE);
    NK_FALSE : EPushI(QFALSE);
    NK_SYM : EPushI(SymVal(Nd^[N].A));
    NK_STR : Emit(IR_PUSHDATA, StrDataOf(Nd^[N].A), 0, 0);
    NK_LVAR : ELd(RawVarDisp(Nd^[N].A));
    NK_GVAR : Emit(IR_LDBSS, GlobalSlot(Nd^[N].A), M_I4, 4);
    NK_CONST :
      Begin
        K := Nd^[N].A;
        If (K < RawConstCap) And (RawConstDef^[K] <> 0) Then EPushI(RawConstV^[K])
        Else Begin GenErr(N, 'constante brute inconnue : ' + NameOf(K)); EPushI(0); End;
      End;
    NK_CALL : RawCall(N);
    NK_ASGN :
      Begin
        RawExpr(Nd^[N].B);
        Emit(IR_DUP, 4, 0, 0);
        RawAssign(Nd^[N].A);
      End;
    NK_OPASGN :
      Begin
        RawExpr(Nd^[N].A);
        RawExpr(Nd^[N].C);
        If RawBinOp(OP_TEXT[Nd^[N].B], Op, Kind, IsCmp) And (IsCmp = 0) Then Emit(IR_BIN, Op, Kind, 0)
        Else GenErr(N, 'op' + #130 + 'rateur impossible en Ruby brut');
        Emit(IR_DUP, 4, 0, 0);
        RawAssign(Nd^[N].A);
      End;
    NK_NOT :
      Begin
        RawExpr(Nd^[N].A);
        EPushI(0);
        Emit(IR_CMP, CC_EQ, OK_I4, 0);
      End;
    NK_AND, NK_OR :
      Begin
        L1 := NewLabel; L2 := NewLabel;
        RawCond(N, L1);
        EPushI(1); EJmp(L2);
        ELabel(L1); EPushI(0);
        ELabel(L2);
      End;
    NK_IF :
      If LazyGuard(N, Live) Then
      Begin
        If Live Then RawStmts(Nd^[N].B) Else RawStmts(Nd^[N].C);
        EPushI(0);
      End
      Else
      Begin
        L1 := NewLabel; L2 := NewLabel;
        RawCond(Nd^[N].A, L1);
        RawStmts(Nd^[N].B);
        EJmp(L2);
        ELabel(L1);
        RawStmts(Nd^[N].C);
        ELabel(L2);
        EPushI(0);
      End;
    NK_WHILE :
      Begin
        L1 := NewLabel; L2 := NewLabel; L3 := NewLabel;
        Inc(G.LoopCnt);
        G.LoopBrk[G.LoopCnt] := L2; G.LoopNext[G.LoopCnt] := L1; G.LoopTry[G.LoopCnt] := G.TryCnt;
        ELabel(L1);
        If Nd^[N].D <> 0 Then
        Begin
          { until }
          RawExpr(Nd^[N].A); EPushI(0); EJCmp(L2, CC_NE);
        End
        Else RawCond(Nd^[N].A, L2);
        RawStmts(Nd^[N].B);
        EJmp(L1);
        ELabel(L2);
        Dec(G.LoopCnt);
        EPushI(0);
        If L3 = 0 Then ;
      End;
    NK_BREAK, NK_NEXT :
      Begin
        If G.LoopCnt = 0 Then GenErr(N, 'break/next hors d''une boucle')
        Else
        Begin
          For W := G.TryCnt DownTo G.LoopTry[G.LoopCnt] + 1 Do Emit(IR_TRYLEAVE, G.TrySlot[W], 0, 0);
          If Nd^[N].K = NK_BREAK Then EJmp(G.LoopBrk[G.LoopCnt]) Else EJmp(G.LoopNext[G.LoopCnt]);
        End;
        EPushI(0);
      End;
    NK_RETURN :
      Begin
        If Nd^[N].A <> 0 Then RawExpr(Nd^[N].A) Else EPushI(0);
        ESt(G.RetSlot);
        For W := G.TryCnt DownTo 1 Do Emit(IR_TRYLEAVE, G.TrySlot[W], 0, 0);
        EJmp(G.EpiLabel);
        EPushI(0);
      End;
    NK_CASE :
      Begin
        { case brut : comparaisons d'entiers }
        L2 := NewLabel;
        V := TmpAlloc(1);
        RawExpr(Nd^[N].A); ESt(TmpD(V));
        K := Nd^[N].B;
        While K <> 0 Do
        Begin
          L1 := NewLabel; L3 := NewLabel;
          W := Nd^[K].A;
          While W <> 0 Do
          Begin
            ELd(TmpD(V)); RawExpr(W); EJCmp(L3, CC_EQ);
            W := Nd^[W].Nx;
          End;
          EJmp(L1);
          ELabel(L3);
          RawStmts(Nd^[K].B);
          EJmp(L2);
          ELabel(L1);
          K := Nd^[K].Nx;
        End;
        RawStmts(Nd^[N].C);
        ELabel(L2);
        TmpFree(V);
        EPushI(0);
      End;
    NK_BEGIN :
      If (Nd^[N].B = 0) And (Nd^[N].D = 0) Then Begin RawStmts(Nd^[N].A); EPushI(0); End
      Else
      Begin
        { begin ... rescue => e ... ensure ... end (valeur brute levee par throw) }
        L1 := NewLabel; L2 := NewLabel;
        K := LocalAlloc(16);
        Emit(IR_TRYENTER, K, L1, 0);
        Inc(G.TryCnt); G.TrySlot[G.TryCnt] := K; G.TryEns[G.TryCnt] := 0;
        RawStmts(Nd^[N].A);
        Dec(G.TryCnt);
        Emit(IR_TRYLEAVE, K, 0, 0);
        EJmp(L2);
        ELabel(L1);
        Emit(IR_CATCH, 0, 0, 0);
        W := Nd^[N].B;
        If W <> 0 Then
        Begin
          If Nd^[W].B <> 0 Then RawAssign(Nd^[W].B) Else EPop;
          RawStmts(Nd^[W].C);
        End
        Else If Nd^[N].D <> 0 Then
        Begin
          V := LocalAlloc(4);
          ESt(V);
          RawStmts(Nd^[N].D);
          ELd(V);
          Emit(IR_INTR, INX_THROWRAW, 0, 0);
        End
        Else EPop;
        ELabel(L2);
        If (W <> 0) And (Nd^[N].D <> 0) Then RawStmts(Nd^[N].D)
        Else If (W = 0) And (Nd^[N].D <> 0) Then RawStmts(Nd^[N].D);
        EPushI(0);
      End;
    NK_SEQ :
      Begin
        K := Nd^[N].A;
        If K = 0 Then EPushI(0);
        While K <> 0 Do
        Begin
          RawExpr(K);
          If Nd^[K].Nx <> 0 Then EPop;
          K := Nd^[K].Nx;
        End;
      End;
  Else
    S := IStr(Nd^[N].K);
    GenErr(N, 'construction impossible en Ruby brut (' + S + ')');
    EPushI(0);
  End;
End;

Procedure RawStmts(N : LongInt);
Var K : LongInt;
Begin
  K := N;
  While K <> 0 Do
  Begin
    RawExpr(K);
    EPop;
    K := Nd^[K].Nx;
  End;
End;

{ fonction brute : def nom(a, b) ... end }
Procedure GenRawFn(F : LongInt);
Var N : LongInt;
Begin
  N := FcNode^[F];
  G.NParams := ListLen(Nd^[Nd^[N].B].A);
  G.RetSlot := LocalAlloc(4);
  G.EpiLabel := NewLabel;
  RawStmts(Nd^[N].C);
  ELabel(G.EpiLabel);
  Emit(IR_RET, 4 * G.NParams, VK_I4, G.RetSlot);
End;

{ ==================================================================== }
{ Ruby ordinaire : expressions, appels, blocs, classes                 }
{ ==================================================================== }

Const
  PR_OWNER = 36; PR_SIZE = 40;
  SF_TAG = 1; SF_SUPER = 2; SF_BREAK = 4; SF_ZSUPER = 8;
  DM_CLASS = 0; DM_SINGLE = 1; DM_TOP = 2; DM_INNER = 3; DM_MODFUNC = 4;

Var
  ScFlags : PLongArr; ScFlagsCap : LongInt;
  GL : Record
    ArgcD, ArgvD, ProcD, MtagD, OwnerD, MethSave, RetryL : LongInt;
    LoopRes : Array[1..MAX_LOOP] Of LongInt;
  End;

Procedure GenExpr(N : LongInt); Forward;
Procedure GenStmts(N : LongInt); Forward;
Procedure GenStmtsVoid(N : LongInt); Forward;

Function ScF(S : LongInt) : LongInt;
Begin
  If (S <= 0) Or (S >= ScFlagsCap) Then ScF := 0 Else ScF := ScFlags^[S];
End;

Procedure ScSet(S, F : LongInt);
Begin
  If S <= 0 Then Exit;
  NeedName(ScFlags, ScFlagsCap, S);
  ScFlags^[S] := ScFlags^[S] Or F;
End;

{ ---------------- parcours de l'arbre (analyse prealable) ---------------- }

{ champs de N qui sont des listes de noeuds (bits : 1 A, 2 B, 4 C, 8 D) }
Function ChildMask(K : LongInt) : LongInt;
Begin
  Case K Of
    NK_SEQ, NK_DSTR, NK_DSYM, NK_ARRAY, NK_HASH, NK_NOT, NK_DEFINED, NK_BLOCKPASS,
    NK_PARAMS, NK_BREAK, NK_NEXT, NK_RETURN, NK_SPLAT, NK_DSPLAT, NK_DREGEX : ChildMask := 1;
    NK_PAIR, NK_RANGE, NK_ASGN, NK_MASGN, NK_AND, NK_OR, NK_WHILE, NK_WHEN, NK_BLOCK : ChildMask := 3;
    NK_OPASGN, NK_SCLASS, NK_MODULE : ChildMask := 5;
    NK_IF, NK_FOR, NK_CASE, NK_RESCUE, NK_CLASS : ChildMask := 7;
    NK_CALL : ChildMask := 13;
    NK_SUPER : ChildMask := 12;
    NK_YIELD, NK_PARAM : ChildMask := 4;
    NK_BEGIN : ChildMask := 15;
    NK_DEF : ChildMask := 6;
    NK_CONST : ChildMask := 2;
  Else ChildMask := 0;
  End;
End;

Var WalkSkipDefs : Boolean;
    ClsDone : PLongArr; ClsDoneCap : LongInt;

{ classes du prelude omises si le programme ne les nomme pas }
Function OptClass(Nm : LongInt) : Boolean;
Var S : String;
Begin
  S := NameOf(Nm);
  OptClass := (S = 'Time') Or (S = 'Struct') Or (S = 'Set') Or (S = 'Random') Or
    (S = 'Regexp') Or (S = 'MatchData') Or (S = 'Comparable') Or (S = 'Encoding') Or
    (S = 'ObjectSpace') Or (S = 'Math') Or (S = 'File') Or (S = 'Lazy') Or
    { demande 372 : classes et modules ajoutes au prelude }
    (S = 'Dir') Or (S = 'Gem') Or (S = 'Signal');
End;

{ classe ou module du prelude a produire }
Function ClassLive(N : LongInt) : Boolean;
Var A : LongInt;
Begin
  ClassLive := True;
  A := Nd^[N].A;
  If (A = 0) Or (Nd^[A].K <> NK_CONST) Then Exit;
  If OptClass(Nd^[A].A) And Not IsUsed(Nd^[A].A) Then ClassLive := False;
End;

{ demande 372 : les entrees et sorties etendues du prelude (File.open
  avec un mode entier ou "r+", IO#read(n), seek...) sont gardees par
  __lazy(:__io_ext, ...) ; le nom __io_ext est pose ici quand le
  programme (pas le prelude) appelle read, readpartial ou sysread avec une longueur sur
  un objet (pas File.read(nom) ni read(nom) du prelude), ou
  File.open / File.new / open avec un mode qui n'est pas une chaine litterale
  sans "+" (les programmes qui lisent un fichier entier ne changent pas) ;
  IO.select (__io_select) est distingue de meme d'Array#select }
Var IoExtUser : Boolean;   { analyse du programme (pas du prelude) }

Procedure IoExtUse(N : LongInt);
Var S : String; A, M, I : LongInt; Ext : Boolean;
Begin
  If Not IoExtUser Then Exit;
  S := NameOf(Nd^[N].B);
  A := Nd^[N].C;
  If A = 0 Then Exit;
  Ext := False;
  If (S = 'select') Or (S = 'popen') Then
  Begin
    { IO.select : distinct d'Array#select, Hash#select... }
    M := Nd^[N].A;
    If (M <> 0) And (Nd^[M].K = NK_CONST) And (Nd^[M].B = 0) And (NameOf(Nd^[M].A) = 'IO') Then
      MarkUsed(NameId('__io_' + S));
    Exit;
  End;
  If (S = 'read') Or (S = 'readpartial') Or (S = 'sysread') Then
  Begin
    { File.read(nom) : lecture du fichier entier, pas d'un objet IO }
    M := Nd^[N].A;
    Ext := (M <> 0) And (Nd^[M].K <> NK_CONST);
  End
  Else If (S = 'open') Or (S = 'new') Then
  Begin
    { File.open / File.new, ou open du programme (Kernel#open) }
    M := Nd^[N].A;
    If (M = 0) And (S = 'new') Then Exit;
    If (M <> 0) And ((Nd^[M].K <> NK_CONST) Or (Nd^[M].B <> 0)) Then Exit;
    If (M <> 0) And (NameOf(Nd^[M].A) <> 'File') Then Exit;
    M := Nd^[A].Nx;
    If M = 0 Then Exit;
    If Nd^[M].K <> NK_STR Then Ext := True
    Else
      For I := 0 To SLitLen^[Nd^[M].A] - 1 Do
        If SPool^[SLitStart^[Nd^[M].A] + I] = 43 Then Ext := True;
  End;
  If Ext Then MarkUsed(NameId('__io_ext'));
End;

{ demande 372 : (?<=...) et (?<!...) des expressions regulieres (rt de
  gwbasic.rb) ; la bibliotheque ne les produit (garde __re_lookbehind)
  que si un litteral du programme (/.../ ou chaine pour Regexp.new) en
  contient un }
Procedure LookbUse(Lit : LongInt);
Var I, L, P : LongInt;
Begin
  If Not IoExtUser Then Exit;
  L := SLitLen^[Lit]; P := SLitStart^[Lit];
  For I := 0 To L - 4 Do
    If (SPool^[P + I] = 40) And (SPool^[P + I + 1] = 63) And (SPool^[P + I + 2] = 60) And
       ((SPool^[P + I + 3] = 61) Or (SPool^[P + I + 3] = 33)) Then
      MarkUsed(NameId('__re_lookbehind'));
End;

{ noms utilises (elagage du prelude) et drapeaux des portees }
Procedure Walk(N, DefSc, BlkSc, Loops : LongInt; Names : Boolean);
Var M, K, S : LongInt; Live : Boolean;
Begin
  While N <> 0 Do
  Begin
    K := Nd^[N].K;
    { garde __lazy : la condition ne compte pas, le corps seulement s'il
      est produit (les drapeaux des portees sont toujours poses) }
    If LazyGuard(N, Live) Then
    Begin
      If Live Or Not Names Then Walk(Nd^[N].B, DefSc, BlkSc, Loops, Names);
      N := Nd^[N].Nx;
      Continue;
    End;
    If Names Then
      Case K Of
        NK_CALL : Begin MarkUsed(Nd^[N].B); IoExtUse(N); End;
        { obj.attr = v : la methode appelee est attr= (STDOUT.sync = true
          de gwbasic.rb, demande 372 : IO#sync= de la bibliotheque etait
          elaguee) }
        NK_ASGN :
          If (Nd^[N].A <> 0) And (Nd^[Nd^[N].A].K = NK_CALL) And (Nd^[Nd^[N].A].C = 0) Then
            MarkUsed(NameId(NameOf(Nd^[Nd^[N].A].B) + '='));
        NK_SYM : MarkUsed(Nd^[N].A);
        NK_ALIAS : Begin MarkUsed(Nd^[N].A); MarkUsed(Nd^[N].B); End;
        NK_OPASGN :
          Begin
            MarkUsed(NameId(OP_TEXT[Nd^[N].B]));
            If (Nd^[N].A <> 0) And (Nd^[Nd^[N].A].K = NK_CALL) And (Nd^[Nd^[N].A].C = 0) Then
              MarkUsed(NameId(NameOf(Nd^[Nd^[N].A].B) + '='));
          End;
        NK_SUPER : If DefSc > 0 Then MarkUsed(Sc^[DefSc].Meth);
        NK_CONST : MarkUsed(Nd^[N].A);
        NK_REGEX, NK_DREGEX :
          Begin
            MarkUsed(NameId('Regexp'));
            If Nd^[N].K = NK_REGEX Then LookbUse(Nd^[N].A);
          End;
        NK_STR : LookbUse(Nd^[N].A);
      End;
    Case K Of
      NK_DEF :
        If Not WalkSkipDefs Then
        Begin
          S := Nd^[N].E;
          Walk(Nd^[N].B, S, 0, 0, Names);
          Walk(Nd^[N].C, S, 0, 0, Names);
        End;
      NK_CLASS, NK_MODULE, NK_SCLASS :
        Begin
          { le nom de la classe definie n'est pas une utilisation }
          M := Nd^[N].A;
          If (K = NK_SCLASS) Or (M = 0) Or (Nd^[M].K <> NK_CONST) Or (Nd^[M].B <> 0) Then
            Walk(M, DefSc, BlkSc, Loops, Names);
          If K = NK_CLASS Then Walk(Nd^[N].B, DefSc, BlkSc, Loops, Names);
          { prelude : corps parcouru par PreludeDefsPass si la classe est gardee }
          If Not (WalkSkipDefs And (K <> NK_SCLASS)) Then Walk(Nd^[N].C, 0, 0, 0, Names);
        End;
      NK_BLOCK :
        Begin
          S := Nd^[N].C;
          If Nd^[N].D <> 0 Then
          Begin
            Walk(Nd^[N].A, 0, S, 0, Names);
            Walk(Nd^[N].B, 0, S, 0, Names);
          End
          Else
          Begin
            Walk(Nd^[N].A, DefSc, S, 0, Names);
            Walk(Nd^[N].B, DefSc, S, 0, Names);
          End;
        End;
      NK_WHILE, NK_FOR :
        Begin
          Walk(Nd^[N].A, DefSc, BlkSc, Loops, Names);
          Walk(Nd^[N].B, DefSc, BlkSc, Loops + 1, Names);
          If K = NK_FOR Then Walk(Nd^[N].C, DefSc, BlkSc, Loops + 1, Names);
        End;
    Else
      If (K = NK_RETURN) And (BlkSc > 0) And (DefSc > 0) Then ScSet(DefSc, SF_TAG);
      If (K = NK_BREAK) And (BlkSc > 0) And (Loops = 0) Then ScSet(BlkSc, SF_BREAK);
      If K = NK_SUPER Then
      Begin
        ScSet(DefSc, SF_SUPER);
        If (Nd^[N].E And CF_ZSUPER) <> 0 Then ScSet(DefSc, SF_ZSUPER);
      End;
      M := ChildMask(K);
      If M And 1 <> 0 Then Walk(Nd^[N].A, DefSc, BlkSc, Loops, Names);
      If M And 2 <> 0 Then Walk(Nd^[N].B, DefSc, BlkSc, Loops, Names);
      If M And 4 <> 0 Then Walk(Nd^[N].C, DefSc, BlkSc, Loops, Names);
      If M And 8 <> 0 Then Walk(Nd^[N].D, DefSc, BlkSc, Loops, Names);
    End;
    N := Nd^[N].Nx;
  End;
End;

{ les definitions du prelude utilisees : noms de leurs corps (point fixe) }
Function PreludeDefsPass(N : LongInt) : Boolean;
Var K, M : LongInt; Changed, Live : Boolean;
Begin
  Changed := False;
  While N <> 0 Do
  Begin
    K := Nd^[N].K;
    If LazyGuard(N, Live) Then
    Begin
      If Live And PreludeDefsPass(Nd^[N].B) Then Changed := True;
    End
    Else If K = NK_DEF Then
    Begin
      If IsUsed(Nd^[N].A) And (Nd^[N].D And 2 = 0) Then
      Begin
        Nd^[N].D := Nd^[N].D Or 2;
        Walk(Nd^[N].B, Nd^[N].E, 0, 0, True);
        Walk(Nd^[N].C, Nd^[N].E, 0, 0, True);
        Changed := True;
      End;
    End
    Else If (K In [NK_CLASS, NK_MODULE]) And Not ClassLive(N) Then
    Else
    Begin
      If (K In [NK_CLASS, NK_MODULE]) Then
      Begin
        NeedName(ClsDone, ClsDoneCap, N);
        If ClsDone^[N] = 0 Then
        Begin
          { instructions du corps (hors methodes) : noms utilises }
          ClsDone^[N] := 1;
          WalkSkipDefs := True;
          Walk(Nd^[N].C, 0, 0, 0, True);
          WalkSkipDefs := False;
          Changed := True;
        End;
      End;
      M := ChildMask(K);
      If K In [NK_CLASS, NK_MODULE, NK_SCLASS] Then M := 4;
      If (M And 1 <> 0) And PreludeDefsPass(Nd^[N].A) Then Changed := True;
      If (M And 2 <> 0) And PreludeDefsPass(Nd^[N].B) Then Changed := True;
      If (M And 4 <> 0) And PreludeDefsPass(Nd^[N].C) Then Changed := True;
      If (M And 8 <> 0) And PreludeDefsPass(Nd^[N].D) Then Changed := True;
    End;
    N := Nd^[N].Nx;
  End;
  PreludeDefsPass := Changed;
End;

{ variables capturees : environnements }
Procedure AssignEnvs;
Var V, S : LongInt;
Begin
  For V := 1 To VrCnt Do
    If Vr^[V].Capt Then
    Begin
      S := Vr^[V].Scope;
      Vr^[V].EnvIdx := Sc^[S].EnvN;
      Inc(Sc^[S].EnvN);
      Sc^[S].HasEnv := True;
    End;
End;

{ ---------------- variables ---------------- }

Procedure ECurEnv;
Begin
  NeedName(EnvDisp, EnvDispCap, G.Scope);
  If EnvDisp^[G.Scope] <> 0 Then ELd(EnvDisp^[G.Scope]) Else EPushI(0);
End;

Procedure EnvOf(V : LongInt);
Var S : LongInt;
Begin
  ECurEnv;
  S := G.Scope;
  While (S > 0) And (S <> Vr^[V].Scope) Do
  Begin
    If Sc^[S].HasEnv Then ELdFld(0);
    S := Sc^[S].Parent;
  End;
End;

Function SlotOf(V : LongInt) : LongInt;
Begin
  If Vr^[V].Slot = 0 Then Begin GTmp := LocalAlloc(4); Vr^[V].Slot := GTmp End;
  SlotOf := Vr^[V].Slot;
End;

Procedure GenLdVar(V : LongInt);
Begin
  If V <= 0 Then Begin EPushI(QNIL); Exit; End;
  If Vr^[V].Capt Then Begin EnvOf(V); ELdFld(4 + 4 * Vr^[V].EnvIdx); End
  Else ELd(SlotOf(V));
End;

{ valeur au sommet -> variable (consommee) }
Procedure GenStVar(V : LongInt);
Begin
  If V <= 0 Then Begin EPop; Exit; End;
  If Vr^[V].Capt Then
  Begin
    EnvOf(V);
    Emit(IR_SWAP, 0, 0, 0);
    Emit(IR_STIND, 4 + 4 * Vr^[V].EnvIdx, M_I4, 4);
  End
  Else ESt(SlotOf(V));
End;

{ entree dans une portee : environnement (ParentD : deplacement de
  l'environnement englobant, 0 aucun, -1 celui du Proc) }
Procedure ScopeEnter(S, ParentD : LongInt);
Var D : LongInt;
Begin
  NeedName(EnvDisp, EnvDispCap, S);
  If Sc^[S].HasEnv Then
  Begin
    D := LocalAlloc(4);
    EPushI(4 + 4 * Sc^[S].EnvN);
    Emit(IR_INTR, INX_ALLOC, 0, 0);
    Emit(IR_DUP, 4, 0, 0);
    If ParentD = -1 Then Begin ELd(GL.ProcD); ELdFld(PR_ENV); End
    Else If ParentD <> 0 Then ELd(ParentD)
    Else EPushI(0);
    Emit(IR_STIND, 0, M_I4, 4);
    ESt(D);
    EnvDisp^[S] := D;
  End
  Else If ParentD = -1 Then
  Begin
    D := LocalAlloc(4);
    ELd(GL.ProcD); ELdFld(PR_ENV); ESt(D);
    EnvDisp^[S] := D;
  End
  Else EnvDisp^[S] := ParentD;
End;

{ ---------------- utilitaires d'emission ---------------- }

Procedure ESelf; Begin ELd(G.SelfDisp); End;

Procedure EFix(V : LongInt);
Begin
  If (V >= -$40000000) And (V <= $3FFFFFFF) Then EPushI(V * 2 + 1)
  Else Begin EPushI(V); ECall('rb_int_from_raw'); End;
End;

Procedure ESym(Nm : LongInt); Begin EPushI(SymVal(Nm)); End;

Procedure EBlkVal; Begin If G.BlkDisp <> 0 Then ELd(G.BlkDisp) Else EPushI(QNIL); End;

{ objet Float statique dans les donnees }
Procedure EFloatLit(N : LongInt);
Var D : Double; Lo, Hi, Ofs : LongInt; S : String; Neg : Boolean;
Begin
  S := SLitStr(Nd^[N].A);
  Neg := (S <> '') And (S[1] = '-');
  If Neg Then Delete(S, 1, 1);
  If Not StrToDbl(S, D) Then GenErr(N, 'nombre r' + #130 + 'el incorrect');
  If Neg Then D := -D;
  Move(D, Lo, 4);
  Move(PByteArr(@D)^[4], Hi, 4);
  BufAlign(DataB, 8);
  Ofs := DataB.Len;
  BufD(DataB, 0); BufD(DataB, 3); BufD(DataB, Lo); BufD(DataB, Hi);
  If StatCnt >= StatCap Then Grow(Pointer(StatObj), StatCap, StatCnt + 1, 4);
  StatObj^[StatCnt] := Ofs;
  Inc(StatCnt);
  Emit(IR_PUSHDATA, Ofs, 0, 0);
End;

{ sortie des essais (try) jusqu'au niveau Lev : gestionnaires et ensure }
Procedure LeaveTries(Lev : LongInt);
Var W, Save : LongInt;
Begin
  Save := G.TryCnt;
  For W := Save DownTo Lev + 1 Do
  Begin
    Emit(IR_TRYLEAVE, G.TrySlot[W], 0, 0);
    G.TryCnt := W - 1;
    If G.TryEns[W] <> 0 Then GenStmtsVoid(G.TryEns[W]);
  End;
  G.TryCnt := Save;
End;

{ ---------------- arguments ---------------- }

Function HasSplat(A : LongInt) : Boolean;
Begin
  HasSplat := False;
  While A <> 0 Do
  Begin
    If Nd^[A].K = NK_SPLAT Then Begin HasSplat := True; Exit; End;
    A := Nd^[A].Nx;
  End;
End;

{ arguments dans des temporaires consecutifs ; rend la base (ou -1) }
Function GenArgsTmp(A : LongInt; Var Cnt : LongInt) : LongInt;
Var Base, K : LongInt;
Begin
  Cnt := ListLen(A);
  If Cnt = 0 Then Begin GenArgsTmp := -1; Exit; End;
  Base := TmpAlloc(Cnt);
  K := 0;
  While A <> 0 Do
  Begin
    GenExpr(A);
    ESt(TmpD(Base + K));
    Inc(K);
    A := Nd^[A].Nx;
  End;
  GenArgsTmp := Base;
End;

Procedure EArgv(Base : LongInt);
Begin
  If Base < 0 Then EPushI(0) Else ELda(TmpD(Base));
End;

{ tableau construit a partir d'une liste avec *eclatements }
Procedure GenArrayOf(A : LongInt);
Var Cnt, Base : LongInt;
Begin
  If Not HasSplat(A) Then
  Begin
    Base := GenArgsTmp(A, Cnt);
    EPushI(Cnt);
    EArgv(Base);
    ECall('rb_ary_new_from');
    If Base >= 0 Then TmpFree(Base);
    Exit;
  End;
  EPushI(0); EPushI(0);
  ECall('rb_ary_new_from');
  While A <> 0 Do
  Begin
    If Nd^[A].K = NK_SPLAT Then
    Begin
      GenExpr(Nd^[A].A);
      ECall('rb_ary_concat_splat');
    End
    Else
    Begin
      GenExpr(A);
      ECall('rb_ary_push');
    End;
    A := Nd^[A].Nx;
  End;
End;

{ ---------------- blocs ---------------- }

Procedure GenProc(B : LongInt; Lambda : Boolean);
Var F, S : LongInt;
Begin
  S := Nd^[B].C;
  If Lambda Then Sc^[S].Lambda := True;
  F := NewRubyFn(FC_BLOCK, B, S, 'bloc');
  Emit(IR_PUSHFN, F, 0, 0);
  ECurEnv;
  ESelf;
  EBlkVal;
  If GL.MtagD <> 0 Then ELd(GL.MtagD) Else EPushI(0);
  If GL.OwnerD <> 0 Then ELd(GL.OwnerD) Else EPushI(0);
  If Sc^[S].Lambda Then EPushI(1) Else EPushI(0);
  ECall('rb_proc_new');
End;

{ valeur du bloc d'un appel (litteral ou &expr), ou nil }
Procedure GenBlockArg(D : LongInt; Lambda : Boolean);
Begin
  If D = 0 Then Begin EPushI(QNIL); Exit; End;
  If Nd^[D].K = NK_BLOCKPASS Then
  Begin
    If Nd^[D].A = 0 Then EBlkVal
    Else Begin GenExpr(Nd^[D].A); ECall('rb_to_block'); End;
    Exit;
  End;
  GenProc(D, Lambda);
End;

{ appel d'un bloc litteral contenant break : essai autour de l'appel }
Function BlockNeedsTry(D : LongInt) : Boolean;
Begin
  BlockNeedsTry := (D <> 0) And (Nd^[D].K = NK_BLOCK) And (ScF(Nd^[D].C) And SF_BREAK <> 0) And (Nd^[D].D = 0);
End;

{ ---------------- appels ---------------- }

Function FastOp(Const S : String) : String;
Begin
  FastOp := '';
  If S = '+' Then FastOp := 'rb_op_plus'
  Else If S = '-' Then FastOp := 'rb_op_minus'
  Else If S = '*' Then FastOp := 'rb_op_mul'
  Else If S = '/' Then FastOp := 'rb_op_div'
  Else If S = '%' Then FastOp := 'rb_op_mod'
  Else If S = '<' Then FastOp := 'rb_op_lt'
  Else If S = '<=' Then FastOp := 'rb_op_le'
  Else If S = '>' Then FastOp := 'rb_op_gt'
  Else If S = '>=' Then FastOp := 'rb_op_ge'
  Else If S = '==' Then FastOp := 'rb_op_eq'
  Else If S = '!=' Then FastOp := 'rb_op_ne'
  Else If S = '<<' Then FastOp := 'rb_op_shl'
  Else If S = '[]' Then FastOp := 'rb_op_aref'
  Else If S = '===' Then FastOp := 'rb_op_eqq';
End;

{ envoi : recepteur deja empile ; arguments A, bloc D }
Procedure GenSendTail(Nm, A, D : LongInt; Fcall : Boolean);
Var Cnt, Base, Slot, LC, LE, R : LongInt; NeedTry, Lam : Boolean;
Begin
  NeedTry := BlockNeedsTry(D);
  Lam := (NameOf(Nm) = 'lambda') Or (NameOf(Nm) = 'define_method');
  R := 0; Slot := 0; LC := 0; LE := 0;
  If NeedTry Then
  Begin
    R := TmpAlloc(1);
    ESt(TmpD(R));
    Slot := LocalAlloc(16);
    LC := NewLabel; LE := NewLabel;
    Emit(IR_TRYENTER, Slot, LC, 0);
    Inc(G.TryCnt); G.TrySlot[G.TryCnt] := Slot; G.TryEns[G.TryCnt] := 0;
    ELd(TmpD(R));
  End;
  If HasSplat(A) Then
  Begin
    ESym(Nm);
    GenArrayOf(A);
    GenBlockArg(D, Lam);
    If NeedTry Then Begin Emit(IR_DUP, 4, 0, 0); ELda(Slot); Emit(IR_STIND, PR_TAG, M_I4, 4); End;
    ECall('rb_send_ary');
  End
  Else
  Begin
    ESym(Nm);
    Base := GenArgsTmp(A, Cnt);
    EPushI(Cnt);
    EArgv(Base);
    GenBlockArg(D, Lam);
    If NeedTry Then Begin Emit(IR_DUP, 4, 0, 0); ELda(Slot); Emit(IR_STIND, PR_TAG, M_I4, 4); End;
    If Fcall Then ECall('rb_fcall') Else ECall('rb_send');
    If Base >= 0 Then TmpFree(Base);
  End;
  If NeedTry Then
  Begin
    Dec(G.TryCnt);
    Emit(IR_TRYLEAVE, Slot, 0, 0);
    ESt(TmpD(R));
    EJmp(LE);
    ELabel(LC);
    Emit(IR_CATCH, 0, 0, 0);
    ELda(Slot);
    ECall('rb_break_check');
    ESt(TmpD(R));
    ELabel(LE);
    ELd(TmpD(R));
    TmpFree(R);
  End;
End;

Procedure GenCall(N : LongInt);
Var Nm, A, D, L1, L2, K, T : LongInt; S, Fop : String;
Begin
  Nm := Nd^[N].B; A := Nd^[N].C; D := Nd^[N].D;
  S := NameOf(Nm);
  If Nd^[N].A = 0 Then
  Begin
    { formes reconnues a la compilation }
    If ((S = 'block_given?') Or (S = 'iterator?')) And (A = 0) Then
    Begin
      EBlkVal; EPushI(0); Emit(IR_CMP, CC_NE, OK_I4, 0); EBoolVal;
      Exit;
    End;
    If (S = 'loop') And (A = 0) And (D <> 0) And (Nd^[D].K = NK_BLOCK) And (Nd^[D].A = 0) Then
    Begin
      { loop avec bloc : boucle directe }
      L1 := NewLabel; L2 := NewLabel;
      K := G.Scope;
      NeedName(EnvDisp, EnvDispCap, K);
      G.Scope := Nd^[D].C;
      ScopeEnter(G.Scope, EnvDisp^[K]);
      T := LocalAlloc(4);
      Inc(G.LoopCnt);
      G.LoopBrk[G.LoopCnt] := L2; G.LoopNext[G.LoopCnt] := L1; G.LoopTry[G.LoopCnt] := G.TryCnt;
      GL.LoopRes[G.LoopCnt] := T;
      ELabel(L1);
      GenStmtsVoid(Nd^[D].B);
      EJmp(L1);
      ELabel(L2);
      Dec(G.LoopCnt);
      G.Scope := K;
      ELd(T);
      Exit;
    End;
    ESelf;
    GenSendTail(Nm, A, D, True);
    Exit;
  End;
  { operateurs rapides }
  Fop := FastOp(S);
  If (Fop <> '') And (A <> 0) And (Nd^[A].Nx = 0) And (Nd^[A].K <> NK_SPLAT) And (D = 0) And (Nd^[N].E And CF_SAFE = 0) Then
  Begin
    GenExpr(Nd^[N].A);
    GenExpr(A);
    ECall(Fop);
    Exit;
  End;
  If (S = '-@') And (A = 0) And (D = 0) Then
  Begin
    GenExpr(Nd^[N].A);
    ECall('rb_op_neg');
    Exit;
  End;
  If (S = '[]=') And (ListLen(A) = 2) And Not HasSplat(A) And (D = 0) Then
  Begin
    GenExpr(Nd^[N].A);
    GenExpr(A);
    GenExpr(Nd^[A].Nx);
    ECall('rb_op_aset');
    Exit;
  End;
  GenExpr(Nd^[N].A);
  If Nd^[N].E And CF_SAFE <> 0 Then
  Begin
    { a&.m : nil si a est nil }
    L1 := NewLabel;
    Emit(IR_DUP, 4, 0, 0);
    EPushI(QNIL);
    EJCmp(L1, CC_EQ);
    GenSendTail(Nm, A, D, False);
    ELabel(L1);
    Exit;
  End;
  GenSendTail(Nm, A, D, False);
End;

Procedure GenYield(N : LongInt);
Var Cnt, Base : LongInt;
Begin
  EBlkVal;
  If HasSplat(Nd^[N].C) Then
  Begin
    GenArrayOf(Nd^[N].C);
    ECall('rb_yield_ary');
    Exit;
  End;
  Base := GenArgsTmp(Nd^[N].C, Cnt);
  EPushI(Cnt);
  EArgv(Base);
  ECall('rb_yield');
  If Base >= 0 Then TmpFree(Base);
End;

{ arguments implicites de super : les parametres de la methode }
Function ZSuperArgs(N : LongInt) : LongInt;
Var P, Head, Tail, HashN, HTail, V, Q, K : LongInt;
  Function LVar(Vv : LongInt) : LongInt;
  Var R : LongInt;
  Begin
    R := NewNode(NK_LVAR, Nd^[N].Ln, Nd^[N].Cl);
    Nd^[R].A := Vv;
    LVar := R;
  End;
Begin
  Head := 0; Tail := 0; HashN := 0; HTail := 0;
  P := Nd^[FcNode^[G.Fn]].B;
  If P <> 0 Then P := Nd^[P].A;
  While P <> 0 Do
  Begin
    V := Nd^[P].D;
    Case Nd^[P].B Of
      PK_REQ, PK_OPT, PK_POST, PK_DESTR : If V > 0 Then ListAdd(Head, Tail, LVar(V));
      PK_REST :
        If V > 0 Then
        Begin
          Q := NewNode(NK_SPLAT, Nd^[N].Ln, Nd^[N].Cl);
          Begin GTmp := LVar(V); Nd^[Q].A := GTmp End;
          ListAdd(Head, Tail, Q);
        End;
      PK_KEY, PK_KEYREQ, PK_KWREST :
        If V > 0 Then
        Begin
          If HashN = 0 Then
          Begin
            HashN := NewNode(NK_HASH, Nd^[N].Ln, Nd^[N].Cl);
            ListAdd(Head, Tail, HashN);
          End;
          If Nd^[P].B = PK_KWREST Then
          Begin
            Q := NewNode(NK_DSPLAT, Nd^[N].Ln, Nd^[N].Cl);
            Begin GTmp := LVar(V); Nd^[Q].A := GTmp End;
          End
          Else
          Begin
            Q := NewNode(NK_PAIR, Nd^[N].Ln, Nd^[N].Cl);
            K := NewNode(NK_SYM, Nd^[N].Ln, Nd^[N].Cl);
            Nd^[K].A := Nd^[P].A;
            Nd^[Q].A := K; Begin GTmp := LVar(V); Nd^[Q].B := GTmp End;
          End;
          ListAdd(Nd^[HashN].A, HTail, Q);
        End;
    End;
    P := Nd^[P].Nx;
  End;
  ZSuperArgs := Head;
End;

Procedure GenSuper(N : LongInt);
Var Cnt, Base : LongInt;
Begin
  If G.Meth = 0 Then
  Begin
    GenErr(N, 'super hors d''une m' + #130 + 'thode');
    EPushI(QNIL);
    Exit;
  End;
  ESelf;
  If GL.OwnerD <> 0 Then ELd(GL.OwnerD) Else EPushI(0);
  ESym(G.Meth);
  If Nd^[N].E And CF_ZSUPER <> 0 Then
  Begin
    If G.Kind <> FC_DEF Then
    Begin
      GenErr(N, 'super sans arguments dans un bloc : ' + #130 + 'crire super(...)');
      EPushI(0); EPushI(0);
    End
    Else
    Begin
      { super sans arguments : valeurs actuelles des parametres }
      Begin GTmp := ZSuperArgs(N); Nd^[N].C := GTmp End;
      Nd^[N].E := Nd^[N].E And Not CF_ZSUPER;
      EPop; EPop; EPop;
      GenSuper(N);
      Exit;
    End;
    If Nd^[N].D <> 0 Then GenBlockArg(Nd^[N].D, False) Else EBlkVal;
    ECall('rb_super');
    Exit;
  End;
  If HasSplat(Nd^[N].C) Then
  Begin
    GenArrayOf(Nd^[N].C);
    If Nd^[N].D <> 0 Then GenBlockArg(Nd^[N].D, False) Else EBlkVal;
    ECall('rb_super_ary');
    Exit;
  End;
  Base := GenArgsTmp(Nd^[N].C, Cnt);
  EPushI(Cnt);
  EArgv(Base);
  If Nd^[N].D <> 0 Then GenBlockArg(Nd^[N].D, False) Else EBlkVal;
  ECall('rb_super');
  If Base >= 0 Then TmpFree(Base);
End;

{ ---------------- affectations ---------------- }

{ contexte des definitions (def, alias, constantes) }
Function DefMode : LongInt;
Begin
  If G.SingBody Then DefMode := DM_SINGLE
  Else If G.ClassBody Then DefMode := DM_CLASS
  Else If G.Kind = FC_MAIN Then DefMode := DM_TOP
  Else DefMode := DM_INNER;
End;

{ valeur au sommet -> cible T (la valeur reste empilee) }
Procedure GenAssignKeep(T : LongInt);
Var Cnt, Base, V, K, A : LongInt;
Begin
  Case Nd^[T].K Of
    NK_LVAR : Begin Emit(IR_DUP, 4, 0, 0); GenStVar(Nd^[T].A); End;
    NK_IVAR :
      Begin
        V := TmpAlloc(1);
        ESt(TmpD(V));
        ESelf; ESym(Nd^[T].A); ELd(TmpD(V));
        ECall('rb_ivar_set');
        TmpFree(V);
      End;
    NK_GVAR : Begin Emit(IR_DUP, 4, 0, 0); Emit(IR_STBSS, GlobalSlot(Nd^[T].A), M_I4, 4); End;
    NK_CVAR :
      Begin
        V := TmpAlloc(1);
        ESt(TmpD(V));
        ESelf; ESym(Nd^[T].A); ELd(TmpD(V));
        ECall('rb_cvar_set');
        TmpFree(V);
      End;
    NK_CONST :
      Begin
        V := TmpAlloc(1);
        ESt(TmpD(V));
        If Nd^[T].B <> 0 Then GenExpr(Nd^[T].B)
        Else If Nd^[T].C <> 0 Then EPushI(0)
        Else If G.ClassBody Then ESelf
        Else EPushI(0);
        ESym(Nd^[T].A); ELd(TmpD(V));
        ECall('rb_const_set');
        TmpFree(V);
      End;
    NK_CALL :
      Begin
        { a.b = v  ou  a[i] = v : la valeur de l'expression est v }
        V := TmpAlloc(1);
        ESt(TmpD(V));
        If Nd^[T].A = 0 Then ESelf Else GenExpr(Nd^[T].A);
        If NameOf(Nd^[T].B) = '[]' Then
        Begin
          A := Nd^[T].C;
          Cnt := ListLen(A);
          Base := TmpAlloc(Cnt + 1);
          K := 0;
          While A <> 0 Do
          Begin
            GenExpr(A); ESt(TmpD(Base + K)); Inc(K);
            A := Nd^[A].Nx;
          End;
          ELd(TmpD(V)); ESt(TmpD(Base + Cnt));
          ESym(NameId('[]='));
          EPushI(Cnt + 1);
          ELda(TmpD(Base));
          EPushI(QNIL);
          ECall('rb_send');
          TmpFree(Base + 0);
        End
        Else
        Begin
          ESym(NameId(NameOf(Nd^[T].B) + '='));
          EPushI(1);
          ELda(TmpD(V));
          EPushI(QNIL);
          If Nd^[T].E And CF_SAFE <> 0 Then ECall('rb_send_safe') Else ECall('rb_send');
        End;
        EPop;
        ELd(TmpD(V));
        TmpFree(V);
      End;
    NK_MASGN :
      Begin
        ECall('rb_masgn_ary');
        V := TmpAlloc(1);
        Emit(IR_DUP, 4, 0, 0);
        ESt(TmpD(V));
        K := 0;
        A := Nd^[T].A;
        Cnt := ListLen(A);
        While A <> 0 Do
        Begin
          If Nd^[A].K = NK_SPLAT Then
          Begin
            ELd(TmpD(V)); EPushI(K); EPushI(Cnt - K - 1);
            ECall('rb_ary_rest');
            If Nd^[A].A <> 0 Then GenAssignKeep(Nd^[A].A);
            EPop;
          End
          Else
          Begin
            ELd(TmpD(V));
            If (Nd^[T].C >= 0) And (K > Nd^[T].C) Then EPushI(K - Cnt)
            Else EPushI(K);
            ECall('rb_ary_entry');
            GenAssignKeep(A);
            EPop;
          End;
          Inc(K);
          A := Nd^[A].Nx;
        End;
        TmpFree(V);
      End;
    NK_SPLAT :
      Begin
        ECall('rb_splat_to_ary');
        If Nd^[T].A <> 0 Then GenAssignKeep(Nd^[T].A);
      End;
  Else
    GenErr(T, 'cible d''affectation incorrecte');
  End;
End;

Procedure GenOpAsgn(N : LongInt);
Var T, Op, L1, R, A, Cnt, Base, K, Nm : LongInt; S, Fop : String;

  Procedure Combine;
  Begin
    { valeur courante au sommet -> nouvelle valeur }
    GenExpr(Nd^[N].C);
    Fop := FastOp(S);
    If Fop <> '' Then ECall(Fop)
    Else
    Begin
      R := TmpAlloc(1);
      ESt(TmpD(R));
      ESym(NameId(S)); EPushI(1); ELda(TmpD(R)); EPushI(QNIL);
      ECall('rb_send');
      TmpFree(R);
    End;
  End;

Begin
  T := Nd^[N].A; Op := Nd^[N].B;
  S := OP_TEXT[Op];
  If Nd^[T].K In [NK_LVAR, NK_IVAR, NK_GVAR, NK_CVAR, NK_CONST] Then
  Begin
    If (Nd^[T].K = NK_CONST) And (S = '||') Then
    Begin
      ESelf; ESym(Nd^[T].A); ECall('rb_const_defined');
    End
    Else If (Nd^[T].K = NK_CVAR) And (S = '||') Then
    Begin
      ESelf; ESym(Nd^[T].A); ECall('rb_cvar_get0');
    End
    Else GenExpr(T);
    If (S = '||') Or (S = '&&') Then
    Begin
      L1 := NewLabel;
      Emit(IR_DUP, 4, 0, 0);
      If S = '||' Then EJTrue(L1) Else EJFalse(L1);
      EPop;
      GenExpr(Nd^[N].C);
      GenAssignKeep(T);
      ELabel(L1);
      Exit;
    End;
    Combine;
    GenAssignKeep(T);
    Exit;
  End;
  If Nd^[T].K <> NK_CALL Then Begin GenErr(T, 'cible d''affectation incorrecte'); EPushI(QNIL); Exit; End;
  { a.b op= v  /  a[i] op= v : recepteur et indices evalues une fois }
  Nm := Nd^[T].B;
  A := Nd^[T].C;
  Cnt := ListLen(A);
  Base := TmpAlloc(Cnt + 3);
  If Nd^[T].A = 0 Then ESelf Else GenExpr(Nd^[T].A);
  ESt(TmpD(Base));
  K := 0;
  While A <> 0 Do
  Begin
    GenExpr(A); ESt(TmpD(Base + 2 + K)); Inc(K);
    A := Nd^[A].Nx;
  End;
  { lecture }
  ELd(TmpD(Base));
  ESym(Nm);
  EPushI(Cnt);
  If Cnt > 0 Then ELda(TmpD(Base + 2)) Else EPushI(0);
  EPushI(QNIL);
  ECall('rb_send');
  L1 := NewLabel;
  If (S = '||') Or (S = '&&') Then
  Begin
    Emit(IR_DUP, 4, 0, 0);
    If S = '||' Then EJTrue(L1) Else EJFalse(L1);
    EPop;
    GenExpr(Nd^[N].C);
  End
  Else Combine;
  { ecriture : [i..., v] a la suite des indices }
  ESt(TmpD(Base + 1));
  If NameOf(Nm) = '[]' Then
  Begin
    ELd(TmpD(Base + 1)); ESt(TmpD(Base + 2 + Cnt));
    ELd(TmpD(Base));
    ESym(NameId('[]='));
    EPushI(Cnt + 1);
    ELda(TmpD(Base + 2));
    EPushI(QNIL);
    ECall('rb_send');
    EPop;
  End
  Else
  Begin
    ELd(TmpD(Base));
    ESym(NameId(NameOf(Nm) + '='));
    EPushI(1);
    ELda(TmpD(Base + 1));
    EPushI(QNIL);
    ECall('rb_send');
    EPop;
  End;
  ELd(TmpD(Base + 1));
  ELabel(L1);
  TmpFree(Base);
End;

{ ---------------- conditions ---------------- }

Procedure GenCond(N : LongInt; LFalse : LongInt);
Var L : LongInt;
Begin
  Case Nd^[N].K Of
    NK_NOT :
      Begin
        L := NewLabel;
        GenCond(Nd^[N].A, L);
        EJmp(LFalse);
        ELabel(L);
      End;
    NK_AND :
      Begin
        GenCond(Nd^[N].A, LFalse);
        GenCond(Nd^[N].B, LFalse);
      End;
    NK_OR :
      Begin
        L := NewLabel;
        GenExpr(Nd^[N].A);
        EJTrue(L);
        GenCond(Nd^[N].B, LFalse);
        ELabel(L);
      End;
    NK_TRUE : ;
    NK_NIL, NK_FALSE : EJmp(LFalse);
  Else
    GenExpr(N);
    EJFalse(LFalse);
  End;
End;

{ ---------------- begin / rescue / ensure ---------------- }

Procedure GenRescueBody(N : LongInt; R : LongInt);
Var Slot, LC, LE, LRetry, Rs, C, LNext, LBody, Ex, SaveRetry : LongInt;
Begin
  { N : NK_BEGIN ; R : temporaire du resultat }
  Slot := LocalAlloc(16);
  LC := NewLabel; LE := NewLabel; LRetry := NewLabel;
  Ex := LocalAlloc(4);
  ELabel(LRetry);
  Emit(IR_TRYENTER, Slot, LC, 0);
  Inc(G.TryCnt); G.TrySlot[G.TryCnt] := Slot; G.TryEns[G.TryCnt] := 0;
  GenStmts(Nd^[N].A);
  ESt(TmpD(R));
  Dec(G.TryCnt);
  Emit(IR_TRYLEAVE, Slot, 0, 0);
  If Nd^[N].C <> 0 Then Begin GenStmts(Nd^[N].C); ESt(TmpD(R)); End;
  EJmp(LE);
  ELabel(LC);
  Emit(IR_CATCH, 0, 0, 0);
  ECall('rb_rescue_prep');
  ESt(Ex);
  If G.Meth <> 0 Then ESym(G.Meth) Else EPushI(0);
  EStG('$__meth');
  SaveRetry := GL.RetryL;
  GL.RetryL := LRetry;
  Rs := Nd^[N].B;
  While Rs <> 0 Do
  Begin
    LNext := NewLabel; LBody := NewLabel;
    C := Nd^[Rs].A;
    If C = 0 Then
    Begin
      ELd(Ex); EPushI(0);
      ECall('rb_rescue_match');
      EPushI(0); EJCmp(LNext, CC_EQ);
    End
    Else
    Begin
      While C <> 0 Do
      Begin
        ELd(Ex);
        If Nd^[C].K = NK_SPLAT Then Begin GenExpr(Nd^[C].A); ECall('rb_rescue_match_ary'); End
        Else Begin GenExpr(C); ECall('rb_rescue_match'); End;
        EPushI(0); EJCmp(LBody, CC_NE);
        C := Nd^[C].Nx;
      End;
      EJmp(LNext);
    End;
    ELabel(LBody);
    If Nd^[Rs].B <> 0 Then Begin ELd(Ex); GenAssignKeep(Nd^[Rs].B); EPop; End;
    GenStmts(Nd^[Rs].C);
    ESt(TmpD(R));
    EJmp(LE);
    ELabel(LNext);
    Rs := Nd^[Rs].Nx;
  End;
  GL.RetryL := SaveRetry;
  ELd(Ex);
  Emit(IR_INTR, INX_THROWRAW, 0, 0);
  ELabel(LE);
End;

Procedure GenBegin(N : LongInt);
Var R, Slot, LC, LE, Ex : LongInt;
Begin
  If (Nd^[N].D = 0) And (Nd^[N].B = 0) Then
  Begin
    GenStmts(Nd^[N].A);
    If Nd^[N].C <> 0 Then Begin EPop; GenStmts(Nd^[N].C); End;
    Exit;
  End;
  R := TmpAlloc(1);
  If Nd^[N].D = 0 Then
  Begin
    GenRescueBody(N, R);
    ELd(TmpD(R));
    TmpFree(R);
    Exit;
  End;
  { ensure }
  Slot := LocalAlloc(16);
  Ex := LocalAlloc(4);
  LC := NewLabel; LE := NewLabel;
  Emit(IR_TRYENTER, Slot, LC, 0);
  Inc(G.TryCnt); G.TrySlot[G.TryCnt] := Slot; G.TryEns[G.TryCnt] := Nd^[N].D;
  If Nd^[N].B <> 0 Then GenRescueBody(N, R)
  Else
  Begin
    GenStmts(Nd^[N].A); ESt(TmpD(R));
    If Nd^[N].C <> 0 Then Begin GenStmts(Nd^[N].C); ESt(TmpD(R)); End;
  End;
  Dec(G.TryCnt);
  Emit(IR_TRYLEAVE, Slot, 0, 0);
  GenStmtsVoid(Nd^[N].D);
  EJmp(LE);
  ELabel(LC);
  Emit(IR_CATCH, 0, 0, 0);
  ESt(Ex);
  GenStmtsVoid(Nd^[N].D);
  ELd(Ex);
  Emit(IR_INTR, INX_THROWRAW, 0, 0);
  ELabel(LE);
  ELd(TmpD(R));
  TmpFree(R);
End;

{ ---------------- definitions ---------------- }

Procedure GenDef(N : LongInt);
Var F, Mode : LongInt;
Begin
  If (G.FileNo = 0) And (Nd^[N].D And 2 = 0) Then
  Begin
    { prelude : methode jamais appelee }
    ESym(Nd^[N].A);
    Exit;
  End;
  F := NewRubyFn(FC_DEF, N, Nd^[N].E, NameOf(Nd^[N].A));
  If Nd^[N].D And 1 <> 0 Then Mode := DM_SINGLE Else Mode := DefMode;
  If G.ModFunc And (Mode = DM_CLASS) Then Mode := DM_MODFUNC;
  If Nd^[N].D Shr 4 <> 0 Then GenExpr(Nd^[N].D Shr 4) Else ESelf;
  ESym(Nd^[N].A);
  Emit(IR_PUSHFN, F, 0, 0);
  EPushI(Mode);
  ECall('rb_define_method');
End;

Procedure GenClassBody(Body, Sc0 : LongInt; Sing : Boolean);
Var SaveSelf, SaveScope, D : LongInt; SaveCB, SaveSB, SaveMF : Boolean;
Begin
  { classe au sommet de la pile }
  D := LocalAlloc(4);
  ESt(D);
  SaveSelf := G.SelfDisp; SaveScope := G.Scope;
  SaveCB := G.ClassBody; SaveSB := G.SingBody; SaveMF := G.ModFunc;
  G.SelfDisp := D;
  G.Scope := Sc0;
  G.ClassBody := True; G.SingBody := Sing; G.ModFunc := False;
  ScopeEnter(Sc0, 0);
  GenStmts(Body);
  G.SelfDisp := SaveSelf; G.Scope := SaveScope;
  G.ClassBody := SaveCB; G.SingBody := SaveSB; G.ModFunc := SaveMF;
End;

Procedure GenContainer(CP : LongInt);
Begin
  If Nd^[CP].B <> 0 Then GenExpr(Nd^[CP].B)
  Else If Nd^[CP].C <> 0 Then EPushI(0)
  Else If G.ClassBody Then ESelf
  Else EPushI(0);
End;

{ ---------------- defined? ---------------- }

Procedure GenDefined(N : LongInt);
Var E, L1, L2 : LongInt; S : String;
Begin
  E := Nd^[N].A;
  S := '';
  Case Nd^[E].K Of
    NK_LVAR : S := 'local-variable';
    NK_SELF : S := 'self';
    NK_NIL, NK_TRUE, NK_FALSE : S := 'expression';
    NK_ASGN, NK_OPASGN, NK_MASGN : S := 'assignment';
    NK_YIELD :
      Begin
        L1 := NewLabel; L2 := NewLabel;
        EBlkVal; EPushI(QNIL); EJCmp(L1, CC_EQ);
        EStrLitS('yield'); EJmp(L2);
        ELabel(L1); EPushI(QNIL);
        ELabel(L2);
        Exit;
      End;
    NK_IVAR, NK_GVAR, NK_CONST, NK_CVAR, NK_CALL :
      Begin
        L1 := NewLabel; L2 := NewLabel;
        Case Nd^[E].K Of
          NK_IVAR : Begin ESelf; ESym(Nd^[E].A); ECall('rb_ivar_defined'); S := 'instance-variable'; End;
          NK_CVAR : Begin ESelf; ESym(Nd^[E].A); ECall('rb_cvar_defined'); S := 'class variable'; End;
          NK_GVAR : Begin Emit(IR_LDBSS, GlobalSlot(Nd^[E].A), M_I4, 4); S := 'global-variable'; End;
          NK_CONST :
            Begin
              If Nd^[E].B <> 0 Then Begin GenExpr(Nd^[E].B); ESym(Nd^[E].A); ECall('rb_const_defined_under'); End
              Else Begin ESelf; ESym(Nd^[E].A); ECall('rb_const_defined'); End;
              S := 'constant';
            End;
          NK_CALL :
            Begin
              If Nd^[E].A = 0 Then ESelf Else GenExpr(Nd^[E].A);
              ESym(Nd^[E].B);
              ECall('rb_respond_to_raw');
              S := 'method';
            End;
        End;
        EPushI(0); EJCmp(L1, CC_EQ);
        EStrLitS(S); EJmp(L2);
        ELabel(L1); EPushI(QNIL);
        ELabel(L2);
        Exit;
      End;
  Else
    S := 'expression';
  End;
  EStrLitS(S);
End;

{ ---------------- for ---------------- }

Procedure GenFor(N : LongInt);
Var A, I, L1, L2, L3, R, T : LongInt;
Begin
  A := LocalAlloc(4); I := LocalAlloc(4); R := LocalAlloc(4);
  GenExpr(Nd^[N].B);
  Emit(IR_DUP, 4, 0, 0);
  ESt(R);
  ECall('rb_for_ary');
  ESt(A);
  EPushI(0); ESt(I);
  L1 := NewLabel; L2 := NewLabel; L3 := NewLabel;
  T := LocalAlloc(4);
  Inc(G.LoopCnt);
  G.LoopBrk[G.LoopCnt] := L2; G.LoopNext[G.LoopCnt] := L3; G.LoopTry[G.LoopCnt] := G.TryCnt;
  GL.LoopRes[G.LoopCnt] := T;
  ELd(R); ESt(T);
  ELabel(L1);
  ELd(I); ELd(A); ECall('rb_ary_len'); EJCmp(L2, CC_GE);
  ELd(A); ELd(I); ECall('rb_ary_entry');
  GenAssignKeep(Nd^[N].A);
  EPop;
  GenStmtsVoid(Nd^[N].C);
  ELabel(L3);
  ELd(I); Emit(IR_ADDI, 1, 0, 0); ESt(I);
  EJmp(L1);
  ELabel(L2);
  Dec(G.LoopCnt);
  ELd(T);
End;

{ ---------------- expressions ---------------- }

Procedure GenCase(N : LongInt);
Var L1, L2, L3, K, V, W, R : LongInt;
Begin
  L2 := NewLabel;
  V := TmpAlloc(1);
  R := TmpAlloc(1);
  If Nd^[N].A <> 0 Then Begin GenExpr(Nd^[N].A); ESt(TmpD(V)); End;
  K := Nd^[N].B;
  While K <> 0 Do
  Begin
    L1 := NewLabel; L3 := NewLabel;
    W := Nd^[K].A;
    While W <> 0 Do
    Begin
      If Nd^[W].K = NK_SPLAT Then
      Begin
        GenExpr(Nd^[W].A);
        If Nd^[N].A <> 0 Then ELd(TmpD(V)) Else EPushI(QUNDEF);
        ECall('rb_case_splat');
        EJTrue(L3);
      End
      Else If Nd^[N].A <> 0 Then
      Begin
        GenExpr(W); ELd(TmpD(V));
        ECall('rb_op_eqq');
        EJTrue(L3);
      End
      Else
      Begin
        GenExpr(W);
        EJTrue(L3);
      End;
      W := Nd^[W].Nx;
    End;
    EJmp(L1);
    ELabel(L3);
    GenStmts(Nd^[K].B);
    ESt(TmpD(R));
    EJmp(L2);
    ELabel(L1);
    K := Nd^[K].Nx;
  End;
  GenStmts(Nd^[N].C);
  ESt(TmpD(R));
  ELabel(L2);
  ELd(TmpD(R));
  TmpFree(V);
End;

Procedure GenDStr(N : LongInt);
Var K : LongInt;
Begin
  K := Nd^[N].A;
  If (Nd^[N].K = NK_DSYM) And (K <> 0) And (Nd^[K].K = NK_DSTR) Then K := Nd^[K].A;
  If (Nd^[N].K = NK_DSYM) And (K <> 0) And (Nd^[K].K = NK_STR) And (Nd^[K].Nx = 0) Then
  Begin
    ESym(NameId(SLitStr(Nd^[K].A)));
    Exit;
  End;
  EPushI(0); EPushI(0);
  ECall('rb_str_lit');
  While K <> 0 Do
  Begin
    If Nd^[K].K = NK_STR Then
    Begin
      Emit(IR_PUSHDATA, StrDataOf(Nd^[K].A), 0, 0);
      EPushI(SLitLen^[Nd^[K].A]);
      ECall('rb_str_cat_lit');
    End
    Else
    Begin
      GenExpr(K);
      ECall('rb_str_append_obj');
    End;
    K := Nd^[K].Nx;
  End;
  If Nd^[N].K = NK_DSYM Then ECall('rb_str_to_sym')
  Else If Nd^[N].K = NK_DREGEX Then Begin EPushI(Nd^[N].B); ECall('rb_regex_new'); End
  Else If Nd^[N].K = NK_XSTR Then GenErr(N, 'commandes `...` non prises en charge');
End;

Procedure GenJump(N : LongInt);
Begin
  Case Nd^[N].K Of
    NK_BREAK :
      Begin
        If G.LoopCnt > 0 Then
        Begin
          GenExpr(Nd^[N].A);
          ESt(GL.LoopRes[G.LoopCnt]);
          LeaveTries(G.LoopTry[G.LoopCnt]);
          EJmp(G.LoopBrk[G.LoopCnt]);
        End
        Else If G.Kind = FC_BLOCK Then
        Begin
          If Sc^[FcScope^[G.Fn]].Lambda Then
          Begin
            GenExpr(Nd^[N].A); ESt(G.RetSlot);
            LeaveTries(0);
            EJmp(G.EpiLabel);
          End
          Else
          Begin
            ELd(GL.ProcD);
            GenExpr(Nd^[N].A);
            ECall('rb_break');
            EPop;
          End;
        End
        Else GenErr(N, 'break hors d''une boucle ou d''un bloc');
      End;
    NK_NEXT :
      Begin
        If G.LoopCnt > 0 Then
        Begin
          LeaveTries(G.LoopTry[G.LoopCnt]);
          EJmp(G.LoopNext[G.LoopCnt]);
        End
        Else If G.Kind = FC_BLOCK Then
        Begin
          GenExpr(Nd^[N].A); ESt(G.RetSlot);
          LeaveTries(0);
          EJmp(G.EpiLabel);
        End
        Else GenErr(N, 'next hors d''une boucle ou d''un bloc');
      End;
    NK_RETURN :
      Begin
        If (G.Kind = FC_BLOCK) And Not Sc^[FcScope^[G.Fn]].Lambda Then
        Begin
          If GL.MtagD <> 0 Then ELd(GL.MtagD) Else EPushI(0);
          GenExpr(Nd^[N].A);
          ECall('rb_return');
          EPop;
        End
        Else If G.Kind = FC_MAIN Then
        Begin
          ECall('rb_finish');
          EPop;
        End
        Else
        Begin
          GenExpr(Nd^[N].A);
          ESt(G.RetSlot);
          LeaveTries(0);
          EJmp(G.EpiLabel);
        End;
      End;
  End;
  EPushI(QNIL);
End;

Procedure GenExpr(N : LongInt);
Var L1, L2, L3, K, T : LongInt; S : String; Live : Boolean;
Begin
  If N = 0 Then Begin EPushI(QNIL); Exit; End;
  Case Nd^[N].K Of
    NK_INT : EFix(Nd^[N].A);
    NK_BIGINT :
      Begin
        Emit(IR_PUSHDATA, StrDataOf(Nd^[N].A), 0, 0);
        EPushI(Nd^[N].B); EPushI(Nd^[N].C);
        ECall('rb_big_from_cstr');
      End;
    NK_FLOAT : EFloatLit(N);
    NK_STR : EStrLit(Nd^[N].A);
    NK_DSTR, NK_DSYM, NK_DREGEX, NK_XSTR : GenDStr(N);
    NK_REGEX :
      Begin
        EStrLit(Nd^[N].A);
        EPushI(Nd^[N].B);
        ECall('rb_regex_new');
      End;
    NK_SYM : ESym(Nd^[N].A);
    NK_ARRAY : GenArrayOf(Nd^[N].A);
    NK_HASH :
      Begin
        ECall('rb_hash_new');
        K := Nd^[N].A;
        While K <> 0 Do
        Begin
          Emit(IR_DUP, 4, 0, 0);
          If Nd^[K].K = NK_DSPLAT Then
          Begin
            GenExpr(Nd^[K].A);
            ECall('rb_hash_merge_into');
          End
          Else
          Begin
            GenExpr(Nd^[K].A);
            GenExpr(Nd^[K].B);
            ECall('rb_hash_aset');
          End;
          EPop;
          K := Nd^[K].Nx;
        End;
      End;
    NK_RANGE :
      Begin
        GenExpr(Nd^[N].A); GenExpr(Nd^[N].B);
        If Nd^[N].C <> 0 Then EPushI(QTRUE) Else EPushI(QFALSE);
        ECall('rb_range_new');
      End;
    NK_NIL : EPushI(QNIL);
    NK_TRUE : EPushI(QTRUE);
    NK_FALSE : EPushI(QFALSE);
    NK_SELF : ESelf;
    NK_LVAR : GenLdVar(Nd^[N].A);
    NK_IVAR : Begin ESelf; ESym(Nd^[N].A); ECall('rb_ivar_get'); End;
    NK_GVAR : Emit(IR_LDBSS, GlobalSlot(Nd^[N].A), M_I4, 4);
    NK_CVAR : Begin ESelf; ESym(Nd^[N].A); ECall('rb_cvar_get'); End;
    NK_NTHREF : Begin EFix(Nd^[N].A); ECall('rb_nth_ref'); End;
    NK_CONST :
      Begin
        If Nd^[N].B <> 0 Then Begin GenExpr(Nd^[N].B); ESym(Nd^[N].A); ECall('rb_const_get_under'); End
        Else If Nd^[N].C <> 0 Then Begin EPushI(0); ESym(Nd^[N].A); ECall('rb_const_get_under'); End
        Else Begin ESelf; ESym(Nd^[N].A); ECall('rb_const_get'); End;
      End;
    NK_ASGN :
      Begin
        GenExpr(Nd^[N].B);
        GenAssignKeep(Nd^[N].A);
      End;
    NK_OPASGN : GenOpAsgn(N);
    NK_MASGN :
      Begin
        GenExpr(Nd^[N].B);
        GenAssignKeep(N);
      End;
    NK_CALL : GenCall(N);
    NK_SUPER : GenSuper(N);
    NK_YIELD : GenYield(N);
    NK_NOT :
      Begin
        L1 := NewLabel; L2 := NewLabel;
        GenCond(Nd^[N].A, L1);
        EPushI(QFALSE); EJmp(L2);
        ELabel(L1); EPushI(QTRUE);
        ELabel(L2);
      End;
    NK_AND, NK_OR :
      Begin
        L1 := NewLabel;
        GenExpr(Nd^[N].A);
        Emit(IR_DUP, 4, 0, 0);
        If Nd^[N].K = NK_AND Then EJFalse(L1) Else EJTrue(L1);
        EPop;
        GenExpr(Nd^[N].B);
        ELabel(L1);
      End;
    NK_DEFINED : GenDefined(N);
    NK_BLOCK : GenProc(N, True);
    NK_IF :
      If (G.FileNo = 0) And LazyGuard(N, Live) Then
      Begin
        If Live Then GenStmts(Nd^[N].B) Else EPushI(QNIL);
      End
      Else
      Begin
        L1 := NewLabel; L2 := NewLabel;
        GenCond(Nd^[N].A, L1);
        GenStmts(Nd^[N].B);
        EJmp(L2);
        ELabel(L1);
        GenStmts(Nd^[N].C);
        ELabel(L2);
      End;
    NK_WHILE :
      Begin
        L1 := NewLabel; L2 := NewLabel; L3 := NewLabel;
        T := LocalAlloc(4);
        EPushI(QNIL); ESt(T);
        Inc(G.LoopCnt);
        G.LoopBrk[G.LoopCnt] := L2; G.LoopNext[G.LoopCnt] := L1; G.LoopTry[G.LoopCnt] := G.TryCnt;
        GL.LoopRes[G.LoopCnt] := T;
        If Nd^[N].C <> 0 Then EJmp(L3);
        ELabel(L1);
        If Nd^[N].D <> 0 Then
        Begin
          GenExpr(Nd^[N].A); EJTrue(L2);
        End
        Else GenCond(Nd^[N].A, L2);
        ELabel(L3);
        GenStmtsVoid(Nd^[N].B);
        EJmp(L1);
        ELabel(L2);
        Dec(G.LoopCnt);
        ELd(T);
      End;
    NK_FOR : GenFor(N);
    NK_CASE : GenCase(N);
    NK_BREAK, NK_NEXT, NK_RETURN : GenJump(N);
    NK_REDO : Begin GenErr(N, 'redo n''est pas pris en charge'); EPushI(QNIL); End;
    NK_RETRY :
      Begin
        If GL.RetryL = 0 Then GenErr(N, 'retry hors d''une clause rescue')
        Else EJmp(GL.RetryL);
        EPushI(QNIL);
      End;
    NK_BEGIN : GenBegin(N);
    NK_DEF : GenDef(N);
    NK_CLASS :
      If (G.FileNo = 0) And Not ClassLive(N) Then EPushI(QNIL)
      Else
      Begin
        GenContainer(Nd^[N].A);
        ESym(Nd^[Nd^[N].A].A);
        If Nd^[N].B <> 0 Then GenExpr(Nd^[N].B) Else EPushI(QUNDEF);
        ECall('rb_define_class');
        GenClassBody(Nd^[N].C, Nd^[N].D, False);
      End;
    NK_MODULE :
      If (G.FileNo = 0) And Not ClassLive(N) Then EPushI(QNIL)
      Else
      Begin
        GenContainer(Nd^[N].A);
        ESym(Nd^[Nd^[N].A].A);
        ECall('rb_define_module');
        GenClassBody(Nd^[N].C, Nd^[N].D, False);
      End;
    NK_SCLASS :
      Begin
        GenExpr(Nd^[N].A);
        GenClassBody(Nd^[N].C, Nd^[N].D, True);
      End;
    NK_ALIAS :
      Begin
        ESelf; ESym(Nd^[N].A); ESym(Nd^[N].B); EPushI(DefMode);
        ECall('rb_alias');
      End;
    NK_SPLAT :
      Begin
        GenExpr(Nd^[N].A);
        ECall('rb_splat_to_ary');
      End;
    NK_METHNAME : If G.Meth <> 0 Then ESym(G.Meth) Else EPushI(QNIL);
    NK_FILE :
      Begin
        K := (Nd^[N].Cl Shr 16) And $FF;
        If Opt.FullPaths Then S := SrcName[K] Else S := FileBase(SrcName[K]);
        EStrLitS(S);
      End;
    NK_SEQ :
      If Nd^[N].E <> 0 Then
      Begin
        K := G.Scope;
        G.Scope := Nd^[N].E;
        ScopeEnter(G.Scope, 0);
        GenStmts(Nd^[N].A);
        G.Scope := K;
      End
      Else GenStmts(Nd^[N].A);
    NK_BLOCKPASS : Begin GenErr(N, '&bloc inattendu'); EPushI(QNIL); End;
  Else
    GenErr(N, 'construction non prise en charge (' + IStr(Nd^[N].K) + ')');
    EPushI(QNIL);
  End;
End;

Procedure GenStmts(N : LongInt);
Begin
  If N = 0 Then Begin EPushI(QNIL); Exit; End;
  While N <> 0 Do
  Begin
    ELine(N);
    If (Nd^[N].K = NK_CALL) And (Nd^[N].A = 0) And (Nd^[N].C = 0) And G.ClassBody And (NameOf(Nd^[N].B) = 'module_function') Then
      G.ModFunc := True;
    GenExpr(N);
    If Nd^[N].Nx <> 0 Then EPop;
    N := Nd^[N].Nx;
  End;
End;

Procedure GenStmtsVoid(N : LongInt);
Begin
  If N = 0 Then Exit;
  GenStmts(N);
  EPop;
End;

{ ---------------- parametres ---------------- }

Procedure ArgAt(I : LongInt);
Begin
  ELd(GL.ArgvD);
  ELdFld(4 * I);
End;

{ argument d'indice argc - K }
Procedure ArgFromEnd(K : LongInt);
Begin
  ELd(GL.ArgvD);
  ELd(GL.ArgcD);
  EPushI(K);
  Emit(IR_BIN, BO_SUB, OK_I4, 0);
  EPushI(4);
  Emit(IR_BIN, BO_MUL, OK_I4, 0);
  Emit(IR_BIN, BO_ADD, OK_I4, 0);
  Emit(IR_LDIND, M_I4, 4, 0);
End;

Procedure BindDestr(P : LongInt);
Var Sub, K, T : LongInt;
Begin
  { valeur au sommet : tableau a deconstruire }
  ECall('rb_masgn_ary');
  T := LocalAlloc(4);
  ESt(T);
  Sub := Nd^[P].C;
  K := 0;
  While Sub <> 0 Do
  Begin
    If Nd^[Sub].B = PK_REST Then
    Begin
      ELd(T); EPushI(K); EPushI(ListLen(Nd^[Sub].Nx)); ECall('rb_ary_rest');
    End
    Else Begin ELd(T); EPushI(K); ECall('rb_ary_entry'); End;
    If Nd^[Sub].B = PK_DESTR Then BindDestr(Sub) Else GenStVar(Nd^[Sub].D);
    Inc(K);
    Sub := Nd^[Sub].Nx;
  End;
End;

Procedure BindParams(PsN : LongInt; IsBlock : Boolean);
Var P, NPre, NOpt, NPost, I, J, L1, L2, KwH, Min, Max, Cnt : LongInt; Rest, HasKw, Strict : Boolean;
Begin
  If PsN = 0 Then P := 0 Else P := Nd^[PsN].A;
  NPre := 0; NOpt := 0; NPost := 0; Rest := False; HasKw := False; Cnt := 0;
  While P <> 0 Do
  Begin
    Case Nd^[P].B Of
      PK_REQ, PK_DESTR : Begin Inc(NPre); Inc(Cnt); End;
      PK_OPT : Begin Inc(NOpt); Inc(Cnt); End;
      PK_REST : Begin Rest := True; Inc(Cnt); End;
      PK_POST : Begin Inc(NPost); Inc(Cnt); End;
      PK_KEY, PK_KEYREQ, PK_KWREST : HasKw := True;
    End;
    P := Nd^[P].Nx;
  End;
  Strict := Not IsBlock Or Sc^[FcScope^[G.Fn]].Lambda;
  If Not Strict And (Cnt > 1) Then
  Begin
    { |a, b| avec un seul tableau : eclatement }
    ELda(GL.ArgcD);
    ELda(GL.ArgvD);
    ECall('rb_block_splat');
    EPop;
  End;
  KwH := 0;
  If HasKw Then
  Begin
    KwH := LocalAlloc(4);
    ELda(GL.ArgcD); ELd(GL.ArgvD); EPushI(NPre + NPost);
    ECall('rb_kwhash');
    ESt(KwH);
  End;
  If Strict Then
  Begin
    Min := NPre + NPost;
    If Rest Then Max := -1 Else Max := Min + NOpt;
    ELd(GL.ArgcD); EPushI(Min); EPushI(Max);
    ECall('rb_check_arity');
    EPop;
  End;
  If PsN = 0 Then Exit;
  P := Nd^[PsN].A;
  I := 0; J := 0;
  While P <> 0 Do
  Begin
    Case Nd^[P].B Of
      PK_REQ, PK_DESTR :
        Begin
          If Strict Then ArgAt(I)
          Else Begin ELd(GL.ArgcD); ELd(GL.ArgvD); EPushI(I); ECall('rb_arg_or_nil'); End;
          If Nd^[P].B = PK_DESTR Then BindDestr(P) Else GenStVar(Nd^[P].D);
          Inc(I);
        End;
      PK_POST :
        Begin
          If Strict Then ArgFromEnd(NPost - J)
          Else
          Begin
            ELd(GL.ArgcD); ELd(GL.ArgvD); EPushI(NPost - J); EPushI(I + J);
            ECall('rb_arg_post');
          End;
          GenStVar(Nd^[P].D);
          Inc(J);
        End;
      PK_OPT :
        Begin
          L1 := NewLabel; L2 := NewLabel;
          ELd(GL.ArgcD);
          If Strict Then EPushI(I + NPost + 1) Else EPushI(I + 1);
          EJCmp(L1, CC_LT);
          ArgAt(I);
          EJmp(L2);
          ELabel(L1);
          GenExpr(Nd^[P].C);
          ELabel(L2);
          GenStVar(Nd^[P].D);
          Inc(I);
        End;
      PK_REST :
        Begin
          ELd(GL.ArgcD); ELd(GL.ArgvD); EPushI(NPre); EPushI(NOpt); EPushI(NPost);
          ECall('rb_rest_args');
          GenStVar(Nd^[P].D);
          I := NPre + NOpt;
        End;
      PK_KEY, PK_KEYREQ :
        Begin
          L1 := NewLabel;
          ELd(KwH); ESym(Nd^[P].A);
          If Nd^[P].B = PK_KEYREQ Then EPushI(1) Else EPushI(0);
          ECall('rb_kw_get');
          If Nd^[P].B = PK_KEY Then
          Begin
            Emit(IR_DUP, 4, 0, 0);
            EPushI(QUNDEF);
            EJCmp(L1, CC_NE);
            EPop;
            GenExpr(Nd^[P].C);
            ELabel(L1);
          End;
          GenStVar(Nd^[P].D);
        End;
      PK_KWREST :
        Begin
          ELd(KwH); ECall('rb_kw_rest');
          GenStVar(Nd^[P].D);
        End;
      PK_BLOCK :
        Begin
          If G.Kind = FC_BLOCK Then ELd(8) Else EBlkVal;
          GenStVar(Nd^[P].D);
        End;
    End;
    P := Nd^[P].Nx;
  End;
  If (Max = 0) And (Min = 0) Then ;
End;

{ ---------------- fonctions ---------------- }

Procedure ResetG(F : LongInt);
Begin
  FillChar(G, SizeOf(G), 0);
  FillChar(GL, SizeOf(GL), 0);
  G.Fn := F; CurFn := F;
  G.Kind := FcKind^[F];
  G.Scope := FcScope^[F];
  G.FileNo := FcFile^[F];
  G.Cref := FcCref^[F];
  G.LastLine := -1;
  IRCnt := 0;
End;

Procedure FinishFn(F : LongInt);
Begin
  PatchTemps;
  Fn^[F]^.Frame := G.Frame;
  If ErrCnt = 0 Then BackendFunc(F) Else IRCnt := 0;
  Fn^[F]^.Done := True;
End;

Procedure GenRubyDef(F : LongInt);
Var N, S, Slot, LC, LineSave : LongInt;
Begin
  N := FcNode^[F];
  S := Nd^[N].E;
  G.Meth := Nd^[N].A;
  G.SelfDisp := 20; G.BlkDisp := 8;
  { argc et argv : directement les parametres de la pile }
  GL.ArgcD := 16; GL.ArgvD := 12;
  G.RetSlot := LocalAlloc(4);
  G.EpiLabel := NewLabel;
  GL.MethSave := LocalAlloc(4);
  If ScF(S) And SF_SUPER <> 0 Then
  Begin
    GL.OwnerD := LocalAlloc(4);
    ECall('rb_cur_owner');
    ESt(GL.OwnerD);
  End;
  LineSave := 0;
  If G.FileNo <> 0 Then
  Begin
    ELdG('$__meth'); ESt(GL.MethSave);
    ESym(G.Meth); EStG('$__meth');
    LineSave := LocalAlloc(4);
    ELdG('$__line'); ESt(LineSave);
  End;
  ScopeEnter(S, 0);
  BindParams(Nd^[N].B, False);
  LC := 0; Slot := 0;
  If ScF(S) And SF_TAG <> 0 Then
  Begin
    Slot := LocalAlloc(16);
    LC := NewLabel;
    GL.MtagD := LocalAlloc(4);
    ELda(Slot); ESt(GL.MtagD);
    Emit(IR_TRYENTER, Slot, LC, 0);
    Inc(G.TryCnt); G.TrySlot[G.TryCnt] := Slot; G.TryEns[G.TryCnt] := 0;
  End;
  GenStmts(Nd^[N].C);
  ESt(G.RetSlot);
  If Slot <> 0 Then
  Begin
    Dec(G.TryCnt);
    Emit(IR_TRYLEAVE, Slot, 0, 0);
    EJmp(G.EpiLabel);
    ELabel(LC);
    Emit(IR_CATCH, 0, 0, 0);
    ELda(Slot);
    ECall('rb_return_check');
    ESt(G.RetSlot);
  End;
  ELabel(G.EpiLabel);
  If LineSave <> 0 Then
  Begin
    ELd(GL.MethSave); EStG('$__meth');
    ELd(LineSave); EStG('$__line');
  End;
  Emit(IR_RET, 16, VK_I4, G.RetSlot);
End;

Procedure GenRubyBlock(F : LongInt);
Var B, S : LongInt;
Begin
  B := FcNode^[F];
  S := Nd^[B].C;
  G.Meth := FcMeth^[F];
  GL.ProcD := 20;
  G.SelfDisp := LocalAlloc(4);
  G.BlkDisp := LocalAlloc(4);
  GL.MtagD := LocalAlloc(4);
  GL.OwnerD := LocalAlloc(4);
  { argc et argv : directement les parametres de la pile }
  GL.ArgcD := 16; GL.ArgvD := 12;
  ELd(20); ELdFld(PR_SELF); ESt(G.SelfDisp);
  ELd(20); ELdFld(PR_MBLK); ESt(G.BlkDisp);
  ELd(20); ELdFld(PR_MTAG); ESt(GL.MtagD);
  ELd(20); ELdFld(PR_OWNER); ESt(GL.OwnerD);
  G.RetSlot := LocalAlloc(4);
  G.EpiLabel := NewLabel;
  ScopeEnter(S, -1);
  BindParams(Nd^[B].A, True);
  GenStmts(Nd^[B].B);
  ESt(G.RetSlot);
  ELabel(G.EpiLabel);
  Emit(IR_RET, 16, VK_I4, G.RetSlot);
End;

{ registre des methodes de la bibliotheque (directives #!m) }
Procedure GenRegistry;
Var I : LongInt;
Begin
  For I := 0 To DirCnt - 1 Do
    If IsUsed(DirName^[I]) And Not (OptClass(DirCls^[I]) And Not IsUsed(DirCls^[I])) Then
    Begin
      Emit(IR_LDBSS, GlobalSlot(NameId('$__c' + NameOf(DirCls^[I]))), M_I4, 4);
      ESym(DirName^[I]);
      Emit(IR_PUSHFN, RFnN(DirFn^[I]), 0, 0);
      EPushI(DirKind^[I]);
      ECall('rb_define_method');
      EPop;
    End;
End;

Procedure GenMain(F : LongInt);
Begin
  G.Meth := 0;
  G.SelfDisp := LocalAlloc(4);
  G.BlkDisp := 0;
  G.RetSlot := LocalAlloc(4);
  G.EpiLabel := NewLabel;
  Emit(IR_ENTRYOS, 0, 0, 0);
  ECall('rb_init');
  ESt(G.SelfDisp);
  GenRegistry;
  { prelude }
  G.FileNo := 0;
  G.Scope := PreludeScope;
  ScopeEnter(PreludeScope, 0);
  GenStmtsVoid(PreludeAst);
  ECall('rb_init2');
  EPop;
  { programme }
  G.FileNo := 1;
  G.Scope := UserScope;
  G.LastLine := -1;
  ScopeEnter(UserScope, 0);
  GenStmtsVoid(UserAst);
  ECall('rb_finish');
  EPop;
  ELabel(G.EpiLabel);
  Emit(IR_RET, 0, VK_NONE, G.RetSlot);
End;

Procedure GenFunction(F : LongInt);
Begin
  ResetG(F);
  Case FcKind^[F] Of
    FC_MAIN : GenMain(F);
    FC_DEF : GenRubyDef(F);
    FC_BLOCK : GenRubyBlock(F);
    FC_RAW : Begin G.Raw := True; GenRawFn(F); End;
  End;
  FinishFn(F);
End;

Procedure GenAllFunctions;
Begin
  While FnQHead < FnQCnt Do
  Begin
    GenFunction(FnQueue^[FnQHead]);
    Inc(FnQHead);
    If ErrLimitHit Then Exit;
  End;
End;

{ ==================================================================== }
{ Partie 12 - Chargement des sources, bibliotheque, ligne de commande  }
{ ==================================================================== }

Var
  TimeStart, TimeStep : LongInt;
  ExeSize : LongInt;
  MainDir : String;
  RawTop, RawScope : LongInt;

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

{ ---------------- pretraitement de la bibliotheque brute ----------------
  #IF OS2 / #IF NOT DOS / #ELSIF WIN32 / #ELSE / #END : selection selon
  la cible ; #!m Classe nom fonction [sorte] : methode de la
  bibliotheque ; #!x nom DLL fonction : fonction externe ; #!c NOM
  valeur : constante. Les lignes retirees restent vides (numeros). }

Function PlatName(Const S : String) : Boolean;
Begin
  Case Opt.Platform Of
    PL_OS2 : PlatName := S = 'OS2';
    PL_WIN32 : PlatName := (S = 'WIN32') Or (S = 'WINDOWS');
    PL_DOS : PlatName := (S = 'DOS') Or (S = 'MSDOS');
    PL_LINUX : PlatName := S = 'LINUX';
  Else PlatName := False;
  End;
End;

Function Word1(Var S : String) : String;
Var I : LongInt; R : String;
Begin
  While (S <> '') And (S[1] <= ' ') Do Delete(S, 1, 1);
  I := 1;
  While (I <= Length(S)) And (S[I] > ' ') Do Inc(I);
  R := Copy(S, 1, I - 1);
  Delete(S, 1, I - 1);
  Word1 := R;
End;

Procedure AddDirective(Var S : String; LineNo : LongInt);
Var K, A, B, C, D : String; V : LongInt; E : Integer;
Begin
  K := Word1(S);
  A := Word1(S); B := Word1(S); C := Word1(S); D := Word1(S);
  If K = '#!m' Then
  Begin
    If DirCnt >= DirCap1 Then Grow(Pointer(DirCls), DirCap1, DirCnt + 1, 4);
    If DirCnt >= DirCap2 Then Grow(Pointer(DirName), DirCap2, DirCnt + 1, 4);
    If DirCnt >= DirCap3 Then Grow(Pointer(DirFn), DirCap3, DirCnt + 1, 4);
    If DirCnt >= DirCap4 Then Grow(Pointer(DirKind), DirCap4, DirCnt + 1, 4);
    Begin GTmp := NameId(A); DirCls^[DirCnt] := GTmp End;
    Begin GTmp := NameId(B); DirName^[DirCnt] := GTmp End;
    Begin GTmp := NameId(C); DirFn^[DirCnt] := GTmp End;
    If D = 's' Then DirKind^[DirCnt] := DM_SINGLE Else DirKind^[DirCnt] := DM_CLASS;
    Inc(DirCnt);
  End
  Else If K = '#!x' Then
  Begin
    V := NameId(A);
    NeedName(ExtDll, RawCap4, V);
    NeedName(ExtFun, RawCap5, V);
    Begin GTmp := NameId(B); ExtDll^[V] := GTmp End;
    Begin GTmp := NameId(C); ExtFun^[V] := GTmp End;
  End
  Else If K = '#!c' Then
  Begin
    V := NameId(A);
    NeedName(RawConstV, RawCap3, V);
    If V >= RawConstCap Then Grow(Pointer(RawConstDef), RawConstCap, V + 1, 1);
    Val(B, RawConstV^[V], E);
    If E <> 0 Then ErrorAt(LineNo, 1, 'constante brute incorrecte : ' + B);
    RawConstDef^[V] := 1;
  End
  Else If K = '#!u' Then
  Begin
    { noms toujours utilises (appeles par la bibliotheque) }
    While A <> '' Do Begin MarkUsed(NameId(A)); A := B; B := C; C := D; D := Word1(S); End;
  End;
End;

Procedure Preprocess(Var Src, Dst : TBuf);
Var I, St, LineNo, Depth, K : LongInt; S, W, U : String;
    Act, Done : Array[0..31] Of Boolean; Cur, Cond, Neg : Boolean;
Begin
  BufInit(Dst);
  I := 0; LineNo := 1; Depth := 0; Cur := True;
  Act[0] := True;
  While I < Src.Len Do
  Begin
    St := I;
    While (I < Src.Len) And (Src.P^[I] <> 10) Do Inc(I);
    S := '';
    For K := St To I - 1 Do If Length(S) < 255 Then S := S + Chr(Src.P^[K]);
    U := S;
    While (U <> '') And (U[1] = ' ') Do Delete(U, 1, 1);
    If (Copy(U, 1, 3) = '#IF') Or (Copy(U, 1, 6) = '#ELSIF') Then
    Begin
      W := Word1(U);
      W := Word1(U);
      Neg := W = 'NOT';
      If Neg Then W := Word1(U);
      Cond := PlatName(W);
      While U <> '' Do
      Begin
        W := Word1(U);
        If W = 'OR' Then Begin W := Word1(U); Cond := Cond Or PlatName(W); End;
      End;
      If Neg Then Cond := Not Cond;
      If Copy(S, 1, 3) = '#IF' Then
      Begin
        Inc(Depth);
        Act[Depth] := Cur;
        Done[Depth] := Cond;
        Cur := Cur And Cond;
      End
      Else
      Begin
        Cur := Act[Depth] And Cond And Not Done[Depth];
        If Cond Then Done[Depth] := True;
      End;
      S := '';
    End
    Else If Copy(U, 1, 5) = '#ELSE' Then
    Begin
      Cur := Act[Depth] And Not Done[Depth];
      Done[Depth] := True;
      S := '';
    End
    Else If Copy(U, 1, 4) = '#END' Then
    Begin
      Cur := Act[Depth];
      If Depth > 0 Then Dec(Depth);
      S := '';
    End
    Else If Not Cur Then S := ''
    Else If Copy(U, 1, 2) = '#!' Then
    Begin
      AddDirective(U, LineNo);
      S := '';
    End
    Else
      For K := St To I - 1 Do BufB(Dst, Src.P^[K]);
    BufB(Dst, 10);
    Inc(I);
    Inc(LineNo);
  End;
End;

{ ---------------- lecture des sources ---------------- }

Procedure ShiftLines(T0, Ofs : LongInt);
Var I : LongInt;
Begin
  For I := T0 To TokCnt - 1 Do TokLn^[I] := TokLn^[I] + Ofs;
End;

Function ParseTokens(T0, ScopeKind : LongInt; Var Scope : LongInt) : LongInt;
Var SaveTP, SaveScope, SaveDef, SaveCls, SaveDo, SaveCmd, SavePipe : LongInt;
Begin
  SaveTP := TP; SaveScope := CurScope; SaveDef := InDef; SaveCls := InClass;
  SaveDo := NoDo; SaveCmd := NoCmd; SavePipe := NoPipe;
  TP := T0;
  CurScope := NewScope(ScopeKind, 0);
  Scope := CurScope;
  InDef := 0; InClass := 0; NoDo := 0; NoCmd := 0; NoPipe := 0;
  ParseTokens := ParseStmts(False);
  If TK <> TK_EOF Then ErrUnexpected;
  TP := SaveTP; CurScope := SaveScope; InDef := SaveDef; InClass := SaveCls;
  NoDo := SaveDo; NoCmd := SaveCmd; NoPipe := SavePipe;
End;

Function LexSourceFile(Const Path : String; FileNo : LongInt) : LongInt;
Var B : TBuf; I, N : LongInt;
Begin
  LexSourceFile := -1;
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
  LxUtf := Opt.Platform <> PL_LINUX;
  LexSourceFile := LexBuffer(B.P, B.Len, FileNo);
  PrgLine(N);
End;

Function SameFile(Const A, B : String) : Boolean;
Begin
  SameFile := UpStr(A) = UpStr(B);
End;

Procedure RequireFile(Const Name : String; Relative : Boolean; Var Res : LongInt; Ln, Cl : LongInt);
Var P, Dir : String; I, T0, Sc0, Body, N : LongInt;
Begin
  Res := 0;
  P := Name;
  If (Length(P) < 3) Or (LoStr(Copy(P, Length(P) - 2, 3)) <> '.rb') Then P := P + '.rb';
  I := (Cl Shr 16) And $FF;
  If (I >= 1) And (I <= SrcCnt) Then Dir := FileDir(SrcName[I]) Else Dir := MainDir;
  If Not ((P <> '') And ((P[1] = '/') Or (P[1] = '\') Or ((Length(P) > 1) And (P[2] = ':')))) Then P := Dir + P;
  If Not FileExists(P) Then
  Begin
    If FileExists(UpStr(P)) Then P := UpStr(P)
    Else
    Begin
      { require "nom" : repertoires de /I: }
      Dir := '';
      If Not Relative Then
        For I := 1 To Opt.IncCnt Do
          If Dir = '' Then
          Begin
            Dir := Opt.IncDirs[I] + Name;
            If (Length(Dir) < 3) Or (LoStr(Copy(Dir, Length(Dir) - 2, 3)) <> '.rb') Then Dir := Dir + '.rb';
            If FileExists(Dir) Then P := Dir
            Else If FileExists(UpStr(Dir)) Then P := UpStr(Dir)
            Else Dir := '';
          End;
      If Dir = '' Then
      Begin
        If Relative Then ErrorAt(Ln, Cl, 'fichier introuvable : ' + P);
        Exit;
      End;
    End;
  End;
  For I := 1 To SrcCnt Do
    If SameFile(SrcName[I], P) Then
    Begin
      Res := NewNode(NK_FALSE, Ln, Cl);
      Exit;
    End;
  If SrcCnt >= MAX_FILES Then Begin ErrorAt(Ln, Cl, 'trop de fichiers'); Exit; End;
  Inc(SrcCnt);
  SrcName[SrcCnt] := P;
  T0 := LexSourceFile(P, SrcCnt);
  If T0 < 0 Then Exit;
  Body := ParseTokens(T0, SC_TOP, Sc0);
  N := NewNode(NK_SEQ, Ln, Cl);
  Nd^[N].A := Body;
  Nd^[N].E := Sc0;
  Res := NewNode(NK_SEQ, Ln, Cl);
  Nd^[Res].A := N;
  Begin GTmp := NewNode(NK_TRUE, Ln, Cl); Nd^[N].Nx := GTmp End;
End;

Procedure LinesToBuf(Var B : TBuf; Which : LongInt);
Var I : LongInt;
Begin
  BufInit(B);
  If Which = 0 Then
    For I := 1 To RTLIB_COUNT Do BufStr(B, RTLIB_LINES[I])
  Else
    For I := 1 To PRELUDE_COUNT Do BufStr(B, PRELUDE_LINES[I]);
End;

Procedure LoadLibraries;
Var Src, Dst : TBuf; T0, N : LongInt;
Begin
  SrcName[0] := 'RUBYLIB';
  LxUtf := False;
  { bibliotheque brute }
  LinesToBuf(Src, 0);
  Preprocess(Src, Dst);
  T0 := LexBuffer(Dst.P, Dst.Len, 0);
  RawTop := ParseTokens(T0, SC_TOP, RawScope);
  N := RawTop;
  While N <> 0 Do
  Begin
    If Nd^[N].K = NK_DEF Then
    Begin
      NeedName(RawNode, RawCap1, Nd^[N].A);
      If RawNode^[Nd^[N].A] <> 0 Then ErrorAt(Nd^[N].Ln, Nd^[N].Cl, 'routine brute en double : ' + NameOf(Nd^[N].A));
      RawNode^[Nd^[N].A] := N;
    End
    Else ErrorAt(Nd^[N].Ln, Nd^[N].Cl, 'd' + #130 + 'finition attendue (biblioth' + #138 + 'que)');
    N := Nd^[N].Nx;
  End;
  { prelude (Ruby ordinaire) : lignes decalees de 100000 }
  LinesToBuf(Src, 1);
  T0 := LexBuffer(Src.P, Src.Len, 0);
  ShiftLines(T0, 100000);
  PreludeAst := ParseTokens(T0, SC_TOP, PreludeScope);
End;

{ ---------------- tables pour l'execution ---------------- }

Procedure PutSlot(Slot, Tab : LongInt);
Begin
  BufPutD(DataB, Slot, Tab);
  AddFix(True, Slot, FX_DATA, Tab);
End;

Procedure BuildTables;
Var I, K, Tab : LongInt; Ofs : PLongArr; Cap : LongInt; S : String;
Begin
  { symboles : noms (chaines C) puis table des adresses }
  Ofs := Nil; Cap := 0;
  Grow(Pointer(Ofs), Cap, SymCnt + SrcCnt + 2, 4);
  For I := 0 To SymCnt - 1 Do
  Begin
    BufAlign(DataB, 4);
    Ofs^[I] := DataB.Len;
    If I >= 2 Then
    Begin
      S := NameOf(SymName^[I]);
      For K := 1 To Length(S) Do BufB(DataB, Ord(S[K]));
    End;
    BufB(DataB, 0);
  End;
  BufAlign(DataB, 4);
  Tab := DataB.Len;
  For I := 0 To SymCnt - 1 Do DataRef(FX_DATA, Ofs^[I]);
  PutSlot(SymTabSlot, Tab);
  BufPutD(DataB, SymCntSlot, SymCnt);
  { objets statiques }
  BufAlign(DataB, 4);
  Tab := DataB.Len;
  For I := 0 To StatCnt - 1 Do DataRef(FX_DATA, StatObj^[I]);
  DataRef(FX_DATA, 0);
  PutSlot(StatTabSlot, Tab);
  BufPutD(DataB, StatCntSlot, StatCnt);
  { fichiers }
  For I := 0 To SrcCnt Do
  Begin
    If Opt.FullPaths Or (I = 0) Then S := SrcName[I] Else S := FileBase(SrcName[I]);
    BufAlign(DataB, 4);
    Ofs^[I] := DataB.Len;
    For K := 1 To Length(S) Do BufB(DataB, Ord(S[K]));
    BufB(DataB, 0);
  End;
  BufAlign(DataB, 4);
  Tab := DataB.Len;
  For I := 0 To SrcCnt Do DataRef(FX_DATA, Ofs^[I]);
  PutSlot(FileTabSlot, Tab);
End;

{ ---------------- fichier ELF (essais sous Linux) ---------------- }

Procedure LexInitNames;
Begin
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

Procedure FailNow;
Begin
  DelFile(Opt.OutFile);
  Finish(False);
End;

{ fonctions de l'execution ecrites en code machine (FK_RT, FK_THUNK) }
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

Procedure Compile;
Var T0, I : LongInt; Nm : String;
Begin
  TimeStart := NowCs; TimeStep := TimeStart;
  If Opt.Prg Then
  Begin
    PrgOpen;
    If PrgMem <> Nil Then
    Begin
      FillChar(PrgMem^, 4096, 0);
      PrgMem^[0] := $5042525A;   { 'ZRBP' }
    End;
    PrgSet(0, 0);
  End;
  If Opt.OutFile = '' Then
  Begin
    If Opt.Platform = PL_LINUX Then Opt.OutFile := ChangeExt(SrcName[1], '')
    Else Opt.OutFile := ChangeExt(SrcName[1], '.EXE');
  End;
  MainDir := FileDir(SrcName[1]);
  BackendInit;
  SymTabSlot := DataAlloc(4, 4);
  SymCntSlot := DataAlloc(4, 4);
  StatTabSlot := DataAlloc(4, 4);
  StatCntSlot := DataAlloc(4, 4);
  FileTabSlot := DataAlloc(4, 4);
  SymCnt := 2;
  PrgFile(0, SrcCnt, 0, 'Biblioth' + #138 + 'ques');
  LoadLibraries;
  If ErrCnt > 0 Then FailNow;
  { programme }
  If Not FileExists(SrcName[1]) Then
  Begin
    ErrorNoPos('fichier source introuvable : ' + SrcName[1]);
    FailNow;
  End;
  T0 := LexSourceFile(SrcName[1], 1);
  StepDone('lecture');
  If ErrCnt > 0 Then FailNow;
  PrgSet(2, 20);
  UserAst := ParseTokens(T0, SC_TOP, UserScope);
  StepDone('analyse');
  If ErrCnt > 0 Then FailNow;
  If Opt.SyntaxOnly Then Finish(True);
  { analyse prealable : noms utilises, drapeaux, environnements }
  PrgSet(3, 30);
  IoExtUser := True;
  Walk(UserAst, 0, 0, 0, True);
  IoExtUser := False;
  Walk(PreludeAst, 0, 0, 0, False);
  { instructions du prelude hors des methodes : toujours executees }
  WalkSkipDefs := True;
  Walk(PreludeAst, 0, 0, 0, True);
  WalkSkipDefs := False;
  { la bibliotheque appelle ces methodes par leur nom }
  MarkUsed(NameId('initialize')); MarkUsed(NameId('to_s')); MarkUsed(NameId('inspect'));
  MarkUsed(NameId('==')); MarkUsed(NameId('<=>')); MarkUsed(NameId('hash')); MarkUsed(NameId('eql?'));
  MarkUsed(NameId('each')); MarkUsed(NameId('call')); MarkUsed(NameId('message'));
  MarkUsed(NameId('method_missing')); MarkUsed(NameId('respond_to_missing?'));
  MarkUsed(NameId('coerce')); MarkUsed(NameId('to_str')); MarkUsed(NameId('to_ary'));
  MarkUsed(NameId('new')); MarkUsed(NameId('exception')); MarkUsed(NameId('full_message'));
  MarkUsed(NameId('=== ')); MarkUsed(NameId('==='));
  { methodes du prelude reellement appelees (point fixe) }
  Repeat
    If IsUsed(NameId('Regexp')) Then MarkUsed(NameId('MatchData'));
  Until Not PreludeDefsPass(PreludeAst);
  AssignEnvs;
  { production du code }
  PrgSet(4, 50);
  MainFn := FuncNew(FK_ENTRY);
  FcNeed(MainFn);
  FcKind^[MainFn] := FC_MAIN; FcNode^[MainFn] := 0; FcScope^[MainFn] := UserScope;
  FcFile^[MainFn] := 1;
  Fn^[MainFn]^.Name := 'entree';
  Enqueue(MainFn);
  Repeat
    GenAllFunctions;
    If ErrLimitHit Then Break;
    CompileRtFuncs;
  Until FnQHead >= FnQCnt;
  StepDone('code');
  If ErrCnt > 0 Then FailNow;
  { edition des liens }
  PrgSet(5, 80);
  BuildTables;
  EntryCode := Fn^[MainFn]^.Code;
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
  Verbose('Code : ' + IStr(CodeB.Len) + ' octets, donn' + #130 + 'es : ' + IStr(DataB.Len) + ' octets, z' + #130 + 'ro : ' + IStr(BssSize) + ' octets, ' + IStr(FnCnt) + ' fonctions, ' + IStr(SymCnt) + ' symboles');
  ExeSize := OutB.Len;
  If Opt.Listing Then SaveFile(ChangeExt(Opt.OutFile, '.LST'), ListB);
  If Opt.MapFile Then
    For I := 1 To FnCnt Do
      If Fn^[I]^.Code >= 0 Then OutLine(HexStr8(Fn^[I]^.Code) + ' ' + Fn^[I]^.Name);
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
  HelpLine('Usage : RUBYC [options] programme.rb   (options / ou -)');
  HelpLine(' /T:OS2         ex' + #130 + 'cutable LX 32 bits pour OS/2 et OS2-Zero (d' + #130 + 'faut)');
  HelpLine(' /T:WIN         ex' + #130 + 'cutable PE 32 bits pour Windows (console) et OS2-Zero');
  HelpLine(' /T:DOS         ex' + #130 + 'cutable MZ 8086 pour MS-DOS (mod' + #138 + 'le 16 bits)');
  HelpLine(' /O:fichier     nom de l''ex' + #130 + 'cutable (d' + #130 + 'faut : nom du source), aussi -o fichier');
  HelpLine(' /I:rep1;rep2   r' + #130 + 'pertoires des fichiers de require "nom"');
  HelpLine(' /SYNTAX        analyse seulement, sans ex' + #130 + 'cutable (aussi -c)');
  HelpLine(' /ERRLIMIT:n    arr' + #136 + 't apr' + #138 + 's n erreurs (d' + #130 + 'faut 100)');
  HelpLine(' /FULLPATHS     chemins complets dans les messages');
  HelpLine(' /NOLOGO        sans le titre');
  HelpLine(' /NOWARN        sans avertissements (aussi -W0)');
  HelpLine(' /STACK:octets  taille de la pile (d' + #130 + 'faut 1 Mo)');
  HelpLine(' /PRG           progression dans \SHAREMEM\ZRUBYC.PRG (Ruby Developer)');
  HelpLine(' /V, /TIME      d' + #130 + 'tails des ' + #130 + 'tapes, dur' + #130 + 'e de chaque ' + #130 + 'tape');
  HelpLine(' /VERSION       version (aussi --version, -v)');
  HelpLine(' /?, /H         cette aide ; codes de sortie : 0 r' + #130 + 'ussite, 1 erreurs, 2 usage');
  HelpLine('Langage : Ruby 3 (entiers illimit' + #130 + 's, Float, String, Symbol, Array, Hash, Range,');
  HelpLine('blocs, yield, Proc et lambda, classes, modules, mixins, exceptions, Struct,');
  HelpLine('Comparable, Enumerable, Regexp, Set, Time, File, Dir, ENV, pack/unpack,');
  HelpLine('system, IO.popen en lecture, gets, format) ;');
  HelpLine('require_relative de fichiers locaux.');
  HelpLine('Le programme est compil' + #130 + ' en code natif (pas d''interpr' + #130 + 'teur embarqu' + #130 + ').');
End;

Procedure Logo;
Begin
  If Opt.NoLogo Or Opt.Quiet Then Exit;
  OutLine('RUBYC ' + RBC_VERSION + ' - compilateur Ruby pour OS/2, Windows et DOS (OS2-Zero)');
  If Not Opt.Help Then OutLine('');
End;

Procedure UsageError(Const S : String);
Begin
  OutLine('RUBYC: erreur: ' + S);
  OutLine('RUBYC /? pour l''aide');
  Halt(EXIT_CMDLINE);
End;

Function NumArg(Const S : String; Var V : LongInt) : Boolean;
Var C : Integer; X : LongInt;
Begin
  Val(S, X, C);
  NumArg := C = 0;
  If C = 0 Then V := X;
End;

Procedure ParseArgs;
Var I : LongInt; A, U, V : String; P : LongInt; NextOut : Boolean;
Begin
  FillChar(Opt, SizeOf(Opt), 0);
  Opt.Platform := PL_OS2;
  Opt.ErrorLimit := 100;
  Opt.StackSize := 1048576;
  SrcCnt := 0;
  NextOut := False;
  For I := 1 To ParamCount Do
  Begin
    A := ParamStr(I);
    If A = '' Then Continue;
    If NextOut Then Begin Opt.OutFile := A; NextOut := False; Continue; End;
    If (A = '--version') Or (A = '-v') Then Begin Opt.Version := True; Continue; End;
    If (A = '--help') Then Begin Opt.Help := True; Continue; End;
    If A = '-o' Then Begin NextOut := True; Continue; End;
    If A = '-c' Then Begin Opt.SyntaxOnly := True; Continue; End;
    If A = '-W0' Then Begin Opt.NoWarn := True; Continue; End;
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
        { repertoires de "require" (separes par ;) }
        While V <> '' Do
        Begin
          P := Pos(';', V);
          If P = 0 Then P := Length(V) + 1;
          U := Copy(V, 1, P - 1);
          If (U <> '') And (Opt.IncCnt < MAX_INCDIRS) Then
          Begin
            If (U[Length(U)] <> '\') And (U[Length(U)] <> '/') And (U[Length(U)] <> ':') Then U := U + '\';
            Inc(Opt.IncCnt);
            Opt.IncDirs[Opt.IncCnt] := U;
          End;
          Delete(V, 1, P);
        End;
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
      Else If (U = 'LIST') Then Opt.Listing := True
      Else If (U = 'NOOPT') Then IROpt := False
      Else If (U = 'STACK') Then
      Begin
        If Not NumArg(V, Opt.StackSize) Then UsageError('nombre attendu apr' + #138 + 's /STACK:');
      End
      Else If (U = 'VERSION') Or (U = '-VERSION') Then Opt.Version := True
      Else UsageError('option inconnue : ' + A);
    End
    Else
    Begin
      If SrcCnt >= 1 Then UsageError('un seul programme par compilation (les autres fichiers : require_relative)');
      Inc(SrcCnt);
      SrcName[SrcCnt] := A;
    End;
  End;
  If NextOut Then UsageError('nom de fichier attendu apr' + #138 + 's -o');
End;

Begin
  ParseArgs;
  Logo;
  If Opt.Help Then Begin ShowHelp; Halt(EXIT_OK); End;
  If Opt.Version Then Begin OutLine('RUBYC ' + RBC_VERSION + ' (Ruby 3.3, OS2-Zero)'); Halt(EXIT_OK); End;
  If SrcCnt = 0 Then UsageError('aucun fichier source');
  LexInitNames;
  Compile;
End.
