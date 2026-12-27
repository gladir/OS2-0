{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (-Mtp))
  @description: SASS - compilateur SCSS vers CSS (feuilles de style
                pour le Web). Porte de SASS.PAS du depot DEV-COOLS pour
                OS2-Zero.
  @license: MIT
}

{ ======================================================================
  SASS.PAS - compilateur SCSS vers CSS (commande de CMD.EXE d'OS2-Zero)
  ======================================================================

  Origine
  -------
  SASS.PAS du depot DEV-COOLS de l'auteur (Turbo Pascal 7 / Free
  Pascal), compilateur de la syntaxe SCSS de Sass (sass-lang.com) vers
  CSS. C'est une commande en mode texte d'OS2-Zero, compilee par OS2PC
  (cible par defaut, executable PE lie a 00400000h) par la boucle des
  commandes de KERNEL/BUILD.sh. Le meme source se compile avec Free
  Pascal (fpc -Mtp SASS.PAS) pour des essais sous Linux : rien n'est
  propre a OS2-Zero (pas d'unite, fichiers par Assign/Reset/BlockRead).

  Syntaxe
  -------
    SASS [options] entree.scss [sortie.css]
  Sans sortie, le fichier CSS prend le nom de l'entree avec .css ;
  "-" (ou /STDOUT) ecrit le CSS a l'ecran.
  Options (a la facon de DOS ou de la commande sass) :
    /? /H --help -h             aide
    /C /COMPRESSED /STYLE:COMPRESSED --style compressed  sortie compacte
    /E /EXPANDED /STYLE:EXPANDED     --style expanded    sortie lisible
    /I:chemin  -I chemin  -Ichemin  --load-path=chemin   chemin d'@import
    /NOLOGO --no-logo           sans banniere
    /Q                          silencieux (ni banniere ni "OK")
    /STDOUT                     CSS a l'ecran
    /V /VERSION --version       version
  Codes de sortie : 0 reussite (avec ou sans avertissements), 1 erreurs
  dans la feuille SCSS, 2 ligne de commande incorrecte ou fichier
  introuvable. Les messages ont la forme fichier(ligne,colonne): erreur:
  texte (ou avertissement:), comme les autres compilateurs d'OS2-Zero.

  Ce que comprend SASS
  --------------------
  - Variables ($nom: valeur;), !default, !global, portees locales (regle,
    mixin, fonction, boucle) ; "-" et "_" equivalents dans les noms.
  - Imbrication des regles, reference au parent (&:hover, &.actif,
    &__element, .theme &), listes de selecteurs (h1, h2), @at-root,
    proprietes imbriquees (font: suivi d'un bloc family: ...; size: ...;).
  - Mixins : @mixin nom($p, $q: defaut) / @include nom(a, $q: b), avec un
    bloc @content ; fonctions : @function / @return.
  - Heritage : @extend .classe (et %substitut, qui n'est pas ecrit).
  - Interpolation #(...) (diese, accolades) dans les selecteurs, les proprietes, les valeurs
    et les chaines.
  - @if / @else if / @else, @for $i from a through|to b, @each $x in
    liste, @each $cle, $valeur in table, @while.
  - @import (fichier, fichier.scss, _fichier.scss : repertoire du fichier
    courant, repertoire courant, puis les chemins /I) ; @import d'un .css
    ou d'une url() est recopie. @use "sass:math" est accepte (prefixes
    math., color., string., list., map. ignores) ; @use "fichier" se
    comporte comme @import.
  - @media, @supports, @keyframes, @font-face, @page... recopies ; un
    @media place dans une regle "remonte" autour du selecteur.
  - Expressions : + - * / % sur les nombres et les unites, chaines
    ("a" + "b"), comparaisons == != < > <= >=, and, or, not ; la barre /
    reste un separateur CSS (font: 12px/1.5, et aussi 100% / 3, comme
    dart-sass) sauf entre parentheses, dans les parametres d'une
    fonction, ou avec une variable ou un appel de fonction.
  - Fonctions : couleurs (rgb, rgba, hsl, hsla, lighten, darken,
    saturate, desaturate, adjust-hue, mix, opacify/fade-in,
    transparentize/fade-out, invert, grayscale, complement, red, green,
    blue, alpha, hue, saturation, lightness), mathematiques (abs, ceil,
    floor, round, percentage, min, max, random, sqrt, pow, div), chaines
    (quote, unquote, str-length, str-index, str-insert, str-slice,
    to-upper-case, to-lower-case), listes (length, nth, join, append,
    index, zip), tables (map-get, map-has-key, map-keys, map-values),
    types (type-of, unit, unitless, inspect, if, variable-exists,
    mixin-exists, function-exists). calc(), var(), url(), env()...
    sont recopiees (variables remplacees).
  - Commentaires // (supprimes), /* */ (gardes en sortie lisible), /*! */
    (gardes aussi en sortie compacte) ; @debug, @warn, @error.

  Ce qui a ete adapte et corrige pour OS2-Zero
  --------------------------------------------
  L'original ne se compilait plus avec fpc -Mtp (accolades imbriquees
  dans les commentaires, variable nommee "unit", mot reserve) et
  plusieurs parties n'aboutissaient pas ; le portage garde son
  organisation (pile des entrees, variables et portees, mixins, fonctions
  integrees, couleurs HSL) et corrige :
  - "&:hover" suivi d'un bloc etait lu comme une declaration : une
    instruction est maintenant lue jusqu'a une accolade ou ";" et c'est ce caractere qui
    decide entre regle imbriquee et declaration ;
  - @media et les autres regles @ passaient par l'evaluateur et
    devenaient "@media true" ; leurs parametres ne recoivent plus que
    les variables et l'interpolation ;
  - la regle mere est ecrite avant ses regles imbriquees (une place lui
    est reservee dans la liste de sortie), comme Sass ;
  - @extend etait enregistre mais jamais applique : il l'est a l'ecriture
    (les %substituts ne sont pas ecrits) ;
  - @function poussait son corps dans le flux sans l'executer : le corps
    est maintenant execute jusqu'a @return ;
  - le corps d'un mixin etait limite a 255 caracteres et, une fois lu,
    l'analyse continuait dans le bloc parent ; il est garde sur le tas
    et execute a part ; @content est nouveau ;
  - @if/@else if : la condition du @else if etait lue deux fois (toujours
    fausse) et une regle @ suivant un @if etait avalee ;
  - @each, @for, @while et @if sont acceptes aussi hors d'une regle ;
    @each decoupe aussi les listes separees par des espaces et les
    tables ($cle, $valeur) ; @for compte aussi a rebours ;
  - l'interpolation dans un selecteur coupait la lecture a la premiere
    accolade ;
  - les parametres d'un mixin remplacaient une variable globale du meme
    nom au lieu de creer une variable locale ;
  - arithmetique : calcul a plusieurs operandes avec priorites
    (10px + 5px * 2), listes (0 -10px, $gap * 2 auto), unites gardees
    par la division (100% / 3 = 33.33333%) ;
  - les chemins -I n'etaient jamais consultes ;
  - fichiers lus en entier (BlockRead) : plus de lignes coupees a 255
    caracteres ; FileMode 0 pour lire les exemples du CD-ROM ;
  - conversions protegees (le runtime d'OS2PC demasque les exceptions de
    debordement du coprocesseur) ;
  - messages et aide en francais, options a la DOS, codes de sortie.

  Limites
  -------
  Pas de syntaxe indentee (.sass), pas de modules (@use ... as, @forward
  ne font qu'un @import), pas de placeholders dans @media, pas de fusion
  des @media imbriques ; les valeurs, les selecteurs et les declarations
  sont des chaines de 255 caracteres au plus (au-dela : avertissement) ;
  les tables sont des listes "cle: valeur" ; l'arithmetique des couleurs
  (#fff - #111) n'est pas faite.

  Fonctionnement
  --------------
  1. Pile des entrees (IStk) : le fichier principal, les @import, le
     corps des mixins et des fonctions et les blocs @content y sont
     empiles ; un bloc qui se termine rend la main a celui qui l'a
     empile.
  2. ProcessBlock lit les instructions d'un bloc (la racine est un
     bloc) : regles @ (DoAtRule), variables, regles imbriquees (pile
     GFull des selecteurs complets, ExpandSels pour & et les listes) et
     declarations, evaluees par EvalExpr.
  3. EvalExpr : variables (SubstVars), interpolation (ExpandInterp),
     or/and/not, comparaisons, puis listes (virgules, espaces) dont les
     termes sont decoupes en jetons (nombres et unites, operateurs,
     mots, chaines, groupes entre parentheses, appels de fonctions) et
     calcules par une descente recursive (+ - puis * / %).
  4. La sortie est une liste d'elements (regles, ouvertures et
     fermetures de regles @, commentaires) ecrite a la fin par EmitAll
     en style lisible ou compact, apres application des @extend.
}

Program SASS;

{$IFDEF FPC}
 {$MODE TP}
 {$H-}
{$ENDIF}
{$R-,S-,I-}
{$Q-}
{$M 2097152}

Const
  VERSION         = '1.1';
  MAX_VARS        = 1024;
  MAX_MIXINS      = 128;
  MAX_PARAMS      = 16;
  MAX_NEST        = 32;
  MAX_EXTENDS     = 512;
  MAX_SCOPE_DEPTH = 48;
  MAX_SCOPE_VARS  = 48;
  MAX_LIST        = 64;
  MAX_INC_PATHS   = 8;
  MAX_INPUT_STACK = 32;
  MAX_ITEMS       = 16384;
  MAX_CONTENT     = 32;
  MAX_TOKS        = 48;
  MAX_SELP        = 64;
  MAX_LOOP        = 10000;
  MAX_CALL        = 64;
  PREC            = 10;    { decimales des nombres calcules, comme Sass }

  { genres des elements de sortie }
  IK_RULE    = 1;   { selecteur + declarations }
  IK_DECLS   = 2;   { declarations sans selecteur (@font-face...) }
  IK_OPEN    = 3;   { ouverture d'une regle @ }
  IK_CLOSE   = 4;   { fermeture }
  IK_STMT    = 5;   { instruction @ recopiee (@charset, @import url) }
  IK_COMMENT = 6;   { commentaire }

  { jetons de l'evaluateur }
  TK_NUM  = 1;
  TK_OP   = 2;
  TK_WORD = 3;

Type
  TStr  = String[255];
  TVal  = TStr;
  TName = String[80];

  TArgs = Array[0..MAX_PARAMS-1] Of TVal;
  TList = Array[1..MAX_LIST] Of TVal;
  TSelArr = Array[1..MAX_SELP] Of TStr;

  TVar = Record
    name  : TName;
    value : TVal;
  End;

  TMixin = Record
    name        : TName;
    params      : Array[1..MAX_PARAMS] Of TName;
    defaults    : Array[1..MAX_PARAMS] Of TVal;
    param_count : Integer;
    body        : PChar;
    blen        : LongInt;
    line0       : Integer;
    fname       : TStr;
    is_func     : Boolean;
  End;

  TExtend = Record
    source : TStr;
    target : TStr;
  End;

  TScope = Record
    vars : Array[1..MAX_SCOPE_VARS] Of TVar;
    vcnt : Integer;
    flow : Boolean;   { portee d'une boucle : affecte les variables existantes }
  End;

  TColor = Record
    r, g, b : Integer;
    a       : Double;
    valid   : Boolean;
  End;

  TInputCtx = Record
    buf    : PChar;
    blen   : LongInt;
    asize  : LongInt;
    bpos   : LongInt;
    lineno : Integer;
    col    : Integer;
    fname  : TStr;
    owned  : Boolean;
    isbody : Boolean;   { corps de mixin, de fonction ou bloc @content }
  End;

  TPos = Record
    bpos : LongInt;
    line : Integer;
    col  : Integer;
  End;

  PItem = ^TItem;
  TItem = Record
    kind  : Byte;
    depth : Integer;
    sel   : TStr;
    body  : PChar;
    blen  : LongInt;
    bcap  : LongInt;
    grp   : Integer;   { instruction de premier niveau (lignes vides) }
  End;

  { bloc en cours d'analyse }
  TBlk = Record
    idx    : Integer;   { element qui recoit les declarations (0 = a creer) }
    depth  : Integer;   { niveau d'indentation de la sortie }
    atrule : Boolean;   { dans une regle @ : declarations sans selecteur }
  End;

  TTok = Record
    k  : Byte;
    s  : TVal;
    v  : Double;
    u  : TName;
    sp : Boolean;   { espace avant le jeton }
  End;
  TToks = Array[1..MAX_TOKS] Of TTok;

  TContent = Record
    buf   : PChar;
    blen  : LongInt;
    line0 : Integer;
    fname : TStr;
  End;

Var
  GVars  : Array[1..MAX_VARS] Of TVar;
  GVCnt  : Integer;

  GMix   : Array[1..MAX_MIXINS] Of TMixin;
  GMCnt  : Integer;

  GExt   : Array[1..MAX_EXTENDS] Of TExtend;
  GECnt  : Integer;

  GFull  : Array[0..MAX_NEST] Of TStr;   { selecteurs complets }
  GSDep  : Integer;

  GScope : Array[0..MAX_SCOPE_DEPTH] Of TScope;
  GSTop  : Integer;

  IStk   : Array[0..MAX_INPUT_STACK-1] Of TInputCtx;
  ITop   : Integer;
  IBuf   : PChar;
  IBLen  : LongInt;
  IBPos  : LongInt;

  Items  : Array[1..MAX_ITEMS] Of PItem;
  ICnt   : Integer;

  CStk   : Array[1..MAX_CONTENT] Of TContent;
  CTop   : Integer;

  PropPfx    : TStr;     { proprietes imbriquees (font: suivi d'un bloc) }
  FuncRet    : Boolean;  { @return execute }
  FuncRetVal : TVal;
  FuncDepth  : Integer;
  CallDepth  : Integer;
  DivForce   : Integer;  { > 0 : la barre / divise }

  OutF     : Text;
  OutOpen  : Boolean;
  ToCon    : Boolean;
  Compress : Boolean;
  NoLogo   : Boolean;
  Quiet    : Boolean;
  IncPaths : Array[1..MAX_INC_PATHS] Of TStr;
  IncPCnt  : Integer;

  ErrCnt  : Integer;
  WarnCnt : Integer;
  FirstOut: Boolean;
  CurGrp  : Integer;
  LastGrp : Integer;
  LastRule: Boolean;
  InAtRoot: Boolean;
  MissWarned : Boolean;

{ ============================================================
  MESSAGES
  ============================================================ }

Procedure MsgHead;
Begin
  If ITop >= 0 Then
    Write(IStk[ITop].fname, '(', IStk[ITop].lineno, ',', IStk[ITop].col + 1, '): ');
End;

Procedure ErrMsg(Const msg : TStr);
Begin
  Inc(ErrCnt);
  MsgHead;
  Writeln('erreur: ', msg);
End;

Procedure WarnMsg(Const msg : TStr);
Begin
  Inc(WarnCnt);
  MsgHead;
  Writeln('avertissement: ', msg);
End;

{ ============================================================
  UTILITAIRES CHAINES ET NOMBRES
  ============================================================ }

Function IsDigit(c : Char) : Boolean;
Begin
  IsDigit := (c >= '0') And (c <= '9');
End;

Function IsAlpha(c : Char) : Boolean;
Begin
  IsAlpha := ((c >= 'a') And (c <= 'z')) Or ((c >= 'A') And (c <= 'Z')) Or (c >= #128);
End;

Function IsIdC(c : Char) : Boolean;
Begin
  IsIdC := IsAlpha(c) Or IsDigit(c) Or (c = '-') Or (c = '_');
End;

Function TrimL(Const s : TStr) : TStr;
Var i : Integer;
Begin
  i := 1;
  While (i <= Length(s)) And (s[i] <= ' ') Do Inc(i);
  TrimL := Copy(s, i, Length(s) - i + 1);
End;

Function TrimR(Const s : TStr) : TStr;
Var i : Integer;
Begin
  i := Length(s);
  While (i >= 1) And (s[i] <= ' ') Do Dec(i);
  TrimR := Copy(s, 1, i);
End;

Function TrimS(Const s : TStr) : TStr;
Begin
  TrimS := TrimL(TrimR(s));
End;

Function UpStr(Const s : TStr) : TStr;
Var i : Integer; r : TStr;
Begin
  r := s;
  For i := 1 To Length(r) Do
    If (r[i] >= 'a') And (r[i] <= 'z') Then r[i] := Chr(Ord(r[i]) - 32);
  UpStr := r;
End;

Function LoStr(Const s : TStr) : TStr;
Var i : Integer; r : TStr;
Begin
  r := s;
  For i := 1 To Length(r) Do
    If (r[i] >= 'A') And (r[i] <= 'Z') Then r[i] := Chr(Ord(r[i]) + 32);
  LoStr := r;
End;

Function StartW(Const s, p : TStr) : Boolean;
Begin
  StartW := Copy(s, 1, Length(p)) = p;
End;

Function EndW(Const s, p : TStr) : Boolean;
Begin
  If Length(p) > Length(s) Then EndW := False
  Else EndW := Copy(s, Length(s) - Length(p) + 1, Length(p)) = p;
End;

Function IntStr(n : LongInt) : TStr;
Var s : TStr;
Begin
  Str(n, s);
  IntStr := s;
End;

{ Arrondi a l'entier le plus proche, moitie vers l'exterieur (comme Sass ;
  Round de Pascal arrondit 76.5 a 76) }
Function ClampL(v : Double) : LongInt;
Begin
  If v > 2000000000.0 Then ClampL := 2000000000
  Else If v < -2000000000.0 Then ClampL := -2000000000
  Else If v >= 0 Then ClampL := Trunc(v + 0.5 + 1.0E-9)
  Else ClampL := -Trunc(-v + 0.5 + 1.0E-9);
End;

Function TruncL(v : Double) : LongInt;
Begin
  If v > 2000000000.0 Then TruncL := 2000000000
  Else If v < -2000000000.0 Then TruncL := -2000000000
  Else TruncL := Trunc(v);
End;

Function IntPart(v : Double) : Double;
Begin
  If Abs(v) < 2000000000.0 Then IntPart := Trunc(v) Else IntPart := v;
End;

Function FltStr(v : Double; d : Integer) : TStr;
Var s : TStr;
Begin
  If Abs(v) > 1.0E15 Then Str(v, s)
  Else Str(v:1:d, s);
  If Pos('.', s) > 0 Then
  Begin
    While (Length(s) > 0) And (s[Length(s)] = '0') Do Delete(s, Length(s), 1);
    If (Length(s) > 0) And (s[Length(s)] = '.') Then Delete(s, Length(s), 1);
  End;
  If s = '-0' Then s := '0';
  FltStr := s;
End;

{ Nombre CSS : [signe] chiffres [. chiffres] [exposant] [unite] ;
  l'unite ne contient que des lettres ou un % }
Function NumParse(Const s0 : TStr; Var v : Double; Var un : TName) : Boolean;
Var s, ns : TStr; i, nd, code : Integer;
Begin
  NumParse := False; v := 0; un := '';
  s := TrimS(s0);
  i := 1; ns := ''; nd := 0;
  If (i <= Length(s)) And ((s[i] = '-') Or (s[i] = '+')) Then
  Begin
    If s[i] = '-' Then ns := '-';
    Inc(i);
  End;
  While (i <= Length(s)) And IsDigit(s[i]) Do
  Begin
    ns := ns + s[i]; Inc(i); Inc(nd);
  End;
  If (i < Length(s)) And (s[i] = '.') And IsDigit(s[i + 1]) Then
  Begin
    If nd = 0 Then ns := ns + '0';
    ns := ns + '.'; Inc(i);
    While (i <= Length(s)) And IsDigit(s[i]) Do
    Begin
      ns := ns + s[i]; Inc(i); Inc(nd);
    End;
  End;
  If nd = 0 Then Exit;
  If (i < Length(s)) And ((s[i] = 'e') Or (s[i] = 'E')) Then
  Begin
    If IsDigit(s[i + 1]) Or
       (((s[i + 1] = '-') Or (s[i + 1] = '+')) And (i + 1 < Length(s)) And IsDigit(s[i + 2])) Then
    Begin
      ns := ns + 'E'; Inc(i);
      If (s[i] = '-') Or (s[i] = '+') Then Begin ns := ns + s[i]; Inc(i); End;
      nd := 0;
      While (i <= Length(s)) And IsDigit(s[i]) And (nd < 3) Do
      Begin
        ns := ns + s[i]; Inc(i); Inc(nd);
      End;
      If (i <= Length(s)) And IsDigit(s[i]) Then Exit;   { exposant demesure }
    End;
  End;
  un := Copy(s, i, Length(s) - i + 1);
  If un <> '%' Then
  Begin
    For nd := 1 To Length(un) Do
      If Not IsAlpha(un[nd]) Then Exit;
  End;
  Val(ns, v, code);
  If code <> 0 Then Begin v := 0; Exit; End;
  NumParse := True;
End;

Function StrFlt(Const s : TStr; Var ok : Boolean) : Double;
Var v : Double; un : TName;
Begin
  ok := NumParse(s, v, un);
  If ok Then StrFlt := v Else StrFlt := 0;
End;

Function GetUnit(Const s : TStr) : TStr;
Var v : Double; un : TName;
Begin
  If NumParse(s, v, un) Then GetUnit := un Else GetUnit := '';
End;

Function IsNum(Const s : TStr) : Boolean;
Var v : Double; un : TName;
Begin
  IsNum := NumParse(s, v, un);
End;

Function PosN(Const needle, hay : TStr; from : Integer) : Integer;
Var i : Integer;
Begin
  PosN := 0;
  If Length(needle) = 0 Then Exit;
  For i := from To Length(hay) - Length(needle) + 1 Do
    If Copy(hay, i, Length(needle)) = needle Then
    Begin
      PosN := i; Exit;
    End;
End;

Function ReplaceAll(Const s, from, rep : TStr) : TStr;
Var r : TStr; i, fl : Integer;
Begin
  r := ''; fl := Length(from); i := 1;
  While i <= Length(s) Do
  Begin
    If (fl > 0) And (Copy(s, i, fl) = from) Then
    Begin
      r := r + rep; Inc(i, fl);
    End
    Else
    Begin
      r := r + s[i]; Inc(i);
    End;
  End;
  ReplaceAll := r;
End;

Function IsQuoted(Const s : TStr) : Boolean;
Begin
  IsQuoted := (Length(s) >= 2) And ((s[1] = '"') Or (s[1] = '''')) And (s[Length(s)] = s[1]);
End;

Function Unq(Const s : TStr) : TStr;
Begin
  If IsQuoted(s) Then Unq := Copy(s, 2, Length(s) - 2) Else Unq := s;
End;

Function IsTrue(Const s : TStr) : Boolean;
Begin
  IsTrue := (s <> 'false') And (s <> 'null') And (s <> '');
End;

Function BoolStr(b : Boolean) : TStr;
Begin
  If b Then BoolStr := 'true' Else BoolStr := 'false';
End;

{ Nom de variable ou de mixin : "_" et "-" sont equivalents }
Function NormName(Const s : TStr) : TName;
Var i : Integer; r : TName;
Begin
  r := s;
  For i := 1 To Length(r) Do
    If r[i] = '_' Then r[i] := '-';
  NormName := r;
End;

{ Position de la parenthese fermante qui repond a celle en i }
Function MatchParen(Const t : TStr; i : Integer) : Integer;
Var d : Integer; q : Char;
Begin
  d := 0; q := #0;
  While i <= Length(t) Do
  Begin
    If q <> #0 Then
    Begin
      If t[i] = '\' Then Inc(i)
      Else If t[i] = q Then q := #0;
    End
    Else If (t[i] = '"') Or (t[i] = '''') Then q := t[i]
    Else If t[i] = '(' Then Inc(d)
    Else If t[i] = ')' Then
    Begin
      Dec(d);
      If d = 0 Then Begin MatchParen := i; Exit; End;
    End;
    Inc(i);
  End;
  MatchParen := Length(t) + 1;
End;

{ Position de op hors des parentheses, crochets et chaines }
Function FindTop(Const t : TStr; Const op : TStr; from : Integer) : Integer;
Var i, d : Integer; q, c : Char;
Begin
  FindTop := 0; d := 0; q := #0; i := 1;
  While i <= Length(t) Do
  Begin
    c := t[i];
    If q <> #0 Then
    Begin
      If c = '\' Then Inc(i)
      Else If c = q Then q := #0;
    End
    Else If (c = '"') Or (c = '''') Then q := c
    Else If (c = '(') Or (c = '[') Then Inc(d)
    Else If (c = ')') Or (c = ']') Then Dec(d)
    Else If (d = 0) And (i >= from) And (Copy(t, i, Length(op)) = op) Then
    Begin
      FindTop := i; Exit;
    End;
    Inc(i);
  End;
End;

{ Decoupe t aux separateurs sep (hors parentheses et chaines) ;
  sep = ' ' : decoupe aux espaces }
Procedure SplitTop(Const t : TStr; sep : Char; Var lst : TList; Var n : Integer);
Var i, d, st : Integer; q, c : Char; w : TStr;
Begin
  n := 0; d := 0; q := #0; st := 1;
  For i := 1 To Length(t) + 1 Do
  Begin
    If i <= Length(t) Then c := t[i] Else c := sep;
    If i > Length(t) Then
    Begin
      w := TrimS(Copy(t, st, i - st));
      If (w <> '') And (n < MAX_LIST) Then Begin Inc(n); lst[n] := w; End;
    End
    Else If q <> #0 Then
    Begin
      If c = q Then q := #0;
    End
    Else If (c = '"') Or (c = '''') Then q := c
    Else If (c = '(') Or (c = '[') Then Inc(d)
    Else If (c = ')') Or (c = ']') Then Dec(d)
    Else If (d = 0) And ((c = sep) Or ((sep = ' ') And (c <= ' '))) Then
    Begin
      w := TrimS(Copy(t, st, i - st));
      If (w <> '') And (n < MAX_LIST) Then Begin Inc(n); lst[n] := w; End;
      st := i + 1;
    End;
  End;
End;

{ Liste Sass : virgules si elle en a, sinon espaces ; parentheses
  englobantes retirees }
Procedure SplitList(Const t0 : TStr; Var lst : TList; Var n : Integer);
Var t : TStr;
Begin
  t := TrimS(t0);
  If (Length(t) >= 2) And (t[1] = '(') And (MatchParen(t, 1) = Length(t)) Then
    t := TrimS(Copy(t, 2, Length(t) - 2));
  If FindTop(t, ',', 1) > 0 Then SplitTop(t, ',', lst, n)
  Else SplitTop(t, ' ', lst, n);
End;

{ ============================================================
  COULEURS
  ============================================================ }

Function HexV(c : Char) : Integer;
Begin
  If (c >= '0') And (c <= '9') Then HexV := Ord(c) - Ord('0')
  Else If (c >= 'a') And (c <= 'f') Then HexV := Ord(c) - Ord('a') + 10
  Else If (c >= 'A') And (c <= 'F') Then HexV := Ord(c) - Ord('A') + 10
  Else HexV := -1;
End;

Function HexS(b : Integer) : TStr;
Const hx : String[16] = '0123456789abcdef';
Begin
  HexS := hx[((b Shr 4) And 15) + 1] + hx[(b And 15) + 1];
End;

Function ClampB(v : LongInt) : Integer;
Begin
  If v < 0 Then ClampB := 0
  Else If v > 255 Then ClampB := 255
  Else ClampB := v;
End;

Function ClampD(v, lo, hi : Double) : Double;
Begin
  If v < lo Then ClampD := lo
  Else If v > hi Then ClampD := hi
  Else ClampD := v;
End;

Const
  CSS_COLOR_CNT = 24;
  CSS_COLOR_NM : Array[1..24] Of String[16] = (
    'red','green','blue','white','black','gray','grey','yellow',
    'orange','purple','pink','cyan','magenta','lime','navy','teal',
    'maroon','olive','aqua','silver','fuchsia','brown','gold','indigo');
  CSS_COLOR_VL : Array[1..24] Of LongInt = (
    $FF0000,$008000,$0000FF,$FFFFFF,$000000,$808080,$808080,$FFFF00,
    $FFA500,$800080,$FFC0CB,$00FFFF,$FF00FF,$00FF00,$000080,$008080,
    $800000,$808000,$00FFFF,$C0C0C0,$FF00FF,$A52A2A,$FFD700,$4B0082);

Procedure RGBtoHSL(r, g, b : Integer; Var h, s, l : Double);
Var rf, gf, bf, mx, mn, d : Double;
Begin
  rf := r / 255; gf := g / 255; bf := b / 255;
  mx := rf; If gf > mx Then mx := gf; If bf > mx Then mx := bf;
  mn := rf; If gf < mn Then mn := gf; If bf < mn Then mn := bf;
  l := (mx + mn) / 2; d := mx - mn;
  If d < 0.00001 Then
  Begin
    h := 0; s := 0;
  End
  Else
  Begin
    If l < 0.5 Then s := d / (mx + mn) Else s := d / (2 - mx - mn);
    If mx = rf Then
    Begin
      h := (gf - bf) / d;
      If gf < bf Then h := h + 6;
    End
    Else If mx = gf Then h := (bf - rf) / d + 2
    Else h := (rf - gf) / d + 4;
    h := h / 6;
  End;
End;

Function HUE2RGB(p, q, t : Double) : Double;
Begin
  If t < 0 Then t := t + 1;
  If t > 1 Then t := t - 1;
  If t < 1 / 6 Then HUE2RGB := p + (q - p) * 6 * t
  Else If t < 0.5 Then HUE2RGB := q
  Else If t < 2 / 3 Then HUE2RGB := p + (q - p) * (2 / 3 - t) * 6
  Else HUE2RGB := p;
End;

Procedure HSLtoRGB(h, s, l : Double; Var r, g, b : Integer);
Var p, q : Double;
Begin
  While h < 0 Do h := h + 1;
  While h > 1 Do h := h - 1;
  s := ClampD(s, 0, 1); l := ClampD(l, 0, 1);
  If s < 0.00001 Then
  Begin
    r := ClampB(ClampL(l * 255)); g := r; b := r;
  End
  Else
  Begin
    If l < 0.5 Then q := l * (1 + s) Else q := l + s - l * s;
    p := 2 * l - q;
    r := ClampB(ClampL(HUE2RGB(p, q, h + 1 / 3) * 255));
    g := ClampB(ClampL(HUE2RGB(p, q, h) * 255));
    b := ClampB(ClampL(HUE2RGB(p, q, h - 1 / 3) * 255));
  End;
End;

Function ParseColor(Const s : TStr) : TColor;
Var c : TColor; t : TStr; i, n : Integer; v : LongInt;
    a : TList; ok : Boolean; h, sa, l : Double;
Begin
  c.valid := False; c.r := 0; c.g := 0; c.b := 0; c.a := 1.0;
  t := TrimS(LoStr(s));
  ParseColor := c;
  If (Length(t) = 4) And (t[1] = '#') Then
  Begin
    For i := 2 To 4 Do If HexV(t[i]) < 0 Then Exit;
    c.r := HexV(t[2]) * 17; c.g := HexV(t[3]) * 17; c.b := HexV(t[4]) * 17;
    c.valid := True; ParseColor := c; Exit;
  End;
  If (Length(t) = 7) And (t[1] = '#') Then
  Begin
    For i := 2 To 7 Do If HexV(t[i]) < 0 Then Exit;
    c.r := HexV(t[2]) * 16 + HexV(t[3]);
    c.g := HexV(t[4]) * 16 + HexV(t[5]);
    c.b := HexV(t[6]) * 16 + HexV(t[7]);
    c.valid := True; ParseColor := c; Exit;
  End;
  If (StartW(t, 'rgb(') Or StartW(t, 'rgba(')) And EndW(t, ')') Then
  Begin
    i := Pos('(', t);
    SplitTop(Copy(t, i + 1, Length(t) - i - 1), ',', a, n);
    If n < 3 Then Exit;
    c.r := ClampB(ClampL(StrFlt(a[1], ok))); If Not ok Then Exit;
    c.g := ClampB(ClampL(StrFlt(a[2], ok))); If Not ok Then Exit;
    c.b := ClampB(ClampL(StrFlt(a[3], ok))); If Not ok Then Exit;
    If n >= 4 Then c.a := ClampD(StrFlt(a[4], ok), 0, 1);
    c.valid := True; ParseColor := c; Exit;
  End;
  If (StartW(t, 'hsl(') Or StartW(t, 'hsla(')) And EndW(t, ')') Then
  Begin
    i := Pos('(', t);
    SplitTop(Copy(t, i + 1, Length(t) - i - 1), ',', a, n);
    If n < 3 Then Exit;
    h := StrFlt(a[1], ok) / 360; If Not ok Then Exit;
    sa := StrFlt(a[2], ok) / 100; If Not ok Then Exit;
    l := StrFlt(a[3], ok) / 100; If Not ok Then Exit;
    HSLtoRGB(h, sa, l, c.r, c.g, c.b);
    If n >= 4 Then c.a := ClampD(StrFlt(a[4], ok), 0, 1);
    c.valid := True; ParseColor := c; Exit;
  End;
  If t = 'transparent' Then
  Begin
    c.a := 0; c.valid := True; ParseColor := c; Exit;
  End;
  For i := 1 To CSS_COLOR_CNT Do
    If t = CSS_COLOR_NM[i] Then
    Begin
      v := CSS_COLOR_VL[i];
      c.r := (v Shr 16) And $FF;
      c.g := (v Shr 8) And $FF;
      c.b := v And $FF;
      c.valid := True;
      ParseColor := c; Exit;
    End;
End;

Function ColorStr(Const c : TColor) : TStr;
Begin
  If c.a < 0.9995 Then
    ColorStr := 'rgba(' + IntStr(c.r) + ', ' + IntStr(c.g) + ', ' + IntStr(c.b) + ', ' +
                FltStr(ClampD(c.a, 0, 1), 3) + ')'
  Else
    ColorStr := '#' + HexS(c.r) + HexS(c.g) + HexS(c.b);
End;

{ ============================================================
  TAMPONS ET ELEMENTS DE SORTIE
  ============================================================ }

Procedure BufPut(Var p : PChar; Var n, cap : LongInt; c : Char);
Var q : PChar; cap2 : LongInt;
Begin
  If n >= cap Then
  Begin
    If cap = 0 Then cap2 := 256 Else cap2 := cap * 2;
    GetMem(q, cap2);
    If n > 0 Then Move(p^, q^, n);
    If cap > 0 Then FreeMem(p, cap);
    p := q; cap := cap2;
  End;
  p[n] := c;
  Inc(n);
End;

Function NewItem(k : Byte; d : Integer; Const sel : TStr) : Integer;
Var it : PItem;
Begin
  NewItem := 0;
  If ICnt >= MAX_ITEMS Then
  Begin
    ErrMsg('feuille de style trop grande');
    Exit;
  End;
  New(it);
  it^.kind := k; it^.depth := d; it^.sel := sel;
  it^.body := Nil; it^.blen := 0; it^.bcap := 0;
  If (d = 0) And (GSDep = 0) And (k <> IK_CLOSE) And Not InAtRoot Then Inc(CurGrp);
  it^.grp := CurGrp;
  Inc(ICnt);
  Items[ICnt] := it;
  NewItem := ICnt;
End;

Procedure ItemAddLine(idx : Integer; Const s : TStr);
Var it : PItem; i : Integer;
Begin
  If (idx <= 0) Or (idx > ICnt) Then Exit;
  it := Items[idx];
  For i := 1 To Length(s) Do BufPut(it^.body, it^.blen, it^.bcap, s[i]);
  BufPut(it^.body, it^.blen, it^.bcap, #10);
End;

{ ============================================================
  FLUX D'ENTREE (PILE DE CONTEXTES)
  ============================================================ }

Function CurC : Char;
Begin
  If (ITop >= 0) And (IBPos < IBLen) Then CurC := IBuf[IBPos]
  Else CurC := #0;
End;

Function PeekC(n : LongInt) : Char;
Begin
  If (ITop >= 0) And (IBPos + n < IBLen) Then PeekC := IBuf[IBPos + n]
  Else PeekC := #0;
End;

Procedure Adv;
Begin
  If (ITop < 0) Or (IBPos >= IBLen) Then Exit;
  If IBuf[IBPos] = #10 Then
  Begin
    Inc(IStk[ITop].lineno);
    IStk[ITop].col := 0;
  End
  Else
    Inc(IStk[ITop].col);
  Inc(IBPos);
  IStk[ITop].bpos := IBPos;
End;

Function AtEnd : Boolean;
Begin
  AtEnd := (ITop < 0) Or (IBPos >= IBLen);
End;

Procedure SavePos(Var p : TPos);
Begin
  p.bpos := IBPos;
  p.line := IStk[ITop].lineno;
  p.col := IStk[ITop].col;
End;

Procedure RestPos(Const p : TPos);
Begin
  IBPos := p.bpos;
  IStk[ITop].bpos := IBPos;
  IStk[ITop].lineno := p.line;
  IStk[ITop].col := p.col;
End;

Procedure PopInput;
Begin
  If ITop < 0 Then Exit;
  If IStk[ITop].owned And (IStk[ITop].asize > 0) Then FreeMem(IStk[ITop].buf, IStk[ITop].asize);
  Dec(ITop);
  If ITop >= 0 Then
  Begin
    IBuf  := IStk[ITop].buf;
    IBLen := IStk[ITop].blen;
    IBPos := IStk[ITop].bpos;
  End
  Else
  Begin
    IBuf := Nil; IBLen := 0; IBPos := 0;
  End;
End;

Function PushInputBuf(p : PChar; n, asz : LongInt; Const nm : TStr; owned : Boolean; line0 : Integer) : Boolean;
Begin
  PushInputBuf := False;
  If ITop >= MAX_INPUT_STACK - 1 Then
  Begin
    ErrMsg('trop d''imbrications (@import, @include, fonctions)');
    If owned And (asz > 0) Then FreeMem(p, asz);
    Exit;
  End;
  Inc(ITop);
  IStk[ITop].buf := p;
  IStk[ITop].blen := n;
  IStk[ITop].asize := asz;
  IStk[ITop].bpos := 0;
  IStk[ITop].lineno := line0;
  IStk[ITop].col := 0;
  IStk[ITop].fname := nm;
  IStk[ITop].owned := owned;
  IStk[ITop].isbody := Not owned;
  IBuf := p; IBLen := n; IBPos := 0;
  PushInputBuf := True;
End;

Function FileOk(Const fn : TStr) : Boolean;
Var f : File;
Begin
  FileMode := 0;
  Assign(f, fn);
  Reset(f, 1);
  If IOResult = 0 Then
  Begin
    Close(f);
    FileOk := True;
  End
  Else FileOk := False;
End;

Function PushInputFile(Const fn : TStr) : Boolean;
Var f : File; p : PChar; sz, n, i, j : LongInt;
Begin
  PushInputFile := False;
  FileMode := 0;
  Assign(f, fn);
  Reset(f, 1);
  If IOResult <> 0 Then Exit;
  sz := FileSize(f);
  GetMem(p, sz + 1);
  n := 0;
  If sz > 0 Then BlockRead(f, p^, sz, n);
  Close(f);
  If IOResult <> 0 Then;
  j := 0; i := 0;
  { marque d'ordre des octets UTF-8 }
  If (n >= 3) And (p[0] = #$EF) And (p[1] = #$BB) And (p[2] = #$BF) Then i := 3;
  While i < n Do
  Begin
    If p[i] <> #13 Then
    Begin
      p[j] := p[i]; Inc(j);
    End;
    Inc(i);
  End;
  PushInputFile := PushInputBuf(p, j, sz + 1, fn, True, 1);
End;

Procedure SkipLineComment;
Begin
  While Not AtEnd And (CurC <> #10) Do Adv;
End;

Procedure SkipBlockComment;
Begin
  Adv; Adv;
  While Not AtEnd Do
  Begin
    If (CurC = '*') And (PeekC(1) = '/') Then
    Begin
      Adv; Adv; Exit;
    End;
    Adv;
  End;
End;

Procedure SkipW;
Begin
  Repeat
    While Not AtEnd And (CurC <= ' ') Do Adv;
    If AtEnd Then Exit;
    If (CurC = '/') And (PeekC(1) = '/') Then SkipLineComment
    Else If (CurC = '/') And (PeekC(1) = '*') Then SkipBlockComment
    Else Exit;
  Until False;
End;

Function ReadIdent : TStr;
Var s : TStr;
Begin
  s := '';
  While Not AtEnd And IsIdC(CurC) Do
  Begin
    If Length(s) < 80 Then s := s + CurC;
    Adv;
  End;
  ReadIdent := s;
End;

{ Lit une valeur jusqu'a un des delimiteurs (hors parentheses, chaines et
  interpolations) ; les blancs sont reduits a un espace }
Function ReadRaw(Const delims : TStr) : TVal;
Var s : TStr; c, q : Char; depth, d2 : Integer; sp, tr : Boolean;

  Procedure Put(ch : Char);
  Begin
    If Length(s) < 255 Then s := s + ch Else tr := True;
  End;

Begin
  s := ''; depth := 0; sp := False; tr := False;
  While Not AtEnd Do
  Begin
    c := CurC;
    If (depth = 0) And (c = '/') And (PeekC(1) = '/') Then
    Begin
      SkipLineComment; sp := True; Continue;
    End;
    If (c = '/') And (PeekC(1) = '*') Then
    Begin
      SkipBlockComment; sp := True; Continue;
    End;
    If c <= ' ' Then
    Begin
      sp := True; Adv; Continue;
    End;
    If (depth = 0) And (Pos(c, delims) > 0) Then Break;
    If sp And (s <> '') Then Put(' ');
    sp := False;
    If c = '(' Then Inc(depth)
    Else If (c = ')') And (depth > 0) Then Dec(depth);
    If (c = '#') And (PeekC(1) = '{') Then
    Begin
      Put('#'); Adv;
      d2 := 0;
      Repeat
        c := CurC;
        If c = '{' Then Inc(d2)
        Else If c = '}' Then Dec(d2);
        If c < ' ' Then c := ' ';
        Put(c); Adv;
      Until AtEnd Or (d2 = 0);
      Continue;
    End;
    If (c = '"') Or (c = '''') Then
    Begin
      q := c; Put(c); Adv;
      While Not AtEnd And (CurC <> q) And (CurC <> #10) Do
      Begin
        If CurC = '\' Then Begin Put(CurC); Adv; End;
        Put(CurC); Adv;
      End;
      If CurC = q Then Begin Put(q); Adv; End;
      Continue;
    End;
    Put(c);
    Adv;
  End;
  If tr Then WarnMsg('texte tronqu'#130' (255 caract'#138'res au plus)');
  ReadRaw := s;
End;

{ Saute le reste d'un bloc (apres l'accolade ouvrante), jusqu'a
  l'accolade fermante }
Procedure SkipBody;
Var d, pd : Integer; c, q : Char;
Begin
  d := 1; pd := 0;
  While Not AtEnd And (d > 0) Do
  Begin
    c := CurC;
    If (c = '"') Or (c = '''') Then
    Begin
      q := c; Adv;
      While Not AtEnd And (CurC <> q) And (CurC <> #10) Do
      Begin
        If CurC = '\' Then Adv;
        Adv;
      End;
      If Not AtEnd Then Adv;
      Continue;
    End;
    If (pd = 0) And (c = '/') And (PeekC(1) = '/') Then Begin SkipLineComment; Continue; End;
    If (c = '/') And (PeekC(1) = '*') Then Begin SkipBlockComment; Continue; End;
    If c = '(' Then Inc(pd)
    Else If (c = ')') And (pd > 0) Then Dec(pd)
    Else If c = '{' Then Inc(d)
    Else If c = '}' Then Dec(d);
    Adv;
  End;
End;

{ Copie le reste d'un bloc (apres l'accolade ouvrante) sur le tas, sans l'accolade
  fermante }
Procedure CaptureBody(Var p : PChar; Var n, cap : LongInt);
Var d, pd : Integer; c, q : Char;
Begin
  p := Nil; n := 0; cap := 0;
  d := 1; pd := 0;
  While Not AtEnd Do
  Begin
    c := CurC;
    If (c = '"') Or (c = '''') Then
    Begin
      q := c; BufPut(p, n, cap, c); Adv;
      While Not AtEnd And (CurC <> q) And (CurC <> #10) Do
      Begin
        If CurC = '\' Then Begin BufPut(p, n, cap, CurC); Adv; End;
        BufPut(p, n, cap, CurC); Adv;
      End;
      If Not AtEnd Then Begin BufPut(p, n, cap, CurC); Adv; End;
      Continue;
    End;
    If (pd = 0) And (c = '/') And (PeekC(1) = '/') Then
    Begin
      SkipLineComment; Continue;
    End;
    If (c = '/') And (PeekC(1) = '*') Then
    Begin
      BufPut(p, n, cap, ' ');
      SkipBlockComment; Continue;
    End;
    If c = '(' Then Inc(pd)
    Else If (c = ')') And (pd > 0) Then Dec(pd)
    Else If c = '{' Then Inc(d)
    Else If c = '}' Then
    Begin
      Dec(d);
      If d = 0 Then Begin Adv; Break; End;
    End;
    BufPut(p, n, cap, c);
    Adv;
  End;
  If cap = 0 Then BufPut(p, n, cap, ' ');
End;

{ ============================================================
  VARIABLES ET PORTEES
  ============================================================ }

Procedure PushScope(flow : Boolean);
Begin
  If GSTop < MAX_SCOPE_DEPTH Then
  Begin
    Inc(GSTop);
    GScope[GSTop].vcnt := 0;
    GScope[GSTop].flow := flow;
  End
  Else ErrMsg('trop de port'#130'es imbriqu'#130'es');
End;

Procedure PopScope;
Begin
  If GSTop > 0 Then Dec(GSTop);
End;

Function FindVarIdx(Const name : TName; Var scope, idx : Integer) : Boolean;
Var s, i : Integer;
Begin
  FindVarIdx := True;
  For s := GSTop DownTo 1 Do
    For i := 1 To GScope[s].vcnt Do
      If GScope[s].vars[i].name = name Then
      Begin
        scope := s; idx := i; Exit;
      End;
  For i := 1 To GVCnt Do
    If GVars[i].name = name Then
    Begin
      scope := 0; idx := i; Exit;
    End;
  scope := -1; idx := -1;
  FindVarIdx := False;
End;

Function VarExists(Const name : TStr) : Boolean;
Var s, i : Integer;
Begin
  VarExists := FindVarIdx(NormName(name), s, i);
End;

Function GetVar(Const name : TStr) : TVal;
Var s, i : Integer;
Begin
  GetVar := '';
  If FindVarIdx(NormName(name), s, i) Then
  Begin
    If s = 0 Then GetVar := GVars[i].value
    Else GetVar := GScope[s].vars[i].value;
  End;
End;

Procedure SetGlobal(Const nm : TName; Const value : TVal);
Var i : Integer;
Begin
  For i := 1 To GVCnt Do
    If GVars[i].name = nm Then
    Begin
      GVars[i].value := value; Exit;
    End;
  If GVCnt >= MAX_VARS Then
  Begin
    ErrMsg('trop de variables'); Exit;
  End;
  Inc(GVCnt);
  GVars[GVCnt].name := nm;
  GVars[GVCnt].value := value;
End;

{ Variable de la portee courante (parametres, variables de boucle) }
Procedure SetLocal(Const name : TStr; Const value : TVal);
Var i : Integer; nm : TName;
Begin
  nm := NormName(name);
  If GSTop = 0 Then
  Begin
    SetGlobal(nm, value); Exit;
  End;
  For i := 1 To GScope[GSTop].vcnt Do
    If GScope[GSTop].vars[i].name = nm Then
    Begin
      GScope[GSTop].vars[i].value := value; Exit;
    End;
  If GScope[GSTop].vcnt >= MAX_SCOPE_VARS Then
  Begin
    ErrMsg('trop de variables locales'); Exit;
  End;
  Inc(GScope[GSTop].vcnt);
  GScope[GSTop].vars[GScope[GSTop].vcnt].name := nm;
  GScope[GSTop].vars[GScope[GSTop].vcnt].value := value;
End;

{ Affectation $nom: valeur : met a jour une variable locale existante ;
  une globale n'est mise a jour qu'a la racine, dans une boucle ou avec
  !global ; sinon cree une variable locale }
Procedure SetVarDecl(Const name : TStr; Const value : TVal; global_flag : Boolean);
Var s, i : Integer; nm : TName; allflow : Boolean;
Begin
  nm := NormName(name);
  If global_flag Or (GSTop = 0) Then
  Begin
    SetGlobal(nm, value); Exit;
  End;
  For s := GSTop DownTo 1 Do
    For i := 1 To GScope[s].vcnt Do
      If GScope[s].vars[i].name = nm Then
      Begin
        GScope[s].vars[i].value := value; Exit;
      End;
  allflow := True;
  For s := 1 To GSTop Do
    If Not GScope[s].flow Then allflow := False;
  If allflow Then
    For i := 1 To GVCnt Do
      If GVars[i].name = nm Then
      Begin
        GVars[i].value := value; Exit;
      End;
  SetLocal(nm, value);
End;

{ ============================================================
  EVALUATEUR D'EXPRESSIONS
  ============================================================ }

Function EvalExpr(Const s : TVal) : TVal; Forward;
Function EvalFunc(Const name0 : TStr; Const abuf : TVal) : TVal; Forward;

{ Remplace les $variables (hors chaines) ; un prefixe d'espace de noms
  (vars.$x) est retire }
Function SubstVars(Const s : TVal) : TVal;
Var r, v : TStr; i, j : Integer; nm : TName; q : Char;
Begin
  r := ''; i := 1; q := #0;
  While i <= Length(s) Do
  Begin
    If q <> #0 Then
    Begin
      If s[i] = q Then q := #0;
      r := r + s[i]; Inc(i);
    End
    Else If (s[i] = '"') Or (s[i] = '''') Then
    Begin
      q := s[i]; r := r + s[i]; Inc(i);
    End
    Else If (s[i] = '$') And (i < Length(s)) And IsIdC(s[i + 1]) Then
    Begin
      Inc(i); nm := '';
      While (i <= Length(s)) And IsIdC(s[i]) Do
      Begin
        If Length(nm) < 80 Then nm := nm + s[i];
        Inc(i);
      End;
      { espace de noms : ident. avant le $ }
      If (Length(r) > 0) And (r[Length(r)] = '.') Then
      Begin
        j := Length(r) - 1;
        While (j >= 1) And IsIdC(r[j]) Do Dec(j);
        If (j < Length(r) - 1) And IsAlpha(r[j + 1]) Then r := Copy(r, 1, j);
      End;
      If Not VarExists(nm) Then
        WarnMsg('variable non d'#130'finie : $' + nm)
      Else
      Begin
        { une liste a virgules reste une seule valeur (argument de fonction) }
        v := GetVar(nm);
        If (FindTop(v, ',', 1) > 0) And Not ((v[1] = '(') And (MatchParen(v, 1) = Length(v))) Then
          r := r + '(' + v + ')'
        Else r := r + v;
      End;
    End
    Else
    Begin
      r := r + s[i]; Inc(i);
    End;
  End;
  SubstVars := r;
End;

Function ExpandInterp(Const s : TVal) : TVal;
Var r, expr, v : TStr; i, d : Integer;
Begin
  If Pos('#{', s) = 0 Then
  Begin
    ExpandInterp := s; Exit;
  End;
  r := ''; i := 1;
  While i <= Length(s) Do
  Begin
    If (s[i] = '#') And (i < Length(s)) And (s[i + 1] = '{') Then
    Begin
      Inc(i, 2); expr := ''; d := 1;
      While i <= Length(s) Do
      Begin
        If s[i] = '{' Then Inc(d)
        Else If s[i] = '}' Then
        Begin
          Dec(d);
          If d = 0 Then Break;
        End;
        expr := expr + s[i]; Inc(i);
      End;
      Inc(i);
      v := EvalExpr(TrimS(expr));
      r := r + Unq(v);
    End
    Else
    Begin
      r := r + s[i]; Inc(i);
    End;
  End;
  ExpandInterp := r;
End;

{ Arguments d'un appel (virgules hors parentheses et chaines) }
Function ParseArgs(Const s : TVal; Var args : TArgs) : Integer;
Var lst : TList; n, i : Integer;
Begin
  SplitTop(s, ',', lst, n);
  If n > MAX_PARAMS Then n := MAX_PARAMS;
  For i := 1 To n Do
  Begin
    args[i - 1] := lst[i];
    If EndW(args[i - 1], '...') Then args[i - 1] := TrimS(Copy(args[i - 1], 1, Length(args[i - 1]) - 3));
  End;
  ParseArgs := n;
End;

Function FindMixin(Const name : TStr; fn : Boolean) : Integer;
Var i : Integer; nm : TName;
Begin
  nm := NormName(name);
  FindMixin := 0;
  For i := 1 To GMCnt Do
    If (GMix[i].is_func = fn) And (GMix[i].name = nm) Then
    Begin
      FindMixin := i; Exit;
    End;
End;

{ Valeur d'une cle dans une table "cle: valeur, ..." }
Function MapGet(Const map, key : TStr; Var found : Boolean) : TVal;
Var lst : TList; n, i, p : Integer; k : TStr;
Begin
  MapGet := ''; found := False;
  SplitList(map, lst, n);
  For i := 1 To n Do
  Begin
    p := FindTop(lst[i], ':', 1);
    If p > 0 Then
    Begin
      k := TrimS(Copy(lst[i], 1, p - 1));
      If Unq(k) = Unq(key) Then
      Begin
        MapGet := TrimS(Copy(lst[i], p + 1, 255));
        found := True; Exit;
      End;
    End;
  End;
End;

Procedure ProcessBlock(Var blk : TBlk); Forward;

{ Appel d'une fonction definie par @function }
Function CallUser(mi : Integer; Const abuf : TVal) : TVal;
Var args, vals : TArgs; argc, i, savedTop, saveDep : Integer; blk : TBlk;
    r : TVal; ok : Boolean;
Begin
  CallUser := '';
  If CallDepth >= MAX_CALL Then
  Begin
    ErrMsg('appels de fonctions trop imbriqu'#130's (r'#130'cursion sans fin ?)');
    Exit;
  End;
  argc := ParseArgs(abuf, args);
  For i := 0 To argc - 1 Do vals[i] := EvalExpr(args[i]);
  PushScope(False);
  For i := 1 To GMix[mi].param_count Do
  Begin
    If i - 1 < argc Then SetLocal(GMix[mi].params[i], vals[i - 1])
    Else If GMix[mi].defaults[i] <> '' Then SetLocal(GMix[mi].params[i], EvalExpr(GMix[mi].defaults[i]))
    Else SetLocal(GMix[mi].params[i], '');
  End;
  savedTop := ITop;
  saveDep := GSDep;
  FuncRet := False; FuncRetVal := '';
  ok := PushInputBuf(GMix[mi].body, GMix[mi].blen, 0, GMix[mi].fname, False, GMix[mi].line0);
  If ok Then
  Begin
    Inc(CallDepth); Inc(FuncDepth);
    blk.idx := -1; blk.depth := 0; blk.atrule := True;
    ProcessBlock(blk);
    Dec(CallDepth); Dec(FuncDepth);
  End;
  r := FuncRetVal;
  If Not FuncRet Then WarnMsg('@function ' + GMix[mi].name + ' sans @return');
  While ITop > savedTop Do PopInput;
  GSDep := saveDep;
  FuncRet := False;
  PopScope;
  CallUser := r;
End;

{ Fonctions integrees ; renvoie '' si la fonction n'est pas connue ou si
  ses arguments ne conviennent pas }
Function CallFunc(Const name : TStr; Var args : TArgs; argc : Integer) : TVal;
Var
  c, c2   : TColor;
  h, sat, l, v, a, n, w : Double;
  ok, found : Boolean;
  s, t    : TVal;
  i, j    : Integer;
  un      : TStr;
  lst     : TList;
  cnt     : Integer;
Begin
  CallFunc := '';

  { === Couleurs === }
  If (name = 'lighten') Or (name = 'darken') Or (name = 'saturate') Or
     (name = 'desaturate') Or (name = 'adjust-hue') Then
  Begin
    If argc < 2 Then Exit;
    c := ParseColor(EvalExpr(args[0]));
    If Not c.valid Then Exit;
    n := StrFlt(EvalExpr(args[1]), ok);
    If Not ok Then Exit;
    RGBtoHSL(c.r, c.g, c.b, h, sat, l);
    If name = 'lighten' Then l := ClampD(l + n / 100, 0, 1)
    Else If name = 'darken' Then l := ClampD(l - n / 100, 0, 1)
    Else If name = 'saturate' Then sat := ClampD(sat + n / 100, 0, 1)
    Else If name = 'desaturate' Then sat := ClampD(sat - n / 100, 0, 1)
    Else h := h + n / 360;
    HSLtoRGB(h, sat, l, c.r, c.g, c.b);
    CallFunc := ColorStr(c); Exit;
  End;
  If name = 'mix' Then
  Begin
    If argc < 2 Then Exit;
    c  := ParseColor(EvalExpr(args[0]));
    c2 := ParseColor(EvalExpr(args[1]));
    If Not c.valid Or Not c2.valid Then Exit;
    n := 0.5;
    If argc >= 3 Then n := ClampD(StrFlt(EvalExpr(args[2]), ok) / 100, 0, 1);
    { poids de Sass : tient compte des opacites }
    w := 2 * n - 1; a := c.a - c2.a;
    If Abs(w * a + 1) < 0.00001 Then v := w Else v := (w + a) / (1 + w * a);
    v := (v + 1) / 2;
    c.r := ClampB(ClampL(c.r * v + c2.r * (1 - v)));
    c.g := ClampB(ClampL(c.g * v + c2.g * (1 - v)));
    c.b := ClampB(ClampL(c.b * v + c2.b * (1 - v)));
    c.a := c.a * n + c2.a * (1 - n);
    CallFunc := ColorStr(c); Exit;
  End;
  If (name = 'rgba') Or (name = 'rgb') Then
  Begin
    If argc = 2 Then
    Begin
      c := ParseColor(EvalExpr(args[0]));
      If Not c.valid Then Exit;
      c.a := ClampD(StrFlt(EvalExpr(args[1]), ok), 0, 1);
      If Not ok Then Exit;
      CallFunc := ColorStr(c); Exit;
    End;
    If argc < 3 Then Exit;
    For i := 0 To argc - 1 Do
      If Not IsNum(EvalExpr(args[i])) Then Exit;
    For i := 0 To 2 Do
    Begin
      s := EvalExpr(args[i]);
      v := StrFlt(s, ok);
      If GetUnit(s) = '%' Then v := v * 255 / 100;
      j := ClampB(ClampL(v));
      If i = 0 Then c.r := j Else If i = 1 Then c.g := j Else c.b := j;
    End;
    c.a := 1.0;
    If argc >= 4 Then c.a := ClampD(StrFlt(EvalExpr(args[3]), ok), 0, 1);
    c.valid := True;
    CallFunc := ColorStr(c); Exit;
  End;
  If (name = 'hsl') Or (name = 'hsla') Then
  Begin
    If argc < 3 Then Exit;
    For i := 0 To argc - 1 Do
      If Not IsNum(EvalExpr(args[i])) Then Exit;
    h   := StrFlt(EvalExpr(args[0]), ok) / 360;
    sat := StrFlt(EvalExpr(args[1]), ok) / 100;
    l   := StrFlt(EvalExpr(args[2]), ok) / 100;
    c.a := 1.0;
    If argc >= 4 Then c.a := ClampD(StrFlt(EvalExpr(args[3]), ok), 0, 1);
    HSLtoRGB(h, sat, l, c.r, c.g, c.b);
    c.valid := True;
    CallFunc := ColorStr(c); Exit;
  End;
  If (name = 'opacify') Or (name = 'fade-in') Or (name = 'transparentize') Or (name = 'fade-out') Then
  Begin
    If argc < 2 Then Exit;
    c := ParseColor(EvalExpr(args[0]));
    If Not c.valid Then Exit;
    n := StrFlt(EvalExpr(args[1]), ok);
    If (name = 'opacify') Or (name = 'fade-in') Then c.a := ClampD(c.a + n, 0, 1)
    Else c.a := ClampD(c.a - n, 0, 1);
    CallFunc := ColorStr(c); Exit;
  End;
  If (name = 'invert') Or (name = 'grayscale') Or (name = 'complement') Then
  Begin
    If argc < 1 Then Exit;
    c := ParseColor(EvalExpr(args[0]));
    If Not c.valid Then Exit;
    If name = 'invert' Then
    Begin
      c.r := 255 - c.r; c.g := 255 - c.g; c.b := 255 - c.b;
    End
    Else
    Begin
      RGBtoHSL(c.r, c.g, c.b, h, sat, l);
      If name = 'grayscale' Then sat := 0 Else h := h + 0.5;
      HSLtoRGB(h, sat, l, c.r, c.g, c.b);
    End;
    CallFunc := ColorStr(c); Exit;
  End;
  If (name = 'red') Or (name = 'green') Or (name = 'blue') Or (name = 'alpha') Or (name = 'opacity') Or
     (name = 'hue') Or (name = 'saturation') Or (name = 'lightness') Then
  Begin
    If argc < 1 Then Exit;
    c := ParseColor(EvalExpr(args[0]));
    If Not c.valid Then Exit;
    RGBtoHSL(c.r, c.g, c.b, h, sat, l);
    If name = 'red' Then CallFunc := IntStr(c.r)
    Else If name = 'green' Then CallFunc := IntStr(c.g)
    Else If name = 'blue' Then CallFunc := IntStr(c.b)
    Else If name = 'hue' Then CallFunc := FltStr(h * 360, PREC) + 'deg'
    Else If name = 'saturation' Then CallFunc := FltStr(sat * 100, PREC) + '%'
    Else If name = 'lightness' Then CallFunc := FltStr(l * 100, PREC) + '%'
    Else CallFunc := FltStr(c.a, 3);
    Exit;
  End;

  { === Mathematiques === }
  If (name = 'abs') Or (name = 'ceil') Or (name = 'floor') Or (name = 'round') Or
     (name = 'percentage') Or (name = 'sqrt') Then
  Begin
    If argc < 1 Then Exit;
    s := EvalExpr(args[0]);
    v := StrFlt(s, ok);
    If Not ok Then Exit;
    un := GetUnit(s);
    If name = 'abs' Then CallFunc := FltStr(Abs(v), PREC) + un
    Else If name = 'ceil' Then
    Begin
      If v > IntPart(v) Then v := IntPart(v) + 1 Else v := IntPart(v);
      CallFunc := FltStr(v, 0) + un;
    End
    Else If name = 'floor' Then
    Begin
      If v < IntPart(v) Then v := IntPart(v) - 1 Else v := IntPart(v);
      CallFunc := FltStr(v, 0) + un;
    End
    Else If name = 'round' Then
    Begin
      If v >= 0 Then v := IntPart(v + 0.5) Else v := -IntPart(-v + 0.5);
      CallFunc := FltStr(v, 0) + un;
    End
    Else If name = 'sqrt' Then
    Begin
      If v < 0 Then Exit;
      CallFunc := FltStr(Sqrt(v), PREC) + un;
    End
    Else CallFunc := FltStr(v * 100, PREC) + '%';
    Exit;
  End;
  If (name = 'pow') Or (name = 'div') Then
  Begin
    If argc < 2 Then Exit;
    s := EvalExpr(args[0]); t := EvalExpr(args[1]);
    v := StrFlt(s, ok); If Not ok Then Exit;
    n := StrFlt(t, ok); If Not ok Then Exit;
    If name = 'div' Then
    Begin
      If Abs(n) < 1E-12 Then Begin ErrMsg('division par z'#130'ro'); Exit; End;
      un := GetUnit(s);
      If GetUnit(s) = GetUnit(t) Then un := ''
      Else If GetUnit(t) <> '' Then Exit;
      CallFunc := FltStr(v / n, PREC) + un; Exit;
    End;
    j := TruncL(n);
    If (j < 0) Or (j > 64) Then Exit;
    w := 1;
    For i := 1 To j Do
    Begin
      If Abs(w) > 1.0E100 Then Exit;
      w := w * v;
    End;
    CallFunc := FltStr(w, PREC) + GetUnit(s); Exit;
  End;
  If (name = 'min') Or (name = 'max') Then
  Begin
    If argc < 1 Then Exit;
    s := EvalExpr(args[0]);
    v := StrFlt(s, ok); If Not ok Then Exit;
    un := GetUnit(s);
    For i := 1 To argc - 1 Do
    Begin
      t := EvalExpr(args[i]);
      n := StrFlt(t, ok);
      If Not ok Then Exit;
      If (GetUnit(t) <> un) And (GetUnit(t) <> '') And (un <> '') Then Exit;  { CSS min()/max() }
      If un = '' Then un := GetUnit(t);
      If ((name = 'min') And (n < v)) Or ((name = 'max') And (n > v)) Then v := n;
    End;
    CallFunc := FltStr(v, PREC) + un; Exit;
  End;
  If name = 'random' Then
  Begin
    If argc >= 1 Then
    Begin
      j := TruncL(StrFlt(EvalExpr(args[0]), ok));
      If j < 1 Then j := 1;
      CallFunc := IntStr(1 + Random(j));
    End
    Else CallFunc := FltStr(Random(100000) / 100000, PREC);
    Exit;
  End;

  { === Chaines === }
  If name = 'quote' Then
  Begin
    If argc < 1 Then Exit;
    CallFunc := '"' + Unq(EvalExpr(args[0])) + '"'; Exit;
  End;
  If name = 'unquote' Then
  Begin
    If argc < 1 Then Exit;
    CallFunc := Unq(EvalExpr(args[0])); Exit;
  End;
  If name = 'str-length' Then
  Begin
    If argc < 1 Then Exit;
    CallFunc := IntStr(Length(Unq(EvalExpr(args[0])))); Exit;
  End;
  If (name = 'to-upper-case') Or (name = 'to-lower-case') Then
  Begin
    If argc < 1 Then Exit;
    s := EvalExpr(args[0]);
    If name = 'to-upper-case' Then t := UpStr(Unq(s)) Else t := LoStr(Unq(s));
    If IsQuoted(s) Then CallFunc := '"' + t + '"' Else CallFunc := t;
    Exit;
  End;
  If name = 'str-insert' Then
  Begin
    If argc < 3 Then Exit;
    s := Unq(EvalExpr(args[0]));
    t := Unq(EvalExpr(args[1]));
    i := TruncL(StrFlt(EvalExpr(args[2]), ok));
    If i < 0 Then i := Length(s) + i + 2;
    If i < 1 Then i := 1;
    If i > Length(s) + 1 Then i := Length(s) + 1;
    CallFunc := '"' + Copy(s, 1, i - 1) + t + Copy(s, i, 255) + '"'; Exit;
  End;
  If name = 'str-slice' Then
  Begin
    If argc < 2 Then Exit;
    s := Unq(EvalExpr(args[0]));
    i := TruncL(StrFlt(EvalExpr(args[1]), ok));
    If argc >= 3 Then j := TruncL(StrFlt(EvalExpr(args[2]), ok)) Else j := -1;
    If i < 0 Then i := Length(s) + i + 1;
    If j < 0 Then j := Length(s) + j + 1;
    If i < 1 Then i := 1;
    If j > Length(s) Then j := Length(s);
    If j < i Then CallFunc := '""'
    Else CallFunc := '"' + Copy(s, i, j - i + 1) + '"';
    Exit;
  End;
  If name = 'str-index' Then
  Begin
    If argc < 2 Then Exit;
    s := Unq(EvalExpr(args[0]));
    t := Unq(EvalExpr(args[1]));
    i := PosN(t, s, 1);
    If i > 0 Then CallFunc := IntStr(i) Else CallFunc := 'null';
    Exit;
  End;

  { === Listes et tables === }
  If name = 'length' Then
  Begin
    If argc < 1 Then Exit;
    SplitList(EvalExpr(args[0]), lst, cnt);
    CallFunc := IntStr(cnt); Exit;
  End;
  If name = 'nth' Then
  Begin
    If argc < 2 Then Exit;
    SplitList(EvalExpr(args[0]), lst, cnt);
    i := TruncL(StrFlt(EvalExpr(args[1]), ok));
    If i < 0 Then i := cnt + i + 1;
    If (i < 1) Or (i > cnt) Then
    Begin
      ErrMsg('nth : indice ' + IntStr(i) + ' hors de la liste'); CallFunc := 'null'; Exit;
    End;
    CallFunc := lst[i]; Exit;
  End;
  If (name = 'join') Or (name = 'append') Then
  Begin
    If argc < 2 Then Exit;
    s := EvalExpr(args[0]); t := EvalExpr(args[1]);
    If (Length(s) >= 2) And (s[1] = '(') And (MatchParen(s, 1) = Length(s)) Then s := Copy(s, 2, Length(s) - 2);
    If (Length(t) >= 2) And (t[1] = '(') And (MatchParen(t, 1) = Length(t)) Then t := Copy(t, 2, Length(t) - 2);
    If TrimS(s) = '' Then Begin CallFunc := t; Exit; End;
    If (argc >= 3) And (Unq(EvalExpr(args[2])) = 'comma') Then CallFunc := s + ', ' + t
    Else If (argc >= 3) And (Unq(EvalExpr(args[2])) = 'space') Then CallFunc := s + ' ' + t
    Else If FindTop(s, ',', 1) > 0 Then CallFunc := s + ', ' + t
    Else CallFunc := s + ' ' + t;
    Exit;
  End;
  If name = 'index' Then
  Begin
    If argc < 2 Then Exit;
    SplitList(EvalExpr(args[0]), lst, cnt);
    t := Unq(EvalExpr(args[1]));
    CallFunc := 'null';
    For i := 1 To cnt Do
      If Unq(lst[i]) = t Then Begin CallFunc := IntStr(i); Exit; End;
    Exit;
  End;
  If name = 'zip' Then
  Begin
    If argc < 1 Then Exit;
    s := '';
    For i := 0 To argc - 1 Do
    Begin
      If s <> '' Then s := s + ' ';
      s := s + EvalExpr(args[i]);
    End;
    CallFunc := s; Exit;
  End;
  If (name = 'map-get') Or (name = 'map-has-key') Then
  Begin
    If argc < 2 Then Exit;
    s := MapGet(EvalExpr(args[0]), EvalExpr(args[1]), found);
    If name = 'map-has-key' Then CallFunc := BoolStr(found)
    Else If found Then CallFunc := s
    Else CallFunc := 'null';
    Exit;
  End;
  If (name = 'map-keys') Or (name = 'map-values') Then
  Begin
    If argc < 1 Then Exit;
    SplitList(EvalExpr(args[0]), lst, cnt);
    s := '';
    For i := 1 To cnt Do
    Begin
      j := FindTop(lst[i], ':', 1);
      If j > 0 Then
      Begin
        If s <> '' Then s := s + ', ';
        If name = 'map-keys' Then s := s + TrimS(Copy(lst[i], 1, j - 1))
        Else s := s + TrimS(Copy(lst[i], j + 1, 255));
      End;
    End;
    If s = '' Then s := 'null';
    CallFunc := s; Exit;
  End;

  { === Types === }
  If name = 'type-of' Then
  Begin
    If argc < 1 Then Exit;
    s := TrimS(EvalExpr(args[0]));
    c := ParseColor(s);
    If c.valid Then CallFunc := 'color'
    Else If (s = 'true') Or (s = 'false') Then CallFunc := 'bool'
    Else If s = 'null' Then CallFunc := 'null'
    Else If IsNum(s) Then CallFunc := 'number'
    Else If (FindTop(s, ':', 1) > 0) And (FindTop(s, ',', 1) > 0) Then CallFunc := 'map'
    Else If (FindTop(s, ',', 1) > 0) Or ((FindTop(s, ' ', 1) > 0) And Not IsQuoted(s)) Then CallFunc := 'list'
    Else CallFunc := 'string';
    Exit;
  End;
  If name = 'unit' Then
  Begin
    If argc < 1 Then Exit;
    CallFunc := '"' + GetUnit(EvalExpr(args[0])) + '"'; Exit;
  End;
  If name = 'unitless' Then
  Begin
    If argc < 1 Then Exit;
    CallFunc := BoolStr(GetUnit(EvalExpr(args[0])) = ''); Exit;
  End;
  If name = 'inspect' Then
  Begin
    If argc < 1 Then Exit;
    s := EvalExpr(args[0]);
    If s = '' Then s := 'null';
    CallFunc := s; Exit;
  End;
  If name = 'variable-exists' Then
  Begin
    If argc < 1 Then Exit;
    CallFunc := BoolStr(VarExists(Unq(EvalExpr(args[0])))); Exit;
  End;
  If (name = 'mixin-exists') Or (name = 'function-exists') Then
  Begin
    If argc < 1 Then Exit;
    CallFunc := BoolStr(FindMixin(Unq(EvalExpr(args[0])), name = 'function-exists') > 0); Exit;
  End;
  If name = 'if' Then
  Begin
    If argc < 3 Then Exit;
    If IsTrue(EvalExpr(args[0])) Then s := EvalExpr(args[1]) Else s := EvalExpr(args[2]);
    If s = '' Then s := 'null';
    CallFunc := s;
    Exit;
  End;
End;

{ Appel de fonction dans une valeur }
Function EvalFunc(Const name0 : TStr; Const abuf : TVal) : TVal;
Var name : TStr; p, i, argc, mi : Integer; args : TArgs; r, t : TVal;
Begin
  name := LoStr(name0);
  p := Length(name);
  While (p > 0) And (name[p] <> '.') Do Dec(p);
  If p > 0 Then name := Copy(name, p + 1, 255);
  { fonctions CSS recopiees telles quelles }
  If (name = 'calc') Or (name = 'url') Or (name = 'var') Or (name = 'env') Or
     (name = 'attr') Or (name = 'format') Or (name = 'local') Or (name = 'element') Or
     (name = 'expression') Or (name = '-webkit-calc') Or (name = '-moz-calc') Or
     (name = 'counter') Or (name = 'counters') Or (name = 'clamp') Then
  Begin
    t := abuf;
    For i := 1 To Length(t) Do If t[i] = #127 Then t[i] := '/';
    EvalFunc := name0 + '(' + t + ')'; Exit;
  End;
  mi := FindMixin(name, True);
  If mi > 0 Then
  Begin
    EvalFunc := CallUser(mi, abuf); Exit;
  End;
  argc := ParseArgs(abuf, args);
  r := CallFunc(name, args, argc);
  If r <> '' Then
  Begin
    EvalFunc := r; Exit;
  End;
  t := name0 + '(';
  For i := 0 To argc - 1 Do
  Begin
    If i > 0 Then t := t + ', ';
    t := t + EvalExpr(args[i]);
  End;
  EvalFunc := t + ')';
End;

Procedure Classify(Const r : TVal; Var tk : TTok);
Begin
  If NumParse(r, tk.v, tk.u) Then tk.k := TK_NUM
  Else tk.k := TK_WORD;
  tk.s := r;
End;

Function TokStr(Var tk : TTok) : TVal;
Begin
  If tk.k = TK_NUM Then TokStr := FltStr(tk.v, PREC) + tk.u
  Else If (tk.k = TK_OP) And (tk.s = #127) Then TokStr := '/'
  Else TokStr := tk.s;
End;

{ Decoupe un terme de liste en jetons ; les groupes ( ) et les appels de
  fonctions sont evalues ici }
Function Tokenize(Const t : TVal; Var tk : TToks) : Integer;
Var i, j, k, n : Integer; c, nx, nx2 : Char; sp, prevOp, numNext : Boolean; w : TVal;
Begin
  n := 0; i := 1; sp := False;
  While i <= Length(t) Do
  Begin
    c := t[i];
    If c <= ' ' Then
    Begin
      sp := True; Inc(i); Continue;
    End;
    If n >= MAX_TOKS Then
    Begin
      tk[n].k := TK_WORD;
      tk[n].s := TokStr(tk[n]) + ' ' + Copy(t, i, 255);
      Break;
    End;
    Inc(n);
    tk[n].sp := sp; sp := False;
    tk[n].u := ''; tk[n].v := 0; tk[n].s := '';
    If i < Length(t) Then nx := t[i + 1] Else nx := ' ';
    If i + 1 < Length(t) Then nx2 := t[i + 2] Else nx2 := ' ';
    If (c = '"') Or (c = '''') Then
    Begin
      j := i + 1;
      While (j <= Length(t)) And (t[j] <> c) Do
      Begin
        If t[j] = '\' Then Inc(j);
        Inc(j);
      End;
      tk[n].k := TK_WORD;
      tk[n].s := Copy(t, i, j - i + 1);
      i := j + 1;
    End
    Else If c = '(' Then
    Begin
      j := MatchParen(t, i);
      Inc(DivForce);
      w := EvalExpr(Copy(t, i + 1, j - i - 1));
      Dec(DivForce);
      Classify(w, tk[n]);
      i := j + 1;
    End
    Else If (c = '*') Or (c = '/') Or (c = '%') Or (c = #127) Then
    Begin
      tk[n].k := TK_OP; tk[n].s := c; Inc(i);
    End
    Else If (c = '-') Or (c = '+') Then
    Begin
      numNext := IsDigit(nx) Or ((nx = '.') And IsDigit(nx2));
      prevOp := (n = 1) Or (tk[n - 1].k = TK_OP);
      If numNext And (prevOp Or tk[n].sp) Then
      Begin
        j := i + 1;
        While (j <= Length(t)) And (IsDigit(t[j]) Or (t[j] = '.')) Do Inc(j);
        While (j <= Length(t)) And (IsAlpha(t[j]) Or (t[j] = '%')) Do Inc(j);
        Classify(Copy(t, i, j - i), tk[n]);
        i := j;
      End
      Else If (c = '-') And (IsAlpha(nx) Or (nx = '-') Or (nx = '_') Or (nx = '#')) And (prevOp Or tk[n].sp) Then
      Begin
        j := i + 1;
        While (j <= Length(t)) And (t[j] > ' ') And (t[j] <> '(') And (t[j] <> ')') And
              (t[j] <> '"') And (t[j] <> '''') And (t[j] <> ',') And (t[j] <> '*') And (t[j] <> '/') And (t[j] <> #127) Do Inc(j);
        w := Copy(t, i, j - i);
        If (j <= Length(t)) And (t[j] = '(') Then
        Begin
          k := MatchParen(t, j);
          Inc(DivForce);
          w := EvalFunc(w, Copy(t, j + 1, k - j - 1));
          Dec(DivForce);
          j := k + 1;
        End;
        Classify(w, tk[n]);
        i := j;
      End
      Else
      Begin
        tk[n].k := TK_OP; tk[n].s := c; Inc(i);
      End;
    End
    Else If IsDigit(c) Or ((c = '.') And IsDigit(nx)) Then
    Begin
      j := i;
      While (j <= Length(t)) And (IsDigit(t[j]) Or (t[j] = '.')) Do Inc(j);
      If (j < Length(t)) And ((t[j] = 'e') Or (t[j] = 'E')) And IsDigit(t[j + 1]) Then
      Begin
        Inc(j);
        While (j <= Length(t)) And IsDigit(t[j]) Do Inc(j);
      End;
      While (j <= Length(t)) And (IsAlpha(t[j]) Or (t[j] = '%')) Do Inc(j);
      Classify(Copy(t, i, j - i), tk[n]);
      i := j;
    End
    Else
    Begin
      j := i;
      While (j <= Length(t)) And (t[j] > ' ') And (t[j] <> '(') And (t[j] <> ')') And
            (t[j] <> '"') And (t[j] <> '''') And (t[j] <> ',') And (t[j] <> '*') And (t[j] <> '/') And (t[j] <> #127) Do Inc(j);
      If j = i Then j := i + 1;
      w := Copy(t, i, j - i);
      If (j <= Length(t)) And (t[j] = '(') Then
      Begin
        k := MatchParen(t, j);
        Inc(DivForce);
        w := EvalFunc(w, Copy(t, j + 1, k - j - 1));
        Dec(DivForce);
        j := k + 1;
      End;
      Classify(w, tk[n]);
      i := j;
    End;
  End;
  Tokenize := n;
End;

Function IsPlainId(Const s : TStr) : Boolean;
Var i : Integer;
Begin
  IsPlainId := False;
  If (s = '') Or Not (IsAlpha(s[1]) Or (s[1] = '-') Or (s[1] = '_')) Then Exit;
  For i := 1 To Length(s) Do
    If Not IsIdC(s[i]) Then Exit;
  IsPlainId := True;
End;

Procedure BinOp(Var L : TTok; op : Char; Var R : TTok; spaced : Boolean);
Var u : TName; v : Double; ok : Boolean; w : TVal;
Begin
  ok := False; v := 0; u := '';
  If (L.k = TK_NUM) And (R.k = TK_NUM) Then
  Begin
    Case op Of
      '+', '-':
        If (L.u = R.u) Or (L.u = '') Or (R.u = '') Then
        Begin
          If L.u = '' Then u := R.u Else u := L.u;
          If op = '+' Then v := L.v + R.v Else v := L.v - R.v;
          ok := True;
        End;
      '*':
        If (L.u = '') Or (R.u = '') Then
        Begin
          If L.u = '' Then u := R.u Else u := L.u;
          If (Abs(L.v) < 1.0E150) And (Abs(R.v) < 1.0E150) Then
          Begin
            v := L.v * R.v; ok := True;
          End;
        End;
      '/', #127:
        If (DivForce > 0) Or (op = #127) Then
        Begin
          If Abs(R.v) < 1.0E-12 Then ErrMsg('division par z'#130'ro')
          Else If L.u = R.u Then Begin u := ''; v := L.v / R.v; ok := True; End
          Else If R.u = '' Then Begin u := L.u; v := L.v / R.v; ok := True; End;
        End;
      '%':
        If (Abs(R.v) > 1.0E-12) And ((L.u = R.u) Or (R.u = '')) Then
        Begin
          u := L.u; v := L.v - R.v * IntPart(L.v / R.v); ok := True;
        End;
    End;
    If ok Then
    Begin
      L.k := TK_NUM; L.v := v; L.u := u; L.s := '';
      Exit;
    End;
  End;
  { pas de calcul : texte }
  If (op = '+') And ((L.k <> TK_NUM) Or (R.k <> TK_NUM)) Then
  Begin
    If IsQuoted(L.s) Or IsQuoted(R.s) Then
      w := '"' + Unq(TokStr(L)) + Unq(TokStr(R)) + '"'
    Else
      w := TokStr(L) + TokStr(R);
  End
  Else If (op = '/') Or (op = #127) Then
    w := TokStr(L) + '/' + TokStr(R)
  Else If (op = '-') And IsPlainId(L.s) And IsPlainId(R.s) Then
    w := L.s + '-' + R.s
  Else
    w := TokStr(L) + ' ' + op + ' ' + TokStr(R);
  L.k := TK_WORD; L.s := w; L.u := '';
End;

Procedure ParsePrim(Var tk : TToks; n : Integer; Var pos : Integer; Var res : TTok);
Begin
  If pos > n Then
  Begin
    res.k := TK_WORD; res.s := ''; res.u := ''; res.v := 0;
    Exit;
  End;
  If (tk[pos].k = TK_OP) And (tk[pos].s = '-') And (pos < n) And (tk[pos + 1].k <> TK_OP) Then
  Begin
    Inc(pos);
    ParsePrim(tk, n, pos, res);
    If res.k = TK_NUM Then res.v := -res.v
    Else res.s := '-' + res.s;
    Exit;
  End;
  res := tk[pos];
  Inc(pos);
End;

Procedure ParseMul(Var tk : TToks; n : Integer; Var pos : Integer; Var res : TTok);
Var R : TTok; op : Char; spaced : Boolean;
Begin
  ParsePrim(tk, n, pos, res);
  While (pos < n) And (tk[pos].k = TK_OP) And
        ((tk[pos].s = '*') Or (tk[pos].s = '/') Or (tk[pos].s = '%') Or (tk[pos].s = #127)) Do
  Begin
    op := tk[pos].s[1];
    spaced := tk[pos].sp And tk[pos + 1].sp;
    Inc(pos);
    ParsePrim(tk, n, pos, R);
    BinOp(res, op, R, spaced);
  End;
End;

Procedure ParseAdd(Var tk : TToks; n : Integer; Var pos : Integer; Var res : TTok);
Var R : TTok; op : Char;
Begin
  ParseMul(tk, n, pos, res);
  While (pos < n) And (tk[pos].k = TK_OP) And ((tk[pos].s = '+') Or (tk[pos].s = '-')) Do
  Begin
    op := tk[pos].s[1];
    Inc(pos);
    ParseMul(tk, n, pos, R);
    BinOp(res, op, R, True);
  End;
End;

{ Terme de liste separe par des espaces }
Function EvalSpace(Const t : TVal) : TVal;
Var tk : TToks; n, pos : Integer; r : TTok; res : TStr;
Begin
  n := Tokenize(t, tk);
  res := ''; pos := 1;
  While pos <= n Do
  Begin
    ParseAdd(tk, n, pos, r);
    If res <> '' Then res := res + ' ';
    res := res + TokStr(r);
  End;
  EvalSpace := res;
End;

{ Liste separee par des virgules }
Function EvalList(Const t : TVal) : TVal;
Var res, part : TStr; st, p : Integer;
Begin
  If FindTop(t, ',', 1) = 0 Then
  Begin
    EvalList := EvalSpace(t); Exit;
  End;
  res := ''; st := 1;
  Repeat
    p := FindTop(t, ',', st);
    If p = 0 Then part := Copy(t, st, 255) Else part := Copy(t, st, p - st);
    part := TrimS(part);
    If part <> '' Then
    Begin
      If res <> '' Then res := res + ', ';
      res := res + EvalSpace(part);
    End;
    st := p + 1;
  Until p = 0;
  EvalList := res;
End;

Function NumCmp(Const a, b : TVal; Var r : Integer) : Boolean;
Var va, vb : Double; ua, ub : TName;
Begin
  NumCmp := False; r := 0;
  If Not NumParse(a, va, ua) Or Not NumParse(b, vb, ub) Then Exit;
  If Abs(va - vb) < 1.0E-9 Then r := 0
  Else If va < vb Then r := -1
  Else r := 1;
  NumCmp := True;
End;

Function EvalExpr0(Const s : TVal) : TVal;
Var t, a, b : TVal; i, r : Integer;
Begin
  t := TrimS(SubstVars(TrimS(s)));
  t := TrimS(ExpandInterp(t));
  EvalExpr0 := t;
  If t = '' Then Exit;

  { or, and, not }
  i := FindTop(t, ' or ', 1);
  If i > 0 Then
  Begin
    EvalExpr0 := BoolStr(IsTrue(EvalExpr(Copy(t, 1, i - 1))) Or IsTrue(EvalExpr(Copy(t, i + 4, 255))));
    Exit;
  End;
  i := FindTop(t, ' and ', 1);
  If i > 0 Then
  Begin
    EvalExpr0 := BoolStr(IsTrue(EvalExpr(Copy(t, 1, i - 1))) And IsTrue(EvalExpr(Copy(t, i + 5, 255))));
    Exit;
  End;
  If StartW(t, 'not ') Then
  Begin
    EvalExpr0 := BoolStr(Not IsTrue(EvalExpr(Copy(t, 5, 255))));
    Exit;
  End;

  { comparaisons }
  i := FindTop(t, '==', 1);
  If i > 0 Then
  Begin
    a := EvalExpr(Copy(t, 1, i - 1)); b := EvalExpr(Copy(t, i + 2, 255));
    If NumCmp(a, b, r) Then EvalExpr0 := BoolStr((r = 0) And (GetUnit(a) = GetUnit(b)))
    Else EvalExpr0 := BoolStr(Unq(a) = Unq(b));
    Exit;
  End;
  i := FindTop(t, '!=', 1);
  If i > 0 Then
  Begin
    a := EvalExpr(Copy(t, 1, i - 1)); b := EvalExpr(Copy(t, i + 2, 255));
    If NumCmp(a, b, r) Then EvalExpr0 := BoolStr((r <> 0) Or (GetUnit(a) <> GetUnit(b)))
    Else EvalExpr0 := BoolStr(Unq(a) <> Unq(b));
    Exit;
  End;
  i := FindTop(t, '>=', 1);
  If i > 0 Then
  Begin
    If NumCmp(EvalExpr(Copy(t, 1, i - 1)), EvalExpr(Copy(t, i + 2, 255)), r) Then
      EvalExpr0 := BoolStr(r >= 0)
    Else ErrMsg('comparaison de valeurs non num'#130'riques : ' + t);
    Exit;
  End;
  i := FindTop(t, '<=', 1);
  If i > 0 Then
  Begin
    If NumCmp(EvalExpr(Copy(t, 1, i - 1)), EvalExpr(Copy(t, i + 2, 255)), r) Then
      EvalExpr0 := BoolStr(r <= 0)
    Else ErrMsg('comparaison de valeurs non num'#130'riques : ' + t);
    Exit;
  End;
  i := FindTop(t, '>', 1);
  If i > 1 Then
  Begin
    If NumCmp(EvalExpr(Copy(t, 1, i - 1)), EvalExpr(Copy(t, i + 1, 255)), r) Then
      EvalExpr0 := BoolStr(r > 0)
    Else ErrMsg('comparaison de valeurs non num'#130'riques : ' + t);
    Exit;
  End;
  i := FindTop(t, '<', 1);
  If i > 1 Then
  Begin
    If NumCmp(EvalExpr(Copy(t, 1, i - 1)), EvalExpr(Copy(t, i + 1, 255)), r) Then
      EvalExpr0 := BoolStr(r < 0)
    Else ErrMsg('comparaison de valeurs non num'#130'riques : ' + t);
    Exit;
  End;

  { chaine seule }
  If IsQuoted(t) And (FindTop(Copy(t, 2, Length(t) - 2), '"', 1) = 0) And (Pos('+', t) = 0) Then Exit;

  EvalExpr0 := EvalList(t);
End;

{ Comme Sass, la barre / ne divise que si un de ses operandes est une
  variable, un appel de fonction ou un groupe entre parentheses (ou si
  elle est elle-meme entre parentheses : DivForce) ; ces barres sont
  marquees par #127 avant le remplacement des variables }
Function MarkDiv(Const s : TVal) : TVal;
Var r : TStr; i, j, d : Integer; q : Char; dv : Boolean;
Begin
  r := s; q := #0; d := 0;
  For i := 1 To Length(r) Do
  Begin
    If q <> #0 Then
    Begin
      If r[i] = q Then q := #0;
    End
    Else If (r[i] = '"') Or (r[i] = '''') Then q := r[i]
    Else If (r[i] = '#') And (i < Length(r)) And (r[i + 1] = '{') Then Inc(d)
    Else If (r[i] = '}') And (d > 0) Then Dec(d)
    Else If (r[i] = '/') And (d = 0) Then
    Begin
      dv := False;
      j := i - 1;
      While (j >= 1) And (r[j] = ' ') Do Dec(j);
      If (j >= 1) And (r[j] = ')') Then dv := True
      Else If (j >= 1) And IsIdC(r[j]) Then
      Begin
        While (j >= 1) And IsIdC(r[j]) Do Dec(j);
        If (j >= 1) And (r[j] = '$') Then dv := True;
      End;
      j := i + 1;
      While (j <= Length(r)) And (r[j] = ' ') Do Inc(j);
      If (j <= Length(r)) And ((r[j] = '$') Or (r[j] = '(')) Then dv := True
      Else If (j <= Length(r)) And IsAlpha(r[j]) Then
      Begin
        While (j <= Length(r)) And IsIdC(r[j]) Do Inc(j);
        If (j <= Length(r)) And (r[j] = '(') Then dv := True;
      End;
      If dv Then r[i] := #127;
    End;
  End;
  MarkDiv := r;
End;

Function EvalExpr(Const s : TVal) : TVal;
Var r : TStr; i : Integer;
Begin
  r := EvalExpr0(MarkDiv(s));
  For i := 1 To Length(r) Do
    If r[i] = #127 Then r[i] := '/';
  EvalExpr := r;
End;

{ ============================================================
  SELECTEURS
  ============================================================ }

{ Espaces normalises autour de > + ~ et apres les virgules }
Function NormSel(Const s : TStr) : TStr;
Var r : TStr; i, d : Integer; c : Char; q : Char;
Begin
  r := ''; d := 0; q := #0;
  For i := 1 To Length(s) Do
  Begin
    c := s[i];
    If q <> #0 Then
    Begin
      If c = q Then q := #0;
      r := r + c;
    End
    Else If (c = '"') Or (c = '''') Then Begin q := c; r := r + c; End
    Else If (c = '(') Or (c = '[') Then Begin Inc(d); r := r + c; End
    Else If (c = ')') Or (c = ']') Then Begin Dec(d); r := r + c; End
    Else If (d = 0) And ((c = '>') Or (c = '+') Or (c = '~')) Then
    Begin
      r := TrimR(r);
      If r <> '' Then r := r + ' ';
      r := r + c + ' ';
    End
    Else If (d = 0) And (c = ',') Then
    Begin
      r := TrimR(r) + ', ';
    End
    Else If c <= ' ' Then
    Begin
      If (r <> '') And (r[Length(r)] <> ' ') Then r := r + ' ';
    End
    Else r := r + c;
  End;
  NormSel := TrimS(r);
End;

Procedure SplitSel(Const s : TStr; Var P : TSelArr; Var n : Integer);
Var i, d, st : Integer; q, c : Char; w : TStr;
Begin
  n := 0; d := 0; q := #0; st := 1;
  For i := 1 To Length(s) + 1 Do
  Begin
    If i <= Length(s) Then c := s[i] Else c := ',';
    If (i <= Length(s)) And (q <> #0) Then
    Begin
      If c = q Then q := #0;
    End
    Else If (i <= Length(s)) And ((c = '"') Or (c = '''')) Then q := c
    Else If (i <= Length(s)) And ((c = '(') Or (c = '[')) Then Inc(d)
    Else If (i <= Length(s)) And ((c = ')') Or (c = ']')) Then Dec(d)
    Else If (c = ',') And ((d = 0) Or (i > Length(s))) Then
    Begin
      w := TrimS(Copy(s, st, i - st));
      If (w <> '') And (n < MAX_SELP) Then Begin Inc(n); P[n] := w; End;
      st := i + 1;
    End;
  End;
End;

Function ExpandSels(Const parent, child : TStr) : TStr;
Var P, C : TSelArr; pc, cc, i, j : Integer; t, res : TStr;
Begin
  SplitSel(parent, P, pc);
  SplitSel(child, C, cc);
  res := '';
  For i := 1 To pc Do
    For j := 1 To cc Do
    Begin
      If Pos('&', C[j]) > 0 Then t := ReplaceAll(C[j], '&', P[i])
      Else t := P[i] + ' ' + C[j];
      If Length(res) + Length(t) + 2 > 255 Then
      Begin
        WarnMsg('s'#130'lecteur trop long (255 caract'#138'res au plus)');
        ExpandSels := res; Exit;
      End;
      If res <> '' Then res := res + ', ';
      res := res + t;
    End;
  If res = '' Then res := child;
  ExpandSels := res;
End;

{ Position de t dans p comme element de selecteur (pas .btn dans .btn2) }
Function TokPos(Const p, t : TStr) : Integer;
Var i : Integer; ok : Boolean;
Begin
  TokPos := 0;
  If t = '' Then Exit;
  For i := 1 To Length(p) - Length(t) + 1 Do
    If Copy(p, i, Length(t)) = t Then
    Begin
      ok := True;
      If (i + Length(t) <= Length(p)) And IsIdC(p[i + Length(t)]) Then ok := False;
      If ok And IsIdC(t[1]) And (i > 1) And (IsIdC(p[i - 1]) Or (p[i - 1] = '.') Or
         (p[i - 1] = '#') Or (p[i - 1] = '%')) Then ok := False;
      If ok Then Begin TokPos := i; Exit; End;
    End;
End;

{ ============================================================
  ECRITURE DU CSS
  ============================================================ }

{ %substitut (pas le % de 50% dans @keyframes) }
Function IsPlaceholder(Const p : TStr) : Boolean;
Var i : Integer;
Begin
  IsPlaceholder := False;
  For i := 1 To Length(p) - 1 Do
    If (p[i] = '%') And ((i = 1) Or Not IsDigit(p[i - 1])) And
       (IsAlpha(p[i + 1]) Or (p[i + 1] = '-') Or (p[i + 1] = '_')) Then
    Begin
      IsPlaceholder := True; Exit;
    End;
End;

Procedure OutS(Const s : TStr);
Begin
  If ToCon Then Write(s)
  Else If OutOpen Then Write(OutF, s);
End;

Procedure OutNL;
Begin
  If ToCon Then Writeln
  Else If OutOpen Then Writeln(OutF);
End;

Procedure OutL(Const s : TStr);
Begin
  OutS(s); OutNL;
End;

Function Ind(n : Integer) : TStr;
Var s : TStr; i : Integer;
Begin
  s := '';
  If Not Compress Then
    For i := 1 To n * 2 Do
      If Length(s) < 200 Then s := s + ' ';
  Ind := s;
End;

{ Ligne n (1..) du corps d'un element ; False apres la derniere }
Function BodyLine(it : PItem; Var p : LongInt; Var s : TStr) : Boolean;
Begin
  s := '';
  If p >= it^.blen Then
  Begin
    BodyLine := False; Exit;
  End;
  While (p < it^.blen) And (it^.body[p] <> #10) Do
  Begin
    If Length(s) < 255 Then s := s + it^.body[p];
    Inc(p);
  End;
  Inc(p);
  BodyLine := True;
End;

{ Version compacte d'une declaration ou d'un selecteur }
Function Compact(Const s : TStr; decl : Boolean) : TStr;
Var r : TStr; i : Integer; q : Char; first : Boolean;
Begin
  r := ''; q := #0; first := decl;
  i := 1;
  While i <= Length(s) Do
  Begin
    If q <> #0 Then
    Begin
      If s[i] = q Then q := #0;
      r := r + s[i];
    End
    Else If (s[i] = '"') Or (s[i] = '''') Then
    Begin
      q := s[i]; r := r + s[i];
    End
    Else If first And (s[i] = ':') Then
    Begin
      r := r + ':'; first := False;
      While (i < Length(s)) And (s[i + 1] = ' ') Do Inc(i);
    End
    Else If (s[i] = ',') Or ((Not decl) And ((s[i] = '>') Or (s[i] = '+') Or (s[i] = '~'))) Then
    Begin
      r := TrimR(r) + s[i];
      While (i < Length(s)) And (s[i + 1] = ' ') Do Inc(i);
    End
    Else r := r + s[i];
    Inc(i);
  End;
  Compact := r;
End;

{ L'element i (IK_OPEN) contient-il quelque chose a ecrire ? }
Function HasContent(i : Integer) : Boolean;
Var j, d : Integer;
Begin
  HasContent := False; d := 0;
  For j := i + 1 To ICnt Do
  Begin
    Case Items[j]^.kind Of
      IK_OPEN  : Inc(d);
      IK_CLOSE : Begin If d = 0 Then Exit; Dec(d); End;
      IK_RULE, IK_DECLS : If Items[j]^.blen > 0 Then Begin HasContent := True; Exit; End;
      IK_STMT, IK_COMMENT : Begin HasContent := True; Exit; End;
    End;
  End;
End;

Function MatchClose(i : Integer) : Integer;
Var j, d : Integer;
Begin
  d := 0;
  For j := i + 1 To ICnt Do
  Begin
    If Items[j]^.kind = IK_OPEN Then Inc(d)
    Else If Items[j]^.kind = IK_CLOSE Then
    Begin
      If d = 0 Then Begin MatchClose := j; Exit; End;
      Dec(d);
    End;
  End;
  MatchClose := ICnt;
End;

{ Ligne vide entre les instructions de premier niveau, comme Sass : apres
  un groupe qui commence par une regle (la regle et ses regles imbriquees
  forment un groupe), pas apres un commentaire ni une regle @ }
Procedure Separate(it : PItem);
Begin
  If Compress Or (it^.depth > 0) Then Exit;
  If it^.grp = LastGrp Then Exit;
  If Not FirstOut And LastRule Then OutNL;
  FirstOut := False;
  LastGrp := it^.grp;
  LastRule := it^.kind = IK_RULE;
End;

Procedure EmitRule(it : PItem);
Var P, S : TSelArr; pn, sn, i, e, k, m, kp : Integer; np : TStr; dup : Boolean;
    bp : LongInt; ln : TStr; first : Boolean;
Begin
  If it^.blen = 0 Then Exit;
  SplitSel(it^.sel, P, pn);
  { @extend : ajoute les selecteurs qui etendent ceux de la regle }
  i := 1;
  While i <= pn Do
  Begin
    For e := 1 To GECnt Do
    Begin
      kp := TokPos(P[i], GExt[e].target);
      If kp > 0 Then
      Begin
        SplitSel(GExt[e].source, S, sn);
        For k := 1 To sn Do
        Begin
          If P[i] = GExt[e].target Then np := S[k]
          Else np := Copy(P[i], 1, kp - 1) + S[k] + Copy(P[i], kp + Length(GExt[e].target), 255);
          dup := False;
          For m := 1 To pn Do If P[m] = np Then dup := True;
          If Not dup And (pn < MAX_SELP) Then Begin Inc(pn); P[pn] := np; End;
        End;
      End;
    End;
    Inc(i);
  End;
  { les %substituts ne sont pas ecrits }
  k := 0;
  For i := 1 To pn Do
    If Not IsPlaceholder(P[i]) Then Begin Inc(k); P[k] := P[i]; End;
  pn := k;
  If pn = 0 Then Exit;
  Separate(it);
  OutS(Ind(it^.depth));
  For i := 1 To pn Do
  Begin
    If i > 1 Then
    Begin
      If Compress Then OutS(',') Else OutS(', ');
    End;
    If Compress Then OutS(Compact(P[i], False)) Else OutS(P[i]);
  End;
  If Compress Then OutS('{') Else OutL(' {');
  bp := 0; first := True;
  While BodyLine(it, bp, ln) Do
  Begin
    If (ln <> '') And (ln[1] = #1) Then
    Begin
      If Compress Then OutS(Copy(ln, 2, 255)) Else OutL(Ind(it^.depth + 1) + Copy(ln, 2, 255));
    End
    Else If Compress Then
    Begin
      If Not first Then OutS(';');
      OutS(Compact(ln, True));
      first := False;
    End
    Else OutL(Ind(it^.depth + 1) + ln + ';');
  End;
  If Compress Then OutS('}') Else OutL(Ind(it^.depth) + '}');
End;

Procedure EmitAll;
Var i : Integer; it : PItem; p : LongInt; ln : TStr; first : Boolean;
Begin
  i := 1;
  While i <= ICnt Do
  Begin
    it := Items[i];
    Case it^.kind Of
      IK_RULE : EmitRule(it);
      IK_DECLS :
        If it^.blen > 0 Then
        Begin
          p := 0; first := True;
          While BodyLine(it, p, ln) Do
          Begin
            If (ln <> '') And (ln[1] = #1) Then
            Begin
              If Compress Then OutS(Copy(ln, 2, 255)) Else OutL(Ind(it^.depth) + Copy(ln, 2, 255));
            End
            Else If Compress Then
            Begin
              If Not first Then OutS(';');
              OutS(Compact(ln, True)); first := False;
            End
            Else OutL(Ind(it^.depth) + ln + ';');
          End;
        End;
      IK_OPEN :
        If Not HasContent(i) Then i := MatchClose(i)
        Else
        Begin
          Separate(it);
          If Compress Then OutS(Compact(it^.sel, False) + '{')
          Else OutL(Ind(it^.depth) + it^.sel + ' {');
        End;
      IK_CLOSE :
        If Compress Then OutS('}') Else OutL(Ind(it^.depth) + '}');
      IK_STMT :
        Begin
          Separate(it);
          If Compress Then OutS(it^.sel) Else OutL(Ind(it^.depth) + it^.sel);
        End;
      IK_COMMENT :
        Begin
          Separate(it);
          p := 0; first := True;
          While BodyLine(it, p, ln) Do
          Begin
            If Compress Then OutS(ln)
            Else If first Then OutL(Ind(it^.depth) + ln)
            Else OutL(ln);
            first := False;
          End;
        End;
    End;
    Inc(i);
  End;
  If Compress And (ICnt > 0) Then OutNL;
End;

{ ============================================================
  ANALYSE DES BLOCS
  ============================================================ }

{ Commentaires /* */ gardes : dans la regle courante ou comme element }
Procedure SkipWSKeep(Var blk : TBlk);
Var keep : Boolean; ln : TStr; idx : Integer;
Begin
  Repeat
    While Not AtEnd And (CurC <= ' ') Do Adv;
    If AtEnd Then Exit;
    If (CurC = '/') And (PeekC(1) = '/') Then SkipLineComment
    Else If (CurC = '/') And (PeekC(1) = '*') Then
    Begin
      keep := ((Not Compress) Or (PeekC(2) = '!')) And (FuncDepth = 0) And (blk.idx >= 0);
      If Not keep Then SkipBlockComment
      Else
      Begin
        If blk.idx > 0 Then idx := blk.idx
        Else idx := NewItem(IK_COMMENT, blk.depth, '');
        If blk.idx > 0 Then ln := #1 Else ln := '';
        Adv; Adv;
        ln := ln + '/*';
        While Not AtEnd Do
        Begin
          If (CurC = '*') And (PeekC(1) = '/') Then
          Begin
            Adv; Adv; Break;
          End;
          If CurC = #10 Then
          Begin
            ItemAddLine(idx, ln);
            If blk.idx > 0 Then ln := #1 Else ln := '';
          End
          Else If Length(ln) < 250 Then ln := ln + CurC;
          Adv;
        End;
        ItemAddLine(idx, ln + '*/');
      End;
    End
    Else Exit;
  Until False;
End;

Procedure AddDecl(Var blk : TBlk; Const txt : TStr);
Begin
  If blk.idx < 0 Then Exit;   { corps de fonction }
  If blk.idx = 0 Then
  Begin
    If GSDep > 0 Then blk.idx := NewItem(IK_RULE, blk.depth, GFull[GSDep])
    Else If blk.atrule Then blk.idx := NewItem(IK_DECLS, blk.depth, '')
    Else
    Begin
      WarnMsg('d'#130'claration hors d''une r'#138'gle : ' + txt);
      Exit;
    End;
  End;
  ItemAddLine(blk.idx, txt);
End;

{ Ouvre une regle imbriquee de selecteur sel }
Procedure OpenRule(Var blk : TBlk; Const sel0 : TStr);
Var sel, fsel : TStr; child : TBlk;
Begin
  sel := NormSel(ExpandInterp(sel0));
  If GSDep >= MAX_NEST Then
  Begin
    ErrMsg('r'#138'gles trop imbriqu'#130'es'); SkipBody; Exit;
  End;
  If GSDep > 0 Then fsel := ExpandSels(GFull[GSDep], sel)
  Else fsel := NormSel(ReplaceAll(sel, '&', ''));
  If blk.idx < 0 Then child.idx := -1
  Else child.idx := NewItem(IK_RULE, blk.depth, fsel);
  Inc(GSDep);
  GFull[GSDep] := fsel;
  child.depth := blk.depth;
  child.atrule := False;
  PushScope(False);
  ProcessBlock(child);
  PopScope;
  Dec(GSDep);
End;

Procedure ParseMixinDef(is_func : Boolean);
Var name : TName; pn : TName; pd : TVal; mi : Integer; m : TMixin;
    cap : LongInt;
Begin
  SkipW;
  name := NormName(ReadIdent);
  If name = '' Then
  Begin
    ErrMsg('@mixin ou @function sans nom'); Exit;
  End;
  FillChar(m, SizeOf(m), 0);
  m.name := name; m.is_func := is_func;
  SkipW;
  If CurC = '(' Then
  Begin
    Adv;
    While Not AtEnd And (CurC <> ')') Do
    Begin
      SkipW;
      If CurC = '$' Then
      Begin
        Adv; pn := NormName(ReadIdent); pd := '';
        While CurC = '.' Do Adv;   { $args... }
        SkipW;
        If CurC = ':' Then
        Begin
          Adv;
          pd := TrimS(ReadRaw(',)'));
        End;
        If m.param_count < MAX_PARAMS Then
        Begin
          Inc(m.param_count);
          m.params[m.param_count] := pn;
          m.defaults[m.param_count] := pd;
        End;
      End
      Else If CurC <> ')' Then ReadRaw(',)');
      SkipW;
      If CurC = ',' Then Adv;
    End;
    If CurC = ')' Then Adv;
  End;
  SkipW;
  If CurC <> '{' Then
  Begin
    ErrMsg('@mixin ' + name + ' : accolade ouvrante attendue'); Exit;
  End;
  Adv;
  m.line0 := IStk[ITop].lineno;
  If is_func Then m.fname := '@function ' + name Else m.fname := '@mixin ' + name;
  CaptureBody(m.body, m.blen, cap);
  mi := FindMixin(name, is_func);
  If mi = 0 Then
  Begin
    If GMCnt >= MAX_MIXINS Then
    Begin
      ErrMsg('trop de mixins et de fonctions'); Exit;
    End;
    Inc(GMCnt);
    mi := GMCnt;
  End;
  GMix[mi] := m;
End;

{ Fichier d'un @import : tel quel, .scss, _partiel.scss, dans le
  repertoire du fichier courant, le repertoire courant et les chemins /I }
Function ResolveImport(Const f0 : TStr) : TStr;
Var dirs : Array[0..MAX_INC_PATHS + 1] Of TStr; nd, i, k, j, u, m : Integer;
    f, base, dr, cand : TStr; hasExt : Boolean;
Begin
  ResolveImport := '';
  f := f0;
  {$IFDEF OS2PC}
  For i := 1 To Length(f) Do If f[i] = '/' Then f[i] := '\';
  {$ENDIF}
  nd := 0;
  { repertoire du fichier courant }
  dr := '';
  For i := ITop DownTo 0 Do
    If (IStk[i].fname <> '') And (IStk[i].fname[1] <> '@') Then
    Begin
      j := Length(IStk[i].fname);
      While (j > 0) And (IStk[i].fname[j] <> '/') And (IStk[i].fname[j] <> '\') And (IStk[i].fname[j] <> ':') Do Dec(j);
      dr := Copy(IStk[i].fname, 1, j);
      Break;
    End;
  dirs[nd] := dr; Inc(nd);
  If dr <> '' Then Begin dirs[nd] := ''; Inc(nd); End;
  For i := 1 To IncPCnt Do
  Begin
    dr := IncPaths[i];
    If (dr <> '') And (dr[Length(dr)] <> '/') And (dr[Length(dr)] <> '\') Then
    Begin
      {$IFDEF OS2PC} dr := dr + '\'; {$ELSE} dr := dr + '/'; {$ENDIF}
    End;
    dirs[nd] := dr; Inc(nd);
  End;
  { nom du partiel : _ devant le dernier element }
  j := Length(f);
  While (j > 0) And (f[j] <> '/') And (f[j] <> '\') Do Dec(j);
  base := Copy(f, 1, j) + '_' + Copy(f, j + 1, 255);
  hasExt := Pos('.', Copy(f, j + 1, 255)) > 0;
  For i := 0 To nd - 1 Do
    For k := 1 To 6 Do
      For u := 0 To 1 Do
      Begin
        Case k Of
          1 : cand := f;
          2 : cand := f + '.scss';
          3 : cand := f + '.scs';
          4 : cand := base + '.scss';
          5 : cand := base + '.scs';
          Else cand := base;
        End;
        If ((k = 1) Or (k = 6)) And Not hasExt Then Continue;
        If u = 1 Then
        Begin
          { noms 8.3 en majuscules du CD-ROM (systemes sensibles a la casse) }
          m := Length(cand);
          While (m > 0) And (cand[m] <> '/') And (cand[m] <> '\') Do Dec(m);
          cand := Copy(cand, 1, m) + UpStr(Copy(cand, m + 1, 255));
        End;
        cand := dirs[i] + cand;
        If FileOk(cand) Then
        Begin
          ResolveImport := cand; Exit;
        End;
      End;
End;

Procedure DoImport(Var blk : TBlk; Const raw : TStr; isUse : Boolean);
Var lst : TList; n, i : Integer; f, found : TStr;
Begin
  If isUse Then
  Begin
    { @use "fichier" as x with (...) : seulement le nom }
    SplitTop(raw, ' ', lst, n);
    If n = 0 Then Exit;
    f := Unq(lst[1]);
    If StartW(f, 'sass:') Then Exit;
    n := 1; lst[1] := '"' + f + '"';
  End
  Else SplitTop(raw, ',', lst, n);
  { les fichiers sont empiles a l'envers : le premier est lu en premier }
  For i := n DownTo 1 Do
  Begin
    f := Unq(TrimS(lst[i]));
    If EndW(LoStr(f), '.css') Or StartW(LoStr(f), 'http:') Or StartW(LoStr(f), 'https:') Or
       StartW(LoStr(f), 'url(') Or StartW(f, '//') Or (FindTop(TrimS(lst[i]), ' ', 1) > 0) Then
    Begin
      If blk.idx >= 0 Then NewItem(IK_STMT, blk.depth, '@import ' + TrimS(lst[i]) + ';');
      Continue;
    End;
    found := ResolveImport(f);
    If found = '' Then ErrMsg('@import : fichier introuvable : ' + f)
    Else If Not PushInputFile(found) Then ErrMsg('@import : lecture impossible : ' + found);
  End;
End;

Procedure DoIf(Var blk : TBlk);
Var cond, raw : TVal; done : Boolean; ps : TPos; nm : TStr;
Begin
  cond := EvalExpr(ReadRaw('{'));
  If CurC <> '{' Then Begin ErrMsg('@if : accolade ouvrante attendue'); Exit; End;
  Adv;
  done := IsTrue(cond);
  If done Then
  Begin
    PushScope(True); ProcessBlock(blk); PopScope;
  End
  Else SkipBody;
  While Not FuncRet Do
  Begin
    SkipW;
    SavePos(ps);
    If CurC <> '@' Then Break;
    Adv;
    nm := LoStr(ReadIdent);
    If nm <> 'else' Then
    Begin
      RestPos(ps); Break;
    End;
    raw := ReadRaw('{');
    If CurC <> '{' Then Begin ErrMsg('@else : accolade ouvrante attendue'); Exit; End;
    Adv;
    If (LoStr(Copy(raw, 1, 2)) = 'if') And ((Length(raw) = 2) Or (raw[3] = ' ') Or (raw[3] = '(')) Then
    Begin
      If done Then SkipBody
      Else
      Begin
        cond := EvalExpr(Copy(raw, 3, 255));
        If IsTrue(cond) Then
        Begin
          done := True;
          PushScope(True); ProcessBlock(blk); PopScope;
        End
        Else SkipBody;
      End;
    End
    Else
    Begin
      If done Then SkipBody
      Else
      Begin
        done := True;
        PushScope(True); ProcessBlock(blk); PopScope;
      End;
      Break;
    End;
  End;
End;

Procedure DoFor(Var blk : TBlk);
Var raw, lr, a, b : TVal; iv : TName; p1, p2, ctx, cnt : Integer; thru, ok : Boolean;
    fv, tv, v, st : Double; ps : TPos;
Begin
  raw := ReadRaw('{');
  If CurC <> '{' Then Begin ErrMsg('@for : accolade ouvrante attendue'); Exit; End;
  Adv;
  lr := LoStr(raw);
  p1 := Pos(' from ', lr);
  p2 := Pos(' through ', lr); thru := p2 > 0;
  If Not thru Then p2 := Pos(' to ', lr);
  If (Copy(raw, 1, 1) <> '$') Or (p1 = 0) Or (p2 < p1) Then
  Begin
    ErrMsg('@for $var from a through b (ou to b) attendu'); SkipBody; Exit;
  End;
  iv := TrimS(Copy(raw, 2, p1 - 2));
  a := Copy(raw, p1 + 6, p2 - p1 - 6);
  If thru Then b := Copy(raw, p2 + 9, 255) Else b := Copy(raw, p2 + 4, 255);
  fv := IntPart(StrFlt(EvalExpr(a), ok));
  If Not ok Then ErrMsg('@for : d'#130'but non num'#130'rique : ' + a);
  tv := IntPart(StrFlt(EvalExpr(b), ok));
  If Not ok Then ErrMsg('@for : fin non num'#130'rique : ' + b);
  If tv >= fv Then st := 1 Else st := -1;
  If Not thru Then tv := tv - st;
  SavePos(ps); ctx := ITop;
  v := fv; cnt := 0;
  While ((st > 0) And (v <= tv)) Or ((st < 0) And (v >= tv)) Do
  Begin
    If ITop <> ctx Then Break;
    RestPos(ps);
    PushScope(True);
    SetLocal(iv, FltStr(v, 0));
    ProcessBlock(blk);
    PopScope;
    If FuncRet Or (ErrCnt > 100) Then Exit;
    v := v + st;
    Inc(cnt);
    If cnt > MAX_LOOP Then Begin ErrMsg('@for : trop de tours'); Break; End;
  End;
  If ITop = ctx Then
  Begin
    RestPos(ps); SkipBody;
  End;
End;

Procedure DoWhile(Var blk : TBlk);
Var cond : TVal; ctx, cnt : Integer; ps : TPos;
Begin
  cond := ReadRaw('{');
  If CurC <> '{' Then Begin ErrMsg('@while : accolade ouvrante attendue'); Exit; End;
  Adv;
  SavePos(ps); ctx := ITop; cnt := 0;
  While IsTrue(EvalExpr(cond)) Do
  Begin
    If ITop <> ctx Then Break;
    RestPos(ps);
    PushScope(True);
    ProcessBlock(blk);
    PopScope;
    If FuncRet Or (ErrCnt > 100) Then Exit;
    Inc(cnt);
    If cnt > MAX_LOOP Then Begin ErrMsg('@while : boucle sans fin ?'); Break; End;
  End;
  If ITop = ctx Then
  Begin
    RestPos(ps); SkipBody;
  End;
End;

Procedure DoEach(Var blk : TBlk);
Var raw, lr, lv : TVal; vars, items, parts : TList; nv, ni, np, p, i, k, ctx : Integer;
    ps : TPos;
Begin
  raw := ReadRaw('{');
  If CurC <> '{' Then Begin ErrMsg('@each : accolade ouvrante attendue'); Exit; End;
  Adv;
  lr := LoStr(raw);
  p := Pos(' in ', lr);
  If (p = 0) Or (Copy(raw, 1, 1) <> '$') Then
  Begin
    ErrMsg('@each $var in liste attendu'); SkipBody; Exit;
  End;
  SplitTop(Copy(raw, 1, p - 1), ',', vars, nv);
  For i := 1 To nv Do
    If (vars[i] <> '') And (vars[i][1] = '$') Then vars[i] := Copy(vars[i], 2, 255);
  lv := EvalExpr(Copy(raw, p + 4, 255));
  SplitList(lv, items, ni);
  SavePos(ps); ctx := ITop;
  For i := 1 To ni Do
  Begin
    If ITop <> ctx Then Break;
    RestPos(ps);
    PushScope(True);
    If nv <= 1 Then SetLocal(vars[1], items[i])
    Else
    Begin
      k := FindTop(items[i], ':', 1);
      If k > 0 Then
      Begin
        np := 2;
        parts[1] := TrimS(Copy(items[i], 1, k - 1));
        parts[2] := TrimS(Copy(items[i], k + 1, 255));
      End
      Else SplitList(items[i], parts, np);
      For k := 1 To nv Do
        If k <= np Then SetLocal(vars[k], parts[k]) Else SetLocal(vars[k], 'null');
    End;
    ProcessBlock(blk);
    PopScope;
    If FuncRet Or (ErrCnt > 100) Then Exit;
  End;
  If ITop = ctx Then
  Begin
    RestPos(ps); SkipBody;
  End;
End;

Procedure DoInclude(Var blk : TBlk);
Var name : TName; argc, nn, i, j, mi, savedTop, p : Integer;
    pv : TArgs; nmN : Array[0..MAX_PARAMS-1] Of TName; nmV : TArgs;
    a : TVal; hasC, ok, got : Boolean; cbuf : PChar; clen, ccap : LongInt;
    cline : Integer;
Begin
  name := ReadIdent;
  While CurC = '.' Do
  Begin
    Adv; name := ReadIdent;    { espace de noms }
  End;
  name := NormName(name);
  SkipW;
  argc := 0; nn := 0;
  If CurC = '(' Then
  Begin
    Adv;
    While Not AtEnd And (CurC <> ')') Do
    Begin
      SkipW;
      a := TrimS(ReadRaw(',)'));
      If EndW(a, '...') Then a := TrimS(Copy(a, 1, Length(a) - 3));
      p := 0;
      If (a <> '') And (a[1] = '$') Then
      Begin
        p := 2;
        While (p <= Length(a)) And IsIdC(a[p]) Do Inc(p);
        While (p <= Length(a)) And (a[p] = ' ') Do Inc(p);
        If (p > Length(a)) Or (a[p] <> ':') Then p := 0;
      End;
      If p > 0 Then
      Begin
        If nn < MAX_PARAMS Then
        Begin
          j := 2;
          While (j <= Length(a)) And IsIdC(a[j]) Do Inc(j);
          nmN[nn] := NormName(Copy(a, 2, j - 2));
          nmV[nn] := EvalExpr(Copy(a, p + 1, 255));
          Inc(nn);
        End;
      End
      Else If (a <> '') And (argc < MAX_PARAMS) Then
      Begin
        pv[argc] := EvalExpr(a);
        Inc(argc);
      End;
      SkipW;
      If CurC = ',' Then Adv
      Else If (CurC <> ')') And Not AtEnd Then Adv;
    End;
    If CurC = ')' Then Adv;
  End;
  SkipW;
  hasC := False; cbuf := Nil; clen := 0; ccap := 0; cline := 0;
  If CurC = '{' Then
  Begin
    Adv;
    cline := IStk[ITop].lineno;
    CaptureBody(cbuf, clen, ccap);
    hasC := True;
  End
  Else If CurC = ';' Then Adv;

  mi := FindMixin(name, False);
  If mi = 0 Then
  Begin
    ErrMsg('mixin non d'#130'fini : ' + name);
    If hasC Then FreeMem(cbuf, ccap);
    Exit;
  End;
  If CallDepth >= MAX_CALL Then
  Begin
    ErrMsg('@include trop imbriqu'#130's (r'#130'cursion sans fin ?)');
    If hasC Then FreeMem(cbuf, ccap);
    Exit;
  End;
  PushScope(False);
  For i := 1 To GMix[mi].param_count Do
  Begin
    got := False;
    For j := 0 To nn - 1 Do
      If nmN[j] = GMix[mi].params[i] Then
      Begin
        SetLocal(GMix[mi].params[i], nmV[j]); got := True;
      End;
    If Not got Then
    Begin
      If i - 1 < argc Then SetLocal(GMix[mi].params[i], pv[i - 1])
      Else If GMix[mi].defaults[i] <> '' Then SetLocal(GMix[mi].params[i], EvalExpr(GMix[mi].defaults[i]))
      Else SetLocal(GMix[mi].params[i], '');
    End;
  End;
  If hasC Then
  Begin
    If CTop < MAX_CONTENT Then
    Begin
      Inc(CTop);
      CStk[CTop].buf := cbuf;
      CStk[CTop].blen := clen;
      CStk[CTop].line0 := cline;
      CStk[CTop].fname := IStk[ITop].fname;
    End
    Else
    Begin
      ErrMsg('@content trop imbriqu'#130's');
      FreeMem(cbuf, ccap); hasC := False;
    End;
  End;
  savedTop := ITop;
  ok := PushInputBuf(GMix[mi].body, GMix[mi].blen, 0, GMix[mi].fname, False, GMix[mi].line0);
  If ok Then
  Begin
    Inc(CallDepth);
    ProcessBlock(blk);
    Dec(CallDepth);
  End;
  While ITop > savedTop Do PopInput;
  If hasC Then
  Begin
    Dec(CTop);
    FreeMem(cbuf, ccap);
  End;
  PopScope;
End;

Procedure DoContent(Var blk : TBlk);
Var c : TContent; savedTop : Integer;
Begin
  If CurC = '(' Then ReadRaw(';}');
  SkipW;
  If CurC = ';' Then Adv;
  If CTop <= 0 Then Exit;
  c := CStk[CTop];
  Dec(CTop);
  savedTop := ITop;
  If PushInputBuf(c.buf, c.blen, 0, c.fname, False, c.line0) Then
  Begin
    Inc(CallDepth);
    ProcessBlock(blk);
    Dec(CallDepth);
  End;
  While ITop > savedTop Do PopInput;
  Inc(CTop);
  CStk[CTop] := c;
End;

{ Regle @ du CSS recopiee (@media, @supports, @keyframes, @font-face...) }
Procedure DoCssAt(Var blk : TBlk; Const name : TStr);
Var raw, prel : TVal; child : TBlk; saveDep : Integer; flat : Boolean;
Begin
  raw := ReadRaw('{;}');
  prel := TrimS(ExpandInterp(SubstVars(raw)));
  If prel <> '' Then prel := '@' + name + ' ' + prel Else prel := '@' + name;
  If CurC = '{' Then
  Begin
    Adv;
    If blk.idx >= 0 Then NewItem(IK_OPEN, blk.depth, prel);
    If blk.idx < 0 Then child.idx := -1 Else child.idx := 0;
    child.depth := blk.depth + 1;
    child.atrule := True;
    flat := (Pos('keyframes', name) > 0) Or (name = 'font-face') Or (name = 'page') Or
            (name = 'counter-style') Or (name = 'font-feature-values');
    saveDep := GSDep;
    If flat Then GSDep := 0;
    PushScope(False);
    ProcessBlock(child);
    PopScope;
    GSDep := saveDep;
    If blk.idx >= 0 Then NewItem(IK_CLOSE, blk.depth, '}');
  End
  Else
  Begin
    If CurC = ';' Then Adv;
    If blk.idx >= 0 Then NewItem(IK_STMT, blk.depth, prel + ';');
  End;
End;

Procedure DoAtRule(Var blk : TBlk);
Var name : TStr; v, raw : TVal; lst : TList; n, i, saveDep : Integer; child : TBlk;
Begin
  name := LoStr(ReadIdent);
  SkipW;
  If (name = 'mixin') Or (name = 'function') Then ParseMixinDef(name = 'function')
  Else If name = 'if' Then DoIf(blk)
  Else If name = 'else' Then
  Begin
    ErrMsg('@else sans @if');
    ReadRaw('{'); If CurC = '{' Then Begin Adv; SkipBody; End;
  End
  Else If name = 'for' Then DoFor(blk)
  Else If name = 'while' Then DoWhile(blk)
  Else If name = 'each' Then DoEach(blk)
  Else If name = 'include' Then DoInclude(blk)
  Else If name = 'content' Then DoContent(blk)
  Else If name = 'extend' Then
  Begin
    raw := ExpandInterp(ReadRaw(';}'));
    If CurC = ';' Then Adv;
    raw := TrimS(ReplaceAll(raw, '!optional', ''));
    If GSDep = 0 Then WarnMsg('@extend hors d''une r'#138'gle')
    Else
    Begin
      SplitTop(raw, ',', lst, n);
      For i := 1 To n Do
        If GECnt < MAX_EXTENDS Then
        Begin
          Inc(GECnt);
          GExt[GECnt].source := GFull[GSDep];
          GExt[GECnt].target := NormSel(lst[i]);
        End;
    End;
  End
  Else If name = 'return' Then
  Begin
    v := EvalExpr(ReadRaw(';}'));
    If CurC = ';' Then Adv;
    If FuncDepth = 0 Then ErrMsg('@return hors d''une @function')
    Else
    Begin
      FuncRetVal := v;
      FuncRet := True;
    End;
  End
  Else If (name = 'import') Or (name = 'use') Or (name = 'forward') Then
  Begin
    raw := ReadRaw(';}');
    If CurC = ';' Then Adv;
    DoImport(blk, raw, name <> 'import');
  End
  Else If (name = 'debug') Or (name = 'warn') Or (name = 'error') Then
  Begin
    v := EvalExpr(ReadRaw(';}'));
    If CurC = ';' Then Adv;
    If name = 'debug' Then
    Begin
      MsgHead; Writeln('DEBUG: ', Unq(v));
    End
    Else If name = 'warn' Then WarnMsg(Unq(v))
    Else ErrMsg(Unq(v));
  End
  Else If name = 'at-root' Then
  Begin
    raw := ReadRaw('{;');
    If CurC = '{' Then
    Begin
      Adv;
      saveDep := GSDep;
      GSDep := 0;
      InAtRoot := True;
      If TrimS(raw) <> '' Then OpenRule(blk, raw)
      Else
      Begin
        child.idx := 0; If blk.idx < 0 Then child.idx := -1;
        child.depth := blk.depth; child.atrule := blk.atrule;
        ProcessBlock(child);
      End;
      InAtRoot := False;
      GSDep := saveDep;
    End
    Else If CurC = ';' Then Adv;
  End
  Else If name = 'charset' Then
  Begin
    raw := ReadRaw(';}');
    If CurC = ';' Then Adv;
    If (blk.idx >= 0) And Not Compress Then NewItem(IK_STMT, blk.depth, '@charset ' + raw + ';');
  End
  Else DoCssAt(blk, name);
End;

Procedure ProcessVariable;
Var nm : TName; val : TVal; is_global, is_default : Boolean; flag_nm : TStr;
Begin
  nm := ReadIdent;
  SkipW;
  If CurC <> ':' Then
  Begin
    ErrMsg('deux-points attendus apr'#138's $' + nm);
    ReadRaw(';}'); If CurC = ';' Then Adv;
    Exit;
  End;
  Adv; SkipW;
  val := TrimS(ReadRaw(';!}'));
  is_global := False; is_default := False;
  While CurC = '!' Do
  Begin
    Adv; SkipW;
    flag_nm := LoStr(ReadIdent);
    If flag_nm = 'default' Then is_default := True
    Else If flag_nm = 'global' Then is_global := True
    Else If flag_nm = 'important' Then val := val + ' !important';
    SkipW;
  End;
  If CurC = ';' Then Adv;
  If is_default And VarExists(nm) And (GetVar(nm) <> '') And (GetVar(nm) <> 'null') Then Exit;
  val := EvalExpr(val);
  SetVarDecl(nm, val, is_global);
End;

Procedure ProcessBlock(Var blk : TBlk);
Var prop, pname, val, lv : TVal; entryTop, p, lastTop, savePfx : Integer;
    lastPos : LongInt; imp : Boolean; pfx : TStr;
Begin
  entryTop := ITop;
  Repeat
    If FuncRet Then Exit;
    SkipWSKeep(blk);
    While AtEnd And (ITop > entryTop) Do
    Begin
      PopInput;
      SkipWSKeep(blk);
    End;
    If AtEnd Then
    Begin
      If (GSDep > 0) And (ITop >= 0) And Not IStk[ITop].isbody And Not MissWarned Then
      Begin
        WarnMsg('accolade fermante manquante en fin de fichier');
        MissWarned := True;
      End;
      Exit;
    End;
    If CurC = '}' Then
    Begin
      Adv; Exit;
    End;
    lastPos := IBPos; lastTop := ITop;

    If CurC = '@' Then
    Begin
      Adv;
      DoAtRule(blk);
    End
    Else If CurC = '$' Then
    Begin
      Adv;
      ProcessVariable;
    End
    Else
    Begin
      prop := ReadRaw('{;}');
      If CurC = '{' Then
      Begin
        Adv;
        p := FindTop(prop, ':', 1);
        If (prop <> '') And (prop[Length(prop)] = ':') And (FindTop(prop, ' ', 1) = 0) Then
        Begin
          { proprietes imbriquees : font: suivi d'un bloc }
          pfx := PropPfx;
          If PropPfx <> '' Then PropPfx := PropPfx + '-';
          PropPfx := PropPfx + ExpandInterp(Copy(prop, 1, Length(prop) - 1));
          ProcessBlock(blk);
          PropPfx := pfx;
        End
        Else OpenRule(blk, prop);
      End
      Else
      Begin
        p := FindTop(prop, ':', 1);
        If p = 0 Then
        Begin
          If prop <> '' Then WarnMsg('d'#130'claration incorrecte : ' + prop);
        End
        Else
        Begin
          pname := ExpandInterp(TrimS(Copy(prop, 1, p - 1)));
          val := TrimS(Copy(prop, p + 1, 255));
          imp := False;
          lv := LoStr(val);
          If EndW(lv, '!important') Then
          Begin
            imp := True;
            val := TrimS(Copy(val, 1, Length(val) - 10));
            If (val <> '') And (val[Length(val)] = '!') Then val := TrimS(Copy(val, 1, Length(val) - 1));
          End
          Else If EndW(lv, '! important') Then
          Begin
            imp := True;
            val := TrimS(Copy(val, 1, Length(val) - 11));
          End;
          If StartW(pname, '--') Then val := ExpandInterp(val)
          Else val := EvalExpr(val);
          If PropPfx <> '' Then pname := PropPfx + '-' + pname;
          If (val <> '') And (val <> 'null') Then
          Begin
            If imp Then val := val + ' !important';
            AddDecl(blk, pname + ': ' + val);
          End;
        End;
        If CurC = ';' Then Adv;
      End;
    End;
    { garde-fou : avancer d'au moins un caractere }
    If (ITop = lastTop) And (IBPos = lastPos) And Not AtEnd And Not FuncRet Then
    Begin
      WarnMsg('caract'#138're inattendu : ' + CurC);
      Adv;
    End;
  Until False;
End;

{ ============================================================
  LIGNE DE COMMANDE
  ============================================================ }

Procedure ShowLogo;
Begin
  Writeln('SASS ', VERSION, ' - compilateur SCSS vers CSS pour OS2-Zero (DEV-COOLS)');
End;

Procedure ShowHelp;
Begin
  ShowLogo;
  Writeln;
  Writeln('Syntaxe : SASS [options] entree.scss [sortie.css | -]');
  Writeln;
  Writeln('  /C, /COMPRESSED, --style compressed  CSS compact');
  Writeln('  /E, /EXPANDED, --style expanded      CSS lisible (par d'#130'faut)');
  Writeln('  /I:chemin, -I chemin                 r'#130'pertoire des @import');
  Writeln('  /STDOUT ou sortie -                  CSS '#133' l'''#130'cran');
  Writeln('  /NOLOGO, --no-logo                   sans banni'#138're');
  Writeln('  /Q                                   silencieux');
  Writeln('  /V, --version                        version');
  Writeln('  /?, --help                           cette aide');
  Writeln;
  Writeln('Sans sortie, le CSS prend le nom de l''entr'#130'e avec .css.');
  Writeln('SCSS : $variables, imbrication et &, @mixin/@include/@content,');
  Writeln('@function/@return, @extend et %substituts, #{interpolation},');
  Writeln('@if/@else, @for, @each (listes, tables), @while, @import,');
  Writeln('@media remont'#130's, op'#130'rations + - * / %, fonctions de couleur');
  Writeln('(lighten, darken, mix, rgba, hsl...), de nombres, de cha'#140'nes,');
  Writeln('de listes et de tables (map-get).');
  Writeln('Codes de sortie : 0 r'#130'ussite, 1 erreurs dans la feuille,');
  Writeln('2 ligne de commande incorrecte ou fichier introuvable.');
End;

Function ChgExt(Const fn, ext : TStr) : TStr;
Var i : Integer;
Begin
  i := Length(fn);
  While (i > 0) And (fn[i] <> '.') And (fn[i] <> '\') And (fn[i] <> '/') Do Dec(i);
  If (i > 0) And (fn[i] = '.') Then ChgExt := Copy(fn, 1, i - 1) + ext
  Else ChgExt := fn + ext;
End;

Procedure AddIncPath(Const p : TStr);
Begin
  If (p <> '') And (IncPCnt < MAX_INC_PATHS) Then
  Begin
    Inc(IncPCnt); IncPaths[IncPCnt] := p;
  End;
End;

Var
  src_f, dst_f, arg, ua : TStr;
  i : Integer;
  blk : TBlk;
  isOpt : Boolean;

BEGIN
  GVCnt := 0; GMCnt := 0; GECnt := 0;
  GSDep := 0; GSTop := 0; GFull[0] := '';
  GScope[0].vcnt := 0; GScope[0].flow := False;
  ErrCnt := 0; WarnCnt := 0;
  ITop := -1; IBuf := Nil; IBLen := 0; IBPos := 0;
  ICnt := 0; CTop := 0; CurGrp := 0; InAtRoot := False; MissWarned := False;
  PropPfx := ''; FuncRet := False; FuncRetVal := '';
  FuncDepth := 0; CallDepth := 0; DivForce := 0;
  Compress := False; NoLogo := False; Quiet := False; ToCon := False;
  IncPCnt := 0; OutOpen := False;
  src_f := ''; dst_f := '';
  Randomize;

  i := 1;
  While i <= ParamCount Do
  Begin
    arg := ParamStr(i);
    ua := UpStr(arg);
    isOpt := True;
    If (arg = '/?') Or (ua = '/H') Or (arg = '-h') Or (arg = '--help') Or (arg = '-?') Then
    Begin
      ShowHelp; Halt(0);
    End
    Else If (ua = '/V') Or (ua = '/VERSION') Or (arg = '--version') Then
    Begin
      ShowLogo; Halt(0);
    End
    Else If (ua = '/C') Or (ua = '/COMPRESSED') Or (ua = '/STYLE:COMPRESSED') Or
            (arg = '--style=compressed') Or (arg = '-s=compressed') Then Compress := True
    Else If (ua = '/E') Or (ua = '/EXPANDED') Or (ua = '/STYLE:EXPANDED') Or
            (arg = '--style=expanded') Then Compress := False
    Else If ((arg = '--style') Or (arg = '-s') Or (arg = '-t')) And (i < ParamCount) Then
    Begin
      Inc(i);
      ua := LoStr(ParamStr(i));
      If (ua = 'compressed') Or (ua = 'compact') Then Compress := True
      Else If (ua = 'expanded') Or (ua = 'nested') Then Compress := False
      Else
      Begin
        Writeln('SASS : style inconnu : ', ParamStr(i)); Halt(2);
      End;
    End
    Else If (ua = '/NOLOGO') Or (arg = '--no-logo') Then NoLogo := True
    Else If ua = '/Q' Then Begin Quiet := True; NoLogo := True; End
    Else If ua = '/STDOUT' Then ToCon := True
    Else If StartW(ua, '/I:') Then AddIncPath(Copy(arg, 4, 255))
    Else If StartW(arg, '--load-path=') Then AddIncPath(Copy(arg, 13, 255))
    Else If ((arg = '-I') Or (arg = '--load-path')) And (i < ParamCount) Then
    Begin
      Inc(i); AddIncPath(ParamStr(i));
    End
    Else If StartW(arg, '-I') And (Length(arg) > 2) Then AddIncPath(Copy(arg, 3, 255))
    Else isOpt := False;
    If Not isOpt Then
    Begin
      If (arg <> '-') And (Length(arg) > 1) And ((arg[1] = '-') Or
         ((arg[1] = '/') And (Length(arg) <= 12) And (Pos('/', Copy(arg, 2, 255)) = 0) And (Pos('.', arg) = 0))) Then
      Begin
        Writeln('SASS : option inconnue : ', arg, ' (SASS /? pour l''aide)');
        Halt(2);
      End;
      If src_f = '' Then src_f := arg
      Else If dst_f = '' Then dst_f := arg
      Else
      Begin
        Writeln('SASS : trop de fichiers : ', arg); Halt(2);
      End;
    End;
    Inc(i);
  End;

  If src_f = '' Then
  Begin
    ShowHelp; Halt(2);
  End;
  If dst_f = '-' Then ToCon := True;
  If ToCon Then NoLogo := True;
  If Not NoLogo Then ShowLogo;
  If dst_f = '' Then dst_f := ChgExt(src_f, '.css');

  If Not PushInputFile(src_f) Then
  Begin
    Writeln('SASS : impossible d''ouvrir ', src_f);
    Halt(2);
  End;

  { analyse : la racine est un bloc ; une accolade fermante isolee est
    signalee }
  blk.idx := 0; blk.depth := 0; blk.atrule := False;
  Repeat
    ProcessBlock(blk);
    If Not AtEnd Then WarnMsg('accolade fermante en trop');
  Until AtEnd Or (ITop < 0);
  While ITop >= 0 Do PopInput;

  If Not ToCon Then
  Begin
    FileMode := 2;
    Assign(OutF, dst_f);
    Rewrite(OutF);
    If IOResult <> 0 Then
    Begin
      Writeln('SASS : impossible de cr'#130'er ', dst_f);
      Halt(2);
    End;
    OutOpen := True;
  End;
  FirstOut := True; LastGrp := -1; LastRule := False;
  If Not Compress Then
  Begin
    OutL('/* G' + 'enere par SASS ' + VERSION + ' (OS2-Zero) - source : ' + src_f + ' */');
    FirstOut := False;
  End;
  EmitAll;
  If OutOpen Then
  Begin
    Close(OutF);
    OutOpen := False;
  End;

  If ErrCnt > 0 Then
  Begin
    Writeln(ErrCnt, ' erreur(s), ', WarnCnt, ' avertissement(s) : compilation '#130'chou'#130'e.');
    Halt(1);
  End;
  If Not Quiet And Not ToCon Then
  Begin
    If WarnCnt > 0 Then Writeln('OK - ', dst_f, ' (', WarnCnt, ' avertissement(s))')
    Else Writeln('OK - ', dst_f);
  End;
  Halt(0);
END.
