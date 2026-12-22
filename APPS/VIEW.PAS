{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: VIEW - visualiseur des documents en ligne d'OS/2 (.INF et
  .HLP produits par le compilateur IPF), pour Presentation Manager.
}

{ VIEW montre les documents de l'IPF (Information Presentation Facility)
  d'OS/2 : la table des matieres a gauche (arbre avec + et -), le sujet
  choisi a droite, mis en forme (paragraphes coupes a la largeur de la
  fenetre, exemples et :lines. en police fixe, styles :hp1. a :hp9.,
  marges, listes, tableaux), avec ses liens soulignes en bleu.

  Syntaxe (celle de VIEW.EXE d'OS/2) :

    VIEW [unite:][chemin]nomfich[+nomfich...] [sujet]
    VIEW /sujet
    VIEW ... /INDEX
    VIEW ... /TEST

  - nomfich sans extension prend .INF (puis .HLP) ; un nom sans unite ni
    repertoire est cherche dans le repertoire courant, puis dans chacun
    des repertoires de la variable BOOKSHELF (separes par ;), puis dans
    C:\. Un nom introuvable peut etre une variable d'environnement qui
    contient la liste des documents (SET PMREF=A.INF+B.INF ; VIEW PMREF).
  - A.INF+B.INF+... reunit plusieurs documents (8 au plus) dans la meme
    fenetre : une seule table des matieres, un seul index (trie).
  - sujet : mot cherche d'abord dans l'index (:i1. et :i2.), puis dans
    les titres, a l'egal puis au debut, sans tenir compte des majuscules
    ni des accents (VIEW CMDREF DIR, VIEW CMDREF MODE).
  - /sujet : cherche le sujet dans les documents *.INF des repertoires
    de BOOKSHELF (puis C:\) et ouvre le premier qui l'a (VIEW /MEM).
  - /INDEX : le volet de gauche s'ouvre sur l'index au lieu de la table
    des matieres (comme Options -> Index, Ctrl+I) ; le sujet demande, ou
    le premier, s'affiche a droite (VIEW PASCAL /INDEX : Pascal
    Developer, Aide -> Index).
  - /TEST : sans fenetre ; ecrit sur COM1 les documents ouverts, la
    table des matieres, le sujet demande (ou le premier) mis en page sur
    76 colonnes et ses liens, puis termine.

  Fenetre : menus Services (Rechercher... Ctrl+S, Imprimer..., Copier
  dans le fichier TEMP, Quitter F3), Options (Developper un niveau +,
  Developper la branche *, Developper tout Ctrl+*, Reduire tout -, Table
  des matieres Ctrl+C, Index Ctrl+I, Precedent Echap) et Aide
  (Utilisation, A propos). Volet de gauche : fleches, Pg.Prec/Pg.Suiv,
  Debut/Fin, Entree ouvre le sujet, fleche droite/gauche developpe ou
  reduit ; dans l'index, une lettre va a la premiere entree qui commence
  par elle. Volet de droite : fleches et pages font defiler, Tab et
  Maj+Tab passent d'un lien a l'autre (lien choisi en video inverse),
  Entree suit le lien. F6 (ou Tab dans le volet de gauche) change de
  volet. Echap revient au sujet precedent (historique de 100 sujets).
  La molette fait defiler le volet sous le pointeur.
  Rechercher : un mot ou une suite de mots, dans tous les sujets (titres
  et texte) ou dans les titres et l'index seulement ; les sujets trouves
  remplacent la table des matieres dans le volet de gauche et le mot est
  surligne en jaune dans le texte. Imprimer : le sujet affiche, la table
  des matieres ou tous les sujets, en texte sur PRN. Copier dans le
  fichier TEMP : le sujet affiche, en texte, dans TEXT.TMP du repertoire
  de la variable TEMP (ou TMP, ou C:\).

  Le format .INF / .HLP (releve sur des fichiers d'IBM ; entiers en
  petit-boutiste, B octet, W 16 bits, L 32 bits) :

  En-tete (155 octets) :
     0 'HSP' et un drapeau (01 .INF, 10h .HLP)   4 W taille de l'en-tete
     6 version (2,2 ou 2,0)        8 W nombre d'entrees de la table
    10 L table des titres (vide)  14 L sa longueur
    18 L tableau des adresses des entrees de la table (L chacune)
    22 W ressources (res=)        24 L leur table
    28 W noms (name=/id=)         30 L leur table
    34 W entrees de l'index       36 L l'index   40 L sa longueur
    54 L table de recherche (mots -> sujets)    58 L sa longueur
    62 W cellules (slots)         64 L tableau de leurs adresses
    68 L longueur du dictionnaire 72 W nombre de mots   74 L dictionnaire
    78 L images                   82 B (245, plus grand mot local)
    83 L table NLS (pays, page de codes, classes de caracteres)
    87 L sa longueur              91 L extension (0 : aucune)
   107 titre du document (48 octets, termine par 0).
  Dictionnaire : mots a la suite, chacun = B longueur (octet compris) +
    les caracteres ; les mots sont numerotes dans l'ordre.
  Entree de la table des matieres : B longueur, B drapeaux (80h a des
    enfants, 40h cachee, 20h etendue, bits 0-3 niveau 1 a 6), B nombre
    de cellules ; si etendue : 2 octets W1 W2 suivis de 5 octets si W1
    bit 0 (position), 5 si W1 bit 1 (taille), 2 si W1 bit 3 (fenetre),
    2 si W2 bit 2 (groupe) ; puis les numeros des cellules (W) et le
    titre jusqu'a la fin de l'entree.
  Cellule : B 0, L adresse du dictionnaire local, B nombre de mots
    locaux, W longueur du texte, puis le texte ; le dictionnaire local
    est une suite de W (numeros de mots du dictionnaire du document).
  Texte d'une cellule : un octet plus petit que le nombre de mots locaux
    est un mot (suivi d'une espace si l'espacement est actif) ; FA fin de
    paragraphe ; FB (sans effet) ; FC inverse l'espacement ; FD fin de
    ligne ; FE espace ; FF longueur code arguments : sequence de
    controle (longueur sans le FF). Codes : 02/11/12 marge gauche (11
    commence une ligne), 03 marge droite, 04 style (1 italique, 2 gras,
    3 gras italique, 4 souligne, 5 italique souligne, 6 gras souligne,
    0 normal : :hp1. a :hp7.), 05 lien (W sujet), 07 note (W sujet), 08
    fin de lien, 0B/0C debut/fin d'exemple (:xmp., police fixe, sans
    espacement), 0D couleur (1 bleu :hp4., 2 rouge :hp8., 3 rose :hp9.),
    0E image, 0F renvoi en ligne, 10/16/1F liens vers un programme ou un
    autre document, 13/14 couleurs du texte et du fond, 17/18 texte
    cache, 19 police, 1A/1B debut/fin de :lines. (1A : alignement), 1C
    marge gauche a la position courante (jusqu'a la fin du paragraphe).
    Au debut de chaque cellule, l'espacement est actif, sauf dans un
    exemple.
  Index : entrees de B longueur du mot, B drapeaux (2 : :i2., 40h
    global), B nombre de synonymes, W sujet, le mot, puis 4 octets par
    synonyme.
  Ressources : W numeros res= puis W sujets ; noms : W numeros de mots
    puis W sujets.

  Le fichier est lu en entier en memoire (DosAllocMem) ; le texte n'est
  jamais copie : un sujet est mis en page a la demande dans un tableau de
  lignes (caractere, attributs et numero de lien de chaque cellule de la
  grille de 8 x 16 points), redessine par GPI. Tout est en page de codes
  850 (celle des documents d'OS/2 en francais).
  Les .INF se compilent avec TOOLS\IPFC.PAS (sur l'hote) a partir d'un
  source IPF : IMAGE\VIEW\CMDREF.IPF (Reference des commandes OS2-Zero)
  et IMAGE\VIEW\VIEW.IPF (Utilisation de VIEW).

  Images (:artwork.) : la zone des images (champ 78 de l'en-tete) range
  chaque image en bitmap d'OS/2 ('bM', en-tete de 12 octets, palette de
  3 octets par couleur) suivie de ses points par blocs (W longueur, B
  compression 0 : non compressee). VIEW reserve dans le sujet les
  rangees de l'image (centree, a gauche ou a droite) et la dessine par
  GpiDrawBits ; une image plus large que le volet est reduite a sa
  largeur. Les points sont decompresses une fois (DosAllocMem) puis
  gardes. Sans fenetre (/TEST, Free Pascal), une image s'ecrit
  [image largeur x hauteur].

  Limites : les images compressees (LZW) sont remplacees par [image], les
  fenetres secondaires (:link. auto/split, vpx...) s'ouvrent dans la
  fenetre principale, les liens vers un programme (:link reftype=launch)
  ou un autre document ne sont pas suivis, la table de recherche du
  fichier n'est pas utilisee (la recherche lit les sujets), les polices
  (:font.) ne changent pas (police de PM 8 x 16).

  Le meme source se compile avec Free Pascal pour des essais sous Linux
  (sans fenetre : documents, table des matieres, index et sujets sur la
  sortie standard ; fpc -Mfpc APPS/VIEW.PAS, VIEW fichier [sujet] [/ALL]
  [/W:n]). }

Program View;

{$R-,S-,I-}

Const
  MaxDocs = 8;          { documents ouverts ensemble (A.INF+B.INF...) }
  MaxToc = 12000;       { entrees de la table des matieres (tous documents) }
  MaxDictAll = 160000;  { mots des dictionnaires (tous documents) }
  MaxIdx = 12000;       { entrees de l'index }
  MaxLines = 3000;      { lignes d'un sujet mis en page }
  MaxLW = 96;           { caracteres par ligne }
  MaxLinks = 250;       { liens d'un sujet }
  LStride = MaxLW + 3;  { octets d'une chaine de ligne dans LBuf }

Type
  PByte = ^Byte;
  TLine = String[MaxLW + 2];

Var
  Dummy : LongInt;
  { documents : taille, nom, titre, tables du fichier }
  NDocs : LongInt;
{$IFDEF OS2PC}
  DocAdr : Array[0..MaxDocs - 1] Of LongInt;
{$ELSE}
  DocPtr : Array[0..MaxDocs - 1] Of PByte;
{$ENDIF}
  DocSize : Array[0..MaxDocs - 1] Of LongInt;
  DocName : Array[0..MaxDocs - 1] Of String;
  DocTitle : Array[0..MaxDocs - 1] Of String[60];
  DNToc, DTocStart, DNRes, DResStart, DNName, DNameStart, DNIndex, DIndexStart,
  DNSlots, DSlotsStart, DNDict, DDictStart, DDictBase, DTocBase : Array[0..MaxDocs - 1] Of LongInt;
  { table des matieres globale (entrees de tous les documents a la suite) }
  NTocAll : LongInt;
  TocFlg, TocExp : Array[0..MaxToc - 1] Of Byte;
  { adresse de chaque mot des dictionnaires }
  DictTot : LongInt;
  DictOfs : Array[0..MaxDictAll - 1] Of LongInt;
  { index }
  NIdx : LongInt;
  IdxDoc : Array[0..MaxIdx - 1] Of Byte;
  IdxOfs : Array[0..MaxIdx - 1] Of LongInt;
  { sujet mis en page : texte, attributs et liens de chaque ligne }
  NLines, NLinks : LongInt;
  { trois chaines par ligne (texte, attributs, liens) rangees a plat :
    OS2PC donne 256 octets a toute chaine courte, meme String[n] ; un
    tableau de String[98] prendrait 2,3 Mo (la fenetre d'un programme
    est de 4 Mo) }
  LBuf : Array[0..3 * MaxLines * LStride - 1] Of Char;
  LinkTgt : Array[0..MaxLinks] Of LongInt;
  { images du sujet mis en page : premiere rangee, nombre de rangees,
    decalage en points, taille dessinee, document et adresse dans la
    zone des images }
  NImgs : LongInt;
  ImgLine, ImgRows, ImgX, ImgDW, ImgDH, ImgDoc, ImgOff : Array[0..63] Of LongInt;
  { images deja decompressees (document, adresse, memoire) }
  NCache : LongInt;
  CacheD, CacheOff, CacheAdr : Array[0..63] Of LongInt;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

{ ligne L du sujet mis en page : W = 0 texte, 1 attributs, 2 liens }
Procedure LSet(W, L : LongInt; S : String);
Var B, K : LongInt;
Begin
  B := (W * MaxLines + L) * LStride;
  If Length(S) > LStride - 1 Then S := Copy(S, 1, LStride - 1);
  LBuf[B] := Chr(Length(S));
  For K := 1 To Length(S) Do LBuf[B + K] := S[K];
End;

Function LGet(W, L : LongInt) : String;
Var B, K, N : LongInt; S : String;
Begin
  B := (W * MaxLines + L) * LStride;
  N := Ord(LBuf[B]);
  S := '';
  For K := 1 To N Do S := S + LBuf[B + K];
  LGet := S;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;


{$IFDEF OS2PC}
{ ================================================================== }
{ Presentation Manager : constantes et fonctions des DLL               }
{ ================================================================== }

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031; WM_INITMENU = $0033;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_SCROLLBAR = $FFFF0008;
  BS_PUSHBUTTON = 0; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  SBS_VERT = 1;
  SBM_SETSCROLLBAR = $01A0; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4; SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  MM_SETITEMATTR = $0192;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_DISABLED = $4000;
  MB_OK = 0; MB_YESNO = 4; MB_ERROR = $40; MB_INFORMATION = $30; MB_ICONQUESTION = $10;
  MB_MOVEABLE = $4000;
  MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F3 = $22; VK_F6 = $25;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_YELLOW = 6;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKPINK = 11; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13;
  CLR_BROWN = 14; CLR_PALEGRAY = 15;
  { menus }
  idServ = 100; idSearch = 101; idPrint = 102; idCopyTmp = 103; idExit = 104;
  idOpt = 110; idExp1 = 111; idExpBr = 112; idExpAll = 113; idCollapse = 114;
  idContents = 115; idIndex = 116; idPrev = 117;
  idHelpM = 120; idHelpUse = 121; idAbout = 122;
  { boites de dialogue }
  ID_OK = 1; ID_CANCEL = 2; ID_EF = 20; ID_R1 = 30; ID_R2 = 31; ID_R3 = 32;
  { fenetre : bandeaux de titre des volets, barres de defilement, rangees }
  HdrH = 20; SbW = 16; GapW = 4; RowH = 16;
  MaxHist = 100; MaxRes = 4000;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Ctl, P, Hr, Vr : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ofs, Meth, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';

Var
  NameZ, NameZ2 : Array[0..511] Of Byte;
  FindBuf : Array[0..1023] Of Byte;

Procedure MemWrB(A, V : LongInt);
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function MemRdB(A : LongInt) : LongInt;
Var Q : PByte;
Begin
  Q := Pointer(A);
  MemRdB := Q^;
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do MemWrB(A + K - 1, Ord(S[K]));
  MemWrB(A + Length(S), 0);
End;

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    C := MemRdB(A);
    While (C <> 0) And (Length(S) < 250) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := MemRdB(A);
    End;
  End;
  GetZ := S;
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  Z := LongInt(@NameZ);
End;

Function Z2(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ2), S);
  Z2 := LongInt(@NameZ2);
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

{ mot de 16 bits signe (coordonnees de la souris) }
Function S16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  S16 := V;
End;

{ console serie COM1 (mode /TEST) }
Procedure Log(S : String);
Var I, C : LongInt;
Begin
  S := S + Chr(13) + Chr(10);
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    asm
      mov dx,3FDh
      mov ecx,100000
    @w:
      in al,dx
      test al,20h
      jnz @ok
      dec ecx
      jnz @w
    @ok:
      mov dx,3F8h
      mov eax,C
      out dx,al
    end;
  End;
End;
{$ENDIF}

{ ================================================================== }
{ Lecture des fichiers .INF / .HLP                                    }
{ ================================================================== }

{ octet D du document : 0 hors du fichier (fichier tronque ou abime) }
Function RdB(D, O : LongInt) : LongInt;
{$IFDEF OS2PC}
Var Q : PByte;
{$ENDIF}
Begin
  If (O < 0) Or (O >= DocSize[D]) Then
  Begin
    RdB := 0;
    Exit;
  End;
{$IFDEF OS2PC}
  Q := Pointer(DocAdr[D] + O);
  RdB := Q^;
{$ELSE}
  RdB := (DocPtr[D] + O)^;
{$ENDIF}
End;

Function RdW(D, O : LongInt) : LongInt;
Begin
  RdW := RdB(D, O) Or (RdB(D, O + 1) Shl 8);
End;

Function RdL(D, O : LongInt) : LongInt;
Begin
  RdL := RdW(D, O) Or (RdW(D, O + 2) Shl 16);
End;

Function UpC(C : Char) : Char;
Begin
  Case Ord(C) Of
    97..122 : UpC := Chr(Ord(C) - 32);
    { lettres accentuees de la page 850 ramenees a la lettre de base }
    129, 150, 151, 163, 154 : UpC := 'U';
    130, 136, 137, 138, 144 : UpC := 'E';
    131, 132, 133, 134, 160, 142, 143, 183, 181 : UpC := 'A';
    135, 128 : UpC := 'C';
    139, 140, 141, 161 : UpC := 'I';
    147, 148, 149, 162, 153 : UpC := 'O';
    164, 165 : UpC := 'N';
  Else
    UpC := C;
  End;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpC(S[K]);
  UpStr := S;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function TrimS(S : String) : String;
Begin
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  TrimS := S;
End;

{ mot I du dictionnaire du document D }
Function DictWord(D, I : LongInt) : String;
Var O, N, K : LongInt; S : String;
Begin
  DictWord := '';
  If (I < 0) Or (I >= DNDict[D]) Then Exit;
  O := DictOfs[DDictBase[D] + I];
  N := RdB(D, O) - 1;
  S := '';
  For K := 1 To N Do S := S + Chr(RdB(D, O + K));
  DictWord := S;
End;

{ document d'une entree G de la table des matieres globale }
Function DocOf(G : LongInt) : LongInt;
Var D : LongInt;
Begin
  DocOf := 0;
  For D := 0 To NDocs - 1 Do
    If (G >= DTocBase[D]) And (G < DTocBase[D] + DNToc[D]) Then DocOf := D;
End;

{ entree G : niveau, drapeaux, nombre de cellules, adresse de la liste
  des cellules (dans le fichier) et titre }
Procedure TocInfo(G : LongInt; Var Lvl, Fl, NSl, SlP : LongInt; Var Title : String);
Var D, O, L, W1, W2, P, K : LongInt;
Begin
  D := DocOf(G);
  O := RdL(D, DTocStart[D] + 4 * (G - DTocBase[D]));
  L := RdB(D, O);
  Fl := RdB(D, O + 1);
  NSl := RdB(D, O + 2);
  Lvl := Fl And 15;
  P := O + 3;
  If (Fl And $20) <> 0 Then
  Begin
    W1 := RdB(D, P); W2 := RdB(D, P + 1);
    P := P + 2;
    If (W1 And 1) <> 0 Then P := P + 5;
    If (W1 And 2) <> 0 Then P := P + 5;
    If (W1 And 8) <> 0 Then P := P + 2;
    If (W2 And 4) <> 0 Then P := P + 2;
  End;
  SlP := P;
  Title := '';
  For K := P + 2 * NSl To O + L - 1 Do
    If Length(Title) < 250 Then Title := Title + Chr(RdB(D, K));
End;

Function TocTitle(G : LongInt) : String;
Var A, B, C, E : LongInt; T : String;
Begin
  TocInfo(G, A, B, C, E, T);
  TocTitle := T;
End;

Function TocLevel(G : LongInt) : LongInt;
Begin
  TocLevel := TocFlg[G] And 15;
End;

{ memoire du fichier D rendue }
Procedure FreeDoc(D : LongInt);
Begin
{$IFDEF OS2PC}
  If DocAdr[D] <> 0 Then Dummy := DosFreeMem(DocAdr[D]);
  DocAdr[D] := 0;
{$ELSE}
  If DocPtr[D] <> Nil Then FreeMem(DocPtr[D], DocSize[D] + 16);
  DocPtr[D] := Nil;
{$ENDIF}
  DocSize[D] := 0;
End;

{ fermer tous les documents }
Procedure UnloadAll;
Var D : LongInt;
Begin
{$IFDEF OS2PC}
  For D := 0 To NCache - 1 Do Dummy := DosFreeMem(CacheAdr[D]);
{$ENDIF}
  NCache := 0; NImgs := 0;
  For D := 0 To NDocs - 1 Do FreeDoc(D);
  NDocs := 0; NTocAll := 0; DictTot := 0; NIdx := 0;
End;

{ ouvrir le document Name (ajoute aux documents deja ouverts) ; Err :
  message si le fichier n'est pas un document IPF lisible }
Function LoadDoc(Name : String; Var Err : String) : Boolean;
Var D, Size, K, O, N, G : LongInt; T : String;
{$IFDEF OS2PC}
    H, A, Got, Adr : LongInt;
{$ELSE}
    F : File; P : PByte;
{$ENDIF}
Begin
  LoadDoc := False;
  Err := '';
  If NDocs >= MaxDocs Then
  Begin
    Err := 'Trop de documents (' + IStr(MaxDocs) + ' au plus).';
    Exit;
  End;
  D := NDocs;
{$IFDEF OS2PC}
  H := 0; A := 0;
  If DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then
  Begin
    Err := 'Le fichier est introuvable : ' + Name;
    Exit;
  End;
  Size := 0;
  Dummy := DosSetFilePtr(H, 0, 2, LongInt(@Size));
  Dummy := DosSetFilePtr(H, 0, 0, LongInt(@Got));
  If (Size < 160) Or (Size > 64000000) Then
  Begin
    Dummy := DosClose(H);
    Err := 'Ce fichier n''est pas un document IPF : ' + Name;
    Exit;
  End;
  Adr := 0;
  If DosAllocMem(LongInt(@Adr), Size + 16, $13) <> 0 Then
  Begin
    Dummy := DosClose(H);
    Err := 'M'#130'moire insuffisante pour ' + Name;
    Exit;
  End;
  Got := 0;
  If DosRead(H, Adr, Size, LongInt(@Got)) <> 0 Then Got := 0;
  Dummy := DosClose(H);
  DocAdr[D] := Adr;
  Size := Got;
{$ELSE}
  Assign(F, Name);
  FileMode := 0;
  Reset(F, 1);
  If IOResult <> 0 Then
  Begin
    Err := 'Le fichier est introuvable : ' + Name;
    Exit;
  End;
  Size := FileSize(F);
  If (Size < 160) Or (Size > 64000000) Then
  Begin
    Close(F);
    Err := 'Ce fichier n''est pas un document IPF : ' + Name;
    Exit;
  End;
  GetMem(P, Size + 16);
  BlockRead(F, P^, Size);
  Close(F);
  DocPtr[D] := P;
{$ENDIF}
  DocSize[D] := Size;
  If (RdB(D, 0) <> Ord('H')) Or (RdB(D, 1) <> Ord('S')) Or (RdW(D, 4) < 155) Then
  Begin
    Err := 'Ce fichier n''est pas un document IPF (.INF ou .HLP) : ' + Name;
    FreeDoc(D);
    Exit;
  End;
  DocName[D] := Name;
  DNToc[D] := RdW(D, 8);
  DTocStart[D] := RdL(D, 18);
  DNRes[D] := RdW(D, 22);
  DResStart[D] := RdL(D, 24);
  DNName[D] := RdW(D, 28);
  DNameStart[D] := RdL(D, 30);
  DNIndex[D] := RdW(D, 34);
  DIndexStart[D] := RdL(D, 36);
  DNSlots[D] := RdW(D, 62);
  DSlotsStart[D] := RdL(D, 64);
  DNDict[D] := RdW(D, 72);
  DDictStart[D] := RdL(D, 74);
  T := '';
  K := 107;
  While (K < 155) And (RdB(D, K) <> 0) Do
  Begin
    T := T + Chr(RdB(D, K));
    Inc(K);
  End;
  DocTitle[D] := TrimS(T);
  If (NTocAll + DNToc[D] > MaxToc) Or (DictTot + DNDict[D] > MaxDictAll) Or (NIdx + DNIndex[D] > MaxIdx) Then
  Begin
    Err := 'Document trop grand : ' + Name;
    FreeDoc(D);
    Exit;
  End;
  { dictionnaire : adresse de chaque mot }
  DDictBase[D] := DictTot;
  O := DDictStart[D];
  For K := 0 To DNDict[D] - 1 Do
  Begin
    DictOfs[DictTot + K] := O;
    N := RdB(D, O);
    If N < 1 Then N := 1;
    O := O + N;
  End;
  DictTot := DictTot + DNDict[D];
  { table des matieres }
  DTocBase[D] := NTocAll;
  For K := 0 To DNToc[D] - 1 Do
  Begin
    G := NTocAll + K;
    O := RdL(D, DTocStart[D] + 4 * K);
    TocFlg[G] := RdB(D, O + 1);
    TocExp[G] := 0;
  End;
  NTocAll := NTocAll + DNToc[D];
  { index }
  O := DIndexStart[D];
  For K := 0 To DNIndex[D] - 1 Do
  Begin
    IdxDoc[NIdx] := D;
    IdxOfs[NIdx] := O;
    Inc(NIdx);
    O := O + 5 + RdB(D, O) + 4 * RdB(D, O + 2);
  End;
  NDocs := D + 1;
  LoadDoc := True;
End;

{ entree I de l'index : mot, niveau (1 ou 2), entree de la table }
Procedure IdxInfo(I : LongInt; Var W : String; Var Lvl, G : LongInt);
Var D, O, K, N : LongInt;
Begin
  D := IdxDoc[I]; O := IdxOfs[I];
  N := RdB(D, O);
  W := '';
  For K := 0 To N - 1 Do W := W + Chr(RdB(D, O + 5 + K));
  If (RdB(D, O + 1) And 2) <> 0 Then Lvl := 2 Else Lvl := 1;
  G := RdW(D, O + 3);
  If G >= DNToc[D] Then G := -1 Else G := G + DTocBase[D];
End;

{ entree de la table d'un numero de ressource (res=) du document D }
Function ResToToc(D, R : LongInt) : LongInt;
Var K : LongInt;
Begin
  ResToToc := -1;
  For K := 0 To DNRes[D] - 1 Do
    If RdW(D, DResStart[D] + 2 * K) = R Then
    Begin
      ResToToc := DTocBase[D] + RdW(D, DResStart[D] + 2 * DNRes[D] + 2 * K);
      Exit;
    End;
End;

{ ================================================================== }
{ Mise en page d'un sujet : lignes de cellules de 8 x 16 points        }
{ ================================================================== }

{ attributs d'une cellule : bits 0-3 couleur (0 normale, 1 bleu :hp4,
  2 rouge :hp8, 3 rose :hp9, 4 vert, 5 cyan, 6 jaune, 7 gris, 8 image),
  bit 4 gras, bit 5 italique, bit 6 souligne }
Const
  AT_BOLD = $10; AT_ITAL = $20; AT_UNDER = $40;

Var
  LyW, LyX, LyLM, LyRM, LyLMBase, LyMono, LyAttr, LyCol, LyLink, LyAlign : LongInt;
  LySpacing, LyHidden, LyNeedBlank, LyLmTmp : Boolean;
  LyCur, LyCurA, LyCurL : String;

Procedure LyFlush;
Var N, K : LongInt;
Begin
  If NLines >= MaxLines Then Exit;
  { :lines align=right (2) ou center (4) }
  If (LyMono = 2) And ((LyAlign = 2) Or (LyAlign = 4)) And (LyCur <> '') Then
  Begin
    While (LyCur <> '') And (LyCur[Length(LyCur)] = ' ') Do
    Begin
      Delete(LyCur, Length(LyCur), 1); Delete(LyCurA, Length(LyCurA), 1); Delete(LyCurL, Length(LyCurL), 1);
    End;
    N := 0;
    While (N < Length(LyCur)) And (LyCur[N + 1] = ' ') Do Inc(N);
    LyCur := Copy(LyCur, N + 1, 255); LyCurA := Copy(LyCurA, N + 1, 255); LyCurL := Copy(LyCurL, N + 1, 255);
    N := LyW - LyRM - Length(LyCur);
    If LyAlign = 4 Then N := N Div 2;
    For K := 1 To N Do
    Begin
      LyCur := ' ' + LyCur; LyCurA := #1 + LyCurA; LyCurL := #1 + LyCurL;
    End;
  End;
  LSet(0, NLines, LyCur); LSet(1, NLines, LyCurA); LSet(2, NLines, LyCurL);
  Inc(NLines);
  LyCur := ''; LyCurA := ''; LyCurL := '';
  LyX := 0;
End;

Procedure LyBlankIfNeeded;
Begin
  If LyNeedBlank Then
  Begin
    LyNeedBlank := False;
    If (NLines > 0) And (LGet(0, NLines - 1) <> '') Then LyFlush;
  End;
End;

Procedure LyChar(C : Char; A : LongInt);
Begin
  If LyHidden Then Exit;
  LyBlankIfNeeded;
  If LyX >= LyW Then LyFlush;
  While LyX < LyLM Do
  Begin
    LyCur := LyCur + ' '; LyCurA := LyCurA + #1; LyCurL := LyCurL + #1;
    Inc(LyX);
  End;
  If (C = ' ') And (LyX >= LyW) Then Exit;
  LyCur := LyCur + C;
  { attribut et lien + 1 : jamais de #0 dans une chaine (OS2PC) }
  LyCurA := LyCurA + Chr(A + 1);
  LyCurL := LyCurL + Chr(LyLink + 1);
  Inc(LyX);
End;

Function LyAttrNow : LongInt;
Begin
  LyAttrNow := LyAttr Or LyCol;
End;

Procedure LyWord(S : String);
Var K, Room : LongInt;
Begin
  If LyHidden Or (S = '') Then Exit;
  If LyMono = 0 Then
  Begin
    Room := LyW - LyRM;
    If Room < LyLM + 8 Then Room := LyLM + 8;
    If Room > LyW Then Room := LyW;
    If (LyX > LyLM) And (LyX + Length(S) > Room) Then LyFlush;
    For K := 1 To Length(S) Do
    Begin
      If LyX >= Room Then LyFlush;
      LyChar(S[K], LyAttrNow);
    End;
    If LySpacing And (LyX < Room) Then LyChar(' ', LyAttrNow);
  End
  Else
  Begin
    For K := 1 To Length(S) Do LyChar(S[K], LyAttrNow);
    If LySpacing Then LyChar(' ', LyAttrNow);
  End;
End;

Procedure LyNewLine;
Begin
  If (LyX > 0) Or (LyCur <> '') Then LyFlush;
End;

{ adresse de l'image Off du document D dans le fichier (0 : aucune) }
Function ImgAt(D, Off : LongInt) : LongInt;
Var B : LongInt;
Begin
  ImgAt := 0;
  B := RdL(D, 78);
  If (B <= 0) Or (Off < 0) Then Exit;
  If (RdB(D, B + Off) <> Ord('b')) Or (RdB(D, B + Off + 1) <> Ord('M')) Or (RdL(D, B + Off + 14) <> 12) Then Exit;
  ImgAt := B + Off;
End;

{ image dans le sujet : sa place (rangees reservees) }
Procedure LyImage(D, Fl, Off : LongInt);
Var A, Cx, Cy, Avail, DW, DH, K, X : LongInt;
Begin
  LyNewLine;
  A := ImgAt(D, Off);
  If (A = 0) Or (NImgs >= 64) Or LyHidden Then
  Begin
    If Not LyHidden Then
    Begin
      LyWord('[image]');
      LyNewLine;
    End;
    Exit;
  End;
  Cx := RdW(D, A + 18); Cy := RdW(D, A + 20);
  If (Cx <= 0) Or (Cy <= 0) Then Exit;
  LyBlankIfNeeded;
  Avail := (LyW - LyLM) * 8;
  If Avail < 64 Then Avail := 64;
  DW := Cx; DH := Cy;
  If DW > Avail Then
  Begin
    DW := Avail;
    DH := (Cy * Avail) Div Cx;
    If DH < 1 Then DH := 1;
  End;
  If (Fl And 4) <> 0 Then X := (LyW * 8 - DW) Div 2
  Else If (Fl And 1) <> 0 Then X := LyW * 8 - DW
  Else X := LyLM * 8;
  If X < 0 Then X := 0;
  ImgLine[NImgs] := NLines; ImgRows[NImgs] := (DH + 15) Div 16;
  ImgX[NImgs] := X; ImgDW[NImgs] := DW; ImgDH[NImgs] := DH;
  ImgDoc[NImgs] := D; ImgOff[NImgs] := Off;
  Inc(NImgs);
  For K := 1 To (DH + 15) Div 16 Do
  Begin
    LyCur := ''; LyCurA := ''; LyCurL := '';
    LyFlush;
  End;
  LyNeedBlank := True;
End;

{ numero de l'image qui commence a la ligne L (-1 : aucune) }
Function ImgOfLine(L : LongInt) : LongInt;
Var K : LongInt;
Begin
  ImgOfLine := -1;
  For K := 0 To NImgs - 1 Do
    If ImgLine[K] = L Then
    Begin
      ImgOfLine := K;
      Exit;
    End;
End;

{ texte d'une ligne pour une sortie sans fenetre (/TEST, impression) }
Function LineText(L : LongInt) : String;
Var K, A : LongInt;
Begin
  K := ImgOfLine(L);
  If K >= 0 Then
  Begin
    A := ImgAt(ImgDoc[K], ImgOff[K]);
    LineText := '[image ' + IStr(RdW(ImgDoc[K], A + 18)) + ' x ' + IStr(RdW(ImgDoc[K], A + 20)) + ']';
  End
  Else LineText := LGet(0, L);
End;

{ mettre en page le sujet G a la largeur W (caracteres) }
Procedure Layout(G, W : LongInt);
Var D, Lvl, Fl, NSl, SlP, S, SO, LD, NL, NT, P, B, EL, EC, A1, T, K, MinLn : LongInt;
    Title : String;
Begin
  NLines := 0; NLinks := 0; NImgs := 0;
  If (G < 0) Or (G >= NTocAll) Then Exit;
  If W < 20 Then W := 20;
  If W > MaxLW Then W := MaxLW;
  LyW := W; LyX := 0; LyLM := 0; LyRM := 0; LyLMBase := 0; LyMono := 0; LyAttr := 0; LyCol := 0; LyLink := 0;
  LyAlign := 1;
  LySpacing := True; LyHidden := False; LyNeedBlank := False; LyLmTmp := False;
  LyCur := ''; LyCurA := ''; LyCurL := '';
  D := DocOf(G);
  TocInfo(G, Lvl, Fl, NSl, SlP, Title);
  For S := 0 To NSl - 1 Do
  Begin
    K := RdW(D, SlP + 2 * S);
    If K >= DNSlots[D] Then Continue;
    SO := RdL(D, DSlotsStart[D] + 4 * K);
    LD := RdL(D, SO + 1);
    NL := RdB(D, SO + 5);
    NT := RdW(D, SO + 6);
    P := SO + 8;
    LySpacing := LyMono <> 1;
    While P < SO + 8 + NT Do
    Begin
      B := RdB(D, P);
      If B < NL Then
        LyWord(DictWord(D, RdW(D, LD + 2 * B)))
      Else
        Case B Of
          $FA :
            Begin
              LyNewLine;
              If LyLmTmp Then
              Begin
                LyLM := LyLMBase;
                LyLmTmp := False;
              End;
              If NLines > 0 Then LyNeedBlank := True;
              LySpacing := LyMono <> 1;
            End;
          $FB : ;
          $FC : LySpacing := Not LySpacing;
          $FD :
            Begin
              If LyMono <> 0 Then
              Begin
                LyBlankIfNeeded;
                LyFlush;
              End
              Else LyNewLine;
              LySpacing := LyMono <> 1;
            End;
          $FE : LyChar(' ', LyAttrNow);
          $FF :
            Begin
              EL := RdB(D, P + 1);
              EC := RdB(D, P + 2);
              A1 := RdB(D, P + 3);
              Case EC Of
                $02, $11, $12 :
                  Begin
                    If EC = $11 Then LyNewLine;
                    If A1 > LyW - 12 Then A1 := LyW - 12;
                    If A1 < 0 Then A1 := 0;
                    LyLM := A1; LyLMBase := A1; LyLmTmp := False;
                  End;
                $03 :
                  Begin
                    LyRM := A1 - 1;
                    If LyRM < 0 Then LyRM := 0;
                    If LyRM > LyW Div 2 Then LyRM := LyW Div 2;
                  End;
                $04 :
                  Case A1 Of
                    1 : LyAttr := AT_ITAL;
                    2 : LyAttr := AT_BOLD;
                    3 : LyAttr := AT_BOLD Or AT_ITAL;
                    4 : LyAttr := AT_UNDER;
                    5 : LyAttr := AT_ITAL Or AT_UNDER;
                    6 : LyAttr := AT_BOLD Or AT_UNDER;
                  Else
                    LyAttr := 0;
                  End;
                $05, $07 :
                  Begin
                    T := RdW(D, P + 3);
                    If NLinks < MaxLinks Then
                    Begin
                      Inc(NLinks);
                      If T < DNToc[D] Then LinkTgt[NLinks] := DTocBase[D] + T Else LinkTgt[NLinks] := -1;
                      LyLink := NLinks;
                    End;
                  End;
                $10, $16, $1F :
                  If NLinks < MaxLinks Then
                  Begin
                    Inc(NLinks);
                    LinkTgt[NLinks] := -1;
                    LyLink := NLinks;
                  End;
                $08 : LyLink := 0;
                $0B :
                  Begin
                    LyNewLine;
                    If NLines > 0 Then LyNeedBlank := True;
                    LyMono := 1; LySpacing := False;
                  End;
                $0C :
                  Begin
                    LyNewLine;
                    LyNeedBlank := True;
                    LyMono := 0; LySpacing := True;
                  End;
                $0D :
                  If (A1 >= 1) And (A1 <= 3) Then LyCol := A1 Else LyCol := 0;
                $13 :
                  If (A1 >= 1) And (A1 <= 7) Then LyCol := A1 Else LyCol := 0;
                $0E :
                  If EL >= 7 Then LyImage(D, A1, RdL(D, P + 4))
                  Else
                  Begin
                    LyNewLine;
                    LyWord('[image]');
                    LyNewLine;
                  End;
                $0F :
                  If EL >= 5 Then
                  Begin
                    T := RdW(D, P + 4);
                    If T < DNToc[D] Then LyWord(TocTitle(DTocBase[D] + T));
                  End;
                $17 : LyHidden := True;
                $18 : LyHidden := False;
                $1A :
                  Begin
                    LyNewLine;
                    LyMono := 2; LySpacing := True;
                    If EL >= 3 Then LyAlign := A1 Else LyAlign := 1;
                  End;
                $1B :
                  Begin
                    LyNewLine;
                    LyMono := 0; LySpacing := True;
                  End;
                $1C :
                  Begin
                    If Not LyLmTmp Then LyLMBase := LyLM;
                    LyLmTmp := True;
                    If LyX < LyW - 12 Then LyLM := LyX;
                  End;
              End;
              If EL < 1 Then EL := 1;
              P := P + EL;
            End;
        End;
      Inc(P);
    End;
  End;
  LyNewLine;
  { les rangees d'une image en fin de sujet restent }
  MinLn := 0;
  For K := 0 To NImgs - 1 Do MinLn := MaxL(MinLn, ImgLine[K] + ImgRows[K]);
  While (NLines > MinLn) And (LGet(0, NLines - 1) = '') Do Dec(NLines);
End;

{ texte d'un sujet ramene en majuscules sans accents (recherche) : vrai
  s'il contient Pat }
Function TopicHas(G : LongInt; Pat : String) : Boolean;
Var K : LongInt;
Begin
  TopicHas := False;
  If Pat = '' Then Exit;
  Pat := UpStr(Pat);
  If Pos(Pat, UpStr(TocTitle(G))) > 0 Then
  Begin
    TopicHas := True;
    Exit;
  End;
  Layout(G, 200);
  For K := 0 To NLines - 1 Do
    If Pos(Pat, UpStr(LGet(0, K))) > 0 Then
    Begin
      TopicHas := True;
      Exit;
    End;
  { mot coupe en fin de ligne : lignes jointes deux a deux }
  For K := 0 To NLines - 2 Do
    If Pos(Pat, UpStr(Copy(LGet(0, K), MaxL(1, Length(LGet(0, K)) - 60), 61) + Copy(LGet(0, K + 1), 1, 60))) > 0 Then
    Begin
      TopicHas := True;
      Exit;
    End;
End;

{ sujet d'un nom (VIEW fichier sujet) : entree de l'index egale, puis
  titre egal, puis debut d'entree ou de titre ; -1 si aucun }
Function FindTopic(Sujet : String) : LongInt;
Var I, Lvl, G, Pass : LongInt; W, U : String;
Begin
  FindTopic := -1;
  U := UpStr(TrimS(Sujet));
  If U = '' Then Exit;
  For Pass := 1 To 4 Do
  Begin
    For I := 0 To NIdx - 1 Do
    Begin
      IdxInfo(I, W, Lvl, G);
      W := UpStr(W);
      If (G >= 0) And (((Pass = 1) And (W = U)) Or ((Pass = 3) And (Copy(W, 1, Length(U)) = U))) Then
      Begin
        FindTopic := G;
        Exit;
      End;
    End;
    For G := 0 To NTocAll - 1 Do
    Begin
      W := UpStr(TrimS(TocTitle(G)));
      If ((Pass = 2) And (W = U)) Or ((Pass = 4) And (Copy(W, 1, Length(U)) = U)) Then
      Begin
        FindTopic := G;
        Exit;
      End;
    End;
  End;
End;

{$IFDEF OS2PC}
{ ================================================================== }
{ Fenetre de VIEW (Presentation Manager)                               }
{ ================================================================== }

Var
  Hab, Hmq, Frame, Client, MenuHw, SbL, SbR : LongInt;
  MenuT : Array[0..1023] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  BigBuf : Array[0..2047] Of Byte;
  BigLen : LongInt;
  CliW, CliH, SplitX, MouseX : LongInt;
  { volet de gauche : 0 table des matieres, 1 index, 2 resultats de la
    recherche ; LItem : entree de la table (0, 2) ou de l'index (1) }
  LMode, LCount, LTop, LSel : LongInt;
  LItem : Array[0..MaxToc - 1] Of LongInt;
  IdxOrd : Array[0..MaxIdx - 1] Of LongInt;
  IdxKeyB : Array[0..MaxIdx * 24 - 1] Of Char;  { cles de tri (23 car.) }
  IdxReady : Boolean;
  NRes : LongInt;
  ResG : Array[0..MaxRes - 1] Of LongInt;
  SearchPat : String;
  SearchAll : Boolean;
  { volet de droite : sujet Cur mis en page sur LayW colonnes }
  Cur, TopLine, SelLink, LayW : LongInt;
  FocusR : Boolean;
  Hist : Array[0..MaxHist - 1] Of LongInt;
  NHist : LongInt;
  { boites de dialogue }
  DlgEnd, DlgFr, DlgCl, DlgEf, DlgR1, DlgR2, DlgR3 : LongInt;
  DlgText : String;

{ --------------------------------------------------------- utilitaires }

Function GetEnvS(N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

Function CurDir : String;
Var D, Lg, N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  D := 0; Lg := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Lg));
  If (D < 1) Or (D > 26) Then D := 3;
  N := 250; B[0] := 0;
  Dummy := DosQueryCurrentDir(0, LongInt(@B), LongInt(@N));
  S := Chr(Ord('A') + D - 1) + ':\' + GetZ(LongInt(@B));
  If S[Length(S)] <> '\' Then S := S + '\';
  CurDir := S;
End;

Function FileOk(Path : String) : Boolean;
Var H, A : LongInt;
Begin
  FileOk := False;
  H := 0; A := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  Dummy := DosClose(H);
  FileOk := True;
End;

Function HasExt(S : String) : Boolean;
Var K : LongInt;
Begin
  HasExt := False;
  For K := Length(S) DownTo 1 Do
  Begin
    If (S[K] = '\') Or (S[K] = ':') Then Exit;
    If S[K] = '.' Then
    Begin
      HasExt := True;
      Exit;
    End;
  End;
End;

Function Slash(D : String) : String;
Begin
  If (D <> '') And (D[Length(D)] <> '\') Then D := D + '\';
  Slash := D;
End;

{ repertoires de BOOKSHELF (separes par ;), puis C:\ }
Function ShelfCount : LongInt;
Var S : String; N, K : LongInt;
Begin
  S := GetEnvS('BOOKSHELF');
  N := 0;
  If S <> '' Then
  Begin
    N := 1;
    For K := 1 To Length(S) Do If S[K] = ';' Then Inc(N);
  End;
  ShelfCount := N + 1;
End;

Function ShelfDir(I : LongInt) : String;
Var S, R : String; N, K : LongInt;
Begin
  S := GetEnvS('BOOKSHELF') + ';';
  N := 0; R := '';
  ShelfDir := 'C:\';
  For K := 1 To Length(S) Do
    If S[K] = ';' Then
    Begin
      If N = I Then
      Begin
        If TrimS(R) <> '' Then ShelfDir := Slash(TrimS(R));
        Exit;
      End;
      Inc(N);
      R := '';
    End
    Else R := R + S[K];
End;

{ nom complet d'un document : extension .INF par defaut ; cherche dans
  le repertoire courant, puis BOOKSHELF, puis C:\ }
Function FindDoc(Name : String) : String;
Var K : LongInt;
Begin
  FindDoc := '';
  Name := TrimS(Name);
  If Name = '' Then Exit;
  If (Pos('\', Name) > 0) Or (Pos(':', Name) > 0) Then
  Begin
    If HasExt(Name) Then
    Begin
      If FileOk(Name) Then FindDoc := Name;
    End
    Else If FileOk(Name + '.INF') Then FindDoc := Name + '.INF'
    Else If FileOk(Name + '.HLP') Then FindDoc := Name + '.HLP';
    Exit;
  End;
  If Not HasExt(Name) Then Name := Name + '.INF';
  If FileOk(CurDir + Name) Then
  Begin
    FindDoc := CurDir + Name;
    Exit;
  End;
  For K := 0 To ShelfCount - 1 Do
    If FileOk(ShelfDir(K) + Name) Then
    Begin
      FindDoc := ShelfDir(K) + Name;
      Exit;
    End;
End;

{ texte long d'une boite de message (au-dela de 255 caracteres) }
Procedure BigClr;
Begin
  BigLen := 0;
  BigBuf[0] := 0;
End;

Procedure BigAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If BigLen < SizeOf(BigBuf) - 2 Then
    Begin
      If S[K] = '|' Then BigBuf[BigLen] := 10 Else BigBuf[BigLen] := Ord(S[K]);
      Inc(BigLen);
    End;
  BigBuf[BigLen] := 0;
End;

Function MsgBox(T : String; Fl : LongInt) : LongInt;
Begin
  BigClr;
  BigAdd(T);
  MsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@BigBuf), Z2('Visualiseur d''aide'), 0, Fl Or MB_MOVEABLE);
End;

{ ------------------------------------------------------ fichiers texte }

Function OutOpen(Name : String; Var H : LongInt) : Boolean;
Var A : LongInt;
Begin
  H := 0; A := 0;
  OutOpen := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0;
End;

Procedure OutLine(H : LongInt; S : String);
Var N : LongInt;
Begin
  S := S + Chr(13) + Chr(10);
  N := 0;
  Dummy := DosWrite(H, LongInt(@S[1]), Length(S), LongInt(@N));
End;

{ sujet G mis en page sur 78 colonnes, ecrit dans le fichier H }
Procedure OutTopic(H, G : LongInt);
Var K : LongInt; S : String;
Begin
  S := TrimS(TocTitle(G));
  OutLine(H, S);
  S := '';
  For K := 1 To MinL(78, Length(TrimS(TocTitle(G)))) Do S := S + '-';
  OutLine(H, S);
  OutLine(H, '');
  Layout(G, 78);
  For K := 0 To NLines - 1 Do OutLine(H, LineText(K));
  OutLine(H, '');
End;

{ ------------------------------------------------------------- volets }

Function ListRows : LongInt;
Begin
  ListRows := MaxL(1, (CliH - HdrH) Div RowH);
End;

Function RightX : LongInt;
Begin
  RightX := SplitX + GapW;
End;

Function RightCols : LongInt;
Begin
  RightCols := MinL(MaxLW, MaxL(20, (CliW - RightX - SbW - 8) Div 8));
End;

Procedure LayoutCur;
Begin
  LayW := RightCols;
  If Cur >= 0 Then Layout(Cur, LayW) Else NLines := 0;
End;

Procedure SbSet(Sb, Pos, Max, Vis : LongInt);
Begin
  If Sb = 0 Then Exit;
  Dummy := WinSendMsg(Sb, SBM_SETSCROLLBAR, Pos, Max Shl 16);
  Dummy := WinSendMsg(Sb, SBM_SETTHUMBSIZE, MaxL(1, Vis) Or ((Max + Vis) Shl 16), 0);
End;

Procedure ClampAll;
Begin
  If LSel >= LCount Then LSel := LCount - 1;
  If LSel < 0 Then LSel := 0;
  If LTop > LCount - ListRows Then LTop := LCount - ListRows;
  If LTop < 0 Then LTop := 0;
  If TopLine > NLines - ListRows Then TopLine := NLines - ListRows;
  If TopLine < 0 Then TopLine := 0;
End;

Procedure UpdateSb;
Begin
  ClampAll;
  SbSet(SbL, LTop, MaxL(0, LCount - ListRows), ListRows);
  SbSet(SbR, TopLine, MaxL(0, NLines - ListRows), ListRows);
End;

Procedure Redraw;
Begin
  UpdateSb;
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure PlaceBars;
Begin
  If SbL <> 0 Then
    Dummy := WinSetWindowPos(SbL, HWND_TOP, SplitX - SbW, 0, SbW, MaxL(1, CliH - HdrH), SWP_SIZE Or SWP_MOVE Or SWP_SHOW);
  If SbR <> 0 Then
    Dummy := WinSetWindowPos(SbR, HWND_TOP, CliW - SbW, 0, SbW, MaxL(1, CliH - HdrH), SWP_SIZE Or SWP_MOVE Or SWP_SHOW);
End;

Procedure SetTitle;
Var S : String;
Begin
  S := DocTitle[0];
  If S = '' Then S := DocName[0];
  If Frame <> 0 Then Dummy := WinSetWindowText(Frame, Z(S));
End;

{ ------------------------------------------------ table des matieres }

{ entrees visibles : niveau 1, puis les enfants des entrees developpees }
Procedure BuildToc;
Var G, L, K : LongInt; Open : Array[0..16] Of Boolean; Vis : Boolean;
Begin
  LCount := 0;
  For K := 0 To 16 Do Open[K] := False;
  For G := 0 To NTocAll - 1 Do
  Begin
    L := TocLevel(G);
    If L < 1 Then L := 1;
    If L > 15 Then L := 15;
    If (G > 0) And (DocOf(G) <> DocOf(G - 1)) Then
      For K := 0 To 16 Do Open[K] := False;
    Vis := (L = 1) Or Open[L - 1];
    If (TocFlg[G] And $40) <> 0 Then Vis := False;
    If Vis And (LCount < MaxToc) Then
    Begin
      LItem[LCount] := G;
      Inc(LCount);
    End;
    Open[L] := Vis And (TocExp[G] <> 0);
    For K := L + 1 To 16 Do Open[K] := False;
  End;
End;

Procedure IdxKeySet(I : LongInt; S : String);
Var K : LongInt;
Begin
  IdxKeyB[I * 24] := Chr(Length(S));
  For K := 1 To Length(S) Do IdxKeyB[I * 24 + K] := S[K];
End;

Function IdxKeyGet(I : LongInt) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 1 To Ord(IdxKeyB[I * 24]) Do S := S + IdxKeyB[I * 24 + K];
  IdxKeyGet := S;
End;

Procedure SortIdx;
Var I, J, Gap, T, Lvl, G : LongInt; W : String;
Begin
  For I := 0 To NIdx - 1 Do
  Begin
    IdxOrd[I] := I;
    IdxInfo(I, W, Lvl, G);
    If NDocs > 1 Then IdxKeySet(I, Copy(UpStr(W), 1, 23));
  End;
  { les index d'un seul document sont deja tries par IPFC (et les i2
    suivent leur i1) : on ne trie que les index de plusieurs documents }
  If NDocs > 1 Then
  Begin
    Gap := NIdx Div 2;
    While Gap > 0 Do
    Begin
      For I := Gap To NIdx - 1 Do
      Begin
        J := I;
        While (J >= Gap) And (IdxKeyGet(IdxOrd[J - Gap]) > IdxKeyGet(IdxOrd[J])) Do
        Begin
          T := IdxOrd[J]; IdxOrd[J] := IdxOrd[J - Gap]; IdxOrd[J - Gap] := T;
          J := J - Gap;
        End;
      End;
      Gap := Gap Div 2;
    End;
  End;
  IdxReady := True;
End;

Procedure BuildList;
Var K : LongInt;
Begin
  Case LMode Of
    0 : BuildToc;
    1 :
      Begin
        If Not IdxReady Then SortIdx;
        LCount := MinL(NIdx, MaxToc);
        For K := 0 To LCount - 1 Do LItem[K] := IdxOrd[K];
      End;
    2 :
      Begin
        LCount := MinL(NRes, MaxToc);
        For K := 0 To LCount - 1 Do LItem[K] := ResG[K];
      End;
  End;
End;

{ sujet de la rangee I du volet de gauche }
Function ItemTopic(I : LongInt) : LongInt;
Var W : String; Lvl, G : LongInt;
Begin
  ItemTopic := -1;
  If (I < 0) Or (I >= LCount) Then Exit;
  If LMode = 1 Then
  Begin
    IdxInfo(LItem[I], W, Lvl, G);
    ItemTopic := G;
  End
  Else ItemTopic := LItem[I];
End;

Procedure ShowSel;
Begin
  If LSel < LTop Then LTop := LSel;
  If LSel >= LTop + ListRows Then LTop := LSel - ListRows + 1;
End;

Procedure SelectTopic(G : LongInt);
Var K : LongInt;
Begin
  For K := 0 To LCount - 1 Do
    If ItemTopic(K) = G Then
    Begin
      LSel := K;
      ShowSel;
      Exit;
    End;
End;

{ developper les parents de G }
Procedure ExpandTo(G : LongInt);
Var K, L, B : LongInt;
Begin
  If (G < 0) Or (G >= NTocAll) Then Exit;
  L := TocLevel(G);
  B := DTocBase[DocOf(G)];
  K := G - 1;
  While (K >= B) And (L > 1) Do
  Begin
    If TocLevel(K) < L Then
    Begin
      TocExp[K] := 1;
      L := TocLevel(K);
    End;
    Dec(K);
  End;
End;

{ fin de la branche de G (premiere entree suivante de niveau <= ) }
Function BranchEnd(G : LongInt) : LongInt;
Var K, L, D : LongInt;
Begin
  L := TocLevel(G); D := DocOf(G);
  K := G + 1;
  While (K < DTocBase[D] + DNToc[D]) And (TocLevel(K) > L) Do Inc(K);
  BranchEnd := K;
End;

{ ------------------------------------------------------------- sujets }

Procedure ShowTopic(G : LongInt; AddHist : Boolean);
Var K : LongInt;
Begin
  If (G < 0) Or (G >= NTocAll) Then Exit;
  If AddHist And (Cur >= 0) And (Cur <> G) Then
  Begin
    If NHist >= MaxHist Then
    Begin
      For K := 1 To MaxHist - 1 Do Hist[K - 1] := Hist[K];
      NHist := MaxHist - 1;
    End;
    Hist[NHist] := Cur;
    Inc(NHist);
  End;
  Cur := G;
  LayoutCur;
  TopLine := 0; SelLink := 0;
  If LMode = 0 Then
  Begin
    ExpandTo(G);
    BuildToc;
  End;
  SelectTopic(G);
  Redraw;
End;

Procedure GoBack;
Begin
  If NHist <= 0 Then Exit;
  Dec(NHist);
  ShowTopic(Hist[NHist], False);
End;

Procedure SetMode(M : LongInt);
Begin
  If (M = 1) And (NIdx = 0) Then
  Begin
    Dummy := MsgBox('Ce document n''a pas d''index.', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If (M = 2) And (NRes = 0) Then Exit;
  LMode := M;
  BuildList;
  LSel := 0; LTop := 0;
  SelectTopic(Cur);
  FocusR := False;  { la table, l'index ou les resultats prennent le clavier }
  Redraw;
End;

Procedure OpenRow(I : LongInt);
Var G : LongInt;
Begin
  G := ItemTopic(I);
  If G < 0 Then Exit;
  LSel := I;
  ShowTopic(G, True);
End;

Procedure ToggleRow(I : LongInt);
Var G : LongInt;
Begin
  If (LMode <> 0) Or (I < 0) Or (I >= LCount) Then Exit;
  G := LItem[I];
  If (TocFlg[G] And $80) = 0 Then Exit;
  TocExp[G] := 1 - TocExp[G];
  BuildToc;
  SelectTopic(G);
  Redraw;
End;

{ Options : developper un niveau, la branche, tout ; reduire tout }
Procedure Expand(How : LongInt);
Var G, K, E : LongInt;
Begin
  If LMode <> 0 Then SetMode(0);
  If (LSel >= 0) And (LSel < LCount) Then G := LItem[LSel] Else G := -1;
  Case How Of
    1 : If G >= 0 Then TocExp[G] := 1;
    2 : If G >= 0 Then
        Begin
          E := BranchEnd(G);
          For K := G To E - 1 Do TocExp[K] := 1;
        End;
    3 : For K := 0 To NTocAll - 1 Do TocExp[K] := 1;
    4 : For K := 0 To NTocAll - 1 Do TocExp[K] := 0;
  End;
  BuildToc;
  If G >= 0 Then
  Begin
    { apres Reduire tout : l'ancetre de niveau 1 }
    While (G > 0) And (TocLevel(G) > 1) And (How = 4) Do Dec(G);
    SelectTopic(G);
  End;
  Redraw;
End;

{ lien suivant (Dir 1) ou precedent (-1) du sujet affiche }
Procedure NextLink(Dir : LongInt);
Var L, C : LongInt; SL : String;
Begin
  If NLinks = 0 Then Exit;
  SelLink := SelLink + Dir;
  If SelLink > NLinks Then SelLink := 1;
  If SelLink < 1 Then SelLink := NLinks;
  { ligne du lien : le rendre visible }
  For L := 0 To NLines - 1 Do
  Begin
    SL := LGet(2, L);
    For C := 1 To Length(SL) Do
      If Ord(SL[C]) - 1 = SelLink Then
      Begin
        If L < TopLine Then TopLine := L;
        If L >= TopLine + ListRows Then TopLine := L - ListRows + 1;
        Redraw;
        Exit;
      End;
  End;
  Redraw;
End;

Procedure FollowLink(N : LongInt);
Begin
  If (N < 1) Or (N > NLinks) Then Exit;
  If LinkTgt[N] < 0 Then
    Dummy := MsgBox('Ce lien m'#138'ne vers un autre document ou un programme :|il n''est pas pris en charge par VIEW.',
                    MB_OK Or MB_INFORMATION)
  Else ShowTopic(LinkTgt[N], True);
End;

{ ----------------------------------------------- boites de dialogue }

Function DlgOpen(Cls, Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z(Cls), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2);
  Y := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Function DlgRun(Focus : LongInt) : LongInt;
Begin
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
  DlgEnd := 0;
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0;
End;

Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(DlgCl, Cls, Txt, Style Or WS_VISIBLE, X, Y, W, H, DlgCl, HWND_TOP, Id, 0, 0);
End;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  N := WinQueryWindowText(H, 250, LongInt(@B));
  S := '';
  While (Length(S) < N) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

Function Checked(H : LongInt) : Boolean;
Begin
  Checked := WinSendMsg(H, BM_QUERYCHECK, 0, 0) <> 0;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Fl, Vk : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_OK Then
      Begin
        If DlgEf <> 0 Then DlgText := CtlText(DlgEf);
        DlgEnd := ID_OK;
      End
      Else If Lo16(Mp1) = ID_CANCEL Then DlgEnd := ID_CANCEL;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          Dummy := WinPostMsg(H, WM_COMMAND, ID_OK, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then DlgEnd := ID_CANCEL
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function Radio(Txt : String; Y, Id : LongInt; First, On : Boolean) : LongInt;
Var St, Hw : LongInt;
Begin
  St := BS_AUTORADIOBUTTON Or WS_TABSTOP;
  If First Then St := St Or WS_GROUP;
  Hw := Ctl(WC_BUTTON, Z(Txt), St, 16, Y, 330, 20, Id);
  Gray(Hw);
  If On Then Dummy := WinSendMsg(Hw, BM_SETCHECK, 1, 0);
  Radio := Hw;
End;

Procedure Buttons(W : LongInt; Ok : String);
Begin
  Dummy := Ctl(WC_BUTTON, Z(Ok), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 208, 8, 96, 26, ID_OK);
  Dummy := Ctl(WC_BUTTON, Z('Annuler'), WS_TABSTOP Or BS_PUSHBUTTON, W - 104, 8, 96, 26, ID_CANCEL);
End;

{ ------------------------------------------------------ recherche }

{ vrai si le titre ou une entree de l'index du sujet G contient Pat }
Function TitleHas(G : LongInt; Pat : String) : Boolean;
Var I, Lvl, T : LongInt; W : String;
Begin
  TitleHas := True;
  If Pos(Pat, UpStr(TocTitle(G))) > 0 Then Exit;
  For I := 0 To NIdx - 1 Do
  Begin
    IdxInfo(I, W, Lvl, T);
    If (T = G) And (Pos(Pat, UpStr(W)) > 0) Then Exit;
  End;
  TitleHas := False;
End;

Procedure RunSearch(Pat : String; All : Boolean);
Var G : LongInt; U : String;
Begin
  U := UpStr(TrimS(Pat));
  If U = '' Then Exit;
  NRes := 0;
  For G := 0 To NTocAll - 1 Do
    If NRes < MaxRes Then
    Begin
      If All Then
      Begin
        If TopicHas(G, U) Then
        Begin
          ResG[NRes] := G;
          Inc(NRes);
        End;
      End
      Else If TitleHas(G, U) Then
      Begin
        ResG[NRes] := G;
        Inc(NRes);
      End;
    End;
  { TopicHas a mis en page d'autres sujets : celui qui est affiche est
    remis en page }
  LayoutCur;
  If NRes = 0 Then
  Begin
    Dummy := MsgBox('Aucun sujet ne contient "' + TrimS(Pat) + '".', MB_OK Or MB_INFORMATION);
    Redraw;
    Exit;
  End;
  SearchPat := TrimS(Pat);
  LMode := 2;
  BuildList;
  LSel := 0; LTop := 0;
  FocusR := False;
  ShowTopic(ResG[0], True);
End;

Procedure DoSearch;
Var W, H, C : LongInt;
Begin
  W := 380; H := 150;
  If Not DlgOpen('VIEWDLG', 'Rechercher', W, H) Then Exit;
  C := Ctl(WC_STATIC, Z('Rechercher :'), SS_TEXT Or DT_VCENTER, 10, H - 30, W - 20, 20, 10);
  Gray(C);
  DlgEf := Ctl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 10, H - 54, W - 20, 20, ID_EF);
  Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 60, 0);
  Dummy := WinSetWindowText(DlgEf, Z(SearchPat));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(SearchPat) Shl 16, 0);
  DlgR1 := Radio('Tous les sujets (titres et texte)', H - 80, ID_R1, True, SearchAll);
  DlgR2 := Radio('Les titres et l''index seulement', H - 102, ID_R2, False, Not SearchAll);
  Buttons(W, 'Rechercher');
  DlgText := '';
  If DlgRun(DlgEf) = ID_OK Then
  Begin
    SearchAll := Checked(DlgR1);
    DlgClose;
    RunSearch(DlgText, SearchAll);
  End
  Else DlgClose;
  DlgEf := 0;
End;

{ --------------------------------------------- impression et copie }

Procedure DoPrint;
Var W, H, Mode, F, G : LongInt;
Begin
  If Cur < 0 Then Exit;
  W := 380; H := 130;
  If Not DlgOpen('VIEWDLG', 'Imprimer', W, H) Then Exit;
  DlgEf := 0;
  DlgR1 := Radio('Le sujet affich'#130, H - 30, ID_R1, True, True);
  DlgR2 := Radio('La table des mati'#138'res', H - 52, ID_R2, False, False);
  DlgR3 := Radio('Tous les sujets du document', H - 74, ID_R3, False, False);
  Buttons(W, 'Imprimer');
  Mode := 0;
  If DlgRun(DlgR1) = ID_OK Then
  Begin
    Mode := 1;
    If Checked(DlgR2) Then Mode := 2;
    If Checked(DlgR3) Then Mode := 3;
  End;
  DlgClose;
  If Mode = 0 Then Exit;
  If Not OutOpen('PRN', F) Then
  Begin
    Dummy := MsgBox('L''imprimante (PRN) ne r'#130'pond pas.', MB_OK Or MB_ERROR);
    Exit;
  End;
  Case Mode Of
    1 : OutTopic(F, Cur);
    2 :
      Begin
        OutLine(F, DocTitle[0]);
        OutLine(F, '');
        For G := 0 To NTocAll - 1 Do
          If (TocFlg[G] And $40) = 0 Then
            OutLine(F, Copy('                              ', 1, 2 * (MaxL(1, TocLevel(G)) - 1)) + TrimS(TocTitle(G)));
      End;
    3 : For G := 0 To NTocAll - 1 Do
          If (TocFlg[G] And $40) = 0 Then OutTopic(F, G);
  End;
  OutLine(F, Chr(12));
  Dummy := DosClose(F);
  LayoutCur;
  Redraw;
  Dummy := MsgBox('Impression termin'#130'e.', MB_OK Or MB_INFORMATION);
End;

Function TempDir : String;
Var S : String;
Begin
  S := GetEnvS('TEMP');
  If S = '' Then S := GetEnvS('TMP');
  If S = '' Then S := 'C:\';
  TempDir := Slash(S);
End;

Procedure DoCopyTemp;
Var F : LongInt; N : String;
Begin
  If Cur < 0 Then Exit;
  N := TempDir + 'TEXT.TMP';
  If Not OutOpen(N, F) Then
  Begin
    Dummy := MsgBox('Impossible de cr'#130'er le fichier ' + N, MB_OK Or MB_ERROR);
    Exit;
  End;
  OutTopic(F, Cur);
  Dummy := DosClose(F);
  LayoutCur;
  Redraw;
  Dummy := MsgBox('Le sujet affich'#130' a '#130't'#130' copi'#130' dans le fichier|' + N, MB_OK Or MB_INFORMATION);
End;

{ ------------------------------------------------------------- aide }

Procedure HelpUse;
Begin
  BigClr;
  BigAdd('Volet de gauche : la table des mati'#138'res (ou l''index, ou les r'#130'sultats d''une recherche). ');
  BigAdd('Cliquer sur un titre affiche le sujet ; cliquer sur + ou - d'#130'veloppe ou r'#130'duit la branche.||');
  BigAdd('Volet de droite : le sujet. Les liens sont soulign'#130's en bleu : ');
  BigAdd('Tab et Maj+Tab passent d''un lien '#133' l''autre, Entr'#130'e ou un clic suit le lien.||');
  BigAdd('Touches : fl'#138'ches, Pg.Pr'#130'c, Pg.Suiv, D'#130'but, Fin ; F6 change de volet ; ');
  BigAdd('+, * et - d'#130'veloppent et r'#130'duisent ; Echap revient au sujet pr'#130'c'#130'dent ; ');
  BigAdd('Ctrl+S recherche ; Ctrl+I montre l''index ; F3 quitte.||');
  BigAdd('Pour en savoir plus : VIEW VIEW');
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@BigBuf), Z2('Utilisation du visualiseur'), 0,
                         MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
End;

Procedure About;
Begin
  BigClr;
  BigAdd('VIEW - Visualiseur de documents IPF|OS2-Zero (Presentation Manager)||');
  BigAdd('Documents en ligne .INF et .HLP (IPF d''OS/2)||Copyright (C) 2026 Gladir.com');
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@BigBuf), Z2('A propos de VIEW'), 0,
                         MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
End;

{ ------------------------------------------------------------- menus }

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Function MenuOpen : LongInt;
Begin
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose(H, Count : LongInt);
Begin
  MenuT[H] := (MenuLen - H) And 255; MenuT[H + 1] := ((MenuLen - H) Shr 8) And 255;
  MenuT[H + 4] := Count And 255; MenuT[H + 5] := (Count Shr 8) And 255;
End;

Procedure MItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure BuildMenu;
Var H0, H1 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idServ, '~Services');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idSearch, '~Rechercher...' + Chr(9) + 'Ctrl+S');
  MItem(MIS_TEXT, 0, idPrint, '~Imprimer...');
  MItem(MIS_TEXT, 0, idCopyTmp, '~Copier dans le fichier TEMP');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idExit, '~Quitter' + Chr(9) + 'F3');
  MenuClose(H1, 5);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idOpt, '~Options');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idExp1, 'D'#130'velopper un ~niveau' + Chr(9) + '+');
  MItem(MIS_TEXT, 0, idExpBr, 'D'#130'velopper la ~branche' + Chr(9) + '*');
  MItem(MIS_TEXT, 0, idExpAll, 'D'#130'velopper ~tout' + Chr(9) + 'Ctrl+*');
  MItem(MIS_TEXT, 0, idCollapse, '~R'#130'duire tout' + Chr(9) + '-');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idContents, 'Table des ~mati'#138'res' + Chr(9) + 'Ctrl+C');
  MItem(MIS_TEXT, 0, idIndex, '~Index' + Chr(9) + 'Ctrl+I');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idPrev, '~Pr'#130'c'#130'dent' + Chr(9) + 'Echap');
  MenuClose(H1, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idHelpUse, '~Utilisation du visualiseur');
  MItem(MIS_TEXT, 0, idAbout, '~A propos de VIEW...');
  MenuClose(H1, 2);
  MenuClose(H0, 3);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure MenuAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
  If On Then V := Attr Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    idSearch : DoSearch;
    idPrint : DoPrint;
    idCopyTmp : DoCopyTemp;
    idExit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    idExp1 : Expand(1);
    idExpBr : Expand(2);
    idExpAll : Expand(3);
    idCollapse : Expand(4);
    idContents : SetMode(0);
    idIndex : SetMode(1);
    idPrev : GoBack;
    idHelpUse : HelpUse;
    idAbout : About;
  End;
End;

{ ------------------------------------------------------------- dessin }

Procedure FillR(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Rc[0] := X1; Rc[1] := Y1; Rc[2] := X2; Rc[3] := Y2;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

{ texte a partir de X ; YTop : haut de la rangee (coordonnees de PM) }
Procedure TextAt(Hps, X, YTop : LongInt; S : String; C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If S = '' Then Exit;
  Dummy := GpiSetColor(Hps, C);
  P[0] := X; P[1] := YTop - 12;
  Dummy := GpiCharStringAt(Hps, LongInt(@P), Length(S), LongInt(@S[1]));
End;

Procedure LineH(Hps, X1, X2, Y, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

Procedure LineV(Hps, X, Y1, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[1] := Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

Function Clip(S : String; N : LongInt) : String;
Begin
  If N < 0 Then N := 0;
  If Length(S) > N Then S := Copy(S, 1, N);
  Clip := S;
End;

Procedure PaintHeader(Hps, X1, X2 : LongInt; S : String; Active : Boolean);
Var Bg, Fg : LongInt;
Begin
  If Active Then
  Begin
    Bg := CLR_DARKBLUE; Fg := CLR_WHITE;
  End
  Else
  Begin
    Bg := CLR_PALEGRAY; Fg := CLR_BLACK;
  End;
  FillR(Hps, X1, CliH - HdrH, X2, CliH, Bg);
  LineH(Hps, X1, X2 - 1, CliH - HdrH, CLR_DARKGRAY);
  TextAt(Hps, X1 + 6, CliH - 2, Clip(S, (X2 - X1 - 12) Div 8), Fg);
End;

Procedure PaintLeft(Hps : LongInt);
Var R, I, G, X, Y, W, Lvl, Fg, Bx : LongInt; S : String;
Begin
  W := SplitX - SbW;
  Case LMode Of
    0 : S := 'Table des mati'#138'res';
    1 : S := 'Index';
  Else
    S := 'Recherche : "' + SearchPat + '" (' + IStr(NRes) + ')';
  End;
  PaintHeader(Hps, 0, SplitX, S, Not FocusR);
  FillR(Hps, 0, 0, W, CliH - HdrH, CLR_WHITE);
  For R := 0 To ListRows - 1 Do
  Begin
    I := LTop + R;
    If I >= LCount Then Break;
    Y := CliH - HdrH - R * RowH;
    Fg := CLR_BLACK;
    If I = LSel Then
    Begin
      If FocusR Then FillR(Hps, 0, Y - RowH, W, Y, CLR_PALEGRAY)
      Else
      Begin
        FillR(Hps, 0, Y - RowH, W, Y, CLR_DARKBLUE);
        Fg := CLR_WHITE;
      End;
    End;
    X := 4;
    If LMode = 0 Then
    Begin
      G := LItem[I];
      Lvl := MaxL(1, TocLevel(G));
      X := 4 + (Lvl - 1) * 14;
      If (TocFlg[G] And $80) <> 0 Then
      Begin
        { case + / - }
        Bx := X;
        FillR(Hps, Bx, Y - 13, Bx + 9, Y - 4, CLR_WHITE);
        LineH(Hps, Bx, Bx + 8, Y - 4, CLR_DARKGRAY);
        LineH(Hps, Bx, Bx + 8, Y - 12, CLR_DARKGRAY);
        LineV(Hps, Bx, Y - 12, Y - 4, CLR_DARKGRAY);
        LineV(Hps, Bx + 8, Y - 12, Y - 4, CLR_DARKGRAY);
        LineH(Hps, Bx + 2, Bx + 6, Y - 8, CLR_BLACK);
        If TocExp[G] = 0 Then LineV(Hps, Bx + 4, Y - 10, Y - 6, CLR_BLACK);
      End;
      X := X + 14;
      S := TrimS(TocTitle(G));
    End
    Else If LMode = 1 Then
    Begin
      IdxInfo(LItem[I], S, Lvl, G);
      If Lvl = 2 Then X := X + 16;
    End
    Else S := TrimS(TocTitle(LItem[I]));
    TextAt(Hps, X, Y - 1, Clip(S, (W - X - 2) Div 8), Fg);
  End;
End;

Function AttrColor(A : LongInt) : LongInt;
Begin
  Case A And 15 Of
    1 : AttrColor := CLR_DARKBLUE;
    2 : AttrColor := CLR_RED;
    3 : AttrColor := CLR_DARKPINK;
    4 : AttrColor := CLR_DARKGREEN;
    5 : AttrColor := CLR_DARKCYAN;
    6 : AttrColor := CLR_BROWN;
    7 : AttrColor := CLR_DARKGRAY;
  Else
    If (A And AT_ITAL) <> 0 Then AttrColor := CLR_DARKCYAN Else AttrColor := CLR_BLACK;
  End;
End;

{ points de l'image Off du document D, decompresses une fois : rend
  l'adresse de l'en-tete de 12 octets (palette et points a la suite) }
Function ImgBits(D, Off : LongInt) : LongInt;
Var A, Cx, Cy, Bpp, Pal, Q, Tot, Got, L, K, M, Mem : LongInt;
Begin
  ImgBits := 0;
  For K := 0 To NCache - 1 Do
    If (CacheD[K] = D) And (CacheOff[K] = Off) Then
    Begin
      ImgBits := CacheAdr[K];
      Exit;
    End;
  A := ImgAt(D, Off);
  If A = 0 Then Exit;
  Cx := RdW(D, A + 18); Cy := RdW(D, A + 20); Bpp := RdW(D, A + 24);
  If (Bpp <> 1) And (Bpp <> 4) And (Bpp <> 8) Then Exit;
  Pal := 3 * (1 Shl Bpp);
  Q := A + 26 + Pal;
  Tot := RdL(D, Q);
  If (Tot < ((Cx * Bpp + 31) Div 32) * 4 * Cy) Or (Tot > 8000000) Then Exit;
  Mem := 0;
  If DosAllocMem(LongInt(@Mem), 12 + Pal + Tot + 16, $13) <> 0 Then Exit;
  For K := 0 To 12 + Pal - 1 Do MemWrB(Mem + K, RdB(D, A + 14 + K));
  M := Mem + 12 + Pal;
  Q := Q + 6;
  Got := 0;
  While Got < Tot Do
  Begin
    L := RdW(D, Q) - 1;
    If (L <= 0) Or (RdB(D, Q + 2) <> 0) Or (Got + L > Tot) Then
    Begin
      Dummy := DosFreeMem(Mem);
      Exit;
    End;
    For K := 0 To L - 1 Do MemWrB(M + Got + K, RdB(D, Q + 3 + K));
    Got := Got + L;
    Q := Q + 3 + L;
  End;
  If NCache >= 64 Then
  Begin
    Dummy := DosFreeMem(CacheAdr[0]);
    For K := 1 To 63 Do
    Begin
      CacheD[K - 1] := CacheD[K]; CacheOff[K - 1] := CacheOff[K]; CacheAdr[K - 1] := CacheAdr[K];
    End;
    NCache := 63;
  End;
  CacheD[NCache] := D; CacheOff[NCache] := Off; CacheAdr[NCache] := Mem;
  Inc(NCache);
  ImgBits := Mem;
End;

{ images du sujet dans le volet de droite (X0 : son bord gauche) :
  seule la partie visible est dessinee }
Procedure PaintImages(Hps, X0 : LongInt);
Var K, Mem, Bpp, Cx, Cy, Yt, Yb, Ytop, Ybot, X, Xr, Pal : LongInt;
    Pt : Array[0..7] Of LongInt;
Begin
  For K := 0 To NImgs - 1 Do
  Begin
    If ImgLine[K] + ImgRows[K] <= TopLine Then Continue;
    If ImgLine[K] >= TopLine + ListRows Then Continue;
    Yt := CliH - HdrH - (ImgLine[K] - TopLine) * RowH;
    Yb := Yt - ImgDH[K];
    Ytop := MinL(Yt, CliH - HdrH); Ybot := MaxL(Yb, 0);
    If Ytop <= Ybot Then Continue;
    X := X0 + 4 + ImgX[K];
    Xr := MinL(X + ImgDW[K], CliW - SbW);
    If Xr <= X Then Continue;
    Mem := ImgBits(ImgDoc[K], ImgOff[K]);
    If Mem = 0 Then
    Begin
      FillR(Hps, X, Ybot, Xr, Ytop, CLR_PALEGRAY);
      Continue;
    End;
    Cx := MemRdB(Mem + 4) Or (MemRdB(Mem + 5) Shl 8);
    Cy := MemRdB(Mem + 6) Or (MemRdB(Mem + 7) Shl 8);
    Bpp := MemRdB(Mem + 10);
    Pal := 3 * (1 Shl Bpp);
    Pt[0] := X; Pt[1] := Ybot; Pt[2] := Xr; Pt[3] := Ytop;
    If ImgDW[K] = Cx Then
    Begin
      Pt[4] := 0; Pt[5] := Ybot - Yb; Pt[6] := Xr - X; Pt[7] := Ytop - Yb;
    End
    Else
    Begin
      Pt[4] := 0; Pt[5] := ((Ybot - Yb) * Cy) Div ImgDH[K];
      Pt[6] := ((Xr - X) * Cx) Div ImgDW[K]; Pt[7] := ((Ytop - Yb) * Cy) Div ImgDH[K];
      If Pt[7] > Cy Then Pt[7] := Cy;
      If Pt[6] > Cx Then Pt[6] := Cx;
    End;
    Dummy := GpiDrawBits(Hps, Mem + 12 + Pal, Mem, 4, LongInt(@Pt), $CC, 2);
  End;
End;

Procedure PaintRight(Hps : LongInt);
Var R, L, X0, Y, C, St, A, K, Lk, Fg, Hl, N, P : LongInt; S, U, Mk, Pat, SA, SL : String;
Begin
  X0 := RightX;
  If Cur >= 0 Then S := TrimS(TocTitle(Cur)) Else S := '';
  PaintHeader(Hps, X0, CliW, S, FocusR);
  FillR(Hps, X0, 0, CliW - SbW, CliH - HdrH, CLR_WHITE);
  Pat := '';
  If (LMode = 2) And (SearchPat <> '') Then Pat := UpStr(SearchPat);
  For R := 0 To ListRows - 1 Do
  Begin
    L := TopLine + R;
    If L >= NLines Then Break;
    Y := CliH - HdrH - R * RowH;
    S := LGet(0, L); SA := LGet(1, L); SL := LGet(2, L);
    { reperes des mots trouves par la recherche }
    Mk := '';
    For C := 1 To Length(S) Do Mk := Mk + #1;
    If Pat <> '' Then
    Begin
      U := UpStr(S);
      P := Pos(Pat, U);
      While P > 0 Do
      Begin
        For K := P To P + Length(Pat) - 1 Do Mk[K] := #2;
        For K := 1 To P + Length(Pat) - 1 Do U[K] := #1;
        P := Pos(Pat, U);
      End;
    End;
    C := 1;
    While C <= Length(S) Do
    Begin
      St := C;
      A := Ord(SA[C]) - 1; Lk := Ord(SL[C]) - 1; Hl := Ord(Mk[C]) - 1;
      While (C <= Length(S)) And (Ord(SA[C]) - 1 = A) And (Ord(SL[C]) - 1 = Lk) And (Ord(Mk[C]) - 1 = Hl) Do Inc(C);
      N := C - St;
      K := X0 + 4 + (St - 1) * 8;
      If (Lk > 0) And (Lk = SelLink) And FocusR Then
      Begin
        FillR(Hps, K, Y - RowH, K + N * 8, Y, CLR_DARKBLUE);
        Fg := CLR_WHITE;
      End
      Else If Hl <> 0 Then
      Begin
        FillR(Hps, K, Y - RowH, K + N * 8, Y, CLR_YELLOW);
        Fg := CLR_BLACK;
      End
      Else If Lk > 0 Then Fg := CLR_BLUE
      Else Fg := AttrColor(A);
      U := Copy(S, St, N);
      TextAt(Hps, K, Y - 1, U, Fg);
      If (A And AT_BOLD) <> 0 Then TextAt(Hps, K + 1, Y - 1, U, Fg);
      If (Lk > 0) Or ((A And AT_UNDER) <> 0) Then
      Begin
        { pas de trait sous les espaces de la fin }
        While (N > 0) And (U[N] = ' ') Do Dec(N);
        If N > 0 Then LineH(Hps, K, K + N * 8 - 1, Y - 15, Fg);
      End;
    End;
  End;
  PaintImages(Hps, X0);
End;

Procedure Paint(H : LongInt);
Var Hps : LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  PaintLeft(Hps);
  FillR(Hps, SplitX, 0, RightX, CliH, CLR_PALEGRAY);
  LineV(Hps, SplitX, 0, CliH, CLR_DARKGRAY);
  LineV(Hps, RightX - 1, 0, CliH, CLR_DARKGRAY);
  PaintRight(Hps);
  Dummy := WinEndPaint(Hps);
End;

{ --------------------------------------------------- clavier, souris }

Procedure ScrollLeft(D : LongInt);
Begin
  LTop := LTop + D;
  Redraw;
End;

Procedure ScrollRight(D : LongInt);
Begin
  TopLine := TopLine + D;
  Redraw;
End;

Procedure MoveSel(D : LongInt);
Begin
  LSel := LSel + D;
  If LSel >= LCount Then LSel := LCount - 1;
  If LSel < 0 Then LSel := 0;
  ShowSel;
  Redraw;
End;

{ lettre tapee dans l'index : premiere entree qui commence par elle }
Procedure IndexLetter(Ch : Char);
Var K, Lvl, G : LongInt; W : String;
Begin
  Ch := UpC(Ch);
  For K := 0 To LCount - 1 Do
  Begin
    IdxInfo(LItem[K], W, Lvl, G);
    If (Lvl = 1) And (W <> '') And (UpC(W[1]) = Ch) Then
    Begin
      LSel := K;
      LTop := K;
      Redraw;
      Exit;
    End;
  End;
End;

Procedure DoKey(Fl, Ch, Vk : LongInt);
Var Ctrl : Boolean;
Begin
  Ctrl := (Fl And KC_CTRL) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_ESC : Begin GoBack; Exit; End;
      VK_F3 : Begin Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0); Exit; End;
      VK_F1 : Begin HelpUse; Exit; End;
      VK_F6 :
        Begin
          FocusR := Not FocusR;
          Redraw;
          Exit;
        End;
      VK_TAB, VK_BACKTAB :
        Begin
          If Not FocusR Then
          Begin
            FocusR := True;
            Redraw;
          End
          Else If (Vk = VK_BACKTAB) Or ((Fl And KC_SHIFT) <> 0) Then NextLink(-1)
          Else NextLink(1);
          Exit;
        End;
    End;
    If FocusR Then
      Case Vk Of
        VK_UP : Begin ScrollRight(-1); Exit; End;
        VK_DOWN : Begin ScrollRight(1); Exit; End;
        VK_PAGEUP : Begin ScrollRight(-(ListRows - 1)); Exit; End;
        VK_PAGEDOWN, VK_SPACE : Begin ScrollRight(ListRows - 1); Exit; End;
        VK_HOME : Begin TopLine := 0; Redraw; Exit; End;
        VK_END : Begin TopLine := NLines; Redraw; Exit; End;
        VK_ENTER, VK_NEWLINE : Begin FollowLink(SelLink); Exit; End;
        VK_LEFT : Begin FocusR := False; Redraw; Exit; End;
      End
    Else
      Case Vk Of
        VK_UP : Begin MoveSel(-1); Exit; End;
        VK_DOWN : Begin MoveSel(1); Exit; End;
        VK_PAGEUP : Begin MoveSel(-(ListRows - 1)); Exit; End;
        VK_PAGEDOWN : Begin MoveSel(ListRows - 1); Exit; End;
        VK_HOME : Begin MoveSel(-LCount); Exit; End;
        VK_END : Begin MoveSel(LCount); Exit; End;
        VK_ENTER, VK_NEWLINE, VK_SPACE : Begin OpenRow(LSel); Exit; End;
        VK_RIGHT :
          Begin
            If (LMode = 0) And (LSel < LCount) And ((TocFlg[LItem[LSel]] And $80) <> 0) And
               (TocExp[LItem[LSel]] = 0) Then ToggleRow(LSel)
            Else
            Begin
              FocusR := True;
              Redraw;
            End;
            Exit;
          End;
        VK_LEFT :
          Begin
            If (LMode = 0) And (LSel < LCount) And (TocExp[LItem[LSel]] <> 0) Then ToggleRow(LSel);
            Exit;
          End;
      End;
  End;
  If (Fl And KC_CHAR) = 0 Then Exit;
  If Ctrl Then
  Begin
    Case Ch Of
      19, 83, 115 : DoSearch;             { Ctrl+S }
      9, 73, 105 : SetMode(1);            { Ctrl+I }
      3, 67, 99 : SetMode(0);             { Ctrl+C }
      42 : Expand(3);                     { Ctrl+* }
    End;
    Exit;
  End;
  Case Chr(Ch) Of
    '+' : Expand(1);
    '*' : Expand(2);
    '-' : Expand(4);
  Else
    If (LMode = 1) And Not FocusR And (Ch > 32) Then IndexLetter(Chr(Ch));
  End;
End;

Procedure Click(X, Y : LongInt);
Var R, I, G, Bx, C, L : LongInt; SL : String;
Begin
  If Y >= CliH - HdrH Then Exit;
  R := (CliH - HdrH - 1 - Y) Div RowH;
  If X < SplitX - SbW Then
  Begin
    FocusR := False;
    I := LTop + R;
    If I >= LCount Then
    Begin
      Redraw;
      Exit;
    End;
    LSel := I;
    If LMode = 0 Then
    Begin
      G := LItem[I];
      Bx := 4 + (MaxL(1, TocLevel(G)) - 1) * 14;
      If ((TocFlg[G] And $80) <> 0) And (X >= Bx - 2) And (X <= Bx + 11) Then
      Begin
        ToggleRow(I);
        Exit;
      End;
    End;
    OpenRow(I);
  End
  Else If (X >= RightX) And (X < CliW - SbW) Then
  Begin
    FocusR := True;
    L := TopLine + R;
    C := (X - RightX - 4) Div 8 + 1;
    If L < NLines Then SL := LGet(2, L) Else SL := '';
    If (C >= 1) And (C <= Length(SL)) And (Ord(SL[C]) > 1) Then
    Begin
      SelLink := Ord(SL[C]) - 1;
      FollowLink(SelLink);
    End
    Else Redraw;
  End;
End;

Procedure VScroll(Id, Cmd, Pos : LongInt);
Var Right : Boolean; D : LongInt;
Begin
  If Id = 0 Then Right := MouseX >= SplitX Else Right := Id = 51;
  D := 0;
  Case Cmd Of
    SB_LINEUP : D := -1;
    SB_LINEDOWN : D := 1;
    SB_PAGEUP : D := -(ListRows - 1);
    SB_PAGEDOWN : D := ListRows - 1;
    SB_SLIDERTRACK, SB_SLIDERPOSITION :
      Begin
        If Right Then TopLine := Pos Else LTop := Pos;
        ClampAll;
        Dummy := WinInvalidateRect(Client, 0, 0);
        If Cmd = SB_SLIDERPOSITION Then UpdateSb;
        Exit;
      End;
  End;
  If Id = 0 Then D := D * 3;
  If Right Then ScrollRight(D) Else ScrollLeft(D);
End;

Procedure Resized;
Var Rc : Array[0..3] Of LongInt; Old : LongInt;
Begin
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc));
  CliW := MaxL(200, Rc[2]); CliH := MaxL(80, Rc[3]);
  SplitX := MaxL(150, (CliW * 34) Div 100);
  Old := LayW;
  If RightCols <> Old Then LayoutCur;
  PlaceBars;
  Redraw;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_SIZE : Resized;
    WM_MOUSEMOVE :
      Begin
        MouseX := S16(Mp1);
        ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16));
        ClientProc := 1;
      End;
    WM_VSCROLL :
      Begin
        VScroll(Lo16(Mp1), Hi16(Mp2), S16(Mp2));
        Dummy := WinSetFocus(HWND_DESKTOP, H);
      End;
    WM_CHAR :
      Begin
        If (Lo16(Mp1) And KC_KEYUP) = 0 Then
        Begin
          If (Lo16(Mp1) And KC_ALT) <> 0 Then
          Begin
            ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
            Exit;
          End;
          DoKey(Lo16(Mp1), Lo16(Mp2) And 255, Hi16(Mp2));
        End;
        ClientProc := 1;
      End;
    WM_INITMENU :
      If Lo16(Mp1) = idOpt Then
      Begin
        MenuAttr(idPrev, MIA_DISABLED, NHist = 0);
        MenuAttr(idIndex, MIA_DISABLED, NIdx = 0);
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ------------------------------------------------ ligne de commande }

{ VIEW /sujet : premier document de BOOKSHELF (*.INF) qui a ce sujet }
Function ShelfSearch(Sujet : String; Var G : LongInt) : Boolean;
Var K, H, N, Rc, J : LongInt; Dir, F, Err : String;
Begin
  ShelfSearch := False;
  G := -1;
  For K := 0 To ShelfCount - 1 Do
  Begin
    Dir := ShelfDir(K);
    H := -1; N := 1;
    Rc := DosFindFirst(Z(Dir + '*.INF'), LongInt(@H), $27, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      F := '';
      For J := 0 To FindBuf[28] - 1 Do F := F + Chr(FindBuf[29 + J]);
      UnloadAll;
      If LoadDoc(Dir + F, Err) Then
      Begin
        G := FindTopic(Sujet);
        If G >= 0 Then
        Begin
          Dummy := DosFindClose(H);
          ShelfSearch := True;
          Exit;
        End;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  UnloadAll;
End;

{ ouvrir A.INF+B.INF... ; un nom inconnu peut etre une variable
  d'environnement qui contient la liste (VIEW PMREF) }
Function OpenDocs(Arg : String; Var Err : String) : Boolean;
Var K : LongInt; One, Path, Env : String;
Begin
  OpenDocs := False;
  Err := '';
  If (Pos('+', Arg) = 0) And (FindDoc(Arg) = '') Then
  Begin
    Env := GetEnvS(UpStr(Arg));
    If Env <> '' Then Arg := Env;
  End;
  While Arg <> '' Do
  Begin
    K := Pos('+', Arg);
    If K = 0 Then K := Length(Arg) + 1;
    One := TrimS(Copy(Arg, 1, K - 1));
    Delete(Arg, 1, K);
    If One <> '' Then
    Begin
      Path := FindDoc(One);
      If Path = '' Then
      Begin
        Err := 'Le document est introuvable : ' + One;
        If Pos('.', One) = 0 Then Err := Err + '.INF';
        Exit;
      End;
      If Not LoadDoc(Path, Err) Then Exit;
    End;
  End;
  OpenDocs := NDocs > 0;
  If NDocs = 0 Then Err := 'Aucun document.';
End;

{ premier sujet visible }
Function FirstTopic : LongInt;
Var G : LongInt;
Begin
  FirstTopic := 0;
  For G := 0 To NTocAll - 1 Do
    If (TocFlg[G] And $40) = 0 Then
    Begin
      FirstTopic := G;
      Exit;
    End;
End;

{ mode /TEST : table des matieres et sujet sur COM1 }
Procedure TestOut(G : LongInt; Sujet : String);
Var K, D, Lvl : LongInt; S, W : String;
Begin
  Log('VIEW /TEST');
  For D := 0 To NDocs - 1 Do
    Log('Document ' + IStr(D + 1) + ' : ' + DocName[D] + ' - ' + DocTitle[D] + ' (' + IStr(DNToc[D]) + ' sujets, ' +
        IStr(DNIndex[D]) + ' entrees d''index)');
  Log('--- Table des matieres');
  For K := 0 To NTocAll - 1 Do
  Begin
    S := '';
    For D := 2 To TocLevel(K) Do S := S + '  ';
    If (TocFlg[K] And $40) <> 0 Then S := S + '(cache) ';
    Log(S + TrimS(TocTitle(K)));
  End;
  If Sujet <> '' Then
  Begin
    If G >= 0 Then Log('--- Sujet "' + Sujet + '" : ' + TrimS(TocTitle(G)))
    Else Log('--- Sujet "' + Sujet + '" introuvable');
  End;
  If G < 0 Then G := FirstTopic;
  Log('=== ' + TrimS(TocTitle(G)));
  Layout(G, 76);
  For K := 0 To NLines - 1 Do Log(LineText(K));
  S := '';
  For K := 1 To NLinks Do
    If LinkTgt[K] >= 0 Then S := S + '[' + TrimS(TocTitle(LinkTgt[K])) + '] ';
  If S <> '' Then Log('Liens : ' + Copy(S, 1, 240));
  If NIdx > 0 Then
  Begin
    If Not IdxReady Then SortIdx;
    IdxInfo(IdxOrd[0], W, Lvl, D);
    S := W;
    IdxInfo(IdxOrd[NIdx - 1], W, Lvl, D);
    Log('Index : ' + IStr(NIdx) + ' entrees, triees (' + S + ' ... ' + W + ')');
  End;
  Log('VIEW /TEST : fin');
End;

Var
  MFl, MSw, MSh, MX, MY, MW0, MH0, MI, MG : LongInt;
  MArg, MP, MErr, MSuj : String;
  MTest, MShelf, MIndex : Boolean;

BEGIN
  NDocs := 0; NTocAll := 0; DictTot := 0; NIdx := 0; NCache := 0; NImgs := 0;
  Frame := 0; Client := 0; SbL := 0; SbR := 0; DlgFr := 0; DlgEf := 0;
  Cur := -1; NHist := 0; NRes := 0; LMode := 0; LCount := 0; LTop := 0; LSel := 0;
  TopLine := 0; SelLink := 0; LayW := 0; FocusR := False; IdxReady := False;
  SearchPat := ''; SearchAll := True; MouseX := 0;
  CliW := 600; CliH := 400; SplitX := 200;
  MArg := ''; MSuj := ''; MTest := False; MShelf := False; MIndex := False;
  For MI := 1 To ParamCount Do
  Begin
    MP := ParamStr(MI);
    If UpStr(MP) = '/TEST' Then MTest := True
    Else If UpStr(MP) = '/INDEX' Then MIndex := True
    Else If MArg = '' Then MArg := MP
    Else
    Begin
      If MSuj <> '' Then MSuj := MSuj + ' ';
      MSuj := MSuj + MP;
    End;
  End;
  If (MArg <> '') And (MArg[1] = '/') And (MArg <> '/?') Then
  Begin
    MShelf := True;
    If MSuj <> '' Then MSuj := Copy(MArg, 2, 250) + ' ' + MSuj Else MSuj := Copy(MArg, 2, 250);
  End;
  MErr := '';
  MG := -1;
  If (MArg = '') Or (MArg = '/?') Then
    MErr := 'Syntaxe :|  VIEW [unit'#130':][chemin]nomfich[+nomfich...] [sujet]|  VIEW /sujet|  VIEW nomfich /INDEX||' +
            'Le nom sans extension prend .INF ; il est cherch'#130' dans le r'#130'pertoire courant, ' +
            'puis dans BOOKSHELF, puis dans C:\.'
  Else If MShelf Then
  Begin
    If Not ShelfSearch(MSuj, MG) Then
      MErr := 'Le sujet "' + MSuj + '" est introuvable dans les documents de BOOKSHELF.';
  End
  Else If OpenDocs(MArg, MErr) Then
  Begin
    MErr := '';
    If MSuj <> '' Then MG := FindTopic(MSuj);
  End;
  If MTest Then
  Begin
    If MErr <> '' Then Log('VIEW /TEST : ' + MErr) Else TestOut(MG, MSuj);
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  If MErr <> '' Then
  Begin
    Dummy := MsgBox(MErr, MB_OK Or MB_ERROR);
    Halt(1);
  End;
  If (MSuj <> '') And (MG < 0) Then
    If MIndex And (NIdx > 0) Then
      Dummy := MsgBox('Le sujet "' + MSuj + '" est introuvable :|l''index est affich'#130'.', MB_OK Or MB_INFORMATION)
    Else
      Dummy := MsgBox('Le sujet "' + MSuj + '" est introuvable :|la table des mati'#138'res est affich'#130'e.',
                      MB_OK Or MB_INFORMATION);
  Dummy := WinRegisterClass(Hab, Z('OS2VIEW'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('VIEWDLG'), LongInt(@DlgProc), 0, 0);
  MFl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@MFl), Z('OS2VIEW'), Z2('VIEW'), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  SbL := WinCreateWindow(Client, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, Client, HWND_TOP, 50, 0, 0);
  SbR := WinCreateWindow(Client, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, Client, HWND_TOP, 51, 0, 0);
  SetTitle;
  MSw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); MSh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  MW0 := MinL(620, MSw); MH0 := MinL(440, MSh);
  MX := (MSw - MW0) Div 2; MY := MaxL(0, (MSh - MH0) Div 2);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MX, MY, MW0, MH0, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Resized;
  BuildToc;
  If MG < 0 Then MG := FirstTopic Else FocusR := True;
  ShowTopic(MG, False);
  { /INDEX : volet de gauche sur l'index (Options -> Index) }
  If MIndex And (NIdx > 0) Then SetMode(1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  UnloadAll;
  Dummy := WinDestroyWindow(Frame);
END.
{$ENDIF}

{$IFNDEF OS2PC}
{ ================================================================== }
{ Essai sous Linux (Free Pascal) : VIEW fichier [sujet] [/W:n]         }
{ ================================================================== }

Var
  CI, CW, CG, CLvl, CDone : LongInt;
  CArg, CSuj, CErr, CS, CW2 : String;
  CAll : Boolean;

BEGIN
  NDocs := 0; NTocAll := 0; DictTot := 0; NIdx := 0; NCache := 0; NImgs := 0;
  CArg := ''; CSuj := ''; CW := 76; CAll := False;
  For CI := 1 To ParamCount Do
  Begin
    CS := ParamStr(CI);
    If Copy(UpStr(CS), 1, 3) = '/W:' Then Val(Copy(CS, 4, 10), CW, CDone)
    Else If UpStr(CS) = '/ALL' Then CAll := True
    Else If CArg = '' Then CArg := CS
    Else
    Begin
      If CSuj <> '' Then CSuj := CSuj + ' ';
      CSuj := CSuj + CS;
    End;
  End;
  While CArg <> '' Do
  Begin
    CI := Pos('+', CArg);
    If CI = 0 Then CI := Length(CArg) + 1;
    If Not LoadDoc(Copy(CArg, 1, CI - 1), CErr) Then
    Begin
      WriteLn(CErr);
      Halt(1);
    End;
    Delete(CArg, 1, CI);
  End;
  For CI := 0 To NDocs - 1 Do
    WriteLn('Document : ', DocTitle[CI], ' (', DNToc[CI], ' sujets, ', DNSlots[CI], ' cellules, ',
            DNDict[CI], ' mots, index ', DNIndex[CI], ')');
  WriteLn('--- Table des matieres');
  For CG := 0 To NTocAll - 1 Do
  Begin
    CS := '';
    For CI := 2 To TocLevel(CG) Do CS := CS + '  ';
    If (TocFlg[CG] And $40) <> 0 Then CS := CS + '(cache) ';
    If (TocFlg[CG] And $80) <> 0 Then CS := CS + '+ ' Else CS := CS + '  ';
    WriteLn(CS, TocTitle(CG));
  End;
  WriteLn('--- Index');
  For CI := 0 To NIdx - 1 Do
  Begin
    IdxInfo(CI, CW2, CLvl, CG);
    If CLvl = 2 Then CW2 := '  ' + CW2;
    WriteLn(CW2, ' -> ', CG);
  End;
  If CAll Then
  Begin
    For CG := 0 To NTocAll - 1 Do
    Begin
      WriteLn('=== ', CG, ' ', TocTitle(CG));
      Layout(CG, CW);
      For CI := 0 To NLines - 1 Do WriteLn(LGet(0, CI));
      For CI := 1 To NLinks Do Write('[lien ', CI, ' -> ', LinkTgt[CI], '] ');
      If NLinks > 0 Then WriteLn;
    End;
  End
  Else If CSuj <> '' Then
  Begin
    CG := FindTopic(CSuj);
    WriteLn('--- Sujet "', CSuj, '" : ', CG);
    If CG >= 0 Then
    Begin
      WriteLn('=== ', TocTitle(CG));
      Layout(CG, CW);
      For CI := 0 To NLines - 1 Do WriteLn(LGet(0, CI));
    End;
  End;
END.
{$ENDIF}
