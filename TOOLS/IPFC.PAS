{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Free Pascal 3.2 (outil hote), Turbo Pascal 7)
  @description: IPFC - compile un source IPF (Information Presentation
                Facility d'OS/2) en document en ligne .INF (ou .HLP),
                lisible par VIEW d'OS2-Zero (APPS/VIEW.PAS) et par
                VIEW.EXE d'OS/2.
}

Program IPFC;

{ Syntaxe :
    IPFC [/Q] source.IPF [document.INF]

  Le document prend le nom du source avec l'extension .INF s'il n'est
  pas donne ; une extension .HLP produit un fichier d'aide (drapeau 10h
  de l'en-tete). /Q : sans le bilan. Code de sortie 1 en cas d'erreur
  (fichier introuvable, document trop grand), 0 sinon ; les fautes du
  source (balise inconnue, lien vers un sujet absent...) sont signalees
  avec leur numero de ligne, sans arreter la compilation.

  Sous-ensemble de l'IPF compile :
    :userdoc. :euserdoc. :title.texte (fin de ligne)
    :h1. a :h6. avec res=nnn id=nom hide, titre jusqu'a la fin de ligne
    :p. paragraphe, .br fin de ligne, .* commentaire
    :lines align=left|right|center. :elines. (lignes gardees)
    :xmp. :exmp., :cgraphic. :ecgraphic., :fig. :efig. (police fixe)
    :ul [compact]. :ol. :sl. :li. :eul. :eol. :esl. (listes imbriquees)
    :dl [tsize=n] [break=none|fit|all] [compact]. :dthd. :ddhd. :dt. :dd.
    :edl. ; :parml. :pt. :pd. :eparml. (comme :dl. break=all)
    :hp1. a :hp9. et :ehp1. a :ehp9. (styles et couleurs)
    :color fc=default|blue|red|pink|green|cyan|yellow|neutral.
    :link reftype=hd res=nnn|refid=nom. ... :elink. (reftype=fn : note)
    :i1 [id=nom]. et :i2 refid=nom. entrees de l'index (fin de ligne)
    :note [text='...']. ; :nt. :ent. ; :warning. :ewarning. ;
    :caution. :ecaution. (etiquette en gras, retrait suspendu)
    :lm margin=n. :rm margin=n.
    :table cols='n n ...'. :row. :c. :etable. (colonnes en police fixe)
    :artwork name='image.bmp' [align=left|center|right] [fit]. image :
      BMP de Windows ou d'OS/2 non compresse, 1, 4 ou 8 bits par point,
      chemin relatif au repertoire du source (voir Images plus bas)
    symboles &amp. &colon. &period. &semi. &comma. &lbrk. &rbrk. &lbrc.
    &rbrc. &vbar. &apos. &bsl. &gt. &lt. &dash. &slash. &asterisk.
    &caret. &tilde. &us. &percent. &dollar. &numsign. &atsign. &plus.
    &eq. &osq. &csq. &odq. &cdq. &bullet. &degree. &sect. &pound.
    &laquo. &raquo. &nbsp. &rbl. ...
  Les balises inconnues (:font., :fn., :hide., :isyn....)
  sont ignorees avec un avertissement ; un ':' ou un '&' qui ne commence
  pas une balise ou un symbole connu reste du texte.

  Convention des accents : le document est en page de codes 850 (celle
  d'OS2-Zero et des documents d'OS/2 en francais). Dans le source, les
  accents s'ecrivent comme dans l'IPF d'IBM par des symboles, ce qui
  garde le source en ASCII (regle du depot) :
    &ea. e aigu   &eg. e grave  &ec. e circ.  &ee. e trema
    &ag. a grave  &ac. a circ.  &ae. a trema  &aa. a aigu
    &ic. i circ.  &ie. i trema  &oc. o circ.  &oe. o trema
    &ug. u grave  &uc. u circ.  &ue. u trema  &cc. c cedille
    &Ea. &Eg. &Ec. &Ac. &Ag. &Cc. &Oc. &Ic. &Uc. (majuscules), &nt. n
    tilde, &ss. eszett ; la premiere lettre en majuscule donne la
    majuscule. Un source deja en page 850 (octets >= 128) ou en UTF-8
    (lettres latines U+00A0 a U+00FF, puce U+2022) est aussi accepte.

  Format produit (voir aussi APPS/VIEW.PAS) : en-tete de 155 octets
  ('HSP', version 2.0), table des ressources (res=), entrees de la table
  des matieres, tableau de leurs adresses, index (trie, chaque :i2. apres
  son :i1.), dictionnaire (mots tries, chaque mot = octet de longueur +
  caracteres), table NLS (pays 1, page de codes 850), cellules (texte
  code : octets < nombre de mots locaux = mots, FA paragraphe, FC
  inverse l'espacement, FD fin de ligne, FE espace, FF sequences de
  controle) chacune suivie de son dictionnaire local, et tableau des
  adresses des cellules. Un mot est une suite de caracteres sans espace ;
  un mot colle au suivant (suivi d'une balise sans espace) est entoure
  de FC. Une cellule a au plus 240 mots differents (le texte d'un sujet
  est coupe en plusieurs cellules, jamais au milieu d'un FC mot FC).
  Comme avec l'option /S de l'IPFC d'IBM, il n'y a pas de table de
  recherche (VIEW cherche dans le texte des sujets), ni de bloc etendu
  (polices, bases externes).
  Images (:artwork.) : dans le texte, la sequence FF 07 0E drapeaux
  (B : 1 a droite, 2 a gauche, 4 centree, 8 ajustee a la fenetre) et
  L adresse de l'image, comptee depuis le debut de la zone des images
  (champ 78 de l'en-tete, 0 s'il n'y en a pas). Chaque image y est
  rangee comme dans les documents d'IBM : en-tete de fichier bitmap
  d'OS/2 ('bM', L taille, W W point chaud, L debut des points), en-tete
  de 12 octets (L 12, W largeur, W hauteur, W plans 1, W bits par
  point), palette (3 octets B V R par couleur), L taille des points,
  W taille d'un bloc, puis les blocs (W longueur du bloc avec l'octet
  qui suit, B compression : 0 aucune, les points tels quels). Les
  rangees vont du bas vers le haut, chacune alignee sur 4 octets (comme
  dans un fichier BMP). Une meme image citee plusieurs fois n'est
  rangee qu'une fois. }

{$IFDEF FPC}
  {$MODE TP}
{$ENDIF}

Const
  MaxSrc = 8000000;       { source }
  MaxStream = 8000000;    { texte code de tous les sujets }
  MaxTopics = 6000;
  MaxWords = 65000;
  MaxWChars = 2000000;
  HashSize = 65536;
  MaxIdx = 12000;
  MaxFix = 30000;
  MaxOut = 24000000;
  MaxDepth = 12;
  SlotWords = 240;
  SlotBytes = 12000;
  MaxImgBytes = 12000000; { zone des images }
  MaxImages = 400;
  NlsTab : Array[0..81] Of Byte = (
    $0a, $00, $00, $00, $00, $01, $01, $00, $52, $03, $24, $00, $01, $00, $00, $00,
    $00, $00, $00, $00, $ff, $c0, $7f, $ff, $ff, $e0, $7f, $ff, $ff, $e0, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $24, $00, $02,
    $00, $7f, $ff, $ff, $ff, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff,
    $ff, $ff);
  { U+00A0 a U+00FF -> page de codes 850 }
  Latin850 : Array[0..95] Of Byte = (
    255, 173, 189, 156, 207, 190, 221, 245, 249, 184, 166, 174, 170, 240, 169, 238,
    248, 241, 253, 252, 239, 230, 244, 250, 247, 251, 167, 175, 172, 171, 243, 168,
    183, 181, 182, 199, 142, 143, 146, 128, 212, 144, 210, 211, 222, 214, 215, 216,
    209, 165, 227, 224, 226, 229, 153, 158, 157, 235, 233, 234, 154, 237, 232, 225,
    133, 160, 131, 198, 132, 134, 145, 135, 138, 130, 136, 137, 141, 161, 140, 139,
    208, 164, 149, 162, 147, 228, 148, 246, 155, 151, 163, 150, 129, 236, 231, 152);

Type
  TBytes = Array[0..MaxOut] Of Byte;
  PBytes = ^TBytes;

Var
  { source }
  Src : Array[0..MaxSrc] Of Byte;
  SrcLen, SP, LineNo : LongInt;
  SrcName, DstName : String;
  Quiet : Boolean;
  NWarn : LongInt;
  { sujets }
  NTop : LongInt;
  TLevel, TFlags, TRes, TStart, TEnd : Array[0..MaxTopics - 1] Of LongInt;
  TId : Array[0..MaxTopics - 1] Of String[40];
  TTitle : Array[0..MaxTopics - 1] Of String;
  DocTitle : String;
  { texte code : F0 lo hi = mot (numero provisoire), F1 lo hi = lien a
    resoudre, F2 lo hi = note a resoudre ; les autres octets sont ceux
    du format (FA, FC, FD, FE, FF ...) }
  Stream : Array[0..MaxStream] Of Byte;
  SLen : LongInt;
  { mots }
  NW : LongInt;
  WOfs, WNext, WOrd, WRank : Array[0..MaxWords - 1] Of LongInt;
  WLen : Array[0..MaxWords - 1] Of Byte;
  WChars : Array[0..MaxWChars] Of Char;
  WCLen : LongInt;
  Hash : Array[0..HashSize - 1] Of LongInt;
  { liens }
  NFix : LongInt;
  FixTgt : Array[0..MaxFix - 1] Of String[40];
  FixTopic : Array[0..MaxFix - 1] Of LongInt;
  FixLine : Array[0..MaxFix - 1] Of LongInt;
  { index }
  NIx : LongInt;
  IxText : Array[0..MaxIdx - 1] Of String;
  IxLvl, IxTop, IxOrd : Array[0..MaxIdx - 1] Of LongInt;
  IxId, IxRef : Array[0..MaxIdx - 1] Of String[40];
  { analyse }
  Mode : LongInt;             { 0 texte, 1 police fixe, 2 :lines., 3 tableau }
  SkipNL, InWord, PHas : Boolean;
  W : String;
  PWord, PSpaces, PEscLen : LongInt;
  PEsc : Array[0..255] Of Byte;
  Col, CurLM : LongInt;
  TabSpace : Boolean;
  { listes }
  Depth : LongInt;
  LType : Array[0..MaxDepth] Of Char;   { U O S D }
  LCompact, LBreakAll, LBreakNone : Array[0..MaxDepth] Of Boolean;
  LCount, LTsize, LBase : Array[0..MaxDepth] Of LongInt;
  { tableau }
  TabN, TabCol, TabCellStart : LongInt;
  TabW : Array[0..31] Of LongInt;
  { balise lue : nom et attributs }
  TagName : String;
  NAttr : LongInt;
  AName, AVal : Array[0..15] Of String;
  { sortie }
  OutB : PBytes;
  OLen : LongInt;
  { images (:artwork.) : zone rangee a la fin du document }
  ImgB : PBytes;
  ImgLen, NImg : LongInt;
  ImgName : Array[0..MaxImages - 1] Of String[80];
  ImgOfs : Array[0..MaxImages - 1] Of LongInt;

{ ------------------------------------------------------------ outils }

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function LowS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LowS := S;
End;

Function UpS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpS := S;
End;

Function TrimS(S : String) : String;
Begin
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  TrimS := S;
End;

{ cle de tri : majuscules sans accents (page 850) }
Function SortKey(S : String) : String;
Var K : LongInt; C : Char;
Begin
  For K := 1 To Length(S) Do
  Begin
    C := S[K];
    Case Ord(C) Of
      97..122 : C := Chr(Ord(C) - 32);
      129, 150, 151, 163, 154, 233, 234, 235 : C := 'U';
      130, 136, 137, 138, 144, 210, 211, 212 : C := 'E';
      131, 132, 133, 134, 160, 142, 143, 183, 181, 182 : C := 'A';
      135, 128 : C := 'C';
      139, 140, 141, 161, 214, 215, 216 : C := 'I';
      147, 148, 149, 162, 153, 224, 226, 227 : C := 'O';
      164, 165 : C := 'N';
    End;
    S[K] := C;
  End;
  SortKey := S;
End;

Procedure Warn(S : String);
Begin
  WriteLn(SrcName, '(', LineNo, ') : ', S);
  Inc(NWarn);
End;

Procedure Fatal(S : String);
Begin
  WriteLn('IPFC : ', S);
  Halt(1);
End;

{ ---------------------------------------------------------- symboles }

Function Symbol(N : String) : LongInt;
Var L : String; R : LongInt;
Begin
  R := -1;
  { lettres accentuees (sensibles a la casse) }
  If N = 'ea' Then R := 130 Else If N = 'eg' Then R := 138 Else If N = 'ec' Then R := 136
  Else If N = 'ee' Then R := 137 Else If N = 'ag' Then R := 133 Else If N = 'ac' Then R := 131
  Else If N = 'ae' Then R := 132 Else If N = 'aa' Then R := 160 Else If N = 'ao' Then R := 134
  Else If N = 'ic' Then R := 140 Else If N = 'ie' Then R := 139 Else If N = 'ia' Then R := 161
  Else If N = 'ig' Then R := 141 Else If N = 'oc' Then R := 147 Else If N = 'oe' Then R := 148
  Else If N = 'oa' Then R := 162 Else If N = 'og' Then R := 149 Else If N = 'ug' Then R := 151
  Else If N = 'uc' Then R := 150 Else If N = 'ue' Then R := 129 Else If N = 'ua' Then R := 163
  Else If N = 'cc' Then R := 135 Else If N = 'nt' Then R := 164 Else If N = 'ss' Then R := 225
  Else If N = 'Ea' Then R := 144 Else If N = 'Eg' Then R := 212 Else If N = 'Ec' Then R := 210
  Else If N = 'Ee' Then R := 211 Else If N = 'Ag' Then R := 183 Else If N = 'Ac' Then R := 182
  Else If N = 'Aa' Then R := 181 Else If N = 'Ae' Then R := 142 Else If N = 'Ao' Then R := 143
  Else If N = 'Ic' Then R := 215 Else If N = 'Ie' Then R := 216 Else If N = 'Oc' Then R := 226
  Else If N = 'Oe' Then R := 153 Else If N = 'Uc' Then R := 234 Else If N = 'Ug' Then R := 235
  Else If N = 'Ue' Then R := 154 Else If N = 'Cc' Then R := 128 Else If N = 'Nt' Then R := 165;
  If R >= 0 Then
  Begin
    Symbol := R;
    Exit;
  End;
  L := LowS(N);
  If L = 'amp' Then R := Ord('&') Else If L = 'colon' Then R := Ord(':') Else If L = 'period' Then R := Ord('.')
  Else If L = 'semi' Then R := Ord(';') Else If L = 'comma' Then R := Ord(',') Else If L = 'lbrk' Then R := Ord('[')
  Else If L = 'rbrk' Then R := Ord(']') Else If L = 'lbrc' Then R := Ord('{') Else If L = 'rbrc' Then R := Ord('}')
  Else If L = 'vbar' Then R := Ord('|') Else If L = 'apos' Then R := 39 Else If L = 'bsl' Then R := Ord('\')
  Else If L = 'gt' Then R := Ord('>') Else If L = 'lt' Then R := Ord('<') Else If L = 'dash' Then R := Ord('-')
  Else If L = 'hyphen' Then R := Ord('-') Else If L = 'slash' Then R := Ord('/') Else If L = 'asterisk' Then R := Ord('*')
  Else If L = 'caret' Then R := Ord('^') Else If L = 'tilde' Then R := Ord('~') Else If L = 'us' Then R := Ord('_')
  Else If L = 'percent' Then R := Ord('%') Else If L = 'dollar' Then R := Ord('$') Else If L = 'numsign' Then R := Ord('#')
  Else If L = 'atsign' Then R := Ord('@') Else If L = 'plus' Then R := Ord('+') Else If L = 'eq' Then R := Ord('=')
  Else If L = 'osq' Then R := 39 Else If L = 'csq' Then R := 39 Else If L = 'odq' Then R := 34
  Else If L = 'cdq' Then R := 34 Else If L = 'quot' Then R := 34 Else If L = 'bullet' Then R := 7
  Else If L = 'degree' Then R := 248 Else If L = 'sect' Then R := 245 Else If L = 'pound' Then R := 156
  Else If L = 'laquo' Then R := 174 Else If L = 'raquo' Then R := 175 Else If L = 'splitvbar' Then R := 221
  Else If L = 'house' Then R := 127 Else If L = 'xclm' Then R := Ord('!') Else If L = 'xclam' Then R := Ord('!')
  Else If L = 'rbl' Then R := 255 Else If L = 'nbsp' Then R := 255 Else If L = 'lpar' Then R := Ord('(')
  Else If L = 'rpar' Then R := Ord(')') Else If L = 'qmark' Then R := Ord('?') Else If L = 'mul' Then R := 158;
  Symbol := R;
End;

{ ------------------------------------------------------------- mots }

Function WordStr(I : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To WLen[I] - 1 Do S := S + WChars[WOfs[I] + K];
  WordStr := S;
End;

Function WordId(S : String) : LongInt;
Var H, K, I : LongInt;
Begin
  H := 0;
  For K := 1 To Length(S) Do H := (H * 31 + Ord(S[K])) And (HashSize - 1);
  I := Hash[H];
  While I >= 0 Do
  Begin
    If (WLen[I] = Length(S)) And (WordStr(I) = S) Then
    Begin
      WordId := I;
      Exit;
    End;
    I := WNext[I];
  End;
  If NW >= MaxWords Then Fatal('trop de mots differents (' + IStr(MaxWords) + ' au plus).');
  If WCLen + Length(S) > MaxWChars Then Fatal('dictionnaire trop grand.');
  I := NW;
  Inc(NW);
  WOfs[I] := WCLen;
  WLen[I] := Length(S);
  For K := 1 To Length(S) Do
  Begin
    WChars[WCLen] := S[K];
    Inc(WCLen);
  End;
  WNext[I] := Hash[H];
  Hash[H] := I;
  WordId := I;
End;

{ --------------------------------------------------------- emission }

Procedure EmitB(B : LongInt);
Begin
  If NTop = 0 Then Exit;        { texte avant le premier titre }
  If SLen >= MaxStream - 8 Then Fatal('document trop grand.');
  Stream[SLen] := B And 255;
  Inc(SLen);
End;

Function TopicEmpty : Boolean;
Begin
  TopicEmpty := (NTop = 0) Or (SLen = TStart[NTop - 1]);
End;

Function LastByte : LongInt;
Begin
  If TopicEmpty Then LastByte := -1 Else LastByte := Stream[SLen - 1];
End;

Procedure EmitWord(I : LongInt);
Begin
  EmitB($F0); EmitB(I And 255); EmitB(I Shr 8);
End;

Procedure EmitEsc(Code, N, A1, A2 : LongInt);
Begin
  EmitB($FF); EmitB(N + 2); EmitB(Code);
  If N >= 1 Then EmitB(A1);
  If N >= 2 Then EmitB(A2);
End;

{ position du texte apres un mot de L caracteres }
Procedure Advance(L : LongInt);
Begin
  If Col < CurLM Then Col := CurLM;
  Col := Col + L;
End;

{ le mot en attente : avec espace s'il est suivi d'un blanc, sinon
  entoure de FC ; puis les sequences de controle qui le suivaient }
Procedure FlushPending;
Var K : LongInt;
Begin
  If Not PHas Then Exit;
  PHas := False;
  If PSpaces > 0 Then
  Begin
    EmitWord(PWord);
    Advance(WLen[PWord] + 1);
    For K := 2 To PSpaces Do
    Begin
      EmitB($FE);
      Advance(1);
    End;
  End
  Else
  Begin
    EmitB($FC); EmitWord(PWord); EmitB($FC);
    Advance(WLen[PWord]);
  End;
  For K := 0 To PEscLen - 1 Do EmitB(PEsc[K]);
  PEscLen := 0;
End;

Procedure FinishWord;
Var I : LongInt;
Begin
  If Not InWord Then Exit;
  InWord := False;
  If W = '' Then Exit;
  I := WordId(W);
  W := '';
  If (Mode = 1) Or (Mode = 3) Then
  Begin
    EmitWord(I);
    Advance(WLen[I]);
  End
  Else
  Begin
    FlushPending;
    PHas := True; PWord := I; PSpaces := 0; PEscLen := 0;
  End;
End;

{ fin du texte courant avant une balise de bloc }
Procedure BlockBreak;
Begin
  FinishWord;
  { en fin de ligne, l'espace qui suit le mot ne se voit pas : le mot
    n'a pas besoin d'etre entoure de FC }
  If PHas And (PSpaces = 0) Then PSpaces := 1;
  FlushPending;
End;

{ sequence de controle dans le texte (style, couleur, lien) : elle suit
  le mot en attente }
Procedure InlineEsc(Code, N, A1, A2 : LongInt);
Begin
  FinishWord;
  If PHas Then
  Begin
    If PEscLen < 240 Then
    Begin
      PEsc[PEscLen] := $FF; PEsc[PEscLen + 1] := N + 2; PEsc[PEscLen + 2] := Code;
      PEsc[PEscLen + 3] := A1 And 255; PEsc[PEscLen + 4] := A2 And 255;
      PEscLen := PEscLen + 3 + N;
    End;
  End
  Else EmitEsc(Code, N, A1, A2);
End;

Procedure InlineFix(Kind, Fix : LongInt);
Begin
  FinishWord;
  If PHas Then
  Begin
    If PEscLen < 240 Then
    Begin
      PEsc[PEscLen] := Kind; PEsc[PEscLen + 1] := Fix And 255; PEsc[PEscLen + 2] := Fix Shr 8;
      PEscLen := PEscLen + 3;
    End;
  End
  Else
  Begin
    EmitB(Kind); EmitB(Fix And 255); EmitB(Fix Shr 8);
  End;
End;

Procedure Para;
Begin
  BlockBreak;
  If Not TopicEmpty And (LastByte <> $FA) Then EmitB($FA);
  Col := 0;
End;

Procedure LineBreak;
Begin
  BlockBreak;
  EmitB($FD);
  Col := 0;
End;

Procedure SetMargin(M : LongInt);
Begin
  BlockBreak;
  If M < 0 Then M := 0;
  If M > 60 Then M := 60;
  EmitEsc($02, 1, M, 0);
  CurLM := M;
End;

{ un caractere de texte (hors balises et symboles) }
Procedure TextChar(C : Char);
Begin
  If C = #9 Then C := ' ';
  If C = ' ' Then
  Begin
    Case Mode Of
      0 :
        Begin
          FinishWord;
          If PHas Then PSpaces := 1;
        End;
      1 :
        Begin
          FinishWord;
          EmitB($FE);
          Advance(1);
        End;
      2 :
        Begin
          FinishWord;
          If PHas Then Inc(PSpaces)
          Else
          Begin
            EmitB($FE);
            Advance(1);
          End;
        End;
      3 :
        Begin
          FinishWord;
          TabSpace := True;
        End;
    End;
    Exit;
  End;
  SkipNL := False;
  If NTop = 0 Then Exit;
  If Not InWord Then
  Begin
    If Mode = 3 Then
    Begin
      If TabSpace And (Col > TabCellStart) Then
      Begin
        EmitB($FE);
        Advance(1);
      End;
      TabSpace := False;
    End
    Else If Mode <> 1 Then FlushPending;
    InWord := True;
    W := '';
  End;
  If Length(W) >= 120 Then
  Begin
    { mot trop long : coupe en morceaux colles }
    FinishWord;
    InWord := True;
    W := '';
  End;
  W := W + C;
End;

Procedure TextStr(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do TextChar(S[K]);
End;

Procedure NewLine;
Begin
  If (Mode = 1) Or (Mode = 2) Then
  Begin
    If SkipNL Then
    Begin
      SkipNL := False;
      Exit;
    End;
    LineBreak;
  End
  Else TextChar(' ');
End;

{ --------------------------------------------------------- balises }

Function Attr(N : String) : String;
Var K : LongInt;
Begin
  Attr := '';
  For K := 0 To NAttr - 1 Do
    If AName[K] = N Then
    Begin
      Attr := AVal[K];
      Exit;
    End;
End;

Function HasAttr(N : String) : Boolean;
Var K : LongInt;
Begin
  HasAttr := False;
  For K := 0 To NAttr - 1 Do If AName[K] = N Then HasAttr := True;
End;

Function AttrNum(N : String; Def : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(Attr(N), V, E);
  If (E <> 0) Or (Attr(N) = '') Then V := Def;
  AttrNum := V;
End;

Function IsLetter(C : Char) : Boolean;
Begin
  IsLetter := ((C >= 'a') And (C <= 'z')) Or ((C >= 'A') And (C <= 'Z'));
End;

Function IsAlnum(C : Char) : Boolean;
Begin
  IsAlnum := IsLetter(C) Or ((C >= '0') And (C <= '9'));
End;

{ lire ':nom attributs.' a partir de SP (sur le ':') ; False si ce n'est
  pas une balise (SP inchange) }
Function ReadTag : Boolean;
Var P : LongInt; N, V : String; Q : Char;
Begin
  ReadTag := False;
  P := SP + 1;
  N := '';
  While (P < SrcLen) And IsAlnum(Chr(Src[P])) And (Length(N) < 12) Do
  Begin
    N := N + Chr(Src[P]);
    Inc(P);
  End;
  If N = '' Then Exit;
  TagName := LowS(N);
  NAttr := 0;
  While P < SrcLen Do
  Begin
    While (P < SrcLen) And ((Src[P] = 32) Or (Src[P] = 9) Or (Src[P] = 13) Or (Src[P] = 10)) Do
    Begin
      If Src[P] = 10 Then Inc(LineNo);
      Inc(P);
    End;
    If P >= SrcLen Then Break;
    If Src[P] = Ord('.') Then
    Begin
      Inc(P);
      Break;
    End;
    If (Src[P] = Ord(':')) Then Break;      { balise sans point final }
    N := '';
    While (P < SrcLen) And (IsAlnum(Chr(Src[P])) Or (Src[P] = Ord('_'))) Do
    Begin
      N := N + Chr(Src[P]);
      Inc(P);
    End;
    V := '';
    If (P < SrcLen) And (Src[P] = Ord('=')) Then
    Begin
      Inc(P);
      If (P < SrcLen) And ((Src[P] = 39) Or (Src[P] = 34)) Then
      Begin
        Q := Chr(Src[P]);
        Inc(P);
        While (P < SrcLen) And (Chr(Src[P]) <> Q) Do
        Begin
          If Length(V) < 250 Then V := V + Chr(Src[P]);
          Inc(P);
        End;
        Inc(P);
      End
      Else
        While (P < SrcLen) And (Src[P] > 32) And (Src[P] <> Ord('.')) Do
        Begin
          V := V + Chr(Src[P]);
          Inc(P);
        End;
    End;
    If N = '' Then
    Begin
      Inc(P);
      Continue;
    End;
    If NAttr < 16 Then
    Begin
      AName[NAttr] := LowS(N);
      AVal[NAttr] := V;
      Inc(NAttr);
    End;
  End;
  SP := P;
  ReadTag := True;
End;

{ texte jusqu'a la fin de la ligne (titres, index) : symboles remplaces,
  balises retirees }
Function RestOfLine : String;
Var S, N : String; C : Char; K, R : LongInt;
Begin
  S := '';
  While (SP < SrcLen) And (Src[SP] <> 10) Do
  Begin
    C := Chr(Src[SP]);
    If C = '&' Then
    Begin
      N := '';
      K := SP + 1;
      While (K < SrcLen) And IsAlnum(Chr(Src[K])) And (Length(N) < 12) Do
      Begin
        N := N + Chr(Src[K]);
        Inc(K);
      End;
      R := -1;
      If (K < SrcLen) And (Src[K] = Ord('.')) Then R := Symbol(N);
      If R >= 0 Then
      Begin
        S := S + Chr(R);
        SP := K + 1;
        Continue;
      End;
    End;
    If (C = ':') And (SP + 1 < SrcLen) And IsLetter(Chr(Src[SP + 1])) Then
    Begin
      { balise dans un titre : ignoree }
      K := SP;
      While (K < SrcLen) And (Src[K] <> Ord('.')) And (Src[K] <> 10) Do Inc(K);
      If (K < SrcLen) And (Src[K] = Ord('.')) Then
      Begin
        SP := K + 1;
        Continue;
      End;
    End;
    If C = #9 Then C := ' ';
    If (C <> #13) And (Length(S) < 250) Then S := S + C;
    Inc(SP);
  End;
  RestOfLine := TrimS(S);
End;

Procedure CloseTopic;
Begin
  BlockBreak;
  If NTop > 0 Then TEnd[NTop - 1] := SLen;
End;

Procedure ResetState;
Begin
  Mode := 0; SkipNL := False; InWord := False; PHas := False; W := '';
  PEscLen := 0; Col := 0; CurLM := 0; Depth := 0; TabN := 0;
End;

Procedure Heading(Lvl : LongInt);
Var T : String;
Begin
  If Mode <> 0 Then
  Begin
    If (Mode = 1) Or (Mode = 3) Then EmitEsc($0C, 0, 0, 0);
    If Mode = 2 Then EmitEsc($1B, 0, 0, 0);
    Mode := 0;
  End;
  CloseTopic;
  If NTop >= MaxTopics Then Fatal('trop de sujets (' + IStr(MaxTopics) + ' au plus).');
  TLevel[NTop] := Lvl;
  TFlags[NTop] := 0;
  If HasAttr('hide') Then TFlags[NTop] := $40;
  TRes[NTop] := AttrNum('res', -1);
  TId[NTop] := UpS(Attr('id'));
  If TId[NTop] = '' Then TId[NTop] := UpS(Attr('name'));
  T := RestOfLine;
  If T = '' Then T := '(sans titre)';
  TTitle[NTop] := T;
  TStart[NTop] := SLen;
  TEnd[NTop] := SLen;
  Inc(NTop);
  ResetState;
End;

Procedure IndexEntry(Lvl : LongInt);
Var T : String;
Begin
  T := RestOfLine;
  If (T = '') Or (NTop = 0) Then Exit;
  If NIx >= MaxIdx Then
  Begin
    Warn('index trop grand');
    Exit;
  End;
  IxText[NIx] := T;
  IxLvl[NIx] := Lvl;
  IxTop[NIx] := NTop - 1;
  IxId[NIx] := UpS(Attr('id'));
  IxRef[NIx] := UpS(Attr('refid'));
  Inc(NIx);
End;

{ etiquette en gras et retrait suspendu (:note. :nt. :warning. :caution.) }
Procedure NoteLabel(Def : String);
Var S : String;
Begin
  S := Attr('text');
  If S = '' Then S := Def;
  Para;
  InlineEsc($04, 1, 2, 0);
  TextStr(S);
  InlineEsc($04, 1, 0, 0);
  TextChar(' ');
  FinishWord;
  FlushPending;
  EmitB($FE);
  Advance(1);
  EmitEsc($1C, 0, 0, 0);
End;

Procedure ListStart(T : Char);
Var B : String;
Begin
  BlockBreak;
  If Depth >= MaxDepth Then
  Begin
    Warn('listes trop imbriquees');
    Exit;
  End;
  Inc(Depth);
  LType[Depth] := T;
  LCompact[Depth] := HasAttr('compact');
  LCount[Depth] := 0;
  LBase[Depth] := CurLM;
  LTsize[Depth] := AttrNum('tsize', 10);
  B := LowS(Attr('break'));
  LBreakAll[Depth] := (B = 'all') Or ((T = 'P') And (B = ''));
  LBreakNone[Depth] := B = 'none';
  If (T = 'S') Then
  Begin
    SetMargin(LBase[Depth] + 4);
    Para;
  End
  Else Para;
End;

Procedure ListEnd;
Begin
  BlockBreak;
  If Depth <= 0 Then
  Begin
    Warn('fin de liste sans debut');
    Exit;
  End;
  SetMargin(LBase[Depth]);
  Dec(Depth);
  Para;
End;

Procedure ListItem;
Var N : LongInt; S : String; B : LongInt;
Begin
  BlockBreak;
  If Depth <= 0 Then
  Begin
    Warn(':li. hors d''une liste');
    Para;
    Exit;
  End;
  Inc(LCount[Depth]);
  B := LBase[Depth];
  Case LType[Depth] Of
    'U', 'O' :
      Begin
        SetMargin(B + 1);
        If LCompact[Depth] And (LCount[Depth] > 1) Then LineBreak Else Para;
        EmitB($FC);
        If LType[Depth] = 'U' Then
        Begin
          If Depth = 1 Then S := #7 Else If Depth = 2 Then S := '-' Else S := '--';
        End
        Else
        Begin
          N := LCount[Depth];
          If Depth = 2 Then S := Chr(Ord('a') + (N - 1) Mod 26) + '.'
          Else
          Begin
            S := IStr(N) + '.';
            If N < 10 Then
            Begin
              EmitB($FE);
              Advance(1);
            End;
          End;
        End;
        EmitWord(WordId(S));
        Advance(Length(S));
        EmitB($FC);
        { liste numerotee : une colonne de plus, pour l'espace qui separe
          le numero ("1. Texte", comme le VIEW d'OS/2) }
        If LType[Depth] = 'O' Then SetMargin(B + 5) Else SetMargin(B + 4);
      End;
    'S' :
      If LCompact[Depth] And (LCount[Depth] > 1) Then LineBreak Else Para;
  End;
End;

Procedure DefTerm;
Var B : LongInt;
Begin
  BlockBreak;
  If (Depth <= 0) Or ((LType[Depth] <> 'D') And (LType[Depth] <> 'P')) Then
  Begin
    Warn(':dt. hors d''une liste de definitions');
    Exit;
  End;
  Inc(LCount[Depth]);
  B := LBase[Depth];
  SetMargin(B);
  If LCompact[Depth] And (LCount[Depth] > 1) Then LineBreak Else Para;
  Col := 0;
End;

Procedure DefData;
Var M : LongInt;
Begin
  BlockBreak;
  If (Depth <= 0) Or ((LType[Depth] <> 'D') And (LType[Depth] <> 'P')) Then
  Begin
    Warn(':dd. hors d''une liste de definitions');
    Exit;
  End;
  M := LBase[Depth] + LTsize[Depth];
  If M > 50 Then M := 50;
  If LBreakAll[Depth] Or ((Not LBreakNone[Depth]) And (Col >= M - 1)) Then
  Begin
    EmitEsc($11, 1, M, 0);
    Col := 0;
  End
  Else EmitEsc($02, 1, M, 0);
  CurLM := M;
End;

Procedure TableStart;
Var S : String; V, E, K : LongInt; T : String;
Begin
  Para;
  S := Attr('cols') + ' ';
  TabN := 0;
  T := '';
  For K := 1 To Length(S) Do
    If S[K] = ' ' Then
    Begin
      If T <> '' Then
      Begin
        Val(T, V, E);
        If (E = 0) And (TabN < 32) Then
        Begin
          TabW[TabN] := V;
          Inc(TabN);
        End;
      End;
      T := '';
    End
    Else T := T + S[K];
  If TabN = 0 Then
  Begin
    TabW[0] := 20;
    TabN := 1;
  End;
  EmitEsc($0B, 0, 0, 0);
  Mode := 3;
  TabCol := -1; TabCellStart := 0; TabSpace := False;
  Col := 0;
End;

Procedure TableRow;
Begin
  If Mode <> 3 Then Exit;
  FinishWord;
  If TabCol >= 0 Then
  Begin
    EmitB($FD);
    Col := 0;
  End;
  TabCol := -1;
End;

Procedure TableCell;
Var X, K : LongInt;
Begin
  If Mode <> 3 Then Exit;
  FinishWord;
  Inc(TabCol);
  X := 0;
  For K := 0 To TabCol - 1 Do
    If K < TabN Then X := X + TabW[K] + 2 Else X := X + 12;
  If (TabCol > 0) And (Col >= X) Then X := Col + 1;
  While Col < X Do
  Begin
    EmitB($FE);
    Inc(Col);
  End;
  TabCellStart := Col;
  TabSpace := False;
End;

Procedure TableEnd;
Begin
  If Mode <> 3 Then Exit;
  FinishWord;
  EmitEsc($0C, 0, 0, 0);
  Mode := 0;
  Col := 0;
  Para;
End;

Procedure LinkTag;
Var T, R : String;
Begin
  T := LowS(Attr('reftype'));
  If (T = 'hd') Or (T = 'fn') Then
  Begin
    R := Attr('res');
    If R <> '' Then R := 'R' + IStr(AttrNum('res', -1)) Else R := 'I' + UpS(Attr('refid'));
    If (R = 'I') Or (R = 'R-1') Then
    Begin
      Warn('lien sans res= ni refid=');
      Exit;
    End;
    If NFix >= MaxFix Then Fatal('trop de liens.');
    FixTgt[NFix] := R;
    FixLine[NFix] := LineNo;
    If T = 'fn' Then InlineFix($F2, NFix) Else InlineFix($F1, NFix);
    Inc(NFix);
  End
  Else Warn('lien reftype=' + T + ' non pris en charge (texte garde)');
End;

Function ColorCode(S : String) : LongInt;
Begin
  S := LowS(S);
  If S = 'blue' Then ColorCode := 1 Else If S = 'red' Then ColorCode := 2
  Else If S = 'pink' Then ColorCode := 3 Else If S = 'green' Then ColorCode := 4
  Else If S = 'cyan' Then ColorCode := 5 Else If S = 'yellow' Then ColorCode := 6
  Else If S = 'neutral' Then ColorCode := 7 Else ColorCode := 0;
End;

{ ------------------------------------------------------ images }

Procedure IB(V : LongInt);
Begin
  If ImgLen >= MaxImgBytes Then Fatal('images trop grandes.');
  ImgB^[ImgLen] := V And 255;
  Inc(ImgLen);
End;

Procedure IW(V : LongInt);
Begin
  IB(V); IB(V Shr 8);
End;

Procedure IL(V : LongInt);
Begin
  IW(V And $FFFF); IW((V Shr 16) And $FFFF);
End;

{ repertoire du source (avec la barre finale) }
Function SrcDir : String;
Var K : LongInt;
Begin
  K := Length(SrcName);
  While (K > 0) And (SrcName[K] <> '/') And (SrcName[K] <> '\') And (SrcName[K] <> ':') Do Dec(K);
  SrcDir := Copy(SrcName, 1, K);
End;

{ lire le fichier BMP Name et le ranger dans la zone des images ;
  rend son adresse dans la zone, -1 si l'image est illisible }
Function LoadImage(Name : String) : LongInt;
Type TBuf = Array[0..15999999] Of Byte;
Var F : File; Buf : ^TBuf; Size, Hs, Cx, Cy, Bpp, NCol, PalAt, Bits, Stride, Data, K, Ps, Blk, Start : LongInt;
    Path : String;

  Function BW(O : LongInt) : LongInt;
  Begin
    BW := Buf^[O] Or (Buf^[O + 1] Shl 8);
  End;

  Function BL(O : LongInt) : LongInt;
  Begin
    BL := BW(O) Or (BW(O + 2) Shl 16);
  End;

Begin
  LoadImage := -1;
  For K := 0 To NImg - 1 Do
    If ImgName[K] = UpS(Name) Then
    Begin
      LoadImage := ImgOfs[K];
      Exit;
    End;
  If NImg >= MaxImages Then
  Begin
    Warn('trop d''images');
    Exit;
  End;
  Path := Name;
  If (Pos(':', Path) = 0) And (Copy(Path, 1, 1) <> '/') And (Copy(Path, 1, 1) <> '\') Then Path := SrcDir + Path;
  Assign(F, Path);
  FileMode := 0;
  {$I-}
  Reset(F, 1);
  {$I+}
  If IOResult <> 0 Then
  Begin
    Warn('image introuvable : ' + Path);
    Exit;
  End;
  Size := FileSize(F);
  If (Size < 30) Or (Size > 16000000) Then
  Begin
    Close(F);
    Warn('image illisible : ' + Path);
    Exit;
  End;
  GetMem(Buf, Size + 16);
  BlockRead(F, Buf^, Size);
  Close(F);
  If (Buf^[0] <> Ord('B')) Or (Buf^[1] <> Ord('M')) Then
  Begin
    FreeMem(Buf, Size + 16);
    Warn('pas une image BMP : ' + Path);
    Exit;
  End;
  Bits := BL(10);
  Hs := BL(14);
  If Hs = 12 Then
  Begin
    Cx := BW(18); Cy := BW(20); Bpp := BW(24); NCol := 0; PalAt := 26;
  End
  Else
  Begin
    Cx := BL(18); Cy := BL(22); Bpp := BW(28); NCol := BL(46); PalAt := 14 + Hs;
    If BL(30) <> 0 Then
    Begin
      FreeMem(Buf, Size + 16);
      Warn('image BMP compressee (non prise en charge) : ' + Path);
      Exit;
    End;
  End;
  If (Bpp <> 1) And (Bpp <> 4) And (Bpp <> 8) Or (Cx <= 0) Or (Cy <= 0) Or (Cx > 4000) Or (Cy > 4000) Then
  Begin
    FreeMem(Buf, Size + 16);
    Warn('image BMP de 1, 4 ou 8 bits par point attendue : ' + Path);
    Exit;
  End;
  If (NCol <= 0) Or (NCol > (1 Shl Bpp)) Then NCol := 1 Shl Bpp;
  Stride := ((Cx * Bpp + 31) Div 32) * 4;
  Data := Stride * Cy;
  If Bits + Data > Size Then
  Begin
    FreeMem(Buf, Size + 16);
    Warn('image BMP tronquee : ' + Path);
    Exit;
  End;
  Start := ImgLen;
  { en-tete de fichier bitmap d'OS/2 et en-tete de 12 octets }
  IB(Ord('b')); IB(Ord('M'));
  IL(14 + 12 + 3 * (1 Shl Bpp) + Data);
  IW(0); IW(0);
  IL(14 + 12 + 3 * (1 Shl Bpp));
  IL(12); IW(Cx); IW(Cy); IW(1); IW(Bpp);
  { palette : 3 octets (B, V, R) par couleur }
  For K := 0 To (1 Shl Bpp) - 1 Do
    If K < NCol Then
    Begin
      If Hs = 12 Then Ps := PalAt + 3 * K Else Ps := PalAt + 4 * K;
      IB(Buf^[Ps]); IB(Buf^[Ps + 1]); IB(Buf^[Ps + 2]);
    End
    Else
    Begin
      IB(0); IB(0); IB(0);
    End;
  { points en blocs non compresses }
  IL(Data);
  IW(32000);
  K := 0;
  While K < Data Do
  Begin
    Blk := Data - K;
    If Blk > 32000 Then Blk := 32000;
    IW(Blk + 1);
    IB(0);
    For Ps := 0 To Blk - 1 Do IB(Buf^[Bits + K + Ps]);
    K := K + Blk;
  End;
  FreeMem(Buf, Size + 16);
  ImgName[NImg] := UpS(Name);
  ImgOfs[NImg] := Start;
  Inc(NImg);
  LoadImage := Start;
End;

Procedure Artwork;
Var A, Fl : LongInt; T : String;
Begin
  Para;
  A := LoadImage(Attr('name'));
  If A < 0 Then Exit;
  T := LowS(Attr('align'));
  If T = 'right' Then Fl := 1 Else If T = 'center' Then Fl := 4 Else Fl := 2;
  If HasAttr('fit') Then Fl := Fl Or 8;
  EmitB($FF); EmitB(7); EmitB($0E); EmitB(Fl);
  EmitB(A And 255); EmitB((A Shr 8) And 255); EmitB((A Shr 16) And 255); EmitB((A Shr 24) And 255);
  Para;
End;

Procedure DoTag;
Var T : String; N : LongInt;
Begin
  T := TagName;
  If (Length(T) = 2) And (T[1] = 'h') And (T[2] >= '1') And (T[2] <= '6') Then
  Begin
    Heading(Ord(T[2]) - 48);
    Exit;
  End;
  If (Length(T) = 3) And (Copy(T, 1, 2) = 'hp') And (T[3] >= '1') And (T[3] <= '9') Then
  Begin
    N := Ord(T[3]) - 48;
    Case N Of
      1, 2, 3 : InlineEsc($04, 1, N, 0);
      5, 6, 7 : InlineEsc($04, 1, N - 1, 0);
      4 : InlineEsc($0D, 1, 1, 0);
      8 : InlineEsc($0D, 1, 2, 0);
      9 : InlineEsc($0D, 1, 3, 0);
    End;
    Exit;
  End;
  If (Length(T) = 4) And (Copy(T, 1, 3) = 'ehp') And (T[4] >= '1') And (T[4] <= '9') Then
  Begin
    N := Ord(T[4]) - 48;
    If (N = 4) Or (N = 8) Or (N = 9) Then InlineEsc($0D, 1, 0, 0) Else InlineEsc($04, 1, 0, 0);
    Exit;
  End;
  If T = 'title' Then DocTitle := RestOfLine
  Else If T = 'p' Then Para
  Else If T = 'lines' Then
  Begin
    BlockBreak;
    T := LowS(Attr('align'));
    If T = 'right' Then N := 2 Else If T = 'center' Then N := 4 Else N := 1;
    EmitEsc($1A, 1, N, 0);
    Mode := 2; SkipNL := True; Col := 0;
  End
  Else If T = 'elines' Then
  Begin
    BlockBreak;
    EmitEsc($1B, 0, 0, 0);
    Mode := 0;
    Para;
  End
  Else If (T = 'xmp') Or (T = 'cgraphic') Or (T = 'fig') Then
  Begin
    Para;
    EmitEsc($0B, 0, 0, 0);
    Mode := 1; SkipNL := True; Col := 0;
  End
  Else If (T = 'exmp') Or (T = 'ecgraphic') Or (T = 'efig') Then
  Begin
    FinishWord;
    EmitEsc($0C, 0, 0, 0);
    Mode := 0;
    Para;
  End
  Else If T = 'ul' Then ListStart('U')
  Else If T = 'ol' Then ListStart('O')
  Else If T = 'sl' Then ListStart('S')
  Else If T = 'dl' Then ListStart('D')
  Else If T = 'parml' Then ListStart('P')
  Else If (T = 'eul') Or (T = 'eol') Or (T = 'esl') Or (T = 'edl') Or (T = 'eparml') Then ListEnd
  Else If T = 'li' Then ListItem
  Else If (T = 'dt') Or (T = 'pt') Then DefTerm
  Else If (T = 'dd') Or (T = 'pd') Then DefData
  Else If T = 'dthd' Then
  Begin
    DefTerm;
    InlineEsc($04, 1, 2, 0);
  End
  Else If T = 'ddhd' Then
  Begin
    InlineEsc($04, 1, 0, 0);
    DefData;
    InlineEsc($04, 1, 2, 0);
  End
  Else If T = 'link' Then LinkTag
  Else If T = 'elink' Then InlineEsc($08, 0, 0, 0)
  Else If T = 'i1' Then IndexEntry(1)
  Else If T = 'i2' Then IndexEntry(2)
  Else If T = 'note' Then NoteLabel('Remarque :')
  Else If T = 'nt' Then NoteLabel('Remarque :')
  Else If T = 'warning' Then NoteLabel('Avertissement :')
  Else If T = 'caution' Then NoteLabel('Attention :')
  Else If (T = 'ent') Or (T = 'ewarning') Or (T = 'ecaution') Then Para
  Else If T = 'lm' Then SetMargin(AttrNum('margin', 1) - 1)
  Else If T = 'rm' Then
  Begin
    BlockBreak;
    EmitEsc($03, 1, AttrNum('margin', 1), 0);
  End
  Else If T = 'color' Then InlineEsc($13, 1, ColorCode(Attr('fc')), 0)
  Else If T = 'artwork' Then Artwork
  Else If T = 'table' Then TableStart
  Else If T = 'row' Then TableRow
  Else If T = 'c' Then TableCell
  Else If T = 'etable' Then TableEnd
  Else If (T = 'userdoc') Or (T = 'euserdoc') Or (T = 'docprof') Or (T = 'ctrldef') Or (T = 'ectrldef') Or
          (T = 'ctrl') Or (T = 'pbutton') Then
  Else Warn('balise :' + T + '. ignoree');
End;

{ ------------------------------------------------------ analyse }

Procedure Parse;
Var C, K, R, Save, SaveLine : LongInt; N : String; LineStart : Boolean;
Begin
  SP := 0; LineNo := 1;
  LineStart := True;
  While SP < SrcLen Do
  Begin
    C := Src[SP];
    If C = 13 Then
    Begin
      Inc(SP);
      Continue;
    End;
    If C = 10 Then
    Begin
      Inc(SP);
      Inc(LineNo);
      NewLine;
      LineStart := True;
      Continue;
    End;
    { mots de controle en debut de ligne : .* commentaire, .br }
    If LineStart And (C = Ord('.')) Then
    Begin
      If (SP + 1 < SrcLen) And (Src[SP + 1] = Ord('*')) Then
      Begin
        While (SP < SrcLen) And (Src[SP] <> 10) Do Inc(SP);
        If SP < SrcLen Then
        Begin
          Inc(SP);
          Inc(LineNo);
        End;
        Continue;
      End;
      If (SP + 2 < SrcLen) And (LowS(Chr(Src[SP + 1]) + Chr(Src[SP + 2])) = 'br') And
         ((SP + 3 >= SrcLen) Or (Src[SP + 3] <= 32)) Then
      Begin
        While (SP < SrcLen) And (Src[SP] <> 10) Do Inc(SP);
        If SP < SrcLen Then
        Begin
          Inc(SP);
          Inc(LineNo);
        End;
        If Mode = 0 Then LineBreak;
        Continue;
      End;
    End;
    LineStart := False;
    If (C = Ord(':')) And (SP + 1 < SrcLen) And IsLetter(Chr(Src[SP + 1])) Then
    Begin
      Save := SP; SaveLine := LineNo;
      If ReadTag Then
      Begin
        DoTag;
        Continue;
      End;
      SP := Save; LineNo := SaveLine;
    End;
    If C = Ord('&') Then
    Begin
      N := '';
      K := SP + 1;
      While (K < SrcLen) And IsAlnum(Chr(Src[K])) And (Length(N) < 12) Do
      Begin
        N := N + Chr(Src[K]);
        Inc(K);
      End;
      R := -1;
      If (N <> '') And (K < SrcLen) And (Src[K] = Ord('.')) Then R := Symbol(N);
      If R >= 0 Then
      Begin
        If R = 255 Then TextChar(#255) Else TextChar(Chr(R));
        SP := K + 1;
        Continue;
      End;
    End;
    { UTF-8 : lettres latines et puce }
    If (C = $C2) Or (C = $C3) Then
      If (SP + 1 < SrcLen) And (Src[SP + 1] >= $80) And (Src[SP + 1] <= $BF) Then
      Begin
        K := ((C And $1F) Shl 6) Or (Src[SP + 1] And $3F);
        If K >= $A0 Then TextChar(Chr(Latin850[K - $A0])) Else TextChar('?');
        SP := SP + 2;
        Continue;
      End;
    If (C = $E2) And (SP + 2 < SrcLen) And (Src[SP + 1] = $80) Then
    Begin
      Case Src[SP + 2] Of
        $A2 : TextChar(#7);
        $93, $94 : TextChar('-');
        $98, $99 : TextChar(#39);
        $9C, $9D : TextChar('"');
        $A6 : TextStr('...');
      Else
        TextChar('?');
      End;
      SP := SP + 3;
      Continue;
    End;
    TextChar(Chr(C));
    Inc(SP);
  End;
  CloseTopic;
End;

{ ------------------------------------------------------ sortie }

Procedure OB(V : LongInt);
Begin
  If OLen >= MaxOut Then Fatal('document trop grand.');
  OutB^[OLen] := V And 255;
  Inc(OLen);
End;

Procedure OW(V : LongInt);
Begin
  OB(V); OB(V Shr 8);
End;

Procedure OL(V : LongInt);
Begin
  OW(V And $FFFF); OW((V Shr 16) And $FFFF);
End;

Procedure PutW(At, V : LongInt);
Begin
  OutB^[At] := V And 255; OutB^[At + 1] := (V Shr 8) And 255;
End;

Procedure PutL(At, V : LongInt);
Begin
  PutW(At, V And $FFFF); PutW(At + 2, (V Shr 16) And $FFFF);
End;

{ tri des mots (cle sans accents, puis octets) : WOrd[rang] = mot,
  WRank[mot] = rang }
Function WLess(A, B : LongInt) : Boolean;
Var KA, KB : String;
Begin
  KA := SortKey(WordStr(A)); KB := SortKey(WordStr(B));
  If KA <> KB Then WLess := KA < KB Else WLess := WordStr(A) < WordStr(B);
End;

Procedure SortWords;
Var Gap, I, J, T : LongInt;
Begin
  For I := 0 To NW - 1 Do WOrd[I] := I;
  Gap := NW Div 2;
  While Gap > 0 Do
  Begin
    For I := Gap To NW - 1 Do
    Begin
      J := I;
      While (J >= Gap) And WLess(WOrd[J], WOrd[J - Gap]) Do
      Begin
        T := WOrd[J]; WOrd[J] := WOrd[J - Gap]; WOrd[J - Gap] := T;
        J := J - Gap;
      End;
    End;
    Gap := Gap Div 2;
  End;
  For I := 0 To NW - 1 Do WRank[WOrd[I]] := I;
End;

Function FindTarget(S : String) : LongInt;
Var K, R, E : LongInt;
Begin
  FindTarget := -1;
  If S = '' Then Exit;
  If S[1] = 'R' Then
  Begin
    Val(Copy(S, 2, 10), R, E);
    For K := 0 To NTop - 1 Do
      If TRes[K] = R Then
      Begin
        FindTarget := K;
        Exit;
      End;
  End
  Else
    For K := 0 To NTop - 1 Do
      If TId[K] = Copy(S, 2, 40) Then
      Begin
        FindTarget := K;
        Exit;
      End;
End;

Function IxLess(A, B : LongInt) : Boolean;
Var KA, KB : String;
Begin
  KA := SortKey(IxText[A]); KB := SortKey(IxText[B]);
  If KA <> KB Then IxLess := KA < KB Else IxLess := A < B;
End;

{ index : les :i1. tries, chacun suivi de ses :i2. (refid=) tries }
Procedure SortIndex(Var N : LongInt);
Var I, J, T, K, M, Swp : LongInt; Tmp : Array[0..MaxIdx - 1] Of LongInt; Used : Array[0..MaxIdx - 1] Of Boolean;
Begin
  M := 0;
  For I := 0 To NIx - 1 Do
  Begin
    Used[I] := False;
    If (IxLvl[I] = 2) And (IxRef[I] <> '') Then
    Begin
      K := -1;
      For J := 0 To NIx - 1 Do If (IxLvl[J] = 1) And (IxId[J] = IxRef[I]) Then K := J;
      If K < 0 Then
      Begin
        Warn('entree :i2. refid=' + IxRef[I] + ' sans :i1. id= : elle devient :i1.');
        IxLvl[I] := 1;
      End;
    End
    Else IxLvl[I] := 1;
  End;
  { les :i1. tries }
  For I := 0 To NIx - 1 Do
    If IxLvl[I] = 1 Then
    Begin
      Tmp[M] := I;
      Inc(M);
    End;
  For I := 1 To M - 1 Do
  Begin
    T := Tmp[I]; J := I;
    While (J > 0) And IxLess(T, Tmp[J - 1]) Do
    Begin
      Tmp[J] := Tmp[J - 1];
      Dec(J);
    End;
    Tmp[J] := T;
  End;
  N := 0;
  For I := 0 To M - 1 Do
  Begin
    IxOrd[N] := Tmp[I];
    Inc(N);
    If IxId[Tmp[I]] <> '' Then
    Begin
      K := N;
      For J := 0 To NIx - 1 Do
        If (IxLvl[J] = 2) And (IxRef[J] = IxId[Tmp[I]]) And Not Used[J] Then
        Begin
          Used[J] := True;
          IxOrd[N] := J;
          Inc(N);
          { tri des :i2. de ce groupe (insertion) }
          T := N - 1;
          While (T > K) And IxLess(IxOrd[T], IxOrd[T - 1]) Do
          Begin
            Swp := IxOrd[T]; IxOrd[T] := IxOrd[T - 1]; IxOrd[T - 1] := Swp;
            Dec(T);
          End;
        End;
    End;
  End;
End;

Var
  SlotOfs : Array[0..65535] Of LongInt;
  NSlots : LongInt;
  TSlot0, TNSlot : Array[0..MaxTopics - 1] Of LongInt;
  LocalOf, LocalStamp : Array[0..MaxWords - 1] Of LongInt;
  LocalW : Array[0..255] Of LongInt;
  SlotTxt : Array[0..65535] Of Byte;

Procedure BuildSlots;
Var T, P, B, NLoc, NTxt, Stamp, G, K, Fc, Tg, Code, Ln : LongInt;

  Procedure EndSlot;
  Var Hd, K2 : LongInt;
  Begin
    If NSlots > 65535 Then Fatal('trop de cellules.');
    Hd := OLen;
    SlotOfs[NSlots] := Hd;
    Inc(NSlots);
    Inc(TNSlot[T]);
    OB(0);
    OL(Hd + 8 + NTxt);
    OB(NLoc);
    OW(NTxt);
    For K2 := 0 To NTxt - 1 Do OB(SlotTxt[K2]);
    For K2 := 0 To NLoc - 1 Do OW(WRank[LocalW[K2]]);
    NLoc := 0; NTxt := 0;
    Inc(Stamp);
  End;

  Procedure TB(V : LongInt);
  Begin
    If NTxt < 65000 Then
    Begin
      SlotTxt[NTxt] := V And 255;
      Inc(NTxt);
    End;
  End;

Begin
  NSlots := 0;
  Stamp := 1;
  For K := 0 To NW - 1 Do LocalStamp[K] := 0;
  For T := 0 To NTop - 1 Do
  Begin
    TSlot0[T] := NSlots;
    TNSlot[T] := 0;
    NLoc := 0; NTxt := 0; Fc := 0;
    P := TStart[T];
    While P < TEnd[T] Do
    Begin
      { nouvelle cellule entre deux elements, hors d'un FC mot FC }
      If (Fc = 0) And ((NLoc >= SlotWords) Or (NTxt >= SlotBytes)) Then EndSlot;
      B := Stream[P];
      Case B Of
        $F0 :
          Begin
            G := Stream[P + 1] Or (Stream[P + 2] Shl 8);
            If LocalStamp[G] <> Stamp Then
            Begin
              LocalStamp[G] := Stamp;
              LocalOf[G] := NLoc;
              LocalW[NLoc] := G;
              Inc(NLoc);
            End;
            TB(LocalOf[G]);
            P := P + 3;
          End;
        $F1, $F2 :
          Begin
            K := Stream[P + 1] Or (Stream[P + 2] Shl 8);
            Tg := FixTopic[K];
            If Tg >= 0 Then
            Begin
              If B = $F1 Then Code := $05 Else Code := $07;
              TB($FF); TB(4); TB(Code); TB(Tg And 255); TB(Tg Shr 8);
            End;
            P := P + 3;
          End;
        $FF :
          Begin
            Ln := Stream[P + 1];
            For K := 0 To Ln Do TB(Stream[P + K]);
            P := P + Ln + 1;
          End;
        $FC :
          Begin
            Fc := 1 - Fc;
            TB(B);
            Inc(P);
          End;
      Else
        TB(B);
        Inc(P);
      End;
    End;
    If (NTxt > 0) Or (TNSlot[T] = 0) Then EndSlot;
  End;
End;

Procedure WriteDoc(Var Size : LongInt);
Var K, I, T, N, L, Fl, NIdxOut, TocStr, TocArr, ResSt, IdxSt, DictSt, NlsSt, SlotArr, MaxT, NRes, ImgSt : LongInt;
    S : String;
    TocOfs : Array[0..MaxTopics - 1] Of LongInt;
    F : File;
Begin
  GetMem(OutB, MaxOut + 16);
  OLen := 0;
  For K := 0 To 154 Do OB(0);
  { ressources }
  ResSt := OLen;
  NRes := 0;
  For K := 0 To NTop - 1 Do
    If TRes[K] >= 0 Then
    Begin
      OW(TRes[K]);
      Inc(NRes);
    End;
  For K := 0 To NTop - 1 Do If TRes[K] >= 0 Then OW(K);
  { cellules (avant la table : elle donne leurs numeros) }
  BuildSlots;
  { entrees de la table des matieres }
  TocStr := OLen;
  For T := 0 To NTop - 1 Do
  Begin
    TocOfs[T] := OLen;
    Fl := TLevel[T] Or TFlags[T];
    If (T + 1 < NTop) And (TLevel[T + 1] > TLevel[T]) Then Fl := Fl Or $80;
    N := TNSlot[T];
    If N > 120 Then Fatal('sujet trop long : ' + TTitle[T]);
    S := TTitle[T];
    MaxT := 255 - 3 - 2 * N;
    If Length(S) > MaxT Then S := Copy(S, 1, MaxT);
    OB(3 + 2 * N + Length(S));
    OB(Fl);
    OB(N);
    For K := 0 To N - 1 Do OW(TSlot0[T] + K);
    For K := 1 To Length(S) Do OB(Ord(S[K]));
  End;
  L := OLen - TocStr;
  TocArr := OLen;
  For T := 0 To NTop - 1 Do OL(TocOfs[T]);
  { index }
  SortIndex(NIdxOut);
  IdxSt := OLen;
  For K := 0 To NIdxOut - 1 Do
  Begin
    I := IxOrd[K];
    S := IxText[I];
    OB(Length(S));
    OB(IxLvl[I]);
    OB(0);
    OW(IxTop[I]);
    For T := 1 To Length(S) Do OB(Ord(S[T]));
  End;
  { dictionnaire }
  DictSt := OLen;
  For K := 0 To NW - 1 Do
  Begin
    S := WordStr(WOrd[K]);
    OB(Length(S) + 1);
    For T := 1 To Length(S) Do OB(Ord(S[T]));
  End;
  { NLS }
  NlsSt := OLen;
  For K := 0 To 81 Do OB(NlsTab[K]);
  { tableau des cellules }
  SlotArr := OLen;
  For K := 0 To NSlots - 1 Do OL(SlotOfs[K]);
  { zone des images }
  ImgSt := 0;
  If ImgLen > 0 Then
  Begin
    ImgSt := OLen;
    For K := 0 To ImgLen - 1 Do OB(ImgB^[K]);
  End;
  { en-tete }
  OutB^[0] := Ord('H'); OutB^[1] := Ord('S'); OutB^[2] := Ord('P');
  If UpS(Copy(DstName, Length(DstName) - 3, 4)) = '.HLP' Then OutB^[3] := $10 Else OutB^[3] := $01;
  PutW(4, 155);
  OutB^[6] := 2; OutB^[7] := 0;
  PutW(8, NTop);
  PutL(10, TocStr);
  PutL(14, L);
  PutL(18, TocArr);
  PutW(22, NRes);
  PutL(24, ResSt);
  PutW(28, 0);
  PutL(30, 0);
  PutW(34, NIdxOut);
  PutL(36, IdxSt);
  PutL(40, DictSt - IdxSt);
  PutL(54, 0);
  PutL(58, 0);
  PutW(62, NSlots);
  PutL(64, SlotArr);
  PutL(68, NlsSt - DictSt);
  PutW(72, NW);
  PutL(74, DictSt);
  PutL(78, ImgSt);
  OutB^[82] := 245;
  PutL(83, NlsSt);
  PutL(87, 82);
  PutL(91, 0);
  S := DocTitle;
  If Length(S) > 47 Then S := Copy(S, 1, 47);
  For K := 1 To Length(S) Do OutB^[106 + K] := Ord(S[K]);
  Assign(F, DstName);
  {$I-}
  Rewrite(F, 1);
  {$I+}
  If IOResult <> 0 Then Fatal('ecriture impossible : ' + DstName);
  BlockWrite(F, OutB^, OLen);
  Close(F);
  Size := OLen;
End;

{ ------------------------------------------------ programme principal }

Var
  F : File;
  K, Size, NUnres : LongInt;
  A : String;

BEGIN
  SrcName := ''; DstName := ''; Quiet := False;
  For K := 1 To ParamCount Do
  Begin
    A := ParamStr(K);
    If UpS(A) = '/Q' Then Quiet := True
    Else If (UpS(A) = '/S') Or (UpS(A) = '/INF') Then
    Else If SrcName = '' Then SrcName := A
    Else DstName := A;
  End;
  If SrcName = '' Then
  Begin
    WriteLn('Syntaxe : IPFC [/Q] source.IPF [document.INF]');
    Halt(1);
  End;
  If DstName = '' Then
  Begin
    K := Length(SrcName);
    While (K > 0) And (SrcName[K] <> '.') And (SrcName[K] <> '/') And (SrcName[K] <> '\') Do Dec(K);
    If (K > 0) And (SrcName[K] = '.') Then DstName := Copy(SrcName, 1, K - 1) + '.INF'
    Else DstName := SrcName + '.INF';
  End;
  Assign(F, SrcName);
  FileMode := 0;
  {$I-}
  Reset(F, 1);
  {$I+}
  If IOResult <> 0 Then Fatal('fichier introuvable : ' + SrcName);
  SrcLen := FileSize(F);
  If SrcLen > MaxSrc Then Fatal('source trop grand : ' + SrcName);
  BlockRead(F, Src, SrcLen);
  Close(F);
  For K := 0 To HashSize - 1 Do Hash[K] := -1;
  NW := 0; WCLen := 0; NTop := 0; SLen := 0; NFix := 0; NIx := 0; NWarn := 0;
  GetMem(ImgB, MaxImgBytes + 16);
  ImgLen := 0; NImg := 0;
  DocTitle := '';
  ResetState;
  Parse;
  If NTop = 0 Then Fatal('aucun sujet (:h1. a :h6.) dans ' + SrcName);
  { liens }
  NUnres := 0;
  For K := 0 To NFix - 1 Do
  Begin
    FixTopic[K] := FindTarget(FixTgt[K]);
    If FixTopic[K] < 0 Then
    Begin
      LineNo := FixLine[K];
      If FixTgt[K][1] = 'R' Then Warn('lien vers res=' + Copy(FixTgt[K], 2, 10) + ' introuvable')
      Else Warn('lien vers refid=' + Copy(FixTgt[K], 2, 40) + ' introuvable');
      Inc(NUnres);
    End;
  End;
  SortWords;
  WriteDoc(Size);
  If Not Quiet Then
    WriteLn(DstName, ' : ', NTop, ' sujets, ', NSlots, ' cellules, ', NW, ' mots, ', NIx, ' entrees d''index, ',
            NFix - NUnres, ' liens, ', NImg, ' images, ', Size, ' octets', ' (', NWarn, ' avertissements).');
END.
