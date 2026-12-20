{ NOTEPAD.PAS - Bloc-notes d'OS/2-0 (Presentation Manager).

  Compilation : OS2PC NOTEPAD.PAS NOTEPAD.EXE

  Portage du Bloc-notes de Pasdows 95 (KERNEL/VMM32.PAS, application
  integree au noyau de Pasdows) vers l'API d'OS/2 (PMWIN, PMGPI,
  DOSCALLS) et l'apparence de Warp 3. Les fenetres internes, la barre de
  menus dessinee, les boites Ouvrir et Enregistrer sous dessinees, la
  boite Rechercher dessinee, le presse-papiers et les boites de message
  du noyau de Pasdows sont remplaces par :
   - une fenetre standard de PM a bordure de taille (titre, menu
     systeme, reduction, agrandissement, liste des fenetres) avec ses
     barres de defilement de PM verticale et horizontale ;
   - la barre de menus de PM (Fichier, Edition, Recherche, Affichage,
     Fenetre, Aide ; mnemoniques ~, raccourcis, choix grises a
     l'ouverture du menu) ;
   - des boites de dialogue de PM : Ouvrir et Enregistrer sous (champ du
     nom, repertoire, liste des repertoires et des fichiers, masque),
     Rechercher (champ de saisie, case Respecter la casse, boutons
     Suivant et Annuler) ;
   - WinMessageBox (A propos, question avant de fermer un texte modifie,
     erreurs) ;
   - le presse-papiers de PM (CF_TEXT).
  Comme le Bloc-notes de Pasdows 95 : texte jusqu'a 256 Ko (CR seul en
  memoire, CR LF dans les fichiers ; LF seul et Ctrl+Z acceptes a la
  lecture), selection a la souris ou avec Maj et les fleches, Annuler
  (un second Annuler retablit), Couper, Copier, Coller, Supprimer,
  Selectionner tout, Heure/Date (F5), Rechercher (Ctrl+F) et Suivant
  (F3), question "Voulez-vous enregistrer les modifications ?" avant
  de fermer un texte modifie.

  Onglets (comme le Bloc-notes de Windows 11, avec l'apparence d'OS/2) :
   - une barre d'onglets en haut de la zone client, dessinee en GPI dans
     le style des onglets des carnets de Warp : biseaux gris (blanc en
     haut et a gauche, gris fonce et noir a droite), coin coupe en
     biais ; l'onglet actif est blanc, plus haut, et sans bord du bas :
     il est relie a la page (le texte). Chaque onglet montre le nom du
     fichier (ou "Sans titre", "Sans titre 2"...), une etoile quand le
     texte est modifie et une petite case de fermeture [x] ;
   - trop d'onglets pour la largeur : deux boutons a fleches, comme les
     fleches des carnets d'OS/2, font defiler la barre ;
   - chaque onglet garde son propre etat : texte, nom du fichier,
     encodage, fin de ligne, curseur, selection, defilement, Annuler,
     modifie. Seul l'onglet actif occupe les deux tampons de 256 Ko
     (texte et Annuler) ; les autres sont gardes dans des blocs a leur
     taille (StashTab / LoadTab) ;
   - Ctrl+T (ou Ctrl+N) nouvel onglet, Ctrl+W ou Ctrl+F4 fermer
     l'onglet, Ctrl+Tab / Ctrl+Maj+Tab et Ctrl+PgDn / Ctrl+PgUp onglet
     suivant ou precedent, Alt+1 a Alt+8 tel onglet, Alt+9 le dernier
     (Ctrl+1 a Ctrl+9 aussi, mais le clavier du systeme ne remet pas
     encore Ctrl+chiffre a PM, sauf Ctrl+2), Ctrl+Maj+S enregistrer
     tout, Ctrl+Maj+N nouvelle fenetre ;
   - souris : clic pour choisir, glisser pour reordonner, [x] pour
     fermer, double clic dans le vide de la barre pour un nouvel
     onglet, bouton 2 ou bouton du milieu : menu contextuel (Fermer,
     Fermer les autres, Fermer les onglets a droite, Enregistrer,
     Copier le chemin, Nouvel onglet) ;
   - menu Fenetre : onglet suivant et precedent, liste des documents
     ouverts (coche sur le document courant) ;
   - Ouvrir ouvre le fichier dans un nouvel onglet, sauf si l'onglet
     courant est vide et non modifie ; un fichier deja ouvert est
     seulement active ;
   - fermer le dernier onglet en ouvre un vide (le programme ne se ferme
     que par Fichier - Quitter ou la fermeture de la fenetre) : c'est ce
     que faisait deja Nouveau, qui gardait la fenetre avec un texte
     vide, et Ctrl+W repete ne ferme pas le programme par surprise ;
   - Quitter pose la question d'enregistrement pour chaque document
     modifie (en activant son onglet), puis garde la liste des onglets
     si l'option de session est cochee ;
   - la barre de titre montre le document courant, la barre d'etat
     (ligne, colonne, onglet, encodage, fin de ligne) suit l'onglet.
  Encodages : a l'ouverture, un fichier qui commence par EF BB BF est
  "UTF-8 avec BOM", un fichier dont tous les octets hauts forment des
  suites UTF-8 valides est "UTF-8", sinon "page de codes 850" (le texte
  du systeme). En memoire le texte est toujours en page 850 : les
  caracteres UTF-8 sont convertis (les guillemets, apostrophes, tirets
  et points de suspension typographiques en leurs equivalents ASCII,
  les autres en ?, avec un avertissement), et reconvertis a
  l'enregistrement. La fin de ligne (CR LF, LF ou CR) est reconnue a
  l'ouverture et gardee a l'enregistrement. Fichier - Encodage et
  Fichier - Fin de ligne les changent.
  Instance unique : NOTEPAD fichier lance pendant qu'un Bloc-notes est
  ouvert (Explorateur, bureau, ligne de commande) cherche la fenetre
  cliente de classe OS2NOTEPAD (WinBeginEnumWindows, WinWindowFromID
  FID_CLIENT, WinQueryClassName), ecrit le nom du fichier dans la
  memoire partagee nommee \SHAREMEM\NOTEPAD.OPN, poste WM_NPOPEN a la
  fenetre et attend qu'elle ait pris le nom (premier mot remis a 0) :
  le fichier s'ouvre dans un nouvel onglet de la fenetre existante, qui
  passe devant. Sans reponse en 4 secondes, le programme ouvre sa
  propre fenetre. Une boite modale ouverte dans la fenetre existante :
  le nom attend dans une file (minuterie) jusqu'a sa fermeture.
  Affichage - "Ouvrir les fichiers dans une nouvelle fenetre" (ou le
  parametre /N) garde une fenetre par lancement.
  Reglages (OS2.INI, application OS2NOTEPAD) : OpenIn (TABS ou WINDOW),
  Restore (rouvrir les onglets de la session precedente), StatusBar ;
  Count, Active, File0... : onglets de la session.

  Raccourcis : Ctrl+N, Ctrl+T, Ctrl+O, Ctrl+S, Ctrl+Maj+S, Ctrl+W,
  Ctrl+F4, Ctrl+Tab, Ctrl+PgDn, Ctrl+PgUp, Alt+1..9, Ctrl+Z, Ctrl+X,
  Ctrl+C, Ctrl+V (et Maj+Suppr, Ctrl+Inser, Maj+Inser, les touches CUA
  d'OS/2), Ctrl+A, Ctrl+F, F3, F5, Suppr ; NOTEPAD fichier ouvre un
  fichier, NOTEPAD /N fichier dans une nouvelle fenetre.
  L'interface suit la variable LANGUAGE de CONFIG.SYS (FR, EN, GR, IT,
  SP). }

