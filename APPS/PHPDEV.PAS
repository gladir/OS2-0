{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PHPDEV - PHP Developer, environnement de developpement PHP
                (scripts .php, gabarits Smarty .tpl et Twig .twig) qui
                execute les scripts par le PHP du Serveur Web (WEBSRV.EXE).
}

Program PHPDEV;

{$R-,S-,I-}

(* Compilation : OS2PC APPS\PHPDEV.PAS   (produit PHPDEV.EXE)

  PHP Developer est l'environnement de developpement (EDI) de PHP pour le
  Presentation Manager d'OS2-Zero (dossier Developer Kit du bureau). Il
  reprend la charpente de Perl Developer (APPS/PERLDEV.PAS) : fenetres
  multiples dessinees dans la zone client de la fenetre principale (MDI a
  la facon d'OS/2 : barre de titre aux couleurs du systeme, case de
  fermeture et d'agrandissement, bords et coin de redimensionnement,
  barres de defilement ; Fenetre, Cascade, Mosaique, liste des fenetres),
  menus d'OS/2 avec mnemoniques, boites de dialogue grises, barre
  d'outils et ligne d'etat.

  Le PHP : l'EDI ne contient pas d'interprete PHP. Il se sert de celui du
  Serveur Web d'OS2-Zero (APPS/WEBSRV.PAS : le lexique et les fonctions
  de PHPCW32 de DEV-COOLS, environ 280 fonctions, sorties de PHP 8). Le
  mode ligne de commande du serveur execute une page sans le reseau et
  sans demarrer le serveur :
      WEBSRV /PSP fichier.php [requete]
  ecrit sur la sortie standard ce que la page produit ; la requete
  (nom=valeur&...) remplit $_GET et $_REQUEST. Une erreur s'ecrit
  "*** compilation : message (ligne N)" ou "*** erreur ligne N : message"
  et WEBSRV rend alors le code de sortie 1. WEBSRV.EXE est cherche dans
  les Options (Outils, Options), sinon dans le PATH, sinon a cote de
  l'EDI, sinon dans C:\.

  Execution sans gel du bureau : un programme de PM n'est pas preempte.
  L'EDI ne fait donc jamais d'attente. Le script est lance dans un
  pseudo-terminal du noyau (KrnSesCtl 25 a 29, le meme mecanisme que le
  serveur SSH) : une session texte invisible dont l'ecran est traduit en
  flot d'octets (texte UTF-8, sequences ANSI, CR LF). Un fil separe
  (DosCreateThread, pile de 64 Ko) lit ce flot toutes les 30 ms
  (KrnSesCtl 26) et le range dans un anneau de 256 Ko. Le fil ne
  manipule que des entiers et des tampons d'octets. Une minuterie de PM
  (100 ms) vide l'anneau dans la fenetre Sortie (UTF-8 -> page 850,
  couleurs ANSI). Arreter (Maj+F5, bouton rouge) ferme le pseudo-terminal :
  le noyau termine ses processus.

  Code de sortie : le pseudo-terminal ne le donne pas ; le script est
  donc lance par CMD.EXE /C "WEBSRV.EXE /PSP ... & ECHO [[PHPDEV-EXIT
  %ERRORLEVEL%]]". La ligne de cette marque est retiree de la Sortie et
  le code est affiche a la fin ("[Termine en 0,4 s, code de sortie 1]").
  CMD.EXE /C refait la commande avec ParamStr, qui retire les guillemets :
  une ligne qui en contient (requete a=1&b=2, chemin avec des espaces)
  lance donc WEBSRV.EXE directement, sans code de sortie ; les messages
  "*** ..." suffisent a reconnaitre l'erreur.

  Fenetre Sortie : ce que la page ecrit (HTML ou texte), au fil de l'eau,
  3000 lignes gardees. Les messages d'erreur du PHP du Serveur Web
  ("*** compilation : ... (ligne N)", "*** erreur ligne N : ...") et les
  messages a la facon de PHP ("... in FICHIER on line N") sont
  soulignes : un double-clic ouvre le fichier a la ligne N ; F8 / Maj+F8
  passent d'un message a l'autre. Apres une execution en erreur, la ligne
  fautive est marquee et atteinte dans le source. Executer, Apercu HTML
  (Ctrl+F9) range la sortie dans une nouvelle fenetre coloree comme du
  HTML, que l'on peut enregistrer. La zone Entree en bas de la Sortie
  lance une commande (dir, cls, websrv /status...).

  Editeur : lignes de 250 caracteres au plus rangees dans un bloc
  DosAllocMem qui double quand il est plein, annuler et retablir sur
  plusieurs niveaux, presse-papiers de PM, Rechercher/Remplacer, Aller a
  la ligne, commenter/decommenter (// en PHP, {* *} en Smarty, {# #} en
  Twig, <!-- --> en HTML), indentation de bloc, retrait automatique apres
  une accolade, accolade correspondante, numeros de ligne. Fichiers en
  UTF-8 (avec ou sans BOM) ou en page 850 ; fin de ligne LF ou CR LF
  gardee. Police : systeme 8 x 16, normale ou grasse.

  Coloration (LexLine), choisie selon l'extension :
    - .php .phtml .inc .php3 a .php8 : HTML autour du PHP. Dans le HTML :
      balises, attributs et leurs valeurs, entites &amp;, commentaires
      <!-- -->, contenu de <script> et <style>. Entre <?php ... ?> et
      <?= ... ?> : mots reserves (if, foreach, function, echo, return,
      match, fn...), fonctions (celles du PHP du Serveur Web : strlen,
      array_keys, json_encode...), constantes (true, false, null,
      PHP_EOL), variables $x (et $this, $$x), chaines '...' et "..."
      (variables {$a['k']} et sequences \n en couleur dans les chaines
      doubles), heredoc <<<FIN et nowdoc <<<'FIN' (corps jusqu'a la ligne
      du terminateur, PHP 7.3 : terminateur indente), commentaires //, #
      et /* ... */ (sur plusieurs lignes), nombres (0x1F, 0b101, 1_000,
      1.5e3), balises <?php ?> en couleur propre ;
    - .tpl (Smarty) : HTML et balises de Smarty { ... } : {$var},
      {$a.b|upper}, {if}, {elseif}, {foreach}, {/foreach}, {include},
      {assign}, {block}, {extends}... ; modificateurs |escape:'html' ;
      commentaires {* ... *} (sur plusieurs lignes) ; "{" suivi d'un
      espace reste du texte (auto_literal de Smarty 3), ce qui garde le
      JavaScript et le CSS lisibles ; {literal}...{/literal} ;
    - .twig (Twig) : HTML et {{ expression }}, {% instruction %} (if,
      for, block, extends, set, macro, include...), {# commentaire #}
      (sur plusieurs lignes), filtres |upper |escape('html') ; mots
      and, or, not, in, is ;
    - .htm .html : HTML (le PHP entre <?php ?> y est aussi colore).
  L'etat au debut de chaque ligne (genre : HTML, balise, commentaire,
  PHP, chaine, heredoc, commentaire de gabarit... et numero du
  terminateur d'un heredoc) tient dans un octet garde dans le bloc du
  document. Trois themes : Standard, Papier, Sans coloration.

  Menus : Fichier (Nouveau, modeles : script PHP, page PHP et HTML,
  formulaire, fonctions, gabarit Smarty, gabarit Twig, page HTML ;
  Ouvrir, Exemples de C:\PHP, Ouvrir un dossier (explorateur), Fermer
  le dossier, Telecharger un projet (boite "Telecharger des projets" :
  depots Git telecharges par GIT.EXE clone, voir plus bas),
  Enregistrer, Enregistrer sous (.php .tpl .twig .html), recents),
  Edition, Rechercher, Affichage, Executer (Executer F5 : WEBSRV /PSP,
  Executer, Apercu HTML Ctrl+F9, Requete $_GET Ctrl+R, Executer dans une
  fenetre OS/2, Arreter Maj+F5), Outils (Etat du Serveur Web, Console du
  Serveur Web, Analyse de la securite du Serveur Web, Fenetre de
  commandes, Options), Fenetre, Aide (Aide sur le mot F1 : rubrique de
  la fonction PHP sous le curseur, Aide de l'EDI, Rappel du langage PHP,
  Fonctions du PHP du Serveur Web, Rappel de Smarty et de Twig,
  Raccourcis, A propos).

  Telecharger un projet (demande 333) : la boite "Telecharger des
  projets" liste des depots Git (nom, adresse, dossier de destination),
  avec les boutons Telecharger, Ajouter..., Modifier..., Supprimer,
  Fermer et Aide. Projet predefini : Corail-DarkSlateBlue
  (https://github.com/gladir/Corail-DarkSlateBlue), telecharge dans
  C:\SOURCE\Corail-DarkSlateBlue. Telecharger lance GIT.EXE clone (ou
  GIT.EXE -C dossier pull si le depot est deja la) dans le
  pseudo-terminal, comme Executer : le bureau n'est pas gele ; a la fin
  (code de sortie 0), le dossier est ouvert dans l'explorateur et va
  dans les Dossiers recents. Details : partie "Fichier, Telecharger un
  projet" plus bas.

  Les gabarits Smarty et Twig sont ouverts, colores et edites ; le Serveur
  Web ne les execute pas (il n'a pas de moteur Smarty ni Twig) : Executer
  sur un gabarit le dit dans la Sortie.

  Reglages : OS2.INI, application PHPDEV (PrfWriteProfileString de
  PMMERGE) : chemin de WEBSRV.EXE, requete, repertoire de travail,
  police, tabulation, theme, fichiers et dossiers recents, projets a
  telecharger (GitProjects, GitNName, GitNUrl, GitNDir). Lance sans
  fichier, l'EDI se place dans C:\PHP (exemples) s'il existe.

  Parametres : PHPDEV [fichier | dossier ...] ; PHPDEV /TEST : essais
  internes sans fenetre (coloration du PHP, du HTML, de Smarty et de
  Twig, UTF-8, positions des messages d'erreur, marque du code de
  sortie, edition, arguments, liste des projets a telecharger et ligne
  de commande de GIT.EXE), resultats sur COM1. *)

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

  PRODUCT = 'PHP Developer';
  VERSION = '1.0';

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
  CM_VTREE = 301; CM_VOUT = 304;
  CM_VTOOL = 305; CM_VSTATUS = 306; CM_VLINES = 307;
  CM_POPEN = 402; CM_PCLOSE = 403; CM_PREFRESH = 406;
  CM_GITDL = 404;                      { Fichier, Telecharger un projet (git clone) }
  CM_PRECMENU = 410; CM_PREC0 = 411;   { 411..414 : dossiers recents ; 415 : (aucun) }
  CM_PRECNONE = 415;
  CM_RUNFILE = 501; CM_RUNARGS = 503; CM_PREVIEW = 504; CM_STOP = 505;
  CM_EVAL = 507; CM_RUNWIN = 510;
  CM_WSTATUS = 570; CM_PHPVER = 571; CM_OPTIONS = 572; CM_CMDWIN = 573; CM_WCONSOLE = 574;
  CM_WAUDIT = 575;
  CM_CASCADE = 601; CM_TILE = 602; CM_NEXT = 603; CM_WINLIST = 604; CM_CLOSEALL = 605;
  CM_WIN0 = 610;                       { 610..625 : fenetres ouvertes (menu Fenetre) }
  CM_HELP = 701; CM_LANG = 702; CM_FUNCS = 703; CM_KEYS = 704; CM_ABOUT = 705;
  CM_WORDHELP = 706; CM_TPLHELP = 707;
  { menus contextuels et boutons des fenetres }
  CM_OUTCLR = 801; CM_OUTCOPY = 802; CM_OUTCOPYALL = 803; CM_OUTGO = 804;
  CM_TREEOPEN = 810; CM_TREEREF = 811; CM_TREERUN = 813;

  { dialogues }
  DM_SAVEAS = 1; DM_GOTO = 3; DM_ARGS = 4; DM_OPEN = 5; DM_DIR = 6;
  DM_WINLIST = 8; DM_EVAL = 9;
  ID_DOK = 1; ID_DCANCEL = 2; ID_DEF = 20; ID_DLIST = 21;

  { --- limites et dimensions --- }
  MAXWIN = 16;                         { fenetres (sources, Sortie, explorateur, aide) }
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
  STRIPH = 24;                         { boutons en haut d'une fenetre de liste }
  INH = 22;                            { ligne d'entree de la fenetre Sortie }
  GUTC = 6;                            { colonnes des numeros de ligne }
  WK_EDIT = 1; WK_OUT = 2; WK_TREE = 3;
  DG_NONE = 0; DG_MOVE = 1; DG_SIZE = 2; DG_VTHUMB = 3; DG_HTHUMB = 4; DG_SEL = 5;

  { langages de la coloration }
  LG_TEXT = 0; LG_PHP = 1; LG_HTML = 2; LG_SMARTY = 3; LG_TWIG = 4;
  { encodages et fins de ligne }
  EN_UTF8 = 0; EN_BOM = 1; EN_850 = 2;
  EL_LF = 0; EL_CRLF = 1;

  { etats du lexeur au debut d'une ligne (4 bits bas : genre ; 4 bits
    hauts : complement, voir LexLine) }
  ST_HTML = 0; ST_TAG = 1; ST_HCMT = 2; ST_PHP = 3; ST_PBCMT = 4; ST_PDQ = 5; ST_PSQ = 6;
  ST_HERE = 7; ST_SMCMT = 8; ST_TWCMT = 9; ST_TPL = 10; ST_SCRIPT = 11; ST_STYLE = 12;
  ST_LITERAL = 13;

  { travaux lances (genre de la derniere execution) }
  RK_NONE = 0; RK_RUN = 1; RK_PREVIEW = 2; RK_INFO = 7;
  RK_GIT = 8;                          { GIT.EXE clone / pull (Telecharger un projet) }

  { sortie : lignes gardees, octets par ligne (texte, puis attributs) }
  OUTMAX = 3000; OUTSLOT = 512; OUTLEN = 250;
  RINGSZ = 262144; INSZ = 4096;

  { marque ecrite par CMD.EXE apres WEBSRV.EXE : code de sortie du script }
  EXITMARK = '[[PHPDEV-EXIT ';

Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;
  TWin = Record
    Used : Boolean;
    Kind : LongInt;                    { WK_EDIT, WK_OUT, WK_TREE }
    X, Y, W, H : LongInt;              { position dans la zone de travail (haut gauche) }
    Max : Boolean;
    FileName : String;                 { '' : sans nom }
    Untitled : LongInt;                { numero de SANSNOMn.PHP }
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
    ErrLine, ErrCol : LongInt;         { ligne marquee par une erreur du PHP (0 : aucune) }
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
  OutWin, TreeWin : LongInt;           { fenetres uniques (-1 : fermees) }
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
  WebFixed, RunArgs, RunDirOpt, EvalLast : String;
  TabSz, Theme : LongInt;
  UseTabs, BoldFont, SaveBeforeRun, ClearOnRun : Boolean;
  { fichiers et dossiers recents }
  Recent : Array[1..MAXREC] Of String;
  PRecent : Array[1..MAXPREC] Of String;
  { dossier ouvert (avec \ final) : explorateur }
  ProjDir : String;
  { explorateur du dossier }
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
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';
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
  (noms longs de HPFS) }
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
  Assign(F, D + 'PHPDEV.$$$');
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
  la ligne marquee par une erreur du PHP }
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
{ Coloration syntaxique : PHP, HTML, Smarty, Twig                       }
{ ==================================================================== }
(* LexLine analyse la ligne S commencee dans l'etat St et rend l'etat a la
  fin de la ligne ; avec Paint, la classe de chaque caractere (TK_...) est
  mise dans Col. Le meme code sert au calcul des etats de debut de ligne
  (StateAt) et au dessin : ils ne peuvent pas diverger. Les classes sont
  traduites en couleurs au dessin, selon le theme (ThemeCol).

  Etat (un octet) : 4 bits bas = genre (ST_HTML texte HTML, ST_TAG dans
  une balise <...> restee ouverte, ST_HCMT commentaire <!-- -->, ST_PHP
  code PHP entre <?php et ?>, ST_PBCMT commentaire PHP de bloc, ST_PDQ
  et ST_PSQ chaine PHP ouverte, ST_HERE corps d'un heredoc, ST_SMCMT
  commentaire Smarty, ST_TWCMT commentaire Twig, ST_TPL balise de
  gabarit ouverte, ST_SCRIPT contenu de <script>, ST_STYLE contenu de
  <style>, ST_LITERAL bloc {literal} de Smarty) ; 4 bits hauts = genre
  de la balise (1 : <script>, 2 : <style>) pour ST_TAG, contexte de
  retour apres ?> (0 : HTML, 1 : script, 2 : style) pour le PHP et ses
  chaines et commentaires, numero du terminateur dans HereTab (1 a 15)
  pour ST_HERE, fermant attendu (0 : } de Smarty, 1 : }} de Twig, 2 : %}
  de Twig) pour ST_TPL. HereTab ne fait que grandir (le meme terminateur
  garde le meme numero) : le calcul des etats reste stable.

  Le langage vient de l'extension (LangOf) : LG_PHP (.php : HTML autour
  du PHP), LG_HTML (.html : HTML, le PHP aussi reconnu), LG_SMARTY
  (.tpl), LG_TWIG (.twig). Les balises de gabarit et le PHP sont aussi
  reconnus dans les valeurs d'attributs (href="{$url}", "<?= $x ?>"). *)

Const
  TK_TEXT = 0; TK_KW = 1; TK_FUNC = 2; TK_STR = 3; TK_ESC = 4; TK_NUM = 5; TK_CMT = 6; TK_VAR = 7;
  TK_CONST = 8; TK_HERE = 9; TK_PHPTAG = 10; TK_TAG = 11; TK_ATTR = 12; TK_AVAL = 13; TK_ENT = 14;
  TK_TPL = 15; TK_FLT = 16;
  NTK = 17;
  NTHEME = 3;
  { couleurs des classes : Standard (fond blanc), Papier (fond gris clair),
    Sans coloration }
  ThemeCol : Array[0..NTHEME * NTK - 1] Of LongInt = (
    CLR_BLACK, CLR_DARKBLUE, CLR_DARKCYAN, CLR_DARKRED, CLR_PINK, CLR_RED, CLR_DARKGREEN,
    CLR_DARKPINK, CLR_BROWN, CLR_DARKRED, CLR_RED, CLR_BLUE, CLR_DARKCYAN, CLR_DARKRED, CLR_BROWN,
    CLR_DARKGREEN, CLR_BROWN,
    CLR_BLACK, CLR_BLUE, CLR_DARKCYAN, CLR_RED, CLR_DARKPINK, CLR_DARKPINK, CLR_DARKGREEN,
    CLR_DARKBLUE, CLR_BROWN, CLR_RED, CLR_DARKRED, CLR_DARKBLUE, CLR_DARKCYAN, CLR_RED, CLR_BROWN,
    CLR_DARKGREEN, CLR_DARKRED,
    CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK,
    CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK, CLR_BLACK,
    CLR_BLACK, CLR_BLACK);
  ThemeBg : Array[0..NTHEME - 1] Of LongInt = (CLR_WHITE, CLR_PALEGRAY, CLR_WHITE);

  { mots reserves de PHP (sans tenir compte de la casse) }
  KW1 = ' abstract and array as break callable case catch class clone const continue declare default do ' +
        'echo else elseif empty enddeclare endfor endforeach endif endswitch endwhile enum extends final ';
  KW2 = ' finally fn for foreach function global goto if implements include include_once instanceof ' +
        'insteadof interface isset list match namespace new or print private protected public readonly ';
  KW3 = ' require require_once return static switch throw trait try unset use var while xor yield exit ' +
        'die self parent ';
  { constantes }
  CN1 = ' TRUE FALSE NULL PHP_EOL PHP_VERSION PHP_OS PHP_OS_FAMILY PHP_INT_MAX PHP_INT_MIN PHP_INT_SIZE ' +
        'PHP_FLOAT_EPSILON PHP_FLOAT_MAX DIRECTORY_SEPARATOR M_PI M_E NAN INF E_ALL E_ERROR E_WARNING ';
  CN2 = ' E_NOTICE E_STRICT SORT_REGULAR SORT_NUMERIC SORT_STRING JSON_PRETTY_PRINT JSON_UNESCAPED_UNICODE ' +
        'JSON_UNESCAPED_SLASHES ENT_QUOTES ENT_HTML5 STR_PAD_LEFT STR_PAD_RIGHT STR_PAD_BOTH FILE_APPEND ';
  CN3 = ' FILE_IGNORE_NEW_LINES FILE_SKIP_EMPTY_LINES LOCK_EX COUNT_RECURSIVE __FILE__ __LINE__ __DIR__ ' +
        '__FUNCTION__ PHP_SESSION_ACTIVE PHP_SESSION_NONE MYSQLI_ASSOC MYSQLI_NUM ';
  { fonctions du PHP du Serveur Web (WEBSRV.PAS, tableau PhpFnNames, et
    formes particulieres de son compilateur) }
  FN1 = ' strlen strtoupper strtolower ucfirst lcfirst ucwords trim ltrim rtrim chop substr strpos stripos ' +
        'strrpos strripos str_replace str_ireplace str_repeat str_pad str_split strrev strcmp strcasecmp ';
  FN2 = ' strncmp strncasecmp strnatcmp strstr stristr strrchr substr_count substr_replace nl2br ' +
        'htmlspecialchars htmlentities html_entity_decode htmlspecialchars_decode strip_tags addslashes ';
  FN3 = ' stripslashes urlencode rawurlencode urldecode rawurldecode base64_encode base64_decode md5 sha1 ' +
        'crc32 number_format sprintf printf vsprintf wordwrap implode join explode chr ord dechex hexdec ';
  FN4 = ' decbin bindec decoct octdec bin2hex str_contains str_starts_with str_ends_with mb_strlen mb_substr ' +
        'mb_strtoupper mb_strtolower str_word_count uniqid lcg_value json_encode json_decode quotemeta ';
  FN5 = ' abs ceil floor round sqrt pow intdiv max min rand mt_rand random_int mt_srand srand mt_getrandmax ' +
        'getrandmax pi fmod exp log log10 log2 sin cos tan asin acos atan atan2 is_nan is_finite ';
  FN6 = ' is_infinite deg2rad rad2deg hypot base_convert intval floatval doubleval strval boolval gettype ' +
        'get_debug_type is_int is_integer is_long is_float is_double is_string is_bool is_array ';
  FN7 = ' is_numeric is_null is_scalar is_object is_iterable is_countable var_dump print_r var_export count ' +
        'sizeof array_keys array_values in_array array_search array_key_exists key_exists array_merge ';
  FN8 = ' array_push array_pop array_shift array_unshift array_slice array_splice array_reverse array_sum ' +
        'array_product sort rsort asort arsort ksort krsort array_unique array_flip array_fill ';
  FN9 = ' array_fill_keys range array_combine array_column array_rand shuffle array_count_values ' +
        'array_key_first array_key_last array_filter array_pad array_chunk array_diff array_diff_key ';
  FN10 = ' array_intersect array_intersect_key array_is_list reset end current key next prev array_replace ' +
         'date gmdate time mktime gmmktime strtotime checkdate date_default_timezone_set ';
  FN11 = ' date_default_timezone_get microtime hrtime idate header headers_sent http_response_code setcookie ' +
         'session_start session_destroy session_id session_unset session_status session_regenerate_id ';
  FN12 = ' defined constant phpversion php_uname php_sapi_name error_reporting ini_set ini_get set_time_limit ' +
         'ob_start ob_get_clean ob_get_contents ob_end_clean ob_end_flush ob_get_level usleep sleep ';
  FN13 = ' flush getenv gethostname error_log trigger_error mail memory_get_usage memory_get_peak_usage ' +
         'gc_collect_cycles file_exists file_get_contents file_put_contents file is_file is_dir ';
  FN14 = ' is_readable is_writable basename dirname pathinfo filesize filemtime unlink mkdir rmdir scandir ' +
         'glob realpath fopen fgets fgetc fwrite fputs fclose feof mysqli_connect pg_connect ';
  FN15 = ' mysqli_error mysqli_errno mysqli_connect_error mysqli_connect_errno mysqli_set_charset ' +
         'mysqli_select_db pg_last_error pg_escape_string pg_escape_literal pg_connection_status define ';
  FN16 = ' function_exists compact mysqli_query mysqli_fetch_assoc mysqli_fetch_row mysqli_fetch_array ' +
         'mysqli_fetch_all mysqli_num_rows mysqli_affected_rows mysqli_real_escape_string mysqli_close ';
  FN17 = ' mysqli_free_result mysqli_insert_id pg_query pg_fetch_assoc pg_fetch_row pg_fetch_array ' +
         'pg_fetch_all pg_num_rows pg_affected_rows pg_close pg_free_result pg_query_params ';
  { JavaScript (contenu de <script>) }
  JSKW = ' var let const function return if else for while do break continue switch case default new ' +
         'this typeof instanceof try catch finally throw class extends true false null undefined of in async await ';
  { Smarty : mots des expressions }
  SMKW = ' eq ne neq gt lt ge gte le lte and or not mod is as even odd div by true false null ';
  { Twig : mots reserves, tests et operateurs }
  TWKW1 = ' if elseif else endif for endfor in block endblock extends include set endset macro endmacro ' +
          'import from as with only and or not is defined null none true false apply endapply embed endembed ';
  TWKW2 = ' use verbatim endverbatim spaceless endspaceless autoescape endautoescape filter endfilter do ' +
          'flush sandbox endsandbox deprecated ignore missing starts ends matches same divisible by even odd ' +
          'empty iterable b-and b-or b-xor ';

