{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: TSDEV - TypeScript Developer, environnement de developpement TypeScript (tsc, node).
}

Program TSDEV;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\TSDEV.PAS   (produit TSDEV.EXE)

  TypeScript Developer est l'environnement de developpement (EDI) de
  TypeScript pour le Presentation Manager d'OS2-Zero (dossier Developer
  Kit du bureau). Il reprend la charpente de Zero Node.js Developer
  (APPS/NODEDEV.PAS, elle-meme tiree de Zero C# Developer, CSDEV.PAS) :
  fenetres multiples dessinees dans la zone client de la fenetre
  principale (MDI a la facon d'OS/2 : barre de titre aux couleurs du
  systeme, case de fermeture et d'agrandissement, bords et coin de
  redimensionnement, barres de defilement), menus d'OS/2 avec
  mnemoniques, boites de dialogue grises, carnet a reliure, barre
  d'outils et ligne d'etat.

  Programmes lances : TSC.EXE (Zero TypeScript, TSC.PAS a la racine du
  depot), cherche dans les Options (Outils, Options), sinon a cote de
  l'EDI, sinon dans C:\, sinon dans le PATH ; NODE.EXE (pour executer le
  JavaScript produit), NPM.EXE et NPX.EXE (projets npm). L'EDI ne
  contient aucun compilateur : tout passe par ces programmes, avec leurs
  options d'origine (tsc --target es2020 --declaration fichier.ts,
  tsc -p ., tsc --watch, tsc --init, tsc --platform os2 ...).

  Compiler (menu Compiler) : le source TypeScript actif est compile par
  TSC.EXE selon la cible choisie (Compiler, Cible) :
  - JavaScript ES5, ES2015, ES2020 ou ESNext (fichier .js, execute par
    node) ;
  - executable OS/2 (LX), Windows (PE console) ou DOS (MZ) : Zero
    TypeScript traduit le programme en code natif, sans moteur
    JavaScript (tsc --platform os2|win|dos).
  Options cochees (Compiler, Options) : --declaration (.d.ts),
  --sourceMap (.js.map), --strict, --noEmit (verification seule),
  --noCheck (sans verification des types), --removeComments, --outDir
  (repertoire de sortie). F9 compile le fichier, Maj+F9 le projet
  (tsc -p avec tsconfig.json), Ctrl+F7 verifie sans rien produire ;
  Ctrl+F9 compile puis execute : node fichier.js pour le JavaScript,
  l'executable OS/2 ou Windows directement (sa sortie dans la fenetre
  Sortie), l'executable DOS dans la machine virtuelle DOS, en fenetre.
  Projet, Initialiser tsconfig.json lance tsc --init dans le dossier du
  projet et ouvre le fichier ; Projet, Surveiller lance tsc -p . --watch
  (recompilation a chaque enregistrement).

  Execution sans gel du bureau (exigence premiere) : un programme de PM
  n'est pas preempte. L'EDI ne fait donc jamais d'attente. Le programme
  est lance dans un pseudo-terminal du noyau (KrnSesCtl 25 a 29, le meme
  mecanisme que le serveur SSH) : une session texte invisible dont
  l'ecran est traduit en flot d'octets (texte UTF-8, sequences ANSI de
  couleur, CR LF) et dont le clavier recoit les octets qu'on lui donne.
  Un fil separe (DosCreateThread, pile de 64 Ko) lit ce flot toutes les
  30 ms (KrnSesCtl 26) et le range dans un anneau de 256 Ko ; il envoie
  aussi les octets de l'entree standard (KrnSesCtl 27). Le fil ne
  manipule que des entiers et des tampons d'octets (aucune chaine : les
  temporaires du runtime sont communs au programme). Une minuterie de PM
  (100 ms) vide l'anneau dans la fenetre Sortie : decodage de l'UTF-8 en
  page de codes 850, interpretation des sequences ANSI (couleurs 30-37,
  90-97, 40-47, gras, CR, effacement de ligne K, deplacements A B C D,
  effacement de l'ecran), lignes de 250 caracteres au plus. Arreter
  (Maj+F5, bouton rouge) ferme le pseudo-terminal : le noyau termine les
  processus de sa session (tsc --watch, node...).

  Fenetre Sortie : texte de l'enfant au fil de l'eau, couleurs ANSI de
  base, defilement automatique tant que la vue est en bas, 3000 lignes
  gardees. Les messages de tsc (BONJOUR.TS(6,7): error TS2322: ...),
  relatifs au dossier de la compilation, et les positions des piles
  d'erreur de node (C:\X\APP.JS:12:5) sont soulignes en bleu : un clic
  ouvre le fichier a la ligne et a la colonne ; F8 / Maj+F8 : erreur
  suivante / precedente. Apres une compilation, la premiere erreur est
  marquee en rouge dans l'editeur. La ligne d'entree en bas de la
  fenetre (programme en cours) envoie une ligne a l'entree standard de
  l'enfant ; sans programme, elle lance une commande (tsc, node, npm...).

  Editeur : lignes de 250 caracteres au plus rangees dans un bloc
  DosAllocMem qui double quand il est plein, index de lignes, annuler et
  retablir sur plusieurs niveaux (journal des modifications de lignes par
  fenetre), presse-papiers de PM, Rechercher/Remplacer, Aller a la ligne,
  commenter/decommenter (//, ou <!-- --> en Markdown), indentation de
  bloc, retrait automatique (Entree apres une accolade, un crochet ou une
  parenthese ouvrants : un niveau de plus), appariement des accolades,
  numeros de ligne. Fichiers en UTF-8 (avec ou sans BOM) convertis en
  page 850 a l'ouverture et reconvertis a l'enregistrement ; un fichier
  qui n'est pas de l'UTF-8 valide est lu et ecrit tel quel (page 850).
  Un caractere absent de la page 850 ou une ligne de plus de 250
  caracteres ouvre le fichier en lecture seule (rien ne serait perdu a
  l'enregistrement). La fin de ligne (LF ou CRLF) est gardee ; Edition,
  Fin de ligne et Encodage la changent.

  Coloration (LexLine) selon l'extension :
  - TypeScript (.ts .mts .cts .tsx et les declarations .d.ts) et
    JavaScript (.js .mjs .cjs .jsx) : mots-clefs (ceux de TypeScript :
    interface, type, enum, namespace, declare, readonly, abstract,
    implements, keyof, satisfies...), globales, chaines '...' et "...",
    gabarits `...$(expr)...` (sur plusieurs lignes, trous colores comme
    du code), expressions regulieres /.../g (selon le jeton precedent),
    nombres (0x 0o 0b 1_000 1e3 10n), commentaires // et /* */, JSDoc
    /** */ avec ses balises @param, ligne #! ;
  - JSON (.json, tsconfig.json avec ses commentaires) : clefs, chaines,
    nombres, true/false/null ;
  - Markdown (.md) : titres, citations, listes, `code`, blocs ```
    (sur plusieurs lignes), liens, gras.
  L'etat au debut de chaque ligne (commentaire, gabarit, bloc de code
  ouverts) est garde dans le bloc du document et recalcule a partir de la
  premiere ligne modifiee. Trois themes : Standard, Papier, Sans
  coloration.

  Projet : un dossier (tsconfig.json, et package.json pour npm). Projet,
  Nouveau projet cree le dossier a partir d'un modele. Ouvrir un dossier
  montre l'Explorateur de projet (arbre des fichiers), les Scripts npm et
  les Dependances, comme dans Zero Node.js Developer (menu npm).
  Fichier, Ouvrir un dossier et Fermer le dossier font la meme chose que
  Projet, Ouvrir un dossier et Fermer le projet (Fermer le dossier est
  grise tant qu'aucun dossier n'est ouvert).

  Fichier, Telecharger un projet (demande 382, entre Fermer le dossier et
  Enregistrer, apres une barre) ouvre la boite "Telecharger des projets"
  (Telecharger, Ajouter..., Modifier..., Supprimer, Fermer, Aide), la
  meme que dans Node.js Developer (NODEDEV.PAS) : une liste de depots Git
  (nom, adresse, dossier de destination), avec le projet predefini
  corail-TypeBlue (https://github.com/gladir/corail-TypeBlue, des
  utilitaires en ligne de commande ecrits en TypeScript) dans
  C:\SOURCE\corail-TypeBlue. Telecharger lance GIT.EXE clone (ou pull si
  le depot est deja la) dans le pseudo-terminal, la sortie dans la
  fenetre Sortie, sans geler le bureau ; a la fin, le dossier s'ouvre
  dans l'explorateur. Liste gardee dans OS2.INI (application TSDEV,
  GitProjects, GitNName, GitNUrl, GitNDir).

  Menus : Fichier, Edition, Rechercher, Affichage, Projet, Compiler,
  Executer, npm, Outils, Fenetre, Aide. Aide : aide de l'EDI, rappel du
  langage TypeScript, options de tsc, raccourcis, tsc --help.

  Reglages : OS2.INI, application TSDEV (PrfWriteProfileString de
  PMMERGE) : chemins de tsc/node/npm, cible et options de compilation,
  tabulation, theme, fichiers et dossiers recents. Lance sans fichier,
  l'EDI se place dans C:\TS (exemples) s'il existe.

  Touches : F1 aide, Ctrl+N nouveau, Ctrl+O ouvrir, Ctrl+S/F2 enregistrer,
  Ctrl+F4 fermer, F6 fenetre suivante, Ctrl+F rechercher, F3 suivant,
  Ctrl+H remplacer, Ctrl+G aller a la ligne, Ctrl+Z/Ctrl+Y annuler/
  retablir, Ctrl+K/Ctrl+U commenter/decommenter, Ctrl+B accolade, Tab/
  Maj+Tab indenter, F9 compiler, Maj+F9 compiler le projet, Ctrl+F9
  compiler et executer, Ctrl+F7 verifier, F5 executer le JavaScript
  (node), Maj+F5 arreter, F8 erreur suivante, Alt+F4 quitter.

  Parametres : TSDEV [fichier | dossier ...] ; TSDEV /TEST : essais
  internes sans fenetre (coloration, UTF-8, JSON, sequences ANSI,
  positions des messages de tsc et des piles d'erreur, lignes de
  commande de tsc pour chaque cible et chaque option, nom des fichiers
  produits, liste des projets a telecharger et lignes de GIT.EXE),
  resultats sur la sortie standard et sur COM1. }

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

  PRODUCT = 'TypeScript Developer';
  VERSION = '1.0';
  NODEVER = 'v22.12.0';
  TSCVER = '5.9.3';                   { version de tsc imitee par TSC.EXE }

  { --- commandes (menus, barre d'outils, touches) --- }
  CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_SAVEAS = 104; CM_SAVEALL = 105;
  CM_CLOSE = 106; CM_EXIT = 107; CM_OPENDIR = 108; CM_SAMPLES = 109;
  CM_TPLMENU = 110; CM_TPL0 = 111;     { 111..119 : modeles de fichiers }
  CM_RECMENU = 120; CM_REC0 = 121;     { 121..128 : fichiers recents ; 129 : (aucun) }
  CM_RECNONE = 129;
  CM_UNDO = 201; CM_REDO = 202; CM_CUT = 203; CM_COPY = 204; CM_PASTE = 205; CM_CLEAR = 206;
  CM_SELALL = 207; CM_COMMENT = 212; CM_UNCOMMENT = 213; CM_INDENT = 214; CM_UNINDENT = 215;
  CM_EOLLF = 220; CM_EOLCRLF = 221; CM_ENCUTF8 = 222; CM_ENCBOM = 223; CM_ENC850 = 224;
  CM_EOLMENU = 225; CM_ENCMENU = 226;
  CM_FIND = 251; CM_FINDNEXT = 252; CM_REPLACE = 253; CM_GOTO = 254; CM_MATCH = 255;
  CM_VTREE = 301; CM_VSCRIPTS = 302; CM_VDEPS = 303; CM_VOUT = 304;
  CM_VTOOL = 305; CM_VSTATUS = 306; CM_VLINES = 307;
  CM_PNEW = 401; CM_POPEN = 402; CM_PCLOSE = 403; CM_PKGBOOK = 404; CM_PKGTEXT = 405; CM_PREFRESH = 406;
  CM_PRECMENU = 410; CM_PREC0 = 411;   { 411..414 : dossiers recents ; 415 : (aucun) }
  CM_PRECNONE = 415;
  CM_GITDL = 407;                      { Fichier, Telecharger un projet (git clone, demande 382) }
  CM_FDCLOSE = 408;                    { Fichier, Fermer le dossier (comme Projet, Fermer le projet) }
  CM_RUNFILE = 501; CM_RUNPROJ = 502; CM_RUNARGS = 503; CM_TESTS = 504; CM_STOP = 505;
  CM_CHECK = 506; CM_WATCH = 507; CM_REPL = 508;
  CM_NPMINSTALL = 520; CM_NPMCI = 521; CM_NPMUPDATE = 522; CM_NPMOUTDATED = 523; CM_NPMAUDIT = 524;
  CM_NPMINIT = 525; CM_NPMPACK = 526; CM_NPMVPATCH = 527; CM_NPMVMINOR = 528; CM_NPMVMAJOR = 529;
  CM_NPMCMD = 530; CM_DEPADD = 531; CM_DEPDEL = 532; CM_DEPUPD = 533; CM_NPMLS = 534;
  CM_NPMRUNMENU = 540; CM_NPMRUN0 = 541; { 541..556 : scripts du projet }
  CM_NPMVERMENU = 560;
  CM_NPX = 570; CM_VERSIONS = 571; CM_OPTIONS = 572; CM_CMDWIN = 573;
  CM_CASCADE = 601; CM_TILE = 602; CM_NEXT = 603; CM_WINLIST = 604; CM_CLOSEALL = 605;
  CM_WIN0 = 610;                       { 610..625 : fenetres ouvertes (menu Fenetre) }
  CM_HELP = 701; CM_LANG = 702; CM_NODEMODS = 703; CM_KEYS = 704; CM_ABOUT = 705;
  CM_NODEHELP = 706; CM_NPMHELP = 707;
  { menus contextuels et boutons des fenetres }
  CM_OUTCLR = 801; CM_OUTCOPY = 802; CM_OUTCOPYALL = 803; CM_OUTGO = 804;
  CM_TREEOPEN = 810; CM_TREEREF = 811; CM_TREENM = 812;
  CM_SCRRUN = 820;
  { TypeScript : compilateur TSC.EXE (menus Compiler et Projet) }
  CM_TSC = 901; CM_TSCPROJ = 902; CM_TSCCHECK = 903; CM_TSCRUN = 904; CM_TSCINIT = 905;
  CM_TSCWATCH = 906; CM_TSCINIT2 = 918; CM_NODEVER2 = 930; CM_TSCVER = 907; CM_TSCHELP = 908; CM_TSCRUN2 = 909; CM_TSCOPTS = 910;
  CM_TG0 = 911;                        { 911..917 : cibles (ES5, ES2015, ES2020, ESNext, OS/2, Windows, DOS) }
  CM_TGMENU = 919;
  CM_OPTDECL = 921; CM_OPTMAP = 922; CM_OPTSTRICT = 923; CM_OPTNOEMIT = 924; CM_OPTNOCHECK = 925;
  CM_OPTRMC = 926; CM_OPTOUTDIR = 927; CM_OPTMENU = 928; CM_TSCFWATCH = 929;
  NTARGET = 7;
  TG_ES5 = 0; TG_ES2015 = 1; TG_ES2020 = 2; TG_ESNEXT = 3; TG_OS2 = 4; TG_WIN = 5; TG_DOS = 6;

  { dialogues }
  DM_SAVEAS = 1; DM_GOTO = 3; DM_ARGS = 4; DM_OPEN = 5; DM_DIR = 6;
  DM_WINLIST = 8; DM_NPXCMD = 9; DM_NPMCMD = 10; DM_DEPADD = 11; DM_DEPADDDEV = 12; DM_OUTDIR = 13;
  ID_DOK = 1; ID_DCANCEL = 2; ID_DEF = 20; ID_DLIST = 21;

  { --- limites et dimensions --- }
  MAXWIN = 16;                         { fenetres (sources, Sortie, projet, aide) }
  MAXLEN = 250;                        { longueur d'une ligne de source }
  SLOT = 256;                          { octets par ligne dans le bloc d'un document }
  MAXREC = 8;                          { fichiers recents }
  MAXPREC = 4;                         { dossiers (projets) recents }
  UNDOSZ = 131072;                     { journal Annuler d'une fenetre }
  REDOSZ = 65536;                      { journal Retablir d'une fenetre }
  CHW = 8; CHH = 16;                   { cellule de la police du systeme }
  BRD = 3;                             { bordure des fenetres d'edition }
  TTLH = 20;                           { barre de titre }
  SBW = 16;                            { barres de defilement }
  STATH = 22;                          { barre d'etat }
  TBH = 28;                            { barre d'outils }
  STRIPH = 24;                         { boutons en haut d'une fenetre de liste }
  INH = 22;                            { ligne d'entree de la fenetre Sortie }
  GUTC = 6;                            { colonnes des numeros de ligne }
  WK_EDIT = 1; WK_OUT = 2; WK_TREE = 3; WK_SCRIPTS = 4; WK_DEPS = 5;
  DG_NONE = 0; DG_MOVE = 1; DG_SIZE = 2; DG_VTHUMB = 3; DG_HTHUMB = 4; DG_SEL = 5;

  { langages de la coloration }
  LG_TEXT = 0; LG_JS = 1; LG_TS = 2; LG_JSON = 3; LG_MD = 4;
  { encodages et fins de ligne }
  EN_UTF8 = 0; EN_BOM = 1; EN_850 = 2;
  EL_LF = 0; EL_CRLF = 1;

  { etats du lexeur au debut d'une ligne (3 bits bas : genre ; au-dessus :
    profondeur des accolades d'un trou de gabarit) }
  ST_NORMAL = 0; ST_CMT = 1; ST_DOC = 2; ST_TPL = 3; ST_HOLE = 4; ST_FENCE = 5;

  { travaux lances (genre de la derniere execution) }
  RK_NONE = 0; RK_RUN = 1; RK_CHECK = 2; RK_NPM = 3; RK_NPMPKG = 4; RK_NPX = 5; RK_TEST = 6; RK_INFO = 7;
  RK_TSC = 8; RK_TSCINIT = 9;          { tsc : compilation, tsc --init }
  RK_GIT = 10;                         { GIT.EXE clone / pull (Telecharger un projet) }

  { sortie : lignes gardees, octets par ligne (texte, puis attributs) }
  OUTMAX = 3000; OUTSLOT = 512; OUTLEN = 250;
  RINGSZ = 262144; INSZ = 4096;

  { mots-clefs du JavaScript (chaque chaine fait au plus 255 caracteres) }
  KW1 = ' break case catch class const continue debugger default delete do else export extends finally ' +
        'for function if import in instanceof let new return super switch this throw try typeof var ';
  KW2 = ' void while with yield async await of static get set from as ';
  { mots-clefs propres a TypeScript }
  KWT = ' interface type enum implements private public protected readonly abstract declare namespace ' +
        'keyof is any number string boolean unknown never satisfies override infer module ';
  { litteraux }
  LIT = ' true false null undefined NaN Infinity ';
  { globales et objets de Node.js }
  GL1 = ' console process require module exports __dirname __filename Buffer Promise Object Array String ' +
        'Number Boolean Symbol BigInt Math JSON Date RegExp Error TypeError RangeError SyntaxError Map ';
  GL2 = ' Set WeakMap WeakSet Proxy Reflect globalThis setTimeout setInterval clearTimeout clearInterval ' +
        'setImmediate queueMicrotask fetch URL URLSearchParams TextEncoder TextDecoder AbortController ';
  GL3 = ' structuredClone EventEmitter Intl Function ReferenceError Uint8Array ArrayBuffer DataView ' +
        'performance crypto import.meta ';

Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;
  TWin = Record
    Used : Boolean;
    Kind : LongInt;                    { WK_EDIT, WK_OUT, WK_TREE, WK_SCRIPTS, WK_DEPS }
    X, Y, W, H : LongInt;              { position dans la zone de travail (haut gauche) }
    Max : Boolean;
    FileName : String;                 { '' : sans nom }
    Untitled : LongInt;                { numero de SANSNOMn.TS }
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
    ErrLine, ErrCol : LongInt;         { ligne marquee par tsc ou node --check (0 : aucune) }
    { annuler / retablir : journaux (voir UndoBegin) }
    UMem, ULen, RMem, RLen : LongInt;
    UCurGrp : LongInt;                 { groupe en cours (action de l'utilisateur) }
    UTypeLine : LongInt;               { frappe en cours sur cette ligne (-1 : aucune) }
    UBroken : Boolean;                 { groupe trop gros : non enregistre }
    SavedGrp : LongInt;                { groupe au sommet du journal a l'enregistrement }
  End;

Const
  MAXTR = 600; MAXSC = 48; MAXDP = 96;

Var
  Hab, Hmq, Frame, Client, MenuHw, CtxMenu, Dummy : LongInt;
  CW, CH : LongInt;                    { zone client }
  Wins : Array[0..MAXWIN - 1] Of TWin;
  ZOrd : Array[0..MAXWIN - 1] Of LongInt;  { ordre d'empilement : ZOrd[NZ-1] = active }
  NZ : LongInt;
  OutWin, TreeWin, ScrWin, DepWin : LongInt;  { fenetres uniques (-1 : fermees) }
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
  NodeFixed, NpmFixed, NpxFixed, NodeOpts, RunArgs, NpxLast, NpmLast : String;
  TabSz, Theme : LongInt;
  UseTabs, ShowNM, SaveBeforeRun, ClearOnRun : Boolean;
  { fichiers et dossiers recents }
  Recent : Array[1..MAXREC] Of String;
  PRecent : Array[1..MAXPREC] Of String;
  { projet : dossier (avec \ final) qui contient package.json }
  ProjDir : String;
  PkgOk : Boolean;                     { package.json lu }
  PkgName, PkgVer, PkgMain, PkgType : String;
  { explorateur de projet }
  TrN : LongInt;
  TrName : Array[0..MAXTR - 1] Of String[60];
  TrPath : Array[0..MAXTR - 1] Of String;
  TrLevel : Array[0..MAXTR - 1] Of Byte;
  TrDir, TrOpen : Array[0..MAXTR - 1] Of Boolean;
  { scripts npm }
  ScN : LongInt;
  ScName : Array[0..MAXSC - 1] Of String[60];
  ScCmd : Array[0..MAXSC - 1] Of String;
  { dependances }
  DpN : LongInt;
  DpName : Array[0..MAXDP - 1] Of String[80];
  DpVer, DpInst : Array[0..MAXDP - 1] Of String[40];
  DpDev : Array[0..MAXDP - 1] Of Boolean;
  { dialogue courant (non modal) }
  DlgFr, DlgCl, DlgEf, DlgLb, DlgMode : LongInt;
  PendCmd : LongInt;                   { commande a reprendre apres Enregistrer sous }
  CloseCmd : LongInt;                  { fermeture en cours : CM_CLOSE, CM_CLOSEALL ou CM_EXIT }
  DlgPrompt, DlgDir, DlgHint : String;
  { boites A propos, Options, Rechercher, Nouveau projet, carnet package.json }
  AboutFr, OptFr, OptCl, FindFr, FindCl, NpFr, NpCl, NbFr, NbCl : LongInt;
  FindRepl : Boolean;
  InModal : LongInt;                   { boite de message ouverte }
  EditSeq : LongInt;                   { incremente a chaque modification d'un texte }
  NameZ, NameZ2, TxtBuf, FailBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..8191] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ClipBuf : Array[0..32767] Of Byte;
  TestMode : Boolean;
  { TypeScript : cible (TG_*) et options de compilation (Compiler) }
  TsTarget : LongInt;
  TsDecl, TsMap, TsStrict, TsNoEmit, TsNoCheck, TsRmCmt : Boolean;
  TsOutDir, TscFixed : String;
  TsRunFile, TsRunDir : String;        { programme a lancer apres la compilation (Ctrl+F9) }
  TsRunTarget : LongInt;
  TscLast : String;                    { derniere commande tsc (zone Entree) }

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
            ((C >= '0') And (C <= '9')) Or (C = '_') Or (C = '$');
End;

Function IsLetter(C : Char) : Boolean;
Begin
  IsLetter := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or (C = '_') Or (C = '$');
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
  (noms longs de HPFS : package.json, node_modules) }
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
  Assign(F, D + 'TSDEV.$$$');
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


{ une ligne inseree (D = 1) ou supprimee (D = -1) apres la ligne I decale
  la ligne marquee par node --check }
Procedure MsgShift(W, I, D : LongInt);
Begin
  If Wins[W].ErrLine > I + 1 Then Wins[W].ErrLine := MaxI(1, Wins[W].ErrLine + D);
End;
  For K := 0 To MsgCount - 1 Do
    If (MsgFile[K] = F) And (MsgLine[K] > I) Then
    Begin
      If (D < 0) And (MsgLine[K] = I + 1) Then Continue;
      MsgLine[K] := MaxI(1, MsgLine[K] + D);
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
{ Coloration syntaxique : JavaScript / TypeScript, JSON, Markdown       }
{ ==================================================================== }
{ LexLine analyse la ligne S commencee dans l'etat St et rend l'etat a la
  fin de la ligne ; avec Paint, la classe de chaque caractere (TK_*) est
  mise dans Col. Le meme code sert au calcul des etats de debut de ligne
  (StateAt) et au dessin : ils ne peuvent pas diverger. Les classes sont
  traduites en couleurs au dessin, selon le theme (ThemeCol) : la mise en
  correspondance des accolades (seulement hors chaines et commentaires)
  ne depend donc pas du theme.

  Etat (un octet) : 3 bits bas = genre (ST_NORMAL, ST_CMT commentaire /*
  ouvert, ST_DOC commentaire JSDoc /** ouvert, ST_TPL texte d'un gabarit
  ouvert, ST_HOLE code d'un trou $(...) ouvert, ST_FENCE bloc ``` du
  Markdown) ; bits 3-4 = gabarits imbriques (1 a 3) ; bits 5-7 =
  accolades ouvertes dans le trou le plus interieur (0 a 7). }

Const
  TK_TEXT = 0; TK_KW = 1; TK_GLOB = 2; TK_STR = 3; TK_ESC = 4; TK_NUM = 5; TK_CMT = 6; TK_DOC = 7;
  TK_REGEX = 8; TK_HOLE = 9; TK_KEY = 10; TK_HEAD = 11; TK_CODE = 12; TK_LINK = 13;
  NTK = 14;
  NTHEME = 3;
  { couleurs des classes : Standard (fond blanc), Papier (fond gris clair),
    Sans coloration }
  ThemeCol : Array[0..NTHEME * NTK - 1] Of LongInt = (
    CLR_BLACK, CLR_DARKBLUE, CLR_DARKCYAN, CLR_DARKRED, CLR_DARKPINK, CLR_DARKPINK, CLR_DARKGREEN,
    CLR_DARKCYAN, CLR_BROWN, CLR_BLUE, CLR_DARKBLUE, CLR_DARKBLUE, CLR_DARKCYAN, CLR_BLUE,
    CLR_BLACK, CLR_BLUE, CLR_DARKCYAN, CLR_RED, CLR_DARKPINK, CLR_DARKPINK, CLR_DARKGREEN,
    CLR_DARKBLUE, CLR_DARKRED, CLR_BLUE, CLR_DARKBLUE, CLR_DARKRED, CLR_DARKCYAN, CLR_BLUE,
    CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK,
    CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK);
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
  Else If (LexLang = LG_TS) And InList(Wd, KWT) Then WordClass := TK_KW
  Else If InList(Wd, LIT) Then WordClass := TK_NUM
  Else If InList(Wd, GL1) Or InList(Wd, GL2) Or InList(Wd, GL3) Then WordClass := TK_GLOB
  Else WordClass := TK_TEXT;
End;

{ apres ce mot-clef, un "/" commence une expression reguliere }
Function RegexAfterWord(Const Wd : String) : Boolean;
Begin
  RegexAfterWord := InList(Wd, ' return typeof instanceof in of new delete void throw case do else yield await ');
End;

{ nombre en K : 0x1F, 0o17, 0b1010, 1_000, 3.14e-2, 10n ; rend l'indice qui suit }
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
    If (J <= N) And (S[J] = 'n') Then Inc(J);
  End;
  SetC(K, J - 1, TK_NUM);
  LexNumber := J;
End;

{ chaine '...' ou "..." en K ; sequences \x en rose ; rend l'indice qui suit }
Function LexQuote(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt; Q : Char;
Begin
  N := Length(S);
  Q := S[K];
  SetC(K, K, TK_STR);
  J := K + 1;
  While J <= N Do
  Begin
    If S[J] = '\' Then
    Begin
      SetC(J, J + 1, TK_ESC);
      J := J + 2;
    End
    Else If S[J] = Q Then
    Begin
      SetC(J, J, TK_STR);
      LexQuote := J + 1;
      Exit;
    End
    Else
    Begin
      SetC(J, J, TK_STR);
      Inc(J);
    End;
  End;
  LexQuote := N + 1;
End;

{ expression reguliere /.../flags en K ; 0 si ce n'en est pas une (pas de
  "/" fermant sur la ligne) }
Function LexRegex(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt; InCls : Boolean;
Begin
  LexRegex := 0;
  N := Length(S);
  J := K + 1;
  InCls := False;
  While J <= N Do
  Begin
    If S[J] = '\' Then J := J + 2
    Else If S[J] = '[' Then Begin InCls := True; Inc(J); End
    Else If S[J] = ']' Then Begin InCls := False; Inc(J); End
    Else If (S[J] = '/') And Not InCls Then Break
    Else Inc(J);
  End;
  If (J > N) Or (J = K + 1) Then Exit;
  Inc(J);
  While (J <= N) And IsLetter(S[J]) Do Inc(J);
  SetC(K, J - 1, TK_REGEX);
  LexRegex := J;
End;

{ commentaire JSDoc de A a B : balises @mot en couleur }
Procedure LexDocRange(Const S : String; A, B : LongInt);
Var J : LongInt;
Begin
  SetC(A, B, TK_CMT);
  J := A;
  While J <= B Do
  Begin
    If (S[J] = '@') And (J < B) And IsLetter(S[J + 1]) Then
    Begin
      SetC(J, J, TK_DOC);
      Inc(J);
      While (J <= B) And IsIdCh(S[J]) Do
      Begin
        SetC(J, J, TK_DOC);
        Inc(J);
      End;
    End
    Else Inc(J);
  End;
End;

Function LexJs(Const S : String; St : LongInt) : LongInt;
Const MCODE = 0; MTPL = 1;
Var K, N, J, Kind, Mode, Lvl, P : LongInt; Ch : Char; RxOk : Boolean; Wd : String;
  BD : Array[1..4] Of LongInt;
Begin
  N := Length(S);
  K := 1;
  Kind := St And 7;
  Lvl := (St Shr 3) And 3;
  For J := 1 To 4 Do BD[J] := 0;
  Mode := MCODE;
  RxOk := True;
  If (Kind = ST_CMT) Or (Kind = ST_DOC) Then
  Begin
    J := Pos('*/', S);
    If J = 0 Then
    Begin
      If Kind = ST_DOC Then LexDocRange(S, 1, N) Else SetC(1, N, TK_CMT);
      LexJs := Kind;
      Exit;
    End;
    If Kind = ST_DOC Then LexDocRange(S, 1, J + 1) Else SetC(1, J + 1, TK_CMT);
    K := J + 2;
    Lvl := 0;
  End
  Else If Kind = ST_TPL Then
  Begin
    Mode := MTPL;
    If Lvl < 1 Then Lvl := 1;
  End
  Else If Kind = ST_HOLE Then
  Begin
    If Lvl < 1 Then Lvl := 1;
    BD[Lvl] := (St Shr 5) And 7;
  End
  Else Lvl := 0;
  { ligne #! (premiere ligne d'un script) }
  If (Kind = ST_NORMAL) And (N >= 2) And (S[1] = '#') And (S[2] = '!') Then
  Begin
    SetC(1, N, TK_CMT);
    LexJs := ST_NORMAL;
    Exit;
  End;
  While K <= N Do
  Begin
    Ch := S[K];
    If Mode = MTPL Then
    Begin
      { texte d'un gabarit }
      If Ch = '\' Then
      Begin
        SetC(K, K + 1, TK_ESC);
        K := K + 2;
      End
      Else If Ch = '`' Then
      Begin
        SetC(K, K, TK_STR);
        Inc(K);
        Dec(Lvl);
        Mode := MCODE;
        RxOk := False;
      End
      Else If (Ch = '$') And (K < N) And (S[K + 1] = '{') Then
      Begin
        SetC(K, K + 1, TK_HOLE);
        K := K + 2;
        BD[Lvl] := 0;
        Mode := MCODE;
        RxOk := True;
      End
      Else
      Begin
        SetC(K, K, TK_STR);
        Inc(K);
      End;
      Continue;
    End;
    { code }
    If Ch = ' ' Then
    Begin
      Inc(K);
      Continue;
    End;
    If (Ch = '/') And (K < N) And (S[K + 1] = '/') Then
    Begin
      SetC(K, N, TK_CMT);
      K := N + 1;
      Break;
    End;
    If (Ch = '/') And (K < N) And (S[K + 1] = '*') Then
    Begin
      J := PosFrom('*/', S, K + 2);
      If (K + 2 <= N) And (S[K + 2] = '*') And Not ((K + 3 <= N) And (S[K + 3] = '/')) Then
      Begin
        If J = 0 Then
        Begin
          LexDocRange(S, K, N);
          LexJs := ST_DOC;
          Exit;
        End;
        LexDocRange(S, K, J + 1);
      End
      Else
      Begin
        If J = 0 Then
        Begin
          SetC(K, N, TK_CMT);
          LexJs := ST_CMT;
          Exit;
        End;
        SetC(K, J + 1, TK_CMT);
      End;
      K := J + 2;
      Continue;
    End;
    If (Ch = '''') Or (Ch = '"') Then
    Begin
      K := LexQuote(S, K);
      RxOk := False;
      Continue;
    End;
    If Ch = '`' Then
    Begin
      SetC(K, K, TK_STR);
      Inc(K);
      If Lvl < 3 Then Inc(Lvl);
      Mode := MTPL;
      Continue;
    End;
    If (Ch = '/') And RxOk Then
    Begin
      J := LexRegex(S, K);
      If J > 0 Then
      Begin
        K := J;
        RxOk := False;
        Continue;
      End;
    End;
    If IsDigit(Ch) Or ((Ch = '.') And (K < N) And IsDigit(S[K + 1])) Then
    Begin
      K := LexNumber(S, K);
      RxOk := False;
      Continue;
    End;
    If IsLetter(Ch) Or (Ch = '#') Then
    Begin
      J := K + 1;
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      Wd := Copy(S, K, J - K);
      { propriete (x.default, p.catch) : pas un mot-clef }
      P := K - 1;
      While (P >= 1) And (S[P] = ' ') Do Dec(P);
      If (P >= 1) And (S[P] = '.') And Not ((P >= 3) And (S[P - 1] = '.') And (S[P - 2] = '.')) Then
        SetC(K, J - 1, TK_TEXT)
      Else If Ch = '#' Then SetC(K, J - 1, TK_TEXT)
      Else SetC(K, J - 1, WordClass(Wd));
      RxOk := RegexAfterWord(Wd);
      K := J;
      Continue;
    End;
    If (Ch = '@') And (K < N) And IsLetter(S[K + 1]) Then
    Begin
      { decorateur (TypeScript) }
      J := K + 1;
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      SetC(K, J - 1, TK_GLOB);
      K := J;
      Continue;
    End;
    If Lvl > 0 Then
    Begin
      If Ch = '{' Then
      Begin
        If BD[Lvl] < 7 Then Inc(BD[Lvl]);
      End
      Else If Ch = '}' Then
      Begin
        If BD[Lvl] = 0 Then
        Begin
          { fin du trou : retour au texte du gabarit }
          SetC(K, K, TK_HOLE);
          Inc(K);
          Mode := MTPL;
          Continue;
        End;
        Dec(BD[Lvl]);
      End;
    End;
    RxOk := Not ((Ch = ')') Or (Ch = ']') Or (Ch = '}'));
    Inc(K);
  End;
  If Mode = MTPL Then LexJs := ST_TPL Or (MinI(Lvl, 3) Shl 3)
  Else If Lvl > 0 Then LexJs := ST_HOLE Or (MinI(Lvl, 3) Shl 3) Or (MinI(BD[Lvl], 7) Shl 5)
  Else LexJs := ST_NORMAL;
End;

{ JSON (et JSONC : commentaires) }
Function LexJson(Const S : String; St : LongInt) : LongInt;
Var K, N, J, P : LongInt; Ch : Char; Wd : String;
Begin
  N := Length(S);
  K := 1;
  If (St And 7) = ST_CMT Then
  Begin
    J := Pos('*/', S);
    If J = 0 Then
    Begin
      SetC(1, N, TK_CMT);
      LexJson := ST_CMT;
      Exit;
    End;
    SetC(1, J + 1, TK_CMT);
    K := J + 2;
  End;
  While K <= N Do
  Begin
    Ch := S[K];
    If Ch = '"' Then
    Begin
      J := LexQuote(S, K);
      { clef : chaine suivie de ":" }
      P := J;
      While (P <= N) And (S[P] = ' ') Do Inc(P);
      If (P <= N) And (S[P] = ':') Then SetC(K, J - 1, TK_KEY);
      K := J;
      Continue;
    End;
    If (Ch = '/') And (K < N) And (S[K + 1] = '/') Then
    Begin
      SetC(K, N, TK_CMT);
      Break;
    End;
    If (Ch = '/') And (K < N) And (S[K + 1] = '*') Then
    Begin
      J := PosFrom('*/', S, K + 2);
      If J = 0 Then
      Begin
        SetC(K, N, TK_CMT);
        LexJson := ST_CMT;
        Exit;
      End;
      SetC(K, J + 1, TK_CMT);
      K := J + 2;
      Continue;
    End;
    If IsDigit(Ch) Or ((Ch = '-') And (K < N) And IsDigit(S[K + 1])) Then
    Begin
      If Ch = '-' Then
      Begin
        SetC(K, K, TK_NUM);
        Inc(K);
      End;
      K := LexNumber(S, K);
      Continue;
    End;
    If IsLetter(Ch) Then
    Begin
      J := K;
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      Wd := Copy(S, K, J - K);
      If (Wd = 'true') Or (Wd = 'false') Or (Wd = 'null') Then SetC(K, J - 1, TK_KW);
      K := J;
      Continue;
    End;
    Inc(K);
  End;
  LexJson := ST_NORMAL;
End;

{ Markdown }
Function LexMd(Const S : String; St : LongInt) : LongInt;
Var K, N, J, I, Q : LongInt; T : String;
Begin
  N := Length(S);
  I := IndentOf(S);
  T := Copy(S, I + 1, 3);
  If (St And 7) = ST_FENCE Then
  Begin
    If (T = '```') Or (T = '~~~') Then
    Begin
      SetC(1, N, TK_DOC);
      LexMd := ST_NORMAL;
    End
    Else
    Begin
      SetC(1, N, TK_CODE);
      LexMd := ST_FENCE;
    End;
    Exit;
  End;
  LexMd := ST_NORMAL;
  If (T = '```') Or (T = '~~~') Then
  Begin
    SetC(1, N, TK_DOC);
    LexMd := ST_FENCE;
    Exit;
  End;
  If N = 0 Then Exit;
  If (I < N) And (S[I + 1] = '#') Then
  Begin
    SetC(1, N, TK_HEAD);
    Exit;
  End;
  If (I < N) And (S[I + 1] = '>') Then
  Begin
    SetC(1, N, TK_CMT);
    Exit;
  End;
  If I >= 4 Then
  Begin
    SetC(1, N, TK_CODE);
    Exit;
  End;
  If (Trim(S) = '---') Or (Trim(S) = '***') Or (Trim(S) = '___') Then
  Begin
    SetC(1, N, TK_DOC);
    Exit;
  End;
  K := I + 1;
  { puce de liste : - * + ou 1. }
  If (K < N) And (Pos(S[K], '-*+') > 0) And (S[K + 1] = ' ') Then
  Begin
    SetC(K, K, TK_NUM);
    K := K + 2;
  End
  Else
  Begin
    J := K;
    While (J <= N) And IsDigit(S[J]) Do Inc(J);
    If (J > K) And (J < N) And ((S[J] = '.') Or (S[J] = ')')) And (S[J + 1] = ' ') Then
    Begin
      SetC(K, J, TK_NUM);
      K := J + 2;
    End;
  End;
  While K <= N Do
  Begin
    If S[K] = '`' Then
    Begin
      J := PosFrom('`', S, K + 1);
      If J = 0 Then J := N;
      SetC(K, J, TK_CODE);
      K := J + 1;
      Continue;
    End;
    If (K < N) And (((S[K] = '*') And (S[K + 1] = '*')) Or ((S[K] = '_') And (S[K + 1] = '_'))) Then
    Begin
      J := PosFrom(Copy(S, K, 2), S, K + 2);
      If J > 0 Then
      Begin
        SetC(K, J + 1, TK_KW);
        K := J + 2;
        Continue;
      End;
    End;
    If S[K] = '[' Then
    Begin
      J := PosFrom('](', S, K + 1);
      Q := 0;
      If J > 0 Then Q := PosFrom(')', S, J + 2);
      If (J > 0) And (Q > 0) Then
      Begin
        SetC(K, J, TK_LINK);
        SetC(J + 1, Q, TK_DOC);
        K := Q + 1;
        Continue;
      End;
    End;
    If (S[K] = '<') And (Copy(S, K, 4) = '<!--') Then
    Begin
      J := PosFrom('-->', S, K + 4);
      If J = 0 Then J := N Else J := J + 2;
      SetC(K, J, TK_CMT);
      K := J + 1;
      Continue;
    End;
    If (S[K] = '<') And ((Copy(S, K, 5) = '<http') Or (Copy(S, K, 5) = '<mail')) Then
    Begin
      J := PosFrom('>', S, K + 1);
      If J > 0 Then
      Begin
        SetC(K, J, TK_LINK);
        K := J + 1;
        Continue;
      End;
    End;
    Inc(K);
  End;
End;

Function LexLine(Const S : String; St : LongInt; Paint : Boolean) : LongInt;
Var K : LongInt;
Begin
  LexPaint := Paint;
  If Paint Then For K := 1 To Length(S) Do Col[K] := TK_TEXT;
  Case LexLang Of
    LG_JS, LG_TS : LexLine := LexJs(S, St);
    LG_JSON : LexLine := LexJson(S, St);
    LG_MD : LexLine := LexMd(S, St);
  Else
    LexLine := ST_NORMAL;
  End;
End;

{ langage d'apres l'extension }
Function LangOf(N : String) : LongInt;
Var E : String;
Begin
  E := ExtOf(N);
  If (E = '.JS') Or (E = '.MJS') Or (E = '.CJS') Or (E = '.JSX') Then LangOf := LG_JS
  Else If (E = '.TS') Or (E = '.MTS') Or (E = '.CTS') Or (E = '.TSX') Then LangOf := LG_TS
  Else If (E = '.JSON') Or (E = '.JSO') Or (E = '.JSONC') Or (UpStr(NameOf(N)) = '.NPMRC') Or
          (UpStr(NameOf(N)) = '.ESLINTRC') Or (UpStr(NameOf(N)) = '.PRETTIERRC') Then LangOf := LG_JSON
  Else If (E = '.MD') Or (E = '.MARKDOWN') Then LangOf := LG_MD
  Else If E = '' Then LangOf := LG_TEXT
  Else If (E = '.TXT') Or (E = '.CMD') Or (E = '.BAT') Or (E = '.LOG') Or (E = '.INI') Or (E = '.YML') Or
          (E = '.YAML') Or (E = '.HTML') Or (E = '.HTM') Or (E = '.CSS') Or (E = '.ENV') Then LangOf := LG_TEXT
  Else LangOf := LG_JS;
End;

Function LangName(L : LongInt) : String;
Begin
  Case L Of
    LG_JS : LangName := 'JavaScript';
    LG_TS : LangName := 'TypeScript';
    LG_JSON : LangName := 'JSON';
    LG_MD : LangName := 'Markdown';
  Else
    LangName := 'Texte';
  End;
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
  If Wins[W].Caption <> '' Then
  Begin
    LexPaint := True;
    SetC(1, LineLen(W, I), TK_TEXT);
    Exit;
  End;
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

Function IsList(W : LongInt) : Boolean;
Begin
  IsList := (Wins[W].Kind = WK_TREE) Or (Wins[W].Kind = WK_SCRIPTS) Or (Wins[W].Kind = WK_DEPS);
End;

{ la fenetre a-t-elle une rangee de boutons sous son titre ? }
Function HasStrip(W : LongInt) : Boolean;
Begin
  HasStrip := Wins[W].Kind <> WK_EDIT;
End;

{ en-tete de colonnes d'une liste ('' : aucun) }
Function ListHdr(W : LongInt) : String;
Begin
  Case Wins[W].Kind Of
    WK_SCRIPTS : ListHdr := ' Script              Commande';
    WK_DEPS : ListHdr := Acc(' Paquet                    Demand^ee     Install^ee    Type');
  Else
    ListHdr := '';
  End;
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
  If Wins[W].Kind = WK_OUT Then Y2 := Y2 - INH;
End;

{ largeur des numeros de ligne }
Function GutW(W : LongInt) : LongInt;
Begin
  If ShowLines And (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') Then GutW := GUTC * CHW Else GutW := 0;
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
    WK_OUT : ContentLines := OutN;
    WK_TREE : ContentLines := TrN;
    WK_SCRIPTS : ContentLines := ScN;
    WK_DEPS : ContentLines := DpN;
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

Var RunBusy : Boolean;                 { programme en cours (voir RunStart) }
    RunLabel : String;                 { commande en cours (barre d'etat, titre de Sortie) }

{ nom affiche d'une fenetre, sans la marque de modification }
{ extension d'un source sans nom (choisie par le modele : .mjs...) }
Var UntExtA : Array[0..MAXWIN - 1] Of String[8];

Function UntExt(W : LongInt) : String;
Begin
  If UntExtA[W] <> '' Then UntExt := UntExtA[W]
  Else If Wins[W].Lang = LG_JSON Then UntExt := '.json'
  Else If Wins[W].Lang = LG_MD Then UntExt := '.md'
  Else If Wins[W].Lang = LG_JS Then UntExt := '.js'
  Else UntExt := '.ts';
End;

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
      If ProjDir <> '' Then T := 'Projet - ' + ProjDir Else T := 'Projet';
    WK_SCRIPTS : T := 'Scripts npm';
    WK_DEPS : T := Acc('D^ependances');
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
{ Positions de fichier dans la sortie (piles d'erreur)                  }
{ ==================================================================== }
{ Reconnait les messages de tsc "NOM.TS(6,7)" (relatifs ou complets),
  "C:\DIR\APP.JS:12:5", "C:/dir/app.js:12", "file:///C:/dir/
  app.js:12:5" et les memes entre parentheses ; rend l'indice du debut
  (0 : aucune a partir de K), la fin (dernier caractere), le chemin, la
  ligne et la colonne (0 si absente). }
Function IsPathCh(C : Char) : Boolean;
Begin
  IsPathCh := IsIdCh(C) Or (C = '.') Or (C = '-') Or (C = '\') Or (C = '/') Or (C = ':');
End;

{ message de tsc : "NOM.TS(6,7): error TS2322: ..." (chemin relatif au
  dossier de la compilation, ou complet) ; rend la fin (parenthese
  fermante) ou 0 }
Function TscLoc(Const S : String; I : LongInt; Var Fi : String; Var Ln, Cl : LongInt) : LongInt;
Var J, N, V, W : LongInt; P, X : String;
Begin
  TscLoc := 0;
  N := Length(S);
  J := I;
  While (J <= N) And IsPathCh(S[J]) Do Inc(J);
  If (J = I) Or (J >= N) Or (S[J] <> '(') Or Not IsDigit(S[J + 1]) Then Exit;
  P := Copy(S, I, J - I);
  X := ExtOf(P);
  If (X <> '.TS') And (X <> '.TSX') And (X <> '.MTS') And (X <> '.CTS') And (X <> '.JS') And (X <> '.JSON') Then Exit;
  Inc(J);
  V := 0;
  While (J <= N) And IsDigit(S[J]) Do
  Begin
    If V < 1000000 Then V := V * 10 + Ord(S[J]) - 48;
    Inc(J);
  End;
  If (J >= N) Or (S[J] <> ',') Or Not IsDigit(S[J + 1]) Then Exit;
  Inc(J);
  W := 0;
  While (J <= N) And IsDigit(S[J]) Do
  Begin
    If W < 10000 Then W := W * 10 + Ord(S[J]) - 48;
    Inc(J);
  End;
  If (J > N) Or (S[J] <> ')') Then Exit;
  For N := 1 To Length(P) Do If P[N] = '/' Then P[N] := '\';
  Fi := P; Ln := V; Cl := W;
  TscLoc := J;
End;

Function FindLoc(Const S : String; K : LongInt; Var E : LongInt; Var Fi : String; Var Ln, Cl : LongInt) : LongInt;
Var I, J, B, N, V : LongInt; P : String;
Begin
  FindLoc := 0;
  N := Length(S);
  I := K;
  While I <= N - 3 Do
  Begin
    B := I;
    If IsPathCh(S[I]) And ((I = 1) Or Not IsPathCh(S[I - 1])) Then
    Begin
      J := TscLoc(S, I, Fi, Ln, Cl);
      If J > 0 Then
      Begin
        E := J;
        FindLoc := I;
        Exit;
      End;
    End;
    If (LowStr(Copy(S, I, 8)) = 'file:///') And (I + 10 <= N) Then I := I + 8;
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
        { %20 des adresses file:// }
        V := Pos('%20', P);
        While V > 0 Do
        Begin
          P := Copy(P, 1, V - 1) + ' ' + Copy(P, V + 3, 255);
          V := Pos('%20', P);
        End;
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
{ Icones de 16 x 16 (barre d'outils, explorateur de projet) dessinees   }
{ une fois dans une image de 8 bits par point, recopiees par            }
{ GpiDrawBits                                                           }
{ ==================================================================== }

Const
  NICON = 22;
  IC_TFOLDER = 15; IC_TFOLDOPEN = 16; IC_TJS = 17; IC_TJSON = 18; IC_TMD = 19; IC_TFILE = 20;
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
    { 10 Executer le projet : hexagone vert et triangle }
    '................', '......kkkk......', '....kknnnnkk....', '...knnnnnnnnk...',
    '..knnwnnnnnnnk..', '..knnwwnnnnnnk..', '.knnnwwwnnnnnnk.', '.knnnwwwwnnnnnk.',
    '.knnnwwwwwnnnnk.', '.knnnwwwwnnnnnk.', '..knnwwwnnnnnk..', '..knnwwnnnnnnk..',
    '...knwnnnnnnk...', '....kknnnnkk....', '......kkkk......', '................',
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
    { 13 Tests : coche verte }
    '................', '................', '.............nn.', '............nGn.',
    '...........nGn..', '..........nGn...', '..n......nGn....', '.nGn....nGn.....',
    '..nGn..nGn......', '...nGnnGn.......', '....nGGn........', '.....nn.........',
    '................', '.kkkkkkkkkkkkkk.', '.kkkkkkkkkkkkkk.', '................',
    { 14 Paquets npm : boite }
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
    { 17 Fichier JavaScript }
    '................', '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....',
    '..kwwwwwwkkkk...', '..kwwwwwwwwwk...', '..kyyyyyyyyyk...', '..kyykkykkkyk...',
    '..kyyykykyyyk...', '..kyyykykkkyk...', '..kykykyyykyk...', '..kykkkykkkyk...',
    '..kyyyyyyyyyk...', '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................',
    { 18 Fichier JSON }
    '................', '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....',
    '..kwwwwwwkkkk...', '..kwwwwwwwwwk...', '..kwwnwwwnwwk...', '..kwnwwwwwnwk...',
    '..kwnwwwwwnwk...', '..knwwwwwwwnk...', '..kwnwwwwwnwk...', '..kwnwwwwwnwk...',
    '..kwwnwwwnwwk...', '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................',
    { 19 Fichier Markdown }
    '................', '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....',
    '..kwwwwwwkkkk...', '..kwwwwwwwwwk...', '..kwbbbbbbwwk...', '..kwwwwwwwwwk...',
    '..kwggggggwwk...', '..kwggggwwwwk...', '..kwwwwwwwwwk...', '..kwggggggwwk...',
    '..kwgggggwwwk...', '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................',
    { 20 Autre fichier }
    '................', '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....',
    '..kwwwwwwkkkk...', '..kwwwwwwwwwk...', '..kwggggggwwk...', '..kwwwwwwwwwk...',
    '..kwggggggwwk...', '..kwwwwwwwwwk...', '..kwggggggwwk...', '..kwwwwwwwwwk...',
    '..kwgggwwwwwk...', '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................',
    { 21 Compiler (tsc) : carre bleu, lettres TS }
    '................', '.bbbbbbbbbbbbbb.', '.bBBBBBBBBBBBBb.', '.bBBBBBBBBBBBBb.',
    '.bBBBBBBBBBBBBb.', '.bBwwwwwBwwwwBb.', '.bBBBwBBBwBBBBb.', '.bBBBwBBBwBBBBb.',
    '.bBBBwBBBwwwwBb.', '.bBBBwBBBBBBwBb.', '.bBBBwBBBBBBwBb.', '.bBBBwBBBwwwwBb.',
    '.bBBBBBBBBBBBBb.', '.bBBBBBBBBBBBBb.', '.bbbbbbbbbbbbbb.', '................');
  { barre d'outils : commande (0 : separateur) et icone }
  NTB = 19;
  TbCmd : Array[0..NTB - 1] Of LongInt = (CM_NEW, CM_OPEN, CM_SAVE, 0, CM_CUT, CM_COPY, CM_PASTE, 0,
    CM_UNDO, CM_REDO, CM_FIND, 0, CM_TSC, CM_TSCRUN, CM_TSCPROJ, CM_STOP, 0, CM_NPMINSTALL, CM_VOUT);
  TbIco : Array[0..NTB - 1] Of LongInt = (0, 1, 2, -1, 3, 4, 5, -1, 6, 7, 8, -1, 21, 9, 10, 11, -1, 14, 12);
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

{ icone d'un element de l'explorateur de projet }
Function TreeIcon(I : LongInt) : LongInt;
Var E : String;
Begin
  If TrDir[I] Then
  Begin
    If TrOpen[I] Then TreeIcon := IC_TFOLDOPEN Else TreeIcon := IC_TFOLDER;
    Exit;
  End;
  E := UpStr(ExtOf(TrName[I]));
  If (E = '.JS') Or (E = '.MJS') Or (E = '.CJS') Or (E = '.TS') Or (E = '.MTS') Or (E = '.JSX') Then TreeIcon := IC_TJS
  Else If (E = '.JSON') Or (E = '.JSO') Then TreeIcon := IC_TJSON
  Else If (E = '.MD') Or (E = '.MARKDOWN') Then TreeIcon := IC_TMD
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
Procedure PaintLine(Hps, W, I, X1, Y, X2 : LongInt; Active : Boolean);
Var S, Run : String; K, C0, Fg, Bg, Fg0, Bg0, X, NC, Lc, G, Mk, MC, E, PBg : LongInt;
  Sel : Boolean;
Begin
  G := GutW(W);
  PBg := ThemeBg[Theme];
  If Wins[W].Caption <> '' Then PBg := CLR_WHITE;
  FillR(Hps, X1 + G, Y, X2, Y + CHH, PBg);
  Mk := 0; MC := 0;
  If (Wins[W].ErrLine > 0) And (I = Wins[W].ErrLine - 1) Then
  Begin
    Mk := 1;
    MC := Wins[W].ErrCol;
  End;
  { numeros de ligne (ligne en erreur : fond rouge) }
  If G > 0 Then
  Begin
    Fg := CLR_DARKGRAY; Bg := CLR_PALEGRAY;
    If Theme = 1 Then Bg := CLR_WHITE;
    If Mk = 1 Then Begin Fg := CLR_WHITE; Bg := CLR_RED; End;
    FillR(Hps, X1, Y, X1 + G, Y + CHH, Bg);
    If I < Wins[W].NLines Then
    Begin
      S := IStr(I + 1);
      TextAt(Hps, X1 + G - CHW - Length(S) * CHW, Y, X1 + G, S, Fg, Bg);
    End;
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
  If RunBusy And (I = OutRow) And (OutCol >= Lc) And (OutCol < Lc + NC) Then
  Begin
    X := X1 + 4 + (OutCol - Lc) * CHW;
    FillR(Hps, X, Y + CHH - 3, X + CHW, Y + CHH - 1, CLR_DARKGRAY);
  End;
End;

{ une rangee d'une liste (explorateur, scripts, dependances) }
Procedure PaintListRow(Hps, W, I, X1, Y, X2 : LongInt; Active : Boolean);
Var Fg, Bg, X, Lc : LongInt; S : String;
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
        If TrLevel[I] = 0 Then S := S + '  (' + PkgName + ')';
        FillR(Hps, MaxI(X1, X - 2), Y, MinI(X2, X + Length(S) * CHW + 2), Y + CHH, Bg);
        If X >= X1 Then TextAt(Hps, X, Y, X2, S, Fg, Bg);
      End;
    WK_SCRIPTS :
      Begin
        S := ' ' + ScName[I];
        While Length(S) < 20 Do S := S + ' ';
        S := S + ' ' + ScCmd[I];
        S := Copy(S, Lc + 1, 255);
        FillR(Hps, X1, Y, X2, Y + CHH, Bg);
        TextAt(Hps, X1 + 2, Y, X2, S, Fg, Bg);
      End;
    WK_DEPS :
      Begin
        S := ' ' + DpName[I];
        While Length(S) < 26 Do S := S + ' ';
        S := S + ' ' + DpVer[I];
        While Length(S) < 40 Do S := S + ' ';
        If DpInst[I] = '' Then S := S + ' -' Else S := S + ' ' + DpInst[I];
        While Length(S) < 54 Do S := S + ' ';
        If DpDev[I] Then S := S + ' dev' Else S := S + ' prod';
        S := Copy(S, Lc + 1, 255);
        If (Fg = CLR_BLACK) And (DpInst[I] = '') Then Fg := CLR_DARKRED;
        FillR(Hps, X1, Y, X2, Y + CHH, Bg);
        TextAt(Hps, X1 + 2, Y, X2, S, Fg, Bg);
      End;
  End;
End;

{ boutons de la rangee sous le titre d'une fenetre de liste ou de Sortie }
Function StripCount(W : LongInt) : LongInt;
Begin
  Case Wins[W].Kind Of
    WK_OUT : StripCount := 4;
    WK_TREE : StripCount := 4;
    WK_SCRIPTS : StripCount := 3;
    WK_DEPS : StripCount := 4;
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
    WK_TREE :
      Case K Of
        0 : Begin Lbl := 'Ouvrir'; Cmd := CM_TREEOPEN; End;
        1 : Begin Lbl := 'Actualiser'; Cmd := CM_TREEREF; End;
        2 : Begin Lbl := 'package.json'; Cmd := CM_PKGBOOK; End;
        3 : Begin Lbl := 'node_modules'; Cmd := CM_TREENM; End;
      End;
    WK_SCRIPTS :
      Case K Of
        0 : Begin Lbl := Acc('Ex^ecuter'); Cmd := CM_SCRRUN; End;
        1 : Begin Lbl := 'Actualiser'; Cmd := CM_PREFRESH; End;
        2 : Begin Lbl := 'package.json'; Cmd := CM_PKGBOOK; End;
      End;
    WK_DEPS :
      Case K Of
        0 : Begin Lbl := 'Ajouter...'; Cmd := CM_DEPADD; End;
        1 : Begin Lbl := 'Retirer'; Cmd := CM_DEPDEL; End;
        2 : Begin Lbl := Acc('Mettre ^a jour'); Cmd := CM_DEPUPD; End;
        3 : Begin Lbl := Acc('V^erifier'); Cmd := CM_NPMOUTDATED; End;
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
    CM_STOP : StripEnabled := RunBusy;
    CM_OUTCOPY : StripEnabled := OutSelA >= 0;
    CM_OUTCLR, CM_OUTCOPYALL : StripEnabled := OutN > 0;
    CM_TREEOPEN : StripEnabled := TrN > 0;
    CM_PKGBOOK, CM_PREFRESH, CM_TREEREF : StripEnabled := ProjDir <> '';
    CM_SCRRUN : StripEnabled := (ScN > 0) And Not RunBusy;
    CM_DEPADD, CM_NPMOUTDATED : StripEnabled := (ProjDir <> '') And Not RunBusy;
    CM_DEPDEL, CM_DEPUPD : StripEnabled := (DpN > 0) And Not RunBusy;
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
    If (Cmd = CM_TREENM) And ShowNM Then
    Begin
      Bevel(Hps, BX1, BY1, BX2, BY2, False);
      Fg := CLR_DARKBLUE;
    End;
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
  L := Acc('Entr^ee :');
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
    If RunBusy Then L := Acc('(ligne envoy^ee au programme par Entr^ee)')
    Else L := Acc('(commande : tsc, node, npm, dir... puis Entr^ee)');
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
      WK_OUT : PaintOutLine(Hps, W, I, X1, Y1 + K * CHH, X2, Active);
    Else
      PaintListRow(Hps, W, I, X1, Y1 + K * CHH, X2, Active);
    End;
  End;
  { liste vide : explication }
  If (ContentLines(W) = 0) And (Wins[W].Kind <> WK_EDIT) Then
  Begin
    Case Wins[W].Kind Of
      WK_OUT : S := Acc('La sortie des programmes (node, npm, npx) s''affiche ici.');
      WK_TREE : S := Acc('Aucun projet : Projet, Ouvrir un dossier...');
      WK_SCRIPTS : S := Acc('Aucun script dans package.json.');
      WK_DEPS : S := Acc('Aucune d^ependance dans package.json.');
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
  Else If Wins[W].Kind = WK_OUT Then WideCols := OUTLEN + 1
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
  { Sortie qui suit la fin : derniere ligne en bas (apres une taille) }
  If (Wins[W].Kind = WK_OUT) And OutFollow Then Wins[W].TopL := MaxI(0, OutN - Rows(W));
  PaintFrame(Hps, W, Active);
  If HasStrip(W) Then PaintStrip(Hps, W);
  PaintText(Hps, W, Active);
  PaintScrollBars(Hps, W);
  If Wins[W].Kind = WK_OUT Then PaintInput(Hps, W, Active);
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

{ cible de la compilation (Compiler, Cible) }
Function TargetName(T : LongInt) : String;
Begin
  Case T Of
    TG_ES5 : TargetName := 'JavaScript ES5';
    TG_ES2015 : TargetName := 'JavaScript ES2015';
    TG_ES2020 : TargetName := 'JavaScript ES2020';
    TG_ESNEXT : TargetName := 'JavaScript ESNext';
    TG_OS2 : TargetName := 'OS/2 (LX)';
    TG_WIN : TargetName := 'Windows (PE)';
  Else
    TargetName := 'DOS (MZ)';
  End;
End;

{ option de tsc de la cible }
Function TargetOpt(T : LongInt) : String;
Begin
  Case T Of
    TG_ES5 : TargetOpt := '--target es5';
    TG_ES2015 : TargetOpt := '--target es2015';
    TG_ES2020 : TargetOpt := '--target es2020';
    TG_ESNEXT : TargetOpt := '--target esnext';
    TG_OS2 : TargetOpt := '--platform os2';
    TG_WIN : TargetOpt := '--platform win';
  Else
    TargetOpt := '--platform dos';
  End;
End;

{ nom court (barre d'outils) }
Function TargetShort(T : LongInt) : String;
Begin
  Case T Of
    TG_ES5 : TargetShort := 'JS ES5';
    TG_ES2015 : TargetShort := 'JS ES2015';
    TG_ES2020 : TargetShort := 'JS ES2020';
    TG_ESNEXT : TargetShort := 'JS ESNext';
    TG_OS2 : TargetShort := 'OS/2';
    TG_WIN : TargetShort := 'Windows';
  Else
    TargetShort := 'DOS';
  End;
End;

Function TargetMenu(T : LongInt) : String;
Begin
  Case T Of
    TG_ES5 : TargetMenu := 'JavaScript ES~5';
    TG_ES2015 : TargetMenu := 'JavaScript ES~2015';
    TG_ES2020 : TargetMenu := 'JavaScript ES20~20';
    TG_ESNEXT : TargetMenu := 'JavaScript ES~Next';
    TG_OS2 : TargetMenu := Acc('Ex^ecutable ~OS/2 (LX)');
    TG_WIN : TargetMenu := Acc('Ex^ecutable ~Windows (PE console)');
  Else
    TargetMenu := Acc('Ex^ecutable ~DOS (MZ)');
  End;
End;

Function TbHint(K : LongInt) : String;
Begin
  Case TbCmd[K] Of
    CM_NEW : TbHint := 'Nouveau fichier TypeScript (Ctrl+N)';
    CM_TSC : TbHint := 'Compiler : tsc fichier.ts (F9)';
    CM_TSCRUN : TbHint := Acc('Compiler et ex^ecuter (Ctrl+F9)');
    CM_TSCPROJ : TbHint := 'Compiler le projet : tsc -p . (Maj+F9)';
    CM_OPEN : TbHint := 'Ouvrir un fichier (Ctrl+O)';
    CM_SAVE : TbHint := 'Enregistrer (Ctrl+S)';
    CM_CUT : TbHint := Acc('Couper la s^election (Ctrl+X)');
    CM_COPY : TbHint := Acc('Copier la s^election (Ctrl+C)');
    CM_PASTE : TbHint := 'Coller (Ctrl+V)';
    CM_UNDO : TbHint := 'Annuler (Ctrl+Z)';
    CM_REDO : TbHint := Acc('R^etablir (Ctrl+Y)');
    CM_FIND : TbHint := 'Rechercher (Ctrl+F)';
    CM_RUNFILE : TbHint := Acc('Ex^ecuter le fichier : node fichier.js (F5)');
    CM_RUNPROJ : TbHint := Acc('Ex^ecuter le projet : npm start (Ctrl+F5)');
    CM_TESTS : TbHint := 'Lancer les tests : npm test (Ctrl+T)';
    CM_STOP : TbHint := Acc('Arr^xter le programme (Maj+F5)');
    CM_NPMINSTALL : TbHint := Acc('Installer les d^ependances : npm install');
    CM_VOUT : TbHint := Acc('Fen^xtre Sortie (F12)');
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
    If (TbCmd[K] = CM_STOP) And Not RunBusy Then
      FillR(Hps, X + 8, 10, X + 16, 3 + TbBtnH - 7, CLR_DARKGRAY)
    Else DrawIcon(Hps, I, X + 4, 6);
  End;
  { projet et cible a droite de la barre }
  S := 'Cible : ' + TargetShort(TsTarget);
  If ProjDir <> '' Then
  Begin
    If PkgName <> '' Then S := PkgName Else S := NameOf(Copy(ProjDir, 1, Length(ProjDir) - 1));
    If PkgVer <> '' Then S := S + '@' + PkgVer;
    S := S + ' - ' + TargetShort(TsTarget);
  End;
  Begin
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
  Else S := Acc('F5 Ex^ecuter  Ctrl+F5 npm start  F1 Aide');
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
      TextCenter(Hps, 0, WorkTop, CW, WorkH - 20, Acc('Projet, Nouveau projet... ou Ouvrir un dossier...'),
                 CLR_PALEGRAY, CLR_DARKGRAY);
      TextCenter(Hps, 0, WorkTop + 20, CW, WorkH, 'Fichier, Nouveau (Ctrl+N) ou Ouvrir (Ctrl+O) : un source JavaScript',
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

{ titre de la fenetre principale : "TypeScript Developer - APP.JS [projet]" }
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
    If PkgName <> '' Then T := T + ' [' + PkgName + ']'
    Else T := T + ' [' + NameOf(Copy(ProjDir, 1, Length(ProjDir) - 1)) + ']';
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
Procedure EditArea(Var AX, AY, AW, AH : LongInt);
Begin
  AX := 0; AY := 0; AW := CW; AH := AreaH;
  If WinOpen(TreeWin) And Not Wins[TreeWin].Max And (Wins[TreeWin].X < 8) And (Wins[TreeWin].W < CW Div 2) Then
    AX := Wins[TreeWin].X + Wins[TreeWin].W;
  If WinOpen(OutWin) And Not Wins[OutWin].Max And (Wins[OutWin].Y > AreaH Div 3) Then
    AH := Wins[OutWin].Y;
  AW := CW - AX;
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
  Wins[W].Lang := LG_JS;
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

{ document vide sans nom (JavaScript) }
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
  Wins[W].Lang := LG_TS;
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
  (LF par defaut, comme Node.js et npm ; CR LF si le fichier en avait). }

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
    { espaces de fin de ligne retires, sauf en Markdown (saut de ligne) }
    If Wins[W].Lang <> LG_MD Then S := TrimR(S);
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
  If Not HasExt(N) And Not FileExists(N) Then N := N + '.js';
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
  If W = ScrWin Then ScrWin := -1;
  If W = DepWin Then DepWin := -1;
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

{ ranger les fenetres d'outils : explorateur (et Scripts, Dependances)
  a gauche, Sortie en bas sur toute la largeur }
Procedure DockTools;
Var LW, OH, AX, AY, AW, AH, PW, PH : LongInt;
Begin
  LW := MinI(184, CW Div 3);
  OH := MaxI(150, AreaH * 4 Div 10);
  If WinOpen(OutWin) Then
  Begin
    Wins[OutWin].Max := False;
    Wins[OutWin].X := 0; Wins[OutWin].W := CW;
    Wins[OutWin].H := OH;
    Wins[OutWin].Y := AreaH - OH;
  End
  Else OH := 0;
  If WinOpen(TreeWin) Then
  Begin
    Wins[TreeWin].Max := False;
    Wins[TreeWin].X := 0; Wins[TreeWin].W := LW;
    Wins[TreeWin].Y := 0; Wins[TreeWin].H := AreaH - OH;
  End;
  { Scripts npm et Dependances : panneaux dans la zone des sources (a
    droite et en bas), au-dessus des sources tant qu'ils sont devant }
  EditArea(AX, AY, AW, AH);
  If WinOpen(ScrWin) Then
  Begin
    PW := MinI(AW, 360); PH := MinI(AH, 190);
    Wins[ScrWin].Max := False;
    Wins[ScrWin].X := AX + AW - PW; Wins[ScrWin].W := PW;
    Wins[ScrWin].Y := AY; Wins[ScrWin].H := PH;
  End;
  If WinOpen(DepWin) Then
  Begin
    PW := AW; PH := MinI(AH, 190);
    Wins[DepWin].Max := False;
    Wins[DepWin].X := AX; Wins[DepWin].W := PW;
    Wins[DepWin].Y := AY + AH - PH; Wins[DepWin].H := PH;
  End;
End;

{ Mosaique : explorateur et Sortie ranges, sources (et panneaux Scripts
  npm, Dependances) en grille dans la place restante }
Procedure Tile;
Var K, N, C, R, I, Wd, Ht, W, AX, AY, AW, AH : LongInt;
Begin
  If NZ = 0 Then Exit;
  DockTools;
  EditArea(AX, AY, AW, AH);
  N := 0;
  For K := 0 To NZ - 1 Do
    If Wins[ZOrd[K]].Kind In [WK_EDIT, WK_SCRIPTS, WK_DEPS] Then Inc(N);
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
    If Wins[W].Kind In [WK_EDIT, WK_SCRIPTS, WK_DEPS] Then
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

{ fenetres d'outils uniques : ouvrir (ou activer) }
Function ToolWin(Var V : LongInt; Kind : LongInt) : LongInt;
Begin
  If Not WinOpen(V) Then
  Begin
    V := NewWin(Kind);
    If V >= 0 Then
    Begin
      DockTools;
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

{ retrait de la ligne de l'accolade ouvrante qui correspond a une accolade fermante
  tapee en debut de ligne L (-1 : introuvable) }
Function OpenBraceIndent(W, L : LongInt) : LongInt;
Var D, K, J, N : LongInt; S : String;
Begin
  OpenBraceIndent := -1;
  D := 1;
  K := L - 1;
  N := 0;
  While (K >= 0) And (N < 2000) Do
  Begin
    S := GetLine(W, K);
    ColorLine(W, K);
    For J := Length(S) DownTo 1 Do
      If Col[J] = TK_TEXT Then
      Begin
        If S[J] = '}' Then Inc(D)
        Else If S[J] = '{' Then
        Begin
          Dec(D);
          If D = 0 Then
          Begin
            OpenBraceIndent := IndentOf(S);
            Exit;
          End;
        End;
      End;
    Dec(K);
    Inc(N);
  End;
End;

Procedure TypeChar(W : LongInt; C : Char);
Var S : String; I : LongInt;
Begin
  If DeleteSel(W) Then ;
  If Wins[W].CX >= MAXLEN Then Exit;
  S := PadTo(GetLine(W, Wins[W].CY), Wins[W].CX);
  { "}" en debut de ligne : aligner sur la ligne de "{" }
  If (C = '}') And (Trim(Copy(S, 1, Wins[W].CX)) = '') Then
  Begin
    I := OpenBraceIndent(W, Wins[W].CY);
    If (I >= 0) And (I <> Wins[W].CX) Then
    Begin
      S := Spaces(I) + Copy(S, Wins[W].CX + 1, 255);
      Wins[W].CX := I;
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
  une accolade ouvrante un niveau de plus ; entre deux accolades, la
  fermante descend d'une ligne de plus }
Procedure NewLine(W : LongInt);
Var S, Before, After : String; K : LongInt;
Begin
  If DeleteSel(W) Then ;
  S := GetLine(W, Wins[W].CY);
  Before := TrimR(Copy(S, 1, Wins[W].CX));
  After := Trim(Copy(S, Wins[W].CX + 1, 255));
  K := IndentOf(S);
  If K > Wins[W].CX Then K := Wins[W].CX;
  If (Before <> '') And (Pos(Before[Length(Before)], '{[(') > 0) And (Wins[W].Lang <> LG_TEXT) And (Wins[W].Lang <> LG_MD) Then
  Begin
    If (After <> '') And (Pos(After[1], '}])') > 0) Then
    Begin
      If Not DocIns(W, Wins[W].CY + 1, Spaces(K) + After) Then Exit;
      If Not DocIns(W, Wins[W].CY + 1, Spaces(K + TabSz)) Then Exit;
      SetLine(W, Wins[W].CY, Before);
      Inc(Wins[W].CY);
      Wins[W].CX := K + TabSz;
      ShowCursor(W);
      Exit;
    End;
    K := K + TabSz;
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

{ commenter ou decommenter les lignes selectionnees : "// " pour le
  JavaScript, "<!-- ... -->" pour le Markdown, rien pour le JSON (qui
  n'a pas de commentaires) ; les marques sont placees au retrait le plus
  petit des lignes non vides }
Procedure CommentBlock(W : LongInt; On : Boolean);
Var L1, L2, K, M, P : LongInt; S, T, A, B : String;
Begin
  If Wins[W].Lang = LG_JSON Then
  Begin
    StatusMsg := Acc('Le JSON n''a pas de commentaires');
    Exit;
  End;
  If Wins[W].Lang = LG_MD Then Begin A := '<!-- '; B := ' -->'; End
  Else Begin A := '// '; B := ''; End;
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

Var
  U8Need, U8Acc : LongInt;             { caractere UTF-8 en cours }
  EscSt : LongInt;                     { 0 texte, 1 apres ESC, 2 dans ESC [, 3 dans ESC ] }
  EscPar : String[60];
  RunRow0 : LongInt;                   { premiere ligne de sortie du programme en cours }
  RunSawErr : Boolean;                 { une ligne d'erreur a ete vue }
  RunErrText : String[120];
  RunLocFile : String;                 { premiere position de fichier vue (pile d'erreur) }
  LocDir : String;                     { dossier de la commande (positions relatives de tsc) }
  RunLocLine, RunLocCol : LongInt;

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

Var
  GitRun : Boolean;                    { le programme en cours est GIT.EXE (Telecharger un projet) }
  GitMsg : String;                     { premier message "fatal:" ou "error:" de GIT.EXE }

{ ligne terminee : piles d'erreur et messages d'erreur reconnus }
Procedure OutLineDone(I : LongInt);
Var S, Fi, T : String; E, Ln, Cl : LongInt; Err : Boolean;
Begin
  If Not RunBusy Or (I < RunRow0) Then Exit;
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
  If Not RunSawErr Then
  Begin
    E := Pos('Error:', T);
    Err := (E > 0) And (E < 40) And (Pos(' ', Copy(T, 1, E)) = 0);
    If (Copy(T, 1, 7) = 'Error [') Or (Copy(T, 1, 9) = 'npm ERR! ') Or (Copy(T, 1, 10) = 'npm error ') Then Err := True;
    { tsc : "NOM.TS(6,7): error TS2322: ..." ou "error TS5023: ..." }
    If (Pos(': error TS', T) > 0) Or (Copy(T, 1, 8) = 'error TS') Then Err := True;
    { bilans des tests (node --test) : "# fail 2", "i fail 2" }
    If ((Copy(T, 1, 7) = '# fail ') Or (Copy(T, 1, 7) = 'i fail ')) And (Copy(T, 8, 255) <> '0') Then Err := True;
    If Err Then
    Begin
      RunSawErr := True;
      RunErrText := Copy(T, 1, 120);
    End;
  End;
  If RunLocFile = '' Then
    If FindLoc(S, 1, E, Fi, Ln, Cl) > 0 Then
    Begin
      { chemin relatif (tsc) : dossier de la commande }
      If (Pos(':', Fi) = 0) And (Copy(Fi, 1, 1) <> '\') And (LocDir <> '') Then Fi := LocDir + Fi;
      { pas les modules internes de node ni node_modules }
      If (Pos('NODE_MODULES', UpStr(Fi)) = 0) And (Ln > 0) And FileExists(Fi) Then
      Begin
        RunLocFile := Fi; RunLocLine := Ln; RunLocCol := Cl;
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
      OutPutCh(Chr(N));
      Exit;
    End;
    U8Need := 0;
  End;
  If B >= $80 Then
  Begin
    If (B And $E0) = $C0 Then Begin U8Need := 1; U8Acc := B And $1F; End
    Else If (B And $F0) = $E0 Then Begin U8Need := 2; U8Acc := B And $0F; End
    Else If (B And $F8) = $F0 Then Begin U8Need := 3; U8Acc := B And $07; End
    Else OutPutCh(Chr(B));
    Exit;
  End;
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

  Le fil de lecture (ReadThread) ne fait que des copies d'octets : il lit
  le pseudo-terminal dans l'anneau RingMem (RINGSZ octets) et y envoie les
  octets de la file d'entree InQ. Le fil de PM vide l'anneau a la
  minuterie (OutFeed) : il n'attend jamais le programme. }

Var
  RingMem, RHead, RTail : LongInt;     { anneau : RHead ecrit par le fil, RTail lu par PM }
  InQ : Array[0..INSZ - 1] Of Byte;
  InHead, InTail : LongInt;            { file d'entree : InHead ecrit par PM, InTail par le fil }
  ThrPty, ThrSerial, ThrDone : LongInt;
  ThrTid : LongInt;
  ThrBuf : Array[0..16383] Of Byte;
  ThrDesc : Array[0..1] Of LongInt;
  ThrIn : Array[0..511] Of Byte;
  ThrInDesc : Array[0..1] Of LongInt;
  PtyH : LongInt;                      { pseudo-terminal du programme en cours (-1 : aucun) }
  RunSerial, RunKind : LongInt;
  RunDir, RunCmd, RunFile : String;    { repertoire, commande affichee, source (F5) }
  RunAfter : LongInt;                  { commande a enchainer (npm install apres npm init...) }
  ArgBuf : Array[0..1023] Of Byte;

Function ReadThread(P : LongInt) : LongInt;
Var H, R, K, N, Q, S : LongInt;
Begin
  Repeat
    H := ThrPty;
    If H >= 0 Then
    Begin
      S := ThrSerial;
      { entree en attente : au clavier de la session }
      If InTail <> InHead Then
      Begin
        N := 0;
        While (InTail <> InHead) And (N < 512) Do
        Begin
          ThrIn[N] := InQ[InTail];
          InTail := (InTail + 1) Mod INSZ;
          Inc(N);
        End;
        ThrInDesc[0] := LongInt(@ThrIn); ThrInDesc[1] := N;
        K := 0;
        While (K < N) And (ThrPty = H) Do
        Begin
          ThrInDesc[0] := LongInt(@ThrIn) + K; ThrInDesc[1] := N - K;
          R := KSes(27, H, LongInt(@ThrInDesc));
          If R > 0 Then K := K + R Else Dummy := DosSleep(20);
        End;
      End;
      { place dans l'anneau }
      Q := RINGSZ - 1 - (RHead - RTail);
      If Q > SizeOf(ThrBuf) Then Q := SizeOf(ThrBuf);
      If Q <= 0 Then
      Begin
        Dummy := DosSleep(30);
        Continue;
      End;
      ThrDesc[0] := LongInt(@ThrBuf); ThrDesc[1] := Q;
      R := KSes(26, H, LongInt(@ThrDesc));
      If ThrPty <> H Then Continue;
      If R > 0 Then
      Begin
        For K := 0 To R - 1 Do
        Begin
          WrB(RingMem + (RHead Mod RINGSZ), ThrBuf[K]);
          Inc(RHead);
        End;
      End
      Else If R < 0 Then
      Begin
        { programme termine et tout lu }
        ThrDone := S;
        ThrPty := -1;
      End
      Else Dummy := DosSleep(25);
    End
    Else Dummy := DosSleep(60);
  Until False;
  ReadThread := 0;
End;

{ octets pour le clavier du programme }
Procedure InPut(Const S : String);
Var K, N : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    N := (InHead + 1) Mod INSZ;
    If N = InTail Then Exit;
    InQ[InHead] := Ord(S[K]);
    InHead := N;
  End;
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

{ chemin de NODE.EXE, NPM.EXE, NPX.EXE ou TSC.EXE (N sans extension) :
  choisi dans les Options, sinon dans le PATH, sinon a cote de l'EDI,
  sinon C:\ (TSC.EXE : a cote de l'EDI, C:\, puis le PATH) ; '' :
  introuvable }
Function FindTool(N : String) : String;
Var F, P : String;
Begin
  N := UpStr(N);
  If N = 'NODE' Then F := NodeFixed Else If N = 'NPM' Then F := NpmFixed Else If N = 'NPX' Then F := NpxFixed
  Else If N = 'TSC' Then F := TscFixed
  Else F := '';
  If (F <> '') And FileExists(F) Then
  Begin
    FindTool := F;
    Exit;
  End;
  { TSC.EXE : a cote de l'EDI, puis C:\, puis le PATH }
  If N = 'TSC' Then
  Begin
    If FileExists(ExeDir + 'TSC.EXE') Then FindTool := ExeDir + 'TSC.EXE'
    Else If FileExists('C:\TSC.EXE') Then FindTool := 'C:\TSC.EXE'
    Else
    Begin
      P := FSearch('TSC.EXE', GetEnv('PATH'));
      If P <> '' Then FindTool := FullPath(P) Else FindTool := '';
    End;
    Exit;
  End;
  P := FSearch(N + '.EXE', GetEnv('PATH'));
  If P <> '' Then FindTool := FullPath(P)
  Else If FileExists(ExeDir + N + '.EXE') Then FindTool := ExeDir + N + '.EXE'
  Else If FileExists('C:\' + N + '.EXE') Then FindTool := 'C:\' + N + '.EXE'
  Else FindTool := '';
End;

Procedure ProjReload(Quiet : Boolean); Forward;
Procedure MarkError(Fi : String; Ln, Cl : LongInt; Go : Boolean); Forward;
Procedure Command(Id : LongInt); Forward;

Procedure RunStateSet(S : String);
Begin
  RunState := S;
  RedrawStatus;
  If WinOpen(OutWin) Then RedrawWin(OutWin);
  RedrawToolbar;
End;

Procedure ThreadStart;
Begin
  If ThrTid <> 0 Then Exit;
  If RingMem = 0 Then
    If DosAllocMem(LongInt(@RingMem), RINGSZ, $13) <> 0 Then RingMem := 0;
  If RingMem = 0 Then Exit;
  ThrPty := -1;
  If DosCreateThread(LongInt(@ThrTid), LongInt(@ReadThread), 0, 0, 65536) <> 0 Then ThrTid := 0;
End;

{ arreter le programme en cours (Maj+F5) }
Procedure RunStop;
Var H : LongInt;
Begin
  If Not RunBusy Then Exit;
  H := PtyH;
  ThrPty := -1;
  PtyH := -1;
  If H >= 0 Then Dummy := KSes(28, H, 0);
  RunBusy := False;
  RunAfter := 0;
  { ce que le fil a deja lu reste a afficher }
  While RTail < RHead Do
  Begin
    OutFeed(RdB(RingMem + (RTail Mod RINGSZ)));
    Inc(RTail);
  End;
  OutAttr := 0;
  OutLine(Acc('[Programme arr^et^e apr^gs ') + SecStr(KTicks - RunT0) + ']', OA_RED);
  RunEndT := KTicks;
  RunDone := True;
  RunStateSet(Acc('Arr^et^e'));
  StatusMsg := Acc('Programme arr^et^e.');
  If RunKind = RK_NPMPKG Then ProjReload(True);
End;

{ lancer Prog (chemin complet) avec Args dans le repertoire Dir ; la
  sortie va dans la fenetre Sortie ; Disp : commande affichee }
Function RunStart(Prog, Args, Dir, Disp : String; Kind : LongInt) : Boolean;
Var Line, T : String; H : LongInt;
Begin
  RunStart := False;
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
  ThreadStart;
  If ThrTid = 0 Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer le fil de lecture de la sortie.'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Line := QuoteArg(Prog);
  If Args <> '' Then Line := Line + ' ' + Args;
  If Length(Line) > 250 Then
  Begin
    ShowMsg(Acc('Ligne de commande trop longue (250 caract^gres au plus) : ') + Copy(Line, 1, 120) + '...',
            PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If ClearOnRun Then OutClearAll;
  ShowOutBehind;
  OutAttr := 0;
  If Dir = '' Then Dir := WorkDir;
  T := Dir;
  If (Length(T) > 3) And (T[Length(T)] = '\') Then T := Copy(T, 1, Length(T) - 1);
  OutLine(T + '> ' + Disp, OA_BLUE);
  GoDir(Dir);
  { tampon de sortie vide : rien d'un programme precedent }
  RTail := RHead;
  InTail := InHead;
  U8Need := 0; EscSt := 0;
  H := KSes(25, Z(Line), Z2(NameOf(Prog)));
  GoDir(WorkDir);
  If H < 0 Then
  Begin
    OutLine(Acc('Impossible de lancer ') + Prog + Acc(' : pas de pseudo-terminal libre (4 au plus) ou programme introuvable.'), OA_RED);
    StatusMsg := Acc('Lancement impossible.');
    RedrawWin(OutWin);
    Exit;
  End;
  Inc(RunSerial);
  PtyH := H;
  RunBusy := True;
  RunKind := Kind;
  GitRun := Kind = RK_GIT; GitMsg := '';
  RunCmd := Disp;
  RunDir := Dir;
  LocDir := Dir;
  If (LocDir <> '') And (LocDir[Length(LocDir)] <> '\') Then LocDir := LocDir + '\';
  RunLabel := Copy(Disp, 1, 40);
  RunT0 := KTicks;
  RunRow0 := OutN - 1;
  OutRow := OutN - 1; OutCol := 0;
  RunSawErr := False; RunErrText := '';
  RunLocFile := ''; RunLocLine := 0; RunLocCol := 0;
  OutFollow := True;
  ThrSerial := RunSerial;
  ThrDone := 0;
  ThrPty := H;
  StatusMsg := Disp;
  RunStateSet('En cours');
  RunStart := True;
End;

{ lancer node, npm ou npx (Tool) avec Args dans Dir }
Function RunTool(Tool, Args, Dir : String; Kind : LongInt) : Boolean;
Var P : String;
Begin
  RunTool := False;
  P := FindTool(Tool);
  If P = '' Then
  Begin
    ShowOutBehind;
    OutLine(LowStr(Tool) + Acc(' introuvable : ') + UpStr(Tool) + Acc('.EXE n''est ni dans le PATH, ni dans ') + ExeDir + ', ni dans C:\.', OA_RED);
    OutLine(Acc('Indiquez son chemin dans Outils, Options (TSC.EXE, NODE.EXE, NPM.EXE).'), OA_GRAY);
    RedrawWin(OutWin);
    ShowMsg(LowStr(Tool) + Acc(' introuvable. Indiquez le chemin de ') + UpStr(Tool) + Acc('.EXE dans Outils, Options.'), PRODUCT,
            MB_OK Or MB_WARNING);
    Exit;
  End;
  If Args = '' Then RunTool := RunStart(P, '', Dir, LowStr(Tool), Kind)
  Else RunTool := RunStart(P, Args, Dir, LowStr(Tool) + ' ' + Args, Kind);
End;

Procedure GitDone(Err : Boolean); Forward;

{ fin du programme : etat, duree, erreurs reconnues }
Procedure RunFinish;
Var H, K : LongInt; S : String;
Begin
  H := PtyH;
  PtyH := -1;
  ThrPty := -1;
  If H >= 0 Then Dummy := KSes(28, H, 0);
  RunBusy := False;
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
    Else If K = RK_TSC Then OutLine(Acc('[Compilation r^eussie en ') + S + ' : ' + RunFile + ']', OA_GREEN)
    Else OutLine(Acc('[Termin^e en ') + S + ']', OA_GRAY);
    RunStateSet(Acc('Termin^e'));
    If K = RK_CHECK Then StatusMsg := Acc('Syntaxe correcte.')
    Else If K = RK_TSC Then StatusMsg := Acc('Compilation r^eussie (') + RunFile + ').'
    Else StatusMsg := Acc('Termin^e en ') + S + '.';
  End;
  { position de l'erreur : marquee dans le source (et atteinte apres
    Verifier la syntaxe) }
  If RunSawErr And (RunLocFile <> '') And ((K = RK_RUN) Or (K = RK_CHECK) Or (K = RK_TEST) Or (K = RK_TSC)) Then
    MarkError(RunLocFile, RunLocLine, RunLocCol, (K = RK_CHECK) Or (K = RK_TSC));
  If RunSawErr And (K = RK_TSC) Then TsRunFile := '';
  If K = RK_NPMPKG Then ProjReload(True);
  RedrawWin(OutWin);
  { Telecharger un projet : le dossier est ouvert, ou l'echec explique }
  If K = RK_GIT Then GitDone(RunSawErr);
  { commande enchainee (Versions : node, puis npm, puis npx) ; elle peut
    elle-meme en preparer une autre }
  K := RunAfter;
  RunAfter := 0;
  If (K <> 0) And Not RunSawErr Then Command(K);
End;

{ minuterie : vider l'anneau dans la Sortie (16 Ko au plus a la fois) }
Procedure RunPoll;
Var N, W, X1, Y1, X2, Y2 : LongInt;
Begin
  N := 0;
  If RingMem <> 0 Then
    While (RTail < RHead) And (N < 16384) Do
    Begin
      OutFeed(RdB(RingMem + (RTail Mod RINGSZ)));
      Inc(RTail);
      Inc(N);
    End;
  If N > 0 Then
  Begin
    W := OutWin;
    If WinOpen(W) Then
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
  If RunBusy And (ThrDone = RunSerial) And (RTail >= RHead) Then RunFinish;
End;

{ ligne de la zone Entree de la Sortie : au programme en cours, sinon
  commande (node, npm, npx ou un programme du systeme) }
Function RunDirOf : String;
Var W : LongInt;
Begin
  W := SrcWin;
  If ProjDir <> '' Then RunDirOf := ProjDir
  Else If (W >= 0) And (Wins[W].FileName <> '') Then RunDirOf := DirOf(Wins[W].FileName)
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

{ commandes deja tapees dans la zone Entree (fleches haut et bas) }
Const NHIST = 16;
Var
  InHist : Array[0..NHIST - 1] Of String;
  InHN, InHPos : LongInt;

Procedure HistAdd(S : String);
Var K : LongInt;
Begin
  If Trim(S) = '' Then Exit;
  If (InHN > 0) And (InHist[InHN - 1] = S) Then
  Begin
    InHPos := InHN;
    Exit;
  End;
  If InHN = NHIST Then
  Begin
    For K := 0 To NHIST - 2 Do InHist[K] := InHist[K + 1];
    Dec(InHN);
  End;
  InHist[InHN] := S;
  Inc(InHN);
  InHPos := InHN;
End;

Procedure InputEnter;
Var S, W1, R, Prg, P2 : String; P : LongInt;
Begin
  S := InTxt;
  InTxt := '';
  HistAdd(S);
  If RunBusy Then
  Begin
    InPut(S + #13);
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
  If W1 = 'tsc' Then
  Begin
    If RunTool('tsc', R, RunDirOf, RK_TSC) Then ;
  End
  Else If (W1 = 'node') Or (W1 = 'npm') Or (W1 = 'npx') Then
  Begin
    If (W1 = 'npm') And ((Copy(R, 1, 2) = 'i ') Or (Copy(R, 1, 8) = 'install ') Or (R = 'i') Or (R = 'install') Or
       (Copy(R, 1, 3) = 'un ') Or (Copy(R, 1, 10) = 'uninstall ') Or (Copy(R, 1, 6) = 'update') Or
       (Copy(R, 1, 4) = 'init') Or (Copy(R, 1, 2) = 'ci') Or (Copy(R, 1, 3) = 'pkg')) Then
    Begin
      If RunTool(W1, R, RunDirOf, RK_NPMPKG) Then ;
    End
    Else If RunTool(W1, R, RunDirOf, RK_RUN) Then ;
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
{ JSON : lecture et reecriture de package.json                          }
{ ==================================================================== }
{ Le fichier entier (64 Ko au plus) est decoupe en noeuds : JType (objet,
  tableau, chaine, nombre ou mot true/false/null), JKey (clef dans
  l'objet parent), JVal (texte du nombre ou du mot ; pour une chaine, son
  contenu tel qu'ecrit, echappements compris, en UTF-8), JFirst / JNext
  (enfants), JPar (parent). Une chaine de plus de 255 octets fait
  echouer la lecture : l'EDI ne modifie pas un fichier qu'il ne sait pas
  reecrire sans perte. La reecriture suit JSON.stringify(objet, null,
  retrait) comme npm : retrait detecte (2 espaces par defaut), fin de
  ligne d'origine, fin de ligne finale. }

Const
  MAXJ = 700;
  JT_OBJ = 1; JT_ARR = 2; JT_STR = 3; JT_NUM = 4; JT_WORD = 5;

Var
  JN : LongInt;
  JType : Array[0..MAXJ - 1] Of Byte;
  JPar, JFirst, JNext : Array[0..MAXJ - 1] Of LongInt;
  JKey, JVal : Array[0..MAXJ - 1] Of String;
  JBuf : Array[0..65535] Of Byte;
  JLen, JPos : LongInt;
  JErr : String;
  JIndent : String[16];
  JCrlf : Boolean;

Procedure JSkip;
Begin
  While (JPos < JLen) And (JBuf[JPos] In [9, 10, 13, 32]) Do Inc(JPos);
End;

{ chaine a la position JPos (sur le guillemet) -> S ; faux si trop longue }
Function JStr(Var S : String) : Boolean;
Var C : LongInt;
Begin
  JStr := False;
  S := '';
  Inc(JPos);
  While JPos < JLen Do
  Begin
    C := JBuf[JPos];
    If C = 34 Then
    Begin
      Inc(JPos);
      JStr := True;
      Exit;
    End;
    If C = 92 Then
    Begin
      If Length(S) >= 254 Then Begin JErr := Acc('cha^ine trop longue'); Exit; End;
      S := S + Chr(C);
      Inc(JPos);
      If JPos >= JLen Then Exit;
      C := JBuf[JPos];
    End;
    If Length(S) >= 255 Then Begin JErr := Acc('cha^ine trop longue'); Exit; End;
    S := S + Chr(C);
    Inc(JPos);
  End;
  JErr := Acc('cha^ine non termin^ee');
End;

Function JNew(T, Par : LongInt; K : String) : LongInt;
Var I : LongInt;
Begin
  JNew := -1;
  If JN >= MAXJ Then Begin JErr := 'fichier trop gros'; Exit; End;
  JType[JN] := T; JPar[JN] := Par; JFirst[JN] := -1; JNext[JN] := -1;
  JKey[JN] := K; JVal[JN] := '';
  { a la fin de la liste des enfants du parent }
  If Par >= 0 Then
  Begin
    If JFirst[Par] < 0 Then JFirst[Par] := JN
    Else
    Begin
      I := JFirst[Par];
      While JNext[I] >= 0 Do I := JNext[I];
      JNext[I] := JN;
    End;
  End;
  JNew := JN;
  Inc(JN);
End;

Function JValue(Par : LongInt; K : String) : Boolean;
Var C, I : LongInt; S, Key : String;
Begin
  JValue := False;
  JSkip;
  If JPos >= JLen Then Begin JErr := 'fin inattendue'; Exit; End;
  C := JBuf[JPos];
  If C = Ord('{') Then
  Begin
    I := JNew(JT_OBJ, Par, K);
    If I < 0 Then Exit;
    Inc(JPos);
    JSkip;
    If (JPos < JLen) And (JBuf[JPos] = Ord('}')) Then
    Begin
      Inc(JPos);
      JValue := True;
      Exit;
    End;
    Repeat
      JSkip;
      If (JPos >= JLen) Or (JBuf[JPos] <> 34) Then Begin JErr := 'clef attendue'; Exit; End;
      If Not JStr(Key) Then Exit;
      JSkip;
      If (JPos >= JLen) Or (JBuf[JPos] <> Ord(':')) Then Begin JErr := '":" attendu'; Exit; End;
      Inc(JPos);
      If Not JValue(I, Key) Then Exit;
      JSkip;
      If JPos >= JLen Then Begin JErr := 'fin inattendue'; Exit; End;
      C := JBuf[JPos];
      Inc(JPos);
      If C = Ord('}') Then Break;
      If C <> Ord(',') Then Begin JErr := '"," attendu'; Exit; End;
    Until False;
  End
  Else If C = Ord('[') Then
  Begin
    I := JNew(JT_ARR, Par, K);
    If I < 0 Then Exit;
    Inc(JPos);
    JSkip;
    If (JPos < JLen) And (JBuf[JPos] = Ord(']')) Then
    Begin
      Inc(JPos);
      JValue := True;
      Exit;
    End;
    Repeat
      If Not JValue(I, '') Then Exit;
      JSkip;
      If JPos >= JLen Then Begin JErr := 'fin inattendue'; Exit; End;
      C := JBuf[JPos];
      Inc(JPos);
      If C = Ord(']') Then Break;
      If C <> Ord(',') Then Begin JErr := '"," attendu'; Exit; End;
    Until False;
  End
  Else If C = 34 Then
  Begin
    I := JNew(JT_STR, Par, K);
    If I < 0 Then Exit;
    If Not JStr(S) Then Exit;
    JVal[I] := S;
  End
  Else
  Begin
    S := '';
    While (JPos < JLen) And Not (JBuf[JPos] In [9, 10, 13, 32, Ord(','), Ord('}'), Ord(']')]) Do
    Begin
      If Length(S) < 255 Then S := S + Chr(JBuf[JPos]);
      Inc(JPos);
    End;
    If S = '' Then Begin JErr := Acc('valeur attendue'); Exit; End;
    If (S = 'true') Or (S = 'false') Or (S = 'null') Then I := JNew(JT_WORD, Par, K)
    Else I := JNew(JT_NUM, Par, K);
    If I < 0 Then Exit;
    JVal[I] := S;
  End;
  JValue := True;
End;

{ lire le fichier N ; faux (et JErr) s'il est absent ou invalide }
Function JLoad(N : String) : Boolean;
Var F : File; Got, K : LongInt;
Begin
  JLoad := False;
  JN := 0; JErr := '';
  JIndent := '  '; JCrlf := False;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    JErr := 'fichier introuvable';
    Exit;
  End;
  Got := 0;
  {$I-} BlockRead(F, JBuf, SizeOf(JBuf), Got); {$I+}
  If IOResult <> 0 Then Got := 0;
  Close(F);
  If IOResult <> 0 Then ;
  JLen := Got;
  If JLen >= SizeOf(JBuf) Then
  Begin
    JErr := 'fichier trop gros';
    Exit;
  End;
  JPos := 0;
  If (JLen >= 3) And (JBuf[0] = $EF) And (JBuf[1] = $BB) And (JBuf[2] = $BF) Then JPos := 3;
  { retrait de la premiere ligne en retrait, fins de ligne }
  For K := JPos To JLen - 1 Do
    If JBuf[K] = 10 Then
    Begin
      JCrlf := (K > 0) And (JBuf[K - 1] = 13);
      Got := K + 1;
      JIndent := '';
      While (Got < JLen) And (JBuf[Got] In [9, 32]) And (Length(JIndent) < 16) Do
      Begin
        JIndent := JIndent + Chr(JBuf[Got]);
        Inc(Got);
      End;
      If JIndent = '' Then JIndent := '  ';
      Break;
    End;
  If Not JValue(-1, '') Then Exit;
  If JType[0] <> JT_OBJ Then
  Begin
    JErr := 'un objet est attendu';
    Exit;
  End;
  JLoad := True;
End;

{ enfant de clef K de l'objet P (-1 : absent) }
Function JFind(P : LongInt; K : String) : LongInt;
Var I : LongInt;
Begin
  JFind := -1;
  If (P < 0) Or (P >= JN) Then Exit;
  I := JFirst[P];
  While I >= 0 Do
  Begin
    If JKey[I] = K Then
    Begin
      JFind := I;
      Exit;
    End;
    I := JNext[I];
  End;
End;

{ contenu d'une chaine JSON (echappements, UTF-8) -> texte CP850 }
Function JDecode(S : String) : String;
Var R : String; K, U, J, C : LongInt; Lost : Boolean;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '\') And (K < Length(S)) Then
    Begin
      Inc(K);
      Case S[K] Of
        'n' : R := R + ' ';
        't' : R := R + ' ';
        'r', 'b', 'f' : ;
        'u' :
          Begin
            U := 0;
            For J := 1 To 4 Do
              If K + J <= Length(S) Then
              Begin
                C := Ord(UpCase(S[K + J]));
                If C >= 65 Then C := C - 55 Else C := C - 48;
                U := U * 16 + (C And 15);
              End;
            K := K + 4;
            C := UniTo850(U);
            If C < 0 Then C := Ord('?');
            R := R + Chr(C);
          End;
      Else
        R := R + S[K];
      End;
    End
    Else R := R + S[K];
    Inc(K);
  End;
  Lost := False;
  JDecode := U8ToCp(R, Lost);
End;

{ texte CP850 -> contenu de chaine JSON (UTF-8, echappements) }
Function JEncode(S : String) : String;
Var R, T : String; K : LongInt;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    If S[K] = '"' Then T := '\"'
    Else If S[K] = '\' Then T := '\\'
    Else If Ord(S[K]) < 32 Then T := ' '
    Else T := Cp850ToU8(S[K]);
    If Length(R) + Length(T) > 255 Then Break;
    R := R + T;
  End;
  JEncode := R;
End;

Function JGet(P : LongInt; K : String) : String;
Var I : LongInt;
Begin
  I := JFind(P, K);
  If (I >= 0) And (JType[I] = JT_STR) Then JGet := JDecode(JVal[I])
  Else If (I >= 0) And ((JType[I] = JT_NUM) Or (JType[I] = JT_WORD)) Then JGet := JVal[I]
  Else JGet := '';
End;

{ retirer le noeud I de la liste de son parent }
Procedure JRemove(I : LongInt);
Var P, K : LongInt;
Begin
  If (I < 0) Or (I >= JN) Then Exit;
  P := JPar[I];
  If P < 0 Then Exit;
  If JFirst[P] = I Then JFirst[P] := JNext[I]
  Else
  Begin
    K := JFirst[P];
    While (K >= 0) And (JNext[K] <> I) Do K := JNext[K];
    If K >= 0 Then JNext[K] := JNext[I];
  End;
  JPar[I] := -2;
End;

{ chaine de clef K dans l'objet P (texte CP850) ; Opt : retiree si vide }
Procedure JSet(P : LongInt; K, V : String; Opt : Boolean);
Var I : LongInt;
Begin
  If P < 0 Then Exit;
  I := JFind(P, K);
  If (V = '') And Opt Then
  Begin
    If I >= 0 Then JRemove(I);
    Exit;
  End;
  If I < 0 Then I := JNew(JT_STR, P, K);
  If I < 0 Then Exit;
  If JType[I] In [JT_OBJ, JT_ARR] Then JFirst[I] := -1;
  JType[I] := JT_STR;
  JVal[I] := JEncode(V);
End;

{ objet de clef K dans P, cree s'il manque }
Function JObj(P : LongInt; K : String) : LongInt;
Var I : LongInt;
Begin
  I := JFind(P, K);
  If (I >= 0) And (JType[I] <> JT_OBJ) Then
  Begin
    JRemove(I);
    I := -1;
  End;
  If I < 0 Then I := JNew(JT_OBJ, P, K);
  JObj := I;
End;

Procedure JWNode(I : LongInt; Ind : String; IsMember : Boolean);
Var K : LongInt; First : Boolean;
Begin
  If IsMember Then WRaw('"' + JKey[I] + '": ');
  Case JType[I] Of
    JT_STR : WRaw('"' + JVal[I] + '"');
    JT_NUM, JT_WORD : WRaw(JVal[I]);
    JT_OBJ, JT_ARR :
      Begin
        If JType[I] = JT_OBJ Then WByte(Ord('{')) Else WByte(Ord('['));
        K := JFirst[I];
        First := True;
        While K >= 0 Do
        Begin
          If Not First Then WByte(Ord(','));
          If JCrlf Then WEol(EL_CRLF) Else WEol(EL_LF);
          WRaw(Ind + JIndent);
          JWNode(K, Ind + JIndent, JType[I] = JT_OBJ);
          First := False;
          K := JNext[K];
        End;
        If Not First Then
        Begin
          If JCrlf Then WEol(EL_CRLF) Else WEol(EL_LF);
          WRaw(Ind);
        End;
        If JType[I] = JT_OBJ Then WByte(Ord('}')) Else WByte(Ord(']'));
      End;
  End;
End;

Function JSave(N : String) : Boolean;
Begin
  JSave := False;
  If JN = 0 Then Exit;
  If Not WOpen(N) Then Exit;
  JWNode(0, '', False);
  If JCrlf Then WEol(EL_CRLF) Else WEol(EL_LF);
  JSave := WClose;
End;

{ ==================================================================== }
{ Projet : dossier qui contient package.json                            }
{ ==================================================================== }

Const MAXOPEN = 40;

Var
  OpenDirs : Array[0..MAXOPEN - 1] Of String;  { dossiers ouverts de l'explorateur }
  OpenN : LongInt;
  PkgErr : String;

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
  puis fichiers, par ordre alphabetique }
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
              ((UpStr(SR.Name) = 'NODE_MODULES') And Not ShowNM))) Then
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

{ version installee d'un paquet : "version" de node_modules\nom\package.json }
Function InstalledVer(Nm : String) : String;
Var F : File; Buf : Array[0..2047] Of Byte; Got, K, P : LongInt; S, R : String; Q : String;
Begin
  InstalledVer := '';
  If ProjDir = '' Then Exit;
  Q := Nm;
  For K := 1 To Length(Q) Do If Q[K] = '/' Then Q[K] := '\';
  Assign(F, ProjDir + 'node_modules\' + Q + '\package.json');
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Got := 0;
  {$I-} BlockRead(F, Buf, SizeOf(Buf), Got); {$I+}
  If IOResult <> 0 Then Got := 0;
  Close(F);
  If IOResult <> 0 Then ;
  { recherche de "version" dans les premiers 2 Ko }
  S := '';
  For K := 0 To Got - 1 Do
  Begin
    If Length(S) = 255 Then Delete(S, 1, 128);
    S := S + Chr(Buf[K]);
    P := Pos('"version"', S);
    If P > 0 Then
    Begin
      R := '';
      K := K + 1;
      While (K < Got) And (Buf[K] <> 34) Do Inc(K);
      Inc(K);
      While (K < Got) And (Buf[K] <> 34) And (Length(R) < 30) Do
      Begin
        R := R + Chr(Buf[K]);
        Inc(K);
      End;
      InstalledVer := R;
      Exit;
    End;
  End;
End;

Procedure UpdateNpmRunMenu; Forward;

{ relire package.json : nom, version, scripts, dependances, arbre }
Var PkgErrLine : LongInt;

Procedure ProjReload(Quiet : Boolean);
Var R, I, Pass : LongInt;
Begin
  PkgOk := False; PkgName := ''; PkgVer := ''; PkgMain := ''; PkgType := '';
  ScN := 0; DpN := 0; PkgErr := '';
  If ProjDir <> '' Then
  Begin
    If JLoad(ProjDir + 'package.json') Then
    Begin
      PkgOk := True;
      PkgName := JGet(0, 'name');
      PkgVer := JGet(0, 'version');
      PkgMain := JGet(0, 'main');
      PkgType := JGet(0, 'type');
      R := JFind(0, 'scripts');
      If (R >= 0) And (JType[R] = JT_OBJ) Then
      Begin
        I := JFirst[R];
        While (I >= 0) And (ScN < MAXSC) Do
        Begin
          ScName[ScN] := JDecode(JKey[I]);
          If JType[I] = JT_STR Then ScCmd[ScN] := JDecode(JVal[I]) Else ScCmd[ScN] := JVal[I];
          Inc(ScN);
          I := JNext[I];
        End;
      End;
      For Pass := 0 To 1 Do
      Begin
        If Pass = 0 Then R := JFind(0, 'dependencies') Else R := JFind(0, 'devDependencies');
        If (R >= 0) And (JType[R] = JT_OBJ) Then
        Begin
          I := JFirst[R];
          While (I >= 0) And (DpN < MAXDP) Do
          Begin
            DpName[DpN] := JDecode(JKey[I]);
            DpVer[DpN] := JDecode(JVal[I]);
            DpInst[DpN] := InstalledVer(DpName[DpN]);
            DpDev[DpN] := Pass = 1;
            Inc(DpN);
            I := JNext[I];
          End;
        End;
      End;
    End
    Else
    Begin
      PkgErr := JErr;
      { ligne de l'erreur : fins de ligne avant la position de l'analyse }
      PkgErrLine := 1;
      For I := 0 To MinI(JPos, JLen) - 1 Do
        If JBuf[I] = 10 Then Inc(PkgErrLine);
      If Not Quiet And FileExists(ProjDir + 'package.json') Then
        ShowMsg(Acc('package.json illisible : ') + JErr + '.', PRODUCT, MB_OK Or MB_WARNING);
    End;
  End;
  TreeBuild;
  If WinOpen(ScrWin) And (Wins[ScrWin].CY >= ScN) Then Wins[ScrWin].CY := MaxI(0, ScN - 1);
  If WinOpen(DepWin) And (Wins[DepWin].CY >= DpN) Then Wins[DepWin].CY := MaxI(0, DpN - 1);
  UpdateNpmRunMenu;
  Redraw;
End;

Function ScriptIdx(N : String) : LongInt;
Var K : LongInt;
Begin
  ScriptIdx := -1;
  For K := 0 To ScN - 1 Do
    If ScName[K] = N Then
    Begin
      ScriptIdx := K;
      Exit;
    End;
End;

Procedure AddPRecent(D : String); Forward;
Procedure MenuStates; Forward;

{ ouvrir le dossier D comme projet (avec ou sans package.json) ; le menu
  est remis a jour (Fichier, Fermer le dossier et Projet, Fermer le
  projet ne sont actifs qu'avec un dossier ouvert) }
Procedure ProjOpen(D : String);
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
  ProjReload(False);
  If ToolWin(TreeWin, WK_TREE) >= 0 Then ;
  AddPRecent(D);
  If PkgOk Then StatusMsg := 'Projet ' + PkgName + ' ' + PkgVer + ' : ' + IStr(ScN) + ' scripts, ' + IStr(DpN) + Acc(' d^ependances')
  Else StatusMsg := Acc('Dossier sans package.json (npm init pour le cr^eer)');
  MenuStates;
  Redraw;
End;

Procedure ProjClose;
Begin
  ProjDir := '';
  PkgOk := False; PkgName := ''; PkgVer := '';
  TrN := 0; ScN := 0; DpN := 0;
  If WinOpen(TreeWin) Then CloseWinNow(TreeWin);
  If WinOpen(ScrWin) Then CloseWinNow(ScrWin);
  If WinOpen(DepWin) Then CloseWinNow(DepWin);
  UpdateNpmRunMenu;
  MenuStates;
  Redraw;
End;

{ marquer l'erreur (pile d'erreur, node --check) dans le source ; Go :
  ouvrir le fichier et y aller }
Procedure MarkError(Fi : String; Ln, Cl : LongInt; Go : Boolean);
Var W, K : LongInt;
Begin
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used Then Wins[K].ErrLine := 0;
  W := FindDoc(Fi);
  If (W < 0) And Go Then W := OpenDoc(Fi, True);
  If W < 0 Then Exit;
  If Ln > Wins[W].NLines Then Exit;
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
{ Reglages : OS2.INI, application TSDEV                               }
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
  Dummy := PrfQueryProfileString(-1, Z('TSDEV'), Z2(K), 0, LongInt(@B), 256);
  If B[0] = 0 Then IniGet := Def Else IniGet := GetZ(LongInt(@B));
End;

Procedure IniPut(K, V : String);
Begin
  If TestMode Then Exit;
  Dummy := PrfWriteProfileString(-1, Z('TSDEV'), Z2(K), Z3(V));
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
  IniPut('NodePath', NodeFixed);
  IniPut('NpmPath', NpmFixed);
  IniPut('NpxPath', NpxFixed);
  IniPut('TscPath', TscFixed);
  IniPut('Target', IStr(TsTarget));
  IniPut('Declaration', BoolStr(TsDecl));
  IniPut('SourceMap', BoolStr(TsMap));
  IniPut('Strict', BoolStr(TsStrict));
  IniPut('NoEmit', BoolStr(TsNoEmit));
  IniPut('NoCheck', BoolStr(TsNoCheck));
  IniPut('RemoveComments', BoolStr(TsRmCmt));
  IniPut('OutDir', TsOutDir);
  IniPut('NodeOptions', NodeOpts);
  IniPut('RunArgs', RunArgs);
  IniPut('NpxLast', NpxLast);
  IniPut('NpmLast', NpmLast);
  IniPut('TabSize', IStr(TabSz));
  IniPut('UseTabs', BoolStr(UseTabs));
  IniPut('Theme', IStr(Theme));
  IniPut('ShowNodeModules', BoolStr(ShowNM));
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
  NodeFixed := IniGet('NodePath', '');
  NpmFixed := IniGet('NpmPath', '');
  NpxFixed := IniGet('NpxPath', '');
  TscFixed := IniGet('TscPath', '');
  Val(IniGet('Target', '2'), V, E);
  If (E = 0) And (V >= 0) And (V < NTARGET) Then TsTarget := V Else TsTarget := TG_ES2020;
  TsDecl := IniGet('Declaration', '0') = '1';
  TsMap := IniGet('SourceMap', '0') = '1';
  TsStrict := IniGet('Strict', '0') = '1';
  TsNoEmit := IniGet('NoEmit', '0') = '1';
  TsNoCheck := IniGet('NoCheck', '0') = '1';
  TsRmCmt := IniGet('RemoveComments', '0') = '1';
  TsOutDir := IniGet('OutDir', '');
  NodeOpts := IniGet('NodeOptions', '');
  RunArgs := IniGet('RunArgs', '');
  NpxLast := IniGet('NpxLast', 'cowsay Bonjour');
  NpmLast := IniGet('NpmLast', 'ls');
  Val(IniGet('TabSize', '2'), V, E);
  If (E = 0) And (V >= 1) And (V <= 8) Then TabSz := V Else TabSz := 2;
  UseTabs := IniGet('UseTabs', '0') = '1';
  Val(IniGet('Theme', '0'), V, E);
  If (E = 0) And (V >= 0) And (V < NTHEME) Then Theme := V Else Theme := 0;
  ShowNM := IniGet('ShowNodeModules', '0') = '1';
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
{ Executer : node, npm, npx                                             }
{ ==================================================================== }

Const
  CM_NPMVER2 = 574;                    { suite de Versions : npm --version }
  CM_NPXVER2 = 575;                    { suite : npx --version }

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
    OpenInput(DM_SAVEAS, 'Enregistrer sous', Acc('Nom du fichier (enregistr^e avant la compilation) :'),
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

{ repertoire et nom (relatif) pour lancer le fichier F }
Procedure RunPlace(F : String; Var D, R : String);
Begin
  If (ProjDir <> '') And (RelTo(F, ProjDir) <> F) Then
  Begin
    D := ProjDir;
    R := RelTo(F, ProjDir);
  End
  Else
  Begin
    D := DirOf(F);
    R := NameOf(F);
  End;
  R := QuoteArg(R);
End;

{ F5 : node fichier.js ; Kind : CM_RUNFILE, CM_CHECK, CM_WATCH, CM_RUNARGS }
Procedure RunFileCmd(Cmd : LongInt);
Var W : LongInt; D, R, A : String;
Begin
  W := SrcWin;
  If (W < 0) Or (Wins[W].Caption <> '') Then
  Begin
    ShowMsg(Acc('Aucun source JavaScript ouvert (Fichier, Ouvrir ou Nouveau).'), Acc('Ex^ecuter'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  { TypeScript : compiler puis executer (Ctrl+F9) ; verifier : tsc --noEmit }
  If Wins[W].Lang = LG_TS Then
  Begin
    If Cmd = CM_CHECK Then Command(CM_TSCCHECK)
    Else If Cmd = CM_WATCH Then Command(CM_TSCWATCH)
    Else Command(CM_TSCRUN);
    Exit;
  End;
  If Not SaveForRun(W, Cmd) Then Exit;
  If (Wins[W].Lang = LG_JSON) Or (Wins[W].Lang = LG_MD) Then
  Begin
    ShowMsg(NameOf(Wins[W].FileName) + Acc(' n''est pas un programme JavaScript : Ex^ecuter le projet (Ctrl+F5) lance npm start.'),
            Acc('Ex^ecuter'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  ClearErrMarks;
  RunPlace(Wins[W].FileName, D, R);
  RunFile := NameOf(Wins[W].FileName);
  A := '';
  If NodeOpts <> '' Then A := NodeOpts + ' ';
  Case Cmd Of
    CM_CHECK : If RunTool('node', '--check ' + R, D, RK_CHECK) Then ;
    CM_WATCH : If RunTool('node', '--watch ' + A + R, D, RK_RUN) Then ;
  Else
    Begin
      A := A + R;
      If RunArgs <> '' Then A := A + ' ' + RunArgs;
      If RunTool('node', A, D, RK_RUN) Then ;
    End;
  End;
  Redraw;
End;

{ Ctrl+F5 : npm start (ou node du point d'entree) }
Procedure RunProject;
Begin
  If ProjDir = '' Then
  Begin
    RunFileCmd(CM_RUNFILE);
    Exit;
  End;
  If Not SaveForRun(-1, CM_RUNPROJ) Then Exit;
  ClearErrMarks;
  ProjReload(True);
  If ScriptIdx('start') >= 0 Then
  Begin
    If RunTool('npm', 'start', ProjDir, RK_RUN) Then ;
  End
  Else If (PkgMain <> '') And FileExists(ProjDir + PkgMain) Then
  Begin
    If RunTool('node', QuoteArg(PkgMain), ProjDir, RK_RUN) Then ;
  End
  Else If FileExists(ProjDir + 'index.js') Then
  Begin
    If RunTool('node', 'index.js', ProjDir, RK_RUN) Then ;
  End
  Else If FileExists(ProjDir + 'server.js') Then
  Begin
    If RunTool('node', 'server.js', ProjDir, RK_RUN) Then ;
  End
  Else ShowMsg(Acc('Ni script "start", ni "main", ni index.js dans le projet : ajoutez un script start ') +
               Acc('(Projet, Propri^et^es de package.json).'), Acc('Ex^ecuter le projet'), MB_OK Or MB_INFORMATION);
End;

{ Ctrl+T : npm test (ou node --test) }
Procedure RunTests;
Var W : LongInt; D, R : String;
Begin
  If Not SaveForRun(-1, CM_TESTS) Then Exit;
  ClearErrMarks;
  If ProjDir <> '' Then
  Begin
    ProjReload(True);
    If ScriptIdx('test') >= 0 Then
    Begin
      If RunTool('npm', 'test', ProjDir, RK_TEST) Then ;
    End
    Else If RunTool('node', '--test', ProjDir, RK_TEST) Then ;
    Exit;
  End;
  W := SrcWin;
  If (W >= 0) And (Wins[W].FileName <> '') Then
  Begin
    RunPlace(Wins[W].FileName, D, R);
    If RunTool('node', '--test ' + R, D, RK_TEST) Then ;
  End
  Else If RunTool('node', '--test', WorkDir, RK_TEST) Then ;
End;

{ npm Args dans le dossier du projet (ou celui du source) }
Procedure NpmCmd(Args : String; Kind : LongInt);
Var D : String;
Begin
  D := RunDirOf;
  If (Kind = RK_NPMPKG) And (ProjDir = '') Then
  Begin
    { npm init : le dossier devient le projet }
    ProjDir := D;
    If ProjDir[Length(ProjDir)] <> '\' Then ProjDir := ProjDir + '\';
    If ToolWin(TreeWin, WK_TREE) >= 0 Then ;
  End;
  If RunTool('npm', Args, D, Kind) Then ;
End;

{ npm run <script> }
Procedure RunScript(I : LongInt);
Begin
  If (I < 0) Or (I >= ScN) Then Exit;
  If Not SaveForRun(-1, 0) Then Exit;
  ClearErrMarks;
  If (ScName[I] = 'test') Or (Copy(ScName[I], 1, 5) = 'test:') Then
  Begin
    If RunTool('npm', 'run ' + ScName[I], ProjDir, RK_TEST) Then ;
  End
  Else If RunTool('npm', 'run ' + ScName[I], ProjDir, RK_RUN) Then ;
End;

{ ==================================================================== }
{ Nouveau projet : modeles                                              }
{ ==================================================================== }

Const
  NTPL = 5;
  TplNames : Array[0..NTPL - 1] Of String[40] = ('Application TypeScript', 'Serveur HTTP (http)', 'Serveur Express',
    'Bibliotheque (module ES)', 'Tests (node:test)');

Function TplName(I : LongInt) : String;
Begin
  If I = 3 Then TplName := Acc('Biblioth^gque (module ES)') Else TplName := TplNames[I];
End;

{ nom de paquet npm : minuscules, sans espaces }
Function PkgNameOf(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  S := LowStr(Trim(S));
  For K := 1 To Length(S) Do
    If (S[K] In ['a'..'z', '0'..'9', '-', '_', '.']) Then R := R + S[K]
    Else If (S[K] = ' ') And (R <> '') And (R[Length(R)] <> '-') Then R := R + '-';
  If R = '' Then R := 'mon-projet';
  PkgNameOf := R;
End;

{ package.json d'un modele }
Procedure TplPackage(Nm : String; T : LongInt);
Begin
  WL('{');
  WL('  "name": "' + PkgNameOf(Nm) + '",');
  WL('  "version": "1.0.0",');
  Case T Of
    0 : WL('  "description": "Application TypeScript (TypeScript Developer)",');
    1 : WL('  "description": "Serveur HTTP Node.js (module http)",');
    2 : WL('  "description": "Serveur Web Express",');
    3 : WL('  "description": "' + Acc('Biblioth^gque JavaScript (module ES)') + '",');
  Else
    WL('  "description": "' + Acc('Exemple de tests avec node:test') + '",');
  End;
  If T = 4 Then WL('  "main": "math.js",') Else WL('  "main": "index.js",');
  If T = 3 Then WL('  "type": "module",') Else WL('  "type": "commonjs",');
  WL('  "scripts": {');
  Case T Of
    0 :
      Begin
        WL('    "build": "tsc",');
        WL('    "start": "node index.js",');
      End;
    1, 2 :
      Begin
        WL('    "start": "node index.js",');
        WL('    "dev": "node --watch index.js",');
      End;
  End;
  WL('    "test": "node --test"');
  WL('  },');
  WL('  "keywords": [],');
  WL('  "author": "",');
  WL('  "license": "ISC"');
  WL('}');
End;

Function NewFileOk(N : String) : Boolean;
Begin
  NewFileOk := WOpen(N);
End;

{ creer le projet Nm (dossier Parent\Nm) d'apres le modele T }
Procedure ProjNew(Parent, Nm : String; T : LongInt);
Var D : String; Ok : Boolean;
Begin
  Parent := FullPath(Trim(Parent));
  Nm := Trim(Nm);
  If (Nm = '') Or (Parent = '') Then Exit;
  If Parent[Length(Parent)] <> '\' Then Parent := Parent + '\';
  D := Parent + Nm;
  If Not IsDir(D) Then
    If DosCreateDir(Z(D), 0) <> 0 Then
    Begin
      ShowMsg(Acc('Impossible de cr^eer le dossier ') + D + Acc(' (disque prot^eg^e ? sur le CD, utilisez D:).'), 'Nouveau projet',
              MB_OK Or MB_ERROR);
      Exit;
    End;
  D := D + '\';
  If FileExists(D + 'package.json') Then
    If AskYesNo(D + Acc('package.json existe d^ej^a. Le remplacer ?'), 'Nouveau projet', MB_YESNO Or MB_QUERY) <> MBID_YES Then
      Exit;
  Ok := NewFileOk(D + 'package.json');
  If Ok Then
  Begin
    TplPackage(Nm, T);
    Ok := WClose;
  End;
  If Not Ok Then
  Begin
    ShowMsg(Acc('Impossible d''^ecrire ') + D + 'package.json.', 'Nouveau projet', MB_OK Or MB_ERROR);
    Exit;
  End;
  Case T Of
    0 :
      Begin
        If NewFileOk(D + 'index.ts') Then
        Begin
          WL('// ' + Nm + ' : application TypeScript creee par TypeScript Developer.');
          WL('// F9 : tsc index.ts   Maj+F9 : tsc -p . (tsconfig.json)   Ctrl+F9 : compiler et executer');
          WL('');
          WL('interface Personne {');
          WL('  nom: string;');
          WL('  age: number;');
          WL('}');
          WL('');
          WL('function presenter(p: Personne): string {');
          WL('  return `${p.nom} a ${p.age} ans`;');
          WL('}');
          WL('');
          WL('const equipe: Personne[] = [');
          WL('  { nom: "Ada", age: 36 },');
          WL('  { nom: "Alan", age: 41 },');
          WL('];');
          WL('');
          WL('for (const p of equipe) {');
          WL('  console.log(presenter(p));');
          WL('}');
          WL('const total = equipe.reduce((s, p) => s + p.age, 0);');
          WL('console.log(`Age moyen : ${total / equipe.length}`);');
          Ok := WClose;
        End;
        If NewFileOk(D + 'tsconfig.json') Then
        Begin
          WL('{');
          WL('  "compilerOptions": {');
          WL('    "target": "es2020",');
          WL('    "module": "commonjs",');
          WL('    "strict": true,');
          WL('    "sourceMap": true');
          WL('  },');
          WL('  "files": ["index.ts"]');
          WL('}');
          Ok := WClose;
        End;
      End;
    1 :
      If NewFileOk(D + 'index.js') Then
      Begin
        WL('''use strict'';');
        WL('');
        WL('// ' + Nm + Acc(' : serveur HTTP (module http de Node.js).'));
        WL('const http = require(''node:http'');');
        WL('');
        WL('const PORT = Number(process.env.PORT) || 3000;');
        WL('');
        WL('const server = http.createServer((req, res) => {');
        WL('  console.log(`${req.method} ${req.url}`);');
        WL('  if (req.url === ''/api'') {');
        WL('    res.writeHead(200, { ''Content-Type'': ''application/json'' });');
        WL('    res.end(JSON.stringify({ ok: true, heure: new Date().toISOString() }));');
        WL('    return;');
        WL('  }');
        WL('  res.writeHead(200, { ''Content-Type'': ''text/html; charset=utf-8'' });');
        WL('  res.end(''<h1>Bonjour de Node.js</h1><p><a href="/api">/api</a></p>'');');
        WL('});');
        WL('');
        WL('server.listen(PORT, () => {');
        WL('  console.log(`Serveur pr' + #130 + 't : http://localhost:${PORT}/`);');
        WL('});');
        Ok := WClose;
      End;
    2 :
      If NewFileOk(D + 'index.js') Then
      Begin
        WL('''use strict'';');
        WL('');
        WL('// ' + Nm + Acc(' : serveur Web Express (npm install express fait ^a la cr^eation).'));
        WL('const express = require(''express'');');
        WL('');
        WL('const app = express();');
        WL('const PORT = Number(process.env.PORT) || 3000;');
        WL('');
        WL('app.use(express.json());');
        WL('');
        WL('app.get(''/'', (req, res) => {');
        WL('  res.send(''<h1>Bonjour d\''Express</h1>'');');
        WL('});');
        WL('');
        WL('app.get(''/api/heure'', (req, res) => {');
        WL('  res.json({ heure: new Date().toISOString() });');
        WL('});');
        WL('');
        WL('app.listen(PORT, () => {');
        WL('  console.log(`Express ' + #130 + 'coute sur http://localhost:${PORT}/`);');
        WL('});');
        Ok := WClose;
      End;
    3 :
      Begin
        If NewFileOk(D + 'index.js') Then
        Begin
          WL('// ' + Nm + Acc(' : biblioth^gque en module ES (import / export).'));
          WL('');
          WL('/**');
          WL(Acc(' * Met un texte en forme de titre : premi^gre lettre de chaque mot en majuscule.'));
          WL(' * @param {string} texte');
          WL(' * @returns {string}');
          WL(' */');
          WL('export function titre(texte) {');
          WL('  return texte.replace(/\b\p{L}/gu, (c) => c.toUpperCase());');
          WL('}');
          WL('');
          WL('/**');
          WL(' * Somme des nombres d''un tableau.');
          WL(' * @param {number[]} valeurs');
          WL(' */');
          WL('export const somme = (valeurs) => valeurs.reduce((a, b) => a + b, 0);');
          WL('');
          WL('export default { titre, somme };');
          Ok := WClose;
        End;
        If IsDir(D + 'test') Or (DosCreateDir(Z(D + 'test'), 0) = 0) Then
          If NewFileOk(D + 'test\index.test.js') Then
          Begin
            WL('import { test } from ''node:test'';');
            WL('import assert from ''node:assert/strict'';');
            WL('import { titre, somme } from ''../index.js'';');
            WL('');
            WL('test(''titre'', () => {');
            WL('  assert.equal(titre(''bonjour le monde''), ''Bonjour Le Monde'');');
            WL('});');
            WL('');
            WL('test(''somme'', () => {');
            WL('  assert.equal(somme([1, 2, 3]), 6);');
            WL('  assert.equal(somme([]), 0);');
            WL('});');
            Ok := WClose;
          End;
      End;
  Else
    Begin
      If NewFileOk(D + 'math.js') Then
      Begin
        WL('''use strict'';');
        WL('');
        WL('function factorielle(n) {');
        WL('  if (!Number.isInteger(n) || n < 0) throw new RangeError(''n doit ' + #136 + 'tre un entier positif'');');
        WL('  return n <= 1 ? 1 : n * factorielle(n - 1);');
        WL('}');
        WL('');
        WL('function estPremier(n) {');
        WL('  if (n < 2) return false;');
        WL('  for (let d = 2; d * d <= n; d++) if (n % d === 0) return false;');
        WL('  return true;');
        WL('}');
        WL('');
        WL('module.exports = { factorielle, estPremier };');
        Ok := WClose;
      End;
      If NewFileOk(D + 'math.test.js') Then
      Begin
        WL('''use strict'';');
        WL('');
        WL('const { describe, it } = require(''node:test'');');
        WL('const assert = require(''node:assert/strict'');');
        WL('const { factorielle, estPremier } = require(''./math.js'');');
        WL('');
        WL('describe(''factorielle'', () => {');
        WL('  it(''calcule 5!'', () => assert.equal(factorielle(5), 120));');
        WL('  it(''refuse -1'', () => assert.throws(() => factorielle(-1), RangeError));');
        WL('});');
        WL('');
        WL('describe(''estPremier'', () => {');
        WL('  it(''reconna' + #140 + 't 7 et 13'', () => {');
        WL('    assert.ok(estPremier(7));');
        WL('    assert.ok(estPremier(13));');
        WL('  });');
        WL('  it(''refuse 1 et 9'', () => {');
        WL('    assert.ok(!estPremier(1));');
        WL('    assert.ok(!estPremier(9));');
        WL('  });');
        WL('});');
        Ok := WClose;
      End;
    End;
  End;
  If NewFileOk(D + 'README.md') Then
  Begin
    WL('# ' + Nm);
    WL('');
    WL(TplName(T) + ' (TypeScript Developer).');
    WL('');
    WL('```');
    If T = 0 Then WL('tsc -p .');
    If T <> 4 Then WL('npm start');
    WL('npm test');
    WL('```');
    Ok := WClose;
  End;
  ProjOpen(D);
  DockTools;
  If T = 4 Then
  Begin
    If OpenDoc(D + 'math.test.js', True) >= 0 Then ;
  End
  Else If T = 0 Then
  Begin
    If OpenDoc(D + 'index.ts', True) >= 0 Then ;
  End
  Else If OpenDoc(D + 'index.js', True) >= 0 Then ;
  Tile;
  StatusMsg := Acc('Projet cr^e^e : ') + D;
  If T = 2 Then
    If RunTool('npm', 'install express', ProjDir, RK_NPMPKG) Then ;
End;

{ ==================================================================== }
{ Aide : textes (accents notes ^e, ^g... voir Acc)                     }
{ ==================================================================== }
{ Les fenetres d'aide sont des fenetres d'edition en lecture seule :
  recherche, copie et coloration (Markdown pour l'aide, JavaScript pour le
  rappel du langage) y marchent comme dans un source. }

Const
  HLP_IDE = 0; HLP_LANG = 1; HLP_MODS = 2; HLP_KEYS = 3;
  HELP_LINES = 87;
  HelpText : Array[1..HELP_LINES] Of String[100] = (
    '# TypeScript Developer',
    '',
    'Environnement de d^eveloppement TypeScript d''OS2-Zero : sources TypeScript,',
    'JavaScript, JSON et Markdown dans plusieurs fen^xtres, compilation par',
    'Zero TypeScript (TSC.EXE), ex^ecution par node ou en natif.',
    '',
    '> TSC.EXE est un programme s^epar^e : l''EDI le lance comme on le fait ^a',
    '> l''invite de commandes (tsc fichier.ts, tsc -p ., tsc --init...), avec',
    '> les m^xmes options que la commande tsc de TypeScript.',
    '',
    '## Compiler',
    '',
    '- F9 : compiler le source actif (tsc fichier.ts, avec la cible et les',
    '  options choisies). Les messages vont dans la fen^xtre Sortie ; la',
    '  premi^gre erreur est marqu^ee en rouge dans le source.',
    '- Maj+F9 : compiler le projet (tsc -p . avec tsconfig.json).',
    '- Ctrl+F7 : v^erifier les types sans rien produire (--noEmit).',
    '- Ctrl+F9 : compiler puis ex^ecuter : node fichier.js pour une cible',
    '  JavaScript ; l''ex^ecutable OS/2 ou Windows directement (sa sortie dans',
    '  la fen^xtre Sortie) ; l''ex^ecutable DOS dans la machine virtuelle DOS,',
    '  en fen^xtre.',
    '',
    '## Cible (Compiler, Cible)',
    '',
    '- JavaScript ES5, ES2015, ES2020 ou ESNext : un fichier .js (--target).',
    '- Ex^ecutable OS/2 (LX), Windows (PE) ou DOS (MZ) : Zero TypeScript',
    '  traduit le programme en code natif, sans moteur JavaScript',
    '  (tsc --platform os2|win|dos) ; BONJOUR.TS donne BONJOUR.EXE.',
    '',
    '## Options (Compiler, Options)',
    '',
    '- --declaration : fichier de d^eclarations .d.ts',
    '- --sourceMap : correspondance .js.map (et //# sourceMappingURL)',
    '- --strict : v^erifications strictes (noImplicitAny, strictNullChecks...)',
    '- --noEmit : v^erifier seulement ; --noCheck : produire sans v^erifier',
    '- --removeComments : sans les commentaires',
    '- --outDir : r^epertoire de sortie (relatif au dossier du source)',
    '',
    '## Fen^xtres',
    '',
    '- **Sources** : une fen^xtre par fichier (Fichier, Nouveau / Ouvrir),',
    '  num^eros de ligne, retrait automatique, accolades correspondantes,',
    '  coloration selon l''extension (.ts .d.ts .js .json .md).',
    '- **Sortie** : messages de tsc et sortie des programmes, en direct.',
    '  Un clic sur `BONJOUR.TS(6,7)` ou `C:\TS\APP.JS:12:5` ouvre le fichier',
    '  ^a cette ligne ; F8 / Maj+F8 : erreur suivante / pr^ec^edente. La zone',
    '  Entr^ee envoie une ligne au programme ; sans programme en cours, elle',
    '  lance une commande : tsc -v, node -v, cls.',
    '- **Projet**, **Scripts npm**, **D^ependances** : le dossier du projet,',
    '  ses scripts et ses d^ependances npm (package.json).',
    '',
    '## Projets',
    '',
    'Un projet est un dossier avec un tsconfig.json (et un package.json pour',
    'npm). Projet, Initialiser tsconfig.json lance tsc --init ; Projet,',
    'Surveiller lance tsc -p . --watch (recompile ^a chaque enregistrement,',
    'Maj+F5 pour arr^xter). Sans projet, tsc compile le source actif.',
    '',
    '## Exemples',
    '',
    'Fichier, Exemples ouvre C:\TS : BONJOUR.TS, CLASSES.TS, GENERIQ.TS,',
    'ENUMS.TS, INTERFAC.TS, EXCEPT.TS, CALCUL.TS (avec le module OUTILS.TS),',
    'ERREURS.TS (erreurs volontaires) et TSCONFIG.JSON.',
    '',
    '## T^el^echarger un projet',
    '',
    'Fichier, T^el^echarger un projet ouvre la bo^ite T^el^echarger des projets :',
    'les d^ep^ots Git ^a t^el^echarger, avec leur adresse et leur dossier de',
    'destination. corail-TypeBlue (des utilitaires en ligne de commande',
    '^ecrits en TypeScript) y est d^ej^a : C:\SOURCE\corail-TypeBlue.',
    '',
    '- **T^el^echarger** : GIT.EXE clone adresse dossier, dans la Sortie, sans',
    '  bloquer le bureau ; un d^ep^ot d^ej^a t^el^echarg^e est mis ^a jour (git',
    '  pull). Puis le dossier s''ouvre dans l''explorateur.',
    '- **Ajouter...**, **Modifier...** : nom, adresse du d^ep^ot Git et dossier',
    '  de destination (par d^efaut C:\SOURCE\nom).',
    '- **Supprimer** : retire le projet de la liste, sans effacer de fichier.',
    '',
    'La liste est gard^ee dans OS2.INI (TSDEV). Proxy : SET',
    'HTTPS_PROXY=http://h^ote:port ou git config --global http.proxy.',
    '',
    '## R^eglages',
    '',
    'Outils, Options : chemins de TSC.EXE, NODE.EXE et NPM.EXE (vides : ^a',
    'c^ot^e de l''EDI, puis C:\, puis le PATH), options de node, tabulations,',
    'th^gme. La cible et les options de compilation sont gard^ees aussi, dans',
    'OS2.INI (application TSDEV).');

  LANG_LINES = 65;
  LangText : Array[1..LANG_LINES] Of String[90] = (
    '// Rappel du langage TypeScript (Zero TypeScript, tsc 5.9)',
    '// Types : number string boolean null undefined any unknown never void',
    '// object, tableaux T[] ou Array<T>, tuples [A, B], unions A | B,',
    '// intersections A & B, litt^eraux "a" | 1, fonctions (x: T) => R',
    '',
    'let n: number = 42;',
    'const nom: string = `Bonjour ${n}`;',
    'let liste: number[] = [1, 2, 3];',
    'let paire: [string, number] = ["a", 1];',
    'let id: string | number = 7;',
    '',
    'interface Point {',
    '  x: number;',
    '  y: number;',
    '  z?: number;               // facultatif',
    '  readonly nom: string;     // lecture seule',
    '}',
    '',
    'type Forme =',
    '  | { genre: "cercle"; rayon: number }',
    '  | { genre: "carre"; cote: number };',
    '',
    'function aire(f: Forme): number {',
    '  switch (f.genre) {        // r^etr^ecissement par le discriminant',
    '    case "cercle": return Math.PI * f.rayon ** 2;',
    '    case "carre": return f.cote * f.cote;',
    '  }',
    '}',
    '',
    'enum Couleur { Rouge, Vert = 5, Bleu }',
    'const enum Taille { Petit = 1, Grand = 2 }',
    '',
    'abstract class Animal {',
    '  static nombre = 0;',
    '  constructor(protected nom: string) { Animal.nombre++; }',
    '  abstract cri(): string;',
    '  get description(): string { return `${this.nom} : ${this.cri()}`; }',
    '}',
    'class Chien extends Animal implements Comparable<Chien> {',
    '  constructor(nom: string, private age = 3) { super(nom); }',
    '  cri() { return "ouaf"; }',
    '  comparer(c: Chien) { return this.age - c.age; }',
    '}',
    '',
    'interface Comparable<T> { comparer(autre: T): number; }',
    'function max<T extends Comparable<T>>(a: T, b: T): T {',
    '  return a.comparer(b) >= 0 ? a : b;',
    '}',
    '',
    'namespace Geo { export const PI = 3.14159; }',
    'import { lire } from "./outils";   // modules : import / export',
    'export default class Outil {}',
    '',
    '// typeof, instanceof, in, ?. ?? !, as, satisfies, keyof, Partial<T>',
    'const v = obj?.propriete ?? "d^efaut";',
    'const t = valeur as string;',
    'type Cles = keyof Point;          // "x" | "y" | "z" | "nom"',
    '',
    'try { throw new RangeError("trop grand"); }',
    'catch (e) { if (e instanceof Error) console.log(e.message); }',
    'finally { console.log("fin"); }',
    '',
    '// Compilation : tsc BONJOUR.TS (-> BONJOUR.JS, node BONJOUR.JS)',
    '//   tsc --target es2020 --strict --sourceMap --declaration BONJOUR.TS',
    '//   tsc --platform os2 BONJOUR.TS (-> BONJOUR.EXE, natif)');

  MODS_LINES = 39;
  ModsText : Array[1..MODS_LINES] Of String[96] = (
    '# Options de tsc (Zero TypeScript)',
    '',
    'tsc [options] [fichier.ts ...]  ;  tsc sans fichier : projet tsconfig.json',
    '',
    '## Fichiers et projet',
    '',
    '- tsc programme.ts : compile le fichier (et les modules qu''il importe)',
    '- tsc -p dossier | fichier.json : compile le projet',
    '- tsc --init : cr^ee un tsconfig.json',
    '- --outDir dist : r^epertoire de sortie ; --outFile tout.js : un seul fichier',
    '- --rootDir src : racine des sources (structure gard^ee dans outDir)',
    '',
    '## Cible et modules',
    '',
    '- --target ES3 | ES5 | ES2015 ... ES2024 | ESNext : JavaScript produit',
    '- --module commonjs | es2015 | es2020 | esnext | none | node16 | nodenext',
    '- --platform os2 | win | dos (ou /T:OS2, /T:WIN, /T:DOS) : ex^ecutable',
    '  natif LX, PE ou MZ au lieu du JavaScript ; --outExe nom.exe (ou /O:)',
    '',
    '## Sorties',
    '',
    '- --noEmit : v^erifie sans produire ; --noCheck : produit sans v^erifier',
    '- --declaration (-d) : fichiers .d.ts ; --emitDeclarationOnly',
    '- --sourceMap : fichiers .js.map ; --inlineSourceMap',
    '- --removeComments ; --noEmitOnError ; --newLine crlf | lf',
    '',
    '## V^erification',
    '',
    '- --strict : active noImplicitAny, strictNullChecks, alwaysStrict',
    '- --noImplicitAny, --strictNullChecks, --esModuleInterop',
    '',
    '## Divers',
    '',
    '- --watch (-w) : recompile ^a chaque modification (Ctrl+C pour arr^xter)',
    '- --pretty, --listFiles, --listEmittedFiles, --showConfig',
    '- --version (-v), --help (-h, /?), /TEST : essais internes',
    '',
    'Messages : fichier.ts(ligne,colonne): error TS2322: ... ; codes de sortie',
    '0 (rien ^a signaler), 1 (options), 2 (erreurs, fichiers produits).');

  KEYS_LINES = 63;
  KeysText : Array[1..KEYS_LINES] Of String[90] = (
    '# Raccourcis clavier',
    '',
    '## Fichier',
    '',
    '- Ctrl+N : nouveau fichier TypeScript     - Ctrl+O : ouvrir',
    '- Ctrl+S ou F2 : enregistrer              - Ctrl+F4 : fermer la fen^xtre',
    '- Alt+F4 : quitter',
    '',
    '## ^Edition',
    '',
    '- Ctrl+Z : annuler                        - Ctrl+Y : r^etablir',
    '- Ctrl+X, Ctrl+C, Ctrl+V : couper, copier, coller (aussi Maj+Suppr,',
    '  Ctrl+Inser, Maj+Inser)',
    '- Ctrl+A : tout s^electionner              - Ctrl+D : supprimer la ligne',
    '- Ctrl+/ : commenter, Ctrl+Maj+/ : d^ecommenter',
    '- Tab, Maj+Tab : d^ecaler le bloc s^electionn^e',
    '- Ctrl+M : aller ^a l''accolade correspondante',
    '- Inser : insertion / remplacement',
    '- Ctrl+Gauche, Ctrl+Droite : mot pr^ec^edent, suivant',
    '- Ctrl+Origine, Ctrl+Fin : d^ebut, fin du fichier',
    '',
    '## Rechercher',
    '',
    '- Ctrl+F : rechercher                     - F3 : suivant',
    '- Ctrl+H : remplacer                      - Ctrl+G : aller ^a la ligne',
    '',
    '## Compiler et ex^ecuter',
    '',
    '- F9 : compiler (tsc fichier.ts)          - Maj+F9 : compiler le projet',
    '- Ctrl+F9 : compiler et ex^ecuter          - Ctrl+F7 : v^erifier les types',
    '- F5 : node fichier.js (.ts : Ctrl+F9)    - Ctrl+F5 : npm start',
    '- Maj+F5 : arr^xter                         - Ctrl+T : npm test',
    '- Ctrl+R : arguments et ex^ecuter',
    '- F12 : fen^xtre Sortie                    - F8 : erreur suivante (Sortie)',
    '',
    '## Fen^xtres',
    '',
    '- Ctrl+F6 ou Ctrl+Tab : fen^xtre suivante',
    '- Maj+F4 : mosa^ique                        - Maj+F3 : cascade',
    '- F11 : agrandir / restaurer la fen^xtre',
    '',
    '## Sortie',
    '',
    '- Entr^ee : envoyer la ligne tap^ee au programme (stdin) ; sans programme :',
    '  ex^ecuter la commande (tsc, node, npm, npx, cls)',
    '- Ctrl+C : copier la s^election, ou arr^xter le programme s''il n''y a pas',
    '  de s^election (comme ^a l''invite de commandes)',
    '- clic sur une position (message de tsc, pile d''erreur) : ouvrir le fichier',
    '- Fl^eche haut / bas : commandes pr^ec^edentes',
    '',
    '## Listes (Projet, Scripts npm, D^ependances)',
    '',
    '- Entr^ee ou double-clic : ouvrir, ex^ecuter le script',
    '- Suppr : retirer la d^ependance (npm uninstall)',
    '- F5 dans Scripts npm : ex^ecuter le script choisi',
    '',
    '## Aide',
    '',
    '- F1 : aide de l''EDI',
    '- Maj+F1 : rappel du langage TypeScript',
    '',
    'Zero TypeScript (TSC.EXE) suit tsc 5.9 et peut comporter quelques ajouts',
    'ou diff^erences par rapport ^a l''original.');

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
  If Which = HLP_LANG Then Wins[W].Lang := LG_TS Else Wins[W].Lang := LG_MD;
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
  ID_ONODE = 30; ID_ONPM = 31; ID_ONPX = 32; ID_OOPTS = 33; ID_OARGS = 34; ID_OTAB = 35; ID_OTABS = 36;
  ID_OTH0 = 37; ID_OTH1 = 38; ID_OTH2 = 39; ID_OSAVE = 40; ID_OCLR = 41; ID_ONM = 42; ID_ODEF = 43;
  ID_OGRP = 44; ID_OGRP2 = 45; ID_OLINES = 46;
  ID_FTEXT = 50; ID_FREPL = 51; ID_FCASE = 52; ID_FWORD = 53; ID_FREP = 54; ID_FALL = 55;
  ID_PNAME = 60; ID_PDIR = 61; ID_PLIST = 62;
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
{ A propos : hexagone vert dessine (logo de l'EDI, pas celui de Node)   }
{ ==================================================================== }

Const
  LogoT : Array[0..6] Of String[5] = ('#####', '  #  ', '  #  ', '  #  ', '  #  ', '  #  ', '  #  ');
  LogoS : Array[0..6] Of String[5] = (' ####', '#    ', '#    ', ' ### ', '    #', '    #', '#### ');

Procedure LogoChar(Hps, Hh, X, Y, Px, C : LongInt; Ch : Char);
Var R, K : LongInt; S : String;
Begin
  For R := 0 To 6 Do
  Begin
    If Ch = 'T' Then S := LogoT[R] Else S := LogoS[R];
    For K := 1 To 5 Do
      If S[K] = '#' Then ABox(Hps, Hh, X + (K - 1) * Px, Y + R * Px, X + K * Px, Y + (R + 1) * Px, C);
  End;
End;

{ logo : carre bleu aux lettres TS blanches (en bas a droite) }
Procedure DrawLogo(Hps, Hh, X, Y : LongInt);
Begin
  ABox(Hps, Hh, X + 8, Y + 10, X + 112, Y + 114, CLR_DARKGRAY);
  ABox(Hps, Hh, X + 4, Y + 6, X + 108, Y + 110, CLR_DARKBLUE);
  ABox(Hps, Hh, X + 8, Y + 10, X + 104, Y + 106, CLR_BLUE);
  LogoChar(Hps, Hh, X + 38, Y + 58, 6, CLR_DARKBLUE, 'T');
  LogoChar(Hps, Hh, X + 72, Y + 58, 6, CLR_DARKBLUE, 'S');
  LogoChar(Hps, Hh, X + 36, Y + 56, 6, CLR_WHITE, 'T');
  LogoChar(Hps, Hh, X + 70, Y + 56, 6, CLR_WHITE, 'S');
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
        DrawLogo(Hps, Hh, 16, 14);
        X := 150;
        DlgText(Hps, Hh, X, 14, PRODUCT, CLR_DARKBLUE);
        DlgText(Hps, Hh, X, 32, 'Version ' + VERSION, CLR_BLACK);
        DlgText(Hps, Hh, X, 54, Acc('Environnement de d^eveloppement TypeScript'), CLR_BLACK);
        DlgText(Hps, Hh, X, 72, 'pour OS2-Zero : tsc, node et npm.', CLR_BLACK);
        DlgText(Hps, Hh, X, 96, 'Zero TypeScript (TSC.EXE) suit tsc ' + TSCVER, CLR_DARKRED);
        DlgText(Hps, Hh, X, 114, 'et peut comporter quelques ajouts ou', CLR_DARKRED);
        DlgText(Hps, Hh, X, 132, Acc('diff^erences par rapport ^a l''original.'), CLR_DARKRED);
        DlgText(Hps, Hh, X, 156, Acc('Cibles : JavaScript (ES5 ^a ESNext),'), CLR_BLACK);
        DlgText(Hps, Hh, X, 174, Acc('ex^ecutables OS/2, Windows et DOS.'), CLR_BLACK);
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
  AboutFr := OpenBox('TDABOUT', Acc('A propos de ') + PRODUCT, 496, 300, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

{ ==================================================================== }
{ Dialogues : saisie, ouverture, listes                                 }
{ ==================================================================== }

Var
  DlgWin : LongInt;                    { fenetre concernee (Enregistrer sous) }
  DlgItems : Array[0..511] Of String;  { elements de la liste }
  DlgNItems : LongInt;
  FirstOpen : Boolean;                 { premier Ouvrir : C:\TS }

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
    DM_NPXCMD : DlgHint := Acc('Ex. : cowsay Bonjour    -p typescript tsc -v');
    DM_NPMCMD : DlgHint := Acc('Ex. : ls    run build    install lodash');
    DM_DEPADD : DlgHint := Acc('Ex. : lodash    express@4    -D eslint');
    DM_ARGS : DlgHint := Acc('Ex. : --verbose fichier.txt "deux mots"');
  End;
  If Mode = DM_SAVEAS Then DlgWin := SrcWin;
  DlgFr := OpenBox('TDINPUT', Title, 480, 150, Cl);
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
  KnownExt := (E = '.JS') Or (E = '.MJS') Or (E = '.CJS') Or (E = '.TS') Or (E = '.MTS') Or (E = '.CTS') Or
              (E = '.JSX') Or (E = '.TSX') Or (E = '.JSON') Or (E = '.JSO') Or (E = '.MD') Or (E = '.TXT') Or
              (E = '.HTML') Or (E = '.HTM') Or (E = '.CSS') Or (E = '.ENV') Or (E = '.YML') Or (E = '.YAML') Or
              (E = '.CMD') Or (E = '.INI') Or (E = '.GITIGNORE') Or (E = '.NPMRC') Or (E = '.TES') Or (E = '.XML');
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
      If (UpStr(SR.Name) <> 'NODE_MODULES') Or ShowNM Then ListAdd('[' + SR.Name + ']');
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
        If KnownExt(E) Or (UpStr(N) = 'LICENSE') Or (UpStr(N) = 'DOCKERFILE') Then ListAdd(SR.Name);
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
  { premiere ouverture : le projet, sinon C:\TS (exemples), sinon C:\ }
  If FirstOpen Or (DlgDir = '') Or Not IsDir(DlgDir) Then
  Begin
    If ProjDir <> '' Then DlgDir := ProjDir
    Else If IsDir('C:\TS') Then DlgDir := 'C:\TS\' Else DlgDir := 'C:\';
    FirstOpen := False;
  End;
  If Mode = DM_DIR Then
  Begin
    If (ProjDir <> '') And IsDir(DirOf(Copy(ProjDir, 1, Length(ProjDir) - 1))) Then
      DlgDir := DirOf(Copy(ProjDir, 1, Length(ProjDir) - 1));
    DlgFr := OpenBox('TDOPEN', 'Ouvrir un dossier (projet)', 480, 370, Cl);
  End
  Else DlgFr := OpenBox('TDOPEN', 'Ouvrir un fichier', 480, 370, Cl);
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
  DlgFr := OpenBox('TDLIST', Acc('Fen^xtres'), 480, 300, Cl);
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

Procedure ProjNewDlg; Forward;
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
        If Not HasExt(S) Then S := S + UntExt(W);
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
    DM_ARGS :
      Begin
        CloseDlg;
        RunArgs := S;
        IniSave;
        RunFileCmd(CM_RUNFILE);
      End;
    DM_NPXCMD :
      Begin
        CloseDlg;
        If S = '' Then Exit;
        NpxLast := S;
        IniSave;
        If RunTool('npx', S, RunDirOf, RK_NPX) Then ;
      End;
    DM_NPMCMD :
      Begin
        CloseDlg;
        If S = '' Then Exit;
        If LowStr(Copy(S, 1, 4)) = 'npm ' Then S := Trim(Copy(S, 5, 255));
        NpmLast := S;
        IniSave;
        S := S + ' ';
        If (Copy(S, 1, 2) = 'i ') Or (Copy(S, 1, 8) = 'install ') Or (Copy(S, 1, 3) = 'un ') Or (Copy(S, 1, 3) = 'rm ') Or
           (Copy(S, 1, 10) = 'uninstall ') Or (Copy(S, 1, 7) = 'update ') Or (Copy(S, 1, 3) = 'up ') Or
           (Copy(S, 1, 5) = 'init ') Or (Copy(S, 1, 3) = 'ci ') Or (Copy(S, 1, 4) = 'pkg ') Or
           (Copy(S, 1, 8) = 'version ') Or (Copy(S, 1, 4) = 'add ') Then NpmCmd(Trim(S), RK_NPMPKG)
        Else NpmCmd(Trim(S), RK_NPM);
      End;
    DM_DEPADD :
      Begin
        CloseDlg;
        If S = '' Then Exit;
        { "-D nom" : dependance de developpement (passe tel quel a npm) }
        NpmCmd('install ' + S, RK_NPMPKG);
      End;
    DM_DEPADDDEV :
      Begin
        CloseDlg;
        If S <> '' Then NpmCmd('install -D ' + S, RK_NPMPKG);
      End;
    DM_OUTDIR :
      Begin
        CloseDlg;
        TsOutDir := S;
        IniSave;
        If S = '' Then StatusMsg := Acc('Fichiers produits ^a c^ot^e du source')
        Else StatusMsg := Acc('R^epertoire de sortie : ') + S + ' (--outDir)';
        MenuStates;
        RedrawStatus;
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
        If DlgMode = DM_DIR Then S := Acc('Dossier du projet (celui de package.json) :') Else S := 'Nom du fichier :';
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
  If Repl Then FindFr := OpenBox('TDFIND', 'Remplacer', 470, 196, Cl)
  Else FindFr := OpenBox('TDFIND', 'Rechercher', 470, 196, Cl);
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
    S := CtlText(OptCl, ID_ONODE); If S <> '' Then NodeFixed := FullPath(S) Else NodeFixed := '';
    S := CtlText(OptCl, ID_ONPM); If S <> '' Then NpmFixed := FullPath(S) Else NpmFixed := '';
    S := CtlText(OptCl, ID_ONPX); If S <> '' Then TscFixed := FullPath(S) Else TscFixed := '';
    NodeOpts := CtlText(OptCl, ID_OOPTS);
    RunArgs := CtlText(OptCl, ID_OARGS);
    Val(CtlText(OptCl, ID_OTAB), V, E);
    If (E = 0) And (V >= 1) And (V <= 8) Then TabSz := V;
    UseTabs := CtlChecked(OptCl, ID_OTABS);
    If CtlChecked(OptCl, ID_OTH1) Then Theme := 1
    Else If CtlChecked(OptCl, ID_OTH2) Then Theme := 2
    Else Theme := 0;
    SaveBeforeRun := CtlChecked(OptCl, ID_OSAVE);
    ClearOnRun := CtlChecked(OptCl, ID_OCLR);
    ShowLines := CtlChecked(OptCl, ID_OLINES);
    If ShowNM <> CtlChecked(OptCl, ID_ONM) Then
    Begin
      ShowNM := Not ShowNM;
      TreeBuild;
    End;
    IniSave;
    S := FindTool('tsc');
    If S = '' Then StatusMsg := Acc('Options enregistr^ees ; TSC.EXE introuvable')
    Else StatusMsg := Acc('Options enregistr^ees ; tsc : ') + S;
  End;
  KillBox(OptFr);
  OptFr := 0; OptCl := 0;
  Redraw;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Procedure OptDefaults(H : LongInt);
Begin
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_ONODE), Z(''));
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_ONPM), Z(''));
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_ONPX), Z(''));
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_OOPTS), Z(''));
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_OARGS), Z(''));
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_OTAB), Z('2'));
  SetCheck(H, ID_OTABS, False);
  SetCheck(H, ID_OTH0, True); SetCheck(H, ID_OTH1, False); SetCheck(H, ID_OTH2, False);
  SetCheck(H, ID_OSAVE, True); SetCheck(H, ID_OCLR, False); SetCheck(H, ID_ONM, False);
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
        Dummy := WinCreateWindow(H, WC_STATIC, Z(Acc('Programmes (vide : r^epertoire de l''EDI, C:\, PATH)')),
                                 WS_VISIBLE Or SS_GROUPBOX, 8, 286, 470, 104, H, HWND_TOP, ID_OGRP, 0, 0);
        Dummy := MkEntry(H, ID_ONODE, 176, 350, 290, NodeFixed);
        Dummy := MkEntry(H, ID_ONPM, 176, 324, 290, NpmFixed);
        Dummy := MkEntry(H, ID_ONPX, 176, 298, 290, TscFixed);
        Dummy := MkEntry(H, ID_OOPTS, 176, 258, 300, NodeOpts);
        Dummy := MkEntry(H, ID_OARGS, 176, 232, 300, RunArgs);
        Dummy := MkEntry(H, ID_OTAB, 176, 206, 36, IStr(TabSz));
        Dummy := MkCheck(H, ID_OTABS, 228, 204, 250, 'Tabulations (fichier)', UseTabs);
        Dummy := WinCreateWindow(H, WC_STATIC, Z(Acc('Th^gme de couleurs')), WS_VISIBLE Or SS_GROUPBOX,
                                 8, 146, 470, 48, H, HWND_TOP, ID_OGRP2, 0, 0);
        Dummy := MkRadio(H, ID_OTH0, 20, 154, 140, 'Standard', Theme = 0, True);
        Dummy := MkRadio(H, ID_OTH1, 170, 154, 140, 'Papier', Theme = 1, False);
        Dummy := MkRadio(H, ID_OTH2, 320, 154, 150, 'Sans coloration', Theme = 2, False);
        Dummy := MkCheck(H, ID_OSAVE, 12, 114, 230, Acc('Enregistrer avant F5'), SaveBeforeRun);
        Dummy := MkCheck(H, ID_OCLR, 248, 114, 230, Acc('Effacer la Sortie'), ClearOnRun);
        Dummy := MkCheck(H, ID_OLINES, 12, 90, 230, Acc('Num^eros de ligne'), ShowLines);
        Dummy := MkCheck(H, ID_ONM, 248, 90, 230, 'Montrer node_modules', ShowNM);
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
        DlgText(Hps, Hh, 20, Hh - 368, 'node (NODE.EXE) :', CLR_BLACK);
        DlgText(Hps, Hh, 20, Hh - 342, 'npm (NPM.EXE) :', CLR_BLACK);
        DlgText(Hps, Hh, 20, Hh - 316, 'tsc (TSC.EXE) :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 276, 'Options de node :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 250, 'Arguments (F5) :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 224, 'Tabulations :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 72, Acc('Police : syst^gme 8 x 16 (la police ^a chasse fixe de PM).'), CLR_DARKGRAY);
        DlgText(Hps, Hh, 12, Hh - 54, Acc('R^eglages gard^es dans OS2.INI (application TSDEV).'), CLR_DARKGRAY);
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
  OptFr := OpenBox('TDOPTS', 'Options de TypeScript Developer', 494, 430, Cl);
  If OptCl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(OptCl, ID_ONODE));
End;

{ ==================================================================== }
{ Nouveau projet                                                        }
{ ==================================================================== }

Var NpTpl : LongInt;

Procedure NpClose(Ok : Boolean);
Var N, D : String; T : LongInt;
Begin
  If NpFr = 0 Then Exit;
  N := CtlText(NpCl, ID_PNAME);
  D := CtlText(NpCl, ID_PDIR);
  T := WinSendMsg(WinWindowFromID(NpCl, ID_PLIST), LM_QUERYSELECTION, -1, 0);
  If (T < 0) Or (T >= NTPL) Then T := 0;
  If Ok And (N = '') Then
  Begin
    ShowMsg('Donnez un nom au projet.', 'Nouveau projet', MB_OK Or MB_WARNING);
    Exit;
  End;
  KillBox(NpFr);
  NpFr := 0; NpCl := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If Ok Then
  Begin
    NpTpl := T;
    ProjNew(D, N, T);
  End;
End;

{ dossier parent par defaut : D:\ (disque virtuel du CD) si C:\ est en
  lecture seule }
Function DefParent : String;
Begin
  If (ProjDir <> '') And (Length(ProjDir) > 3) Then DefParent := DirOf(Copy(ProjDir, 1, Length(ProjDir) - 1))
  Else If DirWritable('C:\') Then
  Begin
    If IsDir('C:\PROJETS') Then DefParent := 'C:\PROJETS\' Else DefParent := 'C:\';
  End
  Else If DirWritable('D:\') Then DefParent := 'D:\'
  Else DefParent := WorkDir;
End;

Function NpProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, Lb, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  NpProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        NpCl := H;
        Dummy := MkEntry(H, ID_PNAME, 160, 300, 300, 'mon-projet');
        Dummy := MkEntry(H, ID_PDIR, 160, 274, 300, DefParent);
        Lb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 160, 132, 300, 110, H, HWND_TOP, ID_PLIST, 0, 0);
        For K := 0 To NTPL - 1 Do Dummy := WinSendMsg(Lb, LM_INSERTITEM, -1, Z(TplName(K)));
        Dummy := WinSendMsg(Lb, LM_SELECTITEM, NpTpl, 1);
        Dummy := MkButton(H, ID_DOK, 196, 10, 84, 'Cr' + #130 + 'er', True);
        Dummy := MkButton(H, ID_DCANCEL, 288, 10, 84, 'Annuler', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DlgText(Hps, Hh, 12, Hh - 318, 'Nom du projet :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 292, 'Dans le dossier :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 260, Acc('Mod^gle :'), CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 128, Acc('Le projet est cr^e^e dans un dossier ^a son nom :'), CLR_DARKGRAY);
        DlgText(Hps, Hh, 12, Hh - 110, Acc('package.json, sources (tsconfig.json) et README.md.'), CLR_DARKGRAY);
        DlgText(Hps, Hh, 12, Hh - 92, Acc('Serveur Express : npm install express est lanc^e'), CLR_DARKGRAY);
        DlgText(Hps, Hh, 12, Hh - 74, Acc('ensuite (il faut le r^eseau).'), CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_PLIST) And (Hi16(Mp1) = LN_ENTER) Then NpClose(True);
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then NpClose(True) Else NpClose(False);
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then NpClose(False)
      Else If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then NpClose(True)
      Else NpProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : NpClose(False);
  Else
    NpProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ProjNewDlg;
Var Cl : LongInt;
Begin
  If NpFr <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, NpFr);
    Exit;
  End;
  NpFr := OpenBox('TDNEWP', 'Nouveau projet', 480, 370, Cl);
  If NpCl <> 0 Then
  Begin
    Dummy := WinSendMsg(WinWindowFromID(NpCl, ID_PNAME), EM_SETSEL, 10 Shl 16, 0);
    Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(NpCl, ID_PNAME));
  End;
End;

{ ==================================================================== }
{ Carnet des proprietes de package.json (a la facon des carnets du      }
{ Workplace Shell : reliure a spirale, onglets a droite)                }
{ ==================================================================== }
{ Les champs ne sont reecrits dans package.json que s'ils ont change : un
  champ d'une autre forme (auteur en objet, depot en chaine...) reste tel
  quel. Les autres clefs du fichier sont gardees, dans leur ordre. }

Const
  NBFLD = 10;                            { champs : voir NbLabel }
  NBTABS = 3;
  ID_NB0 = 900;                        { controles de la page : 900..929 }
  ID_NBTYPE0 = 920; ID_NBTYPE1 = 921; ID_NBPRIV = 922;
  ID_NBLIST = 923; ID_NBSNAME = 924; ID_NBSCMD = 925; ID_NBSADD = 926; ID_NBSDEL = 927;
  ID_NBTEXT = 940;

Var
  NbTab : LongInt;
  NbF, NbOrig : Array[0..NBFLD - 1] Of String;
  NbType, NbTypeOrig : LongInt;        { 0 commonjs, 1 module }
  NbPriv, NbPrivOrig, NbScMod, NbNew : Boolean;
  NbScN : LongInt;
  NbScName : Array[0..MAXSC - 1] Of String[60];
  NbScCmd : Array[0..MAXSC - 1] Of String;

Function NbLabel(I : LongInt) : String;
Begin
  Case I Of
    0 : NbLabel := 'Nom (name) :';
    1 : NbLabel := 'Version :';
    2 : NbLabel := 'Description :';
    3 : NbLabel := Acc('Entr^ee (main) :');
    4 : NbLabel := 'Licence :';
    5 : NbLabel := 'Auteur :';
    6 : NbLabel := 'Node (engines) :';
    7 : NbLabel := Acc('Mots-clefs :');
    8 : NbLabel := Acc('Page d''accueil :');
  Else
    NbLabel := Acc('D^ep^ot git :');
  End;
End;

Function TabName(T : LongInt) : String;
Begin
  Case T Of
    0 : TabName := Acc('G^en^eral');
    1 : TabName := 'Scripts';
  Else
    TabName := 'Divers';
  End;
End;

{ champs de la page T : premier et dernier indice dans NbF }
Procedure PageFields(T : LongInt; Var A, B : LongInt);
Begin
  If T = 0 Then Begin A := 0; B := 5; End
  Else If T = 2 Then Begin A := 6; B := 9; End
  Else Begin A := 0; B := -1; End;
End;

Function NbH : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  Dummy := WinQueryWindowRect(NbCl, LongInt(@Rc));
  NbH := Rc[3];
End;

Function NbW : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  Dummy := WinQueryWindowRect(NbCl, LongInt(@Rc));
  NbW := Rc[2];
End;

{ lire les controles de la page affichee }
Procedure NbRead;
Var A, B, K : LongInt;
Begin
  If NbCl = 0 Then Exit;
  PageFields(NbTab, A, B);
  For K := A To B Do
    If WinWindowFromID(NbCl, ID_NB0 + K) <> 0 Then NbF[K] := CtlText(NbCl, ID_NB0 + K);
  If NbTab = 0 Then
  Begin
    If CtlChecked(NbCl, ID_NBTYPE1) Then NbType := 1 Else NbType := 0;
    NbPriv := CtlChecked(NbCl, ID_NBPRIV);
  End;
End;

Procedure NbFillScripts;
Var Lb, K : LongInt; S : String;
Begin
  Lb := WinWindowFromID(NbCl, ID_NBLIST);
  If Lb = 0 Then Exit;
  Dummy := WinSendMsg(Lb, LM_DELETEALL, 0, 0);
  For K := 0 To NbScN - 1 Do
  Begin
    S := NbScName[K];
    While Length(S) < 12 Do S := S + ' ';
    S := S + ' ' + NbScCmd[K];
    Dummy := WinSendMsg(Lb, LM_INSERTITEM, -1, Z(Copy(S, 1, 200)));
  End;
End;

{ controles de la page NbTab (coordonnees de PM : depuis le bas) }
Procedure NbBuild;
Var K, A, B, Hh, Pr, Y : LongInt;
Begin
  If NbCl = 0 Then Exit;
  For K := ID_NB0 To ID_NB0 + 29 Do
    If WinWindowFromID(NbCl, K) <> 0 Then Dummy := WinDestroyWindow(WinWindowFromID(NbCl, K));
  Hh := NbH;
  Pr := NbW - 120;
  PageFields(NbTab, A, B);
  Y := 30;
  For K := A To B Do
  Begin
    Dummy := MkEntry(NbCl, ID_NB0 + K, 228, Hh - Y - 18, Pr - 240, NbF[K]);
    Y := Y + 28;
  End;
  If NbTab = 0 Then
  Begin
    Dummy := MkRadio(NbCl, ID_NBTYPE0, 228, Hh - Y - 22, 120, 'CommonJS', NbType = 0, True);
    Dummy := MkRadio(NbCl, ID_NBTYPE1, 228 + 124, Hh - Y - 22, 120, 'Module ES', NbType = 1, False);
    Y := Y + 30;
    Dummy := MkCheck(NbCl, ID_NBPRIV, 228, Hh - Y - 22, 220, Acc('Priv^e (non publi^e)'), NbPriv);
  End
  Else If NbTab = 1 Then
  Begin
    Dummy := WinCreateWindow(NbCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 44, Hh - 30 - 150, Pr - 56, 150,
                             NbCl, HWND_TOP, ID_NBLIST, 0, 0);
    NbFillScripts;
    Dummy := MkEntry(NbCl, ID_NBSNAME, 148, Hh - 192 - 18, Pr - 160, '');
    Dummy := MkEntry(NbCl, ID_NBSCMD, 148, Hh - 218 - 18, Pr - 160, '');
    Dummy := MkButton(NbCl, ID_NBSADD, 148, Hh - 250 - 26, 150, 'Ajouter / modifier', False);
    Dummy := MkButton(NbCl, ID_NBSDEL, 306, Hh - 250 - 26, 100, 'Supprimer', False);
  End;
  Dummy := WinInvalidateRect(NbCl, 0, 1);
  If WinWindowFromID(NbCl, ID_NB0 + A) <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(NbCl, ID_NB0 + A))
  Else If WinWindowFromID(NbCl, ID_NBLIST) <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(NbCl, ID_NBLIST));
End;

Procedure NbSelect(T : LongInt);
Begin
  If (T < 0) Or (T >= NBTABS) Or (T = NbTab) Then Exit;
  NbRead;
  NbTab := T;
  NbBuild;
End;

{ rectangle de l'onglet T (depuis le haut) }
Procedure TabRect(T, W : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Begin
  X1 := W - 116 + T * 2; X2 := W - 8;
  Y1 := 12 + T * 28; Y2 := Y1 + 24;
End;

Procedure NbPaint(H : LongInt);
Var Hps, K, X1, Y1, X2, Y2, Pr, Hh, Wd, Bt, A, B, Y : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  Hh := Rc[3]; Wd := Rc[2];
  Pr := Wd - 120;
  Bt := Hh - 46;                       { bas des pages (boutons dessous) }
  { pages (avec l'epaisseur du carnet) et reliure a spirale }
  FBox(Hps, Hh, 30, 4, Pr + 4, Bt - 6, CLR_PALEGRAY, CLR_DARKGRAY);
  FBox(Hps, Hh, 27, 7, Pr + 1, Bt - 3, CLR_PALEGRAY, CLR_DARKGRAY);
  FBox(Hps, Hh, 24, 10, Pr - 2, Bt, CLR_PALEGRAY, CLR_BLACK);
  K := 18;
  While K < Bt - 12 Do
  Begin
    FBox(Hps, Hh, 6, K, 30, K + 6, CLR_PALEGRAY, CLR_DARKGRAY);
    ALn(Hps, Hh, 7, K + 1, 29, K + 1, CLR_WHITE);
    K := K + 16;
  End;
  { onglets }
  For K := 0 To NBTABS - 1 Do
  Begin
    TabRect(K, Wd, X1, Y1, X2, Y2);
    If K = NbTab Then
    Begin
      FBox(Hps, Hh, Pr - 3, Y1, X2, Y2, CLR_PALEGRAY, CLR_BLACK);
      ALn(Hps, Hh, Pr - 2, Y1 + 1, Pr - 2, Y2 - 2, CLR_PALEGRAY);
    End
    Else FBox(Hps, Hh, X1, Y1, X2, Y2, CLR_PALEGRAY, CLR_DARKGRAY);
    ALn(Hps, Hh, X1 + 1, Y1 + 1, X2 - 2, Y1 + 1, CLR_WHITE);
    DlgText(Hps, Hh, X1 + 8, Y1 + 4, TabName(K), CLR_BLACK);
  End;
  S := TabName(NbTab) + ' - Page ' + IStr(NbTab + 1) + ' sur ' + IStr(NBTABS);
  DlgText(Hps, Hh, Pr - 8 - Length(S) * CHW, Bt - 24, S, CLR_BLACK);
  { textes de la page }
  PageFields(NbTab, A, B);
  Y := 30;
  For K := A To B Do
  Begin
    DlgText(Hps, Hh, 44, Y + 1, NbLabel(K), CLR_DARKBLUE);
    Y := Y + 28;
  End;
  If NbTab = 0 Then
  Begin
    DlgText(Hps, Hh, 44, Y + 3, 'Type de module :', CLR_DARKBLUE);
    DlgText(Hps, Hh, 44, Y + 66, Acc('"type" : modules ES (import) ou CommonJS (require).'), CLR_DARKGRAY);
  End
  Else If NbTab = 1 Then
  Begin
    DlgText(Hps, Hh, 44, 193, 'Nom :', CLR_DARKBLUE);
    DlgText(Hps, Hh, 44, 219, 'Commande :', CLR_DARKBLUE);
    DlgText(Hps, Hh, 44, 290, 'npm run <nom> lance la commande dans le dossier', CLR_DARKGRAY);
    DlgText(Hps, Hh, 44, 308, Acc('du projet (node_modules\.bin dans le PATH).'), CLR_DARKGRAY);
  End
  Else
  Begin
    DlgText(Hps, Hh, 44, Y + 10, Acc('Ex. : >=18 pour engines.node ; les autres'), CLR_DARKGRAY);
    DlgText(Hps, Hh, 44, Y + 28, Acc('cl^es de package.json sont gard^ees.'), CLR_DARKGRAY);
  End;
  Dummy := WinEndPaint(Hps);
End;

Procedure NbScriptsAction(Id : LongInt);
Var N, C : String; K, I : LongInt;
Begin
  If Id = ID_NBSADD Then
  Begin
    N := CtlText(NbCl, ID_NBSNAME);
    C := CtlText(NbCl, ID_NBSCMD);
    If N = '' Then Exit;
    I := -1;
    For K := 0 To NbScN - 1 Do If NbScName[K] = N Then I := K;
    If I < 0 Then
    Begin
      If NbScN >= MAXSC Then Exit;
      I := NbScN;
      Inc(NbScN);
    End;
    NbScName[I] := N; NbScCmd[I] := C;
    NbScMod := True;
    NbFillScripts;
  End
  Else
  Begin
    I := WinSendMsg(WinWindowFromID(NbCl, ID_NBLIST), LM_QUERYSELECTION, -1, 0);
    If (I < 0) Or (I >= NbScN) Then Exit;
    For K := I To NbScN - 2 Do
    Begin
      NbScName[K] := NbScName[K + 1]; NbScCmd[K] := NbScCmd[K + 1];
    End;
    Dec(NbScN);
    NbScMod := True;
    NbFillScripts;
  End;
End;

Procedure NbClose;
Begin
  If NbFr = 0 Then Exit;
  KillBox(NbFr);
  NbFr := 0; NbCl := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ relire dans l'editeur un package.json ouvert et non modifie }
Procedure ReloadOpenDoc(N : String);
Var W, L, Y : LongInt;
Begin
  W := FindDoc(N);
  If (W < 0) Or Wins[W].Modified Then Exit;
  Y := Wins[W].CY; L := Wins[W].TopL;
  DocFree(W);
  If DocInit(W, 512) Then
  Begin
    If LoadFile(W, N) Then ;
    Wins[W].CY := MinI(Y, Wins[W].NLines - 1); Wins[W].CX := 0; Wins[W].TopL := L;
    Wins[W].StValid := 0;
    UndoFree(W);
  End;
End;

{ ecrire les champs dans package.json }
Function NbSave : Boolean;
Var N, S, T : String; K, R, I, P : LongInt; Ok : Boolean;
Begin
  NbSave := False;
  NbRead;
  N := ProjDir + 'package.json';
  If FileExists(N) Then
  Begin
    If Not JLoad(N) Then
    Begin
      ShowMsg(Acc('package.json illisible (') + JErr + Acc(') : modifiez-le comme texte.'), 'package.json', MB_OK Or MB_ERROR);
      Exit;
    End;
  End
  Else
  Begin
    JN := 0; JIndent := '  '; JCrlf := False;
    If JNew(JT_OBJ, -1, '') < 0 Then Exit;
  End;
  If (NbF[0] <> NbOrig[0]) Or NbNew Then JSet(0, 'name', PkgNameOf(NbF[0]), False);
  If (NbF[1] <> NbOrig[1]) Or NbNew Then JSet(0, 'version', NbF[1], True);
  If (NbF[2] <> NbOrig[2]) Or NbNew Then JSet(0, 'description', NbF[2], True);
  If (NbF[3] <> NbOrig[3]) Or NbNew Then JSet(0, 'main', NbF[3], True);
  If (NbF[4] <> NbOrig[4]) Or NbNew Then JSet(0, 'license', NbF[4], True);
  If (NbF[5] <> NbOrig[5]) Or NbNew Then JSet(0, 'author', NbF[5], True);
  If (NbType <> NbTypeOrig) Or NbNew Then
  Begin
    If NbType = 1 Then JSet(0, 'type', 'module', False) Else JSet(0, 'type', 'commonjs', False);
  End;
  If NbPriv <> NbPrivOrig Then
  Begin
    I := JFind(0, 'private');
    If NbPriv Then
    Begin
      If I < 0 Then I := JNew(JT_WORD, 0, 'private');
      If I >= 0 Then Begin JType[I] := JT_WORD; JVal[I] := 'true'; End;
    End
    Else If I >= 0 Then JRemove(I);
  End;
  If NbF[6] <> NbOrig[6] Then
  Begin
    R := JObj(0, 'engines');
    JSet(R, 'node', NbF[6], True);
    If (R >= 0) And (JFirst[R] < 0) Then JRemove(R);
  End;
  If NbF[7] <> NbOrig[7] Then
  Begin
    I := JFind(0, 'keywords');
    If I >= 0 Then JRemove(I);
    R := JNew(JT_ARR, 0, 'keywords');
    S := NbF[7];
    While (S <> '') And (R >= 0) Do
    Begin
      P := Pos(',', S);
      If P = 0 Then P := Length(S) + 1;
      T := Trim(Copy(S, 1, P - 1));
      S := Copy(S, P + 1, 255);
      If T <> '' Then
      Begin
        I := JNew(JT_STR, R, '');
        If I >= 0 Then JVal[I] := JEncode(T);
      End;
    End;
  End;
  If NbF[8] <> NbOrig[8] Then JSet(0, 'homepage', NbF[8], True);
  If NbF[9] <> NbOrig[9] Then
  Begin
    If NbF[9] = '' Then
    Begin
      I := JFind(0, 'repository');
      If I >= 0 Then JRemove(I);
    End
    Else
    Begin
      R := JObj(0, 'repository');
      JSet(R, 'type', 'git', False);
      JSet(R, 'url', NbF[9], False);
    End;
  End;
  If NbScMod Or NbNew Then
  Begin
    R := JObj(0, 'scripts');
    If R >= 0 Then
    Begin
      JFirst[R] := -1;
      For K := 0 To NbScN - 1 Do
      Begin
        I := JNew(JT_STR, R, JEncode(NbScName[K]));
        If I >= 0 Then JVal[I] := JEncode(NbScCmd[K]);
      End;
    End;
  End;
  If JErr <> '' Then
  Begin
    ShowMsg(Acc('package.json : ') + JErr + '.', 'package.json', MB_OK Or MB_ERROR);
    Exit;
  End;
  Ok := JSave(N);
  If Not Ok Then
  Begin
    ShowMsg(Acc('Impossible d''^ecrire ') + N + '.', 'package.json', MB_OK Or MB_ERROR);
    Exit;
  End;
  ReloadOpenDoc(N);
  ProjReload(True);
  StatusMsg := Acc('package.json enregistr^e.');
  NbSave := True;
End;

Function NbProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var K, X1, Y1, X2, Y2, Mx, My, I : LongInt;
Begin
  NbProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        NbCl := H;
        Dummy := MkButton(H, ID_DOK, 30, 10, 100, 'Enregistrer', True);
        Dummy := MkButton(H, ID_DCANCEL, 138, 10, 90, 'Annuler', False);
        Dummy := MkButton(H, ID_NBTEXT, 236, 10, 150, 'Modifier le texte', False);
      End;
    WM_PAINT : NbPaint(H);
    WM_BUTTON1DOWN :
      Begin
        Mx := S16(Lo16(Mp1)); My := NbH - 1 - S16(Hi16(Mp1));
        For K := 0 To NBTABS - 1 Do
        Begin
          TabRect(K, NbW, X1, Y1, X2, Y2);
          If (Mx >= X1) And (Mx < X2) And (My >= Y1) And (My < Y2) Then NbSelect(K);
        End;
        NbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_NBLIST) And (Hi16(Mp1) = LN_SELECT) Then
      Begin
        I := WinSendMsg(WinWindowFromID(H, ID_NBLIST), LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < NbScN) Then
        Begin
          Dummy := WinSetWindowText(WinWindowFromID(H, ID_NBSNAME), Z(NbScName[I]));
          Dummy := WinSetWindowText(WinWindowFromID(H, ID_NBSCMD), Z(NbScCmd[I]));
        End;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_DOK : If NbSave Then NbClose;
        ID_NBSADD, ID_NBSDEL : NbScriptsAction(Lo16(Mp1));
        ID_NBTEXT :
          Begin
            NbClose;
            If ProjDir <> '' Then
              If OpenDoc(ProjDir + 'package.json', False) >= 0 Then ;
          End;
      Else
        NbClose;
      End;
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then NbClose
      Else If KeyDown(Mp1) And ((Lo16(Mp1) And KC_CTRL) <> 0) And (Hi16(Mp2) = VK_PAGEDOWN) Then NbSelect((NbTab + 1) Mod NBTABS)
      Else If KeyDown(Mp1) And ((Lo16(Mp1) And KC_CTRL) <> 0) And (Hi16(Mp2) = VK_PAGEUP) Then NbSelect((NbTab + NBTABS - 1) Mod NBTABS)
      Else NbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : NbClose;
  Else
    NbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ouvrir le carnet (projet ouvert) }
Procedure ShowBook;
Var Cl, K, I, R : LongInt; S : String;
Begin
  If ProjDir = '' Then
  Begin
    ShowMsg(Acc('Aucun projet : Projet, Nouveau projet ou Ouvrir un dossier.'), 'package.json', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If NbFr <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, NbFr);
    Exit;
  End;
  NbNew := Not FileExists(ProjDir + 'package.json');
  For K := 0 To NBFLD - 1 Do NbF[K] := '';
  NbType := 0; NbPriv := False; NbScN := 0; NbScMod := False;
  If NbNew Then
  Begin
    NbF[0] := PkgNameOf(NameOf(Copy(ProjDir, 1, Length(ProjDir) - 1)));
    NbF[1] := '1.0.0'; NbF[3] := 'index.js'; NbF[4] := 'ISC';
    NbScName[0] := 'test'; NbScCmd[0] := 'node --test'; NbScN := 1;
  End
  Else
  Begin
    If Not JLoad(ProjDir + 'package.json') Then
    Begin
      ShowMsg(Acc('package.json illisible (') + JErr + Acc(') : il s''ouvre comme texte.'), 'package.json', MB_OK Or MB_WARNING);
      If OpenDoc(ProjDir + 'package.json', False) >= 0 Then ;
      Exit;
    End;
    NbF[0] := JGet(0, 'name'); NbF[1] := JGet(0, 'version'); NbF[2] := JGet(0, 'description');
    NbF[3] := JGet(0, 'main'); NbF[4] := JGet(0, 'license'); NbF[5] := JGet(0, 'author');
    NbF[6] := JGet(JFind(0, 'engines'), 'node');
    NbF[8] := JGet(0, 'homepage');
    R := JFind(0, 'repository');
    If (R >= 0) And (JType[R] = JT_OBJ) Then NbF[9] := JGet(R, 'url') Else NbF[9] := JGet(0, 'repository');
    R := JFind(0, 'keywords');
    S := '';
    If (R >= 0) And (JType[R] = JT_ARR) Then
    Begin
      I := JFirst[R];
      While I >= 0 Do
      Begin
        If S <> '' Then S := S + ', ';
        S := S + JDecode(JVal[I]);
        I := JNext[I];
      End;
    End;
    NbF[7] := S;
    If JGet(0, 'type') = 'module' Then NbType := 1;
    NbPriv := JGet(0, 'private') = 'true';
    R := JFind(0, 'scripts');
    If (R >= 0) And (JType[R] = JT_OBJ) Then
    Begin
      I := JFirst[R];
      While (I >= 0) And (NbScN < MAXSC) Do
      Begin
        NbScName[NbScN] := JDecode(JKey[I]);
        NbScCmd[NbScN] := JDecode(JVal[I]);
        Inc(NbScN);
        I := JNext[I];
      End;
    End;
  End;
  For K := 0 To NBFLD - 1 Do NbOrig[K] := NbF[K];
  If NbNew Then For K := 0 To NBFLD - 1 Do NbOrig[K] := '';
  NbTypeOrig := NbType; NbPrivOrig := NbPriv;
  NbTab := 0;
  If NbNew Then S := Acc('package.json (nouveau) - propri^et^es')
  Else S := 'package.json - ' + NbF[0];
  NbFr := OpenBox('TDBOOK', S, 560, 420, Cl);
  If NbCl <> 0 Then NbBuild;
End;

{ ==================================================================== }
{ Fichier, Telecharger un projet : depots Git (GIT.EXE clone / pull)    }
{ ==================================================================== }
{ La boite "Telecharger des projets" (non modale, comme les autres) liste
  des depots Git : nom, adresse du depot, dossier de destination. Le
  projet predefini corail-TypeBlue (utilitaires en ligne de commande
  ecrits en TypeScript, un fichier par commande, depot de l'auteur) va
  dans C:\SOURCE\corail-TypeBlue. (Demande 382 ; meme boite que Node.js
  Developer, demande 357, et que Rust Developer, demande 378.)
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
  OS2.INI, application TSDEV : GitProjects (nombre), GitNName, GitNUrl,
  GitNDir ; sans GitProjects (liste jamais enregistree), le projet
  predefini. Supprimer retire un projet de la liste sans effacer de
  fichier. Ajouter... et Modifier... ouvrent une petite boite (nom,
  adresse, dossier) : le nom est deduit de l'adresse, le dossier de
  C:\SOURCE\nom, tant qu'on ne les a pas tapes. }

Const
  MAXGP = 16;                          { projets de la liste }
  GP_ROOT = 'C:\SOURCE\';              { dossier des projets telecharges }
  GP_DEFNAME = 'corail-TypeBlue';
  GP_DEFURL = 'https://github.com/gladir/corail-TypeBlue';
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

{ dossier de destination : chemin complet (X:\...), sans \ final, avec sa
  casse (pas de FExpand, qui peut tout mettre en majuscules : sur HPFS, le
  dossier doit s'appeler C:\SOURCE\corail-TypeBlue) ; '' : incorrect }
Function GpDest(D : String) : String;
Var K : LongInt;
Begin
  D := Trim(D);
  For K := 1 To Length(D) Do If D[K] = '/' Then D[K] := '\';
  D := NoSlash(D);
  If (Length(D) <= 3) Or (D[2] <> ':') Or (D[3] <> '\') Or (Pos('"', D) > 0) Or (Pos('*', D) > 0) Or
     (Pos('?', D) > 0) Or (Pos('\..', D) > 0) Then D := '';
  GpDest := D;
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
  D := GpDest(GpDir[K]);
  If D = '' Then GpStateOf := Acc('dossier de destination incorrect (Modifier...)')
  Else If IsDir(D + '\.git') Then GpStateOf := Acc('d^ej^a t^el^echarg^e (d^ep^ot git) : T^el^echarger le met ^a jour')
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
  D := GpDest(D);
  If D = '' Then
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
  If K = 0 Then GeFr := OpenBox('TDGITED', 'Ajouter un projet', 524, 206, Cl)
  Else GeFr := OpenBox('TDGITED', 'Modifier le projet', 524, 206, Cl);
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
  boite de message (en mode /TEST, le texte seul, dans LBuf) }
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
    { le gras du Markdown (**...**) n'a pas de sens dans une boite de message }
    While Pos('**', S) > 0 Do S := Copy(S, 1, Pos('**', S) - 1) + Copy(S, Pos('**', S) + 2, 255);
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
  D := GpDest(GpDir[K]);
  If D = '' Then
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
  GpFr := OpenBox('TDGIT', Acc('T^el^echarger des projets'), 592, 376, Cl);
  If GpFr = 0 Then Exit;
  GpFill;
  If GpLb <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, GpLb);
End;

{ ==================================================================== }
{ Menus (gabarit construit en memoire, puis WinCreateMenu)              }
{ ==================================================================== }

Const
  CM_DEPADDDEV = 535;
  CM_NPMRUNNONE = 557;
  CM_TREERUN = 813;
  CM_PRECMENU2 = 416;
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

{ Projet, Dossiers recents }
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

{ npm, run : les scripts du projet }
Procedure UpdateNpmRunMenu;
Var Sub, K : LongInt;
Begin
  Sub := SubMenu(CM_NPMRUNMENU);
  If Sub = 0 Then Exit;
  For K := CM_NPMRUN0 To CM_NPMRUNNONE Do Dummy := WinSendMsg(Sub, MM_DELETEITEM, K, 0);
  For K := 0 To MinI(ScN, 16) - 1 Do
    MenuInsert(Sub, MIS_TEXT, 0, CM_NPMRUN0 + K, Copy(ScName[K] + Chr(9) + ScCmd[K], 1, 60));
  If ScN = 0 Then MenuInsert(Sub, MIS_TEXT, MIA_DISABLED, CM_NPMRUNNONE, '(aucun script)');
End;

Procedure MenuStates;
Var W, K : LongInt;
Begin
  W := SrcWin;
  MenuAttr(CM_STOP, MIA_DISABLED, Not RunBusy);
  For K := 0 To NTARGET - 1 Do MenuAttr(CM_TG0 + K, MIA_CHECKED, TsTarget = K);
  MenuAttr(CM_OPTDECL, MIA_CHECKED, TsDecl);
  MenuAttr(CM_OPTMAP, MIA_CHECKED, TsMap);
  MenuAttr(CM_OPTSTRICT, MIA_CHECKED, TsStrict);
  MenuAttr(CM_OPTNOEMIT, MIA_CHECKED, TsNoEmit);
  MenuAttr(CM_OPTNOCHECK, MIA_CHECKED, TsNoCheck);
  MenuAttr(CM_OPTRMC, MIA_CHECKED, TsRmCmt);
  MenuAttr(CM_VTOOL, MIA_CHECKED, ShowTool);
  MenuAttr(CM_VSTATUS, MIA_CHECKED, ShowStatus);
  MenuAttr(CM_VLINES, MIA_CHECKED, ShowLines);
  MenuAttr(CM_PCLOSE, MIA_DISABLED, ProjDir = '');
  MenuAttr(CM_FDCLOSE, MIA_DISABLED, ProjDir = '');
  MenuAttr(CM_PKGBOOK, MIA_DISABLED, ProjDir = '');
  MenuAttr(CM_PKGTEXT, MIA_DISABLED, ProjDir = '');
  MenuAttr(CM_PREFRESH, MIA_DISABLED, ProjDir = '');
  MenuAttr(CM_EOLLF, MIA_CHECKED, (W >= 0) And (Wins[W].Eol = EL_LF));
  MenuAttr(CM_EOLCRLF, MIA_CHECKED, (W >= 0) And (Wins[W].Eol = EL_CRLF));
  MenuAttr(CM_ENCUTF8, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_UTF8));
  MenuAttr(CM_ENCBOM, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_BOM));
  MenuAttr(CM_ENC850, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_850));
End;

Function FTplName(I : LongInt) : String;
Begin
  Case I Of
    0 : FTplName := 'Programme ~TypeScript (.ts)';
    1 : FTplName := '~Classes et interfaces (.ts)';
    2 : FTplName := '~Module (export, .ts)';
    3 : FTplName := Acc('Fichier de ~d^eclarations (.d.ts)');
    4 : FTplName := 'Projet ~tsconfig.json';
  Else
    FTplName := 'Script ~JavaScript (.js)';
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
  For K := 0 To NFTPL - 1 Do MItem(MIS_TEXT, 0, CM_TPL0 + K, FTplName(K));
  MenuEnd(H2);
  MItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir...' + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT, 0, CM_SAMPLES, '~Exemples (C:\TS)...');
  MItem(MIS_TEXT, 0, CM_OPENDIR, 'Ouvrir un ~dossier...');
  MItem(MIS_TEXT, 0, CM_FDCLOSE, 'Fermer ~le dossier');
  MSep;
  { demande 382 : depots Git a telecharger (boite Telecharger des projets) }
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
  MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter' + Chr(9) + 'Ctrl+/');
  MItem(MIS_TEXT, 0, CM_UNCOMMENT, Acc('~D^ecommenter') + Chr(9) + 'Ctrl+Maj+/');
  MItem(MIS_TEXT, 0, CM_INDENT, '~Indenter' + Chr(9) + 'Tab');
  MItem(MIS_TEXT, 0, CM_UNINDENT, Acc('D^esi~ndenter') + Chr(9) + 'Maj+Tab');
  MSep;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_EOLMENU, '~Fins de ligne');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_EOLLF, '~LF (Unix, Node.js)');
  MItem(MIS_TEXT, 0, CM_EOLCRLF, '~CR LF (OS/2, DOS)');
  MenuEnd(H2);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_ENCMENU, '~Encodage');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_ENCUTF8, '~UTF-8');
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
  MItem(MIS_TEXT, 0, CM_MATCH, 'Accolade ~correspondante' + Chr(9) + 'Ctrl+M');
  MenuEnd(H1);
  { Affichage }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, '~Affichage');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_VTREE, '~Projet (explorateur)');
  MItem(MIS_TEXT, 0, CM_VSCRIPTS, '~Scripts npm');
  MItem(MIS_TEXT, 0, CM_VDEPS, Acc('~D^ependances'));
  MItem(MIS_TEXT, 0, CM_VOUT, 'S~ortie' + Chr(9) + 'F12');
  MSep;
  MItem(MIS_TEXT, ChkA(ShowTool), CM_VTOOL, '~Barre d''outils');
  MItem(MIS_TEXT, ChkA(ShowStatus), CM_VSTATUS, Acc('Barre d''^e~tat'));
  MItem(MIS_TEXT, ChkA(ShowLines), CM_VLINES, Acc('~Num^eros de ligne'));
  MenuEnd(H1);
  { Projet }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Projet');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_PNEW, '~Nouveau projet...');
  MItem(MIS_TEXT, 0, CM_POPEN, '~Ouvrir un dossier...');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_PRECMENU, Acc('Dossiers r^e~cents'));
  H2 := MenuOpen;
  MItem(MIS_TEXT, MIA_DISABLED, CM_PRECNONE, '(aucun)');
  MenuEnd(H2);
  MItem(MIS_TEXT, 0, CM_PCLOSE, '~Fermer le projet');
  MSep;
  MItem(MIS_TEXT, 0, CM_TSCINIT, '~Initialiser tsconfig.json (tsc --init)');
  MItem(MIS_TEXT, 0, CM_TSCWATCH, 'S~urveiller (tsc --watch)');
  MSep;
  MItem(MIS_TEXT, 0, CM_PKGBOOK, Acc('~Propri^et^es de package.json...'));
  MItem(MIS_TEXT, 0, CM_PKGTEXT, 'Modifier package.json comme ~texte');
  MItem(MIS_TEXT, 0, CM_PREFRESH, '~Actualiser');
  MenuEnd(H1);
  { Compiler (TSC.EXE) }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 450, '~Compiler');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_TSC, '~Compiler le fichier (tsc)' + Chr(9) + 'F9');
  MItem(MIS_TEXT, 0, CM_TSCPROJ, 'Compiler le ~projet (tsc -p)' + Chr(9) + 'Maj+F9');
  MItem(MIS_TEXT, 0, CM_TSCRUN, Acc('Compiler et ~ex^ecuter') + Chr(9) + 'Ctrl+F9');
  MItem(MIS_TEXT, 0, CM_TSCCHECK, Acc('~V^erifier les types (--noEmit)') + Chr(9) + 'Ctrl+F7');
  MSep;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_TGMENU, 'C~ible');
  H2 := MenuOpen;
  For K := 0 To NTARGET - 1 Do
  Begin
    If K = TG_OS2 Then MSep;
    MItem(MIS_TEXT, ChkA(TsTarget = K), CM_TG0 + K, TargetMenu(K));
  End;
  MenuEnd(H2);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_OPTMENU, '~Options de compilation');
  H2 := MenuOpen;
  MItem(MIS_TEXT, ChkA(TsDecl), CM_OPTDECL, Acc('Fichiers de ~d^eclarations (--declaration)'));
  MItem(MIS_TEXT, ChkA(TsMap), CM_OPTMAP, 'Correspondance des ~sources (--sourceMap)');
  MItem(MIS_TEXT, ChkA(TsStrict), CM_OPTSTRICT, 'Mode s~trict (--strict)');
  MItem(MIS_TEXT, ChkA(TsNoEmit), CM_OPTNOEMIT, 'Sans ~fichier produit (--noEmit)');
  MItem(MIS_TEXT, ChkA(TsNoCheck), CM_OPTNOCHECK, Acc('Sans ~v^erification des types (--noCheck)'));
  MItem(MIS_TEXT, ChkA(TsRmCmt), CM_OPTRMC, 'Sans les ~commentaires (--removeComments)');
  MSep;
  MItem(MIS_TEXT, 0, CM_OPTOUTDIR, Acc('~R^epertoire de sortie (--outDir)...'));
  MenuEnd(H2);
  MSep;
  MItem(MIS_TEXT, 0, CM_TSCVER, 'Version de ts~c (tsc --version)');
  MenuEnd(H1);
  { Executer }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 500, Acc('E~x^ecuter'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_TSCRUN, Acc('~Compiler et ex^ecuter') + Chr(9) + 'Ctrl+F9');
  MItem(MIS_TEXT, 0, CM_RUNFILE, Acc('~Ex^ecuter le fichier (node)') + Chr(9) + 'F5');
  MItem(MIS_TEXT, 0, CM_RUNPROJ, Acc('Ex^ecuter le ~projet (npm start)') + Chr(9) + 'Ctrl+F5');
  MItem(MIS_TEXT, 0, CM_RUNARGS, Acc('Ex^ecuter avec des ~arguments...') + Chr(9) + 'Ctrl+R');
  MItem(MIS_TEXT, 0, CM_TESTS, '~Lancer les tests (npm test)' + Chr(9) + 'Ctrl+T');
  MSep;
  MItem(MIS_TEXT, 0, CM_CHECK, Acc('~V^erifier la syntaxe (node --check)'));
  MItem(MIS_TEXT, 0, CM_WATCH, '~Mode surveillance (node --watch)');
  MItem(MIS_TEXT, 0, CM_REPL, '~Console node (REPL)');
  MSep;
  MItem(MIS_TEXT, MIA_DISABLED, CM_STOP, Acc('Arr^x~ter') + Chr(9) + 'Maj+F5');
  MenuEnd(H1);
  { npm }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 519, 'np~m');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NPMINSTALL, Acc('npm ~install (d^ependances)'));
  MItem(MIS_TEXT, 0, CM_NPMCI, 'npm ~ci (installation propre)');
  MItem(MIS_TEXT, 0, CM_NPMUPDATE, Acc('npm ~update (mettre ^a jour)'));
  MItem(MIS_TEXT, 0, CM_NPMOUTDATED, Acc('npm ~outdated (p^erim^ees)'));
  MItem(MIS_TEXT, 0, CM_NPMAUDIT, Acc('npm ~audit (s^ecurit^e)'));
  MSep;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_NPMRUNMENU, 'npm ~run');
  H2 := MenuOpen;
  MItem(MIS_TEXT, MIA_DISABLED, CM_NPMRUNNONE, '(aucun script)');
  MenuEnd(H2);
  MSep;
  MItem(MIS_TEXT, 0, CM_DEPADD, Acc('Ajouter une ~d^ependance...'));
  MItem(MIS_TEXT, 0, CM_DEPADDDEV, Acc('Ajouter une d^ependance de d^e~veloppement...'));
  MSep;
  MItem(MIS_TEXT, 0, CM_NPMINIT, Acc('npm init (cr^eer ~package.json)'));
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_NPMVERMENU, 'npm v~ersion');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NPMVPATCH, '~patch (1.0.0 -> 1.0.1)');
  MItem(MIS_TEXT, 0, CM_NPMVMINOR, '~minor (1.0.0 -> 1.1.0)');
  MItem(MIS_TEXT, 0, CM_NPMVMAJOR, 'ma~jor (1.0.0 -> 2.0.0)');
  MenuEnd(H2);
  MItem(MIS_TEXT, 0, CM_NPMPACK, 'npm pac~k (archive .tgz)');
  MItem(MIS_TEXT, 0, CM_NPMLS, Acc('npm ~ls (arbre des d^ependances)'));
  MSep;
  MItem(MIS_TEXT, 0, CM_NPMCMD, 'Autre co~mmande npm...');
  MenuEnd(H1);
  { Outils }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 569, '~Outils');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NPX, Acc('n~px (ex^ecuter un paquet)...'));
  MItem(MIS_TEXT, 0, CM_CMDWIN, Acc('~Fen^xtre de commandes (dossier du projet)'));
  MItem(MIS_TEXT, 0, CM_VERSIONS, '~Versions de tsc, node, npm et npx');
  MSep;
  MItem(MIS_TEXT, 0, CM_OPTIONS, '~Options...');
  MenuEnd(H1);
  { Fenetre }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 600, Acc('Fe~n^xtre'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_CASCADE, '~Cascade' + Chr(9) + 'Maj+F3');
  MItem(MIS_TEXT, 0, CM_TILE, Acc('~Mosa^tque') + Chr(9) + 'Maj+F4');
  MItem(MIS_TEXT, 0, CM_NEXT, '~Suivante' + Chr(9) + 'Ctrl+F6');
  MItem(MIS_TEXT, 0, CM_WINLIST, '~Liste...');
  MSep;
  MItem(MIS_TEXT, 0, CM_CLOSEALL, '~Fermer les sources');
  MenuEnd(H1);
  { Aide }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 700, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_HELP, Acc('~Aide de l''EDI') + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_LANG, '~Rappel du langage TypeScript' + Chr(9) + 'Maj+F1');
  MItem(MIS_TEXT, 0, CM_NODEMODS, '~Options de tsc');
  MItem(MIS_TEXT, 0, CM_KEYS, 'Raccourcis ~clavier');
  MSep;
  MItem(MIS_TEXT, 0, CM_TSCHELP, 'Aide de ~tsc (tsc --help)');
  MItem(MIS_TEXT, 0, CM_NODEHELP, 'Aide de ~node (node --help)');
  MItem(MIS_TEXT, 0, CM_NPMHELP, 'Aide de npm (npm ~help)');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, 'A ~propos de TypeScript Developer...');
  MenuEnd(H1);
  MenuEnd(H0);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
  BuildRecentMenu;
  BuildPRecentMenu;
  UpdateNpmRunMenu;
  UpdateWinMenu;
  MenuStates;
End;

{ menu contextuel au point (X, Y) de PM }
Procedure ShowContext(X, Y : LongInt);
Var H0, W, A, I : LongInt; S : String;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  MenuLen := 0; MLev := 0;
  H0 := MenuOpen;
  Case Wins[W].Kind Of
    WK_OUT :
      Begin
        MItem(MIS_TEXT, DisA(OutSelA < 0), CM_OUTCOPY, '~Copier' + Chr(9) + 'Ctrl+C');
        MItem(MIS_TEXT, DisA(OutN = 0), CM_OUTCOPYALL, 'Copier ~tout');
        MItem(MIS_TEXT, DisA(OutN = 0), CM_OUTCLR, '~Effacer');
        MSep;
        MItem(MIS_TEXT, DisA(OutSelA < 0), CM_OUTGO, Acc('~Aller ^a la position (fichier:ligne)'));
        MSep;
        MItem(MIS_TEXT, DisA(Not RunBusy), CM_STOP, Acc('Arr^x~ter le programme') + Chr(9) + 'Maj+F5');
      End;
    WK_TREE :
      Begin
        I := Wins[W].CY;
        S := '';
        If (I >= 0) And (I < TrN) And Not TrDir[I] Then S := UpStr(ExtOf(TrName[I]));
        MItem(MIS_TEXT, DisA(TrN = 0), CM_TREEOPEN, '~Ouvrir' + Chr(9) + Acc('Entr^ee'));
        MItem(MIS_TEXT, DisA((S <> '.JS') And (S <> '.MJS') And (S <> '.CJS')), CM_TREERUN, Acc('~Ex^ecuter avec node'));
        MSep;
        MItem(MIS_TEXT, DisA(ProjDir = ''), CM_TREEREF, '~Actualiser');
        MItem(MIS_TEXT, ChkA(ShowNM), CM_TREENM, 'Montrer ~node_modules');
        MSep;
        MItem(MIS_TEXT, DisA(ProjDir = ''), CM_PKGBOOK, Acc('~Propri^et^es de package.json...'));
        MItem(MIS_TEXT, 0, CM_CMDWIN, Acc('~Fen^xtre de commandes ici'));
      End;
    WK_SCRIPTS :
      Begin
        MItem(MIS_TEXT, DisA(ScN = 0), CM_SCRRUN, Acc('~Ex^ecuter (npm run)') + Chr(9) + Acc('Entr^ee'));
        MItem(MIS_TEXT, DisA(ProjDir = ''), CM_PREFRESH, '~Actualiser');
        MItem(MIS_TEXT, DisA(ProjDir = ''), CM_PKGBOOK, Acc('~Modifier les scripts (package.json)...'));
      End;
    WK_DEPS :
      Begin
        MItem(MIS_TEXT, DisA(ProjDir = ''), CM_DEPADD, Acc('~Ajouter une d^ependance...'));
        MItem(MIS_TEXT, DisA(ProjDir = ''), CM_DEPADDDEV, Acc('Ajouter une d^ependance de ~d^eveloppement...'));
        MItem(MIS_TEXT, DisA(DpN = 0), CM_DEPDEL, '~Retirer (npm uninstall)' + Chr(9) + 'Suppr');
        MItem(MIS_TEXT, DisA(DpN = 0), CM_DEPUPD, Acc('Mettre ^a ~jour (npm update)'));
        MSep;
        MItem(MIS_TEXT, DisA(ProjDir = ''), CM_NPMINSTALL, '~Installer tout (npm install)');
        MItem(MIS_TEXT, DisA(ProjDir = ''), CM_NPMOUTDATED, Acc('~V^erifier (npm outdated)'));
        MItem(MIS_TEXT, DisA(ProjDir = ''), CM_NPMAUDIT, Acc('Au~dit de s^ecurit^e (npm audit)'));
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
      MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter' + Chr(9) + 'Ctrl+/');
      MItem(MIS_TEXT, 0, CM_UNCOMMENT, Acc('~D^ecommenter') + Chr(9) + 'Ctrl+Maj+/');
      MItem(MIS_TEXT, 0, CM_MATCH, 'Accolade co~rrespondante' + Chr(9) + 'Ctrl+M');
      MSep;
      MItem(MIS_TEXT, 0, CM_FIND, 'Rec~hercher...' + Chr(9) + 'Ctrl+F');
      MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
      MSep;
      MItem(MIS_TEXT, 0, CM_RUNFILE, Acc('Ex^ecute~r le fichier') + Chr(9) + 'F5');
      MItem(MIS_TEXT, 0, CM_CHECK, Acc('~V^erifier la syntaxe') + Chr(9) + 'F9');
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
    { package.json enregistre : scripts et dependances relus }
    If (ProjDir <> '') And SamePath(Wins[W].FileName, ProjDir + 'package.json') Then
    Begin
      Wins[W].ErrLine := 0;
      ProjReload(True);
      If Not PkgOk Then
      Begin
        StatusMsg := Acc('package.json enregistr^e mais invalide : ') + PkgErr;
        ShowOutBehind;
        OutLine(Wins[W].FileName + ':' + IStr(PkgErrLine) + ' : JSON invalide (' + PkgErr + ')', OA_RED);
        Wins[W].ErrLine := PkgErrLine; Wins[W].ErrCol := 0;
      End;
    End;
    Redraw;
    SaveDoc := True;
  End;
End;

{ fin d'Enregistrer sous : S est le chemin complet choisi }
Function SaveAsDone(W : LongInt; S : String) : Boolean;
Var Old : String; L : LongInt;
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
  { un nouveau nom peut changer le langage (.json, .md) avant l'ecriture }
  If Wins[W].Caption = '' Then Wins[W].Lang := LangOf(S);
  If Not SaveFile(W, S) Then
  Begin
    Wins[W].Lang := L;
    Exit;
  End;
  Wins[W].FileName := S;
  Wins[W].Caption := '';
  Wins[W].ReadOnly := False;
  Wins[W].RoWhy := '';
  Wins[W].Lang := LangOf(S);
  Wins[W].StValid := 0;
  UntExtA[W] := '';
  AddRecent(S);
  UpdateWinMenu;
  StatusMsg := Acc('Enregistr^e : ') + S;
  { un fichier ajoute au projet apparait dans l'explorateur }
  If (ProjDir <> '') And (RelTo(S, ProjDir) <> S) And Not SamePath(Old, S) Then ProjReload(True);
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
        TL('// Programme TypeScript : F9 compile (tsc), Ctrl+F9 compile et execute');
        TL('// (node pour JavaScript, ou executable OS/2, Windows ou DOS : Compiler, Cible)');
        TL('');
        TL('function saluer(nom: string, fois: number = 1): string {');
        TL('  return `Bonjour, ${nom} !`.repeat(fois);');
        TL('}');
        TL('');
        TL('const noms: string[] = ["OS2-Zero", "TypeScript"];');
        TL('for (const n of noms) {');
        TL('  console.log(saluer(n));');
        TL('}');
        TL('');
        TL('const total: number = noms.reduce((s, n) => s + n.length, 0);');
        TL('console.log(`Longueur totale : ${total}`);');
      End;
    1 :
      Begin
        TL('// Classes et interfaces');
        TL('interface Forme {');
        TL('  nom: string;');
        TL('  aire(): number;');
        TL('}');
        TL('');
        TL('abstract class Base implements Forme {');
        TL('  constructor(public nom: string) {}');
        TL('  abstract aire(): number;');
        TL('  toString(): string {');
        TL('    return `${this.nom} : ${this.aire().toFixed(2)}`;');
        TL('  }');
        TL('}');
        TL('');
        TL('class Cercle extends Base {');
        TL('  constructor(private rayon: number) { super("cercle"); }');
        TL('  aire(): number { return Math.PI * this.rayon * this.rayon; }');
        TL('}');
        TL('');
        TL('class Rectangle extends Base {');
        TL('  constructor(private l: number, private h: number) { super("rectangle"); }');
        TL('  aire(): number { return this.l * this.h; }');
        TL('}');
        TL('');
        TL('const formes: Forme[] = [new Cercle(1), new Rectangle(2, 3)];');
        TL('formes.forEach(f => console.log(f.toString()));');
      End;
    2 :
      Begin
        TL('// Module : import { somme, Pile } from "./module";');
        TL('export function somme(...nombres: number[]): number {');
        TL('  return nombres.reduce((a, b) => a + b, 0);');
        TL('}');
        TL('');
        TL('export class Pile<T> {');
        TL('  private elements: T[] = [];');
        TL('  empiler(e: T): void { this.elements.push(e); }');
        TL('  depiler(): T | undefined { return this.elements.pop(); }');
        TL('  get taille(): number { return this.elements.length; }');
        TL('}');
        TL('');
        TL('export default somme;');
      End;
    3 :
      Begin
        TL('// Fichier de declarations : types d''un module JavaScript existant');
        TL('declare function lireConfig(chemin: string): Config;');
        TL('');
        TL('interface Config {');
        TL('  nom: string;');
        TL('  version: string;');
        TL('  options?: { [cle: string]: string | number | boolean };');
        TL('}');
        TL('');
        TL('declare const VERSION: string;');
        UntExtA[W] := '.d.ts';
      End;
    4 :
      Begin
        TL('{');
        TL('  "compilerOptions": {');
        TL('    "target": "es2020",');
        TL('    "module": "commonjs",');
        TL('    "strict": true,');
        TL('    "sourceMap": true,');
        TL('    "outDir": "dist"');
        TL('  },');
        TL('  "include": ["*.ts"]');
        TL('}');
        Wins[W].Lang := LG_JSON;
        UntExtA[W] := '.json';
      End;
  Else
    Begin
      TL('''use strict'';');
      TL('// Script JavaScript : node ' + 'SANSNOM' + IStr(Wins[W].Untitled) + '.js');
      TL('const os = require(''node:os'');');
      TL('console.log(`Bonjour depuis Node.js ${process.version} (${os.platform()}) !`);');
      Wins[W].Lang := LG_JS;
      UntExtA[W] := '.js';
    End;
  End;
  UndoOff := False;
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

{ Sortie : copier les lignes choisies (ou toutes) dans le presse-papiers }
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
  { chemin relatif (pile d'appels de certains outils) : dossier du
    dernier programme }
  If (Pos(':', Fi) = 0) And (RunDir <> '') Then Fi := RunDir + Fi;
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

{ F8 / Maj+F8 : position suivante (precedente) citee dans la Sortie ;
  les fichiers de node_modules et les modules internes sont sautes }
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
      If Pos('NODE_MODULES', UpStr(Fi)) = 0 Then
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

{ Outils, Fenetre de commandes : CMD.EXE dans le dossier du projet }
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
  StatusMsg := Acc('Fen^xtre de commandes ouverte dans ') + D + ' (node, npm, npx y fonctionnent comme ici)';
  RedrawStatus;
End;

{ choix courant d'une liste (-1 : aucun) }
Function ListSel(W, N : LongInt) : LongInt;
Begin
  ListSel := -1;
  If WinOpen(W) And (Wins[W].CY >= 0) And (Wins[W].CY < N) Then ListSel := Wins[W].CY;
End;

Procedure NeedProject(Var Ok : Boolean);
Begin
  Ok := ProjDir <> '';
  If Not Ok Then
    ShowMsg(Acc('Aucun projet ouvert : Projet, Ouvrir un dossier (ou Nouveau projet).'), 'Projet', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ TypeScript : compilation par TSC.EXE (Zero TypeScript)                }
{ ==================================================================== }
{ Le source actif est compile dans son propre dossier (tsc NOM.TS) : les
  messages de tsc y sont relatifs (NOM.TS(6,7): error TS2322: ...) et
  l'option --outDir s'entend a partir de ce dossier. Compiler et executer
  (Ctrl+F9) enchaine, si la compilation n'a signale aucune erreur, le
  fichier produit : node NOM.JS, NOM.EXE (OS/2, Windows) dans la Sortie,
  ou NOM.EXE (DOS) dans la machine virtuelle DOS, en fenetre. }

Function IsTsName(F : String) : Boolean;
Var E : String;
Begin
  E := ExtOf(F);
  IsTsName := (E = '.TS') Or (E = '.MTS') Or (E = '.CTS') Or (E = '.TSX');
End;

{ arguments de tsc pour le fichier R (deja entre guillemets si besoin) ;
  Check : verification seule (--noEmit) }
Function TscArgs(R : String; Check : Boolean) : String;
Var S : String;
Begin
  S := TargetOpt(TsTarget);
  If TsStrict Then S := S + ' --strict';
  If TsTarget < TG_OS2 Then
  Begin
    If TsDecl Then S := S + ' --declaration';
    If TsMap Then S := S + ' --sourceMap';
    If TsRmCmt Then S := S + ' --removeComments';
  End;
  If Check Or TsNoEmit Then S := S + ' --noEmit'
  Else
  Begin
    If TsNoCheck Then S := S + ' --noCheck';
    If TsOutDir <> '' Then S := S + ' --outDir ' + QuoteArg(TsOutDir);
  End;
  If R <> '' Then S := S + ' ' + R;
  TscArgs := S;
End;

{ fichier produit par tsc pour le source F (chemin complet) : .js (.mjs,
  .cjs) ou .exe, dans le dossier du source ou dans --outDir ; la casse de
  l'extension suit celle du source (BONJOUR.TS -> BONJOUR.JS) }
Function TsOutName(F : String) : String;
Var B, D, E, X : String; K : LongInt;
Begin
  D := DirOf(F);
  B := NameOf(F);
  K := Length(B);
  While (K > 0) And (B[K] <> '.') Do Dec(K);
  If K > 0 Then
  Begin
    E := Copy(B, K, 255);
    B := Copy(B, 1, K - 1);
  End
  Else E := '';
  If TsTarget >= TG_OS2 Then X := '.exe'
  Else If UpStr(E) = '.MTS' Then X := '.mjs'
  Else If UpStr(E) = '.CTS' Then X := '.cjs'
  Else X := '.js';
  If (E <> '') And (UpStr(E) = E) And (LowStr(E) <> E) Then X := UpStr(X);
  If TsOutDir <> '' Then
  Begin
    If (Pos(':', TsOutDir) > 0) Or (TsOutDir[1] = '\') Then D := TsOutDir Else D := D + TsOutDir;
    If D[Length(D)] <> '\' Then D := D + '\';
  End;
  TsOutName := D + B + X;
End;

{ F9 (compiler), Ctrl+F9 (compiler et executer), Ctrl+F7 (verifier) }
Procedure TsCompile(Run, Check : Boolean);
Var W, Id : LongInt; D, R : String;
Begin
  W := SrcWin;
  If (W < 0) Or (Wins[W].Caption <> '') Then
  Begin
    ShowMsg(Acc('Aucun source TypeScript ouvert (Fichier, Ouvrir ou Nouveau).'), 'Compiler', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Run Then Id := CM_TSCRUN Else If Check Then Id := CM_TSCCHECK Else Id := CM_TSC;
  If Not SaveForRun(W, Id) Then Exit;
  If Not IsTsName(Wins[W].FileName) Then
  Begin
    If Run And (Wins[W].Lang = LG_JS) Then
    Begin
      RunFileCmd(CM_RUNFILE);
      Exit;
    End;
    ShowMsg(NameOf(Wins[W].FileName) + Acc(' n''est pas un source TypeScript : tsc compile les fichiers .ts, .mts et .cts ') +
            Acc('(Maj+F9 : le projet, avec tsconfig.json).'), 'Compiler', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  ClearErrMarks;
  D := DirOf(Wins[W].FileName);
  R := QuoteArg(NameOf(Wins[W].FileName));
  RunFile := NameOf(Wins[W].FileName);
  TsRunFile := '';
  If Run And Not TsNoEmit Then
  Begin
    TsRunFile := TsOutName(Wins[W].FileName);
    TsRunTarget := TsTarget;
  End;
  If RunTool('tsc', TscArgs(R, Check), D, RK_TSC) Then
  Begin
    If TsRunFile <> '' Then RunAfter := CM_TSCRUN2;
    StatusMsg := Acc('Compilation de ') + RunFile + ' (' + TargetName(TsTarget) + ')';
  End;
  Redraw;
End;

{ programme DOS : machine virtuelle DOS dans une session en fenetre ;
  CMD.EXE n'enchaine pas deux commandes sur /C : TSRUN.CMD lance le
  programme puis fait PAUSE }
Procedure TsRunDos(Exe : String);
Var Rc, S, Hc, K : LongInt; Res : Array[0..1] Of LongInt; C, D, Bat, Line : String; BatF : Text;
Begin
  C := CmdPath;
  If Not FileExists(C) Then
  Begin
    ShowMsg(Acc('CMD.EXE introuvable.'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Line := QuoteArg(Exe);
  If RunArgs <> '' Then Line := Line + ' ' + RunArgs;
  D := DirOf(Exe);
  If Not DirWritable(D) Then D := WorkDir;
  Bat := D + 'TSRUN.CMD';
  Assign(BatF, Bat);
  Rewrite(BatF);
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Impossible d''^ecrire ') + Bat + '.', Acc('Ex^ecuter'), MB_OK Or MB_ERROR);
    Exit;
  End;
  WriteLn(BatF, '@ECHO OFF');
  WriteLn(BatF, Line);
  WriteLn(BatF, 'ECHO.');
  WriteLn(BatF, 'PAUSE');
  Close(BatF);
  { arguments : programme, 0, /C fichier, 0, 0 }
  Line := '/C ' + Bat;
  For K := 1 To Length(C) Do ArgBuf[K - 1] := Ord(C[K]);
  ArgBuf[Length(C)] := 0;
  For K := 1 To Length(Line) Do ArgBuf[Length(C) + K] := Ord(Line[K]);
  ArgBuf[Length(C) + Length(Line) + 1] := 0;
  ArgBuf[Length(C) + Length(Line) + 2] := 0;
  S := KSes(4, Z(NameOf(Exe)), 0);
  If S < 0 Then
  Begin
    ShowMsg(Acc('Trop de sessions : fermez un programme.'), Acc('Ex^ecuter'), MB_OK Or MB_WARNING);
    Exit;
  End;
  Res[0] := 0; Res[1] := 0;
  Dummy := WinUpdateWindow(Client);
  GoDir(DirOf(Exe));
  Dummy := KSes(12, S, 0);
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(C));
  GoDir(WorkDir);
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, S, 0);
    ShowMsg(Acc('Impossible de lancer ') + Exe + ' (erreur ' + IStr(Rc) + ').', Acc('Ex^ecuter'), MB_OK Or MB_ERROR);
    Exit;
  End;
  If Not ShieldOk Then
  Begin
    Dummy := WinInitShield(Hab, Hmq);
    ShieldOk := True;
  End;
  Hc := 0;
  If WinCreateConsole(HWND_DESKTOP, Z(NameOf(Exe) + ' (DOS)'), 1 Or 2 Or (S Shl 8), LongInt(@Hc)) <> 0 Then
    Dummy := KSes(3, S, 0);
  OutLine(Acc('[') + NameOf(Exe) + Acc(' : machine virtuelle DOS, en fen^xtre]'), OA_GRAY);
  RedrawWin(OutWin);
  StatusMsg := Acc('Ex^ecution de ') + NameOf(Exe) + Acc(' (DOS : machine virtuelle DOS en fen^xtre)');
  RedrawStatus;
End;

{ apres une compilation reussie (Ctrl+F9) : le fichier produit }
Procedure TsRunOutput;
Var F, A : String;
Begin
  F := TsRunFile;
  TsRunFile := '';
  If (F = '') Or Not FileExists(F) Then
  Begin
    OutLine(Acc('Fichier produit introuvable : ') + F, OA_RED);
    RedrawWin(OutWin);
    Exit;
  End;
  Case TsRunTarget Of
    TG_DOS : TsRunDos(F);
    TG_OS2, TG_WIN :
      Begin
        A := NameOf(F);
        If RunArgs <> '' Then A := A + ' ' + RunArgs;
        If RunStart(F, RunArgs, DirOf(F), A, RK_RUN) Then ;
      End;
  Else
    Begin
      A := '';
      If NodeOpts <> '' Then A := NodeOpts + ' ';
      A := A + QuoteArg(NameOf(F));
      If RunArgs <> '' Then A := A + ' ' + RunArgs;
      If RunTool('node', A, DirOf(F), RK_RUN) Then ;
    End;
  End;
End;

{ dossier du projet TypeScript : celui du projet ouvert, sinon celui du
  source actif }
Function TsProjDir : String;
Var W : LongInt;
Begin
  W := SrcWin;
  If ProjDir <> '' Then TsProjDir := ProjDir
  Else If (W >= 0) And (Wins[W].FileName <> '') Then TsProjDir := DirOf(Wins[W].FileName)
  Else TsProjDir := WorkDir;
End;

{ tsconfig.json du dossier D (avec \ final) ; sur un CD-ROM ISO 9660 ou
  un disque FAT sans noms longs, il s'appelle TSCONFIG.JSO ; '' : aucun }
Function TsCfgIn(D : String) : String;
Begin
  If FileExists(D + 'tsconfig.json') Then TsCfgIn := D + 'tsconfig.json'
  Else If FileExists(D + 'TSCONFIG.JSO') Then TsCfgIn := D + 'TSCONFIG.JSO'
  Else TsCfgIn := '';
End;

{ tsc --init : tsconfig.json dans le dossier du projet, ouvert ensuite }
Procedure TsInit;
Var D : String;
Begin
  D := TsProjDir;
  If TsCfgIn(D) <> '' Then
  Begin
    ShowMsg(TsCfgIn(D) + Acc(' existe d^ej^a : il est ouvert dans l''^editeur.'), 'tsc --init', MB_OK Or MB_INFORMATION);
    OpenAny(TsCfgIn(D));
    Exit;
  End;
  TsRunDir := D;
  If RunTool('tsc', '--init', D, RK_TSCINIT) Then RunAfter := CM_TSCINIT2;
End;

{ Maj+F9 : tsc -p . (tsconfig.json) ; Watch : tsc -p . --watch }
Procedure TsCompileProject(Watch : Boolean);
Var D, A, R : String; W : LongInt;
Begin
  If Watch Then W := CM_TSCWATCH Else W := CM_TSCPROJ;
  If Not SaveForRun(-1, W) Then Exit;
  ClearErrMarks;
  D := TsProjDir;
  TsRunFile := '';
  If TsCfgIn(D) = '' Then
  Begin
    W := SrcWin;
    If Watch And (W >= 0) And IsTsName(Wins[W].FileName) Then
    Begin
      { sans projet : surveiller le source actif }
      R := QuoteArg(NameOf(Wins[W].FileName));
      RunFile := NameOf(Wins[W].FileName);
      If RunTool('tsc', '--watch ' + TscArgs(R, False), DirOf(Wins[W].FileName), RK_TSC) Then
        StatusMsg := Acc('tsc --watch : recompilation ^a chaque enregistrement (Maj+F5 : arr^xter)');
      Exit;
    End;
    If AskYesNo(Acc('Pas de tsconfig.json dans ') + D + Acc('. Le cr^eer (tsc --init) ?'), 'Compiler le projet',
                MB_YESNO Or MB_QUERY) = MBID_YES Then TsInit;
    Exit;
  End;
  RunFile := NameOf(TsCfgIn(D));
  A := '-p .';
  If TsTarget >= TG_OS2 Then A := A + ' ' + TargetOpt(TsTarget);
  If Watch Then A := A + ' --watch';
  If RunTool('tsc', A, D, RK_TSC) Then
    If Watch Then StatusMsg := Acc('tsc --watch : recompilation ^a chaque enregistrement (Maj+F5 : arr^xter)');
End;

Procedure Command(Id : LongInt);
Var W, I, K : LongInt; Ok, Sv : Boolean; S : String;
Begin
  W := TopWin;
  { fichiers recents, dossiers recents, scripts, fenetres, modeles }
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
  If (Id >= CM_NPMRUN0) And (Id < CM_NPMRUNNONE) Then
  Begin
    RunScript(Id - CM_NPMRUN0);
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
  If (Id >= CM_TPL0) And (Id < CM_TPL0 + NFTPL) Then
  Begin
    NewFromTpl(Id - CM_TPL0);
    MenuStates;
    Exit;
  End;
  If (Id >= CM_TG0) And (Id < CM_TG0 + NTARGET) Then
  Begin
    TsTarget := Id - CM_TG0;
    IniSave;
    MenuStates;
    StatusMsg := 'Cible : ' + TargetName(TsTarget) + ' (' + TargetOpt(TsTarget) + ')';
    Redraw;
    Exit;
  End;
  Case Id Of
    { Compiler (TSC.EXE) }
    CM_TSC : TsCompile(False, False);
    CM_TSCRUN : TsCompile(True, False);
    CM_TSCCHECK : TsCompile(False, True);
    CM_TSCRUN2 : TsRunOutput;
    CM_TSCPROJ : TsCompileProject(False);
    CM_TSCWATCH : TsCompileProject(True);
    CM_TSCINIT : TsInit;
    CM_TSCINIT2 :
      Begin
        If TsCfgIn(TsRunDir) <> '' Then OpenAny(TsCfgIn(TsRunDir));
        If (ProjDir <> '') And SamePath(TsRunDir, ProjDir) Then ProjReload(True);
      End;
    CM_TSCVER : If RunTool('tsc', '--version', WorkDir, RK_INFO) Then ;
    CM_TSCHELP : If RunTool('tsc', '--help', WorkDir, RK_INFO) Then ;
    CM_OPTDECL, CM_OPTMAP, CM_OPTSTRICT, CM_OPTNOEMIT, CM_OPTNOCHECK, CM_OPTRMC :
      Begin
        Case Id Of
          CM_OPTDECL : TsDecl := Not TsDecl;
          CM_OPTMAP : TsMap := Not TsMap;
          CM_OPTSTRICT : TsStrict := Not TsStrict;
          CM_OPTNOEMIT : TsNoEmit := Not TsNoEmit;
          CM_OPTNOCHECK : TsNoCheck := Not TsNoCheck;
        Else
          TsRmCmt := Not TsRmCmt;
        End;
        IniSave;
        MenuStates;
        StatusMsg := 'tsc ' + TscArgs('fichier.ts', False);
        RedrawStatus;
      End;
    CM_OPTOUTDIR : OpenInput(DM_OUTDIR, Acc('R^epertoire de sortie (--outDir)'),
                             Acc('R^epertoire (relatif au source ; vide : ^a c^ot^e) :'), TsOutDir);
    { Fichier }
    CM_NEW : If NewDoc >= 0 Then Redraw;
    CM_OPEN : OpenFileDlg(DM_OPEN);
    CM_SAMPLES :
      Begin
        If IsDir('C:\TS') Then
        Begin
          DlgDir := 'C:\TS\';
          FirstOpen := False;
        End
        Else ShowMsg(Acc('Le dossier des exemples C:\TS n''existe pas (composant non install^e ?).'), PRODUCT,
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
      If (W >= 0) And (Wins[W].Kind = WK_OUT) Then OutCopy(False) Else EditCmd(Id);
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
        If ProjDir = '' Then StatusMsg := Acc('Aucun projet : Projet, Ouvrir un dossier.');
        Redraw;
      End;
    CM_VSCRIPTS : If ToolWin(ScrWin, WK_SCRIPTS) >= 0 Then Redraw;
    CM_VDEPS : If ToolWin(DepWin, WK_DEPS) >= 0 Then Redraw;
    CM_VOUT : ShowOut;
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
    { Projet }
    CM_PNEW : ProjNewDlg;
    CM_POPEN : OpenFileDlg(DM_DIR);
    CM_PCLOSE, CM_FDCLOSE : ProjClose;
    CM_OPENDIR : OpenFileDlg(DM_DIR);
    CM_GITDL : ShowGitDlg;
    CM_PKGBOOK :
      Begin
        NeedProject(Ok);
        If Ok Then
        Begin
          If Not FileExists(ProjDir + 'package.json') Then
          Begin
            If AskYesNo(Acc('Ce dossier n''a pas de package.json. Le cr^eer (npm init -y) ?'), 'package.json',
                        MB_YESNO Or MB_QUERY) = MBID_YES Then NpmCmd('init -y', RK_NPMPKG);
          End
          Else ShowBook;
        End;
      End;
    CM_PKGTEXT :
      Begin
        NeedProject(Ok);
        If Ok Then If OpenDoc(ProjDir + 'package.json', False) >= 0 Then Redraw;
      End;
    CM_PREFRESH, CM_TREEREF :
      Begin
        NeedProject(Ok);
        If Ok Then
        Begin
          ProjReload(False);
          StatusMsg := Acc('Projet actualis^e : ') + IStr(ScN) + ' script(s), ' + IStr(DpN) + Acc(' d^ependance(s)');
          Redraw;
        End;
      End;
    { Executer }
    CM_RUNFILE :
      If (W >= 0) And (Wins[W].Kind = WK_SCRIPTS) Then Command(CM_SCRRUN)
      Else RunFileCmd(CM_RUNFILE);
    CM_CHECK, CM_WATCH : RunFileCmd(Id);
    CM_RUNARGS :
      Begin
        W := SrcWin;
        If (W < 0) Or (Wins[W].Caption <> '') Then RunFileCmd(CM_RUNFILE)
        Else OpenInput(DM_ARGS, Acc('Ex^ecuter avec des arguments'), Acc('Arguments (process.argv.slice(2)) :'), RunArgs);
      End;
    CM_RUNPROJ : RunProject;
    CM_TESTS : RunTests;
    CM_STOP : RunStop;
    CM_REPL :
      Begin
        If RunTool('node', '', RunDirOf, RK_RUN) Then
        Begin
          ShowOut;
          StatusMsg := Acc('Console node : tapez du JavaScript dans la zone Entr^ee de la Sortie (.exit pour quitter)');
        End;
      End;
    { npm }
    CM_NPMINSTALL : NpmCmd('install', RK_NPMPKG);
    CM_NPMCI : NpmCmd('ci', RK_NPMPKG);
    CM_NPMUPDATE : NpmCmd('update', RK_NPMPKG);
    CM_NPMOUTDATED : NpmCmd('outdated', RK_NPM);
    CM_NPMAUDIT : NpmCmd('audit', RK_NPM);
    CM_NPMINIT :
      Begin
        If (ProjDir <> '') And FileExists(ProjDir + 'package.json') Then
        Begin
          If AskYesNo(Acc('package.json existe d^ej^a dans ') + ProjDir + Acc('. Le compl^eter (npm init -y) ?'), 'npm init',
                      MB_YESNO Or MB_QUERY) = MBID_YES Then NpmCmd('init -y', RK_NPMPKG);
        End
        Else NpmCmd('init -y', RK_NPMPKG);
      End;
    CM_NPMPACK : NpmCmd('pack', RK_NPM);
    CM_NPMLS : NpmCmd('ls', RK_NPM);
    CM_NPMVPATCH : NpmCmd('version patch', RK_NPMPKG);
    CM_NPMVMINOR : NpmCmd('version minor', RK_NPMPKG);
    CM_NPMVMAJOR : NpmCmd('version major', RK_NPMPKG);
    CM_NPMCMD : OpenInput(DM_NPMCMD, 'Commande npm', 'Arguments de npm (npm ...) :', NpmLast);
    CM_DEPADD : OpenInput(DM_DEPADD, Acc('Ajouter une d^ependance'), Acc('Paquet(s) ^a installer (npm install) :'), '');
    CM_DEPADDDEV : OpenInput(DM_DEPADDDEV, Acc('Ajouter une d^ependance de d^eveloppement'),
                             Acc('Paquet(s) ^a installer (npm install -D) :'), '');
    CM_DEPDEL :
      Begin
        I := ListSel(DepWin, DpN);
        If I < 0 Then ShowMsg(Acc('Choisissez une d^ependance dans la fen^xtre D^ependances.'), Acc('D^ependances'),
                              MB_OK Or MB_INFORMATION)
        Else If AskYesNo(Acc('Retirer ') + DpName[I] + Acc(' du projet (npm uninstall) ?'), Acc('D^ependances'),
                         MB_YESNO Or MB_QUERY) = MBID_YES Then NpmCmd('uninstall ' + DpName[I], RK_NPMPKG);
      End;
    CM_DEPUPD :
      Begin
        I := ListSel(DepWin, DpN);
        If I >= 0 Then NpmCmd('update ' + DpName[I], RK_NPMPKG) Else NpmCmd('update', RK_NPMPKG);
      End;
    { Outils }
    CM_NPX : OpenInput(DM_NPXCMD, Acc('npx : ex^ecuter un paquet'), 'Paquet et arguments (npx ...) :', NpxLast);
    CM_CMDWIN : CmdWindow;
    CM_VERSIONS :
      Begin
        If RunTool('tsc', '--version', WorkDir, RK_INFO) Then RunAfter := CM_NODEVER2;
      End;
    CM_NODEVER2 :
      Begin
        Sv := ClearOnRun;
        ClearOnRun := False;
        If RunTool('node', '--version', WorkDir, RK_INFO) Then RunAfter := CM_NPMVER2;
        ClearOnRun := Sv;
      End;
    CM_NPMVER2, CM_NPXVER2 :
      Begin
        Sv := ClearOnRun;
        ClearOnRun := False;
        If Id = CM_NPMVER2 Then
        Begin
          If RunTool('npm', '--version', WorkDir, RK_INFO) Then RunAfter := CM_NPXVER2;
        End
        Else If RunTool('npx', '--version', WorkDir, RK_INFO) Then ;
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
    CM_HELP : ShowTextWin(Acc('Aide de TypeScript Developer'), HLP_IDE);
    CM_LANG : ShowTextWin(Acc('Rappel du langage TypeScript'), HLP_LANG);
    CM_NODEMODS : ShowTextWin(Acc('Options de tsc'), HLP_MODS);
    CM_KEYS : ShowTextWin(Acc('Raccourcis clavier'), HLP_KEYS);
    CM_ABOUT : ShowAbout;
    CM_NODEHELP : If RunTool('node', '--help', WorkDir, RK_INFO) Then ;
    CM_NPMHELP : If RunTool('npm', 'help', WorkDir, RK_INFO) Then ;
    { Sortie }
    CM_OUTCLR :
      Begin
        OutClearAll;
        Redraw;
      End;
    CM_OUTCOPY : OutCopy(False);
    CM_OUTCOPYALL : OutCopy(True);
    CM_OUTGO :
      If Not OutGo(OutSelA) Then
      Begin
        StatusMsg := Acc('Aucune position de fichier (fichier:ligne:colonne) sur cette ligne.');
        RedrawStatus;
      End;
    { Explorateur du projet, scripts }
    CM_TREEOPEN : TreeOpenItem(ListSel(TreeWin, TrN));
    CM_TREENM :
      Begin
        ShowNM := Not ShowNM;
        If ProjDir <> '' Then TreeBuild;
        IniSave;
        Redraw;
      End;
    CM_TREERUN :
      Begin
        I := ListSel(TreeWin, TrN);
        If (I >= 0) And Not TrDir[I] Then
          If OpenDoc(TrPath[I], False) >= 0 Then RunFileCmd(CM_RUNFILE);
      End;
    CM_SCRRUN :
      Begin
        I := ListSel(ScrWin, ScN);
        If I >= 0 Then RunScript(I)
        Else If ScN > 0 Then ShowMsg('Choisissez un script dans la liste.', 'Scripts npm', MB_OK Or MB_INFORMATION);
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
  If (W >= 0) And (W = OutWin) Then OutFollow := Wins[W].TopL + Rows(W) >= OutN;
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
    WK_SCRIPTS : If (I >= 0) And (I < ScN) Then RunScript(I);
    WK_DEPS :
      If (I >= 0) And (I < DpN) Then
      Begin
        StatusMsg := DpName[I] + Acc(' : demand^ee ') + DpVer[I];
        If DpInst[I] <> '' Then StatusMsg := StatusMsg + Acc(', install^ee ') + DpInst[I]
        Else StatusMsg := StatusMsg + Acc(', non install^ee (npm install)');
        If DpDev[I] Then StatusMsg := StatusMsg + Acc(' (d^eveloppement)');
        RedrawStatus;
      End;
  End;
End;

Procedure ButtonDown(X, Y, Kc : LongInt; Dbl : Boolean);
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
  If (Wins[W].Kind = WK_OUT) And (Y >= Y2 + SBW) Then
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
        If Dbl Then ListActivate(W);
      End;
      Redraw;
      Exit;
    End;
    { Sortie : lignes choisies ; clic sur une position de fichier : la
      source a cette ligne }
    If Wins[W].Kind = WK_OUT Then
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

Procedure MouseMove(X, Y : LongInt);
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
      If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) And (Wins[W].Kind = WK_EDIT) Then P := SPTR_TEXT
      Else If (Wins[W].Kind = WK_OUT) And (Y >= Y2 + SBW) And (X >= X1 + 12 * CHW) Then P := SPTR_TEXT
      Else If (X >= X2) And (Y >= Y2) And (Y < Y2 + SBW) And Not Wins[W].Max Then P := SPTR_SIZENWSE;
      { position de fichier sous le pointeur : aide dans la barre d'etat }
      If (Wins[W].Kind = WK_OUT) And (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) And (K < 0) Then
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
        If Wins[W].Kind = WK_OUT Then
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
    Else If Wins[W].Kind = WK_OUT Then
    Begin
      If (Y - Y1) Div CHH + Wins[W].TopL < OutN Then
        If (OutSelA < 0) Or (L < MinI(OutSelA, OutSelB)) Or (L > MaxI(OutSelA, OutSelB)) Then
        Begin
          OutSelA := L; OutSelB := L;
        End;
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

{ listes (Projet, Scripts npm, Dependances) }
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
      VK_LEFT :
        If Wins[W].Kind = WK_TREE Then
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
        If Wins[W].Kind = WK_TREE Then
        Begin
          If (I > 0) And (I < TrN) And TrDir[I] And Not TrOpen[I] Then
          Begin
            TreeOpenItem(I);
            Exit;
          End;
        End
        Else ScrollBy(W, 0, 1);
      VK_DELETE :
        If Wins[W].Kind = WK_DEPS Then
        Begin
          Command(CM_DEPDEL);
          Exit;
        End;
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
  If ((Fl And KC_CHAR) <> 0) And (KCh > 32) And (KCh < 128) And ((Fl And (KC_CTRL Or KC_ALT)) = 0) And (N > 0) Then
  Begin
    Ch := UpCase(Chr(KCh));
    For K := 1 To N Do
    Begin
      J := (I + K) Mod N;
      Case Wins[W].Kind Of
        WK_TREE : S := TrName[J];
        WK_SCRIPTS : S := ScName[J];
      Else
        S := DpName[J];
      End;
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

{ Sortie : la zone Entree recoit la frappe ; Ctrl+C copie la selection
  ou arrete le programme (comme a l'invite de commandes) }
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
          Else If InHN > 0 Then
          Begin
            If Vk = VK_UP Then
            Begin
              If InHPos > 0 Then Dec(InHPos);
              InTxt := InHist[InHPos];
            End
            Else If InHPos < InHN - 1 Then
            Begin
              Inc(InHPos);
              InTxt := InHist[InHPos];
            End
            Else
            Begin
              InHPos := InHN;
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
      Else If RunBusy Then
      Begin
        OutLine('^C', OA_GRAY);
        RunStop;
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
    If (C = Ord('D')) And RunBusy Then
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
    If Vk = VK_F1 Then Begin Command(CM_HELP); Exit; End;
    If (Vk = VK_F1 + 1) And Not Al Then Begin Command(CM_SAVE); Exit; End;
    If (Vk = VK_F1 + 2) And Sh Then Begin Command(CM_CASCADE); Exit; End;
    If (Vk = VK_F1 + 2) And Not Al Then Begin Command(CM_FINDNEXT); Exit; End;
    If (Vk = VK_F1 + 3) And Ct Then Begin Command(CM_CLOSE); Exit; End;
    If (Vk = VK_F1 + 3) And Sh Then Begin Command(CM_TILE); Exit; End;
    If (Vk = VK_F1 + 4) And Ct Then Begin Command(CM_RUNPROJ); Exit; End;
    If (Vk = VK_F1 + 4) And Sh Then Begin Command(CM_STOP); Exit; End;
    If (Vk = VK_F1 + 4) And Not Al Then Begin Command(CM_RUNFILE); Exit; End;
    If (Vk = VK_F1 + 5) And Not Al Then Begin Command(CM_NEXT); Exit; End;
    If (Vk = VK_F1 + 7) And Sh Then Begin OutNextLoc(-1); Exit; End;
    If (Vk = VK_F1 + 7) And Not Al Then Begin OutNextLoc(1); Exit; End;
    If (Vk = VK_F1 + 8) And Ct Then Begin Command(CM_TSCRUN); Exit; End;
    If (Vk = VK_F1 + 8) And Sh Then Begin Command(CM_TSCPROJ); Exit; End;
    If (Vk = VK_F1 + 8) And Not Al Then Begin Command(CM_TSC); Exit; End;
    If (Vk = VK_F1 + 6) And Ct Then Begin Command(CM_TSCCHECK); Exit; End;
    { Maj+F4 et Maj+F5 arrivent parfois comme F11 et F12 avec Maj (memes
      codes de touche au clavier AT) }
    If (Vk = VK_F1 + 10) And Sh Then Begin Command(CM_TILE); Exit; End;
    If (Vk = VK_F1 + 11) And Sh Then Begin Command(CM_STOP); Exit; End;
    If (Vk = VK_F1 + 10) And Not Al Then
    Begin
      If TopWin >= 0 Then ToggleMax(TopWin);
      Exit;
    End;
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
      If KCh = Ord('0') Then Begin Command(CM_WINLIST); Exit; End;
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
        'T' : Begin Command(CM_TESTS); Exit; End;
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
Var Rc : Array[0..3] Of LongInt; Fl, Vk, KCh, W : LongInt; Busy : Boolean;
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
        Busy := RunBusy;
        RunPoll;
        If Busy <> RunBusy Then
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
        If (DlgFr = 0) And (OptFr = 0) And (FindFr = 0) And (AboutFr = 0) And (NpFr = 0) And (NbFr = 0) And
           (GpFr = 0) And (GeFr = 0) And (InModal = 0) Then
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
        If (W >= 0) And (Wins[W].Kind = WK_OUT) Then
          If KeyOut(W, Fl, Vk, KCh) Then
          Begin
            MainProc := 1;
            Exit;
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

{ classes des caracteres d'une ligne coloree : . texte, k mot-clef, g
  objet global, s chaine, e sequence \x, n nombre, c commentaire, d
  JSDoc, r expression reguliere, h trou de gabarit, y clef JSON, H titre,
  C code, L lien }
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
      TK_DOC : R := R + 'd';
      TK_REGEX : R := R + 'r';
      TK_HOLE : R := R + 'h';
      TK_KEY : R := R + 'y';
      TK_HEAD : R := R + 'H';
      TK_CODE : R := R + 'C';
      TK_LINK : R := R + 'L';
    Else
      R := R + '.';
    End;
  ColClass := R;
End;

Procedure TCol(S : String; Lg, St : LongInt; Exp : String; ExpSt : LongInt);
Var R : String; E : LongInt;
Begin
  R := ColClass(S, Lg, St, E);
  TCheck('couleur [' + S + ']', (R = Exp) And ((E And 7) = ExpSt), 'obtenu ' + R + ' etat ' + IStr(E) +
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

Procedure SelfTest;
Var W, K, E : LongInt; S, F : String; Lost, Ok : Boolean; TF : File;
Begin
  TNb := 0; TBad := 0;
  Log('TSDEV /TEST - ' + PRODUCT + ' ' + VERSION);
  { 1. coloration syntaxique }
  TCol('const x = 42;', LG_JS, ST_NORMAL, 'kkkkk.....nn.', ST_NORMAL);
  TCol('// note', LG_JS, ST_NORMAL, 'ccccccc', ST_NORMAL);
  TCol('/* debut', LG_JS, ST_NORMAL, 'cccccccc', ST_CMT);
  TCol('fin */ let', LG_JS, ST_CMT, 'cccccc.kkk', ST_NORMAL);
  TCol('let r = /ab+c/g;', LG_JS, ST_NORMAL, 'kkk.....rrrrrrr.', ST_NORMAL);
  TCol('a = b / 2 / c;', LG_JS, ST_NORMAL, '........n.....', ST_NORMAL);
  TCol('s = ''a\n'';', LG_JS, ST_NORMAL, '....ssees.', ST_NORMAL);
  TCol('t = `a${b}c`;', LG_JS, ST_NORMAL, '....sshh.hss.', ST_NORMAL);
  TCol('t = `debut', LG_JS, ST_NORMAL, '....ssssss', ST_TPL);
  TCol('fin` + 1', LG_JS, ST_TPL, 'ssss...n', ST_NORMAL);
  TCol('x = 0x1F + 1.5e3;', LG_JS, ST_NORMAL, '....nnnn...nnnnn.', ST_NORMAL);
  TCol('async function f() {}', LG_JS, ST_NORMAL, 'kkkkk.kkkkkkkk.......', ST_NORMAL);
  TCol('let n: number = 1;', LG_TS, ST_NORMAL, 'kkk....kkkkkk...n.', ST_NORMAL);
  TCol('interface P { x?: string }', LG_TS, ST_NORMAL, 'kkkkkkkkk.........kkkkkk..', ST_NORMAL);
  TCol('type T = keyof P;', LG_TS, ST_NORMAL, 'kkkk.....kkkkk...', ST_NORMAL);
  TCol('  "nom": "x",', LG_JSON, ST_NORMAL, '..yyyyy..sss.', ST_NORMAL);
  TCol('  "n": 12, "b": true', LG_JSON, ST_NORMAL, '..yyy..nn..yyy..kkkk', ST_NORMAL);
  TCol('# Titre', LG_MD, ST_NORMAL, 'HHHHHHH', ST_NORMAL);
  TCol('```js', LG_MD, ST_NORMAL, 'ddddd', ST_FENCE);
  TCol('let a;', LG_MD, ST_FENCE, 'CCCCCC', ST_FENCE);
  TCol('```', LG_MD, ST_FENCE, 'ddd', ST_NORMAL);
  S := ColClass('/** @param {string} s */', LG_JS, ST_NORMAL, E);
  TCheck('JSDoc (@balise)', (Copy(S, 1, 3) = 'ccc') And (Copy(S, 5, 6) = 'dddddd') And (E And 7 = ST_NORMAL), S);
  S := ColClass('console.log(process.argv);', LG_JS, ST_NORMAL, E);
  TCheck('objets globaux', (Copy(S, 1, 7) = 'ggggggg') And (Copy(S, 13, 7) = 'ggggggg'), S);
  { 2. UTF-8 <-> CP850 }
  S := U8ToCp(Chr($C3) + Chr($A9) + 't' + Chr($C3) + Chr($A0), Lost);
  TCheck('UTF-8 -> CP850', (S = #130't'#133) And Not Lost, S);
  S := CpToU8(#130#138);
  TCheck('CP850 -> UTF-8', S = Chr($C3) + Chr($A9) + Chr($C3) + Chr($A8), IStr(Length(S)));
  S := U8ToCp(Chr($E2) + Chr($9C) + Chr($93), Lost);
  TCheck('UTF-8 hors CP850 (signale)', Lost Or (S <> ''), S);
  { 3. positions de fichier (piles d'erreurs de node) }
  TLoc('    at main (C:\TS\APP.JS:12:5)', 'C:\TS\APP.JS', 12, 5);
  TLoc('C:\PROJ\index.js:3', 'C:\PROJ\index.js', 3, 0);
  TLoc('    at file:///C:/MES%20DOCS/a.mjs:7:2', 'C:\MES DOCS\a.mjs', 7, 2);
  TLoc('aucune position ici: 12', '', 0, 0);
  { messages de tsc }
  TLoc('BONJOUR.TS(6,7): error TS2322: Type ''string'' is not assignable to type ''number''.', 'BONJOUR.TS', 6, 7);
  TLoc('C:\TS\ERREURS.TS(10,19): error TS2345: Argument', 'C:\TS\ERREURS.TS', 10, 19);
  TLoc('src/outils.ts(12,3): error TS2304: Cannot find name ''x''.', 'src\outils.ts', 12, 3);
  TLoc('Fonction(1,2) sans extension', '', 0, 0);
  TLoc('error TS5023: Unknown compiler option ''--x''.', '', 0, 0);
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
  TFeed(#27 + '[1;32m' + #226#156#148 + ' ok' + #27 + '[39;22m' + #10);
  TCheck('symbole UTF-8 remplace', (OutN >= 4) And (Pos(' ok', OutText(3)) > 0), OutText(3));
  OutClearAll;
  { 5. package.json : lecture, modification, ecriture }
  F := WorkDir + 'TDTEST.JSO';
  If WOpen(F) Then
  Begin
    WL('{');
    WL('  "name": "essai",');
    WL('  "version": "1.0.0",');
    WL('  "scripts": {');
    WL('    "start": "node index.js",');
    WL('    "test": "node --test"');
    WL('  },');
    WL('  "dependencies": {');
    WL('    "express": "^4.19.2"');
    WL('  }');
    WL('}');
    Ok := WClose;
  End
  Else Ok := False;
  TCheck('ecriture du fichier d''essai', Ok, F);
  If Ok Then
  Begin
    Ok := JLoad(F);
    TCheck('JSON : lecture', Ok, JErr);
    If Ok Then
    Begin
      TCheck('JSON : name', JGet(0, 'name') = 'essai', JGet(0, 'name'));
      K := JFind(0, 'scripts');
      TCheck('JSON : scripts.start', (K >= 0) And (JGet(K, 'start') = 'node index.js'), '');
      K := JFind(0, 'dependencies');
      TCheck('JSON : dependencies.express', (K >= 0) And (JGet(K, 'express') = '^4.19.2'), '');
      JSet(0, 'version', '1.0.1', False);
      JSet(0, 'description', 'Essai "guillemets" et '#130, False);
      Ok := JSave(F);
      TCheck('JSON : ecriture', Ok, '');
      Ok := JLoad(F);
      TCheck('JSON : relecture', Ok And (JGet(0, 'version') = '1.0.1') And
             (JGet(0, 'description') = 'Essai "guillemets" et '#130) And (JGet(JFind(0, 'scripts'), 'test') = 'node --test'),
             JGet(0, 'description'));
    End;
    Assign(TF, F);
    Erase(TF);
    If IOResult <> 0 Then ;
  End;
  { 6. edition : retrait automatique, annuler, commenter }
  W := NewFilledDoc(64);
  If W >= 0 Then
  Begin
    Wins[W].Lang := LG_JS;
    UndoOff := True;
    If DocIns(W, 0, 'function f() {') Then ;
    If DocIns(W, 1, '}') Then ;
    UndoOff := False;
    Wins[W].Modified := False;
    UndoMarkSaved(W);
    Wins[W].CY := 0; Wins[W].CX := 14;
    UndoBegin(W, False);
    NewLine(W);
    UndoBegin(W, True);
    TypeChar(W, 'x');
    S := GetLine(W, 1);
    TCheck('retrait apres {', S = Spaces(TabSz) + 'x', '[' + S + ']');
    TCheck('annuler', UndoStep(W, False) And UndoStep(W, False) And (Wins[W].NLines = 2), IStr(Wins[W].NLines));
    TCheck('retablir', UndoStep(W, True) And (Wins[W].NLines = 3), IStr(Wins[W].NLines));
    Wins[W].SelOn := True; Wins[W].SAY := 0; Wins[W].SAX := 0; Wins[W].CY := 1; Wins[W].CX := 0;
    UndoBegin(W, False);
    CommentBlock(W, True);
    TCheck('commenter (//)', Copy(GetLine(W, 0), 1, 3) = '// ', GetLine(W, 0));
    UndoBegin(W, False);
    CommentBlock(W, False);
    TCheck('decommenter', GetLine(W, 0) = 'function f() {', GetLine(W, 0));
    CloseWinNow(W);
  End;
  { 7. arguments }
  TCheck('guillemets d''un argument', (QuoteArg('C:\MES DOCS\a.js') = '"C:\MES DOCS\a.js"') And (QuoteArg('a.js') = 'a.js'), '');
  TCheck('nom de paquet', PkgNameOf('Mon Projet') = 'mon-projet', PkgNameOf('Mon Projet'));
  { 8. ligne de commande de tsc et fichier produit, pour chaque cible }
  TsDecl := True; TsMap := True; TsStrict := False; TsNoEmit := False; TsNoCheck := False; TsRmCmt := False;
  TsOutDir := 'dist'; TsTarget := TG_ES2020;
  S := TscArgs('BONJOUR.TS', False);
  TCheck('tsc ES2020 --declaration --sourceMap --outDir', S = '--target es2020 --declaration --sourceMap --outDir dist BONJOUR.TS', S);
  S := TsOutName('C:\TS\BONJOUR.TS');
  TCheck('fichier produit (--outDir)', S = 'C:\TS\dist\BONJOUR.JS', S);
  TsOutDir := '';
  S := TsOutName('C:\TS\BONJOUR.TS');
  TCheck('fichier produit (.JS)', S = 'C:\TS\BONJOUR.JS', S);
  S := TsOutName('C:\P\mod.mts');
  TCheck('fichier produit (.mjs)', S = 'C:\P\mod.mjs', S);
  TsTarget := TG_ES5; TsStrict := True;
  S := TscArgs('a.ts', True);
  TCheck('tsc ES5 --strict --noEmit', S = '--target es5 --strict --declaration --sourceMap --noEmit a.ts', S);
  TsDecl := False; TsMap := False; TsStrict := False; TsNoCheck := True; TsTarget := TG_ESNEXT;
  S := TscArgs('a.ts', False);
  TCheck('tsc ESNext --noCheck', S = '--target esnext --noCheck a.ts', S);
  TsNoCheck := False; TsDecl := True; TsTarget := TG_OS2;
  S := TscArgs('BONJOUR.TS', False);
  TCheck('tsc cible OS/2', S = '--platform os2 BONJOUR.TS', S);
  S := TsOutName('C:\TS\BONJOUR.TS');
  TCheck('fichier produit (OS/2 : .EXE)', S = 'C:\TS\BONJOUR.EXE', S);
  TsTarget := TG_WIN;
  S := TscArgs('x.ts', False);
  TCheck('tsc cible Windows', S = '--platform win x.ts', S);
  TsTarget := TG_DOS;
  S := TscArgs('x.ts', False);
  TCheck('tsc cible DOS', (S = '--platform dos x.ts') And (TsOutName('C:\x.ts') = 'C:\x.exe'), S);
  TsTarget := TG_ES2015; TsDecl := False; TsRmCmt := True;
  S := TscArgs('"C:\MES DOCS\a.ts"', False);
  TCheck('tsc ES2015 --removeComments', S = '--target es2015 --removeComments "C:\MES DOCS\a.ts"', S);
  TsRmCmt := False; TsTarget := TG_ES2020;
  TCheck('source TypeScript', IsTsName('A.TS') And IsTsName('b.mts') And Not IsTsName('c.js'), '');
  { Telecharger un projet (demande 382) : liste (OS2.INI simule), ligne de GIT.EXE }
  TIniN := 0;
  GpN := 0;
  GpLoad;
  TCheck('projets : liste par defaut', (GpN = 1) And (GpName[1] = 'corail-TypeBlue') And
         (GpUrl[1] = 'https://github.com/gladir/corail-TypeBlue') And
         (GpDir[1] = 'C:\SOURCE\corail-TypeBlue'), IStr(GpN) + ' ' + GpName[1] + ' ' + GpDir[1]);
  Inc(GpN);
  GpName[GpN] := 'Essai'; GpUrl[GpN] := 'http://10.0.2.2:8000/essai.git'; GpDir[GpN] := 'D:\DEPOTS\Essai';
  GpSave;
  GpN := 0;
  GpLoad;
  TCheck('projets : ecrits puis relus', (GpN = 2) And (GpName[2] = 'Essai') And
         (GpUrl[2] = 'http://10.0.2.2:8000/essai.git') And (GpDir[2] = 'D:\DEPOTS\Essai') And
         (GpName[1] = 'corail-TypeBlue'), IStr(GpN));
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
  TIniN := 0;
  GpN := 0;
  GpLoad;
  TCheck('projets : sans reglage, le projet predefini', (GpN = 1) And (GpName[1] = 'corail-TypeBlue'), IStr(GpN));
  TCheck('projets : nom d''apres l''adresse', (GpRepoName('https://github.com/gladir/corail-TypeBlue') =
         'corail-TypeBlue') And (GpRepoName('http://h/x/depot.git/') = 'depot'), GpRepoName('http://h/x/depot.git/'));
  TCheck('projets : dossier par defaut', GpDefDir('Abc') = 'C:\SOURCE\Abc', GpDefDir('Abc'));
  TCheck('projets : noms permis', GpValidName('corail-TypeBlue') And Not GpValidName('a/b') And
         Not GpValidName('') And Not GpValidName('x:y'), '');
  S := GitArgs(GP_DEFURL, 'C:\SOURCE\corail-TypeBlue', False);
  TCheck('git clone : ligne de commande', S = 'clone https://github.com/gladir/corail-TypeBlue ' +
         'C:\SOURCE\corail-TypeBlue', S);
  S := GitArgs(GP_DEFURL, 'C:\MES PROJETS\Corail', True);
  TCheck('git pull : ligne de commande', S = '-C "C:\MES PROJETS\Corail" pull', S);
  TCheck('projets : chemin sans \ final', (NoSlash('C:\SOURCE\') = 'C:\SOURCE') And (NoSlash('C:\') = 'C:\'), '');
  TCheck('projets : dossier de destination (casse gardee)', (GpDest('C:\SOURCE\corail-TypeBlue\') =
         'C:\SOURCE\corail-TypeBlue') And (GpDest('C:/SOURCE/x') = 'C:\SOURCE\x') And (GpDest('SOURCE\x') = '') And
         (GpDest('C:\') = '') And (GpDest('C:\a\..\b') = ''), GpDest('C:\SOURCE\corail-TypeBlue\'));
  GpHelp;
  S := '';
  For K := 0 To MinI(LLen, 255) - 1 Do S := S + Chr(LBuf[K]);
  Ok := (LLen > 200) And (Pos('corail-TypeBlue', S) > 0) And (Pos('**', S) = 0);
  S := '';
  For K := 100 To MinI(LLen, 355) - 1 Do S := S + Chr(LBuf[K]);
  TCheck('projets : rubrique d''aide', Ok And (Pos('C:\SOURCE\corail-TypeBlue', S) > 0), IStr(LLen));
  TIniN := 0;
  Log('');
  Log('TSDEV /TEST : ' + IStr(TNb) + ' essais, ' + IStr(TBad) + ' echec(s)');
  If TBad = 0 Then Log('TSDEV /TEST : TOUT VA BIEN') Else Log('TSDEV /TEST : ECHECS');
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
  OutWin := -1; TreeWin := -1; ScrWin := -1; DepWin := -1;
  Drag := DG_NONE; DragWin := -1;
  PendCmd := 0; CloseCmd := CM_CLOSE;
  RunBusy := False; PtyH := -1; RunAfter := 0; RunKind := RK_NONE; RunSerial := 0;
  RingMem := 0; ThrTid := 0; ThrPty := -1; ThrDone := 0;
  RHead := 0; RTail := 0; InHead := 0; InTail := 0;
  RunState := Acc('Pr^et'); RunDone := False; RunDir := ''; RunCmd := ''; RunLabel := '';
  ShowTool := True; ShowStatus := True; ShowLines := True;
  TbHot := -1; TbSaved := ''; FirstOpen := True;
  Frame := 0; Client := 0; MenuHw := 0; CtxMenu := 0;
  ProjDir := ''; PkgOk := False; TrN := 0; ScN := 0; DpN := 0;
  InTxt := ''; InHN := 0; InHPos := 0; ShieldOk := False; UndoOff := False; MatchW := -1;
  UntitledSeq := 0; WinSeq := 0; StatusMsg := ''; LastSec := 0;
  FindText := ''; ReplText := ''; FindCase := False; FindWord := False;
  DlgFr := 0; OptFr := 0; FindFr := 0; AboutFr := 0; NpFr := 0; NbFr := 0; InModal := 0;
  GpFr := 0; GpCl := 0; GpLb := 0; GpSel := 0; GeFr := 0; GeCl := 0; GitRun := False; GitMsg := ''; TIniN := 0;
  For K := 0 To MAXWIN - 1 Do
  Begin
    Wins[K].Used := False;
    UntExtA[K] := '';
  End;
  For K := 1 To MAXREC Do Recent[K] := '';
  For K := 1 To MAXPREC Do PRecent[K] := '';
  TabSz := 2; UseTabs := False; Theme := 0; SaveBeforeRun := True; ClearOnRun := False; ShowNM := False;
  TsTarget := TG_ES2020; TsDecl := False; TsMap := False; TsStrict := False; TsNoEmit := False; TsNoCheck := False;
  TsRmCmt := False; TsOutDir := ''; TscFixed := ''; TsRunFile := ''; TsRunDir := ''; TsRunTarget := TG_ES2020;
  LocDir := ''; TscLast := '';
  ExeDir := UpStr(DirOf(FullPath(ParamStr(0))));
  GetDir(0, WorkDir);
  If (WorkDir <> '') And (WorkDir[Length(WorkDir)] <> '\') Then WorkDir := WorkDir + '\';
  StartDir := WorkDir;
  { CD-ROM (lecture seule) : le disque virtuel D: pour les fichiers de travail }
  If Not DirWritable(WorkDir) Then
    If DirWritable('D:\') Then WorkDir := 'D:\'
    Else If DirWritable('C:\') Then WorkDir := 'C:\';
  DlgDir := '';
  { sortie : OUTMAX lignes de OUTSLOT octets }
  OutMem := 0;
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
  Dummy := WinRegisterClass(Hab, Z('TSDEV'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('TDINPUT'), LongInt(@InputProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('TDOPEN'), LongInt(@OpenProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('TDLIST'), LongInt(@ListProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('TDFIND'), LongInt(@FindProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('TDOPTS'), LongInt(@OptProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('TDABOUT'), LongInt(@AboutProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('TDNEWP'), LongInt(@NpProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('TDBOOK'), LongInt(@NbProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('TDGIT'), LongInt(@GpProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('TDGITED'), LongInt(@GeProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('TSDEV'), Z2(PRODUCT), 0, 0, 0, LongInt(@Client));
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
    { sans fichier : les exemples (C:\TS) dans la boite Ouvrir }
    If IsDir('C:\TS') Then
    Begin
      DlgDir := 'C:\TS\';
      FirstOpen := False;
      If DirWritable('C:\TS\') Then
      Begin
        WorkDir := 'C:\TS\';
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
  OutLine(PRODUCT + ' ' + VERSION + Acc(' - EDI pour Zero TypeScript (TSC.EXE, compatible tsc ') + TSCVER + ').', OA_GRAY);
  OutLine(Acc('F9 : compiler, Ctrl+F9 : compiler et ex^ecuter, Maj+F9 : projet, F1 : aide. Cible : ') + TargetName(TsTarget) + '.', OA_GRAY);
  If FindTool('tsc') = '' Then
  Begin
    OutLine(Acc('Attention : TSC.EXE introuvable (') + ExeDir + Acc(', C:\, PATH). Outils, Options pour indiquer son chemin.'), OA_RED);
    StatusMsg := Acc('Attention : TSC.EXE introuvable (Outils, Options)');
  End;
  If W >= 0 Then Activate(W);
  If (ProjDir = '') And Not Opened And (FindTool('tsc') <> '') Then StatusMsg := Acc('Pr^et. F9 : compiler, Ctrl+F9 : ex^ecuter');
  MenuStates;
  UpdateWinMenu;
  Dummy := WinStartTimer(Hab, Client, 8, 100);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Redraw;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinStopTimer(Hab, Client, 8);
  If RunBusy Then
  Begin
    ThrPty := -1;
    If PtyH >= 0 Then Dummy := KSes(28, PtyH, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
