{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: HEXEDIT - Editeur Hex : visualisation et modification
                d'un fichier en hexadecimal (offset, 16 octets par ligne,
                colonne des caracteres), recherche de texte ou d'une suite
                hexadecimale, remplacement, blocs, presse-papiers et
                comparaison, dans une fenetre de Presentation Manager a
                l'allure d'OS/2 Warp 3 (dossier Systeme OS2-Zero du bureau
                et menu contextuel d'un fichier dans l'Explorateur
                OS2-Zero).
}

{ Editeur Hex
  ===========

  Syntaxe : HEXEDIT [fichier] [/EDIT] [/TEST]

    fichier   le fichier a ouvrir (le chemin peut etre entre guillemets
              s'il contient des espaces) ; c'est ainsi que l'element
              "Editeur Hex" du menu contextuel d'un fichier, dans
              l'Explorateur OS2-Zero, lance le programme
    /EDIT     ouvre le fichier directement en mode edition
    /TEST     essais du moteur sur le port serie COM1 (conversions,
              analyse d'une suite hexadecimale, recherche, insertion,
              suppression, refrappe, annulation, remplissage,
              remplacement, enregistrement puis relecture d'un fichier
              temporaire, lecture par blocs d'un gros fichier), sans
              fenetre ; la derniere ligne donne "N reussis, M echoues"

  Fenetre (16 couleurs, tient dans 640 x 480, cadre redimensionnable)
  ------------------------------------------------------------------
  - Regle grise en haut : "Offset", les numeros de colonne 00..0F et
    0..F au-dessus des caracteres ; la colonne du curseur y est en
    evidence.
  - Chaque ligne : l'offset sur 8 chiffres hexadecimaux, 16 octets (ou 8,
    menu Affichage) en hexadecimal (groupes de 8 separes par un espace),
    puis les memes octets en caracteres (page de codes 850, ou ASCII
    7 bits ; un caractere non imprimable s'affiche '.').
  - Le curseur est sur un octet, a la fois dans la colonne hexadecimale
    et dans celle des caracteres : en bleu fonce dans la colonne active,
    en gris dans l'autre (Tab passe de l'une a l'autre). En mode edition,
    apres le premier chiffre tape, seul le second chiffre reste en
    evidence. Les octets modifies sont en rouge, les octets nuls en gris,
    le bloc choisi en bleu-vert.
  - Barre de defilement verticale (controle de PM) : sa position et la
    taille de son curseur montrent ou se trouve le bloc affiche dans le
    fichier. Au-dela de 32 000 lignes, la barre travaille a l'echelle
    (une graduation = K lignes) : elle suit tout le fichier, quelle que
    soit sa taille. La molette fait defiler de 3 lignes.
  - Barre d'etat (deux lignes) : offset du curseur en hexadecimal et en
    decimal, valeur de l'octet (hexadecimal, decimal, binaire,
    caractere), bloc choisi (debut-fin et longueur) ; taille du fichier,
    position en pourcentage, et trois cases : Lecture seule / Edition,
    Refrappe / Insertion, Modifie.

  Menus (a l'OS/2 : mnemoniques ~ et raccourcis)
  ----------------------------------------------
  - Fichier : Ouvrir... (Ctrl+O), Enregistrer (Ctrl+S), Enregistrer
    sous..., Enregistrer le bloc..., Comparer avec un fichier...,
    Proprietes du fichier..., Quitter (Alt+F4).
  - Edition : Mode edition (Ctrl+E, coche), Mode insertion (Inser,
    coche), Annuler (Ctrl+Z, plusieurs niveaux), Couper (Ctrl+X), Copier
    en hexadecimal (Ctrl+C), Copier en texte (Ctrl+T), Coller (Ctrl+V),
    Supprimer (Suppr), Selectionner tout (Ctrl+A), Remplir le bloc...
  - Rechercher : Rechercher... (Ctrl+F), Rechercher le suivant (F3),
    Rechercher le precedent (Maj+F3), Remplacer... (Ctrl+H), Aller a
    l'offset... (Ctrl+G), Aller au debut, Aller a la fin.
  - Affichage : 16 ou 8 octets par ligne, hexadecimal en majuscules,
    caracteres ASCII (7 bits) ou page de codes 850, Interpretation des
    donnees... (Ctrl+D : octet, mot et double mot, signes ou non, en
    petit-boutiste et en gros-boutiste, binaire).
  - Aide : Aide (F1), Touches, Informations sur le produit.
  - Bouton 2 de la souris : menu contextuel (copier, coller, remplir,
    enregistrer le bloc, selectionner tout, aller a l'offset).

  Clavier et souris : fleches, Pg.Prec/Pg.Suiv, Origine/Fin (debut et
  fin de ligne), Ctrl+Origine/Ctrl+Fin (debut et fin du fichier), Tab
  (colonne hexadecimale <-> caracteres), Maj+deplacement : choisir un
  bloc ; Echap : abandonne le bloc ou une recherche en cours. Clic :
  place le curseur (dans la colonne cliquee) ; glisser : choisit un
  bloc ; Maj+clic : etend le bloc.

  Edition
  -------
  Le fichier s'ouvre en lecture seule. Edition -> Mode edition permet de
  le modifier : dans la colonne hexadecimale, on tape des chiffres
  hexadecimaux (deux par octet) ; dans celle des caracteres, des
  caracteres. Refrappe par defaut (l'octet est remplace) ; en mode
  insertion (Inser), un octet est insere. Suppr supprime l'octet du
  curseur (ou le bloc) ; Retour arriere supprime l'octet precedent en
  mode insertion (en refrappe, il recule). En fin de fichier, taper
  ajoute un octet. Coller : dans la colonne hexadecimale, un texte qui
  est une suite hexadecimale ("4D 5A 90") donne ces octets, sinon les
  caracteres du texte sont colles tels quels.
  Annuler : 400 niveaux et 2 Mo de donnees conservees (les plus anciens
  sont oublies) ; Remplacer tout s'annule en une fois. La fermeture
  (et l'ouverture d'un autre fichier) demande s'il faut enregistrer les
  modifications.

  Recherche : texte (avec ou sans respect de la casse ; la casse des
  lettres accentuees de la page 850 est reconnue) ou suite
  hexadecimale ("4D 5A 90", "4d5a90", "0x4D,0x5A"), vers le bas ou vers
  le haut a partir du curseur ; arrive au bout, le programme propose de
  continuer depuis l'autre extremite. Remplacer : chaque occurrence est
  montree et confirmee (Oui, Non, Annuler) ; Remplacer tout remplace
  tout le fichier d'un coup (la longueur peut changer). Aller a
  l'offset : hexadecimal ou decimal, 0x10, 10h ou #16, +n / -n relatif
  au curseur.

  Taille des fichiers (limites)
  -----------------------------
  - Jusqu'a 16 Mo, le fichier est lu en entier en memoire : toutes les
    fonctions sont disponibles (memoire : taille du fichier plus un
    quart, et un tableau des octets modifies alloue a la premiere
    modification).
  - Au-dela de 16 Mo, le fichier est lu par blocs de 64 Ko (DosSetFilePtr)
    au fil de l'affichage : visualisation, recherche, copie, bloc
    enregistre et comparaison fonctionnent, mais le fichier reste en
    LECTURE SEULE (Mode edition refuse).
  - Presse-papiers de PM : 32 Ko de texte au plus (environ 10 900
    octets copies en hexadecimal, 32 000 en texte ; un octet nul devient
    '.' dans une copie en texte).

  Pas de bureau fige : PM n'est pas preempte. Une recherche, une
  comparaison ou un Remplacer tout traite le fichier par morceaux et,
  toutes les 60 ms, rend la main a PM (WinPeekMsg / WinDispatchMsg) :
  la fenetre se redessine, la barre d'etat montre l'avancement, Echap
  arrete le travail. La recherche d'un octet de tete se fait avec
  REPNE SCASB.

  Langue : variable LANGUAGE (EN : anglais ; sinon francais).
}

Program HexEdit;

{$R-,S-,I-}

Const
  { messages et styles de PM }
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031; WM_INITMENU = $0033;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNOCANCEL = 5; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30;
  MB_ERROR = $40; MB_MOVEABLE = $4000; MBID_YES = 6; MBID_NO = 7; MBID_CANCEL = 2;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_SHIFT = $09; VK_ESC = $0F;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F3 = $22; VK_F4 = $23; VK_F10 = $29;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_CYAN = 5; CLR_YELLOW = 6;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13;
  CLR_PALEGRAY = 15;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WC_SCROLLBAR = $FFFF0008;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400; SBS_VERT = 1;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  SBM_SETSCROLLBAR = $01A0; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4; SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  ID_OK = 1; ID_CANCEL = 2;

  { commandes des menus }
  cmOpen = 101; cmSave = 102; cmSaveAs = 103; cmSaveBlk = 104; cmCompare = 105; cmProps = 106; cmQuit = 107;
  cmEdit = 111; cmIns = 112; cmUndo = 113; cmCut = 114; cmCopyHex = 115; cmCopyTxt = 116; cmPaste = 117;
  cmDel = 118; cmSelAll = 119; cmFill = 120;
  cmFind = 131; cmNext = 132; cmPrev = 133; cmRepl = 134; cmGoto = 135; cmTop = 136; cmBottom = 137;
  cmBpl16 = 141; cmBpl8 = 142; cmUpper = 143; cmAscii = 144; cmCp850 = 145; cmInterp = 146;
  cmHelp = 151; cmKeys = 152; cmAbout = 153;

  { mise en page de la zone cliente }
  X0 = 4;            { marge de gauche }
  HexX = 76;         { premiere colonne hexadecimale (offset : 8 chiffres + espace) }
  HdrH = 20;         { regle des colonnes }
  DataY = 22;        { premiere ligne de donnees (de haut en bas) }
  StatH = 44;        { barre d'etat (deux lignes) }
  SbW = 16;          { barre de defilement }
  CW0 = 624; CH0 = 418;

  { limites }
  MemLimit0 = 16777216;  { au-dela : lecture par blocs, lecture seule }
  CacheSz = 65536;       { bloc lu d'un gros fichier }
  SChunkMax = 262144;    { morceau examine par une recherche }
  UndoMax = 400;         { niveaux d'annulation }
  PoolMax = 2097152;     { donnees conservees pour l'annulation }
  ClipMax = 32700;       { texte du presse-papiers de PM }

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  PByte = ^Byte;
  PLong = ^LongInt;
  TUndo = Record
    Kind, Pos, Len, DOff, Prev, CurB, Grp : LongInt;   { 1 refrappe, 2 insertion, 3 suppression, 4 instantane }
    SBuf, SFlg : PBytes;
    SSize, SCap : LongInt;
  End;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinPeekMsg(Hab, P, HF, First, Last, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinGetKeyState(HD, Vk : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, D, Fmt, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(Pb : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ofs, Meth, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';

Var
  English : Boolean;
  Dummy : LongInt;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Function TL(Const Fr, En : String) : String;
Begin
  If English Then TL := En Else TL := Fr;
End;

Procedure WrB(A, V : LongInt);
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdB(A : LongInt) : LongInt;
Var Q : PByte;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Function RdL(A : LongInt) : LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Function RdW(A : LongInt) : LongInt;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Procedure PutZ(A : LongInt; Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    C := RdB(A);
    While (C <> 0) And (Length(S) < 255) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := RdB(A);
    End;
  End;
  GetZ := S;
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function SLo(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  SLo := V;
End;

Function SHi(V : LongInt) : LongInt;
Begin
  SHi := SLo(V Shr 16);
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

{ entier 32 bits sans signe }
Function UStr(V : LongInt) : String;
Var Q, R : LongInt; S : String;
Begin
  If V >= 0 Then
  Begin
    UStr := IStr(V);
    Exit;
  End;
  Q := (V Shr 1) Div 5;
  R := V - Q * 10;
  S := IStr(Q) + Chr(48 + R);
  UStr := S;
End;

{ nombre avec separateur des milliers (espace) }
Function NStr(V : LongInt) : String;
Var S, R : String; K : LongInt;
Begin
  S := IStr(V);
  R := '';
  For K := Length(S) DownTo 1 Do
  Begin
    R := S[K] + R;
    If ((Length(S) - K + 1) Mod 3 = 0) And (K > 1) And (S[K - 1] <> '-') Then R := ' ' + R;
  End;
  NStr := R;
End;

{ nom du fichier sans le chemin (pour la ligne d'etat) }
Function NameOnly(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') And (S[K] <> '/') Do Dec(K);
  NameOnly := Copy(S, K + 1, 255);
End;

Function Trim(S : String) : String;
Begin
  While (S <> '') And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  While (S <> '') And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9)) Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Var
  UpperHex : Boolean;

Const
  HexDU : String[16] = '0123456789ABCDEF';
  HexDL : String[16] = '0123456789abcdef';

Function HexB(V : LongInt) : String;
Begin
  If UpperHex Then HexB := HexDU[((V Shr 4) And 15) + 1] + HexDU[(V And 15) + 1]
  Else HexB := HexDL[((V Shr 4) And 15) + 1] + HexDL[(V And 15) + 1];
End;

Function HexL(V, N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To N Do
  Begin
    If UpperHex Then S := HexDU[(V And 15) + 1] + S Else S := HexDL[(V And 15) + 1] + S;
    V := V Shr 4;
  End;
  HexL := S;
End;

Function BinB(V : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 7 DownTo 0 Do
    If ((V Shr K) And 1) <> 0 Then S := S + '1' Else S := S + '0';
  BinB := S;
End;

Function HexDigit(C : Char) : LongInt;
Begin
  If (C >= '0') And (C <= '9') Then HexDigit := Ord(C) - 48
  Else If (C >= 'A') And (C <= 'F') Then HexDigit := Ord(C) - 55
  Else If (C >= 'a') And (C <= 'f') Then HexDigit := Ord(C) - 87
  Else HexDigit := -1;
End;

Var
  NameZ, NameZ2 : Array[0..1023] Of Byte;

Function Z(Const S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  Z := LongInt(@NameZ);
End;

Function Z2(Const S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ2), S);
  Z2 := LongInt(@NameZ2);
End;

Function MsCount : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  MsCount := T;
End;

Function GetEnvS(Const N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

{ copie de memoire (zones qui se chevauchent permises) }
Procedure MemMove(Src, Dst, N : LongInt);
Begin
  If (N <= 0) Or (Src = Dst) Then Exit;
  If (Dst < Src) Or (Dst >= Src + N) Then
  Begin
    asm
      push esi
      push edi
      mov esi,Src
      mov edi,Dst
      mov ecx,N
      cld
      rep movsb
      pop edi
      pop esi
    end;
  End
  Else
  Begin
    asm
      push esi
      push edi
      mov esi,Src
      mov edi,Dst
      mov ecx,N
      add esi,ecx
      dec esi
      add edi,ecx
      dec edi
      std
      rep movsb
      cld
      pop edi
      pop esi
    end;
  End;
End;

Procedure MemFill(Dst, N, V : LongInt);
Begin
  If N <= 0 Then Exit;
  asm
    push edi
    mov edi,Dst
    mov ecx,N
    mov eax,V
    cld
    rep stosb
    pop edi
  end;
End;

{ premier octet V dans [A, A+N) : indice, ou -1 }
Function ScanByte(A, N, V : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If N > 0 Then
  Begin
    asm
      push edi
      mov edi,A
      mov ecx,N
      mov eax,V
      cld
      repne scasb
      jne @no
      mov eax,edi
      sub eax,A
      dec eax
      mov R,eax
    @no:
      pop edi
    end;
  End;
  ScanByte := R;
End;

Function AllocBytes(N : LongInt) : PBytes;
Var P : LongInt;
Begin
  P := 0;
  If N < 4096 Then N := 4096;
  If DosAllocMem(LongInt(@P), N, $13) <> 0 Then P := 0;
  AllocBytes := Pointer(P);
End;

Procedure FreeBytes(P : PBytes);
Begin
  If P <> Nil Then Dummy := DosFreeMem(LongInt(P));
End;

{ pourcentage A/B sans debordement }
Function Pct(A, B : LongInt) : LongInt;
Begin
  If B <= 0 Then Pct := 0
  Else If B < 20000000 Then Pct := (A * 100) Div B
  Else Pct := (A Div 1024) * 100 Div MaxI(1, B Div 1024);
End;

{ ==================================================================== }
{ Page de codes 850 : casse                                             }
{ ==================================================================== }

Const
  FoldN = 30;
  FoldUp : Array[1..FoldN] Of Byte = (128,142,143,144,146,153,154,157,165,181,182,183,199,209,210,211,212,
    214,215,216,222,224,226,227,229,232,233,234,235,237);
  FoldLo : Array[1..FoldN] Of Byte = (135,132,134,130,145,148,129,155,164,160,131,133,198,208,136,137,138,
    161,140,139,141,162,147,149,228,231,163,150,151,236);

Var
  Fold : Array[0..255] Of Byte;     { minuscule de chaque caractere }
  UpOf : Array[0..255] Of Byte;     { majuscule (ou le caractere lui-meme) }

Procedure InitTables;
Var K : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    Fold[K] := K;
    UpOf[K] := K;
  End;
  For K := 65 To 90 Do
  Begin
    Fold[K] := K + 32;
    UpOf[K + 32] := K;
  End;
  For K := 1 To FoldN Do
  Begin
    Fold[FoldUp[K]] := FoldLo[K];
    UpOf[FoldLo[K]] := FoldUp[K];
  End;
End;

{ ==================================================================== }
{ Donnees du fichier                                                    }
{ ==================================================================== }

Var
  Buf : PBytes;            { contenu (fichier en memoire) }
  ModF : PBytes;           { 1 : octet modifie (Nil avant la premiere modification) }
  Cap, FSize : LongInt;
  BigMode : Boolean;       { gros fichier lu par blocs (lecture seule) }
  BigH : LongInt;
  CacheBuf : PBytes;
  CacheOff, CacheLen : LongInt;
  SBuf : PBytes;           { morceau lu pour une recherche dans un gros fichier }
  SChunk, MemLimit : LongInt;
  FName : String;
  CurPos : LongInt;        { curseur }
  { annulation }
  UStack : Array[0..UndoMax - 1] Of TUndo;
  UCount, PoolTop, GrpCur, NextGrp : LongInt;
  Pool : PBytes;
  StateId, SavedId, NextId : LongInt;
  UndoLost : Boolean;
  { travail long : rendre la main a PM }
  Hab, Hmq : LongInt;
  Busy, Cancel : Boolean;
  LastPump : LongInt;
  BusyMsg : String;

Procedure PumpUI; Forward;

Procedure Pump(Const Info : String);
Begin
  If Hab = 0 Then Exit;
  If MsCount - LastPump < 60 Then Exit;
  BusyMsg := Info;
  PumpUI;
  LastPump := MsCount;
End;

Function Modified : Boolean;
Begin
  Modified := StateId <> SavedId;
End;

Function GetB(P : LongInt) : LongInt;
Var Act : LongInt;
Begin
  If Not BigMode Then
  Begin
    GetB := Buf^[P];
    Exit;
  End;
  If (P < CacheOff) Or (P >= CacheOff + CacheLen) Then
  Begin
    CacheOff := P And Not (CacheSz - 1);
    CacheLen := 0;
    Act := 0;
    If DosSetFilePtr(BigH, CacheOff, 0, LongInt(@Act)) = 0 Then
      If DosRead(BigH, LongInt(CacheBuf), CacheSz, LongInt(@CacheLen)) <> 0 Then CacheLen := 0;
    If (P < CacheOff) Or (P >= CacheOff + CacheLen) Then
    Begin
      GetB := 0;
      Exit;
    End;
  End;
  GetB := CacheBuf^[P - CacheOff];
End;

Function IsMod(P : LongInt) : Boolean;
Begin
  IsMod := (ModF <> Nil) And Not BigMode And (ModF^[P] <> 0);
End;

{ adresse de [Start, Start+Len) : dans le tampon, ou lu dans SBuf (Len <= SChunk + 512) }
Function ChunkPtr(Start, Len : LongInt) : LongInt;
Var Act, Got : LongInt;
Begin
  If Not BigMode Then
  Begin
    ChunkPtr := LongInt(Buf) + Start;
    Exit;
  End;
  Act := 0; Got := 0;
  If DosSetFilePtr(BigH, Start, 0, LongInt(@Act)) = 0 Then
    If DosRead(BigH, LongInt(SBuf), Len, LongInt(@Got)) <> 0 Then Got := 0;
  If Got < Len Then MemFill(LongInt(SBuf) + Got, Len - Got, 0);
  CacheLen := 0;
  ChunkPtr := LongInt(SBuf);
End;

{ --- annulation --- }

Procedure UFreeSnap(Var E : TUndo);
Begin
  If E.Kind = 4 Then
  Begin
    FreeBytes(E.SBuf);
    FreeBytes(E.SFlg);
    E.SBuf := Nil; E.SFlg := Nil;
  End;
End;

Function UDataSize(Const E : TUndo) : LongInt;
Begin
  If (E.Kind = 1) Or (E.Kind = 3) Then UDataSize := 2 * E.Len Else UDataSize := 0;
End;

Procedure UDropOldest;
Var D, K : LongInt;
Begin
  If UCount = 0 Then Exit;
  UFreeSnap(UStack[0]);
  D := UDataSize(UStack[0]);
  If D > 0 Then
  Begin
    MemMove(LongInt(Pool) + D, LongInt(Pool), PoolTop - D);
    PoolTop := PoolTop - D;
  End;
  For K := 1 To UCount - 1 Do
  Begin
    UStack[K - 1] := UStack[K];
    UStack[K - 1].DOff := UStack[K - 1].DOff - D;
  End;
  Dec(UCount);
End;

Procedure UClear;
Var K : LongInt;
Begin
  For K := 0 To UCount - 1 Do UFreeSnap(UStack[K]);
  UCount := 0;
  PoolTop := 0;
End;

Procedure EnsureFlags;
Begin
  If ModF = Nil Then
  Begin
    ModF := AllocBytes(Cap);
    If ModF <> Nil Then MemFill(LongInt(ModF), Cap, 0);
  End;
End;

{ enregistre l'etat avant une modification (Kind 1 ou 3 : octets et
  indicateurs de [Pos, Pos+Len) gardes dans la reserve) ; renvoie
  l'indice de l'element, ou -1 (trop gros : l'historique est perdu) }
Function UPush(Kind, Pos, Len : LongInt) : LongInt;
Var D, I : LongInt;
Begin
  UPush := -1;
  D := 0;
  If (Kind = 1) Or (Kind = 3) Then D := 2 * Len;
  If D > PoolMax Then
  Begin
    UClear;
    UndoLost := True;
    StateId := NextId;
    Inc(NextId);
    Exit;
  End;
  While (UCount >= UndoMax) Or (PoolTop + D > PoolMax) Do UDropOldest;
  I := UCount;
  UStack[I].Kind := Kind; UStack[I].Pos := Pos; UStack[I].Len := Len;
  UStack[I].DOff := PoolTop; UStack[I].Prev := StateId; UStack[I].CurB := CurPos;
  UStack[I].Grp := GrpCur; UStack[I].SBuf := Nil; UStack[I].SFlg := Nil;
  UStack[I].SSize := 0; UStack[I].SCap := 0;
  If D > 0 Then
  Begin
    MemMove(LongInt(Buf) + Pos, LongInt(Pool) + PoolTop, Len);
    If ModF <> Nil Then MemMove(LongInt(ModF) + Pos, LongInt(Pool) + PoolTop + Len, Len)
    Else MemFill(LongInt(Pool) + PoolTop + Len, Len, 0);
    PoolTop := PoolTop + D;
  End;
  Inc(UCount);
  StateId := NextId;
  Inc(NextId);
  UPush := I;
End;

Procedure GroupBegin;
Begin
  Inc(NextGrp);
  GrpCur := NextGrp;
End;

Procedure GroupEnd;
Begin
  GrpCur := 0;
End;

{ --- tampon --- }

Function EnsureCap(Need : LongInt) : Boolean;
Var NC : LongInt; NB, NF : PBytes;
Begin
  EnsureCap := True;
  If Need <= Cap Then Exit;
  NC := Need + Need Div 4 + 65536;
  NB := AllocBytes(NC);
  If NB = Nil Then
  Begin
    EnsureCap := False;
    Exit;
  End;
  NF := Nil;
  If ModF <> Nil Then
  Begin
    NF := AllocBytes(NC);
    If NF = Nil Then
    Begin
      FreeBytes(NB);
      EnsureCap := False;
      Exit;
    End;
    MemFill(LongInt(NF), NC, 0);
    MemMove(LongInt(ModF), LongInt(NF), FSize);
    FreeBytes(ModF);
    ModF := NF;
  End;
  MemMove(LongInt(Buf), LongInt(NB), FSize);
  FreeBytes(Buf);
  Buf := NB;
  Cap := NC;
End;

{ refrappe de N octets (dans le fichier) }
Function EdOverwrite(P, Src, N : LongInt) : Boolean;
Begin
  EdOverwrite := False;
  If BigMode Or (N <= 0) Or (P < 0) Or (P + N > FSize) Then Exit;
  EnsureFlags;
  If ModF = Nil Then Exit;
  Dummy := UPush(1, P, N);
  MemMove(Src, LongInt(Buf) + P, N);
  MemFill(LongInt(ModF) + P, N, 1);
  EdOverwrite := True;
End;

Function EdInsert(P, Src, N : LongInt) : Boolean;
Begin
  EdInsert := False;
  If BigMode Or (N <= 0) Or (P < 0) Or (P > FSize) Then Exit;
  If Not EnsureCap(FSize + N) Then Exit;
  EnsureFlags;
  If ModF = Nil Then Exit;
  Dummy := UPush(2, P, N);
  MemMove(LongInt(Buf) + P, LongInt(Buf) + P + N, FSize - P);
  MemMove(LongInt(ModF) + P, LongInt(ModF) + P + N, FSize - P);
  MemMove(Src, LongInt(Buf) + P, N);
  MemFill(LongInt(ModF) + P, N, 1);
  FSize := FSize + N;
  EdInsert := True;
End;

Function EdDelete(P, N : LongInt) : Boolean;
Begin
  EdDelete := False;
  If BigMode Or (N <= 0) Or (P < 0) Or (P + N > FSize) Then Exit;
  EnsureFlags;
  If ModF = Nil Then Exit;
  Dummy := UPush(3, P, N);
  MemMove(LongInt(Buf) + P + N, LongInt(Buf) + P, FSize - P - N);
  MemMove(LongInt(ModF) + P + N, LongInt(ModF) + P, FSize - P - N);
  FSize := FSize - N;
  EdDelete := True;
End;

{ ecriture a partir de P : refrappe jusqu'a la fin, puis ajout }
Function EdWrite(P, Src, N : LongInt) : Boolean;
Var A : LongInt; Ok : Boolean;
Begin
  A := MinI(N, FSize - P);
  If A < 0 Then A := 0;
  GroupBegin;
  Ok := True;
  If A > 0 Then Ok := EdOverwrite(P, Src, A);
  If Ok And (N > A) Then Ok := EdInsert(P + A, Src + A, N - A);
  GroupEnd;
  EdWrite := Ok;
End;

{ annule la derniere modification (ou le dernier groupe) }
Function UndoOne : Boolean;
Var G : LongInt; E : TUndo;
Begin
  UndoOne := False;
  If (UCount = 0) Or BigMode Then Exit;
  G := UStack[UCount - 1].Grp;
  Repeat
    E := UStack[UCount - 1];
    Dec(UCount);
    Case E.Kind Of
      1 :
        Begin
          MemMove(LongInt(Pool) + E.DOff, LongInt(Buf) + E.Pos, E.Len);
          If ModF <> Nil Then MemMove(LongInt(Pool) + E.DOff + E.Len, LongInt(ModF) + E.Pos, E.Len);
        End;
      2 :
        Begin
          MemMove(LongInt(Buf) + E.Pos + E.Len, LongInt(Buf) + E.Pos, FSize - E.Pos - E.Len);
          If ModF <> Nil Then MemMove(LongInt(ModF) + E.Pos + E.Len, LongInt(ModF) + E.Pos, FSize - E.Pos - E.Len);
          FSize := FSize - E.Len;
        End;
      3 :
        If EnsureCap(FSize + E.Len) Then
        Begin
          MemMove(LongInt(Buf) + E.Pos, LongInt(Buf) + E.Pos + E.Len, FSize - E.Pos);
          MemMove(LongInt(Pool) + E.DOff, LongInt(Buf) + E.Pos, E.Len);
          If ModF <> Nil Then
          Begin
            MemMove(LongInt(ModF) + E.Pos, LongInt(ModF) + E.Pos + E.Len, FSize - E.Pos);
            MemMove(LongInt(Pool) + E.DOff + E.Len, LongInt(ModF) + E.Pos, E.Len);
          End;
          FSize := FSize + E.Len;
        End;
      4 :
        Begin
          FreeBytes(Buf);
          FreeBytes(ModF);
          Buf := E.SBuf; ModF := E.SFlg; FSize := E.SSize; Cap := E.SCap;
        End;
    End;
    PoolTop := E.DOff;
    StateId := E.Prev;
    CurPos := E.CurB;
  Until (G = 0) Or (UCount = 0) Or (UStack[UCount - 1].Grp <> G);
  UndoOne := True;
End;

{ --- fichiers --- }

Var
  LastErr : LongInt;

Procedure CloseData;
Begin
  If BigMode And (BigH <> 0) Then Dummy := DosClose(BigH);
  BigH := 0;
  BigMode := False;
  UClear;
  FreeBytes(ModF);
  ModF := Nil;
  CacheOff := 0; CacheLen := 0;
End;

{ tampon vide (nouveau fichier) }
Function NewData : Boolean;
Begin
  CloseData;
  If (Buf = Nil) Or (Cap < 65536) Then
  Begin
    FreeBytes(Buf);
    Cap := 65536;
    Buf := AllocBytes(Cap);
  End;
  FSize := 0;
  StateId := 0; SavedId := 0; NextId := 1; UndoLost := False;
  CurPos := 0;
  NewData := Buf <> Nil;
End;

{ ouvre un fichier : en memoire (<= MemLimit) ou par blocs }
Function LoadFile(Const N : String) : Boolean;
Var H, Act, Sz, Got, K, Part, R : LongInt; NB : PBytes;
Begin
  LoadFile := False;
  H := 0; Act := 0;
  R := DosOpen(Z(N), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0);
  If R <> 0 Then
  Begin
    LastErr := R;
    Exit;
  End;
  Sz := 0;
  If DosSetFilePtr(H, 0, 2, LongInt(@Sz)) <> 0 Then Sz := 0;
  Dummy := DosSetFilePtr(H, 0, 0, LongInt(@Act));
  If Sz < 0 Then Sz := 0;
  If Sz > MemLimit Then
  Begin
    CloseData;
    BigMode := True;
    BigH := H;
    FSize := Sz;
    CacheOff := 0; CacheLen := 0;
    StateId := 0; SavedId := 0; NextId := 1; UndoLost := False;
    CurPos := 0;
    LoadFile := True;
    Exit;
  End;
  NB := AllocBytes(Sz + Sz Div 4 + 65536);
  If NB = Nil Then
  Begin
    Dummy := DosClose(H);
    LastErr := 8;
    Exit;
  End;
  K := 0; R := 0;
  While (K < Sz) And (R = 0) Do
  Begin
    Part := MinI(1048576, Sz - K);
    Got := 0;
    R := DosRead(H, LongInt(NB) + K, Part, LongInt(@Got));
    If (R = 0) And (Got <= 0) Then R := 30;
    K := K + Got;
  End;
  Dummy := DosClose(H);
  If R <> 0 Then
  Begin
    FreeBytes(NB);
    LastErr := R;
    Exit;
  End;
  CloseData;
  FreeBytes(Buf);
  Buf := NB;
  Cap := Sz + Sz Div 4 + 65536;
  FSize := Sz;
  StateId := 0; SavedId := 0; NextId := 1; UndoLost := False;
  CurPos := 0;
  LoadFile := True;
End;

{ ecrit [A, A+N) du fichier courant dans le fichier Nm }
Function WriteRange(Const Nm : String; A, N : LongInt) : LongInt;
Var H, Act, R, W, K, Part : LongInt;
Begin
  H := 0; Act := 0;
  R := DosOpen(Z(Nm), LongInt(@H), LongInt(@Act), N, 0, $12, $41, 0);
  If R <> 0 Then
  Begin
    WriteRange := R;
    Exit;
  End;
  K := 0;
  While (K < N) And (R = 0) Do
  Begin
    Part := MinI(SChunk, N - K);
    W := 0;
    R := DosWrite(H, ChunkPtr(A + K, Part), Part, LongInt(@W));
    If (R = 0) And (W <> Part) Then R := 39;
    K := K + Part;
  End;
  Dummy := DosClose(H);
  WriteRange := R;
End;

Function SaveFile(Const Nm : String) : LongInt;
Var R : LongInt;
Begin
  R := WriteRange(Nm, 0, FSize);
  If (R = 0) And Not BigMode Then
  Begin
    SavedId := StateId;
    If ModF <> Nil Then MemFill(LongInt(ModF), FSize, 0);
  End;
  SaveFile := R;
End;

{ --- analyse --- }

{ suite hexadecimale : "4D 5A 90", "4d5a90", "0x4D,0x5A", "4D-5A" ;
  un groupe de longueur impaire n'est permis que d'un seul chiffre }
Function ParseHexBuf(A, N, Dst, Max : LongInt; Var Cnt : LongInt) : Boolean;
Var K, J, D, L, C : LongInt; Tok : String;
Begin
  ParseHexBuf := False;
  Cnt := 0;
  K := 0;
  While K < N Do
  Begin
    C := RdB(A + K);
    If (C = 32) Or (C = 9) Or (C = 13) Or (C = 10) Or (C = 44) Or (C = 58) Or (C = 45) Or (C = 59) Then
    Begin
      Inc(K);
      Continue;
    End;
    Tok := '';
    While (K < N) And (Length(Tok) < 250) Do
    Begin
      C := RdB(A + K);
      If (C = 32) Or (C = 9) Or (C = 13) Or (C = 10) Or (C = 44) Or (C = 58) Or (C = 45) Or (C = 59) Then Break;
      Tok := Tok + Chr(C);
      Inc(K);
    End;
    If (Length(Tok) > 2) And (Tok[1] = '0') And ((Tok[2] = 'x') Or (Tok[2] = 'X')) Then Delete(Tok, 1, 2);
    If (Length(Tok) = 3) And ((Tok[3] = 'h') Or (Tok[3] = 'H')) Then Delete(Tok, 3, 1);
    L := Length(Tok);
    If L = 0 Then Exit;
    If L = 1 Then Tok := '0' + Tok
    Else If Odd(L) Then Exit;
    J := 1;
    While J < Length(Tok) Do
    Begin
      D := HexDigit(Tok[J]);
      C := HexDigit(Tok[J + 1]);
      If (D < 0) Or (C < 0) Then Exit;
      If Cnt >= Max Then Exit;
      WrB(Dst + Cnt, D * 16 + C);
      Inc(Cnt);
      J := J + 2;
    End;
  End;
  ParseHexBuf := Cnt > 0;
End;

Var
  TmpS : Array[0..299] Of Byte;

Function ParseHex(Const S : String; Dst, Max : LongInt; Var Cnt : LongInt) : Boolean;
Begin
  PutZ(LongInt(@TmpS), S);
  ParseHex := ParseHexBuf(LongInt(@TmpS), Length(S), Dst, Max, Cnt);
End;

{ offset : 1A2B (DefHex) ou 1234 ; 0x1A, 1Ah : hexadecimal ; #26 : decimal }
Function ParseOffset(S : String; DefHex : Boolean; Var V : LongInt) : Boolean;
Var Hx : Boolean; K, D, N : LongInt;
Begin
  ParseOffset := False;
  S := Trim(S);
  Hx := DefHex;
  If (Length(S) > 2) And (S[1] = '0') And ((S[2] = 'x') Or (S[2] = 'X')) Then
  Begin
    Delete(S, 1, 2);
    Hx := True;
  End
  Else If (Length(S) > 1) And ((S[Length(S)] = 'h') Or (S[Length(S)] = 'H')) Then
  Begin
    Delete(S, Length(S), 1);
    Hx := True;
  End
  Else If (Length(S) > 1) And (S[1] = '#') Then
  Begin
    Delete(S, 1, 1);
    Hx := False;
  End;
  S := Trim(S);
  If S = '' Then Exit;
  V := 0; N := 0;
  For K := 1 To Length(S) Do
  Begin
    If S[K] = ' ' Then Continue;
    If Hx Then
    Begin
      D := HexDigit(S[K]);
      If (D < 0) Or (N >= 8) Then Exit;
      If (N = 7) And (V >= $8000000) Then Exit;
      V := V * 16 + D;
    End
    Else
    Begin
      If (S[K] < '0') Or (S[K] > '9') Then Exit;
      If V > 214748363 Then Exit;
      V := V * 10 + Ord(S[K]) - 48;
    End;
    Inc(N);
  End;
  ParseOffset := N > 0;
End;

{ --- recherche --- }

Var
  Pat : Array[0..255] Of Byte;
  PatLen : LongInt;
  PatIC : Boolean;        { casse ignoree (texte) }

Procedure SetPatText(Const S : String; CaseS : Boolean);
Var K : LongInt;
Begin
  PatLen := Length(S);
  For K := 1 To PatLen Do Pat[K - 1] := Ord(S[K]);
  PatIC := Not CaseS;
  If PatIC Then
    For K := 0 To PatLen - 1 Do Pat[K] := Fold[Pat[K]];
End;

Function SetPatHex(Const S : String) : Boolean;
Var N : LongInt;
Begin
  SetPatHex := False;
  If Not ParseHex(S, LongInt(@Pat), 255, N) Then Exit;
  PatLen := N;
  PatIC := False;
  SetPatHex := True;
End;

Function MatchAt(A : LongInt) : Boolean;
Var K : LongInt; Q : PBytes;
Begin
  MatchAt := False;
  Q := Pointer(A);
  If PatIC Then
  Begin
    For K := 0 To PatLen - 1 Do
      If Fold[Q^[K]] <> Pat[K] Then Exit;
  End
  Else
    For K := 0 To PatLen - 1 Do
      If Q^[K] <> Pat[K] Then Exit;
  MatchAt := True;
End;

{ premiere position >= Start (vers le bas) ou <= Start (vers le haut)
  ou le motif se trouve, en restant dans [Lo, Hi] (positions de depart) ;
  -1 : absent ; -2 : arrete (Echap) }
Function FindFrom(Start : LongInt; Down : Boolean; Lo, Hi : LongInt) : LongInt;
Var P, N, I, A, B0, B1, J : LongInt; Q : PBytes;
Begin
  FindFrom := -1;
  If (PatLen <= 0) Or (FSize < PatLen) Then Exit;
  Hi := MinI(Hi, FSize - PatLen);
  Lo := MaxI(Lo, 0);
  B0 := Pat[0]; B1 := B0;
  If PatIC Then B1 := UpOf[B0];
  If Down Then
  Begin
    P := MaxI(Start, Lo);
    While P <= Hi Do
    Begin
      N := MinI(SChunk, Hi - P + 1);
      A := ChunkPtr(P, N + PatLen - 1);
      Q := Pointer(A);
      I := 0;
      While I < N Do
      Begin
        If Not PatIC Then
        Begin
          J := ScanByte(A + I, N - I, B0);
          If J < 0 Then Break;
          I := I + J;
        End
        Else If (Q^[I] <> B0) And (Q^[I] <> B1) Then
        Begin
          Inc(I);
          Continue;
        End;
        If MatchAt(A + I) Then
        Begin
          FindFrom := P + I;
          Exit;
        End;
        Inc(I);
      End;
      P := P + N;
      Pump(TL('Recherche... ', 'Searching... ') + IStr(Pct(P, FSize)) + ' %');
      If Cancel Then
      Begin
        FindFrom := -2;
        Exit;
      End;
    End;
  End
  Else
  Begin
    P := MinI(Start, Hi);
    While P >= Lo Do
    Begin
      N := MinI(SChunk, P - Lo + 1);
      A := ChunkPtr(P - N + 1, N + PatLen - 1);
      Q := Pointer(A);
      For I := N - 1 DownTo 0 Do
        If (Q^[I] = B0) Or (Q^[I] = B1) Then
          If MatchAt(A + I) Then
          Begin
            FindFrom := P - N + 1 + I;
            Exit;
          End;
      P := P - N;
      Pump(TL('Recherche... ', 'Searching... ') + IStr(100 - Pct(P, FSize)) + ' %');
      If Cancel Then
      Begin
        FindFrom := -2;
        Exit;
      End;
    End;
  End;
End;

{ remplace toutes les occurrences (fichier en memoire) par Rep[0..RepLen-1] ;
  une seule etape d'annulation (instantane de l'ancien tampon) ; -1 : memoire
  insuffisante, -2 : arrete }
Function ReplaceAll(Rep, RepLen : LongInt) : LongInt;
Var Cnt, P, F, NS, NC, O, I : LongInt; NB, NF : PBytes; K : LongInt;
Begin
  ReplaceAll := 0;
  If BigMode Or (PatLen <= 0) Then Exit;
  Cnt := 0; P := 0;
  Repeat
    F := FindFrom(P, True, 0, FSize);
    If F = -2 Then
    Begin
      ReplaceAll := -2;
      Exit;
    End;
    If F >= 0 Then
    Begin
      Inc(Cnt);
      P := F + PatLen;
    End;
  Until F < 0;
  If Cnt = 0 Then Exit;
  NS := FSize + Cnt * (RepLen - PatLen);
  NC := NS + NS Div 4 + 65536;
  NB := AllocBytes(NC);
  NF := AllocBytes(NC);
  If (NB = Nil) Or (NF = Nil) Then
  Begin
    FreeBytes(NB); FreeBytes(NF);
    ReplaceAll := -1;
    Exit;
  End;
  MemFill(LongInt(NF), NC, 0);
  P := 0; O := 0;
  Repeat
    F := FindFrom(P, True, 0, FSize);
    If F < 0 Then F := FSize;
    MemMove(LongInt(Buf) + P, LongInt(NB) + O, F - P);
    If ModF <> Nil Then MemMove(LongInt(ModF) + P, LongInt(NF) + O, F - P);
    O := O + F - P;
    If F < FSize Then
    Begin
      MemMove(Rep, LongInt(NB) + O, RepLen);
      MemFill(LongInt(NF) + O, RepLen, 1);
      O := O + RepLen;
      P := F + PatLen;
    End
    Else P := FSize;
  Until P >= FSize;
  { un seul instantane dans l'historique : les plus anciens elements s'en vont }
  Repeat
    K := -1;
    For I := 0 To UCount - 1 Do
      If UStack[I].Kind = 4 Then K := I;
    If K >= 0 Then UDropOldest;
  Until K < 0;
  I := UPush(4, 0, 0);
  If I >= 0 Then
  Begin
    UStack[I].SBuf := Buf; UStack[I].SFlg := ModF; UStack[I].SSize := FSize; UStack[I].SCap := Cap;
    If ModF = Nil Then
    Begin
      UStack[I].SFlg := AllocBytes(Cap);
      If UStack[I].SFlg <> Nil Then MemFill(LongInt(UStack[I].SFlg), Cap, 0);
    End;
  End
  Else
  Begin
    FreeBytes(Buf);
    FreeBytes(ModF);
  End;
  Buf := NB; ModF := NF; FSize := NS; Cap := NC;
  ReplaceAll := Cnt;
End;

{ --- interpretation des donnees a l'offset P --- }

Function GetLE(P, N : LongInt) : LongInt;
Var K, V : LongInt;
Begin
  V := 0;
  For K := N - 1 DownTo 0 Do V := (V Shl 8) Or GetB(P + K);
  GetLE := V;
End;

Function GetBE(P, N : LongInt) : LongInt;
Var K, V : LongInt;
Begin
  V := 0;
  For K := 0 To N - 1 Do V := (V Shl 8) Or GetB(P + K);
  GetBE := V;
End;

Function S8(V : LongInt) : LongInt;
Begin
  If V >= 128 Then S8 := V - 256 Else S8 := V;
End;

Function S16(V : LongInt) : LongInt;
Begin
  If V >= 32768 Then S16 := V - 65536 Else S16 := V;
End;

{ ==================================================================== }
{ Essais (/TEST) : resultats sur le port serie COM1                     }
{ ==================================================================== }

Var
  TNum, TOk : LongInt;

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

Procedure Check(Const Nm : String; Ok : Boolean; Const Info : String);
Begin
  Inc(TNum);
  If Ok Then
  Begin
    Inc(TOk);
    Log('  ok     ' + Nm);
  End
  Else Log('  ECHEC  ' + Nm + '  (' + Info + ')');
End;

{ contenu du tampon en texte (pour comparer) }
Function BufStr : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To MinI(FSize, 255) - 1 Do S := S + Chr(GetB(K));
  BufStr := S;
End;

Procedure LoadStr(Const S : String);
Var K : LongInt;
Begin
  If Not NewData Then Exit;
  For K := 1 To Length(S) Do Buf^[K - 1] := Ord(S[K]);
  FSize := Length(S);
End;

Function ModCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  If ModF <> Nil Then
    For K := 0 To FSize - 1 Do
      If ModF^[K] <> 0 Then Inc(N);
  ModCount := N;
End;

Function TmpName(Const Nm : String) : String;
Var T : String;
Begin
  T := GetEnvS('TEMP');
  If T = '' Then T := GetEnvS('TMP');
  If (T = '') Or (Length(T) < 2) Then T := 'C:\';
  If T[Length(T)] <> '\' Then T := T + '\';
  TmpName := T + Nm;
End;

Procedure RunTests;
Var S, T1 : String; B : Array[0..63] Of Byte; N, F, K, V, T0, Ms, R : LongInt; Ok : Boolean;
Begin
  TNum := 0; TOk := 0;
  Log('HEXEDIT /TEST : debut');
  { --- conversions --- }
  UpperHex := True;
  Check('HexB(255) = FF', HexB(255) = 'FF', HexB(255));
  Check('HexB(10) = 0A', HexB(10) = '0A', HexB(10));
  Check('HexL(12345678h, 8)', HexL($12345678, 8) = '12345678', HexL($12345678, 8));
  Check('HexL(-1, 8) = FFFFFFFF', HexL(-1, 8) = 'FFFFFFFF', HexL(-1, 8));
  UpperHex := False;
  Check('HexB minuscules', HexB($AB) = 'ab', HexB($AB));
  UpperHex := True;
  Check('BinB(4Dh) = 01001101', BinB($4D) = '01001101', BinB($4D));
  Check('UStr(-1) = 4294967295', UStr(-1) = '4294967295', UStr(-1));
  Check('UStr(80000000h)', UStr(LongInt($80000000)) = '2147483648', UStr(LongInt($80000000)));
  Check('NStr(1234567)', NStr(1234567) = '1 234 567', NStr(1234567));
  { --- suites hexadecimales --- }
  Ok := ParseHex('4D 5A 90', LongInt(@B), 64, N);
  Check('ParseHex "4D 5A 90"', Ok And (N = 3) And (B[0] = $4D) And (B[1] = $5A) And (B[2] = $90), IStr(N));
  Ok := ParseHex('4d5a90', LongInt(@B), 64, N);
  Check('ParseHex "4d5a90"', Ok And (N = 3) And (B[2] = $90), IStr(N));
  Ok := ParseHex('0x4D,0x5A', LongInt(@B), 64, N);
  Check('ParseHex "0x4D,0x5A"', Ok And (N = 2) And (B[1] = $5A), IStr(N));
  Ok := ParseHex('A 0 ff', LongInt(@B), 64, N);
  Check('ParseHex "A 0 ff"', Ok And (N = 3) And (B[0] = $0A) And (B[1] = 0) And (B[2] = $FF), IStr(N));
  Check('ParseHex "4G" refuse', Not ParseHex('4G', LongInt(@B), 64, N), '');
  Check('ParseHex "4D5" refuse', Not ParseHex('4D5', LongInt(@B), 64, N), '');
  Check('ParseHex "" refuse', Not ParseHex('', LongInt(@B), 64, N), '');
  Check('ParseOffset "1A2B" hex', ParseOffset('1A2B', True, V) And (V = $1A2B), IStr(V));
  Check('ParseOffset "1234" dec', ParseOffset('1234', False, V) And (V = 1234), IStr(V));
  Check('ParseOffset "0x10"', ParseOffset('0x10', False, V) And (V = 16), IStr(V));
  Check('ParseOffset "10h"', ParseOffset('10h', False, V) And (V = 16), IStr(V));
  Check('ParseOffset "#16"', ParseOffset('#16', True, V) And (V = 16), IStr(V));
  Check('ParseOffset "12Z" refuse', Not ParseOffset('12Z', True, V), '');
  Check('ParseOffset "123456789" hex refuse', Not ParseOffset('123456789', True, V), '');
  { --- recherche --- }
  LoadStr('MZ'#144#0'Bonjour le monde, BONJOUR encore'#0#255'fin');
  SetPatText('MZ', True);
  Check('texte au debut', FindFrom(0, True, 0, FSize) = 0, IStr(FindFrom(0, True, 0, FSize)));
  SetPatText('monde', True);
  Check('texte au milieu', FindFrom(0, True, 0, FSize) = 15, IStr(FindFrom(0, True, 0, FSize)));
  SetPatText('fin', True);
  Check('texte a la fin', FindFrom(0, True, 0, FSize) = FSize - 3, IStr(FindFrom(0, True, 0, FSize)));
  SetPatText('absent', True);
  Check('texte absent', FindFrom(0, True, 0, FSize) = -1, IStr(FindFrom(0, True, 0, FSize)));
  SetPatText('bonjour', True);
  Check('casse respectee', FindFrom(0, True, 0, FSize) = -1, IStr(FindFrom(0, True, 0, FSize)));
  SetPatText('bonjour', False);
  F := FindFrom(0, True, 0, FSize);
  Check('casse ignoree (1re)', F = 4, IStr(F));
  F := FindFrom(F + 1, True, 0, FSize);
  Check('casse ignoree (suivante)', F = 22, IStr(F));
  F := FindFrom(FSize - 1, False, 0, FSize);
  Check('vers le haut', F = 22, IStr(F));
  F := FindFrom(21, False, 0, FSize);
  Check('vers le haut (precedente)', F = 4, IStr(F));
  Check('hex "00 FF"', SetPatHex('00 FF') And (FindFrom(0, True, 0, FSize) = FSize - 5), IStr(FindFrom(0, True, 0, FSize)));
  Check('hex "4D 5A 90"', SetPatHex('4D 5A 90') And (FindFrom(0, True, 0, FSize) = 0), '');
  Check('hex absent "FF FF"', SetPatHex('FF FF') And (FindFrom(0, True, 0, FSize) = -1), '');
  SetPatText('e', True);
  F := FindFrom(0, True, 0, 10);
  Check('limite Hi respectee', F = -1, IStr(F));
  { recherche par morceaux (un motif a cheval sur deux morceaux) }
  SChunk := 16;
  SetPatText('monde', True);
  F := FindFrom(0, True, 0, FSize);
  Check('morceaux de 16 : vers le bas', F = 15, IStr(F));
  F := FindFrom(FSize - 1, False, 0, FSize);
  Check('morceaux de 16 : vers le haut', F = 15, IStr(F));
  SChunk := SChunkMax;
  { --- edition --- }
  LoadStr('ABCDEFGH');
  CurPos := 0;
  B[0] := Ord('x');
  Check('refrappe', EdOverwrite(2, LongInt(@B), 1) And (BufStr = 'ABxDEFGH'), BufStr);
  Check('modifie', Modified And (ModCount = 1) And IsMod(2), IStr(ModCount));
  B[0] := 1; B[1] := 2; B[2] := 3;
  Check('insertion de 3 octets', EdInsert(4, LongInt(@B), 3) And (BufStr = 'ABxD'#1#2#3'EFGH') And (FSize = 11), BufStr);
  Check('suppression de 2 octets', EdDelete(0, 2) And (BufStr = 'xD'#1#2#3'EFGH') And (FSize = 9), BufStr);
  B[0] := Ord('!'); B[1] := Ord('?');
  Check('ecriture au-dela de la fin', EdWrite(8, LongInt(@B), 2) And (BufStr = 'xD'#1#2#3'EFG!?'), BufStr);
  Check('annuler ecriture (groupe)', UndoOne And (BufStr = 'xD'#1#2#3'EFGH'), BufStr);
  Check('annuler suppression', UndoOne And (BufStr = 'ABxD'#1#2#3'EFGH'), BufStr);
  Check('annuler insertion', UndoOne And (BufStr = 'ABxDEFGH'), BufStr);
  Check('annuler refrappe', UndoOne And (BufStr = 'ABCDEFGH') And Not Modified, BufStr);
  Check('plus rien a annuler', Not UndoOne, '');
  Check('aucun octet marque', ModCount = 0, IStr(ModCount));
  { remplissage d'un bloc }
  For K := 0 To 3 Do B[K] := $AA;
  Check('remplir 4 octets', EdOverwrite(1, LongInt(@B), 4) And (BufStr = 'A'#$AA#$AA#$AA#$AA'FGH'), BufStr);
  Check('annuler remplir', UndoOne And (BufStr = 'ABCDEFGH'), BufStr);
  { remplacement de tout (longueur differente) }
  LoadStr('un chat, deux chats, trois CHATS');
  SetPatText('chat', False);
  S := 'chien';
  PutZ(LongInt(@B), S);
  K := ReplaceAll(LongInt(@B), 5);
  Check('remplacer tout : 3', K = 3, IStr(K));
  Check('remplacer tout : texte', BufStr = 'un chien, deux chiens, trois chienS', BufStr);
  Check('annuler remplacer tout', UndoOne And (BufStr = 'un chat, deux chats, trois CHATS') And Not Modified, BufStr);
  { historique plein : les plus anciens sont oublies }
  LoadStr('0123456789');
  For K := 1 To UndoMax + 20 Do
  Begin
    B[0] := 48 + (K Mod 10);
    If EdOverwrite(K Mod 10, LongInt(@B), 1) Then ;
  End;
  Check('historique limite a ' + IStr(UndoMax), UCount = UndoMax, IStr(UCount));
  K := 0;
  While UndoOne Do Inc(K);
  Check('annulations possibles', K = UndoMax, IStr(K));
  { --- enregistrement puis relecture --- }
  LoadStr('Essai HEXEDIT'#0#1#2#255);
  B[0] := Ord('e');
  If EdOverwrite(0, LongInt(@B), 1) Then ;
  T1 := TmpName('HEXTEST.TMP');
  R := SaveFile(T1);
  Check('enregistrer ' + T1, (R = 0) And Not Modified, IStr(R));
  S := BufStr;
  Check('relire', LoadFile(T1) And (FSize = 17) And (BufStr = S) And Not BigMode, IStr(FSize));
  { lecture par blocs : limite abaissee }
  LoadStr('');
  For K := 0 To 19999 Do Buf^[K] := K And 255;
  FSize := 20000;
  Buf^[CacheSz Div 8] := 0;
  S := 'aiguille';
  For K := 1 To Length(S) Do Buf^[12000 + K - 1] := Ord(S[K]);
  R := SaveFile(T1);
  Check('enregistrer 20000 octets', R = 0, IStr(R));
  MemLimit := 10000;
  SChunk := 4096;
  Ok := LoadFile(T1);
  Check('gros fichier : lecture par blocs', Ok And BigMode And (FSize = 20000), IStr(FSize));
  Check('gros fichier : octets', (GetB(0) = 0) And (GetB(300) = 300 And 255) And (GetB(19999) = 19999 And 255) And
        (GetB(12000) = Ord('a')), IStr(GetB(300)));
  SetPatText('AIGUILLE', False);
  F := FindFrom(0, True, 0, FSize);
  Check('gros fichier : recherche (morceaux de 4096)', F = 12000, IStr(F));
  F := FindFrom(FSize - 1, False, 0, FSize);
  Check('gros fichier : recherche vers le haut', F = 12000, IStr(F));
  Check('gros fichier : refrappe refusee', Not EdOverwrite(0, LongInt(@B), 1), '');
  R := WriteRange(TmpName('HEXTEST2.TMP'), 11990, 30);
  MemLimit := MemLimit0;
  Ok := LoadFile(TmpName('HEXTEST2.TMP'));
  Check('bloc enregistre (30 octets)', Ok And (FSize = 30) And (GetB(10) = Ord('a')) And (GetB(0) = 11990 And 255),
        IStr(FSize));
  SChunk := SChunkMax;
  Dummy := DosDelete(Z(T1));
  Dummy := DosDelete(Z(TmpName('HEXTEST2.TMP')));
  { --- interpretation --- }
  LoadStr(#$FE#$FF#$12#$34#$56#$78);
  Check('mot LE', GetLE(0, 2) = $FFFE, HexL(GetLE(0, 2), 4));
  Check('mot LE signe', S16(GetLE(0, 2)) = -2, IStr(S16(GetLE(0, 2))));
  Check('mot BE signe', S16(GetBE(0, 2)) = -257, IStr(S16(GetBE(0, 2))));
  Check('double mot LE', GetLE(2, 4) = $78563412, HexL(GetLE(2, 4), 8));
  Check('double mot BE', GetBE(2, 4) = $12345678, HexL(GetBE(2, 4), 8));
  Check('octet signe', S8(GetB(0)) = -2, IStr(S8(GetB(0))));
  { --- vitesse de la recherche --- }
  FreeBytes(Buf);
  Cap := 4194304 + 65536;
  Buf := AllocBytes(Cap);
  If Buf <> Nil Then
  Begin
    MemFill(LongInt(Buf), 4194304, Ord('a'));
    FSize := 4194304;
    SetPatText('zz', True);
    T0 := MsCount;
    F := FindFrom(0, True, 0, FSize);
    Ms := MsCount - T0;
    Check('4 Mo, absent (casse respectee) : ' + IStr(Ms) + ' ms', F = -1, IStr(F));
    SetPatText('ab', False);
    T0 := MsCount;
    F := FindFrom(0, True, 0, FSize);
    Ms := MsCount - T0;
    Check('4 Mo, absent (casse ignoree, chaque octet candidat) : ' + IStr(Ms) + ' ms', F = -1, IStr(F));
    Buf^[4194300] := Ord('z'); Buf^[4194301] := Ord('z');
    SetPatText('zz', True);
    F := FindFrom(0, True, 0, FSize);
    Check('4 Mo, trouve pres de la fin', F = 4194300, IStr(F));
    B[0] := 1;
    T0 := MsCount;
    Ok := EdInsert(1, LongInt(@B), 1);
    Ms := MsCount - T0;
    Check('4 Mo, insertion au debut : ' + IStr(Ms) + ' ms', Ok And (FSize = 4194305) And (Buf^[1] = 1), '');
  End
  Else Check('allocation de 4 Mo', False, '');
  Log('HEXEDIT /TEST : ' + IStr(TOk) + ' reussis, ' + IStr(TNum - TOk) + ' echoues');
  Log('HEXEDIT /TEST : fin');
End;

{ ==================================================================== }
{ Fenetre                                                               }
{ ==================================================================== }

Var
  Frame, Client, MenuH, CtxMenu, SbH : LongInt;
  CliW, CliH, Rows, BPL, TopLine, Nib : LongInt;
  InAsc, SelOn, EditMode, InsMode, Cp850, Dragging : Boolean;
  SelAnc : LongInt;
  StatMsg : String;
  Hps : LongInt;
  TxtBuf : Array[0..511] Of Byte;
  MsgBuf : Array[0..4095] Of Byte;
  MsgLen : LongInt;
  MnTpl : Array[0..4095] Of Byte;
  MnLen, MnCnt, MnSubOuter, MnSubHdr : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  SbK : LongInt;          { lignes par graduation de la barre de defilement }
  { recherche }
  FindS, ReplS : String;
  FindHex, FindCase, FindDown, HaveFind : Boolean;
  { dialogues }
  DlgFr, DlgCl, DlgW, DlgH, DlgEnd, DlgKind : LongInt;
  DlgReg : Boolean;
  ExeDir : String;

{ --- messages --- }

Procedure MClr;
Begin
  MsgLen := 0;
End;

Procedure MAddS(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If MsgLen < 4000 Then
    Begin
      MsgBuf[MsgLen] := Ord(S[K]);
      Inc(MsgLen);
    End;
End;

Function MShow(Const Cap : String; Fl : LongInt) : LongInt;
Var Ow : LongInt;
Begin
  MsgBuf[MsgLen] := 0;
  If DlgFr <> 0 Then Ow := DlgFr Else Ow := Frame;
  MShow := WinMessageBox(HWND_DESKTOP, Ow, LongInt(@MsgBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Function AppTitle : String;
Begin
  AppTitle := TL('Editeur Hex', 'Hex Editor');
End;

Function Ask(Const Text : String; Fl : LongInt) : LongInt;
Begin
  MClr;
  MAddS(Text);
  Ask := MShow(AppTitle, Fl);
End;

Function ErrText(R : LongInt) : String;
Begin
  Case R Of
    2 : ErrText := TL('fichier introuvable', 'file not found');
    3 : ErrText := TL('chemin introuvable', 'path not found');
    5 : ErrText := TL('acc'#138's refus'#130, 'access denied');
    8 : ErrText := TL('m'#130'moire insuffisante', 'not enough memory');
    19 : ErrText := TL('disque prot'#130'g'#130' en '#130'criture', 'write-protected disk');
    32 : ErrText := TL('fichier utilis'#130' par un autre programme', 'sharing violation');
    39, 112 : ErrText := TL('disque plein', 'disk full');
  Else
    ErrText := TL('erreur ', 'error ') + IStr(R);
  End;
End;

Function FileExists(Const N : String) : Boolean;
Var H, C, Rc : LongInt; FB : Array[0..319] Of Byte;
Begin
  H := -1; C := 1;
  Rc := DosFindFirst(Z(N), LongInt(@H), $07, LongInt(@FB), 320, LongInt(@C), 1);
  If H <> -1 Then Dummy := DosFindClose(H);
  FileExists := (Rc = 0) And (C > 0);
End;

Function DirExists(S : String) : Boolean;
Var H, C, Rc, D, Map : LongInt; FB : Array[0..319] Of Byte;
Begin
  DirExists := False;
  S := Trim(S);
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Length(S) = 3) And (S[2] = ':') And (S[3] = '\') Then
  Begin
    D := 0; Map := 0;
    Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Map));
    D := Ord(UpCase(S[1])) - 65;
    DirExists := (D >= 0) And (D < 26) And ((Map And (1 Shl D)) <> 0);
    Exit;
  End;
  While (Length(S) > 3) And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  H := -1; C := 1;
  Rc := DosFindFirst(Z(S), LongInt(@H), $37, LongInt(@FB), 320, LongInt(@C), 1);
  If H <> -1 Then Dummy := DosFindClose(H);
  DirExists := (Rc = 0) And (C > 0) And ((FB[24] And $10) <> 0);
End;

{ repertoire courant (avec \ final) }
Function CurDir : String;
Var D, Map, L : LongInt; B : Array[0..299] Of Byte; S : String;
Begin
  D := 0; Map := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Map));
  If (D < 1) Or (D > 26) Then D := 3;
  L := 260;
  FillChar(B, SizeOf(B), 0);
  S := '';
  If DosQueryCurrentDir(0, LongInt(@B), LongInt(@L)) = 0 Then S := GetZ(LongInt(@B));
  S := Chr(64 + D) + ':\' + S;
  If S[Length(S)] <> '\' Then S := S + '\';
  CurDir := S;
End;

{ chemin complet d'un nom (relatif au repertoire Dir) }
Function FullName(S, Dir : String) : String;
Begin
  S := Trim(S);
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    If (Length(S) = 2) Or (S[3] <> '\') Then Insert('\', S, 3);
  End
  Else If (S <> '') And (S[1] = '\') Then S := Copy(Dir, 1, 2) + S
  Else S := Dir + S;
  FullName := S;
End;

{ --- dessin (coordonnees de haut en bas) --- }

{ Le dessin se fait dans une image 8 bits en memoire (palette : les 16
  couleurs de PM), avec la police 8 x 16 du VGA (VioGetFont), puis
  l'image est recopiee par GpiDrawBits : un appel de WinDrawText par
  suite de caracteres coutait environ 0,4 ms par caractere (plus d'une
  demi-seconde pour la vue entiere). Sans police, le texte passe par
  WinDrawText et WinFillRect. }
Var
  Font : Array[0..4095] Of Byte;
  FontOk : Boolean;
  Img : PBytes;
  ImgW, ImgH, ImgCap : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;

Procedure S32B(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
  P^[O + 2] := (V Shr 16) And 255; P^[O + 3] := (V Shr 24) And 255;
End;

Procedure InitFont;
Var K, A : LongInt; Inf : Array[0..15] Of Byte; Q : PBytes;
Const
  Pal : Array[0..15] Of LongInt = ($FFFFFF, $0000FF, $FF0000, $FF00FF, $00FF00, $00FFFF, $FFFF00, $000000,
    $808080, $000080, $800000, $800080, $008000, $008080, $808000, $CCCCCC);
Begin
  FontOk := False;
  FillChar(Bmi, SizeOf(Bmi), 0);
  For K := 0 To 15 Do
  Begin
    Bmi[16 + K * 4] := Pal[K] And 255; Bmi[17 + K * 4] := (Pal[K] Shr 8) And 255;
    Bmi[18 + K * 4] := (Pal[K] Shr 16) And 255;
  End;
  For K := 0 To 15 Do Inf[K] := 0;
  Inf[0] := 14; Inf[2] := 1;
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  A := Inf[8] Or (Inf[9] Shl 8) Or (Inf[10] Shl 16) Or (Inf[11] Shl 24);
  K := Inf[6] Or (Inf[7] Shl 8);
  If (A = 0) Or (K <> 16) Then Exit;
  Q := Pointer(A);
  For K := 0 To 4095 Do Font[K] := Q^[K];
  FontOk := True;
End;

{ image de la taille de la zone cliente }
Procedure ImgSize;
Var W, N : LongInt;
Begin
  If Not FontOk Then Exit;
  W := (CliW + 3) And Not 3;
  N := W * MaxI(1, CliH);
  If (Img = Nil) Or (N > ImgCap) Then
  Begin
    FreeBytes(Img);
    Img := AllocBytes(N);
    ImgCap := N;
    If Img = Nil Then
    Begin
      ImgCap := 0;
      FontOk := False;
      Exit;
    End;
  End;
  ImgW := W; ImgH := MaxI(1, CliH);
  S32B(@Bmi, 0, 16); S32B(@Bmi, 4, ImgW); S32B(@Bmi, 8, ImgH);
  Bmi[12] := 1; Bmi[13] := 0; Bmi[14] := 8; Bmi[15] := 0;
End;

Function PalIx(C : LongInt) : LongInt;
Begin
  If C = CLR_WHITE Then PalIx := 0
  Else If C = CLR_BLACK Then PalIx := 7
  Else PalIx := C And 15;
End;

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt; Y, V : LongInt;
Begin
  If FontOk And (Img <> Nil) Then
  Begin
    If X1 < 0 Then X1 := 0;
    If Y1 < 0 Then Y1 := 0;
    If X2 > ImgW - 1 Then X2 := ImgW - 1;
    If Y2 > ImgH - 1 Then Y2 := ImgH - 1;
    If (X2 < X1) Or (Y2 < Y1) Then Exit;
    V := PalIx(C);
    For Y := Y1 To Y2 Do MemFill(LongInt(Img) + (ImgH - 1 - Y) * ImgW + X1, X2 - X1 + 1, V);
    Exit;
  End;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CliH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CliH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure Edge(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  FBar(X1, Y1, X2, Y1, Lt); FBar(X1, Y1, X1, Y2, Lt);
  FBar(X1, Y2, X2, Y2, Dk); FBar(X2, Y1, X2, Y2, Dk);
End;

Procedure OutTxt(X, Y : LongInt; Const S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt; K, R, Bits, F, B, A, Ch : LongInt; Q : PBytes;
Begin
  If S = '' Then Exit;
  If FontOk And (Img <> Nil) Then
  Begin
    If (Y < 0) Or (Y + 16 > ImgH) Then Exit;
    F := PalIx(Fg); B := PalIx(Bg);
    For K := 1 To Length(S) Do
    Begin
      If X + 8 > ImgW Then Exit;
      If X >= 0 Then
      Begin
        Ch := Ord(S[K]) * 16;
        For R := 0 To 15 Do
        Begin
          A := LongInt(Img) + (ImgH - 1 - Y - R) * ImgW + X;
          Q := Pointer(A);
          Bits := Font[Ch + R];
          If Bits = 0 Then MemFill(A, 8, B)
          Else If Bits = 255 Then MemFill(A, 8, F)
          Else
          Begin
            If (Bits And $80) <> 0 Then Q^[0] := F Else Q^[0] := B;
            If (Bits And $40) <> 0 Then Q^[1] := F Else Q^[1] := B;
            If (Bits And $20) <> 0 Then Q^[2] := F Else Q^[2] := B;
            If (Bits And $10) <> 0 Then Q^[3] := F Else Q^[3] := B;
            If (Bits And $08) <> 0 Then Q^[4] := F Else Q^[4] := B;
            If (Bits And $04) <> 0 Then Q^[5] := F Else Q^[5] := B;
            If (Bits And $02) <> 0 Then Q^[6] := F Else Q^[6] := B;
            If (Bits And $01) <> 0 Then Q^[7] := F Else Q^[7] := B;
          End;
        End;
      End;
      X := X + 8;
    End;
    Exit;
  End;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CliH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CliH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ recopie du rectangle (X1, Y1)-(X2, Y2) de l'image (de haut en bas, bornes comprises) }
Procedure Blit(Ps, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If Not FontOk Or (Img = Nil) Then Exit;
  If X2 > CliW - 1 Then X2 := CliW - 1;
  If Y2 > CliH - 1 Then Y2 := CliH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  P[0] := X1; P[1] := CliH - 1 - Y2; P[2] := X2 + 1; P[3] := CliH - Y1;
  P[4] := X1; P[5] := ImgH - 1 - Y2; P[6] := X2 + 1; P[7] := ImgH - Y1;
  Dummy := GpiDrawBits(Ps, LongInt(Img), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ suite de cellules de meme couleur, dessinee d'un seul appel }
Var
  RunS : String;
  RunX, RunY, RunFg, RunBg : LongInt;

Procedure RunFlush;
Begin
  If RunS <> '' Then OutTxt(RunX, RunY, RunS, RunFg, RunBg);
  RunS := '';
End;

Procedure RunAdd(X, Y : LongInt; Const S : String; Fg, Bg : LongInt);
Begin
  If (RunS <> '') And (Y = RunY) And (Fg = RunFg) And (Bg = RunBg) And (X = RunX + Length(RunS) * 8) And
     (Length(RunS) + Length(S) < 250) Then
    RunS := RunS + S
  Else
  Begin
    RunFlush;
    RunS := S; RunX := X; RunY := Y; RunFg := Fg; RunBg := Bg;
  End;
End;

{ --- geometrie --- }

Function MaxCur : LongInt;
Begin
  If EditMode Then MaxCur := FSize Else MaxCur := MaxI(0, FSize - 1);
End;

Function NLines : LongInt;
Begin
  NLines := MaxCur Div BPL + 1;
End;

Function MaxTop : LongInt;
Begin
  MaxTop := MaxI(0, NLines - Rows);
End;

Function ByteX(I : LongInt) : LongInt;
Begin
  ByteX := HexX + I * 24 + (I Div 8) * 8;
End;

Function AscX : LongInt;
Begin
  AscX := HexX + BPL * 24 + (BPL Div 8) * 8;
End;

Function SbX : LongInt;
Begin
  SbX := CliW - SbW;
End;

Function SelLo : LongInt;
Begin
  SelLo := MinI(SelAnc, CurPos);
End;

Function SelHi : LongInt;
Begin
  SelHi := MinI(MaxI(SelAnc, CurPos), FSize - 1);
End;

Function SelLen : LongInt;
Begin
  If SelOn And (FSize > 0) Then SelLen := MaxI(0, SelHi - SelLo + 1) Else SelLen := 0;
End;

Function InSel(P : LongInt) : Boolean;
Begin
  InSel := SelOn And (P >= SelLo) And (P <= SelHi);
End;

Function ShowCh(V : LongInt) : Char;
Begin
  If (V >= 32) And (V < 127) Then ShowCh := Chr(V)
  Else If Cp850 And (V >= 128) And (V <> 255) Then ShowCh := Chr(V)
  Else ShowCh := '.';
End;

{ --- regle, lignes, barre d'etat --- }

Procedure DrawRuler;
Var I, X, Fg, Bg, Col : LongInt;
Begin
  FBar(0, 0, CliW - 1, HdrH - 2, CLR_PALEGRAY);
  FBar(0, HdrH - 1, CliW - 1, HdrH - 1, CLR_DARKGRAY);
  FBar(0, HdrH - 2, CliW - 1, HdrH - 2, CLR_WHITE);
  OutTxt(X0, 1, 'Offset', CLR_DARKBLUE, CLR_PALEGRAY);
  Col := CurPos Mod BPL;
  For I := 0 To BPL - 1 Do
  Begin
    If I = Col Then
    Begin
      Fg := CLR_WHITE; Bg := CLR_DARKBLUE;
    End
    Else
    Begin
      Fg := CLR_DARKBLUE; Bg := CLR_PALEGRAY;
    End;
    OutTxt(ByteX(I), 1, HexB(I), Fg, Bg);
    X := AscX + I * 8;
    OutTxt(X, 1, HexL(I, 1), Fg, Bg);
  End;
End;

Procedure DrawLine(R : LongInt);
Var Base, Y, I, P, V, Fg, Bg, Fg2, Bg2, X, MC : LongInt; Md, Sl, Cu, Act : Boolean; Hx : String;
Begin
  Base := (TopLine + R) * BPL;
  Y := DataY + R * 16;
  FBar(0, Y, SbX - 1, Y + 15, CLR_WHITE);
  MC := MaxCur;
  If (Base > MC) Or ((FSize = 0) And Not EditMode) Then
  Begin
    If (R = 0) And (FSize = 0) Then
    Begin
      If FName = '' Then
        OutTxt(HexX, Y, TL('Aucun fichier : Fichier -> Ouvrir... (Ctrl+O)', 'No file: File -> Open... (Ctrl+O)'),
               CLR_DARKGRAY, CLR_WHITE)
      Else OutTxt(HexX, Y, TL('Fichier vide (Ctrl+E : mode '#130'dition)', 'Empty file (Ctrl+E: edit mode)'),
                  CLR_DARKGRAY, CLR_WHITE);
    End;
    Exit;
  End;
  { offset }
  If (CurPos >= Base) And (CurPos < Base + BPL) Then Bg := CLR_PALEGRAY Else Bg := CLR_WHITE;
  OutTxt(X0, Y, HexL(Base, 8), CLR_DARKBLUE, Bg);
  RunS := '';
  { colonne hexadecimale }
  For I := 0 To BPL - 1 Do
  Begin
    P := Base + I;
    If P > MC Then Break;
    Cu := P = CurPos;
    Act := Not InAsc;
    If P >= FSize Then
    Begin
      { case vide apres la fin (mode edition) }
      If Cu Then
      Begin
        If Act Then RunAdd(ByteX(I), Y, '__', CLR_WHITE, CLR_DARKBLUE)
        Else RunAdd(ByteX(I), Y, '__', CLR_BLACK, CLR_PALEGRAY);
        RunAdd(AscX + I * 8, Y, ' ', CLR_BLACK, CLR_PALEGRAY);
      End;
      Break;
    End;
    V := GetB(P);
    Md := IsMod(P);
    Sl := InSel(P);
    If Md Then Fg := CLR_RED Else If V = 0 Then Fg := CLR_DARKGRAY Else Fg := CLR_BLACK;
    Bg := CLR_WHITE;
    If Sl Then
    Begin
      Bg := CLR_DARKCYAN;
      If Md Then Fg := CLR_YELLOW Else Fg := CLR_WHITE;
    End;
    Hx := HexB(V);
    If Cu Then
    Begin
      If Act Then
      Begin
        Bg2 := CLR_DARKBLUE;
        If Md Then Fg2 := CLR_YELLOW Else Fg2 := CLR_WHITE;
      End
      Else
      Begin
        Bg2 := CLR_PALEGRAY;
        If Md Then Fg2 := CLR_RED Else Fg2 := CLR_BLACK;
      End;
      If Act And (Nib = 1) And EditMode Then
      Begin
        RunAdd(ByteX(I), Y, Hx[1], Fg, Bg);
        RunAdd(ByteX(I) + 8, Y, Hx[2], Fg2, Bg2);
      End
      Else RunAdd(ByteX(I), Y, Hx, Fg2, Bg2);
    End
    Else RunAdd(ByteX(I), Y, Hx, Fg, Bg);
    { espace(s) jusqu'a l'octet suivant : couleur du bloc s'il continue }
    If (I < BPL - 1) And Sl And InSel(P + 1) And (P + 1 < FSize) Then
    Begin
      X := ByteX(I) + 16;
      If (I + 1) Mod 8 = 0 Then RunAdd(X, Y, '  ', CLR_WHITE, CLR_DARKCYAN)
      Else RunAdd(X, Y, ' ', CLR_WHITE, CLR_DARKCYAN);
    End;
  End;
  RunFlush;
  { colonne des caracteres }
  For I := 0 To BPL - 1 Do
  Begin
    P := Base + I;
    If P >= FSize Then Break;
    V := GetB(P);
    Md := IsMod(P);
    If Md Then Fg := CLR_RED Else If (V = 0) Or (ShowCh(V) = '.') And (V <> 46) Then Fg := CLR_DARKGRAY
    Else Fg := CLR_BLACK;
    Bg := CLR_WHITE;
    If InSel(P) Then
    Begin
      Bg := CLR_DARKCYAN;
      If Md Then Fg := CLR_YELLOW Else Fg := CLR_WHITE;
    End;
    If P = CurPos Then
    Begin
      If InAsc Then
      Begin
        Bg := CLR_DARKBLUE;
        If Md Then Fg := CLR_YELLOW Else Fg := CLR_WHITE;
      End
      Else
      Begin
        Bg := CLR_PALEGRAY;
        If Md Then Fg := CLR_RED Else Fg := CLR_BLACK;
      End;
    End;
    RunAdd(AscX + I * 8, Y, ShowCh(V), Fg, Bg);
  End;
  RunFlush;
End;

Procedure DrawSeparators;
Var Y2 : LongInt;
Begin
  Y2 := CliH - StatH - 1;
  FBar(HexX - 5, HdrH, HexX - 5, Y2, CLR_PALEGRAY);
  FBar(AscX - 5, HdrH, AscX - 5, Y2, CLR_PALEGRAY);
End;

Procedure DrawRows;
Var R, Y : LongInt;
Begin
  FBar(0, HdrH, SbX - 1, DataY - 1, CLR_WHITE);
  For R := 0 To Rows - 1 Do DrawLine(R);
  Y := DataY + Rows * 16;
  FBar(0, Y, SbX - 1, CliH - StatH - 1, CLR_WHITE);
  DrawSeparators;
End;

{ case enfoncee de la barre d'etat }
Procedure StatBox(X, Y, W : LongInt; Const S : String; On : Boolean);
Var Fg : LongInt;
Begin
  Edge(X, Y, X + W - 1, Y + 17, CLR_DARKGRAY, CLR_WHITE);
  FBar(X + 1, Y + 1, X + W - 2, Y + 16, CLR_PALEGRAY);
  If On Then Fg := CLR_BLACK Else Fg := CLR_DARKGRAY;
  OutTxt(X + (W - Length(S) * 8) Div 2, Y + 1, S, Fg, CLR_PALEGRAY);
End;

Procedure DrawStatus;
Var Y, V, W, X, MaxC : LongInt; S, S2 : String;
Begin
  Y := CliH - StatH;
  FBar(0, Y, CliW - 1, CliH - 1, CLR_PALEGRAY);
  FBar(0, Y, CliW - 1, Y, CLR_WHITE);
  { ligne 1 : offset et octet }
  S := 'Offset ' + HexL(CurPos, 8) + 'h (' + NStr(CurPos) + ')';
  If (CurPos < FSize) And (FSize > 0) Then
  Begin
    V := GetB(CurPos);
    S := S + '   ' + TL('Octet ', 'Byte ') + HexB(V) + 'h  ' + IStr(V) + '  ' + BinB(V) + 'b';
    If (V >= 32) And (V <> 127) And (V <> 255) Then S := S + '  ''' + Chr(V) + ''''
  End
  Else If FSize > 0 Then S := S + '   ' + TL('(fin du fichier)', '(end of file)');
  OutTxt(X0, Y + 4, Copy(S, 1, (CliW - 8) Div 8), CLR_BLACK, CLR_PALEGRAY);
  { ligne 2 : taille, position, bloc ; ou un message }
  If Busy And (BusyMsg <> '') Then
  Begin
    S := BusyMsg + TL('  (Echap : arr'#136'ter)', '  (Esc: stop)');
    V := CLR_DARKBLUE;
  End
  Else If StatMsg <> '' Then
  Begin
    S := StatMsg;
    V := CLR_DARKRED;
  End
  Else
  Begin
    S := TL('Taille ', 'Size ') + NStr(FSize) + TL(' octets', ' bytes') + '   ' + IStr(Pct(CurPos, MaxI(1, FSize - 1)))
         + ' %';
    If FSize = 0 Then S := TL('Taille 0 octet', 'Size 0 bytes');
    { un bloc choisi prend la place de la taille (la ligne est courte) }
    If SelLen > 0 Then
      S := TL('Bloc ', 'Block ') + HexL(SelLo, 8) + '-' + HexL(SelHi, 8) + ' (' + NStr(SelLen) + ')';
    If BigMode Then S := S + TL('  [par blocs]', '  [paged]');
    V := CLR_BLACK;
  End;
  W := 3 * 4 + (13 + 10 + 8) * 8 + 16;
  MaxC := (CliW - W - 12) Div 8;
  If Length(S) > MaxC Then S := Copy(S, 1, MaxC - 2) + '..';
  OutTxt(X0, Y + 24, S, V, CLR_PALEGRAY);
  { cases de mode }
  X := CliW - 4 - (8 * 8 + 8);
  StatBox(X, Y + 23, 8 * 8 + 8, TL('Modifi'#130, 'Modified'), Modified);
  X := X - 4 - (9 * 8 + 8);
  If InsMode Then S2 := TL('Insertion', 'Insert') Else S2 := TL('Refrappe', 'Overtype');
  StatBox(X, Y + 23, 9 * 8 + 8, S2, EditMode);
  X := X - 4 - (13 * 8 + 8);
  If EditMode Then S2 := TL('Edition', 'Edit') Else S2 := TL('Lecture seule', 'Read only');
  StatBox(X, Y + 23, 13 * 8 + 8, S2, True);
End;

Procedure UpdateSb;
Var MT, Vis, Tot : LongInt;
Begin
  If SbH = 0 Then Exit;
  MT := MaxTop;
  SbK := MT Div 32000 + 1;
  Dummy := WinSendMsg(SbH, SBM_SETSCROLLBAR, TopLine Div SbK, (MT Div SbK) Shl 16);
  Vis := MaxI(1, Rows Div SbK);
  Tot := MaxI(Vis, NLines Div SbK);
  If Tot > 65000 Then Tot := 65000;
  Dummy := WinSendMsg(SbH, SBM_SETTHUMBSIZE, Vis Or (Tot Shl 16), 0);
End;

Procedure SetTitle;
Var S : String;
Begin
  If FName = '' Then S := AppTitle + TL(' - (sans nom)', ' - (untitled)') Else S := AppTitle + ' - ' + FName;
  If Frame <> 0 Then Dummy := WinSetWindowText(Frame, Z(S));
End;

Procedure BlitAll(Ps : LongInt);
Begin
  Blit(Ps, 0, 0, CliW - 1, HdrH - 1);
  Blit(Ps, 0, HdrH, SbX - 1, CliH - StatH - 1);
  Blit(Ps, 0, CliH - StatH, CliW - 1, CliH - 1);
End;

Procedure DrawAll;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  DrawRuler;
  DrawRows;
  DrawStatus;
  BlitAll(Hps);
  Dummy := WinReleasePS(Hps);
  UpdateSb;
End;

Procedure DrawStatusOnly;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  DrawStatus;
  Blit(Hps, 0, CliH - StatH, CliW - 1, CliH - 1);
  Dummy := WinReleasePS(Hps);
End;

Procedure PaintAll(H : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  DrawRuler;
  DrawRows;
  DrawStatus;
  BlitAll(Hps);
  Dummy := WinEndPaint(Hps);
End;

{ travail long : la barre d'etat et les messages en attente }
Procedure PumpUI;
Var Q : Array[0..7] Of LongInt;
Begin
  DrawStatusOnly;
  While WinPeekMsg(Hab, LongInt(@Q), 0, 0, 0, 1) <> 0 Do
  Begin
    If Q[1] = WM_QUIT Then
    Begin
      Cancel := True;
      Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
      Break;
    End;
    Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
End;

Procedure WorkBegin;
Begin
  Busy := True;
  Cancel := False;
  LastPump := MsCount;
  BusyMsg := '';
End;

Procedure WorkEnd;
Begin
  Busy := False;
  BusyMsg := '';
End;

{ --- deplacements --- }

Procedure ClampTop;
Begin
  If TopLine > MaxTop Then TopLine := MaxTop;
  If TopLine < 0 Then TopLine := 0;
End;

Procedure EnsureVisible;
Var L : LongInt;
Begin
  L := CurPos Div BPL;
  If L < TopLine Then TopLine := L;
  If L >= TopLine + Rows Then TopLine := L - Rows + 1;
  ClampTop;
End;

Procedure Layout;
Begin
  ImgSize;
  Rows := MaxI(1, (CliH - DataY - StatH - 2) Div 16);
  ClampTop;
  If SbH <> 0 Then
    Dummy := WinSetWindowPos(SbH, HWND_TOP, SbX, StatH, SbW, MaxI(1, CliH - StatH - HdrH), SWP_SIZE Or SWP_MOVE Or SWP_SHOW);
End;

{ ligne du curseur au tiers de la vue si elle n'est pas visible }
Procedure ShowFound;
Var L : LongInt;
Begin
  L := CurPos Div BPL;
  If (L < TopLine) Or (L >= TopLine + Rows) Then
  Begin
    TopLine := L - Rows Div 3;
    ClampTop;
  End;
End;

Procedure MoveTo(P : LongInt; Extend : Boolean);
Begin
  If Extend And (FSize > 0) Then
  Begin
    If Not SelOn Then
    Begin
      SelOn := True;
      SelAnc := MinI(CurPos, FSize - 1);
    End;
  End
  Else SelOn := False;
  CurPos := MaxI(0, MinI(P, MaxCur));
  Nib := 0;
  StatMsg := '';
  EnsureVisible;
  DrawAll;
End;

Procedure ScrollTo(T : LongInt);
Begin
  TopLine := T;
  ClampTop;
  DrawAll;
End;

Procedure Beep(Const Msg : String);
Begin
  Dummy := WinAlarm(HWND_DESKTOP, 0);
  StatMsg := Msg;
  DrawStatusOnly;
End;

Function NeedEdit : Boolean;
Begin
  NeedEdit := EditMode;
  If Not EditMode Then
  Begin
    If BigMode Then Beep(TL('Fichier de plus de 16 Mo : lecture seule.', 'File larger than 16 MB: read only.'))
    Else Beep(TL('Lecture seule : Ctrl+E (Edition -> Mode '#130'dition) permet de modifier.',
                 'Read only: Ctrl+E (Edit -> Edit mode) allows changes.'));
  End;
End;

{ --- menus (gabarit de PM) --- }

Procedure S16W(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255;
  P^[O + 1] := (V Shr 8) And 255;
End;

Procedure MAdd(Id : LongInt; Const S : String);
Begin
  If Id = 0 Then S16W(@MnTpl, MnLen, MIS_SEPARATOR) Else S16W(@MnTpl, MnLen, MIS_TEXT);
  S16W(@MnTpl, MnLen + 2, 0);
  S16W(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MnTpl) + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MSubBegin(Id : LongInt; Const S : String);
Begin
  S16W(@MnTpl, MnLen, MIS_TEXT Or MIS_SUBMENU);
  S16W(@MnTpl, MnLen + 2, 0);
  S16W(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(LongInt(@MnTpl) + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  MnSubOuter := MnCnt + 1;
  MnSubHdr := MnLen;
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  S16W(@MnTpl, MnSubHdr, MnLen - MnSubHdr);
  S16W(@MnTpl, MnSubHdr + 2, 0);
  S16W(@MnTpl, MnSubHdr + 4, MnCnt);
  MnCnt := MnSubOuter;
End;

Procedure BuildMenu;
Begin
  MnLen := 6; MnCnt := 0;
  MSubBegin(300, TL('~Fichier', '~File'));
  MAdd(cmOpen, TL('~Ouvrir...'#9'Ctrl+O', '~Open...'#9'Ctrl+O'));
  MAdd(cmSave, TL('~Enregistrer'#9'Ctrl+S', '~Save'#9'Ctrl+S'));
  MAdd(cmSaveAs, TL('Enregistrer ~sous...', 'Save ~as...'));
  MAdd(cmSaveBlk, TL('Enregistrer le ~bloc...', 'Save the ~block...'));
  MAdd(0, '');
  MAdd(cmCompare, TL('~Comparer avec un fichier...', '~Compare with a file...'));
  MAdd(cmProps, TL('Pr~opri'#130't'#130's du fichier...', 'File p~roperties...'));
  MAdd(0, '');
  MAdd(cmQuit, TL('~Quitter'#9'Alt+F4', 'E~xit'#9'Alt+F4'));
  MSubEnd;
  MSubBegin(301, TL('~Edition', '~Edit'));
  MAdd(cmEdit, TL('~Mode '#130'dition'#9'Ctrl+E', '~Edit mode'#9'Ctrl+E'));
  MAdd(cmIns, TL('Mode ~insertion'#9'Inser', '~Insert mode'#9'Ins'));
  MAdd(0, '');
  MAdd(cmUndo, TL('~Annuler'#9'Ctrl+Z', '~Undo'#9'Ctrl+Z'));
  MAdd(0, '');
  MAdd(cmCut, TL('Co~uper'#9'Ctrl+X', 'Cu~t'#9'Ctrl+X'));
  MAdd(cmCopyHex, TL('~Copier en hexad'#130'cimal'#9'Ctrl+C', '~Copy as hexadecimal'#9'Ctrl+C'));
  MAdd(cmCopyTxt, TL('Copier en ~texte'#9'Ctrl+T', 'Copy as te~xt'#9'Ctrl+T'));
  MAdd(cmPaste, TL('C~oller'#9'Ctrl+V', '~Paste'#9'Ctrl+V'));
  MAdd(cmDel, TL('~Supprimer'#9'Suppr', '~Delete'#9'Del'));
  MAdd(0, '');
  MAdd(cmSelAll, TL('S'#130'lectionner ~tout'#9'Ctrl+A', 'Select ~all'#9'Ctrl+A'));
  MAdd(cmFill, TL('~Remplir le bloc...', '~Fill the block...'));
  MSubEnd;
  MSubBegin(302, TL('~Rechercher', '~Search'));
  MAdd(cmFind, TL('~Rechercher...'#9'Ctrl+F', '~Find...'#9'Ctrl+F'));
  MAdd(cmNext, TL('Rechercher le ~suivant'#9'F3', 'Find ~next'#9'F3'));
  MAdd(cmPrev, TL('Rechercher le ~pr'#130'c'#130'dent'#9'Maj+F3', 'Find ~previous'#9'Shift+F3'));
  MAdd(cmRepl, TL('R~emplacer...'#9'Ctrl+H', '~Replace...'#9'Ctrl+H'));
  MAdd(0, '');
  MAdd(cmGoto, TL('~Aller '#133' l''offset...'#9'Ctrl+G', '~Go to offset...'#9'Ctrl+G'));
  MAdd(cmTop, TL('Aller au ~d'#130'but'#9'Ctrl+Origine', 'Go to ~start'#9'Ctrl+Home'));
  MAdd(cmBottom, TL('Aller '#133' la ~fin'#9'Ctrl+Fin', 'Go to ~end'#9'Ctrl+End'));
  MSubEnd;
  MSubBegin(303, TL('~Affichage', '~View'));
  MAdd(cmBpl16, TL('~16 octets par ligne', '~16 bytes per line'));
  MAdd(cmBpl8, TL('~8 octets par ligne', '~8 bytes per line'));
  MAdd(0, '');
  MAdd(cmUpper, TL('Hexad'#130'cimal en ~majuscules', '~Uppercase hexadecimal'));
  MAdd(0, '');
  MAdd(cmAscii, TL('Caract'#138'res ~ASCII (7 bits)', '~ASCII characters (7 bits)'));
  MAdd(cmCp850, TL('Caract'#138'res page de code ~850', 'Code page ~850 characters'));
  MAdd(0, '');
  MAdd(cmInterp, TL('~Interpr'#130'tation des donn'#130'es...'#9'Ctrl+D', '~Data interpretation...'#9'Ctrl+D'));
  MSubEnd;
  MSubBegin(304, TL('~Aide', '~Help'));
  MAdd(cmHelp, TL('~Aide g'#130'n'#130'rale'#9'F1', '~General help'#9'F1'));
  MAdd(cmKeys, TL('~Touches', '~Keys'));
  MAdd(0, '');
  MAdd(cmAbout, TL('~Informations sur le produit', '~Product information'));
  MSubEnd;
  S16W(@MnTpl, 0, MnLen); S16W(@MnTpl, 2, 0); S16W(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(Frame, LongInt(@MnTpl));
End;

Procedure MenuCheck(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure MenuEnable(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED)
  Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (MIA_DISABLED Shl 16));
End;

Procedure SyncMenu;
Var Ed, Blk : Boolean;
Begin
  Ed := EditMode And Not BigMode;
  Blk := SelLen > 0;
  MenuCheck(cmEdit, EditMode);
  MenuEnable(cmEdit, Not BigMode);
  MenuCheck(cmIns, InsMode);
  MenuEnable(cmIns, Ed);
  MenuEnable(cmUndo, Ed And (UCount > 0));
  MenuEnable(cmCut, Ed And Blk);
  MenuEnable(cmPaste, Ed);
  MenuEnable(cmDel, Ed And (FSize > 0));
  MenuEnable(cmFill, Ed And Blk);
  MenuEnable(cmRepl, Not BigMode);
  MenuEnable(cmSave, Not BigMode);
  MenuEnable(cmSaveBlk, Blk);
  MenuEnable(cmNext, HaveFind);
  MenuEnable(cmPrev, HaveFind);
  MenuCheck(cmBpl16, BPL = 16);
  MenuCheck(cmBpl8, BPL = 8);
  MenuCheck(cmUpper, UpperHex);
  MenuCheck(cmAscii, Not Cp850);
  MenuCheck(cmCp850, Cp850);
End;

{ --- presse-papiers --- }

Var
  ClipBuf : Array[0..32767] Of Byte;
  ClipN : LongInt;

Procedure ClipAdd(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If ClipN < ClipMax Then
    Begin
      ClipBuf[ClipN] := Ord(S[K]);
      Inc(ClipN);
    End;
End;

Function ClipSend : Boolean;
Begin
  ClipSend := False;
  ClipBuf[ClipN] := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    ClipSend := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400) <> 0;
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

{ bloc choisi, ou l'octet du curseur }
Procedure BlockRange(Var A, N : LongInt);
Begin
  If SelLen > 0 Then
  Begin
    A := SelLo; N := SelLen;
  End
  Else
  Begin
    A := CurPos; N := 0;
    If CurPos < FSize Then N := 1;
  End;
End;

Procedure CopyBlock(AsHex : Boolean);
Var A, N, K, Done, V : LongInt;
Begin
  BlockRange(A, N);
  If N <= 0 Then Exit;
  ClipN := 0; Done := 0;
  For K := 0 To N - 1 Do
  Begin
    V := GetB(A + K);
    If AsHex Then
    Begin
      If ClipN + 4 > ClipMax Then Break;
      ClipAdd(HexB(V));
      If (K Mod 16 = 15) And (K < N - 1) Then ClipAdd(#13#10)
      Else If K < N - 1 Then ClipAdd(' ');
    End
    Else
    Begin
      If ClipN + 1 > ClipMax Then Break;
      If V = 0 Then V := 46;
      ClipBuf[ClipN] := V;
      Inc(ClipN);
    End;
    Inc(Done);
  End;
  If Not ClipSend Then
  Begin
    Beep(TL('Presse-papiers indisponible.', 'Clipboard not available.'));
    Exit;
  End;
  If Done < N Then
    StatMsg := NStr(Done) + TL(' octets copi'#130's sur ', ' bytes copied of ') + NStr(N) + TL(' (32 Ko)', ' (32 KB)')
  Else StatMsg := NStr(Done) + TL(' octet(s) copi'#130'(s) ', ' byte(s) copied ') +
                  TL('en ', 'as ') + TL('hexad'#130'cimal.', 'hexadecimal.');
  If Not AsHex And (Done = N) Then StatMsg := NStr(Done) + TL(' octet(s) copi'#130'(s) en texte.', ' byte(s) copied as text.');
  DrawStatusOnly;
End;

Var
  PasteB : Array[0..32767] Of Byte;

{ efface le bloc choisi (mode edition) }
Function DeleteBlock : Boolean;
Var A, N : LongInt;
Begin
  DeleteBlock := False;
  If SelLen <= 0 Then Exit;
  A := SelLo; N := SelLen;
  If EdDelete(A, N) Then
  Begin
    SelOn := False;
    CurPos := A;
    DeleteBlock := True;
  End;
End;

Procedure PasteClip;
Var P, N, K, A : LongInt; Ok : Boolean;
Begin
  If Not NeedEdit Then Exit;
  N := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    A := WinQueryClipbrdData(Hab, 1);
    If A <> 0 Then
      While (N < 32767) And (RdB(A + N) <> 0) Do
      Begin
        PasteB[N] := RdB(A + N);
        Inc(N);
      End;
    Dummy := WinCloseClipbrd(Hab);
  End;
  If N = 0 Then
  Begin
    Beep(TL('Le presse-papiers ne contient pas de texte.', 'The clipboard holds no text.'));
    Exit;
  End;
  { colonne hexadecimale : une suite hexadecimale donne ses octets }
  If Not InAsc Then
    If ParseHexBuf(LongInt(@PasteB), N, LongInt(@ClipBuf), 32767, K) Then
    Begin
      MemMove(LongInt(@ClipBuf), LongInt(@PasteB), K);
      N := K;
    End;
  GroupBegin;
  If InsMode Then
  Begin
    If SelLen > 0 Then If DeleteBlock Then ;
    P := CurPos;
    Ok := EdInsert(P, LongInt(@PasteB), N);
  End
  Else
  Begin
    If SelLen > 0 Then CurPos := SelLo;
    P := CurPos;
    Ok := EdWrite(P, LongInt(@PasteB), N);
  End;
  GroupEnd;
  SelOn := False;
  If Ok Then
  Begin
    StatMsg := NStr(N) + TL(' octet(s) coll'#130'(s).', ' byte(s) pasted.');
    MoveTo(P + N, False);
    StatMsg := NStr(N) + TL(' octet(s) coll'#130'(s).', ' byte(s) pasted.');
    DrawStatusOnly;
  End
  Else Beep(TL('M'#130'moire insuffisante.', 'Not enough memory.'));
End;

{ --- dialogues (fenetres de PM modales) --- }

Procedure DlgCmd(Id : LongInt); Forward;
Procedure DlgCtl(Id, Code : LongInt); Forward;

{ mnemoniques (~) des boutons et des cases de la boite ouverte : Alt+lettre }
Var
  MnKey : Array[0..15] Of Char;
  MnWin, MnId, MnKind : Array[0..15] Of LongInt;    { 0 bouton, 1 case, 2 radio }
  MnN : LongInt;

Procedure MnReg(Const T : String; H, Id, Kind : LongInt);
Var K : LongInt;
Begin
  K := Pos('~', T);
  If (K = 0) Or (K >= Length(T)) Or (MnN > 15) Then Exit;
  MnKey[MnN] := UpCase(T[K + 1]);
  MnWin[MnN] := H; MnId[MnN] := Id; MnKind[MnN] := Kind;
  Inc(MnN);
End;

Function MnHit(Ch : LongInt) : Boolean;
Var K : LongInt;
Begin
  MnHit := False;
  For K := 0 To MnN - 1 Do
    If MnKey[K] = UpCase(Chr(Ch)) Then
    Begin
      MnHit := True;
      Case MnKind[K] Of
        0 : DlgCmd(MnId[K]);
        1 :
          Begin
            Dummy := WinSendMsg(MnWin[K], BM_SETCHECK, Ord(WinSendMsg(MnWin[K], BM_QUERYCHECK, 0, 0) = 0), 0);
            DlgCtl(MnId[K], BN_CLICKED);
          End;
        2 :
          Begin
            Dummy := WinSendMsg(MnWin[K], BM_SETCHECK, 1, 0);
            DlgCtl(MnId[K], BN_CLICKED);
          End;
      End;
      Exit;
    End;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Ps, Fl, Vk : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        Dummy := WinEndPaint(Ps);
      End;
    WM_COMMAND : DlgCmd(Lo16(Mp1));
    WM_CONTROL : DlgCtl(Lo16(Mp1), Hi16(Mp1));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          DlgCmd(ID_OK)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
          DlgEnd := ID_CANCEL
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_ALT) <> 0) And ((Fl And KC_CHAR) <> 0) And
                MnHit(Lo16(Mp2) And 255) Then
          DlgProc := 1
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function DlgOpen(Const Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If Not DlgReg Then
  Begin
    Dummy := WinRegisterClass(Hab, Z('HexEditDlg'), LongInt(@DlgProc), 0, 0);
    DlgReg := True;
  End;
  DlgW := W; DlgH := H;
  MnN := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('HexEditDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2);
  Y := MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Procedure GrayBack(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function DCtl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := WinCreateWindow(DlgCl, Cls, Txt, WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  If (Cls = WC_BUTTON) Or (Cls = WC_STATIC) Then GrayBack(R);
  DCtl := R;
End;

Function DLabel(Const S : String; X, Y, W : LongInt) : LongInt;
Begin
  DLabel := DCtl(WC_STATIC, Z(S), SS_TEXT Or DT_VCENTER, X, Y, W, 20, 0);
End;

Function DEdit(X, Y, W, Id, Lim : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_ENTRYFIELD, Z(''), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, 20, Id);
  Dummy := WinSendMsg(R, EM_SETTEXTLIMIT, Lim, 0);
  DEdit := R;
End;

Function DBtn(Const T : String; Style, X, Y, W, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_BUTTON, Z(T), WS_TABSTOP Or Style, X, Y, W, 26, Id);
  MnReg(T, R, Id, 0);
  DBtn := R;
End;

Function DCheck(Const T : String; Style, X, Y, W, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_BUTTON, Z(T), WS_TABSTOP Or Style, X, Y, W, 18, Id);
  If (Style And BS_AUTORADIOBUTTON) <> 0 Then MnReg(T, R, Id, 2) Else MnReg(T, R, Id, 1);
  DCheck := R;
End;

Function DlgRun(Foc : LongInt) : LongInt;
Var Qm : Array[0..7] Of LongInt;
Begin
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Foc <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Foc);
  DlgEnd := 0;
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qm), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qm));
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  If DlgFr <> 0 Then Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0; DlgCl := 0; DlgKind := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Function Checked(H : LongInt) : Boolean;
Begin
  Checked := WinSendMsg(H, BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure SetCheck(H : LongInt; On : Boolean);
Begin
  Dummy := WinSendMsg(H, BM_SETCHECK, Ord(On), 0);
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..299] Of Byte; S : String;
Begin
  FillChar(B, SizeOf(B), 0);
  N := WinQueryWindowText(H, 256, LongInt(@B));
  S := '';
  While (Length(S) < N) And (Length(S) < 255) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

Procedure SetText(H : LongInt; Const S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

{ ---------- 1. Choix d'un fichier ---------- }

Const
  FdMax = 600;

Var
  FdEdit, FdList, FdLbl : LongInt;
  FdDir, FdMask, FdResult : String;
  FdMustExist : Boolean;
  FdItem : Array[0..FdMax - 1] Of String[127];
  FdKind : Array[0..FdMax - 1] Of Byte;     { 0 fichier, 1 dossier, 2 unite, 3 parent }
  FdN : LongInt;
  FdBuf : Array[0..4095] Of Byte;

Function WildMatch(Const G, S : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  I := 1; J := 1; SI := 0; SJ := 0;
  While J <= Length(S) Do
  Begin
    If (I <= Length(G)) And ((G[I] = '?') Or (UpCase(G[I]) = UpCase(S[J]))) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If (I <= Length(G)) And (G[I] = '*') Then
    Begin
      SI := I; SJ := J;
      Inc(I);
    End
    Else If SI > 0 Then
    Begin
      I := SI + 1;
      Inc(SJ);
      J := SJ;
    End
    Else
    Begin
      WildMatch := False;
      Exit;
    End;
  End;
  While (I <= Length(G)) And (G[I] = '*') Do Inc(I);
  WildMatch := I > Length(G);
End;

Procedure FdAdd(Const S : String; K : LongInt);
Begin
  If FdN >= FdMax Then Exit;
  FdItem[FdN] := S;
  FdKind[FdN] := K;
  Inc(FdN);
End;

Procedure FdSort(A, B : LongInt);
Var I, J : LongInt; T : String[127]; TK : Byte;
Begin
  For I := A + 1 To B Do
  Begin
    T := FdItem[I]; TK := FdKind[I];
    J := I - 1;
    While (J >= A) And (UpStr(FdItem[J]) > UpStr(T)) Do
    Begin
      FdItem[J + 1] := FdItem[J]; FdKind[J + 1] := FdKind[J];
      Dec(J);
    End;
    FdItem[J + 1] := T; FdKind[J + 1] := TK;
  End;
End;

Procedure FdFill;
Var H, C, R, A, K, Off, Cur0, Map, D0 : LongInt; S : String;
Begin
  If Not DirExists(FdDir) Then FdDir := 'C:\';
  If FdDir[Length(FdDir)] <> '\' Then FdDir := FdDir + '\';
  FdN := 0;
  If Length(FdDir) > 3 Then FdAdd('[..]', 3);
  D0 := FdN;
  H := -1; C := 40;
  R := DosFindFirst(Z(FdDir + '*'), LongInt(@H), $37, LongInt(@FdBuf), 4096, LongInt(@C), 1);
  While (R = 0) And (C > 0) Do
  Begin
    Off := 0;
    While C > 0 Do
    Begin
      A := RdL(LongInt(@FdBuf) + Off + 24);
      S := '';
      For K := 0 To RdB(LongInt(@FdBuf) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@FdBuf) + Off + 29 + K));
      If (S <> '.') And (S <> '..') And (S <> '') And (Length(S) <= 125) Then
      Begin
        If (A And $10) <> 0 Then FdAdd('[' + S + ']', 1)
        Else If WildMatch(FdMask, S) Then FdAdd(S, 0);
      End;
      Dec(C);
      If RdL(LongInt(@FdBuf) + Off) = 0 Then C := 0 Else Off := Off + RdL(LongInt(@FdBuf) + Off);
    End;
    C := 40;
    R := DosFindNext(H, LongInt(@FdBuf), 4096, LongInt(@C));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
  { dossiers puis fichiers, en ordre alphabetique }
  FdSort(D0, FdN - 1);
  K := D0;
  For A := D0 To FdN - 1 Do
    If FdKind[A] = 1 Then
    Begin
      S := FdItem[A]; FdItem[A] := FdItem[K]; FdItem[K] := S;
      C := FdKind[A]; FdKind[A] := FdKind[K]; FdKind[K] := C;
      Inc(K);
    End;
  FdSort(D0, K - 1);
  FdSort(K, FdN - 1);
  Cur0 := 0; Map := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@Cur0), LongInt(@Map));
  For K := 0 To 25 Do
    If ((Map And (1 Shl K)) <> 0) And (K <> 1) Then FdAdd('[-' + Chr(65 + K) + '-]', 2);
  Dummy := WinSendMsg(FdList, LM_DELETEALL, 0, 0);
  For K := 0 To FdN - 1 Do Dummy := WinSendMsg(FdList, LM_INSERTITEM, -1, Z(FdItem[K]));
  SetText(FdLbl, TL('Dossier : ', 'Folder: ') + FdDir + FdMask);
End;

Function FdParent(S : String) : String;
Begin
  If (Length(S) > 3) And (S[Length(S)] = '\') Then Delete(S, Length(S), 1);
  While (Length(S) > 3) And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
  FdParent := S;
End;

{ element K de la liste : ouvrir le dossier, ou choisir le fichier }
Procedure FdActivate(K : LongInt);
Begin
  If (K < 0) Or (K >= FdN) Then Exit;
  Case FdKind[K] Of
    0 :
      Begin
        FdResult := FdDir + FdItem[K];
        DlgEnd := ID_OK;
      End;
    1 :
      Begin
        FdDir := FdDir + Copy(FdItem[K], 2, Length(FdItem[K]) - 2) + '\';
        FdFill;
      End;
    2 :
      Begin
        FdDir := FdItem[K][3] + ':\';
        FdFill;
      End;
    3 :
      Begin
        FdDir := FdParent(FdDir);
        FdFill;
      End;
  End;
End;

Procedure FdOk;
Var S, P : String; K : LongInt;
Begin
  S := Trim(CtlText(FdEdit));
  If (S <> '') And (S[1] = '"') Then Delete(S, 1, 1);
  If (S <> '') And (S[Length(S)] = '"') Then Delete(S, Length(S), 1);
  If S = '' Then
  Begin
    K := WinSendMsg(FdList, LM_QUERYSELECTION, -1, 0);
    If (K >= 0) And (K < FdN) Then FdActivate(K) Else Dummy := WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  P := FullName(S, FdDir);
  If (Pos('*', P) > 0) Or (Pos('?', P) > 0) Then
  Begin
    K := Length(P);
    While (K > 0) And (P[K] <> '\') Do Dec(K);
    FdDir := Copy(P, 1, K);
    FdMask := Copy(P, K + 1, 255);
    SetText(FdEdit, '');
    FdFill;
    Exit;
  End;
  If DirExists(P) Then
  Begin
    FdDir := P;
    SetText(FdEdit, '');
    FdFill;
    Exit;
  End;
  If FdMustExist And Not FileExists(P) Then
  Begin
    Dummy := Ask(TL('Fichier introuvable : ', 'File not found: ') + P, MB_OK Or MB_ERROR);
    Exit;
  End;
  FdResult := P;
  DlgEnd := ID_OK;
End;

{ boite d'ouverture (MustExist) ou d'enregistrement ; Name : propose et choisi }
Function FileDialog(Const Title, OkT : String; MustExist : Boolean; Var Name : String) : Boolean;
Var W, H, K : LongInt;
Begin
  FileDialog := False;
  W := 440; H := 340;
  DlgKind := 1;
  FdMustExist := MustExist;
  FdMask := '*';
  If Name <> '' Then
  Begin
    K := Length(Name);
    While (K > 0) And (Name[K] <> '\') Do Dec(K);
    If K > 0 Then FdDir := Copy(Name, 1, K);
  End;
  If FdDir = '' Then FdDir := CurDir;
  If Not DlgOpen(Title, W, H) Then Exit;
  Dummy := DLabel(TL('Nom du fichier :', 'File name:'), 12, 10, 136);
  FdEdit := DEdit(150, 10, W - 162, 10, 255);
  FdLbl := DLabel('', 12, 36, W - 24);
  FdList := DCtl(WC_LISTBOX, 0, WS_TABSTOP, 12, 60, W - 24, H - 60 - 48, 11);
  Dummy := DBtn(OkT, BS_PUSHBUTTON Or BS_DEFAULT, W - 224, H - 38, 108, ID_OK);
  Dummy := DBtn(TL('Annuler', 'Cancel'), BS_PUSHBUTTON, W - 108, H - 38, 96, ID_CANCEL);
  FdFill;
  If Name <> '' Then
  Begin
    K := Length(Name);
    While (K > 0) And (Name[K] <> '\') Do Dec(K);
    SetText(FdEdit, Copy(Name, K + 1, 255));
    Dummy := WinSendMsg(FdEdit, EM_SETSEL, 255 Shl 16, 0);
  End;
  If DlgRun(FdEdit) = ID_OK Then
  Begin
    Name := FdResult;
    FileDialog := True;
  End;
  DlgClose;
End;

{ ---------- 2. Rechercher / Remplacer ---------- }

Var
  HfText, HfRepl, HfTxt, HfHex, HfCase, HfDown, HfUp : LongInt;
  FindErr : Boolean;

Procedure FindRadios;
Begin
  Dummy := WinEnableWindow(HfCase, Ord(Checked(HfTxt)));
End;

Function FindDialog(Repl : Boolean) : LongInt;
Var W, H, Y : LongInt;
Begin
  FindDialog := ID_CANCEL;
  W := 460;
  If Repl Then H := 200 Else H := 170;
  If Repl Then DlgKind := 3 Else DlgKind := 2;
  If Repl Then Y := 1 Else Y := 0;
  If Not DlgOpen(TL('Rechercher', 'Find') + Copy(TL(' et remplacer', ' and replace'), 1, Y * 40), W, H) Then Exit;
  Dummy := DLabel(TL('Rechercher :', 'Find:'), 12, 10, 128);
  HfText := DEdit(144, 10, W - 156, 10, 250);
  Y := 38;
  If Repl Then
  Begin
    Dummy := DLabel(TL('Remplacer par :', 'Replace with:'), 12, 38, 128);
    HfRepl := DEdit(144, 38, W - 156, 16, 250);
    Y := 66;
  End;
  HfTxt := DCheck(TL('~Texte', '~Text'), WS_GROUP Or BS_AUTORADIOBUTTON, 12, Y + 4, 120, 11);
  HfHex := DCheck(TL('Suite ~hexad'#130'cimale (ex. 4D 5A 90)', '~Hexadecimal sequence (e.g. 4D 5A 90)'),
                  BS_AUTORADIOBUTTON, 136, Y + 4, W - 148, 12);
  HfCase := DCheck(TL('Respecter la ~casse', 'Match ~case'), WS_GROUP Or BS_AUTOCHECKBOX, 12, Y + 28, 260, 13);
  HfDown := DCheck(TL('Vers le ~bas', '~Down'), WS_GROUP Or BS_AUTORADIOBUTTON, 12, Y + 52, 140, 14);
  HfUp := DCheck(TL('Vers le h~aut', '~Up'), BS_AUTORADIOBUTTON, 156, Y + 52, 140, 15);
  If Repl Then
  Begin
    Dummy := DBtn(TL('~Remplacer...', '~Replace...'), BS_PUSHBUTTON Or BS_DEFAULT, 12, H - 38, 130, ID_OK);
    Dummy := DBtn(TL('Remplacer ~tout', 'Replace ~all'), BS_PUSHBUTTON, 148, H - 38, 140, 32);
    Dummy := DBtn(TL('Annuler', 'Cancel'), BS_PUSHBUTTON, W - 108, H - 38, 96, ID_CANCEL);
  End
  Else
  Begin
    Dummy := DBtn(TL('Rechercher', 'Find'), BS_PUSHBUTTON Or BS_DEFAULT, W - 224, H - 38, 108, ID_OK);
    Dummy := DBtn(TL('Annuler', 'Cancel'), BS_PUSHBUTTON, W - 108, H - 38, 96, ID_CANCEL);
  End;
  SetText(HfText, FindS);
  If Repl Then SetText(HfRepl, ReplS);
  SetCheck(HfTxt, Not FindHex); SetCheck(HfHex, FindHex);
  SetCheck(HfCase, FindCase);
  SetCheck(HfDown, FindDown Or Repl); SetCheck(HfUp, Not FindDown And Not Repl);
  If Repl Then
  Begin
    Dummy := WinEnableWindow(HfUp, 0);
  End;
  FindRadios;
  Dummy := WinSendMsg(HfText, EM_SETSEL, 255 Shl 16, 0);
  FindDialog := DlgRun(HfText);
  DlgClose;
End;

Procedure FindCollect(Id : LongInt);
Var S, R : String; N : LongInt; B : Array[0..255] Of Byte;
Begin
  S := CtlText(HfText);
  If S = '' Then
  Begin
    Dummy := WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  If Checked(HfHex) And Not ParseHex(S, LongInt(@B), 255, N) Then
  Begin
    Dummy := Ask(TL('Suite hexad'#130'cimale incorrecte : ', 'Invalid hexadecimal sequence: ') + S + #10#10 +
                 TL('Exemples : 4D 5A 90   4d5a90   0x4D,0x5A', 'Examples: 4D 5A 90   4d5a90   0x4D,0x5A'),
                 MB_OK Or MB_ERROR);
    Exit;
  End;
  If DlgKind = 3 Then
  Begin
    R := CtlText(HfRepl);
    If Checked(HfHex) And (R <> '') And Not ParseHex(R, LongInt(@B), 255, N) Then
    Begin
      Dummy := Ask(TL('Remplacement : suite hexad'#130'cimale incorrecte : ', 'Replacement: invalid hexadecimal sequence: ')
                   + R, MB_OK Or MB_ERROR);
      Exit;
    End;
    ReplS := R;
  End;
  FindS := S;
  FindHex := Checked(HfHex);
  FindCase := Checked(HfCase);
  FindDown := Not Checked(HfUp);
  DlgEnd := Id;
End;

{ ---------- 3. Aller a l'offset, 4. Remplir ---------- }

Var
  HgEdit, HgHex, HgDec : LongInt;
  GotoHex : Boolean;
  GotoS : String;
  GotoV : LongInt;

Function GotoDialog : Boolean;
Var W, H : LongInt;
Begin
  GotoDialog := False;
  W := 420; H := 176;
  DlgKind := 4;
  If Not DlgOpen(TL('Aller '#133' l''offset', 'Go to offset'), W, H) Then Exit;
  Dummy := DLabel(TL('Offset :', 'Offset:'), 12, 10, 80);
  HgEdit := DEdit(96, 10, W - 108, 10, 40);
  HgHex := DCheck(TL('~Hexad'#130'cimal', '~Hexadecimal'), WS_GROUP Or BS_AUTORADIOBUTTON, 12, 40, 150, 11);
  HgDec := DCheck(TL('~D'#130'cimal', '~Decimal'), BS_AUTORADIOBUTTON, 166, 40, 120, 12);
  Dummy := DLabel(TL('0x10, 10h : hexad'#130'cimal ; #16 : d'#130'cimal ;', '0x10, 10h: hexadecimal; #16: decimal;'),
                  12, 66, W - 24);
  Dummy := DLabel(TL('+n ou -n : relatif au curseur. Taille : ', '+n or -n: relative to the cursor. Size: ') +
                  HexL(FSize, 8) + 'h', 12, 88, W - 24);
  Dummy := DBtn('OK', BS_PUSHBUTTON Or BS_DEFAULT, W - 224, H - 38, 108, ID_OK);
  Dummy := DBtn(TL('Annuler', 'Cancel'), BS_PUSHBUTTON, W - 108, H - 38, 96, ID_CANCEL);
  SetText(HgEdit, GotoS);
  Dummy := WinSendMsg(HgEdit, EM_SETSEL, 255 Shl 16, 0);
  SetCheck(HgHex, GotoHex); SetCheck(HgDec, Not GotoHex);
  If DlgRun(HgEdit) = ID_OK Then
  Begin
    GotoDialog := True;
  End;
  DlgClose;
End;

Procedure GotoCollect;
Var S : String; V, Rel : LongInt;
Begin
  S := Trim(CtlText(HgEdit));
  Rel := 0;
  If (S <> '') And (S[1] = '+') Then
  Begin
    Rel := 1; Delete(S, 1, 1);
  End
  Else If (S <> '') And (S[1] = '-') Then
  Begin
    Rel := -1; Delete(S, 1, 1);
  End;
  If Not ParseOffset(S, Checked(HgHex), V) Then
  Begin
    Dummy := Ask(TL('Offset incorrect : ', 'Invalid offset: ') + CtlText(HgEdit), MB_OK Or MB_ERROR);
    Exit;
  End;
  If Rel <> 0 Then V := CurPos + Rel * V;
  If (V < 0) Or (V > MaxCur) Then
  Begin
    Dummy := Ask(TL('Offset hors du fichier (0 '#133' ', 'Offset outside the file (0 to ') + HexL(MaxCur, 8) + 'h).',
                 MB_OK Or MB_ERROR);
    Exit;
  End;
  GotoS := CtlText(HgEdit);
  GotoHex := Checked(HgHex);
  GotoV := V;
  DlgEnd := ID_OK;
End;

Var
  HlEdit : LongInt;
  FillS : String;
  FillB : Array[0..255] Of Byte;
  FillN : LongInt;

Function FillDialog : Boolean;
Var W, H : LongInt;
Begin
  FillDialog := False;
  W := 420; H := 150;
  DlgKind := 5;
  If Not DlgOpen(TL('Remplir le bloc', 'Fill the block'), W, H) Then Exit;
  Dummy := DLabel(TL('Valeur :', 'Value:'), 12, 10, 80);
  HlEdit := DEdit(96, 10, W - 108, 10, 200);
  Dummy := DLabel(TL('Suite hexad'#130'cimale r'#130'p'#130't'#130'e sur ', 'Hexadecimal sequence repeated over ') +
                  NStr(SelLen) + TL(' octets', ' bytes'), 12, 38, W - 24);
  Dummy := DLabel(TL('(ex. 00, FF, 90, DE AD BE EF)', '(e.g. 00, FF, 90, DE AD BE EF)'), 12, 60, W - 24);
  Dummy := DBtn('OK', BS_PUSHBUTTON Or BS_DEFAULT, W - 224, H - 38, 108, ID_OK);
  Dummy := DBtn(TL('Annuler', 'Cancel'), BS_PUSHBUTTON, W - 108, H - 38, 96, ID_CANCEL);
  SetText(HlEdit, FillS);
  Dummy := WinSendMsg(HlEdit, EM_SETSEL, 255 Shl 16, 0);
  FillDialog := DlgRun(HlEdit) = ID_OK;
  DlgClose;
End;

Procedure DlgCmd(Id : LongInt);
Var S : String;
Begin
  Case DlgKind Of
    1 :
      If Id = ID_OK Then FdOk
      Else If Id = ID_CANCEL Then DlgEnd := ID_CANCEL;
    2, 3 :
      If (Id = ID_OK) Or (Id = 32) Then FindCollect(Id)
      Else If Id = ID_CANCEL Then DlgEnd := ID_CANCEL;
    4 :
      If Id = ID_OK Then GotoCollect
      Else If Id = ID_CANCEL Then DlgEnd := ID_CANCEL;
    5 :
      If Id = ID_OK Then
      Begin
        S := CtlText(HlEdit);
        If ParseHex(S, LongInt(@FillB), 255, FillN) Then
        Begin
          FillS := S;
          DlgEnd := ID_OK;
        End
        Else Dummy := Ask(TL('Suite hexad'#130'cimale incorrecte : ', 'Invalid hexadecimal sequence: ') + S,
                          MB_OK Or MB_ERROR);
      End
      Else If Id = ID_CANCEL Then DlgEnd := ID_CANCEL;
  Else
    If (Id = ID_OK) Or (Id = ID_CANCEL) Then DlgEnd := Id;
  End;
End;

Procedure DlgCtl(Id, Code : LongInt);
Var K : LongInt;
Begin
  Case DlgKind Of
    1 :
      If Id = 11 Then
      Begin
        K := WinSendMsg(FdList, LM_QUERYSELECTION, -1, 0);
        If (K >= 0) And (K < FdN) Then
        Begin
          If Code = LN_ENTER Then FdActivate(K)
          Else If (Code = LN_SELECT) And (FdKind[K] = 0) Then SetText(FdEdit, FdItem[K]);
        End;
      End;
    2, 3 :
      If Code = BN_CLICKED Then
        Case Id Of
          11 : Begin SetCheck(HfTxt, True); SetCheck(HfHex, False); FindRadios; End;
          12 : Begin SetCheck(HfHex, True); SetCheck(HfTxt, False); FindRadios; End;
          14 : Begin SetCheck(HfDown, True); SetCheck(HfUp, False); End;
          15 : Begin SetCheck(HfUp, True); SetCheck(HfDown, False); End;
        End;
    4 :
      If Code = BN_CLICKED Then
        Case Id Of
          11 : Begin SetCheck(HgHex, True); SetCheck(HgDec, False); End;
          12 : Begin SetCheck(HgDec, True); SetCheck(HgHex, False); End;
        End;
  End;
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

{ enregistrer les modifications ? (True : on peut continuer) }
Function SaveAs : Boolean; Forward;

Function DoSave : Boolean;
Var R : LongInt;
Begin
  DoSave := False;
  If BigMode Then Exit;
  If FName = '' Then
  Begin
    DoSave := SaveAs;
    Exit;
  End;
  R := SaveFile(FName);
  If R <> 0 Then
  Begin
    Dummy := Ask(TL('Impossible d''enregistrer ', 'Cannot save ') + FName + ' : ' + ErrText(R) + '.', MB_OK Or MB_ERROR);
    Exit;
  End;
  StatMsg := NameOnly(FName) + TL(' enregistr'#130' (', ' saved (') + NStr(FSize) + TL(' octets).', ' bytes).');
  DoSave := True;
  DrawAll;
End;

Function SaveAs : Boolean;
Var S : String; R : LongInt;
Begin
  SaveAs := False;
  S := FName;
  If Not FileDialog(TL('Enregistrer sous', 'Save as'), TL('Enregistrer', 'Save'), False, S) Then Exit;
  If FileExists(S) And (UpStr(S) <> UpStr(FName)) Then
    If Ask(S + TL(' existe d'#130'j'#133'. Le remplacer ?', ' already exists. Replace it?'), MB_YESNO Or MB_QUERY) <> MBID_YES
    Then Exit;
  R := WriteRange(S, 0, FSize);
  If R <> 0 Then
  Begin
    Dummy := Ask(TL('Impossible d''enregistrer ', 'Cannot save ') + S + ' : ' + ErrText(R) + '.', MB_OK Or MB_ERROR);
    Exit;
  End;
  If Not BigMode Then
  Begin
    SavedId := StateId;
    If ModF <> Nil Then MemFill(LongInt(ModF), FSize, 0);
    FName := S;
    SetTitle;
  End;
  StatMsg := NameOnly(S) + TL(' enregistr'#130' (', ' saved (') + NStr(FSize) + TL(' octets).', ' bytes).');
  SaveAs := True;
  DrawAll;
End;

Function ConfirmLose : Boolean;
Var R : LongInt; N : String;
Begin
  ConfirmLose := True;
  If Not Modified Then Exit;
  N := FName;
  If N = '' Then N := TL('(sans nom)', '(untitled)');
  R := Ask(TL('Le fichier ', 'The file ') + N + TL(' a '#130't'#130' modifi'#130'.'#10#10'Enregistrer les modifications ?',
           ' has been changed.'#10#10'Save the changes?'), MB_YESNOCANCEL Or MB_WARNING);
  If R = MBID_YES Then ConfirmLose := DoSave
  Else If R = MBID_NO Then ConfirmLose := True
  Else ConfirmLose := False;
End;

Procedure OpenPath(Const P : String);
Begin
  If Not LoadFile(P) Then
  Begin
    Dummy := Ask(TL('Impossible d''ouvrir ', 'Cannot open ') + P + ' : ' + ErrText(LastErr) + '.', MB_OK Or MB_ERROR);
    Exit;
  End;
  FName := P;
  FdDir := P;
  While (FdDir <> '') And (FdDir[Length(FdDir)] <> '\') Do Delete(FdDir, Length(FdDir), 1);
  TopLine := 0; CurPos := 0; Nib := 0; SelOn := False;
  If BigMode Then
  Begin
    EditMode := False;
    StatMsg := TL('Plus de 16 Mo : par blocs, lecture seule.', 'Over 16 MB: paged, read only.');
  End
  Else StatMsg := '';
  SetTitle;
  DrawAll;
End;

Procedure DoOpen;
Var S : String;
Begin
  If Not ConfirmLose Then Exit;
  S := FName;
  If FileDialog(TL('Ouvrir un fichier', 'Open a file'), TL('Ouvrir', 'Open'), True, S) Then OpenPath(S);
End;

Procedure DoSaveBlock;
Var S : String; A, N, R : LongInt;
Begin
  If SelLen <= 0 Then
  Begin
    Beep(TL('Choisissez d''abord un bloc (Maj+fl'#138'ches ou glisser).', 'Select a block first (Shift+arrows or drag).'));
    Exit;
  End;
  S := '';
  If FName <> '' Then
  Begin
    S := FName;
    While (S <> '') And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
    S := S + 'BLOC.BIN';
  End;
  If Not FileDialog(TL('Enregistrer le bloc', 'Save the block'), TL('Enregistrer', 'Save'), False, S) Then Exit;
  If UpStr(S) = UpStr(FName) Then
  Begin
    Dummy := Ask(TL('Choisissez un autre fichier que celui qui est ouvert.', 'Choose another file than the open one.'),
                 MB_OK Or MB_ERROR);
    Exit;
  End;
  If FileExists(S) Then
    If Ask(S + TL(' existe d'#130'j'#133'. Le remplacer ?', ' already exists. Replace it?'), MB_YESNO Or MB_QUERY) <> MBID_YES
    Then Exit;
  A := SelLo; N := SelLen;
  R := WriteRange(S, A, N);
  If R <> 0 Then Dummy := Ask(TL('Impossible d''enregistrer ', 'Cannot save ') + S + ' : ' + ErrText(R) + '.',
                              MB_OK Or MB_ERROR)
  Else
  Begin
    StatMsg := TL('Bloc de ', 'Block of ') + NStr(N) + TL(' octets dans ', ' bytes saved to ') + NameOnly(S);
    DrawStatusOnly;
  End;
End;

{ date et heure d'un fichier (FDATE, FTIME) }
Function DateStr(D, T : LongInt) : String;
Var S : String;
  Function P2(V : LongInt) : String;
  Begin
    If V < 10 Then P2 := '0' + IStr(V) Else P2 := IStr(V);
  End;
Begin
  S := P2(D And 31) + '/' + P2((D Shr 5) And 15) + '/' + IStr(1980 + ((D Shr 9) And 127));
  S := S + ' ' + P2((T Shr 11) And 31) + ':' + P2((T Shr 5) And 63) + ':' + P2((T And 31) * 2);
  DateStr := S;
End;

Procedure DoProps;
Var H, C, Rc, A, K : LongInt; FB : Array[0..319] Of Byte; S : String;
Begin
  MClr;
  If FName = '' Then MAddS(TL('Fichier : (sans nom)'#10, 'File: (untitled)'#10))
  Else MAddS(TL('Fichier : ', 'File: ') + FName + #10);
  MAddS(TL('Taille : ', 'Size: ') + NStr(FSize) + TL(' octets (', ' bytes (') + HexL(FSize, 8) + 'h, ' +
        NStr((FSize + 1023) Div 1024) + ' Ko)'#10);
  If FName <> '' Then
  Begin
    H := -1; C := 1;
    Rc := DosFindFirst(Z(FName), LongInt(@H), $37, LongInt(@FB), 320, LongInt(@C), 1);
    If H <> -1 Then Dummy := DosFindClose(H);
    If (Rc = 0) And (C > 0) Then
    Begin
      MAddS(TL('Taille sur le disque : ', 'Size on disk: ') + NStr(RdL(LongInt(@FB) + 16)) + TL(' octets', ' bytes') + #10);
      MAddS(TL('Modifi'#130' le : ', 'Modified: ') + DateStr(RdW(LongInt(@FB) + 12), RdW(LongInt(@FB) + 14)) + #10);
      MAddS(TL('Cr'#130#130' le : ', 'Created: ') + DateStr(RdW(LongInt(@FB) + 4), RdW(LongInt(@FB) + 6)) + #10);
      A := RdL(LongInt(@FB) + 24);
      S := '';
      If (A And 1) <> 0 Then S := S + TL('lecture seule ', 'read-only ');
      If (A And 2) <> 0 Then S := S + TL('cach'#130' ', 'hidden ');
      If (A And 4) <> 0 Then S := S + TL('syst'#138'me ', 'system ');
      If (A And $20) <> 0 Then S := S + TL('archive ', 'archive ');
      If S = '' Then S := TL('aucun', 'none');
      MAddS(TL('Attributs : ', 'Attributes: ') + S + #10);
    End;
  End;
  If BigMode Then MAddS(TL('Lecture : par blocs de 64 Ko (plus de 16 Mo), lecture seule'#10,
                           'Reading: 64 KB blocks (over 16 MB), read only'#10))
  Else MAddS(TL('Lecture : en m'#130'moire'#10, 'Reading: in memory'#10));
  K := 0;
  If ModF <> Nil Then
    For A := 0 To FSize - 1 Do
      If ModF^[A] <> 0 Then Inc(K);
  If Modified Then MAddS(TL('Modifi'#130' : oui (', 'Modified: yes (') + NStr(K) + TL(' octets marqu'#130's)', ' bytes marked)'))
  Else MAddS(TL('Modifi'#130' : non', 'Modified: no'));
  MAddS(#10 + TL('Niveaux d''annulation : ', 'Undo levels: ') + IStr(UCount));
  Dummy := MShow(TL('Propri'#130't'#130's du fichier', 'File properties'), MB_OK Or MB_INFORMATION);
End;

Procedure DoInterp;
Var P, N : LongInt;
  Function W(Const L, V : String) : String;
  Begin
    W := L + V + #10;
  End;
Begin
  P := CurPos;
  N := FSize - P;
  MClr;
  MAddS('Offset ' + HexL(P, 8) + 'h (' + NStr(P) + ')'#10#10);
  If N < 1 Then
  Begin
    MAddS(TL('(fin du fichier)', '(end of file)'));
    Dummy := MShow(TL('Interpr'#130'tation des donn'#130'es', 'Data interpretation'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  MAddS(W(TL('Octet : ', 'Byte: '), HexB(GetB(P)) + 'h  ' + IStr(GetB(P)) + TL('  sign'#130' ', '  signed ') +
          IStr(S8(GetB(P))) + '  ' + BinB(GetB(P)) + 'b'));
  If N >= 2 Then
  Begin
    MAddS(W(TL('Mot (16 bits) petit-boutiste : ', 'Word (16 bits) little-endian: '), HexL(GetLE(P, 2), 4) + 'h  ' +
            IStr(GetLE(P, 2)) + TL('  sign'#130' ', '  signed ') + IStr(S16(GetLE(P, 2)))));
    MAddS(W(TL('Mot (16 bits) gros-boutiste : ', 'Word (16 bits) big-endian: '), HexL(GetBE(P, 2), 4) + 'h  ' +
            IStr(GetBE(P, 2)) + TL('  sign'#130' ', '  signed ') + IStr(S16(GetBE(P, 2)))));
  End;
  If N >= 4 Then
  Begin
    MAddS(W(TL('Double mot petit-boutiste : ', 'Dword little-endian: '), HexL(GetLE(P, 4), 8) + 'h  ' +
            UStr(GetLE(P, 4)) + TL('  sign'#130' ', '  signed ') + IStr(GetLE(P, 4))));
    MAddS(W(TL('Double mot gros-boutiste : ', 'Dword big-endian: '), HexL(GetBE(P, 4), 8) + 'h  ' +
            UStr(GetBE(P, 4)) + TL('  sign'#130' ', '  signed ') + IStr(GetBE(P, 4))));
  End;
  Dummy := MShow(TL('Interpr'#130'tation des donn'#130'es', 'Data interpretation'), MB_OK Or MB_INFORMATION);
End;

{ --- recherche --- }

Function PreparePat : Boolean;
Begin
  If FindHex Then PreparePat := SetPatHex(FindS)
  Else
  Begin
    SetPatText(FindS, FindCase);
    PreparePat := PatLen > 0;
  End;
End;

Function PatShown : String;
Begin
  If FindHex Then PatShown := FindS Else PatShown := '"' + FindS + '"';
End;

{ cherche depuis le curseur ; True : trouve (et choisi) }
Function DoFindNext(Down : Boolean; Quiet : Boolean) : Boolean;
Var F, St : LongInt;
Begin
  DoFindNext := False;
  If Not HaveFind Or Not PreparePat Then Exit;
  If Down Then
  Begin
    If SelLen > 0 Then St := SelLo + 1 Else St := CurPos + 1;
    If (SelLen = 0) And (CurPos = 0) And (TopLine = 0) Then St := 0;
  End
  Else
  Begin
    If SelLen > 0 Then St := SelLo - 1 Else St := CurPos - 1;
  End;
  WorkBegin;
  If Down Then F := FindFrom(St, True, 0, FSize) Else F := FindFrom(St, False, 0, FSize);
  If (F = -1) And Not Quiet Then
  Begin
    WorkEnd;
    DrawStatusOnly;
    If Down And (St > 0) Then
    Begin
      If Ask(PatShown + TL(' : fin du fichier atteinte.'#10'Continuer au d'#130'but ?', ': end of file reached.'#10
             + 'Continue from the start?'), MB_YESNO Or MB_QUERY) = MBID_YES Then
      Begin
        WorkBegin;
        F := FindFrom(0, True, 0, St + PatLen - 1);
        If F = -1 Then F := -4;
      End
      Else F := -3;
    End
    Else If Not Down And (St < FSize - PatLen) Then
    Begin
      If Ask(PatShown + TL(' : d'#130'but du fichier atteint.'#10'Continuer '#133' la fin ?', ': start of file reached.'#10
             + 'Continue from the end?'), MB_YESNO Or MB_QUERY) = MBID_YES Then
      Begin
        WorkBegin;
        F := FindFrom(FSize - 1, False, MaxI(0, St), FSize);
        If F = -1 Then F := -4;
      End
      Else F := -3;
    End;
  End;
  WorkEnd;
  If F >= 0 Then
  Begin
    SelOn := True;
    CurPos := F;
    SelAnc := F + PatLen - 1;
    InAsc := Not FindHex;
    Nib := 0;
    ShowFound;
    StatMsg := TL('Trouv'#130' '#133' l''offset ', 'Found at offset ') + HexL(F, 8) + 'h (' + NStr(F) + ').';
    DrawAll;
    DoFindNext := True;
  End
  Else If F = -2 Then
  Begin
    StatMsg := TL('Recherche arr'#136't'#130'e.', 'Search stopped.');
    DrawAll;
  End
  Else
  Begin
    StatMsg := TL('Introuvable : ', 'Not found: ') + PatShown;
    DrawAll;
    If (F <> -3) And Not Quiet Then Dummy := Ask(StatMsg, MB_OK Or MB_INFORMATION);
  End;
End;

Procedure DoFind;
Begin
  If FindDialog(False) <> ID_OK Then Exit;
  HaveFind := True;
  If DoFindNext(FindDown, False) Then ;
End;

Procedure DoReplace;
Var R, N, Cnt, F, St : LongInt; RB : Array[0..255] Of Byte; Ok, Stop : Boolean; S : String;
Begin
  If BigMode Then Exit;
  R := FindDialog(True);
  If R = ID_CANCEL Then Exit;
  HaveFind := True;
  FindDown := True;
  If Not EditMode Then
  Begin
    If Ask(TL('Le fichier est en lecture seule. Passer en mode '#130'dition ?', 'The file is read only. Switch to edit mode?'),
           MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
    EditMode := True;
  End;
  N := 0;
  If FindHex Then
  Begin
    If ReplS <> '' Then If ParseHex(ReplS, LongInt(@RB), 255, N) Then ;
  End
  Else
  Begin
    N := Length(ReplS);
    For F := 1 To N Do RB[F - 1] := Ord(ReplS[F]);
  End;
  If Not PreparePat Then Exit;
  If R = 32 Then
  Begin
    WorkBegin;
    Cnt := ReplaceAll(LongInt(@RB), N);
    WorkEnd;
    SelOn := False;
    CurPos := MinI(CurPos, MaxCur);
    EnsureVisible;
    If Cnt = -1 Then S := TL('M'#130'moire insuffisante.', 'Not enough memory.')
    Else If Cnt = -2 Then S := TL('Remplacement arr'#136't'#130' (rien n''a '#130't'#130' chang'#130').', 'Replace stopped (nothing changed).')
    Else If Cnt = 0 Then S := PatShown + TL(' est introuvable.', ' was not found.')
    Else S := NStr(Cnt) + TL(' remplacement(s). Ctrl+Z annule le tout.', ' replacement(s). Ctrl+Z undoes them all.');
    If Cnt > 0 Then StatMsg := NStr(Cnt) + TL(' remplacement(s).', ' replacement(s).') Else StatMsg := S;
    DrawAll;
    Dummy := Ask(S, MB_OK Or MB_INFORMATION);
    Exit;
  End;
  { une a une, avec confirmation }
  Cnt := 0;
  St := CurPos;
  Stop := False;
  While Not Stop Do
  Begin
    WorkBegin;
    F := FindFrom(St, True, 0, FSize);
    WorkEnd;
    If F < 0 Then Break;
    SelOn := True; SelAnc := F + PatLen - 1; CurPos := F; InAsc := Not FindHex;
    ShowFound;
    StatMsg := TL('Occurrence '#133' l''offset ', 'Match at offset ') + HexL(F, 8) + 'h';
    DrawAll;
    R := Ask(TL('Remplacer cette occurrence (offset ', 'Replace this match (offset ') + HexL(F, 8) + 'h) ?',
             MB_YESNOCANCEL Or MB_QUERY);
    If R = MBID_YES Then
    Begin
      GroupBegin;
      Ok := True;
      If N = PatLen Then Ok := EdOverwrite(F, LongInt(@RB), N)
      Else
      Begin
        Ok := EdDelete(F, PatLen);
        If Ok And (N > 0) Then Ok := EdInsert(F, LongInt(@RB), N);
      End;
      GroupEnd;
      If Not Ok Then Break;
      Inc(Cnt);
      St := F + N;
    End
    Else If R = MBID_NO Then St := F + 1
    Else Stop := True;
  End;
  SelOn := False;
  CurPos := MinI(CurPos, MaxCur);
  StatMsg := NStr(Cnt) + TL(' remplacement(s).', ' replacement(s).');
  EnsureVisible;
  DrawAll;
End;

Procedure DoGoto;
Begin
  If GotoDialog Then
  Begin
    { la ligne choisie au tiers de la vue, comme une occurrence trouvee }
    CurPos := MaxI(0, MinI(GotoV, MaxCur));
    ShowFound;
    MoveTo(GotoV, False);
  End;
End;

Procedure DoFill;
Var A, N, K : LongInt; T : PBytes; Ok : Boolean;
Begin
  If Not NeedEdit Then Exit;
  If SelLen <= 0 Then
  Begin
    Beep(TL('Choisissez d''abord un bloc (Maj+fl'#138'ches ou glisser).', 'Select a block first (Shift+arrows or drag).'));
    Exit;
  End;
  If Not FillDialog Then Exit;
  A := SelLo; N := SelLen;
  T := AllocBytes(N);
  If T = Nil Then
  Begin
    Beep(TL('M'#130'moire insuffisante.', 'Not enough memory.'));
    Exit;
  End;
  For K := 0 To N - 1 Do T^[K] := FillB[K Mod FillN];
  UndoLost := False;
  Ok := EdOverwrite(A, LongInt(T), N);
  FreeBytes(T);
  If Ok Then
  Begin
    StatMsg := NStr(N) + TL(' octets remplis.', ' bytes filled.');
    If UndoLost Then StatMsg := StatMsg + TL(' (sans annulation)', ' (no undo)');
  End;
  DrawAll;
End;

{ --- comparaison avec un autre fichier --- }

Procedure DoCompare;
Var S : String; H, Act, Sz, R, P, N, Got, K, Diff, First, FirstAll, Ad : LongInt; B : PBytes;
Begin
  S := '';
  If Not FileDialog(TL('Comparer avec', 'Compare with'), TL('Comparer', 'Compare'), True, S) Then Exit;
  H := 0; Act := 0;
  R := DosOpen(Z(S), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0);
  If R <> 0 Then
  Begin
    Dummy := Ask(TL('Impossible d''ouvrir ', 'Cannot open ') + S + ' : ' + ErrText(R) + '.', MB_OK Or MB_ERROR);
    Exit;
  End;
  Sz := 0;
  Dummy := DosSetFilePtr(H, 0, 2, LongInt(@Sz));
  Dummy := DosSetFilePtr(H, 0, 0, LongInt(@Act));
  B := AllocBytes(65536);
  If B = Nil Then
  Begin
    Dummy := DosClose(H);
    Exit;
  End;
  Diff := 0; First := -1; FirstAll := -1;
  P := 0;
  WorkBegin;
  N := MinI(Sz, FSize);
  While (P < N) And Not Cancel Do
  Begin
    Got := 0;
    If DosRead(H, LongInt(B), MinI(65536, N - P), LongInt(@Got)) <> 0 Then Break;
    If Got <= 0 Then Break;
    Ad := ChunkPtr(P, Got);
    For K := 0 To Got - 1 Do
      If B^[K] <> RdB(Ad + K) Then
      Begin
        Inc(Diff);
        If FirstAll < 0 Then FirstAll := P + K;
        If (First < 0) And (P + K > CurPos) Then First := P + K;
      End;
    P := P + Got;
    Pump(TL('Comparaison... ', 'Comparing... ') + IStr(Pct(P, N)) + ' %');
  End;
  WorkEnd;
  Dummy := DosClose(H);
  FreeBytes(B);
  If First < 0 Then First := FirstAll;
  MClr;
  MAddS(TL('Comparaison de ', 'Comparison of ') + FName + #10 + TL('avec ', 'with ') + S + #10#10);
  If Cancel Then MAddS(TL('Comparaison arr'#136't'#130'e '#133' l''offset ', 'Comparison stopped at offset ') + HexL(P, 8) + 'h.'#10);
  MAddS(TL('Tailles : ', 'Sizes: ') + NStr(FSize) + ' / ' + NStr(Sz) + TL(' octets', ' bytes') + #10);
  MAddS(TL('Octets compar'#130's : ', 'Bytes compared: ') + NStr(P) + #10);
  MAddS(TL('Octets diff'#130'rents : ', 'Different bytes: ') + NStr(Diff) + #10);
  If FSize <> Sz Then MAddS(TL('(les tailles diff'#138'rent : ', '(sizes differ: ') + NStr(Abs(FSize - Sz)) +
                            TL(' octets de plus dans l''un des fichiers)', ' more bytes in one of the files)') + #10);
  If First >= 0 Then
    MAddS(#10 + TL('Premi'#138're diff'#130'rence (apr'#138's le curseur) : offset ', 'First difference (after the cursor): offset ')
          + HexL(First, 8) + 'h' + TL(' ; le curseur y est plac'#130'.', '; the cursor is placed there.'))
  Else If (Diff = 0) And (FSize = Sz) And Not Cancel Then MAddS(#10 + TL('Les fichiers sont identiques.', 'The files are identical.'));
  Dummy := MShow(TL('Comparer', 'Compare'), MB_OK Or MB_INFORMATION);
  If First >= 0 Then MoveTo(First, False) Else DrawAll;
End;

{ --- aide --- }

Procedure ShowHelp;
Begin
  MClr;
  MAddS(TL('L''Editeur Hex montre un fichier en hexad'#130'cimal : offset, 16 octets par ligne et leurs caract'#138'res.'#10#10,
           'The Hex Editor shows a file in hexadecimal: offset, 16 bytes per line and their characters.'#10#10));
  MAddS(TL('Le fichier s''ouvre en lecture seule ; Edition -> Mode '#130'dition (Ctrl+E) permet de le modifier : ',
           'The file opens read only; Edit -> Edit mode (Ctrl+E) allows changes: '));
  MAddS(TL('chiffres hexad'#130'cimaux dans la colonne hexad'#130'cimale, caract'#138'res dans l''autre (Tab change ',
           'hexadecimal digits in the hexadecimal column, characters in the other one (Tab switches '));
  MAddS(TL('de colonne). Refrappe par d'#130'faut ; Inser : mode insertion. Suppr supprime, Ctrl+Z annule. ',
           'columns). Overtype by default; Ins: insert mode. Del deletes, Ctrl+Z undoes. '));
  MAddS(TL('Les octets modifi'#130's sont en rouge.'#10#10, 'Changed bytes are red.'#10#10));
  MAddS(TL('Rechercher (Ctrl+F) : texte ou suite hexad'#130'cimale (4D 5A 90), vers le bas ou le haut ; F3 : suivant, ',
           'Find (Ctrl+F): text or hexadecimal sequence (4D 5A 90), down or up; F3: next, '));
  MAddS(TL('Maj+F3 : pr'#130'c'#130'dent. Remplacer (Ctrl+H). Aller '#133' l''offset (Ctrl+G).'#10#10,
           'Shift+F3: previous. Replace (Ctrl+H). Go to offset (Ctrl+G).'#10#10));
  MAddS(TL('Bloc : Maj+fl'#138'ches ou glisser avec la souris ; Copier (hexad'#130'cimal ou texte), Coller, Remplir, ',
           'Block: Shift+arrows or drag with the mouse; Copy (hexadecimal or text), Paste, Fill, '));
  MAddS(TL('Enregistrer le bloc. Bouton 2 : menu contextuel.'#10#10, 'Save the block. Button 2: context menu.'#10#10));
  MAddS(TL('La barre de d'#130'filement montre o'#151' se trouve la partie affich'#130'e dans le fichier. ',
           'The scroll bar shows where the displayed part lies in the file. '));
  MAddS(TL('Jusqu'''#133' 16 Mo, le fichier est lu en m'#130'moire ; au-del'#133', par blocs et en lecture seule.'#10#10,
           'Up to 16 MB, the file is read in memory; beyond, in blocks and read only.'#10#10));
  MAddS(TL('Ligne de commande : HEXEDIT [fichier] [/EDIT] [/TEST]', 'Command line: HEXEDIT [file] [/EDIT] [/TEST]'));
  Dummy := MShow(TL('Aide - ', 'Help - ') + AppTitle, MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  MClr;
  MAddS(TL('Fl'#138'ches, Pg.Pr'#130'c, Pg.Suiv : d'#130'placer le curseur'#10, 'Arrows, PgUp, PgDn: move the cursor'#10));
  MAddS(TL('Origine, Fin : d'#130'but et fin de ligne'#10, 'Home, End: start and end of line'#10));
  MAddS(TL('Ctrl+Origine, Ctrl+Fin : d'#130'but et fin du fichier'#10, 'Ctrl+Home, Ctrl+End: start and end of file'#10));
  MAddS(TL('Maj+d'#130'placement : choisir un bloc ; Echap : l''abandonner'#10, 'Shift+move: select a block; Esc: drop it'#10));
  MAddS(TL('Tab : colonne hexad'#130'cimale / caract'#138'res'#10, 'Tab: hexadecimal / character column'#10));
  MAddS(TL('Ctrl+E : mode '#130'dition ; Inser : insertion / refrappe'#10, 'Ctrl+E: edit mode; Ins: insert / overtype'#10));
  MAddS(TL('Suppr : supprimer ; Retour arri'#138're : octet pr'#130'c'#130'dent'#10, 'Del: delete; Backspace: previous byte'#10));
  MAddS(TL('Ctrl+Z annuler, Ctrl+X couper, Ctrl+C copier (hex.), Ctrl+T copier (texte), Ctrl+V coller'#10,
           'Ctrl+Z undo, Ctrl+X cut, Ctrl+C copy (hex), Ctrl+T copy (text), Ctrl+V paste'#10));
  MAddS(TL('Ctrl+A tout choisir, Ctrl+F rechercher, F3 / Maj+F3 suivant / pr'#130'c'#130'dent'#10,
           'Ctrl+A select all, Ctrl+F find, F3 / Shift+F3 next / previous'#10));
  MAddS(TL('Ctrl+H remplacer, Ctrl+G aller '#133' l''offset, Ctrl+D interpr'#130'tation'#10,
           'Ctrl+H replace, Ctrl+G go to offset, Ctrl+D interpretation'#10));
  MAddS(TL('Ctrl+O ouvrir, Ctrl+S enregistrer, F1 aide, Alt+F4 quitter', 'Ctrl+O open, Ctrl+S save, F1 help, Alt+F4 exit'));
  Dummy := MShow(TL('Touches', 'Keys'), MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  MClr;
  MAddS(AppTitle + #10#10);
  MAddS(TL('Visualisation et modification d''un fichier en hexad'#130'cimal, recherche de texte ou de suites ',
           'Viewing and editing a file in hexadecimal, search of text or of hexadecimal '));
  MAddS(TL('hexad'#130'cimales, remplacement, blocs et comparaison.'#10#10, 'sequences, replace, blocks and comparison.'#10#10));
  MAddS('OS2-Zero - Sylvain Maltais (support@gladir.com)'#10'https://www.gladir.com/os2-0');
  Dummy := MShow(TL('Informations sur le produit', 'Product information'), MB_OK Or MB_INFORMATION);
End;

{ --- menu contextuel --- }

Var
  PopTpl : Array[0..1023] Of Byte;
  PopLen, PopCnt : LongInt;

Procedure PAdd(Id : LongInt; Const S : String);
Begin
  If Id = 0 Then S16W(@PopTpl, PopLen, MIS_SEPARATOR) Else S16W(@PopTpl, PopLen, MIS_TEXT);
  S16W(@PopTpl, PopLen + 2, 0);
  S16W(@PopTpl, PopLen + 4, Id);
  PopLen := PopLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@PopTpl) + PopLen, S);
    PopLen := PopLen + Length(S) + 1;
  End;
  Inc(PopCnt);
End;

Procedure Context(X, Y : LongInt);
Begin
  PopLen := 6; PopCnt := 0;
  PAdd(cmCopyHex, TL('~Copier en hexad'#130'cimal', '~Copy as hexadecimal'));
  PAdd(cmCopyTxt, TL('Copier en ~texte', 'Copy as te~xt'));
  If EditMode Then
  Begin
    PAdd(cmPaste, TL('C~oller', '~Paste'));
    If SelLen > 0 Then
    Begin
      PAdd(cmCut, TL('Co~uper', 'Cu~t'));
      PAdd(cmFill, TL('~Remplir le bloc...', '~Fill the block...'));
    End;
  End;
  PAdd(0, '');
  If SelLen > 0 Then PAdd(cmSaveBlk, TL('Enregistrer le ~bloc...', 'Save the ~block...'));
  PAdd(cmSelAll, TL('S'#130'lectionner ~tout', 'Select ~all'));
  PAdd(0, '');
  PAdd(cmGoto, TL('~Aller '#133' l''offset...', '~Go to offset...'));
  PAdd(cmInterp, TL('~Interpr'#130'tation des donn'#130'es...', '~Data interpretation...'));
  S16W(@PopTpl, 0, PopLen); S16W(@PopTpl, 2, 0); S16W(@PopTpl, 4, PopCnt);
  If CtxMenu <> 0 Then Dummy := WinDestroyWindow(CtxMenu);
  CtxMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@PopTpl));
  If CtxMenu <> 0 Then Dummy := WinPopupMenu(Client, Client, CtxMenu, X, Y, cmCopyHex, 0);
End;

{ --- edition au clavier --- }

Procedure TypeHex(D : LongInt);
Var P, V : LongInt; Ok : Boolean;
Begin
  If Not NeedEdit Then Exit;
  If SelOn Then SelOn := False;
  P := CurPos;
  If Nib = 0 Then
  Begin
    If InsMode Or (P >= FSize) Then
    Begin
      V := D Shl 4;
      Ok := EdInsert(P, LongInt(@V), 1);
    End
    Else
    Begin
      V := (GetB(P) And $0F) Or (D Shl 4);
      Ok := EdOverwrite(P, LongInt(@V), 1);
    End;
    If Not Ok Then
    Begin
      Beep(TL('M'#130'moire insuffisante.', 'Not enough memory.'));
      Exit;
    End;
    Nib := 1;
    StatMsg := '';
    EnsureVisible;
    DrawAll;
  End
  Else
  Begin
    { second chiffre : le meme octet (deja garde pour l'annulation) }
    If P < FSize Then
    Begin
      Buf^[P] := (Buf^[P] And $F0) Or D;
      If ModF <> Nil Then ModF^[P] := 1;
    End;
    Nib := 0;
    CurPos := MinI(P + 1, MaxCur);
    StatMsg := '';
    EnsureVisible;
    DrawAll;
  End;
End;

Procedure TypeChar(C : LongInt);
Var P : LongInt; Ok : Boolean;
Begin
  If Not NeedEdit Then Exit;
  SelOn := False;
  P := CurPos;
  If InsMode Or (P >= FSize) Then Ok := EdInsert(P, LongInt(@C), 1)
  Else Ok := EdOverwrite(P, LongInt(@C), 1);
  If Not Ok Then
  Begin
    Beep(TL('M'#130'moire insuffisante.', 'Not enough memory.'));
    Exit;
  End;
  CurPos := MinI(P + 1, MaxCur);
  Nib := 0;
  StatMsg := '';
  EnsureVisible;
  DrawAll;
End;

Procedure DoDelete;
Begin
  If Not NeedEdit Then Exit;
  If SelLen > 0 Then Begin If DeleteBlock Then ; End
  Else If CurPos < FSize Then Begin If EdDelete(CurPos, 1) Then ; End
  Else
  Begin
    Beep('');
    Exit;
  End;
  CurPos := MinI(CurPos, MaxCur);
  Nib := 0;
  StatMsg := '';
  EnsureVisible;
  DrawAll;
End;

Procedure DoBackspace;
Begin
  If Not NeedEdit Then Exit;
  If InsMode And (CurPos > 0) And (SelLen = 0) Then
  Begin
    If EdDelete(CurPos - 1, 1) Then CurPos := CurPos - 1;
    Nib := 0;
    StatMsg := '';
    EnsureVisible;
    DrawAll;
  End
  Else If SelLen > 0 Then DoDelete
  Else MoveTo(CurPos - 1, False);
End;

Procedure DoUndo;
Begin
  If BigMode Then Exit;
  If Not UndoOne Then
  Begin
    Beep(TL('Rien '#133' annuler.', 'Nothing to undo.'));
    Exit;
  End;
  SelOn := False;
  Nib := 0;
  CurPos := MaxI(0, MinI(CurPos, MaxCur));
  StatMsg := TL('Annul'#130'. ', 'Undone. ') + IStr(UCount) + TL(' niveau(x) restant(s).', ' level(s) left.');
  EnsureVisible;
  DrawAll;
End;

Procedure SetEditMode(On : Boolean);
Begin
  If On And BigMode Then
  Begin
    Dummy := Ask(TL('Ce fichier fait plus de 16 Mo : il est lu par blocs et reste en lecture seule.',
                    'This file is larger than 16 MB: it is read in blocks and stays read only.'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  EditMode := On;
  If Not On Then Nib := 0;
  CurPos := MinI(CurPos, MaxCur);
  If EditMode Then StatMsg := TL('Mode '#130'dition (Tab : colonne texte).', 'Edit mode (Tab: text column).')
  Else StatMsg := TL('Lecture seule.', 'Read only.');
  DrawAll;
End;

Procedure SetBpl(N : LongInt);
Begin
  BPL := N;
  EnsureVisible;
  DrawAll;
End;

Procedure Command(Id : LongInt);
Begin
  If Busy Then Exit;
  Case Id Of
    cmOpen : DoOpen;
    cmSave : If DoSave Then ;
    cmSaveAs : If SaveAs Then ;
    cmSaveBlk : DoSaveBlock;
    cmCompare : DoCompare;
    cmProps : DoProps;
    cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmEdit : SetEditMode(Not EditMode);
    cmIns :
      If EditMode Then
      Begin
        InsMode := Not InsMode;
        Nib := 0;
        DrawAll;
      End;
    cmUndo : DoUndo;
    cmCut :
      If NeedEdit And (SelLen > 0) Then
      Begin
        If InAsc Then CopyBlock(False) Else CopyBlock(True);
        DoDelete;
      End;
    cmCopyHex : CopyBlock(True);
    cmCopyTxt : CopyBlock(False);
    cmPaste : PasteClip;
    cmDel : DoDelete;
    cmSelAll :
      If FSize > 0 Then
      Begin
        SelOn := True; SelAnc := 0; CurPos := FSize - 1;
        EnsureVisible;
        StatMsg := '';
        DrawAll;
      End;
    cmFill : DoFill;
    cmFind : DoFind;
    cmNext : If HaveFind Then Begin If DoFindNext(True, False) Then ; End Else DoFind;
    cmPrev : If HaveFind Then Begin If DoFindNext(False, False) Then ; End Else DoFind;
    cmRepl : DoReplace;
    cmGoto : DoGoto;
    cmTop : MoveTo(0, False);
    cmBottom : MoveTo(MaxCur, False);
    cmBpl16 : SetBpl(16);
    cmBpl8 : SetBpl(8);
    cmUpper :
      Begin
        UpperHex := Not UpperHex;
        DrawAll;
      End;
    cmAscii :
      Begin
        Cp850 := False;
        DrawAll;
      End;
    cmCp850 :
      Begin
        Cp850 := True;
        DrawAll;
      End;
    cmInterp : DoInterp;
    cmHelp : ShowHelp;
    cmKeys : ShowKeys;
    cmAbout : ShowAbout;
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk, Ch, D : LongInt; Sh, Ct : Boolean;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Vk := Hi16(Mp2); Ch := Lo16(Mp2) And 255;
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If Busy Then
  Begin
    If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then Cancel := True;
    Exit;
  End;
  If (Fl And KC_ALT) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  Sh := (Fl And KC_SHIFT) <> 0;
  Ct := (Fl And KC_CTRL) <> 0;
  { Ctrl+lettre }
  If Ct And (((Fl And KC_CHAR) <> 0) Or ((Ch > 0) And (Ch < 32))) And ((Fl And KC_VIRTUALKEY) = 0) Then
  Begin
    If (Ch > 0) And (Ch < 27) Then Ch := Ch + 64;
    Case UpCase(Chr(Ch)) Of
      'O' : Command(cmOpen);
      'S' : Command(cmSave);
      'E' : Command(cmEdit);
      'Z' : Command(cmUndo);
      'X' : Command(cmCut);
      'C' : Command(cmCopyHex);
      'T' : Command(cmCopyTxt);
      'V' : Command(cmPaste);
      'A' : Command(cmSelAll);
      'F' : Command(cmFind);
      'H' : Command(cmRepl);
      'G' : Command(cmGoto);
      'D' : Command(cmInterp);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  { caracteres tapes (avant les touches du pave numerique) }
  If ((Fl And KC_CHAR) <> 0) And (Ch >= 32) And Not Ct Then
  Begin
    If InAsc Then TypeChar(Ch)
    Else
    Begin
      D := HexDigit(Chr(Ch));
      If D >= 0 Then TypeHex(D)
      Else If EditMode Then Beep(TL('Colonne hexad'#130'cimale : 0-9 et A-F (Tab : colonne des caract'#138'res).',
                                    'Hexadecimal column: 0-9 and A-F (Tab: character column).'))
      Else If NeedEdit Then ;
    End;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_LEFT :
        If (Nib = 1) And Not Sh Then MoveTo(CurPos, False) Else MoveTo(CurPos - 1, Sh);
      VK_RIGHT : MoveTo(CurPos + 1, Sh);
      VK_UP : MoveTo(CurPos - BPL, Sh);
      VK_DOWN :
        If CurPos + BPL <= MaxCur Then MoveTo(CurPos + BPL, Sh) Else MoveTo(CurPos, Sh);
      VK_PAGEUP :
        Begin
          TopLine := MaxI(0, TopLine - Rows);
          MoveTo(CurPos - Rows * BPL, Sh);
        End;
      VK_PAGEDOWN :
        Begin
          TopLine := MinI(MaxTop, TopLine + Rows);
          If CurPos + Rows * BPL <= MaxCur Then MoveTo(CurPos + Rows * BPL, Sh) Else MoveTo(MaxCur, Sh);
        End;
      VK_HOME :
        If Ct Then MoveTo(0, Sh) Else MoveTo(CurPos - CurPos Mod BPL, Sh);
      VK_END :
        If Ct Then MoveTo(MaxCur, Sh) Else MoveTo(CurPos - CurPos Mod BPL + BPL - 1, Sh);
      VK_TAB, VK_BACKTAB :
        Begin
          InAsc := Not InAsc;
          Nib := 0;
          DrawAll;
        End;
      VK_INSERT : Command(cmIns);
      VK_DELETE : DoDelete;
      VK_BACKSPACE : DoBackspace;
      VK_ESC :
        Begin
          SelOn := False;
          StatMsg := '';
          DrawAll;
        End;
      VK_F1 : ShowHelp;
      VK_F3 : If Sh Then Command(cmPrev) Else Command(cmNext);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

{ --- souris --- }

{ position sous le point (X, Y : de haut en bas) ; -1 : hors des donnees }
Function HitPos(X, Y : LongInt; Var Asc : Boolean) : LongInt;
Var R, I, P : LongInt;
Begin
  HitPos := -1;
  If Y < DataY Then R := -1 Else R := (Y - DataY) Div 16;
  If R < 0 Then R := 0;
  If R >= Rows Then R := Rows - 1;
  If X >= AscX - 4 Then
  Begin
    Asc := True;
    I := (X - AscX) Div 8;
    If X < AscX Then I := 0;
  End
  Else
  Begin
    Asc := False;
    I := 0;
    While (I < BPL - 1) And (X >= ByteX(I + 1) - 4) Do Inc(I);
  End;
  If I < 0 Then I := 0;
  If I > BPL - 1 Then I := BPL - 1;
  P := (TopLine + R) * BPL + I;
  If P > MaxCur Then P := MaxCur;
  HitPos := P;
End;

Function Mouse(Msg, Mp1, Mp2 : LongInt) : Boolean;
Var X, Y, P : LongInt; Asc, Sh : Boolean;
Begin
  Mouse := False;
  X := SLo(Mp1); Y := CliH - 1 - SHi(Mp1);
  If Busy Then
  Begin
    Mouse := Msg <> WM_MOUSEMOVE;
    Exit;
  End;
  Case Msg Of
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, Client);
        If (X >= SbX) Or (Y < HdrH) Or (Y >= CliH - StatH) Then Exit;
        If (FSize = 0) And Not EditMode Then Exit;
        Sh := ((Hi16(Mp2) And KC_SHIFT) <> 0) Or ((WinGetKeyState(HWND_DESKTOP, VK_SHIFT) And $8000) <> 0);
        P := HitPos(X, Y, Asc);
        InAsc := Asc;
        If Not Sh Then
        Begin
          SelOn := False;
          SelAnc := P;
        End;
        MoveTo(P, Sh);
        If Not Sh Then SelAnc := P;
        Dragging := True;
        Dummy := WinSetCapture(HWND_DESKTOP, Client);
        Mouse := True;
      End;
    WM_MOUSEMOVE :
      If Dragging Then
      Begin
        If (Y < DataY) And (TopLine > 0) Then Dec(TopLine)
        Else If (Y >= DataY + Rows * 16) And (TopLine < MaxTop) Then Inc(TopLine);
        P := HitPos(X, Y, Asc);
        If (P <> CurPos) And (FSize > 0) Then
        Begin
          If Not SelOn Then SelAnc := MinI(SelAnc, FSize - 1);
          SelOn := True;
          CurPos := P;
          Nib := 0;
          EnsureVisible;
          DrawAll;
        End;
      End;
    WM_BUTTON1UP :
      If Dragging Then
      Begin
        Dragging := False;
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        If SelOn And (SelAnc = CurPos) Then
        Begin
          SelOn := False;
          DrawAll;
        End;
      End;
    WM_BUTTON2DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, Client);
        If (X < SbX) And (Y >= DataY) And (Y < CliH - StatH) And (FSize > 0) Then
        Begin
          P := HitPos(X, Y, Asc);
          If Not InSel(P) Then
          Begin
            InAsc := Asc;
            MoveTo(P, False);
          End;
        End;
        Context(SLo(Mp1), SHi(Mp1));
        Mouse := True;
      End;
  End;
End;

Procedure VScroll(Id, Cmd, Pos : LongInt);
Begin
  If Busy Then Exit;
  Case Cmd Of
    SB_LINEUP : If Id = 0 Then ScrollTo(TopLine - 3) Else ScrollTo(TopLine - 1);
    SB_LINEDOWN : If Id = 0 Then ScrollTo(TopLine + 3) Else ScrollTo(TopLine + 1);
    SB_PAGEUP : ScrollTo(TopLine - Rows);
    SB_PAGEDOWN : ScrollTo(TopLine + Rows);
    SB_SLIDERTRACK, SB_SLIDERPOSITION :
      If Pos >= MaxTop Div SbK Then ScrollTo(MaxTop) Else ScrollTo(Pos * SbK);
  End;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_PAINT : PaintAll(H);
    WM_SIZE :
      Begin
        CliW := Lo16(Mp2); CliH := Hi16(Mp2);
        Layout;
        If Client <> 0 Then Dummy := WinInvalidateRect(H, 0, 0);
        UpdateSb;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : SyncMenu;
    WM_VSCROLL :
      Begin
        VScroll(Lo16(Mp1), Hi16(Mp2), Lo16(Mp2));
        Dummy := WinSetFocus(HWND_DESKTOP, Client);
      End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK, WM_BUTTON2DOWN, WM_MOUSEMOVE, WM_BUTTON1UP :
      If Mouse(Msg0, Mp1, Mp2) Then MainProc := 1 Else MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
    WM_CHAR :
      If KeyChar(Mp1, Mp2) Then MainProc := 1 Else MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
    WM_CLOSE :
      If Busy Then Cancel := True
      Else If ConfirmLose Then Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, K, Sw, Sh, Fw, Fh : LongInt;
  Rc : Array[0..3] Of LongInt;
  S, U, Lang, Arg : String;
  TestMode, StartEdit : Boolean;

BEGIN
  Lang := GetEnvS('LANGUAGE');
  If (Lang <> '') And (Lang[1] = '"') Then Delete(Lang, 1, 1);
  English := (Length(Lang) >= 2) And (UpCase(Lang[1]) = 'E') And (UpCase(Lang[2]) = 'N');
  InitTables;
  Hab := 0; Hmq := 0; Busy := False; Cancel := False;
  Buf := Nil; ModF := Nil; Cap := 0; FSize := 0; BigMode := False; BigH := 0;
  UCount := 0; PoolTop := 0; GrpCur := 0; NextGrp := 0; StateId := 0; SavedId := 0; NextId := 1;
  MemLimit := MemLimit0; SChunk := SChunkMax;
  Frame := 0; Client := 0; MenuH := 0; CtxMenu := 0; SbH := 0; DlgFr := 0; DlgCl := 0; DlgReg := False; DlgKind := 0;
  UpperHex := True; Cp850 := True; BPL := 16; TopLine := 0; CurPos := 0; Nib := 0;
  InAsc := False; SelOn := False; SelAnc := 0; EditMode := False; InsMode := False; Dragging := False;
  StatMsg := ''; FName := ''; HaveFind := False; FindS := ''; ReplS := ''; FindHex := False; FindCase := False;
  FindDown := True; GotoS := ''; GotoHex := True; FillS := '00'; FdDir := ''; SbK := 1;
  CliW := CW0; CliH := CH0; Rows := 20; Img := Nil; ImgCap := 0; ImgW := 0; ImgH := 0;
  Pool := AllocBytes(PoolMax);
  CacheBuf := AllocBytes(CacheSz);
  SBuf := AllocBytes(SChunkMax + 1024);
  If (Pool = Nil) Or (CacheBuf = Nil) Or (SBuf = Nil) Then Halt(8);
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') Do Dec(K);
  ExeDir := Copy(S, 1, K);
  TestMode := False; StartEdit := False; Arg := '';
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    U := UpStr(S);
    If U = '/TEST' Then TestMode := True
    Else If U = '/EDIT' Then StartEdit := True
    Else If Arg = '' Then Arg := S
    Else Arg := Arg + ' ' + S;
  End;
  Arg := Trim(Arg);
  If (Arg <> '') And (Arg[1] = '"') Then Delete(Arg, 1, 1);
  If (Arg <> '') And (Arg[Length(Arg)] = '"') Then Delete(Arg, Length(Arg), 1);
  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;
  If Not NewData Then Halt(8);
  InitFont;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('HexEditMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('HexEditMain'), Z2(AppTitle), 0, 0, 0,
                              LongInt(@Client));
  If Frame = 0 Then Halt(1);
  BuildMenu;
  SbH := WinCreateWindow(Client, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, CW0 - SbW, StatH, SbW, CH0 - StatH - HdrH,
                         Client, HWND_TOP, 50, 0, 0);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW0; Rc[3] := CH0;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  If Fw > Sw Then Fw := Sw;
  If Fh > Sh Then Fh := Sh;
  Rc[0] := MaxI(0, (Sw - Fw) Div 2); Rc[1] := MaxI(0, (Sh - Fh) Div 2);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, Rc[0], Rc[1], Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc));
  If (Rc[2] - Rc[0] > 0) And (Rc[3] - Rc[1] > 0) Then
  Begin
    CliW := Rc[2] - Rc[0]; CliH := Rc[3] - Rc[1];
  End;
  Layout;
  SetTitle;
  If Arg <> '' Then
  Begin
    S := Arg;
    If Not ((Length(S) >= 2) And (S[2] = ':')) Then S := FullName(S, CurDir);
    OpenPath(S);
    If StartEdit And Not BigMode Then EditMode := True;
  End;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  DrawAll;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  CloseData;
  Dummy := WinDestroyWindow(Frame);
END.
