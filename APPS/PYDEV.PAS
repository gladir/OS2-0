{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PYDEV - Python Developer, environnement de developpement Python (interpreteur PYTHON3).
}

Program PYDEV;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\PYDEV.PAS   (produit PYDEV.EXE)

  Python Developer est l'environnement de developpement (EDI) du langage
  Python pour le Presentation Manager d'OS2-Zero (dossier Developer Kit
  du bureau). Il reprend la charpente de Zero Node.js Developer
  (APPS/NODEDEV.PAS), elle-meme tiree de Zero C# Developer
  (APPS/CSDEV.PAS) : fenetres multiples dessinees dans la zone client de
  la fenetre principale (MDI a la facon d'OS/2 : barre de titre aux
  couleurs du systeme, case de fermeture et d'agrandissement, bords et
  coin de redimensionnement, barres de defilement), menus d'OS/2 avec
  mnemoniques, boites de dialogue grises, barre d'outils et ligne d'etat.

  Interpreteur : PYTHON3.EXE (APPS/PYTHON3.PAS, Python 3.8 d'OS2-Zero),
  cherche dans les Options (Outils, Options), sinon dans le PATH, sinon a
  cote de l'EDI, sinon dans C:\. L'EDI ne contient aucun moteur Python :
  tout passe par PYTHON3 et ses options d'origine :
    python3 fichier.py [arguments]     Executer (F5, Ctrl+F5 avec arguments)
    python3 -m py_compile fichier.py   Verifier la syntaxe (Alt+F9)
    python3 -m module [arguments]      Executer un module
    python3 -i                         Console Python (REPL, F11)
    python3 -i fichier.py              Executer dans la console
    python3 -V, python3 --help         Outils, Version ; Aide de python
  et CONDA.EXE (paquets Python, Outils, Commande conda) ; ZeroConda
  (C:\ZCONDA.EXE, gestionnaire de paquets en fenetre) se lance depuis le
  menu Outils.

  Execution sans gel du bureau (exigence premiere) : un programme de PM
  n'est pas preempte. L'EDI ne fait donc jamais d'attente. PYTHON3 est
  lance dans un pseudo-terminal du noyau (KrnSesCtl 25 a 29, le meme
  mecanisme que le serveur SSH et que Zero Node.js Developer) : une
  session texte invisible dont l'ecran est traduit en flot d'octets
  (texte UTF-8, sequences ANSI, CR LF) et dont le clavier recoit les
  octets qu'on lui donne. Deux pseudo-terminaux au plus sont ouverts en
  meme temps : un pour le programme (fenetre Sortie), un pour la Console
  Python. Un fil separe (DosCreateThread, pile de 64 Ko) lit leurs flots
  toutes les 30 ms (KrnSesCtl 26) et les range dans deux anneaux de
  256 Ko ; il envoie aussi les octets de l'entree standard (KrnSesCtl
  27). Le fil ne manipule que des entiers et des tampons d'octets (aucune
  chaine : les temporaires du runtime sont communs au programme). Une
  minuterie de PM (100 ms) vide les anneaux dans les fenetres :
  decodage de l'UTF-8 en page de codes 850, sequences ANSI de base,
  lignes de 250 caracteres au plus. Arreter (Maj+F5, bouton rouge) ferme
  le pseudo-terminal : le noyau termine le programme (une boucle infinie
  s'arrete donc toujours).

  Fenetres Sortie et Console Python : les deux ont le meme moteur
  (anneau de 3000 lignes avec un attribut de couleur par caractere) ; les
  variables de la fenetre en cours (OutMem, OutN, OutRow...) sont
  echangees avec celles de l'autre par SelChan (canal 0 : Sortie, canal
  1 : Console). La ligne d'entree en bas de la fenetre envoie une ligne a
  l'entree standard de PYTHON3 (input(), sys.stdin, REPL). Les lignes
  "File "C:\X\A.PY", line 12" des tracebacks (et les positions
  fichier:ligne des avertissements) sont soulignees en bleu : un clic ou
  un double-clic ouvre le fichier et place le curseur sur la ligne. La
  derniere position d'un fichier de l'utilisateur est marquee dans
  l'editeur a la fin du programme (numero sur fond rouge) ; pour une
  SyntaxError (Verifier la syntaxe), la colonne est tiree de la ligne du
  chapeau "^" et soulignee.

  Debogueur pas a pas (demande 227) : menu Deboguer et fenetres MDI
  Variables, Pile d'appels, Espions et Points d'arret. PYDEV lance
  "PYTHON3 -X pydevdbg=PREFIXE fichier.py" dans le pseudo-terminal comme
  F5 (la sortie et input() passent toujours par la fenetre Sortie) ; le
  crochet de PYTHON3 (voir les routines Dbg* de APPS/PYTHON3.PAS) arrete
  la machine virtuelle sur un evenement de ligne, ecrit l'etat dans
  PREFIXE.OUT puis le drapeau PREFIXE.RDY, et attend PREFIXE.CMD et son
  drapeau PREFIXE.CGO (points d'arret, espions, STEP/NEXT/OUT/CONT/
  CURSOR/FRAME/DUMP). PYDEV scrute les drapeaux a la minuterie (DbgPoll) :
  le bureau ne gele pas pendant un arret. PREFIXE vaut PYDEVDBG dans le
  dossier de PYDEV.EXE (C:\PYDEVDBG s'il n'est pas inscriptible). Les
  points d'arret (BpKeyA : nom du fichier en majuscules, ou #n pour un
  fichier sans nom) suivent les lignes inserees ou supprimees (MsgShift)
  et sont dessines dans une marge de BPW points a gauche des numeros.

  Editeur : lignes de 250 caracteres au plus rangees dans un bloc
  DosAllocMem qui double quand il est plein, index de lignes, annuler et
  retablir sur plusieurs niveaux (journal des modifications de lignes par
  fenetre), presse-papiers de PM, Rechercher/Remplacer, Aller a la ligne,
  commenter/decommenter (#), indentation de bloc, tabulation = 4 espaces
  (reglable), retrait automatique de Python (Entree apres une ligne qui
  finit par ":" : un niveau de plus ; apres return, pass, break,
  continue, raise : un niveau de moins ; Retour arriere dans le retrait
  revient au taquet precedent ; else, elif, except, finally tapes au
  debut d'une ligne s'alignent sur le if / try correspondant),
  parentheses correspondantes, numeros de ligne. Fichiers en UTF-8 (avec
  ou sans BOM) convertis en page 850 a l'ouverture et reconvertis a
  l'enregistrement ; un fichier qui n'est pas de l'UTF-8 valide est lu et
  ecrit tel quel (page 850). Un caractere absent de la page 850 ou une
  ligne de plus de 250 caracteres ouvre le fichier en lecture seule.

  Coloration de Python (LexPy) : mots reserves de Python 3.8 (bleu fonce),
  fonctions et types integres, exceptions, self et cls (cyan fonce),
  chaines '...' et "..." avec leurs prefixes r b u f (rouge fonce),
  sequences \x (rose), chaines triples ''' et """ sur plusieurs lignes,
  f-strings dont les champs entre accolades sont colores comme du code,
  nombres (0x1F, 0o17, 0b101, 1_000, 3.14e-2, 2j : rose), commentaires #
  (vert), decorateurs @nom (brun), nom qui suit def ou class (bleu).
  L'etat au debut de chaque ligne (chaine triple ouverte, prefixe r/f)
  est garde dans le bloc du document et recalcule a partir de la premiere
  ligne modifiee. Trois themes : Standard, Papier, Sans coloration.

  Explorateur : Fichier, Ouvrir un dossier montre l'arbre du dossier
  (sans __pycache__ ni .git ; double clic : ouvrir, ou deplier un
  dossier) ; le dossier devient le repertoire de travail.

  Menus : Fichier, Edition, Rechercher, Affichage, Executer, Outils,
  Fenetre, Aide. Aide : F1 sur un mot de l'editeur montre l'aide courte
  du mot reserve ou de la fonction integree (signature et role) ; sinon
  l'aide de l'EDI. Maj+F1 : rappel du langage Python.

  Reglages : OS2.INI, application PYDEV (PrfWriteProfileString de
  PMMERGE) : chemin de PYTHON3.EXE, options de python, arguments,
  repertoire de travail, tabulation, espaces ou tabulations, theme,
  fichiers et dossiers recents. Lance sans fichier, l'EDI se place dans
  C:\PYTHON (exemples) s'il existe.

  Touches : F1 aide (sur le mot), Maj+F1 langage, Ctrl+N nouveau, Ctrl+O
  ouvrir, Ctrl+S/F2 enregistrer, Ctrl+F4 fermer, F6 fenetre suivante,
  Ctrl+F rechercher, F3 suivant, Ctrl+H remplacer, Ctrl+G aller a la
  ligne, Ctrl+Z/Ctrl+Y annuler/retablir, Ctrl+K/Ctrl+U commenter/
  decommenter, Ctrl+B parenthese, Tab/Maj+Tab indenter, F5 executer,
  Ctrl+F5 (ou Ctrl+R) executer avec des arguments, Maj+F5 arreter,
  Alt+F9 verifier la syntaxe, F11 console Python, Ctrl+Entree envoyer
  la selection (ou la ligne) a la console, Alt+F8/Alt+F7 position
  suivante/precedente de la Sortie, F12 Sortie, Alt+X quitter.

  Parametres : PYDEV [fichier | dossier ...] ; PYDEV /TEST : essais
  internes sans fenetre (coloration, retrait, UTF-8, sequences ANSI,
  positions des tracebacks, lignes de commande), resultats sur la
  sortie standard et sur COM1. }

Uses Dos;

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_MAXIMIZE = $800;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_DELETEALL = $016E; LM_INSERTITEM = $0161; LM_QUERYSELECTION = $0165; LM_SELECTITEM = $0164;
  LN_SELECT = 1; LN_ENTER = 5;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_INSERTITEM = $0180; MM_DELETEITEM = $0181; MM_QUERYITEM = $0182; MM_SETITEMTEXT = $018E;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_YESNOCANCEL = 5; MB_INFORMATION = $30; MB_WARNING = $20; MB_ERROR = $40;
  MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6; MBID_NO = 7; MBID_CANCEL = 2;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20;
  SPTR_ARROW = 1; SPTR_TEXT = 2; SPTR_WAIT = 3; SPTR_SIZENWSE = 5;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4;
  CLR_CYAN = 5; CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10;
  CLR_DARKPINK = 11; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  SYSCLR_INACTIVETITLE = -22; SYSCLR_ACTIVETITLE = -23;
  SYSCLR_ACTIVETITLETEXT = -28; SYSCLR_INACTIVETITLETEXT = -29;

  PRODUCT = 'Python Developer';
  VERSION = '1.0';

  { --- commandes (menus, barre d'outils, touches) --- }
  CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_SAVEAS = 104; CM_SAVEALL = 105;
  CM_CLOSE = 106; CM_EXIT = 107; CM_OPENDIR = 108; CM_SAMPLES = 109;
  CM_TPLMENU = 110; CM_TPL0 = 111;     { 111..119 : modeles de fichiers }
  CM_RECMENU = 120; CM_REC0 = 121;     { 121..128 : fichiers recents ; 129 : (aucun) }
  CM_RECNONE = 129;
  CM_PRECMENU = 130; CM_PREC0 = 131;   { 131..134 : dossiers recents ; 135 : (aucun) }
  CM_PRECNONE = 135; CM_DIRCLOSE = 136;
  CM_GITDL = 404;                      { Fichier, Telecharger un projet (git clone, demande 356) }
  CM_UNDO = 201; CM_REDO = 202; CM_CUT = 203; CM_COPY = 204; CM_PASTE = 205; CM_CLEAR = 206;
  CM_SELALL = 207; CM_COMMENT = 212; CM_UNCOMMENT = 213; CM_INDENT = 214; CM_UNINDENT = 215;
  CM_EOLLF = 220; CM_EOLCRLF = 221; CM_ENCUTF8 = 222; CM_ENCBOM = 223; CM_ENC850 = 224;
  CM_EOLMENU = 225; CM_ENCMENU = 226;
  CM_FIND = 251; CM_FINDNEXT = 252; CM_REPLACE = 253; CM_GOTO = 254; CM_MATCH = 255;
  CM_VTREE = 301; CM_VOUT = 304; CM_VCON = 308;
  CM_VTOOL = 305; CM_VSTATUS = 306; CM_VLINES = 307;
  CM_RUNFILE = 501; CM_RUNARGS = 503; CM_STOP = 505;
  CM_CHECK = 506; CM_RUNMOD = 507; CM_CONSOLE = 508; CM_RUNCON = 509; CM_SENDSEL = 510;
  CM_CONRESTART = 511; CM_RUNCMD = 512;
  CM_ZCONDA = 570; CM_VERSIONS = 571; CM_OPTIONS = 572; CM_CMDWIN = 573; CM_CONDA = 574;
  CM_CASCADE = 601; CM_TILE = 602; CM_NEXT = 603; CM_WINLIST = 604; CM_CLOSEALL = 605;
  CM_WIN0 = 610;                       { 610..625 : fenetres ouvertes (menu Fenetre) }
  CM_HELP = 701; CM_LANG = 702; CM_BUILTINS = 703; CM_KEYS = 704; CM_ABOUT = 705;
  CM_PYHELP = 706; CM_WORDHELP = 707;
  { menus contextuels et boutons des fenetres }
  CM_OUTCLR = 801; CM_OUTCOPY = 802; CM_OUTCOPYALL = 803; CM_OUTGO = 804;
  CM_TREEOPEN = 810; CM_TREEREF = 811; CM_TREERUN = 813;
  { debogueur (demande 227) }
  CM_DBGSTART = 901; CM_DBGINTO = 902; CM_DBGOVER = 903; CM_DBGOUT = 904;
  CM_DBGCURSOR = 905; CM_DBGCONT = 906; CM_DBGBP = 907; CM_DBGBPCOND = 908;
  CM_DBGBPCLR = 909; CM_DBGWATCH = 910; CM_DBGVVARS = 911; CM_DBGVSTACK = 912;
  CM_DBGVWATCH = 913; CM_DBGVBPS = 914; CM_DBGMENU = 915; CM_DBGSTOP = 916;
  CM_VAREXP = 920; CM_VARCOLL = 921; CM_STKGO = 922; CM_WATDEL = 923;
  CM_WATCLR = 924; CM_WATEDIT = 925; CM_BPGO = 926; CM_BPDEL = 927;

  { dialogues }
  DM_SAVEAS = 1; DM_GOTO = 3; DM_ARGS = 4; DM_OPEN = 5; DM_DIR = 6;
  DM_WINLIST = 8; DM_MODULE = 9; DM_CONDA = 10; DM_PYCMD = 11;
  DM_WATCH = 12; DM_BPCOND = 13; DM_WATEDIT = 14;
  ID_DOK = 1; ID_DCANCEL = 2; ID_DEF = 20; ID_DLIST = 21;

  { --- limites et dimensions --- }
  MAXWIN = 20;                         { fenetres (sources, Sortie, console, explorateur, aide,
                                         Variables, Pile d'appels, Espions, Points d'arret) }
  MAXLEN = 250;                        { longueur d'une ligne de source }
  SLOT = 256;                          { octets par ligne dans le bloc d'un document }
  MAXREC = 8;                          { fichiers recents }
  MAXPREC = 4;                         { dossiers recents }
  UNDOSZ = 131072;                     { journal Annuler d'une fenetre }
  REDOSZ = 65536;                      { journal Retablir d'une fenetre }
  CHW = 8; CHH = 16;                   { cellule de la police du systeme }
  BRD = 3;                             { bordure des fenetres d'edition }
  TTLH = 20;                           { barre de titre }
  SBW = 16;                            { barres de defilement }
  STATH = 22;                          { barre d'etat }
  TBH = 28;                            { barre d'outils }
  STRIPH = 24;                         { boutons en haut d'une fenetre d'outils }
  INH = 22;                            { ligne d'entree des fenetres Sortie et Console }
  GUTC = 6;                            { colonnes des numeros de ligne }
  WK_EDIT = 1; WK_OUT = 2; WK_TREE = 3; WK_CON = 4;
  WK_VARS = 5; WK_STACK = 6; WK_WATCH = 7; WK_BPS = 8;   { debogueur (demande 227) }
  BPW = 12;                            { marge des points d'arret (fenetres d'edition) }
  MAXBP = 64; MAXDV = 400; MAXDF = 64; MAXWA = 16; MAXDOPEN = 32;
  DG_NONE = 0; DG_MOVE = 1; DG_SIZE = 2; DG_VTHUMB = 3; DG_HTHUMB = 4; DG_SEL = 5;

  { langages de la coloration }
  LG_TEXT = 0; LG_PY = 1;
  { encodages et fins de ligne }
  EN_UTF8 = 0; EN_BOM = 1; EN_850 = 2;
  EL_LF = 0; EL_CRLF = 1;

  { etats du lexeur au debut d'une ligne : 2 bits bas = chaine triple
    ouverte (ST_TSQ ''' ou ST_TDQ """), bit 2 = chaine brute (r), bit 3 =
    f-string }
  ST_NORMAL = 0; ST_TSQ = 1; ST_TDQ = 2; ST_RAW = 4; ST_FSTR = 8;

  { travaux lances (genre de la derniere execution) }
  RK_NONE = 0; RK_RUN = 1; RK_CHECK = 2; RK_INFO = 3; RK_CONDA = 4;
  RK_GIT = 5;                          { GIT.EXE clone / pull (Telecharger un projet) }

  { sortie : lignes gardees, octets par ligne (texte, puis attributs) }
  OUTMAX = 3000; OUTSLOT = 512; OUTLEN = 250;
  RINGSZ = 262144; INSZ = 4096;

  { mots reserves de Python 3.8 (chaque chaine fait au plus 255 caracteres) }
  KW1 = ' False None True and as assert async await break class continue def del elif else except ' +
        'finally for from global if import in is lambda nonlocal not or pass raise return try while ';
  KW2 = ' with yield ';
  { fonctions et types integres }
  BI1 = ' abs all any ascii bin bool breakpoint bytearray bytes callable chr classmethod compile complex ' +
        'delattr dict dir divmod enumerate eval exec filter float format frozenset getattr globals ';
  BI2 = ' hasattr hash help hex id input int isinstance issubclass iter len list locals map max ' +
        'memoryview min next object oct open ord pow print property range repr reversed round set ';
  BI3 = ' setattr slice sorted staticmethod str sum super tuple type vars zip __import__ self cls ' +
        '__name__ __main__ __file__ __doc__ __init__ __str__ __repr__ __dict__ __class__ NotImplemented ';
  { exceptions integrees }
  EX1 = ' BaseException Exception ArithmeticError AssertionError AttributeError EOFError ' +
        'FileNotFoundError FloatingPointError ImportError IndexError KeyError KeyboardInterrupt ';
  EX2 = ' LookupError MemoryError ModuleNotFoundError NameError NotImplementedError OSError ' +
        'OverflowError RecursionError RuntimeError StopIteration SyntaxError SystemExit TypeError ';
  EX3 = ' UnboundLocalError UnicodeError ValueError ZeroDivisionError IOError PermissionError ' +
        'Warning UserWarning DeprecationWarning IndentationError TabError Ellipsis ';

Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;
  TWin = Record
    Used : Boolean;
    Kind : LongInt;                    { WK_EDIT, WK_OUT, WK_TREE, WK_CON }
    X, Y, W, H : LongInt;              { position dans la zone de travail (haut gauche) }
    Max : Boolean;
    FileName : String;                 { '' : sans nom }
    Untitled : LongInt;                { numero de SANSNOMn.PY }
    Modified : Boolean;
    ReadOnly : Boolean;                { aide, fichier qui ne peut etre reecrit sans perte }
    RoWhy : String[60];                { raison de la lecture seule }
    Lang, Enc, Eol : LongInt;          { LG_*, EN_*, EL_* }
    FinalEol : Boolean;                { le fichier finit par une fin de ligne }
    NLines, Cap : LongInt;             { lignes, capacite du bloc }
    Mem : LongInt;                     { bloc : lignes (SLOT octets), index, pile libre, etats }
    IdxOfs, FreeOfs, StOfs : LongInt;
    FreeCnt : LongInt;
    StValid : LongInt;                 { etats de coloration valides pour les lignes 0..StValid-1 }
    CX, CY : LongInt;                  { curseur : colonne et ligne (0 = premiere) ; listes : CY = choix }
    TopL, LeftC : LongInt;             { defilement }
    SelOn : Boolean;
    SAX, SAY : LongInt;                { ancre de la selection }
    Num : LongInt;                     { numero affiche dans le titre }
    ShownMod : Boolean;                { etat Modifie dessine dans le titre }
    Caption : String[60];              { titre d'une fenetre sans fichier (aide...) }
    ErrLine, ErrCol : LongInt;         { ligne marquee par une erreur (0 : aucune) }
    DbgCur : LongInt;                  { ligne ou le debogueur est arrete (0 : aucune) }
    { annuler / retablir : journaux (voir UndoBegin) }
    UMem, ULen, RMem, RLen : LongInt;
    UCurGrp : LongInt;                 { groupe en cours (action de l'utilisateur) }
    UTypeLine : LongInt;               { frappe en cours sur cette ligne (-1 : aucune) }
    UBroken : Boolean;                 { groupe trop gros : non enregistre }
    SavedGrp : LongInt;                { groupe au sommet du journal a l'enregistrement }
  End;

Const
  MAXTR = 600;

Var
  Hab, Hmq, Frame, Client, MenuHw, CtxMenu, Dummy : LongInt;
  CW, CH : LongInt;                    { zone client }
  Wins : Array[0..MAXWIN - 1] Of TWin;
  ZOrd : Array[0..MAXWIN - 1] Of LongInt;  { ordre d'empilement : ZOrd[NZ-1] = active }
  NZ : LongInt;
  OutWin, TreeWin, ConWin : LongInt;   { fenetres uniques (-1 : fermees) }
  VarWin, StkWin, WatWin, BpWin : LongInt;  { fenetres du debogueur (-1 : fermees) }
  InsMode : Boolean;
  FindText, ReplText : String;
  FindCase, FindWord : Boolean;
  UntitledSeq, WinSeq : LongInt;
  StatusMsg, ShownTitle : String;
  ShowTool, ShowStatus, ShowLines : Boolean;
  { glisser de la souris }
  Drag, DragWin, DragDX, DragDY : LongInt;
  { repertoires }
  ExeDir, WorkDir, StartDir : String;
  { reglages (Outils, Options) }
  PyFixed, PyOpts, RunArgs, RunDirFixed, ModLast, CondaLast, PyCmdLast : String;
  TabSz, Theme : LongInt;
  UseTabs, SaveBeforeRun, ClearOnRun : Boolean;
  { fichiers et dossiers recents }
  Recent : Array[1..MAXREC] Of String;
  PRecent : Array[1..MAXPREC] Of String;
  { dossier ouvert dans l'explorateur (avec \ final ; '' : aucun) }
  ProjDir : String;
  { explorateur }
  TrN : LongInt;
  TrName : Array[0..MAXTR - 1] Of String[60];
  TrPath : Array[0..MAXTR - 1] Of String;
  TrLevel : Array[0..MAXTR - 1] Of Byte;
  TrDir, TrOpen : Array[0..MAXTR - 1] Of Boolean;
  { dialogue courant (non modal) }
  DlgFr, DlgCl, DlgEf, DlgLb, DlgMode : LongInt;
  PendCmd : LongInt;                   { commande a reprendre apres Enregistrer sous }
  CloseCmd : LongInt;                  { fermeture en cours : CM_CLOSE, CM_CLOSEALL ou CM_EXIT }
  DlgPrompt, DlgDir, DlgHint : String;
  { boites A propos, Options, Rechercher }
  AboutFr, OptFr, OptCl, FindFr, FindCl : LongInt;
  FindRepl : Boolean;
  InModal : LongInt;                   { boite de message ouverte }
  EditSeq : LongInt;                   { incremente a chaque modification d'un texte }
  NameZ, NameZ2, TxtBuf, FailBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..8191] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ClipBuf : Array[0..32767] Of Byte;
  TestMode : Boolean;

{ --- PMWIN.DLL, PMGPI.DLL, PMMERGE.DLL, DOSCALLS.DLL --- }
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
Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetPointer(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysPointer(HD, Id, Ld : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinUpdateWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Fl : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function WinInitShield(Hab, Hmq : LongInt) : LongInt; External 'PMVIOP' Name 'WININITSHIELD';
Function WinCreateConsole(Own, PTitle, Fl, PH : LongInt) : LongInt; External 'PMVIOP' Name 'WINCREATECONSOLE';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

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
    While (C <> 0) And (Length(S) < 255) Do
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

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

{ nombre avec separateur des milliers (espace) }
Function NStr(V : LongInt) : String;
Var S, R : String; K, N : LongInt;
Begin
  S := IStr(V);
  R := '';
  N := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) And (S[K] <> '-') Then R := ' ' + R;
    R := S[K] + R;
    Inc(N);
  End;
  NStr := R;
End;

{ duree en millisecondes -> "3,2 s" }
Function SecStr(Ms : LongInt) : String;
Begin
  If Ms < 0 Then Ms := 0;
  SecStr := IStr(Ms Div 1000) + ',' + IStr((Ms Mod 1000) Div 100) + ' s';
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

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function LowStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LowStr := S;
End;

Function Spaces(N : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (N > 0) And (Length(S) < 255) Do
  Begin
    S := S + ' ';
    Dec(N);
  End;
  Spaces := S;
End;

Function TrimR(S : String) : String;
Begin
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  TrimR := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  Trim := TrimR(S);
End;

{ nombre d'espaces au debut de S }
Function IndentOf(S : String) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While (K < Length(S)) And (S[K + 1] = ' ') Do Inc(K);
  IndentOf := K;
End;

Function IsIdCh(C : Char) : Boolean;
Begin
  IsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or
            ((C >= '0') And (C <= '9')) Or (C = '_');
End;

Function IsLetter(C : Char) : Boolean;
Begin
  IsLetter := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or (C = '_');
End;

Function IsDigit(C : Char) : Boolean;
Begin
  IsDigit := (C >= '0') And (C <= '9');
End;

{ position de T dans S a partir de l'indice K (0 : absent) }
Function PosFrom(T, S : String; K : LongInt) : LongInt;
Var P : LongInt;
Begin
  PosFrom := 0;
  If K < 1 Then K := 1;
  If K > Length(S) Then Exit;
  P := Pos(T, Copy(S, K, 255));
  If P > 0 Then PosFrom := P + K - 1;
End;

{ copie memoire avec recouvrement }
Procedure MemMove(Src, Dst, N : LongInt);
Var Ps, Pd : PByte;
Begin
  If N <= 0 Then Exit;
  Ps := Pointer(Src); Pd := Pointer(Dst);
  Move(Ps^, Pd^, N);
End;

Function FileExists(N : String) : Boolean;
Var F : File; R : LongInt;
Begin
  FileExists := False;
  If N = '' Then Exit;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  If R = 0 Then
  Begin
    Close(F);
    FileExists := True;
  End;
End;

Function FileSizeOf(N : String) : LongInt;
Var F : File; R : LongInt;
Begin
  FileSizeOf := -1;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  If R = 0 Then
  Begin
    FileSizeOf := FileSize(F);
    Close(F);
  End;
End;

{ repertoire d'un chemin (avec \ final), nom sans repertoire, extension }
Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') And (S[K] <> '/') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function NameOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') And (S[K] <> '/') Do Dec(K);
  NameOf := Copy(S, K + 1, 255);
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then ExtOf := UpStr(Copy(S, K, 255)) Else ExtOf := '';
End;

Function HasExt(S : String) : Boolean;
Begin
  HasExt := ExtOf(S) <> '';
End;

{ chemin complet (lecteur et repertoire courants) ; la casse est gardee
  (noms longs de HPFS : Mon_Module.py, __pycache__) }
Function FullPath(S : String) : String;
Var K : LongInt;
Begin
  If S = '' Then FullPath := ''
  Else
  Begin
    For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
    FullPath := FExpand(S);
  End;
End;

{ comparaison de chemins sans la casse }
Function SamePath(A, B : String) : Boolean;
Begin
  SamePath := UpStr(A) = UpStr(B);
End;

{ chemin relatif au repertoire D (avec \ final) si le fichier y est }
Function RelTo(S, D : String) : String;
Begin
  If (D <> '') And (Length(S) > Length(D)) And SamePath(Copy(S, 1, Length(D)), D) Then
    RelTo := Copy(S, Length(D) + 1, 255)
  Else RelTo := S;
End;

{ le repertoire D (avec \ final) accepte-t-il un nouveau fichier ? }
Function DirWritable(D : String) : Boolean;
Var F : Text; R : LongInt;
Begin
  Assign(F, D + 'PYDEV.$$$');
  {$I-} Rewrite(F); {$I+}
  R := IOResult;
  DirWritable := R = 0;
  If R = 0 Then
  Begin
    Close(F);
    {$I-} Erase(F); {$I+}
    R := IOResult;
  End;
End;

Function IsDir(P : String) : Boolean;
Var SR : SearchRec;
Begin
  IsDir := False;
  If P = '' Then Exit;
  If (P[Length(P)] = '\') And (Length(P) > 3) Then P := Copy(P, 1, Length(P) - 1);
  If (Length(P) = 3) And (P[2] = ':') Then
  Begin
    IsDir := True;
    Exit;
  End;
  If (Length(P) = 2) And (P[2] = ':') Then
  Begin
    IsDir := True;
    Exit;
  End;
  FindFirst(P, Directory, SR);
  IsDir := (DosError = 0) And ((SR.Attr And Directory) <> 0);
End;

{ caracteres du CP850 pour les accents des messages }
Function Acc(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '^') And (K < Length(S)) Then
    Begin
      Inc(K);
      Case S[K] Of
        'e' : R := R + Chr(130);       { e aigu }
        'E' : R := R + Chr(144);       { E aigu }
        'g' : R := R + Chr(138);       { e grave }
        'a' : R := R + Chr(133);       { a grave }
        'c' : R := R + Chr(135);       { c cedille }
        'o' : R := R + Chr(147);       { o circonflexe }
        'i' : R := R + Chr(140);       { i circonflexe }
        'u' : R := R + Chr(150);       { u circonflexe }
        'x' : R := R + Chr(136);       { e circonflexe }
        't' : R := R + Chr(139);       { i trema }
        'A' : R := R + Chr(131);       { a circonflexe }
        'U' : R := R + Chr(151);       { u grave }
      Else R := R + S[K];
      End;
    End
    Else R := R + S[K];
    Inc(K);
  End;
  Acc := R;
End;

{ journal du mode /TEST : sortie standard et port serie COM1 }
Procedure Log(S : String);
Var I, C : LongInt;
Begin
  WriteLn(S);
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

{ boites de message (InModal : boite modale ouverte) }
Procedure ShowMsg(Text, Cap : String; Fl : LongInt);
Begin
  If TestMode Then
  Begin
    Log('[' + Cap + '] ' + Text);
    Exit;
  End;
  Inc(InModal);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

Function AskYesNo(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  If TestMode Then
  Begin
    AskYesNo := MBID_NO;
    Exit;
  End;
  Inc(InModal);
  AskYesNo := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

{ messages de plus de 255 caracteres (limite des chaines) : texte cumule
  dans LBuf par LAdd, puis affiche par LMsgBox }
Var
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;

Procedure LClr;
Begin
  LLen := 0;
  LBuf[0] := 0;
End;

Procedure LAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If LLen < 4094 Then
    Begin
      LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InModal);
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

{ ==================================================================== }
{ Page de codes 850 <-> Unicode (UTF-8)                                 }
{ ==================================================================== }

Const
  Cp850Uni : Array[0..127] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF,
    $00EE, $00EC, $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9,
    $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA,
    $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557,
    $255D, $00A2, $00A5, $2510, $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3,
    $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4, $00F0, $00D0, $00CA, $00CB,
    $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9,
    $00FD, $00DD, $00AF, $00B4, $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8,
    $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0
  );

{ caractere CP850 d'un point de code (-1 : absent de la page 850) ;
  quelques signes typographiques courants sont rapproches }
Function UniTo850(U : LongInt) : LongInt;
Var K : LongInt;
Begin
  UniTo850 := -1;
  If U < 128 Then
  Begin
    UniTo850 := U;
    Exit;
  End;
  For K := 0 To 127 Do
    If Cp850Uni[K] = U Then
    Begin
      UniTo850 := K + 128;
      Exit;
    End;
End;

{ octets UTF-8 du caractere CP850 C }
Function Cp850ToU8(C : Char) : String;
Var U : LongInt;
Begin
  If Ord(C) < 128 Then
  Begin
    Cp850ToU8 := C;
    Exit;
  End;
  U := Cp850Uni[Ord(C) - 128];
  If U < $800 Then Cp850ToU8 := Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And 63))
  Else Cp850ToU8 := Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And 63)) + Chr($80 Or (U And 63));
End;

{ chaine CP850 -> UTF-8 (coupee a 255 octets) }
Function CpToU8(S : String) : String;
Var R, T : String; K : LongInt;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    T := Cp850ToU8(S[K]);
    If Length(R) + Length(T) > 255 Then Break;
    R := R + T;
  End;
  CpToU8 := R;
End;

{ chaine UTF-8 -> CP850 ; Lost : un caractere n'existe pas dans la page
  850 (remplace par ?) ; une suite d'octets invalide est gardee telle
  quelle }
Function U8ToCp(S : String; Var Lost : Boolean) : String;
Var R : String; K, B, U, N, J, C : LongInt;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    B := Ord(S[K]);
    If B < $80 Then
    Begin
      R := R + S[K];
      Inc(K);
      Continue;
    End;
    N := 0; U := 0;
    If (B And $E0) = $C0 Then Begin N := 1; U := B And $1F; End
    Else If (B And $F0) = $E0 Then Begin N := 2; U := B And $0F; End
    Else If (B And $F8) = $F0 Then Begin N := 3; U := B And $07; End;
    If (N = 0) Or (K + N > Length(S)) Then
    Begin
      R := R + S[K];
      Inc(K);
      Continue;
    End;
    For J := 1 To N Do U := (U Shl 6) Or (Ord(S[K + J]) And $3F);
    C := UniTo850(U);
    If C < 0 Then
    Begin
      Lost := True;
      C := Ord('?');
    End;
    R := R + Chr(C);
    K := K + N + 1;
  End;
  U8ToCp := R;
End;

Function U8(S : String) : String;
Var L : Boolean;
Begin
  L := False;
  U8 := U8ToCp(S, L);
End;
{ ==================================================================== }
{ Documents : lignes dans un bloc DosAllocMem                           }
{ ==================================================================== }
{ Bloc d'un document de capacite C : C lignes de SLOT octets (chaines
  Pascal), puis l'index (C LongInt : ligne -> numero de case), la pile
  des cases libres (C LongInt) et l'etat du lexeur au debut de chaque
  ligne (C octets). Inserer ou supprimer une ligne deplace seulement
  l'index. }

Function BlockSize(C : LongInt) : LongInt;
Begin
  BlockSize := C * SLOT + C * 4 + C * 4 + C;
End;

Function AllocBlock(C : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), C, $13) <> 0 Then P := 0;
  AllocBlock := P;
End;

Procedure SetLayout(W : LongInt);
Begin
  Wins[W].IdxOfs := Wins[W].Cap * SLOT;
  Wins[W].FreeOfs := Wins[W].IdxOfs + Wins[W].Cap * 4;
  Wins[W].StOfs := Wins[W].FreeOfs + Wins[W].Cap * 4;
End;

Function SlotOf(W, I : LongInt) : LongInt;
Begin
  SlotOf := RdL(Wins[W].Mem + Wins[W].IdxOfs + I * 4);
End;

Function LineAddr(W, I : LongInt) : LongInt;
Begin
  LineAddr := Wins[W].Mem + SlotOf(W, I) * SLOT;
End;

Function GetLine(W, I : LongInt) : String;
Var P : PStr;
Begin
  If (W < 0) Or (I < 0) Or (I >= Wins[W].NLines) Then GetLine := ''
  Else
  Begin
    P := Pointer(LineAddr(W, I));
    GetLine := P^;
  End;
End;

Function LineLen(W, I : LongInt) : LongInt;
Begin
  If (I < 0) Or (I >= Wins[W].NLines) Then LineLen := 0
  Else LineLen := RdB(LineAddr(W, I));
End;


{ --- points d'arret du debogueur (demande 227) ---
  Un point d'arret est garde par la cle de son source (chemin complet en
  majuscules ; '#n' pour SANSNOMn), sa ligne (1 = premiere) et une
  condition Python facultative (texte CP850). }
Var
  BpN : LongInt;
  BpKeyA : Array[0..MAXBP - 1] Of String;
  BpLine : Array[0..MAXBP - 1] Of LongInt;
  BpCond : Array[0..MAXBP - 1] Of String[120];

Function BpKey(W : LongInt) : String;
Begin
  If Wins[W].FileName <> '' Then BpKey := UpStr(Wins[W].FileName)
  Else BpKey := '#' + IStr(Wins[W].Untitled);
End;

{ indice du point d'arret de la ligne L (1 = premiere) du source W (-1 : aucun) }
Function BpFind(W, L : LongInt) : LongInt;
Var K : LongInt; Ky : String;
Begin
  BpFind := -1;
  If BpN = 0 Then Exit;
  Ky := BpKey(W);
  For K := 0 To BpN - 1 Do
    If (BpLine[K] = L) And (BpKeyA[K] = Ky) Then
    Begin
      BpFind := K;
      Exit;
    End;
End;

Procedure BpRemove(K : LongInt);
Var J : LongInt;
Begin
  If (K < 0) Or (K >= BpN) Then Exit;
  For J := K To BpN - 2 Do
  Begin
    BpKeyA[J] := BpKeyA[J + 1];
    BpLine[J] := BpLine[J + 1];
    BpCond[J] := BpCond[J + 1];
  End;
  Dec(BpN);
End;

{ poser (Vrai) ou enlever le point d'arret de la ligne L ; Faux si la
  liste est pleine }
Function BpSet(W, L : LongInt; Cond : String) : Boolean;
Var K : LongInt;
Begin
  BpSet := True;
  K := BpFind(W, L);
  If K < 0 Then
  Begin
    If BpN >= MAXBP Then
    Begin
      BpSet := False;
      Exit;
    End;
    K := BpN;
    Inc(BpN);
    BpKeyA[K] := BpKey(W);
    BpLine[K] := L;
  End;
  BpCond[K] := Cond;
End;

{ une ligne inseree (D = 1) ou supprimee (D = -1) apres la ligne I decale
  la ligne marquee par une erreur, la ligne d'arret du debogueur et les
  points d'arret du source }
Procedure MsgShift(W, I, D : LongInt);
Var K, J : LongInt; Ky : String;
Begin
  If Wins[W].ErrLine > I + 1 Then Wins[W].ErrLine := MaxI(1, Wins[W].ErrLine + D);
  { DocIns(W, I) : les lignes I + 1 et suivantes descendent ; DocDel(W, I) :
    la ligne I + 1 disparait (son point d'arret remonte a la ligne I) }
  If Wins[W].DbgCur > I Then Wins[W].DbgCur := MaxI(1, Wins[W].DbgCur + D);
  If BpN = 0 Then Exit;
  Ky := BpKey(W);
  For K := 0 To BpN - 1 Do
    If (BpKeyA[K] = Ky) And (BpLine[K] > I) Then BpLine[K] := MaxI(1, BpLine[K] + D);
  { deux points d'arret sur la meme ligne (lignes jointes) : un seul }
  K := 0;
  While K < BpN Do
  Begin
    J := K + 1;
    While J < BpN Do
      If (BpKeyA[J] = BpKeyA[K]) And (BpLine[J] = BpLine[K]) Then BpRemove(J) Else Inc(J);
    Inc(K);
  End;
End;

{ ==================================================================== }
{ Annuler / Retablir                                                    }
{ ==================================================================== }
{ Chaque fenetre d'edition a deux journaux (blocs DosAllocMem) : Annuler
  (UMem, ULen) et Retablir (RMem, RLen). Les trois operations de base sur
  les lignes y ecrivent leur inverse : SetLine (U_SET : ancien texte),
  DocIns (U_INS : la ligne inseree) et DocDel (U_DEL : texte de la ligne
  supprimee). Un enregistrement : longueur (1 octet), texte, puis un
  en-tete de 18 octets (genre, longueur, ligne, groupe, colonne et ligne
  du curseur) : on peut le lire depuis la fin (Annuler) ou depuis le debut
  (oubli des plus anciens quand le journal est plein). Une action de
  l'utilisateur (frappe sur une ligne, Entree, Coller, Remplacer tout...)
  forme un groupe (UndoBegin) ; Annuler defait tout le dernier groupe et
  ecrit les inverses dans Retablir, et reciproquement. }

Const
  U_SET = 1; U_INS = 2; U_DEL = 3;
  UHDR = 18;

Var
  UTarget : LongInt;                   { 0 : action (Annuler, efface Retablir), 1 : Retablir, 2 : Annuler }
  UndoOff : Boolean;                   { chargement d'un fichier : pas de journal }
  UGrpSeq : LongInt;
  UBegX, UBegY : LongInt;              { curseur au debut du groupe }

Procedure UndoAlloc(W : LongInt);
Begin
  Wins[W].UMem := 0; Wins[W].RMem := 0;
  Wins[W].ULen := 0; Wins[W].RLen := 0;
  If DosAllocMem(LongInt(@Wins[W].UMem), UNDOSZ, $13) <> 0 Then Wins[W].UMem := 0;
  If DosAllocMem(LongInt(@Wins[W].RMem), REDOSZ, $13) <> 0 Then Wins[W].RMem := 0;
  Wins[W].UCurGrp := 0; Wins[W].UTypeLine := -1; Wins[W].UBroken := False; Wins[W].SavedGrp := 0;
End;

Procedure UndoFree(W : LongInt);
Begin
  If Wins[W].UMem <> 0 Then Dummy := DosFreeMem(Wins[W].UMem);
  If Wins[W].RMem <> 0 Then Dummy := DosFreeMem(Wins[W].RMem);
  Wins[W].UMem := 0; Wins[W].RMem := 0; Wins[W].ULen := 0; Wins[W].RLen := 0;
End;

{ groupe de l'enregistrement au sommet d'un journal (0 : vide) }
Function TopGrp(M, L : LongInt) : LongInt;
Begin
  If (M = 0) Or (L < UHDR + 1) Then TopGrp := 0
  Else TopGrp := RdL(M + L - UHDR + 6);
End;

{ debut d'une action : nouveau groupe, sauf frappe continue sur la meme
  ligne (Typing) }
Procedure UndoBegin(W : LongInt; Typing : Boolean);
Begin
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If Typing And (Wins[W].UTypeLine = Wins[W].CY) And (Wins[W].UCurGrp <> 0) And
     (TopGrp(Wins[W].UMem, Wins[W].ULen) = Wins[W].UCurGrp) Then Exit;
  Inc(UGrpSeq);
  Wins[W].UCurGrp := UGrpSeq;
  Wins[W].UBroken := False;
  UBegX := Wins[W].CX; UBegY := Wins[W].CY;
  If Typing Then Wins[W].UTypeLine := Wins[W].CY Else Wins[W].UTypeLine := -1;
End;

{ oublier les groupes les plus anciens jusqu'a liberer Need octets ; faux
  si le groupe en cours lui-meme ne tient pas }
Function UndoTrim(W, Need : LongInt) : Boolean;
Var M, P, G, L : LongInt;
Begin
  UndoTrim := False;
  M := Wins[W].UMem;
  While UNDOSZ - Wins[W].ULen < Need Do
  Begin
    If Wins[W].ULen = 0 Then Exit;
    { groupe du premier enregistrement }
    L := RdB(M);
    G := RdL(M + 1 + L + 6);
    If G = Wins[W].UCurGrp Then Exit;
    P := 0;
    While P < Wins[W].ULen Do
    Begin
      L := RdB(M + P);
      If RdL(M + P + 1 + L + 6) <> G Then Break;
      P := P + L + 1 + UHDR;
    End;
    MemMove(M + P, M, Wins[W].ULen - P);
    Wins[W].ULen := Wins[W].ULen - P;
  End;
  UndoTrim := True;
End;

Procedure URec(W, Kind, Line : LongInt; Const S : String);
Var M, L, N, Sz, P, K : LongInt;
Begin
  If UndoOff Or (Wins[W].Kind <> WK_EDIT) Or Wins[W].ReadOnly Then Exit;
  If UTarget = 1 Then Begin M := Wins[W].RMem; L := Wins[W].RLen; Sz := REDOSZ; End
  Else
  Begin
    M := Wins[W].UMem; L := Wins[W].ULen; Sz := UNDOSZ;
    { une nouvelle modification rend Retablir caduc }
    If UTarget = 0 Then Wins[W].RLen := 0;
  End;
  If M = 0 Then Exit;
  If (UTarget = 0) And Wins[W].UBroken Then Exit;
  N := Length(S);
  If L + N + 1 + UHDR > Sz Then
  Begin
    If UTarget = 1 Then
    Begin
      { Retablir plein : on le vide (rare) }
      Wins[W].RLen := 0;
      L := 0;
    End
    Else If Not UndoTrim(W, N + 1 + UHDR) Then
    Begin
      { action plus grosse que le journal : on ne peut plus l'annuler }
      Wins[W].ULen := 0;
      Wins[W].UBroken := True;
      Exit;
    End
    Else L := Wins[W].ULen;
  End;
  P := M + L;
  WrB(P, N);
  For K := 1 To N Do WrB(P + K, Ord(S[K]));
  P := P + N + 1;
  WrB(P, Kind); WrB(P + 1, N);
  WrL(P + 2, Line); WrL(P + 6, Wins[W].UCurGrp);
  WrL(P + 10, UBegX); WrL(P + 14, UBegY);
  If UTarget = 1 Then Wins[W].RLen := L + N + 1 + UHDR Else Wins[W].ULen := L + N + 1 + UHDR;
End;

Procedure Touch(W, I : LongInt);
Begin
  If I < Wins[W].StValid Then Wins[W].StValid := MaxI(0, I);
  Wins[W].Modified := True;
  Inc(EditSeq);
End;

{ ecrire la ligne I sans journal (DocIns, chargement) }
Procedure PutLine(W, I : LongInt; S : String);
Var P : PStr;
Begin
  If Length(S) > MAXLEN Then S := Copy(S, 1, MAXLEN);
  P := Pointer(LineAddr(W, I));
  P^ := S;
End;

Procedure SetLine(W, I : LongInt; S : String);
Var P : PStr;
Begin
  If (I < 0) Or (I >= Wins[W].NLines) Then Exit;
  If Length(S) > MAXLEN Then S := Copy(S, 1, MAXLEN);
  P := Pointer(LineAddr(W, I));
  If P^ = S Then Exit;
  URec(W, U_SET, I, P^);
  P^ := S;
  Touch(W, I + 1);
End;

{ nouveau document vide de capacite C (aucune ligne) }
Function DocInit(W, C : LongInt) : Boolean;
Var K : LongInt;
Begin
  DocInit := False;
  If C < 256 Then C := 256;
  Wins[W].Mem := AllocBlock(BlockSize(C));
  If Wins[W].Mem = 0 Then Exit;
  Wins[W].Cap := C;
  SetLayout(W);
  { cases libres : C-1 ... 0 (la case 0 sort en premier) }
  For K := 0 To C - 1 Do WrL(Wins[W].Mem + Wins[W].FreeOfs + K * 4, C - 1 - K);
  Wins[W].FreeCnt := C;
  Wins[W].NLines := 0;
  Wins[W].StValid := 0;
  UndoAlloc(W);
  DocInit := True;
End;

Procedure DocFree(W : LongInt);
Begin
  If Wins[W].Mem <> 0 Then Dummy := DosFreeMem(Wins[W].Mem);
  Wins[W].Mem := 0;
  Wins[W].Cap := 0;
  Wins[W].NLines := 0;
  UndoFree(W);
End;

{ doubler la capacite }
Function DocGrow(W : LongInt) : Boolean;
Var NC, NM, K, OldCap, OldMem, OldIdx, OldSt : LongInt;
Begin
  DocGrow := False;
  OldCap := Wins[W].Cap;
  NC := OldCap * 2;
  NM := AllocBlock(BlockSize(NC));
  If NM = 0 Then Exit;
  OldMem := Wins[W].Mem;
  OldIdx := OldMem + Wins[W].IdxOfs;
  OldSt := OldMem + Wins[W].StOfs;
  MemMove(OldMem, NM, OldCap * SLOT);
  Wins[W].Mem := NM;
  Wins[W].Cap := NC;
  SetLayout(W);
  MemMove(OldIdx, NM + Wins[W].IdxOfs, OldCap * 4);
  MemMove(OldSt, NM + Wins[W].StOfs, OldCap);
  { nouvelles cases libres OldCap..NC-1, au-dessous des anciennes libres }
  MemMove(OldMem + OldCap * SLOT + OldCap * 4, NM + Wins[W].FreeOfs + (NC - OldCap) * 4, Wins[W].FreeCnt * 4);
  For K := 0 To NC - OldCap - 1 Do WrL(NM + Wins[W].FreeOfs + K * 4, NC - 1 - K);
  Wins[W].FreeCnt := Wins[W].FreeCnt + NC - OldCap;
  Dummy := DosFreeMem(OldMem);
  DocGrow := True;
End;

{ inserer la ligne S avant la ligne I (I = NLines : a la fin) }
Function DocIns(W, I : LongInt; S : String) : Boolean;
Var Sl, A : LongInt;
Begin
  DocIns := False;
  If Wins[W].FreeCnt = 0 Then
    If Not DocGrow(W) Then
    Begin
      ShowMsg(Acc('M^emoire insuffisante : le fichier est trop grand.'), PRODUCT, MB_OK Or MB_ERROR);
      Exit;
    End;
  Dec(Wins[W].FreeCnt);
  Sl := RdL(Wins[W].Mem + Wins[W].FreeOfs + Wins[W].FreeCnt * 4);
  A := Wins[W].Mem + Wins[W].IdxOfs;
  MemMove(A + I * 4, A + (I + 1) * 4, (Wins[W].NLines - I) * 4);
  WrL(A + I * 4, Sl);
  Inc(Wins[W].NLines);
  WrB(Wins[W].Mem + Sl * SLOT, 0);
  PutLine(W, I, S);
  URec(W, U_INS, I, '');
  Touch(W, I);
  If Not UndoOff Then MsgShift(W, I, 1);
  DocIns := True;
End;

Procedure DocDel(W, I : LongInt);
Var A : LongInt;
Begin
  If (I < 0) Or (I >= Wins[W].NLines) Then Exit;
  URec(W, U_DEL, I, GetLine(W, I));
  A := Wins[W].Mem + Wins[W].IdxOfs;
  WrL(Wins[W].Mem + Wins[W].FreeOfs + Wins[W].FreeCnt * 4, SlotOf(W, I));
  Inc(Wins[W].FreeCnt);
  MemMove(A + (I + 1) * 4, A + I * 4, (Wins[W].NLines - I - 1) * 4);
  Dec(Wins[W].NLines);
  Touch(W, I);
  MsgShift(W, I, -1);
End;

Function UndoAvail(W : LongInt) : Boolean;
Begin
  UndoAvail := (W >= 0) And (Wins[W].Kind = WK_EDIT) And (Wins[W].ULen > 0);
End;

Function RedoAvail(W : LongInt) : Boolean;
Begin
  RedoAvail := (W >= 0) And (Wins[W].Kind = WK_EDIT) And (Wins[W].RLen > 0);
End;

{ defaire le dernier groupe du journal Annuler (Redo faux) ou Retablir
  (Redo vrai) ; rend faux si le journal est vide }
Function UndoStep(W : LongInt; Redo : Boolean) : Boolean;
Var M, G, H, N, Kind, Line, K, X, Y : LongInt; S : String;
Begin
  UndoStep := False;
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If Redo Then Begin M := Wins[W].RMem; N := Wins[W].RLen; End
  Else Begin M := Wins[W].UMem; N := Wins[W].ULen; End;
  If (M = 0) Or (N <= 0) Then Exit;
  G := TopGrp(M, N);
  Inc(UGrpSeq);
  Wins[W].UCurGrp := UGrpSeq;
  Wins[W].UBroken := False;
  UBegX := Wins[W].CX; UBegY := Wins[W].CY;
  If Redo Then UTarget := 2 Else UTarget := 1;
  X := Wins[W].CX; Y := Wins[W].CY;
  While (N > 0) And (TopGrp(M, N) = G) Do
  Begin
    H := M + N - UHDR;
    Kind := RdB(H);
    K := RdB(H + 1);
    Line := RdL(H + 2);
    X := RdL(H + 10); Y := RdL(H + 14);
    S := '';
    For N := 1 To K Do S := S + Chr(RdB(H - K + N - 1));
    N := H - K - 1 - M;
    If Redo Then Wins[W].RLen := N Else Wins[W].ULen := N;
    Case Kind Of
      U_SET : SetLine(W, Line, S);
      U_INS : DocDel(W, Line);
      U_DEL : If DocIns(W, Line, S) Then ;
    End;
    If Redo Then N := Wins[W].RLen Else N := Wins[W].ULen;
  End;
  UTarget := 0;
  Wins[W].UTypeLine := -1;
  Wins[W].SelOn := False;
  If Wins[W].NLines = 0 Then
  Begin
    UndoOff := True;
    If DocIns(W, 0, '') Then ;
    UndoOff := False;
  End;
  Wins[W].CX := X; Wins[W].CY := Y;
  { le texte est-il revenu a l'etat enregistre ? }
  Wins[W].Modified := TopGrp(Wins[W].UMem, Wins[W].ULen) <> Wins[W].SavedGrp;
  UndoStep := True;
End;

{ a l'enregistrement : l'etat courant devient l'etat "non modifie" }
Procedure UndoMarkSaved(W : LongInt);
Begin
  Wins[W].SavedGrp := TopGrp(Wins[W].UMem, Wins[W].ULen);
  Wins[W].UTypeLine := -1;
  Wins[W].UCurGrp := 0;
End;


{ ==================================================================== }
{ Coloration syntaxique : Python                                        }
{ ==================================================================== }
{ LexLine analyse la ligne S commencee dans l'etat St et rend l'etat a la
  fin de la ligne ; avec Paint, la classe de chaque caractere (TK_*) est
  mise dans Col. Le meme code sert au calcul des etats de debut de ligne
  (StateAt) et au dessin : ils ne peuvent pas diverger. Les classes sont
  traduites en couleurs au dessin, selon le theme (ThemeCol) : la mise en
  correspondance des parentheses (seulement hors chaines et commentaires)
  ne depend donc pas du theme.

  Etat (un octet) : ST_NORMAL, ou une chaine triple ouverte (ST_TSQ pour
  ''', ST_TDQ pour """) avec ST_RAW (prefixe r : pas de sequences \x) et
  ST_FSTR (prefixe f : champs entre accolades). Une chaine simple non fermee
  s'arrete a la fin de la ligne (comme le lexeur de Python, qui signale
  alors l'erreur). Les champs d'une f-string sont analyses comme du code
  (LexCodeTo en mode champ : jusqu'a l'accolade fermante de meme niveau,
  ou jusqu'au ":" ou "!" d'une specification de format). }

Const
  TK_TEXT = 0; TK_KW = 1; TK_GLOB = 2; TK_STR = 3; TK_ESC = 4; TK_NUM = 5; TK_CMT = 6; TK_DECO = 7;
  TK_DEF = 8; TK_HOLE = 9; TK_EXC = 10;
  NTK = 11;
  NTHEME = 3;
  { couleurs des classes : Standard (fond blanc), Papier (fond gris clair),
    Sans coloration }
  ThemeCol : Array[0..NTHEME * NTK - 1] Of LongInt = (
    CLR_BLACK, CLR_DARKBLUE, CLR_DARKCYAN, CLR_DARKRED, CLR_DARKPINK, CLR_DARKPINK, CLR_DARKGREEN,
    CLR_BROWN, CLR_BLUE, CLR_BLUE, CLR_RED,
    CLR_BLACK, CLR_BLUE, CLR_DARKCYAN, CLR_RED, CLR_DARKPINK, CLR_DARKPINK, CLR_DARKGREEN,
    CLR_BROWN, CLR_DARKBLUE, CLR_BLUE, CLR_DARKRED,
    CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK,
    CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK);
  ThemeBg : Array[0..NTHEME - 1] Of LongInt = (CLR_WHITE, CLR_PALEGRAY, CLR_WHITE);

Var
  Col : Array[0..257] Of Byte;         { classes des caracteres de la ligne analysee }
  LexPaint : Boolean;
  LexLang : LongInt;                   { langage de la ligne analysee }

Procedure SetC(A, B, C : LongInt);
Var K : LongInt;
Begin
  If Not LexPaint Then Exit;
  If A < 1 Then A := 1;
  If B > 256 Then B := 256;
  For K := A To B Do Col[K] := C;
End;

Function InList(Const Wd, L : String) : Boolean;
Begin
  InList := Pos(' ' + Wd + ' ', L) > 0;
End;

Function WordClass(Const Wd : String) : LongInt;
Begin
  If InList(Wd, KW1) Or InList(Wd, KW2) Then WordClass := TK_KW
  Else If InList(Wd, BI1) Or InList(Wd, BI2) Or InList(Wd, BI3) Then WordClass := TK_GLOB
  Else If InList(Wd, EX1) Or InList(Wd, EX2) Or InList(Wd, EX3) Then WordClass := TK_EXC
  Else WordClass := TK_TEXT;
End;

{ nombre en K : 0x1F, 0o17, 0b1010, 1_000, 3.14e-2, .5, 2j ; rend l'indice qui suit }
Function LexNumber(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  If (S[J] = '0') And (J < N) And (Pos(S[J + 1], 'xXoObB') > 0) Then
  Begin
    J := J + 2;
    While (J <= N) And IsIdCh(S[J]) Do Inc(J);
  End
  Else
  Begin
    While (J <= N) And (IsDigit(S[J]) Or (S[J] = '_')) Do Inc(J);
    If (J <= N) And (S[J] = '.') Then
    Begin
      Inc(J);
      While (J <= N) And (IsDigit(S[J]) Or (S[J] = '_')) Do Inc(J);
    End;
    If (J < N) And ((S[J] = 'e') Or (S[J] = 'E')) And (IsDigit(S[J + 1]) Or (S[J + 1] = '+') Or (S[J + 1] = '-')) Then
    Begin
      J := J + 2;
      While (J <= N) And IsDigit(S[J]) Do Inc(J);
    End;
    If (J <= N) And ((S[J] = 'j') Or (S[J] = 'J')) Then Inc(J);
  End;
  SetC(K, J - 1, TK_NUM);
  LexNumber := J;
End;

{ prefixe de chaine en K (r, b, u, f, rb, br, fr, rf...) suivi d'une
  apostrophe ou d'un guillemet : longueur du prefixe, -1 sinon }
Function StrPrefix(Const S : String; K : LongInt; Var Raw, Fs : Boolean) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  Raw := False; Fs := False;
  While (J <= N) And (J - K < 2) And (Pos(S[J], 'rRbBuUfF') > 0) Do
  Begin
    If (S[J] = 'r') Or (S[J] = 'R') Then Raw := True;
    If (S[J] = 'f') Or (S[J] = 'F') Then Fs := True;
    Inc(J);
  End;
  If (J <= N) And ((S[J] = '''') Or (S[J] = '"')) Then StrPrefix := J - K Else StrPrefix := -1;
End;

Function LexStrBody(Const S : String; J : LongInt; Q : Char; Triple, Raw, Fs : Boolean;
                    Var Closed : Boolean) : LongInt; Forward;

{ code de S a partir de K ; InHole : champ d'une f-string (arret sur
  l'accolade fermante de meme niveau, ou sur ":" / "!" d'une
  specification de format : Stop recoit leur indice, 0 sinon) ; rend
  l'etat a la fin de la ligne }
Function LexCodeTo(Const S : String; K : LongInt; InHole : Boolean; Var Stop : LongInt) : LongInt;
Var N, J, P, Depth, C : LongInt; Ch, Q : Char; Wd, Prev : String; Raw, Fs, Triple, Closed, First : Boolean;
Begin
  LexCodeTo := ST_NORMAL;
  Stop := 0;
  N := Length(S);
  Depth := 0;
  Prev := '';
  { premier caractere non blanc de la ligne (decorateur) }
  First := Not InHole;
  While K <= N Do
  Begin
    Ch := S[K];
    If Ch = ' ' Then
    Begin
      Inc(K);
      Continue;
    End;
    If (Ch = '#') And Not InHole Then
    Begin
      SetC(K, N, TK_CMT);
      Exit;
    End;
    If (Ch = '@') And First And (K < N) And IsLetter(S[K + 1]) Then
    Begin
      J := K + 1;
      While (J <= N) And (IsIdCh(S[J]) Or (S[J] = '.')) Do Inc(J);
      SetC(K, J - 1, TK_DECO);
      K := J;
      First := False;
      Continue;
    End;
    First := False;
    { chaine, avec ou sans prefixe }
    P := -1;
    Raw := False; Fs := False;
    If (Ch = '''') Or (Ch = '"') Then P := 0
    Else If IsLetter(Ch) And ((K = 1) Or Not IsIdCh(S[K - 1])) Then P := StrPrefix(S, K, Raw, Fs);
    If P >= 0 Then
    Begin
      J := K + P;
      Q := S[J];
      Triple := (J + 2 <= N) And (S[J + 1] = Q) And (S[J + 2] = Q);
      If Triple Then
      Begin
        SetC(K, J + 2, TK_STR);
        J := J + 3;
      End
      Else
      Begin
        SetC(K, J, TK_STR);
        J := J + 1;
      End;
      K := LexStrBody(S, J, Q, Triple, Raw, Fs, Closed);
      If Triple And Not Closed And Not InHole Then
      Begin
        If Q = '''' Then C := ST_TSQ Else C := ST_TDQ;
        If Raw Then C := C Or ST_RAW;
        If Fs Then C := C Or ST_FSTR;
        LexCodeTo := C;
        Exit;
      End;
      Prev := '';
      Continue;
    End;
    { mot : mot reserve, fonction integree, nom apres def / class }
    If IsLetter(Ch) Then
    Begin
      J := K;
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      Wd := Copy(S, K, J - K);
      If (Prev = 'def') Or (Prev = 'class') Then SetC(K, J - 1, TK_DEF)
      Else SetC(K, J - 1, WordClass(Wd));
      Prev := Wd;
      K := J;
      Continue;
    End;
    If IsDigit(Ch) Or ((Ch = '.') And (K < N) And IsDigit(S[K + 1])) Then
    Begin
      K := LexNumber(S, K);
      Prev := '';
      Continue;
    End;
    Prev := '';
    If InHole Then
    Begin
      If (Ch = '(') Or (Ch = '[') Or (Ch = '{') Then Inc(Depth)
      Else If (Ch = ')') Or (Ch = ']') Then Dec(Depth)
      Else If Ch = '}' Then
      Begin
        If Depth <= 0 Then
        Begin
          Stop := K;
          Exit;
        End;
        Dec(Depth);
      End
      Else If (Depth <= 0) And ((Ch = ':') Or ((Ch = '!') And ((K = N) Or (S[K + 1] <> '=')))) Then
      Begin
        Stop := K;
        Exit;
      End;
    End;
    Inc(K);
  End;
End;

{ champ entre accolades d'une f-string en J ; rend l'indice qui suit }
Function LexHole(Const S : String; J : LongInt) : LongInt;
Var N, St, P : LongInt;
Begin
  N := Length(S);
  SetC(J, J, TK_HOLE);
  St := LexCodeTo(S, J + 1, True, P);
  If P = 0 Then
  Begin
    LexHole := N + 1;
    Exit;
  End;
  If S[P] <> '}' Then
  Begin
    { specification de format (:>8.2f, !r) jusqu'a l'accolade }
    J := P;
    While (J <= N) And (S[J] <> '}') Do Inc(J);
    SetC(P, J - 1, TK_STR);
    P := J;
    If P > N Then
    Begin
      LexHole := N + 1;
      Exit;
    End;
  End;
  SetC(P, P, TK_HOLE);
  LexHole := P + 1;
End;

{ corps d'une chaine a partir de J (apres l'ouverture) ; rend l'indice
  qui suit la fermeture (Closed vrai) ou N + 1 (Closed faux) }
Function LexStrBody(Const S : String; J : LongInt; Q : Char; Triple, Raw, Fs : Boolean;
                    Var Closed : Boolean) : LongInt;
Var N : LongInt;
Begin
  N := Length(S);
  Closed := False;
  While J <= N Do
  Begin
    If S[J] = '\' Then
    Begin
      If Raw Then SetC(J, J + 1, TK_STR) Else SetC(J, J + 1, TK_ESC);
      J := J + 2;
      Continue;
    End;
    If Fs And (S[J] = '{') Then
    Begin
      If (J < N) And (S[J + 1] = '{') Then
      Begin
        SetC(J, J + 1, TK_STR);
        J := J + 2;
      End
      Else J := LexHole(S, J);
      Continue;
    End;
    If S[J] = Q Then
    Begin
      If Not Triple Then
      Begin
        SetC(J, J, TK_STR);
        Closed := True;
        LexStrBody := J + 1;
        Exit;
      End;
      If (J + 2 <= N) And (S[J + 1] = Q) And (S[J + 2] = Q) Then
      Begin
        SetC(J, J + 2, TK_STR);
        Closed := True;
        LexStrBody := J + 3;
        Exit;
      End;
    End;
    SetC(J, J, TK_STR);
    Inc(J);
  End;
  LexStrBody := N + 1;
End;

Function LexPy(Const S : String; St : LongInt) : LongInt;
Var K, P : LongInt; Q : Char; Closed : Boolean;
Begin
  K := 1;
  If (St And 3) <> 0 Then
  Begin
    { suite d'une chaine triple }
    If (St And 3) = ST_TSQ Then Q := '''' Else Q := '"';
    K := LexStrBody(S, 1, Q, True, (St And ST_RAW) <> 0, (St And ST_FSTR) <> 0, Closed);
    If Not Closed Then
    Begin
      LexPy := St;
      Exit;
    End;
  End;
  LexPy := LexCodeTo(S, K, False, P);
End;

Function LexLine(Const S : String; St : LongInt; Paint : Boolean) : LongInt;
Var K : LongInt;
Begin
  LexPaint := Paint;
  If Paint Then For K := 1 To Length(S) Do Col[K] := TK_TEXT;
  If LexLang = LG_PY Then LexLine := LexPy(S, St)
  Else LexLine := ST_NORMAL;
End;

{ langage d'apres l'extension }
Function LangOf(N : String) : LongInt;
Var E : String;
Begin
  E := ExtOf(N);
  If (E = '.PY') Or (E = '.PYW') Or (E = '.PYI') Then LangOf := LG_PY
  Else LangOf := LG_TEXT;
End;

Function LangName(L : LongInt) : String;
Begin
  If L = LG_PY Then LangName := 'Python' Else LangName := 'Texte';
End;

{ etat du lexeur au debut de la ligne I de la fenetre W (cache dans le
  bloc du document, valide jusqu'a StValid) }
Function StateAt(W, I : LongInt) : LongInt;
Var K, St : LongInt;
Begin
  LexLang := Wins[W].Lang;
  If I <= 0 Then
  Begin
    StateAt := ST_NORMAL;
    Exit;
  End;
  If I > Wins[W].NLines Then I := Wins[W].NLines;
  If Wins[W].StValid < 1 Then
  Begin
    WrB(Wins[W].Mem + Wins[W].StOfs, ST_NORMAL);
    Wins[W].StValid := 1;
  End;
  K := Wins[W].StValid - 1;
  St := RdB(Wins[W].Mem + Wins[W].StOfs + K);
  While K < I Do
  Begin
    St := LexLine(GetLine(W, K), St, False);
    Inc(K);
    If K < Wins[W].Cap Then WrB(Wins[W].Mem + Wins[W].StOfs + K, St);
    Wins[W].StValid := K + 1;
  End;
  StateAt := RdB(Wins[W].Mem + Wins[W].StOfs + I);
End;

{ classes de la ligne I de W dans Col }
Procedure ColorLine(W, I : LongInt);
Var St : LongInt;
Begin
  St := StateAt(W, I);
  LexLang := Wins[W].Lang;
  Dummy := LexLine(GetLine(W, I), St, True);
End;

Function WorkTop : LongInt;
Begin
  If ShowTool Then WorkTop := TBH Else WorkTop := 0;
End;

Function WorkH : LongInt;
Begin
  If ShowStatus Then WorkH := MaxI(WorkTop, CH - STATH) Else WorkH := CH;
End;

Function AreaH : LongInt;
Begin
  AreaH := WorkH - WorkTop;
End;

{ rectangle plein (X1, Y1) - (X2, Y2) exclus }
Procedure FillR(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure DrawLn(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := CH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := CH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ relief : clair en haut a gauche, sombre en bas a droite (Up) ou l'inverse }
Procedure Bevel(Hps, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var A, B : LongInt;
Begin
  If Up Then Begin A := CLR_WHITE; B := CLR_DARKGRAY; End
  Else Begin A := CLR_DARKGRAY; B := CLR_WHITE; End;
  DrawLn(Hps, X1, Y1, X2 - 1, Y1, A);
  DrawLn(Hps, X1, Y1, X1, Y2 - 1, A);
  DrawLn(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, B);
  DrawLn(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, B);
End;

{ texte : cellule haut gauche (X, Y), coupe a XMax }
Procedure TextAt(Hps, X, Y, XMax : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (S = '') Or (X >= XMax) Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - CHH; Rc[2] := MinI(XMax, X + Length(S) * CHW); Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ texte centre dans (X1, Y1) - (X2, Y2) }
Procedure TextCenter(Hps, X1, Y1, X2, Y2 : LongInt; S : String; Fg, Bg : LongInt);
Var X, Y : LongInt;
Begin
  If Length(S) * CHW > X2 - X1 Then S := Copy(S, 1, MaxI(0, (X2 - X1) Div CHW));
  X := X1 + ((X2 - X1) - Length(S) * CHW) Div 2;
  Y := Y1 + ((Y2 - Y1) - CHH) Div 2;
  TextAt(Hps, X, Y, X2, S, Fg, Bg);
End;

{ petits triangles des boutons de defilement : Dir 0 haut, 1 bas, 2 gauche, 3 droite }
Procedure Arrow(Hps, X1, Y1, X2, Y2, Dir : LongInt);
Var Cx, Cy, K : LongInt;
Begin
  Cx := (X1 + X2) Div 2; Cy := (Y1 + Y2) Div 2;
  For K := 0 To 3 Do
    Case Dir Of
      0 : DrawLn(Hps, Cx - K, Cy - 2 + K, Cx + K, Cy - 2 + K, CLR_BLACK);
      1 : DrawLn(Hps, Cx - K, Cy + 1 - K, Cx + K, Cy + 1 - K, CLR_BLACK);
      2 : DrawLn(Hps, Cx - 2 + K, Cy - K, Cx - 2 + K, Cy + K, CLR_BLACK);
      3 : DrawLn(Hps, Cx + 1 - K, Cy - K, Cx + 1 - K, Cy + K, CLR_BLACK);
    End;
End;


{ ==================================================================== }
{ Sortie : lignes en anneau (texte et attributs de couleur)             }
{ ==================================================================== }
{ Une ligne occupe OUTSLOT octets dans OutMem : chaine Pascal (250
  caracteres au plus), puis un attribut par caractere a l'octet 256 :
  5 bits bas = couleur du texte (0 defaut, 1-8 ANSI 30-37, 9-16 ANSI
  90-97), 3 bits hauts = fond (0 defaut, 1-7 ANSI 41-47). Les lignes
  logiques 0..OutN-1 commencent a la case OutFirst de l'anneau. }

Const
  OA_GRAY = 9;                         { gris (ANSI 90) : lignes de l'EDI }
  OA_BLUE = 5;                         { bleu (ANSI 34) : commande lancee }
  OA_RED = 2;                          { rouge (ANSI 31) }
  OA_GREEN = 3;                        { vert (ANSI 32) }

Var
  OutMem, OutFirst, OutN : LongInt;
  OutRow, OutCol, OutAttr : LongInt;   { curseur d'ecriture de l'enfant }
  OutSelA, OutSelB : LongInt;          { lignes selectionnees (-1 : aucune) }
  OutFollow : Boolean;                 { la vue suit la fin de la sortie }
  InTxt : String;                     { ligne d'entree (stdin de l'enfant) }

Function OutAddr(I : LongInt) : LongInt;
Begin
  OutAddr := OutMem + ((OutFirst + I) Mod OUTMAX) * OUTSLOT;
End;

Function OutText(I : LongInt) : String;
Var P : PStr;
Begin
  If (OutMem = 0) Or (I < 0) Or (I >= OutN) Then OutText := ''
  Else
  Begin
    P := Pointer(OutAddr(I));
    OutText := P^;
  End;
End;

Function OutAttrAt(I, C : LongInt) : LongInt;
Begin
  OutAttrAt := RdB(OutAddr(I) + 256 + C);
End;

{ nouvelle ligne vide a la fin (la plus ancienne sort quand l'anneau est
  plein) }
Procedure OutNewLine;
Begin
  If OutMem = 0 Then Exit;
  If OutN < OUTMAX Then Inc(OutN)
  Else
  Begin
    OutFirst := (OutFirst + 1) Mod OUTMAX;
    If OutRow > 0 Then Dec(OutRow);
    If OutSelA > 0 Then Dec(OutSelA);
    If OutSelB > 0 Then Dec(OutSelB);
  End;
  WrB(OutAddr(OutN - 1), 0);
End;

Procedure OutClearAll;
Begin
  OutN := 0; OutFirst := 0; OutRow := 0; OutCol := 0;
  OutSelA := -1; OutSelB := -1;
  OutFollow := True;
End;

{ ecrire le caractere C a la position du curseur (ligne OutRow, colonne
  OutCol), avec l'attribut courant }
Procedure OutPutCh(C : Char);
Var A, L, K : LongInt;
Begin
  If OutMem = 0 Then Exit;
  If OutN = 0 Then OutNewLine;
  If OutRow >= OutN Then OutRow := OutN - 1;
  If OutCol >= OUTLEN Then
  Begin
    { ligne trop longue : la suite sur une nouvelle ligne }
    If OutRow = OutN - 1 Then OutNewLine;
    Inc(OutRow);
    OutCol := 0;
  End;
  A := OutAddr(OutRow);
  L := RdB(A);
  For K := L + 1 To OutCol Do
  Begin
    WrB(A + K, 32);
    WrB(A + 256 + K - 1, 0);
  End;
  WrB(A + OutCol + 1, Ord(C));
  WrB(A + 256 + OutCol, OutAttr);
  Inc(OutCol);
  If OutCol > L Then WrB(A, OutCol);
End;

{ ligne de l'EDI dans la sortie (texte CP850, attribut A) }
Procedure OutLine(S : String; A : LongInt);
Var K, Sv : LongInt;
Begin
  If OutMem = 0 Then Exit;
  If (OutN > 0) And ((OutCol > 0) Or (RdB(OutAddr(OutN - 1)) > 0)) Then OutNewLine;
  If OutN = 0 Then OutNewLine;
  OutRow := OutN - 1; OutCol := 0;
  Sv := OutAttr;
  OutAttr := A;
  For K := 1 To Length(S) Do OutPutCh(S[K]);
  OutAttr := Sv;
  OutNewLine;
  OutRow := OutN - 1; OutCol := 0;
End;

Var RunBusy : Boolean;                 { programme en cours (voir RunStart) }
    ConBusy : Boolean;                 { console Python en cours }
    RunLabel : String;                 { commande en cours (barre d'etat, titre de Sortie) }

Var
  U8Need, U8Acc : LongInt;             { caractere UTF-8 en cours }
  U2Need, U2Acc : LongInt;             { second niveau UTF-8 (voir OutCp) }
  U2Pend : String[4];                  { ses octets en attente }
  EscSt : LongInt;                     { 0 texte, 1 apres ESC, 2 dans ESC [, 3 dans ESC ] }
  EscPar : String[60];
  RunRow0 : LongInt;                   { premiere ligne de sortie du programme en cours }
  RunSawErr : Boolean;                 { une ligne d'erreur a ete vue }
  RunErrText : String[120];
  RunLocFile : String;                 { derniere position d'un fichier vue (traceback) }
  RunLocLine, RunLocCol : LongInt;     { colonne < 0 : colonne dans la ligne sans retrait }
  RunLocUser : Boolean;                { la position est dans le dossier du programme }
  RunAfterFile : LongInt;              { lignes vues depuis la derniere ligne File "..." }
  RunDir : String;                     { repertoire du programme en cours }

{ ==================================================================== }
{ Deux canaux de sortie : Sortie (0) et Console Python (1)              }
{ ==================================================================== }
{ Les routines de la sortie (OutText, OutPutCh, OutFeed...) travaillent
  sur les variables globales OutMem, OutN, OutRow... du canal courant
  CurCh. SelChan echange ces variables avec celles de l'autre canal,
  rangees dans ChS : le dessin, le clavier et la souris d'une fenetre
  Console choisissent le canal 1, puis reviennent au canal 0 (canal par
  defaut de tout le programme). }

Type
  TChan = Record
    Mem, First, N, Row, Col, Attr, SelA, SelB : LongInt;
    Follow : Boolean;
    InT : String;
    U8N, U8A, Esc, U2N, U2A : LongInt;
    U2P : String[4];
    EPar : String[60];
    Row0 : LongInt;
  End;

Var
  CurCh : LongInt;
  ChS : Array[0..1] Of TChan;

Procedure SelChan(C : LongInt);
Begin
  If (C = CurCh) Or (C < 0) Or (C > 1) Then Exit;
  ChS[CurCh].Mem := OutMem; ChS[CurCh].First := OutFirst; ChS[CurCh].N := OutN;
  ChS[CurCh].Row := OutRow; ChS[CurCh].Col := OutCol; ChS[CurCh].Attr := OutAttr;
  ChS[CurCh].SelA := OutSelA; ChS[CurCh].SelB := OutSelB; ChS[CurCh].Follow := OutFollow;
  ChS[CurCh].InT := InTxt; ChS[CurCh].U8N := U8Need; ChS[CurCh].U8A := U8Acc;
  ChS[CurCh].Esc := EscSt; ChS[CurCh].EPar := EscPar; ChS[CurCh].Row0 := RunRow0;
  ChS[CurCh].U2N := U2Need; ChS[CurCh].U2A := U2Acc; ChS[CurCh].U2P := U2Pend;
  OutMem := ChS[C].Mem; OutFirst := ChS[C].First; OutN := ChS[C].N;
  OutRow := ChS[C].Row; OutCol := ChS[C].Col; OutAttr := ChS[C].Attr;
  OutSelA := ChS[C].SelA; OutSelB := ChS[C].SelB; OutFollow := ChS[C].Follow;
  InTxt := ChS[C].InT; U8Need := ChS[C].U8N; U8Acc := ChS[C].U8A;
  EscSt := ChS[C].Esc; EscPar := ChS[C].EPar; RunRow0 := ChS[C].Row0;
  U2Need := ChS[C].U2N; U2Acc := ChS[C].U2A; U2Pend := ChS[C].U2P;
  CurCh := C;
End;

{ canal d'une fenetre (Console : 1, sinon 0) }
Function ChanOf(W : LongInt) : LongInt;
Begin
  If (W >= 0) And (W < MAXWIN) And Wins[W].Used And (Wins[W].Kind = WK_CON) Then ChanOf := 1 Else ChanOf := 0;
End;

{ un programme tourne-t-il dans le canal courant ? }
Function ChBusy : Boolean;
Begin
  If CurCh = 1 Then ChBusy := ConBusy Else ChBusy := RunBusy;
End;

{ ==================================================================== }
{ Fenetres : geometrie                                                  }
{ ==================================================================== }

Function TopWin : LongInt;
Begin
  If NZ > 0 Then TopWin := ZOrd[NZ - 1] Else TopWin := -1;
End;

{ fenetre d'edition active (-1 : aucune, ou une autre fenetre est devant) }
Function ActEdit : LongInt;
Var W : LongInt;
Begin
  W := TopWin;
  If (W >= 0) And (Wins[W].Kind = WK_EDIT) Then ActEdit := W Else ActEdit := -1;
End;

{ fenetre d'edition la plus haute (meme si une autre est devant) }
Function SrcWin : LongInt;
Var K : LongInt;
Begin
  SrcWin := -1;
  For K := NZ - 1 DownTo 0 Do
    If Wins[ZOrd[K]].Kind = WK_EDIT Then
    Begin
      SrcWin := ZOrd[K];
      Exit;
    End;
End;

{ ==================================================================== }
{ Debogueur pas a pas (demande 227) : etat recu de PYTHON3              }
{ ==================================================================== }
{ PYDEV lance "PYTHON3 -X pydevdbg=PREFIXE fichier.py" ; a chaque arret,
  PYTHON3 ecrit PREFIXE.OUT (ligne d'arret, pile, variables, espions) puis
  le drapeau PREFIXE.RDY ; PYDEV ecrit ses ordres dans PREFIXE.CMD puis le
  drapeau PREFIXE.CGO (voir DbgLine dans APPS/PYTHON3.PAS). Les textes
  recus sont en UTF-8 et ramenes en CP850 pour l'affichage. }
Var
  DbgSess : Boolean;                   { un programme tourne sous le debogueur }
  DbgStopped : Boolean;                { ... et il est arrete sur une ligne }
  DbgPfx : String;                     { prefixe des fichiers d'echange }
  DbgPendGo : String;                  { ordre G en attente (drapeau CGO encore la) }
  DbgPendNeed : Boolean;
  DbgReason : String[20];
  DbgStopLine, DbgSelFr : LongInt;
  DbgStopFile : String;
  { pile des appels (0 = cadre ou le programme est arrete) }
  DfN : LongInt;
  DfLine : Array[0..MAXDF - 1] Of LongInt;
  DfFunc : Array[0..MAXDF - 1] Of String[40];
  DfFile : Array[0..MAXDF - 1] Of String;
  { variables : DvKind 1 = variable (V), 2 = element (C) de la variable
    precedente }
  DvN : LongInt;
  DvKind : Array[0..MAXDV - 1] Of Byte;
  DvScope : Array[0..MAXDV - 1] Of Char;
  DvKids : Array[0..MAXDV - 1] Of LongInt;
  DvName : Array[0..MAXDV - 1] Of String[60];
  DvType : Array[0..MAXDV - 1] Of String[24];
  DvVal : Array[0..MAXDV - 1] Of String;
  { rangees affichees de la fenetre Variables : indice dans Dv*, -1 :
    titre "Locales", -2 : titre "Globales" }
  VrN : LongInt;
  VrIdx : Array[0..MAXDV + 1] Of LongInt;
  { variables developpees (portee + nom), gardees d'un arret a l'autre }
  DOpenN : LongInt;
  DOpen : Array[0..MAXDOPEN - 1] Of String[64];
  { espions }
  WaN : LongInt;
  WaExpr : Array[0..MAXWA - 1] Of String[80];
  WaVal : Array[0..MAXWA - 1] Of String;

Function VarKey(I : LongInt) : String;
Begin
  VarKey := DvScope[I] + DvName[I];
End;

Function VarIsOpen(I : LongInt) : Boolean;
Var K : LongInt; Ky : String;
Begin
  VarIsOpen := False;
  Ky := VarKey(I);
  For K := 0 To DOpenN - 1 Do
    If DOpen[K] = Ky Then
    Begin
      VarIsOpen := True;
      Exit;
    End;
End;

{ rangees de la fenetre Variables }
Procedure VarRows;
Var K, Sc : LongInt; Show : Boolean;
Begin
  VrN := 0;
  Sc := 0;
  Show := False;
  For K := 0 To DvN - 1 Do
  Begin
    If VrN >= MAXDV Then Break;
    If DvKind[K] = 1 Then
    Begin
      { titre a chaque changement de portee }
      If (DvScope[K] = 'L') And (Sc <> 1) Then
      Begin
        VrIdx[VrN] := -1; Inc(VrN); Sc := 1;
      End
      Else If (DvScope[K] = 'G') And (Sc <> 2) Then
      Begin
        VrIdx[VrN] := -2; Inc(VrN); Sc := 2;
      End;
      VrIdx[VrN] := K; Inc(VrN);
      Show := (DvKids[K] > 0) And VarIsOpen(K);
    End
    Else If Show Then
    Begin
      VrIdx[VrN] := K; Inc(VrN);
    End;
  End;
End;

{ developper ou reduire la variable de la rangee R }
Procedure VarToggle(R : LongInt);
Var I, K, J : LongInt; Ky : String;
Begin
  If (R < 0) Or (R >= VrN) Then Exit;
  I := VrIdx[R];
  If I < 0 Then Exit;
  { un element : sa variable }
  While (I > 0) And (DvKind[I] = 2) Do Dec(I);
  If (DvKind[I] <> 1) Or (DvKids[I] <= 0) Then Exit;
  Ky := VarKey(I);
  For K := 0 To DOpenN - 1 Do
    If DOpen[K] = Ky Then
    Begin
      For J := K To DOpenN - 2 Do DOpen[J] := DOpen[J + 1];
      Dec(DOpenN);
      VarRows;
      Exit;
    End;
  If DOpenN >= MAXDOPEN Then
  Begin
    For J := 0 To MAXDOPEN - 2 Do DOpen[J] := DOpen[J + 1];
    DOpenN := MAXDOPEN - 1;
  End;
  DOpen[DOpenN] := Ky;
  Inc(DOpenN);
  VarRows;
End;

{ texte d'une rangee d'une fenetre du debogueur ; P : caracteres avant la
  valeur (dessinee en bleu) }
Function DbgRowText(Kind, I : LongInt; Var P : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := ''; P := 255;
  Case Kind Of
    WK_VARS :
      If (I >= 0) And (I < VrN) Then
      Begin
        K := VrIdx[I];
        If K = -1 Then S := 'Locales'
        Else If K = -2 Then S := 'Globales'
        Else If DvKind[K] = 1 Then
        Begin
          If DvKids[K] > 0 Then
          Begin
            If VarIsOpen(K) Then S := '- ' Else S := '+ ';
          End
          Else S := '  ';
          S := S + DvName[K] + ' (' + DvType[K] + ') = ';
          P := Length(S);
          S := S + DvVal[K];
        End
        Else
        Begin
          S := '    ' + DvName[K] + ' = ';
          P := Length(S);
          S := S + DvVal[K];
        End;
      End;
    WK_STACK :
      If (I >= 0) And (I < DfN) Then
      Begin
        If I = DbgSelFr Then S := '> ' Else S := '  ';
        S := S + DfFunc[I] + '  ';
        P := Length(S);
        S := S + NameOf(DfFile[I]) + ':' + IStr(DfLine[I]);
      End;
    WK_WATCH :
      If (I >= 0) And (I < WaN) Then
      Begin
        S := WaExpr[I] + ' = ';
        P := Length(S);
        If DbgStopped Then S := S + WaVal[I] Else S := S + Acc('(^evalu^e ^a l''arr^xt)');
      End;
    WK_BPS :
      If (I >= 0) And (I < BpN) Then
      Begin
        If BpKeyA[I][1] = '#' Then S := 'SANSNOM' + Copy(BpKeyA[I], 2, 10)
        Else S := NameOf(BpKeyA[I]);
        S := S + ':' + IStr(BpLine[I]);
        If BpCond[I] <> '' Then
        Begin
          S := S + '  si ';
          P := Length(S);
          S := S + BpCond[I];
        End;
      End;
  End;
  DbgRowText := S;
End;

{ fenetre du debogueur ? }
Function IsDbgWin(W : LongInt) : Boolean;
Begin
  IsDbgWin := (W >= 0) And (W < MAXWIN) And (Wins[W].Kind >= WK_VARS) And (Wins[W].Kind <= WK_BPS);
End;

Function IsList(W : LongInt) : Boolean;
Begin
  IsList := (Wins[W].Kind = WK_TREE) Or IsDbgWin(W);
End;

{ fenetre de sortie (Sortie ou Console Python) ? }
Function IsOut(W : LongInt) : Boolean;
Begin
  IsOut := (W >= 0) And (W < MAXWIN) And ((Wins[W].Kind = WK_OUT) Or (Wins[W].Kind = WK_CON));
End;

{ la fenetre a-t-elle une rangee de boutons sous son titre ? }
Function HasStrip(W : LongInt) : Boolean;
Begin
  { la Pile d'appels n'a pas de boutons (double-clic : aller au cadre) }
  HasStrip := (Wins[W].Kind <> WK_EDIT) And (Wins[W].Kind <> WK_STACK);
End;

{ en-tete de colonnes d'une liste ('' : aucun) }
Function ListHdr(W : LongInt) : String;
Begin
  ListHdr := '';
End;

Procedure Geo(W : LongInt; Var X, Y, Wd, Ht : LongInt);
Begin
  If Wins[W].Max Then
  Begin
    X := 0; Y := WorkTop; Wd := CW; Ht := AreaH;
  End
  Else
  Begin
    X := Wins[W].X; Y := Wins[W].Y + WorkTop; Wd := Wins[W].W; Ht := Wins[W].H;
  End;
End;

{ zone du texte (X1, Y1) - (X2, Y2) exclus (avec les numeros de ligne) }
Procedure TextArea(W : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Var X, Y, Wd, Ht : LongInt;
Begin
  Geo(W, X, Y, Wd, Ht);
  X1 := X + BRD; Y1 := Y + BRD + TTLH;
  X2 := X + Wd - BRD - SBW; Y2 := Y + Ht - BRD - SBW;
  If HasStrip(W) Then Y1 := Y1 + STRIPH;
  If ListHdr(W) <> '' Then Y1 := Y1 + CHH + 2;
  If IsOut(W) Then Y2 := Y2 - INH;
End;

{ largeur de la marge (points d'arret, demande 227) et des numeros de ligne }
Function GutW(W : LongInt) : LongInt;
Begin
  If (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Then GutW := 0
  Else If ShowLines Then GutW := BPW + GUTC * CHW
  Else GutW := BPW;
End;

{ abscisse du premier caractere affiche }
Function TextX0(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  TextX0 := X1 + GutW(W) + 4;
End;

Function Rows(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  Rows := MaxI(1, (Y2 - Y1) Div CHH);
End;

Function Cols(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  Cols := MaxI(1, (X2 - X1 - GutW(W) - 4) Div CHW);
End;

Function ContentLines(W : LongInt) : LongInt;
Begin
  Case Wins[W].Kind Of
    WK_OUT, WK_CON : ContentLines := OutN;
    WK_TREE : ContentLines := TrN;
    WK_VARS : ContentLines := VrN;
    WK_STACK : ContentLines := DfN;
    WK_WATCH : ContentLines := WaN;
    WK_BPS : ContentLines := BpN;
  Else
    ContentLines := Wins[W].NLines;
  End;
End;

Function EncName(E : LongInt) : String;
Begin
  Case E Of
    EN_BOM : EncName := 'UTF-8 BOM';
    EN_850 : EncName := 'CP850';
  Else
    EncName := 'UTF-8';
  End;
End;

Function EolName(E : LongInt) : String;
Begin
  If E = EL_CRLF Then EolName := 'CRLF' Else EolName := 'LF';
End;

{ extension d'un source sans nom (choisie par le modele : .py, .txt) }
Var UntExtA : Array[0..MAXWIN - 1] Of String[8];

Function UntExt(W : LongInt) : String;
Begin
  If UntExtA[W] <> '' Then UntExt := UntExtA[W]
  Else If Wins[W].Lang = LG_TEXT Then UntExt := '.txt'
  Else UntExt := '.py';
End;

{ nom affiche d'une fenetre, sans la marque de modification }

Function DocTitle(W : LongInt) : String;
Var T : String;
Begin
  Case Wins[W].Kind Of
    WK_OUT :
      Begin
        T := 'Sortie';
        If RunBusy Then T := T + ' - ' + RunLabel + Acc(' (en cours)');
      End;
    WK_TREE :
      If ProjDir <> '' Then T := 'Explorateur - ' + ProjDir Else T := 'Explorateur';
    WK_CON :
      Begin
        T := 'Console Python';
        If ConBusy Then T := T + Acc(' (en cours)') Else T := T + Acc(' (arr^et^ee)');
      End;
    WK_VARS :
      Begin
        T := 'Variables';
        If DbgStopped And (DbgSelFr >= 0) And (DbgSelFr < DfN) Then T := T + ' - ' + DfFunc[DbgSelFr];
      End;
    WK_STACK : T := 'Pile d''appels';
    WK_WATCH : T := 'Espions';
    WK_BPS : T := Acc('Points d''arr^xt');
  Else
    If Wins[W].Caption <> '' Then T := Wins[W].Caption
    Else If Wins[W].FileName = '' Then T := 'SANSNOM' + IStr(Wins[W].Untitled) + UntExt(W)
    Else T := Wins[W].FileName;
  End;
  DocTitle := T;
End;

{ titre de la fenetre : " *" quand le source est modifie }
Function WinTitle(W : LongInt) : String;
Var T : String;
Begin
  T := DocTitle(W);
  If (Wins[W].Kind = WK_EDIT) And Wins[W].Modified Then T := T + ' *';
  WinTitle := T;
End;

{ ==================================================================== }
{ Selection                                                             }
{ ==================================================================== }

{ debut (L1, C1) et fin (L2, C2) exclue de la selection, dans l'ordre }
Procedure SelRange(W : LongInt; Var L1, C1, L2, C2 : LongInt);
Begin
  If (Wins[W].SAY < Wins[W].CY) Or ((Wins[W].SAY = Wins[W].CY) And (Wins[W].SAX <= Wins[W].CX)) Then
  Begin
    L1 := Wins[W].SAY; C1 := Wins[W].SAX; L2 := Wins[W].CY; C2 := Wins[W].CX;
  End
  Else
  Begin
    L1 := Wins[W].CY; C1 := Wins[W].CX; L2 := Wins[W].SAY; C2 := Wins[W].SAX;
  End;
End;

Function HasSel(W : LongInt) : Boolean;
Begin
  HasSel := (W >= 0) And (Wins[W].Kind = WK_EDIT) And Wins[W].SelOn And
            ((Wins[W].SAX <> Wins[W].CX) Or (Wins[W].SAY <> Wins[W].CY));
End;

{ le caractere (L, C) est-il selectionne ? }
Function InSel(W, L, C : LongInt) : Boolean;
Var L1, C1, L2, C2 : LongInt;
Begin
  InSel := False;
  If Not HasSel(W) Then Exit;
  SelRange(W, L1, C1, L2, C2);
  If (L < L1) Or (L > L2) Then Exit;
  If (L = L1) And (C < C1) Then Exit;
  If (L = L2) And (C >= C2) Then Exit;
  InSel := True;
End;

{ ==================================================================== }
{ Accolades correspondantes (au curseur)                                }
{ ==================================================================== }

Var MatchW, MatchL1, MatchC1, MatchL2, MatchC2 : LongInt;

{ caractere de code (hors chaine et commentaire) en (L, C) ? Col doit
  contenir les classes de la ligne L }
Function CodeCh(Const S : String; C : LongInt) : Boolean;
Begin
  CodeCh := (C >= 1) And (C <= Length(S)) And ((Col[C] = TK_TEXT) Or (Col[C] = TK_HOLE));
End;

{ chercher l'accolade, la parenthese ou le crochet qui correspond a celui
  qui est au curseur (ou juste avant) ; au plus 2000 lignes }
Procedure FindMatch(W : LongInt);
Var S, Op, Cl : String; L, C, D, Dir, N, K, Lim : LongInt; Ch, A, B : Char;
Begin
  MatchW := -1;
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Or HasSel(W) Then Exit;
  If Wins[W].Lang = LG_TEXT Then Exit;
  Op := '([{'; Cl := ')]}';
  L := Wins[W].CY;
  S := GetLine(W, L);
  ColorLine(W, L);
  C := Wins[W].CX + 1;
  If Not ((C <= Length(S)) And (Pos(S[C], Op + Cl) > 0) And CodeCh(S, C)) Then
  Begin
    C := Wins[W].CX;
    If Not ((C >= 1) And (C <= Length(S)) And (Pos(S[C], Op + Cl) > 0) And CodeCh(S, C)) Then Exit;
  End;
  Ch := S[C];
  If Pos(Ch, Op) > 0 Then
  Begin
    Dir := 1; A := Ch; B := Cl[Pos(Ch, Op)];
  End
  Else
  Begin
    Dir := -1; A := Ch; B := Op[Pos(Ch, Cl)];
  End;
  MatchL1 := L; MatchC1 := C - 1;
  D := 0;
  K := C;
  Lim := 0;
  Repeat
    While (K >= 1) And (K <= Length(S)) Do
    Begin
      If CodeCh(S, K) Then
      Begin
        If S[K] = A Then Inc(D)
        Else If S[K] = B Then
        Begin
          Dec(D);
          If D = 0 Then
          Begin
            MatchW := W; MatchL2 := L; MatchC2 := K - 1;
            ColorLine(W, Wins[W].CY);
            Exit;
          End;
        End;
      End;
      K := K + Dir;
    End;
    L := L + Dir;
    Inc(Lim);
    If (L < 0) Or (L >= Wins[W].NLines) Or (Lim > 2000) Then Break;
    S := GetLine(W, L);
    ColorLine(W, L);
    N := Length(S);
    If Dir > 0 Then K := 1 Else K := N;
  Until False;
  MatchW := -1;
End;

{ ==================================================================== }
{ Positions de fichier dans la sortie (tracebacks de Python)            }
{ ==================================================================== }
{ Reconnait les lignes des tracebacks et des erreurs de syntaxe :
    File "C:\DIR\APP.PY", line 12, in f
  (le chemin peut etre relatif : il est alors complete par le repertoire
  du programme lance, voir OutLocOf), et les positions des
  avertissements et des outils : "C:\DIR\APP.PY:12: UserWarning",
  "C:/dir/app.py:12:5". Rend l'indice du debut (0 : aucune a partir de
  K), la fin (dernier caractere), le chemin, la ligne et la colonne (0 si
  absente). Les pseudo-fichiers de Python ("<stdin>", "<string>") sont
  rendus tels quels (OutLocOf les ecarte). }
Function FindLoc(Const S : String; K : LongInt; Var E : LongInt; Var Fi : String; Var Ln, Cl : LongInt) : LongInt;
Var I, J, B, N, V : LongInt; P : String;
Begin
  FindLoc := 0;
  N := Length(S);
  { forme de Python : File "chemin", line N }
  I := K;
  While I <= N - 6 Do
  Begin
    If (Copy(S, I, 6) = 'File "') And ((I = 1) Or (S[I - 1] = ' ')) Then
    Begin
      J := I + 6;
      While (J <= N) And (S[J] <> '"') Do Inc(J);
      { File "<stdin>", "<string>"... : pas un fichier }
      If (J + 8 <= N) And (Copy(S, J, 8) = '", line ') And IsDigit(S[J + 8]) And (S[I + 6] <> '<') Then
      Begin
        P := Copy(S, I + 6, J - I - 6);
        J := J + 8;
        V := 0;
        While (J <= N) And IsDigit(S[J]) Do
        Begin
          If V < 1000000 Then V := V * 10 + Ord(S[J]) - 48;
          Inc(J);
        End;
        For B := 1 To Length(P) Do If P[B] = '/' Then P[B] := '\';
        Fi := P; Ln := V; Cl := 0;
        E := J - 1;
        FindLoc := I;
        Exit;
      End;
    End;
    Inc(I);
  End;
  { forme chemin:ligne[:colonne] }
  I := K;
  While I <= N - 3 Do
  Begin
    B := I;
    If IsLetter(S[I]) And (S[I + 1] = ':') And ((S[I + 2] = '\') Or (S[I + 2] = '/')) And
       ((I = 1) Or Not IsIdCh(S[I - 1])) Then
    Begin
      { le chemin va jusqu'au ":" suivi d'un chiffre }
      J := I + 3;
      While (J <= N) And (S[J] <> '(') And (S[J] <> ')') And (S[J] <> '"') And (S[J] <> '''') And
            Not ((S[J] = ':') And (J < N) And IsDigit(S[J + 1])) Do Inc(J);
      If (J < N) And (S[J] = ':') And IsDigit(S[J + 1]) Then
      Begin
        P := Copy(S, I, J - I);
        Inc(J);
        V := 0;
        While (J <= N) And IsDigit(S[J]) Do
        Begin
          If V < 1000000 Then V := V * 10 + Ord(S[J]) - 48;
          Inc(J);
        End;
        Ln := V; Cl := 0;
        If (J < N) And (S[J] = ':') And IsDigit(S[J + 1]) Then
        Begin
          Inc(J);
          V := 0;
          While (J <= N) And IsDigit(S[J]) Do
          Begin
            If V < 10000 Then V := V * 10 + Ord(S[J]) - 48;
            Inc(J);
          End;
          Cl := V;
        End;
        For V := 1 To Length(P) Do If P[V] = '/' Then P[V] := '\';
        Fi := P;
        E := J - 1;
        FindLoc := B;
        Exit;
      End;
    End;
    I := B + 1;
  End;
End;

{ ==================================================================== }
{ Icones de 16 x 16 (barre d'outils, explorateur) dessinees             }
{ une fois dans une image de 8 bits par point, recopiees par            }
{ GpiDrawBits                                                           }
{ ==================================================================== }

Const
  NICON = 26;
  IC_TFOLDER = 15; IC_TFOLDOPEN = 16; IC_TPY = 17; IC_TCFG = 18; IC_TMD = 19; IC_TFILE = 20;
  { couleurs des icones : . fond du bouton, k noir, w blanc, g gris fonce,
    l gris clair, b bleu fonce, B bleu, r rouge fonce, R rouge, y jaune,
    Y jaune fonce, n vert fonce, G vert, c cyan fonce }
  IcoChars = '.kwglbBrRyYnGc';
  IcoPal : Array[0..13] Of LongInt = ($CCCCCC, $000000, $FFFFFF, $808080, $AAAAAA, $000080, $0000FF,
    $800000, $FF0000, $FFFF00, $808000, $008000, $00C000, $008080);
  IcoRows : Array[0..NICON * 16 - 1] Of String[16] = (
    { 0 Nouveau }
    '................', '...kkkkkkk......', '...kwwwwwkk.....', '...kwwwwwkwk....',
    '...kwwwwwkkkk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...',
    '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...',
    '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kkkkkkkkkk...', '................',
    { 1 Ouvrir }
    '................', '................', '..........kkk...', '.........k...k.k',
    '..............kk', '.kkkk........kkk', 'kyyyykkkkkk.....', 'kyyyyyyyyyk.....',
    'kyyykkkkkkkkkkk.', 'kyykYYYYYYYYYYk.', 'kyykYYYYYYYYYk..', 'kykYYYYYYYYYYk..',
    'kykYYYYYYYYYk...', 'kkYYYYYYYYYYk...', 'kkkkkkkkkkkkk...', '................',
    { 2 Enregistrer }
    '................', '.kkkkkkkkkkkkk..', '.kbbkwwwwwwkbk..', '.kbbkwwwwwwkbk..',
    '.kbbkwwwwwwkbk..', '.kbbkwwwwwwkbk..', '.kbbbkkkkkkbbk..', '.kbbbbbbbbbbbk..',
    '.kbbkkkkkkkkbk..', '.kbbklllkbbkbk..', '.kbbklllkbbkbk..', '.kbbklllkbbkbk..',
    '.kbbklllkbbkbk..', '.kkkkkkkkkkkkk..', '................', '................',
    { 3 Couper }
    '................', '...k.....k......', '...k.....k......', '...kk...kk......',
    '....k...k.......', '....kk.kk.......', '.....kkk........', '......k.........',
    '.....RkR........', '....R...RR......', '..RRR...R.R.....', '.R..R...R..R....',
    '.R..R...R..R....', '..RR.....RR.....', '................', '................',
    { 4 Copier }
    '................', 'kkkkkkk.........', 'kwwwwwk.........', 'kwkkkwk.........',
    'kwwwwwkkkkkkk...', 'kwkkkwkwwwwwkk..', 'kwwwwwkwkkkwkwk.', 'kwkkkwkwwwwwkkkk',
    'kwwwwwkwkkkkkwwk', 'kkkkkkkwwwwwwwwk', '......kwkkkkkkwk', '......kwwwwwwwwk',
    '......kwkkkkkkwk', '......kwwwwwwwwk', '......kkkkkkkkkk', '................',
    { 5 Coller }
    '................', '.....kkkkk......', '..kkkklllkkkk...', '.kYYkkkkkkkYYk..',
    '.kYYYYYYYYYYYk..', '.kYYYkkkkkkkkkk.', '.kYYYkwwwwwwwkk.', '.kYYYkwkkkkkwkwk',
    '.kYYYkwwwwwwwkkk', '.kYYYkwkkkkkkwwk', '.kYYYkwwwwwwwwwk', '.kYYYkwkkkkkkkwk',
    '.kYYYkwwwwwwwwwk', '.kkkkkkkkkkkkkkk', '................', '................',
    { 6 Annuler }
    '................', '................', '....b...........', '...bb...........',
    '..bbbbbbbbb.....', '.bbbbbbbbbbbb...', '..bbbbbbbbbbbb..', '...bb......bbb..',
    '....b.......bb..', '............bb..', '...........bbb..', '..........bbb...',
    '.....bbbbbbbb...', '.....bbbbbbb....', '................', '................',
    { 7 Retablir }
    '................', '................', '...........b....', '...........bb...',
    '.....bbbbbbbbb..', '...bbbbbbbbbbbb.', '..bbbbbbbbbbbb..', '..bbb......bb...',
    '..bb.......b....', '..bb............', '..bbb...........', '...bbb..........',
    '...bbbbbbbb.....', '....bbbbbbb.....', '................', '................',
    { 8 Rechercher }
    '................', '....kkkk........', '..kk....kk......', '.k..wwww..k.....',
    '.k.wwwwwww.k....', 'k.wwwwwwwww.k...', 'k.wwwwwwwww.k...', 'k.wwwwwwwww.k...',
    '.k.wwwwwww.k....', '.k..wwww..k.....', '..kk....kkk.....', '....kkkk.kkk....',
    '..........kkk...', '...........kkk..', '............kk..', '................',
    { 9 Executer le fichier : triangle vert }
    '................', '....k...........', '....kk..........', '....kGk.........',
    '....kGGk........', '....kGGGk.......', '....kGGGGk......', '....kGGGGGk.....',
    '....kGGGGGGk....', '....kGGGGGk.....', '....kGGGGk......', '....kGGGk.......',
    '....kGGk........', '....kGk.........', '....kk..........', '....k...........',
    { 10 Console Python : ecran noir et invite >>> jaune }
    '................', '.kkkkkkkkkkkkkk.', '.kbbbbbbbbbbbbk.', '.kkkkkkkkkkkkkk.',
    '.kkkkkkkkkkkkkk.', '.kykkykkykkkkkk.', '.kkykkykkykkkkk.', '.kkkykkykkykkkk.',
    '.kkykkykkykkkkk.', '.kykkykkykkkkkk.', '.kkkkkkkkkkkkkk.', '.kkwwwwwkkkkkkk.',
    '.kkkkkkkkkkkkkk.', '.kkkkkkkkkkkkkk.', '................', '................',
    { 11 Arreter }
    '................', '................', '................', '...kkkkkkkkkk...',
    '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...',
    '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...',
    '...kkkkkkkkkk...', '................', '................', '................',
    { 12 Sortie : console }
    '................', '.kkkkkkkkkkkkkk.', '.kbbbbbbbbbbbbk.', '.kkkkkkkkkkkkkk.',
    '.kkGkkkkkkkkkkk.', '.kkkGkkkkkkkkkk.', '.kkkkGkkkkkkkkk.', '.kkkGkkkkkkkkkk.',
    '.kkGkkGGGGkkkkk.', '.kkkkkkkkkkkkkk.', '.kkwwwwwwwwkkkk.', '.kkkkkkkkkkkkkk.',
    '.kkkkkkkkkkkkkk.', '.kkkkkkkkkkkkkk.', '................', '................',
    { 13 Verifier la syntaxe : coche verte }
    '................', '................', '.............nn.', '............nGn.',
    '...........nGn..', '..........nGn...', '..n......nGn....', '.nGn....nGn.....',
    '..nGn..nGn......', '...nGnnGn.......', '....nGGn........', '.....nn.........',
    '................', '.kkkkkkkkkkkkkk.', '.kkkkkkkkkkkkkk.', '................',
    { 14 Paquets Python (ZeroConda) : boite }
    '................', '......kkkk......', '....kkYyyYkk....', '..kkYyyyyyyYkk..',
    '.kYyyyyyyyyyyYk.', '.kkYYyyyyyyYYkk.', '.kRkkYYyyYYkkYk.', '.kRRRkkYYkkYYYk.',
    '.kRRRRRkkYYYYYk.', '.kRRRRRRkYYYYYk.', '.kRRRRRRkYYYYYk.', '.kRRRRRRkYYYYYk.',
    '..kkRRRRkYYYkk..', '....kkRRkYkk....', '......kkkk......', '................',
    { 15 Dossier ferme }
    '................', '................', '.kkkkk..........', 'kyyyyyk.........',
    'kyyyyyykkkkkkkk.', 'kyyyyyyyyyyyyyk.', 'kyyyyyyyyyyyyyk.', 'kyyyyyyyyyyyyyk.',
    'kyyyyyyyyyyyyyk.', 'kyyyyyyyyyyyyyk.', 'kyyyyyyyyyyyyyk.', 'kyyyyyyyyyyyyyk.',
    'kYYYYYYYYYYYYYk.', 'kkkkkkkkkkkkkkk.', '................', '................',
    { 16 Dossier ouvert }
    '................', '................', '.kkkkk..........', 'kyyyyyk.........',
    'kyyyyyykkkkkkk..', 'kyykkkkkkkkkkkkk', 'kyykYYYYYYYYYYYk', 'kykYYYYYYYYYYYk.',
    'kykYYYYYYYYYYYk.', 'kkYYYYYYYYYYYk..', 'kkYYYYYYYYYYYk..', 'kYYYYYYYYYYYk...',
    'kkkkkkkkkkkkk...', '................', '................', '................',
    { 17 Fichier Python : page et deux serpents bleu et jaune }
    '................', '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....',
    '..kwwwwwwkkkk...', '..kwwbbbbwwwk...', '..kwbwbbbbwwk...', '..kwwwwbbbywk...',
    '..kwbbbbbbyyk...', '..kwbbyyyyyyk...', '..kwbyyyyyywk...', '..kwwyyyywywk...',
    '..kwwwyyyywwk...', '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................',
    { 18 Fichier de configuration (JSON, TOML, CFG, INI) }
    '................', '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....',
    '..kwwwwwwkkkk...', '..kwwwwwwwwwk...', '..kwwnwwwnwwk...', '..kwnwwwwwnwk...',
    '..kwnwwwwwnwk...', '..knwwwwwwwnk...', '..kwnwwwwwnwk...', '..kwnwwwwwnwk...',
    '..kwwnwwwnwwk...', '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................',
    { 19 Texte et documentation (TXT, MD, RST) }
    '................', '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....',
    '..kwwwwwwkkkk...', '..kwwwwwwwwwk...', '..kwbbbbbbwwk...', '..kwwwwwwwwwk...',
    '..kwggggggwwk...', '..kwggggwwwwk...', '..kwwwwwwwwwk...', '..kwggggggwwk...',
    '..kwgggggwwwk...', '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................',
    { 20 Autre fichier }
    '................', '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....',
    '..kwwwwwwkkkk...', '..kwwwwwwwwwk...', '..kwggggggwwk...', '..kwwwwwwwwwk...',
    '..kwggggggwwk...', '..kwwwwwwwwwk...', '..kwggggggwwk...', '..kwwwwwwwwwk...',
    '..kwgggwwwwwk...', '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................',
    { 21 Deboguer : demarrer ou continuer (demande 227) }
    '................', '.nn.............', '.nGn............', '.nGGn...........',
    '.nGGGn..........', '.nGGGGn.........', '.nGGGGGn........', '.nGGGGGGn.......',
    '.nGGGGGn..rrrr..', '.nGGGGn..rRRRRr.', '.nGGGn...rRwRRr.', '.nGGn....rRRRRr.',
    '.nGn.....rRRRRr.', '.nn.......rrrr..', '................', '................',
    { 22 Pas a pas detaille (F7) }
    '................', '......BB........', '......BB........', '......BB........',
    '......BB........', '...BBBBBBBB.....', '....BBBBBB......', '.....BBBB.......',
    '......BB........', '................', '..kkkkkkkkkkkk..', '................',
    '..gggggggggg....', '................', '..gggggggg......', '................',
    { 23 Pas a pas principal (F8) }
    '................', '....BBBBBB......', '...BB....BB.....', '..BB......BB....',
    '..BB......BB....', '..BB....BBBBBB..', '..BB.....BBBB...', '..........BB....',
    '................', '................', '..kkkkkkkkkkkk..', '................',
    '..gggggggggg....', '................', '..gggggggg......', '................',
    { 24 Sortir de la fonction (Maj+F8) }
    '................', '......BB........', '.....BBBB.......', '....BBBBBB......',
    '...BBBBBBBB.....', '......BB........', '......BB........', '......BB........',
    '......BB........', '................', '..gggggggggggg..', '................',
    '..kkkkkkkkkk....', '................', '..gggggggg......', '................',
    { 25 Point darret (F9) }
    '................', '................', '.....rrrrrr.....', '....rRRRRRRr....',
    '...rRRRRRRRRr...', '..rRRwwRRRRRRr..', '..rRRwRRRRRRRr..', '..rRRRRRRRRRRr..',
    '..rRRRRRRRRRRr..', '..rRRRRRRRRRRr..', '..rRRRRRRRRRRr..', '...rRRRRRRRRr...',
    '....rRRRRRRr....', '.....rrrrrr.....', '................', '................');
  { barre d'outils : commande (0 : separateur) et icone }
  NTB = 25;
  TbCmd : Array[0..NTB - 1] Of LongInt = (CM_NEW, CM_OPEN, CM_SAVE, 0, CM_CUT, CM_COPY, CM_PASTE, 0,
    CM_UNDO, CM_REDO, CM_FIND, 0, CM_RUNFILE, CM_CHECK, CM_STOP, 0, CM_DBGSTART, CM_DBGINTO, CM_DBGOVER,
    CM_DBGOUT, CM_DBGBP, 0, CM_CONSOLE, CM_VOUT, CM_ZCONDA);
  TbIco : Array[0..NTB - 1] Of LongInt = (0, 1, 2, -1, 3, 4, 5, -1, 6, 7, 8, -1, 9, 13, 11, -1, 21, 22, 23,
    24, 25, -1, 10, 12, 14);
  TbBtnW = 24; TbBtnH = 22; TbSepW = 8;

Var
  IcoBmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  IcoBits : Array[0..NICON * 16 * 16 - 1] Of Byte;
  IcoReady : Boolean;
  TbHot : LongInt;                     { bouton survole (aide dans la barre d'etat) }
  TbSaved : String;                    { message d'etat remplace par cette aide }

Procedure IcoInit;
Var I, R, K, C, A : LongInt; S : String[16];
Begin
  FillChar(IcoBmi, SizeOf(IcoBmi), 0);
  WrL(LongInt(@IcoBmi), 16);
  WrL(LongInt(@IcoBmi) + 4, NICON * 16);
  WrL(LongInt(@IcoBmi) + 8, 16);
  WrW(LongInt(@IcoBmi) + 12, 1);
  WrW(LongInt(@IcoBmi) + 14, 8);
  For I := 0 To 13 Do
  Begin
    A := LongInt(@IcoBmi) + 16 + I * 4;
    WrB(A, IcoPal[I] And 255);
    WrB(A + 1, (IcoPal[I] Shr 8) And 255);
    WrB(A + 2, (IcoPal[I] Shr 16) And 255);
  End;
  For I := 0 To NICON - 1 Do
    For R := 0 To 15 Do
    Begin
      S := IcoRows[I * 16 + R];
      For K := 1 To 16 Do
      Begin
        If K <= Length(S) Then C := Pos(S[K], IcoChars) - 1 Else C := 0;
        If C < 0 Then C := 0;
        { rangees de bas en haut }
        IcoBits[(15 - R) * NICON * 16 + I * 16 + K - 1] := C;
      End;
    End;
  IcoReady := True;
End;

Procedure DrawIcon(Hps, I, X, Y : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If Not IcoReady Then IcoInit;
  P[0] := X; P[1] := CH - Y - 16; P[2] := X + 16; P[3] := CH - Y;
  P[4] := I * 16; P[5] := 0; P[6] := I * 16 + 16; P[7] := 16;
  Dummy := GpiDrawBits(Hps, LongInt(@IcoBits), LongInt(@IcoBmi), 4, LongInt(@P), $CC, 0);
End;

{ icone d'un element de l'explorateur }
Function TreeIcon(I : LongInt) : LongInt;
Var E : String;
Begin
  If TrDir[I] Then
  Begin
    If TrOpen[I] Then TreeIcon := IC_TFOLDOPEN Else TreeIcon := IC_TFOLDER;
    Exit;
  End;
  E := UpStr(ExtOf(TrName[I]));
  If (E = '.PY') Or (E = '.PYW') Or (E = '.PYI') Then TreeIcon := IC_TPY
  Else If (E = '.JSON') Or (E = '.TOML') Or (E = '.CFG') Or (E = '.INI') Or (E = '.YML') Or (E = '.YAML') Then TreeIcon := IC_TCFG
  Else If (E = '.MD') Or (E = '.TXT') Or (E = '.RST') Then TreeIcon := IC_TMD
  Else TreeIcon := IC_TFILE;
End;

{ ==================================================================== }
{ Dessin des fenetres                                                   }
{ ==================================================================== }

Var
  RunT0, RunEndT : LongInt;            { debut et fin (ms) du dernier programme }
  RunDone : Boolean;                   { un programme a ete lance et s'est termine }
  RunState : String[40];               { etat affiche : Pret, En cours, Termine }

{ une ligne de texte de la fenetre d'edition W }
{ point d'arret : disque rouge dans la marge (condition : barre blanche) }
Procedure PaintBpMark(Hps, X, Y : LongInt; Cond : Boolean);
Begin
  FillR(Hps, X + 5, Y + 3, X + 8, Y + 13, CLR_RED);
  FillR(Hps, X + 4, Y + 4, X + 9, Y + 12, CLR_RED);
  FillR(Hps, X + 3, Y + 5, X + 10, Y + 11, CLR_RED);
  If Cond Then FillR(Hps, X + 4, Y + 7, X + 9, Y + 9, CLR_WHITE);
End;

{ ligne ou le programme est arrete : fleche jaune bordee de noir }
Procedure PaintCurMark(Hps, X, Y : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 5 Do DrawLn(Hps, X + 3 + K, Y + 3 + K, X + 3 + K, Y + 13 - K, CLR_BLACK);
  For K := 1 To 3 Do DrawLn(Hps, X + 3 + K, Y + 5 + K, X + 3 + K, Y + 11 - K, CLR_YELLOW);
End;

Procedure PaintLine(Hps, W, I, X1, Y, X2 : LongInt; Active : Boolean);
Var S, Run : String; K, C0, Fg, Bg, Fg0, Bg0, X, NC, Lc, G, Mk, MC, E, PBg : LongInt;
  Sel, Cur : Boolean;
Begin
  G := GutW(W);
  PBg := ThemeBg[Theme];
  If Wins[W].Caption <> '' Then PBg := CLR_WHITE;
  { ligne ou le debogueur est arrete : fond jaune }
  Cur := (Wins[W].DbgCur > 0) And (I = Wins[W].DbgCur - 1);
  If Cur Then PBg := CLR_YELLOW;
  FillR(Hps, X1 + G, Y, X2, Y + CHH, PBg);
  Mk := 0; MC := 0;
  If (Wins[W].ErrLine > 0) And (I = Wins[W].ErrLine - 1) Then
  Begin
    Mk := 1;
    MC := Wins[W].ErrCol;
  End;
  { marge des points d'arret, puis numeros de ligne (ligne en erreur :
    fond rouge) }
  If G > 0 Then
  Begin
    Fg := CLR_DARKGRAY; Bg := CLR_PALEGRAY;
    If Theme = 1 Then Bg := CLR_WHITE;
    FillR(Hps, X1, Y, X1 + BPW, Y + CHH, Bg);
    If I < Wins[W].NLines Then
    Begin
      K := BpFind(W, I + 1);
      If K >= 0 Then PaintBpMark(Hps, X1, Y, BpCond[K] <> '');
      If Cur Then PaintCurMark(Hps, X1, Y);
    End;
    If Mk = 1 Then Begin Fg := CLR_WHITE; Bg := CLR_RED; End;
    If G > BPW Then
    Begin
      FillR(Hps, X1 + BPW, Y, X1 + G, Y + CHH, Bg);
      If I < Wins[W].NLines Then
      Begin
        S := IStr(I + 1);
        TextAt(Hps, X1 + G - CHW - Length(S) * CHW, Y, X1 + G, S, Fg, Bg);
      End;
    End
    Else If Mk = 1 Then FillR(Hps, X1 + BPW - 3, Y, X1 + BPW, Y + CHH, CLR_RED);
  End
  Else If Mk > 0 Then FillR(Hps, X1, Y, X1 + 3, Y + CHH, CLR_RED);
  If I >= Wins[W].NLines Then Exit;
  S := GetLine(W, I);
  ColorLine(W, I);
  NC := (X2 - X1 - G - 4) Div CHW;
  Lc := Wins[W].LeftC;
  X := X1 + G + 4;
  Run := '';
  Fg0 := 0; Bg0 := 0;
  For K := Lc + 1 To MinI(Length(S) + 1, Lc + NC) Do
  Begin
    Sel := InSel(W, I, K - 1);
    If K > Length(S) Then
    Begin
      { fin de ligne selectionnee : une case }
      If Not Sel Then Break;
      C0 := 32; Fg := CLR_WHITE; Bg := CLR_DARKBLUE;
    End
    Else
    Begin
      C0 := Ord(S[K]);
      If Sel Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
      Else
      Begin
        Fg := ThemeCol[Theme * NTK + Col[K]];
        Bg := PBg;
        If (MatchW = W) And (((I = MatchL1) And (K - 1 = MatchC1)) Or ((I = MatchL2) And (K - 1 = MatchC2))) Then
        Begin
          If PBg = CLR_PALEGRAY Then Bg := CLR_WHITE Else Bg := CLR_PALEGRAY;
        End;
      End;
    End;
    If (Run <> '') And ((Fg <> Fg0) Or (Bg <> Bg0)) Then
    Begin
      TextAt(Hps, X, Y, X2, Run, Fg0, Bg0);
      X := X + Length(Run) * CHW;
      Run := '';
    End;
    Run := Run + Chr(C0);
    Fg0 := Fg; Bg0 := Bg;
  End;
  If Run <> '' Then TextAt(Hps, X, Y, X2, Run, Fg0, Bg0);
  { colonne de l'erreur soulignee (jusqu'a la fin du mot) }
  If (Mk > 0) And (MC >= 1) Then
  Begin
    E := MC;
    While (E < Length(S)) And IsIdCh(S[E + 1]) Do Inc(E);
    If E < MC Then E := MC;
    K := X1 + G + 4 + (MC - 1 - Lc) * CHW;
    X := X1 + G + 4 + (E - Lc) * CHW;
    If K < X1 + G + 4 Then K := X1 + G + 4;
    If X > X2 Then X := X2;
    If X > K Then
    Begin
      DrawLn(Hps, K, Y + CHH - 2, X - 1, Y + CHH - 2, CLR_RED);
      DrawLn(Hps, K, Y + CHH - 1, X - 1, Y + CHH - 1, CLR_RED);
    End;
  End;
  { curseur }
  If Active And (I = Wins[W].CY) And (Wins[W].CX >= Lc) And (Wins[W].CX < Lc + NC) Then
  Begin
    X := X1 + G + 4 + (Wins[W].CX - Lc) * CHW;
    If InsMode Then FillR(Hps, X, Y, X + 2, Y + CHH, CLR_BLACK)
    Else
    Begin
      If Wins[W].CX < Length(S) Then C0 := Ord(S[Wins[W].CX + 1]) Else C0 := 32;
      TextAt(Hps, X, Y, X2, Chr(C0), CLR_WHITE, CLR_BLACK);
    End;
  End;
End;

{ couleur d'avant-plan d'un attribut de la sortie (fond blanc) }
Function OutFg(A : LongInt) : LongInt;
Var F, B : LongInt;
Begin
  F := A And 31; B := A Shr 5;
  Case F Of
    1 : OutFg := CLR_BLACK;
    2 : OutFg := CLR_DARKRED;
    3 : OutFg := CLR_DARKGREEN;
    4 : OutFg := CLR_BROWN;
    5 : OutFg := CLR_DARKBLUE;
    6 : OutFg := CLR_DARKPINK;
    7 : OutFg := CLR_DARKCYAN;
    8 : OutFg := CLR_DARKGRAY;
    9 : OutFg := CLR_DARKGRAY;
    10 : OutFg := CLR_RED;
    11 : OutFg := CLR_DARKGREEN;
    12 : OutFg := CLR_BROWN;
    13 : OutFg := CLR_BLUE;
    14 : OutFg := CLR_PINK;
    15 : OutFg := CLR_DARKCYAN;
    16 : OutFg := CLR_BLACK;
  Else
    OutFg := CLR_BLACK;
  End;
  { sur un fond colore fonce, texte blanc par defaut }
  If (B = 1) Or (B = 4) Or (B = 5) Then
  Begin
    If (F = 0) Or (F = 8) Or (F = 16) Then OutFg := CLR_WHITE;
  End
  Else If (B <> 0) And ((F = 8) Or (F = 16)) Then OutFg := CLR_BLACK;
End;

Function OutBg(A : LongInt) : LongInt;
Begin
  Case A Shr 5 Of
    1 : OutBg := CLR_RED;
    2 : OutBg := CLR_GREEN;
    3 : OutBg := CLR_YELLOW;
    4 : OutBg := CLR_BLUE;
    5 : OutBg := CLR_PINK;
    6 : OutBg := CLR_CYAN;
    7 : OutBg := CLR_PALEGRAY;
  Else
    OutBg := CLR_WHITE;
  End;
End;

{ une ligne de la sortie : couleurs ANSI, positions de fichier soulignees }
Procedure PaintOutLine(Hps, W, I, X1, Y, X2 : LongInt; Active : Boolean);
Var S, Run, Fi : String; K, NC, Lc, X, Fg, Bg, Fg0, Bg0, LS, LE, Ln, Cl, A : LongInt; Sel : Boolean;
Begin
  Sel := (OutSelA >= 0) And (I >= MinI(OutSelA, OutSelB)) And (I <= MaxI(OutSelA, OutSelB));
  If Sel And Active Then Bg := CLR_DARKBLUE Else If Sel Then Bg := CLR_PALEGRAY Else Bg := CLR_WHITE;
  FillR(Hps, X1, Y, X2, Y + CHH, Bg);
  If I >= OutN Then Exit;
  S := OutText(I);
  LS := FindLoc(S, 1, LE, Fi, Ln, Cl);
  NC := (X2 - X1 - 4) Div CHW;
  Lc := Wins[W].LeftC;
  X := X1 + 4;
  Run := ''; Fg0 := 0; Bg0 := 0;
  For K := Lc + 1 To MinI(Length(S), Lc + NC) Do
  Begin
    A := OutAttrAt(I, K - 1);
    If Sel And Active Then
    Begin
      Fg := CLR_WHITE; Bg := CLR_DARKBLUE;
    End
    Else
    Begin
      Fg := OutFg(A); Bg := OutBg(A);
      If Sel And (Bg = CLR_WHITE) Then Bg := CLR_PALEGRAY;
      If (LS > 0) And (K >= LS) And (K <= LE) Then Fg := CLR_BLUE;
    End;
    If (Run <> '') And ((Fg <> Fg0) Or (Bg <> Bg0)) Then
    Begin
      TextAt(Hps, X, Y, X2, Run, Fg0, Bg0);
      X := X + Length(Run) * CHW;
      Run := '';
    End;
    Run := Run + S[K];
    Fg0 := Fg; Bg0 := Bg;
  End;
  If Run <> '' Then TextAt(Hps, X, Y, X2, Run, Fg0, Bg0);
  { lien vers le fichier souligne }
  If LS > 0 Then
  Begin
    K := X1 + 4 + (LS - 1 - Lc) * CHW;
    X := X1 + 4 + (LE - Lc) * CHW;
    If K < X1 + 4 Then K := X1 + 4;
    If X > X2 Then X := X2;
    If Sel And Active Then Fg := CLR_WHITE Else Fg := CLR_BLUE;
    If X > K Then DrawLn(Hps, K, Y + CHH - 2, X - 1, Y + CHH - 2, Fg);
  End;
  { curseur d'ecriture du programme (invite sans fin de ligne) }
  If ChBusy And (I = OutRow) And (OutCol >= Lc) And (OutCol < Lc + NC) Then
  Begin
    X := X1 + 4 + (OutCol - Lc) * CHW;
    FillR(Hps, X, Y + CHH - 3, X + CHW, Y + CHH - 1, CLR_DARKGRAY);
  End;
End;

{ une rangee d'une liste (explorateur, scripts, dependances) }
Procedure PaintListRow(Hps, W, I, X1, Y, X2 : LongInt; Active : Boolean);
Var Fg, Bg, X, Lc, P, VC : LongInt; S : String;
Begin
  Bg := CLR_WHITE; Fg := CLR_BLACK;
  If (I < ContentLines(W)) And (I = Wins[W].CY) Then
  Begin
    If Active Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
    Else Bg := CLR_PALEGRAY;
  End;
  FillR(Hps, X1, Y, X2, Y + CHH, CLR_WHITE);
  If I >= ContentLines(W) Then Exit;
  Lc := Wins[W].LeftC;
  Case Wins[W].Kind Of
    WK_TREE :
      Begin
        X := X1 + 4 + TrLevel[I] * 16 - Lc * CHW;
        If X + 16 <= X2 Then
        Begin
          If X >= X1 Then DrawIcon(Hps, TreeIcon(I), X, Y);
        End;
        X := X + 20;
        S := TrName[I];
        If TrDir[I] And (TrLevel[I] > 0) Then
        Begin
          If TrOpen[I] Then S := '- ' + S Else S := '+ ' + S;
        End;
        FillR(Hps, MaxI(X1, X - 2), Y, MinI(X2, X + Length(S) * CHW + 2), Y + CHH, Bg);
        If X >= X1 Then TextAt(Hps, X, Y, X2, S, Fg, Bg);
      End;
    WK_VARS, WK_STACK, WK_WATCH, WK_BPS :
      Begin
        S := DbgRowText(Wins[W].Kind, I, P);
        { titres Locales / Globales }
        If (Wins[W].Kind = WK_VARS) And (VrIdx[I] < 0) And (Bg = CLR_WHITE) Then
        Begin
          Bg := CLR_PALEGRAY; Fg := CLR_DARKBLUE;
        End;
        { cadres de la bibliotheque figee : en gris }
        If (Wins[W].Kind = WK_STACK) And (Bg = CLR_WHITE) And (Copy(DfFile[I], 1, 1) = '<') Then Fg := CLR_DARKGRAY;
        FillR(Hps, X1, Y, X2, Y + CHH, Bg);
        S := Copy(S, Lc + 1, 255);
        P := P - Lc;
        X := X1 + 4;
        If (P > 0) And (P < Length(S)) Then
        Begin
          TextAt(Hps, X, Y, X2, Copy(S, 1, P), Fg, Bg);
          If Bg = CLR_DARKBLUE Then VC := CLR_WHITE Else VC := CLR_DARKBLUE;
          TextAt(Hps, X + P * CHW, Y, X2, Copy(S, P + 1, 255), VC, Bg);
        End
        Else If P <= 0 Then
        Begin
          If Bg = CLR_DARKBLUE Then VC := CLR_WHITE Else VC := CLR_DARKBLUE;
          TextAt(Hps, X, Y, X2, S, VC, Bg);
        End
        Else TextAt(Hps, X, Y, X2, S, Fg, Bg);
        { pile : le cadre montre en gras (souligne) }
        If (Wins[W].Kind = WK_STACK) And (I = DbgSelFr) Then
          DrawLn(Hps, X, Y + CHH - 2, MinI(X2 - 1, X + Length(S) * CHW), Y + CHH - 2, Fg);
      End;
  End;
End;

{ boutons de la rangee sous le titre d'une fenetre de liste ou de Sortie }
Function StripCount(W : LongInt) : LongInt;
Begin
  Case Wins[W].Kind Of
    WK_OUT : StripCount := 4;
    WK_CON : StripCount := 4;
    WK_TREE : StripCount := 4;
    WK_VARS, WK_WATCH, WK_BPS : StripCount := 2;
  Else
    StripCount := 0;
  End;
End;

Procedure StripBtn(W, K : LongInt; Var Lbl : String; Var Cmd : LongInt);
Begin
  Lbl := ''; Cmd := 0;
  Case Wins[W].Kind Of
    WK_OUT :
      Case K Of
        0 : Begin Lbl := Acc('Arr^xter'); Cmd := CM_STOP; End;
        1 : Begin Lbl := 'Effacer'; Cmd := CM_OUTCLR; End;
        2 : Begin Lbl := 'Copier'; Cmd := CM_OUTCOPY; End;
        3 : Begin Lbl := 'Copier tout'; Cmd := CM_OUTCOPYALL; End;
      End;
    WK_CON :
      Case K Of
        0 : Begin Lbl := Acc('Red^emarrer'); Cmd := CM_CONRESTART; End;
        1 : Begin Lbl := Acc('Arr^xter'); Cmd := CM_STOP; End;
        2 : Begin Lbl := 'Effacer'; Cmd := CM_OUTCLR; End;
        3 : Begin Lbl := 'Copier'; Cmd := CM_OUTCOPY; End;
      End;
    WK_TREE :
      Case K Of
        0 : Begin Lbl := 'Ouvrir'; Cmd := CM_TREEOPEN; End;
        1 : Begin Lbl := Acc('Ex^ecuter'); Cmd := CM_TREERUN; End;
        2 : Begin Lbl := 'Actualiser'; Cmd := CM_TREEREF; End;
        3 : Begin Lbl := 'Fermer'; Cmd := CM_DIRCLOSE; End;
      End;
    WK_VARS :
      Case K Of
        0 : Begin Lbl := Acc('D^evelopper'); Cmd := CM_VAREXP; End;
        1 : Begin Lbl := Acc('Tout r^eduire'); Cmd := CM_VARCOLL; End;
      End;
    WK_WATCH :
      Case K Of
        0 : Begin Lbl := 'Ajouter'; Cmd := CM_DBGWATCH; End;
        1 : Begin Lbl := 'Enlever'; Cmd := CM_WATDEL; End;
      End;
    WK_BPS :
      Case K Of
        0 : Begin Lbl := Acc('Aller ^a'); Cmd := CM_BPGO; End;
        1 : Begin Lbl := 'Enlever'; Cmd := CM_BPDEL; End;
      End;
  End;
End;

{ rectangle du bouton K de la rangee (coordonnees de la zone client) }
Procedure StripRect(W, K : LongInt; Var BX1, BY1, BX2, BY2 : LongInt);
Var X, Y, Wd, Ht, I, Cmd : LongInt; L : String;
Begin
  Geo(W, X, Y, Wd, Ht);
  BX1 := X + BRD + 4;
  For I := 0 To K Do
  Begin
    StripBtn(W, I, L, Cmd);
    BX2 := BX1 + (Length(L) + 2) * CHW;
    If I < K Then BX1 := BX2 + 4;
  End;
  BY1 := Y + BRD + TTLH + 2;
  BY2 := BY1 + STRIPH - 4;
End;

{ bouton actif ? (Arreter seulement pendant un programme...) }
Function StripEnabled(W, Cmd : LongInt) : Boolean;
Begin
  Case Cmd Of
    CM_STOP : If Wins[W].Kind = WK_CON Then StripEnabled := ConBusy Else StripEnabled := RunBusy;
    CM_OUTCOPY : StripEnabled := OutSelA >= 0;
    CM_OUTCLR, CM_OUTCOPYALL : StripEnabled := OutN > 0;
    CM_TREEOPEN, CM_TREERUN : StripEnabled := TrN > 0;
    CM_TREEREF, CM_DIRCLOSE : StripEnabled := ProjDir <> '';
    CM_VAREXP : StripEnabled := VrN > 0;
    CM_VARCOLL : StripEnabled := (DOpenN > 0) And (VrN > 0);
    CM_WATDEL : StripEnabled := WaN > 0;
    CM_BPGO, CM_BPDEL : StripEnabled := BpN > 0;
  Else
    StripEnabled := True;
  End;
End;

Procedure PaintStrip(Hps, W : LongInt);
Var X, Y, Wd, Ht, K, BX1, BY1, BX2, BY2, Cmd, Fg : LongInt; L : String;
Begin
  Geo(W, X, Y, Wd, Ht);
  FillR(Hps, X + BRD, Y + BRD + TTLH, X + Wd - BRD, Y + BRD + TTLH + STRIPH, CLR_PALEGRAY);
  DrawLn(Hps, X + BRD, Y + BRD + TTLH + STRIPH - 1, X + Wd - BRD - 1, Y + BRD + TTLH + STRIPH - 1, CLR_DARKGRAY);
  For K := 0 To StripCount(W) - 1 Do
  Begin
    StripRect(W, K, BX1, BY1, BX2, BY2);
    If BX2 > X + Wd - BRD - 2 Then Break;
    StripBtn(W, K, L, Cmd);
    Bevel(Hps, BX1, BY1, BX2, BY2, True);
    If StripEnabled(W, Cmd) Then Fg := CLR_BLACK Else Fg := CLR_DARKGRAY;
    TextCenter(Hps, BX1, BY1, BX2, BY2, L, Fg, CLR_PALEGRAY);
  End;
  { etat du programme a droite de la rangee de Sortie }
  If Wins[W].Kind = WK_OUT Then
  Begin
    StripRect(W, StripCount(W) - 1, BX1, BY1, BX2, BY2);
    L := RunState;
    If BX2 + 8 + Length(L) * CHW < X + Wd - BRD - 4 Then
    Begin
      If RunBusy Then Fg := CLR_DARKGREEN Else Fg := CLR_DARKBLUE;
      TextAt(Hps, X + Wd - BRD - 6 - Length(L) * CHW, BY1 + 1, X + Wd - BRD - 2, L, Fg, CLR_PALEGRAY);
    End;
  End;
End;

{ ligne d'entree de la fenetre Sortie (texte envoye au programme) }
Procedure PaintInput(Hps, W : LongInt; Active : Boolean);
Var X, Y, Wd, Ht, Y1, FX1, FX2, N : LongInt; L, S : String;
Begin
  Geo(W, X, Y, Wd, Ht);
  Y1 := Y + Ht - BRD - INH;
  FillR(Hps, X + BRD, Y1, X + Wd - BRD, Y + Ht - BRD, CLR_PALEGRAY);
  If Wins[W].Kind = WK_CON Then L := '>>>' Else L := Acc('Entr^ee :');
  TextAt(Hps, X + BRD + 4, Y1 + 3, X + Wd, L, CLR_BLACK, CLR_PALEGRAY);
  FX1 := X + BRD + 8 + Length(L) * CHW + 4;
  FX2 := X + Wd - BRD - 4;
  If FX2 <= FX1 + 16 Then Exit;
  Bevel(Hps, FX1 - 1, Y1 + 2, FX2 + 1, Y + Ht - BRD - 1, False);
  FillR(Hps, FX1, Y1 + 3, FX2, Y + Ht - BRD - 2, CLR_WHITE);
  N := (FX2 - FX1 - 6) Div CHW;
  S := InTxt;
  If Length(S) > N Then S := Copy(S, Length(S) - N + 1, 255);
  If (S = '') And Not Active Then
  Begin
    If ChBusy And (CurCh = 1) Then L := Acc('(instruction Python puis Entr^ee)')
    Else If ChBusy Then L := Acc('(ligne envoy^ee au programme par Entr^ee)')
    Else If CurCh = 1 Then L := Acc('(Entr^ee : d^emarrer la console Python)')
    Else L := Acc('(commande : python, conda, dir... puis Entr^ee)');
    TextAt(Hps, FX1 + 2, Y1 + 3, FX2, L, CLR_DARKGRAY, CLR_WHITE);
  End
  Else TextAt(Hps, FX1 + 2, Y1 + 3, FX2, S, CLR_BLACK, CLR_WHITE);
  If Active Then
    FillR(Hps, FX1 + 2 + Length(S) * CHW, Y1 + 4, FX1 + 4 + Length(S) * CHW, Y + Ht - BRD - 3, CLR_BLACK);
End;

Procedure PaintText(Hps, W : LongInt; Active : Boolean);
Var X1, Y1, X2, Y2, R, K, I, X : LongInt; S : String;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  R := (Y2 - Y1 + CHH - 1) Div CHH;
  { en-tete des colonnes d'une liste }
  S := ListHdr(W);
  If S <> '' Then
  Begin
    FillR(Hps, X1, Y1 - CHH - 2, X2 + SBW, Y1, CLR_PALEGRAY);
    TextAt(Hps, X1 + 2, Y1 - CHH - 1, X2, Copy(S, Wins[W].LeftC + 1, 255), CLR_DARKBLUE, CLR_PALEGRAY);
    DrawLn(Hps, X1, Y1 - 1, X2 + SBW - 1, Y1 - 1, CLR_DARKGRAY);
  End;
  If Wins[W].Kind = WK_EDIT Then
  Begin
    If Active Then FindMatch(W) Else MatchW := -1;
  End;
  For K := 0 To R - 1 Do
  Begin
    I := Wins[W].TopL + K;
    If Y1 + (K + 1) * CHH > Y2 Then
    Begin
      If Wins[W].Kind = WK_EDIT Then X := ThemeBg[Theme] Else X := CLR_WHITE;
      FillR(Hps, X1, Y1 + K * CHH, X2, Y2, X);
      Break;
    End;
    Case Wins[W].Kind Of
      WK_EDIT : PaintLine(Hps, W, I, X1, Y1 + K * CHH, X2, Active);
      WK_OUT, WK_CON : PaintOutLine(Hps, W, I, X1, Y1 + K * CHH, X2, Active);
    Else
      PaintListRow(Hps, W, I, X1, Y1 + K * CHH, X2, Active);
    End;
  End;
  { liste vide : explication }
  If (ContentLines(W) = 0) And (Wins[W].Kind <> WK_EDIT) Then
  Begin
    Case Wins[W].Kind Of
      WK_OUT : S := Acc('La sortie des programmes Python (print, erreurs) s''affiche ici.');
      WK_CON : S := Acc('Console Python : Entr^ee pour la d^emarrer.');
      WK_TREE : S := Acc('Aucun dossier : Fichier, Ouvrir un dossier...');
      WK_VARS : If DbgStopped Then S := Acc('(aucune variable dans ce cadre)')
                Else If DbgSess Then S := Acc('(programme en cours)') Else S := Acc('F7 ou F8 : d^emarrer pas ^a pas.');
      WK_STACK : If DbgSess Then S := Acc('(programme en cours)') Else S := Acc('(aucun programme arr^xt^e)');
      WK_WATCH : S := Acc('Ctrl+W : ajouter un espion.');
      WK_BPS : S := Acc('F9 : point d''arr^xt sur la ligne.');
    End;
    TextAt(Hps, X1 + 6, Y1 + 4, X2, S, CLR_DARKGRAY, CLR_WHITE);
  End;
End;

{ position (0..Len) et taille du curseur d'une barre de defilement }
Procedure ThumbOf(Len, Total, Vis, Pos : LongInt; Var TPos, TSize : LongInt);
Begin
  If Total <= Vis Then
  Begin
    TPos := 0; TSize := Len;
    Exit;
  End;
  TSize := MaxI(12, (Len * Vis) Div Total);
  If TSize > Len Then TSize := Len;
  TPos := ((Len - TSize) * Pos) Div MaxI(1, Total - Vis);
  If TPos > Len - TSize Then TPos := Len - TSize;
  If TPos < 0 Then TPos := 0;
End;

Procedure PaintButton(Hps, X1, Y1, X2, Y2 : LongInt);
Begin
  FillR(Hps, X1, Y1, X2, Y2, CLR_PALEGRAY);
  Bevel(Hps, X1, Y1, X2, Y2, True);
End;

{ largeur logique (colonnes) d'une fenetre, pour la barre horizontale }
Function WideCols(W : LongInt) : LongInt;
Begin
  If Wins[W].Kind = WK_EDIT Then WideCols := MAXLEN + 1
  Else If IsOut(W) Then WideCols := OUTLEN + 1
  Else WideCols := 160;
End;

Procedure PaintScrollBars(Hps, W : LongInt);
Var X1, Y1, X2, Y2, L, TP, TS : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  If ListHdr(W) <> '' Then Y1 := Y1 - CHH - 2;
  { verticale }
  FillR(Hps, X2, Y1, X2 + SBW, Y2, CLR_PALEGRAY);
  DrawLn(Hps, X2, Y1, X2, Y2 - 1, CLR_DARKGRAY);
  PaintButton(Hps, X2, Y1, X2 + SBW, Y1 + SBW); Arrow(Hps, X2, Y1, X2 + SBW, Y1 + SBW, 0);
  PaintButton(Hps, X2, Y2 - SBW, X2 + SBW, Y2); Arrow(Hps, X2, Y2 - SBW, X2 + SBW, Y2, 1);
  L := Y2 - Y1 - 2 * SBW;
  If L > 4 Then
  Begin
    ThumbOf(L, ContentLines(W), Rows(W), Wins[W].TopL, TP, TS);
    PaintButton(Hps, X2, Y1 + SBW + TP, X2 + SBW, Y1 + SBW + TP + TS);
  End;
  { horizontale }
  FillR(Hps, X1, Y2, X2, Y2 + SBW, CLR_PALEGRAY);
  DrawLn(Hps, X1, Y2, X2 - 1, Y2, CLR_DARKGRAY);
  PaintButton(Hps, X1, Y2, X1 + SBW, Y2 + SBW); Arrow(Hps, X1, Y2, X1 + SBW, Y2 + SBW, 2);
  PaintButton(Hps, X2 - SBW, Y2, X2, Y2 + SBW); Arrow(Hps, X2 - SBW, Y2, X2, Y2 + SBW, 3);
  L := X2 - X1 - 2 * SBW;
  If L > 4 Then
  Begin
    ThumbOf(L, WideCols(W), Cols(W), Wins[W].LeftC, TP, TS);
    PaintButton(Hps, X1 + SBW + TP, Y2, X1 + SBW + TP + TS, Y2 + SBW);
  End;
  { coin de redimensionnement }
  FillR(Hps, X2, Y2, X2 + SBW, Y2 + SBW, CLR_PALEGRAY);
  DrawLn(Hps, X2 + 4, Y2 + SBW - 2, X2 + SBW - 2, Y2 + 4, CLR_DARKGRAY);
  DrawLn(Hps, X2 + 8, Y2 + SBW - 2, X2 + SBW - 2, Y2 + 8, CLR_DARKGRAY);
  DrawLn(Hps, X2 + 12, Y2 + SBW - 2, X2 + SBW - 2, Y2 + 12, CLR_DARKGRAY);
End;

Procedure PaintFrame(Hps, W : LongInt; Active : Boolean);
Var X, Y, Wd, Ht, Tb, Tf, B, K : LongInt; T : String;
Begin
  Geo(W, X, Y, Wd, Ht);
  { bordure en relief }
  FillR(Hps, X, Y, X + Wd, Y + BRD, CLR_PALEGRAY);
  FillR(Hps, X, Y + Ht - BRD, X + Wd, Y + Ht, CLR_PALEGRAY);
  FillR(Hps, X, Y, X + BRD, Y + Ht, CLR_PALEGRAY);
  FillR(Hps, X + Wd - BRD, Y, X + Wd, Y + Ht, CLR_PALEGRAY);
  Bevel(Hps, X, Y, X + Wd, Y + Ht, True);
  DrawLn(Hps, X + BRD - 1, Y + BRD - 1, X + Wd - BRD, Y + BRD - 1, CLR_DARKGRAY);
  { barre de titre aux couleurs du systeme }
  If Active Then Begin Tb := SYSCLR_ACTIVETITLE; Tf := SYSCLR_ACTIVETITLETEXT; End
  Else Begin Tb := SYSCLR_INACTIVETITLE; Tf := SYSCLR_INACTIVETITLETEXT; End;
  FillR(Hps, X + BRD, Y + BRD, X + Wd - BRD, Y + BRD + TTLH, Tb);
  B := TTLH - 4;
  { case de fermeture (menu systeme) a gauche }
  PaintButton(Hps, X + BRD + 2, Y + BRD + 2, X + BRD + 2 + B, Y + BRD + 2 + B);
  FillR(Hps, X + BRD + 5, Y + BRD + 1 + B Div 2, X + BRD + B - 1, Y + BRD + 3 + B Div 2, CLR_BLACK);
  { case d'agrandissement a droite }
  PaintButton(Hps, X + Wd - BRD - 2 - B, Y + BRD + 2, X + Wd - BRD - 2, Y + BRD + 2 + B);
  K := X + Wd - BRD - 2 - B;
  If Wins[W].Max Then
  Begin
    { restaurer : deux petites fenetres }
    DrawLn(Hps, K + 6, Y + BRD + 5, K + B - 4, Y + BRD + 5, CLR_BLACK);
    DrawLn(Hps, K + B - 4, Y + BRD + 5, K + B - 4, Y + BRD + B - 7, CLR_BLACK);
    FillR(Hps, K + 4, Y + BRD + 8, K + B - 6, Y + BRD + 10, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + 8, K + 4, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + B - 7, Y + BRD + 8, K + B - 7, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + B - 2, K + B - 7, Y + BRD + B - 2, CLR_BLACK);
  End
  Else
  Begin
    FillR(Hps, K + 4, Y + BRD + 6, K + B - 4, Y + BRD + 8, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + 6, K + 4, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + B - 5, Y + BRD + 6, K + B - 5, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + B - 2, K + B - 5, Y + BRD + B - 2, CLR_BLACK);
  End;
  { titre : numero et nom }
  Wins[W].ShownMod := Wins[W].Modified;
  T := IStr(Wins[W].Num) + ' - ' + WinTitle(W);
  If Wins[W].ReadOnly And (Wins[W].Kind = WK_EDIT) Then T := T + ' (lecture seule)';
  TextCenter(Hps, X + BRD + B + 6, Y + BRD, X + Wd - BRD - B - 6, Y + BRD + TTLH, T, Tf, Tb);
End;

Procedure PaintWin(Hps, W : LongInt; Active : Boolean);
Begin
  SelChan(ChanOf(W));
  { Sortie qui suit la fin : derniere ligne en bas (apres une taille) }
  If IsOut(W) And OutFollow Then Wins[W].TopL := MaxI(0, OutN - Rows(W));
  PaintFrame(Hps, W, Active);
  If HasStrip(W) Then PaintStrip(Hps, W);
  PaintText(Hps, W, Active);
  PaintScrollBars(Hps, W);
  If IsOut(W) Then PaintInput(Hps, W, Active);
  SelChan(0);
End;

{ position du bouton K de la barre d'outils (X), -1 pour un separateur }
Function TbX(K : LongInt) : LongInt;
Var I, X : LongInt;
Begin
  X := 4;
  For I := 0 To K - 1 Do
    If TbCmd[I] = 0 Then X := X + TbSepW Else X := X + TbBtnW + 2;
  TbX := X;
End;

Function TbHit(X, Y : LongInt) : LongInt;
Var K, Bx : LongInt;
Begin
  TbHit := -1;
  If Not ShowTool Or (Y < 3) Or (Y >= 3 + TbBtnH) Then Exit;
  For K := 0 To NTB - 1 Do
    If TbCmd[K] <> 0 Then
    Begin
      Bx := TbX(K);
      If (X >= Bx) And (X < Bx + TbBtnW) Then
      Begin
        TbHit := K;
        Exit;
      End;
    End;
End;

Function TbHint(K : LongInt) : String;
Begin
  Case TbCmd[K] Of
    CM_NEW : TbHint := 'Nouveau fichier Python (Ctrl+N)';
    CM_OPEN : TbHint := 'Ouvrir un fichier (Ctrl+O)';
    CM_SAVE : TbHint := 'Enregistrer (Ctrl+S)';
    CM_CUT : TbHint := Acc('Couper la s^election (Ctrl+X)');
    CM_COPY : TbHint := Acc('Copier la s^election (Ctrl+C)');
    CM_PASTE : TbHint := 'Coller (Ctrl+V)';
    CM_UNDO : TbHint := 'Annuler (Ctrl+Z)';
    CM_REDO : TbHint := Acc('R^etablir (Ctrl+Y)');
    CM_FIND : TbHint := 'Rechercher (Ctrl+F)';
    CM_RUNFILE : TbHint := Acc('Ex^ecuter le fichier : python fichier.py (F5 ; sous le d^ebogueur s''il y a un point d''arr^xt)');
    CM_CHECK : TbHint := Acc('V^erifier la syntaxe : python -m py_compile (Ctrl+F9)');
    CM_STOP : TbHint := Acc('Arr^xter le programme (Maj+F5)');
    CM_CONSOLE : TbHint := 'Console Python (F11)';
    CM_VOUT : TbHint := Acc('Fen^xtre Sortie (F12)');
    CM_ZCONDA : TbHint := 'ZeroConda : environnements et paquets';
    CM_DBGSTART : TbHint := Acc('D^eboguer : d^emarrer ou continuer jusqu''au point d''arr^xt (Maj+F7, F5)');
    CM_DBGINTO : TbHint := Acc('Pas ^a pas d^etaill^e : entrer dans les fonctions (F7)');
    CM_DBGOVER : TbHint := Acc('Pas ^a pas principal : ligne suivante (F8)');
    CM_DBGOUT : TbHint := Acc('Sortir de la fonction (Maj+F8)');
    CM_DBGBP : TbHint := Acc('Point d''arr^xt sur la ligne du curseur (F9)');
  Else
    TbHint := '';
  End;
End;

Procedure PaintToolbar(Hps : LongInt);
Var K, X, I : LongInt; S : String;
Begin
  If Not ShowTool Then Exit;
  FillR(Hps, 0, 0, CW, TBH, CLR_PALEGRAY);
  DrawLn(Hps, 0, TBH - 1, CW - 1, TBH - 1, CLR_DARKGRAY);
  DrawLn(Hps, 0, 0, CW - 1, 0, CLR_WHITE);
  For K := 0 To NTB - 1 Do
  Begin
    X := TbX(K);
    If TbCmd[K] = 0 Then
    Begin
      DrawLn(Hps, X + 3, 4, X + 3, TBH - 5, CLR_DARKGRAY);
      DrawLn(Hps, X + 4, 4, X + 4, TBH - 5, CLR_WHITE);
      Continue;
    End;
    Bevel(Hps, X, 3, X + TbBtnW, 3 + TbBtnH, True);
    I := TbIco[K];
    If (TbCmd[K] = CM_STOP) And Not (RunBusy Or ConBusy) Then
      FillR(Hps, X + 8, 10, X + 16, 3 + TbBtnH - 7, CLR_DARKGRAY)
    Else
    Begin
      DrawIcon(Hps, I, X + 4, 6);
      { debogueur : boutons sans effet dans l'etat present, hachures grises }
      If ((TbCmd[K] = CM_DBGOUT) And Not DbgStopped) Or
         (((TbCmd[K] = CM_DBGSTART) Or (TbCmd[K] = CM_DBGINTO) Or (TbCmd[K] = CM_DBGOVER)) And DbgSess And Not DbgStopped) Then
        For I := 0 To 7 Do DrawLn(Hps, X + 4 + I * 2, 6, X + 4 + I * 2, 21, CLR_PALEGRAY);
    End;
  End;
  { dossier ouvert a droite de la barre }
  If ProjDir <> '' Then
  Begin
    S := NameOf(Copy(ProjDir, 1, Length(ProjDir) - 1));
    X := TbX(NTB) + 8;
    If (CW - X - 8) Div CHW > 4 Then
    Begin
      If Length(S) > (CW - X - 8) Div CHW Then S := Copy(S, 1, (CW - X - 8) Div CHW - 1) + '>';
      TextAt(Hps, CW - 4 - Length(S) * CHW, 6, CW - 4, S, CLR_DARKBLUE, CLR_PALEGRAY);
    End;
  End;
End;

Procedure PaintStatus(Hps : LongInt);
Var Y, W, X, R : LongInt; S : String;
Begin
  If Not ShowStatus Then Exit;
  Y := WorkH;
  FillR(Hps, 0, Y, CW, CH, CLR_PALEGRAY);
  DrawLn(Hps, 0, Y, CW - 1, Y, CLR_WHITE);
  W := ActEdit;
  R := CW - 4;
  { champs de droite : etat du programme, fins de ligne, codage, insertion,
    ligne:colonne }
  S := RunState;
  X := R - 11 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  If RunBusy Then TextAt(Hps, X + 4, Y + 4, R, S, CLR_DARKGREEN, CLR_PALEGRAY)
  Else TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If W >= 0 Then S := EolName(Wins[W].Eol) Else S := '';
  X := R - 4 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If W >= 0 Then S := EncName(Wins[W].Enc) Else S := '';
  X := R - 9 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If InsMode Then S := 'Ins' Else S := 'Refr';
  X := R - 4 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If W >= 0 Then S := IStr(Wins[W].CY + 1) + ':' + IStr(Wins[W].CX + 1) Else S := '';
  X := R - 8 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  { message ou rappel des touches }
  If StatusMsg <> '' Then S := StatusMsg
  Else If RunBusy Then S := Acc('Maj+F5 : arr^xter')
  Else S := Acc('F5 Ex^ecuter  F11 Console  F1 Aide');
  If Length(S) > (X - 14) Div CHW Then
  Begin
    If StatusMsg = '' Then S := 'F1 Aide' Else S := Copy(S, 1, MaxI(1, (X - 14) Div CHW - 1)) + '>';
  End;
  Bevel(Hps, 4, Y + 3, X - 4, CH - 2, False);
  TextAt(Hps, 8, Y + 4, X - 6, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure UpdateTitle; Forward;

Procedure PaintAll(H : LongInt);
Var Hps, K, W, X1, Y1, X2, Y2 : LongInt; Rc : Array[0..3] Of LongInt; Only : Boolean;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := 0; Rc[3] := 0;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  { seulement la zone de texte de la fenetre active a mettre a jour ? }
  W := TopWin;
  Only := False;
  If W >= 0 Then
  Begin
    TextArea(W, X1, Y1, X2, Y2);
    Only := (Rc[2] > Rc[0]) And (Rc[0] >= X1) And (Rc[2] <= X2) And (CH - Rc[3] >= Y1) And (CH - Rc[1] <= Y2);
  End;
  If Only Then PaintText(Hps, W, True)
  Else If (Rc[2] > Rc[0]) And (CH - Rc[3] >= WorkH) Then PaintStatus(Hps)
  Else If (Rc[2] > Rc[0]) And ShowTool And (CH - Rc[1] <= TBH) Then PaintToolbar(Hps)
  Else
  Begin
    PaintToolbar(Hps);
    FillR(Hps, 0, WorkTop, CW, WorkH, CLR_DARKGRAY);
    For K := 0 To NZ - 1 Do PaintWin(Hps, ZOrd[K], K = NZ - 1);
    If NZ = 0 Then
    Begin
      TextCenter(Hps, 0, WorkTop, CW, WorkH - 20, Acc('Fichier, Ouvrir un dossier... : l''explorateur des sources'),
                 CLR_PALEGRAY, CLR_DARKGRAY);
      TextCenter(Hps, 0, WorkTop + 20, CW, WorkH, 'Fichier, Nouveau (Ctrl+N) ou Ouvrir (Ctrl+O) : un source Python',
                 CLR_PALEGRAY, CLR_DARKGRAY);
    End;
    PaintStatus(Hps);
  End;
  Dummy := WinEndPaint(Hps);
  UpdateTitle;
End;

{ ==================================================================== }
{ Invalidation                                                          }
{ ==================================================================== }

Procedure InvRect(X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If TestMode Then Exit;
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

Procedure Redraw;
Begin
  If TestMode Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure RedrawStatus;
Begin
  If ShowStatus Then InvRect(0, WorkH, CW, CH);
End;

Procedure RedrawToolbar;
Begin
  If ShowTool Then InvRect(0, 0, CW, TBH);
End;

{ texte de la fenetre active seulement (frappe) ; barre d'etat a part }
Procedure RedrawText(W : LongInt);
Var X1, Y1, X2, Y2 : LongInt;
Begin
  If (W <> TopWin) Or (Wins[W].ShownMod <> Wins[W].Modified) Then
  Begin
    Redraw;
    Exit;
  End;
  TextArea(W, X1, Y1, X2, Y2);
  InvRect(X1, Y1, X2, Y2);
  RedrawStatus;
End;

{ fenetre entiere (cadre compris) }
Procedure RedrawWin(W : LongInt);
Var X, Y, Wd, Ht : LongInt;
Begin
  If (W < 0) Or Not Wins[W].Used Then Exit;
  If W <> TopWin Then
  Begin
    Redraw;
    Exit;
  End;
  Geo(W, X, Y, Wd, Ht);
  InvRect(X, Y, X + Wd, Y + Ht);
End;

{ titre de la fenetre principale : "Python Developer - BONJOUR.PY [dossier]" }
Procedure UpdateTitle;
Var W : LongInt; T : String;
Begin
  If TestMode Or (Frame = 0) Then Exit;
  W := SrcWin;
  T := PRODUCT;
  If W >= 0 Then
  Begin
    If Wins[W].Caption <> '' Then T := T + ' - ' + Wins[W].Caption
    Else If Wins[W].FileName <> '' Then T := T + ' - ' + NameOf(Wins[W].FileName)
    Else T := T + ' - SANSNOM' + IStr(Wins[W].Untitled) + UntExt(W);
  End;
  If ProjDir <> '' Then
  Begin
    T := T + ' [' + NameOf(Copy(ProjDir, 1, Length(ProjDir) - 1)) + ']';
  End;
  If T <> ShownTitle Then
  Begin
    ShownTitle := T;
    Dummy := WinSetWindowText(Frame, Z(T));
  End;
End;

{ ==================================================================== }
{ Fenetres : creation, activation, disposition                          }
{ ==================================================================== }

Procedure ZRemove(W : LongInt);
Var K, J : LongInt;
Begin
  J := 0;
  For K := 0 To NZ - 1 Do
    If ZOrd[K] <> W Then
    Begin
      ZOrd[J] := ZOrd[K];
      Inc(J);
    End;
  NZ := J;
End;

Procedure Activate(W : LongInt);
Begin
  If (W < 0) Or Not Wins[W].Used Then Exit;
  ZRemove(W);
  ZOrd[NZ] := W;
  Inc(NZ);
  Redraw;
End;

Function FreeWin : LongInt;
Var K : LongInt;
Begin
  FreeWin := -1;
  For K := 0 To MAXWIN - 1 Do
    If Not Wins[K].Used Then
    Begin
      FreeWin := K;
      Exit;
    End;
End;

Function WinOpen(W : LongInt) : Boolean;
Begin
  WinOpen := (W >= 0) And Wins[W].Used;
End;

{ zone laissee aux sources : a droite de l'explorateur range a gauche,
  au-dessus de la Sortie rangee en bas }
{ bord gauche de la colonne des fenetres du debogueur (0 : aucune) }
Function DbgColX : LongInt;
Var K, W : LongInt;
Begin
  DbgColX := 0;
  For K := 0 To 2 Do
  Begin
    Case K Of
      0 : W := VarWin;
      1 : W := StkWin;
    Else W := WatWin;
    End;
    If WinOpen(W) And Not Wins[W].Max And (Wins[W].X > CW Div 2) Then
    Begin
      DbgColX := Wins[W].X;
      Exit;
    End;
  End;
End;

Procedure EditArea(Var AX, AY, AW, AH : LongInt);
Var K : LongInt;
Begin
  AX := 0; AY := 0; AW := CW; AH := AreaH;
  If WinOpen(TreeWin) And Not Wins[TreeWin].Max And (Wins[TreeWin].X < 8) And (Wins[TreeWin].W < CW Div 2) Then
    AX := Wins[TreeWin].X + Wins[TreeWin].W;
  If WinOpen(OutWin) And Not Wins[OutWin].Max And (Wins[OutWin].Y > AreaH Div 3) Then
    AH := Wins[OutWin].Y;
  If WinOpen(ConWin) And Not Wins[ConWin].Max And (Wins[ConWin].Y > AreaH Div 3) And (Wins[ConWin].Y < AH) Then
    AH := Wins[ConWin].Y;
  If WinOpen(BpWin) And Not Wins[BpWin].Max And (Wins[BpWin].Y > AreaH Div 3) And (Wins[BpWin].Y < AH) Then
    AH := Wins[BpWin].Y;
  AW := CW - AX;
  { colonne du debogueur a droite (demande 227) }
  K := DbgColX;
  If (K > 0) And (K > AX) Then AW := K - AX;
  If AW < 200 Then Begin AX := 0; AW := CW; End;
  If AH < 120 Then AH := AreaH;
End;

{ position par defaut d'une nouvelle fenetre d'edition (en cascade dans la
  zone des sources) }
Procedure PlaceNew(W : LongInt);
Var N, K, J, AX, AY, AW, AH : LongInt;
Begin
  EditArea(AX, AY, AW, AH);
  N := 0;
  For K := NZ - 1 DownTo 0 Do
  Begin
    J := ZOrd[K];
    If (J <> W) And Wins[J].Used And (Wins[J].Kind = WK_EDIT) And Not Wins[J].Max Then
    Begin
      If (Wins[J].X >= AX) And ((Wins[J].X - AX) Mod 20 = 0) And ((Wins[J].X - AX) Div 20 < 5) Then
        N := ((Wins[J].X - AX) Div 20 + 1) Mod 5;
      Break;
    End;
  End;
  Wins[W].X := AX + N * 20;
  Wins[W].Y := AY + N * 20;
  Wins[W].W := MaxI(220, AW - MaxI(1, N) * 20);
  Wins[W].H := MaxI(140, AH - MaxI(1, N) * 20);
  { premiere source : toute la zone des sources }
  J := 0;
  For K := 0 To MAXWIN - 1 Do
    If (K <> W) And Wins[K].Used And (Wins[K].Kind = WK_EDIT) Then Inc(J);
  If J = 0 Then
  Begin
    Wins[W].X := AX; Wins[W].Y := AY; Wins[W].W := AW; Wins[W].H := AH;
  End;
  If Wins[W].X + Wins[W].W > CW Then Wins[W].W := MaxI(120, CW - Wins[W].X);
  If Wins[W].Y + Wins[W].H > AreaH Then Wins[W].H := MaxI(100, AreaH - Wins[W].Y);
  Wins[W].Max := False;
End;

Procedure UpdateWinMenu; Forward;

Function NewWin(Kind : LongInt) : LongInt;
Var W : LongInt;
Begin
  NewWin := -1;
  W := FreeWin;
  If W < 0 Then
  Begin
    ShowMsg(Acc('Trop de fen^xtres ouvertes : fermez-en une.'), PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  FillChar(Wins[W], SizeOf(TWin), 0);
  Wins[W].Used := True;
  Wins[W].Kind := Kind;
  Wins[W].FileName := '';
  Wins[W].Caption := '';
  Wins[W].RoWhy := '';
  Wins[W].UTypeLine := -1;
  Wins[W].Lang := LG_PY;
  Wins[W].Enc := EN_UTF8;
  Wins[W].Eol := EL_LF;
  Wins[W].FinalEol := True;
  Inc(WinSeq);
  Wins[W].Num := WinSeq;
  PlaceNew(W);
  NewWin := W;
End;

{ fenetre d'edition vide (sans ligne) de capacite C }
Function NewFilledDoc(C : LongInt) : LongInt;
Var W : LongInt;
Begin
  NewFilledDoc := -1;
  W := NewWin(WK_EDIT);
  If W < 0 Then Exit;
  If Not DocInit(W, C) Then
  Begin
    Wins[W].Used := False;
    ShowMsg(Acc('M^emoire insuffisante.'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  NewFilledDoc := W;
End;

{ document vide sans nom (Python) }
Function NewDoc : LongInt;
Var W : LongInt;
Begin
  NewDoc := -1;
  W := NewFilledDoc(512);
  If W < 0 Then Exit;
  UndoOff := True;
  If DocIns(W, 0, '') Then ;
  UndoOff := False;
  Wins[W].Modified := False;
  Inc(UntitledSeq);
  Wins[W].Untitled := UntitledSeq;
  Wins[W].Lang := LG_PY;
  UntExtA[W] := '';
  Activate(W);
  UpdateWinMenu;
  NewDoc := W;
End;

Function FindDoc(N : String) : LongInt;
Var K : LongInt;
Begin
  FindDoc := -1;
  N := FullPath(N);
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And SamePath(Wins[K].FileName, N) Then
    Begin
      FindDoc := K;
      Exit;
    End;
End;

{ ==================================================================== }
{ Fichiers : UTF-8 (avec ou sans BOM) ou CP850, LF ou CR LF             }
{ ==================================================================== }
{ Le texte est garde en CP850 dans l'editeur (police du systeme). A
  l'ouverture, un fichier UTF-8 valide est decode ; un fichier qui n'est
  pas de l'UTF-8 valide est lu tel quel (CP850). Un caractere absent de la
  page 850, ou une ligne de plus de 250 caracteres, mettent la fenetre en
  lecture seule : l'enregistrer perdrait des donnees. A l'enregistrement,
  le texte est recode dans l'encodage du fichier, avec ses fins de ligne
  (LF par defaut, comme les sources de Python ; CR LF si le fichier en avait). }

Var
  RdF, WrF : File;
  RdBuf, WrBuf : Array[0..32767] Of Byte;
  RdPos, RdLen, WrLen : LongInt;
  RdEnd, WrOk : Boolean;

Function ROpen(N : String) : Boolean;
Begin
  Assign(RdF, N);
  {$I-} Reset(RdF, 1); {$I+}
  ROpen := IOResult = 0;
  RdPos := 0; RdLen := 0; RdEnd := False;
End;

Procedure RFill;
Var Got : LongInt;
Begin
  RdPos := 0; RdLen := 0;
  If RdEnd Then Exit;
  Got := 0;
  {$I-} BlockRead(RdF, RdBuf, SizeOf(RdBuf), Got); {$I+}
  If (IOResult <> 0) Or (Got <= 0) Then
  Begin
    RdEnd := True;
    Got := 0;
  End;
  RdLen := Got;
End;

{ octet suivant (-1 a la fin) }
Function RByte : LongInt;
Begin
  If RdPos >= RdLen Then
  Begin
    RFill;
    If RdLen = 0 Then
    Begin
      RByte := -1;
      Exit;
    End;
  End;
  RByte := RdBuf[RdPos];
  Inc(RdPos);
End;

{ octet suivant sans l'avancer }
Function RPeek : LongInt;
Begin
  If RdPos >= RdLen Then RFill;
  If RdLen = 0 Then RPeek := -1 Else RPeek := RdBuf[RdPos];
End;

Procedure RClose;
Begin
  Close(RdF);
  If IOResult <> 0 Then ;
End;

{ ligne brute suivante (octets, sans la fin de ligne) ; faux a la fin }
Function RLine(Var S : String) : Boolean;
Var C : LongInt; Any : Boolean;
Begin
  S := '';
  Any := False;
  RLine := False;
  Repeat
    C := RByte;
    If C < 0 Then
    Begin
      RLine := Any;
      Exit;
    End;
    Any := True;
    If C = 10 Then Break;
    If C = 13 Then
    Begin
      If RPeek = 10 Then C := RByte;
      Break;
    End;
    If Length(S) < 255 Then S := S + Chr(C);
  Until False;
  RLine := True;
End;

Function WOpen(N : String) : Boolean;
Begin
  Assign(WrF, N);
  {$I-} Rewrite(WrF, 1); {$I+}
  WOpen := IOResult = 0;
  WrLen := 0;
  WrOk := True;
End;

Procedure WFlush;
Var Put : LongInt;
Begin
  If WrLen = 0 Then Exit;
  Put := 0;
  {$I-} BlockWrite(WrF, WrBuf, WrLen, Put); {$I+}
  If (IOResult <> 0) Or (Put <> WrLen) Then WrOk := False;
  WrLen := 0;
End;

Procedure WByte(B : LongInt);
Begin
  If WrLen >= SizeOf(WrBuf) Then WFlush;
  WrBuf[WrLen] := B;
  Inc(WrLen);
End;

{ chaine d'octets telle quelle }
Procedure WRaw(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WByte(Ord(S[K]));
End;

{ chaine CP850 dans l'encodage E }
Procedure WText(Const S : String; E : LongInt);
Var K : LongInt;
Begin
  If E = EN_850 Then WRaw(S)
  Else
    For K := 1 To Length(S) Do
      If Ord(S[K]) < 128 Then WByte(Ord(S[K])) Else WRaw(Cp850ToU8(S[K]));
End;

Procedure WEol(E : LongInt);
Begin
  If E = EL_CRLF Then WByte(13);
  WByte(10);
End;

Function WClose : Boolean;
Begin
  WFlush;
  {$I-} Close(WrF); {$I+}
  WClose := WrOk And (IOResult = 0);
End;

{ tabulations -> espaces (taquets toutes les TabSz colonnes) }
Function ExpandTabs(S : String) : String;
Var R : String; K : LongInt;
Begin
  If Pos(#9, S) = 0 Then
  Begin
    ExpandTabs := S;
    Exit;
  End;
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = #9 Then
    Begin
      Repeat
        R := R + ' ';
      Until (Length(R) Mod TabSz = 0) Or (Length(R) >= 255);
    End
    Else If Length(R) < 255 Then R := R + S[K];
  ExpandTabs := R;
End;

{ retrait en espaces -> tabulations (option Outils, Options) }
Function IndentToTabs(S : String) : String;
Var N, T : LongInt;
Begin
  N := IndentOf(S);
  If (N < TabSz) Or (Trim(S) = '') Then
  Begin
    IndentToTabs := S;
    Exit;
  End;
  T := N Div TabSz;
  IndentToTabs := Copy(#9#9#9#9#9#9#9#9#9#9#9#9#9#9#9#9#9#9#9#9, 1, MinI(T, 20)) +
                  Spaces(N - MinI(T, 20) * TabSz) + Copy(S, N + 1, 255);
End;

{ premier passage : UTF-8 valide ? BOM ? fins de ligne ? }
Procedure ScanFile(Var Utf, Bom, Crlf, Final : Boolean);
Var C, Need, N, Lf, Cr, Last : LongInt;
Begin
  Utf := True; Bom := False; Crlf := False; Final := False;
  Need := 0; N := 0; Lf := 0; Cr := 0; Last := -1;
  Repeat
    C := RByte;
    If C < 0 Then Break;
    If (N = 0) And (C = $EF) Then
      If (RdPos + 1 < RdLen) And (RdBuf[RdPos] = $BB) And (RdBuf[RdPos + 1] = $BF) Then Bom := True;
    Inc(N);
    If C = 10 Then
    Begin
      If Last = 13 Then Inc(Cr) Else Inc(Lf);
    End;
    If Need > 0 Then
    Begin
      If (C And $C0) <> $80 Then Utf := False;
      Dec(Need);
    End
    Else If C >= $80 Then
    Begin
      If (C And $E0) = $C0 Then Need := 1
      Else If (C And $F0) = $E0 Then Need := 2
      Else If (C And $F8) = $F0 Then Need := 3
      Else Utf := False;
    End;
    Last := C;
  Until False;
  If Need > 0 Then Utf := False;
  Crlf := Cr > Lf;
  Final := (Last = 10) Or (Last = 13);
End;

{ ligne suivante decodee en CP850 (UTF-8 si Utf) ; Lost : caractere
  absent de la page 850 ; Long : ligne de plus de MAXLEN caracteres }
Function RTextLine(Var S : String; Utf : Boolean; Var Lost, Long : Boolean) : Boolean;
Var C, U, N, J, K : LongInt; Any : Boolean;
Begin
  S := '';
  Any := False;
  RTextLine := False;
  Repeat
    C := RByte;
    If C < 0 Then
    Begin
      RTextLine := Any;
      Exit;
    End;
    Any := True;
    If C = 10 Then Break;
    If C = 13 Then
    Begin
      If RPeek = 10 Then C := RByte;
      Break;
    End;
    If Utf And (C >= $80) Then
    Begin
      N := 0; U := 0;
      If (C And $E0) = $C0 Then Begin N := 1; U := C And $1F; End
      Else If (C And $F0) = $E0 Then Begin N := 2; U := C And $0F; End
      Else If (C And $F8) = $F0 Then Begin N := 3; U := C And $07; End;
      For J := 1 To N Do
      Begin
        K := RByte;
        If K < 0 Then K := $80;
        U := (U Shl 6) Or (K And $3F);
      End;
      C := UniTo850(U);
      If C < 0 Then
      Begin
        Lost := True;
        C := Ord('?');
      End;
    End;
    If C = 9 Then
    Begin
      Repeat
        If Length(S) < 255 Then S := S + ' ';
      Until (Length(S) Mod TabSz = 0) Or (Length(S) >= 255);
    End
    Else If Length(S) < 255 Then S := S + Chr(C)
    Else Long := True;
  Until False;
  If Length(S) > MAXLEN Then
  Begin
    Long := True;
    S := Copy(S, 1, MAXLEN);
  End;
  RTextLine := True;
End;

{ charger le fichier N dans le document W (deja initialise) ; Faux si
  le fichier ne peut etre lu }
Function LoadFile(W : LongInt; N : String) : Boolean;
Var S : String; Utf, Bom, Crlf, Final, Lost, Long : Boolean;
Begin
  LoadFile := False;
  If Not ROpen(N) Then Exit;
  ScanFile(Utf, Bom, Crlf, Final);
  RClose;
  If Not ROpen(N) Then Exit;
  If Bom Then
  Begin
    If RByte >= 0 Then ;
    If RByte >= 0 Then ;
    If RByte >= 0 Then ;
  End;
  If Bom Then Wins[W].Enc := EN_BOM
  Else If Utf Then Wins[W].Enc := EN_UTF8
  Else Wins[W].Enc := EN_850;
  If Crlf Then Wins[W].Eol := EL_CRLF Else Wins[W].Eol := EL_LF;
  Wins[W].FinalEol := Final;
  Lost := False; Long := False;
  UndoOff := True;
  While RTextLine(S, Utf, Lost, Long) Do
    If Not DocIns(W, Wins[W].NLines, S) Then
    Begin
      Long := True;
      Break;
    End;
  RClose;
  { la derniere ligne vide apres la fin de ligne finale n'est pas une ligne }
  If Wins[W].NLines = 0 Then
    If DocIns(W, 0, '') Then ;
  UndoOff := False;
  Wins[W].Modified := False;
  If Long Then
  Begin
    Wins[W].ReadOnly := True;
    Wins[W].RoWhy := Acc('lignes de plus de 250 caract^gres');
  End
  Else If Lost Then
  Begin
    Wins[W].ReadOnly := True;
    Wins[W].RoWhy := Acc('caract^gres hors de la page de code 850');
  End;
  LoadFile := True;
End;

Function SaveFile(W : LongInt; N : String) : Boolean;
Var K : LongInt; S : String;
Begin
  SaveFile := False;
  If Not WOpen(N) Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer le fichier ') + N + '.', PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If Wins[W].Enc = EN_BOM Then
  Begin
    WByte($EF); WByte($BB); WByte($BF);
  End;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    { espaces de fin de ligne retires }
    S := TrimR(S);
    If UseTabs Then S := IndentToTabs(S);
    WText(S, Wins[W].Enc);
    If (K < Wins[W].NLines - 1) Or Wins[W].FinalEol Then WEol(Wins[W].Eol);
  End;
  If Not WClose Then
  Begin
    ShowMsg(Acc('Erreur d''^ecriture du fichier ') + N + Acc(' (disque plein ou prot^eg^e ?).'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Wins[W].Modified := False;
  UndoMarkSaved(W);
  SaveFile := True;
End;

{ ligne d'un petit fichier ecrit par l'EDI (UTF-8, LF) : modeles }
Procedure WL(Const S : String);
Begin
  WText(S, EN_UTF8);
  WEol(EL_LF);
End;

Procedure AddRecent(N : String); Forward;
Procedure IniSave; Forward;

{ ouvrir N (deja ouvert : l'activer) ; Quiet : sans message d'erreur }
Function OpenDoc(N : String; Quiet : Boolean) : LongInt;
Var W, C, Sz : LongInt;
Begin
  OpenDoc := -1;
  N := Trim(N);
  If N = '' Then Exit;
  If Not HasExt(N) And Not FileExists(N) Then N := N + '.py';
  N := FullPath(N);
  W := FindDoc(N);
  If W >= 0 Then
  Begin
    Activate(W);
    OpenDoc := W;
    Exit;
  End;
  If Not FileExists(N) Then
  Begin
    If Not Quiet Then ShowMsg(Acc('Fichier introuvable : ') + N, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  { capacite : environ une ligne par 20 octets du fichier }
  Sz := FileSizeOf(N);
  C := MaxI(512, Sz Div 20 + 256);
  W := NewFilledDoc(C);
  If W < 0 Then Exit;
  If Not LoadFile(W, N) Then
  Begin
    DocFree(W);
    Wins[W].Used := False;
    ShowMsg(Acc('Lecture impossible : ') + N, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Wins[W].FileName := N;
  Wins[W].Lang := LangOf(N);
  Wins[W].StValid := 0;
  Activate(W);
  StatusMsg := NameOf(N) + ' : ' + NStr(Wins[W].NLines) + ' lignes, ' + EncName(Wins[W].Enc) + ', ' + EolName(Wins[W].Eol);
  If Wins[W].ReadOnly Then StatusMsg := NameOf(N) + Acc(' : lecture seule (') + Wins[W].RoWhy + ')';
  AddRecent(N);
  UpdateWinMenu;
  OpenDoc := W;
End;

Procedure CloseWinNow(W : LongInt);
Begin
  If W = OutWin Then OutWin := -1;
  If W = TreeWin Then TreeWin := -1;
  If W = ConWin Then ConWin := -1;
  If W = VarWin Then VarWin := -1;
  If W = StkWin Then StkWin := -1;
  If W = WatWin Then WatWin := -1;
  If W = BpWin Then BpWin := -1;
  If Wins[W].Kind = WK_EDIT Then DocFree(W);
  Wins[W].Used := False;
  ZRemove(W);
  If MatchW = W Then MatchW := -1;
  UpdateWinMenu;
  Redraw;
End;

Function SaveDoc(W : LongInt) : Boolean; Forward;
Procedure OpenInput(Mode : LongInt; Title, Prompt, Def : String); Forward;

{ fermer W en demandant d'enregistrer ; Faux : annule }
Function CloseWin(W : LongInt) : Boolean;
Var R : LongInt;
Begin
  CloseWin := False;
  If (W < 0) Or Not Wins[W].Used Then Exit;
  If (Wins[W].Kind = WK_EDIT) And Wins[W].Modified And Not Wins[W].ReadOnly Then
  Begin
    Activate(W);
    R := AskYesNo(DocTitle(W) + Acc(' a ^et^e modifi^e. Enregistrer les modifications ?'),
                  PRODUCT, MB_YESNOCANCEL Or MB_QUERY);
    If R = MBID_CANCEL Then Exit;
    If R = MBID_YES Then
      If Not SaveDoc(W) Then
      Begin
        { source sans nom : la boite Enregistrer sous est ouverte (non
          modale) ; la fermeture reprend quand elle a enregistre }
        If (DlgFr <> 0) And (DlgMode = DM_SAVEAS) Then PendCmd := CloseCmd;
        Exit;
      End;
  End;
  CloseWinNow(W);
  CloseWin := True;
End;

{ fermer toutes les fenetres d'edition (les fenetres d'outils restent) }
Function CloseAll : Boolean;
Var K : LongInt;
Begin
  CloseAll := False;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) Then
      If Not CloseWin(K) Then Exit;
  CloseAll := True;
End;

{ ranger les fenetres d'outils : explorateur a gauche, Sortie et
  Console Python en bas (cote a cote quand les deux sont ouvertes) ;
  fenetres du debogueur (demande 227) dans une colonne a droite, sur
  toute la hauteur (Variables : la moitie) }
Procedure DockTools;
Var LW, OH, OW, RW, BW, N, Sh, K, W, Y, H : LongInt;
Begin
  LW := MinI(184, CW Div 3);
  OH := MaxI(150, AreaH * 4 Div 10);
  N := 0; Sh := 0;
  { colonne de droite : Variables (double part), Pile d'appels, Espions ;
    la liste des points d'arret va dans la bande du bas, a cote de la
    Sortie et de la Console }
  For K := 0 To 2 Do
  Begin
    Case K Of
      0 : W := VarWin;
      1 : W := StkWin;
    Else W := WatWin;
    End;
    If WinOpen(W) Then
    Begin
      Inc(N);
      If K = 0 Then Sh := Sh + 2 Else Sh := Sh + 1;
    End;
  End;
  If N > 0 Then RW := MinI(264, CW * 3 Div 8) Else RW := 0;
  Y := 0;
  For K := 0 To 2 Do
  Begin
    Case K Of
      0 : W := VarWin;
      1 : W := StkWin;
    Else W := WatWin;
    End;
    If WinOpen(W) Then
    Begin
      If K = 0 Then H := (AreaH * 2) Div Sh Else H := AreaH Div Sh;
      Dec(N);
      If N = 0 Then H := AreaH - Y;
      Wins[W].Max := False;
      Wins[W].X := CW - RW; Wins[W].W := RW;
      Wins[W].Y := Y; Wins[W].H := H;
      Y := Y + H;
    End;
  End;
  BW := CW - RW;
  { bande du bas : Sortie, Console, Points d'arret, de gauche a droite }
  N := 0;
  If WinOpen(OutWin) Then Inc(N);
  If WinOpen(ConWin) Then Inc(N);
  If WinOpen(BpWin) Then Inc(N);
  If N > 0 Then OW := BW Div N Else OW := BW;
  Y := 0;
  For K := 0 To 2 Do
  Begin
    Case K Of
      0 : W := OutWin;
      1 : W := ConWin;
    Else W := BpWin;
    End;
    If WinOpen(W) Then
    Begin
      Dec(N);
      Wins[W].Max := False;
      Wins[W].X := Y;
      If N = 0 Then Wins[W].W := BW - Y Else Wins[W].W := OW;
      Wins[W].H := OH;
      Wins[W].Y := AreaH - OH;
      Y := Y + OW;
    End;
  End;
  If Not WinOpen(OutWin) And Not WinOpen(ConWin) And Not WinOpen(BpWin) Then OH := 0;
  If WinOpen(TreeWin) Then
  Begin
    Wins[TreeWin].Max := False;
    Wins[TreeWin].X := 0; Wins[TreeWin].W := LW;
    Wins[TreeWin].Y := 0; Wins[TreeWin].H := AreaH - OH;
  End;
End;

{ Mosaique : explorateur, Sortie et Console ranges, sources en grille
  dans la place restante }
Procedure Tile;
Var K, N, C, R, I, Wd, Ht, W, AX, AY, AW, AH : LongInt;
Begin
  If NZ = 0 Then Exit;
  DockTools;
  EditArea(AX, AY, AW, AH);
  N := 0;
  For K := 0 To NZ - 1 Do
    If Wins[ZOrd[K]].Kind = WK_EDIT Then Inc(N);
  If N = 0 Then
  Begin
    Redraw;
    Exit;
  End;
  C := 1;
  While C * C < N Do Inc(C);
  If (N = 2) And (AW < 400) Then C := 1;
  R := (N + C - 1) Div C;
  Wd := AW Div C; Ht := AH Div R;
  I := 0;
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If Wins[W].Kind = WK_EDIT Then
    Begin
      Wins[W].Max := False;
      Wins[W].X := AX + (I Mod C) * Wd; Wins[W].Y := AY + (I Div C) * Ht;
      Wins[W].W := Wd; Wins[W].H := Ht;
      { derniere rangee incomplete : les fenetres s'elargissent }
      If (I Div C = R - 1) And (N Mod C <> 0) Then
      Begin
        Wins[W].W := AW Div (N Mod C);
        Wins[W].X := AX + (I Mod C) * Wins[W].W;
      End;
      Inc(I);
    End;
  End;
  Redraw;
End;

{ Cascade : les sources en cascade dans leur zone, outils ranges }
Procedure Cascade;
Var K, W, N, AX, AY, AW, AH : LongInt;
Begin
  DockTools;
  EditArea(AX, AY, AW, AH);
  N := 0;
  For K := 0 To NZ - 1 Do
    If Wins[ZOrd[K]].Kind = WK_EDIT Then Inc(N);
  W := 0;
  For K := 0 To NZ - 1 Do
    If Wins[ZOrd[K]].Kind = WK_EDIT Then
    Begin
      Wins[ZOrd[K]].Max := False;
      Wins[ZOrd[K]].X := AX + W * 20; Wins[ZOrd[K]].Y := AY + W * 20;
      Wins[ZOrd[K]].W := MaxI(200, AW - (N - 1) * 20);
      Wins[ZOrd[K]].H := MaxI(120, AH - (N - 1) * 20);
      Inc(W);
    End;
  Redraw;
End;

Procedure NextWin;
Var T : LongInt;
Begin
  If NZ < 2 Then Exit;
  { la fenetre active passe dessous }
  T := ZOrd[NZ - 1];
  MemMove(LongInt(@ZOrd[0]), LongInt(@ZOrd[1]), (NZ - 1) * 4);
  ZOrd[0] := T;
  Redraw;
End;

Procedure ToggleMax(W : LongInt);
Begin
  Wins[W].Max := Not Wins[W].Max;
  Redraw;
End;

{ sources ramenees dans leur zone apres l'ouverture d'une fenetre
  d'outils (elles ne cachent plus la Sortie ni la Console) }
Procedure FitEdits;
Var K, AX, AY, AW, AH : LongInt;
Begin
  EditArea(AX, AY, AW, AH);
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And Not Wins[K].Max Then
    Begin
      If Wins[K].X < AX Then Wins[K].X := AX;
      If Wins[K].X + Wins[K].W > AX + AW Then Wins[K].W := MaxI(120, AX + AW - Wins[K].X);
      If Wins[K].Y + Wins[K].H > AY + AH Then Wins[K].H := MaxI(100, AY + AH - Wins[K].Y);
    End;
End;

{ fenetres d'outils uniques : ouvrir (ou activer) }
Function ToolWin(Var V : LongInt; Kind : LongInt) : LongInt;
Begin
  If Not WinOpen(V) Then
  Begin
    V := NewWin(Kind);
    If V >= 0 Then
    Begin
      DockTools;
      FitEdits;
      UpdateWinMenu;
    End;
  End;
  If V >= 0 Then Activate(V);
  ToolWin := V;
End;

Procedure ShowOut;
Begin
  If ToolWin(OutWin, WK_OUT) >= 0 Then ;
End;

Procedure ShowCon;
Begin
  If ToolWin(ConWin, WK_CON) >= 0 Then ;
End;

{ montrer la Console sans la mettre devant la source active }
Procedure ShowConBehind;
Var W : LongInt;
Begin
  W := TopWin;
  ShowCon;
  If WinOpen(W) And (W <> ConWin) And Not Wins[W].Max Then Activate(W);
End;

{ montrer la Sortie sans la mettre devant la source active }
Procedure ShowOutBehind;
Var W : LongInt;
Begin
  W := TopWin;
  ShowOut;
  If WinOpen(W) And (W <> OutWin) And Not Wins[W].Max Then Activate(W);
End;
{ ==================================================================== }
{ Curseur et defilement                                                 }
{ ==================================================================== }

{ rendre le curseur visible }
Procedure ShowCursor(W : LongInt);
Var R, C : LongInt;
Begin
  If TestMode Then Exit;
  R := Rows(W); C := Cols(W);
  If Wins[W].CY < Wins[W].TopL Then Wins[W].TopL := Wins[W].CY;
  If Wins[W].CY >= Wins[W].TopL + R Then Wins[W].TopL := Wins[W].CY - R + 1;
  If Wins[W].CX < Wins[W].LeftC Then Wins[W].LeftC := Wins[W].CX;
  If Wins[W].CX >= Wins[W].LeftC + C Then Wins[W].LeftC := Wins[W].CX - C + 1;
  If Wins[W].TopL < 0 Then Wins[W].TopL := 0;
  If Wins[W].LeftC < 0 Then Wins[W].LeftC := 0;
End;

Procedure ClampCursor(W : LongInt);
Begin
  If Wins[W].CY >= Wins[W].NLines Then Wins[W].CY := Wins[W].NLines - 1;
  If Wins[W].CY < 0 Then Wins[W].CY := 0;
  If Wins[W].CX < 0 Then Wins[W].CX := 0;
  If Wins[W].CX > MAXLEN Then Wins[W].CX := MAXLEN;
End;

{ deplacement : Ext etend la selection (Maj) }
Procedure CurTo(W, X, Y : LongInt; Ext : Boolean);
Begin
  If Ext Then
  Begin
    If Not Wins[W].SelOn Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAX := Wins[W].CX; Wins[W].SAY := Wins[W].CY;
    End;
  End
  Else Wins[W].SelOn := False;
  Wins[W].CX := X; Wins[W].CY := Y;
  ClampCursor(W);
  ShowCursor(W);
  Wins[W].UTypeLine := -1;
End;

Procedure ScrollBy(W, DL, DC : LongInt);
Var MaxT : LongInt;
Begin
  MaxT := MaxI(0, ContentLines(W) - 1);
  Wins[W].TopL := Wins[W].TopL + DL;
  If Wins[W].TopL > MaxT Then Wins[W].TopL := MaxT;
  If Wins[W].TopL < 0 Then Wins[W].TopL := 0;
  Wins[W].LeftC := Wins[W].LeftC + DC;
  If Wins[W].LeftC > WideCols(W) Then Wins[W].LeftC := WideCols(W);
  If Wins[W].LeftC < 0 Then Wins[W].LeftC := 0;
End;

{ ==================================================================== }
{ Edition                                                               }
{ ==================================================================== }

{ la fenetre W peut-elle etre modifiee ? (sinon : message dans la
  barre d'etat) }
Function CanEdit(W : LongInt) : Boolean;
Begin
  CanEdit := (W >= 0) And (Wins[W].Kind = WK_EDIT) And Not Wins[W].ReadOnly;
  If (W >= 0) And (Wins[W].Kind = WK_EDIT) And Wins[W].ReadOnly Then
  Begin
    If Wins[W].RoWhy <> '' Then StatusMsg := Acc('Lecture seule : ') + Wins[W].RoWhy
    Else StatusMsg := Acc('Fen^xtre en lecture seule');
    RedrawStatus;
  End;
End;

{ ligne completee d'espaces jusqu'a la colonne X }
Function PadTo(S : String; X : LongInt) : String;
Begin
  While Length(S) < X Do S := S + ' ';
  PadTo := S;
End;

{ supprimer la selection ; Vrai si quelque chose a ete supprime }
Function DeleteSel(W : LongInt) : Boolean;
Var L1, C1, L2, C2, K : LongInt; S, T : String;
Begin
  DeleteSel := False;
  If Not HasSel(W) Then
  Begin
    Wins[W].SelOn := False;
    Exit;
  End;
  SelRange(W, L1, C1, L2, C2);
  S := PadTo(GetLine(W, L1), C1);
  T := GetLine(W, L2);
  S := Copy(S, 1, C1) + Copy(T, C2 + 1, 255);
  For K := L2 DownTo L1 + 1 Do DocDel(W, K);
  SetLine(W, L1, S);
  Wins[W].CX := C1; Wins[W].CY := L1;
  Wins[W].SelOn := False;
  ShowCursor(W);
  DeleteSel := True;
End;

{ retrait de Python : premier mot d'une ligne (sans le retrait) }
Function FirstWord(Const S : String) : String;
Var K, J : LongInt;
Begin
  K := 1;
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  J := K;
  While (J <= Length(S)) And IsIdCh(S[J]) Do Inc(J);
  FirstWord := Copy(S, K, J - K);
End;

{ code de la ligne L sans le commentaire final ni les blancs de fin (les
  # des chaines sont gardes) }
Function CodePart(W, L : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := GetLine(W, L);
  ColorLine(W, L);
  K := Length(S);
  While (K >= 1) And ((Col[K] = TK_CMT) Or (S[K] = ' ')) Do Dec(K);
  CodePart := Copy(S, 1, K);
End;

{ retrait de la ligne qui ouvre le bloc d'un mot de suite (else, elif,
  except, finally) tape en debut de ligne L avec le retrait Cur : en
  remontant, la premiere ligne de retrait <= Cur (puis de retrait de plus
  en plus petit) qui commence par if/elif/for/while/try/except ; -1 :
  introuvable }
Function BlockHeadIndent(W, L, Cur : LongInt; Const Wd : String) : LongInt;
Var K, N, I, M : LongInt; F, S : String;
Begin
  BlockHeadIndent := -1;
  K := L - 1;
  N := 0;
  M := Cur + 1;
  While (K >= 0) And (N < 500) And (M > 0) Do
  Begin
    S := GetLine(W, K);
    If Trim(S) <> '' Then
    Begin
      I := IndentOf(S);
      If I < M Then
      Begin
        M := I;
        F := FirstWord(S);
        If ((Wd = 'else') And ((F = 'if') Or (F = 'elif') Or (F = 'for') Or (F = 'while') Or (F = 'try') Or
           (F = 'except'))) Or ((Wd = 'elif') And ((F = 'if') Or (F = 'elif'))) Or
           (((Wd = 'except') Or (Wd = 'finally')) And ((F = 'try') Or (F = 'except'))) Then
        Begin
          BlockHeadIndent := I;
          Exit;
        End;
      End;
    End;
    Dec(K);
    Inc(N);
  End;
End;

Procedure TypeChar(W : LongInt; C : Char);
Var S, T : String; I : LongInt;
Begin
  If DeleteSel(W) Then ;
  If Wins[W].CX >= MAXLEN Then Exit;
  S := PadTo(GetLine(W, Wins[W].CY), Wins[W].CX);
  { ":" apres else, elif..., except, finally tape en debut de ligne :
    aligner la ligne sur son if / try }
  If (C = ':') And (Wins[W].Lang = LG_PY) And (Wins[W].CX = Length(TrimR(S))) Then
  Begin
    T := Trim(S);
    I := IndentOf(S);
    If (T = 'else') Or (T = 'finally') Or (T = 'try') Or (Copy(T, 1, 5) = 'elif ') Or (T = 'except') Or
       (Copy(T, 1, 7) = 'except ') Then
    Begin
      I := BlockHeadIndent(W, Wins[W].CY, I, FirstWord(T));
      If (I >= 0) And (I <> IndentOf(S)) Then
      Begin
        S := Spaces(I) + T;
        Wins[W].CX := Length(S);
      End;
    End;
  End;
  If InsMode Or (Wins[W].CX >= Length(S)) Then
  Begin
    If Length(TrimR(S)) >= MAXLEN Then Exit;
    Insert(C, S, Wins[W].CX + 1);
  End
  Else S[Wins[W].CX + 1] := C;
  SetLine(W, Wins[W].CY, S);
  Inc(Wins[W].CX);
  ShowCursor(W);
End;

{ Entree : couper la ligne avec le retrait de la ligne courante ; apres
  une ligne de Python qui finit par ":" (hors commentaire) ou par une
  parenthese ouvrante, un niveau de plus ; apres return, pass, break,
  continue, raise, un niveau de moins }
Procedure NewLine(W : LongInt);
Var S, Before, After, Code, F : String; K : LongInt;
Begin
  If DeleteSel(W) Then ;
  S := GetLine(W, Wins[W].CY);
  Before := TrimR(Copy(S, 1, Wins[W].CX));
  After := Trim(Copy(S, Wins[W].CX + 1, 255));
  K := IndentOf(S);
  If K > Wins[W].CX Then K := Wins[W].CX;
  If (Wins[W].Lang = LG_PY) And (Before <> '') Then
  Begin
    SetLine(W, Wins[W].CY, Before);
    Code := CodePart(W, Wins[W].CY);
    SetLine(W, Wins[W].CY, S);
    F := FirstWord(Before);
    If (Code <> '') And (Pos(Code[Length(Code)], ':([{') > 0) Then K := K + TabSz
    Else If (F = 'return') Or (F = 'pass') Or (F = 'break') Or (F = 'continue') Or (F = 'raise') Then
      K := MaxI(0, K - TabSz);
  End;
  If Not DocIns(W, Wins[W].CY + 1, Spaces(K) + After) Then Exit;
  SetLine(W, Wins[W].CY, Before);
  Inc(Wins[W].CY);
  Wins[W].CX := K;
  ShowCursor(W);
End;

Procedure BackSpace(W : LongInt);
Var S, P : String; N : LongInt;
Begin
  If DeleteSel(W) Then Exit;
  If Wins[W].CX > 0 Then
  Begin
    S := GetLine(W, Wins[W].CY);
    { dans le retrait : revenir au taquet precedent }
    If (Wins[W].CX <= Length(S)) And (Trim(Copy(S, 1, Wins[W].CX)) = '') And (Wins[W].CX >= TabSz) Then
    Begin
      N := ((Wins[W].CX - 1) Mod TabSz) + 1;
      Delete(S, Wins[W].CX - N + 1, N);
      SetLine(W, Wins[W].CY, S);
      Wins[W].CX := Wins[W].CX - N;
    End
    Else
    Begin
      If Wins[W].CX <= Length(S) Then Delete(S, Wins[W].CX, 1);
      SetLine(W, Wins[W].CY, S);
      Dec(Wins[W].CX);
    End;
  End
  Else If Wins[W].CY > 0 Then
  Begin
    P := GetLine(W, Wins[W].CY - 1);
    S := GetLine(W, Wins[W].CY);
    If Length(P) + Length(S) > MAXLEN Then Exit;
    SetLine(W, Wins[W].CY - 1, P + S);
    DocDel(W, Wins[W].CY);
    Dec(Wins[W].CY);
    Wins[W].CX := Length(P);
  End;
  ShowCursor(W);
End;

Procedure DeleteChar(W : LongInt);
Var S, N : String;
Begin
  If DeleteSel(W) Then Exit;
  S := GetLine(W, Wins[W].CY);
  If Wins[W].CX < Length(S) Then
  Begin
    Delete(S, Wins[W].CX + 1, 1);
    SetLine(W, Wins[W].CY, S);
  End
  Else If Wins[W].CY < Wins[W].NLines - 1 Then
  Begin
    N := GetLine(W, Wins[W].CY + 1);
    S := PadTo(S, Wins[W].CX);
    If Length(S) + Length(N) > MAXLEN Then Exit;
    SetLine(W, Wins[W].CY, S + N);
    DocDel(W, Wins[W].CY + 1);
  End;
End;

Procedure DeleteLine(W : LongInt);
Begin
  Wins[W].SelOn := False;
  If Wins[W].NLines <= 1 Then SetLine(W, 0, '')
  Else DocDel(W, Wins[W].CY);
  ClampCursor(W);
  Wins[W].CX := 0;
  ShowCursor(W);
End;

Procedure TabKey(W : LongInt);
Var N : LongInt;
Begin
  N := TabSz - (Wins[W].CX Mod TabSz);
  While N > 0 Do
  Begin
    TypeChar(W, ' ');
    Dec(N);
  End;
End;

{ lignes touchees par la selection (L2 exclue si la selection s'arrete
  en colonne 0) ; sans selection : la ligne du curseur }
Procedure SelLines(W : LongInt; Var L1, L2 : LongInt);
Var C1, C2 : LongInt;
Begin
  If HasSel(W) Then
  Begin
    SelRange(W, L1, C1, L2, C2);
    If (L2 > L1) And (C2 = 0) Then Dec(L2);
  End
  Else
  Begin
    L1 := Wins[W].CY; L2 := L1;
  End;
End;

{ reselectionner les lignes L1..L2 entieres apres une operation de bloc }
Procedure SelectLines(W, L1, L2 : LongInt);
Begin
  Wins[W].SelOn := True;
  Wins[W].SAY := L1; Wins[W].SAX := 0;
  If L2 + 1 < Wins[W].NLines Then
  Begin
    Wins[W].CY := L2 + 1; Wins[W].CX := 0;
  End
  Else
  Begin
    Wins[W].CY := L2; Wins[W].CX := LineLen(W, L2);
  End;
  ShowCursor(W);
End;

{ indenter (D > 0) ou desindenter (D < 0) les lignes selectionnees }
Procedure IndentBlock(W, D : LongInt);
Var L1, L2, K, N : LongInt; S : String;
Begin
  SelLines(W, L1, L2);
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If D > 0 Then
    Begin
      If (S <> '') And (Length(S) + TabSz <= MAXLEN) Then SetLine(W, K, Spaces(TabSz) + S);
    End
    Else
    Begin
      N := MinI(TabSz, IndentOf(S));
      If N > 0 Then SetLine(W, K, Copy(S, N + 1, 255));
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2)
  Else If D > 0 Then Wins[W].CX := Wins[W].CX + TabSz
  Else Wins[W].CX := MaxI(0, Wins[W].CX - TabSz);
  ClampCursor(W);
End;

{ commenter ou decommenter les lignes selectionnees : "# " de Python ;
  les marques sont placees au retrait le plus petit des lignes non
  vides }
Procedure CommentBlock(W : LongInt; On : Boolean);
Var L1, L2, K, M, P : LongInt; S, T, A, B : String;
Begin
  A := '# '; B := '';
  SelLines(W, L1, L2);
  M := MAXLEN;
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If Trim(S) <> '' Then M := MinI(M, IndentOf(S));
  End;
  If M = MAXLEN Then M := 0;
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If On Then
    Begin
      If (Trim(S) <> '') And (Length(S) + Length(A) + Length(B) <= MAXLEN) Then
        SetLine(W, K, Copy(PadTo(S, M), 1, M) + A + Copy(S, M + 1, 255) + B);
    End
    Else
    Begin
      P := IndentOf(S);
      T := Copy(S, P + 1, 255);
      If Copy(T, 1, Length(A) - 1) = Copy(A, 1, Length(A) - 1) Then
      Begin
        Delete(T, 1, Length(A) - 1);
        If (T <> '') And (T[1] = ' ') Then Delete(T, 1, 1);
        If B <> '' Then
        Begin
          T := TrimR(T);
          If Copy(T, Length(T) - 2, 3) = '-->' Then T := TrimR(Copy(T, 1, Length(T) - 3));
        End;
        SetLine(W, K, Spaces(P) + T);
      End;
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2);
  ClampCursor(W);
End;

{ mot sous le curseur ; Path : caracteres d'un nom de fichier admis }
Function OkCh(C : Char; Path : Boolean) : Boolean;
Begin
  OkCh := IsIdCh(C) Or (Path And ((C = '.') Or (C = '\') Or (C = '/') Or (C = ':') Or (C = '-') Or (C = '@')));
End;

Function WordAt(W : LongInt; Path : Boolean) : String;
Var S : String; A, B : LongInt;
Begin
  S := GetLine(W, Wins[W].CY);
  A := Wins[W].CX + 1;
  If (A > Length(S)) Or Not OkCh(S[A], Path) Then
    If (A > 1) And (A - 1 <= Length(S)) And OkCh(S[A - 1], Path) Then Dec(A);
  If (A > Length(S)) Or Not OkCh(S[A], Path) Then
  Begin
    WordAt := '';
    Exit;
  End;
  B := A;
  While (A > 1) And OkCh(S[A - 1], Path) Do Dec(A);
  While (B < Length(S)) And OkCh(S[B + 1], Path) Do Inc(B);
  WordAt := Copy(S, A, B - A + 1);
End;

{ selectionner le mot sous le curseur (double clic) }
Procedure SelectWord(W : LongInt);
Var S : String; A, B : LongInt;
Begin
  S := GetLine(W, Wins[W].CY);
  A := Wins[W].CX + 1;
  If (A > Length(S)) Or Not IsIdCh(S[A]) Then Exit;
  B := A;
  While (A > 1) And IsIdCh(S[A - 1]) Do Dec(A);
  While (B < Length(S)) And IsIdCh(S[B + 1]) Do Inc(B);
  Wins[W].SelOn := True;
  Wins[W].SAX := A - 1; Wins[W].SAY := Wins[W].CY;
  Wins[W].CX := B;
End;

Procedure SelectAll(W : LongInt);
Begin
  Wins[W].SelOn := True;
  Wins[W].SAX := 0; Wins[W].SAY := 0;
  Wins[W].CY := Wins[W].NLines - 1;
  Wins[W].CX := LineLen(W, Wins[W].CY);
  ShowCursor(W);
End;

{ mot suivant / precedent }
Procedure WordRight(W : LongInt; Ext : Boolean);
Var S : String; X, Y : LongInt;
Begin
  X := Wins[W].CX; Y := Wins[W].CY;
  S := GetLine(W, Y);
  If X >= Length(S) Then
  Begin
    If Y < Wins[W].NLines - 1 Then
    Begin
      Inc(Y);
      S := GetLine(W, Y);
      X := IndentOf(S);
    End;
  End
  Else
  Begin
    While (X < Length(S)) And IsIdCh(S[X + 1]) Do Inc(X);
    While (X < Length(S)) And Not IsIdCh(S[X + 1]) Do Inc(X);
  End;
  CurTo(W, X, Y, Ext);
End;

Procedure WordLeft(W : LongInt; Ext : Boolean);
Var S : String; X, Y : LongInt;
Begin
  X := Wins[W].CX; Y := Wins[W].CY;
  S := GetLine(W, Y);
  If X > Length(S) Then X := Length(S);
  If X = 0 Then
  Begin
    If Y > 0 Then
    Begin
      Dec(Y);
      X := LineLen(W, Y);
    End;
  End
  Else
  Begin
    While (X > 0) And Not IsIdCh(S[X]) Do Dec(X);
    While (X > 0) And IsIdCh(S[X]) Do Dec(X);
  End;
  CurTo(W, X, Y, Ext);
End;

{ aller a l'accolade correspondante }
Procedure GoMatch(W : LongInt);
Begin
  FindMatch(W);
  If MatchW <> W Then
  Begin
    StatusMsg := Acc('Pas d''accolade, de parenth^gse ou de crochet au curseur');
    Exit;
  End;
  CurTo(W, MatchC2, MatchL2, False);
End;

{ ==================================================================== }
{ Presse-papiers (CF_TEXT, lignes separees par CR LF)                   }
{ ==================================================================== }

Var ClipN : LongInt;

Procedure ClipPut(C : LongInt);
Begin
  If ClipN < SizeOf(ClipBuf) - 1 Then
  Begin
    ClipBuf[ClipN] := C;
    Inc(ClipN);
  End;
End;

Function SelText(W : LongInt) : Boolean;
Var L1, C1, L2, C2, K, J : LongInt; S : String;
Begin
  SelText := False;
  ClipN := 0;
  If Not HasSel(W) Then Exit;
  SelRange(W, L1, C1, L2, C2);
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If K = L2 Then S := Copy(PadTo(S, C2), 1, C2);
    If K = L1 Then S := Copy(S, C1 + 1, 255);
    For J := 1 To Length(S) Do ClipPut(Ord(S[J]));
    If K < L2 Then
    Begin
      ClipPut(13); ClipPut(10);
    End;
  End;
  ClipBuf[ClipN] := 0;
  SelText := True;
End;

Procedure CopySel(W : LongInt);
Begin
  If Not SelText(W) Then Exit;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
  If ClipN >= SizeOf(ClipBuf) - 1 Then StatusMsg := Acc('S^election trop grande : 32 Ko copi^es');
End;

Procedure CutSel(W : LongInt);
Begin
  CopySel(W);
  If DeleteSel(W) Then ;
End;

{ inserer le texte ASCIIZ en A (CR LF, LF, tabulations) au curseur }
Procedure InsertText(W, A : LongInt);
Var S, Tail, Cur : String; C : LongInt;
Begin
  If DeleteSel(W) Then ;
  S := PadTo(GetLine(W, Wins[W].CY), Wins[W].CX);
  Tail := Copy(S, Wins[W].CX + 1, 255);
  Cur := Copy(S, 1, Wins[W].CX);
  C := RdB(A);
  While C <> 0 Do
  Begin
    If C = 10 Then
    Begin
      SetLine(W, Wins[W].CY, Cur);
      If Not DocIns(W, Wins[W].CY + 1, '') Then Exit;
      Inc(Wins[W].CY);
      Cur := '';
    End
    Else If C = 9 Then
    Begin
      Repeat
        Cur := Cur + ' ';
      Until (Length(Cur) Mod TabSz = 0) Or (Length(Cur) >= MAXLEN);
    End
    Else If (C <> 13) And (Length(Cur) < MAXLEN) Then Cur := Cur + Chr(C);
    Inc(A);
    C := RdB(A);
  End;
  Wins[W].CX := Length(Cur);
  SetLine(W, Wins[W].CY, Cur + Tail);
  ShowCursor(W);
End;

Procedure Paste(W : LongInt);
Var A : LongInt;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then InsertText(W, A);
  Dummy := WinCloseClipbrd(Hab);
End;

{ ==================================================================== }
{ Recherche et remplacement                                             }
{ ==================================================================== }

{ position de F dans S a partir de l'indice K selon les options (casse,
  mot entier) ; 0 : absente }
Function FindIn(F, S : String; K : LongInt) : LongInt;
Var P, Q : LongInt; T : String;
Begin
  FindIn := 0;
  If F = '' Then Exit;
  If Not FindCase Then
  Begin
    F := UpStr(F);
    S := UpStr(S);
  End;
  Q := K;
  While Q <= Length(S) - Length(F) + 1 Do
  Begin
    T := Copy(S, Q, 255);
    P := Pos(F, T);
    If P = 0 Then Exit;
    P := P + Q - 1;
    If Not FindWord Or (((P = 1) Or Not IsIdCh(S[P - 1])) And
       ((P + Length(F) > Length(S)) Or Not IsIdCh(S[P + Length(F)]))) Then
    Begin
      FindIn := P;
      Exit;
    End;
    Q := P + 1;
  End;
End;

{ occurrence suivante de FindText a partir du curseur ; vrai si trouvee }
Function FindAgain(W : LongInt) : Boolean;
Var K, Y, X, P : LongInt; S : String;
Begin
  FindAgain := False;
  If (W < 0) Or (FindText = '') Then Exit;
  Y := Wins[W].CY;
  X := Wins[W].CX;
  For K := 0 To Wins[W].NLines Do
  Begin
    S := GetLine(W, Y);
    If K = 0 Then P := FindIn(FindText, S, X + 1) Else P := FindIn(FindText, S, 1);
    If P > 0 Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAY := Y; Wins[W].SAX := P - 1;
      Wins[W].CY := Y; Wins[W].CX := P - 1 + Length(FindText);
      ShowCursor(W);
      { la ligne trouvee pas tout en bas de la fenetre }
      If Not TestMode And (Wins[W].CY - Wins[W].TopL > Rows(W) - 3) Then
        Wins[W].TopL := MaxI(0, Wins[W].CY - Rows(W) Div 3);
      StatusMsg := '';
      Redraw;
      FindAgain := True;
      Exit;
    End;
    Inc(Y);
    X := 0;
    If Y >= Wins[W].NLines Then Y := 0;
  End;
  StatusMsg := Acc('Cha^ine introuvable : ') + FindText;
  Redraw;
End;

{ la selection est-elle exactement le texte cherche ? }
Function SelIsFind(W : LongInt) : Boolean;
Var L1, C1, L2, C2 : LongInt; S : String;
Begin
  SelIsFind := False;
  If Not HasSel(W) Then Exit;
  SelRange(W, L1, C1, L2, C2);
  If (L1 <> L2) Or (C2 - C1 <> Length(FindText)) Then Exit;
  S := GetLine(W, L1);
  SelIsFind := FindIn(FindText, Copy(S, C1 + 1, C2 - C1), 1) = 1;
End;

{ Remplacer : la selection (si c'est le texte cherche), puis suivant }
Procedure ReplaceOne(W : LongInt);
Var L1, C1, L2, C2 : LongInt; S : String;
Begin
  If Not CanEdit(W) Then Exit;
  If SelIsFind(W) Then
  Begin
    UndoBegin(W, False);
    SelRange(W, L1, C1, L2, C2);
    S := GetLine(W, L1);
    S := Copy(S, 1, C1) + ReplText + Copy(S, C2 + 1, 255);
    If Length(S) <= MAXLEN Then
    Begin
      SetLine(W, L1, S);
      Wins[W].SelOn := False;
      Wins[W].CY := L1; Wins[W].CX := C1 + Length(ReplText);
    End;
  End;
  If FindAgain(W) Then ;
End;

{ Remplacer tout (une seule action pour Annuler) ; rend le nombre }
Function ReplaceAll(W : LongInt) : LongInt;
Var K, P, N : LongInt; S : String;
Begin
  ReplaceAll := 0;
  If Not CanEdit(W) Or (FindText = '') Then Exit;
  UndoBegin(W, False);
  N := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    P := FindIn(FindText, S, 1);
    If P = 0 Then Continue;
    While P > 0 Do
    Begin
      If Length(S) - Length(FindText) + Length(ReplText) > MAXLEN Then Break;
      S := Copy(S, 1, P - 1) + ReplText + Copy(S, P + Length(FindText), 255);
      Inc(N);
      P := FindIn(FindText, S, P + Length(ReplText));
    End;
    SetLine(W, K, S);
  End;
  Wins[W].SelOn := False;
  ClampCursor(W);
  ShowCursor(W);
  ReplaceAll := N;
End;

Procedure GotoLineCol(W, N, C : LongInt);
Begin
  If W < 0 Then Exit;
  If N < 1 Then N := 1;
  If N > Wins[W].NLines Then N := Wins[W].NLines;
  Wins[W].SelOn := False;
  Wins[W].CY := N - 1;
  If C < 1 Then C := 1;
  Wins[W].CX := C - 1;
  ClampCursor(W);
  { la ligne au premier tiers de la fenetre }
  If Not TestMode Then
    Wins[W].TopL := MaxI(0, MinI(N - 1 - Rows(W) Div 3, Wins[W].NLines - Rows(W)));
  ShowCursor(W);
  Wins[W].UTypeLine := -1;
  Redraw;
End;


{ ==================================================================== }
{ Sortie : decodage du flux du pseudo-terminal (UTF-8 et sequences ANSI) }
{ ==================================================================== }

{ (variables du decodage : voir les canaux de sortie, plus haut) }

{ signes courants absents de la page 850 : rapproches pour l'affichage
  (Sortie seulement, jamais a l'enregistrement d'un fichier) }
Function SymTo850(U : LongInt) : LongInt;
Begin
  Case U Of
    $2018, $2019, $201A, $2032 : SymTo850 := Ord('''');
    $201C, $201D, $201E, $2033 : SymTo850 := Ord('"');
    $2013, $2014, $2212, $2500, $2501 : SymTo850 := Ord('-');
    $2026 : SymTo850 := Ord('.');
    $2022, $25CF, $2219 : SymTo850 := 254;
    $2713, $2714, $221A : SymTo850 := Ord('v');
    $2716, $2717, $2718, $00D7 : SymTo850 := Ord('x');
    $2139 : SymTo850 := Ord('i');
    $25B6, $25BA, $276F, $203A : SymTo850 := Ord('>');
    $2039 : SymTo850 := Ord('<');
    $26A0 : SymTo850 := Ord('!');
    $2502, $2503 : SymTo850 := 179;
    $250C, $250F : SymTo850 := 218;
    $2510, $2513 : SymTo850 := 191;
    $2514, $2517 : SymTo850 := 192;
    $2518, $251B : SymTo850 := 217;
    $251C, $2523 : SymTo850 := 195;
    $2524, $252B : SymTo850 := 180;
  Else
    SymTo850 := Ord('?');
  End;
End;

Function ParNum(Var P : String; Def : LongInt) : LongInt;
Var V, K : LongInt; Any : Boolean;
Begin
  V := 0; Any := False;
  K := 1;
  While (K <= Length(P)) And IsDigit(P[K]) Do
  Begin
    If V < 10000 Then V := V * 10 + Ord(P[K]) - 48;
    Any := True;
    Inc(K);
  End;
  If (K <= Length(P)) And (P[K] = ';') Then Inc(K);
  P := Copy(P, K, 255);
  If Any Then ParNum := V Else ParNum := Def;
End;

{ SGR : couleurs du texte }
Procedure DoSgr(P : String);
Var N, F, B : LongInt;
Begin
  If P = '' Then P := '0';
  F := OutAttr And 31; B := OutAttr Shr 5;
  While P <> '' Do
  Begin
    N := ParNum(P, 0);
    Case N Of
      0 : Begin F := 0; B := 0; End;
      30..37 : F := N - 29;
      39 : F := 0;
      40, 49 : B := 0;
      41..47 : B := N - 40;
      90..97 : F := N - 81;
      101..107 : B := N - 100;
      38, 48 :
        Begin
          { 38;5;n ou 38;2;r;g;b : couleur la plus proche ignoree }
          N := ParNum(P, 0);
          If N = 5 Then N := ParNum(P, 0)
          Else If N = 2 Then
          Begin
            N := ParNum(P, 0); N := ParNum(P, 0); N := ParNum(P, 0);
          End;
        End;
    End;
  End;
  OutAttr := F Or (B Shl 5);
End;

{ nom d'une exception de Python en tete de ligne : "ValueError: ...",
  "json.decoder.JSONDecodeError: ...", "KeyboardInterrupt" }
Function IsExcLine(Const T : String) : Boolean;
Var K : LongInt; W : String;
Begin
  IsExcLine := False;
  If (T = '') Or Not IsLetter(T[1]) Then Exit;
  K := 1;
  While (K <= Length(T)) And (IsIdCh(T[K]) Or (T[K] = '.')) Do Inc(K);
  If (K <= Length(T)) And (T[K] <> ':') Then Exit;
  W := Copy(T, 1, K - 1);
  IsExcLine := (Copy(W, Length(W) - 4, 5) = 'Error') Or (Copy(W, Length(W) - 8, 9) = 'Exception') Or
               (W = 'KeyboardInterrupt') Or (W = 'StopIteration') Or (Copy(W, Length(W) - 6, 7) = 'Warning');
End;

Var
  GitRun : Boolean;                    { le programme en cours est GIT.EXE (Telecharger un projet) }
  GitMsg : String;                     { premier message "fatal:" ou "error:" de GIT.EXE }

{ ligne terminee (canal Sortie) : tracebacks et erreurs de Python. La
  derniere ligne File "..." d'un fichier existant donne la position (le
  cadre le plus interieur), en preferant les fichiers du dossier du
  programme ; la ligne du chapeau "^" d'une SyntaxError en donne la
  colonne. }
Procedure OutLineDone(I : LongInt);
Var S, Fi, T, U : String; E, Ln, Cl, P : LongInt; Usr : Boolean;
Begin
  If (CurCh <> 0) Or Not RunBusy Or (I < RunRow0) Then Exit;
  S := OutText(I);
  If S = '' Then Exit;
  T := Trim(S);
  { GIT.EXE (Telecharger un projet) : le premier message d'erreur est garde
    pour la boite d'echec, et la fin est un echec }
  If GitRun And ((Copy(T, 1, 6) = 'fatal:') Or (Copy(T, 1, 6) = 'error:')) Then
  Begin
    If GitMsg = '' Then GitMsg := Copy(T, 1, 160);
    RunSawErr := True;
    If RunErrText = '' Then RunErrText := Copy(T, 1, 120);
    Exit;
  End;
  Inc(RunAfterFile);
  If T = 'Traceback (most recent call last):' Then
  Begin
    RunSawErr := True;
    If RunErrText = '' Then RunErrText := 'Traceback';
    Exit;
  End;
  If (S[1] <> ' ') And IsExcLine(S) Then
  Begin
    If Pos('Warning', Copy(S, 1, Pos(':', S + ':'))) = 0 Then
    Begin
      RunSawErr := True;
      RunErrText := Copy(T, 1, 120);
    End;
    Exit;
  End;
  { chapeau d'une erreur de syntaxe : 2 lignes apres File "..." }
  If (RunAfterFile = 2) And (T = '^') And (RunLocFile <> '') And (RunLocCol = 0) Then
  Begin
    P := Pos('^', S);
    If P > 4 Then RunLocCol := -(P - 4);
    Exit;
  End;
  If FindLoc(S, 1, E, Fi, Ln, Cl) > 0 Then
  Begin
    If (Fi = '') Or (Fi[1] = '<') Or (Ln <= 0) Then Exit;
    If Not ((Length(Fi) >= 2) And (Fi[2] = ':')) And (Copy(Fi, 1, 1) <> '\') Then Fi := RunDir + Fi;
    If Not FileExists(Fi) Then Exit;
    U := UpStr(RunDir);
    Usr := (U <> '') And (Copy(UpStr(Fi), 1, Length(U)) = U);
    If Usr Or Not RunLocUser Then
    Begin
      RunLocFile := Fi; RunLocLine := Ln; RunLocCol := Cl;
      RunLocUser := Usr;
      RunAfterFile := 0;
    End;
  End;
End;

Procedure OutNextRow;
Begin
  OutLineDone(OutRow);
  If OutRow >= OutN - 1 Then OutNewLine;
  If OutRow < OutN - 1 Then Inc(OutRow);
  OutCol := 0;
End;

{ Le pseudo-terminal du noyau traduit l'ecran de la session (CP850) en
  UTF-8 ; PYTHON3 ecrit deja de l'UTF-8 : un "e" accent aigu (C3 A9)
  arrive donc encode deux fois. Apres le premier decodage, OutCp
  reconnait une suite UTF-8 valide dans les caracteres CP850 obtenus et
  la decode a son tour ; une suite incomplete, ou qui ne donne aucun
  caractere connu, est affichee telle quelle (sortie d'un programme
  CP850 : DIR, CMD...). }
Procedure U2Flush;
Var K : LongInt;
Begin
  For K := 1 To Length(U2Pend) Do OutPutCh(U2Pend[K]);
  U2Pend := '';
  U2Need := 0;
End;

Procedure OutCp(N : LongInt);
Var M : LongInt;
Begin
  If U2Need > 0 Then
  Begin
    If (N >= $80) And (N <= $BF) Then
    Begin
      U2Acc := (U2Acc Shl 6) Or (N And $3F);
      U2Pend := U2Pend + Chr(N);
      Dec(U2Need);
      If U2Need > 0 Then Exit;
      M := UniTo850(U2Acc);
      If (M < 0) And (U2Acc >= $100) Then M := SymTo850(U2Acc);
      If (M >= 32) And (U2Acc >= $80) Then
      Begin
        U2Pend := '';
        OutPutCh(Chr(M));
      End
      Else U2Flush;
      Exit;
    End;
    U2Flush;
  End;
  If (N >= $C2) And (N <= $DF) Then Begin U2Need := 1; U2Acc := N And $1F; U2Pend := Chr(N); Exit; End;
  If (N >= $E0) And (N <= $EF) Then Begin U2Need := 2; U2Acc := N And $0F; U2Pend := Chr(N); Exit; End;
  If (N >= $F0) And (N <= $F4) Then Begin U2Need := 3; U2Acc := N And $07; U2Pend := Chr(N); Exit; End;
  OutPutCh(Chr(N));
End;

{ un octet du programme }
Procedure OutFeed(B : LongInt);
Var N, K, A : LongInt; C : Char;
Begin
  If OutMem = 0 Then Exit;
  If OutN = 0 Then OutNewLine;
  { sequences d'echappement }
  If EscSt = 1 Then
  Begin
    If B = Ord('[') Then Begin EscSt := 2; EscPar := ''; End
    Else If B = Ord(']') Then EscSt := 3
    Else EscSt := 0;
    Exit;
  End;
  If EscSt = 2 Then
  Begin
    If (B >= $40) And (B <= $7E) Then
    Begin
      EscSt := 0;
      C := Chr(B);
      Case C Of
        'm' : DoSgr(EscPar);
        'K' :
          Begin
            { effacer jusqu'a la fin de la ligne (ou toute la ligne : 2K) }
            A := OutAddr(OutRow);
            N := ParNum(EscPar, 0);
            If N = 2 Then WrB(A, 0)
            Else If RdB(A) > OutCol Then WrB(A, OutCol);
          End;
        'J' :
          Begin
            N := ParNum(EscPar, 0);
            If N >= 2 Then
            Begin
              { console.clear() : on garde la sortie, un trait la separe }
              OutLine('------------------------------------------------------------', OA_GRAY);
              RunRow0 := OutN - 1;
            End;
          End;
        'A' : OutRow := MaxI(RunRow0, OutRow - MaxI(1, ParNum(EscPar, 1)));
        'B' :
          Begin
            N := MaxI(1, ParNum(EscPar, 1));
            For K := 1 To N Do
            Begin
              If OutRow >= OutN - 1 Then OutNewLine;
              If OutRow < OutN - 1 Then Inc(OutRow);
            End;
          End;
        'C' : OutCol := MinI(OUTLEN - 1, OutCol + MaxI(1, ParNum(EscPar, 1)));
        'D' : OutCol := MaxI(0, OutCol - MaxI(1, ParNum(EscPar, 1)));
        'G' : OutCol := MinI(OUTLEN - 1, MaxI(0, ParNum(EscPar, 1) - 1));
        'H', 'f' :
          Begin
            N := ParNum(EscPar, 1);
            K := ParNum(EscPar, 1);
            OutRow := MinI(OutN - 1, MaxI(RunRow0, RunRow0 + N - 1));
            OutCol := MinI(OUTLEN - 1, MaxI(0, K - 1));
          End;
      End;
    End
    Else If Length(EscPar) < 60 Then EscPar := EscPar + Chr(B);
    Exit;
  End;
  If EscSt = 3 Then
  Begin
    { OSC (titre de fenetre...) : jusqu'a BEL ou ESC }
    If B = 7 Then EscSt := 0
    Else If B = 27 Then EscSt := 1;
    Exit;
  End;
  { UTF-8 }
  If U8Need > 0 Then
  Begin
    If (B And $C0) = $80 Then
    Begin
      U8Acc := (U8Acc Shl 6) Or (B And $3F);
      Dec(U8Need);
      If U8Need > 0 Then Exit;
      N := UniTo850(U8Acc);
      If N < 0 Then N := SymTo850(U8Acc);
      OutCp(N);
      Exit;
    End;
    U8Need := 0;
  End;
  If B >= $80 Then
  Begin
    If (B And $E0) = $C0 Then Begin U8Need := 1; U8Acc := B And $1F; End
    Else If (B And $F0) = $E0 Then Begin U8Need := 2; U8Acc := B And $0F; End
    Else If (B And $F8) = $F0 Then Begin U8Need := 3; U8Acc := B And $07; End
    Else OutCp(B);
    Exit;
  End;
  If U2Need > 0 Then U2Flush;
  Case B Of
    27 : EscSt := 1;
    13 : OutCol := 0;
    10 : OutNextRow;
    8 : If OutCol > 0 Then Dec(OutCol);
    9 :
      Repeat
        OutPutCh(' ');
      Until (OutCol Mod 8 = 0) Or (OutCol >= OUTLEN);
    12 : ;
    32..126 : OutPutCh(Chr(B));
  End;
End;

{ ==================================================================== }
{ Programmes lances : pseudo-terminal du noyau et fil de lecture         }
{ ==================================================================== }
{ KrnSesCtl 25 lance "programme arguments" dans une session sans ecran
  dont la sortie (texte, sequences ANSI, UTF-8) va dans un tampon lu par
  KrnSesCtl 26 ; KrnSesCtl 27 envoie des octets au clavier de la
  session (son stdin) ; 28 ferme le pseudo-terminal (et arrete ses
  programmes) ; 29 rend 1 tant qu'un programme y tourne.

  Le fil de lecture (ReadThread) ne fait que des copies d'octets, pour
  les deux canaux : il lit chaque pseudo-terminal dans l'anneau
  RingMem[C] (RINGSZ octets) et y envoie les octets de la file d'entree
  InQ[C]. Le fil de PM vide les anneaux a la minuterie (OutFeed) : il
  n'attend jamais le programme. }

Var
  RingMem, RHead, RTail : Array[0..1] Of LongInt;  { RHead ecrit par le fil, RTail lu par PM }
  InQ : Array[0..1, 0..INSZ - 1] Of Byte;
  InHead, InTail : Array[0..1] Of LongInt;  { file d'entree : InHead ecrit par PM, InTail par le fil }
  ThrPty, ThrSerial, ThrDone : Array[0..1] Of LongInt;
  ThrTid : LongInt;
  ThrBuf : Array[0..16383] Of Byte;
  ThrDesc : Array[0..1] Of LongInt;
  ThrIn : Array[0..511] Of Byte;
  ThrInDesc : Array[0..1] Of LongInt;
  PtyH : Array[0..1] Of LongInt;       { pseudo-terminaux (-1 : aucun) }
  ChPy : Array[0..1] Of Boolean;       { le programme du canal est PYTHON3 (UTF-8) }
  RunSerial, ConSerial, RunKind : LongInt;
  RunCmd, RunFile : String;            { commande affichee, source (F5) }
  RunAfter : LongInt;                  { commande a enchainer (Version : python, puis conda) }
  RunSrcW : LongInt;                   { source active au lancement (F5) }
  RunTyped : Boolean;                  { une ligne a ete donnee au programme }
  ConT0 : LongInt;
  ArgBuf : Array[0..1023] Of Byte;

Function ReadThread(P : LongInt) : LongInt;
Var H, R, K, N, Q, S, C : LongInt; Idle : Boolean;
Begin
  Repeat
    Idle := True;
    For C := 0 To 1 Do
    Begin
      H := ThrPty[C];
      If H < 0 Then Continue;
      S := ThrSerial[C];
      { entree en attente : au clavier de la session }
      If InTail[C] <> InHead[C] Then
      Begin
        N := 0;
        While (InTail[C] <> InHead[C]) And (N < 512) Do
        Begin
          ThrIn[N] := InQ[C, InTail[C]];
          InTail[C] := (InTail[C] + 1) Mod INSZ;
          Inc(N);
        End;
        K := 0;
        While (K < N) And (ThrPty[C] = H) Do
        Begin
          ThrInDesc[0] := LongInt(@ThrIn) + K; ThrInDesc[1] := N - K;
          R := KSes(27, H, LongInt(@ThrInDesc));
          If R > 0 Then K := K + R Else Dummy := DosSleep(20);
        End;
      End;
      { place dans l'anneau }
      Q := RINGSZ - 1 - (RHead[C] - RTail[C]);
      If Q > SizeOf(ThrBuf) Then Q := SizeOf(ThrBuf);
      If Q <= 0 Then Continue;
      ThrDesc[0] := LongInt(@ThrBuf); ThrDesc[1] := Q;
      R := KSes(26, H, LongInt(@ThrDesc));
      If ThrPty[C] <> H Then Continue;
      If R > 0 Then
      Begin
        For K := 0 To R - 1 Do
        Begin
          WrB(RingMem[C] + (RHead[C] Mod RINGSZ), ThrBuf[K]);
          Inc(RHead[C]);
        End;
        Idle := False;
      End
      Else If R < 0 Then
      Begin
        { programme termine et tout lu }
        ThrDone[C] := S;
        ThrPty[C] := -1;
      End;
    End;
    If Idle Then Dummy := DosSleep(25);
  Until False;
  ReadThread := 0;
End;

{ octets pour le clavier du programme du canal C }
{ le clavier du pseudo-terminal attend de l'UTF-8 (il le traduit en
  touches CP850) ; PYTHON3 lit son entree en UTF-8 : pour lui, chaque
  caractere accentue est encode deux fois (ses octets UTF-8 deviennent
  des touches CP850) }
Procedure InPutC(C : LongInt; Const S : String);
Var K, J, N : LongInt; T : String;
Begin
  For K := 1 To Length(S) Do
  Begin
    T := Cp850ToU8(S[K]);
    If ChPy[C] And (Length(T) > 1) Then T := CpToU8(T);
    For J := 1 To Length(T) Do
    Begin
      N := (InHead[C] + 1) Mod INSZ;
      If N = InTail[C] Then Exit;
      InQ[C, InHead[C]] := Ord(T[J]);
      InHead[C] := N;
    End;
  End;
End;

Procedure InPut(Const S : String);
Begin
  InPutC(CurCh, S);
End;

{ se placer dans le repertoire D (lecteur compris) }
Procedure GoDir(D : String);
Begin
  If (Length(D) >= 2) And (D[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(D[1])) - 64);
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  If D <> '' Then Dummy := DosSetCurrentDir(Z(D));
End;

{ un argument entre guillemets s'il contient un espace }
Function QuoteArg(S : String) : String;
Begin
  If (Pos(' ', S) > 0) And (S[1] <> '"') Then QuoteArg := '"' + S + '"' Else QuoteArg := S;
End;

{ chemin de PYTHON3.EXE ou CONDA.EXE (N sans extension) : choisi dans
  les Options (PYTHON3), sinon dans le PATH, sinon a cote de l'EDI,
  sinon C:\ ; '' : introuvable }
Function FindTool(N : String) : String;
Var F, P : String;
Begin
  N := UpStr(N);
  If N = 'PYTHON3' Then F := PyFixed Else F := '';
  If (F <> '') And FileExists(F) Then
  Begin
    FindTool := F;
    Exit;
  End;
  P := FSearch(N + '.EXE', GetEnv('PATH'));
  If P <> '' Then FindTool := FullPath(P)
  Else If FileExists(ExeDir + N + '.EXE') Then FindTool := ExeDir + N + '.EXE'
  Else If FileExists('C:\' + N + '.EXE') Then FindTool := 'C:\' + N + '.EXE'
  Else FindTool := '';
End;

Procedure MarkError(Fi : String; Ln, Cl : LongInt; Go : Boolean); Forward;
Procedure Command(Id : LongInt); Forward;

Procedure RunStateSet(S : String);
Begin
  RunState := S;
  RedrawStatus;
  If WinOpen(OutWin) Then RedrawWin(OutWin);
  RedrawToolbar;
End;

Function ThreadStart : Boolean;
Var C : LongInt;
Begin
  ThreadStart := False;
  For C := 0 To 1 Do
    If RingMem[C] = 0 Then
      If DosAllocMem(LongInt(@RingMem[C]), RINGSZ, $13) <> 0 Then RingMem[C] := 0;
  If (RingMem[0] = 0) Or (RingMem[1] = 0) Then Exit;
  If ThrTid = 0 Then
  Begin
    ThrPty[0] := -1; ThrPty[1] := -1;
    If DosCreateThread(LongInt(@ThrTid), LongInt(@ReadThread), 0, 0, 65536) <> 0 Then ThrTid := 0;
  End;
  ThreadStart := ThrTid <> 0;
End;

{ vider l'anneau du canal courant dans sa fenetre (Max octets au plus) ;
  rend le nombre d'octets lus }
Function DrainRing(Max : LongInt) : LongInt;
Var N, C : LongInt;
Begin
  N := 0;
  C := CurCh;
  If RingMem[C] <> 0 Then
    While (RTail[C] < RHead[C]) And (N < Max) Do
    Begin
      OutFeed(RdB(RingMem[C] + (RTail[C] Mod RINGSZ)));
      Inc(RTail[C]);
      Inc(N);
    End;
  DrainRing := N;
End;

{ fermer le pseudo-terminal du canal C (le noyau termine son programme) }
Procedure PtyClose(C : LongInt);
Var H : LongInt;
Begin
  H := PtyH[C];
  ThrPty[C] := -1;
  PtyH[C] := -1;
  If H >= 0 Then Dummy := KSes(28, H, 0);
End;

{ arreter le programme en cours (Maj+F5) }
Procedure DbgEnd; Forward;

Procedure RunStop;
Begin
  If Not RunBusy Then Exit;
  DbgEnd;
  SelChan(0);
  PtyClose(0);
  RunBusy := False;
  RunAfter := 0;
  { ce que le fil a deja lu reste a afficher }
  Dummy := DrainRing(RINGSZ);
  OutAttr := 0;
  OutLine(Acc('[Programme arr^et^e apr^gs ') + SecStr(KTicks - RunT0) + ']', OA_RED);
  RunEndT := KTicks;
  RunDone := True;
  RunStateSet(Acc('Arr^et^e'));
  StatusMsg := Acc('Programme arr^et^e.');
End;

{ arreter la console Python }
Procedure ConStop;
Begin
  If Not ConBusy Then Exit;
  SelChan(1);
  PtyClose(1);
  ConBusy := False;
  Dummy := DrainRing(RINGSZ);
  OutAttr := 0;
  OutLine(Acc('[Console arr^et^ee]'), OA_RED);
  SelChan(0);
  If WinOpen(ConWin) Then RedrawWin(ConWin);
  RedrawToolbar;
End;

{ ouvrir un pseudo-terminal pour "Prog Args" dans Dir, canal C ; rend
  le handle (-1 : echec, message dans le canal) }
Function PtyOpen(C : LongInt; Prog, Args, Dir : String) : LongInt;
Var Line : String; H : LongInt;
Begin
  PtyOpen := -1;
  Line := QuoteArg(Prog);
  If Args <> '' Then Line := Line + ' ' + Args;
  If Length(Line) > 250 Then
  Begin
    ShowMsg(Acc('Ligne de commande trop longue (250 caract^gres au plus) : ') + Copy(Line, 1, 120) + '...',
            PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  GoDir(Dir);
  { tampon de sortie vide : rien d'un programme precedent }
  RTail[C] := RHead[C];
  InTail[C] := InHead[C];
  U8Need := 0; EscSt := 0; U2Need := 0; U2Pend := '';
  ChPy[C] := Copy(UpStr(NameOf(Prog)), 1, 6) = 'PYTHON';
  H := KSes(25, Z(Line), Z2(NameOf(Prog)));
  GoDir(WorkDir);
  If H < 0 Then
    OutLine(Acc('Impossible de lancer ') + Prog + Acc(' : pas de pseudo-terminal libre (4 au plus) ou programme introuvable.'), OA_RED);
  PtyOpen := H;
End;

{ lancer Prog (chemin complet) avec Args dans le repertoire Dir ; la
  sortie va dans la fenetre Sortie ; Disp : commande affichee }
Function RunStart(Prog, Args, Dir, Disp : String; Kind : LongInt) : Boolean;
Var T : String; H : LongInt;
Begin
  RunStart := False;
  SelChan(0);
  If RunBusy Then
  Begin
    If AskYesNo(Acc('Un programme est en cours (') + RunCmd + Acc('). L''arr^xter ?'), PRODUCT,
                MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
    RunStop;
  End;
  If OutMem = 0 Then
  Begin
    ShowMsg(Acc('M^emoire insuffisante pour la sortie.'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If Not ThreadStart Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer le fil de lecture de la sortie.'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If ClearOnRun Then OutClearAll;
  { un programme (F5) peut lire l'entree : la Sortie devient active et
    sa zone Entree recoit la frappe ; elle rend la main au source a la
    fin si rien n'a ete tape }
  RunSrcW := SrcWin;
  RunTyped := False;
  If Kind = RK_RUN Then ShowOut Else ShowOutBehind;
  OutAttr := 0;
  If Dir = '' Then Dir := WorkDir;
  If Dir[Length(Dir)] <> '\' Then Dir := Dir + '\';
  T := Dir;
  If Length(T) > 3 Then T := Copy(T, 1, Length(T) - 1);
  OutLine(T + '> ' + Disp, OA_BLUE);
  H := PtyOpen(0, Prog, Args, Dir);
  If H < 0 Then
  Begin
    StatusMsg := Acc('Lancement impossible.');
    RedrawWin(OutWin);
    Exit;
  End;
  Inc(RunSerial);
  PtyH[0] := H;
  RunBusy := True;
  RunKind := Kind;
  GitRun := Kind = RK_GIT; GitMsg := '';
  RunCmd := Disp;
  RunDir := Dir;
  RunLabel := Copy(Disp, 1, 40);
  RunT0 := KTicks;
  RunRow0 := OutN - 1;
  OutRow := OutN - 1; OutCol := 0;
  RunSawErr := False; RunErrText := '';
  RunLocFile := ''; RunLocLine := 0; RunLocCol := 0; RunLocUser := False;
  RunAfterFile := 99;
  OutFollow := True;
  ThrSerial[0] := RunSerial;
  ThrDone[0] := 0;
  ThrPty[0] := H;
  StatusMsg := Disp;
  RunStateSet('En cours');
  RunStart := True;
End;

{ lancer python ou conda (Tool) avec Args dans Dir }
Function RunTool(Tool, Args, Dir : String; Kind : LongInt) : Boolean;
Var P : String;
Begin
  RunTool := False;
  SelChan(0);
  P := FindTool(Tool);
  If P = '' Then
  Begin
    ShowOutBehind;
    OutLine(UpStr(Tool) + Acc('.EXE introuvable : ni dans le PATH, ni dans ') + ExeDir + ', ni dans C:\.', OA_RED);
    OutLine(Acc('Indiquez le chemin de PYTHON3.EXE dans Outils, Options.'), OA_GRAY);
    RedrawWin(OutWin);
    ShowMsg(UpStr(Tool) + Acc('.EXE introuvable. Indiquez le chemin de PYTHON3.EXE dans Outils, Options.'), PRODUCT,
            MB_OK Or MB_WARNING);
    Exit;
  End;
  If UpStr(Tool) = 'PYTHON3' Then Tool := 'python';
  If Args = '' Then RunTool := RunStart(P, '', Dir, LowStr(Tool), Kind)
  Else RunTool := RunStart(P, Args, Dir, LowStr(Tool) + ' ' + Args, Kind);
End;

{ lancer la console Python (python -i [Args]) dans le canal 1 }
Function ConStart(Args, Dir : String) : Boolean;
Var P, A : String; H : LongInt;
Begin
  ConStart := False;
  If ConBusy Then ConStop;
  P := FindTool('PYTHON3');
  ShowConBehind;
  SelChan(1);
  If P = '' Then
  Begin
    OutLine(Acc('PYTHON3.EXE introuvable : indiquez son chemin dans Outils, Options.'), OA_RED);
    SelChan(0);
    RedrawWin(ConWin);
    Exit;
  End;
  If (OutMem = 0) Or Not ThreadStart Then
  Begin
    SelChan(0);
    Exit;
  End;
  If Dir = '' Then Dir := WorkDir;
  A := '-i';
  If PyOpts <> '' Then A := PyOpts + ' ' + A;
  If Args <> '' Then A := A + ' ' + Args;
  OutAttr := 0;
  OutLine('python ' + A, OA_BLUE);
  H := PtyOpen(1, P, A, Dir);
  If H >= 0 Then
  Begin
    Inc(ConSerial);
    PtyH[1] := H;
    ConBusy := True;
    ConT0 := KTicks;
    RunRow0 := OutN - 1;
    OutRow := OutN - 1; OutCol := 0;
    OutFollow := True;
    ThrSerial[1] := ConSerial;
    ThrDone[1] := 0;
    ThrPty[1] := H;
    ConStart := True;
  End;
  SelChan(0);
  RedrawWin(ConWin);
  RedrawToolbar;
End;

Procedure GitDone(Err : Boolean); Forward;

{ fin du programme : etat, duree, erreurs reconnues }
Procedure RunFinish;
Var K : LongInt; S : String;
Begin
  SelChan(0);
  PtyClose(0);
  RunBusy := False;
  DbgEnd;
  OutAttr := 0;
  If (OutN > 0) And (OutCol > 0) Then OutNextRow;
  RunEndT := KTicks;
  RunDone := True;
  S := SecStr(RunEndT - RunT0);
  K := RunKind;
  If RunSawErr Then
  Begin
    OutLine(Acc('[Termin^e en ') + S + Acc(' : erreur]'), OA_RED);
    RunStateSet(Acc('Erreur'));
    StatusMsg := RunErrText;
  End
  Else
  Begin
    If K = RK_CHECK Then OutLine(Acc('[Syntaxe correcte : ') + RunFile + ']', OA_GREEN)
    Else OutLine(Acc('[Termin^e en ') + S + ']', OA_GRAY);
    RunStateSet(Acc('Termin^e'));
    If K = RK_CHECK Then StatusMsg := Acc('Syntaxe correcte.') Else StatusMsg := Acc('Termin^e en ') + S + '.';
  End;
  { position de l'erreur : marquee dans le source (et atteinte apres
    Verifier la syntaxe) }
  If (K = RK_RUN) And Not RunTyped And WinOpen(RunSrcW) And (TopWin = OutWin) Then
  Begin
    Activate(RunSrcW);
    UpdateWinMenu;
    Redraw;
  End;
  If RunSawErr And (RunLocFile <> '') And ((K = RK_RUN) Or (K = RK_CHECK)) Then
    MarkError(RunLocFile, RunLocLine, RunLocCol, K = RK_CHECK);
  RedrawWin(OutWin);
  { Telecharger un projet : le dossier est ouvert, ou l'echec explique }
  If K = RK_GIT Then GitDone(RunSawErr);
  { commande enchainee ; elle peut elle-meme en preparer une autre }
  K := RunAfter;
  RunAfter := 0;
  If (K <> 0) And Not RunSawErr Then Command(K);
End;

{ fin de la console (exit(), Ctrl+Z, quit()) }
Procedure ConFinish;
Begin
  SelChan(1);
  PtyClose(1);
  ConBusy := False;
  OutAttr := 0;
  If (OutN > 0) And (OutCol > 0) Then OutNextRow;
  OutLine(Acc('[Console termin^ee : Entr^ee pour la relancer]'), OA_GRAY);
  SelChan(0);
  If WinOpen(ConWin) Then RedrawWin(ConWin);
  RedrawToolbar;
End;

{ minuterie : vider les anneaux dans la Sortie et la Console (16 Ko au
  plus a la fois par canal) }
Procedure RunPoll;
Var N, W, C, X1, Y1, X2, Y2 : LongInt;
Begin
  For C := 0 To 1 Do
  Begin
    SelChan(C);
    N := DrainRing(16384);
    If C = 0 Then W := OutWin Else W := ConWin;
    If (N > 0) And WinOpen(W) Then
    Begin
      If OutFollow Then
      Begin
        Wins[W].TopL := MaxI(0, OutN - Rows(W));
        If OutRow < Wins[W].LeftC Then Wins[W].LeftC := 0;
      End;
      If W = TopWin Then
      Begin
        TextArea(W, X1, Y1, X2, Y2);
        InvRect(X1, Y1, X2 + SBW, Y2);
      End
      Else RedrawWin(W);
    End;
  End;
  SelChan(0);
  If RunBusy And (ThrDone[0] = RunSerial) And (RTail[0] >= RHead[0]) Then RunFinish;
  If ConBusy And (ThrDone[1] = ConSerial) And (RTail[1] >= RHead[1]) Then ConFinish;
End;

{ repertoire du programme : dossier du source actif, sinon dossier
  ouvert, sinon repertoire de travail }
Function RunDirOf : String;
Var W : LongInt;
Begin
  W := SrcWin;
  If RunDirFixed <> '' Then RunDirOf := RunDirFixed
  Else If (W >= 0) And (Wins[W].FileName <> '') Then RunDirOf := DirOf(Wins[W].FileName)
  Else If ProjDir <> '' Then RunDirOf := ProjDir
  Else RunDirOf := WorkDir;
End;

{ interpreteur de commandes (COMSPEC, sinon CMD.EXE) }
Function CmdPath : String;
Var C : String;
Begin
  C := GetEnv('COMSPEC');
  If (C = '') Or Not FileExists(C) Then C := ExeDir + 'CMD.EXE';
  If Not FileExists(C) Then C := 'C:\CMD.EXE';
  CmdPath := C;
End;

{ lignes deja tapees dans la zone Entree (fleches haut et bas), une
  liste par canal }
Const NHIST = 16;
Var
  InHist : Array[0..1, 0..NHIST - 1] Of String;
  InHN, InHPos : Array[0..1] Of LongInt;

Procedure HistAdd(S : String);
Var K, C : LongInt;
Begin
  C := CurCh;
  If Trim(S) = '' Then Exit;
  If (InHN[C] > 0) And (InHist[C, InHN[C] - 1] = S) Then
  Begin
    InHPos[C] := InHN[C];
    Exit;
  End;
  If InHN[C] = NHIST Then
  Begin
    For K := 0 To NHIST - 2 Do InHist[C, K] := InHist[C, K + 1];
    Dec(InHN[C]);
  End;
  InHist[C, InHN[C]] := S;
  Inc(InHN[C]);
  InHPos[C] := InHN[C];
End;

{ Entree dans la zone de saisie du canal courant : au programme en cours
  (input(), REPL) ; sinon, Console : relancer python -i et lui donner la
  ligne ; Sortie : commande (python, conda, un programme du systeme ou
  une commande de CMD.EXE) }
Procedure InputEnter;
Var S, W1, R, Prg, P2 : String; P : LongInt;
Begin
  S := InTxt;
  InTxt := '';
  HistAdd(S);
  If ChBusy Then
  Begin
    If CurCh = 0 Then RunTyped := True;
    InPut(S + #13);
    Exit;
  End;
  If CurCh = 1 Then
  Begin
    SelChan(0);
    If ConStart('', RunDirOf) And (Trim(S) <> '') Then InPutC(1, S + #13);
    Exit;
  End;
  S := Trim(S);
  If S = '' Then Exit;
  P := Pos(' ', S);
  If P > 0 Then Begin Prg := Copy(S, 1, P - 1); R := Trim(Copy(S, P + 1, 255)); End
  Else Begin Prg := S; R := ''; End;
  W1 := LowStr(Prg);
  If (W1 = 'cls') Or (W1 = 'clear') Then
  Begin
    OutClearAll;
    RedrawWin(OutWin);
    Exit;
  End;
  If (W1 = 'python') Or (W1 = 'python3') Or (W1 = 'py') Then
  Begin
    If RunTool('PYTHON3', R, RunDirOf, RK_RUN) Then ;
  End
  Else If W1 = 'conda' Then
  Begin
    If RunTool('CONDA', R, RunDirOf, RK_CONDA) Then ;
  End
  Else
  Begin
    { programme du systeme (PATH), sinon commande interne de CMD.EXE
      (dir, type, copy...) }
    P2 := Prg;
    If Not HasExt(P2) Then P2 := P2 + '.EXE';
    If (Pos('\', P2) = 0) And (Pos(':', P2) = 0) Then P2 := FSearch(P2, GetEnv('PATH'))
    Else If Not FileExists(P2) Then P2 := '';
    If (P2 = '') And (UpStr(ExtOf(Prg)) <> '.CMD') And FileExists(ExeDir + Prg + '.EXE') Then P2 := ExeDir + Prg + '.EXE';
    If (P2 <> '') And (UpStr(ExtOf(P2)) = '.EXE') Then
    Begin
      If RunStart(FullPath(P2), R, RunDirOf, S, RK_RUN) Then ;
    End
    Else If RunStart(CmdPath, '/C ' + S, RunDirOf, S, RK_RUN) Then ;
  End;
End;
{ ==================================================================== }
{ Explorateur : dossier de travail ouvert par Fichier, Ouvrir un dossier }
{ ==================================================================== }

Const MAXOPEN = 40;

Var
  OpenDirs : Array[0..MAXOPEN - 1] Of String;  { dossiers ouverts de l'explorateur }
  OpenN : LongInt;

Function DirIsOpen(P : String) : Boolean;
Var K : LongInt;
Begin
  DirIsOpen := False;
  For K := 0 To OpenN - 1 Do
    If SamePath(OpenDirs[K], P) Then
    Begin
      DirIsOpen := True;
      Exit;
    End;
End;

Procedure SetDirOpen(P : String; On : Boolean);
Var K : LongInt;
Begin
  For K := 0 To OpenN - 1 Do
    If SamePath(OpenDirs[K], P) Then
    Begin
      If Not On Then
      Begin
        OpenDirs[K] := OpenDirs[OpenN - 1];
        Dec(OpenN);
      End;
      Exit;
    End;
  If On And (OpenN < MAXOPEN) Then
  Begin
    OpenDirs[OpenN] := P;
    Inc(OpenN);
  End;
End;

{ contenu du dossier D (avec \ final) au niveau Lv : dossiers d'abord,
  puis fichiers, par ordre alphabetique (sans __pycache__ ni .git) }
Procedure TreeScan(D : String; Lv : LongInt);
Var SR : SearchRec; Nm : Array[0..149] Of String[60]; Dr : Array[0..149] Of Boolean;
  N, K, J : LongInt; T : String[60]; B : Boolean;
Begin
  If Lv > 8 Then Exit;
  N := 0;
  FindFirst(D + '*.*', AnyFile, SR);
  While (DosError = 0) And (N < 150) Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') And ((SR.Attr And VolumeID) = 0) Then
      If Not (((SR.Attr And Directory) <> 0) And ((UpStr(SR.Name) = '.GIT') Or
              (UpStr(SR.Name) = '__PYCACHE__'))) And (UpStr(ExtOf(SR.Name)) <> '.PYC') Then
      Begin
        Nm[N] := SR.Name;
        Dr[N] := (SR.Attr And Directory) <> 0;
        Inc(N);
      End;
    FindNext(SR);
  End;
  { tri : dossiers d'abord, puis nom sans tenir compte de la casse }
  For K := 1 To N - 1 Do
  Begin
    T := Nm[K]; B := Dr[K];
    J := K - 1;
    While (J >= 0) And ((Ord(B) > Ord(Dr[J])) Or ((B = Dr[J]) And (UpStr(Nm[J]) > UpStr(T)))) Do
    Begin
      Nm[J + 1] := Nm[J]; Dr[J + 1] := Dr[J];
      Dec(J);
    End;
    Nm[J + 1] := T; Dr[J + 1] := B;
  End;
  For K := 0 To N - 1 Do
  Begin
    If TrN >= MAXTR Then Exit;
    TrName[TrN] := Nm[K];
    TrPath[TrN] := D + Nm[K];
    TrLevel[TrN] := Lv;
    TrDir[TrN] := Dr[K];
    TrOpen[TrN] := Dr[K] And DirIsOpen(D + Nm[K]);
    Inc(TrN);
    If TrOpen[TrN - 1] Then TreeScan(D + Nm[K] + '\', Lv + 1);
  End;
End;

Procedure TreeBuild;
Var Sel : String; K : LongInt;
Begin
  Sel := '';
  If WinOpen(TreeWin) And (Wins[TreeWin].CY < TrN) And (TrN > 0) Then Sel := TrPath[Wins[TreeWin].CY];
  TrN := 0;
  If ProjDir = '' Then Exit;
  TrName[0] := NameOf(Copy(ProjDir, 1, Length(ProjDir) - 1));
  If TrName[0] = '' Then TrName[0] := ProjDir;
  TrPath[0] := Copy(ProjDir, 1, Length(ProjDir) - 1);
  TrLevel[0] := 0; TrDir[0] := True; TrOpen[0] := True;
  TrN := 1;
  TreeScan(ProjDir, 1);
  If WinOpen(TreeWin) Then
  Begin
    Wins[TreeWin].CY := 0;
    If Sel <> '' Then
      For K := 0 To TrN - 1 Do
        If SamePath(TrPath[K], Sel) Then Wins[TreeWin].CY := K;
  End;
End;

Procedure AddPRecent(D : String); Forward;

{ ouvrir le dossier D dans l'explorateur ; il devient le repertoire de
  travail }
Procedure ProjOpen(D : String);
Var K, N : LongInt;
Begin
  D := FullPath(Trim(D));
  If D = '' Then Exit;
  If D[Length(D)] <> '\' Then D := D + '\';
  If Not IsDir(Copy(D, 1, Length(D) - 1)) And (Length(D) > 3) Then
  Begin
    ShowMsg(Acc('Dossier introuvable : ') + D, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  ProjDir := D;
  WorkDir := D;
  OpenN := 0;
  TreeBuild;
  If ToolWin(TreeWin, WK_TREE) >= 0 Then ;
  AddPRecent(D);
  N := 0;
  For K := 0 To TrN - 1 Do
    If Not TrDir[K] And (UpStr(ExtOf(TrName[K])) = '.PY') Then Inc(N);
  StatusMsg := 'Dossier ' + D + ' : ' + IStr(N) + ' programmes Python';
  Redraw;
End;

Procedure ProjClose;
Begin
  ProjDir := '';
  TrN := 0;
  If WinOpen(TreeWin) Then CloseWinNow(TreeWin);
  Redraw;
End;

{ retrait (espaces de tete) de la ligne L (base 0) de W }
Function LineIndent(W, L : LongInt) : LongInt;
Var S : String; K : LongInt;
Begin
  S := GetLine(W, L);
  K := 0;
  While (K < Length(S)) And ((S[K + 1] = ' ') Or (S[K + 1] = #9)) Do Inc(K);
  LineIndent := K;
End;

{ marquer l'erreur (traceback, py_compile) dans le source ; Cl < 0 :
  colonne dans la ligne affichee sans son retrait (erreur de syntaxe) ;
  Go : ouvrir le fichier et y aller }
Procedure MarkError(Fi : String; Ln, Cl : LongInt; Go : Boolean);
Var W, K : LongInt;
Begin
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used Then Wins[K].ErrLine := 0;
  W := FindDoc(Fi);
  If (W < 0) And Go Then W := OpenDoc(Fi, True);
  If W < 0 Then Exit;
  If (Ln < 1) Or (Ln > Wins[W].NLines) Then Exit;
  If Cl < 0 Then Cl := -Cl + LineIndent(W, Ln - 1);
  Wins[W].ErrLine := Ln;
  Wins[W].ErrCol := Cl;
  If Go Then
  Begin
    Activate(W);
    GotoLineCol(W, Ln, MaxI(1, Cl));
  End;
  Redraw;
End;

Procedure ClearErrMarks;
Var K : LongInt;
Begin
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used Then Wins[K].ErrLine := 0;
End;

{ ouvrir un element de l'explorateur : fichier -> editeur, dossier ->
  ouvrir / fermer }
Procedure TreeOpenItem(I : LongInt);
Begin
  If (I < 0) Or (I >= TrN) Then Exit;
  If TrDir[I] Then
  Begin
    If I = 0 Then Exit;
    SetDirOpen(TrPath[I], Not TrOpen[I]);
    TreeBuild;
    If WinOpen(TreeWin) Then Wins[TreeWin].CY := I;
    Redraw;
  End
  Else If OpenDoc(TrPath[I], False) >= 0 Then ;
End;

{ ==================================================================== }
{ Reglages : OS2.INI, application PYDEV                                 }
{ ==================================================================== }

Var NameZ3 : Array[0..1023] Of Byte;

Function Z3(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ3), S);
  Z3 := LongInt(@NameZ3);
End;

Function IniGet(K, Def : String) : String;
Var B : Array[0..299] Of Byte;
Begin
  B[0] := 0;
  If TestMode Then
  Begin
    IniGet := Def;
    Exit;
  End;
  Dummy := PrfQueryProfileString(-1, Z('PYDEV'), Z2(K), 0, LongInt(@B), 256);
  If B[0] = 0 Then IniGet := Def Else IniGet := GetZ(LongInt(@B));
End;

Procedure IniPut(K, V : String);
Begin
  If TestMode Then Exit;
  Dummy := PrfWriteProfileString(-1, Z('PYDEV'), Z2(K), Z3(V));
End;

Function BoolStr(B : Boolean) : String;
Begin
  If B Then BoolStr := '1' Else BoolStr := '0';
End;

Procedure BuildRecentMenu; Forward;
Procedure BuildPRecentMenu; Forward;

Procedure IniSave;
Var K : LongInt;
Begin
  IniPut('PythonPath', PyFixed);
  IniPut('PythonOptions', PyOpts);
  IniPut('RunArgs', RunArgs);
  IniPut('RunDir', RunDirFixed);
  IniPut('ModuleLast', ModLast);
  IniPut('CondaLast', CondaLast);
  IniPut('TabSize', IStr(TabSz));
  IniPut('UseTabs', BoolStr(UseTabs));
  IniPut('Theme', IStr(Theme));
  IniPut('SaveBeforeRun', BoolStr(SaveBeforeRun));
  IniPut('ClearOnRun', BoolStr(ClearOnRun));
  IniPut('Toolbar', BoolStr(ShowTool));
  IniPut('StatusBar', BoolStr(ShowStatus));
  IniPut('LineNumbers', BoolStr(ShowLines));
  For K := 1 To MAXREC Do IniPut('Recent' + IStr(K), Recent[K]);
  For K := 1 To MAXPREC Do IniPut('Folder' + IStr(K), PRecent[K]);
End;

Procedure IniLoad;
Var K, V, E : LongInt;
Begin
  PyFixed := IniGet('PythonPath', '');
  PyOpts := IniGet('PythonOptions', '');
  RunArgs := IniGet('RunArgs', '');
  RunDirFixed := IniGet('RunDir', '');
  ModLast := IniGet('ModuleLast', 'this');
  CondaLast := IniGet('CondaLast', 'list');
  Val(IniGet('TabSize', '4'), V, E);
  If (E = 0) And (V >= 1) And (V <= 8) Then TabSz := V Else TabSz := 4;
  UseTabs := IniGet('UseTabs', '0') = '1';
  Val(IniGet('Theme', '0'), V, E);
  If (E = 0) And (V >= 0) And (V < NTHEME) Then Theme := V Else Theme := 0;
  SaveBeforeRun := IniGet('SaveBeforeRun', '1') = '1';
  ClearOnRun := IniGet('ClearOnRun', '0') = '1';
  ShowTool := IniGet('Toolbar', '1') = '1';
  ShowStatus := IniGet('StatusBar', '1') = '1';
  ShowLines := IniGet('LineNumbers', '1') = '1';
  For K := 1 To MAXREC Do Recent[K] := IniGet('Recent' + IStr(K), '');
  For K := 1 To MAXPREC Do PRecent[K] := IniGet('Folder' + IStr(K), '');
End;

{ fichiers recents (le plus recent en tete) }
Procedure AddRecent(N : String);
Var K, J : LongInt;
Begin
  If N = '' Then Exit;
  J := MAXREC;
  For K := 1 To MAXREC Do
    If SamePath(Recent[K], N) Then J := K;
  For K := J DownTo 2 Do Recent[K] := Recent[K - 1];
  Recent[1] := N;
  BuildRecentMenu;
  IniSave;
End;

Procedure AddPRecent(D : String);
Var K, J : LongInt;
Begin
  If D = '' Then Exit;
  J := MAXPREC;
  For K := 1 To MAXPREC Do
    If SamePath(PRecent[K], D) Then J := K;
  For K := J DownTo 2 Do PRecent[K] := PRecent[K - 1];
  PRecent[1] := D;
  BuildPRecentMenu;
  IniSave;
End;

{ ==================================================================== }
{ Executer : python, python -m py_compile, console                      }
{ ==================================================================== }

Const
  CM_PYVER2 = 575;                     { suite de Version : sys.version et sys.path }

Function SaveDoc(W : LongInt) : Boolean; Forward;

{ enregistrer les sources modifies avant d'executer (option) ; Faux si
  le source W n'a pas de nom (Enregistrer sous est ouvert, la commande
  Cmd reprend ensuite) }
Function SaveForRun(W, Cmd : LongInt) : Boolean;
Var K : LongInt;
Begin
  SaveForRun := False;
  If (W >= 0) And (Wins[W].FileName = '') And (Wins[W].Caption = '') Then
  Begin
    Activate(W);
    PendCmd := Cmd;
    OpenInput(DM_SAVEAS, 'Enregistrer sous', Acc('Nom du programme Python (enregistr^e avant l''ex^ecution) :'),
              WorkDir + 'SANSNOM' + IStr(Wins[W].Untitled) + UntExt(W));
    Exit;
  End;
  If SaveBeforeRun Then
    For K := 0 To MAXWIN - 1 Do
      If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And Wins[K].Modified And Not Wins[K].ReadOnly And
         (Wins[K].FileName <> '') Then
        If Not SaveDoc(K) Then Exit;
  SaveForRun := True;
End;

{ options de python (Outils, Options) suivies d'un espace }
Function PyOptsSp : String;
Begin
  If PyOpts <> '' Then PyOptsSp := PyOpts + ' ' Else PyOptsSp := '';
End;

{ F5 : python fichier.py ; Cmd : CM_RUNFILE (avec les arguments des
  Options), CM_CHECK (python -m py_compile), CM_RUNCON (python -i dans la
  console) }
Procedure RunFileCmd(Cmd : LongInt);
Var W : LongInt; D, R, A : String;
Begin
  W := SrcWin;
  If (W < 0) Or (Wins[W].Caption <> '') Then
  Begin
    ShowMsg(Acc('Aucun programme Python ouvert (Fichier, Ouvrir ou Nouveau).'), Acc('Ex^ecuter'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Not SaveForRun(W, Cmd) Then Exit;
  If Wins[W].Lang <> LG_PY Then
  Begin
    ShowMsg(NameOf(Wins[W].FileName) + Acc(' n''est pas un programme Python (extension .py).'),
            Acc('Ex^ecuter'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  ClearErrMarks;
  D := DirOf(Wins[W].FileName);
  If (RunDirFixed <> '') And (Cmd <> CM_CHECK) Then
  Begin
    D := RunDirFixed;
    R := QuoteArg(Wins[W].FileName);
  End
  Else R := QuoteArg(NameOf(Wins[W].FileName));
  RunFile := NameOf(Wins[W].FileName);
  Case Cmd Of
    CM_CHECK : If RunTool('PYTHON3', '-m py_compile ' + R, D, RK_CHECK) Then ;
    CM_RUNCON :
      Begin
        A := R;
        If RunArgs <> '' Then A := A + ' ' + RunArgs;
        If ConStart(A, D) Then ;
      End;
  Else
    Begin
      A := PyOptsSp + R;
      If RunArgs <> '' Then A := A + ' ' + RunArgs;
      If RunTool('PYTHON3', A, D, RK_RUN) Then ;
    End;
  End;
  Redraw;
End;

{ ==================================================================== }
{ Debogueur pas a pas (demande 227) : echanges avec PYTHON3              }
{ ==================================================================== }
Var
  DbgNav : Boolean;                    { aller a la ligne d'arret a la prochaine reponse }
  DbgRunW : LongInt;                   { source lance sous le debogueur }
  DbgEditIdx, DbgBpW, DbgBpL : LongInt;  { espion ou point d'arret en cours de modification }

Procedure DelFile(N : String);
Var F : File;
Begin
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  If IOResult <> 0 Then ;
End;

{ ecrire PREFIXE.CMD (points d'arret, espions, ordre Go) puis le drapeau
  PREFIXE.CGO ; si PYTHON3 n'a pas encore lu l'ordre precedent, l'ordre
  attend la minuterie suivante }
Procedure DbgWriteCmd(Go : String);
Var K : LongInt; F : File;
Begin
  If FileExists(DbgPfx + '.CGO') Then
  Begin
    DbgPendNeed := True;
    If Go <> '' Then DbgPendGo := Go;
    Exit;
  End;
  DbgPendNeed := False;
  DbgPendGo := '';
  If Not WOpen(DbgPfx + '.CMD') Then Exit;
  WRaw('B' + Chr(10));
  For K := 0 To BpN - 1 Do
    If BpKeyA[K][1] <> '#' Then
      WRaw('B' + Chr(9) + CpToU8(BpKeyA[K]) + Chr(9) + IStr(BpLine[K]) + Chr(9) + CpToU8(BpCond[K]) + Chr(10));
  WRaw('W' + Chr(10));
  For K := 0 To WaN - 1 Do WRaw('W' + Chr(9) + CpToU8(WaExpr[K]) + Chr(10));
  If Go <> '' Then WRaw('G' + Chr(9) + CpToU8(Go) + Chr(10));
  If WClose Then ;
  Assign(F, DbgPfx + '.CGO');
  {$I-} Rewrite(F, 1); {$I+}
  If IOResult = 0 Then
  Begin
    Close(F);
    If IOResult <> 0 Then ;
  End;
End;

{ points d'arret ou espions changes : PYTHON3 les recoit (arrete : il
  renvoie aussi l'etat, pour les espions) }
Procedure DbgUpdate;
Begin
  If Not DbgSess Then Exit;
  If DbgStopped Then DbgWriteCmd('DUMP') Else DbgWriteCmd('');
End;

{ chemin complet d'un fichier nomme par PYTHON3 (relatif au repertoire
  du programme) }
Function DbgPath(F : String) : String;
Begin
  If (F = '') Or (F[1] = '<') Then DbgPath := F
  Else If ((Length(F) >= 2) And (F[2] = ':')) Or (F[1] = '\') Then DbgPath := FullPath(F)
  Else DbgPath := FullPath(RunDir + F);
End;

{ champ suivant (tabulation) de S a partir de P }
Function TabField(Const S : String; Var P : LongInt) : String;
Var Q : LongInt;
Begin
  Q := P;
  While (Q <= Length(S)) And (S[Q] <> Chr(9)) Do Inc(Q);
  TabField := Copy(S, P, Q - P);
  P := Q + 1;
End;

Function U8Cp(S : String) : String;
Var L : Boolean;
Begin
  L := False;
  U8Cp := U8ToCp(S, L);
End;

Function ValI(S : String) : LongInt;
Var V, E : LongInt;
Begin
  Val(S, V, E);
  If E <> 0 Then V := 0;
  ValI := V;
End;

{ lire une ligne de PREFIXE.OUT (sans la fin de ligne) dans l'etat }
Procedure DbgParseLine(S : String);
Var P, NW : LongInt; K, A : String;
Begin
  If S = '' Then Exit;
  P := 1;
  K := TabField(S, P);
  If K = 'S' Then
  Begin
    DbgReason := TabField(S, P);
    DbgStopLine := ValI(TabField(S, P));
    DbgSelFr := ValI(TabField(S, P));
    DbgStopFile := U8Cp(Copy(S, P, 255));
  End
  Else If (K = 'F') And (DfN < MAXDF) Then
  Begin
    A := TabField(S, P);
    DfLine[DfN] := ValI(TabField(S, P));
    DfFunc[DfN] := U8Cp(TabField(S, P));
    DfFile[DfN] := U8Cp(Copy(S, P, 255));
    Inc(DfN);
  End
  Else If ((K = 'V') Or (K = 'C')) And (DvN < MAXDV) Then
  Begin
    If K = 'V' Then
    Begin
      DvKind[DvN] := 1;
      A := TabField(S, P);
      If A = '' Then A := 'L';
      DvScope[DvN] := A[1];
      DvKids[DvN] := ValI(TabField(S, P));
    End
    Else
    Begin
      { element sans variable : ignore }
      If DvN = 0 Then Exit;
      DvKind[DvN] := 2;
      DvScope[DvN] := DvScope[DvN - 1];
      DvKids[DvN] := -1;
    End;
    DvName[DvN] := U8Cp(TabField(S, P));
    DvType[DvN] := U8Cp(TabField(S, P));
    DvVal[DvN] := U8Cp(Copy(S, P, 255));
    Inc(DvN);
  End
  Else If K = 'W' Then
  Begin
    A := U8Cp(TabField(S, P));
    For NW := 0 To WaN - 1 Do
      If WaExpr[NW] = A Then WaVal[NW] := U8Cp(Copy(S, P, 255));
  End;
End;

Procedure DbgClearState;
Var K : LongInt;
Begin
  DfN := 0; DvN := 0; VrN := 0;
  DbgSelFr := 0;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used Then Wins[K].DbgCur := 0;
End;

{ ouvrir les fenetres du debogueur (Variables, Pile d'appels, Espions)
  sans les mettre devant le source }
Procedure DbgShowWins;
Var W, K, V : LongInt; Chg : Boolean;
Begin
  W := SrcWin;
  Chg := False;
  For K := 0 To 2 Do
  Begin
    Case K Of
      0 : V := VarWin;
      1 : V := StkWin;
    Else V := WatWin;
    End;
    If Not WinOpen(V) Then
    Begin
      Case K Of
        0 : V := NewWin(WK_VARS);
        1 : V := NewWin(WK_STACK);
      Else V := NewWin(WK_WATCH);
      End;
      If V >= 0 Then
      Begin
        Activate(V);
        Chg := True;
      End;
      Case K Of
        0 : VarWin := V;
        1 : StkWin := V;
      Else WatWin := V;
      End;
    End;
  End;
  If Chg Then
  Begin
    DockTools;
    FitEdits;
    UpdateWinMenu;
  End;
  If WinOpen(W) Then Activate(W);
End;

{ fenetre du debogueur seule (menu Deboguer, Fenetres) }
Procedure DbgShowOne(Kind : LongInt);
Begin
  Case Kind Of
    WK_VARS : If ToolWin(VarWin, WK_VARS) >= 0 Then ;
    WK_STACK : If ToolWin(StkWin, WK_STACK) >= 0 Then ;
    WK_WATCH : If ToolWin(WatWin, WK_WATCH) >= 0 Then ;
    WK_BPS : If ToolWin(BpWin, WK_BPS) >= 0 Then ;
  End;
  Redraw;
End;

{ aller a la ligne L du fichier F (ouvert au besoin) ; Cur : marquer la
  ligne ou le programme est arrete }
Function DbgGoTo(F : String; L : LongInt; Cur : Boolean) : LongInt;
Var W : LongInt;
Begin
  DbgGoTo := -1;
  If (F = '') Or (F[1] = '<') Then Exit;
  F := DbgPath(F);
  W := FindDoc(F);
  If W < 0 Then W := OpenDoc(F, True);
  If W < 0 Then Exit;
  If Cur Then Wins[W].DbgCur := L;
  Activate(W);
  GotoLineCol(W, L, 1);
  UpdateWinMenu;
  DbgGoTo := W;
End;

{ PREFIXE.RDY : PYTHON3 est arrete, PREFIXE.OUT decrit l'etat }
Procedure DbgReadOut;
Var S, R : String; K : LongInt;
Begin
  If Not ROpen(DbgPfx + '.OUT') Then Exit;
  DbgClearState;
  For K := 0 To WaN - 1 Do WaVal[K] := '?';
  While RLine(S) Do DbgParseLine(S);
  RClose;
  DelFile(DbgPfx + '.RDY');
  VarRows;
  DbgStopped := True;
  { ligne d'arret (cadre 0) marquee en jaune ; le source y va apres un
    pas ou un point d'arret }
  If DfN > 0 Then
  Begin
    K := FindDoc(DbgPath(DfFile[0]));
    If K >= 0 Then Wins[K].DbgCur := DfLine[0];
  End;
  If DbgNav Then
  Begin
    DbgNav := False;
    If DfN > 0 Then
    Begin
      If DbgGoTo(DfFile[0], DfLine[0], True) < 0 Then ;
    End
    Else If DbgGoTo(DbgStopFile, DbgStopLine, True) < 0 Then ;
  End;
  If DbgReason = 'arret' Then R := Acc('point d''arr^xt')
  Else If DbgReason = 'condition' Then R := Acc('erreur dans la condition')
  Else R := Acc('pas ^a pas');
  StatusMsg := Acc('Arr^xt^e ') + NameOf(DbgStopFile) + ':' + IStr(DbgStopLine) + ' (' + R + ') - ' +
               Acc('F5 continuer, F7/F8 pas ^a pas, Maj+F8 sortir');
  RunStateSet(Acc('Arr^xt ligne ') + IStr(DbgStopLine));
  If WinOpen(VarWin) And (Wins[VarWin].CY >= VrN) Then Wins[VarWin].CY := 0;
  If WinOpen(StkWin) Then Wins[StkWin].CY := DbgSelFr;
  MenuStates;
  Redraw;
End;

{ minuterie : ordre en attente, arret signale par PYTHON3 }
Procedure DbgPoll;
Begin
  If Not DbgSess Then Exit;
  If DbgPendNeed And Not FileExists(DbgPfx + '.CGO') Then DbgWriteCmd(DbgPendGo);
  If FileExists(DbgPfx + '.RDY') Then DbgReadOut;
End;

{ fin du programme debogue (termine ou arrete) }
Procedure DbgEnd;
Begin
  If Not DbgSess Then Exit;
  DbgSess := False;
  DbgStopped := False;
  DbgPendNeed := False;
  DbgClearState;
  DelFile(DbgPfx + '.CMD');
  DelFile(DbgPfx + '.CGO');
  DelFile(DbgPfx + '.OUT');
  DelFile(DbgPfx + '.RDY');
  MenuStates;
  Redraw;
End;

{ lancer le source actif sous le debogueur ; Go : premier ordre (STEP :
  arret a la premiere ligne, CONT : jusqu'a un point d'arret, CURSOR...) }
Procedure DbgStart(Go : String; Cmd : LongInt);
Var W : LongInt; D, R, A : String;
Begin
  W := SrcWin;
  If (W < 0) Or (Wins[W].Caption <> '') Then
  Begin
    ShowMsg(Acc('Aucun programme Python ouvert (Fichier, Ouvrir ou Nouveau).'), Acc('D^eboguer'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Not SaveForRun(W, Cmd) Then Exit;
  If Wins[W].Lang <> LG_PY Then
  Begin
    ShowMsg(NameOf(Wins[W].FileName) + Acc(' n''est pas un programme Python (extension .py).'),
            Acc('D^eboguer'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  ClearErrMarks;
  D := DirOf(Wins[W].FileName);
  If RunDirFixed <> '' Then
  Begin
    D := RunDirFixed;
    R := QuoteArg(Wins[W].FileName);
  End
  Else R := QuoteArg(NameOf(Wins[W].FileName));
  RunFile := NameOf(Wins[W].FileName);
  { fichiers d'echange : dans le repertoire de PYDEV s'il accepte
    l'ecriture, sinon a la racine de C: }
  If DirWritable(ExeDir) Then DbgPfx := ExeDir + 'PYDEVDBG' Else DbgPfx := 'C:\PYDEVDBG';
  DelFile(DbgPfx + '.CMD');
  DelFile(DbgPfx + '.CGO');
  DelFile(DbgPfx + '.OUT');
  DelFile(DbgPfx + '.RDY');
  DbgClearState;
  DbgStopped := False;
  DbgPendNeed := False;
  DbgWriteCmd(Go);
  DbgShowWins;
  A := '-X pydevdbg=' + DbgPfx + ' ' + PyOptsSp + R;
  If RunArgs <> '' Then A := A + ' ' + RunArgs;
  DbgRunW := W;
  DbgNav := True;
  If RunTool('PYTHON3', A, D, RK_RUN) Then
  Begin
    DbgSess := True;
    StatusMsg := Acc('D^ebogage de ') + RunFile;
  End;
  { le source reste devant (la Sortie recoit la frappe d'input() par un
    clic dans sa zone Entree) }
  If WinOpen(W) Then Activate(W);
  MenuStates;
  Redraw;
End;

{ reprendre (STEP, NEXT, OUT, CONT, CURSOR...) ; sans programme : le
  lancer sous le debogueur }
Procedure DbgGo(Go : String; Cmd : LongInt);
Begin
  If Not DbgSess Then
  Begin
    If Go = 'OUT' Then Go := 'CONT';
    DbgStart(Go, Cmd);
    Exit;
  End;
  If Not DbgStopped Then
  Begin
    StatusMsg := Acc('Le programme est en cours : attendez un point d''arr^xt (Maj+F5 : arr^xter).');
    RedrawStatus;
    Exit;
  End;
  DbgStopped := False;
  DbgClearState;
  DbgNav := True;
  DbgWriteCmd(Go);
  RunStateSet('En cours');
  StatusMsg := Acc('En cours...');
  MenuStates;
  Redraw;
End;

{ montrer le cadre I de la pile (variables de ce cadre) }
Procedure DbgFrameGo(I : LongInt);
Begin
  If (I < 0) Or (I >= DfN) Then Exit;
  DbgSelFr := I;
  If DbgGoTo(DfFile[I], DfLine[I], False) < 0 Then ;
  If DbgStopped Then
  Begin
    DbgNav := False;
    DbgWriteCmd('FRAME' + Chr(9) + IStr(I));
  End;
  Redraw;
End;

{ un point d'arret dans un fichier enregistre ? (F5 lance alors le
  programme sous le debogueur) }
Function DbgHasBp : Boolean;
Var K : LongInt;
Begin
  DbgHasBp := False;
  For K := 0 To BpN - 1 Do
    If BpKeyA[K][1] <> '#' Then DbgHasBp := True;
End;

{ point d'arret de la ligne L (1 = premiere) du source W pose ou enleve }
Procedure DbgToggleBpAt(W, L : LongInt);
Var K : LongInt;
Begin
  If (W < 0) Or (Wins[W].Caption <> '') Or (L < 1) Or (L > Wins[W].NLines) Then Exit;
  K := BpFind(W, L);
  If K >= 0 Then
  Begin
    BpRemove(K);
    StatusMsg := Acc('Point d''arr^xt enlev^e (ligne ') + IStr(L) + ').';
  End
  Else If BpSet(W, L, '') Then
    StatusMsg := Acc('Point d''arr^xt ligne ') + IStr(L) + Acc(' (F9 : l''enlever).')
  Else
    StatusMsg := Acc('Trop de points d''arr^xt (') + IStr(MAXBP) + Acc(' au plus).');
  DbgUpdate;
  MenuStates;
  Redraw;
End;

{ ligne du curseur du source actif }
Procedure DbgToggleBp;
Var W : LongInt;
Begin
  W := SrcWin;
  If W >= 0 Then DbgToggleBpAt(W, Wins[W].CY + 1);
End;

{ python -m module arguments }
Procedure RunModule(M : String);
Begin
  M := Trim(M);
  If M = '' Then Exit;
  ModLast := M;
  If Not SaveForRun(-1, 0) Then Exit;
  ClearErrMarks;
  If RunTool('PYTHON3', PyOptsSp + '-m ' + M, RunDirOf, RK_RUN) Then ;
End;

{ envoyer la selection (ou la ligne du curseur) a la console Python ; un
  bloc indente est suivi d'une ligne vide qui le termine dans le REPL }
Procedure SendSelToCon;
Var W, L1, C1, L2, C2, K : LongInt; S, Last : String;
Begin
  W := SrcWin;
  If W < 0 Then Exit;
  If Not ConBusy Then
    If Not ConStart('', RunDirOf) Then Exit;
  If HasSel(W) Then SelRange(W, L1, C1, L2, C2)
  Else
  Begin
    L1 := Wins[W].CY; L2 := L1; C1 := 0; C2 := LineLen(W, L1);
  End;
  If (C2 = 0) And (L2 > L1) Then Dec(L2);
  Last := '';
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If Trim(S) = '' Then Continue;
    InPutC(1, S + #13);
    Last := S;
  End;
  If (Last <> '') And ((Last[1] = ' ') Or (Last[1] = #9) Or (Trim(Last)[Length(Trim(Last))] = ':')) Then
    InPutC(1, #13);
  If WinOpen(ConWin) Then RedrawWin(ConWin);
End;

{ ==================================================================== }
{ Nouveau : modeles de fichiers                                         }
{ ==================================================================== }

Const
  NTPL = 6;
{ ==================================================================== }
{ Aide : textes (accents notes ^e, ^g... voir Acc)                     }
{ ==================================================================== }
{ Les fenetres d'aide sont des fenetres d'edition en lecture seule :
  recherche et copie y marchent comme dans un source ; le rappel du
  langage est colore comme du Python. L'aide courte des mots (F1 sur un
  mot de l'editeur) est la table WordHelp : "mot|signature|role". }

Const
  HLP_IDE = 0; HLP_LANG = 1; HLP_MODS = 2; HLP_KEYS = 3;
  HELP_LINES = 94;
  HelpText : Array[1..HELP_LINES] Of String[100] = (
    '# Python Developer',
    '',
    'Environnement de d^eveloppement Python d''OS2-Zero : programmes Python',
    'dans plusieurs fen^xtres, ex^ecution par PYTHON3.EXE (Python 3.8',
    'd''OS2-Zero), console Python interactive, v^erification de la syntaxe.',
    '',
    '> PYTHON3 est un programme s^epar^e : l''EDI le lance comme on le fait',
    '> ^a l''invite de commandes, avec les m^xmes arguments (python3',
    '> fichier.py, python3 -m module, python3 -i).',
    '',
    '## Fen^xtres',
    '',
    '- **Sources** : une fen^xtre par fichier (Fichier, Nouveau / Ouvrir).',
    '  Num^eros de ligne, retrait automatique de Python, parenth^gses',
    '  correspondantes, coloration de Python (.py .pyw).',
    '- **Explorateur** : l''arbre du dossier ouvert par Fichier, Ouvrir un',
    '  dossier (sans __pycache__). Double-clic : ouvrir le fichier.',
    '- **Sortie** : ce qu''^ecrit le programme (print, erreurs), en direct.',
    '  Un clic sur une ligne File "C:\DOSSIER\APP.PY", line 12 d''un',
    '  traceback ouvre le fichier ^a cette ligne. La zone Entr^ee envoie une',
    '  ligne au programme (input(), sys.stdin) ; sans programme en cours,',
    '  elle lance une commande : python -V, conda list, dir, cls.',
    '- **Console Python** : l''interpr^eteur interactif (>>>), toujours pr^et',
    '  ; Ex^ecuter dans la console garde les variables du programme ;',
    '  Ctrl+Entr^ee dans un source y envoie la s^election ou la ligne.',
    '',
    '## Ex^ecuter',
    '',
    '- F5 : python fichier.py (le source actif, enregistr^e avant)',
    '- Ctrl+F5 : arguments, puis ex^ecuter',
    '- Maj+F5 : arr^xter le programme (aussi une boucle infinie)',
    '- Ctrl+F9 : python -m py_compile (v^erifier la syntaxe sans ex^ecuter ;',
    '  l''erreur est marqu^ee dans le source, colonne comprise)',
    '- Ex^ecuter un module... : python -m module (this, json.tool...)',
    '- F11 : console Python ; Ex^ecuter dans la console : python -i fichier',
    '',
    '## D^eboguer (pas ^a pas)',
    '',
    '- F9 ou un clic dans la marge : point d''arr^xt sur la ligne (disque',
    '  rouge) ; Maj+F9 : point d''arr^xt conditionnel (expression Python).',
    '- Maj+F7 : d^emarrer (jusqu''au premier point d''arr^xt) ; F5 :',
    '  continuer ; F7 : pas ^a pas d^etaill^e (entre dans les fonctions) ;',
    '  F8 : pas ^a pas principal ; Maj+F8 : sortir de la fonction ; F4 :',
    '  ex^ecuter jusqu''au curseur ; Maj+F5 : arr^xter.',
    '- La ligne o^u le programme est arr^xt^e est surlign^ee en jaune.',
    '- Variables : locales et globales ; + ou Entr^ee d^eveloppe une liste,',
    '  un dictionnaire, un objet. Pile d''appels : double-clic sur un cadre',
    '  pour voir ses variables. Espions (Ctrl+W) : expressions ^evalu^ees ^a',
    '  chaque arr^xt.',
    '- La sortie et input() du programme passent toujours par la Sortie.',
    '',
    'Le r^epertoire courant du programme est celui du fichier (ou celui des',
    'Options). Les programmes tournent sans bloquer le bureau : on peut',
    'continuer d''^editer pendant l''ex^ecution.',
    '',
    '## Fichiers',
    '',
    'Les fichiers sont lus et ^ecrits en UTF-8 (avec ou sans BOM), sinon en',
    'CP850 ; les fins de ligne LF ou CR LF du fichier sont gard^ees. Un',
    'fichier qui a des lignes de plus de 250 caract^gres, ou des caract^gres',
    'absents de la page 850, s''ouvre en lecture seule. Menu ^Edition, Fins',
    'de ligne et Encodage pour les changer. Fichier, Exemples ouvre les',
    'exemples de C:\PYTHON.',
    '',
    '## T^el^echarger un projet',
    '',
    'Fichier, T^el^echarger un projet ouvre la bo^ite T^el^echarger des projets :',
    'les d^ep^ots Git ^a t^el^echarger, avec leur adresse et leur dossier de',
    'destination. corail-yellow (des utilitaires en ligne de commande',
    '^ecrits en Python) y est d^ej^a : C:\SOURCE\corail-yellow.',
    '',
    '- **T^el^echarger** : GIT.EXE clone adresse dossier, dans la Sortie, sans',
    '  bloquer le bureau ; un d^ep^ot d^ej^a t^el^echarg^e est mis ^a jour (git',
    '  pull). Puis le dossier s''ouvre dans l''explorateur.',
    '- **Ajouter...**, **Modifier...** : nom, adresse du d^ep^ot Git et dossier',
    '  de destination (par d^efaut C:\SOURCE\nom).',
    '- **Supprimer** : retire le projet de la liste, sans effacer de fichier.',
    '',
    'La liste est gard^ee dans OS2.INI (PYDEV). Proxy : SET',
    'HTTPS_PROXY=http://h^ote:port ou git config --global http.proxy.',
    '',
    '## R^eglages',
    '',
    'Outils, Options : chemin de PYTHON3.EXE (vide : PATH, puis le',
    'r^epertoire de l''EDI, puis C:\), options de python (-u, -X ...),',
    'arguments du programme, r^epertoire de travail, tabulations (4',
    'espaces par d^efaut), th^eme. Ils sont gard^es dans OS2.INI',
    '(application PYDEV).',
    '',
    '## Outils',
    '',
    'ZeroConda (C:\ZCONDA.EXE) g^ere les paquets Python ; Commande conda...',
    'lance CONDA.EXE dans la Sortie ; Version de Python montre sys.version',
    'et sys.path ; Fen^xtre de commandes ouvre CMD.EXE dans le dossier.');

  LANG_LINES = 83;
  LangText : Array[1..LANG_LINES] Of String[90] = (
    '# Rappel du langage Python (Python 3.8)',
    '',
    '# Variables et types',
    'n = 42; x = 3.14; z = 2 + 3j; nom = "Ada"; ok = True; rien = None',
    'liste = [1, 2, 3]; t = (1, "a"); d = {"cle": 1}; e = {1, 2}',
    'b = b"octets"; brut = r"C:\dossier"; f = f"{nom} a {n:>4} ans"',
    'texte = """plusieurs',
    'lignes"""',
    '',
    '# Operateurs',
    'a // b; a % b; a ** b; a == b; a is None; x in liste; not ok',
    'cond = "oui" if ok else "non"     # expression conditionnelle',
    'if (m := len(liste)) > 2: print(m)  # affectation dans une expression',
    '',
    '# Controle',
    'if n > 10:',
    '    print("grand")',
    'elif n > 5:',
    '    print("moyen")',
    'else:',
    '    print("petit")',
    'for i in range(10):',
    '    if i == 5: break',
    '    if i % 2: continue',
    'else:',
    '    pass                         # sans break',
    'while n > 0:',
    '    n -= 1',
    '',
    '# Fonctions',
    'def aire(l, h=1, *args, cle=None, **kw):',
    '    """Docstring : aide de la fonction."""',
    '    return l * h',
    'carre = lambda v: v * v',
    'def compteur():',
    '    yield 1; yield 2              # generateur',
    '',
    '# Comprehensions',
    'carres = [i * i for i in range(5) if i % 2 == 0]',
    'inv = {v: k for k, v in d.items()}; s = sum(i for i in range(9))',
    '',
    '# Classes',
    'class Point:',
    '    def __init__(self, x, y):',
    '        self.x, self.y = x, y',
    '    def __repr__(self):',
    '        return f"Point({self.x}, {self.y})"',
    'class Point3(Point):',
    '    def __init__(self, x, y, z):',
    '        super().__init__(x, y); self.z = z',
    '',
    '# Exceptions',
    'try:',
    '    v = int("abc")',
    'except ValueError as err:',
    '    print("erreur :", err)',
    'finally:',
    '    print("toujours")',
    'raise RuntimeError("message")',
    '',
    '# Fichiers et with',
    'with open("donnees.txt", "w", encoding="utf-8") as fic:',
    '    fic.write("ligne\n")',
    'with open("donnees.txt") as fic:',
    '    for ligne in fic: print(ligne.rstrip())',
    '',
    '# Modules',
    'import math, sys, os, random, json, re, time',
    'from collections import Counter, deque, defaultdict',
    'print(math.sqrt(2), sys.argv, os.getcwd())',
    '',
    '# Entrees et sorties',
    'nom = input("Votre nom ? ")',
    'print("Bonjour", nom, sep=", ", end="!\n")',
    '',
    '# Programme principal',
    'def main():',
    '    print("Bonjour depuis Python")',
    'if __name__ == "__main__":',
    '    main()',
    '',
    '# Python Developer ex^ecute ce code par PYTHON3.EXE (Python 3.8 d''OS2-Zero),',
    '# compatible CPython et pouvant comporter quelques diff^erences.');

  MODS_LINES = 44;
  ModsText : Array[1..MODS_LINES] Of String[96] = (
    '# Fonctions int^egr^ees et modules de Python',
    '',
    'F1 sur un mot d''un source montre l''aide courte du mot (signature et r^ole).',
    '',
    '## Fonctions int^egr^ees',
    '',
    '- abs all any ascii bin bool breakpoint bytearray bytes callable chr',
    '- classmethod compile complex delattr dict dir divmod enumerate eval',
    '- exec filter float format frozenset getattr globals hasattr hash help',
    '- hex id input int isinstance issubclass iter len list locals map max',
    '- memoryview min next object oct open ord pow print property range',
    '- repr reversed round set setattr slice sorted staticmethod str sum',
    '- super tuple type vars zip __import__',
    '',
    '## Mots r^eserv^es',
    '',
    '- False None True and as assert async await break class continue def',
    '- del elif else except finally for from global if import in is lambda',
    '- nonlocal not or pass raise return try while with yield',
    '',
    '## Modules courants',
    '',
    '- math : sqrt, sin, cos, pi, e, floor, ceil, gcd, factorial, log',
    '- random : random, randint, choice, shuffle, seed',
    '- sys : argv, path, version, exit, stdin, stdout, stderr',
    '- os, os.path : getcwd, listdir, mkdir, remove, join, exists',
    '- time : time, sleep, localtime, strftime',
    '- json : dumps, loads, dump, load',
    '- re : match, search, findall, sub, compile',
    '- collections : Counter, deque, defaultdict, namedtuple, OrderedDict',
    '- itertools : count, cycle, permutations, combinations, product',
    '- functools : reduce, lru_cache, partial',
    '- string, textwrap, struct, datetime, fractions, decimal, statistics',
    '',
    '## Ex^ecuter un module',
    '',
    'Ex^ecuter, Ex^ecuter un module... lance python -m module : par exemple',
    '`this` (le Zen de Python), `py_compile fichier.py`, `json.tool',
    'donnees.json`, `timeit "sum(range(100))"`.',
    '',
    '## Paquets',
    '',
    'Outils, ZeroConda (C:\ZCONDA.EXE) ou Commande conda... (CONDA.EXE)',
    'installent et listent les paquets Python d''OS2-Zero.');

  KEYS_LINES = 66;
  KeysText : Array[1..KEYS_LINES] Of String[90] = (
    '# Raccourcis clavier',
    '',
    '## Fichier',
    '',
    '- Ctrl+N : nouveau programme Python       - Ctrl+O : ouvrir',
    '- Ctrl+S ou F2 : enregistrer              - Ctrl+F4 : fermer la fen^xtre',
    '- Alt+F4 ou Alt+X : quitter',
    '',
    '## ^Edition',
    '',
    '- Ctrl+Z : annuler                        - Ctrl+Y : r^etablir',
    '- Ctrl+X, Ctrl+C, Ctrl+V : couper, copier, coller (aussi Maj+Suppr,',
    '  Ctrl+Inser, Maj+Inser)',
    '- Ctrl+A : tout s^electionner              - Ctrl+D : supprimer la ligne',
    '- Ctrl+K ou Ctrl+/ : commenter (#)        - Ctrl+U : d^ecommenter',
    '- Tab, Maj+Tab : d^ecaler le bloc s^electionn^e (4 espaces)',
    '- Ctrl+B : aller ^a la parenth^gse correspondante',
    '- Inser : insertion / remplacement',
    '- Ctrl+Gauche, Ctrl+Droite : mot pr^ec^edent, suivant',
    '- Ctrl+Origine, Ctrl+Fin : d^ebut, fin du fichier',
    '',
    '## Rechercher',
    '',
    '- Ctrl+F : rechercher                     - F3 : suivant',
    '- Ctrl+H : remplacer                      - Ctrl+G : aller ^a la ligne',
    '',
    '## Ex^ecuter',
    '',
    '- F5 : python fichier.py                  - Ctrl+F5 ou Ctrl+R : arguments',
    '- Maj+F5 : arr^xter                         - Ctrl+F9 : v^erifier la syntaxe',
    '- F11 : console Python                    - Ctrl+Entr^ee : envoyer ^a la console',
    '- F12 : fen^xtre Sortie',
    '- Ctrl+F8, Ctrl+F7 : position suivante, pr^ec^edente de la Sortie',
    '',
    '## D^eboguer',
    '',
    '- Maj+F7 : d^emarrer                       - F5 : continuer (arr^xt^e)',
    '- F7 : pas ^a pas d^etaill^e                - F8 : pas ^a pas principal',
    '- Maj+F8 : sortir de la fonction          - F4 : jusqu''au curseur',
    '- F9 : point d''arr^xt                      - Maj+F9 : point conditionnel',
    '- Ctrl+W : ajouter un espion              - Suppr : enlever (Espions, liste)',
    '',
    '## Fen^xtres',
    '',
    '- Ctrl+F6 ou Ctrl+Tab : fen^xtre suivante',
    '- Maj+F4 : mosa^tque                        - Maj+F3 : cascade',
    '- Alt+0 : liste des fen^xtres',
    '',
    '## Sortie et Console',
    '',
    '- Entr^ee : envoyer la ligne tap^ee au programme (input()) ou ^a la',
    '  console ; Sortie sans programme : ex^ecuter la commande (python,',
    '  conda, cls, une commande du syst^gme)',
    '- Ctrl+C : copier la s^election, ou arr^xter le programme s''il n''y a pas',
    '  de s^election (comme ^a l''invite de commandes)',
    '- clic sur File "...", line N (traceback) : ouvrir le fichier ^a la ligne',
    '- Fl^eche haut / bas : lignes pr^ec^edentes',
    '',
    '## Aide',
    '',
    '- F1 : aide sur le mot du curseur (fonction int^egr^ee, mot r^eserv^e) ;',
    '  sinon aide de l''EDI',
    '- Maj+F1 : rappel du langage Python',
    '',
    'PYTHON3 est compatible CPython 3.8 et peut comporter quelques ajouts ou',
    'diff^erences par rapport ^a l''original.');

  { aide courte des mots : "mot|signature|role" }
  NWHELP = 79;
  WordHelp : Array[0..NWHELP - 1] Of String[200] = (
    'print|print(*objets, sep='' '', end=''\n'', file=sys.stdout)|Affiche les objets s^epar^es par sep et suivis de end.',
    'input|input(invite='''')|Affiche l''invite puis lit une ligne de l''entr^ee standard (sans la fin de ligne).',
    'len|len(s)|Nombre d''^el^ements d''une s^equence ou d''une collection (cha^ine, liste, dict...).',
    'range|range(fin) / range(d^ebut, fin, pas=1)|Suite d''entiers de d^ebut ^a fin - 1 (objet parcourable).',
    'int|int(x=0) / int(cha^ine, base=10)|Entier construit ^a partir d''un nombre ou d''une cha^ine.',
    'float|float(x=0.0)|Nombre ^a virgule flottante construit ^a partir d''un nombre ou d''une cha^ine.',
    'str|str(objet='''')|Cha^ine de caract^gres repr^esentant l''objet (pour l''affichage).',
    'list|list(parcourable=())|Nouvelle liste (s^equence modifiable).',
    'dict|dict(**cles) / dict(paires)|Nouveau dictionnaire (table cl^e -> valeur).',
    'tuple|tuple(parcourable=())|Nouveau n-uplet (s^equence non modifiable).',
    'set|set(parcourable=())|Nouvel ensemble (^el^ements uniques, sans ordre).',
    'frozenset|frozenset(parcourable=())|Ensemble non modifiable.',
    'bool|bool(x=False)|Valeur de v^erit^e de x (True ou False).',
    'abs|abs(x)|Valeur absolue d''un nombre (module d''un complexe).',
    'all|all(parcourable)|Vrai si tous les ^el^ements sont vrais (ou si c''est vide).',
    'any|any(parcourable)|Vrai si au moins un ^el^ement est vrai.',
    'sum|sum(parcourable, d^ebut=0)|Somme des ^el^ements.',
    'min|min(parcourable, key=None) / min(a, b, ...)|Plus petit ^el^ement.',
    'max|max(parcourable, key=None) / max(a, b, ...)|Plus grand ^el^ement.',
    'sorted|sorted(parcourable, key=None, reverse=False)|Nouvelle liste tri^ee.',
    'reversed|reversed(s^equence)|It^erateur qui parcourt la s^equence ^a l''envers.',
    'enumerate|enumerate(parcourable, start=0)|Paires (indice, ^el^ement).',
    'zip|zip(*parcourables)|n-uplets form^es des ^el^ements de m^xme rang.',
    'map|map(fonction, parcourable, ...)|Applique la fonction ^a chaque ^el^ement (it^erateur).',
    'filter|filter(fonction, parcourable)|^El^ements pour lesquels la fonction est vraie (it^erateur).',
    'open|open(fichier, mode=''r'', encoding=None)|Ouvre un fichier ; modes r, w, a, b, + ; s''emploie avec with.',
    'type|type(objet)|Type (classe) de l''objet ; type(nom, bases, dict) cr^ee une classe.',
    'isinstance|isinstance(objet, classe)|Vrai si l''objet est une instance de la classe (ou d''un n-uplet de classes).',
    'issubclass|issubclass(classe, base)|Vrai si classe d^erive de base.',
    'round|round(x, ndigits=None)|Arrondi (au pair le plus proche pour .5).',
    'pow|pow(x, y, mod=None)|x puissance y (modulo mod).',
    'divmod|divmod(a, b)|Couple (a // b, a % b).',
    'chr|chr(i)|Caract^gre de code Unicode i.',
    'ord|ord(c)|Code Unicode du caract^gre c.',
    'hex|hex(i)|Cha^ine hexad^ecimale ''0x...'' de l''entier.',
    'bin|bin(i)|Cha^ine binaire ''0b...'' de l''entier.',
    'oct|oct(i)|Cha^ine octale ''0o...'' de l''entier.',
    'repr|repr(objet)|Repr^esentation de l''objet pour le programmeur.',
    'format|format(valeur, sp^ecification='''')|Mise en forme (comme dans les f-strings : ''>8.2f'').',
    'dir|dir(objet)|Noms (attributs) de l''objet ; sans argument : noms locaux.',
    'help|help(objet)|Aide de l''objet (docstring) dans la console.',
    'id|id(objet)|Identit^e (adresse) de l''objet.',
    'hash|hash(objet)|Valeur de hachage de l''objet.',
    'iter|iter(objet)|It^erateur sur l''objet.',
    'next|next(it^erateur, d^efaut)|^El^ement suivant ; StopIteration ^a la fin (sauf d^efaut).',
    'getattr|getattr(objet, nom, d^efaut)|Attribut nomm^e de l''objet.',
    'setattr|setattr(objet, nom, valeur)|Donne une valeur ^a l''attribut nomm^e.',
    'hasattr|hasattr(objet, nom)|Vrai si l''objet a cet attribut.',
    'eval|eval(expression, globals=None, locals=None)|Valeur d''une expression Python ^ecrite dans une cha^ine.',
    'exec|exec(code, globals=None, locals=None)|Ex^ecute des instructions Python ^ecrites dans une cha^ine.',
    'super|super()|Objet qui donne acc^gs aux m^ethodes de la classe parente.',
    'property|property(fget, fset, fdel, doc)|Attribut calcul^e (souvent en d^ecorateur @property).',
    'staticmethod|@staticmethod|M^ethode sans self.',
    'classmethod|@classmethod|M^ethode qui re^coit la classe (cls) au lieu de l''instance.',
    'def|def nom(param^gtres): ...|D^efinit une fonction ; return rend sa valeur.',
    'class|class Nom(Base): ...|D^efinit une classe ; __init__ initialise les instances.',
    'if|if condition: ... elif ...: ... else: ...|Ex^ecution conditionnelle.',
    'for|for nom in parcourable: ... else: ...|Boucle sur les ^el^ements ; else si la boucle finit sans break.',
    'while|while condition: ... else: ...|Boucle tant que la condition est vraie.',
    'try|try: ... except Erreur as e: ... else: ... finally: ...|Intercepte les exceptions.',
    'except|except Classe as nom:|Clause qui traite une exception de cette classe.',
    'raise|raise Exception(''message'')|L^eve une exception.',
    'with|with expression as nom: ...|Gestionnaire de contexte (fichier ferm^e ^a la sortie du bloc).',
    'import|import module / import module as nom|Charge un module.',
    'from|from module import nom, ...|Importe des noms d''un module.',
    'return|return valeur|Termine la fonction et rend la valeur (None sans valeur).',
    'yield|yield valeur|Fait de la fonction un g^en^erateur et produit une valeur.',
    'lambda|lambda param^gtres: expression|Petite fonction anonyme.',
    'global|global nom|Le nom d^esigne la variable du module.',
    'nonlocal|nonlocal nom|Le nom d^esigne la variable de la fonction englobante.',
    'pass|pass|Instruction vide.',
    'break|break|Sort de la boucle la plus proche.',
    'continue|continue|Passe au tour suivant de la boucle.',
    'assert|assert condition, message|L^eve AssertionError si la condition est fausse.',
    'del|del nom / del liste[i]|Supprime un nom, un ^el^ement ou un attribut.',
    'self|self|Premier param^gtre d''une m^ethode : l''instance.',
    'None|None|Absence de valeur.',
    'True|True / False|Valeurs bool^eennes.',
    'False|True / False|Valeurs bool^eennes.');
Function HelpCount(Which : LongInt) : LongInt;
Begin
  Case Which Of
    HLP_LANG : HelpCount := LANG_LINES;
    HLP_MODS : HelpCount := MODS_LINES;
    HLP_KEYS : HelpCount := KEYS_LINES;
  Else
    HelpCount := HELP_LINES;
  End;
End;

Function HelpLine(Which, K : LongInt) : String;
Begin
  Case Which Of
    HLP_LANG : HelpLine := Acc(LangText[K]);
    HLP_MODS : HelpLine := Acc(ModsText[K]);
    HLP_KEYS : HelpLine := Acc(KeysText[K]);
  Else
    HelpLine := Acc(HelpText[K]);
  End;
End;

Function FindCaption(C : String) : LongInt;
Var K : LongInt;
Begin
  FindCaption := -1;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].Caption = C) Then FindCaption := K;
End;

{ texte d'aide : les paragraphes sont recomposes a la largeur de la
  fenetre (mots), les elements de liste "- " et les citations "> "
  gardent leur retrait ; le rappel du langage (du code) n'est pas coupe }
Var
  RfW, RfL, RfLim : LongInt;           { fenetre, ligne suivante, largeur }
  RfT : String;                        { ligne en cours }
  RfCont : String[4];                  { debut des lignes suivantes du paragraphe }
  RfKind : Char;                       { ' ' aucun, 'p' texte, '-' liste, '>' citation }
  RfOk : Boolean;

Procedure RfEmit(S : String);
Begin
  If Not RfOk Then Exit;
  RfOk := DocIns(RfW, RfL, S);
  Inc(RfL);
End;

Procedure RfFlush;
Begin
  If RfKind <> ' ' Then RfEmit(TrimR(RfT));
  RfT := ''; RfKind := ' ';
End;

Procedure RfWords(S : String);
Var P : LongInt; Wd : String;
Begin
  S := Trim(S);
  While S <> '' Do
  Begin
    P := Pos(' ', S);
    If P = 0 Then P := Length(S) + 1;
    Wd := Copy(S, 1, P - 1);
    S := Trim(Copy(S, P + 1, 255));
    If (Length(RfT) > Length(RfCont)) And (Length(RfT) + 1 + Length(Wd) > RfLim) Then
    Begin
      RfEmit(TrimR(RfT));
      RfT := RfCont + Wd;
    End
    Else If (RfT = '') Or (RfT[Length(RfT)] = ' ') Then RfT := RfT + Wd
    Else RfT := RfT + ' ' + Wd;
  End;
End;

Procedure RfLine(S : String);
Var B : String;
Begin
  B := Copy(S, 1, 2);
  If (Trim(S) = '') Or (S[1] = '#') Or (Copy(S, 1, 3) = '```') Or (S[1] = '|') Then
  Begin
    RfFlush;
    RfEmit(S);
  End
  Else If B = '- ' Then
  Begin
    RfFlush;
    RfKind := '-'; RfT := '- '; RfCont := '  ';
    RfWords(Copy(S, 3, 255));
  End
  Else If B = '> ' Then
  Begin
    If RfKind <> '>' Then
    Begin
      RfFlush;
      RfKind := '>'; RfT := '> '; RfCont := '> ';
    End;
    RfWords(Copy(S, 3, 255));
  End
  Else If (B = '  ') And (RfKind = '-') Then RfWords(S)
  Else
  Begin
    If RfKind <> 'p' Then
    Begin
      RfFlush;
      RfKind := 'p'; RfT := ''; RfCont := '';
    End;
    RfWords(S);
  End;
End;

Procedure ShowTextWin(Cap : String; Which : LongInt);
Var W, K, N, P, Q, R, Ht : LongInt; S : String;
Begin
  W := FindCaption(Cap);
  If W >= 0 Then
  Begin
    Activate(W);
    Exit;
  End;
  W := NewFilledDoc(200);
  If W < 0 Then Exit;
  UndoOff := True;
  N := HelpCount(Which);
  Wins[W].Caption := Cap;
  If Which = HLP_LANG Then Wins[W].Lang := LG_PY Else Wins[W].Lang := LG_TEXT;
  { toute la largeur des sources }
  If Not Wins[W].Max Then
  Begin
    EditArea(P, Q, R, Ht);
    Wins[W].X := P; Wins[W].W := R;
    Wins[W].Y := Q; Wins[W].H := Ht;
  End;
  RfW := W; RfL := 0; RfOk := True; RfT := ''; RfKind := ' '; RfCont := '';
  RfLim := MaxI(40, Cols(W) - 1);
  For K := 1 To N Do
  Begin
    If Not RfOk Then Break;
    S := HelpLine(Which, K);
    If Which = HLP_LANG Then
    Begin
      RfEmit(S);
      Continue;
    End;
    { raccourcis sur deux colonnes : un element par ligne }
    P := Pos('   - ', S);
    If (Which = HLP_KEYS) And (Copy(S, 1, 2) = '- ') And (P > 0) Then
    Begin
      RfLine(TrimR(Copy(S, 1, P - 1)));
      RfLine(Trim(Copy(S, P, 255)));
    End
    Else RfLine(S);
  End;
  RfFlush;
  UndoOff := False;
  Wins[W].ReadOnly := True;
  Wins[W].RoWhy := 'aide';
  Wins[W].Modified := False;
  Activate(W);
  UpdateWinMenu;
End;

{ ==================================================================== }
{ Boites : dessin commun                                                }
{ ==================================================================== }

Const
  { identificateurs des controles des boites }
  ID_DREM = 3;
  ID_OPY = 30; ID_ODIR = 31; ID_OOPTS = 33; ID_OARGS = 34; ID_OTAB = 35; ID_OTABS = 36;
  ID_OTH0 = 37; ID_OTH1 = 38; ID_OTH2 = 39; ID_OSAVE = 40; ID_OCLR = 41; ID_ODEF = 43;
  ID_OGRP = 44; ID_OGRP2 = 45; ID_OLINES = 46;
  ID_FTEXT = 50; ID_FREPL = 51; ID_FCASE = 52; ID_FWORD = 53; ID_FREP = 54; ID_FALL = 55;
  WM_REACTIVATE = $1015;               { message propre : cadre actif et repeint }

Procedure ABox(Hps, Hh, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Rc[0] := X1; Rc[1] := Hh - Y2; Rc[2] := X2; Rc[3] := Hh - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure ALn(Hps, Hh, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Hh - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Hh - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ cadre plein C, contour L }
Procedure FBox(Hps, Hh, X1, Y1, X2, Y2, C, L : LongInt);
Begin
  ABox(Hps, Hh, X1, Y1, X2, Y2, C);
  ALn(Hps, Hh, X1, Y1, X2 - 1, Y1, L);
  ALn(Hps, Hh, X2 - 1, Y1, X2 - 1, Y2 - 1, L);
  ALn(Hps, Hh, X2 - 1, Y2 - 1, X1, Y2 - 1, L);
  ALn(Hps, Hh, X1, Y2 - 1, X1, Y1, L);
End;

Procedure DlgText(Hps, Hh, X, Y : LongInt; S : String; Fg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Hh - Y - CHH; Rc[2] := X + Length(S) * CHW; Rc[3] := Hh - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, CLR_PALEGRAY, 0);
End;

{ fermer une boite : la fenetre principale est activee AVANT la destruction ;
  si l'activation lui revenait par la destruction seule, PMWIN la donnerait
  sans WM_ACTIVATE et son titre resterait gris }
Procedure KillBox(Fr : LongInt);
Begin
  If Fr = 0 Then Exit;
  If Not TestMode Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinDestroyWindow(Fr);
  If Not TestMode Then Dummy := WinPostMsg(Client, WM_REACTIVATE, 0, 0);
End;

{ boite centree (cadre a bordure de dialogue) ; Cl : zone client }
Function OpenBox(Cls, Title : String; Wd, Ht : LongInt; Var Cl : LongInt) : LongInt;
Var Fl, Fr, Sw, Sh : LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  Cl := 0;
  Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z(Cls), Z2(Title), 0, 0, 0, LongInt(@Cl));
  If Fr <> 0 Then
  Begin
    Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
    Dummy := WinSetWindowPos(Fr, HWND_TOP, MaxI(0, (Sw - Wd) Div 2), MaxI(0, (Sh - Ht) Div 2), Wd, Ht,
                             SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
    Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
  End;
  OpenBox := Fr;
End;

Function MkButton(H, Id, X, Y, Wd : LongInt; S : String; Def : Boolean) : LongInt;
Var St : LongInt;
Begin
  St := WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  MkButton := WinCreateWindow(H, WC_BUTTON, Z(S), St, X, Y, Wd, 26, H, HWND_TOP, Id, 0, 0);
End;

Function MkCheck(H, Id, X, Y, Wd : LongInt; S : String; On : Boolean) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(H, WC_BUTTON, Z(S), WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX, X, Y, Wd, 20, H, HWND_TOP, Id, 0, 0);
  If On Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
  MkCheck := C;
End;

Function MkRadio(H, Id, X, Y, Wd : LongInt; S : String; On, First : Boolean) : LongInt;
Var C, St : LongInt;
Begin
  St := WS_VISIBLE Or WS_TABSTOP Or BS_AUTORADIOBUTTON;
  If First Then St := St Or WS_GROUP;
  C := WinCreateWindow(H, WC_BUTTON, Z(S), St, X, Y, Wd, 20, H, HWND_TOP, Id, 0, 0);
  If On Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
  MkRadio := C;
End;

Function MkEntry(H, Id, X, Y, Wd : LongInt; S : String) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, Wd, 18,
                       H, HWND_TOP, Id, 0, 0);
  Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 250, 0);
  Dummy := WinSetWindowText(C, Z(S));
  MkEntry := C;
End;

Function CtlText(H, Id : LongInt) : String;
Begin
  WrB(LongInt(@TxtBuf), 0);
  Dummy := WinQueryWindowText(WinWindowFromID(H, Id), 255, LongInt(@TxtBuf));
  CtlText := Trim(GetZ(LongInt(@TxtBuf)));
End;

Function CtlChecked(H, Id : LongInt) : Boolean;
Begin
  CtlChecked := WinSendMsg(WinWindowFromID(H, Id), BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure SetCheck(H, Id : LongInt; On : Boolean);
Begin
  If On Then Dummy := WinSendMsg(WinWindowFromID(H, Id), BM_SETCHECK, 1, 0)
  Else Dummy := WinSendMsg(WinWindowFromID(H, Id), BM_SETCHECK, 0, 0);
End;

Function KeyDown(Mp1 : LongInt) : Boolean;
Begin
  KeyDown := ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0);
End;

{ ==================================================================== }
{ A propos : deux serpents bleu et jaune dessines (logo de l'EDI)       }
{ ==================================================================== }

{ un serpent : corps en "S" fait de rectangles, tete et oeil ; Flip :
  tourne d'un demi-tour (le second serpent) }
Procedure Snake(Hps, Hh, X, Y, C, D : LongInt; Flip : Boolean);
Var K : LongInt; R : Array[0..15] Of LongInt;
Const
  { tete (avec l'oeil), corps et queue dans un carre de 60 x 60 ; le
    second serpent est le premier tourne d'un demi-tour : ils
    s'emboitent comme dans l'embleme de Python }
  SB : Array[0..15] Of LongInt = (16, 0, 44, 14, 0, 14, 44, 28, 0, 28, 14, 44, 20, 4, 26, 10);
Begin
  For K := 0 To 3 Do
  Begin
    If Flip Then
    Begin
      R[K * 4] := 60 - SB[K * 4 + 2]; R[K * 4 + 1] := 60 - SB[K * 4 + 3];
      R[K * 4 + 2] := 60 - SB[K * 4]; R[K * 4 + 3] := 60 - SB[K * 4 + 1];
    End
    Else
    Begin
      R[K * 4] := SB[K * 4]; R[K * 4 + 1] := SB[K * 4 + 1];
      R[K * 4 + 2] := SB[K * 4 + 2]; R[K * 4 + 3] := SB[K * 4 + 3];
    End;
  End;
  { ombre, puis les trois blocs (echelle 2) }
  For K := 0 To 2 Do
    ABox(Hps, Hh, X + R[K * 4] * 2 + 3, Y + R[K * 4 + 1] * 2 + 3, X + R[K * 4 + 2] * 2 + 3, Y + R[K * 4 + 3] * 2 + 3,
         CLR_DARKGRAY);
  For K := 0 To 2 Do
    ABox(Hps, Hh, X + R[K * 4] * 2, Y + R[K * 4 + 1] * 2, X + R[K * 4 + 2] * 2, Y + R[K * 4 + 3] * 2, D);
  For K := 0 To 2 Do
    ABox(Hps, Hh, X + R[K * 4] * 2 + 2, Y + R[K * 4 + 1] * 2 + 2, X + R[K * 4 + 2] * 2 - 2, Y + R[K * 4 + 3] * 2 - 2, C);
  { jonctions sans bordure entre les blocs }
  If Flip Then
  Begin
    ABox(Hps, Hh, X + (60 - 44) * 2 + 2, Y + (60 - 14) * 2 - 3, X + (60 - 16) * 2 - 2, Y + (60 - 14) * 2 + 3, C);
    ABox(Hps, Hh, X + (60 - 14) * 2 + 2, Y + (60 - 28) * 2 - 3, X + 60 * 2 - 2, Y + (60 - 28) * 2 + 3, C);
  End
  Else
  Begin
    ABox(Hps, Hh, X + 16 * 2 + 2, Y + 14 * 2 - 3, X + 44 * 2 - 2, Y + 14 * 2 + 3, C);
    ABox(Hps, Hh, X + 2, Y + 28 * 2 - 3, X + 14 * 2 - 2, Y + 28 * 2 + 3, C);
  End;
  { oeil }
  ABox(Hps, Hh, X + R[12] * 2, Y + R[13] * 2, X + R[14] * 2, Y + R[15] * 2, CLR_WHITE);
End;

Procedure DrawLogo(Hps, Hh, X, Y : LongInt);
Begin
  Snake(Hps, Hh, X, Y, CLR_BLUE, CLR_DARKBLUE, False);
  Snake(Hps, Hh, X, Y, CLR_YELLOW, CLR_BROWN, True);
End;

Function AboutProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, X : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  AboutProc := 0;
  Case Msg Of
    WM_CREATE : Dummy := MkButton(H, ID_DOK, 380, 10, 90, 'OK', True);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DrawLogo(Hps, Hh, 12, 24);
        X := 150;
        DlgText(Hps, Hh, X, 14, PRODUCT, CLR_DARKBLUE);
        DlgText(Hps, Hh, X, 32, 'Version ' + VERSION, CLR_BLACK);
        DlgText(Hps, Hh, X, 54, Acc('Environnement de d^eveloppement Python'), CLR_BLACK);
        DlgText(Hps, Hh, X, 72, 'pour OS2-Zero : PYTHON3 (Python 3.8).', CLR_BLACK);
        DlgText(Hps, Hh, X, 96, 'PYTHON3 est compatible CPython 3.8', CLR_DARKRED);
        DlgText(Hps, Hh, X, 114, 'et peut comporter quelques ajouts ou', CLR_DARKRED);
        DlgText(Hps, Hh, X, 132, Acc('diff^erences par rapport ^a l''original.'), CLR_DARKRED);
        DlgText(Hps, Hh, X, 156, Acc('Interpr^eteur : PYTHON3.EXE ; paquets :'), CLR_BLACK);
        DlgText(Hps, Hh, X, 174, 'ZCONDA.EXE, CONDA.EXE.', CLR_BLACK);
        DlgText(Hps, Hh, X, 198, 'Auteur : Sylvain Maltais', CLR_BLACK);
        DlgText(Hps, Hh, X, 216, 'Date : 2026        Licence : MIT', CLR_BLACK);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND, WM_CLOSE :
      If AboutFr <> 0 Then
      Begin
        KillBox(AboutFr);
        AboutFr := 0;
        Dummy := WinSetFocus(HWND_DESKTOP, Client);
      End;
    WM_CHAR :
      If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ESC) Or (Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
        AboutProc := WinSendMsg(H, WM_COMMAND, ID_DOK, 0)
      Else AboutProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    AboutProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ShowAbout;
Var Cl : LongInt;
Begin
  If AboutFr <> 0 Then Dummy := WinDestroyWindow(AboutFr);
  AboutFr := OpenBox('PYABOUT', Acc('A propos de ') + PRODUCT, 496, 300, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

{ ==================================================================== }
{ Dialogues : saisie, ouverture, listes                                 }
{ ==================================================================== }

Var
  DlgWin : LongInt;                    { fenetre concernee (Enregistrer sous) }
  DlgItems : Array[0..511] Of String;  { elements de la liste }
  DlgNItems : LongInt;
  FirstOpen : Boolean;                 { premier Ouvrir : C:\PYTHON }

Procedure CloseDlg;
Begin
  If DlgFr <> 0 Then
  Begin
    KillBox(DlgFr);
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
  End;
  DlgFr := 0; DlgCl := 0; DlgEf := 0; DlgLb := 0;
End;

Procedure OpenInput(Mode : LongInt; Title, Prompt, Def : String);
Var Cl : LongInt;
Begin
  CloseDlg;
  DlgMode := Mode; DlgPrompt := Prompt;
  DlgHint := '';
  Case Mode Of
    DM_MODULE : DlgHint := Acc('Ex. : this    json.tool donnees.json    timeit "sum(range(99))"');
    DM_CONDA : DlgHint := Acc('Ex. : list    search numpy    install requests    info');
    DM_ARGS : DlgHint := Acc('Ex. : --verbose fichier.txt "deux mots" (sys.argv[1:])');
    DM_PYCMD : DlgHint := Acc('Ex. : -c "import sys; print(sys.version)"    -V');
  End;
  If Mode = DM_SAVEAS Then DlgWin := SrcWin;
  DlgFr := OpenBox('PYINPUT', Title, 480, 150, Cl);
  If DlgFr = 0 Then Exit;
  Dummy := WinSetWindowText(DlgEf, Z(Def));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(Def) Shl 16, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgEf);
End;

Procedure ListAdd(S : String);
Begin
  If DlgNItems > 511 Then Exit;
  DlgItems[DlgNItems] := S;
  Inc(DlgNItems);
  Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(S));
End;

Function OpenMask : String;
Begin
  If DlgMode = DM_DIR Then OpenMask := ''
  Else OpenMask := '*.*';
End;

{ fichiers que l'EDI ouvre (et ceux qu'on montre dans la liste) }
Function KnownExt(E : String) : Boolean;
Begin
  E := UpStr(E);
  KnownExt := (E = '.PY') Or (E = '.PYW') Or (E = '.PYI') Or (E = '.TXT') Or (E = '.CFG') Or (E = '.INI') Or
              (E = '.TOML') Or (E = '.JSON') Or (E = '.MD') Or (E = '.RST') Or (E = '.CSV') Or (E = '.DAT') Or
              (E = '.YML') Or (E = '.YAML') Or (E = '.CMD') Or (E = '.XML') Or (E = '.HTML') Or (E = '.HTM');
End;

{ repertoires puis fichiers de DlgDir }
Procedure FillOpenList;
Var SR : SearchRec; N, E : String; K : LongInt;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  DlgNItems := 0;
  If Length(DlgDir) > 3 Then ListAdd('[..]');
  FindFirst(DlgDir + '*.*', Directory, SR);
  While DosError = 0 Do
  Begin
    If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') And (SR.Name <> '..') Then
      If UpStr(SR.Name) <> '__PYCACHE__' Then ListAdd('[' + SR.Name + ']');
    FindNext(SR);
  End;
  If DlgMode <> DM_DIR Then
  Begin
    FindFirst(DlgDir + '*.*', AnyFile, SR);
    While DosError = 0 Do
    Begin
      If (SR.Attr And Directory) = 0 Then
      Begin
        N := SR.Name;
        K := Length(N);
        While (K > 0) And (N[K] <> '.') Do Dec(K);
        If K > 0 Then E := Copy(N, K, 255) Else E := '';
        If KnownExt(E) Or (UpStr(N) = 'LICENSE') Or (UpStr(N) = 'README') Then ListAdd(SR.Name);
      End;
      FindNext(SR);
    End;
  End;
  Dummy := WinInvalidateRect(DlgCl, 0, 0);
End;

Procedure OpenFileDlg(Mode : LongInt);
Var Cl : LongInt;
Begin
  CloseDlg;
  DlgMode := Mode;
  { premiere ouverture : le dossier ouvert, sinon C:\PYTHON (exemples),
    sinon C:\ }
  If FirstOpen Or (DlgDir = '') Or Not IsDir(DlgDir) Then
  Begin
    If ProjDir <> '' Then DlgDir := ProjDir
    Else If IsDir('C:\PYTHON') Then DlgDir := 'C:\PYTHON\' Else DlgDir := 'C:\';
    FirstOpen := False;
  End;
  If Mode = DM_DIR Then
  Begin
    If (ProjDir <> '') And IsDir(DirOf(Copy(ProjDir, 1, Length(ProjDir) - 1))) Then
      DlgDir := DirOf(Copy(ProjDir, 1, Length(ProjDir) - 1));
    DlgFr := OpenBox('PYOPEN', 'Ouvrir un dossier', 480, 370, Cl);
  End
  Else DlgFr := OpenBox('PYOPEN', 'Ouvrir un fichier', 480, 370, Cl);
  If DlgFr = 0 Then Exit;
  FillOpenList;
  If Mode = DM_DIR Then Dummy := WinSetWindowText(DlgEf, Z(DlgDir))
  Else Dummy := WinSetWindowText(DlgEf, Z(OpenMask));
  Dummy := WinSetFocus(HWND_DESKTOP, DlgEf);
End;

Procedure WinListDlg;
Var Cl, K, W : LongInt;
Begin
  CloseDlg;
  DlgMode := DM_WINLIST;
  DlgFr := OpenBox('PYLIST', Acc('Fen^xtres'), 480, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    ListAdd(IStr(Wins[W].Num) + ' - ' + WinTitle(W));
    DlgItems[DlgNItems - 1] := IStr(W);
  End;
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

Procedure OpenAny(N : String);
Begin
  N := FullPath(N);
  If IsDir(N) Then ProjOpen(N)
  Else If OpenDoc(N, False) >= 0 Then ;
End;

Procedure OpenChoice(S : String);
Var P, M : String; K, Md : LongInt;
Begin
  S := Trim(S);
  { chemin complet tape a la suite du masque : la derniere unite l'emporte }
  K := Length(S);
  While (K > 2) And (S[K] <> ':') Do Dec(K);
  If K > 2 Then S := Copy(S, K - 1, 255);
  M := OpenMask;
  If (M <> '') And (Length(S) > Length(M)) And (UpStr(Copy(S, Length(S) - Length(M) + 1, 255)) = M) Then
  Begin
    K := Length(S) - Length(M);
    If (S[K] <> '\') And (S[K] <> ':') And (Pos('*', Copy(S, 1, K)) = 0) And
       (Pos('?', Copy(S, 1, K)) = 0) Then S := Copy(S, 1, K);
  End;
  If S = '' Then Exit;
  If S = '[..]' Then
  Begin
    P := Copy(DlgDir, 1, Length(DlgDir) - 1);
    DlgDir := DirOf(P);
    FillOpenList;
    If DlgMode = DM_DIR Then Dummy := WinSetWindowText(DlgEf, Z(DlgDir));
    Exit;
  End;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    DlgDir := DlgDir + Copy(S, 2, Length(S) - 2) + '\';
    FillOpenList;
    If DlgMode = DM_DIR Then Dummy := WinSetWindowText(DlgEf, Z(DlgDir));
    Exit;
  End;
  If (Length(S) < 2) Or ((S[2] <> ':') And (S[1] <> '\')) Then P := DlgDir + S Else P := S;
  If (Pos('*', P) > 0) Or (Pos('?', P) > 0) Then
  Begin
    DlgDir := DirOf(FullPath(P));
    FillOpenList;
    Exit;
  End;
  Md := DlgMode;
  If IsDir(P) And (Md <> DM_DIR) Then
  Begin
    P := FullPath(P);
    If P[Length(P)] <> '\' Then P := P + '\';
    DlgDir := P;
    FillOpenList;
    Exit;
  End;
  CloseDlg;
  If Md = DM_DIR Then ProjOpen(P) Else OpenAny(P);
End;

Function SaveAsDone(W : LongInt; S : String) : Boolean; Forward;

Procedure DlgDone;
Var S : String; I, V, E, W, C, Md : LongInt;
Begin
  WrB(LongInt(@TxtBuf), 0);
  If DlgEf <> 0 Then Dummy := WinQueryWindowText(DlgEf, 255, LongInt(@TxtBuf));
  S := Trim(GetZ(LongInt(@TxtBuf)));
  Md := DlgMode;
  Case Md Of
    DM_SAVEAS :
      Begin
        W := DlgWin;
        If (W < 0) Or Not Wins[W].Used Or (S = '') Then
        Begin
          CloseDlg;
          PendCmd := 0;
          Exit;
        End;
        If Not HasExt(S) Then S := S + '.py';
        If (Length(S) < 2) Or ((S[2] <> ':') And (S[1] <> '\')) Then S := WorkDir + S;
        S := FullPath(S);
        If FileExists(S) And Not SamePath(S, Wins[W].FileName) Then
          If AskYesNo(Acc('Le fichier ') + S + Acc(' existe d^ej^a. Le remplacer ?'), 'Enregistrer sous',
                      MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
        CloseDlg;
        If SaveAsDone(W, S) Then
        Begin
          If PendCmd <> 0 Then
          Begin
            I := PendCmd;
            PendCmd := 0;
            Command(I);
          End;
        End
        Else PendCmd := 0;
      End;
    DM_GOTO :
      Begin
        CloseDlg;
        { "ligne" ou "ligne,colonne" ou "ligne:colonne" }
        C := 1;
        I := Pos(',', S);
        If I = 0 Then I := Pos(':', S);
        If I > 0 Then
        Begin
          Val(Trim(Copy(S, I + 1, 255)), C, E);
          If E <> 0 Then C := 1;
          S := Trim(Copy(S, 1, I - 1));
        End;
        Val(S, V, E);
        If (E = 0) And (SrcWin >= 0) Then
        Begin
          Activate(SrcWin);
          GotoLineCol(SrcWin, V, C);
        End;
      End;
    DM_WATCH :
      Begin
        CloseDlg;
        If (S = '') Or (WaN >= MAXWA) Then Exit;
        WaExpr[WaN] := Copy(S, 1, 80);
        WaVal[WaN] := '?';
        Inc(WaN);
        If Not WinOpen(WatWin) Then DbgShowOne(WK_WATCH);
        If WinOpen(WatWin) Then Wins[WatWin].CY := WaN - 1;
        DbgUpdate;
        Redraw;
      End;
    DM_WATEDIT :
      Begin
        CloseDlg;
        I := DbgEditIdx;
        If (I < 0) Or (I >= WaN) Then Exit;
        If S = '' Then
        Begin
          For C := I To WaN - 2 Do
          Begin
            WaExpr[C] := WaExpr[C + 1];
            WaVal[C] := WaVal[C + 1];
          End;
          Dec(WaN);
        End
        Else
        Begin
          WaExpr[I] := Copy(S, 1, 80);
          WaVal[I] := '?';
        End;
        DbgUpdate;
        Redraw;
      End;
    DM_BPCOND :
      Begin
        CloseDlg;
        If (DbgEditIdx >= 0) And (DbgEditIdx < BpN) Then BpCond[DbgEditIdx] := Copy(S, 1, 120)
        Else If WinOpen(DbgBpW) Then
        Begin
          If Not BpSet(DbgBpW, DbgBpL, Copy(S, 1, 120)) Then
            ShowMsg(Acc('Trop de points d''arr^xt (') + IStr(MAXBP) + Acc(' au plus).'), Acc('D^eboguer'), MB_OK Or MB_WARNING);
        End;
        DbgUpdate;
        MenuStates;
        Redraw;
      End;
    DM_ARGS :
      Begin
        CloseDlg;
        RunArgs := S;
        IniSave;
        RunFileCmd(CM_RUNFILE);
      End;
    DM_MODULE :
      Begin
        CloseDlg;
        If S = '' Then Exit;
        If LowStr(Copy(S, 1, 3)) = '-m ' Then S := Trim(Copy(S, 4, 255));
        RunModule(S);
        IniSave;
      End;
    DM_CONDA :
      Begin
        CloseDlg;
        If S = '' Then Exit;
        If LowStr(Copy(S, 1, 6)) = 'conda ' Then S := Trim(Copy(S, 7, 255));
        CondaLast := S;
        IniSave;
        If RunTool('CONDA', S, RunDirOf, RK_CONDA) Then ;
      End;
    DM_PYCMD :
      Begin
        CloseDlg;
        If S = '' Then Exit;
        If LowStr(Copy(S, 1, 7)) = 'python ' Then S := Trim(Copy(S, 8, 255));
        PyCmdLast := S;
        If RunTool('PYTHON3', S, RunDirOf, RK_RUN) Then ;
      End;
    DM_OPEN, DM_DIR :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If Md = DM_DIR Then
        Begin
          { dossier choisi dans la liste, sinon celui de la zone }
          If (I >= 0) And (I < DlgNItems) And (DlgItems[I] <> '[..]') And (S = DlgDir) Then
            S := DlgDir + Copy(DlgItems[I], 2, Length(DlgItems[I]) - 2);
          If S = '' Then S := DlgDir;
          CloseDlg;
          ProjOpen(S);
          Exit;
        End;
        If ((S = '') Or (Pos('*', S) > 0)) And (I >= 0) And (I < DlgNItems) Then
        Begin
          If (S = '') Or (UpStr(S) = OpenMask) Then S := DlgItems[I];
        End;
        OpenChoice(S);
      End;
  Else
    Begin
      { liste des fenetres }
      I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
      CloseDlg;
      If (I >= 0) And (I < DlgNItems) Then
      Begin
        Val(DlgItems[I], W, E);
        If (E = 0) And (W >= 0) And (W < MAXWIN) And Wins[W].Used Then Activate(W);
      End;
    End;
  End;
End;

Function DlgCharKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Vk : LongInt;
Begin
  Vk := Hi16(Mp2);
  DlgCharKey := 1;
  If KeyDown(Mp1) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then DlgDone
  Else If KeyDown(Mp1) And (Vk = VK_ESC) Then
  Begin
    If DlgMode = DM_SAVEAS Then PendCmd := 0;
    CloseDlg;
  End
  Else DlgCharKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Function InputProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  InputProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                 8, 64, 452, 18, H, HWND_TOP, ID_DEF, 0, 0);
        Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 240, 0);
        Dummy := MkButton(H, ID_DOK, 284, 8, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 376, 8, 84, 'Annuler', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        DlgText(Hps, Rc[3], 8, 10, DlgPrompt, CLR_BLACK);
        DlgText(Hps, Rc[3], 8, Rc[3] - 62, DlgHint, CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then DlgDone
      Else If Lo16(Mp1) = ID_DCANCEL Then
      Begin
        If DlgMode = DM_SAVEAS Then PendCmd := 0;
        CloseDlg;
      End;
    WM_CHAR : InputProc := DlgCharKey(H, Msg, Mp1, Mp2);
    WM_CLOSE :
      Begin
        PendCmd := 0;
        CloseDlg;
      End;
  Else
    InputProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function OpenProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  OpenProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                 8, 276, 454, 18, H, HWND_TOP, ID_DEF, 0, 0);
        Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
        DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 40, 454, 206, H, HWND_TOP, ID_DLIST, 0, 0);
        If DlgMode = DM_DIR Then Dummy := MkButton(H, ID_DOK, 286, 8, 84, 'Choisir', True)
        Else Dummy := MkButton(H, ID_DOK, 286, 8, 84, 'Ouvrir', True);
        Dummy := MkButton(H, ID_DCANCEL, 378, 8, 84, 'Annuler', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        If DlgMode = DM_DIR Then S := Acc('Dossier des sources :') Else S := 'Nom du fichier :';
        DlgText(Hps, Rc[3], 8, Rc[3] - 294 - 20, S, CLR_BLACK);
        DlgText(Hps, Rc[3], 8, Rc[3] - 246 - 20, Acc('R^epertoire : ') + DlgDir, CLR_DARKBLUE);
        If DlgMode = DM_DIR Then
          DlgText(Hps, Rc[3], 8, Rc[3] - 30, Acc('Double-clic : entrer dans le dossier'), CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If Lo16(Mp1) = ID_DLIST Then
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < DlgNItems) Then
        Begin
          If Hi16(Mp1) = LN_ENTER Then
          Begin
            If DlgMode <> DM_DIR Then Dummy := WinSetWindowText(DlgEf, Z(''));
            OpenChoice(DlgItems[I]);
          End
          Else If Hi16(Mp1) = LN_SELECT Then
          Begin
            If DlgItems[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, Z(DlgItems[I]))
            Else If (DlgMode = DM_DIR) And (DlgItems[I] <> '[..]') Then
              Dummy := WinSetWindowText(DlgEf, Z(DlgDir + Copy(DlgItems[I], 2, Length(DlgItems[I]) - 2)));
          End;
        End;
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then DlgDone Else If Lo16(Mp1) = ID_DCANCEL Then CloseDlg;
    WM_CHAR : OpenProc := DlgCharKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : CloseDlg;
  Else
    OpenProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function ListProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  ListProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := 0;
        DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 40, 454, 210, H, HWND_TOP, ID_DLIST, 0, 0);
        Dummy := MkButton(H, ID_DOK, 286, 8, 84, 'Activer', True);
        Dummy := MkButton(H, ID_DCANCEL, 378, 8, 84, 'Annuler', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_DLIST) And (Hi16(Mp1) = LN_ENTER) Then DlgDone;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then DlgDone
      Else If Lo16(Mp1) = ID_DCANCEL Then CloseDlg;
    WM_CHAR : ListProc := DlgCharKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : CloseDlg;
  Else
    ListProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Rechercher / Remplacer (boite non modale)                             }
{ ==================================================================== }

Procedure FindClose;
Begin
  KillBox(FindFr);
  FindFr := 0; FindCl := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Procedure FindRead;
Begin
  If FindCl = 0 Then Exit;
  FindText := CtlText(FindCl, ID_FTEXT);
  If FindRepl Then ReplText := CtlText(FindCl, ID_FREPL);
  FindCase := CtlChecked(FindCl, ID_FCASE);
  FindWord := CtlChecked(FindCl, ID_FWORD);
End;

Procedure FindAction(Id : LongInt);
Var W, N : LongInt;
Begin
  FindRead;
  W := SrcWin;
  If (W < 0) Or (FindText = '') Then Exit;
  Case Id Of
    ID_DOK : If FindAgain(W) Then ;
    ID_FREP : If CanEdit(W) Then ReplaceOne(W);
    ID_FALL :
      If CanEdit(W) Then
      Begin
        N := ReplaceAll(W);
        StatusMsg := IStr(N) + Acc(' remplacement(s) de ') + FindText;
        Redraw;
      End;
  End;
  RedrawStatus;
End;

Function FindProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  FindProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        FindCl := H;
        Dummy := MkEntry(H, ID_FTEXT, 140, 128, 312, FindText);
        If FindRepl Then Dummy := MkEntry(H, ID_FREPL, 140, 100, 312, ReplText);
        Dummy := MkCheck(H, ID_FCASE, 10, 68, 210, 'Respecter la casse', FindCase);
        Dummy := MkCheck(H, ID_FWORD, 236, 68, 210, 'Mot entier', FindWord);
        Dummy := MkButton(H, ID_DOK, 10, 10, 90, 'Suivant', True);
        If FindRepl Then
        Begin
          Dummy := MkButton(H, ID_FREP, 106, 10, 100, 'Remplacer', False);
          Dummy := MkButton(H, ID_FALL, 212, 10, 136, 'Tout remplacer', False);
        End;
        Dummy := MkButton(H, ID_DCANCEL, 362, 10, 90, 'Fermer', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DlgText(Hps, Hh, 10, Hh - 146, 'Rechercher :', CLR_BLACK);
        If FindRepl Then DlgText(Hps, Hh, 10, Hh - 118, 'Remplacer par :', CLR_BLACK);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DCANCEL Then FindClose Else FindAction(Lo16(Mp1));
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then FindClose
      Else If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then FindAction(ID_DOK)
      Else FindProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : FindClose;
  Else
    FindProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ShowFind(Repl : Boolean);
Var Cl, W, L1, C1, L2, C2 : LongInt; S : String;
Begin
  W := SrcWin;
  If W < 0 Then Exit;
  If HasSel(W) Then
  Begin
    SelRange(W, L1, C1, L2, C2);
    If (L1 = L2) And (C2 > C1) And (C2 - C1 < 80) Then FindText := Copy(GetLine(W, L1), C1 + 1, C2 - C1);
  End
  Else
  Begin
    S := WordAt(W, False);
    If S <> '' Then FindText := S;
  End;
  If FindFr <> 0 Then Dummy := WinDestroyWindow(FindFr);
  FindRepl := Repl;
  If Repl Then FindFr := OpenBox('NDFIND', 'Remplacer', 470, 196, Cl)
  Else FindFr := OpenBox('NDFIND', 'Rechercher', 470, 196, Cl);
  If FindCl <> 0 Then
  Begin
    Dummy := WinSendMsg(WinWindowFromID(FindCl, ID_FTEXT), EM_SETSEL, Length(FindText) Shl 16, 0);
    Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(FindCl, ID_FTEXT));
  End;
End;

{ ==================================================================== }
{ Outils, Options                                                       }
{ ==================================================================== }

Procedure OptClose(Ok : Boolean);
Var S : String; V, E : LongInt;
Begin
  If OptFr = 0 Then Exit;
  If Ok Then
  Begin
    S := CtlText(OptCl, ID_OPY); If S <> '' Then PyFixed := FullPath(S) Else PyFixed := '';
    PyOpts := CtlText(OptCl, ID_OOPTS);
    RunArgs := CtlText(OptCl, ID_OARGS);
    S := CtlText(OptCl, ID_ODIR);
    If S <> '' Then
    Begin
      S := FullPath(S);
      If S[Length(S)] <> '\' Then S := S + '\';
    End;
    RunDirFixed := S;
    Val(CtlText(OptCl, ID_OTAB), V, E);
    If (E = 0) And (V >= 1) And (V <= 8) Then TabSz := V;
    UseTabs := CtlChecked(OptCl, ID_OTABS);
    If CtlChecked(OptCl, ID_OTH1) Then Theme := 1
    Else If CtlChecked(OptCl, ID_OTH2) Then Theme := 2
    Else Theme := 0;
    SaveBeforeRun := CtlChecked(OptCl, ID_OSAVE);
    ClearOnRun := CtlChecked(OptCl, ID_OCLR);
    ShowLines := CtlChecked(OptCl, ID_OLINES);
    IniSave;
    S := FindTool('PYTHON3');
    If S = '' Then StatusMsg := Acc('Options enregistr^ees ; PYTHON3.EXE introuvable')
    Else StatusMsg := Acc('Options enregistr^ees ; python : ') + S;
  End;
  KillBox(OptFr);
  OptFr := 0; OptCl := 0;
  Redraw;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Procedure OptDefaults(H : LongInt);
Begin
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_OPY), Z(''));
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_OOPTS), Z(''));
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_OARGS), Z(''));
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_ODIR), Z(''));
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_OTAB), Z('4'));
  SetCheck(H, ID_OTABS, False);
  SetCheck(H, ID_OTH0, True); SetCheck(H, ID_OTH1, False); SetCheck(H, ID_OTH2, False);
  SetCheck(H, ID_OSAVE, True); SetCheck(H, ID_OCLR, False);
  SetCheck(H, ID_OLINES, True);
End;

Function OptProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  OptProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        OptCl := H;
        Dummy := WinCreateWindow(H, WC_STATIC, Z(Acc('Interpr^eteur (vide : PATH, r^epertoire de l''EDI, C:\)')),
                                 WS_VISIBLE Or SS_GROUPBOX, 8, 312, 470, 78, H, HWND_TOP, ID_OGRP, 0, 0);
        Dummy := MkEntry(H, ID_OPY, 176, 350, 290, PyFixed);
        Dummy := MkEntry(H, ID_OOPTS, 176, 324, 290, PyOpts);
        Dummy := MkEntry(H, ID_OARGS, 176, 280, 300, RunArgs);
        Dummy := MkEntry(H, ID_ODIR, 176, 254, 300, RunDirFixed);
        Dummy := MkEntry(H, ID_OTAB, 176, 228, 36, IStr(TabSz));
        Dummy := MkCheck(H, ID_OTABS, 228, 226, 250, 'Tabulations (fichier)', UseTabs);
        Dummy := WinCreateWindow(H, WC_STATIC, Z(Acc('Th^gme de couleurs')), WS_VISIBLE Or SS_GROUPBOX,
                                 8, 166, 470, 48, H, HWND_TOP, ID_OGRP2, 0, 0);
        Dummy := MkRadio(H, ID_OTH0, 20, 174, 140, 'Standard', Theme = 0, True);
        Dummy := MkRadio(H, ID_OTH1, 170, 174, 140, 'Papier', Theme = 1, False);
        Dummy := MkRadio(H, ID_OTH2, 320, 174, 150, 'Sans coloration', Theme = 2, False);
        Dummy := MkCheck(H, ID_OSAVE, 12, 134, 230, Acc('Enregistrer avant F5'), SaveBeforeRun);
        Dummy := MkCheck(H, ID_OCLR, 248, 134, 230, Acc('Effacer la Sortie'), ClearOnRun);
        Dummy := MkCheck(H, ID_OLINES, 12, 110, 230, Acc('Num^eros de ligne'), ShowLines);
        Dummy := MkButton(H, ID_DOK, 12, 10, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 102, 10, 84, 'Annuler', False);
        Dummy := MkButton(H, ID_ODEF, 192, 10, 110, Acc('Par d^efaut'), False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DlgText(Hps, Hh, 20, Hh - 368, 'PYTHON3.EXE :', CLR_BLACK);
        DlgText(Hps, Hh, 20, Hh - 342, 'Options :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 298, 'Arguments (F5) :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 272, Acc('R^epertoire (F5) :'), CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 246, 'Tabulations :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 90, Acc('Options : ex. -u -X dev ; r^epertoire vide : celui du source'), CLR_DARKGRAY);
        DlgText(Hps, Hh, 12, Hh - 72, Acc('Police : syst^gme 8 x 16 (la police ^a chasse fixe de PM).'), CLR_DARKGRAY);
        DlgText(Hps, Hh, 12, Hh - 54, Acc('R^eglages gard^es dans OS2.INI (application PYDEV).'), CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_DOK : OptClose(True);
        ID_ODEF : OptDefaults(H);
      Else
        OptClose(False);
      End;
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then OptClose(False)
      Else If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then OptClose(True)
      Else OptProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : OptClose(False);
  Else
    OptProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ShowOptions;
Var Cl : LongInt;
Begin
  If OptFr <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, OptFr);
    Exit;
  End;
  OptFr := OpenBox('PYOPTS', 'Options de Python Developer', 494, 430, Cl);
  If OptCl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(OptCl, ID_OPY));
End;

{ ==================================================================== }
{ Aide courte d'un mot (F1)                                             }
{ ==================================================================== }

{ entree de WordHelp pour le mot Wd (-1 : aucune) }
Function WordHelpIdx(Wd : String) : LongInt;
Var K : LongInt;
Begin
  WordHelpIdx := -1;
  If Wd = '' Then Exit;
  For K := 0 To NWHELP - 1 Do
    If Copy(WordHelp[K], 1, Length(Wd) + 1) = Wd + '|' Then
    Begin
      WordHelpIdx := K;
      Exit;
    End;
End;

{ F1 : aide courte du mot du curseur ; Vrai si le mot est connu }
Function ShowWordHelp(Wd : String) : Boolean;
Var K, P : LongInt; S, Sig : String;
Begin
  K := WordHelpIdx(Wd);
  ShowWordHelp := K >= 0;
  If K < 0 Then Exit;
  S := Acc(WordHelp[K]);
  P := Pos('|', S);
  S := Copy(S, P + 1, 255);
  P := Pos('|', S);
  Sig := Copy(S, 1, P - 1);
  S := Copy(S, P + 1, 255);
  StatusMsg := Sig;
  RedrawStatus;
  ShowMsg(Sig + #10#10 + S, 'Aide : ' + Wd, MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Fichier, Telecharger un projet : depots Git (GIT.EXE clone / pull)    }
{ ==================================================================== }
{ La boite "Telecharger des projets" (non modale, comme les autres) liste
  des depots Git : nom, adresse du depot, dossier de destination. Le
  projet predefini corail-yellow (utilitaires en ligne de commande
  ecrits en Python, depot de l'auteur) va dans C:\SOURCE\corail-yellow.
  (Demande 356 ; meme boite que PHP Developer, demande 333.)
  Telecharger lance GIT.EXE (le client git d'OS2-Zero, GIT.PAS) dans le
  pseudo-terminal de l'EDI, comme Executer : la sortie arrive dans la
  fenetre Sortie, sans attente dans la procedure de fenetre (le bureau
  n'est pas gele). La ligne est
      GIT.EXE clone adresse dossier
  lancee dans le repertoire parent (C:\SOURCE, cree s'il manque) ; un
  dossier qui contient deja un depot (.git) est mis a jour par
      GIT.EXE -C dossier pull
  A la fin (RunFinish -> GitDone), sans message "fatal:" ni "error:" de
  git et avec le sous-dossier .git cree (l'EDI lance les programmes sans
  CMD.EXE et ne recoit pas de code de sortie) : le dossier est
  ouvert dans l'explorateur (comme Ouvrir un dossier) et va dans les
  Dossiers recents ; sinon une boite explique l'echec (premier message
  "fatal:" de git, adresse, reseau, proxy). La liste est gardee dans
  OS2.INI, application PYDEV : GitProjects (nombre), GitNName, GitNUrl,
  GitNDir ; sans GitProjects (liste jamais enregistree), le projet
  predefini. Supprimer retire un projet de la liste sans effacer de
  fichier. Ajouter... et Modifier... ouvrent une petite boite (nom,
  adresse, dossier) : le nom est deduit de l'adresse, le dossier de
  C:\SOURCE\nom, tant qu'on ne les a pas tapes. }

Procedure MenuStates; Forward;

Const
  MAXGP = 16;                          { projets de la liste }
  GP_ROOT = 'C:\SOURCE\';              { dossier des projets telecharges }
  GP_DEFNAME = 'corail-yellow';
  GP_DEFURL = 'https://github.com/gladir/corail-yellow';
  ID_GLIST = 70; ID_GDL = 71; ID_GADD = 72; ID_GMOD = 73; ID_GDEL = 74; ID_GCLOSE = 75; ID_GHELP = 76;
  ID_GENAME = 80; ID_GEURL = 81; ID_GEDIR = 82;
  EN_CHANGE = 4;

Var
  GpN : LongInt;
  GpName : Array[1..MAXGP] Of String[60];
  GpUrl, GpDir : Array[1..MAXGP] Of String;
  GpFr, GpCl, GpLb, GpSel : LongInt;   { boite Telecharger des projets ; GpSel : 1..GpN (0 : aucun) }
  GpState : String;                    { etat du projet choisi (dossier, depot) }
  GeFr, GeCl, GeIdx : LongInt;         { boite Ajouter / Modifier ; GeIdx : 0 = ajouter }
  GeNameAuto, GeDirAuto, GeSetting : Boolean;
  GitDest, GitName : String;           { telechargement en cours }
  GitPull : Boolean;
  { mode /TEST : OS2.INI simule en memoire }
  TIniK : Array[0..63] Of String[40];
  TIniV : Array[0..63] Of String;
  TIniN : LongInt;

Function GpGet(K, Def : String) : String;
Var J : LongInt;
Begin
  If Not TestMode Then
  Begin
    GpGet := IniGet(K, Def);
    Exit;
  End;
  GpGet := Def;
  For J := 0 To TIniN - 1 Do
    If (TIniK[J] = K) And (TIniV[J] <> '') Then GpGet := TIniV[J];
End;

Procedure GpPut(K, V : String);
Var J : LongInt;
Begin
  If Not TestMode Then
  Begin
    IniPut(K, V);
    Exit;
  End;
  For J := 0 To TIniN - 1 Do
    If TIniK[J] = K Then
    Begin
      TIniV[J] := V;
      Exit;
    End;
  If TIniN < 64 Then
  Begin
    TIniK[TIniN] := K;
    TIniV[TIniN] := V;
    Inc(TIniN);
  End;
End;

{ chemin sans \ final (sauf la racine C:\) }
Function NoSlash(D : String) : String;
Begin
  While (Length(D) > 3) And ((D[Length(D)] = '\') Or (D[Length(D)] = '/')) Do D := Copy(D, 1, Length(D) - 1);
  NoSlash := D;
End;

{ nom d'un depot d'apres son adresse : dernier element, sans .git }
Function GpRepoName(U : String) : String;
Var K : LongInt;
Begin
  U := Trim(U);
  While (Length(U) > 0) And ((U[Length(U)] = '/') Or (U[Length(U)] = '\')) Do U := Copy(U, 1, Length(U) - 1);
  K := Length(U);
  While (K > 0) And (U[K] <> '/') And (U[K] <> '\') And (U[K] <> ':') Do Dec(K);
  U := Copy(U, K + 1, 255);
  If (Length(U) > 4) And (UpStr(Copy(U, Length(U) - 3, 4)) = '.GIT') Then U := Copy(U, 1, Length(U) - 4);
  GpRepoName := Copy(U, 1, 60);
End;

Function GpDefDir(N : String) : String;
Begin
  GpDefDir := GP_ROOT + N;
End;

{ nom de projet : non vide, sans signe interdit dans un nom de fichier }
Function GpValidName(N : String) : Boolean;
Var K : LongInt;
Begin
  GpValidName := False;
  If (N = '') Or (N = '.') Or (N = '..') Then Exit;
  For K := 1 To Length(N) Do
    If Pos(N[K], '\/:*?"<>|') > 0 Then Exit;
  GpValidName := True;
End;

{ arguments de GIT.EXE : clone adresse dossier, ou -C dossier pull }
Function GitArgs(U, D : String; Pull : Boolean) : String;
Begin
  If Pull Then GitArgs := '-C ' + QuoteArg(D) + ' pull'
  Else GitArgs := 'clone ' + QuoteArg(U) + ' ' + QuoteArg(D);
End;

Procedure GpDefaults;
Begin
  GpN := 1;
  GpName[1] := GP_DEFNAME;
  GpUrl[1] := GP_DEFURL;
  GpDir[1] := GpDefDir(GP_DEFNAME);
End;

{ liste de OS2.INI ; jamais enregistree : le projet predefini }
Procedure GpLoad;
Var S, Nm, U, D : String; N, K, E : LongInt;
Begin
  S := GpGet('GitProjects', '');
  If S = '' Then
  Begin
    GpDefaults;
    Exit;
  End;
  Val(S, N, E);
  If (E <> 0) Or (N < 0) Then N := 0;
  If N > MAXGP Then N := MAXGP;
  GpN := 0;
  For K := 1 To N Do
  Begin
    Nm := GpGet('Git' + IStr(K) + 'Name', '');
    U := GpGet('Git' + IStr(K) + 'Url', '');
    D := GpGet('Git' + IStr(K) + 'Dir', '');
    If (Nm <> '') And (U <> '') Then
    Begin
      Inc(GpN);
      GpName[GpN] := Copy(Nm, 1, 60);
      GpUrl[GpN] := U;
      If D = '' Then D := GpDefDir(Nm);
      GpDir[GpN] := D;
    End;
  End;
End;

Procedure GpSave;
Var K : LongInt;
Begin
  GpPut('GitProjects', IStr(GpN));
  For K := 1 To MAXGP Do
    If K <= GpN Then
    Begin
      GpPut('Git' + IStr(K) + 'Name', GpName[K]);
      GpPut('Git' + IStr(K) + 'Url', GpUrl[K]);
      GpPut('Git' + IStr(K) + 'Dir', GpDir[K]);
    End
    Else
    Begin
      GpPut('Git' + IStr(K) + 'Name', '');
      GpPut('Git' + IStr(K) + 'Url', '');
      GpPut('Git' + IStr(K) + 'Dir', '');
    End;
End;

{ retirer le projet K de la liste (aucun fichier n'est efface) }
Procedure GpRemove(K : LongInt);
Var J : LongInt;
Begin
  If (K < 1) Or (K > GpN) Then Exit;
  For J := K To GpN - 1 Do
  Begin
    GpName[J] := GpName[J + 1];
    GpUrl[J] := GpUrl[J + 1];
    GpDir[J] := GpDir[J + 1];
  End;
  Dec(GpN);
End;

{ projet de ce nom (sans la casse) ; 0 : aucun }
Function GpFind(N : String) : LongInt;
Var K : LongInt;
Begin
  GpFind := 0;
  For K := 1 To GpN Do
    If UpStr(GpName[K]) = UpStr(N) Then GpFind := K;
End;

{ creer le repertoire D et ses parents }
Function MakeDirs(D : String) : Boolean;
Var P : String;
Begin
  D := NoSlash(D);
  MakeDirs := True;
  If IsDir(D) Then Exit;
  P := NoSlash(DirOf(D));
  If (Length(P) > 3) And (P <> D) And Not IsDir(P) Then
    If Not MakeDirs(P) Then
    Begin
      MakeDirs := False;
      Exit;
    End;
  Dummy := DosCreateDir(Z(D), 0);
  MakeDirs := IsDir(D);
End;

{ le dossier D contient-il quelque chose ? }
Function DirHasFiles(D : String) : Boolean;
Var SR : SearchRec;
Begin
  DirHasFiles := False;
  FindFirst(NoSlash(D) + '\*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') Then
    Begin
      DirHasFiles := True;
      Exit;
    End;
    FindNext(SR);
  End;
End;

{ boite de message au-dessus de la boite Fr (qui reste active ensuite) }
Function GBox(Fr : LongInt; Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  If TestMode Then
  Begin
    Log('[' + Cap + '] ' + Text);
    GBox := MBID_NO;
    Exit;
  End;
  If Fr = 0 Then Fr := Frame;
  Inc(InModal);
  GBox := WinMessageBox(HWND_DESKTOP, Fr, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

{ ligne de la liste : nom, puis dossier de destination }
Function GpItem(K : LongInt) : String;
Var S : String;
Begin
  S := Copy(GpName[K], 1, 24);
  GpItem := S + Spaces(26 - Length(S)) + Copy(GpDir[K], 1, 60);
End;

{ etat du projet K : dossier deja telecharge (depot git) ou non }
Function GpStateOf(K : LongInt) : String;
Var D : String;
Begin
  If (K < 1) Or (K > GpN) Then
  Begin
    GpStateOf := '';
    Exit;
  End;
  D := NoSlash(FullPath(GpDir[K]));
  If IsDir(D + '\.git') Then GpStateOf := Acc('d^ej^a t^el^echarg^e (d^ep^ot git) : T^el^echarger le met ^a jour')
  Else If IsDir(D) And DirHasFiles(D) Then GpStateOf := Acc('le dossier existe et n''est pas un d^ep^ot git')
  Else GpStateOf := Acc('pas encore t^el^echarg^e');
End;

Procedure GpShowSel;
Begin
  GpState := GpStateOf(GpSel);
  If GpCl <> 0 Then Dummy := WinInvalidateRect(GpCl, 0, 0);
End;

Procedure GpFill;
Var K : LongInt;
Begin
  If GpLb = 0 Then Exit;
  Dummy := WinSendMsg(GpLb, LM_DELETEALL, 0, 0);
  For K := 1 To GpN Do Dummy := WinSendMsg(GpLb, LM_INSERTITEM, -1, Z(GpItem(K)));
  If GpSel > GpN Then GpSel := GpN;
  If (GpSel < 1) And (GpN > 0) Then GpSel := 1;
  If GpSel > 0 Then Dummy := WinSendMsg(GpLb, LM_SELECTITEM, GpSel - 1, 1);
  GpShowSel;
End;

{ projet choisi dans la liste (1..GpN, 0 : aucun) }
Function GpCur : LongInt;
Var I : LongInt;
Begin
  GpCur := 0;
  If GpLb = 0 Then Exit;
  I := WinSendMsg(GpLb, LM_QUERYSELECTION, -1, 0);
  If (I >= 0) And (I < GpN) Then GpCur := I + 1;
End;

Procedure GpClose;
Begin
  If GeFr <> 0 Then
  Begin
    Dummy := WinDestroyWindow(GeFr);
    GeFr := 0; GeCl := 0;
  End;
  If GpFr <> 0 Then KillBox(GpFr);
  GpFr := 0; GpCl := 0; GpLb := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ Ajouter / Modifier : fermer la petite boite, la liste reprend la main }
Procedure GeClose;
Begin
  If GeFr = 0 Then Exit;
  If GpFr <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, GpFr);
    Dummy := WinDestroyWindow(GeFr);
    If GpLb <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, GpLb);
  End
  Else KillBox(GeFr);
  GeFr := 0; GeCl := 0;
End;

{ OK de la boite Ajouter / Modifier : verifier, ranger, enregistrer }
Procedure GeDone;
Var Nm, U, D : String; K, J : LongInt;
Begin
  If GeCl = 0 Then Exit;
  Nm := CtlText(GeCl, ID_GENAME);
  U := CtlText(GeCl, ID_GEURL);
  D := CtlText(GeCl, ID_GEDIR);
  If (U = '') Or (Pos(' ', U) > 0) Or (Pos('"', U) > 0) Then
  Begin
    Dummy := GBox(GeFr, Acc('Indiquez l''adresse du d^ep^ot Git, sans espace (ex. : ') + GP_DEFURL + ').',
                  Acc('T^el^echarger des projets'), MB_OK Or MB_WARNING);
    Exit;
  End;
  If Nm = '' Then Nm := GpRepoName(U);
  If Not GpValidName(Nm) Then
  Begin
    Dummy := GBox(GeFr, Acc('Nom de projet incorrect : il ne peut ^xtre vide ni contenir \ / : * ? " < > |'),
                  Acc('T^el^echarger des projets'), MB_OK Or MB_WARNING);
    Exit;
  End;
  If (D = '') Or SamePath(NoSlash(D), NoSlash(GP_ROOT)) Then D := GpDefDir(Nm);
  If Pos('"', D) > 0 Then D := '';
  If D <> '' Then D := NoSlash(FullPath(D));
  If (Length(D) <= 3) Or (D[2] <> ':') Then
  Begin
    Dummy := GBox(GeFr, Acc('Dossier de destination incorrect : un sous-dossier complet, ex. : ') + GpDefDir(Nm),
                  Acc('T^el^echarger des projets'), MB_OK Or MB_WARNING);
    Exit;
  End;
  J := GpFind(Nm);
  If (J > 0) And (J <> GeIdx) Then
  Begin
    Dummy := GBox(GeFr, Acc('Un projet porte d^ej^a ce nom : ') + Nm, Acc('T^el^echarger des projets'),
                  MB_OK Or MB_WARNING);
    Exit;
  End;
  If GeIdx = 0 Then
  Begin
    If GpN >= MAXGP Then
    Begin
      Dummy := GBox(GeFr, Acc('La liste est pleine (') + IStr(MAXGP) + ' projets).', Acc('T^el^echarger des projets'),
                    MB_OK Or MB_WARNING);
      Exit;
    End;
    Inc(GpN);
    K := GpN;
  End
  Else K := GeIdx;
  GpName[K] := Copy(Nm, 1, 60);
  GpUrl[K] := U;
  GpDir[K] := D;
  GpSave;
  GpSel := K;
  GeClose;
  GpFill;
  StatusMsg := Acc('Projet enregistr^e : ') + GpName[K];
  RedrawStatus;
End;

{ un champ de la boite Ajouter / Modifier a change : le nom suit
  l'adresse et le dossier suit le nom, tant qu'on ne les a pas tapes }
Procedure GeChanged(Id : LongInt);
Var Nm : String;
Begin
  If GeSetting Or (GeCl = 0) Then Exit;
  GeSetting := True;
  Case Id Of
    ID_GEURL :
      If GeNameAuto Then
        Dummy := WinSetWindowText(WinWindowFromID(GeCl, ID_GENAME), Z(GpRepoName(CtlText(GeCl, ID_GEURL))));
    ID_GENAME : GeNameAuto := False;
    ID_GEDIR : GeDirAuto := False;
  End;
  If GeDirAuto And (Id <> ID_GEDIR) Then
  Begin
    Nm := CtlText(GeCl, ID_GENAME);
    If Nm = '' Then Dummy := WinSetWindowText(WinWindowFromID(GeCl, ID_GEDIR), Z(GP_ROOT))
    Else Dummy := WinSetWindowText(WinWindowFromID(GeCl, ID_GEDIR), Z(GpDefDir(Nm)));
  End;
  GeSetting := False;
End;

Function GeProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  GeProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        GeCl := H;
        If GeIdx > 0 Then
        Begin
          Dummy := MkEntry(H, ID_GENAME, 206, 112, 300, GpName[GeIdx]);
          Dummy := MkEntry(H, ID_GEURL, 206, 84, 300, GpUrl[GeIdx]);
          Dummy := MkEntry(H, ID_GEDIR, 206, 56, 300, GpDir[GeIdx]);
        End
        Else
        Begin
          Dummy := MkEntry(H, ID_GENAME, 206, 112, 300, '');
          Dummy := MkEntry(H, ID_GEURL, 206, 84, 300, '');
          Dummy := MkEntry(H, ID_GEDIR, 206, 56, 300, GP_ROOT);
        End;
        Dummy := MkButton(H, ID_DOK, 330, 10, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 422, 10, 84, 'Annuler', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DlgText(Hps, Hh, 10, Hh - 156, Acc('Ex. : ') + GP_DEFURL, CLR_DARKBLUE);
        DlgText(Hps, Hh, 10, Hh - 130, 'Nom du projet :', CLR_BLACK);
        DlgText(Hps, Hh, 10, Hh - 102, Acc('Adresse du d^ep^ot Git :'), CLR_BLACK);
        DlgText(Hps, Hh, 10, Hh - 74, 'Dossier de destination :', CLR_BLACK);
        DlgText(Hps, Hh, 10, Hh - 32, Acc('Par d^efaut : ') + GP_ROOT + 'nom', CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If Hi16(Mp1) = EN_CHANGE Then GeChanged(Lo16(Mp1));
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then GeDone Else GeClose;
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then GeClose
      Else If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then GeDone
      Else GeProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : GeClose;
  Else
    GeProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ Ajouter... (K = 0) ou Modifier... le projet K }
Procedure GpEdit(K : LongInt);
Var Cl : LongInt;
Begin
  If GeFr <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, GeFr);
    Exit;
  End;
  If (K > GpN) Then Exit;
  If (K = 0) And (GpN >= MAXGP) Then
  Begin
    Dummy := GBox(GpFr, Acc('La liste est pleine (') + IStr(MAXGP) + ' projets).', Acc('T^el^echarger des projets'),
                  MB_OK Or MB_WARNING);
    Exit;
  End;
  GeIdx := K;
  GeNameAuto := K = 0;
  If K = 0 Then GeDirAuto := True
  Else GeDirAuto := SamePath(NoSlash(GpDir[K]), GpDefDir(GpName[K]));
  GeSetting := True;
  If K = 0 Then GeFr := OpenBox('PYGITED', 'Ajouter un projet', 524, 206, Cl)
  Else GeFr := OpenBox('PYGITED', 'Modifier le projet', 524, 206, Cl);
  GeSetting := False;
  If GeCl <> 0 Then
  Begin
    If K = 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(GeCl, ID_GEURL))
    Else Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(GeCl, ID_GENAME));
  End;
End;

Procedure GpDelete(K : LongInt);
Begin
  If (K < 1) Or (K > GpN) Then Exit;
  If GBox(GpFr, Acc('Retirer le projet ') + GpName[K] + Acc(' de la liste ? Les fichiers d^ej^a t^el^echarg^es (') +
          GpDir[K] + Acc(') ne sont pas effac^es.'), Acc('T^el^echarger des projets'),
          MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  GpRemove(K);
  GpSave;
  GpFill;
  StatusMsg := Acc('Projet retir^e de la liste.');
  RedrawStatus;
End;

{ Aide : la rubrique "Telecharger un projet" de l'aide de l'EDI, dans une
  boite de message }
Procedure GpHelp;
Var K, J : LongInt; S : String; InSec, Para : Boolean;
Begin
  LClr;
  InSec := False; Para := False;
  For K := 1 To HELP_LINES Do
  Begin
    If Copy(HelpText[K], 1, 3) = '## ' Then
    Begin
      If InSec Then Break;
      InSec := HelpText[K] = '## T^el^echarger un projet';
      Continue;
    End;
    If Not InSec Then Continue;
    S := HelpLine(HLP_IDE, K);
    If Trim(S) = '' Then
    Begin
      If Para Then LAdd(#10#10);
      Para := False;
    End
    Else
    Begin
      If Copy(S, 1, 2) = '- ' Then
      Begin
        If Para Then LAdd(#10);
      End
      Else If Para Then LAdd(' ');
      LAdd(Trim(S));
      Para := True;
    End;
  End;
  If TestMode Then Exit;
  J := GpFr;
  If J = 0 Then J := Frame;
  Inc(InModal);
  Dummy := WinMessageBox(HWND_DESKTOP, J, LongInt(@LBuf), Z2(Acc('Aide - T^el^echarger des projets')), 0,
                         MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Dec(InModal);
End;

{ Telecharger le projet K : GIT.EXE clone (ou pull) dans la Sortie }
Procedure GpDownload(K : LongInt);
Var P, D, A : String; R : LongInt; Pull : Boolean;
Begin
  If (K < 1) Or (K > GpN) Then Exit;
  P := FindTool('GIT');
  If P = '' Then
  Begin
    Dummy := GBox(GpFr, Acc('GIT.EXE (le client git d''OS2-Zero) est introuvable : ni dans le PATH, ni dans ') + ExeDir +
                  Acc(', ni dans C:\. Le t^el^echargement est impossible.'), Acc('T^el^echarger des projets'),
                  MB_OK Or MB_ERROR);
    Exit;
  End;
  D := NoSlash(FullPath(GpDir[K]));
  If (Length(D) <= 3) Or (D[2] <> ':') Then
  Begin
    Dummy := GBox(GpFr, Acc('Dossier de destination incorrect : ') + GpDir[K] + Acc(' (Modifier...).'),
                  Acc('T^el^echarger des projets'), MB_OK Or MB_ERROR);
    Exit;
  End;
  Pull := False;
  If IsDir(D + '\.git') Then
  Begin
    R := GBox(GpFr, Acc('Le dossier ') + D + Acc(' contient d^ej^a le d^ep^ot. Le mettre ^a jour (git pull) ?') +
              #10#10 + Acc('Non : ouvrir le dossier sans le mettre ^a jour.'), Acc('T^el^echarger des projets'),
              MB_YESNOCANCEL Or MB_QUERY);
    If R = MBID_NO Then
    Begin
      GpClose;
      ProjOpen(D);
      Exit;
    End;
    If R <> MBID_YES Then Exit;
    Pull := True;
  End
  Else If IsDir(D) And DirHasFiles(D) Then
  Begin
    Dummy := GBox(GpFr, Acc('Le dossier ') + D + Acc(' existe d^ej^a et n''est pas vide : git ne peut pas y ') +
                  Acc('t^el^echarger le d^ep^ot. Choisissez un autre dossier (Modifier...).'),
                  Acc('T^el^echarger des projets'), MB_OK Or MB_WARNING);
    Exit;
  End;
  { le repertoire parent (C:\SOURCE) est cree s'il manque }
  If Not MakeDirs(DirOf(D)) Then
  Begin
    Dummy := GBox(GpFr, Acc('Impossible de cr^eer le dossier ') + NoSlash(DirOf(D)) + '.',
                  Acc('T^el^echarger des projets'), MB_OK Or MB_ERROR);
    Exit;
  End;
  A := GitArgs(GpUrl[K], D, Pull);
  GitDest := D; GitName := GpName[K]; GitPull := Pull;
  GpSel := K;
  GpClose;
  If Pull Then
  Begin
    If Not RunStart(P, A, D + '\', 'git ' + A, RK_GIT) Then Exit;
  End
  Else If Not RunStart(P, A, DirOf(D), 'git ' + A, RK_GIT) Then Exit;
  If Pull Then StatusMsg := Acc('Mise ^a jour de ') + GitName + ' (git pull)...'
  Else StatusMsg := Acc('T^el^echargement de ') + GitName + ' (git clone)...';
  RedrawStatus;
End;

{ fin de GIT.EXE (RunFinish) : ouvrir le dossier, ou expliquer l'echec }
Procedure GitDone(Err : Boolean);
Var Ok : Boolean; S : String;
Begin
  Ok := Not Err;
  { sans code de sortie (ligne entre guillemets) : le depot doit exister }
  If Ok And Not IsDir(GitDest + '\.git') Then Ok := False;
  If Ok Then
  Begin
    If GitPull Then OutLine(Acc('[Projet ') + GitName + Acc(' mis ^a jour : ') + GitDest + ']', OA_GREEN)
    Else OutLine(Acc('[Projet ') + GitName + Acc(' t^el^echarg^e dans ') + GitDest + ']', OA_GREEN);
    RedrawWin(OutWin);
    ProjOpen(GitDest);
    If GitPull Then StatusMsg := Acc('Projet mis ^a jour et ouvert : ') + GitDest
    Else StatusMsg := Acc('Projet t^el^echarg^e et ouvert : ') + GitDest;
    MenuStates;
    Redraw;
  End
  Else
  Begin
    OutLine(Acc('[Le t^el^echargement de ') + GitName + Acc(' a ^echou^e]'), OA_RED);
    RedrawWin(OutWin);
    S := '';
    LClr;
    If GitPull Then LAdd(Acc('La mise ^a jour de ') + GitName + Acc(' a ^echou^e') + S + '.')
    Else LAdd(Acc('Le t^el^echargement de ') + GitName + Acc(' a ^echou^e') + S + '.');
    If GitMsg <> '' Then
    Begin
      LAdd(#10#10);
      LAdd(GitMsg);
    End;
    LAdd(#10#10);
    LAdd(Acc('V^erifiez l''adresse du d^ep^ot et l''acc^gs au r^eseau (Outils r^eseau ; derri^gre un proxy : ') +
         'SET HTTPS_PROXY=http://' + Acc('h^ote:port') + ').');
    LAdd(Acc(' Les messages de git sont dans la fen^xtre Sortie.'));
    StatusMsg := Acc('T^el^echargement de ') + GitName + Acc(' : ^echec');
    If TestMode Then Exit;
    Dummy := LMsgBox(Acc('T^el^echarger des projets'), MB_OK Or MB_ERROR);
  End;
End;

Function GpProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, K : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  GpProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        GpCl := H;
        GpLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 122, 566, 190, H, HWND_TOP, ID_GLIST, 0, 0);
        Dummy := MkButton(H, ID_GDL, 8, 8, 104, Acc('~T^el^echarger'), True);
        Dummy := MkButton(H, ID_GADD, 118, 8, 92, '~Ajouter...', False);
        Dummy := MkButton(H, ID_GMOD, 216, 8, 100, '~Modifier...', False);
        Dummy := MkButton(H, ID_GDEL, 322, 8, 90, '~Supprimer', False);
        Dummy := MkButton(H, ID_GCLOSE, 418, 8, 76, 'Fermer', False);
        Dummy := MkButton(H, ID_GHELP, 500, 8, 74, 'Aide', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        { titres des colonnes, au-dessus du texte de la liste (marge de 8 points) }
        DlgText(Hps, Hh, 18, Hh - 334, 'Projet', CLR_BLACK);
        DlgText(Hps, Hh, 18 + 26 * CHW, Hh - 334, 'Dossier de destination', CLR_BLACK);
        K := GpSel;
        If (K >= 1) And (K <= GpN) Then
        Begin
          DlgText(Hps, Hh, 10, Hh - 112, 'Adresse : ' + Copy(GpUrl[K], 1, 60), CLR_DARKBLUE);
          DlgText(Hps, Hh, 10, Hh - 94, 'Dossier : ' + Copy(GpDir[K], 1, 60), CLR_DARKBLUE);
          DlgText(Hps, Hh, 10, Hh - 76, Acc('^Etat   : ') + GpState, CLR_BLACK);
        End
        Else DlgText(Hps, Hh, 10, Hh - 112, Acc('Aucun projet : Ajouter... pour en d^efinir un.'), CLR_DARKGRAY);
        S := Acc('T^el^echarger : GIT.EXE clone (ou pull), sortie dans la fen^xtre Sortie');
        DlgText(Hps, Hh, 10, Hh - 54, S, CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If Lo16(Mp1) = ID_GLIST Then
      Begin
        If Hi16(Mp1) = LN_SELECT Then
        Begin
          GpSel := GpCur;
          GpShowSel;
        End
        Else If Hi16(Mp1) = LN_ENTER Then
        Begin
          If GeFr = 0 Then GpDownload(GpCur);
        End;
      End;
    WM_COMMAND :
      Begin
        K := Lo16(Mp1);
        If (GeFr <> 0) And (K <> ID_GHELP) And (K <> ID_GCLOSE) And (K <> ID_DCANCEL) Then
        Begin
          { la boite Ajouter / Modifier est ouverte : elle d'abord }
          Dummy := WinSetActiveWindow(HWND_DESKTOP, GeFr);
          Exit;
        End;
        Case K Of
          ID_GDL : If GpCur > 0 Then GpDownload(GpCur)
                   Else Dummy := GBox(GpFr, Acc('Choisissez un projet dans la liste.'), Acc('T^el^echarger des projets'),
                                      MB_OK Or MB_INFORMATION);
          ID_GADD : GpEdit(0);
          ID_GMOD : If GpCur > 0 Then GpEdit(GpCur);
          ID_GDEL : If GpCur > 0 Then GpDelete(GpCur);
          ID_GHELP : GpHelp;
        Else
          GpClose;
        End;
      End;
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then GpClose
      Else If KeyDown(Mp1) And (Hi16(Mp2) = VK_F1) Then GpHelp
      Else If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
      Begin
        If GpCur > 0 Then GpDownload(GpCur);
      End
      Else GpProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : GpClose;
  Else
    GpProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ Fichier, Telecharger un projet... }
Procedure ShowGitDlg;
Var Cl : LongInt;
Begin
  If GpFr <> 0 Then
  Begin
    If GeFr <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, GeFr)
    Else Dummy := WinSetActiveWindow(HWND_DESKTOP, GpFr);
    Exit;
  End;
  GpLoad;
  If (GpSel < 1) Or (GpSel > GpN) Then GpSel := 1;
  If GpN = 0 Then GpSel := 0;
  GpFr := OpenBox('PYGIT', Acc('T^el^echarger des projets'), 592, 376, Cl);
  If GpFr = 0 Then Exit;
  GpFill;
  If GpLb <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, GpLb);
End;


{ ==================================================================== }
{ Menus (gabarit construit en memoire, puis WinCreateMenu)              }
{ ==================================================================== }

Const
  NFTPL = 6;                           { modeles de fichiers }

Var
  MLev : LongInt;
  MCnt : Array[0..7] Of LongInt;

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

{ debut d'un menu (ou sous-menu) : le nombre d'elements est compte }
Function MenuOpen : LongInt;
Begin
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
  Inc(MLev);
  MCnt[MLev] := 0;
End;

Procedure MenuEnd(H : LongInt);
Begin
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, MCnt[MLev]);
  Dec(MLev);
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
  Inc(MCnt[MLev]);
End;

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

Function ChkA(B : Boolean) : LongInt;
Begin
  If B Then ChkA := MIA_CHECKED Else ChkA := 0;
End;

Function DisA(B : Boolean) : LongInt;
Begin
  If B Then DisA := MIA_DISABLED Else DisA := 0;
End;

{ attribut d'un element (recherche dans les sous-menus) }
Procedure MenuAttr(Id, Mask : LongInt; On : Boolean);
Begin
  If (MenuHw = 0) Or TestMode Then Exit;
  If On Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Mask Or (Mask Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Mask);
End;

{ sous-menu de l'element Id }
Function SubMenu(Id : LongInt) : LongInt;
Var It : Array[0..3] Of LongInt;
Begin
  SubMenu := 0;
  If (MenuHw = 0) Or TestMode Then Exit;
  FillChar(It, SizeOf(It), 0);
  If WinSendMsg(MenuHw, MM_QUERYITEM, Id Or $10000, LongInt(@It)) <> 0 Then SubMenu := It[2];
End;

Procedure MenuInsert(Sub, Style, Attr, Id : LongInt; S : String);
Var It : Array[0..3] Of LongInt;
Begin
  It[0] := $FFFF Or (Style Shl 16);
  It[1] := Attr Or (Id Shl 16);
  It[2] := 0; It[3] := 0;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := WinSendMsg(Sub, MM_INSERTITEM, LongInt(@It), LongInt(@TxtBuf));
End;

{ menu Fenetre : la liste des fenetres ouvertes }
Procedure UpdateWinMenu;
Var Sub, K, A, T : LongInt; S : String;
Begin
  Sub := SubMenu(600);
  If Sub = 0 Then Exit;
  For K := CM_WIN0 - 1 To CM_WIN0 + MAXWIN - 1 Do Dummy := WinSendMsg(Sub, MM_DELETEITEM, K, 0);
  If NZ = 0 Then Exit;
  MenuInsert(Sub, MIS_SEPARATOR, 0, CM_WIN0 - 1, '');
  T := TopWin;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used Then
    Begin
      If K = T Then A := MIA_CHECKED Else A := 0;
      S := WinTitle(K);
      If Wins[K].Num < 10 Then S := '~' + IStr(Wins[K].Num) + ' ' + S Else S := IStr(Wins[K].Num) + ' ' + S;
      MenuInsert(Sub, MIS_TEXT, A, CM_WIN0 + K, Copy(S, 1, 60));
    End;
End;

{ Fichier, Fichiers recents }
Procedure BuildRecentMenu;
Var Sub, K, N : LongInt;
Begin
  Sub := SubMenu(CM_RECMENU);
  If Sub = 0 Then Exit;
  For K := CM_REC0 To CM_RECNONE Do Dummy := WinSendMsg(Sub, MM_DELETEITEM, K, 0);
  N := 0;
  For K := 1 To MAXREC Do
    If Recent[K] <> '' Then
    Begin
      MenuInsert(Sub, MIS_TEXT, 0, CM_REC0 + K - 1, '~' + IStr(K) + ' ' + Copy(Recent[K], 1, 56));
      Inc(N);
    End;
  If N = 0 Then MenuInsert(Sub, MIS_TEXT, MIA_DISABLED, CM_RECNONE, '(aucun)');
End;

{ Fichier, Dossiers recents }
Procedure BuildPRecentMenu;
Var Sub, K, N : LongInt;
Begin
  Sub := SubMenu(CM_PRECMENU);
  If Sub = 0 Then Exit;
  For K := CM_PREC0 To CM_PRECNONE Do Dummy := WinSendMsg(Sub, MM_DELETEITEM, K, 0);
  N := 0;
  For K := 1 To MAXPREC Do
    If PRecent[K] <> '' Then
    Begin
      MenuInsert(Sub, MIS_TEXT, 0, CM_PREC0 + K - 1, '~' + IStr(K) + ' ' + Copy(PRecent[K], 1, 56));
      Inc(N);
    End;
  If N = 0 Then MenuInsert(Sub, MIS_TEXT, MIA_DISABLED, CM_PRECNONE, '(aucun)');
End;

Procedure MenuStates;
Var W : LongInt;
Begin
  W := SrcWin;
  MenuAttr(CM_STOP, MIA_DISABLED, Not (RunBusy Or ConBusy));
  { debogueur (demande 227) }
  MenuAttr(CM_DBGSTART, MIA_DISABLED, DbgSess);
  MenuAttr(CM_DBGSTOP, MIA_DISABLED, Not DbgSess);
  MenuAttr(CM_DBGCONT, MIA_DISABLED, Not DbgStopped);
  MenuAttr(CM_DBGOUT, MIA_DISABLED, Not DbgStopped);
  MenuAttr(CM_DBGINTO, MIA_DISABLED, DbgSess And Not DbgStopped);
  MenuAttr(CM_DBGOVER, MIA_DISABLED, DbgSess And Not DbgStopped);
  MenuAttr(CM_DBGCURSOR, MIA_DISABLED, DbgSess And Not DbgStopped);
  MenuAttr(CM_DBGBPCLR, MIA_DISABLED, BpN = 0);
  MenuAttr(CM_VTOOL, MIA_CHECKED, ShowTool);
  MenuAttr(CM_VSTATUS, MIA_CHECKED, ShowStatus);
  MenuAttr(CM_VLINES, MIA_CHECKED, ShowLines);
  MenuAttr(CM_DIRCLOSE, MIA_DISABLED, ProjDir = '');
  MenuAttr(CM_CONRESTART, MIA_DISABLED, Not ConBusy);
  MenuAttr(CM_ZCONDA, MIA_DISABLED, Not FileExists('C:\ZCONDA.EXE'));
  MenuAttr(CM_EOLLF, MIA_CHECKED, (W >= 0) And (Wins[W].Eol = EL_LF));
  MenuAttr(CM_EOLCRLF, MIA_CHECKED, (W >= 0) And (Wins[W].Eol = EL_CRLF));
  MenuAttr(CM_ENCUTF8, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_UTF8));
  MenuAttr(CM_ENCBOM, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_BOM));
  MenuAttr(CM_ENC850, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_850));
End;

Function FTplName(I : LongInt) : String;
Begin
  Case I Of
    0 : FTplName := 'Programme ~Python (.py)';
    1 : FTplName := '~Module avec fonctions (.py)';
    2 : FTplName := '~Classe (.py)';
    3 : FTplName := 'Programme ~interactif (input) (.py)';
    4 : FTplName := '~Tests unittest (.py)';
  Else
    FTplName := 'Fichier ~texte (.txt)';
  End;
End;

Procedure BuildMenu;
Var H0, H1, H2, K : LongInt;
Begin
  MenuLen := 0; MLev := 0;
  H0 := MenuOpen;
  { Fichier }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouveau' + Chr(9) + 'Ctrl+N');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_TPLMENU, Acc('Nouveau ^a partir d''un ~mod^gle'));
  H2 := MenuOpen;
  For K := 0 To NTPL - 1 Do MItem(MIS_TEXT, 0, CM_TPL0 + K, FTplName(K));
  MenuEnd(H2);
  MItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir...' + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT, 0, CM_SAMPLES, '~Exemples (C:\PYTHON)...');
  MItem(MIS_TEXT, 0, CM_OPENDIR, 'Ouvrir un ~dossier...');
  MItem(MIS_TEXT, 0, CM_DIRCLOSE, 'Fermer le dossier (e~xplorateur)');
  MSep;
  { demande 356 : depots Git a telecharger (boite Telecharger des projets) }
  MItem(MIS_TEXT, 0, CM_GITDL, Acc('T^el^echarger un ~projet...'));
  MSep;
  MItem(MIS_TEXT, 0, CM_SAVE, 'En~registrer' + Chr(9) + 'Ctrl+S');
  MItem(MIS_TEXT, 0, CM_SAVEAS, 'Enregistrer ~sous...');
  MItem(MIS_TEXT, 0, CM_SAVEALL, 'Enregistrer ~tout');
  MItem(MIS_TEXT, 0, CM_CLOSE, '~Fermer' + Chr(9) + 'Ctrl+F4');
  MSep;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_RECMENU, Acc('Fichiers r^e~cents'));
  H2 := MenuOpen;
  MItem(MIS_TEXT, MIA_DISABLED, CM_RECNONE, '(aucun)');
  MenuEnd(H2);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_PRECMENU, Acc('Dossiers r^ecen~ts'));
  H2 := MenuOpen;
  MItem(MIS_TEXT, MIA_DISABLED, CM_PRECNONE, '(aucun)');
  MenuEnd(H2);
  MSep;
  MItem(MIS_TEXT, 0, CM_EXIT, '~Quitter' + Chr(9) + 'Alt+F4');
  MenuEnd(H1);
  { Edition }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~' + Acc('^Edition'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler' + Chr(9) + 'Ctrl+Z');
  MItem(MIS_TEXT, 0, CM_REDO, Acc('~R^etablir') + Chr(9) + 'Ctrl+Y');
  MSep;
  MItem(MIS_TEXT, 0, CM_CUT, '~Couper' + Chr(9) + 'Ctrl+X');
  MItem(MIS_TEXT, 0, CM_COPY, 'C~opier' + Chr(9) + 'Ctrl+C');
  MItem(MIS_TEXT, 0, CM_PASTE, 'Co~ller' + Chr(9) + 'Ctrl+V');
  MItem(MIS_TEXT, 0, CM_CLEAR, '~Supprimer' + Chr(9) + 'Suppr');
  MItem(MIS_TEXT, 0, CM_SELALL, Acc('~Tout s^electionner') + Chr(9) + 'Ctrl+A');
  MSep;
  MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter (#)' + Chr(9) + 'Ctrl+K');
  MItem(MIS_TEXT, 0, CM_UNCOMMENT, Acc('~D^ecommenter') + Chr(9) + 'Ctrl+U');
  MItem(MIS_TEXT, 0, CM_INDENT, '~Indenter' + Chr(9) + 'Tab');
  MItem(MIS_TEXT, 0, CM_UNINDENT, Acc('D^esi~ndenter') + Chr(9) + 'Maj+Tab');
  MSep;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_EOLMENU, '~Fins de ligne');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_EOLLF, '~LF (Unix)');
  MItem(MIS_TEXT, 0, CM_EOLCRLF, '~CR LF (OS/2, DOS)');
  MenuEnd(H2);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_ENCMENU, '~Encodage');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_ENCUTF8, '~UTF-8 (Python)');
  MItem(MIS_TEXT, 0, CM_ENCBOM, 'UTF-8 avec ~BOM');
  MItem(MIS_TEXT, 0, CM_ENC850, Acc('~CP850 (page de code d''OS/2)'));
  MenuEnd(H2);
  MenuEnd(H1);
  { Rechercher }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 250, '~Rechercher');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_FIND, '~Rechercher...' + Chr(9) + 'Ctrl+F');
  MItem(MIS_TEXT, 0, CM_FINDNEXT, '~Suivant' + Chr(9) + 'F3');
  MItem(MIS_TEXT, 0, CM_REPLACE, 'Re~mplacer...' + Chr(9) + 'Ctrl+H');
  MSep;
  MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
  MItem(MIS_TEXT, 0, CM_MATCH, Acc('Parenth^gse ~correspondante') + Chr(9) + 'Ctrl+B');
  MenuEnd(H1);
  { Affichage }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, '~Affichage');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_VTREE, '~Explorateur');
  MItem(MIS_TEXT, 0, CM_VOUT, 'S~ortie' + Chr(9) + 'F12');
  MItem(MIS_TEXT, 0, CM_VCON, '~Console Python' + Chr(9) + 'F11');
  MSep;
  MItem(MIS_TEXT, ChkA(ShowTool), CM_VTOOL, '~Barre d''outils');
  MItem(MIS_TEXT, ChkA(ShowStatus), CM_VSTATUS, Acc('Barre d''^e~tat'));
  MItem(MIS_TEXT, ChkA(ShowLines), CM_VLINES, Acc('~Num^eros de ligne'));
  MenuEnd(H1);
  { Executer }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 500, Acc('E~x^ecuter'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RUNFILE, Acc('~Ex^ecuter (python fichier.py)') + Chr(9) + 'F5');
  MItem(MIS_TEXT, 0, CM_RUNARGS, Acc('Ex^ecuter avec des ~arguments...') + Chr(9) + 'Ctrl+F5');
  MItem(MIS_TEXT, 0, CM_RUNMOD, Acc('Ex^ecuter un ~module (python -m)...'));
  MItem(MIS_TEXT, 0, CM_RUNCMD, 'Commande ~python...');
  MSep;
  MItem(MIS_TEXT, 0, CM_CHECK, Acc('~V^erifier la syntaxe (py_compile)') + Chr(9) + 'Ctrl+F9');
  MSep;
  MItem(MIS_TEXT, 0, CM_CONSOLE, '~Console Python' + Chr(9) + 'F11');
  MItem(MIS_TEXT, 0, CM_RUNCON, Acc('Ex^ecuter dans la c~onsole (python -i)'));
  MItem(MIS_TEXT, 0, CM_SENDSEL, Acc('Envoyer la ~s^election ^a la console') + Chr(9) + 'Ctrl+Entr' + Chr(130) + 'e');
  MItem(MIS_TEXT, MIA_DISABLED, CM_CONRESTART, Acc('~Red^emarrer la console'));
  MSep;
  MItem(MIS_TEXT, MIA_DISABLED, CM_STOP, Acc('Arr^x~ter') + Chr(9) + 'Maj+F5');
  MenuEnd(H1);
  { Deboguer (demande 227) }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_DBGMENU, Acc('~D^eboguer'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_DBGSTART, Acc('~D^emarrer le d^ebogage') + Chr(9) + 'Maj+F7');
  MItem(MIS_TEXT, MIA_DISABLED, CM_DBGCONT, '~Continuer' + Chr(9) + 'F5');
  MItem(MIS_TEXT, 0, CM_DBGINTO, Acc('Pas ^a pas ~d^etaill^e') + Chr(9) + 'F7');
  MItem(MIS_TEXT, 0, CM_DBGOVER, Acc('Pas ^a pas ~principal') + Chr(9) + 'F8');
  MItem(MIS_TEXT, MIA_DISABLED, CM_DBGOUT, '~Sortir de la fonction' + Chr(9) + 'Maj+F8');
  MItem(MIS_TEXT, 0, CM_DBGCURSOR, Acc('Ex^ecuter ~jusqu''au curseur') + Chr(9) + 'F4');
  MItem(MIS_TEXT, MIA_DISABLED, CM_DBGSTOP, Acc('~Arr^xter') + Chr(9) + 'Maj+F5');
  MSep;
  MItem(MIS_TEXT, 0, CM_DBGBP, Acc('Point d''~arr^xt (poser, enlever)') + Chr(9) + 'F9');
  MItem(MIS_TEXT, 0, CM_DBGBPCOND, Acc('Point d''arr^xt c~onditionnel...') + Chr(9) + 'Maj+F9');
  MItem(MIS_TEXT, 0, CM_DBGBPCLR, Acc('~Enlever tous les points d''arr^xt'));
  MItem(MIS_TEXT, 0, CM_DBGWATCH, Acc('Ajouter un ~espion...') + Chr(9) + 'Ctrl+W');
  MSep;
  MItem(MIS_TEXT, 0, CM_DBGVVARS, '~Variables');
  MItem(MIS_TEXT, 0, CM_DBGVSTACK, 'Pile d''app~els');
  MItem(MIS_TEXT, 0, CM_DBGVWATCH, 'Esp~ions');
  MItem(MIS_TEXT, 0, CM_DBGVBPS, Acc('Liste des ~points d''arr^xt'));
  MenuEnd(H1);
  { Outils }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 569, '~Outils');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_ZCONDA, Acc('~ZeroConda (paquets Python)'));
  MItem(MIS_TEXT, 0, CM_CONDA, Acc('Commande ~conda...'));
  MItem(MIS_TEXT, 0, CM_CMDWIN, Acc('~Fen^xtre de commandes (dossier du fichier)'));
  MItem(MIS_TEXT, 0, CM_VERSIONS, '~Version de Python (sys.version, sys.path)');
  MSep;
  MItem(MIS_TEXT, 0, CM_OPTIONS, '~Options...');
  MenuEnd(H1);
  { Fenetre }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 600, Acc('Fe~n^xtre'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_CASCADE, '~Cascade' + Chr(9) + 'Maj+F3');
  MItem(MIS_TEXT, 0, CM_TILE, Acc('~Mosa^tque') + Chr(9) + 'Maj+F4');
  MItem(MIS_TEXT, 0, CM_NEXT, '~Suivante' + Chr(9) + 'Ctrl+F6');
  MItem(MIS_TEXT, 0, CM_WINLIST, '~Liste...' + Chr(9) + 'Alt+0');
  MSep;
  MItem(MIS_TEXT, 0, CM_CLOSEALL, '~Fermer les sources');
  MenuEnd(H1);
  { Aide }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 700, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_HELP, Acc('~Aide de l''EDI'));
  MItem(MIS_TEXT, 0, CM_WORDHELP, 'Aide sur le ~mot' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_LANG, '~Rappel du langage Python' + Chr(9) + 'Maj+F1');
  MItem(MIS_TEXT, 0, CM_BUILTINS, Acc('~Fonctions int^egr^ees et modules'));
  MItem(MIS_TEXT, 0, CM_KEYS, 'Raccourcis ~clavier');
  MSep;
  MItem(MIS_TEXT, 0, CM_PYHELP, 'Aide de ~python (python --help)');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, 'A ~propos de Python Developer...');
  MenuEnd(H1);
  MenuEnd(H0);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
  BuildRecentMenu;
  BuildPRecentMenu;
  UpdateWinMenu;
  MenuStates;
End;

{ menu contextuel au point (X, Y) de PM }
Procedure ShowContext(X, Y : LongInt);
Var H0, W, A, I, C : LongInt; S : String;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  MenuLen := 0; MLev := 0;
  H0 := MenuOpen;
  Case Wins[W].Kind Of
    WK_OUT, WK_CON :
      Begin
        C := ChanOf(W);
        SelChan(C);
        MItem(MIS_TEXT, DisA(OutSelA < 0), CM_OUTCOPY, '~Copier' + Chr(9) + 'Ctrl+C');
        MItem(MIS_TEXT, DisA(OutN = 0), CM_OUTCOPYALL, 'Copier ~tout');
        MItem(MIS_TEXT, DisA(OutN = 0), CM_OUTCLR, '~Effacer');
        MSep;
        MItem(MIS_TEXT, DisA(OutSelA < 0), CM_OUTGO, Acc('~Aller ^a la position (File "...", line N)'));
        MSep;
        If C = 0 Then
          MItem(MIS_TEXT, DisA(Not RunBusy), CM_STOP, Acc('Arr^x~ter le programme') + Chr(9) + 'Maj+F5')
        Else
        Begin
          MItem(MIS_TEXT, 0, CM_CONRESTART, Acc('~Red^emarrer la console'));
          MItem(MIS_TEXT, DisA(Not ConBusy), CM_STOP, Acc('Arr^x~ter la console'));
        End;
        SelChan(0);
      End;
    WK_TREE :
      Begin
        I := Wins[W].CY;
        S := '';
        If (I >= 0) And (I < TrN) And Not TrDir[I] Then S := UpStr(ExtOf(TrName[I]));
        MItem(MIS_TEXT, DisA(TrN = 0), CM_TREEOPEN, '~Ouvrir' + Chr(9) + Acc('Entr^ee'));
        MItem(MIS_TEXT, DisA(S <> '.PY'), CM_TREERUN, Acc('~Ex^ecuter avec python'));
        MSep;
        MItem(MIS_TEXT, DisA(ProjDir = ''), CM_TREEREF, '~Actualiser');
        MItem(MIS_TEXT, 0, CM_CMDWIN, Acc('~Fen^xtre de commandes ici'));
      End;
    WK_VARS :
      Begin
        MItem(MIS_TEXT, DisA(VrN = 0), CM_VAREXP, Acc('~D^evelopper / r^eduire') + Chr(9) + Acc('Entr^ee'));
        MItem(MIS_TEXT, DisA((DOpenN = 0) Or (VrN = 0)), CM_VARCOLL, Acc('~Tout r^eduire'));
        MSep;
        MItem(MIS_TEXT, DisA(VrN = 0), CM_DBGWATCH, Acc('Ajouter un ~espion...') + Chr(9) + 'Ctrl+W');
      End;
    WK_STACK :
      MItem(MIS_TEXT, DisA(DfN = 0), CM_STKGO, Acc('~Aller au cadre (variables de ce cadre)') + Chr(9) + Acc('Entr^ee'));
    WK_WATCH :
      Begin
        MItem(MIS_TEXT, 0, CM_DBGWATCH, '~Ajouter...' + Chr(9) + 'Inser');
        MItem(MIS_TEXT, DisA(WaN = 0), CM_WATEDIT, '~Modifier...' + Chr(9) + Acc('Entr^ee'));
        MItem(MIS_TEXT, DisA(WaN = 0), CM_WATDEL, '~Enlever' + Chr(9) + 'Suppr');
        MItem(MIS_TEXT, DisA(WaN = 0), CM_WATCLR, '~Tout effacer');
      End;
    WK_BPS :
      Begin
        MItem(MIS_TEXT, DisA(BpN = 0), CM_BPGO, Acc('~Aller ^a la ligne') + Chr(9) + Acc('Entr^ee'));
        MItem(MIS_TEXT, DisA(BpN = 0), CM_DBGBPCOND, '~Condition...');
        MItem(MIS_TEXT, DisA(BpN = 0), CM_BPDEL, '~Enlever' + Chr(9) + 'Suppr');
        MItem(MIS_TEXT, DisA(BpN = 0), CM_DBGBPCLR, '~Tout enlever');
      End;
  Else
    Begin
      If HasSel(W) Then A := 0 Else A := MIA_DISABLED;
      MItem(MIS_TEXT, A, CM_CUT, '~Couper' + Chr(9) + 'Ctrl+X');
      MItem(MIS_TEXT, A, CM_COPY, 'C~opier' + Chr(9) + 'Ctrl+C');
      MItem(MIS_TEXT, 0, CM_PASTE, 'Co~ller' + Chr(9) + 'Ctrl+V');
      MItem(MIS_TEXT, A, CM_CLEAR, '~Supprimer' + Chr(9) + 'Suppr');
      MItem(MIS_TEXT, 0, CM_SELALL, Acc('~Tout s^electionner') + Chr(9) + 'Ctrl+A');
      MSep;
      MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter (#)' + Chr(9) + 'Ctrl+K');
      MItem(MIS_TEXT, 0, CM_UNCOMMENT, Acc('~D^ecommenter') + Chr(9) + 'Ctrl+U');
      MItem(MIS_TEXT, 0, CM_MATCH, Acc('Parenth^gse co~rrespondante') + Chr(9) + 'Ctrl+B');
      MSep;
      MItem(MIS_TEXT, 0, CM_WORDHELP, 'Aide sur le ~mot' + Chr(9) + 'F1');
      MItem(MIS_TEXT, 0, CM_FIND, 'Rec~hercher...' + Chr(9) + 'Ctrl+F');
      MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
      MSep;
      MItem(MIS_TEXT, 0, CM_RUNFILE, Acc('Ex^ecute~r le fichier') + Chr(9) + 'F5');
      MItem(MIS_TEXT, 0, CM_SENDSEL, Acc('Envoyer ^a la co~nsole') + Chr(9) + 'Ctrl+Entr' + Chr(130) + 'e');
      MItem(MIS_TEXT, 0, CM_CHECK, Acc('~V^erifier la syntaxe') + Chr(9) + 'Ctrl+F9');
      MSep;
      MItem(MIS_TEXT, 0, CM_DBGBP, Acc('~Point d''arr^xt') + Chr(9) + 'F9');
      MItem(MIS_TEXT, DisA(DbgSess And Not DbgStopped), CM_DBGCURSOR, Acc('Ex^ecuter ~jusqu''ici') + Chr(9) + 'F4');
      MItem(MIS_TEXT, 0, CM_DBGWATCH, Acc('Ajouter un ~espion...') + Chr(9) + 'Ctrl+W');
    End;
  End;
  MenuEnd(H0);
  If CtxMenu <> 0 Then Dummy := WinDestroyWindow(CtxMenu);
  CtxMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
  If CtxMenu <> 0 Then Dummy := WinPopupMenu(Client, Client, CtxMenu, X, Y, 0, 0);
End;
{ ==================================================================== }
{ Enregistrer, modeles de fichiers, quitter                             }
{ ==================================================================== }

Function SaveDoc(W : LongInt) : Boolean;
Var D : String;
Begin
  SaveDoc := False;
  If (W < 0) Or Not Wins[W].Used Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If (Wins[W].FileName = '') Or (Wins[W].Caption <> '') Then
  Begin
    Activate(W);
    If ProjDir <> '' Then D := ProjDir
    Else If DirWritable(DlgDir) Then D := DlgDir
    Else D := WorkDir;
    If Wins[W].Caption <> '' Then D := D + 'AIDE.TXT'
    Else D := D + 'SANSNOM' + IStr(Wins[W].Untitled) + UntExt(W);
    OpenInput(DM_SAVEAS, 'Enregistrer sous', 'Nom du fichier :', D);
    Exit;
  End;
  If Not DirWritable(DirOf(Wins[W].FileName)) Then
  Begin
    Activate(W);
    ShowMsg(Acc('Le r^epertoire ') + DirOf(Wins[W].FileName) + Acc(' est en lecture seule (CD-ROM ?) : ') +
            Acc('choisissez un autre emplacement.'), 'Enregistrer', MB_OK Or MB_WARNING);
    OpenInput(DM_SAVEAS, 'Enregistrer sous', 'Nom du fichier :', WorkDir + NameOf(Wins[W].FileName));
    Exit;
  End;
  If SaveFile(W, Wins[W].FileName) Then
  Begin
    StatusMsg := Acc('Enregistr^e : ') + Wins[W].FileName;
    Redraw;
    SaveDoc := True;
  End;
End;

{ fin d'Enregistrer sous : S est le chemin complet choisi }
Function SaveAsDone(W : LongInt; S : String) : Boolean;
Var Old, OldKey : String; L : LongInt;
Begin
  SaveAsDone := False;
  If (W < 0) Or Not Wins[W].Used Then Exit;
  If Not DirWritable(DirOf(S)) Then
  Begin
    ShowMsg(Acc('Le r^epertoire ') + DirOf(S) + Acc(' est en lecture seule ou n''existe pas.'), 'Enregistrer sous',
            MB_OK Or MB_WARNING);
    Exit;
  End;
  Old := Wins[W].FileName;
  L := Wins[W].Lang;
  { un nouveau nom peut changer le langage (.py, .txt) avant l'ecriture }
  If Wins[W].Caption = '' Then Wins[W].Lang := LangOf(S);
  If Not SaveFile(W, S) Then
  Begin
    Wins[W].Lang := L;
    Exit;
  End;
  OldKey := BpKey(W);
  Wins[W].FileName := S;
  { les points d'arret suivent le nouveau nom (demande 227) }
  For L := 0 To BpN - 1 Do
    If BpKeyA[L] = OldKey Then BpKeyA[L] := BpKey(W);
  Wins[W].Caption := '';
  Wins[W].ReadOnly := False;
  Wins[W].RoWhy := '';
  Wins[W].Lang := LangOf(S);
  Wins[W].StValid := 0;
  UntExtA[W] := '';
  AddRecent(S);
  UpdateWinMenu;
  StatusMsg := Acc('Enregistr^e : ') + S;
  { un fichier ajoute au dossier ouvert apparait dans l'explorateur }
  If (ProjDir <> '') And (RelTo(S, ProjDir) <> S) And Not SamePath(Old, S) Then TreeBuild;
  Redraw;
  SaveAsDone := True;
End;

{ nouveau source a partir d'un modele (Fichier, Nouveau a partir d'un
  modele) }
Var TplW, TplL : LongInt;

Procedure TL(S : String);
Begin
  If TplL = 0 Then SetLine(TplW, 0, Acc(S))
  Else If DocIns(TplW, TplL, Acc(S)) Then ;
  Inc(TplL);
End;

Procedure NewFromTpl(I : LongInt);
Var W : LongInt;
Begin
  W := NewDoc;
  If W < 0 Then Exit;
  TplW := W; TplL := 0;
  UndoOff := True;
  Case I Of
    0 :
      Begin
        TL('#!/usr/bin/env python3');
        TL('"""Programme Python : python SANSNOM' + IStr(Wins[W].Untitled) + '.py arguments..."""');
        TL('import sys');
        TL('');
        TL('');
        TL('def main(args):');
        TL('    print("Bonjour depuis Python", sys.version.split()[0])');
        TL('    print("Arguments :", args)');
        TL('    return 0');
        TL('');
        TL('');
        TL('if __name__ == "__main__":');
        TL('    sys.exit(main(sys.argv[1:]))');
      End;
    1 :
      Begin
        TL('"""Module : des fonctions documentees (help(module) les montre)."""');
        TL('');
        TL('');
        TL('def moyenne(valeurs):');
        TL('    """Moyenne arithmetique d''une liste de nombres."""');
        TL('    if not valeurs:');
        TL('        raise ValueError("liste vide")');
        TL('    return sum(valeurs) / len(valeurs)');
        TL('');
        TL('');
        TL('def est_premier(n):');
        TL('    """Vrai si n est un nombre premier."""');
        TL('    if n < 2:');
        TL('        return False');
        TL('    d = 2');
        TL('    while d * d <= n:');
        TL('        if n % d == 0:');
        TL('            return False');
        TL('        d += 1');
        TL('    return True');
        TL('');
        TL('');
        TL('if __name__ == "__main__":');
        TL('    print(moyenne([1, 2, 3, 4]))');
        TL('    print([n for n in range(30) if est_premier(n)])');
      End;
    2 :
      Begin
        TL('"""Une classe avec un constructeur, des methodes et __repr__."""');
        TL('');
        TL('');
        TL('class Compte:');
        TL('    """Compte bancaire tres simple."""');
        TL('');
        TL('    def __init__(self, titulaire, solde=0.0):');
        TL('        self.titulaire = titulaire');
        TL('        self.solde = solde');
        TL('');
        TL('    def deposer(self, montant):');
        TL('        self.solde += montant');
        TL('        return self.solde');
        TL('');
        TL('    def retirer(self, montant):');
        TL('        if montant > self.solde:');
        TL('            raise ValueError("solde insuffisant")');
        TL('        self.solde -= montant');
        TL('        return self.solde');
        TL('');
        TL('    def __repr__(self):');
        TL('        return f"Compte({self.titulaire!r}, {self.solde:.2f})"');
        TL('');
        TL('');
        TL('if __name__ == "__main__":');
        TL('    c = Compte("Ada")');
        TL('    c.deposer(100)');
        TL('    c.retirer(30)');
        TL('    print(c)');
      End;
    3 :
      Begin
        TL('"""Programme interactif : input() lit la zone Entree de la Sortie."""');
        TL('');
        TL('nom = input("Votre nom ? ")');
        TL('age = int(input("Votre age ? "))');
        TL('print(f"Bonjour {nom}, dans 10 ans vous aurez {age + 10} ans.")');
      End;
    4 :
      Begin
        TL('"""Tests : python -m unittest, ou F5 sur ce fichier."""');
        TL('import unittest');
        TL('');
        TL('');
        TL('def addition(a, b):');
        TL('    return a + b');
        TL('');
        TL('');
        TL('class TestAddition(unittest.TestCase):');
        TL('    def test_entiers(self):');
        TL('        self.assertEqual(addition(1, 2), 3)');
        TL('');
        TL('    def test_chaines(self):');
        TL('        self.assertEqual(addition("a", "b"), "ab")');
        TL('');
        TL('');
        TL('if __name__ == "__main__":');
        TL('    unittest.main()');
      End;
  Else
    Begin
      TL('Notes');
      TL('');
      Wins[W].Lang := LG_TEXT;
      UntExtA[W] := '.txt';
    End;
  End;
  UndoOff := False;
  Wins[W].Modified := False;  UndoOff := False;
  Wins[W].Modified := False;
  Wins[W].StValid := 0;
  Wins[W].CX := 0; Wins[W].CY := 0;
  UpdateWinMenu;
  Redraw;
End;

Procedure Quit;
Begin
  If RunBusy Then
  Begin
    If AskYesNo(Acc('Un programme est en cours (') + RunCmd + Acc('). L''arr^xter et quitter ?'), PRODUCT,
                MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
    RunStop;
  End;
  If ConBusy Then PtyClose(1);
  ConBusy := False;
  IniSave;
  CloseCmd := CM_EXIT;
  If CloseAll Then Dummy := WinPostMsg(Client, WM_QUIT, 0, 0);
  CloseCmd := CM_CLOSE;
End;

{ ==================================================================== }
{ Commandes (menus, barre d'outils, touches)                            }
{ ==================================================================== }

Procedure EditCmd(Id : LongInt);
Var W : LongInt;
Begin
  W := ActEdit;
  If W < 0 Then Exit;
  Case Id Of
    CM_COPY :
      Begin
        CopySel(W);
        RedrawStatus;
        Exit;
      End;
    CM_SELALL :
      Begin
        SelectAll(W);
        Redraw;
        Exit;
      End;
    CM_MATCH :
      Begin
        GoMatch(W);
        Redraw;
        Exit;
      End;
  End;
  If Not CanEdit(W) Then Exit;
  UndoBegin(W, False);
  Case Id Of
    CM_UNDO :
      If Not UndoStep(W, False) Then StatusMsg := Acc('Rien ^a annuler')
      Else
      Begin
        ClampCursor(W);
        ShowCursor(W);
      End;
    CM_REDO :
      If Not UndoStep(W, True) Then StatusMsg := Acc('Rien ^a r^etablir')
      Else
      Begin
        ClampCursor(W);
        ShowCursor(W);
      End;
    CM_CUT : CutSel(W);
    CM_PASTE : Paste(W);
    CM_CLEAR : If Not DeleteSel(W) Then DeleteChar(W);
    CM_COMMENT : CommentBlock(W, True);
    CM_UNCOMMENT : CommentBlock(W, False);
    CM_INDENT : IndentBlock(W, 1);
    CM_UNINDENT : IndentBlock(W, -1);
  End;
  Redraw;
End;

{ Sortie ou Console (canal courant) : copier les lignes choisies (ou
  toutes) dans le presse-papiers }
Procedure OutCopy(All : Boolean);
Var A, B, K, J : LongInt; S : String;
Begin
  If OutN = 0 Then Exit;
  If All Or (OutSelA < 0) Then
  Begin
    A := 0; B := OutN - 1;
  End
  Else
  Begin
    A := MinI(OutSelA, OutSelB); B := MaxI(OutSelA, OutSelB);
  End;
  ClipN := 0;
  For K := A To B Do
  Begin
    S := TrimR(OutText(K));
    For J := 1 To Length(S) Do ClipPut(Ord(S[J]));
    If K < B Then
    Begin
      ClipPut(13); ClipPut(10);
    End;
  End;
  ClipBuf[ClipN] := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
  StatusMsg := IStr(B - A + 1) + Acc(' ligne(s) de la sortie copi^ee(s)');
  RedrawStatus;
End;

{ position de fichier de la ligne I de la Sortie ; Faux : aucune }
Function OutLocOf(I : LongInt; Var Fi : String; Var Ln, Cl : LongInt) : Boolean;
Var E : LongInt;
Begin
  OutLocOf := False;
  If (I < 0) Or (I >= OutN) Then Exit;
  If FindLoc(OutText(I), 1, E, Fi, Ln, Cl) <= 0 Then Exit;
  If (Fi = '') Or (Fi[1] = '<') Then Exit;
  { chemin relatif (python fichier.py) : dossier du dernier programme
    (Sortie) ou de la console }
  If (Pos(':', Fi) = 0) And (Copy(Fi, 1, 1) <> '\') Then
  Begin
    If (CurCh = 0) And (RunDir <> '') Then Fi := RunDir + Fi Else Fi := RunDirOf + Fi;
  End;
  OutLocOf := FileExists(Fi);
End;

{ ouvrir le source a la position citee par la ligne I de la Sortie }
Function OutGo(I : LongInt) : Boolean;
Var Fi : String; Ln, Cl : LongInt;
Begin
  OutGo := False;
  If Not OutLocOf(I, Fi, Ln, Cl) Then Exit;
  MarkError(Fi, Ln, Cl, True);
  OutGo := True;
End;

{ Ctrl+F8 / Ctrl+F7 : position suivante (precedente) citee dans la
  Sortie (lignes File "...", line N des tracebacks) }
Procedure OutNextLoc(Dir : LongInt);
Var I, K, Ln, Cl, W : LongInt; Fi : String;
Begin
  If OutN = 0 Then
  Begin
    StatusMsg := 'La sortie est vide.';
    RedrawStatus;
    Exit;
  End;
  If OutSelA >= 0 Then I := OutSelA Else If Dir > 0 Then I := RunRow0 Else I := OutN;
  For K := 1 To OutN Do
  Begin
    I := I + Dir;
    If (I < 0) Or (I >= OutN) Then Break;
    If OutLocOf(I, Fi, Ln, Cl) Then
      Begin
        OutSelA := I; OutSelB := I;
        W := OutWin;
        If WinOpen(W) Then
        Begin
          If (I < Wins[W].TopL) Or (I >= Wins[W].TopL + Rows(W)) Then
            Wins[W].TopL := MaxI(0, I - Rows(W) Div 2);
          OutFollow := False;
        End;
        If OutGo(I) Then ;
        StatusMsg := Copy(TrimR(OutText(I)), 1, 120);
        Redraw;
        Exit;
      End;
  End;
  StatusMsg := Acc('Aucune autre position de fichier dans la sortie.');
  RedrawStatus;
End;

{ Outils, Fenetre de commandes : CMD.EXE dans le dossier du fichier }
Var ShieldOk : Boolean;

Procedure CmdWindow;
Var Rc, S, Hc, K : LongInt; Res : Array[0..1] Of LongInt; C, D : String;
Begin
  C := CmdPath;
  If Not FileExists(C) Then
  Begin
    ShowMsg(Acc('CMD.EXE introuvable.'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  D := RunDirOf;
  { arguments : programme, 0, (rien), 0, 0 }
  For K := 1 To Length(C) Do ArgBuf[K - 1] := Ord(C[K]);
  ArgBuf[Length(C)] := 0;
  ArgBuf[Length(C) + 1] := 0;
  ArgBuf[Length(C) + 2] := 0;
  S := KSes(4, Z('CMD.EXE'), 0);
  If S < 0 Then
  Begin
    ShowMsg(Acc('Trop de sessions : fermez une fen^xtre de commandes.'), PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  Res[0] := 0; Res[1] := 0;
  GoDir(D);
  Dummy := KSes(12, S, 0);
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(C));
  GoDir(WorkDir);
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, S, 0);
    ShowMsg(Acc('Impossible de lancer ') + C + ' (erreur ' + IStr(Rc) + ').', PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If Not ShieldOk Then
  Begin
    Dummy := WinInitShield(Hab, Hmq);
    ShieldOk := True;
  End;
  Hc := 0;
  If WinCreateConsole(HWND_DESKTOP, Z(Acc('Fen^xtre de commandes - ') + D), 1 Or 2 Or (S Shl 8), LongInt(@Hc)) <> 0 Then
    Dummy := KSes(3, S, 0);
  StatusMsg := Acc('Fen^xtre de commandes ouverte dans ') + D + ' (python, conda y fonctionnent comme ici)';
  RedrawStatus;
End;

{ programme de PM (ZeroConda) lance a cote de l'EDI, dans la session de
  Presentation Manager }
Procedure RunPmProg(P, Params : String);
Var Res : Array[0..1] Of LongInt; Rc, K : LongInt;
Begin
  If Not FileExists(P) Then
  Begin
    ShowMsg(P + Acc(' introuvable (composant non install^e ?).'), PRODUCT, MB_OK Or MB_INFORMATION);
    Exit;
  End;
  For K := 1 To Length(P) Do ArgBuf[K - 1] := Ord(P[K]);
  ArgBuf[Length(P)] := 0;
  For K := 1 To Length(Params) Do ArgBuf[Length(P) + K] := Ord(Params[K]);
  ArgBuf[Length(P) + Length(Params) + 1] := 0;
  ArgBuf[Length(P) + Length(Params) + 2] := 0;
  Res[0] := 0; Res[1] := 0;
  GoDir(RunDirOf);
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(P));
  GoDir(WorkDir);
  If Rc <> 0 Then ShowMsg(Acc('Impossible de lancer ') + P + ' (erreur ' + IStr(Rc) + ').', PRODUCT, MB_OK Or MB_ERROR)
  Else
  Begin
    StatusMsg := P + Acc(' lanc^e.');
    RedrawStatus;
  End;
End;

{ choix courant d'une liste (-1 : aucun) }
Function ListSel(W, N : LongInt) : LongInt;
Begin
  ListSel := -1;
  If WinOpen(W) And (Wins[W].CY >= 0) And (Wins[W].CY < N) Then ListSel := Wins[W].CY;
End;

{ mot du curseur de la fenetre d'edition active ('' : aucun) }
Function CurWord : String;
Var W, A, B : LongInt; S : String;
Begin
  CurWord := '';
  W := ActEdit;
  If W < 0 Then Exit;
  S := GetLine(W, Wins[W].CY);
  A := Wins[W].CX + 1;
  If (A > Length(S)) Or Not IsIdCh(S[A]) Then Dec(A);
  If (A < 1) Or (A > Length(S)) Or Not IsIdCh(S[A]) Then Exit;
  B := A;
  While (A > 1) And IsIdCh(S[A - 1]) Do Dec(A);
  While (B < Length(S)) And IsIdCh(S[B + 1]) Do Inc(B);
  CurWord := Copy(S, A, B - A + 1);
End;

{ expression proposee pour un nouvel espion : variable choisie dans la
  fenetre Variables, selection d'une ligne, ou mot du curseur }
Function DbgWatchDefault : String;
Var W, I, J, L1, C1, L2, C2 : LongInt; S : String;
Begin
  DbgWatchDefault := '';
  W := TopWin;
  If (W >= 0) And (W = VarWin) And (Wins[W].CY < VrN) Then
  Begin
    I := VrIdx[Wins[W].CY];
    If I < 0 Then Exit;
    If DvKind[I] = 1 Then DbgWatchDefault := DvName[I]
    Else
    Begin
      J := I;
      While (J > 0) And (DvKind[J] = 2) Do Dec(J);
      S := DvName[I];
      If (DvType[J] = 'dict') Then DbgWatchDefault := DvName[J] + '[' + S + ']'
      Else If (S <> '') And (S[1] = '[') Then DbgWatchDefault := DvName[J] + S
      Else If (S <> '') And (S[1] <> '{') Then DbgWatchDefault := DvName[J] + '.' + S;
    End;
    Exit;
  End;
  W := ActEdit;
  If HasSel(W) Then
  Begin
    SelRange(W, L1, C1, L2, C2);
    If L1 = L2 Then
    Begin
      DbgWatchDefault := Trim(Copy(GetLine(W, L1), C1 + 1, C2 - C1));
      Exit;
    End;
  End;
  DbgWatchDefault := CurWord;
End;

Procedure Command(Id : LongInt);
Var W, I, K, C : LongInt; Sv : Boolean; S : String;
Begin
  W := TopWin;
  { fichiers recents, dossiers recents, fenetres, modeles }
  If (Id >= CM_REC0) And (Id < CM_REC0 + MAXREC) Then
  Begin
    S := Recent[Id - CM_REC0 + 1];
    If S <> '' Then OpenAny(S);
    MenuStates;
    Exit;
  End;
  If (Id >= CM_PREC0) And (Id < CM_PREC0 + MAXPREC) Then
  Begin
    S := PRecent[Id - CM_PREC0 + 1];
    If S <> '' Then ProjOpen(S);
    MenuStates;
    Exit;
  End;
  If (Id >= CM_WIN0) And (Id < CM_WIN0 + MAXWIN) Then
  Begin
    If WinOpen(Id - CM_WIN0) Then Activate(Id - CM_WIN0);
    UpdateWinMenu;
    MenuStates;
    Exit;
  End;
  If (Id >= CM_TPL0) And (Id < CM_TPL0 + NTPL) Then
  Begin
    NewFromTpl(Id - CM_TPL0);
    MenuStates;
    Exit;
  End;
  Case Id Of
    { Fichier }
    CM_NEW : If NewDoc >= 0 Then Redraw;
    CM_OPEN : OpenFileDlg(DM_OPEN);
    CM_OPENDIR : OpenFileDlg(DM_DIR);
    CM_DIRCLOSE : ProjClose;
    CM_GITDL : ShowGitDlg;
    CM_SAMPLES :
      Begin
        If IsDir('C:\PYTHON') Then
        Begin
          DlgDir := 'C:\PYTHON\';
          FirstOpen := False;
        End
        Else ShowMsg(Acc('Le dossier des exemples C:\PYTHON n''existe pas (composant non install^e ?).'), PRODUCT,
                     MB_OK Or MB_INFORMATION);
        OpenFileDlg(DM_OPEN);
      End;
    CM_SAVE : If SaveDoc(SrcWin) Then ;
    CM_SAVEAS :
      Begin
        W := SrcWin;
        If W >= 0 Then
        Begin
          Activate(W);
          If Wins[W].FileName <> '' Then S := Wins[W].FileName
          Else If ProjDir <> '' Then S := ProjDir + 'SANSNOM' + IStr(Wins[W].Untitled) + UntExt(W)
          Else S := WorkDir + 'SANSNOM' + IStr(Wins[W].Untitled) + UntExt(W);
          OpenInput(DM_SAVEAS, 'Enregistrer sous', 'Nom du fichier :', S);
        End;
      End;
    CM_SAVEALL :
      Begin
        For K := 0 To MAXWIN - 1 Do
          If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And Wins[K].Modified And Not Wins[K].ReadOnly Then
            If Not SaveDoc(K) Then Break;
      End;
    CM_CLOSE : If W >= 0 Then If CloseWin(W) Then ;
    CM_EXIT : Quit;
    { Edition }
    CM_COPY :
      If IsOut(W) Then
      Begin
        SelChan(ChanOf(W));
        OutCopy(False);
        SelChan(0);
      End
      Else EditCmd(Id);
    CM_UNDO, CM_REDO, CM_CUT, CM_PASTE, CM_CLEAR, CM_SELALL, CM_COMMENT, CM_UNCOMMENT, CM_INDENT, CM_UNINDENT, CM_MATCH :
      EditCmd(Id);
    CM_EOLLF, CM_EOLCRLF :
      Begin
        W := SrcWin;
        If (W >= 0) And CanEdit(W) Then
        Begin
          If Id = CM_EOLLF Then I := EL_LF Else I := EL_CRLF;
          If Wins[W].Eol <> I Then
          Begin
            Wins[W].Eol := I;
            Wins[W].Modified := True;
            Inc(EditSeq);
          End;
          StatusMsg := Acc('Fins de ligne : ') + EolName(I) + Acc(' (appliqu^ees ^a l''enregistrement)');
          Redraw;
        End;
      End;
    CM_ENCUTF8, CM_ENCBOM, CM_ENC850 :
      Begin
        W := SrcWin;
        If (W >= 0) And CanEdit(W) Then
        Begin
          If Id = CM_ENCUTF8 Then I := EN_UTF8 Else If Id = CM_ENCBOM Then I := EN_BOM Else I := EN_850;
          If Wins[W].Enc <> I Then
          Begin
            Wins[W].Enc := I;
            Wins[W].Modified := True;
            Inc(EditSeq);
          End;
          StatusMsg := Acc('Encodage : ') + EncName(I) + Acc(' (appliqu^e ^a l''enregistrement)');
          Redraw;
        End;
      End;
    { Rechercher }
    CM_FIND : ShowFind(False);
    CM_REPLACE : ShowFind(True);
    CM_FINDNEXT :
      If FindText = '' Then ShowFind(False)
      Else If SrcWin >= 0 Then
      Begin
        Activate(SrcWin);
        If FindAgain(SrcWin) Then ;
      End;
    CM_GOTO :
      Begin
        W := SrcWin;
        If W >= 0 Then
        Begin
          Activate(W);
          OpenInput(DM_GOTO, Acc('Aller ^a la ligne'), 'Ligne (ou ligne:colonne), 1 ' + Acc('^a ') +
                    IStr(Wins[W].NLines) + ' :', IStr(Wins[W].CY + 1));
        End;
      End;
    { Affichage }
    CM_VTREE :
      Begin
        If ToolWin(TreeWin, WK_TREE) >= 0 Then ;
        If ProjDir = '' Then StatusMsg := Acc('Aucun dossier : Fichier, Ouvrir un dossier.');
        Redraw;
      End;
    CM_VOUT : ShowOut;
    CM_VCON, CM_CONSOLE :
      Begin
        ShowCon;
        If Not ConBusy Then If ConStart('', RunDirOf) Then ;
        StatusMsg := Acc('Console Python : tapez du Python dans la zone Entr^ee (exit() pour quitter)');
      End;
    CM_VTOOL, CM_VSTATUS, CM_VLINES :
      Begin
        If Id = CM_VTOOL Then ShowTool := Not ShowTool
        Else If Id = CM_VSTATUS Then ShowStatus := Not ShowStatus
        Else ShowLines := Not ShowLines;
        For K := 0 To MAXWIN - 1 Do
          If Wins[K].Used Then ShowCursor(K);
        IniSave;
        Redraw;
      End;
    CM_TREEREF :
      If ProjDir <> '' Then
      Begin
        TreeBuild;
        StatusMsg := Acc('Explorateur actualis^e');
        Redraw;
      End;
    { Executer }
    { F5 avec des points d'arret : sous le debogueur (demande 227) }
    CM_RUNFILE : If DbgHasBp Then DbgGo('CONT', Id) Else RunFileCmd(Id);
    CM_CHECK, CM_RUNCON : RunFileCmd(Id);
    CM_RUNARGS :
      Begin
        W := SrcWin;
        If (W < 0) Or (Wins[W].Caption <> '') Then RunFileCmd(CM_RUNFILE)
        Else OpenInput(DM_ARGS, Acc('Ex^ecuter avec des arguments'), Acc('Arguments (sys.argv[1:]) :'), RunArgs);
      End;
    CM_RUNMOD : OpenInput(DM_MODULE, Acc('Ex^ecuter un module'), 'Module et arguments (python -m ...) :', ModLast);
    CM_RUNCMD : OpenInput(DM_PYCMD, 'Commande python', 'Arguments de python (python ...) :', PyCmdLast);
    CM_SENDSEL : SendSelToCon;
    CM_CONRESTART : If ConStart('', RunDirOf) Then ;
    CM_STOP :
      If (W >= 0) And (Wins[W].Kind = WK_CON) And ConBusy Then ConStop
      Else If RunBusy Then RunStop
      Else ConStop;
    { Deboguer (demande 227) }
    CM_DBGSTART, CM_DBGCONT : DbgGo('CONT', Id);
    CM_DBGSTOP : If RunBusy Then RunStop;
    CM_DBGINTO : DbgGo('STEP', Id);
    CM_DBGOVER : DbgGo('NEXT', Id);
    CM_DBGOUT : If DbgStopped Then DbgGo('OUT', Id);
    CM_DBGCURSOR :
      Begin
        I := SrcWin;
        If (I >= 0) And (Wins[I].FileName <> '') Then
          DbgGo('CURSOR' + Chr(9) + Wins[I].FileName + Chr(9) + IStr(Wins[I].CY + 1), Id)
        Else DbgGo('STEP', Id);
      End;
    CM_DBGBP : DbgToggleBp;
    CM_DBGBPCOND :
      Begin
        DbgBpW := -1; DbgEditIdx := -1; S := '';
        If (W >= 0) And (W = BpWin) Then
        Begin
          DbgEditIdx := ListSel(BpWin, BpN);
          If DbgEditIdx < 0 Then Exit;
          S := BpCond[DbgEditIdx];
          K := BpLine[DbgEditIdx];
        End
        Else
        Begin
          I := SrcWin;
          If (I < 0) Or (Wins[I].Caption <> '') Then Exit;
          DbgBpW := I; DbgBpL := Wins[I].CY + 1;
          K := BpFind(I, DbgBpL);
          If K >= 0 Then S := BpCond[K];
          K := DbgBpL;
        End;
        OpenInput(DM_BPCOND, Acc('Point d''arr^xt conditionnel'),
                  Acc('Condition Python pour la ligne ') + IStr(K) + Acc(' (vide : toujours) :'), S);
      End;
    CM_DBGBPCLR :
      If BpN > 0 Then
        If AskYesNo(Acc('Enlever les ') + IStr(BpN) + Acc(' points d''arr^xt ?'), Acc('D^eboguer'),
                    MB_YESNO Or MB_QUERY) = MBID_YES Then
        Begin
          BpN := 0;
          DbgUpdate;
          MenuStates;
          Redraw;
        End;
    CM_DBGWATCH :
      If WaN >= MAXWA Then
        ShowMsg(Acc('Il y a d^ej^a ') + IStr(MAXWA) + Acc(' espions : enlevez-en un.'), 'Espions', MB_OK Or MB_INFORMATION)
      Else OpenInput(DM_WATCH, 'Ajouter un espion', Acc('Expression Python (^evalu^ee ^a chaque arr^xt) :'),
                     DbgWatchDefault);
    CM_WATEDIT :
      Begin
        DbgEditIdx := ListSel(WatWin, WaN);
        If DbgEditIdx >= 0 Then
          OpenInput(DM_WATEDIT, 'Modifier l''espion', Acc('Expression Python (vide : enlever l''espion) :'),
                    WaExpr[DbgEditIdx]);
      End;
    CM_WATDEL :
      Begin
        I := ListSel(WatWin, WaN);
        If I >= 0 Then
        Begin
          For K := I To WaN - 2 Do
          Begin
            WaExpr[K] := WaExpr[K + 1];
            WaVal[K] := WaVal[K + 1];
          End;
          Dec(WaN);
          If Wins[WatWin].CY >= WaN Then Wins[WatWin].CY := MaxI(0, WaN - 1);
          DbgUpdate;
          Redraw;
        End;
      End;
    CM_WATCLR :
      Begin
        WaN := 0;
        DbgUpdate;
        Redraw;
      End;
    CM_DBGVVARS : DbgShowOne(WK_VARS);
    CM_DBGVSTACK : DbgShowOne(WK_STACK);
    CM_DBGVWATCH : DbgShowOne(WK_WATCH);
    CM_DBGVBPS : DbgShowOne(WK_BPS);
    CM_VAREXP :
      If WinOpen(VarWin) Then
      Begin
        VarToggle(Wins[VarWin].CY);
        Redraw;
      End;
    CM_VARCOLL :
      Begin
        DOpenN := 0;
        VarRows;
        Redraw;
      End;
    CM_STKGO : DbgFrameGo(ListSel(StkWin, DfN));
    CM_BPGO :
      Begin
        I := ListSel(BpWin, BpN);
        If I >= 0 Then
        Begin
          If BpKeyA[I][1] = '#' Then
          Begin
            C := -1;
            For K := 0 To MAXWIN - 1 Do
              If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].FileName = '') And
                 ('#' + IStr(Wins[K].Untitled) = BpKeyA[I]) Then C := K;
          End
          Else
          Begin
            C := FindDoc(BpKeyA[I]);
            If C < 0 Then C := OpenDoc(BpKeyA[I], False);
          End;
          If C >= 0 Then
          Begin
            Activate(C);
            GotoLineCol(C, BpLine[I], 1);
            UpdateWinMenu;
          End;
        End;
      End;
    CM_BPDEL :
      Begin
        I := ListSel(BpWin, BpN);
        If I >= 0 Then
        Begin
          BpRemove(I);
          If Wins[BpWin].CY >= BpN Then Wins[BpWin].CY := MaxI(0, BpN - 1);
          DbgUpdate;
          MenuStates;
          Redraw;
        End;
      End;
    { Outils }
    CM_ZCONDA : RunPmProg('C:\ZCONDA.EXE', '');
    CM_CONDA : OpenInput(DM_CONDA, 'Commande conda', 'Arguments de conda (conda ...) :', CondaLast);
    CM_CMDWIN : CmdWindow;
    CM_VERSIONS :
      Begin
        If RunTool('PYTHON3', '-V', WorkDir, RK_INFO) Then RunAfter := CM_PYVER2;
      End;
    CM_PYVER2 :
      Begin
        Sv := ClearOnRun;
        ClearOnRun := False;
        If RunTool('PYTHON3', '-c "import sys; print(sys.version); print(sys.executable); print(sys.path)"',
                   WorkDir, RK_INFO) Then ;
        ClearOnRun := Sv;
      End;
    CM_OPTIONS : ShowOptions;
    { Fenetre }
    CM_CASCADE : Cascade;
    CM_TILE : Tile;
    CM_NEXT : NextWin;
    CM_WINLIST : WinListDlg;
    CM_CLOSEALL :
      Begin
        CloseCmd := CM_CLOSEALL;
        If CloseAll Then ;
        CloseCmd := CM_CLOSE;
      End;
    { Aide }
    CM_HELP : ShowTextWin(Acc('Aide de Python Developer'), HLP_IDE);
    CM_WORDHELP :
      If Not ShowWordHelp(CurWord) Then ShowTextWin(Acc('Aide de Python Developer'), HLP_IDE);
    CM_LANG : ShowTextWin(Acc('Rappel du langage Python'), HLP_LANG);
    CM_BUILTINS : ShowTextWin(Acc('Fonctions int^egr^ees et modules'), HLP_MODS);
    CM_KEYS : ShowTextWin(Acc('Raccourcis clavier'), HLP_KEYS);
    CM_ABOUT : ShowAbout;
    CM_PYHELP : If RunTool('PYTHON3', '--help', WorkDir, RK_INFO) Then ;
    { Sortie et Console (fenetre active) }
    CM_OUTCLR, CM_OUTCOPY, CM_OUTCOPYALL, CM_OUTGO :
      Begin
        C := ChanOf(W);
        SelChan(C);
        Case Id Of
          CM_OUTCLR : OutClearAll;
          CM_OUTCOPY : OutCopy(False);
          CM_OUTCOPYALL : OutCopy(True);
        Else
          If Not OutGo(OutSelA) Then
          Begin
            StatusMsg := Acc('Aucune position de fichier (File "...", line N) sur cette ligne.');
            RedrawStatus;
          End;
        End;
        SelChan(0);
        Redraw;
      End;
    { Explorateur }
    CM_TREEOPEN : TreeOpenItem(ListSel(TreeWin, TrN));
    CM_TREERUN :
      Begin
        I := ListSel(TreeWin, TrN);
        If (I >= 0) And Not TrDir[I] Then
          If OpenDoc(TrPath[I], False) >= 0 Then RunFileCmd(CM_RUNFILE);
      End;
  End;
  MenuStates;
  RedrawToolbar;
End;
{ ==================================================================== }
{ Souris                                                                }
{ ==================================================================== }

Function HitWin(X, Y : LongInt) : LongInt;
Var K, W, Wx, Wy, Wd, Ht : LongInt;
Begin
  HitWin := -1;
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    Geo(W, Wx, Wy, Wd, Ht);
    If (X >= Wx) And (X < Wx + Wd) And (Y >= Wy) And (Y < Wy + Ht) Then
    Begin
      HitWin := W;
      Exit;
    End;
  End;
End;

{ position du texte (colonne, ligne) sous le point (X, Y) }
Procedure TextPos(W, X, Y : LongInt; Var C, L : LongInt);
Var X1, Y1, X2, Y2, X0 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  X0 := TextX0(W);
  If X < X0 Then C := Wins[W].LeftC
  Else C := Wins[W].LeftC + (X - X0 + CHW Div 2) Div CHW;
  If Y < Y1 Then L := Wins[W].TopL - 1
  Else L := Wins[W].TopL + (Y - Y1) Div CHH;
  If C < 0 Then C := 0;
  If C > MAXLEN Then C := MAXLEN;
  If L >= ContentLines(W) Then L := ContentLines(W) - 1;
  If L < 0 Then L := 0;
End;

Procedure ThumbDrag(W, Pos : LongInt; Vert : Boolean);
Var X1, Y1, X2, Y2, L, TP, TS, Total, Vis, NewP : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  If Vert Then
  Begin
    L := Y2 - Y1 - 2 * SBW; Total := ContentLines(W); Vis := Rows(W);
    ThumbOf(L, Total, Vis, Wins[W].TopL, TP, TS);
    NewP := Pos - Y1 - SBW - DragDY;
  End
  Else
  Begin
    L := X2 - X1 - 2 * SBW; Total := WideCols(W); Vis := Cols(W);
    ThumbOf(L, Total, Vis, Wins[W].LeftC, TP, TS);
    NewP := Pos - X1 - SBW - DragDX;
  End;
  If L - TS <= 0 Then Exit;
  NewP := (NewP * (Total - Vis) + (L - TS) Div 2) Div (L - TS);
  If NewP > Total - Vis Then NewP := Total - Vis;
  If NewP < 0 Then NewP := 0;
  If Vert Then Wins[W].TopL := NewP Else Wins[W].LeftC := NewP;
  RedrawText(W);
End;


{ la Sortie suit la fin du texte tant que sa derniere ligne est visible }
Procedure FollowUpd(W : LongInt);
Begin
  If IsOut(W) Then OutFollow := Wins[W].TopL + Rows(W) >= OutN;
End;

{ liste : choix I visible }
Procedure ListShow(W, I : LongInt);
Var N : LongInt;
Begin
  N := ContentLines(W);
  If I >= N Then I := N - 1;
  If I < 0 Then I := 0;
  Wins[W].CY := I;
  If I < Wins[W].TopL Then Wins[W].TopL := I;
  If I >= Wins[W].TopL + Rows(W) Then Wins[W].TopL := I - Rows(W) + 1;
  If Wins[W].TopL < 0 Then Wins[W].TopL := 0;
End;

{ Entree ou double-clic dans une liste }
Procedure ListActivate(W : LongInt);
Var I : LongInt;
Begin
  I := Wins[W].CY;
  Case Wins[W].Kind Of
    WK_TREE : TreeOpenItem(I);
    WK_VARS : VarToggle(I);
    WK_STACK : DbgFrameGo(I);
    WK_WATCH : Command(CM_WATEDIT);
    WK_BPS : Command(CM_BPGO);
  End;
End;

Procedure ButtonDown0(X, Y, Kc : LongInt; Dbl : Boolean);
Var W, Wx, Wy, Wd, Ht, B, X1, Y1, X2, Y2, L, TP, TS, C, Ln0, K, BX1, BY1, BX2, BY2, Cmd, P, E, Lq, Cq : LongInt;
  Lbl, Fi : String;
Begin
  { barre d'outils }
  If ShowTool And (Y < WorkTop) Then
  Begin
    L := TbHit(X, Y);
    If L >= 0 Then Command(TbCmd[L]);
    Exit;
  End;
  If Y >= WorkH Then Exit;
  W := HitWin(X, Y);
  If W < 0 Then Exit;
  If W <> TopWin Then
  Begin
    Activate(W);
    UpdateWinMenu;
    MenuStates;
  End;
  Geo(W, Wx, Wy, Wd, Ht);
  TextArea(W, X1, Y1, X2, Y2);
  B := TTLH - 4;
  { barre de titre : fermer (gauche), agrandir (droite), deplacer }
  If (Y >= Wy + BRD) And (Y < Wy + BRD + TTLH) Then
  Begin
    If (X >= Wx + BRD + 2) And (X < Wx + BRD + 2 + B) Then
    Begin
      If CloseWin(W) Then ;
      Exit;
    End;
    If ((X >= Wx + Wd - BRD - 2 - B) And (X < Wx + Wd - BRD - 2)) Or Dbl Then
    Begin
      ToggleMax(W);
      Exit;
    End;
    If Not Wins[W].Max Then
    Begin
      Drag := DG_MOVE; DragWin := W; DragDX := X - Wx; DragDY := Y - Wy;
      Dummy := WinSetCapture(HWND_DESKTOP, Client);
    End;
    Exit;
  End;
  { rangee de boutons des fenetres d'outils }
  If HasStrip(W) And (Y >= Wy + BRD + TTLH) And (Y < Wy + BRD + TTLH + STRIPH) Then
  Begin
    For K := 0 To StripCount(W) - 1 Do
    Begin
      StripRect(W, K, BX1, BY1, BX2, BY2);
      If BX2 > Wx + Wd - BRD - 2 Then Break;
      If (X >= BX1) And (X < BX2) And (Y >= BY1) And (Y < BY2) Then
      Begin
        StripBtn(W, K, Lbl, Cmd);
        If StripEnabled(W, Cmd) Then Command(Cmd);
        Exit;
      End;
    End;
    Exit;
  End;
  { coin bas droit ou bords : taille }
  If Not Wins[W].Max And (((X >= X2) And (Y >= Y2) And (Y < Y2 + SBW)) Or
     ((X >= Wx + Wd - BRD) And (Y >= Wy + Ht - BRD - SBW)) Or ((Y >= Wy + Ht - BRD) And (X >= Wx + Wd - BRD - SBW))) Then
  Begin
    Drag := DG_SIZE; DragWin := W; DragDX := Wx + Wd - X; DragDY := Wy + Ht - Y;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
    Exit;
  End;
  { ligne d'entree de la Sortie }
  If IsOut(W) And (Y >= Y2 + SBW) Then
  Begin
    RedrawWin(W);
    Exit;
  End;
  { barre de defilement verticale }
  If (X >= X2) And (X < X2 + SBW) And (Y >= Y1) And (Y < Y2) Then
  Begin
    If Y < Y1 + SBW Then ScrollBy(W, -1, 0)
    Else If Y >= Y2 - SBW Then ScrollBy(W, 1, 0)
    Else
    Begin
      L := Y2 - Y1 - 2 * SBW;
      ThumbOf(L, ContentLines(W), Rows(W), Wins[W].TopL, TP, TS);
      If Y < Y1 + SBW + TP Then ScrollBy(W, -Rows(W), 0)
      Else If Y >= Y1 + SBW + TP + TS Then ScrollBy(W, Rows(W), 0)
      Else
      Begin
        Drag := DG_VTHUMB; DragWin := W; DragDY := Y - (Y1 + SBW + TP);
        Dummy := WinSetCapture(HWND_DESKTOP, Client);
      End;
    End;
    FollowUpd(W);
    Redraw;
    Exit;
  End;
  { barre horizontale }
  If (Y >= Y2) And (Y < Y2 + SBW) And (X >= X1) And (X < X2) Then
  Begin
    If X < X1 + SBW Then ScrollBy(W, 0, -1)
    Else If X >= X2 - SBW Then ScrollBy(W, 0, 1)
    Else
    Begin
      L := X2 - X1 - 2 * SBW;
      ThumbOf(L, WideCols(W), Cols(W), Wins[W].LeftC, TP, TS);
      If X < X1 + SBW + TP Then ScrollBy(W, 0, -Cols(W))
      Else If X >= X1 + SBW + TP + TS Then ScrollBy(W, 0, Cols(W))
      Else
      Begin
        Drag := DG_HTHUMB; DragWin := W; DragDX := X - (X1 + SBW + TP);
        Dummy := WinSetCapture(HWND_DESKTOP, Client);
      End;
    End;
    Redraw;
    Exit;
  End;
  { texte }
  If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) Then
  Begin
    TextPos(W, X, Y, C, Ln0);
    { listes : choix, double-clic : ouvrir / executer }
    If IsList(W) Then
    Begin
      If (Y - Y1) Div CHH + Wins[W].TopL < ContentLines(W) Then
      Begin
        Wins[W].CY := Ln0;
        { clic sur le triangle (ou l'icone) d'un dossier : ouvrir / fermer }
        If (Wins[W].Kind = WK_TREE) And (Ln0 < TrN) And TrDir[Ln0] And (Ln0 > 0) And
           (X < X1 + 4 + (TrLevel[Ln0] * 2 + 5 - Wins[W].LeftC) * CHW) And
           (X >= X1 + 4 + (TrLevel[Ln0] * 2 - Wins[W].LeftC) * CHW) Then
        Begin
          TreeOpenItem(Ln0);
          Exit;
        End;
        { Variables : clic sur + ou - }
        If (Wins[W].Kind = WK_VARS) And Not Dbl And (Wins[W].LeftC = 0) And (X < X1 + 4 + 2 * CHW) Then
        Begin
          VarToggle(Ln0);
          Redraw;
          Exit;
        End;
        If Dbl Then ListActivate(W);
      End;
      Redraw;
      Exit;
    End;
    { Sortie : lignes choisies ; clic sur une position de fichier : la
      source a cette ligne }
    If IsOut(W) Then
    Begin
      If (Y - Y1) Div CHH + Wins[W].TopL >= OutN Then
      Begin
        OutSelA := -1; OutSelB := -1;
        Redraw;
        Exit;
      End;
      If ((Kc And KC_SHIFT) <> 0) And (OutSelA >= 0) Then OutSelB := Ln0
      Else
      Begin
        OutSelA := Ln0; OutSelB := Ln0;
      End;
      Cq := (X - (X1 + 4)) Div CHW + Wins[W].LeftC + 1;
      P := FindLoc(OutText(Ln0), 1, E, Fi, Lq, K);
      If Dbl Or ((P > 0) And (Cq >= P) And (Cq <= E)) Then
      Begin
        If OutGo(Ln0) Then Exit;
      End;
      Drag := DG_SEL; DragWin := W;
      Dummy := WinSetCapture(HWND_DESKTOP, Client);
      Redraw;
      Exit;
    End;
    { marge (points d'arret, numeros de ligne) : point d'arret pose ou
      enleve (demande 227) }
    If (GutW(W) > 0) And (X < X1 + GutW(W)) Then
    Begin
      If (Y - Y1) Div CHH + Wins[W].TopL < Wins[W].NLines Then DbgToggleBpAt(W, Ln0 + 1);
      Exit;
    End;
    If Dbl Then
    Begin
      Wins[W].CX := C; Wins[W].CY := Ln0;
      SelectWord(W);
      Redraw;
      Exit;
    End;
    CurTo(W, C, Ln0, (Kc And KC_SHIFT) <> 0);
    If Not Wins[W].SelOn Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAX := C; Wins[W].SAY := Ln0;
    End;
    Drag := DG_SEL; DragWin := W;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
    Redraw;
  End;
End;

Procedure MouseMove0(X, Y : LongInt);
Var W, NX, NY, C, L, X1, Y1, X2, Y2, P, K, E, Lq, Cl, Cq : LongInt; Fi : String;
Begin
  W := DragWin;
  If (Drag = DG_NONE) Or (W < 0) Or Not Wins[W].Used Then
  Begin
    { aide des boutons de la barre d'outils dans la barre d'etat }
    If ShowTool And (Y < WorkTop) Then K := TbHit(X, Y) Else K := -1;
    If K <> TbHot Then
    Begin
      If TbHot < 0 Then TbSaved := StatusMsg
      Else If StatusMsg <> TbHint(TbHot) Then TbSaved := StatusMsg;
      TbHot := K;
      If K >= 0 Then StatusMsg := TbHint(K) Else StatusMsg := TbSaved;
      RedrawStatus;
    End;
    { forme du pointeur }
    W := HitWin(X, Y);
    P := SPTR_ARROW;
    If (W >= 0) And (Y >= WorkTop) And (Y < WorkH) Then
    Begin
      TextArea(W, X1, Y1, X2, Y2);
      If (X >= X1 + GutW(W)) And (X < X2) And (Y >= Y1) And (Y < Y2) And (Wins[W].Kind = WK_EDIT) Then P := SPTR_TEXT
      Else If IsOut(W) And (Y >= Y2 + SBW) And (X >= X1 + 12 * CHW) Then P := SPTR_TEXT
      Else If (X >= X2) And (Y >= Y2) And (Y < Y2 + SBW) And Not Wins[W].Max Then P := SPTR_SIZENWSE;
      { position de fichier sous le pointeur : aide dans la barre d'etat }
      If IsOut(W) And (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) And (K < 0) Then
      Begin
        L := Wins[W].TopL + (Y - Y1) Div CHH;
        If L < OutN Then
        Begin
          Cq := (X - (X1 + 4)) Div CHW + Wins[W].LeftC + 1;
          P := FindLoc(OutText(L), 1, E, Fi, Lq, Cl);
          If (P > 0) And (Cq >= P) And (Cq <= E) Then
          Begin
            If StatusMsg <> Acc('Clic : ouvrir ') + Fi + Acc(' ^a la ligne ') + IStr(Lq) Then
            Begin
              StatusMsg := Acc('Clic : ouvrir ') + Fi + Acc(' ^a la ligne ') + IStr(Lq);
              RedrawStatus;
            End;
          End;
          P := SPTR_ARROW;
        End;
      End;
    End;
    Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, P, 0));
    Exit;
  End;
  Case Drag Of
    DG_MOVE :
      Begin
        NX := X - DragDX; NY := Y - DragDY - WorkTop;
        If NY < 0 Then NY := 0;
        If NY > AreaH - TTLH Then NY := AreaH - TTLH;
        If NX > CW - 40 Then NX := CW - 40;
        If NX < 40 - Wins[W].W Then NX := 40 - Wins[W].W;
        If (NX <> Wins[W].X) Or (NY <> Wins[W].Y) Then
        Begin
          Wins[W].X := NX; Wins[W].Y := NY;
          Redraw;
        End;
      End;
    DG_SIZE :
      Begin
        NX := MaxI(160, X + DragDX - Wins[W].X);
        NY := MaxI(TTLH + STRIPH + 2 * BRD + 3 * SBW + CHH, Y + DragDY - Wins[W].Y - WorkTop);
        If (NX <> Wins[W].W) Or (NY <> Wins[W].H) Then
        Begin
          Wins[W].W := NX; Wins[W].H := NY;
          Redraw;
        End;
      End;
    DG_VTHUMB :
      Begin
        ThumbDrag(W, Y, True);
        FollowUpd(W);
      End;
    DG_HTHUMB : ThumbDrag(W, X, False);
    DG_SEL :
      Begin
        TextArea(W, X1, Y1, X2, Y2);
        If Y >= Y2 Then ScrollBy(W, 1, 0);
        If (Y < Y1) And (Wins[W].TopL > 0) Then ScrollBy(W, -1, 0);
        TextPos(W, X, MinI(Y, Y2 - 1), C, L);
        If IsOut(W) Then
        Begin
          If (L <> OutSelB) And (L < OutN) Then
          Begin
            OutSelB := L;
            FollowUpd(W);
            RedrawText(W);
          End;
        End
        Else If (C <> Wins[W].CX) Or (L <> Wins[W].CY) Then
        Begin
          Wins[W].CX := C; Wins[W].CY := L;
          ShowCursor(W);
          RedrawText(W);
        End;
      End;
  End;
End;

Procedure ButtonUp;
Begin
  If Drag <> DG_NONE Then Dummy := WinSetCapture(HWND_DESKTOP, 0);
  If (Drag = DG_SEL) And (DragWin >= 0) And (Wins[DragWin].Kind = WK_EDIT) Then
    If Not HasSel(DragWin) Then Wins[DragWin].SelOn := False;
  If Drag <> DG_NONE Then MenuStates;
  Drag := DG_NONE;
  DragWin := -1;
End;

{ la souris dans une fenetre Console travaille sur le canal 1 }
Procedure ButtonDown(X, Y, Kc : LongInt; Dbl : Boolean);
Begin
  SelChan(ChanOf(HitWin(X, Y)));
  ButtonDown0(X, Y, Kc, Dbl);
  SelChan(0);
End;

Procedure MouseMove(X, Y : LongInt);
Begin
  If (Drag <> DG_NONE) And (DragWin >= 0) Then SelChan(ChanOf(DragWin)) Else SelChan(ChanOf(HitWin(X, Y)));
  MouseMove0(X, Y);
  SelChan(0);
End;

{ bouton 2 : menu contextuel (le curseur ou le choix va au point) }
Procedure Button2(X, Y, PmX, PmY : LongInt);
Var W, C, L, X1, Y1, X2, Y2 : LongInt;
Begin
  If Y < WorkTop Then Exit;
  W := HitWin(X, Y);
  If W < 0 Then Exit;
  If W <> TopWin Then
  Begin
    Activate(W);
    UpdateWinMenu;
  End;
  TextArea(W, X1, Y1, X2, Y2);
  If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) Then
  Begin
    TextPos(W, X, Y, C, L);
    If IsList(W) Then
    Begin
      If (Y - Y1) Div CHH + Wins[W].TopL < ContentLines(W) Then Wins[W].CY := L;
    End
    Else If IsOut(W) Then
    Begin
      SelChan(ChanOf(W));
      If (Y - Y1) Div CHH + Wins[W].TopL < OutN Then
        If (OutSelA < 0) Or (L < MinI(OutSelA, OutSelB)) Or (L > MaxI(OutSelA, OutSelB)) Then
        Begin
          OutSelA := L; OutSelB := L;
        End;
      SelChan(0);
    End
    Else If Not InSel(W, L, C) Then CurTo(W, C, L, False);
    Redraw;
  End;
  ShowContext(PmX, PmY);
End;
{ ==================================================================== }
{ Clavier                                                               }
{ ==================================================================== }

Function KeyEdit(W, Fl, Vk, KCh : LongInt) : Boolean;
Var Sh, Ct : Boolean; L, L1, C1, L2, C2 : LongInt; S : String;
Begin
  KeyEdit := True;
  Sh := (Fl And KC_SHIFT) <> 0;
  Ct := (Fl And KC_CTRL) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_LEFT :
        Begin
          If Ct Then WordLeft(W, Sh)
          Else If Wins[W].CX > 0 Then CurTo(W, Wins[W].CX - 1, Wins[W].CY, Sh)
          Else If Wins[W].CY > 0 Then CurTo(W, LineLen(W, Wins[W].CY - 1), Wins[W].CY - 1, Sh)
          Else CurTo(W, 0, 0, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_RIGHT :
        Begin
          If Ct Then WordRight(W, Sh) Else CurTo(W, Wins[W].CX + 1, Wins[W].CY, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_UP :
        Begin
          If Ct Then
          Begin
            ScrollBy(W, -1, 0);
            If Wins[W].CY >= Wins[W].TopL + Rows(W) Then Wins[W].CY := Wins[W].TopL + Rows(W) - 1;
          End
          Else CurTo(W, Wins[W].CX, Wins[W].CY - 1, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_DOWN :
        Begin
          If Ct Then
          Begin
            ScrollBy(W, 1, 0);
            If Wins[W].CY < Wins[W].TopL Then Wins[W].CY := Wins[W].TopL;
          End
          Else CurTo(W, Wins[W].CX, Wins[W].CY + 1, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_HOME :
        Begin
          If Ct Then CurTo(W, 0, 0, Sh)
          Else
          Begin
            { premier caractere non blanc, puis colonne 1 }
            L := 0;
            S := GetLine(W, Wins[W].CY);
            While (L < Length(S)) And (S[L + 1] = ' ') Do Inc(L);
            If Wins[W].CX = L Then L := 0;
            CurTo(W, L, Wins[W].CY, Sh);
          End;
          RedrawText(W);
          Exit;
        End;
      VK_END :
        Begin
          If Ct Then CurTo(W, LineLen(W, Wins[W].NLines - 1), Wins[W].NLines - 1, Sh)
          Else CurTo(W, LineLen(W, Wins[W].CY), Wins[W].CY, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_PAGEUP :
        Begin
          If Ct Then CurTo(W, 0, 0, Sh)
          Else
          Begin
            ScrollBy(W, -Rows(W) + 1, 0);
            CurTo(W, Wins[W].CX, Wins[W].CY - Rows(W) + 1, Sh);
          End;
          RedrawText(W);
          Exit;
        End;
      VK_PAGEDOWN :
        Begin
          If Ct Then CurTo(W, LineLen(W, Wins[W].NLines - 1), Wins[W].NLines - 1, Sh)
          Else
          Begin
            ScrollBy(W, Rows(W) - 1, 0);
            CurTo(W, Wins[W].CX, Wins[W].CY + Rows(W) - 1, Sh);
          End;
          RedrawText(W);
          Exit;
        End;
      VK_INSERT :
        Begin
          If Sh Then EditCmd(CM_PASTE)
          Else If Ct Then EditCmd(CM_COPY)
          Else
          Begin
            InsMode := Not InsMode;
            RedrawStatus;
          End;
          Exit;
        End;
      VK_DELETE :
        Begin
          If Sh Then EditCmd(CM_CUT)
          Else If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            DeleteChar(W);
            RedrawText(W);
          End;
          Exit;
        End;
      VK_BACKSPACE :
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            BackSpace(W);
            RedrawText(W);
          End;
          Exit;
        End;
      VK_ENTER, VK_NEWLINE :
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            NewLine(W);
            RedrawText(W);
          End;
          Exit;
        End;
      VK_TAB :
        If Not Ct And Not ((Fl And KC_ALT) <> 0) Then
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            SelRange(W, L1, C1, L2, C2);
            If HasSel(W) And (L2 > L1) Then IndentBlock(W, 1) Else TabKey(W);
            Redraw;
          End;
          Exit;
        End;
      VK_BACKTAB :
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            IndentBlock(W, -1);
            Redraw;
          End;
          Exit;
        End;
    End;
  { Ctrl+D : supprimer la ligne }
  If Ct And ((Fl And KC_ALT) = 0) And ((Fl And KC_VIRTUALKEY) = 0) And ((KCh = 4) Or ((KCh And $DF) = Ord('D'))) Then
  Begin
    If CanEdit(W) Then
    Begin
      UndoBegin(W, False);
      DeleteLine(W);
      RedrawText(W);
    End;
    Exit;
  End;
  { caracteres }
  If ((Fl And KC_CHAR) <> 0) And (KCh >= 32) And (KCh < 256) And ((Fl And (KC_CTRL Or KC_ALT)) = 0) Then
  Begin
    If CanEdit(W) Then
    Begin
      UndoBegin(W, True);
      TypeChar(W, Chr(KCh));
      Wins[W].UTypeLine := Wins[W].CY;
      RedrawText(W);
    End;
    Exit;
  End;
  KeyEdit := False;
End;

{ liste de l'explorateur }
Function KeyList(W, Fl, Vk, KCh : LongInt) : Boolean;
Var I, N, K, J : LongInt; Ch : Char; S : String;
Begin
  KeyList := True;
  N := ContentLines(W);
  I := Wins[W].CY;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_UP : ListShow(W, I - 1);
      VK_DOWN : ListShow(W, I + 1);
      VK_HOME : ListShow(W, 0);
      VK_END : ListShow(W, N - 1);
      VK_PAGEUP : ListShow(W, I - Rows(W) + 1);
      VK_PAGEDOWN : ListShow(W, I + Rows(W) - 1);
      VK_ENTER, VK_NEWLINE :
        Begin
          ListActivate(W);
          Redraw;
          Exit;
        End;
      VK_DELETE :
        Begin
          If Wins[W].Kind = WK_WATCH Then Command(CM_WATDEL)
          Else If Wins[W].Kind = WK_BPS Then Command(CM_BPDEL)
          Else KeyList := False;
          Exit;
        End;
      VK_INSERT :
        Begin
          If Wins[W].Kind = WK_WATCH Then Command(CM_DBGWATCH) Else KeyList := False;
          Exit;
        End;
      VK_LEFT :
        If (Wins[W].Kind = WK_VARS) And (I < VrN) And (VrIdx[I] >= 0) And (DvKind[VrIdx[I]] = 1) And VarIsOpen(VrIdx[I]) Then
          VarToggle(I)
        Else If Wins[W].Kind = WK_TREE Then
        Begin
          If (I > 0) And (I < TrN) And TrDir[I] And TrOpen[I] Then
          Begin
            TreeOpenItem(I);
            Exit;
          End;
          { au dossier parent }
          J := I - 1;
          While (J > 0) And (I < TrN) And (TrLevel[J] >= TrLevel[I]) Do Dec(J);
          If J >= 0 Then ListShow(W, J);
        End
        Else ScrollBy(W, 0, -1);
      VK_RIGHT :
        If (Wins[W].Kind = WK_VARS) And (I < VrN) And (VrIdx[I] >= 0) And (DvKind[VrIdx[I]] = 1) And
           (DvKids[VrIdx[I]] > 0) And Not VarIsOpen(VrIdx[I]) Then
          VarToggle(I)
        Else If Wins[W].Kind = WK_TREE Then
        Begin
          If (I > 0) And (I < TrN) And TrDir[I] And Not TrOpen[I] Then
          Begin
            TreeOpenItem(I);
            Exit;
          End;
        End
        Else ScrollBy(W, 0, 1);
    Else
      If (Fl And KC_CHAR) = 0 Then
      Begin
        KeyList := False;
        Exit;
      End;
    End;
    If (Fl And KC_CHAR) = 0 Then
    Begin
      Redraw;
      Exit;
    End;
  End;
  { lettre : element suivant qui commence par elle }
  If ((Fl And KC_CHAR) <> 0) And (KCh > 32) And (KCh < 128) And ((Fl And (KC_CTRL Or KC_ALT)) = 0) And (N > 0) And
     (Wins[W].Kind = WK_TREE) Then
  Begin
    Ch := UpCase(Chr(KCh));
    For K := 1 To N Do
    Begin
      J := (I + K) Mod N;
      S := TrName[J];
      If (S <> '') And (UpCase(S[1]) = Ch) Then
      Begin
        ListShow(W, J);
        Break;
      End;
    End;
    Redraw;
    Exit;
  End;
  KeyList := False;
End;

{ Sortie et Console (canal courant) : la zone Entree recoit la frappe ;
  Ctrl+C copie la selection ou arrete le programme (comme a l'invite de
  commandes) }
Function KeyOut(W, Fl, Vk, KCh : LongInt) : Boolean;
Var Ct, Al : Boolean; C, P, K : LongInt; S : String;
Begin
  KeyOut := True;
  Ct := (Fl And KC_CTRL) <> 0;
  Al := (Fl And KC_ALT) <> 0;
  If Al Then
  Begin
    KeyOut := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_ENTER, VK_NEWLINE :
        Begin
          InputEnter;
          RedrawWin(W);
          MenuStates;
          Exit;
        End;
      VK_BACKSPACE :
        Begin
          If InTxt <> '' Then Delete(InTxt, Length(InTxt), 1);
          RedrawWin(W);
          Exit;
        End;
      VK_ESC :
        Begin
          If InTxt <> '' Then InTxt := ''
          Else
          Begin
            OutSelA := -1; OutSelB := -1;
          End;
          RedrawWin(W);
          Exit;
        End;
      VK_UP, VK_DOWN :
        Begin
          If Ct Then
          Begin
            If Vk = VK_UP Then ScrollBy(W, -1, 0) Else ScrollBy(W, 1, 0);
            FollowUpd(W);
          End
          Else If InHN[CurCh] > 0 Then
          Begin
            K := CurCh;
            If Vk = VK_UP Then
            Begin
              If InHPos[K] > 0 Then Dec(InHPos[K]);
              InTxt := InHist[K, InHPos[K]];
            End
            Else If InHPos[K] < InHN[K] - 1 Then
            Begin
              Inc(InHPos[K]);
              InTxt := InHist[K, InHPos[K]];
            End
            Else
            Begin
              InHPos[K] := InHN[K];
              InTxt := '';
            End;
          End;
          RedrawWin(W);
          Exit;
        End;
      VK_PAGEUP, VK_PAGEDOWN :
        Begin
          If Vk = VK_PAGEUP Then ScrollBy(W, -Rows(W) + 1, 0) Else ScrollBy(W, Rows(W) - 1, 0);
          FollowUpd(W);
          RedrawWin(W);
          Exit;
        End;
      VK_HOME, VK_END :
        If Ct Then
        Begin
          If Vk = VK_HOME Then Wins[W].TopL := 0 Else Wins[W].TopL := MaxI(0, OutN - Rows(W));
          FollowUpd(W);
          RedrawWin(W);
          Exit;
        End;
    End;
  If Ct And ((Fl And KC_VIRTUALKEY) = 0) Then
  Begin
    C := KCh;
    If (C >= 1) And (C <= 26) Then C := C + 64;
    C := C And $DF;
    If C = Ord('C') Then
    Begin
      If OutSelA >= 0 Then OutCopy(False)
      Else If ChBusy Then
      Begin
        OutLine('^C', OA_GRAY);
        If CurCh = 1 Then ConStop Else RunStop;
      End
      Else OutCopy(True);
      Redraw;
      Exit;
    End;
    If C = Ord('V') Then
    Begin
      { premiere ligne du presse-papiers dans la zone Entree }
      If WinOpenClipbrd(Hab) <> 0 Then
      Begin
        P := WinQueryClipbrdData(Hab, 1);
        If P <> 0 Then
        Begin
          S := '';
          K := 0;
          While (K < 250) And (RdB(P + K) <> 0) And (RdB(P + K) <> 13) And (RdB(P + K) <> 10) Do
          Begin
            If RdB(P + K) = 9 Then S := S + ' ' Else S := S + Chr(RdB(P + K));
            Inc(K);
          End;
          InTxt := Copy(InTxt + S, 1, 250);
        End;
        Dummy := WinCloseClipbrd(Hab);
      End;
      RedrawWin(W);
      Exit;
    End;
    If C = Ord('L') Then
    Begin
      OutClearAll;
      Redraw;
      Exit;
    End;
    If (C = Ord('D')) And ChBusy Then
    Begin
      { fin de l'entree (comme Ctrl+D sous bash, Ctrl+Z sous CMD) }
      InPut(Chr(4));
      Exit;
    End;
    KeyOut := False;
    Exit;
  End;
  If ((Fl And KC_CHAR) <> 0) And (KCh >= 32) And (KCh < 256) Then
  Begin
    If Length(InTxt) < 250 Then InTxt := InTxt + Chr(KCh);
    RedrawWin(W);
    Exit;
  End;
  KeyOut := False;
End;

{ touches de l'EDI ; Faux : a traiter par la fenetre ou par PM }
Function KeyGlobal(Fl, Vk, KCh : LongInt) : Boolean;
Var C, W : LongInt; Ct, Al, Sh : Boolean;
Begin
  KeyGlobal := True;
  Ct := (Fl And KC_CTRL) <> 0;
  Al := (Fl And KC_ALT) <> 0;
  Sh := (Fl And KC_SHIFT) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If (Vk = VK_F1) And Sh Then Begin Command(CM_LANG); Exit; End;
    If Vk = VK_F1 Then Begin Command(CM_WORDHELP); Exit; End;
    If (Vk = VK_F1 + 1) And Not Al Then Begin Command(CM_SAVE); Exit; End;
    If (Vk = VK_F1 + 2) And Sh Then Begin Command(CM_CASCADE); Exit; End;
    If (Vk = VK_F1 + 2) And Not Al Then Begin Command(CM_FINDNEXT); Exit; End;
    If (Vk = VK_F1 + 3) And Ct Then Begin Command(CM_CLOSE); Exit; End;
    If (Vk = VK_F1 + 3) And Sh Then Begin Command(CM_TILE); Exit; End;
    If (Vk = VK_F1 + 3) And Not Al Then Begin Command(CM_DBGCURSOR); Exit; End;
    If (Vk = VK_F1 + 4) And Ct Then Begin Command(CM_RUNARGS); Exit; End;
    If (Vk = VK_F1 + 4) And Sh Then Begin Command(CM_STOP); Exit; End;
    { F5 : Continuer quand le debogueur est arrete (demande 227) }
    If (Vk = VK_F1 + 4) And Not Al Then
    Begin
      If DbgSess Then Command(CM_DBGCONT) Else Command(CM_RUNFILE);
      Exit;
    End;
    If (Vk = VK_F1 + 5) And Not Al Then Begin Command(CM_NEXT); Exit; End;
    If (Vk = VK_F1 + 6) And Ct Then Begin OutNextLoc(-1); Exit; End;
    If (Vk = VK_F1 + 7) And Ct Then Begin OutNextLoc(1); Exit; End;
    If (Vk = VK_F1 + 8) And Ct Then Begin Command(CM_CHECK); Exit; End;
    { debogueur (demande 227) : F7, F8, Maj+F7, Maj+F8, F9, Maj+F9 }
    If (Vk = VK_F1 + 6) And Sh And Not Al Then Begin Command(CM_DBGSTART); Exit; End;
    If (Vk = VK_F1 + 6) And Not Al Then Begin Command(CM_DBGINTO); Exit; End;
    If (Vk = VK_F1 + 7) And Sh And Not Al Then Begin Command(CM_DBGOUT); Exit; End;
    If (Vk = VK_F1 + 7) And Not Al Then Begin Command(CM_DBGOVER); Exit; End;
    If (Vk = VK_F1 + 8) And Sh And Not Al Then Begin Command(CM_DBGBPCOND); Exit; End;
    If (Vk = VK_F1 + 8) And Not Al Then Begin Command(CM_DBGBP); Exit; End;
    If ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) And Ct And (ActEdit >= 0) Then Begin Command(CM_SENDSEL); Exit; End;
    { Maj+F4 et Maj+F5 arrivent parfois comme F11 et F12 avec Maj (memes
      codes de touche au clavier AT) }
    If (Vk = VK_F1 + 10) And Sh Then Begin Command(CM_TILE); Exit; End;
    If (Vk = VK_F1 + 11) And Sh Then Begin Command(CM_STOP); Exit; End;
    If (Vk = VK_F1 + 10) And Not Al Then Begin Command(CM_CONSOLE); Exit; End;
    If (Vk = VK_F1 + 11) And Not Al Then Begin Command(CM_VOUT); Exit; End;
    If (Vk = VK_TAB) And Ct Then Begin Command(CM_NEXT); Exit; End;
    If Vk = VK_ESC Then
    Begin
      W := ActEdit;
      If (W >= 0) And Wins[W].SelOn Then
      Begin
        Wins[W].SelOn := False;
        Redraw;
      End;
      Exit;
    End;
  End;
  If ((Fl And KC_CHAR) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
  Begin
    { Ctrl+/ et Ctrl+Maj+/ (aussi Ctrl+? et Ctrl+K, Ctrl+U) }
    If Ct And Not Al And ((KCh = Ord('/')) Or (KCh = Ord('?')) Or (KCh = 31)) Then
    Begin
      If Sh Or (KCh = Ord('?')) Then Command(CM_UNCOMMENT) Else Command(CM_COMMENT);
      Exit;
    End;
    C := KCh;
    If (C >= 1) And (C <= 26) Then C := C + 64;
    C := C And $DF;
    If Al And Not Ct Then
    Begin
      If KCh = Ord('0') Then Begin Command(CM_WINLIST); Exit; End;
      If (C = Ord('X')) Then Begin Command(CM_EXIT); Exit; End;
    End;
    If Ct And Not Al Then
    Begin
      Case Chr(C) Of
        'N' : Begin Command(CM_NEW); Exit; End;
        'O' : Begin Command(CM_OPEN); Exit; End;
        'S' : Begin Command(CM_SAVE); Exit; End;
        'F' : Begin Command(CM_FIND); Exit; End;
        'H' : Begin Command(CM_REPLACE); Exit; End;
        'G' : Begin Command(CM_GOTO); Exit; End;
        'A' : Begin Command(CM_SELALL); Exit; End;
        'C' : Begin Command(CM_COPY); Exit; End;
        'X' : Begin Command(CM_CUT); Exit; End;
        'V' : Begin Command(CM_PASTE); Exit; End;
        'Z' : Begin Command(CM_UNDO); Exit; End;
        'Y' : Begin Command(CM_REDO); Exit; End;
        'K' : Begin Command(CM_COMMENT); Exit; End;
        'U' : Begin Command(CM_UNCOMMENT); Exit; End;
        'M', 'B' : Begin Command(CM_MATCH); Exit; End;
        'R' : Begin Command(CM_RUNARGS); Exit; End;
        'W' : Begin Command(CM_DBGWATCH); Exit; End;
      End;
    End;
  End;
  KeyGlobal := False;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Var LastSec : LongInt;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, Vk, KCh, W : LongInt; Busy, Sv, Kd : Boolean;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
        If CW > 0 Then DockTools;
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER :
      If (Mp1 And $FFFF) = 8 Then
      Begin
        Busy := RunBusy Or ConBusy;
        Sv := RunBusy;
        RunPoll;
        DbgPoll;
        If (Busy <> (RunBusy Or ConBusy)) Or (Sv <> RunBusy) Then
        Begin
          MenuStates;
          UpdateWinMenu;
          RedrawToolbar;
        End;
        { duree du programme en cours dans la barre d'etat }
        If RunBusy And (KTicks - LastSec >= 1000) Then
        Begin
          LastSec := KTicks;
          RedrawStatus;
        End;
      End
      Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_BUTTON1DOWN :
      Begin
        If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        ButtonDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), Hi16(Mp2), False);
        MainProc := 1;
      End;
    WM_REACTIVATE :
      Begin
        If (DlgFr = 0) And (OptFr = 0) And (FindFr = 0) And (AboutFr = 0) And (GpFr = 0) And (GeFr = 0) And
           (InModal = 0) Then
        Begin
          If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
          Dummy := WinInvalidateRect(Frame, 0, 0);
        End;
        MainProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        ButtonDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), Hi16(Mp2), True);
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        ButtonUp;
        MainProc := 1;
      End;
    WM_BUTTON2DOWN :
      Begin
        If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
        Button2(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        MouseMove(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2); KCh := Lo16(Mp2);
        If (Fl And KC_KEYUP) <> 0 Then
        Begin
          MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          Exit;
        End;
        W := TopWin;
        { la Sortie d'abord : sa zone Entree prend la frappe }
        If (W >= 0) And IsOut(W) Then
        Begin
          SelChan(ChanOf(W));
          Kd := KeyOut(W, Fl, Vk, KCh);
          SelChan(0);
          If Kd Then
          Begin
            MainProc := 1;
            Exit;
          End;
        End;
        If KeyGlobal(Fl, Vk, KCh) Then
        Begin
          MainProc := 1;
          Exit;
        End;
        W := TopWin;
        If (W >= 0) And IsList(W) Then
        Begin
          If KeyList(W, Fl, Vk, KCh) Then
          Begin
            MainProc := 1;
            Exit;
          End;
        End
        Else If (W >= 0) And (Wins[W].Kind = WK_EDIT) Then
          If KeyEdit(W, Fl, Vk, KCh) Then
          Begin
            If (StatusMsg <> '') And (TbHot < 0) Then
            Begin
              StatusMsg := '';
              RedrawStatus;
            End;
            MainProc := 1;
            Exit;
          End;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Quit;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ /TEST : essais internes sans fenetre (resultats sur COM1)             }
{ ==================================================================== }

Var TNb, TBad : LongInt;

Procedure TCheck(Name : String; Ok : Boolean; Detail : String);
Begin
  Inc(TNb);
  If Ok Then Log('OK    ' + Name)
  Else
  Begin
    Inc(TBad);
    Log('ECHEC ' + Name + ' : ' + Detail);
  End;
End;

{ classes des caracteres d'une ligne coloree : . texte, k mot reserve, g
  fonction integree, s chaine, e sequence \x, n nombre, c commentaire, a
  decorateur, d nom defini (def, class), h accolade d'un champ de
  f-string, x exception integree }
Function ColClass(S : String; Lg, St : LongInt; Var EndSt : LongInt) : String;
Var K : LongInt; R : String;
Begin
  LexLang := Lg;
  EndSt := LexLine(S, St, True);
  R := '';
  For K := 1 To Length(S) Do
    Case Col[K] Of
      TK_KW : R := R + 'k';
      TK_GLOB : R := R + 'g';
      TK_STR : R := R + 's';
      TK_ESC : R := R + 'e';
      TK_NUM : R := R + 'n';
      TK_CMT : R := R + 'c';
      TK_DECO : R := R + 'a';
      TK_DEF : R := R + 'd';
      TK_HOLE : R := R + 'h';
      TK_EXC : R := R + 'x';
    Else
      R := R + '.';
    End;
  ColClass := R;
End;

Procedure TCol(S : String; Lg, St : LongInt; Exp : String; ExpSt : LongInt);
Var R : String; E : LongInt;
Begin
  R := ColClass(S, Lg, St, E);
  TCheck('couleur [' + S + ']', (R = Exp) And (E = ExpSt), 'obtenu ' + R + ' etat ' + IStr(E) +
         ', attendu ' + Exp + ' etat ' + IStr(ExpSt));
End;

Procedure TLoc(S, EFi : String; ELn, ECl : LongInt);
Var Fi : String; Ln, Cl, E, P : LongInt;
Begin
  Fi := ''; Ln := 0; Cl := 0;
  P := FindLoc(S, 1, E, Fi, Ln, Cl);
  If EFi = '' Then TCheck('position [' + S + ']', P = 0, 'trouve ' + Fi)
  Else TCheck('position [' + S + ']', (P > 0) And (Fi = EFi) And (Ln = ELn) And (Cl = ECl),
              Fi + ' ' + IStr(Ln) + ':' + IStr(Cl));
End;

Procedure TFeed(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do OutFeed(Ord(S[K]));
End;

{ Entree a la fin de la ligne L du document W, puis la frappe de T :
  rend la nouvelle ligne }
Function TEnter(W, L : LongInt; T : String) : String;
Var K : LongInt;
Begin
  Wins[W].SelOn := False;
  Wins[W].CY := L; Wins[W].CX := LineLen(W, L);
  NewLine(W);
  For K := 1 To Length(T) Do TypeChar(W, T[K]);
  TEnter := GetLine(W, Wins[W].CY);
End;

Procedure SelfTest;
Var W, E : LongInt; S : String; Lost : Boolean;
Begin
  TNb := 0; TBad := 0;
  Log('PYDEV /TEST - ' + PRODUCT + ' ' + VERSION);
  { 1. coloration syntaxique de Python }
  TCol('def f(x):', LG_PY, ST_NORMAL, 'kkk.d....', ST_NORMAL);
  TCol('x = 42  # note', LG_PY, ST_NORMAL, '....nn..cccccc', ST_NORMAL);
  TCol('s = "a\n"', LG_PY, ST_NORMAL, '....ssees', ST_NORMAL);
  TCol('r = r"\d"', LG_PY, ST_NORMAL, '....sssss', ST_NORMAL);
  TCol('f"{x:>4}"', LG_PY, ST_NORMAL, 'ssh.ssshs', ST_NORMAL);
  TCol('doc = """debut', LG_PY, ST_NORMAL, '......ssssssss', ST_TDQ);
  TCol('fin""" + 1', LG_PY, ST_TDQ, 'ssssss...n', ST_NORMAL);
  TCol('t = r''''''a\', LG_PY, ST_NORMAL, '....ssssss', ST_TSQ Or ST_RAW);
  TCol('@property', LG_PY, ST_NORMAL, 'aaaaaaaaa', ST_NORMAL);
  TCol('raise ValueError("x")', LG_PY, ST_NORMAL, 'kkkkk.xxxxxxxxxx.sss.', ST_NORMAL);
  TCol('print(len(a))', LG_PY, ST_NORMAL, 'ggggg.ggg....', ST_NORMAL);
  TCol('x = 0x1F + 1.5e3j', LG_PY, ST_NORMAL, '....nnnn...nnnnnn', ST_NORMAL);
  TCol('class A(Exception):', LG_PY, ST_NORMAL, 'kkkkk.d.xxxxxxxxx..', ST_NORMAL);
  TCol('s = "# pas un commentaire"', LG_PY, ST_NORMAL, '....ssssssssssssssssssssss', ST_NORMAL);
  { 2. UTF-8 <-> CP850 }
  S := U8ToCp(Chr($C3) + Chr($A9) + 't' + Chr($C3) + Chr($A0), Lost);
  TCheck('UTF-8 -> CP850', (S = #130't'#133) And Not Lost, S);
  S := CpToU8(#130#138);
  TCheck('CP850 -> UTF-8', S = Chr($C3) + Chr($A9) + Chr($C3) + Chr($A8), IStr(Length(S)));
  { 3. positions de fichier (tracebacks de Python) }
  TLoc('  File "C:\PYTHON\BONJOUR.PY", line 12, in <module>', 'C:\PYTHON\BONJOUR.PY', 12, 0);
  TLoc('  File "bad.py", line 2', 'bad.py', 2, 0);
  TLoc('  File "C:/MES DOCS/a.py", line 7, in f', 'C:\MES DOCS\a.py', 7, 0);
  TLoc('C:\PROJ\main.py:3:5: erreur', 'C:\PROJ\main.py', 3, 5);
  TLoc('aucune position ici: 12', '', 0, 0);
  TLoc('  File "<stdin>", line 1', '', 0, 0);
  TCheck('ligne d''exception', IsExcLine('ZeroDivisionError: division by zero') And IsExcLine('ValueError') And
         Not IsExcLine('Bonjour: le monde') And IsExcLine('mymod.MyError: oups'), '');
  { 4. sortie : sequences ANSI, UTF-8, retour chariot }
  OutClearAll;
  OutAttr := 0;
  TFeed('A' + #27 + '[31mB' + #27 + '[0m' + #13#10);
  TCheck('ANSI : texte', (OutN >= 1) And (OutText(0) = 'AB'), OutText(0));
  TCheck('ANSI : couleur', (OutN >= 1) And (OutAttrAt(0, 1) <> OutAttrAt(0, 0)) And (OutAttrAt(0, 0) = 0), '');
  TFeed('caf' + Chr($C3) + Chr($A9) + #13#10);
  TCheck('UTF-8 dans la sortie', (OutN >= 2) And (OutText(1) = 'caf'#130), OutText(1));
  TFeed('10%' + #13 + '100%' + #13#10);
  TCheck('retour chariot (progression)', (OutN >= 3) And (OutText(2) = '100%'), OutText(2));
  TFeed(CpToU8('pla' + Chr($C3) + Chr($AE) + 't ' + Chr($C3)) + 'x' + CpToU8(#130) + #10);
  TCheck('UTF-8 de PYTHON3 (double)', (OutN >= 4) And (OutText(3) = 'pla'#140't '#195'x'#130), OutText(3));
  OutClearAll;
  { 5. deux canaux (Sortie, Console) }
  TFeed('sortie' + #10);
  SelChan(1);
  TFeed('>>> 1+1' + #10 + '2' + #10);
  TCheck('canal Console', (OutN >= 2) And (OutText(1) = '2'), IStr(OutN));
  SelChan(0);
  TCheck('canal Sortie intact', (OutN >= 1) And (OutText(0) = 'sortie'), OutText(0));
  OutClearAll;
  SelChan(1);
  OutClearAll;
  SelChan(0);
  { 6. edition : retrait automatique de Python, commentaires }
  W := NewFilledDoc(64);
  If W >= 0 Then
  Begin
    Wins[W].Lang := LG_PY;
    TabSz := 4;
    UndoOff := True;
    If DocIns(W, 0, 'def f(x):  # fonction') Then ;
    S := TEnter(W, 0, 'if x:');
    TCheck('retrait apres ":"', S = '    if x:', '[' + S + ']');
    S := TEnter(W, 1, 'return 1');
    TCheck('retrait du bloc', S = '        return 1', '[' + S + ']');
    S := TEnter(W, 2, 'else:');
    TCheck('else aligne sur if', S = '    else:', '[' + S + ']');
    S := TEnter(W, 3, 'y = [');
    TCheck('retrait apres "["', GetLine(W, 4) = '        y = [', '[' + GetLine(W, 4) + ']');
    S := TEnter(W, 4, '1');
    TCheck('retrait dans une liste', S = '            1', '[' + S + ']');
    If DocIns(W, 6, '    if a:') Then ;
    If DocIns(W, 7, '        b = 1') Then ;
    S := TEnter(W, 7, 'else:');
    TCheck('else realigne sur son if', S = '    else:', '[' + S + ']');
    Wins[W].SelOn := True; Wins[W].SAY := 0; Wins[W].SAX := 0; Wins[W].CY := 1; Wins[W].CX := 0;
    CommentBlock(W, True);
    TCheck('commenter (#)', GetLine(W, 0) = '# def f(x):  # fonction', GetLine(W, 0));
    Wins[W].SelOn := True; Wins[W].SAY := 0; Wins[W].SAX := 0; Wins[W].CY := 1; Wins[W].CX := 0;
    CommentBlock(W, False);
    TCheck('decommenter', GetLine(W, 0) = 'def f(x):  # fonction', GetLine(W, 0));
    UndoOff := False;
    CloseWinNow(W);
  End;
  { 7. divers }
  TCheck('guillemets d''un argument', (QuoteArg('C:\MES DOCS\a.py') = '"C:\MES DOCS\a.py"') And (QuoteArg('a.py') = 'a.py'), '');
  TCheck('aide d''un mot', (WordHelpIdx('print') >= 0) And (WordHelpIdx('range') >= 0) And (WordHelpIdx('zzz') = -1), '');
  TCheck('langage d''apres l''extension', (LangOf('A.PY') = LG_PY) And (LangOf('b.pyw') = LG_PY) And (LangOf('c.txt') = LG_TEXT), '');
  { 8. debogueur (demande 227) : points d'arret decales par l'edition,
    etat lu dans PREFIXE.OUT, rangees de la fenetre Variables }
  W := NewFilledDoc(64);
  If W >= 0 Then
  Begin
    UndoOff := True;
    For E := 0 To 5 Do If DocIns(W, E, 'x = ' + IStr(E)) Then ;
    UndoOff := False;
    Wins[W].Untitled := 99;
    BpN := 0;
    If BpSet(W, 3, '') And BpSet(W, 5, 'x > 1') Then ;
    TCheck('point d''arret pose', (BpFind(W, 3) >= 0) And (BpFind(W, 5) >= 0) And (BpFind(W, 4) < 0), IStr(BpN));
    If DocIns(W, 1, 'nouvelle') Then ;
    TCheck('point d''arret decale (ligne inseree)', (BpFind(W, 4) >= 0) And (BpFind(W, 6) >= 0) And (BpFind(W, 3) < 0), '');
    DocDel(W, 0);
    E := BpFind(W, 5);
    TCheck('point d''arret decale (ligne supprimee)', (BpFind(W, 3) >= 0) And (E >= 0) And (BpCond[MaxI(E, 0)] = 'x > 1'), '');
    BpN := 0;
    CloseWinNow(W);
  End;
  DvN := 0; DfN := 0; DOpenN := 0;
  WaN := 1; WaExpr[0] := 'total'; WaVal[0] := '?';
  DbgParseLine('S' + #9 + 'arret' + #9 + '14' + #9 + '0' + #9 + 'PAS.PY');
  DbgParseLine('F' + #9 + '0' + #9 + '14' + #9 + 'somme_des_carres' + #9 + 'PAS.PY');
  DbgParseLine('F' + #9 + '1' + #9 + '22' + #9 + '<module>' + #9 + 'PAS.PY');
  DbgParseLine('V' + #9 + 'L' + #9 + '-1' + #9 + 'n' + #9 + 'int' + #9 + '5');
  DbgParseLine('V' + #9 + 'L' + #9 + '-1' + #9 + 'mot' + #9 + 'str' + #9 + '''caf' + Chr($C3) + Chr($A9) + '''');
  DbgParseLine('V' + #9 + 'G' + #9 + '2' + #9 + 'notes' + #9 + 'dict' + #9 + '{''Ada'': [15, 18]}');
  DbgParseLine('C' + #9 + '''Ada''' + #9 + 'list' + #9 + '[15, 18]');
  DbgParseLine('C' + #9 + '''Alan''' + #9 + 'list' + #9 + '[12, 14, 16]');
  DbgParseLine('W' + #9 + 'total' + #9 + '14');
  TCheck('arret lu (pile)', (DbgStopLine = 14) And (DfN = 2) And (DfFunc[1] = '<module>') And (DfLine[1] = 22), IStr(DfN));
  TCheck('variables lues', (DvN = 5) And (DvKids[2] = 2) And (DvKind[3] = 2) And (DvScope[3] = 'G'), IStr(DvN));
  TCheck('valeur UTF-8 en CP850', DvVal[1] = '''caf'#130'''', DvVal[1]);
  TCheck('espion lu', WaVal[0] = '14', WaVal[0]);
  VarRows;
  TCheck('rangees des variables', VrN = 5, IStr(VrN));
  VarToggle(4);
  S := DbgRowText(WK_VARS, 4, E);
  TCheck('variable developpee', (VrN = 7) And (S = '- notes (dict) = {''Ada'': [15, 18]}') And (E = 17), S);
  S := DbgRowText(WK_VARS, 5, E);
  TCheck('element d''un dictionnaire', S = '    ''Ada'' = [15, 18]', S);
  VarToggle(5);
  TCheck('variable reduite', VrN = 5, IStr(VrN));
  RunDir := 'C:\PYTHON\';
  TCheck('chemin d''un fichier de la pile', SamePath(DbgPath('PAS.PY'), 'C:\PYTHON\PAS.PY') And (DbgPath('<frozen os>') = '<frozen os>'),
         DbgPath('PAS.PY'));
  RunDir := '';
  DvN := 0; DfN := 0; VrN := 0; WaN := 0; DOpenN := 0;
  { 8. Telecharger un projet : liste (OS2.INI simule), ligne de GIT.EXE }
  TIniN := 0;
  GpN := 0;
  GpLoad;
  TCheck('projets : liste par defaut', (GpN = 1) And (GpName[1] = 'corail-yellow') And
         (GpUrl[1] = 'https://github.com/gladir/corail-yellow') And
         (GpDir[1] = 'C:\SOURCE\corail-yellow'), IStr(GpN) + ' ' + GpName[1] + ' ' + GpDir[1]);
  Inc(GpN);
  GpName[GpN] := 'Essai'; GpUrl[GpN] := 'http://10.0.2.2:8000/essai.git'; GpDir[GpN] := 'D:\DEPOTS\Essai';
  GpSave;
  GpN := 0;
  GpLoad;
  TCheck('projets : ecrits puis relus', (GpN = 2) And (GpName[2] = 'Essai') And
         (GpUrl[2] = 'http://10.0.2.2:8000/essai.git') And (GpDir[2] = 'D:\DEPOTS\Essai') And
         (GpName[1] = 'corail-yellow'), IStr(GpN));
  GpRemove(1);
  GpSave;
  GpN := 0;
  GpLoad;
  TCheck('projets : supprimer', (GpN = 1) And (GpName[1] = 'Essai'), IStr(GpN) + ' ' + GpName[1]);
  GpRemove(1);
  GpSave;
  GpN := 5;
  GpLoad;
  TCheck('projets : liste videe (pas de projet predefini)', GpN = 0, IStr(GpN));
  TCheck('projets : nom d''apres l''adresse', (GpRepoName('https://github.com/gladir/corail-yellow') =
         'corail-yellow') And (GpRepoName('http://h/x/depot.git/') = 'depot'), GpRepoName('http://h/x/depot.git/'));
  TCheck('projets : dossier par defaut', GpDefDir('Abc') = 'C:\SOURCE\Abc', GpDefDir('Abc'));
  TCheck('projets : noms permis', GpValidName('corail-yellow') And Not GpValidName('a/b') And
         Not GpValidName('') And Not GpValidName('x:y'), '');
  S := GitArgs(GP_DEFURL, 'C:\SOURCE\corail-yellow', False);
  TCheck('git clone : ligne de commande', S = 'clone https://github.com/gladir/corail-yellow ' +
         'C:\SOURCE\corail-yellow', S);
  S := GitArgs(GP_DEFURL, 'C:\MES PROJETS\Corail', True);
  TCheck('git pull : ligne de commande', S = '-C "C:\MES PROJETS\Corail" pull', S);
  TCheck('projets : chemin sans \ final', (NoSlash('C:\SOURCE\') = 'C:\SOURCE') And (NoSlash('C:\') = 'C:\'), '');
  GpLoad;
  TIniN := 0;
  Log('');
  Log('PYDEV /TEST : ' + IStr(TNb) + ' essais, ' + IStr(TBad) + ' echec(s)');
  If TBad = 0 Then Log('PYDEV /TEST : TOUT VA BIEN') Else Log('PYDEV /TEST : ECHECS');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Sw, Sh, K, X, Y, Wd, Ht, W : LongInt;
  S : String;
  Opened : Boolean;

BEGIN
  FileMode := 0;
  InsMode := True;
  NZ := 0;
  OutWin := -1; TreeWin := -1; ConWin := -1;
  VarWin := -1; StkWin := -1; WatWin := -1; BpWin := -1;
  Drag := DG_NONE; DragWin := -1;
  PendCmd := 0; CloseCmd := CM_CLOSE;
  RunBusy := False; ConBusy := False; RunAfter := 0; RunKind := RK_NONE; RunSerial := 0; ConSerial := 0;
  ThrTid := 0;
  For K := 0 To 1 Do
  Begin
    PtyH[K] := -1; RingMem[K] := 0; ThrPty[K] := -1; ThrDone[K] := 0; ThrSerial[K] := 0; ChPy[K] := False;
    RHead[K] := 0; RTail[K] := 0; InHead[K] := 0; InTail[K] := 0;
    InHN[K] := 0; InHPos[K] := 0;
  End;
  RunState := Acc('Pr^et'); RunDone := False; RunDir := ''; RunCmd := ''; RunLabel := '';
  ShowTool := True; ShowStatus := True; ShowLines := True;
  TbHot := -1; TbSaved := ''; FirstOpen := True;
  Frame := 0; Client := 0; MenuHw := 0; CtxMenu := 0;
  ProjDir := ''; TrN := 0;
  InTxt := ''; ShieldOk := False; UndoOff := False; MatchW := -1;
  UntitledSeq := 0; WinSeq := 0; StatusMsg := ''; LastSec := 0;
  FindText := ''; ReplText := ''; FindCase := False; FindWord := False;
  DlgFr := 0; OptFr := 0; FindFr := 0; AboutFr := 0; InModal := 0;
  GpFr := 0; GpCl := 0; GpLb := 0; GeFr := 0; GeCl := 0; GitRun := False; GitMsg := ''; TIniN := 0;
  For K := 0 To MAXWIN - 1 Do
  Begin
    Wins[K].Used := False;
    UntExtA[K] := '';
  End;
  For K := 1 To MAXREC Do Recent[K] := '';
  For K := 1 To MAXPREC Do PRecent[K] := '';
  TabSz := 4; UseTabs := False; Theme := 0; SaveBeforeRun := True; ClearOnRun := False;
  ExeDir := UpStr(DirOf(FullPath(ParamStr(0))));
  GetDir(0, WorkDir);
  If (WorkDir <> '') And (WorkDir[Length(WorkDir)] <> '\') Then WorkDir := WorkDir + '\';
  StartDir := WorkDir;
  { CD-ROM (lecture seule) : le disque virtuel D: pour les fichiers de travail }
  If Not DirWritable(WorkDir) Then
    If DirWritable('D:\') Then WorkDir := 'D:\'
    Else If DirWritable('C:\') Then WorkDir := 'C:\';
  DlgDir := '';
  { Sortie (canal 0) et Console (canal 1) : OUTMAX lignes de OUTSLOT
    octets chacune }
  CurCh := 0;
  OutMem := 0; OutFollow := True;
  SelChan(1);
  OutMem := 0; OutFollow := True; InTxt := '';
  If DosAllocMem(LongInt(@OutMem), OUTMAX * OUTSLOT, $13) <> 0 Then OutMem := 0;
  OutClearAll;
  SelChan(0);
  If DosAllocMem(LongInt(@OutMem), OUTMAX * OUTSLOT, $13) <> 0 Then OutMem := 0;
  OutClearAll;
  TestMode := (ParamCount >= 1) And (UpStr(ParamStr(1)) = '/TEST');
  If TestMode Then
  Begin
    SelfTest;
    If TBad = 0 Then Halt(0) Else Halt(1);
  End;
  IniLoad;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('PYDEV'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PYINPUT'), LongInt(@InputProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PYOPEN'), LongInt(@OpenProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PYLIST'), LongInt(@ListProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PYFIND'), LongInt(@FindProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PYOPTS'), LongInt(@OptProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PYABOUT'), LongInt(@AboutProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PYGIT'), LongInt(@GpProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PYGITED'), LongInt(@GeProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('PYDEV'), Z2(PRODUCT), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  { tout l'ecran jusqu'a 800 x 600 (640 x 480 en VGA) }
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  If Sw <= 800 Then
  Begin
    X := 0; Y := 0; Wd := Sw; Ht := Sh;
  End
  Else
  Begin
    Wd := 800; Ht := MinI(600, Sh);
    X := (Sw - Wd) Div 2; Y := (Sh - Ht) Div 2;
  End;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Wd, Ht, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(Client, LongInt(@Qmsg));
  CW := Qmsg[2]; CH := Qmsg[3];
  { dossiers (projets) et fichiers de la ligne de commande }
  Opened := False;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S <> '') And (S[1] <> '/') Then
    Begin
      If IsDir(S) Then ProjOpen(S) Else OpenAny(S);
      Opened := True;
    End;
  End;
  If Not Opened Then
  Begin
    { sans fichier : les exemples (C:\PYTHON) dans la boite Ouvrir }
    If IsDir('C:\PYTHON') Then
    Begin
      DlgDir := 'C:\PYTHON\';
      FirstOpen := False;
      If DirWritable('C:\PYTHON\') Then
      Begin
        WorkDir := 'C:\PYTHON\';
        GoDir(WorkDir);
      End;
    End;
  End;
  { la Sortie en bas, la source devant }
  W := SrcWin;
  ShowOutBehind;
  If SrcWin < 0 Then
  Begin
    NewFromTpl(0);
    W := SrcWin;
  End;
  OutLine(PRODUCT + ' ' + VERSION + Acc(' - EDI de PYTHON3, le Python 3 d''OS2-Zero : compatible'), OA_GRAY);
  OutLine(Acc('CPython 3.8, quelques ajouts ou diff^erences sont possibles.'), OA_GRAY);
  OutLine(Acc('F5 : ex^ecuter, F11 : console Python, F1 : aide sur le mot, Maj+F1 : rappel du langage.'), OA_GRAY);
  If FindTool('PYTHON3') = '' Then
  Begin
    OutLine(Acc('Attention : PYTHON3.EXE introuvable (PATH, ') + ExeDir + Acc(', C:\). Outils, Options pour indiquer son chemin.'), OA_RED);
    StatusMsg := Acc('Attention : PYTHON3.EXE introuvable (Outils, Options)');
  End;
  If W >= 0 Then Activate(W);
  If (ProjDir = '') And Not Opened Then StatusMsg := Acc('Pr^et. F5 : ex^ecuter, F1 : aide');
  MenuStates;
  UpdateWinMenu;
  Dummy := WinStartTimer(Hab, Client, 8, 100);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Redraw;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinStopTimer(Hab, Client, 8);
  For K := 0 To 1 Do
  Begin
    ThrPty[K] := -1;
    If PtyH[K] >= 0 Then Dummy := KSes(28, PtyH[K], 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
