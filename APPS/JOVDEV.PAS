{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: JOVDEV - Jovial Developer, environnement de developpement Jovial 73 (compilateur JOVIALC).
}

Program JOVDEV;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\JOVDEV.PAS   (produit JOVDEV.EXE)

  Jovial Developer est l'environnement de developpement (EDI) du langage
  Jovial 73 (MIL-STD-1589C) pour le Presentation Manager d'OS2-Zero
  (dossier Developer Kit). Il reprend la charpente de PL/1 Developer
  (APPS/PL1DEV.PAS), elle-meme tiree de Modula-2 Developer
  (APPS/M2DEV.PAS), d'Ada Developer (APPS/ADADEV.PAS) et de Zero C#
  Developer (APPS/CSDEV.PAS) : editeur a fenetres multiples (MDI)
  dessinees dans la fenetre principale, fenetre Messages, boite de
  progression, lancement asynchrone du compilateur et execution du
  programme produit dans une session OS/2 en fenetre. Tout le code de
  l'EDI est dans ce fichier ; seul le compilateur est un programme a part.

  Le compilateur : C:\JOVIALC.EXE (JOVIALC.PAS a la racine du depot,
  demande 386, tire des compilateurs Jovial JOVIAL86 et JOVCW32 du depot
  DEV-COOLS), ou JOVIALC.EXE dans le repertoire de l'EDI, dans un
  repertoire du PATH, ou le chemin choisi dans les Options. L'EDI ne lance
  AUCUN autre programme pour compiler. L'interface avec JOVIALC est fixee
  par un contrat :
    JOVIALC [options] programme.jov [autres sources .jov .j73 ...]
      /T:OS2 (defaut, executable LX), /T:WIN (PE Win32), /T:DOS (MZ 8086)
      /O:sortie.exe   /I:rep1;rep2 (repertoires des COMPOOL)   /NOLOGO
      /SYNTAX (verification seule)   /ERRLIMIT:n   /FULLPATHS   /NOWARN
      /NOCHECKS   /STACK:octets   /M2   /MAP   /V   /TIME
      /PRG (progression dans \SHAREMEM\ZJOVC.PRG)
  - plusieurs sources donnes sont lies ensemble : le premier contient le
    programme principal (PROGRAM nom ; ou MODULE nom ; du dialecte de
    DEV-COOLS), les autres des procedures externes (DEF PROC, declarees
    REF PROC dans le programme) ; les COMPOOL (.CPL) ne sont jamais donnes :
    JOVIALC les lit lui-meme a la directive !COMPOOL 'NOM' (repertoire du
    source, puis /I:) ;
  - code de sortie : 0 reussi, 1 erreurs de compilation, 2 erreur de la
    ligne de commande (usage) ; tout autre code est signale tel quel ;
  - sortie standard (redirigee par l'EDI vers JOVDEVOU.TXT) : une ligne
    par diagnostic, "C:\JOVIAL\BONJOUR.JOV(12,5): erreur: ; attendu" (ou
    "avertissement:"), "JOVIALC: erreur: ..." sans position,
    "JOVLIB(l,c): erreur: ..." pour la bibliotheque integree, puis le
    bilan "Compilation reussie|echouee : n erreur(s), m avertissement(s)" ;
    les lignes que l'EDI ne reconnait pas sont montrees telles quelles ;
  - progression : memoire partagee \SHAREMEM\ZJOVC.PRG (4096 octets), meme
    disposition que \SHAREMEM\ZM2C.PRG de MODULA2C : signature (+0,
    ecrite par l'EDI puis par JOVIALC ; toute valeur non nulle est
    admise), etape 0..8 (+4), ligne (+8), total (+12), pourcentage (+16),
    erreurs (+20), avertissements (+24), fichier n (+28) sur m (+32),
    compteur de mises a jour (+36), nom du fichier en cours (+40, ASCIIZ).
  Si JOVIALC.EXE est introuvable, la fenetre Messages le dit (sans boite
  bloquante ni plantage) et indique ou le placer.

  Pas de gel (exigence premiere) : les programmes PM ne sont pas preemptes
  et le bureau entier attend un programme PM qui boucle. L'EDI ne fait donc
  jamais d'attente : JOVIALC est lance par DosExecPgm en mode asynchrone
  (EXEC_ASYNCRESULT), puis une minuterie de 100 ms (CompilePoll) demande
  DosWaitChild(DCWA_PROCESS, DCWW_NOWAIT) et lit la progression. La boite
  Compilation est une fenetre ordinaire (non modale) : on peut deplacer la
  souris, utiliser le bureau et les autres programmes. Elle n'est
  redessinee que quand le compteur de JOVIALC change (ou deux fois par
  seconde pour le temps ecoule) ; l'editeur n'est jamais redessine par la
  minuterie. Annuler (ou Echap) tue JOVIALC par DosKillProcess et la
  minuterie recolte sa fin, toujours sans attente. Une boite de message
  ouverte (WinMessageBox) suspend le traitement de la minuterie (InModal).

  Fenetres : les fenetres d'edition sont dessinees par l'EDI dans sa zone
  client (MDI a la facon d'OS/2 : barre de titre aux couleurs du systeme,
  case de fermeture et d'agrandissement, bords et coin de
  redimensionnement, barres de defilement). Une seule fenetre PM a
  redessiner, pas de fenetres de cadre imbriquees, le clavier ne change
  pas de proprietaire ; Cascade, Mosaique, liste des fenetres (menu
  Fenetre) et F6 passent d'un fichier a l'autre.

  Editeur : lignes de 250 caracteres au plus rangees dans un bloc
  DosAllocMem qui double quand il est plein, index de lignes, defilement
  horizontal et vertical, selection a la souris et au clavier
  (Maj+fleches), presse-papiers de PM, annuler et retablir sur plusieurs
  niveaux (journal des modifications de lignes par fenetre, voir
  UndoBegin), tabulations converties en 2 espaces (retrait des exemples
  Jovial), numeros de ligne, ligne:colonne et Insertion/Refrappe dans la
  ligne d'etat, "*" dans le titre d'un fichier modifie, demande
  d'enregistrer a la fermeture.

  Retrait automatique du Jovial (JovGroups, JovOpens, JovHangs) :
  Entree apres une ligne qui ouvre un bloc (BEGIN, plus de BEGIN que de
  END sur la ligne) : un niveau de plus ; une ligne qui commence par END
  est ramenee au retrait de son ouverture quand on tape Entree (le mot
  seul sur sa ligne recule des qu'il est acheve, voir TypeChar) ; une
  instruction de controle qui laisse son instruction a la ligne suivante
  (IF c ; WHILE c ; FOR v : a BY p WHILE c ; CASE x ; ELSE seul) donne un
  niveau pour cette seule ligne, et la ligne suivante revient au retrait
  du IF (ELSE s'y aligne).

  Coloration du Jovial 73 (LexLine) ; la casse ne compte pas : mots
  reserves (START, TERM, PROGRAM, PROC, DEF, REF, ITEM, TABLE, BLOCK,
  TYPE, BEGIN, END, IF, ELSE, WHILE, FOR, BY, THEN, CASE, DEFAULT,
  FALLTHRU, GOTO, RETURN, EXIT, STOP, ABORT, STATUS, CONSTANT, STATIC,
  PARALLEL, LIKE, POS, REP, OVERLAY, COMPOOL, DEFINE, INLINE, INSTANCE,
  LABEL, NULL, REC, RENT, AND, OR, NOT, XOR, EQV, MOD, et le dialecte de
  DEV-COOLS : MODULE, PROCEDURE, FUNCTION, CALL, DO, TO, UNTIL, STEP) en
  bleu fonce ; fonctions predefinies (ABS, SGN, SHIFTL, SHIFTR, BIT,
  BYTE, BITSIZE, BYTESIZE, WORDSIZE, LOC, NEXT, FIRST, LAST, LBOUND,
  UBOUND, NWSDEN, SQRT, SIN...) et entrees-sorties (OUTPUT, INPUT, PRINT)
  en cyan fonce ; lettres de type d'un item (S, U, F, A, B, C, P apres un
  nom d'item : ITEM N S 15) en brun ; chaines '...' (apostrophe doublee)
  en brun rouge ; nombres (12, 1.5E3) et litteraux de bits (4B'FF') en
  rose ; directives !COMPOOL, !LIST... en brun ; commentaires " ... "
  (sur plusieurs lignes) et % ... % (fermes par % ou par la fin de la
  ligne) en vert : l'etat du lexeur au debut d'une ligne (dans un
  commentaire " ouvert ou non) est garde dans le bloc du document
  (StateAt) ; le texte d'un DEFINE nom "texte" (un " apres DEFINE nom ou
  DEFINE nom(a, b)) n'est pas un commentaire : il prend la couleur des
  chaines. Apres une compilation, les lignes en erreur sont marquees
  (numero sur fond rouge, avertissement sur fond jaune fonce, colonne
  soulignee).

  Navigation (F12, Recherche) : liste des procedures du fichier (Ctrl+L :
  PROGRAM, PROC, DEF PROC, REF PROC, PROCEDURE et FUNCTION du dialecte de
  DEV-COOLS) ; aller a la definition de la procedure sous le curseur dans
  le fichier, dans les autres fichiers ouverts puis dans les sources du
  repertoire (a defaut de procedure : la declaration DEFINE, TYPE, TABLE,
  BLOCK ou ITEM du nom, par exemple une constante d'un COMPOOL) ; sur une
  ligne !COMPOOL 'NOM', F12 ouvre le COMPOOL (NOM.CPL,
  NOM.JOV, NOM.CMP ou NOM.J73 cherche dans le repertoire du source, puis
  dans les repertoires /I:, comme le fait JOVIALC).

  Compilation : JOVIALC compile le source qui contient le programme
  principal et les sources de procedures externes qu'on lui donne, lies
  ensemble. Compiler (F9) prend donc le programme principal (celui du
  projet, sinon le fichier actif s'il contient PROGRAM ou MODULE, sinon le
  dernier programme principal ouvert) puis les autres sources Jovial
  ouverts qui n'ont que des procedures externes (ceux du projet s'il y en
  a un) ; les COMPOOL ne sont jamais donnes. Sans programme principal, le
  fichier actif est verifie (/SYNTAX). Compiler tout enchaine plusieurs
  appels de JOVIALC (sans gel : chaque fin d'appel lance le suivant) :
  verification de chaque source de procedures, puis compilation de chaque
  programme principal ; les messages s'ajoutent dans la fenetre Messages.
  Un projet .JVP (texte : Cible=, Sortie=, Principal=, Fichier=...) nomme
  le programme principal et les fichiers du programme. Executer (Ctrl+F9)
  compile si un fichier a change depuis la derniere compilation, puis
  lance le programme dans une nouvelle session OS/2 en fenetre ; pour la
  pause de fin, CMD.EXE lance JOVRUN.CMD (programme puis PAUSE). Les
  cibles Windows (PE) et DOS (MZ) se lancent aussi : le noyau lie un PE
  Win32 a ses exportations et execute un MZ en machine virtuelle DOS.

  Reglages : JOVDEV.INI a cote de l'executable (ou dans le repertoire de
  travail si ce repertoire est en lecture seule) : fichiers recents, cible,
  repertoires /I:, options, affichage, position de la fenetre. Lance sans
  fichier, Jovial Developer se place dans C:\JOVIAL (exemples du CD) s'il
  existe ; Fichier, Exemples en donne la liste (premiere ligne de
  commentaire de chacun).

  Menus (a la facon d'OS/2) : Fichier, Edition, Recherche, Projet,
  Compiler, Executer, Outils, Fenetre, Aide. L'aide comprend un resume du
  langage Jovial 73 (items, tables, STATUS, instructions, procedures,
  COMPOOL, DEFINE), les fonctions predefinies et les entrees-sorties
  OUTPUT / INPUT de JOVIALC, en fenetres de lecture ou l'on cherche avec
  Ctrl+F.

  Touches : F1 aide, F2/Ctrl+S enregistrer, Ctrl+O ouvrir, Ctrl+N nouveau,
  Alt+F3 fermer, F6 fenetre suivante, F3 rechercher le suivant, Ctrl+F
  rechercher, Ctrl+H remplacer, Ctrl+G aller a la ligne, Ctrl+Z annuler,
  Ctrl+Y retablir, Ctrl+K commenter (% ... %), Ctrl+U decommenter,
  Tab/Maj+Tab indenter/desindenter la selection, Ctrl+B parenthese
  correspondante, Ctrl+L procedures du fichier, F12 definition ou
  COMPOOL, F9 compiler, Maj+F9 verifier la syntaxe, Ctrl+F9 executer,
  Echap arreter la compilation, F8/Maj+F8 erreur suivante/precedente,
  Alt+X quitter.

  Sources UTF-8 (methode de C++ Developer, demande 381) : voir RawUnits,
  LoadFile et SaveFile ; l'editeur montre un source UTF-8 en page 850 et
  l'enregistre sans perte (lignes non modifiees recopiees octet par
  octet, debut et fin communs d'une ligne modifiee gardes tels quels,
  perte annoncee avant d'enregistrer). L'encodage est dans la ligne
  d'etat ; menu Fichier, Encodage : UTF-8, UTF-8 avec BOM, page 850,
  Rouvrir en UTF-8, Rouvrir en page 850.

  Parametres : JOVDEV [fichier.jov | fichier.j73 | fichier.cpl |
  projet.jvp ...] ; JOVDEV /TEST : essais internes sans fenetre
  (coloration d'un texte de reference, lignes de diagnostic de JOVIALC,
  ligne de commande de JOVIALC, annuler/retablir, retrait automatique,
  procedures d'un source, COMPOOL ; sources UTF-8 : detection,
  conversion, fichiers UTF-8, UTF-8 avec BOM et page 850 ouverts puis
  enregistres a l'identique, lignes modifiees, perte annoncee, 2000
  lignes), resultats sur la sortie standard et sur COM1. }

Uses Dos;

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITMENU = $0033;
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

  PRODUCT = 'Jovial Developer';
  VERSION = '1.0';

  { --- commandes (menus, barre d'outils, touches) --- }
  CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_SAVEAS = 104; CM_SAVEALL = 105;
  CM_CLOSE = 106; CM_EXIT = 107;
  CM_TPLMENU = 110; CM_TPL0 = 111;     { 111..119 : modeles }
  CM_EXAMPLES = 130;                   { Fichier, Exemples }
  CM_RECMENU = 120; CM_REC0 = 121;     { 121..128 : fichiers recents ; 129 : (aucun) }
  CM_RECNONE = 129;
  CM_UNDO = 201; CM_REDO = 202; CM_CUT = 203; CM_COPY = 204; CM_PASTE = 205; CM_CLEAR = 206;
  CM_SELALL = 207; CM_FIND = 208; CM_FINDNEXT = 209; CM_REPLACE = 210; CM_GOTO = 211;
  CM_COMMENT = 212; CM_UNCOMMENT = 213; CM_INDENT = 214; CM_UNINDENT = 215; CM_MATCH = 216;
  CM_PROCS = 217;                      { Recherche, Procedures du fichier (Ctrl+L) }
  CM_VMSG = 301; CM_VTOOL = 302; CM_VSTATUS = 303; CM_VLINES = 304;
  CM_TOS2 = 401; CM_TWIN = 402; CM_TDOS = 403; CM_OPTIONS = 404; CM_PARAMS = 405;
  CM_PNEW = 406; CM_POPEN = 407; CM_PADD = 408; CM_PREMOVE = 409; CM_PFILES = 410; CM_PCLOSE = 411;
  CM_COMPILE = 501; CM_SYNTAX = 502; CM_RUN = 503; CM_COMPALL = 504; CM_STOP = 505;
  CM_NEXTERR = 506; CM_PREVERR = 507; CM_INFO = 508;
  CM_CASCADE = 601; CM_TILE = 602; CM_NEXT = 603; CM_WINLIST = 604; CM_CLOSEALL = 605;
  CM_WIN0 = 610;                       { 610..625 : fenetres ouvertes (menu Fenetre) }
  CM_HELP = 701; CM_HELPOPT = 702; CM_LIBS = 703; CM_LANG = 704; CM_KEYS = 705; CM_ABOUT = 706;
  CM_ATTRS = 707; CM_PRAGMAS = 708;
  { propres a Jovial Developer }
  CM_GODEF = 220; CM_KWCASE = 221; CM_INCOPEN = 222; CM_PAUSE = 230; CM_PMAIN = 413;

  { Fichier, Encodage (sources UTF-8 dans l'editeur, comme C++ Developer) }
  CM_ENCMENU = 142; CM_ENCUTF8 = 143; CM_ENCBOM = 144; CM_ENC850 = 145;
  CM_REOPENU8 = 146; CM_REOPEN850 = 147;
  { dialogues }
  DM_SAVEAS = 1; DM_GOTO = 3; DM_PARAMS = 4; DM_OPEN = 5; DM_POPEN = 6; DM_PNEW = 7;
  DM_WINLIST = 8; DM_PFILES = 9;
  ID_DOK = 1; ID_DCANCEL = 2; ID_DEF = 20; ID_DLIST = 21;

  { --- limites et dimensions --- }
  MAXWIN = 16;                         { fenetres (sources, Messages, aide) }
  MAXLEN = 250;                        { longueur d'une ligne de source }
  SLOT = 256;                          { octets par ligne dans le bloc d'un document }
  { encodage d'un source (comme C++ Developer, demande 381) : page 850
    (defaut d'un nouveau document), UTF-8, UTF-8 avec BOM (EF BB BF) }
  EN_850 = 0; EN_UTF8 = 1; EN_BOM = 2;
  { fin d'une ligne d'origine : aucune (derniere ligne), LF, CR LF, CR }
  OE_NONE = 0; OE_LF = 1; OE_CRLF = 2; OE_CR = 3;
  ORGSZ = 12;                          { origine d'une case : decalage, longueur+fin, pertes }
  MAXUN = 600;                         { unites (caracteres) d'une ligne d'origine analysees }
  MAXMSG = 400;                        { lignes de la fenetre Messages }
  MAXMF = 32;                          { fichiers cites par les messages }
  MAXPF = 32;                          { fichiers d'un projet ou d'une compilation }
  MAXREC = 8;                          { fichiers recents }
  UNDOSZ = 131072;                     { journal Annuler d'une fenetre }
  REDOSZ = 65536;                      { journal Retablir d'une fenetre }
  CHW = 8; CHH = 16;                   { cellule de la police du systeme }
  BRD = 3;                             { bordure des fenetres d'edition }
  TTLH = 20;                           { barre de titre }
  SBW = 16;                            { barres de defilement }
  STATH = 22;                          { barre d'etat }
  TBH = 28;                            { barre d'outils }
  GUTC = 6;                            { colonnes des numeros de ligne }
  TABSZ = 2;                           { tabulation : espaces (retrait des exemples Jovial) }
  WK_EDIT = 1; WK_MSG = 2;
  DG_NONE = 0; DG_MOVE = 1; DG_SIZE = 2; DG_VTHUMB = 3; DG_HTHUMB = 4; DG_SEL = 5;

  { etat du lexeur au debut d'une ligne : 0 hors commentaire, 1 dans un
    commentaire " ... " ouvert aux lignes precedentes, 2 dans le texte
    d'un DEFINE nom " ... " ouvert aux lignes precedentes (les
    commentaires du Jovial ne s'imbriquent pas ; % ... % s'arrete a la
    fin de la ligne) }
  ST_NORMAL = 0; ST_CMT = 1; ST_DEF = 2;
  MAXDEPTH = 2;
  { couleurs de la coloration (lisibles sur fond blanc en 16 couleurs) }
  C_TEXT = CLR_BLACK; C_KW = CLR_DARKBLUE; C_TYPE = CLR_DARKCYAN; C_STR = CLR_DARKRED;
  C_ESC = CLR_DARKPINK; C_NUM = CLR_DARKPINK; C_CMT = CLR_DARKGREEN; C_ATTR = CLR_BROWN;
  C_PRAG = CLR_BROWN;
  { genres des messages }
  MK_INFO = 0; MK_ERR = 1; MK_WARN = 2; MK_OK = 3; MK_FAIL = 4;
  { travaux de JOVIALC }
  RK_NONE = 0; RK_COMPILE = 1; RK_SYNTAX = 2;
  { cibles }
  TG_OS2 = 0; TG_WIN = 1; TG_DOS = 2;
  PRG_SIG = $50564A5A;                 { signature 'ZJVP' ecrite par l'EDI dans ZJOVC.PRG }
  { genres de sources Jovial (ModKindOf) : programme principal (PROGRAM
    nom ; ou MODULE nom ; du dialecte de DEV-COOLS), procedures externes
    seulement (DEF PROC), COMPOOL (START COMPOOL nom ; fichier .CPL) }
  MD_NONE = 0; MD_PROGRAM = 1; MD_SUBS = 2; MD_INC = 3;

  { mots reserves du Jovial 73 (MIL-STD-1589C) acceptes par JOVIALC, et
    ceux du dialecte de DEV-COOLS (MODULE, PROCEDURE, FUNCTION, CALL, DO,
    TO, UNTIL, STEP, GO, relations EQ NQ LS LQ GR GQ) ; la casse ne
    compte pas ; chaque chaine fait au plus 255 caracteres }
  KW1 = ' ABORT AND BEGIN BLOCK BY CASE COMPOOL CONSTANT DEF DEFAULT DEFINE ELSE END EQV EXIT ' +
        'FALLTHRU FALSE FOR GOTO IF ITEM LABEL LIKE MOD NOT NULL OR OVERLAY PARALLEL POS PROC ';
  KW2 = ' PROGRAM REC REF RENT REP RETURN START STATIC STATUS STOP TABLE TERM THEN TRUE TYPE ' +
        'WHILE XOR INLINE INSTANCE ';
  KW3 = ' MODULE PROCEDURE FUNCTION CALL DO TO UNTIL STEP GO EQ NQ LS LQ GR GQ ';
  KW4 = ' ';
  KW5 = ' ';
  { fonctions predefinies du MIL-STD-1589C (ABS, BIT, BYTE, SHIFTL... :
    mots reserves de la norme), fonctions de JOVLIB et entrees-sorties de
    JOVIALC (OUTPUT, INPUT, PRINT) }
  SI1 = ' ABS BIT BITSIZE BYTE BYTESIZE FIRST LAST LBOUND LOC NENT NEXT NWSDEN SGN SHIFTL ' +
        'SHIFTR UBOUND WORDSIZE ';
  SI2 = ' MIN MAX SQRT SIN COS TAN ATAN ASIN ACOS EXP LN LOG LOG10 ATAN2 FLOOR CEIL ROUND TRUNC ' +
        'FLOAT RANDOM CLOCK ARCCOS ARCSIN ARCTAN CEILING ';
  SI3 = ' OUTPUT INPUT PRINT INEOF ';
  SI4 = ' ';
  { lettres de type d'un item (S entier signe, U non signe, F flottant, A
    virgule fixe, B bits, C caracteres, P pointeur ; I entier du dialecte
    de DEV-COOLS) : colorees apres un nom d'item, ")" ou "(*" }
  TYPELET = 'SUFABCPI';

Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;
  TWin = Record
    Used : Boolean;
    Kind : LongInt;                    { WK_EDIT ou WK_MSG }
    X, Y, W, H : LongInt;              { position dans la zone de travail (haut gauche) }
    Max : Boolean;
    FileName : String;                 { '' : sans nom }
    Untitled : LongInt;                { numero de SANSNOMn.JOV }
    Modified : Boolean;
    ReadOnly : Boolean;                { aide, bibliotheques : lecture seule }
    NLines, Cap : LongInt;             { lignes, capacite du bloc }
    Mem : LongInt;                     { bloc : lignes (SLOT octets), index, pile libre, etats }
    IdxOfs, FreeOfs, StOfs : LongInt;
    FreeCnt : LongInt;
    StValid : LongInt;                 { etats de coloration valides pour les lignes 0..StValid-1 }
    CX, CY : LongInt;                  { curseur : colonne et ligne (0 = premiere) }
    TopL, LeftC : LongInt;             { defilement }
    SelOn : Boolean;
    SAX, SAY : LongInt;                { ancre de la selection }
    Num : LongInt;                     { numero affiche dans le titre }
    ShownMod : Boolean;                { etat Modifie dessine dans le titre }
    Caption : String[60];              { titre d'une fenetre sans fichier (aide...) }
    { annuler / retablir : journaux (voir UndoBegin) }
    UMem, ULen, RMem, RLen : LongInt;
    UCurGrp : LongInt;                 { groupe en cours (action de l'utilisateur) }
    UTypeLine : LongInt;               { frappe en cours sur cette ligne (-1 : aucune) }
    UBroken : Boolean;                 { groupe trop gros : non enregistre }
    SavedGrp : LongInt;                { groupe au sommet du journal a l'enregistrement }
    { encodage et fichier d'origine (sources UTF-8, voir LoadFile) }
    Enc : LongInt;                     { EN_850, EN_UTF8, EN_BOM : encodage a l'enregistrement }
    OrgUtf : Boolean;                  { les lignes d'origine sont lues comme de l'UTF-8 }
    Eol : LongInt;                     { fin de ligne des nouvelles lignes (0 : CR LF) }
    NoFinalEol : Boolean;              { pas de fin de ligne apres la derniere ligne }
    RawMem, RawLen : LongInt;          { octets du fichier tels quels (0 : aucun) }
    OrgOfs : LongInt;                  { origines des cases dans le bloc }
    LosMem, LosN, LosTot : LongInt;    { lignes d'origine a perte (voir LosBuild) }
  End;

Var
  Hab, Hmq, Frame, Client, MenuHw, CtxMenu, Dummy : LongInt;
  CW, CH : LongInt;                    { zone client }
  Wins : Array[0..MAXWIN - 1] Of TWin;
  ZOrd : Array[0..MAXWIN - 1] Of LongInt;  { ordre d'empilement : ZOrd[NZ-1] = active }
  NZ : LongInt;
  MsgWin : LongInt;                    { fenetre Messages (-1) }
  MsgText : Array[0..MAXMSG - 1] Of String;
  MsgLine, MsgCol, MsgFile : Array[0..MAXMSG - 1] Of LongInt;
  MsgKind : Array[0..MAXMSG - 1] Of Byte;
  MsgCount, MsgSel : LongInt;
  MsgFiles : Array[0..MAXMF - 1] Of String;   { chemins complets cites par JOVIALC }
  NMsgFiles : LongInt;
  InsMode : Boolean;
  Target : LongInt;                    { TG_OS2, TG_WIN, TG_DOS }
  RunParams : String;
  FindText, ReplText : String;
  FindCase, FindWord : Boolean;
  UntitledSeq, WinSeq : LongInt;
  StatusMsg, ShownTitle : String;
  ShowTool, ShowStatus, ShowLines : Boolean;
  { glisser de la souris }
  Drag, DragWin, DragDX, DragDY : LongInt;
  { repertoires }
  ExeDir, WorkDir, IniPath, StartDir : String;
  { options du compilateur }
  OptPause : Boolean;                  { pause a la fin de l'execution }
  OptErrLim : LongInt;                 { /ERRLIMIT:n }
  OptInc, OptOut, OptExtra : String;   { /I: (separes par ;), /O:, autres options }
  { fichiers recents }
  Recent : Array[1..MAXREC] Of String;
  { projet }
  ProjName, ProjOut, ProjMain : String;
  ProjF : Array[1..MAXPF] Of String;
  ProjN : LongInt;
  { dialogue courant (non modal) }
  DlgFr, DlgCl, DlgEf, DlgLb, DlgMode : LongInt;
  PendCmd : LongInt;                   { commande a reprendre apres Enregistrer sous }
  CloseCmd : LongInt;                  { fermeture en cours : CM_CLOSE, CM_CLOSEALL ou CM_EXIT }
  DlgPrompt, DlgDir : String;
  { boites Information, A propos, Compilation, Options, Rechercher }
  InfoFr, AboutFr, CompFr, CompCl, CompPrevAct, OptFr, OptCl, FindFr, FindCl : LongInt;
  FindRepl : Boolean;
  PrgMem : LongInt;                    { \SHAREMEM\ZJOVC.PRG }
  CompLastCnt, CompLastPaint : LongInt;
  InModal : LongInt;                   { boite de message ouverte : minuterie suspendue }
  EditSeq : LongInt;                   { incremente a chaque modification d'un texte }
  NameZ, NameZ2, TxtBuf, FailBuf : Array[0..1023] Of Byte;
  ArgBuf : Array[0..4095] Of Byte;
  ArgLen, ArgStart0 : LongInt;
  MenuT : Array[0..8191] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ClipBuf : Array[0..32767] Of Byte;
  TestMode : Boolean;

{ --- PMWIN.DLL, PMGPI.DLL, PMVIOP.DLL, DOSCALLS.DLL --- }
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
Function WinInitShield(Hab, Hmq : LongInt) : LongInt; External 'PMVIOP' Name 'WININITSHIELD';
Function WinCreateConsole(Own, PTitle, Fl, PH : LongInt) : LongInt; External 'PMVIOP' Name 'WINCREATECONSOLE';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function SetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function DosWaitChild(Action, Option, PRes, PPid, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosKillProcess(Action, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocSharedMem(PPb, PName, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Flag : LongInt) : LongInt; External 'DOSCALLS';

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
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function NameOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  NameOf := Copy(S, K + 1, 255);
End;

Function ChangeExt(S, E : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then S := Copy(S, 1, K - 1);
  ChangeExt := S + E;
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

{ chemin complet (lecteur et repertoire courants) }
Function FullPath(S : String) : String;
Begin
  If S = '' Then FullPath := ''
  Else FullPath := UpStr(FExpand(S));
End;

{ chemin relatif au repertoire D si le fichier y est, sinon complet }
Function RelTo(S, D : String) : String;
Begin
  If (D <> '') And (UpStr(DirOf(S)) = UpStr(D)) Then RelTo := NameOf(S) Else RelTo := S;
End;

{ le repertoire D (avec \ final) accepte-t-il un nouveau fichier ? }
Function DirWritable(D : String) : Boolean;
Var F : Text; R : LongInt;
Begin
  Assign(F, D + 'JOVDEV.$$$');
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

{ boites de message : la minuterie de compilation est suspendue tant
  qu'une boite modale est ouverte (InModal) }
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
{ Documents : lignes dans un bloc DosAllocMem                           }
{ ==================================================================== }
{ Bloc d'un document de capacite C : C lignes de SLOT octets (chaines
  Pascal), puis l'index (C LongInt : ligne -> numero de case), la pile
  des cases libres (C LongInt) et l'etat du lexeur au debut de chaque
  ligne (C octets). Inserer ou supprimer une ligne deplace seulement
  l'index. Sources UTF-8 : puis l'origine de chaque case (ORGSZ octets :
  decalage de la ligne dans le fichier d'origine RawMem ou -1, longueur
  plus fin de ligne OE_* dans les 4 bits du haut, nombre de caracteres
  a perte), voir LoadFile et SaveFile. }

Function BlockSize(C : LongInt) : LongInt;
Begin
  BlockSize := C * SLOT + C * 4 + C * 4 + C + C * ORGSZ;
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
  Wins[W].OrgOfs := Wins[W].StOfs + Wins[W].Cap;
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

{ --- marques des messages : une ligne inseree ou supprimee dans un
  fichier decale les lignes des messages qui le concernent --- }
Function FileIdx(N : String) : LongInt;
Var K : LongInt;
Begin
  FileIdx := -1;
  If N = '' Then Exit;
  For K := 0 To NMsgFiles - 1 Do
    If MsgFiles[K] = N Then
    Begin
      FileIdx := K;
      Exit;
    End;
End;

Procedure MsgShift(W, I, D : LongInt);
Var F, K : LongInt;
Begin
  If (MsgCount = 0) Or (Wins[W].FileName = '') Then Exit;
  F := FileIdx(Wins[W].FileName);
  If F < 0 Then Exit;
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
  If Wins[W].RawMem <> 0 Then Dummy := DosFreeMem(Wins[W].RawMem);
  If Wins[W].LosMem <> 0 Then Dummy := DosFreeMem(Wins[W].LosMem);
  Wins[W].RawMem := 0; Wins[W].RawLen := 0;
  Wins[W].LosMem := 0; Wins[W].LosN := 0; Wins[W].LosTot := 0;
  Wins[W].Mem := 0;
  Wins[W].Cap := 0;
  Wins[W].NLines := 0;
  UndoFree(W);
End;

{ doubler la capacite }
Function DocGrow(W : LongInt) : Boolean;
Var NC, NM, K, OldCap, OldMem, OldIdx, OldSt, OldOrg : LongInt;
Begin
  DocGrow := False;
  OldCap := Wins[W].Cap;
  NC := OldCap * 2;
  NM := AllocBlock(BlockSize(NC));
  If NM = 0 Then Exit;
  OldMem := Wins[W].Mem;
  OldIdx := OldMem + Wins[W].IdxOfs;
  OldSt := OldMem + Wins[W].StOfs;
  OldOrg := OldMem + Wins[W].OrgOfs;
  MemMove(OldMem, NM, OldCap * SLOT);
  Wins[W].Mem := NM;
  Wins[W].Cap := NC;
  SetLayout(W);
  MemMove(OldIdx, NM + Wins[W].IdxOfs, OldCap * 4);
  MemMove(OldSt, NM + Wins[W].StOfs, OldCap);
  MemMove(OldOrg, NM + Wins[W].OrgOfs, OldCap * ORGSZ);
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
  { ligne nouvelle : sans origine dans le fichier (sources UTF-8) }
  WrL(Wins[W].Mem + Wins[W].OrgOfs + Sl * ORGSZ, -1);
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
{ Coloration syntaxique du Jovial 73                                    }
{ ==================================================================== }
{ LexLine analyse la ligne S qui commence dans l'etat St (ST_CMT : dans
  un commentaire " ... " ouvert aux lignes precedentes ; ST_DEF : dans le
  texte d'un DEFINE) et rend l'etat a la fin de la ligne ; avec Paint, la
  couleur de chaque caractere est mise dans Col. Le meme code sert au
  calcul des etats de debut de ligne (StateAt) et au dessin. Comme le
  lexeur de JOVIALC (partie J1) : " ouvre un commentaire ferme par le "
  suivant (sur plusieurs lignes), sauf apres DEFINE nom ou DEFINE nom(a,
  b) ou il ouvre le texte de la macro (le guillemet double "" y compte
  pour un) ; % ouvre un commentaire ferme par % ou par la fin de la
  ligne ; les chaines '...' (apostrophe doublee) s'arretent a la fin de
  la ligne ; les identificateurs peuvent contenir $, _ et l'apostrophe
  entre deux lettres (ALT'RATE) ; nB'...' est un litteral de bits. La
  casse ne compte pas : BEGIN, Begin et begin sont le meme mot. Une
  directive !COMPOOL, !LIST... est en brun jusqu'au ";". Une lettre de
  type (S, U, F, A, B, C, P) apres un nom d'item, une ")" ou "(*" est en
  brun (ITEM N S 15 ; PROC F(X) S 31 ; (* F *)(N)). }

Var
  Col : Array[0..257] Of LongInt;      { couleurs des caracteres de la ligne analysee }
  LexPaint : Boolean;

Procedure SetC(A, B, C : LongInt);
Var K : LongInt;
Begin
  If Not LexPaint Then Exit;
  If A < 1 Then A := 1;
  If B > 256 Then B := 256;
  For K := A To B Do Col[K] := C;
End;

Function LowStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LowStr := S;
End;

{ mot reserve du Jovial (mot en majuscules) ? }
Function IsJovKw(Const Wd : String) : Boolean;
Var T : String;
Begin
  T := ' ' + Wd + ' ';
  IsJovKw := (Pos(T, KW1) > 0) Or (Pos(T, KW2) > 0) Or (Pos(T, KW3) > 0) Or (Pos(T, KW4) > 0) Or
             (Pos(T, KW5) > 0);
End;

{ fonction predefinie ou entree-sortie (mot en majuscules) ? }
Function IsJovBi(Const Wd : String) : Boolean;
Var T : String;
Begin
  T := ' ' + Wd + ' ';
  IsJovBi := (Pos(T, SI1) > 0) Or (Pos(T, SI2) > 0) Or (Pos(T, SI3) > 0) Or (Pos(T, SI4) > 0);
End;

Function WordColor(Const Wd : String) : LongInt;
Var U : String;
Begin
  U := UpStr(Wd);
  If IsJovKw(U) Then WordColor := C_KW
  Else If IsJovBi(U) Then WordColor := C_TYPE
  Else WordColor := C_TEXT;
End;

{ caractere d'un identificateur du Jovial (lettres, chiffres, $ _) }
Function JovIdCh(C : Char) : Boolean;
Begin
  JovIdCh := IsIdCh(C) Or (C = '$');
End;

{ fin de l'identificateur qui commence en K (l'apostrophe entre deux
  lettres en fait partie : ALT'RATE) ; rend l'indice qui suit }
Function IdentEnd(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  While J <= N Do
  Begin
    If JovIdCh(S[J]) Then Inc(J)
    Else If (S[J] = '''') And (J > K) And IsLetter(S[J - 1]) And (J < N) And IsLetter(S[J + 1]) And
            (J + 1 < N) And JovIdCh(S[J + 2]) Then Inc(J)
    Else Break;
  End;
  IdentEnd := J;
End;

{ nombre en K : 1000, 3.14, .5, 1.0E-3, litteral de bits 1B'1010',
  3B'777', 4B'FF' ; rend l'indice qui suit }
Function LexNumber(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  If IsDigit(S[K]) And (K + 2 <= N) And (UpCase(S[K + 1]) = 'B') And (S[K + 2] = '''') Then
  Begin
    J := K + 3;
    While (J <= N) And (S[J] <> '''') Do Inc(J);
    If J > N Then J := N;
    SetC(K, J, C_NUM);
    LexNumber := J + 1;
    Exit;
  End;
  While (J <= N) And IsDigit(S[J]) Do Inc(J);
  If (J < N) And (S[J] = '.') And IsDigit(S[J + 1]) Then
  Begin
    Inc(J);
    While (J <= N) And IsDigit(S[J]) Do Inc(J);
  End;
  If (J < N) And ((S[J] = 'E') Or (S[J] = 'e')) And
     (IsDigit(S[J + 1]) Or (((S[J + 1] = '+') Or (S[J + 1] = '-')) And (J + 1 < N) And IsDigit(S[J + 2]))) Then
  Begin
    Inc(J);
    If (S[J] = '+') Or (S[J] = '-') Then Inc(J);
    While (J <= N) And IsDigit(S[J]) Do Inc(J);
  End;
  SetC(K, J - 1, C_NUM);
  LexNumber := J;
End;

{ chaine '...' en K (l'apostrophe doublee compte pour une) ; rend
  l'indice qui suit }
Function LexString(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K + 1;
  While J <= N Do
  Begin
    If S[J] = '''' Then
    Begin
      If (J < N) And (S[J + 1] = '''') Then J := J + 2
      Else Break;
    End
    Else Inc(J);
  End;
  If J > N Then J := N;
  SetC(K, J, C_STR);
  LexString := J + 1;
End;

{ texte d'un DEFINE en K (K : premier caractere apres le " d'ouverture,
  ou debut de ligne) jusqu'au " qui le ferme ("" : un guillemet dans le
  texte) ; Closed : le texte est ferme sur la ligne ; rend l'indice qui
  suit }
Function LexDefText(Const S : String; K : LongInt; Var Closed : Boolean) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  Closed := False;
  While J <= N Do
  Begin
    If S[J] = '"' Then
    Begin
      If (J < N) And (S[J + 1] = '"') Then J := J + 2
      Else
      Begin
        Closed := True;
        Break;
      End;
    End
    Else Inc(J);
  End;
  If J > N Then J := N;
  SetC(K, J, C_STR);
  LexDefText := J + 1;
End;

Function LexLine(Const S : String; St : LongInt; Paint : Boolean) : LongInt;
Var K, N, J, D, DefSt, PrevK : LongInt; Ch : Char; Wd : String; Cl : Boolean;
Begin
  LexPaint := Paint;
  N := Length(S);
  If Paint Then For K := 1 To N Do Col[K] := C_TEXT;
  D := St;
  If (D < 0) Or (D > MAXDEPTH) Then D := 0;
  { DefSt : 1 apres DEFINE, 2 apres DEFINE nom, 3 dans ses parametres,
    4 apres la ")" des parametres ; PrevK : genre du jeton precedent
    (0 autre, 1 identificateur, 2 ")" ou "(*", 3 mot reserve) }
  DefSt := 0; PrevK := 0;
  K := 1;
  While K <= N Do
  Begin
    Ch := S[K];
    If D = ST_CMT Then
    Begin
      { dans un commentaire : le " suivant le ferme }
      J := K;
      While (J <= N) And (S[J] <> '"') Do Inc(J);
      If J > N Then J := N Else D := ST_NORMAL;
      SetC(K, J, C_CMT);
      K := J + 1;
      Continue;
    End;
    If D = ST_DEF Then
    Begin
      K := LexDefText(S, K, Cl);
      If Cl Then D := ST_NORMAL;
      Continue;
    End;
    If Ch = '"' Then
    Begin
      If (DefSt = 2) Or (DefSt = 4) Then
      Begin
        { texte d'un DEFINE }
        SetC(K, K, C_STR);
        K := LexDefText(S, K + 1, Cl);
        If Not Cl Then D := ST_DEF;
      End
      Else
      Begin
        SetC(K, K, C_CMT);
        D := ST_CMT;
        Inc(K);
      End;
      DefSt := 0; PrevK := 0;
      Continue;
    End;
    If Ch = '%' Then
    Begin
      { commentaire % ... % (ou jusqu'a la fin de la ligne) }
      J := K + 1;
      While (J <= N) And (S[J] <> '%') Do Inc(J);
      If J > N Then J := N;
      SetC(K, J, C_CMT);
      K := J + 1;
      Continue;
    End;
    If (Ch = '!') And (K < N) And IsLetter(S[K + 1]) Then
    Begin
      { directive : jusqu'au ";" ou a un commentaire }
      J := K + 1;
      While (J <= N) And (S[J] <> ';') And (S[J] <> '"') And (S[J] <> '%') Do Inc(J);
      If J > N Then J := N Else If S[J] <> ';' Then Dec(J);
      SetC(K, J, C_PRAG);
      K := J + 1;
      DefSt := 0; PrevK := 0;
      Continue;
    End;
    If Ch = '''' Then
    Begin
      K := LexString(S, K);
      DefSt := 0; PrevK := 0;
      Continue;
    End;
    If IsDigit(Ch) Or ((Ch = '.') And (K < N) And IsDigit(S[K + 1])) Then
    Begin
      K := LexNumber(S, K);
      If DefSt <> 3 Then DefSt := 0;
      PrevK := 0;
      Continue;
    End;
    If IsLetter(Ch) Or (Ch = '_') Or (Ch = '$') Then
    Begin
      J := IdentEnd(S, K);
      Wd := UpStr(Copy(S, K, J - K));
      If (Length(Wd) = 1) And (Pos(Wd[1], TYPELET) > 0) And ((PrevK = 1) Or (PrevK = 2)) And
         Not ((J <= N) And ((S[J] = '(') Or (S[J] = '.'))) Then
      Begin
        SetC(K, J - 1, C_ATTR);
        PrevK := 0;
      End
      Else
      Begin
        SetC(K, J - 1, WordColor(Wd));
        If IsJovKw(Wd) Or IsJovBi(Wd) Then PrevK := 3 Else PrevK := 1;
      End;
      If Wd = 'DEFINE' Then DefSt := 1
      Else If DefSt = 1 Then DefSt := 2
      Else If DefSt <> 3 Then DefSt := 0;
      K := J;
      Continue;
    End;
    If Ch = '(' Then
    Begin
      If (K < N) And (S[K + 1] = '*') Then
      Begin
        PrevK := 2;
        DefSt := 0;
        K := K + 2;
        Continue;
      End;
      If DefSt = 2 Then DefSt := 3 Else DefSt := 0;
      PrevK := 0;
    End
    Else If Ch = ')' Then
    Begin
      If DefSt = 3 Then DefSt := 4 Else DefSt := 0;
      PrevK := 2;
    End
    Else If Ch = ',' Then
    Begin
      If DefSt <> 3 Then DefSt := 0;
      PrevK := 0;
    End
    Else If Ch <> ' ' Then
    Begin
      DefSt := 0;
      PrevK := 0;
    End;
    Inc(K);
  End;
  LexLine := D;
End;

{ etat du lexeur au debut de la ligne I de la fenetre W (cache dans le
  bloc du document, valide jusqu'a StValid) }
Function StateAt(W, I : LongInt) : LongInt;
Var K, St : LongInt;
Begin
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

{ couleurs de la ligne I de W dans Col }
Procedure ColorLine(W, I : LongInt);
Begin
  If Wins[W].Caption <> '' Then
  Begin
    { aide, reference : texte sans coloration du Jovial }
    LexPaint := True;
    SetC(1, LineLen(W, I), C_TEXT);
    Exit;
  End;
  Dummy := LexLine(GetLine(W, I), StateAt(W, I), True);
End;

{ ==================================================================== }
{ Dessin (coordonnees depuis le coin haut gauche de la zone client)     }
{ ==================================================================== }

{ haut et bas de la zone de travail (sous la barre d'outils, au-dessus
  de la barre d'etat) }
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
{ Fenetres : geometrie                                                  }
{ ==================================================================== }

Function TopWin : LongInt;
Begin
  If NZ > 0 Then TopWin := ZOrd[NZ - 1] Else TopWin := -1;
End;

{ fenetre d'edition active (-1 : aucune, ou la fenetre Messages est devant) }
Function ActEdit : LongInt;
Var W : LongInt;
Begin
  W := TopWin;
  If (W >= 0) And (Wins[W].Kind = WK_EDIT) Then ActEdit := W Else ActEdit := -1;
End;

{ fenetre d'edition la plus haute (meme si Messages est devant) }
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
  If Wins[W].Kind = WK_MSG Then ContentLines := MsgCount Else ContentLines := Wins[W].NLines;
End;

Function TargetName(T : LongInt) : String;
Begin
  Case T Of
    TG_WIN : TargetName := 'Windows (PE)';
    TG_DOS : TargetName := 'DOS (MZ)';
  Else
    TargetName := 'OS/2 (LX)';
  End;
End;

Function TargetOpt(T : LongInt) : String;
Begin
  Case T Of
    TG_WIN : TargetOpt := 'WIN';
    TG_DOS : TargetOpt := 'DOS';
  Else
    TargetOpt := 'OS2';
  End;
End;

Function MsgCounts(Var E, Wn : LongInt) : LongInt;
Var K : LongInt;
Begin
  E := 0; Wn := 0;
  For K := 0 To MsgCount - 1 Do
    If MsgKind[K] = MK_ERR Then Inc(E) Else If MsgKind[K] = MK_WARN Then Inc(Wn);
  MsgCounts := E + Wn;
End;

{ nom affiche d'une fenetre, sans la marque de modification }
Function DocTitle(W : LongInt) : String;
Var T : String; E, Wn : LongInt;
Begin
  If Wins[W].Kind = WK_MSG Then
  Begin
    T := 'Messages';
    If MsgCounts(E, Wn) > 0 Then T := T + ' - ' + IStr(E) + ' erreur(s), ' + IStr(Wn) + ' avertissement(s)';
  End
  Else If Wins[W].Caption <> '' Then T := Wins[W].Caption
  Else If Wins[W].FileName = '' Then T := 'SANSNOM' + IStr(Wins[W].Untitled) + '.JOV'
  Else T := Wins[W].FileName;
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
  HasSel := (W >= 0) And Wins[W].SelOn And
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
{ Parentheses correspondantes (au curseur)                             }
{ ==================================================================== }

Var MatchW, MatchL1, MatchC1, MatchL2, MatchC2 : LongInt;

{ caractere de code (hors chaine et commentaire) en (L, C) ? Col doit
  contenir les couleurs de la ligne L }
Function CodeCh(Const S : String; C : LongInt) : Boolean;
Begin
  CodeCh := (C >= 1) And (C <= Length(S)) And (Col[C] = C_TEXT);
End;

{ chercher la parenthese, le crochet ou l'accolade qui correspond a celui qui est au curseur (ou
  juste avant) ; au plus 2000 lignes }
Procedure FindMatch(W : LongInt);
Var S, Op, Cl : String; L, C, D, Dir, N, K, Lim : LongInt; Ch, A, B : Char;
Begin
  MatchW := -1;
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Or HasSel(W) Then Exit;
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
{ Dessin des fenetres                                                   }
{ ==================================================================== }

Var PaintFIdx : LongInt;               { fichier de la fenetre peinte dans MsgFiles }

{ genre du message le plus grave qui vise la ligne I (1 = erreur, 2 =
  avertissement, 0 = aucun) et sa colonne }
Function LineMark(I : LongInt; Var C : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := 0; C := 0;
  If PaintFIdx >= 0 Then
    For K := 0 To MsgCount - 1 Do
      If (MsgFile[K] = PaintFIdx) And (MsgLine[K] = I + 1) Then
      Begin
        If MsgKind[K] = MK_ERR Then
        Begin
          If R <> 1 Then C := MsgCol[K];
          R := 1;
        End
        Else If (MsgKind[K] = MK_WARN) And (R = 0) Then
        Begin
          R := 2;
          C := MsgCol[K];
        End;
      End;
  LineMark := R;
End;

{ une ligne de texte de la fenetre d'edition W }
Procedure PaintLine(Hps, W, I, X1, Y, X2 : LongInt; Active : Boolean);
Var S, Run : String; K, C0, Fg, Bg, Fg0, Bg0, X, NC, Lc, G, Mk, MC, E : LongInt;
  Sel : Boolean;
Begin
  G := GutW(W);
  FillR(Hps, X1 + G, Y, X2, Y + CHH, CLR_WHITE);
  Mk := 0; MC := 0;
  If I < Wins[W].NLines Then Mk := LineMark(I, MC);
  { numeros de ligne (erreur : fond rouge, avertissement : jaune fonce) }
  If G > 0 Then
  Begin
    Fg := CLR_DARKGRAY; Bg := CLR_PALEGRAY;
    If Mk = 1 Then Begin Fg := CLR_WHITE; Bg := CLR_RED; End
    Else If Mk = 2 Then Begin Fg := CLR_BLACK; Bg := CLR_BROWN; End;
    FillR(Hps, X1, Y, X1 + G, Y + CHH, Bg);
    If I < Wins[W].NLines Then
    Begin
      S := IStr(I + 1);
      TextAt(Hps, X1 + G - CHW - Length(S) * CHW, Y, X1 + G, S, Fg, Bg);
    End;
  End
  Else If Mk > 0 Then
  Begin
    If Mk = 1 Then FillR(Hps, X1, Y, X1 + 3, Y + CHH, CLR_RED) Else FillR(Hps, X1, Y, X1 + 3, Y + CHH, CLR_BROWN);
  End;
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
        Fg := Col[K]; Bg := CLR_WHITE;
        If (MatchW = W) And (((I = MatchL1) And (K - 1 = MatchC1)) Or ((I = MatchL2) And (K - 1 = MatchC2))) Then
          Bg := CLR_PALEGRAY;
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
  { colonne du diagnostic soulignee (jusqu'a la fin du mot) }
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
      If Mk = 1 Then C0 := CLR_RED Else C0 := CLR_BROWN;
      DrawLn(Hps, K, Y + CHH - 2, X - 1, Y + CHH - 2, C0);
      DrawLn(Hps, K, Y + CHH - 1, X - 1, Y + CHH - 1, C0);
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

Function MsgColor(K : LongInt) : LongInt;
Begin
  Case MsgKind[K] Of
    MK_ERR, MK_FAIL : MsgColor := CLR_RED;
    MK_WARN : MsgColor := CLR_BROWN;
    MK_OK : MsgColor := CLR_DARKGREEN;
  Else
    MsgColor := CLR_BLACK;
  End;
End;

Procedure PaintText(Hps, W : LongInt; Active : Boolean);
Var X1, Y1, X2, Y2, R, K, I, Fg, Bg : LongInt; S : String;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  R := (Y2 - Y1 + CHH - 1) Div CHH;
  If Wins[W].Kind = WK_MSG Then
  Begin
    For K := 0 To R - 1 Do
    Begin
      I := Wins[W].TopL + K;
      Bg := CLR_WHITE;
      If I < MsgCount Then Fg := MsgColor(I) Else Fg := CLR_BLACK;
      If (I < MsgCount) And (I = MsgSel) Then
      Begin
        If Active Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
        Else Bg := CLR_PALEGRAY;
      End;
      FillR(Hps, X1, Y1 + K * CHH, X2, MinI(Y2, Y1 + (K + 1) * CHH), Bg);
      If I < MsgCount Then
      Begin
        S := Copy(MsgText[I], Wins[W].LeftC + 1, 255);
        TextAt(Hps, X1 + 4, Y1 + K * CHH, X2, S, Fg, Bg);
      End;
    End;
    Exit;
  End;
  PaintFIdx := FileIdx(Wins[W].FileName);
  If Active Then FindMatch(W) Else MatchW := -1;
  For K := 0 To R - 1 Do
  Begin
    If Y1 + (K + 1) * CHH > Y2 Then
    Begin
      FillR(Hps, X1, Y1 + K * CHH, X2, Y2, CLR_WHITE);
      Break;
    End;
    PaintLine(Hps, W, Wins[W].TopL + K, X1, Y1 + K * CHH, X2, Active);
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

Procedure PaintScrollBars(Hps, W : LongInt);
Var X1, Y1, X2, Y2, L, TP, TS : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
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
    ThumbOf(L, MAXLEN + 1, Cols(W), Wins[W].LeftC, TP, TS);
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
  If Wins[W].ReadOnly Then T := T + ' (lecture seule)';
  TextCenter(Hps, X + BRD + B + 6, Y + BRD, X + Wd - BRD - B - 6, Y + BRD + TTLH, T, Tf, Tb);
End;

Procedure PaintWin(Hps, W : LongInt; Active : Boolean);
Begin
  PaintFrame(Hps, W, Active);
  PaintText(Hps, W, Active);
  PaintScrollBars(Hps, W);
End;

{ ==================================================================== }
{ Barre d'outils : icones de 16 x 16 dessinees une fois dans une image  }
{ de 8 bits par point, recopiees par GpiDrawBits                        }
{ ==================================================================== }

Const
  NICON = 14;
  { boutons : commande (0 : separateur) et icone }
  NTB = 17;
  TbCmd : Array[0..NTB - 1] Of LongInt = (CM_NEW, CM_OPEN, CM_SAVE, 0, CM_CUT, CM_COPY, CM_PASTE, 0,
    CM_UNDO, CM_REDO, CM_FIND, CM_GODEF, 0, CM_COMPILE, CM_RUN, CM_STOP, CM_VMSG);
  TbIco : Array[0..NTB - 1] Of LongInt = (0, 1, 2, -1, 3, 4, 5, -1, 6, 7, 8, 13, -1, 9, 10, 11, 12);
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
    { 9 Compiler : Jovial (JV) }
    '................', '..bbb.b...b.kk..', '...b..b...bkkk..', '...b..b...b.kk..',
    '...b...b.b..kk..', 'b..b...b.b..kk..', 'b..b....b...kk..', '.bb.....b..kkkk.',
    '................', '................', '................', '.kkkkkkkkkkkkkk.',
    '.kGGGGGGGGkwwwk.', '.kGGGGGGGGkwwwk.', '.kkkkkkkkkkkkkk.', '................',
    { 10 Executer }
    '................', '....k...........', '....kk..........', '....kGk.........',
    '....kGGk........', '....kGGGk.......', '....kGGGGk......', '....kGGGGGk.....',
    '....kGGGGGGk....', '....kGGGGGk.....', '....kGGGGk......', '....kGGGk.......',
    '....kGGk........', '....kGk.........', '....kk..........', '....k...........',
    { 11 Arreter }
    '................', '................', '................', '...kkkkkkkkkk...',
    '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...',
    '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...',
    '...kkkkkkkkkk...', '................', '................', '................',
    { 12 Messages }
    '................', '.kkkkkkkkkkkkkk.', '.kbbbbbbbbbbbbk.', '.kwwwwwwwwwwwwk.',
    '.kwRwkkkkkkkkwk.', '.kwwwwwwwwwwwwk.', '.kwYwkkkkkkwwwk.', '.kwwwwwwwwwwwwk.',
    '.kwRwkkkkkkkkwk.', '.kwwwwwwwwwwwwk.', '.kwkwkkkkkwwwwk.', '.kwwwwwwwwwwwwk.',
    '.kkkkkkkkkkkkkk.', '................', '................', '................',
    { 13 Aller a la definition }
    '................', 'kkkkkk..........', 'kwwwwk..........', 'kwbbwk...b......',
    'kwwwwk...bb.....', 'kwbbwkbbbbbb....', 'kwwwwk...bb.....', 'kkkkkk...b......',
    '..........kkkkkk', '......b...kwwwwk', '.....bb...kwRRwk', '....bbbbbbkwwwwk',
    '.....bb...kwRRwk', '......b...kwwwwk', '..........kkkkkk', '................');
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

Var CompBusy : Boolean;                { compilation en cours (voir CompileStart) }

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
    CM_NEW : TbHint := 'Nouveau programme Jovial (Ctrl+N)';
    CM_OPEN : TbHint := 'Ouvrir un fichier (Ctrl+O)';
    CM_SAVE : TbHint := 'Enregistrer (F2)';
    CM_CUT : TbHint := Acc('Couper la s^election (Ctrl+X)');
    CM_COPY : TbHint := Acc('Copier la s^election (Ctrl+C)');
    CM_PASTE : TbHint := 'Coller (Ctrl+V)';
    CM_UNDO : TbHint := 'Annuler (Ctrl+Z)';
    CM_REDO : TbHint := Acc('R^etablir (Ctrl+Y)');
    CM_FIND : TbHint := 'Rechercher (Ctrl+F)';
    CM_GODEF : TbHint := Acc('Aller ^a la d^efinition (F12)');
    CM_COMPILE : TbHint := 'Compiler (F9)';
    CM_RUN : TbHint := Acc('Ex^ecuter (Ctrl+F9)');
    CM_STOP : TbHint := Acc('Arr^xter la compilation (^Echap)');
    CM_VMSG : TbHint := Acc('Fen^xtre Messages');
  Else
    TbHint := '';
  End;
End;

Procedure PaintToolbar(Hps : LongInt);
Var K, X, I : LongInt;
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
    If (TbCmd[K] = CM_STOP) And Not CompBusy Then
      FillR(Hps, X + 9, 10, X + 15, 3 + TbBtnH - 7, CLR_DARKGRAY)
    Else DrawIcon(Hps, I, X + 4, 6);
  End;
  { cible a droite de la barre }
  If CW > TbX(NTB) + 24 * CHW Then
    TextAt(Hps, CW - 4 - 22 * CHW, 6, CW - 4, 'Cible : ' + TargetName(Target), CLR_DARKBLUE, CLR_PALEGRAY);
End;

{ nom de l'encodage d'un source (sources UTF-8) }
Function EncName(E : LongInt) : String;
Begin
  Case E Of
    EN_UTF8 : EncName := 'UTF-8';
    EN_BOM : EncName := 'UTF-8 BOM';
  Else EncName := 'Page 850';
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
  { champs de droite : cible, insertion, modifie, ligne:colonne }
  S := TargetName(Target);
  X := R - 12 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If InsMode Then S := 'Ins' Else S := 'Refr';
  X := R - 4 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If (W >= 0) And Wins[W].Modified Then S := Acc('Modifi^e') Else S := '';
  X := R - 7 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_DARKRED, CLR_PALEGRAY);
  R := X - 4;
  { encodage du source : UTF-8, UTF-8 BOM ou Page 850 }
  If W >= 0 Then S := EncName(Wins[W].Enc) Else S := '';
  X := R - 9 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If W >= 0 Then S := IStr(Wins[W].CY + 1) + ':' + IStr(Wins[W].CX + 1) Else S := '';
  X := R - 9 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  { message ou rappel des touches }
  If StatusMsg <> '' Then S := StatusMsg
  Else If CompBusy Then S := Acc('Compilation en cours (^Echap : arr^xter)...')
  Else S := Acc('F9 Compiler  Ctrl+F9 Ex^ecuter  F8 Erreur suivante  F1 Aide');
  If (StatusMsg = '') And Not CompBusy And ((X - 14) Div CHW < Length(S)) Then
    S := Acc('F9 Compiler  Ctrl+F9 Ex^ecuter  F1 Aide');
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
      TextCenter(Hps, 0, WorkTop, CW, WorkH, Acc('Fichier, Nouveau (Ctrl+N), Ouvrir (Ctrl+O) ou Exemples : un programme Jovial'),
                 CLR_PALEGRAY, CLR_DARKGRAY);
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

{ titre de la fenetre principale : "Jovial Developer - FICHIER.JOV" }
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
    Else T := T + ' - SANSNOM' + IStr(Wins[W].Untitled) + '.JOV';
  End;
  If ProjName <> '' Then T := T + ' [' + NameOf(ProjName) + ']';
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

{ position par defaut d'une nouvelle fenetre (en cascade) }
Procedure PlaceNew(W : LongInt);
Var N, K, J : LongInt;
Begin
  { la place de la cascade qui suit celle de la fenetre de source la plus
    haute (un document vide remplace ne decale pas la cascade) }
  N := NZ Mod 6;
  For K := NZ - 1 DownTo 0 Do
  Begin
    J := ZOrd[K];
    If (J <> W) And Wins[J].Used And (Wins[J].Kind = WK_EDIT) Then
    Begin
      If (Wins[J].X >= 6) And ((Wins[J].X - 6) Mod 22 = 0) And ((Wins[J].X - 6) Div 22 < 6) Then
        N := ((Wins[J].X - 6) Div 22 + 1) Mod 6;
      Break;
    End;
  End;
  Wins[W].X := 6 + N * 22;
  Wins[W].Y := 4 + N * 22;
  Wins[W].W := MaxI(220, CW - 40 - N * 22);
  Wins[W].H := MaxI(140, AreaH - 30 - N * 22);
  { la fenetre Messages ouverte en bas : les sources au-dessus }
  If (MsgWin >= 0) And Wins[MsgWin].Used And Not Wins[MsgWin].Max Then
    If Wins[MsgWin].Y > 160 Then Wins[W].H := MaxI(140, Wins[MsgWin].Y - Wins[W].Y - 2);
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
  Wins[W].UTypeLine := -1;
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

{ document vide sans nom }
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
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].FileName = N) Then
    Begin
      FindDoc := K;
      Exit;
    End;
End;

{ ==================================================================== }
{ Page 850 et UTF-8 : sources UTF-8 dans l'editeur (methode de C++     }
{ Developer, demande 381)                                              }
{ ==================================================================== }
{ point de code Unicode des octets 128..255 de la page 850 }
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

{ octet de la page 850 d'un point de code ('?' s'il n'y est pas ;
  guillemets et tirets typographiques rapproches) }
Function UniTo850(U : LongInt) : LongInt;
Var K : LongInt;
Begin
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
  Case U Of
    $2018, $2019 : UniTo850 := 39;
    $201C, $201D : UniTo850 := 34;
    $2013, $2014 : UniTo850 := 45;
    $2026 : UniTo850 := 46;
    { euro : E (l'octet D5h de la page 858 est un cadre dans la police de
      PM ; demande 381) }
    $20AC : UniTo850 := 69;
  Else UniTo850 := 63;
  End;
End;

{ ligne UTF-8 -> page 850 (un octet qui n'est pas de l'UTF-8 valide est
  garde tel quel) }
Function Utf8To850(Const S : String) : String;
Var K, N, C, U : LongInt; R : String;
Begin
  R := '';
  N := Length(S);
  K := 1;
  While K <= N Do
  Begin
    C := Ord(S[K]);
    If (C >= $C2) And (C <= $DF) And (K < N) And ((Ord(S[K + 1]) And $C0) = $80) Then
    Begin
      U := ((C And $1F) Shl 6) Or (Ord(S[K + 1]) And $3F);
      R := R + Chr(UniTo850(U));
      K := K + 2;
    End
    Else If (C >= $E0) And (C <= $EF) And (K + 1 < N) And ((Ord(S[K + 1]) And $C0) = $80) And
            ((Ord(S[K + 2]) And $C0) = $80) Then
    Begin
      U := ((C And $0F) Shl 12) Or ((Ord(S[K + 1]) And $3F) Shl 6) Or (Ord(S[K + 2]) And $3F);
      If U <> $FEFF Then R := R + Chr(UniTo850(U));
      K := K + 3;
    End
    Else If (C >= $F0) And (C <= $F4) And (K + 2 < N) And ((Ord(S[K + 1]) And $C0) = $80) Then
    Begin
      R := R + '?';
      K := K + 4;
    End
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  Utf8To850 := R;
End;

{ --- sources UTF-8 dans l'editeur (comme C++ Developer, demande 381) ---

  L'editeur garde le texte d'un document en page 850 (la police de PM) :
  une ligne de MAXLEN caracteres au plus par case. A l'ouverture
  (LoadFile), le fichier entier est lu tel quel dans un bloc (RawMem).
  Il est de l'UTF-8 s'il commence par la marque EF BB BF (BOM), ou si
  toutes ses suites d'octets de 80h et plus sont de l'UTF-8 valide (sans
  forme trop longue ni substitut, U8Valid) et qu'il y en a au moins une ;
  sinon il est lu en page 850, octets tels quels, comme avant. Chaque
  ligne est decodee (RawUnits : UTF-8 -> page 850 par UniTo850,
  tabulations developpees) et sa case retient son origine : decalage et
  longueur dans RawMem, fin de ligne (LF, CR LF, CR ou aucune) et nombre
  de caracteres "a perte" : ceux qui ne se reecrivent pas a l'identique
  depuis la page 850 (cadres Unicode, symboles, emoji, lettres d'autres
  alphabets, montres par ? ou par un signe proche ; un ^Z, une marque
  FEFF au milieu du fichier ou un octet invalide d'un fichier force en
  UTF-8).

  A l'enregistrement (SaveFile), sans perte :
  - une ligne dont le texte est encore celui de son origine (meme apres
    une modification annulee) est recopiee octet par octet : accents,
    caracteres hors de la page 850, tabulations, espaces de fin, fin de
    ligne ;
  - une ligne modifiee garde les octets d'origine de son debut et de sa
    fin communs avec le nouveau texte (unites de RawUnits) : seul le
    milieu est converti de la page 850 en UTF-8 (ou laisse en 850) ; un
    caractere hors de la page 850 qu'on n'a pas touche survit ;
  - une ligne sans origine (inseree, collee, retablie par Annuler apres
    un effacement, deplacee) dont le texte est celui d'une ligne
    d'origine a perte reprend les octets de celle-ci (table LosMem, avec
    une cle de hachage du texte) ;
  - avant d'ecrire, SaveFile compte les caracteres a perte des lignes
    d'origine qui ne seraient pas reecrits (ligne effacee, modifiee a
    l'endroit du caractere, ou encodage change) : s'il y en a, une boite
    le dit et demande de confirmer.
  Le fichier est produit en memoire en deux passes (EmitLine : la taille
  et les pertes, puis les octets), ecrit par blocs de 32 Ko, puis devient
  le nouveau fichier d'origine (origines des lignes mises a jour).
  L'encodage (UTF-8, UTF-8 BOM, Page 850) est montre dans la ligne
  d'etat ; Fichier, Encodage choisit celui de l'enregistrement ou rouvre
  le fichier en forcant l'UTF-8 ou la page 850. Un nouveau document est
  en page 850 avec des fins de ligne CR LF, comme avant. Compiler
  enregistre les fichiers modifies dans leur encodage, sans fichier
  intermediaire : JOVIALC lit les memes octets qu'avant. }

{ octets UTF-8 d'un caractere de la page 850 }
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

{ suite UTF-8 a l'adresse A (Rem octets disponibles) : sa longueur (2 a
  4) et son point de code U ; 0 : pas une suite valide (octet isole,
  forme trop longue, substitut, au-dela de 10FFFFh) }
Function U8Seq(A, Rem : LongInt; Var U : LongInt) : LongInt;
Var C, N, Lo, Hi, K, B : LongInt;
Begin
  U8Seq := 0;
  U := 0;
  C := RdB(A);
  Lo := $80; Hi := $BF;
  If (C >= $C2) And (C <= $DF) Then
  Begin
    N := 2;
    U := C And $1F;
  End
  Else If (C >= $E0) And (C <= $EF) Then
  Begin
    N := 3;
    U := C And $0F;
    If C = $E0 Then Lo := $A0;
    If C = $ED Then Hi := $9F;
  End
  Else If (C >= $F0) And (C <= $F4) Then
  Begin
    N := 4;
    U := C And $07;
    If C = $F0 Then Lo := $90;
    If C = $F4 Then Hi := $8F;
  End
  Else Exit;
  If Rem < N Then Exit;
  For K := 1 To N - 1 Do
  Begin
    B := RdB(A + K);
    If K > 1 Then
    Begin
      Lo := $80;
      Hi := $BF;
    End;
    If (B < Lo) Or (B > Hi) Then Exit;
    U := (U Shl 6) Or (B And $3F);
  End;
  U8Seq := N;
End;

{ le bloc (A, L) est-il de l'UTF-8 valide ? Hi : il contient au moins
  une suite de plusieurs octets }
Function U8Valid(A, L : LongInt; Var Hi : Boolean) : Boolean;
Var K, N, U : LongInt;
Begin
  U8Valid := False;
  Hi := False;
  K := 0;
  While K < L Do
  Begin
    If RdB(A + K) < $80 Then Inc(K)
    Else
    Begin
      N := U8Seq(A + K, L - K, U);
      If N = 0 Then Exit;
      Hi := True;
      K := K + N;
    End;
  End;
  U8Valid := True;
End;

{ ligne lue hors de l'editeur (premier commentaire d'un exemple) : en
  page 850 si c'est de l'UTF-8 valide avec au
  moins une suite de plusieurs octets, sinon telle quelle }
Function U8Line(S : String) : String;
Var Hi : Boolean;
Begin
  U8Line := S;
  If Length(S) = 0 Then Exit;
  If U8Valid(LongInt(@S[1]), Length(S), Hi) Then
    If Hi Then U8Line := Utf8To850(S);
End;

{ unite (caractere) de la ligne d'origine a l'adresse A (Rem octets) :
  rend sa longueur en octets ; Ch : caractere de la page 850 montre (-1 :
  rien, -2 : tabulation) ; Lo : 1 si l'unite ne se reecrit pas a
  l'identique a partir de Ch (hors de la page 850, ^Z, FEFF, octet
  invalide d'un fichier force en UTF-8) }
Function RawUnit(A, Rem : LongInt; Utf : Boolean; Var Ch, Lo : LongInt) : LongInt;
Var C, N, U : LongInt;
Begin
  RawUnit := 1;
  Lo := 0;
  C := RdB(A);
  Ch := C;
  If C = 9 Then Ch := -2
  Else If C = 26 Then
  Begin
    Ch := -1;
    Lo := 1;
  End
  Else If Utf And (C >= $80) Then
  Begin
    N := U8Seq(A, Rem, U);
    If N = 0 Then Lo := 1
    Else
    Begin
      RawUnit := N;
      If U = $FEFF Then
      Begin
        Ch := -1;
        Lo := 1;
      End
      Else
      Begin
        Ch := UniTo850(U);
        If (Ch < 128) Or (Cp850Uni[Ch - 128] <> U) Then Lo := 1;
      End;
    End;
  End;
End;

{ unites de la derniere ligne analysee par RawUnits : decalage et
  longueur dans la ligne d'origine, colonne et largeur dans le texte
  montre, caracteres a perte }
Var
  UnOfs, UnLen, UnCol, UnW, UnLoss : Array[0..MAXUN] Of LongInt;

{ analyser la ligne d'origine (A, L) : S, le texte montre (page 850,
  tabulations developpees, MAXLEN caracteres au plus) ; rend le nombre
  d'unites ; la derniere peut etre la "queue" (de largeur nulle) : ce qui
  depasse la colonne MAXLEN ou MAXUN unites, garde tel quel par
  EmitLine ; Loss : caracteres a perte de la ligne }
Function RawUnits(A, L : LongInt; Utf : Boolean; Var S : String; Var Loss : LongInt) : LongInt;
Var K, N, Ch, Lo, Len, Wd, J : LongInt;
Begin
  S := '';
  Loss := 0;
  N := 0;
  K := 0;
  While K < L Do
  Begin
    If (Length(S) >= MAXLEN) Or (N >= MAXUN - 1) Then
    Begin
      UnOfs[N] := K; UnLen[N] := L - K; UnCol[N] := Length(S); UnW[N] := 0; UnLoss[N] := 0;
      While K < L Do
      Begin
        K := K + RawUnit(A + K, L - K, Utf, Ch, Lo);
        UnLoss[N] := UnLoss[N] + Lo;
      End;
      Loss := Loss + UnLoss[N];
      Inc(N);
      Break;
    End;
    Len := RawUnit(A + K, L - K, Utf, Ch, Lo);
    UnOfs[N] := K; UnLen[N] := Len; UnCol[N] := Length(S); UnLoss[N] := Lo;
    If Ch = -2 Then
    Begin
      Wd := TABSZ - Length(S) Mod TABSZ;
      If Length(S) + Wd > MAXLEN Then Wd := MAXLEN - Length(S);
      For J := 1 To Wd Do S := S + ' ';
    End
    Else If Ch = -1 Then Wd := 0
    Else
    Begin
      S := S + Chr(Ch);
      Wd := 1;
    End;
    UnW[N] := Wd;
    Loss := Loss + Lo;
    Inc(N);
    K := K + Len;
  End;
  RawUnits := N;
End;

{ cle de hachage d'un texte (positive) }
Function LineHash(Const S : String) : LongInt;
Var K, H : LongInt;
Begin
  H := Length(S);
  For K := 1 To Length(S) Do H := (((H And $03FFFFFF) Shl 5) Or (H Shr 26)) Xor Ord(S[K]);
  LineHash := H;
End;

{ --- origine de la ligne I (voir BlockSize) --- }
Function OrgAddr(W, I : LongInt) : LongInt;
Begin
  OrgAddr := Wins[W].Mem + Wins[W].OrgOfs + SlotOf(W, I) * ORGSZ;
End;

Procedure SetOrg(W, I, Ofs, Len, Eol, Loss : LongInt);
Var A : LongInt;
Begin
  A := OrgAddr(W, I);
  WrL(A, Ofs);
  WrL(A + 4, Len Or (Eol Shl 28));
  WrL(A + 8, Loss);
End;

{ fin de ligne des lignes sans origine }
Function DocEol(W : LongInt) : LongInt;
Begin
  If Wins[W].Eol = OE_NONE Then DocEol := OE_CRLF Else DocEol := Wins[W].Eol;
End;

{ --- table des lignes d'origine a perte, par decalage croissant (une
  entree de LOSSZ octets : decalage, longueur et fin, pertes, cle du
  texte montre, pertes gardees par l'enregistrement en cours) --- }
Const
  LOSSZ = 20;

Procedure LosBuild(W : LongInt);
Var K, N, A, Ofs, LE, Lo, P, Lo2 : LongInt; S : String;
Begin
  If Wins[W].LosMem <> 0 Then Dummy := DosFreeMem(Wins[W].LosMem);
  Wins[W].LosMem := 0; Wins[W].LosN := 0; Wins[W].LosTot := 0;
  If Wins[W].RawMem = 0 Then Exit;
  N := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    A := OrgAddr(W, K);
    If (RdL(A) >= 0) And (RdL(A + 8) > 0) Then Inc(N);
  End;
  If N = 0 Then Exit;
  P := AllocBlock(N * LOSSZ);
  If P = 0 Then Exit;
  N := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    A := OrgAddr(W, K);
    Ofs := RdL(A);
    Lo := RdL(A + 8);
    If (Ofs >= 0) And (Lo > 0) Then
    Begin
      LE := RdL(A + 4);
      If RawUnits(Wins[W].RawMem + Ofs, LE And $0FFFFFFF, Wins[W].OrgUtf, S, Lo2) > 0 Then ;
      WrL(P + N * LOSSZ, Ofs);
      WrL(P + N * LOSSZ + 4, LE);
      WrL(P + N * LOSSZ + 8, Lo);
      WrL(P + N * LOSSZ + 12, LineHash(S));
      WrL(P + N * LOSSZ + 16, 0);
      Wins[W].LosTot := Wins[W].LosTot + Lo;
      Inc(N);
    End;
  End;
  Wins[W].LosMem := P;
  Wins[W].LosN := N;
End;

{ l'enregistrement garde Kept caracteres a perte de l'origine Ofs }
Procedure LosKeep(W, Ofs, Kept : LongInt);
Var L, H, M, V, A : LongInt;
Begin
  If (Kept <= 0) Or (Wins[W].LosN = 0) Then Exit;
  L := 0; H := Wins[W].LosN - 1;
  While L <= H Do
  Begin
    M := (L + H) Div 2;
    A := Wins[W].LosMem + M * LOSSZ;
    V := RdL(A);
    If V = Ofs Then
    Begin
      If RdL(A + 16) < Kept Then WrL(A + 16, Kept);
      Exit;
    End;
    If V < Ofs Then L := M + 1 Else H := M - 1;
  End;
End;

{ --- sortie de SaveFile : EmA = 0 : compter seulement (EmPos) --- }
Var
  EmA, EmCap, EmPos : LongInt;

Procedure EmB(B : LongInt);
Begin
  If (EmA <> 0) And (EmPos < EmCap) Then WrB(EmA + EmPos, B);
  Inc(EmPos);
End;

Procedure EmRaw(A, L : LongInt);
Begin
  If L <= 0 Then Exit;
  If (EmA <> 0) And (EmPos + L <= EmCap) Then MemMove(A, EmA + EmPos, L);
  EmPos := EmPos + L;
End;

{ texte en page 850, ecrit en UTF-8 (Utf) ou tel quel }
Procedure EmText(Const S : String; Utf : Boolean);
Var K, J : LongInt; T : String;
Begin
  For K := 1 To Length(S) Do
    If Not Utf Or (Ord(S[K]) < 128) Then EmB(Ord(S[K]))
    Else
    Begin
      T := Cp850ToU8(S[K]);
      For J := 1 To Length(T) Do EmB(Ord(T[J]));
    End;
End;

Procedure EmEol(E : LongInt);
Begin
  If (E = OE_CRLF) Or (E = OE_CR) Then EmB(13);
  If (E = OE_CRLF) Or (E = OE_LF) Then EmB(10);
End;

{ ecrire la ligne K de W (Last : la derniere ecrite) ; Same : les octets
  d'origine sont dans l'encodage de l'enregistrement ; Rec (deuxieme
  passe) : la ligne ecrite devient l'origine de sa case }
Procedure EmitLine(W, K : LongInt; Last, Utf, Same, Rec : Boolean);
Var T, D : String; A, R, Ofs, LE, Ln, OwnEol, NLoss, Lo, N, I, J, P, Q, E, Start, H : LongInt;
    Done : Boolean;
Begin
  T := GetLine(W, K);
  Start := EmPos;
  OwnEol := OE_NONE; NLoss := 0; Done := False;
  A := OrgAddr(W, K);
  Ofs := RdL(A);
  If Same And (Ofs >= 0) Then
  Begin
    LE := RdL(A + 4);
    Ln := LE And $0FFFFFFF;
    OwnEol := (LE Shr 28) And 3;
    R := Wins[W].RawMem + Ofs;
    N := RawUnits(R, Ln, Utf, D, Lo);
    If D = T Then
    Begin
      { ligne inchangee : ses octets d'origine }
      EmRaw(R, Ln);
      NLoss := Lo;
    End
    Else
    Begin
      { ligne modifiee : le debut et la fin communs avec le texte gardent
        leurs octets d'origine, le milieu est converti }
      P := 0; I := 0;
      While (I < N) And (UnW[I] <= Length(T) - P) And
            (Copy(T, P + 1, UnW[I]) = Copy(D, UnCol[I] + 1, UnW[I])) Do
      Begin
        P := P + UnW[I];
        Inc(I);
      End;
      Q := Length(T); J := N - 1;
      While (J >= I) And (UnW[J] <= Q - P) And
            (Copy(T, Q - UnW[J] + 1, UnW[J]) = Copy(D, UnCol[J] + 1, UnW[J])) Do
      Begin
        Q := Q - UnW[J];
        Dec(J);
      End;
      D := Copy(T, P + 1, Q - P);
      If J = N - 1 Then
      Begin
        { rien de garde a la fin : espaces de fin retires, comme avant }
        D := TrimR(D);
        If D = '' Then
          While (I > 0) And (UnW[I - 1] > 0) And (UnLen[I - 1] = 1) And
                ((RdB(R + UnOfs[I - 1]) = 32) Or (RdB(R + UnOfs[I - 1]) = 9)) Do Dec(I);
      End;
      For E := 0 To I - 1 Do NLoss := NLoss + UnLoss[E];
      For E := J + 1 To N - 1 Do NLoss := NLoss + UnLoss[E];
      If I < N Then EmRaw(R, UnOfs[I]) Else EmRaw(R, Ln);
      EmText(D, Utf);
      If J + 1 < N Then EmRaw(R + UnOfs[J + 1], Ln - UnOfs[J + 1]);
    End;
    LosKeep(W, Ofs, NLoss);
    Done := True;
  End
  Else If Same And (Ofs < 0) And (Wins[W].LosN > 0) Then
  Begin
    { ligne sans origine : le texte d'une ligne d'origine a perte ? }
    H := LineHash(T);
    E := 0;
    While Not Done And (E < Wins[W].LosN) Do
    Begin
      A := Wins[W].LosMem + E * LOSSZ;
      If RdL(A + 12) = H Then
      Begin
        LE := RdL(A + 4);
        Ln := LE And $0FFFFFFF;
        R := Wins[W].RawMem + RdL(A);
        N := RawUnits(R, Ln, Utf, D, Lo);
        If D = T Then
        Begin
          EmRaw(R, Ln);
          OwnEol := (LE Shr 28) And 3;
          NLoss := Lo;
          If RdL(A + 16) < Lo Then WrL(A + 16, Lo);
          Done := True;
        End;
      End;
      Inc(E);
    End;
  End;
  If Not Done Then EmText(TrimR(T), Utf);
  Ln := EmPos - Start;
  { fin de ligne : celle de l'origine, sinon celle du document ; apres la
    derniere ligne, seulement si le fichier en avait une }
  E := OE_NONE;
  If Not Last Then
  Begin
    If OwnEol <> OE_NONE Then E := OwnEol Else E := DocEol(W);
  End
  Else If OwnEol <> OE_NONE Then E := OwnEol
  Else If Not Wins[W].NoFinalEol Then E := DocEol(W);
  EmEol(E);
  If Rec Then SetOrg(W, K, Start, Ln, E, NLoss);
End;


{ ==================================================================== }
{ Fichiers                                                              }
{ ==================================================================== }

{ tabulations -> espaces (taquets toutes les 4 colonnes) }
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
      Until (Length(R) Mod TABSZ = 0) Or (Length(R) >= MAXLEN);
    End
    Else If Length(R) < 255 Then R := R + S[K];
  ExpandTabs := R;
End;

{ --- lecture et ecriture par blocs de 32 Ko : le runtime d'OS2PC
  n'a pas de tampon pour les fichiers texte (SetTextBuf est sans effet) et
  un programme PM n'est pas preempte : des milliers de petites entrees/
  sorties figeraient le bureau (voir le gel de Pascal/4, commit 45b289f) --- }
Var
  RdF, WrF : File;
  RdBuf, WrBuf : Array[0..32767] Of Byte;
  RdPos, RdLen, WrLen : LongInt;
  RdEnd : Boolean;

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

{ ligne suivante (CR LF, LF ou CR) ; faux a la fin du fichier }
Function RLine(Var S : String) : Boolean;
Var C : LongInt; Any : Boolean;
Begin
  S := '';
  Any := False;
  RLine := False;
  Repeat
    If RdPos >= RdLen Then
    Begin
      RFill;
      If RdLen = 0 Then
      Begin
        RLine := Any;
        Exit;
      End;
    End;
    C := RdBuf[RdPos];
    Inc(RdPos);
    Any := True;
    If C = 10 Then Break;
    If C = 13 Then
    Begin
      If RdPos >= RdLen Then RFill;
      If (RdPos < RdLen) And (RdBuf[RdPos] = 10) Then Inc(RdPos);
      Break;
    End;
    If (C <> 26) And (Length(S) < 255) Then S := S + Chr(C);
  Until False;
  RLine := True;
End;

Procedure RClose;
Begin
  Close(RdF);
  If IOResult <> 0 Then ;
End;

Function WOpen(N : String) : Boolean;
Begin
  Assign(WrF, N);
  {$I-} Rewrite(WrF, 1); {$I+}
  WOpen := IOResult = 0;
  WrLen := 0;
End;

Function WFlush : Boolean;
Var Put : LongInt;
Begin
  WFlush := True;
  If WrLen = 0 Then Exit;
  Put := 0;
  {$I-} BlockWrite(WrF, WrBuf, WrLen, Put); {$I+}
  If (IOResult <> 0) Or (Put <> WrLen) Then WFlush := False;
  WrLen := 0;
End;

Function WLine(Const S : String) : Boolean;
Var K : LongInt;
Begin
  WLine := True;
  If WrLen + Length(S) + 2 > SizeOf(WrBuf) Then WLine := WFlush;
  For K := 1 To Length(S) Do WrBuf[WrLen + K - 1] := Ord(S[K]);
  WrLen := WrLen + Length(S);
  WrBuf[WrLen] := 13; WrBuf[WrLen + 1] := 10;
  WrLen := WrLen + 2;
End;

Function WClose : Boolean;
Var Ok : Boolean;
Begin
  Ok := WFlush;
  {$I-} Close(WrF); {$I+}
  WClose := Ok And (IOResult = 0);
End;


{ charger le fichier N dans le document W (deja initialise) ; Faux si
  le fichier ne peut etre lu. Sources UTF-8 (comme C++ Developer,
  demande 381) : le fichier entier est garde
  tel quel (RawMem), son encodage detecte (ForceEnc : Rouvrir en...) et
  chaque ligne retient son origine (voir RawUnits et SaveFile) }
Var
  ForceEnc : LongInt;                  { -1 : detecter ; EN_UTF8 ou EN_850 : force }
  SaveLost : LongInt;                  { caracteres perdus au dernier SaveFile (essais) }

Function LoadFile(W : LongInt; N : String) : Boolean;
Var Sz, Cap, A, L, C, St, P, E, Nx, Kind, Loss, NLf, NCrLf, NCr : LongInt;
    Utf, Hi, Bom : Boolean; S : String;
Begin
  LoadFile := False;
  Sz := FileSizeOf(N);
  If Sz < 0 Then Exit;
  If Not ROpen(N) Then Exit;
  Cap := Sz + 16;
  A := AllocBlock(Cap);
  If A = 0 Then
  Begin
    RClose;
    Exit;
  End;
  Wins[W].RawMem := A;
  L := 0;
  Repeat
    RFill;
    If RdLen = 0 Then Break;
    C := MinI(RdLen, Cap - L);
    MemMove(LongInt(@RdBuf), A + L, C);
    L := L + C;
  Until L >= Cap;
  RClose;
  Wins[W].RawLen := L;
  { encodage : marque EF BB BF, ou UTF-8 valide avec au moins une suite
    de plusieurs octets ; sinon la page 850, octets tels quels }
  Bom := (L >= 3) And (RdB(A) = $EF) And (RdB(A + 1) = $BB) And (RdB(A + 2) = $BF);
  If ForceEnc = EN_850 Then Utf := False
  Else If ForceEnc = EN_UTF8 Then Utf := True
  Else
  Begin
    Utf := Bom;
    If Not Utf Then
      If U8Valid(A, L, Hi) Then Utf := Hi;
  End;
  St := 0;
  If Utf And Bom Then St := 3;
  If Not Utf Then Wins[W].Enc := EN_850
  Else If Bom Then Wins[W].Enc := EN_BOM
  Else Wins[W].Enc := EN_UTF8;
  Wins[W].OrgUtf := Utf;
  { lignes (CR LF, LF ou CR) }
  NLf := 0; NCrLf := 0; NCr := 0;
  Wins[W].NoFinalEol := False;
  UndoOff := True;
  P := St;
  While P < L Do
  Begin
    E := P;
    While (E < L) And (RdB(A + E) <> 10) And (RdB(A + E) <> 13) Do Inc(E);
    Kind := OE_NONE;
    Nx := E;
    If E < L Then
    Begin
      If RdB(A + E) = 10 Then
      Begin
        Kind := OE_LF; Nx := E + 1; Inc(NLf);
      End
      Else If (E + 1 < L) And (RdB(A + E + 1) = 10) Then
      Begin
        Kind := OE_CRLF; Nx := E + 2; Inc(NCrLf);
      End
      Else
      Begin
        Kind := OE_CR; Nx := E + 1; Inc(NCr);
      End;
    End;
    If RawUnits(A + P, E - P, Utf, S, Loss) >= 0 Then ;
    If Not DocIns(W, Wins[W].NLines, S) Then Break;
    SetOrg(W, Wins[W].NLines - 1, P, E - P, Kind, Loss);
    Wins[W].NoFinalEol := Kind = OE_NONE;
    P := Nx;
  End;
  { fin de ligne des lignes ajoutees : celle du fichier (la plus
    frequente), CR LF pour un fichier d'une seule ligne }
  If (NLf > 0) And (NLf >= NCrLf) And (NLf >= NCr) Then Wins[W].Eol := OE_LF
  Else If (NCr > 0) And (NCr > NCrLf) Then Wins[W].Eol := OE_CR
  Else Wins[W].Eol := OE_CRLF;
  If Wins[W].NLines = 0 Then
  Begin
    If DocIns(W, 0, '') Then ;
    Wins[W].NoFinalEol := False;
  End;
  UndoOff := False;
  LosBuild(W);
  Wins[W].Modified := False;
  LoadFile := True;
End;

{ enregistrer W dans N (voir RawUnits : sans perte) }
Function SaveFile(W : LongInt; N : String) : Boolean;
Var K, Last, Lost, Total, NewMem, E, P, C : LongInt; Ok, Utf, Same : Boolean;
Begin
  SaveFile := False;
  SaveLost := 0;
  Utf := Wins[W].Enc <> EN_850;
  Same := (Wins[W].RawMem <> 0) And (Wins[W].OrgUtf = Utf);
  { sans les lignes vides ajoutees a la fin (celles du fichier restent) ;
    un document vide donne un fichier vide }
  Last := Wins[W].NLines - 1;
  While (Last >= 0) And (TrimR(GetLine(W, Last)) = '') And (RdL(OrgAddr(W, Last)) < 0) Do Dec(Last);
  { passe 1 : taille et caracteres perdus }
  For E := 0 To Wins[W].LosN - 1 Do WrL(Wins[W].LosMem + E * LOSSZ + 16, 0);
  EmA := 0; EmCap := 0; EmPos := 0;
  If Wins[W].Enc = EN_BOM Then EmPos := 3;
  For K := 0 To Last Do EmitLine(W, K, K = Last, Utf, Same, False);
  Total := EmPos;
  Lost := 0;
  For E := 0 To Wins[W].LosN - 1 Do
    Lost := Lost + RdL(Wins[W].LosMem + E * LOSSZ + 8) - RdL(Wins[W].LosMem + E * LOSSZ + 16);
  SaveLost := Lost;
  If (Lost > 0) And Not TestMode Then
  Begin
    LClr;
    LAdd(NameOf(N) + Acc(' contenait ') + IStr(Lost) + Acc(' caract^gre(s) absent(s) de la page de codes 850 '));
    LAdd(Acc('(cadres, symboles, emoji, autres alphabets...), que l''^editeur montre par ? ou par un signe proche. '));
    If Same Then LAdd(Acc('Des lignes qui les contenaient ont ^et^e effac^ees ou modifi^ees ^a leur place'))
    Else LAdd(Acc('L''encodage a chang^e (') + EncName(Wins[W].Enc) + ')');
    LAdd(Acc(' : ces caract^gres seront perdus (le fichier gardera ce que montre l''^editeur).'#10#10 +
             'Enregistrer quand m^xme ?'));
    If LMsgBox('Enregistrer', MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  End;
  NewMem := AllocBlock(Total + 16);
  If NewMem = 0 Then
  Begin
    ShowMsg(Acc('M^emoire insuffisante pour enregistrer ') + N + '.', PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  { passe 2 : les octets ; chaque ligne ecrite devient son origine }
  EmA := NewMem; EmCap := Total + 16; EmPos := 0;
  If Wins[W].Enc = EN_BOM Then
  Begin
    EmB($EF); EmB($BB); EmB($BF);
  End;
  For K := 0 To Last Do EmitLine(W, K, K = Last, Utf, Same, True);
  EmA := 0;
  For K := Last + 1 To Wins[W].NLines - 1 Do WrL(OrgAddr(W, K), -1);
  If Wins[W].RawMem <> 0 Then Dummy := DosFreeMem(Wins[W].RawMem);
  Wins[W].RawMem := NewMem;
  Wins[W].RawLen := Total;
  Wins[W].OrgUtf := Utf;
  LosBuild(W);
  { ecriture par blocs de 32 Ko }
  If Not WOpen(N) Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer le fichier ') + N + '.', PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Ok := True;
  P := 0;
  While Ok And (P < Total) Do
  Begin
    C := MinI(Total - P, SizeOf(WrBuf));
    MemMove(NewMem + P, LongInt(@WrBuf), C);
    WrLen := C;
    If Not WFlush Then Ok := False;
    P := P + C;
  End;
  If Not WClose Then Ok := False;
  If Not Ok Then
  Begin
    ShowMsg(Acc('Erreur d''^ecriture du fichier ') + N + Acc(' (disque plein ?).'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Wins[W].Modified := False;
  UndoMarkSaved(W);
  SaveFile := True;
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
  If Not HasExt(N) And Not FileExists(N) Then N := N + '.JOV';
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
  Activate(W);
  StatusMsg := NameOf(N) + ' : ' + NStr(Wins[W].NLines) + ' lignes';
  AddRecent(N);
  UpdateWinMenu;
  OpenDoc := W;
End;

Procedure CloseWinNow(W : LongInt);
Begin
  If W = MsgWin Then MsgWin := -1;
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

Function CloseAll : Boolean;
Var K : LongInt;
Begin
  CloseAll := False;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used Then
      If Not CloseWin(K) Then Exit;
  CloseAll := True;
End;

Procedure Tile;
Var K, N, C, R, I, Wd, Ht, W, AH : LongInt;
Begin
  If NZ = 0 Then Exit;
  { Messages en bas sur toute la largeur, les sources en grille au-dessus }
  AH := AreaH;
  If (MsgWin >= 0) And Wins[MsgWin].Used Then
  Begin
    Wins[MsgWin].Max := False;
    Wins[MsgWin].H := MaxI(80, AreaH Div 4);
    Wins[MsgWin].X := 0; Wins[MsgWin].W := CW;
    Wins[MsgWin].Y := AreaH - Wins[MsgWin].H;
    AH := Wins[MsgWin].Y;
  End;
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
  R := (N + C - 1) Div C;
  Wd := CW Div C; Ht := AH Div R;
  I := 0;
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If Wins[W].Kind = WK_EDIT Then
    Begin
      Wins[W].Max := False;
      Wins[W].X := (I Mod C) * Wd; Wins[W].Y := (I Div C) * Ht;
      Wins[W].W := Wd; Wins[W].H := Ht;
      { derniere rangee incomplete : les fenetres s'elargissent }
      If (I Div C = R - 1) And (N Mod C <> 0) Then
      Begin
        Wins[W].W := CW Div (N Mod C);
        Wins[W].X := (I Mod C) * Wins[W].W;
      End;
      Inc(I);
    End;
  End;
  Redraw;
End;

Procedure Cascade;
Var K, W : LongInt;
Begin
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    Wins[W].Max := False;
    Wins[W].X := K * 22; Wins[W].Y := K * 22;
    Wins[W].W := MaxI(200, CW - (NZ - 1) * 22);
    Wins[W].H := MaxI(120, AreaH - (NZ - 1) * 22);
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
  If Wins[W].LeftC > MAXLEN Then Wins[W].LeftC := MAXLEN;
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
  If (W >= 0) And Wins[W].ReadOnly Then
  Begin
    StatusMsg := Acc('Fen^xtre en lecture seule (aide de Jovial Developer)');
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

{ --- retrait automatique du Jovial ---
  CodeOf : la ligne sans ses commentaires, chaines et instructions du
  preprocesseur (remplaces par des blancs), sans blancs aux extremites,
  en MAJUSCULES (la casse ne compte pas en Jovial). St : etat au debut de
  la ligne (une ligne peut etre dans un commentaire ouvert plus haut). }
Function CodeOfSt(S : String; St : LongInt) : String;
Var K : LongInt;
Begin
  Dummy := LexLine(S, St, True);
  For K := 1 To Length(S) Do
    If (Col[K] = C_CMT) Or (Col[K] = C_STR) Or (Col[K] = C_PRAG) Then S[K] := ' ';
  CodeOfSt := UpStr(Trim(S));
End;

Function CodeOfStr(S : String) : String;
Begin
  CodeOfStr := CodeOfSt(S, ST_NORMAL);
End;

Function CodeOf(W, L : LongInt) : String;
Begin
  CodeOf := CodeOfSt(GetLine(W, L), StateAt(W, L));
End;

{ le texte T se termine-t-il par le mot Wd (precede d'un blanc, d'une
  parenthese ou du debut) ? }
Function EndsWord(Const T, Wd : String) : Boolean;
Var N, M : LongInt;
Begin
  EndsWord := False;
  N := Length(T); M := Length(Wd);
  If N < M Then Exit;
  If Copy(T, N - M + 1, M) <> Wd Then Exit;
  If N = M Then EndsWord := True
  Else EndsWord := Not JovIdCh(T[N - M]);
End;

{ le texte T commence-t-il par le mot Wd ? }
Function StartsWord(Const T, Wd : String) : Boolean;
Var M : LongInt;
Begin
  M := Length(Wd);
  StartsWord := (Copy(T, 1, M) = Wd) And ((Length(T) = M) Or Not JovIdCh(T[M + 1]));
End;

{ ouvertures et fermetures de blocs d'une ligne de code (CodeOf, en
  MAJUSCULES), hors parentheses : Opn compte les BEGIN (et, pour le
  dialecte de DEV-COOLS, DO en fin de ligne ou seul, THEN en fin de
  ligne, MODULE en tete) ; Cls compte les END (celui qui commence la
  ligne compris) et UNTIL en tete (DO ... UNTIL du dialecte). "BEGIN
  A = 1; END" s'ouvre et se ferme sur la ligne. }
Procedure JovGroups(Const T : String; Var Opn, Cls : LongInt);
Var K, N, J, Dp, Nw : LongInt; Wd : String; Ch : Char;
Begin
  Opn := 0; Cls := 0;
  N := Length(T);
  K := 1; Dp := 0; Nw := 0;
  While K <= N Do
  Begin
    Ch := T[K];
    If JovIdCh(Ch) Then
    Begin
      J := K;
      While (J <= N) And (JovIdCh(T[J]) Or ((T[J] = '''') And (J < N) And IsLetter(T[J + 1]))) Do Inc(J);
      Wd := Copy(T, K, J - K);
      Inc(Nw);
      If (Dp = 0) And IsLetter(Wd[1]) Then
      Begin
        If Wd = 'BEGIN' Then Inc(Opn)
        Else If Wd = 'END' Then Inc(Cls)
        Else If ((Wd = 'DO') Or (Wd = 'THEN')) And (Trim(Copy(T, J, 255)) = '') Then Inc(Opn)
        Else If (Wd = 'MODULE') And (Nw = 1) Then Inc(Opn)
        Else If (Wd = 'UNTIL') And (Nw = 1) Then Inc(Cls);
      End;
      K := J;
      Continue;
    End;
    If Ch = '(' Then Inc(Dp)
    Else If (Ch = ')') And (Dp > 0) Then Dec(Dp);
    Inc(K);
  End;
End;

{ une ligne de code (CodeOf) ouvre-t-elle un bloc ? (la suivante prend
  un niveau de plus, sauf pour un bloc suspendu, voir WantIndent) }
Function JovOpens(Const T : String) : Boolean;
Var O, C : LongInt;
Begin
  JovOpens := False;
  If T = '' Then Exit;
  JovGroups(T, O, C);
  If StartsWord(T, 'END') Or StartsWord(T, 'UNTIL') Then
  Begin
    JovOpens := O > C - 1;
    If O = 0 Then JovOpens := False;
  End
  Else JovOpens := O > C;
End;

{ ligne d'une instruction de controle qui laisse son instruction a la
  ligne suivante : IF c ; WHILE c ; FOR v : a BY p WHILE c ; CASE x ;
  (un seul ";", a la fin ; ELSE IF c ; et une etiquette X: devant
  comptent aussi) ou ELSE seul (ou en fin de ligne) ; la ligne suivante
  prend un niveau de plus pour elle seule }
Function JovHangs(Const T : String) : Boolean;
Var U : String; K, Dp, NS : LongInt;
Begin
  JovHangs := False;
  If T = '' Then Exit;
  If EndsWord(T, 'ELSE') Then
  Begin
    JovHangs := True;
    Exit;
  End;
  U := T;
  { etiquette en tete : "BOUCLE: FOR ..." }
  K := 1;
  While (K <= Length(U)) And JovIdCh(U[K]) Do Inc(K);
  If (K > 1) And (K <= Length(U)) And (U[K] = ':') Then U := Trim(Copy(U, K + 1, 255));
  If StartsWord(U, 'ELSE') Then U := Trim(Copy(U, 5, 255));
  If Not (StartsWord(U, 'IF') Or StartsWord(U, 'WHILE') Or StartsWord(U, 'FOR') Or
          StartsWord(U, 'CASE')) Then Exit;
  If U[Length(U)] <> ';' Then Exit;
  Dp := 0; NS := 0;
  For K := 1 To Length(U) Do
    If U[K] = '(' Then Inc(Dp)
    Else If (U[K] = ')') And (Dp > 0) Then Dec(Dp)
    Else If (U[K] = ';') And (Dp = 0) Then Inc(NS);
  JovHangs := NS = 1;
End;

{ une ligne qui commence par END (ou UNTIL) ferme le bloc precedent :
  elle revient au retrait de la ligne qui l'a ouvert ; TERM termine le
  module (START ... TERM) }
Function JovCloser(Const T : String; PrevOpens : Boolean) : Boolean;
Begin
  JovCloser := StartsWord(T, 'END') Or StartsWord(T, 'UNTIL') Or StartsWord(T, 'TERM');
End;

{ le Jovial n'a pas de sections a aligner (garde pour la charpente) }
Function IsSection(Const T : String) : Boolean;
Begin
  IsSection := False;
End;

{ ligne non blanche qui precede L (-1 : aucune) }
Function PrevCodeLine(W, L : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  PrevCodeLine := -1;
  K := L - 1;
  N := 0;
  While (K >= 0) And (N < 500) Do
  Begin
    If CodeOf(W, K) <> '' Then
    Begin
      PrevCodeLine := K;
      Exit;
    End;
    Dec(K);
    Inc(N);
  End;
End;

{ ligne qui ouvre le bloc que ferme le END (ou UNTIL) en tete de la ligne
  L : on remonte en comptant les BEGIN et les END (-1 : introuvable) }
Function MatchOpen(W, L : LongInt) : LongInt;
Var K, D, O, C, N : LongInt; T : String;
Begin
  MatchOpen := -1;
  D := 1;
  T := CodeOf(W, L);
  { les blocs ouverts et fermes apres le END de tete, sur la meme ligne }
  K := L - 1;
  N := 0;
  While (K >= 0) And (N < 2000) Do
  Begin
    T := CodeOf(W, K);
    If T <> '' Then
    Begin
      JovGroups(T, O, C);
      D := D + C - O;
      If D <= 0 Then
      Begin
        MatchOpen := K;
        Exit;
      End;
    End;
    Dec(K);
    Inc(N);
  End;
End;

{ bloc suspendu : la ligne B (qui ouvre un bloc par BEGIN) est
  l'instruction d'un IF, WHILE, FOR, CASE ou ELSE de la ligne precedente
  (style des exemples : FOR ... ; puis BEGIN, le corps et END au retrait
  du BEGIN) ; rend cette ligne (-1 : le bloc n'est pas suspendu) }
Function HungBy(W, B : LongInt) : LongInt;
Var P : LongInt;
Begin
  HungBy := -1;
  If (B < 0) Or Not StartsWord(CodeOf(W, B), 'BEGIN') Then Exit;
  P := PrevCodeLine(W, B);
  If (P >= 0) And JovHangs(CodeOf(W, P)) Then HungBy := P;
End;

{ une instruction L est achevee (ligne simple, ou END d'un bloc
  suspendu) : retrait de la suite, en remontant les IF, WHILE, FOR et
  ELSE dont elle etait l'instruction (FOR ... ; FOR ... ; X = 1 ;
  revient au premier FOR) }
Function AfterStmt(W, L, I : LongInt) : LongInt;
Var P, N : LongInt;
Begin
  P := PrevCodeLine(W, L);
  N := 0;
  While (P >= 0) And JovHangs(CodeOf(W, P)) And (N < 50) Do
  Begin
    I := IndentOf(GetLine(W, P));
    { ELSE : l'instruction du IF est achevee aussi, on s'arrete la }
    If StartsWord(CodeOf(W, P), 'ELSE') Or EndsWord(CodeOf(W, P), 'ELSE') Then Break;
    P := PrevCodeLine(W, P);
    Inc(N);
  End;
  AfterStmt := I;
End;

{ retrait voulu pour la ligne L d'apres la ligne de code precedente
  (Closer : la ligne L ferme un bloc) ; -1 : rien a dire }
Function WantIndent(W, L : LongInt; Var Closer : Boolean) : LongInt;
Var P, B, H, I : LongInt; T, PT : String; Op : Boolean;
Begin
  WantIndent := -1;
  Closer := False;
  P := PrevCodeLine(W, L);
  If P < 0 Then Exit;
  PT := CodeOf(W, P);
  Op := JovOpens(PT);
  I := IndentOf(GetLine(W, P));
  T := CodeOf(W, L);
  If Op Then
  Begin
    { BEGIN suspendu a un FOR, IF... : le corps reste au retrait du BEGIN }
    If HungBy(W, P) < 0 Then I := I + TABSZ;
  End
  Else If JovHangs(PT) Then I := I + TABSZ
  Else If JovCloser(PT, False) And Not StartsWord(PT, 'TERM') Then
  Begin
    { apres le END d'un bloc suspendu : retour au IF, FOR... }
    B := MatchOpen(W, P);
    H := HungBy(W, B);
    If H >= 0 Then I := AfterStmt(W, B, IndentOf(GetLine(W, H)));
  End
  Else I := AfterStmt(W, P, I);
  Closer := JovCloser(T, Op);
  If Closer Then
  Begin
    If StartsWord(T, 'TERM') Then I := 0
    Else
    Begin
      B := MatchOpen(W, L);
      If B >= 0 Then I := IndentOf(GetLine(W, B)) Else I := MaxI(0, I - TABSZ);
    End;
  End;
  WantIndent := I;
End;

{ frappe d'un caractere ; le mot END (ou TERM) acheve seul sur sa ligne
  revient aussitot au retrait du bloc qu'il ferme (comme le fait Entree) }
Procedure TypeChar(W : LongInt; C : Char);
Var S, T : String; Ind, Want : LongInt; Cl : Boolean;
Begin
  If DeleteSel(W) Then ;
  If Wins[W].CX >= MAXLEN Then Exit;
  S := PadTo(GetLine(W, Wins[W].CY), Wins[W].CX);
  If InsMode Or (Wins[W].CX >= Length(S)) Then
  Begin
    If Length(TrimR(S)) >= MAXLEN Then Exit;
    Insert(C, S, Wins[W].CX + 1);
  End
  Else S[Wins[W].CX + 1] := C;
  SetLine(W, Wins[W].CY, S);
  Inc(Wins[W].CX);
  If ((UpCase(C) = 'D') Or (UpCase(C) = 'M')) And (Wins[W].CX = Length(S)) Then
  Begin
    T := UpStr(Trim(S));
    If (T = 'END') Or (T = 'TERM') Then
    Begin
      Ind := IndentOf(S);
      Want := WantIndent(W, Wins[W].CY, Cl);
      If Cl And (Want >= 0) And (Want < Ind) Then
      Begin
        SetLine(W, Wins[W].CY, Copy(S, Ind - Want + 1, 255));
        Wins[W].CX := Wins[W].CX - (Ind - Want);
      End;
    End;
  End;
  ShowCursor(W);
End;

{ Entree : la ligne courante qui ferme un bloc (END, TERM) et qui est
  encore plus a droite que son ouverture y revient ; puis la ligne est
  coupee et la nouvelle ligne prend le retrait voulu (WantIndent) : un
  niveau de plus apres BEGIN ou apres un IF c ; FOR ... ; WHILE c ; ou
  ELSE qui laisse son instruction a la ligne suivante, le retrait du IF
  apres cette instruction, le retrait du BEGIN dans un bloc suspendu }
Procedure NewLine(W : LongInt);
Var S, Before, After : String; K, I, Ind, Want : LongInt; Cl : Boolean;
Begin
  If DeleteSel(W) Then ;
  S := GetLine(W, Wins[W].CY);
  Ind := IndentOf(S);
  If (Trim(Copy(S, 1, Wins[W].CX)) <> '') And (Ind < Length(S)) Then
  Begin
    Want := WantIndent(W, Wins[W].CY, Cl);
    If Cl And (Want >= 0) And (Want < Ind) Then
    Begin
      S := Copy(S, Ind - Want + 1, 255);
      SetLine(W, Wins[W].CY, S);
      Wins[W].CX := MaxI(0, Wins[W].CX - (Ind - Want));
    End;
  End;
  Before := TrimR(Copy(S, 1, Wins[W].CX));
  After := Trim(Copy(S, Wins[W].CX + 1, 255));
  K := IndentOf(S);
  If K > Wins[W].CX Then K := Wins[W].CX;
  I := Wins[W].CY + 1;
  If Not DocIns(W, I, After) Then Exit;
  SetLine(W, Wins[W].CY, Before);
  { retrait de la nouvelle ligne d'apres les lignes qui la precedent }
  If Trim(Before) <> '' Then
  Begin
    Want := WantIndent(W, I, Cl);
    If Want >= 0 Then K := Want;
  End;
  If K > MAXLEN - Length(After) Then K := MaxI(0, MAXLEN - Length(After));
  SetLine(W, I, Spaces(K) + After);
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
    If (Wins[W].CX <= Length(S)) And (Trim(Copy(S, 1, Wins[W].CX)) = '') And (Wins[W].CX >= TABSZ) Then
    Begin
      N := ((Wins[W].CX - 1) Mod TABSZ) + 1;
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
  N := TABSZ - (Wins[W].CX Mod TABSZ);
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
      If (S <> '') And (Length(S) + TABSZ <= MAXLEN) Then SetLine(W, K, Spaces(TABSZ) + S);
    End
    Else
    Begin
      N := MinI(TABSZ, IndentOf(S));
      If N > 0 Then SetLine(W, K, Copy(S, N + 1, 255));
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2)
  Else If D > 0 Then Wins[W].CX := Wins[W].CX + TABSZ
  Else Wins[W].CX := MaxI(0, Wins[W].CX - TABSZ);
  ClampCursor(W);
End;

{ commenter ou decommenter les lignes selectionnees : chaque ligne non
  vide devient "% ligne %", le "%" place au retrait le plus petit des
  lignes non vides. Un commentaire % ... % se ferme au % suivant : un %
  de la ligne est double ("%%" ferme un commentaire et en ouvre un autre,
  toute la ligne reste commentee, meme une chaine 'a%b' ou un
  commentaire " ... ") ; decommenter retire "%" en tete et "%" en fin de
  ligne et remet les % simples }
Function SwapCmt(S : String; On : Boolean) : String;
Var K : LongInt;
Begin
  If On Then
  Begin
    K := 1;
    While K <= Length(S) Do
    Begin
      If S[K] = '%' Then
      Begin
        If Length(S) < 255 Then Insert('%', S, K);
        K := K + 2;
      End
      Else Inc(K);
    End;
  End
  Else
  Begin
    K := 1;
    While K < Length(S) Do
    Begin
      If (S[K] = '%') And (S[K + 1] = '%') Then Delete(S, K, 1);
      Inc(K);
    End;
  End;
  SwapCmt := S;
End;

Procedure CommentBlock(W : LongInt; On : Boolean);
Var L1, L2, K, M, P, N : LongInt; S, T : String;
Begin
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
    S := TrimR(GetLine(W, K));
    If On Then
    Begin
      If (Trim(S) <> '') And (Length(S) + 6 <= MAXLEN) Then
      Begin
        T := SwapCmt(Copy(S, M + 1, 255), True);
        If M + Length(T) + 4 <= MAXLEN Then
          SetLine(W, K, Copy(PadTo(S, M), 1, M) + '% ' + T + ' %');
      End;
    End
    Else
    Begin
      P := IndentOf(S);
      T := Copy(S, P + 1, 255);
      N := Length(T);
      If (N >= 2) And (T[1] = '%') And (T[N] = '%') Then
      Begin
        T := Copy(T, 2, N - 2);
        If (T <> '') And (T[1] = ' ') Then Delete(T, 1, 1);
        If (T <> '') And (T[Length(T)] = ' ') Then Delete(T, Length(T), 1);
        SetLine(W, K, Spaces(P) + SwapCmt(T, False));
      End;
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2);
  ClampCursor(W);
End;

{ mot sous le curseur ; Path : caracteres d'un nom de fichier admis }
Function OkCh(C : Char; Path : Boolean) : Boolean;
Begin
  OkCh := IsIdCh(C) Or (C = '$') Or (Path And ((C = '.') Or (C = '\') Or (C = ':') Or (C = '-')));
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

{ aller a la parenthese correspondante }
Procedure GoMatch(W : LongInt);
Begin
  FindMatch(W);
  If MatchW <> W Then
  Begin
    StatusMsg := Acc('Pas de parenth^gse au curseur');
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
      Until (Length(Cur) Mod TABSZ = 0) Or (Length(Cur) >= MAXLEN);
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
{ Fenetre Messages et diagnostics de JOVIALC                               }
{ ==================================================================== }

Var DiagDir : String;                  { repertoire courant de JOVIALC (chemins relatifs) }

Procedure MsgClear;
Begin
  MsgCount := 0;
  MsgSel := -1;
  NMsgFiles := 0;
End;

Function AddMsgFile(N : String) : LongInt;
Var K : LongInt;
Begin
  K := FileIdx(N);
  If (K < 0) And (NMsgFiles < MAXMF) Then
  Begin
    MsgFiles[NMsgFiles] := N;
    K := NMsgFiles;
    Inc(NMsgFiles);
  End;
  AddMsgFile := K;
End;

Procedure MsgAdd(S : String; Kind, F, L, C : LongInt);
Begin
  If MsgCount >= MAXMSG Then Exit;
  MsgText[MsgCount] := S;
  MsgKind[MsgCount] := Kind;
  MsgFile[MsgCount] := F;
  MsgLine[MsgCount] := L;
  MsgCol[MsgCount] := C;
  Inc(MsgCount);
End;

{ Analyse d'une ligne de la sortie de JOVIALC (contrat) :
    CHEMIN(ligne,col): erreur: message
    CHEMIN(ligne,col): avertissement: message
    JOVIALC: erreur: message              (sans position)
    JOVLIB(ligne,col): erreur: message      (bibliotheque integree)
    Compilation reussie : 0 erreur(s), 1 avertissement(s) ...   (bilan)
  Rend le genre (MK_*) ; Fi, Ln, Cl : chemin, ligne, colonne (0 : aucune) ;
  Cd : code eventuel ("erreur E123: ...") ; Tx : message. Accepte aussi
  "error"/"warning", "CHEMIN(ligne)" et "CHEMIN:ligne:col: erreur: ...". }
Function ParseDiag(S : String; Var Fi : String; Var Ln, Cl : LongInt; Var Cd, Tx : String) : LongInt;
Const
  NKW = 5;
  KwTxt : Array[1..NKW] Of String[20] = (': erreur fatale', ': erreur', ': avertissement', ': error', ': warning');
  KwKind : Array[1..NKW] Of LongInt = (MK_ERR, MK_ERR, MK_WARN, MK_ERR, MK_WARN);
Var P, K, Q, E, V, I, N : LongInt; U, Head, Pos2 : String; Kind : LongInt;
Begin
  ParseDiag := MK_INFO;
  Fi := ''; Ln := 0; Cl := 0; Cd := ''; Tx := Trim(S);
  U := LowStr(S);
  Kind := MK_INFO; P := 0; Q := 0;
  For I := 1 To NKW Do
    If Kind = MK_INFO Then
    Begin
      K := Pos(KwTxt[I], U);
      If K > 0 Then
      Begin
        Q := K + Length(KwTxt[I]);
        { le mot doit finir la (pas "erreurs") }
        If (Q > Length(U)) Or (U[Q] = ':') Or (U[Q] = ' ') Then
        Begin
          Kind := KwKind[I];
          P := K;
        End;
      End;
    End;
  If Kind = MK_INFO Then
  Begin
    { bilan : "n erreur(s), m avertissement(s)" (ou "Compilation reussie/echouee") }
    K := Pos('erreur(s)', U);
    If (K > 0) And (Pos('avertissement(s)', U) > 0) Then
    Begin
      Q := K - 1;
      While (Q > 0) And (U[Q] = ' ') Do Dec(Q);
      N := 0; V := 1; E := 0;
      While (Q > 0) And IsDigit(U[Q]) Do
      Begin
        N := N + (Ord(U[Q]) - 48) * V;
        V := V * 10;
        Inc(E);
        Dec(Q);
      End;
      If E > 0 Then
      Begin
        If N = 0 Then ParseDiag := MK_OK Else ParseDiag := MK_FAIL;
        Exit;
      End;
    End;
    If Pos('compilation ', U) = 1 Then
    Begin
      If (Pos('compilation r', U) = 1) And (Pos('ussi', U) > 0) Then ParseDiag := MK_OK
      Else If Pos('chou', U) > 0 Then ParseDiag := MK_FAIL;
    End;
    Exit;
  End;
  Head := Copy(S, 1, P - 1);
  { code eventuel entre le mot et les deux-points }
  K := Q;
  If (K <= Length(S)) And (S[K] = ' ') Then
  Begin
    While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
    E := K;
    While (E <= Length(S)) And (S[E] <> ':') And (S[E] <> ' ') Do Inc(E);
    If (E <= Length(S)) And (S[E] = ':') And (E > K) Then
    Begin
      Cd := UpStr(Copy(S, K, E - K));
      K := E + 1;
    End
    Else K := Q;
  End
  Else If (K <= Length(S)) And (S[K] = ':') Then Inc(K);
  Tx := Trim(Copy(S, K, 255));
  { position : CHEMIN(ligne,col), CHEMIN(ligne) ou CHEMIN:ligne:col }
  Head := TrimR(Head);
  If (Head <> '') And (Head[Length(Head)] = ')') Then
  Begin
    K := Length(Head);
    While (K > 0) And (Head[K] <> '(') Do Dec(K);
    If K > 0 Then
    Begin
      Pos2 := Copy(Head, K + 1, Length(Head) - K - 1);
      Fi := Trim(Copy(Head, 1, K - 1));
      Q := Pos(',', Pos2);
      If Q > 0 Then
      Begin
        Val(Trim(Copy(Pos2, 1, Q - 1)), V, E);
        If E = 0 Then Ln := V;
        Val(Trim(Copy(Pos2, Q + 1, 255)), V, E);
        If E = 0 Then Cl := V;
      End
      Else
      Begin
        Val(Trim(Pos2), V, E);
        If E = 0 Then Ln := V;
      End;
    End;
  End
  Else If (Length(Head) > 3) And IsDigit(Head[Length(Head)]) Then
  Begin
    { style GNAT : FICHIER:12:5 }
    K := Length(Head);
    While (K > 2) And (Head[K] <> ':') Do Dec(K);
    Val(Copy(Head, K + 1, 255), V, E);
    If (K > 2) And (E = 0) Then
    Begin
      Q := K - 1;
      While (Q > 2) And (Head[Q] <> ':') Do Dec(Q);
      If (Q > 2) And (Q < K - 1) Then
      Begin
        Val(Copy(Head, Q + 1, K - Q - 1), N, E);
        If E = 0 Then
        Begin
          Ln := N; Cl := V; Fi := Trim(Copy(Head, 1, Q - 1));
        End
        Else
        Begin
          Ln := V; Fi := Trim(Copy(Head, 1, K - 1));
        End;
      End
      Else
      Begin
        Ln := V; Fi := Trim(Copy(Head, 1, K - 1));
      End;
    End
    Else Fi := Head;
  End
  Else If (UpStr(Head) <> 'JOVIALC') And (UpStr(Head) <> 'JOVIALC.EXE') Then Fi := Head;
  ParseDiag := Kind;
End;

{ ajouter une ligne de JOVIALC a la fenetre Messages (chemins abreges en
  NOM.JOV) ; rend le genre }
Function AddCompilerLine(S : String) : LongInt;
Var Kind, Ln, Cl, F : LongInt; Fi, Cd, Tx, T : String;
Begin
  Kind := ParseDiag(S, Fi, Ln, Cl, Cd, Tx);
  AddCompilerLine := Kind;
  If (Kind = MK_ERR) Or (Kind = MK_WARN) Then
  Begin
    F := -1;
    If Kind = MK_ERR Then T := 'erreur' Else T := 'avertissement';
    If Cd <> '' Then T := T + ' ' + Cd;
    If UpStr(Fi) = 'JOVLIB' Then
    Begin
      { bibliotheque integree a JOVIALC : pas de fichier a ouvrir }
      If Ln > 0 Then T := 'JOVLIB(' + IStr(Ln) + ',' + IStr(Cl) + '): ' + T + ': ' + Tx
      Else T := 'JOVLIB: ' + T + ': ' + Tx;
      MsgAdd(T, Kind, -1, -1, 0);
      Exit;
    End;
    { chemin relatif (JOVIALC sans /FULLPATHS) : relatif au repertoire de JOVIALC }
    If (Fi <> '') And (Pos(':', Fi) = 0) And (Fi[1] <> '\') Then Fi := DiagDir + Fi;
    If Fi <> '' Then F := AddMsgFile(FullPath(Fi));
    If Fi = '' Then T := 'JOVIALC: ' + T + ': ' + Tx
    Else If Ln > 0 Then T := NameOf(Fi) + '(' + IStr(Ln) + ',' + IStr(Cl) + '): ' + T + ': ' + Tx
    Else T := NameOf(Fi) + ': ' + T + ': ' + Tx;
    If Ln <= 0 Then Ln := -1;
    MsgAdd(T, Kind, F, Ln, Cl);
  End
  Else If Trim(S) <> '' Then MsgAdd(TrimR(S), Kind, -1, -1, 0);
End;

Procedure ShowMessages;
Var W : LongInt;
Begin
  If TestMode Then Exit;
  If MsgWin < 0 Then
  Begin
    W := NewWin(WK_MSG);
    If W < 0 Then Exit;
    MsgWin := W;
    Wins[W].X := 0; Wins[W].W := CW;
    Wins[W].H := MaxI(100, AreaH Div 3);
    Wins[W].Y := MaxI(0, AreaH - Wins[W].H);
    UpdateWinMenu;
  End;
  Wins[MsgWin].TopL := 0;
  Activate(MsgWin);
End;

{ faire voir la ligne selectionnee de la fenetre Messages }
Procedure MsgScroll;
Begin
  If (MsgWin >= 0) And (MsgSel >= 0) Then
  Begin
    If MsgSel < Wins[MsgWin].TopL Then Wins[MsgWin].TopL := MsgSel;
    If MsgSel >= Wins[MsgWin].TopL + Rows(MsgWin) Then Wins[MsgWin].TopL := MsgSel - Rows(MsgWin) + 1;
  End;
End;

{ aller au fichier, a la ligne et a la colonne du message I }
Procedure MsgGo(I : LongInt);
Var W : LongInt; N : String;
Begin
  If (I < 0) Or (I >= MsgCount) Then Exit;
  StatusMsg := MsgText[I];
  If (MsgFile[I] < 0) Or (MsgLine[I] < 1) Then
  Begin
    RedrawStatus;
    Exit;
  End;
  N := MsgFiles[MsgFile[I]];
  W := FindDoc(N);
  If W < 0 Then W := OpenDoc(N, False);
  If W < 0 Then Exit;
  { la fenetre du source s'arrete au-dessus de la fenetre Messages, qui
    reste visible (erreur suivante : F8 ou double-clic) }
  If (MsgWin >= 0) And Wins[MsgWin].Used And Not Wins[W].Max And Not Wins[MsgWin].Max Then
    If (Wins[W].Y < Wins[MsgWin].Y + Wins[MsgWin].H) And (Wins[W].Y + Wins[W].H > Wins[MsgWin].Y) And
       (Wins[MsgWin].Y >= 120) Then
    Begin
      { trop bas (mosaique) : la fenetre remonte pour garder au moins 150
        points de haut au-dessus des messages }
      If Wins[MsgWin].Y - Wins[W].Y < 150 Then Wins[W].Y := MaxI(0, Wins[MsgWin].Y - 150);
      Wins[W].H := Wins[MsgWin].Y - Wins[W].Y;
    End;
  Activate(W);
  GotoLineCol(W, MsgLine[I], MsgCol[I]);
  StatusMsg := MsgText[I];
End;

{ F8 / Maj+F8 : diagnostic suivant ou precedent qui a une position }
Procedure NextDiag(Dir : LongInt);
Var K, I : LongInt;
Begin
  If MsgCount = 0 Then
  Begin
    StatusMsg := Acc('Aucun message : compilez d''abord (F9)');
    RedrawStatus;
    Exit;
  End;
  I := MsgSel;
  For K := 1 To MsgCount Do
  Begin
    I := I + Dir;
    If I >= MsgCount Then I := 0;
    If I < 0 Then I := MsgCount - 1;
    If (MsgLine[I] >= 1) And ((MsgKind[I] = MK_ERR) Or (MsgKind[I] = MK_WARN)) Then
    Begin
      MsgSel := I;
      MsgScroll;
      MsgGo(I);
      Exit;
    End;
  End;
  StatusMsg := Acc('Aucune erreur ni aucun avertissement ^a atteindre');
  RedrawStatus;
End;

{ ==================================================================== }
{ Reglages (JOVDEV.INI) et fichiers recents                              }
{ ==================================================================== }

Var
  WinPosX, WinPosY, WinPosW, WinPosH : LongInt;   { position enregistree de la fenetre }
  JvcFixed : String;                              { chemin de JOVIALC choisi dans les Options }
  OptNoWarn, OptNoChecks : Boolean;                { /NOWARN, /NOCHECKS }
  OptStack : LongInt;                              { /STACK:octets (0 : valeur de JOVIALC) }

Procedure BuildRecentMenu; Forward;

Procedure AddRecent(N : String);
Var K, J : LongInt;
Begin
  If N = '' Then Exit;
  J := MAXREC;
  For K := 1 To MAXREC Do
    If Recent[K] = N Then J := K;
  For K := J DownTo 2 Do Recent[K] := Recent[K - 1];
  Recent[1] := N;
  BuildRecentMenu;
End;

Function BoolStr(B : Boolean) : String;
Begin
  If B Then BoolStr := '1' Else BoolStr := '0';
End;

Procedure IniSave;
Var F : Text; K : LongInt; Swp : Array[0..8] Of LongInt;
Begin
  If TestMode Or (IniPath = '') Then Exit;
  If (Frame <> 0) And (WinQueryWindowPos(Frame, LongInt(@Swp)) <> 0) Then
    If (Swp[0] And $400) = 0 Then
    Begin
      { pas pendant la reduction en icone }
      WinPosX := Swp[4]; WinPosY := Swp[3]; WinPosW := Swp[2]; WinPosH := Swp[1];
    End;
  Assign(F, IniPath);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then
  Begin
    { repertoire du programme en lecture seule : repertoire de travail }
    IniPath := WorkDir + 'JOVDEV.INI';
    Assign(F, IniPath);
    {$I-} Rewrite(F); {$I+}
    If IOResult <> 0 Then Exit;
  End;
  WriteLn(F, '; Jovial Developer - reglages');
  WriteLn(F, 'Cible=', TargetOpt(Target));
  WriteLn(F, 'Inclure=', OptInc);
  WriteLn(F, 'LimiteErreurs=', OptErrLim);
  WriteLn(F, 'Sortie=', OptOut);
  WriteLn(F, 'Autres=', OptExtra);
  WriteLn(F, 'Pause=', BoolStr(OptPause));
  WriteLn(F, 'Parametres=', RunParams);
  WriteLn(F, 'Jovialc=', JvcFixed);
  WriteLn(F, 'SansAvertissements=', BoolStr(OptNoWarn));
  WriteLn(F, 'SansControles=', BoolStr(OptNoChecks));
  WriteLn(F, 'Pile=', OptStack);
  WriteLn(F, 'Outils=', BoolStr(ShowTool));
  WriteLn(F, 'Etat=', BoolStr(ShowStatus));
  WriteLn(F, 'Numeros=', BoolStr(ShowLines));
  WriteLn(F, 'Fenetre=', WinPosX, ',', WinPosY, ',', WinPosW, ',', WinPosH);
  WriteLn(F, 'Dossier=', DlgDir);
  For K := 1 To MAXREC Do
    If Recent[K] <> '' Then WriteLn(F, 'Recent', K, '=', Recent[K]);
  Close(F);
End;

Procedure IniLoad;
Var F : Text; S, Key, V : String; P, N, E, K : LongInt; A : Array[0..3] Of LongInt;
Begin
  IniPath := ExeDir + 'JOVDEV.INI';
  If Not FileExists(IniPath) And FileExists(WorkDir + 'JOVDEV.INI') Then IniPath := WorkDir + 'JOVDEV.INI';
  Assign(F, IniPath);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    P := Pos('=', S);
    If (P = 0) Or (S[1] = ';') Then Continue;
    Key := UpStr(Trim(Copy(S, 1, P - 1)));
    V := Trim(Copy(S, P + 1, 255));
    Val(V, N, E);
    If E <> 0 Then N := 0;
    If Key = 'CIBLE' Then
    Begin
      V := UpStr(V);
      If (V = 'WIN') Or (V = 'WIN32') Then Target := TG_WIN Else If V = 'DOS' Then Target := TG_DOS Else Target := TG_OS2;
    End
    Else If Key = 'INCLURE' Then OptInc := V
    Else If Key = 'LIMITEERREURS' Then
    Begin
      If (N >= 1) And (N <= 1000) Then OptErrLim := N;
    End
    Else If Key = 'SORTIE' Then OptOut := V
    Else If Key = 'AUTRES' Then OptExtra := V
    Else If Key = 'PAUSE' Then OptPause := N <> 0
    Else If Key = 'PARAMETRES' Then RunParams := V
    Else If Key = 'JOVIALC' Then JvcFixed := V
    Else If Key = 'SANSAVERTISSEMENTS' Then OptNoWarn := N <> 0
    Else If Key = 'SANSCONTROLES' Then OptNoChecks := N <> 0
    Else If Key = 'PILE' Then
    Begin
      If (N = 0) Or ((N >= 4096) And (N <= 16777216)) Then OptStack := N;
    End
    Else If Key = 'OUTILS' Then ShowTool := N <> 0
    Else If Key = 'ETAT' Then ShowStatus := N <> 0
    Else If Key = 'NUMEROS' Then ShowLines := N <> 0
    Else If Key = 'DOSSIER' Then DlgDir := V
    Else If Key = 'FENETRE' Then
    Begin
      For K := 0 To 3 Do
      Begin
        P := Pos(',', V);
        If P = 0 Then P := Length(V) + 1;
        Val(Trim(Copy(V, 1, P - 1)), A[K], E);
        If E <> 0 Then A[K] := -1;
        V := Copy(V, P + 1, 255);
      End;
      WinPosX := A[0]; WinPosY := A[1]; WinPosW := A[2]; WinPosH := A[3];
    End
    Else If (Copy(Key, 1, 6) = 'RECENT') And (Length(Key) = 7) Then
    Begin
      K := Ord(Key[7]) - 48;
      If (K >= 1) And (K <= MAXREC) Then Recent[K] := UpStr(V);
    End;
  End;
  Close(F);
End;

{ ==================================================================== }
{ Projet (.JVP)                                                         }
{ ==================================================================== }
{ Fichier texte :
    ; Jovial Developer - projet
    Cible=OS2
    Sortie=BONJOUR.EXE
    Principal=BONJOUR.JOV
    Fichier=BONJOUR.JOV
    Fichier=OUTILS.JOV
    Fichier=NAVCONST.CPL
  Les chemins sont relatifs au repertoire du projet ; Principal (le
  programme principal, le premier source donne a JOVIALC) est facultatif :
  sans lui, le premier source du projet qui contient PROGRAM (ou MODULE).
  Les autres sources .JOV/.J73 du projet sans PROGRAM sont lies au
  programme ; les COMPOOL (.CPL) sont lus par JOVIALC a la directive
  !COMPOOL. }

Function ProjHas(N : String) : Boolean;
Var K : LongInt;
Begin
  ProjHas := False;
  For K := 1 To ProjN Do
    If ProjF[K] = N Then ProjHas := True;
End;

Function ProjSave : Boolean;
Var F : Text; K : LongInt; D : String;
Begin
  ProjSave := False;
  If ProjName = '' Then Exit;
  D := DirOf(ProjName);
  Assign(F, ProjName);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Impossible d''^ecrire le projet ') + ProjName + '.', 'Projet', MB_OK Or MB_ERROR);
    Exit;
  End;
  WriteLn(F, '; Jovial Developer - projet');
  WriteLn(F, 'Cible=', TargetOpt(Target));
  WriteLn(F, 'Sortie=', ProjOut);
  WriteLn(F, 'Principal=', RelTo(ProjMain, D));
  For K := 1 To ProjN Do WriteLn(F, 'Fichier=', RelTo(ProjF[K], D));
  Close(F);
  ProjSave := IOResult = 0;
End;

Procedure SetTarget(T : LongInt); Forward;

Function ProjLoad(N : String) : Boolean;
Var F : Text; S, Key, V, D : String; P : LongInt;
Begin
  ProjLoad := False;
  N := FullPath(N);
  Assign(F, N);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Projet introuvable : ') + N, 'Projet', MB_OK Or MB_ERROR);
    Exit;
  End;
  ProjName := N; ProjN := 0; ProjOut := ''; ProjMain := '';
  D := DirOf(N);
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    P := Pos('=', S);
    If (P = 0) Or (S[1] = ';') Then Continue;
    Key := UpStr(Trim(Copy(S, 1, P - 1)));
    V := Trim(Copy(S, P + 1, 255));
    If Key = 'CIBLE' Then
    Begin
      V := UpStr(V);
      If (V = 'WIN') Or (V = 'WIN32') Then SetTarget(TG_WIN) Else If V = 'DOS' Then SetTarget(TG_DOS)
      Else SetTarget(TG_OS2);
    End
    Else If Key = 'SORTIE' Then ProjOut := V
    Else If (Key = 'PRINCIPAL') And (V <> '') Then
    Begin
      If (Pos(':', V) = 0) And (V[1] <> '\') Then V := D + V;
      ProjMain := FullPath(V);
    End
    Else If (Key = 'FICHIER') And (V <> '') And (ProjN < MAXPF) Then
    Begin
      If (Pos(':', V) = 0) And (V[1] <> '\') Then V := D + V;
      Inc(ProjN);
      ProjF[ProjN] := FullPath(V);
    End;
  End;
  Close(F);
  ProjLoad := True;
End;

{ ==================================================================== }
{ Compilation (JOVIALC.EXE en asynchrone) et execution                     }
{ ==================================================================== }

Var
  RunKind : LongInt;                   { travail de JOVIALC en cours (RK_*) }
  CompPid, CompT0, CompKillT : LongInt;
  CompCancel, CompKilled, PendRun : Boolean;
  CompOutN : String;                   { sortie standard de JOVIALC (JOVDEVOU.TXT) }
  CompOutF : File;
  CompFiles : Array[1..MAXPF] Of String;
  CompN : LongInt;
  CompDir : String;                    { repertoire courant de JOVIALC (source principal) }
  CompExe : String;
  CompNote : String;                   { remarque de l'EDI sur la compilation (corps choisi...) }
  { derniere compilation }
  LastOk, LastDone : Boolean;
  LastKind, LastCode, LastErrs, LastWarns, LastTime, LastSeq, LastTarget, LastLines, LastSize : LongInt;
  LastExe, LastSig, LastCmd, LastBilan : String;
  CompSig : String;

{ --- ligne de commande de JOVIALC : ArgBuf = "programme#0arguments#0#0" ;
  les arguments peuvent depasser 255 caracteres --- }
Procedure ArgBegin(Prog : String);
Begin
  PutZ(LongInt(@ArgBuf), Prog);
  ArgStart0 := Length(Prog) + 1;
  ArgLen := ArgStart0;
  ArgBuf[ArgLen] := 0;
  ArgBuf[ArgLen + 1] := 0;
End;

Procedure ArgAdd(S : String);
Var K : LongInt;
Begin
  If S = '' Then Exit;
  If ArgLen > ArgStart0 Then S := ' ' + S;
  For K := 1 To Length(S) Do
    If ArgLen < SizeOf(ArgBuf) - 3 Then
    Begin
      ArgBuf[ArgLen] := Ord(S[K]);
      Inc(ArgLen);
    End;
  ArgBuf[ArgLen] := 0;
  ArgBuf[ArgLen + 1] := 0;
End;

{ les arguments (255 premiers caracteres) }
Function ArgText : String;
Var S : String; K : LongInt;
Begin
  S := '';
  K := ArgStart0;
  While (K < ArgLen) And (Length(S) < 255) Do
  Begin
    S := S + Chr(ArgBuf[K]);
    Inc(K);
  End;
  ArgText := S;
End;

{ un nom qui contient des blancs est mis entre guillemets }
Function QuoteArg(S : String) : String;
Begin
  If Pos(' ', S) > 0 Then QuoteArg := '"' + S + '"' Else QuoteArg := S;
End;

{ genre d'un source Jovial d'apres ses lignes de code (CodeOf, en
  MAJUSCULES) : MD_PROGRAM des qu'une ligne declare le programme
  principal (PROGRAM nom, START PROGRAM nom, ou MODULE nom du dialecte
  de DEV-COOLS), MD_INC pour un COMPOOL (START COMPOOL nom, COMPOOL nom
  en tete), MD_SUBS s'il contient une procedure (PROC, DEF PROC,
  PROCEDURE, FUNCTION) sans programme ; KindScan est appele pour chaque
  ligne et rend vrai quand le genre est connu }
Function KindScan(T : String; Var Kd : LongInt) : Boolean;
Begin
  KindScan := False;
  If T = '' Then Exit;
  If StartsWord(T, 'START') Then T := Trim(Copy(T, 6, 255));
  If StartsWord(T, 'PROGRAM') Or StartsWord(T, 'MODULE') Then
  Begin
    Kd := MD_PROGRAM;
    KindScan := True;
    Exit;
  End;
  If StartsWord(T, 'COMPOOL') Then
  Begin
    Kd := MD_INC;
    KindScan := True;
    Exit;
  End;
  If (Kd = MD_NONE) And (StartsWord(T, 'PROC') Or StartsWord(T, 'DEF') Or StartsWord(T, 'PROCEDURE') Or
     StartsWord(T, 'FUNCTION')) Then Kd := MD_SUBS;
End;

{ COMPOOL (.CPL, .CMP) : jamais donne a JOVIALC, qui le lit lui-meme a
  la directive !COMPOOL }
Function IsIncFile(N : String) : Boolean;
Var E : String;
Begin
  E := ExtOf(N);
  IsIncFile := (E = '.CPL') Or (E = '.CMP');
End;

{ genre du source du document W }
Function DocModKind(W : LongInt) : LongInt;
Var K, St, Kd : LongInt; S : String;
Begin
  DocModKind := MD_NONE;
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Then Exit;
  If (Wins[W].FileName <> '') And IsIncFile(Wins[W].FileName) Then
  Begin
    DocModKind := MD_INC;
    Exit;
  End;
  Kd := MD_NONE;
  St := ST_NORMAL;
  For K := 0 To MinI(Wins[W].NLines, 4000) - 1 Do
  Begin
    S := GetLine(W, K);
    If KindScan(CodeOfSt(S, St), Kd) Then Break;
    St := LexLine(S, St, False);
  End;
  DocModKind := Kd;
End;

{ fichier Jovial edite par l'EDI (.JOV, .J73 ; .CPL et .CMP : COMPOOL) ? }
Function IsJovFile(N : String) : Boolean;
Var E : String;
Begin
  E := ExtOf(N);
  IsJovFile := (E = '.JOV') Or (E = '.J73') Or (E = '.CPL') Or (E = '.CMP');
End;

{ source Jovial que l'on donne a JOVIALC (.JOV, .J73) ? }
Function IsJovSrc(N : String) : Boolean;
Var E : String;
Begin
  E := ExtOf(N);
  IsJovSrc := (E = '.JOV') Or (E = '.J73');
End;

{ genre du source du fichier N : document ouvert, sinon lecture du
  fichier }
Function ModKindOf(N : String) : LongInt;
Var W, K, St, Kd : LongInt; S : String;
Begin
  W := FindDoc(N);
  If W >= 0 Then
  Begin
    ModKindOf := DocModKind(W);
    Exit;
  End;
  If IsIncFile(N) Then
  Begin
    ModKindOf := MD_INC;
    Exit;
  End;
  Kd := MD_NONE;
  ModKindOf := MD_NONE;
  If Not ROpen(N) Then Exit;
  St := ST_NORMAL;
  K := 0;
  While (K < 4000) And RLine(S) Do
  Begin
    If KindScan(CodeOfSt(S, St), Kd) Then Break;
    St := LexLine(S, St, False);
    Inc(K);
  End;
  RClose;
  ModKindOf := Kd;
End;

Function KindWord(K : LongInt) : String;
Begin
  Case K Of
    MD_PROGRAM : KindWord := 'programme principal';
    MD_SUBS : KindWord := Acc('source de proc^edures externes');
    MD_INC : KindWord := 'COMPOOL';
  Else
    KindWord := 'fichier';
  End;
End;

{ repertoires des COMPOOL (/I:) : ceux des Options, puis ceux des
  fichiers Jovial ouverts qui ne sont pas dans le repertoire du source
  compile (JOVIALC y trouve ainsi un COMPOOL ouvert depuis un autre
  repertoire) ; separes par des points-virgules }
{ repertoire sans "\" final (sauf la racine "C:\") : JOVIALC recoit
  /I:"C:\LIB;D:\MES UNITES" ; un "\" devant le guillemet fermant
  serait lu comme un guillemet echappe par les programmes C }
Function NoSlash(T : String) : String;
Begin
  If (Length(T) > 3) And (T[Length(T)] = '\') Then Delete(T, Length(T), 1);
  NoSlash := T;
End;

Function IncList : String;
Var D, T, R : String; K, J : LongInt;
Begin
  R := '';
  D := Trim(OptInc);
  While D <> '' Do
  Begin
    K := 1;
    While (K <= Length(D)) And (D[K] <> ';') And (D[K] <> ',') Do Inc(K);
    T := NoSlash(Trim(Copy(D, 1, K - 1)));
    If (T <> '') And (Length(R) + Length(T) < 240) Then
    Begin
      If R <> '' Then R := R + ';';
      R := R + T;
    End;
    D := Trim(Copy(D, K + 1, 255));
  End;
  For J := 0 To MAXWIN - 1 Do
    If Wins[J].Used And (Wins[J].Kind = WK_EDIT) And (Wins[J].Caption = '') And (Wins[J].FileName <> '') And
       IsJovFile(Wins[J].FileName) Then
    Begin
      T := DirOf(Wins[J].FileName);
      If (T <> '') And (UpStr(T) <> UpStr(CompDir)) Then T := NoSlash(T) Else T := '';
      If (T <> '') And (Pos(UpStr(';' + T + ';'), UpStr(';' + R + ';')) = 0) And
         (Length(R) + Length(T) < 240) Then
      Begin
        If R <> '' Then R := R + ';';
        R := R + T;
      End;
    End;
  IncList := R;
End;

{ options de JOVIALC tirees des reglages (contrat) ; Syntax : /SYNTAX
  (pas de /O:) ; le source est ajoute ensuite }
Procedure BuildJvcArgs(Syntax : Boolean; OutN : String);
Var T : String;
Begin
  ArgAdd('/NOLOGO');
  ArgAdd('/PRG');
  ArgAdd('/FULLPATHS');
  ArgAdd('/ERRLIMIT:' + IStr(OptErrLim));
  ArgAdd('/T:' + TargetOpt(Target));
  If Syntax Then ArgAdd('/SYNTAX') Else ArgAdd('/O:' + QuoteArg(OutN));
  If OptNoWarn Then ArgAdd('/NOWARN');
  If OptNoChecks Then ArgAdd('/NOCHECKS');
  If (OptStack > 0) And Not Syntax Then ArgAdd('/STACK:' + IStr(OptStack));
  { repertoires des COMPOOL (/I:), separes par des points-virgules }
  T := IncList;
  If T <> '' Then ArgAdd('/I:' + QuoteArg(T));
  { hors contrat : seulement si l'utilisateur les demande }
  If Trim(OptExtra) <> '' Then ArgAdd(Trim(OptExtra));
End;

Function KindName(K : LongInt) : String;
Begin
  If K = RK_SYNTAX Then KindName := Acc('V^erification de la syntaxe') Else KindName := 'Compilation';
End;

Procedure CompBoxOpen; Forward;
Procedure CompBoxClose; Forward;
Procedure CompileDone(Code, Term : LongInt); Forward;

{ le fichier N peut-il etre (re)cree ? absent, ou efface avec succes
  (un fichier du CD-ROM ou un programme en cours d'execution ne peut pas
  etre remplace) }
Function CanReplace(N : String) : Boolean;
Var F : File;
Begin
  CanReplace := True;
  If Not FileExists(N) Then Exit;
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  CanReplace := IOResult = 0;
End;

Procedure SetWait(On : Boolean);
Begin
  If TestMode Then Exit;
  If On Then Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_WAIT, 0))
  Else Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_ARROW, 0));
End;

{ chemin de JOVIALC.EXE : choisi dans les Options, sinon a cote de l'EDI,
  sinon C:\JOVIALC.EXE, sinon dans un repertoire du PATH }
Function FindJvc : String;
Var P, D : String; K : LongInt;
Begin
  FindJvc := '';
  If (JvcFixed <> '') And FileExists(JvcFixed) Then FindJvc := JvcFixed
  Else If FileExists(ExeDir + 'JOVIALC.EXE') Then FindJvc := ExeDir + 'JOVIALC.EXE'
  Else If FileExists('C:\JOVIALC.EXE') Then FindJvc := 'C:\JOVIALC.EXE'
  Else
  Begin
    P := GetEnv('PATH');
    While P <> '' Do
    Begin
      K := Pos(';', P);
      If K = 0 Then K := Length(P) + 1;
      D := Trim(Copy(P, 1, K - 1));
      Delete(P, 1, K);
      If D = '' Then Continue;
      If D[Length(D)] <> '\' Then D := D + '\';
      If FileExists(D + 'JOVIALC.EXE') Then
      Begin
        FindJvc := UpStr(D) + 'JOVIALC.EXE';
        Exit;
      End;
    End;
  End;
End;

{ se placer dans le repertoire D (lecteur compris) }
Procedure GoDir(D : String);
Begin
  If (Length(D) >= 2) And (D[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(D[1])) - 64);
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  If D <> '' Then Dummy := DosSetCurrentDir(Z(D));
End;

{ lancer JOVIALC (arguments deja dans ArgBuf) en asynchrone, sortie
  standard dans CompOutN ; faux si impossible }
Function LaunchJvc(Kind : LongInt; Jvc : String) : Boolean;
Var R, K, H : LongInt; Res : Array[0..1] Of LongInt; PL : PLong;
Begin
  LaunchJvc := False;
  CompOutN := WorkDir + 'JOVDEVOU.TXT';
  Assign(CompOutF, CompOutN);
  {$I-} Rewrite(CompOutF, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer ') + CompOutN + '.', KindName(Kind), MB_OK Or MB_ERROR);
    Exit;
  End;
  { progression : signature de l'EDI et zeros (JOVIALC ecrit la sienne) }
  If PrgMem <> 0 Then
  Begin
    For K := 0 To 31 Do WrL(PrgMem + K * 4, 0);
    WrL(PrgMem, PRG_SIG);
  End;
  CompLastCnt := -1; CompLastPaint := 0;
  RunKind := Kind;
  CompCancel := False; CompKilled := False;
  If CompDir <> '' Then GoDir(CompDir);
  { sortie standard de JOVIALC -> fichier (heritee par le processus fils) }
  PL := @CompOutF;
  H := PL^;
  Dummy := SetStdHandle(-11, H);
  Res[0] := 0; Res[1] := 0;
  CompT0 := KTicks;
  { EXEC_ASYNCRESULT : la fin est lue par DosWaitChild (minuterie 7) }
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Jvc));
  Dummy := SetStdHandle(-11, 0);
  GoDir(WorkDir);
  If R <> 0 Then
  Begin
    Close(CompOutF);
    If IOResult <> 0 Then ;
    RunKind := RK_NONE;
    ShowMsg(Acc('Impossible de lancer ') + Jvc + ' (erreur ' + IStr(R) + ').', KindName(Kind), MB_OK Or MB_ERROR);
    Exit;
  End;
  CompPid := Res[0];
  CompBusy := True;
  LaunchJvc := True;
  SetWait(True);
  CompBoxOpen;
  Dummy := WinStartTimer(Hab, Client, 7, 100);
  RedrawToolbar;
  RedrawStatus;
End;

Function FindDocOrFile(N : String) : Boolean;
Begin
  FindDocOrFile := (N <> '') And ((FindDoc(N) >= 0) Or FileExists(N));
End;

Procedure CompAddFile(N : String);
Var K : LongInt;
Begin
  If (N = '') Or (CompN >= MAXPF) Then Exit;
  For K := 1 To CompN Do
    If CompFiles[K] = N Then Exit;
  Inc(CompN);
  CompFiles[CompN] := N;
End;

Var
  CompForceSyntax : Boolean;           { pas de programme principal : verification seulement }
  { Compiler tout : suite d'appels de JOVIALC (un par fichier) }
  BatchF : Array[1..MAXPF] Of String;
  BatchK : Array[1..MAXPF] Of LongInt; { RK_SYNTAX ou RK_COMPILE }
  BatchN, BatchI : LongInt;            { BatchN = 0 : pas de suite en cours }
  BatchErrs, BatchWarns, BatchT0, BatchLines : LongInt;
  BatchOk : Boolean;
  BatchExe : String;

{ programme principal du projet : Principal=, sinon le premier source
  qui contient PROGRAM (ou MODULE) parmi ses fichiers ; '' : aucun }
Function ProjMainModule : String;
Var K : LongInt;
Begin
  ProjMainModule := '';
  If (ProjMain <> '') And ProjHas(ProjMain) Then
  Begin
    ProjMainModule := ProjMain;
    Exit;
  End;
  For K := 1 To ProjN Do
    If IsJovSrc(ProjF[K]) And (ModKindOf(ProjF[K]) = MD_PROGRAM) Then
    Begin
      ProjMainModule := ProjF[K];
      Exit;
    End;
End;

{ le programme principal ouvert le plus recemment actif ('' : aucun) }
Function OpenMainModule : String;
Var K, W : LongInt;
Begin
  OpenMainModule := '';
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    If (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And (Wins[W].FileName <> '') And
       IsJovSrc(Wins[W].FileName) And (DocModKind(W) = MD_PROGRAM) Then
    Begin
      OpenMainModule := Wins[W].FileName;
      Exit;
    End;
  End;
End;

{ ajouter aux fichiers compiles les sources de procedures externes : ceux
  du projet s'il y en a un, sinon les sources Jovial ouverts et enregistres
  qui n'ont pas de PROGRAM (DEF PROC : JOVIALC les lie au programme) }
Procedure AddSubs;
Var K, W : LongInt;
Begin
  If (ProjName <> '') And (ProjN > 0) And ProjHas(CompFiles[1]) Then
  Begin
    For K := 1 To ProjN Do
      If IsJovSrc(ProjF[K]) And (ProjF[K] <> CompFiles[1]) And (ModKindOf(ProjF[K]) = MD_SUBS) Then
        CompAddFile(ProjF[K]);
    Exit;
  End;
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And (Wins[W].FileName <> '') And
       IsJovSrc(Wins[W].FileName) And (Wins[W].FileName <> CompFiles[1]) And (DocModKind(W) = MD_SUBS) Then
      CompAddFile(Wins[W].FileName);
  End;
End;

{ fichiers a compiler : CompFiles[1] est le programme principal du
  projet, sinon le fichier actif s'il contient PROGRAM, sinon le
  dernier programme principal ouvert (le fichier actif est un source de
  procedures ou un COMPOOL), sinon le fichier actif en
  verification (CompForceSyntax) ; puis les sources de procedures
  externes (AddSubs). Rend le nombre de fichiers, 0 si rien (message deja
  affiche), -1 si un document sans nom doit d'abord etre enregistre. }
Function CollectFiles : LongInt;
Var W, K : LongInt; N, M : String;
Begin
  CollectFiles := 0;
  CompN := 0;
  CompNote := '';
  CompForceSyntax := False;
  W := SrcWin;
  If (ProjName <> '') And (ProjN > 0) And
     ((W < 0) Or (Wins[W].FileName = '') Or ProjHas(Wins[W].FileName) Or (Wins[W].Caption <> '')) Then
  Begin
    N := ProjMainModule;
    If N = '' Then
    Begin
      N := ProjF[1];
      CompForceSyntax := True;
      CompNote := Acc('Le projet n''a pas de programme principal (PROGRAM) : v^erification de ') +
                  NameOf(N) + '.';
      CompAddFile(N);
    End
    Else
    Begin
      CompAddFile(N);
      AddSubs;
    End;
    CollectFiles := CompN;
    Exit;
  End;
  If (W < 0) Or (Wins[W].Caption <> '') Then
  Begin
    ShowMsg(Acc('Aucun source Jovial ^a compiler : ouvrez ou cr^eez un fichier .JOV.'), 'Compiler',
            MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Wins[W].FileName = '' Then
  Begin
    Activate(W);
    CollectFiles := -1;
    Exit;
  End;
  N := Wins[W].FileName;
  K := DocModKind(W);
  If K = MD_PROGRAM Then
  Begin
    CompAddFile(N);
    AddSubs;
    CollectFiles := CompN;
    Exit;
  End;
  M := OpenMainModule;
  If M <> '' Then
  Begin
    CompAddFile(M);
    AddSubs;
    CompNote := NameOf(N) + ' est un ' + KindWord(K) + ' : compilation du programme principal ' + NameOf(M) + '.';
    CollectFiles := CompN;
    Exit;
  End;
  If IsIncFile(N) Then
  Begin
    ShowMsg(NameOf(N) + Acc(' est un COMPOOL : ouvrez le programme qui le lit (!COMPOOL) pour compiler.'),
            'Compiler', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  CompAddFile(N);
  CompForceSyntax := True;
  CompNote := NameOf(N) + Acc(' n''a pas de programme principal (PROGRAM) : v^erification seulement ; ') +
              Acc('ouvrez le programme principal pour compiler.');
  CollectFiles := 1;
End;

{ enregistrer les documents Jovial modifies (JOVIALC lit sur le disque
  les sources compiles ET les COMPOOL) ; un repertoire en
  lecture seule (CD-ROM) : le source va dans le repertoire de travail ;
  faux si un enregistrement echoue }
Function SaveForCompile : Boolean;
Var K, J, W : LongInt; Old : String;
Begin
  SaveForCompile := False;
  For W := 0 To MAXWIN - 1 Do
    If Wins[W].Used And (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And Wins[W].Modified And
       (Wins[W].FileName <> '') And IsJovFile(Wins[W].FileName) Then
    Begin
      Old := Wins[W].FileName;
      If Not DirWritable(DirOf(Old)) And (DirOf(Old) <> WorkDir) Then
      Begin
        Wins[W].FileName := WorkDir + NameOf(Old);
        For J := 1 To ProjN Do
          If ProjF[J] = Old Then ProjF[J] := Wins[W].FileName;
        For K := 1 To CompN Do
          If CompFiles[K] = Old Then CompFiles[K] := Wins[W].FileName;
        For K := 1 To BatchN Do
          If BatchF[K] = Old Then BatchF[K] := Wins[W].FileName;
        StatusMsg := Acc('R^epertoire en lecture seule : enregistr^e sous ') + Wins[W].FileName;
      End;
      If Not SaveFile(W, Wins[W].FileName) Then Exit;
    End;
  SaveForCompile := True;
End;

{ executable produit : Options (Sortie), projet, sinon le nom du source ;
  repertoire en lecture seule ou .EXE en cours d'execution : le
  repertoire de travail }
Function OutPath : String;
Var N, D : String;
Begin
  N := '';
  If (ProjName <> '') And (ProjOut <> '') And (CompN > 0) And ProjHas(CompFiles[1]) Then N := ProjOut
  Else If (Trim(OptOut) <> '') And (BatchN = 0) Then N := Trim(OptOut);
  If N = '' Then N := NameOf(ChangeExt(CompFiles[1], '.EXE'))
  Else If Not HasExt(N) Then N := N + '.EXE';
  If (Pos(':', N) = 0) And (Pos('\', N) <> 1) Then
  Begin
    If (ProjName <> '') And ProjHas(CompFiles[1]) Then D := DirOf(ProjName) Else D := DirOf(CompFiles[1]);
    N := D + N;
  End;
  N := FullPath(N);
  D := DirOf(N);
  If Not DirWritable(D) Then N := WorkDir + NameOf(N)
  Else If Not CanReplace(N) Then
  Begin
    If D <> WorkDir Then N := WorkDir + NameOf(N);
  End;
  OutPath := N;
End;

{ lignes du source compile (pour la boite Compilation) }
Function SrcLines : LongInt;
Var K, W, N : LongInt;
Begin
  N := 0;
  For K := 1 To CompN Do
  Begin
    W := FindDoc(CompFiles[K]);
    If W >= 0 Then N := N + Wins[W].NLines;
  End;
  SrcLines := N;
End;

{ signature d'une compilation (fichier, cible, options) : Executer
  recompile si elle change }
Function MakeSig : String;
Var K : LongInt; S : String;
Begin
  S := ArgText;
  For K := 1 To CompN Do S := Copy(S + '|' + CompFiles[K], 1, 255);
  MakeSig := S;
End;

{ JOVIALC.EXE introuvable : la fenetre Messages le dit (pas de boite
  bloquante) }
Procedure NoCompiler;
Begin
  MsgClear;
  MsgAdd(Acc('Le compilateur Jovial (JOVIALC.EXE) est introuvable.'), MK_FAIL, -1, -1, 0);
  If UpStr(ExeDir) = 'C:\' Then
    MsgAdd(Acc('Cherch^e : C:\JOVIALC.EXE, puis les r^epertoires du PATH.'), MK_INFO, -1, -1, 0)
  Else
    MsgAdd(Acc('Cherch^e : ') + ExeDir + Acc('JOVIALC.EXE, C:\JOVIALC.EXE, puis les r^epertoires du PATH.'),
           MK_INFO, -1, -1, 0);
  If JvcFixed <> '' Then MsgAdd(Acc('Chemin des Options (absent) : ') + JvcFixed, MK_INFO, -1, -1, 0);
  MsgAdd(Acc('Installez JOVIALC.EXE dans C:\ ou indiquez son chemin dans Projet, Options du compilateur.'),
         MK_INFO, -1, -1, 0);
  StatusMsg := Acc('JOVIALC.EXE introuvable : voir la fen^xtre Messages');
  PendRun := False;
  BatchN := 0;
  ShowMessages;
  Redraw;
End;

{ lancer JOVIALC sur CompFiles[1..CompN] (Kind : RK_COMPILE ou
  RK_SYNTAX) ; les fichiers sont deja enregistres }
Function LaunchJob(Kind : LongInt) : Boolean;
Var Jvc : String; K : LongInt;
Begin
  LaunchJob := False;
  Jvc := FindJvc;
  If Jvc = '' Then
  Begin
    NoCompiler;
    Exit;
  End;
  CompDir := DirOf(CompFiles[1]);
  DiagDir := CompDir;
  If Kind = RK_COMPILE Then CompExe := OutPath Else CompExe := '';
  ArgBegin(Jvc);
  BuildJvcArgs(Kind = RK_SYNTAX, RelTo(CompExe, CompDir));
  For K := 1 To CompN Do ArgAdd(QuoteArg(RelTo(CompFiles[K], CompDir)));
  CompSig := MakeSig;
  LastCmd := 'JOVIALC ' + ArgText;
  LastKind := Kind; LastTarget := Target; LastExe := CompExe;
  LastLines := SrcLines; LastSize := 0; LastErrs := 0; LastWarns := 0; LastOk := False; LastDone := True;
  LastSeq := EditSeq; LastBilan := '';
  StatusMsg := KindName(Kind) + ' de ' + NameOf(CompFiles[1]);
  If BatchN > 0 Then StatusMsg := StatusMsg + ' (' + IStr(BatchI) + '/' + IStr(BatchN) + ')';
  StatusMsg := StatusMsg + '...';
  Redraw;
  If Not LaunchJvc(Kind, Jvc) Then Exit;
  LaunchJob := True;
End;

{ etape I de Compiler tout }
Function BatchStep(I : LongInt) : Boolean;
Begin
  BatchI := I;
  CompN := 1;
  CompFiles[1] := BatchF[I];
  CompNote := '';
  { un programme principal est lie aux sources de procedures externes }
  If BatchK[I] = RK_COMPILE Then AddSubs;
  BatchStep := LaunchJob(BatchK[I]);
End;

Procedure BatchAdd(N : String; K : LongInt);
Var J : LongInt;
Begin
  If (N = '') Or (BatchN >= MAXPF) Or Not IsJovSrc(N) Then Exit;
  For J := 1 To BatchN Do
    If BatchF[J] = N Then Exit;
  Inc(BatchN);
  BatchF[BatchN] := N;
  BatchK[BatchN] := K;
End;

{ Compiler tout : sources de procedures externes (verifies, /SYNTAX),
  puis programmes principaux (compiles avec ces procedures ; le fichier
  actif ou le principal du projet en dernier : c'est lui qu'Executer
  lance) ; les fichiers du projet s'il y en a un, sinon les fichiers Jovial
  ouverts (jamais les COMPOOL) }
Function BatchStart : Boolean;
Var Fl : Array[1..MAXPF] Of String; Kd : Array[1..MAXPF] Of LongInt;
  N, K, P, W : LongInt; Last : String;
Begin
  BatchStart := False;
  N := 0;
  Last := '';
  If (ProjName <> '') And (ProjN > 0) Then
  Begin
    For K := 1 To ProjN Do
      If (N < MAXPF) And IsJovSrc(ProjF[K]) Then
      Begin
        Inc(N);
        Fl[N] := ProjF[K];
      End;
    Last := ProjMainModule;
  End
  Else
  Begin
    For K := 0 To NZ - 1 Do
    Begin
      W := ZOrd[K];
      If (N < MAXPF) And (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And (Wins[W].FileName <> '') And
         IsJovSrc(Wins[W].FileName) Then
      Begin
        Inc(N);
        Fl[N] := Wins[W].FileName;
      End;
    End;
    W := SrcWin;
    If (W >= 0) And (Wins[W].FileName <> '') And (DocModKind(W) = MD_PROGRAM) Then Last := Wins[W].FileName;
  End;
  If N = 0 Then
  Begin
    ShowMsg(Acc('Aucun source Jovial (.JOV, .J73) enregistr^e n''est ouvert.'), 'Compiler tout',
            MB_OK Or MB_INFORMATION);
    Exit;
  End;
  For K := 1 To N Do Kd[K] := ModKindOf(Fl[K]);
  BatchN := 0;
  For P := 1 To 2 Do
    For K := 1 To N Do
      If (P = 1) And ((Kd[K] = MD_SUBS) Or (Kd[K] = MD_NONE)) Then BatchAdd(Fl[K], RK_SYNTAX)
      Else If (P = 2) And (Kd[K] = MD_PROGRAM) And (Fl[K] <> Last) Then BatchAdd(Fl[K], RK_COMPILE);
  If Last <> '' Then BatchAdd(Last, RK_COMPILE);
  If Not SaveForCompile Then
  Begin
    BatchN := 0;
    Exit;
  End;
  BatchErrs := 0; BatchWarns := 0; BatchOk := True; BatchExe := ''; BatchT0 := KTicks; BatchLines := 0;
  MsgClear;
  If Not BatchStep(1) Then
  Begin
    BatchN := 0;
    Exit;
  End;
  BatchStart := True;
End;

{ compiler (Kind = RK_COMPILE) ou verifier la syntaxe (RK_SYNTAX) ;
  Scope : 0 programme principal (fichier actif ou projet), 1 Compiler tout }
Function CompileStart(Kind, Scope : LongInt) : Boolean;
Var R : LongInt;
Begin
  CompileStart := False;
  If CompBusy Then
  Begin
    StatusMsg := Acc('JOVIALC travaille d^ej^a (^Echap ou Annuler pour l''arr^xter)...');
    RedrawStatus;
    If CompFr <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, CompFr);
    Exit;
  End;
  BatchN := 0;
  If Scope = 1 Then
  Begin
    { un document sans nom : Enregistrer sous, puis la commande reprend }
    R := SrcWin;
    If (R >= 0) And (Wins[R].Caption = '') And (Wins[R].FileName = '') And (ProjName = '') Then
    Begin
      PendCmd := CM_COMPALL;
      If SaveDoc(R) Then ;
      Exit;
    End;
    CompileStart := BatchStart;
    Exit;
  End;
  R := CollectFiles;
  If R < 0 Then
  Begin
    { document sans nom : Enregistrer sous, puis la commande reprend }
    If Kind = RK_SYNTAX Then PendCmd := CM_SYNTAX Else PendCmd := CM_COMPILE;
    If SaveDoc(SrcWin) Then ;
    Exit;
  End;
  If R = 0 Then Exit;
  { un source sans PROGRAM ne donne pas de programme :
    verification }
  If (Kind = RK_COMPILE) And CompForceSyntax Then
  Begin
    Kind := RK_SYNTAX;
    PendRun := False;
  End;
  If Not SaveForCompile Then Exit;
  If Not LaunchJob(Kind) Then Exit;
  CompileStart := True;
End;

{ fenetre de texte en lecture seule deja ouverte sous ce titre ? }
Function FindCaption(C : String) : LongInt;
Var K : LongInt;
Begin
  FindCaption := -1;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].Caption = C) Then FindCaption := K;
End;

{ minuterie 7 : JOVIALC a-t-il fini ? (DosWaitChild sans attente) ; sinon
  la boite Compilation est redessinee si la progression a change }
Procedure CompilePoll;
Var Res : Array[0..1] Of LongInt; Pid, R, Cnt, A : LongInt;
Begin
  If Not CompBusy Then Exit;
  { boite de message ouverte : rien (pas de dialogue par-dessus) }
  If InModal > 0 Then Exit;
  Res[0] := 0; Res[1] := 0; Pid := 0;
  { DCWA_PROCESS, DCWW_NOWAIT }
  R := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), CompPid);
  If (R = 129) And Not (CompKilled And (KTicks - CompKillT > 3000)) Then
  Begin
    { ERROR_CHILD_NOT_COMPLETE : JOVIALC travaille encore }
    { un clic dans la fenetre principale la fait passer devant la boite
      de progression : celle-ci revient au premier plan (sans prendre le
      clavier), comme une fenetre possedee d'OS/2 }
    A := WinQueryActiveWindow(HWND_DESKTOP);
    If (CompFr <> 0) And (A = Frame) And (CompPrevAct <> Frame) Then
      Dummy := WinSetWindowPos(CompFr, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER);
    CompPrevAct := A;
    If (PrgMem <> 0) And (CompCl <> 0) Then
    Begin
      Cnt := RdL(PrgMem + 36);
      If (Cnt <> CompLastCnt) Or (KTicks - CompLastPaint >= 500) Then
      Begin
        CompLastCnt := Cnt;
        CompLastPaint := KTicks;
        Dummy := WinInvalidateRect(CompCl, 0, 0);
      End;
    End;
    Exit;
  End;
  Dummy := WinStopTimer(Hab, Client, 7);
  CompBusy := False;
  If R <> 0 Then
  Begin
    Res[0] := 0; Res[1] := -1;
  End;
  CompileDone(Res[1], Res[0]);
End;

{ bouton Annuler, Echap ou fermeture de la boite : tuer JOVIALC ; la
  minuterie recoltera sa fin (pas d'attente ici) }
Procedure CompileAbort;
Begin
  If Not CompBusy Or CompKilled Then Exit;
  CompCancel := True;
  CompKilled := True;
  CompKillT := KTicks;
  Dummy := DosKillProcess(1, CompPid);
  StatusMsg := Acc('Arr^xt de la compilation...');
  RedrawStatus;
  If CompCl <> 0 Then Dummy := WinInvalidateRect(CompCl, 0, 0);
End;

Procedure RunProgram; Forward;

{ fin d'un appel de JOVIALC : sa sortie va dans la fenetre Messages ;
  pendant Compiler tout, l'appel suivant est lance (les messages
  s'ajoutent) et le bilan vient a la fin }
Procedure CompileDone(Code, Term : LongInt);
Var K, Kind, E, Wn, E0, W0 : LongInt; S : String; Ok, More, WasBatch : Boolean;
Begin
  LastTime := KTicks - CompT0;
  WasBatch := BatchN > 0;
  LastCode := Code;
  Kind := RunKind;
  RunKind := RK_NONE;
  Close(CompOutF);
  If IOResult <> 0 Then ;
  More := (BatchN > 0) And (BatchI < BatchN) And Not CompCancel;
  If Not More Then
  Begin
    CompBoxClose;
    SetWait(False);
  End;
  RedrawToolbar;
  If (BatchN = 0) Or (BatchI = 1) Then MsgClear;
  If Kind = RK_SYNTAX Then S := Acc('V^erification de la syntaxe : ') Else S := 'Compilation : ';
  If BatchN > 0 Then S := '[' + IStr(BatchI) + '/' + IStr(BatchN) + '] ' + S;
  S := S + NameOf(CompFiles[1]);
  If Kind = RK_COMPILE Then S := S + ' -> ' + LastExe;
  S := S + ' (' + TargetName(LastTarget) + ')';
  MsgAdd(S, MK_INFO, -1, -1, 0);
  If CompNote <> '' Then MsgAdd(CompNote, MK_INFO, -1, -1, 0);
  If CompCancel Then
  Begin
    MsgAdd(Acc('Compilation interrompue : JOVIALC a ^et^e arr^xt^e (Annuler).'), MK_FAIL, -1, -1, 0);
    StatusMsg := 'Compilation interrompue.';
    PendRun := False;
    LastOk := False;
    LastSig := '';
    BatchN := 0;
    ShowMessages;
    Redraw;
    Exit;
  End;
  { sortie de JOVIALC }
  Dummy := MsgCounts(E0, W0);
  If ROpen(CompOutN) Then
  Begin
    While RLine(S) Do
    Begin
      K := AddCompilerLine(S);
      If (K = MK_OK) Or (K = MK_FAIL) Then LastBilan := Trim(S);
    End;
    RClose;
  End;
  Dummy := MsgCounts(E, Wn);
  LastErrs := E - E0; LastWarns := Wn - W0;
  If Term <> 0 Then
  Begin
    MsgAdd(Acc('JOVIALC s''est arr^xt^e anormalement (exception, code ') + IStr(Code) + ').', MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End
  Else If Code = 2 Then
  Begin
    MsgAdd(Acc('Erreur de la ligne de commande de JOVIALC (code 2, usage) : ') + LastCmd, MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End
  Else If (Code <> 0) And (LastErrs = 0) Then
  Begin
    MsgAdd(Acc('JOVIALC s''est termin^e avec le code ') + IStr(Code) + '.', MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End;
  If Kind = RK_SYNTAX Then Ok := (Code = 0) And (Term = 0) And (LastErrs = 0)
  Else Ok := (Code = 0) And (Term = 0) And (LastErrs = 0) And FileExists(LastExe);
  If (Kind = RK_COMPILE) And (Code = 0) And (Term = 0) And (LastErrs = 0) And Not FileExists(LastExe) Then
  Begin
    MsgAdd(Acc('JOVIALC a r^eussi mais ') + LastExe + Acc(' est introuvable.'), MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End;
  LastOk := Ok;
  If Ok And (Kind = RK_COMPILE) Then LastSize := FileSizeOf(LastExe);
  If Ok And (Kind = RK_COMPILE) Then LastSig := CompSig
  Else If Kind = RK_COMPILE Then LastSig := '';
  If BatchN > 0 Then
  Begin
    { Compiler tout : resultat de l'etape, puis l'appel suivant }
    BatchErrs := BatchErrs + LastErrs;
    BatchWarns := BatchWarns + LastWarns;
    BatchLines := BatchLines + LastLines;
    If Not Ok Then BatchOk := False;
    If Ok And (Kind = RK_COMPILE) Then BatchExe := LastExe;
    If Ok Then S := '  ' + NameOf(CompFiles[1]) + ' : '
    Else S := '  ' + NameOf(CompFiles[1]) + ' : ' + IStr(LastErrs) + ' erreur(s), ';
    If Ok And (Kind = RK_SYNTAX) Then S := S + Acc('syntaxe correcte, ')
    Else If Ok Then S := S + NameOf(LastExe) + ' (' + NStr(LastSize) + ' octets), ';
    S := S + IStr(LastWarns) + ' avertissement(s)';
    If Ok Then MsgAdd(S, MK_OK, -1, -1, 0) Else MsgAdd(S, MK_FAIL, -1, -1, 0);
    If More Then
    Begin
      If BatchStep(BatchI + 1) Then Exit;
      { lancement impossible : fin de la suite }
      CompBoxClose;
      SetWait(False);
      BatchOk := False;
    End;
    LastErrs := BatchErrs; LastWarns := BatchWarns; LastTime := KTicks - BatchT0; LastLines := BatchLines;
    Ok := BatchOk;
    LastOk := Ok And (BatchExe <> '');
    If BatchExe <> '' Then
    Begin
      LastExe := BatchExe;
      LastKind := RK_COMPILE;
      LastSize := FileSizeOf(LastExe);
    End;
    If Ok Then S := Acc('Compiler tout r^eussi : ') Else S := Acc('Compiler tout : ');
    S := S + IStr(BatchN) + ' fichier(s), ' + IStr(LastErrs) + ' erreur(s), ' + IStr(LastWarns) +
         ' avertissement(s), ' + SecStr(LastTime);
    If Ok Then MsgAdd(S, MK_OK, -1, -1, 0) Else MsgAdd(S, MK_FAIL, -1, -1, 0);
    StatusMsg := S;
    BatchN := 0;
    PendRun := False;
  End
  Else If Ok Then
  Begin
    { bilan de l'EDI (apres celui de JOVIALC) }
    If Kind = RK_SYNTAX Then S := Acc('Syntaxe correcte : ') Else S := Acc('Compilation r^eussie : ');
    S := S + NStr(LastLines) + ' lignes, ' + IStr(LastWarns) + ' avertissement(s), ' + SecStr(LastTime);
    If Kind = RK_COMPILE Then S := S + ' -> ' + NameOf(LastExe) + ' (' + NStr(LastSize) + ' octets)';
    MsgAdd(S, MK_OK, -1, -1, 0);
    StatusMsg := S;
  End
  Else
  Begin
    MsgAdd(KindName(Kind) + Acc(' ^echou^ee : ') + IStr(LastErrs) + ' erreur(s), ' + IStr(LastWarns) +
           ' avertissement(s).', MK_FAIL, -1, -1, 0);
    StatusMsg := KindName(Kind) + Acc(' ^echou^ee : ') + IStr(LastErrs) + Acc(' erreur(s) (F8 : erreur suivante)');
    PendRun := False;
  End;
  If (Not Ok) Or (LastWarns > 0) Or WasBatch Then
  Begin
    ShowMessages;
    { premiere erreur avec une position : y aller }
    For K := 0 To MsgCount - 1 Do
      If (MsgKind[K] = MK_ERR) And (MsgLine[K] >= 1) Then
      Begin
        MsgSel := K;
        MsgScroll;
        MsgGo(K);
        Break;
      End;
  End
  Else If MsgWin >= 0 Then
  Begin
    Wins[MsgWin].TopL := 0;
    MsgSel := -1;
  End;
  Redraw;
  { Executer apres la compilation }
  If PendRun Then
  Begin
    PendRun := False;
    If Ok And (Kind = RK_COMPILE) Then RunProgram;
  End;
End;

{ faut-il compiler avant d'executer ? }
Function NeedCompile : Boolean;
Var R : LongInt;
Begin
  NeedCompile := True;
  If Not LastOk Or (LastKind <> RK_COMPILE) Or (LastSeq <> EditSeq) Or (LastTarget <> Target) Then Exit;
  If Not FileExists(LastExe) Then Exit;
  { meme programme principal et memes options ? }
  R := CollectFiles;
  If (R <= 0) Or CompForceSyntax Then Exit;
  CompDir := DirOf(CompFiles[1]);
  ArgBegin('JOVIALC');
  BuildJvcArgs(False, RelTo(LastExe, CompDir));
  ArgAdd(QuoteArg(RelTo(CompFiles[1], CompDir)));
  NeedCompile := MakeSig <> LastSig;
End;

Var ShieldOk : Boolean;
    RunSes : LongInt;                  { session du programme lance (-1 : aucune) }

{ minuterie 8 : la session du programme lance est-elle finie (fenetre
  fermee) ? Alors l'EDI redevient la fenetre active et reprend le clavier }
Procedure RunPoll;
Var Info : Array[0..7] Of LongInt;
Begin
  If (RunSes >= 0) And (KSes(18, RunSes, LongInt(@Info)) = 1) Then Exit;
  Dummy := WinStopTimer(Hab, Client, 8);
  If RunSes < 0 Then Exit;
  RunSes := -1;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  { la console detruite rend l'activation sans repeindre le cadre : le
    titre est redessine (actif) }
  Dummy := WinInvalidateRect(Frame, 0, 1);
  StatusMsg := Acc('Programme termin^e.');
  RedrawStatus;
End;

{ Executer : compiler d'abord si besoin (asynchrone : l'execution suit la
  fin de la compilation), puis lancer le programme dans une nouvelle
  session OS/2 en fenetre ; avec la pause de fin, CMD.EXE execute
  JOVRUN.CMD (le programme puis PAUSE) }
Procedure RunProgram;
Var Rc, S, Hc : LongInt; Res : Array[0..1] Of LongInt; Exe, Cmd, Bat, D, Line : String; BatF : Text;
Begin
  If CompBusy Then
  Begin
    PendRun := True;
    Exit;
  End;
  If NeedCompile Then
  Begin
    PendRun := True;
    If Not CompileStart(RK_COMPILE, 0) Then
      If Not CompBusy And (PendCmd = 0) Then PendRun := False
      { Enregistrer sous d'abord (source sans nom) : c'est Executer qui
        reprend ensuite, pas Compiler seul (qui oublierait l'execution) }
      Else If Not CompBusy And (PendCmd = CM_COMPILE) Then PendCmd := CM_RUN;
    Exit;
  End;
  Exe := LastExe;
  { repeindre l'EDI maintenant : sinon le dessin en attente passerait
    par-dessus la fenetre du programme }
  Dummy := WinUpdateWindow(Client);
  Res[0] := 0; Res[1] := 0;
  Line := Exe;
  If RunParams <> '' Then Line := Line + ' ' + RunParams;
  If OptPause Then
  Begin
    Cmd := GetEnv('COMSPEC');
    If (Cmd = '') Or Not FileExists(Cmd) Then Cmd := ExeDir + 'CMD.EXE';
    If Not FileExists(Cmd) Then Cmd := 'C:\CMD.EXE';
    { CMD.EXE n'enchaine pas deux commandes sur /C : JOVRUN.CMD lance le
      programme puis fait PAUSE }
    D := DirOf(Exe);
    If Not DirWritable(D) Then D := WorkDir;
    Bat := D + 'JOVRUN.CMD';
    Assign(BatF, Bat);
    {$I-} Rewrite(BatF); {$I+}
    If IOResult = 0 Then
    Begin
      WriteLn(BatF, '@ECHO OFF');
      WriteLn(BatF, Line);
      WriteLn(BatF, 'ECHO.');
      WriteLn(BatF, 'PAUSE');
      Close(BatF);
      ArgBegin(Cmd);
      ArgAdd('/C ' + Bat);
    End
    Else
    Begin
      ArgBegin(Cmd);
      ArgAdd('/C ' + Line);
    End;
  End
  Else
  Begin
    { sans pause : le programme lui-meme dans la session }
    Cmd := Exe;
    ArgBegin(Exe);
    ArgAdd(RunParams);
  End;
  S := KSes(4, Z(NameOf(Exe)), 0);
  If S < 0 Then
  Begin
    ShowMsg('Trop de sessions : fermez un programme.', Acc('Ex^ecuter'), MB_OK Or MB_WARNING);
    Exit;
  End;
  { repertoire courant : celui du programme (ses fichiers) }
  GoDir(DirOf(Exe));
  Dummy := KSes(12, S, 0);
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Cmd));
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
  If WinCreateConsole(HWND_DESKTOP, Z(NameOf(Exe)), 1 Or 2 Or (S Shl 8), LongInt(@Hc)) <> 0 Then
    Dummy := KSes(3, S, 0);
  RunSes := S;
  Dummy := WinStartTimer(Hab, Client, 8, 500);
  StatusMsg := Acc('Ex^ecution de ') + NameOf(Exe) + ' (' + TargetName(LastTarget) + Acc(', session OS/2 en fen^xtre)');
  RedrawStatus;
End;

{ ==================================================================== }
{ Boites : dessin commun                                                }
{ ==================================================================== }

Const
  PIC_W = 144; PIC_H = 176;
  LogoJ : Array[0..6] Of String[5] = ('  ###', '    #', '    #', '    #', '#   #', '#   #', ' ### ');
  Logo7 : Array[0..6] Of String[5] = ('#####', '    #', '   # ', '  #  ', '  #  ', '  #  ', '  #  ');
  Logo3 : Array[0..6] Of String[5] = ('#### ', '    #', '    #', ' ### ', '    #', '    #', '#### ');
  { identificateurs des controles des boites }
  ID_DREM = 3;
  ID_OOS2 = 30; ID_OWIN = 31; ID_ODOS = 32; ID_ONOWARN = 34; ID_ONOCHK = 35; ID_OSTACK = 36; ID_OPAUSE = 40; ID_OINC = 41; ID_OERR = 42;
  ID_OOUT = 43; ID_OEXTRA = 45; ID_OPLC = 46; ID_ODEF = 47; ID_OHELP = 48; ID_OGRP = 49;
  ID_FTEXT = 50; ID_FREPL = 51; ID_FCASE = 52; ID_FWORD = 53; ID_FREP = 54; ID_FALL = 55;
  DM_PADD = 10; DM_EXAMPLES = 11; DM_PROCS = 12;
  CM_PADDF = 412;
  CM_TGTMENU = 420;
  CM_MSGGO = 801; CM_MSGCLR = 802; CM_MSGCOPY = 803;

Procedure ABox(Hps, Hh, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := Hh - Y2; Rc[2] := X2; Rc[3] := Hh - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure DlgText(Hps, Hh, X, Y : LongInt; S : String; Fg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Hh - Y - CHH; Rc[2] := X + Length(S) * CHW; Rc[3] := Hh - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, CLR_PALEGRAY, 0);
End;

Procedure InfoLine(Hps, Hh, Y : LongInt; L, V : String);
Begin
  DlgText(Hps, Hh, 16, Y, L, CLR_BLACK);
  DlgText(Hps, Hh, 176, Y, V, CLR_DARKBLUE);
End;

{ logo "Jovial" (lettres de 5 x 7 carres) }
Procedure LogoChar(Hps, Hh, X, Y, Px, C : LongInt; Ch : Char);
Var R, K : LongInt; S : String;
Begin
  For R := 0 To 6 Do
  Begin
    If Ch = 'J' Then S := LogoJ[R] Else If Ch = '7' Then S := Logo7[R] Else S := Logo3[R];
    For K := 1 To 5 Do
      If S[K] = '#' Then ABox(Hps, Hh, X + (K - 1) * Px, Y + R * Px, X + K * Px, Y + (R + 1) * Px, C);
  End;
End;

{ image de la boite A propos : "J73" (Jovial 73) sur un panneau bleu et
  une feuille de source coloree }
Procedure DrawPic(Hps, X, Y, Hh : LongInt);
Const LogoTxt : String[3] = 'J73';
Var K, Yy, C : LongInt;
Begin
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + PIC_H, CLR_DARKBLUE);
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + 2, CLR_BLUE);
  ABox(Hps, Hh, X, Y, X + 2, Y + PIC_H, CLR_BLUE);
  For K := 1 To 3 Do
  Begin
    LogoChar(Hps, Hh, X + 26 + (K - 1) * 34, Y + 14, 6, CLR_BLACK, LogoTxt[K]);
    LogoChar(Hps, Hh, X + 24 + (K - 1) * 34, Y + 11, 6, CLR_YELLOW, LogoTxt[K]);
  End;
  { feuille de source : lignes colorees comme dans l'editeur }
  ABox(Hps, Hh, X + 20, Y + 70, X + 132, Y + 170, CLR_DARKGRAY);
  ABox(Hps, Hh, X + 16, Y + 66, X + 128, Y + 166, CLR_WHITE);
  For K := 0 To 8 Do
  Begin
    Yy := Y + 72 + K * 10;
    Case K Mod 4 Of
      0 : C := CLR_DARKBLUE;
      1 : C := CLR_DARKCYAN;
      2 : C := CLR_DARKRED;
    Else
      C := CLR_DARKGREEN;
    End;
    ABox(Hps, Hh, X + 22 + (K Mod 3) * 8, Yy, X + 46 + (K Mod 3) * 8, Yy + 4, C);
    ABox(Hps, Hh, X + 52 + (K Mod 3) * 8, Yy, X + 84 + (K * 7) Mod 30, Yy + 4, CLR_BLACK);
  End;
End;

{ fermer une boite : la fenetre principale est activee AVANT la destruction ;
  si l'activation lui revenait par la destruction seule, PMWIN la donnerait
  sans WM_ACTIVATE et son titre resterait gris }
Const WM_REACTIVATE = $1015;            { message propre : cadre actif et repeint }

Procedure KillBox(Fr : LongInt);
Begin
  If Fr = 0 Then Exit;
  If Not TestMode Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinDestroyWindow(Fr);
  { la boite peut etre fermee depuis sa propre procedure (double-clic dans
    une liste) : PMWIN finit alors de traiter la souris apres nous ;
    l'activation est verifiee une fois ce traitement fini }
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

Function KeyDown(Mp1 : LongInt) : Boolean;
Begin
  KeyDown := ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0);
End;

{ ==================================================================== }
{ Boite Compilation (non modale) : progression lue dans ZJOVC.PRG      }
{ ==================================================================== }

Function StepName(St : LongInt) : String;
Begin
  Case St Of
    0 : StepName := Acc('D^emarrage de JOVIALC');
    1 : StepName := 'Lecture des sources';
    2 : StepName := 'Analyse syntaxique';
    3 : StepName := Acc('Analyse s^emantique (types)');
    4 : StepName := Acc('G^en^eration du code');
    5 : StepName := Acc('Biblioth^gques int^egr^ees');
    6 : StepName := Acc('^Ecriture de l''ex^ecutable');
    7 : StepName := Acc('Termin^e (r^eussi)');
    8 : StepName := Acc('Termin^e (erreurs)');
  Else
    StepName := Acc('^Etape ') + IStr(St);
  End;
End;

Function CompProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, Bw, Y, St, Ln, Tot, Pc, T, Fn, Nf, Er, Wr : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  CompProc := 0;
  Case Msg Of
    WM_CREATE :
      Dummy := MkButton(H, ID_DCANCEL, 330, 8, 92, 'Annuler', True);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3]; Bw := Rc[2];
        St := 0; Ln := 0; Tot := 0; Pc := 0; Fn := 0; Nf := 0; Er := 0; Wr := 0; S := '';
        If (PrgMem <> 0) And (RdL(PrgMem) <> 0) Then
        Begin
          St := RdL(PrgMem + 4); Ln := RdL(PrgMem + 8); Tot := RdL(PrgMem + 12);
          Pc := RdL(PrgMem + 16); Er := RdL(PrgMem + 20); Wr := RdL(PrgMem + 24);
          Fn := RdL(PrgMem + 28); Nf := RdL(PrgMem + 32);
          If RdB(PrgMem + 103) = 0 Then S := GetZ(PrgMem + 40);
        End;
        If S = '' Then S := CompFiles[1];
        If Nf <= 0 Then Nf := CompN;
        If Fn <= 0 Then Fn := 1;
        If BatchN > 0 Then
        Begin
          { Compiler tout : etape de la suite d'appels }
          Fn := BatchI; Nf := BatchN;
        End;
        Y := 10;
        InfoLine(Hps, Hh, Y, 'Fichier :', NameOf(S) + ' (' + IStr(Fn) + '/' + IStr(Nf) + ')'); Y := Y + 20;
        InfoLine(Hps, Hh, Y, 'Cible :', TargetName(LastTarget)); Y := Y + 20;
        If CompKilled Then InfoLine(Hps, Hh, Y, Acc('^Etape :'), Acc('Arr^xt de JOVIALC...'))
        Else InfoLine(Hps, Hh, Y, Acc('^Etape :'), StepName(St));
        Y := Y + 20;
        If Tot > 0 Then InfoLine(Hps, Hh, Y, 'Ligne :', NStr(Ln) + ' / ' + NStr(Tot))
        Else InfoLine(Hps, Hh, Y, 'Ligne :', NStr(Ln));
        Y := Y + 20;
        InfoLine(Hps, Hh, Y, 'Erreurs :', IStr(Er) + '    Avertissements : ' + IStr(Wr)); Y := Y + 20;
        T := KTicks - CompT0;
        InfoLine(Hps, Hh, Y, Acc('Dur^ee :'), SecStr(T)); Y := Y + 26;
        { barre de progression (pourcentage global de JOVIALC) }
        If Pc < 0 Then Pc := 0;
        If Pc > 100 Then Pc := 100;
        Rc[0] := 16; Rc[2] := Bw - 16; Rc[3] := Hh - Y; Rc[1] := Rc[3] - 18;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKGRAY);
        Rc[0] := 17; Rc[1] := Rc[1] + 1; Rc[3] := Rc[3] - 1; Rc[2] := Bw - 17;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE);
        Rc[2] := 17 + ((Bw - 34) * Pc) Div 100;
        If Rc[2] > Rc[0] Then Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKBLUE);
        Y := Y + 22;
        DlgText(Hps, Hh, 16, Y, IStr(Pc) + ' %', CLR_BLACK);
        Y := Y + 22;
        DlgText(Hps, Hh, 16, Y, Acc('La souris et le bureau restent disponibles.'), CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    { Annuler, Echap ou fermeture : arreter JOVIALC ; sinon la boite se ferme
      d'elle-meme a la fin }
    WM_COMMAND, WM_CLOSE : CompileAbort;
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then CompileAbort
      Else CompProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    CompProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure CompBoxOpen;
Begin
  If TestMode Then Exit;
  If (CompFr <> 0) And (BatchN > 0) Then
  Begin
    { Compiler tout : la boite reste ouverte d'un appel a l'autre }
    Dummy := WinSetWindowText(CompFr, Z(KindName(RunKind) + ' (JOVIALC)'));
    Dummy := WinInvalidateRect(CompCl, 0, 0);
    Exit;
  End;
  If CompFr <> 0 Then Dummy := WinDestroyWindow(CompFr);
  CompFr := OpenBox('JVCOMP', KindName(RunKind) + ' (JOVIALC)', 440, 262, CompCl);
  CompPrevAct := CompFr;
End;

Procedure CompBoxClose;
Begin
  KillBox(CompFr);
  CompFr := 0; CompCl := 0;
  If Not TestMode Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
  End;
End;

{ ==================================================================== }
{ Information et A propos                                               }
{ ==================================================================== }

Function InfoProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, Y, W, K, N : LongInt; Rc : Array[0..3] Of LongInt; S, T : String;
Begin
  InfoProc := 0;
  Case Msg Of
    WM_CREATE : Dummy := MkButton(H, ID_DOK, 210, 8, 84, 'OK', True);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        Y := 12;
        W := SrcWin;
        If Not LastDone Then
        Begin
          DlgText(Hps, Hh, 16, Y, Acc('Aucune compilation depuis le d^emarrage.'), CLR_BLACK);
          Y := Y + 26;
          If W >= 0 Then
          Begin
            InfoLine(Hps, Hh, Y, 'Source :', DocTitle(W)); Y := Y + 20;
            InfoLine(Hps, Hh, Y, 'Lignes :', NStr(Wins[W].NLines)); Y := Y + 20;
          End;
          InfoLine(Hps, Hh, Y, 'Cible :', TargetName(Target)); Y := Y + 20;
          S := FindJvc;
          If S = '' Then S := Acc('JOVIALC.EXE introuvable');
          InfoLine(Hps, Hh, Y, 'Compilateur :', S); Y := Y + 28;
          DlgText(Hps, Hh, 16, Y, Acc('F9 compile, Maj+F9 v^erifie la syntaxe, Ctrl+F9 ex^ecute.'), CLR_DARKGRAY);
        End
        Else
        Begin
          If LastOk Then S := Acc('r^eussie') Else S := Acc('^echou^ee');
          InfoLine(Hps, Hh, Y, KindName(LastKind) + ' :', S); Y := Y + 20;
          S := NameOf(CompFiles[1]);
          If CompN > 1 Then S := S + ' + ' + IStr(CompN - 1) + ' fichier(s)';
          InfoLine(Hps, Hh, Y, 'Sources :', S); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Lignes :', NStr(LastLines)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Cible :', TargetName(LastTarget)); Y := Y + 20;
          If LastKind = RK_COMPILE Then
          Begin
            InfoLine(Hps, Hh, Y, 'Programme :', Copy(LastExe, 1, 36)); Y := Y + 20;
            If LastOk Then S := NStr(LastSize) + ' octets' Else S := '-';
            InfoLine(Hps, Hh, Y, 'Taille :', S); Y := Y + 20;
          End;
          InfoLine(Hps, Hh, Y, 'Erreurs :', IStr(LastErrs) + '    Avertissements : ' + IStr(LastWarns)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, Acc('Dur^ee :'), SecStr(LastTime)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Code de sortie :', IStr(LastCode)); Y := Y + 26;
          DlgText(Hps, Hh, 16, Y, Acc('Ligne de commande :'), CLR_BLACK); Y := Y + 18;
          { coupee aux espaces, 58 caracteres par ligne, 4 lignes au plus }
          T := LastCmd;
          For K := 1 To 4 Do
            If T <> '' Then
            Begin
              N := Length(T);
              If N > 58 Then
              Begin
                N := 58;
                While (N > 20) And (T[N + 1] <> ' ') Do Dec(N);
                If N = 20 Then N := 58;
              End;
              DlgText(Hps, Hh, 16, Y, Copy(T, 1, N), CLR_DARKBLUE); Y := Y + 16;
              Delete(T, 1, N);
              While (T <> '') And (T[1] = ' ') Do Delete(T, 1, 1);
            End;
        End;
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND, WM_CLOSE :
      If InfoFr <> 0 Then
      Begin
        KillBox(InfoFr);
        InfoFr := 0;
        Dummy := WinSetFocus(HWND_DESKTOP, Client);
      End;
    WM_CHAR :
      If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ESC) Or (Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
        InfoProc := WinSendMsg(H, WM_COMMAND, ID_DOK, 0)
      Else InfoProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    InfoProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function AboutProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, X : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  AboutProc := 0;
  Case Msg Of
    WM_CREATE : Dummy := MkButton(H, ID_DOK, 350, 10, 90, 'OK', True);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        ABox(Hps, Hh, 10, 10, 14 + PIC_W + 2, 14 + PIC_H + 2, CLR_DARKGRAY);
        DrawPic(Hps, 12, 12, Hh);
        X := 176;
        DlgText(Hps, Hh, X, 14, PRODUCT, CLR_DARKBLUE);
        DlgText(Hps, Hh, X, 32, 'Version ' + VERSION, CLR_BLACK);
        DlgText(Hps, Hh, X, 54, Acc('Environnement de d^eveloppement'), CLR_BLACK);
        DlgText(Hps, Hh, X, 72, 'Jovial 73 pour OS2-Zero (JOVIALC).', CLR_BLACK);
        DlgText(Hps, Hh, X, 96, Acc('Jovial : programmes OS/2 (LX),'), CLR_DARKRED);
        DlgText(Hps, Hh, X, 114, 'Windows (PE) et DOS (MZ).', CLR_DARKRED);
        DlgText(Hps, Hh, X, 132, Acc('Aide : langage et fonctions.'), CLR_DARKRED);
        DlgText(Hps, Hh, X, 156, 'Auteur : Sylvain Maltais', CLR_BLACK);
        DlgText(Hps, Hh, X, 174, 'Date : 2026        Licence : MIT', CLR_BLACK);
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

Procedure ShowInfo;
Var Cl : LongInt;
Begin
  If InfoFr <> 0 Then Dummy := WinDestroyWindow(InfoFr);
  InfoFr := OpenBox('JVINFO', 'Information', 500, 360, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

Procedure ShowAbout;
Var Cl : LongInt;
Begin
  If AboutFr <> 0 Then Dummy := WinDestroyWindow(AboutFr);
  AboutFr := OpenBox('JVABOUT', Acc('A propos de ') + PRODUCT, 470, 254, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

{ ==================================================================== }
{ Modeles, aide et reference du langage                                 }
{ ==================================================================== }
{ TplText : une ligne '@' + nom commence un modele ; HlpText : une ligne
  '@' + nom commence une section de l'aide (accents : notation de Acc) }

Const
  TPL_LINES = 168;
  TplText : Array[1..TPL_LINES] Of String[90] = (
    '@~Programme principal',
    '" Programme principal Jovial 73 : affiche un message "',
    'START',
    'PROGRAM SALUT;',
    'BEGIN',
    '  ITEM NOM C 8 = ''OS2-Zero'';',
    '  ITEM I S 15;',
    '  FOR I : 1 BY 1 WHILE I <= 3;',
    '    OUTPUT (''Bonjour de $S ! (tour $D)'', NOM, I);',
    'END',
    'TERM',
    '@Proc^edures ~externes (DEF PROC)',
    '" Procedures externes : source lie au programme principal (le',
    '  programme les declare avant PROGRAM : REF PROC CARRE(N) S 31;',
    '  REF PROC AFFICHE(V);) "',
    'START',
    'DEF PROC CARRE(N) S 31;',
    'BEGIN',
    '  ITEM N S 31;',
    '  CARRE = N * N;',
    'END',
    'DEF PROC AFFICHE(V);',
    'BEGIN',
    '  ITEM V S 31;',
    '  OUTPUT (''>> $D'', V);',
    'END',
    'TERM',
    '@Programme ~interactif (INPUT)',
    '" Lecture au clavier : INPUT, moyenne de nombres (0 pour finir) "',
    'START',
    'PROGRAM SOMME;',
    'BEGIN',
    '  ITEM X F;',
    '  ITEM TOTAL F = 0.0;',
    '  ITEM N S 15 = 0;',
    '  OUTPUT (''Entrez des nombres (0 pour finir) :'');',
    '  WHILE 1 = 1;',
    '    BEGIN',
    '    PRINT (''> '');',
    '    IF INEOF;',
    '      EXIT;',
    '    INPUT X;',
    '    IF X = 0.0;',
    '      EXIT;',
    '    TOTAL = TOTAL + X;',
    '    N = N + 1;',
    '    END',
    '  IF N > 0;',
    '    OUTPUT (''$D nombre(s), moyenne $F2'', N, TOTAL / N);',
    '  ELSE',
    '    OUTPUT (''Aucun nombre.'');',
    'END',
    'TERM',
    '@~Tables et boucles FOR',
    '" Tables et boucles FOR : somme, maximum et tri a bulles "',
    'START',
    'PROGRAM TABLEAU;',
    'BEGIN',
    '  TABLE T (1:10) S 31 = 42, 7, 19, 3, 88, 51, 26, 64, 11, 35;',
    '  ITEM I S 15;',
    '  ITEM J S 15;',
    '  ITEM TMP S 31;',
    '  ITEM SOMME S 31 = 0;',
    '  FOR I : 1 BY 1 WHILE I <= 10;',
    '    SOMME = SOMME + T(I);',
    '  OUTPUT (''Somme : $D'', SOMME);',
    '  FOR I : 1 BY 1 WHILE I < 10;',
    '    FOR J : 1 BY 1 WHILE J <= 10 - I;',
    '      IF T(J) > T(J + 1);',
    '        BEGIN',
    '        TMP = T(J);',
    '        T(J) = T(J + 1);',
    '        T(J + 1) = TMP;',
    '        END',
    '  FOR I : 1 BY 1 WHILE I <= 10;',
    '    PRINT (''$D5'', T(I));',
    '  OUTPUT ('' '');',
    '  OUTPUT (''Plus grand : $D'', T(10));',
    'END',
    'TERM',
    '@~STATUS et CASE',
    '" STATUS et CASE : valeurs nommees, intervalles, DEFAULT "',
    'START',
    'PROGRAM FEUX;',
    'BEGIN',
    '  TYPE COULEUR STATUS (V(ROUGE), V(ORANGE), V(VERT));',
    '  ITEM FEU COULEUR = V(ROUGE);',
    '  ITEM I S 15;',
    '  FOR I : 1 BY 1 WHILE I <= 4;',
    '    BEGIN',
    '    OUTPUT (''Feu : $S'', FEU);',
    '    CASE FEU;',
    '      BEGIN',
    '      (V(ROUGE)) : FEU = V(VERT);',
    '      (V(VERT)) : FEU = V(ORANGE);',
    '      (DEFAULT) : FEU = V(ROUGE);',
    '      END',
    '    END',
    '  FOR I : 0 BY 7 WHILE I <= 21;',
    '    CASE I;',
    '      BEGIN',
    '      (0:9) : OUTPUT (''$D : petit'', I);',
    '      (10:19) : OUTPUT (''$D : moyen'', I);',
    '      (DEFAULT) : OUTPUT (''$D : grand'', I);',
    '      END',
    'END',
    'TERM',
    '@Proc^edures et ~r^ecursivit^e',
    '" Procedures : parametres de sortie (apres '':''), fonction et recursion "',
    'START',
    'PROGRAM RECURS;',
    'BEGIN',
    '  ITEM Q S 31;',
    '  ITEM R S 31;',
    '  ITEM N S 15;',
    '  DIVISE(17, 5 : Q, R);',
    '  OUTPUT (''17 = 5 * $D + $D'', Q, R);',
    '  FOR N : 0 BY 1 WHILE N <= 10;',
    '    OUTPUT (''$D2! = $D'', N, FACT(N));',
    '',
    '  PROC DIVISE(A, B : QUOT, RESTE);',
    '  BEGIN',
    '    ITEM A S 31;',
    '    ITEM B S 31;',
    '    ITEM QUOT S 31;',
    '    ITEM RESTE S 31;',
    '    QUOT = A / B;',
    '    RESTE = A MOD B;',
    '  END',
    '',
    '  PROC FACT(X) S 31;',
    '  BEGIN',
    '    ITEM X S 15;',
    '    IF X <= 1;',
    '      FACT = 1;',
    '    ELSE',
    '      FACT = X * FACT(X - 1);',
    '  END',
    'END',
    'TERM',
    '@~Bits (B, BIT, SHIFTL)',
    '" Bits : items B n, litteraux 4B''..'', AND OR XOR, BIT et SHIFTL "',
    'START',
    'PROGRAM OPBITS;',
    'BEGIN',
    '  ITEM DRAPEAUX B 16 = 4B''00FF'';',
    '  ITEM MASQUE B 16 = 1B''0000111100001111'';',
    '  ITEM K S 15;',
    '  ITEM NB S 15 = 0;',
    '  OUTPUT (''AND = $H, OR = $H, XOR = $H'', DRAPEAUX AND MASQUE, DRAPEAUX OR MASQUE,',
    '          DRAPEAUX XOR MASQUE);',
    '  OUTPUT (''BIT(DRAPEAUX, 8, 8) = $H'', BIT(DRAPEAUX, 8, 8));',
    '  OUTPUT (''SHIFTL(1, 5) = $D, SHIFTR(256, 4) = $D'', SHIFTL(1, 5), SHIFTR(256, 4));',
    '  FOR K : 0 BY 1 WHILE K < 16;',
    '    IF BIT(MASQUE, K, 1) = 1B''1'';',
    '      NB = NB + 1;',
    '  OUTPUT (''Bits a 1 dans MASQUE : $D'', NB);',
    'END',
    'TERM',
    '@~COMPOOL (d^eclarations partag^ees)',
    '" COMPOOL : declarations partagees (fichier .CPL), lues par la',
    '  directive !COMPOOL ''NOM''; du programme (enregistrer sous NOM.CPL) "',
    'START COMPOOL CONSTS;',
    '  CONSTANT ITEM NBMAX S 15 = 10;',
    '  CONSTANT ITEM PI F = 3.14159265358979;',
    '  TYPE MESURE F;',
    '  ITEM COMPTEUR S 31 = 0;',
    'TERM');

  HLP_LINES = 280;
  HlpText : Array[1..HLP_LINES] Of String[90] = (
    '@AIDE',
    'Jovial Developer - aide',
    '=======================',
    '',
    'L''environnement compile vos programmes Jovial 73 avec le compilateur JOVIALC',
    '(JOVIALC.EXE, cherch^e ^a c^ot^e de JOVDEV.EXE, dans C:\ puis dans le PATH) et',
    'ex^ecute le programme produit. Il n''appelle aucun autre programme pour compiler.',
    '',
    'Fen^xtres (MDI)',
    '  Plusieurs sources ouverts ^a la fois, chacun dans sa fen^xtre (barre de',
    '  titre : fermer ^a gauche, agrandir ^a droite ; coin bas droit : taille).',
    '  Fen^xtre, Cascade / Mosa^tque / Suivante (F6) / Liste (Alt+0).',
    '  La fen^xtre Messages re^coit les diagnostics de JOVIALC : double clic ou',
    '  Entr^ee sur une ligne -> le fichier s''ouvre ^a la ligne et ^a la colonne.',
    '  Erreurs en rouge, avertissements en brun ; F8 / Maj+F8 : suivant.',
    '',
    'Fichiers Jovial',
    '  .JOV ou .J73 : source Jovial 73 (START ... TERM). Le programme principal',
    '  est PROGRAM nom ; (ou MODULE nom ; du dialecte de DEV-COOLS) ; un source',
    '  sans PROGRAM contient des proc^edures externes (DEF PROC) li^ees au',
    '  programme, qui les d^eclare par REF PROC avant PROGRAM.',
    '  .CPL : COMPOOL (START COMPOOL nom ; d^eclarations partag^ees), lu par',
    '  JOVIALC ^a la directive !COMPOOL ''NOM'' ; (jamais compil^e seul).',
    '  Fichier, Exemples : les exemples du CD (C:\JOVIAL).',
    '',
    'Compilation (menu Compiler)',
    '  F9 compile le programme principal : celui du projet, sinon le fichier',
    '  actif s''il contient PROGRAM, sinon le dernier programme principal',
    '  ouvert ; les autres sources ouverts sans PROGRAM (ceux du projet s''il y',
    '  en a un) sont donn^es ^a JOVIALC avec lui et li^es au programme. Sans',
    '  programme principal, le fichier actif est seulement v^erifi^e.',
    '  Maj+F9 v^erifie la syntaxe (/SYNTAX). Compiler tout appelle JOVIALC pour',
    '  chaque fichier : sources de proc^edures v^erifi^es, puis programmes',
    '  principaux compil^es. Les fichiers modifi^es sont enregistr^es avant.',
    '  JOVIALC travaille en arri^gre-plan : la bo^ite Compilation montre l''^etape,',
    '  la ligne et la progression ; la souris et le bureau restent libres.',
    '  Annuler (ou ^Echap) arr^xte JOVIALC.',
    '',
    'Ex^ecution (menu Ex^ecuter)',
    '  Ctrl+F9 ex^ecute le programme (compil^e d''abord si un source a chang^e)',
    '  dans une session OS/2 en fen^xtre ; Param^gtres d''ex^ecution, Pause',
    '  apr^gs l''ex^ecution (pour lire la sortie d''OUTPUT). Cible OS/2 (LX),',
    '  Windows (PE) ou DOS (MZ) : les trois s''ex^ecutent sous OS2-Zero. STOP n',
    '  termine le programme avec le code de sortie n.',
    '',
    'Projet',
    '  Un projet .JVP r^eunit plusieurs sources, la cible, l''ex^ecutable et le',
    '  programme principal (Projet, Fichier actif = principal).',
    '  Options du compilateur : cible, r^epertoires des COMPOOL (/I:), nom de',
    '  l''ex^ecutable (/O:), limite d''erreurs, sans avertissements (/NOWARN),',
    '  sans contr^ole des indices (/NOCHECKS), pile (/STACK:), chemin de',
    '  JOVIALC.EXE, autres options (ex. /M2 ou /MAP).',
    '',
    '^Edition',
    '  Ctrl+Z annuler, Ctrl+Y r^etablir (plusieurs niveaux), Ctrl+X/C/V',
    '  presse-papiers, Ctrl+A tout s^electionner, Ctrl+K commenter : % ... %,',
    '  Ctrl+U d^ecommenter, Tab / Maj+Tab indenter / d^esindenter la s^election,',
    '  Ins : insertion / refrappe. Les tabulations deviennent 2 espaces.',
    '  Retrait automatique : Entr^ee apr^gs BEGIN ajoute un niveau ; END revient',
    '  au retrait de son BEGIN ; IF c ; WHILE c ; FOR ... ; CASE x ; ou ELSE',
    '  donnent un niveau ^a la seule ligne suivante (un BEGIN ^a cette place',
    '  garde son corps ^a son retrait, comme dans les exemples), puis la ligne',
    '  d''apr^gs revient au retrait du IF.',
    '  Outils, Mots r^eserv^es en MAJUSCULES : la casse ne compte pas en Jovial ;',
    '  les mots r^eserv^es et les fonctions pr^ed^efinies passent en majuscules',
    '  (hors cha^ines, commentaires et directives).',
    '  Coloration : mots r^eserv^es en bleu, fonctions pr^ed^efinies et OUTPUT /',
    '  INPUT en cyan, lettres de type (S, U, F, A, B, C, P) en brun, cha^ines et',
    '  texte des DEFINE en rouge, nombres et litt^eraux de bits en rose,',
    '  directives !COMPOOL en brun, commentaires " ... " (sur plusieurs',
    '  lignes) et % ... % en vert.',
    '',
    'Recherche et navigation',
    '  Ctrl+F rechercher, F3 suivant, Ctrl+H remplacer, Ctrl+G aller ^a la',
    '  ligne, Ctrl+B parenth^gse correspondante, Ctrl+L liste des proc^edures du',
    '  fichier. F12 : sur une ligne !COMPOOL, ouvre le COMPOOL ; sinon va ^a la',
    '  proc^edure dont le nom est sous le curseur (dans le fichier, les autres',
    '  fichiers ouverts, puis les sources du r^epertoire) ; ^a d^efaut, ^a la',
    '  d^eclaration du nom (DEFINE, TYPE, TABLE, ITEM : constante d''un',
    '  COMPOOL...).',
    '',
    'Aide',
    '  F1 cette aide ; Le langage Jovial 73 (r^esum^e) ; Fonctions pr^ed^efinies ;',
    '  Entr^ees-sorties (OUTPUT, INPUT) ; Le compilateur JOVIALC ; Touches.',
    '@LANG',
    'Le langage Jovial 73 (r^esum^e)',
    '=============================',
    '',
    'Jovial (Jules'' Own Version of the International Algebraic Language) est le',
    'langage des syst^gmes embarqu^es de l''aviation militaire am^ericaine ;',
    'Jovial 73 est d^ecrit par la norme MIL-STD-1589C.',
    '',
    'Module',
    '  Un source est un ou plusieurs modules START ... TERM :',
    '    START',
    '    PROGRAM BONJOUR;',
    '    BEGIN',
    '      ITEM N S 15 = 3;',
    '      OUTPUT (''Bonjour, $D fois'', N);',
    '    END',
    '    TERM',
    '  Format libre, la casse ne compte pas. Commentaires " ... " (sur',
    '  plusieurs lignes) et % ... % (jusqu''au % ou ^a la fin de la ligne).',
    '  Identificateurs avec lettres, chiffres, $ et l''apostrophe (ALT''RATE).',
    '  Chaque instruction finit par un point-virgule ; BEGIN ... END groupe.',
    '',
    'Items (variables)',
    '  ITEM N S 15;         entier sign^e de 15 bits (+ le signe)',
    '  ITEM K U 8;          entier non sign^e        ITEM X F;   flottant',
    '  ITEM V A 10,5;       virgule fixe (approch^ee par un flottant)',
    '  ITEM M B 16;         cha^ine de 16 bits       ITEM NOM C 20;  20 caract^gres',
    '  ITEM P P;            pointeur                 ITEM A S 15 = 0;  valeur initiale',
    '  ITEM E STATUS (V(ARRET), V(MARCHE));   valeurs nomm^ees V(nom)',
    '  CONSTANT ITEM MAX S 15 = 100;   STATIC ITEM T S 31;   ITEM R S,R 15 (arrondi)',
    '',
    'Tables (tableaux)',
    '  TABLE T (1:10) S 31;             TABLE G (1:3, 1:4) S 15 = 12(0);',
    '  TABLE P (1:4);                   entr^ees ^a plusieurs items :',
    '    BEGIN',
    '    ITEM NOM C 8 = ''A'', ''B'', ''C'', ''D'';',
    '    ITEM AGE S 15 = 4(0);',
    '    END',
    '  T(I) = 0;   NOM(2) = ''X'';   jusqu''^a 7 dimensions ; n(v) r^ep^ete une',
    '  valeur initiale, POS(i): la place ; LBOUND(T, d), UBOUND(T, d), NENT(T).',
    '',
    'Types et conversions',
    '  TYPE COMPTEUR S 31;  TYPE COULEUR STATUS (V(ROUGE), V(VERT));',
    '  ITEM C COMPTEUR;  (* S 15 *)(X)  conversion ;  TYPE NOEUD TABLE ... ;',
    '  X @ P : l''item X de l''entr^ee d^esign^ee par le pointeur P ; LOC(X).',
    '',
    'Instructions',
    '  X = expression;        A, B = 0;',
    '  IF condition; instruction;  ELSE instruction;',
    '  WHILE condition; instruction;',
    '  FOR I : 1 BY 1 WHILE I <= 10; instruction;',
    '  FOR P : 1 THEN P * 2 WHILE P < 1000; instruction;',
    '  CASE X; BEGIN (1) : ...; (2:5) : ...; (V(ROUGE)) : ...; (DEFAULT) : ...;',
    '    END   (FALLTHRU : continuer au cas suivant)',
    '  GOTO ETIQ;  ETIQ: instruction;  EXIT; (sortie de boucle)  RETURN;',
    '  STOP;  STOP 3; (code de sortie)  ABORT; (arr^xt avec un message)',
    '',
    'Proc^edures',
    '  PROC DIVISE(A, B : Q, R);      entr^ees, puis sorties apr^gs '':''',
    '  BEGIN',
    '    ITEM A S 31; ITEM B S 31; ITEM Q S 31; ITEM R S 31;',
    '    Q = A / B;  R = A MOD B;',
    '  END',
    '  PROC FACT(X) S 31;             fonction : le r^esultat s''affecte au nom',
    '  BEGIN ITEM X S 15; IF X <= 1; FACT = 1; ELSE FACT = X * FACT(X - 1); END',
    '  Appel : DIVISE(17, 5 : Q, R);  N = FACT(5);  r^ecursion et proc^edures',
    '  imbriqu^ees. DEF PROC (d^efinie ici, visible des autres sources) et',
    '  REF PROC (d^efinie dans un autre source ou un COMPOOL).',
    '',
    'Expressions',
    '  + - * / ** MOD ; = <> < > <= >= ; NOT AND OR XOR EQV (sur des bits) ;',
    '  / entre entiers est la division tronqu^ee. Constantes : 12, 3.14,',
    '  1.5E3, ''texte'' (apostrophe doubl^ee), 1B''1010'', 3B''777'', 4B''FF'', TRUE,',
    '  FALSE, NULL.',
    '',
    'COMPOOL et DEFINE',
    '  START COMPOOL NAVCONST; ... TERM   d^eclarations partag^ees (NAVCONST.CPL)',
    '  !COMPOOL ''NAVCONST'';               les lit (apr^gs START)',
    '  DEFINE TITRE "''Bonjour''";   DEFINE CARRE(X) "((X) * (X))";   macros',
    '',
    'Dialecte de DEV-COOLS (JOVIAL86, JOVCW32)',
    '  MODULE nom; ... END MODULE nom;  PROCEDURE et FUNCTION nom(I 32 N) I 32;',
    '  ITEM A I 16;  STATUS S 8 (A, B);  CALL P(X);  DO ... UNTIL c;',
    '  FOR V = A STEP 1 TO B DO ... END;  IF c THEN ... ELSE ... END;',
    '  GO TO ;  relations EQ NQ LS LQ GR GQ.',
    '',
    'Non pris en charge par JOVIALC',
    '  OVERLAY, LIKE, tables PARALLEL (rang^ees comme les autres), INSTANCE et',
    '  INLINE (ignor^es), GOTO hors de la proc^edure, param^gtres ^etiquette ou',
    '  proc^edure, fonctions de type C ou table, virgule fixe exacte.',
    '@LIB',
    'Fonctions pr^ed^efinies',
    '=====================',
    '',
    'Bits et octets',
    '  BIT(X, i, n) : n bits de X depuis le bit i (num^erot^es depuis la gauche',
    '  ^a partir de 0), aussi ^a gauche de = ; BYTE(S, i, n) : n caract^gres de',
    '  la cha^ine S depuis i (aussi ^a gauche de =) ; SHIFTL(X, n), SHIFTR(X, n)',
    '  d^ecalages ; BITSIZE(X), BYTESIZE(X), WORDSIZE(X) : taille.',
    '',
    'Arithm^etique',
    '  ABS(X), SGN(X) (-1, 0, 1), MIN(A, B), MAX(A, B), ROUND(X), TRUNC(X),',
    '  FLOOR(X), CEIL(X), FLOAT(N), RANDOM(N) (entier de 0 ^a N - 1), CLOCK',
    '  (compteur du syst^gme, pour mesurer un temps).',
    '',
    'Math^ematiques',
    '  SQRT, SIN, COS, TAN, ASIN, ACOS, ATAN, ATAN2(Y, X), EXP, LN (ou LOG),',
    '  LOG10 ; ARCSIN, ARCCOS, ARCTAN et CEILING sont aussi accept^es.',
    '',
    'Tables et STATUS',
    '  LBOUND(T, d), UBOUND(T, d) bornes de la dimension d (0 : la premi^gre),',
    '  NWSDEN(T) mots par entr^ee, NENT(T) nombre d''entr^ees ; FIRST(TYPE) et',
    '  LAST(TYPE) : premi^gre et derni^gre valeur d''un STATUS ; NEXT(V, n) :',
    '  n-i^gme valeur suivante (ou pointeur suivant).',
    '',
    'Pointeurs',
    '  LOC(X) adresse de X, X @ P item X de l''entr^ee point^ee par P, NULL.',
    '',
    'Entr^ees',
    '  INEOF : vrai ^a la fin de l''entr^ee (Ctrl+Z ou fin du fichier redirig^e).',
    '@STD',
    'Entr^ees-sorties (OUTPUT, INPUT)',
    '===============================',
    '',
    'Le Jovial 73 normalis^e laisse les entr^ees-sorties au syst^gme ; JOVIALC',
    'reprend celles de JOVIAL86 et de JOVCW32 (d^ep^ot DEV-COOLS).',
    '',
    'Sortie',
    '  OUTPUT (valeurs);          ^ecrit les valeurs puis passe ^a la ligne',
    '  OUTPUT (''format'', valeurs);',
    '  PRINT (...);               comme OUTPUT, sans passer ^a la ligne',
    '  Format : $D entier ($D5 sur 5 colonnes), $F flottant ($F2 : 2',
    '  d^ecimales), $E notation exponentielle, $S nom d''un STATUS ou cha^ine,',
    '  $B ou $H hexad^ecimal, $O octal, $C caract^gre, $$ le signe $.',
    '  Exemple : OUTPUT (''$D nombre(s), moyenne $F2'', N, TOTAL / N);',
    '',
    'Entr^ee',
    '  INPUT X;  INPUT (A, B);    lit au clavier : entiers, flottants, STATUS',
    '  (par leur nom) et cha^ines (le reste de la ligne) ; IF INEOF; ... teste',
    '  la fin de l''entr^ee.',
    '',
    'Fin du programme',
    '  STOP;  STOP n;  (code de sortie n)  ABORT;  (message et code 1). Un',
    '  indice hors des bornes ou une division par z^ero arr^xtent le programme',
    '  avec le fichier et la ligne Jovial de l''instruction en cours.',
    '',
    'Encodage (Fichier, Encodage)',
    '  Un source en UTF-8 (marque EF BB BF, ou suites UTF-8 valides) est montr^e',
    '  en page 850 : accents et cadres. La ligne d''^etat dit UTF-8, UTF-8 BOM',
    '  ou Page 850. A l''enregistrement, une ligne non modifi^ee est recopi^ee',
    '  telle quelle, et dans une ligne modifi^ee seul l''endroit chang^e est',
    '  r^e^ecrit : un caract^gre absent de la page 850 (montr^e par ? ou un',
    '  signe proche) qu''on n''a pas touch^e reste dans le fichier. S''il devait',
    '  se perdre (ligne effac^ee...), une bo^ite le demande avant. Fichier,',
    '  Encodage : UTF-8, UTF-8 avec BOM ou page 850 pour l''enregistrement ;',
    '  Rouvrir en UTF-8 ou en page 850 relit le fichier dans cet encodage.',
    '@OPT',
    'Le compilateur JOVIALC',
    '======================',
    '',
    'JOVIALC.EXE (JOVIALC.PAS ^a la racine du d^ep^ot) compile un programme',
    'Jovial 73 (un ou plusieurs sources, et les COMPOOL qu''ils lisent) en un',
    'ex^ecutable natif, sans assembleur ni ^editeur de liens. La biblioth^gque',
    'd''ex^ecution JOVLIB est int^egr^ee au compilateur.',
    '',
    '  JOVIALC [options] programme.jov [autres sources .jov .j73]',
    '',
    'Options',
    '  /T:OS2       ex^ecutable OS/2 (LX), par d^efaut',
    '  /T:WIN       ex^ecutable Windows (PE Win32, console)',
    '  /T:DOS       ex^ecutable MS-DOS (MZ 8086)',
    '  /O:nom.exe   nom de l''ex^ecutable produit',
    '  /I:r^ep1;r^ep2  r^epertoires des COMPOOL',
    '  /SYNTAX      v^erification seule, rien n''est produit',
    '  /ERRLIMIT:n  arr^xt apr^gs n erreurs',
    '  /FULLPATHS   chemins complets dans les messages',
    '  /NOLOGO      sans la banni^gre',
    '  /NOWARN      sans les avertissements',
    '  /NOCHECKS    sans contr^ole des indices ^a l''ex^ecution',
    '  /STACK:n     taille de la pile (octets)',
    '  /M2          garde le texte interm^ediaire (programme.M2)',
    '  /MAP         carte de l''ex^ecutable',
    '  /V           messages d^etaill^es        /TIME   dur^ee des ^etapes',
    '  /PRG         progression dans \SHAREMEM\ZJOVC.PRG (pour l''EDI)',
    '  /?           aide                      /VERSION  version',
    '',
    'Messages',
    '  fichier.jov(ligne,colonne): erreur: message',
    '  fichier.jov(ligne,colonne): avertissement: message',
    '  JOVIALC: erreur: message        (sans position)',
    '  JOVLIB(ligne,colonne): erreur: message   (biblioth^gque int^egr^ee)',
    '  puis : Compilation r^eussie|^echou^ee : n erreur(s), m avertissement(s).',
    'Code de sortie : 0 succ^gs, 1 erreurs, 2 usage.',
    'Une erreur ^a l''ex^ecution donne le fichier et la ligne Jovial.',
    '',
    'Ligne de commande utilis^ee par l''EDI : menu Compiler, Information.');


Function TplCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To TPL_LINES Do
    If (Length(TplText[K]) > 0) And (TplText[K][1] = '@') Then Inc(N);
  TplCount := N;
End;

Function TplName(I : LongInt) : String;
Var K, N : LongInt;
Begin
  TplName := '';
  N := 0;
  For K := 1 To TPL_LINES Do
    If (Length(TplText[K]) > 0) And (TplText[K][1] = '@') Then
    Begin
      Inc(N);
      If N = I Then
      Begin
        TplName := Acc(Copy(TplText[K], 2, 255));
        Exit;
      End;
    End;
End;

{ nouveau document a partir du modele I (1..TplCount) }
Procedure NewFromTpl(I : LongInt);
Var K, N, W, L : LongInt; On : Boolean; S : String;
Begin
  W := NewFilledDoc(256);
  If W < 0 Then Exit;
  N := 0; L := 0; On := False;
  UndoOff := True;
  For K := 1 To TPL_LINES Do
  Begin
    If (Length(TplText[K]) > 0) And (TplText[K][1] = '@') Then
    Begin
      Inc(N);
      On := N = I;
    End
    Else If On Then
    Begin
      If Not DocIns(W, L, TplText[K]) Then Break;
      Inc(L);
    End;
  End;
  If L = 0 Then If DocIns(W, 0, '') Then ;
  UndoOff := False;
  Inc(UntitledSeq);
  Wins[W].Untitled := UntitledSeq;
  Wins[W].Modified := True;
  Activate(W);
  UpdateWinMenu;
  S := TplName(I);
  While Pos('~', S) > 0 Do Delete(S, Pos('~', S), 1);
  StatusMsg := Acc('Nouveau source d''apr^gs le mod^gle : ') + S;
  Redraw;
End;

{ fenetre de texte en lecture seule (aide, reference) : la section Sec
  ('@' + Sec) de HlpText ; une seule fenetre par titre }
Procedure ShowTextWin(Cap, Sec : String);
Var W, K, L, Lim, P, Ind : LongInt; S, T : String; Ok, On : Boolean;
Begin
  W := FindCaption(Cap);
  If W >= 0 Then
  Begin
    Activate(W);
    Exit;
  End;
  W := NewFilledDoc(160);
  If W < 0 Then Exit;
  UndoOff := True;
  { lignes coupees aux espaces a la largeur de la fenetre (pas de
    defilement horizontal pour lire) ; la suite garde le retrait, plus deux
    colonnes apres un tiret de liste }
  Wins[W].Caption := Cap;
  { toute la largeur de la zone de travail : 76 colonnes a 640 points }
  If Not Wins[W].Max Then
  Begin
    Wins[W].X := 0;
    Wins[W].W := CW;
  End;
  Lim := MaxI(40, Cols(W) - 1);
  L := 0; Ok := True; On := False;
  For K := 1 To HLP_LINES Do
  Begin
    If Not Ok Then Break;
    If (Length(HlpText[K]) > 0) And (HlpText[K][1] = '@') Then
    Begin
      If On Then Break;
      On := Copy(HlpText[K], 2, 255) = Sec;
      Continue;
    End;
    If Not On Then Continue;
    S := Acc(HlpText[K]);
    Ind := 0;
    While (Ind < Length(S)) And (S[Ind + 1] = ' ') Do Inc(Ind);
    If (Ind < Length(S) - 1) And (S[Ind + 1] = '-') And (S[Ind + 2] = ' ') Then Ind := Ind + 2;
    If Ind > 20 Then Ind := 0;
    Repeat
      If Length(S) <= Lim Then
      Begin
        T := S; S := '';
      End
      Else
      Begin
        P := Lim + 1;
        While (P > Ind + 10) And (S[P] <> ' ') Do Dec(P);
        If P <= Ind + 10 Then P := Lim + 1;
        T := Copy(S, 1, P - 1);
        S := Copy(S, P, 255);
        While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
        If S <> '' Then S := Copy('                    ', 1, Ind) + S;
      End;
      Ok := DocIns(W, L, T);
      Inc(L);
    Until (S = '') Or Not Ok;
  End;
  If L = 0 Then If DocIns(W, 0, '') Then ;
  UndoOff := False;
  Wins[W].Caption := Cap;
  Wins[W].ReadOnly := True;
  Wins[W].Modified := False;
  Activate(W);
  UpdateWinMenu;
  StatusMsg := Acc('Fen^xtre de lecture : Ctrl+F pour chercher');
End;

{ ==================================================================== }
{ Dialogues : saisie, ouverture, listes                                 }
{ ==================================================================== }

Var
  DlgWin : LongInt;                    { fenetre concernee (Enregistrer sous) }
  DlgItems : Array[0..511] Of String;  { elements de la liste }
  DlgNItems : LongInt;
  FirstOpen : Boolean;                 { premier Ouvrir : C:\JOVIAL }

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
  If Mode = DM_SAVEAS Then DlgWin := SrcWin;
  DlgFr := OpenBox('JVINPUT', Title, 460, 130, Cl);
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
  If DlgMode = DM_POPEN Then OpenMask := '*.JVP'
  Else OpenMask := '*.JOV;*.J73;*.CPL';
End;

{ repertoires puis fichiers de DlgDir (.JOV, .J73, .CPL, .CMP, .JVP, .TXT ; projet : .JVP) }
Procedure FillOpenList;
Var SR : SearchRec; N, E : String; K : LongInt;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  DlgNItems := 0;
  If Length(DlgDir) > 3 Then ListAdd('[..]');
  FindFirst(DlgDir + '*.*', Directory, SR);
  While DosError = 0 Do
  Begin
    If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') And (SR.Name <> '..') Then ListAdd('[' + SR.Name + ']');
    FindNext(SR);
  End;
  FindFirst(DlgDir + '*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Attr And Directory) = 0 Then
    Begin
      N := UpStr(SR.Name);
      K := Length(N);
      While (K > 0) And (N[K] <> '.') Do Dec(K);
      If K > 0 Then E := Copy(N, K, 255) Else E := '';
      If DlgMode = DM_POPEN Then
      Begin
        If E = '.JVP' Then ListAdd(SR.Name);
      End
      Else If DlgMode = DM_PADD Then
      Begin
        If (E = '.JOV') Or (E = '.J73') Or (E = '.CPL') Or (E = '.CMP') Then ListAdd(SR.Name);
      End
      Else If (E = '.JOV') Or (E = '.J73') Or (E = '.CPL') Or (E = '.CMP') Or (E = '.JVP') Or (E = '.TXT') Or (E = '.INI') Or
              (E = '.CMD') Then ListAdd(SR.Name);
    End;
    FindNext(SR);
  End;
  Dummy := WinInvalidateRect(DlgCl, 0, 0);
End;

Function IsDir(P : String) : Boolean;
Var SR : SearchRec;
Begin
  IsDir := False;
  If P = '' Then Exit;
  If (P[Length(P)] = '\') Or (P[Length(P)] = ':') Then
  Begin
    IsDir := True;
    Exit;
  End;
  FindFirst(P, Directory, SR);
  IsDir := (DosError = 0) And ((SR.Attr And Directory) <> 0);
End;

Procedure OpenFileDlg(Mode : LongInt);
Var Cl : LongInt;
Begin
  CloseDlg;
  DlgMode := Mode;
  { premiere ouverture : C:\JOVIAL (exemples) s'il existe, sinon C:\ }
  If FirstOpen Or (DlgDir = '') Or Not IsDir(DlgDir) Then
  Begin
    If IsDir('C:\JOVIAL') Then DlgDir := 'C:\JOVIAL\' Else DlgDir := 'C:\';
    FirstOpen := False;
  End;
  Case Mode Of
    DM_POPEN : DlgFr := OpenBox('JVOPEN', 'Ouvrir un projet', 470, 360, Cl);
    DM_PADD : DlgFr := OpenBox('JVOPEN', 'Ajouter un fichier au projet', 470, 360, Cl);
  Else
    DlgFr := OpenBox('JVOPEN', 'Ouvrir un fichier', 470, 360, Cl);
  End;
  If DlgFr = 0 Then Exit;
  FillOpenList;
  Dummy := WinSetWindowText(DlgEf, Z(OpenMask));
  Dummy := WinSetFocus(HWND_DESKTOP, DlgEf);
End;

Procedure WinListDlg;
Var Cl, K, W : LongInt;
Begin
  CloseDlg;
  DlgMode := DM_WINLIST;
  DlgFr := OpenBox('JVLIST', Acc('Fen^xtres'), 470, 300, Cl);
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

{ fichiers du projet : Ouvrir, Retirer }
Procedure ProjFilesDlg;
Var Cl, K : LongInt;
Begin
  CloseDlg;
  If ProjName = '' Then
  Begin
    ShowMsg(Acc('Aucun projet ouvert (Projet, Nouveau projet ou Ouvrir un projet).'), 'Projet', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  DlgMode := DM_PFILES;
  DlgFr := OpenBox('JVLIST', 'Fichiers du projet ' + NameOf(ProjName), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := 1 To ProjN Do ListAdd(RelTo(ProjF[K], DirOf(ProjName)));
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Ouvrir'));
  Dummy := MkButton(Cl, ID_DREM, 184, 8, 84, 'Retirer', False);
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

{ premiere ligne de commentaire d'un fichier (" ... " ou % ... % des 20
  premieres lignes ; le "NOM.JOV : " ou "NOM.JOV - " de tete est retire ;
  '' : aucune) }
Function FirstComment(N : String) : String;
Var S, P : String; K, A, B : LongInt; Q : Char;
Begin
  FirstComment := '';
  If Not ROpen(N) Then Exit;
  K := 0;
  While (K < 20) And RLine(S) Do
  Begin
    Inc(K);
    { un exemple en UTF-8 : accents en page 850 }
    S := U8Line(S);
    A := Pos('"', S);
    B := Pos('%', S);
    If (A = 0) Or ((B > 0) And (B < A)) Then A := B;
    If A = 0 Then Continue;
    Q := S[A];
    S := Copy(S, A + 1, 255);
    B := Pos(Q, S);
    If B > 0 Then S := Copy(S, 1, B - 1);
    S := Trim(S);
    If S = '' Then Continue;
    P := UpStr(NameOf(N));
    If UpStr(Copy(S, 1, Length(P) + 3)) = P + ' : ' Then Delete(S, 1, Length(P) + 3)
    Else If UpStr(Copy(S, 1, Length(P) + 3)) = P + ' - ' Then Delete(S, 1, Length(P) + 3);
    FirstComment := S;
    Break;
  End;
  RClose;
End;

{ Fichier, Exemples : les exemples du CD (C:\JOVIAL\*.JOV, *.J73, *.CPL), avec la
  premiere ligne de commentaire de chacun ; Ouvrir (ou double clic)
  ouvre l'exemple choisi }
Procedure ExamplesDlg;
Var Cl, J : LongInt; D, T : String; SR : SearchRec;
Begin
  CloseDlg;
  If IsDir('C:\JOVIAL') Then D := 'C:\JOVIAL\' Else D := WorkDir;
  DlgMode := DM_EXAMPLES;
  DlgFr := OpenBox('JVLIST', 'Exemples Jovial (' + D + ')', 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For J := 1 To 3 Do
  Begin
    Case J Of
      1 : FindFirst(D + '*.JOV', AnyFile, SR);
      2 : FindFirst(D + '*.J73', AnyFile, SR);
    Else
      FindFirst(D + '*.CPL', AnyFile, SR);
    End;
    While DosError = 0 Do
    Begin
      If (SR.Attr And Directory) = 0 Then
      Begin
        T := FirstComment(D + SR.Name);
        ListAdd(Copy(UpStr(SR.Name) + '             ', 1, 13) + Copy(T, 1, 40));
        DlgItems[DlgNItems - 1] := D + UpStr(SR.Name);
      End;
      FindNext(SR);
    End;
  End;
  If DlgNItems = 0 Then
  Begin
    CloseDlg;
    ShowMsg(Acc('Aucun exemple Jovial dans ') + D + '.', 'Exemples', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Ouvrir'));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

Procedure Command(Id : LongInt); Forward;
Procedure ProjAddFile(N : String); Forward;
Procedure OpenAny(N : String); Forward;

Procedure OpenChoice(S : String);
Var P, M : String; K : LongInt;
Begin
  S := Trim(S);
  { chemin complet tape a la suite du masque (*.JOV;*.J73 C:\X\Y.JOV) : la
    derniere unite donnee l'emporte }
  K := Length(S);
  While (K > 2) And (S[K] <> ':') Do Dec(K);
  If K > 2 Then S := Copy(S, K - 1, 255);
  { nom tape devant le masque laisse dans la zone (BONJOUR.JOV*.JOV;*.J73) }
  M := OpenMask;
  If (Length(S) > Length(M)) And (UpStr(Copy(S, Length(S) - Length(M) + 1, 255)) = M) Then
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
    Exit;
  End;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    DlgDir := DlgDir + Copy(S, 2, Length(S) - 2) + '\';
    FillOpenList;
    Exit;
  End;
  If (Length(S) < 2) Or ((S[2] <> ':') And (S[1] <> '\')) Then P := DlgDir + S Else P := S;
  If (Pos('*', P) > 0) Or (Pos('?', P) > 0) Then
  Begin
    DlgDir := DirOf(FullPath(P));
    FillOpenList;
    Exit;
  End;
  If IsDir(P) Then
  Begin
    P := FullPath(P);
    If P[Length(P)] <> '\' Then P := P + '\';
    DlgDir := P;
    FillOpenList;
    Exit;
  End;
  K := DlgMode;
  CloseDlg;
  If K = DM_PADD Then
  Begin
    If Not HasExt(P) Then P := P + '.JOV';
    ProjAddFile(FullPath(P));
  End
  Else If K = DM_POPEN Then
  Begin
    If Not HasExt(P) Then P := P + '.JVP';
    OpenAny(P);
  End
  Else OpenAny(P);
End;

Procedure ProjNewNamed(N : String); Forward;

Procedure DlgDone;
Var S : String; I, V, E, W, C : LongInt;
Begin
  WrB(LongInt(@TxtBuf), 0);
  If DlgEf <> 0 Then Dummy := WinQueryWindowText(DlgEf, 255, LongInt(@TxtBuf));
  S := Trim(GetZ(LongInt(@TxtBuf)));
  Case DlgMode Of
    DM_SAVEAS :
      Begin
        W := DlgWin;
        If (W < 0) Or Not Wins[W].Used Or (S = '') Then
        Begin
          CloseDlg;
          PendCmd := 0;
          Exit;
        End;
        If Not HasExt(S) Then S := S + '.JOV';
        If (Length(S) < 2) Or ((S[2] <> ':') And (S[1] <> '\')) Then S := DlgDir + S;
        S := FullPath(S);
        If FileExists(S) And (S <> Wins[W].FileName) Then
          If AskYesNo(Acc('Le fichier ') + S + Acc(' existe d^ej^a. Le remplacer ?'), 'Enregistrer sous',
                      MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
        CloseDlg;
        If SaveFile(W, S) Then
        Begin
          Wins[W].FileName := S;
          Wins[W].Caption := '';
          Wins[W].ReadOnly := False;
          Wins[W].StValid := 0;
          DlgDir := DirOf(S);
          AddRecent(S);
          UpdateWinMenu;
          StatusMsg := Acc('Enregistr^e : ') + S;
          Redraw;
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
    DM_PARAMS :
      Begin
        CloseDlg;
        RunParams := S;
        IniSave;
        StatusMsg := Acc('Param^gtres du programme : ') + S;
        RedrawStatus;
      End;
    DM_PNEW :
      Begin
        CloseDlg;
        If S <> '' Then ProjNewNamed(S);
      End;
    DM_OPEN, DM_POPEN, DM_PADD :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If ((S = '') Or (Pos('*', S) > 0)) And (I >= 0) And (I < DlgNItems) Then
        Begin
          { la ligne choisie dans la liste, si la zone n'a que le masque }
          If (S = '') Or (UpStr(S) = OpenMask) Then S := DlgItems[I];
        End;
        OpenChoice(S);
      End;
    DM_PFILES :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        CloseDlg;
        If (I >= 0) And (I < ProjN) Then If OpenDoc(ProjF[I + 1], False) >= 0 Then ;
      End;
    DM_EXAMPLES :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        CloseDlg;
        If (I >= 0) And (I < DlgNItems) Then If OpenDoc(DlgItems[I], False) >= 0 Then ;
      End;
    DM_PROCS :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        W := DlgWin;
        CloseDlg;
        If (I >= 0) And (I < DlgNItems) And (W >= 0) And Wins[W].Used Then
        Begin
          Val(DlgItems[I], V, E);
          If E = 0 Then
          Begin
            Activate(W);
            GotoLineCol(W, V, IndentOf(GetLine(W, V - 1)) + 1);
          End;
        End;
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
                                 8, 44, 432, 18, H, HWND_TOP, ID_DEF, 0, 0);
        Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
        Dummy := MkButton(H, ID_DOK, 264, 8, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 356, 8, 84, 'Annuler', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        DlgText(Hps, Rc[3], 8, 10, DlgPrompt, CLR_BLACK);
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
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  OpenProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                 8, 266, 444, 18, H, HWND_TOP, ID_DEF, 0, 0);
        Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
        DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 40, 444, 196, H, HWND_TOP, ID_DLIST, 0, 0);
        Dummy := MkButton(H, ID_DOK, 276, 8, 84, 'Ouvrir', True);
        Dummy := MkButton(H, ID_DCANCEL, 368, 8, 84, 'Annuler', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        DlgText(Hps, Rc[3], 8, Rc[3] - 284 - 20, 'Nom du fichier :', CLR_BLACK);
        DlgText(Hps, Rc[3], 8, Rc[3] - 236 - 20, Acc('R^epertoire : ') + DlgDir, CLR_DARKBLUE);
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
            Dummy := WinSetWindowText(DlgEf, Z(''));
            OpenChoice(DlgItems[I]);
          End
          Else If Hi16(Mp1) = LN_SELECT Then
            If DlgItems[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, Z(DlgItems[I]));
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

Procedure ProjRemoveAt(I : LongInt); Forward;

Function ListProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  ListProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := 0;
        DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 40, 444, 210, H, HWND_TOP, ID_DLIST, 0, 0);
        Dummy := MkButton(H, ID_DOK, 276, 8, 84, 'Activer', True);
        Dummy := MkButton(H, ID_DCANCEL, 368, 8, 84, 'Annuler', False);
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
      Else If Lo16(Mp1) = ID_DREM Then
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < ProjN) Then
        Begin
          ProjRemoveAt(I + 1);
          ProjFilesDlg;
        End;
      End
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
  Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 200, 0);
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

Procedure FindClose;
Begin
  KillBox(FindFr);
  FindFr := 0; FindCl := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ lire la boite : texte, remplacement, options }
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
  { mot sous le curseur (ou selection d'une ligne) comme texte cherche }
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
  If Repl Then FindFr := OpenBox('JVFIND', 'Remplacer', 470, 196, Cl)
  Else FindFr := OpenBox('JVFIND', 'Rechercher', 470, 196, Cl);
  If FindCl <> 0 Then
  Begin
    Dummy := WinSendMsg(WinWindowFromID(FindCl, ID_FTEXT), EM_SETSEL, Length(FindText) Shl 16, 0);
    Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(FindCl, ID_FTEXT));
  End;
End;

{ ==================================================================== }
{ Options du compilateur                                                }
{ ==================================================================== }

Procedure OptFill(H : LongInt; Def : Boolean);
Var T : LongInt;
Begin
  If Def Then
  Begin
    T := TG_OS2;
    SetCheck(H, ID_OPAUSE, True);
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OINC), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OOUT), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OERR), Z('100'));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OEXTRA), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OPLC), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OSTACK), Z(''));
    SetCheck(H, ID_ONOWARN, False);
    SetCheck(H, ID_ONOCHK, False);
  End
  Else T := Target;
  SetCheck(H, ID_OOS2, T = TG_OS2);
  SetCheck(H, ID_OWIN, T = TG_WIN);
  SetCheck(H, ID_ODOS, T = TG_DOS);
End;

Procedure OptClose(Ok : Boolean);
Var S : String; V, E : LongInt;
Begin
  If OptFr = 0 Then Exit;
  If Ok Then
  Begin
    OptPause := CtlChecked(OptCl, ID_OPAUSE);
    OptInc := CtlText(OptCl, ID_OINC);
    OptOut := CtlText(OptCl, ID_OOUT);
    Val(CtlText(OptCl, ID_OERR), V, E);
    If (E = 0) And (V >= 1) And (V <= 1000) Then OptErrLim := V;
    OptExtra := CtlText(OptCl, ID_OEXTRA);
    S := CtlText(OptCl, ID_OPLC);
    If S <> '' Then JvcFixed := UpStr(FullPath(S)) Else JvcFixed := '';
    OptNoWarn := CtlChecked(OptCl, ID_ONOWARN);
    OptNoChecks := CtlChecked(OptCl, ID_ONOCHK);
    S := CtlText(OptCl, ID_OSTACK);
    Val(S, V, E);
    If S = '' Then OptStack := 0
    Else If (E = 0) And (V >= 4096) And (V <= 16777216) Then OptStack := V;
    If CtlChecked(OptCl, ID_OWIN) Then SetTarget(TG_WIN)
    Else If CtlChecked(OptCl, ID_ODOS) Then SetTarget(TG_DOS)
    Else SetTarget(TG_OS2);
    { la prochaine execution recompile }
    LastSig := '';
    IniSave;
    StatusMsg := 'Options de JOVIALC : /T:' + TargetOpt(Target) + ' /ERRLIMIT:' + IStr(OptErrLim);
    If OptNoWarn Then StatusMsg := StatusMsg + ' /NOWARN';
    If OptNoChecks Then StatusMsg := StatusMsg + ' /NOCHECKS';
    If OptStack > 0 Then StatusMsg := StatusMsg + ' /STACK:' + IStr(OptStack);
    If Trim(OptInc) <> '' Then StatusMsg := StatusMsg + ' /I:' + Trim(OptInc);
  End;
  KillBox(OptFr);
  OptFr := 0; OptCl := 0;
  MenuStates;
  Redraw;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Procedure MenuStates; Forward;

Function OptProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  OptProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        OptCl := H;
        Dummy := WinCreateWindow(H, WC_STATIC, Z('Cible'), WS_VISIBLE Or SS_GROUPBOX, 8, 268, 458, 48, H, HWND_TOP,
                                 ID_OGRP, 0, 0);
        Dummy := MkRadio(H, ID_OOS2, 20, 276, 140, 'OS/2 (LX)', Target = TG_OS2, True);
        Dummy := MkRadio(H, ID_OWIN, 170, 276, 140, 'Windows (PE)', Target = TG_WIN, False);
        Dummy := MkRadio(H, ID_ODOS, 320, 276, 130, 'DOS (MZ)', Target = TG_DOS, False);
        Dummy := MkCheck(H, ID_OPAUSE, 12, 240, 226, Acc('Pause apr^gs l''ex^ecution'), OptPause);
        If OptStack > 0 Then Dummy := MkEntry(H, ID_OSTACK, 374, 241, 90, IStr(OptStack))
        Else Dummy := MkEntry(H, ID_OSTACK, 374, 241, 90, '');
        Dummy := MkCheck(H, ID_ONOWARN, 12, 214, 226, 'Sans avertissements', OptNoWarn);
        Dummy := MkCheck(H, ID_ONOCHK, 236, 214, 236, Acc('Sans contr^oles (/NOCHECKS)'), OptNoChecks);
        Dummy := MkEntry(H, ID_OINC, 214, 184, 250, OptInc);
        Dummy := MkEntry(H, ID_OOUT, 214, 158, 250, OptOut);
        Dummy := MkEntry(H, ID_OERR, 214, 132, 60, IStr(OptErrLim));
        Dummy := MkEntry(H, ID_OEXTRA, 214, 106, 250, OptExtra);
        Dummy := MkEntry(H, ID_OPLC, 214, 80, 250, JvcFixed);
        Dummy := MkButton(H, ID_DOK, 12, 10, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 102, 10, 84, 'Annuler', False);
        Dummy := MkButton(H, ID_ODEF, 192, 10, 100, Acc('Par d^efaut'), False);
        Dummy := MkButton(H, ID_OHELP, 330, 10, 134, 'Aide de JOVIALC', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DlgText(Hps, Hh, 240, Hh - 258, 'Pile (/STACK:) :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 202, Acc('R^epertoires (/I:) :'), CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 176, Acc('Ex^ecutable (/O:) :'), CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 150, Acc('Limite d''erreurs :'), CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 124, 'Autres options :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 98, 'Compilateur :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 72, Acc('R^epertoires s^epar^es par des ; - Ex^ecutable vide :'), CLR_DARKGRAY);
        DlgText(Hps, Hh, 12, Hh - 56, Acc('nom du source. Compilateur vide : EDI, C:\ puis PATH.'),
                CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_DOK : OptClose(True);
        ID_ODEF : OptFill(H, True);
        ID_OHELP : ShowTextWin('Le compilateur JOVIALC', 'OPT');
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
  OptFr := OpenBox('JVOPTS', 'Options du compilateur Jovial (JOVIALC)', 480, 352, Cl);
  If OptCl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(OptCl, ID_OINC));
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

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

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

Function ChkA(B : Boolean) : LongInt;
Begin
  If B Then ChkA := MIA_CHECKED Else ChkA := 0;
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

{ menu Fenetre : la liste des fenetres ouvertes (a jour a chaque
  ouverture ou fermeture, le menu est pret avant d'etre deroule) }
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

Procedure MenuStates;
Var W : LongInt;
Begin
  { Fichier, Encodage : le source actif }
  W := SrcWin;
  MenuAttr(CM_ENCUTF8, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_UTF8));
  MenuAttr(CM_ENCBOM, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_BOM));
  MenuAttr(CM_ENC850, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_850));
  MenuAttr(CM_REOPENU8, MIA_DISABLED, (W < 0) Or (Wins[W].FileName = '') Or (Wins[W].Caption <> ''));
  MenuAttr(CM_REOPEN850, MIA_DISABLED, (W < 0) Or (Wins[W].FileName = '') Or (Wins[W].Caption <> ''));
  MenuAttr(CM_STOP, MIA_DISABLED, Not CompBusy);
  MenuAttr(CM_VTOOL, MIA_CHECKED, ShowTool);
  MenuAttr(CM_VSTATUS, MIA_CHECKED, ShowStatus);
  MenuAttr(CM_VLINES, MIA_CHECKED, ShowLines);
  MenuAttr(CM_TOS2, MIA_CHECKED, Target = TG_OS2);
  MenuAttr(CM_TWIN, MIA_CHECKED, Target = TG_WIN);
  MenuAttr(CM_TDOS, MIA_CHECKED, Target = TG_DOS);
  MenuAttr(CM_PAUSE, MIA_CHECKED, OptPause);
  MenuAttr(CM_PADD, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PADDF, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PREMOVE, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PFILES, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PCLOSE, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PMAIN, MIA_DISABLED, ProjName = '');
End;

{ barre de menus a la facon d'OS/2 : Fichier, Edition, Recherche, Projet,
  Compiler, Executer, Outils, Fenetre, Aide (neuf menus : la barre tient
  sur une ligne a 640 points) }
Procedure BuildMenu;
Var H0, H1, H2, K, N : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  { Fichier }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouveau' + Chr(9) + 'Ctrl+N');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_TPLMENU, Acc('Nouveau ^a partir d''un ~mod^gle'));
  H2 := MenuOpen;
  N := TplCount;
  If N > 9 Then N := 9;
  For K := 1 To N Do MItem(MIS_TEXT, 0, CM_TPL0 + K - 1, TplName(K));
  MenuClose(H2, N);
  MItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir...' + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT, 0, CM_EXAMPLES, 'E~xemples...');
  MSep;
  MItem(MIS_TEXT, 0, CM_SAVE, '~Enregistrer' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_SAVEAS, 'Enregistrer ~sous...');
  MItem(MIS_TEXT, 0, CM_SAVEALL, 'Enregistrer ~tout');
  { encodage du source (coche : celui de l'enregistrement) }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_ENCMENU, 'Encod~age');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_ENCUTF8, '~UTF-8');
  MItem(MIS_TEXT, 0, CM_ENCBOM, 'UTF-8 avec ~BOM');
  MItem(MIS_TEXT, 0, CM_ENC850, 'Page de codes ~850');
  MSep;
  MItem(MIS_TEXT, 0, CM_REOPENU8, 'Rouvrir en U~TF-8');
  MItem(MIS_TEXT, 0, CM_REOPEN850, 'Rouvrir en ~page 850');
  MenuClose(H2, 6);
  MItem(MIS_TEXT, 0, CM_CLOSE, '~Fermer' + Chr(9) + 'Alt+F3');
  MSep;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_RECMENU, Acc('Fichiers ~r^ecents'));
  H2 := MenuOpen;
  MItem(MIS_TEXT, MIA_DISABLED, CM_RECNONE, '(aucun)');
  MenuClose(H2, 1);
  MSep;
  MItem(MIS_TEXT, 0, CM_EXIT, '~Quitter' + Chr(9) + 'Alt+X');
  MenuClose(H1, 14);
  { Edition }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Edition');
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
  MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter % %' + Chr(9) + 'Ctrl+K');
  MItem(MIS_TEXT, 0, CM_UNCOMMENT, Acc('~D^ecommenter') + Chr(9) + 'Ctrl+U');
  MItem(MIS_TEXT, 0, CM_INDENT, '~Indenter' + Chr(9) + 'Tab');
  MItem(MIS_TEXT, 0, CM_UNINDENT, Acc('D^esi~ndenter') + Chr(9) + 'Maj+Tab');
  MenuClose(H1, 13);
  { Recherche }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 250, '~Recherche');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_FIND, '~Rechercher...' + Chr(9) + 'Ctrl+F');
  MItem(MIS_TEXT, 0, CM_FINDNEXT, 'Rechercher le ~suivant' + Chr(9) + 'F3');
  MItem(MIS_TEXT, 0, CM_REPLACE, 'Re~mplacer...' + Chr(9) + 'Ctrl+H');
  MSep;
  MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
  MItem(MIS_TEXT, 0, CM_MATCH, Acc('~Parenth^gse, crochet correspondant') + Chr(9) + 'Ctrl+B');
  MSep;
  MItem(MIS_TEXT, 0, CM_PROCS, Acc('Proc^e~dures du fichier...') + Chr(9) + 'Ctrl+L');
  MItem(MIS_TEXT, 0, CM_GODEF, Acc('Aller ^a la ~d^efinition') + Chr(9) + 'F12');
  MItem(MIS_TEXT, 0, CM_INCOPEN, 'Ouvrir le ~COMPOOL (!COMPOOL)');
  MenuClose(H1, 10);
  { Projet }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Projet');
  H1 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_TGTMENU, '~Cible');
  H2 := MenuOpen;
  MItem(MIS_TEXT, ChkA(Target = TG_OS2), CM_TOS2, '~OS/2 (LX)');
  MItem(MIS_TEXT, ChkA(Target = TG_WIN), CM_TWIN, '~Windows (PE)');
  MItem(MIS_TEXT, ChkA(Target = TG_DOS), CM_TDOS, '~DOS (MZ)');
  MenuClose(H2, 3);
  MItem(MIS_TEXT, 0, CM_OPTIONS, '~Options du compilateur...');
  MSep;
  MItem(MIS_TEXT, 0, CM_PNEW, '~Nouveau projet...');
  MItem(MIS_TEXT, 0, CM_POPEN, 'Ou~vrir un projet...');
  MItem(MIS_TEXT, 0, CM_PADD, '~Ajouter le fichier actif');
  MItem(MIS_TEXT, 0, CM_PADDF, 'Ajouter des ~fichiers...');
  MItem(MIS_TEXT, 0, CM_PREMOVE, '~Retirer le fichier actif');
  MItem(MIS_TEXT, 0, CM_PMAIN, Acc('Fichier actif = ~principal'));
  MItem(MIS_TEXT, 0, CM_PFILES, 'Fichiers du pro~jet...');
  MItem(MIS_TEXT, 0, CM_PCLOSE, 'F~ermer le projet');
  MenuClose(H1, 11);
  { Compiler }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 500, '~Compiler');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_COMPILE, '~Compiler' + Chr(9) + 'F9');
  MItem(MIS_TEXT, 0, CM_SYNTAX, Acc('~V^erifier la syntaxe') + Chr(9) + 'Maj+F9');
  MItem(MIS_TEXT, 0, CM_COMPALL, 'Compiler ~tout');
  MSep;
  MItem(MIS_TEXT, MIA_DISABLED, CM_STOP, Acc('~Arr^xter') + Chr(9) + Acc('^Echap'));
  MSep;
  MItem(MIS_TEXT, 0, CM_NEXTERR, 'Erreur ~suivante' + Chr(9) + 'F8');
  MItem(MIS_TEXT, 0, CM_PREVERR, Acc('Erreur ~pr^ec^edente') + Chr(9) + 'Maj+F8');
  MSep;
  MItem(MIS_TEXT, 0, CM_INFO, '~Information...');
  MenuClose(H1, 10);
  { Executer }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 550, Acc('E~x^ecuter'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RUN, Acc('~Ex^ecuter') + Chr(9) + 'Ctrl+F9');
  MItem(MIS_TEXT, 0, CM_PARAMS, Acc('~Param^gtres d''ex^ecution...'));
  MSep;
  MItem(MIS_TEXT, ChkA(OptPause), CM_PAUSE, Acc('P~ause apr^gs l''ex^ecution'));
  MenuClose(H1, 4);
  { Outils }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, '~Outils');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_VMSG, Acc('Fen^xtre ~Messages'));
  MItem(MIS_TEXT, ChkA(ShowTool), CM_VTOOL, '~Barre d''outils');
  MItem(MIS_TEXT, ChkA(ShowStatus), CM_VSTATUS, Acc('Barre d''^e~tat'));
  MItem(MIS_TEXT, ChkA(ShowLines), CM_VLINES, Acc('~Num^eros de ligne'));
  MSep;
  MItem(MIS_TEXT, 0, CM_KWCASE, Acc('Mots ~r^eserv^es en MAJUSCULES'));
  MSep;
  MItem(MIS_TEXT, 0, CM_OPTIONS, Acc('~Options (cible, r^epertoires)...'));
  MenuClose(H1, 8);
  { Fenetre }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 600, Acc('Fe~n^xtre'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_CASCADE, '~Cascade');
  MItem(MIS_TEXT, 0, CM_TILE, Acc('~Mosa^tque'));
  MItem(MIS_TEXT, 0, CM_NEXT, '~Suivante' + Chr(9) + 'F6');
  MItem(MIS_TEXT, 0, CM_WINLIST, '~Liste...' + Chr(9) + 'Alt+0');
  MSep;
  MItem(MIS_TEXT, 0, CM_CLOSEALL, '~Fermer tout');
  MenuClose(H1, 6);
  { Aide }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 700, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_HELP, '~Aide de Jovial Developer' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Touches');
  MSep;
  MItem(MIS_TEXT, 0, CM_LANG, '~Langage Jovial 73');
  MItem(MIS_TEXT, 0, CM_LIBS, Acc('~Fonctions pr^ed^efinies'));
  MItem(MIS_TEXT, 0, CM_ATTRS, Acc('~Entr^ees-sorties (OUTPUT, INPUT)'));
  MItem(MIS_TEXT, 0, CM_HELPOPT, '~Compilateur JOVIALC (options)');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Jovial Developer...');
  MenuClose(H1, 9);
  MenuClose(H0, 9);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
  BuildRecentMenu;
  UpdateWinMenu;
End;

Procedure SetTarget(T : LongInt);
Begin
  Target := T;
  MenuAttr(CM_TOS2, MIA_CHECKED, T = TG_OS2);
  MenuAttr(CM_TWIN, MIA_CHECKED, T = TG_WIN);
  MenuAttr(CM_TDOS, MIA_CHECKED, T = TG_DOS);
  StatusMsg := 'Cible : ' + TargetName(T);
  Redraw;
End;

{ menu contextuel au point (X, Y) de PM }
Procedure ShowContext(X, Y : LongInt);
Var H0, W, A, N : LongInt;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  MenuLen := 0;
  H0 := MenuOpen;
  If Wins[W].Kind = WK_MSG Then
  Begin
    If (MsgSel >= 0) And (MsgSel < MsgCount) Then A := 0 Else A := MIA_DISABLED;
    MItem(MIS_TEXT, A, CM_MSGGO, Acc('~Aller ^a ce message') + Chr(9) + Acc('Entr^ee'));
    MItem(MIS_TEXT, A, CM_MSGCOPY, '~Copier ce message');
    MSep;
    MItem(MIS_TEXT, 0, CM_NEXTERR, 'Erreur ~suivante' + Chr(9) + 'F8');
    MItem(MIS_TEXT, 0, CM_PREVERR, Acc('Erreur ~pr^ec^edente') + Chr(9) + 'Maj+F8');
    MSep;
    MItem(MIS_TEXT, 0, CM_MSGCLR, '~Effacer les messages');
    N := 7;
  End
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
    MItem(MIS_TEXT, 0, CM_MATCH, Acc('Parenth^gse co~rrespondante') + Chr(9) + 'Ctrl+B');
    MItem(MIS_TEXT, 0, CM_GODEF, Acc('Aller ^a la ~d^efinition') + Chr(9) + 'F12');
    MSep;
    MItem(MIS_TEXT, 0, CM_FIND, 'Rec~hercher...' + Chr(9) + 'Ctrl+F');
    MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
    MSep;
    MItem(MIS_TEXT, 0, CM_COMPILE, 'Compil~er' + Chr(9) + 'F9');
    MItem(MIS_TEXT, 0, CM_SYNTAX, Acc('~V^erifier la syntaxe') + Chr(9) + 'Maj+F9');
    MItem(MIS_TEXT, 0, CM_RUN, Acc('Ex^ecute~r') + Chr(9) + 'Ctrl+F9');
    N := 17;
  End;
  MenuClose(H0, N);
  If CtxMenu <> 0 Then Dummy := WinDestroyWindow(CtxMenu);
  CtxMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
  If CtxMenu <> 0 Then Dummy := WinPopupMenu(Client, Client, CtxMenu, X, Y, 0, 0);
End;

{ Maj+F10 : menu contextuel au curseur du texte }
Procedure ContextAtCursor;
Var W, X1, Y1, X2, Y2, X, Y : LongInt;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  TextArea(W, X1, Y1, X2, Y2);
  If Wins[W].Kind = WK_MSG Then
  Begin
    X := X1 + 40;
    Y := MinI(Y2 - 1, MaxI(Y1, Y1 + (MsgSel - Wins[W].TopL + 1) * CHH));
  End
  Else
  Begin
    X := MinI(X2 - 1, MaxI(X1, TextX0(W) + (Wins[W].CX - Wins[W].LeftC) * CHW));
    Y := MinI(Y2 - 1, MaxI(Y1, Y1 + (Wins[W].CY - Wins[W].TopL + 1) * CHH));
  End;
  ShowContext(X, CH - 1 - Y);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd(Acc('F1 aide, F2/Ctrl+S enregistrer, Ctrl+O ouvrir, Ctrl+N nouveau, Alt+F3 fermer, F6 fen^xtre suivante, ') +
       Acc('Alt+0 liste des fen^xtres, Alt+X quitter. '));
  LAdd(Acc('F9 compiler, Maj+F9 v^erifier la syntaxe, Ctrl+F9 ex^ecuter, ^Echap arr^xter JOVIALC, ') +
       Acc('F8 / Maj+F8 erreur suivante / pr^ec^edente. '));
  LAdd(Acc('Ctrl+Z annuler, Ctrl+Y r^etablir, Ctrl+X/C/V presse-papiers, Ctrl+A tout s^electionner, ') +
       Acc('Ctrl+F rechercher, F3 suivant, Ctrl+H remplacer, Ctrl+G aller ^a la ligne. '));
  LAdd(Acc('Ctrl+K commenter % %, Ctrl+U d^ecommenter, Tab/Maj+Tab indenter, Ctrl+B parenth^gse ') +
       Acc('correspondante, Ctrl+L proc^edures du fichier, F12 d^efinition ou COMPOOL, Ins insertion/refrappe. '));
  LAdd(Acc('Bouton 2 ou Maj+F10 : menu contextuel.'));
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Outils propres au Jovial : nom de fichier d'un source, procedures du  }
{ fichier, aller a la definition, COMPOOL, mots reserves en majuscules  }
{ ==================================================================== }

{ le nom (identificateur) qui commence en K dans S (blancs sautes) }
Function NameAt(Const S : String; K : LongInt) : String;
Var J : LongInt;
Begin
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  J := K;
  While (J <= Length(S)) And (JovIdCh(S[J]) Or ((S[J] = '''') And (J > K) And (J < Length(S)) And
        IsLetter(S[J + 1]))) Do Inc(J);
  NameAt := Copy(S, K, J - K);
End;

{ une ligne de code (CodeOf, MAJUSCULES) qui declare une unite : rend son
  nom ('' sinon) et son genre dans Kd : 'PROGRAM' (START PROGRAM X,
  PROGRAM X), 'COMPOOL' (START COMPOOL X), 'PROC', 'DEF PROC', 'REF PROC',
  et pour le dialecte de DEV-COOLS 'MODULE', 'PROCEDURE', 'FUNCTION' }
Function UnitHead(T : String; Var Kd : String) : String;
Var W1, Nm : String;
Begin
  UnitHead := '';
  Kd := '';
  If StartsWord(T, 'START') Then T := Trim(Copy(T, 6, 255));
  W1 := NameAt(T, 1);
  If (W1 = 'DEF') Or (W1 = 'REF') Then
  Begin
    T := Trim(Copy(T, Length(W1) + 1, 255));
    If Not StartsWord(T, 'PROC') Then Exit;
    Kd := W1 + ' PROC';
    T := Trim(Copy(T, 5, 255));
  End
  Else If (W1 = 'PROC') Or (W1 = 'PROGRAM') Or (W1 = 'COMPOOL') Or (W1 = 'MODULE') Or
          (W1 = 'PROCEDURE') Or (W1 = 'FUNCTION') Then
  Begin
    Kd := W1;
    T := Trim(Copy(T, Length(W1) + 1, 255));
  End
  Else Exit;
  Nm := NameAt(T, 1);
  If (Nm = '') Or Not IsLetter(Nm[1]) Then
  Begin
    Kd := '';
    Exit;
  End;
  UnitHead := Nm;
End;

{ procedure ou programme defini par la ligne de code T (pas REF PROC,
  qui n'est qu'une declaration) : son nom ('' sinon) }
Function ProcHead(Const T : String) : String;
Var Kd, Nm : String;
Begin
  Nm := UnitHead(T, Kd);
  If (Kd = 'REF PROC') Or (Kd = 'COMPOOL') Then Nm := '';
  ProcHead := Nm;
End;

{ declaration de donnee ou de macro de la ligne de code T : son nom
  ('' sinon) : DEFINE NOM, TYPE NOM, TABLE NOM, BLOCK NOM, ITEM NOM (avec
  CONSTANT ou STATIC devant) ; pour F12 sur un nom qui n'est pas une
  procedure (constante d'un COMPOOL, macro...) }
Function DeclHead(T : String) : String;
Var W1 : String;
Begin
  DeclHead := '';
  If StartsWord(T, 'START') Then T := Trim(Copy(T, 6, 255));
  W1 := NameAt(T, 1);
  If (W1 = 'CONSTANT') Or (W1 = 'STATIC') Then
  Begin
    T := Trim(Copy(T, Length(W1) + 1, 255));
    W1 := NameAt(T, 1);
  End;
  If (W1 <> 'DEFINE') And (W1 <> 'TYPE') And (W1 <> 'TABLE') And (W1 <> 'BLOCK') And (W1 <> 'ITEM') Then Exit;
  DeclHead := NameAt(T, Length(W1) + 1);
End;

{ la ligne de code T definit-elle Nm ? procedure ou programme ; avec
  Decl, aussi une declaration (DeclHead) }
Function DefinesName(Const T, Nm : String; Decl : Boolean) : Boolean;
Begin
  DefinesName := (ProcHead(T) = Nm) Or (Decl And (DeclHead(T) = Nm));
End;

{ nom de fichier propose pour le document W : le programme ("PROGRAM
  BONJOUR;" -> BONJOUR.JOV), le COMPOOL ("START COMPOOL NAVCONST;" ->
  NAVCONST.CPL), sinon la premiere procedure ; 8 caracteres au plus :
  noms 8.3 d'OS2-Zero }
Function UnitFileName(W : LongInt) : String;
Var K, St : LongInt; S, T, Nm, Kd, First : String;
Begin
  UnitFileName := 'SANSNOM' + IStr(Wins[W].Untitled) + '.JOV';
  First := '';
  St := ST_NORMAL;
  For K := 0 To MinI(Wins[W].NLines, 300) - 1 Do
  Begin
    S := GetLine(W, K);
    T := CodeOfSt(S, St);
    St := LexLine(S, St, False);
    If T = '' Then Continue;
    Nm := UnitHead(T, Kd);
    If Nm = '' Then Continue;
    Nm := Copy(Nm, 1, 8);
    While Pos('''', Nm) > 0 Do Delete(Nm, Pos('''', Nm), 1);
    If (Kd = 'PROGRAM') Or (Kd = 'MODULE') Then
    Begin
      UnitFileName := UpStr(Nm) + '.JOV';
      Exit;
    End;
    If Kd = 'COMPOOL' Then
    Begin
      UnitFileName := UpStr(Nm) + '.CPL';
      Exit;
    End;
    If (First = '') And (Kd <> 'REF PROC') Then First := UpStr(Nm);
  End;
  If First <> '' Then UnitFileName := First + '.JOV';
End;

{ ligne (0..) de la procedure Nm dans le document W (Decl : ou de sa
  declaration) ; -1 : absente }
Function ProcLineIn(W : LongInt; Nm : String; Decl : Boolean) : LongInt;
Var K, St : LongInt; S : String;
Begin
  ProcLineIn := -1;
  St := ST_NORMAL;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    If DefinesName(CodeOfSt(S, St), Nm, Decl) Then
    Begin
      ProcLineIn := K;
      Exit;
    End;
    St := LexLine(S, St, False);
  End;
End;

{ ligne (0..) de la procedure Nm dans le fichier N (lu sur le disque ;
  Decl : ou de sa declaration) ; -1 : absente }
Function ProcLineInFile(N, Nm : String; Decl : Boolean) : LongInt;
Var K, St : LongInt; S : String;
Begin
  ProcLineInFile := -1;
  If Not ROpen(N) Then Exit;
  St := ST_NORMAL;
  K := 0;
  While RLine(S) Do
  Begin
    If DefinesName(CodeOfSt(S, St), Nm, Decl) Then
    Begin
      ProcLineInFile := K;
      Break;
    End;
    St := LexLine(S, St, False);
    Inc(K);
  End;
  RClose;
End;

{ nom du COMPOOL d'une ligne !COMPOOL de W ('' si la ligne L n'en est
  pas une) : !COMPOOL 'NOM'; !COMPOOL ('NOM') X, Y; !COMPOOL NOM; }
Function IncludeName(W, L : LongInt) : String;
Var S, U : String; K, J : LongInt;
Begin
  IncludeName := '';
  S := Trim(GetLine(W, L));
  U := UpStr(S);
  K := Pos('!COMPOOL', U);
  If K = 0 Then Exit;
  K := K + 8;
  While (K <= Length(S)) And ((S[K] = ' ') Or (S[K] = '(')) Do Inc(K);
  If K > Length(S) Then Exit;
  If S[K] = '''' Then
  Begin
    J := K + 1;
    While (J <= Length(S)) And (S[J] <> '''') Do Inc(J);
    IncludeName := Trim(Copy(S, K + 1, J - K - 1));
    Exit;
  End;
  J := K;
  While (J <= Length(S)) And (JovIdCh(S[J]) Or (S[J] = '.') Or (S[J] = '\') Or (S[J] = ':')) Do Inc(J);
  IncludeName := Copy(S, K, J - K);
End;

{ chemin du COMPOOL Nm, comme le cherche JOVIALC : repertoire du source
  W, puis repertoires /I: ; sans extension, essai de .CPL, .JOV, .CMP,
  .J73 (nom ramene a 8 caracteres) ('' : introuvable) }
Function FindInclude(W : LongInt; Nm : String) : String;
Const NEXT = 5;
  Exts : Array[1..NEXT] Of String[4] = ('', '.CPL', '.JOV', '.CMP', '.J73');
Var D, R, T, P, N8 : String; K, E : LongInt;
Begin
  FindInclude := '';
  If Nm = '' Then Exit;
  N8 := Nm;
  If Not HasExt(N8) And (Length(N8) > 8) Then N8 := Copy(N8, 1, 8);
  If Wins[W].FileName <> '' Then D := DirOf(Wins[W].FileName) Else D := WorkDir;
  R := D + ';' + Trim(OptInc);
  While R <> '' Do
  Begin
    K := 1;
    While (K <= Length(R)) And (R[K] <> ';') And (R[K] <> ',') Do Inc(K);
    T := Trim(Copy(R, 1, K - 1));
    Delete(R, 1, K);
    If T = '' Then Continue;
    If T[Length(T)] <> '\' Then T := T + '\';
    For E := 1 To NEXT Do
    Begin
      If (E = 1) And Not HasExt(Nm) Then Continue;
      If (E > 1) And HasExt(Nm) Then Break;
      If E = 1 Then P := Nm Else P := N8 + Exts[E];
      If Not ((Length(P) >= 2) And ((P[2] = ':') Or (P[1] = '\'))) Then P := T + P;
      If (FindDoc(FullPath(P)) >= 0) Or FileExists(P) Then
      Begin
        FindInclude := FullPath(P);
        Exit;
      End;
    End;
  End;
End;

{ ouvrir le COMPOOL de la ligne !COMPOOL courante ; faux si la ligne
  n'est pas une directive !COMPOOL }
Function OpenIncludeAt(W : LongInt) : Boolean;
Var Nm, P : String;
Begin
  OpenIncludeAt := False;
  If (W < 0) Or (Wins[W].Caption <> '') Then Exit;
  Nm := IncludeName(W, Wins[W].CY);
  If Nm = '' Then Exit;
  OpenIncludeAt := True;
  P := FindInclude(W, Nm);
  If P = '' Then
  Begin
    StatusMsg := Acc('COMPOOL introuvable : ') + Nm + Acc(' (.CPL, .JOV : r^epertoire du source et r^epertoires /I:)');
    RedrawStatus;
    Exit;
  End;
  If OpenDoc(P, False) >= 0 Then
  Begin
    StatusMsg := 'COMPOOL : ' + P;
    Redraw;
  End;
End;

{ F12 : sur une ligne !COMPOOL, ouvrir le COMPOOL ; sinon aller a la
  procedure dont le nom est sous le curseur : dans le fichier, dans les
  autres fichiers Jovial ouverts, puis dans les sources .JOV/.J73/.CPL du
  repertoire du fichier ; a defaut, second passage pour la declaration
  du nom (DEFINE, TYPE, TABLE, BLOCK, ITEM) dans le meme ordre }
Procedure GoDefinition;
Var W, K, L, J, P : LongInt; Nm, D, N, Wh : String; SR : SearchRec; Dc : Boolean;
Begin
  W := SrcWin;
  If (W < 0) Or (Wins[W].Caption <> '') Then
  Begin
    StatusMsg := Acc('Aucun source Jovial actif.');
    RedrawStatus;
    Exit;
  End;
  If OpenIncludeAt(W) Then Exit;
  Nm := UpStr(WordAt(W, False));
  If (Nm = '') Or Not IsLetter(Nm[1]) Then
  Begin
    StatusMsg := Acc('Placez le curseur sur un nom (proc^edure, item, DEFINE...) ou sur une ligne !COMPOOL.');
    RedrawStatus;
    Exit;
  End;
  { premier passage : les procedures ; second : les declarations }
  For P := 1 To 2 Do
  Begin
    Dc := P = 2;
    If Dc Then Wh := Acc('D^eclaration de ') Else Wh := Acc('Proc^edure ');
    L := ProcLineIn(W, Nm, Dc);
    If L >= 0 Then
    Begin
      GotoLineCol(W, L + 1, IndentOf(GetLine(W, L)) + 1);
      StatusMsg := Wh + Nm + Acc(' : ligne ') + IStr(L + 1);
      Redraw;
      Exit;
    End;
    For K := 0 To MAXWIN - 1 Do
      If (K <> W) And Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].Caption = '') Then
      Begin
        L := ProcLineIn(K, Nm, Dc);
        If L >= 0 Then
        Begin
          Activate(K);
          GotoLineCol(K, L + 1, IndentOf(GetLine(K, L)) + 1);
          StatusMsg := Wh + Nm + ' : ' + WinTitle(K) + ', ligne ' + IStr(L + 1);
          Redraw;
          Exit;
        End;
      End;
    If Wins[W].FileName <> '' Then D := DirOf(Wins[W].FileName) Else D := WorkDir;
    For J := 1 To 3 Do
    Begin
      Case J Of
        1 : FindFirst(D + '*.JOV', AnyFile, SR);
        2 : FindFirst(D + '*.J73', AnyFile, SR);
      Else
        FindFirst(D + '*.CPL', AnyFile, SR);
      End;
      While DosError = 0 Do
      Begin
        N := FullPath(D + SR.Name);
        If (FindDoc(N) < 0) And ((SR.Attr And Directory) = 0) Then
        Begin
          L := ProcLineInFile(N, Nm, Dc);
          If L >= 0 Then
          Begin
            K := OpenDoc(N, False);
            If K >= 0 Then
            Begin
              GotoLineCol(K, L + 1, IndentOf(GetLine(K, L)) + 1);
              StatusMsg := Wh + Nm + ' : ' + NameOf(N) + ', ligne ' + IStr(L + 1);
              Redraw;
            End;
            Exit;
          End;
        End;
        FindNext(SR);
      End;
    End;
  End;
  StatusMsg := Nm + Acc(' : ni proc^edure ni d^eclaration (fichier, fichiers ouverts, sources du r^epertoire).');
  RedrawStatus;
End;

{ Outils, Mots reserves en MAJUSCULES : la casse ne compte pas en Jovial ;
  les mots reserves et les fonctions predefinies ecrits en minuscules
  (ou avec une majuscule initiale) passent en majuscules, hors chaines,
  commentaires et directives ; une seule action pour Annuler ; rend le
  nombre de mots changes }
Function KwUpper(W : LongInt) : LongInt;
Var K, J, I, N, St, St2 : LongInt; S, T, Wd, U : String; Ok : Boolean;
Begin
  KwUpper := 0;
  If (W < 0) Or Not CanEdit(W) Then Exit;
  UndoBegin(W, False);
  N := 0;
  St := ST_NORMAL;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    St2 := LexLine(S, St, True);
    T := S;
    J := 1;
    While J <= Length(T) Do
    Begin
      If IsLetter(T[J]) And ((Col[J] = C_KW) Or (Col[J] = C_TYPE)) And ((J = 1) Or Not JovIdCh(T[J - 1])) Then
      Begin
        I := J;
        While (I <= Length(T)) And JovIdCh(T[I]) Do Inc(I);
        Wd := Copy(T, J, I - J);
        U := UpStr(Wd);
        Ok := (U <> Wd) And ((LowStr(Wd) = Wd) Or (Copy(Wd, 2, 255) = LowStr(Copy(Wd, 2, 255))));
        If Ok Then
        Begin
          For I := 1 To Length(U) Do T[J + I - 1] := U[I];
          Inc(N);
        End;
        J := J + Length(Wd);
      End
      Else Inc(J);
    End;
    If T <> S Then SetLine(W, K, T);
    St := St2;
  End;
  KwUpper := N;
End;

{ Recherche, Procedures du fichier (Ctrl+L) : le programme, le COMPOOL
  et les procedures du document actif (PROGRAM, PROC, DEF PROC, REF PROC,
  PROCEDURE, FUNCTION) avec leur genre et leur ligne ; Aller (ou double
  clic) y place le curseur }
Procedure ProcsDlg;
Var Cl, K, St, W, Dp : LongInt; S, T, Nm, A, Kd : String;
Begin
  W := SrcWin;
  If (W < 0) Or (Wins[W].Caption <> '') Then
  Begin
    StatusMsg := Acc('Aucun source Jovial actif.');
    RedrawStatus;
    Exit;
  End;
  CloseDlg;
  DlgMode := DM_PROCS;
  DlgWin := W;
  DlgFr := OpenBox('JVLIST', Acc('Proc^edures de ') + WinTitle(W), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  St := ST_NORMAL;
  Dp := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    T := CodeOfSt(S, St);
    St := LexLine(S, St, False);
    Nm := UnitHead(T, Kd);
    If Nm = '' Then Continue;
    A := '  (' + Kd + ')';
    ListAdd(Copy(IStr(K + 1) + '      ', 1, 6) + Copy(Spaces(MinI(IndentOf(S), 12)) + Nm + A, 1, 50));
    DlgItems[DlgNItems - 1] := IStr(K + 1);
    If K < Wins[W].CY Then Dp := DlgNItems - 1;
  End;
  If DlgNItems = 0 Then
  Begin
    CloseDlg;
    StatusMsg := Acc('Aucune proc^edure (PROC, DEF PROC...) ni programme dans ce fichier.');
    RedrawStatus;
    Exit;
  End;
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Aller'));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, Dp, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

{ ==================================================================== }
{ Fichiers et projets : commandes                                       }
{ ==================================================================== }

{ enregistrer W ; sans nom (ou aide) : Enregistrer sous (rend Faux, la
  commande en attente reprend apres) }
Function SaveDoc(W : LongInt) : Boolean;
Var D : String;
Begin
  SaveDoc := False;
  If (W < 0) Or Not Wins[W].Used Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If (Wins[W].FileName = '') Or (Wins[W].Caption <> '') Then
  Begin
    Activate(W);
    If DirWritable(DlgDir) Then D := DlgDir Else D := WorkDir;
    If Wins[W].Caption <> '' Then D := D + 'TEXTE.TXT'
    Else D := D + UnitFileName(W);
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

{ Fichier, Encodage (comme C++ Developer, demande 381) : l'encodage de
  l'enregistrement de W (le texte ne change pas ; le fichier est marque modifie) }
Procedure SetEnc(W, E : LongInt);
Begin
  If (W < 0) Or Not Wins[W].Used Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If Wins[W].ReadOnly Then
  Begin
    StatusMsg := Acc('Fen^xtre en lecture seule : encodage inchang^e.');
    RedrawStatus;
    Exit;
  End;
  If Wins[W].Enc = E Then Exit;
  Wins[W].Enc := E;
  Wins[W].Modified := True;
  Inc(EditSeq);
  StatusMsg := Acc('Encodage ^a l''enregistrement : ') + EncName(E) + ' (F2 : enregistrer)';
  Redraw;
End;

{ Fichier, Encodage, Rouvrir en UTF-8 / en page 850 : relire le fichier
  de W en forcant l'encodage F (EN_UTF8 ou EN_850) }
Procedure ReloadDoc(W, F : LongInt);
Var N : String; C, X, Y, T : LongInt;
Begin
  If (W < 0) Or Not Wins[W].Used Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  N := Wins[W].FileName;
  If (N = '') Or (Wins[W].Caption <> '') Or Not FileExists(N) Then
  Begin
    ShowMsg(Acc('Ce document n''a pas de fichier ^a relire.'), 'Encodage', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Wins[W].Modified Then
    If AskYesNo(DocTitle(W) + Acc(' a ^et^e modifi^e : les modifications seront perdues. Rouvrir quand m^xme ?'),
                'Encodage', MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  X := Wins[W].CX; Y := Wins[W].CY; T := Wins[W].TopL;
  DocFree(W);
  C := MaxI(512, FileSizeOf(N) Div 20 + 256);
  ForceEnc := F;
  If Not DocInit(W, C) Then
  Begin
    ForceEnc := -1;
    ShowMsg(Acc('M^emoire insuffisante.'), PRODUCT, MB_OK Or MB_ERROR);
    CloseWinNow(W);
    Exit;
  End;
  If Not LoadFile(W, N) Then
  Begin
    UndoOff := True;
    If Wins[W].NLines = 0 Then If DocIns(W, 0, '') Then ;
    UndoOff := False;
    ShowMsg(Acc('Lecture impossible : ') + N, PRODUCT, MB_OK Or MB_ERROR);
  End;
  ForceEnc := -1;
  Wins[W].CX := X; Wins[W].CY := Y; Wins[W].TopL := MinI(T, MaxI(0, Wins[W].NLines - 1));
  ClampCursor(W);
  Wins[W].SelOn := False;
  Wins[W].StValid := 0;
  Wins[W].Modified := False;
  If MatchW = W Then MatchW := -1;
  Inc(EditSeq);
  StatusMsg := NameOf(N) + Acc(' relu en ') + EncName(Wins[W].Enc);
  Redraw;
End;

{ ouvrir un source ou un projet (.JVP) ; un document vide sans nom et non
  modifie laisse sa place }
Procedure OpenAny(N : String);
Var W, K : LongInt;
Begin
  N := Trim(N);
  If N = '' Then Exit;
  If ExtOf(N) = '.JVP' Then
  Begin
    If Not ProjLoad(N) Then Exit;
    AddRecent(ProjName);
    For K := 1 To ProjN Do
      If K <= 8 Then If OpenDoc(ProjF[K], True) >= 0 Then ;
    If ProjN > 0 Then
    Begin
      W := FindDoc(ProjF[1]);
      If W >= 0 Then Activate(W);
    End;
    MenuStates;
    StatusMsg := 'Projet ' + NameOf(ProjName) + ' : ' + IStr(ProjN) + ' fichier(s), cible ' + TargetName(Target);
    Redraw;
    Exit;
  End;
  W := TopWin;
  If (NZ = 1) And (W >= 0) And (Wins[W].Kind = WK_EDIT) And (Wins[W].FileName = '') And (Wins[W].Caption = '') And
     Not Wins[W].Modified And (Wins[W].NLines <= 1) And (LineLen(W, 0) = 0) Then
  Begin
    If OpenDoc(N, False) >= 0 Then CloseWinNow(W);
  End
  Else If OpenDoc(N, False) >= 0 Then ;
End;

Procedure ProjNewNamed(N : String);
Var W : LongInt; D : String;
Begin
  If Not HasExt(N) Then N := N + '.JVP';
  W := SrcWin;
  If (W >= 0) And (Wins[W].FileName <> '') Then D := DirOf(Wins[W].FileName) Else D := DlgDir;
  If (Length(N) < 2) Or ((N[2] <> ':') And (N[1] <> '\')) Then N := D + N;
  N := FullPath(N);
  ProjName := N; ProjN := 0; ProjOut := ''; ProjMain := '';
  If (W >= 0) And (Wins[W].FileName <> '') And IsJovFile(Wins[W].FileName) Then
  Begin
    ProjN := 1;
    ProjF[1] := Wins[W].FileName;
    If IsJovSrc(ProjF[1]) Then ProjMain := ProjF[1];
  End;
  If ProjSave Then
  Begin
    AddRecent(ProjName);
    StatusMsg := Acc('Projet cr^e^e : ') + ProjName;
  End;
  MenuStates;
  Redraw;
End;

Procedure ProjAddFile(N : String);
Begin
  If ProjName = '' Then
  Begin
    ShowMsg(Acc('Aucun projet ouvert : Projet, Nouveau projet d''abord.'), 'Projet', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If N = '' Then Exit;
  If ProjHas(N) Then
  Begin
    StatusMsg := NameOf(N) + Acc(' est d^ej^a dans le projet');
    RedrawStatus;
    Exit;
  End;
  If ProjN >= MAXPF Then
  Begin
    ShowMsg(Acc('Le projet a d^ej^a ') + IStr(MAXPF) + ' fichiers.', 'Projet', MB_OK Or MB_WARNING);
    Exit;
  End;
  Inc(ProjN);
  ProjF[ProjN] := N;
  If ProjSave Then ;
  LastSig := '';
  StatusMsg := NameOf(N) + Acc(' ajout^e au projet ') + NameOf(ProjName) + ' (' + IStr(ProjN) + ' fichier(s))';
  RedrawStatus;
End;

Procedure ProjRemoveAt(I : LongInt);
Var K : LongInt;
Begin
  If (I < 1) Or (I > ProjN) Then Exit;
  StatusMsg := NameOf(ProjF[I]) + Acc(' retir^e du projet');
  If ProjF[I] = ProjMain Then ProjMain := '';
  For K := I To ProjN - 1 Do ProjF[K] := ProjF[K + 1];
  Dec(ProjN);
  If ProjSave Then ;
  LastSig := '';
  RedrawStatus;
End;

Procedure Quit;
Begin
  If CompBusy Then
  Begin
    If AskYesNo(Acc('JOVIALC compile encore. L''arr^xter et quitter ?'), PRODUCT, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
    CompileAbort;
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

Procedure Command(Id : LongInt);
Var W, K : LongInt;
Begin
  W := ActEdit;
  Case Id Of
    CM_NEW : If NewDoc >= 0 Then ;
    CM_OPEN : OpenFileDlg(DM_OPEN);
    CM_SAVE : If SrcWin >= 0 Then If SaveDoc(SrcWin) Then ;
    CM_ENCUTF8 : SetEnc(SrcWin, EN_UTF8);
    CM_ENCBOM : SetEnc(SrcWin, EN_BOM);
    CM_ENC850 : SetEnc(SrcWin, EN_850);
    CM_REOPENU8 : ReloadDoc(SrcWin, EN_UTF8);
    CM_REOPEN850 : ReloadDoc(SrcWin, EN_850);
    CM_SAVEAS :
      If SrcWin >= 0 Then
      Begin
        K := SrcWin;
        If (Wins[K].FileName <> '') And (Wins[K].Caption = '') Then
          OpenInput(DM_SAVEAS, 'Enregistrer sous', 'Nom du fichier :', Wins[K].FileName)
        Else
        Begin
          Wins[K].FileName := '';
          If SaveDoc(K) Then ;
        End;
      End;
    CM_SAVEALL :
      For K := 0 To MAXWIN - 1 Do
        If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And Wins[K].Modified And (Wins[K].Caption = '') Then
          If Wins[K].FileName <> '' Then
          Begin
            If SaveFile(K, Wins[K].FileName) Then Redraw;
          End;
    CM_CLOSE : If TopWin >= 0 Then If CloseWin(TopWin) Then ;
    CM_EXIT : Quit;
    CM_UNDO, CM_REDO, CM_CUT, CM_COPY, CM_PASTE, CM_CLEAR, CM_SELALL, CM_COMMENT, CM_UNCOMMENT,
    CM_INDENT, CM_UNINDENT, CM_MATCH : EditCmd(Id);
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
      If SrcWin >= 0 Then
        OpenInput(DM_GOTO, Acc('Aller ^a la ligne'), Acc('Ligne (1 ^a ') + IStr(Wins[SrcWin].NLines) +
                  Acc(') ou ligne,colonne :'), IStr(Wins[SrcWin].CY + 1));
    CM_VMSG : ShowMessages;
    CM_VTOOL, CM_VSTATUS, CM_VLINES :
      Begin
        If Id = CM_VTOOL Then ShowTool := Not ShowTool
        Else If Id = CM_VSTATUS Then ShowStatus := Not ShowStatus
        Else ShowLines := Not ShowLines;
        For K := 0 To MAXWIN - 1 Do
          If Wins[K].Used Then
          Begin
            If Wins[K].Y + Wins[K].H > AreaH Then Wins[K].H := MaxI(80, AreaH - Wins[K].Y);
            If Wins[K].Kind = WK_EDIT Then ShowCursor(K);
          End;
        IniSave;
        Redraw;
      End;
    CM_TOS2 : Begin SetTarget(TG_OS2); IniSave; End;
    CM_TWIN : Begin SetTarget(TG_WIN); IniSave; End;
    CM_TDOS : Begin SetTarget(TG_DOS); IniSave; End;
    CM_OPTIONS : ShowOptions;
    CM_PARAMS : OpenInput(DM_PARAMS, Acc('Param^gtres d''ex^ecution'), Acc('Param^gtres du programme :'), RunParams);
    CM_PNEW : OpenInput(DM_PNEW, 'Nouveau projet', Acc('Nom du projet (.JVP) :'), 'PROJET.JVP');
    CM_POPEN : OpenFileDlg(DM_POPEN);
    CM_PADD :
      If (SrcWin >= 0) And (Wins[SrcWin].FileName <> '') And (Wins[SrcWin].Caption = '') Then
        ProjAddFile(Wins[SrcWin].FileName)
      Else ShowMsg(Acc('Enregistrez d''abord le source actif.'), 'Projet', MB_OK Or MB_INFORMATION);
    CM_PADDF : OpenFileDlg(DM_PADD);
    CM_PREMOVE :
      If SrcWin >= 0 Then
        For K := 1 To ProjN Do
          If ProjF[K] = Wins[SrcWin].FileName Then
          Begin
            ProjRemoveAt(K);
            Break;
          End;
    CM_PFILES : ProjFilesDlg;
    CM_PMAIN :
      If (SrcWin >= 0) And (Wins[SrcWin].FileName <> '') And ProjHas(Wins[SrcWin].FileName) Then
      Begin
        ProjMain := Wins[SrcWin].FileName;
        If ProjSave Then ;
        LastSig := '';
        StatusMsg := Acc('Programme principal du projet : ') + NameOf(ProjMain);
        RedrawStatus;
      End
      Else ShowMsg(Acc('Le fichier actif n''est pas dans le projet (Projet, Ajouter le fichier actif).'), 'Projet',
                   MB_OK Or MB_INFORMATION);
    CM_PCLOSE :
      Begin
        ProjName := ''; ProjN := 0; ProjOut := ''; ProjMain := '';
        LastSig := '';
        StatusMsg := Acc('Projet ferm^e : F9 compile le source actif');
        Redraw;
      End;
    CM_COMPILE :
      Begin
        PendRun := False;
        If CompileStart(RK_COMPILE, 0) Then ;
      End;
    CM_COMPALL :
      Begin
        PendRun := False;
        If CompileStart(RK_COMPILE, 1) Then ;
      End;
    CM_SYNTAX :
      Begin
        PendRun := False;
        If CompileStart(RK_SYNTAX, 0) Then ;
      End;
    CM_RUN : RunProgram;
    CM_STOP : CompileAbort;
    CM_NEXTERR : NextDiag(1);
    CM_PREVERR : NextDiag(-1);
    CM_INFO : ShowInfo;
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
    CM_HELP : ShowTextWin('Aide de Jovial Developer', 'AIDE');
    CM_KEYS : ShowKeys;
    CM_HELPOPT : ShowTextWin('Le compilateur JOVIALC', 'OPT');
    CM_LIBS : ShowTextWin(Acc('Fonctions pr^ed^efinies'), 'LIB');
    CM_LANG : ShowTextWin('Le langage Jovial 73', 'LANG');
    CM_ATTRS : ShowTextWin(Acc('Entr^ees-sorties (OUTPUT, INPUT)'), 'STD');
    CM_GODEF : GoDefinition;
    CM_PROCS : ProcsDlg;
    CM_EXAMPLES : ExamplesDlg;
    CM_INCOPEN :
      If Not OpenIncludeAt(SrcWin) Then
      Begin
        StatusMsg := Acc('Placez le curseur sur une ligne !COMPOOL ''NOM''.');
        RedrawStatus;
      End;
    CM_KWCASE :
      If (W >= 0) And CanEdit(W) Then
      Begin
        K := KwUpper(W);
        StatusMsg := IStr(K) + Acc(' mot(s) r^eserv^e(s) ou fonction(s) mis en MAJUSCULES');
        ClampCursor(W);
        Redraw;
      End;
    CM_PAUSE :
      Begin
        OptPause := Not OptPause;
        IniSave;
        If OptPause Then StatusMsg := Acc('Pause apr^gs l''ex^ecution : oui')
        Else StatusMsg := Acc('Pause apr^gs l''ex^ecution : non');
        RedrawStatus;
      End;
    CM_ABOUT : ShowAbout;
    CM_MSGGO : MsgGo(MsgSel);
    CM_MSGCLR :
      Begin
        MsgClear;
        Redraw;
      End;
    CM_MSGCOPY :
      If (MsgSel >= 0) And (MsgSel < MsgCount) Then
      Begin
        ClipN := 0;
        For K := 1 To Length(MsgText[MsgSel]) Do ClipPut(Ord(MsgText[MsgSel][K]));
        ClipBuf[ClipN] := 0;
        If WinOpenClipbrd(Hab) <> 0 Then
        Begin
          Dummy := WinEmptyClipbrd(Hab);
          Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
          Dummy := WinCloseClipbrd(Hab);
        End;
      End;
  Else
    If (Id >= CM_TPL0) And (Id < CM_TPL0 + 9) Then NewFromTpl(Id - CM_TPL0 + 1)
    Else If (Id >= CM_REC0) And (Id < CM_REC0 + MAXREC) Then
    Begin
      K := Id - CM_REC0 + 1;
      If (Recent[K] <> '') And FileExists(Recent[K]) Then OpenAny(Recent[K])
      Else If Recent[K] <> '' Then
      Begin
        ShowMsg(Acc('Fichier introuvable : ') + Recent[K], PRODUCT, MB_OK Or MB_WARNING);
        For W := K To MAXREC - 1 Do Recent[W] := Recent[W + 1];
        Recent[MAXREC] := '';
        BuildRecentMenu;
      End;
    End
    Else If (Id >= CM_WIN0) And (Id < CM_WIN0 + MAXWIN) Then
    Begin
      If Wins[Id - CM_WIN0].Used Then Activate(Id - CM_WIN0);
    End;
  End;
  MenuStates;
  UpdateWinMenu;
  { apres un menu, le clavier revient a l'editeur (sauf boite ouverte) }
  If (DlgFr = 0) And (InfoFr = 0) And (AboutFr = 0) And (OptFr = 0) And (FindFr = 0) And (CompFr = 0) And
     (WinQueryActiveWindow(HWND_DESKTOP) = Frame) Then
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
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
    L := X2 - X1 - 2 * SBW; Total := MAXLEN + 1; Vis := Cols(W);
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

Procedure ButtonDown(X, Y, Kc : LongInt; Dbl : Boolean);
Var W, Wx, Wy, Wd, Ht, B, X1, Y1, X2, Y2, L, TP, TS, C, Ln0 : LongInt;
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
  { coin bas droit ou bords : taille }
  If Not Wins[W].Max And (((X >= X2) And (Y >= Y2)) Or
     (((X >= Wx + Wd - BRD) Or (X >= X2)) And ((Y >= Wy + Ht - BRD) Or (Y >= Y2)))) Then
  Begin
    Drag := DG_SIZE; DragWin := W; DragDX := Wx + Wd - X; DragDY := Wy + Ht - Y;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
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
      ThumbOf(L, MAXLEN + 1, Cols(W), Wins[W].LeftC, TP, TS);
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
    If Wins[W].Kind = WK_MSG Then
    Begin
      If (Y - Y1) Div CHH + Wins[W].TopL < MsgCount Then MsgSel := Ln0;
      If Dbl Then MsgGo(MsgSel) Else Redraw;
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
Var W, NX, NY, C, L, X1, Y1, X2, Y2, P, K : LongInt;
Begin
  W := DragWin;
  If (Drag = DG_NONE) Or (W < 0) Or Not Wins[W].Used Then
  Begin
    { aide des boutons de la barre d'outils dans la barre d'etat }
    If ShowTool And (Y < WorkTop) Then K := TbHit(X, Y) Else K := -1;
    If K <> TbHot Then
    Begin
      { le message en place (bilan de compilation...) revient quand le
        pointeur quitte la barre d'outils }
      If TbHot < 0 Then TbSaved := StatusMsg
      Else If StatusMsg <> TbHint(TbHot) Then TbSaved := StatusMsg;
      TbHot := K;
      If K >= 0 Then StatusMsg := TbHint(K) Else StatusMsg := TbSaved;
      RedrawStatus;
    End;
    { forme du pointeur ; pendant la compilation : sablier sur l'EDI seulement }
    W := HitWin(X, Y);
    P := SPTR_ARROW;
    If (W >= 0) And (Y >= WorkTop) And (Y < WorkH) Then
    Begin
      TextArea(W, X1, Y1, X2, Y2);
      If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) And (Wins[W].Kind = WK_EDIT) Then P := SPTR_TEXT
      Else If (X >= X2) And (Y >= Y2) And Not Wins[W].Max Then P := SPTR_SIZENWSE;
    End;
    If CompBusy And (P = SPTR_ARROW) Then P := SPTR_WAIT;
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
        NY := MaxI(TTLH + 2 * BRD + 3 * SBW + CHH, Y + DragDY - Wins[W].Y - WorkTop);
        If (NX <> Wins[W].W) Or (NY <> Wins[W].H) Then
        Begin
          Wins[W].W := NX; Wins[W].H := NY;
          Redraw;
        End;
      End;
    DG_VTHUMB : ThumbDrag(W, Y, True);
    DG_HTHUMB : ThumbDrag(W, X, False);
    DG_SEL :
      Begin
        TextArea(W, X1, Y1, X2, Y2);
        If Y >= Y2 Then ScrollBy(W, 1, 0);
        If (Y < Y1) And (Wins[W].TopL > 0) Then ScrollBy(W, -1, 0);
        TextPos(W, X, MinI(Y, Y2 - 1), C, L);
        If (C <> Wins[W].CX) Or (L <> Wins[W].CY) Then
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
  If (Drag = DG_SEL) And (DragWin >= 0) Then
    If Not HasSel(DragWin) Then Wins[DragWin].SelOn := False;
  Drag := DG_NONE;
  DragWin := -1;
End;

{ bouton 2 : menu contextuel (le curseur va au point s'il est hors de la
  selection) }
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
    If Wins[W].Kind = WK_MSG Then
    Begin
      If L < MsgCount Then MsgSel := L;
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

Function KeyMsgWin(Fl, Vk : LongInt) : Boolean;
Begin
  KeyMsgWin := True;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_UP : If MsgSel > 0 Then Dec(MsgSel);
      VK_DOWN : If MsgSel < MsgCount - 1 Then Inc(MsgSel);
      VK_HOME : If MsgCount > 0 Then MsgSel := 0;
      VK_END : MsgSel := MsgCount - 1;
      VK_PAGEUP : If MsgCount > 0 Then MsgSel := MaxI(0, MsgSel - Rows(MsgWin) + 1);
      VK_PAGEDOWN : MsgSel := MinI(MsgCount - 1, MsgSel + Rows(MsgWin) - 1);
      VK_ENTER, VK_NEWLINE :
        Begin
          MsgGo(MsgSel);
          Exit;
        End;
    Else
      Begin
        KeyMsgWin := False;
        Exit;
      End;
    End
  Else
  Begin
    KeyMsgWin := False;
    Exit;
  End;
  MsgScroll;
  Redraw;
End;

{ touches de l'EDI ; Faux : a traiter par l'editeur ou par PM }
Function KeyGlobal(Fl, Vk, KCh : LongInt) : Boolean;
Var C, W : LongInt; Ct, Al, Sh : Boolean;
Begin
  KeyGlobal := True;
  Ct := (Fl And KC_CTRL) <> 0;
  Al := (Fl And KC_ALT) <> 0;
  Sh := (Fl And KC_SHIFT) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_HELP); Exit; End;
    If (Vk = VK_F1 + 1) And Not Al Then Begin Command(CM_SAVE); Exit; End;
    If (Vk = VK_F1 + 2) And Al Then Begin Command(CM_CLOSE); Exit; End;
    If Vk = VK_F1 + 2 Then Begin Command(CM_FINDNEXT); Exit; End;
    If Vk = VK_F1 + 5 Then Begin Command(CM_NEXT); Exit; End;
    If (Vk = VK_F1 + 7) And Sh Then Begin Command(CM_PREVERR); Exit; End;
    If Vk = VK_F1 + 7 Then Begin Command(CM_NEXTERR); Exit; End;
    If (Vk = VK_F1 + 8) And Ct Then Begin Command(CM_RUN); Exit; End;
    If (Vk = VK_F1 + 8) And Sh Then Begin Command(CM_SYNTAX); Exit; End;
    If Vk = VK_F1 + 8 Then Begin Command(CM_COMPILE); Exit; End;
    If (Vk = VK_F1 + 9) And Sh Then Begin ContextAtCursor; Exit; End;
    If Vk = VK_F1 + 11 Then Begin Command(CM_GODEF); Exit; End;
    If Vk = VK_ESC Then
    Begin
      If CompBusy Then CompileAbort
      Else
      Begin
        W := ActEdit;
        If (W >= 0) And Wins[W].SelOn Then
        Begin
          Wins[W].SelOn := False;
          Redraw;
        End;
      End;
      Exit;
    End;
  End;
  If ((Fl And KC_CHAR) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
  Begin
    C := KCh;
    If (C >= 1) And (C <= 26) Then C := C + 64;
    C := C And $DF;
    If Al And Not Ct Then
    Begin
      If C = Ord('X') Then Begin Command(CM_EXIT); Exit; End;
      If KCh = Ord('0') Then Begin Command(CM_WINLIST); Exit; End;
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
        'B' : Begin Command(CM_MATCH); Exit; End;
        'L' : Begin Command(CM_PROCS); Exit; End;
      End;
    End;
  End;
  KeyGlobal := False;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, Vk, KCh, W : LongInt; Busy : Boolean;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_INITMENU :
      Begin
        { coches a jour avant d'ouvrir un menu (Encodage : le source actif) }
        MenuStates;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_TIMER :
      If (Mp1 And $FFFF) = 7 Then
      Begin
        Busy := CompBusy;
        CompilePoll;
        If Busy And Not CompBusy Then MenuStates;
      End
      Else If (Mp1 And $FFFF) = 8 Then RunPoll
      Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_BUTTON1DOWN :
      Begin
        { un clic dans la zone client rend aussi la fenetre principale active
          (titre bleu, clavier) : apres STARTUP.CMD ou un menu ferme par Echap }
        If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        ButtonDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), Hi16(Mp2), False);
        MainProc := 1;
      End;
    WM_REACTIVATE :
      Begin
        { aucune boite de JOVDEV ouverte : la fenetre principale est active
          et son titre est redessine ; pas pendant l'execution d'un
          programme (Ctrl+F9 apres une compilation : la boite de progression
          fermee posterait ce message apres l'ouverture de la fenetre du
          programme, qui passerait derriere l'EDI) }
        If (DlgFr = 0) And (OptFr = 0) And (FindFr = 0) And (InfoFr = 0) And (AboutFr = 0) And
           (CompFr = 0) And (InModal = 0) And (RunSes < 0) Then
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
        If KeyGlobal(Fl, Vk, KCh) Then
        Begin
          MainProc := 1;
          Exit;
        End;
        W := TopWin;
        If (W >= 0) And (Wins[W].Kind = WK_MSG) Then
        Begin
          If KeyMsgWin(Fl, Vk) Then
          Begin
            MainProc := 1;
            Exit;
          End;
        End
        Else If W >= 0 Then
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
  t identificateur standard ou de la bibliotheque, s chaine, n nombre,
  c commentaire, a pragma <* *> ; St : profondeur des commentaires au
  debut de la ligne }
Function ColClassSt(S : String; St : LongInt) : String;
Var K : LongInt; R : String;
Begin
  Dummy := LexLine(S, St, True);
  R := '';
  For K := 1 To Length(S) Do
    If Col[K] = C_KW Then R := R + 'k'
    Else If Col[K] = C_TYPE Then R := R + 't'
    Else If Col[K] = C_STR Then R := R + 's'
    Else If Col[K] = C_NUM Then R := R + 'n'
    Else If Col[K] = C_CMT Then R := R + 'c'
    Else If Col[K] = C_PRAG Then R := R + 'a'
    Else R := R + '.';
  ColClassSt := R;
End;

Procedure TColSt(S : String; St : LongInt; Exp : String);
Var R : String;
Begin
  R := ColClassSt(S, St);
  TCheck('couleur [' + S + ']', R = Exp, 'obtenu ' + R + ', attendu ' + Exp);
End;

Procedure TCol(S : String; Exp : String);
Begin
  TColSt(S, ST_NORMAL, Exp);
End;

Procedure TDiag(S : String; EKind : LongInt; EFile : String; ELn, ECl : LongInt; ECode : String);
Var Fi, Cd, Tx : String; Ln, Cl, K : LongInt;
Begin
  K := ParseDiag(S, Fi, Ln, Cl, Cd, Tx);
  TCheck('diagnostic [' + Copy(S, 1, 50) + ']', (K = EKind) And (Fi = EFile) And (Ln = ELn) And (Cl = ECl) And (Cd = ECode),
         'genre ' + IStr(K) + ' fichier ' + Fi + ' (' + IStr(Ln) + ',' + IStr(Cl) + ') code ' + Cd);
End;

Function DocText(W : LongInt) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    If K > 0 Then S := S + '|';
    S := S + GetLine(W, K);
  End;
  DocText := S;
End;

{ ajouter des lignes (separees par "|") a la fin du document W }
Procedure TAppend(W : LongInt; S : String);
Var P : LongInt; Line : String; Done : Boolean;
Begin
  UndoOff := True;
  Done := False;
  Repeat
    P := Pos('|', S);
    If P = 0 Then
    Begin
      Line := S; S := ''; Done := True;
    End
    Else
    Begin
      Line := Copy(S, 1, P - 1);
      S := Copy(S, P + 1, 255);
    End;
    If DocIns(W, Wins[W].NLines, Line) Then ;
  Until Done;
  UndoOff := False;
  Wins[W].Modified := False;
  UndoMarkSaved(W);
End;

{ document de test : lignes separees par "|" }
Function TDoc(S : String) : LongInt;
Var W : LongInt;
Begin
  W := NewFilledDoc(64);
  TDoc := W;
  If W >= 0 Then TAppend(W, S);
End;

{ taper un texte au curseur (une action par caractere, comme au clavier) }
Procedure TType(W : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    UndoBegin(W, True);
    TypeChar(W, S[K]);
    Wins[W].UTypeLine := Wins[W].CY;
  End;
End;

Procedure TEnter(W : LongInt);
Begin
  UndoBegin(W, False);
  NewLine(W);
End;

{ --- essais des sources UTF-8 (methode de C++ Developer, demande 381) --- }
Procedure TErase(N : String);
Var F : File;
Begin
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  If IOResult <> 0 Then ;
End;

{ ecrire le fichier N, octets tels quels }
Procedure TWriteRaw(N, S : String);
Var F : File; Put : LongInt;
Begin
  Assign(F, N);
  {$I-} Rewrite(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Put := 0;
  If Length(S) > 0 Then BlockWrite(F, S[1], Length(S), Put);
  Close(F);
  If IOResult <> 0 Then ;
End;

{ contenu d'un petit fichier (255 octets au plus ; '?NUL?' : illisible) }
Function TReadRaw(N : String) : String;
Var F : File; S : String; Got : LongInt;
Begin
  TReadRaw := '?NUL?';
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  S := '';
  Got := 0;
  If FileSize(F) <= 255 Then
  Begin
    BlockRead(F, S[1], FileSize(F), Got);
    S[0] := Chr(Got);
    TReadRaw := S;
  End;
  Close(F);
  If IOResult <> 0 Then ;
End;

{ les fichiers A et B sont-ils identiques, octet par octet ? }
Function TSameFile(A, B : String) : Boolean;
Var FA, FB : File; BA, BB : Array[0..4095] Of Byte; GA, GB, K : LongInt; Ok : Boolean;
Begin
  TSameFile := False;
  If (FileSizeOf(A) < 0) Or (FileSizeOf(A) <> FileSizeOf(B)) Then Exit;
  Assign(FA, A); Assign(FB, B);
  {$I-} Reset(FA, 1); {$I+}
  If IOResult <> 0 Then Exit;
  {$I-} Reset(FB, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    Close(FA);
    Exit;
  End;
  Ok := True;
  Repeat
    GA := 0; GB := 0;
    BlockRead(FA, BA, SizeOf(BA), GA);
    BlockRead(FB, BB, SizeOf(BB), GB);
    If GA <> GB Then Ok := False
    Else
      For K := 0 To GA - 1 Do
        If BA[K] <> BB[K] Then Ok := False;
  Until Not Ok Or (GA <= 0);
  Close(FA); Close(FB);
  If IOResult <> 0 Then ;
  TSameFile := Ok;
End;

{ ouvrir N dans un document (sans fichiers recents ni fenetre active) }
Function TLoad(N : String) : LongInt;
Var W : LongInt;
Begin
  W := NewFilledDoc(512);
  TLoad := W;
  If W < 0 Then Exit;
  If Not LoadFile(W, N) Then
  Begin
    CloseWinNow(W);
    TLoad := -1;
    Exit;
  End;
  Wins[W].FileName := N;
End;


{ essais des sources UTF-8 dans l'editeur (repris de C++ Developer,
  demande 381) }
Function TSp(N : LongInt) : String;
Var S : String;
Begin
  S := '';
  While Length(S) < N Do S := S + ' ';
  TSp := S;
End;

Procedure RunU8Tests;
Var W, K, Ok : LongInt; S, T, D : String; Fd : Boolean; F : File;
Begin
  S := 'd'#$C3#$A9'p';
  TCheck('UTF-8 : detection', U8Valid(LongInt(@S[1]), Length(S), Fd) And Fd, '');
  S := 'd'#130'p'#138;
  TCheck('UTF-8 : page 850 refusee', Not U8Valid(LongInt(@S[1]), Length(S), Fd), '');
  S := 'int x;';
  TCheck('UTF-8 : ASCII seul (pas de suite)', U8Valid(LongInt(@S[1]), Length(S), Fd) And Not Fd, '');
  S := #$C0#$80'.'#$ED#$A0#$80'.'#$F4#$90#$80#$80;
  TCheck('UTF-8 : forme trop longue, substitut, au-dela de 10FFFFh',
         (U8Seq(LongInt(@S[1]), 2, K) = 0) And (U8Seq(LongInt(@S[4]), 3, K) = 0) And
         (U8Seq(LongInt(@S[8]), 4, K) = 0) And (U8Seq(LongInt(@S[1]) + 2, 1, K) = 0), '');
  Ok := 0;
  For K := 128 To 255 Do
    If Utf8To850(Cp850ToU8(Chr(K))) <> Chr(K) Then Inc(Ok);
  TCheck('page 850 -> UTF-8 -> page 850 (128 caracteres)', Ok = 0, IStr(Ok));
  S := '// '#$E2#$95#$94#$E2#$95#$90#$E2#$95#$97' 5 '#$E2#$82#$AC' '#$E2#$86#$92#9'x';
  K := RawUnits(LongInt(@S[1]), Length(S), True, T, Ok);
  TCheck('UTF-8 -> page 850 : cadre, euro, fleche, tabulation', (T = '// '#201#205#187' 5 E ?' + TSp(TABSZ - 12 Mod TABSZ) + 'x') And (Ok = 2) And
         (K = 14), T + ' ' + IStr(Ok) + ' ' + IStr(K));
  D := WorkDir + 'U8TEST.JOV';
  S := '// d'#$C3#$A9'pendance '#$C3#$A8' '#$C3#$A0' '#$C3#$A7' '#$C3#$B4#10 +
       '// '#$E2#$95#$94#$E2#$95#$90#$E2#$95#$97' cadre'#10 +
       'int prix = 5; // 5 '#$E2#$82#$AC' '#$E2#$86#$92' total'#10 +
       #9'int x;  '#10 + '}'#10;
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('ouverture : UTF-8 detecte', (Wins[W].Enc = EN_UTF8) And (Wins[W].NLines = 5) And (Wins[W].LosTot = 2) And
           (Wins[W].Eol = OE_LF) And Not Wins[W].NoFinalEol, EncName(Wins[W].Enc) + ' ' + IStr(Wins[W].NLines));
    TCheck('ouverture : accents en page 850', GetLine(W, 0) = '// d'#130'pendance '#138' '#133' '#135' '#147, GetLine(W, 0));
    TCheck('ouverture : cadre et caracteres hors 850', (GetLine(W, 1) = '// '#201#205#187' cadre') And
           (GetLine(W, 2) = 'int prix = 5; // 5 E ? total') And (GetLine(W, 3) = TSp(TABSZ) + 'int x;  '), GetLine(W, 2));
    T := WorkDir + 'U8TEST2.JOV';
    TCheck('enregistrer sans modification : fichier identique', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), IStr(SaveLost));
    { une autre ligne modifiee : euro et fleche survivent }
    SetLine(W, 4, '} // fin');
    S := Copy(S, 1, Length(S) - 2) + '} // fin'#10;
    TCheck('autre ligne modifiee : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And (SaveLost = 0), '');
    { la ligne de l'euro modifiee ailleurs (debut) : gardes aussi }
    SetLine(W, 2, 'long prix = 5; // 5 E ? total');
    K := Pos('int prix', S);
    S := Copy(S, 1, K - 1) + 'long' + Copy(S, K + 3, 255);
    TCheck('meme ligne modifiee ailleurs : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), TReadRaw(T));
    { ligne a tabulation modifiee : la tabulation et les espaces de fin restent }
    SetLine(W, 3, TSp(TABSZ) + 'int y;  ');
    K := Pos(#9'int x;', S);
    S := Copy(S, 1, K + 4) + 'y' + Copy(S, K + 6, 255);
    TCheck('tabulation gardee dans une ligne modifiee', SaveFile(W, T) And (TReadRaw(T) = S), TReadRaw(T));
    { ligne effacee puis remise (Annuler) : reprise du fichier d'origine }
    D := GetLine(W, 2);
    DocDel(W, 2);
    If DocIns(W, 2, D) Then ;
    TCheck('ligne effacee puis remise : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), IStr(SaveLost));
    { ligne effacee : perte annoncee (2 caracteres) }
    DocDel(W, 2);
    TCheck('ligne effacee : perte annoncee', SaveFile(W, T) And (SaveLost = 2) And (Pos('prix', TReadRaw(T)) = 0),
           IStr(SaveLost));
    CloseWinNow(W);
  End;
  { forcer la page 850 : octets montres et reecrits tels quels }
  D := WorkDir + 'U8TEST.JOV';
  S := TReadRaw(D);
  W := NewFilledDoc(512);
  If W >= 0 Then
  Begin
    ForceEnc := EN_850;
    Fd := LoadFile(W, D);
    ForceEnc := -1;
    T := WorkDir + 'U8TEST2.JOV';
    TCheck('Rouvrir en page 850 : octets tels quels', Fd And (Wins[W].Enc = EN_850) And
           (GetLine(W, 0) = '// d'#$C3#$A9'pendance '#$C3#$A8' '#$C3#$A0' '#$C3#$A7' '#$C3#$B4) And SaveFile(W, T) And
           (TReadRaw(T) = S), GetLine(W, 0));
    CloseWinNow(W);
  End;
  { UTF-8 -> page 850 : pertes annoncees }
  W := TLoad(D);
  If W >= 0 Then
  Begin
    Wins[W].Enc := EN_850;
    TCheck('UTF-8 -> page 850 : accents convertis, pertes annoncees', SaveFile(W, T) And (SaveLost = 2) And
           (Copy(TReadRaw(T), 1, 17) = '// d'#130'pendance '#138' '#133), Copy(TReadRaw(T), 1, 17));
    CloseWinNow(W);
  End;
  { fichier en page 850 (CR LF, ^Z, sans fin de ligne finale) }
  S := 'd'#130'p'#13#10'x'#26'y';
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('page 850 : pas pris pour de l''UTF-8', (Wins[W].Enc = EN_850) And (GetLine(W, 0) = 'd'#130'p') And
           (GetLine(W, 1) = 'xy') And Wins[W].NoFinalEol And (Wins[W].Eol = OE_CRLF), GetLine(W, 0));
    TCheck('page 850 : enregistre a l''identique', SaveFile(W, T) And (TReadRaw(T) = S), TReadRaw(T));
    { page 850 -> UTF-8 (le ^Z, qui ne s'affiche pas, est annonce perdu) }
    Wins[W].Enc := EN_UTF8;
    TCheck('page 850 -> UTF-8', SaveFile(W, T) And (TReadRaw(T) = 'd'#$C3#$A9'p'#13#10'xy') And (SaveLost = 1), TReadRaw(T));
    CloseWinNow(W);
  End;
  { marque d'ordre des octets (BOM) gardee }
  S := #$EF#$BB#$BF'a'#$C3#$A9#13#10;
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('UTF-8 avec BOM', (Wins[W].Enc = EN_BOM) And (GetLine(W, 0) = 'a'#130) And SaveFile(W, T) And
           (TReadRaw(T) = S), GetLine(W, 0));
    CloseWinNow(W);
  End;
  { document vide : fichier vide }
  TWriteRaw(D, '');
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('fichier vide', (Wins[W].NLines = 1) And SaveFile(W, T) And (FileSizeOf(T) = 0), IStr(FileSizeOf(T)));
    CloseWinNow(W);
  End;
  { fichier en CR seuls : fins de ligne gardees, ligne ajoutee en CR }
  S := 'a'#13'b'#$C3#$A9#13;
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('fins de ligne CR : lues et gardees', (Wins[W].Enc = EN_UTF8) And (Wins[W].Eol = OE_CR) And
           (Wins[W].NLines = 2) And (GetLine(W, 1) = 'b'#130) And SaveFile(W, T) And (TReadRaw(T) = S), TReadRaw(T));
    If DocIns(W, 2, 'c'#133) Then ;
    TCheck('fins de ligne CR : ligne ajoutee en UTF-8 et CR', SaveFile(W, T) And
           (TReadRaw(T) = S + 'c'#$C3#$A0#13), TReadRaw(T));
    CloseWinNow(W);
  End;
  { fins de ligne melangees (LF et CR LF) : chaque ligne garde la sienne }
  S := 'x'#$C3#$A7#13#10'y'#10'z'#10'w';
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('fins de ligne LF et CR LF melangees', (Wins[W].Eol = OE_LF) And Wins[W].NoFinalEol And SaveFile(W, T) And
           (TReadRaw(T) = S), TReadRaw(T));
    SetLine(W, 3, 'w'#130);
    TCheck('derniere ligne modifiee : toujours sans fin de ligne', SaveFile(W, T) And
           (TReadRaw(T) = 'x'#$C3#$A7#13#10'y'#10'z'#10'w'#$C3#$A9), TReadRaw(T));
    CloseWinNow(W);
  End;
  { gros fichier UTF-8 (2000 lignes, le bloc du document grandit) :
    ouvert puis enregistre a l'identique, puis une ligne inseree }
  Assign(F, D);
  {$I-} Rewrite(F, 1); {$I+}
  If IOResult = 0 Then
  Begin
    For K := 1 To 2000 Do
    Begin
      S := '  (* ligne ' + IStr(K) + ' : d'#$C3#$A9'pendance, 5 '#$E2#$82#$AC' *)';
      If K Mod 7 = 0 Then S := S + '  ';
      If K Mod 3 = 0 Then S := #9 + S;
      S := S + #13#10;
      BlockWrite(F, S[1], Length(S), Ok);
    End;
    Close(F);
  End;
  If IOResult <> 0 Then ;
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('2000 lignes : UTF-8, 2000 caracteres hors 850', (Wins[W].Enc = EN_UTF8) And (Wins[W].NLines = 2000) And
           (Wins[W].LosTot = 2000) And (Pos('d'#130'pendance, 5 E', GetLine(W, 1999)) > 0),
           IStr(Wins[W].NLines) + ' ' + IStr(Wins[W].LosTot));
    TCheck('2000 lignes : enregistrees a l''identique', SaveFile(W, T) And TSameFile(D, T) And (SaveLost = 0),
           IStr(SaveLost));
    If DocIns(W, 0, '(* '#130't'#130' *)') Then ;
    TCheck('2000 lignes : une ligne inseree (13 octets en UTF-8)', SaveFile(W, T) And
           (FileSizeOf(T) = FileSizeOf(D) + 13) And (SaveLost = 0), IStr(FileSizeOf(T) - FileSizeOf(D)));
    CloseWinNow(W);
    W := TLoad(T);
    If W >= 0 Then
    Begin
      TCheck('2000 lignes : relu (2001 lignes, accents)', (Wins[W].NLines = 2001) And
             (GetLine(W, 0) = '(* '#130't'#130' *)') And (Pos('ligne 2000 ', GetLine(W, 2000)) > 0) And
             (Wins[W].Enc = EN_UTF8), IStr(Wins[W].NLines));
      CloseWinNow(W);
    End;
  End;
  TErase(D); TErase(T);
  { gros fichier reel (C:\U8\WIKI.MD du CD d'essai, s'il est la) : lu en
    entier, puis enregistre a l'identique }
  D := 'C:\U8\WIKI.MD';
  If FileExists(D) Then
  Begin
    W := TLoad(D);
    If W >= 0 Then
    Begin
      K := Wins[W].RawLen;
      TCheck('WIKI.MD (' + IStr(K) + ' octets, ' + IStr(Wins[W].NLines) + ' lignes) : lu en entier',
             (K = FileSizeOf(D)) And (Wins[W].Enc = EN_UTF8), IStr(FileSizeOf(D)));
      TCheck('WIKI.MD : enregistre a l''identique (' + IStr(Wins[W].LosTot) + ' caracteres hors 850)',
             SaveFile(W, T) And TSameFile(D, T) And (SaveLost = 0), IStr(FileSizeOf(T)) + ' ' + IStr(SaveLost));
      CloseWinNow(W);
    End;
    TErase(T);
  End
  Else Log('(C:\U8\WIKI.MD absent : essai du gros fichier saute)');
End;

Procedure RunTests;
Var W, K : LongInt; S, T : String;
Begin
  TNb := 0; TBad := 0;
  Log('JOVDEV /TEST - ' + PRODUCT + ' ' + VERSION);
  { 1. coloration syntaxique du Jovial (texte de reference) }
  TCol('ITEM N S 15 = 0;', 'kkkk...a.nn...n.');
  TCol('item nom c 8 = ''abc'';', 'kkkk.....a.n...sssss.');
  TCol('X = 1; " note " Y = 2;', '....n..cccccccc.....n.');
  TCol('A = B % fin % + 1; % reste', '......ccccccc...n..ccccccc');
  TCol('DEFINE TITRE "''Bonjour''";', 'kkkkkk.......sssssssssss.');
  TCol('DEFINE CARRE(X) "X*X";', 'kkkkkk..........sssss.');
  TCol('!COMPOOL ''NAV'';', 'aaaaaaaaaaaaaaa');
  TCol('B = 4B''FF'' + 1.5E3 + .5;', '....nnnnnn...nnnnn...nn.');
  TCol('PROC FACT(X) S 31;', 'kkkk.........a.nn.');
  TCol('OUTPUT (SHIFTL(N, 2), ALT''RATE);', 'tttttt..tttttt....n.............');
  TCol('begin End', 'kkkkk.kkk');
  TCol('IF A < B;', 'kk.......');
  TCol('(* F *)(N)', '...a......');
  TCheck('commentaire " ouvert sur plusieurs lignes', (LexLine('X = 1; " debut', ST_NORMAL, False) = ST_CMT) And
         (LexLine('suite % pas un autre', ST_CMT, False) = ST_CMT) And (LexLine('fin " Y = 2;', ST_CMT, False) = 0) And
         (LexLine('" a " " b "', ST_NORMAL, False) = 0) And (LexLine('% a', ST_NORMAL, False) = 0), '');
  TCheck('texte d''un DEFINE sur plusieurs lignes', (LexLine('DEFINE M "debut', ST_NORMAL, False) = ST_DEF) And
         (LexLine('fin"" x" ;', ST_DEF, False) = 0), '');
  TColSt('fin " END', ST_CMT, 'ccccc.kkk');
  TColSt('x"" y" Z', ST_DEF, 'ssssss..');
  TCheck('genre : sources, COMPOOL', IsJovFile('A.JOV') And IsJovFile('b.j73') And
         IsJovFile('C.CPL') And Not IsJovFile('D.PAS') And IsJovSrc('X.J73') And Not IsJovSrc('X.CPL') And
         IsIncFile('Y.cpl'), '');
  { 2. lignes de diagnostic de JOVIALC }
  TDiag('C:\JOVIAL\BONJOUR.JOV(12,5): erreur: ";" attendu', MK_ERR, 'C:\JOVIAL\BONJOUR.JOV', 12, 5, '');
  TDiag('C:\JOVIAL\OUTILS.JOV(20,9): avertissement: nom non d'#130'clar'#130' : X', MK_WARN, 'C:\JOVIAL\OUTILS.JOV', 20, 9, '');
  TDiag('JOVIALC: erreur: fichier source introuvable : X.JOV', MK_ERR, '', 0, 0, '');
  TDiag('JOVLIB(120,7): erreur: type incompatible', MK_ERR, 'JOVLIB', 120, 7, '');
  TDiag('D:\MES DOCS\A.J73(3,17): erreur: identificateur inconnu : Y', MK_ERR, 'D:\MES DOCS\A.J73', 3, 17, '');
  TDiag('X.JOV(8): avertissement: ligne seule', MK_WARN, 'X.JOV', 8, 0, '');
  TDiag('Compilation r'#130'ussie : 0 erreur(s), 2 avertissement(s)', MK_OK, '', 0, 0, '');
  TDiag('Compilation reussie : 0 erreur(s), 0 avertissement(s)', MK_OK, '', 0, 0, '');
  TDiag('Compilation '#130'chou'#130'e : 3 erreur(s), 0 avertissement(s), 0,00 s', MK_FAIL, '', 0, 0, '');
  TDiag('JOVIALC 1.0 - compilateur Jovial 73 pour OS/2, Windows et DOS (OS2-Zero)', MK_INFO, '', 0, 0, '');
  { fenetre Messages : chemin abrege, position gardee }
  MsgClear;
  DiagDir := 'C:\JOVIAL\';
  K := AddCompilerLine('C:\JOVIAL\BONJOUR.JOV(12,5): erreur: ";" attendu');
  TCheck('message affiche', (MsgCount = 1) And (MsgText[0] = 'BONJOUR.JOV(12,5): erreur: ";" attendu') And
         (MsgLine[0] = 12) And (MsgCol[0] = 5) And (MsgFile[0] >= 0) And (MsgFiles[MsgFile[0]] = 'C:\JOVIAL\BONJOUR.JOV'),
         MsgText[0]);
  K := AddCompilerLine('outils.jov(3,1): erreur: x');
  TCheck('chemin relatif au repertoire de JOVIALC', (MsgCount = 2) And (MsgFile[1] >= 0) And
         (MsgFiles[MsgFile[1]] = 'C:\JOVIAL\OUTILS.JOV'), MsgFiles[MsgFile[1]]);
  K := AddCompilerLine('JOVLIB(120,7): erreur: type incompatible');
  TCheck('message de la bibliotheque integree (JOVLIB)', (MsgCount = 3) And (MsgFile[2] < 0) And
         (MsgText[2] = 'JOVLIB(120,7): erreur: type incompatible'), MsgText[2]);
  MsgClear;
  { 3. ligne de commande de JOVIALC (programme principal puis procedures) }
  Target := TG_WIN; OptErrLim := 50; OptInc := 'C:\LIB\; D:\MES COMPOOL'; OptExtra := ''; ProjMain := '';
  OptNoWarn := False; OptNoChecks := False; OptStack := 0;
  CompDir := 'C:\JOVIAL\';
  ArgBegin('C:\JOVIALC.EXE');
  BuildJvcArgs(False, RelTo('C:\JOVIAL\NAVIG.EXE', CompDir));
  ArgAdd(QuoteArg(RelTo('C:\JOVIAL\NAVIG.JOV', CompDir)));
  ArgAdd(QuoteArg(RelTo('C:\JOVIAL\OUTILS.JOV', CompDir)));
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:WIN /O:NAVIG.EXE /I:"C:\LIB;D:\MES COMPOOL" NAVIG.JOV OUTILS.JOV';
  TCheck('ligne de commande', S = T, S);
  TCheck('bloc des arguments (programme#0arguments#0#0)', (GetZ(LongInt(@ArgBuf)) = 'C:\JOVIALC.EXE') And
         (ArgBuf[ArgStart0 - 1] = 0) And (ArgBuf[ArgLen] = 0) And (ArgBuf[ArgLen + 1] = 0), '');
  Target := TG_DOS; OptInc := ''; OptNoWarn := True; OptNoChecks := True; OptStack := 65536;
  ArgBegin('C:\JOVIALC.EXE');
  BuildJvcArgs(True, 'D:\SORTIE\X.EXE');
  ArgAdd(QuoteArg('C:\MES SOURCES\Y.JOV'));
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:DOS /SYNTAX /NOWARN /NOCHECKS "C:\MES SOURCES\Y.JOV"';
  TCheck('ligne de commande (syntaxe, DOS)', S = T, S);
  Target := TG_OS2;
  ArgBegin('C:\JOVIALC.EXE');
  BuildJvcArgs(False, 'Y.EXE');
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:OS2 /O:Y.EXE /NOWARN /NOCHECKS /STACK:65536';
  TCheck('ligne de commande (pile, OS/2)', S = T, S);
  OptErrLim := 100; OptNoWarn := False; OptNoChecks := False; OptStack := 0;
  { 4. annuler / retablir, retrait automatique du Jovial }
  W := TDoc('START|PROGRAM P;|BEGIN|END|TERM');
  If W >= 0 Then
  Begin
    Wins[W].CY := 2; Wins[W].CX := 5;
    TEnter(W);
    TType(W, 'ITEM N S 15;');
    S := DocText(W);
    TCheck('retrait apres BEGIN', S = 'START|PROGRAM P;|BEGIN|  ITEM N S 15;|END|TERM', S);
    TCheck('annuler la frappe (un seul groupe)', UndoStep(W, False) And (DocText(W) = 'START|PROGRAM P;|BEGIN|  |END|TERM'),
           DocText(W));
    TCheck('annuler Entree', UndoStep(W, False) And (DocText(W) = 'START|PROGRAM P;|BEGIN|END|TERM') And Not Wins[W].Modified,
           DocText(W));
    TCheck('retablir', UndoStep(W, True) And UndoStep(W, True) And
           (DocText(W) = 'START|PROGRAM P;|BEGIN|  ITEM N S 15;|END|TERM'), DocText(W));
    CloseWinNow(W);
  End;
  W := TDoc('PROGRAM P;|BEGIN');
  If W >= 0 Then
  Begin
    Wins[W].CY := 1; Wins[W].CX := 5;
    TEnter(W); TType(W, 'FOR I : 1 BY 1 WHILE I < 3;');
    TEnter(W); TType(W, 'BEGIN');
    TEnter(W); TType(W, 'X = I;');
    TEnter(W); TType(W, 'END');
    TEnter(W); TType(W, 'IF X > 1;');
    TEnter(W); TType(W, 'X = 0;');
    TEnter(W); TType(W, 'ELSE');
    TEnter(W); TType(W, 'X = 1;');
    TEnter(W); TType(W, 'END');
    TCheck('END recule des la frappe (au retrait du BEGIN)', (GetLine(W, Wins[W].CY) = 'END') And (Wins[W].CX = 3),
           GetLine(W, Wins[W].CY) + ' CX=' + IStr(Wins[W].CX));
    S := DocText(W);
    TCheck('retrait : BEGIN, FOR ... ; bloc suspendu, IF ; ELSE, END', S = 'PROGRAM P;|BEGIN|  FOR I : 1 BY 1 WHILE I < 3;|' +
           '    BEGIN|    X = I;|    END|  IF X > 1;|    X = 0;|  ELSE|    X = 1;|END', S);
    TEnter(W); TType(W, 'TERM');
    TCheck('TERM', GetLine(W, Wins[W].CY) = 'TERM', GetLine(W, Wins[W].CY));
    CloseWinNow(W);
  End;
  W := TDoc('BEGIN|  X = 1; % un %|  Y = ''a%b'';');
  If W >= 0 Then
  Begin
    { commenter / decommenter les lignes 1 et 2 }
    Wins[W].SelOn := True; Wins[W].SAY := 1; Wins[W].SAX := 0; Wins[W].CY := 3; Wins[W].CX := 0;
    UndoBegin(W, False);
    CommentBlock(W, True);
    S := GetLine(W, 1) + '|' + GetLine(W, 2);
    TCheck('commenter % %', S = '  % X = 1; %% un %% %|  % Y = ''a%%b''; %', S);
    TColSt(GetLine(W, 1), ST_NORMAL, '..ccccccccccccccccccc');
    TCheck('ligne commentee sans rien d''autre', Pos('k', ColClassSt(GetLine(W, 2), ST_NORMAL) + ColClassSt(GetLine(W, 1),
           ST_NORMAL)) + Pos('s', ColClassSt(GetLine(W, 2), ST_NORMAL)) = 0, ColClassSt(GetLine(W, 2), ST_NORMAL));
    UndoBegin(W, False);
    CommentBlock(W, False);
    S := GetLine(W, 1) + '|' + GetLine(W, 2);
    TCheck('decommenter', S = '  X = 1; % un %|  Y = ''a%b'';', S);
    CloseWinNow(W);
  End;
  { 5. genre d'un source, procedures, nom de fichier, !COMPOOL }
  W := TDoc('" essai "|start|program bonjour;|begin|  aide;|  proc aide;|  begin|  end|end|term');
  If W >= 0 Then
  Begin
    TCheck('programme principal (PROGRAM)', DocModKind(W) = MD_PROGRAM, IStr(DocModKind(W)));
    TCheck('nom du fichier d''un programme', UnitFileName(W) = 'BONJOUR.JOV', UnitFileName(W));
    TCheck('procedure interne trouvee', ProcLineIn(W, 'AIDE', False) = 5, IStr(ProcLineIn(W, 'AIDE', False)));
    CloseWinNow(W);
  End;
  W := TDoc('" procedures "|START|DEF PROC CARRE(N) S 31;|BEGIN|END|REF PROC AUTRE;|PROC TRESLONGNOM;|BEGIN|END|TERM');
  If W >= 0 Then
  Begin
    TCheck('source de procedures externes', DocModKind(W) = MD_SUBS, IStr(DocModKind(W)));
    TCheck('nom du fichier (8.3)', UnitFileName(W) = 'CARRE.JOV', UnitFileName(W));
    TCheck('procedure au nom long', ProcLineIn(W, 'TRESLONGNOM', False) = 6, IStr(ProcLineIn(W, 'TRESLONGNOM', False)));
    TCheck('REF PROC n''est pas une definition', ProcLineIn(W, 'AUTRE', False) = -1, IStr(ProcLineIn(W, 'AUTRE', False)));
    CloseWinNow(W);
  End;
  W := TDoc('" constantes "|START COMPOOL NAVCONST;|  CONSTANT ITEM N S 15 = 4;|TERM');
  If W >= 0 Then
  Begin
    TCheck('COMPOOL', DocModKind(W) = MD_INC, IStr(DocModKind(W)));
    TCheck('nom du fichier d''un COMPOOL', UnitFileName(W) = 'NAVCONST.CPL', UnitFileName(W));
    TCheck('declaration d''un COMPOOL (F12)', (ProcLineIn(W, 'N', True) = 2) And (ProcLineIn(W, 'N', False) = -1),
           IStr(ProcLineIn(W, 'N', True)));
    CloseWinNow(W);
  End;
  W := TDoc('DEFINE TITRE "''x''";|  TYPE ANGLE F;|  TABLE PTS (1:4);|  STATIC ITEM COMPTE S 31;');
  If W >= 0 Then
  Begin
    S := IStr(ProcLineIn(W, 'TITRE', True)) + IStr(ProcLineIn(W, 'ANGLE', True)) + IStr(ProcLineIn(W, 'PTS', True)) +
         IStr(ProcLineIn(W, 'COMPTE', True));
    TCheck('declarations DEFINE, TYPE, TABLE, ITEM (F12)', S = '0123', S);
    CloseWinNow(W);
  End;
  W := TDoc('MODULE MODULE86;|END MODULE MODULE86;');
  If W >= 0 Then
  Begin
    TCheck('dialecte de DEV-COOLS : MODULE', (DocModKind(W) = MD_PROGRAM) And (UnitFileName(W) = 'MODULE86.JOV'),
           UnitFileName(W));
    CloseWinNow(W);
  End;
  W := TDoc('  !COMPOOL ''NAVCONST'';|!compool (''CONSTS'') A, B;|!COMPOOL OUTILS;|X = 1;');
  If W >= 0 Then
  Begin
    S := IncludeName(W, 0) + '|' + IncludeName(W, 1) + '|' + IncludeName(W, 2) + '|' + IncludeName(W, 3);
    TCheck('lignes !COMPOOL', S = 'NAVCONST|CONSTS|OUTILS|', S);
    CloseWinNow(W);
  End;
  { 6. mots reserves en majuscules }
  W := TDoc('item n s 15;|if n > 0;  " if "|  output (''if'', abs(n));|End');
  If W >= 0 Then
  Begin
    K := KwUpper(W);
    S := DocText(W);
    TCheck('mots reserves en MAJUSCULES', (K = 5) And
           (S = 'ITEM n s 15;|IF n > 0;  " if "|  OUTPUT (''if'', ABS(n));|END'), IStr(K) + ' ' + S);
    TCheck('annuler les majuscules (une action)', UndoStep(W, False) And
           (DocText(W) = 'item n s 15;|if n > 0;  " if "|  output (''if'', abs(n));|End'), DocText(W));
    CloseWinNow(W);
  End;
  { 7. tabulations, recherche }
  S := ExpandTabs('a' + Chr(9) + 'b' + Chr(9) + Chr(9) + 'c');
  TCheck('tabulations -> 2 espaces', S = 'a b   c', S);
  FindCase := False; FindWord := True;
  TCheck('recherche mot entier', (FindIn('end', 'append (x); END', 1) = 13), IStr(FindIn('end', 'append (x); END', 1)));
  FindWord := False;
  { sources UTF-8 dans l'editeur (comme C++ Developer, demande 381) }
  RunU8Tests;
  Log('');
  Log('JOVDEV /TEST : ' + IStr(TNb) + ' essais, ' + IStr(TBad) + ' echec(s)');
  If TBad = 0 Then Log('JOVDEV /TEST : TOUT VA BIEN') Else Log('JOVDEV /TEST : ECHECS');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Sw, Sh, K, X, Y, Wd, Ht : LongInt;
  S : String;
  HasFile : Boolean;

BEGIN
  FileMode := 0;
  ForceEnc := -1;
  InsMode := True;
  Target := TG_OS2;
  MsgWin := -1; MsgSel := -1; MsgCount := 0;
  NZ := 0;
  Drag := DG_NONE; DragWin := -1;
  PendCmd := 0; CloseCmd := CM_CLOSE; PendRun := False; CompBusy := False; RunKind := RK_NONE; RunSes := -1;
  ShowTool := True; ShowStatus := True; ShowLines := True;
  OptPause := True; OptErrLim := 100;
  OptInc := ''; OptOut := ''; OptExtra := ''; RunParams := ''; JvcFixed := '';
  OptNoWarn := False; OptNoChecks := False; OptStack := 0;
  For K := 1 To MAXREC Do Recent[K] := '';
  ProjName := ''; ProjN := 0; ProjOut := ''; ProjMain := '';
  LastDone := False; LastOk := False; LastSig := ''; LastExe := ''; LastCmd := '';
  WinPosX := -1; WinPosY := -1; WinPosW := -1; WinPosH := -1;
  TbHot := -1; TbSaved := ''; FirstOpen := True;
  Frame := 0; Client := 0; MenuHw := 0;
  DiagDir := '';
  ExeDir := UpStr(DirOf(FullPath(ParamStr(0))));
  TestMode := (ParamCount >= 1) And (UpStr(ParamStr(1)) = '/TEST');
  { lance sans fichier : dans C:\JOVIAL (exemples du CD) s'il existe }
  HasFile := False;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S <> '') And (S[1] <> '/') Then HasFile := True;
  End;
  If Not HasFile And Not TestMode And IsDir('C:\JOVIAL') Then
  Begin
    ChDir('C:\JOVIAL');
    If IOResult <> 0 Then ;
    DlgDir := 'C:\JOVIAL\';
  End;
  GetDir(0, WorkDir);
  If (WorkDir <> '') And (WorkDir[Length(WorkDir)] <> '\') Then WorkDir := WorkDir + '\';
  WorkDir := UpStr(WorkDir);
  StartDir := WorkDir;
  { CD-ROM (lecture seule) : le disque virtuel D: pour les fichiers de travail }
  If Not DirWritable(WorkDir) Then
    If DirWritable('D:\') Then WorkDir := 'D:\'
    Else If DirWritable('C:\') Then WorkDir := 'C:\';
  If TestMode Then
  Begin
    RunTests;
    If TBad = 0 Then Halt(0) Else Halt(1);
  End;
  S := DlgDir;
  IniLoad;
  { les exemples l'emportent sur le dossier memorise au lancement sans fichier }
  If S <> '' Then DlgDir := S;
  If DlgDir <> '' Then FirstOpen := False;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('JOVDEV'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('JVOPTS'), LongInt(@OptProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('JVINPUT'), LongInt(@InputProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('JVOPEN'), LongInt(@OpenProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('JVLIST'), LongInt(@ListProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('JVINFO'), LongInt(@InfoProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('JVCOMP'), LongInt(@CompProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('JVABOUT'), LongInt(@AboutProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('JVFIND'), LongInt(@FindProc), 0, 0);
  { memoire partagee de la progression de JOVIALC (/PRG) }
  PrgMem := 0;
  If DosAllocSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\ZJOVC.PRG'), 4096, $13) <> 0 Then
    If DosGetNamedSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\ZJOVC.PRG'), 3) <> 0 Then PrgMem := 0;
  CompFr := 0; CompCl := 0; InfoFr := 0; AboutFr := 0; OptFr := 0; FindFr := 0; DlgFr := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('JOVDEV'), Z2(PRODUCT), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  MenuStates;
  { position : celle de JOVDEV.INI (ramenee dans l'ecran), sinon tout
    l'ecran jusqu'a 800 x 600 }
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  If (WinPosW >= 400) And (WinPosH >= 300) Then
  Begin
    Wd := MinI(WinPosW, Sw); Ht := MinI(WinPosH, Sh);
    X := MaxI(0, MinI(WinPosX, Sw - Wd)); Y := MaxI(0, MinI(WinPosY, Sh - Ht));
  End
  Else If Sw <= 800 Then
  Begin
    X := 0; Y := 0; Wd := Sw; Ht := Sh;
  End
  Else
  Begin
    Wd := 800; Ht := MinI(600, Sh);
    X := (Sw - Wd) Div 2; Y := (Sh - Ht) Div 2;
  End;
  WinPosX := X; WinPosY := Y; WinPosW := Wd; WinPosH := Ht;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Wd, Ht, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(Client, LongInt(@Qmsg));
  CW := Qmsg[2]; CH := Qmsg[3];
  { fichiers et projets de la ligne de commande, sinon un document vide }
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S <> '') And (S[1] <> '/') Then OpenAny(S);
  End;
  If NZ = 0 Then If NewDoc >= 0 Then ;
  If FindJvc = '' Then
    StatusMsg := Acc('Attention : JOVIALC.EXE introuvable (ni dans C:\, ni ^a c^ot^e de JOVDEV.EXE, ni dans le PATH)');
  MenuStates;
  UpdateWinMenu;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
