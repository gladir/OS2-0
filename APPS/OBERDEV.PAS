{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: OBERDEV - Oberon Developer, environnement de developpement Oberon (compilateur OBERONC).
}

Program OBERDEV;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\OBERDEV.PAS   (produit OBERDEV.EXE)

  Oberon Developer est l'environnement de developpement (EDI) du langage
  Oberon (Oberon de Wirth, Oberon-2 et Oberon-07) pour le Presentation
  Manager d'OS2-Zero (dossier Developer Kit). Il reprend la charpente de
  Modula-2 Developer (APPS/M2DEV.PAS), elle-meme tiree d'Ada Developer
  (APPS/ADADEV.PAS) et de Zero C# Developer (APPS/CSDEV.PAS) : editeur a
  fenetres multiples (MDI) dessinees dans la fenetre principale, fenetre
  Messages, boite de progression, lancement asynchrone du compilateur et
  execution du programme produit dans une session OS/2 en fenetre. Tout le
  code de l'EDI est dans ce fichier ; seul le compilateur est un programme
  a part.

  Le compilateur : C:\OBERONC.EXE (OBERONC.PAS a la racine du depot, tire
  des compilateurs Oberon du depot DEV-COOLS), ou OBERONC.EXE dans le
  repertoire de l'EDI, dans un repertoire du PATH, ou le chemin choisi
  dans les Options. L'EDI ne lance AUCUN autre programme pour compiler.
  L'interface avec OBERONC est fixee par un contrat :
    OBERONC [options] fichier.obn [autres sources ...]
      /T:OS2 (defaut, executable LX), /T:WIN (PE Win32), /T:DOS (MZ 8086)
      /O:sortie.exe   /I:rep1;rep2 (repertoires des modules importes)
      /NOLOGO   /SYNTAX (verification seule)   /ERRLIMIT:n   /FULLPATHS
      /NOWARN   /NOCHECKS   /STACK:octets   /V   /TIME
      /PRG (progression dans \SHAREMEM\ZOBC.PRG)
  - le premier source est le module principal (celui dont le corps
    s'execute) ; Oberon n'a pas de fichier de definition : OBERONC cherche
    lui-meme le source d'un module importe (Nom.OBN, .OB, .MOD, .OBR et
    leurs variantes 8.3) dans le repertoire du programme puis dans les
    repertoires /I: ;
  - code de sortie : 0 reussi, 1 erreurs de compilation, 2 erreur de la
    ligne de commande (usage) ; tout autre code est signale tel quel ;
  - sortie standard (redirigee par l'EDI vers OBDEVOU.TXT) : une ligne
    par diagnostic, "C:\OBERON\HELLO.OBN(12,5): erreur: ; attendu" (ou
    "avertissement:"), "OBERONC: erreur: ..." sans position,
    "OBLIB(l,c): erreur: ..." pour la bibliotheque integree, puis le bilan
    "Compilation reussie|echouee : n erreur(s), m avertissement(s)" ; les
    lignes que l'EDI ne reconnait pas sont montrees telles quelles ;
  - progression : memoire partagee \SHAREMEM\ZOBC.PRG (4096 octets), meme
    disposition que \SHAREMEM\ZM2C.PRG de MODULA2C : signature (+0, ecrite
    par l'EDI puis par OBERONC ; toute valeur non nulle est admise),
    etape 0..8 (+4), ligne (+8), total (+12), pourcentage (+16), erreurs
    (+20), avertissements (+24), fichier n (+28) sur m (+32), compteur de
    mises a jour (+36), nom du fichier en cours (+40, ASCIIZ).
  Si OBERONC.EXE est introuvable, la fenetre Messages le dit (sans boite
  bloquante ni plantage) et indique ou le placer.

  Pas de gel (exigence premiere) : les programmes PM ne sont pas preemptes
  et le bureau entier attend un programme PM qui boucle. L'EDI ne fait donc
  jamais d'attente : OBERONC est lance par DosExecPgm en mode asynchrone
  (EXEC_ASYNCRESULT), puis une minuterie de 100 ms (CompilePoll) demande
  DosWaitChild(DCWA_PROCESS, DCWW_NOWAIT) et lit la progression. La boite
  Compilation est une fenetre ordinaire (non modale) : on peut deplacer la
  souris, utiliser le bureau et les autres programmes. Elle n'est
  redessinee que quand le compteur d'OBERONC change (ou deux fois par
  seconde pour le temps ecoule) ; l'editeur n'est jamais redessine par la
  minuterie. Annuler (ou Echap) tue OBERONC par DosKillProcess et la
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
  UndoBegin), tabulations converties en 2 espaces (retrait habituel des
  sources de Wirth), numeros de ligne, ligne:colonne et
  Insertion/Refrappe dans la ligne d'etat, "*" dans le titre d'un fichier
  modifie, demande d'enregistrer a la fermeture.

  Retrait automatique de l'Oberon (ObOpens, ObCloser, SectionIndent) :
  Entree apres une ligne qui ouvre un bloc (... THEN, DO, OF, ELSE, BEGIN,
  LOOP, REPEAT, RECORD ou RECORD (Base) sans END, ou VAR, CONST, TYPE,
  IMPORT seuls sur la ligne) : un niveau de plus ; une ligne qui commence
  par END, ELSE, ELSIF, UNTIL (ou "|" apres une instruction) est ramenee
  d'un niveau quand on tape Entree (le mot seul sur sa ligne recule des
  qu'il est acheve, voir TypeChar) ; BEGIN, VAR, CONST, TYPE et PROCEDURE
  reviennent au retrait de l'en-tete de la section (MODULE, PROCEDURE,
  VAR...).

  Coloration de l'Oberon (LexLine) : les mots reserves d'Oberon,
  d'Oberon-2 et d'Oberon-07 (ARRAY ... WITH, et NIL, TRUE, FALSE) en bleu
  fonce ; identificateurs predefinis (INTEGER, LONGINT, REAL, CHAR, SET,
  ABS, ASH, ASSERT, COPY, ENTIER, LEN, NEW, FLOOR, FLT, LSL, ASR, ROR,
  PACK, UNPK...) et modules de la bibliotheque integree a OBERONC (Out, In,
  Files, Math, Strings, SYSTEM...) en cyan fonce, ainsi que le nom qui suit
  un tel module (Out.String) ; l'Oberon distingue la casse : "begin" n'est
  pas un mot reserve. Chaines "..." et '...' (brun rouge), nombres
  decimaux, hexadecimaux (0FFH), reels (1.5E3, 1.5D3) et caracteres (41X)
  en rose, commentaires (* ... *) IMBRIQUES et sur plusieurs lignes
  (vert) : l'etat du lexeur au debut d'une ligne est la profondeur des
  commentaires ouverts (0 : hors commentaire), gardee dans le bloc du
  document (StateAt). Les marques d'exportation "*" (exporte) et "-"
  (lecture seule) qui suivent un nom declare (CONST N* = ..., VAR x-:
  ..., PROCEDURE P*(...)) sont en rouge. Apres une compilation, les lignes
  en erreur sont marquees (numero sur fond rouge, avertissement sur fond
  jaune fonce, colonne soulignee).

  Navigation (F12, Recherche) : sur le nom d'un module importe (IMPORT
  Liste, Piles := MesPiles ...) ou sur un nom qualifie (Liste.Ajouter),
  l'EDI ouvre le source du module (Nom.OBN, .OB, .OBR, .MOD et noms 8.3,
  dans le repertoire du fichier, les repertoires /I: des Options et
  C:\OBERON) et va a la declaration ; un module integre a OBERONC (Out,
  In...) ouvre l'aide des modules ; un nom non qualifie mene a sa
  declaration dans le fichier. Ctrl+L : liste des procedures du fichier
  (PROCEDURE et procedures liees d'Oberon-2), le choix y mene.

  Compilation : OBERONC compile UN module principal et trouve lui-meme les
  modules importes. Un module est principal quand aucun autre fichier
  Oberon ouvert ne l'importe (sinon c'est un module de bibliotheque).
  Compiler (F9) compile donc le module principal : celui du projet, sinon
  le fichier actif s'il est principal, sinon le dernier module principal
  ouvert qui l'importe. Compiler tout enchaine plusieurs appels d'OBERONC
  (un par fichier, sans gel : chaque fin d'appel lance le suivant) :
  verification (/SYNTAX) des modules de bibliotheque ouverts, puis
  compilation des modules principaux ; les messages s'ajoutent dans la
  fenetre Messages. Un projet .OBP (texte : Cible=, Sortie=, Principal=,
  Fichier=...) nomme le module principal et les fichiers du programme.
  Executer (Ctrl+F9) compile si un fichier a change depuis la derniere
  compilation, puis lance le programme dans une nouvelle session OS/2 en
  fenetre ; pour la pause de fin, CMD.EXE lance OBRUN.CMD (programme puis
  PAUSE). Les cibles Windows (PE) et DOS (MZ) se lancent aussi : le noyau
  lie un PE Win32 a ses exportations et execute un MZ en machine
  virtuelle DOS.

  Reglages : OBERDEV.INI a cote de l'executable (ou dans le repertoire de
  travail si ce repertoire est en lecture seule) : fichiers recents, cible,
  repertoires /I:, options, affichage, position de la fenetre. Lance sans
  fichier, Oberon Developer se place dans C:\OBERON (exemples du CD) s'il
  existe (sinon D:\OBERON) ; Fichier, Exemples en donne la liste avec la
  premiere ligne de commentaire de chacun.

  Explorateur (demande 383, comme Rust Developer, demande 378, et C++
  Developer, demande 371) : Fichier, Ouvrir un dossier... montre l'arbre
  du dossier dans la fenetre Explorateur, rangee a gauche de la zone de
  travail (sans .git ; dossiers d'abord ; icone OB pour les sources
  Oberon .Mod, .obn, .ob, .obr et les projets .OBP ; double-clic ou
  Entree : ouvrir le fichier, un .OBP comme projet, ou deplier / replier
  le dossier ; fleches droite et gauche aussi) ; le dossier devient le
  repertoire de travail (celui des boites Ouvrir) et va dans Fichier,
  Dossiers recents. Fermer le dossier (grise tant qu'aucun dossier n'est
  ouvert : MenuStates apres ExpOpen et ExpClose), ou la case de fermeture
  de la fenetre Explorateur, le referme. Les sources, la fenetre Messages
  et l'aide se placent a sa droite (Mosaique et Cascade aussi). "OBERDEV
  dossier" ouvre le dossier dans l'explorateur (et son premier .OBP, s'il
  en a un).

  Telecharger un projet (demande 383) : Fichier, Telecharger un projet...
  (apres une barre, entre Fermer le dossier et Enregistrer) ouvre la
  boite (non modale) "Telecharger des projets" : des depots Git, avec
  leur adresse et leur dossier de destination. Le projet predefini
  corail-DarkOliveGreen (https://github.com/gladir/corail-DarkOliveGreen,
  depot de l'auteur) va dans C:\SOURCE\corail-DarkOliveGreen (la casse du
  nom est gardee). Boutons : Telecharger, Ajouter..., Modifier...,
  Supprimer, Fermer, Aide (meme boite que Rust Developer). Telecharger
  lance GIT.EXE (le client git d'OS2-Zero, GIT.PAS) comme OBERONC :
  DosExecPgm asynchrone, sortie standard dans OBGIT.TXT (avec
  --stderr-to-stdout : les messages d'erreur aussi, et aucune question
  posee a la console), une minuterie de 250 ms (GitPoll) demande
  DosWaitChild sans attente ; le bureau n'est pas gele. La ligne est
      GIT.EXE --stderr-to-stdout -c color.ui=false clone adresse dossier
  lancee dans le repertoire parent (C:\SOURCE, cree s'il manque) ; un
  dossier qui contient deja un depot (.git) est mis a jour, apres une
  question, par "GIT.EXE ... -C dossier pull". A la fin, la sortie de git
  (ecrite par Zero Git en page 850, lue telle quelle) va dans la fenetre
  Messages ; code de sortie 0 et sous-dossier .git present : le dossier
  est ouvert dans l'explorateur, sinon une boite explique l'echec
  (premier message "fatal:" de git, adresse, reseau, proxy). La liste
  est gardee dans OBERDEV.INI (GitProjets=n, puis GitnNom=,
  GitnAdresse=, GitnDossier=) ; sans GitProjets= (liste jamais
  enregistree), le projet predefini. Supprimer retire un projet de la
  liste sans effacer de fichier. Ajouter... et Modifier... ouvrent une
  petite boite (nom, adresse, dossier) : le nom est deduit de l'adresse
  et le dossier de C:\SOURCE\nom tant qu'on ne les a pas tapes.

  Menus (a la facon d'OS/2) : Fichier, Edition, Recherche, Projet,
  Compiler, Executer, Outils, Fenetre, Aide. L'aide comprend un resume du
  langage Oberon (Oberon-2, Oberon-07), les modules integres a OBERONC
  (In, Out, Err, Files, Math, MathL, Strings, Conv, Input, Args, Timer,
  Random, Bit, Heap, DynLink, Coroutines, SYSTEM) et les
  procedures predefinies, en fenetres de lecture ou l'on cherche avec
  Ctrl+F. Menu Fichier (demande 383) : Nouveau, Nouveau a partir d'un
  modele, Ouvrir..., Exemples..., Ouvrir un dossier..., Fermer le
  dossier, Telecharger un projet..., Enregistrer, Enregistrer sous...,
  Enregistrer tout, Fermer, Fichiers recents, Dossiers recents, Quitter.

  Touches : F1 aide, F2/Ctrl+S enregistrer, Ctrl+O ouvrir, Ctrl+N nouveau,
  Alt+F3 fermer, F6 fenetre suivante, F3 rechercher le suivant, Ctrl+F
  rechercher, Ctrl+H remplacer, Ctrl+G aller a la ligne, Ctrl+L liste des
  procedures, Ctrl+Z annuler, Ctrl+Y retablir, Ctrl+K commenter (* *),
  Ctrl+U decommenter, Tab/Maj+Tab indenter/desindenter la selection,
  Ctrl+B parenthese ou crochet correspondant, F12 module importe ou
  declaration, F9 compiler, Maj+F9 verifier la syntaxe, Ctrl+F9 executer,
  Echap arreter la compilation, F8/Maj+F8 erreur suivante/precedente,
  Alt+X quitter. Dans l'explorateur : fleches, Debut, Fin, Page
  precedente/suivante, Entree ouvrir (fichier) ou deplier/replier
  (dossier), fleche droite deplier, fleche gauche replier ou remonter au
  dossier parent.

  Sources UTF-8 (methode de C++ Developer, demande 381) : voir RawUnits,
  LoadFile et SaveFile ; l'editeur montre un source UTF-8 en page 850 et
  l'enregistre sans perte (lignes non modifiees recopiees octet par
  octet, debut et fin communs d'une ligne modifiee gardes tels quels,
  perte annoncee avant d'enregistrer). L'encodage est dans la ligne
  d'etat ; menu Fichier, Encodage : UTF-8, UTF-8 avec BOM, page 850,
  Rouvrir en UTF-8, Rouvrir en page 850.

  Parametres : OBERDEV [fichier.obn | projet.obp | dossier ...] ;
  OBERDEV /TEST : essais internes sans fenetre (coloration d'un texte de
  reference, marques d'exportation, lignes de diagnostic d'OBERONC, ligne
  de commande d'OBERONC, annuler/retablir, retrait automatique, modules
  importes et recherche de leur source, liste des procedures, module
  principal ou de bibliotheque, arbre de l'explorateur, liste des projets
  a telecharger lue et ecrite dans OBERDEV.INI, lignes de commande de git
  clone et pull ; sources UTF-8 : detection, conversion, fichiers UTF-8,
  UTF-8 avec BOM et page 850 ouverts puis enregistres a l'identique,
  lignes modifiees, perte annoncee, 2000 lignes), resultats sur la
  sortie standard et sur COM1. }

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

  PRODUCT = 'Oberon Developer';
  VERSION = '1.0';

  { --- commandes (menus, barre d'outils, touches) --- }
  CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_SAVEAS = 104; CM_SAVEALL = 105;
  CM_CLOSE = 106; CM_EXIT = 107;
  CM_TPLMENU = 110; CM_TPL0 = 111;     { 112..119 : modeles }
  CM_RECMENU = 120; CM_REC0 = 121;     { 121..128 : fichiers recents ; 129 : (aucun) }
  CM_RECNONE = 129;
  { demande 383 : explorateur de dossier et Telecharger un projet }
  CM_OPENDIR = 131; CM_DIRCLOSE = 132; CM_GITDL = 133;
  CM_PRECMENU = 134; CM_PREC0 = 135;   { 135..138 : dossiers recents ; 139 : (aucun) }
  CM_PRECNONE = 139; CM_TREEREF = 140; CM_TREEOPEN = 141;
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
  CM_ATTRS = 707; CM_PRAGMAS = 708;
  { propres a Oberon Developer }
  CM_GOIMPORT = 220; CM_KWCASE = 221; CM_PROCS = 222; CM_PAUSE = 230; CM_PMAIN = 413;
  CM_EXAMPLES = 130;

  { Fichier, Encodage (sources UTF-8 dans l'editeur, comme C++ Developer) }
  CM_ENCMENU = 142; CM_ENCUTF8 = 143; CM_ENCBOM = 144; CM_ENC850 = 145;
  CM_REOPENU8 = 146; CM_REOPEN850 = 147;
  { dialogues }
  DM_SAVEAS = 1; DM_GOTO = 3; DM_PARAMS = 4; DM_OPEN = 5; DM_POPEN = 6; DM_PNEW = 7;
  DM_WINLIST = 8; DM_PFILES = 9; DM_PROCS = 11; DM_EXAMPLES = 12;
  DM_DIR = 16;                         { Ouvrir un dossier (explorateur) }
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
  MAXPREC = 4;                         { dossiers recents (explorateur) }
  MAXTR = 400;                         { lignes de l'arbre de l'explorateur }
  MAXOPEN = 32;                        { dossiers deplies de l'explorateur }
  MAXGP = 16;                          { projets de la boite Telecharger des projets }
  UNDOSZ = 131072;                     { journal Annuler d'une fenetre }
  REDOSZ = 65536;                      { journal Retablir d'une fenetre }
  CHW = 8; CHH = 16;                   { cellule de la police du systeme }
  BRD = 3;                             { bordure des fenetres d'edition }
  TTLH = 20;                           { barre de titre }
  SBW = 16;                            { barres de defilement }
  STATH = 22;                          { barre d'etat }
  TBH = 28;                            { barre d'outils }
  GUTC = 6;                            { colonnes des numeros de ligne }
  TABSZ = 2;                           { tabulation : espaces (retrait habituel des sources de Wirth) }
  WK_EDIT = 1; WK_MSG = 2; WK_TREE = 3;
  DG_NONE = 0; DG_MOVE = 1; DG_SIZE = 2; DG_VTHUMB = 3; DG_HTHUMB = 4; DG_SEL = 5;

  { etat du lexeur au debut d'une ligne : 0 hors commentaire, n > 0 dans
    n commentaires (* ... *) imbriques ouverts aux lignes precedentes
    (MAXDEPTH au plus) }
  ST_NORMAL = 0;
  MAXDEPTH = 200;
  { couleurs de la coloration (lisibles sur fond blanc en 16 couleurs) }
  C_TEXT = CLR_BLACK; C_KW = CLR_DARKBLUE; C_TYPE = CLR_DARKCYAN; C_STR = CLR_DARKRED;
  C_ESC = CLR_DARKPINK; C_NUM = CLR_DARKPINK; C_CMT = CLR_DARKGREEN; C_ATTR = CLR_BROWN;
  C_EXP = CLR_RED;                     { marques d'exportation * et - }
  { genres des messages }
  MK_INFO = 0; MK_ERR = 1; MK_WARN = 2; MK_OK = 3; MK_FAIL = 4;
  { travaux d'OBERONC }
  RK_NONE = 0; RK_COMPILE = 1; RK_SYNTAX = 2;
  { cibles }
  TG_OS2 = 0; TG_WIN = 1; TG_DOS = 2;
  PRG_SIG = $50424F5A;                 { signature 'ZOBP' ecrite par l'EDI dans ZOBC.PRG }
  { genres de modules (ModKindOf) : MD_PROGRAM module principal (aucun
    autre fichier ouvert ne l'importe), MD_LIB module de bibliotheque
    (importe par un autre fichier ouvert ou du projet) }
  MD_NONE = 0; MD_PROGRAM = 1; MD_LIB = 2;

  { mots reserves d'Oberon (Wirth 1990), d'Oberon-2 (IS, FOR, BY, WITH
    garde) et d'Oberon-07 (FALSE, TRUE, NIL sont des mots reserves) ;
    l'Oberon distingue la casse : seuls les mots en MAJUSCULES sont
    reserves (chaque chaine fait au plus 255 caracteres) }
  KW1 = ' ARRAY BEGIN BY CASE CONST DIV DO ELSE ELSIF END EXIT FOR IF IMPORT IN IS LOOP MOD ' +
        'MODULE NIL OF OR POINTER PROCEDURE RECORD REPEAT RETURN THEN TO TYPE UNTIL VAR WHILE WITH ';
  KW2 = ' FALSE TRUE ';
  KW3 = ' ';
  { identificateurs predefinis (toujours visibles) : types et procedures
    d'Oberon, d'Oberon-2 et d'Oberon-07 }
  SI1 = ' ABS ASH ASR ASSERT BOOLEAN BYTE CAP CHAR CHR COPY DEC DISPOSE ENTIER EXCL FLOOR FLT HALT ' +
        'INC INCL INTEGER LEN LONG LONGINT LONGREAL LSL MAX MIN NEW ODD ORD PACK REAL ROR SET ';
  SI2 = ' SHORT SHORTINT SIZE UNPK ';
  { modules de la bibliotheque integree a OBERONC : le nom qui suit
    "Module." prend la meme couleur }
  LB1 = ' In Out Err Files Math MathL Strings Input SYSTEM Args Bit Timer Random Conv Heap ' +
        'DynLink Coroutines ';
  LB2 = ' ';
  LB3 = ' ';
  LB4 = ' ';

Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;
  TWin = Record
    Used : Boolean;
    Kind : LongInt;                    { WK_EDIT, WK_MSG ou WK_TREE (explorateur) }
    X, Y, W, H : LongInt;              { position dans la zone de travail (haut gauche) }
    Max : Boolean;
    FileName : String;                 { '' : sans nom }
    Untitled : LongInt;                { numero de SANSNOMn.MOD }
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
  TreeWin : LongInt;                   { fenetre Explorateur (-1) }
  { explorateur (demande 383) : dossier ouvert (avec \ final, '' : aucun)
    et son arbre ; TrSel : ligne choisie }
  ExpDir : String;
  TrName : Array[0..MAXTR - 1] Of String[60];
  TrPath : Array[0..MAXTR - 1] Of String;
  TrLevel : Array[0..MAXTR - 1] Of LongInt;
  TrDir, TrOpen : Array[0..MAXTR - 1] Of Boolean;
  TrN, TrSel : LongInt;
  OpenDirs : Array[0..MAXOPEN - 1] Of String;
  OpenN : LongInt;
  PRecent : Array[1..MAXPREC] Of String;   { dossiers recents }
  { Telecharger un projet (demande 383) : depots Git, gardes dans
    OBERDEV.INI ; GpSeen : GitProjets= lu (ou liste modifiee) : sinon le
    projet predefini }
  GpN : LongInt;
  GpName : Array[1..MAXGP] Of String[60];
  GpUrl, GpDir : Array[1..MAXGP] Of String;
  GpSeen : Boolean;
  IniTest : Boolean;                   { /TEST : IniSave ecrit le fichier d'essai }
  IniDir0 : String;                    { repertoire de travail au lancement (OBERDEV.INI de repli) }
  MsgText : Array[0..MAXMSG - 1] Of String;
  MsgLine, MsgCol, MsgFile : Array[0..MAXMSG - 1] Of LongInt;
  MsgKind : Array[0..MAXMSG - 1] Of Byte;
  MsgCount, MsgSel : LongInt;
  MsgFiles : Array[0..MAXMF - 1] Of String;   { chemins complets cites par OBERONC }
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
  PrgMem : LongInt;                    { \SHAREMEM\ZOBC.PRG }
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
  Assign(F, D + 'OBDEV.$$$');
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
{ Coloration syntaxique de l'Oberon                                     }
{ ==================================================================== }
{ LexLine analyse la ligne S qui commence dans l'etat St (profondeur des
  commentaires (* ... *) ouverts aux lignes precedentes) et rend l'etat a
  la fin de la ligne ; avec Paint, la couleur de chaque caractere est mise
  dans Col. Le meme code sert au calcul des etats de debut de ligne
  (StateAt) et au dessin. Les commentaires de l'Oberon s'imbriquent :
  "(* a (* b *) c *)" est un seul commentaire. Les chaines ("..." ou,
  en Oberon-2, '...') s'arretent a la fin de la ligne et n'ont pas de
  caractere d'echappement. L'Oberon distingue la casse : BEGIN est un mot
  reserve, begin un identificateur. Un nom de module de la bibliotheque
  integree suivi d'un point colore aussi le nom qualifie (Out.String). La
  marque d'exportation ("*" ou "-" juste apres un nom declare, suivie de
  ",", ":", "=", ";" ou, sur une ligne PROCEDURE, de "(") est en rouge. }

Var
  Col : Array[0..257] Of LongInt;      { couleurs des caracteres de la ligne analysee }
  LexPaint : Boolean;
  LexProcLine : Boolean;               { la ligne analysee commence par PROCEDURE }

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

{ mot reserve de l'Oberon (casse exacte) ? }
Function IsObKw(Const Wd : String) : Boolean;
Var T : String;
Begin
  T := ' ' + Wd + ' ';
  IsObKw := (Pos(T, KW1) > 0) Or (Pos(T, KW2) > 0);
End;

{ identificateur predefini (INTEGER, NEW, LEN, ASSERT...) ? }
Function IsObStd(Const Wd : String) : Boolean;
Var T : String;
Begin
  T := ' ' + Wd + ' ';
  IsObStd := (Pos(T, SI1) > 0) Or (Pos(T, SI2) > 0);
End;

{ module de la bibliotheque integree (Out, In, Files...) ? }
Function IsLibMod(Const Wd : String) : Boolean;
Begin
  IsLibMod := (Wd <> '') And (Pos(' ' + Wd + ' ', LB1) > 0);
End;

Function WordColor(Const Wd : String) : LongInt;
Var T : String;
Begin
  T := ' ' + Wd + ' ';
  If (Pos(T, KW1) > 0) Or (Pos(T, KW2) > 0) Then WordColor := C_KW
  Else If (Pos(T, SI1) > 0) Or (Pos(T, SI2) > 0) Or (Pos(T, LB1) > 0) Then WordColor := C_TYPE
  Else WordColor := C_TEXT;
End;

{ marque d'exportation en K (S[K] = '*' ou '-') apres un nom ? }
Function IsExportMark(Const S : String; K : LongInt) : Boolean;
Var J, N : LongInt; C : Char;
Begin
  IsExportMark := False;
  N := Length(S);
  If (K > N) Or ((S[K] <> '*') And (S[K] <> '-')) Then Exit;
  { "*)" : fin de commentaire mal placee, pas une marque }
  If (S[K] = '*') And (K < N) And (S[K + 1] = ')') Then Exit;
  J := K + 1;
  While (J <= N) And (S[J] = ' ') Do Inc(J);
  If J > N Then Exit;
  C := S[J];
  If (C = ',') Or (C = ';') Or (C = '=') Then IsExportMark := True
  Else If C = ':' Then IsExportMark := Not ((J < N) And (S[J + 1] = '='))
  Else If C = '(' Then IsExportMark := LexProcLine And Not ((J < N) And (S[J + 1] = '*'));
End;

{ identificateur ou mot reserve en K ; rend l'indice qui suit (apres le
  nom qualifie d'un module integre et la marque d'exportation) }
Function LexIdent(Const S : String; K : LongInt) : LongInt;
Var J, N, J2, M : LongInt; Wd : String;
Begin
  N := Length(S);
  J := K;
  While (J <= N) And IsIdCh(S[J]) Do Inc(J);
  Wd := Copy(S, K, J - K);
  SetC(K, J - 1, WordColor(Wd));
  { Out.String : le nom qualifie d'un module integre }
  If IsLibMod(Wd) And (J < N) And (S[J] = '.') And IsLetter(S[J + 1]) Then
  Begin
    J2 := J + 1;
    While (J2 <= N) And IsIdCh(S[J2]) Do Inc(J2);
    SetC(J, J2 - 1, C_TYPE);
    J := J2;
  End
  Else If (WordColor(Wd) = C_TEXT) Or LexProcLine Then
  Begin
    { marque d'exportation : "Nom*" ou "Nom -" (lecture seule) }
    M := J;
    While (M <= N) And (S[M] = ' ') Do Inc(M);
    If (M <= N) And IsExportMark(S, M) And (WordColor(Wd) <> C_KW) Then
    Begin
      SetC(M, M, C_EXP);
      J := M + 1;
    End;
  End;
  LexIdent := J;
End;

{ nombre en K : 1000, 3.14, 1.0E-3, 1.5D3 (LONGREAL), 0FFH (hexadecimal),
  41X (caractere de code hexadecimal 41) ; "1..10" est un intervalle, pas
  un reel }
Function LexNumber(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  { chiffres et lettres hexadecimales }
  While (J <= N) And (IsDigit(S[J]) Or ((S[J] >= 'A') And (S[J] <= 'F'))) Do Inc(J);
  If (J <= N) And ((S[J] = 'H') Or (S[J] = 'X')) Then Inc(J)
  Else If (J <= N) And (S[J] = '.') And Not ((J < N) And (S[J + 1] = '.')) Then
  Begin
    { reel : partie decimale et exposant E (ou D) }
    Inc(J);
    While (J <= N) And IsDigit(S[J]) Do Inc(J);
    If (J <= N) And ((S[J] = 'E') Or (S[J] = 'D')) Then
    Begin
      Inc(J);
      If (J <= N) And ((S[J] = '+') Or (S[J] = '-')) Then Inc(J);
      While (J <= N) And IsDigit(S[J]) Do Inc(J);
    End;
  End;
  SetC(K, J - 1, C_NUM);
  LexNumber := J;
End;

{ chaine '...' ou "..." en K (pas d'echappement) ; rend l'indice qui suit }
Function LexString(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt; Q : Char;
Begin
  N := Length(S);
  Q := S[K];
  J := K + 1;
  While (J <= N) And (S[J] <> Q) Do Inc(J);
  If J > N Then J := N;
  SetC(K, J, C_STR);
  LexString := J + 1;
End;

Function LexLine(Const S : String; St : LongInt; Paint : Boolean) : LongInt;
Var K, N, D : LongInt; Ch : Char;
Begin
  LexPaint := Paint;
  N := Length(S);
  If Paint Then For K := 1 To N Do Col[K] := C_TEXT;
  D := St;
  If (D < 0) Or (D > MAXDEPTH) Then D := 0;
  K := 1;
  While (K <= N) And (S[K] = ' ') Do Inc(K);
  LexProcLine := (D = 0) And (Copy(S, K, 9) = 'PROCEDURE');
  K := 1;
  While K <= N Do
  Begin
    Ch := S[K];
    If D > 0 Then
    Begin
      { dans un commentaire : "(*" en ouvre un autre, "*)" en ferme un }
      If (Ch = '(') And (K < N) And (S[K + 1] = '*') Then
      Begin
        SetC(K, K + 1, C_CMT);
        If D < MAXDEPTH Then Inc(D);
        K := K + 2;
      End
      Else If (Ch = '*') And (K < N) And (S[K + 1] = ')') Then
      Begin
        SetC(K, K + 1, C_CMT);
        Dec(D);
        K := K + 2;
      End
      Else
      Begin
        SetC(K, K, C_CMT);
        Inc(K);
      End;
      Continue;
    End;
    If (Ch = '(') And (K < N) And (S[K + 1] = '*') Then
    Begin
      SetC(K, K + 1, C_CMT);
      D := 1;
      K := K + 2;
      Continue;
    End;
    If (Ch = '''') Or (Ch = '"') Then
    Begin
      K := LexString(S, K);
      Continue;
    End;
    If IsDigit(Ch) Then
    Begin
      K := LexNumber(S, K);
      Continue;
    End;
    If IsLetter(Ch) Then
    Begin
      K := LexIdent(S, K);
      Continue;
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
    { aide, reference : texte sans coloration de l'Oberon }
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

{ explorateur (demande 383) : la fenetre Explorateur, rangee contre le
  bord gauche de la zone de travail, laisse les autres fenetres a sa
  droite ; EdLeft : abscisse de la zone des sources (0 sans explorateur
  range a gauche) }
Function EdLeft : LongInt;
Begin
  EdLeft := 0;
  If (TreeWin >= 0) And Wins[TreeWin].Used And Not Wins[TreeWin].Max And (Wins[TreeWin].X = 0) And
     (Wins[TreeWin].W < CW - 160) Then EdLeft := Wins[TreeWin].W;
End;

{ largeur de la fenetre Explorateur rangee a gauche }
Function TreeWidth : LongInt;
Begin
  TreeWidth := MaxI(150, MinI(216, CW Div 3));
End;

{ repertoire courant entre deux lancements : le dossier de l'explorateur,
  sinon le repertoire de travail }
Function HomeDir : String;
Begin
  If ExpDir <> '' Then HomeDir := ExpDir Else HomeDir := WorkDir;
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
  If Wins[W].Kind = WK_MSG Then ContentLines := MsgCount
  Else If Wins[W].Kind = WK_TREE Then ContentLines := TrN
  Else ContentLines := Wins[W].NLines;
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
  Else If Wins[W].Kind = WK_TREE Then
  Begin
    T := 'Explorateur';
    If TrN > 0 Then T := T + ' - ' + TrName[0];
  End
  Else If Wins[W].Caption <> '' Then T := Wins[W].Caption
  Else If Wins[W].FileName = '' Then T := 'SANSNOM' + IStr(Wins[W].Untitled) + '.OBN'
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

Procedure DrawIcon(Hps, I, X, Y : LongInt); Forward;
Function IsObFile(N : String) : Boolean; Forward;

{ icone d'une ligne de l'explorateur : dossier ferme / ouvert, source
  Oberon (.Mod, .obn, .ob, .obr) ou projet .OBP, autre fichier }
Function TreeIcon(I : LongInt) : LongInt;
Var E : String;
Begin
  If TrDir[I] Then
  Begin
    If TrOpen[I] Then TreeIcon := 15 Else TreeIcon := 14;
    Exit;
  End;
  E := ExtOf(TrName[I]);
  If IsObFile(TrName[I]) Or (E = '.OBP') Then TreeIcon := 17
  Else TreeIcon := 16;
End;

{ une ligne de l'explorateur : retrait, icone, + / - d'un dossier, nom }
Procedure PaintTreeRow(Hps, I, X1, Y, X2, Fg, Bg : LongInt);
Var X : LongInt; S : String;
Begin
  FillR(Hps, X1, Y, X2, Y + CHH, CLR_WHITE);
  If I >= TrN Then Exit;
  X := X1 + 2 + TrLevel[I] * 12 - Wins[TreeWin].LeftC * CHW;
  If (X >= X1) And (X + 16 <= X2) Then DrawIcon(Hps, TreeIcon(I), X, Y);
  X := X + 19;
  S := TrName[I];
  If TrDir[I] And (TrLevel[I] > 0) Then
  Begin
    If TrOpen[I] Then S := '- ' + S Else S := '+ ' + S;
  End;
  If Bg <> CLR_WHITE Then FillR(Hps, MaxI(X1, X - 2), Y, MinI(X2, X + Length(S) * CHW + 2), Y + CHH, Bg);
  If X >= X1 Then TextAt(Hps, X, Y, X2, S, Fg, Bg)
  Else If X + Length(S) * CHW > X1 Then
    TextAt(Hps, X1, Y, X2, Copy(S, (X1 - X + CHW - 1) Div CHW + 1, 255), Fg, Bg);
End;

Procedure PaintText(Hps, W : LongInt; Active : Boolean);
Var X1, Y1, X2, Y2, R, K, I, Fg, Bg : LongInt; S : String;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  R := (Y2 - Y1 + CHH - 1) Div CHH;
  If Wins[W].Kind = WK_TREE Then
  Begin
    For K := 0 To R - 1 Do
    Begin
      I := Wins[W].TopL + K;
      Fg := CLR_BLACK; Bg := CLR_WHITE;
      If (I < TrN) And (I = TrSel) Then
      Begin
        If Active Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
        Else Bg := CLR_PALEGRAY;
      End;
      If Y1 + (K + 1) * CHH > Y2 Then
      Begin
        FillR(Hps, X1, Y1 + K * CHH, X2, Y2, CLR_WHITE);
        Break;
      End;
      PaintTreeRow(Hps, I, X1, Y1 + K * CHH, X2, Fg, Bg);
    End;
    Exit;
  End;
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
  NICON = 18;
  { boutons : commande (0 : separateur) et icone }
  NTB = 17;
  TbCmd : Array[0..NTB - 1] Of LongInt = (CM_NEW, CM_OPEN, CM_SAVE, 0, CM_CUT, CM_COPY, CM_PASTE, 0,
    CM_UNDO, CM_REDO, CM_FIND, CM_GOIMPORT, 0, CM_COMPILE, CM_RUN, CM_STOP, CM_VMSG);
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
    { 9 Compiler : Oberon (Ob) }
    '................', '..bbbb..kkkkk...', '.bb..bb.kk..kk..', '.bb..bb.kk..kk..',
    '.bb..bb.kkkkk...', '.bb..bb.kk..kk..', '.bb..bb.kk..kk..', '..bbbb..kkkkk...',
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
    { 13 Module importe / declaration }

    '................', 'kkkkkk..........', 'kwwwwk..........', 'kwbbwk...b......',
    'kwwwwk...bb.....', 'kwbbwkbbbbbb....', 'kwwwwk...bb.....', 'kkkkkk...b......',
    '..........kkkkkk', '......b...kwwwwk', '.....bb...kwRRwk', '....bbbbbbkwwwwk',
    '.....bb...kwRRwk', '......b...kwwwwk', '..........kkkkkk', '................',
    { 14 dossier ferme, 15 dossier ouvert, 16 fichier, 17 source Oberon (OB) :
      lignes de l'explorateur (demande 383), sur fond blanc }
    'wwwwwwwwwwwwwwww', 'wwwwwwwwwwwwwwww', 'wwkkkkwwwwwwwwww', 'wkyyyykwwwwwwwww',
    'kyyyyyykkkkkkkww', 'kyyyyyyyyyyyyykw', 'kyyyyyyyyyyyyykw', 'kyyyyyyyyyyyyykw',
    'kyyyyyyyyyyyyykw', 'kyyyyyyyyyyyyykw', 'kyyyyyyyyyyyyykw', 'kYYYYYYYYYYYYYkw',
    'kkkkkkkkkkkkkkkw', 'wwwwwwwwwwwwwwww', 'wwwwwwwwwwwwwwww', 'wwwwwwwwwwwwwwww',
    'wwwwwwwwwwwwwwww', 'wwwwwwwwwwwwwwww', 'wwkkkkwwwwwwwwww', 'wkyyyykwwwwwwwww',
    'kyyyyyykkkkkkwww', 'kyyyyyyyyyyyykww', 'kyykkkkkkkkkkkkk', 'kyykYYYYYYYYYYYk',
    'kykYYYYYYYYYYYkw', 'kykYYYYYYYYYYYkw', 'kkYYYYYYYYYYYkww', 'kkYYYYYYYYYYYkww',
    'kkkkkkkkkkkkkwww', 'wwwwwwwwwwwwwwww', 'wwwwwwwwwwwwwwww', 'wwwwwwwwwwwwwwww',
    'wwwwwwwwwwwwwwww', 'wwwgggggggggwwww', 'wwwgwwwwwwwggwww', 'wwwgwwwwwwwgwgww',
    'wwwgwwwwwwwggggw', 'wwwgwkkkkkwwwwgw', 'wwwgwwwwwwwwwwgw', 'wwwgwkkkkkkkwwgw',
    'wwwgwwwwwwwwwwgw', 'wwwgwkkkkkkwwwgw', 'wwwgwwwwwwwwwwgw', 'wwwgwkkkkkkkwwgw',
    'wwwgwwwwwwwwwwgw', 'wwwgwwwwwwwwwwgw', 'wwwggggggggggggw', 'wwwwwwwwwwwwwwww',
    'wwwwwwwwwwwwwwww', 'wwwgggggggggwwww', 'wwwgwwwwwwwggwww', 'wwwgwwwwwwwgwgww',
    'wwwgwwwwwwwggggw', 'wwwgwwwwwwwwwwgw', 'wwwgwwwwwwwwwwgw', 'wwwgwwbwwbbwwwgw',
    'wwwgwbwbwbwbwwgw', 'wwwgwbwbwbbwwwgw', 'wwwgwbwbwbwbwwgw', 'wwwgwwbwwbbwwwgw',
    'wwwgwwwwwwwwwwgw', 'wwwgwwwwwwwwwwgw', 'wwwggggggggggggw', 'wwwwwwwwwwwwwwww');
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
    GitBusy : Boolean;                 { GIT.EXE en cours (Telecharger un projet, demande 383) }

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
    CM_NEW : TbHint := 'Nouveau module Oberon (Ctrl+N)';
    CM_OPEN : TbHint := 'Ouvrir un fichier (Ctrl+O)';
    CM_SAVE : TbHint := 'Enregistrer (F2)';
    CM_CUT : TbHint := Acc('Couper la s^election (Ctrl+X)');
    CM_COPY : TbHint := Acc('Copier la s^election (Ctrl+C)');
    CM_PASTE : TbHint := 'Coller (Ctrl+V)';
    CM_UNDO : TbHint := 'Annuler (Ctrl+Z)';
    CM_REDO : TbHint := Acc('R^etablir (Ctrl+Y)');
    CM_FIND : TbHint := 'Rechercher (Ctrl+F)';
    CM_GOIMPORT : TbHint := Acc('Module import^e ou d^eclaration sous le curseur (F12)');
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
  Else If GitBusy Then S := Acc('T^el^echargement en cours (GIT.EXE)...')
  Else S := Acc('F9 Compiler  Ctrl+F9 Ex^ecuter  F8 Erreur suivante  F1 Aide');
  If (StatusMsg = '') And Not CompBusy And Not GitBusy And ((X - 14) Div CHW < Length(S)) Then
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
      TextCenter(Hps, 0, WorkTop, CW, WorkH, Acc('Fichier, Nouveau (Ctrl+N), Ouvrir (Ctrl+O) ou Exemples : un module Oberon'),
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

{ titre de la fenetre principale : "Oberon Developer - FICHIER.MOD" }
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
    Else T := T + ' - SANSNOM' + IStr(Wins[W].Untitled) + '.OBN';
  End;
  If ProjName <> '' Then T := T + ' [' + NameOf(ProjName) + ']'
  Else If (ExpDir <> '') And (TrN > 0) Then T := T + ' [' + TrName[0] + ']';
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
Var N, K, J, L : LongInt;
Begin
  { la place de la cascade qui suit celle de la fenetre de source la plus
    haute (un document vide remplace ne decale pas la cascade) ; a droite
    de l'explorateur (EdLeft) }
  L := EdLeft;
  N := NZ Mod 6;
  For K := NZ - 1 DownTo 0 Do
  Begin
    J := ZOrd[K];
    If (J <> W) And Wins[J].Used And (Wins[J].Kind = WK_EDIT) Then
    Begin
      If (Wins[J].X >= L + 6) And ((Wins[J].X - L - 6) Mod 22 = 0) And ((Wins[J].X - L - 6) Div 22 < 6) Then
        N := ((Wins[J].X - L - 6) Div 22 + 1) Mod 6;
      Break;
    End;
  End;
  Wins[W].X := L + 6 + N * 22;
  Wins[W].Y := 4 + N * 22;
  Wins[W].W := MaxI(220, CW - L - 40 - N * 22);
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
  intermediaire : OBERONC lit les memes octets qu'avant. }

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
  If Not HasExt(N) And Not FileExists(N) Then N := N + '.OBN';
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
Var L, K : LongInt;
Begin
  If W = MsgWin Then MsgWin := -1;
  { la fenetre Explorateur fermee : le dossier aussi ; les fenetres
    rangees contre elle reprennent la place }
  If W = TreeWin Then
  Begin
    L := EdLeft;
    TreeWin := -1;
    ExpDir := '';
    TrN := 0; TrSel := 0; OpenN := 0;
    StatusMsg := Acc('Dossier ferm^e.');
    If L > 0 Then
      For K := 0 To MAXWIN - 1 Do
        If Wins[K].Used And (K <> W) And Not Wins[K].Max And (Wins[K].X >= L) Then
        Begin
          { la place de l'explorateur est rendue }
          Wins[K].X := Wins[K].X - L;
          Wins[K].W := Wins[K].W + L;
        End;
  End;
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
Var K, N, C, R, I, Wd, Ht, W, AH, L : LongInt;
Begin
  If NZ = 0 Then Exit;
  { l'explorateur a gauche sur toute la hauteur ; Messages en bas sur le
    reste de la largeur, les sources en grille au-dessus }
  AH := AreaH;
  { l'explorateur reste range a gauche, sur toute la hauteur }
  L := 0;
  If (TreeWin >= 0) And Wins[TreeWin].Used Then
  Begin
    Wins[TreeWin].Max := False;
    Wins[TreeWin].X := 0; Wins[TreeWin].Y := 0;
    Wins[TreeWin].W := TreeWidth; Wins[TreeWin].H := AreaH;
    L := EdLeft;
  End;
  If (MsgWin >= 0) And Wins[MsgWin].Used Then
  Begin
    Wins[MsgWin].Max := False;
    Wins[MsgWin].H := MaxI(80, AreaH Div 4);
    Wins[MsgWin].X := L; Wins[MsgWin].W := CW - L;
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
  Wd := (CW - L) Div C; Ht := AH Div R;
  I := 0;
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If Wins[W].Kind = WK_EDIT Then
    Begin
      Wins[W].Max := False;
      Wins[W].X := L + (I Mod C) * Wd; Wins[W].Y := (I Div C) * Ht;
      Wins[W].W := Wd; Wins[W].H := Ht;
      { derniere rangee incomplete : les fenetres s'elargissent }
      If (I Div C = R - 1) And (N Mod C <> 0) Then
      Begin
        Wins[W].W := (CW - L) Div (N Mod C);
        Wins[W].X := L + (I Mod C) * Wins[W].W;
      End;
      Inc(I);
    End;
  End;
  Redraw;
End;

Procedure Cascade;
Var K, W, L, N, I : LongInt;
Begin
  { l'explorateur reste range a gauche ; les autres en cascade a sa droite }
  L := 0; N := NZ; I := 0;
  If (TreeWin >= 0) And Wins[TreeWin].Used Then
  Begin
    Wins[TreeWin].Max := False;
    Wins[TreeWin].X := 0; Wins[TreeWin].Y := 0;
    Wins[TreeWin].W := TreeWidth; Wins[TreeWin].H := AreaH;
    L := EdLeft;
    Dec(N);
  End;
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If W = TreeWin Then Continue;
    Wins[W].Max := False;
    Wins[W].X := L + I * 22; Wins[W].Y := I * 22;
    Wins[W].W := MaxI(200, CW - L - (N - 1) * 22);
    Wins[W].H := MaxI(120, AreaH - (N - 1) * 22);
    Inc(I);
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
    StatusMsg := Acc('Fen^xtre en lecture seule (aide d''Oberon Developer)');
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

{ --- retrait automatique de l'Oberon ---
  CodeOf : la ligne sans ses commentaires ni ses chaines (remplaces par
  des blancs), sans blancs aux extremites ; la casse est gardee
  (l'Oberon la distingue). St : profondeur des commentaires au debut de

  la ligne (une ligne peut etre dans un commentaire ouvert plus haut). }
Function CodeOfSt(S : String; St : LongInt) : String;
Var K : LongInt;
Begin
  Dummy := LexLine(S, St, True);
  For K := 1 To Length(S) Do
    If (Col[K] = C_CMT) Or (Col[K] = C_STR) Then S[K] := ' ';
  CodeOfSt := Trim(S);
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
  Else EndsWord := Not IsIdCh(T[N - M]);
End;

{ le texte T commence-t-il par le mot Wd ? }
Function StartsWord(Const T, Wd : String) : Boolean;
Var M : LongInt;
Begin
  M := Length(Wd);
  StartsWord := (Copy(T, 1, M) = Wd) And ((Length(T) = M) Or Not IsIdCh(T[M + 1]));
End;

{ position du mot Wd (mot entier, casse exacte) dans T ; 0 : absent }
Function WordPos(Const T, Wd : String) : LongInt;
Var K, M, P : LongInt;
Begin
  WordPos := 0;
  M := Length(Wd);
  P := 0;
  Repeat
    K := Pos(Wd, Copy(T, P + 1, 255));
    If K = 0 Then Exit;
    K := K + P;
    If ((K = 1) Or Not IsIdCh(T[K - 1])) And ((K + M > Length(T)) Or Not IsIdCh(T[K + M])) Then
    Begin
      WordPos := K;
      Exit;
    End;
    P := K;
  Until False;
End;

{ une ligne de code (CodeOf) ouvre-t-elle un bloc ? (la suivante prend un
  niveau de plus) : THEN, DO, OF, ELSE, BEGIN, LOOP, REPEAT en fin de
  ligne, RECORD ou RECORD (Base) que la ligne ne ferme pas par END, ou
  VAR, CONST, TYPE, IMPORT seuls sur la ligne (section de declarations) }
Function ObOpens(Const T : String) : Boolean;
Var R : LongInt;
Begin
  ObOpens := False;
  If T = '' Then Exit;
  R := WordPos(T, 'RECORD');
  If (R > 0) And (WordPos(Copy(T, R, 255), 'END') = 0) Then
  Begin
    ObOpens := True;
    Exit;
  End;
  If T[Length(T)] = ';' Then Exit;
  ObOpens := EndsWord(T, 'THEN') Or EndsWord(T, 'DO') Or EndsWord(T, 'OF') Or EndsWord(T, 'ELSE') Or
             EndsWord(T, 'BEGIN') Or EndsWord(T, 'LOOP') Or EndsWord(T, 'REPEAT') Or
             (T = 'VAR') Or (T = 'CONST') Or (T = 'TYPE') Or (T = 'IMPORT');
End;

{ une ligne qui commence par un de ces mots ferme le bloc precedent (elle
  revient au retrait de la ligne qui l'a ouvert) ; "|" (branche suivante
  d'un CASE) seulement apres une instruction }
Function ObCloser(Const T : String; PrevOpens : Boolean) : Boolean;
Begin
  ObCloser := StartsWord(T, 'END') Or StartsWord(T, 'ELSE') Or StartsWord(T, 'ELSIF') Or
              StartsWord(T, 'UNTIL') Or ((Copy(T, 1, 1) = '|') And Not PrevOpens);
End;

{ BEGIN, VAR, CONST, TYPE et PROCEDURE en debut de ligne commencent une
  section du module ou de la procedure : elle se place au retrait de
  l'en-tete }
Function IsSection(Const T : String) : Boolean;
Begin
  IsSection := StartsWord(T, 'BEGIN') Or StartsWord(T, 'VAR') Or StartsWord(T, 'CONST') Or
               StartsWord(T, 'TYPE') Or StartsWord(T, 'PROCEDURE');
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

{ retrait de l'en-tete de section qui precede la ligne L : la premiere
  ligne MODULE, PROCEDURE, VAR, CONST ou TYPE (pas BEGIN) dont le retrait
  ne depasse pas Lim ; -1 : aucune }
Function SectionIndent(W, L, Lim : LongInt) : LongInt;
Var K, N, I : LongInt; T : String;
Begin
  SectionIndent := -1;
  K := L - 1;
  N := 0;
  While (K >= 0) And (N < 300) Do
  Begin
    T := CodeOf(W, K);
    If T <> '' Then
    Begin
      I := IndentOf(GetLine(W, K));
      If (I <= Lim) And Not StartsWord(T, 'BEGIN') And
         (IsSection(T) Or StartsWord(T, 'MODULE')) Then
      Begin
        SectionIndent := I;
        Exit;
      End;
      If I < Lim Then Lim := I;
    End;
    Dec(K);
    Inc(N);
  End;
End;

{ retrait voulu pour la ligne L d'apres la ligne de code precedente
  (Closer : la ligne L ferme un bloc ou commence une section) ; -1 : rien
  a dire }
Function WantIndent(W, L : LongInt; Var Closer : Boolean) : LongInt;
Var P, I, Sx : LongInt; T, PT : String; Op : Boolean;
Begin
  WantIndent := -1;
  Closer := False;
  P := PrevCodeLine(W, L);
  If P < 0 Then Exit;
  PT := CodeOf(W, P);
  Op := ObOpens(PT);
  I := IndentOf(GetLine(W, P));
  T := CodeOf(W, L);
  If IsSection(T) And Not Op Then
  Begin
    Sx := SectionIndent(W, L, I);
    If Sx >= 0 Then
    Begin
      Closer := True;
      WantIndent := Sx;
      Exit;
    End;
  End;
  If Op Then I := I + TABSZ;
  Closer := ObCloser(T, Op);
  If Closer Then I := MaxI(0, I - TABSZ);
  WantIndent := I;
End;

{ frappe d'un caractere ; le mot END, ELSE, ELSIF ou UNTIL acheve seul
  sur sa ligne revient aussitot au retrait du bloc qu'il ferme (comme le
  fait Entree) }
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
  If (C >= 'A') And (C <= 'Z') And (Wins[W].CX = Length(S)) Then
  Begin
    T := Trim(S);
    If (T = 'END') Or (T = 'ELSE') Or (T = 'ELSIF') Or (T = 'UNTIL') Then

    Begin
      Ind := IndentOf(S);
      Want := WantIndent(W, Wins[W].CY, Cl);
      If Cl And (Want >= 0) And (Want < Ind) And (Ind - Want <= TABSZ) Then
      Begin
        SetLine(W, Wins[W].CY, Copy(S, Ind - Want + 1, 255));
        Wins[W].CX := Wins[W].CX - (Ind - Want);
      End;
    End;
  End;
  ShowCursor(W);
End;

{ Entree : la ligne courante qui ferme un bloc (end, else, begin...) et
  qui est encore au retrait du bloc revient d'un niveau ; puis la ligne
  est coupee et la nouvelle ligne prend le retrait de la courante, un
  niveau de plus apres une ligne qui ouvre un bloc (is, then, loop...) }
Procedure NewLine(W : LongInt);
Var S, Before, After : String; K, I, Ind, Want : LongInt; Cl : Boolean;
Begin
  If DeleteSel(W) Then ;
  S := GetLine(W, Wins[W].CY);
  Ind := IndentOf(S);
  If (Trim(Copy(S, 1, Wins[W].CX)) <> '') And (Ind < Length(S)) Then
  Begin
    Want := WantIndent(W, Wins[W].CY, Cl);
    If Cl And (Want >= 0) And (Want < Ind) And (Ind - Want <= TABSZ) Then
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
  { la partie avant le curseur ouvre-t-elle un bloc ? (sans commentaire) }
  If ObOpens(CodeOfSt(Before, StateAt(W, Wins[W].CY))) Then K := K + TABSZ;
  I := Wins[W].CY + 1;
  If Not DocIns(W, I, Spaces(K) + After) Then Exit;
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
  vide devient "(* ligne *)", le "(*" place au retrait le plus petit des
  lignes non vides (les commentaires de l'Oberon s'imbriquent : une ligne
  qui contient deja un commentaire peut etre commentee) ; decommenter
  retire "(*" en tete et "*)" en fin de ligne }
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
        SetLine(W, K, Copy(PadTo(S, M), 1, M) + '(* ' + Copy(S, M + 1, 255) + ' *)');
    End
    Else
    Begin
      P := IndentOf(S);
      T := Copy(S, P + 1, 255);
      N := Length(T);
      If (N >= 4) And (Copy(T, 1, 2) = '(*') And (Copy(T, N - 1, 2) = '*)') Then
      Begin
        T := Copy(T, 3, N - 4);
        If (T <> '') And (T[1] = ' ') Then Delete(T, 1, 1);
        If (T <> '') And (T[Length(T)] = ' ') Then Delete(T, Length(T), 1);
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
{ Fenetre Messages et diagnostics d'OBERONC                               }
{ ==================================================================== }

Var DiagDir : String;                  { repertoire courant d'OBERONC (chemins relatifs) }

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

{ Analyse d'une ligne de la sortie d'OBERONC (contrat) :
    CHEMIN(ligne,col): erreur: message
    CHEMIN(ligne,col): avertissement: message
    OBERONC: erreur: message              (sans position)
    OBLIB(ligne,col): erreur: message      (bibliotheque integree)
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
  Else If (UpStr(Head) <> 'OBERONC') And (UpStr(Head) <> 'OBERONC.EXE') Then Fi := Head;
  ParseDiag := Kind;
End;

{ ajouter une ligne d'OBERONC a la fenetre Messages (chemins abreges en
  NOM.MOD) ; rend le genre }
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
    If UpStr(Fi) = 'OBLIB' Then
    Begin
      { bibliotheque integree a OBERONC : pas de fichier a ouvrir }
      If Ln > 0 Then T := 'OBLIB(' + IStr(Ln) + ',' + IStr(Cl) + '): ' + T + ': ' + Tx
      Else T := 'OBLIB: ' + T + ': ' + Tx;
      MsgAdd(T, Kind, -1, -1, 0);
      Exit;
    End;
    { chemin relatif (OBERONC sans /FULLPATHS) : relatif au repertoire d'OBERONC }
    If (Fi <> '') And (Pos(':', Fi) = 0) And (Fi[1] <> '\') Then Fi := DiagDir + Fi;
    If Fi <> '' Then F := AddMsgFile(FullPath(Fi));
    If Fi = '' Then T := 'OBERONC: ' + T + ': ' + Tx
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
    { a droite de l'explorateur range a gauche (EdLeft) }
    Wins[W].X := EdLeft; Wins[W].W := CW - EdLeft;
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
{ Reglages (OBERDEV.INI) et fichiers recents                              }
{ ==================================================================== }

Var
  WinPosX, WinPosY, WinPosW, WinPosH : LongInt;   { position enregistree de la fenetre }
  ObcFixed : String;                              { chemin d'OBERONC choisi dans les Options }
  OptNoWarn, OptNoChecks : Boolean;                { /NOWARN, /NOCHECKS }
  OptStack : LongInt;                              { /STACK:octets (0 : valeur d'OBERONC) }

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
  If (TestMode And Not IniTest) Or (IniPath = '') Then Exit;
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
    { repertoire du programme en lecture seule : repertoire de travail du
      lancement (pas le dossier de l'explorateur) }
    If IniDir0 <> '' Then IniPath := IniDir0 + 'OBERDEV.INI' Else IniPath := WorkDir + 'OBERDEV.INI';
    Assign(F, IniPath);
    {$I-} Rewrite(F); {$I+}
    If IOResult <> 0 Then Exit;
  End;
  WriteLn(F, '; Oberon Developer - reglages');
  WriteLn(F, 'Cible=', TargetOpt(Target));
  WriteLn(F, 'Inclure=', OptInc);
  WriteLn(F, 'LimiteErreurs=', OptErrLim);
  WriteLn(F, 'Sortie=', OptOut);
  WriteLn(F, 'Autres=', OptExtra);
  WriteLn(F, 'Pause=', BoolStr(OptPause));
  WriteLn(F, 'Parametres=', RunParams);
  WriteLn(F, 'Oberonc=', ObcFixed);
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
  { demande 383 : dossiers recents de l'explorateur, projets a telecharger }
  For K := 1 To MAXPREC Do
    If PRecent[K] <> '' Then WriteLn(F, 'DossierRecent', K, '=', PRecent[K]);
  If GpSeen Then
  Begin
    WriteLn(F, 'GitProjets=', GpN);
    For K := 1 To GpN Do
    Begin
      WriteLn(F, 'Git', K, 'Nom=', GpName[K]);
      WriteLn(F, 'Git', K, 'Adresse=', GpUrl[K]);
      WriteLn(F, 'Git', K, 'Dossier=', GpDir[K]);
    End;
  End;
  Close(F);
End;

{ GitnNom=, GitnAdresse=, GitnDossier= (n de 1 a MAXGP) ; Faux : autre clef }
Function GpIniKey(Key, V : String) : Boolean;
Var K, N : LongInt; T : String;
Begin
  GpIniKey := False;
  If (Copy(Key, 1, 3) <> 'GIT') Or (Length(Key) < 5) Then Exit;
  K := 4; N := 0;
  While (K <= Length(Key)) And (Key[K] >= '0') And (Key[K] <= '9') And (N <= MAXGP) Do
  Begin
    N := N * 10 + Ord(Key[K]) - 48;
    Inc(K);
  End;
  If (K = 4) Or (N < 1) Or (N > MAXGP) Then Exit;
  T := Copy(Key, K, 255);
  If T = 'NOM' Then GpName[N] := Copy(V, 1, 60)
  Else If T = 'ADRESSE' Then GpUrl[N] := V
  Else If T = 'DOSSIER' Then GpDir[N] := V
  Else Exit;
  GpIniKey := True;
End;

{ lire les reglages du fichier IniPath }
Procedure IniRead;
Var F : Text; S, Key, V : String; P, N, E, K : LongInt; A : Array[0..3] Of LongInt;
Begin
  For K := 1 To MAXGP Do
  Begin
    GpName[K] := ''; GpUrl[K] := ''; GpDir[K] := '';
  End;
  GpN := 0; GpSeen := False;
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
    Else If Key = 'OBERONC' Then ObcFixed := V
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
    End
    Else If (Copy(Key, 1, 13) = 'DOSSIERRECENT') And (Length(Key) = 14) Then
    Begin
      K := Ord(Key[14]) - 48;
      If (K >= 1) And (K <= MAXPREC) Then PRecent[K] := UpStr(V);
    End
    Else If Key = 'GITPROJETS' Then
    Begin
      GpSeen := True;
      If (N >= 0) And (N <= MAXGP) Then GpN := N Else GpN := MAXGP;
    End
    Else If GpIniKey(Key, V) Then ;
  End;
  Close(F);
End;

Procedure IniLoad;
Begin
  IniPath := ExeDir + 'OBERDEV.INI';
  If Not FileExists(IniPath) And FileExists(WorkDir + 'OBERDEV.INI') Then IniPath := WorkDir + 'OBERDEV.INI';
  IniRead;
End;

{ ==================================================================== }
{ Projet (.OBP)                                                         }
{ ==================================================================== }
{ Fichier texte :
    ; Oberon Developer - projet
    Cible=OS2
    Sortie=FIGURES.EXE
    Principal=FIGURES.OBN
    Fichier=FIGURES.OBN
    Fichier=LISTE.OBN
  Les chemins sont relatifs au repertoire du projet ; Principal (le
  module principal, celui que compile OBERONC) est facultatif : sans
  lui, le premier module du projet qu'aucun autre n'importe. }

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
  WriteLn(F, '; Oberon Developer - projet');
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
{ Compilation (OBERONC.EXE en asynchrone) et execution                     }
{ ==================================================================== }

Var
  RunKind : LongInt;                   { travail d'OBERONC en cours (RK_*) }
  CompPid, CompT0, CompKillT : LongInt;
  CompCancel, CompKilled, PendRun : Boolean;
  CompOutN : String;                   { sortie standard d'OBERONC (OBDEVOU.TXT) }
  CompOutF : File;
  CompFiles : Array[1..MAXPF] Of String;
  CompN : LongInt;
  CompDir : String;                    { repertoire courant d'OBERONC (source principal) }
  CompExe : String;
  CompNote : String;                   { remarque de l'EDI sur la compilation (corps choisi...) }
  { derniere compilation }
  LastOk, LastDone : Boolean;
  LastKind, LastCode, LastErrs, LastWarns, LastTime, LastSeq, LastTarget, LastLines, LastSize : LongInt;
  LastExe, LastSig, LastCmd, LastBilan : String;
  CompSig : String;

{ --- ligne de commande d'OBERONC : ArgBuf = "programme#0arguments#0#0" ;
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

{ --- modules Oberon : nom et importations ---
  ScanSrc lit l'en-tete d'un module (document W, ou fichier N si W < 0) :
  le nom qui suit MODULE et la liste IMPORT. ScanName : nom du module (''
  si le texte ne commence pas par MODULE) ; ScanImps : " A B C " (noms
  reels des modules importes) ; ScanAls : " X=A " (alias d'Oberon-2,
  IMPORT X := A) ; ScanImpLine : ligne (0 = premiere) du mot IMPORT (-1 :
  aucune). La lecture s'arrete a la premiere declaration (CONST, TYPE,
  VAR, PROCEDURE, BEGIN, END). }
Var
  ScanName, ScanImps, ScanAls : String;
  ScanImpLine : LongInt;
  ScStage : LongInt;                   { 0 avant MODULE, 1 nom, 2 apres le nom, 3 IMPORT, 4 fini }
  ScPrev : String;                     { nom importe en attente (avant "," ou ";") }
  ScAssign : Boolean;                  { ":=" lu : le nom suivant est le module reel }

Procedure ScanAddImp(Const Nm : String);
Begin
  If (Nm <> '') And (Pos(' ' + Nm + ' ', ScanImps) = 0) And (Length(ScanImps) + Length(Nm) < 250) Then
    ScanImps := ScanImps + Nm + ' ';
End;

{ une ligne de code (sans commentaires ni chaines) de l'en-tete }
Procedure ScanCode(Const T : String; Ln : LongInt);
Var K, J, N : LongInt; Wd : String;
Begin
  N := Length(T);
  K := 1;
  While (K <= N) And (ScStage < 4) Do
  Begin
    If IsLetter(T[K]) Then
    Begin
      J := K;
      While (J <= N) And IsIdCh(T[J]) Do Inc(J);
      Wd := Copy(T, K, J - K);
      K := J;
      Case ScStage Of
        0 : If Wd = 'MODULE' Then ScStage := 1 Else ScStage := 4;
        1 :
          Begin
            ScanName := Wd;
            ScStage := 2;
          End;
        2 :
          If Wd = 'IMPORT' Then
          Begin
            ScStage := 3;
            ScanImpLine := Ln;
            ScPrev := ''; ScAssign := False;
          End
          Else ScStage := 4;
        3 :
          If ScAssign Then
          Begin
            ScanAddImp(Wd);
            If (ScPrev <> '') And (Length(ScanAls) < 220) Then ScanAls := ScanAls + ScPrev + '=' + Wd + ' ';
            ScPrev := '';
            ScAssign := False;
          End
          Else
          Begin
            If ScPrev <> '' Then ScanAddImp(ScPrev);
            ScPrev := Wd;
          End;
      End;
      Continue;
    End;
    If ScStage = 3 Then
    Begin
      If (T[K] = ':') And (K < N) And (T[K + 1] = '=') Then
      Begin
        ScAssign := True;
        Inc(K);
      End
      Else If T[K] = ',' Then
      Begin
        If ScPrev <> '' Then ScanAddImp(ScPrev);
        ScPrev := '';
      End
      Else If T[K] = ';' Then
      Begin
        If ScPrev <> '' Then ScanAddImp(ScPrev);
        ScPrev := '';
        ScStage := 4;
      End;
    End
    Else If (T[K] <> ';') And (T[K] <> ' ') And (ScStage = 0) Then ScStage := 4;
    Inc(K);
  End;
End;

Procedure ScanSrc(W : LongInt; N : String);
Var K, St : LongInt; S : String;
Begin
  ScanName := ''; ScanImps := ' '; ScanAls := ' '; ScanImpLine := -1;
  ScStage := 0; ScPrev := ''; ScAssign := False;
  St := ST_NORMAL;
  If W >= 0 Then
  Begin
    If (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Then Exit;
    For K := 0 To MinI(Wins[W].NLines, 400) - 1 Do
    Begin
      S := GetLine(W, K);
      ScanCode(CodeOfSt(S, St), K);
      St := LexLine(S, St, False);
      If ScStage >= 4 Then Break;
    End;
  End
  Else
  Begin
    If Not ROpen(N) Then Exit;
    K := 0;
    While (K < 400) And (ScStage < 4) And RLine(S) Do
    Begin
      ScanCode(CodeOfSt(S, St), K);
      St := LexLine(S, St, False);
      Inc(K);
    End;
    RClose;
  End;
  If ScPrev <> '' Then ScanAddImp(ScPrev);
End;

{ fichier Oberon (.OBN, .OB, .OBR, et .MOD ouvert dans l'EDI) ? }
Function IsObFile(N : String) : Boolean;
Var E : String;
Begin
  E := ExtOf(N);
  IsObFile := (E = '.OBN') Or (E = '.OB') Or (E = '.OBR') Or (E = '.MOD');
End;

{ document source Oberon ouvert (pas l'aide ni les messages) ? }
Function IsSrcDoc(W : LongInt) : Boolean;
Begin
  IsSrcDoc := (W >= 0) And (W < MAXWIN) And Wins[W].Used And (Wins[W].Kind = WK_EDIT) And
              (Wins[W].Caption = '') And ((Wins[W].FileName = '') Or IsObFile(Wins[W].FileName));
End;

{ un autre source (document ouvert autre que Self, ou fichier du projet
  autre que SelfN) importe-t-il le module Nm ? }
Function ImportedElsewhere(Nm : String; Self : LongInt; SelfN : String) : Boolean;
Var K, W : LongInt;
Begin
  ImportedElsewhere := False;
  If Nm = '' Then Exit;
  For W := 0 To MAXWIN - 1 Do
    If (W <> Self) And IsSrcDoc(W) And ((SelfN = '') Or (Wins[W].FileName <> SelfN)) Then
    Begin
      ScanSrc(W, '');
      If Pos(' ' + Nm + ' ', ScanImps) > 0 Then
      Begin
        ImportedElsewhere := True;
        Exit;
      End;
    End;
  For K := 1 To ProjN Do
    If (ProjF[K] <> SelfN) And ((Self < 0) Or (ProjF[K] <> Wins[Self].FileName)) And (FindDoc(ProjF[K]) < 0) Then
    Begin
      ScanSrc(-1, ProjF[K]);
      If Pos(' ' + Nm + ' ', ScanImps) > 0 Then
      Begin
        ImportedElsewhere := True;
        Exit;
      End;
    End;
End;

{ genre du module du document W : principal (aucun autre source ouvert
  ou du projet ne l'importe) ou de bibliotheque }
Function DocModKind(W : LongInt) : LongInt;
Var Nm : String;
Begin
  DocModKind := MD_NONE;
  If Not IsSrcDoc(W) Then Exit;
  ScanSrc(W, '');
  Nm := ScanName;
  If Nm = '' Then Exit;
  If ImportedElsewhere(Nm, W, Wins[W].FileName) Then DocModKind := MD_LIB Else DocModKind := MD_PROGRAM;
End;

{ genre du module du fichier N : document ouvert, sinon lecture du fichier }
Function ModKindOf(N : String) : LongInt;
Var W : LongInt; Nm : String;
Begin
  W := FindDoc(N);
  If W >= 0 Then
  Begin
    ModKindOf := DocModKind(W);
    Exit;
  End;
  ModKindOf := MD_NONE;
  ScanSrc(-1, N);
  Nm := ScanName;
  If Nm = '' Then Exit;
  If ImportedElsewhere(Nm, -1, N) Then ModKindOf := MD_LIB Else ModKindOf := MD_PROGRAM;
End;

Function KindWord(K : LongInt) : String;
Begin
  Case K Of
    MD_PROGRAM : KindWord := 'module principal';
    MD_LIB : KindWord := Acc('module de biblioth^gque');
  Else
    KindWord := 'fichier';
  End;
End;

{ repertoires des modules importes (/I:) : ceux des Options, puis ceux des
  modules Oberon ouverts qui ne sont pas dans le repertoire du source
  compile (OBERONC y trouve ainsi un module ouvert depuis un autre
  repertoire) ; separes par des points-virgules }
{ repertoire sans "\" final (sauf la racine "C:\") : OBERONC recoit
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
       IsObFile(Wins[J].FileName) Then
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

{ options d'OBERONC tirees des reglages (contrat) ; Syntax : /SYNTAX
  (pas de /O:) ; le source est ajoute ensuite }
Procedure BuildObcArgs(Syntax : Boolean; OutN : String);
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
  { repertoires des modules (/I:), separes par des points-virgules }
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

{ chemin d'OBERONC.EXE : choisi dans les Options, sinon a cote de l'EDI,
  sinon C:\OBERONC.EXE, sinon dans un repertoire du PATH }
Function FindObc : String;
Var P, D : String; K : LongInt;
Begin
  FindObc := '';
  If (ObcFixed <> '') And FileExists(ObcFixed) Then FindObc := ObcFixed
  Else If FileExists(ExeDir + 'OBERONC.EXE') Then FindObc := ExeDir + 'OBERONC.EXE'
  Else If FileExists('C:\OBERONC.EXE') Then FindObc := 'C:\OBERONC.EXE'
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
      If FileExists(D + 'OBERONC.EXE') Then
      Begin
        FindObc := UpStr(D) + 'OBERONC.EXE';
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

{ lancer OBERONC (arguments deja dans ArgBuf) en asynchrone, sortie
  standard dans CompOutN ; faux si impossible }
Function LaunchObc(Kind : LongInt; Obc : String) : Boolean;
Var R, K, H : LongInt; Res : Array[0..1] Of LongInt; PL : PLong;
Begin
  LaunchObc := False;
  CompOutN := WorkDir + 'OBDEVOU.TXT';
  Assign(CompOutF, CompOutN);
  {$I-} Rewrite(CompOutF, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer ') + CompOutN + '.', KindName(Kind), MB_OK Or MB_ERROR);
    Exit;
  End;
  { progression : signature de l'EDI et zeros (OBERONC ecrit la sienne) }
  If PrgMem <> 0 Then
  Begin
    For K := 0 To 31 Do WrL(PrgMem + K * 4, 0);
    WrL(PrgMem, PRG_SIG);
  End;
  CompLastCnt := -1; CompLastPaint := 0;
  RunKind := Kind;
  CompCancel := False; CompKilled := False;
  If CompDir <> '' Then GoDir(CompDir);
  { sortie standard d'OBERONC -> fichier (heritee par le processus fils) }
  PL := @CompOutF;
  H := PL^;
  Dummy := SetStdHandle(-11, H);
  Res[0] := 0; Res[1] := 0;
  CompT0 := KTicks;
  { EXEC_ASYNCRESULT : la fin est lue par DosWaitChild (minuterie 7) }
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Obc));
  Dummy := SetStdHandle(-11, 0);
  GoDir(HomeDir);
  If R <> 0 Then
  Begin
    Close(CompOutF);
    If IOResult <> 0 Then ;
    RunKind := RK_NONE;
    ShowMsg(Acc('Impossible de lancer ') + Obc + ' (erreur ' + IStr(R) + ').', KindName(Kind), MB_OK Or MB_ERROR);
    Exit;
  End;
  CompPid := Res[0];
  CompBusy := True;
  LaunchObc := True;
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
  CompForceSyntax : Boolean;           { pas de module principal : verification seulement }
  { Compiler tout : suite d'appels d'OBERONC (un par fichier) }
  BatchF : Array[1..MAXPF] Of String;
  BatchK : Array[1..MAXPF] Of LongInt; { RK_SYNTAX ou RK_COMPILE }
  BatchN, BatchI : LongInt;            { BatchN = 0 : pas de suite en cours }
  BatchErrs, BatchWarns, BatchT0, BatchLines : LongInt;
  BatchOk : Boolean;
  BatchExe : String;

{ module principal du projet : Principal=, sinon le premier module
  principal (MODULE X) parmi ses fichiers ; '' : aucun }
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
    If IsObFile(ProjF[K]) And (ModKindOf(ProjF[K]) = MD_PROGRAM) Then
    Begin
      ProjMainModule := ProjF[K];
      Exit;
    End;
End;

{ le module principal ouvert le plus recemment actif ('' : aucun) }
Function OpenMainModule : String;
Var K, W : LongInt;
Begin
  OpenMainModule := '';
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    If (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And (Wins[W].FileName <> '') And
       IsObFile(Wins[W].FileName) And (DocModKind(W) = MD_PROGRAM) Then
    Begin
      OpenMainModule := Wins[W].FileName;
      Exit;
    End;
  End;
End;

{ fichier a compiler (CompFiles[1]) : le module principal du projet, sinon
  le fichier actif s'il est un module principal, sinon le dernier module
  principal ouvert (le fichier actif est un module qu'il importe), sinon
  le fichier actif en verification (CompForceSyntax). Rend 1, 0 si rien
  (message deja affiche), -1 si un document sans nom doit d'abord etre
  enregistre. }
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
      CompNote := Acc('Le projet n''a pas de module principal (MODULE X qu''aucun autre n''importe) : ') +
                  Acc('v^erification de ') + NameOf(N) + '.';
    End;
    CompAddFile(N);
    CollectFiles := CompN;
    Exit;
  End;
  If (W < 0) Or (Wins[W].Caption <> '') Then
  Begin
    { fenetre active en lecture seule (aide) : le dernier module principal ouvert }
    M := OpenMainModule;
    If M <> '' Then
    Begin
      CompAddFile(M);
      CollectFiles := 1;
      Exit;
    End;
    ShowMsg(Acc('Aucun source Oberon ^a compiler : ouvrez ou cr^eez un fichier .OBN.'), 'Compiler',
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
    CollectFiles := 1;
    Exit;
  End;
  M := OpenMainModule;
  If M <> '' Then
  Begin
    CompAddFile(M);
    CompNote := NameOf(N) + ' est un ' + KindWord(K) + ' : compilation du module principal ' + NameOf(M) +
                ' (qui l''importe).';
    CollectFiles := 1;
    Exit;
  End;
  CompAddFile(N);
  CompForceSyntax := True;
  If K = MD_LIB Then
    CompNote := NameOf(N) + Acc(' est un module de biblioth^gque : v^erification seulement ; ') +
                Acc('enregistrez le programme qui l''importe pour compiler.')
  Else
    CompNote := NameOf(N) + Acc(' ne commence pas par MODULE Nom; : v^erification seulement.');
  CollectFiles := 1;
End;

{ enregistrer les documents Oberon modifies (OBERONC lit sur le disque
  le source compile ET les modules qu'il importe) ; un repertoire en
  lecture seule (CD-ROM) : le source va dans le repertoire de travail ;
  faux si un enregistrement echoue }
Function SaveForCompile : Boolean;
Var K, J, W : LongInt; Old : String;
Begin
  SaveForCompile := False;
  For W := 0 To MAXWIN - 1 Do
    If Wins[W].Used And (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And Wins[W].Modified And
       (Wins[W].FileName <> '') And IsObFile(Wins[W].FileName) Then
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

{ OBERONC.EXE introuvable : la fenetre Messages le dit (pas de boite
  bloquante) }
Procedure NoCompiler;
Begin
  MsgClear;
  MsgAdd(Acc('Le compilateur Oberon (OBERONC.EXE) est introuvable.'), MK_FAIL, -1, -1, 0);
  If UpStr(ExeDir) = 'C:\' Then
    MsgAdd(Acc('Cherch^e : C:\OBERONC.EXE, puis les r^epertoires du PATH.'), MK_INFO, -1, -1, 0)
  Else
    MsgAdd(Acc('Cherch^e : ') + ExeDir + Acc('OBERONC.EXE, C:\OBERONC.EXE, puis les r^epertoires du PATH.'),
           MK_INFO, -1, -1, 0);
  If ObcFixed <> '' Then MsgAdd(Acc('Chemin des Options (absent) : ') + ObcFixed, MK_INFO, -1, -1, 0);
  MsgAdd(Acc('Installez OBERONC.EXE dans C:\ ou indiquez son chemin dans Projet, Options du compilateur.'),
         MK_INFO, -1, -1, 0);
  StatusMsg := Acc('OBERONC.EXE introuvable : voir la fen^xtre Messages');
  PendRun := False;
  BatchN := 0;
  ShowMessages;
  Redraw;
End;

{ lancer OBERONC sur CompFiles[1] (Kind : RK_COMPILE ou RK_SYNTAX) ;
  les fichiers sont deja enregistres }
Function LaunchJob(Kind : LongInt) : Boolean;
Var Obc : String;
Begin
  LaunchJob := False;
  Obc := FindObc;
  If Obc = '' Then
  Begin
    NoCompiler;
    Exit;
  End;
  CompDir := DirOf(CompFiles[1]);
  DiagDir := CompDir;
  If Kind = RK_COMPILE Then CompExe := OutPath Else CompExe := '';
  ArgBegin(Obc);
  BuildObcArgs(Kind = RK_SYNTAX, RelTo(CompExe, CompDir));
  ArgAdd(QuoteArg(RelTo(CompFiles[1], CompDir)));
  CompSig := MakeSig;
  LastCmd := 'OBERONC ' + ArgText;
  LastKind := Kind; LastTarget := Target; LastExe := CompExe;
  LastLines := SrcLines; LastSize := 0; LastErrs := 0; LastWarns := 0; LastOk := False; LastDone := True;
  LastSeq := EditSeq; LastBilan := '';
  StatusMsg := KindName(Kind) + ' de ' + NameOf(CompFiles[1]);
  If BatchN > 0 Then StatusMsg := StatusMsg + ' (' + IStr(BatchI) + '/' + IStr(BatchN) + ')';
  StatusMsg := StatusMsg + '...';
  Redraw;
  If Not LaunchObc(Kind, Obc) Then Exit;
  LaunchJob := True;
End;

{ etape I de Compiler tout }
Function BatchStep(I : LongInt) : Boolean;
Begin
  BatchI := I;
  CompN := 1;
  CompFiles[1] := BatchF[I];
  CompNote := '';
  BatchStep := LaunchJob(BatchK[I]);
End;

Procedure BatchAdd(N : String; K : LongInt);
Var J : LongInt;
Begin
  If (N = '') Or (BatchN >= MAXPF) Or Not IsObFile(N) Then Exit;
  For J := 1 To BatchN Do
    If BatchF[J] = N Then Exit;
  Inc(BatchN);
  BatchF[BatchN] := N;
  BatchK[BatchN] := K;
End;

{ Compiler tout : modules de bibliotheque (verifies, /SYNTAX), puis
  modules principaux (compiles ; le fichier actif ou le principal du
  projet en dernier : c'est lui qu'Executer lance) ; les

  fichiers du projet s'il y en a un, sinon les fichiers Oberon ouverts }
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
      If (N < MAXPF) And IsObFile(ProjF[K]) Then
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
         IsObFile(Wins[W].FileName) Then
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
    ShowMsg(Acc('Aucun fichier Oberon (.OBN, .OB) enregistr^e n''est ouvert.'), 'Compiler tout',
            MB_OK Or MB_INFORMATION);
    Exit;
  End;
  For K := 1 To N Do Kd[K] := ModKindOf(Fl[K]);
  BatchN := 0;
  For P := 1 To 2 Do
    For K := 1 To N Do
      If (P = 1) And ((Kd[K] = MD_LIB) Or (Kd[K] = MD_NONE)) Then BatchAdd(Fl[K], RK_SYNTAX)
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
  Scope : 0 module principal (fichier actif ou projet), 1 Compiler tout }
Function CompileStart(Kind, Scope : LongInt) : Boolean;
Var R : LongInt;
Begin
  CompileStart := False;
  If GitBusy Then
  Begin
    StatusMsg := Acc('T^el^echargement en cours (GIT.EXE) : attendez sa fin pour compiler.');
    RedrawStatus;
    Exit;
  End;
  If CompBusy Then
  Begin
    StatusMsg := Acc('OBERONC travaille d^ej^a (^Echap ou Annuler pour l''arr^xter)...');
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
  { un module de definition ou d'implementation seul ne donne pas de
    programme : verification }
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

{ minuterie 7 : OBERONC a-t-il fini ? (DosWaitChild sans attente) ; sinon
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
    { ERROR_CHILD_NOT_COMPLETE : OBERONC travaille encore }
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

{ bouton Annuler, Echap ou fermeture de la boite : tuer OBERONC ; la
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

{ fin d'un appel d'OBERONC : sa sortie va dans la fenetre Messages ;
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
    MsgAdd(Acc('Compilation interrompue : OBERONC a ^et^e arr^xt^e (Annuler).'), MK_FAIL, -1, -1, 0);
    StatusMsg := 'Compilation interrompue.';
    PendRun := False;
    LastOk := False;
    LastSig := '';
    BatchN := 0;
    ShowMessages;
    Redraw;
    Exit;
  End;
  { sortie d'OBERONC }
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
    MsgAdd(Acc('OBERONC s''est arr^xt^e anormalement (exception, code ') + IStr(Code) + ').', MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End
  Else If Code = 2 Then
  Begin
    MsgAdd(Acc('Erreur de la ligne de commande d''OBERONC (code 2, usage) : ') + LastCmd, MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End
  Else If (Code <> 0) And (LastErrs = 0) Then
  Begin
    MsgAdd(Acc('OBERONC s''est termin^e avec le code ') + IStr(Code) + '.', MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End;
  If Kind = RK_SYNTAX Then Ok := (Code = 0) And (Term = 0) And (LastErrs = 0)
  Else Ok := (Code = 0) And (Term = 0) And (LastErrs = 0) And FileExists(LastExe);
  If (Kind = RK_COMPILE) And (Code = 0) And (Term = 0) And (LastErrs = 0) And Not FileExists(LastExe) Then
  Begin
    MsgAdd(Acc('OBERONC a r^eussi mais ') + LastExe + Acc(' est introuvable.'), MK_FAIL, -1, -1, 0);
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
    { bilan de l'EDI (apres celui d'OBERONC) }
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
  { meme module principal et memes options ? }
  R := CollectFiles;
  If (R <= 0) Or CompForceSyntax Then Exit;
  CompDir := DirOf(CompFiles[1]);
  ArgBegin('OBERONC');
  BuildObcArgs(False, RelTo(LastExe, CompDir));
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
  OBRUN.CMD (le programme puis PAUSE) }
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
    { CMD.EXE n'enchaine pas deux commandes sur /C : OBRUN.CMD lance le
      programme puis fait PAUSE }
    D := DirOf(Exe);
    If Not DirWritable(D) Then D := WorkDir;
    Bat := D + 'OBRUN.CMD';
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
  GoDir(HomeDir);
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
  { identificateurs des controles des boites }
  ID_DREM = 3;
  ID_OOS2 = 30; ID_OWIN = 31; ID_ODOS = 32; ID_ONOWARN = 34; ID_ONOCHK = 35; ID_OSTACK = 36; ID_OPAUSE = 40; ID_OINC = 41; ID_OERR = 42;
  ID_OOUT = 43; ID_OEXTRA = 45; ID_OOBC = 46; ID_ODEF = 47; ID_OHELP = 48; ID_OGRP = 49;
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

{ racine carree entiere (dessin du croissant) }
Function ISqrt(V : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  While (R + 1) * (R + 1) <= V Do Inc(R);
  ISqrt := R;
End;

{ texte de l'image (fond bleu fonce) }
Procedure PicText(Hps, Hh, X, Y : LongInt; S : String; Fg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Hh - Y - CHH; Rc[2] := X + Length(S) * CHW; Rc[3] := Hh - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, CLR_DARKBLUE, 0);
End;

{ image de la boite A propos : un croissant de lune (Oberon est une lune
  d'Uranus) et quelques etoiles sur un panneau bleu, le nom du langage, et
  une feuille de source coloree }
Procedure DrawPic(Hps, X, Y, Hh : LongInt);
Var K, Yy, C, Dy, A, B, R, R2, Cx, Cy, Sx, Sy, X1, X2 : LongInt;
Begin
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + PIC_H, CLR_DARKBLUE);
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + 2, CLR_BLUE);
  ABox(Hps, Hh, X, Y, X + 2, Y + PIC_H, CLR_BLUE);
  { croissant : disque jaune de rayon R moins le disque d'ombre (rayon R2,
    centre (Sx, Sy)), une rangee de points a la fois }
  R := 22; Cx := X + 34; Cy := Y + 32;
  R2 := 19; Sx := Cx + 11; Sy := Cy - 5;
  For Dy := -R To R Do
  Begin
    A := ISqrt(R * R - Dy * Dy);
    X1 := Cx - A; X2 := Cx + A;
    If Abs(Cy + Dy - Sy) <= R2 Then
    Begin
      B := ISqrt(R2 * R2 - (Cy + Dy - Sy) * (Cy + Dy - Sy));
      If Sx - B - 1 < X2 Then
      Begin
        If Sx + B + 1 <= X2 Then ABox(Hps, Hh, Sx + B + 1, Cy + Dy, X2 + 1, Cy + Dy + 1, CLR_YELLOW);
        X2 := Sx - B - 1;
      End;
    End;
    If X2 >= X1 Then ABox(Hps, Hh, X1, Cy + Dy, X2 + 1, Cy + Dy + 1, CLR_YELLOW);
  End;
  { etoiles }
  ABox(Hps, Hh, X + 70, Y + 14, X + 72, Y + 16, CLR_WHITE);
  ABox(Hps, Hh, X + 124, Y + 10, X + 126, Y + 12, CLR_WHITE);
  ABox(Hps, Hh, X + 104, Y + 40, X + 106, Y + 42, CLR_WHITE);
  ABox(Hps, Hh, X + 12, Y + 60, X + 14, Y + 62, CLR_WHITE);
  ABox(Hps, Hh, X + 132, Y + 54, X + 134, Y + 56, CLR_WHITE);
  PicText(Hps, Hh, X + 70, Y + 22, 'Oberon', CLR_YELLOW);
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
    If K Mod 3 = 1 Then ABox(Hps, Hh, X + 85 + (K * 7) Mod 30, Yy, X + 88 + (K * 7) Mod 30, Yy + 4, CLR_RED);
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
{ Boite Compilation (non modale) : progression lue dans ZOBC.PRG      }
{ ==================================================================== }

Function StepName(St : LongInt) : String;
Begin
  Case St Of
    0 : StepName := Acc('D^emarrage d''OBERONC');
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
        If CompKilled Then InfoLine(Hps, Hh, Y, Acc('^Etape :'), Acc('Arr^xt d''OBERONC...'))
        Else InfoLine(Hps, Hh, Y, Acc('^Etape :'), StepName(St));
        Y := Y + 20;
        If Tot > 0 Then InfoLine(Hps, Hh, Y, 'Ligne :', NStr(Ln) + ' / ' + NStr(Tot))
        Else InfoLine(Hps, Hh, Y, 'Ligne :', NStr(Ln));
        Y := Y + 20;
        InfoLine(Hps, Hh, Y, 'Erreurs :', IStr(Er) + '    Avertissements : ' + IStr(Wr)); Y := Y + 20;
        T := KTicks - CompT0;
        InfoLine(Hps, Hh, Y, Acc('Dur^ee :'), SecStr(T)); Y := Y + 26;
        { barre de progression (pourcentage global d'OBERONC) }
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
    { Annuler, Echap ou fermeture : arreter OBERONC ; sinon la boite se ferme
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
    Dummy := WinSetWindowText(CompFr, Z(KindName(RunKind) + ' (OBERONC)'));
    Dummy := WinInvalidateRect(CompCl, 0, 0);
    Exit;
  End;
  If CompFr <> 0 Then Dummy := WinDestroyWindow(CompFr);
  CompFr := OpenBox('OBCOMP', KindName(RunKind) + ' (OBERONC)', 440, 262, CompCl);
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
          S := FindObc;
          If S = '' Then S := Acc('OBERONC.EXE introuvable');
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
        DlgText(Hps, Hh, X, 72, 'Oberon pour OS2-Zero (OBERONC).', CLR_BLACK);
        DlgText(Hps, Hh, X, 96, 'Oberon, Oberon-2, Oberon-07 :', CLR_DARKRED);
        DlgText(Hps, Hh, X, 114, 'OS/2 (LX), Windows (PE), DOS (MZ).', CLR_DARKRED);
        DlgText(Hps, Hh, X, 132, Acc('Aide : langage et modules int^egr^es.'), CLR_DARKRED);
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
  InfoFr := OpenBox('OBINFO', 'Information', 500, 360, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

Procedure ShowAbout;
Var Cl : LongInt;
Begin
  If AboutFr <> 0 Then Dummy := WinDestroyWindow(AboutFr);
  AboutFr := OpenBox('OBABOUT', Acc('A propos d''') + PRODUCT, 470, 254, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

{ ==================================================================== }
{ Modeles, aide et reference du langage                                 }
{ ==================================================================== }
{ TplText : une ligne '@' + nom commence un modele ; HlpText : une ligne
  '@' + nom commence une section de l'aide (accents : notation de Acc) }

Const
  TPL_LINES = 242;
  TplText : Array[1..TPL_LINES] Of String[90] = (
    '@~Programme (module principal)',
    '(* Programme Oberon : affiche un message *)',
    'MODULE Bonjour;',
    '',
    'IMPORT Out;',
    '',
    'BEGIN',
    '  Out.String("Bonjour, OS2-Zero !"); Out.Ln',
    'END Bonjour.',
    '@Module de ~biblioth^gque (exportations)',
    '(* Module de bibliotheque : une pile d''entiers (fichier PILES.OBN).',
    '   "*" exporte un nom, "-" l''exporte en lecture seule. *)',
    'MODULE Piles;',
    '',
    'CONST',
    '  Capacite* = 100;',
    '',
    'TYPE',
    '  Pile* = RECORD',
    '    elements: ARRAY Capacite OF INTEGER;',
    '    taille-: INTEGER',
    '  END;',
    '',
    'PROCEDURE Vider*(VAR p: Pile);',
    'BEGIN',
    '  p.taille := 0',
    'END Vider;',
    '',
    'PROCEDURE Empiler*(VAR p: Pile; x: INTEGER);',
    'BEGIN',
    '  ASSERT(p.taille < Capacite);',
    '  p.elements[p.taille] := x; INC(p.taille)',
    'END Empiler;',
    '',
    'PROCEDURE Depiler*(VAR p: Pile): INTEGER;',
    'BEGIN',
    '  ASSERT(p.taille > 0);',
    '  DEC(p.taille);',
    '  RETURN p.elements[p.taille]',
    'END Depiler;',
    '',
    'PROCEDURE EstVide*(VAR p: Pile): BOOLEAN;',
    'BEGIN',
    '  RETURN p.taille = 0',
    'END EstVide;',
    '',
    'END Piles.',
    '@~Extension de type (Oberon-2)',
    '(* Extension de type et procedures liees au type (Oberon-2) *)',
    'MODULE Figures;',
    '',
    'IMPORT Out;',
    '',
    'TYPE',
    '  Figure = POINTER TO FigureDesc;',
    '  FigureDesc = RECORD',
    '    x, y: INTEGER',
    '  END;',
    '  Rect = POINTER TO RectDesc;',
    '  RectDesc = RECORD (FigureDesc)',
    '    l, h: INTEGER',
    '  END;',
    '  Cercle = POINTER TO CercleDesc;',
    '  CercleDesc = RECORD (FigureDesc)',
    '    r: INTEGER',
    '  END;',
    '',
    'PROCEDURE (f: Figure) Aire(): INTEGER;',
    'BEGIN',
    '  RETURN 0',
    'END Aire;',
    '',
    'PROCEDURE (f: Rect) Aire(): INTEGER;',
    'BEGIN',
    '  RETURN f.l * f.h',
    'END Aire;',
    '',
    'PROCEDURE (f: Cercle) Aire(): INTEGER;',
    'BEGIN',
    '  RETURN 314 * f.r * f.r DIV 100',
    'END Aire;',
    '',
    'PROCEDURE Decrire(f: Figure);',
    'BEGIN',
    '  IF f IS Rect THEN Out.String("rectangle")',
    '  ELSIF f IS Cercle THEN Out.String("cercle")',
    '  ELSE Out.String("figure")',
    '  END;',
    '  Out.String(" : aire "); Out.Int(f.Aire(), 0); Out.Ln',
    'END Decrire;',
    '',
    'VAR',
    '  r: Rect; c: Cercle;',
    '',
    'BEGIN',
    '  NEW(r); r.l := 4; r.h := 3;',
    '  NEW(c); c.r := 10;',
    '  Decrire(r); Decrire(c)',
    'END Figures.',
    '@Programme ~interactif (In)',
    '(* Lit des nombres au clavier et affiche leur somme *)',
    'MODULE Somme;',
    '',
    'IMPORT In, Out;',
    '',
    'VAR',
    '  n, total, compte: INTEGER;',
    '',
    'BEGIN',
    '  Out.String("Entrez des nombres (0 pour finir) :"); Out.Ln;',
    '  total := 0; compte := 0;',
    '  In.Open;',
    '  LOOP',
    '    In.Int(n);',
    '    IF ~In.Done OR (n = 0) THEN EXIT END;',
    '    total := total + n; INC(compte)',
    '  END;',
    '  Out.String("Somme de "); Out.Int(compte, 0);',
    '  Out.String(" nombre(s) : "); Out.Int(total, 0); Out.Ln',
    'END Somme.',
    '@~Fichiers (Files)',
    '(* Ecrit puis relit un fichier texte avec le module Files *)',
    'MODULE Fichier;',
    '',
    'IMPORT Files, Out;',
    '',
    'VAR',
    '  f: Files.File;',
    '  r: Files.Rider;',
    '  ch: CHAR;',
    '  i: INTEGER;',
    '',
    'BEGIN',
    '  f := Files.New("ESSAI.TXT");',
    '  Files.Set(r, f, 0);',
    '  FOR i := 1 TO 5 DO',
    '    Files.Write(r, CHR(ORD("0") + i)); Files.Write(r, 0DX); Files.Write(r, 0AX)',
    '  END;',
    '  Files.Register(f);',
    '  f := Files.Old("ESSAI.TXT");',
    '  IF f # NIL THEN',
    '    Files.Set(r, f, 0);',
    '    Files.Read(r, ch);',
    '    WHILE ~r.eof DO',
    '      Out.Char(ch); Files.Read(r, ch)',
    '    END;',
    '    Files.Close(f)',
    '  ELSE',
    '    Out.String("ESSAI.TXT introuvable"); Out.Ln',
    '  END',
    'END Fichier.',
    '@~Math^ematiques (Math)',
    '(* Table de racines carrees et de sinus (module Math) *)',
    'MODULE Table;',
    '',
    'IMPORT Math, Out;',
    '',
    'VAR',
    '  i: INTEGER;',
    '  x: REAL;',
    '',
    'BEGIN',
    '  Out.String("  x        sqrt(x)         sin(x)"); Out.Ln;',
    '  x := 0.0;',
    '  FOR i := 0 TO 10 DO',
    '    Out.Int(i, 3);',
    '    Out.Real(Math.sqrt(x), 15);',
    '    Out.Real(Math.sin(x), 15); Out.Ln;',
    '    x := x + 1.0',
    '  END',
    'END Table.',
    '@~Liste cha^in^ee (POINTER, NEW)',
    '(* Liste chainee d''entiers : NEW, POINTER TO RECORD, NIL *)',
    'MODULE Liste;',
    '',
    'IMPORT Out;',
    '',
    'TYPE',
    '  Noeud = POINTER TO NoeudDesc;',
    '  NoeudDesc = RECORD',
    '    valeur: INTEGER;',
    '    suivant: Noeud',
    '  END;',
    '',
    'VAR',
    '  tete, p: Noeud;',
    '  i: INTEGER;',
    '',
    'PROCEDURE Ajouter(v: INTEGER);',
    '  VAR n: Noeud;',
    'BEGIN',
    '  NEW(n); n.valeur := v; n.suivant := tete; tete := n',
    'END Ajouter;',
    '',
    'BEGIN',
    '  tete := NIL;',
    '  FOR i := 1 TO 10 DO Ajouter(i * i) END;',
    '  p := tete;',
    '  WHILE p # NIL DO',
    '    Out.Int(p.valeur, 5); p := p.suivant',
    '  END;',
    '  Out.Ln',
    'END Liste.',
    '@~Nombres premiers (FOR, CASE, ASSERT)',
    '(* Nombres premiers : FOR ... BY, CASE, ASSERT, procedure-fonction *)',
    'MODULE Premiers;',
    '',
    'IMPORT Out;',
    '',
    'CONST',
    '  Max = 100;',
    '',
    'VAR',
    '  i, n: INTEGER;',
    '',
    'PROCEDURE EstPremier(n: INTEGER): BOOLEAN;',
    '  VAR d: INTEGER; ok: BOOLEAN;',
    'BEGIN',
    '  ok := n >= 2; d := 2;',
    '  WHILE ok & (d * d <= n) DO',
    '    IF n MOD d = 0 THEN ok := FALSE END;',
    '    INC(d)',
    '  END;',
    '  RETURN ok',
    'END EstPremier;',
    '',
    'BEGIN',
    '  n := 0;',
    '  FOR i := 2 TO Max DO',
    '    IF EstPremier(i) THEN Out.Int(i, 4); INC(n) END',
    '  END;',
    '  Out.Ln;',
    '  ASSERT(n = 25);',
    '  FOR i := 10 TO 1 BY -3 DO Out.Int(i, 3) END;',
    '  Out.Ln;',
    '  CASE n MOD 3 OF',
    '    0: Out.String("multiple de 3")',
    '  | 1: Out.String("reste 1")',
    '  | 2: Out.String("reste 2")',
    '  END;',
    '  Out.Ln',
    'END Premiers.');

Const
  HLP_LINES = 300;
  HlpText : Array[1..HLP_LINES] Of String[90] = (
    '@AIDE',
    'Oberon Developer - aide',
    '=======================',
    '',
    'L''environnement compile vos modules Oberon (Oberon, Oberon-2, Oberon-07)',
    'avec le compilateur OBERONC (OBERONC.EXE, cherch^e ^a c^ot^e d''OBERDEV.EXE,',
    'dans C:\ puis dans le PATH) et ex^ecute le programme produit. Il',
    'n''appelle aucun autre programme pour compiler.',
    '',
    'Fen^xtres (MDI)',
    '  Plusieurs sources ouverts ^a la fois, chacun dans sa fen^xtre (barre de',
    '  titre : fermer ^a gauche, agrandir ^a droite ; coin bas droit : taille).',
    '  Fen^xtre, Cascade / Mosa^tque / Suivante (F6) / Liste (Alt+0).',
    '  La fen^xtre Messages re^coit les diagnostics d''OBERONC : double clic ou',
    '  Entr^ee sur une ligne -> le fichier s''ouvre ^a la ligne et ^a la colonne.',
    '  Erreurs en rouge, avertissements en brun ; F8 / Maj+F8 : suivant.',
    '',
    'Fichiers Oberon',
    '  .OBN (extension principale), .OB et .OBR ; un .MOD peut aussi',
    '  s''ouvrir. L''Oberon n''a pas de fichier de d^efinition : un module',
    '  exporte ses noms par une marque (Nom* exporte, Nom- en lecture seule)',
    '  et OBERONC cherche le source d''un module import^e (Nom.OBN, .OB, .MOD,',
    '  .OBR) dans le r^epertoire du programme puis dans les r^epertoires /I:.',
    '  F12 (Recherche, Module import^e / d^eclaration) ouvre le module dont le',
    '  nom est sous le curseur (IMPORT ou nom qualifi^e Liste.Ajouter) et va ^a',
    '  la d^eclaration. Ctrl+L : liste des proc^edures du fichier.',
    '',
    'Compilation (menu Compiler)',
    '  F9 compile le module principal : celui du projet, sinon le fichier',
    '  actif si aucun autre source ouvert ne l''importe, sinon le dernier',
    '  module principal ouvert (le fichier actif est alors un module qu''il',
    '  importe). Maj+F9 v^erifie la syntaxe (/SYNTAX). Compiler tout appelle',
    '  OBERONC pour chaque fichier : modules de biblioth^gque v^erifi^es, puis',
    '  modules principaux compil^es. Les fichiers modifi^es sont enregistr^es',
    '  avant. OBERONC travaille en arri^gre-plan : la bo^ite Compilation montre',
    '  l''^etape, la ligne et la progression ; la souris et le bureau restent',
    '  libres. Annuler (ou ^Echap) arr^xte OBERONC.',
    '',
    'Cible (menu Projet, Cible)',
    '  OS/2 (LX), Windows (PE Win32) ou DOS (MZ 8086) : la cible coch^ee est',
    '  donn^ee ^a OBERONC (/T:OS2, /T:WIN, /T:DOS) ; les trois s''ex^ecutent sous',
    '  OS2-Zero (un programme DOS dans la machine virtuelle DOS).',
    '',
    'Ex^ecution (menu Ex^ecuter)',
    '  Ctrl+F9 ex^ecute le programme (compil^e d''abord si un source a chang^e)',
    '  dans une session OS/2 en fen^xtre ; Param^gtres d''ex^ecution, Pause apr^gs',
    '  l''ex^ecution.',
    '',
    'Projet',
    '  Un projet .OBP r^eunit plusieurs modules, la cible, l''ex^ecutable et le',
    '  module principal (Projet, Fichier actif = principal).',
    '  Options du compilateur : cible, r^epertoires des modules (/I:), nom de',
    '  l''ex^ecutable (/O:), limite d''erreurs, sans avertissements (/NOWARN),',
    '  sans contr^oles ^a l''ex^ecution (/NOCHECKS), pile (/STACK:), chemin de',
    '  OBERONC.EXE.',
    '',
    '^Edition',
    '  Ctrl+Z annuler, Ctrl+Y r^etablir (plusieurs niveaux), Ctrl+X/C/V',
    '  presse-papiers, Ctrl+A tout s^electionner, Ctrl+K commenter : (* ...',
    '  *), Ctrl+U d^ecommenter, Tab / Maj+Tab indenter / d^esindenter la',
    '  s^election, Ins : insertion / refrappe. Les tabulations deviennent 2',
    '  espaces. Retrait automatique : Entr^ee apr^gs une ligne qui ouvre un',
    '  bloc (THEN, DO, OF, ELSE, BEGIN, LOOP, REPEAT, RECORD, ou VAR, CONST,',
    '  TYPE, IMPORT seuls) ajoute un niveau ; une ligne END, ELSE, ELSIF,',
    '  UNTIL revient d''un niveau ; BEGIN, VAR, CONST, TYPE et PROCEDURE',
    '  reviennent au retrait de leur en-t^xte. Outils, Mots r^eserv^es en',
    '  MAJUSCULES : l''Oberon distingue la casse ; begin, end, integer...',
    '  (texte venu du Pascal) deviennent BEGIN, END, INTEGER. Les',
    '  commentaires (* ... *) s''imbriquent et la coloration suit.',
    '',
    'Coloration',
    '  Mots r^eserv^es en bleu fonc^e, identificateurs pr^ed^efinis et modules',
    '  int^egr^es (avec le nom qualifi^e : Out.String) en cyan fonc^e, cha^ines en',
    '  brun rouge, nombres (0FFH, 41X, 1.5E3) en rose, commentaires en vert,',
    '  marques d''exportation (* et -) en rouge.',
    '',
    'Recherche',
    '  Ctrl+F rechercher, F3 suivant, Ctrl+H remplacer, Ctrl+G aller ^a la',
    '  ligne, Ctrl+B parenth^gse, crochet ou accolade correspondant, F12',
    '  module import^e ou d^eclaration, Ctrl+L liste des proc^edures.',
    '',
    'Fichiers',
    '  Ctrl+N nouveau, Fichier, Nouveau ^a partir d''un mod^gle (programme,',
    '  module de biblioth^gque, extension de type, In, Files, Math, liste',
    '  cha^in^ee...), Fichier, Exemples (C:\OBERON), Ctrl+O ouvrir, F2',
    '  enregistrer, Alt+F3 fermer, fichiers r^ecents dans le menu Fichier,',
    '  Alt+X quitter. Les r^eglages sont gard^es dans OBERDEV.INI.',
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
    '',
    'Explorateur (Fichier, Ouvrir un dossier)',
    '  L''arbre du dossier est dans la fen^xtre Explorateur, ^a gauche (sans .git ;',
    '  dossiers d''abord ; ic^one OB : sources .Mod, .obn, .ob, .obr et projets',
    '  .OBP). Double-clic ou Entr^ee : ouvrir le fichier (.OBP : le projet), ou',
    '  d^eplier ou replier le dossier (fl^gches droite et gauche aussi). Le dossier',
    '  devient le r^epertoire de travail et va dans Fichier, Dossiers r^ecents.',
    '  Fermer le dossier, ou la case de fermeture de la fen^xtre Explorateur, le',
    '  referme.',
    '',
    'T^el^echarger un projet',
    '  Fichier, T^el^echarger un projet ouvre la bo^ite T^el^echarger des projets :',
    '  les d^ep^ots Git ^a t^el^echarger, avec leur adresse et leur dossier de',
    '  destination. corail-DarkOliveGreen (d^ep^ot de l''auteur) y est d^ej^a :',
    '  C:\SOURCE\corail-DarkOliveGreen.',
    '  - T^el^echarger : GIT.EXE clone adresse dossier, sans bloquer le bureau ;',
    '  un d^ep^ot d^ej^a t^el^echarg^e est mis ^a jour (git pull). La sortie de git',
    '  va dans la fen^xtre Messages, puis le dossier s''ouvre dans l''explorateur.',
    '  - Ajouter..., Modifier... : nom, adresse du d^ep^ot Git et dossier de',
    '  destination (par d^efaut C:\SOURCE\nom).',
    '  - Supprimer : retire le projet de la liste, sans effacer de fichier.',
    '  La liste est gard^ee dans OBERDEV.INI. Derri^gre un proxy : SET',
    '  HTTPS_PROXY=http://h^ote:port dans CONFIG.SYS.',
    '',
    'Aide',
    '  Langage Oberon : r^esum^e de la syntaxe (Oberon, Oberon-2, Oberon-07).',
    '  Modules int^egr^es : In, Out, Files, Math, Strings... Proc^edures',
    '  pr^ed^efinies. Options du compilateur OBERONC. Ctrl+F cherche dans ces',
    '  fen^xtres.',
    '@LANG',
    'Le langage Oberon (r^esum^e)',
    '============================',
    '',
    'Modules',
    '  Un programme est un module ; son corps (BEGIN ... END) s''ex^ecute :',
    '    MODULE Bonjour;',
    '    IMPORT Out;                   (* modules utilis^es *)',
    '    VAR i: INTEGER;               (* d^eclarations *)',
    '    BEGIN',
    '      Out.String("Bonjour"); Out.Ln   (* instructions *)',
    '    END Bonjour.',
    '  Un module import^e s''utilise par des noms qualifi^es (Out.Int (x, 0)) ;',
    '  IMPORT X := Liste; donne un alias (Oberon-2). Un nom est export^e par',
    '  une marque : Nom* (exporte), Nom- (lecture seule, variables et',
    '  champs). Pas de fichier de d^efinition : le compilateur lit le source',
    '  du module. L''Oberon distingue la casse : les mots r^eserv^es sont en',
    '  MAJUSCULES.',
    '',
    'D^eclarations (dans cet ordre : CONST, TYPE, VAR, puis PROCEDURE)',
    '  CONST N* = 10; Pi = 3.14159; Nom = "texte";',
    '  TYPE Vecteur = ARRAY 10 OF REAL;   Matrice = ARRAY 4, 4 OF INTEGER;',
    '  TYPE Point* = RECORD x*, y*: REAL END;   Lien = POINTER TO Noeud;',
    '  TYPE Point3 = RECORD (Point) z: REAL END;   (* extension de type *)',
    '  TYPE Fonction = PROCEDURE (x: REAL): REAL;',
    '  VAR i, j: INTEGER; c: CHAR; b: BOOLEAN; s: ARRAY 80 OF CHAR; e: SET;',
    '  Les tableaux commencent ^a l''indice 0 (ARRAY 10 : 0 ^a 9).',
    '',
    'Instructions',
    '  IF c THEN ... ELSIF c2 THEN ... ELSE ... END',
    '  CASE x OF 1: ... | 2, 3: ... | 4..9: ... ELSE ... END',
    '  WHILE c DO ... END           REPEAT ... UNTIL c',
    '  FOR i := 1 TO 10 BY 2 DO ... END   (Oberon-2 et Oberon-07)',
    '  LOOP ... IF c THEN EXIT END ... END   (Oberon, Oberon-2)',
    '  WITH v: Rect DO ... END   (garde de type)   RETURN x   x := y',
    '  Oberon-07 : WHILE c DO ... ELSIF c2 DO ... END (OBERONC accepte tout).',
    '',
    'Proc^edures',
    '  PROCEDURE P*(a: INTEGER; VAR b: INTEGER; t: ARRAY OF CHAR);',
    '  PROCEDURE F(x: REAL): REAL;   (proc^edure-fonction : RETURN valeur)',
    '  ARRAY OF T : tableau ouvert (LEN(t) donne sa longueur).',
    '  Proc^edure li^ee au type (Oberon-2) :',
    '    PROCEDURE (f: Figure) Dessiner*;   appel : f.Dessiner',
    '  PROCEDURE ^^ P;   d^eclaration anticip^ee (Oberon-2).',
    '',
    'Types et tests',
    '  x IS T : test de type dynamique ; x(T) : garde de type (conversion',
    '  v^erifi^ee). NEW(p) alloue ; OBERONC n''a pas de ramasse-miettes',
    '  (DISPOSE(p) remet seulement p ^a NIL).',
    '',
    'Expressions et op^erateurs',
    '  + - * / (r^eels) DIV MOD (entiers), = # < <= > >=, & OR ~ (et, ou,',
    '  non), IN (appartenance), + * - / sur les ensembles (union,',
    '  intersection, diff^erence, diff^erence sym^etrique), {1, 3..5} (SET), p^^',
    '  (d^er^ef^erence, facultative devant . et [ ). & et OR ^evaluent en',
    '  court-circuit.',
    '',
    'Lexique',
    '  Commentaires (* ... *), imbriqu^es et sur plusieurs lignes.',
    '  Cha^ines "texte" (et ''texte'' en Oberon-2) ; caract^gre 41X (code',
    '  hexad^ecimal), 0DX (retour chariot).',
    '  Nombres : 100, 0FFH (hexad^ecimal), 3.14, 1.0E-3, 1.5D3 (LONGREAL).',
    '@LIB',
    'Modules int^egr^es ^a OBERONC',
    '==========================',
    '',
    'Ces modules sont fournis par OBERONC lui-m^xme (aucun fichier ^a',
    'installer) ; seuls ceux qu''un programme importe sont compil^es avec lui.',
    'Un nom qualifi^e (Out.String) prend la couleur des modules int^egr^es.',
    '',
    'Out (sortie standard)',
    '  Open, Char(c), String(s), Int(x, n), Hex(x), Bool(b), Set(s),',
    '  Real(x, n), LongReal(x, n), Fixed(x, n, k) (k d^ecimales),',
    '  RealSci(x, n), Ln, Flush. n : largeur minimale (facultatif, 0).',
    'Err (sortie d''erreur) : String, Char, Int, Hex, Real, Ln.',
    'In (entr^ee standard)',
    '  Open, Char(c), Int(i), LongInt(i), Real(x), LongReal(x), String(s),',
    '  Name(s), Line(s) ; Done- : FALSE apr^gs une lecture manqu^ee.',
    'Input (clavier et souris)',
    '  Available() caract^gres en attente, Read(c), Time() ; Mouse(touches,',
    '  x, y), SetMouseLimits(l, h) ; TimeUnit (unit^es de Time par seconde).',
    'Files (fichiers, Oakwood)',
    '  Old(nom), New(nom), Register(f), Close(f), Purge(f), Delete(nom, res),',
    '  Rename(ancien, nouveau, res), Length(f), GetDate(f, t, d) ;',
    '  Set(r, f, pos), Pos(r), Base(r) ; Read/Write(r, x) (octet),',
    '  ReadBytes/WriteBytes(r, x, n), ReadInt/WriteInt (SHORTINT),',
    '  ReadLInt/WriteLInt, ReadReal/WriteReal, ReadLReal/WriteLReal,',
    '  ReadSet/WriteSet, ReadBool/WriteBool, ReadNum/WriteNum,',
    '  ReadString/WriteString ; r.eof fin du fichier, r.res octets non lus.',
    '  Acc^gs direct : Open(nom, mode), Close(h), Read/Write(h, tampon, n),',
    '  Seek(h, pos), Size(h).',
    'Math (REAL) et MathL (LONGREAL)',
    '  sqrt, exp, ln, log(x, base), power(x, y), round, sin, cos, tan,',
    '  arcsin, arccos, arctan, arctan2(y, x), sinh, cosh, tanh, arcsinh,',
    '  arccosh, arctanh, Abs ; constantes pi et e (aussi Pi et E). Math a',
    '  aussi Sqrt, Sin, Cos, Tan, Ln, Exp, ArcTan, Power.',
    'Strings',
    '  Length(s), Insert(source, pos, dest), Append(extra, dest),',
    '  Delete(s, pos, n), Replace(source, pos, dest), Extract(source, pos,',
    '  n, dest), Pos(motif, s, depart) (-1 : absent), Cap(s).',
    'Conv (conversions)',
    '  IntToString(n, s), HexToString(n, s), StringToInt(s, n, ok),',
    '  RealToString(x, s), FixToString(x, k, s), StringToReal(s, x, ok).',
    'Args : Count(), Get(n, s), GetEnv(nom, valeur).',
    'Timer : Time() (ms), Sleep(ms), GetDate(a, m, j), GetTime(h, m, s).',
    'Random : Init(graine), Int(n) (0..n-1), Real() (0..1).',
    'Bit : And, Or, Xor, Not, Shl, Shr, Test, Set, Clear (entiers).',
    'Heap : Alloc(n), Free(a) (bloc de m^emoire brut, adresse enti^gre).',
    'DynLink : Load(nom), GetProc(h, nom), Free(h) (DLL d''OS/2 ou Windows).',
    'Coroutines : Init(), New(entr^ee, param), Switch(h), Delete(h).',
    'SYSTEM (bas niveau, dans le compilateur)',
    '  ADR(v), SIZE(T), VAL(T, x), LSH(x, n), ROT(x, n), GET(a, v), PUT(a,',
    '  v), MOVE(src, dst, n), BIT(a, n), NEW(p, n) ; extensions SHL, SHR,',
    '  BITAND, BITOR, BITXOR ; types ADDRESS, BYTE, WORD (GETREG et PUTREG',
    '  sont refus^es : pas d''acc^gs aux registres).',
    '',
    'La liste de r^ef^erence est l''en-t^xte d''OBERONC.PAS ; une erreur dans un',
    'module int^egr^e est signal^ee OBLIB(ligne,colonne).',
    '@STD',
    'Identificateurs pr^ed^efinis',
    '==========================',
    '',
    'Types',
    '  BOOLEAN (TRUE, FALSE), CHAR, SHORTINT, INTEGER, LONGINT, REAL,',
    '  LONGREAL, SET (ensemble de 0..31), BYTE (Oberon-07) ; NIL (pointeur',
    '  vide).',
    'Fonctions',
    '  ABS(x), ODD(n), CAP(c) majuscule, ASH(x, n) d^ecalage arithm^etique,',
    '  LEN(t) longueur d''un tableau, MAX(T), MIN(T), SIZE(T), ORD(c), CHR(n),',
    '  ENTIER(x) partie enti^gre (plus grand entier <= x), SHORT(x), LONG(x).',
    '  Oberon-07 : FLOOR(x), FLT(i) entier -> r^eel, LSL(x, n), ASR(x, n),',
    '  ROR(x, n).',
    'Proc^edures',
    '  INC(x), INC(x, n), DEC(x), DEC(x, n), INCL(s, e), EXCL(s, e), NEW(p),',
    '  DISPOSE(p) (remet p ^a NIL),',
    '  COPY(source, dest) (cha^ines), HALT(n), ASSERT(condition),',
    '  PACK(x, n), UNPK(x, n) (Oberon-07).',
    '@OPT',
    'Le compilateur OBERONC',
    '======================',
    '',
    'OBERONC.EXE (OBERONC.PAS ^a la racine du d^ep^ot) compile un module',
    'principal Oberon et les modules qu''il importe en un ex^ecutable natif,',
    'sans autre programme. Les modules de base de l''Oberon sont int^egr^es au',
    'compilateur.',
    '',
    '  OBERONC [options] fichier.obn [autres sources ...]',
    '',
    'Options',
    '  /T:OS2       ex^ecutable OS/2 (LX), par d^efaut',
    '  /T:WIN       ex^ecutable Windows (PE Win32)',
    '  /T:DOS       ex^ecutable MS-DOS (MZ 8086)',
    '  /O:nom.exe   nom de l''ex^ecutable produit',
    '  /I:r^ep1;r^ep2  r^epertoires des modules import^es (.OBN, .OB, .MOD)',
    '  /SYNTAX      v^erification seule, rien n''est produit',
    '  /ERRLIMIT:n  arr^xt apr^gs n erreurs',
    '  /FULLPATHS   chemins complets dans les messages',
    '  /NOLOGO      sans la banni^gre',
    '  /NOWARN      sans les avertissements',
    '  /NOCHECKS    sans contr^oles ^a l''ex^ecution (bornes, gardes de type)',
    '  /STACK:n     taille de la pile (octets)',
    '  /V           messages d^etaill^es        /TIME   dur^ee des ^etapes',
    '  /PRG         progression dans \SHAREMEM\ZOBC.PRG (pour l''EDI)',
    '',
    'Messages',
    '  fichier.obn(ligne,colonne): erreur: message',
    '  fichier.obn(ligne,colonne): avertissement: message',
    '  OBERONC: erreur: message        (sans position)',
    '  OBLIB(ligne,colonne): erreur: message   (biblioth^gque int^egr^ee)',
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
    Wins[W].X := EdLeft;
    Wins[W].W := CW - EdLeft;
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
  DlgLines : Array[0..511] Of LongInt; { liste des procedures : numeros de ligne }
  DlgAux : Array[0..255] Of String[100]; { exemples : chemins }
  DlgNItems : LongInt;
  FirstOpen : Boolean;                 { premier Ouvrir : C:\OBERON }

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
  DlgFr := OpenBox('OBINPUT', Title, 460, 130, Cl);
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
  Else If DlgMode = DM_POPEN Then OpenMask := '*.OBP'
  Else OpenMask := '*.OBN;*.OB;*.OBR;*.MOD';
End;

{ repertoires puis fichiers de DlgDir (.OBN, .OB, .OBR, .MOD, .OBP, .TXT ; projet : .OBP) }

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
  { Ouvrir un dossier : les dossiers seulement }
  If DlgMode = DM_DIR Then
  Begin
    Dummy := WinInvalidateRect(DlgCl, 0, 0);
    Exit;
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
        If E = '.OBP' Then ListAdd(SR.Name);
      End
      Else If DlgMode = DM_PADD Then
      Begin
        If (E = '.OBN') Or (E = '.OB') Or (E = '.OBR') Or (E = '.MOD') Then ListAdd(SR.Name);
      End
      Else If (E = '.OBN') Or (E = '.OB') Or (E = '.OBR') Or (E = '.MOD') Or (E = '.OBP') Or (E = '.TXT') Or (E = '.INI') Or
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

{ ==================================================================== }
{ Explorateur de dossier (demande 383, comme Rust Developer)             }
{ ==================================================================== }
{ Fichier, Ouvrir un dossier : l'arbre du dossier (ExpDir) est dans la
  fenetre Explorateur (WK_TREE), rangee a gauche de la zone de travail.
  TrName / TrPath / TrLevel / TrDir / TrOpen : une ligne par element,
  dans l'ordre affiche (ligne 0 : le dossier lui-meme) ; OpenDirs : les
  dossiers deplies (gardes quand l'arbre est relu). }

Function DirIsOpen(P : String) : Boolean;
Var K : LongInt;
Begin
  DirIsOpen := False;
  P := UpStr(P);
  For K := 0 To OpenN - 1 Do
    If UpStr(OpenDirs[K]) = P Then
    Begin
      DirIsOpen := True;
      Exit;
    End;
End;

Procedure SetDirOpen(P : String; On : Boolean);
Var K : LongInt;
Begin
  For K := 0 To OpenN - 1 Do
    If UpStr(OpenDirs[K]) = UpStr(P) Then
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
  puis fichiers, par ordre alphabetique (sans .git ; les noms de plus de
  80 caracteres sont laisses de cote) }
Procedure TreeScan(D : String; Lv : LongInt);
Var SR : SearchRec; Nm : Array[0..149] Of String[80]; Dr : Array[0..149] Of Boolean;
  N, K, J : LongInt; T : String[80]; B : Boolean;
Begin
  If Lv > 8 Then Exit;
  N := 0;
  FindFirst(D + '*.*', AnyFile, SR);
  While (DosError = 0) And (N < 150) Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') And ((SR.Attr And VolumeID) = 0) And (Length(SR.Name) <= 80) Then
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
    TrName[TrN] := Copy(Nm[K], 1, 60);
    TrPath[TrN] := D + Nm[K];
    TrLevel[TrN] := Lv;
    TrDir[TrN] := Dr[K];
    TrOpen[TrN] := Dr[K] And DirIsOpen(D + Nm[K]);
    Inc(TrN);
    If TrOpen[TrN - 1] Then TreeScan(D + Nm[K] + '\', Lv + 1);
  End;
End;

{ nom du dossier D tel qu'il est ecrit sur le disque (FullPath met les
  chemins en majuscules ; HPFS garde la casse : corail-DarkOliveGreen) }
Function RealName(D : String) : String;
Var SR : SearchRec;
Begin
  D := NoSlash(D);
  RealName := NameOf(D);
  If Length(D) <= 3 Then
  Begin
    RealName := D;
    Exit;
  End;
  FindFirst(D, Directory, SR);
  If (DosError = 0) And (SR.Name <> '') Then RealName := SR.Name;
End;

{ relire l'arbre (la ligne choisie reste sur le meme element) }
Procedure TreeBuild;
Var Sel : String; K : LongInt;
Begin
  Sel := '';
  If (TrSel >= 0) And (TrSel < TrN) Then Sel := UpStr(TrPath[TrSel]);
  TrN := 0;
  If ExpDir = '' Then Exit;
  TrName[0] := Copy(RealName(ExpDir), 1, 60);
  TrPath[0] := NoSlash(ExpDir);
  TrLevel[0] := 0; TrDir[0] := True; TrOpen[0] := True;
  TrN := 1;
  TreeScan(ExpDir, 1);
  TrSel := 0;
  If Sel <> '' Then
    For K := 0 To TrN - 1 Do
      If UpStr(TrPath[K]) = Sel Then TrSel := K;
End;

{ faire voir la ligne choisie de l'explorateur }
Procedure TreeScroll;
Begin
  If (TreeWin < 0) Or Not Wins[TreeWin].Used Then Exit;
  If TrSel < Wins[TreeWin].TopL Then Wins[TreeWin].TopL := TrSel;
  If TrSel >= Wins[TreeWin].TopL + Rows(TreeWin) Then Wins[TreeWin].TopL := TrSel - Rows(TreeWin) + 1;
  If Wins[TreeWin].TopL < 0 Then Wins[TreeWin].TopL := 0;
End;

{ ranger l'explorateur a gauche ; les fenetres qui le chevauchent passent
  a sa droite (Messages : toute la largeur qui reste) }
Procedure DockTree;
Var K, L : LongInt;
Begin
  If (TreeWin < 0) Or Not Wins[TreeWin].Used Then Exit;
  Wins[TreeWin].Max := False;
  Wins[TreeWin].X := 0; Wins[TreeWin].Y := 0;
  Wins[TreeWin].W := TreeWidth; Wins[TreeWin].H := AreaH;
  L := EdLeft;
  If L = 0 Then Exit;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (K <> TreeWin) And Not Wins[K].Max And (Wins[K].X < L) Then
    Begin
      If K = MsgWin Then
      Begin
        Wins[K].X := L; Wins[K].W := CW - L;
      End
      Else
      Begin
        { decalee de la largeur de l'explorateur : la cascade (PlaceNew)
          reste alignee }
        Wins[K].X := Wins[K].X + L;
        Wins[K].W := MaxI(160, Wins[K].W - L);
        If Wins[K].X + Wins[K].W > CW Then Wins[K].W := MaxI(160, CW - Wins[K].X);
      End;
    End;
End;

Procedure BuildPRecentMenu; Forward;
Procedure MenuStates; Forward;

{ Fichier, Dossiers recents : le dossier D (avec \ final) en tete }
Procedure AddPRecent(D : String);
Var K, J : LongInt;
Begin
  If D = '' Then Exit;
  J := MAXPREC;
  For K := 1 To MAXPREC Do
    If UpStr(PRecent[K]) = UpStr(D) Then J := K;
  For K := J DownTo 2 Do PRecent[K] := PRecent[K - 1];
  PRecent[1] := D;
  BuildPRecentMenu;
End;

{ ouvrir le dossier D dans l'explorateur ; il devient le repertoire de
  travail (repertoire courant et celui des boites Ouvrir) }
Function ExpOpen(D : String) : Boolean;
Var K, N : LongInt; Fresh : Boolean;
Begin
  ExpOpen := False;
  D := Trim(D);
  If D = '' Then Exit;
  D := FullPath(D);
  If D[Length(D)] <> '\' Then D := D + '\';
  If (Length(D) > 3) And Not IsDir(Copy(D, 1, Length(D) - 1)) Then
  Begin
    ShowMsg(Acc('Dossier introuvable : ') + D, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If UpStr(D) <> UpStr(ExpDir) Then OpenN := 0;
  ExpDir := D;
  DlgDir := D;
  GoDir(D);
  TrSel := 0;
  TreeBuild;
  ExpOpen := True;
  If TestMode Then Exit;
  Fresh := (TreeWin < 0) Or Not Wins[TreeWin].Used;
  If Fresh Then
  Begin
    TreeWin := NewWin(WK_TREE);
    If TreeWin < 0 Then Exit;
  End;
  Wins[TreeWin].TopL := 0; Wins[TreeWin].LeftC := 0;
  DockTree;
  Activate(TreeWin);
  UpdateWinMenu;
  AddPRecent(D);
  N := 0;
  For K := 0 To TrN - 1 Do
    If Not TrDir[K] And IsObFile(TrPath[K]) Then Inc(N);
  StatusMsg := TrName[0] + ' : ' + IStr(N) + ' source(s) Oberon';
  { Fichier, Fermer le dossier devient permis }
  MenuStates;
  Redraw;
End;

{ Fichier, Fermer le dossier (explorateur) }
Procedure ExpClose;
Begin
  If (TreeWin >= 0) And Wins[TreeWin].Used Then CloseWinNow(TreeWin)
  Else
  Begin
    ExpDir := '';
    TrN := 0; TrSel := 0; OpenN := 0;
  End;
  GoDir(WorkDir);
  StatusMsg := Acc('Dossier ferm^e.');
  If Not TestMode Then MenuStates;
  Redraw;
End;

Procedure OpenAny(N : String); Forward;

{ ouvrir l'element I de l'explorateur : fichier -> editeur (.OBP : le
  projet), dossier -> le deplier ou le replier }
Procedure TreeOpenItem(I : LongInt);
Begin
  If (I < 0) Or (I >= TrN) Then Exit;
  TrSel := I;
  If TrDir[I] Then
  Begin
    If I = 0 Then Exit;
    SetDirOpen(TrPath[I], Not TrOpen[I]);
    TreeBuild;
    TreeScroll;
    Redraw;
  End
  Else OpenAny(TrPath[I]);
End;

{ touches de la fenetre Explorateur }
Function KeyTreeWin(Fl, Vk : LongInt) : Boolean;
Var K : LongInt;
Begin
  KeyTreeWin := True;
  If (Fl And KC_VIRTUALKEY) = 0 Then
  Begin
    KeyTreeWin := False;
    Exit;
  End;
  Case Vk Of
    VK_UP : If TrSel > 0 Then Dec(TrSel);
    VK_DOWN : If TrSel < TrN - 1 Then Inc(TrSel);
    VK_HOME : TrSel := 0;
    VK_END : TrSel := MaxI(0, TrN - 1);
    VK_PAGEUP : TrSel := MaxI(0, TrSel - Rows(TreeWin) + 1);
    VK_PAGEDOWN : TrSel := MaxI(0, MinI(TrN - 1, TrSel + Rows(TreeWin) - 1));
    VK_ENTER, VK_NEWLINE :
      Begin
        TreeOpenItem(TrSel);
        Exit;
      End;
    VK_RIGHT :
      If (TrSel > 0) And (TrSel < TrN) And TrDir[TrSel] And Not TrOpen[TrSel] Then
      Begin
        TreeOpenItem(TrSel);
        Exit;
      End;
    VK_LEFT :
      If (TrSel > 0) And (TrSel < TrN) Then
      Begin
        If TrDir[TrSel] And TrOpen[TrSel] Then
        Begin
          TreeOpenItem(TrSel);
          Exit;
        End;
        { sinon : le dossier parent }
        K := TrSel - 1;
        While (K > 0) And (TrLevel[K] >= TrLevel[TrSel]) Do Dec(K);
        TrSel := K;
      End;
  Else
    Begin
      KeyTreeWin := False;
      Exit;
    End;
  End;
  If (TrSel >= 0) And (TrSel < TrN) Then StatusMsg := TrPath[TrSel];
  TreeScroll;
  Redraw;
End;

Function ExamplesDir : String; Forward;

Procedure OpenFileDlg(Mode : LongInt);

Var Cl : LongInt;
Begin
  CloseDlg;
  DlgMode := Mode;
  { premiere ouverture : le dossier de l'explorateur, sinon C:\OBERON
    (exemples) s'il existe, sinon C:\ }
  If (FirstOpen And (ExpDir = '')) Or (DlgDir = '') Or Not IsDir(DlgDir) Then
  Begin
    If ExpDir <> '' Then DlgDir := ExpDir
    Else DlgDir := ExamplesDir;
    If DlgDir = '' Then DlgDir := 'C:\';
    FirstOpen := False;
  End;
  { Ouvrir un dossier : on part du parent du dossier deja ouvert }
  If (Mode = DM_DIR) And (ExpDir <> '') And (Length(ExpDir) > 3) Then
    DlgDir := DirOf(Copy(ExpDir, 1, Length(ExpDir) - 1));
  Case Mode Of
    DM_DIR : DlgFr := OpenBox('OBOPEN', 'Ouvrir un dossier', 470, 360, Cl);
    DM_POPEN : DlgFr := OpenBox('OBOPEN', 'Ouvrir un projet', 470, 360, Cl);
    DM_PADD : DlgFr := OpenBox('OBOPEN', 'Ajouter un fichier au projet', 470, 360, Cl);
  Else
    DlgFr := OpenBox('OBOPEN', 'Ouvrir un fichier', 470, 360, Cl);
  End;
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
  DlgFr := OpenBox('OBLIST', Acc('Fen^xtres'), 470, 300, Cl);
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
  DlgFr := OpenBox('OBLIST', 'Fichiers du projet ' + NameOf(ProjName), 470, 300, Cl);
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
  { chemin complet tape a la suite du masque (*.OBN;*.OB C:\X\Y.OBN) : la
    derniere unite donnee l'emporte }
  K := Length(S);
  While (K > 2) And (S[K] <> ':') Do Dec(K);
  If K > 2 Then S := Copy(S, K - 1, 255);
  { nom tape devant le masque laisse dans la zone (BONJOUR.OBN*.OBN;*.OB) }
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
  If DlgMode = DM_DIR Then
  Begin
    { Ouvrir un dossier : le dossier tape ou choisi }
    If Not IsDir(P) Then
    Begin
      ShowMsg(Acc('Dossier introuvable : ') + P, 'Ouvrir un dossier', MB_OK Or MB_WARNING);
      Exit;
    End;
    CloseDlg;
    If ExpOpen(P) Then ;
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
    If Not HasExt(P) Then P := P + '.OBN';
    ProjAddFile(FullPath(P));
  End
  Else If K = DM_POPEN Then
  Begin
    If Not HasExt(P) Then P := P + '.OBP';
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
        If Not HasExt(S) Then S := S + '.OBN';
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
    DM_DIR :
      Begin
        { le dossier choisi dans la liste, sinon celui de la zone }
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < DlgNItems) And (DlgItems[I] <> '[..]') And (UpStr(S) = UpStr(DlgDir)) Then
          S := DlgDir + Copy(DlgItems[I], 2, Length(DlgItems[I]) - 2);
        If S = '' Then S := DlgDir;
        OpenChoice(S);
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
    DM_PROCS :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        W := DlgWin;
        CloseDlg;
        If (I >= 0) And (I < DlgNItems) And (W >= 0) And Wins[W].Used Then
        Begin
          Activate(W);
          GotoLineCol(W, DlgLines[I], 1);
          StatusMsg := Copy(DlgItems[I], 7, 255);
          RedrawStatus;
        End;
      End;
    DM_EXAMPLES :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        CloseDlg;
        If (I >= 0) And (I < DlgNItems) And (I <= 255) Then
        Begin
          DlgDir := DirOf(DlgAux[I]);
          FirstOpen := False;
          OpenAny(DlgAux[I]);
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
        If DlgMode = DM_DIR Then Dummy := MkButton(H, ID_DOK, 276, 8, 84, 'Choisir', True)
        Else Dummy := MkButton(H, ID_DOK, 276, 8, 84, 'Ouvrir', True);
        Dummy := MkButton(H, ID_DCANCEL, 368, 8, 84, 'Annuler', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        If DlgMode = DM_DIR Then DlgText(Hps, Rc[3], 8, Rc[3] - 284 - 20, Acc('Dossier ^a ouvrir dans l''explorateur :'), CLR_BLACK)
        Else DlgText(Hps, Rc[3], 8, Rc[3] - 284 - 20, 'Nom du fichier :', CLR_BLACK);
        DlgText(Hps, Rc[3], 8, Rc[3] - 236 - 20, Acc('R^epertoire : ') + DlgDir, CLR_DARKBLUE);
        If DlgMode = DM_DIR Then
          DlgText(Hps, Rc[3], 8, Rc[3] - 30, 'Double-clic : y entrer', CLR_DARKGRAY);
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
  If Repl Then FindFr := OpenBox('OBFIND', 'Remplacer', 470, 196, Cl)
  Else FindFr := OpenBox('OBFIND', 'Rechercher', 470, 196, Cl);
  If FindCl <> 0 Then
  Begin
    Dummy := WinSendMsg(WinWindowFromID(FindCl, ID_FTEXT), EM_SETSEL, Length(FindText) Shl 16, 0);
    Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(FindCl, ID_FTEXT));
  End;
End;

{ ==================================================================== }
{ Fichier, Telecharger un projet : depots Git (GIT.EXE clone / pull)    }
{ ==================================================================== }
{ La boite "Telecharger des projets" (non modale, comme les autres) liste
  des depots Git : nom, adresse du depot, dossier de destination. Le
  projet predefini corail-DarkOliveGreen (depot de l'auteur) va dans
  C:\SOURCE\corail-DarkOliveGreen. (Demande 383 ; meme boite que Rust
  Developer, demande 378, C++ Developer, demande 371, Ruby Developer,
  demande 370, et Python Developer, demande 356.)
  Telecharger lance GIT.EXE en asynchrone (DosExecPgm, EXEC_ASYNCRESULT),
  sa sortie standard dans OBGIT.TXT ; --stderr-to-stdout (option de
  Zero Git) y met aussi les messages d'erreur et interdit toute question
  a la console. La minuterie 9 (GitPoll, 250 ms) demande DosWaitChild
  sans attente : le bureau n'est pas gele. A la fin (GitDone) la sortie
  de git va dans la fenetre Messages ; code 0 et sous-dossier .git cree :
  le dossier est ouvert dans l'explorateur, sinon une boite explique
  l'echec. La liste est gardee dans OBERDEV.INI (GitProjets=, GitnNom=,
  GitnAdresse=, GitnDossier=). }

Const
  GP_ROOT = 'C:\SOURCE\';              { dossier des projets telecharges }
  GP_DEFNAME = 'corail-DarkOliveGreen';
  GP_DEFURL = 'https://github.com/gladir/corail-DarkOliveGreen';
  GIT_OPTS = '--stderr-to-stdout -c color.ui=false';
  ID_GLIST = 70; ID_GDL = 71; ID_GADD = 72; ID_GMOD = 73; ID_GDEL = 74; ID_GCLOSE = 75; ID_GHELP = 76;
  ID_GENAME = 80; ID_GEURL = 81; ID_GEDIR = 82;
  EN_CHANGE = 4;

Var
  GpFr, GpCl, GpLb, GpSel : LongInt;   { boite Telecharger des projets ; GpSel : 1..GpN (0 : aucun) }
  GpState : String;                    { etat du projet choisi (dossier, depot) }
  GeFr, GeCl, GeIdx : LongInt;         { boite Ajouter / Modifier ; GeIdx : 0 = ajouter }
  GeNameAuto, GeDirAuto, GeSetting : Boolean;
  GitDest, GitName, GitUrl, GitOutN, GitMsg : String;   { telechargement en cours }
  GitPull : Boolean;
  GitPid, GitT0, GitLastSec : LongInt;
  GitOutF : File;

{ creer le repertoire D (et ses parents) s'il n'existe pas }
Procedure MakeDirs(D : String);
Var K : LongInt;
Begin
  If (D <> '') And (D[Length(D)] <> '\') Then D := D + '\';
  For K := 4 To Length(D) Do
    If D[K] = '\' Then
    Begin
      {$I-} MkDir(Copy(D, 1, K - 1)); {$I+}
      If IOResult <> 0 Then ;
    End;
End;

Procedure GpDefaults;
Begin
  GpN := 1;
  GpName[1] := GP_DEFNAME;
  GpUrl[1] := GP_DEFURL;
  GpDir[1] := GP_ROOT + GP_DEFNAME;
End;

{ apres la lecture de OBERDEV.INI : sans GitProjets= (liste jamais
  enregistree), le projet predefini ; sinon les projets complets }
Procedure GpFix;
Var K, N : LongInt;
Begin
  If Not GpSeen Then
  Begin
    GpDefaults;
    Exit;
  End;
  N := 0;
  For K := 1 To GpN Do
    If (GpName[K] <> '') And (GpUrl[K] <> '') Then
    Begin
      Inc(N);
      GpName[N] := GpName[K];
      GpUrl[N] := GpUrl[K];
      If GpDir[K] = '' Then GpDir[N] := GP_ROOT + GpName[K] Else GpDir[N] := GpDir[K];
    End;
  GpN := N;
End;

{ la liste a change : elle est enregistree (meme vide : le projet
  predefini ne revient pas) }
Procedure GpSave;
Begin
  GpSeen := True;
  IniSave;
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

{ chemin sans \ final, sans tenir compte de la casse }
Function GpSame(A, B : String) : Boolean;
Begin
  While (Length(A) > 3) And (A[Length(A)] = '\') Do Delete(A, Length(A), 1);
  While (Length(B) > 3) And (B[Length(B)] = '\') Do Delete(B, Length(B), 1);
  GpSame := UpStr(A) = UpStr(B);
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

{ dossier de destination : chemin complet d'un sous-dossier (X:\...),
  sans \ final ; la casse est gardee (git cree le dossier tel quel) }
Function GpDest(D : String) : String;
Begin
  D := Trim(D);
  While (Length(D) > 3) And ((D[Length(D)] = '\') Or (D[Length(D)] = '/')) Do Delete(D, Length(D), 1);
  If (Length(D) <= 3) Or (D[2] <> ':') Or (D[3] <> '\') Or (Pos('"', D) > 0) Or (Pos('*', D) > 0) Or
     (Pos('?', D) > 0) Then D := '';
  GpDest := D;
End;

{ arguments de GIT.EXE : clone adresse dossier, ou -C dossier pull }
Function GitArgs(U, D : String; Pull : Boolean) : String;
Begin
  If Pull Then GitArgs := GIT_OPTS + ' -C ' + QuoteArg(D) + ' pull'
  Else GitArgs := GIT_OPTS + ' clone ' + QuoteArg(U) + ' ' + QuoteArg(D);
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

{ GIT.EXE : a cote de l'EDI, dans C:\, puis dans le PATH ; '' : absent }
Function FindGit : String;
Var P, D : String; K : LongInt;
Begin
  FindGit := '';
  If FileExists(ExeDir + 'GIT.EXE') Then FindGit := ExeDir + 'GIT.EXE'
  Else If FileExists('C:\GIT.EXE') Then FindGit := 'C:\GIT.EXE'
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
      If FileExists(D + 'GIT.EXE') Then
      Begin
        FindGit := UpStr(D) + 'GIT.EXE';
        Exit;
      End;
    End;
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
  If (D = '') Or GpSame(D, GP_ROOT) Then D := GpDefDir(Nm);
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
  Else GeDirAuto := GpSame(GpDir[K], GpDefDir(GpName[K]));
  GeSetting := True;
  If K = 0 Then GeFr := OpenBox('OBGITED', 'Ajouter un projet', 524, 206, Cl)
  Else GeFr := OpenBox('OBGITED', 'Modifier le projet', 524, 206, Cl);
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

{ texte de la rubrique "Telecharger un projet" de l'aide de l'EDI (dans
  @AIDE : son titre, puis les lignes en retrait) ; un tiret commence une
  nouvelle ligne }
Procedure GpHelpText;
Var K : LongInt; S : String; InSec, Para, Dot : Boolean;
Begin
  LClr;
  InSec := False; Para := False; Dot := False;
  For K := 1 To HLP_LINES Do
  Begin
    S := HlpText[K];
    If Not InSec Then
    Begin
      InSec := S = 'T^el^echarger un projet';
      Continue;
    End;
    If (S = '') Or (S[1] <> ' ') Then Break;
    S := Trim(Acc(S));
    If Copy(S, 1, 2) = '- ' Then
    Begin
      If Para Then LAdd(#10);
    End
    { une phrase qui commence une ligne apres un point : nouveau paragraphe }
    Else If Para And Dot And (S[1] >= 'A') And (S[1] <= 'Z') Then LAdd(#10#10)
    Else If Para Then LAdd(' ');
    LAdd(S);
    Dot := S[Length(S)] = '.';
    Para := True;
  End;
End;

{ Aide : la rubrique dans une boite de message }
Procedure GpHelp;
Var J : LongInt;
Begin
  GpHelpText;
  If TestMode Then Exit;
  J := GpFr;
  If J = 0 Then J := Frame;
  Inc(InModal);
  Dummy := WinMessageBox(HWND_DESKTOP, J, LongInt(@LBuf), Z2(Acc('Aide - T^el^echarger des projets')), 0,
                         MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Dec(InModal);
End;

{ lancer GIT.EXE (arguments deja dans ArgBuf) dans le repertoire Dir,
  sortie standard dans OBGIT.TXT ; faux si impossible }
Function GitLaunch(P, Dir : String) : Boolean;
Var R, H : LongInt; Res : Array[0..1] Of LongInt; PL : PLong;
Begin
  GitLaunch := False;
  GitOutN := WorkDir + 'OBGIT.TXT';
  Assign(GitOutF, GitOutN);
  {$I-} Rewrite(GitOutF, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    Dummy := GBox(GpFr, Acc('Impossible de cr^eer ') + GitOutN + '.', Acc('T^el^echarger des projets'), MB_OK Or MB_ERROR);
    Exit;
  End;
  GoDir(Dir);
  PL := @GitOutF;
  H := PL^;
  Dummy := SetStdHandle(-11, H);
  Res[0] := 0; Res[1] := 0;
  GitT0 := KTicks;
  { EXEC_ASYNCRESULT : la fin est lue par DosWaitChild (minuterie 9) }
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(P));
  Dummy := SetStdHandle(-11, 0);
  GoDir(HomeDir);
  If R <> 0 Then
  Begin
    Close(GitOutF);
    If IOResult <> 0 Then ;
    Dummy := GBox(GpFr, Acc('Impossible de lancer ') + P + ' (erreur ' + IStr(R) + ').', Acc('T^el^echarger des projets'),
                  MB_OK Or MB_ERROR);
    Exit;
  End;
  GitPid := Res[0];
  GitBusy := True;
  GitLastSec := -1;
  GitLaunch := True;
  SetWait(True);
  Dummy := WinStartTimer(Hab, Client, 9, 250);
End;

{ Telecharger le projet K : GIT.EXE clone (ou pull) }
Procedure GpDownload(K : LongInt);
Var P, D, A : String; R : LongInt; Pull : Boolean;
Begin
  If (K < 1) Or (K > GpN) Then Exit;
  If GitBusy Then
  Begin
    Dummy := GBox(GpFr, Acc('Un t^el^echargement est d^ej^a en cours : attendez sa fin.'), Acc('T^el^echarger des projets'),
                  MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If CompBusy Then
  Begin
    Dummy := GBox(GpFr, Acc('OBERONC compile : attendez la fin de la compilation.'), Acc('T^el^echarger des projets'),
                  MB_OK Or MB_INFORMATION);
    Exit;
  End;
  P := FindGit;
  If P = '' Then
  Begin
    Dummy := GBox(GpFr, Acc('GIT.EXE (le client git d''OS2-Zero) est introuvable : ni ^a c^ot^e d''OBERDEV.EXE, ni dans ') +
                  Acc('C:\, ni dans le PATH. Le t^el^echargement est impossible.'), Acc('T^el^echarger des projets'),
                  MB_OK Or MB_ERROR);
    Exit;
  End;
  D := GpDest(GpDir[K]);
  If D = '' Then
  Begin
    Dummy := GBox(GpFr, Acc('Dossier de destination incorrect : ') + GpDir[K] + ' (Modifier...).',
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
      If ExpOpen(D) Then ;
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
  MakeDirs(DirOf(D));
  If Not IsDir(NoSlash(DirOf(D))) Then
  Begin
    Dummy := GBox(GpFr, Acc('Impossible de cr^eer le dossier ') + NoSlash(DirOf(D)) + Acc(' (unit^e absente ou en lecture seule).'),
                  Acc('T^el^echarger des projets'), MB_OK Or MB_ERROR);
    Exit;
  End;
  A := GitArgs(GpUrl[K], D, Pull);
  GitDest := D; GitName := GpName[K]; GitUrl := GpUrl[K]; GitPull := Pull; GitMsg := '';
  GpSel := K;
  ArgBegin(P);
  ArgAdd(A);
  If Pull Then R := Ord(GitLaunch(P, D + '\')) Else R := Ord(GitLaunch(P, DirOf(D)));
  If R = 0 Then Exit;
  GpClose;
  { la fenetre Messages suit le telechargement }
  MsgClear;
  MsgAdd('git ' + Copy(A, Length(GIT_OPTS) + 2, 255), MK_INFO, -1, 0, 0);
  If Pull Then MsgAdd(Acc('Mise ^a jour de ') + GitName + ' dans ' + D + '...', MK_INFO, -1, 0, 0)
  Else MsgAdd(Acc('T^el^echargement de ') + GitName + ' (' + GitUrl + ') dans ' + D + '...', MK_INFO, -1, 0, 0);
  ShowMessages;
  If Pull Then StatusMsg := Acc('Mise ^a jour de ') + GitName + ' (git pull)...'
  Else StatusMsg := Acc('T^el^echargement de ') + GitName + ' (git clone)...';
  MenuStates;
  Redraw;
End;

{ fin de GIT.EXE : sa sortie dans la fenetre Messages, puis le dossier
  ouvert dans l'explorateur, ou l'echec explique }
Procedure GitDone(Code : LongInt);
Var Ok : Boolean; S, L : String; T, Kd : LongInt;
Begin
  T := KTicks - GitT0;
  If ROpen(GitOutN) Then
  Begin
    While RLine(S) Do
    Begin
      { GIT.EXE ecrit ses messages en page 850 : lus tels quels }
      S := TrimR(S);
      If S = '' Then Continue;
      L := LowStr(S);
      Kd := MK_INFO;
      If (Copy(L, 1, 6) = 'fatal:') Or (Copy(L, 1, 6) = 'error:') Then
      Begin
        Kd := MK_FAIL;
        If GitMsg = '' Then GitMsg := Copy(S, 1, 200);
      End;
      MsgAdd('  ' + Copy(S, 1, 250), Kd, -1, 0, 0);
    End;
    RClose;
  End;
  Ok := (Code = 0) And IsDir(GitDest + '\.git');
  S := IStr(T Div 1000) + ',' + IStr((T Mod 1000) Div 100) + ' s';
  If Ok Then
  Begin
    If GitPull Then S := Acc('Projet ') + GitName + Acc(' mis ^a jour : ') + GitDest + ' (' + S + ')'
    Else S := Acc('Projet ') + GitName + Acc(' t^el^echarg^e dans ') + GitDest + ' (' + S + ')';
    MsgAdd(S, MK_OK, -1, 0, 0);
    If MsgWin >= 0 Then Wins[MsgWin].TopL := MaxI(0, MsgCount - Rows(MsgWin));
    If ExpOpen(GitDest) Then ;
    StatusMsg := S;
    MenuStates;
    Redraw;
  End
  Else
  Begin
    If GitPull Then S := Acc('La mise ^a jour de ') + GitName + Acc(' a ^echou^e')
    Else S := Acc('Le t^el^echargement de ') + GitName + Acc(' a ^echou^e');
    If Code <> 0 Then S := S + ' (code ' + IStr(Code) + ')';
    MsgAdd(S + '.', MK_FAIL, -1, 0, 0);
    If MsgWin >= 0 Then Wins[MsgWin].TopL := MaxI(0, MsgCount - Rows(MsgWin));
    Redraw;
    LClr;
    LAdd(S + '.');
    If GitMsg <> '' Then
    Begin
      LAdd(#10#10);
      LAdd(GitMsg);
    End;
    LAdd(#10#10);
    LAdd(Acc('V^erifiez l''adresse du d^ep^ot (') + Copy(GitUrl, 1, 120) + Acc(') et l''acc^gs au r^eseau (Outils r^eseau ; ') +
         Acc('derri^gre un proxy : SET HTTPS_PROXY=http://h^ote:port dans CONFIG.SYS).'));
    LAdd(Acc(' Les messages de git sont dans la fen^xtre Messages.'));
    StatusMsg := Acc('T^el^echargement de ') + GitName + Acc(' : ^echec');
    MenuStates;
    If TestMode Then Exit;
    Dummy := LMsgBox(Acc('T^el^echarger des projets'), MB_OK Or MB_ERROR);
  End;
End;

{ minuterie 9 : GIT.EXE a-t-il fini ? (DosWaitChild sans attente) }
Procedure GitPoll;
Var Res : Array[0..1] Of LongInt; Pid, R, Sec : LongInt;
Begin
  If Not GitBusy Then Exit;
  If InModal > 0 Then Exit;
  Res[0] := 0; Res[1] := 0; Pid := 0;
  R := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), GitPid);
  If R = 129 Then
  Begin
    { encore en cours : les secondes dans la barre d'etat }
    Sec := (KTicks - GitT0) Div 1000;
    If Sec <> GitLastSec Then
    Begin
      GitLastSec := Sec;
      If GitPull Then StatusMsg := Acc('Mise ^a jour de ') + GitName + ' (git pull)... ' + IStr(Sec) + ' s'
      Else StatusMsg := Acc('T^el^echargement de ') + GitName + ' (git clone)... ' + IStr(Sec) + ' s';
      RedrawStatus;
    End;
    Exit;
  End;
  Dummy := WinStopTimer(Hab, Client, 9);
  GitBusy := False;
  SetWait(False);
  Close(GitOutF);
  If IOResult <> 0 Then ;
  If R <> 0 Then Res[1] := -1;
  GitDone(Res[1]);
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
        S := Acc('T^el^echarger : GIT.EXE clone (ou pull), sortie dans la fen^xtre Messages');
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
  If (GpSel < 1) Or (GpSel > GpN) Then GpSel := 1;
  If GpN = 0 Then GpSel := 0;
  GpFr := OpenBox('OBGIT', Acc('T^el^echarger des projets'), 592, 376, Cl);
  If GpFr = 0 Then Exit;
  GpFill;
  If GpLb <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, GpLb);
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
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OOBC), Z(''));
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
    S := CtlText(OptCl, ID_OOBC);
    If S <> '' Then ObcFixed := UpStr(FullPath(S)) Else ObcFixed := '';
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
    StatusMsg := 'Options d''OBERONC : /T:' + TargetOpt(Target) + ' /ERRLIMIT:' + IStr(OptErrLim);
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
        Dummy := MkEntry(H, ID_OOBC, 214, 80, 250, ObcFixed);
        Dummy := MkButton(H, ID_DOK, 12, 10, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 102, 10, 84, 'Annuler', False);
        Dummy := MkButton(H, ID_ODEF, 192, 10, 100, Acc('Par d^efaut'), False);
        Dummy := MkButton(H, ID_OHELP, 330, 10, 134, 'Aide d''OBERONC', False);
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
        ID_OHELP : ShowTextWin('Le compilateur OBERONC', 'OPT');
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
  OptFr := OpenBox('OBOPTS', 'Options du compilateur Oberon (OBERONC)', 480, 352, Cl);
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

{ Fichier, Dossiers recents (explorateur) }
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
  { Fichier, Encodage : le source actif }
  W := SrcWin;
  MenuAttr(CM_ENCUTF8, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_UTF8));
  MenuAttr(CM_ENCBOM, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_BOM));
  MenuAttr(CM_ENC850, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_850));
  MenuAttr(CM_REOPENU8, MIA_DISABLED, (W < 0) Or (Wins[W].FileName = '') Or (Wins[W].Caption <> ''));
  MenuAttr(CM_REOPEN850, MIA_DISABLED, (W < 0) Or (Wins[W].FileName = '') Or (Wins[W].Caption <> ''));
  MenuAttr(CM_STOP, MIA_DISABLED, Not CompBusy);
  MenuAttr(CM_DIRCLOSE, MIA_DISABLED, ExpDir = '');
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
  If N > 8 Then N := 8;
  For K := 1 To N Do MItem(MIS_TEXT, 0, CM_TPL0 + K - 1, TplName(K));
  MenuClose(H2, N);
  MItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir...' + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT, 0, CM_EXAMPLES, 'E~xemples...');
  { demande 383 : explorateur de dossier, puis les depots Git a telecharger }
  MItem(MIS_TEXT, 0, CM_OPENDIR, 'Ouvrir un ~dossier...');
  MItem(MIS_TEXT, MIA_DISABLED, CM_DIRCLOSE, 'Fermer ~le dossier');
  MSep;
  MItem(MIS_TEXT, 0, CM_GITDL, Acc('T^el^echarger un ~projet...'));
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
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_PRECMENU, Acc('Dossiers r^e~cents'));
  H2 := MenuOpen;
  MItem(MIS_TEXT, MIA_DISABLED, CM_PRECNONE, '(aucun)');
  MenuClose(H2, 1);
  MSep;
  MItem(MIS_TEXT, 0, CM_EXIT, '~Quitter' + Chr(9) + 'Alt+X');
  MenuClose(H1, 19);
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
  MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter (* *)' + Chr(9) + 'Ctrl+K');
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
  MItem(MIS_TEXT, 0, CM_GOIMPORT, Acc('Module ~import^e / d^eclaration') + Chr(9) + 'F12');
  MItem(MIS_TEXT, 0, CM_PROCS, Acc('~Liste des proc^edures...') + Chr(9) + 'Ctrl+L');
  MenuClose(H1, 9);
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
  MItem(MIS_TEXT, 0, CM_HELP, '~Aide d''Oberon Developer' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Touches');
  MSep;
  MItem(MIS_TEXT, 0, CM_LANG, '~Langage Oberon');
  MItem(MIS_TEXT, 0, CM_LIBS, Acc('~Modules int^egr^es (In, Out, Files...)'));
  MItem(MIS_TEXT, 0, CM_ATTRS, Acc('~Identificateurs pr^ed^efinis'));
  MItem(MIS_TEXT, 0, CM_HELPOPT, '~Compilateur OBERONC (options)');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, 'A ~propos d''Oberon Developer...');
  MenuClose(H1, 9);
  MenuClose(H0, 9);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
  BuildRecentMenu;
  BuildPRecentMenu;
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
  If Wins[W].Kind = WK_TREE Then
  Begin
    If (TrSel >= 0) And (TrSel < TrN) Then A := 0 Else A := MIA_DISABLED;
    MItem(MIS_TEXT, A, CM_TREEOPEN, '~Ouvrir' + Chr(9) + Acc('Entr^ee'));
    MItem(MIS_TEXT, 0, CM_TREEREF, '~Actualiser');
    MSep;
    MItem(MIS_TEXT, 0, CM_OPENDIR, 'Ouvrir un ~dossier...');
    MItem(MIS_TEXT, 0, CM_DIRCLOSE, '~Fermer le dossier');
    N := 5;
  End
  Else If Wins[W].Kind = WK_MSG Then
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
    MItem(MIS_TEXT, 0, CM_GOIMPORT, Acc('Module ~import^e / d^eclaration') + Chr(9) + 'F12');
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
  If Wins[W].Kind = WK_TREE Then
  Begin
    X := X1 + 40;
    Y := MinI(Y2 - 1, MaxI(Y1, Y1 + (TrSel - Wins[W].TopL + 1) * CHH));
  End
  Else If Wins[W].Kind = WK_MSG Then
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
  LAdd(Acc('F9 compiler, Maj+F9 v^erifier la syntaxe, Ctrl+F9 ex^ecuter, ^Echap arr^xter OBERONC, ') +
       Acc('F8 / Maj+F8 erreur suivante / pr^ec^edente. '));
  LAdd(Acc('Ctrl+Z annuler, Ctrl+Y r^etablir, Ctrl+X/C/V presse-papiers, Ctrl+A tout s^electionner, ') +
       Acc('Ctrl+F rechercher, F3 suivant, Ctrl+H remplacer, Ctrl+G aller ^a la ligne. '));
  LAdd(Acc('Ctrl+K commenter (* *), Ctrl+U d^ecommenter, Tab/Maj+Tab indenter, Ctrl+B parenth^gse ou ') +
       Acc('crochet correspondant, F12 module import^e ou d^eclaration, Ctrl+L liste des proc^edures, ') +
       Acc('Ins insertion/refrappe. '));

  LAdd(Acc('Bouton 2 ou Maj+F10 : menu contextuel.'));
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Outils propres a l'Oberon : nom de fichier d'un module, source d'un   }
{ module importe, declarations, liste des procedures, exemples, mots    }
{ reserves en majuscules                                                 }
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

{ nom de fichier propose pour le document W d'apres son module :
  "MODULE Bonjour" -> BONJOUR.OBN (8 caracteres au plus : noms 8.3
  d'OS2-Zero) }
Function UnitFileName(W : LongInt) : String;
Begin
  UnitFileName := 'SANSNOM' + IStr(Wins[W].Untitled) + '.OBN';
  ScanSrc(W, '');
  If ScanName <> '' Then UnitFileName := UpStr(Copy(ScanName, 1, 8)) + '.OBN';
End;

{ source du module Nm dans le repertoire D : Nm.OBN, .OB, .MOD, .OBR
  (et le nom coupe a 8 caracteres) ; document ouvert ou fichier ; '' :
  absent }
Function TryModIn(D, Nm : String) : String;
Const Exts : Array[1..4] Of String[4] = ('.OBN', '.OB', '.MOD', '.OBR');
Var K, V : LongInt; N, B : String;
Begin
  TryModIn := '';
  If (D = '') Or (Nm = '') Then Exit;
  If D[Length(D)] <> '\' Then D := D + '\';
  For V := 1 To 2 Do
  Begin
    If V = 1 Then B := UpStr(Nm)
    Else If Length(Nm) > 8 Then B := UpStr(Copy(Nm, 1, 8))
    Else Break;
    For K := 1 To 4 Do
    Begin
      N := D + B + Exts[K];
      If (FindDoc(N) >= 0) Or FileExists(N) Then
      Begin
        TryModIn := FullPath(N);
        Exit;
      End;
    End;
  End;
End;

{ source du module importe Nm, cherche comme le fait OBERONC : repertoire
  Base (celui du fichier qui l'importe), modules ouverts, repertoires /I:
  des Options, puis C:\OBERON et D:\OBERON ; '' : introuvable }
Function FindModFile(Nm, Base : String) : String;
Var D, T, R : String; K, W : LongInt;
Begin
  R := TryModIn(Base, Nm);
  If R = '' Then
    For W := 0 To MAXWIN - 1 Do
      If (R = '') And IsSrcDoc(W) And (Wins[W].FileName <> '') Then
      Begin
        ScanSrc(W, '');
        If ScanName = Nm Then R := Wins[W].FileName;
      End;
  D := Trim(OptInc);
  While (R = '') And (D <> '') Do
  Begin
    K := 1;
    While (K <= Length(D)) And (D[K] <> ';') And (D[K] <> ',') Do Inc(K);
    T := Trim(Copy(D, 1, K - 1));
    D := Trim(Copy(D, K + 1, 255));
    If T <> '' Then R := TryModIn(T, Nm);
  End;
  If R = '' Then R := TryModIn('C:\OBERON\', Nm);
  If R = '' Then R := TryModIn('D:\OBERON\', Nm);
  FindModFile := R;
End;

{ nom declare par une ligne PROCEDURE (procedure liee d'Oberon-2,
  declaration anticipee "^", marque "*" d'Oberon-07 sautees) ; '' si T ne
  commence pas par PROCEDURE }
Function ProcNameOf(Const T : String) : String;
Var K, D : LongInt;
Begin
  ProcNameOf := '';
  If Not StartsWord(T, 'PROCEDURE') Then Exit;
  K := 10;
  While (K <= Length(T)) And ((T[K] = ' ') Or (T[K] = '^') Or (T[K] = '*') Or (T[K] = '-')) Do Inc(K);
  If (K <= Length(T)) And (T[K] = '(') Then
  Begin
    { recepteur : (VAR r: T) }
    D := 0;
    While K <= Length(T) Do
    Begin
      If T[K] = '(' Then Inc(D) Else If T[K] = ')' Then Dec(D);
      Inc(K);
      If D = 0 Then Break;
    End;
  End;
  ProcNameOf := NameAt(T, K);
End;

{ ligne (0 = premiere) de la declaration de Nm dans le document W :
  PROCEDURE Nm, ou Nm dans la partie declaree (avant ":" ou "=") d'une
  ligne des sections CONST, TYPE, VAR (champs de RECORD compris) ; -1 :
  introuvable. Col : colonne (1 = premiere) du nom. }
Var DeclCol : LongInt;

Function FindDecl(W : LongInt; Nm : String) : LongInt;
Var K, P, Sec, St : LongInt; S, T, Hd : String;
Begin
  FindDecl := -1;
  DeclCol := 1;
  If (W < 0) Or (Nm = '') Then Exit;
  Sec := 0;                            { 1 CONST, 2 TYPE, 3 VAR, 0 autre }
  St := ST_NORMAL;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    T := CodeOfSt(S, St);
    St := LexLine(S, St, False);
    If T = '' Then Continue;
    If StartsWord(T, 'PROCEDURE') Then
    Begin
      Sec := 0;
      If ProcNameOf(T) = Nm Then
      Begin
        FindDecl := K;
        DeclCol := WordPos(S, Nm);
        Exit;
      End;
      { parametres : PROCEDURE P(a, b: INTEGER) }
      Continue;
    End;
    If StartsWord(T, 'CONST') Then
    Begin
      Sec := 1; T := Trim(Copy(T, 6, 255));
    End
    Else If StartsWord(T, 'TYPE') Then
    Begin
      Sec := 2; T := Trim(Copy(T, 5, 255));
    End
    Else If StartsWord(T, 'VAR') Then
    Begin
      Sec := 3; T := Trim(Copy(T, 4, 255));
    End
    Else If StartsWord(T, 'BEGIN') Or StartsWord(T, 'IMPORT') Or StartsWord(T, 'MODULE') Then Sec := 0;
    If (Sec = 0) Or (T = '') Then Continue;
    { partie declaree : avant ":" (pas ":=") ou "=" }
    P := 1;
    While (P <= Length(T)) And Not ((T[P] = '=') Or ((T[P] = ':') And Not ((P < Length(T)) And (T[P + 1] = '=')))) Do
      Inc(P);
    If P > Length(T) Then Continue;
    Hd := Copy(T, 1, P - 1);
    { "END;" ou une instruction n'est pas une declaration }
    If (Hd = '') Or Not IsLetter(Hd[1]) Then Continue;
    If WordPos(Hd, Nm) > 0 Then
    Begin
      FindDecl := K;
      DeclCol := WordPos(S, Nm);
      If DeclCol < 1 Then DeclCol := 1;
      Exit;
    End;
  End;
End;

{ procedures du document W : ligne et en-tete (ProcN au plus 256) }
Var
  ProcLn : Array[0..255] Of LongInt;
  ProcTx : Array[0..255] Of String[100];
  ProcN : LongInt;

Function CollectProcs(W : LongInt) : LongInt;
Var K, St : LongInt; S, T : String;
Begin
  ProcN := 0;
  CollectProcs := 0;
  If W < 0 Then Exit;
  St := ST_NORMAL;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    T := CodeOfSt(S, St);
    St := LexLine(S, St, False);
    If (ProcN < 256) And (ProcNameOf(T) <> '') Then
    Begin
      ProcLn[ProcN] := K;
      ProcTx[ProcN] := Copy(T, 1, 100);
      Inc(ProcN);
    End;
  End;
  CollectProcs := ProcN;
End;

{ F12 : sur le nom d'un module importe (ou un nom qualifie Module.Nom),
  ouvrir son source et aller a la declaration ; module integre a OBERONC
  : l'aide des modules ; nom non qualifie : sa declaration dans le
  fichier }
Procedure GoImport;
Var W, W2, K, J, E, L, Q : LongInt; S, Wd, Mn, Mb, N, Base, T : String;
Begin
  W := SrcWin;
  If Not IsSrcDoc(W) Then
  Begin
    StatusMsg := Acc('Aucun source Oberon actif.');
    RedrawStatus;
    Exit;
  End;
  S := GetLine(W, Wins[W].CY);
  K := Wins[W].CX + 1;
  If ((K > Length(S)) Or Not IsIdCh(S[K])) And (K > 1) And (K - 1 <= Length(S)) Then
    If IsIdCh(S[K - 1]) Then Dec(K);
  If (K > Length(S)) Or Not IsIdCh(S[K]) Then
  Begin
    StatusMsg := Acc('F12 : placez le curseur sur un module import^e ou un nom (Liste.Ajouter).');
    RedrawStatus;
    Exit;
  End;
  J := K;
  While (J > 1) And IsIdCh(S[J - 1]) Do Dec(J);
  E := K;
  While (E <= Length(S)) And IsIdCh(S[E]) Do Inc(E);
  Wd := Copy(S, J, E - J);
  If IsDigit(Wd[1]) Then
  Begin
    StatusMsg := Acc('F12 : placez le curseur sur un module import^e ou un nom (Liste.Ajouter).');
    RedrawStatus;
    Exit;
  End;
  Mn := ''; Mb := '';

  If (J > 2) And (S[J - 1] = '.') And IsIdCh(S[J - 2]) Then
  Begin
    { Module.Nom, curseur sur Nom }
    Q := J - 2;
    While (Q > 1) And IsIdCh(S[Q - 1]) Do Dec(Q);
    Mn := Copy(S, Q, J - 1 - Q);
    Mb := Wd;
  End
  Else If (E < Length(S)) And (S[E] = '.') And IsLetter(S[E + 1]) Then
  Begin
    { Module.Nom, curseur sur Module }
    Mn := Wd;
    Mb := NameAt(S, E + 1);
  End;
  ScanSrc(W, '');
  If Mn = '' Then
  Begin
    If (Pos(' ' + Wd + ' ', ScanImps) > 0) Or (Pos(' ' + Wd + '=', ScanAls) > 0) Then Mn := Wd;
  End;
  { alias d'Oberon-2 : IMPORT X := Liste }
  K := Pos(' ' + Mn + '=', ScanAls);
  If (Mn <> '') And (K > 0) Then Mn := NameAt(ScanAls, K + Length(Mn) + 2);
  If (Mn <> '') And (Pos(' ' + Mn + ' ', ScanImps) = 0) And (Mn <> ScanName) Then
  Begin
    { p.x : p n'est pas un module importe : declaration du champ }
    Wd := Mb;
    Mn := '';
  End;
  If Mn = '' Then
  Begin
    L := FindDecl(W, Wd);
    If L >= 0 Then
    Begin
      GotoLineCol(W, L + 1, DeclCol);
      StatusMsg := Acc('D^eclaration de ') + Wd + ' : ligne ' + IStr(L + 1);
    End
    Else StatusMsg := Wd + Acc(' : d^eclaration introuvable dans ce fichier (ni module import^e).');
    RedrawStatus;
    Exit;
  End;
  If Wins[W].FileName <> '' Then Base := DirOf(Wins[W].FileName) Else Base := WorkDir;
  N := FindModFile(Mn, Base);
  If (N = '') And IsLibMod(Mn) Then
  Begin
    { module integre a OBERONC : l'aide, a la ligne du module }
    ShowTextWin(Acc('Modules int^egr^es'), 'LIB');
    W2 := FindCaption(Acc('Modules int^egr^es'));
    If W2 >= 0 Then
    Begin
      { la ligne qui commence par le nom, sinon une ligne de titre (non
        indentee) qui le contient : "Math (REAL) et MathL (LONGREAL)" }
      J := -1;
      For K := 0 To Wins[W2].NLines - 1 Do
        If StartsWord(GetLine(W2, K), Mn) Then
        Begin
          J := K;
          Break;
        End;
      If J < 0 Then
        For K := 0 To Wins[W2].NLines - 1 Do
        Begin
          T := GetLine(W2, K);
          If (T <> '') And (T[1] <> ' ') And (WordPos(T, Mn) > 0) Then
          Begin
            J := K;
            Break;
          End;
        End;
      If J >= 0 Then GotoLineCol(W2, J + 1, 1);
    End;

    StatusMsg := Mn + Acc(' est un module int^egr^e ^a OBERONC (pas de source).');
    RedrawStatus;
    Exit;
  End;
  If N = '' Then
  Begin
    StatusMsg := Acc('Module ') + Mn + Acc(' introuvable (') + UpStr(Copy(Mn, 1, 8)) +
                 Acc('.OBN dans le r^epertoire, les r^epertoires /I: et C:\OBERON)');
    RedrawStatus;
    Exit;
  End;
  W2 := FindDoc(N);
  If W2 < 0 Then W2 := OpenDoc(N, False);
  If W2 < 0 Then Exit;
  Activate(W2);
  L := -1;
  If Mb <> '' Then L := FindDecl(W2, Mb);
  If L >= 0 Then
  Begin
    GotoLineCol(W2, L + 1, DeclCol);
    StatusMsg := Mn + '.' + Mb + ' : ' + NameOf(N) + ' ligne ' + IStr(L + 1);
  End
  Else
  Begin
    StatusMsg := Acc('Module ') + Mn + ' : ' + N;
    If Mb <> '' Then StatusMsg := StatusMsg + ' (' + Mb + Acc(' introuvable)');
  End;
  Redraw;
End;

{ Ctrl+L : liste des procedures du fichier actif }
Procedure ProcListDlg;
Var Cl, K, W : LongInt;
Begin
  CloseDlg;
  W := SrcWin;
  If (W < 0) Or (Wins[W].Caption <> '') Then
  Begin
    StatusMsg := Acc('Aucun source Oberon actif.');
    RedrawStatus;
    Exit;
  End;
  If CollectProcs(W) = 0 Then
  Begin
    StatusMsg := DocTitle(W) + Acc(' : aucune proc^edure.');
    RedrawStatus;
    Exit;
  End;
  DlgMode := DM_PROCS;
  DlgWin := W;
  DlgFr := OpenBox('OBLIST', Acc('Proc^edures de ') + NameOf(DocTitle(W)), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := 0 To ProcN - 1 Do
  Begin
    ListAdd(Copy(IStr(ProcLn[K] + 1) + '     ', 1, 6) + ProcTx[K]);
    DlgLines[DlgNItems - 1] := ProcLn[K] + 1;
  End;
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Aller'));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

{ repertoire des exemples : C:\OBERON, D:\OBERON, ou OBERON a cote de
  l'EDI ; '' : aucun }
Function ExamplesDir : String;
Begin
  If IsDir('C:\OBERON') Then ExamplesDir := 'C:\OBERON\'
  Else If IsDir('D:\OBERON') Then ExamplesDir := 'D:\OBERON\'
  Else If IsDir(ExeDir + 'OBERON') Then ExamplesDir := ExeDir + 'OBERON\'
  Else ExamplesDir := '';
End;

{ description d'un exemple : son premier commentaire (* ... *) }
Function ExampleDesc(N : String) : String;
Var S, R, Md, Im, Nm : String; K, P : LongInt;
Begin
  R := ''; Md := ''; Im := '';
  Nm := UpStr(NameOf(N));
  If ROpen(N) Then
  Begin
    K := 0;
    While (K < 12) And (R = '') And RLine(S) Do
    Begin
      { un exemple en UTF-8 : accents en page 850 }
      S := Trim(U8Line(S));
      If Copy(S, 1, 2) = '(*' Then
      Begin
        S := Trim(Copy(S, 3, 255));
        P := Pos('*)', S);
        If P > 0 Then S := Trim(Copy(S, 1, P - 1));
        { "DESSIN.OBN - programme..." : sans le nom du fichier }
        If (UpStr(Copy(S, 1, Length(Nm))) = Nm) And (Copy(S, Length(Nm) + 1, 3) = ' - ') Then
          S := Copy(S, Length(Nm) + 4, 255);
        R := S;
      End
      Else If Copy(S, 1, 7) = 'MODULE ' Then
      Begin
        Md := Trim(Copy(S, 8, 255));
        P := Pos(';', Md);
        If P > 0 Then Md := Copy(Md, 1, P - 1);
      End
      Else If Copy(S, 1, 7) = 'IMPORT ' Then
      Begin
        Im := Trim(Copy(S, 8, 255));
        P := Pos(';', Im);
        If P > 0 Then Im := Copy(Im, 1, P - 1);
      End
      Else If (S <> '') And (Md <> '') Then Break;
      Inc(K);
    End;
    RClose;
  End;
  { sans commentaire en tete (exemples de DEV-COOLS) : le module et ses
    importations }
  If (R = '') And (Md <> '') Then
  Begin
    R := 'MODULE ' + Md;
    If Im <> '' Then R := R + ' (IMPORT ' + Im + ')';
  End;
  If (R <> '') And (R[1] >= 'a') And (R[1] <= 'z') Then R[1] := UpCase(R[1]);
  ExampleDesc := R;

End;

{ Fichier, Exemples : les sources Oberon du repertoire des exemples, avec
  leur description }
Procedure ExamplesDlg;
Var Cl, K, J, N : LongInt; D, E, T : String; SR : SearchRec;
  Nm : Array[0..127] Of String[12];
Begin
  CloseDlg;
  D := ExamplesDir;
  If D = '' Then
  Begin
    ShowMsg(Acc('Aucun r^epertoire d''exemples (C:\OBERON ou D:\OBERON).'), 'Exemples', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  N := 0;
  FindFirst(D + '*.*', AnyFile, SR);
  While (DosError = 0) And (N < 128) Do
  Begin
    If ((SR.Attr And Directory) = 0) And IsObFile(SR.Name) Then
    Begin
      { insertion dans l'ordre alphabetique }
      T := UpStr(SR.Name);
      J := N;
      While (J > 0) And (Nm[J - 1] > T) Do
      Begin
        Nm[J] := Nm[J - 1];
        Dec(J);
      End;
      Nm[J] := T;
      Inc(N);
    End;
    FindNext(SR);
  End;
  If N = 0 Then
  Begin
    ShowMsg(Acc('Aucun source Oberon dans ') + D + '.', 'Exemples', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  DlgMode := DM_EXAMPLES;
  { boite plus large que les autres listes : nom et description }
  DlgFr := OpenBox('OBLIST', 'Exemples Oberon (' + Copy(D, 1, Length(D) - 1) + ')', 600, 300, Cl);
  If DlgFr = 0 Then Exit;
  Dummy := WinSetWindowPos(DlgLb, 0, 8, 40, 576, 210, SWP_SIZE Or SWP_MOVE);
  Dummy := WinSetWindowPos(WinWindowFromID(Cl, ID_DOK), 0, 408, 8, 0, 0, SWP_MOVE);
  Dummy := WinSetWindowPos(WinWindowFromID(Cl, ID_DCANCEL), 0, 500, 8, 0, 0, SWP_MOVE);
  DlgNItems := 0;
  For K := 0 To N - 1 Do
  Begin
    E := ExampleDesc(D + Nm[K]);
    ListAdd(Copy(Nm[K] + '              ', 1, 14) + Copy(E, 1, 56));

    DlgAux[DlgNItems - 1] := D + Nm[K];
  End;
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Ouvrir'));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

{ Outils, Mots reserves en MAJUSCULES : l'Oberon distingue la casse ;
  un mot reserve ou un type standard ecrit en minuscules (begin, End,
  integer... : texte venu du Pascal) passe en majuscules, hors chaines et
  commentaires ; une seule action pour Annuler ; rend le nombre de mots
  changes }
Function KwUpper(W : LongInt) : LongInt;
Const STDT = ' INTEGER SHORTINT LONGINT BOOLEAN CHAR REAL LONGREAL SET BYTE ';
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
      If IsLetter(T[J]) And (Col[J] = C_TEXT) And ((J = 1) Or Not IsIdCh(T[J - 1])) Then
      Begin
        I := J;
        While (I <= Length(T)) And IsIdCh(T[I]) Do Inc(I);
        Wd := Copy(T, J, I - J);
        U := UpStr(Wd);
        { tout en minuscules, ou une majuscule puis des minuscules }
        Ok := (U <> Wd) And ((LowStr(Wd) = Wd) Or (Copy(Wd, 2, 255) = LowStr(Copy(Wd, 2, 255))));
        If Ok And (IsObKw(U) Or (Pos(' ' + U + ' ', STDT) > 0)) Then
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

{ ouvrir un source ou un projet (.OBP) ; un document vide sans nom et non
  modifie laisse sa place ; un dossier : l'explorateur (demande 383) }
Procedure OpenAny(N : String);
Var W, K, R : LongInt; S : String; SR : SearchRec;
Begin
  N := Trim(N);
  If N = '' Then Exit;
  If IsDir(N) Then
  Begin
    { un dossier : l'explorateur, et son premier projet .OBP s'il en a un }
    S := FullPath(N);
    If S[Length(S)] <> '\' Then S := S + '\';
    If Not ExpOpen(S) Then Exit;
    FindFirst(S + '*.OBP', AnyFile, SR);
    If DosError = 0 Then N := S + SR.Name
    Else Exit;
  End;
  If ExtOf(N) = '.OBP' Then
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
  { la seule fenetre de source (l'explorateur et les Messages a cote ne
    comptent pas) }
  W := -1; R := 0;
  For K := 0 To NZ - 1 Do
    If Wins[ZOrd[K]].Used And (Wins[ZOrd[K]].Kind = WK_EDIT) Then
    Begin
      W := ZOrd[K];
      Inc(R);
    End;
  If (R = 1) And (W >= 0) And (Wins[W].FileName = '') And (Wins[W].Caption = '') And
     Not Wins[W].Modified And (Wins[W].NLines <= 1) And (LineLen(W, 0) = 0) Then
  Begin
    K := OpenDoc(N, False);
    If K >= 0 Then
    Begin
      { le source prend la place du document vide }
      If (K <> W) And Not Wins[K].Max And Not Wins[W].Max Then
      Begin
        Wins[K].X := Wins[W].X; Wins[K].Y := Wins[W].Y;
        Wins[K].W := Wins[W].W; Wins[K].H := Wins[W].H;
        { au-dessus de la fenetre Messages ouverte en bas }
        If (MsgWin >= 0) And Wins[MsgWin].Used And Not Wins[MsgWin].Max And (Wins[MsgWin].Y > Wins[K].Y + 140) And
           (Wins[K].Y + Wins[K].H > Wins[MsgWin].Y) Then Wins[K].H := Wins[MsgWin].Y - Wins[K].Y - 2;
      End;
      CloseWinNow(W);
    End;
  End
  Else If OpenDoc(N, False) >= 0 Then ;
End;

Procedure ProjNewNamed(N : String);
Var W : LongInt; D : String;
Begin
  If Not HasExt(N) Then N := N + '.OBP';
  W := SrcWin;
  If (W >= 0) And (Wins[W].FileName <> '') Then D := DirOf(Wins[W].FileName) Else D := DlgDir;
  If (Length(N) < 2) Or ((N[2] <> ':') And (N[1] <> '\')) Then N := D + N;
  N := FullPath(N);
  ProjName := N; ProjN := 0; ProjOut := ''; ProjMain := '';
  If (W >= 0) And (Wins[W].FileName <> '') And IsObFile(Wins[W].FileName) Then
  Begin
    ProjN := 1;
    ProjF[1] := Wins[W].FileName;
    ProjMain := ProjF[1];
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
  If GitBusy Then
    If AskYesNo(Acc('GIT.EXE t^el^echarge encore un projet. Quitter quand m^xme (le t^el^echargement continue sans ') +
                Acc('l''EDI) ?'), PRODUCT, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  If CompBusy Then
  Begin
    If AskYesNo(Acc('OBERONC compile encore. L''arr^xter et quitter ?'), PRODUCT, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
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
    CM_OPENDIR : OpenFileDlg(DM_DIR);
    CM_DIRCLOSE : ExpClose;
    CM_GITDL : ShowGitDlg;
    CM_TREEOPEN : TreeOpenItem(TrSel);
    CM_TREEREF :
      If ExpDir <> '' Then
      Begin
        TreeBuild;
        TreeScroll;
        StatusMsg := 'Explorateur : ' + IStr(TrN) + Acc(' ^el^ements');
        Redraw;
      End;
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
    CM_PNEW : OpenInput(DM_PNEW, 'Nouveau projet', Acc('Nom du projet (.OBP) :'), 'PROJET.OBP');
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
    CM_HELP : ShowTextWin('Aide d''Oberon Developer', 'AIDE');
    CM_KEYS : ShowKeys;
    CM_HELPOPT : ShowTextWin('Le compilateur OBERONC', 'OPT');
    CM_LIBS : ShowTextWin(Acc('Modules int^egr^es'), 'LIB');
    CM_LANG : ShowTextWin('Le langage Oberon', 'LANG');
    CM_ATTRS : ShowTextWin(Acc('Identificateurs pr^ed^efinis'), 'STD');
    CM_GOIMPORT : GoImport;
    CM_PROCS : ProcListDlg;
    CM_EXAMPLES : ExamplesDlg;
    CM_KWCASE :
      If (W >= 0) And CanEdit(W) Then
      Begin
        K := KwUpper(W);
        StatusMsg := IStr(K) + Acc(' mot(s) r^eserv^e(s) ou standard mis en MAJUSCULES');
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
    Else If (Id >= CM_PREC0) And (Id < CM_PREC0 + MAXPREC) Then
    Begin
      K := Id - CM_PREC0 + 1;
      If (PRecent[K] <> '') And IsDir(NoSlash(PRecent[K])) Then
      Begin
        If ExpOpen(PRecent[K]) Then ;
      End
      Else If PRecent[K] <> '' Then
      Begin
        ShowMsg(Acc('Dossier introuvable : ') + PRecent[K], PRODUCT, MB_OK Or MB_WARNING);
        For W := K To MAXPREC - 1 Do PRecent[W] := PRecent[W + 1];
        PRecent[MAXPREC] := '';
        BuildPRecentMenu;
        IniSave;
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
     (GpFr = 0) And (GeFr = 0) And (WinQueryActiveWindow(HWND_DESKTOP) = Frame) Then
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
      If CloseWin(W) Then MenuStates;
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
    If Wins[W].Kind = WK_TREE Then
    Begin
      If (Y - Y1) Div CHH + Wins[W].TopL < TrN Then
      Begin
        TrSel := Ln0;
        StatusMsg := TrPath[TrSel];
        If Dbl Then TreeOpenItem(TrSel) Else Redraw;
      End;
      Exit;
    End;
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
    If (CompBusy Or GitBusy) And (P = SPTR_ARROW) Then P := SPTR_WAIT;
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
    If Wins[W].Kind = WK_TREE Then
    Begin
      If L < TrN Then TrSel := L;
    End
    Else If Wins[W].Kind = WK_MSG Then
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
    If Vk = VK_F1 + 11 Then Begin Command(CM_GOIMPORT); Exit; End;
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
        { l'explorateur range a gauche garde toute la hauteur }
        If (TreeWin >= 0) And Wins[TreeWin].Used And (EdLeft > 0) Then Wins[TreeWin].H := AreaH;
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
      Else If (Mp1 And $FFFF) = 9 Then GitPoll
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
        { aucune boite d'OBERDEV ouverte : la fenetre principale est active
          et son titre est redessine ; pas pendant l'execution d'un
          programme (Ctrl+F9 apres une compilation : la boite de progression
          fermee posterait ce message apres l'ouverture de la fenetre du
          programme, qui passerait derriere l'EDI) }
        If (DlgFr = 0) And (OptFr = 0) And (FindFr = 0) And (InfoFr = 0) And (AboutFr = 0) And
           (CompFr = 0) And (GpFr = 0) And (GeFr = 0) And (InModal = 0) And (RunSes < 0) Then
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
        If (W >= 0) And (Wins[W].Kind = WK_TREE) Then
        Begin
          If KeyTreeWin(Fl, Vk) Then
          Begin
            MainProc := 1;
            Exit;
          End;
        End
        Else If (W >= 0) And (Wins[W].Kind = WK_MSG) Then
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
  t identificateur predefini ou module integre, s chaine, n nombre,
  c commentaire, x marque d'exportation ; St : profondeur des commentaires au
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
    Else If Col[K] = C_EXP Then R := R + 'x'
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

{ ecrire un fichier de test (lignes separees par "|") }
Procedure TFile(N, S : String);
Var F : Text; P : LongInt;
Begin
  MakeDirs(DirOf(N));
  Assign(F, N);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  Repeat
    P := Pos('|', S);
    If P = 0 Then
    Begin
      WriteLn(F, S);
      S := '';
    End
    Else
    Begin
      WriteLn(F, Copy(S, 1, P - 1));
      S := Copy(S, P + 1, 255);
    End;
  Until S = '';
  Close(F);
  If IOResult <> 0 Then ;
End;

Procedure TErase(N : String);
Var F : File;
Begin
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  If IOResult <> 0 Then ;
End;

{ --- essais des sources UTF-8 (methode de C++ Developer, demande 381) --- }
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
  D := WorkDir + 'U8TEST.OBN';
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
    T := WorkDir + 'U8TEST2.OBN';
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
  D := WorkDir + 'U8TEST.OBN';
  S := TReadRaw(D);
  W := NewFilledDoc(512);
  If W >= 0 Then
  Begin
    ForceEnc := EN_850;
    Fd := LoadFile(W, D);
    ForceEnc := -1;
    T := WorkDir + 'U8TEST2.OBN';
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
Var W, W2, K : LongInt; S, T, D : String;
Begin
  TNb := 0; TBad := 0;
  Log('OBERDEV /TEST - ' + PRODUCT + ' ' + VERSION);
  { 1. coloration syntaxique de l'Oberon (texte de reference) }
  TCol('IMPORT Out, In;', 'kkkkkk.ttt..tt.');
  TCol('Out.String("Salut"); Out.Ln', 'tttttttttt.sssssss...tttttt');
  TCol('x : INTEGER; (* note *)', '....ttttttt..cccccccccc');
  TCol('c := ''A''; s := "l''O";', '.....sss.......sssss.');
  TCol('begin End integer', '.................');
  TCol('END begin', 'kkk......');
  TCol('n := 0FFH + 41X + 1.5E-3 + 2.0D2;', '.....nnnn...nnn...nnnnnn...nnnnn.');
  TCol('ARRAY 10 OF CHAR', 'kkkkk.nn.kk.tttt');
  TCol('a[1..10]', '..n..nn.');
  TCol('(* a (* b *) c *) x', 'ccccccccccccccccc..');
  TCol('p.next := NIL; IF x IS T THEN HALT(1) END', '..........kkk..kk...kk...kkkk.tttt.n..kkk');
  { marques d'exportation }
  TCol('VAR x*, y-: INTEGER;', 'kkk..x...x..ttttttt.');
  TCol('CONST N* = 10;', 'kkkkk..x...nn.');
  TCol('PROCEDURE Ajouter*(v: INTEGER);', 'kkkkkkkkk........x....ttttttt..');
  TCol('PROCEDURE (f: Fig) Aire*(): INTEGER;', 'kkkkkkkkk..............x....ttttttt.');
  TCol('x := a * b - c; y := a*(b - c)', '..............................');
  TCol('T* = RECORD (Base) f-: SET END;', '.x...kkkkkk.........x..ttt.kkk.');
  TCheck('commentaire ouvert sur plusieurs lignes', (LexLine('x (* debut (* imbrique *)', ST_NORMAL, False) = 1) And
         (LexLine('suite', 1, False) = 1) And (LexLine('fin *) y', 1, False) = 0) And
         (LexLine('(* (* deux', ST_NORMAL, False) = 2), '');
  TColSt('fin *) END', 1, 'cccccc.kkk');
  TColSt('*) *) IF', 2, 'ccccc.kk');
  { 2. lignes de diagnostic d'OBERONC }
  TDiag('C:\OBERON\BONJOUR.OBN(12,5): erreur: ";" attendu', MK_ERR, 'C:\OBERON\BONJOUR.OBN', 12, 5, '');
  TDiag('C:\OBERON\PILES.OBN(20,9): avertissement: variable jamais utilis'#130'e', MK_WARN, 'C:\OBERON\PILES.OBN', 20, 9, '');
  TDiag('OBERONC: erreur: fichier introuvable : X.OBN', MK_ERR, '', 0, 0, '');
  TDiag('OBLIB(120,7): erreur: type incompatible', MK_ERR, 'OBLIB', 120, 7, '');
  TDiag('D:\MES DOCS\A.OBN(3,17): error: "Y" is undefined', MK_ERR, 'D:\MES DOCS\A.OBN', 3, 17, '');
  TDiag('bonjour.obn:7:4: erreur: "END Bonjour." attendu', MK_ERR, 'bonjour.obn', 7, 4, '');
  TDiag('X.OBN(8): avertissement: ligne seule', MK_WARN, 'X.OBN', 8, 0, '');
  TDiag('Compilation r'#130'ussie : 0 erreur(s), 2 avertissement(s)', MK_OK, '', 0, 0, '');
  TDiag('Compilation reussie : 0 erreur(s), 0 avertissement(s)', MK_OK, '', 0, 0, '');
  TDiag('Compilation echouee : 3 erreur(s), 0 avertissement(s)', MK_FAIL, '', 0, 0, '');
  TDiag('OBERONC - compilateur Oberon pour OS2-Zero', MK_INFO, '', 0, 0, '');
  { fenetre Messages : chemin abrege, position gardee }
  MsgClear;
  DiagDir := 'C:\OBERON\';
  K := AddCompilerLine('C:\OBERON\BONJOUR.OBN(12,5): erreur: ";" attendu');
  TCheck('message affiche', (MsgCount = 1) And (MsgText[0] = 'BONJOUR.OBN(12,5): erreur: ";" attendu') And
         (MsgLine[0] = 12) And (MsgCol[0] = 5) And (MsgFile[0] >= 0) And (MsgFiles[MsgFile[0]] = 'C:\OBERON\BONJOUR.OBN'),
         MsgText[0]);
  K := AddCompilerLine('piles.obn(3,1): erreur: x');
  TCheck('chemin relatif au repertoire d''OBERONC', (MsgCount = 2) And (MsgFile[1] >= 0) And
         (MsgFiles[MsgFile[1]] = 'C:\OBERON\PILES.OBN'), MsgFiles[MsgFile[1]]);
  K := AddCompilerLine('OBLIB(120,7): erreur: type incompatible');
  TCheck('message de la bibliotheque integree (OBLIB)', (MsgCount = 3) And (MsgFile[2] < 0) And
         (MsgText[2] = 'OBLIB(120,7): erreur: type incompatible'), MsgText[2]);
  MsgClear;
  { 3. ligne de commande d'OBERONC (un module principal par appel) }
  Target := TG_WIN; OptErrLim := 50; OptInc := 'C:\LIB\; D:\MES MODULES'; OptExtra := ''; ProjMain := '';
  OptNoWarn := False; OptNoChecks := False; OptStack := 0;
  CompDir := 'C:\OBERON\';
  ArgBegin('C:\OBERONC.EXE');
  BuildObcArgs(False, RelTo('C:\OBERON\BONJOUR.EXE', CompDir));
  ArgAdd(QuoteArg(RelTo('C:\OBERON\BONJOUR.OBN', CompDir)));
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:WIN /O:BONJOUR.EXE /I:"C:\LIB;D:\MES MODULES" BONJOUR.OBN';
  TCheck('ligne de commande', S = T, S);
  TCheck('bloc des arguments (programme#0arguments#0#0)', (GetZ(LongInt(@ArgBuf)) = 'C:\OBERONC.EXE') And
         (ArgBuf[ArgStart0 - 1] = 0) And (ArgBuf[ArgLen] = 0) And (ArgBuf[ArgLen + 1] = 0), '');
  Target := TG_DOS; OptInc := ''; OptNoWarn := True; OptNoChecks := True; OptStack := 65536;
  ArgBegin('C:\OBERONC.EXE');
  BuildObcArgs(True, 'D:\SORTIE\X.EXE');
  ArgAdd(QuoteArg('C:\MES SOURCES\Y.OBN'));
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:DOS /SYNTAX /NOWARN /NOCHECKS "C:\MES SOURCES\Y.OBN"';
  TCheck('ligne de commande (syntaxe, DOS)', S = T, S);
  Target := TG_OS2;
  ArgBegin('C:\OBERONC.EXE');
  BuildObcArgs(False, 'Y.EXE');
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:OS2 /O:Y.EXE /NOWARN /NOCHECKS /STACK:65536';
  TCheck('ligne de commande (pile, OS/2)', S = T, S);
  OptErrLim := 100; OptNoWarn := False; OptNoChecks := False; OptStack := 0;
  TCheck('fichiers Oberon', IsObFile('A.OBN') And IsObFile('b.ob') And IsObFile('C.OBR') And IsObFile('D.MOD') And
         Not IsObFile('C.PAS') And Not IsObFile('X.DEF'), '');
  { 4. annuler / retablir, retrait automatique de l'Oberon }
  W := TDoc('PROCEDURE P;|BEGIN|END P;');
  If W >= 0 Then
  Begin
    Wins[W].CY := 1; Wins[W].CX := 5;
    TEnter(W);
    TType(W, 'xyz');
    S := DocText(W);
    TCheck('retrait apres BEGIN', S = 'PROCEDURE P;|BEGIN|  xyz|END P;', S);
    TCheck('annuler la frappe (un seul groupe)', UndoStep(W, False) And (DocText(W) = 'PROCEDURE P;|BEGIN|  |END P;'),
           DocText(W));
    TCheck('annuler Entree', UndoStep(W, False) And (DocText(W) = 'PROCEDURE P;|BEGIN|END P;') And Not Wins[W].Modified,
           DocText(W));
    TCheck('retablir', UndoStep(W, True) And UndoStep(W, True) And (DocText(W) = 'PROCEDURE P;|BEGIN|  xyz|END P;'),
           DocText(W));
    CloseWinNow(W);
  End;
  W := TDoc('MODULE M;|END M.');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 9;
    TEnter(W); TType(W, 'VAR');
    TEnter(W); TType(W, 'x : INTEGER;');
    TEnter(W); TType(W, 'BEGIN');
    TEnter(W); TType(W, 'IF x > 0 THEN');
    TEnter(W); TType(W, 'INC(x)');
    TEnter(W); TType(W, 'END');
    TCheck('END recule des la frappe', (GetLine(W, Wins[W].CY) = '  END') And (Wins[W].CX = 5),
           GetLine(W, Wins[W].CY) + ' CX=' + IStr(Wins[W].CX));
    TEnter(W);
    S := DocText(W);
    TCheck('retrait : VAR, BEGIN, IF, END', (S = 'MODULE M;|VAR|  x : INTEGER;|BEGIN|  IF x > 0 THEN|    INC(x)|' +
           '  END|  |END M.') And (Wins[W].CX = 2), S + ' CX=' + IStr(Wins[W].CX));
    CloseWinNow(W);
  End;
  W := TDoc('TYPE');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 4;
    TEnter(W); TType(W, 'R = RECORD (Base)');
    TEnter(W); TType(W, 'x: INTEGER');
    TEnter(W); TType(W, 'END');
    S := DocText(W);
    TCheck('retrait : RECORD (Base) ... END', S = 'TYPE|  R = RECORD (Base)|    x: INTEGER|  END', S);
    CloseWinNow(W);
  End;
  W := TDoc('MODULE M;');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 9;
    TEnter(W); TType(W, 'IMPORT');
    TEnter(W); TType(W, 'Out, In;');
    S := DocText(W);
    TCheck('retrait : IMPORT seul', S = 'MODULE M;|IMPORT|  Out, In;', S);
    CloseWinNow(W);
  End;
  W := TDoc('CASE c OF');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 9;
    TEnter(W); TType(W, '"a": x := 1');
    TEnter(W); TType(W, '| "b": x := 2');
    TEnter(W);
    S := DocText(W);
    TCheck('retrait : CASE, |', S = 'CASE c OF|  "a": x := 1|| "b": x := 2|', S);
    { commenter / decommenter les lignes 1 et 2 }
    Wins[W].SelOn := True; Wins[W].SAY := 0; Wins[W].SAX := 0; Wins[W].CY := 2; Wins[W].CX := 0;
    UndoBegin(W, False);
    CommentBlock(W, True);
    S := DocText(W);
    TCheck('commenter (* *)', Copy(S, 1, 36) = '(* CASE c OF *)|(*   "a": x := 1 *)|', S);
    UndoBegin(W, False);
    CommentBlock(W, False);
    S := DocText(W);
    TCheck('decommenter', Copy(S, 1, 25) = 'CASE c OF|  "a": x := 1||', S);
    CloseWinNow(W);
  End;
  { 5. modules : nom, importations (alias d'Oberon-2), genre, nom de fichier }
  W := TDoc('(* Figures *)|MODULE Figures; (* note *)|IMPORT Out, L := Listes,|  (* pile *) Piles;|VAR x: INTEGER;|' +
            'BEGIN|END Figures.');
  If W >= 0 Then
  Begin
    ScanSrc(W, '');
    TCheck('nom et importations du module', (ScanName = 'Figures') And (ScanImps = ' Out Listes Piles ') And
           (ScanAls = ' L=Listes ') And (ScanImpLine = 2), ScanName + '[' + ScanImps + '][' + ScanAls + '] ' +
           IStr(ScanImpLine));
    TCheck('nom du fichier d''un module', UnitFileName(W) = 'FIGURES.OBN', UnitFileName(W));
    CloseWinNow(W);
  End;
  W := TDoc('MODULE TresLongNom;|END TresLongNom.');
  If W >= 0 Then
  Begin
    TCheck('nom du fichier (8.3)', UnitFileName(W) = 'TRESLONG.OBN', UnitFileName(W));
    CloseWinNow(W);
  End;
  W := TDoc('MODULE Prog;|IMPORT Out, Lib;|BEGIN Lib.Faire|END Prog.');
  W2 := TDoc('MODULE Lib;|PROCEDURE Faire*;|END Faire;|END Lib.');
  If (W >= 0) And (W2 >= 0) Then
  Begin
    TCheck('module principal et module de bibliotheque', (DocModKind(W) = MD_PROGRAM) And (DocModKind(W2) = MD_LIB),
           IStr(DocModKind(W)) + ' ' + IStr(DocModKind(W2)));
    { source d'un module importe : document ouvert sous un autre nom }
    Wins[W2].FileName := 'D:\AILLEURS\BIBLIO.OBN';
    Wins[W].FileName := 'C:\ESSAI\PROG.OBN';
    S := FindModFile('Lib', 'C:\ESSAI\');
    TCheck('source d''un module ouvert ailleurs', S = 'D:\AILLEURS\BIBLIO.OBN', S);
    Wins[W2].FileName := 'C:\ESSAI\LIB.OBN';
    S := TryModIn('C:\ESSAI', 'Lib');
    TCheck('source Nom.OBN du repertoire', S = 'C:\ESSAI\LIB.OBN', S);
    Wins[W2].FileName := 'C:\ESSAI\TRESLONG.OB';
    S := TryModIn('C:\ESSAI\', 'TresLongNom');
    TCheck('source Nom.OB coupe a 8 caracteres', S = 'C:\ESSAI\TRESLONG.OB', S);
    CloseWinNow(W2);
    CloseWinNow(W);
  End;
  { 6. declarations et liste des procedures }
  W := TDoc('MODULE M;|CONST N* = 10;|TYPE T = RECORD|    x, y-: INTEGER|  END;|VAR a, b: T;|' +
            'PROCEDURE ^ Avant;|PROCEDURE P*(v: INTEGER);|  PROCEDURE Locale;|  BEGIN|  END Locale;|BEGIN|  a.x := v|END P;');
  If W >= 0 Then
  Begin
    TAppend(W, 'PROCEDURE (VAR t: T) Lier*(): INTEGER;|BEGIN|  RETURN t.x|END Lier;|END M.');
    TCheck('declarations (CONST, champ, VAR, PROCEDURE)', (FindDecl(W, 'N') = 1) And (FindDecl(W, 'y') = 3) And
           (FindDecl(W, 'b') = 5) And (FindDecl(W, 'P') = 7) And (FindDecl(W, 'Lier') = 14) And
           (FindDecl(W, 'z') = -1) And (FindDecl(W, 'x') = 3),
           IStr(FindDecl(W, 'N')) + ' ' + IStr(FindDecl(W, 'y')) + ' ' + IStr(FindDecl(W, 'b')) + ' ' +
           IStr(FindDecl(W, 'P')) + ' ' + IStr(FindDecl(W, 'Lier')) + ' ' + IStr(FindDecl(W, 'x')));
    K := CollectProcs(W);
    TCheck('liste des procedures', (K = 4) And (ProcLn[0] = 6) And (ProcLn[1] = 7) And (ProcLn[2] = 8) And
           (ProcLn[3] = 14) And (ProcNameOf(ProcTx[3]) = 'Lier') And (ProcNameOf(ProcTx[0]) = 'Avant'),
           IStr(K) + ' ' + ProcTx[3]);
    CloseWinNow(W);
  End;
  { 7. mots reserves en majuscules }
  W := TDoc('module X;|var i : integer;|begin|  Out.String ("end");  (* end *)|End X.');
  If W >= 0 Then
  Begin
    K := KwUpper(W);
    S := DocText(W);
    TCheck('mots reserves en MAJUSCULES', (K = 5) And
           (S = 'MODULE X;|VAR i : INTEGER;|BEGIN|  Out.String ("end");  (* end *)|END X.'), IStr(K) + ' ' + S);
    TCheck('annuler les majuscules (une action)', UndoStep(W, False) And
           (DocText(W) = 'module X;|var i : integer;|begin|  Out.String ("end");  (* end *)|End X.'), DocText(W));
    CloseWinNow(W);
  End;
  { 8. tabulations, recherche }
  S := ExpandTabs('a' + Chr(9) + 'b' + Chr(9) + Chr(9) + 'c');
  TCheck('tabulations -> 2 espaces', S = 'a b   c', S);
  FindCase := False; FindWord := True;
  TCheck('recherche mot entier', (FindIn('end', 'append (x); END', 1) = 13), IStr(FindIn('end', 'append (x); END', 1)));
  FindWord := False;
  { 9. explorateur (demande 383) : arbre d'un dossier d'essai }
  D := WorkDir + 'OBTREE';
  MakeDirs(D + '\LIB\');
  MakeDirs(D + '\.GIT\');
  TFile(D + '\b.obn', '(* essai *)'); TFile(D + '\A.TXT', 'essai'); TFile(D + '\LIB\x.Mod', '(* essai *)');
  TFile(D + '\.GIT\HEAD', 'ref');
  TCheck('explorateur : dossier ouvert', ExpOpen(D) And (ExpDir = UpStr(D) + '\'), ExpDir);
  S := '';
  For K := 0 To TrN - 1 Do S := S + IStr(TrLevel[K]) + ':' + TrName[K] + ' ';
  TCheck('explorateur : arbre (dossiers d''abord, sans .git)', (TrN = 4) And (UpStr(TrName[1]) = 'LIB') And
         (UpStr(TrName[2]) = 'A.TXT') And (UpStr(TrName[3]) = 'B.OBN') And TrDir[1] And Not TrDir[3], S);
  TCheck('explorateur : icones', (TreeIcon(1) = 14) And (TreeIcon(2) = 16) And (TreeIcon(3) = 17), '');
  TreeOpenItem(1);
  S := '';
  For K := 0 To TrN - 1 Do S := S + IStr(TrLevel[K]) + ':' + TrName[K] + ' ';
  TCheck('explorateur : deplier un dossier', (TrN = 5) And (UpStr(TrName[2]) = 'X.MOD') And (TrLevel[2] = 2) And
         TrOpen[1] And (TreeIcon(1) = 15) And (TreeIcon(2) = 17) And (TrSel = 1), S);
  TreeOpenItem(1);
  TCheck('explorateur : replier', (TrN = 4) And Not TrOpen[1], IStr(TrN));
  TCheck('explorateur : dossier non vide', DirHasFiles(D) And Not DirHasFiles(D + '\LIB\RIEN'), '');
  ExpClose;
  TCheck('explorateur : dossier ferme', (ExpDir = '') And (TrN = 0), ExpDir);
  TErase(D + '\b.obn'); TErase(D + '\A.TXT'); TErase(D + '\LIB\x.Mod'); TErase(D + '\.GIT\HEAD');
  {$I-} RmDir(D + '\LIB'); RmDir(D + '\.GIT'); RmDir(D); {$I+}
  If IOResult <> 0 Then ;
  { 10. Telecharger un projet : liste dans OBERDEV.INI, lignes de GIT.EXE }
  T := IniPath;
  IniPath := WorkDir + 'OBGTEST.INI';
  IniTest := True;
  TErase(IniPath);
  GpSeen := False; GpN := 0;
  GpFix;
  TCheck('projets : liste par defaut', (GpN = 1) And (GpName[1] = 'corail-DarkOliveGreen') And
         (GpUrl[1] = 'https://github.com/gladir/corail-DarkOliveGreen') And
         (GpDir[1] = 'C:\SOURCE\corail-DarkOliveGreen'), IStr(GpN) + ' ' + GpName[1] + ' ' + GpDir[1]);
  Inc(GpN);
  GpName[GpN] := 'Essai'; GpUrl[GpN] := 'http://10.0.2.2:8000/essai.git'; GpDir[GpN] := 'D:\DEPOTS\Essai';
  PRecent[1] := 'C:\SOURCE\CORAIL-DARKOLIVEGREEN\';
  GpSave;
  GpN := 0; PRecent[1] := '';
  IniRead;
  GpFix;
  TCheck('projets : ecrits puis relus (OBERDEV.INI)', (GpN = 2) And (GpName[2] = 'Essai') And
         (GpUrl[2] = 'http://10.0.2.2:8000/essai.git') And (GpDir[2] = 'D:\DEPOTS\Essai') And
         (GpName[1] = 'corail-DarkOliveGreen') And (GpDir[1] = 'C:\SOURCE\corail-DarkOliveGreen'),
         IStr(GpN) + ' ' + GpName[1]);
  TCheck('dossiers recents : ecrits puis relus', PRecent[1] = 'C:\SOURCE\CORAIL-DARKOLIVEGREEN\', PRecent[1]);
  GpRemove(1);
  GpSave;
  GpN := 0;
  IniRead;
  GpFix;
  TCheck('projets : supprimer', (GpN = 1) And (GpName[1] = 'Essai'), IStr(GpN) + ' ' + GpName[1]);
  GpRemove(1);
  GpSave;
  GpN := 5;
  IniRead;
  GpFix;
  TCheck('projets : liste videe (pas de projet predefini)', GpN = 0, IStr(GpN));
  TErase(IniPath);
  IniRead;
  GpFix;
  TCheck('projets : sans OBERDEV.INI, le projet predefini', (GpN = 1) And (GpName[1] = 'corail-DarkOliveGreen'),
         IStr(GpN));
  IniTest := False;
  IniPath := T;
  PRecent[1] := '';
  TCheck('projets : nom d''apres l''adresse', (GpRepoName('https://github.com/gladir/corail-DarkOliveGreen') =
         'corail-DarkOliveGreen') And (GpRepoName('http://h/x/depot.git/') = 'depot'), GpRepoName('http://h/x/depot.git/'));
  TCheck('projets : dossier par defaut', GpDefDir('Abc') = 'C:\SOURCE\Abc', GpDefDir('Abc'));
  TCheck('projets : noms permis', GpValidName('corail-DarkOliveGreen') And Not GpValidName('a/b') And
         Not GpValidName('') And Not GpValidName('x:y'), '');
  TCheck('projets : dossier de destination (casse gardee)',
         (GpDest('C:\SOURCE\corail-DarkOliveGreen\') = 'C:\SOURCE\corail-DarkOliveGreen') And
         (GpDest('SOURCE\x') = '') And (GpDest('C:\') = '') And GpSame('c:\source\', 'C:\SOURCE'),
         GpDest('C:\SOURCE\corail-DarkOliveGreen\'));
  S := GitArgs(GP_DEFURL, 'C:\SOURCE\corail-DarkOliveGreen', False);
  TCheck('git clone : ligne de commande', S = '--stderr-to-stdout -c color.ui=false clone ' +
         'https://github.com/gladir/corail-DarkOliveGreen C:\SOURCE\corail-DarkOliveGreen', S);
  S := GitArgs(GP_DEFURL, 'C:\MES PROJETS\Corail', True);
  TCheck('git pull : ligne de commande', S = '--stderr-to-stdout -c color.ui=false -C "C:\MES PROJETS\Corail" pull', S);
  GpHelpText;
  S := '';
  For K := 0 To MinI(LLen, 255) - 1 Do S := S + Chr(LBuf[K]);
  TCheck('projets : rubrique d''aide', (LLen > 300) And (Pos('corail-DarkOliveGreen', S) > 0) And (Pos('Fichier, T', S) = 1),
         Copy(S, 1, 60));
  { sources UTF-8 dans l'editeur (comme C++ Developer, demande 381) }
  RunU8Tests;
  Log('');
  Log('OBERDEV /TEST : ' + IStr(TNb) + ' essais, ' + IStr(TNb - TBad) + ' reussis, ' + IStr(TBad) + ' echec(s)');
  If TBad = 0 Then Log('OBERDEV /TEST : TOUT VA BIEN') Else Log('OBERDEV /TEST : ECHECS');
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
  TreeWin := -1; ExpDir := ''; TrN := 0; TrSel := 0; OpenN := 0;
  For K := 1 To MAXPREC Do PRecent[K] := '';
  GpN := 0; GpSeen := False; IniTest := False; IniDir0 := '';
  GpFr := 0; GpCl := 0; GpLb := 0; GpSel := 0; GeFr := 0; GeCl := 0; GitBusy := False;
  NZ := 0;
  Drag := DG_NONE; DragWin := -1;
  PendCmd := 0; CloseCmd := CM_CLOSE; PendRun := False; CompBusy := False; RunKind := RK_NONE; RunSes := -1;
  ShowTool := True; ShowStatus := True; ShowLines := True;
  OptPause := True; OptErrLim := 100;
  OptInc := ''; OptOut := ''; OptExtra := ''; RunParams := ''; ObcFixed := '';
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
  { lance sans fichier : dans C:\OBERON (exemples du CD) s'il existe,
    sinon D:\OBERON }
  HasFile := False;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S <> '') And (S[1] <> '/') Then HasFile := True;
  End;
  If Not HasFile And Not TestMode And (ExamplesDir <> '') Then
  Begin
    DlgDir := ExamplesDir;
    ChDir(Copy(DlgDir, 1, Length(DlgDir) - 1));
    If IOResult <> 0 Then ;
  End;
  GetDir(0, WorkDir);
  If (WorkDir <> '') And (WorkDir[Length(WorkDir)] <> '\') Then WorkDir := WorkDir + '\';
  WorkDir := UpStr(WorkDir);
  StartDir := WorkDir;
  { CD-ROM (lecture seule) : le disque virtuel D: pour les fichiers de travail }
  If Not DirWritable(WorkDir) Then
    If DirWritable('D:\') Then WorkDir := 'D:\'
    Else If DirWritable('C:\') Then WorkDir := 'C:\';
  IniDir0 := WorkDir;
  If TestMode Then
  Begin
    RunTests;
    If TBad = 0 Then Halt(0) Else Halt(1);
  End;
  S := DlgDir;
  IniLoad;
  GpFix;
  { les exemples l'emportent sur le dossier memorise au lancement sans fichier }
  If S <> '' Then DlgDir := S;
  If DlgDir <> '' Then FirstOpen := False;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('OBERDEV'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('OBOPTS'), LongInt(@OptProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('OBINPUT'), LongInt(@InputProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('OBOPEN'), LongInt(@OpenProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('OBLIST'), LongInt(@ListProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('OBINFO'), LongInt(@InfoProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('OBCOMP'), LongInt(@CompProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('OBABOUT'), LongInt(@AboutProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('OBFIND'), LongInt(@FindProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('OBGIT'), LongInt(@GpProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('OBGITED'), LongInt(@GeProc), 0, 0);
  { memoire partagee de la progression d'OBERONC (/PRG) }
  PrgMem := 0;
  If DosAllocSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\ZOBC.PRG'), 4096, $13) <> 0 Then
    If DosGetNamedSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\ZOBC.PRG'), 3) <> 0 Then PrgMem := 0;
  CompFr := 0; CompCl := 0; InfoFr := 0; AboutFr := 0; OptFr := 0; FindFr := 0; DlgFr := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('OBERDEV'), Z2(PRODUCT), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  MenuStates;
  { position : celle d'OBERDEV.INI (ramenee dans l'ecran), sinon tout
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
  If FindObc = '' Then
    StatusMsg := Acc('Attention : OBERONC.EXE introuvable (ni dans C:\, ni ^a c^ot^e d''OBERDEV.EXE, ni dans le PATH)');
  MenuStates;
  UpdateWinMenu;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