Var
  Col : Array[0..257] Of Byte;         { classes des caracteres de la ligne analysee }
  LexPaint : Boolean;
  LexLang : LongInt;                   { langage de la ligne analysee }
  HereTab : Array[1..15] Of String[40]; { terminateurs : I/N (interpole ou nowdoc), nom }
  HereN : LongInt;
  PendHere : LongInt;                  { heredoc annonce sur la ligne (corps a la suivante) }
  LexKind, LexX : LongInt;             { etat courant de l'analyse (genre, complement) }
  TplCtx, TplMode : LongInt;           { balise de gabarit : contexte de retour, fermant attendu }

{ contexte d'une balise de gabarit sur deux bits : HTML, balise,
  script, style }
Function CtxCode(K : LongInt) : LongInt;
Begin
  Case K Of
    ST_TAG : CtxCode := 1;
    ST_SCRIPT : CtxCode := 2;
    ST_STYLE : CtxCode := 3;
  Else
    CtxCode := 0;
  End;
End;

Function CtxKind(C : LongInt) : LongInt;
Begin
  Case C Of
    1 : CtxKind := ST_TAG;
    2 : CtxKind := ST_SCRIPT;
    3 : CtxKind := ST_STYLE;
  Else
    CtxKind := ST_HTML;
  End;
End;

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

Function IsKeyword(Const Wd : String) : Boolean;
Var L : String;
Begin
  L := LowStr(Wd);
  IsKeyword := InList(L, KW1) Or InList(L, KW2) Or InList(L, KW3);
End;

Function IsConst(Const Wd : String) : Boolean;
Var U : String;
Begin
  U := UpStr(Wd);
  IsConst := InList(U, CN1) Or InList(U, CN2) Or InList(U, CN3);
End;

Function IsFunc(Const Wd : String) : Boolean;
Var L : String;
Begin
  L := LowStr(Wd);
  IsFunc := InList(L, FN1) Or InList(L, FN2) Or InList(L, FN3) Or InList(L, FN4) Or InList(L, FN5) Or
            InList(L, FN6) Or InList(L, FN7) Or InList(L, FN8) Or InList(L, FN9) Or InList(L, FN10) Or
            InList(L, FN11) Or InList(L, FN12) Or InList(L, FN13) Or InList(L, FN14) Or InList(L, FN15) Or
            InList(L, FN16) Or InList(L, FN17);
End;

Function IsTwigKw(Const Wd : String) : Boolean;
Begin
  IsTwigKw := InList(Wd, TWKW1) Or InList(Wd, TWKW2);
End;

{ numero du terminateur de heredoc Spec (ajoute au besoin) ; 0 : table
  pleine }
Function HereIdx(Const Spec : String) : LongInt;
Var K : LongInt;
Begin
  HereIdx := 0;
  For K := 1 To HereN Do
    If HereTab[K] = Spec Then
    Begin
      HereIdx := K;
      Exit;
    End;
  If HereN < 15 Then
  Begin
    Inc(HereN);
    HereTab[HereN] := Spec;
    HereIdx := HereN;
  End;
End;

{ S contient Sub en K (sans tenir compte de la casse) }
Function AtCI(Const S : String; K : LongInt; Const Sub : String) : Boolean;
Var J : LongInt;
Begin
  AtCI := False;
  If K + Length(Sub) - 1 > Length(S) Then Exit;
  For J := 1 To Length(Sub) Do
    If UpCase(S[K + J - 1]) <> UpCase(Sub[J]) Then Exit;
  AtCI := True;
End;

Function At(Const S : String; K : LongInt; Const Sub : String) : Boolean;
Begin
  At := (K + Length(Sub) - 1 <= Length(S)) And (Copy(S, K, Length(Sub)) = Sub);
End;

{ nombre en K : 0x1F, 0b1010, 0o17, 1_000, 3.14e-2 ; rend l'indice qui
  suit }
Function LexNumber(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  If (S[J] = '0') And (J < N) And (Pos(S[J + 1], 'xXbBoO') > 0) Then
  Begin
    J := J + 2;
    While (J <= N) And IsIdCh(S[J]) Do Inc(J);
  End
  Else
  Begin
    While (J <= N) And (IsDigit(S[J]) Or (S[J] = '_')) Do Inc(J);
    If (J < N) And (S[J] = '.') And IsDigit(S[J + 1]) Then
    Begin
      Inc(J);
      While (J <= N) And (IsDigit(S[J]) Or (S[J] = '_')) Do Inc(J);
    End;
    If (J < N) And ((S[J] = 'e') Or (S[J] = 'E')) And (IsDigit(S[J + 1]) Or (S[J + 1] = '+') Or (S[J + 1] = '-')) Then
    Begin
      J := J + 2;
      While (J <= N) And IsDigit(S[J]) Do Inc(J);
    End;
  End;
  SetC(K, J - 1, TK_NUM);
  LexNumber := J;
End;

{ ---------------------------------------------------------------- }
{ PHP                                                                }
{ ---------------------------------------------------------------- }

{ variable dans une chaine qui interpole, en K ($x, $a['k'], $a[0],
  $o->p, accolade-dollar, dollar-accolade) ; rend l'indice qui suit }
Function LexInterpVar(Const S : String; K, B : LongInt) : LongInt;
Var J, D : LongInt;
Begin
  LexInterpVar := K + 1;
  If (S[K] = '{') Or ((S[K] = '$') And (K < B) And (S[K + 1] = '{')) Then
  Begin
    (* {$expression} ou ${nom} : jusqu'a l'accolade fermante *)
    J := K + 1;
    If S[K] = '$' Then Inc(J);
    D := 1;
    While (J <= B) And (D > 0) Do
    Begin
      If S[J] = '{' Then Inc(D) Else If S[J] = '}' Then Dec(D);
      Inc(J);
    End;
    SetC(K, J - 1, TK_VAR);
    LexInterpVar := J;
    Exit;
  End;
  J := K + 1;
  While (J <= B) And IsIdCh(S[J]) Do Inc(J);
  If J = K + 1 Then Exit;
  { $a[...] (un seul niveau) ou $o->p }
  If (J <= B) And (S[J] = '[') Then
  Begin
    D := J + 1;
    While (D <= B) And (S[D] <> ']') And (S[D] <> '"') Do Inc(D);
    If (D <= B) And (S[D] = ']') Then J := D + 1;
  End
  Else If (J < B) And (S[J] = '-') And (S[J + 1] = '>') And (J + 2 <= B) And IsLetter(S[J + 2]) Then
  Begin
    J := J + 2;
    While (J <= B) And IsIdCh(S[J]) Do Inc(J);
  End;
  SetC(K, J - 1, TK_VAR);
  LexInterpVar := J;
End;

{ texte d'une chaine qui interpole de A a B : sequences \x et variables
  en couleur }
Procedure LexInterp(Const S : String; A, B, Base : LongInt);
Var J : LongInt;
Begin
  SetC(A, B, Base);
  J := A;
  While J <= B Do
  Begin
    If (S[J] = '\') And (J < B) Then
    Begin
      SetC(J, J + 1, TK_ESC);
      J := J + 2;
    End
    Else If ((S[J] = '$') And (J < B) And (IsLetter(S[J + 1]) Or (S[J + 1] = '{'))) Or
            ((S[J] = '{') And (J < B) And (S[J + 1] = '$')) Then
      J := LexInterpVar(S, J, B)
    Else Inc(J);
  End;
End;

{ fin (indice du guillemet fermant) d'une chaine PHP commencee en K ;
  0 : pas fermee sur la ligne ; \ protege le caractere suivant }
Function StrEnd(Const S : String; K : LongInt; Q : Char) : LongInt;
Var J : LongInt;
Begin
  StrEnd := 0;
  J := K;
  While J <= Length(S) Do
  Begin
    If S[J] = '\' Then J := J + 2
    Else If S[J] = Q Then
    Begin
      StrEnd := J;
      Exit;
    End
    Else Inc(J);
  End;
End;

{ corps d'une chaine PHP a partir de K (guillemet ouvrant deja passe) ;
  rend l'indice qui suit le fermant, ou N + 1 (chaine restee ouverte :
  LexKind = ST_PDQ ou ST_PSQ) }
Function LexPhpStr(Const S : String; K : LongInt; Q : Char) : LongInt;
Var E, N : LongInt;
Begin
  N := Length(S);
  E := StrEnd(S, K, Q);
  If E = 0 Then
  Begin
    If Q = '''' Then SetC(K, N, TK_STR) Else LexInterp(S, K, N, TK_STR);
    If Q = '''' Then LexKind := ST_PSQ Else LexKind := ST_PDQ;
    LexPhpStr := N + 1;
    Exit;
  End;
  If E > K Then
    If Q = '''' Then SetC(K, E - 1, TK_STR) Else LexInterp(S, K, E - 1, TK_STR);
  SetC(E, E, TK_STR);
  LexKind := ST_PHP;
  LexPhpStr := E + 1;
End;

{ fin du code PHP en K (?>) : retour au HTML (ou au contenu de <script>
  ou <style> d'ou l'on venait) }
Procedure PhpLeave;
Begin
  Case LexX Of
    1 : LexKind := ST_SCRIPT;
    2 : LexKind := ST_STYLE;
  Else
    LexKind := ST_HTML;
  End;
  LexX := 0;
End;

{ code PHP a partir de K (LexKind = ST_PHP) ; rend l'indice ou
  l'analyse continue (apres ?> : LexKind change) }
Function LexPhp(Const S : String; K : LongInt) : LongInt;
Var N, J, E, P : LongInt; Ch : Char; Wd, Spec : String; Interp : Boolean;
Begin
  N := Length(S);
  While K <= N Do
  Begin
    Ch := S[K];
    If Ch = ' ' Then
    Begin
      Inc(K);
      Continue;
    End;
    If (Ch = '?') And (K < N) And (S[K + 1] = '>') Then
    Begin
      SetC(K, K + 1, TK_PHPTAG);
      PhpLeave;
      LexPhp := K + 2;
      Exit;
    End;
    { commentaires // et # (jusqu'a la fin de la ligne ou ?>) ; #[ : attribut de PHP 8 }
    If ((Ch = '/') And (K < N) And (S[K + 1] = '/')) Or ((Ch = '#') And Not ((K < N) And (S[K + 1] = '['))) Then
    Begin
      J := K;
      While (J < N) And Not ((S[J] = '?') And (S[J + 1] = '>')) Do Inc(J);
      If (J < N) And (S[J] = '?') And (S[J + 1] = '>') Then
      Begin
        SetC(K, J - 1, TK_CMT);
        K := J;
        Continue;
      End;
      SetC(K, N, TK_CMT);
      LexPhp := N + 1;
      Exit;
    End;
    If (Ch = '/') And (K < N) And (S[K + 1] = '*') Then
    Begin
      E := Pos('*/', Copy(S, K + 2, 255));
      If E = 0 Then
      Begin
        SetC(K, N, TK_CMT);
        LexKind := ST_PBCMT;
        LexPhp := N + 1;
        Exit;
      End;
      E := K + 2 + E;
      SetC(K, E, TK_CMT);
      K := E + 1;
      Continue;
    End;
    If (Ch = '"') Or (Ch = '''') Or (Ch = '`') Then
    Begin
      SetC(K, K, TK_STR);
      If Ch = '`' Then K := LexPhpStr(S, K + 1, '"') Else K := LexPhpStr(S, K + 1, Ch);
      If LexKind <> ST_PHP Then
      Begin
        LexPhp := K;
        Exit;
      End;
      Continue;
    End;
    { heredoc <<<FIN, <<<"FIN", nowdoc <<<'FIN' }
    If (Ch = '<') And At(S, K, '<<<') Then
    Begin
      J := K + 3;
      While (J <= N) And (S[J] = ' ') Do Inc(J);
      Interp := True;
      If (J <= N) And ((S[J] = '"') Or (S[J] = '''')) Then
      Begin
        Interp := S[J] = '"';
        Inc(J);
      End;
      E := J;
      While (E <= N) And IsIdCh(S[E]) Do Inc(E);
      Wd := Copy(S, J, E - J);
      If (E <= N) And ((S[E] = '"') Or (S[E] = '''')) Then Inc(E);
      SetC(K, E - 1, TK_HERE);
      If (Wd <> '') And (PendHere = 0) Then
      Begin
        If Interp Then Spec := 'I' Else Spec := 'N';
        PendHere := HereIdx(Spec + Copy(Wd, 1, 39));
      End;
      K := E;
      Continue;
    End;
    If (Ch = '$') And (K < N) And (IsLetter(S[K + 1]) Or (S[K + 1] = '$') Or (S[K + 1] = '{')) Then
    Begin
      J := K + 1;
      While (J <= N) And (S[J] = '$') Do Inc(J);
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      SetC(K, J - 1, TK_VAR);
      K := J;
      Continue;
    End;
    If IsDigit(Ch) Or ((Ch = '.') And (K < N) And IsDigit(S[K + 1])) Then
    Begin
      K := LexNumber(S, K);
      Continue;
    End;
    If IsLetter(Ch) Or (Ch = '\') Then
    Begin
      J := K + 1;
      While (J <= N) And (IsIdCh(S[J]) Or (S[J] = '\')) Do Inc(J);
      Wd := Copy(S, K, J - K);
      { propriete ou methode (->nom, ::nom) : texte }
      P := K - 1;
      While (P >= 1) And (S[P] = ' ') Do Dec(P);
      If (P >= 2) And (((S[P] = '>') And (S[P - 1] = '-')) Or ((S[P] = ':') And (S[P - 1] = ':')) Or
         ((S[P] = '>') And (S[P - 1] = '?'))) Then
        SetC(K, J - 1, TK_TEXT)
      Else If IsKeyword(Wd) Then
      Begin
        SetC(K, J - 1, TK_KW);
        { nom de la fonction declaree }
        If LowStr(Wd) = 'function' Then
        Begin
          E := J;
          While (E <= N) And (S[E] = ' ') Do Inc(E);
          If (E <= N) And (S[E] = '&') Then Inc(E);
          P := E;
          While (P <= N) And IsIdCh(S[P]) Do Inc(P);
          If P > E Then SetC(E, P - 1, TK_FUNC);
          J := P;
        End;
      End
      Else If IsConst(Wd) Then SetC(K, J - 1, TK_CONST)
      Else If IsFunc(Wd) Then
      Begin
        E := J;
        While (E <= N) And (S[E] = ' ') Do Inc(E);
        If (E <= N) And (S[E] = '(') Then SetC(K, J - 1, TK_FUNC);
      End;
      K := J;
      Continue;
    End;
    Inc(K);
  End;
  LexPhp := N + 1;
End;

{ ligne du corps d'un heredoc (etat ST_HERE) : la ligne du terminateur
  (en tete, apres des espaces, suivi d'un caractere qui n'est pas d'un
  nom) le ferme et la suite de la ligne est du PHP ; rend l'indice ou
  continuer }
Function LexHere(Const S : String) : LongInt;
Var Spec, Wd : String; J, E, N : LongInt;
Begin
  N := Length(S);
  LexHere := N + 1;
  If (LexX < 1) Or (LexX > HereN) Then
  Begin
    LexKind := ST_PHP; LexX := 0;
    LexHere := 1;
    Exit;
  End;
  Spec := HereTab[LexX];
  Wd := Copy(Spec, 2, 40);
  J := 1;
  While (J <= N) And (S[J] = ' ') Do Inc(J);
  E := J + Length(Wd);
  If (Copy(S, J, Length(Wd)) = Wd) And ((E > N) Or Not IsIdCh(S[E])) Then
  Begin
    SetC(J, E - 1, TK_HERE);
    LexKind := ST_PHP; LexX := 0;
    LexHere := E;
    Exit;
  End;
  If Spec[1] = 'I' Then LexInterp(S, 1, N, TK_HERE) Else SetC(1, N, TK_HERE);
End;

{ ---------------------------------------------------------------- }
{ Balises de gabarits : Smarty et Twig                                }
{ ---------------------------------------------------------------- }

(* interieur d'une balise de gabarit a partir de K ; Mode 0 : Smarty
  (ferme par }), 1 : Twig {{ }} (ferme par }}), 2 : Twig {% %} (ferme
  par %}) ; First : le premier mot est le nom de la balise (Smarty) ;
  rend l'indice qui suit le fermant, ou N + 1 (balise restee ouverte :
  LexKind = ST_TPL) *)
Function LexTplBody(Const S : String; K, Mode : LongInt; First : Boolean) : LongInt;
Var N, J, E, D : LongInt; Ch : Char; Wd : String; Flt : Boolean;
Begin
  N := Length(S);
  D := 0;
  Flt := False;
  While K <= N Do
  Begin
    Ch := S[K];
    If Ch = ' ' Then
    Begin
      Inc(K);
      Continue;
    End;
    { fermant }
    If D = 0 Then
    Begin
      If (Mode = 0) And (Ch = '}') Then
      Begin
        SetC(K, K, TK_TPL);
        LexKind := TplCtx;
        LexTplBody := K + 1;
        Exit;
      End;
      If (Mode = 1) And At(S, K, '}}') Then
      Begin
        SetC(K, K + 1, TK_TPL);
        LexKind := TplCtx;
        LexTplBody := K + 2;
        Exit;
      End;
      If (Mode = 1) And At(S, K, '-}}') Then
      Begin
        SetC(K, K + 2, TK_TPL);
        LexKind := TplCtx;
        LexTplBody := K + 3;
        Exit;
      End;
      If (Mode = 2) And (At(S, K, '%}') Or At(S, K, '-%}')) Then
      Begin
        If Ch = '-' Then E := K + 2 Else E := K + 1;
        SetC(K, E, TK_TPL);
        LexKind := TplCtx;
        LexTplBody := E + 1;
        Exit;
      End;
    End;
    If (Ch = '{') Or (Ch = '[') Or (Ch = '(') Then Inc(D)
    Else If ((Ch = '}') Or (Ch = ']') Or (Ch = ')')) And (D > 0) Then Dec(D);
    If (Ch = '"') Or (Ch = '''') Then
    Begin
      E := StrEnd(S, K + 1, Ch);
      If E = 0 Then E := N;
      SetC(K, E, TK_STR);
      If (Ch = '"') And (Mode = 0) And (E > K + 1) Then LexInterp(S, K + 1, E - 1, TK_STR);
      K := E + 1;
      First := False;
      Continue;
    End;
    If (Ch = '$') And (Mode = 0) Then
    Begin
      J := K + 1;
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      SetC(K, J - 1, TK_VAR);
      K := J;
      First := False;
      Continue;
    End;
    If Ch = '|' Then
    Begin
      SetC(K, K, TK_FLT);
      Flt := True;
      Inc(K);
      Continue;
    End;
    If IsDigit(Ch) Then
    Begin
      K := LexNumber(S, K);
      First := False;
      Continue;
    End;
    If IsLetter(Ch) Then
    Begin
      J := K + 1;
      While (J <= N) And (IsIdCh(S[J]) Or ((Mode = 0) And (S[J] = '-') And (J < N) And IsLetter(S[J + 1]))) Do Inc(J);
      Wd := Copy(S, K, J - K);
      E := J;
      While (E <= N) And (S[E] = ' ') Do Inc(E);
      If Flt Then SetC(K, J - 1, TK_FLT)
      Else If (K > 1) And (S[K - 1] = '.') Then SetC(K, J - 1, TK_TEXT)
      Else If Mode = 0 Then
      Begin
        { Smarty : nom de la balise, attribut nom=, mots des expressions }
        If First Then SetC(K, J - 1, TK_KW)
        Else If (E <= N) And (S[E] = '=') And Not ((E < N) And (S[E + 1] = '=')) Then SetC(K, J - 1, TK_ATTR)
        Else If InList(LowStr(Wd), SMKW) Then SetC(K, J - 1, TK_KW)
        Else If (E <= N) And (S[E] = '(') Then SetC(K, J - 1, TK_FUNC);
      End
      Else
      Begin
        { Twig : mots reserves, fonctions, variables }
        If IsTwigKw(Wd) Then SetC(K, J - 1, TK_KW)
        Else If (E <= N) And (S[E] = '(') Then SetC(K, J - 1, TK_FUNC)
        Else SetC(K, J - 1, TK_VAR);
      End;
      Flt := False;
      First := False;
      K := J;
      Continue;
    End;
    If Ch = '/' Then
    Begin
      (* {/if} : fermeture d'une balise de Smarty *)
      If First And (Mode = 0) Then SetC(K, K, TK_TPL);
      Inc(K);
      Continue;
    End;
    If (Ch <> ':') And (Ch <> '-') Then Flt := False;
    First := False;
    Inc(K);
  End;
  { balise sur plusieurs lignes }
  TplMode := Mode;
  LexKind := ST_TPL;
  LexTplBody := N + 1;
End;

{ ouvrant d'une balise de gabarit en K (selon le langage) ; rend 0 s'il
  n'y en a pas, sinon analyse la balise et rend l'indice qui suit. Le
  contexte (HTML, script, style, balise) est garde dans LexX pendant la
  balise (TplCtx) et reprend ensuite. }
Function LexTplAt(Const S : String; K : LongInt) : LongInt;
Var N, E, Ctx : LongInt; Lit : Boolean;
Begin
  LexTplAt := 0;
  N := Length(S);
  If (S[K] <> '{') Or (K >= N) Then Exit;
  Ctx := LexKind;
  If (LexLang <> LG_SMARTY) And (LexLang <> LG_TWIG) Then Exit;
  TplCtx := Ctx;
  If LexLang = LG_SMARTY Then
  Begin
    If S[K + 1] = '*' Then
    Begin
      E := Pos('*}', Copy(S, K + 2, 255));
      If E = 0 Then
      Begin
        SetC(K, N, TK_CMT);
        LexKind := ST_SMCMT;
        LexTplAt := N + 1;
        Exit;
      End;
      E := K + 2 + E;
      SetC(K, E, TK_CMT);
      LexTplAt := E + 1;
      Exit;
    End;
    (* "{" suivi d'un espace : texte (auto_literal) *)
    If (S[K + 1] = ' ') Then Exit;
    Lit := AtCI(S, K, '{literal}');
    SetC(K, K, TK_TPL);
    E := LexTplBody(S, K + 1, 0, True);
    If Lit And (LexKind = Ctx) Then LexKind := ST_LITERAL;
    If (LexKind = ST_LITERAL) Then LexX := 0;
    LexTplAt := E;
    Exit;
  End;
  If LexLang = LG_TWIG Then
  Begin
    If S[K + 1] = '#' Then
    Begin
      E := Pos('#}', Copy(S, K + 2, 255));
      If E = 0 Then
      Begin
        SetC(K, N, TK_CMT);
        LexKind := ST_TWCMT;
        LexTplAt := N + 1;
        Exit;
      End;
      E := K + 2 + E;
      SetC(K, E, TK_CMT);
      LexTplAt := E + 1;
      Exit;
    End;
    If (S[K + 1] = '{') Or (S[K + 1] = '%') Then
    Begin
      E := K + 1;
      If (E < N) And (S[E + 1] = '-') Then Inc(E);
      SetC(K, E, TK_TPL);
      If S[K + 1] = '{' Then LexTplAt := LexTplBody(S, E + 1, 1, False)
      Else LexTplAt := LexTplBody(S, E + 1, 2, False);
    End;
  End;
End;

{ ouvrant du PHP en K (<?php, <?=, <?) dans un fichier PHP ou HTML ;
  rend 0 s'il n'y en a pas, sinon analyse le PHP et rend l'indice ou
  continuer. Ret : contexte de retour (0 HTML, 1 script, 2 style). }
Function LexPhpAt(Const S : String; K, Ret : LongInt) : LongInt;
Var E : LongInt;
Begin
  LexPhpAt := 0;
  If (LexLang <> LG_PHP) And (LexLang <> LG_HTML) Then Exit;
  If Not At(S, K, '<?') Then Exit;
  If AtCI(S, K, '<?php') Then E := K + 5
  Else If At(S, K, '<?=') Then E := K + 3
  Else If AtCI(S, K, '<?xml') Then Exit
  Else E := K + 2;
  SetC(K, E - 1, TK_PHPTAG);
  LexKind := ST_PHP;
  LexX := Ret;
  LexPhpAt := LexPhp(S, E);
End;

{ ---------------------------------------------------------------- }
{ HTML                                                               }
{ ---------------------------------------------------------------- }

{ interieur d'une balise HTML (LexKind = ST_TAG) a partir de K :
  attributs, valeurs, fermant > ; rend l'indice ou continuer }
Function LexTag(Const S : String; K : LongInt) : LongInt;
Var N, J, E, R : LongInt; Ch, Q : Char;
Begin
  N := Length(S);
  While K <= N Do
  Begin
    Ch := S[K];
    If Ch = ' ' Then
    Begin
      Inc(K);
      Continue;
    End;
    R := LexPhpAt(S, K, 0);
    If R > 0 Then
    Begin
      { <?= ?> dans une balise : la balise continue apres ?> }
      If LexKind = ST_HTML Then LexKind := ST_TAG;
      If LexKind <> ST_TAG Then
      Begin
        LexTag := R;
        Exit;
      End;
      K := R;
      Continue;
    End;
    R := LexTplAt(S, K);
    If R > 0 Then
    Begin
      If LexKind <> ST_TAG Then
      Begin
        LexTag := R;
        Exit;
      End;
      K := R;
      Continue;
    End;
    If (Ch = '>') Or ((Ch = '/') And (K < N) And (S[K + 1] = '>')) Then
    Begin
      If Ch = '/' Then E := K + 1 Else E := K;
      SetC(K, E, TK_TAG);
      If (LexX = 1) And (Ch = '>') Then LexKind := ST_SCRIPT
      Else If (LexX = 2) And (Ch = '>') Then LexKind := ST_STYLE
      Else LexKind := ST_HTML;
      LexX := 0;
      LexTag := E + 1;
      Exit;
    End;
    If (Ch = '"') Or (Ch = '''') Then
    Begin
      { valeur entre guillemets (gabarit ou PHP a l'interieur) }
      Q := Ch;
      SetC(K, K, TK_AVAL);
      J := K + 1;
      While (J <= N) And (S[J] <> Q) Do
      Begin
        R := LexPhpAt(S, J, 0);
        If R > 0 Then
        Begin
          If LexKind <> ST_HTML Then
          Begin
            LexTag := R;
            Exit;
          End;
          LexKind := ST_TAG;
          J := R;
          Continue;
        End;
        R := LexTplAt(S, J);
        If R > 0 Then
        Begin
          If LexKind <> ST_TAG Then
          Begin
            LexTag := R;
            Exit;
          End;
          J := R;
          Continue;
        End;
        If (S[J] = '&') Then
        Begin
          E := J + 1;
          While (E <= N) And (IsIdCh(S[E]) Or (S[E] = '#')) Do Inc(E);
          If (E <= N) And (S[E] = ';') And (E > J + 1) Then
          Begin
            SetC(J, E, TK_ENT);
            J := E + 1;
            Continue;
          End;
        End;
        SetC(J, J, TK_AVAL);
        Inc(J);
      End;
      If J <= N Then SetC(J, J, TK_AVAL);
      K := J + 1;
      Continue;
    End;
    If Ch = '=' Then
    Begin
      { valeur sans guillemets }
      J := K + 1;
      While (J <= N) And (S[J] = ' ') Do Inc(J);
      If (J <= N) And (S[J] <> '"') And (S[J] <> '''') And (S[J] <> '>') And (S[J] <> '{') And (S[J] <> '<') Then
      Begin
        E := J;
        While (E <= N) And (S[E] <> ' ') And (S[E] <> '>') Do Inc(E);
        SetC(J, E - 1, TK_AVAL);
        K := E;
      End
      Else K := J;
      Continue;
    End;
    If IsLetter(Ch) Or (Ch = '@') Or (Ch = ':') Then
    Begin
      J := K + 1;
      While (J <= N) And (IsIdCh(S[J]) Or (S[J] = '-') Or (S[J] = ':') Or (S[J] = '.')) Do Inc(J);
      SetC(K, J - 1, TK_ATTR);
      K := J;
      Continue;
    End;
    Inc(K);
  End;
  LexTag := N + 1;
End;

{ texte HTML (ou contenu de <script> / <style>) a partir de K ; rend
  l'indice ou continuer }
Function LexHtml(Const S : String; K : LongInt) : LongInt;
Var N, J, E, R, Ret : LongInt; Ch : Char; Wd : String;
Begin
  N := Length(S);
  If LexKind = ST_SCRIPT Then Ret := 1 Else If LexKind = ST_STYLE Then Ret := 2 Else Ret := 0;
  While K <= N Do
  Begin
    Ch := S[K];
    R := LexPhpAt(S, K, Ret);
    If R > 0 Then
    Begin
      LexHtml := R;
      Exit;
    End;
    If Ch = '{' Then
    Begin
      R := LexTplAt(S, K);
      If R > 0 Then
      Begin
        LexHtml := R;
        Exit;
      End;
    End;
    If Ch = '<' Then
    Begin
      { contenu de <script> ou <style> : seulement leur balise fermante }
      If ((Ret = 1) And AtCI(S, K, '</script')) Or ((Ret = 2) And AtCI(S, K, '</style')) Or (Ret = 0) Then
      Begin
        If (Ret = 0) And At(S, K, '<!--') Then
        Begin
          E := Pos('-->', Copy(S, K + 4, 255));
          If E = 0 Then
          Begin
            SetC(K, N, TK_CMT);
            LexKind := ST_HCMT;
            LexHtml := N + 1;
            Exit;
          End;
          E := K + 4 + E + 1;
          SetC(K, E, TK_CMT);
          K := E + 1;
          Continue;
        End;
        J := K + 1;
        If (J <= N) And ((S[J] = '/') Or (S[J] = '!')) Then Inc(J);
        If (J <= N) And IsLetter(S[J]) Then
        Begin
          E := J;
          While (E <= N) And (IsIdCh(S[E]) Or (S[E] = '-') Or (S[E] = ':')) Do Inc(E);
          Wd := LowStr(Copy(S, J, E - J));
          SetC(K, E - 1, TK_TAG);
          LexKind := ST_TAG;
          LexX := 0;
          If S[K + 1] <> '/' Then
            If Wd = 'script' Then LexX := 1 Else If Wd = 'style' Then LexX := 2;
          LexHtml := E;
          Exit;
        End;
      End;
      Inc(K);
      Continue;
    End;
    If Ret = 0 Then
    Begin
      { entites &amp; &#233; }
      If Ch = '&' Then
      Begin
        E := K + 1;
        While (E <= N) And (IsIdCh(S[E]) Or (S[E] = '#')) Do Inc(E);
        If (E <= N) And (S[E] = ';') And (E > K + 1) Then
        Begin
          SetC(K, E, TK_ENT);
          K := E + 1;
          Continue;
        End;
      End;
      Inc(K);
      Continue;
    End;
    { JavaScript et CSS : chaines, commentaires, nombres, mots reserves }
    If (Ch = '"') Or (Ch = '''') Or ((Ch = '`') And (Ret = 1)) Then
    Begin
      E := StrEnd(S, K + 1, Ch);
      If E = 0 Then E := N;
      SetC(K, E, TK_STR);
      K := E + 1;
      Continue;
    End;
    If (Ch = '/') And (K < N) And (S[K + 1] = '/') And (Ret = 1) Then
    Begin
      J := K;
      While (J <= N) And Not AtCI(S, J, '</script') And Not At(S, J, '<?') Do Inc(J);
      SetC(K, J - 1, TK_CMT);
      K := J;
      Continue;
    End;
    If (Ch = '/') And (K < N) And (S[K + 1] = '*') Then
    Begin
      E := Pos('*/', Copy(S, K + 2, 255));
      If E = 0 Then E := N Else E := K + 2 + E;
      SetC(K, E, TK_CMT);
      K := E + 1;
      Continue;
    End;
    If IsDigit(Ch) And ((K = 1) Or Not IsIdCh(S[K - 1])) Then
    Begin
      K := LexNumber(S, K);
      Continue;
    End;
    If IsLetter(Ch) Or (Ch = '$') Then
    Begin
      J := K + 1;
      While (J <= N) And (IsIdCh(S[J]) Or (S[J] = '$') Or ((Ret = 2) And (S[J] = '-'))) Do Inc(J);
      Wd := Copy(S, K, J - K);
      If (Ret = 1) And InList(Wd, JSKW) Then SetC(K, J - 1, TK_KW)
      Else If Ret = 2 Then
      Begin
        { CSS : nom de propriete (suivi de :) }
        E := J;
        While (E <= N) And (S[E] = ' ') Do Inc(E);
        If (E <= N) And (S[E] = ':') Then SetC(K, J - 1, TK_ATTR);
      End;
      K := J;
      Continue;
    End;
    Inc(K);
  End;
  LexHtml := N + 1;
End;

{ ---------------------------------------------------------------- }
{ Ligne complete                                                     }
{ ---------------------------------------------------------------- }

Function LexWeb(Const S : String; St : LongInt) : LongInt;
Var N, K, E, Guard : LongInt;
Begin
  N := Length(S);
  LexKind := St And 15;
  LexX := (St Shr 4) And 15;
  PendHere := 0;
  TplCtx := ST_HTML; TplMode := 0;
  If (LexKind = ST_TPL) Or (LexKind = ST_SMCMT) Or (LexKind = ST_TWCMT) Then
  Begin
    TplCtx := CtxKind(LexX And 3);
    TplMode := (LexX Shr 2) And 3;
    LexX := 0;
  End;
  K := 1;
  If LexKind = ST_HERE Then K := LexHere(S);
  Guard := 0;
  While (K <= N) And (Guard < 1000) Do
  Begin
    Inc(Guard);
    Case LexKind Of
      ST_HTML, ST_SCRIPT, ST_STYLE : K := LexHtml(S, K);
      ST_TAG : K := LexTag(S, K);
      ST_PHP : K := LexPhp(S, K);
      ST_HCMT :
        Begin
          E := Pos('-->', Copy(S, K, 255));
          If E = 0 Then
          Begin
            SetC(K, N, TK_CMT);
            K := N + 1;
          End
          Else
          Begin
            E := K + E + 1;
            SetC(K, E, TK_CMT);
            K := E + 1;
            LexKind := ST_HTML;
          End;
        End;
      ST_PBCMT :
        Begin
          E := Pos('*/', Copy(S, K, 255));
          If E = 0 Then
          Begin
            SetC(K, N, TK_CMT);
            K := N + 1;
          End
          Else
          Begin
            E := K + E;
            SetC(K, E, TK_CMT);
            K := E + 1;
            LexKind := ST_PHP;
          End;
        End;
      ST_PDQ : K := LexPhpStr(S, K, '"');
      ST_PSQ : K := LexPhpStr(S, K, '''');
      ST_SMCMT, ST_TWCMT :
        Begin
          If LexKind = ST_SMCMT Then E := Pos('*}', Copy(S, K, 255)) Else E := Pos('#}', Copy(S, K, 255));
          If E = 0 Then
          Begin
            SetC(K, N, TK_CMT);
            K := N + 1;
          End
          Else
          Begin
            E := K + E;
            SetC(K, E, TK_CMT);
            K := E + 1;
            LexKind := TplCtx; LexX := 0;
          End;
        End;
      ST_TPL : K := LexTplBody(S, K, TplMode, False);
      ST_LITERAL :
        Begin
          E := Pos('{/literal}', Copy(S, K, 255));
          If E = 0 Then K := N + 1
          Else
          Begin
            SetC(K + E - 1, K + E + 8, TK_TPL);
            SetC(K + E, K + E + 7, TK_KW);
            K := K + E + 9;
            LexKind := ST_HTML;
          End;
        End;
    Else
      K := N + 1;
    End;
  End;
  If PendHere > 0 Then LexWeb := ST_HERE Or (PendHere Shl 4)
  Else If LexKind = ST_TPL Then LexWeb := ST_TPL Or ((CtxCode(TplCtx) + TplMode * 4) Shl 4)
  Else If (LexKind = ST_SMCMT) Or (LexKind = ST_TWCMT) Then LexWeb := LexKind Or (CtxCode(TplCtx) Shl 4)
  Else LexWeb := (LexKind And 15) Or ((LexX And 15) Shl 4);
End;

Function LexLine(Const S : String; St : LongInt; Paint : Boolean) : LongInt;
Var K : LongInt;
Begin
  LexPaint := Paint;
  If Paint Then For K := 1 To Length(S) Do Col[K] := TK_TEXT;
  Case LexLang Of
    LG_PHP, LG_HTML, LG_SMARTY, LG_TWIG : LexLine := LexWeb(S, St);
  Else
    LexLine := ST_HTML;
  End;
End;

{ langage d'apres l'extension }
Function LangOf(N : String) : LongInt;
Var E : String;
Begin
  E := ExtOf(N);
  If (E = '.PHP') Or (E = '.PHTML') Or (E = '.INC') Or (E = '.PHP3') Or (E = '.PHP4') Or (E = '.PHP5') Or
     (E = '.PHP7') Or (E = '.PHP8') Or (E = '.PHPS') Then LangOf := LG_PHP
  Else If E = '.TPL' Then LangOf := LG_SMARTY
  { .TWI : forme 8.3 de .twig (CD-ROM en ISO 9660 niveau 1) }
  Else If (E = '.TWIG') Or (E = '.TWI') Then LangOf := LG_TWIG
  Else If (E = '.HTM') Or (E = '.HTML') Or (E = '.XHTML') Then LangOf := LG_HTML
  Else LangOf := LG_TEXT;
End;

Function LangName(L : LongInt) : String;
Begin
  Case L Of
    LG_PHP : LangName := 'PHP';
    LG_HTML : LangName := 'HTML';
    LG_SMARTY : LangName := 'Smarty';
    LG_TWIG : LangName := 'Twig';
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
    StateAt := ST_HTML;
    Exit;
  End;
  If I > Wins[W].NLines Then I := Wins[W].NLines;
  If Wins[W].StValid < 1 Then
  Begin
    WrB(Wins[W].Mem + Wins[W].StOfs, ST_HTML);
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
  If (Wins[W].Caption <> '') And (Wins[W].Lang = LG_TEXT) Then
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

{ texte de l'editeur : police grasse (Options) = texte repasse un point
  plus a droite, sans fond (GpiCharStringAt laisse le fond tel quel) }
Procedure EdText(Hps, X, Y, XMax : LongInt; S : String; Fg, Bg : LongInt);
Var Pt : Array[0..1] Of LongInt;
Begin
  TextAt(Hps, X, Y, XMax, S, Fg, Bg);
  If Not BoldFont Or (S = '') Or (X + 1 >= XMax) Then Exit;
  If X + 1 + Length(S) * CHW > XMax Then S := Copy(S, 1, (XMax - X - 1) Div CHW);
  If S = '' Then Exit;
  Dummy := GpiSetColor(Hps, Fg);
  Pt[0] := X + 1; Pt[1] := CH - Y - CHH + 4;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := GpiCharStringAt(Hps, LongInt(@Pt), Length(S), LongInt(@TxtBuf));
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

{ source (pas une fenetre d'aide) le plus haut ; -1 : aucun }
Function ScriptWin : LongInt;
Var K : LongInt;
Begin
  ScriptWin := -1;
  For K := NZ - 1 DownTo 0 Do
    If (Wins[ZOrd[K]].Kind = WK_EDIT) And (Wins[ZOrd[K]].Caption = '') Then
    Begin
      ScriptWin := ZOrd[K];
      Exit;
    End;
End;

Function IsList(W : LongInt) : Boolean;
Begin
  IsList := Wins[W].Kind = WK_TREE;
End;

{ la fenetre a-t-elle une rangee de boutons sous son titre ? }
Function HasStrip(W : LongInt) : Boolean;
Begin
  HasStrip := Wins[W].Kind <> WK_EDIT;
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
{ extension d'un source sans nom (choisie par le modele : .tpl...) }
Var UntExtA : Array[0..MAXWIN - 1] Of String[8];
    PrvTitle : Array[0..MAXWIN - 1] Of String[60];  { resultat de Ctrl+F5 : titre }
    PrvF : Text;

Function UntExt(W : LongInt) : String;
Begin
  If UntExtA[W] <> '' Then UntExt := UntExtA[W]
  Else
    Case Wins[W].Lang Of
      LG_TEXT : UntExt := '.txt';
      LG_HTML : UntExt := '.html';
      LG_SMARTY : UntExt := '.tpl';
      LG_TWIG : UntExt := '.twig';
    Else
      UntExt := '.php';
    End;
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
      If ProjDir <> '' Then T := 'Explorateur - ' + ProjDir Else T := 'Explorateur';
  Else
    If Wins[W].Caption <> '' Then T := Wins[W].Caption
    Else If (Wins[W].FileName = '') And (PrvTitle[W] <> '') Then T := PrvTitle[W]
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
  CodeCh := (C >= 1) And (C <= Length(S)) And (Col[C] = TK_TEXT);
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
{ Positions de fichier dans la sortie (messages du PHP)                }
{ ==================================================================== }
{ Reconnait les messages du PHP du Serveur Web : "*** compilation :
  message (ligne N)" et "*** erreur ligne N : message". Ils ne nomment
  pas le fichier : c'est le script lance (LocFile ; pour une ligne deja
  affichee, OutLocOf le retrouve dans la ligne de commande "WEBSRV /PSP
  fichier" qui precede). Reconnait aussi les messages a la facon de PHP
  ("... in FICHIER on line N") et la forme "FICHIER:N:" de certains
  outils. Rend l'indice du debut de la position (0 : aucune a partir de
  K), la fin (dernier chiffre), le chemin, la ligne et la colonne
  (toujours 0 : le PHP du Serveur Web ne la donne pas). Les erreurs dans
  une unite d'une page PSP ("unite X, ligne N") ne sont pas des
  positions du script. }
Var LocFile : String;

Function DigitsAt(Const S : String; J : LongInt; Var V : LongInt) : LongInt;
Begin
  V := 0;
  While (J <= Length(S)) And IsDigit(S[J]) Do
  Begin
    If V < 1000000 Then V := V * 10 + Ord(S[J]) - 48;
    Inc(J);
  End;
  DigitsAt := J;
End;

Function FindLoc(Const S : String; K : LongInt; Var E : LongInt; Var Fi : String; Var Ln, Cl : LongInt) : LongInt;
Var I, J, P, N, V : LongInt; F : String;
Begin
  FindLoc := 0;
  N := Length(S);
  { *** erreur ligne N : ... ; *** compilation : ... (ligne N) }
  If (K = 1) And (Copy(S, 1, 4) = '*** ') And (LocFile <> '') And (Pos('unit'#130, S) = 0) Then
  Begin
    If Copy(S, 1, 17) = '*** erreur ligne ' Then I := 12
    Else
    Begin
      I := 0;
      P := 1;
      Repeat
        J := PosFrom('(ligne ', S, P);
        If J > 0 Then
        Begin
          I := J + 1;
          P := J + 1;
        End;
      Until J = 0;
    End;
    If I > 0 Then
    Begin
      J := DigitsAt(S, I + 6, V);
      If J > I + 6 Then
      Begin
        Fi := LocFile;
        Ln := V;
        Cl := 0;
        E := J - 1;
        FindLoc := I;
        Exit;
      End;
    End;
  End;
  { ... in FICHIER on line N }
  I := K;
  While I <= N - 10 Do
  Begin
    P := PosFrom(' in ', S, I);
    If P = 0 Then Break;
    J := P + 4;
    I := PosFrom(' on line ', S, J);
    If I = 0 Then Break;
    F := Copy(S, J, I - J);
    E := DigitsAt(S, I + 9, V);
    If (E > I + 9) And (F <> '') And (Pos(' in ', F) = 0) And (Length(F) < 200) Then
    Begin
      Fi := F;
      Ln := V;
      Cl := 0;
      E := E - 1;
      FindLoc := J;
      Exit;
    End;
    I := J;
  End;
  { FICHIER:N: (grep, outils) }
  I := K;
  While I <= N - 3 Do
  Begin
    If IsLetter(S[I]) And (S[I + 1] = ':') And ((S[I + 2] = '\') Or (S[I + 2] = '/')) And
       ((I = 1) Or Not IsIdCh(S[I - 1])) Then
    Begin
      J := I + 3;
      While (J <= N) And (S[J] <> ' ') And Not ((S[J] = ':') And (J < N) And IsDigit(S[J + 1])) Do Inc(J);
      If (J < N) And (S[J] = ':') And IsDigit(S[J + 1]) Then
      Begin
        F := Copy(S, I, J - I);
        Inc(J);
        V := 0;
        While (J <= N) And IsDigit(S[J]) Do
        Begin
          If V < 1000000 Then V := V * 10 + Ord(S[J]) - 48;
          Inc(J);
        End;
        For P := 1 To Length(F) Do If F[P] = '/' Then F[P] := '\';
        Fi := F;
        Ln := V;
        Cl := 0;
        E := J - 1;
        FindLoc := I;
        Exit;
      End;
    End;
    Inc(I);
  End;
End;

{ ==================================================================== }
{ Icones de 16 x 16 (barre d'outils, explorateur de projet) dessinees   }
{ une fois dans une image de 8 bits par point, recopiees par            }
{ GpiDrawBits                                                           }
{ ==================================================================== }

Const
  NICON = 21;
  IC_TFOLDER = 15; IC_TFOLDOPEN = 16; IC_TPHP = 17; IC_TTPL = 18; IC_TTWIG = 19; IC_TFILE = 20;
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
    { 10 Executer vers une fenetre (apercu HTML) : page et triangle vert }
    '................', 'kkkkkkkk........', 'kwwwwwwkk.......', 'kwggggwkwk......',
    'kwwwwwwkkkk.....', 'kwgggggggwk.....', 'kwwwwwwwwwk.....', 'kwggggk.........',
    'kwwwwwkk........', 'kwgggwkGk.......', 'kwwwwwkGGk......', 'kwggggkGGGk.....',
    'kwwwwwkGGGGk....', 'kkkkkkkGGGk.....', '.......kGGk.....', '.......kGk......',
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
    { 13 Serveur Web : globe }
    '................', '.....kkkkkk.....', '...kkBBnnBBkk...', '..kBBnnnnBBBBk..',
    '..kBnnnnnBBBBk..', '.kBBnnnnBBBBBBk.', '.kBBBnnnBBBnnBk.', '.kBBBBnBBBnnnBk.',
    '.kBBBBnnBBnnnBk.', '.kBBBBnnnBBnnBk.', '..kBBBnnnBBBBk..', '..kBBBBnnBBBBk..',
    '...kkBBnBBBkk...', '.....kkkkkk.....', '................', '................',
    { 14 Requete ($_GET) : bulle et point d'interrogation }
    '................', '.kkkkkkkkkkkkk..', '.kwwwwwwwwwwwk..', '.kwwwwbbbwwwwk..',
    '.kwwwbwwwbwwwk..', '.kwwwwwwwbwwwk..', '.kwwwwwwbwwwwk..', '.kwwwwwbwwwwwk..',
    '.kwwwwwbwwwwwk..', '.kwwwwwwwwwwwk..', '.kwwwwwbwwwwwk..', '.kwwwwwwwwwwwk..',
    '.kkkkkkkkkkkkk..', '....kk..........', '...k............', '................',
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
    { 17 Script PHP (.php) }
    '................', '.kkkkkkkkkk.....', '.kwwwwwwwwkk....', '.kwwwwwwwwkwk...',
    '.kwwwwwwwwkkkk..', '.kwwwwwwwwwwwk..', '.kbbbbbbbbbbbk..', '.kwwbbwbwbwwbk..',
    '.kwbwbwbwbwbwk..', '.kwwbbwwwbwwbk..', '.kwbbbwbwbwbbk..', '.kwbbbwbwbwbbk..',
    '.kbbbbbbbbbbbk..', '.kwwwwwwwwwwwk..', '.kkkkkkkkkkkkk..', '................',
    { 18 Gabarit Smarty (.tpl) }
    '................', '.kkkkkkkkkk.....', '.kwwwwwwwwkk....', '.kwwwwwwwwkwk...',
    '.kwwwwwwwwkkkk..', '.kwwwwwwwwwwwk..', '.knnnnnnnnnnnk..', '.kwwwnwwnnwnnk..',
    '.knwnnwnwnwnnk..', '.knwnnwwnnwnnk..', '.knwnnwnnnwnnk..', '.knwnnwnnnwwwk..',
    '.knnnnnnnnnnnk..', '.kwwwwwwwwwwwk..', '.kkkkkkkkkkkkk..', '................',
    { 19 Gabarit Twig (.twig) }
    '................', '.kkkkkkkkkk.....', '.kwwwwwwwwkk....', '.kwwwwwwwwkwk...',
    '.kwwwwwwwwkkkk..', '.kwwwwwwwwwwwk..', '.kccccccccccck..', '.kcwcwcccwcwck..',
    '.kcwcwcccwcwck..', '.kwcwcccccwcwk..', '.kcwcwcccwcwck..', '.kcwcwcccwcwck..',
    '.kccccccccccck..', '.kwwwwwwwwwwwk..', '.kkkkkkkkkkkkk..', '................',
    { 20 Autre fichier }
    '................', '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....',
    '..kwwwwwwkkkk...', '..kwwwwwwwwwk...', '..kwggggggwwk...', '..kwwwwwwwwwk...',
    '..kwggggggwwk...', '..kwwwwwwwwwk...', '..kwggggggwwk...', '..kwwwwwwwwwk...',
    '..kwgggwwwwwk...', '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................');
  { barre d'outils : commande (0 : separateur) et icone }
  NTB = 20;
  TbCmd : Array[0..NTB - 1] Of LongInt = (CM_NEW, CM_OPEN, CM_SAVE, 0, CM_CUT, CM_COPY, CM_PASTE, 0,
    CM_UNDO, CM_REDO, CM_FIND, 0, CM_RUNFILE, CM_PREVIEW, CM_STOP, 0, CM_RUNARGS, CM_WSTATUS, 0, CM_VOUT);
  TbIco : Array[0..NTB - 1] Of LongInt = (0, 1, 2, -1, 3, 4, 5, -1, 6, 7, 8, -1, 9, 10, 11, -1, 14, 13, -1, 12);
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
  Case LangOf(TrName[I]) Of
    LG_PHP : TreeIcon := IC_TPHP;
    LG_SMARTY : TreeIcon := IC_TTPL;
    LG_TWIG : TreeIcon := IC_TTWIG;
  Else
    TreeIcon := IC_TFILE;
  End;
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
      EdText(Hps, X, Y, X2, Run, Fg0, Bg0);
      X := X + Length(Run) * CHW;
      Run := '';
    End;
    Run := Run + Chr(C0);
    Fg0 := Fg; Bg0 := Bg;
  End;
  If Run <> '' Then EdText(Hps, X, Y, X2, Run, Fg0, Bg0);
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

{ une rangee d'une liste (explorateur du dossier) }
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
  If Wins[W].Kind = WK_TREE Then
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
End;

{ boutons de la rangee sous le titre d'une fenetre de liste ou de Sortie }
Function StripCount(W : LongInt) : LongInt;
Begin
  Case Wins[W].Kind Of
    WK_OUT : StripCount := 4;
    WK_TREE : StripCount := 3;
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
        1 : Begin Lbl := Acc('Ex^ecuter'); Cmd := CM_TREERUN; End;
        2 : Begin Lbl := 'Actualiser'; Cmd := CM_TREEREF; End;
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
    CM_TREEOPEN, CM_TREERUN : StripEnabled := TrN > 0;
    CM_PREFRESH, CM_TREEREF : StripEnabled := ProjDir <> '';
  Else
    StripEnabled := True;
  End;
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
    If RunBusy Then L := Acc('(script en cours : Maj+F5 pour l''arr^xter)')
    Else L := Acc('(commande : dir, websrv /status, cls... puis Entr^ee)');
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
      WK_OUT : S := Acc('La sortie des scripts (STDOUT et STDERR) s''affiche ici.');
      WK_TREE : S := Acc('Aucun dossier : Fichier, Ouvrir un dossier...');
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

Function TbHint(K : LongInt) : String;
Begin
  Case TbCmd[K] Of
    CM_NEW : TbHint := 'Nouveau script PHP (Ctrl+N)';
    CM_OPEN : TbHint := 'Ouvrir un fichier (Ctrl+O)';
    CM_SAVE : TbHint := 'Enregistrer (Ctrl+S)';
    CM_CUT : TbHint := Acc('Couper la s^election (Ctrl+X)');
    CM_COPY : TbHint := Acc('Copier la s^election (Ctrl+C)');
    CM_PASTE : TbHint := 'Coller (Ctrl+V)';
    CM_UNDO : TbHint := 'Annuler (Ctrl+Z)';
    CM_REDO : TbHint := Acc('R^etablir (Ctrl+Y)');
    CM_FIND : TbHint := 'Rechercher (Ctrl+F)';
    CM_RUNFILE : TbHint := Acc('Ex^ecuter : WEBSRV /PSP fichier.php (F5, Ctrl+F9)');
    CM_PREVIEW : TbHint := Acc('Ex^ecuter, r^esultat HTML dans une fen^xtre (Ctrl+F5)');
    CM_STOP : TbHint := Acc('Arr^xter le script (Maj+F5)');
    CM_RUNARGS : TbHint := Acc('Requ^xte : param^gtres $_GET du script (Ctrl+R)');
    CM_WSTATUS : TbHint := Acc('^Etat du Serveur Web (WEBSRV /STATUS)');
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
  Else S := Acc('F5 Ex^ecuter  Ctrl+F5 R^esultat  F1 Aide');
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
      TextCenter(Hps, 0, WorkTop, CW, WorkH - 20, Acc('Fichier, Exemples... ou Ouvrir un dossier...'),
                 CLR_PALEGRAY, CLR_DARKGRAY);
      TextCenter(Hps, 0, WorkTop + 20, CW, WorkH, 'Fichier, Nouveau (Ctrl+N) ou Ouvrir (Ctrl+O) : un script PHP',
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

{ titre de la fenetre principale : "PHP Developer - BONJOUR.PHP" }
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
    Else If PrvTitle[W] <> '' Then T := T + ' - ' + PrvTitle[W]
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
  Wins[W].Lang := LG_PHP;
  PrvTitle[W] := '';
  UntExtA[W] := '';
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

{ document vide sans nom (PHP) }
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
  Wins[W].Lang := LG_PHP;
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
  (LF par defaut ; CR LF si le fichier en avait). }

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
    { espaces de fin de ligne gardes (here-docs, POD) }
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
  If Not HasExt(N) And Not FileExists(N) Then N := N + '.php';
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

{ ranger les fenetres d'outils : explorateur a gauche, Sortie en bas sur
  toute la largeur }
Procedure DockTools;
Var LW, OH : LongInt;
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
End;

{ Mosaique : explorateur et Sortie ranges, sources en grille dans la
  place restante }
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
  If (Before <> '') And (Pos(Before[Length(Before)], '{[(') > 0) And (Wins[W].Lang <> LG_TEXT) Then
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

(* commenter ou decommenter les lignes selectionnees : "// " dans le
  code PHP (etat de la premiere ligne), <!-- --> dans le HTML, {* ... *}
  en Smarty, {# #} en Twig, "# " dans un texte ; les marques sont
  placees au retrait le plus petit des lignes non vides *)
Procedure CommentBlock(W : LongInt; On : Boolean);
Var L1, L2, K, M, P, St : LongInt; S, T, A, B : String;
Begin
  SelLines(W, L1, L2);
  St := StateAt(W, L1) And 15;
  Case Wins[W].Lang Of
    LG_SMARTY : Begin A := '{* '; B := ' *}'; End;
    LG_TWIG : Begin A := '{# '; B := ' #}'; End;
    LG_PHP, LG_HTML :
      If (St = ST_PHP) Or (St = ST_PBCMT) Or (St = ST_PDQ) Or (St = ST_PSQ) Or (St = ST_HERE) Then
      Begin
        A := '// '; B := '';
      End
      Else
      Begin
        A := '<!-- '; B := ' -->';
      End;
  Else
    Begin A := '# '; B := ''; End;
  End;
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
          If Copy(T, Length(T) - Length(Trim(B)) + 1, Length(Trim(B))) = Trim(B) Then
            T := TrimR(Copy(T, 1, Length(T) - Length(Trim(B))));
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
  RunLocLine, RunLocCol : LongInt;
  RunExit : LongInt;                   { code de sortie du script (marque de CMD.EXE) }
  RunGotExit : Boolean;                { code de sortie recu }
  RunHide : Boolean;                   { ligne de la marque : a reprendre }
  RunFirstMsg : String[120];           { premier message "at FICHIER line N" }
  RunDir : String;                     { repertoire du programme en cours }
  RunFile : String;                    { script lance (chemin complet) }
  RunOut : String;                     { Ctrl+F5 : fichier du resultat (WEBSRV /PSPOUT) }
  GitRun : Boolean;                    { le programme en cours est GIT.EXE (Telecharger un projet) }
  GitMsg : String[160];                { premier message "fatal:" ou "error:" de GIT.EXE }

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

{ ligne terminee : marque du code de sortie (ecrite par CMD.EXE apres
  WEBSRV.EXE, retiree de la sortie), messages d'erreur du PHP du Serveur
  Web ("*** compilation : ...", "*** erreur ligne N : ...") et de PHP
  ("Fatal error: ... in X on line N") }
Procedure OutLineDone(I : LongInt);
Var S, Fi, T : String; E, Ln, Cl, P, V : LongInt; Err : Boolean;
Begin
  If Not RunBusy Or (I < RunRow0) Then Exit;
  S := OutText(I);
  If S = '' Then Exit;
  P := Pos(EXITMARK, S);
  If P > 0 Then
  Begin
    T := Copy(S, P + Length(EXITMARK), 20);
    V := 0; E := 1;
    While (E <= Length(T)) And IsDigit(T[E]) Do
    Begin
      If V < 100000 Then V := V * 10 + Ord(T[E]) - 48;
      Inc(E);
    End;
    If E > 1 Then
    Begin
      RunExit := V;
      RunGotExit := True;
    End;
    { la marque est retiree ; seule sur sa ligne, la ligne aussi }
    WrB(OutAddr(I), P - 1);
    If P = 1 Then RunHide := True;
    S := Copy(S, 1, P - 1);
    If S = '' Then Exit;
  End;
  T := Trim(S);
  If Not RunSawErr Then
  Begin
    Err := (Copy(T, 1, 4) = '*** ') Or (Copy(T, 1, 12) = 'Fatal error:') Or (Copy(T, 1, 12) = 'Parse error:') Or
           (Copy(T, 1, 18) = 'PHP Fatal error:  ') Or (Copy(T, 1, 18) = 'PHP Parse error:  ');
    If Err Then
    Begin
      RunSawErr := True;
      RunErrText := Copy(T, 1, 120);
    End;
  End;
  { GIT.EXE : le premier message d'erreur est garde pour la boite d'echec }
  If GitRun And (GitMsg = '') And ((Copy(T, 1, 6) = 'fatal:') Or (Copy(T, 1, 6) = 'error:')) Then
    GitMsg := Copy(T, 1, 160);
  { message retenu : le premier (le PHP du Serveur Web s'arrete a la
    premiere erreur) }
  LocFile := RunFile;
  If (RunFirstMsg = '') And (FindLoc(S, 1, E, Fi, Ln, Cl) > 0) Then RunFirstMsg := Copy(T, 1, 120);
  If RunLocFile = '' Then
    If FindLoc(S, 1, E, Fi, Ln, Cl) > 0 Then
    Begin
      If (Pos(':', Fi) = 0) And (Copy(Fi, 1, 1) <> '\') And (RunDir <> '') Then Fi := RunDir + Fi;
      If (Ln > 0) And FileExists(Fi) Then
      Begin
        RunLocFile := FullPath(Fi); RunLocLine := Ln; RunLocCol := Cl;
      End;
    End;
End;

Procedure OutNextRow;
Begin
  RunHide := False;
  OutLineDone(OutRow);
  OutCol := 0;
  { ligne de la marque du code de sortie : la ligne est reprise }
  If RunHide Then
  Begin
    RunHide := False;
    Exit;
  End;
  If OutRow >= OutN - 1 Then OutNewLine;
  If OutRow < OutN - 1 Then Inc(OutRow);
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
  RunCmd : String;                     { commande affichee }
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

{ un argument entre guillemets s'il contient un espace ou un signe de
  CMD.EXE (& | < > : requete nom=valeur&...) }
Function QuoteArg(S : String) : String;
Begin
  If (S <> '') And (S[1] <> '"') And ((Pos(' ', S) > 0) Or (Pos('&', S) > 0) Or (Pos('|', S) > 0) Or
     (Pos('<', S) > 0) Or (Pos('>', S) > 0)) Then QuoteArg := '"' + S + '"' Else QuoteArg := S;
End;

{ chemin de WEBSRV.EXE (N sans extension) : choisi dans les Options,
  sinon dans le PATH, sinon a cote de l'EDI, sinon C:\ ; '' :
  introuvable }
Function FindTool(N : String) : String;
Var F, P : String;
Begin
  N := UpStr(N);
  If N = 'WEBSRV' Then F := WebFixed Else F := '';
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

{ lancer Prog (chemin complet) avec Args dans le repertoire Dir ; la
  sortie va dans la fenetre Sortie ; Disp : commande affichee. Viacmd :
  par CMD.EXE /C, qui ecrit apres le programme la marque EXITMARK suivie
  du code de sortie (%ERRORLEVEL%) ; Redir : redirection de l'entree
  standard ("< fichier", ou '') }
Function RunStart(Prog, Args, Dir, Disp : String; Kind : LongInt; ViaCmd : Boolean; Redir : String) : Boolean;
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
  { CMD.EXE /C refait la commande avec ParamStr, qui retire les guillemets :
    une requete "a=1&b=2" (ou un chemin avec des espaces) y serait coupee
    au &. Une ligne qui contient des guillemets lance donc le programme
    directement (sans le code de sortie ; les erreurs *** sont reconnues
    dans la Sortie). }
  If ViaCmd And (Pos('"', Line) > 0) Then ViaCmd := False;
  If ViaCmd Then
  Begin
    If Redir <> '' Then Line := Line + ' ' + Redir;
    Line := QuoteArg(CmdPath) + ' /C ' + Line + ' & ECHO ' + EXITMARK + '%ERRORLEVEL%]]';
  End;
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
  If Redir <> '' Then OutLine(T + '> ' + Disp + ' ' + Redir, OA_BLUE)
  Else OutLine(T + '> ' + Disp, OA_BLUE);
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
  RunCmd := Disp;
  If (Length(Dir) > 0) And (Dir[Length(Dir)] <> '\') Then RunDir := Dir + '\' Else RunDir := Dir;
  RunLabel := Copy(Disp, 1, 40);
  RunT0 := KTicks;
  RunRow0 := OutN - 1;
  OutRow := OutN - 1; OutCol := 0;
  RunSawErr := False; RunErrText := ''; RunFirstMsg := '';
  RunLocFile := ''; RunLocLine := 0; RunLocCol := 0;
  RunExit := 0; RunGotExit := False; RunHide := False;
  GitRun := Kind = RK_GIT; GitMsg := '';
  OutFollow := True;
  ThrSerial := RunSerial;
  ThrDone := 0;
  ThrPty := H;
  StatusMsg := Disp;
  RunStateSet('En cours');
  RunStart := True;
End;

{ lancer WEBSRV.EXE (Tool) avec Args dans Dir ; un script (RK_RUN,
  RK_PREVIEW) passe par CMD.EXE pour son code de sortie }
Function RunTool(Tool, Args, Dir : String; Kind : LongInt) : Boolean;
Var P : String;
Begin
  RunTool := False;
  P := FindTool(Tool);
  If P = '' Then
  Begin
    ShowOutBehind;
    OutLine(UpStr(Tool) + Acc('.EXE (Serveur Web) introuvable : ni dans le PATH, ni dans ') + ExeDir + ', ni dans C:\.', OA_RED);
    OutLine(Acc('Indiquez son chemin dans Outils, Options.'), OA_GRAY);
    RedrawWin(OutWin);
    ShowMsg(UpStr(Tool) + Acc('.EXE (le Serveur Web, qui contient le PHP) est introuvable. Indiquez son chemin dans ') +
            'Outils, Options.', PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  If Args = '' Then RunTool := RunStart(P, '', Dir, LowStr(Tool), Kind, Kind <> RK_INFO, '')
  Else RunTool := RunStart(P, Args, Dir, LowStr(Tool) + ' ' + Args, Kind, Kind <> RK_INFO, '');
End;

Procedure PreviewDone; Forward;
Procedure GitDone(Err : Boolean); Forward;

{ fin du programme : etat, duree, code de sortie, erreurs reconnues }
Procedure RunFinish;
Var H, K : LongInt; S, C : String; Err : Boolean;
Begin
  H := PtyH;
  PtyH := -1;
  ThrPty := -1;
  If H >= 0 Then Dummy := KSes(28, H, 0);
  RunBusy := False;
  OutAttr := 0;
  If (OutN > 0) And (OutCol > 0) Then OutNextRow;
  { derniere ligne vide laissee par la marque du code de sortie }
  If (OutN > 1) And (OutRow = OutN - 1) And (OutText(OutN - 1) = '') Then
  Begin
    Dec(OutN);
    OutRow := OutN - 1;
  End;
  RunEndT := KTicks;
  RunDone := True;
  S := SecStr(RunEndT - RunT0);
  K := RunKind;
  Err := RunSawErr Or (RunGotExit And (RunExit <> 0));
  If RunGotExit Then C := Acc(', code de sortie ') + IStr(RunExit) Else C := '';
  If Err Then
  Begin
    OutLine(Acc('[Termin^e en ') + S + C + Acc(' : erreur]'), OA_RED);
    RunStateSet(Acc('Erreur'));
    If RunErrText <> '' Then StatusMsg := RunErrText
    Else If RunFirstMsg <> '' Then StatusMsg := RunFirstMsg
    Else StatusMsg := Acc('Termin^e avec le code de sortie ') + IStr(RunExit) + '.';
  End
  Else
  Begin
    OutLine(Acc('[Termin^e en ') + S + C + ']', OA_GRAY);
    RunStateSet(Acc('Termin^e'));
    StatusMsg := Acc('Termin^e en ') + S + C + '.';
  End;
  { Ctrl+F5 : le resultat (fichier ecrit par WEBSRV /PSPOUT) ; une erreur
    y est ecrite en tete (*** ...) }
  If K = RK_PREVIEW Then PreviewDone;
  { position de l'erreur : marquee dans le source et atteinte }
  If Err And (RunLocFile <> '') And ((K = RK_RUN) Or (K = RK_PREVIEW)) Then
    MarkError(RunLocFile, RunLocLine, RunLocCol, True);
  RedrawWin(OutWin);
  { Telecharger un projet : le dossier est ouvert, ou l'echec explique }
  If K = RK_GIT Then GitDone(Err);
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

{ repertoire de travail d'un script : celui des Options, sinon celui du
  fichier actif, sinon le dossier ouvert, sinon le repertoire courant }
Function RunDirOf : String;
Var W : LongInt;
Begin
  W := SrcWin;
  If (RunDirOpt <> '') And IsDir(RunDirOpt) Then RunDirOf := RunDirOpt
  Else If (W >= 0) And (Wins[W].FileName <> '') Then RunDirOf := DirOf(Wins[W].FileName)
  Else If ProjDir <> '' Then RunDirOf := ProjDir
  Else RunDirOf := WorkDir;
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

{ Entree dans la zone de la Sortie : sans script en cours, c'est une
  commande (websrv, cls, ou un programme du systeme / commande de
  CMD.EXE) ; pendant un script, la ligne va a son clavier }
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
  If W1 = 'websrv' Then
  Begin
    If RunTool('websrv', R, RunDirOf, RK_INFO) Then ;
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
      If RunStart(FullPath(P2), R, RunDirOf, S, RK_RUN, True, '') Then ;
    End
    Else If RunStart(CmdPath, '/C ' + S, RunDirOf, S, RK_RUN, False, '') Then ;
  End;
End;

{ ==================================================================== }
{ Dossier ouvert : explorateur                                         }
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
      If Not (((SR.Attr And Directory) <> 0) And (UpStr(SR.Name) = '.GIT')) Then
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

{ relire le dossier ouvert (explorateur) }
Procedure ProjReload(Quiet : Boolean);
Begin
  TreeBuild;
  Redraw;
End;

Procedure AddPRecent(D : String); Forward;

{ ouvrir le dossier D (explorateur ; repertoire des nouveaux fichiers) }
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
  StatusMsg := Acc('Dossier ouvert : ') + D + ' (' + IStr(MaxI(0, TrN - 1)) + Acc(' ^el^ements)');
  Redraw;
End;

Procedure ProjClose;
Begin
  ProjDir := '';
  TrN := 0;
  If WinOpen(TreeWin) Then CloseWinNow(TreeWin);
  Redraw;
End;

{ marquer l'erreur (message "*** erreur ligne N" du PHP) dans le source ;
  Go : ouvrir le fichier et y aller }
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
{ Reglages : OS2.INI, application PHPDEV                                }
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
  Dummy := PrfQueryProfileString(-1, Z('PHPDEV'), Z2(K), 0, LongInt(@B), 256);
  If B[0] = 0 Then IniGet := Def Else IniGet := GetZ(LongInt(@B));
End;

Procedure IniPut(K, V : String);
Begin
  If TestMode Then Exit;
  Dummy := PrfWriteProfileString(-1, Z('PHPDEV'), Z2(K), Z3(V));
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
  IniPut('WebsrvPath', WebFixed);
  IniPut('RunArgs', RunArgs);
  IniPut('WorkDir', RunDirOpt);
  IniPut('EvalLast', EvalLast);
  IniPut('TabSize', IStr(TabSz));
  IniPut('UseTabs', BoolStr(UseTabs));
  IniPut('Theme', IStr(Theme));
  IniPut('BoldFont', BoolStr(BoldFont));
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
  WebFixed := IniGet('WebsrvPath', '');
  RunArgs := IniGet('RunArgs', '');
  RunDirOpt := IniGet('WorkDir', '');
  EvalLast := IniGet('EvalLast', 'echo "Bonjour depuis PHP ", phpversion(), "\n";');
  Val(IniGet('TabSize', '4'), V, E);
  If (E = 0) And (V >= 1) And (V <= 8) Then TabSz := V Else TabSz := 4;
  UseTabs := IniGet('UseTabs', '0') = '1';
  Val(IniGet('Theme', '0'), V, E);
  If (E = 0) And (V >= 0) And (V < NTHEME) Then Theme := V Else Theme := 0;
  BoldFont := IniGet('BoldFont', '0') = '1';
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
{ Executer : WEBSRV /PSP fichier.php, WEBSRV /PSPOUT, ligne de PHP      }
{ ==================================================================== }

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
    OpenInput(DM_SAVEAS, 'Enregistrer sous', Acc('Nom du script PHP (enregistr^e avant l''ex^ecution) :'),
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

{ repertoire de travail du script F (celui des Options, sinon celui du
  fichier) ; le script est passe a WEBSRV par son chemin complet (la
  racine du site de la page est son repertoire) }
Procedure RunPlace(F : String; Var D, R : String);
Begin
  D := RunDirOf;
  If (D <> '') And (D[Length(D)] <> '\') Then D := D + '\';
  R := QuoteArg(FullPath(F));
End;

{ repertoire des fichiers temporaires (TEMP, TMP, sinon le repertoire
  de travail, sinon C:\) }
Function TempDir : String;
Var T : String;
Begin
  T := GetEnv('TEMP');
  If T = '' Then T := GetEnv('TMP');
  If (T <> '') And (T[Length(T)] <> '\') Then T := T + '\';
  If (T <> '') And DirWritable(T) Then TempDir := T
  Else If DirWritable(WorkDir) Then TempDir := WorkDir
  Else TempDir := 'C:\';
End;

{ F5, Ctrl+F9 : WEBSRV /PSP fichier [requete] (sortie dans la fenetre
  Sortie) ; Ctrl+F5 : WEBSRV /PSPOUT resultat fichier [requete] (le
  resultat dans une nouvelle fenetre, colore comme du HTML) }
Procedure RunFileCmd(Cmd : LongInt);
Var W : LongInt; D, R, A : String;
Begin
  W := ScriptWin;
  If (W < 0) Or (Wins[W].Caption <> '') Then
  Begin
    ShowMsg(Acc('Aucun script PHP ouvert (Fichier, Ouvrir ou Nouveau).'), Acc('Ex^ecuter'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If (Wins[W].Lang = LG_SMARTY) Or (Wins[W].Lang = LG_TWIG) Then
  Begin
    ShowOutBehind;
    OutLine(NameOf(Wins[W].FileName) + Acc(' : gabarit ') + LangName(Wins[W].Lang) + Acc(', color^e et ^edit^e, non ex^ecut^e.'), OA_RED);
    OutLine(Acc('Le PHP du Serveur Web n''a pas de moteur de gabarits : F5 sur le .php.'), OA_GRAY);
    RedrawWin(OutWin);
    StatusMsg := Acc('Les gabarits ') + LangName(Wins[W].Lang) + Acc(' ne sont pas ex^ecut^es par le Serveur Web.');
    Redraw;
    Exit;
  End;
  If Not SaveForRun(W, Cmd) Then Exit;
  { le Serveur Web choisit le PHP d'apres l'extension .php (sinon PSP) }
  If ExtOf(Wins[W].FileName) <> '.PHP' Then
  Begin
    ShowMsg(NameOf(Wins[W].FileName) + Acc(' n''est pas un script .php : le Serveur Web n''ex^ecute en PHP que ') +
            Acc('les fichiers .php (Fichier, Enregistrer sous).'), Acc('Ex^ecuter'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  ClearErrMarks;
  RunPlace(Wins[W].FileName, D, R);
  RunFile := FullPath(Wins[W].FileName);
  If Cmd = CM_PREVIEW Then
  Begin
    RunOut := TempDir + 'PHPDEV.HTM';
    Assign(PrvF, RunOut);
    {$I-} Erase(PrvF); {$I+}
    If IOResult <> 0 Then ;
    A := '/PSPOUT ' + QuoteArg(RunOut) + ' ' + R;
  End
  Else A := '/PSP ' + R;
  If RunArgs <> '' Then A := A + ' ' + QuoteArg(RunArgs);
  If Cmd = CM_PREVIEW Then
  Begin
    If RunTool('websrv', A, D, RK_PREVIEW) Then ;
  End
  Else If RunTool('websrv', A, D, RK_RUN) Then ;
  Redraw;
End;

{ fin de Ctrl+F5 : le resultat dans une nouvelle fenetre (sans nom,
  enregistrable en .html) }
Procedure PreviewDone;
Var W, C : LongInt;
Begin
  If (RunOut = '') Or Not FileExists(RunOut) Then
  Begin
    OutLine(Acc('[Aucun r^esultat : ') + RunOut + ']', OA_RED);
    Exit;
  End;
  C := MaxI(512, FileSizeOf(RunOut) Div 20 + 256);
  W := NewFilledDoc(C);
  If W < 0 Then Exit;
  If Not LoadFile(W, RunOut) Then
  Begin
    DocFree(W);
    Wins[W].Used := False;
    OutLine(Acc('[Lecture impossible : ') + RunOut + ']', OA_RED);
    Exit;
  End;
  Inc(UntitledSeq);
  Wins[W].Untitled := UntitledSeq;
  UntExtA[W] := '.html';
  PrvTitle[W] := Acc('R^esultat - ') + NameOf(RunFile);
  Wins[W].Lang := LG_HTML;
  Wins[W].ReadOnly := False;
  Wins[W].Modified := False;
  Wins[W].StValid := 0;
  Activate(W);
  UpdateWinMenu;
  OutLine(Acc('[R^esultat dans la fen^xtre "') + PrvTitle[W] + '" : ' + NStr(Wins[W].NLines) + ' lignes]', OA_GRAY);
  StatusMsg := PrvTitle[W] + ' : ' + NStr(Wins[W].NLines) + ' lignes (Fichier, Enregistrer sous : .html)';
End;

{ Ctrl+E : une ligne de PHP, ecrite dans PHPDEVE.PHP (repertoire des
  fichiers temporaires) entre <?php et ?>, puis executee }
Procedure RunEval(S : String);
Var F : Text; P : String;
Begin
  S := Trim(S);
  If S = '' Then Exit;
  P := TempDir + 'PHPDEVE.PHP';
  Assign(F, P);
  Rewrite(F);
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Impossible d''^ecrire ') + P + '.', PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  WriteLn(F, '<?php');
  WriteLn(F, S);
  Close(F);
  If IOResult <> 0 Then ;
  RunFile := P;
  If RunTool('websrv', '/PSP ' + QuoteArg(P), RunDirOf, RK_RUN) Then ;
End;

{ ==================================================================== }
{ Aide : textes (accents notes ^e, ^g... voir Acc)                     }
{ ==================================================================== }
{ Les fenetres d'aide sont des fenetres d'edition en lecture seule :
  recherche, copie et coloration (PHP pour le rappel du langage) y
  marchent comme dans un source. F1 sur un mot ouvre l'aide des
  fonctions a la rubrique "## mot". }

Const
  HLP_IDE = 0; HLP_LANG = 1; HLP_FUNCS = 2; HLP_KEYS = 3; HLP_TPL = 4;
  HELP_LINES = 100;
  HelpText : Array[1..HELP_LINES] Of String[100] = (
    '# PHP Developer',
    '',
    'Environnement de d^eveloppement PHP d''OS2-Zero : scripts PHP (.php,',
    '.phtml, .inc), gabarits Smarty (.tpl) et Twig (.twig), pages HTML,',
    'dans plusieurs fen^xtres, coloration et ex^ecution par le PHP du',
    'Serveur Web, sortie en direct.',
    '',
    '> L''EDI ne contient pas d''interpr^gte PHP : il lance le PHP du Serveur',
    '> Web d''OS2-Zero (WEBSRV.EXE) en mode ligne de commande, sans r^eseau et',
    '> sans d^emarrer le serveur : WEBSRV /PSP fichier.php [requ^xte]. La page',
    '> s''ex^ecute comme si le navigateur l''avait demand^ee ; ce qu''elle ^ecrit',
    '> arrive dans la fen^xtre Sortie.',
    '',
    '## Fen^xtres',
    '',
    '- **Sources** : une fen^xtre par fichier (Fichier, Nouveau / Ouvrir).',
    '  Num^eros de ligne, retrait automatique, accolades correspondantes,',
    '  coloration choisie selon l''extension.',
    '- **Explorateur** : l''arbre du dossier ouvert (Fichier, Ouvrir un',
    '  dossier). Double-clic : ouvrir le fichier.',
    '- **Sortie** : ce que la page ^ecrit (HTML ou texte), en direct. Un',
    '  double-clic sur un message d''erreur ("*** compilation : ... (ligne',
    '  N)", "*** erreur ligne N : ...") place le curseur sur la ligne N du',
    '  script. Sans script en cours, la zone Entr^ee lance une commande :',
    '  dir, websrv /status, cls.',
    '- Fen^xtre, Cascade, Mosa^tque et Liste passent d''un fichier ^a l''autre.',
    '',
    '## Coloration',
    '',
    '- **PHP** (.php) : le HTML autour du PHP (balises, attributs, entit^es,',
    '  commentaires, <script> et <style>) ; entre <?php et ?> : mots',
    '  r^eserv^es, fonctions du PHP du Serveur Web (une fonction qu''il ne',
    '  conna^it pas reste en noir), constantes, variables $x, cha^ines',
    '  (variables et \n en couleur), heredoc et nowdoc, commentaires // # et',
    '  /* */, nombres.',
    '- **Smarty** (.tpl) : {$var}, {if}, {foreach}, {include file="..."},',
    '  modificateurs |escape, commentaires {* *}. Une accolade suivie d''un',
    '  espace reste du texte (JavaScript, CSS).',
    '- **Twig** (.twig) : {{ expression }}, {% instruction %}, {# commentaire',
    '  #}, filtres |upper.',
    '- **HTML** (.html, .htm).',
    '',
    '## Ex^ecuter',
    '',
    '- F5 ou Ctrl+F9 : WEBSRV /PSP fichier.php (le source actif, enregistr^e',
    '  avant) ; la sortie dans la fen^xtre Sortie',
    '- Ctrl+F5 : ex^ecuter, le r^esultat HTML dans une nouvelle fen^xtre',
    '  (WEBSRV /PSPOUT), color^ee et enregistrable en .html',
    '- Ctrl+R : requ^xte nom=valeur&... ($_GET et $_REQUEST du script)',
    '- Ex^ecuter dans une fen^xtre OS/2 : CMD.EXE /K WEBSRV /PSP fichier',
    '- Ctrl+E : ^evaluer une ligne de PHP (echo strtoupper("abc");)',
    '- Maj+F5 : arr^xter le script',
    '',
    'Une erreur arr^xte le script : le PHP du Serveur Web ^ecrit "***',
    'compilation : message (ligne N)" ou "*** erreur ligne N : message" et',
    'rend le code de sortie 1, affich^e ^a la fin : [Termin^e en 0,4 s, code',
    'de sortie 1 : erreur]. La ligne est marqu^ee en rouge dans le source.',
    'Le script tourne sans bloquer le bureau.',
    '',
    'Les gabarits Smarty et Twig sont ouverts, color^es et ^edit^es, mais le',
    'Serveur Web n''a pas de moteur de gabarits : il ne les ex^ecute pas.',
    '',
    '## Serveur Web',
    '',
    'Outils, ^Etat du Serveur Web (WEBSRV /STATUS), Console du Serveur Web',
    '(sites, d^emarrer le serveur : les pages .php d''un site sont alors',
    'servies ^a http://localhost/), Analyse de la s^ecurit^e (WEBSRV /AUDIT).',
    '',
    '## Fichiers',
    '',
    'Les fichiers sont lus et ^ecrits en UTF-8 (avec ou sans BOM), sinon en',
    'CP850 ; les fins de ligne LF ou CR LF du fichier sont gard^ees. Un',
    'fichier qui a des lignes de plus de 250 caract^gres, ou des caract^gres',
    'absents de la page 850, s''ouvre en lecture seule. Exemples : C:\PHP.',
    '',
    '## T^el^echarger un projet',
    '',
    'Fichier, T^el^echarger un projet ouvre la bo^ite T^el^echarger des projets :',
    'les d^ep^ots Git ^a t^el^echarger, avec leur adresse et leur dossier de',
    'destination. Corail-DarkSlateBlue (des utilitaires en ligne de commande',
    '^ecrits en PHP) y est d^ej^a : C:\SOURCE\Corail-DarkSlateBlue.',
    '',
    '- **T^el^echarger** : GIT.EXE clone adresse dossier, dans la Sortie, sans',
    '  bloquer le bureau ; un d^ep^ot d^ej^a t^el^echarg^e est mis ^a jour (git',
    '  pull). Puis le dossier s''ouvre dans l''explorateur.',
    '- **Ajouter...**, **Modifier...** : nom, adresse du d^ep^ot Git et dossier',
    '  de destination (par d^efaut C:\SOURCE\nom).',
    '- **Supprimer** : retire le projet de la liste, sans effacer de fichier.',
    '',
    'La liste est gard^ee dans OS2.INI (PHPDEV). Proxy : SET',
    'HTTPS_PROXY=http://h^ote:port ou git config --global http.proxy.',
    '',
    '## R^eglages',
    '',
    'Outils, Options : chemin de WEBSRV.EXE (vide : PATH, puis le r^epertoire',
    'de l''EDI, puis C:\), requ^xte, r^epertoire de travail, police (normale',
    'ou grasse), tabulations, th^eme de couleurs. Ils sont gard^es dans',
    'OS2.INI (application PHPDEV).',
    '',
    'F1 sur un mot (strlen, explode, json_encode...) : aide de cette fonction.');

  LANG_LINES = 78;
  LangText : Array[1..LANG_LINES] Of String[90] = (
    '<?php',
    '// Rappel du langage PHP (le PHP du Serveur Web d''OS2-Zero)',
    '/* commentaire',
    '   sur plusieurs lignes */',
    '# commentaire a la facon du shell',
    '',
    '// --- variables et types ---',
    '$nom = ''Zero'';                     // chaine simple : pas d''interpolation',
    '$n = 42; $pi = 3.14159; $hex = 0x1F; $grand = 1_000_000;',
    '$ok = true; $rien = null;',
    '$texte = "Bonjour $nom, n vaut {$n}\n";    // interpolation',
    'echo $texte;',
    'echo ''Longueur : '', strlen($nom), PHP_EOL;',
    'printf("%05.2f %s %d\n", $pi, $nom, $n);',
    'const TAUX = 0.15;                 // constante (aussi define(''TAUX'', 0.15))',
    '',
    '// --- tableaux ---',
    '$liste = [1, 2, 3, ''quatre''];',
    '$age = [''ana'' => 31, ''bob'' => 27];',
    '$age[''eve''] = 25;',
    'echo $liste[0], '' '', count($liste), "\n";',
    'echo "Ana a {$age[''ana'']} ans\n";',
    '[$a, $b] = [10, 20];               // affectation de liste',
    'sort($liste); ksort($age);',
    'echo implode('', '', array_keys($age)), "\n";',
    '',
    '// --- conditions et boucles ---',
    'if ($n > 40) {',
    '    echo "grand\n";',
    '} elseif ($n > 10) {',
    '    echo "moyen\n";',
    '} else {',
    '    echo "petit\n";',
    '}',
    'foreach ($age as $qui => $ans) {',
    '    echo "$qui : $ans\n";',
    '}',
    'for ($i = 0; $i < 3; $i++) { echo $i; }',
    'while ($n > 40) { $n--; }',
    'switch ($nom) {',
    '    case ''Zero'': echo "OS2-Zero\n"; break;',
    '    default: echo "?\n";',
    '}',
    '$v = $rien ?? ''defaut'';            // ?? et ??=',
    'echo 5 <=> 3, 2 ** 10, "\n";       // vaisseau spatial, puissance',
    '',
    '// --- fonctions ---',
    'function carre(int $x = 2): int {',
    '    return $x * $x;',
    '}',
    'function ajoute(array &$t, $v) { $t[] = $v; }   // reference',
    'echo carre(7), "\n";',
    '$compteur = function () { static $k = 0; return ++$k; };',
    '',
    '// --- chaines sur plusieurs lignes ---',
    '$html = <<<HTML',
    '<p>Bonjour $nom</p>',
    'HTML;',
    '$brut = <<<''FIN''',
    'Pas d''interpolation : $nom',
    'FIN;',
    '',
    '// --- exceptions ---',
    'try {',
    '    if ($n < 0) throw new Exception(''negatif'');',
    '} catch (Exception $e) {',
    '    echo ''Erreur : '', $e->getMessage();',
    '}',
    '',
    '// --- requete Web ---',
    '$q = $_GET[''q''] ?? '''';             // Executer, Requete (Ctrl+R) : q=mot',
    'echo htmlspecialchars($q);',
    'include ''entete.php'';              // include, require, *_once',
    '?>',
    '<p>Du HTML hors de PHP, <?= $nom ?> au milieu.</p>',
    '<?php if ($ok): ?>',
    '  <b>syntaxe alternative (if: ... endif;)</b>',
    '<?php endif; ?>');

  FUNCS_LINES = 121;
  FuncText : Array[1..FUNCS_LINES] Of String[100] = (
    '# Fonctions du PHP du Serveur Web',
    '',
    'F1 sur un mot du source ouvre cette aide ^a sa rubrique. La liste compl^gte des fonctions que le',
    'Serveur Web conna^it est ^a la fin. Une fonction absente de la liste donne ^a l''ex^ecution',
    '"*** compilation : fonction inconnue : nom()".',
    '',
    '## echo',
    '`echo EXPR, EXPR...;` ^ecrit les valeurs ; `<?= $x ?>` dans le HTML. Aussi `print EXPR;`.',
    '## strlen',
    '`strlen($s)` : longueur de la cha^ine en octets (mb_strlen : en caract^gres UTF-8).',
    '## strtoupper',
    '`strtoupper($s)`, `strtolower($s)`, `ucfirst($s)`, `ucwords($s)` : majuscules, minuscules.',
    '## trim',
    '`trim($s)`, `ltrim($s)`, `rtrim($s)` : retire les espaces (ou les caract^gres donn^es).',
    '## substr',
    '`substr($s, $debut, $longueur)` : partie de la cha^ine ; $debut n^egatif : depuis la fin.',
    '## strpos',
    '`strpos($s, $cherche, $depuis)` : position (0 = d^ebut) ou false ; stripos sans la casse.',
    '## str_replace',
    '`str_replace($cherche, $remplace, $s)` : remplace partout (tableaux admis).',
    '## str_contains',
    '`str_contains($s, $t)`, `str_starts_with($s, $t)`, `str_ends_with($s, $t)` (PHP 8).',
    '## str_pad',
    '`str_pad($s, $long, '' '', STR_PAD_LEFT)` : compl^gte la cha^ine ^a la longueur voulue.',
    '## str_repeat',
    '`str_repeat($s, $n)` : la cha^ine r^ep^et^ee n fois.',
    '## sprintf',
    '`sprintf($format, ...)` : %s %d %05.2f %x %o %b %e %''*10s %-10s %%. printf l''^ecrit.',
    '## number_format',
    '`number_format($n, 2, '','', '' '')` : 1 234,50.',
    '## explode',
    '`explode('','', $s)` : tableau des morceaux ; `implode('', '', $t)` (ou join) : l''inverse.',
    '## implode',
    '`implode($colle, $tableau)` : les ^el^ements r^eunis en une cha^ine.',
    '## htmlspecialchars',
    '`htmlspecialchars($s)` : & < > " '' en entit^es (^a faire sur tout texte venu de la requ^xte).',
    '## nl2br',
    '`nl2br($s)` : <br /> devant chaque fin de ligne.',
    '## strip_tags',
    '`strip_tags($s)` : retire les balises HTML.',
    '## urlencode',
    '`urlencode($s)`, `rawurlencode($s)`, `urldecode($s)` : param^gtres d''adresse.',
    '## md5',
    '`md5($s)`, `sha1($s)`, `crc32($s)`, `base64_encode($s)`, `base64_decode($s)`.',
    '## json_encode',
    '`json_encode($valeur, JSON_PRETTY_PRINT)` : texte JSON ; `json_decode($json, true)` : tableau.',
    '## json_decode',
    '`json_decode($json, true)` : tableau associatif (true) ou objet.',
    '## count',
    '`count($t)` (ou sizeof) : nombre d''^el^ements.',
    '## array_keys',
    '`array_keys($t)`, `array_values($t)` : clefs, valeurs.',
    '## in_array',
    '`in_array($v, $t)` : vrai si la valeur est dans le tableau ; array_search rend sa clef.',
    '## array_key_exists',
    '`array_key_exists($k, $t)` ou `isset($t[$k])` (faux si la valeur est null).',
    '## array_merge',
    '`array_merge($a, $b)` : tableaux r^eunis (clefs num^eriques renum^erot^ees).',
    '## array_push',
    '`array_push($t, $v)` ou `$t[] = $v;` ; array_pop, array_shift, array_unshift.',
    '## array_slice',
    '`array_slice($t, $debut, $n)` ; `array_splice($t, $debut, $n, $remplace)`.',
    '## array_filter',
    '`array_filter($t, fn($v) => $v > 0)` : les ^el^ements qui passent le test.',
    '## array_sum',
    '`array_sum($t)`, `array_product($t)`, `max($t)`, `min($t)`.',
    '## array_unique',
    '`array_unique($t)` : sans les doublons ; `array_flip($t)` : clefs et valeurs ^echang^ees.',
    '## array_column',
    '`array_column($lignes, ''nom'')` : une colonne d''un tableau de lignes.',
    '## range',
    '`range(1, 10)`, `range(''a'', ''e'')`, `range(0, 100, 10)`.',
    '## sort',
    '`sort($t)` (valeurs), `rsort`, `asort` / `arsort` (gardent les clefs), `ksort` / `krsort`.',
    '## isset',
    '`isset($x, $t[''k''])` : d^efinie et non null ; `empty($x)` ; `unset($t[''k''])`.',
    '## intval',
    '`intval($s)`, `floatval($s)`, `strval($n)`, `boolval($v)`, `(int) $s`.',
    '## is_numeric',
    '`is_numeric($s)`, `is_int`, `is_string`, `is_array`, `is_null`, `gettype($v)`.',
    '## var_dump',
    '`var_dump($v)` : type et valeur ; `print_r($t)` : tableau lisible ; `var_export($v)`.',
    '## print_r',
    '`print_r($t)` : tableau lisible ; `print_r($t, true)` : le rend en cha^ine.',
    '## round',
    '`round($x, 2)`, `floor($x)`, `ceil($x)`, `abs($x)`, `intdiv($a, $b)`, `fmod($a, $b)`.',
    '## sqrt',
    '`sqrt($x)`, `pow($x, $y)`, `exp`, `log`, `sin`, `cos`, `pi()`, M_PI.',
    '## rand',
    '`rand($min, $max)`, `mt_rand($min, $max)`, `random_int($min, $max)`.',
    '## date',
    '`date(''Y-m-d H:i:s'')`, `date(''d/m/Y'', $t)` ; `time()` : secondes depuis 1970 ; `mktime`.',
    '## strtotime',
    '`strtotime(''2026-12-25'')`, `strtotime(''+1 day'', $t)` : date en secondes.',
    '## header',
    '`header(''Content-Type: text/plain'')` : en-t^xte de la r^eponse ; `http_response_code(404)`.',
    '## setcookie',
    '`setcookie(''nom'', ''valeur'', time() + 3600)` ; lu par `$_COOKIE[''nom'']`.',
    '## session_start',
    '`session_start()` puis `$_SESSION[''k''] = $v;` ; `session_destroy()`.',
    '## file_get_contents',
    '`file_get_contents(''C:\PHP\DONNEES.TXT'')` : tout le fichier ; `file($nom)` : ses lignes.',
    '## file_put_contents',
    '`file_put_contents($nom, $texte, FILE_APPEND)` : ^ecrit (ou ajoute) le texte.',
    '## fopen',
    '`$f = fopen($nom, ''r'');` `fgets($f)` `fwrite($f, $s)` `feof($f)` `fclose($f)`.',
    '## file_exists',
    '`file_exists($nom)`, `is_file`, `is_dir`, `filesize`, `filemtime`, `unlink`, `mkdir`.',
    '## scandir',
    '`scandir(''C:\PHP'')` : noms du r^epertoire ; `glob(''*.php'')` ; `basename`, `dirname`.',
    '## mysqli_connect',
    '`$c = mysqli_connect(''h^ote'', ''nom'', ''mot'', ''base'');` `mysqli_query($c, $sql)`,',
    '`mysqli_fetch_assoc($r)`. Aussi `new mysqli(...)`, `pg_connect`, `new PDO(''mysql:...'')`.',
    '## define',
    '`define(''NOM'', valeur)` ou `const NOM = valeur;` ; `defined(''NOM'')`.',
    '## include',
    '`include ''f.php'';` `require ''f.php'';` `include_once`, `require_once` : relatif au script.',
    '## ob_start',
    '`ob_start()` ... `$html = ob_get_clean();` : capture de la sortie.',
    '## phpversion',
    '`phpversion()` : version du PHP imit^e (8.x) ; `php_sapi_name()`, `PHP_OS`.');

  TPL_LINES = 33;
  TplText : Array[1..TPL_LINES] Of String[90] = (
    '# Rappel de Smarty et de Twig',
    '',
    'PHP Developer colore et ^edite les gabarits ; le Serveur Web d''OS2-Zero',
    'ne les ex^ecute pas (pas de moteur Smarty ni Twig).',
    '',
    '## Smarty (.tpl)',
    '',
    '{* commentaire, sur plusieurs lignes au besoin *}',
    '{$titre}                          variable',
    '{$article.titre}  {$liste[0]}     ^el^ement d''un tableau',
    '{$nom|upper}  {$texte|escape:''html''}  {$prix|string_format:"%.2f"}',
    '{if $n > 10} ... {elseif $n eq 0} ... {else} ... {/if}',
    '{foreach $articles as $a} {$a@iteration} {foreachelse} aucun {/foreach}',
    '{section name=i loop=$liste} {$liste[i]} {/section}',
    '{include file="entete.tpl" titre="Accueil"}',
    '{assign var="total" value=0}  {$total = $total + 1}',
    '{extends file="base.tpl"} {block name="contenu"} ... {/block}',
    '{literal} function f() {return 1;} {/literal}',
    '{ x } : une accolade suivie d''un espace reste du texte (auto_literal).',
    '',
    '## Twig (.twig)',
    '',
    '{# commentaire #}',
    '{{ titre }}                       variable',
    '{{ article.titre }}  {{ liste[0] }}',
    '{{ nom|upper }}  {{ texte|escape(''html'') }}  {{ prix|number_format(2) }}',
    '{% if n > 10 %} ... {% elseif n == 0 %} ... {% else %} ... {% endif %}',
    '{% for a in articles %} {{ loop.index }} {% else %} aucun {% endfor %}',
    '{% set total = 0 %}',
    '{% include ''entete.twig'' with {''titre'': ''Accueil''} %}',
    '{% extends ''base.twig'' %} {% block contenu %} ... {% endblock %}',
    '{% macro champ(nom) %} <input name="{{ nom }}"> {% endmacro %}',
    '{{- valeur -}}                    sans les espaces autour');

  KEYS_LINES = 49;
  KeysText : Array[1..KEYS_LINES] Of String[90] = (
    '# Raccourcis clavier',
    '',
    '## Fichier',
    '',
    '- Ctrl+N : nouveau script PHP             - Ctrl+O : ouvrir',
    '- Ctrl+S ou F2 : enregistrer              - Ctrl+F4 : fermer la fen^xtre',
    '- Alt+F4 : quitter',
    '',
    '## ^Edition',
    '',
    '- Ctrl+Z : annuler                        - Ctrl+Y : r^etablir',
    '- Ctrl+X, Ctrl+C, Ctrl+V : couper, copier, coller (aussi Maj+Suppr,',
    '  Ctrl+Inser, Maj+Inser)',
    '- Ctrl+A : tout s^electionner              - Ctrl+D : supprimer la ligne',
    '- Ctrl+K : commenter, Ctrl+U : d^ecommenter (// <!-- --> {* *} {# #})',
    '- Tab, Maj+Tab : d^ecaler le bloc s^electionn^e',
    '- Ctrl+B : aller ^a l''accolade correspondante',
    '- Inser : insertion / remplacement',
    '',
    '## Rechercher',
    '',
    '- Ctrl+F : rechercher                     - F3 : suivant',
    '- Ctrl+H : remplacer                      - Ctrl+G : aller ^a la ligne',
    '',
    '## Ex^ecuter',
    '',
    '- F5 ou Ctrl+F9 : ex^ecuter (WEBSRV /PSP)  - Ctrl+F5 : r^esultat HTML',
    '- Ctrl+R : requ^xte ($_GET)                - Ctrl+E : ^evaluer une ligne',
    '- Maj+F5 : arr^xter                         - F12 : fen^xtre Sortie',
    '- F8 : message suivant (Sortie)',
    '',
    '## Fen^xtres',
    '',
    '- Ctrl+F6 ou Ctrl+Tab : fen^xtre suivante',
    '- Maj+F4 : mosa^ique                        - Maj+F3 : cascade',
    '- F11 : agrandir / restaurer la fen^xtre',
    '',
    '## Sortie',
    '',
    '- double-clic sur "*** erreur ligne N" : aller ^a la ligne',
    '- Ctrl+C : copier, ou arr^xter le script s''il n''y a pas de s^election',
    '- Fl^eche haut / bas : commandes pr^ec^edentes',
    '',
    '## Aide',
    '',
    '- F1 : aide sur le mot (fonction PHP)     - Ctrl+F1 : aide de l''EDI',
    '- Maj+F1 : rappel du langage PHP',
    '',
    'PHP Developer ex^ecute les scripts par le PHP du Serveur Web (WEBSRV.EXE).');

Function HelpCount(Which : LongInt) : LongInt;
Begin
  Case Which Of
    HLP_LANG : HelpCount := LANG_LINES;
    HLP_FUNCS : HelpCount := FUNCS_LINES;
    HLP_KEYS : HelpCount := KEYS_LINES;
    HLP_TPL : HelpCount := TPL_LINES;
  Else
    HelpCount := HELP_LINES;
  End;
End;

{ ligne K d'un texte d'aide ; hors du rappel du langage, les marques
  du Markdown (gras, code) sont retirees }
Function HelpLine(Which, K : LongInt) : String;
Var S, T : String; J : LongInt;
Begin
  Case Which Of
    HLP_LANG :
      Begin
        HelpLine := Acc(LangText[K]);
        Exit;
      End;
    HLP_FUNCS : S := Acc(FuncText[K]);
    HLP_KEYS : S := Acc(KeysText[K]);
    HLP_TPL :
      Begin
        HelpLine := Acc(TplText[K]);
        Exit;
      End;
  Else
    S := Acc(HelpText[K]);
  End;
  T := '';
  J := 1;
  While J <= Length(S) Do
  Begin
    { *** (messages du Serveur Web) reste tel quel ; ** : gras retire }
    If (S[J] = '*') And (J + 1 < Length(S)) And (S[J + 1] = '*') And (S[J + 2] = '*') Then
    Begin
      T := T + '***';
      J := J + 2;
    End
    Else If (S[J] = '*') And (J < Length(S)) And (S[J + 1] = '*') Then Inc(J)
    Else If S[J] <> '`' Then T := T + S[J];
    Inc(J);
  End;
  HelpLine := T;
End;

{ le mot a-t-il une rubrique dans l'aide des fonctions ? }
Function FuncHelpHas(Wd : String) : Boolean;
Var K : LongInt;
Begin
  FuncHelpHas := False;
  If Wd = '' Then Exit;
  For K := 1 To FUNCS_LINES Do
    If FuncText[K] = '## ' + Wd Then
    Begin
      FuncHelpHas := True;
      Exit;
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

{ rubrique "## Jump" de la fenetre d'aide W (F1 sur un mot) : en haut de
  la fenetre, mot selectionne }
Procedure HelpGo(W : LongInt; Jump : String);
Var K : LongInt;
Begin
  If Jump = '' Then Exit;
  For K := 0 To Wins[W].NLines - 1 Do
    If GetLine(W, K) = '## ' + Jump Then
    Begin
      Wins[W].SelOn := False;
      Wins[W].CY := K; Wins[W].CX := 3;
      Wins[W].SAY := K; Wins[W].SAX := 3 + Length(Jump);
      Wins[W].SelOn := True;
      Wins[W].TopL := K;
      Wins[W].LeftC := 0;
      Exit;
    End;
End;

Procedure ShowTextWin(Cap : String; Which : LongInt; Jump : String);
Var W, K, N, P, Q, R, Ht : LongInt; S : String;
Begin
  W := FindCaption(Cap);
  If W >= 0 Then
  Begin
    HelpGo(W, Jump);
    Activate(W);
    Redraw;
    Exit;
  End;
  W := NewFilledDoc(400);
  If W < 0 Then Exit;
  UndoOff := True;
  N := HelpCount(Which);
  Wins[W].Caption := Cap;
  If Which = HLP_LANG Then Wins[W].Lang := LG_PHP Else Wins[W].Lang := LG_TEXT;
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
    If (Which = HLP_LANG) Or ((Which = HLP_TPL) And (Copy(S, 1, 1) = '{')) Then
    Begin
      RfFlush;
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
    Else
    Begin
      { une ligne vide avant chaque rubrique de l'aide des fonctions }
      If (Which = HLP_FUNCS) And (K > 4) And (Copy(S, 1, 3) = '## ') Then RfLine('');
      RfLine(S);
    End;
  End;
  { aide des fonctions : la liste complete (celles du Serveur Web) }
  If Which = HLP_FUNCS Then
  Begin
    RfLine('');
    RfLine('## Toutes les fonctions');
    RfLine('');
    RfLine(Trim(FN1)); RfLine(Trim(FN2)); RfLine(Trim(FN3)); RfLine(Trim(FN4)); RfLine(Trim(FN5));
    RfLine(Trim(FN6)); RfLine(Trim(FN7)); RfLine(Trim(FN8)); RfLine(Trim(FN9)); RfLine(Trim(FN10));
    RfLine(Trim(FN11)); RfLine(Trim(FN12)); RfLine(Trim(FN13)); RfLine(Trim(FN14)); RfLine(Trim(FN15));
    RfLine(Trim(FN16)); RfLine(Trim(FN17));
  End;
  RfFlush;
  UndoOff := False;
  Wins[W].ReadOnly := True;
  Wins[W].RoWhy := 'aide';
  Wins[W].Modified := False;
  HelpGo(W, Jump);
  Activate(W);
  UpdateWinMenu;
End;

{ ==================================================================== }
{ Boites : dessin commun                                                }
{ ==================================================================== }

Const
  { identificateurs des controles des boites }
  ID_DREM = 3;
  ID_OWEB = 30; ID_OARGS = 34; ID_OTAB = 35; ID_OTABS = 36;
  ID_OTH0 = 37; ID_OTH1 = 38; ID_OTH2 = 39; ID_OSAVE = 40; ID_OCLR = 41; ID_ODIR = 42; ID_ODEF = 43;
  ID_OGRP = 44; ID_OGRP2 = 45; ID_OLINES = 46; ID_OFN0 = 47; ID_OFN1 = 48; ID_OGRP3 = 49;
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
{ A propos : disque bleu et signes "<?" dessines (logo de l'EDI)       }
{ ==================================================================== }

Const
  LogoP : Array[0..6] Of String[5] = ('   # ', '  #  ', ' #   ', '#    ', ' #   ', '  #  ', '   # ');
  LogoL : Array[0..6] Of String[5] = (' ### ', '#   #', '    #', '   # ', '  #  ', '     ', '  #  ');

Procedure LogoChar(Hps, Hh, X, Y, Px, C : LongInt; Ch : Char);
Var R, K : LongInt; S : String;
Begin
  For R := 0 To 6 Do
  Begin
    If Ch = 'P' Then S := LogoP[R] Else S := LogoL[R];
    For K := 1 To 5 Do
      If S[K] = '#' Then ABox(Hps, Hh, X + (K - 1) * Px, Y + R * Px, X + K * Px, Y + (R + 1) * Px, C);
  End;
End;

{ disque plein de centre (Cx, Cy) et de rayon R }
Procedure Disc(Hps, Hh, Cx, Cy, R, C : LongInt);
Var Y, W : LongInt;
Begin
  For Y := -R To R - 1 Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) + (Y * 2 + 1) * (Y * 2 + 1) Div 4 <= R * R Do Inc(W);
    If W > 0 Then ABox(Hps, Hh, Cx - W, Cy + Y, Cx + W, Cy + Y + 1, C);
  End;
End;

Procedure DrawLogo(Hps, Hh, X, Y : LongInt);
Begin
  { ombre, disque bleu fonce, disque bleu, signes <? (balise du PHP) }
  Disc(Hps, Hh, X + 58, Y + 62, 54, CLR_DARKGRAY);
  Disc(Hps, Hh, X + 54, Y + 58, 54, CLR_DARKBLUE);
  Disc(Hps, Hh, X + 54, Y + 58, 47, CLR_BLUE);
  LogoChar(Hps, Hh, X + 20, Y + 39, 6, CLR_DARKBLUE, 'P');
  LogoChar(Hps, Hh, X + 56, Y + 39, 6, CLR_DARKBLUE, 'L');
  LogoChar(Hps, Hh, X + 18, Y + 37, 6, CLR_WHITE, 'P');
  LogoChar(Hps, Hh, X + 54, Y + 37, 6, CLR_YELLOW, 'L');
  { le "zero" d'OS2-Zero : un anneau sous le disque }
  ABox(Hps, Hh, X + 34, Y + 122, X + 76, Y + 126, CLR_DARKBLUE);
  ABox(Hps, Hh, X + 34, Y + 142, X + 76, Y + 146, CLR_DARKBLUE);
  ABox(Hps, Hh, X + 30, Y + 126, X + 34, Y + 142, CLR_DARKBLUE);
  ABox(Hps, Hh, X + 76, Y + 126, X + 80, Y + 142, CLR_DARKBLUE);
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
        DlgText(Hps, Hh, X, 54, Acc('Environnement de d^eveloppement PHP'), CLR_BLACK);
        DlgText(Hps, Hh, X, 72, Acc('pour OS2-Zero : PHP, Smarty, Twig et'), CLR_BLACK);
        DlgText(Hps, Hh, X, 90, Acc('HTML en plusieurs fen^xtres color^ees.'), CLR_BLACK);
        DlgText(Hps, Hh, X, 114, Acc('Les scripts sont ex^ecut^es par le PHP'), CLR_DARKRED);
        DlgText(Hps, Hh, X, 132, Acc('du Serveur Web : WEBSRV /PSP fichier'), CLR_DARKRED);
        DlgText(Hps, Hh, X, 150, Acc('(chemin dans Outils, Options).'), CLR_DARKRED);
        DlgText(Hps, Hh, X, 174, Acc('PHP est un langage de Rasmus Lerdorf.'), CLR_BLACK);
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
  AboutFr := OpenBox('PDABOUT', Acc('A propos de ') + PRODUCT, 496, 300, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

{ ==================================================================== }
{ Dialogues : saisie, ouverture, listes                                 }
{ ==================================================================== }

Var
  DlgWin : LongInt;                    { fenetre concernee (Enregistrer sous) }
  DlgItems : Array[0..511] Of String;  { elements de la liste }
  DlgNItems : LongInt;
  FirstOpen : Boolean;                 { premier Ouvrir : C:\PHP }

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
    DM_ARGS : DlgHint := Acc('Ex. : nom=Ana&age=31   ($_GET[''nom''], $_REQUEST)');
    DM_EVAL : DlgHint := Acc('Ex. : echo implode(", ", range(1, 5)), "\n";');
  End;
  If Mode = DM_SAVEAS Then DlgWin := SrcWin;
  DlgFr := OpenBox('PDINPUT', Title, 480, 150, Cl);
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
  KnownExt := (LangOf(E) <> LG_TEXT) Or (E = '.CSS') Or (E = '.JS') Or
              (E = '.TXT') Or (E = '.DAT') Or (E = '.CSV') Or (E = '.LOG') Or (E = '.MD') Or
              (E = '.HTML') Or (E = '.HTM') Or (E = '.XML') Or (E = '.JSON') Or (E = '.YML') Or (E = '.INI') Or
              (E = '.CMD') Or (E = '.CFG') Or (E = '.CONF') Or (E = '.TPL') Or (E = '.SQL');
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
      ListAdd('[' + SR.Name + ']');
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
        If KnownExt(E) Or (UpStr(N) = 'MAKEFILE') Or (UpStr(N) = 'README') Or (UpStr(N) = 'CHANGES') Then ListAdd(SR.Name);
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
  { premiere ouverture : le dossier ouvert, sinon C:\PHP (exemples),
    sinon C:\ }
  If FirstOpen Or (DlgDir = '') Or Not IsDir(DlgDir) Then
  Begin
    If ProjDir <> '' Then DlgDir := ProjDir
    Else If IsDir('C:\PHP') Then DlgDir := 'C:\PHP\' Else DlgDir := 'C:\';
    FirstOpen := False;
  End;
  If Mode = DM_DIR Then
  Begin
    If (ProjDir <> '') And IsDir(DirOf(Copy(ProjDir, 1, Length(ProjDir) - 1))) Then
      DlgDir := DirOf(Copy(ProjDir, 1, Length(ProjDir) - 1));
    DlgFr := OpenBox('PDOPEN', 'Ouvrir un dossier', 480, 370, Cl);
  End
  Else DlgFr := OpenBox('PDOPEN', 'Ouvrir un fichier', 480, 370, Cl);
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
  DlgFr := OpenBox('PDLIST', Acc('Fen^xtres'), 480, 300, Cl);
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
    DM_EVAL :
      Begin
        CloseDlg;
        If S = '' Then Exit;
        EvalLast := S;
        IniSave;
        RunEval(S);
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
        If DlgMode = DM_DIR Then S := Acc('Dossier ^a ouvrir dans l''explorateur :') Else S := 'Nom du fichier :';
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
  If Repl Then FindFr := OpenBox('PDFIND', 'Remplacer', 470, 196, Cl)
  Else FindFr := OpenBox('PDFIND', 'Rechercher', 470, 196, Cl);
  If FindCl <> 0 Then
  Begin
    Dummy := WinSendMsg(WinWindowFromID(FindCl, ID_FTEXT), EM_SETSEL, Length(FindText) Shl 16, 0);
    Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(FindCl, ID_FTEXT));
  End;
End;

{ ==================================================================== }
{ Outils, Options                                                       }
{ ==================================================================== }

Procedure MenuStates; Forward;

Procedure OptClose(Ok : Boolean);
Var S : String; V, E : LongInt;
Begin
  If OptFr = 0 Then Exit;
  If Ok Then
  Begin
    S := CtlText(OptCl, ID_OWEB); If S <> '' Then WebFixed := FullPath(S) Else WebFixed := '';
    S := CtlText(OptCl, ID_ODIR);
    If (S <> '') And Not IsDir(S) Then
    Begin
      ShowMsg(Acc('R^epertoire de travail introuvable : ') + S, PRODUCT, MB_OK Or MB_ERROR);
      Exit;
    End;
    If S <> '' Then
    Begin
      S := FullPath(S);
      If S[Length(S)] <> '\' Then S := S + '\';
    End;
    RunDirOpt := S;
    RunArgs := CtlText(OptCl, ID_OARGS);
    Val(CtlText(OptCl, ID_OTAB), V, E);
    If (E = 0) And (V >= 1) And (V <= 8) Then TabSz := V;
    UseTabs := CtlChecked(OptCl, ID_OTABS);
    If CtlChecked(OptCl, ID_OTH1) Then Theme := 1
    Else If CtlChecked(OptCl, ID_OTH2) Then Theme := 2
    Else Theme := 0;
    BoldFont := CtlChecked(OptCl, ID_OFN1);
    SaveBeforeRun := CtlChecked(OptCl, ID_OSAVE);
    ClearOnRun := CtlChecked(OptCl, ID_OCLR);
    ShowLines := CtlChecked(OptCl, ID_OLINES);
    IniSave;
    S := FindTool('websrv');
    If S = '' Then StatusMsg := Acc('Options enregistr^ees ; WEBSRV.EXE introuvable')
    Else StatusMsg := Acc('Options enregistr^ees ; PHP du Serveur Web : ') + S;
  End;
  KillBox(OptFr);
  OptFr := 0; OptCl := 0;
  MenuStates;
  Redraw;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Procedure OptDefaults(H : LongInt);
Begin
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_OWEB), Z(''));
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_ODIR), Z(''));
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_OARGS), Z(''));
  Dummy := WinSetWindowText(WinWindowFromID(H, ID_OTAB), Z('4'));
  SetCheck(H, ID_OTABS, False);
  SetCheck(H, ID_OFN0, True); SetCheck(H, ID_OFN1, False);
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
        Dummy := WinCreateWindow(H, WC_STATIC, Z(Acc('Serveur Web (vide : PATH, r^epertoire de l''EDI, C:\)')),
                                 WS_VISIBLE Or SS_GROUPBOX, 8, 370, 470, 62, H, HWND_TOP, ID_OGRP, 0, 0);
        Dummy := MkEntry(H, ID_OWEB, 176, 388, 290, WebFixed);
        Dummy := MkEntry(H, ID_ODIR, 176, 274, 300, RunDirOpt);
        Dummy := MkEntry(H, ID_OARGS, 176, 248, 300, RunArgs);
        Dummy := MkEntry(H, ID_OTAB, 176, 222, 36, IStr(TabSz));
        Dummy := MkCheck(H, ID_OTABS, 228, 220, 250, 'Tabulations (fichier)', UseTabs);
        Dummy := WinCreateWindow(H, WC_STATIC, Z(Acc('Police (syst^gme 8 x 16)')), WS_VISIBLE Or SS_GROUPBOX,
                                 8, 164, 470, 48, H, HWND_TOP, ID_OGRP3, 0, 0);
        Dummy := MkRadio(H, ID_OFN0, 20, 172, 140, 'Normale', Not BoldFont, True);
        Dummy := MkRadio(H, ID_OFN1, 170, 172, 140, 'Grasse', BoldFont, False);
        Dummy := WinCreateWindow(H, WC_STATIC, Z(Acc('Th^gme de couleurs')), WS_VISIBLE Or SS_GROUPBOX,
                                 8, 112, 470, 48, H, HWND_TOP, ID_OGRP2, 0, 0);
        Dummy := MkRadio(H, ID_OTH0, 20, 120, 140, 'Standard', Theme = 0, True);
        Dummy := MkRadio(H, ID_OTH1, 170, 120, 140, 'Papier', Theme = 1, False);
        Dummy := MkRadio(H, ID_OTH2, 320, 120, 150, 'Sans coloration', Theme = 2, False);
        Dummy := MkCheck(H, ID_OSAVE, 12, 86, 230, Acc('Enregistrer avant F5'), SaveBeforeRun);
        Dummy := MkCheck(H, ID_OCLR, 248, 86, 230, Acc('Effacer la Sortie'), ClearOnRun);
        Dummy := MkCheck(H, ID_OLINES, 12, 62, 230, Acc('Num^eros de ligne'), ShowLines);
        Dummy := MkButton(H, ID_DOK, 12, 8, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 102, 8, 84, 'Annuler', False);
        Dummy := MkButton(H, ID_ODEF, 192, 8, 110, Acc('Par d^efaut'), False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DlgText(Hps, Hh, 20, Hh - 406, 'PHP (WEBSRV.EXE) :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 352, Acc('Le PHP est celui du Serveur Web : F5 lance'), CLR_DARKBLUE);
        DlgText(Hps, Hh, 12, Hh - 334, Acc('WEBSRV /PSP fichier.php [requ^xte] sans r^eseau.'), CLR_DARKBLUE);
        DlgText(Hps, Hh, 12, Hh - 292, Acc('R^ep. de travail :'), CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 266, Acc('Requ^xte ($_GET) :'), CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 240, 'Tabulations :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 58, Acc('Gard^es dans OS2.INI (application PHPDEV).'), CLR_DARKGRAY);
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
  OptFr := OpenBox('PDOPTS', 'Options de PHP Developer', 494, 470, Cl);
  If OptCl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(OptCl, ID_OWEB));
End;

{ ==================================================================== }
{ Fichier, Telecharger un projet : depots Git (GIT.EXE clone / pull)    }
{ ==================================================================== }
{ La boite "Telecharger des projets" (non modale, comme les autres) liste
  des depots Git : nom, adresse du depot, dossier de destination. Le
  projet predefini Corail-DarkSlateBlue (utilitaires en ligne de commande
  ecrits en PHP, depot de l'auteur) va dans C:\SOURCE\Corail-DarkSlateBlue.
  Telecharger lance GIT.EXE (le client git d'OS2-Zero, GIT.PAS) dans le
  pseudo-terminal de l'EDI, comme Executer : la sortie arrive dans la
  fenetre Sortie, sans attente dans la procedure de fenetre (le bureau
  n'est pas gele). La ligne est
      CMD.EXE /C GIT.EXE clone adresse dossier & ECHO [[PHPDEV-EXIT n]]
  lancee dans le repertoire parent (C:\SOURCE, cree s'il manque) ; un
  dossier qui contient deja un depot (.git) est mis a jour par
      GIT.EXE -C dossier pull
  A la fin (RunFinish -> GitDone), code de sortie 0 : le dossier est
  ouvert dans l'explorateur (comme Ouvrir un dossier) et va dans les
  Dossiers recents ; sinon une boite explique l'echec (premier message
  "fatal:" de git, adresse, reseau, proxy). La liste est gardee dans
  OS2.INI, application PHPDEV : GitProjects (nombre), GitNName, GitNUrl,
  GitNDir ; sans GitProjects (liste jamais enregistree), le projet
  predefini. Supprimer retire un projet de la liste sans effacer de
  fichier. Ajouter... et Modifier... ouvrent une petite boite (nom,
  adresse, dossier) : le nom est deduit de l'adresse, le dossier de
  C:\SOURCE\nom, tant qu'on ne les a pas tapes. }

Const
  MAXGP = 16;                          { projets de la liste }
  GP_ROOT = 'C:\SOURCE\';              { dossier des projets telecharges }
  GP_DEFNAME = 'Corail-DarkSlateBlue';
  GP_DEFURL = 'https://github.com/gladir/Corail-DarkSlateBlue';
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
  If K = 0 Then GeFr := OpenBox('PDGITED', 'Ajouter un projet', 524, 206, Cl)
  Else GeFr := OpenBox('PDGITED', 'Modifier le projet', 524, 206, Cl);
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
    If Not RunStart(P, A, D + '\', 'git ' + A, RK_GIT, True, '') Then Exit;
  End
  Else If Not RunStart(P, A, DirOf(D), 'git ' + A, RK_GIT, True, '') Then Exit;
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
    If RunGotExit Then S := Acc(' (code de sortie ') + IStr(RunExit) + ')' Else S := '';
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
  GpFr := OpenBox('PDGIT', Acc('T^el^echarger des projets'), 592, 376, Cl);
  If GpFr = 0 Then Exit;
  GpFill;
  If GpLb <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, GpLb);
End;

{ ==================================================================== }
{ Menus (gabarit construit en memoire, puis WinCreateMenu)              }
{ ==================================================================== }

Const
  NFTPL = 7;                           { modeles de fichiers }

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

{ etat des menus : coches, elements grises }
Procedure MenuStates;
Var W : LongInt;
Begin
  W := SrcWin;
  MenuAttr(CM_STOP, MIA_DISABLED, Not RunBusy);
  MenuAttr(CM_VTOOL, MIA_CHECKED, ShowTool);
  MenuAttr(CM_VSTATUS, MIA_CHECKED, ShowStatus);
  MenuAttr(CM_VLINES, MIA_CHECKED, ShowLines);
  MenuAttr(CM_PCLOSE, MIA_DISABLED, ProjDir = '');
  MenuAttr(CM_PREFRESH, MIA_DISABLED, ProjDir = '');
  MenuAttr(CM_RUNARGS, MIA_CHECKED, RunArgs <> '');
  MenuAttr(CM_EOLLF, MIA_CHECKED, (W >= 0) And (Wins[W].Eol = EL_LF));
  MenuAttr(CM_EOLCRLF, MIA_CHECKED, (W >= 0) And (Wins[W].Eol = EL_CRLF));
  MenuAttr(CM_ENCUTF8, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_UTF8));
  MenuAttr(CM_ENCBOM, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_BOM));
  MenuAttr(CM_ENC850, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_850));
End;

Function FTplName(I : LongInt) : String;
Begin
  Case I Of
    0 : FTplName := '~Script PHP (.php)';
    1 : FTplName := '~Page PHP et HTML (.php)';
    2 : FTplName := '~Formulaire $_GET (.php)';
    3 : FTplName := Acc('~Biblioth^gque de fonctions (.php)');
    4 : FTplName := 'Gabarit S~marty (.tpl)';
    5 : FTplName := 'Gabarit ~Twig (.twig)';
  Else
    FTplName := 'Page ~HTML (.html)';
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
  MItem(MIS_TEXT, 0, CM_SAMPLES, '~Exemples (C:\PHP)...');
  MItem(MIS_TEXT, 0, CM_POPEN, 'Ouvrir un ~dossier...');
  MItem(MIS_TEXT, 0, CM_PCLOSE, 'Fermer ~le dossier');
  { demande 358 : une barre entre Fermer le dossier et Telecharger un
    projet ; "~r" (deja celui de Enregistrer) devient "~l" }
  MSep;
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
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_PRECMENU, Acc('Dossiers r^ece~nts'));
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
  MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter' + Chr(9) + 'Ctrl+K');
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
  MItem(MIS_TEXT, 0, CM_MATCH, 'Accolade ~correspondante' + Chr(9) + 'Ctrl+B');
  MenuEnd(H1);
  { Affichage }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, '~Affichage');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_VTREE, '~Explorateur du dossier');
  MItem(MIS_TEXT, 0, CM_VOUT, 'S~ortie' + Chr(9) + 'F12');
  MSep;
  MItem(MIS_TEXT, ChkA(ShowTool), CM_VTOOL, '~Barre d''outils');
  MItem(MIS_TEXT, ChkA(ShowStatus), CM_VSTATUS, Acc('Barre d''^e~tat'));
  MItem(MIS_TEXT, ChkA(ShowLines), CM_VLINES, Acc('~Num^eros de ligne'));
  MenuEnd(H1);
  { Executer }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 500, Acc('E~x^ecuter'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RUNFILE, Acc('~Ex^ecuter (WEBSRV /PSP)') + Chr(9) + 'Ctrl+F9');
  MItem(MIS_TEXT, 0, CM_PREVIEW, Acc('Ex^ecuter, r^esultat ~HTML dans une fen^xtre') + Chr(9) + 'Ctrl+F5');
  MItem(MIS_TEXT, ChkA(RunArgs <> ''), CM_RUNARGS, Acc('~Requ^xte ($_GET)...') + Chr(9) + 'Ctrl+R');
  MItem(MIS_TEXT, 0, CM_RUNWIN, Acc('Ex^ecuter dans une ~fen^xtre OS/2'));
  MSep;
  MItem(MIS_TEXT, 0, CM_EVAL, Acc('^Evaluer une ~ligne de PHP...') + Chr(9) + 'Ctrl+E');
  MSep;
  MItem(MIS_TEXT, MIA_DISABLED, CM_STOP, Acc('Arr^x~ter le script') + Chr(9) + 'Maj+F5');
  MenuEnd(H1);
  { Outils }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 569, '~Outils');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_WSTATUS, Acc('^E~tat du Serveur Web (WEBSRV /STATUS)'));
  MItem(MIS_TEXT, 0, CM_WCONSOLE, '~Console du Serveur Web');
  MItem(MIS_TEXT, 0, CM_WAUDIT, Acc('~Analyse de la s^ecurit^e (WEBSRV /AUDIT)'));
  MSep;
  MItem(MIS_TEXT, 0, CM_CMDWIN, Acc('~Fen^xtre de commandes (dossier du script)'));
  MItem(MIS_TEXT, 0, CM_PHPVER, 'Version du ~PHP (phpversion)');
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
  MItem(MIS_TEXT, 0, CM_WORDHELP, Acc('Aide sur le ~mot (fonction PHP)') + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_HELP, Acc('~Aide de l''EDI') + Chr(9) + 'Ctrl+F1');
  MItem(MIS_TEXT, 0, CM_LANG, '~Rappel du langage PHP' + Chr(9) + 'Maj+F1');
  MItem(MIS_TEXT, 0, CM_FUNCS, '~Fonctions du PHP du Serveur Web');
  MItem(MIS_TEXT, 0, CM_TPLHELP, 'Rappel de ~Smarty et de Twig');
  MItem(MIS_TEXT, 0, CM_KEYS, 'Raccourcis ~clavier');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, 'A ~propos de PHP Developer...');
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
        MItem(MIS_TEXT, DisA(OutSelA < 0), CM_OUTGO, Acc('~Aller ^a la ligne cit^ee (erreur ligne N)'));
        MSep;
        MItem(MIS_TEXT, DisA(Not RunBusy), CM_STOP, Acc('Arr^x~ter le script') + Chr(9) + 'Maj+F5');
      End;
    WK_TREE :
      Begin
        I := Wins[W].CY;
        S := '';
        If (I >= 0) And (I < TrN) And Not TrDir[I] Then S := UpStr(ExtOf(TrName[I]));
        MItem(MIS_TEXT, DisA(TrN = 0), CM_TREEOPEN, '~Ouvrir' + Chr(9) + Acc('Entr^ee'));
        MItem(MIS_TEXT, DisA(LangOf(S) <> LG_PHP), CM_TREERUN, Acc('~Ex^ecuter (WEBSRV /PSP)'));
        MSep;
        MItem(MIS_TEXT, DisA(ProjDir = ''), CM_TREEREF, '~Actualiser');
        MItem(MIS_TEXT, 0, CM_CMDWIN, Acc('~Fen^xtre de commandes ici'));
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
      MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter' + Chr(9) + 'Ctrl+K');
      MItem(MIS_TEXT, 0, CM_UNCOMMENT, Acc('~D^ecommenter') + Chr(9) + 'Ctrl+U');
      MItem(MIS_TEXT, 0, CM_MATCH, 'Accolade co~rrespondante' + Chr(9) + 'Ctrl+B');
      MSep;
      MItem(MIS_TEXT, 0, CM_FIND, 'Rec~hercher...' + Chr(9) + 'Ctrl+F');
      MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
      MItem(MIS_TEXT, 0, CM_WORDHELP, Acc('Aide sur le mot') + Chr(9) + 'F1');
      MSep;
      MItem(MIS_TEXT, 0, CM_RUNFILE, Acc('Ex^ecute~r le fichier') + Chr(9) + 'F5');
      MItem(MIS_TEXT, 0, CM_PREVIEW, Acc('R^esultat ~HTML') + Chr(9) + 'Ctrl+F5');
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
  { un nouveau nom peut changer le langage (.pl, .txt) avant l'ecriture }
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
  { un fichier ajoute au dossier ouvert apparait dans l'explorateur }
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
        TL('<?php');
        TL('// Script PHP : Ex^ecuter (F5) le lance par le PHP du Serveur Web');
        TL('// (WEBSRV /PSP SANSNOM' + IStr(Wins[W].Untitled) + '.php) ; la sortie va dans la fen^xtre Sortie.');
        TL('');
        TL('$nom = $_GET[''nom''] ?? ''OS2-Zero'';     // Ex^ecuter, Requ^xte (Ctrl+R) : nom=Ana');
        TL('echo "Bonjour, $nom !\n";');
        TL('echo ''PHP '', phpversion(), '' ('', php_sapi_name(), '')'', PHP_EOL;');
        TL('');
        TL('$compte = [];');
        TL('foreach ([''un'', ''deux'', ''trois'', ''quatre'', ''cinq''] as $mot) {');
        TL('    $l = strlen($mot);');
        TL('    $compte[$l] = ($compte[$l] ?? 0) + 1;');
        TL('}');
        TL('ksort($compte);');
        TL('foreach ($compte as $l => $n) {');
        TL('    printf("%d lettres : %d mot(s)\n", $l, $n);');
        TL('}');
      End;
    1 :
      Begin
        TL('<?php');
        TL('// Page PHP : du HTML et du PHP ; Ctrl+F5 montre le r^esultat dans une fen^xtre');
        TL('$titre = ''Page de d^emonstration'';');
        TL('$jours = [''lundi'', ''mardi'', ''mercredi'', ''jeudi'', ''vendredi''];');
        TL('?>');
        TL('<!DOCTYPE html>');
        TL('<html lang="fr">');
        TL('<head>');
        TL('  <meta charset="utf-8">');
        TL('  <title><?= htmlspecialchars($titre) ?></title>');
        TL('  <style>');
        TL('    body { font-family: sans-serif; background: #ffffff; }');
        TL('    li.pair { color: #000080; }');
        TL('  </style>');
        TL('</head>');
        TL('<body>');
        TL('  <h1><?= $titre ?></h1>');
        TL('  <p>Nous sommes le <?= date(''d/m/Y'') ?> &mdash; il est <?= date(''H:i'') ?>.</p>');
        TL('  <ul>');
        TL('<?php foreach ($jours as $i => $j): ?>');
        TL('    <li class="<?= $i % 2 == 0 ? ''pair'' : ''impair'' ?>"><?= ucfirst($j) ?></li>');
        TL('<?php endforeach; ?>');
        TL('  </ul>');
        TL('</body>');
        TL('</html>');
      End;
    2 :
      Begin
        TL('<?php');
        TL('// Formulaire : les champs arrivent dans $_GET (Ex^ecuter, Requ^xte : a=6&b=7)');
        TL('$a = isset($_GET[''a'']) ? intval($_GET[''a'']) : 0;');
        TL('$b = isset($_GET[''b'']) ? intval($_GET[''b'']) : 0;');
        TL('?>');
        TL('<form method="get" action="">');
        TL('  <input type="number" name="a" value="<?= $a ?>"> &times;');
        TL('  <input type="number" name="b" value="<?= $b ?>">');
        TL('  <button type="submit">Calculer</button>');
        TL('</form>');
        TL('<?php if ($a && $b): ?>');
        TL('  <p><?= $a ?> &times; <?= $b ?> = <strong><?= $a * $b ?></strong></p>');
        TL('<?php else: ?>');
        TL('  <p>Entrez deux nombres.</p>');
        TL('<?php endif; ?>');
      End;
    3 :
      Begin
        TL('<?php');
        TL('/*');
        TL(' * Biblioth^gque de fonctions : include ''fonctions.php''; dans une page');
        TL(' */');
        TL('');
        TL('const TVA = 0.15;');
        TL('');
        TL('function prix_ttc(float $ht): float {');
        TL('    return round($ht * (1 + TVA), 2);');
        TL('}');
        TL('');
        TL('function liste_html(array $elements): string {');
        TL('    $html = "<ul>\n";');
        TL('    foreach ($elements as $e) {');
        TL('        $html .= ''  <li>'' . htmlspecialchars($e) . "</li>\n";');
        TL('    }');
        TL('    return $html . "</ul>\n";');
        TL('}');
        TL('');
        TL('echo prix_ttc(100), "\n";');
        TL('echo liste_html([''un'', ''deux & trois'']);');
      End;
    4 :
      Begin
        TL('{* Gabarit Smarty : colore et ^edit^e ; le Serveur Web ne l''ex^ecute pas *}');
        TL('{extends file="base.tpl"}');
        TL('{block name="contenu"}');
        TL('  <h1>{$titre|escape:''html''}</h1>');
        TL('  {if $articles}');
        TL('    <ul>');
        TL('    {foreach $articles as $a}');
        TL('      <li><a href="{$a.url}">{$a.titre|upper}</a> ({$a.date|date_format:"%d/%m/%Y"})</li>');
        TL('    {/foreach}');
        TL('    </ul>');
        TL('  {else}');
        TL('    <p>Aucun article.</p>');
        TL('  {/if}');
        TL('  {include file="pied.tpl" annee=2026}');
        TL('{/block}');
        UntExtA[W] := '.tpl';
        Wins[W].Lang := LG_SMARTY;
      End;
    5 :
      Begin
        TL('{# Gabarit Twig : colore et ^edit^e ; le Serveur Web ne l''ex^ecute pas #}');
        TL('{% extends ''base.twig'' %}');
        TL('{% block contenu %}');
        TL('  <h1>{{ titre|e }}</h1>');
        TL('  {% if articles is not empty %}');
        TL('    <ul>');
        TL('    {% for a in articles %}');
        TL('      <li class="{{ loop.index is odd ? ''impair'' : ''pair'' }}">');
        TL('        <a href="{{ a.url }}">{{ a.titre|upper }}</a> ({{ a.date|date(''d/m/Y'') }})');
        TL('      </li>');
        TL('    {% endfor %}');
        TL('    </ul>');
        TL('  {% else %}');
        TL('    <p>Aucun article.</p>');
        TL('  {% endif %}');
        TL('  {% include ''pied.twig'' with {''annee'': 2026} %}');
        TL('{% endblock %}');
        UntExtA[W] := '.twig';
        Wins[W].Lang := LG_TWIG;
      End;
  Else
    Begin
      TL('<!DOCTYPE html>');
      TL('<html lang="fr">');
      TL('<head>');
      TL('  <meta charset="utf-8">');
      TL('  <title>Page HTML</title>');
      TL('  <script>');
      TL('    function bonjour() { alert(''Bonjour !''); }   // JavaScript');
      TL('  </script>');
      TL('</head>');
      TL('<body>');
      TL('  <!-- commentaire HTML -->');
      TL('  <h1>Titre</h1>');
      TL('  <p>Un paragraphe &amp; un <a href="index.php">lien</a>.</p>');
      TL('  <button onclick="bonjour()">Cliquer</button>');
      TL('</body>');
      TL('</html>');
      UntExtA[W] := '.html';
      Wins[W].Lang := LG_HTML;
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

{ F8 / Maj+F8 : position suivante (precedente) citee dans la Sortie }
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

{ programme Prog (arguments Args) dans une fenetre OS/2 (session texte
  dans une console PM) ouverte dans le repertoire Dir : fenetre de
  commandes, script lance dans une fenetre ; Faux : echec }
Var ShieldOk : Boolean;

Function WinProgram(Prog, Args, Dir, Title : String) : Boolean;
Var Rc, S, Hc, K, N : LongInt; Res : Array[0..1] Of LongInt;
Begin
  WinProgram := False;
  If Not FileExists(Prog) Then
  Begin
    ShowMsg(Prog + Acc(' introuvable.'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  { arguments : programme, 0, arguments, 0, 0 }
  N := 0;
  For K := 1 To Length(Prog) Do Begin ArgBuf[N] := Ord(Prog[K]); Inc(N); End;
  ArgBuf[N] := 0; Inc(N);
  For K := 1 To Length(Args) Do Begin ArgBuf[N] := Ord(Args[K]); Inc(N); End;
  ArgBuf[N] := 0; ArgBuf[N + 1] := 0;
  S := KSes(4, Z(UpStr(NameOf(Prog))), 0);
  If S < 0 Then
  Begin
    ShowMsg(Acc('Trop de sessions : fermez une fen^xtre OS/2.'), PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  Res[0] := 0; Res[1] := 0;
  GoDir(Dir);
  Dummy := KSes(12, S, 0);
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Prog));
  GoDir(WorkDir);
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, S, 0);
    ShowMsg(Acc('Impossible de lancer ') + Prog + ' (erreur ' + IStr(Rc) + ').', PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If Not ShieldOk Then
  Begin
    Dummy := WinInitShield(Hab, Hmq);
    ShieldOk := True;
  End;
  Hc := 0;
  If WinCreateConsole(HWND_DESKTOP, Z(Title), 1 Or 2 Or (S Shl 8), LongInt(@Hc)) <> 0 Then
    Dummy := KSes(3, S, 0);
  WinProgram := True;
End;

{ Outils, Fenetre de commandes : CMD.EXE dans le repertoire de travail }
Procedure CmdWindow;
Var D : String;
Begin
  D := RunDirOf;
  If WinProgram(CmdPath, '', D, Acc('Fen^xtre de commandes - ') + D) Then
  Begin
    StatusMsg := Acc('Fen^xtre de commandes ouverte dans ') + D + ' (websrv /psp fichier.php y fonctionne)';
    RedrawStatus;
  End;
End;

{ Outils, Console du Serveur Web : WEBSRV.EXE sans argument, programme
  de Presentation Manager lance en arriere-plan (console d'administration :
  sites, demarrer ou arreter le serveur) }
Procedure WebConsole;
Var C : String; Rc, N, K : LongInt; Res : Array[0..1] Of LongInt;
Begin
  C := FindTool('websrv');
  If C = '' Then
  Begin
    ShowMsg(Acc('WEBSRV.EXE est introuvable (ni dans le PATH, ni dans C:\). Indiquez son ') +
            Acc('chemin dans Outils, Options.'), 'Serveur Web', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  N := 0;
  For K := 1 To Length(C) Do Begin ArgBuf[N] := Ord(C[K]); Inc(N); End;
  ArgBuf[N] := 0; ArgBuf[N + 1] := 0; ArgBuf[N + 2] := 0;
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(C));
  If Rc <> 0 Then
    ShowMsg(Acc('Impossible de lancer ') + C + ' (erreur ' + IStr(Rc) + ').', PRODUCT, MB_OK Or MB_ERROR)
  Else
  Begin
    StatusMsg := Acc('Console du Serveur Web ouverte : ') + C;
    RedrawStatus;
  End;
End;

{ Executer dans une fenetre OS/2 : CMD.EXE /K websrv /PSP script requete
  (l'invite reste ouverte a la fin du script) }
Procedure RunInWindow;
Var W, K : LongInt; P, D, R, A : String;
Begin
  W := ScriptWin;
  If W < 0 Then
  Begin
    ShowMsg(Acc('Aucun script PHP ouvert (Fichier, Ouvrir ou Nouveau).'), Acc('Ex^ecuter'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Not SaveForRun(W, CM_RUNWIN) Then Exit;
  P := FindTool('websrv');
  If P = '' Then
  Begin
    ShowMsg(Acc('WEBSRV.EXE introuvable. Indiquez son chemin dans Outils, Options.'), PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  RunPlace(Wins[W].FileName, D, R);
  A := '/K ' + QuoteArg(P) + ' /PSP ' + R;
  { CMD.EXE /K perd les guillemets (ParamStr) : & de la requete ecrit ^& }
  If RunArgs <> '' Then
  Begin
    A := A + ' ';
    For K := 1 To Length(RunArgs) Do
      If RunArgs[K] = '&' Then A := A + '^&' Else A := A + RunArgs[K];
  End;
  If WinProgram(CmdPath, A, D, 'PHP ' + NameOf(Wins[W].FileName)) Then
  Begin
    StatusMsg := Acc('Script lanc^e dans une fen^xtre OS/2 : ') + NameOf(Wins[W].FileName);
    RedrawStatus;
  End;
End;

{ F1 : aide sur le mot sous le curseur (fonction PHP), sinon aide de
  l'EDI }
Procedure WordHelp;
Var W : LongInt; S : String;
Begin
  W := ActEdit;
  S := '';
  If W >= 0 Then S := LowStr(WordAt(W, False));
  If FuncHelpHas(S) Then
  Begin
    StatusMsg := Acc('Aide de la fonction ') + S;
    ShowTextWin(Acc('Fonctions du PHP du Serveur Web'), HLP_FUNCS, S);
  End
  Else
  Begin
    ShowTextWin(Acc('Aide de PHP Developer'), HLP_IDE, '');
    If S <> '' Then
    Begin
      StatusMsg := Acc('Pas de rubrique pour "') + S + Acc('" : voir Aide, Fonctions du PHP du Serveur Web.');
      RedrawStatus;
    End;
  End;
  Redraw;
End;

{ choix courant d'une liste (-1 : aucun) }
Function ListSel(W, N : LongInt) : LongInt;
Begin
  ListSel := -1;
  If WinOpen(W) And (Wins[W].CY >= 0) And (Wins[W].CY < N) Then ListSel := Wins[W].CY;
End;

Procedure Command(Id : LongInt);
Var W, I, K : LongInt; S : String;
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
  Case Id Of
    { Fichier }
    CM_NEW : If NewDoc >= 0 Then Redraw;
    CM_OPEN : OpenFileDlg(DM_OPEN);
    CM_SAMPLES :
      Begin
        If IsDir('C:\PHP') Then
        Begin
          DlgDir := 'C:\PHP\';
          FirstOpen := False;
          OpenFileDlg(DM_OPEN);
        End
        Else ShowMsg(Acc('Le dossier des exemples C:\PHP n''existe pas (composant Developer Kit non install^e ?).'), PRODUCT,
                     MB_OK Or MB_INFORMATION);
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
        If ProjDir = '' Then StatusMsg := Acc('Aucun dossier : Fichier, Ouvrir un dossier.');
        Redraw;
      End;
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
    { Dossier ouvert }
    CM_POPEN : OpenFileDlg(DM_DIR);
    CM_PCLOSE : ProjClose;
    CM_GITDL : ShowGitDlg;
    CM_PREFRESH, CM_TREEREF :
      If ProjDir = '' Then
        ShowMsg(Acc('Aucun dossier ouvert : Fichier, Ouvrir un dossier.'), PRODUCT, MB_OK Or MB_INFORMATION)
      Else
      Begin
        ProjReload(False);
        StatusMsg := Acc('Dossier actualis^e : ') + ProjDir;
        Redraw;
      End;
    { Executer }
    CM_RUNFILE, CM_PREVIEW : RunFileCmd(Id);
    CM_RUNARGS :
      Begin
        W := ScriptWin;
        If W < 0 Then RunFileCmd(CM_RUNFILE)
        Else OpenInput(DM_ARGS, Acc('Requ^xte du script'), Acc('Requ^xte de ') + NameOf(Wins[W].FileName) +
                       ' ($_GET, vide : aucune), puis F5 :', RunArgs);
      End;
    CM_RUNWIN : RunInWindow;
    CM_EVAL : OpenInput(DM_EVAL, Acc('^Evaluer une ligne de PHP'), Acc('Code PHP (sans <?php) :'), EvalLast);
    CM_STOP : RunStop;
    { Outils }
    CM_WSTATUS : If RunTool('websrv', '/STATUS', WorkDir, RK_INFO) Then ;
    CM_WAUDIT : If RunTool('websrv', '/AUDIT', WorkDir, RK_INFO) Then ;
    CM_WCONSOLE : WebConsole;
    CM_CMDWIN : CmdWindow;
    CM_PHPVER : RunEval('echo "PHP ", phpversion(), " (", php_sapi_name(), ", ", PHP_OS, ")", PHP_EOL;');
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
    CM_WORDHELP : WordHelp;
    CM_HELP : ShowTextWin(Acc('Aide de PHP Developer'), HLP_IDE, '');
    CM_LANG : ShowTextWin(Acc('Rappel du langage PHP'), HLP_LANG, '');
    CM_FUNCS : ShowTextWin(Acc('Fonctions du PHP du Serveur Web'), HLP_FUNCS, '');
    CM_TPLHELP : ShowTextWin(Acc('Rappel de Smarty et de Twig'), HLP_TPL, '');
    CM_KEYS : ShowTextWin(Acc('Raccourcis clavier'), HLP_KEYS, '');
    CM_ABOUT : ShowAbout;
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
        StatusMsg := Acc('Aucune position de fichier ("at fichier line N") sur cette ligne.');
        RedrawStatus;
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
    If ((C = Ord('D')) Or (C = Ord('Z'))) And RunBusy Then
    Begin
      { fin de l'entree : Ctrl+Z puis Entree, comme sous CMD (le noyau
        rend 0 octet a ReadFile) ; Ctrl+D comme sous bash }
      InPut(#26#13);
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
    If (Vk = VK_F1) And Ct Then Begin Command(CM_HELP); Exit; End;
    If Vk = VK_F1 Then Begin Command(CM_WORDHELP); Exit; End;
    If (Vk = VK_F1 + 1) And Not Al Then Begin Command(CM_SAVE); Exit; End;
    If (Vk = VK_F1 + 2) And Sh Then Begin Command(CM_CASCADE); Exit; End;
    If (Vk = VK_F1 + 2) And Not Al Then Begin Command(CM_FINDNEXT); Exit; End;
    If (Vk = VK_F1 + 3) And Ct Then Begin Command(CM_CLOSE); Exit; End;
    If (Vk = VK_F1 + 3) And Sh Then Begin Command(CM_TILE); Exit; End;
    If (Vk = VK_F1 + 4) And Ct Then Begin Command(CM_PREVIEW); Exit; End;
    If (Vk = VK_F1 + 4) And Sh Then Begin Command(CM_STOP); Exit; End;
    If (Vk = VK_F1 + 4) And Not Al Then Begin Command(CM_RUNFILE); Exit; End;
    If (Vk = VK_F1 + 5) And Not Al Then Begin Command(CM_NEXT); Exit; End;
    If (Vk = VK_F1 + 7) And Sh Then Begin OutNextLoc(-1); Exit; End;
    If (Vk = VK_F1 + 7) And Not Al Then Begin OutNextLoc(1); Exit; End;
    If (Vk = VK_F1 + 8) And Not Al Then Begin Command(CM_RUNFILE); Exit; End;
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
        'E' : Begin Command(CM_EVAL); Exit; End;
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
        If (DlgFr = 0) And (OptFr = 0) And (FindFr = 0) And (AboutFr = 0) And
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

{ classes des caracteres d'une ligne coloree : . texte, k mot reserve,
  f fonction, s chaine, e sequence \x, n nombre, c commentaire, $
  variable, C constante, h heredoc, p balise <?php ?>, t balise HTML,
  a attribut, q valeur d'attribut, & entite, T balise de gabarit,
  | filtre }
Function ColClass(S : String; Lg, St : LongInt; Var EndSt : LongInt) : String;
Const ClsCh : String[17] = '.kfsenc$Chptaq&T|';
Var K : LongInt; R : String;
Begin
  LexLang := Lg;
  EndSt := LexLine(S, St, True);
  R := '';
  For K := 1 To Length(S) Do
    If Col[K] < NTK Then R := R + ClsCh[Col[K] + 1] Else R := R + '?';
  ColClass := R;
End;

Procedure TCol(S : String; Lg, St : LongInt; Exp : String; ExpSt : LongInt);
Var R : String; E : LongInt;
Begin
  R := ColClass(S, Lg, St, E);
  TCheck('couleur [' + S + ']', (R = Exp) And ((E And 15) = ExpSt), 'obtenu ' + R + ' etat ' + IStr(E) +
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
Var W, E : LongInt; S : String; Lost : Boolean;
Begin
  TNb := 0; TBad := 0;
  Log('PHPDEV /TEST - ' + PRODUCT + ' ' + VERSION);
  { 1. coloration syntaxique : PHP, HTML, Smarty, Twig }
  HereN := 0;
  TCol('<?php', LG_PHP, ST_HTML, 'ppppp', ST_PHP);
  TCol('$x = 42; // note', LG_PHP, ST_PHP, '$$...nn..ccccccc', ST_PHP);
  TCol('echo "a $b\n";', LG_PHP, ST_PHP, 'kkkk.sss$$ees.', ST_PHP);
  TCol('echo ''a $b'';', LG_PHP, ST_PHP, 'kkkk.ssssss.', ST_PHP);
  TCol('# diese', LG_PHP, ST_PHP, 'ccccccc', ST_PHP);
  TCol('/* bloc', LG_PHP, ST_PHP, 'ccccccc', ST_PBCMT);
  TCol(' suite */ $y = 0x1F + 1.5e3;', LG_PHP, ST_PBCMT, 'ccccccccc.$$...nnnn...nnnnn.', ST_PHP);
  TCol('if (isset($_GET[''nom''])) { $n = strtoupper($s); }', LG_PHP, ST_PHP, 'kk..kkkkk.$$$$$.sssss......$$...ffffffffff.$$....', ST_PHP);
  TCol('function f(array $a): int { return count($a); }', LG_PHP, ST_PHP, 'kkkkkkkk.f.kkkkk.$$.........kkkkkk.fffff.$$....', ST_PHP);
  TCol('$t = <<<FIN', LG_PHP, ST_PHP, '$$...hhhhhh', ST_HERE);
  TCol('$o->prop = PHP_EOL . null;', LG_PHP, ST_PHP, '$$.........CCCCCCC...CCCC.', ST_PHP);
  TCol('$s = "debut', LG_PHP, ST_PHP, '$$...ssssss', ST_PDQ);
  TCol('fin";', LG_PHP, ST_PDQ, 'ssss.', ST_PHP);
  TCol('?>', LG_PHP, ST_PHP, 'pp', ST_HTML);
  TCol('<p class="x">Texte &amp; <b><?= $v ?></b></p>', LG_PHP, ST_HTML, 'tt.aaaaa.qqqt......&&&&&.tttppp.$$.pptttttttt', ST_HTML);
  TCol('<!-- c1', LG_PHP, ST_HTML, 'ccccccc', ST_HCMT);
  TCol('c2 -->', LG_PHP, ST_HCMT, 'cccccc', ST_HTML);
  TCol('<script>var a = ''x''; // js', LG_PHP, ST_HTML, 'ttttttttkkk.....sss..ccccc', ST_SCRIPT);
  TCol('</script>', LG_PHP, ST_SCRIPT, 'ttttttttt', ST_HTML);
  TCol('<style>body { color: red; }</style>', LG_PHP, ST_HTML, 'ttttttt.......aaaaa........tttttttt', ST_HTML);
  TCol('<a href="<?= $u ?>">l</a>', LG_PHP, ST_HTML, 'tt.aaaa.qppp.$$.ppqt.tttt', ST_HTML);
  TCol('{* commentaire *}', LG_SMARTY, ST_HTML, 'ccccccccccccccccc', ST_HTML);
  TCol('<h1>{$titre|escape:''html''}</h1>', LG_SMARTY, ST_HTML, 'ttttT$$$$$$|||||||.ssssssTttttt', ST_HTML);
  TCol('{if $a eq 1}{foreach $l as $i}<li>{$i.nom}</li>{/foreach}{/if}', LG_SMARTY, ST_HTML, 'Tkk.$$.kk.nTTkkkkkkk.$$.kk.$$TttttT$$....TtttttTTkkkkkkkTTTkkT', ST_HTML);
  TCol('{* multi', LG_SMARTY, ST_HTML, 'cccccccc', ST_SMCMT);
  TCol('ligne *}<b>', LG_SMARTY, ST_SMCMT, 'ccccccccttt', ST_HTML);
  TCol('<a href="{$url}">x</a>', LG_SMARTY, ST_HTML, 'tt.aaaa.qT$$$$Tqt.tttt', ST_HTML);
  TCol('{literal}function(){ x }{/literal}', LG_SMARTY, ST_HTML, 'TkkkkkkkT...............TkkkkkkkkT', ST_HTML);
  TCol('{include file="pied.tpl" annee=2026}', LG_SMARTY, ST_HTML, 'Tkkkkkkk.aaaa.ssssssssss.aaaaa.nnnnT', ST_HTML);
  TCol('{# c #}<p>{{ titre|e }}</p>', LG_TWIG, ST_HTML, 'ccccccctttTT.$$$$$||.TTtttt', ST_HTML);
  TCol('{% for a in articles %}{{ a.url }}{% endfor %}', LG_TWIG, ST_HTML, 'TT.kkk.$.kk.$$$$$$$$.TTTT.$.....TTTT.kkkkkk.TT', ST_HTML);
  TCol('{% if x is not empty %}', LG_TWIG, ST_HTML, 'TT.kk.$.kk.kkk.kkkkk.TT', ST_HTML);
  TCol('{# multi', LG_TWIG, ST_HTML, 'cccccccc', ST_TWCMT);
  TCol('ligne #}', LG_TWIG, ST_TWCMT, 'cccccccc', ST_HTML);
  TCol('{{ loop.index is odd ? ''a'' : ''b'' }}', LG_TWIG, ST_HTML, 'TT.$$$$.......kk.kkk...sss...sss.TT', ST_HTML);
  TCol('{% include ''pied.twig'' with {''annee'': 2026} %}', LG_TWIG, ST_HTML, 'TT.kkkkkkk.sssssssssss.kkkk..sssssss..nnnn..TT', ST_HTML);
  S := ColClass('Bonjour $nom', LG_PHP, ST_HERE Or (HereIdx('IFIN') Shl 4), E);
  TCheck('corps du heredoc', ((E And 15) = ST_HERE) And (S = 'hhhhhhhh$$$$'), S + ' etat ' + IStr(E));
  S := ColClass('FIN;', LG_PHP, ST_HERE Or (HereIdx('IFIN') Shl 4), E);
  TCheck('fin du heredoc', (E And 15) = ST_PHP, S + ' etat ' + IStr(E));
  S := ColClass('$q = <<<''NOW''', LG_PHP, ST_PHP, E);
  TCheck('nowdoc annonce', ((E And 15) = ST_HERE) And (HereTab[(E Shr 4) And 15] = 'NNOW'), S + ' etat ' + IStr(E));
  S := ColClass('<?php $a = 1; ?> <b>', LG_HTML, ST_HTML, E);
  TCheck('PHP dans une page .html', (S = 'ppppp.$$...n..pp.ttt') And (E = ST_HTML), S + ' etat ' + IStr(E));
  S := ColClass('<script>', LG_PHP, ST_HTML, E);
  S := ColClass('var t = "<?= $x ?>";', LG_PHP, E, E);
  TCheck('PHP dans <script>', (E And 15) = ST_SCRIPT, S + ' etat ' + IStr(E));
  { 2. UTF-8 <-> CP850 }
  S := U8ToCp(Chr($C3) + Chr($A9) + 't' + Chr($C3) + Chr($A0), Lost);
  TCheck('UTF-8 -> CP850', (S = #130't'#133) And Not Lost, S);
  S := CpToU8(#130#138);
  TCheck('CP850 -> UTF-8', S = Chr($C3) + Chr($A9) + Chr($C3) + Chr($A8), IStr(Length(S)));
  { 3. positions de fichier (messages du PHP du Serveur Web) }
  LocFile := 'C:\PHP\BONJOUR.PHP';
  TLoc('*** erreur ligne 3 : division par z'#130'ro', 'C:\PHP\BONJOUR.PHP', 3, 0);
  TLoc('*** compilation : expression attendue au lieu de '';'' (ligne 5)', 'C:\PHP\BONJOUR.PHP', 5, 0);
  TLoc('*** compilation : fonction inconnue : f() (ligne 12)', 'C:\PHP\BONJOUR.PHP', 12, 0);
  TLoc('Warning: x in C:\PHP\A.PHP on line 12', 'C:\PHP\A.PHP', 12, 0);
  TLoc('C:\PHP\B.PHP:7: texte', 'C:\PHP\B.PHP', 7, 0);
  TLoc('aucune position ici', '', 0, 0);
  LocFile := '';
  TLoc('*** erreur ligne 3 : x', '', 0, 0);
  { 4. sortie : sequences ANSI, UTF-8, marque du code de sortie }
  OutClearAll;
  OutAttr := 0;
  TFeed('A' + #27 + '[31mB' + #27 + '[0m' + #13#10);
  TCheck('ANSI : texte', (OutN >= 1) And (OutText(0) = 'AB'), OutText(0));
  TFeed('caf' + Chr($C3) + Chr($A9) + #13#10);
  TCheck('UTF-8 dans la sortie', (OutN >= 2) And (OutText(1) = 'caf'#130), OutText(1));
  OutClearAll;
  RunBusy := True; RunRow0 := 0; RunGotExit := False; RunExit := 0; RunDir := '';
  TFeed('bonjour' + #13#10 + EXITMARK + '3]]' + #13#10);
  RunBusy := False;
  TCheck('code de sortie lu', RunGotExit And (RunExit = 3), IStr(RunExit));
  TCheck('marque retiree', (OutText(0) = 'bonjour') And ((OutN < 2) Or (OutText(1) = '')),
         IStr(OutN) + ' [' + OutText(1) + ']');
  OutClearAll;
  { 5. edition : retrait automatique, annuler, commenter }
  W := NewFilledDoc(64);
  If W >= 0 Then
  Begin
    Wins[W].Lang := LG_PHP;
    UndoOff := True;
    If DocIns(W, 0, 'if ($a) {') Then ;
    If DocIns(W, 1, '}') Then ;
    UndoOff := False;
    Wins[W].Modified := False;
    UndoMarkSaved(W);
    Wins[W].CY := 0; Wins[W].CX := 9;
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
    TCheck('commenter (HTML)', GetLine(W, 0) = '<!-- if ($a) { -->', GetLine(W, 0));
    UndoBegin(W, False);
    CommentBlock(W, False);
    TCheck('decommenter', GetLine(W, 0) = 'if ($a) {', GetLine(W, 0));
    Wins[W].Lang := LG_SMARTY;
    UndoBegin(W, False);
    CommentBlock(W, True);
    TCheck('commenter (Smarty)', GetLine(W, 0) = '{* if ($a) { *}', GetLine(W, 0));
    UndoBegin(W, False);
    CommentBlock(W, False);
    TCheck('decommenter (Smarty)', GetLine(W, 0) = 'if ($a) {', GetLine(W, 0));
    CloseWinNow(W);
  End;
  { 6. ligne de commande de WEBSRV, langages, aide }
  TCheck('guillemets d''un argument', (QuoteArg('C:\MES DOCS\a.php') = '"C:\MES DOCS\a.php"') And
         (QuoteArg('a.php') = 'a.php'), '');
  TCheck('guillemets d''une requete', QuoteArg('a=1&b=2') = '"a=1&b=2"', QuoteArg('a=1&b=2'));
  TCheck('aide F1 (strlen)', FuncHelpHas('strlen') And Not FuncHelpHas('xyz'), '');
  TCheck('langage selon l''extension', (LangOf('A.PHP') = LG_PHP) And (LangOf('B.TPL') = LG_SMARTY) And
         (LangOf('C.twig') = LG_TWIG) And (LangOf('D.HTM') = LG_HTML) And (LangOf('LISEZ.TXT') = LG_TEXT), '');
  { 7. Telecharger un projet : liste (OS2.INI simule), ligne de GIT.EXE }
  TIniN := 0;
  GpN := 0;
  GpLoad;
  TCheck('projets : liste par defaut', (GpN = 1) And (GpName[1] = 'Corail-DarkSlateBlue') And
         (GpUrl[1] = 'https://github.com/gladir/Corail-DarkSlateBlue') And
         (GpDir[1] = 'C:\SOURCE\Corail-DarkSlateBlue'), IStr(GpN) + ' ' + GpName[1] + ' ' + GpDir[1]);
  Inc(GpN);
  GpName[GpN] := 'Essai'; GpUrl[GpN] := 'http://10.0.2.2:8000/essai.git'; GpDir[GpN] := 'D:\DEPOTS\Essai';
  GpSave;
  GpN := 0;
  GpLoad;
  TCheck('projets : ecrits puis relus', (GpN = 2) And (GpName[2] = 'Essai') And
         (GpUrl[2] = 'http://10.0.2.2:8000/essai.git') And (GpDir[2] = 'D:\DEPOTS\Essai') And
         (GpName[1] = 'Corail-DarkSlateBlue'), IStr(GpN));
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
  TCheck('projets : nom d''apres l''adresse', (GpRepoName('https://github.com/gladir/Corail-DarkSlateBlue') =
         'Corail-DarkSlateBlue') And (GpRepoName('http://h/x/depot.git/') = 'depot'), GpRepoName('http://h/x/depot.git/'));
  TCheck('projets : dossier par defaut', GpDefDir('Abc') = 'C:\SOURCE\Abc', GpDefDir('Abc'));
  TCheck('projets : noms permis', GpValidName('Corail-DarkSlateBlue') And Not GpValidName('a/b') And
         Not GpValidName('') And Not GpValidName('x:y'), '');
  S := GitArgs(GP_DEFURL, 'C:\SOURCE\Corail-DarkSlateBlue', False);
  TCheck('git clone : ligne de commande', S = 'clone https://github.com/gladir/Corail-DarkSlateBlue ' +
         'C:\SOURCE\Corail-DarkSlateBlue', S);
  S := GitArgs(GP_DEFURL, 'C:\MES PROJETS\Corail', True);
  TCheck('git pull : ligne de commande', S = '-C "C:\MES PROJETS\Corail" pull', S);
  TCheck('projets : chemin sans \ final', (NoSlash('C:\SOURCE\') = 'C:\SOURCE') And (NoSlash('C:\') = 'C:\'), '');
  GpLoad;
  TIniN := 0;
  Log('');
  Log('PHPDEV /TEST : ' + IStr(TNb) + ' essais, ' + IStr(TBad) + ' echec(s)');
  If TBad = 0 Then Log('PHPDEV /TEST : TOUT VA BIEN') Else Log('PHPDEV /TEST : ECHECS');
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
  OutWin := -1; TreeWin := -1;
  Drag := DG_NONE; DragWin := -1;
  PendCmd := 0; CloseCmd := CM_CLOSE;
  RunBusy := False; PtyH := -1; RunKind := RK_NONE; RunSerial := 0;
  RingMem := 0; ThrTid := 0; ThrPty := -1; ThrDone := 0;
  RHead := 0; RTail := 0; InHead := 0; InTail := 0;
  RunState := Acc('Pr^et'); RunDone := False; RunDir := ''; RunCmd := ''; RunLabel := '';
  ShowTool := True; ShowStatus := True; ShowLines := True;
  TbHot := -1; TbSaved := ''; FirstOpen := True;
  Frame := 0; Client := 0; MenuHw := 0; CtxMenu := 0;
  ProjDir := ''; TrN := 0;
  InTxt := ''; InHN := 0; InHPos := 0; ShieldOk := False; UndoOff := False; MatchW := -1;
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
  TabSz := 4; UseTabs := False; Theme := 0; SaveBeforeRun := True; ClearOnRun := False; BoldFont := False;
  RunArgs := ''; RunDirOpt := ''; WebFixed := ''; EvalLast := ''; LocFile := ''; HereN := 0;
  For K := 0 To MAXWIN - 1 Do PrvTitle[K] := '';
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
  GpLoad;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('PHPDEV'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PDINPUT'), LongInt(@InputProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PDOPEN'), LongInt(@OpenProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PDLIST'), LongInt(@ListProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PDFIND'), LongInt(@FindProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PDOPTS'), LongInt(@OptProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PDABOUT'), LongInt(@AboutProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PDGIT'), LongInt(@GpProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PDGITED'), LongInt(@GeProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('PHPDEV'), Z2(PRODUCT), 0, 0, 0, LongInt(@Client));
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
    { sans fichier : les exemples (C:\PHP) dans la boite Ouvrir }
    If IsDir('C:\PHP') Then
    Begin
      DlgDir := 'C:\PHP\';
      FirstOpen := False;
      If DirWritable('C:\PHP\') Then
      Begin
        WorkDir := 'C:\PHP\';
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
  OutLine(PRODUCT + ' ' + VERSION + Acc(' - EDI PHP d''OS2-Zero. F5 ou Ctrl+F9 : ex^ecuter'), OA_GRAY);
  OutLine(Acc('par le PHP du Serveur Web ; Ctrl+F5 : r^esultat HTML ; F1 : aide.'), OA_GRAY);
  If FindTool('websrv') = '' Then
  Begin
    OutLine(Acc('Attention : WEBSRV.EXE introuvable (PATH, ') + ExeDir + Acc(', C:\). Outils, Options pour indiquer son chemin.'), OA_RED);
    StatusMsg := Acc('Attention : WEBSRV.EXE introuvable (Outils, Options)');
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
  If RunBusy Then
  Begin
    ThrPty := -1;
    If PtyH >= 0 Then Dummy := KSes(28, PtyH, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