Program Notepad;

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031; WM_HSCROLL = $0032;
  WM_INITMENU = $0033; WM_SETFOCUS = $000F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_BUTTON3DOWN = $0077;
  WM_CHAR = $007A;
  WM_USER = $1000; WM_NPOPEN = $104D;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_VERTSCROLL = $40; FCF_HORZSCROLL = $80; FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  FID_VERTSCROLL = $8006; FID_HORZSCROLL = $8007; FID_CLIENT = $8008;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_RESTORE = $1000;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  SBM_SETSCROLLBAR = $01A0; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4; SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  MM_INSERTITEM = $0180; MM_DELETEITEM = $0181; MM_QUERYITEM = $0182; MM_SETITEMATTR = $0192;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MB_OK = 0; MB_YESNOCANCEL = 5; MB_ICONQUESTION = $10; MB_WARNING = $20; MB_INFORMATION = $30;
  MB_MOVEABLE = $4000;
  MBID_YES = 6; MBID_NO = 7;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E; VK_INSERT = $1A;
  VK_F3 = $22; VK_F4 = $23; VK_F5 = $24;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_PALEGRAY = 15;
  { menus }
  idFile = 100; idNew = 101; idOpen = 102; idSave = 103; idSaveAs = 104; idExit = 105;
  idNewTab = 106; idNewWin = 107; idSaveAll = 108; idCloseTab = 109;
  idEdit = 110; idUndo = 111; idCut = 112; idCopy = 113; idPaste = 114; idDel = 115; idSelAll = 116;
  idTime = 117;
  idSearch = 120; idFind = 121; idFindNext = 122;
  idHelpM = 130; idAbout = 131;
  idEncM = 140; idEnc0 = 141; idEnc1 = 142; idEnc2 = 143; idEolM = 145; idEol0 = 146; idEol1 = 147; idEol2 = 148;
  idView = 150; idOptTabs = 151; idOptWin = 152; idOptSess = 153; idOptStat = 154;
  idWindow = 160; idNextTab = 161; idPrevTab = 162;
  idCtxClose = 170; idCtxOthers = 171; idCtxRight = 172; idCtxSave = 173; idCtxPath = 174;
  idWin0 = 200;
  { boites de dialogue }
  ID_OK = 1; ID_CANCEL = 2; ID_EF = 20; ID_LIST = 21; ID_CASE = 22;
  NoteMax = 262144;
  ChW = 8; ChH = 16;
  { onglets }
  MaxTabs = 32;
  TabH = 24;               { hauteur de la barre d'onglets }
  StatBarH = 20;           { hauteur de la barre d'etat }
  ArrW = 18;               { largeur d'un bouton a fleche }
  ShName = '\SHAREMEM\NOTEPAD.OPN';
  CfgApp = 'OS2NOTEPAD';
  { encodages et fins de ligne }
  ENC_850 = 0; ENC_UTF8 = 1; ENC_BOM = 2;
  EOL_CRLF = 0; EOL_LF = 1; EOL_CR = 2;
  { page de codes 850 -> Unicode (80h a FFh) }
  Cp850U : Array[0..127] Of LongInt = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE, $00EC, $00C4, $00C5,
    $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192,
    $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510,
    $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4,
    $00F0, $00D0, $00CA, $00CB, $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8, $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);

Type
  PByte = ^Byte;
  PLong = ^LongInt;
  TBytes = Array[0..NoteMax + 15] Of Byte;
  PBytes = ^TBytes;
  { etat d'un onglet ; pour l'onglet actif, le texte et l'etat d'edition
    sont dans les variables globales (Buf, Len, Cur...), seuls Enc, Eol
    et UNum servent }
  TTab = Record
    Path : String;
    Txt, Und : PBytes;
    TLen, ULen, TCap, UCap : LongInt;
    TCur, TSel, TTop, TLeft, TUPos : LongInt;
    TUOk, TDirty : Boolean;
    Enc, Eol, UNum : LongInt;
  End;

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
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom, HTo, P, N : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinBeginEnumWindows(H : LongInt) : LongInt; External 'PMWIN';
Function WinGetNextWindow(He : LongInt) : LongInt; External 'PMWIN';
Function WinEndEnumWindows(He : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClassName(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocSharedMem(PPb, PName, Cb, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';

Var
  Hab, Hmq, Frame, Client, MenuHw, Lang, Dummy : LongInt;
  NameZ, NameZ2, NameZ3, TxtBuf : Array[0..511] Of Byte;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  { texte : Buf[0..Len-1], CR seul ; Cur curseur ; Sel ancre (-1 : aucune) ;
    Top debut de la premiere ligne montree, TopLn son numero ; Left
    premiere colonne montree ; NLines nombre de lignes }
  Buf, UndoB : PBytes;
  Len, Cur, Sel, Top, TopLn, Left, NLines, MaxCol : LongInt;
  UndoLen, UndoPos : LongInt;
  UndoOk, Group, Dirty, MouseDown : Boolean;
  NotePath : String;
  FindStr : String;
  FindCase : Boolean;
  { CliW largeur de la zone client ; CliH hauteur de la zone du texte ;
    TxtTop ordonnee du haut du texte (sous la barre d'onglets) ; StatH
    hauteur de la barre d'etat (0 : cachee) }
  CliW, CliH, TxtTop, StatH : LongInt;
  { boites de dialogue }
  DlgEnd : LongInt;
  DlgFr, DlgCl, DlgEf, DlgLb, DlgDl, DlgCk : LongInt;
  FdDir, FdMask, FdRes : String;
  FdSave : Boolean;
  FdN : LongInt;
  FdItem : Array[0..399] Of String[64];
  FindBuf : Array[0..4095] Of Byte;
  RdBuf : Array[0..8191] Of Byte;
  { onglets }
  Tabs : Array[0..MaxTabs - 1] Of TTab;
  NTabs, CurTab, TabFirst, TabLast : LongInt;
  TabX1, TabX2, CloseX, CloseY : Array[0..MaxTabs - 1] Of LongInt;
  ArrowsOn, ShowCurTab : Boolean;
  DragTab, CloseDown, CtxTab, PopH : LongInt;
  LastTitle : String;
  WinSig : LongInt;
  { reglages }
  OptTabs, OptSession, OptStatus : Boolean;
  { instance unique : memoire partagee, noms en attente, boites modales }
  ShMem : LongInt;
  Pend : Array[0..MaxTabs - 1] Of String;
  NPend, ModalDepth : LongInt;
  { lecture des fichiers }
  LdCR, LdLossy : Boolean;

{ ------------------------------------------------------- utilitaires }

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

Procedure WrL(A, V : LongInt);
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdL(A : LongInt) : LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Procedure PutZ(A : LongInt; S : String);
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
    While (C <> 0) And (Length(S) < 250) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := RdB(A);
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

Function Z3(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ3), S);
  Z3 := LongInt(@NameZ3);
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function S16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  S16 := V;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function SVal(S : String) : LongInt;
Var K, V : LongInt;
Begin
  V := 0;
  For K := 1 To Length(S) Do
    If (S[K] >= '0') And (S[K] <= '9') Then V := V * 10 + Ord(S[K]) - 48;
  SVal := V;
End;

Function Pad2(N : LongInt) : String;
Begin
  If N < 10 Then Pad2 := '0' + IStr(N) Else Pad2 := IStr(N);
End;

Function GetEnvS(N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

Procedure LangInit;
Var S : String;
Begin
  S := UpStr(GetEnvS('LANGUAGE'));
  If (S <> '') And (S[1] = '"') Then Delete(S, 1, 1);
  S := Copy(S, 1, 2);
  If (S = '') Or (S = 'FR') Then Lang := 0
  Else If (S = 'GR') Or (S = 'DE') Then Lang := 2
  Else If S = 'IT' Then Lang := 3
  Else If (S = 'SP') Or (S = 'ES') Then Lang := 4
  Else Lang := 1;
End;

{ texte dans la langue courante (page de codes 850) }
Function L(Fr, En, De, It, Es : String) : String;
Begin
  Case Lang Of
    1 : L := En;
    2 : L := De;
    3 : L := It;
    4 : L := Es;
  Else
    L := Fr;
  End;
End;

Function AppName : String;
Begin
  AppName := L('Bloc-notes', 'Notepad', 'Editor', 'Blocco note', 'Bloc de notas');
End;

Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  BaseName := Copy(S, K + 1, 255);
End;

Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function MsgBox(T : String; Fl : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 1 To Length(T) Do If T[I] = '|' Then T[I] := Chr(10);
  Inc(ModalDepth);
  MsgBox := WinMessageBox(HWND_DESKTOP, Frame, Z(T), Z2(AppName), 0, Fl Or MB_MOVEABLE);
  Dec(ModalDepth);
End;

{ repertoire courant (X:\...\) }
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

Function FileExists(P : String) : Boolean;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  FileExists := False;
  If P = '' Then Exit;
  If DosOpen(Z(P), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0 Then
  Begin
    Dummy := DosClose(H);
    FileExists := True;
  End;
End;

{ ------------------------------------------- reglages (OS2.INI) }

Function CfgGet(K : String) : String;
Var B : Array[0..263] Of Byte;
Begin
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z(CfgApp), Z2(K), 0, LongInt(@B), 260);
  CfgGet := GetZ(LongInt(@B));
End;

Procedure CfgPut(K, V : String);
Begin
  Dummy := PrfWriteProfileString(-1, Z(CfgApp), Z2(K), Z3(V));
End;

Procedure LoadOpts;
Var S : String;
Begin
  S := UpStr(CfgGet('OpenIn'));
  OptTabs := S <> 'WINDOW';
  OptSession := CfgGet('Restore') = '1';
  OptStatus := CfgGet('StatusBar') <> '0';
End;

Procedure SaveOpts;
Begin
  If OptTabs Then CfgPut('OpenIn', 'TABS') Else CfgPut('OpenIn', 'WINDOW');
  If OptSession Then CfgPut('Restore', '1') Else CfgPut('Restore', '0');
  If OptStatus Then CfgPut('StatusBar', '1') Else CfgPut('StatusBar', '0');
End;

{ ---------------------------------------------------- texte (CR seul) }

Function LineStart(P : LongInt) : LongInt;
Begin
  While (P > 0) And (Buf^[P - 1] <> 13) Do Dec(P);
  LineStart := P;
End;

Function LineEnd(P : LongInt) : LongInt;
Begin
  While (P < Len) And (Buf^[P] <> 13) Do Inc(P);
  LineEnd := P;
End;

Function LineOf(P : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To P - 1 Do If Buf^[I] = 13 Then Inc(N);
  LineOf := N;
End;

{ nombre de lignes et ligne la plus longue (barres de defilement) }
Procedure Measure;
Var I, C : LongInt;
Begin
  NLines := 1; MaxCol := 0; C := 0;
  For I := 0 To Len - 1 Do
    If Buf^[I] = 13 Then
    Begin
      Inc(NLines);
      If C > MaxCol Then MaxCol := C;
      C := 0;
    End
    Else Inc(C);
  If C > MaxCol Then MaxCol := C;
End;

{ geometrie de la zone client : barre d'onglets en haut, barre d'etat
  en bas, texte entre les deux }
Procedure SetGeom(W, H : LongInt);
Begin
  CliW := W;
  If OptStatus Then StatH := StatBarH Else StatH := 0;
  TxtTop := MaxL(StatH + ChH, H - TabH);
  CliH := MaxL(ChH, TxtTop - StatH);
End;

Function Rows : LongInt;
Begin
  Rows := MaxL(1, CliH Div ChH);
End;

Function Cols : LongInt;
Begin
  Cols := MaxL(1, (CliW - 4) Div ChW);
End;

{ --------------------------------------------- noms des onglets }

Function TPath(K : LongInt) : String;
Begin
  If K = CurTab Then TPath := NotePath Else TPath := Tabs[K].Path;
End;

Function TIsDirty(K : LongInt) : Boolean;
Begin
  If K = CurTab Then TIsDirty := Dirty Else TIsDirty := Tabs[K].TDirty;
End;

Function Untitled(N : LongInt) : String;
Var S : String;
Begin
  S := L('Sans titre', 'Untitled', 'Unbenannt', 'Senza nome', 'Sin t'#161'tulo');
  If N > 1 Then S := S + ' ' + IStr(N);
  Untitled := S;
End;

Function TabName(K : LongInt) : String;
Begin
  If TPath(K) = '' Then TabName := Untitled(Tabs[K].UNum) Else TabName := BaseName(TPath(K));
End;

Function TabLabel(K : LongInt) : String;
Begin
  If TIsDirty(K) Then TabLabel := '*' + TabName(K) Else TabLabel := TabName(K);
End;

Function EncName(E : LongInt) : String;
Begin
  Case E Of
    ENC_UTF8 : EncName := 'UTF-8';
    ENC_BOM : EncName := L('UTF-8 avec BOM', 'UTF-8 with BOM', 'UTF-8 mit BOM', 'UTF-8 con BOM', 'UTF-8 con BOM');
  Else
    EncName := L('Page 850', 'Code page 850', 'Codepage 850', 'Codici 850', 'P'#160'gina 850');
  End;
End;

Function EolName(E : LongInt) : String;
Begin
  Case E Of
    EOL_LF : EolName := 'LF (Unix)';
    EOL_CR : EolName := 'CR (Mac)';
  Else
    EolName := 'CR LF';
  End;
End;

Procedure SetTitle;
Var S : String;
Begin
  If (CurTab < 0) Or (CurTab >= NTabs) Then Exit;
  S := TabLabel(CurTab) + ' - ' + AppName;
  If S <> LastTitle Then
  Begin
    LastTitle := S;
    Dummy := WinSetWindowText(Frame, Z(S));
  End;
End;

Procedure UpdateBars;
Var H : LongInt;
Begin
  H := WinWindowFromID(Frame, FID_VERTSCROLL);
  If H <> 0 Then
  Begin
    Dummy := WinSendMsg(H, SBM_SETTHUMBSIZE, Rows Or (MaxL(NLines, 1) Shl 16), 0);
    Dummy := WinSendMsg(H, SBM_SETSCROLLBAR, TopLn, MaxL(0, NLines - 1) Shl 16);
    Dummy := WinEnableWindow(H, Ord(NLines > Rows));
  End;
  H := WinWindowFromID(Frame, FID_HORZSCROLL);
  If H <> 0 Then
  Begin
    Dummy := WinSendMsg(H, SBM_SETTHUMBSIZE, Cols Or (MaxL(MaxCol + 1, 1) Shl 16), 0);
    Dummy := WinSendMsg(H, SBM_SETSCROLLBAR, Left, MaxL(0, MaxCol) Shl 16);
    Dummy := WinEnableWindow(H, Ord(MaxCol >= Cols));
  End;
End;

Procedure Redraw;
Begin
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ la premiere ligne montree devient la ligne N }
Procedure SetTopLine(N : LongInt);
Begin
  If N > NLines - 1 Then N := NLines - 1;
  If N < 0 Then N := 0;
  While TopLn < N Do
  Begin
    Top := LineEnd(Top) + 1;
    Inc(TopLn);
  End;
  While TopLn > N Do
  Begin
    Top := LineStart(Top - 1);
    Dec(TopLn);
  End;
End;

{ le curseur reste visible (lignes et colonnes) }
Procedure ShowCaret;
Var Ln, Col : LongInt;
Begin
  Ln := LineOf(Cur);
  If Ln < TopLn Then SetTopLine(Ln)
  Else If Ln >= TopLn + Rows Then SetTopLine(Ln - Rows + 1);
  Col := Cur - LineStart(Cur);
  If Col < Left Then Left := MaxL(0, Col - 8);
  If Col >= Left + Cols Then Left := Col - Cols + 8;
End;

Procedure SyncUI; Forward;

Procedure Changed;
Begin
  Measure;
  If Top > Len Then Begin Top := 0; TopLn := 0; End;
  Top := LineStart(MinL(Top, Len));
  TopLn := LineOf(Top);
  ShowCaret;
  UpdateBars;
  Redraw;
  SyncUI;
End;

Procedure SelRange(Var A, B : LongInt);
Begin
  A := MinL(Sel, Cur); B := MaxL(Sel, Cur);
End;

{ copie pour Annuler (debut d'un groupe de modifications) }
Procedure Snap;
Begin
  If Group Then Exit;
  Move(Buf^, UndoB^, Len);
  UndoLen := Len; UndoPos := Cur;
  UndoOk := True;
End;

Procedure Undo;
Var I, T, N : LongInt;
Begin
  If Not UndoOk Then Exit;
  { echange : un second Annuler retablit }
  N := MaxL(UndoLen, Len);
  For I := 0 To N - 1 Do
  Begin
    T := Buf^[I]; Buf^[I] := UndoB^[I]; UndoB^[I] := T;
  End;
  T := Len; Len := UndoLen; UndoLen := T;
  T := Cur; Cur := MinL(UndoPos, Len); UndoPos := T;
  Sel := -1; Dirty := True; Group := False;
End;

{ supprimer la selection ; True s'il y en avait une }
Function DelSel : Boolean;
Var A, B : LongInt;
Begin
  DelSel := False;
  If Sel < 0 Then Exit;
  SelRange(A, B);
  Sel := -1;
  If A = B Then Exit;
  Move(Buf^[B], Buf^[A], Len - B);
  Len := Len - (B - A); Cur := A;
  Dirty := True;
  DelSel := True;
End;

{ inserer N octets de Src (texte CR LF : les LF sont retires) }
Procedure InsertText(Src, N : LongInt);
Var I, C : LongInt;
Begin
  For I := 0 To N - 1 Do
  Begin
    C := RdB(Src + I);
    If (C = 10) Or (C = 0) Then Continue;
    If Len >= NoteMax Then
    Begin
      Dummy := WinAlarm(HWND_DESKTOP, 2);
      Break;
    End;
    If Cur < Len Then Move(Buf^[Cur], Buf^[Cur + 1], Len - Cur);
    Buf^[Cur] := C;
    Inc(Len); Inc(Cur);
  End;
  Dirty := True;
End;

Procedure InsertStr(S : String);
Begin
  If S <> '' Then InsertText(LongInt(@S[1]), Length(S));
End;

{ ----------------------------------------------------- presse-papiers }

{ texte CR LF (N octets a l'adresse A) dans le presse-papiers de PM }
Procedure ClipPut(A, N : LongInt);
Begin
  WrB(A + N, 0);
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    { CF_TEXT, CFI_POINTER : PM copie le texte }
    Dummy := WinSetClipbrdData(Hab, A, 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

Procedure CopySel;
Var A, B, I, K : LongInt; T : PBytes;
Begin
  If Sel < 0 Then Exit;
  SelRange(A, B);
  If A = B Then Exit;
  GetMem(T, (B - A) * 2 + 16);
  K := 0;
  For I := A To B - 1 Do
  Begin
    T^[K] := Buf^[I]; Inc(K);
    If Buf^[I] = 13 Then Begin T^[K] := 10; Inc(K); End;
  End;
  ClipPut(LongInt(T), K);
  FreeMem(T, (B - A) * 2 + 16);
End;

Procedure Paste;
Var A, N : LongInt;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then
  Begin
    N := 0;
    While (N < NoteMax) And (RdB(A + N) <> 0) Do Inc(N);
    Group := False; Snap; Dummy := DelSel;
    InsertText(A, N);
  End;
  Dummy := WinCloseClipbrd(Hab);
End;

{ ---------------------------------------------------------- fichiers }

{ caractere Unicode -> page de codes 850 (-1 : absent) }
Function Uni850(U : LongInt) : LongInt;
Var K : LongInt;
Begin
  Uni850 := -1;
  If U < $80 Then Begin Uni850 := U; Exit; End;
  For K := 0 To 127 Do
    If Cp850U[K] = U Then
    Begin
      Uni850 := K + 128;
      Exit;
    End;
End;

{ un octet de texte (page 850) dans Buf : CR, CR LF et LF seul donnent CR }
Procedure LdByte(C : LongInt);
Begin
  If Len >= NoteMax Then Exit;
  If C = 13 Then
  Begin
    Buf^[Len] := 13; Inc(Len); LdCR := True;
  End
  Else If C = 10 Then
  Begin
    If Not LdCR Then Begin Buf^[Len] := 13; Inc(Len); End;
    LdCR := False;
  End
  Else
  Begin
    If (C <> 26) And (C <> 0) Then Begin Buf^[Len] := C; Inc(Len); End;
    LdCR := False;
  End;
End;

{ un caractere Unicode venu d'un fichier UTF-8 }
Procedure LdUni(U : LongInt);
Var C : LongInt;
Begin
  If U = $FEFF Then Exit;
  C := Uni850(U);
  If C >= 0 Then Begin LdByte(C); Exit; End;
  Case U Of
    $2018, $2019, $201A, $201B, $2032 : LdByte(39);
    $201C, $201D, $201E, $201F, $2033 : LdByte(34);
    $2010, $2011, $2012, $2013, $2014, $2015, $2212 : LdByte(45);
    $2026 : Begin LdByte(46); LdByte(46); LdByte(46); End;
    $2022 : LdByte(250);
    $20AC : LdByte(Ord('E'));
  Else
    LdByte(Ord('?'));
    LdLossy := True;
  End;
End;

Procedure ResetDoc;
Begin
  Len := 0; Cur := 0; Sel := -1; Top := 0; TopLn := 0; Left := 0;
  Dirty := False; UndoOk := False; Group := False; UndoLen := 0; UndoPos := 0;
  NotePath := '';
  If (CurTab >= 0) And (CurTab < NTabs) Then
  Begin
    Tabs[CurTab].Enc := ENC_850;
    Tabs[CurTab].Eol := EOL_CRLF;
  End;
End;

{ charger Path dans l'onglet actif (vide : nouveau document) ; deux
  passes : la premiere reconnait l'encodage et la fin de ligne, la
  seconde convertit le texte en page 850 }
Function LoadFile(Path : String) : Boolean;
Var H, A, N, I, C, Pass, Pos0, Need, Cp, NCrLf, NLf, NCr, Enc : LongInt;
    Bom, Multi, Bad, PrevCR : Boolean;
Begin
  ResetDoc;
  LoadFile := Path = '';
  If Path <> '' Then
  Begin
    H := 0; A := 0;
    If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0 Then
    Begin
      Dummy := DosClose(H);
      Bom := False; Multi := False; Bad := False; NCrLf := 0; NLf := 0; NCr := 0;
      Enc := ENC_850;
      LdCR := False; LdLossy := False;
      For Pass := 1 To 2 Do
      Begin
        H := 0; A := 0;
        If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Break;
        Pos0 := 0; Need := 0; Cp := 0; PrevCR := False;
        Repeat
          N := 0;
          If DosRead(H, LongInt(@RdBuf), SizeOf(RdBuf), LongInt(@N)) <> 0 Then N := 0;
          For I := 0 To N - 1 Do
          Begin
            C := RdBuf[I];
            If Pass = 1 Then
            Begin
              { BOM }
              If (Pos0 + I = 0) And (C = $EF) And (N >= 3) And (RdBuf[1] = $BB) And (RdBuf[2] = $BF) Then Bom := True;
              { fins de ligne }
              If C = 13 Then
              Begin
                If PrevCR Then Inc(NCr);
                PrevCR := True;
              End
              Else
              Begin
                If C = 10 Then
                Begin
                  If PrevCR Then Inc(NCrLf) Else Inc(NLf);
                End
                Else If PrevCR Then Inc(NCr);
                PrevCR := False;
              End;
              { suites UTF-8 }
              If Need > 0 Then
              Begin
                If (C And $C0) = $80 Then
                Begin
                  Dec(Need);
                  If Need = 0 Then Multi := True;
                End
                Else
                Begin
                  Bad := True; Need := 0;
                End;
              End
              Else If C >= $80 Then
              Begin
                If (C >= $C2) And (C <= $DF) Then Need := 1
                Else If (C And $F0) = $E0 Then Need := 2
                Else If (C >= $F0) And (C <= $F4) Then Need := 3
                Else Bad := True;
              End;
            End
            Else If Enc = ENC_850 Then LdByte(C)
            Else
            Begin
              { decodage UTF-8 }
              If (Need > 0) And ((C And $C0) = $80) Then
              Begin
                Cp := (Cp Shl 6) Or (C And $3F);
                Dec(Need);
                If Need = 0 Then LdUni(Cp);
              End
              Else
              Begin
                If Need > 0 Then Begin LdUni(-1); Need := 0; End;
                If C < $80 Then LdByte(C)
                Else If (C And $E0) = $C0 Then Begin Need := 1; Cp := C And $1F; End
                Else If (C And $F0) = $E0 Then Begin Need := 2; Cp := C And $0F; End
                Else If (C And $F8) = $F0 Then Begin Need := 3; Cp := C And 7; End
                Else LdUni(-1);
              End;
            End;
            If (Pass = 2) And (Len >= NoteMax) Then Break;
          End;
          Pos0 := Pos0 + N;
        Until (N <= 0) Or ((Pass = 2) And (Len >= NoteMax));
        Dummy := DosClose(H);
        If Pass = 1 Then
        Begin
          If PrevCR Then Inc(NCr);
          If Bom Then Enc := ENC_BOM
          Else If Multi And Not Bad Then Enc := ENC_UTF8;
          Tabs[CurTab].Enc := Enc;
          If (NLf > NCrLf) And (NLf >= NCr) Then Tabs[CurTab].Eol := EOL_LF
          Else If (NCr > NCrLf) And (NCr > NLf) Then Tabs[CurTab].Eol := EOL_CR
          Else Tabs[CurTab].Eol := EOL_CRLF;
          Need := 0;
        End;
      End;
      NotePath := Path;
      LoadFile := True;
      If LdLossy Then
        Dummy := MsgBox(L('Certains caract'#138'res de ', 'Some characters of ', 'Einige Zeichen von ',
                          'Alcuni caratteri di ', 'Algunos caracteres de ') + BaseName(Path) +
                        L(' n''existent pas dans la page de codes 850 : ils sont remplac'#130's par ?.',
                          ' do not exist in code page 850: they are replaced by ?.',
                          ' fehlen in Codepage 850: sie werden durch ? ersetzt.',
                          ' non esistono nella tabella codici 850: sono sostituiti da ?.',
                          ' no existen en la p'#160'gina de c'#162'digos 850: se reemplazan por ?.'),
                        MB_OK Or MB_INFORMATION);
    End
    Else
      Dummy := MsgBox(L('Impossible d''ouvrir ', 'Cannot open ', 'Kann nicht '#148'ffnen: ',
                        'Impossibile aprire ', 'No se puede abrir ') + Path, MB_OK Or MB_WARNING);
  End;
  SetTitle;
  Changed;
End;

{ ecrire le texte dans Path (encodage et fin de ligne de l'onglet) ;
  False si impossible }
Function WriteFile(Path : String) : Boolean;
Var H, A, W, I, K, C, U, Enc, Eol : LongInt; Ok : Boolean;

  Procedure Flush;
  Begin
    If K > 0 Then
    Begin
      W := 0;
      If (DosWrite(H, LongInt(@RdBuf), K, LongInt(@W)) <> 0) Or (W <> K) Then Ok := False;
      K := 0;
    End;
  End;

  Procedure Put(V : LongInt);
  Begin
    RdBuf[K] := V; Inc(K);
  End;

Begin
  Ok := False;
  Enc := Tabs[CurTab].Enc; Eol := Tabs[CurTab].Eol;
  H := 0; A := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0 Then
  Begin
    Ok := True; K := 0;
    If Enc = ENC_BOM Then Begin Put($EF); Put($BB); Put($BF); End;
    For I := 0 To Len - 1 Do
    Begin
      C := Buf^[I];
      If C = 13 Then
      Begin
        If Eol <> EOL_LF Then Put(13);
        If Eol <> EOL_CR Then Put(10);
      End
      Else If (C >= $80) And (Enc <> ENC_850) Then
      Begin
        U := Cp850U[C - 128];
        If U < $800 Then
        Begin
          Put($C0 Or (U Shr 6)); Put($80 Or (U And $3F));
        End
        Else
        Begin
          Put($E0 Or (U Shr 12)); Put($80 Or ((U Shr 6) And $3F)); Put($80 Or (U And $3F));
        End;
      End
      Else Put(C);
      If K >= SizeOf(RdBuf) - 8 Then Flush;
    End;
    Flush;
    Dummy := DosClose(H);
  End;
  WriteFile := Ok;
  If Ok Then
  Begin
    NotePath := Path;
    Dirty := False;
    SetTitle;
  End
  Else
    Dummy := MsgBox(L('Impossible d''enregistrer ', 'Cannot save ', 'Kann nicht speichern: ',
                      'Impossibile salvare ', 'No se puede guardar ') + Path +
                    L(' (le CD-ROM est en lecture seule).', ' (the CD-ROM is read-only).',
                      ' (CD-ROM schreibgesch'#129'tzt).', ' (CD-ROM di sola lettura).',
                      ' (el CD-ROM es de s'#162'lo lectura).'), MB_OK Or MB_WARNING);
End;

{ ------------------------------------------- boites de dialogue de PM }

{ boite modale : la fenetre principale est desactivee jusqu'a DlgEnd }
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
  X := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, 20) - W) Div 2);
  Y := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, 21) - H) Div 2);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Function DlgRun(Focus : LongInt) : LongInt;
Begin
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
  DlgEnd := 0;
  Inc(ModalDepth);
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dec(ModalDepth);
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
Var C : LongInt;
Begin
  C := WinCreateWindow(DlgCl, Cls, Txt, Style Or WS_VISIBLE, X, Y, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  Ctl := C;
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

{ touches communes : Entree = OK, Echap = Annuler }
Function DlgKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
  Fl := Lo16(Mp1); Vk := Hi16(Mp2);
  DlgKey := 1;
  If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
    Dummy := WinPostMsg(H, WM_COMMAND, ID_OK, 0)
  Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then DlgEnd := ID_CANCEL
  Else DlgKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Procedure DlgPaint(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  Dummy := WinEndPaint(Hps);
End;

{ --- Ouvrir et Enregistrer sous --- }

Function FdMatch(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  N := UpStr(N); M := UpStr(M);
  I := 1; J := 1; SI := 0; SJ := 0;
  While I <= Length(N) Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then Begin Inc(I); Inc(J); End
    Else If (J <= Length(M)) And (M[J] = '*') Then Begin SJ := J; SI := I; Inc(J); End
    Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End
    Else Begin FdMatch := False; Exit; End;
  End;
  While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
  FdMatch := J > Length(M);
End;

Procedure FdAdd(S : String);
Begin
  If FdN > 399 Then Exit;
  FdItem[FdN] := S; Inc(FdN);
  Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(S));
End;

{ repertoires puis fichiers du masque }
Procedure FdFill;
Var H, N, Rc, Off, A, K, Pass : LongInt; S : String;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  FdN := 0;
  If Length(FdDir) > 3 Then FdAdd('[..]');
  For Pass := 1 To 2 Do
  Begin
    H := -1; N := 1;
    Rc := DosFindFirst(Z(FdDir + '*.*'), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := RdB(LongInt(@FindBuf) + Off + 24);
        S := '';
        For K := 0 To RdB(LongInt(@FindBuf) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@FindBuf) + Off + 29 + K));
        If (S <> '.') And (S <> '..') Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FdAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And ((FdMask = '*.*') Or FdMatch(S, FdMask)) Then FdAdd(S);
        End;
        Dec(N);
        K := RdB(LongInt(@FindBuf) + Off) Or (RdB(LongInt(@FindBuf) + Off + 1) Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dummy := WinSetWindowText(DlgDl, Z(FdDir + FdMask));
End;

Procedure FdEnter(D : String);
Var K : LongInt;
Begin
  If D = '..' Then
  Begin
    K := Length(FdDir) - 1;
    While (K > 0) And (FdDir[K] <> '\') Do Dec(K);
    If K > 0 Then FdDir := Copy(FdDir, 1, K);
  End
  Else FdDir := FdDir + D + '\';
  FdFill;
End;

{ choix du nom S (champ ou liste) : True si la boite est finie }
Function FdChoose(S : String) : Boolean;
Var H, N, A : LongInt;
Begin
  FdChoose := False;
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  If S = '' Then Exit;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    FdEnter(Copy(S, 2, Length(S) - 2));
    Exit;
  End;
  If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FdMask := S; FdFill;
    Exit;
  End;
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
  Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
  If S[Length(S)] = '\' Then
  Begin
    FdDir := S; FdFill;
    Exit;
  End;
  { repertoire existant : on y entre }
  H := -1; N := 1;
  If DosFindFirst(Z(S), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1) = 0 Then
  Begin
    A := RdB(LongInt(@FindBuf) + 24);
    Dummy := DosFindClose(H);
    If (A And $10) <> 0 Then
    Begin
      FdDir := S + '\'; FdFill;
      Exit;
    End;
  End;
  FdRes := S;
  FdChoose := True;
End;

Function FileProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I : LongInt;
Begin
  FileProc := 0;
  Case Msg Of
    WM_PAINT : DlgPaint(H);
    WM_CONTROL :
      If Lo16(Mp1) = ID_LIST Then
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < FdN) Then
        Begin
          If Hi16(Mp1) = LN_ENTER Then
          Begin
            If FdChoose(FdItem[I]) Then DlgEnd := ID_OK;
          End
          Else If Hi16(Mp1) = LN_SELECT Then
            If FdItem[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, Z(FdItem[I]));
        End;
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_OK Then
      Begin
        If FdChoose(CtlText(DlgEf)) Then DlgEnd := ID_OK;
      End
      Else If Lo16(Mp1) = ID_CANCEL Then DlgEnd := ID_CANCEL;
    WM_CHAR : FileProc := DlgKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    FileProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ boite Ouvrir (Save False) ou Enregistrer sous ; Name : nom propose,
  recoit le nom complet choisi }
Function FileDialog(Save : Boolean; Var Name : String) : Boolean;
Var W, H, C : LongInt; S, Title : String;
Begin
  FileDialog := False;
  W := 440; H := 330;
  If Save Then Title := L('Enregistrer sous', 'Save As', 'Speichern unter', 'Salva con nome', 'Guardar como')
  Else Title := L('Ouvrir', 'Open', #148'ffnen', 'Apri', 'Abrir');
  If Not DlgOpen('NPFILE', Title, W, H) Then Exit;
  C := Ctl(WC_STATIC, Z(L('Nom du fichier :', 'File name:', 'Dateiname:', 'Nome file:', 'Nombre:')),
           SS_TEXT Or DT_VCENTER, 10, H - 28, W - 20, 20, 10);
  Gray(C);
  DlgEf := Ctl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 10, H - 52, W - 20, 20, ID_EF);
  Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
  C := Ctl(WC_STATIC, Z(L('R'#130'pertoire :', 'Folder:', 'Ordner:', 'Cartella:', 'Carpeta:')),
           SS_TEXT Or DT_VCENTER, 10, H - 78, 100, 20, 11);
  Gray(C);
  DlgDl := Ctl(WC_STATIC, 0, SS_TEXT Or DT_VCENTER, 110, H - 78, W - 120, 20, 12);
  Gray(DlgDl);
  DlgLb := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 10, 44, W - 20, H - 44 - 86, ID_LIST);
  If Save Then S := L('Enregistrer', 'Save', 'Speichern', 'Salva', 'Guardar') Else S := L('Ouvrir', 'Open', #148'ffnen', 'Apri', 'Abrir');
  Dummy := Ctl(WC_BUTTON, Z(S), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 208, 8, 96, 26, ID_OK);
  Dummy := Ctl(WC_BUTTON, Z(L('Annuler', 'Cancel', 'Abbrechen', 'Annulla', 'Cancelar')),
               WS_TABSTOP Or BS_PUSHBUTTON, W - 104, 8, 96, 26, ID_CANCEL);
  FdSave := Save;
  FdMask := '*.TXT';
  FdDir := DirOf(Name);
  If FdDir = '' Then FdDir := CurDir;
  S := BaseName(Name);
  FdFill;
  Dummy := WinSetWindowText(DlgEf, Z(S));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(S) Shl 16, 0);
  FdRes := '';
  If DlgRun(DlgEf) = ID_OK Then
  Begin
    Name := FdRes;
    FileDialog := True;
  End;
  DlgClose;
End;

{ --- Rechercher --- }

Procedure FindNext(Quiet : Boolean);
Var I, K, N : LongInt; Ok : Boolean; C1, C2 : Char;
Begin
  If FindStr = '' Then Exit;
  N := Length(FindStr);
  For I := Cur To Len - N Do
  Begin
    Ok := True;
    For K := 1 To N Do
    Begin
      C1 := Chr(Buf^[I + K - 1]); C2 := FindStr[K];
      If Not FindCase Then Begin C1 := UpCase(C1); C2 := UpCase(C2); End;
      If C1 <> C2 Then Begin Ok := False; Break; End;
    End;
    If Ok Then
    Begin
      Sel := I; Cur := I + N; Group := False;
      ShowCaret; UpdateBars; Redraw;
      Exit;
    End;
  End;
  If Not Quiet Then
    Dummy := MsgBox(L('Impossible de trouver '#174' ', 'Cannot find "', '"', 'Impossibile trovare "',
                      'No se encuentra "') + FindStr +
                    L(' '#175'.', '".', '" nicht gefunden.', '".', '".'), MB_OK Or MB_INFORMATION);
End;

Function FindProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  FindProc := 0;
  Case Msg Of
    WM_PAINT : DlgPaint(H);
    WM_COMMAND :
      If Lo16(Mp1) = ID_OK Then
      Begin
        FindStr := CtlText(DlgEf);
        FindCase := WinSendMsg(DlgCk, BM_QUERYCHECK, 0, 0) <> 0;
        FindNext(False);
        Dummy := WinSetFocus(HWND_DESKTOP, DlgEf);
      End
      Else If Lo16(Mp1) = ID_CANCEL Then DlgEnd := ID_CANCEL;
    WM_CHAR : FindProc := DlgKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    FindProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure FindDialog;
Var C, W, H : LongInt;
Begin
  W := 400; H := 90;
  If Not DlgOpen('NPFIND', L('Rechercher', 'Find', 'Suchen', 'Trova', 'Buscar'), W, H) Then Exit;
  C := Ctl(WC_STATIC, Z(L('Rechercher :', 'Find what:', 'Suchen nach:', 'Trova:', 'Buscar:')),
           SS_TEXT Or DT_VCENTER, 10, H - 32, 100, 20, 10);
  Gray(C);
  DlgEf := Ctl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 110, H - 32, W - 230, 20, ID_EF);
  Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 63, 0);
  Dummy := WinSetWindowText(DlgEf, Z(FindStr));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(FindStr) Shl 16, 0);
  DlgCk := Ctl(WC_BUTTON, Z(L('Respecter la casse', 'Match case', 'Gro'#225'-/Kleinschreibung',
                                'Maiuscole/minuscole', 'Coincidir may'#163'sculas')),
               WS_TABSTOP Or BS_AUTOCHECKBOX, 10, 12, 220, 20, ID_CASE);
  Gray(DlgCk);
  Dummy := WinSendMsg(DlgCk, BM_SETCHECK, Ord(FindCase), 0);
  Dummy := Ctl(WC_BUTTON, Z(L('Suivant', 'Find Next', 'Weitersuchen', 'Successivo', 'Siguiente')),
               WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 110, H - 36, 100, 26, ID_OK);
  Dummy := Ctl(WC_BUTTON, Z(L('Annuler', 'Cancel', 'Abbrechen', 'Annulla', 'Cancelar')),
               WS_TABSTOP Or BS_PUSHBUTTON, W - 110, 8, 100, 26, ID_CANCEL);
  Dummy := DlgRun(DlgEf);
  DlgClose;
End;

{ ------------------------------------------------------- commandes }

{ question "enregistrer les modifications ?" (onglet actif) ; True si on
  peut continuer }
Function AskSave : Boolean;
Var R : LongInt; S : String;
Begin
  AskSave := True;
  If Not Dirty Then Exit;
  S := TabName(CurTab);
  R := MsgBox(L('Le texte du fichier ', 'The text in the ', 'Der Text in der Datei ', 'Il testo del file ',
                'El texto del archivo ') + S +
              L(' a '#130't'#130' modifi'#130'.|Voulez-vous enregistrer les modifications ?',
                ' file has changed.|Do you want to save the changes?',
                ' wurde ge'#132'ndert.|'#142'nderungen speichern?',
                ' '#138' stato modificato.|Salvare le modifiche?',
                ' ha cambiado.|'#168'Desea guardar los cambios?'), MB_YESNOCANCEL Or MB_ICONQUESTION);
  If R = MBID_YES Then
  Begin
    If NotePath = '' Then
    Begin
      S := CurDir + '*.TXT';
      If Not FileDialog(True, S) Then Begin AskSave := False; Exit; End;
      If (Pos('.', BaseName(S)) = 0) Then S := S + '.TXT';
      AskSave := WriteFile(S);
    End
    Else AskSave := WriteFile(NotePath);
  End
  Else If R <> MBID_NO Then AskSave := False;
End;

Procedure SaveAs;
Var S : String;
Begin
  If NotePath = '' Then S := CurDir + '*.TXT' Else S := NotePath;
  If FileDialog(True, S) Then
  Begin
    If Pos('.', BaseName(S)) = 0 Then S := S + '.TXT';
    Dummy := WriteFile(S);
  End;
End;

Procedure SaveCur;
Begin
  If NotePath = '' Then SaveAs Else Dummy := WriteFile(NotePath);
End;

Procedure About;
Begin
  Inc(ModalDepth);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame,
    Z(AppName + Chr(10) + 'OS/2-0 (Presentation Manager)' + Chr(10) +
      L('Port'#130' de Pasdows 95, avec onglets', 'Ported from Pasdows 95, with tabs',
        'Portiert von Pasdows 95, mit Tabs', 'Portato da Pasdows 95, con schede',
        'Portado de Pasdows 95, con pesta'#164'as') + Chr(10) + 'Copyright (C) 2026 Gladir.com'),
    Z2(L('A propos du Bloc-notes', 'About Notepad', #154'ber Editor', 'Informazioni su Blocco note',
         'Acerca del Bloc de notas')), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Dec(ModalDepth);
End;

Procedure TimeDate;
Var B : Array[0..15] Of Byte; T : String;
Begin
  FillChar(B, SizeOf(B), 0);
  Dummy := DosGetDateTime(LongInt(@B));
  T := Pad2(B[0]) + ':' + Pad2(B[1]) + ' ' + Pad2(B[4]) + '/' + Pad2(B[5]) + '/' + IStr(B[6] Or (B[7] Shl 8));
  Group := False; Snap; Dummy := DelSel;
  InsertStr(T);
End;

{ ---------------------------------------------------------- onglets }

{ l'etat de l'onglet actif passe des variables globales a son
  enregistrement (blocs a la taille du texte et de la copie pour
  Annuler) ; False s'il manque de memoire }
Function StashTab : Boolean;
Var P, Q : PBytes; N, M : LongInt;
Begin
  StashTab := True;
  If (CurTab < 0) Or (CurTab >= NTabs) Then Exit;
  N := Len + 16;
  GetMem(P, N);
  Q := Nil; M := 0;
  If UndoOk Then
  Begin
    M := UndoLen + 16;
    GetMem(Q, M);
  End;
  If (P = Nil) Or (UndoOk And (Q = Nil)) Then
  Begin
    If P <> Nil Then FreeMem(P, N);
    If Q <> Nil Then FreeMem(Q, M);
    Dummy := MsgBox(L('M'#130'moire insuffisante pour changer d''onglet.', 'Not enough memory to switch tabs.',
                      'Zu wenig Speicher.', 'Memoria insufficiente.', 'Memoria insuficiente.'), MB_OK Or MB_WARNING);
    StashTab := False;
    Exit;
  End;
  If Len > 0 Then Move(Buf^, P^, Len);
  If (Q <> Nil) And (UndoLen > 0) Then Move(UndoB^, Q^, UndoLen);
  Tabs[CurTab].Txt := P; Tabs[CurTab].TCap := N; Tabs[CurTab].TLen := Len;
  Tabs[CurTab].Und := Q; Tabs[CurTab].UCap := M; Tabs[CurTab].ULen := UndoLen;
  Tabs[CurTab].TCur := Cur; Tabs[CurTab].TSel := Sel; Tabs[CurTab].TTop := Top;
  Tabs[CurTab].TLeft := Left; Tabs[CurTab].TUPos := UndoPos;
  Tabs[CurTab].TUOk := UndoOk; Tabs[CurTab].TDirty := Dirty;
  Tabs[CurTab].Path := NotePath;
End;

{ l'onglet K devient l'onglet actif (son texte revient dans Buf) }
Procedure LoadTab(K : LongInt);
Var P : PBytes;
Begin
  CurTab := K;
  Len := 0;
  P := Tabs[K].Txt;
  If P <> Nil Then
  Begin
    Len := Tabs[K].TLen;
    If Len > 0 Then Move(P^, Buf^, Len);
    FreeMem(P, Tabs[K].TCap);
    Tabs[K].Txt := Nil;
  End;
  UndoOk := Tabs[K].TUOk; UndoLen := Tabs[K].ULen;
  P := Tabs[K].Und;
  If P <> Nil Then
  Begin
    If UndoLen > 0 Then Move(P^, UndoB^, UndoLen);
    FreeMem(P, Tabs[K].UCap);
    Tabs[K].Und := Nil;
  End
  Else UndoOk := False;
  Cur := MinL(Tabs[K].TCur, Len); Sel := Tabs[K].TSel; Top := MinL(Tabs[K].TTop, Len);
  If Sel > Len Then Sel := -1;
  Left := Tabs[K].TLeft; UndoPos := Tabs[K].TUPos;
  Dirty := Tabs[K].TDirty; NotePath := Tabs[K].Path;
  Group := False; MouseDown := False;
End;

{ memoire d'un onglet inactif }
Procedure FreeTab(K : LongInt);
Begin
  If Tabs[K].Txt <> Nil Then FreeMem(Tabs[K].Txt, Tabs[K].TCap);
  If Tabs[K].Und <> Nil Then FreeMem(Tabs[K].Und, Tabs[K].UCap);
  Tabs[K].Txt := Nil; Tabs[K].Und := Nil;
End;

{ plus petit numero de "Sans titre" libre }
Function FreeUNum : LongInt;
Var N, J : LongInt; Used : Boolean;
Begin
  N := 1;
  Repeat
    Used := False;
    For J := 0 To NTabs - 1 Do
      If (J <> CurTab) And (TPath(J) = '') And (Tabs[J].UNum = N) Then Used := True;
    If Used Then Inc(N);
  Until Not Used;
  FreeUNum := N;
End;

{ nouvel onglet vide, qui devient l'onglet actif ; Stash : garder
  d'abord l'onglet actif }
Function NewTab(Stash : Boolean) : Boolean;
Var K : LongInt;
Begin
  NewTab := False;
  If NTabs >= MaxTabs Then
  Begin
    Dummy := MsgBox(L('Trop d''onglets ouverts (32 au plus).', 'Too many tabs (32 at most).',
                      'Zu viele Tabs (h'#148'chstens 32).', 'Troppe schede (al massimo 32).',
                      'Demasiadas pesta'#164'as (32 como m'#160'ximo).'), MB_OK Or MB_WARNING);
    Exit;
  End;
  If Stash Then
    If Not StashTab Then Exit;
  K := NTabs;
  Inc(NTabs);
  Tabs[K].Path := ''; Tabs[K].Txt := Nil; Tabs[K].Und := Nil;
  Tabs[K].TLen := 0; Tabs[K].ULen := 0; Tabs[K].TCap := 0; Tabs[K].UCap := 0;
  Tabs[K].TCur := 0; Tabs[K].TSel := -1; Tabs[K].TTop := 0; Tabs[K].TLeft := 0; Tabs[K].TUPos := 0;
  Tabs[K].TUOk := False; Tabs[K].TDirty := False;
  Tabs[K].Enc := ENC_850; Tabs[K].Eol := EOL_CRLF; Tabs[K].UNum := 0;
  CurTab := K;
  ResetDoc;
  Tabs[K].UNum := FreeUNum;
  ShowCurTab := True;
  NewTab := True;
End;

Procedure SwitchTo(K : LongInt);
Begin
  If (K < 0) Or (K >= NTabs) Or (K = CurTab) Then Exit;
  If Not StashTab Then Exit;
  LoadTab(K);
  ShowCurTab := True;
  Changed;
End;

{ retirer l'onglet K sans question ; le dernier onglet ferme est
  remplace par un onglet vide }
Procedure DropTab(K : LongInt);
Var I, Was : LongInt;
Begin
  Was := CurTab;
  If K <> CurTab Then FreeTab(K);
  For I := K To NTabs - 2 Do Tabs[I] := Tabs[I + 1];
  Dec(NTabs);
  If NTabs = 0 Then
  Begin
    CurTab := -1;
    Dummy := NewTab(False);
  End
  Else If K = Was Then LoadTab(MinL(K, NTabs - 1))
  Else If K < Was Then Dec(CurTab);
  ShowCurTab := True;
  Changed;
End;

{ fermer l'onglet K (question si modifie) ; False si annule }
Function CloseTab(K : LongInt) : Boolean;
Begin
  CloseTab := False;
  If (K < 0) Or (K >= NTabs) Then Exit;
  If TIsDirty(K) Then
  Begin
    SwitchTo(K);
    If CurTab <> K Then Exit;
    If Not AskSave Then Begin Changed; Exit; End;
  End;
  DropTab(K);
  CloseTab := True;
End;

Procedure CloseOthers(K : LongInt);
Var J : LongInt;
Begin
  J := NTabs - 1;
  While J >= 0 Do
  Begin
    If J <> K Then
    Begin
      If Not CloseTab(J) Then Exit;
      If J < K Then Dec(K);
    End;
    Dec(J);
  End;
  SwitchTo(K);
End;

Procedure CloseRight(K : LongInt);
Begin
  While NTabs - 1 > K Do
    If Not CloseTab(NTabs - 1) Then Exit;
  SwitchTo(K);
End;

{ deplacer l'onglet A a la place B (glisser) }
Procedure MoveTab(A, B : LongInt);
Var T : TTab; I : LongInt;
Begin
  If (A = B) Or (A < 0) Or (B < 0) Or (A >= NTabs) Or (B >= NTabs) Then Exit;
  T := Tabs[A];
  If A < B Then
    For I := A To B - 1 Do Tabs[I] := Tabs[I + 1]
  Else
    For I := A DownTo B + 1 Do Tabs[I] := Tabs[I - 1];
  Tabs[B] := T;
  If CurTab = A Then CurTab := B
  Else If (A < CurTab) And (CurTab <= B) Then Dec(CurTab)
  Else If (B <= CurTab) And (CurTab < A) Then Inc(CurTab);
  ShowCurTab := True;
End;

{ ouvrir P : onglet deja ouvert active, sinon nouvel onglet (sauf si
  l'onglet actif est vide et non modifie) }
Function OpenPath(P : String) : Boolean;
Var K : LongInt; Fresh : Boolean;
Begin
  OpenPath := False;
  If P = '' Then Exit;
  For K := 0 To NTabs - 1 Do
    If UpStr(TPath(K)) = UpStr(P) Then
    Begin
      SwitchTo(K);
      OpenPath := True;
      Exit;
    End;
  Fresh := False;
  If (NotePath <> '') Or (Len <> 0) Or Dirty Then
  Begin
    If Not NewTab(True) Then Exit;
    Fresh := True;
  End;
  If LoadFile(P) Then
  Begin
    ShowCurTab := True;
    OpenPath := True;
  End
  Else If Fresh Then DropTab(CurTab);
End;

{ Enregistrer tout : chaque document modifie (Enregistrer sous pour un
  document sans nom) }
Procedure SaveAll;
Var K, Orig : LongInt;
Begin
  Orig := CurTab;
  For K := 0 To NTabs - 1 Do
    If TIsDirty(K) Then
    Begin
      SwitchTo(K);
      If CurTab = K Then SaveCur;
    End;
  SwitchTo(Orig);
  Changed;
End;

{ liste des onglets dans OS2.INI (option Restore) }
Procedure SaveSession;
Var K, N, A : LongInt;
Begin
  If Not OptSession Then Exit;
  N := 0; A := 0;
  For K := 0 To NTabs - 1 Do
    If TPath(K) <> '' Then
    Begin
      If K = CurTab Then A := N;
      CfgPut('File' + IStr(N), TPath(K));
      Inc(N);
    End;
  CfgPut('Count', IStr(N));
  CfgPut('Active', IStr(A));
End;

Procedure RestoreSession;
Var K, N, A : LongInt; P : String; Act : String;
Begin
  N := SVal(CfgGet('Count'));
  If N > MaxTabs Then N := MaxTabs;
  A := SVal(CfgGet('Active'));
  Act := '';
  For K := 0 To N - 1 Do
  Begin
    P := CfgGet('File' + IStr(K));
    If FileExists(P) Then
    Begin
      If OpenPath(P) And (K = A) Then Act := P;
    End;
  End;
  If Act <> '' Then Dummy := Ord(OpenPath(Act));
End;

{ toutes les questions d'enregistrement avant de quitter ; False si
  annule }
Function QueryQuit : Boolean;
Var K : LongInt;
Begin
  QueryQuit := False;
  For K := 0 To NTabs - 1 Do
    If TIsDirty(K) Then
    Begin
      SwitchTo(K);
      If CurTab <> K Then Exit;
      If Not AskSave Then Begin Changed; Exit; End;
    End;
  SaveSession;
  QueryQuit := True;
End;

{ Nouvelle fenetre : un autre NOTEPAD.EXE (parametre /N) }
Procedure NewWindow;
Var P : String; Res : Array[0..1] Of LongInt; Fail : Array[0..63] Of Byte; Rc : LongInt;
Begin
  P := ParamStr(0);
  If Pos(':', P) = 0 Then P := 'C:\NOTEPAD.EXE';
  PutZ(LongInt(@TxtBuf), P);
  PutZ(LongInt(@TxtBuf) + Length(P) + 1, '/N');
  WrB(LongInt(@TxtBuf) + Length(P) + 4, 0);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@Fail), 64, 4, LongInt(@TxtBuf), 0, LongInt(@Res), Z2(P));
  If Rc <> 0 Then
    Dummy := MsgBox(L('Impossible de lancer ', 'Cannot start ', 'Kann nicht starten: ', 'Impossibile avviare ',
                      'No se puede iniciar ') + P + ' (' + IStr(Rc) + ').', MB_OK Or MB_WARNING);
End;

{ menu Fenetre : liste des documents ouverts }
Procedure RebuildWinMenu;
Var It : Array[0..3] Of LongInt; H, K : LongInt; S : String;
Begin
  If MenuHw = 0 Then Exit;
  It[0] := 0; It[1] := 0; It[2] := 0; It[3] := 0;
  If WinSendMsg(MenuHw, MM_QUERYITEM, idWindow, LongInt(@It)) = 0 Then Exit;
  H := It[2];
  If H = 0 Then Exit;
  For K := 0 To MaxTabs - 1 Do Dummy := WinSendMsg(H, MM_DELETEITEM, idWin0 + K, 0);
  For K := 0 To NTabs - 1 Do
  Begin
    It[0] := $FFFF Or (MIS_TEXT Shl 16);
    If K = CurTab Then It[1] := MIA_CHECKED Or ((idWin0 + K) Shl 16)
    Else It[1] := (idWin0 + K) Shl 16;
    It[2] := 0; It[3] := 0;
    If K < 9 Then S := '~' + IStr(K + 1) + ' ' Else S := IStr(K + 1) + ' ';
    S := S + TabLabel(K);
    If TPath(K) <> '' Then S := S + '  (' + Copy(DirOf(TPath(K)), 1, 40) + ')';
    If K < 8 Then S := S + #9'Alt+' + IStr(K + 1)
    Else If K = NTabs - 1 Then S := S + #9'Alt+9';
    Dummy := WinSendMsg(H, MM_INSERTITEM, LongInt(@It), Z(S));
  End;
End;

{ titre et menu Fenetre a jour (le menu seulement s'il a change) }
Procedure SyncUI;
Var K, J, Sg : LongInt; S : String;
Begin
  If (CurTab < 0) Or (CurTab >= NTabs) Then Exit;
  SetTitle;
  Sg := NTabs * 7919 + CurTab * 131;
  For K := 0 To NTabs - 1 Do
  Begin
    S := TabLabel(K) + TPath(K);
    For J := 1 To Length(S) Do Sg := (Sg * 31 + Ord(S[J]) + K) And $3FFFFFFF;
  End;
  If Sg <> WinSig Then
  Begin
    WinSig := Sg;
    RebuildWinMenu;
  End;
End;

{ ------------------------------------------------- instance unique }

{ fenetre cliente d'un autre Bloc-notes (0 : aucun) }
Function FindOther : LongInt;
Var He, H, C : LongInt;
Begin
  FindOther := 0;
  He := WinBeginEnumWindows(HWND_DESKTOP);
  If He = 0 Then Exit;
  H := WinGetNextWindow(He);
  While H <> 0 Do
  Begin
    C := WinWindowFromID(H, FID_CLIENT);
    If (C <> 0) And (C <> Client) Then
    Begin
      TxtBuf[0] := 0;
      Dummy := WinQueryClassName(C, 64, LongInt(@TxtBuf));
      If GetZ(LongInt(@TxtBuf)) = 'OS2NOTEPAD' Then
      Begin
        FindOther := C;
        Break;
      End;
    End;
    H := WinGetNextWindow(He);
  End;
  Dummy := WinEndEnumWindows(He);
End;

{ remettre P a un Bloc-notes deja ouvert ; True s'il l'a pris }
Function SendToOther(P : String) : Boolean;
Var C, M, I : LongInt;
Begin
  SendToOther := False;
  C := FindOther;
  If C = 0 Then Exit;
  M := 0;
  If DosGetNamedSharedMem(LongInt(@M), Z(ShName), 3) <> 0 Then Exit;
  If M = 0 Then Exit;
  { un autre lancement en cours : attendre qu'il soit pris }
  I := 0;
  While (RdL(M) <> 0) And (I < 40) Do
  Begin
    Dummy := DosSleep(50);
    Inc(I);
  End;
  PutZ(M + 8, P);
  WrL(M + 4, C);
  WrL(M, 1);
  If WinPostMsg(C, WM_NPOPEN, 0, 0) = 0 Then
  Begin
    WrL(M, 0);
    Exit;
  End;
  I := 0;
  While (RdL(M) <> 0) And (I < 80) Do
  Begin
    Dummy := DosSleep(50);
    Inc(I);
  End;
  If RdL(M) <> 0 Then
  Begin
    WrL(M, 0);
    Exit;
  End;
  SendToOther := True;
End;

{ noms remis par d'autres lancements : ouverts quand aucune boite
  modale n'est ouverte }
Procedure ProcessPending;
Var K : LongInt; P : String;
Begin
  If (NPend = 0) Or (ModalDepth > 0) Or (DlgFr <> 0) Then Exit;
  Dummy := WinStopTimer(Hab, Client, 1);
  For K := 0 To NPend - 1 Do
  Begin
    P := Pend[K];
    Dummy := Ord(OpenPath(P));
  End;
  NPend := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE Or SWP_RESTORE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Changed;
End;

{ ---------------------------------------------------------- dessin }

Procedure TextAt(Hps, X, Row : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := TxtTop - (Row + 1) * ChH; Rc[2] := X + Length(S) * ChW; Rc[3] := TxtTop - Row * ChH;
  Dummy := WinFillRect(Hps, LongInt(@Rc), Bg);
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ rectangle plein (bornes comprises) }
Procedure Box(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := Y1; Rc[2] := X2 + 1; Rc[3] := Y2 + 1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

{ trait GPI }
Procedure GLine(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ texte a la position X, Y (bas du caractere) }
Procedure GText(Hps, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + Length(S) * ChW; Rc[3] := Y + ChH;
  Dummy := WinFillRect(Hps, LongInt(@Rc), Bg);
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ cadre en relief (Up) ou en creux }
Procedure Bevel(Hps, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var C1, C2 : LongInt;
Begin
  If Up Then Begin C1 := CLR_WHITE; C2 := CLR_DARKGRAY; End
  Else Begin C1 := CLR_DARKGRAY; C2 := CLR_WHITE; End;
  GLine(Hps, X1, Y1, X1, Y2, C1);
  GLine(Hps, X1, Y2, X2, Y2, C1);
  GLine(Hps, X2, Y2, X2, Y1, C2);
  GLine(Hps, X2, Y1, X1, Y1, C2);
End;

{ largeur d'un onglet }
Function TabW(K : LongInt) : LongInt;
Var W : LongInt;
Begin
  W := Length(TabLabel(K)) * ChW;
  If W < 56 Then W := 56;
  W := W + 30;
  If W > 184 Then W := 184;
  TabW := W;
End;

Function SumW(A, B : LongInt) : LongInt;
Var K, S : LongInt;
Begin
  S := 0;
  For K := A To B Do S := S + TabW(K) + 1;
  SumW := S;
End;

{ place des onglets montres (TabFirst..TabLast) et de leurs cases de
  fermeture ; fleches quand ils ne tiennent pas tous }
Procedure TabLayout;
Var K, X, Avail, Y0 : LongInt;
Begin
  For K := 0 To MaxTabs - 1 Do
  Begin
    TabX1[K] := -1; TabX2[K] := -1; CloseX[K] := -1; CloseY[K] := -1;
  End;
  Avail := CliW - 8;
  ArrowsOn := SumW(0, NTabs - 1) > Avail;
  If Not ArrowsOn Then TabFirst := 0
  Else
  Begin
    Avail := CliW - 8 - 2 * ArrW - 4;
    If TabFirst > NTabs - 1 Then TabFirst := NTabs - 1;
    If TabFirst < 0 Then TabFirst := 0;
    If ShowCurTab And (CurTab >= 0) Then
    Begin
      If CurTab < TabFirst Then TabFirst := CurTab;
      While (TabFirst < CurTab) And (SumW(TabFirst, CurTab) > Avail) Do Inc(TabFirst);
    End;
    While (TabFirst > 0) And (SumW(TabFirst - 1, NTabs - 1) <= Avail) Do Dec(TabFirst);
  End;
  ShowCurTab := False;
  Y0 := TxtTop;
  X := 4; TabLast := TabFirst - 1;
  For K := TabFirst To NTabs - 1 Do
  Begin
    If (X + TabW(K) > 4 + Avail) And (K > TabFirst) Then Break;
    TabX1[K] := X; TabX2[K] := X + TabW(K) - 1;
    CloseX[K] := TabX2[K] - 15;
    If K = CurTab Then CloseY[K] := Y0 + 6 Else CloseY[K] := Y0 + 5;
    X := X + TabW(K) + 1;
    TabLast := K;
  End;
End;

{ un onglet, a la maniere des onglets des carnets de Warp }
Procedure DrawTab(Hps, K : LongInt);
Var X1, X2, YB, YH, Fill, Edge, M, BX, BY : LongInt; Act : Boolean; S : String;
Begin
  Act := K = CurTab;
  X1 := TabX1[K]; X2 := TabX2[K];
  If Act Then
  Begin
    YB := TxtTop; YH := TxtTop + TabH - 2; X1 := X1 - 2; X2 := X2 + 2;
    Fill := CLR_WHITE; Edge := CLR_DARKGRAY;
  End
  Else
  Begin
    YB := TxtTop + 1; YH := TxtTop + TabH - 5;
    Fill := CLR_PALEGRAY; Edge := CLR_WHITE;
  End;
  Box(Hps, X1 + 1, YB, X2 - 2, YH - 1, Fill);
  Box(Hps, X1 + 3, YH - 1, X2 - 3, YH - 1, Fill);
  { gauche, biseau, haut : lumiere }
  GLine(Hps, X1, YB, X1, YH - 2, Edge);
  GLine(Hps, X1, YH - 2, X1 + 2, YH, Edge);
  GLine(Hps, X1 + 2, YH, X2 - 3, YH, Edge);
  { droite : ombre }
  GLine(Hps, X2 - 2, YH, X2, YH - 2, CLR_BLACK);
  GLine(Hps, X2, YH - 2, X2, YB, CLR_BLACK);
  GLine(Hps, X2 - 1, YH - 2, X2 - 1, YB, CLR_DARKGRAY);
  If Act Then GLine(Hps, X1 + 1, YB, X1 + 1, YH - 2, CLR_WHITE);
  { nom }
  S := TabLabel(K);
  M := MaxL(1, (X2 - X1 - 28) Div ChW);
  If Length(S) > M Then S := Copy(S, 1, MaxL(1, M - 2)) + '..';
  GText(Hps, X1 + 7, YB + 2, S, CLR_BLACK, Fill);
  { case de fermeture }
  BX := CloseX[K]; BY := CloseY[K];
  If Act Then BX := BX + 1;
  Box(Hps, BX + 1, BY + 1, BX + 9, BY + 9, CLR_PALEGRAY);
  Bevel(Hps, BX, BY, BX + 10, BY + 10, True);
  GLine(Hps, BX + 3, BY + 3, BX + 7, BY + 7, CLR_BLACK);
  GLine(Hps, BX + 3, BY + 7, BX + 7, BY + 3, CLR_BLACK);
  GLine(Hps, BX + 4, BY + 3, BX + 7, BY + 6, CLR_BLACK);
  GLine(Hps, BX + 4, BY + 7, BX + 7, BY + 4, CLR_BLACK);
End;

{ bouton a fleche (comme les fleches des carnets d'OS/2) }
Procedure DrawArrow(Hps, X, Y : LongInt; Right, En : Boolean);
Var I, C, Cx : LongInt;
Begin
  Box(Hps, X + 1, Y + 1, X + ArrW - 2, Y + 14, CLR_PALEGRAY);
  Bevel(Hps, X, Y, X + ArrW - 1, Y + 15, True);
  GLine(Hps, X + ArrW - 1, Y, X + ArrW - 1, Y + 15, CLR_BLACK);
  If En Then C := CLR_BLACK Else C := CLR_DARKGRAY;
  Cx := X + ArrW Div 2;
  For I := 0 To 4 Do
    If Right Then GLine(Hps, Cx - 2 + I, Y + 3 + I, Cx - 2 + I, Y + 12 - I, C)
    Else GLine(Hps, Cx + 2 - I, Y + 3 + I, Cx + 2 - I, Y + 12 - I, C);
End;

Function ArrowX : LongInt;
Begin
  ArrowX := CliW - 2 * ArrW - 3;
End;

Procedure PaintTabs(Hps : LongInt);
Var K, YT : LongInt;
Begin
  YT := TxtTop + TabH - 1;
  Box(Hps, 0, TxtTop, CliW - 1, YT, CLR_PALEGRAY);
  TabLayout;
  { bord du haut de la page }
  GLine(Hps, 0, TxtTop, CliW - 1, TxtTop, CLR_DARKGRAY);
  For K := TabFirst To TabLast Do
    If K <> CurTab Then DrawTab(Hps, K);
  If (CurTab >= TabFirst) And (CurTab <= TabLast) Then DrawTab(Hps, CurTab);
  If ArrowsOn Then
  Begin
    Box(Hps, ArrowX - 3, TxtTop + 1, CliW - 1, YT, CLR_PALEGRAY);
    DrawArrow(Hps, ArrowX, TxtTop + 4, False, TabFirst > 0);
    DrawArrow(Hps, ArrowX + ArrW, TxtTop + 4, True, TabLast < NTabs - 1);
  End;
End;

{ case en creux de la barre d'etat }
Procedure StatField(Hps, X1, X2 : LongInt; S : String);
Begin
  If X2 <= X1 + 4 Then Exit;
  Bevel(Hps, X1, 2, X2, StatH - 3, False);
  If Length(S) * ChW > X2 - X1 - 6 Then S := Copy(S, 1, MaxL(0, (X2 - X1 - 6) Div ChW));
  GText(Hps, X1 + 4, 2, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintStatus(Hps : LongInt);
Var Ln, Col, X, W : LongInt; S : String;
Begin
  If StatH = 0 Then Exit;
  Box(Hps, 0, 0, CliW - 1, StatH - 1, CLR_PALEGRAY);
  GLine(Hps, 0, StatH - 1, CliW - 1, StatH - 1, CLR_WHITE);
  Ln := LineOf(Cur); Col := Cur - LineStart(Cur);
  X := CliW - 4;
  S := EolName(Tabs[CurTab].Eol);
  W := Length(S) * ChW + 10;
  StatField(Hps, X - W, X, S);
  X := X - W - 4;
  S := EncName(Tabs[CurTab].Enc);
  W := Length(S) * ChW + 10;
  StatField(Hps, X - W, X, S);
  X := X - W - 4;
  S := L('Onglet ', 'Tab ', 'Tab ', 'Scheda ', 'Pesta'#164'a ') + IStr(CurTab + 1) + '/' + IStr(NTabs);
  W := Length(S) * ChW + 10;
  StatField(Hps, X - W, X, S);
  X := X - W - 4;
  S := L('Ligne ', 'Ln ', 'Zeile ', 'Riga ', 'L'#161'nea ') + IStr(Ln + 1) +
       L(', colonne ', ', Col ', ', Spalte ', ', colonna ', ', columna ') + IStr(Col + 1);
  StatField(Hps, 2, X, S);
End;

Procedure Paint(H : LongInt);
Var Hps, R, P, E, Q, C, SA, SB, X, Cs, Ch : LongInt; Rc : Array[0..3] Of LongInt; S : String; InSel, NowSel : Boolean;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  SetGeom(Rc[2], Rc[3]);
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE);
  SA := -1; SB := -1;
  If Sel >= 0 Then SelRange(SA, SB);
  Cs := Cols;
  P := Top;
  For R := 0 To Rows Do
  Begin
    If P > Len Then Break;
    E := LineEnd(P);
    { morceaux de meme etat (selectionne ou non) }
    Q := P + Left; C := 0; S := ''; X := 2; InSel := (Q >= SA) And (Q < SB);
    While (Q < E) And (C < Cs + 1) Do
    Begin
      NowSel := (Q >= SA) And (Q < SB);
      If (NowSel <> InSel) Or (Length(S) >= 200) Then
      Begin
        If InSel Then TextAt(Hps, X, R, S, CLR_WHITE, CLR_DARKBLUE) Else TextAt(Hps, X, R, S, CLR_BLACK, CLR_WHITE);
        X := X + Length(S) * ChW; S := ''; InSel := NowSel;
      End;
      Ch := Buf^[Q];
      If Ch = 9 Then Ch := 32;
      If Ch < 32 Then Ch := 32;
      S := S + Chr(Ch);
      Inc(Q); Inc(C);
    End;
    If InSel Then TextAt(Hps, X, R, S, CLR_WHITE, CLR_DARKBLUE) Else TextAt(Hps, X, R, S, CLR_BLACK, CLR_WHITE);
    { fin de ligne selectionnee }
    If (E >= SA) And (E < SB) And (E - P - Left >= 0) And (E - P - Left <= Cs) Then
    Begin
      Rc[0] := 2 + (E - P - Left) * ChW; Rc[1] := TxtTop - (R + 1) * ChH; Rc[2] := Rc[0] + 4; Rc[3] := TxtTop - R * ChH;
      Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKBLUE);
    End;
    { curseur }
    If (Cur >= P) And (Cur <= E) Then
    Begin
      C := Cur - P - Left;
      If (C >= 0) And (C <= Cs) Then
      Begin
        Rc[0] := 2 + C * ChW - 1; Rc[1] := TxtTop - (R + 1) * ChH + 1; Rc[2] := Rc[0] + 2; Rc[3] := TxtTop - R * ChH - 1;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_BLACK);
      End;
    End;
    P := E + 1;
  End;
  PaintStatus(Hps);
  PaintTabs(Hps);
  Dummy := WinEndPaint(Hps);
End;

{ position du texte sous le point X, Y de la zone client }
Function Hit(X, Y : LongInt) : LongInt;
Var R, P, Col : LongInt;
Begin
  R := (TxtTop - 1 - Y) Div ChH;
  If R < 0 Then R := 0;
  P := Top;
  While (R > 0) And (LineEnd(P) < Len) Do
  Begin
    P := LineEnd(P) + 1;
    Dec(R);
  End;
  Col := (X - 2 + 4) Div ChW + Left;
  If Col < 0 Then Col := 0;
  Hit := MinL(P + Col, LineEnd(P));
End;

{ onglet sous X (-1 : aucun) }
Function TabAt(X : LongInt) : LongInt;
Var K : LongInt;
Begin
  TabAt := -1;
  For K := TabFirst To TabLast Do
    If (X >= TabX1[K]) And (X <= TabX2[K]) Then
    Begin
      TabAt := K;
      Exit;
    End;
End;

Function InClose(K, X, Y : LongInt) : Boolean;
Begin
  InClose := (K >= 0) And (X >= CloseX[K] - 1) And (X <= CloseX[K] + 12) And (Y >= CloseY[K] - 1) And
             (Y <= CloseY[K] + 11);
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
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, Count);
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
Var H0, H1, H2 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idFile, L('~Fichier', '~File', '~Datei', '~File', '~Archivo'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idNewTab, L('~Nouvel onglet', '~New tab', '~Neuer Tab', '~Nuova scheda', '~Nueva pesta'#164'a') +
        Chr(9) + 'Ctrl+T');
  MItem(MIS_TEXT, 0, idNewWin, L('Nou~velle fen'#136'tre', 'New ~window', 'Neues ~Fenster', 'Nuova ~finestra',
        'Nueva ~ventana') + Chr(9) + 'Ctrl+Maj+N');
  MItem(MIS_TEXT, 0, idOpen, L('~Ouvrir...', '~Open...', #148'~ffnen...', '~Apri...', '~Abrir...') + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT, 0, idSave, L('~Enregistrer', '~Save', '~Speichern', '~Salva', '~Guardar') + Chr(9) + 'Ctrl+S');
  MItem(MIS_TEXT, 0, idSaveAs, L('Enregistrer ~sous...', 'Save ~As...', 'Speichern ~unter...', 'Salva ~con nome...',
        'Guardar ~como...'));
  MItem(MIS_TEXT, 0, idSaveAll, L('Enregistrer tou~t', 'Save a~ll', 'A~lle speichern', 'Salva ~tutto', 'Guardar ~todo') +
        Chr(9) + 'Ctrl+Maj+S');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idEncM, L('En~codage', 'Enco~ding', '~Kodierung', 'C~odifica', 'C~odificaci'#162'n'));
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idEnc0, L('~Page de codes 850', 'Code ~page 850', '~Codepage 850', 'Tabella codici ~850',
        '~P'#160'gina de c'#162'digos 850'));
  MItem(MIS_TEXT, 0, idEnc0 + 1, '~UTF-8');
  MItem(MIS_TEXT, 0, idEnc0 + 2, L('UTF-8 avec ~BOM', 'UTF-8 with ~BOM', 'UTF-8 mit ~BOM', 'UTF-8 con ~BOM',
        'UTF-8 con ~BOM'));
  MenuClose(H2, 3);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idEolM, L('Fin de ~ligne', '~Line endings', '~Zeilenende', 'Fine ~riga',
        'Fin de ~l'#161'nea'));
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idEol0, '~CR LF (OS/2, Windows)');
  MItem(MIS_TEXT, 0, idEol0 + 1, '~LF (Unix, Linux)');
  MItem(MIS_TEXT, 0, idEol0 + 2, 'C~R (Macintosh)');
  MenuClose(H2, 3);
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idCloseTab, L('~Fermer l''onglet', '~Close tab', 'Tab s~chlie'#225'en', 'C~hiudi scheda',
        'Ce~rrar pesta'#164'a') + Chr(9) + 'Ctrl+W');
  MItem(MIS_TEXT, 0, idExit, L('~Quitter', 'E~xit', '~Beenden', '~Esci', '~Salir'));
  MenuClose(H1, 12);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idEdit, L('~Edition', '~Edit', '~Bearbeiten', '~Modifica', '~Edici'#162'n'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idUndo, L('~Annuler', '~Undo', '~R'#129'ckg'#132'ngig', '~Annulla', '~Deshacer') + Chr(9) + 'Ctrl+Z');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idCut, L('Co~uper', 'Cu~t', '~Ausschneiden', '~Taglia', 'Cor~tar') + Chr(9) + 'Ctrl+X');
  MItem(MIS_TEXT, 0, idCopy, L('~Copier', '~Copy', '~Kopieren', '~Copia', '~Copiar') + Chr(9) + 'Ctrl+C');
  MItem(MIS_TEXT, 0, idPaste, L('C~oller', '~Paste', '~Einf'#129'gen', '~Incolla', '~Pegar') + Chr(9) + 'Ctrl+V');
  MItem(MIS_TEXT, 0, idDel, L('~Supprimer', 'De~lete', '~L'#148'schen', '~Elimina', '~Eliminar') + Chr(9) + 'Suppr');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idSelAll, L('S'#130'lectionner ~tout', 'Select ~All', 'Alles ~markieren', 'Seleziona ~tutto',
        'Seleccionar ~todo') + Chr(9) + 'Ctrl+A');
  MItem(MIS_TEXT, 0, idTime, L('~Heure/Date', 'Time/~Date', '~Uhrzeit/Datum', 'Ora/~Data', '~Hora y fecha') + Chr(9) + 'F5');
  MenuClose(H1, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idSearch, L('~Recherche', '~Search', '~Suchen', '~Cerca', '~Buscar'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idFind, L('~Rechercher...', '~Find...', '~Suchen...', '~Trova...', '~Buscar...') + Chr(9) + 'Ctrl+F');
  MItem(MIS_TEXT, 0, idFindNext, L('~Suivant', 'Find ~Next', '~Weitersuchen', 'Tr~ova successivo', 'Buscar ~siguiente') +
        Chr(9) + 'F3');
  MenuClose(H1, 2);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idView, L('~Affichage', '~View', '~Ansicht', '~Visualizza', '~Ver'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idOptTabs, L('Ouvrir les fichiers dans des ~onglets', 'Open files in ~tabs',
        'Dateien in ~Tabs '#148'ffnen', 'Apri i file in ~schede', 'Abrir archivos en ~pesta'#164'as'));
  MItem(MIS_TEXT, 0, idOptWin, L('Ouvrir les fichiers dans une nouvelle ~fen'#136'tre', 'Open files in a new ~window',
        'Dateien in neuem ~Fenster '#148'ffnen', 'Apri i file in una nuova ~finestra',
        'Abrir archivos en una ~ventana nueva'));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idOptSess, L('~Rouvrir les onglets de la session pr'#130'c'#130'dente',
        '~Reopen tabs from the previous session', 'Tabs der letzten Sitzung ~wiederherstellen',
        '~Riapri le schede della sessione precedente', '~Reabrir las pesta'#164'as de la sesi'#162'n anterior'));
  MItem(MIS_TEXT, 0, idOptStat, L('~Barre d'''#130'tat', '~Status bar', '~Statusleiste', '~Barra di stato',
        '~Barra de estado'));
  MenuClose(H1, 5);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idWindow, L('Fe~n'#136'tre', '~Window', '~Fenster', 'Fi~nestra', 'Ve~ntana'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idNextTab, L('Onglet ~suivant', 'Ne~xt tab', '~N'#132'chster Tab', 'Scheda ~successiva',
        'Pesta'#164'a ~siguiente') + Chr(9) + 'Ctrl+Tab');
  MItem(MIS_TEXT, 0, idPrevTab, L('Onglet ~pr'#130'c'#130'dent', '~Previous tab', '~Vorheriger Tab',
        'Scheda ~precedente', 'Pesta'#164'a ~anterior') + Chr(9) + 'Ctrl+Maj+Tab');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MenuClose(H1, 3);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, L('A~ide', '~Help', '~Hilfe', '~Guida', '~Ayuda'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idAbout, L('~A propos du Bloc-notes...', '~About Notepad...', #154'ber ~Editor...',
        '~Informazioni su Blocco note...', '~Acerca del Bloc de notas...'));
  MenuClose(H1, 1);
  MenuClose(H0, 6);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure MenuGray(Id : LongInt; Off : Boolean);
Var V : LongInt;
Begin
  If Off Then V := MIA_DISABLED Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (V Shl 16));
End;

Procedure MenuCheck(Id : LongInt; On : Boolean);
Var V : LongInt;
Begin
  If On Then V := MIA_CHECKED Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (V Shl 16));
End;

Function Dis(Off : Boolean) : LongInt;
Begin
  If Off Then Dis := MIA_DISABLED Else Dis := 0;
End;

{ menu contextuel d'un onglet (K = -1 : vide de la barre) ; X, Y dans
  la zone client }
Procedure TabPopup(K, X, Y : LongInt);
Var H0, N : LongInt; P : Array[0..1] Of LongInt;
Begin
  CtxTab := K;
  MenuLen := 0;
  H0 := MenuOpen;
  N := 1;
  If K >= 0 Then
  Begin
    MItem(MIS_TEXT, 0, idCtxClose, L('~Fermer', '~Close', '~Schlie'#225'en', '~Chiudi', '~Cerrar') + Chr(9) + 'Ctrl+W');
    MItem(MIS_TEXT, Dis(NTabs <= 1), idCtxOthers, L('Fermer les ~autres', 'Close ~others', '~Andere schlie'#225'en',
          'Chiudi le ~altre', 'Cerrar las ~dem'#160's'));
    MItem(MIS_TEXT, Dis(K >= NTabs - 1), idCtxRight, L('Fermer les onglets '#133' ~droite', 'Close tabs to the ~right',
          'Tabs ~rechts schlie'#225'en', 'Chiudi le schede a ~destra', 'Cerrar pesta'#164'as a la ~derecha'));
    MItem(MIS_SEPARATOR, 0, 0, '');
    MItem(MIS_TEXT, 0, idCtxSave, L('~Enregistrer', '~Save', '~Speichern', '~Salva', '~Guardar'));
    MItem(MIS_TEXT, Dis(TPath(K) = ''), idCtxPath, L('Copier le ~chemin', 'Copy ~path', '~Pfad kopieren',
          'Copia ~percorso', 'Copiar ~ruta'));
    MItem(MIS_SEPARATOR, 0, 0, '');
    N := 8;
  End;
  MItem(MIS_TEXT, 0, idNewTab, L('~Nouvel onglet', '~New tab', '~Neuer Tab', '~Nuova scheda', '~Nueva pesta'#164'a') +
        Chr(9) + 'Ctrl+T');
  MenuClose(H0, N);
  If PopH <> 0 Then Dummy := WinDestroyWindow(PopH);
  PopH := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
  P[0] := X; P[1] := Y;
  Dummy := WinMapWindowPoints(Client, HWND_DESKTOP, LongInt(@P), 1);
  If PopH <> 0 Then Dummy := WinPopupMenu(HWND_DESKTOP, Client, PopH, P[0], P[1], 0, 0);
End;

{ ------------------------------------------------------ commandes }

Procedure Command(Id : LongInt);
Var S : String; K : LongInt;
Begin
  Case Id Of
    idNew, idNewTab : Dummy := Ord(NewTab(True));
    idNewWin : NewWindow;
    idOpen :
      Begin
        If NotePath = '' Then S := CurDir + '*.TXT' Else S := DirOf(NotePath) + '*.TXT';
        If FileDialog(False, S) Then Dummy := Ord(OpenPath(S));
      End;
    idSave : SaveCur;
    idSaveAs : SaveAs;
    idSaveAll : SaveAll;
    idCloseTab : Dummy := Ord(CloseTab(CurTab));
    idExit : If QueryQuit Then Dummy := WinPostMsg(Client, WM_QUIT, 0, 0);
    idUndo : Undo;
    idCut : If Sel >= 0 Then Begin CopySel; Group := False; Snap; Dummy := DelSel; End;
    idCopy : CopySel;
    idPaste : Paste;
    idDel : Begin Group := False; Snap; If Not DelSel And (Cur < Len) Then
              Begin Move(Buf^[Cur + 1], Buf^[Cur], Len - Cur - 1); Dec(Len); Dirty := True; End; End;
    idSelAll : Begin Sel := 0; Cur := Len; End;
    idTime : TimeDate;
    idFind : FindDialog;
    idFindNext : If FindStr = '' Then FindDialog Else FindNext(False);
    idAbout : About;
    idEnc0, idEnc1, idEnc2 :
      If Tabs[CurTab].Enc <> Id - idEnc0 Then
      Begin
        Tabs[CurTab].Enc := Id - idEnc0;
        Dirty := True;
      End;
    idEol0, idEol1, idEol2 :
      If Tabs[CurTab].Eol <> Id - idEol0 Then
      Begin
        Tabs[CurTab].Eol := Id - idEol0;
        Dirty := True;
      End;
    idOptTabs : Begin OptTabs := True; SaveOpts; End;
    idOptWin : Begin OptTabs := False; SaveOpts; End;
    idOptSess :
      Begin
        OptSession := Not OptSession;
        SaveOpts;
        If Not OptSession Then CfgPut('Count', '0');
      End;
    idOptStat :
      Begin
        OptStatus := Not OptStatus;
        SaveOpts;
        SetGeom(CliW, TxtTop + TabH);
      End;
    idNextTab : If NTabs > 1 Then SwitchTo((CurTab + 1) Mod NTabs);
    idPrevTab : If NTabs > 1 Then SwitchTo((CurTab + NTabs - 1) Mod NTabs);
    idCtxClose : Dummy := Ord(CloseTab(CtxTab));
    idCtxOthers : If (CtxTab >= 0) And (CtxTab < NTabs) Then CloseOthers(CtxTab);
    idCtxRight : If (CtxTab >= 0) And (CtxTab < NTabs) Then CloseRight(CtxTab);
    idCtxSave :
      If (CtxTab >= 0) And (CtxTab < NTabs) Then
      Begin
        SwitchTo(CtxTab);
        If CurTab = CtxTab Then SaveCur;
      End;
    idCtxPath :
      If (CtxTab >= 0) And (CtxTab < NTabs) And (TPath(CtxTab) <> '') Then
      Begin
        S := TPath(CtxTab);
        PutZ(LongInt(@FindBuf), S);
        ClipPut(LongInt(@FindBuf), Length(S));
      End;
  Else
    If (Id >= idWin0) And (Id < idWin0 + MaxTabs) Then
    Begin
      K := Id - idWin0;
      If K < NTabs Then SwitchTo(K);
    End;
  End;
  Changed;
End;

{ ---------------------------------------------------------- clavier }

Procedure DoKey(Fl, Ch, Vk, Sc : LongInt);
Var LS, LE, Col, Old, N : LongInt; Sh, Ctrl : Boolean; C : Char;
Begin
  Sh := (Fl And KC_SHIFT) <> 0;
  Ctrl := (Fl And KC_CTRL) <> 0;
  { onglets : Ctrl+Tab, Ctrl+Maj+Tab (le clavier donne le code etendu 94h,
    sans touche virtuelle : PMWIN ne le traduit pas en VK_TAB),
    Ctrl+PgDn, Ctrl+PgUp, Ctrl+F4 }
  If Ctrl And ((Sc = $94) Or (Sc = $0F)) Then
  Begin
    If Sh Then Command(idPrevTab) Else Command(idNextTab);
    Exit;
  End;
  { Ctrl+1 a Ctrl+8 : tel onglet ; Ctrl+9 : le dernier (touches de la
    rangee des chiffres, par leur code de balayage : sur un clavier
    AZERTY les chiffres sont en majuscule). Le noyau ne remet pour
    l'instant que Ctrl+2 a PM (les autres Ctrl+chiffre n'ont pas de code
    au BIOS) : Alt+1 a Alt+9 font la meme chose (ClientProc). }
  If Ctrl And (Sc >= $02) And (Sc <= $0A) Then
  Begin
    If Sc = $0A Then SwitchTo(NTabs - 1)
    Else If Sc - 2 < NTabs Then SwitchTo(Sc - 2);
    Exit;
  End;
  If Ctrl And ((Fl And KC_VIRTUALKEY) <> 0) Then
  Begin
    If (Vk = VK_TAB) And Not Sh Then Begin Command(idNextTab); Exit; End;
    If (Vk = VK_BACKTAB) Or ((Vk = VK_TAB) And Sh) Then Begin Command(idPrevTab); Exit; End;
    If Vk = VK_PAGEDOWN Then Begin Command(idNextTab); Exit; End;
    If Vk = VK_PAGEUP Then Begin Command(idPrevTab); Exit; End;
    If Vk = VK_F4 Then Begin Command(idCloseTab); Exit; End;
  End;
  If Ctrl And ((Fl And KC_CHAR) <> 0) Or Ctrl And (Ch > 0) And ((Fl And KC_VIRTUALKEY) = 0) Then
  Begin
    If (Ch >= 1) And (Ch <= 26) Then Ch := Ch + 64;
    C := UpCase(Chr(Ch));
    Case C Of
      'A' : Command(idSelAll);
      'C' : Command(idCopy);
      'X' : Command(idCut);
      'V' : Command(idPaste);
      'Z' : Command(idUndo);
      'N' : If Sh Then Command(idNewWin) Else Command(idNewTab);
      'T' : Command(idNewTab);
      'W' : Command(idCloseTab);
      'O' : Command(idOpen);
      'S' : If Sh Then Command(idSaveAll) Else Command(idSave);
      'F' : Command(idFind);
    End;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    { touches CUA d'OS/2 : Maj+Inser coller, Ctrl+Inser copier, Maj+Suppr
      couper }
    If (Vk = VK_INSERT) And Sh And Not Ctrl Then Begin Command(idPaste); Exit; End;
    If (Vk = VK_INSERT) And Ctrl And Not Sh Then Begin Command(idCopy); Exit; End;
    If (Vk = VK_DELETE) And Sh And Not Ctrl Then Begin Command(idCut); Exit; End;
    If Vk = VK_F3 Then Begin Command(idFindNext); Exit; End;
    If Vk = VK_F5 Then Begin Command(idTime); Exit; End;
    Old := Cur;
    Case Vk Of
      VK_LEFT, VK_RIGHT, VK_HOME, VK_END, VK_UP, VK_DOWN, VK_PAGEUP, VK_PAGEDOWN :
      Begin
        Case Vk Of
          VK_LEFT : If Cur > 0 Then Dec(Cur);
          VK_RIGHT : If Cur < Len Then Inc(Cur);
          VK_HOME : If Ctrl Then Cur := 0 Else Cur := LineStart(Cur);
          VK_END : If Ctrl Then Cur := Len Else Cur := LineEnd(Cur);
          VK_UP, VK_PAGEUP :
            For N := 1 To MaxL(1, (Ord(Vk = VK_PAGEUP) * (Rows - 1))) Do
            Begin
              LS := LineStart(Cur); Col := Cur - LS;
              If LS > 0 Then
              Begin
                LS := LineStart(LS - 1); LE := LineEnd(LS);
                Cur := MinL(LS + Col, LE);
              End;
            End;
        Else
          For N := 1 To MaxL(1, (Ord(Vk = VK_PAGEDOWN) * (Rows - 1))) Do
          Begin
            LS := LineStart(Cur); Col := Cur - LS;
            LE := LineEnd(Cur);
            If LE < Len Then
            Begin
              LS := LE + 1; LE := LineEnd(LS);
              Cur := MinL(LS + Col, LE);
            End;
          End;
        End;
        If Sh Then
        Begin
          If Sel < 0 Then Sel := Old;
        End
        Else Sel := -1;
        Group := False;
        ShowCaret; UpdateBars; Redraw;
        Exit;
      End;
      VK_DELETE :
      Begin
        Command(idDel);
        Exit;
      End;
      VK_BACKSPACE :
      Begin
        Snap; Group := True;
        If Not DelSel And (Cur > 0) Then
        Begin
          Move(Buf^[Cur], Buf^[Cur - 1], Len - Cur);
          Dec(Len); Dec(Cur);
          Dirty := True;
        End;
        Changed;
        Exit;
      End;
      VK_ENTER, VK_NEWLINE : Ch := 13;
      VK_TAB : Ch := 9;
    End;
  End;
  If (Ch = 13) Or (Ch = 9) Or ((Ch >= 32) And (Ch < 256)) Then
  Begin
    Snap;
    Dummy := DelSel;
    Group := True;
    InsertStr(Chr(Ch));
    Changed;
  End;
End;

{ ------------------------------------------------------ zone client }

{ clic dans la barre d'onglets }
Procedure TabClick(X, Y : LongInt);
Var K : LongInt;
Begin
  If ArrowsOn And (X >= ArrowX) Then
  Begin
    If X < ArrowX + ArrW Then
    Begin
      If TabFirst > 0 Then Dec(TabFirst);
    End
    Else If TabLast < NTabs - 1 Then Inc(TabFirst);
    Redraw;
    Exit;
  End;
  K := TabAt(X);
  If K < 0 Then Exit;
  If InClose(K, X, Y) Then
  Begin
    CloseDown := K;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
    Exit;
  End;
  SwitchTo(K);
  DragTab := CurTab;
  Dummy := WinSetCapture(HWND_DESKTOP, Client);
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, N, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_SIZE :
    Begin
      Dummy := WinQueryWindowRect(H, LongInt(@Rc));
      SetGeom(Rc[2], Rc[3]);
      ShowCurTab := True;
      { fenetre reduite en icone : la premiere ligne montree ne bouge pas
        (sinon le texte serait decale a la restauration) }
      If Rc[3] >= TabH + StatH + 2 * ChH Then ShowCaret;
      UpdateBars; Redraw;
    End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
    Begin
      Dummy := WinSetFocus(HWND_DESKTOP, H);
      X := S16(Mp1); Y := S16(Mp1 Shr 16);
      If Y >= TxtTop Then
      Begin
        { barre d'onglets ; double clic dans le vide : nouvel onglet }
        If (Msg = WM_BUTTON1DBLCLK) And (TabAt(X) < 0) And Not (ArrowsOn And (X >= ArrowX)) Then Command(idNewTab)
        Else TabClick(X, Y);
        ClientProc := 1;
        Exit;
      End;
      If Y < StatH Then
      Begin
        ClientProc := 1;
        Exit;
      End;
      Cur := Hit(X, Y); Sel := Cur; Group := False;
      MouseDown := True;
      Dummy := WinSetCapture(HWND_DESKTOP, H);
      Redraw;
      ClientProc := 1;
    End;
    WM_BUTTON2DOWN, WM_BUTTON3DOWN :
    Begin
      X := S16(Mp1); Y := S16(Mp1 Shr 16);
      If Y >= TxtTop Then
      Begin
        If Not (ArrowsOn And (X >= ArrowX)) Then TabPopup(TabAt(X), X, Y);
        ClientProc := 1;
      End
      Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    End;
    WM_MOUSEMOVE :
    Begin
      X := S16(Mp1); Y := S16(Mp1 Shr 16);
      If DragTab >= 0 Then
      Begin
        { l'onglet ne change de place que si la souris est dans sa place
          d'arrivee (sinon deux onglets de largeurs differentes
          s'echangeraient sans fin) }
        K := TabAt(X);
        If (K >= 0) And (K <> DragTab) Then
          If ((K > DragTab) And (X >= TabX2[K] - TabW(DragTab) + 1)) Or
             ((K < DragTab) And (X <= TabX1[K] + TabW(DragTab) - 1)) Then
          Begin
            MoveTab(DragTab, K);
            DragTab := K;
            TabLayout;
            Redraw;
            SyncUI;
          End;
      End
      Else If MouseDown Then
      Begin
        N := Hit(X, Y);
        If Y < StatH Then N := MinL(Len, LineEnd(N) + 1);
        If N <> Cur Then
        Begin
          Cur := N;
          ShowCaret; UpdateBars; Redraw;
        End;
      End;
      ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    End;
    WM_BUTTON1UP :
    Begin
      X := S16(Mp1); Y := S16(Mp1 Shr 16);
      If CloseDown >= 0 Then
      Begin
        K := CloseDown;
        CloseDown := -1;
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        If InClose(K, X, Y) Then Dummy := Ord(CloseTab(K));
        Redraw;
      End
      Else If DragTab >= 0 Then
      Begin
        DragTab := -1;
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        Redraw;
      End
      Else If MouseDown Then
      Begin
        MouseDown := False;
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        If Sel = Cur Then Sel := -1;
        Redraw;
      End;
      ClientProc := 1;
    End;
    WM_VSCROLL :
    Begin
      Case Hi16(Mp2) Of
        SB_LINEUP : SetTopLine(TopLn - 1);
        SB_LINEDOWN : SetTopLine(TopLn + 1);
        SB_PAGEUP : SetTopLine(TopLn - Rows + 1);
        SB_PAGEDOWN : SetTopLine(TopLn + Rows - 1);
        SB_SLIDERTRACK, SB_SLIDERPOSITION : SetTopLine(S16(Mp2));
      End;
      UpdateBars; Redraw;
    End;
    WM_HSCROLL :
    Begin
      Case Hi16(Mp2) Of
        SB_LINEUP : Dec(Left);
        SB_LINEDOWN : Inc(Left);
        SB_PAGEUP : Left := Left - Cols + 4;
        SB_PAGEDOWN : Left := Left + Cols - 4;
        SB_SLIDERTRACK, SB_SLIDERPOSITION : Left := S16(Mp2);
      End;
      If Left > MaxCol Then Left := MaxCol;
      If Left < 0 Then Left := 0;
      UpdateBars; Redraw;
    End;
    WM_CHAR :
    Begin
      If (Lo16(Mp1) And KC_KEYUP) = 0 Then
      Begin
        If ((Lo16(Mp1) And KC_ALT) <> 0) Then
        Begin
          { Alt+1 a Alt+8 : tel onglet, Alt+9 : le dernier (comme les
            fenetres du Client IRC) ; par le code de balayage (rangee des
            chiffres, 02h-0Ah, ou code etendu 78h-80h) ou le caractere }
          N := (Mp1 Shr 24) And 255;
          If (N >= $78) And (N <= $80) Then N := N - $76;
          If ((Lo16(Mp1) And KC_CTRL) = 0) And (((N >= $02) And (N <= $0A)) Or
             ((Lo16(Mp2) >= Ord('1')) And (Lo16(Mp2) <= Ord('9')))) Then
          Begin
            If (N < $02) Or (N > $0A) Then N := Lo16(Mp2) - Ord('1') + 2;
            If N = $0A Then SwitchTo(NTabs - 1)
            Else If N - 2 < NTabs Then SwitchTo(N - 2);
            ClientProc := 1;
            Exit;
          End;
          ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          Exit;
        End;
        DoKey(Lo16(Mp1), Lo16(Mp2) And 255, Hi16(Mp2), (Mp1 Shr 24) And 255);
      End;
      ClientProc := 1;
    End;
    WM_INITMENU :
      Case Lo16(Mp1) Of
        idFile, idEncM, idEolM :
        Begin
          For K := 0 To 2 Do
          Begin
            MenuCheck(idEnc0 + K, Tabs[CurTab].Enc = K);
            MenuCheck(idEol0 + K, Tabs[CurTab].Eol = K);
          End;
        End;
        idEdit :
        Begin
          MenuGray(idUndo, Not UndoOk);
          MenuGray(idCut, Sel < 0);
          MenuGray(idCopy, Sel < 0);
        End;
        idSearch : MenuGray(idFindNext, FindStr = '');
        idView :
        Begin
          MenuCheck(idOptTabs, OptTabs);
          MenuCheck(idOptWin, Not OptTabs);
          MenuCheck(idOptSess, OptSession);
          MenuCheck(idOptStat, OptStatus);
        End;
        idWindow :
        Begin
          MenuGray(idNextTab, NTabs < 2);
          MenuGray(idPrevTab, NTabs < 2);
        End;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_NPOPEN :
    Begin
      { nom remis par un autre lancement de NOTEPAD.EXE }
      { file pleine : le nom n'est pas pris, et l'autre lancement ouvre
        sa propre fenetre au bout de son delai }
      If (ShMem <> 0) And (RdL(ShMem) <> 0) And (NPend < MaxTabs) Then
      Begin
        Pend[NPend] := GetZ(ShMem + 8);
        Inc(NPend);
        WrL(ShMem, 0);
        If (ModalDepth > 0) Or (DlgFr <> 0) Then Dummy := WinStartTimer(Hab, H, 1, 300)
        Else ProcessPending;
      End;
      ClientProc := 1;
    End;
    WM_TIMER :
      If Lo16(Mp1) = 1 Then ProcessPending
      Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : If QueryQuit Then Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Var
  Fl, Sw, Sh, W, H, I, Rc, Other : LongInt;
  Arg, A1 : String;
  NoFwd : Boolean;

BEGIN
  LangInit;
  Len := 0; Cur := 0; Sel := -1; Top := 0; TopLn := 0; Left := 0; NLines := 1; MaxCol := 0;
  FindStr := ''; FindCase := False; MouseDown := False; DlgFr := 0; MenuHw := 0; Client := 0;
  NTabs := 0; CurTab := -1; TabFirst := 0; TabLast := -1; ShowCurTab := True; ArrowsOn := False;
  DragTab := -1; CloseDown := -1; CtxTab := -1; PopH := 0; LastTitle := ''; WinSig := -1;
  NPend := 0; ModalDepth := 0; ShMem := 0;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  LoadOpts;
  { ligne de commande : [/N] fichier }
  Arg := ''; NoFwd := False;
  For I := 1 To ParamCount Do
  Begin
    A1 := ParamStr(I);
    If (Arg = '') And ((A1 = '/N') Or (A1 = '/n') Or (A1 = '-N') Or (A1 = '-n')) Then NoFwd := True
    Else
    Begin
      If Arg <> '' Then Arg := Arg + ' ';
      Arg := Arg + A1;
    End;
  End;
  If (Arg <> '') And (Arg[1] = '"') Then Arg := Copy(Arg, 2, Length(Arg) - 2);
  If (Arg <> '') And (Pos(':', Arg) = 0) And (Arg[1] <> '\') Then Arg := CurDir + Arg;
  { instance unique : le fichier va dans un nouvel onglet du Bloc-notes
    deja ouvert }
  If (Arg <> '') And OptTabs And Not NoFwd Then
    If SendToOther(Arg) Then Halt(0);
  Other := FindOther;
  GetMem(Buf, SizeOf(TBytes));
  GetMem(UndoB, SizeOf(TBytes));
  SetGeom(480, 320 + TabH);
  { memoire partagee de l'instance unique (gardee par le systeme) }
  Rc := DosAllocSharedMem(LongInt(@ShMem), Z(ShName), 4096, $13);
  If Rc = 0 Then WrL(ShMem, 0)
  Else If DosGetNamedSharedMem(LongInt(@ShMem), Z(ShName), 3) <> 0 Then ShMem := 0;
  Dummy := WinRegisterClass(Hab, Z('OS2NOTEPAD'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('NPFILE'), LongInt(@FileProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('NPFIND'), LongInt(@FindProc), 0, 0);
  { fenetre a bordure de taille, barres de defilement de PM }
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST Or
        FCF_VERTSCROLL Or FCF_HORZSCROLL;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('OS2NOTEPAD'), Z2(AppName), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  Dummy := NewTab(False);
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  W := MinL(560, Sw); H := MinL(400, Sh);
  { une seconde fenetre est decalee (en cascade) pour ne pas cacher la
    premiere }
  If Other <> 0 Then I := 24 Else I := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MinL((Sw - W) Div 2 + I, MaxL(0, Sw - W)), MaxL(0, (Sh - H) Div 2 + 20 - I), W, H,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  { onglets de la session precedente (premier Bloc-notes seulement) }
  If OptSession And (Other = 0) And Not NoFwd Then RestoreSession;
  If Arg <> '' Then
  Begin
    If Not OpenPath(Arg) Then Changed;
  End;
  Changed;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PopH <> 0 Then Dummy := WinDestroyWindow(PopH);
  Dummy := WinDestroyWindow(Frame);
END.
