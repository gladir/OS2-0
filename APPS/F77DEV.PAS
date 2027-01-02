{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: F77DEV - Fortran 77 Developer, environnement de developpement Fortran 77 (compilateur F77C).
}

Program F77DEV;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\F77DEV.PAS   (produit F77DEV.EXE)

  Fortran 77 Developer est l'environnement de developpement (EDI) du
  langage Fortran 77 pour le Presentation Manager d'OS2-Zero (dossier
  Developer Kit). Il reprend la charpente de Modula-2 Developer
  (APPS/M2DEV.PAS), elle-meme tiree d'Ada Developer (APPS/ADADEV.PAS) et
  de Zero C# Developer (APPS/CSDEV.PAS) : editeur a fenetres multiples
  (MDI) dessinees dans la fenetre principale, fenetre Messages, boite de
  progression, lancement asynchrone du compilateur et execution du
  programme produit dans une session OS/2 en fenetre. Tout le code de
  l'EDI est dans ce fichier ; seul le compilateur est un programme a part.

  Le compilateur : C:\F77C.EXE (F77C.PAS a la racine du depot), ou
  F77C.EXE dans le repertoire de l'EDI, dans un repertoire du PATH, ou le
  chemin choisi dans les Options. L'EDI ne lance AUCUN autre programme
  pour compiler. L'interface avec F77C est fixee par un contrat :
    F77C [options] programme.f [autres sources ...]
      /T:OS2 (defaut, executable LX), /T:WIN (PE Win32), /T:DOS (MZ 8086)
      /O:sortie.exe   /I:rep1;rep2 (fichiers INCLUDE)   /NOLOGO
      /FREE (format libre)   /FIXED (format fixe, defaut)
      /SYNTAX (verification seule)   /ERRLIMIT:n   /FULLPATHS   /NOWARN
      /NOCHECKS   /STACK:octets   /V   /TIME
      /PRG (progression dans \SHAREMEM\ZF77C.PRG)
  - plusieurs sources donnes sont lies ensemble (le programme principal
    en tete) ; un sous-programme appele qui n'est dans aucun d'eux est
    cherche par F77C dans NOM.F du repertoire du programme ;
  - code de sortie : 0 reussi, 1 erreurs de compilation, 2 erreur de la
    ligne de commande (usage) ; tout autre code est signale tel quel ;
  - sortie standard (redirigee par l'EDI vers F77DEVOU.TXT) : une ligne
    par diagnostic, "C:\F77\BONJOUR.F(12,7): erreur: ) attendu" (ou
    "avertissement:"), "F77C: erreur: ..." sans position,
    "F77LIB(l,c): erreur: ..." pour la bibliotheque integree, puis le
    bilan "Compilation reussie|echouee : n erreur(s), m avertissement(s)" ;
    les lignes que l'EDI ne reconnait pas sont montrees telles quelles ;
  - progression : memoire partagee \SHAREMEM\ZF77C.PRG (4096 octets),
    meme disposition que \SHAREMEM\ZM2C.PRG de MODULA2C : signature (+0,
    ecrite par l'EDI puis par F77C ; toute valeur non nulle est admise),
    etape 0..8 (+4), ligne (+8), total (+12), pourcentage (+16), erreurs
    (+20), avertissements (+24), fichier n (+28) sur m (+32), compteur de
    mises a jour (+36), nom du fichier en cours (+40, ASCIIZ).
  Si F77C.EXE est introuvable, la fenetre Messages le dit (sans boite
  bloquante ni plantage) et indique ou le placer.

  Pas de gel (exigence premiere) : les programmes PM ne sont pas preemptes
  et le bureau entier attend un programme PM qui boucle. L'EDI ne fait donc
  jamais d'attente : F77C est lance par DosExecPgm en mode asynchrone
  (EXEC_ASYNCRESULT), puis une minuterie de 100 ms (CompilePoll) demande
  DosWaitChild(DCWA_PROCESS, DCWW_NOWAIT) et lit la progression. La boite
  Compilation est une fenetre ordinaire (non modale) : on peut deplacer la
  souris, utiliser le bureau et les autres programmes. Elle n'est
  redessinee que quand le compteur de F77C change (ou deux fois par
  seconde pour le temps ecoule) ; l'editeur n'est jamais redessine par la
  minuterie. Annuler (ou Echap) tue F77C par DosKillProcess et la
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
  UndoBegin), numeros de ligne, ligne:colonne et zone de la colonne
  (etiquette, suite, instruction, ignoree) dans la ligne d'etat,
  Insertion/Refrappe, "*" dans le titre d'un fichier modifie, demande
  d'enregistrer a la fermeture.

  Format fixe du Fortran 77 (par defaut) : colonne 1 "C", "c" ou "*" (et
  "!" en extension) : ligne de commentaire ; colonnes 1 a 5 : etiquette ;
  colonne 6 : caractere de suite (tout caractere autre que blanc et "0")
  ; colonnes 7 a 72 : instruction ; colonnes 73 a 80 : ignorees (numeros
  de sequence). L'editeur trace des reperes verticaux discrets apres les
  colonnes 5, 6 et 72, grise le texte au-dela de la colonne 72 (sur fond
  gris) et montre le caractere de suite en blanc sur cyan fonce. Tab
  saute a la colonne 7, puis de 3 en 3 ; Retour arriere dans le retrait
  revient au taquet precedent (puis a la colonne 1). Une tabulation lue
  dans un fichier suit la convention de DEC : dans les colonnes 1 a 6
  elle mene a la colonne 7 (a la colonne 6 si un chiffre 1 a 9 la suit :
  ligne de suite). Le format libre (Outils, Format libre : option /FREE)
  n'a pas de colonnes :
  "!" commence un commentaire, "&" en fin de ligne annonce une suite.

  Retrait automatique du Fortran (StmtOpens, AfterIndent, WantIndent,
  ReindentCloser) :
  Entree apres IF (...) THEN, ELSE, ELSE IF (...) THEN, DO (etiquette ou
  END DO) ou DO WHILE : un niveau (3 colonnes) de plus ; ELSE, ELSE IF,
  END IF et END DO reviennent au retrait du bloc qu'ils ferment des que le
  mot est tape (ou a l'Entree), une instruction etiquetee qui termine une
  boucle DO etiquetee (10 CONTINUE) revient au retrait de son DO, END et
  les en-tetes d'unite (PROGRAM, SUBROUTINE, FUNCTION, BLOCK DATA)
  reviennent a la colonne 7. L'etiquette des colonnes 1 a 5 n'est jamais
  deplacee ; une etiquette tapee dans la zone de l'instruction
  ("         10 CONTINUE") y est rangee a l'Entree (FixTypedLabel), puis
  CONTINUE revient au retrait de son DO. Majuscules automatiques (Outils
  ou Options) : les lettres tapees hors
  chaines et commentaires passent en majuscules ; Outils, Code en
  MAJUSCULES convertit tout un fichier (une seule action pour Annuler).

  Coloration du Fortran 77 (LexLine) ; la casse ne compte pas :
  instructions et mots-cles (PROGRAM, SUBROUTINE, FUNCTION, INTEGER, REAL,
  DOUBLE PRECISION, COMMON, IF, THEN, DO, GOTO, CALL, READ, WRITE, FORMAT,
  OPEN...) en bleu fonce ; specificateurs d'entree-sortie (UNIT=, FILE=,
  STATUS=, FMT=, ERR=, END=, IOSTAT=...) en bleu fonce quand un "=" les
  suit ; fonctions intrinseques (SQRT, SIN, MOD, INDEX, LEN, DBLE...) en
  cyan fonce ; operateurs et constantes logiques (.EQ., .AND., .TRUE.)
  en bleu ; chaines '...' (et "..." en extension) en brun rouge, '' dans
  une chaine ; nombres (12, 1.5E3, 1.0D0, .5) en rose ; descripteurs de
  FORMAT (I5, F8.2, E12.4, A, 3X, /, nH...) en brun ; etiquettes des
  colonnes 1 a 5 en rouge ; commentaires en vert. Une ligne de suite
  reprend le contexte de la ligne precedente (FORMAT ou chaine ouverte) :
  l'etat du lexeur au debut de chaque ligne est garde dans le bloc du
  document (StateAt). Apres une compilation, les lignes en erreur sont
  marquees (numero sur fond rouge, avertissement sur fond jaune fonce,
  colonne soulignee).

  Navigation (menu Recherche) : liste des unites de programme du fichier
  (PROGRAM, SUBROUTINE, FUNCTION, BLOCK DATA, programme principal sans
  PROGRAM) ; aller a la definition du sous-programme sous le curseur (F12 :
  CALL X ou X(...) -> SUBROUTINE X ou FUNCTION X, dans le fichier, dans
  les autres fichiers ouverts, puis X.F, X.FOR, X.F77 et les sources du
  repertoire) ; F12 sur une etiquette (GO TO 100, DO 10, FMT=20...) va a
  la ligne etiquetee, sur une ligne INCLUDE ouvre le fichier inclus ;
  aller a l'etiquette (Ctrl+E : depuis l'etiquette elle-meme, aux
  references suivantes) ; ouvrir le fichier INCLUDE (Ctrl+J, cherche dans
  le repertoire du source puis dans les repertoires /I:). Outils,
  Renumeroter les etiquettes : chaque unite de programme recoit 10, 20,
  30... et les references (GO TO, GO TO calcule, IF arithmetique, DO,
  ASSIGN, READ/WRITE/PRINT, FMT=, ERR=, END=, *n d'un CALL) suivent,
  lignes de suite comprises ; une seule action pour Annuler.

  Compilation : F77C compile le programme principal et les fichiers de
  sous-programmes qu'on lui donne, lies ensemble. Compiler (F9) prend
  donc le programme principal (celui du projet, sinon le fichier actif
  s'il en contient un, sinon le dernier programme principal ouvert) puis
  les autres fichiers Fortran ouverts qui n'ont que des sous-programmes
  (ceux du projet s'il y en a un) ; les fichiers INCLUDE (.INC) ne sont
  jamais donnes (F77C les lit par l'instruction INCLUDE). Sans programme
  principal, le fichier actif est verifie (/SYNTAX). Compiler tout
  enchaine plusieurs appels de F77C (sans gel : chaque fin d'appel lance
  le suivant) : verification de chaque fichier de sous-programmes, puis
  compilation de chaque programme principal avec ces fichiers ; les
  messages s'ajoutent dans la fenetre Messages. Un projet .F7P (texte :
  Cible=, Sortie=, Principal=, Fichier=...) nomme le programme principal
  et les fichiers du programme. Executer (Ctrl+F9) compile si un fichier
  a change depuis la derniere compilation, puis lance le programme dans
  une nouvelle session OS/2 en fenetre ; pour la pause de fin, CMD.EXE
  lance F77RUN.CMD (programme puis PAUSE). La cible Windows (PE) se lance
  aussi (le noyau lie un PE Win32 a ses exportations) et la cible DOS (MZ)
  s'execute dans la machine virtuelle DOS du noyau, dans la meme fenetre.

  Reglages : F77DEV.INI a cote de l'executable (ou dans le repertoire de
  travail si ce repertoire est en lecture seule) : fichiers recents,
  cible, format, majuscules, repertoires /I:, options, affichage,
  position de la fenetre. Lance sans fichier, Fortran 77 Developer se
  place dans C:\F77 (ou D:\F77 : exemples du CD) s'il existe ; Fichier,
  Exemples en donne la liste (premiere ligne de commentaire de chacun).

  Menus (a la facon d'OS/2) : Fichier, Edition, Recherche, Projet,
  Compiler, Executer, Outils, Fenetre, Aide. L'aide comprend une
  reference du Fortran 77 en francais (instructions et types, FORMAT et
  entrees-sorties, fonctions intrinseques, options de F77C), en fenetres
  de lecture ou l'on cherche avec Ctrl+F.

  Sources UTF-8 (meme methode que C++ Developer, APPS/CPPDEV.PAS,
  demande 381) : voir RawUnits, LoadFile et SaveFile. L'editeur montre
  un source UTF-8 (marque EF BB BF, ou suites UTF-8 valides) en page 850
  et l'enregistre sans perte : lignes non modifiees recopiees octet par
  octet, debut et fin communs d'une ligne modifiee gardes tels quels,
  perte annoncee avant d'enregistrer. L'encodage (UTF-8, UTF-8 BOM,
  Page 850) est dans la ligne d'etat ; menu Fichier, Encodage : UTF-8,
  UTF-8 avec BOM, page 850, Rouvrir en UTF-8, Rouvrir en page 850.
  /TEST : detection, conversion aller-retour, fichiers UTF-8, UTF-8
  avec BOM et page 850 ouverts puis enregistres a l'identique, lignes
  modifiees, perte annoncee, et chaque fichier de C:\U8 s'il existe.

  Touches : F1 aide, F2/Ctrl+S enregistrer, Ctrl+O ouvrir, Ctrl+N nouveau,
  Alt+F3 fermer, F6 fenetre suivante, F3 rechercher le suivant, Ctrl+F
  rechercher, Ctrl+H remplacer, Ctrl+G aller a la ligne, Ctrl+Z annuler,
  Ctrl+Y retablir, Ctrl+K commenter (C en colonne 1), Ctrl+U
  decommenter, Tab/Maj+Tab indenter/desindenter la selection, Ctrl+B
  parenthese correspondante, F12 definition, Ctrl+E etiquette, Ctrl+J
  fichier INCLUDE, Ctrl+L unites de programme, F9 compiler, Maj+F9
  verifier la syntaxe, Ctrl+F9 executer, Echap arreter la compilation,
  F8/Maj+F8 erreur suivante/precedente, Alt+X quitter.

  Parametres : F77DEV [fichier.f | fichier.for | projet.f7p ...] ;
  F77DEV /TEST : essais internes sans fenetre (coloration d'un texte de
  reference, colonnes du format fixe, lignes de diagnostic de F77C, ligne
  de commande de F77C, annuler/retablir, retrait automatique, unites de
  programme, etiquettes et renumerotation), resultats sur la sortie
  standard et sur COM1. }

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

  PRODUCT = 'Fortran 77 Developer';
  VERSION = '1.0';

  { --- commandes (menus, barre d'outils, touches) --- }
  CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_SAVEAS = 104; CM_SAVEALL = 105;
  CM_CLOSE = 106; CM_EXIT = 107;
  CM_TPLMENU = 110; CM_TPL0 = 111;     { 112..119 : modeles }
  CM_RECMENU = 120; CM_REC0 = 121;     { 121..128 : fichiers recents ; 129 : (aucun) }
  CM_RECNONE = 129;
  { Fichier, Encodage (sources UTF-8 dans l'editeur) }
  CM_ENCMENU = 142; CM_ENCUTF8 = 143; CM_ENCBOM = 144; CM_ENC850 = 145;
  CM_REOPENU8 = 146; CM_REOPEN850 = 147;
  CM_UNDO = 201; CM_REDO = 202; CM_CUT = 203; CM_COPY = 204; CM_PASTE = 205; CM_CLEAR = 206;
  CM_SELALL = 207; CM_FIND = 208; CM_FINDNEXT = 209; CM_REPLACE = 210; CM_GOTO = 211;
  CM_COMMENT = 212; CM_UNCOMMENT = 213; CM_INDENT = 214; CM_UNINDENT = 215; CM_MATCH = 216;
  CM_VMSG = 301; CM_VTOOL = 302; CM_VSTATUS = 303; CM_VLINES = 304;
  CM_TOS2 = 401; CM_TWIN = 402; CM_TDOS = 403; CM_OPTIONS = 404; CM_PARAMS = 405;
  CM_PNEW = 406; CM_POPEN = 407; CM_PADD = 408; CM_PREMOVE = 409; CM_PFILES = 410; CM_PCLOSE = 411;
  CM_COMPILE = 501; CM_SYNTAX = 502; CM_RUN = 503; CM_COMPALL = 504; CM_STOP = 505;
  CM_NEXTERR = 506; CM_PREVERR = 507; CM_INFO = 508;
  CM_CASCADE = 601; CM_TILE = 602; CM_NEXT = 603; CM_WINLIST = 604; CM_CLOSEALL = 605;
  CM_WIN0 = 610;                       { 610..625 : fenetres ouvertes (menu Fenetre) }
  CM_HELP = 701; CM_HELPOPT = 702; CM_LIBS = 703; CM_LANG = 704; CM_KEYS = 705; CM_ABOUT = 706;
  CM_ATTRS = 707; CM_FMTHELP = 708;
  { propres a Fortran 77 Developer }
  CM_GODEF = 220; CM_UPCASE = 221; CM_RENUM = 222; CM_GOLABEL = 223; CM_GOINC = 224; CM_UNITS = 225;
  CM_EXAMPLES = 226; CM_FREEFORM = 227; CM_AUTOUP = 228; CM_PAUSE = 230; CM_PMAIN = 413;

  { dialogues }
  DM_SAVEAS = 1; DM_GOTO = 3; DM_PARAMS = 4; DM_OPEN = 5; DM_POPEN = 6; DM_PNEW = 7;
  DM_WINLIST = 8; DM_PFILES = 9; DM_UNITS = 11; DM_EXAMPLES = 12;
  ID_DOK = 1; ID_DCANCEL = 2; ID_DEF = 20; ID_DLIST = 21;

  { --- limites et dimensions --- }
  MAXWIN = 16;                         { fenetres (sources, Messages, aide) }
  MAXLEN = 250;                        { longueur d'une ligne de source }
  SLOT = 256;                          { octets par ligne dans le bloc d'un document }
  { encodage d'un source : page 850 (defaut d'un nouveau document),
    UTF-8, UTF-8 avec BOM (EF BB BF) }
  EN_850 = 0; EN_UTF8 = 1; EN_BOM = 2;
  { fin d'une ligne d'origine : aucune (derniere ligne), LF, CR LF, CR }
  OE_NONE = 0; OE_LF = 1; OE_CRLF = 2; OE_CR = 3;
  ORGSZ = 12;                          { origine d'une case : decalage, longueur+fin, pertes }
  MAXRU = 600;                         { unites (caracteres) d'une ligne d'origine analysees }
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
  TABSZ = 3;                           { retrait d'un bloc du Fortran (IF THEN, DO) }
  STMTC = 6;                           { format fixe : l'instruction commence en colonne 7 }
  ENDC = 72;                           { format fixe : derniere colonne lue par F77C }
  WK_EDIT = 1; WK_MSG = 2;
  DG_NONE = 0; DG_MOVE = 1; DG_SIZE = 2; DG_VTHUMB = 3; DG_HTHUMB = 4; DG_SEL = 5;

  { etat du lexeur au debut d'une ligne (contexte qu'une ligne de suite
    reprend) : ST_FMT instruction FORMAT, ST_SQ chaine '...' ouverte,
    ST_DQ chaine "..." ouverte, ST_AMP (format libre) la ligne precedente
    finit par "&" }
  ST_NORMAL = 0; ST_FMT = 1; ST_SQ = 2; ST_DQ = 4; ST_AMP = 8;
  { couleurs de la coloration (lisibles sur fond blanc en 16 couleurs) ;
    C_CONT et C_SEQ ne sont pas des couleurs : PaintLine les dessine
    (blanc sur cyan fonce, gris fonce sur gris) }
  C_TEXT = CLR_BLACK; C_KW = CLR_DARKBLUE; C_TYPE = CLR_DARKCYAN; C_STR = CLR_DARKRED;
  C_NUM = CLR_DARKPINK; C_CMT = CLR_DARKGREEN; C_OPER = CLR_BLUE; C_FMT = CLR_BROWN;
  C_LABEL = CLR_RED; C_CONT = 100; C_SEQ = 101;
  { genres des messages }
  MK_INFO = 0; MK_ERR = 1; MK_WARN = 2; MK_OK = 3; MK_FAIL = 4;
  { travaux de F77C }
  RK_NONE = 0; RK_COMPILE = 1; RK_SYNTAX = 2;
  { cibles }
  TG_OS2 = 0; TG_WIN = 1; TG_DOS = 2;
  PRG_SIG = $5037465A;                 { signature 'ZF7P' ecrite par l'EDI dans ZF77C.PRG }
  { genres de fichiers Fortran (ModKindOf) }
  MD_NONE = 0; MD_PROGRAM = 1; MD_SUBS = 2; MD_INC = 3;
  { genres d'unites de programme (UnitScan) }
  UK_MAIN = 1; UK_PROG = 2; UK_SUB = 3; UK_FUNC = 4; UK_BDATA = 5;

  { instructions et mots-cles du Fortran 77 (et quelques extensions
    courantes : DO WHILE, END DO, IMPLICIT NONE, INCLUDE, DOUBLE COMPLEX) ;
    la casse ne compte pas : comparaison en majuscules (chaque chaine fait
    au plus 255 caracteres) }
  KW1 = ' PROGRAM SUBROUTINE FUNCTION BLOCK DATA BLOCKDATA END ENDIF ENDDO INTEGER REAL DOUBLE ' +
        'PRECISION DOUBLEPRECISION COMPLEX LOGICAL CHARACTER DIMENSION COMMON EQUIVALENCE ';
  KW2 = ' PARAMETER EXTERNAL INTRINSIC IMPLICIT NONE SAVE IF THEN ELSE ELSEIF DO WHILE CONTINUE GO ' +
        'TO GOTO CALL RETURN STOP PAUSE ENTRY ASSIGN READ WRITE PRINT FORMAT OPEN CLOSE INQUIRE ';
  KW3 = ' REWIND BACKSPACE ENDFILE INCLUDE ENDWHILE DOWHILE ENDPROGRAM ENDSUBROUTINE ENDFUNCTION ' +
        'DOUBLECOMPLEX BYTE ';
  { specificateurs des entrees-sorties (mots-cles seulement devant "=") }
  SP1 = ' UNIT FILE STATUS ACCESS FORM RECL BLANK IOSTAT ERR FMT REC EXIST OPENED NUMBER NAMED ' +
        'NAME SEQUENTIAL DIRECT FORMATTED UNFORMATTED NEXTREC END ';
  { fonctions intrinseques (noms generiques et specifiques) }
  IN1 = ' SQRT DSQRT CSQRT SIN DSIN CSIN COS DCOS CCOS TAN DTAN ASIN DASIN ACOS DACOS ATAN DATAN ' +
        'ATAN2 DATAN2 SINH DSINH COSH DCOSH TANH DTANH EXP DEXP CEXP LOG ALOG DLOG CLOG LOG10 ';
  IN2 = ' ALOG10 DLOG10 ABS IABS DABS CABS MOD AMOD DMOD MAX MIN MAX0 MIN0 AMAX1 AMIN1 DMAX1 DMIN1 ' +
        'AMAX0 AMIN0 MAX1 MIN1 INT IFIX IDINT FLOAT SNGL DBLE CMPLX AIMAG CONJG NINT IDNINT ';
  IN3 = ' ANINT DNINT AINT DINT SIGN ISIGN DSIGN DIM IDIM DDIM DPROD ICHAR CHAR INDEX LEN LGE LGT ' +
        'LLE LLT IAND IOR IEOR NOT ISHFT ';
  { operateurs et constantes logiques entre points }
  OP1 = ' EQ NE LT LE GT GE AND OR NOT EQV NEQV TRUE FALSE XOR ';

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
    Untitled : LongInt;                { numero de SANSNOMn.F }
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
    OrgFree : Boolean;                 { format libre a l'ouverture (tabulations, voir RawUnits) }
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
  MsgFiles : Array[0..MAXMF - 1] Of String;   { chemins complets cites par F77C }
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
  PrgMem : LongInt;                    { \SHAREMEM\ZF77C.PRG }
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
  Assign(F, D + 'F77DEV.$$$');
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
{ Coloration syntaxique du Fortran 77                                   }
{ ==================================================================== }
{ LexLine analyse la ligne S qui commence dans l'etat St (contexte de
  l'instruction continuee : FORMAT, chaine ouverte, "&" du format libre)
  et rend l'etat a la fin de la ligne ; avec Paint, la couleur de chaque
  caractere est mise dans Col. Le meme code sert au calcul des etats de
  debut de ligne (StateAt) et au dessin.
  Format fixe : une ligne de commentaire (C, c, * en colonne 1, ou "!"
  premier caractere non blanc hors de la colonne 6) ou une ligne blanche
  laisse passer l'etat (des commentaires peuvent separer les lignes d'une
  instruction) ; une ligne de suite (colonne 6 ni blanche ni "0") reprend
  l'etat de la ligne precedente, une ligne initiale repart de zero ;
  colonnes 1 a 5 : etiquette (chiffres en rouge), colonne 6 : caractere de
  suite (C_CONT), colonnes 7 a 72 : instruction, au-dela : C_SEQ.
  Format libre (OptFree) : "!" commence un commentaire, une etiquette
  (chiffres) peut commencer la ligne, "&" en fin de ligne annonce une
  suite (ST_AMP) et un "&" en tete d'une ligne de suite est saute.
  La casse ne compte pas (mots compares en majuscules) ; les blancs
  n'ont pas de sens en format fixe : "GO TO" et "GOTO", "END IF" et
  "ENDIF" sont tous colores, "GOTO10" et "DO10I" aussi (mot-cle colle a
  l'etiquette). }

Var
  Col : Array[0..257] Of LongInt;      { couleurs des caracteres de la ligne analysee }
  LexPaint : Boolean;
  OptFree : Boolean;                   { format libre (/FREE) ; sinon format fixe }
  OptUpper : Boolean;                  { majuscules automatiques a la frappe }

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

{ instruction ou mot-cle du Fortran (mot en majuscules) ? }
Function IsF77Kw(Const U : String) : Boolean;
Var T : String;
Begin
  T := ' ' + U + ' ';
  IsF77Kw := (Pos(T, KW1) > 0) Or (Pos(T, KW2) > 0) Or (Pos(T, KW3) > 0);
End;

{ fonction intrinseque (SQRT, MOD, INDEX...) ? }
Function IsIntrinsic(Const U : String) : Boolean;
Var T : String;
Begin
  T := ' ' + U + ' ';
  IsIntrinsic := (Pos(T, IN1) > 0) Or (Pos(T, IN2) > 0) Or (Pos(T, IN3) > 0);
End;

Function IsSpecifier(Const U : String) : Boolean;
Begin
  IsSpecifier := Pos(' ' + U + ' ', SP1) > 0;
End;

Function IsDotOper(Const U : String) : Boolean;
Begin
  IsDotOper := (U <> '') And (Pos(' ' + U + ' ', OP1) > 0);
End;

{ ligne de commentaire ? (ligne blanche : non, voir IsBlankLine) }
Function IsCommentLine(Const S : String) : Boolean;
Var K : LongInt;
Begin
  IsCommentLine := False;
  If S = '' Then Exit;
  If Not OptFree And ((S[1] = 'C') Or (S[1] = 'c') Or (S[1] = '*') Or (S[1] = '!')) Then
  Begin
    IsCommentLine := True;
    Exit;
  End;
  K := 1;
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  If (K <= Length(S)) And (S[K] = '!') And (OptFree Or (K <> 6)) Then IsCommentLine := True;
End;

Function IsBlankLine(Const S : String) : Boolean;
Var K : LongInt;
Begin
  IsBlankLine := True;
  For K := 1 To Length(S) Do
    If S[K] <> ' ' Then
    Begin
      IsBlankLine := False;
      Exit;
    End;
End;

{ format fixe : ligne de suite (colonne 6 ni blanche ni "0") ? }
Function IsContLine(Const S : String) : Boolean;
Begin
  IsContLine := Not OptFree And (Length(S) >= 6) And (S[6] <> ' ') And (S[6] <> '0') And
                Not IsCommentLine(S);
End;

{ ".EQ." etc. en K (S[K] = '.') : longueur de l'operateur, 0 sinon }
Function DotOperAt(Const S : String; K, E : LongInt) : LongInt;
Var J : LongInt;
Begin
  DotOperAt := 0;
  J := K + 1;
  While (J <= E) And IsLetter(S[J]) Do Inc(J);
  If (J > K + 1) And (J <= E) And (S[J] = '.') And IsDotOper(UpStr(Copy(S, K + 1, J - K - 1))) Then
    DotOperAt := J - K + 1;
End;

{ nombre en K : 12, 3.14, .5, 1.0E-3, 1.0D0, 2.E5 ; "1.EQ.2" : le point
  commence l'operateur ; rend l'indice qui suit }
Function LexNumber(Const S : String; K, E : LongInt) : LongInt;
Var J : LongInt;
Begin
  J := K;
  While (J <= E) And IsDigit(S[J]) Do Inc(J);
  If (J <= E) And (S[J] = '.') And (DotOperAt(S, J, E) = 0) Then
  Begin
    Inc(J);
    While (J <= E) And IsDigit(S[J]) Do Inc(J);
  End;
  { exposant E, D (double precision) ou Q, suivi d'un chiffre ou d'un signe }
  If (J < E) And (UpCase(S[J]) In ['E', 'D', 'Q']) And
     (IsDigit(S[J + 1]) Or (((S[J + 1] = '+') Or (S[J + 1] = '-')) And (J + 1 < E) And IsDigit(S[J + 2]))) Then
  Begin
    Inc(J);
    If (S[J] = '+') Or (S[J] = '-') Then Inc(J);
    While (J <= E) And IsDigit(S[J]) Do Inc(J);
  End;
  SetC(K, J - 1, C_NUM);
  LexNumber := J;
End;

{ chaine en K (S[K] = Q) ou suite de chaine (Cont : la chaine a commence
  plus haut, K est le premier caractere) ; '' dans '...' est une
  apostrophe ; rend l'indice qui suit, ou E + 1 avec Open = Vrai si la
  chaine n'est pas fermee }
Function LexString(Const S : String; K, E : LongInt; Q : Char; Cont : Boolean; Var Open : Boolean) : LongInt;
Var J : LongInt;
Begin
  If Cont Then J := K Else J := K + 1;
  Open := True;
  While J <= E Do
  Begin
    If S[J] = Q Then
    Begin
      If (J < E) And (S[J + 1] = Q) Then J := J + 2
      Else
      Begin
        Open := False;
        Break;
      End;
    End
    Else Inc(J);
  End;
  If Open Then
  Begin
    SetC(K, E, C_STR);
    LexString := E + 1;
  End
  Else
  Begin
    SetC(K, J, C_STR);
    LexString := J + 1;
  End;
End;

{ prochain caractere non blanc a partir de K (#0 : aucun avant E) }
Function NextCh(Const S : String; K, E : LongInt) : Char;
Begin
  While (K <= E) And (S[K] = ' ') Do Inc(K);
  If K <= E Then NextCh := S[K] Else NextCh := #0;
End;

{ l'instruction qui commence en K est-elle FORMAT ( ? (les blancs ne
  comptent pas) ; rend l'indice qui suit le mot, 0 sinon }
Function FormatAt(Const S : String; K, E : LongInt) : LongInt;
Var J, N : LongInt; W : String;
Begin
  FormatAt := 0;
  J := K; W := ''; N := 0;
  While (J <= E) And (Length(W) < 6) Do
  Begin
    If S[J] <> ' ' Then
    Begin
      If Not IsLetter(S[J]) Then Exit;
      W := W + UpCase(S[J]);
    End;
    Inc(J);
  End;
  If (W = 'FORMAT') And (NextCh(S, J, E) = '(') Then FormatAt := J;
End;

{ instruction (ou partie d'instruction) S[K..E] dans le contexte Ctx ;
  rend le contexte a la fin }
Function LexStmt(Const S : String; K, E, Ctx : LongInt) : LongInt;
Var J, I, N, V : LongInt; Ch : Char; InFmt, Open : Boolean; U : String;
Begin
  InFmt := (Ctx And ST_FMT) <> 0;
  LexStmt := Ctx And ST_FMT;
  If (Ctx And (ST_SQ Or ST_DQ)) <> 0 Then
  Begin
    If (Ctx And ST_SQ) <> 0 Then Ch := '''' Else Ch := '"';
    K := LexString(S, K, E, Ch, True, Open);
    If Open Then
    Begin
      LexStmt := Ctx And (ST_FMT Or ST_SQ Or ST_DQ);
      Exit;
    End;
  End
  Else If Not InFmt And (Ctx = 0) Then
  Begin
    J := FormatAt(S, K, E);
    If J > 0 Then
    Begin
      SetC(K, J - 1, C_KW);
      For I := K To J - 1 Do
        If S[I] = ' ' Then SetC(I, I, C_TEXT);
      K := J;
      InFmt := True;
      LexStmt := ST_FMT;
    End;
  End;
  While K <= E Do
  Begin
    Ch := S[K];
    If Ch = '!' Then
    Begin
      SetC(K, E, C_CMT);
      Break;
    End;
    If (Ch = '''') Or (Ch = '"') Then
    Begin
      K := LexString(S, K, E, Ch, False, Open);
      If Open Then
      Begin
        { (InFmt garde le contexte FORMAT : Ord(InFmt) = ST_FMT) }
        If Ch = '''' Then LexStmt := Ord(InFmt) Or ST_SQ Else LexStmt := Ord(InFmt) Or ST_DQ;
        Exit;
      End;
      Continue;
    End;
    If InFmt Then
    Begin
      { descripteurs de FORMAT : I5, F8.2, 3X, A, /, nHtexte (Hollerith) }
      If IsDigit(Ch) Then
      Begin
        J := K;
        V := 0;
        While (J <= E) And IsDigit(S[J]) Do
        Begin
          If V < 1000 Then V := V * 10 + Ord(S[J]) - 48;
          Inc(J);
        End;
        If (J <= E) And (UpCase(S[J]) = 'H') And ((K = 1) Or Not IsLetter(S[K - 1])) Then
        Begin
          N := MinI(E, J + V);
          SetC(K, N, C_STR);
          K := N + 1;
        End
        Else
        Begin
          SetC(K, J - 1, C_FMT);
          K := J;
        End;
        Continue;
      End;
      If (Ch <> '(') And (Ch <> ')') And (Ch <> ',') And (Ch <> ' ') Then SetC(K, K, C_FMT);
      Inc(K);
      Continue;
    End;
    If IsDigit(Ch) Or ((Ch = '.') And (K < E) And IsDigit(S[K + 1])) Then
    Begin
      K := LexNumber(S, K, E);
      Continue;
    End;
    If Ch = '.' Then
    Begin
      N := DotOperAt(S, K, E);
      If N > 0 Then
      Begin
        SetC(K, K + N - 1, C_OPER);
        K := K + N;
        Continue;
      End;
    End;
    If IsLetter(Ch) Then
    Begin
      J := K;
      While (J <= E) And (IsIdCh(S[J]) Or (S[J] = '$')) Do Inc(J);
      U := UpStr(Copy(S, K, J - K));
      If IsF77Kw(U) Then SetC(K, J - 1, C_KW)
      Else If IsIntrinsic(U) Then SetC(K, J - 1, C_TYPE)
      Else If IsSpecifier(U) And (NextCh(S, J, E) = '=') Then
      Begin
        I := J;
        While (I <= E) And (S[I] = ' ') Do Inc(I);
        If Not ((I < E) And (S[I + 1] = '=')) Then SetC(K, J - 1, C_KW);
      End
      Else
      Begin
        { GOTO10, DO10I : mot-cle colle a l'etiquette }
        N := 0;
        If (Copy(U, 1, 4) = 'GOTO') And (Length(U) > 4) And IsDigit(U[5]) Then N := 4
        Else If (Copy(U, 1, 2) = 'DO') And (Length(U) > 2) And IsDigit(U[3]) Then N := 2;
        If N > 0 Then
        Begin
          SetC(K, K + N - 1, C_KW);
          I := K + N;
          While (I < J) And IsDigit(S[I]) Do Inc(I);
          SetC(K + N, I - 1, C_NUM);
          J := I;
        End;
      End;
      K := J;
      Continue;
    End;
    Inc(K);
  End;
End;

Function LexLine(Const S : String; St : LongInt; Paint : Boolean) : LongInt;
Var K, N, E, Ctx, B : LongInt;
Begin
  LexPaint := Paint;
  N := Length(S);
  If Paint Then For K := 1 To N Do Col[K] := C_TEXT;
  If (St < 0) Or (St > 15) Then St := ST_NORMAL;
  LexLine := St;
  If IsBlankLine(S) Then Exit;
  If IsCommentLine(S) Then
  Begin
    SetC(1, N, C_CMT);
    Exit;
  End;
  If Not OptFree Then
  Begin
    { format fixe : etiquette, suite, instruction, colonnes 73 et plus }
    For K := 1 To MinI(5, N) Do
      If IsDigit(S[K]) Then SetC(K, K, C_LABEL);
    If IsContLine(S) Then
    Begin
      SetC(6, 6, C_CONT);
      Ctx := St And (ST_FMT Or ST_SQ Or ST_DQ);
    End
    Else Ctx := ST_NORMAL;
    E := MinI(N, ENDC);
    If E >= STMTC + 1 Then LexLine := LexStmt(S, STMTC + 1, E, Ctx) Else LexLine := Ctx;
    If N > ENDC Then SetC(ENDC + 1, N, C_SEQ);
    Exit;
  End;
  { format libre }
  K := 1;
  While (K <= N) And (S[K] = ' ') Do Inc(K);
  If (St And ST_AMP) <> 0 Then
  Begin
    Ctx := St And (ST_FMT Or ST_SQ Or ST_DQ);
    If (K <= N) And (S[K] = '&') Then
    Begin
      SetC(K, K, C_CONT);
      Inc(K);
    End;
  End
  Else
  Begin
    Ctx := ST_NORMAL;
    { etiquette en tete de ligne }
    B := K;
    While (K <= N) And IsDigit(S[K]) Do Inc(K);
    If (K > B) And ((K > N) Or (S[K] = ' ')) Then SetC(B, K - 1, C_LABEL) Else K := B;
  End;
  { "&" final (hors chaine et commentaire) : suite }
  E := N;
  While (E > K) And (S[E] = ' ') Do Dec(E);
  Ctx := LexStmt(S, K, E, Ctx);
  B := E;
  If LexPaint Then
  Begin
    If (B >= 1) And (S[B] = '&') And (Col[B] <> C_STR) And (Col[B] <> C_CMT) Then
    Begin
      SetC(B, B, C_CONT);
      Ctx := Ctx Or ST_AMP;
    End;
  End
  Else
  Begin
    { sans couleurs : relire la ligne avec les couleurs pour savoir si le
      "&" final est dans une chaine ou un commentaire }
    If (B >= 1) And (S[B] = '&') Then
    Begin
      LexPaint := True;
      Ctx := LexLine(S, St, True);
      LexPaint := False;
    End;
  End;
  LexLine := Ctx;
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
    { aide, reference : texte sans coloration du Fortran }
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
  Else If Wins[W].FileName = '' Then T := 'SANSNOM' + IStr(Wins[W].Untitled) + '.F'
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

{ une ligne de texte de la fenetre d'edition W ; format fixe : colonnes
  73 et plus sur fond gris, reperes verticaux discrets apres les colonnes
  5 (etiquette), 6 (suite) et 72 (fin de l'instruction) }
Procedure PaintLine(Hps, W, I, X1, Y, X2 : LongInt; Active : Boolean);
Var S, Run : String; K, C0, Fg, Bg, Fg0, Bg0, X, NC, Lc, G, Mk, MC, E, Tx : LongInt;
  Sel, Fixed : Boolean;
Begin
  G := GutW(W);
  Fixed := Not OptFree And (Wins[W].Caption = '');
  Lc := Wins[W].LeftC;
  Tx := X1 + G + 4;
  FillR(Hps, X1 + G, Y, X2, Y + CHH, CLR_WHITE);
  { zone des colonnes 73 a 80 (et au-dela) : fond gris }
  If Fixed Then
  Begin
    X := Tx + (ENDC - Lc) * CHW;
    If X < X1 + G Then X := X1 + G;
    If X < X2 Then FillR(Hps, X, Y, X2, Y + CHH, CLR_PALEGRAY);
  End;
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
  If I < Wins[W].NLines Then
  Begin
    S := GetLine(W, I);
    ColorLine(W, I);
    NC := (X2 - X1 - G - 4) Div CHW;
    X := Tx;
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
          If Fg = C_CONT Then Begin Fg := CLR_WHITE; Bg := CLR_DARKCYAN; End
          Else If Fg = C_SEQ Then Begin Fg := CLR_DARKGRAY; Bg := CLR_PALEGRAY; End
          Else If Fixed And (K > ENDC) Then Bg := CLR_PALEGRAY;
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
  End;
  { reperes des colonnes du format fixe (dernier point de la colonne 5, 6
    et 72) }
  If Fixed Then
  Begin
    X := Tx + (5 - Lc) * CHW - 1;
    If (X > X1 + G) And (X < X2) Then DrawLn(Hps, X, Y, X, Y + CHH - 1, CLR_PALEGRAY);
    X := Tx + (STMTC - Lc) * CHW - 1;
    If (X > X1 + G) And (X < X2) Then DrawLn(Hps, X, Y, X, Y + CHH - 1, CLR_PALEGRAY);
    X := Tx + (ENDC - Lc) * CHW - 1;
    If (X > X1 + G) And (X < X2) Then DrawLn(Hps, X, Y, X, Y + CHH - 1, CLR_DARKGRAY);
  End;
  If I >= Wins[W].NLines Then Exit;
  { colonne du diagnostic soulignee (jusqu'a la fin du mot) }
  If (Mk > 0) And (MC >= 1) Then
  Begin
    E := MC;
    While (E < Length(S)) And IsIdCh(S[E + 1]) Do Inc(E);
    If E < MC Then E := MC;
    K := Tx + (MC - 1 - Lc) * CHW;
    X := Tx + (E - Lc) * CHW;
    If K < Tx Then K := Tx;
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
    X := Tx + (Wins[W].CX - Lc) * CHW;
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
    { 9 Compiler : Fortran 77 (F77) }
    '................', '.bbbb.kkkk.kkkk.', '.b.......k....k.', '.b......k....k..',
    '.bbb...k....k...', '.b....k....k....', '.b....k....k....', '.b....k....k....',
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
    { 13 Aller a la definition (sous-programme, etiquette, INCLUDE) }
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
    CM_NEW : TbHint := 'Nouveau programme Fortran (Ctrl+N)';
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

{ zone du format fixe ou se trouve le curseur (barre d'etat) :
  colonnes 1-5 etiquette, 6 suite, 7-72 instruction, 73-80 ignoree }
Function ZoneName(W : LongInt) : String;
Begin
  ZoneName := '';
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Then Exit;
  If OptFree Then ZoneName := 'Libre'
  Else If IsCommentLine(GetLine(W, Wins[W].CY)) Then ZoneName := 'Comm.'
  Else If Wins[W].CX < 5 Then ZoneName := Acc('^Etiq.')
  Else If Wins[W].CX = 5 Then ZoneName := 'Suite'
  Else If Wins[W].CX < ENDC Then ZoneName := 'Instr.'
  Else ZoneName := Acc('Ignor^e');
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
  S := ZoneName(W);
  X := R - 7 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  If (S <> '') And (S[1] = 'I') And (S[2] = 'g') Then TextAt(Hps, X + 4, Y + 4, R, S, CLR_DARKRED, CLR_PALEGRAY)
  Else TextAt(Hps, X + 4, Y + 4, R, S, CLR_DARKBLUE, CLR_PALEGRAY);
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
      TextCenter(Hps, 0, WorkTop, CW, WorkH, Acc('Fichier, Nouveau (Ctrl+N), Ouvrir (Ctrl+O) ou Exemples : un source Fortran 77'),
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

{ titre de la fenetre principale : "Fortran 77 Developer - FICHIER.MOD" }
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
    Else T := T + ' - SANSNOM' + IStr(Wins[W].Untitled) + '.F';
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
{ Fichiers                                                              }
{ ==================================================================== }

{ tabulation -> espaces (convention DEC du Fortran) : dans la zone des
  colonnes 1 a 6 (vide ou etiquette), la tabulation mene a la colonne 7 ;
  suivie d'un chiffre de 1 a 9, ce chiffre est le caractere de suite de la
  colonne 6 ; plus loin, taquets de 3 en 3 depuis la colonne 7 (format
  libre : de 3 en 3 depuis la colonne 1). Cur : le texte avant la
  tabulation ; Nx : le caractere qui la suit }
Function TabFill(Const Cur : String; Nx : Char) : String;
Var R : String; K : LongInt; Zone : Boolean;
Begin
  R := Cur;
  Zone := False;
  If Not OptFree And (Length(R) < STMTC) Then
  Begin
    Zone := True;
    For K := 1 To Length(R) Do
      If (R[K] <> ' ') And Not IsDigit(R[K]) Then Zone := False;
  End;
  If Zone Then
  Begin
    If (Nx >= '1') And (Nx <= '9') Then K := STMTC - 1 Else K := STMTC;
    While Length(R) < K Do R := R + ' ';
  End
  Else If OptFree Or (Length(R) < STMTC) Then
  Begin
    Repeat
      R := R + ' ';
    Until (Length(R) Mod TABSZ = 0) Or (Length(R) >= MAXLEN);
  End
  Else
  Begin
    Repeat
      R := R + ' ';
    Until ((Length(R) - STMTC) Mod TABSZ = 0) Or (Length(R) >= MAXLEN);
  End;
  TabFill := R;
End;

Function ExpandTabs(S : String) : String;
Var R : String; K : LongInt; Nx : Char;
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
      If K < Length(S) Then Nx := S[K + 1] Else Nx := ' ';
      R := TabFill(R, Nx);
    End
    Else If Length(R) < 255 Then R := R + S[K];
  ExpandTabs := R;
End;

{ ==================================================================== }
{ Page 850 et UTF-8 : sources UTF-8 dans l'editeur                     }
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
      PM, comme dans C++ Developer) }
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

{ --- sources UTF-8 dans l'editeur (methode de C++ Developer,
  APPS/CPPDEV.PAS, demande 381) ---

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
  enregistre les fichiers modifies dans leur encodage : F77C lit les
  memes octets qu'avant (un source UTF-8 reste en UTF-8). }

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

{ ligne lue hors de l'editeur (premier commentaire d'un exemple, sortie
  du preprocesseur) : en page 850 si c'est de l'UTF-8 valide avec au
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
  UnOfs, UnLen, UnCol, UnW, UnLoss : Array[0..MAXRU] Of LongInt;

{ analyser la ligne d'origine (A, L) : S, le texte montre (page 850,
  tabulations developpees, MAXLEN caracteres au plus) ; rend le nombre
  d'unites ; la derniere peut etre la "queue" (de largeur nulle) : ce qui
  depasse la colonne MAXLEN ou MAXRU unites, garde tel quel par
  EmitLine ; Loss : caracteres a perte de la ligne }
Var
  RuFree : Boolean;                    { format libre du document analyse (OrgFree) }

Function RawUnits(A, L : LongInt; Utf : Boolean; Var S : String; Var Loss : LongInt) : LongInt;
Var K, N, Ch, Lo, Len, Wd : LongInt; T : String; Nx : Char; Sv : Boolean;
Begin
  S := '';
  Loss := 0;
  N := 0;
  K := 0;
  While K < L Do
  Begin
    If (Length(S) >= MAXLEN) Or (N >= MAXRU - 1) Then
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
      { tabulation comme ExpandTabs (TabFill, convention DEC), dans le
        format du document a son ouverture }
      If K + Len < L Then Nx := Chr(RdB(A + K + Len)) Else Nx := ' ';
      Sv := OptFree;
      OptFree := RuFree;
      T := TabFill(S, Nx);
      OptFree := Sv;
      If Length(T) > MAXLEN Then T := Copy(T, 1, MAXLEN);
      Wd := Length(T) - Length(S);
      S := T;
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
  RuFree := Wins[W].OrgFree;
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
  RuFree := Wins[W].OrgFree;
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
  le fichier ne peut etre lu. Sources UTF-8 : le fichier entier est garde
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
  { tabulations : format (libre ou fixe) de l'ouverture }
  Wins[W].OrgFree := OptFree;
  RuFree := OptFree;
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
  If Not HasExt(N) And Not FileExists(N) Then N := N + '.F';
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
    StatusMsg := Acc('Fen^xtre en lecture seule (aide de Fortran 77 Developer)');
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

{ --- instructions du Fortran : texte de code, unites, etiquettes ---
  CodeOf : la partie instruction de la ligne (format fixe : colonnes 7 a
  72) sans ses commentaires, chaines, etiquette et caractere de suite
  (remplaces par des blancs), sans blancs aux extremites ; '' pour une
  ligne de commentaire ou blanche. St : etat du lexeur au debut de la
  ligne (une ligne de suite peut continuer une chaine). Les tests sur
  les instructions se font sur le texte "comprime" (UpCompress : en
  majuscules et sans blancs, qui n'ont pas de sens en format fixe). }
Function CodeOfSt(S : String; St : LongInt) : String;
Var K, A, B : LongInt; R : String;
Begin
  CodeOfSt := '';
  If IsBlankLine(S) Or IsCommentLine(S) Then Exit;
  Dummy := LexLine(S, St, True);
  If OptFree Then
  Begin
    A := 1; B := Length(S);
  End
  Else
  Begin
    A := STMTC + 1; B := MinI(Length(S), ENDC);
  End;
  R := '';
  For K := A To B Do
    If (Col[K] = C_STR) Or (Col[K] = C_CMT) Or (Col[K] = C_LABEL) Or (Col[K] = C_CONT) Or (Col[K] = C_SEQ) Then
      R := R + ' '
    Else R := R + S[K];
  CodeOfSt := Trim(R);
End;

Function CodeOfStr(S : String) : String;
Begin
  CodeOfStr := CodeOfSt(S, ST_NORMAL);
End;

Function CodeOf(W, L : LongInt) : String;
Begin
  CodeOf := CodeOfSt(GetLine(W, L), StateAt(W, L));
End;

{ en majuscules et sans blancs }
Function UpCompress(Const T : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(T) Do
    If T[K] <> ' ' Then R := R + UpCase(T[K]);
  UpCompress := R;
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
  Else EndsWord := Not IsIdCh(T[N - M]);
End;

{ le texte T commence-t-il par le mot Wd ? }
Function StartsWord(Const T, Wd : String) : Boolean;
Var M : LongInt;
Begin
  M := Length(Wd);
  StartsWord := (Copy(T, 1, M) = Wd) And ((Length(T) = M) Or Not IsIdCh(T[M + 1]));
End;

{ parenthese fermante qui correspond a celle de C[P] (0 : aucune) }
Function MatchParen(Const C : String; P : LongInt) : LongInt;
Var K, D : LongInt;
Begin
  MatchParen := 0;
  D := 0;
  For K := P To Length(C) Do
    If C[K] = '(' Then Inc(D)
    Else If C[K] = ')' Then
    Begin
      Dec(D);
      If D = 0 Then
      Begin
        MatchParen := K;
        Exit;
      End;
    End;
End;

{ "=" hors des parentheses (affectation, DO) ? }
Function HasTopEq(Const C : String) : Boolean;
Var K, D : LongInt;
Begin
  HasTopEq := False;
  D := 0;
  For K := 1 To Length(C) Do
    If C[K] = '(' Then Inc(D)
    Else If C[K] = ')' Then Dec(D)
    Else If (C[K] = '=') And (D = 0) Then
    Begin
      HasTopEq := True;
      Exit;
    End;
End;

{ identificateur en tete de C (lettres, chiffres, _ et $) }
Function IdentHead(Const C : String) : String;
Var K : LongInt;
Begin
  K := 1;
  While (K <= Length(C)) And (IsIdCh(C[K]) Or (C[K] = '$')) Do Inc(K);
  IdentHead := Copy(C, 1, K - 1);
End;

{ type d'une fonction retire : INTEGER*4 FUNCTION F(X) -> FUNCTION F(X) }
Function StripType(Const C : String) : String;
Const NT = 8;
  Tps : Array[1..NT] Of String[16] = ('DOUBLEPRECISION', 'DOUBLECOMPLEX', 'INTEGER', 'REAL', 'COMPLEX',
                                       'LOGICAL', 'CHARACTER', 'BYTE');
Var K, J : LongInt; R : String;
Begin
  StripType := C;
  For K := 1 To NT Do
    If Copy(C, 1, Length(Tps[K])) = Tps[K] Then
    Begin
      R := Copy(C, Length(Tps[K]) + 1, 255);
      If Copy(R, 1, 1) = '*' Then
      Begin
        Delete(R, 1, 1);
        If Copy(R, 1, 1) = '(' Then
        Begin
          J := MatchParen(R, 1);
          If J = 0 Then Exit;
          Delete(R, 1, J);
        End
        Else
          While (R <> '') And IsDigit(R[1]) Do Delete(R, 1, 1);
      End;
      StripType := R;
      Exit;
    End;
End;

{ en-tete d'unite de programme (texte comprime) : UK_PROG, UK_SUB,
  UK_FUNC, UK_BDATA ou 0 ; Name : son nom (majuscules) }
Function UnitHeader(Const C : String; Var Name : String) : LongInt;
Var R : String;
Begin
  UnitHeader := 0;
  Name := '';
  If (C = '') Or HasTopEq(C) Then Exit;
  If (Copy(C, 1, 7) = 'PROGRAM') And (Length(C) > 7) Then
  Begin
    Name := IdentHead(Copy(C, 8, 255));
    If Name <> '' Then UnitHeader := UK_PROG;
    Exit;
  End;
  If Copy(C, 1, 10) = 'SUBROUTINE' Then
  Begin
    Name := IdentHead(Copy(C, 11, 255));
    If Name <> '' Then UnitHeader := UK_SUB;
    Exit;
  End;
  If Copy(C, 1, 9) = 'BLOCKDATA' Then
  Begin
    Name := IdentHead(Copy(C, 10, 255));
    UnitHeader := UK_BDATA;
    Exit;
  End;
  R := StripType(C);
  If (Copy(R, 1, 8) = 'FUNCTION') And (Pos('(', R) > 9) Then
  Begin
    Name := IdentHead(Copy(R, 9, 255));
    If (Name <> '') And (Copy(R, 9 + Length(Name), 1) = '(') Then UnitHeader := UK_FUNC Else Name := '';
  End;
End;

{ fin d'unite : END (ou END PROGRAM X, END SUBROUTINE X...) }
Function IsUnitEnd(Const C : String) : Boolean;
Begin
  IsUnitEnd := (C = 'END') Or (Copy(C, 1, 10) = 'ENDPROGRAM') Or (Copy(C, 1, 13) = 'ENDSUBROUTINE') Or
               (Copy(C, 1, 11) = 'ENDFUNCTION') Or (Copy(C, 1, 12) = 'ENDBLOCKDATA');
End;

{ IF (...) THEN (bloc) ? }
Function IsBlockIf(Const C : String) : Boolean;
Var P : LongInt;
Begin
  IsBlockIf := False;
  If Copy(C, 1, 3) <> 'IF(' Then Exit;
  P := MatchParen(C, 3);
  IsBlockIf := (P > 0) And (Copy(C, P + 1, 255) = 'THEN');
End;

{ ELSE IF (...) THEN ? }
Function IsElseIf(Const C : String) : Boolean;
Var P : LongInt;
Begin
  IsElseIf := False;
  If Copy(C, 1, 7) <> 'ELSEIF(' Then Exit;
  P := MatchParen(C, 7);
  IsElseIf := (P > 0) And (Copy(C, P + 1, 255) = 'THEN');
End;

{ instruction DO (DO 10 I = 1, N ; DO I = 1, N ; DO WHILE (...) ; DO 10
  WHILE (...)) ? Lbl : l'etiquette de fin ('' : bloc DO ... END DO) ;
  "DO10I = 1.10" (affectation) n'en est pas une }
Function DoLabel(Const C : String; Var Lbl : String) : Boolean;
Var R, Id : String; K, D, V, E : LongInt;
Begin
  DoLabel := False;
  Lbl := '';
  If Copy(C, 1, 2) <> 'DO' Then Exit;
  R := Copy(C, 3, 255);
  K := 1;
  While (K <= Length(R)) And IsDigit(R[K]) Do Inc(K);
  If K > 1 Then
  Begin
    Val(Copy(R, 1, K - 1), V, E);
    Lbl := IStr(V);
    Delete(R, 1, K - 1);
    If Copy(R, 1, 1) = ',' Then Delete(R, 1, 1);
  End;
  If Copy(R, 1, 6) = 'WHILE(' Then
  Begin
    DoLabel := MatchParen(R, 6) = Length(R);
    Exit;
  End;
  Id := IdentHead(R);
  If (Id = '') Or Not IsLetter(Id[1]) Or (Copy(R, Length(Id) + 1, 1) <> '=') Then Exit;
  D := 0;
  For K := Length(Id) + 2 To Length(R) Do
    If R[K] = '(' Then Inc(D)
    Else If R[K] = ')' Then Dec(D)
    Else If (R[K] = ',') And (D = 0) Then
    Begin
      DoLabel := True;
      Exit;
    End;
  Lbl := '';
End;

{ une instruction (texte comprime) ouvre-t-elle un bloc ? (les suivantes
  prennent un niveau de plus) }
Function StmtOpens(Const C : String) : Boolean;
Var L : String;
Begin
  StmtOpens := IsBlockIf(C) Or IsElseIf(C) Or (C = 'ELSE') Or DoLabel(C, L);
End;

{ etiquette de la ligne (colonnes 1 a 5 ; format libre : nombre en
  tete), sans zeros de tete ; '' : aucune }
Function LabelOf(Const S : String) : String;
Var T : String; K, V, E : LongInt;
Begin
  LabelOf := '';
  If IsBlankLine(S) Or IsCommentLine(S) Then Exit;
  If OptFree Then
  Begin
    T := Trim(S);
    K := 1;
    While (K <= Length(T)) And IsDigit(T[K]) Do Inc(K);
    If (K = 1) Or ((K <= Length(T)) And (T[K] <> ' ')) Then Exit;
    T := Copy(T, 1, K - 1);
  End
  Else
  Begin
    If IsContLine(S) Then Exit;
    T := Trim(Copy(S, 1, 5));
    If T = '' Then Exit;
    For K := 1 To Length(T) Do
      If Not IsDigit(T[K]) Then Exit;
  End;
  Val(T, V, E);
  If (E = 0) And (V > 0) Then LabelOf := IStr(V);
End;

{ retrait de l'instruction de la ligne (format fixe : blancs apres la
  colonne 6) }
Function StmtIndentOf(Const S : String) : LongInt;
Var K : LongInt;
Begin
  If OptFree Then
  Begin
    K := IndentOf(S);
    If LabelOf(S) <> '' Then
    Begin
      While (K < Length(S)) And IsDigit(S[K + 1]) Do Inc(K);
      While (K < Length(S)) And (S[K + 1] = ' ') Do Inc(K);
    End;
    StmtIndentOf := K;
    Exit;
  End;
  K := STMTC;
  While (K < Length(S)) And (S[K + 1] = ' ') Do Inc(K);
  If K >= Length(S) Then StmtIndentOf := 0 Else StmtIndentOf := K - STMTC;
End;

{ la ligne S avec l'instruction au retrait N (etiquette et colonne 6
  gardees) }
Function SetStmtIndent(Const S : String; N : LongInt) : String;
Var K : LongInt; Lb, R : String;
Begin
  If N < 0 Then N := 0;
  If OptFree Then
  Begin
    Lb := LabelOf(S);
    R := Trim(S);
    If Lb <> '' Then
    Begin
      K := 1;
      While (K <= Length(R)) And IsDigit(R[K]) Do Inc(K);
      Lb := Copy(R, 1, K - 1);
      R := Trim(Copy(R, K, 255));
      SetStmtIndent := Lb + Spaces(MaxI(1, N - Length(Lb))) + R;
    End
    Else SetStmtIndent := Spaces(N) + R;
    Exit;
  End;
  R := Trim(Copy(S, STMTC + 1, 255));
  SetStmtIndent := TrimR(Copy(PadTo(S, STMTC), 1, STMTC) + Spaces(N) + R);
  If R = '' Then SetStmtIndent := Copy(PadTo(S, STMTC), 1, STMTC) + Spaces(N);
End;

{ ligne de code (ni blanche, ni commentaire) ? }
Function IsCodeLine(W, K : LongInt) : Boolean;
Var S : String;
Begin
  S := GetLine(W, K);
  IsCodeLine := Not IsBlankLine(S) And Not IsCommentLine(S);
End;

{ format libre : la ligne K finit-elle par "&" (suite) ? }
Function EndsAmp(W, K : LongInt) : Boolean;
Begin
  EndsAmp := OptFree And (K >= 0) And (K < Wins[W].NLines) And ((StateAt(W, K + 1) And ST_AMP) <> 0);
End;

{ ligne de code qui precede L (-1 : aucune) }
Function PrevCodeLine(W, L : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  PrevCodeLine := -1;
  K := L - 1;
  N := 0;
  While (K >= 0) And (N < 500) Do
  Begin
    If IsCodeLine(W, K) Then
    Begin
      PrevCodeLine := K;
      Exit;
    End;
    Dec(K);
    Inc(N);
  End;
End;

{ ligne initiale de l'instruction qui contient la ligne de code L (lignes
  de suite et commentaires intermediaires remontes) }
Function StmtStart(W, L : LongInt) : LongInt;
Var K, P, N : LongInt;
Begin
  K := L;
  N := 0;
  While (K > 0) And (N < 200) Do
  Begin
    If OptFree Then
    Begin
      P := PrevCodeLine(W, K);
      If (P < 0) Or Not EndsAmp(W, P) Then Break;
      K := P;
    End
    Else
    Begin
      If Not IsContLine(GetLine(W, K)) Then Break;
      P := PrevCodeLine(W, K);
      If P < 0 Then Break;
      K := P;
    End;
    Inc(N);
  End;
  StmtStart := K;
End;

{ ligne initiale de l'instruction qui precede la ligne L (-1 : aucune) }
Function PrevStmt(W, L : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := PrevCodeLine(W, L);
  If K >= 0 Then K := StmtStart(W, K);
  PrevStmt := K;
End;

{ texte comprime de toute l'instruction qui commence a la ligne L
  (lignes de suite comprises, 255 caracteres au plus) }
Function StmtCode(W, L : LongInt) : String;
Var R, T : String; K, N : LongInt;
Begin
  R := UpCompress(CodeOf(W, L));
  K := L + 1;
  N := 0;
  If OptFree Then
  Begin
    While EndsAmp(W, L) And (N < 40) Do
    Begin
      K := L + 1;
      While (K < Wins[W].NLines) And Not IsCodeLine(W, K) Do Inc(K);
      If K >= Wins[W].NLines Then Break;
      R := Copy(R + UpCompress(CodeOf(W, K)), 1, 255);
      L := K;
      Inc(N);
    End;
  End
  Else
    While (K < Wins[W].NLines) And (N < 60) Do
    Begin
      T := GetLine(W, K);
      If IsContLine(T) Then R := Copy(R + UpCompress(CodeOf(W, K)), 1, 255)
      Else If Not (IsBlankLine(T) Or IsCommentLine(T)) Then Break;
      Inc(K);
      Inc(N);
    End;
  StmtCode := R;
End;

{ retrait de l'instruction de la ligne L }
Function LineIndent(W, L : LongInt) : LongInt;
Begin
  LineIndent := StmtIndentOf(GetLine(W, L));
End;

{ DO etiquete qui se termine a l'etiquette Lbl, avant la ligne L dans la
  meme unite : retrait du plus exterieur (plusieurs DO peuvent partager
  la meme etiquette de fin) ; -1 : aucun }
Function DoLabelIndent(W, L : LongInt; Const Lbl : String) : LongInt;
Var K, N : LongInt; C, X, Nm : String;
Begin
  DoLabelIndent := -1;
  If Lbl = '' Then Exit;
  K := L - 1;
  N := 0;
  While (K >= 0) And (N < 3000) Do
  Begin
    If IsCodeLine(W, K) And ((OptFree And Not EndsAmp(W, PrevCodeLine(W, K))) Or
                             (Not OptFree And Not IsContLine(GetLine(W, K)))) Then
    Begin
      C := StmtCode(W, K);
      If (UnitHeader(C, Nm) > 0) Or IsUnitEnd(C) Then Exit;
      If DoLabel(C, X) And (X = Lbl) Then DoLabelIndent := LineIndent(W, K);
    End;
    Dec(K);
    Inc(N);
  End;
End;

{ retrait du IF (...) THEN (ou ELSE, ELSE IF) qui ouvre le bloc que la
  ligne L ferme (END IF, ELSE, ELSE IF) ; -1 : aucun }
Function MatchIfIndent(W, L : LongInt) : LongInt;
Var K, N, D : LongInt; C, Nm : String;
Begin
  MatchIfIndent := -1;
  K := PrevStmt(W, L);
  N := 0; D := 0;
  While (K >= 0) And (N < 2000) Do
  Begin
    C := StmtCode(W, K);
    If (UnitHeader(C, Nm) > 0) Or IsUnitEnd(C) Then Exit;
    If C = 'ENDIF' Then Inc(D)
    Else If IsBlockIf(C) Then
    Begin
      If D = 0 Then
      Begin
        MatchIfIndent := LineIndent(W, K);
        Exit;
      End;
      Dec(D);
    End
    Else If ((C = 'ELSE') Or IsElseIf(C)) And (D = 0) Then
    Begin
      MatchIfIndent := LineIndent(W, K);
      Exit;
    End;
    K := PrevStmt(W, K);
    Inc(N);
  End;
End;

{ retrait du DO (sans etiquette) que la ligne L (END DO) ferme }
Function MatchDoIndent(W, L : LongInt) : LongInt;
Var K, N, D : LongInt; C, X, Nm : String;
Begin
  MatchDoIndent := -1;
  K := PrevStmt(W, L);
  N := 0; D := 0;
  While (K >= 0) And (N < 2000) Do
  Begin
    C := StmtCode(W, K);
    If (UnitHeader(C, Nm) > 0) Or IsUnitEnd(C) Then Exit;
    If (C = 'ENDDO') Or (C = 'ENDWHILE') Then Inc(D)
    Else If DoLabel(C, X) And (X = '') Then
    Begin
      If D = 0 Then
      Begin
        MatchDoIndent := LineIndent(W, K);
        Exit;
      End;
      Dec(D);
    End;
    K := PrevStmt(W, K);
    Inc(N);
  End;
End;

{ retrait d'une instruction qui suit l'instruction de la ligne P :
  apres un en-tete d'unite ou END : 0 (colonne 7) ; apres l'instruction
  etiquetee qui termine une boucle DO : le retrait de ce DO ; un niveau de
  plus apres IF THEN, ELSE, DO }
Function AfterIndent(W, P : LongInt) : LongInt;
Var C, Lb, Nm : String; I, X : LongInt;
Begin
  AfterIndent := 0;
  If P < 0 Then Exit;
  C := StmtCode(W, P);
  If (UnitHeader(C, Nm) > 0) Or IsUnitEnd(C) Then Exit;
  I := LineIndent(W, P);
  Lb := LabelOf(GetLine(W, P));
  If Lb <> '' Then
  Begin
    X := DoLabelIndent(W, P, Lb);
    If X >= 0 Then I := X;
  End;
  If StmtOpens(C) Then I := I + TABSZ;
  AfterIndent := I;
End;

{ retrait voulu pour l'instruction de la ligne L (Closer : elle ferme un
  bloc ou une unite : END IF, ELSE, END DO, 10 CONTINUE, END, en-tete) ;
  -1 : rien a dire (commentaire, ligne de suite) }
Function WantIndent(W, L : LongInt; Var Closer : Boolean) : LongInt;
Var I, X : LongInt; T, Lb, Nm : String; S : String;
Begin
  WantIndent := -1;
  Closer := False;
  S := GetLine(W, L);
  If Not IsCodeLine(W, L) Or IsContLine(S) Then Exit;
  If OptFree And EndsAmp(W, PrevCodeLine(W, L)) Then Exit;
  I := AfterIndent(W, PrevStmt(W, L));
  T := UpCompress(CodeOf(W, L));
  X := -1;
  If (UnitHeader(T, Nm) > 0) Or IsUnitEnd(T) Then X := 0
  Else If (T = 'ENDIF') Or (T = 'ELSE') Or (Copy(T, 1, 7) = 'ELSEIF(') Then X := MatchIfIndent(W, L)
  Else If (T = 'ENDDO') Or (T = 'ENDWHILE') Then X := MatchDoIndent(W, L)
  Else
  Begin
    Lb := LabelOf(S);
    If (Lb <> '') And (T = 'CONTINUE') Then X := DoLabelIndent(W, L, Lb);
  End;
  If X >= 0 Then
  Begin
    Closer := True;
    I := X;
  End;
  WantIndent := I;
End;

{ ramener l'instruction de la ligne L au retrait voulu si elle ferme un
  bloc et qu'elle est plus a droite ; le curseur suit }
Procedure ReindentCloser(W, L : LongInt);
Var S, T : String; Ind, Want, D : LongInt; Cl : Boolean;
Begin
  Want := WantIndent(W, L, Cl);
  If Not Cl Or (Want < 0) Then Exit;
  S := GetLine(W, L);
  Ind := StmtIndentOf(S);
  If Want >= Ind Then Exit;
  T := SetStmtIndent(S, Want);
  D := Ind - Want;
  SetLine(W, L, T);
  If L = Wins[W].CY Then Wins[W].CX := MaxI(0, Wins[W].CX - D);
End;

{ la lettre tapee en (CX) est-elle dans du code (hors chaine, commentaire,
  colonnes 73 et plus) ? }
Function InCodeAt(W, L, C : LongInt) : Boolean;
Var S : String;
Begin
  S := GetLine(W, L);
  InCodeAt := False;
  If (C < 1) Or (C > Length(S)) Then Exit;
  Dummy := LexLine(S, StateAt(W, L), True);
  InCodeAt := (Col[C] <> C_STR) And (Col[C] <> C_CMT) And (Col[C] <> C_SEQ) And (Col[C] <> C_CONT);
End;

{ frappe d'un caractere ; majuscules automatiques (OptUpper) dans le
  code ; END IF, ELSE et END DO acheves seuls sur leur ligne reviennent
  aussitot au retrait du bloc qu'ils ferment (comme le fait Entree) }
Procedure TypeChar(W : LongInt; C : Char);
Var S, T : String;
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
  If OptUpper And (C >= 'a') And (C <= 'z') Then
    If InCodeAt(W, Wins[W].CY, Wins[W].CX) Then
    Begin
      S[Wins[W].CX] := UpCase(C);
      SetLine(W, Wins[W].CY, S);
    End;
  If IsLetter(C) And (Wins[W].CX = Length(TrimR(S))) Then
  Begin
    T := UpCompress(CodeOf(W, Wins[W].CY));
    If (T = 'ENDIF') Or (T = 'ELSE') Or (T = 'ENDDO') Then ReindentCloser(W, Wins[W].CY);
  End;
  ShowCursor(W);
End;

{ format fixe : une etiquette tapee dans la zone de l'instruction
  ("         10 CONTINUE") va dans les colonnes 1 a 5, calee a droite
  ("   10    CONTINUE") ; l'instruction garde son retrait (une
  instruction ne commence jamais par un chiffre) }
Function FixTypedLabel(W, L : LongInt) : Boolean;
Var S, T, Lb : String; K, J, Ind : LongInt;
Begin
  FixTypedLabel := False;
  If OptFree Then Exit;
  S := GetLine(W, L);
  If (Length(S) <= STMTC) Or (Trim(Copy(S, 1, STMTC)) <> '') Then Exit;
  K := STMTC + 1;
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  J := K;
  While (J <= Length(S)) And IsDigit(S[J]) Do Inc(J);
  If (J = K) Or (J - K > 5) Or (J > Length(S)) Or (S[J] <> ' ') Then Exit;
  Lb := Copy(S, K, J - K);
  While (J <= Length(S)) And (S[J] = ' ') Do Inc(J);
  If (J > Length(S)) Or Not IsLetter(S[J]) Then Exit;
  Ind := K - STMTC - 1;
  T := Copy(Spaces(5), 1, 5 - Length(Lb)) + Lb + ' ' + Spaces(Ind) + Copy(S, J, 255);
  SetLine(W, L, T);
  If L = Wins[W].CY Then Wins[W].CX := MaxI(0, Wins[W].CX - (Length(S) - Length(T)));
  FixTypedLabel := True;
End;

{ Entree : l'instruction courante qui ferme un bloc (END IF, ELSE, END
  DO, 10 CONTINUE, END) revient au retrait voulu ; puis la ligne est
  coupee et la nouvelle ligne prend le retrait de l'instruction suivante
  (format fixe : apres la colonne 6) ; le curseur avant le premier
  caractere : une ligne vide est inseree au-dessus (les colonnes de la
  ligne ne bougent pas) }
Procedure NewLine(W : LongInt);
Var S, Before, After : String; K, I, P : LongInt;
Begin
  If DeleteSel(W) Then ;
  S := GetLine(W, Wins[W].CY);
  If (Trim(Copy(S, 1, Wins[W].CX)) = '') And (Trim(S) <> '') Then
  Begin
    If Not DocIns(W, Wins[W].CY, '') Then Exit;
    Inc(Wins[W].CY);
    ShowCursor(W);
    Exit;
  End;
  If Trim(Copy(S, Wins[W].CX + 1, 255)) = '' Then
  Begin
    If FixTypedLabel(W, Wins[W].CY) Then ;
    ReindentCloser(W, Wins[W].CY);
    S := GetLine(W, Wins[W].CY);
  End;
  Before := TrimR(Copy(S, 1, Wins[W].CX));
  After := Trim(Copy(S, Wins[W].CX + 1, 255));
  SetLine(W, Wins[W].CY, Before);
  { retrait de l'instruction suivante }
  If IsCodeLine(W, Wins[W].CY) Then P := StmtStart(W, Wins[W].CY) Else P := PrevStmt(W, Wins[W].CY);
  K := AfterIndent(W, P);
  If Not OptFree Then K := K + STMTC;
  I := Wins[W].CY + 1;
  If Not DocIns(W, I, Spaces(K) + After) Then
  Begin
    SetLine(W, Wins[W].CY, S);
    Exit;
  End;
  Inc(Wins[W].CY);
  Wins[W].CX := K;
  ShowCursor(W);
End;

{ Retour arriere : dans le retrait, revient au taquet precedent (format
  fixe : colonne 7 puis colonne 1) }
Procedure BackSpace(W : LongInt);
Var S, P : String; N : LongInt;
Begin
  If DeleteSel(W) Then Exit;
  If Wins[W].CX > 0 Then
  Begin
    S := GetLine(W, Wins[W].CY);
    N := 0;
    If (Wins[W].CX <= Length(S)) And (Trim(Copy(S, 1, Wins[W].CX)) = '') Then
    Begin
      If OptFree Then
      Begin
        If Wins[W].CX >= TABSZ Then N := ((Wins[W].CX - 1) Mod TABSZ) + 1;
      End
      Else If Wins[W].CX > STMTC Then N := ((Wins[W].CX - STMTC - 1) Mod TABSZ) + 1
      Else If Wins[W].CX = STMTC Then N := STMTC;
    End
    Else If Not OptFree And (Wins[W].CX > STMTC) And (Wins[W].CX <= Length(S)) And
            (Trim(Copy(S, STMTC + 1, Wins[W].CX - STMTC)) = '') And (Wins[W].CX - STMTC >= TABSZ) Then
      { retrait de l'instruction d'une ligne etiquetee }
      N := ((Wins[W].CX - STMTC - 1) Mod TABSZ) + 1;
    If N > 0 Then
    Begin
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

{ Tab : format fixe, colonne 7 puis de 3 en 3 ; format libre, de 3 en 3 }
Procedure TabKey(W : LongInt);
Var N : LongInt;
Begin
  If OptFree Then N := TABSZ - (Wins[W].CX Mod TABSZ)
  Else If Wins[W].CX < STMTC Then N := STMTC - Wins[W].CX
  Else N := TABSZ - ((Wins[W].CX - STMTC) Mod TABSZ);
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

{ indenter (D > 0) ou desindenter (D < 0) les lignes selectionnees ;
  format fixe : seule la partie instruction (apres la colonne 6) bouge,
  les lignes de commentaire ne bougent pas }
Procedure IndentBlock(W, D : LongInt);
Var L1, L2, K, N : LongInt; S : String;
Begin
  SelLines(W, L1, L2);
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If OptFree Then
    Begin
      If D > 0 Then
      Begin
        If (S <> '') And (Length(S) + TABSZ <= MAXLEN) Then SetLine(W, K, Spaces(TABSZ) + S);
      End
      Else
      Begin
        N := MinI(TABSZ, IndentOf(S));
        If N > 0 Then SetLine(W, K, Copy(S, N + 1, 255));
      End;
    End
    Else If Not IsBlankLine(S) And Not IsCommentLine(S) And (Length(S) > STMTC) Then
    Begin
      If D > 0 Then
      Begin
        If Length(S) + TABSZ <= MAXLEN Then SetLine(W, K, Copy(S, 1, STMTC) + Spaces(TABSZ) + Copy(S, STMTC + 1, 255));
      End
      Else
      Begin
        N := 0;
        While (N < TABSZ) And (STMTC + N < Length(S)) And (S[STMTC + N + 1] = ' ') Do Inc(N);
        If N > 0 Then SetLine(W, K, Copy(S, 1, STMTC) + Copy(S, STMTC + N + 1, 255));
      End;
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2)
  Else If D > 0 Then Wins[W].CX := Wins[W].CX + TABSZ
  Else Wins[W].CX := MaxI(0, Wins[W].CX - TABSZ);
  ClampCursor(W);
End;

{ commenter ou decommenter les lignes selectionnees : format fixe, un
  "C" en colonne 1 devant chaque ligne non vide (le texte se decale d'une
  colonne et reprend sa place quand on decommente) ; decommenter retire
  le C, c, * ou ! de la colonne 1. Format libre : "! " au retrait le plus
  petit des lignes non vides ; decommenter retire le premier "!" }
Procedure CommentBlock(W : LongInt; On : Boolean);
Var L1, L2, K, M, P : LongInt; S, T : String;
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
    If S = '' Then Continue;
    If Not OptFree Then
    Begin
      If On Then
      Begin
        If Length(S) < MAXLEN Then SetLine(W, K, 'C' + S);
      End
      Else If (S[1] = 'C') Or (S[1] = 'c') Or (S[1] = '*') Or (S[1] = '!') Then SetLine(W, K, Copy(S, 2, 255));
    End
    Else If On Then
    Begin
      If Length(S) + 2 <= MAXLEN Then SetLine(W, K, Copy(PadTo(S, M), 1, M) + '! ' + Copy(S, M + 1, 255));
    End
    Else
    Begin
      P := IndentOf(S);
      T := Copy(S, P + 1, 255);
      If Copy(T, 1, 1) = '!' Then
      Begin
        Delete(T, 1, 1);
        If Copy(T, 1, 1) = ' ' Then Delete(T, 1, 1);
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
  OkCh := IsIdCh(C) Or (Path And ((C = '.') Or (C = '\') Or (C = ':') Or (C = '-')));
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
    Else If C = 9 Then Cur := TabFill(Cur, Chr(RdB(A + 1)))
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
{ Fenetre Messages et diagnostics de F77C                               }
{ ==================================================================== }

Var DiagDir : String;                  { repertoire courant de F77C (chemins relatifs) }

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

{ Analyse d'une ligne de la sortie de F77C (contrat) :
    CHEMIN(ligne,col): erreur: message
    CHEMIN(ligne,col): avertissement: message
    F77C: erreur: message              (sans position)
    F77LIB(ligne,col): erreur: message      (bibliotheque integree)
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
  Else If (UpStr(Head) <> 'F77C') And (UpStr(Head) <> 'F77C.EXE') Then Fi := Head;
  ParseDiag := Kind;
End;

{ ajouter une ligne de F77C a la fenetre Messages (chemins abreges en
  NOM.F) ; rend le genre }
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
    If UpStr(Fi) = 'F77LIB' Then
    Begin
      { bibliotheque integree a F77C : pas de fichier a ouvrir }
      If Ln > 0 Then T := 'F77LIB(' + IStr(Ln) + ',' + IStr(Cl) + '): ' + T + ': ' + Tx
      Else T := 'F77LIB: ' + T + ': ' + Tx;
      MsgAdd(T, Kind, -1, -1, 0);
      Exit;
    End;
    { chemin relatif (F77C sans /FULLPATHS) : relatif au repertoire de F77C }
    If (Fi <> '') And (Pos(':', Fi) = 0) And (Fi[1] <> '\') Then Fi := DiagDir + Fi;
    If Fi <> '' Then F := AddMsgFile(FullPath(Fi));
    If Fi = '' Then T := 'F77C: ' + T + ': ' + Tx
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
{ Reglages (F77DEV.INI) et fichiers recents                              }
{ ==================================================================== }

Var
  WinPosX, WinPosY, WinPosW, WinPosH : LongInt;   { position enregistree de la fenetre }
  F77cFixed : String;                              { chemin de F77C choisi dans les Options }
  OptNoWarn, OptNoChecks : Boolean;                { /NOWARN, /NOCHECKS }
  OptStack : LongInt;                              { /STACK:octets (0 : valeur de F77C) }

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
    IniPath := WorkDir + 'F77DEV.INI';
    Assign(F, IniPath);
    {$I-} Rewrite(F); {$I+}
    If IOResult <> 0 Then Exit;
  End;
  WriteLn(F, '; Fortran 77 Developer - reglages');
  WriteLn(F, 'Cible=', TargetOpt(Target));
  WriteLn(F, 'Inclure=', OptInc);
  WriteLn(F, 'LimiteErreurs=', OptErrLim);
  WriteLn(F, 'Sortie=', OptOut);
  WriteLn(F, 'Autres=', OptExtra);
  WriteLn(F, 'Pause=', BoolStr(OptPause));
  WriteLn(F, 'Parametres=', RunParams);
  WriteLn(F, 'F77C=', F77cFixed);
  WriteLn(F, 'FormatLibre=', BoolStr(OptFree));
  WriteLn(F, 'Majuscules=', BoolStr(OptUpper));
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
  IniPath := ExeDir + 'F77DEV.INI';
  If Not FileExists(IniPath) And FileExists(WorkDir + 'F77DEV.INI') Then IniPath := WorkDir + 'F77DEV.INI';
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
    Else If Key = 'F77C' Then F77cFixed := V
    Else If Key = 'FORMATLIBRE' Then OptFree := N <> 0
    Else If Key = 'MAJUSCULES' Then OptUpper := N <> 0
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
{ Projet (.F7P)                                                         }
{ ==================================================================== }
{ Fichier texte :
    ; Fortran 77 Developer - projet
    Cible=OS2
    Sortie=BONJOUR.EXE
    Principal=STATS.F
    Fichier=STATS.F
    Fichier=OUTILS.F
    Fichier=CONST.INC
  Les chemins sont relatifs au repertoire du projet ; Principal (le
  programme principal, que F77C compile avec les fichiers de
  sous-programmes du projet) est facultatif : sans lui, le premier
  fichier du projet qui contient un programme principal. }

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
  WriteLn(F, '; Fortran 77 Developer - projet');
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
{ Compilation (F77C.EXE en asynchrone) et execution                     }
{ ==================================================================== }

Var
  RunKind : LongInt;                   { travail de F77C en cours (RK_*) }
  CompPid, CompT0, CompKillT : LongInt;
  CompCancel, CompKilled, PendRun : Boolean;
  CompOutN : String;                   { sortie standard de F77C (F77DEVOU.TXT) }
  CompOutF : File;
  CompFiles : Array[1..MAXPF] Of String;
  CompN : LongInt;
  CompDir : String;                    { repertoire courant de F77C (source principal) }
  CompExe : String;
  CompNote : String;                   { remarque de l'EDI sur la compilation (corps choisi...) }
  { derniere compilation }
  LastOk, LastDone : Boolean;
  LastKind, LastCode, LastErrs, LastWarns, LastTime, LastSeq, LastTarget, LastLines, LastSize : LongInt;
  LastExe, LastSig, LastCmd, LastBilan : String;
  CompSig : String;

{ --- ligne de commande de F77C : ArgBuf = "programme#0arguments#0#0" ;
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

{ --- unites de programme d'un source Fortran ---
  UnitScan (document) et FileUnitScan (fichier sur le disque) remplissent
  UnN, UnKind, UnName, UnLine : chaque en-tete PROGRAM, SUBROUTINE,
  FUNCTION ou BLOCK DATA, et le programme principal sans PROGRAM (une
  instruction hors de toute unite, au debut ou apres un END). Seules les
  lignes initiales des instructions sont lues (un en-tete ne se coupe
  qu'apres son nom). }
Const MAXUN = 64;
Var
  UnN : LongInt;
  UnKind, UnLine : Array[1..MAXUN] Of LongInt;
  UnName : Array[1..MAXUN] Of String[40];
  UnIn : Boolean;
  MovedDirs : String;                  { repertoires d'origine des sources deplaces (CD-ROM) }

Procedure UnBegin;
Begin
  UnN := 0;
  UnIn := False;
End;

{ une ligne initiale d'instruction (texte comprime C) a la ligne L }
Procedure UnStmt(Const C : String; L : LongInt);
Var K : LongInt; Nm : String;
Begin
  If C = '' Then Exit;
  K := UnitHeader(C, Nm);
  If K = 0 Then
  Begin
    If IsUnitEnd(C) Then
    Begin
      UnIn := False;
      Exit;
    End;
    If UnIn Then Exit;
    K := UK_MAIN;
    Nm := '(principal)';
  End;
  UnIn := True;
  If UnN >= MAXUN Then Exit;
  Inc(UnN);
  UnKind[UnN] := K;
  UnName[UnN] := Copy(Nm, 1, 40);
  UnLine[UnN] := L;
End;

{ ligne initiale d'instruction (ni commentaire, ni blanche, ni suite) ? }
Function IsInitial(Const S : String; St : LongInt) : Boolean;
Begin
  IsInitial := Not IsBlankLine(S) And Not IsCommentLine(S) And Not IsContLine(S) And
               Not (OptFree And ((St And ST_AMP) <> 0));
End;

Procedure UnitScan(W : LongInt);
Var K, St : LongInt; S : String;
Begin
  UnBegin;
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Then Exit;
  St := ST_NORMAL;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    If IsInitial(S, St) Then UnStmt(UpCompress(CodeOfSt(S, St)), K);
    St := LexLine(S, St, False);
  End;
End;

{ Faux si le fichier ne peut pas etre lu }
Function FileUnitScan(N : String) : Boolean;
Var K, St : LongInt; S : String;
Begin
  UnBegin;
  FileUnitScan := False;
  If Not ROpen(N) Then Exit;
  St := ST_NORMAL;
  K := 0;
  While (K < 20000) And RLine(S) Do
  Begin
    S := ExpandTabs(S);
    If IsInitial(S, St) Then UnStmt(UpCompress(CodeOfSt(S, St)), K);
    St := LexLine(S, St, False);
    Inc(K);
  End;
  RClose;
  FileUnitScan := True;
End;

{ genre du fichier d'apres ses unites : programme principal (PROGRAM ou
  instructions hors unite), sous-programmes seulement, rien }
Function KindOfUnits : LongInt;
Var K : LongInt;
Begin
  If UnN = 0 Then
  Begin
    KindOfUnits := MD_NONE;
    Exit;
  End;
  KindOfUnits := MD_SUBS;
  For K := 1 To UnN Do
    If (UnKind[K] = UK_MAIN) Or (UnKind[K] = UK_PROG) Then KindOfUnits := MD_PROGRAM;
End;

{ fichier Fortran : source (.F, .FOR, .F77, .FTN) ou fichier INCLUDE
  (.INC) }
Function IsF77Src(N : String) : Boolean;
Var E : String;
Begin
  E := ExtOf(N);
  IsF77Src := (E = '.F') Or (E = '.FOR') Or (E = '.F77') Or (E = '.FTN');
End;

Function IsF77File(N : String) : Boolean;
Begin
  IsF77File := IsF77Src(N) Or (ExtOf(N) = '.INC');
End;

{ genre du source du document W (MD_INC pour un .INC) }
Function DocModKind(W : LongInt) : LongInt;
Begin
  DocModKind := MD_NONE;
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Then Exit;
  If (Wins[W].FileName <> '') And (ExtOf(Wins[W].FileName) = '.INC') Then
  Begin
    DocModKind := MD_INC;
    Exit;
  End;
  UnitScan(W);
  DocModKind := KindOfUnits;
End;

{ genre du fichier N : document ouvert, sinon lecture du fichier }
Function ModKindOf(N : String) : LongInt;
Var W : LongInt;
Begin
  W := FindDoc(N);
  If W >= 0 Then
  Begin
    ModKindOf := DocModKind(W);
    Exit;
  End;
  If ExtOf(N) = '.INC' Then
  Begin
    ModKindOf := MD_INC;
    Exit;
  End;
  If FileUnitScan(N) Then ModKindOf := KindOfUnits Else ModKindOf := MD_NONE;
End;

Function KindWord(K : LongInt) : String;
Begin
  Case K Of
    MD_PROGRAM : KindWord := 'programme principal';
    MD_SUBS : KindWord := 'fichier de sous-programmes';
    MD_INC : KindWord := 'fichier INCLUDE';
  Else
    KindWord := 'fichier';
  End;
End;

Function UnitKindName(K : LongInt) : String;
Begin
  Case K Of
    UK_MAIN : UnitKindName := 'PROGRAMME PRINCIPAL';
    UK_PROG : UnitKindName := 'PROGRAM';
    UK_SUB : UnitKindName := 'SUBROUTINE';
    UK_FUNC : UnitKindName := 'FUNCTION';
    UK_BDATA : UnitKindName := 'BLOCK DATA';
  Else
    UnitKindName := '?';
  End;
End;

{ repertoires des fichiers INCLUDE (/I:) : ceux des Options, puis ceux
  des fichiers Fortran ouverts qui ne sont pas dans le repertoire du
  source compile ; separes par des points-virgules }
{ repertoire sans "\" final (sauf la racine "C:\") : F77C recoit
  /I:"C:\LIB;D:\MES INCLUDE" ; un "\" devant le guillemet fermant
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
  D := Trim(OptInc) + ';' + MovedDirs;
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
       IsF77File(Wins[J].FileName) Then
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

{ options de F77C tirees des reglages (contrat) ; Syntax : /SYNTAX
  (pas de /O:) ; les sources sont ajoutes ensuite }
Procedure BuildF77cArgs(Syntax : Boolean; OutN : String);
Var T : String;
Begin
  ArgAdd('/NOLOGO');
  ArgAdd('/PRG');
  ArgAdd('/FULLPATHS');
  ArgAdd('/ERRLIMIT:' + IStr(OptErrLim));
  ArgAdd('/T:' + TargetOpt(Target));
  If OptFree Then ArgAdd('/FREE');
  If Syntax Then ArgAdd('/SYNTAX') Else ArgAdd('/O:' + QuoteArg(OutN));
  If OptNoWarn Then ArgAdd('/NOWARN');
  If OptNoChecks Then ArgAdd('/NOCHECKS');
  If (OptStack > 0) And Not Syntax Then ArgAdd('/STACK:' + IStr(OptStack));
  { repertoires des fichiers INCLUDE (/I:), separes par des points-virgules }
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

{ chemin de F77C.EXE : choisi dans les Options, sinon a cote de l'EDI,
  sinon C:\F77C.EXE, sinon dans un repertoire du PATH }
Function FindF77c : String;
Var P, D : String; K : LongInt;
Begin
  FindF77c := '';
  If (F77cFixed <> '') And FileExists(F77cFixed) Then FindF77c := F77cFixed
  Else If FileExists(ExeDir + 'F77C.EXE') Then FindF77c := ExeDir + 'F77C.EXE'
  Else If FileExists('C:\F77C.EXE') Then FindF77c := 'C:\F77C.EXE'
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
      If FileExists(D + 'F77C.EXE') Then
      Begin
        FindF77c := UpStr(D) + 'F77C.EXE';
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

{ lancer F77C (arguments deja dans ArgBuf) en asynchrone, sortie
  standard dans CompOutN ; faux si impossible }
Function LaunchF77c(Kind : LongInt; F77c : String) : Boolean;
Var R, K, H : LongInt; Res : Array[0..1] Of LongInt; PL : PLong;
Begin
  LaunchF77c := False;
  CompOutN := WorkDir + 'F77DEVOU.TXT';
  Assign(CompOutF, CompOutN);
  {$I-} Rewrite(CompOutF, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer ') + CompOutN + '.', KindName(Kind), MB_OK Or MB_ERROR);
    Exit;
  End;
  { progression : signature de l'EDI et zeros (F77C ecrit la sienne) }
  If PrgMem <> 0 Then
  Begin
    For K := 0 To 31 Do WrL(PrgMem + K * 4, 0);
    WrL(PrgMem, PRG_SIG);
  End;
  CompLastCnt := -1; CompLastPaint := 0;
  RunKind := Kind;
  CompCancel := False; CompKilled := False;
  If CompDir <> '' Then GoDir(CompDir);
  { sortie standard de F77C -> fichier (heritee par le processus fils) }
  PL := @CompOutF;
  H := PL^;
  Dummy := SetStdHandle(-11, H);
  Res[0] := 0; Res[1] := 0;
  CompT0 := KTicks;
  { EXEC_ASYNCRESULT : la fin est lue par DosWaitChild (minuterie 7) }
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(F77c));
  Dummy := SetStdHandle(-11, 0);
  GoDir(WorkDir);
  If R <> 0 Then
  Begin
    Close(CompOutF);
    If IOResult <> 0 Then ;
    RunKind := RK_NONE;
    ShowMsg(Acc('Impossible de lancer ') + F77c + ' (erreur ' + IStr(R) + ').', KindName(Kind), MB_OK Or MB_ERROR);
    Exit;
  End;
  CompPid := Res[0];
  CompBusy := True;
  LaunchF77c := True;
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
  { Compiler tout : suite d'appels de F77C (un par fichier) }
  BatchF : Array[1..MAXPF] Of String;
  BatchK : Array[1..MAXPF] Of LongInt; { RK_SYNTAX ou RK_COMPILE }
  BatchN, BatchI : LongInt;            { BatchN = 0 : pas de suite en cours }
  BatchErrs, BatchWarns, BatchT0, BatchLines : LongInt;
  BatchOk : Boolean;
  BatchExe : String;

{ programme principal du projet : Principal=, sinon le premier fichier
  du projet qui contient un programme principal ; '' : aucun }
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
    If IsF77Src(ProjF[K]) And (ModKindOf(ProjF[K]) = MD_PROGRAM) Then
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
       IsF77Src(Wins[W].FileName) And (DocModKind(W) = MD_PROGRAM) Then
    Begin
      OpenMainModule := Wins[W].FileName;
      Exit;
    End;
  End;
End;

{ fichiers de sous-programmes ouverts (enregistres, hors .INC) ajoutes a
  la compilation : F77C les lie au programme principal }
Procedure AddOpenSubs;
Var K, W : LongInt;
Begin
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And (Wins[W].FileName <> '') And
       IsF77Src(Wins[W].FileName) And (DocModKind(W) = MD_SUBS) Then CompAddFile(Wins[W].FileName);
  End;
End;

{ fichiers a compiler : CompFiles[1] est le programme principal (celui
  du projet, sinon le fichier actif s'il en contient un, sinon le dernier
  programme principal ouvert), puis les fichiers de sous-programmes (du
  projet, sinon les fichiers ouverts) ; sans programme principal, le
  fichier actif seul en verification (CompForceSyntax). Rend le nombre
  de fichiers, 0 si rien (message deja affiche), -1 si un document sans
  nom doit d'abord etre enregistre. }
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
      CompNote := Acc('Le projet n''a pas de programme principal : v^erification de ') + NameOf(N) + '.';
      CompAddFile(N);
    End
    Else
    Begin
      CompAddFile(N);
      For K := 1 To ProjN Do
        If IsF77Src(ProjF[K]) And (ProjF[K] <> N) And (ModKindOf(ProjF[K]) = MD_SUBS) Then CompAddFile(ProjF[K]);
    End;
    CollectFiles := CompN;
    Exit;
  End;
  If (W < 0) Or (Wins[W].Caption <> '') Then
  Begin
    ShowMsg(Acc('Aucun source Fortran ^a compiler : ouvrez ou cr^eez un fichier .F.'), 'Compiler',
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
    AddOpenSubs;
    If CompN > 1 Then CompNote := NameOf(N) + ' et ' + IStr(CompN - 1) +
                                  Acc(' fichier(s) de sous-programmes ouvert(s), li^es ensemble.');
    CollectFiles := CompN;
    Exit;
  End;
  M := OpenMainModule;
  If M <> '' Then
  Begin
    CompAddFile(M);
    AddOpenSubs;
    CompNote := NameOf(N) + ' est un ' + KindWord(K) + ' : compilation du programme principal ' + NameOf(M) +
                Acc(' (avec les sous-programmes ouverts).');
    CollectFiles := CompN;
    Exit;
  End;
  CompAddFile(N);
  CompForceSyntax := True;
  CompNote := NameOf(N) + Acc(' n''a pas de programme principal : v^erification seulement ; ') +
              Acc('ouvrez le programme qui l''appelle pour compiler.');
  CollectFiles := 1;
End;

{ enregistrer les documents Fortran modifies (F77C lit sur le disque les
  sources ET les fichiers INCLUDE) ; un repertoire en lecture seule
  (CD-ROM) : le source va dans le repertoire de travail ; faux si un
  enregistrement echoue }
Function SaveForCompile : Boolean;
Var K, J, W : LongInt; Old : String;
Begin
  SaveForCompile := False;
  For W := 0 To MAXWIN - 1 Do
    If Wins[W].Used And (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And Wins[W].Modified And
       (Wins[W].FileName <> '') And IsF77File(Wins[W].FileName) Then
    Begin
      Old := Wins[W].FileName;
      If Not DirWritable(DirOf(Old)) And (DirOf(Old) <> WorkDir) Then
      Begin
        { les fichiers INCLUDE restes la-bas : /I: }
        If (Pos(UpStr(';' + NoSlash(DirOf(Old)) + ';'), UpStr(';' + MovedDirs + ';')) = 0) And
           (Length(MovedDirs) < 200) Then MovedDirs := MovedDirs + ';' + NoSlash(DirOf(Old));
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

{ F77C.EXE introuvable : la fenetre Messages le dit (pas de boite
  bloquante) }
Procedure NoCompiler;
Begin
  MsgClear;
  MsgAdd(Acc('Le compilateur Fortran 77 (F77C.EXE) est introuvable.'), MK_FAIL, -1, -1, 0);
  If UpStr(ExeDir) = 'C:\' Then
    MsgAdd(Acc('Cherch^e : C:\F77C.EXE, puis les r^epertoires du PATH.'), MK_INFO, -1, -1, 0)
  Else
    MsgAdd(Acc('Cherch^e : ') + ExeDir + Acc('F77C.EXE, C:\F77C.EXE, puis les r^epertoires du PATH.'),
           MK_INFO, -1, -1, 0);
  If F77cFixed <> '' Then MsgAdd(Acc('Chemin des Options (absent) : ') + F77cFixed, MK_INFO, -1, -1, 0);
  MsgAdd(Acc('Installez F77C.EXE dans C:\ ou indiquez son chemin dans Compiler, Options du compilateur.'),
         MK_INFO, -1, -1, 0);
  StatusMsg := Acc('F77C.EXE introuvable : voir la fen^xtre Messages');
  PendRun := False;
  BatchN := 0;
  ShowMessages;
  Redraw;
End;

{ les sources de la compilation (le programme principal en tete), relatifs
  au repertoire de F77C }
Procedure AddSrcArgs;
Var K : LongInt;
Begin
  For K := 1 To CompN Do ArgAdd(QuoteArg(RelTo(CompFiles[K], CompDir)));
End;

{ lancer F77C sur CompFiles[1..CompN] (Kind : RK_COMPILE ou RK_SYNTAX) ;
  les fichiers sont deja enregistres }
Function LaunchJob(Kind : LongInt) : Boolean;
Var F77c : String;
Begin
  LaunchJob := False;
  F77c := FindF77c;
  If F77c = '' Then
  Begin
    NoCompiler;
    Exit;
  End;
  CompDir := DirOf(CompFiles[1]);
  DiagDir := CompDir;
  If Kind = RK_COMPILE Then CompExe := OutPath Else CompExe := '';
  ArgBegin(F77c);
  BuildF77cArgs(Kind = RK_SYNTAX, RelTo(CompExe, CompDir));
  AddSrcArgs;
  CompSig := MakeSig;
  LastCmd := 'F77C ' + ArgText;
  LastKind := Kind; LastTarget := Target; LastExe := CompExe;
  LastLines := SrcLines; LastSize := 0; LastErrs := 0; LastWarns := 0; LastOk := False; LastDone := True;
  LastSeq := EditSeq; LastBilan := '';
  StatusMsg := KindName(Kind) + ' de ' + NameOf(CompFiles[1]);
  If CompN > 1 Then StatusMsg := StatusMsg + ' (+' + IStr(CompN - 1) + ')';
  If BatchN > 0 Then StatusMsg := StatusMsg + ' (' + IStr(BatchI) + '/' + IStr(BatchN) + ')';
  StatusMsg := StatusMsg + '...';
  Redraw;
  If Not LaunchF77c(Kind, F77c) Then Exit;
  LaunchJob := True;
End;

Var BatchSub : Array[1..MAXPF] Of Boolean;   { fichier de sous-programmes de la suite }

{ etape I de Compiler tout : un programme principal est compile avec
  les fichiers de sous-programmes de la suite }
Function BatchStep(I : LongInt) : Boolean;
Var K : LongInt;
Begin
  BatchI := I;
  CompN := 1;
  CompFiles[1] := BatchF[I];
  If BatchK[I] = RK_COMPILE Then
    For K := 1 To BatchN Do
      If BatchSub[K] Then CompAddFile(BatchF[K]);
  CompNote := '';
  BatchStep := LaunchJob(BatchK[I]);
End;

Procedure BatchAdd(N : String; K : LongInt; Sub : Boolean);
Var J : LongInt;
Begin
  If (N = '') Or (BatchN >= MAXPF) Or Not IsF77Src(N) Then Exit;
  For J := 1 To BatchN Do
    If BatchF[J] = N Then Exit;
  Inc(BatchN);
  BatchF[BatchN] := N;
  BatchK[BatchN] := K;
  BatchSub[BatchN] := Sub;
End;

{ Compiler tout : fichiers de sous-programmes (verifies, /SYNTAX), puis
  programmes principaux (compiles avec ces sous-programmes ; le fichier
  actif ou le principal du projet en dernier : c'est lui qu'Executer
  lance) ; les fichiers du projet s'il y en a un, sinon les sources
  Fortran ouverts (les .INC sont lus par INCLUDE) }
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
      If (N < MAXPF) And IsF77Src(ProjF[K]) Then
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
         IsF77Src(Wins[W].FileName) Then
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
    ShowMsg(Acc('Aucun source Fortran (.F, .FOR, .F77) enregistr^e n''est ouvert.'), 'Compiler tout',
            MB_OK Or MB_INFORMATION);
    Exit;
  End;
  For K := 1 To N Do Kd[K] := ModKindOf(Fl[K]);
  BatchN := 0;
  For P := 1 To 2 Do
    For K := 1 To N Do
      If (P = 1) And ((Kd[K] = MD_SUBS) Or (Kd[K] = MD_NONE)) Then BatchAdd(Fl[K], RK_SYNTAX, Kd[K] = MD_SUBS)
      Else If (P = 2) And (Kd[K] = MD_PROGRAM) And (Fl[K] <> Last) Then BatchAdd(Fl[K], RK_COMPILE, False);
  If Last <> '' Then BatchAdd(Last, RK_COMPILE, False);
  If BatchN = 0 Then
  Begin
    ShowMsg(Acc('Aucun source Fortran ^a compiler.'), 'Compiler tout', MB_OK Or MB_INFORMATION);
    Exit;
  End;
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
  Scope : 0 programme principal (fichier actif, projet ou programme
  ouvert, avec les fichiers de sous-programmes), 1 Compiler tout }
Function CompileStart(Kind, Scope : LongInt) : Boolean;
Var R : LongInt;
Begin
  CompileStart := False;
  If CompBusy Then
  Begin
    StatusMsg := Acc('F77C travaille d^ej^a (^Echap ou Annuler pour l''arr^xter)...');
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
  { des sous-programmes sans programme principal ne donnent pas
    d'executable : verification }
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

{ minuterie 7 : F77C a-t-il fini ? (DosWaitChild sans attente) ; sinon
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
    { ERROR_CHILD_NOT_COMPLETE : F77C travaille encore }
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

{ bouton Annuler, Echap ou fermeture de la boite : tuer F77C ; la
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

{ fin d'un appel de F77C : sa sortie va dans la fenetre Messages ;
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
    MsgAdd(Acc('Compilation interrompue : F77C a ^et^e arr^xt^e (Annuler).'), MK_FAIL, -1, -1, 0);
    StatusMsg := 'Compilation interrompue.';
    PendRun := False;
    LastOk := False;
    LastSig := '';
    BatchN := 0;
    ShowMessages;
    Redraw;
    Exit;
  End;
  { sortie de F77C }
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
    MsgAdd(Acc('F77C s''est arr^xt^e anormalement (exception, code ') + IStr(Code) + ').', MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End
  Else If Code = 2 Then
  Begin
    MsgAdd(Acc('Erreur de la ligne de commande de F77C (code 2, usage) : ') + LastCmd, MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End
  Else If (Code <> 0) And (LastErrs = 0) Then
  Begin
    MsgAdd(Acc('F77C s''est termin^e avec le code ') + IStr(Code) + '.', MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End;
  If Kind = RK_SYNTAX Then Ok := (Code = 0) And (Term = 0) And (LastErrs = 0)
  Else Ok := (Code = 0) And (Term = 0) And (LastErrs = 0) And FileExists(LastExe);
  If (Kind = RK_COMPILE) And (Code = 0) And (Term = 0) And (LastErrs = 0) And Not FileExists(LastExe) Then
  Begin
    MsgAdd(Acc('F77C a r^eussi mais ') + LastExe + Acc(' est introuvable.'), MK_FAIL, -1, -1, 0);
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
    { bilan de l'EDI (apres celui de F77C) }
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
  { meme programme principal, memes sources et memes options ? }
  R := CollectFiles;
  If (R <= 0) Or CompForceSyntax Then Exit;
  CompDir := DirOf(CompFiles[1]);
  ArgBegin('F77C');
  BuildF77cArgs(False, RelTo(LastExe, CompDir));
  AddSrcArgs;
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
  F77RUN.CMD (le programme puis PAUSE) }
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
    { CMD.EXE n'enchaine pas deux commandes sur /C : F77RUN.CMD lance le
      programme puis fait PAUSE }
    D := DirOf(Exe);
    If Not DirWritable(D) Then D := WorkDir;
    Bat := D + 'F77RUN.CMD';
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
  If LastTarget = TG_DOS Then
    StatusMsg := Acc('Ex^ecution de ') + NameOf(Exe) + Acc(' (MS-DOS, machine virtuelle DOS en fen^xtre)')
  Else
    StatusMsg := Acc('Ex^ecution de ') + NameOf(Exe) + ' (' + TargetName(LastTarget) + Acc(', session en fen^xtre)');
  RedrawStatus;
End;

{ ==================================================================== }
{ Boites : dessin commun                                                }
{ ==================================================================== }

Const
  PIC_W = 144; PIC_H = 176;
  LogoF : Array[0..6] Of String[5] = ('#####', '#    ', '#    ', '#### ', '#    ', '#    ', '#    ');
  Logo7 : Array[0..6] Of String[5] = ('#####', '    #', '   # ', '  #  ', ' #   ', ' #   ', ' #   ');
  { identificateurs des controles des boites }
  ID_DREM = 3;
  ID_OOS2 = 30; ID_OWIN = 31; ID_ODOS = 32; ID_ONOWARN = 34; ID_ONOCHK = 35; ID_OSTACK = 36; ID_OPAUSE = 40; ID_OINC = 41; ID_OERR = 42;
  ID_OFREE = 37; ID_OUPPER = 38;
  ID_OOUT = 43; ID_OEXTRA = 45; ID_OF77C = 46; ID_ODEF = 47; ID_OHELP = 48; ID_OGRP = 49;
  ID_FTEXT = 50; ID_FREPL = 51; ID_FCASE = 52; ID_FWORD = 53; ID_FREP = 54; ID_FALL = 55;
  DM_PADD = 10;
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

{ logo "F77" (lettres de 5 x 7 carres) }
Procedure LogoChar(Hps, Hh, X, Y, Px, C : LongInt; Ch : Char);
Var R, K : LongInt; S : String;
Begin
  For R := 0 To 6 Do
  Begin
    If Ch = 'F' Then S := LogoF[R] Else S := Logo7[R];
    For K := 1 To 5 Do
      If S[K] = '#' Then ABox(Hps, Hh, X + (K - 1) * Px, Y + R * Px, X + K * Px, Y + (R + 1) * Px, C);
  End;
End;

{ image de la boite A propos : "F77" sur un panneau bleu et une feuille de
  source coloree (a la maniere d'une carte perforee : colonnes 1-6 a
  part) }
Procedure DrawPic(Hps, X, Y, Hh : LongInt);
Var K, Yy, C : LongInt;
Begin
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + PIC_H, CLR_DARKBLUE);
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + 2, CLR_BLUE);
  ABox(Hps, Hh, X, Y, X + 2, Y + PIC_H, CLR_BLUE);
  LogoChar(Hps, Hh, X + 15, Y + 10, 7, CLR_BLACK, 'F');
  LogoChar(Hps, Hh, X + 57, Y + 10, 7, CLR_BLACK, '7');
  LogoChar(Hps, Hh, X + 99, Y + 10, 7, CLR_BLACK, '7');
  LogoChar(Hps, Hh, X + 12, Y + 7, 7, CLR_YELLOW, 'F');
  LogoChar(Hps, Hh, X + 54, Y + 7, 7, CLR_YELLOW, '7');
  LogoChar(Hps, Hh, X + 96, Y + 7, 7, CLR_YELLOW, '7');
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
    If K Mod 4 = 3 Then
      ABox(Hps, Hh, X + 20, Yy, X + 70 + (K * 7) Mod 40, Yy + 4, CLR_DARKGREEN)
    Else
    Begin
      If K Mod 3 = 1 Then ABox(Hps, Hh, X + 22, Yy, X + 32, Yy + 4, CLR_RED);
      ABox(Hps, Hh, X + 44 + (K Mod 3) * 6, Yy, X + 66 + (K Mod 3) * 6, Yy + 4, C);
      ABox(Hps, Hh, X + 70 + (K Mod 3) * 6, Yy, X + 92 + (K * 7) Mod 26, Yy + 4, CLR_BLACK);
    End;
  End;
  { reperes des colonnes 6 et 72 }
  ABox(Hps, Hh, X + 39, Y + 67, X + 40, Y + 165, CLR_PALEGRAY);
  ABox(Hps, Hh, X + 118, Y + 67, X + 119, Y + 165, CLR_DARKGRAY);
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
{ Boite Compilation (non modale) : progression lue dans ZF77C.PRG      }
{ ==================================================================== }

Function StepName(St : LongInt) : String;
Begin
  Case St Of
    0 : StepName := Acc('D^emarrage de F77C');
    1 : StepName := 'Lecture des sources';
    2 : StepName := 'Analyse syntaxique';
    3 : StepName := Acc('Analyse s^emantique (types)');
    4 : StepName := Acc('G^en^eration du code');
    5 : StepName := Acc('Biblioth^gque int^egr^ee (F77LIB)');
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
        If CompKilled Then InfoLine(Hps, Hh, Y, Acc('^Etape :'), Acc('Arr^xt de F77C...'))
        Else InfoLine(Hps, Hh, Y, Acc('^Etape :'), StepName(St));
        Y := Y + 20;
        If Tot > 0 Then InfoLine(Hps, Hh, Y, 'Ligne :', NStr(Ln) + ' / ' + NStr(Tot))
        Else InfoLine(Hps, Hh, Y, 'Ligne :', NStr(Ln));
        Y := Y + 20;
        InfoLine(Hps, Hh, Y, 'Erreurs :', IStr(Er) + '    Avertissements : ' + IStr(Wr)); Y := Y + 20;
        T := KTicks - CompT0;
        InfoLine(Hps, Hh, Y, Acc('Dur^ee :'), SecStr(T)); Y := Y + 26;
        { barre de progression (pourcentage global de F77C) }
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
    { Annuler, Echap ou fermeture : arreter F77C ; sinon la boite se ferme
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
    Dummy := WinSetWindowText(CompFr, Z(KindName(RunKind) + ' (F77C)'));
    Dummy := WinInvalidateRect(CompCl, 0, 0);
    Exit;
  End;
  If CompFr <> 0 Then Dummy := WinDestroyWindow(CompFr);
  CompFr := OpenBox('F7COMP', KindName(RunKind) + ' (F77C)', 440, 262, CompCl);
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
          S := FindF77c;
          If S = '' Then S := Acc('F77C.EXE introuvable');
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
        DlgText(Hps, Hh, X, 72, 'Fortran 77 pour OS2-Zero (F77C).', CLR_BLACK);
        DlgText(Hps, Hh, X, 96, 'Format fixe ou libre ; programmes', CLR_DARKRED);
        DlgText(Hps, Hh, X, 114, 'OS/2 (LX), Windows (PE), DOS (MZ).', CLR_DARKRED);
        DlgText(Hps, Hh, X, 132, 'Aide : instructions, FORMAT, E/S.', CLR_DARKRED);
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
  InfoFr := OpenBox('F7INFO', 'Information', 500, 360, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

Procedure ShowAbout;
Var Cl : LongInt;
Begin
  If AboutFr <> 0 Then Dummy := WinDestroyWindow(AboutFr);
  AboutFr := OpenBox('F7ABOUT', Acc('A propos de ') + PRODUCT, 470, 254, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

{ ==================================================================== }
{ Modeles, aide et reference du langage                                 }
{ ==================================================================== }
{ TplText : une ligne '@' + nom commence un modele ; HlpText : une ligne
  '@' + nom commence une section de l'aide (accents : notation de Acc).
  Dans les modeles, le texte suit le format fixe du Fortran 77. }

Const
  TPL_LINES = 160;
  TplText : Array[1..TPL_LINES] Of String[90] = (
    '@~Programme principal',
    'C     Programme principal Fortran 77 : affiche un message',
    '      PROGRAM BONJOU',
    '      IMPLICIT NONE',
    '      INTEGER I',
    'C',
    '      PRINT *, ''Bonjour, OS2-Zero !''',
    '      DO 10 I = 1, 3',
    '         PRINT *, ''Ligne '', I',
    '   10 CONTINUE',
    '      END',
    '@~Sous-programme (SUBROUTINE)',
    'C     Programme et sous-programme (SUBROUTINE)',
    '      PROGRAM ESSAI',
    '      REAL X, Y',
    'C',
    '      X = 1.0',
    '      Y = 2.0',
    '      CALL ECHANG(X, Y)',
    '      PRINT *, ''X ='', X, ''   Y ='', Y',
    '      END',
    'C',
    'C     ECHANG : echange deux valeurs reelles',
    '      SUBROUTINE ECHANG(A, B)',
    '      REAL A, B, T',
    'C',
    '      T = A',
    '      A = B',
    '      B = T',
    '      RETURN',
    '      END',
    '@~Fonction (FUNCTION)',
    'C     Fonction : factorielle en double precision',
    '      PROGRAM FACTOR',
    '      INTEGER N',
    '      DOUBLE PRECISION FACT',
    '      EXTERNAL FACT',
    'C',
    '      DO 10 N = 0, 10',
    '         WRITE (*, 100) N, FACT(N)',
    '   10 CONTINUE',
    '  100 FORMAT (1X, ''FACT('', I2, '') = '', F12.0)',
    '      END',
    'C',
    'C     FACT : N! (produit des entiers de 1 a N)',
    '      DOUBLE PRECISION FUNCTION FACT(N)',
    '      INTEGER N, I',
    'C',
    '      FACT = 1.0D0',
    '      DO 20 I = 2, N',
    '         FACT = FACT * I',
    '   20 CONTINUE',
    '      RETURN',
    '      END',
    '@Programme ^a ~fichiers (OPEN, READ, WRITE)',
    'C     Programme a fichiers : ecrit puis relit un fichier texte',
    '      PROGRAM FICHIE',
    '      INTEGER I, N, IOS',
    '      REAL X',
    'C',
    '      OPEN (UNIT=10, FILE=''CARRES.TXT'', STATUS=''UNKNOWN'')',
    '      DO 10 I = 1, 10',
    '         WRITE (10, 100) I, REAL(I) ** 2',
    '   10 CONTINUE',
    '      CLOSE (10)',
    'C',
    '      OPEN (UNIT=10, FILE=''CARRES.TXT'', STATUS=''OLD'', IOSTAT=IOS)',
    '      IF (IOS .NE. 0) THEN',
    '         PRINT *, ''Fichier introuvable''',
    '         STOP',
    '      END IF',
    '      N = 0',
    '   20 READ (10, 100, END=30) I, X',
    '      N = N + 1',
    '      PRINT *, I, X',
    '      GO TO 20',
    '   30 CLOSE (10)',
    '      PRINT *, N, '' lignes lues''',
    '  100 FORMAT (I5, F10.2)',
    '      END',
    '@~Calcul num^erique (Newton, Simpson)',
    'C     Calcul numerique : racine par Newton, integrale par Simpson',
    '      PROGRAM NUMERI',
    '      DOUBLE PRECISION X, S, A, B, H, F, DF',
    '      INTEGER I, N',
    'C',
    'C     Newton : racine de x**3 - 2x - 5',
    '      X = 2.0D0',
    '      DO 10 I = 1, 20',
    '         X = X - F(X) / DF(X)',
    '   10 CONTINUE',
    '      WRITE (*, 100) X',
    'C',
    'C     Simpson : integrale de SIN entre 0 et PI',
    '      A = 0.0D0',
    '      B = 4.0D0 * ATAN(1.0D0)',
    '      N = 100',
    '      H = (B - A) / N',
    '      S = SIN(A) + SIN(B)',
    '      DO 20 I = 1, N - 1',
    '         IF (MOD(I, 2) .EQ. 1) THEN',
    '            S = S + 4.0D0 * SIN(A + I*H)',
    '         ELSE',
    '            S = S + 2.0D0 * SIN(A + I*H)',
    '         END IF',
    '   20 CONTINUE',
    '      S = S * H / 3.0D0',
    '      WRITE (*, 200) S',
    '  100 FORMAT (1X, ''Racine de x**3-2x-5 : '', F12.8)',
    '  200 FORMAT (1X, ''Integrale de sin sur [0,pi] : '', F12.8)',
    '      END',
    'C',
    '      DOUBLE PRECISION FUNCTION F(X)',
    '      DOUBLE PRECISION X',
    '      F = X**3 - 2.0D0*X - 5.0D0',
    '      END',
    'C',
    '      DOUBLE PRECISION FUNCTION DF(X)',
    '      DOUBLE PRECISION X',
    '      DF = 3.0D0*X**2 - 2.0D0',
    '      END',
    '@~Tableaux et tri (DIMENSION, DATA)',
    'C     Tableaux : tri par insertion',
    '      PROGRAM TRI',
    '      INTEGER N',
    '      PARAMETER (N = 8)',
    '      INTEGER T(N), I, J, V',
    '      DATA T /42, 7, 19, 3, 88, 25, 1, 64/',
    'C',
    '      DO 20 I = 2, N',
    '         V = T(I)',
    '         J = I - 1',
    '   10    IF (J .GE. 1) THEN',
    '            IF (T(J) .GT. V) THEN',
    '               T(J + 1) = T(J)',
    '               J = J - 1',
    '               GO TO 10',
    '            END IF',
    '         END IF',
    '         T(J + 1) = V',
    '   20 CONTINUE',
    '      WRITE (*, 100) (T(I), I = 1, N)',
    '  100 FORMAT (1X, 8I5)',
    '      END',
    '@~COMMON et BLOCK DATA',
    'C     COMMON et BLOCK DATA : constantes partagees',
    '      PROGRAM CONST',
    '      REAL PI, E',
    '      COMMON /CSTES/ PI, E',
    'C',
    '      PRINT *, ''PI ='', PI',
    '      PRINT *, ''E  ='', E',
    '      END',
    'C',
    'C     INITC : valeurs du bloc COMMON /CSTES/',
    '      BLOCK DATA INITC',
    '      REAL PI, E',
    '      COMMON /CSTES/ PI, E',
    '      DATA PI /3.1415927/, E /2.7182818/',
    '      END');
  HLP_LINES = 236;
  HlpText : Array[1..HLP_LINES] Of String[90] = (
    '@AIDE',
    'Fortran 77 Developer - aide',
    '===========================',
    '',
    'L''environnement compile vos programmes Fortran 77 avec le compilateur F77C',
    '(F77C.EXE, cherch^e ^a c^ot^e de F77DEV.EXE, dans C:\ puis dans le PATH) et',
    'ex^ecute le programme produit. Il n''appelle aucun autre programme pour compiler.',
    '',
    'Fen^xtres (MDI)',
    '  Plusieurs sources ouverts ^a la fois, chacun dans sa fen^xtre (barre de',
    '  titre : fermer ^a gauche, agrandir ^a droite ; coin bas droit : taille).',
    '  Fen^xtre, Cascade / Mosa^tque / Suivante (F6) / Liste (Alt+0).',
    '  La fen^xtre Messages re^coit les diagnostics de F77C : double clic ou',
    '  Entr^ee sur une ligne -> le fichier s''ouvre ^a la ligne et ^a la colonne.',
    '  Erreurs en rouge, avertissements en brun ; F8 / Maj+F8 : suivant.',
    '',
    'Fichiers Fortran',
    '  .F, .FOR, .F77 : sources (programme principal, sous-programmes).',
    '  .INC : fichier lu par l''instruction INCLUDE ''NOM.INC''.',
    '  .F7P : projet (programme principal, fichiers, cible, sortie).',
    '  Fichier, Exemples : les exemples de C:\F77 (ou D:\F77).',
    '',
    'Format fixe (par d^efaut)',
    '  Colonne 1 : C, c ou * -> ligne de commentaire (! aussi, en extension).',
    '  Colonnes 1 ^a 5 : ^etiquette (nombre de 1 ^a 99999).',
    '  Colonne 6 : caract^gre de suite (tout caract^gre sauf blanc et 0).',
    '  Colonnes 7 ^a 72 : instruction. Colonnes 73 ^a 80 : ignor^ees.',
    '  L''^editeur trace des rep^gres apr^gs les colonnes 5, 6 et 72, grise la zone',
    '  73-80 et montre le caract^gre de suite en blanc sur cyan. La barre d''^etat',
    '  donne la ligne, la colonne et sa zone (^Etiq., Suite, Instr., Ignor^e).',
    '  Tab : colonne 7, puis de 3 en 3. Retour arri^gre dans le retrait : taquet',
    '  pr^ec^edent. Format libre : Outils, Format libre (option /FREE de F77C).',
    '',
    'Saisie',
    '  Retrait automatique : un niveau de plus apr^gs IF (...) THEN, ELSE, DO ;',
    '  END IF, ELSE et END DO reviennent au retrait du bloc d^gs qu''ils sont',
    '  tap^es ; 10 CONTINUE qui termine un DO 10 revient au retrait du DO.',
    '  Majuscules automatiques (Outils) : le code tap^e passe en MAJUSCULES',
    '  (pas les cha^ines ni les commentaires). Outils, Code en MAJUSCULES :',
    '  tout le fichier. Ctrl+K / Ctrl+U : commenter / d^ecommenter (C en',
    '  colonne 1) les lignes s^electionn^ees.',
    '',
    'Navigation',
    '  Ctrl+L : unit^es de programme du fichier (PROGRAM, SUBROUTINE,',
    '  FUNCTION, BLOCK DATA) ; Entr^ee va ^a l''unit^e choisie.',
    '  F12 : d^efinition du sous-programme sous le curseur (CALL X -> SUBROUTINE',
    '  X), cherch^ee dans le fichier, les fichiers ouverts, X.F puis les sources',
    '  du r^epertoire ; sur un nombre : l''^etiquette ; sur INCLUDE : le fichier.',
    '  Ctrl+E : aller ^a l''^etiquette sous le curseur (GO TO 100, FMT=20) ; depuis',
    '  l''^etiquette elle-m^xme : r^ef^erence suivante.',
    '  Ctrl+J : ouvrir le fichier INCLUDE de la ligne.',
    '  Outils, Renum^eroter les ^etiquettes : 10, 20, 30... dans chaque unit^e,',
    '  r^ef^erences comprises (GO TO, DO, IF arithm^etique, FMT=, ERR=, END=).',
    '',
    'Compilation',
    '  F9 : compile le programme principal (fichier actif, programme du projet,',
    '  ou programme ouvert) avec les fichiers de sous-programmes ouverts, li^es',
    '  ensemble. Maj+F9 : v^erification de la syntaxe seule (/SYNTAX).',
    '  Compiler tout : v^erifie chaque fichier de sous-programmes puis compile',
    '  chaque programme principal.',
    '  F77C travaille en arri^gre-plan : une bo^ite montre l''^etape, la ligne et',
    '  le pourcentage ; ^Echap ou Annuler l''arr^xte. La souris et le bureau',
    '  restent disponibles.',
    '  Cible (menu Compiler ou Projet) : OS/2 (LX), Windows (PE) ou DOS (MZ).',
    '',
    'Ex^ecution',
    '  Ctrl+F9 compile si besoin puis lance le programme dans une session OS/2',
    '  en fen^xtre (un programme DOS s''ex^ecute dans la machine virtuelle DOS).',
    '  Ex^ecuter, Param^gtres : arguments du programme ; Pause apr^gs',
    '  l''ex^ecution : la fen^xtre attend une touche.',
    '',
    'Projet (.F7P)',
    '  Projet, Nouveau projet : le fichier actif devient le premier fichier',
    '  du projet. Ajouter, Retirer, Fichier actif = principal, Fichiers du',
    '  projet. F9 compile alors le programme principal du projet et ses',
    '  fichiers de sous-programmes.',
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
    '@LANG',
    'Le langage Fortran 77 - instructions et types',
    '=============================================',
    '',
    'Unit^es de programme',
    '  PROGRAM nom          programme principal (PROGRAM est facultatif)',
    '  SUBROUTINE nom (a, b, ...)          sous-programme, appel^e par CALL',
    '  type FUNCTION nom (a, ...)          fonction : nom = valeur ; RETURN',
    '  BLOCK DATA nom       valeurs initiales des blocs COMMON (DATA)',
    '  END                  fin de l''unit^e ; RETURN revient ^a l''appelant',
    '  ENTRY nom (...)      autre point d''entr^ee d''un sous-programme',
    '',
    'Types et d^eclarations',
    '  INTEGER, REAL, DOUBLE PRECISION, COMPLEX, LOGICAL, CHARACTER*n',
    '  INTEGER I, J(10), K(3, 4)      tableaux : bornes 1..n (ou inf:sup)',
    '  CHARACTER*20 NOM ; CHARACTER NOM*20, C ; CHARACTER*(*) en argument',
    '  DIMENSION A(100)               tableau dont le type est implicite',
    '  IMPLICIT DOUBLE PRECISION (A-H, O-Z) ; IMPLICIT NONE (extension)',
    '  Type implicite : I ^a N -> INTEGER, autres lettres -> REAL.',
    '  PARAMETER (PI = 3.14159, N = 100)        constantes nomm^ees',
    '  COMMON /BLOC/ A, B, C          zone partag^ee entre unit^es',
    '  EQUIVALENCE (A, B(1))          m^xme m^emoire pour deux variables',
    '  DATA A, B /1.0, 2.0/, T /10*0/      valeurs initiales',
    '  SAVE A, B                      variables gard^ees entre deux appels',
    '  EXTERNAL F ; INTRINSIC SIN     sous-programme pass^e en argument',
    '  INCLUDE ''NOM.INC''              texte d''un autre fichier (extension)',
    '',
    'Constantes',
    '  12  -5  3.14  1.5E-3  2.0D0 (double)  (1.0, 2.0) (complexe)',
    '  .TRUE.  .FALSE.  ''texte''  ''l''''apostrophe''',
    '',
    'Op^erateurs',
    '  ** puissance ; * / ; + - ; // concat^enation de cha^ines',
    '  .EQ. .NE. .LT. .LE. .GT. .GE.      comparaisons',
    '  .NOT. .AND. .OR. .EQV. .NEQV.      logiques',
    '  Sous-cha^ine : NOM(2:5), NOM(:3), NOM(4:)',
    '',
    'Contr^ole',
    '  GO TO 100                 aller ^a l''^etiquette 100',
    '  GO TO (10, 20, 30), K     aller ^a la K-i^gme ^etiquette (calcul^e)',
    '  IF (X) 10, 20, 30         IF arithm^etique : n^egatif, nul, positif',
    '  IF (X .GT. 0) Y = 1       IF logique (une instruction)',
    '  IF (cond) THEN / ELSE IF (cond) THEN / ELSE / END IF',
    '  DO 10 I = 1, N, 2 ... 10 CONTINUE   boucle (pas facultatif)',
    '  DO I = 1, N ... END DO ; DO WHILE (cond) ... END DO   (extensions)',
    '  CONTINUE                  instruction vide (fin de boucle)',
    '  CALL SP(A, B)             appel d''un sous-programme',
    '  RETURN ; STOP [''message''] ; PAUSE',
    '  ASSIGN 10 TO L ... GO TO L          aller ^a une ^etiquette variable',
    '',
    'Fonction-instruction (dans la partie d^eclarations)',
    '  CARRE(X) = X * X          utilisable ensuite comme une fonction',
    '@FMT',
    'FORMAT et entr^ees-sorties',
    '==========================',
    '',
    'Lecture et ^ecriture',
    '  READ (u, f) liste        u : unit^e (* = clavier), f : FORMAT',
    '  WRITE (u, f) liste       u : unit^e (* = ^ecran)',
    '  PRINT f, liste           ^ecran ; READ f, liste : clavier',
    '  f : ^etiquette d''un FORMAT, * (format libre) ou cha^ine ''(I5, F8.2)''.',
    '  Liste implicite : (T(I), I = 1, N)',
    '  Sp^ecificateurs : UNIT=, FMT=, REC=, IOSTAT=, ERR=^etiquette,',
    '  END=^etiquette (fin du fichier).',
    '',
    'Fichiers',
    '  OPEN (UNIT=10, FILE=''DONNEES.TXT'', STATUS=''OLD'')',
    '    STATUS = ''OLD'', ''NEW'', ''UNKNOWN'', ''SCRATCH'' ;',
    '    ACCESS = ''SEQUENTIAL'' ou ''DIRECT'' (avec RECL=) ;',
    '    FORM = ''FORMATTED'' ou ''UNFORMATTED''.',
    '  CLOSE (10) ; REWIND 10 ; BACKSPACE 10 ; ENDFILE 10',
    '  INQUIRE (FILE=''X'', EXIST=L)',
    '',
    'Instruction FORMAT',
    '  100 FORMAT (1X, ''Total : '', I5, F10.2)',
    '  Iw       entier sur w colonnes         (I5)',
    '  Fw.d     r^eel, d d^ecimales             (F8.2)',
    '  Ew.d     r^eel avec exposant             (E12.4) ; Dw.d : double',
    '  Gw.d     F ou E selon la valeur',
    '  Aw, A    cha^ine de caract^gres',
    '  Lw       logique (T ou F)',
    '  nX       n blancs ; Tn : colonne n ; TLn, TRn : d^eplacement',
    '  /        nouvelle ligne ; :   fin si la liste est ^epuis^ee',
    '  ''texte''  ou nHtexte (Hollerith) : texte recopi^e',
    '  kP       facteur d''^echelle ; BN, BZ : blancs ; S, SP, SS : signe +',
    '  n(...)   groupe r^ep^et^e n fois : 3(I4, 2X)',
    '  Le premier caract^gre d''une ligne ^ecrite sert au contr^ole du chariot :',
    '  1X (ou '' '') : ligne normale ; ''1'' : nouvelle page ; ''0'' : double interligne.',
    '@INTR',
    'Fonctions intrins^gques',
    '=======================',
    '',
    'Conversions',
    '  INT(X) troncature ; NINT(X) arrondi ; REAL(I) ; DBLE(X) ; CMPLX(X, Y)',
    '  IFIX, IDINT, FLOAT, SNGL ; ICHAR(''A'') -> 65 ; CHAR(65) -> ''A''',
    '  AINT, ANINT, DINT, DNINT : troncature et arrondi en r^eel',
    '',
    'Arithm^etique',
    '  ABS(X) (IABS, DABS, CABS) ; MOD(A, B) (AMOD, DMOD) ; SIGN(A, B)',
    '  MAX(A, B, ...), MIN(A, B, ...) (MAX0, AMAX1, DMAX1, MIN0, AMIN1...)',
    '  DIM(X, Y) diff^erence positive ; DPROD(X, Y) produit en double',
    '',
    'Math^ematiques (version D... en double : DSQRT, DSIN...)',
    '  SQRT, EXP, LOG (ALOG), LOG10 (ALOG10)',
    '  SIN, COS, TAN, ASIN, ACOS, ATAN, ATAN2(Y, X)',
    '  SINH, COSH, TANH',
    '  Nombres complexes : AIMAG(Z), CONJG(Z), CSQRT, CEXP, CLOG, CSIN, CCOS',
    '',
    'Cha^ines',
    '  LEN(S) longueur ; INDEX(S, T) position de T dans S (0 : absent)',
    '  LGE, LGT, LLE, LLT : comparaisons dans l''ordre ASCII',
    '',
    'Bits (extensions)',
    '  IAND, IOR, IEOR, NOT, ISHFT',
    '@OPT',
    'Le compilateur F77C',
    '===================',
    '',
    'F77C [options] programme.f [autres sources ...]',
    '',
    '  Les sources donn^es sont li^es ensemble (programme principal en t^xte).',
    '  Un sous-programme appel^e qui n''est dans aucun d''eux est cherch^e dans',
    '  NOM.F du r^epertoire du programme.',
    '',
    '  /T:OS2      ex^ecutable OS/2 (LX), par d^efaut',
    '  /T:WIN      ex^ecutable Windows (PE Win32)',
    '  /T:DOS      ex^ecutable MS-DOS (MZ, 8086)',
    '  /O:x.exe    nom de l''ex^ecutable produit',
    '  /I:r1;r2    r^epertoires des fichiers INCLUDE',
    '  /FIXED      format fixe (colonnes 1-5, 6, 7-72), par d^efaut',
    '  /FREE       format libre (! commentaire, & suite)',
    '  /SYNTAX     v^erification seule, sans ex^ecutable',
    '  /ERRLIMIT:n arr^xt apr^gs n erreurs',
    '  /FULLPATHS  chemins complets dans les messages',
    '  /NOWARN     sans avertissements',
    '  /NOCHECKS   sans contr^oles ^a l''ex^ecution (bornes des tableaux...)',
    '  /STACK:n    taille de la pile (octets)',
    '  /NOLOGO     sans la banni^gre ; /V : d^etails ; /TIME : dur^ees',
    '  /PRG        progression dans \SHAREMEM\ZF77C.PRG (pour l''EDI)',
    '',
    'Messages (un par ligne) :',
    '  FICHIER.F(ligne,colonne): erreur: message',
    '  FICHIER.F(ligne,colonne): avertissement: message',
    '  F77C: erreur: message        (sans position)',
    '  F77LIB(ligne,colonne): erreur: message   (biblioth^gque int^egr^ee)',
    '  puis : Compilation r^eussie|^echou^ee : n erreur(s), m avertissement(s).',
    'Code de sortie : 0 succ^gs, 1 erreurs, 2 usage.',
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
  FirstOpen : Boolean;                 { premier Ouvrir : C:\F77 }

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
  DlgFr := OpenBox('F7INPUT', Title, 460, 130, Cl);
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
  If DlgMode = DM_POPEN Then OpenMask := '*.F7P'
  Else OpenMask := '*.F;*.FOR;*.F77;*.INC';
End;

{ repertoires puis fichiers de DlgDir (.F, .FOR, .F77, .FTN, .INC, .F7P,
  .TXT ; projet : .F7P) }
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
        If E = '.F7P' Then ListAdd(SR.Name);
      End
      Else If DlgMode = DM_PADD Then
      Begin
        If IsF77File(N) Then ListAdd(SR.Name);
      End
      Else If IsF77File(N) Or (E = '.F7P') Or (E = '.TXT') Or (E = '.INI') Or (E = '.DAT') Or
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
  { premiere ouverture : C:\F77 (ou D:\F77, exemples) s'il existe, sinon C:\ }
  If FirstOpen Or (DlgDir = '') Or Not IsDir(DlgDir) Then
  Begin
    If IsDir('C:\F77') Then DlgDir := 'C:\F77\'
    Else If IsDir('D:\F77') Then DlgDir := 'D:\F77\'
    Else DlgDir := 'C:\';
    FirstOpen := False;
  End;
  Case Mode Of
    DM_POPEN : DlgFr := OpenBox('F7OPEN', 'Ouvrir un projet', 470, 360, Cl);
    DM_PADD : DlgFr := OpenBox('F7OPEN', 'Ajouter un fichier au projet', 470, 360, Cl);
  Else
    DlgFr := OpenBox('F7OPEN', 'Ouvrir un fichier', 470, 360, Cl);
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
  DlgFr := OpenBox('F7LIST', Acc('Fen^xtres'), 470, 300, Cl);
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
  DlgFr := OpenBox('F7LIST', 'Fichiers du projet ' + NameOf(ProjName), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := 1 To ProjN Do ListAdd(RelTo(ProjF[K], DirOf(ProjName)));
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Ouvrir'));
  Dummy := MkButton(Cl, ID_DREM, 184, 8, 84, 'Retirer', False);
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
  { chemin complet tape a la suite du masque (*.F;*.FOR C:\X\Y.F) : la
    derniere unite donnee l'emporte }
  K := Length(S);
  While (K > 2) And (S[K] <> ':') Do Dec(K);
  If K > 2 Then S := Copy(S, K - 1, 255);
  { nom tape devant le masque laisse dans la zone (BONJOUR.F*.F;*.FOR...) }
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
    If Not HasExt(P) Then P := P + '.F';
    ProjAddFile(FullPath(P));
  End
  Else If K = DM_POPEN Then
  Begin
    If Not HasExt(P) Then P := P + '.F7P';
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
        If Not HasExt(S) Then S := S + '.F';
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
    DM_UNITS :
      Begin
        { unite de programme choisie : sa ligne d'en-tete }
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        W := DlgWin;
        CloseDlg;
        If (I >= 0) And (I < DlgNItems) And (W >= 0) And Wins[W].Used Then
        Begin
          Val(DlgItems[I], V, E);
          If E = 0 Then
          Begin
            Activate(W);
            If OptFree Then C := 1 Else C := STMTC + 1;
            GotoLineCol(W, V + 1, C + StmtIndentOf(GetLine(W, V)));
          End;
        End;
      End;
    DM_EXAMPLES :
      Begin
        { exemple choisi : ouvert ; le repertoire des exemples devient
          celui de Fichier, Ouvrir }
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        CloseDlg;
        If (I >= 0) And (I < DlgNItems) And (Pos('\', DlgItems[I]) > 0) Then
        Begin
          DlgDir := DirOf(DlgItems[I]);
          FirstOpen := False;
          OpenAny(DlgItems[I]);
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
  If Repl Then FindFr := OpenBox('F7FIND', 'Remplacer', 470, 196, Cl)
  Else FindFr := OpenBox('F7FIND', 'Rechercher', 470, 196, Cl);
  If FindCl <> 0 Then
  Begin
    Dummy := WinSendMsg(WinWindowFromID(FindCl, ID_FTEXT), EM_SETSEL, Length(FindText) Shl 16, 0);
    Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(FindCl, ID_FTEXT));
  End;
End;

{ ==================================================================== }
{ Options du compilateur                                                }
{ ==================================================================== }

{ format libre (/FREE) ou fixe : toutes les fenetres sont recolorees (les
  etats du lexer sont a refaire) et la prochaine execution recompile }
Procedure SetFreeForm(B : Boolean);
Var W : LongInt;
Begin
  If OptFree = B Then Exit;
  OptFree := B;
  For W := 0 To MAXWIN - 1 Do
    If Wins[W].Used Then Wins[W].StValid := 0;
  LastSig := '';
End;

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
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OF77C), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OSTACK), Z(''));
    SetCheck(H, ID_ONOWARN, False);
    SetCheck(H, ID_ONOCHK, False);
    SetCheck(H, ID_OFREE, False);
    SetCheck(H, ID_OUPPER, False);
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
    S := CtlText(OptCl, ID_OF77C);
    If S <> '' Then F77cFixed := UpStr(FullPath(S)) Else F77cFixed := '';
    OptNoWarn := CtlChecked(OptCl, ID_ONOWARN);
    OptNoChecks := CtlChecked(OptCl, ID_ONOCHK);
    SetFreeForm(CtlChecked(OptCl, ID_OFREE));
    OptUpper := CtlChecked(OptCl, ID_OUPPER);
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
    StatusMsg := 'Options de F77C : /T:' + TargetOpt(Target) + ' /ERRLIMIT:' + IStr(OptErrLim);
    If OptFree Then StatusMsg := StatusMsg + ' /FREE';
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
        Dummy := WinCreateWindow(H, WC_STATIC, Z('Cible'), WS_VISIBLE Or SS_GROUPBOX, 8, 294, 458, 48, H, HWND_TOP,
                                 ID_OGRP, 0, 0);
        Dummy := MkRadio(H, ID_OOS2, 20, 302, 140, 'OS/2 (LX)', Target = TG_OS2, True);
        Dummy := MkRadio(H, ID_OWIN, 170, 302, 140, 'Windows (PE)', Target = TG_WIN, False);
        Dummy := MkRadio(H, ID_ODOS, 320, 302, 130, 'DOS (MZ)', Target = TG_DOS, False);
        Dummy := MkCheck(H, ID_OPAUSE, 12, 266, 226, Acc('Pause apr^gs l''ex^ecution'), OptPause);
        If OptStack > 0 Then Dummy := MkEntry(H, ID_OSTACK, 374, 267, 90, IStr(OptStack))
        Else Dummy := MkEntry(H, ID_OSTACK, 374, 267, 90, '');
        Dummy := MkCheck(H, ID_ONOWARN, 12, 240, 226, 'Sans avertissements', OptNoWarn);
        Dummy := MkCheck(H, ID_ONOCHK, 236, 240, 236, Acc('Sans contr^oles (/NOCHECKS)'), OptNoChecks);
        Dummy := MkCheck(H, ID_OFREE, 12, 214, 226, 'Format libre (/FREE)', OptFree);
        Dummy := MkCheck(H, ID_OUPPER, 236, 214, 236, 'Majuscules automatiques', OptUpper);
        Dummy := MkEntry(H, ID_OINC, 214, 184, 250, OptInc);
        Dummy := MkEntry(H, ID_OOUT, 214, 158, 250, OptOut);
        Dummy := MkEntry(H, ID_OERR, 214, 132, 60, IStr(OptErrLim));
        Dummy := MkEntry(H, ID_OEXTRA, 214, 106, 250, OptExtra);
        Dummy := MkEntry(H, ID_OF77C, 214, 80, 250, F77cFixed);
        Dummy := MkButton(H, ID_DOK, 12, 10, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 102, 10, 84, 'Annuler', False);
        Dummy := MkButton(H, ID_ODEF, 192, 10, 100, Acc('Par d^efaut'), False);
        Dummy := MkButton(H, ID_OHELP, 330, 10, 134, 'Aide de F77C', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DlgText(Hps, Hh, 240, Hh - 284, 'Pile (/STACK:) :', CLR_BLACK);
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
        ID_OHELP : ShowTextWin('Le compilateur F77C', 'OPT');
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
  OptFr := OpenBox('F7OPTS', 'Options du compilateur Fortran 77 (F77C)', 480, 378, Cl);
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
  MenuAttr(CM_FREEFORM, MIA_CHECKED, OptFree);
  MenuAttr(CM_AUTOUP, MIA_CHECKED, OptUpper);
  MenuAttr(CM_PADD, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PADDF, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PREMOVE, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PFILES, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PCLOSE, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PMAIN, MIA_DISABLED, ProjName = '');
End;

{ barre de menus a la facon d'OS/2 : Fichier, Edition, Recherche, Projet,
  Compiler (avec la Cible cochee), Executer, Outils, Fenetre, Aide (neuf
  menus : la barre tient sur une ligne a 640 points) }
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
  If N > 8 Then N := 8;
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
  MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter (C en colonne 1)' + Chr(9) + 'Ctrl+K');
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
  MItem(MIS_TEXT, 0, CM_MATCH, Acc('~Parenth^gse correspondante') + Chr(9) + 'Ctrl+B');
  MSep;
  MItem(MIS_TEXT, 0, CM_UNITS, Acc('~Unit^es de programme...') + Chr(9) + 'Ctrl+L');
  MItem(MIS_TEXT, 0, CM_GODEF, Acc('Aller ^a la ~d^efinition') + Chr(9) + 'F12');
  MItem(MIS_TEXT, 0, CM_GOLABEL, Acc('Aller ^a l''^~etiquette') + Chr(9) + 'Ctrl+E');
  MItem(MIS_TEXT, 0, CM_GOINC, 'Ouvrir le fichier ~INCLUDE' + Chr(9) + 'Ctrl+J');
  MenuClose(H1, 11);
  { Projet }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Projet');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_PNEW, '~Nouveau projet...');
  MItem(MIS_TEXT, 0, CM_POPEN, 'Ou~vrir un projet...');
  MItem(MIS_TEXT, 0, CM_PADD, '~Ajouter le fichier actif');
  MItem(MIS_TEXT, 0, CM_PADDF, 'Ajouter des ~fichiers...');
  MItem(MIS_TEXT, 0, CM_PREMOVE, '~Retirer le fichier actif');
  MItem(MIS_TEXT, 0, CM_PMAIN, Acc('Fichier actif = ~principal'));
  MItem(MIS_TEXT, 0, CM_PFILES, 'Fichiers du pro~jet...');
  MItem(MIS_TEXT, 0, CM_PCLOSE, 'F~ermer le projet');
  MenuClose(H1, 8);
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
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_TGTMENU, 'Ci~ble');
  H2 := MenuOpen;
  MItem(MIS_TEXT, ChkA(Target = TG_OS2), CM_TOS2, '~OS/2 (LX)');
  MItem(MIS_TEXT, ChkA(Target = TG_WIN), CM_TWIN, '~Windows (PE)');
  MItem(MIS_TEXT, ChkA(Target = TG_DOS), CM_TDOS, '~DOS (MZ)');
  MenuClose(H2, 3);
  MItem(MIS_TEXT, 0, CM_OPTIONS, '~Options du compilateur...');
  MSep;
  MItem(MIS_TEXT, 0, CM_INFO, '~Information...');
  MenuClose(H1, 13);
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
  MItem(MIS_TEXT, ChkA(OptFree), CM_FREEFORM, '~Format libre (/FREE)');
  MItem(MIS_TEXT, ChkA(OptUpper), CM_AUTOUP, 'Ma~juscules automatiques');
  MSep;
  MItem(MIS_TEXT, 0, CM_UPCASE, '~Code en MAJUSCULES');
  MItem(MIS_TEXT, 0, CM_RENUM, Acc('~Renum^eroter les ^etiquettes'));
  MSep;
  MItem(MIS_TEXT, 0, CM_OPTIONS, Acc('~Options (cible, r^epertoires)...'));
  MenuClose(H1, 12);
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
  MItem(MIS_TEXT, 0, CM_HELP, '~Aide de Fortran 77 Developer' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Touches');
  MSep;
  MItem(MIS_TEXT, 0, CM_LANG, '~Instructions et types');
  MItem(MIS_TEXT, 0, CM_FMTHELP, Acc('~FORMAT et entr^ees-sorties'));
  MItem(MIS_TEXT, 0, CM_LIBS, Acc('Fo~nctions intrins^gques'));
  MItem(MIS_TEXT, 0, CM_HELPOPT, '~Compilateur F77C (options)');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, 'A ~propos de Fortran 77 Developer...');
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
    MItem(MIS_TEXT, 0, CM_GOLABEL, Acc('Aller ^a l''^~etiquette') + Chr(9) + 'Ctrl+E');
    MSep;
    MItem(MIS_TEXT, 0, CM_FIND, 'Rec~hercher...' + Chr(9) + 'Ctrl+F');
    MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
    MSep;
    MItem(MIS_TEXT, 0, CM_COMPILE, 'Compil~er' + Chr(9) + 'F9');
    MItem(MIS_TEXT, 0, CM_SYNTAX, Acc('~V^erifier la syntaxe') + Chr(9) + 'Maj+F9');
    MItem(MIS_TEXT, 0, CM_RUN, Acc('Ex^ecute~r') + Chr(9) + 'Ctrl+F9');
    N := 18;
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
  LAdd(Acc('F9 compiler, Maj+F9 v^erifier la syntaxe, Ctrl+F9 ex^ecuter, ^Echap arr^xter F77C, ') +
       Acc('F8 / Maj+F8 erreur suivante / pr^ec^edente. '));
  LAdd(Acc('Ctrl+Z annuler, Ctrl+Y r^etablir, Ctrl+X/C/V presse-papiers, Ctrl+A tout s^electionner, ') +
       Acc('Ctrl+F rechercher, F3 suivant, Ctrl+H remplacer, Ctrl+G aller ^a la ligne. '));
  LAdd(Acc('Tab : colonne 7 puis de 3 en 3 (avec une s^election : indenter), Maj+Tab d^esindenter, ') +
       Acc('Ctrl+K commenter (C en colonne 1), Ctrl+U d^ecommenter, Ctrl+B parenth^gse correspondante, ') +
       Acc('Ins insertion/refrappe. '));
  LAdd(Acc('Ctrl+L unit^es de programme, F12 d^efinition du sous-programme (ou ^etiquette, ou INCLUDE), ') +
       Acc('Ctrl+E aller ^a l''^etiquette (r^ef^erence suivante depuis l''^etiquette), ') +
       Acc('Ctrl+J ouvrir le fichier INCLUDE. '));
  LAdd(Acc('Bouton 2 ou Maj+F10 : menu contextuel.'));
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Outils propres au Fortran : nom de fichier, unites de programme,      }
{ definition d'un sous-programme, etiquettes, fichiers INCLUDE,          }
{ exemples, renumerotation, code en majuscules                           }
{ ==================================================================== }

{ le nom (identificateur) qui commence en K dans S (blancs sautes) }
Function NameAt(Const S : String; K : LongInt) : String;
Var J : LongInt;
Begin
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  J := K;
  While (J <= Length(S)) And IsIdCh(S[J]) Do Inc(J);
  NameAt := Copy(S, K, J - K);
End;

{ nom de fichier propose pour le document W d'apres sa premiere unite :
  "PROGRAM BONJOUR" ou "SUBROUTINE ECHANG" -> BONJOUR.F, ECHANG.F (8
  caracteres au plus : noms 8.3 d'OS2-Zero) }
Function UnitFileName(W : LongInt) : String;
Var K : LongInt;
Begin
  UnitFileName := 'SANSNOM' + IStr(Wins[W].Untitled) + '.F';
  UnitScan(W);
  For K := 1 To UnN Do
    If UnKind[K] <> UK_MAIN Then
    Begin
      If UnName[K] <> '' Then UnitFileName := UpStr(Copy(UnName[K], 1, 8)) + '.F';
      Exit;
    End;
End;

{ colonne (1..) du debut de l'instruction de la ligne L }
Function StmtCol(W, L : LongInt) : LongInt;
Begin
  If OptFree Then StmtCol := StmtIndentOf(GetLine(W, L)) + 1
  Else StmtCol := STMTC + StmtIndentOf(GetLine(W, L)) + 1;
End;

{ aller a la ligne L de W, au debut de l'instruction (ou a la colonne
  du nom Nm s'il est sur la ligne) }
Procedure GoStmt(W, L : LongInt; Nm : String);
Var C : LongInt;
Begin
  C := 0;
  If Nm <> '' Then C := Pos(UpStr(Nm), UpStr(GetLine(W, L)));
  If C = 0 Then C := StmtCol(W, L);
  Activate(W);
  GotoLineCol(W, L + 1, C);
End;

{ unite de programme qui contient la ligne L de W : premiere et derniere
  ligne (toutes les lignes si le fichier n'a pas d'unite) }
Procedure UnitRange(W, L : LongInt; Var A, B : LongInt);
Var K : LongInt;
Begin
  UnitScan(W);
  A := 0; B := Wins[W].NLines - 1;
  For K := 1 To UnN Do
    If UnLine[K] <= L Then
    Begin
      A := UnLine[K];
      If K < UnN Then B := UnLine[K + 1] - 1 Else B := Wins[W].NLines - 1;
    End;
End;

{ --- Unites de programme (Ctrl+L) : liste ; Entree y va --- }
Procedure UnitsDlg;
Var Cl, K, W : LongInt; S : String;
Begin
  W := SrcWin;
  If (W < 0) Or (Wins[W].Caption <> '') Then
  Begin
    StatusMsg := Acc('Aucun source Fortran actif');
    RedrawStatus;
    Exit;
  End;
  UnitScan(W);
  If UnN = 0 Then
  Begin
    StatusMsg := Acc('Aucune unit^e de programme dans ') + DocTitle(W);
    RedrawStatus;
    Exit;
  End;
  CloseDlg;
  DlgMode := DM_UNITS;
  DlgWin := W;
  DlgFr := OpenBox('F7LIST', Acc('Unit^es de programme - ') + DocTitle(W), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := 1 To UnN Do
  Begin
    S := UnitKindName(UnKind[K]);
    If UnKind[K] <> UK_MAIN Then S := S + ' ' + UnName[K];
    S := Copy(S + Spaces(40), 1, 36) + 'ligne ' + IStr(UnLine[K] + 1);
    ListAdd(S);
    DlgItems[DlgNItems - 1] := IStr(UnLine[K]);
  End;
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Aller'));
  { l'unite qui contient le curseur est choisie d'avance }
  K := 0;
  While (K + 1 < UnN) And (UnLine[K + 2] <= Wins[W].CY) Do Inc(K);
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, K, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

{ --- Exemples (Fichier, Exemples) : C:\F77 ou D:\F77 --- }
Function ExamplesDir : String;
Begin
  If IsDir('C:\F77') Then ExamplesDir := 'C:\F77\'
  Else If IsDir('D:\F77') Then ExamplesDir := 'D:\F77\'
  Else ExamplesDir := '';
End;

{ premiere ligne de commentaire non vide du fichier N (sans le C) }
Function FileDescr(N : String) : String;
Var S, T : String; K : LongInt;
Begin
  FileDescr := '';
  If Not ROpen(N) Then Exit;
  K := 0;
  While (K < 12) And RLine(S) Do
  Begin
    { un exemple en UTF-8 : accents en page 850 }
    S := U8Line(S);
    If (S <> '') And ((S[1] = 'C') Or (S[1] = 'c') Or (S[1] = '*') Or (S[1] = '!')) Then
    Begin
      T := Trim(Copy(S, 2, 255));
      While (T <> '') And ((T[1] = '*') Or (T[1] = '-') Or (T[1] = '=')) Do T := Trim(Copy(T, 2, 255));
      If T <> '' Then
      Begin
        FileDescr := T;
        Break;
      End;
    End
    Else If Trim(S) <> '' Then Break;
    Inc(K);
  End;
  RClose;
End;

Procedure ExamplesDlg;
Var Cl : LongInt; D, N, E, T, B : String; SR : SearchRec;
Begin
  D := ExamplesDir;
  If D = '' Then
  Begin
    ShowMsg(Acc('Les exemples (r^epertoire C:\F77 ou D:\F77) sont introuvables.'), 'Exemples',
            MB_OK Or MB_INFORMATION);
    Exit;
  End;
  CloseDlg;
  DlgMode := DM_EXAMPLES;
  DlgFr := OpenBox('F7LIST', 'Exemples Fortran 77 - ' + Copy(D, 1, Length(D) - 1), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  FindFirst(D + '*.*', AnyFile, SR);
  While (DosError = 0) And (DlgNItems < 500) Do
  Begin
    N := UpStr(SR.Name);
    E := ExtOf(N);
    If ((SR.Attr And Directory) = 0) And (IsF77Src(N) Or (E = '.F7P')) Then
    Begin
      { "BONJOUR - premier programme" : le nom n'est pas repete }
      T := FileDescr(D + N);
      B := Copy(N, 1, Pos('.', N + '.') - 1);
      If UpStr(Copy(T, 1, Length(B) + 3)) = B + ' - ' Then Delete(T, 1, Length(B) + 3)
      Else If UpStr(Copy(T, 1, Length(N) + 3)) = N + ' - ' Then Delete(T, 1, Length(N) + 3);
      ListAdd(Copy(N + Spaces(14), 1, 13) + Copy(T, 1, 40));
      DlgItems[DlgNItems - 1] := D + N;
    End;
    FindNext(SR);
  End;
  If DlgNItems = 0 Then ListAdd(Acc('(aucun source .F dans ') + D + ')');
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Ouvrir'));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

{ --- etiquettes --- }

{ aller a la ligne etiquetee Lbl de l'unite qui contient le curseur }
Function GoLabelTo(W : LongInt; Lbl : String) : Boolean;
Var A, B, K, V, E : LongInt;
Begin
  GoLabelTo := False;
  Val(Lbl, V, E);
  If (E <> 0) Or (V <= 0) Then Exit;
  Lbl := IStr(V);
  UnitRange(W, Wins[W].CY, A, B);
  For K := A To B Do
    If LabelOf(GetLine(W, K)) = Lbl Then
    Begin
      GoStmt(W, K, '');
      StatusMsg := Acc('^Etiquette ') + Lbl + ' : ligne ' + IStr(K + 1);
      RedrawStatus;
      GoLabelTo := True;
      Exit;
    End;
  StatusMsg := Acc('^Etiquette ') + Lbl + Acc(' introuvable dans cette unit^e de programme');
  RedrawStatus;
End;

{ colonne (1..) d'une reference numerique a l'etiquette Lbl dans la
  ligne L (nombre entier hors chaine et commentaire) ; 0 : aucune }
Function LabelRefCol(W, L : LongInt; Const Lbl : String) : LongInt;
Var S : String; K, J, V, E, A : LongInt;
Begin
  LabelRefCol := 0;
  S := GetLine(W, L);
  If Not IsCodeLine(W, L) Then Exit;
  Dummy := LexLine(S, StateAt(W, L), True);
  If OptFree Then A := 1 Else A := STMTC + 1;
  K := A;
  While K <= MinI(Length(S), 256) Do
  Begin
    If IsDigit(S[K]) And ((Col[K] = C_NUM) Or (Col[K] = C_TEXT)) And ((K = A) Or Not IsIdCh(S[K - 1]) Or
       (Col[K - 1] = C_KW)) Then
    Begin
      J := K;
      While (J < Length(S)) And IsDigit(S[J + 1]) Do Inc(J);
      If (J = Length(S)) Or (S[J + 1] <> '.') Then
      Begin
        Val(Copy(S, K, J - K + 1), V, E);
        If (E = 0) And (IStr(V) = Lbl) Then
        Begin
          LabelRefCol := K;
          Exit;
        End;
      End;
      K := J + 1;
    End
    Else Inc(K);
  End;
End;

{ Ctrl+E : sur une etiquette citee (GO TO 100) : la ligne etiquetee ;
  sur l'etiquette d'une ligne : la reference suivante dans l'unite }
Procedure GoLabel(W : LongInt);
Var S, Lb, Wd : String; A, B, K, L, C, N : LongInt; OnDef : Boolean;
Begin
  If (W < 0) Or (Wins[W].Caption <> '') Then Exit;
  S := GetLine(W, Wins[W].CY);
  Lb := LabelOf(S);
  If OptFree Then OnDef := (Lb <> '') And (Wins[W].CX <= IndentOf(S) + Length(Lb))
  Else OnDef := (Lb <> '') And (Wins[W].CX < 5);
  If OnDef Then
  Begin
    UnitRange(W, Wins[W].CY, A, B);
    N := B - A + 1;
    L := Wins[W].CY;
    For K := 1 To N Do
    Begin
      L := L + 1;
      If L > B Then L := A;
      If L = Wins[W].CY Then Continue;
      C := LabelRefCol(W, L, Lb);
      If C > 0 Then
      Begin
        Activate(W);
        GotoLineCol(W, L + 1, C);
        StatusMsg := Acc('R^ef^erence ^a l''^etiquette ') + Lb + ' : ligne ' + IStr(L + 1);
        RedrawStatus;
        Exit;
      End;
    End;
    StatusMsg := Acc('L''^etiquette ') + Lb + Acc(' n''est cit^ee nulle part dans cette unit^e');
    RedrawStatus;
    Exit;
  End;
  Wd := WordAt(W, False);
  { GOTO100 : l'etiquette collee au mot-cle }
  If (Wd <> '') And Not IsDigit(Wd[1]) Then
  Begin
    K := Length(Wd);
    While (K > 0) And IsDigit(Wd[K]) Do Dec(K);
    If (K < Length(Wd)) And ((UpStr(Copy(Wd, 1, K)) = 'GOTO') Or (UpStr(Copy(Wd, 1, K)) = 'DO')) Then
      Wd := Copy(Wd, K + 1, 255);
  End;
  If (Wd <> '') And IsDigit(Wd[1]) Then
  Begin
    For K := 1 To Length(Wd) Do
      If Not IsDigit(Wd[K]) Then Wd := '';
    If Wd <> '' Then
    Begin
      If GoLabelTo(W, Wd) Then ;
      Exit;
    End;
  End;
  StatusMsg := Acc('Placez le curseur sur une ^etiquette (GO TO 100, FMT=20, DO 10...)');
  RedrawStatus;
End;

{ --- fichiers INCLUDE --- }

{ nom du fichier de l'instruction INCLUDE 'NOM' de la ligne S ('' :
  aucune) }
Function IncludeName(Const S : String) : String;
Var U : String; P, Q : LongInt; Ch : Char;
Begin
  IncludeName := '';
  If IsCommentLine(S) Then Exit;
  U := UpStr(S);
  P := Pos('INCLUDE', U);
  If P = 0 Then Exit;
  If Trim(Copy(S, 1, P - 1)) <> '' Then
    If OptFree Or (Trim(Copy(S, STMTC + 1, P - STMTC - 1)) <> '') Then Exit;
  P := P + 7;
  While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
  If P > Length(S) Then Exit;
  Ch := S[P];
  If (Ch <> '''') And (Ch <> '"') Then Exit;
  Q := P + 1;
  While (Q <= Length(S)) And (S[Q] <> Ch) Do Inc(Q);
  IncludeName := Trim(Copy(S, P + 1, Q - P - 1));
End;

{ chemin du fichier INCLUDE N cite par le document W : repertoire du
  source, repertoires /I: (Options et fichiers ouverts), C:\F77 }
Function FindInclude(W : LongInt; N : String) : String;
Var D, T : String; K : LongInt;
Begin
  FindInclude := '';
  If (Length(N) > 2) And ((N[2] = ':') Or (N[1] = '\')) Then
  Begin
    If FileExists(N) Then FindInclude := UpStr(FullPath(N));
    Exit;
  End;
  If Wins[W].FileName <> '' Then D := DirOf(Wins[W].FileName) Else D := WorkDir;
  If FileExists(D + N) Then
  Begin
    FindInclude := UpStr(FullPath(D + N));
    Exit;
  End;
  CompDir := D;
  D := IncList + ';' + ExamplesDir;
  While D <> '' Do
  Begin
    K := Pos(';', D);
    If K = 0 Then K := Length(D) + 1;
    T := Trim(Copy(D, 1, K - 1));
    Delete(D, 1, K);
    If T = '' Then Continue;
    If T[Length(T)] <> '\' Then T := T + '\';
    If FileExists(T + N) Then
    Begin
      FindInclude := UpStr(FullPath(T + N));
      Exit;
    End;
  End;
End;

Procedure OpenInclude(W : LongInt);
Var N, P : String;
Begin
  If (W < 0) Or (Wins[W].Caption <> '') Then Exit;
  N := IncludeName(GetLine(W, Wins[W].CY));
  If N = '' Then
  Begin
    StatusMsg := Acc('Pas d''instruction INCLUDE ''fichier'' sur cette ligne');
    RedrawStatus;
    Exit;
  End;
  P := FindInclude(W, N);
  If P = '' Then
  Begin
    StatusMsg := Acc('Fichier INCLUDE introuvable : ') + N + Acc(' (r^epertoire du source, /I:, C:\F77)');
    RedrawStatus;
    Exit;
  End;
  OpenAny(P);
End;

{ --- definition d'un sous-programme (F12) --- }

{ chercher l'unite Nm dans le document W ; Vrai : trouvee (et atteinte) }
Function DefInDoc(W : LongInt; Const Nm : String) : Boolean;
Var K : LongInt;
Begin
  DefInDoc := False;
  UnitScan(W);
  For K := 1 To UnN Do
    If (UnKind[K] <> UK_MAIN) And (UnName[K] = Nm) Then
    Begin
      GoStmt(W, UnLine[K], Nm);
      StatusMsg := UnitKindName(UnKind[K]) + ' ' + Nm + ' : ' + DocTitle(W) + ', ligne ' + IStr(UnLine[K] + 1);
      RedrawStatus;
      DefInDoc := True;
      Exit;
    End;
End;

{ chercher l'unite Nm dans le fichier N (non ouvert) ; trouvee : ouvert
  et atteint }
Function DefInFile(Const N, Nm : String) : Boolean;
Var K, W, L : LongInt;
Begin
  DefInFile := False;
  If Not FileUnitScan(N) Then Exit;
  L := -1;
  For K := 1 To UnN Do
    If (UnKind[K] <> UK_MAIN) And (UnName[K] = Nm) Then L := UnLine[K];
  If L < 0 Then Exit;
  W := OpenDoc(N, True);
  If W < 0 Then Exit;
  DefInFile := DefInDoc(W, Nm);
End;

Procedure GoDefinition(W : LongInt);
Var Nm, D, N, E : String; K, Cnt : LongInt; SR : SearchRec;
Begin
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Then Exit;
  If IncludeName(GetLine(W, Wins[W].CY)) <> '' Then
  Begin
    OpenInclude(W);
    Exit;
  End;
  Nm := UpStr(WordAt(W, False));
  If Nm = '' Then
  Begin
    StatusMsg := Acc('Placez le curseur sur le nom d''un sous-programme (CALL X) ou sur une ^etiquette');
    RedrawStatus;
    Exit;
  End;
  If IsDigit(Nm[1]) Or (((Copy(Nm, 1, 4) = 'GOTO') Or (Copy(Nm, 1, 2) = 'DO')) And IsDigit(Nm[Length(Nm)])) Then
  Begin
    GoLabel(W);
    Exit;
  End;
  { le fichier actif, puis les autres fichiers ouverts }
  If DefInDoc(W, Nm) Then Exit;
  For K := 0 To MAXWIN - 1 Do
    If (K <> W) And Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].Caption = '') Then
      If DefInDoc(K, Nm) Then Exit;
  { NOM.F, NOM.FOR, NOM.F77 du repertoire, puis tous ses sources }
  If Wins[W].FileName <> '' Then D := DirOf(Wins[W].FileName) Else D := DlgDir;
  If D <> '' Then
  Begin
    For K := 1 To 3 Do
    Begin
      If K = 1 Then E := '.F' Else If K = 2 Then E := '.FOR' Else E := '.F77';
      N := D + Copy(Nm, 1, 8) + E;
      If (FindDoc(N) < 0) And FileExists(N) Then
        If DefInFile(N, Nm) Then Exit;
    End;
    Cnt := 0;
    FindFirst(D + '*.*', AnyFile, SR);
    While (DosError = 0) And (Cnt < 64) Do
    Begin
      N := D + UpStr(SR.Name);
      If ((SR.Attr And Directory) = 0) And IsF77Src(N) And (FindDoc(N) < 0) Then
      Begin
        Inc(Cnt);
        If DefInFile(N, Nm) Then Exit;
      End;
      FindNext(SR);
    End;
  End;
  If IsIntrinsic(Nm) Then
    StatusMsg := Nm + Acc(' est une fonction intrins^gque du Fortran (Aide, Fonctions intrins^gques)')
  Else If IsF77Kw(Nm) Then
    StatusMsg := Nm + Acc(' est une instruction du Fortran (Aide, Instructions et types)')
  Else
    StatusMsg := Acc('D^efinition de ') + Nm + Acc(' introuvable (fichiers ouverts, ') + D + Acc(')');
  RedrawStatus;
End;

{ --- Renumeroter les etiquettes ---
  Pour chaque unite de programme, les etiquettes definies recoivent 10,
  20, 30... dans l'ordre des lignes ; les references sont trouvees dans
  le texte comprime de chaque instruction (lignes de suite comprises),
  dont chaque caractere garde sa ligne et sa colonne (RnLn, RnCo). }
Const MAXLB = 400;
Var
  LbOld, LbNew : Array[1..MAXLB] Of String[6];
  LbN : LongInt;
  RnTx : String;                       { instruction comprimee, en majuscules }
  RnLn, RnCo : Array[1..255] Of LongInt;
  RfPos, RfLen : Array[1..64] Of LongInt;
  RfN : LongInt;

Function NewLabel(Const Old : String) : String;
Var K : LongInt;
Begin
  NewLabel := '';
  For K := 1 To LbN Do
    If LbOld[K] = Old Then
    Begin
      NewLabel := LbNew[K];
      Exit;
    End;
End;

Procedure RfAdd(P, L : LongInt);
Begin
  If (L <= 0) Or (RfN >= 64) Then Exit;
  Inc(RfN);
  RfPos[RfN] := P; RfLen[RfN] := L;
End;

{ suite de chiffres en P de RnTx : longueur (0 : aucun chiffre) }
Function DigitsAt(P : LongInt) : LongInt;
Var J : LongInt;
Begin
  J := P;
  While (J <= Length(RnTx)) And IsDigit(RnTx[J]) Do Inc(J);
  DigitsAt := J - P;
End;

{ liste d'etiquettes entre parentheses a partir de P (RnTx[P] = '(') :
  (10, 20, 30) }
Procedure RfList(P : LongInt);
Var Q, N : LongInt;
Begin
  Q := MatchParen(RnTx, P);
  If Q = 0 Then Exit;
  Inc(P);
  While P < Q Do
  Begin
    N := DigitsAt(P);
    If (N > 0) And ((RnTx[P + N] = ',') Or (P + N = Q)) Then RfAdd(P, N);
    While (P < Q) And (RnTx[P] <> ',') Do Inc(P);
    Inc(P);
  End;
End;

{ liste de controle d'une entree-sortie (RnTx[P] = '(') : FMT=, ERR=,
  END= et, pour READ et WRITE, le deuxieme element sans nom }
Procedure RfCtl(P : LongInt; Positional : Boolean);
Var Q, I, K, D, N : LongInt; It : String;
Begin
  Q := MatchParen(RnTx, P);
  If Q = 0 Then Exit;
  I := 0;
  K := P + 1;
  While K < Q Do
  Begin
    { element de K a la virgule suivante (profondeur 1) }
    D := 0;
    N := K;
    While (N < Q) And Not ((RnTx[N] = ',') And (D = 0)) Do
    Begin
      If RnTx[N] = '(' Then Inc(D) Else If RnTx[N] = ')' Then Dec(D);
      Inc(N);
    End;
    Inc(I);
    It := Copy(RnTx, K, N - K);
    If (Copy(It, 1, 4) = 'FMT=') Or (Copy(It, 1, 4) = 'ERR=') Or (Copy(It, 1, 4) = 'END=') Then
    Begin
      If DigitsAt(K + 4) = Length(It) - 4 Then RfAdd(K + 4, Length(It) - 4);
    End
    Else If Positional And (I = 2) And (It <> '') And (DigitsAt(K) = Length(It)) Then RfAdd(K, Length(It));
    K := N + 1;
  End;
End;

{ references aux etiquettes dans RnTx a partir de P (instruction sans
  son etiquette) }
Procedure RfStmt(P : LongInt);
Var Q, N, D, K : LongInt; R, L : String;
Begin
  R := Copy(RnTx, P, 255);
  If Copy(R, 1, 3) = 'IF(' Then
  Begin
    Q := MatchParen(RnTx, P + 2);
    If Q = 0 Then Exit;
    { IF arithmetique : trois etiquettes, sinon IF logique : l'instruction }
    K := Q + 1;
    N := DigitsAt(K);
    If (N > 0) And (K + N <= Length(RnTx)) And (RnTx[K + N] = ',') Then
    Begin
      D := 0;
      While (K <= Length(RnTx)) And (D < 3) Do
      Begin
        N := DigitsAt(K);
        If N = 0 Then Break;
        RfAdd(K, N);
        Inc(D);
        K := K + N + 1;
      End;
    End
    Else If Copy(RnTx, Q + 1, 255) <> 'THEN' Then RfStmt(Q + 1);
    Exit;
  End;
  If Copy(R, 1, 4) = 'GOTO' Then
  Begin
    K := P + 4;
    N := DigitsAt(K);
    If N > 0 Then RfAdd(K, N)
    Else If Copy(RnTx, K, 1) = '(' Then RfList(K)
    Else
    Begin
      { GO TO assigne : GO TO L, (10, 20) }
      While (K <= Length(RnTx)) And IsIdCh(RnTx[K]) Do Inc(K);
      If Copy(RnTx, K, 1) = ',' Then Inc(K);
      If Copy(RnTx, K, 1) = '(' Then RfList(K);
    End;
    Exit;
  End;
  If DoLabel(R, L) Then
  Begin
    If L <> '' Then RfAdd(P + 2, DigitsAt(P + 2));
    Exit;
  End;
  If Copy(R, 1, 6) = 'ASSIGN' Then
  Begin
    N := DigitsAt(P + 6);
    If (N > 0) And (Copy(RnTx, P + 6 + N, 2) = 'TO') Then RfAdd(P + 6, N);
    Exit;
  End;
  If (Copy(R, 1, 5) = 'PRINT') Or ((Copy(R, 1, 4) = 'READ') And (Copy(R, 5, 1) <> '(')) Then
  Begin
    If Copy(R, 1, 5) = 'PRINT' Then K := P + 5 Else K := P + 4;
    N := DigitsAt(K);
    If (N > 0) And ((K + N > Length(RnTx)) Or (RnTx[K + N] = ',')) Then RfAdd(K, N);
    Exit;
  End;
  If (Copy(R, 1, 5) = 'READ(') Or (Copy(R, 1, 6) = 'WRITE(') Then
  Begin
    RfCtl(P + Pos('(', R) - 1, True);
    Exit;
  End;
  If (Copy(R, 1, 5) = 'OPEN(') Or (Copy(R, 1, 6) = 'CLOSE(') Or (Copy(R, 1, 8) = 'INQUIRE(') Or
     (Copy(R, 1, 7) = 'REWIND(') Or (Copy(R, 1, 10) = 'BACKSPACE(') Or (Copy(R, 1, 8) = 'ENDFILE(') Then
  Begin
    RfCtl(P + Pos('(', R) - 1, False);
    Exit;
  End;
  If (Copy(R, 1, 4) = 'CALL') And (Pos('(', R) > 0) Then
  Begin
    { retours multiples : CALL SP(A, *10, *20) }
    Q := P + Pos('(', R) - 1;
    K := MatchParen(RnTx, Q);
    If K = 0 Then Exit;
    For D := Q + 1 To K - 1 Do
      If ((RnTx[D] = '*') Or (RnTx[D] = '&')) And ((RnTx[D - 1] = '(') Or (RnTx[D - 1] = ',')) Then
      Begin
        N := DigitsAt(D + 1);
        If (N > 0) And ((RnTx[D + 1 + N] = ',') Or (D + 1 + N = K)) Then RfAdd(D + 1, N);
      End;
  End;
End;

{ texte comprime de l'instruction qui commence a la ligne L (RnTx, RnLn,
  RnCo) ; rend la derniere ligne de l'instruction }
Function RnBuild(W, L : LongInt) : LongInt;
Var K, J, A, B, Last, N : LongInt; S : String;
Begin
  RnTx := '';
  Last := L;
  K := L;
  N := 0;
  While (K < Wins[W].NLines) And (N < 60) Do
  Begin
    S := GetLine(W, K);
    If K > L Then
    Begin
      If OptFree Then
      Begin
        If Not EndsAmp(W, Last) Then Break;
        If Not IsCodeLine(W, K) Then
        Begin
          Inc(K);
          Continue;
        End;
      End
      Else
      Begin
        If IsBlankLine(S) Or IsCommentLine(S) Then
        Begin
          Inc(K);
          Inc(N);
          Continue;
        End;
        If Not IsContLine(S) Then Break;
      End;
    End;
    Dummy := LexLine(S, StateAt(W, K), True);
    If OptFree Then
    Begin
      A := 1; B := Length(S);
    End
    Else
    Begin
      A := STMTC + 1; B := MinI(Length(S), ENDC);
    End;
    For J := A To B Do
      If (S[J] <> ' ') And (Col[J] <> C_STR) And (Col[J] <> C_CMT) And (Col[J] <> C_LABEL) And
         (Col[J] <> C_CONT) And (Col[J] <> C_SEQ) And (Length(RnTx) < 255) Then
      Begin
        RnTx := RnTx + UpCase(S[J]);
        RnLn[Length(RnTx)] := K;
        RnCo[Length(RnTx)] := J;
      End;
    Last := K;
    Inc(K);
    Inc(N);
  End;
  RnBuild := Last;
End;

{ la ligne avec l'etiquette (colonnes 1 a 5) remplacee par New ; une
  etiquette qui commencait en colonne 1 reste a gauche, sinon elle est
  calee sur la colonne 5 }
Function PutLabel(Const S, New : String) : String;
Var K : LongInt; R, T : String;
Begin
  If OptFree Then
  Begin
    K := IndentOf(S);
    T := Copy(S, K + 1, 255);
    While (T <> '') And IsDigit(T[1]) Do Delete(T, 1, 1);
    PutLabel := Spaces(K) + New + T;
    Exit;
  End;
  R := PadTo(S, 5);
  If R[1] <> ' ' Then T := Copy(New + '     ', 1, 5)
  Else T := Copy(Spaces(5), 1, 5 - Length(New)) + New;
  PutLabel := T + Copy(R, 6, 255);
End;

{ Outils, Renumeroter les etiquettes ; rend le nombre d'etiquettes
  changees (Long : lignes d'instruction qui depassent la colonne 72) }
Function Renumber(W : LongInt; Var Long : LongInt) : LongInt;
Var U, A, B, K, L, E, I, J, Changed : LongInt; S, Lb, Nw, Txt : String;
Begin
  Renumber := 0;
  Long := 0;
  If (W < 0) Or Not CanEdit(W) Then Exit;
  UndoBegin(W, False);
  Changed := 0;
  UnitScan(W);
  { les unites sont relues apres chaque changement de ligne : les numeros
    de ligne ne bougent pas (une etiquette ne cree pas de ligne) }
  For U := 0 To UnN Do
  Begin
    If UnN = 0 Then
    Begin
      If U > 0 Then Break;
      A := 0; B := Wins[W].NLines - 1;
    End
    Else
    Begin
      If U = 0 Then Continue;
      A := UnLine[U];
      If U < UnN Then B := UnLine[U + 1] - 1 Else B := Wins[W].NLines - 1;
    End;
    { etiquettes definies dans l'unite, dans l'ordre }
    LbN := 0;
    For K := A To B Do
    Begin
      Lb := LabelOf(GetLine(W, K));
      If (Lb <> '') And (LbN < MAXLB) And (NewLabel(Lb) = '') Then
      Begin
        Inc(LbN);
        LbOld[LbN] := Lb;
        LbNew[LbN] := IStr(LbN * 10);
      End;
    End;
    If LbN = 0 Then Continue;
    If LbN * 10 > 99999 Then Continue;
    { references, instruction par instruction (de la fin vers le debut
      de chaque instruction : les colonnes restent justes) }
    K := A;
    While K <= B Do
    Begin
      S := GetLine(W, K);
      If Not IsCodeLine(W, K) Or IsContLine(S) Then
      Begin
        Inc(K);
        Continue;
      End;
      L := RnBuild(W, K);
      RfN := 0;
      If RnTx <> '' Then RfStmt(1);
      For I := RfN DownTo 1 Do
      Begin
        Txt := Copy(RnTx, RfPos[I], RfLen[I]);
        Val(Txt, J, E);
        If E <> 0 Then Continue;
        Nw := NewLabel(IStr(J));
        If (Nw = '') Or (Nw = Txt) Then Continue;
        { les chiffres doivent etre cote a cote sur une meme ligne }
        If (RnLn[RfPos[I]] <> RnLn[RfPos[I] + RfLen[I] - 1]) Or
           (RnCo[RfPos[I] + RfLen[I] - 1] - RnCo[RfPos[I]] <> RfLen[I] - 1) Then Continue;
        S := GetLine(W, RnLn[RfPos[I]]);
        S := Copy(S, 1, RnCo[RfPos[I]] - 1) + Nw + Copy(S, RnCo[RfPos[I]] + RfLen[I], 255);
        SetLine(W, RnLn[RfPos[I]], S);
      End;
      { l'etiquette de la ligne }
      S := GetLine(W, K);
      Lb := LabelOf(S);
      If Lb <> '' Then
      Begin
        Nw := NewLabel(Lb);
        If (Nw <> '') And (Nw <> Lb) Then
        Begin
          SetLine(W, K, PutLabel(S, Nw));
          Inc(Changed);
        End
        Else If (Nw <> '') And (Trim(Copy(S, 1, 5)) <> Nw) And Not OptFree Then
          SetLine(W, K, PutLabel(S, Nw));
      End;
      K := L + 1;
    End;
  End;
  { lignes d'instruction trop longues (format fixe) }
  If Not OptFree Then
    For K := 0 To Wins[W].NLines - 1 Do
    Begin
      S := TrimR(GetLine(W, K));
      If (Length(S) > ENDC) And IsCodeLine(W, K) And (LineLen(W, K) > ENDC) And
         (Pos('!', S) = 0) Then Inc(Long);
    End;
  ClampCursor(W);
  Renumber := Changed;
End;

{ Outils, Code en MAJUSCULES : les lettres du code (hors chaines,
  commentaires et colonnes 73 a 80) passent en majuscules ; une seule
  action pour Annuler ; rend le nombre de lignes changees }
Function UpcaseCode(W : LongInt) : LongInt;
Var K, J, N, St, St2 : LongInt; S, T : String;
Begin
  UpcaseCode := 0;
  If (W < 0) Or Not CanEdit(W) Then Exit;
  UndoBegin(W, False);
  N := 0;
  St := ST_NORMAL;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    St2 := LexLine(S, St, True);
    T := S;
    For J := 1 To MinI(Length(T), 256) Do
      If (T[J] >= 'a') And (T[J] <= 'z') And (Col[J] <> C_STR) And (Col[J] <> C_CMT) And (Col[J] <> C_SEQ) Then
        T[J] := UpCase(T[J]);
    If T <> S Then
    Begin
      SetLine(W, K, T);
      Inc(N);
    End;
    St := St2;
  End;
  UpcaseCode := N;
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

{ Fichier, Encodage (sources UTF-8) : l'encodage de l'enregistrement de W
  (le texte ne change pas ; le fichier est marque modifie) }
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

{ ouvrir un source ou un projet (.F7P) ; un document vide sans nom et non
  modifie laisse sa place }
Procedure OpenAny(N : String);
Var W, K : LongInt;
Begin
  N := Trim(N);
  If N = '' Then Exit;
  If ExtOf(N) = '.F7P' Then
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
  If Not HasExt(N) Then N := N + '.F7P';
  W := SrcWin;
  If (W >= 0) And (Wins[W].FileName <> '') Then D := DirOf(Wins[W].FileName) Else D := DlgDir;
  If (Length(N) < 2) Or ((N[2] <> ':') And (N[1] <> '\')) Then N := D + N;
  N := FullPath(N);
  ProjName := N; ProjN := 0; ProjOut := ''; ProjMain := '';
  If (W >= 0) And (Wins[W].FileName <> '') And IsF77File(Wins[W].FileName) Then
  Begin
    ProjN := 1;
    ProjF[1] := Wins[W].FileName;
    If DocModKind(W) = MD_PROGRAM Then ProjMain := ProjF[1];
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
    If AskYesNo(Acc('F77C compile encore. L''arr^xter et quitter ?'), PRODUCT, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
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
Var W, K, N : LongInt;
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
    CM_PNEW : OpenInput(DM_PNEW, 'Nouveau projet', Acc('Nom du projet (.F7P) :'), 'PROJET.F7P');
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
    CM_HELP : ShowTextWin('Aide de Fortran 77 Developer', 'AIDE');
    CM_KEYS : ShowKeys;
    CM_HELPOPT : ShowTextWin('Le compilateur F77C', 'OPT');
    CM_LIBS : ShowTextWin(Acc('Fonctions intrins^gques'), 'INTR');
    CM_LANG : ShowTextWin('Instructions et types du Fortran 77', 'LANG');
    CM_FMTHELP : ShowTextWin(Acc('FORMAT et entr^ees-sorties'), 'FMT');
    CM_EXAMPLES : ExamplesDlg;
    CM_UNITS : UnitsDlg;
    CM_GODEF : If SrcWin >= 0 Then GoDefinition(SrcWin);
    CM_GOLABEL : If SrcWin >= 0 Then GoLabel(SrcWin);
    CM_GOINC : If SrcWin >= 0 Then OpenInclude(SrcWin);
    CM_FREEFORM :
      Begin
        SetFreeForm(Not OptFree);
        IniSave;
        If OptFree Then StatusMsg := Acc('Format libre (/FREE) : ! commentaire, & suite, pas de colonnes')
        Else StatusMsg := Acc('Format fixe : ^etiquette 1-5, suite en 6, instruction 7-72');
        Redraw;
      End;
    CM_AUTOUP :
      Begin
        OptUpper := Not OptUpper;
        IniSave;
        If OptUpper Then StatusMsg := Acc('Majuscules automatiques : le code tap^e passe en MAJUSCULES')
        Else StatusMsg := 'Majuscules automatiques : non';
        RedrawStatus;
      End;
    CM_UPCASE :
      If (W >= 0) And CanEdit(W) Then
      Begin
        K := UpcaseCode(W);
        StatusMsg := IStr(K) + Acc(' ligne(s) de code mise(s) en MAJUSCULES (cha^ines et commentaires inchang^es)');
        ClampCursor(W);
        Redraw;
      End;
    CM_RENUM :
      If (W >= 0) And CanEdit(W) Then
      Begin
        K := Renumber(W, N);
        If K = 0 Then StatusMsg := Acc('Aucune ^etiquette ^a renum^eroter (d^ej^a 10, 20, 30...)')
        Else StatusMsg := IStr(K) + Acc(' ^etiquette(s) renum^erot^ee(s) : 10, 20, 30... dans chaque unit^e (Ctrl+Z annule)');
        If N > 0 Then StatusMsg := StatusMsg + ' ; ' + IStr(N) + Acc(' ligne(s) d^epassent la colonne 72');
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
    If (Id >= CM_TPL0) And (Id < CM_TPL0 + 8) Then NewFromTpl(Id - CM_TPL0 + 1)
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
        'L' : Begin Command(CM_UNITS); Exit; End;
        'E' : Begin Command(CM_GOLABEL); Exit; End;
        'J' : Begin Command(CM_GOINC); Exit; End;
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
        { aucune boite d'F77DEV ouverte : la fenetre principale est active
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

{ classes des caracteres d'une ligne coloree : . texte, k instruction ou
  mot-cle, t fonction intrinseque, s chaine (ou Hollerith), n nombre,
  c commentaire, o operateur entre points, f descripteur de FORMAT,
  l etiquette, u caractere de suite, z colonnes 73 et plus ; St : etat
  du lexeur au debut de la ligne }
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
    Else If Col[K] = C_OPER Then R := R + 'o'
    Else If Col[K] = C_FMT Then R := R + 'f'
    Else If Col[K] = C_LABEL Then R := R + 'l'
    Else If Col[K] = C_CONT Then R := R + 'u'
    Else If Col[K] = C_SEQ Then R := R + 'z'
    Else R := R + '.';
  ColClassSt := R;
End;

Procedure TColSt(S : String; St : LongInt; Exp : String);
Var R : String;
Begin
  R := ColClassSt(S, St);
  TCheck('couleur [' + Copy(S, 1, 40) + ']', R = Exp, 'obtenu ' + R + ', attendu ' + Exp);
End;

Procedure TCol(S : String; Exp : String);
Begin
  TColSt(S, ST_NORMAL, Exp);
End;

Function Rep(C : Char; N : LongInt) : String;
Var S : String;
Begin
  S := '';
  While Length(S) < N Do S := S + C;
  Rep := S;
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

Procedure TErase(N : String);
Var F : File;
Begin
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  If IOResult <> 0 Then ;
End;

{ --- essais des sources UTF-8 (methode de C++ Developer) --- }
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


{ sources UTF-8 dans l'editeur : detection, conversion, aller-retour
  sans perte (fichiers ecrits dans le repertoire de travail), puis les
  fichiers de C:\U8 s'il existe (ouverts puis enregistres a l'identique) }
Procedure TestUtf8;
Var W, K, Ok, NF : LongInt; S, T, D, E : String; Fd : Boolean; Sr : SearchRec;
Begin
  OptFree := False;
  RuFree := False;
  S := 'd'#$C3#$A9'p';
  TCheck('UTF-8 : detection', U8Valid(LongInt(@S[1]), Length(S), Fd) And Fd, '');
  S := 'd'#130'p'#138;
  TCheck('UTF-8 : page 850 refusee', Not U8Valid(LongInt(@S[1]), Length(S), Fd), '');
  S := 'X := 1;';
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
  D := ExpandTabs('// '#201#205#187' 5 E ?'#9'x');
  TCheck('UTF-8 -> page 850 : cadre, euro, fleche, tabulation', (T = D) And (Ok = 2) And
         (K = 14), T + ' ' + IStr(Ok) + ' ' + IStr(K));
  D := WorkDir + 'U8TEST.FOR';
  S := 'C d'#$C3#$A9'pendance '#$C3#$A8' '#$C3#$A0' '#$C3#$A7' '#$C3#$B4#10 +
       'C '#$E2#$95#$94#$E2#$95#$90#$E2#$95#$97' cadre'#10 +
       '      PRIX = 5 ! 5 '#$E2#$82#$AC' '#$E2#$86#$92' total'#10 +
       #$09'WRITE (*,*) ''x''  '#10 + '      END'#10;
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('ouverture : UTF-8 detecte', (Wins[W].Enc = EN_UTF8) And (Wins[W].NLines = 5) And (Wins[W].LosTot = 2) And
           (Wins[W].Eol = OE_LF) And Not Wins[W].NoFinalEol, EncName(Wins[W].Enc) + ' ' + IStr(Wins[W].NLines));
    TCheck('ouverture : accents en page 850', GetLine(W, 0) = 'C d'#$82'pendance '#$8A' '#$85' '#$87' '#$93, GetLine(W, 0));
    TCheck('ouverture : cadre et caracteres hors 850', (GetLine(W, 1) = 'C '#$C9#$CD#$BB' cadre') And
           (GetLine(W, 2) = '      PRIX = 5 ! 5 E ? total') And (GetLine(W, 3) = ExpandTabs(#$09'WRITE (*,*) ''x''  ')), GetLine(W, 2));
    T := WorkDir + 'U8TEST2.FOR';
    TCheck('enregistrer sans modification : fichier identique', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), IStr(SaveLost));
    { une autre ligne modifiee : euro et fleche survivent }
    SetLine(W, 4, '      END ! fin');
    S := Copy(S, 1, Length(S) - 10) + '      END ! fin'#10;
    TCheck('autre ligne modifiee : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And (SaveLost = 0), TReadRaw(T));
    { la ligne de l'euro modifiee ailleurs (debut) : gardes aussi }
    SetLine(W, 2, '      COUT = 5 ! 5 E ? total');
    K := Pos('      PRIX = 5 ', S);
    S := Copy(S, 1, K - 1) + '      COUT' + Copy(S, K + 10, 255);
    TCheck('meme ligne modifiee ailleurs : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), TReadRaw(T));
    { ligne a tabulation modifiee : la tabulation et les espaces de fin restent }
    E := ExpandTabs(#$09'WRITE (*,*) ''y''  ');
    SetLine(W, 3, E);
    K := Pos(#$09'WRITE (*,*) ''x', S);
    S := Copy(S, 1, K + 13) + 'y' + Copy(S, K + 15, 255);
    TCheck('tabulation gardee dans une ligne modifiee', SaveFile(W, T) And (TReadRaw(T) = S), TReadRaw(T));
    { ligne effacee puis remise (Annuler) : reprise du fichier d'origine }
    D := GetLine(W, 2);
    DocDel(W, 2);
    If DocIns(W, 2, D) Then ;
    TCheck('ligne effacee puis remise : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), IStr(SaveLost));
    { ligne effacee : perte annoncee (2 caracteres) }
    DocDel(W, 2);
    TCheck('ligne effacee : perte annoncee', SaveFile(W, T) And (SaveLost = 2) And (Pos('total', TReadRaw(T)) = 0),
           IStr(SaveLost));
    CloseWinNow(W);
  End;
  { forcer la page 850 : octets montres et reecrits tels quels }
  D := WorkDir + 'U8TEST.FOR';
  S := TReadRaw(D);
  W := NewFilledDoc(512);
  If W >= 0 Then
  Begin
    ForceEnc := EN_850;
    Fd := LoadFile(W, D);
    ForceEnc := -1;
    T := WorkDir + 'U8TEST2.FOR';
    TCheck('Rouvrir en page 850 : octets tels quels', Fd And (Wins[W].Enc = EN_850) And
           (GetLine(W, 0) = 'C d'#$C3#$A9'pendance '#$C3#$A8' '#$C3#$A0' '#$C3#$A7' '#$C3#$B4) And SaveFile(W, T) And
           (TReadRaw(T) = S), GetLine(W, 0));
    CloseWinNow(W);
  End;
  { UTF-8 -> page 850 : pertes annoncees }
  W := TLoad(D);
  If W >= 0 Then
  Begin
    Wins[W].Enc := EN_850;
    TCheck('UTF-8 -> page 850 : accents convertis, pertes annoncees', SaveFile(W, T) And (SaveLost = 2) And
           (Copy(TReadRaw(T), 1, 16) = 'C d'#$82'pendance '#$8A' '#$85), Copy(TReadRaw(T), 1, 16));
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
  TErase(D); TErase(T);
  { les fichiers de C:\U8 (sources d'essai, gwbasic de corail...) :
    ouvrir puis enregistrer sans modification redonne le meme fichier }
  NF := 0;
  T := WorkDir + 'U8RT.TMP';
  FindFirst('C:\U8\*.*', AnyFile, Sr);
  While DosError = 0 Do
  Begin
    D := 'C:\U8\' + Sr.Name;
    If (Sr.Attr And Directory) = 0 Then W := TLoad(D) Else W := -1;
    If W >= 0 Then
    Begin
      Inc(NF);
      TCheck(Sr.Name + ' : ' + EncName(Wins[W].Enc) + ', ' + IStr(Wins[W].NLines) + ' lignes, ' + IStr(Wins[W].LosTot) +
             ' hors 850 : enregistre a l''identique', SaveFile(W, T) And TSameFile(D, T) And (SaveLost = 0), IStr(SaveLost));
      CloseWinNow(W);
    End;
    FindNext(Sr);
  End;
  TErase(T);
  If NF = 0 Then Log('(C:\U8 absent ou vide : essai de l''aller-retour des fichiers d''essai saute)');
End;

Procedure RunTests;
Var W, K, N : LongInt; S, T : String;
Begin
  TNb := 0; TBad := 0;
  Log('F77DEV /TEST - ' + PRODUCT + ' ' + VERSION);
  OptFree := False; OptUpper := False;
  { 1. coloration syntaxique du Fortran 77 (format fixe) }
  TCol('C     Commentaire', Rep('c', 17));
  TCol('* note', 'cccccc');
  TCol('c minuscule', Rep('c', 11));
  TCol('      PROGRAM BONJOU', '......kkkkkkk.......');
  TCol('      program essai', '......kkkkkkk......');
  TCol('   10 FORMAT (1X, I5, F8.2)', '...ll.kkkkkk..ff..ff..ffff.');
  TCol('   20 FORMAT (5HBONJO, I3)', '...ll.kkkkkk..sssssss..ff.');
  TCol('      IF (X .GT. 1.5E3 .AND. .NOT. OK) THEN', '......kk....oooo.nnnnn.ooooo.ooooo.....kkkk');
  TCol('      IF (I.EQ.2) GOTO 100', '......kk...oooon..kkkk.nnn');
  TCol('      Y = 1.0D0 + 2.D-3', '..........nnnnn...nnnnn');
  TCol('      Z = SQRT(ABS(X)) + MOD(N, 2)', '..........tttt.ttt.......ttt....n.');
  TCol('      DO 10 I = 1, N', '......kk.nn.....n...');
  TCol('      goto10', '......kkkknn');
  TCol('      OPEN (UNIT=10, FILE=''A.TXT'', STATUS=''OLD'')', '......kkkk..kkkk.nn..kkkk.sssssss..kkkkkk.sssss.');
  TCol('     &   ''suite de texte'' // C', '.....u...' + Rep('s', 16) + '.....');
  TCol('      X = 1' + Spaces(61) + 'SEQ00010', '..........n' + Rep('.', 61) + Rep('z', 8));
  TCol('      X = 1   ! fin', '..........n...ccccc');
  { etats : chaine et FORMAT continues sur la ligne suivante ; un
    commentaire entre les deux laisse passer l'etat }
  TCheck('chaine ouverte, puis fermee sur la ligne de suite',
         (LexLine('      X = ''abc', ST_NORMAL, False) = ST_SQ) And (LexLine('C commentaire', ST_SQ, False) = ST_SQ) And
         (LexLine('     &def''', ST_SQ, False) = ST_NORMAL) And (LexLine('      Y = 1', ST_SQ, False) = ST_NORMAL), '');
  TColSt('     &def'' // Y', ST_SQ, '.....ussss.....');
  TCheck('FORMAT sur deux lignes', LexLine('   10 FORMAT (I5,', ST_NORMAL, False) = ST_FMT, '');
  TColSt('     1  F8.2)', ST_FMT, '.....u..ffff.');
  { format libre }
  OptFree := True;
  TCol('x = 1 ! note', '....n.cccccc');
  TCol('100 CONTINUE', 'lll.kkkkkkkk');
  TCol('call p(a, &', 'kkkk......u');
  TCheck('format libre : & en fin de ligne', LexLine('call p(a, &', ST_NORMAL, False) = ST_AMP, '');
  TColSt('      &  b)', ST_AMP, '......u....');
  TCheck('format libre : ''&'' dans une chaine', LexLine('s = ''a&''', ST_NORMAL, False) = ST_NORMAL, '');
  OptFree := False;
  { 2. colonnes du format fixe }
  TCheck('commentaires (C, c, *, !) et suites', IsCommentLine('C') And IsCommentLine('*x') And IsCommentLine('c') And
         IsCommentLine('   ! note') And Not IsCommentLine('     !X') And IsContLine('     1X') And
         IsContLine('     !X') And Not IsContLine('     0X') And Not IsContLine('   10 X'), '');
  S := ExpandTabs(Chr(9) + 'X = 1');
  TCheck('tabulation en colonne 1 -> colonne 7', S = '      X = 1', S);
  S := ExpandTabs('10' + Chr(9) + 'CONTINUE');
  TCheck('etiquette puis tabulation -> colonne 7', S = '10    CONTINUE', S);
  S := ExpandTabs(Chr(9) + '1A = B');
  TCheck('tabulation puis chiffre -> suite en colonne 6', S = '     1A = B', S);
  S := ExpandTabs('      X' + Chr(9) + 'Y');
  TCheck('tabulation dans l''instruction : de 3 en 3', S = '      X  Y', S);
  W := TDoc('      X = 1|C commentaire');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0;
    Wins[W].CX := 2; S := ZoneName(W);
    Wins[W].CX := 5; S := S + '/' + ZoneName(W);
    Wins[W].CX := 6; S := S + '/' + ZoneName(W);
    Wins[W].CX := 72; S := S + '/' + ZoneName(W);
    Wins[W].CY := 1; Wins[W].CX := 3; S := S + '/' + ZoneName(W);
    TCheck('zones de la barre d''etat', S = Acc('^Etiq./Suite/Instr./Ignor^e/Comm.'), S);
    { Tab : colonne 7, puis de 3 en 3 }
    Wins[W].CY := 0; Wins[W].CX := 11;
    TEnter(W);
    K := Wins[W].CX;
    Wins[W].CX := 0;
    SetLine(W, 1, '');
    TabKey(W);
    N := Wins[W].CX;
    TabKey(W);
    TCheck('Entree (colonne 7), Tab (7, puis 10)', (K = 6) And (N = 6) And (Wins[W].CX = 9), IStr(K) + ' ' + IStr(N) +
           ' ' + IStr(Wins[W].CX));
    BackSpace(W);
    TCheck('retour arriere au taquet precedent', (Wins[W].CX = 6) And (GetLine(W, 1) = '      '), IStr(Wins[W].CX));
    CloseWinNow(W);
  End;
  { 3. lignes de diagnostic de F77C }
  TDiag('C:\F77\BONJOUR.F(12,5): erreur: instruction inconnue', MK_ERR, 'C:\F77\BONJOUR.F', 12, 5, '');
  TDiag('C:\F77\OUTILS.FOR(20,9): avertissement: variable X jamais utilis'#130'e', MK_WARN, 'C:\F77\OUTILS.FOR', 20, 9, '');
  TDiag('F77C: erreur: fichier introuvable : X.F', MK_ERR, '', 0, 0, '');
  TDiag('F77LIB(120,7): erreur: argument incompatible', MK_ERR, 'F77LIB', 120, 7, '');
  TDiag('D:\MES DOCS\A.F(3,17): error: "Y" is undefined', MK_ERR, 'D:\MES DOCS\A.F', 3, 17, '');
  TDiag('bonjour.f:7:4: erreur: ")" attendu', MK_ERR, 'bonjour.f', 7, 4, '');
  TDiag('X.F(8): avertissement: ligne seule', MK_WARN, 'X.F', 8, 0, '');
  TDiag('Compilation r'#130'ussie : 0 erreur(s), 2 avertissement(s)', MK_OK, '', 0, 0, '');
  TDiag('Compilation reussie : 0 erreur(s), 0 avertissement(s)', MK_OK, '', 0, 0, '');
  TDiag('Compilation r'#130'ussie : 0 erreur(s), 0 avertissement(s), BONJOUR.EXE (98 481 octets), 0,02 s', MK_OK, '', 0, 0, '');
  TDiag('Compilation echouee : 3 erreur(s), 0 avertissement(s)', MK_FAIL, '', 0, 0, '');
  TDiag('F77C - compilateur Fortran 77 pour OS2-Zero', MK_INFO, '', 0, 0, '');
  { fenetre Messages : chemin abrege, position gardee }
  MsgClear;
  DiagDir := 'C:\F77\';
  K := AddCompilerLine('C:\F77\BONJOUR.F(12,5): erreur: instruction inconnue');
  TCheck('message affiche', (MsgCount = 1) And (MsgText[0] = 'BONJOUR.F(12,5): erreur: instruction inconnue') And
         (MsgLine[0] = 12) And (MsgCol[0] = 5) And (MsgFile[0] >= 0) And (MsgFiles[MsgFile[0]] = 'C:\F77\BONJOUR.F'),
         MsgText[0]);
  K := AddCompilerLine('stats.f(3,1): erreur: x');
  TCheck('chemin relatif au repertoire de F77C', (MsgCount = 2) And (MsgFile[1] >= 0) And
         (MsgFiles[MsgFile[1]] = 'C:\F77\STATS.F'), MsgFiles[MsgFile[1]]);
  K := AddCompilerLine('F77LIB(120,7): erreur: argument incompatible');
  TCheck('message de la bibliotheque integree (F77LIB)', (MsgCount = 3) And (MsgFile[2] < 0) And
         (MsgText[2] = 'F77LIB(120,7): erreur: argument incompatible'), MsgText[2]);
  MsgClear;
  { 4. ligne de commande de F77C (programme principal et sous-programmes) }
  Target := TG_WIN; OptErrLim := 50; OptInc := 'C:\LIB\; D:\MES INCLUDE'; OptExtra := ''; ProjMain := '';
  OptNoWarn := False; OptNoChecks := False; OptStack := 0;
  CompDir := 'C:\F77\';
  CompN := 2; CompFiles[1] := 'C:\F77\STATS.F'; CompFiles[2] := 'C:\F77\OUTILS.F';
  ArgBegin('C:\F77C.EXE');
  BuildF77cArgs(False, RelTo('C:\F77\STATS.EXE', CompDir));
  AddSrcArgs;
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:WIN /O:STATS.EXE /I:"C:\LIB;D:\MES INCLUDE" STATS.F OUTILS.F';
  TCheck('ligne de commande', S = T, S);
  TCheck('bloc des arguments (programme#0arguments#0#0)', (GetZ(LongInt(@ArgBuf)) = 'C:\F77C.EXE') And
         (ArgBuf[ArgStart0 - 1] = 0) And (ArgBuf[ArgLen] = 0) And (ArgBuf[ArgLen + 1] = 0), '');
  Target := TG_DOS; OptInc := ''; OptNoWarn := True; OptNoChecks := True; OptStack := 65536; OptFree := True;
  CompN := 1; CompFiles[1] := 'C:\MES SOURCES\Y.F';
  ArgBegin('C:\F77C.EXE');
  BuildF77cArgs(True, 'D:\SORTIE\X.EXE');
  AddSrcArgs;
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:DOS /FREE /SYNTAX /NOWARN /NOCHECKS "C:\MES SOURCES\Y.F"';
  TCheck('ligne de commande (syntaxe, DOS, format libre)', S = T, S);
  Target := TG_OS2; OptFree := False;
  ArgBegin('C:\F77C.EXE');
  BuildF77cArgs(False, 'Y.EXE');
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:OS2 /O:Y.EXE /NOWARN /NOCHECKS /STACK:65536';
  TCheck('ligne de commande (pile, OS/2)', S = T, S);
  OptErrLim := 100; OptNoWarn := False; OptNoChecks := False; OptStack := 0; CompN := 0;
  TCheck('fichiers Fortran', IsF77File('A.F') And IsF77File('b.for') And IsF77File('C.F77') And IsF77File('D.INC') And
         Not IsF77Src('D.INC') And Not IsF77File('E.PAS'), '');
  { 5. unites de programme }
  W := TDoc('C     Essai|      PROGRAM ESSAI|      CALL ECHANG(X, Y)|      END|C|      SUBROUTINE ECHANG(A, B)|' +
            '      RETURN|      END|      DOUBLE PRECISION FUNCTION F(X)|      F = X|      END|      BLOCK DATA INIT|      END');
  If W >= 0 Then
  Begin
    UnitScan(W);
    S := '';
    For K := 1 To UnN Do S := S + IStr(UnKind[K]) + ':' + UnName[K] + '@' + IStr(UnLine[K]) + ' ';
    TCheck('unites : PROGRAM, SUBROUTINE, FUNCTION, BLOCK DATA',
           S = '2:ESSAI@1 3:ECHANG@5 4:F@8 5:INIT@11 ', S);
    TCheck('fichier avec programme principal', (DocModKind(W) = MD_PROGRAM) And (UnitFileName(W) = 'ESSAI.F'),
           IStr(DocModKind(W)) + ' ' + UnitFileName(W));
    { F12 : definition du sous-programme sous le curseur (meme fichier) }
    Wins[W].CY := 2; Wins[W].CX := 12;
    GoDefinition(W);
    TCheck('F12 : CALL ECHANG -> SUBROUTINE ECHANG', (Wins[W].CY = 5) And (Wins[W].CX = 17), IStr(Wins[W].CY) + ',' +
           IStr(Wins[W].CX));
    CloseWinNow(W);
  End;
  W := TDoc('      SUBROUTINE A|      END|      REAL FUNCTION B(X)|      B = X|      END');
  If W >= 0 Then
  Begin
    UnitScan(W);
    TCheck('fichier de sous-programmes', (UnN = 2) And (DocModKind(W) = MD_SUBS) And (UnitFileName(W) = 'A.F'),
           IStr(UnN) + ' ' + IStr(DocModKind(W)) + ' ' + UnitFileName(W));
    CloseWinNow(W);
  End;
  W := TDoc('      X = 1|      PRINT *, X|      END|      SUBROUTINE S|      END');
  If W >= 0 Then
  Begin
    UnitScan(W);
    TCheck('programme principal sans PROGRAM', (UnN = 2) And (UnKind[1] = UK_MAIN) And (UnLine[1] = 0) And
           (DocModKind(W) = MD_PROGRAM), IStr(UnN) + ' ' + IStr(UnKind[1]));
    CloseWinNow(W);
  End;
  { 6. etiquettes : aller a l'etiquette, reference suivante }
  W := TDoc('      PROGRAM T|      DO 10 I = 1, 3|         PRINT 100, I|   10 CONTINUE|      GOTO 20|   20 STOP|' +
            '  100 FORMAT (I5)|      END');
  If W >= 0 Then
  Begin
    TCheck('etiquette d''une ligne', (LabelOf('   10 CONTINUE') = '10') And (LabelOf('00100 X=1') = '100') And
           (LabelOf('      X = 1') = '') And (LabelOf('C 100') = ''), '');
    Wins[W].CY := 2; Wins[W].CX := 16;
    GoLabel(W);
    TCheck('Ctrl+E : PRINT 100 -> FORMAT 100', (Wins[W].CY = 6) And (Wins[W].CX = 6), IStr(Wins[W].CY) + ',' +
           IStr(Wins[W].CX));
    Wins[W].CY := 3; Wins[W].CX := 3;
    GoLabel(W);
    TCheck('Ctrl+E sur l''etiquette 10 : DO 10', (Wins[W].CY = 1) And (Wins[W].CX = 9), IStr(Wins[W].CY) + ',' +
           IStr(Wins[W].CX));
    Wins[W].CY := 4; Wins[W].CX := 11;
    GoDefinition(W);
    TCheck('F12 sur GOTO 20 : ligne etiquetee', Wins[W].CY = 5, IStr(Wins[W].CY));
    TCheck('INCLUDE sous le curseur', (IncludeName('      INCLUDE ''CONST.INC''') = 'CONST.INC') And
           (IncludeName('C     INCLUDE ''X.INC''') = ''), '');
    CloseWinNow(W);
  End;
  { 7. renumerotation des etiquettes (references comprises) }
  W := TDoc('      PROGRAM R|      DO 5 I = 1, 3|         IF (I .EQ. 2) GOTO 7|         WRITE (*, 900) I|' +
            '    5 CONTINUE|    7 READ (*, 900, END=8) J|      GO TO (5, 7, 8), J|    8 STOP|  900 FORMAT (I5)|      END');
  If W >= 0 Then
  Begin
    K := Renumber(W, N);
    S := DocText(W);
    TCheck('renumeroter : etiquettes', (K = 4) And (GetLine(W, 4) = '   10 CONTINUE') And
           (GetLine(W, 7) = '   30 STOP') And (GetLine(W, 8) = '   40 FORMAT (I5)'), IStr(K) + ' ' + S);
    TCheck('renumeroter : DO, GOTO, WRITE', (GetLine(W, 1) = '      DO 10 I = 1, 3') And
           (GetLine(W, 2) = '         IF (I .EQ. 2) GOTO 20') And (GetLine(W, 3) = '         WRITE (*, 40) I'), S);
    TCheck('renumeroter : READ END=, GO TO calcule', (GetLine(W, 5) = '   20 READ (*, 40, END=30) J') And
           (GetLine(W, 6) = '      GO TO (10, 20, 30), J'), S);
    TCheck('annuler la renumerotation (une action)', UndoStep(W, False) And (GetLine(W, 1) = '      DO 5 I = 1, 3') And
           (GetLine(W, 8) = '  900 FORMAT (I5)'), DocText(W));
    CloseWinNow(W);
  End;
  { 8. retrait automatique, annuler / retablir }
  W := TDoc('      IF (X .GT. 0) THEN');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 24;
    TEnter(W);
    TCheck('retrait apres IF THEN', (Wins[W].CX = 9) And (GetLine(W, 1) = Spaces(9)), IStr(Wins[W].CX));
    TType(W, 'Y = 1');
    TEnter(W);
    TType(W, 'END IF');
    TCheck('END IF recule des la frappe', (GetLine(W, 2) = '      END IF') And (Wins[W].CX = 12),
           GetLine(W, 2) + ' ' + IStr(Wins[W].CX));
    S := DocText(W);
    TCheck('retrait : IF THEN, END IF', S = '      IF (X .GT. 0) THEN|         Y = 1|      END IF', S);
    CloseWinNow(W);
  End;
  W := TDoc('      DO 10 I = 1, N');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 20;
    TEnter(W);
    TType(W, 'S = S + I');
    TEnter(W);
    SetLine(W, 2, '   10    CONTINUE');
    Wins[W].CX := 17;
    TEnter(W);
    S := DocText(W);
    TCheck('retrait : DO 10 ... 10 CONTINUE', S = '      DO 10 I = 1, N|         S = S + I|   10 CONTINUE|      ', S);
    { etiquette tapee dans la zone de l'instruction : colonnes 1 a 5 }
    TType(W, 'DO 20 J = 1, 2');
    TEnter(W);
    TType(W, '20 CONTINUE');
    TEnter(W);
    TCheck('etiquette tapee en colonne 10 -> colonnes 1 a 5', (GetLine(W, 4) = '   20 CONTINUE') And
           (GetLine(W, 5) = '      '), DocText(W));
    CloseWinNow(W);
  End;
  W := TDoc('      X = 1');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 11;
    TEnter(W);
    TType(W, 'Y = 2');
    TCheck('annuler la frappe (un seul groupe)', UndoStep(W, False) And (DocText(W) = '      X = 1|      '), DocText(W));
    TCheck('annuler Entree', UndoStep(W, False) And (DocText(W) = '      X = 1') And Not Wins[W].Modified, DocText(W));
    TCheck('retablir', UndoStep(W, True) And UndoStep(W, True) And (DocText(W) = '      X = 1|      Y = 2'),
           DocText(W));
    { commenter : C en colonne 1 ; decommenter }
    Wins[W].SelOn := False; Wins[W].CY := 0;
    UndoBegin(W, False);
    CommentBlock(W, True);
    S := DocText(W);
    TCheck('commenter (C en colonne 1)', Copy(S, 1, 12) = 'C      X = 1', S);
    UndoBegin(W, False);
    CommentBlock(W, False);
    S := DocText(W);
    TCheck('decommenter', Copy(S, 1, 11) = '      X = 1', S);
    CloseWinNow(W);
  End;
  { majuscules automatiques ; Code en MAJUSCULES }
  OptUpper := True;
  W := TDoc('      ');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 6;
    TType(W, 'print *, ''abc''');
    S := GetLine(W, 0);
    TCheck('majuscules automatiques (pas dans les chaines)', S = '      PRINT *, ''abc''', S);
    CloseWinNow(W);
  End;
  OptUpper := False;
  W := TDoc('c     essai|      program t|      x = ''end''  ! fin|      end');
  If W >= 0 Then
  Begin
    K := UpcaseCode(W);
    S := DocText(W);
    TCheck('code en MAJUSCULES', (K = 3) And (S = 'c     essai|      PROGRAM T|      X = ''end''  ! fin|      END'), S);
    TCheck('annuler les majuscules (une action)', UndoStep(W, False) And
           (DocText(W) = 'c     essai|      program t|      x = ''end''  ! fin|      end'), DocText(W));
    CloseWinNow(W);
  End;
  { 9. recherche }
  FindCase := False; FindWord := True;
  TCheck('recherche mot entier', (FindIn('end', 'append (x); END', 1) = 13), IStr(FindIn('end', 'append (x); END', 1)));
  FindWord := False;
  TestUtf8;
  Log('');
  Log('F77DEV /TEST : ' + IStr(TNb) + ' essais, ' + IStr(TNb - TBad) + ' reussis, ' + IStr(TBad) + ' echec(s)');
  If TBad = 0 Then Log('F77DEV /TEST : TOUT VA BIEN') Else Log('F77DEV /TEST : ECHECS');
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
  { sans numeros de ligne par defaut : a 640 points, les colonnes 1 a 75
    restent visibles (repere de la colonne 72 et zone grisee) }
  ShowTool := True; ShowStatus := True; ShowLines := False;
  OptFree := False; OptUpper := False; MovedDirs := '';
  OptPause := True; OptErrLim := 100;
  OptInc := ''; OptOut := ''; OptExtra := ''; RunParams := ''; F77cFixed := '';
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
  { lance sans fichier : dans C:\F77 (exemples), sinon D:\F77, s'il existe }
  HasFile := False;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S <> '') And (S[1] <> '/') Then HasFile := True;
  End;
  If Not HasFile And Not TestMode Then
  Begin
    S := ExamplesDir;
    If S <> '' Then
    Begin
      ChDir(Copy(S, 1, Length(S) - 1));
      If IOResult <> 0 Then ;
      DlgDir := S;
    End;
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
  Dummy := WinRegisterClass(Hab, Z('F77DEV'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('F7OPTS'), LongInt(@OptProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('F7INPUT'), LongInt(@InputProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('F7OPEN'), LongInt(@OpenProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('F7LIST'), LongInt(@ListProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('F7INFO'), LongInt(@InfoProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('F7COMP'), LongInt(@CompProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('F7ABOUT'), LongInt(@AboutProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('F7FIND'), LongInt(@FindProc), 0, 0);
  { memoire partagee de la progression de F77C (/PRG) }
  PrgMem := 0;
  If DosAllocSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\ZF77C.PRG'), 4096, $13) <> 0 Then
    If DosGetNamedSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\ZF77C.PRG'), 3) <> 0 Then PrgMem := 0;
  CompFr := 0; CompCl := 0; InfoFr := 0; AboutFr := 0; OptFr := 0; FindFr := 0; DlgFr := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('F77DEV'), Z2(PRODUCT), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  MenuStates;
  { position : celle d'F77DEV.INI (ramenee dans l'ecran), sinon tout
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
  If FindF77c = '' Then
    StatusMsg := Acc('Attention : F77C.EXE introuvable (ni dans C:\, ni ^a c^ot^e de F77DEV.EXE, ni dans le PATH)');
  MenuStates;
  UpdateWinMenu;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
