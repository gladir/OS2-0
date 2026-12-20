{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PMSHELL.EXE de OS/2-0 : l'interpreteur de Presentation
                Manager (Workplace Shell), lance au demarrage du systeme
                (PROTSHELL=C:\PMSHELL.EXE dans CONFIG.SYS).
}

Program PMSHELL;

{$R-,S-,I-}

{ Compilation : OS2PC PMSHELL.PAS   (produit PMSHELL.EXE)

  PMSHELL est le bureau d'OS/2-0 (Workplace Shell). Le noyau le lance a
  la place de CMD.EXE quand CONFIG.SYS contient PROTSHELL=C:\PMSHELL.EXE
  (et le relance s'il se termine). Il affiche le bureau en mode graphique
  (640 x 480, memoire lineaire VESA ou plans du VGA, PMWIN.DLL), s'utilise a la souris et au
  clavier, et lance le LaunchPad (C:\LAUNCHPD.EXE, sauf si OS2.INI
  contient PMSHELL, LAUNCHPAD = 0).

  Bureau : objets Systeme OS2-Zero, Lecteurs, Invite de commandes OS/2,
  Liste des fenetres, Modeles, Broyeur, Arret, Fenetre OS/2, Navigateur Web,
  dossiers Developer Kit, Productivite, Jeux, Multimedia et Loisirs
  (Astromancie, Onirologie), puis le contenu du
  repertoire du bureau (C:\DESKTOP, ou D:\DESKTOP quand C: est le CD-ROM : les
  objets crees ou deposes sur le bureau) et les
  raccourcis du bureau. Les icones du bureau se deplacent a la souris
  (position gardee dans OS2.INI, application PMSHELL).
  Dossiers : Systeme OS2-Zero, Lecteurs (une icone par unite), Modeles, et les
  repertoires (sous-repertoires, programmes .EXE, fichiers de commandes
  .CMD/.BAT, fichiers de donnees). Un dossier deja ouvert est active au
  lieu d'etre ouvert une seconde fois. Il n'y a pas de limite au nombre
  de fenetres ni au nombre d'objets d'un dossier (tables qui grandissent).

  Glisser-deposer (bouton 2, ou bouton 1 dans un dossier) : un objet
  depose sur un dossier ou sur la fenetre d'un dossier y est deplace
  (copie si Ctrl est enfonce ; copie aussi d'une unite a une autre) ;
  depose sur le Broyeur il est supprime (apres confirmation) ; depose sur
  un programme, celui-ci est lance avec le fichier en parametre ; depose
  sur le LaunchPad il y est ajoute. Raccourcis (shadows) : menu
  contextuel, Creer un raccourci (sur le bureau), ou deposer avec Ctrl+Maj ;
  un raccourci (etiquette en bleu) ouvre son objet, le supprimer ne
  supprime que le raccourci (OS2.INI, PMSHELL_RACCOURCIS). Modeles :
  dossier, fichier texte, fichier de commandes ; ouvrir un modele (ou le
  deposer sur un dossier) cree un nouvel objet.
  Menu contextuel d'un objet : Ouvrir, Ouvrir dans l'Explorateur, Modifier,
  Couper, Copier, Coller, Creer un raccourci, Supprimer, Renommer,
  Proprietes (EXPLORER /FPROPS) ; du fond : Nouveau (dossier, document
  texte, image bitmap, document HTML, fichier de commandes), Coller,
  Coller le raccourci, Selectionner tout. Ctrl+clic, Ctrl+A, Ctrl+X,
  Ctrl+C, Ctrl+V, Suppr, F2 ; presse-papiers partage avec l'Explorateur
  OS2-Zero (\SHAREMEM\EXPLORER.CLP).

  Souris : clic (bouton 1) : selection ; double clic : ouvrir ; bouton 2 :
  menu contextuel de l'objet ou du fond.
  Clavier : fleches, Debut, Fin : selection ; Entree : ouvrir ;
  Maj+F10 : menu contextuel ; Ctrl+Echap : liste des fenetres ;
  Ctrl+Alt+Suppr : boite Securite d'OS/2 (Verrouiller, Fermer la session,
  Arreter, Gestionnaire des taches, Annuler, comme Windows NT) ; F5 :
  actualiser ; Retour arriere : dossier parent ; Suppr : supprimer
  l'objet choisi (apres confirmation) ; F1 : aide ; lettre : objet
  suivant qui commence par cette lettre ; Alt+F4 : fermer la fenetre
  (sur le bureau : arret du systeme) ; Echap : fermer la visionneuse ou
  la liste des fenetres.

  Programmes : un objet programme (.EXE), un fichier de commandes (par
  COMSPEC /C) ou l'invite de commandes (COMSPEC) est lance par
  DosExecPgm dans une nouvelle session plein ecran, dans le repertoire de
  son dossier ; le bureau continue de s'executer (OS/2-0 est multitache).
  Fenetre OS/2 : COMSPEC dans une nouvelle session montree dans une
  fenetre du bureau par PMVIOP.DLL (bouclier VIO : l'ecran de la session
  y est redessine, le clavier y est envoye ; bouton 2 : Marquer, Copier,
  Tout copier, Coller, Plein ecran, Fermer).
  Ctrl+Echap revient au bureau, Alt+Echap passe a la session suivante, et
  la liste des fenetres montre les sessions. Un programme de PM rejoint
  la session de Presentation Manager. Apres un programme en mode texte
  autre que l'invite de commandes, le noyau attend une touche avant de
  fermer la session.
  Fichiers de donnees : visionneuse (texte du fichier dans une liste).
  STARTUP.CMD (C:\ ou D:\) est execute au demarrage, apres l'ouverture du
  bureau, dans une session d'arriere-plan.

  Demandes des autres programmes (LaunchPad) : le programme ecrit la
  demande dans OS2.INI (PMSHELL, REQn) et envoie WM_USER + 1 (mp1 = n) a
  la fenetre du bureau (PMSHELL, HWND) : OPEN chemin, DRIVES, SYS, TEMPL,
  CMD, RUN programme, BATCH fichier, VIEW fichier, WINLIST, HELP, INFO,
  SHUTDOWN.

  Parametres du systeme (Systeme OS2-Zero, Configuration du systeme :
  Systeme, Souris, Couleurs du bureau ; menu du bureau : Parametres du
  systeme...) : carnet a onglets "Systeme - Parametres" : Ecran
  (resolution : modes VGA et VESA de la carte, appliquee tout de suite
  par WINSETSCREENMODE de PMWIN, puis gardee si elle est confirmee :
  OS2.INI, PM_Display, RESOLUTION = LxHxB ; Capacites : BIOS VESA),
  Confirmations (suppression d'un dossier, d'un fichier, arret), Titre
  (objet de meme nom : numero ou avertissement), Fenetre (objet deja
  ouvert : fenetre existante ou nouvelle), Entree (delai du double clic,
  boutons inverses), Logo (au demarrage), General (couleur du bureau).
  Les reglages sont dans OS2.INI (application PMSHELL).
  Carnet "Souris - Parametres" (objet Souris) : Minutage (curseurs du
  double clic, avec zone d'essai, et de la vitesse de deplacement :
  MouSetScaleFact, MouSetThreshold), Configuration (droitier, gaucher),
  Affectations (liste des fenetres : bouton 3 ou double clic du bouton 1
  sur le bureau ; menus : bouton 2 ou Maj + bouton 1 ; glisser : bouton
  2 ou bouton 1), Pointeurs (taille, couleurs : WINSETPOINTERSTYLE de
  PMWIN), Comete (pointeur comete), General (titre). Un seul carnet de
  parametres est ouvert a la fois.

  Arret : apres confirmation, les fichiers sont ecrits (DosShutdown), puis
  l'ordinateur est mis hors tension (KrnDiskCtl 16, ACPI) ; sinon
  l'ecran indique que l'ordinateur peut etre eteint ; Ctrl+Alt+Suppr
  redemarre alors l'ordinateur. }

Const
  { messages }
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_ACTIVATE = $000D;
  WM_SETFOCUS = $000F; WM_COMMAND = $0020; WM_SYSCOMMAND = $0021; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_CONTROL = $0030; WM_DRAWITEM = $0037;
  WM_VSCROLL = $0031; WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
  WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075; WM_BUTTON2CLICK = $0416;
  WM_CHAR = $007A; WM_REQUEST = $1001;
  WM_LANGRELOAD = $1002;            { carnet : reconstruit apres un changement de langue }
  SC_CLOSE = $8004;
  { styles et fenetres }
  WS_VISIBLE = $80000000; WS_MINIMIZED = $01000000;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_VERTSCROLL = $40;
  FID_VERTSCROLL = $8006; FID_CLIENT = $8008;
  HWND_DESKTOP = 1; HWND_TOP = 3; HWND_BOTTOM = 4;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_RESTORE = $1000;
  QW_PARENT = 5; QWL_STYLE = -2;
  WC_LISTBOX = $FFFF0007;
  LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_ENTER = 5;
  SBM_SETSCROLLBAR = $01A0; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4; SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  MBID_OK = 1; MBID_YES = 6;
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30;
  MB_ERROR = $40; MB_MOVEABLE = $4000;
  { clavier }
  WM_SYSVALUECHANGED = $002D;
  KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40; KC_CHAR = 1;
  VK_BACKSPACE = 5; VK_NEWLINE = 8; VK_ESC = $0F; VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13;
  VK_HOME = $14; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_DELETE = $1B;
  VK_ENTER = $1E; VK_F1 = $20; VK_F5 = $24; VK_F10 = $29;
  { couleurs }
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_DARKPINK = 11; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  DRO_FILL = 1; DRO_OUTLINE = 2;
  { vues et objets }
  CW = 112; CH = 80;
  { seuil d'un glisser (pixels) : un double-clic un peu tremble, ou la souris
    absolue de VirtualBox, ne doit pas deplacer l'objet }
  DragMin = 10;
  VK_DESK = 0; VK_SYS = 1; VK_DRIVES = 2; VK_DIR = 3; VK_VIEWER = 4; VK_LIST = 5;
  IC_FOLDER = 0; IC_SYSTEM = 1; IC_DRIVES = 2; IC_PROGRAM = 3; IC_CMD = 4; IC_BATCH = 5; IC_FILE = 6;
  IC_CDROM = 7; IC_DISK = 8; IC_SHUTDOWN = 9; IC_WINLIST = 10; IC_INFO = 11; IC_HELP = 12;
  IC_TEMPL = 13; IC_SHRED = 14; IC_SETUP = 15; IC_SCREEN = 16; IC_MOUSE = 17; IC_PALETTE = 18;
  OB_SYS = 1; OB_DRIVES = 2; OB_CMD = 3; OB_SHUTDOWN = 4; OB_WINLIST = 5; OB_INFO = 6; OB_HELP = 7;
  OB_DIR = 8; OB_EXE = 9; OB_BATCH = 10; OB_DATA = 11; OB_TEMPLATES = 12; OB_SHRED = 13;
  OB_TPLDIR = 14; OB_TPLDATA = 15; OB_TPLCMD = 16; OB_SETUP = 17; OB_SYSSET = 18; OB_MOUSE = 19; OB_COLORS = 20;
  OB_CMDWIN = 21; OB_LANG = 22; IC_LANG = 19; OB_COUNTRY = 23; IC_GLOBE = 20;
  OB_GAMES = 24; OB_GAME = 25; IC_CARDS = 21; IC_CHESS = 22; IC_TILES = 23;
  OB_MMFOLDER = 26; OB_SOUND = 27; IC_AUDIO = 24; IC_WAVE = 25; IC_HARDWARE = 26;
  OB_DOSFS = 28; OB_DOSWIN = 29; IC_TASKMGR = 27; IC_WEB = 28;
  OB_DEVKIT = 30; IC_PASDEV = 29;
  OB_PRODUCT = 31; IC_CALC = 30; IC_EXPLORER = 31; IC_SUDOKU = 32; IC_NOTATOR = 33; OB_SONG = 32; IC_OTHELLO = 34;
  IC_TILEMAN = 35; IC_HEX2048 = 36; IC_BACKGAM = 37; IC_POKER = 38; IC_BILLARD = 39; IC_CHECKERS = 40;
  IC_YAHTZEE = 41; IC_BATTLE = 42; IC_POWER4 = 43; IC_SOKOBAN = 44;
  IC_BACCARAT = 45; IC_HANOIS = 46; IC_BABY = 47; IC_421 = 48; IC_CENTIPED = 49; IC_OUTLINK = 50; IC_PAINT = 51; OB_IMAGE = 33;
  IC_WORDIUM = 52; OB_WORDDOC = 34; IC_EXCELSIOR = 53; OB_XLSDOC = 35;
  IC_ASTEROID = 54; IC_BADUGI = 55; IC_TTT = 56; IC_BASEBALL = 57; IC_EXCAVAT = 58; IC_PINBALL = 59;
  IC_BARBU = 60; IC_BREAKOUT = 61; IC_BATAILLE = 62; IC_INVADERS = 63;
  IC_FREECELL = 64; IC_MISSILE = 65; IC_L25 = 66; IC_GETSRC = 67;
  IC_MP3PLAY = 68; OB_MP3 = 36;
  OB_LEISURE = 37; IC_ASTRO = 69; IC_DREAMS = 70; IC_CROSS = 111; IC_GSODOKU = 112; IC_MAZE = 113; IC_FRACTAL = 114;
  IC_NC = 115; IC_TRANSLAT = 116;
  OB_SCIENCE = 38; IC_TELESCOPE = 71; IC_PLANETSIM = 72; IC_HEART = 73; IC_ELEMENTS = 74; IC_CHEMDRAW = 75;
  IC_CRM = 76; IC_ACCOUNT = 77; IC_ACRODOC = 78; IC_NEWS = 79; IC_PRESENT = 80;
  OB_HTML = 39; OB_TEXT = 40; IC_NOTEPAD = 81; IC_DEBUGGER = 82;
  OB_NETTOOLS = 41; IC_FTPCLI = 83; IC_SSHCLI = 84; IC_MSTSC = 85; IC_BUBBLE = 86;
  IC_BLACKJAK = 87; IC_BLOX = 88; IC_GOLF = 89; IC_FROGGER = 90; IC_HANGMAN = 91; IC_LIGHTS = 92;
  IC_VIRTUAL = 93; IC_LUNAR = 94; IC_BOSTON = 95; IC_CANNONBA = 96; IC_BINGO = 97; IC_CRAPS = 98;
  IC_ROULETTE = 99; IC_XIANGQI = 100; IC_TTT3D = 101; IC_PATIENCE = 102; IC_PLOMBIER = 103;
  IC_SVNCLI = 104; IC_GITCLI = 105; IC_WEBSRV = 106; IC_WEBDEV = 107;
  IC_SQLDEV = 108; IC_PFLOW = 109; IC_VP = 110; IC_UPADMIN = 117; IC_RDPSRV = 118; IC_MIGTOOLS = 119;
  IC_SSHSRV = 120; IC_ARCHITEC = 121; IC_SOCCER = 122; IC_LOTO747 = 123; IC_ANAGRAM = 124; IC_AVIA1942 = 125; IC_KENO = 126; IC_LODERUN = 127; IC_ARRAYP = 128;
  IC_MARSIEN = 129; IC_CORELDRW = 130; IC_PSP = 131;
  { dossier Outils IA : Python 3, Sumy (resume), Agent conversationnel }
  OB_AITOOLS = 42; IC_PYTHON = 132; IC_SUMY = 133; IC_AGENTIA = 134;
  { dossier Technologie : Soufflerie (AVIONIX) et VCCTL (CIMENT-0) }
  OB_TECHNO = 43; IC_SOUFFLE = 135; IC_VCCTL = 136;
  { dossier Science : Histoire (dictionnaire des dates, gladir.com) }
  IC_HISTORY = 137;
  { dossier Technologie : ChairGun et COMSOL (BALLISTICS-0), OpenVSP (AVIONIX),
    CEMGEMS (CIMENT-0) }
  IC_CHAIRGUN = 138; IC_COMSOL = 139; IC_OPENVSP = 140; IC_CEMGEMS = 141;
  { dossier Science : Math (MATHEMATICA.PAS du depot MATHIX) }
  IC_MATH = 142;
  { Outils reseau : Client IRC (APPS/IRCCLI.PAS) }
  IC_IRCCLI = 143;
  { Outils reseau : Client Usenet (APPS/NNTPCLI.PAS) }
  IC_NNTPCLI = 144;
  { Outils reseau : Client Gopher (APPS/GOPHERCL.PAS) }
  IC_GOPHERCL = 145;
  { Developer Kit : GW-BASIC (APPS/GWBASIC.PAS, depot GWBASIC-0) }
  IC_GWBASIC = 146;
  { Developer Kit : Pascal/4 Developer (APPS/P4DEV.PAS, EDI de PASCAL4) }
  IC_P4DEV = 147;
  { Developer Kit : SolderRun-BPM (APPS/SOLDERUN.PAS, SR.PAS de CloneDRAW) }
  IC_SOLDERUN = 148;
  { Systeme OS2-Zero : ScanDisk (port PM de SCANDISK.PAS de Pasdows 95) }
  IC_SCANDISK = 149;
  { Systeme OS2-Zero : Formatage (FORMATER.PAS) et Copie de disque
    (COPYDISK.PAS) ; dossier Lecteurs : lecteur de disquettes A: }
  IC_FORMATER = 150; IC_COPYDISK = 151; IC_FLOPPY = 152;
  { Systeme OS2-Zero : Partitionnement des disques (FDISKPM.PAS) ;
    Developer Kit : Test de charge (APPS/PMETER.PAS de DEV-COOLS) }
  IC_FDISKPM = 153; IC_PMETER = 154;
  { Productivite : visionneuse de metafichiers (PICVIEW.PAS) ;
    Developer Kit : REXX sous Presentation Manager (APPS/PMREXX.PAS) }
  IC_PICVIEW = 155; IC_PMREXX = 156;
  { Systeme OS2-Zero : tampon de tracage (TRACEFMT.PAS) et livres .INF
    (APPS/VIEW.PAS) ; Developer Kit : QBasic (APPS/QBASIC.PAS) }
  IC_TRACEFMT = 157; IC_VIEW = 158; IC_QBASIC = 159;
  { Multimedia : Manette de jeu (MANETTE.PAS, pilote GAMEPAD.DLL) }
  IC_MANETTE = 160;
  { Multimedia : Camera (WEBCAM.PAS, pilote CAMERA.DLL) }
  IC_CAMERA = 161;
  { Jeux : Globule blanc (GLOBULE.PAS) et Statistiques de jeu (GAMESTAT.PAS) }
  IC_GLOBULE = 162; IC_GAMESTAT = 163;
  { Outils reseau : Messagerie Telegram (APPS/TELEGRAM.PAS) et
    Configuration TCP/IP (TCPCFG.PAS) ; Jeux : Maitre des mots (MAITMOTS.PAS) }
  IC_TELEGRAM = 164; IC_TCPCFG = 165; IC_MAITMOTS = 166;
  { Outils reseau : Serveur de jeux (APPS/GAMESRV.PAS) }
  IC_GAMESRV = 167;
  { Jeux : Bataille de chars (CHARS.PAS) }
  IC_CHARS = 168;
  { Loisirs : Test de conduite (VOITURE.PAS) }
  IC_VOITURE = 169;
  { Loisirs : Flight, simulateur de vol (APPS/FLIGHT.PAS, depot AVIONIX) }
  IC_FLIGHT = 170;
  { Science : StormView, visionneuse de radar meteo (APPS/STORMVW.PAS, depot
    METEOPOLIS) et Statistiques de temperature (APPS/TEMP.PAS) }
  IC_STORMVW = 171; IC_TEMP = 172;
  { Jeux : Croque-Bonbons (PCMAN.PAS), Dominos (DOMINO.PAS), Quilles
    (BOWLING.PAS), Maitre du code (MASTERMD.PAS), Trappe de souris
    (MOUSETRP.PAS) et Immopolis (MONOPOLY.PAS) }
  IC_PCMAN = 173; IC_DOMINO = 174; IC_BOWLING = 175; IC_MASTERMD = 176;
  IC_MOUSETRP = 177; IC_IMMOPOL = 178;
  { Jeux : Histoire de petite ferme (FERME.PAS), ferme en 3D }
  IC_FERME = 179;
  { Jeux : Mon Zoo (ZOO.PAS), gestion d'un zoo en 3D isometrique }
  IC_ZOO = 180;
  { Jeux : Les Smilings (SMILINGS.PAS, 7iles), sauvetage de petits
    personnages souriants }
  IC_SMILING = 181;
  { Jeux : Imperium (IMPERIUM.PAS), strategie 4X au tour par tour sur
    une carte hexagonale }
  IC_IMPERIUM = 182;
  { Jeux : Les jeux d'hiver (WINTER.PAS), sports d'hiver en plusieurs
    epreuves }
  IC_WINTER = 183;
  { Jeux : Viveo (VIVEO.PAS), simulateur de vie : une famille, sa maison,
    ses besoins, ses relations et sa carriere }
  IC_VIVEO = 184;
  { Jeux : Lorenzo (LORENZO.PAS), plateformes a defilement horizontal,
    8 mondes de 4 niveaux }
  IC_LORENZO = 185;
  { Jeux : ZeroSpace (SPACE.PAS), combat de vaisseaux dans une arene sans
    friction, seul contre des robots ou en ligne }
  IC_SPACE = 186;
  { Jeux : L'Apocalypse des Smilings (APOCAL.PAS), jeu de tir a la premiere
    personne a la peinture : le pere Noel bleu contre les Smilings }
  IC_APOCAL = 187;
  { Multimedia : Convertisseur de format video (APPS/ANYMP4.PAS, portage
    d'ANYMP4.PAS du depot FFMPEG-0) : deux pellicules et une fleche }
  IC_CONVVID = 188;
  { Multimedia : Visionneuse video (APPS/VIDPLAY.PAS) : un moniteur dont
    l'ecran porte le triangle de lecture }
  IC_VIDPLAY = 189;
  { Multimedia : Compteur de decibels (DBMETER.PAS) : un sonometre (micro
    en boule, afficheur vert, barres de niveau) }
  IC_DBMETER = 190;
  { Developer Kit : Zero C# Developer (APPS/CSDEV.PAS, EDI du compilateur
    Zero C# CSC.EXE) : une fenetre d'editeur et la pastille violette du
    diese }
  IC_CSDEV = 191;
  { Systeme OS2-Zero : Grep pour OS2Zero (APPS/ZGREP.PAS, recherche de
    texte dans les fichiers) : deux pages de texte et une loupe dont le
    verre montre une ligne trouvee surlignee en jaune }
  IC_ZGREP = 192;
  { Productivite : Calendrier (CALENDAR.PAS) : une page de calendrier
    a spirales, bandeau rouge et grille des jours, le jour courant en
    bleu }
  IC_CALENDAR = 193;
  { Productivite : Horloge (HORLOGE.PAS) : un cadran rond a aiguilles,
    graduations des heures et trotteuse rouge }
  IC_HORLOGE = 194;
  { Systeme OS2-Zero : Editeur Hex (APPS/HEXEDIT.PAS) : une page dont
    la colonne d'octets (blocs bleus) suit une colonne de texte, un
    octet mis en evidence }
  IC_HEXEDIT = 195;
  { Systeme OS2-Zero : Bash plein ecran et Bash en fenetre (BASH.PAS,
    portage du sh de LINUX-0) : un ecran de terminal noir avec l'invite
    verte $_ }
  OB_BASHFS = 44; OB_BASHWIN = 45; IC_BASH = 196;
  { Systeme OS2-Zero : Archive compresse (APPS/ARCHIVE.PAS) : une boite
    d'archives beige serree par une sangle et une boucle, des feuilles qui
    en sortent ; OB_ARCFILE : un fichier d'archive (.ZIP, .ARJ, .LZH...)
    d'un dossier, ouvert par ARCHIVE.EXE }
  IC_ARCHIVE = 197; OB_ARCFILE = 46;
  { Outils reseau : Client Torrent (APPS/TORRENT.PAS) : trois pairs bleus
    relies en triangle et une fleche verte qui descend vers un plateau
    (le fichier recu par morceaux) }
  IC_TORRENT = 198;
  { Jeux : Hockey - La ligne nationale de l'Arctique (HOCKEY.PAS) : glace
    blanche bordee de bleu, ligne rouge, deux batons croises et la
    rondelle noire }
  IC_HOCKEY = 199;
  { Developer Kit : Zero Node.js Developer (APPS/NODEDEV.PAS, EDI de
    NODE.EXE, NPM.EXE et NPX.EXE) : hexagone vert portant JS en blanc }
  IC_NODEDEV = 200;
  { Systeme OS2-Zero : Cleorium (CLEORIUM.PAS, gestionnaire de mots de
    passe, bases KeePass) : cadenas jaune ; Emulateur NES (NES.PAS) :
    manette grise a croix noire et boutons rouges }
  IC_CLEORIUM = 201; IC_NES = 202;
  { Systeme OS2-Zero : Emulateur PS1 (PS1.PAS, console PlayStation) :
    console grise vue de dessus (couvercle rond du lecteur avec un
    disque, deux boutons, voyant vert, cordon) }
  IC_PS1 = 203;
  { Systeme OS2-Zero : DOS a partir de A: (DOS_STARTUP_DRIVE=A:, un vrai
    DOS demarre de la disquette dans la machine virtuelle) : disquette
    3,5 pouces bleue (volet metallique, etiquette) devant une invite A> }
  OB_DOSA = 60; IC_DOSBOOT = 230;
  { Multimedia : Graveur CD/DVD (GRAVEUR.PAS, images ISO et BIN/CUE,
    gravure par KrnDiskCtl 23/24) : disque argente aux reflets colores
    et flamme orange }
  IC_GRAVEUR = 250;
  { Systeme OS2-Zero : WIN-OS/2 plein ecran et WIN-OS/2 en fenetre
    (WINOS2.EXE, programmes Windows 3.x au format NE, sessions isolees) :
    petite fenetre de style Windows 3.1 (titre bleu fonce, barre de
    menus, icones de groupe) ; plein ecran : la meme dans un moniteur }
  OB_WINOS2FS = 61; OB_WINOS2WIN = 62; IC_WINOS2FS = 231; IC_WINOS2WIN = 232;
  { Systeme OS2-Zero : Zero PowerSheller plein ecran et en fenetre
    (ZPSHELL.PAS, interpreteur de commandes a objets) : ecran de console
    bleu fonce dans un cadre gris, chevron > et curseur gris clair }
  OB_ZPSFS = 63; OB_ZPSWIN = 64; IC_ZPSHELL = 233;
  WC_COMBOBOX = $FFFF0002; CBS_DROPDOWNLIST = 4; CBS_OWNERDRAW = $0100;
  VK_TEMPL = 6; VK_SETUP = 7; VK_NOTE = 8; VK_GAMES = 9; VK_MM = 10; VK_DEVKIT = 11; VK_PRODUCT = 12;
  VK_LEISURE = 13; VK_SCIENCE = 14; VK_NETTOOLS = 15; VK_AITOOLS = 16; VK_TECHNO = 17;
  { controles du carnet des parametres }
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; SS_TEXT = 1; SS_GROUPBOX = 2;
  WS_GROUP = $00010000; WS_TABSTOP = $00020000;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1; LN_SELECT = 1;
  SV_SWAPBUTTON = 0; SV_DBLCLKTIME = 1;
  NbTabs = 8;              { carnet Systeme ; carnet Souris : 6 onglets }
  WC_ENTRYFIELD = $FFFF0006; ES_AUTOSCROLL = 4; ES_MARGIN = 8; WM_BUTTON3CLICK = $0419;
  ShadowApp = 'PMSHELL_RACCOURCIS';
  { commandes des menus }
  CM_OPEN = 100; CM_REFRESH = 101; CM_ARRANGE = 102; CM_WINLIST = 103; CM_INFO = 104; CM_SHUTDOWN = 105;
  CM_HELP = 106; CM_PROPS = 107; CM_DELETE = 108; CM_CLOSE = 109; CM_PARENT = 110; CM_CMDHERE = 111;
  CM_SHADOW = 112; CM_CREATE = 113; CM_SETTINGS = 114; CM_TASKMGR = 115; CM_BROWSER = 116;
  CM_EXPLORER = 117; CM_NEWDIR = 118; CM_NEWTXT = 119; CM_NEWHTML = 120;
  CM_NEWBMP = 121; CM_NEWCMD = 122; CM_CUT = 123; CM_COPY = 124; CM_PASTE = 125; CM_SELALL = 126;
  CM_RENAME = 127; CM_EDIT = 128; CM_EXPLHERE = 129; CM_PASTESH = 130; CM_CMDITEM = 131; CM_SELINV = 132;
  CM_SORTNONE = 133; CM_SORTALPHA = 134; CM_SORTCAT = 135; MIA_CHECKED = $2000;
  { menu d'un lecteur (comme Check disk, Format disk, Copy disk de Warp) }
  CM_CHKDISK = 136; CM_FMTDISK = 137; CM_COPYDISK = 138;
  { banderole des trophees du dossier Jeux (GAMERS.DLL) }
  CM_BANEXP = 139; CM_BANIMP = 140; CM_BANSTAT = 141;
  BanHt = 44; GameStatPath = 'C:\GAMESTAT.EXE';
  { presse-papiers des objets : memoire partagee de l'Explorateur OS2-Zero
    (+0 : 1 copier, 2 couper ; +4 : nombre ; +16 : chemins ; +32768 : texte) }
  ClipName = '\SHAREMEM\EXPLORER.CLP'; ClipSz = 65536; ClipTxt = 32768;
  FCF_DLGBORDER = $100; BS_DEFAULT = $400; EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  VK_TAB = 6; VK_BACKTAB = 7; VK_F2 = $21; MB_YESNOCANCEL = 5; MBID_NO = 7; MBID_CANCEL = 2;
  MIA_DISABLED = $4000; MAXSEL = 256;

Type
  { objet d'une vue (icone) }
  TItem = Record
    Use, View, Icon, Obj, X, Top, Size, Shadow, Mark : LongInt;
    Name : String[47];
    Path : String[127];
  End;
  PItem = ^TItem;
  { vue : bureau, dossier, visionneuse, liste des fenetres }
  TView = Record
    Use, Kind, Frame, Client, Sel, Top, Max, List, Hidden, Stamp : LongInt;
    Path, Title : String[127];
  End;
  PView = ^TView;
  { entree d'un repertoire avant le tri : cle "0nom" (repertoire) ou
    "1nom" (fichier), taille }
  TEnt = Record
    Size : LongInt;
    Key : String[48];
  End;
  PEnt = ^TEnt;
  { tables du tri des objets (allouees a la taille voulue) }
  TLongs = Array[0..16383] Of LongInt;
  PLongs = ^TLongs;
  TStrs = Array[0..4095] Of String;
  PStrs = ^TStrs;

Var
  Hab, Hmq, Desk, MenuH, Creating, ScrW, ScrH, Dummy, I : LongInt;
  { vues }
  ViewBuf, ViewCap, Stamp : LongInt;   { vues : table qui grandit }
  { objets }
  ItemBuf, ItemCap : LongInt;          { objets : table qui grandit }
  { glisser }
  DragItem, DragX0, DragY0, DragIX, DragITop, Dragging, MenuView, MenuItem : LongInt;
  { tampons }
  NameZ, NameZ2, ArgBuf, FailBuf : Array[0..511] Of Byte;
  ShieldOk : LongInt;
  MenuTpl : Array[0..2047] Of Byte;
  MenuLen, MenuCnt : LongInt;
  MenuSubHdr, MenuSubOuter : LongInt;     { sous-menu en cours (Nouveau) }
  { objets choisis (menu contextuel, Ctrl+C...) }
  SelK : Array[0..MAXSEL - 1] Of LongInt;
  SelN : LongInt;
  { presse-papiers : objets du systeme et raccourcis (creent un raccourci
    au Coller) ; valides tant que le texte du presse-papiers est le meme }
  ObjN, ObjHash, ObjMode : LongInt;
  ObjName : Array[0..31] Of String[47];
  ObjTarget : Array[0..31] Of String[127];
  ObjCont : Array[0..31] Of String[127];
  { boite Renommer }
  RnFr, RnCl, RnEd, RnOkB, RnCaB, RnEnd, RnH : LongInt;
  RnReg : Boolean;
  { Securite d'OS/2 (Ctrl+Alt+Suppr) : boite, ecran verrouille }
  SecFr, SecCl, SecEnd, LockH : LongInt;
  SecReg, SecOpen, Locked : Boolean;
  RnLabel : String;
  PendSingle : LongInt;                    { clic sur un objet d'un choix multiple }
  FindBuf : Array[0..4095] Of Byte;
  FileBuf : Array[0..4095] Of Byte;
  EntBuf, EntCap : LongInt;            { entrees d'un repertoire (tri) }
  { glisser-deposer entre les vues }
  DSrc, DBtn, DActive, DX0, DY0, NoMenu : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  I2 : LongInt;
  WlSess : Array[0..31] Of LongInt;   { liste des fenetres : sessions }
  WlViews, WlNS : LongInt;
  { parametres du systeme (OS2.INI, application PMSHELL) }
  DeskColor : LongInt;                     { couleur du fond du bureau (RVB) }
  CfgConf : Array[0..2] Of LongInt;        { confirmer : dossier, objet, arret }
  CfgTitle, CfgWin, CfgLogo, CfgDbl, CfgSwap, CfgClr : LongInt;
  { souris : vitesse (0 a 8), correspondances, pointeur, comete }
  CfgSpeed, CfgMapList, CfgMapMenu, CfgMapDrag, CfgPtrBig, CfgPtrInv, CfgComet, CfgCometLen : LongInt;
  MouseTitle : String[40];
  MouH : LongInt;                          { handle de MOUCALLS (echelle, seuils) }
  { carnet : genre (0 Systeme, 1 Souris), curseurs dessines, cadres }
  NbKind, SlN, SlDrag, GbN, TestOn, UndoDbl, UndoSpeed : LongInt;
  SlX, SlY, SlW, SlCnt, SlVal, SlId : Array[0..3] Of LongInt;
  GbX, GbY, GbW, GbH : Array[0..3] Of LongInt;
  GbS : Array[0..3] Of String[32];
  { carnet des parametres }
  NbClient, NbTab, NbN, NbModeN, LogoH : LongInt;
  NbCtl : Array[0..31] Of LongInt;
  NbLblN : LongInt;
  NbLblX, NbLblY : Array[0..15] Of LongInt;
  NbLblS : Array[0..15] Of String[60];
  NbMW, NbMH, NbMB : Array[0..127] Of LongInt;
  DeskDir : String[40];               { repertoire du bureau (C:\DESKTOP ou D:\DESKTOP) }
  { GAMERS.DLL (statistiques du joueur), chargee a l'ouverture du dossier
    Jeux ; elle reste ensuite en memoire }
  BanMod, FnBanSerial, FnBanTroph, FnBanPlayer, FnBanLaunched, FnBanExport, BanSerial : LongInt;
  CfgIn, CfgOut : Array[0..8191] Of Byte;  { CONFIG.SYS (onglet Langue) }
  { carnet Pays : valeurs (PM_National) et copie a l'ouverture (Annuler) }
  NatN, UndoN : Array[0..6] Of LongInt;
  NatS, UndoS : Array[0..7] Of String[8];
  CountryTitle : String[40];
  NbBusy : LongInt;

{ --- DOSCALLS.DLL --- }
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function KDiskCtl(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
Function DosFSAttach(PDev, PFsd, PData, CbData, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSAttach(PDev, Ordinal, Level, PBuf, PCb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(IStart, ILast, PBuf, CbBuf : LongInt) : LongInt; External 'DOSCALLS';
Function DosShutdown(Reserved : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCtryInfo(Cb, Pcc, Pci, PcbActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCopy(PSrc, PDst, Opt : LongInt) : LongInt; External 'DOSCALLS';
Function DosMove(POld, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocSharedMem(PPb, PName, Cb, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, D, Fmt, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function KSetEnv(PName, PValue : LongInt) : LongInt; External 'DOSCALLS' Name 'SetEnvironmentVariableA';

{ --- PMWIN.DLL --- }
Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinShowWindow(H, Show : LongInt) : LongInt; External 'PMWIN';
Function WinIsWindowVisible(H : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HDesk, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HDesk, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HDesk : LongInt) : LongInt; External 'PMWIN';
Function WinScrollWindow(H, Dx, Dy, PScroll, PClip, Hrgn, PUpd, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HDesk, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetCp(Hmq, Cp : LongInt) : LongInt; External 'PMWIN';
Function KTrapCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(HPar, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindow(H, Cmd : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowULong(H, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom, HTo, P, N : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromPoint(HPar, P, Ch : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowULong(H, Ix, V : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetSysColors(HD, O, F, C1, N, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, T : LongInt) : LongInt; External 'PMWIN';
Function WinSuspendScreen : LongInt; External 'PMWIN' Name 'WINSUSPENDSCREEN';
Function WinResumeScreen : LongInt; External 'PMWIN' Name 'WINRESUMESCREEN';
Function WinQueryScreenTaken : LongInt; External 'PMWIN' Name 'WINQUERYSCREENTAKEN';
Function WinSetScreenMode(W, H, Bits : LongInt) : LongInt; External 'PMWIN' Name 'WINSETSCREENMODE';
Function WinQueryScreenMode(P : LongInt) : LongInt; External 'PMWIN' Name 'WINQUERYSCREENMODE';
Function WinSetSysValue(HD, Ix, V : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinInitShield(Hab, Hmq : LongInt) : LongInt; External 'PMVIOP' Name 'WININITSHIELD';
Function WinCreateConsole(Own, PTitle, Fl, PH : LongInt) : LongInt; External 'PMVIOP' Name 'WINCREATECONSOLE';
Function VioQueryModes(I, P : LongInt) : LongInt; External 'VIOCALLS' Name 'VIOQUERYMODES';
Function VioQueryVbe(P : LongInt) : LongInt; External 'VIOCALLS' Name 'VIOQUERYVBE';
Function WinSetPointerStyle(Size, Inv, Comet : LongInt) : LongInt; External 'PMWIN' Name 'WINSETPOINTERSTYLE';
Function MouOpen(PDrv, PHmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouSetScaleFact(PScale, Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouSetThreshold(PThr, Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouGetNumButtons(PCount, Hmou : LongInt) : LongInt; External 'MOUCALLS';

{ --- PMGPI.DLL --- }
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';

{ --- PMMERGE.DLL (profil de l'utilisateur) --- }
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function PrfQueryProfileSize(H, A, K, P : LongInt) : LongInt; External 'PMMERGE';

{ --- VIOCALLS.DLL, KBDCALLS.DLL (ecran d'arret) --- }
Function VioWrtCharStrAtt(PStr, Cb, Row, Col, PAttr, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioScrollUp(Top, Left, Bot, Right, N, PCell, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetCurPos(Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function KbdCharIn(PInfo, Wait, Hkbd : LongInt) : LongInt; External 'KBDCALLS';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Function RdL(A : LongInt) : LongInt;
Type PLong = ^LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure WrL(A, V : LongInt);
Type PLong = ^LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdB(A : LongInt) : LongInt;
Type PByte = ^Byte;
Var Q : PByte;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrB(A, V : LongInt);
Type PByte = ^Byte;
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Function GetZ(A : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := ''; K := 0;
  If A <> 0 Then
    While (K < 255) And (RdB(A + K) <> 0) Do
    Begin
      S := S + Chr(RdB(A + K));
      Inc(K);
    End;
  GetZ := S;
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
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

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

Function Mk2(A, B : LongInt) : LongInt;
Begin
  Mk2 := (A And $FFFF) Or (B Shl 16);
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

{ valeur signee de 16 bits }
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

Function AbsI(A : LongInt) : LongInt;
Begin
  If A < 0 Then AbsI := -A Else AbsI := A;
End;

Function GetEnvS(N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

Function FileExists(S : String) : Boolean;
Var Info : Array[0..63] Of Byte;
Begin
  FileExists := DosQueryPathInfo(Z(S), 1, LongInt(@Info), 64) = 0;
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then ExtOf := UpStr(Copy(S, K + 1, 255)) Else ExtOf := '';
End;

Function Comspec : String;
Var S : String;
Begin
  S := GetEnvS('COMSPEC');
  If (S = '') Or (Pos('PMSHELL', UpStr(S)) > 0) Then S := 'C:\CMD.EXE';
  Comspec := S;
End;

{ Gestionnaire des taches (TASKMGR.EXE) : racine de C: ou repertoire de
  l'interpreteur de commandes ; '' s'il est absent }
Function TaskMgrPath : String;
Var S : String;
Begin
  TaskMgrPath := '';
  If FileExists('C:\TASKMGR.EXE') Then TaskMgrPath := 'C:\TASKMGR.EXE'
  Else
  Begin
    S := Comspec;
    While (S <> '') And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
    If (S <> '') And FileExists(S + 'TASKMGR.EXE') Then TaskMgrPath := S + 'TASKMGR.EXE';
  End;
End;

{ Navigateur Web (BROWSER.EXE) : memes emplacements que TASKMGR.EXE }
Function BrowserPath : String;
Var S : String;
Begin
  BrowserPath := '';
  If FileExists('C:\BROWSER.EXE') Then BrowserPath := 'C:\BROWSER.EXE'
  Else
  Begin
    S := Comspec;
    While (S <> '') And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
    If (S <> '') And FileExists(S + 'BROWSER.EXE') Then BrowserPath := S + 'BROWSER.EXE';
  End;
End;

{ Pascal Developer (PASDEV.EXE, dossier Developer Kit) : memes emplacements }
Function PasDevPath : String;
Var S : String;
Begin
  PasDevPath := '';
  If FileExists('C:\PASDEV.EXE') Then PasDevPath := 'C:\PASDEV.EXE'
  Else
  Begin
    S := Comspec;
    While (S <> '') And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
    If (S <> '') And FileExists(S + 'PASDEV.EXE') Then PasDevPath := S + 'PASDEV.EXE';
  End;
End;

{ Calculatrice (CALC.EXE, dossier Productivite) : memes emplacements }
Function CalcPath : String;
Var S : String;
Begin
  CalcPath := '';
  If FileExists('C:\CALC.EXE') Then CalcPath := 'C:\CALC.EXE'
  Else
  Begin
    S := Comspec;
    While (S <> '') And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
    If (S <> '') And FileExists(S + 'CALC.EXE') Then CalcPath := S + 'CALC.EXE';
  End;
End;

{ Explorateur OS2-Zero (EXPLORER.EXE, dossier Productivite et menu du bureau) }
{ Paint (PAINT.EXE, dossier Productivite) : memes emplacements }
Function PaintPath : String;
Var S : String;
Begin
  PaintPath := '';
  If FileExists('C:\PAINT.EXE') Then PaintPath := 'C:\PAINT.EXE'
  Else
  Begin
    S := Comspec;
    While (S <> '') And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
    If (S <> '') And FileExists(S + 'PAINT.EXE') Then PaintPath := S + 'PAINT.EXE';
  End;
End;

{ WorDium (WORDIUM.EXE, dossier Productivite) : memes emplacements }
Function WordiumPath : String;
Var S : String;
Begin
  WordiumPath := '';
  If FileExists('C:\WORDIUM.EXE') Then WordiumPath := 'C:\WORDIUM.EXE'
  Else
  Begin
    S := Comspec;
    While (S <> '') And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
    If (S <> '') And FileExists(S + 'WORDIUM.EXE') Then WordiumPath := S + 'WORDIUM.EXE';
  End;
End;

{ Excelsior (EXCELSIO.EXE, dossier Productivite) : memes emplacements }
Function ExcelsiorPath : String;
Var S : String;
Begin
  ExcelsiorPath := '';
  If FileExists('C:\EXCELSIO.EXE') Then ExcelsiorPath := 'C:\EXCELSIO.EXE'
  Else
  Begin
    S := Comspec;
    While (S <> '') And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
    If (S <> '') And FileExists(S + 'EXCELSIO.EXE') Then ExcelsiorPath := S + 'EXCELSIO.EXE';
  End;
End;

Function OutlinkPath : String;
Var S : String;
Begin
  OutlinkPath := '';
  If FileExists('C:\OUTLINK.EXE') Then OutlinkPath := 'C:\OUTLINK.EXE'
  Else
  Begin
    S := Comspec;
    While (S <> '') And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
    If (S <> '') And FileExists(S + 'OUTLINK.EXE') Then OutlinkPath := S + 'OUTLINK.EXE';
  End;
End;

Function ExplorerPath : String;
Var S : String;
Begin
  ExplorerPath := '';
  If FileExists('C:\EXPLORER.EXE') Then ExplorerPath := 'C:\EXPLORER.EXE'
  Else
  Begin
    S := Comspec;
    While (S <> '') And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
    If (S <> '') And FileExists(S + 'EXPLORER.EXE') Then ExplorerPath := S + 'EXPLORER.EXE';
  End;
End;

{ ==================================================================== }
{ Langue du bureau                                                      }
{ ==================================================================== }
{ Les textes du bureau sont ecrits en francais dans ce source (noms des
  objets, menus, carnets, messages) ; ils servent aussi de cles (OS2.INI,
  tri, raccourcis) et ne changent pas. Tr les traduit au moment de les
  afficher, dans la langue LangTr (SET LANGUAGE=, carnet Systeme, onglet
  Langue) : 1 anglais, 2 allemand, 3 espagnol, 4 italien, 5 albanais,
  6 portugais, 7 suedois, 8 danois (page 850), 9 japonais (932),
  10 chinois (1381), 11 coreen (949), 12 russe (866), 13 arabe (864,
  texte en ordre visuel, formes de presentation). Les traductions sont
  ecrites par TOOLS/MKSHELTX.PY (TrIdx : numero du texte francais,
  TrGet : sa traduction). Un texte sans traduction (nom donne par
  l'utilisateur, nom de fichier) est affiche tel quel. }
Var
  LangTr : LongInt;

{ --- debut des traductions du bureau (TOOLS/MKSHELTX.PY) --- }
{ ECRIT PAR TOOLS/MKSHELTX.PY : modifier les textes dans cet outil.
  TrIdx : numero du texte francais S (-1 : sans traduction), par le
  hachage H = (H * 31 + octet) And $FFFF, Mod 512 ; TrGet : texte K
  dans la langue Lg (1 a 14, voir LangTr). }
Function TrIdx(S : String) : LongInt;
Var H, J : LongInt;
Begin
  TrIdx := -1;
  H := 0;
  For J := 1 To Length(S) Do H := (H * 31 + Ord(S[J])) And $FFFF;
  Case H Mod 512 Of
    0 :
      If S = 'Albanie' Then TrIdx := 14
      Else If S = '~Navigateur Web' Then TrIdx := 415;
    2 :
      If S = 'Essai OpenGL' Then TrIdx := 139
      Else If S = 'Navigateur Web' Then TrIdx := 234;
    3 :
      If S = 'Les jeux d'#39'hiver' Then TrIdx := 205
      Else If S = 'Or' Then TrIdx := 247;
    4 :
      If S = 'Astromancie' Then TrIdx := 32
      Else If S = 'Document ~HTML' Then TrIdx := 128;
    9 :
      If S = '~Param'#$8A'tres du syst'#$8A'me...' Then TrIdx := 419;
    11 :
      If S = 'Gestionnaire de p'#$82'riph'#$82'riques' Then TrIdx := 160
      Else If S = 'Royaume-Uni' Then TrIdx := 293
      Else If S = 'd'#$82'verrouiller.' Then TrIdx := 384;
    12 :
      If S = 'Cr'#$82'er un ~raccourci' Then TrIdx := 115
      Else If S = 'Syst'#$8A'me OS2-Zero' Then TrIdx := 326
      Else If S = '~Exporter les statistiques' Then TrIdx := 403;
    14 :
      If S = 'Fen'#$88'tre' Then TrIdx := 145
      Else If S = 'FreeCell' Then TrIdx := 156;
    15 :
      If S = 'Appliquer' Then TrIdx := 24
      Else If S = 'Bingo' Then TrIdx := 52
      Else If S = 'Python 3' Then TrIdx := 282;
    17 :
      If S = '(CMD.EXE et les commandes).' Then TrIdx := 0
      Else If S = 'Immopolis' Then TrIdx := 180
      Else If S = 'Patience' Then TrIdx := 268;
    18 :
      If S = 'Badugi' Then TrIdx := 42
      Else If S = 'Double clic' Then TrIdx := 132
      Else If S = 'Pays-Bas' Then TrIdx := 271
      Else If S = '~Formater le disque...' Then TrIdx := 406;
    19 :
      If S = '~Importer les statistiques...' Then TrIdx := 409;
    20 :
      If S = 'Histoire de petite ferme' Then TrIdx := 177;
    21 :
      If S = 'Notator for OS2-Zero' Then TrIdx := 240;
    22 :
      If S = 'Fen'#$88'tre DOS' Then TrIdx := 146;
    26 :
      If S = '~Modifier (Bloc-notes)' Then TrIdx := 414;
    29 :
      If S = 'Tic-Tac-Toe 3D' Then TrIdx := 336;
    30 :
      If S = 'Dames' Then TrIdx := 121;
    31 :
      If S = 'Ouvert en tant que : Utilisateur' Then TrIdx := 255
      Else If S = 'PhotoEditor' Then TrIdx := 272;
    33 :
      If S = 'Appuyez sur Ctrl+Alt+Suppr pour le' Then TrIdx := 25;
    34 :
      If S = 'Cam'#$82'ra' Then TrIdx := 77
      Else If S = 'Zero C# Developer' Then TrIdx := 366;
    35 :
      If S = 'Verrouiller l'#39'ordinateur' Then TrIdx := 352;
    36 :
      If S = '~Inverser la s'#$82'lection' Then TrIdx := 411;
    38 :
      If S = '24 heures' Then TrIdx := 3;
    39 :
      If S = 'normale (16 x 16)' Then TrIdx := 396;
    40 :
      If S = 'Outlink' Then TrIdx := 254;
    41 :
      If S = 'Astronomie' Then TrIdx := 33;
    42 :
      If S = 'Compteur de d'#$82'cibels' Then TrIdx := 98;
    44 :
      If S = 'Longue' Then TrIdx := 212;
    51 :
      If S = 'Client SSH' Then TrIdx := 90
      Else If S = 'Visionneuse d'#39'images' Then TrIdx := 356;
    53 :
      If S = 'Aide - Pays' Then TrIdx := 10
      Else If S = 'Jaune' Then TrIdx := 188
      Else If S = 'TCP/IP' Then TrIdx := 328;
    54 :
      If S = 'Outils IA' Then TrIdx := 252;
    55 :
      If S = 'Ai~de' Then TrIdx := 13;
    59 :
      If S = 'France' Then TrIdx := 155;
    60 :
      If S = 'Cr'#$82'er un ~autre' Then TrIdx := 114
      Else If S = 'Essai ici' Then TrIdx := 140
      Else If S = 'Grep pour OS2Zero' Then TrIdx := 167;
    61 :
      If S = 'Lights' Then TrIdx := 206;
    62 :
      If S = 'Paint' Then TrIdx := 259;
    64 :
      If S = '~Informations syst'#$8A'me' Then TrIdx := 410;
    66 :
      If S = 'UniPascal Administration' Then TrIdx := 349;
    68 :
      If S = 'Science' Then TrIdx := 298;
    70 :
      If S = 'Glissez un objet sur le broyeur (bouton 2 de la souris) pour le supprimer.' Then TrIdx := 163
      Else If S = 'Mesures' Then TrIdx := 226;
    72 :
      If S = '~Analyser/R'#$82'parer le disque...' Then TrIdx := 399
      Else If S = '~Non tri'#$82 Then TrIdx := 416;
    73 :
      If S = 'Statistiques de jeu non disponibles (GAMERS.DLL absente)' Then TrIdx := 317;
    75 :
      If S = 'Langue des programmes (SET LANGUAGE=) :' Then TrIdx := 196
      Else If S = 'Ma'#$8C'tre du code' Then TrIdx := 223
      Else If S = 'S'#$82'parateur d'#$82'cimal :' Then TrIdx := 301;
    76 :
      If S = 'Horloge' Then TrIdx := 179;
    77 :
      If S = 'Am'#$82'rique latine' Then TrIdx := 17
      Else If S = 'Statistiques de temp'#$82'rature' Then TrIdx := 318;
    79 :
      If S = 'News Master' Then TrIdx := 235;
    80 :
      If S = 'Pointeur com'#$8A'te (tra'#$8C'n'#$82'e du pointeur)' Then TrIdx := 273;
    82 :
      If S = 'Aide du bureau' Then TrIdx := 12
      Else If S = 'Italie' Then TrIdx := 186;
    83 :
      If S = 'Quilles' Then TrIdx := 284;
    87 :
      If S = 'Tours de Hano'#$8B Then TrIdx := 341;
    88 :
      If S = 'Calculatrice' Then TrIdx := 75;
    90 :
      If S = 'Courte' Then TrIdx := 111;
    91 :
      If S = 'C>' Then TrIdx := 70
      Else If S = 'CHAIRGUN' Then TrIdx := 72;
    94 :
      If S = 'BlackJack' Then TrIdx := 53
      Else If S = 'Portugal' Then TrIdx := 276
      Else If S = 'afficher la fen'#$88'tre existante' Then TrIdx := 370;
    96 :
      If S = 'Ordre de la date :' Then TrIdx := 249;
    97 :
      If S = 'Pointeurs' Then TrIdx := 274;
    98 :
      If S = 'CorailDRAW' Then TrIdx := 106;
    99 :
      If S = 'Bash en fen'#$88'tre' Then TrIdx := 45
      Else If S = 'Ouvrir dans l'#39'~Explorateur' Then TrIdx := 257;
    101 :
      If S = 'Longueur de la tra'#$8C'n'#$82'e' Then TrIdx := 213;
    102 :
      If S = 'G'#$82'n'#$82'rateur de Fractal' Then TrIdx := 170;
    103 :
      If S = 'Ann'#$82'e, mois, jour (AAAA/MM/JJ)' Then TrIdx := 21;
    108 :
      If S = 'Liste des fen'#$88'tres' Then TrIdx := 207;
    109 :
      If S = '~Dossier' Then TrIdx := 400;
    111 :
      If S = 'COMSOL' Then TrIdx := 74;
    112 :
      If S = 'Baseball' Then TrIdx := 44;
    116 :
      If S = 'Outils r'#$82'seau' Then TrIdx := 253
      Else If S = 'Titre de l'#39'objet :' Then TrIdx := 340;
    117 :
      If S = 'Vert fonc'#$82 Then TrIdx := 354;
    120 :
      If S = 'Test de conduite' Then TrIdx := 334;
    122 :
      If S = 'Troph'#$82'es de' Then TrIdx := 346;
    124 :
      If S = 'Co~pier le disque...' Then TrIdx := 112
      Else If S = 'D'#$82'cimales :' Then TrIdx := 124
      Else If S = 'OS/2-0  Workplace Shell' Then TrIdx := 243
      Else If S = 'et sert aux programmes lanc'#$82's ensuite' Then TrIdx := 386;
    126 :
      If S = 'Suisse' Then TrIdx := 322;
    128 :
      If S = #$90'checs' Then TrIdx := 134;
    130 :
      If S = 'Golf' Then TrIdx := 165;
    131 :
      If S = 'Commandement des missiles' Then TrIdx := 97;
    133 :
      If S = 'Client IRC' Then TrIdx := 89
      Else If S = 'Maximilien CRM' Then TrIdx := 221
      Else If S = 'Ordinateur verrouill'#$82 Then TrIdx := 248;
    134 :
      If S = 'Aviation de 1942' Then TrIdx := 37
      Else If S = 'Mon Zoo' Then TrIdx := 232;
    136 :
      If S = 'Lecteur MP3' Then TrIdx := 200
      Else If S = 'clic du bouton 3 (milieu)' Then TrIdx := 380;
    137 :
      If S = 'Magenta' Then TrIdx := 215
      Else If S = 'OpenVSP' Then TrIdx := 246;
    140 :
      If S = 'Titre :' Then TrIdx := 339;
    141 :
      If S = 'Tampon de tra'#$87'age' Then TrIdx := 331;
    144 :
      If S = 'Flight' Then TrIdx := 152;
    147 :
      If S = 'Mois, jour, ann'#$82'e (MM/JJ/AAAA)' Then TrIdx := 231;
    148 :
      If S = #$90'tats-Unis' Then TrIdx := 141
      Else If S = 'Menus contextuels :' Then TrIdx := 224;
    150 :
      If S = 'Client SVN' Then TrIdx := 91
      Else If S = 'Pascal Developer' Then TrIdx := 265
      Else If S = 'Rouge' Then TrIdx := 290;
    152 :
      If S = 'CLOCHE.WAV' Then TrIdx := 73;
    153 :
      If S = 'VCCTL - Ciment et b'#$82'ton' Then TrIdx := 351;
    154 :
      If S = 'Bleu' Then TrIdx := 55
      Else If S = 'Bureau' Then TrIdx := 68
      Else If S = 'l'#39'arr'#$88't du syst'#$8A'me' Then TrIdx := 391;
    155 :
      If S = 'la suppression d'#39'un fichier ou d'#39'un raccourci' Then TrIdx := 393;
    156 :
      If S = 'Cannonball' Then TrIdx := 79
      Else If S = 'Soufflerie' Then TrIdx := 312;
    160 :
      If S = 'Ma'#$8C'tre des mots' Then TrIdx := 222
      Else If S = 'et a '#$82't'#$82' verrouill'#$82'.' Then TrIdx := 385;
    162 :
      If S = 'Changer' Then TrIdx := 85
      Else If S = 'grande (32 x 32)' Then TrIdx := 389;
    164 :
      If S = 'Aper'#$87'u :' Then TrIdx := 23;
    170 :
      If S = 'OS/2-0' Then TrIdx := 242
      Else If S = 'largeur x hauteur x nombre de couleurs' Then TrIdx := 394;
    171 :
      If S = 'Client Usenet' Then TrIdx := 93
      Else If S = 'Dossier' Then TrIdx := 131
      Else If S = 'version 0.1' Then TrIdx := 398;
    174 :
      If S = 'Couleurs :' Then TrIdx := 108;
    181 :
      If S = 'Zero QBasic' Then TrIdx := 367;
    182 :
      If S = 'Grenouille' Then TrIdx := 166;
    183 :
      If S = 'Par d'#$82'faut' Then TrIdx := 260
      Else If S = 'Sudoku' Then TrIdx := 320;
    184 :
      If S = 'Fichier de donn'#$82'es' Then TrIdx := 150;
    185 :
      If S = 'Coller' Then TrIdx := 94;
    187 :
      If S = 'Keno' Then TrIdx := 191;
    190 :
      If S = 'Confirmations' Then TrIdx := 102
      Else If S = #$90'diteur Hex' Then TrIdx := 136;
    191 :
      If S = 'Connexion Bureau '#$85' distance' Then TrIdx := 103
      Else If S = 'Espagne' Then TrIdx := 138;
    192 :
      If S = 'Virtualisation' Then TrIdx := 355;
    193 :
      If S = 'bouton 2 (et bouton 1)' Then TrIdx := 377;
    194 :
      If S = 'Globule blanc' Then TrIdx := 164
      Else If S = 'Informations syst'#$8A'me' Then TrIdx := 183;
    195 :
      If S = 'Anglo-saxonnes' Then TrIdx := 20;
    196 :
      If S = 'Taille du pointeur :' Then TrIdx := 330
      Else If S = 'Trappe de souris' Then TrIdx := 343;
    197 :
      If S = 'Annuler' Then TrIdx := 22
      Else If S = 'A~rr'#$88't...' Then TrIdx := 38;
    199 :
      If S = 'C:>' Then TrIdx := 69
      Else If S = 'G'#$82'n'#$82'rateur de mots crois'#$82's' Then TrIdx := 173;
    200 :
      If S = 'Imperium' Then TrIdx := 181;
    201 :
      If S = 'Aide' Then TrIdx := 9
      Else If S = 'Su'#$8A'de' Then TrIdx := 321
      Else If S = 'Technologie' Then TrIdx := 332;
    202 :
      If S = 'Fermer la session...' Then TrIdx := 148
      Else If S = 'Noir' Then TrIdx := 236
      Else If S = 'droitier' Then TrIdx := 382;
    203 :
      If S = 'Mahjongg Solitaire' Then TrIdx := 217
      Else If S = 'Sample Accounting' Then TrIdx := 296
      Else If S = '~Supprimer...' Then TrIdx := 432;
    204 :
      If S = 'Billard' Then TrIdx := 51
      Else If S = 'Visual Pascal' Then TrIdx := 358;
    207 :
      If S = 'Finlande' Then TrIdx := 151
      Else If S = 'Impossible de d'#$82'poser un objet ici.' Then TrIdx := 182;
    211 :
      If S = 'Jour, mois, ann'#$82'e (JJ/MM/AAAA)' Then TrIdx := 190;
    212 :
      If S = 'Les Smilings' Then TrIdx := 203;
    214 :
      If S = 'Configuration' Then TrIdx := 99;
    217 :
      If S = 'Acrodoc' Then TrIdx := 6;
    219 :
      If S = 'Syst'#$8A'me' Then TrIdx := 325
      Else If S = '~Propri'#$82't'#$82's' Then TrIdx := 420;
    220 :
      If S = 'Z'#$82'ro avant la virgule (0,5)' Then TrIdx := 368;
    223 :
      If S = 'Utilisez le Gestionnaire des t'#$83'ches pour fermer une' Then TrIdx := 350
      Else If S = 'la suppression d'#39'un dossier' Then TrIdx := 392;
    224 :
      If S = 'Serveur Web' Then TrIdx := 305;
    227 :
      If S = 'Anagramme' Then TrIdx := 18
      Else If S = 'Norv'#$8A'ge' Then TrIdx := 239;
    228 :
      If S = 'Logo affich'#$82' au d'#$82'marrage du bureau :' Then TrIdx := 210;
    231 :
      If S = 'Bonhomme pendu' Then TrIdx := 59
      Else If S = 'Cyan fonc'#$82 Then TrIdx := 118
      Else If S = 'Double clic : faites glisser le curseur, puis double-cliquez dans la zone d'#39
        + 'essai (elle change de couleur si le double clic est reconnu). Vitesse de d'#$82
        + 'placement : distance parcourue par le pointeur pour un m'#$88'me mouvement de la souris.' Then TrIdx := 133
      Else If S = 'Puissance 4' Then TrIdx := 281;
    232 :
      If S = 'Bataille' Then TrIdx := 47
      Else If S = '~Explorateur OS2-Zero' Then TrIdx := 402;
    233 :
      If S = 'Ouverture d'#39'un objet d'#$82'j'#$85' ouvert :' Then TrIdx := 256
      Else If S = 'Param'#$8A'tres' Then TrIdx := 424;
    235 :
      If S = 'Pays' Then TrIdx := 269;
    237 :
      If S = 'Arr'#$88't' Then TrIdx := 30;
    238 :
      If S = 'Canada' Then TrIdx := 78;
    240 :
      If S = '~Copier' Then TrIdx := 428;
    241 :
      If S = 'GW-BASIC' Then TrIdx := 158;
    242 :
      If S = 'Titre' Then TrIdx := 338
      Else If S = '~Gestionnaire des t'#$83'ches' Then TrIdx := 407;
    245 :
      If S = 'Argent' Then TrIdx := 29;
    246 :
      If S = 'Baby' Then TrIdx := 39;
    247 :
      If S = 'Agent conversationnel' Then TrIdx := 8
      Else If S = 'Souris - d'#$82'lai du double clic :' Then TrIdx := 313;
    250 :
      If S = 'Alunissage' Then TrIdx := 16
      Else If S = 'Co~uper' Then TrIdx := 427;
    251 :
      If S = 'Productivit'#$82 Then TrIdx := 279;
    254 :
      If S = 'Bleu fonc'#$82 Then TrIdx := 56;
    257 :
      If S = 'Xiangqi' Then TrIdx := 364;
    259 :
      If S = '~Actualiser' Then TrIdx := 431;
    260 :
      If S = 'Audio num'#$82'rique' Then TrIdx := 34;
    261 :
      If S = 'S'#$82'parateur de liste :' Then TrIdx := 300;
    265 :
      If S = 'Brun' Then TrIdx := 66
      Else If S = 'Rapide' Then TrIdx := 285
      Else If S = 'Serveur de jeux' Then TrIdx := 306;
    266 :
      If S = 'Configuration des boutons :' Then TrIdx := 100
      Else If S = 'L'#39'Apocalypse des Smilings' Then TrIdx := 192;
    270 :
      If S = 'Minutage' Then TrIdx := 229
      Else If S = 'StormView' Then TrIdx := 319
      Else If S = 'ajouter un num'#$82'ro au nom' Then TrIdx := 371;
    273 :
      If S = 'Calendrier' Then TrIdx := 76;
    276 :
      If S = 'Roulette' Then TrIdx := 292;
    278 :
      If S = 'Statistiques de jeu' Then TrIdx := 316;
    279 :
      If S = 'S'#$82'parateur :' Then TrIdx := 299;
    280 :
      If S = 'Fr'#$82'quence de balayage :' Then TrIdx := 157;
    286 :
      If S = 'Langue' Then TrIdx := 195
      Else If S = 'ZeroSpace' Then TrIdx := 369;
    287 :
      If S = 'Lent' Then TrIdx := 202
      Else If S = 'Quand un objet du m'#$88'me nom existe d'#$82'j'#$85' :' Then TrIdx := 283;
    288 :
      If S = 'Backgammon' Then TrIdx := 41;
    290 :
      If S = 'Serveur Bureau '#$85' distance' Then TrIdx := 303;
    291 :
      If S = 'Coller le ra~ccourci' Then TrIdx := 95;
    292 :
      If S = 'S'#$82'curit'#$82' d'#39'OS/2' Then TrIdx := 327;
    295 :
      If S = 'Croque-Bonbons' Then TrIdx := 116
      Else If S = 'Les bulles du marsien' Then TrIdx := 204;
    296 :
      If S = 'Broyeur' Then TrIdx := 65
      Else If S = 'Math' Then TrIdx := 220;
    299 :
      If S = 'Heure' Then TrIdx := 174
      Else If S = 'blanc, bord noir' Then TrIdx := 375;
    300 :
      If S = 'Blanc' Then TrIdx := 54;
    301 :
      If S = 'gaucher' Then TrIdx := 388;
    302 :
      If S = 'Multim'#$82'dia' Then TrIdx := 233;
    303 :
      If S = 'Trop de fen'#$88'tres ouvertes. Fermez-en une.' Then TrIdx := 344
      Else If S = 'clic du bouton 2' Then TrIdx := 379;
    304 :
      If S = 'Couleur du fond du bureau :' Then TrIdx := 107
      Else If S = 'Gestionnaire des t'#$83'ches' Then TrIdx := 161;
    306 :
      If S = 'Bouton 2 : menus, glisser' Then TrIdx := 62
      Else If S = 'Mod'#$8A'les' Then TrIdx := 230
      Else If S = '~Image bitmap' Then TrIdx := 408;
    307 :
      If S = 'Avant-midi (AM) :' Then TrIdx := 36;
    308 :
      If S = 'jusqu'#39#$85' un clic' Then TrIdx := 390;
    309 :
      If S = 'Craps' Then TrIdx := 113;
    310 :
      If S = 'bouton 1 seulement' Then TrIdx := 376;
    314 :
      If S = '~R'#$82'organiser' Then TrIdx := 421
      Else If S = 'Le bureau change de langue aussit'#$93't.' Then TrIdx := 426;
    315 :
      If S = 'Pascal/4 Developer' Then TrIdx := 266;
    316 :
      If S = 'R'#$82'f'#$82'rence des commandes' Then TrIdx := 286
      Else If S = 'Solitaire - Klondike' Then TrIdx := 311;
    317 :
      If S = 'Loisirs' Then TrIdx := 211;
    318 :
      If S = 'Jeux' Then TrIdx := 189;
    320 :
      If S = 'Developer Kit' Then TrIdx := 127
      Else If S = 'Invasion de l'#39'espace' Then TrIdx := 184
      Else If S = 'Un dossier ne peut pas '#$88'tre d'#$82'pos'#$82' dans lui-m'#$88'me.' Then TrIdx := 347;
    321 :
      If S = 'Page 1 sur 1' Then TrIdx := 425;
    323 :
      If S = 'Cyan' Then TrIdx := 117
      Else If S = 'Mille-pattes' Then TrIdx := 228
      Else If S = 'R'#$82'sum'#$82' automatique (Sumy)' Then TrIdx := 294;
    324 :
      If S = 'S'#$82'lectionner ~tout' Then TrIdx := 430;
    325 :
      If S = 'Test de charge' Then TrIdx := 333;
    326 :
      If S = 'Visionneuse vid'#$82'o' Then TrIdx := 357;
    327 :
      If S = 'Hex 2048' Then TrIdx := 175;
    329 :
      If S = 'noir, bord blanc' Then TrIdx := 395;
    331 :
      If S = 'M'#$82'trique' Then TrIdx := 227;
    333 :
      If S = 'Lorenzo' Then TrIdx := 214;
    335 :
      If S = '(VirtualBox : Ctrl droit+Suppr)' Then TrIdx := 1
      Else If S = 'Position du symbole :' Then TrIdx := 277;
    337 :
      If S = 'Vert' Then TrIdx := 353;
    338 :
      If S = 'Copie de disque' Then TrIdx := 105;
    341 :
      If S = 'R'#$82'solution de l'#39#$82'cran :' Then TrIdx := 288;
    345 :
      If S = 'Anatomie 3D du syst'#$8A'me circulatoire' Then TrIdx := 19;
    346 :
      If S = 'Messagerie Telegram' Then TrIdx := 225
      Else If S = 'PascalFlow' Then TrIdx := 267;
    349 :
      If S = 'Couleurs du bureau' Then TrIdx := 109;
    352 :
      If S = 'Bash plein '#$82'cran' Then TrIdx := 46;
    353 :
      If S = 'C~oller' Then TrIdx := 429;
    354 :
      If S = 'Archive compress'#$82 Then TrIdx := 28;
    356 :
      If S = 'Australie' Then TrIdx := 35
      Else If S = 'S'#$82'parateur des milliers :' Then TrIdx := 302;
    359 :
      If S = '12 heures' Then TrIdx := 2;
    361 :
      If S = 'application qui ne r'#$82'pond pas.' Then TrIdx := 372;
    362 :
      If S = 'Entr'#$82'e' Then TrIdx := 137
      Else If S = 'Explorateur OS2-Zero' Then TrIdx := 144
      Else If S = 'Pas de souris.' Then TrIdx := 264
      Else If S = '~Fichier de commandes' Then TrIdx := 405
      Else If S = '~Liste des fen'#$88'tres' Then TrIdx := 413;
    364 :
      If S = #$90'cran' Then TrIdx := 135;
    365 :
      If S = 'Hockey - La ligne nationale de l'#39'Arctique' Then TrIdx := 178;
    367 :
      If S = '3 secondes' Then TrIdx := 4;
    368 :
      If S = 'Viv'#$82'o' Then TrIdx := 360;
    370 :
      If S = 'Une unit'#$82' ne peut '#$88'tre ni d'#$82'plac'#$82'e ni copi'#$82'e ; Ctrl+Maj cr'#$82
        + 'e un raccourci.' Then TrIdx := 348;
    371 :
      If S = 'Architecture' Then TrIdx := 27;
    375 :
      If S = 'WorDium' Then TrIdx := 362;
    376 :
      If S = 'Bubble Shooter' Then TrIdx := 67;
    377 :
      If S = 'ouvrir une nouvelle fen'#$88'tre' Then TrIdx := 397;
    378 :
      If S = 'Com'#$8A'te' Then TrIdx := 96;
    379 :
      If S = 'Par ~cat'#$82'gorie' Then TrIdx := 262;
    380 :
      If S = 'G'#$82'n'#$82'rateur de Sodoku' Then TrIdx := 171
      Else If S = 'd'#$82'taill'#$82'es...' Then TrIdx := 383;
    381 :
      If S = 'Souris : clic pour choisir, double clic pour ouvrir, bouton 2 pour le menu. Clavier : fl'#$8A
        + 'ches, Entr'#$82'e, Maj+F10 (menu), Ctrl+'#$90'chap (fen'#$88'tres), F5, Suppr, Retour arri'#$8A
        + 're, Alt+F4.' Then TrIdx := 314;
    383 :
      If S = '~Statistiques d'#$82'taill'#$82'es...' Then TrIdx := 422;
    384 :
      If S = 'Symbole mon'#$82'taire :' Then TrIdx := 324;
    385 :
      If S = 'Supprimer' Then TrIdx := 323;
    386 :
      If S = 'Client Gopher' Then TrIdx := 88
      Else If S = 'Soko-Ban' Then TrIdx := 309;
    388 :
      If S = 'Br'#$82'sil' Then TrIdx := 63;
    389 :
      If S = '~Fermer' Then TrIdx := 404;
    390 :
      If S = 'Barbu' Then TrIdx := 43
      Else If S = 'Liste des fen'#$88'tres :' Then TrIdx := 208;
    392 :
      If S = 'Formatage' Then TrIdx := 154
      Else If S = 'aucun' Then TrIdx := 373;
    393 :
      If S = 'Soccer' Then TrIdx := 308;
    397 :
      If S = 'Client FTP' Then TrIdx := 86;
    398 :
      If S = 'G'#$82'n'#$82'ral' Then TrIdx := 159;
    399 :
      If S = 'L25' Then TrIdx := 193;
    400 :
      If S = 'avertir et ne pas cr'#$82'er l'#39'objet' Then TrIdx := 374;
    401 :
      If S = 'Partitionnement des disques' Then TrIdx := 263;
    403 :
      If S = 'Affectations' Then TrIdx := 7;
    404 :
      If S = 'Capacit'#$82's de l'#39#$82'cran' Then TrIdx := 81
      Else If S = 'DOS plein '#$82'cran' Then TrIdx := 120
      Else If S = 'Format de l'#39'heure :' Then TrIdx := 153
      Else If S = 'Serveur SSH' Then TrIdx := 304;
    406 :
      If S = 'Invite de commandes OS/2' Then TrIdx := 185;
    408 :
      If S = 'Japon' Then TrIdx := 187;
    409 :
      If S = 'Fen'#$88'tre OS/2' Then TrIdx := 147
      Else If S = 'Gris fonc'#$82 Then TrIdx := 169
      Else If S = '~Nouveau' Then TrIdx := 417;
    412 :
      If S = 'SolderRun-BPM' Then TrIdx := 310;
    413 :
      If S = 'North Commander' Then TrIdx := 238;
    415 :
      If S = 'Document ~texte' Then TrIdx := 129;
    416 :
      If S = 'Convertisseur de format vid'#$82'o' Then TrIdx := 104;
    417 :
      If S = 'Renommer' Then TrIdx := 287;
    418 :
      If S = '~Invite de commandes ici' Then TrIdx := 412;
    419 :
      If S = 'Baccarat' Then TrIdx := 40;
    426 :
      If S = 'Dessin de chimie' Then TrIdx := 126
      Else If S = 'Excavateur' Then TrIdx := 142
      Else If S = 'Nombres' Then TrIdx := 237;
    428 :
      If S = 'TileMan' Then TrIdx := 337;
    429 :
      If S = '5 secondes' Then TrIdx := 5
      Else If S = 'Casse-t'#$88'te de fl'#$8A'ches' Then TrIdx := 83
      Else If S = 'Magenta fonc'#$82 Then TrIdx := 216
      Else If S = 'Maj + clic du bouton 1' Then TrIdx := 218;
    431 :
      If S = 'CEMGEMS' Then TrIdx := 71;
    432 :
      If S = 'Pays : codes et formats du pays (ligne COUNTRY= de CONFIG.SYS). Heure, Date, Nombres : formats utilis'#$82
        + 's par les programmes de Presentation Manager (OS2.INI, PM_National). Annuler : valeurs '#$85
        + ' l'#39'ouverture du carnet ; Par d'#$82'faut : valeurs du pays.' Then TrIdx := 270;
    434 :
      If S = 'Bouton 1 : choisir, ouvrir' Then TrIdx := 61
      Else If S = 'Simulateur de plan'#$8A'te' Then TrIdx := 307;
    435 :
      If S = 'Trop de sessions : fermez un programme.' Then TrIdx := 345;
    437 :
      If S = 'PresentPoint' Then TrIdx := 278;
    438 :
      If S = 'Bataille de chars' Then TrIdx := 48;
    440 :
      If S = 'Client GitHub' Then TrIdx := 87
      Else If S = 'SQL Developer' Then TrIdx := 295;
    441 :
      If S = 'Onirologie' Then TrIdx := 245;
    442 :
      If S = 'Bronze' Then TrIdx := 64
      Else If S = '~Trier' Then TrIdx := 423;
    443 :
      If S = 'Client Torrent' Then TrIdx := 92
      Else If S = 'Lecteurs' Then TrIdx := 201;
    444 :
      If S = 'Apr'#$8A's-midi (PM) :' Then TrIdx := 26;
    445 :
      If S = 'Demander une confirmation avant :' Then TrIdx := 125
      Else If S = 'Table des '#$82'l'#$82'ments' Then TrIdx := 329
      Else If S = '~Dossier parent' Then TrIdx := 401;
    446 :
      If S = 'Par ordre ~alphabetique' Then TrIdx := 261
      Else If S = 'Web Developer' Then TrIdx := 361;
    449 :
      If S = 'Glisser-d'#$82'poser :' Then TrIdx := 162
      Else If S = 'Manette de jeu' Then TrIdx := 219;
    450 :
      If S = 'boutons invers'#$82's (gaucher)' Then TrIdx := 378;
    454 :
      If S = 'Allemagne' Then TrIdx := 15;
    459 :
      If S = 'Logo' Then TrIdx := 209;
    461 :
      If S = 'Aide - Souris' Then TrIdx := 11;
    462 :
      If S = 'Date' Then TrIdx := 123;
    463 :
      If S = 'Bataille navale' Then TrIdx := 49
      Else If S = 'Histoire' Then TrIdx := 176;
    464 :
      If S = 'Excelsior' Then TrIdx := 143;
    465 :
      If S = 'G'#$82'n'#$82'rateur de labyrinthe' Then TrIdx := 172;
    467 :
      If S = 'Blox' Then TrIdx := 58;
    468 :
      If S = 'Arr'#$88'ter...' Then TrIdx := 31;
    469 :
      If S = 'Le Plombier' Then TrIdx := 198;
    470 :
      If S = 'Belgique' Then TrIdx := 50
      Else If S = 'Gris clair' Then TrIdx := 168;
    471 :
      If S = 'Nouveau' Then TrIdx := 241;
    473 :
      If S = 'Lecteur A' Then TrIdx := 199
      Else If S = 'Poker' Then TrIdx := 275;
    474 :
      If S = 'OS2-Zero Debugger' Then TrIdx := 244
      Else If S = 'ScanDisk' Then TrIdx := 297;
    476 :
      If S = 'Cet ordinateur est en cours d'#39'utilisation' Then TrIdx := 84;
    477 :
      If S = 'Propri'#$82't'#$82's' Then TrIdx := 280
      Else If S = 'fr'#$82'quence verticale en Hz' Then TrIdx := 387;
    478 :
      If S = 'Le Gestionnaire des t'#$83'ches (TASKMGR.EXE) est introuvable.' Then TrIdx := 197
      Else If S = 'Outil de migration' Then TrIdx := 251;
    479 :
      If S = 'La langue est gard'#$82'e dans CONFIG.SYS' Then TrIdx := 194;
    481 :
      If S = 'Danemark' Then TrIdx := 122;
    483 :
      If S = 'Coureur de filons' Then TrIdx := 110;
    484 :
      If S = 'R'#$82'ussi' Then TrIdx := 289;
    485 :
      If S = 'Statistiques' Then TrIdx := 315;
    486 :
      If S = 'Workplace Shell' Then TrIdx := 363
      Else If S = 'Yahtzee' Then TrIdx := 365;
    487 :
      If S = 'Vitesse de d'#$82'placement' Then TrIdx := 359;
    489 :
      If S = '~Ouvrir' Then TrIdx := 418;
    491 :
      If S = 'Dominos' Then TrIdx := 130;
    492 :
      If S = 'Fichier de commandes' Then TrIdx := 149;
    493 :
      If S = 'Boston' Then TrIdx := 60
      Else If S = 'Othello' Then TrIdx := 250;
    494 :
      If S = 'Casse-Brique' Then TrIdx := 82
      Else If S = 'DEMARRE.WAV' Then TrIdx := 119
      Else If S = 'double clic du bouton 1 sur le bureau' Then TrIdx := 381;
    496 :
      If S = 'Capacit'#$82's' Then TrIdx := 80
      Else If S = 'PMREXX' Then TrIdx := 258;
    498 :
      If S = 'Bloc-notes' Then TrIdx := 57;
    500 :
      If S = 'Tic-Tac-Toe' Then TrIdx := 335;
    501 :
      If S = 'Re~nommer...' Then TrIdx := 433;
    502 :
      If S = 'Configuration du syst'#$8A'me' Then TrIdx := 101;
    506 :
      If S = 'Rouge fonc'#$82 Then TrIdx := 291
      Else If S = 'Traducteur de langue' Then TrIdx := 342;
  End;
End;

Function TrGet(K, Lg : LongInt) : String;
Var R : String;
Begin
  R := '';
  Case K Of
    0 :
      Case Lg Of
        1 : R := '(CMD.EXE and the commands).';
        2 : R := '(CMD.EXE und die Befehle).';
        3 : R := '(CMD.EXE y los comandos).';
        4 : R := '(CMD.EXE e i comandi).';
        5 : R := '(CMD.EXE dhe komandat).';
        6 : R := '(CMD.EXE e os comandos).';
        7 : R := '(CMD.EXE och kommandona).';
        8 : R := '(CMD.EXE og kommandoerne).';
        9 : R := '(CMD.EXE '#$82#$C6#$83'R'#$83'}'#$83#$93#$83'h)'#$81'B';
        10 : R := '(CMD.EXE '#$BA#$CD#$B8#$F7#$C3#$FC#$C1#$EE')'#$A1#$A3;
        11 : R := '(CMD.EXE '#$B9#$D7' '#$B8#$ED#$B7#$C9').';
        12 : R := '(CMD.EXE '#$A8' '#$AA#$AE#$AC#$A0#$AD#$A4#$EB').';
        13 : R := '.('#$D1#$E5#$C7#$E8#$99#$C7#$E8' CMD.EXE)';
        14 : R := '(CMD.EXE '#$AD'i comenzile).';
      End;
    1 :
      Case Lg Of
        1 : R := '(VirtualBox: Right Ctrl+Del)';
        2 : R := '(VirtualBox: Strg rechts+Entf)';
        3 : R := '(VirtualBox: Ctrl derecho+Supr)';
        4 : R := '(VirtualBox: Ctrl destro+Canc)';
        5 : R := '(VirtualBox: Ctrl djathtas+Del)';
        6 : R := '(VirtualBox: Ctrl direito+Del)';
        7 : R := '(VirtualBox: h'#$94'ger Ctrl+Delete)';
        8 : R := '(VirtualBox: h'#$9B'jre Ctrl+Delete)';
        9 : R := '(VirtualBox: '#$89'ECtrl+Del)';
        10 : R := '(VirtualBox: '#$D3#$D2' Ctrl+Del)';
        11 : R := '(VirtualBox: '#$BF#$C0#$B8#$A5#$C2#$CA' Ctrl+Del)';
        12 : R := '(VirtualBox: '#$AF#$E0#$A0#$A2#$EB#$A9' Ctrl+Del)';
        13 : R := '(Del+'#$F2#$E5#$EA#$99#$C7' VirtualBox: Ctrl)';
        14 : R := '(VirtualBox: Ctrl dreapta+Del)';
      End;
    2 :
      Case Lg Of
        1 : R := '12 hours';
        2 : R := '12 Stunden';
        3 : R := '12 horas';
        4 : R := '12 ore';
        5 : R := '12 or'#$89;
        6 : R := '12 horas';
        7 : R := '12 timmar';
        8 : R := '12 timer';
        9 : R := '12 '#$8E#$9E#$8A#$D4#$90#$A7;
        10 : R := '12 '#$D0#$A1#$CA#$B1#$D6#$C6;
        11 : R := '12'#$BD#$C3#$B0#$A3#$C1#$A6;
        12 : R := '12 '#$E7#$A0#$E1#$AE#$A2;
        13 : R := #$C9#$D9#$A8#$D3' 12';
        14 : R := '12 ore';
      End;
    3 :
      Case Lg Of
        1 : R := '24 hours';
        2 : R := '24 Stunden';
        3 : R := '24 horas';
        4 : R := '24 ore';
        5 : R := '24 or'#$89;
        6 : R := '24 horas';
        7 : R := '24 timmar';
        8 : R := '24 timer';
        9 : R := '24 '#$8E#$9E#$8A#$D4#$90#$A7;
        10 : R := '24 '#$D0#$A1#$CA#$B1#$D6#$C6;
        11 : R := '24'#$BD#$C3#$B0#$A3#$C1#$A6;
        12 : R := '24 '#$E7#$A0#$E1#$A0;
        13 : R := #$C9#$D9#$A8#$D3' 24';
        14 : R := '24 de ore';
      End;
    4 :
      Case Lg Of
        1 : R := '3 seconds';
        2 : R := '3 Sekunden';
        3 : R := '3 segundos';
        4 : R := '3 secondi';
        5 : R := '3 sekonda';
        6 : R := '3 segundos';
        7 : R := '3 sekunder';
        8 : R := '3 sekunder';
        9 : R := '3 '#$95'b';
        10 : R := '3 '#$C3#$EB;
        11 : R := '3'#$C3#$CA;
        12 : R := '3 '#$E1#$A5#$AA#$E3#$AD#$A4#$EB;
        13 : R := #$F2#$C7#$E8#$CB' 3';
        14 : R := '3 secunde';
      End;
    5 :
      Case Lg Of
        1 : R := '5 seconds';
        2 : R := '5 Sekunden';
        3 : R := '5 segundos';
        4 : R := '5 secondi';
        5 : R := '5 sekonda';
        6 : R := '5 segundos';
        7 : R := '5 sekunder';
        8 : R := '5 sekunder';
        9 : R := '5 '#$95'b';
        10 : R := '5 '#$C3#$EB;
        11 : R := '5'#$C3#$CA;
        12 : R := '5 '#$E1#$A5#$AA#$E3#$AD#$A4;
        13 : R := #$F2#$C7#$E8#$CB' 5';
        14 : R := '5 secunde';
      End;
    6 :
      Case Lg Of
        1 : R := 'Acrodoc';
        2 : R := 'Acrodoc';
        3 : R := 'Acrodoc';
        4 : R := 'Acrodoc';
        5 : R := 'Acrodoc';
        6 : R := 'Acrodoc';
        7 : R := 'Acrodoc';
        8 : R := 'Acrodoc';
        9 : R := 'Acrodoc';
        10 : R := 'Acrodoc';
        11 : R := 'Acrodoc';
        12 : R := 'Acrodoc';
        13 : R := 'Acrodoc';
        14 : R := 'Acrodoc';
      End;
    7 :
      Case Lg Of
        1 : R := 'Mappings';
        2 : R := 'Belegung';
        3 : R := 'Asignaci'#$A2'n';
        4 : R := 'Assegnazioni';
        5 : R := 'Caktimet';
        6 : R := 'Atribui'#$87#$E4'es';
        7 : R := 'Tilldelning';
        8 : R := 'Tildeling';
        9 : R := #$8A#$84#$82#$E8#$93#$96#$82#$C4;
        10 : R := #$B0#$B4#$C5#$A5#$B7#$D6#$C5#$E4;
        11 : R := #$C7#$D2#$B4#$E7;
        12 : R := #$8D#$A0#$A7#$AD#$A0#$E7#$A5#$AD#$A8#$EF;
        13 : R := #$AA#$A8#$E6#$EA#$EA#$EC#$CA#$E4#$C7;
        14 : R := 'Asocieri';
      End;
    8 :
      Case Lg Of
        1 : R := 'Chat Agent';
        2 : R := 'Chat-Agent';
        3 : R := 'Agente conversacional';
        4 : R := 'Agente conversazionale';
        5 : R := 'Agjent bisede';
        6 : R := 'Agente conversacional';
        7 : R := 'Samtalsagent';
        8 : R := 'Samtaleagent';
        9 : R := #$91#$CE#$98'b'#$83'G'#$81'['#$83'W'#$83'F'#$83#$93#$83'g';
        10 : R := #$B6#$D4#$BB#$B0#$B4#$FA#$C0#$ED;
        11 : R := #$B4#$EB#$C8#$AD' '#$BF#$A1#$C0#$CC#$C0#$FC#$C6#$AE;
        12 : R := #$84#$A8#$A0#$AB#$AE#$A3#$AE#$A2#$EB#$A9' '#$A0#$A3#$A5#$AD#$E2;
        13 : R := #$C9#$CB#$CF#$A8#$CD#$E5#$E4#$C7' '#$FB#$EA#$E3#$E8;
        14 : R := 'Agent de chat';
      End;
    9 :
      Case Lg Of
        1 : R := 'Help';
        2 : R := 'Hilfe';
        3 : R := 'Ayuda';
        4 : R := 'Aiuto';
        5 : R := 'Ndihm'#$89;
        6 : R := 'Ajuda';
        7 : R := 'Hj'#$84'lp';
        8 : R := 'Hj'#$91'lp';
        9 : R := #$83'w'#$83#$8B#$83'v';
        10 : R := #$B0#$EF#$D6#$FA;
        11 : R := #$B5#$B5#$BF#$F2#$B8#$BB;
        12 : R := #$91#$AF#$E0#$A0#$A2#$AA#$A0;
        13 : R := #$AA#$A8#$E5#$EA#$E4#$EC#$CA;
        14 : R := 'Ajutor';
      End;
    10 :
      Case Lg Of
        1 : R := 'Help - Country';
        2 : R := 'Hilfe - Land';
        3 : R := 'Ayuda - Pa'#$A1's';
        4 : R := 'Aiuto - Paese';
        5 : R := 'Ndihm'#$89' - Vendi';
        6 : R := 'Ajuda - Pa'#$A1's';
        7 : R := 'Hj'#$84'lp - Land';
        8 : R := 'Hj'#$91'lp - Land';
        9 : R := #$83'w'#$83#$8B#$83'v - '#$8D#$91;
        10 : R := #$B0#$EF#$D6#$FA' - '#$B9#$FA#$BC#$D2;
        11 : R := #$B5#$B5#$BF#$F2#$B8#$BB' - '#$B1#$B9#$B0#$A1;
        12 : R := #$91#$AF#$E0#$A0#$A2#$AA#$A0' - '#$91#$E2#$E0#$A0#$AD#$A0;
        13 : R := #$CF#$E4#$C8#$E4#$C7' - '#$AA#$A8#$E5#$EA#$E4#$EC#$CA;
        14 : R := 'Ajutor - '#$DD'ar'#$C7;
      End;
    11 :
      Case Lg Of
        1 : R := 'Help - Mouse';
        2 : R := 'Hilfe - Maus';
        3 : R := 'Ayuda - Rat'#$A2'n';
        4 : R := 'Aiuto - Mouse';
        5 : R := 'Ndihm'#$89' - Miu';
        6 : R := 'Ajuda - Rato';
        7 : R := 'Hj'#$84'lp - Mus';
        8 : R := 'Hj'#$91'lp - Mus';
        9 : R := #$83'w'#$83#$8B#$83'v - '#$83'}'#$83'E'#$83'X';
        10 : R := #$B0#$EF#$D6#$FA' - '#$CA#$F3#$B1#$EA;
        11 : R := #$B5#$B5#$BF#$F2#$B8#$BB' - '#$B8#$B6#$BF#$EC#$BD#$BA;
        12 : R := #$91#$AF#$E0#$A0#$A2#$AA#$A0' - '#$8C#$EB#$E8#$EC;
        13 : R := #$C9#$D1#$A5#$E1#$E4#$C7' - '#$AA#$A8#$E5#$EA#$E4#$EC#$CA;
        14 : R := 'Ajutor - Mouse';
      End;
    12 :
      Case Lg Of
        1 : R := 'Desktop Help';
        2 : R := 'Desktop-Hilfe';
        3 : R := 'Ayuda del escritorio';
        4 : R := 'Aiuto della scrivania';
        5 : R := 'Ndihm'#$89' p'#$89'r desktopin';
        6 : R := 'Ajuda do ambiente';
        7 : R := 'Skrivbordshj'#$84'lp';
        8 : R := 'Skrivebordshj'#$91'lp';
        9 : R := #$83'f'#$83'X'#$83'N'#$83'g'#$83'b'#$83'v'#$82#$CC#$83'w'#$83#$8B#$83'v';
        10 : R := #$D7#$C0#$C3#$E6#$B0#$EF#$D6#$FA;
        11 : R := #$B9#$D9#$C5#$C1' '#$C8#$AD#$B8#$E9' '#$B5#$B5#$BF#$F2#$B8#$BB;
        12 : R := #$91#$AF#$E0#$A0#$A2#$AA#$A0' '#$AF#$AE' '#$E0#$A0#$A1#$AE#$E7#$A5#$AC#$E3
        + ' '#$E1#$E2#$AE#$AB#$E3;
        13 : R := #$A9#$CA#$E3#$E5#$E4#$C7' '#$AE#$D7#$D3' '#$AA#$A8#$E5#$EA#$E4#$EC#$CA;
        14 : R := 'Ajutor desktop';
      End;
    13 :
      Case Lg Of
        1 : R := '~Help';
        2 : R := '~Hilfe';
        3 : R := 'A~yuda';
        4 : R := 'A~iuto';
        5 : R := '~Ndihm'#$89;
        6 : R := '~Ajuda';
        7 : R := '~Hj'#$84'lp';
        8 : R := '~Hj'#$91'lp';
        9 : R := #$83'w'#$83#$8B#$83'v(~H)';
        10 : R := #$B0#$EF#$D6#$FA'(~H)';
        11 : R := #$B5#$B5#$BF#$F2#$B8#$BB'(~H)';
        12 : R := '~'#$91#$AF#$E0#$A0#$A2#$AA#$A0;
        13 : R := '(~H)'#$AA#$A8#$E5#$EA#$E4#$EC#$CA;
        14 : R := '~Ajutor';
      End;
    14 :
      Case Lg Of
        1 : R := 'Albania';
        2 : R := 'Albanien';
        3 : R := 'Albania';
        4 : R := 'Albania';
        5 : R := 'Shqip'#$89'ria';
        6 : R := 'Alb'#$83'nia';
        7 : R := 'Albanien';
        8 : R := 'Albanien';
        9 : R := #$83'A'#$83#$8B#$83'o'#$83'j'#$83'A';
        10 : R := #$B0#$A2#$B6#$FB#$B0#$CD#$C4#$E1#$D1#$C7;
        11 : R := #$BE#$CB#$B9#$D9#$B4#$CF#$BE#$C6;
        12 : R := #$80#$AB#$A1#$A0#$AD#$A8#$EF;
        13 : R := #$A8#$EA#$E6#$A8#$C8#$E4#$C3;
        14 : R := 'Albania';
      End;
    15 :
      Case Lg Of
        1 : R := 'Germany';
        2 : R := 'Deutschland';
        3 : R := 'Alemania';
        4 : R := 'Germania';
        5 : R := 'Gjermania';
        6 : R := 'Alemanha';
        7 : R := 'Tyskland';
        8 : R := 'Tyskland';
        9 : R := #$83'h'#$83'C'#$83'c';
        10 : R := #$B5#$C2#$B9#$FA;
        11 : R := #$B5#$B6#$C0#$CF;
        12 : R := #$83#$A5#$E0#$AC#$A0#$AD#$A8#$EF;
        13 : R := #$A8#$EA#$E6#$A8#$E5#$E4#$C3;
        14 : R := 'Germania';
      End;
    16 :
      Case Lg Of
        1 : R := 'Lunar Landing';
        2 : R := 'Mondlandung';
        3 : R := 'Alunizaje';
        4 : R := 'Allunaggio';
        5 : R := 'Zbritja n'#$89' H'#$89'n'#$89;
        6 : R := 'Alunagem';
        7 : R := 'M'#$86'nlandning';
        8 : R := 'M'#$86'nelanding';
        9 : R := #$8C#$8E#$96#$CA#$92#$85#$97#$A4;
        10 : R := #$B5#$C7#$D4#$C2;
        11 : R := #$B4#$DE' '#$C2#$F8#$B7#$FA;
        12 : R := #$8F#$AE#$E1#$A0#$A4#$AA#$A0' '#$AD#$A0' '#$8B#$E3#$AD#$E3;
        13 : R := #$D1#$E5#$E2#$E4#$C7' '#$F5#$E4#$D9' '#$D7#$E8#$C8#$F4#$E4#$C7;
        14 : R := 'Aselenizare';
      End;
    17 :
      Case Lg Of
        1 : R := 'Latin America';
        2 : R := 'Lateinamerika';
        3 : R := 'Am'#$82'rica Latina';
        4 : R := 'America Latina';
        5 : R := 'Amerika Latine';
        6 : R := 'Am'#$82'rica Latina';
        7 : R := 'Latinamerika';
        8 : R := 'Latinamerika';
        9 : R := #$83#$89#$83'e'#$83#$93#$83'A'#$83#$81#$83#$8A#$83'J';
        10 : R := #$C0#$AD#$B6#$A1#$C3#$C0#$D6#$DE;
        11 : R := #$B6#$F3#$C6#$BE' '#$BE#$C6#$B8#$DE#$B8#$AE#$C4#$AB;
        12 : R := #$8B#$A0#$E2#$A8#$AD#$E1#$AA#$A0#$EF' '#$80#$AC#$A5#$E0#$A8#$AA#$A0;
        13 : R := #$C9#$EA#$E6#$EA#$CA#$9E#$E4#$C7' '#$A8#$E3#$EA#$D1#$E5#$C3;
        14 : R := 'America Latin'#$C7;
      End;
    18 :
      Case Lg Of
        1 : R := 'Anagram';
        2 : R := 'Anagramm';
        3 : R := 'Anagrama';
        4 : R := 'Anagramma';
        5 : R := 'Anagram';
        6 : R := 'Anagrama';
        7 : R := 'Anagram';
        8 : R := 'Anagram';
        9 : R := #$83'A'#$83'i'#$83'O'#$83#$89#$83#$80;
        10 : R := #$D7#$D6#$C4#$B8#$D6#$D8#$D7#$E9;
        11 : R := #$BE#$D6#$B3#$CA#$B1#$D7#$B7#$A5;
        12 : R := #$80#$AD#$A0#$A3#$E0#$A0#$AC#$AC#$A0;
        13 : R := #$F6#$E1#$EA#$CD#$D5#$CA#$E4#$C7' '#$BC#$A8#$E6#$CC#$E4#$C7;
        14 : R := 'Anagram'#$C7;
      End;
    19 :
      Case Lg Of
        1 : R := '3D Anatomy of the Circulatory System';
        2 : R := '3D-Anatomie des Kreislaufsystems';
        3 : R := 'Anatom'#$A1'a 3D del sistema circulatorio';
        4 : R := 'Anatomia 3D del sistema circolatorio';
        5 : R := 'Anatomia 3D e sistemit t'#$89' qarkullimit';
        6 : R := 'Anatomia 3D do sistema circulat'#$A2'rio';
        7 : R := '3D-anatomi av blodomloppet';
        8 : R := '3D-anatomi af kredsl'#$9B'bet';
        9 : R := #$8F'z'#$8A#$C2#$8A#$ED#$8C'n'#$82#$CC'3D'#$89#$F0#$96'U'#$90'}';
        10 : R := #$D1#$AD#$BB#$B7#$CF#$B5#$CD#$B3#$C8#$FD#$CE#$AC#$BD#$E2#$C6#$CA;
        11 : R := #$BC#$F8#$C8#$AF#$B0#$E8' 3D '#$C7#$D8#$BA#$CE#$C7#$D0;
        12 : R := '3D-'#$A0#$AD#$A0#$E2#$AE#$AC#$A8#$EF' '#$AA#$E0#$AE#$A2#$A5#$AD#$AE#$E1
        + #$AD#$AE#$A9' '#$E1#$A8#$E1#$E2#$A5#$AC#$EB;
        13 : R := #$FD#$D1#$E8#$CF#$E4#$C7' '#$D2#$A8#$F4#$CC#$E4#$E4' 3D '#$AE#$EA#$D1#$D4
        + #$CA;
        14 : R := 'Anatomia 3D a sistemului circulator';
      End;
    20 :
      Case Lg Of
        1 : R := 'Imperial';
        2 : R := 'Angloamerikanisch';
        3 : R := 'Anglosajonas';
        4 : R := 'Anglosassoni';
        5 : R := 'Anglo-saksone';
        6 : R := 'Anglo-sax'#$A2'nicas';
        7 : R := 'Anglosaxiska';
        8 : R := 'Angelsaksiske';
        9 : R := #$83#$84#$81'['#$83'h'#$81'E'#$83'|'#$83#$93#$83'h'#$96'@';
        10 : R := #$D3#$A2#$D6#$C6;
        11 : R := #$BE#$DF#$B5#$E5#$C6#$C4#$BF#$EE#$B5#$E5#$B9#$FD;
        12 : R := #$80#$AD#$A3#$AB#$A8#$A9#$E1#$AA#$A8#$A5;
        13 : R := #$C9#$EA#$D2#$EA#$E4#$CC#$E6#$9D#$C7;
        14 : R := 'Imperiale';
      End;
    21 :
      Case Lg Of
        1 : R := 'Year, month, day (YYYY/MM/DD)';
        2 : R := 'Jahr, Monat, Tag (JJJJ/MM/TT)';
        3 : R := 'A'#$A4'o, mes, d'#$A1'a (AAAA/MM/DD)';
        4 : R := 'Anno, mese, giorno (AAAA/MM/GG)';
        5 : R := 'Viti, muaji, dita (VVVV/MM/DD)';
        6 : R := 'Ano, m'#$88's, dia (AAAA/MM/DD)';
        7 : R := #$8F'r, m'#$86'nad, dag ('#$8F#$8F#$8F#$8F'/MM/DD)';
        8 : R := #$8F'r, m'#$86'ned, dag ('#$8F#$8F#$8F#$8F'/MM/DD)';
        9 : R := #$94'N'#$81'A'#$8C#$8E#$81'A'#$93#$FA' (YYYY/MM/DD)';
        10 : R := #$C4#$EA#$A1#$A2#$D4#$C2#$A1#$A2#$C8#$D5' (YYYY/MM/DD)';
        11 : R := #$BF#$AC', '#$BF#$F9', '#$C0#$CF' (YYYY/MM/DD)';
        12 : R := #$83#$AE#$A4', '#$AC#$A5#$E1#$EF#$E6', '#$A4#$A5#$AD#$EC' ('#$83#$83#$83
        + #$83'/'#$8C#$8C'/'#$84#$84')';
        13 : R := '(YYYY/MM/DD) '#$EF#$E8#$EA' '#$AC#$D1#$F4#$D4' '#$AC#$C9#$E6#$D3;
        14 : R := 'An, lun'#$C7', zi (AAAA/LL/ZZ)';
      End;
    22 :
      Case Lg Of
        1 : R := 'Cancel';
        2 : R := 'Abbrechen';
        3 : R := 'Cancelar';
        4 : R := 'Annulla';
        5 : R := 'Anulo';
        6 : R := 'Cancelar';
        7 : R := 'Avbryt';
        8 : R := 'Annuller';
        9 : R := #$83'L'#$83#$83#$83#$93#$83'Z'#$83#$8B;
        10 : R := #$C8#$A1#$CF#$FB;
        11 : R := #$C3#$EB#$BC#$D2;
        12 : R := #$8E#$E2#$AC#$A5#$AD#$A0;
        13 : R := #$C1#$A8#$F7#$E4#$C7;
        14 : R := 'Anulare';
      End;
    23 :
      Case Lg Of
        1 : R := 'Preview:';
        2 : R := 'Vorschau:';
        3 : R := 'Vista previa:';
        4 : R := 'Anteprima:';
        5 : R := 'Pamja paraprake:';
        6 : R := 'Pr'#$82'-visualiza'#$87#$C6'o:';
        7 : R := 'F'#$94'rhandsvisning:';
        8 : R := 'Eksempel:';
        9 : R := #$83'v'#$83#$8C#$83'r'#$83#$85#$81'[:';
        10 : R := #$D4#$A4#$C0#$C0':';
        11 : R := #$B9#$CC#$B8#$AE' '#$BA#$B8#$B1#$E2':';
        12 : R := #$8E#$A1#$E0#$A0#$A7#$A5#$E6':';
        13 : R := ':'#$C9#$E6#$EA#$A8#$EC#$E5;
        14 : R := 'Exemplu:';
      End;
    24 :
      Case Lg Of
        1 : R := 'Apply';
        2 : R := 'Anwenden';
        3 : R := 'Aplicar';
        4 : R := 'Applica';
        5 : R := 'Zbato';
        6 : R := 'Aplicar';
        7 : R := 'Verkst'#$84'll';
        8 : R := 'Anvend';
        9 : R := #$93'K'#$97'p';
        10 : R := #$D3#$A6#$D3#$C3;
        11 : R := #$C0#$FB#$BF#$EB;
        12 : R := #$8F#$E0#$A8#$AC#$A5#$AD#$A8#$E2#$EC;
        13 : R := #$F8#$EA#$C8#$D7#$CA;
        14 : R := 'Aplic'#$C7;
      End;
    25 :
      Case Lg Of
        1 : R := 'Press Ctrl+Alt+Del to';
        2 : R := 'Dr'#$81'cken Sie Strg+Alt+Entf, um ihn';
        3 : R := 'Pulse Ctrl+Alt+Supr para';
        4 : R := 'Premere Ctrl+Alt+Canc per';
        5 : R := 'Shtypni Ctrl+Alt+Del p'#$89'r ta';
        6 : R := 'Prima Ctrl+Alt+Del para o';
        7 : R := 'Tryck p'#$86' Ctrl+Alt+Delete f'#$94'r att';
        8 : R := 'Tryk p'#$86' Ctrl+Alt+Delete for at';
        9 : R := #$83#$8D#$83'b'#$83'N'#$82#$F0#$89#$F0#$8F#$9C#$82#$B7#$82#$E9#$82#$C9#$82
        + #$CD' Ctrl+Alt+Del '#$82#$F0;
        10 : R := #$B0#$B4' Ctrl+Alt+Del '#$BF#$C9#$BD#$AB#$C6#$E4;
        11 : R := #$C0#$E1#$B1#$DD#$C0#$BB' '#$C7#$D8#$C1#$A6#$C7#$CF#$B7#$C1#$B8#$E9' Ctrl+Alt+Del'#$C0
        + #$BB;
        12 : R := #$8D#$A0#$A6#$AC#$A8#$E2#$A5' Ctrl+Alt+Del, '#$E7#$E2#$AE#$A1#$EB;
        13 : R := #$C1#$A8#$F7#$E4#$9D' Ctrl+Alt+Del '#$D7#$F7#$D6#$C7;
        14 : R := 'Ap'#$C7'sa'#$EE'i Ctrl+Alt+Del ca s'#$C7'-l';
      End;
    26 :
      Case Lg Of
        1 : R := 'Afternoon (PM):';
        2 : R := 'Nachmittag (PM):';
        3 : R := 'Tarde (PM):';
        4 : R := 'Pomeriggio (PM):';
        5 : R := 'Pasdite (PM):';
        6 : R := 'Tarde (PM):';
        7 : R := 'Eftermiddag (PM):';
        8 : R := 'Eftermiddag (PM):';
        9 : R := #$8C#$DF#$8C#$E3' (PM):';
        10 : R := #$CF#$C2#$CE#$E7' (PM):';
        11 : R := #$BF#$C0#$C8#$C4'(PM):';
        12 : R := #$8F#$AE#$E1#$AB#$A5' '#$AF#$AE#$AB#$E3#$A4#$AD#$EF' (PM):';
        13 : R := ':(PM) '#$D1#$F4#$D8#$E4#$C7' '#$CF#$EC#$C8;
        14 : R := 'Dup'#$C7'-amiaz'#$C7' (PM):';
      End;
    27 :
      Case Lg Of
        1 : R := 'Architecture';
        2 : R := 'Architektur';
        3 : R := 'Arquitectura';
        4 : R := 'Architettura';
        5 : R := 'Arkitektura';
        6 : R := 'Arquitetura';
        7 : R := 'Arkitektur';
        8 : R := 'Arkitektur';
        9 : R := #$83'A'#$81'['#$83'L'#$83'e'#$83'N'#$83'`'#$83#$83;
        10 : R := #$CC#$E5#$CF#$B5#$BD#$E1#$B9#$B9;
        11 : R := #$BE#$C6#$C5#$B0#$C5#$D8#$C3#$B3;
        12 : R := #$80#$E0#$E5#$A8#$E2#$A5#$AA#$E2#$E3#$E0#$A0;
        13 : R := #$C9#$EA#$E6#$C8#$E4#$C7;
        14 : R := 'Arhitectur'#$C7;
      End;
    28 :
      Case Lg Of
        1 : R := 'Compressed Archive';
        2 : R := 'Komprimiertes Archiv';
        3 : R := 'Archivo comprimido';
        4 : R := 'Archivio compresso';
        5 : R := 'Arkiv i ngjeshur';
        6 : R := 'Arquivo comprimido';
        7 : R := 'Komprimerat arkiv';
        8 : R := 'Komprimeret arkiv';
        9 : R := #$88#$B3#$8F'k'#$83'A'#$81'['#$83'J'#$83'C'#$83'u';
        10 : R := #$D1#$B9#$CB#$F5#$B5#$B5#$B0#$B8;
        11 : R := #$BE#$D0#$C3#$E0' '#$C6#$C4#$C0#$CF;
        12 : R := #$91#$A6#$A0#$E2#$EB#$A9' '#$A0#$E0#$E5#$A8#$A2;
        13 : R := #$D7#$E8#$F7#$D6#$E5' '#$BA#$EA#$D4#$D1#$C3;
        14 : R := 'Arhiv'#$C7' comprimat'#$C7;
      End;
    29 :
      Case Lg Of
        1 : R := 'Silver';
        2 : R := 'Silber';
        3 : R := 'Plata';
        4 : R := 'Argento';
        5 : R := 'Argjend';
        6 : R := 'Prata';
        7 : R := 'Silver';
        8 : R := 'S'#$9B'lv';
        9 : R := #$8B#$E2;
        10 : R := #$D2#$F8#$C5#$C6;
        11 : R := #$C0#$BA;
        12 : R := #$91#$A5#$E0#$A5#$A1#$E0#$AE;
        13 : R := #$C9#$D6#$E1;
        14 : R := 'Argint';
      End;
    30 :
      Case Lg Of
        1 : R := 'Shut down';
        2 : R := 'Herunterfahren';
        3 : R := 'Apagar';
        4 : R := 'Arresto';
        5 : R := 'Fikja';
        6 : R := 'Encerrar';
        7 : R := 'St'#$84'ng av';
        8 : R := 'Luk ned';
        9 : R := #$83'V'#$83#$83#$83'b'#$83'g'#$83'_'#$83'E'#$83#$93;
        10 : R := #$B9#$D8#$BB#$FA;
        11 : R := #$BD#$C3#$BD#$BA#$C5#$DB' '#$C1#$BE#$B7#$E1;
        12 : R := #$87#$A0#$A2#$A5#$E0#$E8#$A5#$AD#$A8#$A5' '#$E0#$A0#$A1#$AE#$E2#$EB;
        13 : R := #$FB#$EA#$F7#$D4#$CA#$E4#$C7' '#$BA#$A8#$E2#$EA#$C7;
        14 : R := 'Oprire';
      End;
    31 :
      Case Lg Of
        1 : R := 'Shut down...';
        2 : R := 'Herunterfahren...';
        3 : R := 'Apagar...';
        4 : R := 'Arresta...';
        5 : R := 'Fik...';
        6 : R := 'Encerrar...';
        7 : R := 'St'#$84'ng av...';
        8 : R := 'Luk ned...';
        9 : R := #$83'V'#$83#$83#$83'b'#$83'g'#$83'_'#$83'E'#$83#$93'...';
        10 : R := #$B9#$D8#$BB#$FA'...';
        11 : R := #$BD#$C3#$BD#$BA#$C5#$DB' '#$C1#$BE#$B7#$E1'...';
        12 : R := #$87#$A0#$A2#$A5#$E0#$E8#$A8#$E2#$EC' '#$E0#$A0#$A1#$AE#$E2#$E3'...';
        13 : R := '...'#$FB#$EA#$F7#$D4#$CA#$E4#$C7' '#$BA#$A8#$E2#$EA#$C7;
        14 : R := 'Oprire...';
      End;
    32 :
      Case Lg Of
        1 : R := 'Astromancy';
        2 : R := 'Astromantie';
        3 : R := 'Astromancia';
        4 : R := 'Astromanzia';
        5 : R := 'Astromanci';
        6 : R := 'Astromancia';
        7 : R := 'Astromanti';
        8 : R := 'Astromanti';
        9 : R := #$90#$E8#$90#$AF#$8F'p';
        10 : R := #$D5#$BC#$D0#$C7#$CA#$F5;
        11 : R := #$C1#$A1#$BC#$BA#$BC#$FA;
        12 : R := #$80#$E1#$E2#$E0#$AE#$AC#$A0#$AD#$E2#$A8#$EF;
        13 : R := #$EF#$EA#$CC#$E6#$CA#$E4#$C7;
        14 : R := 'Astroman'#$EE'ie';
      End;
    33 :
      Case Lg Of
        1 : R := 'Astronomy';
        2 : R := 'Astronomie';
        3 : R := 'Astronom'#$A1'a';
        4 : R := 'Astronomia';
        5 : R := 'Astronomia';
        6 : R := 'Astronomia';
        7 : R := 'Astronomi';
        8 : R := 'Astronomi';
        9 : R := #$93'V'#$95#$B6#$8A'w';
        10 : R := #$CC#$EC#$CE#$C4#$D1#$A7;
        11 : R := #$C3#$B5#$B9#$AE#$C7#$D0;
        12 : R := #$80#$E1#$E2#$E0#$AE#$AD#$AE#$AC#$A8#$EF;
        13 : R := #$FC#$E4#$E1#$E4#$C7' '#$EF#$E4#$D9;
        14 : R := 'Astronomie';
      End;
    34 :
      Case Lg Of
        1 : R := 'Digital Audio';
        2 : R := 'Digitales Audio';
        3 : R := 'Audio digital';
        4 : R := 'Audio digitale';
        5 : R := 'Audio dixhitale';
        6 : R := #$B5'udio digital';
        7 : R := 'Digitalt ljud';
        8 : R := 'Digital lyd';
        9 : R := #$83'f'#$83'W'#$83'^'#$83#$8B#$83'I'#$81'['#$83'f'#$83'B'#$83'I';
        10 : R := #$CA#$FD#$D7#$D6#$D2#$F4#$C6#$B5;
        11 : R := #$B5#$F0#$C1#$F6#$C5#$D0' '#$BF#$C0#$B5#$F0#$BF#$C0;
        12 : R := #$96#$A8#$E4#$E0#$AE#$A2#$AE#$A5' '#$A0#$E3#$A4#$A8#$AE;
        13 : R := #$F6#$E5#$E2#$D1#$E4#$C7' '#$AA#$E8#$D5#$E4#$C7;
        14 : R := 'Audio digital';
      End;
    35 :
      Case Lg Of
        1 : R := 'Australia';
        2 : R := 'Australien';
        3 : R := 'Australia';
        4 : R := 'Australia';
        5 : R := 'Australia';
        6 : R := 'Austr'#$A0'lia';
        7 : R := 'Australien';
        8 : R := 'Australien';
        9 : R := #$83'I'#$81'['#$83'X'#$83'g'#$83#$89#$83#$8A#$83'A';
        10 : R := #$B0#$C4#$B4#$F3#$C0#$FB#$D1#$C7;
        11 : R := #$BF#$C0#$BD#$BA#$C6#$AE#$B7#$B9#$C0#$CF#$B8#$AE#$BE#$C6;
        12 : R := #$80#$A2#$E1#$E2#$E0#$A0#$AB#$A8#$EF;
        13 : R := #$A8#$EA#$E4#$C7#$D1#$CA#$D3#$C3;
        14 : R := 'Australia';
      End;
    36 :
      Case Lg Of
        1 : R := 'Morning (AM):';
        2 : R := 'Vormittag (AM):';
        3 : R := 'Ma'#$A4'ana (AM):';
        4 : R := 'Mattino (AM):';
        5 : R := 'Paradite (AM):';
        6 : R := 'Manh'#$C6' (AM):';
        7 : R := 'F'#$94'rmiddag (AM):';
        8 : R := 'Formiddag (AM):';
        9 : R := #$8C#$DF#$91'O (AM):';
        10 : R := #$C9#$CF#$CE#$E7' (AM):';
        11 : R := #$BF#$C0#$C0#$FC'(AM):';
        12 : R := #$84#$AE' '#$AF#$AE#$AB#$E3#$A4#$AD#$EF' (AM):';
        13 : R := ':(AM) '#$D1#$F4#$D8#$E4#$C7' '#$FB#$C8#$E2;
        14 : R := 'Diminea'#$EE#$C7' (AM):';
      End;
    37 :
      Case Lg Of
        1 : R := '1942 Aviation';
        2 : R := 'Luftfahrt 1942';
        3 : R := 'Aviaci'#$A2'n de 1942';
        4 : R := 'Aviazione del 1942';
        5 : R := 'Aviacioni i 1942';
        6 : R := 'Avia'#$87#$C6'o de 1942';
        7 : R := 'Luftstrid 1942';
        8 : R := 'Luftkamp 1942';
        9 : R := '1942'#$94'N'#$82#$CC#$8D'q'#$8B#$F3#$90#$ED;
        10 : R := '1942 '#$BF#$D5#$D5#$BD;
        11 : R := '1942 '#$C7#$D7#$B0#$F8#$C0#$FC;
        12 : R := #$80#$A2#$A8#$A0#$E6#$A8#$EF' 1942';
        13 : R := '1942 '#$F2#$C7#$D1#$EA#$D7;
        14 : R := 'Avia'#$EE'ia din 1942';
      End;
    38 :
      Case Lg Of
        1 : R := 'Shut ~down...';
        2 : R := 'Herunter~fahren...';
        3 : R := 'Apa~gar...';
        4 : R := 'Arres~to...';
        5 : R := '~Fik...';
        6 : R := '~Encerrar...';
        7 : R := '~St'#$84'ng av...';
        8 : R := '~Luk ned...';
        9 : R := #$83'V'#$83#$83#$83'b'#$83'g'#$83'_'#$83'E'#$83#$93'(~U)...';
        10 : R := #$B9#$D8#$BB#$FA'(~U)...';
        11 : R := #$BD#$C3#$BD#$BA#$C5#$DB' '#$C1#$BE#$B7#$E1'(~U)...';
        12 : R := '~'#$87#$A0#$A2#$A5#$E0#$E8#$A5#$AD#$A8#$A5' '#$E0#$A0#$A1#$AE#$E2#$EB'...';
        13 : R := '...(~D)'#$FB#$EA#$F7#$D4#$CA#$E4#$C7' '#$BA#$A8#$E2#$EA#$C7;
        14 : R := '~Oprire...';
      End;
    39 :
      Case Lg Of
        1 : R := 'Baby';
        2 : R := 'Baby';
        3 : R := 'Beb'#$82;
        4 : R := 'Beb'#$8A;
        5 : R := 'Baby';
        6 : R := 'Baby';
        7 : R := 'Baby';
        8 : R := 'Baby';
        9 : R := #$83'x'#$83'r'#$81'[';
        10 : R := #$BE#$C8#$B1#$A6#$B1#$A6;
        11 : R := #$BA#$A3#$C0#$CC#$BA#$F1;
        12 : R := #$8C#$A0#$AB#$EB#$E8#$A8;
        13 : R := #$C5#$D6#$D1#$E4#$C7;
        14 : R := 'Baby';
      End;
    40 :
      Case Lg Of
        1 : R := 'Baccarat';
        2 : R := 'Baccara';
        3 : R := 'Bacar'#$A0;
        4 : R := 'Baccar'#$85;
        5 : R := 'Bakara';
        6 : R := 'Baccarat';
        7 : R := 'Baccarat';
        8 : R := 'Baccarat';
        9 : R := #$83'o'#$83'J'#$83#$89;
        10 : R := #$B0#$D9#$BC#$D2#$C0#$D6;
        11 : R := #$B9#$D9#$C4#$AB#$B6#$F3;
        12 : R := #$81#$A0#$AA#$AA#$A0#$E0#$A0;
        13 : R := #$C7#$D1#$A8#$E3#$A8#$C8;
        14 : R := 'Baccarat';
      End;
    41 :
      Case Lg Of
        1 : R := 'Backgammon';
        2 : R := 'Backgammon';
        3 : R := 'Backgammon';
        4 : R := 'Backgammon';
        5 : R := 'Tav'#$89'll';
        6 : R := 'Gam'#$C6'o';
        7 : R := 'Backgammon';
        8 : R := 'Backgammon';
        9 : R := #$83'o'#$83'b'#$83'N'#$83'M'#$83#$83#$83#$82#$83#$93;
        10 : R := #$CB#$AB#$C2#$BD#$C6#$E5;
        11 : R := #$B9#$E9#$B0#$B3#$B8#$D5;
        12 : R := #$8D#$A0#$E0#$A4#$EB;
        13 : R := #$D1#$E7#$D2#$E4#$C7' '#$C9#$E4#$E8#$A8#$D7;
        14 : R := 'Backgammon';
      End;
    42 :
      Case Lg Of
        1 : R := 'Badugi';
        2 : R := 'Badugi';
        3 : R := 'Badugi';
        4 : R := 'Badugi';
        5 : R := 'Badugi';
        6 : R := 'Badugi';
        7 : R := 'Badugi';
        8 : R := 'Badugi';
        9 : R := #$83'o'#$83'h'#$83'D'#$83'M';
        10 : R := 'Badugi';
        11 : R := #$B9#$D9#$B5#$CF#$C0#$CC;
        12 : R := #$81#$A0#$A4#$E3#$A3#$A8;
        13 : R := #$F6#$CC#$E8#$CF#$A8#$C8;
        14 : R := 'Badugi';
      End;
    43 :
      Case Lg Of
        1 : R := 'Barbu';
        2 : R := 'Barbu';
        3 : R := 'Barbu';
        4 : R := 'Barbu';
        5 : R := 'Barbu';
        6 : R := 'Barbu';
        7 : R := 'Barbu';
        8 : R := 'Barbu';
        9 : R := 'Barbu';
        10 : R := 'Barbu';
        11 : R := 'Barbu';
        12 : R := #$81#$A0#$E0#$A1#$EE;
        13 : R := #$E8#$C8#$D1#$A8#$C8;
        14 : R := 'Barbu';
      End;
    44 :
      Case Lg Of
        1 : R := 'Baseball';
        2 : R := 'Baseball';
        3 : R := 'B'#$82'isbol';
        4 : R := 'Baseball';
        5 : R := 'Bejsboll';
        6 : R := 'Basebol';
        7 : R := 'Baseboll';
        8 : R := 'Baseball';
        9 : R := #$96#$EC#$8B#$85;
        10 : R := #$B0#$F4#$C7#$F2;
        11 : R := #$BE#$DF#$B1#$B8;
        12 : R := #$81#$A5#$A9#$E1#$A1#$AE#$AB;
        13 : R := #$FB#$E8#$C8#$D3#$EA#$C8#$E4#$C7;
        14 : R := 'Baseball';
      End;
    45 :
      Case Lg Of
        1 : R := 'Bash Window';
        2 : R := 'Bash im Fenster';
        3 : R := 'Bash en ventana';
        4 : R := 'Bash in finestra';
        5 : R := 'Bash n'#$89' dritare';
        6 : R := 'Bash em janela';
        7 : R := 'Bash i f'#$94'nster';
        8 : R := 'Bash i vindue';
        9 : R := 'Bash ('#$83'E'#$83'B'#$83#$93#$83'h'#$83'E)';
        10 : R := 'Bash '#$B4#$B0#$BF#$DA;
        11 : R := 'Bash '#$C3#$A2;
        12 : R := 'Bash '#$A2' '#$AE#$AA#$AD#$A5;
        13 : R := #$C9#$D0#$E1#$A8#$E6' '#$F6#$E1' Bash';
        14 : R := 'Fereastr'#$C7' Bash';
      End;
    46 :
      Case Lg Of
        1 : R := 'Bash Full Screen';
        2 : R := 'Bash-Vollbild';
        3 : R := 'Bash pantalla completa';
        4 : R := 'Bash a schermo intero';
        5 : R := 'Bash n'#$89' ekran t'#$89' plot'#$89;
        6 : R := 'Bash em ecr'#$C6' inteiro';
        7 : R := 'Bash i helsk'#$84'rm';
        8 : R := 'Bash i fuld sk'#$91'rm';
        9 : R := 'Bash ('#$91'S'#$89#$E6#$96#$CA')';
        10 : R := 'Bash '#$C8#$AB#$C6#$C1;
        11 : R := 'Bash '#$C0#$FC#$C3#$BC' '#$C8#$AD#$B8#$E9;
        12 : R := 'Bash '#$AD#$A0' '#$A2#$A5#$E1#$EC' '#$ED#$AA#$E0#$A0#$AD;
        13 : R := #$C9#$D4#$A8#$D4#$E4#$C7' '#$C1#$FB#$E5' Bash';
        14 : R := 'Bash pe tot ecranul';
      End;
    47 :
      Case Lg Of
        1 : R := 'War';
        2 : R := 'Krieg';
        3 : R := 'Guerra';
        4 : R := 'Battaglia';
        5 : R := 'Beteja';
        6 : R := 'Batalha';
        7 : R := 'Krig';
        8 : R := 'Krig';
        9 : R := #$90#$ED#$91#$88' ('#$83'g'#$83#$89#$83#$93#$83'v)';
        10 : R := #$B1#$C8#$B4#$F3#$D0#$A1;
        11 : R := #$C0#$FC#$C0#$EF' ('#$C4#$AB#$B5#$E5')';
        12 : R := #$8F#$EC#$EF#$AD#$A8#$E6#$A0;
        13 : R := #$A9#$D1#$CD#$E4#$C7;
        14 : R := 'R'#$C7'zboi';
      End;
    48 :
      Case Lg Of
        1 : R := 'Tank Battle';
        2 : R := 'Panzerschlacht';
        3 : R := 'Batalla de tanques';
        4 : R := 'Battaglia di carri';
        5 : R := 'Beteja e tankeve';
        6 : R := 'Batalha de tanques';
        7 : R := 'Stridsvagnsstrid';
        8 : R := 'Kampvognskamp';
        9 : R := #$90#$ED#$8E#$D4#$90#$ED;
        10 : R := #$CC#$B9#$BF#$CB#$B4#$F3#$D5#$BD;
        11 : R := #$C5#$CA#$C5#$A9' '#$C0#$FC#$C5#$F5;
        12 : R := #$92#$A0#$AD#$AA#$AE#$A2#$EB#$A9' '#$A1#$AE#$A9;
        13 : R := #$AA#$A8#$C8#$A8#$C8#$CF#$E4#$C7' '#$C9#$E3#$D1#$EC#$E5;
        14 : R := 'Lupt'#$C7' de tancuri';
      End;
    49 :
      Case Lg Of
        1 : R := 'Battleship';
        2 : R := 'Schiffe versenken';
        3 : R := 'Hundir la flota';
        4 : R := 'Battaglia navale';
        5 : R := 'Beteja detare';
        6 : R := 'Batalha naval';
        7 : R := 'S'#$84'nka skepp';
        8 : R := 'S'#$91'nke slagskibe';
        9 : R := #$8A'C'#$90#$ED#$83'Q'#$81'['#$83#$80;
        10 : R := #$BA#$A3#$D5#$BD#$C6#$E5;
        11 : R := #$C7#$D8#$C0#$FC' '#$B0#$D4#$C0#$D3;
        12 : R := #$8C#$AE#$E0#$E1#$AA#$AE#$A9' '#$A1#$AE#$A9;
        13 : R := #$C9#$EA#$D1#$CD#$C8' '#$C9#$E3#$D1#$EC#$E5;
        14 : R := 'Vapora'#$AD'e';
      End;
    50 :
      Case Lg Of
        1 : R := 'Belgium';
        2 : R := 'Belgien';
        3 : R := 'B'#$82'lgica';
        4 : R := 'Belgio';
        5 : R := 'Belgjika';
        6 : R := 'B'#$82'lgica';
        7 : R := 'Belgien';
        8 : R := 'Belgien';
        9 : R := #$83'x'#$83#$8B#$83'M'#$81'[';
        10 : R := #$B1#$C8#$C0#$FB#$CA#$B1;
        11 : R := #$BA#$A7#$B1#$E2#$BF#$A1;
        12 : R := #$81#$A5#$AB#$EC#$A3#$A8#$EF;
        13 : R := #$A8#$E3#$EA#$CC#$E4#$C8;
        14 : R := 'Belgia';
      End;
    51 :
      Case Lg Of
        1 : R := 'Billiards';
        2 : R := 'Billard';
        3 : R := 'Billar';
        4 : R := 'Biliardo';
        5 : R := 'Bilardo';
        6 : R := 'Bilhar';
        7 : R := 'Biljard';
        8 : R := 'Billard';
        9 : R := #$83'r'#$83#$8A#$83#$84#$81'['#$83'h';
        10 : R := #$CC#$A8#$C7#$F2;
        11 : R := #$B4#$E7#$B1#$B8;
        12 : R := #$81#$A8#$AB#$EC#$EF#$E0#$A4;
        13 : R := #$E8#$CF#$D1#$A8#$EA#$E4#$C8#$E4#$C7;
        14 : R := 'Biliard';
      End;
    52 :
      Case Lg Of
        1 : R := 'Bingo';
        2 : R := 'Bingo';
        3 : R := 'Bingo';
        4 : R := 'Bingo';
        5 : R := 'Bingo';
        6 : R := 'Bingo';
        7 : R := 'Bingo';
        8 : R := 'Bingo';
        9 : R := #$83'r'#$83#$93#$83'S';
        10 : R := #$B1#$F6#$B9#$FB;
        11 : R := #$BA#$F9#$B0#$ED;
        12 : R := #$81#$A8#$AD#$A3#$AE;
        13 : R := #$E8#$F7#$E6#$EA#$C8;
        14 : R := 'Bingo';
      End;
    53 :
      Case Lg Of
        1 : R := 'BlackJack';
        2 : R := 'BlackJack';
        3 : R := 'BlackJack';
        4 : R := 'BlackJack';
        5 : R := 'BlackJack';
        6 : R := 'BlackJack';
        7 : R := 'BlackJack';
        8 : R := 'BlackJack';
        9 : R := #$83'u'#$83#$89#$83'b'#$83'N'#$83'W'#$83#$83#$83'b'#$83'N';
        10 : R := #$B6#$FE#$CA#$AE#$D2#$BB#$B5#$E3;
        11 : R := #$BA#$ED#$B7#$A2#$C0#$E8;
        12 : R := #$81#$AB#$ED#$AA#$A4#$A6#$A5#$AA;
        13 : R := #$FC#$A8#$CC' '#$FC#$9E#$C8;
        14 : R := 'BlackJack';
      End;
    54 :
      Case Lg Of
        1 : R := 'White';
        2 : R := 'Wei'#$E1;
        3 : R := 'Blanco';
        4 : R := 'Bianco';
        5 : R := 'E bardh'#$89;
        6 : R := 'Branco';
        7 : R := 'Vit';
        8 : R := 'Hvid';
        9 : R := #$94#$92;
        10 : R := #$B0#$D7#$C9#$AB;
        11 : R := #$C8#$F2#$BB#$F6;
        12 : R := #$81#$A5#$AB#$EB#$A9;
        13 : R := #$EB#$EA#$C8#$C3;
        14 : R := 'Alb';
      End;
    55 :
      Case Lg Of
        1 : R := 'Blue';
        2 : R := 'Blau';
        3 : R := 'Azul';
        4 : R := 'Blu';
        5 : R := 'Blu';
        6 : R := 'Azul';
        7 : R := 'Bl'#$86;
        8 : R := 'Bl'#$86;
        9 : R := #$90#$C2;
        10 : R := #$C0#$B6#$C9#$AB;
        11 : R := #$C6#$C4#$B6#$FB;
        12 : R := #$91#$A8#$AD#$A8#$A9;
        13 : R := #$F8#$D1#$D2#$C3;
        14 : R := 'Albastru';
      End;
    56 :
      Case Lg Of
        1 : R := 'Dark Blue';
        2 : R := 'Dunkelblau';
        3 : R := 'Azul oscuro';
        4 : R := 'Blu scuro';
        5 : R := 'Blu e err'#$89't';
        6 : R := 'Azul escuro';
        7 : R := 'M'#$94'rkbl'#$86;
        8 : R := 'M'#$9B'rkebl'#$86;
        9 : R := #$94'Z'#$82#$A2#$90#$C2;
        10 : R := #$C9#$EE#$C0#$B6#$C9#$AB;
        11 : R := #$C1#$F8#$C7#$D1' '#$C6#$C4#$B6#$FB;
        12 : R := #$92#$A5#$AC#$AD#$AE'-'#$E1#$A8#$AD#$A8#$A9;
        13 : R := #$F2#$E3#$C7#$CF' '#$F8#$D1#$D2#$C3;
        14 : R := 'Bleumarin';
      End;
    57 :
      Case Lg Of
        1 : R := 'Notepad';
        2 : R := 'Editor';
        3 : R := 'Bloc de notas';
        4 : R := 'Blocco note';
        5 : R := 'Bllok sh'#$89'nimesh';
        6 : R := 'Bloco de notas';
        7 : R := 'Anteckningar';
        8 : R := 'Notesblok';
        9 : R := #$83#$81#$83#$82#$92#$A0;
        10 : R := #$BC#$C7#$CA#$C2#$B1#$BE;
        11 : R := #$B8#$DE#$B8#$F0#$C0#$E5;
        12 : R := #$81#$AB#$AE#$AA#$AD#$AE#$E2;
        13 : R := #$C9#$D1#$E3#$E1#$E5#$E4#$C7;
        14 : R := 'Notepad';
      End;
    58 :
      Case Lg Of
        1 : R := 'Blox';
        2 : R := 'Blox';
        3 : R := 'Blox';
        4 : R := 'Blox';
        5 : R := 'Blox';
        6 : R := 'Blox';
        7 : R := 'Blox';
        8 : R := 'Blox';
        9 : R := 'Blox';
        10 : R := 'Blox';
        11 : R := 'Blox';
        12 : R := 'Blox';
        13 : R := 'Blox';
        14 : R := 'Blox';
      End;
    59 :
      Case Lg Of
        1 : R := 'Hangman';
        2 : R := 'Galgenm'#$84'nnchen';
        3 : R := 'Ahorcado';
        4 : R := 'Impiccato';
        5 : R := 'Varja';
        6 : R := 'Jogo da forca';
        7 : R := 'H'#$84'nga gubbe';
        8 : R := 'Galgespil';
        9 : R := #$83'n'#$83#$93#$83'O'#$83'}'#$83#$93;
        10 : R := #$B5#$F5#$D0#$A1#$C8#$CB;
        11 : R := #$C7#$E0#$B8#$C7;
        12 : R := #$82#$A8#$E1#$A5#$AB#$A8#$E6#$A0;
        13 : R := #$F8#$E8#$E6#$D4#$E5#$E4#$C7' '#$FB#$CC#$D1#$E4#$C7;
        14 : R := 'Sp'#$83'nzur'#$C7'toarea';
      End;
    60 :
      Case Lg Of
        1 : R := 'Boston';
        2 : R := 'Boston';
        3 : R := 'Boston';
        4 : R := 'Boston';
        5 : R := 'Boston';
        6 : R := 'Boston';
        7 : R := 'Boston';
        8 : R := 'Boston';
        9 : R := #$83'{'#$83'X'#$83'g'#$83#$93;
        10 : R := #$B2#$A8#$CA#$BF#$B6#$D9;
        11 : R := #$BA#$B8#$BD#$BA#$C5#$CF;
        12 : R := #$81#$AE#$E1#$E2#$AE#$AD;
        13 : R := #$F2#$D7#$D3#$E8#$C8;
        14 : R := 'Boston';
      End;
    61 :
      Case Lg Of
        1 : R := 'Button 1: select, open';
        2 : R := 'Taste 1: ausw'#$84'hlen, '#$94'ffnen';
        3 : R := 'Bot'#$A2'n 1: elegir, abrir';
        4 : R := 'Pulsante 1: scegli, apri';
        5 : R := 'Butoni 1: zgjidh, hap';
        6 : R := 'Bot'#$C6'o 1: selecionar, abrir';
        7 : R := 'Knapp 1: markera, '#$94'ppna';
        8 : R := 'Knap 1: mark'#$82'r, '#$86'bn';
        9 : R := #$83'{'#$83'^'#$83#$93' 1: '#$91'I'#$91#$F0#$81'A'#$8A'J'#$82#$AD;
        10 : R := #$B0#$B4#$C5#$A5' 1: '#$D1#$A1#$D4#$F1#$A1#$A2#$B4#$F2#$BF#$AA;
        11 : R := #$B9#$F6#$C6#$B0' 1: '#$BC#$B1#$C5#$C3', '#$BF#$AD#$B1#$E2;
        12 : R := #$8A#$AD#$AE#$AF#$AA#$A0' 1: '#$A2#$EB#$A1#$AE#$E0', '#$AE#$E2#$AA#$E0#$EB
        + #$E2#$A8#$A5;
        13 : R := #$AE#$CA#$E1' '#$AC#$CF#$EA#$CF#$CD#$CA' :1 '#$D1#$D2#$E4#$C7;
        14 : R := 'Buton 1: selectare, deschidere';
      End;
    62 :
      Case Lg Of
        1 : R := 'Button 2: menus, drag';
        2 : R := 'Taste 2: Men'#$81's, ziehen';
        3 : R := 'Bot'#$A2'n 2: men'#$A3's, arrastrar';
        4 : R := 'Pulsante 2: menu, trascina';
        5 : R := 'Butoni 2: menu, t'#$89'rhiq';
        6 : R := 'Bot'#$C6'o 2: menus, arrastar';
        7 : R := 'Knapp 2: menyer, dra';
        8 : R := 'Knap 2: menuer, tr'#$91'k';
        9 : R := #$83'{'#$83'^'#$83#$93' 2: '#$83#$81#$83'j'#$83#$85#$81'['#$81'A'#$83'h'#$83
        + #$89#$83'b'#$83'O';
        10 : R := #$B0#$B4#$C5#$A5' 2: '#$B2#$CB#$B5#$A5#$A1#$A2#$CD#$CF#$B6#$AF;
        11 : R := #$B9#$F6#$C6#$B0' 2: '#$B8#$DE#$B4#$BA', '#$B2#$F8#$B1#$E2;
        12 : R := #$8A#$AD#$AE#$AF#$AA#$A0' 2: '#$AC#$A5#$AD#$EE', '#$AF#$A5#$E0#$A5#$AD#$AE
        + #$E1;
        13 : R := #$A9#$CD#$D3#$E4#$C7' '#$AC#$EF#$C6#$C7#$E8#$E2#$E4#$C7' :2 '#$D1#$D2#$E4
        + #$C7;
        14 : R := 'Buton 2: meniuri, tragere';
      End;
    63 :
      Case Lg Of
        1 : R := 'Brazil';
        2 : R := 'Brasilien';
        3 : R := 'Brasil';
        4 : R := 'Brasile';
        5 : R := 'Brazili';
        6 : R := 'Brasil';
        7 : R := 'Brasilien';
        8 : R := 'Brasilien';
        9 : R := #$83'u'#$83#$89#$83'W'#$83#$8B;
        10 : R := #$B0#$CD#$CE#$F7;
        11 : R := #$BA#$EA#$B6#$F3#$C1#$FA;
        12 : R := #$81#$E0#$A0#$A7#$A8#$AB#$A8#$EF;
        13 : R := #$FB#$EA#$D2#$C7#$D1#$C8#$E4#$C7;
        14 : R := 'Brazilia';
      End;
    64 :
      Case Lg Of
        1 : R := 'Bronze';
        2 : R := 'Bronze';
        3 : R := 'Bronce';
        4 : R := 'Bronzo';
        5 : R := 'Bronz';
        6 : R := 'Bronze';
        7 : R := 'Brons';
        8 : R := 'Bronze';
        9 : R := #$93#$BA;
        10 : R := #$CD#$AD#$C5#$C6;
        11 : R := #$B5#$BF;
        12 : R := #$81#$E0#$AE#$AD#$A7#$A0;
        13 : R := #$D2#$E6#$E8#$D1#$C8;
        14 : R := 'Bronz';
      End;
    65 :
      Case Lg Of
        1 : R := 'Shredder';
        2 : R := 'Rei'#$E1'wolf';
        3 : R := 'Trituradora';
        4 : R := 'Tritadocumenti';
        5 : R := 'Grir'#$89'si';
        6 : R := 'Triturador';
        7 : R := 'Dokumentf'#$94'rst'#$94'rare';
        8 : R := 'Makulator';
        9 : R := #$83'V'#$83#$85#$83#$8C#$83'b'#$83'_'#$81'[';
        10 : R := #$CB#$E9#$D6#$BD#$BB#$FA;
        11 : R := #$C6#$C4#$BC#$E2#$B1#$E2;
        12 : R := #$98#$E0#$A5#$A4#$A5#$E0;
        13 : R := #$F8#$EA#$D2#$E5#$CA#$E4#$C7' '#$C9#$E4#$C2;
        14 : R := 'Distrug'#$C7'tor';
      End;
    66 :
      Case Lg Of
        1 : R := 'Brown';
        2 : R := 'Braun';
        3 : R := 'Marr'#$A2'n';
        4 : R := 'Marrone';
        5 : R := 'Kafe';
        6 : R := 'Castanho';
        7 : R := 'Brun';
        8 : R := 'Brun';
        9 : R := #$92#$83;
        10 : R := #$D7#$D8#$C9#$AB;
        11 : R := #$B0#$A5#$BB#$F6;
        12 : R := #$8A#$AE#$E0#$A8#$E7#$AD#$A5#$A2#$EB#$A9;
        13 : R := #$F6#$E6#$C8;
        14 : R := 'Maro';
      End;
    67 :
      Case Lg Of
        1 : R := 'Bubble Shooter';
        2 : R := 'Bubble Shooter';
        3 : R := 'Bubble Shooter';
        4 : R := 'Bubble Shooter';
        5 : R := 'Bubble Shooter';
        6 : R := 'Bubble Shooter';
        7 : R := 'Bubble Shooter';
        8 : R := 'Bubble Shooter';
        9 : R := #$83'o'#$83'u'#$83#$8B#$83'V'#$83#$85#$81'['#$83'^'#$81'[';
        10 : R := #$C5#$DD#$C5#$DD#$C9#$E4#$CA#$D6;
        11 : R := #$B9#$F6#$BA#$ED' '#$BD#$B4#$C5#$CD;
        12 : R := 'Bubble Shooter';
        13 : R := 'Bubble Shooter';
        14 : R := 'Bubble Shooter';
      End;
    68 :
      Case Lg Of
        1 : R := 'Desktop';
        2 : R := 'Arbeitsoberfl'#$84'che';
        3 : R := 'Escritorio';
        4 : R := 'Scrivania';
        5 : R := 'Desktopi';
        6 : R := #$B5'rea de trabalho';
        7 : R := 'Skrivbord';
        8 : R := 'Skrivebord';
        9 : R := #$83'f'#$83'X'#$83'N'#$83'g'#$83'b'#$83'v';
        10 : R := #$D7#$C0#$C3#$E6;
        11 : R := #$B9#$D9#$C5#$C1' '#$C8#$AD#$B8#$E9;
        12 : R := #$90#$A0#$A1#$AE#$E7#$A8#$A9' '#$E1#$E2#$AE#$AB;
        13 : R := #$A9#$CA#$E3#$E5#$E4#$C7' '#$AE#$D7#$D3;
        14 : R := 'Desktop';
      End;
    69 :
      Case Lg Of
        1 : R := 'C:>';
        2 : R := 'C:>';
        3 : R := 'C:>';
        4 : R := 'C:>';
        5 : R := 'C:>';
        6 : R := 'C:>';
        7 : R := 'C:>';
        8 : R := 'C:>';
        9 : R := 'C:>';
        10 : R := 'C:>';
        11 : R := 'C:>';
        12 : R := 'C:>';
        13 : R := '<:C';
        14 : R := 'C:>';
      End;
    70 :
      Case Lg Of
        1 : R := 'C>';
        2 : R := 'C>';
        3 : R := 'C>';
        4 : R := 'C>';
        5 : R := 'C>';
        6 : R := 'C>';
        7 : R := 'C>';
        8 : R := 'C>';
        9 : R := 'C>';
        10 : R := 'C>';
        11 : R := 'C>';
        12 : R := 'C>';
        13 : R := '<C';
        14 : R := 'C>';
      End;
    71 :
      Case Lg Of
        1 : R := 'CEMGEMS';
        2 : R := 'CEMGEMS';
        3 : R := 'CEMGEMS';
        4 : R := 'CEMGEMS';
        5 : R := 'CEMGEMS';
        6 : R := 'CEMGEMS';
        7 : R := 'CEMGEMS';
        8 : R := 'CEMGEMS';
        9 : R := 'CEMGEMS';
        10 : R := 'CEMGEMS';
        11 : R := 'CEMGEMS';
        12 : R := 'CEMGEMS';
        13 : R := 'CEMGEMS';
        14 : R := 'CEMGEMS';
      End;
    72 :
      Case Lg Of
        1 : R := 'CHAIRGUN';
        2 : R := 'CHAIRGUN';
        3 : R := 'CHAIRGUN';
        4 : R := 'CHAIRGUN';
        5 : R := 'CHAIRGUN';
        6 : R := 'CHAIRGUN';
        7 : R := 'CHAIRGUN';
        8 : R := 'CHAIRGUN';
        9 : R := 'CHAIRGUN';
        10 : R := 'CHAIRGUN';
        11 : R := 'CHAIRGUN';
        12 : R := 'CHAIRGUN';
        13 : R := 'CHAIRGUN';
        14 : R := 'CHAIRGUN';
      End;
    73 :
      Case Lg Of
        1 : R := 'CLOCHE.WAV';
        2 : R := 'CLOCHE.WAV';
        3 : R := 'CLOCHE.WAV';
        4 : R := 'CLOCHE.WAV';
        5 : R := 'CLOCHE.WAV';
        6 : R := 'CLOCHE.WAV';
        7 : R := 'CLOCHE.WAV';
        8 : R := 'CLOCHE.WAV';
        9 : R := 'CLOCHE.WAV';
        10 : R := 'CLOCHE.WAV';
        11 : R := 'CLOCHE.WAV';
        12 : R := 'CLOCHE.WAV';
        13 : R := 'CLOCHE.WAV';
        14 : R := 'CLOCHE.WAV';
      End;
    74 :
      Case Lg Of
        1 : R := 'COMSOL';
        2 : R := 'COMSOL';
        3 : R := 'COMSOL';
        4 : R := 'COMSOL';
        5 : R := 'COMSOL';
        6 : R := 'COMSOL';
        7 : R := 'COMSOL';
        8 : R := 'COMSOL';
        9 : R := 'COMSOL';
        10 : R := 'COMSOL';
        11 : R := 'COMSOL';
        12 : R := 'COMSOL';
        13 : R := 'COMSOL';
        14 : R := 'COMSOL';
      End;
    75 :
      Case Lg Of
        1 : R := 'Calculator';
        2 : R := 'Rechner';
        3 : R := 'Calculadora';
        4 : R := 'Calcolatrice';
        5 : R := 'Makin'#$89' llogarit'#$89'se';
        6 : R := 'Calculadora';
        7 : R := 'Kalkylator';
        8 : R := 'Lommeregner';
        9 : R := #$93'd'#$91#$EC;
        10 : R := #$BC#$C6#$CB#$E3#$C6#$F7;
        11 : R := #$B0#$E8#$BB#$EA#$B1#$E2;
        12 : R := #$8A#$A0#$AB#$EC#$AA#$E3#$AB#$EF#$E2#$AE#$E0;
        13 : R := #$C9#$C8#$D3#$A8#$CD#$E4#$C7' '#$C9#$E4#$F9#$C7;
        14 : R := 'Calculator';
      End;
    76 :
      Case Lg Of
        1 : R := 'Calendar';
        2 : R := 'Kalender';
        3 : R := 'Calendario';
        4 : R := 'Calendario';
        5 : R := 'Kalendari';
        6 : R := 'Calend'#$A0'rio';
        7 : R := 'Kalender';
        8 : R := 'Kalender';
        9 : R := #$83'J'#$83#$8C#$83#$93#$83'_'#$81'[';
        10 : R := #$C8#$D5#$C0#$FA;
        11 : R := #$B4#$DE#$B7#$C2;
        12 : R := #$8A#$A0#$AB#$A5#$AD#$A4#$A0#$E0#$EC;
        13 : R := #$EF#$EA#$E8#$E2#$CA#$E4#$C7;
        14 : R := 'Calendar';
      End;
    77 :
      Case Lg Of
        1 : R := 'Camera';
        2 : R := 'Kamera';
        3 : R := 'C'#$A0'mara';
        4 : R := 'Fotocamera';
        5 : R := 'Kamera';
        6 : R := 'C'#$83'mara';
        7 : R := 'Kamera';
        8 : R := 'Kamera';
        9 : R := #$83'J'#$83#$81#$83#$89;
        10 : R := #$CF#$E0#$BB#$FA;
        11 : R := #$C4#$AB#$B8#$DE#$B6#$F3;
        12 : R := #$8A#$A0#$AC#$A5#$E0#$A0;
        13 : R := #$C7#$D1#$EA#$E5#$A8#$E3#$E4#$C7;
        14 : R := 'Camer'#$C7;
      End;
    78 :
      Case Lg Of
        1 : R := 'Canada';
        2 : R := 'Kanada';
        3 : R := 'Canad'#$A0;
        4 : R := 'Canada';
        5 : R := 'Kanadaja';
        6 : R := 'Canad'#$A0;
        7 : R := 'Kanada';
        8 : R := 'Canada';
        9 : R := #$83'J'#$83'i'#$83'_';
        10 : R := #$BC#$D3#$C4#$C3#$B4#$F3;
        11 : R := #$C4#$B3#$B3#$AA#$B4#$D9;
        12 : R := #$8A#$A0#$AD#$A0#$A4#$A0;
        13 : R := #$C7#$CF#$E6#$E3;
        14 : R := 'Canada';
      End;
    79 :
      Case Lg Of
        1 : R := 'Cannonball';
        2 : R := 'Cannonball';
        3 : R := 'Cannonball';
        4 : R := 'Cannonball';
        5 : R := 'Cannonball';
        6 : R := 'Cannonball';
        7 : R := 'Cannonball';
        8 : R := 'Cannonball';
        9 : R := #$90'l'#$8A#$D4#$91#$E5#$96'C';
        10 : R := #$C8#$CB#$CC#$E5#$C5#$DA#$B5#$AF;
        11 : R := #$C0#$CE#$B0#$A3' '#$B4#$EB#$C6#$F7;
        12 : R := #$8F#$E3#$E8#$A5#$E7#$AD#$AE#$A5' '#$EF#$A4#$E0#$AE;
        13 : R := #$C5#$E1#$CF#$E5#$E4#$C7' '#$C9#$E1#$EA#$D0#$E2;
        14 : R := 'Cannonball';
      End;
    80 :
      Case Lg Of
        1 : R := 'Capabilities';
        2 : R := 'F'#$84'higkeiten';
        3 : R := 'Capacidades';
        4 : R := 'Capacit'#$85;
        5 : R := 'Aft'#$89'sit'#$89;
        6 : R := 'Capacidades';
        7 : R := 'Kapacitet';
        8 : R := 'Egenskaber';
        9 : R := #$8B'@'#$94'\';
        10 : R := #$B9#$A6#$C4#$DC;
        11 : R := #$B1#$E2#$B4#$C9;
        12 : R := #$82#$AE#$A7#$AC#$AE#$A6#$AD#$AE#$E1#$E2#$A8;
        13 : R := #$AA#$A8#$EA#$E6#$A8#$E3#$E5#$9D#$C7;
        14 : R := 'Func'#$EE'ii';
      End;
    81 :
      Case Lg Of
        1 : R := 'Display Capabilities';
        2 : R := 'Bildschirmf'#$84'higkeiten';
        3 : R := 'Capacidades de pantalla';
        4 : R := 'Capacit'#$85' dello schermo';
        5 : R := 'Aft'#$89'sit'#$89' e ekranit';
        6 : R := 'Capacidades do ecr'#$C6;
        7 : R := 'Sk'#$84'rmens kapacitet';
        8 : R := 'Sk'#$91'rmens egenskaber';
        9 : R := #$89#$E6#$96#$CA#$82#$CC#$8B'@'#$94'\';
        10 : R := #$C6#$C1#$C4#$BB#$B9#$A6#$C4#$DC;
        11 : R := #$C8#$AD#$B8#$E9' '#$B1#$E2#$B4#$C9;
        12 : R := #$82#$AE#$A7#$AC#$AE#$A6#$AD#$AE#$E1#$E2#$A8' '#$ED#$AA#$E0#$A0#$AD#$A0;
        13 : R := #$C9#$D4#$A8#$D4#$E4#$C7' '#$AA#$A8#$EA#$E6#$A8#$E3#$E5#$C7;
        14 : R := 'Capabilit'#$C7#$EE'ile ecranului';
      End;
    82 :
      Case Lg Of
        1 : R := 'Brick Breaker';
        2 : R := 'Mauerbrecher';
        3 : R := 'Rompeladrillos';
        4 : R := 'Spaccamattoni';
        5 : R := 'Thyej tullat';
        6 : R := 'Quebra-tijolos';
        7 : R := 'Breakout';
        8 : R := 'Breakout';
        9 : R := #$83'u'#$83#$8D#$83'b'#$83'N'#$95#$F6#$82#$B5;
        10 : R := #$B4#$F2#$D7#$A9#$BF#$E9;
        11 : R := #$BA#$AE#$B5#$B9' '#$B1#$FA#$B1#$E2;
        12 : R := #$8A#$A8#$E0#$AF#$A8#$E7#$A8#$AA#$A8;
        13 : R := #$A9#$E8#$D7#$E4#$C7' '#$EF#$EA#$D7#$CD#$CA;
        14 : R := 'Sparge c'#$C7'r'#$C7'mizi';
      End;
    83 :
      Case Lg Of
        1 : R := 'Arrow Puzzle';
        2 : R := 'Pfeil-Puzzle';
        3 : R := 'Rompecabezas de flechas';
        4 : R := 'Rompicapo di frecce';
        5 : R := 'Enigm'#$89' me shigjeta';
        6 : R := 'Quebra-cabe'#$87'as de setas';
        7 : R := 'Pilpussel';
        8 : R := 'Pilepuslespil';
        9 : R := #$96#$EE#$88#$F3#$83'p'#$83'Y'#$83#$8B;
        10 : R := #$BC#$FD#$CD#$B7#$C3#$D5#$CC#$E2;
        11 : R := #$C8#$AD#$BB#$EC#$C7#$A5' '#$C6#$DB#$C1#$F1;
        12 : R := #$83#$AE#$AB#$AE#$A2#$AE#$AB#$AE#$AC#$AA#$A0' '#$E1#$AE' '#$E1#$E2#$E0#$A5
        + #$AB#$AA#$A0#$AC#$A8;
        13 : R := #$EF#$F4#$D3#$99#$C7' '#$D2#$F7#$E4;
        14 : R := 'Puzzle cu s'#$C7'ge'#$EE'i';
      End;
    84 :
      Case Lg Of
        1 : R := 'This computer is in use';
        2 : R := 'Dieser Computer wird verwendet';
        3 : R := 'Este equipo est'#$A0' en uso';
        4 : R := 'Questo computer '#$8A' in uso';
        5 : R := 'Ky kompjuter '#$89'sht'#$89' n'#$89' p'#$89'rdorim';
        6 : R := 'Este computador est'#$A0' em utiliza'#$87#$C6'o';
        7 : R := 'Datorn anv'#$84'nds';
        8 : R := 'Denne computer er i brug';
        9 : R := #$82#$B1#$82#$CC#$83'R'#$83#$93#$83's'#$83#$85#$81'['#$83'^'#$81'['#$82
        + #$CD#$8E'g'#$97'p'#$92#$86#$82#$C5#$81'A';
        10 : R := #$B4#$CB#$BC#$C6#$CB#$E3#$BB#$FA#$D5#$FD#$D4#$DA#$CA#$B9#$D3#$C3#$D6#$D0
        + #$A3#$AC;
        11 : R := #$C0#$CC' '#$C4#$C4#$C7#$BB#$C5#$CD#$B4#$C2' '#$BB#$E7#$BF#$EB' '#$C1#$DF
        + #$C0#$CC#$B8#$E7;
        12 : R := #$9D#$E2#$AE#$E2' '#$AA#$AE#$AC#$AF#$EC#$EE#$E2#$A5#$E0' '#$A8#$E1#$AF#$AE
        + #$AB#$EC#$A7#$E3#$A5#$E2#$E1#$EF;
        13 : R := #$EF#$C7#$CF#$CE#$CA#$D3#$9D#$C7' '#$CF#$EA#$E2' '#$A9#$E8#$D3#$A8#$CD#$E4
        + #$C7' '#$C7#$D0#$E7;
        14 : R := 'Acest computer este '#$8C'n uz';
      End;
    85 :
      Case Lg Of
        1 : R := 'Change';
        2 : R := #$8E'ndern';
        3 : R := 'Cambiar';
        4 : R := 'Cambia';
        5 : R := 'Ndrysho';
        6 : R := 'Alterar';
        7 : R := #$8E'ndra';
        8 : R := 'Skift';
        9 : R := #$95#$CF#$8D'X';
        10 : R := #$B8#$FC#$B8#$C4;
        11 : R := #$BA#$AF#$B0#$E6;
        12 : R := #$88#$A7#$AC#$A5#$AD#$A8#$E2#$EC;
        13 : R := #$D1#$EA#$EA#$F7#$CA;
        14 : R := 'Schimb'#$C7;
      End;
    86 :
      Case Lg Of
        1 : R := 'FTP Client';
        2 : R := 'FTP-Client';
        3 : R := 'Cliente FTP';
        4 : R := 'Client FTP';
        5 : R := 'Klient FTP';
        6 : R := 'Cliente FTP';
        7 : R := 'FTP-klient';
        8 : R := 'FTP-klient';
        9 : R := 'FTP '#$83'N'#$83#$89#$83'C'#$83'A'#$83#$93#$83'g';
        10 : R := 'FTP '#$BF#$CD#$BB#$A7#$B6#$CB;
        11 : R := 'FTP '#$C5#$AC#$B6#$F3#$C0#$CC#$BE#$F0#$C6#$AE;
        12 : R := #$8A#$AB#$A8#$A5#$AD#$E2' FTP';
        13 : R := 'FTP '#$FB#$EA#$E5#$D9;
        14 : R := 'Client FTP';
      End;
    87 :
      Case Lg Of
        1 : R := 'GitHub Client';
        2 : R := 'GitHub-Client';
        3 : R := 'Cliente GitHub';
        4 : R := 'Client GitHub';
        5 : R := 'Klient GitHub';
        6 : R := 'Cliente GitHub';
        7 : R := 'GitHub-klient';
        8 : R := 'GitHub-klient';
        9 : R := 'GitHub '#$83'N'#$83#$89#$83'C'#$83'A'#$83#$93#$83'g';
        10 : R := 'GitHub '#$BF#$CD#$BB#$A7#$B6#$CB;
        11 : R := 'GitHub '#$C5#$AC#$B6#$F3#$C0#$CC#$BE#$F0#$C6#$AE;
        12 : R := #$8A#$AB#$A8#$A5#$AD#$E2' GitHub';
        13 : R := 'GitHub '#$FB#$EA#$E5#$D9;
        14 : R := 'Client GitHub';
      End;
    88 :
      Case Lg Of
        1 : R := 'Gopher Client';
        2 : R := 'Gopher-Client';
        3 : R := 'Cliente Gopher';
        4 : R := 'Client Gopher';
        5 : R := 'Klient Gopher';
        6 : R := 'Cliente Gopher';
        7 : R := 'Gopher-klient';
        8 : R := 'Gopher-klient';
        9 : R := 'Gopher '#$83'N'#$83#$89#$83'C'#$83'A'#$83#$93#$83'g';
        10 : R := 'Gopher '#$BF#$CD#$BB#$A7#$B6#$CB;
        11 : R := 'Gopher '#$C5#$AC#$B6#$F3#$C0#$CC#$BE#$F0#$C6#$AE;
        12 : R := #$8A#$AB#$A8#$A5#$AD#$E2' Gopher';
        13 : R := 'Gopher '#$FB#$EA#$E5#$D9;
        14 : R := 'Client Gopher';
      End;
    89 :
      Case Lg Of
        1 : R := 'IRC Client';
        2 : R := 'IRC-Client';
        3 : R := 'Cliente IRC';
        4 : R := 'Client IRC';
        5 : R := 'Klient IRC';
        6 : R := 'Cliente IRC';
        7 : R := 'IRC-klient';
        8 : R := 'IRC-klient';
        9 : R := 'IRC '#$83'N'#$83#$89#$83'C'#$83'A'#$83#$93#$83'g';
        10 : R := 'IRC '#$BF#$CD#$BB#$A7#$B6#$CB;
        11 : R := 'IRC '#$C5#$AC#$B6#$F3#$C0#$CC#$BE#$F0#$C6#$AE;
        12 : R := #$8A#$AB#$A8#$A5#$AD#$E2' IRC';
        13 : R := 'IRC '#$FB#$EA#$E5#$D9;
        14 : R := 'Client IRC';
      End;
    90 :
      Case Lg Of
        1 : R := 'SSH Client';
        2 : R := 'SSH-Client';
        3 : R := 'Cliente SSH';
        4 : R := 'Client SSH';
        5 : R := 'Klient SSH';
        6 : R := 'Cliente SSH';
        7 : R := 'SSH-klient';
        8 : R := 'SSH-klient';
        9 : R := 'SSH '#$83'N'#$83#$89#$83'C'#$83'A'#$83#$93#$83'g';
        10 : R := 'SSH '#$BF#$CD#$BB#$A7#$B6#$CB;
        11 : R := 'SSH '#$C5#$AC#$B6#$F3#$C0#$CC#$BE#$F0#$C6#$AE;
        12 : R := #$8A#$AB#$A8#$A5#$AD#$E2' SSH';
        13 : R := 'SSH '#$FB#$EA#$E5#$D9;
        14 : R := 'Client SSH';
      End;
    91 :
      Case Lg Of
        1 : R := 'SVN Client';
        2 : R := 'SVN-Client';
        3 : R := 'Cliente SVN';
        4 : R := 'Client SVN';
        5 : R := 'Klient SVN';
        6 : R := 'Cliente SVN';
        7 : R := 'SVN-klient';
        8 : R := 'SVN-klient';
        9 : R := 'SVN '#$83'N'#$83#$89#$83'C'#$83'A'#$83#$93#$83'g';
        10 : R := 'SVN '#$BF#$CD#$BB#$A7#$B6#$CB;
        11 : R := 'SVN '#$C5#$AC#$B6#$F3#$C0#$CC#$BE#$F0#$C6#$AE;
        12 : R := #$8A#$AB#$A8#$A5#$AD#$E2' SVN';
        13 : R := 'SVN '#$FB#$EA#$E5#$D9;
        14 : R := 'Client SVN';
      End;
    92 :
      Case Lg Of
        1 : R := 'Torrent Client';
        2 : R := 'Torrent-Client';
        3 : R := 'Cliente Torrent';
        4 : R := 'Client Torrent';
        5 : R := 'Klient Torrent';
        6 : R := 'Cliente Torrent';
        7 : R := 'Torrent-klient';
        8 : R := 'Torrent-klient';
        9 : R := 'Torrent '#$83'N'#$83#$89#$83'C'#$83'A'#$83#$93#$83'g';
        10 : R := 'Torrent '#$BF#$CD#$BB#$A7#$B6#$CB;
        11 : R := 'Torrent '#$C5#$AC#$B6#$F3#$C0#$CC#$BE#$F0#$C6#$AE;
        12 : R := #$8A#$AB#$A8#$A5#$AD#$E2' Torrent';
        13 : R := 'Torrent '#$FB#$EA#$E5#$D9;
        14 : R := 'Client Torrent';
      End;
    93 :
      Case Lg Of
        1 : R := 'Usenet Client';
        2 : R := 'Usenet-Client';
        3 : R := 'Cliente Usenet';
        4 : R := 'Client Usenet';
        5 : R := 'Klient Usenet';
        6 : R := 'Cliente Usenet';
        7 : R := 'Usenet-klient';
        8 : R := 'Usenet-klient';
        9 : R := 'Usenet '#$83'N'#$83#$89#$83'C'#$83'A'#$83#$93#$83'g';
        10 : R := 'Usenet '#$BF#$CD#$BB#$A7#$B6#$CB;
        11 : R := 'Usenet '#$C5#$AC#$B6#$F3#$C0#$CC#$BE#$F0#$C6#$AE;
        12 : R := #$8A#$AB#$A8#$A5#$AD#$E2' Usenet';
        13 : R := 'Usenet '#$FB#$EA#$E5#$D9;
        14 : R := 'Client Usenet';
      End;
    94 :
      Case Lg Of
        1 : R := 'Paste';
        2 : R := 'Einf'#$81'gen';
        3 : R := 'Pegar';
        4 : R := 'Incolla';
        5 : R := 'Ngjit';
        6 : R := 'Colar';
        7 : R := 'Klistra in';
        8 : R := 'S'#$91't ind';
        9 : R := #$93'\'#$82#$E8#$95't'#$82#$AF;
        10 : R := #$D5#$B3#$CC#$F9;
        11 : R := #$BA#$D9#$BF#$A9#$B3#$D6#$B1#$E2;
        12 : R := #$82#$E1#$E2#$A0#$A2#$A8#$E2#$EC;
        13 : R := #$F8#$D5#$E4;
        14 : R := 'Lipe'#$AD'te';
      End;
    95 :
      Case Lg Of
        1 : R := 'Paste s~hortcut';
        2 : R := 'Verkn'#$81'pfung ~einf'#$81'gen';
        3 : R := 'Pegar acceso ~directo';
        4 : R := 'Incolla ~collegamento';
        5 : R := 'Ngjit shkur~toren';
        6 : R := 'Colar o ~atalho';
        7 : R := 'Klistra in ~genv'#$84'g';
        8 : R := 'S'#$91't ~genvej ind';
        9 : R := #$83'V'#$83#$87#$81'['#$83'g'#$83'J'#$83'b'#$83'g'#$82#$CC#$93'\'#$82#$E8
        + #$95't'#$82#$AF'(~S)';
        10 : R := #$D5#$B3#$CC#$F9#$BF#$EC#$BD#$DD#$B7#$BD#$CA#$BD'(~S)';
        11 : R := #$B9#$D9#$B7#$CE' '#$B0#$A1#$B1#$E2' '#$BA#$D9#$BF#$A9#$B3#$D6#$B1#$E2'(~S)';
        12 : R := #$82#$E1#$E2#$A0#$A2#$A8#$E2#$EC' ~'#$EF#$E0#$AB#$EB#$AA;
        13 : R := '(~T)'#$D1#$A8#$D5#$CA#$CE#$9D#$C7' '#$F8#$D5#$E4;
        14 : R := 'Lipe'#$AD'te ~scurt'#$C7'tura';
      End;
    96 :
      Case Lg Of
        1 : R := 'Comet';
        2 : R := 'Komet';
        3 : R := 'Cometa';
        4 : R := 'Cometa';
        5 : R := 'Kometa';
        6 : R := 'Cometa';
        7 : R := 'Komet';
        8 : R := 'Komet';
        9 : R := #$9C'a'#$90#$AF;
        10 : R := #$E5#$E7#$D0#$C7;
        11 : R := #$C7#$FD#$BC#$BA;
        12 : R := #$8A#$AE#$AC#$A5#$E2#$A0;
        13 : R := #$A9#$E6#$D0#$E5#$E4#$C7;
        14 : R := 'Comet'#$C7;
      End;
    97 :
      Case Lg Of
        1 : R := 'Missile Defense';
        2 : R := 'Raketenabwehr';
        3 : R := 'Defensa antimisiles';
        4 : R := 'Difesa missilistica';
        5 : R := 'Komanda e raketave';
        6 : R := 'Comando de m'#$A1'sseis';
        7 : R := 'Robotf'#$94'rsvar';
        8 : R := 'Missilkommando';
        9 : R := #$83'~'#$83'T'#$83'C'#$83#$8B#$8E'i'#$97#$DF#$95#$94;
        10 : R := #$B5#$BC#$B5#$AF#$D6#$B8#$BB#$D3;
        11 : R := #$B9#$CC#$BB#$E7#$C0#$CF' '#$BB#$E7#$B7#$C9#$BA#$CE;
        12 : R := #$90#$A0#$AA#$A5#$E2#$AD#$A0#$EF' '#$AE#$A1#$AE#$E0#$AE#$AD#$A0;
        13 : R := #$AF#$EA#$D1#$C7#$E8#$D5#$E4#$C7' '#$C9#$CF#$A8#$EA#$E2;
        14 : R := 'Ap'#$C7'rare antirachet'#$C7;
      End;
    98 :
      Case Lg Of
        1 : R := 'Decibel Meter';
        2 : R := 'Dezibelmesser';
        3 : R := 'Medidor de decibelios';
        4 : R := 'Misuratore di decibel';
        5 : R := 'Mat'#$89's decibel'#$89'sh';
        6 : R := 'Medidor de decib'#$82'is';
        7 : R := 'Decibelm'#$84'tare';
        8 : R := 'Decibelm'#$86'ler';
        9 : R := #$83'f'#$83'V'#$83'x'#$83#$8B#$83#$81#$81'['#$83'^'#$81'[';
        10 : R := #$B7#$D6#$B1#$B4#$BC#$C6;
        11 : R := #$B5#$A5#$BD#$C3#$BA#$A7' '#$C3#$F8#$C1#$A4#$B1#$E2;
        12 : R := #$84#$A5#$E6#$A8#$A1#$A5#$AB#$AC#$A5#$E2#$E0;
        13 : R := #$FB#$C8#$EA#$D3#$EA#$CF#$E4#$C7' '#$BC#$A8#$EA#$E2#$E5;
        14 : R := 'Decibelmetru';
      End;
    99 :
      Case Lg Of
        1 : R := 'Setup';
        2 : R := 'Konfiguration';
        3 : R := 'Configuraci'#$A2'n';
        4 : R := 'Configurazione';
        5 : R := 'Konfigurimi';
        6 : R := 'Configura'#$87#$C6'o';
        7 : R := 'Konfiguration';
        8 : R := 'Konfiguration';
        9 : R := #$8D'\'#$90#$AC;
        10 : R := #$C5#$E4#$D6#$C3;
        11 : R := #$B1#$B8#$BC#$BA;
        12 : R := #$8D#$A0#$E1#$E2#$E0#$AE#$A9#$AA#$A0;
        13 : R := #$F2#$EA#$E8#$E3#$CA#$E4#$C7;
        14 : R := 'Configurare';
      End;
    100 :
      Case Lg Of
        1 : R := 'Button setup:';
        2 : R := 'Tastenbelegung:';
        3 : R := 'Configuraci'#$A2'n de botones:';
        4 : R := 'Configurazione pulsanti:';
        5 : R := 'Konfigurimi i butonave:';
        6 : R := 'Configura'#$87#$C6'o dos bot'#$E4'es:';
        7 : R := 'Knappkonfiguration:';
        8 : R := 'Knapkonfiguration:';
        9 : R := #$83'{'#$83'^'#$83#$93#$82#$CC#$8D'\'#$90#$AC':';
        10 : R := #$B0#$B4#$C5#$A5#$C5#$E4#$D6#$C3':';
        11 : R := #$B9#$F6#$C6#$B0' '#$B1#$B8#$BC#$BA':';
        12 : R := #$8D#$A0#$A7#$AD#$A0#$E7#$A5#$AD#$A8#$A5' '#$AA#$AD#$AE#$AF#$AE#$AA':';
        13 : R := ':'#$D1#$C7#$D1#$D2#$99#$C7' '#$F2#$EA#$E8#$E3#$CA;
        14 : R := 'Setare butoane:';
      End;
    101 :
      Case Lg Of
        1 : R := 'System Setup';
        2 : R := 'Systemkonfiguration';
        3 : R := 'Configuraci'#$A2'n del sistema';
        4 : R := 'Configurazione del sistema';
        5 : R := 'Konfigurimi i sistemit';
        6 : R := 'Configura'#$87#$C6'o do sistema';
        7 : R := 'Systemkonfiguration';
        8 : R := 'Systemkonfiguration';
        9 : R := #$83'V'#$83'X'#$83'e'#$83#$80#$90#$DD#$92#$E8;
        10 : R := #$CF#$B5#$CD#$B3#$C9#$E8#$D6#$C3;
        11 : R := #$BD#$C3#$BD#$BA#$C5#$DB' '#$BC#$B3#$C1#$A4;
        12 : R := #$8D#$A0#$E1#$E2#$E0#$AE#$A9#$AA#$A0' '#$E1#$A8#$E1#$E2#$A5#$AC#$EB;
        13 : R := #$EF#$A8#$D8#$E6#$E4#$C7' '#$F2#$EA#$E8#$E3#$CA;
        14 : R := 'Configurare sistem';
      End;
    102 :
      Case Lg Of
        1 : R := 'Confirmations';
        2 : R := 'Best'#$84'tigungen';
        3 : R := 'Confirmaciones';
        4 : R := 'Conferme';
        5 : R := 'Konfirmimet';
        6 : R := 'Confirma'#$87#$E4'es';
        7 : R := 'Bekr'#$84'ftelser';
        8 : R := 'Bekr'#$91'ftelser';
        9 : R := #$8A'm'#$94'F';
        10 : R := #$C8#$B7#$C8#$CF;
        11 : R := #$C8#$AE#$C0#$CE;
        12 : R := #$8F#$AE#$A4#$E2#$A2#$A5#$E0#$A6#$A4#$A5#$AD#$A8#$EF;
        13 : R := #$AA#$C7#$CF#$EA#$E3#$A5#$CA#$E4#$C7;
        14 : R := 'Confirm'#$C7'ri';
      End;
    103 :
      Case Lg Of
        1 : R := 'Remote Desktop Connection';
        2 : R := 'Remotedesktopverbindung';
        3 : R := 'Conexi'#$A2'n a Escritorio remoto';
        4 : R := 'Connessione Desktop remoto';
        5 : R := 'Lidhje me desktop n'#$89' distanc'#$89;
        6 : R := 'Liga'#$87#$C6'o de ambiente remoto';
        7 : R := 'Fj'#$84'rrskrivbordsanslutning';
        8 : R := 'Fjernskrivebordsforbindelse';
        9 : R := #$83#$8A#$83#$82#$81'['#$83'g'#$83'f'#$83'X'#$83'N'#$83'g'#$83'b'#$83'v'#$90
        + #$DA#$91#$B1;
        10 : R := #$D4#$B6#$B3#$CC#$D7#$C0#$C3#$E6#$C1#$AC#$BD#$D3;
        11 : R := #$BF#$F8#$B0#$DD' '#$B5#$A5#$BD#$BA#$C5#$A9#$C5#$E9' '#$BF#$AC#$B0#$E1;
        12 : R := #$93#$A4#$A0#$AB#$A5#$AD#$AD#$EB#$A9' '#$E0#$A0#$A1#$AE#$E7#$A8#$A9' '#$E1
        + #$E2#$AE#$AB;
        13 : R := #$CF#$EA#$EC#$C8#$E4#$C7' '#$A9#$CA#$E3#$E5#$E4#$C7' '#$AE#$D7#$D3' '#$FB
        + #$A8#$D5#$CA#$C7;
        14 : R := 'Conexiune desktop la distan'#$EE#$C7;
      End;
    104 :
      Case Lg Of
        1 : R := 'Video Format Converter';
        2 : R := 'Videoformat-Konverter';
        3 : R := 'Conversor de formato de v'#$A1'deo';
        4 : R := 'Convertitore formato video';
        5 : R := 'Konvertues formati video';
        6 : R := 'Conversor de formato de v'#$A1'deo';
        7 : R := 'Videoformatkonverterare';
        8 : R := 'Videoformatkonverter';
        9 : R := #$83'r'#$83'f'#$83'I'#$8C'`'#$8E#$AE#$95#$CF#$8A#$B7;
        10 : R := #$CA#$D3#$C6#$B5#$B8#$F1#$CA#$BD#$D7#$AA#$BB#$BB#$C6#$F7;
        11 : R := #$BA#$F1#$B5#$F0#$BF#$C0' '#$C7#$FC#$BD#$C4' '#$BA#$AF#$C8#$AF#$B1#$E2;
        12 : R := #$8A#$AE#$AD#$A2#$A5#$E0#$E2#$A5#$E0' '#$A2#$A8#$A4#$A5#$AE#$E4#$AE#$E0
        + #$AC#$A0#$E2#$AE#$A2;
        13 : R := #$E8#$EA#$CF#$EA#$E1#$E4#$C7' '#$AA#$A8#$E2#$EA#$D3#$E6#$CA' '#$FB#$E8#$CD
        + #$E5;
        14 : R := 'Convertor format video';
      End;
    105 :
      Case Lg Of
        1 : R := 'Disk Copy';
        2 : R := 'Datentr'#$84'ger kopieren';
        3 : R := 'Copia de disco';
        4 : R := 'Copia disco';
        5 : R := 'Kopjim disku';
        6 : R := 'C'#$A2'pia de disco';
        7 : R := 'Diskkopiering';
        8 : R := 'Diskkopiering';
        9 : R := #$83'f'#$83'B'#$83'X'#$83'N'#$82#$CC#$83'R'#$83's'#$81'[';
        10 : R := #$B4#$C5#$C5#$CC#$B8#$B4#$D6#$C6;
        11 : R := #$B5#$F0#$BD#$BA#$C5#$A9' '#$BA#$B9#$BB#$E7;
        12 : R := #$8A#$AE#$AF#$A8#$E0#$AE#$A2#$A0#$AD#$A8#$A5' '#$A4#$A8#$E1#$AA#$A0;
        13 : R := #$BE#$D1#$E2#$E4#$C7' '#$AF#$D3#$E6;
        14 : R := 'Copiere disc';
      End;
    106 :
      Case Lg Of
        1 : R := 'CorailDRAW';
        2 : R := 'CorailDRAW';
        3 : R := 'CorailDRAW';
        4 : R := 'CorailDRAW';
        5 : R := 'CorailDRAW';
        6 : R := 'CorailDRAW';
        7 : R := 'CorailDRAW';
        8 : R := 'CorailDRAW';
        9 : R := 'CorailDRAW';
        10 : R := 'CorailDRAW';
        11 : R := 'CorailDRAW';
        12 : R := 'CorailDRAW';
        13 : R := 'CorailDRAW';
        14 : R := 'CorailDRAW';
      End;
    107 :
      Case Lg Of
        1 : R := 'Desktop background color:';
        2 : R := 'Hintergrundfarbe des Desktops:';
        3 : R := 'Color de fondo del escritorio:';
        4 : R := 'Colore di sfondo della scrivania:';
        5 : R := 'Ngjyra e sfondit t'#$89' desktopit:';
        6 : R := 'Cor do fundo do ambiente:';
        7 : R := 'Skrivbordets bakgrundsf'#$84'rg:';
        8 : R := 'Skrivebordets baggrundsfarve:';
        9 : R := #$83'f'#$83'X'#$83'N'#$83'g'#$83'b'#$83'v'#$82#$CC#$94'w'#$8C'i'#$90'F:';
        10 : R := #$D7#$C0#$C3#$E6#$B1#$B3#$BE#$B0#$D1#$D5#$C9#$AB':';
        11 : R := #$B9#$D9#$C5#$C1' '#$C8#$AD#$B8#$E9' '#$B9#$E8#$B0#$E6#$BB#$F6':';
        12 : R := #$96#$A2#$A5#$E2' '#$E4#$AE#$AD#$A0' '#$E0#$A0#$A1#$AE#$E7#$A5#$A3#$AE' '#$E1
        + #$E2#$AE#$AB#$A0':';
        13 : R := ':'#$A9#$CA#$E3#$E5#$E4#$C7' '#$AE#$D7#$D3' '#$C9#$EA#$E1#$E4#$CE' '#$F2
        + #$E8#$E4;
        14 : R := 'Culoarea fundalului desktopului:';
      End;
    108 :
      Case Lg Of
        1 : R := 'Colors:';
        2 : R := 'Farben:';
        3 : R := 'Colores:';
        4 : R := 'Colori:';
        5 : R := 'Ngjyrat:';
        6 : R := 'Cores:';
        7 : R := 'F'#$84'rger:';
        8 : R := 'Farver:';
        9 : R := #$90'F:';
        10 : R := #$D1#$D5#$C9#$AB':';
        11 : R := #$BB#$F6':';
        12 : R := #$96#$A2#$A5#$E2#$A0':';
        13 : R := ':'#$F2#$C7#$E8#$E4#$99#$C7;
        14 : R := 'Culori:';
      End;
    109 :
      Case Lg Of
        1 : R := 'Desktop Colors';
        2 : R := 'Desktop-Farben';
        3 : R := 'Colores del escritorio';
        4 : R := 'Colori della scrivania';
        5 : R := 'Ngjyrat e desktopit';
        6 : R := 'Cores do ambiente';
        7 : R := 'Skrivbordsf'#$84'rger';
        8 : R := 'Skrivebordsfarver';
        9 : R := #$83'f'#$83'X'#$83'N'#$83'g'#$83'b'#$83'v'#$82#$CC#$90'F';
        10 : R := #$D7#$C0#$C3#$E6#$D1#$D5#$C9#$AB;
        11 : R := #$B9#$D9#$C5#$C1' '#$C8#$AD#$B8#$E9' '#$BB#$F6;
        12 : R := #$96#$A2#$A5#$E2#$A0' '#$E0#$A0#$A1#$AE#$E7#$A5#$A3#$AE' '#$E1#$E2#$AE#$AB
        + #$A0;
        13 : R := #$A9#$CA#$E3#$E5#$E4#$C7' '#$AE#$D7#$D3' '#$F2#$C7#$E8#$E4#$C3;
        14 : R := 'Culori desktop';
      End;
    110 :
      Case Lg Of
        1 : R := 'Lode Chaser';
        2 : R := 'Erzader-L'#$84'ufer';
        3 : R := 'Corredor de vetas';
        4 : R := 'Corridore di filoni';
        5 : R := 'Vrapuesi i damar'#$89've';
        6 : R := 'Corredor de fil'#$E4'es';
        7 : R := 'Guldgr'#$84'varen';
        8 : R := 'Guldgraveren';
        9 : R := #$8D'z'#$96#$AC#$83#$89#$83#$93#$83'i'#$81'[';
        10 : R := #$CC#$D4#$BD#$F0#$D5#$DF;
        11 : R := #$B1#$A4#$B8#$C6' '#$B7#$AF#$B3#$CA;
        12 : R := #$87#$AE#$AB#$AE#$E2#$AE#$A8#$E1#$AA#$A0#$E2#$A5#$AB#$EC;
        13 : R := #$EF#$CC#$A8#$E6#$E5#$E4#$C7' '#$C1#$C7#$CF#$D9;
        14 : R := 'Goana dup'#$C7' aur';
      End;
    111 :
      Case Lg Of
        1 : R := 'Short';
        2 : R := 'Kurz';
        3 : R := 'Corta';
        4 : R := 'Corta';
        5 : R := 'E shkurt'#$89'r';
        6 : R := 'Curta';
        7 : R := 'Kort';
        8 : R := 'Kort';
        9 : R := #$92'Z'#$82#$A2;
        10 : R := #$B6#$CC;
        11 : R := #$C2#$AA#$B0#$D4;
        12 : R := #$8A#$AE#$E0#$AE#$E2#$AA#$A8#$A9;
        13 : R := #$D1#$EA#$D5#$E2;
        14 : R := 'Scurt'#$C7;
      End;
    112 :
      Case Lg Of
        1 : R := 'Cop~y disk...';
        2 : R := 'Datentr'#$84'ger ~kopieren...';
        3 : R := 'Co~piar disco...';
        4 : R := 'Co~pia disco...';
        5 : R := '~Kopjo diskun...';
        6 : R := 'Co~piar o disco...';
        7 : R := '~Kopiera disk...';
        8 : R := '~Kopi'#$82'r disk...';
        9 : R := #$83'f'#$83'B'#$83'X'#$83'N'#$82#$CC#$83'R'#$83's'#$81'[(~Y)...';
        10 : R := #$B8#$B4#$D6#$C6#$B4#$C5#$C5#$CC'(~Y)...';
        11 : R := #$B5#$F0#$BD#$BA#$C5#$A9' '#$BA#$B9#$BB#$E7'(~Y)...';
        12 : R := #$8A#$AE#$AF#$A8#$E0#$AE#$A2#$A0#$E2#$EC' ~'#$A4#$A8#$E1#$AA'...';
        13 : R := '...(~C)'#$BE#$D1#$E2#$E4#$C7' '#$AF#$D3#$E6;
        14 : R := 'Co~piaz'#$C7' discul...';
      End;
    113 :
      Case Lg Of
        1 : R := 'Craps';
        2 : R := 'Craps';
        3 : R := 'Craps';
        4 : R := 'Craps';
        5 : R := 'Craps';
        6 : R := 'Craps';
        7 : R := 'Craps';
        8 : R := 'Craps';
        9 : R := #$83'N'#$83#$89#$83'b'#$83'v'#$83'X';
        10 : R := #$BB#$A8#$C6#$EC#$F7#$BB;
        11 : R := #$C5#$A9#$B7#$A6#$BD#$BA;
        12 : R := #$8A#$E0#$ED#$AF#$E1;
        13 : R := #$BC#$C8#$C7#$D1#$E3;
        14 : R := 'Craps';
      End;
    114 :
      Case Lg Of
        1 : R := 'Create ~another';
        2 : R := 'Weiteres ~erstellen';
        3 : R := 'Crear ~otro';
        4 : R := 'Crea ~un altro';
        5 : R := 'Krijo nj'#$89' ~tjet'#$89'r';
        6 : R := 'Criar ~outro';
        7 : R := 'Skapa ~en till';
        8 : R := 'Opret ~en til';
        9 : R := #$82#$E0#$82#$A4'1'#$82#$C2#$8D#$EC#$90#$AC'(~A)';
        10 : R := #$D4#$D9#$B4#$B4#$BD#$A8#$D2#$BB#$B8#$F6'(~A)';
        11 : R := #$C7#$CF#$B3#$AA' '#$B4#$F5' '#$B8#$B8#$B5#$E9#$B1#$E2'(~A)';
        12 : R := #$91#$AE#$A7#$A4#$A0#$E2#$EC' '#$A4#$E0#$E3'~'#$A3#$AE#$A9;
        13 : R := '(~N)'#$D1#$CE#$C2' '#$C1#$A8#$D4#$E6#$C7;
        14 : R := 'Creeaz'#$C7' ~altul';
      End;
    115 :
      Case Lg Of
        1 : R := 'Create ~shortcut';
        2 : R := 'Verkn'#$81'pfung ~erstellen';
        3 : R := 'Crear ~acceso directo';
        4 : R := 'Crea ~collegamento';
        5 : R := 'Krijo nj'#$89' ~shkurtore';
        6 : R := 'Criar um ~atalho';
        7 : R := 'Skapa ~genv'#$84'g';
        8 : R := 'Opret ~genvej';
        9 : R := #$83'V'#$83#$87#$81'['#$83'g'#$83'J'#$83'b'#$83'g'#$82#$CC#$8D#$EC#$90#$AC
        + '(~S)';
        10 : R := #$B4#$B4#$BD#$A8#$BF#$EC#$BD#$DD#$B7#$BD#$CA#$BD'(~S)';
        11 : R := #$B9#$D9#$B7#$CE' '#$B0#$A1#$B1#$E2' '#$B8#$B8#$B5#$E9#$B1#$E2'(~S)';
        12 : R := #$91#$AE#$A7#$A4#$A0#$E2#$EC' ~'#$EF#$E0#$AB#$EB#$AA;
        13 : R := '(~R)'#$D1#$A8#$D5#$CA#$CE#$C7' '#$C1#$A8#$D4#$E6#$C7;
        14 : R := 'Creeaz'#$C7' ~scurt'#$C7'tur'#$C7;
      End;
    116 :
      Case Lg Of
        1 : R := 'Candy Muncher';
        2 : R := 'Bonbonfresser';
        3 : R := 'Come-caramelos';
        4 : R := 'Mangiacaramelle';
        5 : R := 'Ngr'#$89'n'#$89'si i karameleve';
        6 : R := 'Come-Doces';
        7 : R := 'Godis'#$84'taren';
        8 : R := 'Slik'#$91'deren';
        9 : R := #$83'L'#$83#$83#$83#$93#$83'f'#$83'B'#$83'C'#$81'['#$83'^'#$81'[';
        10 : R := #$B3#$D4#$CC#$C7#$B9#$FB;
        11 : R := #$BB#$E7#$C5#$C1' '#$B8#$D4#$B1#$E2;
        12 : R := #$8F#$AE#$A6#$A8#$E0#$A0#$E2#$A5#$AB#$EC' '#$AA#$AE#$AD#$E4#$A5#$E2;
        13 : R := #$E9#$E8#$E4#$CD#$E4#$C7' '#$FB#$E3#$C2;
        14 : R := 'M'#$C7'n'#$83'nc'#$C7'-bomboane';
      End;
    117 :
      Case Lg Of
        1 : R := 'Cyan';
        2 : R := 'Cyan';
        3 : R := 'Cian';
        4 : R := 'Ciano';
        5 : R := 'Cian';
        6 : R := 'Ciano';
        7 : R := 'Cyan';
        8 : R := 'Cyan';
        9 : R := #$83'V'#$83'A'#$83#$93;
        10 : R := #$C7#$E0#$C9#$AB;
        11 : R := #$C3#$BB#$B7#$CF;
        12 : R := #$83#$AE#$AB#$E3#$A1#$AE#$A9;
        13 : R := #$FD#$E8#$A8#$E5#$D3;
        14 : R := 'Cyan';
      End;
    118 :
      Case Lg Of
        1 : R := 'Dark Cyan';
        2 : R := 'Dunkelcyan';
        3 : R := 'Cian oscuro';
        4 : R := 'Ciano scuro';
        5 : R := 'Cian i err'#$89't';
        6 : R := 'Ciano escuro';
        7 : R := 'M'#$94'rk cyan';
        8 : R := 'M'#$9B'rk cyan';
        9 : R := #$94'Z'#$82#$A2#$83'V'#$83'A'#$83#$93;
        10 : R := #$C9#$EE#$C7#$E0#$C9#$AB;
        11 : R := #$C1#$F8#$C7#$D1' '#$C3#$BB#$B7#$CF;
        12 : R := #$92#$A5#$AC#$AD#$AE'-'#$A3#$AE#$AB#$E3#$A1#$AE#$A9;
        13 : R := #$F2#$E3#$C7#$CF' '#$FD#$E8#$A8#$E5#$D3;
        14 : R := 'Cyan '#$8C'nchis';
      End;
    119 :
      Case Lg Of
        1 : R := 'DEMARRE.WAV';
        2 : R := 'DEMARRE.WAV';
        3 : R := 'DEMARRE.WAV';
        4 : R := 'DEMARRE.WAV';
        5 : R := 'DEMARRE.WAV';
        6 : R := 'DEMARRE.WAV';
        7 : R := 'DEMARRE.WAV';
        8 : R := 'DEMARRE.WAV';
        9 : R := 'DEMARRE.WAV';
        10 : R := 'DEMARRE.WAV';
        11 : R := 'DEMARRE.WAV';
        12 : R := 'DEMARRE.WAV';
        13 : R := 'DEMARRE.WAV';
        14 : R := 'DEMARRE.WAV';
      End;
    120 :
      Case Lg Of
        1 : R := 'DOS Full Screen';
        2 : R := 'DOS-Vollbild';
        3 : R := 'DOS pantalla completa';
        4 : R := 'DOS a schermo intero';
        5 : R := 'DOS n'#$89' ekran t'#$89' plot'#$89;
        6 : R := 'DOS em ecr'#$C6' inteiro';
        7 : R := 'DOS i helsk'#$84'rm';
        8 : R := 'DOS i fuld sk'#$91'rm';
        9 : R := 'DOS '#$91'S'#$89#$E6#$96#$CA;
        10 : R := 'DOS '#$C8#$AB#$C6#$C1;
        11 : R := 'DOS '#$C0#$FC#$C3#$BC' '#$C8#$AD#$B8#$E9;
        12 : R := 'DOS '#$AD#$A0' '#$A2#$A5#$E1#$EC' '#$ED#$AA#$E0#$A0#$AD;
        13 : R := #$C9#$D4#$A8#$D4#$E4#$C7' '#$C1#$FB#$E5' DOS';
        14 : R := 'DOS pe tot ecranul';
      End;
    121 :
      Case Lg Of
        1 : R := 'Checkers';
        2 : R := 'Dame';
        3 : R := 'Damas';
        4 : R := 'Dama';
        5 : R := 'Dam'#$89;
        6 : R := 'Damas';
        7 : R := 'Dam';
        8 : R := 'Dam';
        9 : R := #$83'`'#$83'F'#$83'b'#$83'J'#$81'[';
        10 : R := #$CC#$F8#$C6#$E5;
        11 : R := #$C3#$BC#$C4#$BF;
        12 : R := #$98#$A0#$E8#$AA#$A8;
        13 : R := #$A8#$E5#$C7#$CF#$E4#$C7;
        14 : R := 'Dame';
      End;
    122 :
      Case Lg Of
        1 : R := 'Denmark';
        2 : R := 'D'#$84'nemark';
        3 : R := 'Dinamarca';
        4 : R := 'Danimarca';
        5 : R := 'Danimarka';
        6 : R := 'Dinamarca';
        7 : R := 'Danmark';
        8 : R := 'Danmark';
        9 : R := #$83'f'#$83#$93#$83'}'#$81'['#$83'N';
        10 : R := #$B5#$A4#$C2#$F3;
        11 : R := #$B5#$A7#$B8#$B6#$C5#$A9;
        12 : R := #$84#$A0#$AD#$A8#$EF;
        13 : R := #$FC#$D1#$A8#$E5#$E6#$CF#$E4#$C7;
        14 : R := 'Danemarca';
      End;
    123 :
      Case Lg Of
        1 : R := 'Date';
        2 : R := 'Datum';
        3 : R := 'Fecha';
        4 : R := 'Data';
        5 : R := 'Data';
        6 : R := 'Data';
        7 : R := 'Datum';
        8 : R := 'Dato';
        9 : R := #$93#$FA#$95't';
        10 : R := #$C8#$D5#$C6#$DA;
        11 : R := #$B3#$AF#$C2#$A5;
        12 : R := #$84#$A0#$E2#$A0;
        13 : R := #$AF#$EA#$D1#$A8#$CA#$E4#$C7;
        14 : R := 'Dat'#$C7;
      End;
    124 :
      Case Lg Of
        1 : R := 'Decimals:';
        2 : R := 'Dezimalstellen:';
        3 : R := 'Decimales:';
        4 : R := 'Decimali:';
        5 : R := 'Shifra dhjetore:';
        6 : R := 'Casas decimais:';
        7 : R := 'Decimaler:';
        8 : R := 'Decimaler:';
        9 : R := #$8F#$AC#$90#$94#$8C#$85#$90#$94':';
        10 : R := #$D0#$A1#$CA#$FD#$CE#$BB#$CA#$FD':';
        11 : R := #$BC#$D2#$BC#$F6' '#$C0#$DA#$B8#$B4#$BC#$F6':';
        12 : R := #$84#$E0#$AE#$A1#$AD#$EB#$E5' '#$A7#$AD#$A0#$AA#$AE#$A2':';
        13 : R := ':'#$C9#$EA#$D1#$D4#$EC#$E4#$C7' '#$FB#$D2#$A8#$E6#$E5#$E4#$C7;
        14 : R := 'Zecimale:';
      End;
    125 :
      Case Lg Of
        1 : R := 'Confirm before:';
        2 : R := 'Best'#$84'tigung anfordern vor:';
        3 : R := 'Pedir confirmaci'#$A2'n antes de:';
        4 : R := 'Chiedi conferma prima di:';
        5 : R := 'K'#$89'rko konfirmim para:';
        6 : R := 'Pedir confirma'#$87#$C6'o antes de:';
        7 : R := 'Beg'#$84'r bekr'#$84'ftelse f'#$94're:';
        8 : R := 'Bed om bekr'#$91'ftelse f'#$9B'r:';
        9 : R := #$8E#$9F#$82#$CC#$91#$80#$8D#$EC#$82#$CC#$91'O'#$82#$C9#$8A'm'#$94'F'#$82
        + #$B7#$82#$E9':';
        10 : R := #$D2#$D4#$CF#$C2#$B2#$D9#$D7#$F7#$C7#$B0#$D2#$AA#$C7#$F3#$C8#$B7#$C8#$CF
        + ':';
        11 : R := #$B4#$D9#$C0#$BD' '#$C0#$DB#$BE#$F7' '#$C0#$FC#$BF#$A1' '#$C8#$AE#$C0#$CE
        + ':';
        12 : R := #$87#$A0#$AF#$E0#$A0#$E8#$A8#$A2#$A0#$E2#$EC' '#$AF#$AE#$A4#$E2#$A2#$A5
        + #$E0#$A6#$A4#$A5#$AD#$A8#$A5' '#$AF#$A5#$E0#$A5#$A4':';
        13 : R := ':'#$FB#$C8#$E2' '#$CF#$EA#$E3#$A5#$CA#$E4#$C7' '#$A9#$E4#$D7;
        14 : R := 'Confirm'#$C7' '#$8C'nainte de:';
      End;
    126 :
      Case Lg Of
        1 : R := 'Chemistry Drawing';
        2 : R := 'Chemie-Zeichnung';
        3 : R := 'Dibujo qu'#$A1'mico';
        4 : R := 'Disegno chimico';
        5 : R := 'Vizatim kimik';
        6 : R := 'Desenho de qu'#$A1'mica';
        7 : R := 'Kemiritning';
        8 : R := 'Kemitegning';
        9 : R := #$89#$BB#$8A'w'#$8D'\'#$91#$A2#$90'}';
        10 : R := #$BB#$AF#$D1#$A7#$BB#$E6#$CD#$BC;
        11 : R := #$C8#$AD#$C7#$D0' '#$B1#$D7#$B8#$AE#$B1#$E2;
        12 : R := #$95#$A8#$AC#$A8#$E7#$A5#$E1#$AA#$A8#$A5' '#$E1#$E5#$A5#$AC#$EB;
        13 : R := #$F6#$C6#$A8#$EA#$E5#$EA#$E3#$E4#$C7' '#$EF#$D3#$D1#$E4#$C7;
        14 : R := 'Desen chimic';
      End;
    127 :
      Case Lg Of
        1 : R := 'Developer Kit';
        2 : R := 'Developer Kit';
        3 : R := 'Developer Kit';
        4 : R := 'Developer Kit';
        5 : R := 'Developer Kit';
        6 : R := 'Developer Kit';
        7 : R := 'Developer Kit';
        8 : R := 'Developer Kit';
        9 : R := #$8A'J'#$94#$AD#$8E#$D2#$83'L'#$83'b'#$83'g';
        10 : R := #$BF#$AA#$B7#$A2#$B9#$A4#$BE#$DF#$B0#$FC;
        11 : R := #$B0#$B3#$B9#$DF#$C0#$DA' '#$C5#$B0#$C6#$AE;
        12 : R := 'Developer Kit';
        13 : R := 'Developer Kit';
        14 : R := 'Developer Kit';
      End;
    128 :
      Case Lg Of
        1 : R := '~HTML document';
        2 : R := '~HTML-Dokument';
        3 : R := 'Documento ~HTML';
        4 : R := 'Documento ~HTML';
        5 : R := 'Dokument ~HTML';
        6 : R := 'Documento ~HTML';
        7 : R := '~HTML-dokument';
        8 : R := '~HTML-dokument';
        9 : R := 'HTML '#$95#$B6#$8F#$91'(~H)';
        10 : R := 'HTML '#$CE#$C4#$B5#$B5'(~H)';
        11 : R := 'HTML '#$B9#$AE#$BC#$AD'(~H)';
        12 : R := '~'#$84#$AE#$AA#$E3#$AC#$A5#$AD#$E2' HTML';
        13 : R := '(HTML(~H '#$CF#$E6#$CA#$D3#$E5;
        14 : R := 'Document ~HTML';
      End;
    129 :
      Case Lg Of
        1 : R := '~Text document';
        2 : R := '~Textdokument';
        3 : R := 'Documento de ~texto';
        4 : R := 'Documento di ~testo';
        5 : R := 'Dokument ~teksti';
        6 : R := 'Documento de ~texto';
        7 : R := '~Textdokument';
        8 : R := '~Tekstdokument';
        9 : R := #$83'e'#$83'L'#$83'X'#$83'g'#$95#$B6#$8F#$91'(~T)';
        10 : R := #$CE#$C4#$B1#$BE#$CE#$C4#$B5#$B5'(~T)';
        11 : R := #$C5#$D8#$BD#$BA#$C6#$AE' '#$B9#$AE#$BC#$AD'(~T)';
        12 : R := '~'#$92#$A5#$AA#$E1#$E2#$AE#$A2#$EB#$A9' '#$A4#$AE#$AA#$E3#$AC#$A5#$AD#$E2;
        13 : R := '(~T)'#$F6#$D5#$E6' '#$CF#$E6#$CA#$D3#$E5;
        14 : R := 'Document ~text';
      End;
    130 :
      Case Lg Of
        1 : R := 'Dominoes';
        2 : R := 'Domino';
        3 : R := 'Domin'#$A2;
        4 : R := 'Domino';
        5 : R := 'Domino';
        6 : R := 'Domin'#$A2;
        7 : R := 'Domino';
        8 : R := 'Domino';
        9 : R := #$83'h'#$83'~'#$83'm';
        10 : R := #$B6#$E0#$C3#$D7#$C5#$B5#$B9#$C7#$C5#$C6;
        11 : R := #$B5#$B5#$B9#$CC#$B3#$EB;
        12 : R := #$84#$AE#$AC#$A8#$AD#$AE;
        13 : R := #$E8#$E6#$EA#$E5#$E8#$CF#$E4#$C7;
        14 : R := 'Domino';
      End;
    131 :
      Case Lg Of
        1 : R := 'Folder';
        2 : R := 'Ordner';
        3 : R := 'Carpeta';
        4 : R := 'Cartella';
        5 : R := 'Dosje';
        6 : R := 'Pasta';
        7 : R := 'Mapp';
        8 : R := 'Mappe';
        9 : R := #$83't'#$83'H'#$83#$8B#$83'_'#$81'[';
        10 : R := #$CE#$C4#$BC#$FE#$BC#$D0;
        11 : R := #$C6#$FA#$B4#$F5;
        12 : R := #$8F#$A0#$AF#$AA#$A0;
        13 : R := #$CF#$E4#$CC#$E5;
        14 : R := 'Dosar';
      End;
    132 :
      Case Lg Of
        1 : R := 'Double-click';
        2 : R := 'Doppelklick';
        3 : R := 'Doble clic';
        4 : R := 'Doppio clic';
        5 : R := 'Klikim i dyfisht'#$89;
        6 : R := 'Duplo clique';
        7 : R := 'Dubbelklick';
        8 : R := 'Dobbeltklik';
        9 : R := #$83'_'#$83'u'#$83#$8B#$83'N'#$83#$8A#$83'b'#$83'N';
        10 : R := #$CB#$AB#$BB#$F7;
        11 : R := #$B5#$CE' '#$B9#$F8' '#$C5#$AC#$B8#$AF;
        12 : R := #$84#$A2#$AE#$A9#$AD#$AE#$A9' '#$E9#$A5#$AB#$E7#$AE#$AA;
        13 : R := #$AD#$E8#$CF#$D2#$E5#$E4#$C7' '#$D1#$E2#$E6#$E4#$C7;
        14 : R := 'Dublu clic';
      End;
    133 :
      Case Lg Of
        1 : R := 'Double-click: drag the slider, then double-click in the test area (it changes color if the double-click is recognized). Tracking speed: distance the pointer travels for the same mouse movement.';
        2 : R := 'Doppelklick: Regler ziehen, dann im Testbereich doppelklicken (er '#$84
        + 'ndert die Farbe, wenn der Doppelklick erkannt wird). Zeigergeschwindigkeit: Weg des Zeigers bei gleicher Mausbewegung.';
        3 : R := 'Doble clic: mueva el control y haga doble clic en la zona de prueba (cambia de color si se reconoce el doble clic). Velocidad del puntero: distancia recorrida por el puntero para un mismo movimiento del rat'#$A2
        + 'n.';
        4 : R := 'Doppio clic: trascinare il cursore, poi fare doppio clic nell'#39'area di prova (cambia colore se il doppio clic '#$8A
        + ' riconosciuto). Velocit'#$85' del puntatore: distanza percorsa dal puntatore per uno stesso movimento del mouse.';
        5 : R := 'Klikim i dyfisht'#$89': l'#$89'vizni rr'#$89'shqit'#$89'sin, pastaj klikoni dy her'#$89
        + ' n'#$89' zon'#$89'n e prov'#$89's (ndryshon ngjyr'#$89' n'#$89'se klikimi njihet). Shpejt'#$89
        + 'sia: distanca q'#$89' p'#$89'rshkon treguesi p'#$89'r t'#$89' nj'#$89'jt'#$89
        + 'n l'#$89'vizje t'#$89' miut.';
        6 : R := 'Duplo clique: mova o cursor e fa'#$87'a duplo clique na zona de teste (muda de cor se o duplo clique for reconhecido). Velocidade: dist'#$83
        + 'ncia percorrida pelo ponteiro para um mesmo movimento do rato.';
        7 : R := 'Dubbelklick: dra reglaget och dubbelklicka sedan i testytan (den byter f'#$84
        + 'rg om dubbelklicket k'#$84'nns igen). Hastighet: hur l'#$86'ngt pekaren flyttas f'#$94
        + 'r samma r'#$94'relse med musen.';
        8 : R := 'Dobbeltklik: tr'#$91'k skyderen, og dobbeltklik derefter i testfeltet (det skifter farve, hvis dobbeltklikket genkendes). Hastighed: hvor langt mark'#$9B
        + 'ren flytter sig for samme bev'#$91'gelse af musen.';
        9 : R := #$83'_'#$83'u'#$83#$8B#$83'N'#$83#$8A#$83'b'#$83'N: '#$83'X'#$83#$89#$83
        + 'C'#$83'_'#$81'['#$82#$F0#$93#$AE#$82#$A9#$82#$B5#$81'A'#$83'e'#$83'X'#$83
        + 'g'#$97#$CC#$88#$E6#$82#$F0#$83'_'#$83'u'#$83#$8B#$83'N'#$83#$8A#$83'b'#$83
        + 'N'#$82#$B5#$82#$DC#$82#$B7' ('#$94'F'#$8E#$AF#$82#$B3#$82#$EA#$82#$E9#$82
        + #$C6#$90'F'#$82#$AA#$95#$CF#$82#$ED#$82#$E8#$82#$DC#$82#$B7')'#$81'B'#$88
        + #$DA#$93#$AE#$91#$AC#$93'x: '#$93#$AF#$82#$B6#$83'}'#$83'E'#$83'X'#$82#$CC
        + #$93#$AE#$82#$AB#$82#$C5#$83'|'#$83'C'#$83#$93#$83'^'#$81'['#$82#$AA#$88
        + #$DA#$93#$AE#$82#$B7#$82#$E9#$8B#$97#$97#$A3#$81'B';
        10 : R := #$CB#$AB#$BB#$F7': '#$CD#$CF#$B6#$AF#$BB#$AC#$BF#$E9#$A3#$AC#$C8#$BB#$BA
        + #$F3#$D4#$DA#$B2#$E2#$CA#$D4#$C7#$F8#$D3#$F2#$D6#$D0#$CB#$AB#$BB#$F7' ('#$CA
        + #$B6#$B1#$F0#$B5#$BD#$CB#$AB#$BB#$F7#$CA#$B1#$B8#$C3#$C7#$F8#$D3#$F2#$BB
        + #$E1#$B1#$E4#$C9#$AB')'#$A1#$A3#$D2#$C6#$B6#$AF#$CB#$D9#$B6#$C8': '#$CA
        + #$F3#$B1#$EA#$D2#$C6#$B6#$AF#$CF#$E0#$CD#$AC#$CA#$B1#$D6#$B8#$D5#$EB#$D2
        + #$C6#$B6#$AF#$B5#$C4#$BE#$E0#$C0#$EB#$A1#$A3;
        11 : R := #$B5#$CE' '#$B9#$F8' '#$C5#$AC#$B8#$AF': '#$BD#$BD#$B6#$F3#$C0#$CC#$B4#$F5
        + #$B8#$A6' '#$B2#$F6' '#$B4#$D9#$C0#$BD' '#$C5#$D7#$BD#$BA#$C6#$AE' '#$BF
        + #$B5#$BF#$AA#$C0#$BB' '#$B5#$CE' '#$B9#$F8' '#$C5#$AC#$B8#$AF#$C7#$CF#$BD
        + #$CA#$BD#$C3#$BF#$C0'('#$C0#$CE#$BD#$C4#$B5#$C7#$B8#$E9' '#$BB#$F6#$C0#$CC
        + ' '#$B9#$D9#$B2#$F2#$B4#$CF#$B4#$D9'). '#$C0#$CC#$B5#$BF' '#$BC#$D3#$B5
        + #$B5': '#$B0#$B0#$C0#$BA' '#$B8#$B6#$BF#$EC#$BD#$BA' '#$BF#$F2#$C1#$F7#$C0
        + #$D3#$BF#$A1' '#$C6#$F7#$C0#$CE#$C5#$CD#$B0#$A1' '#$C0#$CC#$B5#$BF#$C7#$CF
        + #$B4#$C2' '#$B0#$C5#$B8#$AE'.';
        12 : R := #$84#$A2#$AE#$A9#$AD#$AE#$A9' '#$E9#$A5#$AB#$E7#$AE#$AA': '#$AF#$A5#$E0
        + #$A5#$A4#$A2#$A8#$AD#$EC#$E2#$A5' '#$AF#$AE#$AB#$A7#$E3#$AD#$AE#$AA' '#$A8
        + ' '#$A4#$A2#$A0#$A6#$A4#$EB' '#$E9#$A5#$AB#$AA#$AD#$A8#$E2#$A5' '#$A2' '#$AE
        + #$A1#$AB#$A0#$E1#$E2#$A8' '#$AF#$E0#$AE#$A2#$A5#$E0#$AA#$A8' ('#$AE#$AD
        + #$A0' '#$AC#$A5#$AD#$EF#$A5#$E2' '#$E6#$A2#$A5#$E2', '#$A5#$E1#$AB#$A8' '#$A4
        + #$A2#$AE#$A9#$AD#$AE#$A9' '#$E9#$A5#$AB#$E7#$AE#$AA' '#$E0#$A0#$E1#$AF#$AE
        + #$A7#$AD#$A0#$AD'). '#$91#$AA#$AE#$E0#$AE#$E1#$E2#$EC' '#$AF#$A5#$E0#$A5
        + #$AC#$A5#$E9#$A5#$AD#$A8#$EF': '#$E0#$A0#$E1#$E1#$E2#$AE#$EF#$AD#$A8#$A5
        + ', '#$AF#$E0#$AE#$E5#$AE#$A4#$A8#$AC#$AE#$A5' '#$E3#$AA#$A0#$A7#$A0#$E2
        + #$A5#$AB#$A5#$AC' '#$AF#$E0#$A8' '#$AE#$A4#$AD#$AE#$AC' '#$A8' '#$E2#$AE
        + #$AC' '#$A6#$A5' '#$A4#$A2#$A8#$A6#$A5#$AD#$A8#$A8' '#$AC#$EB#$E8#$A8'.';
        13 : R := '.'#$C9#$D1#$A5#$E1#$E4#$C7' '#$C9#$E3#$D1#$CD' '#$BC#$E1#$E6#$E4' '#$D1
        + #$D4#$C4#$E5#$E4#$C7' '#$A8#$F4#$EC#$D7#$E2#$EA' '#$F6#$CA#$E4#$C7' '#$C9
        + #$E1#$A8#$D3#$E5#$E4#$C7' :'#$C9#$E3#$D1#$CD#$E4#$C7' '#$C9#$D9#$D1#$D3
        + ' .('#$AD#$E8#$CF#$D2#$E5#$E4#$C7' '#$D1#$E2#$E6#$E4#$C7' '#$F5#$E4#$D9
        + ' '#$BA#$D1#$EC#$CA#$E4#$C7' '#$EF#$CA' '#$C7#$D0#$C7' '#$A8#$F4#$E6#$E8
        + #$E4' '#$D1#$EA#$F7#$CA#$EA') '#$D1#$A8#$C8#$CA#$CE#$9D#$C7' '#$C9#$E2#$D7
        + #$E6#$E5' '#$F6#$E1' '#$A8#$CC#$E8#$CF#$D2#$E5' '#$C7#$D1#$E2#$E6' '#$D1
        + #$E2#$E6#$C7' '#$EF#$CB' '#$F8#$E4#$D2#$E6#$E5#$E4#$C7' '#$D1#$D4#$C4#$E5
        + #$E4#$C7' '#$FC#$D1#$CD' :'#$AD#$E8#$CF#$D2#$E5#$E4#$C7' '#$D1#$E2#$E6#$E4
        + #$C7;
        14 : R := 'Dublu clic: trage'#$EE'i cursorul, apoi face'#$EE'i dublu clic '#$8C'n zona de test ('#$8C
        + #$AD'i schimb'#$C7' culoarea dac'#$C7' dublul clic este recunoscut). Vitez'#$C7
        + ' de deplasare: distan'#$EE'a parcurs'#$C7' de indicator pentru aceea'#$AD
        + 'i mi'#$AD'care a mouse-ului.';
      End;
    134 :
      Case Lg Of
        1 : R := 'Chess';
        2 : R := 'Schach';
        3 : R := 'Ajedrez';
        4 : R := 'Scacchi';
        5 : R := 'Shah';
        6 : R := 'Xadrez';
        7 : R := 'Schack';
        8 : R := 'Skak';
        9 : R := #$83'`'#$83'F'#$83'X';
        10 : R := #$B9#$FA#$BC#$CA#$CF#$F3#$C6#$E5;
        11 : R := #$C3#$BC#$BD#$BA;
        12 : R := #$98#$A0#$E5#$AC#$A0#$E2#$EB;
        13 : R := #$AD#$E6#$D1#$D7#$D4#$E4#$C7;
        14 : R := #$B8'ah';
      End;
    135 :
      Case Lg Of
        1 : R := 'Display';
        2 : R := 'Bildschirm';
        3 : R := 'Pantalla';
        4 : R := 'Schermo';
        5 : R := 'Ekrani';
        6 : R := 'Ecr'#$C6;
        7 : R := 'Sk'#$84'rm';
        8 : R := 'Sk'#$91'rm';
        9 : R := #$89#$E6#$96#$CA;
        10 : R := #$C6#$C1#$C4#$BB;
        11 : R := #$C8#$AD#$B8#$E9;
        12 : R := #$9D#$AA#$E0#$A0#$AD;
        13 : R := #$C9#$D4#$A8#$D4#$E4#$C7;
        14 : R := 'Ecran';
      End;
    136 :
      Case Lg Of
        1 : R := 'Hex Editor';
        2 : R := 'Hex-Editor';
        3 : R := 'Editor hexadecimal';
        4 : R := 'Editor esadecimale';
        5 : R := 'Redaktor Hex';
        6 : R := 'Editor hexadecimal';
        7 : R := 'Hexredigerare';
        8 : R := 'Hex-editor';
        9 : R := '16'#$90'i'#$83'G'#$83'f'#$83'B'#$83'^'#$81'[';
        10 : R := #$CA#$AE#$C1#$F9#$BD#$F8#$D6#$C6#$B1#$E0#$BC#$AD#$C6#$F7;
        11 : R := '16'#$C1#$F8' '#$C6#$ED#$C1#$FD#$B1#$E2;
        12 : R := 'Hex-'#$E0#$A5#$A4#$A0#$AA#$E2#$AE#$E0;
        13 : R := 'Hex '#$D1#$D1#$CD#$E5;
        14 : R := 'Editor hex';
      End;
    137 :
      Case Lg Of
        1 : R := 'Input';
        2 : R := 'Eingabe';
        3 : R := 'Entrada';
        4 : R := 'Input';
        5 : R := 'Hyrja';
        6 : R := 'Entrada';
        7 : R := 'Indata';
        8 : R := 'Input';
        9 : R := #$93#$FC#$97#$CD;
        10 : R := #$CA#$E4#$C8#$EB;
        11 : R := #$C0#$D4#$B7#$C2;
        12 : R := #$82#$A2#$AE#$A4;
        13 : R := #$FB#$A8#$CE#$CF#$9D#$C7;
        14 : R := 'Intrare';
      End;
    138 :
      Case Lg Of
        1 : R := 'Spain';
        2 : R := 'Spanien';
        3 : R := 'Espa'#$A4'a';
        4 : R := 'Spagna';
        5 : R := 'Spanja';
        6 : R := 'Espanha';
        7 : R := 'Spanien';
        8 : R := 'Spanien';
        9 : R := #$83'X'#$83'y'#$83'C'#$83#$93;
        10 : R := #$CE#$F7#$B0#$E0#$D1#$C0;
        11 : R := #$BD#$BA#$C6#$E4#$C0#$CE;
        12 : R := #$88#$E1#$AF#$A0#$AD#$A8#$EF;
        13 : R := #$A8#$EA#$E6#$A8#$C8#$D3#$C7;
        14 : R := 'Spania';
      End;
    139 :
      Case Lg Of
        1 : R := 'OpenGL Test';
        2 : R := 'OpenGL-Test';
        3 : R := 'Prueba OpenGL';
        4 : R := 'Test OpenGL';
        5 : R := 'Prov'#$89' OpenGL';
        6 : R := 'Teste OpenGL';
        7 : R := 'OpenGL-test';
        8 : R := 'OpenGL-test';
        9 : R := 'OpenGL '#$83'e'#$83'X'#$83'g';
        10 : R := 'OpenGL '#$B2#$E2#$CA#$D4;
        11 : R := 'OpenGL '#$C5#$D7#$BD#$BA#$C6#$AE;
        12 : R := #$92#$A5#$E1#$E2' OpenGL';
        13 : R := 'OpenGL '#$D1#$A8#$C8#$CA#$CE#$C7;
        14 : R := 'Test OpenGL';
      End;
    140 :
      Case Lg Of
        1 : R := 'Test here';
        2 : R := 'Hier testen';
        3 : R := 'Probar aqu'#$A1;
        4 : R := 'Prova qui';
        5 : R := 'Provoni k'#$89'tu';
        6 : R := 'Teste aqui';
        7 : R := 'Testa h'#$84'r';
        8 : R := 'Test her';
        9 : R := #$82#$B1#$82#$B1#$82#$C5#$83'e'#$83'X'#$83'g';
        10 : R := #$D4#$DA#$B4#$CB#$B2#$E2#$CA#$D4;
        11 : R := #$BF#$A9#$B1#$E2#$BC#$AD' '#$C5#$D7#$BD#$BA#$C6#$AE;
        12 : R := #$8F#$E0#$AE#$A1#$A0' '#$A7#$A4#$A5#$E1#$EC;
        13 : R := #$A8#$E6#$E7' '#$D1#$C8#$CA#$CE#$C7;
        14 : R := 'Test aici';
      End;
    141 :
      Case Lg Of
        1 : R := 'United States';
        2 : R := 'Vereinigte Staaten';
        3 : R := 'Estados Unidos';
        4 : R := 'Stati Uniti';
        5 : R := 'Shtetet e Bashkuara';
        6 : R := 'Estados Unidos';
        7 : R := 'USA';
        8 : R := 'USA';
        9 : R := #$83'A'#$83#$81#$83#$8A#$83'J'#$8D#$87#$8F'O'#$8D#$91;
        10 : R := #$C3#$C0#$B9#$FA;
        11 : R := #$B9#$CC#$B1#$B9;
        12 : R := #$91#$98#$80;
        13 : R := #$C9#$CF#$CD#$CA#$E5#$E4#$C7' '#$AA#$A8#$EA#$9D#$E8#$E4#$C7;
        14 : R := 'Statele Unite';
      End;
    142 :
      Case Lg Of
        1 : R := 'Excavator';
        2 : R := 'Bagger';
        3 : R := 'Excavadora';
        4 : R := 'Escavatore';
        5 : R := 'Ekskavatori';
        6 : R := 'Escavadora';
        7 : R := 'Gr'#$84'vmaskin';
        8 : R := 'Gravemaskine';
        9 : R := #$8C'@'#$8D#$ED#$8B'@';
        10 : R := #$CD#$DA#$BE#$F2#$BB#$FA;
        11 : R := #$B1#$BC#$C2#$F8#$B1#$E2;
        12 : R := #$9D#$AA#$E1#$AA#$A0#$A2#$A0#$E2#$AE#$E0;
        13 : R := #$D1#$A8#$E1#$CD#$E4#$C7;
        14 : R := 'Excavator';
      End;
    143 :
      Case Lg Of
        1 : R := 'Excelsior';
        2 : R := 'Excelsior';
        3 : R := 'Excelsior';
        4 : R := 'Excelsior';
        5 : R := 'Excelsior';
        6 : R := 'Excelsior';
        7 : R := 'Excelsior';
        8 : R := 'Excelsior';
        9 : R := 'Excelsior';
        10 : R := 'Excelsior';
        11 : R := 'Excelsior';
        12 : R := 'Excelsior';
        13 : R := 'Excelsior';
        14 : R := 'Excelsior';
      End;
    144 :
      Case Lg Of
        1 : R := 'OS2-Zero Explorer';
        2 : R := 'OS2-Zero-Explorer';
        3 : R := 'Explorador OS2-Zero';
        4 : R := 'Esploratore OS2-Zero';
        5 : R := 'Eksploruesi OS2-Zero';
        6 : R := 'Explorador OS2-Zero';
        7 : R := 'OS2-Zero Utforskaren';
        8 : R := 'OS2-Zero Stifinder';
        9 : R := 'OS2-Zero '#$83'G'#$83'N'#$83'X'#$83'v'#$83#$8D#$81'['#$83#$89#$81'[';
        10 : R := 'OS2-Zero '#$D7#$CA#$D4#$B4#$B9#$DC#$C0#$ED#$C6#$F7;
        11 : R := 'OS2-Zero '#$C5#$BD#$BB#$F6#$B1#$E2;
        12 : R := #$8F#$E0#$AE#$A2#$AE#$A4#$AD#$A8#$AA' OS2-Zero';
        13 : R := 'OS2-Zero '#$BA#$D4#$E3#$CA#$D3#$E5;
        14 : R := 'Exploratorul OS2-Zero';
      End;
    145 :
      Case Lg Of
        1 : R := 'Window';
        2 : R := 'Fenster';
        3 : R := 'Ventana';
        4 : R := 'Finestra';
        5 : R := 'Dritarja';
        6 : R := 'Janela';
        7 : R := 'F'#$94'nster';
        8 : R := 'Vindue';
        9 : R := #$83'E'#$83'B'#$83#$93#$83'h'#$83'E';
        10 : R := #$B4#$B0#$BF#$DA;
        11 : R := #$C3#$A2;
        12 : R := #$8E#$AA#$AD#$AE;
        13 : R := #$C9#$D0#$E1#$A8#$E6#$E4#$C7;
        14 : R := 'Fereastr'#$C7;
      End;
    146 :
      Case Lg Of
        1 : R := 'DOS Window';
        2 : R := 'DOS-Fenster';
        3 : R := 'Ventana DOS';
        4 : R := 'Finestra DOS';
        5 : R := 'Dritare DOS';
        6 : R := 'Janela DOS';
        7 : R := 'DOS-f'#$94'nster';
        8 : R := 'DOS-vindue';
        9 : R := 'DOS '#$83'E'#$83'B'#$83#$93#$83'h'#$83'E';
        10 : R := 'DOS '#$B4#$B0#$BF#$DA;
        11 : R := 'DOS '#$C3#$A2;
        12 : R := #$8E#$AA#$AD#$AE' DOS';
        13 : R := 'DOS '#$C9#$D0#$E1#$A8#$E6;
        14 : R := 'Fereastr'#$C7' DOS';
      End;
    147 :
      Case Lg Of
        1 : R := 'OS/2 Window';
        2 : R := 'OS/2-Fenster';
        3 : R := 'Ventana OS/2';
        4 : R := 'Finestra OS/2';
        5 : R := 'Dritare OS/2';
        6 : R := 'Janela OS/2';
        7 : R := 'OS/2-f'#$94'nster';
        8 : R := 'OS/2-vindue';
        9 : R := 'OS/2 '#$83'E'#$83'B'#$83#$93#$83'h'#$83'E';
        10 : R := 'OS/2 '#$B4#$B0#$BF#$DA;
        11 : R := 'OS/2 '#$C3#$A2;
        12 : R := #$8E#$AA#$AD#$AE' OS/2';
        13 : R := 'OS/2 '#$C9#$D0#$E1#$A8#$E6;
        14 : R := 'Fereastr'#$C7' OS/2';
      End;
    148 :
      Case Lg Of
        1 : R := 'Log off...';
        2 : R := 'Abmelden...';
        3 : R := 'Cerrar sesi'#$A2'n...';
        4 : R := 'Disconnetti...';
        5 : R := 'Mbyll seanc'#$89'n...';
        6 : R := 'Terminar sess'#$C6'o...';
        7 : R := 'Logga ut...';
        8 : R := 'Log af...';
        9 : R := #$83#$8D#$83'O'#$83'I'#$83't...';
        10 : R := #$D7#$A2#$CF#$FA'...';
        11 : R := #$B7#$CE#$B1#$D7#$BF#$C0#$C7#$C1'...';
        12 : R := #$87#$A0#$A2#$A5#$E0#$E8#$A8#$E2#$EC' '#$E1#$A5#$A0#$AD#$E1'...';
        13 : R := '...'#$AD#$E8#$D1#$CE#$E4#$C7' '#$FB#$EA#$CC#$D3#$CA;
        14 : R := 'Deconectare...';
      End;
    149 :
      Case Lg Of
        1 : R := 'Command File';
        2 : R := 'Befehlsdatei';
        3 : R := 'Archivo de comandos';
        4 : R := 'File comandi';
        5 : R := 'Skedar komandash';
        6 : R := 'Ficheiro de comandos';
        7 : R := 'Kommandofil';
        8 : R := 'Kommandofil';
        9 : R := #$83'R'#$83'}'#$83#$93#$83'h'#$83't'#$83'@'#$83'C'#$83#$8B;
        10 : R := #$C3#$FC#$C1#$EE#$CE#$C4#$BC#$FE;
        11 : R := #$B8#$ED#$B7#$C9' '#$C6#$C4#$C0#$CF;
        12 : R := #$8A#$AE#$AC#$A0#$AD#$A4#$AD#$EB#$A9' '#$E4#$A0#$A9#$AB;
        13 : R := #$D1#$E5#$C7#$E8#$C3' '#$BA#$E4#$E5;
        14 : R := 'Fi'#$AD'ier de comenzi';
      End;
    150 :
      Case Lg Of
        1 : R := 'Data File';
        2 : R := 'Datendatei';
        3 : R := 'Archivo de datos';
        4 : R := 'File di dati';
        5 : R := 'Skedar t'#$89' dh'#$89'nash';
        6 : R := 'Ficheiro de dados';
        7 : R := 'Datafil';
        8 : R := 'Datafil';
        9 : R := #$83'f'#$81'['#$83'^'#$83't'#$83'@'#$83'C'#$83#$8B;
        10 : R := #$CA#$FD#$BE#$DD#$CE#$C4#$BC#$FE;
        11 : R := #$B5#$A5#$C0#$CC#$C5#$CD' '#$C6#$C4#$C0#$CF;
        12 : R := #$94#$A0#$A9#$AB' '#$A4#$A0#$AD#$AD#$EB#$E5;
        13 : R := #$AA#$A8#$E6#$A8#$EA#$C8' '#$BA#$E4#$E5;
        14 : R := 'Fi'#$AD'ier de date';
      End;
    151 :
      Case Lg Of
        1 : R := 'Finland';
        2 : R := 'Finnland';
        3 : R := 'Finlandia';
        4 : R := 'Finlandia';
        5 : R := 'Finlanda';
        6 : R := 'Finl'#$83'ndia';
        7 : R := 'Finland';
        8 : R := 'Finland';
        9 : R := #$83't'#$83'B'#$83#$93#$83#$89#$83#$93#$83'h';
        10 : R := #$B7#$D2#$C0#$BC;
        11 : R := #$C7#$C9#$B6#$F5#$B5#$E5;
        12 : R := #$94#$A8#$AD#$AB#$EF#$AD#$A4#$A8#$EF;
        13 : R := #$C7#$CF#$E6#$E4#$E6#$E1;
        14 : R := 'Finlanda';
      End;
    152 :
      Case Lg Of
        1 : R := 'Flight';
        2 : R := 'Flight';
        3 : R := 'Flight';
        4 : R := 'Flight';
        5 : R := 'Flight';
        6 : R := 'Flight';
        7 : R := 'Flight';
        8 : R := 'Flight';
        9 : R := #$83't'#$83#$89#$83'C'#$83'g';
        10 : R := #$B7#$C9#$D0#$D0;
        11 : R := #$BA#$F1#$C7#$E0;
        12 : R := 'Flight';
        13 : R := 'Flight';
        14 : R := 'Flight';
      End;
    153 :
      Case Lg Of
        1 : R := 'Time format:';
        2 : R := 'Zeitformat:';
        3 : R := 'Formato de hora:';
        4 : R := 'Formato ora:';
        5 : R := 'Formati i or'#$89's:';
        6 : R := 'Formato da hora:';
        7 : R := 'Tidsformat:';
        8 : R := 'Tidsformat:';
        9 : R := #$8E#$9E#$8D#$8F#$82#$CC#$8C'`'#$8E#$AE':';
        10 : R := #$CA#$B1#$BC#$E4#$B8#$F1#$CA#$BD':';
        11 : R := #$BD#$C3#$B0#$A3' '#$C7#$FC#$BD#$C4':';
        12 : R := #$94#$AE#$E0#$AC#$A0#$E2' '#$A2#$E0#$A5#$AC#$A5#$AD#$A8':';
        13 : R := ':'#$AA#$E2#$E8#$E4#$C7' '#$F8#$EA#$D3#$E6#$CA;
        14 : R := 'Format or'#$C7':';
      End;
    154 :
      Case Lg Of
        1 : R := 'Format';
        2 : R := 'Formatieren';
        3 : R := 'Formatear';
        4 : R := 'Formattazione';
        5 : R := 'Formatimi';
        6 : R := 'Formata'#$87#$C6'o';
        7 : R := 'Formatering';
        8 : R := 'Formatering';
        9 : R := #$83't'#$83'H'#$81'['#$83'}'#$83'b'#$83'g';
        10 : R := #$B8#$F1#$CA#$BD#$BB#$AF;
        11 : R := #$C6#$F7#$B8#$CB;
        12 : R := #$94#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$AE#$A2#$A0#$AD#$A8#$A5;
        13 : R := #$C9#$C6#$EA#$F4#$CA#$E4#$C7;
        14 : R := 'Formatare';
      End;
    155 :
      Case Lg Of
        1 : R := 'France';
        2 : R := 'Frankreich';
        3 : R := 'Francia';
        4 : R := 'Francia';
        5 : R := 'Franca';
        6 : R := 'Fran'#$87'a';
        7 : R := 'Frankrike';
        8 : R := 'Frankrig';
        9 : R := #$83't'#$83#$89#$83#$93#$83'X';
        10 : R := #$B7#$A8#$B9#$FA;
        11 : R := #$C7#$C1#$B6#$FB#$BD#$BA;
        12 : R := #$94#$E0#$A0#$AD#$E6#$A8#$EF;
        13 : R := #$A8#$D3#$E6#$D1#$E1;
        14 : R := 'Fran'#$EE'a';
      End;
    156 :
      Case Lg Of
        1 : R := 'FreeCell';
        2 : R := 'FreeCell';
        3 : R := 'FreeCell';
        4 : R := 'FreeCell';
        5 : R := 'FreeCell';
        6 : R := 'FreeCell';
        7 : R := 'FreeCell';
        8 : R := 'FreeCell';
        9 : R := #$83't'#$83#$8A#$81'['#$83'Z'#$83#$8B;
        10 : R := #$BF#$D5#$B5#$B1#$BD#$D3#$C1#$FA;
        11 : R := #$C7#$C1#$B8#$AE#$BC#$BF;
        12 : R := 'FreeCell';
        13 : R := 'FreeCell';
        14 : R := 'FreeCell';
      End;
    157 :
      Case Lg Of
        1 : R := 'Refresh rate:';
        2 : R := 'Bildwiederholrate:';
        3 : R := 'Frecuencia de barrido:';
        4 : R := 'Frequenza di aggiornamento:';
        5 : R := 'Frekuenca e skanimit:';
        6 : R := 'Frequ'#$88'ncia de varrimento:';
        7 : R := 'Uppdateringsfrekvens:';
        8 : R := 'Opdateringshastighed:';
        9 : R := #$83#$8A#$83't'#$83#$8C#$83'b'#$83'V'#$83#$85#$83#$8C#$81'['#$83'g:';
        10 : R := #$CB#$A2#$D0#$C2#$C6#$B5#$C2#$CA':';
        11 : R := #$C0#$E7#$BB#$FD' '#$BA#$F3#$B5#$B5':';
        12 : R := #$97#$A0#$E1#$E2#$AE#$E2#$A0' '#$E0#$A0#$A7#$A2#$A5#$E0#$E2#$AA#$A8':';
        13 : R := ':'#$AB#$EA#$CF#$CD#$CA#$E4#$C7' '#$FB#$CF#$EC#$E5;
        14 : R := 'Frecven'#$EE#$C7':';
      End;
    158 :
      Case Lg Of
        1 : R := 'GW-BASIC';
        2 : R := 'GW-BASIC';
        3 : R := 'GW-BASIC';
        4 : R := 'GW-BASIC';
        5 : R := 'GW-BASIC';
        6 : R := 'GW-BASIC';
        7 : R := 'GW-BASIC';
        8 : R := 'GW-BASIC';
        9 : R := 'GW-BASIC';
        10 : R := 'GW-BASIC';
        11 : R := 'GW-BASIC';
        12 : R := 'GW-BASIC';
        13 : R := 'GW-BASIC';
        14 : R := 'GW-BASIC';
      End;
    159 :
      Case Lg Of
        1 : R := 'General';
        2 : R := 'Allgemein';
        3 : R := 'General';
        4 : R := 'Generale';
        5 : R := 'T'#$89' p'#$89'rgjithshme';
        6 : R := 'Geral';
        7 : R := 'Allm'#$84'nt';
        8 : R := 'Generelt';
        9 : R := #$88#$EA#$94#$CA;
        10 : R := #$B3#$A3#$B9#$E6;
        11 : R := #$C0#$CF#$B9#$DD;
        12 : R := #$8E#$A1#$E9#$A8#$A5;
        13 : R := #$EF#$A8#$D9;
        14 : R := 'General';
      End;
    160 :
      Case Lg Of
        1 : R := 'Device Manager';
        2 : R := 'Ger'#$84'te-Manager';
        3 : R := 'Administrador de dispositivos';
        4 : R := 'Gestione dispositivi';
        5 : R := 'Menaxheri i pajisjeve';
        6 : R := 'Gestor de dispositivos';
        7 : R := 'Enhetshanteraren';
        8 : R := 'Enhedsh'#$86'ndtering';
        9 : R := #$83'f'#$83'o'#$83'C'#$83'X'#$83'}'#$83'l'#$81'['#$83'W'#$83#$83#$81'[';
        10 : R := #$C9#$E8#$B1#$B8#$B9#$DC#$C0#$ED#$C6#$F7;
        11 : R := #$C0#$E5#$C4#$A1' '#$B0#$FC#$B8#$AE#$C0#$DA;
        12 : R := #$84#$A8#$E1#$AF#$A5#$E2#$E7#$A5#$E0' '#$E3#$E1#$E2#$E0#$AE#$A9#$E1#$E2
        + #$A2;
        13 : R := #$C9#$D2#$F4#$CC#$99#$C7' '#$C9#$D1#$C7#$CF#$C7;
        14 : R := 'Manager dispozitive';
      End;
    161 :
      Case Lg Of
        1 : R := 'Task Manager';
        2 : R := 'Task-Manager';
        3 : R := 'Administrador de tareas';
        4 : R := 'Gestione attivit'#$85;
        5 : R := 'Menaxheri i detyrave';
        6 : R := 'Gestor de tarefas';
        7 : R := 'Aktivitetshanteraren';
        8 : R := 'Jobliste';
        9 : R := #$83'^'#$83'X'#$83'N'#$83'}'#$83'l'#$81'['#$83'W'#$83#$83#$81'[';
        10 : R := #$C8#$CE#$CE#$F1#$B9#$DC#$C0#$ED#$C6#$F7;
        11 : R := #$C0#$DB#$BE#$F7' '#$B0#$FC#$B8#$AE#$C0#$DA;
        12 : R := #$84#$A8#$E1#$AF#$A5#$E2#$E7#$A5#$E0' '#$A7#$A0#$A4#$A0#$E7;
        13 : R := #$EF#$A8#$F4#$E5#$E4#$C7' '#$C9#$D1#$C7#$CF#$C7;
        14 : R := 'Manager activit'#$C7#$EE'i';
      End;
    162 :
      Case Lg Of
        1 : R := 'Drag and drop:';
        2 : R := 'Ziehen und Ablegen:';
        3 : R := 'Arrastrar y soltar:';
        4 : R := 'Trascinamento:';
        5 : R := 'T'#$89'rhiq e l'#$89'sho:';
        6 : R := 'Arrastar e largar:';
        7 : R := 'Dra och sl'#$84'pp:';
        8 : R := 'Tr'#$91'k og slip:';
        9 : R := #$83'h'#$83#$89#$83'b'#$83'O&'#$83'h'#$83#$8D#$83'b'#$83'v:';
        10 : R := #$CD#$CF#$B7#$C5':';
        11 : R := #$B2#$F8#$BE#$EE#$BC#$AD' '#$B3#$F5#$B1#$E2':';
        12 : R := #$8F#$A5#$E0#$A5#$E2#$A0#$E1#$AA#$A8#$A2#$A0#$AD#$A8#$A5':';
        13 : R := ':'#$AA#$9E#$E1#$9D#$C7#$E8' '#$A9#$CD#$D3#$E4#$C7;
        14 : R := 'Tragere '#$AD'i plasare:';
      End;
    163 :
      Case Lg Of
        1 : R := 'Drag an object onto the shredder (mouse button 2) to delete it.';
        2 : R := 'Ziehen Sie ein Objekt auf den Rei'#$E1'wolf (Maustaste 2), um es zu l'#$94
        + 'schen.';
        3 : R := 'Arrastre un objeto a la trituradora (bot'#$A2'n 2 del rat'#$A2'n) para eliminarlo.';
        4 : R := 'Trascinare un oggetto sul tritadocumenti (pulsante 2 del mouse) per eliminarlo.';
        5 : R := 'T'#$89'rhiqni nj'#$89' objekt mbi grir'#$89'sin (butoni 2 i miut) p'#$89
        + 'r ta fshir'#$89'.';
        6 : R := 'Arraste um objeto para o triturador (bot'#$C6'o 2 do rato) para o eliminar.';
        7 : R := 'Dra ett objekt till dokumentf'#$94'rst'#$94'raren (musknapp 2) f'#$94'r att ta bort det.';
        8 : R := 'Tr'#$91'k et objekt hen p'#$86' makulatoren (museknap 2) for at slette det.';
        9 : R := #$83'I'#$83'u'#$83'W'#$83'F'#$83'N'#$83'g'#$82#$F0#$8D#$ED#$8F#$9C#$82#$B7
        + #$82#$E9#$82#$C9#$82#$CD#$81'A'#$83'V'#$83#$85#$83#$8C#$83'b'#$83'_'#$81
        + '['#$82#$C9#$83'h'#$83#$89#$83'b'#$83'O'#$82#$B5#$82#$DC#$82#$B7' ('#$83
        + '}'#$83'E'#$83'X'#$81'E'#$83'{'#$83'^'#$83#$93' 2)'#$81'B';
        10 : R := #$BD#$AB#$B6#$D4#$CF#$F3#$CD#$CF#$B5#$BD#$CB#$E9#$D6#$BD#$BB#$FA#$C9#$CF
        + ' ('#$CA#$F3#$B1#$EA#$B0#$B4#$C5#$A5' 2) '#$BC#$B4#$BF#$C9#$C9#$BE#$B3#$FD
        + #$A1#$A3;
        11 : R := #$B0#$B3#$C3#$BC#$B8#$A6' '#$BB#$E8#$C1#$A6#$C7#$CF#$B7#$C1#$B8#$E9' '#$C6
        + #$C4#$BC#$E2#$B1#$E2#$B7#$CE' '#$B2#$F8#$BE#$EE' '#$B3#$F5#$C0#$B8#$BD#$CA
        + #$BD#$C3#$BF#$C0'('#$B8#$B6#$BF#$EC#$BD#$BA' '#$B9#$F6#$C6#$B0' 2).';
        12 : R := #$8F#$A5#$E0#$A5#$E2#$A0#$E9#$A8#$E2#$A5' '#$AE#$A1#$EA#$A5#$AA#$E2' '#$AD
        + #$A0' '#$E8#$E0#$A5#$A4#$A5#$E0' ('#$AA#$AD#$AE#$AF#$AA#$AE#$A9' 2 '#$AC
        + #$EB#$E8#$A8'), '#$E7#$E2#$AE#$A1#$EB' '#$E3#$A4#$A0#$AB#$A8#$E2#$EC' '#$A5
        + #$A3#$AE'.';
        13 : R := '.'#$F3#$E1#$D0#$CD#$E4' (2 '#$C9#$D1#$A5#$E1#$E4#$C7' '#$D1#$D2') '#$F8
        + #$EA#$D2#$E5#$CA#$E4#$C7' '#$C9#$E4#$C2' '#$F5#$E4#$C7' '#$A8#$E6#$C6#$A8
        + #$E3' '#$A9#$CD#$D3#$C7;
        14 : R := 'Trage'#$EE'i un obiect pe distrug'#$C7'tor (butonul 2 al mouse-ului) pentru a-l '#$AD
        + 'terge.';
      End;
    164 :
      Case Lg Of
        1 : R := 'White Blood Cell';
        2 : R := 'Wei'#$E1'es Blutk'#$94'rperchen';
        3 : R := 'Gl'#$A2'bulo blanco';
        4 : R := 'Globulo bianco';
        5 : R := 'Rruaz'#$89' e bardh'#$89;
        6 : R := 'Gl'#$A2'bulo branco';
        7 : R := 'Vit blodkropp';
        8 : R := 'Hvidt blodlegeme';
        9 : R := #$94#$92#$8C#$8C#$8B#$85;
        10 : R := #$B0#$D7#$CF#$B8#$B0#$FB;
        11 : R := #$B9#$E9#$C7#$F7#$B1#$B8;
        12 : R := #$8B#$A5#$A9#$AA#$AE#$E6#$A8#$E2;
        13 : R := #$C1#$A8#$D6#$EA#$C8#$E4#$C7' '#$EF#$CF#$E4#$C7' '#$C9#$EA#$D1#$E3;
        14 : R := 'Globul'#$C7' alb'#$C7;
      End;
    165 :
      Case Lg Of
        1 : R := 'Golf';
        2 : R := 'Golf';
        3 : R := 'Golf';
        4 : R := 'Golf';
        5 : R := 'Golf';
        6 : R := 'Golfe';
        7 : R := 'Golf';
        8 : R := 'Golf';
        9 : R := #$83'S'#$83#$8B#$83't';
        10 : R := #$B8#$DF#$B6#$FB#$B7#$F2;
        11 : R := #$B0#$F1#$C7#$C1;
        12 : R := #$83#$AE#$AB#$EC#$E4;
        13 : R := #$BA#$E4#$E8#$F7#$E4#$C7;
        14 : R := 'Golf';
      End;
    166 :
      Case Lg Of
        1 : R := 'Frog';
        2 : R := 'Frosch';
        3 : R := 'Rana';
        4 : R := 'Rana';
        5 : R := 'Bretkosa';
        6 : R := 'R'#$C6;
        7 : R := 'Grodan';
        8 : R := 'Fr'#$9B'en';
        9 : R := #$83'J'#$83'G'#$83#$8B;
        10 : R := #$C7#$E0#$CD#$DC;
        11 : R := #$B0#$B3#$B1#$B8#$B8#$AE;
        12 : R := #$8B#$EF#$A3#$E3#$E8#$AA#$A0;
        13 : R := #$DF#$CF#$E1#$D6#$E4#$C7;
        14 : R := 'Broasc'#$C7;
      End;
    167 :
      Case Lg Of
        1 : R := 'Grep for OS2Zero';
        2 : R := 'Grep f'#$81'r OS2Zero';
        3 : R := 'Grep para OS2Zero';
        4 : R := 'Grep per OS2Zero';
        5 : R := 'Grep p'#$89'r OS2Zero';
        6 : R := 'Grep para OS2Zero';
        7 : R := 'Grep f'#$94'r OS2Zero';
        8 : R := 'Grep til OS2Zero';
        9 : R := 'OS2Zero '#$97'p Grep';
        10 : R := 'OS2Zero '#$B0#$E6' Grep';
        11 : R := 'OS2Zero'#$BF#$EB' Grep';
        12 : R := 'Grep '#$A4#$AB#$EF' OS2Zero';
        13 : R := 'OS2Zero '#$FB#$CC#$C3' '#$F2#$E5' Grep';
        14 : R := 'Grep pentru OS2Zero';
      End;
    168 :
      Case Lg Of
        1 : R := 'Light Gray';
        2 : R := 'Hellgrau';
        3 : R := 'Gris claro';
        4 : R := 'Grigio chiaro';
        5 : R := 'Gri e '#$87'el'#$89't';
        6 : R := 'Cinzento claro';
        7 : R := 'Ljusgr'#$86;
        8 : R := 'Lysegr'#$86;
        9 : R := #$96#$BE#$82#$E9#$82#$A2#$8A'D'#$90'F';
        10 : R := #$C7#$B3#$BB#$D2#$C9#$AB;
        11 : R := #$B9#$E0#$C0#$BA' '#$C8#$B8#$BB#$F6;
        12 : R := #$91#$A2#$A5#$E2#$AB#$AE'-'#$E1#$A5#$E0#$EB#$A9;
        13 : R := #$AE#$CA#$A8#$E1' '#$FD#$CF#$A8#$E5#$D1;
        14 : R := 'Gri deschis';
      End;
    169 :
      Case Lg Of
        1 : R := 'Dark Gray';
        2 : R := 'Dunkelgrau';
        3 : R := 'Gris oscuro';
        4 : R := 'Grigio scuro';
        5 : R := 'Gri e err'#$89't';
        6 : R := 'Cinzento escuro';
        7 : R := 'M'#$94'rkgr'#$86;
        8 : R := 'M'#$9B'rkegr'#$86;
        9 : R := #$88#$C3#$82#$A2#$8A'D'#$90'F';
        10 : R := #$C9#$EE#$BB#$D2#$C9#$AB;
        11 : R := #$C1#$F8#$C7#$D1' '#$C8#$B8#$BB#$F6;
        12 : R := #$92#$A5#$AC#$AD#$AE'-'#$E1#$A5#$E0#$EB#$A9;
        13 : R := #$F2#$E3#$C7#$CF' '#$FD#$CF#$A8#$E5#$D1;
        14 : R := 'Gri '#$8C'nchis';
      End;
    170 :
      Case Lg Of
        1 : R := 'Fractal Generator';
        2 : R := 'Fraktalgenerator';
        3 : R := 'Generador de fractales';
        4 : R := 'Generatore di frattali';
        5 : R := 'Gjenerues fraktalesh';
        6 : R := 'Gerador de fractais';
        7 : R := 'Fraktalgenerator';
        8 : R := 'Fraktalgenerator';
        9 : R := #$83't'#$83#$89#$83'N'#$83'^'#$83#$8B#$90#$B6#$90#$AC;
        10 : R := #$B7#$D6#$D0#$CE#$C9#$FA#$B3#$C9#$C6#$F7;
        11 : R := #$C7#$C1#$B7#$A2#$C5#$BB' '#$BB#$FD#$BC#$BA#$B1#$E2;
        12 : R := #$83#$A5#$AD#$A5#$E0#$A0#$E2#$AE#$E0' '#$E4#$E0#$A0#$AA#$E2#$A0#$AB#$AE
        + #$A2;
        13 : R := #$AA#$A8#$EA#$D1#$E8#$D3#$E3#$E4#$C7' '#$CF#$E4#$E8#$E5;
        14 : R := 'Generator de fractali';
      End;
    171 :
      Case Lg Of
        1 : R := 'Sudoku Generator';
        2 : R := 'Sudoku-Generator';
        3 : R := 'Generador de Sudoku';
        4 : R := 'Generatore di Sudoku';
        5 : R := 'Gjenerues Sudoku';
        6 : R := 'Gerador de Sudoku';
        7 : R := 'Sudokugenerator';
        8 : R := 'Sudokugenerator';
        9 : R := #$90#$94#$93#$C6#$90#$B6#$90#$AC;
        10 : R := #$CA#$FD#$B6#$C0#$C9#$FA#$B3#$C9#$C6#$F7;
        11 : R := #$BD#$BA#$B5#$B5#$C4#$ED' '#$BB#$FD#$BC#$BA#$B1#$E2;
        12 : R := #$83#$A5#$AD#$A5#$E0#$A0#$E2#$AE#$E0' '#$E1#$E3#$A4#$AE#$AA#$E3;
        13 : R := #$E8#$E3#$E8#$CF#$E8#$D3' '#$CF#$E4#$E8#$E5;
        14 : R := 'Generator de Sudoku';
      End;
    172 :
      Case Lg Of
        1 : R := 'Maze Generator';
        2 : R := 'Labyrinth-Generator';
        3 : R := 'Generador de laberintos';
        4 : R := 'Generatore di labirinti';
        5 : R := 'Gjenerues labirintesh';
        6 : R := 'Gerador de labirintos';
        7 : R := 'Labyrintgenerator';
        8 : R := 'Labyrintgenerator';
        9 : R := #$96#$C0#$98'H'#$90#$B6#$90#$AC;
        10 : R := #$C3#$D4#$B9#$AC#$C9#$FA#$B3#$C9#$C6#$F7;
        11 : R := #$B9#$CC#$B7#$CE' '#$BB#$FD#$BC#$BA#$B1#$E2;
        12 : R := #$83#$A5#$AD#$A5#$E0#$A0#$E2#$AE#$E0' '#$AB#$A0#$A1#$A8#$E0#$A8#$AD#$E2
        + #$AE#$A2;
        13 : R := #$AA#$A8#$E7#$A8#$CA#$E5#$E4#$C7' '#$CF#$E4#$E8#$E5;
        14 : R := 'Generator de labirint';
      End;
    173 :
      Case Lg Of
        1 : R := 'Crossword Generator';
        2 : R := 'Kreuzwortr'#$84'tsel-Generator';
        3 : R := 'Generador de crucigramas';
        4 : R := 'Generatore di cruciverba';
        5 : R := 'Gjenerues fjal'#$89'kryqesh';
        6 : R := 'Gerador de palavras cruzadas';
        7 : R := 'Korsordsgenerator';
        8 : R := 'Krydsordsgenerator';
        9 : R := #$83'N'#$83#$8D#$83'X'#$83#$8F#$81'['#$83'h'#$90#$B6#$90#$AC;
        10 : R := #$CC#$EE#$D7#$D6#$D3#$CE#$CF#$B7#$C9#$FA#$B3#$C9#$C6#$F7;
        11 : R := #$B3#$B9#$B8#$BB' '#$C6#$DB#$C1#$F1' '#$BB#$FD#$BC#$BA#$B1#$E2;
        12 : R := #$83#$A5#$AD#$A5#$E0#$A0#$E2#$AE#$E0' '#$AA#$E0#$AE#$E1#$E1#$A2#$AE#$E0
        + #$A4#$AE#$A2;
        13 : R := #$C9#$EC#$D7#$A8#$E2#$CA#$E5#$E4#$C7' '#$AA#$A8#$E5#$E4#$E3#$E4#$C7' '#$CF
        + #$E4#$E8#$E5;
        14 : R := 'Generator de rebusuri';
      End;
    174 :
      Case Lg Of
        1 : R := 'Time';
        2 : R := 'Uhrzeit';
        3 : R := 'Hora';
        4 : R := 'Ora';
        5 : R := 'Ora';
        6 : R := 'Hora';
        7 : R := 'Tid';
        8 : R := 'Klokkesl'#$91't';
        9 : R := #$8E#$9E#$8D#$8F;
        10 : R := #$CA#$B1#$BC#$E4;
        11 : R := #$BD#$C3#$B0#$A3;
        12 : R := #$82#$E0#$A5#$AC#$EF;
        13 : R := #$AA#$E2#$E8#$E4#$C7;
        14 : R := 'Or'#$C7;
      End;
    175 :
      Case Lg Of
        1 : R := 'Hex 2048';
        2 : R := 'Hex 2048';
        3 : R := 'Hex 2048';
        4 : R := 'Hex 2048';
        5 : R := 'Hex 2048';
        6 : R := 'Hex 2048';
        7 : R := 'Hex 2048';
        8 : R := 'Hex 2048';
        9 : R := 'Hex 2048';
        10 : R := 'Hex 2048';
        11 : R := 'Hex 2048';
        12 : R := 'Hex 2048';
        13 : R := 'Hex 2048';
        14 : R := 'Hex 2048';
      End;
    176 :
      Case Lg Of
        1 : R := 'History';
        2 : R := 'Geschichte';
        3 : R := 'Historia';
        4 : R := 'Storia';
        5 : R := 'Historia';
        6 : R := 'Hist'#$A2'ria';
        7 : R := 'Historia';
        8 : R := 'Historie';
        9 : R := #$97#$F0#$8E'j';
        10 : R := #$C0#$FA#$CA#$B7;
        11 : R := #$BF#$AA#$BB#$E7;
        12 : R := #$88#$E1#$E2#$AE#$E0#$A8#$EF;
        13 : R := #$AF#$EA#$D1#$A8#$CA#$E4#$C7;
        14 : R := 'Istoric';
      End;
    177 :
      Case Lg Of
        1 : R := 'Little Farm Story';
        2 : R := 'Kleine Hofgeschichte';
        3 : R := 'Historia de una granja';
        4 : R := 'Storia di una fattoria';
        5 : R := 'Historia e nj'#$89' ferme t'#$89' vog'#$89'l';
        6 : R := 'Hist'#$A2'ria de uma pequena quinta';
        7 : R := 'Ber'#$84'ttelsen om en liten g'#$86'rd';
        8 : R := 'Historien om en lille g'#$86'rd';
        9 : R := #$8F#$AC#$82#$B3#$82#$C8#$94'_'#$8F#$EA#$82#$CC#$95#$A8#$8C#$EA;
        10 : R := #$D0#$A1#$C5#$A9#$B3#$A1#$B5#$C4#$B9#$CA#$CA#$C2;
        11 : R := #$C0#$DB#$C0#$BA' '#$B3#$F3#$C0#$E5' '#$C0#$CC#$BE#$DF#$B1#$E2;
        12 : R := #$88#$E1#$E2#$AE#$E0#$A8#$EF' '#$AC#$A0#$AB#$A5#$AD#$EC#$AA#$AE#$A9' '#$E4
        + #$A5#$E0#$AC#$EB;
        13 : R := #$C9#$D1#$EA#$F7#$D5' '#$C9#$D9#$D1#$D2#$E5' '#$C9#$D5#$E2;
        14 : R := 'Povestea micii ferme';
      End;
    178 :
      Case Lg Of
        1 : R := 'Hockey - The Arctic National League';
        2 : R := 'Hockey - Die Arktische Nationalliga';
        3 : R := 'Hockey - La Liga Nacional del '#$B5'rtico';
        4 : R := 'Hockey - La Lega Nazionale Artica';
        5 : R := 'Hokej - Liga komb'#$89'tare e Arktikut';
        6 : R := 'H'#$A2'quei - A liga nacional do '#$B5'rtico';
        7 : R := 'Hockey - Arktiska nationalligan';
        8 : R := 'Hockey - Den arktiske nationalliga';
        9 : R := #$83'z'#$83'b'#$83'P'#$81'[ - '#$96'k'#$8B#$C9#$83'i'#$83'V'#$83#$87#$83
        + 'i'#$83#$8B#$83#$8A#$81'['#$83'O';
        10 : R := #$B1#$F9#$C7#$F2' - '#$B1#$B1#$BC#$AB#$C8#$AB#$B9#$FA#$C1#$AA#$C8#$FC;
        11 : R := #$C7#$CF#$C5#$B0' - '#$BA#$CF#$B1#$D8' '#$B3#$BB#$BC#$C5#$B3#$CE' '#$B8
        + #$AE#$B1#$D7;
        12 : R := #$95#$AE#$AA#$AA#$A5#$A9' - '#$8D#$A0#$E6#$A8#$AE#$AD#$A0#$AB#$EC#$AD#$A0
        + #$EF' '#$AB#$A8#$A3#$A0' '#$80#$E0#$AA#$E2#$A8#$AA#$A8;
        13 : R := #$F6#$E4#$A8#$E5#$D4#$E4#$C7' '#$A9#$D7#$E2#$E4#$E4' '#$F6#$E6#$D7#$E8#$E4
        + #$C7' '#$FD#$D1#$E8#$CF#$E4#$C7' - '#$F6#$E3#$E8#$F4#$E4#$C7;
        14 : R := 'Hochei - Liga Na'#$EE'ional'#$C7' Arctic'#$C7;
      End;
    179 :
      Case Lg Of
        1 : R := 'Clock';
        2 : R := 'Uhr';
        3 : R := 'Reloj';
        4 : R := 'Orologio';
        5 : R := 'Ora';
        6 : R := 'Rel'#$A2'gio';
        7 : R := 'Klocka';
        8 : R := 'Ur';
        9 : R := #$8E#$9E#$8C'v';
        10 : R := #$CA#$B1#$D6#$D3;
        11 : R := #$BD#$C3#$B0#$E8;
        12 : R := #$97#$A0#$E1#$EB;
        13 : R := #$C9#$D9#$A8#$D3#$E4#$C7;
        14 : R := 'Ceas';
      End;
    180 :
      Case Lg Of
        1 : R := 'Immopolis';
        2 : R := 'Immopolis';
        3 : R := 'Immopolis';
        4 : R := 'Immopolis';
        5 : R := 'Immopolis';
        6 : R := 'Immopolis';
        7 : R := 'Immopolis';
        8 : R := 'Immopolis';
        9 : R := 'Immopolis';
        10 : R := 'Immopolis';
        11 : R := 'Immopolis';
        12 : R := 'Immopolis';
        13 : R := 'Immopolis';
        14 : R := 'Immopolis';
      End;
    181 :
      Case Lg Of
        1 : R := 'Imperium';
        2 : R := 'Imperium';
        3 : R := 'Imperium';
        4 : R := 'Imperium';
        5 : R := 'Imperium';
        6 : R := 'Imperium';
        7 : R := 'Imperium';
        8 : R := 'Imperium';
        9 : R := 'Imperium';
        10 : R := 'Imperium';
        11 : R := 'Imperium';
        12 : R := 'Imperium';
        13 : R := 'Imperium';
        14 : R := 'Imperium';
      End;
    182 :
      Case Lg Of
        1 : R := 'An object cannot be dropped here.';
        2 : R := 'Hier kann kein Objekt abgelegt werden.';
        3 : R := 'No se puede soltar un objeto aqu'#$A1'.';
        4 : R := 'Impossibile rilasciare un oggetto qui.';
        5 : R := 'Nuk mund t'#$89' l'#$89'shohet nj'#$89' objekt k'#$89'tu.';
        6 : R := 'N'#$C6'o '#$82' poss'#$A1'vel largar um objeto aqui.';
        7 : R := 'Det g'#$86'r inte att sl'#$84'ppa ett objekt h'#$84'r.';
        8 : R := 'Et objekt kan ikke slippes her.';
        9 : R := #$82#$B1#$82#$B1#$82#$C9#$82#$CD#$83'I'#$83'u'#$83'W'#$83'F'#$83'N'#$83
        + 'g'#$82#$F0#$83'h'#$83#$8D#$83'b'#$83'v'#$82#$C5#$82#$AB#$82#$DC#$82#$B9
        + #$82#$F1#$81'B';
        10 : R := #$CE#$DE#$B7#$A8#$BD#$AB#$B6#$D4#$CF#$F3#$B7#$C5#$B5#$BD#$B4#$CB#$B4#$A6
        + #$A1#$A3;
        11 : R := #$BF#$A9#$B1#$E2#$BF#$A1' '#$B0#$B3#$C3#$BC#$B8#$A6' '#$B3#$F5#$C0#$BB' '#$BC
        + #$F6' '#$BE#$F8#$BD#$C0#$B4#$CF#$B4#$D9'.';
        12 : R := #$91#$EE#$A4#$A0' '#$AD#$A5#$AB#$EC#$A7#$EF' '#$AF#$AE#$AC#$A5#$E1#$E2#$A8
        + #$E2#$EC' '#$AE#$A1#$EA#$A5#$AA#$E2'.';
        13 : R := '.'#$A8#$E6#$E7' '#$F2#$C6#$A8#$E3' '#$AA#$9E#$E1#$C7' '#$F2#$E3#$E5#$EA
        + ' '#$9D;
        14 : R := 'Aici nu se poate plasa un obiect.';
      End;
    183 :
      Case Lg Of
        1 : R := 'System Information';
        2 : R := 'Systeminformationen';
        3 : R := 'Informaci'#$A2'n del sistema';
        4 : R := 'Informazioni di sistema';
        5 : R := 'Informacion p'#$89'r sistemin';
        6 : R := 'Informa'#$87#$E4'es do sistema';
        7 : R := 'Systeminformation';
        8 : R := 'Systemoplysninger';
        9 : R := #$83'V'#$83'X'#$83'e'#$83#$80#$8F#$EE#$95#$F1;
        10 : R := #$CF#$B5#$CD#$B3#$D0#$C5#$CF#$A2;
        11 : R := #$BD#$C3#$BD#$BA#$C5#$DB' '#$C1#$A4#$BA#$B8;
        12 : R := #$88#$AD#$E4#$AE#$E0#$AC#$A0#$E6#$A8#$EF' '#$AE' '#$E1#$A8#$E1#$E2#$A5#$AC
        + #$A5;
        13 : R := #$EF#$A8#$D8#$E6#$E4#$C7' '#$AA#$A8#$E5#$E8#$E4#$EC#$E5;
        14 : R := 'Informa'#$EE'ii sistem';
      End;
    184 :
      Case Lg Of
        1 : R := 'Space Invasion';
        2 : R := 'Weltrauminvasion';
        3 : R := 'Invasi'#$A2'n espacial';
        4 : R := 'Invasione spaziale';
        5 : R := 'Pushtimi i hap'#$89'sir'#$89's';
        6 : R := 'Invas'#$C6'o do espa'#$87'o';
        7 : R := 'Rymdinvasion';
        8 : R := 'Rumangreb';
        9 : R := #$89'F'#$92#$88#$90'N'#$97#$AA;
        10 : R := #$CC#$AB#$BF#$D5#$C8#$EB#$C7#$D6;
        11 : R := #$BF#$EC#$C1#$D6' '#$C4#$A7#$B7#$AB;
        12 : R := #$8A#$AE#$E1#$AC#$A8#$E7#$A5#$E1#$AA#$AE#$A5' '#$A2#$E2#$AE#$E0#$A6#$A5
        + #$AD#$A8#$A5;
        13 : R := #$C1#$A8#$D6#$E1#$E4#$C7' '#$E8#$D2#$DA;
        14 : R := 'Invazia spa'#$EE'ial'#$C7;
      End;
    185 :
      Case Lg Of
        1 : R := 'OS/2 Command Prompt';
        2 : R := 'OS/2-Eingabeaufforderung';
        3 : R := 'Indicador de comandos OS/2';
        4 : R := 'Prompt dei comandi OS/2';
        5 : R := 'Rreshti i komandave OS/2';
        6 : R := 'Linha de comandos OS/2';
        7 : R := 'OS/2-kommandotolk';
        8 : R := 'OS/2-kommandoprompt';
        9 : R := 'OS/2 '#$83'R'#$83'}'#$83#$93#$83'h'#$81'E'#$83'v'#$83#$8D#$83#$93#$83'v'#$83
        + 'g';
        10 : R := 'OS/2 '#$C3#$FC#$C1#$EE#$CC#$E1#$CA#$BE#$B7#$FB;
        11 : R := 'OS/2 '#$B8#$ED#$B7#$C9' '#$C7#$C1#$B7#$D2#$C7#$C1#$C6#$AE;
        12 : R := #$8A#$AE#$AC#$A0#$AD#$A4#$AD#$A0#$EF' '#$E1#$E2#$E0#$AE#$AA#$A0' OS/2';
        13 : R := 'OS/2 '#$D1#$E5#$C7#$E8#$C3' '#$F3#$CC#$E8#$E5;
        14 : R := 'Prompt de comand'#$C7' OS/2';
      End;
    186 :
      Case Lg Of
        1 : R := 'Italy';
        2 : R := 'Italien';
        3 : R := 'Italia';
        4 : R := 'Italia';
        5 : R := 'Italia';
        6 : R := 'It'#$A0'lia';
        7 : R := 'Italien';
        8 : R := 'Italien';
        9 : R := #$83'C'#$83'^'#$83#$8A#$83'A';
        10 : R := #$D2#$E2#$B4#$F3#$C0#$FB;
        11 : R := #$C0#$CC#$C5#$BB#$B8#$AE#$BE#$C6;
        12 : R := #$88#$E2#$A0#$AB#$A8#$EF;
        13 : R := #$A8#$EA#$E4#$A8#$D7#$EA#$C7;
        14 : R := 'Italia';
      End;
    187 :
      Case Lg Of
        1 : R := 'Japan';
        2 : R := 'Japan';
        3 : R := 'Jap'#$A2'n';
        4 : R := 'Giappone';
        5 : R := 'Japonia';
        6 : R := 'Jap'#$C6'o';
        7 : R := 'Japan';
        8 : R := 'Japan';
        9 : R := #$93#$FA#$96'{';
        10 : R := #$C8#$D5#$B1#$BE;
        11 : R := #$C0#$CF#$BA#$BB;
        12 : R := #$9F#$AF#$AE#$AD#$A8#$EF;
        13 : R := #$F2#$A8#$C8#$A8#$EA#$E4#$C7;
        14 : R := 'Japonia';
      End;
    188 :
      Case Lg Of
        1 : R := 'Yellow';
        2 : R := 'Gelb';
        3 : R := 'Amarillo';
        4 : R := 'Giallo';
        5 : R := 'E verdh'#$89;
        6 : R := 'Amarelo';
        7 : R := 'Gul';
        8 : R := 'Gul';
        9 : R := #$89#$A9;
        10 : R := #$BB#$C6#$C9#$AB;
        11 : R := #$B3#$EB#$B6#$FB;
        12 : R := #$86#$A5#$AB#$E2#$EB#$A9;
        13 : R := #$D1#$E1#$D5#$C3;
        14 : R := 'Galben';
      End;
    189 :
      Case Lg Of
        1 : R := 'Games';
        2 : R := 'Spiele';
        3 : R := 'Juegos';
        4 : R := 'Giochi';
        5 : R := 'Loj'#$89'ra';
        6 : R := 'Jogos';
        7 : R := 'Spel';
        8 : R := 'Spil';
        9 : R := #$83'Q'#$81'['#$83#$80;
        10 : R := #$D3#$CE#$CF#$B7;
        11 : R := #$B0#$D4#$C0#$D3;
        12 : R := #$88#$A3#$E0#$EB;
        13 : R := #$A9#$A8#$EC#$E4#$99#$C7;
        14 : R := 'Jocuri';
      End;
    190 :
      Case Lg Of
        1 : R := 'Day, month, year (DD/MM/YYYY)';
        2 : R := 'Tag, Monat, Jahr (TT/MM/JJJJ)';
        3 : R := 'D'#$A1'a, mes, a'#$A4'o (DD/MM/AAAA)';
        4 : R := 'Giorno, mese, anno (GG/MM/AAAA)';
        5 : R := 'Dita, muaji, viti (DD/MM/VVVV)';
        6 : R := 'Dia, m'#$88's, ano (DD/MM/AAAA)';
        7 : R := 'Dag, m'#$86'nad, '#$86'r (DD/MM/'#$8F#$8F#$8F#$8F')';
        8 : R := 'Dag, m'#$86'ned, '#$86'r (DD/MM/'#$8F#$8F#$8F#$8F')';
        9 : R := #$93#$FA#$81'A'#$8C#$8E#$81'A'#$94'N (DD/MM/YYYY)';
        10 : R := #$C8#$D5#$A1#$A2#$D4#$C2#$A1#$A2#$C4#$EA' (DD/MM/YYYY)';
        11 : R := #$C0#$CF', '#$BF#$F9', '#$BF#$AC' (DD/MM/YYYY)';
        12 : R := #$84#$A5#$AD#$EC', '#$AC#$A5#$E1#$EF#$E6', '#$A3#$AE#$A4' ('#$84#$84'/'#$8C
        + #$8C'/'#$83#$83#$83#$83')';
        13 : R := '(DD/MM/YYYY) '#$C9#$E6#$D3' '#$AC#$D1#$F4#$D4' '#$AC#$EF#$E8#$EA;
        14 : R := 'Zi, lun'#$C7', an (ZZ/LL/AAAA)';
      End;
    191 :
      Case Lg Of
        1 : R := 'Keno';
        2 : R := 'Keno';
        3 : R := 'Keno';
        4 : R := 'Keno';
        5 : R := 'Keno';
        6 : R := 'Keno';
        7 : R := 'Keno';
        8 : R := 'Keno';
        9 : R := #$83'L'#$83'm';
        10 : R := #$BB#$F9#$C5#$B5;
        11 : R := #$C5#$B0#$B3#$EB;
        12 : R := #$8A#$A5#$AD#$AE;
        13 : R := #$E8#$E6#$EA#$E3;
        14 : R := 'Keno';
      End;
    192 :
      Case Lg Of
        1 : R := 'The Smilings Apocalypse';
        2 : R := 'Die Smilings-Apokalypse';
        3 : R := 'El Apocalipsis de los Smilings';
        4 : R := 'L'#39'Apocalisse degli Smilings';
        5 : R := 'Apokalipsi i Smilings';
        6 : R := 'O Apocalipse dos Smilings';
        7 : R := 'Smilings apokalyps';
        8 : R := 'Smilings'#39' apokalypse';
        9 : R := 'Smilings '#$82#$CC#$96#$D9#$8E#$A6#$98'^';
        10 : R := 'Smilings '#$C4#$A9#$C8#$D5;
        11 : R := 'Smilings '#$B9#$AC#$BD#$C3#$B7#$CF;
        12 : R := #$80#$AF#$AE#$AA#$A0#$AB#$A8#$AF#$E1#$A8#$E1' Smilings';
        13 : R := 'Smilings '#$C9#$E5#$A8#$EA#$E2;
        14 : R := 'Apocalipsa Smilings';
      End;
    193 :
      Case Lg Of
        1 : R := 'L25';
        2 : R := 'L25';
        3 : R := 'L25';
        4 : R := 'L25';
        5 : R := 'L25';
        6 : R := 'L25';
        7 : R := 'L25';
        8 : R := 'L25';
        9 : R := 'L25';
        10 : R := 'L25';
        11 : R := 'L25';
        12 : R := 'L25';
        13 : R := 'L25';
        14 : R := 'L25';
      End;
    194 :
      Case Lg Of
        1 : R := 'The language is kept in CONFIG.SYS';
        2 : R := 'Die Sprache steht in CONFIG.SYS';
        3 : R := 'El idioma se guarda en CONFIG.SYS';
        4 : R := 'La lingua '#$8A' salvata in CONFIG.SYS';
        5 : R := 'Gjuha ruhet n'#$89' CONFIG.SYS';
        6 : R := 'O idioma '#$82' guardado no CONFIG.SYS';
        7 : R := 'Spr'#$86'ket sparas i CONFIG.SYS';
        8 : R := 'Sproget gemmes i CONFIG.SYS';
        9 : R := #$8C#$BE#$8C#$EA#$82#$CD' CONFIG.SYS '#$82#$C9#$95#$DB#$91#$B6#$82#$B3#$82
        + #$EA#$81'A';
        10 : R := #$D3#$EF#$D1#$D4#$B1#$A3#$B4#$E6#$D4#$DA' CONFIG.SYS '#$D6#$D0#$A3#$AC;
        11 : R := #$BE#$F0#$BE#$EE#$B4#$C2' CONFIG.SYS'#$BF#$A1' '#$C0#$FA#$C0#$E5#$B5#$C7
        + #$B8#$E7;
        12 : R := #$9F#$A7#$EB#$AA' '#$E5#$E0#$A0#$AD#$A8#$E2#$E1#$EF' '#$A2' CONFIG.SYS';
        13 : R := 'CONFIG.SYS '#$F6#$E1' '#$C9#$F7#$E4#$E4#$C7' '#$D8#$E1#$CD#$CA;
        14 : R := 'Limba este p'#$C7'strat'#$C7' '#$8C'n CONFIG.SYS';
      End;
    195 :
      Case Lg Of
        1 : R := 'Language';
        2 : R := 'Sprache';
        3 : R := 'Idioma';
        4 : R := 'Lingua';
        5 : R := 'Gjuha';
        6 : R := 'Idioma';
        7 : R := 'Spr'#$86'k';
        8 : R := 'Sprog';
        9 : R := #$8C#$BE#$8C#$EA;
        10 : R := #$D3#$EF#$D1#$D4;
        11 : R := #$BE#$F0#$BE#$EE;
        12 : R := #$9F#$A7#$EB#$AA;
        13 : R := #$C9#$F7#$E4#$E4#$C7;
        14 : R := 'Limb'#$C7;
      End;
    196 :
      Case Lg Of
        1 : R := 'Program language (SET LANGUAGE=):';
        2 : R := 'Programmsprache (SET LANGUAGE=):';
        3 : R := 'Idioma de programas (SET LANGUAGE=):';
        4 : R := 'Lingua dei programmi (SET LANGUAGE=):';
        5 : R := 'Gjuha e programeve (SET LANGUAGE=):';
        6 : R := 'Idioma dos programas (SET LANGUAGE=):';
        7 : R := 'Programmens spr'#$86'k (SET LANGUAGE=):';
        8 : R := 'Programmernes sprog (SET LANGUAGE=):';
        9 : R := #$83'v'#$83#$8D#$83'O'#$83#$89#$83#$80#$82#$CC#$8C#$BE#$8C#$EA' (SET LANGUAGE=):';
        10 : R := #$B3#$CC#$D0#$F2#$D3#$EF#$D1#$D4' (SET LANGUAGE=):';
        11 : R := #$C7#$C1#$B7#$CE#$B1#$D7#$B7#$A5' '#$BE#$F0#$BE#$EE' (SET LANGUAGE=):';
        12 : R := #$9F#$A7#$EB#$AA' '#$AF#$E0#$AE#$A3#$E0#$A0#$AC#$AC' (SET LANGUAGE=):';
        13 : R := ':(=SET LANGUAGE) '#$AD#$E5#$C7#$D1#$C8#$E4#$C7' '#$C9#$F7#$E4;
        14 : R := 'Limba programelor (SET LANGUAGE=):';
      End;
    197 :
      Case Lg Of
        1 : R := 'The Task Manager (TASKMGR.EXE) cannot be found.';
        2 : R := 'Der Task-Manager (TASKMGR.EXE) wurde nicht gefunden.';
        3 : R := 'No se encuentra el Administrador de tareas (TASKMGR.EXE).';
        4 : R := 'Impossibile trovare Gestione attivit'#$85' (TASKMGR.EXE).';
        5 : R := 'Menaxheri i detyrave (TASKMGR.EXE) nuk u gjet.';
        6 : R := 'O Gestor de tarefas (TASKMGR.EXE) n'#$C6'o foi encontrado.';
        7 : R := 'Aktivitetshanteraren (TASKMGR.EXE) hittades inte.';
        8 : R := 'Joblisten (TASKMGR.EXE) blev ikke fundet.';
        9 : R := #$83'^'#$83'X'#$83'N'#$83'}'#$83'l'#$81'['#$83'W'#$83#$83#$81'[ (TASKMGR.EXE) '#$82
        + #$AA#$8C#$A9#$82#$C2#$82#$A9#$82#$E8#$82#$DC#$82#$B9#$82#$F1#$81'B';
        10 : R := #$D5#$D2#$B2#$BB#$B5#$BD#$C8#$CE#$CE#$F1#$B9#$DC#$C0#$ED#$C6#$F7' (TASKMGR.EXE)'#$A1
        + #$A3;
        11 : R := #$C0#$DB#$BE#$F7' '#$B0#$FC#$B8#$AE#$C0#$DA'(TASKMGR.EXE)'#$B8#$A6' '#$C3
        + #$A3#$C0#$BB' '#$BC#$F6' '#$BE#$F8#$BD#$C0#$B4#$CF#$B4#$D9'.';
        12 : R := #$84#$A8#$E1#$AF#$A5#$E2#$E7#$A5#$E0' '#$A7#$A0#$A4#$A0#$E7' (TASKMGR.EXE) '#$AD
        + #$A5' '#$AD#$A0#$A9#$A4#$A5#$AD'.';
        13 : R := '.(TASKMGR.EXE) '#$EF#$A8#$F4#$E5#$E4#$C7' '#$C9#$D1#$C7#$CF#$C7' '#$F5
        + #$E4#$D9' '#$D1#$E8#$CB#$EC#$E4#$C7' '#$D1#$D0#$EC#$CA;
        14 : R := 'Managerul de activit'#$C7#$EE'i (TASKMGR.EXE) nu a fost g'#$C7'sit.';
      End;
    198 :
      Case Lg Of
        1 : R := 'The Plumber';
        2 : R := 'Der Klempner';
        3 : R := 'El Fontanero';
        4 : R := 'L'#39'Idraulico';
        5 : R := 'Hidrauliku';
        6 : R := 'O Canalizador';
        7 : R := 'R'#$94'rmokaren';
        8 : R := 'Blikkenslageren';
        9 : R := #$94'z'#$8A#$C7#$8D'H';
        10 : R := #$B9#$DC#$B5#$C0#$B9#$A4;
        11 : R := #$B9#$E8#$B0#$FC#$B0#$F8;
        12 : R := #$82#$AE#$A4#$AE#$AF#$E0#$AE#$A2#$AE#$A4#$E7#$A8#$AA;
        13 : R := #$FC#$A8#$C8#$D3#$E4#$C7;
        14 : R := 'Instalatorul';
      End;
    199 :
      Case Lg Of
        1 : R := 'Drive A';
        2 : R := 'Laufwerk A';
        3 : R := 'Unidad A';
        4 : R := 'Unit'#$85' A';
        5 : R := 'Disku A';
        6 : R := 'Unidade A';
        7 : R := 'Enhet A';
        8 : R := 'Drev A';
        9 : R := #$83'h'#$83#$89#$83'C'#$83'u A';
        10 : R := #$C7#$FD#$B6#$AF#$C6#$F7' A';
        11 : R := #$B5#$E5#$B6#$F3#$C0#$CC#$BA#$EA' A';
        12 : R := #$84#$A8#$E1#$AA#$AE#$A2#$AE#$A4' A';
        13 : R := 'A '#$BE#$C7#$D1#$E2#$99#$C7' '#$FC#$D1#$CD#$E5;
        14 : R := 'Unitate A';
      End;
    200 :
      Case Lg Of
        1 : R := 'MP3 Player';
        2 : R := 'MP3-Player';
        3 : R := 'Reproductor MP3';
        4 : R := 'Lettore MP3';
        5 : R := 'Lexues MP3';
        6 : R := 'Leitor de MP3';
        7 : R := 'MP3-spelare';
        8 : R := 'MP3-afspiller';
        9 : R := 'MP3 '#$83'v'#$83#$8C#$81'['#$83#$84#$81'[';
        10 : R := 'MP3 '#$B2#$A5#$B7#$C5#$C6#$F7;
        11 : R := 'MP3 '#$C7#$C3#$B7#$B9#$C0#$CC#$BE#$EE;
        12 : R := 'MP3-'#$AF#$AB#$A5#$A5#$E0;
        13 : R := 'MP3 '#$FB#$F7#$D4#$E5;
        14 : R := 'Player MP3';
      End;
    201 :
      Case Lg Of
        1 : R := 'Drives';
        2 : R := 'Laufwerke';
        3 : R := 'Unidades';
        4 : R := 'Unit'#$85;
        5 : R := 'Disqet';
        6 : R := 'Unidades';
        7 : R := 'Enheter';
        8 : R := 'Drev';
        9 : R := #$83'h'#$83#$89#$83'C'#$83'u';
        10 : R := #$C7#$FD#$B6#$AF#$C6#$F7;
        11 : R := #$B5#$E5#$B6#$F3#$C0#$CC#$BA#$EA;
        12 : R := #$84#$A8#$E1#$AA#$A8;
        13 : R := #$BE#$C7#$D1#$E2#$99#$C7' '#$AA#$A8#$E3#$D1#$CD#$E5;
        14 : R := 'Unit'#$C7#$EE'i';
      End;
    202 :
      Case Lg Of
        1 : R := 'Slow';
        2 : R := 'Langsam';
        3 : R := 'Lento';
        4 : R := 'Lento';
        5 : R := 'Ngadal'#$89;
        6 : R := 'Lento';
        7 : R := 'L'#$86'ngsam';
        8 : R := 'Langsom';
        9 : R := #$92'x'#$82#$A2;
        10 : R := #$C2#$FD;
        11 : R := #$B4#$C0#$B8#$AE#$B0#$D4;
        12 : R := #$8C#$A5#$A4#$AB#$A5#$AD#$AD#$AE;
        13 : R := #$C1#$F6#$D7#$C8;
        14 : R := 'Lent';
      End;
    203 :
      Case Lg Of
        1 : R := 'The Smilings';
        2 : R := 'Die Smilings';
        3 : R := 'Los Smilings';
        4 : R := 'Gli Smilings';
        5 : R := 'Smilings';
        6 : R := 'Os Smilings';
        7 : R := 'Smilings';
        8 : R := 'Smilings';
        9 : R := 'Smilings';
        10 : R := 'Smilings';
        11 : R := 'Smilings';
        12 : R := 'Smilings';
        13 : R := 'Smilings';
        14 : R := 'Smilings';
      End;
    204 :
      Case Lg Of
        1 : R := 'The Martian'#39's Bubbles';
        2 : R := 'Die Blasen des Marsianers';
        3 : R := 'Las burbujas del marciano';
        4 : R := 'Le bolle del marziano';
        5 : R := 'Flluskat e marsianit';
        6 : R := 'As bolhas do marciano';
        7 : R := 'Marsianens bubblor';
        8 : R := 'Marsboens bobler';
        9 : R := #$89#$CE#$90#$AF#$90'l'#$82#$CC#$96'A';
        10 : R := #$BB#$F0#$D0#$C7#$C8#$CB#$B5#$C4#$C5#$DD#$C5#$DD;
        11 : R := #$C8#$AD#$BC#$BA#$C0#$CE#$C0#$C7' '#$B0#$C5#$C7#$B0;
        12 : R := #$8F#$E3#$A7#$EB#$E0#$A8' '#$AC#$A0#$E0#$E1#$A8#$A0#$AD#$A8#$AD#$A0;
        13 : R := #$F6#$CE#$EA#$D1#$E5#$E4#$C7' '#$AA#$A8#$D9#$A8#$E2#$E1;
        14 : R := 'Bulele mar'#$EE'ianului';
      End;
    205 :
      Case Lg Of
        1 : R := 'Winter Games';
        2 : R := 'Winterspiele';
        3 : R := 'Juegos de invierno';
        4 : R := 'Giochi invernali';
        5 : R := 'Loj'#$89'rat e dimrit';
        6 : R := 'Os jogos de inverno';
        7 : R := 'Vinterspelen';
        8 : R := 'Vinterlegene';
        9 : R := #$93'~'#$8B'G'#$8B#$A3#$8B'Z';
        10 : R := #$B6#$AC#$BC#$BE#$D4#$CB#$B6#$AF#$BB#$E1;
        11 : R := #$B0#$DC#$BF#$EF' '#$B0#$D4#$C0#$D3;
        12 : R := #$87#$A8#$AC#$AD#$A8#$A5' '#$A8#$A3#$E0#$EB;
        13 : R := #$C9#$EA#$E8#$CA#$D4#$E4#$C7' '#$A9#$A8#$EC#$E4#$99#$C7;
        14 : R := 'Jocuri de iarn'#$C7;
      End;
    206 :
      Case Lg Of
        1 : R := 'Lights';
        2 : R := 'Lights';
        3 : R := 'Lights';
        4 : R := 'Lights';
        5 : R := 'Lights';
        6 : R := 'Lights';
        7 : R := 'Lights';
        8 : R := 'Lights';
        9 : R := 'Lights';
        10 : R := 'Lights';
        11 : R := 'Lights';
        12 : R := #$8E#$A3#$AE#$AD#$EC#$AA#$A8;
        13 : R := #$C1#$C7#$E8#$D6#$99#$C7;
        14 : R := 'Lights';
      End;
    207 :
      Case Lg Of
        1 : R := 'Window List';
        2 : R := 'Fensterliste';
        3 : R := 'Lista de ventanas';
        4 : R := 'Elenco finestre';
        5 : R := 'Lista e dritareve';
        6 : R := 'Lista de janelas';
        7 : R := 'F'#$94'nsterlista';
        8 : R := 'Vinduesliste';
        9 : R := #$83'E'#$83'B'#$83#$93#$83'h'#$83'E'#$81'E'#$83#$8A#$83'X'#$83'g';
        10 : R := #$B4#$B0#$BF#$DA#$C1#$D0#$B1#$ED;
        11 : R := #$C3#$A2' '#$B8#$F1#$B7#$CF;
        12 : R := #$91#$AF#$A8#$E1#$AE#$AA' '#$AE#$AA#$AE#$AD;
        13 : R := #$D0#$E1#$C7#$E8#$E6#$E4#$C7' '#$C9#$E5#$C6#$A8#$E2;
        14 : R := 'List'#$C7' ferestre';
      End;
    208 :
      Case Lg Of
        1 : R := 'Window list:';
        2 : R := 'Fensterliste:';
        3 : R := 'Lista de ventanas:';
        4 : R := 'Elenco finestre:';
        5 : R := 'Lista e dritareve:';
        6 : R := 'Lista de janelas:';
        7 : R := 'F'#$94'nsterlista:';
        8 : R := 'Vinduesliste:';
        9 : R := #$83'E'#$83'B'#$83#$93#$83'h'#$83'E'#$81'E'#$83#$8A#$83'X'#$83'g:';
        10 : R := #$B4#$B0#$BF#$DA#$C1#$D0#$B1#$ED':';
        11 : R := #$C3#$A2' '#$B8#$F1#$B7#$CF':';
        12 : R := #$91#$AF#$A8#$E1#$AE#$AA' '#$AE#$AA#$AE#$AD':';
        13 : R := ':'#$D0#$E1#$C7#$E8#$E6#$E4#$C7' '#$C9#$E5#$C6#$A8#$E2;
        14 : R := 'List'#$C7' ferestre:';
      End;
    209 :
      Case Lg Of
        1 : R := 'Logo';
        2 : R := 'Logo';
        3 : R := 'Logo';
        4 : R := 'Logo';
        5 : R := 'Logoja';
        6 : R := 'Log'#$A2'tipo';
        7 : R := 'Logotyp';
        8 : R := 'Logo';
        9 : R := #$83#$8D#$83'S';
        10 : R := #$BB#$D5#$B1#$EA;
        11 : R := #$B7#$CE#$B0#$ED;
        12 : R := #$8B#$AE#$A3#$AE#$E2#$A8#$AF;
        13 : R := #$D1#$A8#$EC#$D4#$E4#$C7;
        14 : R := 'Logo';
      End;
    210 :
      Case Lg Of
        1 : R := 'Logo shown at desktop startup:';
        2 : R := 'Logo beim Start des Desktops:';
        3 : R := 'Logo al iniciar el escritorio:';
        4 : R := 'Logo all'#39'avvio della scrivania:';
        5 : R := 'Logoja n'#$89' nisjen e desktopit:';
        6 : R := 'Log'#$A2'tipo ao iniciar o ambiente:';
        7 : R := 'Logotyp vid start av skrivbordet:';
        8 : R := 'Logo ved start af skrivebordet:';
        9 : R := #$83'f'#$83'X'#$83'N'#$83'g'#$83'b'#$83'v'#$8B'N'#$93#$AE#$8E#$9E#$82#$C9
        + #$95'\'#$8E#$A6#$82#$B7#$82#$E9#$83#$8D#$83'S:';
        10 : R := #$D7#$C0#$C3#$E6#$C6#$F4#$B6#$AF#$CA#$B1#$CF#$D4#$CA#$BE#$B5#$C4#$BB#$D5
        + #$B1#$EA':';
        11 : R := #$B9#$D9#$C5#$C1' '#$C8#$AD#$B8#$E9' '#$BD#$C3#$C0#$DB' '#$BD#$C3' '#$C7
        + #$A5#$BD#$C3#$C7#$D2' '#$B7#$CE#$B0#$ED':';
        12 : R := #$8B#$AE#$A3#$AE#$E2#$A8#$AF' '#$AF#$E0#$A8' '#$A7#$A0#$AF#$E3#$E1#$AA#$A5
        + ' '#$E0#$A0#$A1#$AE#$E7#$A5#$A3#$AE' '#$E1#$E2#$AE#$AB#$A0':';
        13 : R := ':'#$A9#$CA#$E3#$E5#$E4#$C7' '#$AE#$D7#$D3' '#$C1#$CF#$C8' '#$CF#$E6#$D9
        + ' '#$D1#$A8#$EC#$D4#$E4#$C7;
        14 : R := 'Logo afi'#$AD'at la pornirea desktopului:';
      End;
    211 :
      Case Lg Of
        1 : R := 'Leisure';
        2 : R := 'Freizeit';
        3 : R := 'Ocio';
        4 : R := 'Tempo libero';
        5 : R := 'Koh'#$89' e lir'#$89;
        6 : R := 'Lazer';
        7 : R := 'Fritid';
        8 : R := 'Fritid';
        9 : R := #$8E#$EF#$96#$A1;
        10 : R := #$D0#$DD#$CF#$D0;
        11 : R := #$BF#$A9#$B0#$A1;
        12 : R := #$84#$AE#$E1#$E3#$A3;
        13 : R := #$C9#$EA#$E4#$D3#$CA#$E4#$C7;
        14 : R := 'Timp liber';
      End;
    212 :
      Case Lg Of
        1 : R := 'Long';
        2 : R := 'Lang';
        3 : R := 'Larga';
        4 : R := 'Lunga';
        5 : R := 'E gjat'#$89;
        6 : R := 'Longa';
        7 : R := 'L'#$86'ng';
        8 : R := 'Lang';
        9 : R := #$92#$B7#$82#$A2;
        10 : R := #$B3#$A4;
        11 : R := #$B1#$E6#$B0#$D4;
        12 : R := #$84#$AB#$A8#$AD#$AD#$EB#$A9;
        13 : R := #$FB#$EA#$E8#$D7;
        14 : R := 'Lung'#$C7;
      End;
    213 :
      Case Lg Of
        1 : R := 'Trail length';
        2 : R := 'Spurl'#$84'nge';
        3 : R := 'Longitud del rastro';
        4 : R := 'Lunghezza della scia';
        5 : R := 'Gjat'#$89'sia e gjurm'#$89's';
        6 : R := 'Comprimento do rasto';
        7 : R := 'Sp'#$86'rets l'#$84'ngd';
        8 : R := 'Sporets l'#$91'ngde';
        9 : R := #$8B'O'#$90#$D5#$82#$CC#$92#$B7#$82#$B3;
        10 : R := #$B9#$EC#$BC#$A3#$B3#$A4#$B6#$C8;
        11 : R := #$C0#$DA#$C3#$EB' '#$B1#$E6#$C0#$CC;
        12 : R := #$84#$AB#$A8#$AD#$A0' '#$E1#$AB#$A5#$A4#$A0;
        13 : R := #$D1#$CB#$99#$C7' '#$FB#$E8#$D7;
        14 : R := 'Lungimea urmei';
      End;
    214 :
      Case Lg Of
        1 : R := 'Lorenzo';
        2 : R := 'Lorenzo';
        3 : R := 'Lorenzo';
        4 : R := 'Lorenzo';
        5 : R := 'Lorenzo';
        6 : R := 'Lorenzo';
        7 : R := 'Lorenzo';
        8 : R := 'Lorenzo';
        9 : R := 'Lorenzo';
        10 : R := 'Lorenzo';
        11 : R := 'Lorenzo';
        12 : R := 'Lorenzo';
        13 : R := 'Lorenzo';
        14 : R := 'Lorenzo';
      End;
    215 :
      Case Lg Of
        1 : R := 'Magenta';
        2 : R := 'Magenta';
        3 : R := 'Magenta';
        4 : R := 'Magenta';
        5 : R := 'Magenta';
        6 : R := 'Magenta';
        7 : R := 'Magenta';
        8 : R := 'Magenta';
        9 : R := #$83'}'#$83'['#$83#$93#$83'^';
        10 : R := #$D1#$F3#$BA#$EC#$C9#$AB;
        11 : R := #$C0#$DA#$C8#$AB;
        12 : R := #$8F#$E3#$E0#$AF#$E3#$E0#$AD#$EB#$A9;
        13 : R := #$F6#$E6#$C7#$E8#$CC#$D1#$C3;
        14 : R := 'Magenta';
      End;
    216 :
      Case Lg Of
        1 : R := 'Dark Magenta';
        2 : R := 'Dunkelmagenta';
        3 : R := 'Magenta oscuro';
        4 : R := 'Magenta scuro';
        5 : R := 'Magenta e err'#$89't';
        6 : R := 'Magenta escuro';
        7 : R := 'M'#$94'rk magenta';
        8 : R := 'M'#$9B'rk magenta';
        9 : R := #$94'Z'#$82#$A2#$83'}'#$83'['#$83#$93#$83'^';
        10 : R := #$C9#$EE#$D1#$F3#$BA#$EC#$C9#$AB;
        11 : R := #$C1#$F8#$C7#$D1' '#$C0#$DA#$C8#$AB;
        12 : R := #$92#$A5#$AC#$AD#$AE'-'#$AF#$E3#$E0#$AF#$E3#$E0#$AD#$EB#$A9;
        13 : R := #$F2#$E3#$C7#$CF' '#$F6#$E6#$C7#$E8#$CC#$D1#$C3;
        14 : R := 'Magenta '#$8C'nchis';
      End;
    217 :
      Case Lg Of
        1 : R := 'Mahjongg Solitaire';
        2 : R := 'Mahjongg-Solit'#$84'r';
        3 : R := 'Solitario Mahjongg';
        4 : R := 'Solitario Mahjongg';
        5 : R := 'Mahjongg Solitar';
        6 : R := 'Mahjongg Solit'#$A0'rio';
        7 : R := 'Mahjongg-patiens';
        8 : R := 'Mahjongg-kabale';
        9 : R := #$96#$83#$90#$9D#$83'\'#$83#$8A#$83'e'#$83'B'#$83'A';
        10 : R := #$C2#$E9#$BD#$AB#$BD#$D3#$C1#$FA;
        11 : R := #$B8#$B6#$C0#$DB' '#$BC#$D6#$B8#$AE#$C5#$D7#$BE#$EE;
        12 : R := #$8F#$A0#$E1#$EC#$EF#$AD#$E1' '#$8C#$A0#$A4#$A6#$AE#$AD#$A3;
        13 : R := #$ED#$E6#$E8#$CC#$A8#$E5' '#$D1#$EA#$CA#$EA#$E4#$E8#$D3;
        14 : R := 'Mahjongg Solitaire';
      End;
    218 :
      Case Lg Of
        1 : R := 'Shift + button 1 click';
        2 : R := 'Umschalt + Klick mit Taste 1';
        3 : R := 'May'#$A3's + clic del bot'#$A2'n 1';
        4 : R := 'Maiusc + clic del pulsante 1';
        5 : R := 'Shift + klikim i butonit 1';
        6 : R := 'Shift + clique do bot'#$C6'o 1';
        7 : R := 'Skift + klick med knapp 1';
        8 : R := 'Skift + klik med knap 1';
        9 : R := 'Shift + '#$83'{'#$83'^'#$83#$93' 1 '#$82#$CC#$83'N'#$83#$8A#$83'b'#$83
        + 'N';
        10 : R := 'Shift + '#$B5#$A5#$BB#$F7#$B0#$B4#$C5#$A5' 1';
        11 : R := 'Shift + '#$B9#$F6#$C6#$B0' 1 '#$C5#$AC#$B8#$AF;
        12 : R := 'Shift + '#$E9#$A5#$AB#$E7#$AE#$AA' '#$AA#$AD#$AE#$AF#$AA#$AE#$A9' 1';
        13 : R := '1 '#$D1#$D2#$E4#$C7' '#$D1#$E2#$E6' + Shift';
        14 : R := 'Shift + clic pe butonul 1';
      End;
    219 :
      Case Lg Of
        1 : R := 'Joystick';
        2 : R := 'Joystick';
        3 : R := 'Mando de juego';
        4 : R := 'Joystick';
        5 : R := 'Lev'#$89' loje';
        6 : R := 'Joystick';
        7 : R := 'Styrspak';
        8 : R := 'Joystick';
        9 : R := #$83'Q'#$81'['#$83#$80#$83'p'#$83'b'#$83'h';
        10 : R := #$D3#$CE#$CF#$B7#$CA#$D6#$B1#$FA;
        11 : R := #$B0#$D4#$C0#$D3#$C6#$D0#$B5#$E5;
        12 : R := #$84#$A6#$AE#$A9#$E1#$E2#$A8#$AA;
        13 : R := #$EF#$E3#$CD#$CA#$E4#$C7' '#$DF#$C7#$D1#$D0;
        14 : R := 'Joystick';
      End;
    220 :
      Case Lg Of
        1 : R := 'Math';
        2 : R := 'Mathe';
        3 : R := 'Matem'#$A0'ticas';
        4 : R := 'Matematica';
        5 : R := 'Matematik'#$89;
        6 : R := 'Matem'#$A0'tica';
        7 : R := 'Matematik';
        8 : R := 'Matematik';
        9 : R := #$90#$94#$8A'w';
        10 : R := #$CA#$FD#$D1#$A7;
        11 : R := #$BC#$F6#$C7#$D0;
        12 : R := #$8C#$A0#$E2#$A5#$AC#$A0#$E2#$A8#$AA#$A0;
        13 : R := #$AA#$A8#$EA#$D6#$A8#$EA#$D1#$E4#$C7;
        14 : R := 'Math';
      End;
    221 :
      Case Lg Of
        1 : R := 'Maximilien CRM';
        2 : R := 'Maximilien CRM';
        3 : R := 'Maximilien CRM';
        4 : R := 'Maximilien CRM';
        5 : R := 'Maximilien CRM';
        6 : R := 'Maximilien CRM';
        7 : R := 'Maximilien CRM';
        8 : R := 'Maximilien CRM';
        9 : R := 'Maximilien CRM';
        10 : R := 'Maximilien CRM';
        11 : R := 'Maximilien CRM';
        12 : R := 'Maximilien CRM';
        13 : R := 'Maximilien CRM';
        14 : R := 'Maximilien CRM';
      End;
    222 :
      Case Lg Of
        1 : R := 'Word Master';
        2 : R := 'Wortmeister';
        3 : R := 'Maestro de palabras';
        4 : R := 'Maestro di parole';
        5 : R := 'Mjeshtri i fjal'#$89've';
        6 : R := 'Mestre das palavras';
        7 : R := 'Ordm'#$84'staren';
        8 : R := 'Ordmesteren';
        9 : R := #$8C#$BE#$97't'#$82#$CC#$92'B'#$90'l';
        10 : R := #$CE#$C4#$D7#$D6#$B4#$F3#$CA#$A6;
        11 : R := #$B4#$DC#$BE#$EE#$C0#$C7' '#$B4#$DE#$C0#$CE;
        12 : R := #$8C#$A0#$E1#$E2#$A5#$E0' '#$E1#$AB#$AE#$A2;
        13 : R := #$AA#$A8#$E5#$E4#$E3#$E4#$C7' '#$CF#$EA#$D3;
        14 : R := 'Maestrul cuvintelor';
      End;
    223 :
      Case Lg Of
        1 : R := 'Code Master';
        2 : R := 'Codemeister';
        3 : R := 'Maestro del c'#$A2'digo';
        4 : R := 'Maestro del codice';
        5 : R := 'Mjeshtri i kodit';
        6 : R := 'Mestre do c'#$A2'digo';
        7 : R := 'Kodm'#$84'staren';
        8 : R := 'Kodemesteren';
        9 : R := #$83'R'#$81'['#$83'h'#$82#$CC#$92'B'#$90'l';
        10 : R := #$C3#$DC#$C2#$EB#$B4#$F3#$CA#$A6;
        11 : R := #$C4#$DA#$B5#$E5#$C0#$C7' '#$B4#$DE#$C0#$CE;
        12 : R := #$8C#$A0#$E1#$E2#$A5#$E0' '#$AA#$AE#$A4#$A0;
        13 : R := #$C9#$D1#$E1#$D4#$E4#$C7' '#$CF#$EA#$D3;
        14 : R := 'Maestrul codului';
      End;
    224 :
      Case Lg Of
        1 : R := 'Context menus:';
        2 : R := 'Kontextmen'#$81's:';
        3 : R := 'Men'#$A3's contextuales:';
        4 : R := 'Menu contestuali:';
        5 : R := 'Menut'#$89' e kontekstit:';
        6 : R := 'Menus de contexto:';
        7 : R := 'Snabbmenyer:';
        8 : R := 'Genvejsmenuer:';
        9 : R := #$83'R'#$83#$93#$83'e'#$83'L'#$83'X'#$83'g'#$81'E'#$83#$81#$83'j'#$83#$85
        + #$81'[:';
        10 : R := #$BF#$EC#$BD#$DD#$B2#$CB#$B5#$A5':';
        11 : R := #$BB#$F3#$C8#$B2#$BF#$A1' '#$B8#$C2#$B4#$C2' '#$B8#$DE#$B4#$BA':';
        12 : R := #$8A#$AE#$AD#$E2#$A5#$AA#$E1#$E2#$AD#$EB#$A5' '#$AC#$A5#$AD#$EE':';
        13 : R := ':'#$C9#$E2#$CB#$C8#$E6#$E5#$E4#$C7' '#$EF#$C6#$C7#$E8#$E2#$E4#$C7;
        14 : R := 'Meniuri contextuale:';
      End;
    225 :
      Case Lg Of
        1 : R := 'Telegram Messenger';
        2 : R := 'Telegram-Messenger';
        3 : R := 'Mensajer'#$A1'a Telegram';
        4 : R := 'Messaggistica Telegram';
        5 : R := 'Mesazhe Telegram';
        6 : R := 'Mensagens Telegram';
        7 : R := 'Telegram-meddelanden';
        8 : R := 'Telegram-beskeder';
        9 : R := 'Telegram '#$83#$81#$83'b'#$83'Z'#$83#$93#$83'W'#$83#$83#$81'[';
        10 : R := 'Telegram '#$CF#$FB#$CF#$A2;
        11 : R := 'Telegram '#$B8#$DE#$BD#$C5#$C0#$FA;
        12 : R := #$8C#$A5#$E1#$E1#$A5#$AD#$A4#$A6#$A5#$E0' Telegram';
        13 : R := 'Telegram '#$C9#$E4#$D3#$C7#$D1#$E5;
        14 : R := 'Mesagerie Telegram';
      End;
    226 :
      Case Lg Of
        1 : R := 'Measurements';
        2 : R := 'Ma'#$E1'einheiten';
        3 : R := 'Medidas';
        4 : R := 'Misure';
        5 : R := 'Masat';
        6 : R := 'Medidas';
        7 : R := 'M'#$86'ttenheter';
        8 : R := 'M'#$86'leenheder';
        9 : R := #$92'P'#$88#$CA#$8C'n';
        10 : R := #$B6#$C8#$C1#$BF#$B5#$A5#$CE#$BB;
        11 : R := #$C3#$F8#$C1#$A4' '#$B4#$DC#$C0#$A7;
        12 : R := #$85#$A4#$A8#$AD#$A8#$E6#$EB' '#$A8#$A7#$AC#$A5#$E0#$A5#$AD#$A8#$EF;
        13 : R := #$AA#$A8#$D3#$A8#$EA#$E2#$E4#$C7;
        14 : R := 'M'#$C7'sur'#$C7'tori';
      End;
    227 :
      Case Lg Of
        1 : R := 'Metric';
        2 : R := 'Metrisch';
        3 : R := 'M'#$82'tricas';
        4 : R := 'Metriche';
        5 : R := 'Metrike';
        6 : R := 'M'#$82'tricas';
        7 : R := 'Metriska';
        8 : R := 'Metriske';
        9 : R := #$83#$81#$81'['#$83'g'#$83#$8B#$96'@';
        10 : R := #$B9#$AB#$D6#$C6;
        11 : R := #$B9#$CC#$C5#$CD#$B9#$FD;
        12 : R := #$8C#$A5#$E2#$E0#$A8#$E7#$A5#$E1#$AA#$A8#$A5;
        13 : R := #$C9#$EA#$D1#$CA#$E5#$E4#$C7;
        14 : R := 'Metric';
      End;
    228 :
      Case Lg Of
        1 : R := 'Centipede';
        2 : R := 'Tausendf'#$81#$E1'ler';
        3 : R := 'Ciempi'#$82's';
        4 : R := 'Millepiedi';
        5 : R := 'Shum'#$89'k'#$89'mb'#$89'shi';
        6 : R := 'Centopeia';
        7 : R := 'Tusenfoting';
        8 : R := 'Tusindben';
        9 : R := #$83#$80#$83'J'#$83'f';
        10 : R := #$F2#$DA#$F2#$BC;
        11 : R := #$C1#$F6#$B3#$D7;
        12 : R := #$91#$AE#$E0#$AE#$AA#$AE#$AD#$AE#$A6#$AA#$A0;
        13 : R := #$F2#$EA#$EC#$C8#$D1#$C3#$E8' '#$C5#$C8#$D1#$C3' '#$EF#$C3;
        14 : R := 'Miriapodul';
      End;
    229 :
      Case Lg Of
        1 : R := 'Timing';
        2 : R := 'Zeitsteuerung';
        3 : R := 'Tiempos';
        4 : R := 'Tempi';
        5 : R := 'Koha';
        6 : R := 'Tempos';
        7 : R := 'Tidsinst'#$84'llning';
        8 : R := 'Timing';
        9 : R := #$83'^'#$83'C'#$83'~'#$83#$93#$83'O';
        10 : R := #$BC#$C6#$CA#$B1;
        11 : R := #$C5#$B8#$C0#$CC#$B9#$D6;
        12 : R := #$88#$AD#$E2#$A5#$E0#$A2#$A0#$AB#$EB;
        13 : R := #$AA#$EA#$E2#$E8#$CA#$E4#$C7;
        14 : R := 'Timpi';
      End;
    230 :
      Case Lg Of
        1 : R := 'Templates';
        2 : R := 'Schablonen';
        3 : R := 'Plantillas';
        4 : R := 'Modelli';
        5 : R := 'Shabllonet';
        6 : R := 'Modelos';
        7 : R := 'Mallar';
        8 : R := 'Skabeloner';
        9 : R := #$83'e'#$83#$93#$83'v'#$83#$8C#$81'['#$83'g';
        10 : R := #$C4#$A3#$B0#$E5;
        11 : R := #$C5#$DB#$C7#$C3#$B8#$B4;
        12 : R := #$98#$A0#$A1#$AB#$AE#$AD#$EB;
        13 : R := #$A9#$E4#$C7#$E8#$E2#$E4#$C7;
        14 : R := #$B8'abloane';
      End;
    231 :
      Case Lg Of
        1 : R := 'Month, day, year (MM/DD/YYYY)';
        2 : R := 'Monat, Tag, Jahr (MM/TT/JJJJ)';
        3 : R := 'Mes, d'#$A1'a, a'#$A4'o (MM/DD/AAAA)';
        4 : R := 'Mese, giorno, anno (MM/GG/AAAA)';
        5 : R := 'Muaji, dita, viti (MM/DD/VVVV)';
        6 : R := 'M'#$88's, dia, ano (MM/DD/AAAA)';
        7 : R := 'M'#$86'nad, dag, '#$86'r (MM/DD/'#$8F#$8F#$8F#$8F')';
        8 : R := 'M'#$86'ned, dag, '#$86'r (MM/DD/'#$8F#$8F#$8F#$8F')';
        9 : R := #$8C#$8E#$81'A'#$93#$FA#$81'A'#$94'N (MM/DD/YYYY)';
        10 : R := #$D4#$C2#$A1#$A2#$C8#$D5#$A1#$A2#$C4#$EA' (MM/DD/YYYY)';
        11 : R := #$BF#$F9', '#$C0#$CF', '#$BF#$AC' (MM/DD/YYYY)';
        12 : R := #$8C#$A5#$E1#$EF#$E6', '#$A4#$A5#$AD#$EC', '#$A3#$AE#$A4' ('#$8C#$8C'/'#$84
        + #$84'/'#$83#$83#$83#$83')';
        13 : R := '(MM/DD/YYYY) '#$C9#$E6#$D3' '#$AC#$EF#$E8#$EA' '#$AC#$D1#$F4#$D4;
        14 : R := 'Lun'#$C7', zi, an (LL/ZZ/AAAA)';
      End;
    232 :
      Case Lg Of
        1 : R := 'My Zoo';
        2 : R := 'Mein Zoo';
        3 : R := 'Mi zoo';
        4 : R := 'Il mio zoo';
        5 : R := 'Zoo-ja ime';
        6 : R := 'O meu zoo';
        7 : R := 'Mitt zoo';
        8 : R := 'Min zoo';
        9 : R := #$83'}'#$83'C'#$93#$AE#$95#$A8#$89#$80;
        10 : R := #$CE#$D2#$B5#$C4#$B6#$AF#$CE#$EF#$D4#$B0;
        11 : R := #$B3#$AA#$C0#$C7' '#$B5#$BF#$B9#$B0#$BF#$F8;
        12 : R := #$8C#$AE#$A9' '#$A7#$AE#$AE#$AF#$A0#$E0#$AA;
        13 : R := #$F6#$CA#$A8#$E6#$C7#$E8#$EA#$CD' '#$C9#$E2#$EA#$CF#$CD;
        14 : R := 'Zoo-ul meu';
      End;
    233 :
      Case Lg Of
        1 : R := 'Multimedia';
        2 : R := 'Multimedia';
        3 : R := 'Multimedia';
        4 : R := 'Multimedia';
        5 : R := 'Multimedia';
        6 : R := 'Multim'#$82'dia';
        7 : R := 'Multimedia';
        8 : R := 'Multimedie';
        9 : R := #$83'}'#$83#$8B#$83'`'#$83#$81#$83'f'#$83'B'#$83'A';
        10 : R := #$B6#$E0#$C3#$BD#$CC#$E5;
        11 : R := #$B8#$D6#$C6#$BC#$B9#$CC#$B5#$F0#$BE#$EE;
        12 : R := #$8C#$E3#$AB#$EC#$E2#$A8#$AC#$A5#$A4#$A8#$A0;
        13 : R := #$C9#$CF#$CF#$EC#$CA#$E5#$E4#$C7' '#$D7#$C6#$A8#$D3#$E8#$E4#$C7;
        14 : R := 'Multimedia';
      End;
    234 :
      Case Lg Of
        1 : R := 'Web Browser';
        2 : R := 'Webbrowser';
        3 : R := 'Navegador web';
        4 : R := 'Browser Web';
        5 : R := 'Shfletues Web';
        6 : R := 'Navegador Web';
        7 : R := 'Webbl'#$84'sare';
        8 : R := 'Webbrowser';
        9 : R := 'Web '#$83'u'#$83#$89#$83'E'#$83'U'#$81'[';
        10 : R := #$CD#$F8#$D2#$B3#$E4#$AF#$C0#$C0#$C6#$F7;
        11 : R := #$C0#$A5' '#$BA#$EA#$B6#$F3#$BF#$EC#$C0#$FA;
        12 : R := #$82#$A5#$A1'-'#$A1#$E0#$A0#$E3#$A7#$A5#$E0;
        13 : R := #$A9#$EA#$E8#$E4#$C7' '#$AE#$E1#$D5#$CA#$E5;
        14 : R := 'Navigator web';
      End;
    235 :
      Case Lg Of
        1 : R := 'News Master';
        2 : R := 'News Master';
        3 : R := 'News Master';
        4 : R := 'News Master';
        5 : R := 'News Master';
        6 : R := 'News Master';
        7 : R := 'News Master';
        8 : R := 'News Master';
        9 : R := 'News Master';
        10 : R := 'News Master';
        11 : R := 'News Master';
        12 : R := 'News Master';
        13 : R := 'News Master';
        14 : R := 'News Master';
      End;
    236 :
      Case Lg Of
        1 : R := 'Black';
        2 : R := 'Schwarz';
        3 : R := 'Negro';
        4 : R := 'Nero';
        5 : R := 'E zez'#$89;
        6 : R := 'Preto';
        7 : R := 'Svart';
        8 : R := 'Sort';
        9 : R := #$8D#$95;
        10 : R := #$BA#$DA#$C9#$AB;
        11 : R := #$B0#$CB#$C1#$A4;
        12 : R := #$97#$A5#$E0#$AD#$EB#$A9;
        13 : R := #$CF#$E8#$D3#$C3;
        14 : R := 'Negru';
      End;
    237 :
      Case Lg Of
        1 : R := 'Numbers';
        2 : R := 'Zahlen';
        3 : R := 'N'#$A3'meros';
        4 : R := 'Numeri';
        5 : R := 'Numrat';
        6 : R := 'N'#$A3'meros';
        7 : R := 'Tal';
        8 : R := 'Tal';
        9 : R := #$90#$94#$92'l';
        10 : R := #$CA#$FD#$D7#$D6;
        11 : R := #$BC#$FD#$C0#$DA;
        12 : R := #$97#$A8#$E1#$AB#$A0;
        13 : R := #$EF#$A8#$E2#$D1#$99#$C7;
        14 : R := 'Numere';
      End;
    238 :
      Case Lg Of
        1 : R := 'North Commander';
        2 : R := 'North Commander';
        3 : R := 'North Commander';
        4 : R := 'North Commander';
        5 : R := 'North Commander';
        6 : R := 'North Commander';
        7 : R := 'North Commander';
        8 : R := 'North Commander';
        9 : R := 'North Commander';
        10 : R := 'North Commander';
        11 : R := 'North Commander';
        12 : R := 'North Commander';
        13 : R := 'North Commander';
        14 : R := 'North Commander';
      End;
    239 :
      Case Lg Of
        1 : R := 'Norway';
        2 : R := 'Norwegen';
        3 : R := 'Noruega';
        4 : R := 'Norvegia';
        5 : R := 'Norvegjia';
        6 : R := 'Noruega';
        7 : R := 'Norge';
        8 : R := 'Norge';
        9 : R := #$83'm'#$83#$8B#$83'E'#$83'F'#$81'[';
        10 : R := #$C5#$B2#$CD#$FE;
        11 : R := #$B3#$EB#$B8#$A3#$BF#$FE#$C0#$CC;
        12 : R := #$8D#$AE#$E0#$A2#$A5#$A3#$A8#$EF;
        13 : R := #$AD#$EA#$E8#$D1#$E6#$E4#$C7;
        14 : R := 'Norvegia';
      End;
    240 :
      Case Lg Of
        1 : R := 'Notator for OS2-Zero';
        2 : R := 'Notator for OS2-Zero';
        3 : R := 'Notator for OS2-Zero';
        4 : R := 'Notator for OS2-Zero';
        5 : R := 'Notator for OS2-Zero';
        6 : R := 'Notator for OS2-Zero';
        7 : R := 'Notator for OS2-Zero';
        8 : R := 'Notator for OS2-Zero';
        9 : R := 'Notator for OS2-Zero';
        10 : R := 'Notator for OS2-Zero';
        11 : R := 'Notator for OS2-Zero';
        12 : R := 'Notator for OS2-Zero';
        13 : R := 'Notator for OS2-Zero';
        14 : R := 'Notator for OS2-Zero';
      End;
    241 :
      Case Lg Of
        1 : R := 'New';
        2 : R := 'Neu';
        3 : R := 'Nuevo';
        4 : R := 'Nuovo';
        5 : R := 'I ri';
        6 : R := 'Novo';
        7 : R := 'Ny';
        8 : R := 'Ny';
        9 : R := #$90'V'#$8B'K';
        10 : R := #$D0#$C2#$BD#$A8;
        11 : R := #$BB#$F5#$B7#$CE' '#$B8#$B8#$B5#$E9#$B1#$E2;
        12 : R := #$91#$AE#$A7#$A4#$A0#$E2#$EC;
        13 : R := #$CF#$EA#$CF#$CC;
        14 : R := 'Nou';
      End;
    242 :
      Case Lg Of
        1 : R := 'OS/2-0';
        2 : R := 'OS/2-0';
        3 : R := 'OS/2-0';
        4 : R := 'OS/2-0';
        5 : R := 'OS/2-0';
        6 : R := 'OS/2-0';
        7 : R := 'OS/2-0';
        8 : R := 'OS/2-0';
        9 : R := 'OS/2-0';
        10 : R := 'OS/2-0';
        11 : R := 'OS/2-0';
        12 : R := 'OS/2-0';
        13 : R := 'OS/2-0';
        14 : R := 'OS/2-0';
      End;
    243 :
      Case Lg Of
        1 : R := 'OS/2-0  Workplace Shell';
        2 : R := 'OS/2-0  Workplace Shell';
        3 : R := 'OS/2-0  Workplace Shell';
        4 : R := 'OS/2-0  Workplace Shell';
        5 : R := 'OS/2-0  Workplace Shell';
        6 : R := 'OS/2-0  Workplace Shell';
        7 : R := 'OS/2-0  Workplace Shell';
        8 : R := 'OS/2-0  Workplace Shell';
        9 : R := 'OS/2-0  Workplace Shell';
        10 : R := 'OS/2-0  Workplace Shell';
        11 : R := 'OS/2-0  Workplace Shell';
        12 : R := 'OS/2-0  Workplace Shell';
        13 : R := 'OS/2-0  Workplace Shell';
        14 : R := 'OS/2-0  Workplace Shell';
      End;
    244 :
      Case Lg Of
        1 : R := 'OS2-Zero Debugger';
        2 : R := 'OS2-Zero Debugger';
        3 : R := 'OS2-Zero Debugger';
        4 : R := 'OS2-Zero Debugger';
        5 : R := 'OS2-Zero Debugger';
        6 : R := 'OS2-Zero Debugger';
        7 : R := 'OS2-Zero Debugger';
        8 : R := 'OS2-Zero Debugger';
        9 : R := 'OS2-Zero '#$83'f'#$83'o'#$83'b'#$83'K'#$81'[';
        10 : R := 'OS2-Zero '#$B5#$F7#$CA#$D4#$C6#$F7;
        11 : R := 'OS2-Zero '#$B5#$F0#$B9#$F6#$B0#$C5;
        12 : R := 'OS2-Zero Debugger';
        13 : R := 'OS2-Zero Debugger';
        14 : R := 'OS2-Zero Debugger';
      End;
    245 :
      Case Lg Of
        1 : R := 'Oneirology';
        2 : R := 'Oneirologie';
        3 : R := 'Onirolog'#$A1'a';
        4 : R := 'Onirologia';
        5 : R := 'Onirologji';
        6 : R := 'Onirologia';
        7 : R := 'Dr'#$94'mtydning';
        8 : R := 'Dr'#$9B'mmetydning';
        9 : R := #$96#$B2#$90#$E8#$82#$A2;
        10 : R := #$BD#$E2#$C3#$CE;
        11 : R := #$B2#$DE' '#$C7#$D8#$B8#$F9;
        12 : R := #$8E#$AD#$A8#$E0#$AE#$AB#$AE#$A3#$A8#$EF;
        13 : R := #$EF#$9E#$CD#$99#$C7' '#$D1#$EA#$D3#$E1#$CA;
        14 : R := 'Onirologie';
      End;
    246 :
      Case Lg Of
        1 : R := 'OpenVSP';
        2 : R := 'OpenVSP';
        3 : R := 'OpenVSP';
        4 : R := 'OpenVSP';
        5 : R := 'OpenVSP';
        6 : R := 'OpenVSP';
        7 : R := 'OpenVSP';
        8 : R := 'OpenVSP';
        9 : R := 'OpenVSP';
        10 : R := 'OpenVSP';
        11 : R := 'OpenVSP';
        12 : R := 'OpenVSP';
        13 : R := 'OpenVSP';
        14 : R := 'OpenVSP';
      End;
    247 :
      Case Lg Of
        1 : R := 'Gold';
        2 : R := 'Gold';
        3 : R := 'Oro';
        4 : R := 'Oro';
        5 : R := 'Ar';
        6 : R := 'Ouro';
        7 : R := 'Guld';
        8 : R := 'Guld';
        9 : R := #$8B#$E0;
        10 : R := #$BD#$F0#$C5#$C6;
        11 : R := #$B1#$DD;
        12 : R := #$87#$AE#$AB#$AE#$E2#$AE;
        13 : R := #$A9#$E7#$D0;
        14 : R := 'Aur';
      End;
    248 :
      Case Lg Of
        1 : R := 'Computer Locked';
        2 : R := 'Computer gesperrt';
        3 : R := 'Equipo bloqueado';
        4 : R := 'Computer bloccato';
        5 : R := 'Kompjuteri i ky'#$87'ur';
        6 : R := 'Computador bloqueado';
        7 : R := 'Datorn '#$84'r l'#$86'st';
        8 : R := 'Computeren er l'#$86'st';
        9 : R := #$83'R'#$83#$93#$83's'#$83#$85#$81'['#$83'^'#$81'['#$82#$CC#$83#$8D#$83
        + 'b'#$83'N';
        10 : R := #$BC#$C6#$CB#$E3#$BB#$FA#$D2#$D1#$CB#$F8#$B6#$A8;
        11 : R := #$C4#$C4#$C7#$BB#$C5#$CD' '#$C0#$E1#$B1#$E8;
        12 : R := #$8A#$AE#$AC#$AF#$EC#$EE#$E2#$A5#$E0' '#$A7#$A0#$A1#$AB#$AE#$AA#$A8#$E0
        + #$AE#$A2#$A0#$AD;
        13 : R := #$FB#$E1#$E2#$E5' '#$A9#$E8#$D3#$A8#$CD#$E4#$C7;
        14 : R := 'Computer blocat';
      End;
    249 :
      Case Lg Of
        1 : R := 'Date order:';
        2 : R := 'Datumsreihenfolge:';
        3 : R := 'Orden de la fecha:';
        4 : R := 'Ordine della data:';
        5 : R := 'Rendi i dat'#$89's:';
        6 : R := 'Ordem da data:';
        7 : R := 'Datumordning:';
        8 : R := 'Dator'#$91'kkef'#$9B'lge:';
        9 : R := #$93#$FA#$95't'#$82#$CC#$8F#$87#$8F#$98':';
        10 : R := #$C8#$D5#$C6#$DA#$CB#$B3#$D0#$F2':';
        11 : R := #$B3#$AF#$C2#$A5' '#$BC#$F8#$BC#$AD':';
        12 : R := #$8F#$AE#$E0#$EF#$A4#$AE#$AA' '#$A4#$A0#$E2#$EB':';
        13 : R := ':'#$AF#$EA#$D1#$A8#$CA#$E4#$C7' '#$A9#$EA#$CA#$D1#$CA;
        14 : R := 'Ordinea datei:';
      End;
    250 :
      Case Lg Of
        1 : R := 'Othello';
        2 : R := 'Othello';
        3 : R := 'Othello';
        4 : R := 'Othello';
        5 : R := 'Othello';
        6 : R := 'Othello';
        7 : R := 'Othello';
        8 : R := 'Othello';
        9 : R := #$83#$8A#$83'o'#$81'['#$83'V';
        10 : R := #$BA#$DA#$B0#$D7#$C6#$E5;
        11 : R := #$B8#$AE#$B9#$F6#$BD#$C3;
        12 : R := #$8E#$E2#$A5#$AB#$AB#$AE;
        13 : R := #$E8#$E4#$EA#$CB#$E8#$C3;
        14 : R := 'Othello';
      End;
    251 :
      Case Lg Of
        1 : R := 'Migration Tool';
        2 : R := 'Migrationstool';
        3 : R := 'Herramienta de migraci'#$A2'n';
        4 : R := 'Strumento di migrazione';
        5 : R := 'Mjet migrimi';
        6 : R := 'Ferramenta de migra'#$87#$C6'o';
        7 : R := 'Migreringsverktyg';
        8 : R := 'Migreringsv'#$91'rkt'#$9B'j';
        9 : R := #$88#$DA#$8D's'#$83'c'#$81'['#$83#$8B;
        10 : R := #$C7#$A8#$D2#$C6#$B9#$A4#$BE#$DF;
        11 : R := #$B8#$B6#$C0#$CC#$B1#$D7#$B7#$B9#$C0#$CC#$BC#$C7' '#$B5#$B5#$B1#$B8;
        12 : R := #$91#$E0#$A5#$A4#$E1#$E2#$A2#$AE' '#$AC#$A8#$A3#$E0#$A0#$E6#$A8#$A8;
        13 : R := #$FB#$EA#$CD#$D1#$CA#$E4#$C7' '#$C9#$C7#$CF#$C3;
        14 : R := 'Utilitar de migrare';
      End;
    252 :
      Case Lg Of
        1 : R := 'AI Tools';
        2 : R := 'KI-Tools';
        3 : R := 'Herramientas IA';
        4 : R := 'Strumenti IA';
        5 : R := 'Mjete IA';
        6 : R := 'Ferramentas IA';
        7 : R := 'AI-verktyg';
        8 : R := 'AI-v'#$91'rkt'#$9B'jer';
        9 : R := 'AI '#$83'c'#$81'['#$83#$8B;
        10 : R := 'AI '#$B9#$A4#$BE#$DF;
        11 : R := 'AI '#$B5#$B5#$B1#$B8;
        12 : R := #$91#$E0#$A5#$A4#$E1#$E2#$A2#$A0' '#$88#$88;
        13 : R := #$F6#$D9#$A8#$E6#$D7#$D5#$9D#$C7' '#$C1#$A8#$E3#$D0#$E4#$C7' '#$AA#$C7#$E8
        + #$CF#$C3;
        14 : R := 'Unelte IA';
      End;
    253 :
      Case Lg Of
        1 : R := 'Network Tools';
        2 : R := 'Netzwerk-Tools';
        3 : R := 'Herramientas de red';
        4 : R := 'Strumenti di rete';
        5 : R := 'Mjete rrjeti';
        6 : R := 'Ferramentas de rede';
        7 : R := 'N'#$84'tverksverktyg';
        8 : R := 'Netv'#$91'rksv'#$91'rkt'#$9B'jer';
        9 : R := #$83'l'#$83'b'#$83'g'#$83#$8F#$81'['#$83'N'#$81'E'#$83'c'#$81'['#$83#$8B;
        10 : R := #$CD#$F8#$C2#$E7#$B9#$A4#$BE#$DF;
        11 : R := #$B3#$D7#$C6#$AE#$BF#$F6#$C5#$A9' '#$B5#$B5#$B1#$B8;
        12 : R := #$91#$A5#$E2#$A5#$A2#$EB#$A5' '#$E1#$E0#$A5#$A4#$E1#$E2#$A2#$A0;
        13 : R := #$C9#$E3#$C8#$D4#$E4#$C7' '#$AA#$C7#$E8#$CF#$C3;
        14 : R := 'Unelte de re'#$EE'ea';
      End;
    254 :
      Case Lg Of
        1 : R := 'Outlink';
        2 : R := 'Outlink';
        3 : R := 'Outlink';
        4 : R := 'Outlink';
        5 : R := 'Outlink';
        6 : R := 'Outlink';
        7 : R := 'Outlink';
        8 : R := 'Outlink';
        9 : R := 'Outlink';
        10 : R := 'Outlink';
        11 : R := 'Outlink';
        12 : R := 'Outlink';
        13 : R := 'Outlink';
        14 : R := 'Outlink';
      End;
    255 :
      Case Lg Of
        1 : R := 'Logged on as: User';
        2 : R := 'Angemeldet als: Benutzer';
        3 : R := 'Sesi'#$A2'n iniciada como: Usuario';
        4 : R := 'Connesso come: Utente';
        5 : R := 'Hapur si: P'#$89'rdorues';
        6 : R := 'Aberto como: Utilizador';
        7 : R := #$99'ppnad som: Anv'#$84'ndare';
        8 : R := #$8F'bnet som: Bruger';
        9 : R := #$83#$8D#$83'O'#$83'I'#$83#$93#$96#$BC': '#$83#$86#$81'['#$83'U'#$81'[';
        10 : R := #$B5#$C7#$C2#$BC#$C9#$ED#$B7#$DD': '#$D3#$C3#$BB#$A7;
        11 : R := #$B7#$CE#$B1#$D7#$BF#$C2' '#$B0#$E8#$C1#$A4': '#$BB#$E7#$BF#$EB#$C0#$DA;
        12 : R := #$82#$E5#$AE#$A4' '#$A2#$EB#$AF#$AE#$AB#$AD#$A5#$AD' '#$AA#$A0#$AA': '#$8F
        + #$AE#$AB#$EC#$A7#$AE#$A2#$A0#$E2#$A5#$AB#$EC;
        13 : R := #$EF#$CF#$CE#$CA#$D3#$E5#$E4#$C7' :'#$EF#$D3#$A8#$C8' '#$FB#$E8#$CE#$CF
        + #$E4#$C7' '#$FB#$CC#$D3#$E5;
        14 : R := 'Conectat ca: Utilizator';
      End;
    256 :
      Case Lg Of
        1 : R := 'Opening an object already open:';
        2 : R := #$99'ffnen eines bereits offenen Objekts:';
        3 : R := 'Al abrir un objeto ya abierto:';
        4 : R := 'Apertura di un oggetto gi'#$85' aperto:';
        5 : R := 'Hapja e objektit tashm'#$89' t'#$89' hapur:';
        6 : R := 'Abrir um objeto j'#$A0' aberto:';
        7 : R := #$99'ppna ett redan '#$94'ppet objekt:';
        8 : R := #$8F'bning af allerede '#$86'bent objekt:';
        9 : R := #$8A#$F9#$82#$C9#$8A'J'#$82#$A2#$82#$C4#$82#$A2#$82#$E9#$83'I'#$83'u'#$83
        + 'W'#$83'F'#$83'N'#$83'g'#$82#$F0#$8A'J'#$82#$AD#$82#$C6#$82#$AB':';
        10 : R := #$B4#$F2#$BF#$AA#$D2#$D1#$B4#$F2#$BF#$AA#$B5#$C4#$B6#$D4#$CF#$F3#$CA#$B1
        + ':';
        11 : R := #$C0#$CC#$B9#$CC' '#$BF#$AD#$B8#$B0' '#$B0#$B3#$C3#$BC#$B8#$A6' '#$BF#$AD
        + ' '#$B6#$A7':';
        12 : R := #$8E#$E2#$AA#$E0#$EB#$E2#$A8#$A5' '#$E3#$A6#$A5' '#$AE#$E2#$AA#$E0#$EB#$E2
        + #$AE#$A3#$AE' '#$AE#$A1#$EA#$A5#$AA#$E2#$A0':';
        13 : R := ':'#$FB#$EC#$E1#$E4#$A8#$C8' '#$AE#$E8#$CA#$E1#$E5' '#$F2#$C6#$A8#$E3' '#$AE
        + #$CA#$E1;
        14 : R := 'Deschiderea unui obiect deja deschis:';
      End;
    257 :
      Case Lg Of
        1 : R := 'Open in ~Explorer';
        2 : R := 'Im ~Explorer '#$94'ffnen';
        3 : R := 'Abrir en el ~Explorador';
        4 : R := 'Apri in ~Esploratore';
        5 : R := 'Hap n'#$89' ~Eksplorues';
        6 : R := 'Abrir no ~Explorador';
        7 : R := #$99'ppna i ~Utforskaren';
        8 : R := #$8F'bn i ~Stifinder';
        9 : R := #$83'G'#$83'N'#$83'X'#$83'v'#$83#$8D#$81'['#$83#$89#$81'['#$82#$C5#$8A'J'#$82
        + #$AD'(~E)';
        10 : R := #$D4#$DA#$D7#$CA#$D4#$B4#$B9#$DC#$C0#$ED#$C6#$F7#$D6#$D0#$B4#$F2#$BF#$AA
        + '(~E)';
        11 : R := #$C5#$BD#$BB#$F6#$B1#$E2#$BF#$A1#$BC#$AD' '#$BF#$AD#$B1#$E2'(~E)';
        12 : R := #$8E#$E2#$AA#$E0#$EB#$E2#$EC' '#$A2' ~'#$8F#$E0#$AE#$A2#$AE#$A4#$AD#$A8
        + #$AA#$A5;
        13 : R := '(~E)'#$BA#$D4#$E3#$CA#$D3#$E5#$E4#$C7' '#$F6#$E1' '#$AE#$CA#$E1;
        14 : R := 'Deschide '#$8C'n ~Explorator';
      End;
    258 :
      Case Lg Of
        1 : R := 'PMREXX';
        2 : R := 'PMREXX';
        3 : R := 'PMREXX';
        4 : R := 'PMREXX';
        5 : R := 'PMREXX';
        6 : R := 'PMREXX';
        7 : R := 'PMREXX';
        8 : R := 'PMREXX';
        9 : R := 'PMREXX';
        10 : R := 'PMREXX';
        11 : R := 'PMREXX';
        12 : R := 'PMREXX';
        13 : R := 'PMREXX';
        14 : R := 'PMREXX';
      End;
    259 :
      Case Lg Of
        1 : R := 'Paint';
        2 : R := 'Paint';
        3 : R := 'Paint';
        4 : R := 'Paint';
        5 : R := 'Paint';
        6 : R := 'Paint';
        7 : R := 'Paint';
        8 : R := 'Paint';
        9 : R := #$83'y'#$83'C'#$83#$93#$83'g';
        10 : R := #$BB#$AD#$CD#$BC;
        11 : R := #$B1#$D7#$B8#$B2#$C6#$C7;
        12 : R := 'Paint';
        13 : R := 'Paint';
        14 : R := 'Paint';
      End;
    260 :
      Case Lg Of
        1 : R := 'Default';
        2 : R := 'Standard';
        3 : R := 'Predeterminado';
        4 : R := 'Predefinito';
        5 : R := 'Parazgjedhje';
        6 : R := 'Predefini'#$87#$C6'o';
        7 : R := 'Standard';
        8 : R := 'Standard';
        9 : R := #$8A#$F9#$92#$E8#$92'l';
        10 : R := #$C4#$AC#$C8#$CF;
        11 : R := #$B1#$E2#$BA#$BB#$B0#$AA;
        12 : R := #$8F#$AE' '#$E3#$AC#$AE#$AB#$E7#$A0#$AD#$A8#$EE;
        13 : R := #$F6#$D6#$C7#$D1#$CA#$E1#$C7;
        14 : R := 'Implicit';
      End;
    261 :
      Case Lg Of
        1 : R := '~Alphabetical order';
        2 : R := '~Alphabetisch';
        3 : R := 'Por orden ~alfab'#$82'tico';
        4 : R := 'Ordine ~alfabetico';
        5 : R := 'Sipas rendit ~alfabetik';
        6 : R := 'Por ordem ~alfab'#$82'tica';
        7 : R := 'I ~alfabetisk ordning';
        8 : R := 'I ~alfabetisk r'#$91'kkef'#$9B'lge';
        9 : R := #$96#$BC#$91'O'#$8F#$87'(~A)';
        10 : R := #$B0#$B4#$D7#$D6#$C4#$B8#$CB#$B3#$D0#$F2'(~A)';
        11 : R := #$C0#$CC#$B8#$A7#$BC#$F8'(~A)';
        12 : R := #$8F#$AE' ~'#$A0#$AB#$E4#$A0#$A2#$A8#$E2#$E3;
        13 : R := '(~A)'#$A8#$EA#$CF#$CC#$C8#$C3;
        14 : R := 'Ordine ~alfabetic'#$C7;
      End;
    262 :
      Case Lg Of
        1 : R := 'By ~category';
        2 : R := 'Nach ~Kategorie';
        3 : R := 'Por ~categor'#$A1'a';
        4 : R := 'Per ~categoria';
        5 : R := 'Sipas ~kategoris'#$89;
        6 : R := 'Por ~categoria';
        7 : R := 'Efter ~kategori';
        8 : R := 'Efter ~kategori';
        9 : R := #$83'J'#$83'e'#$83'S'#$83#$8A#$81'['#$8F#$87'(~C)';
        10 : R := #$B0#$B4#$C0#$E0#$B1#$F0'(~C)';
        11 : R := #$B9#$FC#$C1#$D6#$BA#$B0'(~C)';
        12 : R := #$8F#$AE' ~'#$AA#$A0#$E2#$A5#$A3#$AE#$E0#$A8#$EF#$AC;
        13 : R := '(~C)'#$C9#$C6#$E1#$E4#$C7' '#$A9#$D3#$CD;
        14 : R := 'Dup'#$C7' ~categorie';
      End;
    263 :
      Case Lg Of
        1 : R := 'Disk Partitioning';
        2 : R := 'Festplattenpartitionierung';
        3 : R := 'Particionado de discos';
        4 : R := 'Partizionamento dischi';
        5 : R := 'Ndarja e disqeve';
        6 : R := 'Particionamento de discos';
        7 : R := 'Diskpartitionering';
        8 : R := 'Diskpartitionering';
        9 : R := #$83'f'#$83'B'#$83'X'#$83'N'#$82#$CC#$83'p'#$81'['#$83'e'#$83'B'#$83'V'#$83
        + #$87#$83#$93;
        10 : R := #$B4#$C5#$C5#$CC#$B7#$D6#$C7#$F8;
        11 : R := #$B5#$F0#$BD#$BA#$C5#$A9' '#$C6#$C4#$C6#$BC#$BC#$C7;
        12 : R := #$90#$A0#$A7#$A1#$A8#$A5#$AD#$A8#$A5' '#$A4#$A8#$E1#$AA#$AE#$A2;
        13 : R := #$BE#$C7#$D1#$E2#$99#$C7' '#$EF#$EA#$D3#$E2#$CA;
        14 : R := 'Parti'#$EE'ionare discuri';
      End;
    264 :
      Case Lg Of
        1 : R := 'No mouse.';
        2 : R := 'Keine Maus.';
        3 : R := 'Sin rat'#$A2'n.';
        4 : R := 'Nessun mouse.';
        5 : R := 'Pa mi.';
        6 : R := 'Sem rato.';
        7 : R := 'Ingen mus.';
        8 : R := 'Ingen mus.';
        9 : R := #$83'}'#$83'E'#$83'X'#$82#$AA#$82#$A0#$82#$E8#$82#$DC#$82#$B9#$82#$F1#$81
        + 'B';
        10 : R := #$C3#$BB#$D3#$D0#$CA#$F3#$B1#$EA#$A1#$A3;
        11 : R := #$B8#$B6#$BF#$EC#$BD#$BA#$B0#$A1' '#$BE#$F8#$BD#$C0#$B4#$CF#$B4#$D9'.';
        12 : R := #$8C#$EB#$E8#$EC' '#$AE#$E2#$E1#$E3#$E2#$E1#$E2#$A2#$E3#$A5#$E2'.';
        13 : R := '.'#$C9#$D1#$A5#$E1' '#$CF#$CC#$E8#$CA' '#$9D;
        14 : R := 'F'#$C7'r'#$C7' mouse.';
      End;
    265 :
      Case Lg Of
        1 : R := 'Pascal Developer';
        2 : R := 'Pascal Developer';
        3 : R := 'Pascal Developer';
        4 : R := 'Pascal Developer';
        5 : R := 'Pascal Developer';
        6 : R := 'Pascal Developer';
        7 : R := 'Pascal Developer';
        8 : R := 'Pascal Developer';
        9 : R := 'Pascal Developer';
        10 : R := 'Pascal Developer';
        11 : R := 'Pascal Developer';
        12 : R := 'Pascal Developer';
        13 : R := 'Pascal Developer';
        14 : R := 'Pascal Developer';
      End;
    266 :
      Case Lg Of
        1 : R := 'Pascal/4 Developer';
        2 : R := 'Pascal/4 Developer';
        3 : R := 'Pascal/4 Developer';
        4 : R := 'Pascal/4 Developer';
        5 : R := 'Pascal/4 Developer';
        6 : R := 'Pascal/4 Developer';
        7 : R := 'Pascal/4 Developer';
        8 : R := 'Pascal/4 Developer';
        9 : R := 'Pascal/4 Developer';
        10 : R := 'Pascal/4 Developer';
        11 : R := 'Pascal/4 Developer';
        12 : R := 'Pascal/4 Developer';
        13 : R := 'Pascal/4 Developer';
        14 : R := 'Pascal/4 Developer';
      End;
    267 :
      Case Lg Of
        1 : R := 'PascalFlow';
        2 : R := 'PascalFlow';
        3 : R := 'PascalFlow';
        4 : R := 'PascalFlow';
        5 : R := 'PascalFlow';
        6 : R := 'PascalFlow';
        7 : R := 'PascalFlow';
        8 : R := 'PascalFlow';
        9 : R := 'PascalFlow';
        10 : R := 'PascalFlow';
        11 : R := 'PascalFlow';
        12 : R := 'PascalFlow';
        13 : R := 'PascalFlow';
        14 : R := 'PascalFlow';
      End;
    268 :
      Case Lg Of
        1 : R := 'Patience';
        2 : R := 'Patience';
        3 : R := 'Paciencia';
        4 : R := 'Pazienza';
        5 : R := 'Pasiens';
        6 : R := 'Paci'#$88'ncia';
        7 : R := 'Patience';
        8 : R := 'Patience';
        9 : R := #$83'y'#$83'C'#$83'V'#$83'F'#$83#$93#$83'X';
        10 : R := #$C4#$CD#$D0#$C4#$D6#$BD#$C5#$C6;
        11 : R := #$C6#$E4#$C0#$CC#$BC#$C7#$BD#$BA;
        12 : R := #$8F#$A0#$E1#$EC#$EF#$AD#$E1;
        13 : R := #$D1#$C8#$D5#$E4#$C7;
        14 : R := 'Pasien'#$EE#$C7;
      End;
    269 :
      Case Lg Of
        1 : R := 'Country';
        2 : R := 'Land';
        3 : R := 'Pa'#$A1's';
        4 : R := 'Paese';
        5 : R := 'Vendi';
        6 : R := 'Pa'#$A1's';
        7 : R := 'Land';
        8 : R := 'Land';
        9 : R := #$8D#$91;
        10 : R := #$B9#$FA#$BC#$D2;
        11 : R := #$B1#$B9#$B0#$A1;
        12 : R := #$91#$E2#$E0#$A0#$AD#$A0;
        13 : R := #$CF#$E4#$C8#$E4#$C7;
        14 : R := #$DD'ar'#$C7;
      End;
    270 :
      Case Lg Of
        1 : R := 'Country: country codes and formats (COUNTRY= line in CONFIG.SYS). Time, Date, Numbers: formats used by Presentation Manager programs (OS2.INI, PM_National). Cancel: values when the notebook was opened; Default: country values.';
        2 : R := 'Land: Codes und Formate des Landes (Zeile COUNTRY= in CONFIG.SYS). Uhrzeit, Datum, Zahlen: Formate der Presentation-Manager-Programme (OS2.INI, PM_National). Abbrechen: Werte beim '#$99
        + 'ffnen; Standard: Werte des Landes.';
        3 : R := 'Pa'#$A1's: c'#$A2'digos y formatos del pa'#$A1's (l'#$A1'nea COUNTRY= de CONFIG.SYS). Hora, Fecha, N'#$A3
        + 'meros: formatos de los programas de Presentation Manager (OS2.INI, PM_National). Cancelar: valores al abrir; Predeterminado: valores del pa'#$A1
        + 's.';
        4 : R := 'Paese: codici e formati del paese (riga COUNTRY= di CONFIG.SYS). Ora, Data, Numeri: formati dei programmi di Presentation Manager (OS2.INI, PM_National). Annulla: valori all'#39
        + 'apertura; Predefinito: valori del paese.';
        5 : R := 'Vendi: kodet dhe formatet e vendit (rreshti COUNTRY= i CONFIG.SYS). Ora, Data, Numrat: formatet e programeve t'#$89
        + ' Presentation Manager (OS2.INI, PM_National). Anulo: vlerat n'#$89' hapje; Parazgjedhje: vlerat e vendit.';
        6 : R := 'Pa'#$A1's: c'#$A2'digos e formatos do pa'#$A1's (linha COUNTRY= do CONFIG.SYS). Hora, Data, N'#$A3
        + 'meros: formatos usados pelos programas do Presentation Manager (OS2.INI, PM_National). Cancelar: valores ao abrir; Predefini'#$87
        + #$C6'o: valores do pa'#$A1's.';
        7 : R := 'Land: landets koder och format (raden COUNTRY= i CONFIG.SYS). Tid, Datum, Tal: format som anv'#$84
        + 'nds av Presentation Manager-program (OS2.INI, PM_National). Avbryt: v'#$84
        + 'rden vid '#$94'ppning; Standard: landets v'#$84'rden.';
        8 : R := 'Land: landets koder og formater (linjen COUNTRY= i CONFIG.SYS). Klokkesl'#$91
        + 't, Dato, Tal: formater brugt af Presentation Manager-programmer (OS2.INI, PM_National). Annuller: v'#$91
        + 'rdier ved '#$86'bning; Standard: landets v'#$91'rdier.';
        9 : R := #$8D#$91': '#$8D#$91#$82#$CC#$83'R'#$81'['#$83'h'#$82#$C6#$8C'`'#$8E#$AE
        + ' (CONFIG.SYS '#$82#$CC' COUNTRY= '#$8D's)'#$81'B'#$8E#$9E#$8D#$8F#$81'A'#$93
        + #$FA#$95't'#$81'A'#$90#$94#$92'l: Presentation Manager '#$82#$CC#$83'v'#$83
        + #$8D#$83'O'#$83#$89#$83#$80#$82#$CC#$8C'`'#$8E#$AE' (OS2.INI'#$81'APM_National)'#$81
        + 'B'#$83'L'#$83#$83#$83#$93#$83'Z'#$83#$8B': '#$83'm'#$81'['#$83'g'#$82#$F0
        + #$8A'J'#$82#$A2#$82#$BD#$8E#$9E#$82#$CC#$92'l'#$81'B'#$8A#$F9#$92#$E8#$92
        + 'l: '#$8D#$91#$82#$CC#$92'l'#$81'B';
        10 : R := #$B9#$FA#$BC#$D2': '#$B9#$FA#$BC#$D2#$B4#$FA#$C2#$EB#$BA#$CD#$B8#$F1#$CA
        + #$BD' (CONFIG.SYS '#$B5#$C4' COUNTRY= '#$D0#$D0')'#$A1#$A3#$CA#$B1#$BC#$E4
        + #$A1#$A2#$C8#$D5#$C6#$DA#$A1#$A2#$CA#$FD#$D7#$D6': Presentation Manager '#$B3
        + #$CC#$D0#$F2#$CA#$B9#$D3#$C3#$B5#$C4#$B8#$F1#$CA#$BD' (OS2.INI'#$A1#$A2
        + 'PM_National)'#$A1#$A3#$C8#$A1#$CF#$FB': '#$B4#$F2#$BF#$AA#$B1#$CA#$BC#$C7
        + #$B1#$BE#$CA#$B1#$B5#$C4#$D6#$B5#$A3#$BB#$C4#$AC#$C8#$CF': '#$B9#$FA#$BC
        + #$D2#$B5#$C4#$D6#$B5#$A1#$A3;
        11 : R := #$B1#$B9#$B0#$A1': '#$B1#$B9#$B0#$A1' '#$C4#$DA#$B5#$E5#$BF#$CD' '#$C7#$FC
        + #$BD#$C4'(CONFIG.SYS'#$C0#$C7' COUNTRY= '#$C1#$D9'). '#$BD#$C3#$B0#$A3', '#$B3
        + #$AF#$C2#$A5', '#$BC#$FD#$C0#$DA': Presentation Manager '#$C7#$C1#$B7#$CE
        + #$B1#$D7#$B7#$A5#$C0#$C7' '#$C7#$FC#$BD#$C4'(OS2.INI, PM_National). '#$C3
        + #$EB#$BC#$D2': '#$B3#$EB#$C6#$AE#$BA#$CF#$C0#$BB' '#$BF#$AD' '#$B6#$A7#$C0
        + #$C7' '#$B0#$AA', '#$B1#$E2#$BA#$BB#$B0#$AA': '#$B1#$B9#$B0#$A1#$C0#$C7
        + ' '#$B0#$AA'.';
        12 : R := #$91#$E2#$E0#$A0#$AD#$A0': '#$AA#$AE#$A4#$EB' '#$A8' '#$E4#$AE#$E0#$AC#$A0
        + #$E2#$EB' '#$E1#$E2#$E0#$A0#$AD#$EB' ('#$E1#$E2#$E0#$AE#$AA#$A0' COUNTRY= '#$A2
        + ' CONFIG.SYS). '#$82#$E0#$A5#$AC#$EF', '#$84#$A0#$E2#$A0', '#$97#$A8#$E1
        + #$AB#$A0': '#$E4#$AE#$E0#$AC#$A0#$E2#$EB' '#$AF#$E0#$AE#$A3#$E0#$A0#$AC
        + #$AC' Presentation Manager (OS2.INI, PM_National). '#$8E#$E2#$AC#$A5#$AD
        + #$A0': '#$A7#$AD#$A0#$E7#$A5#$AD#$A8#$EF' '#$AF#$E0#$A8' '#$AE#$E2#$AA#$E0
        + #$EB#$E2#$A8#$A8' '#$A1#$AB#$AE#$AA#$AD#$AE#$E2#$A0'; '#$8F#$AE' '#$E3#$AC
        + #$AE#$AB#$E7#$A0#$AD#$A8#$EE': '#$A7#$AD#$A0#$E7#$A5#$AD#$A8#$EF' '#$E1
        + #$E2#$E0#$A0#$AD#$EB'.';
        13 : R := '.'#$CF#$E4#$C8#$E4#$C7' '#$EF#$EA#$E2' :'#$F6#$D6#$C7#$D1#$CA#$E1#$C7' '#$AC
        + #$D1#$CA#$E1#$CF#$E4#$C7' '#$AE#$CA#$E1' '#$CF#$E6#$D9' '#$EF#$EA#$E2#$E4
        + #$C7' :'#$C1#$A8#$F7#$E4#$C7' .(PM_National '#$AC'Presentation Manager (OS2.INI '#$AD
        + #$E5#$C7#$D1#$C8' '#$AA#$A8#$E2#$EA#$D3#$E6#$CA' :'#$EF#$A8#$E2#$D1#$99
        + #$C7#$E8' '#$AF#$EA#$D1#$A8#$CA#$E4#$C7#$E8' '#$AA#$E2#$E8#$E4#$C7' .(CONFIG.SYS '#$F6
        + #$E1' =COUNTRY '#$D1#$D7#$D3#$E4#$C7') '#$F3#$CA#$A8#$E2#$EA#$D3#$E6#$CA
        + #$E8' '#$CF#$E4#$C8#$E4#$C7' '#$D2#$E8#$E5#$D1' :'#$CF#$E4#$C8#$E4#$C7;
        14 : R := #$DD'ar'#$C7': codurile '#$AD'i formatele '#$EE#$C7'rii (linia COUNTRY= din CONFIG.SYS). Or'#$C7
        + ', Dat'#$C7', Numere: formate folosite de programele Presentation Manager (OS2.INI, PM_National). Anulare: valorile de la deschiderea carnetului; Implicit: valorile '#$EE
        + #$C7'rii.';
      End;
    271 :
      Case Lg Of
        1 : R := 'Netherlands';
        2 : R := 'Niederlande';
        3 : R := 'Pa'#$A1'ses Bajos';
        4 : R := 'Paesi Bassi';
        5 : R := 'Holanda';
        6 : R := 'Pa'#$A1'ses Baixos';
        7 : R := 'Nederl'#$84'nderna';
        8 : R := 'Nederlandene';
        9 : R := #$83'I'#$83#$89#$83#$93#$83'_';
        10 : R := #$BA#$C9#$C0#$BC;
        11 : R := #$B3#$D7#$B4#$FA#$B6#$F5#$B5#$E5;
        12 : R := #$8D#$A8#$A4#$A5#$E0#$AB#$A0#$AD#$A4#$EB;
        13 : R := #$C7#$CF#$E6#$E4#$E8#$E7;
        14 : R := #$DD#$C7'rile de Jos';
      End;
    272 :
      Case Lg Of
        1 : R := 'PhotoEditor';
        2 : R := 'PhotoEditor';
        3 : R := 'PhotoEditor';
        4 : R := 'PhotoEditor';
        5 : R := 'PhotoEditor';
        6 : R := 'PhotoEditor';
        7 : R := 'PhotoEditor';
        8 : R := 'PhotoEditor';
        9 : R := 'PhotoEditor';
        10 : R := 'PhotoEditor';
        11 : R := 'PhotoEditor';
        12 : R := 'PhotoEditor';
        13 : R := 'PhotoEditor';
        14 : R := 'PhotoEditor';
      End;
    273 :
      Case Lg Of
        1 : R := 'Comet cursor (pointer trail)';
        2 : R := 'Kometenzeiger (Zeigerspur)';
        3 : R := 'Puntero cometa (rastro del puntero)';
        4 : R := 'Puntatore cometa (scia del puntatore)';
        5 : R := 'Tregues komet'#$89' (gjurma e treguesit)';
        6 : R := 'Ponteiro cometa (rasto do ponteiro)';
        7 : R := 'Kometpekare (pekarsp'#$86'r)';
        8 : R := 'Kometmark'#$9B'r (mark'#$9B'rspor)';
        9 : R := #$9C'a'#$90#$AF#$83'|'#$83'C'#$83#$93#$83'^'#$81'[ ('#$83'|'#$83'C'#$83
        + #$93#$83'^'#$81'['#$82#$CC#$8B'O'#$90#$D5')';
        10 : R := #$E5#$E7#$D0#$C7#$D6#$B8#$D5#$EB' ('#$D6#$B8#$D5#$EB#$B9#$EC#$BC#$A3')';
        11 : R := #$C7#$FD#$BC#$BA' '#$C6#$F7#$C0#$CE#$C5#$CD'('#$C6#$F7#$C0#$CE#$C5#$CD' '#$C0
        + #$DA#$C3#$EB')';
        12 : R := #$93#$AA#$A0#$A7#$A0#$E2#$A5#$AB#$EC'-'#$AA#$AE#$AC#$A5#$E2#$A0' ('#$E1
        + #$AB#$A5#$A4' '#$E3#$AA#$A0#$A7#$A0#$E2#$A5#$AB#$EF')';
        13 : R := '('#$D1#$D4#$C4#$E5#$E4#$C7' '#$D1#$CB#$C3') '#$A9#$E6#$D0#$E5#$E4#$C7' '#$D1
        + #$D4#$C4#$E5;
        14 : R := 'Indicator comet'#$C7' (urma indicatorului)';
      End;
    274 :
      Case Lg Of
        1 : R := 'Pointers';
        2 : R := 'Zeiger';
        3 : R := 'Punteros';
        4 : R := 'Puntatori';
        5 : R := 'Treguesit';
        6 : R := 'Ponteiros';
        7 : R := 'Pekare';
        8 : R := 'Mark'#$9B'rer';
        9 : R := #$83'|'#$83'C'#$83#$93#$83'^'#$81'[';
        10 : R := #$D6#$B8#$D5#$EB;
        11 : R := #$C6#$F7#$C0#$CE#$C5#$CD;
        12 : R := #$93#$AA#$A0#$A7#$A0#$E2#$A5#$AB#$A8;
        13 : R := #$AA#$C7#$D1#$D4#$C4#$E5#$E4#$C7;
        14 : R := 'Indicatori';
      End;
    275 :
      Case Lg Of
        1 : R := 'Poker';
        2 : R := 'Poker';
        3 : R := 'P'#$A2'quer';
        4 : R := 'Poker';
        5 : R := 'Poker';
        6 : R := 'P'#$A2'quer';
        7 : R := 'Poker';
        8 : R := 'Poker';
        9 : R := #$83'|'#$81'['#$83'J'#$81'[';
        10 : R := #$C6#$CB#$BF#$CB;
        11 : R := #$C6#$F7#$C4#$BF;
        12 : R := #$8F#$AE#$AA#$A5#$E0;
        13 : R := #$D1#$E3#$E8#$C8#$E4#$C7;
        14 : R := 'Poker';
      End;
    276 :
      Case Lg Of
        1 : R := 'Portugal';
        2 : R := 'Portugal';
        3 : R := 'Portugal';
        4 : R := 'Portogallo';
        5 : R := 'Portugalia';
        6 : R := 'Portugal';
        7 : R := 'Portugal';
        8 : R := 'Portugal';
        9 : R := #$83'|'#$83#$8B#$83'g'#$83'K'#$83#$8B;
        10 : R := #$C6#$CF#$CC#$D1#$D1#$C0;
        11 : R := #$C6#$F7#$B8#$A3#$C5#$F5#$B0#$A5;
        12 : R := #$8F#$AE#$E0#$E2#$E3#$A3#$A0#$AB#$A8#$EF;
        13 : R := #$FB#$A8#$F7#$CA#$D1#$C8#$E4#$C7;
        14 : R := 'Portugalia';
      End;
    277 :
      Case Lg Of
        1 : R := 'Symbol position:';
        2 : R := 'Symbolposition:';
        3 : R := 'Posici'#$A2'n del s'#$A1'mbolo:';
        4 : R := 'Posizione del simbolo:';
        5 : R := 'Pozicioni i simbolit:';
        6 : R := 'Posi'#$87#$C6'o do s'#$A1'mbolo:';
        7 : R := 'Symbolens placering:';
        8 : R := 'Symbolets placering:';
        9 : R := #$8B'L'#$8D#$86#$82#$CC#$88#$CA#$92'u:';
        10 : R := #$B7#$FB#$BA#$C5#$CE#$BB#$D6#$C3':';
        11 : R := #$B1#$E2#$C8#$A3' '#$C0#$A7#$C4#$A1':';
        12 : R := #$8F#$AE#$AB#$AE#$A6#$A5#$AD#$A8#$A5' '#$E1#$A8#$AC#$A2#$AE#$AB#$A0':';
        13 : R := ':'#$D2#$E5#$D1#$E4#$C7' '#$C5#$D6#$E8#$E5;
        14 : R := 'Pozi'#$EE'ia simbolului:';
      End;
    278 :
      Case Lg Of
        1 : R := 'PresentPoint';
        2 : R := 'PresentPoint';
        3 : R := 'PresentPoint';
        4 : R := 'PresentPoint';
        5 : R := 'PresentPoint';
        6 : R := 'PresentPoint';
        7 : R := 'PresentPoint';
        8 : R := 'PresentPoint';
        9 : R := 'PresentPoint';
        10 : R := 'PresentPoint';
        11 : R := 'PresentPoint';
        12 : R := 'PresentPoint';
        13 : R := 'PresentPoint';
        14 : R := 'PresentPoint';
      End;
    279 :
      Case Lg Of
        1 : R := 'Productivity';
        2 : R := 'Produktivit'#$84't';
        3 : R := 'Productividad';
        4 : R := 'Produttivit'#$85;
        5 : R := 'Produktiviteti';
        6 : R := 'Produtividade';
        7 : R := 'Produktivitet';
        8 : R := 'Produktivitet';
        9 : R := #$90#$B6#$8E'Y'#$90#$AB;
        10 : R := #$B0#$EC#$B9#$AB;
        11 : R := #$BB#$FD#$BB#$EA#$BC#$BA;
        12 : R := #$8F#$E0#$AE#$A4#$E3#$AA#$E2#$A8#$A2#$AD#$AE#$E1#$E2#$EC;
        13 : R := #$C9#$EA#$CC#$A8#$CA#$E6#$9D#$C7;
        14 : R := 'Productivitate';
      End;
    280 :
      Case Lg Of
        1 : R := 'Properties';
        2 : R := 'Eigenschaften';
        3 : R := 'Propiedades';
        4 : R := 'Propriet'#$85;
        5 : R := 'Vetit'#$89;
        6 : R := 'Propriedades';
        7 : R := 'Egenskaper';
        8 : R := 'Egenskaber';
        9 : R := #$83'v'#$83#$8D#$83'p'#$83'e'#$83'B';
        10 : R := #$CA#$F4#$D0#$D4;
        11 : R := #$BC#$D3#$BC#$BA;
        12 : R := #$91#$A2#$AE#$A9#$E1#$E2#$A2#$A0;
        13 : R := #$BE#$C6#$A8#$D5#$CE;
        14 : R := 'Propriet'#$C7#$EE'i';
      End;
    281 :
      Case Lg Of
        1 : R := 'Four in a Row';
        2 : R := 'Vier gewinnt';
        3 : R := 'Cuatro en raya';
        4 : R := 'Forza 4';
        5 : R := 'Kat'#$89'r n'#$89' rresht';
        6 : R := 'Quatro em linha';
        7 : R := 'Fyra i rad';
        8 : R := 'Fire p'#$86' stribe';
        9 : R := #$8E'l'#$96#$DA#$95#$C0#$82#$D7;
        10 : R := #$CB#$C4#$D7#$D3#$C6#$E5;
        11 : R := #$BB#$E7#$B8#$F1' '#$B0#$D4#$C0#$D3;
        12 : R := #$97#$A5#$E2#$EB#$E0#$A5' '#$A2' '#$E0#$EF#$A4;
        13 : R := #$BA#$D5' '#$F6#$E1' '#$C9#$EC#$C8#$D1#$C3;
        14 : R := 'Patru '#$8C'n linie';
      End;
    282 :
      Case Lg Of
        1 : R := 'Python 3';
        2 : R := 'Python 3';
        3 : R := 'Python 3';
        4 : R := 'Python 3';
        5 : R := 'Python 3';
        6 : R := 'Python 3';
        7 : R := 'Python 3';
        8 : R := 'Python 3';
        9 : R := 'Python 3';
        10 : R := 'Python 3';
        11 : R := 'Python 3';
        12 : R := 'Python 3';
        13 : R := 'Python 3';
        14 : R := 'Python 3';
      End;
    283 :
      Case Lg Of
        1 : R := 'When an object with the same name exists:';
        2 : R := 'Wenn ein gleichnamiges Objekt existiert:';
        3 : R := 'Si ya existe un objeto del mismo nombre:';
        4 : R := 'Se esiste gi'#$85' un oggetto con lo stesso nome:';
        5 : R := 'Kur ekziston nj'#$89' objekt me t'#$89' nj'#$89'jtin em'#$89'r:';
        6 : R := 'Quando j'#$A0' existe um objeto com o mesmo nome:';
        7 : R := 'N'#$84'r ett objekt med samma namn redan finns:';
        8 : R := 'N'#$86'r et objekt med samme navn findes i forvejen:';
        9 : R := #$93#$AF#$82#$B6#$96#$BC#$91'O'#$82#$CC#$83'I'#$83'u'#$83'W'#$83'F'#$83
        + 'N'#$83'g'#$82#$AA#$8A#$F9#$82#$C9#$82#$A0#$82#$E9#$8F#$EA#$8D#$87':';
        10 : R := #$D2#$D1#$B4#$E6#$D4#$DA#$CD#$AC#$C3#$FB#$B6#$D4#$CF#$F3#$CA#$B1':';
        11 : R := #$B0#$B0#$C0#$BA' '#$C0#$CC#$B8#$A7#$C0#$C7' '#$B0#$B3#$C3#$BC#$B0#$A1' '#$C0
        + #$CC#$B9#$CC' '#$C0#$D6#$C0#$BB' '#$B6#$A7':';
        12 : R := #$85#$E1#$AB#$A8' '#$AE#$A1#$EA#$A5#$AA#$E2' '#$E1' '#$E2#$A0#$AA#$A8#$AC
        + ' '#$A8#$AC#$A5#$AD#$A5#$AC' '#$E3#$A6#$A5' '#$A5#$E1#$E2#$EC':';
        13 : R := ':'#$EF#$D3#$9D#$C7' '#$BC#$E1#$E6#$C8' '#$F2#$C6#$A8#$E3' '#$CF#$E8#$CC
        + #$E8' '#$CF#$E6#$D9;
        14 : R := 'C'#$83'nd exist'#$C7' deja un obiect cu acela'#$AD'i nume:';
      End;
    284 :
      Case Lg Of
        1 : R := 'Bowling';
        2 : R := 'Kegeln';
        3 : R := 'Bolos';
        4 : R := 'Birilli';
        5 : R := 'Birilat';
        6 : R := 'Bowling';
        7 : R := 'Bowling';
        8 : R := 'Bowling';
        9 : R := #$83'{'#$83'E'#$83#$8A#$83#$93#$83'O';
        10 : R := #$B1#$A3#$C1#$E4#$C7#$F2;
        11 : R := #$BA#$BC#$B8#$B5;
        12 : R := #$8A#$A5#$A3#$AB#$A8;
        13 : R := #$AD#$E6#$EA#$E4#$E8#$C8#$E4#$C7;
        14 : R := 'Popice';
      End;
    285 :
      Case Lg Of
        1 : R := 'Fast';
        2 : R := 'Schnell';
        3 : R := 'R'#$A0'pido';
        4 : R := 'Veloce';
        5 : R := 'Shpejt';
        6 : R := 'R'#$A0'pido';
        7 : R := 'Snabb';
        8 : R := 'Hurtig';
        9 : R := #$91#$AC#$82#$A2;
        10 : R := #$BF#$EC;
        11 : R := #$BA#$FC#$B8#$A3#$B0#$D4;
        12 : R := #$81#$EB#$E1#$E2#$E0#$AE;
        13 : R := #$C5#$EA#$D1#$D3;
        14 : R := 'Rapid';
      End;
    286 :
      Case Lg Of
        1 : R := 'Command Reference';
        2 : R := 'Befehlsreferenz';
        3 : R := 'Referencia de comandos';
        4 : R := 'Guida ai comandi';
        5 : R := 'Referenca e komandave';
        6 : R := 'Refer'#$88'ncia de comandos';
        7 : R := 'Kommandoreferens';
        8 : R := 'Kommandoreference';
        9 : R := #$83'R'#$83'}'#$83#$93#$83'h'#$81'E'#$83#$8A#$83't'#$83'@'#$83#$8C#$83#$93
        + #$83'X';
        10 : R := #$C3#$FC#$C1#$EE#$B2#$CE#$BF#$BC;
        11 : R := #$B8#$ED#$B7#$C9' '#$C2#$FC#$C1#$B6;
        12 : R := #$91#$AF#$E0#$A0#$A2#$AE#$E7#$AD#$A8#$AA' '#$AA#$AE#$AC#$A0#$AD#$A4;
        13 : R := #$D1#$E5#$C7#$E8#$99#$C7' '#$C5#$CC#$D1#$E5;
        14 : R := 'Referin'#$EE'a comenzilor';
      End;
    287 :
      Case Lg Of
        1 : R := 'Rename';
        2 : R := 'Umbenennen';
        3 : R := 'Cambiar nombre';
        4 : R := 'Rinomina';
        5 : R := 'Riem'#$89'rto';
        6 : R := 'Mudar o nome';
        7 : R := 'Byt namn';
        8 : R := 'Omd'#$9B'b';
        9 : R := #$96#$BC#$91'O'#$82#$CC#$95#$CF#$8D'X';
        10 : R := #$D6#$D8#$C3#$FC#$C3#$FB;
        11 : R := #$C0#$CC#$B8#$A7' '#$B9#$D9#$B2#$D9#$B1#$E2;
        12 : R := #$8F#$A5#$E0#$A5#$A8#$AC#$A5#$AD#$AE#$A2#$A0#$E2#$EC;
        13 : R := #$C9#$EA#$E5#$D3#$CA' '#$C9#$CF#$A8#$D9#$C7;
        14 : R := 'Redenumire';
      End;
    288 :
      Case Lg Of
        1 : R := 'Screen resolution:';
        2 : R := 'Bildschirmaufl'#$94'sung:';
        3 : R := 'Resoluci'#$A2'n de pantalla:';
        4 : R := 'Risoluzione dello schermo:';
        5 : R := 'Rezolucioni i ekranit:';
        6 : R := 'Resolu'#$87#$C6'o do ecr'#$C6':';
        7 : R := 'Sk'#$84'rmuppl'#$94'sning:';
        8 : R := 'Sk'#$91'rmopl'#$9B'sning:';
        9 : R := #$89#$E6#$96#$CA#$82#$CC#$89#$F0#$91#$9C#$93'x:';
        10 : R := #$C6#$C1#$C4#$BB#$B7#$D6#$B1#$E6#$C2#$CA':';
        11 : R := #$C8#$AD#$B8#$E9' '#$C7#$D8#$BB#$F3#$B5#$B5':';
        12 : R := #$90#$A0#$A7#$E0#$A5#$E8#$A5#$AD#$A8#$A5' '#$ED#$AA#$E0#$A0#$AD#$A0':';
        13 : R := ':'#$C9#$D4#$A8#$D4#$E4#$C7' '#$C9#$E2#$CF;
        14 : R := 'Rezolu'#$EE'ia ecranului:';
      End;
    289 :
      Case Lg Of
        1 : R := 'Success';
        2 : R := 'Erfolg';
        3 : R := 'Correcto';
        4 : R := 'Riuscito';
        5 : R := 'Me sukses';
        6 : R := 'Conseguido';
        7 : R := 'Lyckades';
        8 : R := 'Lykkedes';
        9 : R := #$90#$AC#$8C#$F7;
        10 : R := #$B3#$C9#$B9#$A6;
        11 : R := #$BC#$BA#$B0#$F8;
        12 : R := #$93#$E1#$AF#$A5#$E8#$AD#$AE;
        13 : R := #$AE#$CC#$E6;
        14 : R := 'Reu'#$AD'it';
      End;
    290 :
      Case Lg Of
        1 : R := 'Red';
        2 : R := 'Rot';
        3 : R := 'Rojo';
        4 : R := 'Rosso';
        5 : R := 'E kuqe';
        6 : R := 'Vermelho';
        7 : R := 'R'#$94'd';
        8 : R := 'R'#$9B'd';
        9 : R := #$90#$D4;
        10 : R := #$BA#$EC#$C9#$AB;
        11 : R := #$BB#$A1#$B0#$AD;
        12 : R := #$8A#$E0#$A0#$E1#$AD#$EB#$A9;
        13 : R := #$D1#$E5#$CD#$C3;
        14 : R := 'Ro'#$AD'u';
      End;
    291 :
      Case Lg Of
        1 : R := 'Dark Red';
        2 : R := 'Dunkelrot';
        3 : R := 'Rojo oscuro';
        4 : R := 'Rosso scuro';
        5 : R := 'E kuqe e err'#$89't';
        6 : R := 'Vermelho escuro';
        7 : R := 'M'#$94'rkr'#$94'd';
        8 : R := 'M'#$9B'rker'#$9B'd';
        9 : R := #$94'Z'#$82#$A2#$90#$D4;
        10 : R := #$C9#$EE#$BA#$EC#$C9#$AB;
        11 : R := #$C1#$F8#$C7#$D1' '#$BB#$A1#$B0#$AD;
        12 : R := #$92#$A5#$AC#$AD#$AE'-'#$AA#$E0#$A0#$E1#$AD#$EB#$A9;
        13 : R := #$F2#$E3#$C7#$CF' '#$D1#$E5#$CD#$C3;
        14 : R := 'Ro'#$AD'u '#$8C'nchis';
      End;
    292 :
      Case Lg Of
        1 : R := 'Roulette';
        2 : R := 'Roulette';
        3 : R := 'Ruleta';
        4 : R := 'Roulette';
        5 : R := 'Ruleta';
        6 : R := 'Roleta';
        7 : R := 'Roulette';
        8 : R := 'Roulette';
        9 : R := #$83#$8B#$81'['#$83#$8C#$83'b'#$83'g';
        10 : R := #$C2#$D6#$C5#$CC;
        11 : R := #$B7#$EA#$B7#$BF;
        12 : R := #$90#$E3#$AB#$A5#$E2#$AA#$A0;
        13 : R := #$AA#$EA#$E4#$E8#$D1#$E4#$C7;
        14 : R := 'Rulet'#$C7;
      End;
    293 :
      Case Lg Of
        1 : R := 'United Kingdom';
        2 : R := 'Gro'#$E1'britannien';
        3 : R := 'Reino Unido';
        4 : R := 'Regno Unito';
        5 : R := 'Mbret'#$89'ria e Bashkuar';
        6 : R := 'Reino Unido';
        7 : R := 'Storbritannien';
        8 : R := 'Storbritannien';
        9 : R := #$83'C'#$83'M'#$83#$8A#$83'X';
        10 : R := #$D3#$A2#$B9#$FA;
        11 : R := #$BF#$B5#$B1#$B9;
        12 : R := #$82#$A5#$AB#$A8#$AA#$AE#$A1#$E0#$A8#$E2#$A0#$AD#$A8#$EF;
        13 : R := #$C9#$CF#$CD#$CA#$E5#$E4#$C7' '#$C9#$E3#$E4#$E5#$E5#$E4#$C7;
        14 : R := 'Regatul Unit';
      End;
    294 :
      Case Lg Of
        1 : R := 'Auto Summary (Sumy)';
        2 : R := 'Auto-Zusammenfassung (Sumy)';
        3 : R := 'Resumen autom'#$A0'tico (Sumy)';
        4 : R := 'Riassunto automatico (Sumy)';
        5 : R := 'P'#$89'rmbledhje automatike (Sumy)';
        6 : R := 'Resumo autom'#$A0'tico (Sumy)';
        7 : R := 'Automatisk sammanfattning (Sumy)';
        8 : R := 'Automatisk resum'#$82' (Sumy)';
        9 : R := #$8E#$A9#$93#$AE#$97'v'#$96#$F1' (Sumy)';
        10 : R := #$D7#$D4#$B6#$AF#$D5#$AA#$D2#$AA' (Sumy)';
        11 : R := #$C0#$DA#$B5#$BF' '#$BF#$E4#$BE#$E0' (Sumy)';
        12 : R := #$80#$A2#$E2#$AE#$E0#$A5#$E4#$A5#$E0#$A0#$E2' (Sumy)';
        13 : R := '(Sumy) '#$F6#$E4#$C2' '#$BE#$EA#$CE#$E4#$CA;
        14 : R := 'Rezumat automat (Sumy)';
      End;
    295 :
      Case Lg Of
        1 : R := 'SQL Developer';
        2 : R := 'SQL Developer';
        3 : R := 'SQL Developer';
        4 : R := 'SQL Developer';
        5 : R := 'SQL Developer';
        6 : R := 'SQL Developer';
        7 : R := 'SQL Developer';
        8 : R := 'SQL Developer';
        9 : R := 'SQL Developer';
        10 : R := 'SQL Developer';
        11 : R := 'SQL Developer';
        12 : R := 'SQL Developer';
        13 : R := 'SQL Developer';
        14 : R := 'SQL Developer';
      End;
    296 :
      Case Lg Of
        1 : R := 'Sample Accounting';
        2 : R := 'Sample Accounting';
        3 : R := 'Sample Accounting';
        4 : R := 'Sample Accounting';
        5 : R := 'Sample Accounting';
        6 : R := 'Sample Accounting';
        7 : R := 'Sample Accounting';
        8 : R := 'Sample Accounting';
        9 : R := 'Sample Accounting';
        10 : R := 'Sample Accounting';
        11 : R := 'Sample Accounting';
        12 : R := 'Sample Accounting';
        13 : R := 'Sample Accounting';
        14 : R := 'Sample Accounting';
      End;
    297 :
      Case Lg Of
        1 : R := 'ScanDisk';
        2 : R := 'ScanDisk';
        3 : R := 'ScanDisk';
        4 : R := 'ScanDisk';
        5 : R := 'ScanDisk';
        6 : R := 'ScanDisk';
        7 : R := 'ScanDisk';
        8 : R := 'ScanDisk';
        9 : R := 'ScanDisk';
        10 : R := 'ScanDisk';
        11 : R := 'ScanDisk';
        12 : R := 'ScanDisk';
        13 : R := 'ScanDisk';
        14 : R := 'ScanDisk';
      End;
    298 :
      Case Lg Of
        1 : R := 'Science';
        2 : R := 'Wissenschaft';
        3 : R := 'Ciencia';
        4 : R := 'Scienza';
        5 : R := 'Shkenca';
        6 : R := 'Ci'#$88'ncia';
        7 : R := 'Vetenskap';
        8 : R := 'Videnskab';
        9 : R := #$89#$C8#$8A'w';
        10 : R := #$BF#$C6#$D1#$A7;
        11 : R := #$B0#$FA#$C7#$D0;
        12 : R := #$8D#$A0#$E3#$AA#$A0;
        13 : R := #$EF#$E8#$E4#$EC#$E4#$C7;
        14 : R := #$B8'tiin'#$EE#$C7;
      End;
    299 :
      Case Lg Of
        1 : R := 'Separator:';
        2 : R := 'Trennzeichen:';
        3 : R := 'Separador:';
        4 : R := 'Separatore:';
        5 : R := 'Ndar'#$89'si:';
        6 : R := 'Separador:';
        7 : R := 'Avgr'#$84'nsare:';
        8 : R := 'Separator:';
        9 : R := #$8B#$E6#$90#$D8#$82#$E8#$8B'L'#$8D#$86':';
        10 : R := #$B7#$D6#$B8#$F4#$B7#$FB':';
        11 : R := #$B1#$B8#$BA#$D0' '#$B1#$E2#$C8#$A3':';
        12 : R := #$90#$A0#$A7#$A4#$A5#$AB#$A8#$E2#$A5#$AB#$EC':';
        13 : R := ':'#$FB#$D5#$A8#$E1#$E4#$C7;
        14 : R := 'Separator:';
      End;
    300 :
      Case Lg Of
        1 : R := 'List separator:';
        2 : R := 'Listentrennzeichen:';
        3 : R := 'Separador de lista:';
        4 : R := 'Separatore di elenco:';
        5 : R := 'Ndar'#$89'si i list'#$89's:';
        6 : R := 'Separador de listas:';
        7 : R := 'Listavgr'#$84'nsare:';
        8 : R := 'Listeseparator:';
        9 : R := #$83#$8A#$83'X'#$83'g'#$82#$CC#$8B#$E6#$90#$D8#$82#$E8#$8B'L'#$8D#$86':';
        10 : R := #$C1#$D0#$B1#$ED#$B7#$D6#$B8#$F4#$B7#$FB':';
        11 : R := #$B8#$F1#$B7#$CF' '#$B1#$B8#$BA#$D0' '#$B1#$E2#$C8#$A3':';
        12 : R := #$90#$A0#$A7#$A4#$A5#$AB#$A8#$E2#$A5#$AB#$EC' '#$E1#$AF#$A8#$E1#$AA#$A0
        + ':';
        13 : R := ':'#$C9#$E5#$C6#$A8#$E2#$E4#$C7' '#$FB#$D5#$A8#$E1;
        14 : R := 'Separator de list'#$C7':';
      End;
    301 :
      Case Lg Of
        1 : R := 'Decimal separator:';
        2 : R := 'Dezimaltrennzeichen:';
        3 : R := 'Separador decimal:';
        4 : R := 'Separatore decimale:';
        5 : R := 'Ndar'#$89'si dhjetor:';
        6 : R := 'Separador decimal:';
        7 : R := 'Decimaltecken:';
        8 : R := 'Decimalseparator:';
        9 : R := #$8F#$AC#$90#$94#$93'_'#$82#$CC#$8B'L'#$8D#$86':';
        10 : R := #$D0#$A1#$CA#$FD#$B5#$E3#$B7#$FB#$BA#$C5':';
        11 : R := #$BC#$D2#$BC#$F6#$C1#$A1' '#$B1#$E2#$C8#$A3':';
        12 : R := #$84#$A5#$E1#$EF#$E2#$A8#$E7#$AD#$EB#$A9' '#$E0#$A0#$A7#$A4#$A5#$AB#$A8
        + #$E2#$A5#$AB#$EC':';
        13 : R := ':'#$FD#$D1#$D4#$EC#$E4#$C7' '#$FB#$D5#$A8#$E1#$E4#$C7;
        14 : R := 'Separator zecimal:';
      End;
    302 :
      Case Lg Of
        1 : R := 'Thousands separator:';
        2 : R := 'Tausendertrennzeichen:';
        3 : R := 'Separador de miles:';
        4 : R := 'Separatore delle migliaia:';
        5 : R := 'Ndar'#$89'si i mij'#$89'sh'#$89've:';
        6 : R := 'Separador de milhares:';
        7 : R := 'Tusentalsavgr'#$84'nsare:';
        8 : R := 'Tusindtalsseparator:';
        9 : R := #$8C#$85#$8B#$E6#$90#$D8#$82#$E8#$8B'L'#$8D#$86':';
        10 : R := #$C7#$A7#$CE#$BB#$B7#$D6#$B8#$F4#$B7#$FB':';
        11 : R := #$C3#$B5' '#$B4#$DC#$C0#$A7' '#$B1#$B8#$BA#$D0' '#$B1#$E2#$C8#$A3':';
        12 : R := #$90#$A0#$A7#$A4#$A5#$AB#$A8#$E2#$A5#$AB#$EC' '#$E2#$EB#$E1#$EF#$E7':';
        13 : R := ':'#$BA#$9D#$F9#$C7' '#$FB#$D5#$A8#$E1;
        14 : R := 'Separator de mii:';
      End;
    303 :
      Case Lg Of
        1 : R := 'Remote Desktop Server';
        2 : R := 'Remotedesktop-Server';
        3 : R := 'Servidor de Escritorio remoto';
        4 : R := 'Server Desktop remoto';
        5 : R := 'Server i desktopit n'#$89' distanc'#$89;
        6 : R := 'Servidor de Ambiente Remoto';
        7 : R := 'Fj'#$84'rrskrivbordsserver';
        8 : R := 'Fjernskrivebordsserver';
        9 : R := #$83#$8A#$83#$82#$81'['#$83'g'#$83'f'#$83'X'#$83'N'#$83'g'#$83'b'#$83'v'#$81
        + 'E'#$83'T'#$81'['#$83'o'#$81'[';
        10 : R := #$D4#$B6#$B3#$CC#$D7#$C0#$C3#$E6#$B7#$FE#$CE#$F1#$C6#$F7;
        11 : R := #$BF#$F8#$B0#$DD' '#$B5#$A5#$BD#$BA#$C5#$A9#$C5#$E9' '#$BC#$AD#$B9#$F6;
        12 : R := #$91#$A5#$E0#$A2#$A5#$E0' '#$E3#$A4#$A0#$AB#$A5#$AD#$AD#$AE#$A3#$AE' '#$E0
        + #$A0#$A1#$AE#$E7#$A5#$A3#$AE' '#$E1#$E2#$AE#$AB#$A0;
        13 : R := #$CF#$EA#$EC#$C8#$E4#$C7' '#$A9#$CA#$E3#$E5#$E4#$C7' '#$AE#$D7#$D3' '#$EF
        + #$CF#$A8#$CE;
        14 : R := 'Server desktop la distan'#$EE#$C7;
      End;
    304 :
      Case Lg Of
        1 : R := 'SSH Server';
        2 : R := 'SSH-Server';
        3 : R := 'Servidor SSH';
        4 : R := 'Server SSH';
        5 : R := 'Server SSH';
        6 : R := 'Servidor SSH';
        7 : R := 'SSH-server';
        8 : R := 'SSH-server';
        9 : R := 'SSH '#$83'T'#$81'['#$83'o'#$81'[';
        10 : R := 'SSH '#$B7#$FE#$CE#$F1#$C6#$F7;
        11 : R := 'SSH '#$BC#$AD#$B9#$F6;
        12 : R := #$91#$A5#$E0#$A2#$A5#$E0' SSH';
        13 : R := 'SSH '#$EF#$CF#$A8#$CE;
        14 : R := 'Server SSH';
      End;
    305 :
      Case Lg Of
        1 : R := 'Web Server';
        2 : R := 'Webserver';
        3 : R := 'Servidor web';
        4 : R := 'Server Web';
        5 : R := 'Server Web';
        6 : R := 'Servidor Web';
        7 : R := 'Webbserver';
        8 : R := 'Webserver';
        9 : R := 'Web '#$83'T'#$81'['#$83'o'#$81'[';
        10 : R := 'Web '#$B7#$FE#$CE#$F1#$C6#$F7;
        11 : R := #$C0#$A5' '#$BC#$AD#$B9#$F6;
        12 : R := #$82#$A5#$A1'-'#$E1#$A5#$E0#$A2#$A5#$E0;
        13 : R := #$A9#$EA#$E8#$E4#$C7' '#$EF#$CF#$A8#$CE;
        14 : R := 'Server Web';
      End;
    306 :
      Case Lg Of
        1 : R := 'Game Server';
        2 : R := 'Spieleserver';
        3 : R := 'Servidor de juegos';
        4 : R := 'Server di gioco';
        5 : R := 'Server loj'#$89'rash';
        6 : R := 'Servidor de jogos';
        7 : R := 'Spelserver';
        8 : R := 'Spilserver';
        9 : R := #$83'Q'#$81'['#$83#$80#$81'E'#$83'T'#$81'['#$83'o'#$81'[';
        10 : R := #$D3#$CE#$CF#$B7#$B7#$FE#$CE#$F1#$C6#$F7;
        11 : R := #$B0#$D4#$C0#$D3' '#$BC#$AD#$B9#$F6;
        12 : R := #$88#$A3#$E0#$AE#$A2#$AE#$A9' '#$E1#$A5#$E0#$A2#$A5#$E0;
        13 : R := #$A9#$A8#$EC#$E4#$99#$C7' '#$EF#$CF#$A8#$CE;
        14 : R := 'Server de jocuri';
      End;
    307 :
      Case Lg Of
        1 : R := 'Planet Simulator';
        2 : R := 'Planetensimulator';
        3 : R := 'Simulador de planetas';
        4 : R := 'Simulatore di pianeti';
        5 : R := 'Simulator planeti';
        6 : R := 'Simulador de planeta';
        7 : R := 'Planetsimulator';
        8 : R := 'Planetsimulator';
        9 : R := #$98'f'#$90#$AF#$83'V'#$83'~'#$83#$85#$83#$8C#$81'['#$83'^'#$81'[';
        10 : R := #$D0#$D0#$D0#$C7#$C4#$A3#$C4#$E2#$C6#$F7;
        11 : R := #$C7#$E0#$BC#$BA' '#$BD#$C3#$B9#$C4#$B7#$B9#$C0#$CC#$C5#$CD;
        12 : R := #$91#$A8#$AC#$E3#$AB#$EF#$E2#$AE#$E0' '#$AF#$AB#$A0#$AD#$A5#$E2#$EB;
        13 : R := #$A9#$E3#$C7#$E8#$E3#$E4#$C7' '#$F6#$E3#$A8#$CD#$E5;
        14 : R := 'Simulator de planet'#$C7;
      End;
    308 :
      Case Lg Of
        1 : R := 'Soccer';
        2 : R := 'Fu'#$E1'ball';
        3 : R := 'F'#$A3'tbol';
        4 : R := 'Calcio';
        5 : R := 'Futboll';
        6 : R := 'Futebol';
        7 : R := 'Fotboll';
        8 : R := 'Fodbold';
        9 : R := #$83'T'#$83'b'#$83'J'#$81'[';
        10 : R := #$D7#$E3#$C7#$F2;
        11 : R := #$C3#$E0#$B1#$B8;
        12 : R := #$94#$E3#$E2#$A1#$AE#$AB;
        13 : R := #$EF#$CF#$E2#$E4#$C7' '#$C9#$D1#$E3;
        14 : R := 'Fotbal';
      End;
    309 :
      Case Lg Of
        1 : R := 'Soko-Ban';
        2 : R := 'Soko-Ban';
        3 : R := 'Soko-Ban';
        4 : R := 'Soko-Ban';
        5 : R := 'Soko-Ban';
        6 : R := 'Soko-Ban';
        7 : R := 'Soko-Ban';
        8 : R := 'Soko-Ban';
        9 : R := #$91'q'#$8C#$C9#$94#$D4;
        10 : R := #$CD#$C6#$CF#$E4#$D7#$D3;
        11 : R := #$BC#$D2#$C4#$DA#$B9#$DD;
        12 : R := #$91#$AE#$AA#$AE#$A1#$A0#$AD;
        13 : R := #$F2#$A8#$C8#$E8#$E3#$E8#$D3;
        14 : R := 'Soko-Ban';
      End;
    310 :
      Case Lg Of
        1 : R := 'SolderRun-BPM';
        2 : R := 'SolderRun-BPM';
        3 : R := 'SolderRun-BPM';
        4 : R := 'SolderRun-BPM';
        5 : R := 'SolderRun-BPM';
        6 : R := 'SolderRun-BPM';
        7 : R := 'SolderRun-BPM';
        8 : R := 'SolderRun-BPM';
        9 : R := 'SolderRun-BPM';
        10 : R := 'SolderRun-BPM';
        11 : R := 'SolderRun-BPM';
        12 : R := 'SolderRun-BPM';
        13 : R := 'SolderRun-BPM';
        14 : R := 'SolderRun-BPM';
      End;
    311 :
      Case Lg Of
        1 : R := 'Solitaire - Klondike';
        2 : R := 'Solit'#$84'r - Klondike';
        3 : R := 'Solitario - Klondike';
        4 : R := 'Solitario - Klondike';
        5 : R := 'Solitar - Klondike';
        6 : R := 'Solit'#$A0'rio - Klondike';
        7 : R := 'Patiens - Klondike';
        8 : R := 'Kabale - Klondike';
        9 : R := #$83'\'#$83#$8A#$83'e'#$83'B'#$83'A - '#$83'N'#$83#$8D#$83#$93#$83'_'#$83
        + 'C'#$83'N';
        10 : R := #$D6#$BD#$C5#$C6' - '#$BF#$CB#$C0#$CA#$B4#$FA#$BF#$CB;
        11 : R := #$BC#$D6#$B8#$AE#$C5#$D7#$BE#$EE' - '#$C5#$AC#$B7#$D0#$B4#$D9#$C0#$CC#$C5
        + #$A9;
        12 : R := #$8F#$A0#$E1#$EC#$EF#$AD#$E1' - '#$8A#$AB#$AE#$AD#$A4#$A0#$A9#$AA;
        13 : R := #$FC#$EA#$C7#$CF#$E6#$E8#$E4#$E3' - '#$D1#$EA#$CA#$EA#$E4#$E8#$D3;
        14 : R := 'Solitaire - Klondike';
      End;
    312 :
      Case Lg Of
        1 : R := 'Wind Tunnel';
        2 : R := 'Windkanal';
        3 : R := 'T'#$A3'nel de viento';
        4 : R := 'Galleria del vento';
        5 : R := 'Tuneli i er'#$89's';
        6 : R := 'T'#$A3'nel de vento';
        7 : R := 'Vindtunnel';
        8 : R := 'Vindtunnel';
        9 : R := #$95#$97#$93#$B4;
        10 : R := #$B7#$E7#$B6#$B4;
        11 : R := #$C7#$B3#$B5#$BF;
        12 : R := #$80#$ED#$E0#$AE#$A4#$A8#$AD#$A0#$AC#$A8#$E7#$A5#$E1#$AA#$A0#$EF' '#$E2
        + #$E0#$E3#$A1#$A0;
        13 : R := #$F6#$C6#$C7#$E8#$F4#$E4#$C7' '#$F8#$E1#$E6#$E4#$C7;
        14 : R := 'Suflerie';
      End;
    313 :
      Case Lg Of
        1 : R := 'Mouse - double-click delay:';
        2 : R := 'Maus - Doppelklickverz'#$94'gerung:';
        3 : R := 'Rat'#$A2'n - retardo del doble clic:';
        4 : R := 'Mouse - ritardo del doppio clic:';
        5 : R := 'Miu - vonesa e klikimit t'#$89' dyfisht'#$89':';
        6 : R := 'Rato - intervalo do duplo clique:';
        7 : R := 'Mus - dubbelklickshastighet:';
        8 : R := 'Mus - dobbeltklikhastighed:';
        9 : R := #$83'}'#$83'E'#$83'X - '#$83'_'#$83'u'#$83#$8B#$83'N'#$83#$8A#$83'b'#$83
        + 'N'#$82#$CC#$8A#$D4#$8A'u:';
        10 : R := #$CA#$F3#$B1#$EA' - '#$CB#$AB#$BB#$F7#$BC#$E4#$B8#$F4':';
        11 : R := #$B8#$B6#$BF#$EC#$BD#$BA' - '#$B5#$CE' '#$B9#$F8' '#$C5#$AC#$B8#$AF' '#$B0
        + #$A3#$B0#$DD':';
        12 : R := #$8C#$EB#$E8#$EC' - '#$A8#$AD#$E2#$A5#$E0#$A2#$A0#$AB' '#$A4#$A2#$AE#$A9
        + #$AD#$AE#$A3#$AE' '#$E9#$A5#$AB#$E7#$AA#$A0':';
        13 : R := ':'#$AD#$E8#$CF#$D2#$E5#$E4#$C7' '#$D1#$E2#$E6#$E4#$C7' '#$C9#$E4#$F4#$E5
        + ' - '#$C9#$D1#$A5#$E1#$E4#$C7;
        14 : R := 'Mouse - '#$8C'nt'#$83'rziere dublu clic:';
      End;
    314 :
      Case Lg Of
        1 : R := 'Mouse: click to select, double-click to open, button 2 for the menu. Keyboard: arrows, Enter, Shift+F10 (menu), Ctrl+Esc (windows), F5, Del, Backspace, Alt+F4.';
        2 : R := 'Maus: Klick zum Ausw'#$84'hlen, Doppelklick zum '#$99'ffnen, Taste 2 f'#$81
        + 'r das Men'#$81'. Tastatur: Pfeile, Eingabe, Umschalt+F10 (Men'#$81'), Strg+Esc (Fenster), F5, Entf, R'#$81
        + 'cktaste, Alt+F4.';
        3 : R := 'Rat'#$A2'n: clic para elegir, doble clic para abrir, bot'#$A2'n 2 para el men'#$A3
        + '. Teclado: flechas, Intro, May'#$A3's+F10 (men'#$A3'), Ctrl+Esc (ventanas), F5, Supr, Retroceso, Alt+F4.';
        4 : R := 'Mouse: clic per scegliere, doppio clic per aprire, pulsante 2 per il menu. Tastiera: frecce, Invio, Maiusc+F10 (menu), Ctrl+Esc (finestre), F5, Canc, Backspace, Alt+F4.';
        5 : R := 'Miu: klikim p'#$89'r t'#$89' zgjedhur, klikim i dyfisht'#$89' p'#$89'r t'#$89
        + ' hapur, butoni 2 p'#$89'r menun'#$89'. Tastiera: shigjetat, Enter, Shift+F10 (menu), Ctrl+Esc (dritaret), F5, Delete, Backspace, Alt+F4.';
        6 : R := 'Rato: clique para selecionar, duplo clique para abrir, bot'#$C6'o 2 para o menu. Teclado: setas, Enter, Shift+F10 (menu), Ctrl+Esc (janelas), F5, Del, Retrocesso, Alt+F4.';
        7 : R := 'Mus: klicka f'#$94'r att markera, dubbelklicka f'#$94'r att '#$94'ppna, knapp 2 f'#$94
        + 'r menyn. Tangentbord: pilar, Retur, Skift+F10 (meny), Ctrl+Esc (f'#$94
        + 'nster), F5, Delete, Backsteg, Alt+F4.';
        8 : R := 'Mus: klik for at markere, dobbeltklik for at '#$86'bne, knap 2 for menuen. Tastatur: piletaster, Enter, Skift+F10 (menu), Ctrl+Esc (vinduer), F5, Delete, Tilbage, Alt+F4.';
        9 : R := #$83'}'#$83'E'#$83'X: '#$83'N'#$83#$8A#$83'b'#$83'N'#$82#$C5#$91'I'#$91
        + #$F0#$81'A'#$83'_'#$83'u'#$83#$8B#$83'N'#$83#$8A#$83'b'#$83'N'#$82#$C5#$8A
        + 'J'#$82#$AD#$81'A'#$83'{'#$83'^'#$83#$93' 2 '#$82#$C5#$83#$81#$83'j'#$83
        + #$85#$81'['#$81'B'#$83'L'#$81'['#$83'{'#$81'['#$83'h: '#$96#$EE#$88#$F3
        + #$81'AEnter'#$81'AShift+F10 ('#$83#$81#$83'j'#$83#$85#$81'[)'#$81'ACtrl+Esc ('#$83
        + 'E'#$83'B'#$83#$93#$83'h'#$83'E)'#$81'AF5'#$81'ADel'#$81'ABackspace'#$81
        + 'AAlt+F4'#$81'B';
        10 : R := #$CA#$F3#$B1#$EA': '#$B5#$A5#$BB#$F7#$D1#$A1#$D4#$F1#$A3#$AC#$CB#$AB#$BB
        + #$F7#$B4#$F2#$BF#$AA#$A3#$AC#$B0#$B4#$C5#$A5' 2 '#$B4#$F2#$BF#$AA#$B2#$CB
        + #$B5#$A5#$A1#$A3#$BC#$FC#$C5#$CC': '#$BC#$FD#$CD#$B7#$A1#$A2'Enter'#$A1
        + #$A2'Shift+F10 ('#$B2#$CB#$B5#$A5')'#$A1#$A2'Ctrl+Esc ('#$B4#$B0#$BF#$DA
        + ')'#$A1#$A2'F5'#$A1#$A2'Del'#$A1#$A2'Backspace'#$A1#$A2'Alt+F4'#$A1#$A3;
        11 : R := #$B8#$B6#$BF#$EC#$BD#$BA': '#$C5#$AC#$B8#$AF#$C7#$CF#$B8#$E9' '#$BC#$B1
        + #$C5#$C3', '#$B5#$CE' '#$B9#$F8' '#$C5#$AC#$B8#$AF#$C7#$CF#$B8#$E9' '#$BF
        + #$AD#$B1#$E2', '#$B9#$F6#$C6#$B0' 2'#$B4#$C2' '#$B8#$DE#$B4#$BA'. '#$C5
        + #$B0#$BA#$B8#$B5#$E5': '#$C8#$AD#$BB#$EC#$C7#$A5', Enter, Shift+F10('#$B8
        + #$DE#$B4#$BA'), Ctrl+Esc('#$C3#$A2'), F5, Del, Backspace, Alt+F4.';
        12 : R := #$8C#$EB#$E8#$EC': '#$E9#$A5#$AB#$E7#$AE#$AA' - '#$A2#$EB#$A1#$AE#$E0', '#$A4
        + #$A2#$AE#$A9#$AD#$AE#$A9' '#$E9#$A5#$AB#$E7#$AE#$AA' - '#$AE#$E2#$AA#$E0
        + #$EB#$E2#$A8#$A5', '#$AA#$AD#$AE#$AF#$AA#$A0' 2 - '#$AC#$A5#$AD#$EE'. '#$8A
        + #$AB#$A0#$A2#$A8#$A0#$E2#$E3#$E0#$A0': '#$E1#$E2#$E0#$A5#$AB#$AA#$A8', Enter, Shift+F10 ('#$AC
        + #$A5#$AD#$EE'), Ctrl+Esc ('#$AE#$AA#$AD#$A0'), F5, Del, Backspace, Alt+F4.';
        13 : R := '.Alt+F4 '#$AC'Backspace '#$AC'Del '#$AC'F5 '#$AC'('#$D0#$E1#$C7#$E8#$E6
        + #$E4#$C7') Ctrl+Esc '#$AC'('#$C9#$E5#$C6#$A8#$E2#$E4#$C7') Shift+F10 '#$AC
        + 'Enter '#$AC#$EF#$F4#$D3#$99#$C7' :'#$AE#$EA#$CA#$A8#$E1#$E5#$E4#$C7' '#$C9
        + #$CD#$E8#$E4' .'#$C9#$E5#$C6#$A8#$E2#$E4#$E4' 2 '#$D1#$D2#$E4#$C7' '#$AC
        + #$AE#$CA#$E1#$E4#$E4' '#$C9#$CC#$E8#$CF#$D2#$E5' '#$C9#$D1#$E2#$E6' '#$AC
        + #$CF#$EA#$CF#$CD#$CA#$E4#$E4' '#$C9#$D1#$E2#$E6' :'#$C9#$D1#$A5#$E1#$E4
        + #$C7;
        14 : R := 'Mouse: clic pentru selectare, dublu clic pentru deschidere, butonul 2 pentru meniu. Tastatur'#$C7
        + ': s'#$C7'ge'#$EE'i, Enter, Shift+F10 (meniu), Ctrl+Esc (ferestre), F5, Del, Backspace, Alt+F4.';
      End;
    315 :
      Case Lg Of
        1 : R := 'Statistics';
        2 : R := 'Statistik';
        3 : R := 'Estad'#$A1'sticas';
        4 : R := 'Statistiche';
        5 : R := 'Statistika';
        6 : R := 'Estat'#$A1'sticas';
        7 : R := 'Statistik';
        8 : R := 'Statistik';
        9 : R := #$8F#$DA#$8D#$D7#$82#$C8;
        10 : R := #$CF#$EA#$CF#$B8;
        11 : R := #$BB#$F3#$BC#$BC;
        12 : R := #$91#$E2#$A0#$E2#$A8#$E1#$E2#$A8#$AA#$A0;
        13 : R := #$AA#$A8#$EA#$C6#$A8#$D5#$CD#$9D#$C7;
        14 : R := 'Statistici';
      End;
    316 :
      Case Lg Of
        1 : R := 'Game Statistics';
        2 : R := 'Spielstatistik';
        3 : R := 'Estad'#$A1'sticas de juego';
        4 : R := 'Statistiche di gioco';
        5 : R := 'Statistikat e loj'#$89's';
        6 : R := 'Estat'#$A1'sticas de jogo';
        7 : R := 'Spelstatistik';
        8 : R := 'Spilstatistik';
        9 : R := #$83'Q'#$81'['#$83#$80#$93#$9D#$8C'v';
        10 : R := #$D3#$CE#$CF#$B7#$CD#$B3#$BC#$C6;
        11 : R := #$B0#$D4#$C0#$D3' '#$C5#$EB#$B0#$E8;
        12 : R := #$88#$A3#$E0#$AE#$A2#$A0#$EF' '#$E1#$E2#$A0#$E2#$A8#$E1#$E2#$A8#$AA#$A0;
        13 : R := #$A9#$A8#$EC#$E4#$99#$C7' '#$AA#$A8#$EA#$C6#$A8#$D5#$CD#$C7;
        14 : R := 'Statistici de joc';
      End;
    317 :
      Case Lg Of
        1 : R := 'Game statistics not available (GAMERS.DLL missing)';
        2 : R := 'Spielstatistik nicht verf'#$81'gbar (GAMERS.DLL fehlt)';
        3 : R := 'Estad'#$A1'sticas de juego no disponibles (falta GAMERS.DLL)';
        4 : R := 'Statistiche di gioco non disponibili (GAMERS.DLL assente)';
        5 : R := 'Statistikat e loj'#$89's nuk ofrohen (mungon GAMERS.DLL)';
        6 : R := 'Estat'#$A1'sticas de jogo indispon'#$A1'veis (falta GAMERS.DLL)';
        7 : R := 'Spelstatistik ej tillg'#$84'nglig (GAMERS.DLL saknas)';
        8 : R := 'Spilstatistik ikke tilg'#$91'ngelig (GAMERS.DLL mangler)';
        9 : R := #$83'Q'#$81'['#$83#$80#$93#$9D#$8C'v'#$82#$CD#$97#$98#$97'p'#$82#$C5#$82
        + #$AB#$82#$DC#$82#$B9#$82#$F1' (GAMERS.DLL '#$82#$AA#$82#$A0#$82#$E8#$82
        + #$DC#$82#$B9#$82#$F1')';
        10 : R := #$D3#$CE#$CF#$B7#$CD#$B3#$BC#$C6#$B2#$BB#$BF#$C9#$D3#$C3' ('#$C8#$B1#$C9
        + #$D9' GAMERS.DLL)';
        11 : R := #$B0#$D4#$C0#$D3' '#$C5#$EB#$B0#$E8#$B8#$A6' '#$BB#$E7#$BF#$EB#$C7#$D2' '#$BC
        + #$F6' '#$BE#$F8#$BD#$C0#$B4#$CF#$B4#$D9'(GAMERS.DLL '#$BE#$F8#$C0#$BD')';
        12 : R := #$88#$A3#$E0#$AE#$A2#$A0#$EF' '#$E1#$E2#$A0#$E2#$A8#$E1#$E2#$A8#$AA#$A0
        + ' '#$AD#$A5#$A4#$AE#$E1#$E2#$E3#$AF#$AD#$A0' ('#$AD#$A5#$E2' GAMERS.DLL)';
        13 : R := '('#$CF#$E8#$E2#$E1#$E5' GAMERS.DLL) '#$C9#$CD#$A8#$CA#$E5' '#$D1#$EA#$DA
        + ' '#$A9#$A8#$EC#$E4#$99#$C7' '#$AA#$A8#$EA#$C6#$A8#$D5#$CD#$C7;
        14 : R := 'Statistici de joc indisponibile (lipse'#$AD'te GAMERS.DLL)';
      End;
    318 :
      Case Lg Of
        1 : R := 'Temperature Statistics';
        2 : R := 'Temperaturstatistik';
        3 : R := 'Estad'#$A1'sticas de temperatura';
        4 : R := 'Statistiche della temperatura';
        5 : R := 'Statistika t'#$89' temperatur'#$89's';
        6 : R := 'Estat'#$A1'sticas de temperatura';
        7 : R := 'Temperaturstatistik';
        8 : R := 'Temperaturstatistik';
        9 : R := #$8B'C'#$89#$B7#$93#$9D#$8C'v';
        10 : R := #$CE#$C2#$B6#$C8#$CD#$B3#$BC#$C6;
        11 : R := #$BF#$C2#$B5#$B5' '#$C5#$EB#$B0#$E8;
        12 : R := #$91#$E2#$A0#$E2#$A8#$E1#$E2#$A8#$AA#$A0' '#$E2#$A5#$AC#$AF#$A5#$E0#$A0
        + #$E2#$E3#$E0#$EB;
        13 : R := #$C9#$D1#$C7#$D1#$CD#$E4#$C7' '#$C9#$CC#$D1#$CF' '#$AA#$A8#$EA#$C6#$A8#$D5
        + #$CD#$C7;
        14 : R := 'Statistici de temperatur'#$C7;
      End;
    319 :
      Case Lg Of
        1 : R := 'StormView';
        2 : R := 'StormView';
        3 : R := 'StormView';
        4 : R := 'StormView';
        5 : R := 'StormView';
        6 : R := 'StormView';
        7 : R := 'StormView';
        8 : R := 'StormView';
        9 : R := 'StormView';
        10 : R := 'StormView';
        11 : R := 'StormView';
        12 : R := 'StormView';
        13 : R := 'StormView';
        14 : R := 'StormView';
      End;
    320 :
      Case Lg Of
        1 : R := 'Sudoku';
        2 : R := 'Sudoku';
        3 : R := 'Sudoku';
        4 : R := 'Sudoku';
        5 : R := 'Sudoku';
        6 : R := 'Sudoku';
        7 : R := 'Sudoku';
        8 : R := 'Sudoku';
        9 : R := #$90#$94#$93#$C6;
        10 : R := #$CA#$FD#$B6#$C0;
        11 : R := #$BD#$BA#$B5#$B5#$C4#$ED;
        12 : R := #$91#$E3#$A4#$AE#$AA#$E3;
        13 : R := #$E8#$E3#$E8#$CF#$E8#$D3;
        14 : R := 'Sudoku';
      End;
    321 :
      Case Lg Of
        1 : R := 'Sweden';
        2 : R := 'Schweden';
        3 : R := 'Suecia';
        4 : R := 'Svezia';
        5 : R := 'Suedia';
        6 : R := 'Su'#$82'cia';
        7 : R := 'Sverige';
        8 : R := 'Sverige';
        9 : R := #$83'X'#$83'E'#$83'F'#$81'['#$83'f'#$83#$93;
        10 : R := #$C8#$F0#$B5#$E4;
        11 : R := #$BD#$BA#$BF#$FE#$B5#$A7;
        12 : R := #$98#$A2#$A5#$E6#$A8#$EF;
        13 : R := #$CF#$EA#$E8#$D3#$E4#$C7;
        14 : R := 'Suedia';
      End;
    322 :
      Case Lg Of
        1 : R := 'Switzerland';
        2 : R := 'Schweiz';
        3 : R := 'Suiza';
        4 : R := 'Svizzera';
        5 : R := 'Zvicra';
        6 : R := 'Su'#$A1#$87'a';
        7 : R := 'Schweiz';
        8 : R := 'Schweiz';
        9 : R := #$83'X'#$83'C'#$83'X';
        10 : R := #$C8#$F0#$CA#$BF;
        11 : R := #$BD#$BA#$C0#$A7#$BD#$BA;
        12 : R := #$98#$A2#$A5#$A9#$E6#$A0#$E0#$A8#$EF;
        13 : R := #$C7#$D1#$D3#$EA#$E8#$D3;
        14 : R := 'Elve'#$EE'ia';
      End;
    323 :
      Case Lg Of
        1 : R := 'Delete';
        2 : R := 'L'#$94'schen';
        3 : R := 'Eliminar';
        4 : R := 'Elimina';
        5 : R := 'Fshi';
        6 : R := 'Eliminar';
        7 : R := 'Ta bort';
        8 : R := 'Slet';
        9 : R := #$8D#$ED#$8F#$9C;
        10 : R := #$C9#$BE#$B3#$FD;
        11 : R := #$BB#$E8#$C1#$A6;
        12 : R := #$93#$A4#$A0#$AB#$A8#$E2#$EC;
        13 : R := #$BA#$D0#$CD;
        14 : R := #$B8'terge';
      End;
    324 :
      Case Lg Of
        1 : R := 'Currency symbol:';
        2 : R := 'W'#$84'hrungssymbol:';
        3 : R := 'S'#$A1'mbolo de moneda:';
        4 : R := 'Simbolo di valuta:';
        5 : R := 'Simboli i monedh'#$89's:';
        6 : R := 'S'#$A1'mbolo monet'#$A0'rio:';
        7 : R := 'Valutasymbol:';
        8 : R := 'Valutasymbol:';
        9 : R := #$92#$CA#$89#$DD#$8B'L'#$8D#$86':';
        10 : R := #$BB#$F5#$B1#$D2#$B7#$FB#$BA#$C5':';
        11 : R := #$C5#$EB#$C8#$AD' '#$B1#$E2#$C8#$A3':';
        12 : R := #$91#$A8#$AC#$A2#$AE#$AB' '#$A2#$A0#$AB#$EE#$E2#$EB':';
        13 : R := ':'#$C9#$E4#$E5#$EC#$E4#$C7' '#$D2#$E5#$D1;
        14 : R := 'Simbol monetar:';
      End;
    325 :
      Case Lg Of
        1 : R := 'System';
        2 : R := 'System';
        3 : R := 'Sistema';
        4 : R := 'Sistema';
        5 : R := 'Sistemi';
        6 : R := 'Sistema';
        7 : R := 'System';
        8 : R := 'System';
        9 : R := #$83'V'#$83'X'#$83'e'#$83#$80;
        10 : R := #$CF#$B5#$CD#$B3;
        11 : R := #$BD#$C3#$BD#$BA#$C5#$DB;
        12 : R := #$91#$A8#$E1#$E2#$A5#$AC#$A0;
        13 : R := #$EF#$A8#$D8#$E6#$E4#$C7;
        14 : R := 'Sistem';
      End;
    326 :
      Case Lg Of
        1 : R := 'OS2-Zero System';
        2 : R := 'OS2-Zero-System';
        3 : R := 'Sistema OS2-Zero';
        4 : R := 'Sistema OS2-Zero';
        5 : R := 'Sistemi OS2-Zero';
        6 : R := 'Sistema OS2-Zero';
        7 : R := 'OS2-Zero System';
        8 : R := 'OS2-Zero System';
        9 : R := 'OS2-Zero '#$83'V'#$83'X'#$83'e'#$83#$80;
        10 : R := 'OS2-Zero '#$CF#$B5#$CD#$B3;
        11 : R := 'OS2-Zero '#$BD#$C3#$BD#$BA#$C5#$DB;
        12 : R := #$91#$A8#$E1#$E2#$A5#$AC#$A0' OS2-Zero';
        13 : R := 'OS2-Zero '#$EF#$A8#$D8#$E6;
        14 : R := 'Sistem OS2-Zero';
      End;
    327 :
      Case Lg Of
        1 : R := 'OS/2 Security';
        2 : R := 'OS/2-Sicherheit';
        3 : R := 'Seguridad de OS/2';
        4 : R := 'Sicurezza di OS/2';
        5 : R := 'Siguria e OS/2';
        6 : R := 'Seguran'#$87'a do OS/2';
        7 : R := 'OS/2-s'#$84'kerhet';
        8 : R := 'OS/2-sikkerhed';
        9 : R := 'OS/2 '#$83'Z'#$83'L'#$83#$85#$83#$8A#$83'e'#$83'B'#$81'[';
        10 : R := 'OS/2 '#$B0#$B2#$C8#$AB;
        11 : R := 'OS/2 '#$BA#$B8#$BE#$C8;
        12 : R := #$81#$A5#$A7#$AE#$AF#$A0#$E1#$AD#$AE#$E1#$E2#$EC' OS/2';
        13 : R := 'OS/2 '#$F2#$A8#$E5#$C3;
        14 : R := 'Securitate OS/2';
      End;
    328 :
      Case Lg Of
        1 : R := 'TCP/IP';
        2 : R := 'TCP/IP';
        3 : R := 'TCP/IP';
        4 : R := 'TCP/IP';
        5 : R := 'TCP/IP';
        6 : R := 'TCP/IP';
        7 : R := 'TCP/IP';
        8 : R := 'TCP/IP';
        9 : R := 'TCP/IP';
        10 : R := 'TCP/IP';
        11 : R := 'TCP/IP';
        12 : R := 'TCP/IP';
        13 : R := 'TCP/IP';
        14 : R := 'TCP/IP';
      End;
    329 :
      Case Lg Of
        1 : R := 'Periodic Table';
        2 : R := 'Periodensystem';
        3 : R := 'Tabla peri'#$A2'dica';
        4 : R := 'Tavola periodica';
        5 : R := 'Tabela periodike';
        6 : R := 'Tabela peri'#$A2'dica';
        7 : R := 'Periodiska systemet';
        8 : R := 'Periodiske system';
        9 : R := #$8E#$FC#$8A#$FA#$95'\';
        10 : R := #$D4#$AA#$CB#$D8#$D6#$DC#$C6#$DA#$B1#$ED;
        11 : R := #$C1#$D6#$B1#$E2#$C0#$B2#$C7#$A5;
        12 : R := #$92#$A0#$A1#$AB#$A8#$E6#$A0' '#$ED#$AB#$A5#$AC#$A5#$AD#$E2#$AE#$A2;
        13 : R := #$D1#$D5#$A8#$E6#$EC#$E4#$C7' '#$FB#$E8#$CF#$CC;
        14 : R := 'Tabelul periodic';
      End;
    330 :
      Case Lg Of
        1 : R := 'Pointer size:';
        2 : R := 'Zeigergr'#$94#$E1'e:';
        3 : R := 'Tama'#$A4'o del puntero:';
        4 : R := 'Dimensione del puntatore:';
        5 : R := 'Madh'#$89'sia e treguesit:';
        6 : R := 'Tamanho do ponteiro:';
        7 : R := 'Pekarstorlek:';
        8 : R := 'Mark'#$9B'rst'#$9B'rrelse:';
        9 : R := #$83'|'#$83'C'#$83#$93#$83'^'#$81'['#$82#$CC#$83'T'#$83'C'#$83'Y:';
        10 : R := #$D6#$B8#$D5#$EB#$B4#$F3#$D0#$A1':';
        11 : R := #$C6#$F7#$C0#$CE#$C5#$CD' '#$C5#$A9#$B1#$E2':';
        12 : R := #$90#$A0#$A7#$AC#$A5#$E0' '#$E3#$AA#$A0#$A7#$A0#$E2#$A5#$AB#$EF':';
        13 : R := ':'#$D1#$D4#$C4#$E5#$E4#$C7' '#$EF#$CC#$CD;
        14 : R := 'M'#$C7'rime indicator:';
      End;
    331 :
      Case Lg Of
        1 : R := 'Trace Buffer';
        2 : R := 'Trace-Puffer';
        3 : R := 'B'#$A3'fer de rastreo';
        4 : R := 'Buffer di traccia';
        5 : R := 'Buferi i gjurmimit';
        6 : R := 'Mem'#$A2'ria de rastreio';
        7 : R := 'Sp'#$86'rningsbuffert';
        8 : R := 'Sporingsbuffer';
        9 : R := #$83'g'#$83#$8C#$81'['#$83'X'#$81'E'#$83'o'#$83'b'#$83't'#$83'@'#$81'[';
        10 : R := #$B8#$FA#$D7#$D9#$BB#$BA#$B3#$E5#$C7#$F8;
        11 : R := #$C3#$DF#$C0#$FB' '#$B9#$F6#$C6#$DB;
        12 : R := #$81#$E3#$E4#$A5#$E0' '#$E2#$E0#$A0#$E1#$E1#$A8#$E0#$AE#$A2#$AA#$A8;
        13 : R := #$C5#$C8#$CA#$CA#$E4#$C7' '#$F2#$D2#$CE#$E5;
        14 : R := 'Tampon de trasare';
      End;
    332 :
      Case Lg Of
        1 : R := 'Technology';
        2 : R := 'Technologie';
        3 : R := 'Tecnolog'#$A1'a';
        4 : R := 'Tecnologia';
        5 : R := 'Teknologjia';
        6 : R := 'Tecnologia';
        7 : R := 'Teknik';
        8 : R := 'Teknologi';
        9 : R := #$83'e'#$83'N'#$83'm'#$83#$8D#$83'W'#$81'[';
        10 : R := #$BC#$BC#$CA#$F5;
        11 : R := #$B1#$E2#$BC#$FA;
        12 : R := #$92#$A5#$E5#$AD#$AE#$AB#$AE#$A3#$A8#$A8;
        13 : R := #$A8#$EA#$CC#$E8#$E4#$E8#$E6#$E3#$CA#$E4#$C7;
        14 : R := 'Tehnologie';
      End;
    333 :
      Case Lg Of
        1 : R := 'Load Test';
        2 : R := 'Lasttest';
        3 : R := 'Prueba de carga';
        4 : R := 'Test di carico';
        5 : R := 'Prov'#$89' ngarkese';
        6 : R := 'Teste de carga';
        7 : R := 'Belastningstest';
        8 : R := 'Belastningstest';
        9 : R := #$95#$89#$89#$D7#$83'e'#$83'X'#$83'g';
        10 : R := #$B8#$BA#$D4#$D8#$B2#$E2#$CA#$D4;
        11 : R := #$BA#$CE#$C7#$CF' '#$C5#$D7#$BD#$BA#$C6#$AE;
        12 : R := #$8D#$A0#$A3#$E0#$E3#$A7#$AE#$E7#$AD#$EB#$A9' '#$E2#$A5#$E1#$E2;
        13 : R := #$FB#$E5#$CD#$E4#$C7' '#$D1#$A8#$C8#$CA#$CE#$C7;
        14 : R := 'Test sarcin'#$C7;
      End;
    334 :
      Case Lg Of
        1 : R := 'Driving Test';
        2 : R := 'Fahrpr'#$81'fung';
        3 : R := 'Prueba de conducci'#$A2'n';
        4 : R := 'Esame di guida';
        5 : R := 'Prov'#$89' drejtimi';
        6 : R := 'Teste de condu'#$87#$C6'o';
        7 : R := 'Provk'#$94'rning';
        8 : R := 'Pr'#$9B'vek'#$9B'rsel';
        9 : R := #$89'^'#$93']'#$83'e'#$83'X'#$83'g';
        10 : R := #$BC#$DD#$CA#$BB#$B2#$E2#$CA#$D4;
        11 : R := #$BF#$EE#$C0#$FC' '#$C5#$D7#$BD#$BA#$C6#$AE;
        12 : R := #$92#$A5#$E1#$E2' '#$A2#$AE#$A6#$A4#$A5#$AD#$A8#$EF;
        13 : R := #$C9#$CF#$A8#$EA#$E2#$E4#$C7' '#$D1#$A8#$C8#$CA#$CE#$C7;
        14 : R := 'Test conducere';
      End;
    335 :
      Case Lg Of
        1 : R := 'Tic-Tac-Toe';
        2 : R := 'Tic-Tac-Toe';
        3 : R := 'Tres en raya';
        4 : R := 'Tris';
        5 : R := 'Tik-Tak-Tok';
        6 : R := 'Jogo do galo';
        7 : R := 'Tre i rad';
        8 : R := 'Kryds og bolle';
        9 : R := #$8E'O'#$96#$DA#$95#$C0#$82#$D7;
        10 : R := #$BE#$AE#$D7#$D6#$C6#$E5;
        11 : R := #$C6#$BD#$C5#$C3#$C5#$E4;
        12 : R := #$8A#$E0#$A5#$E1#$E2#$A8#$AA#$A8'-'#$AD#$AE#$AB#$A8#$AA#$A8;
        13 : R := #$E8#$C3' '#$BC#$E3#$C7;
        14 : R := 'Tic-Tac-Toe';
      End;
    336 :
      Case Lg Of
        1 : R := 'Tic-Tac-Toe 3D';
        2 : R := 'Tic-Tac-Toe 3D';
        3 : R := 'Tres en raya 3D';
        4 : R := 'Tris 3D';
        5 : R := 'Tik-Tak-Tok 3D';
        6 : R := 'Jogo do galo 3D';
        7 : R := 'Tre i rad 3D';
        8 : R := 'Kryds og bolle 3D';
        9 : R := #$8E'O'#$96#$DA#$95#$C0#$82#$D7' 3D';
        10 : R := #$BE#$AE#$D7#$D6#$C6#$E5' 3D';
        11 : R := #$C6#$BD#$C5#$C3#$C5#$E4' 3D';
        12 : R := #$8A#$E0#$A5#$E1#$E2#$A8#$AA#$A8'-'#$AD#$AE#$AB#$A8#$AA#$A8' 3D';
        13 : R := '3D '#$E8#$C3' '#$BC#$E3#$C7;
        14 : R := 'Tic-Tac-Toe 3D';
      End;
    337 :
      Case Lg Of
        1 : R := 'TileMan';
        2 : R := 'TileMan';
        3 : R := 'TileMan';
        4 : R := 'TileMan';
        5 : R := 'TileMan';
        6 : R := 'TileMan';
        7 : R := 'TileMan';
        8 : R := 'TileMan';
        9 : R := 'TileMan';
        10 : R := 'TileMan';
        11 : R := 'TileMan';
        12 : R := 'TileMan';
        13 : R := 'TileMan';
        14 : R := 'TileMan';
      End;
    338 :
      Case Lg Of
        1 : R := 'Title';
        2 : R := 'Titel';
        3 : R := 'T'#$A1'tulo';
        4 : R := 'Titolo';
        5 : R := 'Titulli';
        6 : R := 'T'#$A1'tulo';
        7 : R := 'Titel';
        8 : R := 'Titel';
        9 : R := #$83'^'#$83'C'#$83'g'#$83#$8B;
        10 : R := #$B1#$EA#$CC#$E2;
        11 : R := #$C1#$A6#$B8#$F1;
        12 : R := #$87#$A0#$A3#$AE#$AB#$AE#$A2#$AE#$AA;
        13 : R := #$F2#$C7#$E8#$E6#$EC#$E4#$C7;
        14 : R := 'Titlu';
      End;
    339 :
      Case Lg Of
        1 : R := 'Title:';
        2 : R := 'Titel:';
        3 : R := 'T'#$A1'tulo:';
        4 : R := 'Titolo:';
        5 : R := 'Titulli:';
        6 : R := 'T'#$A1'tulo:';
        7 : R := 'Titel:';
        8 : R := 'Titel:';
        9 : R := #$83'^'#$83'C'#$83'g'#$83#$8B':';
        10 : R := #$B1#$EA#$CC#$E2':';
        11 : R := #$C1#$A6#$B8#$F1':';
        12 : R := #$87#$A0#$A3#$AE#$AB#$AE#$A2#$AE#$AA':';
        13 : R := ':'#$F2#$C7#$E8#$E6#$EC#$E4#$C7;
        14 : R := 'Titlu:';
      End;
    340 :
      Case Lg Of
        1 : R := 'Object title:';
        2 : R := 'Objekttitel:';
        3 : R := 'T'#$A1'tulo del objeto:';
        4 : R := 'Titolo dell'#39'oggetto:';
        5 : R := 'Titulli i objektit:';
        6 : R := 'T'#$A1'tulo do objeto:';
        7 : R := 'Objektets titel:';
        8 : R := 'Objektets titel:';
        9 : R := #$83'I'#$83'u'#$83'W'#$83'F'#$83'N'#$83'g'#$82#$CC#$83'^'#$83'C'#$83'g'#$83
        + #$8B':';
        10 : R := #$B6#$D4#$CF#$F3#$B1#$EA#$CC#$E2':';
        11 : R := #$B0#$B3#$C3#$BC' '#$C1#$A6#$B8#$F1':';
        12 : R := #$87#$A0#$A3#$AE#$AB#$AE#$A2#$AE#$AA' '#$AE#$A1#$EA#$A5#$AA#$E2#$A0':';
        13 : R := ':'#$F2#$C6#$A8#$E3#$E4#$C7' '#$F2#$C7#$E8#$E6#$D9;
        14 : R := 'Titlul obiectului:';
      End;
    341 :
      Case Lg Of
        1 : R := 'Towers of Hanoi';
        2 : R := 'T'#$81'rme von Hanoi';
        3 : R := 'Torres de Han'#$A2'i';
        4 : R := 'Torri di Hanoi';
        5 : R := 'Kullat e Hanoit';
        6 : R := 'Torres de Han'#$A2'i';
        7 : R := 'Tornen i Hanoi';
        8 : R := 'T'#$86'rnene i Hanoi';
        9 : R := #$83'n'#$83'm'#$83'C'#$82#$CC#$93#$83;
        10 : R := #$BA#$BA#$C5#$B5#$CB#$FE;
        11 : R := #$C7#$CF#$B3#$EB#$C0#$CC#$C0#$C7' '#$C5#$BE;
        12 : R := #$95#$A0#$AD#$AE#$A9#$E1#$AA#$A0#$EF' '#$A1#$A0#$E8#$AD#$EF;
        13 : R := #$FD#$E8#$E6#$A8#$E7' '#$AD#$C7#$D1#$C8#$C3;
        14 : R := 'Turnurile din Hanoi';
      End;
    342 :
      Case Lg Of
        1 : R := 'Language Translator';
        2 : R := 'Sprach'#$81'bersetzer';
        3 : R := 'Traductor de idiomas';
        4 : R := 'Traduttore di lingue';
        5 : R := 'P'#$89'rkthyes gjuh'#$89'sh';
        6 : R := 'Tradutor de idiomas';
        7 : R := 'Spr'#$86'k'#$94'vers'#$84'ttare';
        8 : R := 'Sprogovers'#$91'tter';
        9 : R := #$96'|'#$96#$F3#$83'c'#$81'['#$83#$8B;
        10 : R := #$D3#$EF#$D1#$D4#$B7#$AD#$D2#$EB#$C6#$F7;
        11 : R := #$BE#$F0#$BE#$EE' '#$B9#$F8#$BF#$AA#$B1#$E2;
        12 : R := #$8F#$A5#$E0#$A5#$A2#$AE#$A4#$E7#$A8#$AA;
        13 : R := #$AA#$A8#$F7#$E4#$E4#$C7' '#$EF#$CC#$D1#$CA#$E5;
        14 : R := 'Traduc'#$C7'tor de limbi';
      End;
    343 :
      Case Lg Of
        1 : R := 'Mouse Trap';
        2 : R := 'Mausefalle';
        3 : R := 'Ratonera';
        4 : R := 'Trappola per topi';
        5 : R := 'Kurthi i miut';
        6 : R := 'Ratoeira';
        7 : R := 'R'#$86'ttf'#$84'llan';
        8 : R := 'Musef'#$91'lden';
        9 : R := #$83'l'#$83'Y'#$83'~'#$95#$DF#$82#$E8;
        10 : R := #$B2#$B6#$CA#$F3#$C6#$F7;
        11 : R := #$C1#$E3#$B5#$A3;
        12 : R := #$8C#$EB#$E8#$A5#$AB#$AE#$A2#$AA#$A0;
        13 : R := #$F2#$C7#$D1#$C6#$E1#$E4#$C7' '#$C9#$CF#$EA#$D5#$E5;
        14 : R := 'Capcan'#$C7' '#$AD'oareci';
      End;
    344 :
      Case Lg Of
        1 : R := 'Too many windows open. Close one.';
        2 : R := 'Zu viele Fenster ge'#$94'ffnet. Schlie'#$E1'en Sie eines.';
        3 : R := 'Demasiadas ventanas abiertas. Cierre una.';
        4 : R := 'Troppe finestre aperte. Chiuderne una.';
        5 : R := 'Shum'#$89' dritare t'#$89' hapura. Mbyllni nj'#$89'.';
        6 : R := 'Demasiadas janelas abertas. Feche uma.';
        7 : R := 'F'#$94'r m'#$86'nga f'#$94'nster '#$94'ppna. St'#$84'ng ett.';
        8 : R := 'For mange vinduer '#$86'bne. Luk et.';
        9 : R := #$83'E'#$83'B'#$83#$93#$83'h'#$83'E'#$82#$AA#$91#$BD#$82#$B7#$82#$AC#$82
        + #$DC#$82#$B7#$81'B1 '#$82#$C2#$95#$C2#$82#$B6#$82#$C4#$82#$AD#$82#$BE#$82
        + #$B3#$82#$A2#$81'B';
        10 : R := #$B4#$F2#$BF#$AA#$B5#$C4#$B4#$B0#$BF#$DA#$B9#$FD#$B6#$E0#$A1#$A3#$C7#$EB
        + #$B9#$D8#$B1#$D5#$D2#$BB#$B8#$F6#$A1#$A3;
        11 : R := #$BF#$AD#$B8#$B0' '#$C3#$A2#$C0#$CC' '#$B3#$CA#$B9#$AB' '#$B8#$B9#$BD#$C0
        + #$B4#$CF#$B4#$D9'. '#$C7#$CF#$B3#$AA#$B8#$A6' '#$B4#$DD#$C0#$B8#$BD#$CA
        + #$BD#$C3#$BF#$C0'.';
        12 : R := #$8E#$E2#$AA#$E0#$EB#$E2#$AE' '#$E1#$AB#$A8#$E8#$AA#$AE#$AC' '#$AC#$AD#$AE
        + #$A3#$AE' '#$AE#$AA#$AE#$AD'. '#$87#$A0#$AA#$E0#$AE#$A9#$E2#$A5' '#$AE#$A4
        + #$AD#$AE'.';
        13 : R := '.'#$A8#$E7#$C7#$CF#$CD#$C7' '#$F8#$E4#$DA#$C3' .'#$C7#$CF#$CC' '#$C9#$D1
        + #$EA#$CB#$E3' '#$C9#$CD#$E8#$CA#$E1#$E5' '#$D0#$E1#$C7#$E8#$E6;
        14 : R := 'Prea multe ferestre deschise. '#$D7'nchide'#$EE'i una.';
      End;
    345 :
      Case Lg Of
        1 : R := 'Too many sessions: close a program.';
        2 : R := 'Zu viele Sitzungen: Programm schlie'#$E1'en.';
        3 : R := 'Demasiadas sesiones: cierre un programa.';
        4 : R := 'Troppe sessioni: chiudere un programma.';
        5 : R := 'Shum'#$89' seanca: mbyllni nj'#$89' program.';
        6 : R := 'Demasiadas sess'#$E4'es: feche um programa.';
        7 : R := 'F'#$94'r m'#$86'nga sessioner: st'#$84'ng ett program.';
        8 : R := 'For mange sessioner: luk et program.';
        9 : R := #$83'Z'#$83'b'#$83'V'#$83#$87#$83#$93#$82#$AA#$91#$BD#$82#$B7#$82#$AC#$82
        + #$DC#$82#$B7': '#$83'v'#$83#$8D#$83'O'#$83#$89#$83#$80#$82#$F0#$95#$C2#$82
        + #$B6#$82#$C4#$82#$AD#$82#$BE#$82#$B3#$82#$A2#$81'B';
        10 : R := #$BB#$E1#$BB#$B0#$B9#$FD#$B6#$E0': '#$C7#$EB#$B9#$D8#$B1#$D5#$D2#$BB#$B8
        + #$F6#$B3#$CC#$D0#$F2#$A1#$A3;
        11 : R := #$BC#$BC#$BC#$C7#$C0#$CC' '#$B3#$CA#$B9#$AB' '#$B8#$B9#$BD#$C0#$B4#$CF#$B4
        + #$D9': '#$C7#$C1#$B7#$CE#$B1#$D7#$B7#$A5#$C0#$BB' '#$B4#$DD#$C0#$B8#$BD
        + #$CA#$BD#$C3#$BF#$C0'.';
        12 : R := #$91#$AB#$A8#$E8#$AA#$AE#$AC' '#$AC#$AD#$AE#$A3#$AE' '#$E1#$A5#$A0#$AD#$E1
        + #$AE#$A2': '#$A7#$A0#$AA#$E0#$AE#$A9#$E2#$A5' '#$AF#$E0#$AE#$A3#$E0#$A0
        + #$AC#$AC#$E3'.';
        13 : R := '.'#$A8#$CC#$E5#$A8#$E6#$D1#$C8' '#$F8#$E4#$DA#$C3' :'#$C7#$CF#$CC' '#$C9
        + #$D1#$EA#$CB#$E3' '#$AA#$A8#$D3#$E4#$CC;
        14 : R := 'Prea multe sesiuni: '#$8C'nchide'#$EE'i un program.';
      End;
    346 :
      Case Lg Of
        1 : R := 'Trophies for';
        2 : R := 'Troph'#$84'en von';
        3 : R := 'Trofeos de';
        4 : R := 'Trofei di';
        5 : R := 'Trofet'#$89' e';
        6 : R := 'Trof'#$82'us de';
        7 : R := 'Trof'#$82'er f'#$94'r';
        8 : R := 'Trof'#$91'er for';
        9 : R := #$83'g'#$83#$8D#$83't'#$83'B'#$81'[';
        10 : R := #$BD#$B1#$B1#$AD;
        11 : R := #$C6#$AE#$B7#$CE#$C7#$C7;
        12 : R := #$92#$E0#$AE#$E4#$A5#$A8' '#$A8#$A3#$E0#$AE#$AA#$A0;
        13 : R := #$A9#$D9#$9E#$E4#$C7' '#$D2#$C6#$C7#$E8#$CC;
        14 : R := 'Trofee pentru';
      End;
    347 :
      Case Lg Of
        1 : R := 'A folder cannot be dropped into itself.';
        2 : R := 'Ein Ordner kann nicht in sich selbst abgelegt werden.';
        3 : R := 'Una carpeta no se puede soltar en s'#$A1' misma.';
        4 : R := 'Una cartella non pu'#$95' essere rilasciata in se stessa.';
        5 : R := 'Nj'#$89' dosje nuk mund t'#$89' l'#$89'shohet brenda vetes.';
        6 : R := 'Uma pasta n'#$C6'o pode ser largada dentro de si pr'#$A2'pria.';
        7 : R := 'En mapp kan inte sl'#$84'ppas i sig sj'#$84'lv.';
        8 : R := 'En mappe kan ikke slippes i sig selv.';
        9 : R := #$83't'#$83'H'#$83#$8B#$83'_'#$81'['#$82#$F0#$82#$BB#$82#$EA#$8E#$A9#$90
        + 'g'#$82#$CC#$92#$86#$82#$C9#$83'h'#$83#$8D#$83'b'#$83'v'#$82#$B7#$82#$E9
        + #$82#$B1#$82#$C6#$82#$CD#$82#$C5#$82#$AB#$82#$DC#$82#$B9#$82#$F1#$81'B';
        10 : R := #$B2#$BB#$C4#$DC#$BD#$AB#$CE#$C4#$BC#$FE#$BC#$D0#$B7#$C5#$B5#$BD#$C6#$E4
        + #$D7#$D4#$C9#$ED#$D6#$D0#$A1#$A3;
        11 : R := #$C6#$FA#$B4#$F5#$B8#$A6' '#$C0#$DA#$B1#$E2' '#$C0#$DA#$BD#$C5' '#$BE#$C8
        + #$BF#$A1' '#$B3#$F5#$C0#$BB' '#$BC#$F6' '#$BE#$F8#$BD#$C0#$B4#$CF#$B4#$D9
        + '.';
        12 : R := #$8F#$A0#$AF#$AA#$E3' '#$AD#$A5#$AB#$EC#$A7#$EF' '#$AF#$AE#$AC#$A5#$E1#$E2
        + #$A8#$E2#$EC' '#$A2' '#$E1#$A0#$AC#$E3' '#$E1#$A5#$A1#$EF'.';
        13 : R := '.'#$F3#$D3#$E1#$E6' '#$FB#$CE#$C7#$CF' '#$CF#$E4#$CC#$E5' '#$AA#$9E#$E1
        + #$C7' '#$F2#$E3#$E5#$EA' '#$9D;
        14 : R := 'Un dosar nu poate fi plasat '#$8C'n el '#$8C'nsu'#$AD'i.';
      End;
    348 :
      Case Lg Of
        1 : R := 'A drive can be neither moved nor copied; Ctrl+Shift creates a shortcut.';
        2 : R := 'Ein Laufwerk kann weder verschoben noch kopiert werden; Strg+Umschalt erstellt eine Verkn'#$81
        + 'pfung.';
        3 : R := 'Una unidad no se puede mover ni copiar; Ctrl+May'#$A3's crea un acceso directo.';
        4 : R := 'Un'#39'unit'#$85' non pu'#$95' essere n'#$82' spostata n'#$82' copiata; Ctrl+Maiusc crea un collegamento.';
        5 : R := 'Nj'#$89' disk nuk mund t'#$89' zhvendoset as t'#$89' kopjohet; Ctrl+Shift krijon nj'#$89
        + ' shkurtore.';
        6 : R := 'Uma unidade n'#$C6'o pode ser movida nem copiada; Ctrl+Shift cria um atalho.';
        7 : R := 'En enhet kan varken flyttas eller kopieras; Ctrl+Skift skapar en genv'#$84
        + 'g.';
        8 : R := 'Et drev kan hverken flyttes eller kopieres; Ctrl+Skift opretter en genvej.';
        9 : R := #$83'h'#$83#$89#$83'C'#$83'u'#$82#$CD#$88#$DA#$93#$AE#$82#$E0#$83'R'#$83
        + 's'#$81'['#$82#$E0#$82#$C5#$82#$AB#$82#$DC#$82#$B9#$82#$F1#$81'BCtrl+Shift '#$82
        + #$C5#$83'V'#$83#$87#$81'['#$83'g'#$83'J'#$83'b'#$83'g'#$82#$F0#$8D#$EC#$90
        + #$AC#$82#$B5#$82#$DC#$82#$B7#$81'B';
        10 : R := #$C7#$FD#$B6#$AF#$C6#$F7#$B2#$BB#$C4#$DC#$D2#$C6#$B6#$AF#$BB#$F2#$B8#$B4
        + #$D6#$C6#$A3#$BB'Ctrl+Shift '#$BF#$C9#$B4#$B4#$BD#$A8#$BF#$EC#$BD#$DD#$B7
        + #$BD#$CA#$BD#$A1#$A3;
        11 : R := #$B5#$E5#$B6#$F3#$C0#$CC#$BA#$EA#$B4#$C2' '#$C0#$CC#$B5#$BF#$C7#$CF#$B0
        + #$C5#$B3#$AA' '#$BA#$B9#$BB#$E7#$C7#$D2' '#$BC#$F6' '#$BE#$F8#$BD#$C0#$B4
        + #$CF#$B4#$D9'. Ctrl+Shift'#$B7#$CE' '#$B9#$D9#$B7#$CE' '#$B0#$A1#$B1#$E2
        + #$B8#$A6' '#$B8#$B8#$B5#$EC#$B4#$CF#$B4#$D9'.';
        12 : R := #$84#$A8#$E1#$AA' '#$AD#$A5#$AB#$EC#$A7#$EF' '#$AD#$A8' '#$AF#$A5#$E0#$A5
        + #$AC#$A5#$E1#$E2#$A8#$E2#$EC', '#$AD#$A8' '#$E1#$AA#$AE#$AF#$A8#$E0#$AE
        + #$A2#$A0#$E2#$EC'; Ctrl+Shift '#$E1#$AE#$A7#$A4#$A0#$A5#$E2' '#$EF#$E0#$AB
        + #$EB#$AA'.';
        13 : R := '.'#$C7#$D1#$A8#$D5#$CA#$CE#$C7' '#$C6#$D4#$E6#$EA' Ctrl+Shift '#$AC#$F3
        + #$CE#$D3#$E6' '#$E8#$C3' '#$BE#$C7#$D1#$E2#$C3' '#$FC#$D1#$CD#$E5' '#$FB
        + #$E2#$E6' '#$F2#$E3#$E5#$EA' '#$9D;
        14 : R := 'O unitate nu poate fi nici mutat'#$C7', nici copiat'#$C7'; Ctrl+Shift creeaz'#$C7
        + ' o scurt'#$C7'tur'#$C7'.';
      End;
    349 :
      Case Lg Of
        1 : R := 'UniPascal Administration';
        2 : R := 'UniPascal Administration';
        3 : R := 'UniPascal Administration';
        4 : R := 'UniPascal Administration';
        5 : R := 'UniPascal Administration';
        6 : R := 'UniPascal Administration';
        7 : R := 'UniPascal Administration';
        8 : R := 'UniPascal Administration';
        9 : R := 'UniPascal '#$8A#$C7#$97#$9D;
        10 : R := 'UniPascal '#$B9#$DC#$C0#$ED;
        11 : R := 'UniPascal '#$B0#$FC#$B8#$AE;
        12 : R := 'UniPascal Administration';
        13 : R := 'UniPascal Administration';
        14 : R := 'UniPascal Administration';
      End;
    350 :
      Case Lg Of
        1 : R := 'Use the Task Manager to close an';
        2 : R := 'Verwenden Sie den Task-Manager, um eine';
        3 : R := 'Use el Administrador de tareas para cerrar';
        4 : R := 'Usare Gestione attivit'#$85' per chiudere';
        5 : R := 'P'#$89'rdorni Menaxherin e detyrave p'#$89'r t'#$89' mbyllur';
        6 : R := 'Use o Gestor de tarefas para fechar uma';
        7 : R := 'Anv'#$84'nd Aktivitetshanteraren f'#$94'r att avsluta';
        8 : R := 'Brug Joblisten til at lukke et program,';
        9 : R := #$89#$9E#$93#$9A#$82#$B5#$82#$C8#$82#$A2#$83'A'#$83'v'#$83#$8A#$83'P'#$81
        + '['#$83'V'#$83#$87#$83#$93#$82#$F0#$95#$C2#$82#$B6#$82#$E9#$82#$C9#$82#$CD;
        10 : R := #$C7#$EB#$CA#$B9#$D3#$C3#$C8#$CE#$CE#$F1#$B9#$DC#$C0#$ED#$C6#$F7#$B9#$D8
        + #$B1#$D5;
        11 : R := #$C0#$C0#$B4#$E4#$C7#$CF#$C1#$F6' '#$BE#$CA#$B4#$C2' '#$C0#$C0#$BF#$EB' '#$C7
        + #$C1#$B7#$CE#$B1#$D7#$B7#$A5#$C0#$BB' '#$B4#$DD#$C0#$B8#$B7#$C1#$B8#$E9;
        12 : R := #$88#$E1#$AF#$AE#$AB#$EC#$A7#$E3#$A9#$E2#$A5' '#$84#$A8#$E1#$AF#$A5#$E2
        + #$E7#$A5#$E0' '#$A7#$A0#$A4#$A0#$E7', '#$E7#$E2#$AE#$A1#$EB' '#$A7#$A0#$AA
        + #$E0#$EB#$E2#$EC;
        13 : R := #$F8#$9E#$DA#$9D' '#$EF#$A8#$F4#$E5#$E4#$C7' '#$C9#$D1#$C7#$CF#$C7' '#$EF
        + #$CF#$CE#$CA#$D3#$C7;
        14 : R := #$D7'nchide'#$EE'i cu Managerul de activit'#$C7#$EE'i o';
      End;
    351 :
      Case Lg Of
        1 : R := 'VCCTL - Cement and Concrete';
        2 : R := 'VCCTL - Zement und Beton';
        3 : R := 'VCCTL - Cemento y hormig'#$A2'n';
        4 : R := 'VCCTL - Cemento e calcestruzzo';
        5 : R := 'VCCTL - '#$80'imento dhe beton';
        6 : R := 'VCCTL - Cimento e bet'#$C6'o';
        7 : R := 'VCCTL - Cement och betong';
        8 : R := 'VCCTL - Cement og beton';
        9 : R := 'VCCTL - '#$83'Z'#$83#$81#$83#$93#$83'g'#$82#$C6#$83'R'#$83#$93#$83'N'#$83
        + #$8A#$81'['#$83'g';
        10 : R := 'VCCTL - '#$CB#$AE#$C4#$E0#$D3#$EB#$BB#$EC#$C4#$FD#$CD#$C1;
        11 : R := 'VCCTL - '#$BD#$C3#$B8#$E0#$C6#$AE#$BF#$CD' '#$C4#$DC#$C5#$A9#$B8#$AE#$C6
        + #$AE;
        12 : R := 'VCCTL - '#$96#$A5#$AC#$A5#$AD#$E2' '#$A8' '#$A1#$A5#$E2#$AE#$AD;
        13 : R := #$C9#$E6#$A8#$D3#$D1#$CE#$E4#$C7#$E8' '#$AA#$E6#$E5#$D3#$9D#$C7' - VCCTL';
        14 : R := 'VCCTL - Ciment '#$AD'i beton';
      End;
    352 :
      Case Lg Of
        1 : R := 'Lock Computer';
        2 : R := 'Computer sperren';
        3 : R := 'Bloquear equipo';
        4 : R := 'Blocca computer';
        5 : R := 'Ky'#$87' kompjuterin';
        6 : R := 'Bloquear o computador';
        7 : R := 'L'#$86's datorn';
        8 : R := 'L'#$86's computeren';
        9 : R := #$83'R'#$83#$93#$83's'#$83#$85#$81'['#$83'^'#$81'['#$82#$CC#$83#$8D#$83
        + 'b'#$83'N';
        10 : R := #$CB#$F8#$B6#$A8#$BC#$C6#$CB#$E3#$BB#$FA;
        11 : R := #$C4#$C4#$C7#$BB#$C5#$CD' '#$C0#$E1#$B1#$DD;
        12 : R := #$87#$A0#$A1#$AB#$AE#$AA#$A8#$E0#$AE#$A2#$A0#$E2#$EC' '#$AA#$AE#$AC#$AF
        + #$EC#$EE#$E2#$A5#$E0;
        13 : R := #$A9#$E8#$D3#$A8#$CD#$E4#$C7' '#$FB#$E1#$E2;
        14 : R := 'Blocare computer';
      End;
    353 :
      Case Lg Of
        1 : R := 'Green';
        2 : R := 'Gr'#$81'n';
        3 : R := 'Verde';
        4 : R := 'Verde';
        5 : R := 'E gjelb'#$89'r';
        6 : R := 'Verde';
        7 : R := 'Gr'#$94'n';
        8 : R := 'Gr'#$9B'n';
        9 : R := #$97#$CE;
        10 : R := #$C2#$CC#$C9#$AB;
        11 : R := #$C3#$CA#$B7#$CF;
        12 : R := #$87#$A5#$AB#$A5#$AD#$EB#$A9;
        13 : R := #$D1#$D6#$CE#$C3;
        14 : R := 'Verde';
      End;
    354 :
      Case Lg Of
        1 : R := 'Dark Green';
        2 : R := 'Dunkelgr'#$81'n';
        3 : R := 'Verde oscuro';
        4 : R := 'Verde scuro';
        5 : R := 'Gjelb'#$89'r e err'#$89't';
        6 : R := 'Verde escuro';
        7 : R := 'M'#$94'rkgr'#$94'n';
        8 : R := 'M'#$9B'rkegr'#$9B'n';
        9 : R := #$94'Z'#$82#$A2#$97#$CE;
        10 : R := #$C9#$EE#$C2#$CC#$C9#$AB;
        11 : R := #$C1#$F8#$C7#$D1' '#$C3#$CA#$B7#$CF;
        12 : R := #$92#$A5#$AC#$AD#$AE'-'#$A7#$A5#$AB#$A5#$AD#$EB#$A9;
        13 : R := #$F2#$E3#$C7#$CF' '#$D1#$D6#$CE#$C3;
        14 : R := 'Verde '#$8C'nchis';
      End;
    355 :
      Case Lg Of
        1 : R := 'Virtualization';
        2 : R := 'Virtualisierung';
        3 : R := 'Virtualizaci'#$A2'n';
        4 : R := 'Virtualizzazione';
        5 : R := 'Virtualizimi';
        6 : R := 'Virtualiza'#$87#$C6'o';
        7 : R := 'Virtualisering';
        8 : R := 'Virtualisering';
        9 : R := #$89#$BC#$91'z'#$89#$BB;
        10 : R := #$D0#$E9#$C4#$E2#$BB#$AF;
        11 : R := #$B0#$A1#$BB#$F3#$C8#$AD;
        12 : R := #$82#$A8#$E0#$E2#$E3#$A0#$AB#$A8#$A7#$A0#$E6#$A8#$EF;
        13 : R := #$C9#$EA#$D6#$C7#$D1#$CA#$E1#$9D#$C7' '#$C9#$A8#$E3#$A8#$CD#$E5#$E4#$C7;
        14 : R := 'Virtualizare';
      End;
    356 :
      Case Lg Of
        1 : R := 'Image Viewer';
        2 : R := 'Bildbetrachter';
        3 : R := 'Visor de im'#$A0'genes';
        4 : R := 'Visualizzatore immagini';
        5 : R := 'Shikues imazhesh';
        6 : R := 'Visualizador de imagens';
        7 : R := 'Bildvisare';
        8 : R := 'Billedfremviser';
        9 : R := #$89#$E6#$91#$9C#$83'r'#$83#$85#$81'['#$83'A'#$81'[';
        10 : R := #$CD#$BC#$CF#$F1#$B2#$E9#$BF#$B4#$C6#$F7;
        11 : R := #$C0#$CC#$B9#$CC#$C1#$F6' '#$BA#$E4#$BE#$EE;
        12 : R := #$8F#$E0#$AE#$E1#$AC#$AE#$E2#$E0' '#$A8#$A7#$AE#$A1#$E0#$A0#$A6#$A5#$AD
        + #$A8#$A9;
        13 : R := #$D1#$E8#$D5#$E4#$C7' '#$EB#$D1#$A8#$D9;
        14 : R := 'Vizor de imagini';
      End;
    357 :
      Case Lg Of
        1 : R := 'Video Viewer';
        2 : R := 'Videobetrachter';
        3 : R := 'Visor de v'#$A1'deo';
        4 : R := 'Visualizzatore video';
        5 : R := 'Shikues videosh';
        6 : R := 'Visualizador de v'#$A1'deo';
        7 : R := 'Videovisare';
        8 : R := 'Videofremviser';
        9 : R := #$83'r'#$83'f'#$83'I'#$81'E'#$83'r'#$83#$85#$81'['#$83'A'#$81'[';
        10 : R := #$CA#$D3#$C6#$B5#$B2#$E9#$BF#$B4#$C6#$F7;
        11 : R := #$BA#$F1#$B5#$F0#$BF#$C0' '#$BA#$E4#$BE#$EE;
        12 : R := #$8F#$E0#$AE#$E1#$AC#$AE#$E2#$E0' '#$A2#$A8#$A4#$A5#$AE;
        13 : R := #$E8#$EA#$CF#$EA#$E1#$E4#$C7' '#$EB#$D1#$A8#$D9;
        14 : R := 'Vizor video';
      End;
    358 :
      Case Lg Of
        1 : R := 'Visual Pascal';
        2 : R := 'Visual Pascal';
        3 : R := 'Visual Pascal';
        4 : R := 'Visual Pascal';
        5 : R := 'Visual Pascal';
        6 : R := 'Visual Pascal';
        7 : R := 'Visual Pascal';
        8 : R := 'Visual Pascal';
        9 : R := 'Visual Pascal';
        10 : R := 'Visual Pascal';
        11 : R := 'Visual Pascal';
        12 : R := 'Visual Pascal';
        13 : R := 'Visual Pascal';
        14 : R := 'Visual Pascal';
      End;
    359 :
      Case Lg Of
        1 : R := 'Tracking speed';
        2 : R := 'Zeigergeschwindigkeit';
        3 : R := 'Velocidad del puntero';
        4 : R := 'Velocit'#$85' del puntatore';
        5 : R := 'Shpejt'#$89'sia e l'#$89'vizjes';
        6 : R := 'Velocidade de desloca'#$87#$C6'o';
        7 : R := 'R'#$94'relsehastighet';
        8 : R := 'Bev'#$91'gelseshastighed';
        9 : R := #$88#$DA#$93#$AE#$91#$AC#$93'x';
        10 : R := #$D2#$C6#$B6#$AF#$CB#$D9#$B6#$C8;
        11 : R := #$C0#$CC#$B5#$BF' '#$BC#$D3#$B5#$B5;
        12 : R := #$91#$AA#$AE#$E0#$AE#$E1#$E2#$EC' '#$AF#$A5#$E0#$A5#$AC#$A5#$E9#$A5#$AD
        + #$A8#$EF;
        13 : R := #$C9#$E3#$D1#$CD#$E4#$C7' '#$C9#$D9#$D1#$D3;
        14 : R := 'Vitez'#$C7' de deplasare';
      End;
    360 :
      Case Lg Of
        1 : R := 'Viv'#$82'o';
        2 : R := 'Viv'#$82'o';
        3 : R := 'Viv'#$82'o';
        4 : R := 'Viv'#$82'o';
        5 : R := 'Viv'#$82'o';
        6 : R := 'Viv'#$82'o';
        7 : R := 'Viv'#$82'o';
        8 : R := 'Viv'#$82'o';
        9 : R := 'Viveo';
        10 : R := 'Viveo';
        11 : R := 'Viveo';
        12 : R := 'Viveo';
        13 : R := 'Viveo';
        14 : R := 'Viv'#$82'o';
      End;
    361 :
      Case Lg Of
        1 : R := 'Web Developer';
        2 : R := 'Web Developer';
        3 : R := 'Web Developer';
        4 : R := 'Web Developer';
        5 : R := 'Web Developer';
        6 : R := 'Web Developer';
        7 : R := 'Web Developer';
        8 : R := 'Web Developer';
        9 : R := 'Web Developer';
        10 : R := 'Web Developer';
        11 : R := 'Web Developer';
        12 : R := 'Web Developer';
        13 : R := 'Web Developer';
        14 : R := 'Web Developer';
      End;
    362 :
      Case Lg Of
        1 : R := 'WorDium';
        2 : R := 'WorDium';
        3 : R := 'WorDium';
        4 : R := 'WorDium';
        5 : R := 'WorDium';
        6 : R := 'WorDium';
        7 : R := 'WorDium';
        8 : R := 'WorDium';
        9 : R := 'WorDium';
        10 : R := 'WorDium';
        11 : R := 'WorDium';
        12 : R := 'WorDium';
        13 : R := 'WorDium';
        14 : R := 'WorDium';
      End;
    363 :
      Case Lg Of
        1 : R := 'Workplace Shell';
        2 : R := 'Workplace Shell';
        3 : R := 'Workplace Shell';
        4 : R := 'Workplace Shell';
        5 : R := 'Workplace Shell';
        6 : R := 'Workplace Shell';
        7 : R := 'Workplace Shell';
        8 : R := 'Workplace Shell';
        9 : R := 'Workplace Shell';
        10 : R := 'Workplace Shell';
        11 : R := 'Workplace Shell';
        12 : R := 'Workplace Shell';
        13 : R := 'Workplace Shell';
        14 : R := 'Workplace Shell';
      End;
    364 :
      Case Lg Of
        1 : R := 'Xiangqi';
        2 : R := 'Xiangqi';
        3 : R := 'Xiangqi';
        4 : R := 'Xiangqi';
        5 : R := 'Xiangqi';
        6 : R := 'Xiangqi';
        7 : R := 'Xiangqi';
        8 : R := 'Xiangqi';
        9 : R := #$83'V'#$83#$83#$83#$93#$83'`'#$81'[';
        10 : R := #$D6#$D0#$B9#$FA#$CF#$F3#$C6#$E5;
        11 : R := #$BC#$A7#$C4#$A1;
        12 : R := #$91#$EF#$AD#$E6#$A8;
        13 : R := #$F6#$D4#$CA#$F7#$E6#$A8#$EA#$D4;
        14 : R := 'Xiangqi';
      End;
    365 :
      Case Lg Of
        1 : R := 'Yahtzee';
        2 : R := 'Yahtzee';
        3 : R := 'Yahtzee';
        4 : R := 'Yahtzee';
        5 : R := 'Yahtzee';
        6 : R := 'Yahtzee';
        7 : R := 'Yahtzee';
        8 : R := 'Yahtzee';
        9 : R := #$83#$84#$83'b'#$83'c'#$83'B'#$81'[';
        10 : R := #$BF#$EC#$CD#$A7#$F7#$BB#$D7#$D3;
        11 : R := #$BE#$DF#$C2#$EE;
        12 : R := #$9F#$E5#$E2#$A7#$A8;
        13 : R := #$FD#$D2#$CA#$A8#$EA;
        14 : R := 'Yahtzee';
      End;
    366 :
      Case Lg Of
        1 : R := 'Zero C# Developer';
        2 : R := 'Zero C# Developer';
        3 : R := 'Zero C# Developer';
        4 : R := 'Zero C# Developer';
        5 : R := 'Zero C# Developer';
        6 : R := 'Zero C# Developer';
        7 : R := 'Zero C# Developer';
        8 : R := 'Zero C# Developer';
        9 : R := 'Zero C# Developer';
        10 : R := 'Zero C# Developer';
        11 : R := 'Zero C# Developer';
        12 : R := 'Zero C# Developer';
        13 : R := 'Zero C# Developer';
        14 : R := 'Zero C# Developer';
      End;
    367 :
      Case Lg Of
        1 : R := 'Zero QBasic';
        2 : R := 'Zero QBasic';
        3 : R := 'Zero QBasic';
        4 : R := 'Zero QBasic';
        5 : R := 'Zero QBasic';
        6 : R := 'Zero QBasic';
        7 : R := 'Zero QBasic';
        8 : R := 'Zero QBasic';
        9 : R := 'Zero QBasic';
        10 : R := 'Zero QBasic';
        11 : R := 'Zero QBasic';
        12 : R := 'Zero QBasic';
        13 : R := 'Zero QBasic';
        14 : R := 'Zero QBasic';
      End;
    368 :
      Case Lg Of
        1 : R := 'Leading zero (0.5)';
        2 : R := 'F'#$81'hrende Null (0,5)';
        3 : R := 'Cero a la izquierda (0,5)';
        4 : R := 'Zero iniziale (0,5)';
        5 : R := 'Zero para presjes (0,5)';
        6 : R := 'Zero antes da v'#$A1'rgula (0,5)';
        7 : R := 'Nolla f'#$94're decimaltecknet (0,5)';
        8 : R := 'Nul f'#$9B'r kommaet (0,5)';
        9 : R := #$8F#$AC#$90#$94#$93'_'#$82#$CC#$91'O'#$82#$C9' 0 (0.5)';
        10 : R := #$D0#$A1#$CA#$FD#$B5#$E3#$C7#$B0#$BC#$D3#$C1#$E3' (0.5)';
        11 : R := #$BC#$D2#$BC#$F6#$C1#$A1' '#$BE#$D5#$BF#$A1' 0 '#$C7#$A5#$BD#$C3'(0.5)';
        12 : R := #$8D#$AE#$AB#$EC' '#$AF#$A5#$E0#$A5#$A4' '#$A7#$A0#$AF#$EF#$E2#$AE#$A9' (0,5)';
        13 : R := '(0,5) '#$C9#$E4#$D5#$A8#$E1#$E4#$C7' '#$FB#$C8#$E2' '#$D1#$E1#$D5;
        14 : R := 'Zero ini'#$EE'ial (0,5)';
      End;
    369 :
      Case Lg Of
        1 : R := 'ZeroSpace';
        2 : R := 'ZeroSpace';
        3 : R := 'ZeroSpace';
        4 : R := 'ZeroSpace';
        5 : R := 'ZeroSpace';
        6 : R := 'ZeroSpace';
        7 : R := 'ZeroSpace';
        8 : R := 'ZeroSpace';
        9 : R := 'ZeroSpace';
        10 : R := 'ZeroSpace';
        11 : R := 'ZeroSpace';
        12 : R := 'ZeroSpace';
        13 : R := 'ZeroSpace';
        14 : R := 'ZeroSpace';
      End;
    370 :
      Case Lg Of
        1 : R := 'show the existing window';
        2 : R := 'vorhandenes Fenster anzeigen';
        3 : R := 'mostrar la ventana existente';
        4 : R := 'mostra la finestra esistente';
        5 : R := 'shfaq dritaren ekzistuese';
        6 : R := 'mostrar a janela existente';
        7 : R := 'visa det befintliga f'#$94'nstret';
        8 : R := 'vis det eksisterende vindue';
        9 : R := #$8A#$F9#$91#$B6#$82#$CC#$83'E'#$83'B'#$83#$93#$83'h'#$83'E'#$82#$F0#$95
        + '\'#$8E#$A6;
        10 : R := #$CF#$D4#$CA#$BE#$CF#$D6#$D3#$D0#$B4#$B0#$BF#$DA;
        11 : R := #$B1#$E2#$C1#$B8' '#$C3#$A2' '#$C7#$A5#$BD#$C3;
        12 : R := #$AF#$AE#$AA#$A0#$A7#$A0#$E2#$EC' '#$AE#$E2#$AA#$E0#$EB#$E2#$AE#$A5' '#$AE
        + #$AA#$AD#$AE;
        13 : R := #$C9#$CF#$E8#$CC#$E8#$E5#$E4#$C7' '#$C9#$D0#$E1#$A8#$E6#$E4#$C7' '#$EB#$D1
        + #$D9;
        14 : R := 'afi'#$AD'eaz'#$C7' fereastra existent'#$C7;
      End;
    371 :
      Case Lg Of
        1 : R := 'add a number to the name';
        2 : R := 'Nummer an den Namen anh'#$84'ngen';
        3 : R := 'a'#$A4'adir un n'#$A3'mero al nombre';
        4 : R := 'aggiungi un numero al nome';
        5 : R := 'shto nj'#$89' num'#$89'r te emri';
        6 : R := 'juntar um n'#$A3'mero ao nome';
        7 : R := 'l'#$84'gg till ett nummer i namnet';
        8 : R := 'f'#$9B'j et nummer til navnet';
        9 : R := #$96#$BC#$91'O'#$82#$C9#$94#$D4#$8D#$86#$82#$F0#$95't'#$82#$AF#$82#$E9;
        10 : R := #$D4#$DA#$C3#$FB#$B3#$C6#$BA#$F3#$CC#$ED#$BC#$D3#$B1#$E0#$BA#$C5;
        11 : R := #$C0#$CC#$B8#$A7#$BF#$A1' '#$B9#$F8#$C8#$A3' '#$C3#$DF#$B0#$A1;
        12 : R := #$A4#$AE#$A1#$A0#$A2#$A8#$E2#$EC' '#$AD#$AE#$AC#$A5#$E0' '#$AA' '#$A8#$AC
        + #$A5#$AD#$A8;
        13 : R := #$EF#$D3#$9D#$C7' '#$F5#$E4#$C7' '#$EF#$E2#$D1' '#$C9#$E1#$A8#$D6#$C7;
        14 : R := 'adaug'#$C7' un num'#$C7'r la nume';
      End;
    372 :
      Case Lg Of
        1 : R := 'application that is not responding.';
        2 : R := 'nicht reagierende Anwendung zu beenden.';
        3 : R := 'una aplicaci'#$A2'n que no responde.';
        4 : R := 'un'#39'applicazione che non risponde.';
        5 : R := 'nj'#$89' aplikacion q'#$89' nuk p'#$89'rgjigjet.';
        6 : R := 'aplica'#$87#$C6'o que n'#$C6'o responde.';
        7 : R := 'ett program som inte svarar.';
        8 : R := 'der ikke svarer.';
        9 : R := #$83'^'#$83'X'#$83'N'#$83'}'#$83'l'#$81'['#$83'W'#$83#$83#$81'['#$82#$F0
        + #$8E'g'#$97'p'#$82#$B5#$82#$C4#$82#$AD#$82#$BE#$82#$B3#$82#$A2#$81'B';
        10 : R := #$C3#$BB#$D3#$D0#$CF#$EC#$D3#$A6#$B5#$C4#$D3#$A6#$D3#$C3#$B3#$CC#$D0#$F2
        + #$A1#$A3;
        11 : R := #$C0#$DB#$BE#$F7' '#$B0#$FC#$B8#$AE#$C0#$DA#$B8#$A6' '#$BB#$E7#$BF#$EB#$C7
        + #$CF#$BD#$CA#$BD#$C3#$BF#$C0'.';
        12 : R := #$AF#$E0#$A8#$AB#$AE#$A6#$A5#$AD#$A8#$A5', '#$AA#$AE#$E2#$AE#$E0#$AE#$A5
        + ' '#$AD#$A5' '#$AE#$E2#$A2#$A5#$E7#$A0#$A5#$E2'.';
        13 : R := '.'#$A9#$EA#$CC#$CA#$D3#$EA' '#$9D' '#$F8#$EA#$C8#$D7#$CA;
        14 : R := 'aplica'#$EE'ie care nu r'#$C7'spunde.';
      End;
    373 :
      Case Lg Of
        1 : R := 'none';
        2 : R := 'keines';
        3 : R := 'ninguno';
        4 : R := 'nessuno';
        5 : R := 'asnj'#$89;
        6 : R := 'nenhum';
        7 : R := 'inget';
        8 : R := 'ingen';
        9 : R := #$82#$C8#$82#$B5;
        10 : R := #$CE#$DE;
        11 : R := #$BE#$F8#$C0#$BD;
        12 : R := #$AD#$A5#$E2;
        13 : R := #$C1#$F6#$D4' '#$9D;
        14 : R := 'niciunul';
      End;
    374 :
      Case Lg Of
        1 : R := 'warn and do not create the object';
        2 : R := 'warnen und Objekt nicht erstellen';
        3 : R := 'avisar y no crear el objeto';
        4 : R := 'avvisa e non creare l'#39'oggetto';
        5 : R := 'paralajm'#$89'ro dhe mos krijo objektin';
        6 : R := 'avisar e n'#$C6'o criar o objeto';
        7 : R := 'varna och skapa inte objektet';
        8 : R := 'advar og opret ikke objektet';
        9 : R := #$8C'x'#$8D#$90#$82#$B5#$82#$C4#$83'I'#$83'u'#$83'W'#$83'F'#$83'N'#$83'g'#$82
        + #$F0#$8D#$EC#$90#$AC#$82#$B5#$82#$C8#$82#$A2;
        10 : R := #$BE#$AF#$B8#$E6#$C7#$D2#$B2#$BB#$B4#$B4#$BD#$A8#$B6#$D4#$CF#$F3;
        11 : R := #$B0#$E6#$B0#$ED#$C7#$CF#$B0#$ED' '#$B0#$B3#$C3#$BC#$B8#$A6' '#$B8#$B8#$B5
        + #$E9#$C1#$F6' '#$BE#$CA#$C0#$BD;
        12 : R := #$AF#$E0#$A5#$A4#$E3#$AF#$E0#$A5#$A4#$A8#$E2#$EC' '#$A8' '#$AD#$A5' '#$E1
        + #$AE#$A7#$A4#$A0#$A2#$A0#$E2#$EC;
        13 : R := #$F2#$C6#$A8#$E3#$E4#$C7' '#$C1#$A8#$D4#$E6#$C7' '#$EF#$CF#$D9#$E8' '#$D1
        + #$EA#$D0#$CD#$CA#$E4#$C7;
        14 : R := 'avertizeaz'#$C7' '#$AD'i nu crea obiectul';
      End;
    375 :
      Case Lg Of
        1 : R := 'white, black border';
        2 : R := 'wei'#$E1', schwarzer Rand';
        3 : R := 'blanco, borde negro';
        4 : R := 'bianco, bordo nero';
        5 : R := 'i bardh'#$89', buz'#$89' e zez'#$89;
        6 : R := 'branco, contorno preto';
        7 : R := 'vit, svart kant';
        8 : R := 'hvid, sort kant';
        9 : R := #$94#$92#$81'A'#$8D#$95#$98'g';
        10 : R := #$B0#$D7#$C9#$AB#$A3#$AC#$BA#$DA#$B1#$DF;
        11 : R := #$C8#$F2#$BB#$F6', '#$B0#$CB#$C0#$BA' '#$C5#$D7#$B5#$CE#$B8#$AE;
        12 : R := #$A1#$A5#$AB#$EB#$A9', '#$E7#$A5#$E0#$AD#$A0#$EF' '#$AA#$A0#$A9#$AC#$A0;
        13 : R := #$C1#$C7#$CF#$E8#$D3' '#$C9#$E1#$A8#$CD' '#$AC#$EB#$EA#$C8#$C3;
        14 : R := 'alb, margine neagr'#$C7;
      End;
    376 :
      Case Lg Of
        1 : R := 'button 1 only';
        2 : R := 'nur Taste 1';
        3 : R := 'solo bot'#$A2'n 1';
        4 : R := 'solo pulsante 1';
        5 : R := 'vet'#$89'm butoni 1';
        6 : R := 's'#$A2' o bot'#$C6'o 1';
        7 : R := 'endast knapp 1';
        8 : R := 'kun knap 1';
        9 : R := #$83'{'#$83'^'#$83#$93' 1 '#$82#$CC#$82#$DD;
        10 : R := #$BD#$F6#$B0#$B4#$C5#$A5' 1';
        11 : R := #$B9#$F6#$C6#$B0' 1'#$B8#$B8;
        12 : R := #$E2#$AE#$AB#$EC#$AA#$AE' '#$AA#$AD#$AE#$AF#$AA#$A0' 1';
        13 : R := #$D7#$E2#$E1' 1 '#$D1#$D2#$E4#$C7;
        14 : R := 'doar butonul 1';
      End;
    377 :
      Case Lg Of
        1 : R := 'button 2 (and button 1)';
        2 : R := 'Taste 2 (und Taste 1)';
        3 : R := 'bot'#$A2'n 2 (y bot'#$A2'n 1)';
        4 : R := 'pulsante 2 (e pulsante 1)';
        5 : R := 'butoni 2 (dhe butoni 1)';
        6 : R := 'bot'#$C6'o 2 (e bot'#$C6'o 1)';
        7 : R := 'knapp 2 (och knapp 1)';
        8 : R := 'knap 2 (og knap 1)';
        9 : R := #$83'{'#$83'^'#$83#$93' 2 ('#$82#$A8#$82#$E6#$82#$D1#$83'{'#$83'^'#$83#$93
        + ' 1)';
        10 : R := #$B0#$B4#$C5#$A5' 2 ('#$BC#$B0#$B0#$B4#$C5#$A5' 1)';
        11 : R := #$B9#$F6#$C6#$B0' 2('#$B9#$D7' '#$B9#$F6#$C6#$B0' 1)';
        12 : R := #$AA#$AD#$AE#$AF#$AA#$A0' 2 ('#$A8' '#$AA#$AD#$AE#$AF#$AA#$A0' 1)';
        13 : R := '(1 '#$D1#$D2#$E4#$C7#$E8') 2 '#$D1#$D2#$E4#$C7;
        14 : R := 'butonul 2 ('#$AD'i butonul 1)';
      End;
    378 :
      Case Lg Of
        1 : R := 'swapped buttons (left-handed)';
        2 : R := 'vertauschte Tasten (Linksh'#$84'nder)';
        3 : R := 'botones invertidos (zurdo)';
        4 : R := 'pulsanti invertiti (mancino)';
        5 : R := 'butonat e k'#$89'mbyer (m'#$89'ngjarash)';
        6 : R := 'bot'#$E4'es invertidos (canhoto)';
        7 : R := 'omkastade knappar (v'#$84'nsterh'#$84'nt)';
        8 : R := 'ombyttede knapper (venstreh'#$86'ndet)';
        9 : R := #$83'{'#$83'^'#$83#$93#$82#$F0#$93#$FC#$82#$EA#$91#$D6#$82#$A6#$82#$E9' ('#$8D
        + #$B6#$97#$98#$82#$AB')';
        10 : R := #$BD#$BB#$BB#$BB#$B0#$B4#$C5#$A5' ('#$D7#$F3#$CA#$D6')';
        11 : R := #$B9#$F6#$C6#$B0' '#$B9#$D9#$B2#$D9#$B1#$E2'('#$BF#$DE#$BC#$D5#$C0#$E2#$C0
        + #$CC')';
        12 : R := #$AA#$AD#$AE#$AF#$AA#$A8' '#$AF#$AE#$AC#$A5#$AD#$EF#$AD#$EB' ('#$AB#$A5
        + #$A2#$E8#$A0')';
        13 : R := '('#$D1#$D3#$D9#$C3') '#$C9#$D3#$E8#$E3#$EC#$E5' '#$D1#$C7#$D1#$D2#$C3;
        14 : R := 'butoane inversate (st'#$83'ngaci)';
      End;
    379 :
      Case Lg Of
        1 : R := 'button 2 click';
        2 : R := 'Klick mit Taste 2';
        3 : R := 'clic del bot'#$A2'n 2';
        4 : R := 'clic del pulsante 2';
        5 : R := 'klikim i butonit 2';
        6 : R := 'clique do bot'#$C6'o 2';
        7 : R := 'klick med knapp 2';
        8 : R := 'klik med knap 2';
        9 : R := #$83'{'#$83'^'#$83#$93' 2 '#$82#$CC#$83'N'#$83#$8A#$83'b'#$83'N';
        10 : R := #$B5#$A5#$BB#$F7#$B0#$B4#$C5#$A5' 2';
        11 : R := #$B9#$F6#$C6#$B0' 2 '#$C5#$AC#$B8#$AF;
        12 : R := #$E9#$A5#$AB#$E7#$AE#$AA' '#$AA#$AD#$AE#$AF#$AA#$AE#$A9' 2';
        13 : R := '2 '#$D1#$D2#$E4#$C7' '#$D1#$E2#$E6;
        14 : R := 'clic pe butonul 2';
      End;
    380 :
      Case Lg Of
        1 : R := 'button 3 click (middle)';
        2 : R := 'Klick mit Taste 3 (Mitte)';
        3 : R := 'clic del bot'#$A2'n 3 (central)';
        4 : R := 'clic del pulsante 3 (centrale)';
        5 : R := 'klikim i butonit 3 (n'#$89' mes)';
        6 : R := 'clique do bot'#$C6'o 3 (meio)';
        7 : R := 'klick med knapp 3 (mitten)';
        8 : R := 'klik med knap 3 (midterste)';
        9 : R := #$83'{'#$83'^'#$83#$93' 3 ('#$92#$86#$89#$9B') '#$82#$CC#$83'N'#$83#$8A
        + #$83'b'#$83'N';
        10 : R := #$B5#$A5#$BB#$F7#$B0#$B4#$C5#$A5' 3 ('#$D6#$D0#$BC#$FC')';
        11 : R := #$B9#$F6#$C6#$B0' 3('#$B0#$A1#$BF#$EE#$B5#$A5') '#$C5#$AC#$B8#$AF;
        12 : R := #$E9#$A5#$AB#$E7#$AE#$AA' '#$AA#$AD#$AE#$AF#$AA#$AE#$A9' 3 ('#$E1#$E0#$A5
        + #$A4#$AD#$A5#$A9')';
        13 : R := '('#$D7#$D3#$E8#$99#$C7') 3 '#$D1#$D2#$E4#$C7' '#$D1#$E2#$E6;
        14 : R := 'clic pe butonul 3 (mijloc)';
      End;
    381 :
      Case Lg Of
        1 : R := 'button 1 double-click on the desktop';
        2 : R := 'Doppelklick mit Taste 1 auf den Desktop';
        3 : R := 'doble clic del bot'#$A2'n 1 en el escritorio';
        4 : R := 'doppio clic del pulsante 1 sulla scrivania';
        5 : R := 'klikim i dyfisht'#$89' i butonit 1 n'#$89' desktop';
        6 : R := 'duplo clique do bot'#$C6'o 1 no ambiente';
        7 : R := 'dubbelklick med knapp 1 p'#$86' skrivbordet';
        8 : R := 'dobbeltklik med knap 1 p'#$86' skrivebordet';
        9 : R := #$83'f'#$83'X'#$83'N'#$83'g'#$83'b'#$83'v'#$82#$C5#$83'{'#$83'^'#$83#$93
        + ' 1 '#$82#$F0#$83'_'#$83'u'#$83#$8B#$83'N'#$83#$8A#$83'b'#$83'N';
        10 : R := #$D4#$DA#$D7#$C0#$C3#$E6#$C9#$CF#$CB#$AB#$BB#$F7#$B0#$B4#$C5#$A5' 1';
        11 : R := #$B9#$D9#$C5#$C1' '#$C8#$AD#$B8#$E9#$BF#$A1#$BC#$AD' '#$B9#$F6#$C6#$B0' 1 '#$B5
        + #$CE' '#$B9#$F8' '#$C5#$AC#$B8#$AF;
        12 : R := #$A4#$A2#$AE#$A9#$AD#$AE#$A9' '#$E9#$A5#$AB#$E7#$AE#$AA' '#$AA#$AD#$AE#$AF
        + #$AA#$AE#$A9' 1 '#$AD#$A0' '#$E1#$E2#$AE#$AB#$A5;
        13 : R := #$A9#$CA#$E3#$E5#$E4#$C7' '#$AE#$D7#$D3' '#$F5#$E4#$D9' 1 '#$D1#$D2#$E4
        + #$A8#$C8' '#$AD#$E8#$CF#$D2#$E5' '#$D1#$E2#$E6;
        14 : R := 'dublu clic cu butonul 1 pe desktop';
      End;
    382 :
      Case Lg Of
        1 : R := 'right-handed';
        2 : R := 'Rechtsh'#$84'nder';
        3 : R := 'diestro';
        4 : R := 'destrorso';
        5 : R := 'djathtak';
        6 : R := 'destro';
        7 : R := 'h'#$94'gerh'#$84'nt';
        8 : R := 'h'#$9B'jreh'#$86'ndet';
        9 : R := #$89'E'#$97#$98#$82#$AB;
        10 : R := #$D3#$D2#$CA#$D6;
        11 : R := #$BF#$C0#$B8#$A5#$BC#$D5#$C0#$E2#$C0#$CC;
        12 : R := #$AF#$E0#$A0#$A2#$E8#$A0;
        13 : R := #$F2#$E5#$EA#$C3;
        14 : R := 'dreptaci';
      End;
    383 :
      Case Lg Of
        1 : R := 'in detail...';
        2 : R := 'im Detail...';
        3 : R := 'detalladas...';
        4 : R := 'dettagliate...';
        5 : R := 't'#$89' detajuara...';
        6 : R := 'detalhadas...';
        7 : R := 'i detalj...';
        8 : R := 'i detaljer...';
        9 : R := #$93#$9D#$8C'v...';
        10 : R := #$CD#$B3#$BC#$C6'...';
        11 : R := #$C5#$EB#$B0#$E8'...';
        12 : R := #$AF#$AE#$A4#$E0#$AE#$A1#$AD#$AE'...';
        13 : R := '...'#$C9#$E4#$D5#$E1#$E5#$E4#$C7;
        14 : R := 'detaliate...';
      End;
    384 :
      Case Lg Of
        1 : R := 'unlock it.';
        2 : R := 'zu entsperren.';
        3 : R := 'desbloquearlo.';
        4 : R := 'sbloccarlo.';
        5 : R := 'zhbllokuar.';
        6 : R := 'desbloquear.';
        7 : R := 'l'#$86'sa upp.';
        8 : R := 'l'#$86'se den op.';
        9 : R := #$89#$9F#$82#$B5#$82#$C4#$82#$AD#$82#$BE#$82#$B3#$82#$A2#$81'B';
        10 : R := #$BD#$E2#$B3#$FD#$CB#$F8#$B6#$A8#$A1#$A3;
        11 : R := #$B4#$A9#$B8#$A3#$BD#$CA#$BD#$C3#$BF#$C0'.';
        12 : R := #$E0#$A0#$A7#$A1#$AB#$AE#$AA#$A8#$E0#$AE#$A2#$A0#$E2#$EC'.';
        13 : R := '.'#$F3#$E4#$E1#$E2;
        14 : R := 'debloca'#$EE'i.';
      End;
    385 :
      Case Lg Of
        1 : R := 'and has been locked.';
        2 : R := 'und wurde gesperrt.';
        3 : R := 'y ha sido bloqueado.';
        4 : R := 'ed '#$8A' stato bloccato.';
        5 : R := 'dhe '#$89'sht'#$89' ky'#$87'ur.';
        6 : R := 'e foi bloqueado.';
        7 : R := 'och har l'#$86'sts.';
        8 : R := 'og er blevet l'#$86'st.';
        9 : R := #$83#$8D#$83'b'#$83'N'#$82#$B3#$82#$EA#$82#$C4#$82#$A2#$82#$DC#$82#$B7#$81
        + 'B';
        10 : R := #$B2#$A2#$D2#$D1#$B1#$BB#$CB#$F8#$B6#$A8#$A1#$A3;
        11 : R := #$C0#$E1#$B0#$DC' '#$C0#$D6#$BD#$C0#$B4#$CF#$B4#$D9'.';
        12 : R := #$A8' '#$A7#$A0#$A1#$AB#$AE#$AA#$A8#$E0#$AE#$A2#$A0#$AD'.';
        13 : R := '.'#$F3#$E4#$E1#$E2' '#$EF#$CA' '#$CF#$E2#$E8;
        14 : R := #$AD'i a fost blocat.';
      End;
    386 :
      Case Lg Of
        1 : R := 'and is used by programs started later';
        2 : R := 'und gilt f'#$81'r danach gestartete Programme';
        3 : R := 'y la usan los programas iniciados luego';
        4 : R := 'e serve ai programmi avviati in seguito';
        5 : R := 'dhe vlen p'#$89'r programet e nisura m'#$89' pas';
        6 : R := 'e serve aos programas iniciados depois';
        7 : R := 'och g'#$84'ller program som startas sedan';
        8 : R := 'og bruges af programmer startet senere';
        9 : R := #$88#$C8#$8C#$E3#$82#$C9#$8B'N'#$93#$AE#$82#$B7#$82#$E9#$83'v'#$83#$8D#$83
        + 'O'#$83#$89#$83#$80#$82#$C5#$8E'g'#$82#$ED#$82#$EA#$82#$DC#$82#$B7;
        10 : R := #$B2#$A2#$D3#$C3#$D3#$DA#$D6#$AE#$BA#$F3#$C6#$F4#$B6#$AF#$B5#$C4#$B3#$CC
        + #$D0#$F2;
        11 : R := #$C0#$CC#$C8#$C4' '#$BD#$C7#$C7#$E0#$B5#$C7#$B4#$C2' '#$C7#$C1#$B7#$CE#$B1
        + #$D7#$B7#$A5#$BF#$A1' '#$BB#$E7#$BF#$EB#$B5#$CB#$B4#$CF#$B4#$D9;
        12 : R := #$A8' '#$A4#$A5#$A9#$E1#$E2#$A2#$E3#$A5#$E2' '#$A4#$AB#$EF' '#$A7#$A0#$AF
        + #$E3#$E1#$AA#$A0#$A5#$AC#$EB#$E5' '#$AF#$E0#$AE#$A3#$E0#$A0#$AC#$AC;
        13 : R := #$A8#$E2#$CD#$9D' '#$C3#$CF#$C8#$CA' '#$F6#$CA#$E4#$C7' '#$AD#$E5#$C7#$D1
        + #$C8#$E4#$E4' '#$EF#$CF#$CE#$CA#$D3#$EA#$E8;
        14 : R := #$AD'i este folosit'#$C7' de programele pornite ulterior';
      End;
    387 :
      Case Lg Of
        1 : R := 'vertical frequency in Hz';
        2 : R := 'Vertikalfrequenz in Hz';
        3 : R := 'frecuencia vertical en Hz';
        4 : R := 'frequenza verticale in Hz';
        5 : R := 'frekuenca vertikale n'#$89' Hz';
        6 : R := 'frequ'#$88'ncia vertical em Hz';
        7 : R := 'vertikal frekvens i Hz';
        8 : R := 'lodret frekvens i Hz';
        9 : R := #$90#$82#$92#$BC#$8E#$FC#$94'g'#$90#$94' (Hz)';
        10 : R := #$B4#$B9#$D6#$B1#$C6#$B5#$C2#$CA' (Hz)';
        11 : R := #$BC#$F6#$C1#$F7' '#$C1#$D6#$C6#$C4#$BC#$F6'(Hz)';
        12 : R := #$AA#$A0#$A4#$E0#$AE#$A2#$A0#$EF' '#$E7#$A0#$E1#$E2#$AE#$E2#$A0' '#$A2' '#$83
        + #$E6;
        13 : R := #$D2#$CA#$D1#$F4#$E4#$A8#$C8' '#$FD#$CF#$E8#$E5#$EC#$E4#$C7' '#$CF#$CF#$D1
        + #$CA#$E4#$C7;
        14 : R := 'frecven'#$EE'a vertical'#$C7' '#$8C'n Hz';
      End;
    388 :
      Case Lg Of
        1 : R := 'left-handed';
        2 : R := 'Linksh'#$84'nder';
        3 : R := 'zurdo';
        4 : R := 'mancino';
        5 : R := 'm'#$89'ngjarash';
        6 : R := 'canhoto';
        7 : R := 'v'#$84'nsterh'#$84'nt';
        8 : R := 'venstreh'#$86'ndet';
        9 : R := #$8D#$B6#$97#$98#$82#$AB;
        10 : R := #$D7#$F3#$CA#$D6;
        11 : R := #$BF#$DE#$BC#$D5#$C0#$E2#$C0#$CC;
        12 : R := #$AB#$A5#$A2#$E8#$A0;
        13 : R := #$D1#$D3#$D9#$C3;
        14 : R := 'st'#$83'ngaci';
      End;
    389 :
      Case Lg Of
        1 : R := 'large (32 x 32)';
        2 : R := 'gro'#$E1' (32 x 32)';
        3 : R := 'grande (32 x 32)';
        4 : R := 'grande (32 x 32)';
        5 : R := 'i madh (32 x 32)';
        6 : R := 'grande (32 x 32)';
        7 : R := 'stor (32 x 32)';
        8 : R := 'stor (32 x 32)';
        9 : R := #$91#$E5' (32 x 32)';
        10 : R := #$B4#$F3' (32 x 32)';
        11 : R := #$C5#$A9#$B0#$D4'(32 x 32)';
        12 : R := #$A1#$AE#$AB#$EC#$E8#$AE#$A9' (32 x 32)';
        13 : R := '(32 x 32) '#$D1#$EA#$C8#$E3;
        14 : R := 'mare (32 x 32)';
      End;
    390 :
      Case Lg Of
        1 : R := 'until a click';
        2 : R := 'bis zu einem Klick';
        3 : R := 'hasta un clic';
        4 : R := 'fino a un clic';
        5 : R := 'deri n'#$89' nj'#$89' klikim';
        6 : R := 'at'#$82' um clique';
        7 : R := 'tills man klickar';
        8 : R := 'indtil et klik';
        9 : R := #$83'N'#$83#$8A#$83'b'#$83'N'#$82#$B7#$82#$E9#$82#$DC#$82#$C5;
        10 : R := #$D6#$B1#$B5#$BD#$B5#$A5#$BB#$F7;
        11 : R := #$C5#$AC#$B8#$AF#$C7#$D2' '#$B6#$A7#$B1#$EE#$C1#$F6;
        12 : R := #$A4#$AE' '#$E9#$A5#$AB#$E7#$AA#$A0;
        13 : R := #$D1#$E2#$E6#$E4#$C7' '#$F5#$CA#$CD;
        14 : R := 'p'#$83'n'#$C7' la un clic';
      End;
    391 :
      Case Lg Of
        1 : R := 'shutting down the system';
        2 : R := 'dem Herunterfahren';
        3 : R := 'apagar el sistema';
        4 : R := 'arrestare il sistema';
        5 : R := 'fikjen e sistemit';
        6 : R := 'o encerramento do sistema';
        7 : R := 'avst'#$84'ngning av systemet';
        8 : R := 'nedlukning af systemet';
        9 : R := #$83'V'#$83'X'#$83'e'#$83#$80#$82#$CC#$83'V'#$83#$83#$83'b'#$83'g'#$83'_'#$83
        + 'E'#$83#$93;
        10 : R := #$B9#$D8#$B1#$D5#$CF#$B5#$CD#$B3;
        11 : R := #$BD#$C3#$BD#$BA#$C5#$DB' '#$C1#$BE#$B7#$E1;
        12 : R := #$A7#$A0#$A2#$A5#$E0#$E8#$A5#$AD#$A8#$A5#$AC' '#$E0#$A0#$A1#$AE#$E2#$EB
        + ' '#$E1#$A8#$E1#$E2#$A5#$AC#$EB;
        13 : R := #$EF#$A8#$D8#$E6#$E4#$C7' '#$FB#$EA#$F7#$D4#$CA' '#$BA#$A8#$E2#$EA#$C7;
        14 : R := 'oprirea sistemului';
      End;
    392 :
      Case Lg Of
        1 : R := 'deleting a folder';
        2 : R := 'dem L'#$94'schen eines Ordners';
        3 : R := 'eliminar una carpeta';
        4 : R := 'eliminare una cartella';
        5 : R := 'fshirjen e nj'#$89' dosjeje';
        6 : R := 'a elimina'#$87#$C6'o de uma pasta';
        7 : R := 'borttagning av en mapp';
        8 : R := 'sletning af en mappe';
        9 : R := #$83't'#$83'H'#$83#$8B#$83'_'#$81'['#$82#$CC#$8D#$ED#$8F#$9C;
        10 : R := #$C9#$BE#$B3#$FD#$CE#$C4#$BC#$FE#$BC#$D0;
        11 : R := #$C6#$FA#$B4#$F5' '#$BB#$E8#$C1#$A6;
        12 : R := #$E3#$A4#$A0#$AB#$A5#$AD#$A8#$A5#$AC' '#$AF#$A0#$AF#$AA#$A8;
        13 : R := #$CF#$E4#$CC#$E5' '#$BA#$D0#$CD;
        14 : R := #$AD'tergerea unui dosar';
      End;
    393 :
      Case Lg Of
        1 : R := 'deleting a file or a shortcut';
        2 : R := 'dem L'#$94'schen einer Datei/Verkn'#$81'pfung';
        3 : R := 'eliminar un archivo o un acceso directo';
        4 : R := 'eliminare un file o un collegamento';
        5 : R := 'fshirjen e nj'#$89' skedari ose shkurtoreje';
        6 : R := 'a elimina'#$87#$C6'o de um ficheiro ou atalho';
        7 : R := 'borttagning av en fil eller genv'#$84'g';
        8 : R := 'sletning af en fil eller genvej';
        9 : R := #$83't'#$83'@'#$83'C'#$83#$8B#$82#$DC#$82#$BD#$82#$CD#$83'V'#$83#$87#$81
        + '['#$83'g'#$83'J'#$83'b'#$83'g'#$82#$CC#$8D#$ED#$8F#$9C;
        10 : R := #$C9#$BE#$B3#$FD#$CE#$C4#$BC#$FE#$BB#$F2#$BF#$EC#$BD#$DD#$B7#$BD#$CA#$BD;
        11 : R := #$C6#$C4#$C0#$CF' '#$B6#$C7#$B4#$C2' '#$B9#$D9#$B7#$CE' '#$B0#$A1#$B1#$E2
        + ' '#$BB#$E8#$C1#$A6;
        12 : R := #$E3#$A4#$A0#$AB#$A5#$AD#$A8#$A5#$AC' '#$E4#$A0#$A9#$AB#$A0' '#$A8#$AB#$A8
        + ' '#$EF#$E0#$AB#$EB#$AA#$A0;
        13 : R := #$D1#$A8#$D5#$CA#$CE#$C7' '#$E8#$C3' '#$BA#$E4#$E5' '#$BA#$D0#$CD;
        14 : R := #$AD'tergerea unui fi'#$AD'ier sau scurt'#$C7'turi';
      End;
    394 :
      Case Lg Of
        1 : R := 'width x height x number of colors';
        2 : R := 'Breite x H'#$94'he x Anzahl der Farben';
        3 : R := 'ancho x alto x n'#$A3'mero de colores';
        4 : R := 'larghezza x altezza x numero di colori';
        5 : R := 'gjer'#$89'si x lart'#$89'si x num'#$89'r ngjyrash';
        6 : R := 'largura x altura x n'#$A3'mero de cores';
        7 : R := 'bredd x h'#$94'jd x antal f'#$84'rger';
        8 : R := 'bredde x h'#$9B'jde x antal farver';
        9 : R := #$95#$9D' x '#$8D#$82#$82#$B3' x '#$90'F'#$90#$94;
        10 : R := #$BF#$ED' x '#$B8#$DF' x '#$D1#$D5#$C9#$AB#$CA#$FD;
        11 : R := #$B3#$CA#$BA#$F1' x '#$B3#$F4#$C0#$CC' x '#$BB#$F6' '#$BC#$F6;
        12 : R := #$E8#$A8#$E0#$A8#$AD#$A0' x '#$A2#$EB#$E1#$AE#$E2#$A0' x '#$E7#$A8#$E1#$AB
        + #$AE' '#$E6#$A2#$A5#$E2#$AE#$A2;
        13 : R := #$F2#$C7#$E8#$E4#$99#$C7' '#$CF#$CF#$D9' x '#$DF#$A8#$E1#$CA#$D1#$9D#$C7
        + ' x '#$EB#$D1#$EC#$E4#$C7;
        14 : R := 'l'#$C7#$EE'ime x '#$8C'n'#$C7'l'#$EE'ime x num'#$C7'r de culori';
      End;
    395 :
      Case Lg Of
        1 : R := 'black, white border';
        2 : R := 'schwarz, wei'#$E1'er Rand';
        3 : R := 'negro, borde blanco';
        4 : R := 'nero, bordo bianco';
        5 : R := 'i zi, buz'#$89' e bardh'#$89;
        6 : R := 'preto, contorno branco';
        7 : R := 'svart, vit kant';
        8 : R := 'sort, hvid kant';
        9 : R := #$8D#$95#$81'A'#$94#$92#$98'g';
        10 : R := #$BA#$DA#$C9#$AB#$A3#$AC#$B0#$D7#$B1#$DF;
        11 : R := #$B0#$CB#$C1#$A4', '#$C8#$F2' '#$C5#$D7#$B5#$CE#$B8#$AE;
        12 : R := #$E7#$A5#$E0#$AD#$EB#$A9', '#$A1#$A5#$AB#$A0#$EF' '#$AA#$A0#$A9#$AC#$A0;
        13 : R := #$C1#$A8#$D6#$EA#$C8' '#$C9#$E1#$A8#$CD' '#$AC#$CF#$E8#$D3#$C3;
        14 : R := 'negru, margine alb'#$C7;
      End;
    396 :
      Case Lg Of
        1 : R := 'normal (16 x 16)';
        2 : R := 'normal (16 x 16)';
        3 : R := 'normal (16 x 16)';
        4 : R := 'normale (16 x 16)';
        5 : R := 'normal (16 x 16)';
        6 : R := 'normal (16 x 16)';
        7 : R := 'normal (16 x 16)';
        8 : R := 'normal (16 x 16)';
        9 : R := #$95'W'#$8F#$80' (16 x 16)';
        10 : R := #$D5#$FD#$B3#$A3' (16 x 16)';
        11 : R := #$BA#$B8#$C5#$EB'(16 x 16)';
        12 : R := #$AE#$A1#$EB#$E7#$AD#$EB#$A9' (16 x 16)';
        13 : R := '(16 x 16) '#$FD#$CF#$A8#$D9;
        14 : R := 'normal'#$C7' (16 x 16)';
      End;
    397 :
      Case Lg Of
        1 : R := 'open a new window';
        2 : R := 'neues Fenster '#$94'ffnen';
        3 : R := 'abrir una nueva ventana';
        4 : R := 'apri una nuova finestra';
        5 : R := 'hap nj'#$89' dritare t'#$89' re';
        6 : R := 'abrir uma nova janela';
        7 : R := #$94'ppna ett nytt f'#$94'nster';
        8 : R := #$86'bn et nyt vindue';
        9 : R := #$90'V'#$82#$B5#$82#$A2#$83'E'#$83'B'#$83#$93#$83'h'#$83'E'#$82#$F0#$8A
        + 'J'#$82#$AD;
        10 : R := #$B4#$F2#$BF#$AA#$D0#$C2#$B4#$B0#$BF#$DA;
        11 : R := #$BB#$F5' '#$C3#$A2' '#$BF#$AD#$B1#$E2;
        12 : R := #$AE#$E2#$AA#$E0#$EB#$E2#$EC' '#$AD#$AE#$A2#$AE#$A5' '#$AE#$AA#$AD#$AE;
        13 : R := #$C9#$CF#$EA#$CF#$CC' '#$C9#$D0#$E1#$A8#$E6' '#$AE#$CA#$E1;
        14 : R := 'deschide o fereastr'#$C7' nou'#$C7;
      End;
    398 :
      Case Lg Of
        1 : R := 'version 0.1';
        2 : R := 'Version 0.1';
        3 : R := 'versi'#$A2'n 0.1';
        4 : R := 'versione 0.1';
        5 : R := 'versioni 0.1';
        6 : R := 'vers'#$C6'o 0.1';
        7 : R := 'version 0.1';
        8 : R := 'version 0.1';
        9 : R := #$83'o'#$81'['#$83'W'#$83#$87#$83#$93' 0.1';
        10 : R := #$B0#$E6#$B1#$BE' 0.1';
        11 : R := #$B9#$F6#$C0#$FC' 0.1';
        12 : R := #$A2#$A5#$E0#$E1#$A8#$EF' 0.1';
        13 : R := '0.1 '#$D1#$C7#$CF#$D5#$9D#$C7;
        14 : R := 'versiunea 0.1';
      End;
    399 :
      Case Lg Of
        1 : R := '~Analyze/Repair disk...';
        2 : R := 'Datentr'#$84'ger ~pr'#$81'fen/reparieren...';
        3 : R := '~Analizar/Reparar disco...';
        4 : R := '~Analizza/Ripara disco...';
        5 : R := '~Analizo/Riparo diskun...';
        6 : R := '~Analisar/Reparar o disco...';
        7 : R := '~Analysera/reparera disk...';
        8 : R := '~Analys'#$82'r/repar'#$82'r disk...';
        9 : R := #$83'f'#$83'B'#$83'X'#$83'N'#$82#$CC#$8C#$9F#$8D#$B8'/'#$8F'C'#$95#$9C'(~K)...';
        10 : R := #$BC#$EC#$B2#$E9'/'#$D0#$DE#$B8#$B4#$B4#$C5#$C5#$CC'(~K)...';
        11 : R := #$B5#$F0#$BD#$BA#$C5#$A9' '#$B0#$CB#$BB#$E7'/'#$BA#$B9#$B1#$B8'(~K)...';
        12 : R := #$8F#$E0#$AE#$A2#$A5#$E0#$A8#$E2#$EC'/'#$A8#$E1#$AF#$E0'~'#$A0#$A2#$A8#$E2
        + #$EC' '#$A4#$A8#$E1#$AA'...';
        13 : R := '...(~A)'#$BE#$D1#$E2#$E4#$C7' '#$AE#$9E#$D5#$C7'/'#$BE#$CD#$E1;
        14 : R := '~Analizeaz'#$C7'/Repar'#$C7' discul...';
      End;
    400 :
      Case Lg Of
        1 : R := '~Folder';
        2 : R := '~Ordner';
        3 : R := '~Carpeta';
        4 : R := '~Cartella';
        5 : R := '~Dosje';
        6 : R := '~Pasta';
        7 : R := '~Mapp';
        8 : R := '~Mappe';
        9 : R := #$83't'#$83'H'#$83#$8B#$83'_'#$81'[(~F)';
        10 : R := #$CE#$C4#$BC#$FE#$BC#$D0'(~F)';
        11 : R := #$C6#$FA#$B4#$F5'(~F)';
        12 : R := '~'#$8F#$A0#$AF#$AA#$A0;
        13 : R := '(~F)'#$CF#$E4#$CC#$E5;
        14 : R := '~Dosar';
      End;
    401 :
      Case Lg Of
        1 : R := '~Parent folder';
        2 : R := #$9A'~bergeordneter Ordner';
        3 : R := 'Carpeta ~superior';
        4 : R := 'Cartella ~superiore';
        5 : R := '~Dosja m'#$89'm'#$89;
        6 : R := '~Pasta superior';
        7 : R := #$99'ver~ordnad mapp';
        8 : R := '~Overordnet mappe';
        9 : R := #$90'e'#$83't'#$83'H'#$83#$8B#$83'_'#$81'[(~U)';
        10 : R := #$C9#$CF#$D2#$BB#$BC#$B6#$CE#$C4#$BC#$FE#$BC#$D0'(~U)';
        11 : R := #$BB#$F3#$C0#$A7' '#$C6#$FA#$B4#$F5'(~U)';
        12 : R := '~'#$90#$AE#$A4#$A8#$E2#$A5#$AB#$EC#$E1#$AA#$A0#$EF' '#$AF#$A0#$AF#$AA#$A0;
        13 : R := '(~P)'#$FB#$D5#$99#$C7' '#$CF#$E4#$CC#$E5#$E4#$C7;
        14 : R := 'Dosarul ~p'#$C7'rinte';
      End;
    402 :
      Case Lg Of
        1 : R := 'OS2-Zero ~Explorer';
        2 : R := 'OS2-Zero-~Explorer';
        3 : R := '~Explorador OS2-Zero';
        4 : R := '~Esploratore OS2-Zero';
        5 : R := '~Eksploruesi OS2-Zero';
        6 : R := '~Explorador OS2-Zero';
        7 : R := 'OS2-Zero ~Utforskaren';
        8 : R := 'OS2-Zero ~Stifinder';
        9 : R := 'OS2-Zero '#$83'G'#$83'N'#$83'X'#$83'v'#$83#$8D#$81'['#$83#$89#$81'[(~E)';
        10 : R := 'OS2-Zero '#$D7#$CA#$D4#$B4#$B9#$DC#$C0#$ED#$C6#$F7'(~E)';
        11 : R := 'OS2-Zero '#$C5#$BD#$BB#$F6#$B1#$E2'(~E)';
        12 : R := '~'#$8F#$E0#$AE#$A2#$AE#$A4#$AD#$A8#$AA' OS2-Zero';
        13 : R := '(OS2-Zero(~E '#$BA#$D4#$E3#$CA#$D3#$E5;
        14 : R := '~Exploratorul OS2-Zero';
      End;
    403 :
      Case Lg Of
        1 : R := '~Export statistics';
        2 : R := 'Statistik ~exportieren';
        3 : R := '~Exportar estad'#$A1'sticas';
        4 : R := '~Esporta statistiche';
        5 : R := '~Eksporto statistikat';
        6 : R := '~Exportar as estat'#$A1'sticas';
        7 : R := '~Exportera statistik';
        8 : R := '~Eksport'#$82'r statistik';
        9 : R := #$93#$9D#$8C'v'#$82#$CC#$83'G'#$83'N'#$83'X'#$83'|'#$81'['#$83'g(~E)';
        10 : R := #$B5#$BC#$B3#$F6#$CD#$B3#$BC#$C6'(~E)';
        11 : R := #$C5#$EB#$B0#$E8' '#$B3#$BB#$BA#$B8#$B3#$BB#$B1#$E2'(~E)';
        12 : R := '~'#$9D#$AA#$E1#$AF#$AE#$E0#$E2' '#$E1#$E2#$A0#$E2#$A8#$E1#$E2#$A8#$AA#$A8;
        13 : R := '(~E)'#$AA#$A8#$EA#$C6#$A8#$D5#$CD#$9D#$C7' '#$D1#$EA#$CF#$D5#$CA;
        14 : R := '~Export'#$C7' statisticile';
      End;
    404 :
      Case Lg Of
        1 : R := '~Close';
        2 : R := '~Schlie'#$E1'en';
        3 : R := 'Ce~rrar';
        4 : R := '~Chiudi';
        5 : R := '~Mbyll';
        6 : R := '~Fechar';
        7 : R := '~St'#$84'ng';
        8 : R := '~Luk';
        9 : R := #$95#$C2#$82#$B6#$82#$E9'(~C)';
        10 : R := #$B9#$D8#$B1#$D5'(~C)';
        11 : R := #$B4#$DD#$B1#$E2'(~C)';
        12 : R := '~'#$87#$A0#$AA#$E0#$EB#$E2#$EC;
        13 : R := '(~C)'#$F8#$9E#$DA#$C7;
        14 : R := #$D7'n~chide';
      End;
    405 :
      Case Lg Of
        1 : R := '~Command file';
        2 : R := '~Befehlsdatei';
        3 : R := 'Archivo de ~comandos';
        4 : R := '~File comandi';
        5 : R := 'Skedar ~komandash';
        6 : R := '~Ficheiro de comandos';
        7 : R := '~Kommandofil';
        8 : R := '~Kommandofil';
        9 : R := #$83'R'#$83'}'#$83#$93#$83'h'#$83't'#$83'@'#$83'C'#$83#$8B'(~C)';
        10 : R := #$C3#$FC#$C1#$EE#$CE#$C4#$BC#$FE'(~C)';
        11 : R := #$B8#$ED#$B7#$C9' '#$C6#$C4#$C0#$CF'(~C)';
        12 : R := '~'#$8A#$AE#$AC#$A0#$AD#$A4#$AD#$EB#$A9' '#$E4#$A0#$A9#$AB;
        13 : R := '(~C)'#$D1#$E5#$C7#$E8#$C3' '#$BA#$E4#$E5;
        14 : R := 'Fi'#$AD'ier de ~comenzi';
      End;
    406 :
      Case Lg Of
        1 : R := '~Format disk...';
        2 : R := 'Datentr'#$84'ger ~formatieren...';
        3 : R := '~Formatear disco...';
        4 : R := '~Formatta disco...';
        5 : R := '~Formato diskun...';
        6 : R := '~Formatar o disco...';
        7 : R := '~Formatera disk...';
        8 : R := '~Format'#$82'r disk...';
        9 : R := #$83'f'#$83'B'#$83'X'#$83'N'#$82#$CC#$83't'#$83'H'#$81'['#$83'}'#$83'b'#$83
        + 'g(~F)...';
        10 : R := #$B8#$F1#$CA#$BD#$BB#$AF#$B4#$C5#$C5#$CC'(~F)...';
        11 : R := #$B5#$F0#$BD#$BA#$C5#$A9' '#$C6#$F7#$B8#$CB'(~F)...';
        12 : R := '~'#$94#$AE#$E0#$AC#$A0#$E2#$A8#$E0#$AE#$A2#$A0#$E2#$EC' '#$A4#$A8#$E1#$AA
        + '...';
        13 : R := '...(~F)'#$BE#$D1#$E2#$E4#$C7' '#$C9#$C6#$EA#$F4#$CA;
        14 : R := '~Formateaz'#$C7' discul...';
      End;
    407 :
      Case Lg Of
        1 : R := '~Task Manager';
        2 : R := '~Task-Manager';
        3 : R := 'Administrador de ~tareas';
        4 : R := '~Gestione attivit'#$85;
        5 : R := '~Menaxheri i detyrave';
        6 : R := '~Gestor de tarefas';
        7 : R := '~Aktivitetshanteraren';
        8 : R := '~Jobliste';
        9 : R := #$83'^'#$83'X'#$83'N'#$83'}'#$83'l'#$81'['#$83'W'#$83#$83#$81'[(~T)';
        10 : R := #$C8#$CE#$CE#$F1#$B9#$DC#$C0#$ED#$C6#$F7'(~T)';
        11 : R := #$C0#$DB#$BE#$F7' '#$B0#$FC#$B8#$AE#$C0#$DA'(~T)';
        12 : R := '~'#$84#$A8#$E1#$AF#$A5#$E2#$E7#$A5#$E0' '#$A7#$A0#$A4#$A0#$E7;
        13 : R := '(~T)'#$EF#$A8#$F4#$E5#$E4#$C7' '#$C9#$D1#$C7#$CF#$C7;
        14 : R := '~Manager activit'#$C7#$EE'i';
      End;
    408 :
      Case Lg Of
        1 : R := '~Bitmap image';
        2 : R := '~Bitmap-Bild';
        3 : R := '~Imagen de mapa de bits';
        4 : R := '~Immagine bitmap';
        5 : R := '~Imazh bitmap';
        6 : R := '~Imagem bitmap';
        7 : R := '~Bitmappsbild';
        8 : R := '~Bitmapbillede';
        9 : R := #$83'r'#$83'b'#$83'g'#$83'}'#$83'b'#$83'v'#$89#$E6#$91#$9C'(~B)';
        10 : R := #$CE#$BB#$CD#$BC#$CD#$BC#$CF#$F1'(~B)';
        11 : R := #$BA#$F1#$C6#$AE#$B8#$CA' '#$C0#$CC#$B9#$CC#$C1#$F6'(~B)';
        12 : R := '~'#$90#$A0#$E1#$E2#$E0#$AE#$A2#$AE#$A5' '#$A8#$A7#$AE#$A1#$E0#$A0#$A6#$A5
        + #$AD#$A8#$A5;
        13 : R := '(~B)'#$C9#$EA#$D7#$E2#$E6' '#$C9#$D1#$E8#$D5;
        14 : R := 'Imagine ~bitmap';
      End;
    409 :
      Case Lg Of
        1 : R := '~Import statistics...';
        2 : R := 'Statistik ~importieren...';
        3 : R := '~Importar estad'#$A1'sticas...';
        4 : R := '~Importa statistiche...';
        5 : R := '~Importo statistikat...';
        6 : R := '~Importar as estat'#$A1'sticas...';
        7 : R := '~Importera statistik...';
        8 : R := '~Import'#$82'r statistik...';
        9 : R := #$93#$9D#$8C'v'#$82#$CC#$83'C'#$83#$93#$83'|'#$81'['#$83'g(~I)...';
        10 : R := #$B5#$BC#$C8#$EB#$CD#$B3#$BC#$C6'(~I)...';
        11 : R := #$C5#$EB#$B0#$E8' '#$B0#$A1#$C1#$AE#$BF#$C0#$B1#$E2'(~I)...';
        12 : R := '~'#$88#$AC#$AF#$AE#$E0#$E2' '#$E1#$E2#$A0#$E2#$A8#$E1#$E2#$A8#$AA#$A8'...';
        13 : R := '...(~I)'#$AA#$A8#$EA#$C6#$A8#$D5#$CD#$9D#$C7' '#$CF#$C7#$D1#$EA#$CA#$D3
        + #$C7;
        14 : R := '~Import'#$C7' statisticile...';
      End;
    410 :
      Case Lg Of
        1 : R := 'System ~information';
        2 : R := 'System~informationen';
        3 : R := '~Informaci'#$A2'n del sistema';
        4 : R := '~Informazioni di sistema';
        5 : R := '~Informacion p'#$89'r sistemin';
        6 : R := '~Informa'#$87#$E4'es do sistema';
        7 : R := '~Systeminformation';
        8 : R := '~Systemoplysninger';
        9 : R := #$83'V'#$83'X'#$83'e'#$83#$80#$8F#$EE#$95#$F1'(~I)';
        10 : R := #$CF#$B5#$CD#$B3#$D0#$C5#$CF#$A2'(~I)';
        11 : R := #$BD#$C3#$BD#$BA#$C5#$DB' '#$C1#$A4#$BA#$B8'(~I)';
        12 : R := '~'#$88#$AD#$E4#$AE#$E0#$AC#$A0#$E6#$A8#$EF' '#$AE' '#$E1#$A8#$E1#$E2#$A5
        + #$AC#$A5;
        13 : R := '(~I)'#$EF#$A8#$D8#$E6#$E4#$C7' '#$AA#$A8#$E5#$E8#$E4#$EC#$E5;
        14 : R := '~Informa'#$EE'ii sistem';
      End;
    411 :
      Case Lg Of
        1 : R := '~Invert selection';
        2 : R := 'Auswahl ~umkehren';
        3 : R := '~Invertir selecci'#$A2'n';
        4 : R := '~Inverti selezione';
        5 : R := '~P'#$89'rmbys zgjedhjen';
        6 : R := '~Inverter a sele'#$87#$C6'o';
        7 : R := '~Invertera markering';
        8 : R := '~Invert'#$82'r markering';
        9 : R := #$91'I'#$91#$F0#$82#$CC#$94#$BD#$93'](~I)';
        10 : R := #$B7#$B4#$CF#$F2#$D1#$A1#$D4#$F1'(~I)';
        11 : R := #$BC#$B1#$C5#$C3' '#$BF#$B5#$BF#$AA' '#$B9#$DD#$C0#$FC'(~I)';
        12 : R := '~'#$8E#$A1#$E0#$A0#$E2#$A8#$E2#$EC' '#$A2#$EB#$A4#$A5#$AB#$A5#$AD#$A8#$A5;
        13 : R := '(~I)'#$CF#$EA#$CF#$CD#$CA#$E4#$C7' '#$BC#$E3#$D9;
        14 : R := '~Inverseaz'#$C7' selec'#$EE'ia';
      End;
    412 :
      Case Lg Of
        1 : R := 'Command prompt ~here';
        2 : R := 'Eingabe~aufforderung hier';
        3 : R := '~Indicador de comandos aqu'#$A1;
        4 : R := 'Prompt dei comandi ~qui';
        5 : R := '~Rreshti i komandave k'#$89'tu';
        6 : R := '~Linha de comandos aqui';
        7 : R := '~Kommandotolk h'#$84'r';
        8 : R := 'Kommando~prompt her';
        9 : R := #$82#$B1#$82#$B1#$82#$C5#$83'R'#$83'}'#$83#$93#$83'h'#$81'E'#$83'v'#$83
        + #$8D#$83#$93#$83'v'#$83'g(~P)';
        10 : R := #$D4#$DA#$B4#$CB#$B4#$F2#$BF#$AA#$C3#$FC#$C1#$EE#$CC#$E1#$CA#$BE#$B7#$FB
        + '(~P)';
        11 : R := #$BF#$A9#$B1#$E2#$BC#$AD' '#$B8#$ED#$B7#$C9' '#$C7#$C1#$B7#$D2#$C7#$C1#$C6
        + #$AE'(~P)';
        12 : R := '~'#$8A#$AE#$AC#$A0#$AD#$A4#$AD#$A0#$EF' '#$E1#$E2#$E0#$AE#$AA#$A0' '#$A7
        + #$A4#$A5#$E1#$EC;
        13 : R := '(~I)'#$A8#$E6#$E7' '#$D1#$E5#$C7#$E8#$99#$C7' '#$F3#$CC#$E8#$E5;
        14 : R := 'Prompt de comand'#$C7' ~aici';
      End;
    413 :
      Case Lg Of
        1 : R := 'Window ~list';
        2 : R := 'Fenster~liste';
        3 : R := 'Lista de ~ventanas';
        4 : R := '~Elenco finestre';
        5 : R := '~Lista e dritareve';
        6 : R := '~Lista de janelas';
        7 : R := '~F'#$94'nsterlista';
        8 : R := '~Vinduesliste';
        9 : R := #$83'E'#$83'B'#$83#$93#$83'h'#$83'E'#$81'E'#$83#$8A#$83'X'#$83'g(~W)';
        10 : R := #$B4#$B0#$BF#$DA#$C1#$D0#$B1#$ED'(~W)';
        11 : R := #$C3#$A2' '#$B8#$F1#$B7#$CF'(~W)';
        12 : R := #$91#$AF#$A8#$E1#$AE#$AA' ~'#$AE#$AA#$AE#$AD;
        13 : R := '(~W)'#$D0#$E1#$C7#$E8#$E6#$E4#$C7' '#$C9#$E5#$C6#$A8#$E2;
        14 : R := '~List'#$C7' ferestre';
      End;
    414 :
      Case Lg Of
        1 : R := '~Edit (Notepad)';
        2 : R := '~Bearbeiten (Editor)';
        3 : R := '~Editar (Bloc de notas)';
        4 : R := '~Modifica (Blocco note)';
        5 : R := '~Redakto (Bllok sh'#$89'nimesh)';
        6 : R := '~Editar (Bloco de notas)';
        7 : R := '~Redigera (Anteckningar)';
        8 : R := '~Rediger (Notesblok)';
        9 : R := #$83#$81#$83#$82#$92#$A0#$82#$C5#$95#$D2#$8F'W(~M)';
        10 : R := #$D3#$C3#$BC#$C7#$CA#$C2#$B1#$BE#$B1#$E0#$BC#$AD'(~M)';
        11 : R := #$B8#$DE#$B8#$F0#$C0#$E5#$C0#$B8#$B7#$CE' '#$C6#$ED#$C1#$FD'(~M)';
        12 : R := '~'#$88#$A7#$AC#$A5#$AD#$A8#$E2#$EC' ('#$81#$AB#$AE#$AA#$AD#$AE#$E2')';
        13 : R := '(~M)('#$C9#$D1#$E3#$E1#$E5#$E4#$C7') '#$D1#$EA#$D1#$CD#$CA;
        14 : R := '~Editeaz'#$C7' (Notepad)';
      End;
    415 :
      Case Lg Of
        1 : R := '~Web Browser';
        2 : R := '~Webbrowser';
        3 : R := '~Navegador web';
        4 : R := '~Browser Web';
        5 : R := '~Shfletues Web';
        6 : R := '~Navegador Web';
        7 : R := '~Webbl'#$84'sare';
        8 : R := '~Webbrowser';
        9 : R := 'Web '#$83'u'#$83#$89#$83'E'#$83'U'#$81'[(~B)';
        10 : R := #$CD#$F8#$D2#$B3#$E4#$AF#$C0#$C0#$C6#$F7'(~B)';
        11 : R := #$C0#$A5' '#$BA#$EA#$B6#$F3#$BF#$EC#$C0#$FA'(~B)';
        12 : R := '~'#$82#$A5#$A1'-'#$A1#$E0#$A0#$E3#$A7#$A5#$E0;
        13 : R := '(~B)'#$A9#$EA#$E8#$E4#$C7' '#$AE#$E1#$D5#$CA#$E5;
        14 : R := '~Navigator web';
      End;
    416 :
      Case Lg Of
        1 : R := '~Unsorted';
        2 : R := '~Unsortiert';
        3 : R := '~Sin ordenar';
        4 : R := '~Non ordinato';
        5 : R := '~Pa renditur';
        6 : R := '~N'#$C6'o ordenado';
        7 : R := '~Osorterad';
        8 : R := '~Usorteret';
        9 : R := #$95#$C0#$82#$D7#$91#$D6#$82#$A6#$82#$C8#$82#$B5'(~N)';
        10 : R := #$B2#$BB#$C5#$C5#$D0#$F2'(~N)';
        11 : R := #$C1#$A4#$B7#$C4' '#$BE#$C8' '#$C7#$D4'(~N)';
        12 : R := '~'#$81#$A5#$A7' '#$E1#$AE#$E0#$E2#$A8#$E0#$AE#$A2#$AA#$A8;
        13 : R := '(~U)'#$D2#$D1#$E1' '#$F2#$E8#$CF#$C8;
        14 : R := '~Nesortat';
      End;
    417 :
      Case Lg Of
        1 : R := '~New';
        2 : R := '~Neu';
        3 : R := '~Nuevo';
        4 : R := '~Nuovo';
        5 : R := '~I ri';
        6 : R := '~Novo';
        7 : R := '~Ny';
        8 : R := '~Ny';
        9 : R := #$90'V'#$8B'K'#$8D#$EC#$90#$AC'(~N)';
        10 : R := #$D0#$C2#$BD#$A8'(~N)';
        11 : R := #$BB#$F5#$B7#$CE' '#$B8#$B8#$B5#$E9#$B1#$E2'(~N)';
        12 : R := '~'#$91#$AE#$A7#$A4#$A0#$E2#$EC;
        13 : R := '(~N)'#$CF#$EA#$CF#$CC;
        14 : R := '~Nou';
      End;
    418 :
      Case Lg Of
        1 : R := '~Open';
        2 : R := #$99'~ffnen';
        3 : R := '~Abrir';
        4 : R := '~Apri';
        5 : R := '~Hap';
        6 : R := '~Abrir';
        7 : R := '~'#$99'ppna';
        8 : R := '~'#$8F'bn';
        9 : R := #$8A'J'#$82#$AD'(~O)';
        10 : R := #$B4#$F2#$BF#$AA'(~O)';
        11 : R := #$BF#$AD#$B1#$E2'(~O)';
        12 : R := '~'#$8E#$E2#$AA#$E0#$EB#$E2#$EC;
        13 : R := '(~O)'#$AE#$CA#$E1;
        14 : R := '~Deschide';
      End;
    419 :
      Case Lg Of
        1 : R := 'System ~settings...';
        2 : R := 'System~einstellungen...';
        3 : R := '~Par'#$A0'metros del sistema...';
        4 : R := '~Parametri di sistema...';
        5 : R := '~Cil'#$89'simet e sistemit...';
        6 : R := '~Defini'#$87#$E4'es do sistema...';
        7 : R := '~Systeminst'#$84'llningar...';
        8 : R := '~Systemindstillinger...';
        9 : R := #$83'V'#$83'X'#$83'e'#$83#$80#$90#$DD#$92#$E8'(~P)...';
        10 : R := #$CF#$B5#$CD#$B3#$C9#$E8#$D6#$C3'(~P)...';
        11 : R := #$BD#$C3#$BD#$BA#$C5#$DB' '#$BC#$B3#$C1#$A4'(~P)...';
        12 : R := #$8F#$A0#$E0'~'#$A0#$AC#$A5#$E2#$E0#$EB' '#$E1#$A8#$E1#$E2#$A5#$AC#$EB'...';
        13 : R := '...(~S)'#$EF#$A8#$D8#$E6#$E4#$C7' '#$AA#$C7#$CF#$C7#$CF#$D9#$C7;
        14 : R := '~Set'#$C7'ri sistem...';
      End;
    420 :
      Case Lg Of
        1 : R := '~Properties';
        2 : R := '~Eigenschaften';
        3 : R := '~Propiedades';
        4 : R := '~Propriet'#$85;
        5 : R := '~Vetit'#$89;
        6 : R := '~Propriedades';
        7 : R := '~Egenskaper';
        8 : R := '~Egenskaber';
        9 : R := #$83'v'#$83#$8D#$83'p'#$83'e'#$83'B(~R)';
        10 : R := #$CA#$F4#$D0#$D4'(~R)';
        11 : R := #$BC#$D3#$BC#$BA'(~R)';
        12 : R := '~'#$91#$A2#$AE#$A9#$E1#$E2#$A2#$A0;
        13 : R := '(~P)'#$BE#$C6#$A8#$D5#$CE;
        14 : R := '~Propriet'#$C7#$EE'i';
      End;
    421 :
      Case Lg Of
        1 : R := '~Arrange';
        2 : R := '~Anordnen';
        3 : R := '~Reorganizar';
        4 : R := '~Riorganizza';
        5 : R := '~Rirendit';
        6 : R := '~Reorganizar';
        7 : R := '~Ordna om';
        8 : R := '~Omarranger';
        9 : R := #$90#$AE#$97#$F1'(~G)';
        10 : R := #$D6#$D8#$D0#$C2#$C5#$C5#$C1#$D0'(~G)';
        11 : R := #$C0#$E7#$B9#$E8#$BF#$AD'(~G)';
        12 : R := '~'#$93#$AF#$AE#$E0#$EF#$A4#$AE#$E7#$A8#$E2#$EC;
        13 : R := '(~R)'#$A9#$EA#$CA#$D1#$CA#$E4#$C7' '#$C9#$CF#$A8#$D9#$C7;
        14 : R := '~Aranjeaz'#$C7;
      End;
    422 :
      Case Lg Of
        1 : R := '~Detailed statistics...';
        2 : R := '~Detaillierte Statistik...';
        3 : R := 'E~stad'#$A1'sticas detalladas...';
        4 : R := '~Statistiche dettagliate...';
        5 : R := '~Statistika t'#$89' detajuara...';
        6 : R := '~Estat'#$A1'sticas detalhadas...';
        7 : R := '~Detaljerad statistik...';
        8 : R := '~Detaljeret statistik...';
        9 : R := #$8F#$DA#$8D#$D7#$82#$C8#$93#$9D#$8C'v(~S)...';
        10 : R := #$CF#$EA#$CF#$B8#$CD#$B3#$BC#$C6'(~S)...';
        11 : R := #$BB#$F3#$BC#$BC' '#$C5#$EB#$B0#$E8'(~S)...';
        12 : R := '~'#$8F#$AE#$A4#$E0#$AE#$A1#$AD#$A0#$EF' '#$E1#$E2#$A0#$E2#$A8#$E1#$E2#$A8
        + #$AA#$A0'...';
        13 : R := '...(~S)'#$C9#$E4#$D5#$E1#$E5' '#$AA#$A8#$EA#$C6#$A8#$D5#$CD#$C7;
        14 : R := 'Statistici ~detaliate...';
      End;
    423 :
      Case Lg Of
        1 : R := 'S~ort';
        2 : R := '~Sortieren';
        3 : R := '~Ordenar';
        4 : R := '~Ordina';
        5 : R := '~Rendit';
        6 : R := '~Ordenar';
        7 : R := '~Sortera';
        8 : R := '~Sort'#$82'r';
        9 : R := #$95#$C0#$82#$D7#$91#$D6#$82#$A6'(~O)';
        10 : R := #$C5#$C5#$D0#$F2'(~O)';
        11 : R := #$C1#$A4#$B7#$C4'(~O)';
        12 : R := '~'#$91#$AE#$E0#$E2#$A8#$E0#$AE#$A2#$AA#$A0;
        13 : R := '(~S)'#$D2#$D1#$E1;
        14 : R := '~Sorteaz'#$C7;
      End;
    424 :
      Case Lg Of
        1 : R := 'Settings';
        2 : R := 'Einstellungen';
        3 : R := 'Par'#$A0'metros';
        4 : R := 'Impostazioni';
        5 : R := 'Parametrat';
        6 : R := 'Par'#$83'metros';
        7 : R := 'Inst'#$84'llningar';
        8 : R := 'Indstillinger';
        9 : R := #$90#$DD#$92#$E8;
        10 : R := #$C9#$E8#$D6#$C3;
        11 : R := #$BC#$B3#$C1#$A4;
        12 : R := #$8F#$A0#$E0#$A0#$AC#$A5#$E2#$E0#$EB;
        13 : R := #$AA#$C7#$CF#$C7#$CF#$D9#$9D#$C7;
        14 : R := 'Set'#$C7'ri';
      End;
    425 :
      Case Lg Of
        1 : R := 'Page 1 of 1';
        2 : R := 'Seite 1 von 1';
        3 : R := 'P'#$A0'gina 1 de 1';
        4 : R := 'Pagina 1 di 1';
        5 : R := 'Faqja 1 nga 1';
        6 : R := 'P'#$A0'gina 1 de 1';
        7 : R := 'Sida 1 av 1';
        8 : R := 'Side 1 af 1';
        9 : R := '1/1 '#$83'y'#$81'['#$83'W';
        10 : R := #$B5#$DA' 1 '#$D2#$B3#$A3#$AC#$B9#$B2' 1 '#$D2#$B3;
        11 : R := '1/1 '#$C6#$E4#$C0#$CC#$C1#$F6;
        12 : R := #$91#$E2#$E0#$A0#$AD#$A8#$E6#$A0' 1 '#$A8#$A7' 1';
        13 : R := '1 '#$F2#$E5' 1 '#$C9#$CD#$E1#$D5#$E4#$C7;
        14 : R := 'Pagina 1 din 1';
      End;
    426 :
      Case Lg Of
        1 : R := 'The desktop changes language at once.';
        2 : R := 'Der Desktop wechselt sofort die Sprache.';
        3 : R := 'El escritorio cambia de idioma al momento.';
        4 : R := 'Il desktop cambia lingua subito.';
        5 : R := 'Desktopi ndryshon gjuh'#$89' menj'#$89'her'#$89'.';
        6 : R := 'O ambiente muda de idioma de imediato.';
        7 : R := 'Skrivbordet byter spr'#$86'k direkt.';
        8 : R := 'Skrivebordet skifter sprog med det samme.';
        9 : R := #$83'f'#$83'X'#$83'N'#$83'g'#$83'b'#$83'v'#$82#$CD#$82#$B7#$82#$AE#$82#$C9
        + #$90#$D8#$82#$E8#$91#$D6#$82#$ED#$82#$E8#$82#$DC#$82#$B7#$81'B';
        10 : R := #$D7#$C0#$C3#$E6#$C1#$A2#$BC#$B4#$C7#$D0#$BB#$BB#$D3#$EF#$D1#$D4#$A1#$A3;
        11 : R := #$B9#$D9#$C5#$C1' '#$C8#$AD#$B8#$E9' '#$BE#$F0#$BE#$EE#$B0#$A1' '#$B9#$D9
        + #$B7#$CE' '#$B9#$D9#$B2#$F2#$B4#$CF#$B4#$D9'.';
        12 : R := #$90#$A0#$A1#$AE#$E7#$A8#$A9' '#$E1#$E2#$AE#$AB' '#$E1#$AC#$A5#$AD#$A8#$E2
        + ' '#$EF#$A7#$EB#$AA' '#$E1#$E0#$A0#$A7#$E3'.';
        13 : R := '.'#$C7#$D1#$E8#$E1' '#$A9#$CA#$E3#$E5#$E4#$C7' '#$AE#$D7#$D3' '#$C9#$F7
        + #$E4' '#$D1#$EA#$F7#$CA#$CA;
        14 : R := 'Desktopul '#$8C#$AD'i schimb'#$C7' limba imediat.';
      End;
    427 :
      Case Lg Of
        1 : R := 'Cu~t';
        2 : R := '~Ausschneiden';
        3 : R := 'Co~rtar';
        4 : R := '~Taglia';
        5 : R := '~Prit';
        6 : R := 'Recor~tar';
        7 : R := '~Klipp ut';
        8 : R := '~Klip';
        9 : R := #$90#$D8#$82#$E8#$8E#$E6#$82#$E8'(~T)';
        10 : R := #$BC#$F4#$C7#$D0'(~T)';
        11 : R := #$C0#$DF#$B6#$F3#$B3#$BB#$B1#$E2'(~T)';
        12 : R := '~'#$82#$EB#$E0#$A5#$A7#$A0#$E2#$EC;
        13 : R := '(~T)'#$BE#$E2;
        14 : R := '~Taie';
      End;
    428 :
      Case Lg Of
        1 : R := '~Copy';
        2 : R := '~Kopieren';
        3 : R := '~Copiar';
        4 : R := '~Copia';
        5 : R := '~Kopjo';
        6 : R := '~Copiar';
        7 : R := '~Kopiera';
        8 : R := 'K~opier';
        9 : R := #$83'R'#$83's'#$81'[(~C)';
        10 : R := #$B8#$B4#$D6#$C6'(~C)';
        11 : R := #$BA#$B9#$BB#$E7'(~C)';
        12 : R := '~'#$8A#$AE#$AF#$A8#$E0#$AE#$A2#$A0#$E2#$EC;
        13 : R := '(~C)'#$AF#$D3#$E6;
        14 : R := '~Copiaz'#$C7;
      End;
    429 :
      Case Lg Of
        1 : R := '~Paste';
        2 : R := '~Einf'#$81'gen';
        3 : R := '~Pegar';
        4 : R := '~Incolla';
        5 : R := 'N~git';
        6 : R := 'C~olar';
        7 : R := 'Klistra ~in';
        8 : R := '~Inds'#$91't';
        9 : R := #$93'\'#$82#$E8#$95't'#$82#$AF'(~P)';
        10 : R := #$D5#$B3#$CC#$F9'(~P)';
        11 : R := #$BA#$D9#$BF#$A9#$B3#$D6#$B1#$E2'(~P)';
        12 : R := #$82#$E1#$E2'~'#$A0#$A2#$A8#$E2#$EC;
        13 : R := '(~P)'#$F8#$D5#$E4;
        14 : R := '~Lipe'#$AD'te';
      End;
    430 :
      Case Lg Of
        1 : R := 'Select ~all';
        2 : R := '~Alles ausw'#$84'hlen';
        3 : R := 'Seleccionar ~todo';
        4 : R := 'Seleziona ~tutto';
        5 : R := 'P'#$89'rzgjidh ~t'#$89' gjitha';
        6 : R := 'Selecionar ~tudo';
        7 : R := 'Markera ~allt';
        8 : R := 'Marker ~alt';
        9 : R := #$82#$B7#$82#$D7#$82#$C4#$91'I'#$91#$F0'(~A)';
        10 : R := #$C8#$AB#$D1#$A1'(~A)';
        11 : R := #$B8#$F0#$B5#$CE' '#$BC#$B1#$C5#$C3'(~A)';
        12 : R := #$82#$EB#$A4#$A5#$AB#$A8#$E2#$EC' ~'#$A2#$E1#$A5;
        13 : R := '(~A)'#$FB#$E3#$E4#$C7' '#$CF#$EA#$CF#$CD#$CA;
        14 : R := 'Selecteaz'#$C7' t~otul';
      End;
    431 :
      Case Lg Of
        1 : R := '~Refresh';
        2 : R := '~Aktualisieren';
        3 : R := '~Actualizar';
        4 : R := 'A~ggiorna';
        5 : R := '~Rifresko';
        6 : R := '~Atualizar';
        7 : R := '~Uppdatera';
        8 : R := '~Opdater';
        9 : R := #$8D#$C5#$90'V'#$95'\'#$8E#$A6'(~R)';
        10 : R := #$CB#$A2#$D0#$C2'(~R)';
        11 : R := #$BB#$F5#$B7#$CE' '#$B0#$ED#$C4#$A7'(~R)';
        12 : R := '~'#$8E#$A1#$AD#$AE#$A2#$A8#$E2#$EC;
        13 : R := '(~R)'#$AB#$EA#$CF#$CD#$CA;
        14 : R := '~Actualizeaz'#$C7;
      End;
    432 :
      Case Lg Of
        1 : R := '~Delete...';
        2 : R := '~L'#$94'schen...';
        3 : R := '~Eliminar...';
        4 : R := '~Elimina...';
        5 : R := '~Fshi...';
        6 : R := 'E~xcluir...';
        7 : R := '~Ta bort...';
        8 : R := '~Slet...';
        9 : R := #$8D#$ED#$8F#$9C'(~D)...';
        10 : R := #$C9#$BE#$B3#$FD'(~D)...';
        11 : R := #$BB#$E8#$C1#$A6'(~D)...';
        12 : R := '~'#$93#$A4#$A0#$AB#$A8#$E2#$EC'...';
        13 : R := '...(~D)'#$BA#$D0#$CD;
        14 : R := #$B8'te~rge...';
      End;
    433 :
      Case Lg Of
        1 : R := 'Re~name...';
        2 : R := '~Umbenennen...';
        3 : R := 'Cambiar ~nombre...';
        4 : R := 'Ri~nomina...';
        5 : R := 'Ri~em'#$89'rto...';
        6 : R := 'Re~nomear...';
        7 : R := 'Byt ~namn...';
        8 : R := 'O~md'#$9B'b...';
        9 : R := #$96#$BC#$91'O'#$82#$CC#$95#$CF#$8D'X(~N)...';
        10 : R := #$D6#$D8#$C3#$FC#$C3#$FB'(~N)...';
        11 : R := #$C0#$CC#$B8#$A7' '#$B9#$D9#$B2#$D9#$B1#$E2'(~N)...';
        12 : R := #$8F#$A5#$E0#$A5'~'#$A8#$AC#$A5#$AD#$AE#$A2#$A0#$E2#$EC'...';
        13 : R := '...(~N)'#$C9#$EA#$E5#$D3#$CA' '#$C9#$CF#$A8#$D9#$C7;
        14 : R := 'Rede~nume'#$AD'te...';
      End;
  End;
  TrGet := R;
End;
{ --- fin des traductions du bureau --- }

Function Tr(S : String) : String;
Var K : LongInt;
Begin
  Tr := S;
  If (LangTr <= 0) Or (S = '') Then Exit;
  K := TrIdx(S);
  If K >= 0 Then Tr := TrGet(K, LangTr);
End;

{ titre d'une fenetre : "Systeme - Parametres" -> deux parties traduites }
Function TrTitle(S : String) : String;
Var P : LongInt;
Begin
  P := Pos(' - ', S);
  If (LangTr > 0) And (P > 0) And (TrIdx(S) < 0) Then
    TrTitle := Tr(Copy(S, 1, P - 1)) + ' - ' + Tr(Copy(S, P + 3, 255))
  Else TrTitle := Tr(S);
End;

{ page de codes de l'affichage de la langue N }
Function LangCpOf(N : LongInt) : LongInt;
Begin
  Case N Of
    9 : LangCpOf := 932;
    10 : LangCpOf := 1381;
    11 : LangCpOf := 949;
    12 : LangCpOf := 866;
    13 : LangCpOf := 864;
    14 : LangCpOf := 852;
  Else
    LangCpOf := 850;
  End;
End;

{ langue N pour le dessin du bureau : la file de messages de PMSHELL
  prend la page de codes de la langue (les programmes lances gardent la
  leur, 850) }
Procedure LangApply(N : LongInt);
Begin
  LangTr := N;
  If Hmq <> 0 Then Dummy := WinSetCp(Hmq, LangCpOf(N));
End;

{ premier octet d'un caractere a double octet dans la langue du bureau }
Function TrLead(B : LongInt) : Boolean;
Begin
  If LangTr = 9 Then TrLead := ((B >= $81) And (B <= $9F)) Or ((B >= $E0) And (B <= $FC))
  Else If (LangTr = 10) Or (LangTr = 11) Then TrLead := (B >= $A1) And (B <= $FE)
  Else TrLead := False;
End;

Procedure ShowMsg(Text, Cap : String; Style : LongInt);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z(Tr(Text)), Z2(Tr(Cap)), 0, Style Or MB_MOVEABLE);
End;

Function PrfStr(App, Key : String) : String;
Var B : Array[0..299] Of Byte;
Begin
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z(App), Z2(Key), 0, LongInt(@B), 290);
  PrfStr := GetZ(LongInt(@B));
End;

Procedure PrfSet(App, Key, Value : String);
Var B : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@B), Value);
  If Value = '' Then Dummy := PrfWriteProfileString(-1, Z(App), Z2(Key), 0)
  Else Dummy := PrfWriteProfileString(-1, Z(App), Z2(Key), LongInt(@B));
End;

Function PrfInt(App, Key : String) : LongInt;
Var V, C : LongInt;
Begin
  Val(PrfStr(App, Key), V, C);
  If C <> 0 Then V := 0;
  PrfInt := V;
End;

{ lecteurs reseau permanents (case "Se reconnecter a l'ouverture de
  session" de l'Explorateur OS2-Zero) : OS2.INI, application
  PM_NetworkDrives, cle = lettre, valeur = \\serveur\partage TAB
  utilisateur TAB #cle NT. DosFSAttach avec l'option L (connexion
  differee) : SMB.IFS ouvre la session au premier acces, le bureau
  n'attend pas un serveur eteint. \\VBOXSVR\nom : dossier partage de
  VirtualBox, rattache par VBOXSF.IFS (option L aussi). }
Procedure NetRestore;
Var C : Char; S, R, U, H, Fsd : String; K, P : LongInt; B : Array[0..767] Of Byte;
Begin
  For C := 'D' To 'Z' Do
  Begin
    S := PrfStr('PM_NetworkDrives', C);
    If S = '' Then Continue;
    K := Pos(Chr(9), S);
    If K = 0 Then Continue;
    R := Copy(S, 1, K - 1); Delete(S, 1, K);
    K := Pos(Chr(9), S);
    If K = 0 Then Continue;
    U := Copy(S, 1, K - 1); H := Copy(S, K + 1, 255);
    Fsd := 'SMB';
    If Copy(UpStr(R), 1, 10) = '\\VBOXSVR\' Then Fsd := 'VBOXSF';
    If Not FileExists('C:\' + Fsd + '.IFS') Then Continue;
    P := 0;
    PutZ(LongInt(@B) + P, R); P := P + Length(R) + 1;
    PutZ(LongInt(@B) + P, U); P := P + Length(U) + 1;
    PutZ(LongInt(@B) + P, H); P := P + Length(H) + 1;
    PutZ(LongInt(@B) + P, 'L'); P := P + 2;
    Dummy := DosFSAttach(Z(C + ':'), Z2(Fsd), LongInt(@B), P, 0);
  End;
End;

{ lecteur reseau : \\serveur\partage (DosQueryFSAttach, FSAT_REMOTEDRV) }
Function RemoteOf(K : LongInt) : String;
Var Cb, N : LongInt; B : Array[0..299] Of Byte;
Begin
  RemoteOf := '';
  Cb := 300;
  If DosQueryFSAttach(Z(Chr(65 + K) + ':'), 0, 1, LongInt(@B), LongInt(@Cb)) <> 0 Then Exit;
  If (B[0] <> 4) Or (B[1] <> 0) Then Exit;
  N := B[2] + B[3] * 256;
  RemoteOf := GetZ(LongInt(@B) + 8 + N + 1 + B[4] + B[5] * 256 + 1);
End;

{ ==================================================================== }
{ Objets et vues : tables d'enregistrements qui doublent quand elles     }
{ sont pleines (pas de limite fixe)                                     }
{ ==================================================================== }

Function It(K : LongInt) : PItem;
Begin
  It := Pointer(ItemBuf + K * SizeOf(TItem));
End;

Function Vw(V : LongInt) : PView;
Begin
  Vw := Pointer(ViewBuf + V * SizeOf(TView));
End;

{ agrandir une table : nouveau bloc (mis a zero), copie, ancien rendu }
Procedure Grow(Var Buf, Cap : LongInt; Sz : LongInt);
Var P : Pointer; N, K : LongInt;
Begin
  If Cap <= 0 Then N := 64 Else N := Cap * 2;
  GetMem(P, N * Sz);
  For K := 0 To N * Sz - 1 Do WrB(LongInt(P) + K, 0);
  If Buf <> 0 Then
  Begin
    For K := 0 To Cap * Sz - 1 Do WrB(LongInt(P) + K, RdB(Buf + K));
    FreeMem(Pointer(Buf), Cap * Sz);
  End;
  Buf := LongInt(P);
  Cap := N;
End;

Function NewItem(V, Icon, Obj : LongInt; Name, Path : String) : LongInt;
Var K, F : LongInt;
Begin
  F := -1;
  For K := ItemCap - 1 DownTo 0 Do
    If It(K)^.Use = 0 Then F := K;
  If F < 0 Then
  Begin
    F := ItemCap;
    Grow(ItemBuf, ItemCap, SizeOf(TItem));
  End;
  If F >= 0 Then
  Begin
    It(F)^.Use := 1; It(F)^.View := V; It(F)^.Icon := Icon; It(F)^.Obj := Obj; It(F)^.Name := Name; It(F)^.Path := Path;
    It(F)^.X := 0; It(F)^.Top := 0; It(F)^.Size := 0; It(F)^.Shadow := 0; It(F)^.Mark := 0;
  End;
  NewItem := F;
End;

Procedure ClearItems(V : LongInt);
Var K : LongInt;
Begin
  For K := 0 To ItemCap - 1 Do
    If (It(K)^.Use <> 0) And (It(K)^.View = V) Then It(K)^.Use := 0;
  Vw(V)^.Sel := -1;
End;

Function ViewOf(Hwnd : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  For K := 0 To ViewCap - 1 Do
    If (Vw(K)^.Use <> 0) And ((Vw(K)^.Client = Hwnd) Or (Vw(K)^.Frame = Hwnd)) Then R := K;
  ViewOf := R;
End;

Function ClientH(V : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[3] := 0;
  Dummy := WinQueryWindowRect(Vw(V)^.Client, LongInt(@Rc));
  ClientH := Rc[3];
End;

Function ClientW(V : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[2] := 0;
  Dummy := WinQueryWindowRect(Vw(V)^.Client, LongInt(@Rc));
  ClientW := Rc[2];
End;

{ hauteur de la banderole des trophees (dossier Jeux seulement) }
Function BanH(V : LongInt) : LongInt;
Begin
  If Vw(V)^.Kind = VK_GAMES Then BanH := BanHt Else BanH := 0;
End;

{ le point (X, Y) du client est-il dans la banderole ? }
Function InBanner(V, Y : LongInt) : Boolean;
Begin
  InBanner := (BanH(V) > 0) And (Y >= ClientH(V) - BanH(V));
End;

{ rectangle (coordonnees du client) de la cellule de l'objet K }
Procedure CellRect(K : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Var V : LongInt;
Begin
  V := It(K)^.View;
  X1 := It(K)^.X; X2 := It(K)^.X + CW;
  Y2 := ClientH(V) - BanH(V) - (It(K)^.Top - Vw(V)^.Top);
  Y1 := Y2 - CH;
End;

Procedure InvalItem(K : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (K < 0) Or (It(K)^.Use = 0) Then Exit;
  CellRect(K, Rc[0], Rc[1], Rc[2], Rc[3]);
  { la troisieme ligne d'un titre long depasse la cellule vers le bas }
  Rc[1] := Rc[1] - 16;
  Dummy := WinInvalidateRect(Vw(It(K)^.View)^.Client, LongInt(@Rc), 1);
End;

{ objet choisi : l'objet courant de la vue ou un objet marque (Ctrl+clic,
  Selectionner tout) }
Function IsSel(K : LongInt) : Boolean;
Begin
  IsSel := False;
  If (K < 0) Or (It(K)^.Use = 0) Then Exit;
  IsSel := (It(K)^.Mark <> 0) Or (Vw(It(K)^.View)^.Sel = K);
End;

{ enlever les marques de la vue V }
Procedure ClearMarks(V : LongInt);
Var K : LongInt;
Begin
  For K := 0 To ItemCap - 1 Do
    If (It(K)^.Use <> 0) And (It(K)^.View = V) And (It(K)^.Mark <> 0) Then
    Begin
      It(K)^.Mark := 0;
      InvalItem(K);
    End;
End;

{ un seul objet choisi : K (ou aucun, -1) }
Procedure SelectItem(V, K : LongInt);
Begin
  ClearMarks(V);
  If Vw(V)^.Sel = K Then Exit;
  InvalItem(Vw(V)^.Sel);
  Vw(V)^.Sel := K;
  InvalItem(K);
End;

{ Ctrl+clic : ajouter K au choix ou l'en retirer }
Procedure ToggleItem(V, K : LongInt);
Begin
  If K < 0 Then Exit;
  If IsSel(K) Then
  Begin
    It(K)^.Mark := 0;
    If Vw(V)^.Sel = K Then Vw(V)^.Sel := -1;
  End
  Else
  Begin
    If (Vw(V)^.Sel >= 0) And (It(Vw(V)^.Sel)^.Use <> 0) Then It(Vw(V)^.Sel)^.Mark := 1;
    It(K)^.Mark := 1;
    Vw(V)^.Sel := K;
  End;
  InvalItem(K);
End;

{ Selectionner tout }
Procedure SelectAll(V : LongInt);
Var K : LongInt;
Begin
  For K := 0 To ItemCap - 1 Do
    If (It(K)^.Use <> 0) And (It(K)^.View = V) Then It(K)^.Mark := 1;
  Dummy := WinInvalidateRect(Vw(V)^.Client, 0, 1);
End;

{ Inverser la selection }
Procedure SelectInvert(V : LongInt);
Var K : LongInt; B : Boolean;
Begin
  For K := 0 To ItemCap - 1 Do
    If (It(K)^.Use <> 0) And (It(K)^.View = V) Then
    Begin
      B := IsSel(K);
      If B Then It(K)^.Mark := 0 Else It(K)^.Mark := 1;
    End;
  Vw(V)^.Sel := -1;
  Dummy := WinInvalidateRect(Vw(V)^.Client, 0, 1);
End;

{ objets sur lesquels agit une commande : tout le choix si K en fait
  partie, sinon K seul ; dans SelK[0..SelN-1] }
Procedure GatherSel(V, K : LongInt);
Var J : LongInt;
Begin
  SelN := 0;
  If (K >= 0) And Not IsSel(K) Then
  Begin
    SelK[0] := K; SelN := 1;
    Exit;
  End;
  If (K >= 0) Then
  Begin
    SelK[0] := K; SelN := 1;
  End;
  For J := 0 To ItemCap - 1 Do
    If (SelN < MAXSEL) And (J <> K) And (It(J)^.Use <> 0) And (It(J)^.View = V) And IsSel(J) Then
    Begin
      SelK[SelN] := J;
      Inc(SelN);
    End;
End;

Function HitItem(V, X, Y : LongInt) : LongInt;
Var K, R, X1, Y1, X2, Y2 : LongInt;
Begin
  R := -1;
  { banderole des trophees : pas d'objet dessous }
  If InBanner(V, Y) Then
  Begin
    HitItem := -1;
    Exit;
  End;
  For K := 0 To ItemCap - 1 Do
    If (It(K)^.Use <> 0) And (It(K)^.View = V) Then
    Begin
      CellRect(K, X1, Y1, X2, Y2);
      If (X >= X1 + 8) And (X < X2 - 8) And (Y >= Y1 + 4) And (Y < Y2 - 2) Then R := K;
    End;
  HitItem := R;
End;

{ position d'une icone du bureau (OS2.INI, application PMSHELL) }
Procedure LoadPos(K : LongInt);
Var B : Array[0..63] Of Byte; S : String; P, X, Y, C : LongInt;
Begin
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z('PMSHELL'), Z2('POS ' + It(K)^.Name), 0, LongInt(@B), 60);
  S := GetZ(LongInt(@B));
  P := Pos(',', S);
  If P > 1 Then
  Begin
    Val(Copy(S, 1, P - 1), X, C);
    If C = 0 Then Val(Copy(S, P + 1, 20), Y, C);
    If (C = 0) And (X >= 0) And (X < ScrW - 16) And (Y >= 0) And (Y < ScrH - 16) Then
    Begin
      It(K)^.X := X; It(K)^.Top := Y;
    End;
  End;
End;

Procedure SavePos(K : LongInt);
Var B : Array[0..63] Of Byte;
Begin
  PutZ(LongInt(@B), IStr(It(K)^.X) + ',' + IStr(It(K)^.Top));
  Dummy := PrfWriteProfileString(-1, Z('PMSHELL'), Z2('POS ' + It(K)^.Name), LongInt(@B));
End;

{ disposition : colonnes (bureau) ou lignes (dossier) }
Procedure Layout(V : LongInt);
Var K, N, Cols, Rows, W, H : LongInt;
Begin
  W := ClientW(V); H := ClientH(V);
  N := 0; Rows := 0;
  If Vw(V)^.Kind = VK_DESK Then
  Begin
    Rows := MaxI(1, (H - 8) Div CH);
    For K := 0 To ItemCap - 1 Do
      If (It(K)^.Use <> 0) And (It(K)^.View = V) Then
      Begin
        It(K)^.X := 8 + (N Div Rows) * CW;
        It(K)^.Top := 8 + (N Mod Rows) * CH;
        LoadPos(K);
        Inc(N);
      End;
  End
  Else
  Begin
    Cols := MaxI(1, (W - 8) Div CW);
    For K := 0 To ItemCap - 1 Do
      If (It(K)^.Use <> 0) And (It(K)^.View = V) Then
      Begin
        It(K)^.X := 8 + (N Mod Cols) * CW;
        It(K)^.Top := 8 + (N Div Cols) * CH;
        Inc(N);
      End;
    Vw(V)^.Max := 8 + ((N + Cols - 1) Div Cols) * CH;
  End;
End;

Procedure UpdScroll(V : LongInt);
Var Sb, H, M : LongInt;
Begin
  If Vw(V)^.Kind = VK_DESK Then Exit;
  Sb := WinWindowFromID(Vw(V)^.Frame, FID_VERTSCROLL);
  If Sb = 0 Then Exit;
  H := ClientH(V) - BanH(V);
  M := MaxI(0, Vw(V)^.Max - H);
  If Vw(V)^.Top > M Then Vw(V)^.Top := M;
  If Vw(V)^.Top < 0 Then Vw(V)^.Top := 0;
  Dummy := WinSendMsg(Sb, SBM_SETSCROLLBAR, Vw(V)^.Top, Mk2(0, M));
  Dummy := WinSendMsg(Sb, SBM_SETTHUMBSIZE, Mk2(H, MaxI(H, Vw(V)^.Max)), 0);
End;

{ defilement d'un dossier (Top a change depuis OldTop) : seule la zone des
  objets, sous la banderole des trophees du dossier Jeux, est decalee par
  WinScrollWindow et la bande decouverte est redessinee ; la banderole ne
  bouge pas et n'est jamais effacee. Si le dossier n'est pas la fenetre
  active (une autre fenetre pourrait le recouvrir) ou si le pas depasse la
  zone, la zone des objets seule est redessinee. }
Procedure ScrollView(V, OldTop : LongInt);
Var D, R : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  D := Vw(V)^.Top - OldTop;
  If D = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := ClientW(V); Rc[3] := ClientH(V) - BanH(V);
  R := 0;
  If (AbsI(D) < Rc[3]) And (WinQueryActiveWindow(HWND_DESKTOP) = Vw(V)^.Frame) Then
    R := WinScrollWindow(Vw(V)^.Client, 0, D, LongInt(@Rc), 0, 0, 0, 2);
  If R <> 2 Then Dummy := WinInvalidateRect(Vw(V)^.Client, LongInt(@Rc), 1);
End;

{ faire voir l'objet K (defilement) }
Procedure ShowItem(K : LongInt);
Var V, H, T0 : LongInt;
Begin
  V := It(K)^.View;
  If Vw(V)^.Kind = VK_DESK Then Exit;
  H := ClientH(V) - BanH(V);
  T0 := Vw(V)^.Top;
  If It(K)^.Top < Vw(V)^.Top Then Vw(V)^.Top := MaxI(0, It(K)^.Top - 8)
  Else If It(K)^.Top + CH > Vw(V)^.Top + H Then Vw(V)^.Top := It(K)^.Top + CH + 8 - H
  Else Exit;
  UpdScroll(V);
  ScrollView(V, T0);
End;

{ contenu d'un dossier }
Function Ent(K : LongInt) : PEnt;
Begin
  Ent := Pointer(EntBuf + K * SizeOf(TEnt));
End;

{ type de l'objet d'apres le nom du fichier }
Procedure FileKind(S : String; IsDir : Boolean; Var Icon, Obj : LongInt);
Var E : String;
Begin
  E := ExtOf(S);
  If IsDir Then
  Begin
    Icon := IC_FOLDER; Obj := OB_DIR;
  End
  Else If (E = 'EXE') Or (E = 'COM') Then
  Begin
    Icon := IC_PROGRAM; Obj := OB_EXE;
  End
  Else If (E = 'CMD') Or (E = 'BAT') Then
  Begin
    Icon := IC_BATCH; Obj := OB_BATCH;
  End
  Else If E = 'WAV' Then
  Begin
    { son numerique : ouvert par Audio numerique }
    Icon := IC_WAVE; Obj := OB_SOUND;
  End
  Else If ((E = 'SON') Or (E = 'MID')) And FileExists('C:\NOTATOR.EXE') Then
  Begin
    { morceau de Notator ou fichier MIDI : ouvert par Notator for OS2-Zero }
    Icon := IC_NOTATOR; Obj := OB_SONG;
  End
  Else If ((E = 'MP3') Or (E = 'M3U')) And FileExists('C:\MP3PLAY.EXE') Then
  Begin
    { musique MP3 ou liste de lecture : ouverte par le Lecteur MP3 }
    Icon := IC_MP3PLAY; Obj := OB_MP3;
  End
  Else If ((E = 'BMP') Or (E = 'PCX') Or (E = 'GIF') Or (E = 'PNG') Or (E = 'JPG') Or (E = 'JPE') Or
           (E = 'TIF') Or (E = 'ICO') Or (E = 'CUR') Or (E = 'PPM') Or (E = 'LBM') Or (E = 'DIB')) And
          (PaintPath <> '') Then
  Begin
    { image : ouverte par Paint }
    Icon := IC_PAINT; Obj := OB_IMAGE;
  End
  Else If ((E = 'DOC') Or (E = 'DOCX') Or (E = 'WPD') Or (E = 'GAT') Or (E = 'GPX') Or (E = 'PDF')) And
          (WordiumPath <> '') Then
  Begin
    { document (Word, WorDium, MonsterBook, PDF) : ouvert par WorDium }
    Icon := IC_WORDIUM; Obj := OB_WORDDOC;
  End
  Else If ((E = 'HTM') Or (E = 'HTML')) And (BrowserPath <> '') Then
  Begin
    { page HTML : ouverte par le Navigateur Web }
    Icon := IC_WEB; Obj := OB_HTML;
  End
  Else If ((E = 'TXT') Or (E = 'INI') Or (E = 'LOG') Or (E = 'PAS') Or (E = 'CFG') Or (E = 'SYS') Or
           (E = 'ME')) And FileExists('C:\NOTEPAD.EXE') Then
  Begin
    { texte : ouvert par le Bloc-notes }
    Icon := IC_NOTEPAD; Obj := OB_TEXT;
  End
  Else If ((E = 'ZIP') Or (E = 'ARJ') Or (E = 'LZH') Or (E = 'LHA') Or (E = 'ARC') Or (E = 'ZOO') Or
           (E = 'GZ') Or (E = 'TGZ') Or (E = 'TAR') Or (E = 'BZ2') Or (E = 'TBZ') Or (E = 'Z') Or
           (E = 'XZ') Or (E = 'LZM') Or (E = 'PAK') Or (E = 'CPI')) And FileExists('C:\ARCHIVE.EXE') Then
  Begin
    { archive compressee : ouverte par Archive compresse }
    Icon := IC_ARCHIVE; Obj := OB_ARCFILE;
  End
  Else If ((E = 'XLC') Or (E = 'XLS') Or (E = 'XLSX')) And (ExcelsiorPath <> '') Then
  Begin
    { classeur (Excelsior, Excel) : ouvert par Excelsior }
    Icon := IC_EXCELSIOR; Obj := OB_XLSDOC;
  End
  Else
  Begin
    Icon := IC_FILE; Obj := OB_DATA;
  End;
End;

Procedure AddSorted(V : LongInt; Dir : String);
Var H, N, A, Cnt, Rc, K, J, T, Icon, Obj, Off : LongInt; S, Ts : String;
Begin
  Cnt := 0;
  H := -1; N := 1;
  Rc := DosFindFirst(Z(Dir + '*.*'), LongInt(@H), $37, LongInt(@FindBuf), 4096, LongInt(@N), 1);
  While (Rc = 0) And (N > 0) Do
  Begin
    Off := 0;
    While N > 0 Do
    Begin
      A := RdL(LongInt(@FindBuf) + Off + 24);
      S := '';
      For K := 0 To RdB(LongInt(@FindBuf) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@FindBuf) + Off + 29 + K));
      If (S <> '.') And (S <> '..') Then
      Begin
        If Cnt >= EntCap Then Grow(EntBuf, EntCap, SizeOf(TEnt));
        { repertoires d'abord (cle "0nom"), puis fichiers ("1nom") }
        If (A And $10) <> 0 Then Ent(Cnt)^.Key := '0' + S Else Ent(Cnt)^.Key := '1' + S;
        Ent(Cnt)^.Size := RdL(LongInt(@FindBuf) + Off + 16);
        If (A And $10) <> 0 Then Ent(Cnt)^.Size := -1;
        Inc(Cnt);
      End;
      Dec(N);
      If RdL(LongInt(@FindBuf) + Off) = 0 Then N := 0
      Else Off := Off + RdL(LongInt(@FindBuf) + Off);
    End;
    N := 1;
    Rc := DosFindNext(H, LongInt(@FindBuf), 4096, LongInt(@N));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
  { tri par insertion }
  For K := 1 To Cnt - 1 Do
  Begin
    Ts := Ent(K)^.Key; T := Ent(K)^.Size; J := K - 1;
    While (J >= 0) And (UpStr(Ent(J)^.Key) > UpStr(Ts)) Do
    Begin
      Ent(J + 1)^.Key := Ent(J)^.Key; Ent(J + 1)^.Size := Ent(J)^.Size;
      Dec(J);
    End;
    Ent(J + 1)^.Key := Ts; Ent(J + 1)^.Size := T;
  End;
  For K := 0 To Cnt - 1 Do
  Begin
    S := Copy(Ent(K)^.Key, 2, 255);
    FileKind(S, Ent(K)^.Key[1] = '0', Icon, Obj);
    If Obj = OB_DIR Then J := NewItem(V, Icon, Obj, S, Dir + S + '\')
    Else J := NewItem(V, Icon, Obj, S, Dir + S);
    If J >= 0 Then It(J)^.Size := Ent(K)^.Size;
  End;
End;

{ --- Raccourcis (shadows) : OS2.INI, application PMSHELL_RACCOURCIS ;
  cle = conteneur (BUREAU ou chemin du dossier) + '|' + nom, valeur =
  cible (chemin d'un fichier ou d'un dossier, ou *n : objet du systeme
  n) --- }

{ icone et objet d'un objet du systeme }
Procedure SysObjKind(Obj : LongInt; Var Icon : LongInt);
Begin
  Case Obj Of
    OB_SYS : Icon := IC_SYSTEM;
    OB_DRIVES : Icon := IC_DRIVES;
    OB_CMD : Icon := IC_CMD;
    OB_CMDWIN : Icon := IC_CMD;
    OB_DOSFS : Icon := IC_CMD;
    OB_DOSWIN : Icon := IC_CMD;
    OB_DOSA : Icon := IC_DOSBOOT;
    OB_BASHFS, OB_BASHWIN : Icon := IC_BASH;
    OB_WINOS2FS : Icon := IC_WINOS2FS;
    OB_WINOS2WIN : Icon := IC_WINOS2WIN;
    OB_ZPSFS, OB_ZPSWIN : Icon := IC_ZPSHELL;
    OB_SHUTDOWN : Icon := IC_SHUTDOWN;
    OB_WINLIST : Icon := IC_WINLIST;
    OB_INFO : Icon := IC_INFO;
    OB_HELP : Icon := IC_HELP;
    OB_TEMPLATES : Icon := IC_TEMPL;
    OB_SHRED : Icon := IC_SHRED;
    OB_SETUP : Icon := IC_SETUP;
    OB_SYSSET : Icon := IC_SCREEN;
    OB_MOUSE : Icon := IC_MOUSE;
    OB_COUNTRY : Icon := IC_GLOBE;
    OB_COLORS : Icon := IC_PALETTE;
    OB_LANG : Icon := IC_LANG;
    OB_GAMES, OB_MMFOLDER, OB_DEVKIT, OB_PRODUCT, OB_LEISURE, OB_SCIENCE, OB_NETTOOLS, OB_AITOOLS, OB_TECHNO : Icon := IC_FOLDER;
  Else
    Icon := IC_FILE;
  End;
End;

Procedure AddShadows(V : LongInt; Cont : String);
Var Sz, P, K, J, Icon, Obj, C : LongInt; Buf : Pointer; S, Tg, Nm : String; B : Array[0..259] Of Byte;
Begin
  Sz := 0;
  If PrfQueryProfileSize(-1, Z(ShadowApp), 0, LongInt(@Sz)) = 0 Then Exit;
  If Sz <= 0 Then Exit;
  GetMem(Buf, Sz + 2);
  P := LongInt(Buf);
  WrB(P, 0);
  Dummy := PrfQueryProfileString(-1, Z(ShadowApp), 0, 0, P, Sz + 1);
  K := 0;
  While (K < Sz) And (RdB(P + K) <> 0) Do
  Begin
    S := GetZ(P + K);
    K := K + Length(S) + 1;
    J := Pos('|', S);
    If (J > 1) And (UpStr(Copy(S, 1, J - 1)) = UpStr(Cont)) Then
    Begin
      Nm := Copy(S, J + 1, 255);
      B[0] := 0;
      Dummy := PrfQueryProfileString(-1, Z(ShadowApp), Z2(S), 0, LongInt(@B), 256);
      Tg := GetZ(LongInt(@B));
      If (Length(Tg) > 1) And (Tg[1] = '*') Then
      Begin
        Val(Copy(Tg, 2, 10), Obj, C);
        SysObjKind(Obj, Icon);
        Tg := '';
      End
      Else FileKind(Tg, (Length(Tg) > 0) And (Tg[Length(Tg)] = '\'), Icon, Obj);
      { racine d'une unite : icone de l'unite }
      If (Length(Tg) = 3) And (Tg[2] = ':') Then
      Begin
        If Pos('CD-ROM', UpStr(Nm)) > 0 Then Icon := IC_CDROM Else Icon := IC_DISK;
      End;
      J := NewItem(V, Icon, Obj, Nm, Tg);
      If J >= 0 Then It(J)^.Shadow := 1;
    End;
  End;
  FreeMem(Buf, Sz + 2);
End;

{ conteneur des raccourcis d'une vue ou d'un repertoire }
Function ContOf(Dir : String) : String;
Begin
  If UpStr(Dir) = DeskDir Then ContOf := 'BUREAU' Else ContOf := UpStr(Dir);
End;

Function ShadowExists(Cont, Nm : String) : Boolean;
Var B : Array[0..63] Of Byte;
Begin
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z(ShadowApp), Z2(Cont + '|' + Nm), 0, LongInt(@B), 60);
  ShadowExists := B[0] <> 0;
End;

Procedure MakeShadow(Cont, Nm, Target : String);
Var N : LongInt; S : String; B : Array[0..259] Of Byte;
Begin
  S := Nm; N := 2;
  While ShadowExists(Cont, S) Do
  Begin
    S := Nm + ' ' + IStr(N);
    Inc(N);
  End;
  PutZ(LongInt(@B), Target);
  Dummy := PrfWriteProfileString(-1, Z(ShadowApp), Z2(Cont + '|' + S), LongInt(@B));
End;

Procedure DelShadow(Cont, Nm : String);
Begin
  Dummy := PrfWriteProfileString(-1, Z(ShadowApp), Z2(Cont + '|' + Nm), 0);
End;

{ cible d'un objet pour un raccourci }
Function TargetOf(K : LongInt) : String;
Begin
  If It(K)^.Path <> '' Then TargetOf := It(K)^.Path Else TargetOf := '*' + IStr(It(K)^.Obj);
End;

{ --- Modeles : un nouvel objet dans le repertoire Dir --- }
Function UniqueName(Dir, Base, Ext : String) : String;
Var N : LongInt; S : String;
Begin
  S := Base + Ext; N := 2;
  { parametres du systeme (Titre) : avertir au lieu de numeroter }
  If (CfgTitle <> 0) And FileExists(Dir + S) Then
  Begin
    ShowMsg('Un objet nomm'#130' ' + S + ' existe d'#130'j'#133' dans ' + Dir + '.', 'Titre', MB_OK Or MB_WARNING);
    UniqueName := '';
    Exit;
  End;
  While FileExists(Dir + S) Do
  Begin
    S := Base + IStr(N) + Ext;
    Inc(N);
  End;
  UniqueName := S;
End;

Function CreateFromTemplate(Obj : LongInt; Dir : String) : Boolean;
Var S, Txt : String; H, A, W : LongInt;
Begin
  CreateFromTemplate := False;
  Dummy := DosCreateDir(Z(Copy(Dir, 1, Length(Dir) - 1)), 0);
  Case Obj Of
    OB_TPLDIR :
      Begin
        S := UniqueName(Dir, 'Dossier', '');
        If S = '' Then Exit;
        CreateFromTemplate := DosCreateDir(Z(Dir + S), 0) = 0;
      End;
    OB_TPLDATA, OB_TPLCMD :
      Begin
        If Obj = OB_TPLDATA Then
        Begin
          S := UniqueName(Dir, 'Donnees', '.TXT'); Txt := '';
        End
        Else
        Begin
          S := UniqueName(Dir, 'Commandes', '.CMD');
          Txt := '@ECHO OFF' + #13#10 + 'REM Fichier de commandes cree par le bureau' + #13#10;
        End;
        If S = '' Then Exit;
        H := 0; A := 0;
        If DosOpen(Z(Dir + S), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0 Then
        Begin
          W := 0;
          If Txt <> '' Then Dummy := DosWrite(H, Z2(Txt), Length(Txt), LongInt(@W));
          Dummy := DosClose(H);
          CreateFromTemplate := True;
        End;
      End;
  End;
End;

{ Nouveau (menu contextuel du bureau et des dossiers) : dossier, document
  texte vide ou page HTML minimale, nommes sans ecraser un objet existant }
{ en-tete d'une image BMP 24 bits blanche de BmpW x BmpH (Paint) }
Const
  BmpW = 320; BmpH = 240;

Procedure PutLE(Ofs, V, N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do FileBuf[Ofs + K] := (V Shr (K * 8)) And 255;
End;

Function WriteBmp(H : LongInt) : Boolean;
Var K, W, Row, Rows, R : LongInt;
Begin
  For K := 0 To 53 Do FileBuf[K] := 0;
  FileBuf[0] := Ord('B'); FileBuf[1] := Ord('M');
  Row := BmpW * 3;
  PutLE(2, 54 + Row * BmpH, 4); PutLE(10, 54, 4); PutLE(14, 40, 4);
  PutLE(18, BmpW, 4); PutLE(22, BmpH, 4); PutLE(26, 1, 2); PutLE(28, 24, 2);
  PutLE(34, Row * BmpH, 4); PutLE(38, 2835, 4); PutLE(42, 2835, 4);
  W := 0;
  WriteBmp := False;
  If DosWrite(H, LongInt(@FileBuf), 54, LongInt(@W)) <> 0 Then Exit;
  { lignes blanches : 4 lignes de 960 octets par ecriture }
  For K := 0 To 4 * Row - 1 Do FileBuf[K] := 255;
  Rows := BmpH;
  While Rows > 0 Do
  Begin
    R := MinI(4, Rows);
    If DosWrite(H, LongInt(@FileBuf), R * Row, LongInt(@W)) <> 0 Then Exit;
    Rows := Rows - R;
  End;
  WriteBmp := True;
End;

Function CreateNew(Cmd : LongInt; Dir : String) : Boolean;
Var S, Txt : String; H, A, W : LongInt;
Begin
  CreateNew := False;
  If (Dir <> '') And (Dir[Length(Dir)] <> '\') Then Dir := Dir + '\';
  If Cmd = CM_NEWDIR Then
  Begin
    S := UniqueName(Dir, 'Nouveau dossier', '');
    If S = '' Then Exit;
    CreateNew := DosCreateDir(Z(Dir + S), 0) = 0;
    Exit;
  End;
  If Cmd = CM_NEWTXT Then
  Begin
    S := UniqueName(Dir, 'Nouveau document', '.TXT'); Txt := '';
  End
  Else If Cmd = CM_NEWBMP Then
  Begin
    S := UniqueName(Dir, 'Nouvelle image', '.BMP'); Txt := '';
  End
  Else If Cmd = CM_NEWCMD Then
  Begin
    S := UniqueName(Dir, 'Nouveau fichier de commandes', '.CMD');
    Txt := '@ECHO OFF' + #13#10 + 'REM Fichier de commandes cree par le bureau' + #13#10;
  End
  Else
  Begin
    S := UniqueName(Dir, 'Nouvelle page', '.HTML');
    Txt := '<!DOCTYPE html>' + #13#10 + '<html>' + #13#10 + '<head>' + #13#10 +
           '<meta charset="iso-8859-1">' + #13#10 + '<title>Nouvelle page</title>' + #13#10 +
           '</head>' + #13#10 + '<body>' + #13#10 + '<h1>Nouvelle page</h1>' + #13#10 +
           '<p></p>' + #13#10 + '</body>' + #13#10 + '</html>' + #13#10;
  End;
  If S = '' Then Exit;
  H := 0; A := 0;
  If DosOpen(Z(Dir + S), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0 Then
  Begin
    W := 0;
    If Txt <> '' Then Dummy := DosWrite(H, Z2(Txt), Length(Txt), LongInt(@W));
    If Cmd = CM_NEWBMP Then Dummy := Ord(WriteBmp(H));
    Dummy := DosClose(H);
    CreateNew := True;
  End
  Else ShowMsg('Impossible de cr'#130'er ' + Dir + S + '.', 'Nouveau', MB_OK Or MB_ERROR);
End;

{ ==================================================================== }
{ Tri des objets d'une vue (menu contextuel : Trier)                     }
{ ==================================================================== }
{ 0 non trie (ordre d'origine), 1 ordre alphabetique, 2 par categorie
  (dossiers, puis jeux par genre, programmes, documents par type,
  raccourcis ; ordre alphabetique dans chaque categorie). Le choix de
  chaque vue est garde dans OS2.INI (PMSHELL, "TRI vue"). }

Function SortName(V : LongInt) : String;
Begin
  If Vw(V)^.Kind = VK_DESK Then SortName := 'TRI BUREAU'
  Else If Vw(V)^.Kind = VK_DIR Then SortName := 'TRI ' + UpStr(Vw(V)^.Path)
  Else SortName := 'TRI VUE' + IStr(Vw(V)^.Kind);
End;

Function SortMode(V : LongInt) : LongInt;
Begin
  SortMode := PrfInt('PMSHELL', SortName(V));
End;

{ genre d'un jeu (nom du programme) : 1 cartes, 2 plateau, 3 reflexion,
  4 arcade, 5 des et sport ; 0 inconnu }
Function GameGenre(P : String) : LongInt;
Var B : String;
Begin
  B := UpStr(P);
  While Pos('\', B) > 0 Do Delete(B, 1, Pos('\', B));
  If Pos('.', B) > 0 Then B := Copy(B, 1, Pos('.', B) - 1);
  B := ' ' + B + ' ';
  GameGenre := 0;
  If Pos(B, ' KLONDIKE FREECELL POKER BACCARAT BADUGI BARBU BATAILLE BLACKJAK GOLF BOSTON PATIENCE ') > 0 Then GameGenre := 1
  Else If Pos(B, ' ECHECS OTHELLO CHECKERS BACKGAM BATTLE POWER4 TTT L25 XIANGQI TTT3D DOMINO MONOPOLY ') > 0 Then GameGenre := 2
  Else If Pos(B, ' MAHJONGG SUDOKU HEX2048 SOKOBAN HANOIS LIGHTS HANGMAN TILEMAN ANAGRAM ARRAYP MAITMOTS MASTERMD ') > 0 Then GameGenre := 3
  Else If Pos(B, ' CENTIPED ASTEROID EXCAVAT PINBALL BREAKOUT INVADERS MISSILE BUBBLE BLOX FROGGER BABY LUNAR CANNONBA PLOMBIER 1942 LODERUNN MARSIEN GLOBULE CHARS PCMAN MOUSETRP FERME ZOO SMILINGS IMPERIUM WINTER VIVEO LORENZO SPACE APOCAL ') > 0 Then
    GameGenre := 4
  Else If Pos(B, ' YATHZEE 421 BASEBALL SOCCER HOCKEY BILLARD BINGO CRAPS ROULETTE 747 KENO BOWLING ') > 0 Then GameGenre := 5;
End;

Function SortCat(K : LongInt) : LongInt;
Var G : LongInt;
Begin
  If It(K)^.Shadow <> 0 Then
  Begin
    SortCat := 30;
    Exit;
  End;
  Case It(K)^.Obj Of
    OB_DIR, OB_SYS, OB_DRIVES, OB_TEMPLATES, OB_GAMES, OB_DEVKIT, OB_PRODUCT, OB_MMFOLDER, OB_LEISURE, OB_SCIENCE,
    OB_NETTOOLS, OB_AITOOLS, OB_TECHNO, OB_SETUP : SortCat := 0;
    OB_GAME :
      Begin
        G := GameGenre(It(K)^.Path);
        If G = 0 Then SortCat := 10 Else SortCat := G;
      End;
    OB_EXE, OB_BATCH : SortCat := 10;
    OB_TEXT, OB_DATA : SortCat := 20;
    OB_HTML : SortCat := 21;
    OB_WORDDOC, OB_XLSDOC : SortCat := 22;
    OB_IMAGE : SortCat := 23;
    OB_SOUND, OB_SONG, OB_MP3 : SortCat := 24;
    OB_ARCFILE : SortCat := 25;
  Else
    SortCat := 10;
  End;
End;

Function SortKey(K, Mode : LongInt) : String;
Var C : LongInt;
Begin
  If Mode = 2 Then
  Begin
    C := SortCat(K);
    SortKey := Chr(65 + C Div 10) + Chr(65 + C Mod 10) + UpStr(It(K)^.Name);
  End
  Else SortKey := UpStr(It(K)^.Name);
End;

{ ranger les objets de la vue V selon son mode de tri : les enregistrements
  sont permutes entre les places qu'ils occupent dans la table }
Procedure SortItems(V : LongInt);
Var Mode, N, I, J, T, K : LongInt; Slot, Ord0 : PLongs; Keys : PStrs; Buf : Pointer;
Begin
  Mode := SortMode(V);
  If (Mode <> 1) And (Mode <> 2) Then Exit;
  N := 0;
  For K := 0 To ItemCap - 1 Do
    If (It(K)^.Use <> 0) And (It(K)^.View = V) Then Inc(N);
  If N < 2 Then Exit;
  GetMem(Pointer(Slot), N * 4); GetMem(Pointer(Ord0), N * 4); GetMem(Pointer(Keys), N * 256);
  GetMem(Buf, N * SizeOf(TItem));
  N := 0;
  For K := 0 To ItemCap - 1 Do
    If (It(K)^.Use <> 0) And (It(K)^.View = V) Then
    Begin
      Slot^[N] := K; Ord0^[N] := N;
      Keys^[N] := SortKey(K, Mode);
      For I := 0 To SizeOf(TItem) - 1 Do WrB(LongInt(Buf) + N * SizeOf(TItem) + I, RdB(LongInt(It(K)) + I));
      Inc(N);
    End;
  { tri par insertion (stable) des numeros selon les cles }
  For I := 1 To N - 1 Do
  Begin
    T := Ord0^[I];
    J := I - 1;
    While (J >= 0) And (Keys^[Ord0^[J]] > Keys^[T]) Do
    Begin
      Ord0^[J + 1] := Ord0^[J];
      Dec(J);
    End;
    Ord0^[J + 1] := T;
  End;
  For I := 0 To N - 1 Do
    For J := 0 To SizeOf(TItem) - 1 Do
      WrB(LongInt(It(Slot^[I])) + J, RdB(LongInt(Buf) + Ord0^[I] * SizeOf(TItem) + J));
  FreeMem(Buf, N * SizeOf(TItem)); FreeMem(Pointer(Keys), N * 256);
  FreeMem(Pointer(Ord0), N * 4); FreeMem(Pointer(Slot), N * 4);
  Vw(V)^.Sel := -1;
End;

Procedure Populate(V : LongInt);
Var D, L, K, Cd : LongInt;
Begin
  ClearItems(V);
  Case Vw(V)^.Kind Of
    VK_DESK :
      Begin
        Dummy := NewItem(V, IC_SYSTEM, OB_SYS, 'Syst'#138'me OS2-Zero', '');
        Dummy := NewItem(V, IC_DRIVES, OB_DRIVES, 'Lecteurs', '');
        Dummy := NewItem(V, IC_CMD, OB_CMD, 'Invite de commandes OS/2', '');
        Dummy := NewItem(V, IC_WINLIST, OB_WINLIST, 'Liste des fen'#136'tres', '');
        Dummy := NewItem(V, IC_TEMPL, OB_TEMPLATES, 'Mod'#138'les', '');
        Dummy := NewItem(V, IC_SHRED, OB_SHRED, 'Broyeur', '');
        Dummy := NewItem(V, IC_SHUTDOWN, OB_SHUTDOWN, 'Arr'#136't', '');
        Dummy := NewItem(V, IC_CMD, OB_CMDWIN, 'Fen'#136'tre OS/2', '');
        If BrowserPath <> '' Then
          Dummy := NewItem(V, IC_WEB, OB_GAME, 'Navigateur Web', BrowserPath);
        If (PasDevPath <> '') Or FileExists('C:\GITCLI.EXE') Or FileExists('C:\SVNCLI.EXE') Then
          Dummy := NewItem(V, IC_FOLDER, OB_DEVKIT, 'Developer Kit', '');
        { dossiers des applications, directement sur le bureau }
        If (CalcPath <> '') Or (ExplorerPath <> '') Or (OutlinkPath <> '') Or (PaintPath <> '') Or
           (WordiumPath <> '') Or (ExcelsiorPath <> '') Or FileExists('C:\MAXIMIZE.EXE') Or
           FileExists('C:\SIMPLY.EXE') Or FileExists('C:\ACROBAT.EXE') Or FileExists('C:\NEWS.EXE') Or
           FileExists('C:\POWERPNT.EXE') Or FileExists('C:\NOTEPAD.EXE') Or FileExists('C:\TRANSLAT.EXE') Or
           FileExists('C:\CORELDRW.EXE') Or FileExists('C:\PSP.EXE') Or FileExists('C:\PICVIEW.EXE') Then
          Dummy := NewItem(V, IC_FOLDER, OB_PRODUCT, 'Productivit'#130, '');
        Dummy := NewItem(V, IC_FOLDER, OB_GAMES, 'Jeux', '');
        Dummy := NewItem(V, IC_FOLDER, OB_MMFOLDER, 'Multim'#130'dia', '');
        If FileExists('C:\ASTROMAN.EXE') Or FileExists('C:\REVES.EXE') Or
           FileExists('C:\VOITURE.EXE') Or FileExists('C:\FLIGHT.EXE') Then
          Dummy := NewItem(V, IC_FOLDER, OB_LEISURE, 'Loisirs', '');
        If FileExists('C:\ASTRO.EXE') Or FileExists('C:\SIMUPLAN.EXE') Or FileExists('C:\CS3DA.EXE') Or
           FileExists('C:\ELEMENTS.EXE') Or FileExists('C:\CHEMDRAW.EXE') Or FileExists('C:\HISTORY.EXE') Or
           FileExists('C:\MATH.EXE') Or FileExists('C:\STORMVW.EXE') Or FileExists('C:\TEMP.EXE') Then
          Dummy := NewItem(V, IC_FOLDER, OB_SCIENCE, 'Science', '');
        { Technologie (entre Science et les outils) : Soufflerie, VCCTL,
          CHAIRGUN, COMSOL, OpenVSP et CEMGEMS }
        If FileExists('C:\SOUFFLE.EXE') Or FileExists('C:\VCCTL.EXE') Or
           FileExists('C:\CHAIRGUN.EXE') Or FileExists('C:\COMSOL.EXE') Or
           FileExists('C:\OPENVSP.EXE') Or FileExists('C:\CEMGEMS.EXE') Then
          Dummy := NewItem(V, IC_FOLDER, OB_TECHNO, 'Technologie', '');
        If FileExists('C:\FTPCLI.EXE') Or FileExists('C:\SSHCLI.EXE') Or FileExists('C:\MSTSC.EXE') Or
           FileExists('C:\GITCLI.EXE') Or FileExists('C:\SVNCLI.EXE') Or FileExists('C:\RDPSRV.EXE') Or
           FileExists('C:\SSHSRV.EXE') Or FileExists('C:\IRCCLI.EXE') Or
           FileExists('C:\NNTPCLI.EXE') Or FileExists('C:\GOPHERCL.EXE') Or
           FileExists('C:\TELEGRAM.EXE') Or FileExists('C:\TCPCFG.EXE') Or
           FileExists('C:\GAMESRV.EXE') Then
          Dummy := NewItem(V, IC_FOLDER, OB_NETTOOLS, 'Outils r'#130'seau', '');
        { Outils IA : Python 3, Sumy et l'Agent conversationnel }
        If FileExists('C:\PYTHON3.EXE') Or FileExists('C:\SUMY.EXE') Or FileExists('C:\AGENTIA.EXE') Then
          Dummy := NewItem(V, IC_FOLDER, OB_AITOOLS, 'Outils IA', '');
        { fichiers et dossiers du repertoire du bureau, puis raccourcis }
        AddSorted(V, DeskDir);
        AddShadows(V, 'BUREAU');
      End;
    VK_TEMPL :
      Begin
        Dummy := NewItem(V, IC_FOLDER, OB_TPLDIR, 'Dossier', '');
        Dummy := NewItem(V, IC_FILE, OB_TPLDATA, 'Fichier de donn'#130'es', '');
        Dummy := NewItem(V, IC_BATCH, OB_TPLCMD, 'Fichier de commandes', '');
      End;
    VK_SYS :
      Begin
        Dummy := NewItem(V, IC_CMD, OB_CMD, 'Invite de commandes OS/2', '');
        Dummy := NewItem(V, IC_DRIVES, OB_DRIVES, 'Lecteurs', '');
        Dummy := NewItem(V, IC_WINLIST, OB_WINLIST, 'Liste des fen'#136'tres', '');
        Dummy := NewItem(V, IC_SETUP, OB_SETUP, 'Configuration du syst'#138'me', '');
        Dummy := NewItem(V, IC_INFO, OB_INFO, 'Informations syst'#138'me', '');
        If TaskMgrPath <> '' Then
          Dummy := NewItem(V, IC_TASKMGR, OB_GAME, 'Gestionnaire des t'#131'ches', TaskMgrPath);
        If BrowserPath <> '' Then
          Dummy := NewItem(V, IC_WEB, OB_GAME, 'Navigateur Web', BrowserPath);
        If FileExists('C:\VIRTUAL.EXE') Then
          Dummy := NewItem(V, IC_VIRTUAL, OB_GAME, 'Virtualisation', 'C:\VIRTUAL.EXE');
        { Outil de migration : OS/2-0 dans une image de disque (IMG, VHD,
          VDI, VMDK, QCOW2) ou dans le nuage (AWS, Oracle OCI) }
        If FileExists('C:\MIGTOOLS.EXE') Then
          Dummy := NewItem(V, IC_MIGTOOLS, OB_GAME, 'Outil de migration', 'C:\MIGTOOLS.EXE');
        { North Commander : gestionnaire de fichiers a deux panneaux (NC.PAS
          du depot NORTONCOMMANDER-0), touches de fonction en bas }
        If FileExists('C:\NC.EXE') Then
          Dummy := NewItem(V, IC_NC, OB_GAME, 'North Commander', 'C:\NC.EXE');
        { Architecture : schemas techniques d'OS2-Zero (vue d'ensemble, noyau,
          DLL, FAT16, HPFS, NTFS, applications DOS et OS/2, serveurs, jeux) }
        If FileExists('C:\ARCHITEC.EXE') Then
          Dummy := NewItem(V, IC_ARCHITEC, OB_GAME, 'Architecture', 'C:\ARCHITEC.EXE');
        { ScanDisk : verification et correction des disques (FAT, HPFS,
          NTFS), balayage de surface et carte du disque }
        If FileExists('C:\SCANDISK.EXE') Then
          Dummy := NewItem(V, IC_SCANDISK, OB_GAME, 'ScanDisk', 'C:\SCANDISK.EXE');
        { Formatage : disquettes, partitions, espace libre, disque entier
          (cle USB) et disque virtuel, avec apercu du disque et progression }
        If FileExists('C:\FORMATER.EXE') Then
          Dummy := NewItem(V, IC_FORMATER, OB_GAME, 'Formatage', 'C:\FORMATER.EXE');
        { Copie de disque : disquette sur disquette (un seul lecteur),
          partition sur partition, disque <-> fichier image }
        If FileExists('C:\COPYDISK.EXE') Then
          Dummy := NewItem(V, IC_COPYDISK, OB_GAME, 'Copie de disque', 'C:\COPYDISK.EXE');
        { Partitionnement des disques (FDISKPM) : partitions des disques
          durs en une barre a l'echelle, creer, supprimer, activer }
        If FileExists('C:\FDISKPM.EXE') Then
          Dummy := NewItem(V, IC_FDISKPM, OB_GAME, 'Partitionnement des disques', 'C:\FDISKPM.EXE');
        { TRACEFMT : evenements du tampon de tracage (TRACE=, TRACEBUF=),
          du plus recent au plus ancien }
        If FileExists('C:\TRACEFMT.EXE') Then
          Dummy := NewItem(V, IC_TRACEFMT, OB_GAME, 'Tampon de tra'#135'age', 'C:\TRACEFMT.EXE');
        { VIEW : livres en ligne .INF (Reference des commandes CMDREF.INF) }
        If FileExists('C:\VIEW.EXE') Then
          Dummy := NewItem(V, IC_VIEW, OB_GAME, 'R'#130'f'#130'rence des commandes', 'C:\VIEW.EXE');
        { Grep pour OS2Zero : recherche de texte (ou d'expressions
          regulieres) dans les fichiers d'un dossier, remplacement }
        If FileExists('C:\ZGREP.EXE') Then
          Dummy := NewItem(V, IC_ZGREP, OB_GAME, 'Grep pour OS2Zero', 'C:\ZGREP.EXE');
        { Editeur Hex : un fichier en hexadecimal et en texte, recherche
          de texte ou d'octets, modification en mode edition }
        If FileExists('C:\HEXEDIT.EXE') Then
          Dummy := NewItem(V, IC_HEXEDIT, OB_GAME, #144'diteur Hex', 'C:\HEXEDIT.EXE');
        { Archive compresse : gestionnaire d'archives (ZIP, ARJ, LZH, ARC,
          ZOO, GZIP, TAR, BZIP2, XZ...) : parcourir, ajouter, extraire,
          tester, copier, deplacer, supprimer }
        If FileExists('C:\ARCHIVE.EXE') Then
          Dummy := NewItem(V, IC_ARCHIVE, OB_GAME, 'Archive compress'#130, 'C:\ARCHIVE.EXE');
        { Cleorium : gestionnaire de mots de passe (bases KeePass .KDBX
          et .KDB, exemple C:\CLEORIUM\EXEMPLE.KDB) }
        If FileExists('C:\CLEORIUM.EXE') Then
          Dummy := NewItem(V, IC_CLEORIUM, OB_GAME, 'Cl'#130'orium', 'C:\CLEORIUM.EXE');
        { Emulateur NES : console NES (ROM .NES, manette, son ;
          demonstration C:\NES\OS2DEMO.NES) }
        If FileExists('C:\NES.EXE') Then
          Dummy := NewItem(V, IC_NES, OB_GAME, #144'mulateur NES', 'C:\NES.EXE');
        { Emulateur PS1 : console PlayStation (images de CD, EXE PS-X,
          BIOS simule ; demonstration C:\PS1\OS2DEMO.EXE et .ISO) }
        If FileExists('C:\PS1.EXE') Then
          Dummy := NewItem(V, IC_PS1, OB_GAME, #144'mulateur PS1', 'C:\PS1.EXE');
        Dummy := NewItem(V, IC_HELP, OB_HELP, 'Aide du bureau', '');
        Dummy := NewItem(V, IC_SHUTDOWN, OB_SHUTDOWN, 'Arr'#136't', '');
        Dummy := NewItem(V, IC_CMD, OB_CMDWIN, 'Fen'#136'tre OS/2', '');
        Dummy := NewItem(V, IC_CMD, OB_DOSWIN, 'Fen'#136'tre DOS', '');
        Dummy := NewItem(V, IC_CMD, OB_DOSFS, 'DOS plein '#130'cran', '');
        { DOS a partir de A: (Warp 3, dossier Command Prompts) : la
          machine virtuelle demarre le DOS de la disquette A: }
        Dummy := NewItem(V, IC_DOSBOOT, OB_DOSA, 'DOS '#133' partir de A:', '');
        { Bash (BASH.PAS) : interpreteur bash plein ecran ou dans une
          fenetre de PM (PMVIOP.DLL) }
        If FileExists('C:\BASH.EXE') Then
        Begin
          Dummy := NewItem(V, IC_BASH, OB_BASHFS, 'Bash plein '#130'cran', '');
          Dummy := NewItem(V, IC_BASH, OB_BASHWIN, 'Bash en fen'#136'tre', '');
        End;
        { WIN-OS/2 (APPS/WINOS2.PAS) : Windows 3.1 ecrit en Pascal pour les
          programmes Windows 16 bits (NE), plein ecran (sa propre session)
          ou dans une fenetre de PM (session commune) }
        If FileExists('C:\WINOS2.EXE') Then
        Begin
          Dummy := NewItem(V, IC_WINOS2FS, OB_WINOS2FS, 'WIN-OS/2 plein '#130'cran', '');
          Dummy := NewItem(V, IC_WINOS2WIN, OB_WINOS2WIN, 'WIN-OS/2 en fen'#136'tre', '');
        End;
        { Zero PowerSheller (ZPSHELL.PAS) : interpreteur de commandes a
          objets, plein ecran ou dans une fenetre de PM (PMVIOP.DLL) }
        If FileExists('C:\ZPSHELL.EXE') Then
        Begin
          Dummy := NewItem(V, IC_ZPSHELL, OB_ZPSFS, 'Zero PowerSheller plein '#130'cran', '');
          Dummy := NewItem(V, IC_ZPSHELL, OB_ZPSWIN, 'Zero PowerSheller en fen'#136'tre', '');
        End;
      End;
    VK_MM :
      Begin
        { multimedia (composant de l'installation) : Audio numerique, Lecteur
          MP3, Notator for OS2-Zero (sequenceur et editeur de partition,
          NOTATOR.PAS d'OFFICE-0 ; ses exemples .SON et .MID sont dans le
          repertoire racine), puis les sons du systeme }
        If FileExists('C:\DIGAUDIO.EXE') Then
          Dummy := NewItem(V, IC_AUDIO, OB_GAME, 'Audio num'#130'rique', 'C:\DIGAUDIO.EXE');
        If FileExists('C:\MP3PLAY.EXE') Then
          Dummy := NewItem(V, IC_MP3PLAY, OB_GAME, 'Lecteur MP3', 'C:\MP3PLAY.EXE');
        If FileExists('C:\NOTATOR.EXE') Then
          Dummy := NewItem(V, IC_NOTATOR, OB_GAME, 'Notator for OS2-Zero', 'C:\NOTATOR.EXE');
        { Essai OpenGL : OPENGL.DLL (OpenGL 1.1, interface PGL) }
        If FileExists('C:\GLTEST.EXE') Then
          Dummy := NewItem(V, IC_SCREEN, OB_GAME, 'Essai OpenGL', 'C:\GLTEST.EXE');
        { Manette de jeu : essai et informations des manettes USB (Xbox 360,
          Xbox One/Series, HID) par le pilote GAMEPAD.DLL }
        If FileExists('C:\MANETTE.EXE') Then
          Dummy := NewItem(V, IC_MANETTE, OB_GAME, 'Manette de jeu', 'C:\MANETTE.EXE');
        { Camera : apercu, formats, reglages, informations et essai des
          cameras USB (classe video UVC) par le pilote CAMERA.DLL }
        If FileExists('C:\WEBCAM.EXE') Then
          Dummy := NewItem(V, IC_CAMERA, OB_GAME, 'Cam'#130'ra', 'C:\WEBCAM.EXE');
        { Convertisseur de format video : portage d'ANYMP4.PAS du depot
          FFMPEG-0 (MP4, MKV, WebM, AVI, FLV, TS, MXF, MP3, AAC, FLAC... ;
          H.264, HEVC, VP8, VP9, AV1, ProRes ; exemples dans C:\ANYMP4) }
        If FileExists('C:\ANYMP4.EXE') Then
          Dummy := NewItem(V, IC_CONVVID, OB_GAME, 'Convertisseur de format vid'#130'o', 'C:\ANYMP4.EXE');
        { Visionneuse video : lecture des videos MP4, MOV, FLV, AVI, WMV...
          avec le son (moteurs repris d'ANYMP4 ; exemples dans C:\VIDPLAY) }
        If FileExists('C:\VIDPLAY.EXE') Then
          Dummy := NewItem(V, IC_VIDPLAY, OB_GAME, 'Visionneuse vid'#130'o', 'C:\VIDPLAY.EXE');
        { Compteur de decibels : niveau du micro ou de l'entree ligne en
          direct, et des fichiers son (WAV, MP3, FLAC...) : dBFS, LUFS,
          estimation dB SPL et tableau de comparaison de 0 a 180 dB }
        If FileExists('C:\DBMETER.EXE') Then
          Dummy := NewItem(V, IC_DBMETER, OB_GAME, 'Compteur de d'#130'cibels', 'C:\DBMETER.EXE');
        { Graveur CD/DVD : projets de donnees (ISO 9660, Joliet, El Torito)
          et CD audio (WAV), images ISO et BIN/CUE, gravure, copie et
          effacement de disques par les commandes MMC du lecteur }
        If FileExists('C:\GRAVEUR.EXE') Then
          Dummy := NewItem(V, IC_GRAVEUR, OB_GAME, 'Graveur CD/DVD', 'C:\GRAVEUR.EXE');
        If FileExists('C:\DEMARRE.WAV') Then Dummy := NewItem(V, IC_WAVE, OB_SOUND, 'DEMARRE.WAV', 'C:\DEMARRE.WAV');
        If FileExists('C:\CLOCHE.WAV') Then Dummy := NewItem(V, IC_WAVE, OB_SOUND, 'CLOCHE.WAV', 'C:\CLOCHE.WAV');
      End;
    VK_GAMES :
      Begin
        { jeux installes (composant Jeux du programme d'installation) }
        If FileExists('C:\MAHJONGG.EXE') Then
          Dummy := NewItem(V, IC_TILES, OB_GAME, 'Mahjongg Solitaire', 'C:\MAHJONGG.EXE');
        If FileExists('C:\ECHECS.EXE') Then Dummy := NewItem(V, IC_CHESS, OB_GAME, #144'checs', 'C:\ECHECS.EXE');
        If FileExists('C:\KLONDIKE.EXE') Then
          Dummy := NewItem(V, IC_CARDS, OB_GAME, 'Solitaire - Klondike', 'C:\KLONDIKE.EXE');
        If FileExists('C:\SUDOKU.EXE') Then Dummy := NewItem(V, IC_SUDOKU, OB_GAME, 'Sudoku', 'C:\SUDOKU.EXE');
        If FileExists('C:\OTHELLO.EXE') Then Dummy := NewItem(V, IC_OTHELLO, OB_GAME, 'Othello', 'C:\OTHELLO.EXE');
        If FileExists('C:\TILEMAN.EXE') Then Dummy := NewItem(V, IC_TILEMAN, OB_GAME, 'TileMan', 'C:\TILEMAN.EXE');
        If FileExists('C:\HEX2048.EXE') Then Dummy := NewItem(V, IC_HEX2048, OB_GAME, 'Hex 2048', 'C:\HEX2048.EXE');
        If FileExists('C:\BACKGAM.EXE') Then Dummy := NewItem(V, IC_BACKGAM, OB_GAME, 'Backgammon', 'C:\BACKGAM.EXE');
        If FileExists('C:\POKER.EXE') Then Dummy := NewItem(V, IC_POKER, OB_GAME, 'Poker', 'C:\POKER.EXE');
        If FileExists('C:\BILLARD.EXE') Then Dummy := NewItem(V, IC_BILLARD, OB_GAME, 'Billard', 'C:\BILLARD.EXE');
        If FileExists('C:\CHECKERS.EXE') Then Dummy := NewItem(V, IC_CHECKERS, OB_GAME, 'Dames', 'C:\CHECKERS.EXE');
        If FileExists('C:\YATHZEE.EXE') Then Dummy := NewItem(V, IC_YAHTZEE, OB_GAME, 'Yahtzee', 'C:\YATHZEE.EXE');
        If FileExists('C:\BATTLE.EXE') Then Dummy := NewItem(V, IC_BATTLE, OB_GAME, 'Bataille navale', 'C:\BATTLE.EXE');
        If FileExists('C:\POWER4.EXE') Then Dummy := NewItem(V, IC_POWER4, OB_GAME, 'Puissance 4', 'C:\POWER4.EXE');
        If FileExists('C:\SOKOBAN.EXE') Then Dummy := NewItem(V, IC_SOKOBAN, OB_GAME, 'Soko-Ban', 'C:\SOKOBAN.EXE');
        If FileExists('C:\BACCARAT.EXE') Then Dummy := NewItem(V, IC_BACCARAT, OB_GAME, 'Baccarat', 'C:\BACCARAT.EXE');
        If FileExists('C:\HANOIS.EXE') Then
          Dummy := NewItem(V, IC_HANOIS, OB_GAME, 'Tours de Hano'#139, 'C:\HANOIS.EXE');
        If FileExists('C:\BABY.EXE') Then Dummy := NewItem(V, IC_BABY, OB_GAME, 'Baby', 'C:\BABY.EXE');
        If FileExists('C:\421.EXE') Then Dummy := NewItem(V, IC_421, OB_GAME, '421', 'C:\421.EXE');
        If FileExists('C:\CENTIPED.EXE') Then
          Dummy := NewItem(V, IC_CENTIPED, OB_GAME, 'Mille-pattes', 'C:\CENTIPED.EXE');
        If FileExists('C:\ASTEROID.EXE') Then
          Dummy := NewItem(V, IC_ASTEROID, OB_GAME, 'Ast' + Chr(130) + 'ro' + Chr(139) + 'de', 'C:\ASTEROID.EXE');
        If FileExists('C:\BADUGI.EXE') Then Dummy := NewItem(V, IC_BADUGI, OB_GAME, 'Badugi', 'C:\BADUGI.EXE');
        If FileExists('C:\TTT.EXE') Then Dummy := NewItem(V, IC_TTT, OB_GAME, 'Tic-Tac-Toe', 'C:\TTT.EXE');
        If FileExists('C:\BASEBALL.EXE') Then Dummy := NewItem(V, IC_BASEBALL, OB_GAME, 'Baseball', 'C:\BASEBALL.EXE');
        If FileExists('C:\EXCAVAT.EXE') Then Dummy := NewItem(V, IC_EXCAVAT, OB_GAME, 'Excavateur', 'C:\EXCAVAT.EXE');
        If FileExists('C:\PINBALL.EXE') Then Dummy := NewItem(V, IC_PINBALL, OB_GAME, 'Machine ' + Chr(133) + ' boule', 'C:\PINBALL.EXE');
        If FileExists('C:\BARBU.EXE') Then Dummy := NewItem(V, IC_BARBU, OB_GAME, 'Barbu', 'C:\BARBU.EXE');
        If FileExists('C:\BREAKOUT.EXE') Then
          Dummy := NewItem(V, IC_BREAKOUT, OB_GAME, 'Casse-Brique', 'C:\BREAKOUT.EXE');
        If FileExists('C:\BATAILLE.EXE') Then Dummy := NewItem(V, IC_BATAILLE, OB_GAME, 'Bataille', 'C:\BATAILLE.EXE');
        If FileExists('C:\INVADERS.EXE') Then
          Dummy := NewItem(V, IC_INVADERS, OB_GAME, 'Invasion de l''espace', 'C:\INVADERS.EXE');
        If FileExists('C:\FREECELL.EXE') Then Dummy := NewItem(V, IC_FREECELL, OB_GAME, 'FreeCell', 'C:\FREECELL.EXE');
        If FileExists('C:\MISSILE.EXE') Then
          Dummy := NewItem(V, IC_MISSILE, OB_GAME, 'Commandement des missiles', 'C:\MISSILE.EXE');
        If FileExists('C:\L25.EXE') Then Dummy := NewItem(V, IC_L25, OB_GAME, 'L25', 'C:\L25.EXE');
        If FileExists('C:\BUBBLE.EXE') Then
          Dummy := NewItem(V, IC_BUBBLE, OB_GAME, 'Bubble Shooter', 'C:\BUBBLE.EXE');
        If FileExists('C:\BLACKJAK.EXE') Then
          Dummy := NewItem(V, IC_BLACKJAK, OB_GAME, 'BlackJack', 'C:\BLACKJAK.EXE');
        If FileExists('C:\BLOX.EXE') Then Dummy := NewItem(V, IC_BLOX, OB_GAME, 'Blox', 'C:\BLOX.EXE');
        If FileExists('C:\GOLF.EXE') Then Dummy := NewItem(V, IC_GOLF, OB_GAME, 'Golf', 'C:\GOLF.EXE');
        If FileExists('C:\FROGGER.EXE') Then
          Dummy := NewItem(V, IC_FROGGER, OB_GAME, 'Grenouille', 'C:\FROGGER.EXE');
        If FileExists('C:\HANGMAN.EXE') Then
          Dummy := NewItem(V, IC_HANGMAN, OB_GAME, 'Bonhomme pendu', 'C:\HANGMAN.EXE');
        If FileExists('C:\LIGHTS.EXE') Then Dummy := NewItem(V, IC_LIGHTS, OB_GAME, 'Lights', 'C:\LIGHTS.EXE');
        If FileExists('C:\LUNAR.EXE') Then Dummy := NewItem(V, IC_LUNAR, OB_GAME, 'Alunissage', 'C:\LUNAR.EXE');
        If FileExists('C:\BOSTON.EXE') Then Dummy := NewItem(V, IC_BOSTON, OB_GAME, 'Boston', 'C:\BOSTON.EXE');
        If FileExists('C:\CANNONBA.EXE') Then Dummy := NewItem(V, IC_CANNONBA, OB_GAME, 'Cannonball', 'C:\CANNONBA.EXE');
        If FileExists('C:\BINGO.EXE') Then Dummy := NewItem(V, IC_BINGO, OB_GAME, 'Bingo', 'C:\BINGO.EXE');
        If FileExists('C:\CRAPS.EXE') Then Dummy := NewItem(V, IC_CRAPS, OB_GAME, 'Craps', 'C:\CRAPS.EXE');
        If FileExists('C:\ROULETTE.EXE') Then Dummy := NewItem(V, IC_ROULETTE, OB_GAME, 'Roulette', 'C:\ROULETTE.EXE');
        If FileExists('C:\XIANGQI.EXE') Then Dummy := NewItem(V, IC_XIANGQI, OB_GAME, 'Xiangqi', 'C:\XIANGQI.EXE');
        If FileExists('C:\TTT3D.EXE') Then Dummy := NewItem(V, IC_TTT3D, OB_GAME, 'Tic-Tac-Toe 3D', 'C:\TTT3D.EXE');
        If FileExists('C:\PATIENCE.EXE') Then Dummy := NewItem(V, IC_PATIENCE, OB_GAME, 'Patience', 'C:\PATIENCE.EXE');
        If FileExists('C:\SOCCER.EXE') Then Dummy := NewItem(V, IC_SOCCER, OB_GAME, 'Soccer', 'C:\SOCCER.EXE');
        { Hockey - La ligne nationale de l'Arctique : dix equipes, regles de
          la LNH, ceremonie d'avant-match, saison et records, manette, jeu
          en ligne par le Serveur de jeux (HOCKEY.PAS) }
        If FileExists('C:\HOCKEY.EXE') Then
          Dummy := NewItem(V, IC_HOCKEY, OB_GAME, 'Hockey - La ligne nationale de l'#39'Arctique', 'C:\HOCKEY.EXE');
        If FileExists('C:\747.EXE') Then Dummy := NewItem(V, IC_LOTO747, OB_GAME, '7/47', 'C:\747.EXE');
        If FileExists('C:\ANAGRAM.EXE') Then Dummy := NewItem(V, IC_ANAGRAM, OB_GAME, 'Anagramme', 'C:\ANAGRAM.EXE');
        { Maitre des mots : grille de mots croises a completer lettre par
          lettre, 3 chances par grille, 3 indices par partie (MAITMOTS.PAS) }
        If FileExists('C:\MAITMOTS.EXE') Then
          Dummy := NewItem(V, IC_MAITMOTS, OB_GAME, 'Ma'#140'tre des mots', 'C:\MAITMOTS.EXE');
        { Bataille de chars : chars vus de dessus, briques, acier, eau et
          foret, base a defendre ; manette et jeu en ligne (CHARS.PAS) }
        If FileExists('C:\CHARS.EXE') Then Dummy := NewItem(V, IC_CHARS, OB_GAME, 'Bataille de chars', 'C:\CHARS.EXE');
        If FileExists('C:\1942.EXE') Then Dummy := NewItem(V, IC_AVIA1942, OB_GAME, 'Aviation de 1942', 'C:\1942.EXE');
        If FileExists('C:\KENO.EXE') Then Dummy := NewItem(V, IC_KENO, OB_GAME, 'Keno', 'C:\KENO.EXE');
        If FileExists('C:\LODERUNN.EXE') Then
          Dummy := NewItem(V, IC_LODERUN, OB_GAME, 'Coureur de filons', 'C:\LODERUNN.EXE');
        If FileExists('C:\ARRAYP.EXE') Then
          Dummy := NewItem(V, IC_ARRAYP, OB_GAME, 'Casse-t'#136'te de fl'#138'ches', 'C:\ARRAYP.EXE');
        If FileExists('C:\MARSIEN.EXE') Then
          Dummy := NewItem(V, IC_MARSIEN, OB_GAME, 'Les bulles du marsien', 'C:\MARSIEN.EXE');
        If FileExists('C:\PLOMBIER.EXE') Then Dummy := NewItem(V, IC_PLOMBIER, OB_GAME, 'Le Plombier', 'C:\PLOMBIER.EXE');
        If FileExists('C:\GLOBULE.EXE') Then Dummy := NewItem(V, IC_GLOBULE, OB_GAME, 'Globule blanc', 'C:\GLOBULE.EXE');
        { Croque-Bonbons : jeu de labyrinthe dans le genre de PC-Man (DOS,
          1982), quatre poursuivants, bonbons a la place des fruits
          (PCMAN.PAS) }
        If FileExists('C:\PCMAN.EXE') Then Dummy := NewItem(V, IC_PCMAN, OB_GAME, 'Croque-Bonbons', 'C:\PCMAN.EXE');
        { Dominos double-six contre l'ordinateur (DOMINO.PAS, 7iles) }
        If FileExists('C:\DOMINO.EXE') Then Dummy := NewItem(V, IC_DOMINO, OB_GAME, 'Dominos', 'C:\DOMINO.EXE');
        { Quilles : bowling a 10 quilles, 1 a 4 quilleurs (BOWLING.PAS, 7iles) }
        If FileExists('C:\BOWLING.EXE') Then Dummy := NewItem(V, IC_BOWLING, OB_GAME, 'Quilles', 'C:\BOWLING.EXE');
        { Maitre du code : code secret de couleurs, ou l'ordinateur devine
          le votre (MASTERMD.PAS, 7iles) }
        If FileExists('C:\MASTERMD.EXE') Then
          Dummy := NewItem(V, IC_MASTERMD, OB_GAME, 'Ma'#140'tre du code', 'C:\MASTERMD.EXE');
        { Trappe de souris : la souris mange le fromage et ferme les portes
          aux chats (MOUSETRP.PAS, 7iles) }
        If FileExists('C:\MOUSETRP.EXE') Then
          Dummy := NewItem(V, IC_MOUSETRP, OB_GAME, 'Trappe de souris', 'C:\MOUSETRP.EXE');
        { Immopolis : jeu de proprietes immobilieres, 2 a 6 joueurs
          (MONOPOLY.PAS, 7iles) }
        If FileExists('C:\MONOPOLY.EXE') Then Dummy := NewItem(V, IC_IMMOPOL, OB_GAME, 'Immopolis', 'C:\MONOPOLY.EXE');
        { Histoire de petite ferme : ferme en 3D (defricher, cultiver,
          recolter, vendre au kiosque, usines, banque, chaloupe) (FERME.PAS) }
        If FileExists('C:\FERME.EXE') Then
          Dummy := NewItem(V, IC_FERME, OB_GAME, 'Histoire de petite ferme', 'C:\FERME.EXE');
        { Mon Zoo : gestion d'un zoo en 3D isometrique (enclos, animaux,
          dinosaures, bassins marins, visiteurs, personnel) (ZOO.PAS) }
        If FileExists('C:\ZOO.EXE') Then Dummy := NewItem(V, IC_ZOO, OB_GAME, 'Mon Zoo', 'C:\ZOO.EXE');
        { Les Smilings : guider les Smilings jusqu'a la sortie grace a
          8 competences, 25 niveaux (SMILINGS.PAS, 7iles) }
        If FileExists('C:\SMILINGS.EXE') Then
          Dummy := NewItem(V, IC_SMILING, OB_GAME, 'Les Smilings', 'C:\SMILINGS.EXE');
        { Imperium : strategie 4X au tour par tour (IMPERIUM.PAS) }
        If FileExists('C:\IMPERIUM.EXE') Then
          Dummy := NewItem(V, IC_IMPERIUM, OB_GAME, 'Imperium', 'C:\IMPERIUM.EXE');
        { Les jeux d'hiver : sports d'hiver en plusieurs epreuves (WINTER.PAS) }
        If FileExists('C:\WINTER.EXE') Then
          Dummy := NewItem(V, IC_WINTER, OB_GAME, 'Les jeux d'#39'hiver', 'C:\WINTER.EXE');
        { Viveo : simulateur de vie (famille, maison, besoins, relations,
          carriere) (VIVEO.PAS) }
        If FileExists('C:\VIVEO.EXE') Then
          Dummy := NewItem(V, IC_VIVEO, OB_GAME, 'Viv'#130'o', 'C:\VIVEO.EXE');
        { Lorenzo : plateformes a defilement horizontal, 8 mondes de 4
          niveaux, demonstration et manette (LORENZO.PAS) }
        If FileExists('C:\LORENZO.EXE') Then
          Dummy := NewItem(V, IC_LORENZO, OB_GAME, 'Lorenzo', 'C:\LORENZO.EXE');
        { ZeroSpace : combat de vaisseaux sans friction, Etoile OS2-Zero de
          la mort, robots et jeu en ligne (SPACE.PAS) }
        If FileExists('C:\SPACE.EXE') Then
          Dummy := NewItem(V, IC_SPACE, OB_GAME, 'ZeroSpace', 'C:\SPACE.EXE');
        { L'Apocalypse des Smilings : tir a la premiere personne a la
          peinture, 27 niveaux, manette (APOCAL.PAS) }
        If FileExists('C:\APOCAL.EXE') Then
          Dummy := NewItem(V, IC_APOCAL, OB_GAME, 'L''Apocalypse des Smilings', 'C:\APOCAL.EXE');
        { statistiques de jeu (GAMERS.DLL) : graphiques et comparaisons }
        If FileExists(GameStatPath) Then
          Dummy := NewItem(V, IC_GAMESTAT, OB_GAME, 'Statistiques de jeu', GameStatPath);
      End;
    VK_PRODUCT :
      Begin
        { Productivite (comme le dossier de Warp 3) : la Calculatrice,
          portee de Pasdows 95 (Warp 3 n'en avait pas), et l'Explorateur }
        If CalcPath <> '' Then Dummy := NewItem(V, IC_CALC, OB_GAME, 'Calculatrice', CalcPath);
        { Explorateur OS2-Zero : explorateur de fichiers a deux volets dans le
          style de Windows 95 (porte de l'Explorateur Pasdows) }
        If ExplorerPath <> '' Then Dummy := NewItem(V, IC_EXPLORER, OB_GAME, 'Explorateur OS2-Zero', ExplorerPath);
        { Outlink : client de messagerie (OUTLOOK.PAS d'OFFICE-0) ; IMAP,
          POP3 et SMTP par TCPIP32.DLL, TLS et STARTTLS par TLS32.DLL }
        If OutlinkPath <> '' Then Dummy := NewItem(V, IC_OUTLINK, OB_GAME, 'Outlink', OutlinkPath);
        { Paint : dessin bitmap (PAINT.PAS de Pasdows 95, CloneDRAW) }
        If PaintPath <> '' Then Dummy := NewItem(V, IC_PAINT, OB_GAME, 'Paint', PaintPath);
        { WorDium : traitement de texte (WORD.PAS d'OFFICE-0) ; DOCX, DOC,
          PDF, GAT du MonsterBook, WPD }
        If WordiumPath <> '' Then Dummy := NewItem(V, IC_WORDIUM, OB_GAME, 'WorDium', WordiumPath);
        { Excelsior : tableur (EXCEL.PAS d'OFFICE-0) ; XLC, XLS, XLSX }
        If ExcelsiorPath <> '' Then Dummy := NewItem(V, IC_EXCELSIOR, OB_GAME, 'Excelsior', ExcelsiorPath);
        { applications d'OFFICE-0 : Maximilien CRM (MAXIMIZE.PAS, gestion
          des relations clients, MyISAM et SQL), Sample Accounting
          (SIMPLY.PAS, comptabilite), Acrodoc (ACROBAT.PAS, visionneuse et
          editeur PDF), News Master (NEWS.PAS, mise en page de journaux) et
          PresentPoint (POWERPNT.PAS, presentations) }
        { Bloc-notes : editeur de texte (Bloc-notes de Pasdows 95) }
        If FileExists('C:\MAXIMIZE.EXE') Then
          Dummy := NewItem(V, IC_CRM, OB_GAME, 'Maximilien CRM', 'C:\MAXIMIZE.EXE');
        If FileExists('C:\SIMPLY.EXE') Then
          Dummy := NewItem(V, IC_ACCOUNT, OB_GAME, 'Sample Accounting', 'C:\SIMPLY.EXE');
        If FileExists('C:\ACROBAT.EXE') Then
          Dummy := NewItem(V, IC_ACRODOC, OB_GAME, 'Acrodoc', 'C:\ACROBAT.EXE');
        If FileExists('C:\NEWS.EXE') Then
          Dummy := NewItem(V, IC_NEWS, OB_GAME, 'News Master', 'C:\NEWS.EXE');
        If FileExists('C:\POWERPNT.EXE') Then
          Dummy := NewItem(V, IC_PRESENT, OB_GAME, 'PresentPoint', 'C:\POWERPNT.EXE');
        { Bloc-notes en dernier : les objets precedents gardent leur place }
        If FileExists('C:\NOTEPAD.EXE') Then
          Dummy := NewItem(V, IC_NOTEPAD, OB_GAME, 'Bloc-notes', 'C:\NOTEPAD.EXE');
        { Visionneuse d'images : metafichiers .MET, .PIF et .SPL (PICVIEW) }
        If FileExists('C:\PICVIEW.EXE') Then
          Dummy := NewItem(V, IC_PICVIEW, OB_GAME, 'Visionneuse d''images', 'C:\PICVIEW.EXE');
        { Traducteur de langue (ARGOS-TRANSLATE.PAS du depot VIE) : apres le
          Bloc-notes, les objets precedents gardent leur place }
        If FileExists('C:\TRANSLAT.EXE') Then
          Dummy := NewItem(V, IC_TRANSLAT, OB_GAME, 'Traducteur de langue', 'C:\TRANSLAT.EXE');
        { CorailDRAW : dessin vectoriel (CORELDRW.PAS du depot CloneDRAW),
          apres le Traducteur de langue }
        If FileExists('C:\CORELDRW.EXE') Then
          Dummy := NewItem(V, IC_CORELDRW, OB_GAME, 'CorailDRAW', 'C:\CORELDRW.EXE');
        { PhotoEditor : retouche d'images (PSP.PAS du depot CloneDRAW),
          apres CorailDRAW }
        If FileExists('C:\PSP.EXE') Then
          Dummy := NewItem(V, IC_PSP, OB_GAME, 'PhotoEditor', 'C:\PSP.EXE');
        { Calendrier (jour de la semaine d'une date, annees bissextiles,
          jours feries, evenements) et Horloge (cadran a aiguilles,
          affichage numerique, alarme, chronometre), apres PhotoEditor (les objets
          precedents gardent leur place) }
        If FileExists('C:\CALENDAR.EXE') Then
          Dummy := NewItem(V, IC_CALENDAR, OB_GAME, 'Calendrier', 'C:\CALENDAR.EXE');
        If FileExists('C:\HORLOGE.EXE') Then
          Dummy := NewItem(V, IC_HORLOGE, OB_GAME, 'Horloge', 'C:\HORLOGE.EXE');
      End;
    VK_LEISURE :
      Begin
        { Loisirs : Astromancie (interpretation de l'astrologie, ASTROMAN.PAS)
          et Onirologie (interpretation des reves, REVES.PAS), portes du
          depot Mystix }
        If FileExists('C:\ASTROMAN.EXE') Then
          Dummy := NewItem(V, IC_ASTRO, OB_GAME, 'Astromancie', 'C:\ASTROMAN.EXE');
        If FileExists('C:\REVES.EXE') Then
          Dummy := NewItem(V, IC_DREAMS, OB_GAME, 'Onirologie', 'C:\REVES.EXE');
        { Generateur de mots croises (CROSSGEN.PAS du depot VIE) }
        If FileExists('C:\CROSSGEN.EXE') Then
          Dummy := NewItem(V, IC_CROSS, OB_GAME, 'G'#130'n'#130'rateur de mots crois'#130's', 'C:\CROSSGEN.EXE');
        { Generateur de Sodoku (GSODOKU.PAS du depot VIE) }
        If FileExists('C:\GSODOKU.EXE') Then
          Dummy := NewItem(V, IC_GSODOKU, OB_GAME, 'G'#130'n'#130'rateur de Sodoku', 'C:\GSODOKU.EXE');
        { Generateur de labyrinthe (MAKEMAZE.PAS du depot VIE) }
        If FileExists('C:\MAKEMAZE.EXE') Then
          Dummy := NewItem(V, IC_MAZE, OB_GAME, 'G'#130'n'#130'rateur de labyrinthe', 'C:\MAKEMAZE.EXE');
        { Generateur de Fractal (FRACTAL.PAS) }
        If FileExists('C:\FRACTAL.EXE') Then
          Dummy := NewItem(V, IC_FRACTAL, OB_GAME, 'G'#130'n'#130'rateur de Fractal', 'C:\FRACTAL.EXE');
        { Test de conduite : simulateur de conduite vu du siege du
          conducteur (VOITURE.PAS) }
        If FileExists('C:\VOITURE.EXE') Then
          Dummy := NewItem(V, IC_VOITURE, OB_GAME, 'Test de conduite', 'C:\VOITURE.EXE');
        { Flight : simulateur de vol porte de FLIGHT.PAS du depot AVIONIX
          (fiches C:\FLIGHT\*.FLT, modeles 3D C:\OPENVSP\*.VSP) }
        If FileExists('C:\FLIGHT.EXE') Then
          Dummy := NewItem(V, IC_FLIGHT, OB_GAME, 'Flight', 'C:\FLIGHT.EXE');
      End;
    VK_NETTOOLS :
      Begin
        { Outils reseau : Client FTP (FTP et SFTP), Client SSH et Connexion
          Bureau a distance (RDP), portes de Pasdows 95 (APPS/FTPCLI.PAS,
          APPS/SSHCLI.PAS, APPS/MSTSC.PAS) }
        If FileExists('C:\FTPCLI.EXE') Then
          Dummy := NewItem(V, IC_FTPCLI, OB_GAME, 'Client FTP', 'C:\FTPCLI.EXE');
        If FileExists('C:\SSHCLI.EXE') Then
          Dummy := NewItem(V, IC_SSHCLI, OB_GAME, 'Client SSH', 'C:\SSHCLI.EXE');
        If FileExists('C:\MSTSC.EXE') Then
          Dummy := NewItem(V, IC_MSTSC, OB_GAME, 'Connexion Bureau '#133' distance', 'C:\MSTSC.EXE');
        If FileExists('C:\GITCLI.EXE') Then
          Dummy := NewItem(V, IC_GITCLI, OB_GAME, 'Client GitHub', 'C:\GITCLI.EXE');
        If FileExists('C:\SVNCLI.EXE') Then
          Dummy := NewItem(V, IC_SVNCLI, OB_GAME, 'Client SVN', 'C:\SVNCLI.EXE');
        { Client IRC (Internet Relay Chat : plusieurs reseaux, canaux,
          conversations privees, TLS, SASL, couleurs de mIRC, APPS/IRCCLI.PAS) }
        If FileExists('C:\IRCCLI.EXE') Then
          Dummy := NewItem(V, IC_IRCCLI, OB_GAME, 'Client IRC', 'C:\IRCCLI.EXE');
        { Client Usenet (NNTP : groupes de discussion, fils, MIME, TLS,
          AUTHINFO, redaction et reponses, APPS/NNTPCLI.PAS) }
        If FileExists('C:\NNTPCLI.EXE') Then
          Dummy := NewItem(V, IC_NNTPCLI, OB_GAME, 'Client Usenet', 'C:\NNTPCLI.EXE');
        { Client Gopher (RFC 1436 : menus, textes, recherches, telechargements,
          signets, APPS/GOPHERCL.PAS) }
        If FileExists('C:\GOPHERCL.EXE') Then
          Dummy := NewItem(V, IC_GOPHERCL, OB_GAME, 'Client Gopher', 'C:\GOPHERCL.EXE');
        { Messagerie Telegram (MTProto 2.0 avec un vrai compte : conversations,
          photos, messages video de la camera USB, APPS/TELEGRAM.PAS) }
        If FileExists('C:\TELEGRAM.EXE') Then
          Dummy := NewItem(V, IC_TELEGRAM, OB_GAME, 'Messagerie Telegram', 'C:\TELEGRAM.EXE');
        { Client Torrent (BitTorrent : fichiers .torrent et liens magnet,
          trackers HTTP, HTTPS et UDP, partage, creation de torrents,
          APPS/TORRENT.PAS) }
        If FileExists('C:\TORRENT.EXE') Then
          Dummy := NewItem(V, IC_TORRENT, OB_GAME, 'Client Torrent', 'C:\TORRENT.EXE');
        { Configuration TCP/IP (carnet a la Warp 4 : adresse fixe ou DHCP,
          routage, DNS, HOSTS, pilote, serveurs au demarrage, TCPCFG.PAS) }
        If FileExists('C:\TCPCFG.EXE') Then
          Dummy := NewItem(V, IC_TCPCFG, OB_GAME, 'TCP/IP', 'C:\TCPCFG.EXE');
        { Outlink : courriel (POP3, IMAP, SMTP), calendrier et contacts ; le
          meme programme que l'objet du dossier Productivite (OUTLINK.PAS) }
        If OutlinkPath <> '' Then Dummy := NewItem(V, IC_OUTLINK, OB_GAME, 'Outlink', OutlinkPath);
        { Serveur Web (HTTP, HTTPS, PSP, ASP) et sa console dans le style
          d'IIS (APPS/WEBSRV.PAS) }
        If FileExists('C:\WEBSRV.EXE') Then
          Dummy := NewItem(V, IC_WEBSRV, OB_GAME, 'Serveur Web', 'C:\WEBSRV.EXE');
        { UniPascal Administration : installe et configure UniPascal (CRM et
          gestion d'entreprise en PSP) sur le Serveur Web (APPS/UPADMIN.PAS) }
        If FileExists('C:\UPADMIN.EXE') Then
          Dummy := NewItem(V, IC_UPADMIN, OB_GAME, 'UniPascal Administration', 'C:\UPADMIN.EXE');
        { Serveur Bureau a distance (RDP, TLS et NLA) : le bureau d'OS/2-0
          commande depuis un client RDP (APPS/RDPSRV.PAS) }
        If FileExists('C:\RDPSRV.EXE') Then
          Dummy := NewItem(V, IC_RDPSRV, OB_GAME, 'Serveur Bureau '#133' distance', 'C:\RDPSRV.EXE');
        { Serveur SSH (SSH-2 chiffre, compte et mot de passe) : la ligne de
          commande CMD.EXE depuis un client SSH (APPS/SSHSRV.PAS) }
        If FileExists('C:\SSHSRV.EXE') Then
          Dummy := NewItem(V, IC_SSHSRV, OB_GAME, 'Serveur SSH', 'C:\SSHSRV.EXE');
        { Serveur de jeux (GNP/1 sur TCP 7700) : comptes, salons, relais en
          temps reel des jeux a plusieurs, statistiques et trophees cumules
          des postes (APPS/GAMESRV.PAS) }
        If FileExists('C:\GAMESRV.EXE') Then
          Dummy := NewItem(V, IC_GAMESRV, OB_GAME, 'Serveur de jeux', 'C:\GAMESRV.EXE');
      End;
    VK_AITOOLS :
      Begin
        { Outils IA : interpreteur Python 3 (PYTHON3.PAS du depot DEV-COOLS,
          executable LX qui tourne aussi sur l'OS/2 d'origine), Sumy (resume
          automatique, SUMY.PAS du depot OCR-0) et Agent conversationnel
          (LLAMA-CLI.PAS du depot VIE, modeles GGUF de Hugging Face) }
        If FileExists('C:\AGENTIA.EXE') Then
          Dummy := NewItem(V, IC_AGENTIA, OB_GAME, 'Agent conversationnel', 'C:\AGENTIA.EXE');
        If FileExists('C:\SUMY.EXE') Then
          Dummy := NewItem(V, IC_SUMY, OB_GAME, 'R'#130'sum'#130' automatique (Sumy)', 'C:\SUMY.EXE');
        If FileExists('C:\PYTHON3.EXE') Then
          Dummy := NewItem(V, IC_PYTHON, OB_GAME, 'Python 3', 'C:\PYTHON3.EXE');
      End;
    VK_TECHNO :
      Begin
        { Technologie : Soufflerie (SOUFFLE.PAS du depot AVIONIX, profils
          d'aile .PRO) et VCCTL, laboratoire virtuel d'essais du ciment et
          du beton (VCCTL.PAS du depot CIMENT-0, projets .VCT) }
        If FileExists('C:\SOUFFLE.EXE') Then
          Dummy := NewItem(V, IC_SOUFFLE, OB_GAME, 'Soufflerie', 'C:\SOUFFLE.EXE');
        If FileExists('C:\VCCTL.EXE') Then
          Dummy := NewItem(V, IC_VCCTL, OB_GAME, 'VCCTL - Ciment et b'#130'ton', 'C:\VCCTL.EXE');
        { CHAIRGUN (balistique exterieure) et COMSOL (elements finis 2D) du
          depot BALLISTICS-0, OpenVSP (avions parametriques .VSP) du depot
          AVIONIX et CEMGEMS (thermodynamique du ciment .CGM) du depot CIMENT-0 }
        If FileExists('C:\CHAIRGUN.EXE') Then
          Dummy := NewItem(V, IC_CHAIRGUN, OB_GAME, 'CHAIRGUN', 'C:\CHAIRGUN.EXE');
        If FileExists('C:\COMSOL.EXE') Then
          Dummy := NewItem(V, IC_COMSOL, OB_GAME, 'COMSOL', 'C:\COMSOL.EXE');
        If FileExists('C:\OPENVSP.EXE') Then
          Dummy := NewItem(V, IC_OPENVSP, OB_GAME, 'OpenVSP', 'C:\OPENVSP.EXE');
        If FileExists('C:\CEMGEMS.EXE') Then
          Dummy := NewItem(V, IC_CEMGEMS, OB_GAME, 'CEMGEMS', 'C:\CEMGEMS.EXE');
      End;
    VK_SCIENCE :
      Begin
        { Science : Astronomie (ASTRO.PAS) et Simulateur de planete
          (SIMUPLAN.PAS) du depot Axtro, Anatomie 3D du systeme
          circulatoire (CS3DA.PAS) du depot BIOLOGIE-0, Table des elements
          (ELEMENTS.PAS) et Dessin de chimie (CHEMDRAW.PAS) du depot QCHIMIE }
        If FileExists('C:\ASTRO.EXE') Then
          Dummy := NewItem(V, IC_TELESCOPE, OB_GAME, 'Astronomie', 'C:\ASTRO.EXE');
        If FileExists('C:\SIMUPLAN.EXE') Then
          Dummy := NewItem(V, IC_PLANETSIM, OB_GAME, 'Simulateur de plan'#138'te', 'C:\SIMUPLAN.EXE');
        If FileExists('C:\CS3DA.EXE') Then
          Dummy := NewItem(V, IC_HEART, OB_GAME, 'Anatomie 3D du syst'#138'me circulatoire', 'C:\CS3DA.EXE');
        If FileExists('C:\ELEMENTS.EXE') Then
          Dummy := NewItem(V, IC_ELEMENTS, OB_GAME, 'Table des '#130'l'#130'ments', 'C:\ELEMENTS.EXE');
        If FileExists('C:\CHEMDRAW.EXE') Then
          Dummy := NewItem(V, IC_CHEMDRAW, OB_GAME, 'Dessin de chimie', 'C:\CHEMDRAW.EXE');
        { Histoire (HISTORY.PAS) : dictionnaire des dates, Les bases et
          Annexes de la section Histoire de gladir.com }
        If FileExists('C:\HISTORY.EXE') Then
          Dummy := NewItem(V, IC_HISTORY, OB_GAME, 'Histoire', 'C:\HISTORY.EXE');
        { Math : carnets de calcul symbolique (MATHEMATICA.PAS du depot
          MATHIX, renomme Math) }
        If FileExists('C:\MATH.EXE') Then
          Dummy := NewItem(V, IC_MATH, OB_GAME, 'Math', 'C:\MATH.EXE');
        { StormView : visionneuse de radar meteo (Level II, .SVR, ASCII du
          Quebec), portage de STORMVIEW.PAS du depot METEOPOLIS }
        If FileExists('C:\STORMVW.EXE') Then
          Dummy := NewItem(V, IC_STORMVW, OB_GAME, 'StormView', 'C:\STORMVW.EXE');
        { Statistiques de temperature : 249 pays, graphiques en colonnes,
          conversions (d'apres TEMP.PAS et CONVERS.PAS du depot METEOPOLIS) }
        If FileExists('C:\TEMP.EXE') Then
          Dummy := NewItem(V, IC_TEMP, OB_GAME, 'Statistiques de temp'#130'rature', 'C:\TEMP.EXE');
      End;
    VK_DEVKIT :
      Begin
        { Developer Kit : l'EDI Pascal Developer (compilateur OS2PC.EXE) }
        If PasDevPath <> '' Then
          Dummy := NewItem(V, IC_PASDEV, OB_GAME, 'Pascal Developer', PasDevPath);
        { Web Developer : pages HTML, ASP, PSP, PHP, CSS, JavaScript (genre HomeSite) }
        If FileExists('C:\WEBDEV.EXE') Then
          Dummy := NewItem(V, IC_WEBDEV, OB_GAME, 'Web Developer', 'C:\WEBDEV.EXE');
        { SQL Developer : PostgreSQL, MariaDB/MySQL, SQL Server .MDF (SQLCMD.EXE),
          tables dBASE, CSV, Clarion, Btrieve, MyISAM (genre SSMS) }
        If FileExists('C:\SQLDEV.EXE') Then
          Dummy := NewItem(V, IC_SQLDEV, OB_GAME, 'SQL Developer', 'C:\SQLDEV.EXE');
        { PascalFlow : flux d'automatisation dans l'esprit de Power Automate,
          enregistres en Pascal (.pf) }
        If FileExists('C:\PF.EXE') Then
          Dummy := NewItem(V, IC_PFLOW, OB_GAME, 'PascalFlow', 'C:\PF.EXE');
        { Visual Pascal : feuilles, controles et evenements dans l'esprit de
          Visual Basic 6, programmes en Pascal compiles par OS2PC.EXE }
        If FileExists('C:\VP.EXE') Then
          Dummy := NewItem(V, IC_VP, OB_GAME, 'Visual Pascal', 'C:\VP.EXE');
        { debogueur des programmes d'OS/2-0 (dans l'esprit de Turbo Debugger) }
        If FileExists('C:\OS2DBG.EXE') Then
          Dummy := NewItem(V, IC_DEBUGGER, OB_GAME, 'OS2-Zero Debugger', 'C:\OS2DBG.EXE');
        { copie du code source d'OS/2-0 depuis GitHub }
        If FileExists('C:\GETSRC.EXE') Then
          Dummy := NewItem(V, IC_GETSRC, OB_GAME, 'T' + Chr(130) + 'l' + Chr(130) + 'charger le code source d''OS2-Zero',
                           'C:\GETSRC.EXE');
        { Client GitHub et Client SVN : aussi dans Outils reseau (le meme
          programme, deux objets) }
        If FileExists('C:\GITCLI.EXE') Then
          Dummy := NewItem(V, IC_GITCLI, OB_GAME, 'Client GitHub', 'C:\GITCLI.EXE');
        If FileExists('C:\SVNCLI.EXE') Then
          Dummy := NewItem(V, IC_SVNCLI, OB_GAME, 'Client SVN', 'C:\SVNCLI.EXE');
        { GW-BASIC : interpreteur BASIC (depot GWBASIC-0), exemples dans
          C:\GWBASIC }
        If FileExists('C:\GWBASIC.EXE') Then
          Dummy := NewItem(V, IC_GWBASIC, OB_GAME, 'GW-BASIC', 'C:\GWBASIC.EXE');
        { Pascal/4 Developer : EDI du langage Pascal/4 (compilateur
          PASCAL4.EXE), concepteur de formulaires, importation ABAP/4 }
        If FileExists('C:\P4DEV.EXE') Then
          Dummy := NewItem(V, IC_P4DEV, OB_GAME, 'Pascal/4 Developer', 'C:\P4DEV.EXE');
        { SolderRun-BPM : diagrammes de flux de donnees hierarchiques
          (SR.PAS du depot CloneDRAW) }
        If FileExists('C:\SOLDERUN.EXE') Then
          Dummy := NewItem(V, IC_SOLDERUN, OB_GAME, 'SolderRun-BPM', 'C:\SOLDERUN.EXE');
        { Test de charge : PMETER de DEV-COOLS (tests de charge HTTP)
          porte sur PM et les API d'OS/2 }
        If FileExists('C:\PMETER.EXE') Then
          Dummy := NewItem(V, IC_PMETER, OB_GAME, 'Test de charge', 'C:\PMETER.EXE');
        { PMREXX : procedures REXX executees dans une fenetre de PM
          (REXX.PAS du depot DEV-COOLS) }
        If FileExists('C:\PMREXX.EXE') Then
          Dummy := NewItem(V, IC_PMREXX, OB_GAME, 'PMREXX', 'C:\PMREXX.EXE');
        { Zero QBasic : environnement QBASIC (editeur bleu, interpreteur),
          exemples dans C:\QBASIC }
        If FileExists('C:\QBASIC.EXE') Then
          Dummy := NewItem(V, IC_QBASIC, OB_GAME, 'Zero QBasic', 'C:\QBASIC.EXE');
        { Zero C# Developer : EDI du compilateur Zero C# (CSC.EXE, cibles
          OS/2, Windows et DOS), exemples dans C:\CSHARP }
        If FileExists('C:\CSDEV.EXE') Then
          Dummy := NewItem(V, IC_CSDEV, OB_GAME, 'Zero C# Developer', 'C:\CSDEV.EXE');
        { Python 3 : deuxieme objet du meme PYTHON3.EXE que dans Outils IA }
        If FileExists('C:\PYTHON3.EXE') Then
          Dummy := NewItem(V, IC_PYTHON, OB_GAME, 'Python 3', 'C:\PYTHON3.EXE');
        { Zero Node.js Developer : EDI multifenetre (coloration JavaScript)
          qui lance NODE.EXE, NPM.EXE et NPX.EXE, exemples dans C:\NODEJS }
        If FileExists('C:\NODEDEV.EXE') Then
          Dummy := NewItem(V, IC_NODEDEV, OB_GAME, 'Zero Node.js Developer', 'C:\NODEDEV.EXE');
      End;
    VK_SETUP :
      Begin
        Dummy := NewItem(V, IC_SCREEN, OB_SYSSET, 'Syst'#138'me', '');
        Dummy := NewItem(V, IC_MOUSE, OB_MOUSE, MouseTitle, '');
        Dummy := NewItem(V, IC_PALETTE, OB_COLORS, 'Couleurs du bureau', '');
        Dummy := NewItem(V, IC_LANG, OB_LANG, 'Langue', '');
        { (Pays reste le dernier objet du dossier) }
        If FileExists('C:\DEVMGR.EXE') Then
          Dummy := NewItem(V, IC_HARDWARE, OB_GAME, 'Gestionnaire de p'#130'riph'#130'riques', 'C:\DEVMGR.EXE');
        Dummy := NewItem(V, IC_GLOBE, OB_COUNTRY, CountryTitle, '');
      End;
    VK_DRIVES :
      Begin
        D := 0; L := 0;
        Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@L));
        { lettre du CD-ROM : C: au demarrage du CD, sinon la premiere libre
          apres les partitions du disque dur (D: le plus souvent) }
        Cd := KDiskCtl(12, 0, 0);
        { A: : le lecteur de disquettes, quand il existe (comme le
          "Drive A" du dossier Drives de Warp) }
        If (L And 1) <> 0 Then Dummy := NewItem(V, IC_FLOPPY, OB_DIR, 'Lecteur A', 'A:');
        For K := 2 To 25 Do
          If (L And (1 Shl K)) <> 0 Then
          Begin
            If K = Cd Then Dummy := NewItem(V, IC_CDROM, OB_DIR, 'Lecteur ' + Chr(65 + K) + ' (CD-ROM)',
                                           Chr(65 + K) + ':\')
            Else If (K >= 3) And (RemoteOf(K) <> '') Then
              Dummy := NewItem(V, IC_DISK, OB_DIR, 'Lecteur ' + Chr(65 + K) + ' (' + RemoteOf(K) + ')',
                               Chr(65 + K) + ':\')
            Else Dummy := NewItem(V, IC_DISK, OB_DIR, 'Lecteur ' + Chr(65 + K), Chr(65 + K) + ':\');
          End;
      End;
    VK_DIR :
      Begin
        AddSorted(V, Vw(V)^.Path);
        AddShadows(V, UpStr(Vw(V)^.Path));
      End;
  End;
  SortItems(V);
  Layout(V);
  If Vw(V)^.Kind <> VK_DESK Then UpdScroll(V);
End;

{ ==================================================================== }
{ Dessin des icones (GPI sur l'espace de presentation de la fenetre)    }
{ ==================================================================== }

Procedure GBox(Hps, X1, Y1, X2, Y2, C, Fl : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiBox(Hps, Fl, LongInt(@P), 0, 0);
End;

Procedure FBox(Hps, X1, Y1, X2, Y2, Fill, Edge : LongInt);
Begin
  GBox(Hps, X1, Y1, X2, Y2, Fill, DRO_FILL);
  If Edge <> Fill Then GBox(Hps, X1, Y1, X2, Y2, Edge, DRO_OUTLINE);
End;

Procedure GLn(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ disque plein (pions d'Othello) : une ligne par rangee }
Procedure GDisc(Hps, X, Y, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) + Dy * Dy <= R * R + R Do Inc(W);
    GLn(Hps, X - W, Y + Dy, X + W, Y + Dy, C);
  End;
End;

{ hexagone (sommets a gauche et a droite) de rayon R, demi-hauteur H }
Procedure GHex(Hps, X, Y, R, H, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -H To H Do
  Begin
    W := R - Abs(Dy) * R Div (2 * H);
    GLn(Hps, X - W, Y + Dy, X + W, Y + Dy, C);
  End;
End;

{ fleche (case de backgammon) de base Yb, pointe vers le haut (Dir 1) ou le bas }
Procedure GPoint(Hps, X, Yb, Dir, C : LongInt);
Var I, W : LongInt;
Begin
  For I := 0 To 10 Do
  Begin
    W := 3 * (11 - I) Div 11;
    GLn(Hps, X - W, Yb + I * Dir, X + W, Yb + I * Dir, C);
  End;
End;

{ texte tel quel (etiquettes deja traduites) }
Procedure GTextRaw(Hps, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt; B : Array[0..259] Of Byte;
Begin
  PutZ(LongInt(@B), S);
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + Length(S) * 8; Rc[3] := Y + 16;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@B), LongInt(@Rc), Fg, Bg, 0);
End;

{ texte traduit dans la langue du bureau (Tr) }
Procedure GText(Hps, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt; B : Array[0..259] Of Byte;
Begin
  S := Tr(S);
  PutZ(LongInt(@B), S);
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + Length(S) * 8; Rc[3] := Y + 16;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@B), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure IconFolder(Hps, X, Y, Fill : LongInt);
Begin
  FBox(Hps, X + 2, Y + 22, X + 13, Y + 26, Fill, CLR_BROWN);
  FBox(Hps, X + 1, Y + 4, X + 30, Y + 23, Fill, CLR_BROWN);
  GLn(Hps, X + 2, Y + 21, X + 29, Y + 21, CLR_WHITE);
End;

Procedure IconWindow(Hps, X, Y : LongInt);
Begin
  FBox(Hps, X + 2, Y + 4, X + 29, Y + 28, CLR_PALEGRAY, CLR_BLACK);
  FBox(Hps, X + 3, Y + 23, X + 28, Y + 27, CLR_DARKBLUE, CLR_DARKBLUE);
  FBox(Hps, X + 4, Y + 6, X + 27, Y + 21, CLR_WHITE, CLR_DARKGRAY);
End;

Procedure IconPage(Hps, X, Y : LongInt);
Var K : LongInt;
Begin
  FBox(Hps, X + 6, Y + 2, X + 25, Y + 29, CLR_WHITE, CLR_BLACK);
  FBox(Hps, X + 19, Y + 23, X + 25, Y + 29, CLR_PALEGRAY, CLR_BLACK);
  K := 0;
  While K < 5 Do
  Begin
    GLn(Hps, X + 9, Y + 19 - K * 3, X + 22, Y + 19 - K * 3, CLR_DARKGRAY);
    Inc(K);
  End;
End;

Procedure DrawIcon(Hps, Icon, X, Y : LongInt);
Var K, R, C : LongInt;
Begin
  Case Icon Of
    IC_FOLDER : IconFolder(Hps, X, Y, CLR_YELLOW);
    IC_SYSTEM :
      Begin
        IconFolder(Hps, X, Y, CLR_YELLOW);
        FBox(Hps, X + 9, Y + 8, X + 22, Y + 18, CLR_DARKBLUE, CLR_BLACK);
        GText(Hps, X + 12, Y + 5, '2', CLR_WHITE, CLR_DARKBLUE);
      End;
    IC_DRIVES :
      Begin
        IconFolder(Hps, X, Y, CLR_YELLOW);
        FBox(Hps, X + 7, Y + 8, X + 24, Y + 15, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 20, Y + 10, X + 22, Y + 11, CLR_GREEN, DRO_FILL);
      End;
    IC_PROGRAM : IconWindow(Hps, X, Y);
    IC_CMD :
      Begin
        FBox(Hps, X + 1, Y + 4, X + 30, Y + 28, CLR_BLACK, CLR_PALEGRAY);
        GText(Hps, X + 4, Y + 10, 'C:>', CLR_WHITE, CLR_BLACK);
      End;
    IC_DOSBOOT :
      Begin
        { disquette 3,5 pouces : corps bleu, volet metallique en haut
          (fente), etiquette blanche ; devant, l'invite A> }
        FBox(Hps, X + 2, Y + 8, X + 24, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        FBox(Hps, X + 8, Y + 22, X + 19, Y + 30, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 15, Y + 24, X + 17, Y + 29, CLR_DARKBLUE, DRO_FILL);
        FBox(Hps, X + 5, Y + 12, X + 21, Y + 19, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 7, Y + 16, X + 19, Y + 16, CLR_BLUE);
        GLn(Hps, X + 7, Y + 14, X + 16, Y + 14, CLR_BLUE);
        FBox(Hps, X + 12, Y + 1, X + 31, Y + 11, CLR_BLACK, CLR_PALEGRAY);
        GText(Hps, X + 14, Y - 3, 'A>', CLR_WHITE, CLR_BLACK);
      End;
    IC_BATCH :
      Begin
        IconPage(Hps, X, Y);
        FBox(Hps, X + 1, Y + 1, X + 17, Y + 12, CLR_BLACK, CLR_BLACK);
        GText(Hps, X + 2, Y - 2, 'C>', CLR_WHITE, CLR_BLACK);
      End;
    IC_FILE : IconPage(Hps, X, Y);
    IC_CDROM, IC_DISK :
      Begin
        FBox(Hps, X + 1, Y + 9, X + 30, Y + 22, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 5, Y + 16, X + 21, Y + 16, CLR_BLACK);
        If Icon = IC_CDROM Then GBox(Hps, X + 24, Y + 12, X + 27, Y + 13, CLR_GREEN, DRO_FILL)
        Else GBox(Hps, X + 24, Y + 12, X + 27, Y + 13, CLR_RED, DRO_FILL);
      End;
    IC_SHUTDOWN :
      Begin
        FBox(Hps, X + 6, Y + 4, X + 25, Y + 27, CLR_RED, CLR_DARKRED);
        GBox(Hps, X + 14, Y + 13, X + 17, Y + 24, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 10, Y + 8, X + 21, Y + 10, CLR_WHITE, DRO_FILL);
      End;
    IC_WINLIST :
      Begin
        FBox(Hps, X + 1, Y + 12, X + 20, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 2, Y + 26, X + 19, Y + 28, CLR_DARKBLUE, CLR_DARKBLUE);
        FBox(Hps, X + 11, Y + 2, X + 30, Y + 19, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 12, Y + 16, X + 29, Y + 18, CLR_DARKBLUE, CLR_DARKBLUE);
        FBox(Hps, X + 13, Y + 4, X + 28, Y + 14, CLR_WHITE, CLR_WHITE);
      End;
    IC_TEMPL :
      Begin
        IconFolder(Hps, X, Y, CLR_YELLOW);
        FBox(Hps, X + 8, Y + 6, X + 23, Y + 19, CLR_WHITE, CLR_DARKGRAY);
        GLn(Hps, X + 10, Y + 15, X + 21, Y + 15, CLR_DARKGRAY);
        GLn(Hps, X + 10, Y + 11, X + 21, Y + 11, CLR_DARKGRAY);
      End;
    IC_SHRED :
      Begin
        FBox(Hps, X + 6, Y + 18, X + 25, Y + 28, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 9, Y + 25, X + 22, Y + 26, CLR_BLACK, DRO_FILL);
        GLn(Hps, X + 9, Y + 4, X + 9, Y + 17, CLR_DARKGRAY);
        GLn(Hps, X + 13, Y + 2, X + 13, Y + 17, CLR_DARKGRAY);
        GLn(Hps, X + 17, Y + 5, X + 17, Y + 17, CLR_DARKGRAY);
        GLn(Hps, X + 21, Y + 3, X + 21, Y + 17, CLR_DARKGRAY);
      End;
    IC_SETUP :
      Begin
        IconFolder(Hps, X, Y, CLR_YELLOW);
        FBox(Hps, X + 9, Y + 7, X + 22, Y + 18, CLR_PALEGRAY, CLR_DARKGRAY);
        GBox(Hps, X + 13, Y + 10, X + 18, Y + 15, CLR_DARKGRAY, DRO_FILL);
      End;
    IC_SCREEN :
      Begin
        FBox(Hps, X + 2, Y + 8, X + 29, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 5, Y + 11, X + 26, Y + 26, CLR_DARKBLUE, CLR_DARKGRAY);
        FBox(Hps, X + 11, Y + 2, X + 20, Y + 7, CLR_PALEGRAY, CLR_BLACK);
      End;
    IC_MOUSE :
      Begin
        FBox(Hps, X + 9, Y + 2, X + 22, Y + 22, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 15, Y + 16, X + 15, Y + 22, CLR_BLACK);
        GLn(Hps, X + 9, Y + 16, X + 22, Y + 16, CLR_BLACK);
        GLn(Hps, X + 15, Y + 22, X + 15, Y + 29, CLR_DARKGRAY);
      End;
    IC_PALETTE :
      Begin
        FBox(Hps, X + 2, Y + 6, X + 29, Y + 26, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 5, Y + 17, X + 10, Y + 22, CLR_RED, DRO_FILL);
        GBox(Hps, X + 13, Y + 17, X + 18, Y + 22, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 21, Y + 17, X + 26, Y + 22, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 5, Y + 9, X + 10, Y + 14, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 13, Y + 9, X + 18, Y + 14, CLR_CYAN, DRO_FILL);
        GBox(Hps, X + 21, Y + 9, X + 26, Y + 14, CLR_DARKRED, DRO_FILL);
      End;
    IC_GLOBE :
      Begin
        GBox(Hps, X + 4, Y + 4, X + 27, Y + 27, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 4, Y + 4, X + 27, Y + 27, CLR_DARKBLUE, DRO_OUTLINE);
        FBox(Hps, X + 8, Y + 14, X + 14, Y + 23, CLR_GREEN, CLR_GREEN);
        FBox(Hps, X + 17, Y + 8, X + 23, Y + 15, CLR_GREEN, CLR_GREEN);
        GLn(Hps, X + 4, Y + 16, X + 27, Y + 16, CLR_CYAN);
      End;
    IC_CARDS :
      Begin
        { deux cartes : un as de pique sur un dos bleu }
        FBox(Hps, X + 3, Y + 8, X + 19, Y + 29, CLR_DARKBLUE, CLR_BLACK);
        FBox(Hps, X + 12, Y + 2, X + 28, Y + 23, CLR_WHITE, CLR_BLACK);
        GText(Hps, X + 16, Y + 5, Chr(6), CLR_BLACK, CLR_WHITE);
        GText(Hps, X + 13, Y + 9, 'A', CLR_RED, CLR_WHITE);
      End;
    IC_CHESS :
      Begin
        { un damier et un cavalier }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 2, Y + 16, X + 15, Y + 29, CLR_DARKCYAN, DRO_FILL);
        GBox(Hps, X + 16, Y + 2, X + 29, Y + 15, CLR_DARKCYAN, DRO_FILL);
        FBox(Hps, X + 9, Y + 5, X + 22, Y + 8, CLR_BLACK, CLR_BLACK);
        FBox(Hps, X + 12, Y + 8, X + 20, Y + 19, CLR_BLACK, CLR_BLACK);
        FBox(Hps, X + 8, Y + 17, X + 19, Y + 24, CLR_BLACK, CLR_BLACK);
        FBox(Hps, X + 15, Y + 24, X + 19, Y + 27, CLR_BLACK, CLR_BLACK);
      End;
    IC_OTHELLO :
      Begin
        { plateau vert, un pion noir et un pion blanc }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_DARKGREEN, CLR_BLACK);
        GLn(Hps, X + 15, Y + 2, X + 15, Y + 29, CLR_BLACK);
        GLn(Hps, X + 2, Y + 15, X + 29, Y + 15, CLR_BLACK);
        GDisc(Hps, X + 9, Y + 22, 5, CLR_BLACK);
        GDisc(Hps, X + 22, Y + 9, 5, CLR_BLACK);
        GDisc(Hps, X + 22, Y + 9, 4, CLR_WHITE);
        GDisc(Hps, X + 9, Y + 9, 5, CLR_BLACK);
        GDisc(Hps, X + 22, Y + 22, 5, CLR_BLACK);
        GDisc(Hps, X + 22, Y + 22, 4, CLR_WHITE);
      End;
    IC_TILEMAN :
      Begin
        { territoire bleu, trace cyan, joueur jaune et ennemi rouge }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_DARKGRAY, CLR_BLACK);
        GBox(Hps, X + 3, Y + 3, X + 12, Y + 28, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 3, Y + 3, X + 28, Y + 10, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 13, Y + 18, X + 24, Y + 20, CLR_CYAN, DRO_FILL);
        GBox(Hps, X + 22, Y + 11, X + 24, Y + 20, CLR_CYAN, DRO_FILL);
        GLn(Hps, X + 7, Y + 3, X + 7, Y + 28, CLR_DARKBLUE);
        GLn(Hps, X + 3, Y + 6, X + 28, Y + 6, CLR_DARKBLUE);
        GDisc(Hps, X + 23, Y + 13, 3, CLR_BLACK);
        GDisc(Hps, X + 23, Y + 13, 2, CLR_YELLOW);
        GDisc(Hps, X + 19, Y + 25, 3, CLR_BLACK);
        GDisc(Hps, X + 19, Y + 25, 2, CLR_RED);
      End;
    IC_HEX2048 :
      Begin
        { trois tuiles hexagonales }
        GHex(Hps, X + 9, Y + 16, 9, 8, CLR_BLACK);
        GHex(Hps, X + 9, Y + 16, 7, 6, CLR_YELLOW);
        GHex(Hps, X + 22, Y + 24, 9, 8, CLR_BLACK);
        GHex(Hps, X + 22, Y + 24, 7, 6, CLR_CYAN);
        GHex(Hps, X + 22, Y + 8, 9, 8, CLR_BLACK);
        GHex(Hps, X + 22, Y + 8, 7, 6, CLR_PINK);
        GLn(Hps, X + 8, Y + 19, X + 10, Y + 19, CLR_BLACK);
        GLn(Hps, X + 10, Y + 19, X + 10, Y + 16, CLR_BLACK);
        GLn(Hps, X + 8, Y + 16, X + 10, Y + 16, CLR_BLACK);
        GLn(Hps, X + 8, Y + 16, X + 8, Y + 13, CLR_BLACK);
        GLn(Hps, X + 8, Y + 13, X + 10, Y + 13, CLR_BLACK);
      End;
    IC_POKER :
      Begin
        { deux cartes en eventail et un jeton }
        FBox(Hps, X + 3, Y + 7, X + 17, Y + 28, CLR_WHITE, CLR_BLACK);
        GText(Hps, X + 5, Y + 12, Chr(3), CLR_RED, CLR_WHITE);
        FBox(Hps, X + 12, Y + 3, X + 26, Y + 24, CLR_WHITE, CLR_BLACK);
        GText(Hps, X + 15, Y + 7, Chr(6), CLR_BLACK, CLR_WHITE);
        GDisc(Hps, X + 25, Y + 6, 5, CLR_BLACK);
        GDisc(Hps, X + 25, Y + 6, 4, CLR_RED);
        GDisc(Hps, X + 25, Y + 6, 1, CLR_WHITE);
      End;
    IC_BILLARD :
      Begin
        { table verte, bandes, poches, queue et boules }
        FBox(Hps, X + 1, Y + 5, X + 30, Y + 26, CLR_BROWN, CLR_BLACK);
        GBox(Hps, X + 4, Y + 8, X + 27, Y + 23, CLR_DARKGREEN, DRO_FILL);
        GDisc(Hps, X + 4, Y + 8, 2, CLR_BLACK);
        GDisc(Hps, X + 27, Y + 8, 2, CLR_BLACK);
        GDisc(Hps, X + 4, Y + 23, 2, CLR_BLACK);
        GDisc(Hps, X + 27, Y + 23, 2, CLR_BLACK);
        GDisc(Hps, X + 15, Y + 8, 2, CLR_BLACK);
        GDisc(Hps, X + 15, Y + 23, 2, CLR_BLACK);
        GDisc(Hps, X + 19, Y + 17, 2, CLR_YELLOW);
        GDisc(Hps, X + 23, Y + 15, 2, CLR_RED);
        GDisc(Hps, X + 22, Y + 19, 2, CLR_BLACK);
        GDisc(Hps, X + 10, Y + 14, 2, CLR_WHITE);
        GLn(Hps, X + 1, Y + 9, X + 7, Y + 13, CLR_YELLOW);
      End;
    IC_CHECKERS :
      Begin
        { damier de 4 x 4, pions rouges et blancs }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 3, Y + 3, X + 9, Y + 9, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 17, Y + 3, X + 22, Y + 9, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 10, Y + 10, X + 16, Y + 16, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 23, Y + 10, X + 28, Y + 16, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 3, Y + 17, X + 9, Y + 22, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 17, Y + 17, X + 22, Y + 22, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 10, Y + 23, X + 16, Y + 28, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 23, Y + 23, X + 28, Y + 28, CLR_DARKGRAY, DRO_FILL);
        GDisc(Hps, X + 13, Y + 25, 3, CLR_BLACK);
        GDisc(Hps, X + 13, Y + 25, 2, CLR_RED);
        GDisc(Hps, X + 26, Y + 25, 3, CLR_BLACK);
        GDisc(Hps, X + 26, Y + 25, 2, CLR_RED);
        GDisc(Hps, X + 6, Y + 6, 3, CLR_BLACK);
        GDisc(Hps, X + 6, Y + 6, 2, CLR_WHITE);
        GDisc(Hps, X + 19, Y + 13, 3, CLR_BLACK);
        GDisc(Hps, X + 19, Y + 13, 2, CLR_WHITE);
      End;
    IC_BATTLE :
      Begin
        { mer quadrillee, navire, coup au but et coup dans l'eau }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_DARKBLUE, CLR_BLACK);
        GLn(Hps, X + 9, Y + 3, X + 9, Y + 28, CLR_BLUE);
        GLn(Hps, X + 16, Y + 3, X + 16, Y + 28, CLR_BLUE);
        GLn(Hps, X + 23, Y + 3, X + 23, Y + 28, CLR_BLUE);
        GLn(Hps, X + 3, Y + 9, X + 28, Y + 9, CLR_BLUE);
        GLn(Hps, X + 3, Y + 16, X + 28, Y + 16, CLR_BLUE);
        GLn(Hps, X + 3, Y + 23, X + 28, Y + 23, CLR_BLUE);
        GBox(Hps, X + 4, Y + 18, X + 21, Y + 22, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 22, Y + 19, X + 25, Y + 20, CLR_PALEGRAY);
        GLn(Hps, X + 22, Y + 21, X + 25, Y + 20, CLR_PALEGRAY);
        GLn(Hps, X + 4, Y + 18, X + 21, Y + 18, CLR_BLACK);
        GDisc(Hps, X + 12, Y + 20, 2, CLR_RED);
        GDisc(Hps, X + 12, Y + 20, 1, CLR_YELLOW);
        GDisc(Hps, X + 20, Y + 8, 2, CLR_WHITE);
        GDisc(Hps, X + 8, Y + 6, 1, CLR_WHITE);
      End;
    IC_SOKOBAN :
      Begin
        { murs de briques, caisse, cible et magasinier }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 3, Y + 22, X + 28, Y + 28, CLR_DARKPINK, DRO_FILL);
        GBox(Hps, X + 3, Y + 3, X + 8, Y + 21, CLR_DARKPINK, DRO_FILL);
        GLn(Hps, X + 3, Y + 25, X + 28, Y + 25, CLR_PINK);
        GLn(Hps, X + 11, Y + 22, X + 11, Y + 25, CLR_BLACK);
        GLn(Hps, X + 20, Y + 25, X + 20, Y + 28, CLR_BLACK);
        GLn(Hps, X + 3, Y + 12, X + 8, Y + 12, CLR_PINK);
        FBox(Hps, X + 11, Y + 5, X + 19, Y + 13, CLR_BROWN, CLR_BLACK);
        GLn(Hps, X + 11, Y + 5, X + 19, Y + 13, CLR_YELLOW);
        GLn(Hps, X + 11, Y + 13, X + 19, Y + 5, CLR_YELLOW);
        GLn(Hps, X + 25, Y + 6, X + 27, Y + 8, CLR_BLUE);
        GLn(Hps, X + 27, Y + 8, X + 25, Y + 10, CLR_BLUE);
        GLn(Hps, X + 25, Y + 10, X + 23, Y + 8, CLR_BLUE);
        GLn(Hps, X + 23, Y + 8, X + 25, Y + 6, CLR_BLUE);
        GDisc(Hps, X + 24, Y + 18, 2, CLR_YELLOW);
        GBox(Hps, X + 22, Y + 13, X + 26, Y + 16, CLR_BLUE, DRO_FILL);
      End;
    IC_BACCARAT :
      Begin
        { tapis vert, deux cartes (9 et 8) et un jeton }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, CLR_BLACK);
        FBox(Hps, X + 3, Y + 11, X + 14, Y + 28, CLR_WHITE, CLR_BLACK);
        GText(Hps, X + 5, Y + 12, '9', CLR_RED, CLR_WHITE);
        FBox(Hps, X + 17, Y + 11, X + 28, Y + 28, CLR_WHITE, CLR_BLACK);
        GText(Hps, X + 19, Y + 12, '8', CLR_BLACK, CLR_WHITE);
        GDisc(Hps, X + 16, Y + 6, 5, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 6, 4, CLR_BLUE);
        GDisc(Hps, X + 16, Y + 6, 2, CLR_WHITE);
      End;
    IC_HANOIS :
      Begin
        { socle, trois tiges et la pile de disques }
        GBox(Hps, X + 1, Y + 3, X + 30, Y + 6, CLR_BROWN, DRO_FILL);
        GLn(Hps, X + 1, Y + 6, X + 30, Y + 6, CLR_YELLOW);
        GBox(Hps, X + 5, Y + 7, X + 6, Y + 25, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 15, Y + 7, X + 16, Y + 25, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 25, Y + 7, X + 26, Y + 25, CLR_BROWN, DRO_FILL);
        FBox(Hps, X + 7, Y + 7, X + 24, Y + 10, CLR_BLUE, CLR_BLACK);
        FBox(Hps, X + 9, Y + 11, X + 22, Y + 14, CLR_GREEN, CLR_BLACK);
        FBox(Hps, X + 11, Y + 15, X + 20, Y + 18, CLR_YELLOW, CLR_BLACK);
        FBox(Hps, X + 22, Y + 7, X + 29, Y + 10, CLR_RED, CLR_BLACK);
      End;
    IC_BABY :
      Begin
        { nuit, immeuble en feu, bebe dans les airs, toile des pompiers }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 2, X + 9, Y + 22, CLR_RED, DRO_FILL);
        GBox(Hps, X + 4, Y + 14, X + 7, Y + 17, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 4, Y + 6, X + 7, Y + 9, CLR_BLACK, DRO_FILL);
        GDisc(Hps, X + 5, Y + 25, 3, CLR_YELLOW);
        GDisc(Hps, X + 5, Y + 24, 2, CLR_RED);
        GDisc(Hps, X + 19, Y + 21, 3, CLR_WHITE);
        GBox(Hps, X + 17, Y + 15, X + 21, Y + 18, CLR_PINK, DRO_FILL);
        GLn(Hps, X + 13, Y + 5, X + 27, Y + 5, CLR_WHITE);
        GBox(Hps, X + 12, Y + 2, X + 13, Y + 7, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 27, Y + 2, X + 28, Y + 7, CLR_YELLOW, DRO_FILL);
        GDisc(Hps, X + 12, Y + 9, 1, CLR_RED);
        GDisc(Hps, X + 28, Y + 9, 1, CLR_RED);
      End;
    IC_421 :
      Begin
        { trois des : 4, 2 et 1 }
        FBox(Hps, X + 2, Y + 17, X + 15, Y + 30, CLR_WHITE, CLR_BLACK);
        GDisc(Hps, X + 5, Y + 27, 1, CLR_BLACK);
        GDisc(Hps, X + 12, Y + 27, 1, CLR_BLACK);
        GDisc(Hps, X + 5, Y + 20, 1, CLR_BLACK);
        GDisc(Hps, X + 12, Y + 20, 1, CLR_BLACK);
        FBox(Hps, X + 17, Y + 17, X + 30, Y + 30, CLR_WHITE, CLR_BLACK);
        GDisc(Hps, X + 27, Y + 27, 1, CLR_BLACK);
        GDisc(Hps, X + 20, Y + 20, 1, CLR_BLACK);
        FBox(Hps, X + 9, Y + 1, X + 22, Y + 14, CLR_WHITE, CLR_BLACK);
        GDisc(Hps, X + 15, Y + 7, 2, CLR_RED);
      End;
    IC_PAINT :
      Begin
        { palette de peintre (taches de couleur) et pinceau }
        GDisc(Hps, X + 14, Y + 13, 12, CLR_BLACK);
        GDisc(Hps, X + 14, Y + 13, 11, CLR_YELLOW);
        GDisc(Hps, X + 19, Y + 7, 3, CLR_PALEGRAY);
        GDisc(Hps, X + 7, Y + 15, 3, CLR_RED);
        GDisc(Hps, X + 12, Y + 21, 3, CLR_BLUE);
        GDisc(Hps, X + 20, Y + 19, 3, CLR_GREEN);
        GDisc(Hps, X + 8, Y + 8, 2, CLR_DARKBLUE);
        GLn(Hps, X + 17, Y + 14, X + 30, Y + 29, CLR_BROWN);
        GLn(Hps, X + 18, Y + 14, X + 30, Y + 28, CLR_BROWN);
        GBox(Hps, X + 15, Y + 11, X + 18, Y + 14, CLR_DARKGRAY, DRO_FILL);
      End;
    IC_WORDIUM :
      Begin
        { feuille de texte (coin replie), grand W bleu et plume }
        FBox(Hps, X + 5, Y + 2, X + 24, Y + 29, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 19, Y + 29, X + 24, Y + 24, CLR_BLACK);
        GBox(Hps, X + 20, Y + 25, X + 23, Y + 28, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 8, Y + 25, X + 10, Y + 18, CLR_BLUE);
        GLn(Hps, X + 10, Y + 18, X + 12, Y + 23, CLR_BLUE);
        GLn(Hps, X + 12, Y + 23, X + 14, Y + 18, CLR_BLUE);
        GLn(Hps, X + 14, Y + 18, X + 16, Y + 25, CLR_BLUE);
        GLn(Hps, X + 9, Y + 25, X + 11, Y + 18, CLR_BLUE);
        GLn(Hps, X + 15, Y + 18, X + 17, Y + 25, CLR_BLUE);
        GLn(Hps, X + 8, Y + 14, X + 21, Y + 14, CLR_DARKGRAY);
        GLn(Hps, X + 8, Y + 11, X + 21, Y + 11, CLR_DARKGRAY);
        GLn(Hps, X + 8, Y + 8, X + 18, Y + 8, CLR_DARKGRAY);
        GLn(Hps, X + 8, Y + 5, X + 20, Y + 5, CLR_DARKGRAY);
        GLn(Hps, X + 30, Y + 30, X + 20, Y + 4, CLR_BROWN);
        GLn(Hps, X + 29, Y + 30, X + 19, Y + 5, CLR_BROWN);
        GLn(Hps, X + 30, Y + 29, X + 25, Y + 20, CLR_BROWN);
        GLn(Hps, X + 20, Y + 4, X + 19, Y + 2, CLR_BLACK);
      End;
    IC_EXCELSIOR :
      Begin
        { feuille de calcul : quadrillage, ligne d'en-tete verte et
          histogramme }
        FBox(Hps, X + 2, Y + 3, X + 29, Y + 28, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 3, Y + 23, X + 28, Y + 27, CLR_DARKGREEN, DRO_FILL);
        GLn(Hps, X + 3, Y + 18, X + 28, Y + 18, CLR_PALEGRAY);
        GLn(Hps, X + 3, Y + 13, X + 28, Y + 13, CLR_PALEGRAY);
        GLn(Hps, X + 3, Y + 8, X + 28, Y + 8, CLR_PALEGRAY);
        GLn(Hps, X + 11, Y + 4, X + 11, Y + 22, CLR_PALEGRAY);
        GLn(Hps, X + 20, Y + 4, X + 20, Y + 22, CLR_PALEGRAY);
        GBox(Hps, X + 13, Y + 4, X + 15, Y + 11, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 17, Y + 4, X + 19, Y + 16, CLR_RED, DRO_FILL);
        GBox(Hps, X + 22, Y + 4, X + 24, Y + 20, CLR_DARKGREEN, DRO_FILL);
        GLn(Hps, X + 5, Y + 26, X + 9, Y + 24, CLR_WHITE);
        GLn(Hps, X + 5, Y + 24, X + 9, Y + 26, CLR_WHITE);
      End;
    IC_OUTLINK :
      Begin
        { enveloppe fermee, timbre et fleche d'envoi }
        FBox(Hps, X + 2, Y + 6, X + 29, Y + 25, CLR_WHITE, CLR_DARKBLUE);
        GLn(Hps, X + 3, Y + 24, X + 15, Y + 14, CLR_DARKBLUE);
        GLn(Hps, X + 15, Y + 14, X + 28, Y + 24, CLR_DARKBLUE);
        GLn(Hps, X + 3, Y + 7, X + 12, Y + 15, CLR_PALEGRAY);
        GLn(Hps, X + 28, Y + 7, X + 19, Y + 15, CLR_PALEGRAY);
        GBox(Hps, X + 23, Y + 18, X + 27, Y + 23, CLR_RED, DRO_FILL);
        GBox(Hps, X + 4, Y + 1, X + 13, Y + 3, CLR_DARKGREEN, DRO_FILL);
        GLn(Hps, X + 13, Y + 0, X + 16, Y + 2, CLR_DARKGREEN);
        GLn(Hps, X + 13, Y + 4, X + 16, Y + 2, CLR_DARKGREEN);
      End;
    IC_ASTEROID :
      Begin
        { ciel noir, asteroide cratere, vaisseau et tir }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BLACK, CLR_DARKGRAY);
        GDisc(Hps, X + 21, Y + 21, 7, CLR_BROWN);
        GDisc(Hps, X + 19, Y + 23, 2, CLR_DARKGRAY);
        GDisc(Hps, X + 24, Y + 19, 1, CLR_DARKGRAY);
        GLn(Hps, X + 5, Y + 4, X + 9, Y + 15, CLR_PALEGRAY);
        GLn(Hps, X + 9, Y + 15, X + 13, Y + 4, CLR_PALEGRAY);
        GLn(Hps, X + 5, Y + 4, X + 13, Y + 4, CLR_DARKGRAY);
        GLn(Hps, X + 7, Y + 7, X + 11, Y + 7, CLR_RED);
        GLn(Hps, X + 9, Y + 18, X + 13, Y + 26, CLR_YELLOW);
        GLn(Hps, X + 3, Y + 27, X + 3, Y + 27, CLR_WHITE);
        GLn(Hps, X + 27, Y + 6, X + 27, Y + 6, CLR_WHITE);
        GLn(Hps, X + 15, Y + 29, X + 15, Y + 29, CLR_WHITE);
      End;
    IC_BADUGI :
      Begin
        { quatre cartes en eventail de quatre couleurs sur le tapis }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, CLR_BLACK);
        FBox(Hps, X + 3, Y + 6, X + 12, Y + 22, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X + 9, Y + 8, X + 18, Y + 24, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X + 15, Y + 10, X + 24, Y + 26, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X + 21, Y + 12, X + 29, Y + 28, CLR_WHITE, CLR_BLACK);
        GDisc(Hps, X + 6, Y + 18, 1, CLR_RED);
        GDisc(Hps, X + 12, Y + 20, 1, CLR_BLACK);
        GDisc(Hps, X + 18, Y + 22, 1, CLR_RED);
        GDisc(Hps, X + 24, Y + 24, 1, CLR_BLACK);
        GDisc(Hps, X + 25, Y + 6, 2, CLR_YELLOW);
      End;
    IC_TTT :
      Begin
        { grille de 3 x 3, X verts et O rouges, ligne gagnante }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_WHITE, CLR_DARKBLUE);
        GLn(Hps, X + 11, Y + 3, X + 11, Y + 28, CLR_DARKBLUE);
        GLn(Hps, X + 20, Y + 3, X + 20, Y + 28, CLR_DARKBLUE);
        GLn(Hps, X + 3, Y + 11, X + 28, Y + 11, CLR_DARKBLUE);
        GLn(Hps, X + 3, Y + 20, X + 28, Y + 20, CLR_DARKBLUE);
        GLn(Hps, X + 4, Y + 22, X + 9, Y + 27, CLR_GREEN);
        GLn(Hps, X + 4, Y + 27, X + 9, Y + 22, CLR_GREEN);
        GLn(Hps, X + 22, Y + 4, X + 27, Y + 9, CLR_GREEN);
        GLn(Hps, X + 22, Y + 9, X + 27, Y + 4, CLR_GREEN);
        GDisc(Hps, X + 25, Y + 25, 3, CLR_RED);
        GDisc(Hps, X + 16, Y + 16, 3, CLR_RED);
        GDisc(Hps, X + 7, Y + 7, 3, CLR_RED);
        GLn(Hps, X + 4, Y + 4, X + 27, Y + 27, CLR_BLUE);
      End;
    IC_BASEBALL :
      Begin
        { losange de terre sur la pelouse, buts blancs, balle }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, CLR_BLACK);
        GLn(Hps, X + 16, Y + 3, X + 28, Y + 15, CLR_BROWN);
        GLn(Hps, X + 28, Y + 15, X + 16, Y + 27, CLR_BROWN);
        GLn(Hps, X + 16, Y + 27, X + 4, Y + 15, CLR_BROWN);
        GLn(Hps, X + 4, Y + 15, X + 16, Y + 3, CLR_BROWN);
        GLn(Hps, X + 16, Y + 4, X + 27, Y + 15, CLR_BROWN);
        GLn(Hps, X + 16, Y + 26, X + 5, Y + 15, CLR_BROWN);
        GBox(Hps, X + 15, Y + 2, X + 17, Y + 4, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 27, Y + 14, X + 29, Y + 16, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 15, Y + 26, X + 17, Y + 28, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 3, Y + 14, X + 5, Y + 16, CLR_WHITE, DRO_FILL);
        GDisc(Hps, X + 16, Y + 15, 2, CLR_BROWN);
        GDisc(Hps, X + 22, Y + 23, 2, CLR_WHITE);
        GLn(Hps, X + 21, Y + 23, X + 23, Y + 23, CLR_RED);
      End;
    IC_HOCKEY :
      Begin
        { glace blanche bordee de bleu, ligne rouge centrale, deux lignes
          bleues, deux batons bruns croises et la rondelle noire }
        FBox(Hps, X + 1, Y + 3, X + 30, Y + 28, CLR_WHITE, CLR_DARKBLUE);
        GLn(Hps, X + 16, Y + 4, X + 16, Y + 27, CLR_RED);
        GLn(Hps, X + 9, Y + 4, X + 9, Y + 27, CLR_BLUE);
        GLn(Hps, X + 23, Y + 4, X + 23, Y + 27, CLR_BLUE);
        GLn(Hps, X + 5, Y + 26, X + 20, Y + 8, CLR_BROWN);
        GLn(Hps, X + 6, Y + 26, X + 21, Y + 8, CLR_BROWN);
        GLn(Hps, X + 20, Y + 8, X + 25, Y + 8, CLR_BLACK);
        GLn(Hps, X + 20, Y + 7, X + 25, Y + 7, CLR_BLACK);
        GLn(Hps, X + 26, Y + 26, X + 11, Y + 8, CLR_BROWN);
        GLn(Hps, X + 25, Y + 26, X + 10, Y + 8, CLR_BROWN);
        GLn(Hps, X + 6, Y + 8, X + 11, Y + 8, CLR_BLACK);
        GLn(Hps, X + 6, Y + 7, X + 11, Y + 7, CLR_BLACK);
        GBox(Hps, X + 14, Y + 13, X + 18, Y + 15, CLR_BLACK, DRO_FILL);
      End;
    IC_SOCCER :
      Begin
        { pelouse vue de dessus : ligne mediane, rond central, but, ballon }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, CLR_BLACK);
        GBox(Hps, X + 2, Y + 9, X + 29, Y + 16, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 2, Y + 23, X + 29, Y + 29, CLR_GREEN, DRO_FILL);
        GLn(Hps, X + 2, Y + 16, X + 29, Y + 16, CLR_WHITE);
        GLn(Hps, X + 16, Y + 12, X + 19, Y + 16, CLR_WHITE);
        GLn(Hps, X + 19, Y + 16, X + 16, Y + 20, CLR_WHITE);
        GLn(Hps, X + 16, Y + 20, X + 13, Y + 16, CLR_WHITE);
        GLn(Hps, X + 13, Y + 16, X + 16, Y + 12, CLR_WHITE);
        GBox(Hps, X + 9, Y + 2, X + 22, Y + 7, CLR_WHITE, DRO_OUTLINE);
        GBox(Hps, X + 12, Y + 1, X + 19, Y + 2, CLR_PALEGRAY, DRO_FILL);
        GDisc(Hps, X + 23, Y + 23, 3, CLR_WHITE);
        GDisc(Hps, X + 23, Y + 23, 1, CLR_BLACK);
        GBox(Hps, X + 7, Y + 20, X + 9, Y + 23, CLR_RED, DRO_FILL);
        GBox(Hps, X + 7, Y + 18, X + 9, Y + 19, CLR_YELLOW, DRO_FILL);
      End;
    IC_MARSIEN :
      Begin
        { ciel de nuit, soucoupe volante, petit marsien vert et une bulle }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 25, 3, CLR_CYAN);
        GBox(Hps, X + 5, Y + 21, X + 26, Y + 23, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 9, Y + 20, X + 22, Y + 20, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 8, Y + 22, X + 9, Y + 22, CLR_RED, DRO_FILL);
        GBox(Hps, X + 15, Y + 22, X + 16, Y + 22, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 22, Y + 22, X + 23, Y + 22, CLR_RED, DRO_FILL);
        GBox(Hps, X + 4, Y + 28, X + 4, Y + 28, CLR_WHITE, DRO_FILL); GBox(Hps, X + 27, Y + 17, X + 27, Y + 17, CLR_WHITE, DRO_FILL);
        GLn(Hps, X + 8, Y + 13, X + 6, Y + 17, CLR_GREEN); GLn(Hps, X + 14, Y + 13, X + 16, Y + 17, CLR_GREEN);
        GDisc(Hps, X + 6, Y + 17, 1, CLR_YELLOW); GDisc(Hps, X + 16, Y + 17, 1, CLR_YELLOW);
        GDisc(Hps, X + 11, Y + 8, 5, CLR_GREEN);
        GBox(Hps, X + 8, Y + 8, X + 9, Y + 10, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 13, Y + 8, X + 14, Y + 10, CLR_BLACK, DRO_FILL);
        GLn(Hps, X + 10, Y + 5, X + 12, Y + 5, CLR_DARKGREEN);
        GDisc(Hps, X + 24, Y + 9, 5, CLR_CYAN);
        GDisc(Hps, X + 24, Y + 9, 4, CLR_DARKBLUE);
        GBox(Hps, X + 22, Y + 11, X + 23, Y + 12, CLR_WHITE, DRO_FILL);
      End;
    IC_ARRAYP :
      Begin
        { grille blanche couverte de fleches en serpentins }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_WHITE, CLR_DARKGRAY);
        GLn(Hps, X + 5, Y + 26, X + 15, Y + 26, CLR_BLACK); GLn(Hps, X + 15, Y + 26, X + 15, Y + 18, CLR_BLACK);
        GLn(Hps, X + 13, Y + 20, X + 15, Y + 17, CLR_BLACK); GLn(Hps, X + 17, Y + 20, X + 15, Y + 17, CLR_BLACK);
        GLn(Hps, X + 26, Y + 26, X + 26, Y + 12, CLR_BLACK); GLn(Hps, X + 26, Y + 12, X + 20, Y + 12, CLR_BLACK);
        GLn(Hps, X + 22, Y + 10, X + 19, Y + 12, CLR_BLACK); GLn(Hps, X + 22, Y + 14, X + 19, Y + 12, CLR_BLACK);
        GLn(Hps, X + 4, Y + 18, X + 4, Y + 5, CLR_BLUE); GLn(Hps, X + 4, Y + 5, X + 14, Y + 5, CLR_BLUE);
        GLn(Hps, X + 12, Y + 3, X + 15, Y + 5, CLR_BLUE); GLn(Hps, X + 12, Y + 7, X + 15, Y + 5, CLR_BLUE);
        GLn(Hps, X + 9, Y + 15, X + 20, Y + 15, CLR_RED); GLn(Hps, X + 9, Y + 15, X + 9, Y + 9, CLR_RED);
        GLn(Hps, X + 7, Y + 11, X + 9, Y + 8, CLR_RED); GLn(Hps, X + 11, Y + 11, X + 9, Y + 8, CLR_RED);
      End;
    IC_LODERUN :
      Begin
        { briques, une echelle, une pepite et le coureur }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BLACK, CLR_BLACK);
        GBox(Hps, X + 2, Y + 2, X + 29, Y + 7, CLR_DARKRED, DRO_FILL);
        GLn(Hps, X + 2, Y + 5, X + 29, Y + 5, CLR_BROWN);
        GLn(Hps, X + 9, Y + 2, X + 9, Y + 5, CLR_BROWN); GLn(Hps, X + 18, Y + 5, X + 18, Y + 7, CLR_BROWN);
        GBox(Hps, X + 13, Y + 3, X + 17, Y + 7, CLR_BLACK, DRO_FILL);
        GLn(Hps, X + 22, Y + 8, X + 22, Y + 29, CLR_YELLOW); GLn(Hps, X + 28, Y + 8, X + 28, Y + 29, CLR_YELLOW);
        GLn(Hps, X + 22, Y + 12, X + 28, Y + 12, CLR_YELLOW); GLn(Hps, X + 22, Y + 17, X + 28, Y + 17, CLR_YELLOW);
        GLn(Hps, X + 22, Y + 22, X + 28, Y + 22, CLR_YELLOW); GLn(Hps, X + 22, Y + 27, X + 28, Y + 27, CLR_YELLOW);
        GBox(Hps, X + 3, Y + 8, X + 9, Y + 10, CLR_YELLOW, DRO_FILL);
        GDisc(Hps, X + 14, Y + 24, 2, CLR_WHITE);
        GLn(Hps, X + 14, Y + 22, X + 14, Y + 15, CLR_WHITE);
        GLn(Hps, X + 14, Y + 15, X + 11, Y + 8, CLR_WHITE); GLn(Hps, X + 14, Y + 15, X + 17, Y + 9, CLR_WHITE);
        GLn(Hps, X + 14, Y + 20, X + 10, Y + 17, CLR_WHITE); GLn(Hps, X + 14, Y + 20, X + 18, Y + 18, CLR_WHITE);
      End;
    IC_KENO :
      Begin
        { billet de Keno : grille, numeros marques, une boule tiree }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, CLR_BLACK);
        FBox(Hps, X + 3, Y + 6, X + 22, Y + 28, CLR_WHITE, CLR_RED);
        GLn(Hps, X + 3, Y + 17, X + 22, Y + 17, CLR_RED);
        GLn(Hps, X + 8, Y + 6, X + 8, Y + 28, CLR_PINK);
        GLn(Hps, X + 13, Y + 6, X + 13, Y + 28, CLR_PINK);
        GLn(Hps, X + 18, Y + 6, X + 18, Y + 28, CLR_PINK);
        GLn(Hps, X + 3, Y + 11, X + 22, Y + 11, CLR_PINK);
        GLn(Hps, X + 3, Y + 23, X + 22, Y + 23, CLR_PINK);
        GBox(Hps, X + 9, Y + 24, X + 12, Y + 27, CLR_DARKBLUE, DRO_FILL);
        GBox(Hps, X + 14, Y + 18, X + 17, Y + 22, CLR_DARKBLUE, DRO_FILL);
        GBox(Hps, X + 4, Y + 12, X + 7, Y + 16, CLR_DARKBLUE, DRO_FILL);
        GBox(Hps, X + 19, Y + 7, X + 21, Y + 10, CLR_DARKBLUE, DRO_FILL);
        GDisc(Hps, X + 24, Y + 8, 6, CLR_YELLOW);
        GDisc(Hps, X + 24, Y + 8, 3, CLR_WHITE);
      End;
    IC_AVIA1942 :
      Begin
        { chasseur bimoteur au-dessus de la mer, une ile, ses tirs et un ennemi }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        GDisc(Hps, X + 6, Y + 7, 4, CLR_DARKCYAN);
        GDisc(Hps, X + 6, Y + 7, 3, CLR_DARKGREEN);
        GBox(Hps, X + 6, Y + 14, X + 26, Y + 16, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 11, Y + 6, X + 12, Y + 20, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 20, Y + 6, X + 21, Y + 20, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 15, Y + 12, X + 17, Y + 21, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 9, Y + 5, X + 23, Y + 6, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 16, Y + 18, X + 16, Y + 19, CLR_CYAN, DRO_FILL);
        GLn(Hps, X + 9, Y + 21, X + 14, Y + 21, CLR_YELLOW);
        GLn(Hps, X + 18, Y + 21, X + 23, Y + 21, CLR_YELLOW);
        GLn(Hps, X + 14, Y + 23, X + 14, Y + 25, CLR_YELLOW);
        GLn(Hps, X + 18, Y + 23, X + 18, Y + 25, CLR_YELLOW);
        GBox(Hps, X + 21, Y + 26, X + 29, Y + 27, CLR_RED, DRO_FILL);
        GBox(Hps, X + 25, Y + 23, X + 25, Y + 29, CLR_RED, DRO_FILL);
      End;
    IC_ANAGRAM :
      Begin
        { tuiles de bois : A, M, I melangees }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, CLR_BLACK);
        FBox(Hps, X + 3, Y + 17, X + 14, Y + 28, CLR_YELLOW, CLR_BROWN);
        FBox(Hps, X + 17, Y + 17, X + 28, Y + 28, CLR_YELLOW, CLR_BROWN);
        FBox(Hps, X + 10, Y + 3, X + 21, Y + 14, CLR_BLUE, CLR_DARKBLUE);
        GLn(Hps, X + 6, Y + 20, X + 8, Y + 26, CLR_BLACK);
        GLn(Hps, X + 8, Y + 26, X + 10, Y + 20, CLR_BLACK);
        GLn(Hps, X + 7, Y + 23, X + 9, Y + 23, CLR_BLACK);
        GLn(Hps, X + 20, Y + 20, X + 20, Y + 26, CLR_BLACK);
        GLn(Hps, X + 20, Y + 26, X + 22, Y + 23, CLR_BLACK);
        GLn(Hps, X + 22, Y + 23, X + 24, Y + 26, CLR_BLACK);
        GLn(Hps, X + 24, Y + 26, X + 24, Y + 20, CLR_BLACK);
        GLn(Hps, X + 15, Y + 6, X + 15, Y + 12, CLR_WHITE);
      End;
    IC_LOTO747 :
      Begin
        { boules de loto numerotees sur un billet }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        GDisc(Hps, X + 9, Y + 21, 6, CLR_YELLOW);
        GDisc(Hps, X + 22, Y + 21, 6, CLR_RED);
        GDisc(Hps, X + 15, Y + 10, 6, CLR_GREEN);
        GDisc(Hps, X + 9, Y + 21, 2, CLR_WHITE);
        GDisc(Hps, X + 22, Y + 21, 2, CLR_WHITE);
        GDisc(Hps, X + 15, Y + 10, 2, CLR_WHITE);
        GLn(Hps, X + 3, Y + 3, X + 28, Y + 3, CLR_WHITE);
      End;
    IC_PINBALL :
      Begin
        { table de flipper : cadre, bumpers, batteurs, balle }
        FBox(Hps, X + 4, Y + 1, X + 27, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        GBox(Hps, X + 5, Y + 26, X + 26, Y + 29, CLR_RED, DRO_FILL);
        GDisc(Hps, X + 11, Y + 21, 3, CLR_YELLOW);
        GDisc(Hps, X + 20, Y + 21, 3, CLR_GREEN);
        GDisc(Hps, X + 15, Y + 15, 3, CLR_RED);
        GLn(Hps, X + 6, Y + 8, X + 12, Y + 5, CLR_YELLOW);
        GLn(Hps, X + 6, Y + 9, X + 12, Y + 6, CLR_YELLOW);
        GLn(Hps, X + 25, Y + 8, X + 19, Y + 5, CLR_YELLOW);
        GLn(Hps, X + 25, Y + 9, X + 19, Y + 6, CLR_YELLOW);
        GDisc(Hps, X + 17, Y + 10, 1, CLR_WHITE);
        GLn(Hps, X + 24, Y + 2, X + 24, Y + 14, CLR_PALEGRAY);
      End;
    IC_BARBU :
      Begin
        { roi de coeur (le Barbu) : carte, couronne jaune, barbe brune }
        FBox(Hps, X + 5, Y + 1, X + 26, Y + 30, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 8, Y + 22, X + 23, Y + 25, CLR_YELLOW, DRO_FILL);
        GLn(Hps, X + 8, Y + 26, X + 8, Y + 28, CLR_YELLOW);
        GLn(Hps, X + 15, Y + 26, X + 15, Y + 28, CLR_YELLOW);
        GLn(Hps, X + 23, Y + 26, X + 23, Y + 28, CLR_YELLOW);
        GDisc(Hps, X + 15, Y + 17, 6, CLR_BLACK);
        GDisc(Hps, X + 15, Y + 17, 5, CLR_WHITE);
        GDisc(Hps, X + 13, Y + 18, 1, CLR_BLACK);
        GDisc(Hps, X + 18, Y + 18, 1, CLR_BLACK);
        GBox(Hps, X + 10, Y + 7, X + 21, Y + 14, CLR_BROWN, DRO_FILL);
        GDisc(Hps, X + 15, Y + 6, 4, CLR_BROWN);
        GLn(Hps, X + 13, Y + 14, X + 18, Y + 14, CLR_RED);
        GDisc(Hps, X + 8, Y + 4, 2, CLR_RED);
        GDisc(Hps, X + 10, Y + 4, 2, CLR_RED);
      End;
    IC_BREAKOUT :
      Begin
        { mur de briques colorees, balle, raquette }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BLACK, CLR_DARKGRAY);
        GBox(Hps, X + 3, Y + 25, X + 9, Y + 27, CLR_RED, DRO_FILL);
        GBox(Hps, X + 11, Y + 25, X + 17, Y + 27, CLR_RED, DRO_FILL);
        GBox(Hps, X + 19, Y + 25, X + 26, Y + 27, CLR_RED, DRO_FILL);
        GBox(Hps, X + 3, Y + 21, X + 9, Y + 23, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 19, Y + 21, X + 26, Y + 23, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 3, Y + 17, X + 9, Y + 19, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 11, Y + 17, X + 17, Y + 19, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 19, Y + 17, X + 26, Y + 19, CLR_CYAN, DRO_FILL);
        GDisc(Hps, X + 13, Y + 11, 2, CLR_WHITE);
        GBox(Hps, X + 8, Y + 3, X + 20, Y + 5, CLR_PALEGRAY, DRO_FILL);
      End;
    IC_BATAILLE :
      Begin
        { deux cartes face a face : as de pique et as de coeur }
        FBox(Hps, X + 1, Y + 6, X + 16, Y + 29, CLR_WHITE, CLR_BLACK);
        GDisc(Hps, X + 8, Y + 19, 3, CLR_BLACK);
        GLn(Hps, X + 8, Y + 13, X + 8, Y + 19, CLR_BLACK);
        FBox(Hps, X + 14, Y + 1, X + 29, Y + 24, CLR_WHITE, CLR_BLACK);
        GDisc(Hps, X + 20, Y + 14, 3, CLR_RED);
        GDisc(Hps, X + 24, Y + 14, 3, CLR_RED);
        GLn(Hps, X + 18, Y + 12, X + 22, Y + 8, CLR_RED);
        GLn(Hps, X + 26, Y + 12, X + 22, Y + 8, CLR_RED);
        GLn(Hps, X + 19, Y + 12, X + 22, Y + 9, CLR_RED);
        GLn(Hps, X + 25, Y + 12, X + 22, Y + 9, CLR_RED);
      End;
    IC_FREECELL :
      Begin
        { tapis vert, cellule libre vide en haut, deux cartes en eventail }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, CLR_BLACK);
        GBox(Hps, X + 3, Y + 23, X + 11, Y + 29, CLR_GREEN, DRO_OUTLINE);
        GBox(Hps, X + 20, Y + 23, X + 28, Y + 29, CLR_GREEN, DRO_OUTLINE);
        FBox(Hps, X + 5, Y + 3, X + 17, Y + 20, CLR_WHITE, CLR_BLACK);
        GDisc(Hps, X + 9, Y + 15, 2, CLR_RED);
        GDisc(Hps, X + 12, Y + 15, 2, CLR_RED);
        GLn(Hps, X + 8, Y + 14, X + 10, Y + 10, CLR_RED);
        GLn(Hps, X + 13, Y + 14, X + 11, Y + 10, CLR_RED);
        FBox(Hps, X + 14, Y + 2, X + 26, Y + 19, CLR_WHITE, CLR_BLACK);
        GDisc(Hps, X + 20, Y + 11, 3, CLR_BLACK);
        GLn(Hps, X + 20, Y + 5, X + 20, Y + 9, CLR_BLACK);
      End;
    IC_MISSILE :
      Begin
        { ciel de nuit, trainee rouge, boule de feu, villes }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        GLn(Hps, X + 4, Y + 29, X + 14, Y + 14, CLR_RED);
        GLn(Hps, X + 26, Y + 29, X + 22, Y + 20, CLR_RED);
        GLn(Hps, X + 15, Y + 6, X + 20, Y + 18, CLR_CYAN);
        GDisc(Hps, X + 20, Y + 19, 4, CLR_YELLOW);
        GDisc(Hps, X + 20, Y + 19, 2, CLR_WHITE);
        GBox(Hps, X + 2, Y + 2, X + 29, Y + 4, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 3, Y + 5, X + 6, Y + 9, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 7, Y + 5, X + 9, Y + 11, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 23, Y + 5, X + 26, Y + 10, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 13, Y + 5, X + 18, Y + 7, CLR_PALEGRAY, DRO_FILL);
      End;
    IC_L25 :
      Begin
        { echiquier de 5 x 5, chemin du cavalier }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BROWN, CLR_BLACK);
        For K := 0 To 24 Do
          If (K Mod 5 + K Div 5) Mod 2 = 0 Then
            GBox(Hps, X + 3 + (K Mod 5) * 5, Y + 3 + (K Div 5) * 5, X + 7 + (K Mod 5) * 5, Y + 7 + (K Div 5) * 5,
                 CLR_WHITE, DRO_FILL)
          Else
            GBox(Hps, X + 3 + (K Mod 5) * 5, Y + 3 + (K Div 5) * 5, X + 7 + (K Mod 5) * 5, Y + 7 + (K Div 5) * 5,
                 CLR_DARKGREEN, DRO_FILL);
        GLn(Hps, X + 5, Y + 25, X + 10, Y + 15, CLR_RED);
        GLn(Hps, X + 10, Y + 15, X + 20, Y + 10, CLR_RED);
        GLn(Hps, X + 20, Y + 10, X + 25, Y + 20, CLR_RED);
        GDisc(Hps, X + 25, Y + 20, 2, CLR_BLACK);
      End;
    IC_INVADERS :
      Begin
        { ciel noir, envahisseur vert, tir, canon blanc sur le sol }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BLACK, CLR_DARKGRAY);
        GBox(Hps, X + 9, Y + 19, X + 22, Y + 25, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 12, Y + 26, X + 19, Y + 27, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 6, Y + 21, X + 8, Y + 24, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 23, Y + 21, X + 25, Y + 24, CLR_GREEN, DRO_FILL);
        GLn(Hps, X + 10, Y + 18, X + 8, Y + 15, CLR_GREEN);
        GLn(Hps, X + 21, Y + 18, X + 23, Y + 15, CLR_GREEN);
        GBox(Hps, X + 12, Y + 22, X + 13, Y + 23, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 18, Y + 22, X + 19, Y + 23, CLR_BLACK, DRO_FILL);
        GLn(Hps, X + 15, Y + 9, X + 15, Y + 13, CLR_YELLOW);
        GBox(Hps, X + 10, Y + 4, X + 20, Y + 6, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 14, Y + 6, X + 16, Y + 8, CLR_WHITE, DRO_FILL);
        GLn(Hps, X + 2, Y + 2, X + 29, Y + 2, CLR_GREEN);
        GBox(Hps, X + 4, Y + 28, X + 4, Y + 28, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 27, Y + 14, X + 27, Y + 14, CLR_WHITE, DRO_FILL);
      End;
    IC_EXCAVAT :
      Begin
        { terre, galerie, excavatrice jaune a foret, pierre verte }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BROWN, CLR_BLACK);
        FBox(Hps, X + 2, Y + 26, X + 29, Y + 29, CLR_GREEN, CLR_GREEN);
        GBox(Hps, X + 2, Y + 8, X + 29, Y + 20, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 4, Y + 9, X + 17, Y + 11, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 4, Y + 12, X + 17, Y + 16, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 5, Y + 17, X + 9, Y + 19, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 6, Y + 17, X + 8, Y + 18, CLR_CYAN, DRO_FILL);
        GLn(Hps, X + 18, Y + 11, X + 18, Y + 17, CLR_PALEGRAY);
        GLn(Hps, X + 19, Y + 12, X + 19, Y + 16, CLR_PALEGRAY);
        GLn(Hps, X + 20, Y + 12, X + 20, Y + 16, CLR_PALEGRAY);
        GLn(Hps, X + 21, Y + 13, X + 21, Y + 15, CLR_PALEGRAY);
        GLn(Hps, X + 22, Y + 14, X + 22, Y + 14, CLR_PALEGRAY);
        GDisc(Hps, X + 25, Y + 4, 2, CLR_GREEN);
        GBox(Hps, X + 6, Y + 2, X + 10, Y + 5, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 7, Y + 3, X + 9, Y + 3, CLR_BROWN, DRO_FILL);
      End;
    IC_CENTIPED :
      Begin
        { terre de nuit, champignon, mille-pattes et canon }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BLACK, CLR_DARKGRAY);
        GDisc(Hps, X + 8, Y + 22, 3, CLR_GREEN);
        GDisc(Hps, X + 14, Y + 22, 3, CLR_GREEN);
        GDisc(Hps, X + 20, Y + 22, 3, CLR_GREEN);
        GDisc(Hps, X + 26, Y + 22, 3, CLR_YELLOW);
        GLn(Hps, X + 25, Y + 25, X + 24, Y + 28, CLR_RED);
        GLn(Hps, X + 27, Y + 25, X + 28, Y + 28, CLR_RED);
        GDisc(Hps, X + 9, Y + 12, 4, CLR_RED);
        GBox(Hps, X + 5, Y + 8, X + 13, Y + 11, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 8, Y + 6, X + 10, Y + 10, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 21, Y + 3, X + 25, Y + 6, CLR_BLUE, DRO_FILL);
        GLn(Hps, X + 23, Y + 6, X + 23, Y + 12, CLR_PALEGRAY);
        GLn(Hps, X + 23, Y + 14, X + 23, Y + 16, CLR_YELLOW);
      End;
    IC_POWER4 :
      Begin
        { grille bleue, jetons rouges et jaunes }
        FBox(Hps, X + 2, Y + 3, X + 29, Y + 28, CLR_BLUE, CLR_DARKBLUE);
        GDisc(Hps, X + 8, Y + 9, 3, CLR_RED);
        GDisc(Hps, X + 16, Y + 9, 3, CLR_YELLOW);
        GDisc(Hps, X + 24, Y + 9, 3, CLR_RED);
        GDisc(Hps, X + 8, Y + 16, 3, CLR_WHITE);
        GDisc(Hps, X + 16, Y + 16, 3, CLR_RED);
        GDisc(Hps, X + 24, Y + 16, 3, CLR_YELLOW);
        GDisc(Hps, X + 8, Y + 23, 3, CLR_WHITE);
        GDisc(Hps, X + 16, Y + 23, 3, CLR_WHITE);
        GDisc(Hps, X + 24, Y + 23, 3, CLR_RED);
      End;
    IC_YAHTZEE :
      Begin
        { deux des }
        FBox(Hps, X + 2, Y + 12, X + 17, Y + 27, CLR_WHITE, CLR_BLACK);
        GDisc(Hps, X + 6, Y + 23, 1, CLR_BLACK);
        GDisc(Hps, X + 10, Y + 19, 1, CLR_BLACK);
        GDisc(Hps, X + 14, Y + 16, 1, CLR_BLACK);
        FBox(Hps, X + 13, Y + 2, X + 28, Y + 17, CLR_RED, CLR_BLACK);
        GDisc(Hps, X + 17, Y + 13, 1, CLR_WHITE);
        GDisc(Hps, X + 24, Y + 13, 1, CLR_WHITE);
        GDisc(Hps, X + 17, Y + 6, 1, CLR_WHITE);
        GDisc(Hps, X + 24, Y + 6, 1, CLR_WHITE);
        GDisc(Hps, X + 20, Y + 9, 1, CLR_WHITE);
      End;
    IC_BACKGAM :
      Begin
        { plateau en bois, fleches, un pion blanc et un noir }
        FBox(Hps, X + 1, Y + 2, X + 30, Y + 29, CLR_BROWN, CLR_BLACK);
        GBox(Hps, X + 3, Y + 4, X + 28, Y + 27, CLR_DARKGREEN, DRO_FILL);
        GBox(Hps, X + 15, Y + 4, X + 16, Y + 27, CLR_BROWN, DRO_FILL);
        GPoint(Hps, X + 6, Y + 4, 1, CLR_DARKRED);
        GPoint(Hps, X + 12, Y + 4, 1, CLR_PALEGRAY);
        GPoint(Hps, X + 19, Y + 4, 1, CLR_DARKRED);
        GPoint(Hps, X + 25, Y + 4, 1, CLR_PALEGRAY);
        GPoint(Hps, X + 6, Y + 27, -1, CLR_PALEGRAY);
        GPoint(Hps, X + 12, Y + 27, -1, CLR_DARKRED);
        GPoint(Hps, X + 19, Y + 27, -1, CLR_PALEGRAY);
        GPoint(Hps, X + 25, Y + 27, -1, CLR_DARKRED);
        GDisc(Hps, X + 6, Y + 8, 3, CLR_BLACK);
        GDisc(Hps, X + 6, Y + 8, 2, CLR_WHITE);
        GDisc(Hps, X + 25, Y + 23, 3, CLR_BLACK);
        GDisc(Hps, X + 25, Y + 23, 2, CLR_DARKGRAY);
      End;
    IC_NOTATOR :
      Begin
        { portee de cinq lignes et deux croches liees }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 3, Y + 8, X + 28, Y + 8, CLR_DARKGRAY);
        GLn(Hps, X + 3, Y + 12, X + 28, Y + 12, CLR_DARKGRAY);
        GLn(Hps, X + 3, Y + 16, X + 28, Y + 16, CLR_DARKGRAY);
        GLn(Hps, X + 3, Y + 20, X + 28, Y + 20, CLR_DARKGRAY);
        GLn(Hps, X + 3, Y + 24, X + 28, Y + 24, CLR_DARKGRAY);
        GBox(Hps, X + 6, Y + 9, X + 11, Y + 13, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 18, Y + 13, X + 23, Y + 17, CLR_BLACK, DRO_FILL);
        GLn(Hps, X + 11, Y + 11, X + 11, Y + 27, CLR_BLACK);
        GLn(Hps, X + 23, Y + 15, X + 23, Y + 27, CLR_BLACK);
        GBox(Hps, X + 11, Y + 25, X + 23, Y + 27, CLR_DARKBLUE, DRO_FILL);
      End;
    IC_SUDOKU :
      Begin
        { grille de 3 x 3 carres et quelques chiffres }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 11, Y + 2, X + 11, Y + 29, CLR_BLACK);
        GLn(Hps, X + 20, Y + 2, X + 20, Y + 29, CLR_BLACK);
        GLn(Hps, X + 2, Y + 11, X + 29, Y + 11, CLR_BLACK);
        GLn(Hps, X + 2, Y + 20, X + 29, Y + 20, CLR_BLACK);
        GBox(Hps, X + 12, Y + 12, X + 19, Y + 19, CLR_YELLOW, DRO_FILL);
        GText(Hps, X + 3, Y + 20, '5', CLR_BLACK, CLR_WHITE);
        GText(Hps, X + 21, Y + 3, '3', CLR_DARKBLUE, CLR_WHITE);
      End;
    IC_TILES :
      Begin
        { tuiles empilees }
        FBox(Hps, X + 2, Y + 2, X + 17, Y + 21, CLR_DARKGRAY, CLR_BLACK);
        FBox(Hps, X + 5, Y + 5, X + 20, Y + 24, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X + 11, Y + 8, X + 26, Y + 27, CLR_DARKGRAY, CLR_BLACK);
        FBox(Hps, X + 14, Y + 11, X + 29, Y + 30, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 19, Y + 16, X + 24, Y + 25, CLR_RED, DRO_OUTLINE);
        GLn(Hps, X + 21, Y + 13, X + 21, Y + 28, CLR_RED);
        GBox(Hps, X + 9, Y + 12, X + 12, Y + 15, CLR_DARKGREEN, DRO_FILL);
      End;
    IC_HARDWARE :
      Begin
        { carte d'extension : circuit et connecteur }
        FBox(Hps, X + 2, Y + 8, X + 29, Y + 25, CLR_DARKGREEN, CLR_BLACK);
        FBox(Hps, X + 8, Y + 12, X + 18, Y + 21, CLR_BLACK, CLR_BLACK);
        GBox(Hps, X + 21, Y + 18, X + 26, Y + 21, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 21, Y + 12, X + 26, Y + 15, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 5, Y + 4, X + 27, Y + 7, CLR_YELLOW, DRO_FILL);
      End;
    IC_AUDIO :
      Begin
        { haut-parleur et ondes sonores }
        FBox(Hps, X + 3, Y + 11, X + 9, Y + 21, CLR_DARKGRAY, CLR_BLACK);
        GLn(Hps, X + 9, Y + 11, X + 16, Y + 4, CLR_BLACK);
        GLn(Hps, X + 9, Y + 21, X + 16, Y + 28, CLR_BLACK);
        GLn(Hps, X + 16, Y + 4, X + 16, Y + 28, CLR_BLACK);
        GLn(Hps, X + 20, Y + 12, X + 20, Y + 20, CLR_BLUE);
        GLn(Hps, X + 24, Y + 9, X + 24, Y + 23, CLR_BLUE);
        GLn(Hps, X + 28, Y + 6, X + 28, Y + 26, CLR_BLUE);
      End;
    IC_MP3PLAY :
      Begin
        { disque compact argente et double croche bleue }
        For K := -11 To 11 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 132 Do Inc(R);
          GLn(Hps, X + 13 - R, Y + 16 + K, X + 13 + R, Y + 16 + K, CLR_PALEGRAY);
          GLn(Hps, X + 13 - R, Y + 16 + K, X + 13 - R, Y + 16 + K, CLR_DARKGRAY);
          GLn(Hps, X + 13 + R, Y + 16 + K, X + 13 + R, Y + 16 + K, CLR_DARKGRAY);
        End;
        GLn(Hps, X + 6, Y + 21, X + 10, Y + 25, CLR_WHITE);
        GLn(Hps, X + 5, Y + 18, X + 8, Y + 22, CLR_WHITE);
        GBox(Hps, X + 11, Y + 14, X + 15, Y + 18, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 12, Y + 15, X + 14, Y + 17, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 17, Y + 2, X + 21, Y + 5, CLR_DARKBLUE, DRO_FILL);
        GBox(Hps, X + 25, Y + 4, X + 29, Y + 7, CLR_DARKBLUE, DRO_FILL);
        GLn(Hps, X + 21, Y + 4, X + 21, Y + 18, CLR_DARKBLUE);
        GLn(Hps, X + 29, Y + 6, X + 29, Y + 20, CLR_DARKBLUE);
        GLn(Hps, X + 21, Y + 18, X + 29, Y + 20, CLR_DARKBLUE);
        GLn(Hps, X + 21, Y + 17, X + 29, Y + 19, CLR_DARKBLUE);
        GLn(Hps, X + 21, Y + 15, X + 29, Y + 17, CLR_DARKBLUE);
      End;
    IC_ASTRO :
      Begin
        { Astromancie : roue du zodiaque (ciel nocturne, anneau dore a
          douze secteurs, soleil au centre) }
        For K := -13 To 13 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 169 Do Inc(R);
          GLn(Hps, X + 15 - R, Y + 15 + K, X + 15 + R, Y + 15 + K, CLR_DARKBLUE);
          GLn(Hps, X + 15 - R, Y + 15 + K, X + 15 - R, Y + 15 + K, CLR_YELLOW);
          GLn(Hps, X + 15 + R, Y + 15 + K, X + 15 + R, Y + 15 + K, CLR_YELLOW);
        End;
        For K := -9 To 9 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 81 Do Inc(R);
          GLn(Hps, X + 15 - R, Y + 15 + K, X + 15 - R, Y + 15 + K, CLR_YELLOW);
          GLn(Hps, X + 15 + R, Y + 15 + K, X + 15 + R, Y + 15 + K, CLR_YELLOW);
        End;
        GLn(Hps, X + 15, Y + 24, X + 15, Y + 28, CLR_YELLOW);
        GLn(Hps, X + 15, Y + 2, X + 15, Y + 6, CLR_YELLOW);
        GLn(Hps, X + 2, Y + 15, X + 6, Y + 15, CLR_YELLOW);
        GLn(Hps, X + 24, Y + 15, X + 28, Y + 15, CLR_YELLOW);
        GLn(Hps, X + 21, Y + 21, X + 24, Y + 24, CLR_YELLOW);
        GLn(Hps, X + 6, Y + 6, X + 9, Y + 9, CLR_YELLOW);
        GLn(Hps, X + 6, Y + 24, X + 9, Y + 21, CLR_YELLOW);
        GLn(Hps, X + 21, Y + 9, X + 24, Y + 6, CLR_YELLOW);
        GBox(Hps, X + 13, Y + 13, X + 17, Y + 17, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 14, Y + 12, X + 16, Y + 18, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 12, Y + 14, X + 18, Y + 16, CLR_YELLOW, DRO_FILL);
        GLn(Hps, X + 10, Y + 19, X + 10, Y + 19, CLR_WHITE);
        GLn(Hps, X + 20, Y + 11, X + 20, Y + 11, CLR_WHITE);
        GLn(Hps, X + 19, Y + 20, X + 19, Y + 20, CLR_WHITE);
      End;
    IC_TELESCOPE :
      Begin
        { Astronomie : lunette sur trepied sous un ciel etoile }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_DARKBLUE, CLR_BLACK);
        GLn(Hps, X + 6, Y + 25, X + 6, Y + 25, CLR_WHITE);
        GLn(Hps, X + 11, Y + 27, X + 11, Y + 27, CLR_WHITE);
        GLn(Hps, X + 26, Y + 26, X + 26, Y + 26, CLR_WHITE);
        GLn(Hps, X + 5, Y + 17, X + 5, Y + 17, CLR_WHITE);
        GLn(Hps, X + 21, Y + 27, X + 23, Y + 27, CLR_YELLOW);
        GLn(Hps, X + 22, Y + 26, X + 22, Y + 28, CLR_YELLOW);
        For K := 0 To 2 Do
          GLn(Hps, X + 7, Y + 11 + K, X + 24, Y + 20 + K, CLR_PALEGRAY);
        GLn(Hps, X + 7, Y + 14, X + 24, Y + 23, CLR_WHITE);
        GBox(Hps, X + 22, Y + 19, X + 26, Y + 24, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 5, Y + 10, X + 8, Y + 13, CLR_DARKGRAY, DRO_FILL);
        GLn(Hps, X + 15, Y + 15, X + 9, Y + 3, CLR_BROWN);
        GLn(Hps, X + 15, Y + 15, X + 15, Y + 3, CLR_BROWN);
        GLn(Hps, X + 15, Y + 15, X + 21, Y + 3, CLR_BROWN);
      End;
    IC_PLANETSIM :
      Begin
        { Simulateur de planete : planete (oceans, continents) et anneau }
        For K := -13 To 13 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) * 169 <= 16 * (169 - K * K) Do Inc(R);
          GLn(Hps, X + 15 + K, Y + 15 + R + K Div 4, X + 15 + K, Y + 16 + R + K Div 4, CLR_YELLOW);
        End;
        For K := -9 To 9 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 81 Do Inc(R);
          GLn(Hps, X + 15 - R, Y + 15 + K, X + 15 + R, Y + 15 + K, CLR_BLUE);
        End;
        GBox(Hps, X + 10, Y + 16, X + 14, Y + 21, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 16, Y + 9, X + 20, Y + 13, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 18, Y + 18, X + 20, Y + 20, CLR_GREEN, DRO_FILL);
        GLn(Hps, X + 12, Y + 23, X + 16, Y + 23, CLR_WHITE);
        For K := -13 To 13 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) * 169 <= 16 * (169 - K * K) Do Inc(R);
          GLn(Hps, X + 15 + K, Y + 14 - R + K Div 4, X + 15 + K, Y + 15 - R + K Div 4, CLR_BROWN);
          GLn(Hps, X + 15 + K, Y + 16 - R + K Div 4, X + 15 + K, Y + 16 - R + K Div 4, CLR_YELLOW);
        End;
      End;
    IC_HEART :
      Begin
        { Anatomie 3D du systeme circulatoire : coeur, aorte et veine cave }
        GBox(Hps, X + 16, Y + 20, X + 18, Y + 29, CLR_RED, DRO_FILL);
        GLn(Hps, X + 18, Y + 28, X + 24, Y + 28, CLR_RED);
        GLn(Hps, X + 18, Y + 27, X + 24, Y + 27, CLR_RED);
        GLn(Hps, X + 24, Y + 27, X + 24, Y + 22, CLR_RED);
        GBox(Hps, X + 11, Y + 20, X + 13, Y + 29, CLR_BLUE, DRO_FILL);
        For K := -6 To 6 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 36 Do Inc(R);
          GLn(Hps, X + 11 - R, Y + 17 + K, X + 11 + R, Y + 17 + K, CLR_RED);
          GLn(Hps, X + 19 - R, Y + 17 + K, X + 19 + R, Y + 17 + K, CLR_RED);
        End;
        For K := 3 To 17 Do
        Begin
          R := ((K - 3) * 11) Div 14;
          GLn(Hps, X + 15 - R, Y + K, X + 15 + R, Y + K, CLR_RED);
        End;
        GLn(Hps, X + 9, Y + 19, X + 10, Y + 20, CLR_PINK);
        GLn(Hps, X + 15, Y + 6, X + 15, Y + 15, CLR_DARKRED);
      End;
    IC_ELEMENTS :
      Begin
        { Table des elements : tableau periodique en couleurs }
        For K := 0 To 8 Do
          For R := 0 To 4 Do
            If (R >= 3) Or ((R >= 1) And ((K <= 1) Or (K >= 4))) Or (K = 0) Or (K = 8) Then
            Begin
              If K = 0 Then C := CLR_RED
              Else If K = 1 Then C := CLR_BROWN
              Else If K <= 3 Then C := CLR_PINK
              Else If K <= 5 Then C := CLR_GREEN
              Else If K = 6 Then C := CLR_YELLOW
              Else If K = 7 Then C := CLR_DARKGREEN
              Else C := CLR_CYAN;
              GBox(Hps, X + 2 + K * 3, Y + 26 - R * 4, X + 3 + K * 3, Y + 28 - R * 4, C, DRO_FILL);
            End;
        For K := 2 To 8 Do
        Begin
          GBox(Hps, X + 2 + K * 3, Y + 4, X + 3 + K * 3, Y + 6, CLR_DARKPINK, DRO_FILL);
          GBox(Hps, X + 2 + K * 3, Y + 1, X + 3 + K * 3, Y + 3, CLR_BLUE, DRO_FILL);
        End;
      End;
    IC_CHEMDRAW :
      Begin
        { Dessin de chimie : noyau benzenique sur une page }
        FBox(Hps, X + 4, Y + 1, X + 27, Y + 29, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 15, Y + 22, X + 21, Y + 18, CLR_BLACK);
        GLn(Hps, X + 21, Y + 18, X + 21, Y + 10, CLR_BLACK);
        GLn(Hps, X + 21, Y + 10, X + 15, Y + 6, CLR_BLACK);
        GLn(Hps, X + 15, Y + 6, X + 9, Y + 10, CLR_BLACK);
        GLn(Hps, X + 9, Y + 10, X + 9, Y + 18, CLR_BLACK);
        GLn(Hps, X + 9, Y + 18, X + 15, Y + 22, CLR_BLACK);
        GLn(Hps, X + 15, Y + 19, X + 18, Y + 17, CLR_DARKBLUE);
        GLn(Hps, X + 18, Y + 12, X + 15, Y + 9, CLR_DARKBLUE);
        GLn(Hps, X + 12, Y + 12, X + 12, Y + 16, CLR_DARKBLUE);
        GLn(Hps, X + 15, Y + 22, X + 15, Y + 26, CLR_BLACK);
        GBox(Hps, X + 14, Y + 26, X + 17, Y + 28, CLR_RED, DRO_FILL);
      End;
    IC_MATH :
      Begin
        { Math : page de carnet blanche avec une courbe sinus rouge sur des
          axes, bandeau bleu avec le signe integrale et une cellule In }
        FBox(Hps, X + 2, Y + 1, X + 29, Y + 30, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 25, X + 29, Y + 30, CLR_DARKBLUE, DRO_FILL);
        GLn(Hps, X + 5, Y + 12, X + 27, Y + 12, CLR_DARKGRAY);
        GLn(Hps, X + 6, Y + 4, X + 6, Y + 22, CLR_DARKGRAY);
        For K := 0 To 19 Do
        Begin
          Case K Mod 10 Of
            0 : R := 0; 1 : R := 3; 2 : R := 5; 3 : R := 6; 4 : R := 5;
            5 : R := 0; 6 : R := -3; 7 : R := -5; 8 : R := -6;
          Else R := -5;
          End;
          If K >= 10 Then R := -R;
          If K < 19 Then
          Begin
            Case (K + 1) Mod 10 Of
              0 : C := 0; 1 : C := 3; 2 : C := 5; 3 : C := 6; 4 : C := 5;
              5 : C := 0; 6 : C := -3; 7 : C := -5; 8 : C := -6;
            Else C := -5;
            End;
            If K + 1 >= 10 Then C := -C;
            GLn(Hps, X + 7 + K, Y + 12 + R, X + 8 + K, Y + 12 + C, CLR_RED);
          End;
        End;
        { signe integrale blanc dans le bandeau }
        GLn(Hps, X + 6, Y + 26, X + 7, Y + 26, CLR_WHITE);
        GLn(Hps, X + 7, Y + 26, X + 8, Y + 29, CLR_WHITE);
        GLn(Hps, X + 8, Y + 29, X + 9, Y + 29, CLR_WHITE);
        GLn(Hps, X + 12, Y + 27, X + 16, Y + 27, CLR_YELLOW);
        GLn(Hps, X + 18, Y + 27, X + 26, Y + 27, CLR_YELLOW);
      End;
    IC_HISTORY :
      Begin
        { Histoire : livre ouvert (pages couleur parchemin) devant un
          sablier, le temps qui passe }
        GBox(Hps, X + 20, Y + 27, X + 29, Y + 29, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 20, Y + 13, X + 29, Y + 15, CLR_BROWN, DRO_FILL);
        For K := 0 To 5 Do
        Begin
          GLn(Hps, X + 21 + K Div 2, Y + 26 - K, X + 28 - K Div 2, Y + 26 - K, CLR_YELLOW);
          GLn(Hps, X + 24, Y + 21, X + 25, Y + 21, CLR_YELLOW);
        End;
        For K := 0 To 4 Do
          GLn(Hps, X + 22 + K Div 2, Y + 16 + K, X + 27 - K Div 2, Y + 16 + K, CLR_YELLOW);
        GLn(Hps, X + 21, Y + 26, X + 24, Y + 21, CLR_DARKGRAY);
        GLn(Hps, X + 28, Y + 26, X + 25, Y + 21, CLR_DARKGRAY);
        GLn(Hps, X + 24, Y + 21, X + 21, Y + 16, CLR_DARKGRAY);
        GLn(Hps, X + 25, Y + 21, X + 28, Y + 16, CLR_DARKGRAY);
        { livre ouvert : deux pages et la tranche }
        FBox(Hps, X + 1, Y + 2, X + 15, Y + 18, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 15, Y + 2, X + 29, Y + 18, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 2, Y + 3, X + 14, Y + 17, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 16, Y + 3, X + 28, Y + 17, CLR_WHITE, DRO_FILL);
        GLn(Hps, X + 15, Y + 1, X + 15, Y + 18, CLR_BROWN);
        For K := 0 To 3 Do
        Begin
          GLn(Hps, X + 4, Y + 14 - K * 3, X + 13, Y + 14 - K * 3, CLR_DARKGRAY);
          GLn(Hps, X + 17, Y + 14 - K * 3, X + 26, Y + 14 - K * 3, CLR_DARKGRAY);
        End;
        GLn(Hps, X + 4, Y + 14, X + 8, Y + 14, CLR_RED);
      End;
    IC_NOTEPAD :
      Begin
        { Bloc-notes : bloc de papier ligne a reliure en spirale }
        FBox(Hps, X + 5, Y + 1, X + 26, Y + 27, CLR_WHITE, CLR_BLACK);
        For K := 0 To 5 Do GLn(Hps, X + 8, Y + 22 - K * 4, X + 23, Y + 22 - K * 4, CLR_BLUE);
        GLn(Hps, X + 10, Y + 2, X + 10, Y + 26, CLR_RED);
        For K := 0 To 4 Do
        Begin
          GBox(Hps, X + 7 + K * 4, Y + 26, X + 8 + K * 4, Y + 30, CLR_DARKGRAY, DRO_FILL);
        End;
        GLn(Hps, X + 12, Y + 18, X + 20, Y + 18, CLR_BLACK);
        GLn(Hps, X + 12, Y + 14, X + 22, Y + 14, CLR_BLACK);
        GLn(Hps, X + 12, Y + 10, X + 18, Y + 10, CLR_BLACK);
      End;
    IC_CRM :
      Begin
        { Maximilien CRM : fiche de contact (personne) sur un fichier rotatif }
        GBox(Hps, X + 13, Y + 2, X + 18, Y + 5, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 6, Y + 2, X + 25, Y + 3, CLR_DARKGRAY, DRO_FILL);
        FBox(Hps, X + 2, Y + 6, X + 29, Y + 27, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 3, Y + 23, X + 28, Y + 26, CLR_DARKBLUE, DRO_FILL);
        GLn(Hps, X + 9, Y + 27, X + 9, Y + 29, CLR_BLACK);
        GLn(Hps, X + 22, Y + 27, X + 22, Y + 29, CLR_BLACK);
        For K := -3 To 3 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 9 Do Inc(R);
          GLn(Hps, X + 9 - R, Y + 17 + K, X + 9 + R, Y + 17 + K, CLR_BROWN);
        End;
        For K := 0 To 4 Do
          GLn(Hps, X + 9 - 2 - K Div 2 - 1, Y + 9 + K, X + 9 + 2 + K Div 2 + 1, Y + 9 + K, CLR_BLUE);
        GLn(Hps, X + 16, Y + 19, X + 26, Y + 19, CLR_BLACK);
        GLn(Hps, X + 16, Y + 15, X + 26, Y + 15, CLR_DARKGRAY);
        GLn(Hps, X + 16, Y + 11, X + 23, Y + 11, CLR_DARKGRAY);
      End;
    IC_ACCOUNT :
      Begin
        { Sample Accounting : grand livre (colonnes) et piece de monnaie }
        FBox(Hps, X + 2, Y + 3, X + 25, Y + 29, CLR_DARKGREEN, CLR_BLACK);
        FBox(Hps, X + 5, Y + 5, X + 27, Y + 27, CLR_WHITE, CLR_BLACK);
        For K := 0 To 4 Do GLn(Hps, X + 6, Y + 22 - K * 4, X + 26, Y + 22 - K * 4, CLR_CYAN);
        GLn(Hps, X + 12, Y + 6, X + 12, Y + 26, CLR_RED);
        GLn(Hps, X + 20, Y + 6, X + 20, Y + 26, CLR_RED);
        For K := -6 To 6 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 36 Do Inc(R);
          GLn(Hps, X + 23 - R, Y + 8 + K, X + 23 + R, Y + 8 + K, CLR_YELLOW);
        End;
        GLn(Hps, X + 23, Y + 4, X + 23, Y + 12, CLR_BROWN);
        GLn(Hps, X + 21, Y + 10, X + 25, Y + 10, CLR_BROWN);
        GLn(Hps, X + 21, Y + 8, X + 25, Y + 8, CLR_BROWN);
        GLn(Hps, X + 21, Y + 6, X + 25, Y + 6, CLR_BROWN);
      End;
    IC_CORELDRW :
      Begin
        { CorailDRAW : branche de corail rose sur la mer, une poignee de
          courbe de Bezier (noeud et sa tangente) }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 2, X + 29, Y + 5, CLR_BROWN, DRO_FILL);
        GLn(Hps, X + 14, Y + 5, X + 14, Y + 14, CLR_RED); GLn(Hps, X + 15, Y + 5, X + 15, Y + 14, CLR_RED);
        GLn(Hps, X + 14, Y + 14, X + 8, Y + 22, CLR_PINK); GLn(Hps, X + 15, Y + 14, X + 21, Y + 23, CLR_PINK);
        GLn(Hps, X + 14, Y + 11, X + 6, Y + 15, CLR_PINK); GLn(Hps, X + 15, Y + 12, X + 24, Y + 15, CLR_PINK);
        GLn(Hps, X + 8, Y + 22, X + 6, Y + 26, CLR_PINK); GLn(Hps, X + 8, Y + 22, X + 11, Y + 27, CLR_PINK);
        GLn(Hps, X + 21, Y + 23, X + 19, Y + 28, CLR_PINK); GLn(Hps, X + 21, Y + 23, X + 25, Y + 27, CLR_PINK);
        GLn(Hps, X + 14, Y + 14, X + 15, Y + 24, CLR_RED);
        GBox(Hps, X + 4, Y + 27, X + 5, Y + 28, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 26, Y + 20, X + 27, Y + 21, CLR_WHITE, DRO_FILL);
        { tangente et noeud de Bezier }
        GLn(Hps, X + 3, Y + 9, X + 27, Y + 9, CLR_YELLOW);
        GBox(Hps, X + 13, Y + 8, X + 16, Y + 10, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 2, Y + 8, X + 4, Y + 10, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 26, Y + 8, X + 28, Y + 10, CLR_YELLOW, DRO_FILL);
      End;
    IC_PSP :
      Begin
        { PhotoEditor : photo (ciel, soleil, montagne verte) dans un cadre
          blanc, pinceau pose en travers }
        FBox(Hps, X + 2, Y + 4, X + 27, Y + 27, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 4, Y + 6, X + 25, Y + 25, CLR_CYAN, DRO_FILL);
        GBox(Hps, X + 4, Y + 6, X + 25, Y + 11, CLR_DARKGREEN, DRO_FILL);
        GLn(Hps, X + 4, Y + 11, X + 11, Y + 19, CLR_DARKGREEN); GLn(Hps, X + 11, Y + 19, X + 17, Y + 12, CLR_DARKGREEN);
        GLn(Hps, X + 5, Y + 11, X + 11, Y + 18, CLR_DARKGREEN); GLn(Hps, X + 11, Y + 18, X + 16, Y + 12, CLR_DARKGREEN);
        GLn(Hps, X + 6, Y + 11, X + 11, Y + 17, CLR_DARKGREEN); GLn(Hps, X + 11, Y + 17, X + 15, Y + 12, CLR_DARKGREEN);
        GBox(Hps, X + 19, Y + 19, X + 22, Y + 22, CLR_YELLOW, DRO_FILL);
        { pinceau : manche brun, virole grise, pointe rouge }
        GLn(Hps, X + 30, Y + 30, X + 20, Y + 20, CLR_BROWN); GLn(Hps, X + 29, Y + 30, X + 19, Y + 20, CLR_BROWN);
        GLn(Hps, X + 19, Y + 19, X + 17, Y + 17, CLR_PALEGRAY); GLn(Hps, X + 20, Y + 19, X + 18, Y + 17, CLR_PALEGRAY);
        GLn(Hps, X + 16, Y + 16, X + 13, Y + 13, CLR_RED); GLn(Hps, X + 17, Y + 16, X + 14, Y + 14, CLR_RED);
      End;
    IC_ACRODOC :
      Begin
        { Acrodoc : document PDF (bandeau rouge, coin replie) }
        FBox(Hps, X + 5, Y + 1, X + 26, Y + 29, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 21, Y + 25, X + 26, Y + 29, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 21, Y + 29, X + 26, Y + 24, CLR_BLACK);
        GLn(Hps, X + 21, Y + 24, X + 26, Y + 24, CLR_BLACK);
        GLn(Hps, X + 21, Y + 24, X + 21, Y + 29, CLR_BLACK);
        GBox(Hps, X + 2, Y + 11, X + 22, Y + 18, CLR_RED, DRO_FILL);
        { P D F en blanc dans le bandeau }
        GLn(Hps, X + 4, Y + 12, X + 4, Y + 17, CLR_WHITE); GLn(Hps, X + 4, Y + 17, X + 7, Y + 17, CLR_WHITE);
        GLn(Hps, X + 7, Y + 17, X + 7, Y + 15, CLR_WHITE); GLn(Hps, X + 4, Y + 15, X + 7, Y + 15, CLR_WHITE);
        GLn(Hps, X + 10, Y + 12, X + 10, Y + 17, CLR_WHITE); GLn(Hps, X + 10, Y + 17, X + 12, Y + 17, CLR_WHITE);
        GLn(Hps, X + 10, Y + 12, X + 12, Y + 12, CLR_WHITE); GLn(Hps, X + 13, Y + 13, X + 13, Y + 16, CLR_WHITE);
        GLn(Hps, X + 16, Y + 12, X + 16, Y + 17, CLR_WHITE); GLn(Hps, X + 16, Y + 17, X + 20, Y + 17, CLR_WHITE);
        GLn(Hps, X + 16, Y + 15, X + 19, Y + 15, CLR_WHITE);
        For K := 0 To 2 Do GLn(Hps, X + 8, Y + 22 + K * 2, X + 19, Y + 22 + K * 2, CLR_DARKGRAY);
        For K := 0 To 2 Do GLn(Hps, X + 8, Y + 4 + K * 2, X + 23, Y + 4 + K * 2, CLR_DARKGRAY);
      End;
    IC_NEWS :
      Begin
        { News Master : page de journal (titre, colonnes, photo) }
        FBox(Hps, X + 3, Y + 1, X + 28, Y + 29, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 5, Y + 24, X + 26, Y + 27, CLR_BLACK, DRO_FILL);
        GLn(Hps, X + 5, Y + 22, X + 26, Y + 22, CLR_DARKGRAY);
        GBox(Hps, X + 5, Y + 13, X + 15, Y + 20, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 7, Y + 14, X + 13, Y + 16, CLR_GREEN, DRO_FILL);
        For K := 0 To 4 Do GLn(Hps, X + 17, Y + 20 - K * 2, X + 26, Y + 20 - K * 2, CLR_DARKGRAY);
        For K := 0 To 4 Do
        Begin
          GLn(Hps, X + 5, Y + 11 - K * 2, X + 15, Y + 11 - K * 2, CLR_DARKGRAY);
          GLn(Hps, X + 17, Y + 11 - K * 2, X + 26, Y + 11 - K * 2, CLR_DARKGRAY);
        End;
      End;
    IC_PRESENT :
      Begin
        { PresentPoint : tableau de presentation sur chevalet (graphique) }
        GLn(Hps, X + 15, Y + 27, X + 15, Y + 29, CLR_DARKGRAY);
        FBox(Hps, X + 2, Y + 9, X + 29, Y + 27, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 3, Y + 24, X + 28, Y + 26, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 6, Y + 11, X + 9, Y + 16, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 11, Y + 11, X + 14, Y + 20, CLR_RED, DRO_FILL);
        GBox(Hps, X + 16, Y + 11, X + 19, Y + 18, CLR_DARKGREEN, DRO_FILL);
        GBox(Hps, X + 21, Y + 11, X + 24, Y + 22, CLR_YELLOW, DRO_FILL);
        GLn(Hps, X + 5, Y + 10, X + 26, Y + 10, CLR_BLACK);
        GLn(Hps, X + 15, Y + 9, X + 8, Y + 1, CLR_DARKGRAY);
        GLn(Hps, X + 15, Y + 9, X + 22, Y + 1, CLR_DARKGRAY);
        GLn(Hps, X + 15, Y + 9, X + 15, Y + 3, CLR_DARKGRAY);
      End;
    IC_CROSS :
      Begin
        { grille de mots croises : cases blanches et noires, un mot en bleu,
          un numero dans le coin }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_BLACK, CLR_BLACK);
        For K := 0 To 3 Do
          For R := 0 To 3 Do
            If Not (((K = 0) And (R = 3)) Or ((K = 2) And (R = 1)) Or ((K = 3) And (R = 3)) Or ((K = 1) And (R = 0))) Then
              FBox(Hps, X + 3 + K * 7, Y + 3 + R * 7, X + 8 + K * 7, Y + 8 + R * 7, CLR_WHITE, CLR_WHITE);
        For K := 0 To 3 Do
        Begin
          GLn(Hps, X + 4 + K * 7, Y + 18, X + 7 + K * 7, Y + 18, CLR_DARKBLUE);
          GLn(Hps, X + 5 + K * 7, Y + 17, X + 5 + K * 7, Y + 20, CLR_DARKBLUE);
        End;
        GLn(Hps, X + 4, Y + 28, X + 5, Y + 28, CLR_BLACK);
      End;
    IC_GSODOKU :
      Begin
        { grille de Sodoku : 3 x 3 carres separes par des traits noirs,
          quelques chiffres en noir (donnes) et en bleu (saisis) }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_WHITE, CLR_BLACK);
        For K := 1 To 8 Do
        Begin
          If K Mod 3 = 0 Then R := CLR_BLACK Else R := CLR_PALEGRAY;
          GLn(Hps, X + 2 + K * 3, Y + 3, X + 2 + K * 3, Y + 28, R);
          GLn(Hps, X + 3, Y + 2 + K * 3, X + 28, Y + 2 + K * 3, R);
        End;
        FBox(Hps, X + 3, Y + 24, X + 4, Y + 25, CLR_BLACK, CLR_BLACK);
        FBox(Hps, X + 9, Y + 18, X + 10, Y + 19, CLR_BLACK, CLR_BLACK);
        FBox(Hps, X + 15, Y + 27, X + 16, Y + 28, CLR_BLUE, CLR_BLUE);
        FBox(Hps, X + 21, Y + 15, X + 22, Y + 16, CLR_BLACK, CLR_BLACK);
        FBox(Hps, X + 6, Y + 6, X + 7, Y + 7, CLR_BLUE, CLR_BLUE);
        FBox(Hps, X + 24, Y + 9, X + 25, Y + 10, CLR_BLACK, CLR_BLACK);
        FBox(Hps, X + 18, Y + 3, X + 19, Y + 4, CLR_RED, CLR_RED);
      End;
    IC_FRACTAL :
      Begin
        { ensemble de Mandelbrot : cardioide et bourgeon noirs, halo jaune
          et bleu clair sur fond bleu nuit }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_DARKBLUE, CLR_BLACK);
        For K := -9 To 9 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 81 Do Inc(R);
          If R > 0 Then GLn(Hps, X + 18 - R, Y + 15 + K, X + 18 + R, Y + 15 + K, CLR_CYAN);
        End;
        For K := -7 To 7 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 49 Do Inc(R);
          If R > 0 Then GLn(Hps, X + 18 - R, Y + 15 + K, X + 18 + R, Y + 15 + K, CLR_YELLOW);
        End;
        For K := -6 To 6 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 36 Do Inc(R);
          If R > 0 Then GLn(Hps, X + 19 - R, Y + 15 + K, X + 19 + R, Y + 15 + K, CLR_BLACK);
        End;
        For K := -3 To 3 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 9 Do Inc(R);
          If R > 0 Then GLn(Hps, X + 10 - R, Y + 15 + K, X + 10 + R, Y + 15 + K, CLR_BLACK);
        End;
        GLn(Hps, X + 3, Y + 15, X + 7, Y + 15, CLR_WHITE);
        GLn(Hps, X + 19, Y + 22, X + 19, Y + 25, CLR_YELLOW);
        GLn(Hps, X + 19, Y + 8, X + 19, Y + 5, CLR_YELLOW);
      End;
    IC_MAZE :
      Begin
        { labyrinthe : murs noirs sur fond blanc, entree verte a gauche,
          chemin rouge jusqu'a la sortie a droite }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 18, X + 2, Y + 23, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 29, Y + 7, X + 29, Y + 12, CLR_WHITE, DRO_FILL);
        GLn(Hps, X + 8, Y + 29, X + 8, Y + 9, CLR_BLACK);
        GLn(Hps, X + 8, Y + 9, X + 15, Y + 9, CLR_BLACK);
        GLn(Hps, X + 15, Y + 16, X + 15, Y + 23, CLR_BLACK);
        GLn(Hps, X + 15, Y + 23, X + 22, Y + 23, CLR_BLACK);
        GLn(Hps, X + 22, Y + 23, X + 22, Y + 3, CLR_BLACK);
        GLn(Hps, X + 9, Y + 3, X + 15, Y + 3, CLR_BLACK);
        GLn(Hps, X + 1, Y + 20, X + 5, Y + 20, CLR_RED);
        GLn(Hps, X + 5, Y + 20, X + 5, Y + 6, CLR_RED);
        GLn(Hps, X + 5, Y + 6, X + 18, Y + 6, CLR_RED);
        GLn(Hps, X + 18, Y + 6, X + 18, Y + 26, CLR_RED);
        GLn(Hps, X + 18, Y + 26, X + 26, Y + 26, CLR_RED);
        GLn(Hps, X + 26, Y + 26, X + 26, Y + 10, CLR_RED);
        GLn(Hps, X + 26, Y + 10, X + 30, Y + 10, CLR_RED);
        GBox(Hps, X, Y + 19, X + 1, Y + 21, CLR_DARKGREEN, DRO_FILL);
      End;
    IC_DREAMS :
      Begin
        { Onirologie : croissant de lune et etoiles dans un ciel de nuit }
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 29, CLR_DARKBLUE, CLR_BLACK);
        For K := -10 To 10 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 100 Do Inc(R);
          GLn(Hps, X + 13 - R, Y + 15 + K, X + 13 + R, Y + 15 + K, CLR_YELLOW);
        End;
        For K := -9 To 9 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 81 Do Inc(R);
          GLn(Hps, X + 18 - R, Y + 18 + K, MinI(X + 18 + R, X + 28), Y + 18 + K, CLR_DARKBLUE);
        End;
        GLn(Hps, X + 23, Y + 8, X + 27, Y + 8, CLR_WHITE);
        GLn(Hps, X + 25, Y + 6, X + 25, Y + 10, CLR_WHITE);
        GLn(Hps, X + 21, Y + 25, X + 23, Y + 25, CLR_YELLOW);
        GLn(Hps, X + 22, Y + 24, X + 22, Y + 26, CLR_YELLOW);
        GLn(Hps, X + 26, Y + 18, X + 26, Y + 18, CLR_WHITE);
      End;
    IC_WAVE :
      Begin
        { fichier son : page et forme d'onde }
        FBox(Hps, X + 5, Y + 2, X + 26, Y + 29, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 8, Y + 8, X + 23, Y + 23, CLR_BLUE, DRO_FILL);
        GLn(Hps, X + 9, Y + 15, X + 22, Y + 15, CLR_WHITE);
        GLn(Hps, X + 11, Y + 11, X + 11, Y + 19, CLR_WHITE);
        GLn(Hps, X + 14, Y + 9, X + 14, Y + 21, CLR_WHITE);
        GLn(Hps, X + 17, Y + 12, X + 17, Y + 18, CLR_WHITE);
        GLn(Hps, X + 20, Y + 14, X + 20, Y + 16, CLR_WHITE);
      End;
    IC_LANG :
      Begin
        FBox(Hps, X + 3, Y + 12, X + 17, Y + 29, CLR_WHITE, CLR_DARKBLUE);
        GText(Hps, X + 6, Y + 13, 'A', CLR_DARKBLUE, CLR_WHITE);
        FBox(Hps, X + 14, Y + 2, X + 28, Y + 19, CLR_YELLOW, CLR_DARKRED);
        GText(Hps, X + 17, Y + 3, 'z', CLR_DARKRED, CLR_YELLOW);
      End;
    IC_WEB :
      Begin
        { globe terrestre (meridiens et parallele) et sa page Web }
        For K := -12 To 12 Do
        Begin
          R := 0;
          While (R + 1) * (R + 1) + K * K <= 150 Do Inc(R);
          GLn(Hps, X + 16 - R, Y + 17 + K, X + 16 + R, Y + 17 + K, CLR_BLUE);
          If R > 0 Then
          Begin
            GLn(Hps, X + 16 - R, Y + 17 + K, X + 16 - R, Y + 17 + K, CLR_DARKBLUE);
            GLn(Hps, X + 16 + R, Y + 17 + K, X + 16 + R, Y + 17 + K, CLR_DARKBLUE);
            GLn(Hps, X + 16 - R Div 2, Y + 17 + K, X + 16 - R Div 2, Y + 17 + K, CLR_CYAN);
            GLn(Hps, X + 16 + R Div 2, Y + 17 + K, X + 16 + R Div 2, Y + 17 + K, CLR_CYAN);
          End;
        End;
        GLn(Hps, X + 16, Y + 5, X + 16, Y + 29, CLR_CYAN);
        GLn(Hps, X + 4, Y + 17, X + 28, Y + 17, CLR_CYAN);
        FBox(Hps, X + 8, Y + 19, X + 13, Y + 25, CLR_GREEN, CLR_DARKGREEN);
        FBox(Hps, X + 18, Y + 9, X + 23, Y + 15, CLR_GREEN, CLR_DARKGREEN);
        { feuille "www" en bas a droite }
        FBox(Hps, X + 17, Y + 1, X + 30, Y + 9, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 19, Y + 6, X + 28, Y + 6, CLR_DARKBLUE);
        GLn(Hps, X + 19, Y + 4, X + 26, Y + 4, CLR_DARKBLUE);
      End;
    IC_TASKMGR :
      Begin
        { moniteur : historique vert sur fond noir }
        FBox(Hps, X + 3, Y + 8, X + 28, Y + 28, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 6, Y + 11, X + 25, Y + 25, CLR_BLACK, DRO_FILL);
        GLn(Hps, X + 6, Y + 18, X + 25, Y + 18, CLR_DARKGREEN);
        GLn(Hps, X + 13, Y + 11, X + 13, Y + 25, CLR_DARKGREEN);
        GLn(Hps, X + 20, Y + 11, X + 20, Y + 25, CLR_DARKGREEN);
        GLn(Hps, X + 7, Y + 13, X + 11, Y + 16, CLR_GREEN);
        GLn(Hps, X + 11, Y + 16, X + 14, Y + 14, CLR_GREEN);
        GLn(Hps, X + 14, Y + 14, X + 18, Y + 22, CLR_GREEN);
        GLn(Hps, X + 18, Y + 22, X + 21, Y + 19, CLR_GREEN);
        GLn(Hps, X + 21, Y + 19, X + 24, Y + 23, CLR_GREEN);
        FBox(Hps, X + 10, Y + 3, X + 21, Y + 7, CLR_PALEGRAY, CLR_BLACK);
      End;
    IC_GETSRC :
      Begin
        { dossier jaune, fleche verte de telechargement et signes de code }
        FBox(Hps, X + 2, Y + 3, X + 29, Y + 20, CLR_YELLOW, CLR_BROWN);
        GBox(Hps, X + 2, Y + 20, X + 12, Y + 23, CLR_BROWN, DRO_FILL);
        GText(Hps, X + 4, Y + 5, '</>', CLR_DARKBLUE, CLR_YELLOW);
        GBox(Hps, X + 19, Y + 17, X + 24, Y + 30, CLR_DARKGREEN, DRO_FILL);
        For K := 0 To 5 Do GLn(Hps, X + 15 + K, Y + 17 - K, X + 28 - K, Y + 17 - K, CLR_DARKGREEN);
        GLn(Hps, X + 20, Y + 18, X + 20, Y + 29, CLR_GREEN);
      End;
    IC_FTPCLI :
      Begin
        { deux dossiers (local et distant) et les fleches de transfert }
        FBox(Hps, X + 1, Y + 14, X + 13, Y + 24, CLR_YELLOW, CLR_BLACK);
        FBox(Hps, X + 1, Y + 24, X + 6, Y + 26, CLR_YELLOW, CLR_BLACK);
        FBox(Hps, X + 18, Y + 4, X + 30, Y + 14, CLR_YELLOW, CLR_BLACK);
        FBox(Hps, X + 18, Y + 14, X + 23, Y + 16, CLR_YELLOW, CLR_BLACK);
        GLn(Hps, X + 14, Y + 22, X + 24, Y + 22, CLR_DARKGREEN);
        GLn(Hps, X + 24, Y + 22, X + 24, Y + 17, CLR_DARKGREEN);
        GLn(Hps, X + 22, Y + 19, X + 24, Y + 17, CLR_DARKGREEN);
        GLn(Hps, X + 26, Y + 19, X + 24, Y + 17, CLR_DARKGREEN);
        GLn(Hps, X + 17, Y + 6, X + 7, Y + 6, CLR_RED);
        GLn(Hps, X + 7, Y + 6, X + 7, Y + 12, CLR_RED);
        GLn(Hps, X + 5, Y + 10, X + 7, Y + 12, CLR_RED);
        GLn(Hps, X + 9, Y + 10, X + 7, Y + 12, CLR_RED);
      End;
    IC_SSHCLI :
      Begin
        { terminal noir avec invite verte et cadenas }
        FBox(Hps, X + 1, Y + 6, X + 27, Y + 28, CLR_BLACK, CLR_PALEGRAY);
        GBox(Hps, X + 2, Y + 25, X + 26, Y + 27, CLR_DARKBLUE, DRO_FILL);
        GLn(Hps, X + 4, Y + 21, X + 7, Y + 18, CLR_GREEN);
        GLn(Hps, X + 7, Y + 18, X + 4, Y + 15, CLR_GREEN);
        GLn(Hps, X + 9, Y + 15, X + 14, Y + 15, CLR_GREEN);
        GLn(Hps, X + 4, Y + 11, X + 12, Y + 11, CLR_PALEGRAY);
        FBox(Hps, X + 20, Y + 1, X + 30, Y + 9, CLR_YELLOW, CLR_BLACK);
        GBox(Hps, X + 22, Y + 9, X + 28, Y + 14, CLR_BLACK, DRO_OUTLINE);
        GLn(Hps, X + 25, Y + 3, X + 25, Y + 6, CLR_BLACK);
      End;
    IC_BUBBLE :
      Begin
        { plafond gris, grappe de bulles en relief, canon et bulle suivante }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 27, X + 29, Y + 29, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 2, Y + 27, X + 29, Y + 27, CLR_DARKGRAY);
        GDisc(Hps, X + 6, Y + 22, 4, CLR_DARKRED);    GDisc(Hps, X + 5, Y + 23, 3, CLR_RED);
        GLn(Hps, X + 4, Y + 24, X + 5, Y + 24, CLR_WHITE);
        GDisc(Hps, X + 15, Y + 22, 4, CLR_BROWN);     GDisc(Hps, X + 14, Y + 23, 3, CLR_YELLOW);
        GLn(Hps, X + 13, Y + 24, X + 14, Y + 24, CLR_WHITE);
        GDisc(Hps, X + 24, Y + 22, 4, CLR_DARKGREEN); GDisc(Hps, X + 23, Y + 23, 3, CLR_GREEN);
        GLn(Hps, X + 22, Y + 24, X + 23, Y + 24, CLR_WHITE);
        GDisc(Hps, X + 10, Y + 15, 4, CLR_DARKCYAN);  GDisc(Hps, X + 9, Y + 16, 3, CLR_CYAN);
        GLn(Hps, X + 8, Y + 17, X + 9, Y + 17, CLR_WHITE);
        GDisc(Hps, X + 19, Y + 15, 4, CLR_DARKRED);   GDisc(Hps, X + 18, Y + 16, 3, CLR_RED);
        GLn(Hps, X + 17, Y + 17, X + 18, Y + 17, CLR_WHITE);
        GBox(Hps, X + 9, Y + 2, X + 21, Y + 4, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 11, Y + 5, X + 19, Y + 6, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 15, Y + 6, X + 18, Y + 11, CLR_DARKGRAY);
        GLn(Hps, X + 16, Y + 6, X + 19, Y + 11, CLR_DARKGRAY);
        GDisc(Hps, X + 5, Y + 5, 3, CLR_DARKCYAN);    GDisc(Hps, X + 4, Y + 6, 2, CLR_CYAN);
      End;
    IC_BLACKJAK :
      Begin
        { tapis vert, as de coeur et roi en eventail, jeton rouge }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, CLR_BLACK);
        GBox(Hps, X + 4, Y + 9, X + 16, Y + 27, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 4, Y + 9, X + 16, Y + 27, CLR_BLACK, DRO_OUTLINE);
        GLn(Hps, X + 6, Y + 20, X + 8, Y + 25, CLR_RED); GLn(Hps, X + 8, Y + 25, X + 10, Y + 20, CLR_RED);
        GLn(Hps, X + 7, Y + 22, X + 9, Y + 22, CLR_RED);
        GDisc(Hps, X + 8, Y + 14, 1, CLR_RED); GDisc(Hps, X + 10, Y + 14, 1, CLR_RED);
        GLn(Hps, X + 7, Y + 13, X + 9, Y + 11, CLR_RED); GLn(Hps, X + 11, Y + 13, X + 9, Y + 11, CLR_RED);
        GBox(Hps, X + 12, Y + 5, X + 24, Y + 23, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 12, Y + 5, X + 24, Y + 23, CLR_BLACK, DRO_OUTLINE);
        GBox(Hps, X + 15, Y + 8, X + 21, Y + 16, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 15, Y + 8, X + 21, Y + 16, CLR_RED, DRO_OUTLINE);
        GLn(Hps, X + 14, Y + 17, X + 14, Y + 21, CLR_BLACK); GLn(Hps, X + 14, Y + 21, X + 16, Y + 21, CLR_BLACK);
        GLn(Hps, X + 16, Y + 21, X + 16, Y + 19, CLR_BLACK); GLn(Hps, X + 16, Y + 19, X + 14, Y + 19, CLR_BLACK);
        GLn(Hps, X + 14, Y + 19, X + 16, Y + 17, CLR_BLACK);
        GDisc(Hps, X + 25, Y + 7, 5, CLR_DARKRED); GDisc(Hps, X + 25, Y + 7, 4, CLR_RED);
        GDisc(Hps, X + 25, Y + 7, 2, CLR_WHITE); GDisc(Hps, X + 25, Y + 7, 1, CLR_RED);
      End;
    IC_BLOX :
      Begin
        { puits gris, briques trouees au fond, pieces de couleur en relief }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 2, X + 4, Y + 29, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 27, Y + 2, X + 29, Y + 29, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 2, Y + 2, X + 29, Y + 3, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 5, Y + 4, X + 26, Y + 12, CLR_BROWN, DRO_FILL);
        GLn(Hps, X + 5, Y + 8, X + 26, Y + 8, CLR_PALEGRAY);
        GLn(Hps, X + 10, Y + 4, X + 10, Y + 7, CLR_PALEGRAY); GLn(Hps, X + 18, Y + 4, X + 18, Y + 7, CLR_PALEGRAY);
        GLn(Hps, X + 14, Y + 9, X + 14, Y + 12, CLR_PALEGRAY); GLn(Hps, X + 23, Y + 9, X + 23, Y + 12, CLR_PALEGRAY);
        GBox(Hps, X + 5, Y + 9, X + 8, Y + 12, CLR_DARKBLUE, DRO_FILL);
        GBox(Hps, X + 19, Y + 9, X + 22, Y + 12, CLR_DARKBLUE, DRO_FILL);
        GBox(Hps, X + 5, Y + 13, X + 12, Y + 20, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 5, Y + 13, X + 12, Y + 20, CLR_BROWN, DRO_OUTLINE);
        GLn(Hps, X + 5, Y + 20, X + 12, Y + 20, CLR_WHITE); GLn(Hps, X + 5, Y + 13, X + 5, Y + 20, CLR_WHITE);
        GBox(Hps, X + 22, Y + 13, X + 25, Y + 24, CLR_CYAN, DRO_FILL);
        GBox(Hps, X + 22, Y + 13, X + 25, Y + 24, CLR_DARKCYAN, DRO_OUTLINE);
        GLn(Hps, X + 22, Y + 13, X + 22, Y + 24, CLR_WHITE);
        GBox(Hps, X + 10, Y + 25, X + 21, Y + 28, CLR_PINK, DRO_FILL);
        GBox(Hps, X + 14, Y + 21, X + 17, Y + 24, CLR_PINK, DRO_FILL);
        GBox(Hps, X + 10, Y + 25, X + 21, Y + 28, CLR_DARKPINK, DRO_OUTLINE);
        GBox(Hps, X + 14, Y + 21, X + 17, Y + 24, CLR_DARKPINK, DRO_OUTLINE);
        GLn(Hps, X + 10, Y + 28, X + 21, Y + 28, CLR_WHITE);
      End;
    IC_GOLF :
      Begin
        { tapis vert, dos de carte a drapeau et as de coeur en eventail }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, CLR_BLACK);
        FBox(Hps, X + 3, Y + 8, X + 15, Y + 26, CLR_BLUE, CLR_BLACK);
        GBox(Hps, X + 5, Y + 10, X + 13, Y + 24, CLR_DARKBLUE, DRO_OUTLINE);
        GLn(Hps, X + 8, Y + 13, X + 8, Y + 21, CLR_WHITE);
        GBox(Hps, X + 9, Y + 18, X + 11, Y + 21, CLR_RED, DRO_FILL);
        FBox(Hps, X + 14, Y + 4, X + 28, Y + 24, CLR_WHITE, CLR_BLACK);
        GDisc(Hps, X + 19, Y + 15, 2, CLR_RED);
        GDisc(Hps, X + 23, Y + 15, 2, CLR_RED);
        For K := 0 To 4 Do GLn(Hps, X + 17 + K, Y + 13 - K, X + 25 - K, Y + 13 - K, CLR_RED);
        GLn(Hps, X + 16, Y + 19, X + 17, Y + 22, CLR_RED);
        GLn(Hps, X + 17, Y + 22, X + 18, Y + 19, CLR_RED);
      End;
    IC_FROGGER :
      Begin
        { riviere et tronc, berge, route et voiture, grenouille au milieu }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGRAY, CLR_BLACK);
        GBox(Hps, X + 2, Y + 17, X + 29, Y + 29, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 2, Y + 14, X + 29, Y + 16, CLR_GREEN, DRO_FILL);
        GLn(Hps, X + 3, Y + 9, X + 7, Y + 9, CLR_WHITE);
        GLn(Hps, X + 12, Y + 9, X + 16, Y + 9, CLR_WHITE);
        GBox(Hps, X + 18, Y + 25, X + 29, Y + 28, CLR_BROWN, DRO_FILL);
        GDisc(Hps, X + 27, Y + 26, 1, CLR_YELLOW);
        FBox(Hps, X + 19, Y + 3, X + 28, Y + 7, CLR_RED, CLR_BLACK);
        GBox(Hps, X + 21, Y + 4, X + 23, Y + 6, CLR_CYAN, DRO_FILL);
        GLn(Hps, X + 11, Y + 15, X + 8, Y + 12, CLR_DARKGREEN);
        GLn(Hps, X + 21, Y + 15, X + 24, Y + 12, CLR_DARKGREEN);
        GLn(Hps, X + 11, Y + 21, X + 8, Y + 24, CLR_DARKGREEN);
        GLn(Hps, X + 21, Y + 21, X + 24, Y + 24, CLR_DARKGREEN);
        GDisc(Hps, X + 16, Y + 18, 5, CLR_DARKGREEN);
        GDisc(Hps, X + 16, Y + 18, 4, CLR_GREEN);
        GDisc(Hps, X + 13, Y + 22, 2, CLR_WHITE);
        GDisc(Hps, X + 19, Y + 22, 2, CLR_WHITE);
        GBox(Hps, X + 13, Y + 23, X + 13, Y + 23, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 19, Y + 23, X + 19, Y + 23, CLR_BLACK, DRO_FILL);
      End;
    IC_HANGMAN :
      Begin
        { ciel, herbe, potence en bois, corde, bonhomme a grosse tete }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_CYAN, CLR_BLACK);
        GBox(Hps, X + 2, Y + 2, X + 29, Y + 4, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 3, Y + 5, X + 28, Y + 6, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 5, Y + 7, X + 7, Y + 27, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 5, Y + 26, X + 24, Y + 28, CLR_BROWN, DRO_FILL);
        GLn(Hps, X + 8, Y + 21, X + 12, Y + 25, CLR_BROWN);
        GLn(Hps, X + 8, Y + 20, X + 13, Y + 25, CLR_BROWN);
        GLn(Hps, X + 21, Y + 25, X + 21, Y + 22, CLR_YELLOW);
        GBox(Hps, X + 19, Y + 10, X + 23, Y + 14, CLR_RED, DRO_FILL);
        GLn(Hps, X + 18, Y + 13, X + 16, Y + 10, CLR_RED);
        GLn(Hps, X + 24, Y + 13, X + 26, Y + 10, CLR_RED);
        GLn(Hps, X + 20, Y + 9, X + 20, Y + 8, CLR_BLUE);
        GLn(Hps, X + 22, Y + 9, X + 22, Y + 8, CLR_BLUE);
        GDisc(Hps, X + 21, Y + 18, 4, CLR_BLACK);
        GDisc(Hps, X + 21, Y + 18, 3, CLR_PINK);
        GLn(Hps, X + 20, Y + 19, X + 20, Y + 20, CLR_BLACK);
        GLn(Hps, X + 22, Y + 19, X + 22, Y + 20, CLR_BLACK);
        GLn(Hps, X + 20, Y + 16, X + 22, Y + 16, CLR_DARKRED);
      End;
    IC_TRANSLAT :
      Begin
        { Traducteur de langue : deux bulles (un A et un e accent aigu) et
          une fleche de l'une a l'autre }
        FBox(Hps, X + 1, Y + 13, X + 18, Y + 29, CLR_BLUE, CLR_BLACK);
        GLn(Hps, X + 5, Y + 13, X + 3, Y + 9, CLR_BLACK);
        GLn(Hps, X + 3, Y + 9, X + 10, Y + 13, CLR_BLACK);
        GLn(Hps, X + 5, Y + 16, X + 9, Y + 26, CLR_WHITE);
        GLn(Hps, X + 9, Y + 26, X + 13, Y + 16, CLR_WHITE);
        GLn(Hps, X + 7, Y + 20, X + 11, Y + 20, CLR_WHITE);
        FBox(Hps, X + 13, Y + 2, X + 30, Y + 18, CLR_YELLOW, CLR_BLACK);
        GLn(Hps, X + 26, Y + 18, X + 28, Y + 22, CLR_BLACK);
        GLn(Hps, X + 28, Y + 22, X + 21, Y + 18, CLR_BLACK);
        GLn(Hps, X + 18, Y + 9, X + 25, Y + 9, CLR_DARKBLUE);
        GLn(Hps, X + 18, Y + 9, X + 18, Y + 6, CLR_DARKBLUE);
        GLn(Hps, X + 18, Y + 6, X + 25, Y + 6, CLR_DARKBLUE);
        GLn(Hps, X + 18, Y + 12, X + 25, Y + 12, CLR_DARKBLUE);
        GLn(Hps, X + 25, Y + 12, X + 25, Y + 9, CLR_DARKBLUE);
        GLn(Hps, X + 18, Y + 12, X + 18, Y + 10, CLR_DARKBLUE);
        GLn(Hps, X + 21, Y + 14, X + 24, Y + 16, CLR_DARKBLUE);
        GLn(Hps, X + 20, Y + 22, X + 24, Y + 26, CLR_RED);
        GLn(Hps, X + 24, Y + 26, X + 24, Y + 23, CLR_RED);
        GLn(Hps, X + 24, Y + 26, X + 21, Y + 26, CLR_RED);
      End;
    IC_NC :
      Begin
        { North Commander : fenetre a deux panneaux bleus, barre de titre
          et barre des touches de fonction en bas }
        FBox(Hps, X + 1, Y + 2, X + 30, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 2, Y + 25, X + 29, Y + 28, CLR_DARKBLUE, DRO_FILL);
        GLn(Hps, X + 12, Y + 27, X + 19, Y + 27, CLR_WHITE);
        FBox(Hps, X + 3, Y + 8, X + 15, Y + 23, CLR_DARKBLUE, CLR_CYAN);
        FBox(Hps, X + 16, Y + 8, X + 28, Y + 23, CLR_DARKBLUE, CLR_CYAN);
        GLn(Hps, X + 5, Y + 20, X + 12, Y + 20, CLR_WHITE);
        GLn(Hps, X + 5, Y + 17, X + 11, Y + 17, CLR_CYAN);
        GBox(Hps, X + 4, Y + 14, X + 14, Y + 15, CLR_DARKCYAN, DRO_FILL);
        GLn(Hps, X + 5, Y + 11, X + 10, Y + 11, CLR_CYAN);
        GLn(Hps, X + 18, Y + 20, X + 25, Y + 20, CLR_CYAN);
        GLn(Hps, X + 18, Y + 17, X + 24, Y + 17, CLR_YELLOW);
        GLn(Hps, X + 18, Y + 14, X + 26, Y + 14, CLR_CYAN);
        GLn(Hps, X + 18, Y + 11, X + 23, Y + 11, CLR_CYAN);
        GBox(Hps, X + 3, Y + 4, X + 7, Y + 6, CLR_DARKCYAN, DRO_FILL);
        GBox(Hps, X + 9, Y + 4, X + 13, Y + 6, CLR_DARKCYAN, DRO_FILL);
        GBox(Hps, X + 15, Y + 4, X + 19, Y + 6, CLR_DARKCYAN, DRO_FILL);
        GBox(Hps, X + 21, Y + 4, X + 25, Y + 6, CLR_DARKCYAN, DRO_FILL);
        GBox(Hps, X + 27, Y + 4, X + 28, Y + 6, CLR_DARKCYAN, DRO_FILL);
      End;
    IC_VIRTUAL :
      Begin
        { Virtualisation : deux ecrans, la machine invitee dans l'hote }
        FBox(Hps, X + 1, Y + 9, X + 22, Y + 28, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 3, Y + 12, X + 20, Y + 26, CLR_DARKBLUE, DRO_FILL);
        FBox(Hps, X + 10, Y + 2, X + 30, Y + 19, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 12, Y + 5, X + 28, Y + 17, CLR_BLACK, DRO_FILL);
        GLn(Hps, X + 14, Y + 14, X + 22, Y + 14, CLR_GREEN);
        GLn(Hps, X + 14, Y + 11, X + 19, Y + 11, CLR_GREEN);
        GLn(Hps, X + 14, Y + 8, X + 16, Y + 8, CLR_GREEN);
        GLn(Hps, X + 5, Y + 23, X + 12, Y + 23, CLR_WHITE);
      End;
    IC_LUNAR :
      Begin
        { ciel noir etoile, Terre, sol gris et sa piste balisee, module
          lunaire dore sur sa flamme }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BLACK, CLR_DARKGRAY);
        GBox(Hps, X + 4, Y + 26, X + 4, Y + 26, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 12, Y + 28, X + 12, Y + 28, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 8, Y + 20, X + 8, Y + 20, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 27, Y + 15, X + 27, Y + 15, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 18, Y + 27, X + 18, Y + 27, CLR_PALEGRAY, DRO_FILL);
        GDisc(Hps, X + 25, Y + 24, 3, CLR_BLUE);
        GLn(Hps, X + 24, Y + 25, X + 25, Y + 26, CLR_GREEN);
        GLn(Hps, X + 22, Y + 23, X + 22, Y + 25, CLR_CYAN);
        GBox(Hps, X + 2, Y + 2, X + 29, Y + 6, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 2, Y + 7, X + 7, Y + 8, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 3, Y + 9, X + 5, Y + 10, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 23, Y + 7, X + 29, Y + 9, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 25, Y + 10, X + 29, Y + 12, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 3, Y + 3, X + 7, Y + 3, CLR_DARKGRAY);
        GLn(Hps, X + 21, Y + 4, X + 26, Y + 4, CLR_DARKGRAY);
        GBox(Hps, X + 10, Y + 6, X + 21, Y + 7, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 10, Y + 8, X + 10, Y + 9, CLR_RED, DRO_FILL);
        GBox(Hps, X + 21, Y + 8, X + 21, Y + 9, CLR_GREEN, DRO_FILL);
        GLn(Hps, X + 15, Y + 13, X + 15, Y + 9, CLR_YELLOW);
        GLn(Hps, X + 16, Y + 13, X + 16, Y + 10, CLR_RED);
        GLn(Hps, X + 12, Y + 14, X + 10, Y + 11, CLR_PALEGRAY);
        GLn(Hps, X + 19, Y + 14, X + 21, Y + 11, CLR_PALEGRAY);
        GLn(Hps, X + 9, Y + 11, X + 11, Y + 11, CLR_WHITE);
        GLn(Hps, X + 20, Y + 11, X + 22, Y + 11, CLR_WHITE);
        GBox(Hps, X + 12, Y + 14, X + 19, Y + 17, CLR_YELLOW, DRO_FILL);
        GLn(Hps, X + 12, Y + 14, X + 19, Y + 14, CLR_BROWN);
        GLn(Hps, X + 19, Y + 14, X + 19, Y + 17, CLR_BROWN);
        GBox(Hps, X + 13, Y + 18, X + 18, Y + 21, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 13, Y + 21, X + 18, Y + 21, CLR_WHITE);
        GBox(Hps, X + 14, Y + 19, X + 15, Y + 20, CLR_DARKBLUE, DRO_FILL);
        GLn(Hps, X + 18, Y + 22, X + 20, Y + 24, CLR_PALEGRAY);
      End;
    IC_CANNONBA :
      Begin
        { chapiteau raye rouge et blanc, piste de sciure, canon bleu sur sa
          roue, trajectoire en pointilles, artiste en vol, filet }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_RED, CLR_BLACK);
        For K := 0 To 3 Do GBox(Hps, X + 3 + K * 8, Y + 9, X + 6 + K * 8, Y + 29, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 2, Y + 26, X + 29, Y + 29, CLR_DARKRED, DRO_FILL);
        GLn(Hps, X + 2, Y + 26, X + 29, Y + 26, CLR_YELLOW);
        GBox(Hps, X + 2, Y + 2, X + 29, Y + 8, CLR_BROWN, DRO_FILL);
        GLn(Hps, X + 2, Y + 8, X + 29, Y + 8, CLR_YELLOW);
        For K := 0 To 2 Do GLn(Hps, X + 4 + K, Y + 9 - K, X + 12 + K, Y + 17 - K, CLR_BLUE);
        GLn(Hps, X + 5, Y + 11, X + 13, Y + 19, CLR_CYAN);
        GLn(Hps, X + 12, Y + 15, X + 15, Y + 18, CLR_YELLOW);
        GDisc(Hps, X + 6, Y + 7, 3, CLR_BROWN);
        GDisc(Hps, X + 6, Y + 7, 1, CLR_YELLOW);
        GBox(Hps, X + 16, Y + 21, X + 16, Y + 21, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 19, Y + 23, X + 19, Y + 23, CLR_YELLOW, DRO_FILL);
        GLn(Hps, X + 21, Y + 22, X + 24, Y + 23, CLR_BLUE);
        GLn(Hps, X + 21, Y + 21, X + 24, Y + 22, CLR_BLUE);
        GDisc(Hps, X + 25, Y + 23, 1, CLR_YELLOW);
        GLn(Hps, X + 21, Y + 5, X + 21, Y + 12, CLR_PALEGRAY);
        GLn(Hps, X + 29, Y + 5, X + 29, Y + 12, CLR_PALEGRAY);
        GLn(Hps, X + 21, Y + 12, X + 29, Y + 12, CLR_WHITE);
        GLn(Hps, X + 22, Y + 11, X + 28, Y + 11, CLR_PALEGRAY);
        GLn(Hps, X + 20, Y + 4, X + 30, Y + 4, CLR_DARKRED);
      End;
    IC_BOSTON :
      Begin
        { tapis vert, une levee : quatre cartes en croix (trefle en haut,
          coeur a droite, carreau en bas, pique a gauche) }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, CLR_BLACK);
        FBox(Hps, X + 2, Y + 10, X + 10, Y + 20, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 6, Y + 18, X + 6, Y + 18, CLR_BLACK); GLn(Hps, X + 5, Y + 17, X + 7, Y + 17, CLR_BLACK);
        GLn(Hps, X + 4, Y + 16, X + 8, Y + 16, CLR_BLACK); GLn(Hps, X + 4, Y + 15, X + 8, Y + 15, CLR_BLACK);
        GLn(Hps, X + 4, Y + 14, X + 5, Y + 14, CLR_BLACK); GLn(Hps, X + 7, Y + 14, X + 8, Y + 14, CLR_BLACK);
        GLn(Hps, X + 6, Y + 13, X + 6, Y + 13, CLR_BLACK); GLn(Hps, X + 5, Y + 12, X + 7, Y + 12, CLR_BLACK);
        FBox(Hps, X + 10, Y + 20, X + 20, Y + 29, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 14, Y + 27, X + 16, Y + 27, CLR_BLACK); GLn(Hps, X + 14, Y + 26, X + 16, Y + 26, CLR_BLACK);
        GLn(Hps, X + 12, Y + 25, X + 13, Y + 25, CLR_BLACK); GLn(Hps, X + 15, Y + 25, X + 15, Y + 22, CLR_BLACK);
        GLn(Hps, X + 17, Y + 25, X + 18, Y + 25, CLR_BLACK); GLn(Hps, X + 12, Y + 24, X + 18, Y + 24, CLR_BLACK);
        GLn(Hps, X + 12, Y + 23, X + 13, Y + 23, CLR_BLACK); GLn(Hps, X + 17, Y + 23, X + 18, Y + 23, CLR_BLACK);
        GLn(Hps, X + 14, Y + 21, X + 16, Y + 21, CLR_BLACK);
        FBox(Hps, X + 21, Y + 10, X + 29, Y + 20, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 23, Y + 17, X + 24, Y + 17, CLR_RED); GLn(Hps, X + 26, Y + 17, X + 27, Y + 17, CLR_RED);
        GLn(Hps, X + 23, Y + 16, X + 27, Y + 16, CLR_RED); GLn(Hps, X + 23, Y + 15, X + 27, Y + 15, CLR_RED);
        GLn(Hps, X + 24, Y + 14, X + 26, Y + 14, CLR_RED); GLn(Hps, X + 25, Y + 13, X + 25, Y + 13, CLR_RED);
        FBox(Hps, X + 10, Y + 2, X + 20, Y + 11, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 15, Y + 10, X + 15, Y + 10, CLR_RED); GLn(Hps, X + 14, Y + 9, X + 16, Y + 9, CLR_RED);
        GLn(Hps, X + 13, Y + 8, X + 17, Y + 8, CLR_RED); GLn(Hps, X + 12, Y + 7, X + 18, Y + 7, CLR_RED);
        GLn(Hps, X + 13, Y + 6, X + 17, Y + 6, CLR_RED); GLn(Hps, X + 14, Y + 5, X + 16, Y + 5, CLR_RED);
        GLn(Hps, X + 15, Y + 4, X + 15, Y + 4, CLR_RED);
      End;
    IC_BINGO :
      Begin
        { carton de bingo : bandeau des cinq boules B I N G O, grille,
          diagonale marquee a l'encreur, case libre etoilee }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 24, X + 29, Y + 29, CLR_DARKBLUE, DRO_FILL);
        GDisc(Hps, X + 5, Y + 26, 2, CLR_BLUE);
        GDisc(Hps, X + 10, Y + 26, 2, CLR_RED);
        GDisc(Hps, X + 16, Y + 26, 2, CLR_WHITE);
        GDisc(Hps, X + 21, Y + 26, 2, CLR_GREEN);
        GDisc(Hps, X + 26, Y + 26, 2, CLR_YELLOW);
        For K := 0 To 5 Do
        Begin
          GLn(Hps, X + 3 + K * 5, Y + 3, X + 3 + K * 5, Y + 23, CLR_PALEGRAY);
          GLn(Hps, X + 3, Y + 3 + K * 4, X + 28, Y + 3 + K * 4, CLR_PALEGRAY);
        End;
        For K := 0 To 4 Do
          If K <> 2 Then
          Begin
            GDisc(Hps, X + 5 + K * 5, Y + 21 - K * 4, 1, CLR_PINK);
            GLn(Hps, X + 6 + K * 5, Y + 20 - K * 4, X + 6 + K * 5, Y + 22 - K * 4, CLR_PINK);
          End;
        GLn(Hps, X + 13, Y + 13, X + 17, Y + 13, CLR_YELLOW);
        GLn(Hps, X + 15, Y + 11, X + 15, Y + 15, CLR_YELLOW);
      End;
    IC_CRAPS :
      Begin
        { tapis vert, ligne de passe, deux des rouges (5 et 6) et un jeton }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, CLR_BLACK);
        GLn(Hps, X + 2, Y + 4, X + 29, Y + 4, CLR_WHITE);
        FBox(Hps, X + 3, Y + 13, X + 15, Y + 25, CLR_RED, CLR_DARKRED);
        GBox(Hps, X + 5, Y + 22, X + 6, Y + 23, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 12, Y + 22, X + 13, Y + 23, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 8, Y + 18, X + 9, Y + 19, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 5, Y + 15, X + 6, Y + 16, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 12, Y + 15, X + 13, Y + 16, CLR_WHITE, DRO_FILL);
        FBox(Hps, X + 16, Y + 5, X + 28, Y + 17, CLR_RED, CLR_DARKRED);
        For K := 0 To 2 Do
        Begin
          GBox(Hps, X + 18, Y + 13 - K * 3, X + 19, Y + 14 - K * 3, CLR_WHITE, DRO_FILL);
          GBox(Hps, X + 25, Y + 13 - K * 3, X + 26, Y + 14 - K * 3, CLR_WHITE, DRO_FILL);
        End;
        GDisc(Hps, X + 8, Y + 7, 4, CLR_BLUE);
        GDisc(Hps, X + 8, Y + 7, 2, CLR_WHITE);
        GDisc(Hps, X + 8, Y + 7, 1, CLR_BLUE);
      End;
    IC_ROULETTE :
      Begin
        { cylindre de roulette vu de dessus : jante de bois, piste, cases
          rouges et noires (zero vert), cone et croisillon dores, bille }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 16, 14, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 16, 13, CLR_BROWN);
        GDisc(Hps, X + 16, Y + 16, 11, CLR_PALEGRAY);
        GDisc(Hps, X + 16, Y + 16, 9, CLR_BLACK);
        GDisc(Hps, X + 23, Y + 16, 2, CLR_RED);
        GDisc(Hps, X + 11, Y + 21, 2, CLR_RED);
        GDisc(Hps, X + 11, Y + 11, 2, CLR_RED);
        GDisc(Hps, X + 21, Y + 11, 2, CLR_RED);
        GDisc(Hps, X + 16, Y + 23, 2, CLR_GREEN);
        GDisc(Hps, X + 16, Y + 16, 5, CLR_BROWN);
        GLn(Hps, X + 12, Y + 16, X + 20, Y + 16, CLR_YELLOW);
        GLn(Hps, X + 16, Y + 12, X + 16, Y + 20, CLR_YELLOW);
        GDisc(Hps, X + 16, Y + 16, 1, CLR_WHITE);
        GDisc(Hps, X + 24, Y + 23, 1, CLR_WHITE);
      End;
    IC_XIANGQI :
      Begin
        { plateau de bois : colonnes coupees par la riviere, palais,
          une piece rouge et une piece noire en ivoire }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_YELLOW, CLR_BROWN);
        For K := 0 To 4 Do
        Begin
          GLn(Hps, X + 4 + K * 6, Y + 4, X + 4 + K * 6, Y + 13, CLR_BROWN);
          GLn(Hps, X + 4 + K * 6, Y + 18, X + 4 + K * 6, Y + 27, CLR_BROWN);
        End;
        GLn(Hps, X + 4, Y + 13, X + 4, Y + 18, CLR_BROWN);
        GLn(Hps, X + 28, Y + 13, X + 28, Y + 18, CLR_BROWN);
        For K := 0 To 2 Do
        Begin
          GLn(Hps, X + 4, Y + 4 + K * 9 Div 2, X + 28, Y + 4 + K * 9 Div 2, CLR_BROWN);
          GLn(Hps, X + 4, Y + 18 + K * 9 Div 2, X + 28, Y + 18 + K * 9 Div 2, CLR_BROWN);
        End;
        GLn(Hps, X + 10, Y + 4, X + 22, Y + 13, CLR_BROWN);
        GLn(Hps, X + 22, Y + 4, X + 10, Y + 13, CLR_BROWN);
        GLn(Hps, X + 10, Y + 18, X + 22, Y + 27, CLR_BROWN);
        GLn(Hps, X + 22, Y + 18, X + 10, Y + 27, CLR_BROWN);
        GDisc(Hps, X + 10, Y + 8, 4, CLR_BROWN);
        GDisc(Hps, X + 10, Y + 8, 3, CLR_WHITE);
        GDisc(Hps, X + 10, Y + 8, 1, CLR_RED);
        GDisc(Hps, X + 22, Y + 22, 4, CLR_BROWN);
        GDisc(Hps, X + 22, Y + 22, 3, CLR_WHITE);
        GDisc(Hps, X + 22, Y + 22, 1, CLR_BLACK);
      End;
    IC_TTT3D :
      Begin
        { trois plateaux de verre empiles, billes rouges alignees en
          diagonale d'un plateau a l'autre (trait jaune), billes bleues }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        For K := 0 To 2 Do
        Begin
          GLn(Hps, X + 3, Y + 3 + K * 9, X + 21, Y + 3 + K * 9, CLR_CYAN);
          GLn(Hps, X + 10, Y + 9 + K * 9, X + 28, Y + 9 + K * 9, CLR_CYAN);
          GLn(Hps, X + 3, Y + 3 + K * 9, X + 10, Y + 9 + K * 9, CLR_CYAN);
          GLn(Hps, X + 21, Y + 3 + K * 9, X + 28, Y + 9 + K * 9, CLR_CYAN);
        End;
        GLn(Hps, X + 8, Y + 6, X + 23, Y + 24, CLR_YELLOW);
        GDisc(Hps, X + 8, Y + 6, 2, CLR_RED);
        GDisc(Hps, X + 15, Y + 15, 2, CLR_RED);
        GDisc(Hps, X + 23, Y + 24, 2, CLR_RED);
        GDisc(Hps, X + 18, Y + 6, 2, CLR_BLUE);
        GDisc(Hps, X + 22, Y + 15, 2, CLR_BLUE);
        GDisc(Hps, X + 12, Y + 24, 2, CLR_BLUE);
      End;
    IC_PLOMBIER :
      Begin
        { mur sombre, tuyau gris a gauche, plateforme de carres a triangles,
          plancher de briques rouges ; Lorenzo (casquette sarcelle,
          chandail gris, salopette ocre) leve sa clef a molette }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 2, X + 29, Y + 5, CLR_RED, DRO_FILL);
        GLn(Hps, X + 2, Y + 4, X + 29, Y + 4, CLR_DARKRED);
        For K := 0 To 3 Do GLn(Hps, X + 5 + K * 7, Y + 2, X + 5 + K * 7, Y + 3, CLR_DARKRED);
        For K := 0 To 3 Do GLn(Hps, X + 8 + K * 7, Y + 5, X + 8 + K * 7, Y + 5, CLR_DARKRED);
        GBox(Hps, X + 2, Y + 21, X + 9, Y + 27, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 2, Y + 26, X + 9, Y + 26, CLR_WHITE);
        GLn(Hps, X + 2, Y + 22, X + 9, Y + 22, CLR_DARKGRAY);
        GLn(Hps, X + 5, Y + 22, X + 5, Y + 26, CLR_DARKGRAY);
        GBox(Hps, X + 10, Y + 19, X + 13, Y + 29, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 10, Y + 28, X + 13, Y + 28, CLR_WHITE);
        GLn(Hps, X + 10, Y + 20, X + 13, Y + 20, CLR_DARKGRAY);
        GLn(Hps, X + 13, Y + 21, X + 13, Y + 27, CLR_BLACK);
        For K := 0 To 2 Do GBox(Hps, X + 2 + K * 4, Y + 13, X + 5 + K * 4, Y + 16, CLR_DARKPINK, DRO_FILL);
        For K := 0 To 2 Do GLn(Hps, X + 2 + K * 4, Y + 13, X + 5 + K * 4, Y + 16, CLR_BLACK);
        For K := 0 To 2 Do GLn(Hps, X + 2 + K * 4, Y + 16, X + 5 + K * 4, Y + 13, CLR_BLACK);
        GLn(Hps, X + 2, Y + 17, X + 13, Y + 17, CLR_PINK);
        GDisc(Hps, X + 27, Y + 12, 2, CLR_YELLOW);
        GLn(Hps, X + 27, Y + 11, X + 27, Y + 13, CLR_BROWN);
        GBox(Hps, X + 15, Y + 6, X + 18, Y + 7, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 21, Y + 6, X + 24, Y + 7, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 16, Y + 8, X + 18, Y + 11, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 21, Y + 8, X + 23, Y + 11, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 16, Y + 12, X + 23, Y + 15, CLR_YELLOW, DRO_FILL);
        GLn(Hps, X + 18, Y + 8, X + 18, Y + 11, CLR_BROWN);
        GLn(Hps, X + 23, Y + 8, X + 23, Y + 11, CLR_BROWN);
        GBox(Hps, X + 15, Y + 16, X + 24, Y + 19, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 17, Y + 15, X + 22, Y + 17, CLR_YELLOW, DRO_FILL);
        GLn(Hps, X + 17, Y + 18, X + 17, Y + 19, CLR_YELLOW);
        GLn(Hps, X + 22, Y + 18, X + 22, Y + 19, CLR_YELLOW);
        GBox(Hps, X + 14, Y + 12, X + 15, Y + 17, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 14, Y + 12, X + 15, Y + 12, CLR_WHITE);
        GBox(Hps, X + 24, Y + 17, X + 25, Y + 21, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 17, Y + 20, X + 22, Y + 23, CLR_WHITE, DRO_FILL);
        GLn(Hps, X + 17, Y + 20, X + 17, Y + 23, CLR_BROWN);
        GBox(Hps, X + 21, Y + 22, X + 21, Y + 22, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 16, Y + 24, X + 22, Y + 25, CLR_CYAN, DRO_FILL);
        GLn(Hps, X + 17, Y + 26, X + 21, Y + 26, CLR_CYAN);
        GLn(Hps, X + 22, Y + 24, X + 24, Y + 24, CLR_DARKCYAN);
        GLn(Hps, X + 25, Y + 22, X + 27, Y + 26, CLR_WHITE);
        GBox(Hps, X + 26, Y + 26, X + 29, Y + 29, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 27, Y + 28, X + 29, Y + 28, CLR_DARKBLUE, DRO_FILL);
      End;
    IC_PATIENCE :
      Begin
        { tapis vert : dos bordeaux a cadre dore et deux cartes en
          eventail (coeur rouge, pique noir) }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, CLR_BLACK);
        FBox(Hps, X + 3, Y + 9, X + 13, Y + 26, CLR_DARKRED, CLR_BLACK);
        GBox(Hps, X + 5, Y + 11, X + 11, Y + 24, CLR_YELLOW, DRO_OUTLINE);
        FBox(Hps, X + 10, Y + 6, X + 20, Y + 24, CLR_WHITE, CLR_BLACK);
        GDisc(Hps, X + 13, Y + 17, 2, CLR_RED);
        GDisc(Hps, X + 17, Y + 17, 2, CLR_RED);
        For K := 0 To 3 Do GLn(Hps, X + 12 + K, Y + 15 - K, X + 18 - K, Y + 15 - K, CLR_RED);
        FBox(Hps, X + 18, Y + 3, X + 28, Y + 21, CLR_WHITE, CLR_BLACK);
        For K := 0 To 3 Do GLn(Hps, X + 23 - K, Y + 16 - K, X + 23 + K, Y + 16 - K, CLR_BLACK);
        GDisc(Hps, X + 21, Y + 12, 2, CLR_BLACK);
        GDisc(Hps, X + 25, Y + 12, 2, CLR_BLACK);
        GLn(Hps, X + 23, Y + 11, X + 23, Y + 7, CLR_BLACK);
        GLn(Hps, X + 21, Y + 7, X + 25, Y + 7, CLR_BLACK);
      End;
    IC_LIGHTS :
      Begin
        { 3 x 3 lampes en relief : croix allumee (jaune), coins eteints }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        For K := 0 To 8 Do
        Begin
          GBox(Hps, X + 2 + (K Mod 3) * 10, Y + 2 + (K Div 3) * 10, X + 10 + (K Mod 3) * 10,
               Y + 10 + (K Div 3) * 10, CLR_DARKGRAY, DRO_FILL);
          GLn(Hps, X + 2 + (K Mod 3) * 10, Y + 10 + (K Div 3) * 10, X + 10 + (K Mod 3) * 10,
              Y + 10 + (K Div 3) * 10, CLR_PALEGRAY);
          GLn(Hps, X + 2 + (K Mod 3) * 10, Y + 2 + (K Div 3) * 10, X + 2 + (K Mod 3) * 10,
              Y + 10 + (K Div 3) * 10, CLR_PALEGRAY);
          If Odd(K) Or (K = 4) Then
          Begin
            GDisc(Hps, X + 6 + (K Mod 3) * 10, Y + 6 + (K Div 3) * 10, 3, CLR_BROWN);
            GDisc(Hps, X + 6 + (K Mod 3) * 10, Y + 6 + (K Div 3) * 10, 2, CLR_YELLOW);
            GLn(Hps, X + 5 + (K Mod 3) * 10, Y + 7 + (K Div 3) * 10, X + 6 + (K Mod 3) * 10,
                Y + 7 + (K Div 3) * 10, CLR_WHITE);
          End
          Else
          Begin
            GDisc(Hps, X + 6 + (K Mod 3) * 10, Y + 6 + (K Div 3) * 10, 3, CLR_BLACK);
            GDisc(Hps, X + 6 + (K Mod 3) * 10, Y + 6 + (K Div 3) * 10, 2, CLR_DARKBLUE);
            GLn(Hps, X + 5 + (K Mod 3) * 10, Y + 7 + (K Div 3) * 10, X + 5 + (K Mod 3) * 10,
                Y + 7 + (K Div 3) * 10, CLR_PALEGRAY);
          End;
        End;
      End;
    IC_GITCLI :
      Begin
        { disque noir de GitHub et graphe de Git : branche principale
          (commits rouges) et branche secondaire (commit vert) }
        GDisc(Hps, X + 16, Y + 16, 15, CLR_BLACK);
        GLn(Hps, X + 11, Y + 6, X + 11, Y + 26, CLR_WHITE);
        GLn(Hps, X + 12, Y + 6, X + 12, Y + 26, CLR_WHITE);
        GLn(Hps, X + 12, Y + 12, X + 21, Y + 18, CLR_WHITE);
        GLn(Hps, X + 12, Y + 13, X + 21, Y + 19, CLR_WHITE);
        GLn(Hps, X + 21, Y + 18, X + 21, Y + 22, CLR_WHITE);
        GLn(Hps, X + 22, Y + 18, X + 22, Y + 22, CLR_WHITE);
        GDisc(Hps, X + 12, Y + 7, 3, CLR_RED);
        GDisc(Hps, X + 12, Y + 16, 3, CLR_RED);
        GDisc(Hps, X + 12, Y + 25, 3, CLR_RED);
        GDisc(Hps, X + 22, Y + 23, 3, CLR_GREEN);
      End;
    IC_IRCCLI :
      Begin
        { Client IRC : bulle blanche avec le # d'un canal (bleu) et bulle
          jaune de reponse avec trois points }
        FBox(Hps, X + 1, Y + 13, X + 21, Y + 30, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 5, Y + 13, X + 3, Y + 8, CLR_BLACK);
        GLn(Hps, X + 3, Y + 8, X + 10, Y + 13, CLR_BLACK);
        GLn(Hps, X + 4, Y + 13, X + 9, Y + 13, CLR_WHITE);
        GLn(Hps, X + 8, Y + 16, X + 10, Y + 27, CLR_BLUE);
        GLn(Hps, X + 9, Y + 16, X + 11, Y + 27, CLR_BLUE);
        GLn(Hps, X + 13, Y + 16, X + 15, Y + 27, CLR_BLUE);
        GLn(Hps, X + 14, Y + 16, X + 16, Y + 27, CLR_BLUE);
        GLn(Hps, X + 5, Y + 19, X + 18, Y + 19, CLR_BLUE);
        GLn(Hps, X + 5, Y + 24, X + 18, Y + 24, CLR_BLUE);
        FBox(Hps, X + 12, Y + 3, X + 30, Y + 15, CLR_YELLOW, CLR_BLACK);
        GLn(Hps, X + 25, Y + 3, X + 28, Y + 0, CLR_BLACK);
        GLn(Hps, X + 28, Y + 0, X + 28, Y + 3, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 9, 1, CLR_DARKBLUE);
        GDisc(Hps, X + 21, Y + 9, 1, CLR_DARKBLUE);
        GDisc(Hps, X + 26, Y + 9, 1, CLR_DARKBLUE);
      End;
    IC_NNTPCLI :
      Begin
        { Client Usenet : journal plie (page blanche, titre bleu, lignes de
          texte) derriere un petit globe du reseau }
        FBox(Hps, X + 1, Y + 8, X + 23, Y + 30, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X + 3, Y + 24, X + 21, Y + 28, CLR_DARKBLUE, CLR_DARKBLUE);
        GLn(Hps, X + 4, Y + 21, X + 20, Y + 21, CLR_BLACK);
        GLn(Hps, X + 4, Y + 18, X + 11, Y + 18, CLR_DARKGRAY);
        GLn(Hps, X + 4, Y + 15, X + 11, Y + 15, CLR_DARKGRAY);
        GLn(Hps, X + 4, Y + 12, X + 11, Y + 12, CLR_DARKGRAY);
        FBox(Hps, X + 13, Y + 12, X + 20, Y + 19, CLR_PALEGRAY, CLR_DARKGRAY);
        GDisc(Hps, X + 23, Y + 8, 8, CLR_BLACK);
        GDisc(Hps, X + 23, Y + 8, 7, CLR_BLUE);
        GDisc(Hps, X + 21, Y + 10, 2, CLR_DARKGREEN);
        GDisc(Hps, X + 26, Y + 5, 2, CLR_DARKGREEN);
        GLn(Hps, X + 16, Y + 8, X + 30, Y + 8, CLR_CYAN);
        GLn(Hps, X + 23, Y + 1, X + 23, Y + 15, CLR_CYAN);
      End;
    IC_GOPHERCL :
      Begin
        { Client Gopher : menu Gopher (dossier jaune, lignes de liens bleues)
          et petit globe du reseau }
        FBox(Hps, X + 1, Y + 8, X + 24, Y + 30, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X + 3, Y + 24, X + 8, Y + 28, CLR_YELLOW, CLR_BROWN);
        GLn(Hps, X + 10, Y + 26, X + 21, Y + 26, CLR_DARKBLUE);
        FBox(Hps, X + 3, Y + 18, X + 8, Y + 22, CLR_YELLOW, CLR_BROWN);
        GLn(Hps, X + 10, Y + 20, X + 21, Y + 20, CLR_DARKBLUE);
        FBox(Hps, X + 4, Y + 11, X + 7, Y + 16, CLR_WHITE, CLR_DARKGRAY);
        GLn(Hps, X + 10, Y + 14, X + 15, Y + 14, CLR_DARKBLUE);
        GDisc(Hps, X + 23, Y + 8, 8, CLR_BLACK);
        GDisc(Hps, X + 23, Y + 8, 7, CLR_BLUE);
        GDisc(Hps, X + 21, Y + 10, 2, CLR_DARKGREEN);
        GDisc(Hps, X + 26, Y + 5, 2, CLR_DARKGREEN);
        GLn(Hps, X + 16, Y + 8, X + 30, Y + 8, CLR_CYAN);
        GLn(Hps, X + 23, Y + 1, X + 23, Y + 15, CLR_CYAN);
      End;
    IC_WEBDEV :
      Begin
        { page de code (balises colorees) et petit globe du Web }
        FBox(Hps, X + 2, Y + 6, X + 22, Y + 29, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 5, Y + 25, X + 13, Y + 25, CLR_DARKBLUE);
        GLn(Hps, X + 7, Y + 22, X + 18, Y + 22, CLR_DARKRED);
        GLn(Hps, X + 7, Y + 19, X + 16, Y + 19, CLR_DARKGREEN);
        GLn(Hps, X + 7, Y + 16, X + 13, Y + 16, CLR_DARKPINK);
        GLn(Hps, X + 5, Y + 13, X + 12, Y + 13, CLR_DARKBLUE);
        GDisc(Hps, X + 22, Y + 9, 8, CLR_BLACK);
        GDisc(Hps, X + 22, Y + 9, 7, CLR_BLUE);
        GDisc(Hps, X + 20, Y + 11, 2, CLR_DARKGREEN);
        GDisc(Hps, X + 25, Y + 6, 2, CLR_DARKGREEN);
        GLn(Hps, X + 15, Y + 9, X + 29, Y + 9, CLR_CYAN);
        GLn(Hps, X + 22, Y + 2, X + 22, Y + 16, CLR_CYAN);
      End;
    IC_PFLOW :
      Begin
        { flux : deux cartes reliees, une condition (losange) et un crochet vert }
        FBox(Hps, X + 4, Y + 22, X + 20, Y + 29, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 6, Y + 26, X + 6, Y + 25, CLR_DARKCYAN);
        GLn(Hps, X + 12, Y + 22, X + 12, Y + 18, CLR_DARKGRAY);
        GLn(Hps, X + 12, Y + 18, X + 6, Y + 14, CLR_DARKGRAY);
        GLn(Hps, X + 12, Y + 18, X + 18, Y + 14, CLR_DARKGRAY);
        GLn(Hps, X + 9, Y + 18, X + 12, Y + 21, CLR_DARKGRAY);
        GLn(Hps, X + 12, Y + 21, X + 15, Y + 18, CLR_DARKGRAY);
        GLn(Hps, X + 15, Y + 18, X + 12, Y + 15, CLR_DARKGRAY);
        GLn(Hps, X + 12, Y + 15, X + 9, Y + 18, CLR_DARKGRAY);
        FBox(Hps, X + 1, Y + 6, X + 12, Y + 13, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 3, Y + 10, X + 9, Y + 10, CLR_DARKPINK);
        FBox(Hps, X + 14, Y + 6, X + 25, Y + 13, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 16, Y + 10, X + 22, Y + 10, CLR_BLUE);
        GDisc(Hps, X + 25, Y + 4, 5, CLR_DARKGREEN);
        GLn(Hps, X + 22, Y + 4, X + 24, Y + 2, CLR_WHITE);
        GLn(Hps, X + 24, Y + 2, X + 28, Y + 7, CLR_WHITE);
      End;
    IC_VP :
      Begin
        { feuille en conception (barre de titre, zone de texte, bouton) et
          boite a outils verticale, comme Visual Basic }
        FBox(Hps, X + 1, Y + 4, X + 8, Y + 28, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 3, Y + 24, X + 6, Y + 24, CLR_BLACK);
        GLn(Hps, X + 3, Y + 19, X + 6, Y + 19, CLR_DARKBLUE);
        GLn(Hps, X + 3, Y + 14, X + 6, Y + 14, CLR_DARKGREEN);
        GLn(Hps, X + 3, Y + 9, X + 6, Y + 9, CLR_DARKRED);
        FBox(Hps, X + 10, Y + 2, X + 30, Y + 28, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 10, Y + 23, X + 30, Y + 28, CLR_DARKBLUE, CLR_BLACK);
        FBox(Hps, X + 13, Y + 15, X + 27, Y + 19, CLR_WHITE, CLR_DARKGRAY);
        FBox(Hps, X + 13, Y + 5, X + 22, Y + 11, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 14, Y + 10, X + 21, Y + 10, CLR_WHITE);
        GLn(Hps, X + 16, Y + 8, X + 19, Y + 8, CLR_BLACK);
        GLn(Hps, X + 25, Y + 5, X + 25, Y + 11, CLR_DARKBLUE);
        GLn(Hps, X + 26, Y + 5, X + 28, Y + 5, CLR_DARKBLUE);
      End;
    IC_GWBASIC :
      Begin
        { moniteur d'ordinateur personnel : ecran noir, invite Ok, lignes
          de programme et curseur, sur son pied }
        FBox(Hps, X + 2, Y + 7, X + 29, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 5, Y + 10, X + 26, Y + 26, CLR_BLACK, CLR_DARKGRAY);
        GLn(Hps, X + 7, Y + 23, X + 18, Y + 23, CLR_WHITE);
        GLn(Hps, X + 7, Y + 20, X + 22, Y + 20, CLR_PALEGRAY);
        GLn(Hps, X + 7, Y + 17, X + 15, Y + 17, CLR_YELLOW);
        GLn(Hps, X + 7, Y + 14, X + 10, Y + 14, CLR_WHITE);
        GBox(Hps, X + 12, Y + 12, X + 14, Y + 14, CLR_GREEN, DRO_FILL);
        FBox(Hps, X + 11, Y + 3, X + 20, Y + 6, CLR_DARKGRAY, CLR_BLACK);
        FBox(Hps, X + 7, Y + 1, X + 24, Y + 3, CLR_PALEGRAY, CLR_BLACK);
        GDisc(Hps, X + 26, Y + 8, 1, CLR_GREEN);
      End;
    IC_P4DEV :
      Begin
        { formulaire de saisie (boite grise, barre de titre bleue, champs
          cyan) et pastille jaune du "4" de Pascal/4 }
        FBox(Hps, X + 1, Y + 3, X + 25, Y + 28, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 1, Y + 24, X + 25, Y + 28, CLR_DARKBLUE, CLR_BLACK);
        GLn(Hps, X + 4, Y + 19, X + 9, Y + 19, CLR_BLACK);
        FBox(Hps, X + 11, Y + 17, X + 23, Y + 21, CLR_CYAN, CLR_DARKGRAY);
        GLn(Hps, X + 4, Y + 13, X + 9, Y + 13, CLR_BLACK);
        FBox(Hps, X + 11, Y + 11, X + 23, Y + 15, CLR_CYAN, CLR_DARKGRAY);
        FBox(Hps, X + 5, Y + 5, X + 13, Y + 8, CLR_WHITE, CLR_BLACK);
        GDisc(Hps, X + 24, Y + 8, 7, CLR_BLACK);
        GDisc(Hps, X + 24, Y + 8, 6, CLR_YELLOW);
        GLn(Hps, X + 25, Y + 4, X + 25, Y + 12, CLR_DARKBLUE);
        GLn(Hps, X + 21, Y + 7, X + 27, Y + 7, CLR_DARKBLUE);
        GLn(Hps, X + 21, Y + 7, X + 25, Y + 12, CLR_DARKBLUE);
      End;
    IC_SOLDERUN :
      Begin
        { diagramme de flux de donnees : entite externe (carre), processus
          (boite arrondie, bande bleue du numero), magasin (barre ouverte)
          et flux fleches }
        FBox(Hps, X + 1, Y + 19, X + 10, Y + 28, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 20, X + 9, Y + 27, CLR_BLACK, DRO_OUTLINE);
        FBox(Hps, X + 17, Y + 13, X + 30, Y + 29, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X + 17, Y + 25, X + 30, Y + 29, CLR_DARKBLUE, CLR_BLACK);
        GLn(Hps, X + 20, Y + 20, X + 27, Y + 20, CLR_DARKGRAY);
        GLn(Hps, X + 20, Y + 17, X + 26, Y + 17, CLR_DARKGRAY);
        GLn(Hps, X + 11, Y + 23, X + 16, Y + 23, CLR_DARKRED);
        GLn(Hps, X + 14, Y + 25, X + 16, Y + 23, CLR_DARKRED);
        GLn(Hps, X + 14, Y + 21, X + 16, Y + 23, CLR_DARKRED);
        GLn(Hps, X + 23, Y + 12, X + 23, Y + 8, CLR_DARKRED);
        GLn(Hps, X + 21, Y + 10, X + 23, Y + 12, CLR_DARKRED);
        GLn(Hps, X + 25, Y + 10, X + 23, Y + 12, CLR_DARKRED);
        FBox(Hps, X + 9, Y + 2, X + 30, Y + 7, CLR_PALEGRAY, CLR_PALEGRAY);
        GLn(Hps, X + 9, Y + 7, X + 30, Y + 7, CLR_BLACK);
        GLn(Hps, X + 9, Y + 2, X + 30, Y + 2, CLR_BLACK);
        GLn(Hps, X + 9, Y + 2, X + 9, Y + 7, CLR_BLACK);
        GLn(Hps, X + 14, Y + 2, X + 14, Y + 7, CLR_BLACK);
      End;
    IC_SQLDEV :
      Begin
        { base de donnees (cylindre jaune) et grille de resultats }
        FBox(Hps, X + 12, Y + 2, X + 30, Y + 18, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X + 12, Y + 14, X + 30, Y + 18, CLR_DARKBLUE, CLR_BLACK);
        GLn(Hps, X + 12, Y + 10, X + 30, Y + 10, CLR_DARKGRAY);
        GLn(Hps, X + 12, Y + 6, X + 30, Y + 6, CLR_DARKGRAY);
        GLn(Hps, X + 18, Y + 2, X + 18, Y + 14, CLR_DARKGRAY);
        GLn(Hps, X + 24, Y + 2, X + 24, Y + 14, CLR_DARKGRAY);
        FBox(Hps, X + 2, Y + 12, X + 16, Y + 27, CLR_YELLOW, CLR_BLACK);
        GDisc(Hps, X + 9, Y + 27, 4, CLR_BLACK);
        GDisc(Hps, X + 9, Y + 27, 3, CLR_YELLOW);
        GLn(Hps, X + 3, Y + 21, X + 15, Y + 21, CLR_BROWN);
        GLn(Hps, X + 3, Y + 16, X + 15, Y + 16, CLR_BROWN);
      End;
    IC_WEBSRV :
      Begin
        { serveur (tour grise, voyant vert) et globe du Web }
        FBox(Hps, X + 2, Y + 2, X + 15, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 5, Y + 25, X + 12, Y + 25, CLR_DARKGRAY);
        GLn(Hps, X + 5, Y + 21, X + 12, Y + 21, CLR_DARKGRAY);
        GLn(Hps, X + 5, Y + 17, X + 12, Y + 17, CLR_DARKGRAY);
        GDisc(Hps, X + 11, Y + 6, 2, CLR_GREEN);
        GDisc(Hps, X + 21, Y + 12, 10, CLR_BLACK);
        GDisc(Hps, X + 21, Y + 12, 9, CLR_BLUE);
        GDisc(Hps, X + 18, Y + 15, 3, CLR_DARKGREEN);
        GDisc(Hps, X + 24, Y + 8, 3, CLR_DARKGREEN);
        GLn(Hps, X + 12, Y + 12, X + 30, Y + 12, CLR_CYAN);
        GLn(Hps, X + 21, Y + 3, X + 21, Y + 21, CLR_CYAN);
      End;
    IC_UPADMIN :
      Begin
        { fenetre d'application (fiche client : barre de titre bleu nuit,
          lignes d'une grille) et base de donnees (cylindre jaune) }
        FBox(Hps, X + 1, Y + 8, X + 24, Y + 29, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 25, X + 23, Y + 28, CLR_DARKBLUE, DRO_FILL);
        GLn(Hps, X + 4, Y + 21, X + 21, Y + 21, CLR_DARKGRAY);
        GLn(Hps, X + 4, Y + 17, X + 21, Y + 17, CLR_DARKGRAY);
        GLn(Hps, X + 4, Y + 13, X + 21, Y + 13, CLR_DARKGRAY);
        GLn(Hps, X + 10, Y + 10, X + 10, Y + 23, CLR_DARKGRAY);
        GDisc(Hps, X + 6, Y + 21, 1, CLR_RED);
        FBox(Hps, X + 17, Y + 2, X + 30, Y + 13, CLR_YELLOW, CLR_BLACK);
        GDisc(Hps, X + 23, Y + 13, 6, CLR_BLACK);
        GDisc(Hps, X + 23, Y + 13, 5, CLR_YELLOW);
        GLn(Hps, X + 18, Y + 8, X + 29, Y + 8, CLR_BROWN);
      End;
    IC_SVNCLI :
      Begin
        { copie de travail (dossier, pastille verte) et branches de
          Subversion : tronc, branche et revisions }
        FBox(Hps, X + 1, Y + 3, X + 19, Y + 19, CLR_YELLOW, CLR_BLACK);
        FBox(Hps, X + 1, Y + 19, X + 8, Y + 22, CLR_YELLOW, CLR_BLACK);
        GDisc(Hps, X + 13, Y + 9, 5, CLR_DARKGREEN);
        GLn(Hps, X + 10, Y + 9, X + 12, Y + 7, CLR_WHITE);
        GLn(Hps, X + 12, Y + 7, X + 16, Y + 12, CLR_WHITE);
        GLn(Hps, X + 26, Y + 2, X + 26, Y + 29, CLR_DARKBLUE);
        GLn(Hps, X + 27, Y + 2, X + 27, Y + 29, CLR_DARKBLUE);
        GLn(Hps, X + 26, Y + 12, X + 21, Y + 19, CLR_DARKBLUE);
        GLn(Hps, X + 21, Y + 19, X + 21, Y + 29, CLR_DARKBLUE);
        GDisc(Hps, X + 26, Y + 5, 2, CLR_BLUE);
        GDisc(Hps, X + 26, Y + 17, 2, CLR_BLUE);
        GDisc(Hps, X + 26, Y + 27, 2, CLR_BLUE);
        GDisc(Hps, X + 21, Y + 25, 2, CLR_RED);
      End;
    IC_FLOPPY :
      Begin
        { disquette 3 1/2 bleue : volet metallique en haut, etiquette blanche }
        FBox(Hps, X + 4, Y + 2, X + 27, Y + 29, CLR_DARKBLUE, CLR_BLACK);
        GBox(Hps, X + 10, Y + 20, X + 22, Y + 28, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 17, Y + 22, X + 19, Y + 27, CLR_DARKBLUE, DRO_FILL);
        GBox(Hps, X + 8, Y + 4, X + 23, Y + 15, CLR_WHITE, DRO_FILL);
        GLn(Hps, X + 10, Y + 12, X + 21, Y + 12, CLR_BLUE);
        GLn(Hps, X + 10, Y + 8, X + 21, Y + 8, CLR_BLUE);
      End;
    IC_FORMATER :
      Begin
        { disque dur gris, disquette bleue et eclair jaune (formatage) }
        FBox(Hps, X + 1, Y + 2, X + 22, Y + 13, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 3, Y + 5, X + 14, Y + 5, CLR_DARKGRAY);
        GDisc(Hps, X + 18, Y + 5, 1, CLR_GREEN);
        GBox(Hps, X + 3, Y + 9, X + 16, Y + 11, CLR_DARKGRAY, DRO_FILL);
        FBox(Hps, X + 12, Y + 14, X + 29, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        GBox(Hps, X + 16, Y + 25, X + 25, Y + 29, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 15, Y + 15, X + 26, Y + 21, CLR_WHITE, DRO_FILL);
        GLn(Hps, X + 9, Y + 29, X + 4, Y + 21, CLR_YELLOW);
        GLn(Hps, X + 4, Y + 21, X + 9, Y + 21, CLR_YELLOW);
        GLn(Hps, X + 9, Y + 21, X + 5, Y + 14, CLR_YELLOW);
        GLn(Hps, X + 10, Y + 29, X + 5, Y + 21, CLR_YELLOW);
        GLn(Hps, X + 10, Y + 21, X + 6, Y + 14, CLR_YELLOW);
      End;
    IC_COPYDISK :
      Begin
        { deux disquettes (bleue, grise) et une fleche verte de l'une a
          l'autre }
        FBox(Hps, X + 1, Y + 12, X + 15, Y + 29, CLR_DARKBLUE, CLR_BLACK);
        GBox(Hps, X + 4, Y + 24, X + 11, Y + 28, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 3, Y + 13, X + 13, Y + 19, CLR_WHITE, DRO_FILL);
        FBox(Hps, X + 16, Y + 1, X + 30, Y + 18, CLR_DARKGRAY, CLR_BLACK);
        GBox(Hps, X + 19, Y + 13, X + 26, Y + 17, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 18, Y + 2, X + 28, Y + 8, CLR_WHITE, DRO_FILL);
        GLn(Hps, X + 16, Y + 26, X + 24, Y + 26, CLR_GREEN);
        GLn(Hps, X + 16, Y + 25, X + 24, Y + 25, CLR_GREEN);
        GLn(Hps, X + 24, Y + 26, X + 24, Y + 20, CLR_GREEN);
        GLn(Hps, X + 23, Y + 26, X + 23, Y + 20, CLR_GREEN);
        GLn(Hps, X + 20, Y + 22, X + 23, Y + 19, CLR_GREEN);
        GLn(Hps, X + 27, Y + 22, X + 24, Y + 19, CLR_GREEN);
      End;
    IC_FDISKPM :
      Begin
        { disque dur gris et, dessus, une barre de partitions en trois
          couleurs (bleu, vert, blanc libre) }
        FBox(Hps, X + 1, Y + 2, X + 30, Y + 14, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 4, Y + 5, X + 18, Y + 5, CLR_DARKGRAY);
        GDisc(Hps, X + 25, Y + 6, 1, CLR_GREEN);
        GBox(Hps, X + 1, Y + 18, X + 30, Y + 28, CLR_BLACK, DRO_OUTLINE);
        GBox(Hps, X + 2, Y + 19, X + 13, Y + 27, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 14, Y + 19, X + 22, Y + 27, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 23, Y + 19, X + 29, Y + 27, CLR_WHITE, DRO_FILL);
        GLn(Hps, X + 13, Y + 18, X + 13, Y + 28, CLR_BLACK);
        GLn(Hps, X + 22, Y + 18, X + 22, Y + 28, CLR_BLACK);
      End;
    IC_PMETER :
      Begin
        { cadran de mesure : demi-cercle blanc, zones verte, jaune et
          rouge, aiguille noire pres du rouge }
        FBox(Hps, X + 1, Y + 2, X + 30, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 8, 12, CLR_WHITE);
        GBox(Hps, X + 2, Y + 3, X + 29, Y + 7, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 5, Y + 9, X + 9, Y + 16, CLR_GREEN);
        GLn(Hps, X + 6, Y + 9, X + 10, Y + 16, CLR_GREEN);
        GLn(Hps, X + 11, Y + 18, X + 20, Y + 18, CLR_YELLOW);
        GLn(Hps, X + 11, Y + 17, X + 20, Y + 17, CLR_YELLOW);
        GLn(Hps, X + 22, Y + 16, X + 27, Y + 9, CLR_RED);
        GLn(Hps, X + 21, Y + 16, X + 26, Y + 9, CLR_RED);
        GLn(Hps, X + 16, Y + 8, X + 23, Y + 15, CLR_BLACK);
        GLn(Hps, X + 16, Y + 9, X + 23, Y + 16, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 8, 2, CLR_DARKBLUE);
      End;
    IC_PICVIEW :
      Begin
        { cadre de tableau brun : ciel bleu, soleil jaune, colline verte,
          maison blanche au toit rouge }
        FBox(Hps, X + 1, Y + 2, X + 30, Y + 29, CLR_BROWN, CLR_BLACK);
        GBox(Hps, X + 4, Y + 5, X + 27, Y + 26, CLR_CYAN, DRO_FILL);
        GDisc(Hps, X + 22, Y + 21, 3, CLR_YELLOW);
        GBox(Hps, X + 4, Y + 5, X + 27, Y + 10, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 8, Y + 10, X + 16, Y + 17, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 8, Y + 10, X + 16, Y + 17, CLR_BLACK, DRO_OUTLINE);
        GLn(Hps, X + 7, Y + 17, X + 12, Y + 22, CLR_RED);
        GLn(Hps, X + 12, Y + 22, X + 17, Y + 17, CLR_RED);
        GLn(Hps, X + 8, Y + 17, X + 12, Y + 21, CLR_RED);
        GLn(Hps, X + 12, Y + 21, X + 16, Y + 17, CLR_RED);
        GBox(Hps, X + 11, Y + 10, X + 13, Y + 14, CLR_BROWN, DRO_FILL);
      End;
    IC_PMREXX :
      Begin
        { fenetre de PM : barre de titre bleue, zone blanche avec des
          lignes de sortie, et le mot REXX dessine en rouge }
        FBox(Hps, X + 1, Y + 2, X + 30, Y + 29, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 24, X + 29, Y + 28, CLR_DARKBLUE, DRO_FILL);
        GLn(Hps, X + 4, Y + 20, X + 20, Y + 20, CLR_DARKGRAY);
        GLn(Hps, X + 4, Y + 17, X + 25, Y + 17, CLR_DARKGRAY);
        { R }
        GLn(Hps, X + 4, Y + 5, X + 4, Y + 13, CLR_RED);
        GLn(Hps, X + 4, Y + 13, X + 7, Y + 13, CLR_RED);
        GLn(Hps, X + 7, Y + 13, X + 7, Y + 9, CLR_RED);
        GLn(Hps, X + 7, Y + 9, X + 4, Y + 9, CLR_RED);
        GLn(Hps, X + 5, Y + 9, X + 8, Y + 5, CLR_RED);
        { E }
        GLn(Hps, X + 10, Y + 5, X + 10, Y + 13, CLR_RED);
        GLn(Hps, X + 10, Y + 13, X + 13, Y + 13, CLR_RED);
        GLn(Hps, X + 10, Y + 9, X + 12, Y + 9, CLR_RED);
        GLn(Hps, X + 10, Y + 5, X + 13, Y + 5, CLR_RED);
        { X X }
        GLn(Hps, X + 15, Y + 5, X + 19, Y + 13, CLR_RED);
        GLn(Hps, X + 15, Y + 13, X + 19, Y + 5, CLR_RED);
        GLn(Hps, X + 21, Y + 5, X + 25, Y + 13, CLR_RED);
        GLn(Hps, X + 21, Y + 13, X + 25, Y + 5, CLR_RED);
      End;
    IC_TRACEFMT :
      Begin
        { feuille blanche avec des lignes de trace de couleurs (une par type
          d'evenement) et une loupe noire }
        FBox(Hps, X + 3, Y + 1, X + 26, Y + 30, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 4, Y + 26, X + 25, Y + 29, CLR_DARKBLUE, DRO_FILL);
        GLn(Hps, X + 6, Y + 23, X + 22, Y + 23, CLR_DARKBLUE);
        GLn(Hps, X + 6, Y + 20, X + 18, Y + 20, CLR_DARKGREEN);
        GLn(Hps, X + 6, Y + 17, X + 23, Y + 17, CLR_DARKRED);
        GLn(Hps, X + 6, Y + 14, X + 16, Y + 14, CLR_DARKCYAN);
        GLn(Hps, X + 6, Y + 11, X + 20, Y + 11, CLR_BLACK);
        GDisc(Hps, X + 22, Y + 9, 5, CLR_BLACK);
        GDisc(Hps, X + 22, Y + 9, 3, CLR_CYAN);
        GLn(Hps, X + 25, Y + 6, X + 29, Y + 2, CLR_BLACK);
        GLn(Hps, X + 26, Y + 6, X + 30, Y + 2, CLR_BLACK);
      End;
    IC_VIEW :
      Begin
        { livre ouvert d'OS/2 : couverture bleue, deux pages blanches avec
          des lignes de texte }
        GBox(Hps, X + 1, Y + 4, X + 30, Y + 26, CLR_DARKBLUE, DRO_FILL);
        FBox(Hps, X + 3, Y + 6, X + 15, Y + 27, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X + 16, Y + 6, X + 28, Y + 27, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 5, Y + 23, X + 13, Y + 23, CLR_DARKBLUE);
        GLn(Hps, X + 5, Y + 20, X + 13, Y + 20, CLR_DARKGRAY);
        GLn(Hps, X + 5, Y + 17, X + 12, Y + 17, CLR_DARKGRAY);
        GLn(Hps, X + 5, Y + 14, X + 13, Y + 14, CLR_DARKGRAY);
        GLn(Hps, X + 5, Y + 11, X + 11, Y + 11, CLR_DARKGRAY);
        GLn(Hps, X + 18, Y + 23, X + 26, Y + 23, CLR_DARKBLUE);
        GLn(Hps, X + 18, Y + 20, X + 26, Y + 20, CLR_DARKGRAY);
        GLn(Hps, X + 18, Y + 17, X + 25, Y + 17, CLR_DARKGRAY);
        GLn(Hps, X + 18, Y + 14, X + 26, Y + 14, CLR_DARKGRAY);
        GLn(Hps, X + 18, Y + 11, X + 24, Y + 11, CLR_DARKGRAY);
      End;
    IC_MANETTE :
      Begin
        { manette de jeu : gachettes, corps gris fonce et poignees,
          stick, croix, boutons A (vert) B (rouge) X (bleu) Y (jaune) }
        FBox(Hps, X + 6, Y + 26, X + 12, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 19, Y + 26, X + 25, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        GDisc(Hps, X + 8, Y + 10, 7, CLR_BLACK);
        GDisc(Hps, X + 23, Y + 10, 7, CLR_BLACK);
        GBox(Hps, X + 3, Y + 12, X + 28, Y + 27, CLR_BLACK, DRO_FILL);
        GDisc(Hps, X + 8, Y + 10, 6, CLR_DARKGRAY);
        GDisc(Hps, X + 23, Y + 10, 6, CLR_DARKGRAY);
        GBox(Hps, X + 4, Y + 13, X + 27, Y + 26, CLR_DARKGRAY, DRO_FILL);
        GDisc(Hps, X + 8, Y + 22, 3, CLR_BLACK);
        GDisc(Hps, X + 8, Y + 22, 2, CLR_PALEGRAY);
        GBox(Hps, X + 12, Y + 12, X + 14, Y + 18, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 10, Y + 14, X + 16, Y + 16, CLR_BLACK, DRO_FILL);
        GDisc(Hps, X + 19, Y + 15, 2, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 23, 1, CLR_WHITE);
        GDisc(Hps, X + 23, Y + 18, 1, CLR_GREEN);
        GDisc(Hps, X + 26, Y + 21, 1, CLR_RED);
        GDisc(Hps, X + 20, Y + 21, 1, CLR_BLUE);
        GDisc(Hps, X + 23, Y + 24, 1, CLR_YELLOW);
      End;
    IC_PCMAN :
      Begin
        { Croque-Bonbons : labyrinthe bleu sur fond noir, glouton jaune
          bouche ouverte vers la droite, pastilles, poursuivant rouge et
          sucette en haut }
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BLUE, DRO_OUTLINE);
        GBox(Hps, X + 3, Y + 3, X + 28, Y + 28, CLR_BLUE, DRO_OUTLINE);
        GDisc(Hps, X + 10, Y + 12, 6, CLR_YELLOW);
        For K := 0 To 6 Do GLn(Hps, X + 10 + K, Y + 12 - (K + 1) * 4 Div 7, X + 10 + K, Y + 12 + (K + 1) * 4 Div 7, CLR_BLACK);
        GBox(Hps, X + 9, Y + 15, X + 10, Y + 16, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 19, Y + 11, X + 20, Y + 12, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 24, Y + 11, X + 25, Y + 12, CLR_WHITE, DRO_FILL);
        GDisc(Hps, X + 21, Y + 23, 4, CLR_RED);
        GBox(Hps, X + 17, Y + 18, X + 25, Y + 23, CLR_RED, DRO_FILL);
        GBox(Hps, X + 19, Y + 22, X + 20, Y + 24, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 22, Y + 22, X + 23, Y + 24, CLR_WHITE, DRO_FILL);
        GDisc(Hps, X + 8, Y + 24, 3, CLR_PINK);
        GLn(Hps, X + 8, Y + 17, X + 8, Y + 21, CLR_WHITE);
      End;
    IC_DOMINO :
      Begin
        { Dominos : deux dominos blancs sur le tapis vert, l'un debout
          (6 et 3), l'autre couche (5 et 2) }
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKGREEN, DRO_FILL);
        FBox(Hps, X + 3, Y + 6, X + 13, Y + 28, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 4, Y + 17, X + 12, Y + 17, CLR_BLACK);
        For K := 0 To 2 Do
        Begin
          GBox(Hps, X + 5, Y + 20 + K * 3, X + 6, Y + 21 + K * 3, CLR_BLACK, DRO_FILL);
          GBox(Hps, X + 10, Y + 20 + K * 3, X + 11, Y + 21 + K * 3, CLR_BLACK, DRO_FILL);
          GBox(Hps, X + 5 + K * 2, Y + 13 - K * 2, X + 6 + K * 2, Y + 14 - K * 2, CLR_BLACK, DRO_FILL);
        End;
        FBox(Hps, X + 9, Y + 2, X + 29, Y + 12, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X + 14, Y + 2, X + 29, Y + 12, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 19, Y + 3, X + 19, Y + 11, CLR_BLACK);
        GBox(Hps, X + 15, Y + 9, X + 16, Y + 10, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 15, Y + 4, X + 16, Y + 5, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 16, Y + 6, X + 17, Y + 7, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 22, Y + 9, X + 23, Y + 10, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 26, Y + 4, X + 27, Y + 5, CLR_BLACK, DRO_FILL);
      End;
    IC_BOWLING :
      Begin
        { Quilles : allee en bois, trois quilles blanches a col rouge et
          boule bleue qui roule vers elles }
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 1, Y + 1, X + 3, Y + 30, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 28, Y + 1, X + 30, Y + 30, CLR_DARKGRAY, DRO_FILL);
        For K := 0 To 2 Do
        Begin
          GDisc(Hps, X + 9 + K * 7, Y + 19, 3, CLR_WHITE);
          GBox(Hps, X + 8 + K * 7, Y + 22, X + 10 + K * 7, Y + 26, CLR_WHITE, DRO_FILL);
          GBox(Hps, X + 8 + K * 7, Y + 23, X + 10 + K * 7, Y + 23, CLR_RED, DRO_FILL);
          GDisc(Hps, X + 9 + K * 7, Y + 27, 2, CLR_WHITE);
        End;
        GDisc(Hps, X + 13, Y + 8, 6, CLR_DARKBLUE);
        GDisc(Hps, X + 12, Y + 9, 5, CLR_BLUE);
        GBox(Hps, X + 11, Y + 10, X + 11, Y + 10, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 14, Y + 10, X + 14, Y + 10, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 13, Y + 7, X + 13, Y + 7, CLR_BLACK, DRO_FILL);
      End;
    IC_MASTERMD :
      Begin
        { Maitre du code : plateau de bois, deux rangees de pions de
          couleur et leurs fiches noires et blanches, code cache en haut }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BROWN, CLR_BLACK);
        GBox(Hps, X + 3, Y + 24, X + 23, Y + 28, CLR_DARKGRAY, DRO_FILL);
        For K := 0 To 3 Do
        Begin
          GDisc(Hps, X + 5 + K * 5, Y + 7, 2, CLR_BLACK);
          GDisc(Hps, X + 5 + K * 5, Y + 15, 2, CLR_BLACK);
        End;
        GDisc(Hps, X + 5, Y + 7, 2, CLR_RED); GDisc(Hps, X + 10, Y + 7, 2, CLR_GREEN);
        GDisc(Hps, X + 15, Y + 7, 2, CLR_BLUE); GDisc(Hps, X + 20, Y + 7, 2, CLR_YELLOW);
        GDisc(Hps, X + 5, Y + 15, 2, CLR_YELLOW); GDisc(Hps, X + 10, Y + 15, 2, CLR_RED);
        GDisc(Hps, X + 15, Y + 15, 2, CLR_CYAN); GDisc(Hps, X + 20, Y + 15, 2, CLR_PINK);
        GBox(Hps, X + 25, Y + 8, X + 26, Y + 9, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 28, Y + 8, X + 29, Y + 9, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 25, Y + 5, X + 26, Y + 6, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 25, Y + 16, X + 26, Y + 17, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 28, Y + 16, X + 29, Y + 17, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 25, Y + 13, X + 26, Y + 14, CLR_WHITE, DRO_FILL);
        GText(Hps, X + 9, Y + 18, '?', CLR_WHITE, CLR_DARKGRAY);
      End;
    IC_MOUSETRP :
      Begin
        { Trappe de souris : souris grise aux grandes oreilles roses et
          longue queue, morceau de fromage jaune devant elle }
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, DRO_FILL);
        GDisc(Hps, X + 12, Y + 12, 6, CLR_DARKGRAY);
        GDisc(Hps, X + 12, Y + 13, 5, CLR_PALEGRAY);
        GDisc(Hps, X + 17, Y + 20, 4, CLR_PINK);
        GDisc(Hps, X + 9, Y + 20, 4, CLR_PINK);
        For K := 0 To 4 Do GLn(Hps, X + 16 + K, Y + 15 - K, X + 16 + K, Y + 11 + K Div 2, CLR_PALEGRAY);
        GBox(Hps, X + 21, Y + 12, X + 22, Y + 13, CLR_PINK, DRO_FILL);
        GBox(Hps, X + 15, Y + 14, X + 16, Y + 15, CLR_BLACK, DRO_FILL);
        GLn(Hps, X + 18, Y + 11, X + 24, Y + 9, CLR_WHITE);
        GLn(Hps, X + 18, Y + 12, X + 24, Y + 14, CLR_WHITE);
        GLn(Hps, X + 6, Y + 9, X + 3, Y + 4, CLR_PINK);
        GLn(Hps, X + 3, Y + 4, X + 7, Y + 2, CLR_PINK);
        For K := 0 To 7 Do GLn(Hps, X + 22 + K, Y + 3, X + 22 + K, Y + 3 + K, CLR_YELLOW);
        GBox(Hps, X + 26, Y + 5, X + 26, Y + 5, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 28, Y + 8, X + 28, Y + 8, CLR_BROWN, DRO_FILL);
      End;
    IC_IMMOPOL :
      Begin
        { Immopolis : plateau carre (bandes de couleur des proprietes sur
          le pourtour), maison verte et hotel rouge au centre }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 7, Y + 7, X + 24, Y + 24, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 7, Y + 7, X + 24, Y + 24, CLR_BLACK, DRO_OUTLINE);
        GBox(Hps, X + 8, Y + 25, X + 15, Y + 27, CLR_RED, DRO_FILL);
        GBox(Hps, X + 17, Y + 25, X + 23, Y + 27, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 25, Y + 8, X + 27, Y + 15, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 25, Y + 17, X + 27, Y + 23, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 8, Y + 4, X + 15, Y + 6, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 17, Y + 4, X + 23, Y + 6, CLR_CYAN, DRO_FILL);
        GBox(Hps, X + 4, Y + 8, X + 6, Y + 15, CLR_PINK, DRO_FILL);
        GBox(Hps, X + 4, Y + 17, X + 6, Y + 23, CLR_DARKRED, DRO_FILL);
        GBox(Hps, X + 10, Y + 10, X + 14, Y + 14, CLR_GREEN, DRO_FILL);
        For K := 0 To 2 Do GLn(Hps, X + 10 + K, Y + 15 + K, X + 14 - K, Y + 15 + K, CLR_GREEN);
        GBox(Hps, X + 17, Y + 10, X + 22, Y + 17, CLR_RED, DRO_FILL);
        GBox(Hps, X + 18, Y + 13, X + 19, Y + 14, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 20, Y + 13, X + 21, Y + 14, CLR_WHITE, DRO_FILL);
      End;
    IC_FERME :
      Begin
        { Histoire de petite ferme : ciel bleu, grange rouge au toit gris,
          champ brun en sillons sur l'herbe verte, grosse tomate rouge
          avec sa collerette verte au premier plan }
        GBox(Hps, X + 1, Y + 15, X + 30, Y + 30, CLR_CYAN, DRO_FILL);
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 15, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 3, Y + 3, X + 17, Y + 11, CLR_BROWN, DRO_FILL);
        For K := 0 To 3 Do GLn(Hps, X + 3, Y + 4 + K * 2, X + 17, Y + 4 + K * 2, CLR_DARKRED);
        GBox(Hps, X + 18, Y + 13, X + 28, Y + 22, CLR_RED, DRO_FILL);
        For K := 0 To 5 Do GLn(Hps, X + 17 + K, Y + 22 + K, X + 29 - K, Y + 22 + K, CLR_DARKGRAY);
        GBox(Hps, X + 21, Y + 13, X + 25, Y + 18, CLR_WHITE, DRO_FILL);
        GLn(Hps, X + 21, Y + 13, X + 25, Y + 18, CLR_RED);
        GLn(Hps, X + 21, Y + 18, X + 25, Y + 13, CLR_RED);
        GDisc(Hps, X + 7, Y + 25, 3, CLR_YELLOW);
        GDisc(Hps, X + 23, Y + 7, 6, CLR_DARKRED);
        GDisc(Hps, X + 23, Y + 7, 5, CLR_RED);
        GBox(Hps, X + 20, Y + 8, X + 21, Y + 9, CLR_WHITE, DRO_FILL);
        GLn(Hps, X + 20, Y + 12, X + 26, Y + 12, CLR_DARKGREEN);
        GLn(Hps, X + 23, Y + 10, X + 23, Y + 14, CLR_DARKGREEN);
        GLn(Hps, X + 21, Y + 13, X + 25, Y + 11, CLR_DARKGREEN);
      End;
    IC_WINTER :
      Begin
        { Les jeux d'hiver : ciel bleu, flocon blanc, pente de tremplin
          enneigee, sapins, sauteur a ski en vol (combinaison bleue,
          bonnet rouge, skis rouges paralleles) }
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_CYAN, DRO_FILL);
        For K := 0 To 29 Do
          GLn(Hps, X + 1 + K, Y + 1, X + 1 + K, Y + 15 - K Div 2, CLR_WHITE);
        GLn(Hps, X + 1, Y + 16, X + 30, Y + 1, CLR_PALEGRAY);
        { flocon }
        GLn(Hps, X + 3, Y + 26, X + 9, Y + 26, CLR_WHITE);
        GLn(Hps, X + 6, Y + 23, X + 6, Y + 29, CLR_WHITE);
        GLn(Hps, X + 4, Y + 24, X + 8, Y + 28, CLR_WHITE);
        GLn(Hps, X + 4, Y + 28, X + 8, Y + 24, CLR_WHITE);
        { sapins sur la pente }
        For K := 0 To 5 Do
        Begin
          GLn(Hps, X + 22 - K Div 2, Y + 4 + K, X + 22 + K Div 2, Y + 4 + K, CLR_DARKGREEN);
          GLn(Hps, X + 27 - K Div 2, Y + 2 + K, X + 27 + K Div 2, Y + 2 + K, CLR_DARKGREEN);
        End;
        For K := 0 To 4 Do
          GLn(Hps, X + 4 + K, Y + 3, X + 4 + K, Y + 3 + K * 2, CLR_DARKGREEN);
        For K := 0 To 4 Do
          GLn(Hps, X + 12 - K, Y + 3, X + 12 - K, Y + 3 + K * 2, CLR_DARKGREEN);
        { skis paralleles }
        GLn(Hps, X + 8, Y + 17, X + 23, Y + 23, CLR_RED);
        GLn(Hps, X + 8, Y + 18, X + 23, Y + 24, CLR_RED);
        { corps penche au-dessus des skis }
        GLn(Hps, X + 14, Y + 21, X + 21, Y + 27, CLR_DARKBLUE);
        GLn(Hps, X + 15, Y + 21, X + 22, Y + 27, CLR_DARKBLUE);
        GLn(Hps, X + 14, Y + 22, X + 21, Y + 28, CLR_DARKBLUE);
        { bras le long du corps }
        GLn(Hps, X + 19, Y + 25, X + 13, Y + 24, CLR_BLUE);
        { tete et bonnet }
        GDisc(Hps, X + 23, Y + 28, 1, CLR_RED);
      End;
    IC_SPACE :
      Begin
        { ZeroSpace : espace bleu nuit etoile, Etoile OS2-Zero de la mort
          (sphere grise, tranchee, parabole verte) en haut a droite, et le
          Falcon bleu (fleche en A, flamme orange) qui tire deux lasers }
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, DRO_FILL);
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BLACK, 0);
        GLn(Hps, X + 4, Y + 26, X + 4, Y + 26, CLR_WHITE);
        GLn(Hps, X + 9, Y + 18, X + 9, Y + 18, CLR_WHITE);
        GLn(Hps, X + 27, Y + 6, X + 27, Y + 6, CLR_WHITE);
        GLn(Hps, X + 4, Y + 5, X + 4, Y + 5, CLR_WHITE);
        GLn(Hps, X + 15, Y + 28, X + 15, Y + 28, CLR_WHITE);
        { l'Etoile }
        GDisc(Hps, X + 23, Y + 23, 6, CLR_PALEGRAY);
        GLn(Hps, X + 17, Y + 23, X + 29, Y + 23, CLR_DARKGRAY);
        GDisc(Hps, X + 21, Y + 26, 1, CLR_GREEN);
        GLn(Hps, X + 26, Y + 19, X + 28, Y + 21, CLR_DARKGRAY);
        { lasers }
        GLn(Hps, X + 10, Y + 18, X + 10, Y + 22, CLR_YELLOW);
        GLn(Hps, X + 14, Y + 18, X + 14, Y + 22, CLR_YELLOW);
        { le Falcon }
        For K := 0 To 9 Do
          GLn(Hps, X + 12 - K Div 2, Y + 15 - K, X + 12 + K Div 2, Y + 15 - K, CLR_BLUE);
        GLn(Hps, X + 12, Y + 15, X + 7, Y + 5, CLR_CYAN);
        GLn(Hps, X + 12, Y + 12, X + 12, Y + 9, CLR_DARKBLUE);
        GLn(Hps, X + 11, Y + 4, X + 13, Y + 4, CLR_RED);
        GLn(Hps, X + 12, Y + 3, X + 12, Y + 2, CLR_YELLOW);
      End;
    IC_APOCAL :
      Begin
        { L'Apocalypse des Smilings : mur sarcelle d'usine et sol gris, un
          Smiling jaune tache de peinture rose et verte, le bonnet bleu du
          pere Noel en haut a droite, et le fusil a peinture (jouet rouge
          a embout cyan et reservoir de billes) tenu par une moufle blanche }
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKCYAN, DRO_FILL);
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 8, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BLACK, 0);
        { le Smiling }
        GDisc(Hps, X + 12, Y + 18, 8, CLR_YELLOW);
        GLn(Hps, X + 9, Y + 21, X + 9, Y + 22, CLR_BLACK);
        GLn(Hps, X + 15, Y + 21, X + 15, Y + 22, CLR_BLACK);
        GLn(Hps, X + 7, Y + 16, X + 8, Y + 15, CLR_BLACK);
        GLn(Hps, X + 8, Y + 14, X + 16, Y + 14, CLR_BLACK);
        GLn(Hps, X + 16, Y + 15, X + 17, Y + 16, CLR_BLACK);
        GLn(Hps, X + 10, Y + 13, X + 14, Y + 13, CLR_RED);
        GLn(Hps, X + 8, Y + 9, X + 7, Y + 6, CLR_YELLOW);
        GLn(Hps, X + 16, Y + 9, X + 17, Y + 6, CLR_YELLOW);
        { taches de peinture }
        GDisc(Hps, X + 16, Y + 23, 2, CLR_PINK);
        GDisc(Hps, X + 7, Y + 19, 1, CLR_GREEN);
        GLn(Hps, X + 19, Y + 17, X + 19, Y + 17, CLR_PINK);
        GLn(Hps, X + 21, Y + 15, X + 21, Y + 15, CLR_GREEN);
        { bonnet bleu }
        For K := 0 To 3 Do
          GLn(Hps, X + 22 + K, Y + 24 + K, X + 29 - K, Y + 24 + K, CLR_BLUE);
        GLn(Hps, X + 21, Y + 23, X + 29, Y + 23, CLR_WHITE);
        GDisc(Hps, X + 25, Y + 28, 1, CLR_WHITE);
        { fusil a peinture }
        GBox(Hps, X + 21, Y + 4, X + 25, Y + 12, CLR_RED, DRO_FILL);
        GBox(Hps, X + 22, Y + 13, X + 24, Y + 15, CLR_CYAN, DRO_FILL);
        GDisc(Hps, X + 27, Y + 11, 2, CLR_PALEGRAY);
        GLn(Hps, X + 27, Y + 11, X + 27, Y + 11, CLR_PINK);
        GLn(Hps, X + 21, Y + 8, X + 25, Y + 8, CLR_YELLOW);
        GBox(Hps, X + 19, Y + 2, X + 27, Y + 4, CLR_WHITE, DRO_FILL);
      End;
    IC_LORENZO :
      Begin
        { Lorenzo : ciel bleu, sol d'herbe et de terre, tuyau gris a droite,
          bloc a surprise jaune (boulon) en haut a gauche, clef de plombier
          doree ; Lorenzo (casquette sarcelle, chandail gris, salopette
          ocre) au milieu }
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_CYAN, DRO_FILL);
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 5, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 1, Y + 6, X + 30, Y + 7, CLR_GREEN, DRO_FILL);
        For K := 0 To 4 Do GLn(Hps, X + 3 + K * 6, Y + 2, X + 4 + K * 6, Y + 3, CLR_DARKRED);
        { tuyau gris }
        GBox(Hps, X + 22, Y + 8, X + 28, Y + 17, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 23, Y + 8, X + 23, Y + 17, CLR_WHITE);
        GLn(Hps, X + 27, Y + 8, X + 27, Y + 17, CLR_DARKGRAY);
        GBox(Hps, X + 20, Y + 18, X + 30, Y + 22, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 20, Y + 18, X + 30, Y + 22, CLR_BLACK, 0);
        GLn(Hps, X + 21, Y + 21, X + 29, Y + 21, CLR_WHITE);
        { bloc a surprise : jaune, boulon gris au centre }
        GBox(Hps, X + 3, Y + 21, X + 10, Y + 28, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 3, Y + 21, X + 10, Y + 28, CLR_BROWN, 0);
        GDisc(Hps, X + 6, Y + 24, 2, CLR_DARKGRAY);
        GDisc(Hps, X + 6, Y + 24, 0, CLR_WHITE);
        { clef de plombier doree }
        GDisc(Hps, X + 16, Y + 27, 2, CLR_YELLOW);
        GLn(Hps, X + 18, Y + 27, X + 24, Y + 27, CLR_YELLOW);
        GLn(Hps, X + 22, Y + 26, X + 22, Y + 25, CLR_YELLOW);
        GLn(Hps, X + 24, Y + 26, X + 24, Y + 25, CLR_YELLOW);
        { Lorenzo : bottes, salopette ocre, chandail gris, tete, casquette }
        GBox(Hps, X + 10, Y + 8, X + 12, Y + 9, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 15, Y + 8, X + 17, Y + 9, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 11, Y + 10, X + 16, Y + 13, CLR_BROWN, DRO_FILL);
        GLn(Hps, X + 13, Y + 10, X + 14, Y + 10, CLR_CYAN);
        GBox(Hps, X + 10, Y + 14, X + 17, Y + 17, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 12, Y + 14, X + 15, Y + 16, CLR_BROWN, DRO_FILL);
        GDisc(Hps, X + 12, Y + 15, 0, CLR_YELLOW);
        GDisc(Hps, X + 15, Y + 15, 0, CLR_YELLOW);
        GBox(Hps, X + 11, Y + 18, X + 16, Y + 21, CLR_YELLOW, DRO_FILL);
        GLn(Hps, X + 11, Y + 18, X + 11, Y + 21, CLR_BROWN);
        GDisc(Hps, X + 15, Y + 20, 0, CLR_BLACK);
        GBox(Hps, X + 10, Y + 22, X + 16, Y + 23, CLR_DARKCYAN, DRO_FILL);
        GLn(Hps, X + 16, Y + 22, X + 18, Y + 22, CLR_DARKCYAN);
        { bras leve vers la clef }
        GLn(Hps, X + 17, Y + 16, X + 19, Y + 19, CLR_PALEGRAY);
      End;
    IC_VIVEO :
      Begin
        { Viveo : ciel bleu, pelouse verte, maison (murs jaunes, toit rouge,
          porte brune, fenetre bleue), et devant elle un couple de Viveos
          (lui en bleu, elle en rose) surmonte d'un petit coeur rouge }
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_CYAN, DRO_FILL);
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 8, CLR_GREEN, DRO_FILL);
        { maison }
        GBox(Hps, X + 3, Y + 8, X + 16, Y + 18, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 3, Y + 8, X + 16, Y + 18, CLR_BROWN, 0);
        For K := 0 To 8 Do
          GLn(Hps, X + 1 + K, Y + 19 + K, X + 18 - K, Y + 19 + K, CLR_RED);
        GLn(Hps, X + 1, Y + 19, X + 9, Y + 27, CLR_DARKRED);
        GLn(Hps, X + 18, Y + 19, X + 10, Y + 27, CLR_DARKRED);
        GBox(Hps, X + 6, Y + 8, X + 9, Y + 14, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 11, Y + 12, X + 14, Y + 15, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 11, Y + 12, X + 14, Y + 15, CLR_WHITE, 0);
        { lui : jambes, corps bleu, tete }
        GLn(Hps, X + 20, Y + 3, X + 20, Y + 8, CLR_DARKBLUE);
        GLn(Hps, X + 22, Y + 3, X + 22, Y + 8, CLR_DARKBLUE);
        GBox(Hps, X + 19, Y + 9, X + 23, Y + 15, CLR_BLUE, DRO_FILL);
        GDisc(Hps, X + 21, Y + 18, 2, CLR_BROWN);
        GLn(Hps, X + 19, Y + 20, X + 23, Y + 20, CLR_BLACK);
        { elle : robe rose evasee, tete, cheveux longs }
        For K := 0 To 6 Do
          GLn(Hps, X + 26 - K Div 2, Y + 4 + K, X + 28 + K Div 2 - 3, Y + 4 + K, CLR_PINK);
        GLn(Hps, X + 25, Y + 11, X + 25, Y + 15, CLR_PINK);
        GLn(Hps, X + 26, Y + 11, X + 26, Y + 15, CLR_DARKPINK);
        GLn(Hps, X + 25, Y + 3, X + 25, Y + 4, CLR_BROWN);
        GLn(Hps, X + 27, Y + 3, X + 27, Y + 4, CLR_BROWN);
        GDisc(Hps, X + 26, Y + 18, 2, CLR_YELLOW);
        GLn(Hps, X + 24, Y + 15, X + 24, Y + 19, CLR_BROWN);
        GLn(Hps, X + 28, Y + 15, X + 28, Y + 19, CLR_BROWN);
        { coeur au-dessus du couple }
        GDisc(Hps, X + 22, Y + 25, 1, CLR_RED);
        GDisc(Hps, X + 25, Y + 25, 1, CLR_RED);
        GLn(Hps, X + 21, Y + 24, X + 26, Y + 24, CLR_RED);
        GLn(Hps, X + 22, Y + 23, X + 25, Y + 23, CLR_RED);
        GLn(Hps, X + 23, Y + 22, X + 24, Y + 22, CLR_RED);
      End;
    IC_IMPERIUM :
      Begin
        { Imperium : ocean bleu, continent vert aux collines brunes,
          ville fortifiee (remparts gris, deux tours, toits rouges),
          drapeau jaune sur la tour, couronne de laurier doree en haut }
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BLUE, DRO_FILL);
        GDisc(Hps, X + 15, Y + 12, 11, CLR_GREEN);
        GDisc(Hps, X + 8, Y + 17, 5, CLR_GREEN);
        GDisc(Hps, X + 23, Y + 8, 5, CLR_DARKGREEN);
        GDisc(Hps, X + 6, Y + 7, 3, CLR_BROWN);
        GBox(Hps, X + 9, Y + 6, X + 22, Y + 13, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 8, Y + 6, X + 11, Y + 17, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 20, Y + 6, X + 23, Y + 17, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 13, Y + 13, X + 18, Y + 15, CLR_RED, DRO_FILL);
        GBox(Hps, X + 14, Y + 6, X + 16, Y + 9, CLR_BROWN, DRO_FILL);
        GLn(Hps, X + 22, Y + 17, X + 22, Y + 22, CLR_BLACK);
        GBox(Hps, X + 23, Y + 19, X + 26, Y + 22, CLR_YELLOW, DRO_FILL);
        For K := 0 To 4 Do
        Begin
          GBox(Hps, X + 7 + K * 2, Y + 24 + K Div 2, X + 8 + K * 2, Y + 25 + K Div 2, CLR_YELLOW, DRO_FILL);
          GBox(Hps, X + 23 - K * 2, Y + 24 + K Div 2, X + 24 - K * 2, Y + 25 + K Div 2, CLR_YELLOW, DRO_FILL);
        End;
        GBox(Hps, X + 15, Y + 28, X + 16, Y + 29, CLR_YELLOW, DRO_FILL);
      End;
    IC_SMILING :
      Begin
        { Les Smilings : caverne brune, sol de terre en bas, sortie en
          arche lumineuse a droite, Smiling jaune souriant qui marche,
          un second sous son parachute blanc en haut a gauche }
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 3, Y + 7, X + 28, Y + 28, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 6, CLR_BROWN, DRO_FILL);
        GLn(Hps, X + 1, Y + 6, X + 30, Y + 6, CLR_YELLOW);
        GBox(Hps, X + 22, Y + 7, X + 28, Y + 17, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 24, Y + 7, X + 26, Y + 15, CLR_YELLOW, DRO_FILL);
        GDisc(Hps, X + 12, Y + 14, 4, CLR_YELLOW);
        GBox(Hps, X + 10, Y + 15, X + 10, Y + 15, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 13, Y + 15, X + 13, Y + 15, CLR_BLACK, DRO_FILL);
        GLn(Hps, X + 10, Y + 12, X + 13, Y + 12, CLR_BLACK);
        GLn(Hps, X + 11, Y + 10, X + 9, Y + 7, CLR_YELLOW);
        GLn(Hps, X + 13, Y + 10, X + 15, Y + 7, CLR_YELLOW);
        GDisc(Hps, X + 8, Y + 25, 4, CLR_WHITE);
        GBox(Hps, X + 4, Y + 21, X + 12, Y + 24, CLR_DARKGRAY, DRO_FILL);
        GLn(Hps, X + 4, Y + 24, X + 8, Y + 20, CLR_WHITE);
        GLn(Hps, X + 12, Y + 24, X + 8, Y + 20, CLR_WHITE);
        GDisc(Hps, X + 8, Y + 19, 2, CLR_YELLOW);
      End;
    IC_ZOO :
      Begin
        { Mon Zoo : ciel bleu, herbe de savane, cloture de bois brune
          au premier plan, girafe jaune tachetee de brun au long cou,
          arbre vert (acacia) a droite }
        GBox(Hps, X + 1, Y + 12, X + 30, Y + 30, CLR_CYAN, DRO_FILL);
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 12, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 24, Y + 12, X + 25, Y + 22, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 19, Y + 21, X + 30, Y + 25, CLR_DARKGREEN, DRO_FILL);
        GBox(Hps, X + 7, Y + 9, X + 17, Y + 15, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 8, Y + 4, X + 9, Y + 9, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 15, Y + 4, X + 16, Y + 9, CLR_YELLOW, DRO_FILL);
        For K := 0 To 9 Do GBox(Hps, X + 14 + K Div 3, Y + 15 + K, X + 16 + K Div 3, Y + 16 + K, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 16, Y + 24, X + 21, Y + 27, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 17, Y + 28, X + 17, Y + 29, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 19, Y + 28, X + 19, Y + 29, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 18, Y + 26, X + 18, Y + 26, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 9, Y + 12, X + 10, Y + 13, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 12, Y + 10, X + 13, Y + 11, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 14, Y + 13, X + 15, Y + 14, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 15, Y + 18, X + 16, Y + 19, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 16, Y + 21, X + 17, Y + 22, CLR_BROWN, DRO_FILL);
        GLn(Hps, X + 7, Y + 14, X + 5, Y + 10, CLR_BROWN);
        For K := 0 To 4 Do GBox(Hps, X + 2 + K * 6, Y + 1, X + 3 + K * 6, Y + 7, CLR_DARKRED, DRO_FILL);
        GBox(Hps, X + 1, Y + 5, X + 30, Y + 5, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 1, Y + 3, X + 30, Y + 3, CLR_BROWN, DRO_FILL);
      End;
    IC_GLOBULE :
      Begin
        { Globule blanc : paroi rose d'un vaisseau, globule blanc a bouche
          ouverte vers la droite, virus vert devant lui }
        GBox(Hps, X + 1, Y + 3, X + 30, Y + 28, CLR_PINK, DRO_FILL);
        GBox(Hps, X + 1, Y + 3, X + 30, Y + 6, CLR_DARKPINK, DRO_FILL);
        GBox(Hps, X + 1, Y + 25, X + 30, Y + 28, CLR_DARKPINK, DRO_FILL);
        GDisc(Hps, X + 12, Y + 16, 9, CLR_DARKGRAY);
        GDisc(Hps, X + 12, Y + 16, 8, CLR_WHITE);
        GDisc(Hps, X + 10, Y + 15, 3, CLR_PALEGRAY);
        For K := 0 To 7 Do GLn(Hps, X + 13 + K, Y + 16 - (K + 1) * 6 Div 8, X + 13 + K, Y + 16 + (K + 1) * 6 Div 8, CLR_PINK);
        GBox(Hps, X + 11, Y + 20, X + 12, Y + 21, CLR_BLACK, DRO_FILL);
        GDisc(Hps, X + 25, Y + 16, 3, CLR_DARKGREEN);
        GLn(Hps, X + 21, Y + 16, X + 29, Y + 16, CLR_DARKGREEN); GLn(Hps, X + 25, Y + 12, X + 25, Y + 20, CLR_DARKGREEN);
        GLn(Hps, X + 22, Y + 13, X + 28, Y + 19, CLR_DARKGREEN); GLn(Hps, X + 22, Y + 19, X + 28, Y + 13, CLR_DARKGREEN);
        GDisc(Hps, X + 25, Y + 16, 2, CLR_GREEN);
      End;
    IC_TELEGRAM :
      Begin
        { Messagerie Telegram : bulle de conversation cyan et avion de
          papier blanc qui s'envole en haut a droite, trace pointillee }
        FBox(Hps, X + 1, Y + 8, X + 20, Y + 24, CLR_CYAN, CLR_BLACK);
        GLn(Hps, X + 4, Y + 8, X + 2, Y + 3, CLR_BLACK);
        GLn(Hps, X + 2, Y + 3, X + 9, Y + 8, CLR_BLACK);
        GLn(Hps, X + 4, Y + 8, X + 8, Y + 8, CLR_CYAN);
        GLn(Hps, X + 4, Y + 13, X + 12, Y + 13, CLR_DARKBLUE);
        GLn(Hps, X + 4, Y + 17, X + 10, Y + 17, CLR_DARKBLUE);
        For K := 0 To 10 Do
          GLn(Hps, X + 30, Y + 29, X + 10 + K, Y + 22 - (K * 9) Div 10, CLR_WHITE);
        For K := 6 To 10 Do
          GLn(Hps, X + 30, Y + 29, X + 10 + K, Y + 22 - (K * 9) Div 10, CLR_PALEGRAY);
        GLn(Hps, X + 30, Y + 29, X + 10, Y + 22, CLR_DARKBLUE);
        GLn(Hps, X + 30, Y + 29, X + 20, Y + 13, CLR_DARKBLUE);
        GLn(Hps, X + 10, Y + 22, X + 20, Y + 13, CLR_DARKBLUE);
        GLn(Hps, X + 30, Y + 29, X + 16, Y + 18, CLR_DARKBLUE);
        For K := 0 To 2 Do GDisc(Hps, X + 21 + K * 3, Y + 6 + K * 2, 0, CLR_DARKGRAY);
      End;
    IC_TCPCFG :
      Begin
        { carnet blanc a spirale avec onglet cyan, reseau bleu : trois
          ordinateurs relies a un concentrateur, paquet rouge sur un lien }
        FBox(Hps, X + 5, Y + 2, X + 27, Y + 29, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 27, Y + 20, X + 30, Y + 25, CLR_CYAN, DRO_FILL);
        For K := 0 To 5 Do
          GLn(Hps, X + 2, Y + 5 + K * 4, X + 7, Y + 5 + K * 4, CLR_DARKGRAY);
        GLn(Hps, X + 11, Y + 23, X + 16, Y + 15, CLR_DARKBLUE);
        GLn(Hps, X + 22, Y + 23, X + 16, Y + 15, CLR_DARKBLUE);
        GLn(Hps, X + 16, Y + 15, X + 16, Y + 8, CLR_DARKBLUE);
        FBox(Hps, X + 8, Y + 22, X + 14, Y + 27, CLR_CYAN, CLR_BLACK);
        FBox(Hps, X + 19, Y + 22, X + 25, Y + 27, CLR_CYAN, CLR_BLACK);
        FBox(Hps, X + 13, Y + 4, X + 19, Y + 9, CLR_CYAN, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 15, 2, CLR_BLUE);
        GDisc(Hps, X + 19, Y + 19, 1, CLR_RED);
      End;
    IC_MAITMOTS :
      Begin
        { Maitre des mots : coin de grille (cases MT rouge, MD rose, LT
          bleue), mot MOT en lettres jaunes, chevalet de bois en bas }
        FBox(Hps, X + 1, Y + 11, X + 30, Y + 30, CLR_WHITE, CLR_BLACK);
        For K := 1 To 4 Do GLn(Hps, X + 1 + K * 6, Y + 12, X + 1 + K * 6, Y + 29, CLR_PALEGRAY);
        For K := 1 To 2 Do GLn(Hps, X + 2, Y + 11 + K * 6, X + 29, Y + 11 + K * 6, CLR_PALEGRAY);
        GBox(Hps, X + 2, Y + 25, X + 6, Y + 29, CLR_RED, DRO_FILL);
        GBox(Hps, X + 20, Y + 25, X + 24, Y + 29, CLR_PINK, DRO_FILL);
        GBox(Hps, X + 26, Y + 12, X + 29, Y + 16, CLR_BLUE, DRO_FILL);
        For K := 0 To 2 Do FBox(Hps, X + 4 + K * 8, Y + 17, X + 10 + K * 8, Y + 24, CLR_YELLOW, CLR_BROWN);
        GLn(Hps, X + 5, Y + 18, X + 5, Y + 23, CLR_BLACK); GLn(Hps, X + 9, Y + 18, X + 9, Y + 23, CLR_BLACK);
        GLn(Hps, X + 5, Y + 23, X + 7, Y + 21, CLR_BLACK); GLn(Hps, X + 7, Y + 21, X + 9, Y + 23, CLR_BLACK);
        FBox(Hps, X + 14, Y + 18, X + 16, Y + 23, CLR_YELLOW, CLR_BLACK);
        GLn(Hps, X + 21, Y + 23, X + 25, Y + 23, CLR_BLACK); GLn(Hps, X + 23, Y + 23, X + 23, Y + 18, CLR_BLACK);
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 4, CLR_BROWN, DRO_FILL);
        For K := 0 To 4 Do FBox(Hps, X + 2 + K * 6, Y + 4, X + 6 + K * 6, Y + 9, CLR_YELLOW, CLR_BROWN);
      End;
    IC_CHARS :
      Begin
        { Bataille de chars : mur de briques rouges en bas a gauche, char
          jaune vu de dessus (chenilles grises, tourelle, canon vers le
          haut), obus blanc au-dessus du canon }
        GBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BLACK, DRO_FILL);
        For K := 0 To 2 Do
        Begin
          GBox(Hps, X + 1, Y + 2 + K * 4, X + 9, Y + 4 + K * 4, CLR_RED, DRO_FILL);
          GLn(Hps, X + 4 + (K Mod 2) * 2, Y + 2 + K * 4, X + 4 + (K Mod 2) * 2, Y + 4 + K * 4, CLR_PALEGRAY);
        End;
        GBox(Hps, X + 11, Y + 4, X + 14, Y + 21, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 25, Y + 4, X + 28, Y + 21, CLR_DARKGRAY, DRO_FILL);
        For K := 0 To 5 Do
        Begin
          GLn(Hps, X + 11, Y + 5 + K * 3, X + 14, Y + 5 + K * 3, CLR_BLACK);
          GLn(Hps, X + 25, Y + 5 + K * 3, X + 28, Y + 5 + K * 3, CLR_BLACK);
        End;
        FBox(Hps, X + 15, Y + 6, X + 24, Y + 19, CLR_YELLOW, CLR_BROWN);
        GDisc(Hps, X + 19, Y + 12, 3, CLR_BROWN);
        GBox(Hps, X + 19, Y + 15, X + 20, Y + 25, CLR_BROWN, DRO_FILL);
        GBox(Hps, X + 19, Y + 28, X + 20, Y + 29, CLR_WHITE, DRO_FILL);
      End;
    IC_VOITURE :
      Begin
        { Test de conduite : volant vu du siege (jante noire, route grise
          et ciel bleu dans la jante, trois branches, moyeu rouge, repere rouge
          en haut de la jante) }
        GDisc(Hps, X + 16, Y + 15, 14, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 15, 12, CLR_DARKGRAY);
        GDisc(Hps, X + 16, Y + 15, 10, CLR_CYAN);
        GBox(Hps, X + 9, Y + 9, X + 23, Y + 13, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 5, Y + 14, X + 27, Y + 16, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 15, Y + 3, X + 17, Y + 15, CLR_BLACK, DRO_FILL);
        GDisc(Hps, X + 16, Y + 15, 4, CLR_DARKGRAY);
        GDisc(Hps, X + 16, Y + 15, 2, CLR_RED);
        GBox(Hps, X + 15, Y + 27, X + 17, Y + 29, CLR_RED, DRO_FILL);
      End;
    IC_FLIGHT :
      Begin
        { Flight : avion blanc vu de dessus, le nez en haut, dans un ciel
          bleu au-dessus d'une bande de terrain verte ; verriere bleue, feux
          de position rouge (aile gauche) et vert (aile droite) }
        FBox(Hps, X + 2, Y + 3, X + 29, Y + 29, CLR_CYAN, CLR_BLACK);
        GBox(Hps, X + 3, Y + 4, X + 28, Y + 7, CLR_DARKGREEN, DRO_FILL);
        GBox(Hps, X + 3, Y + 8, X + 28, Y + 8, CLR_GREEN, DRO_FILL);
        FBox(Hps, X + 5, Y + 17, X + 26, Y + 20, CLR_WHITE, CLR_DARKGRAY);
        FBox(Hps, X + 11, Y + 8, X + 20, Y + 10, CLR_WHITE, CLR_DARKGRAY);
        FBox(Hps, X + 14, Y + 7, X + 17, Y + 26, CLR_WHITE, CLR_DARKGRAY);
        GBox(Hps, X + 15, Y + 27, X + 16, Y + 27, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 15, Y + 21, X + 16, Y + 24, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 5, Y + 18, X + 6, Y + 19, CLR_RED, DRO_FILL);
        GBox(Hps, X + 25, Y + 18, X + 26, Y + 19, CLR_GREEN, DRO_FILL);
      End;
    IC_STORMVW :
      Begin
        { StormView : ecran de radar rond (fond noir, anneaux verts, ligne de
          balayage) avec un orage en couleurs (vert, jaune, rouge) }
        GDisc(Hps, X + 16, Y + 16, 13, CLR_DARKGRAY);
        GDisc(Hps, X + 16, Y + 16, 12, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 16, 9, CLR_DARKGREEN);
        GDisc(Hps, X + 16, Y + 16, 8, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 16, 5, CLR_DARKGREEN);
        GDisc(Hps, X + 16, Y + 16, 4, CLR_BLACK);
        GLn(Hps, X + 4, Y + 16, X + 28, Y + 16, CLR_DARKGREEN);
        GLn(Hps, X + 16, Y + 4, X + 16, Y + 28, CLR_DARKGREEN);
        GDisc(Hps, X + 21, Y + 20, 4, CLR_GREEN);
        GDisc(Hps, X + 22, Y + 21, 2, CLR_YELLOW);
        GBox(Hps, X + 22, Y + 21, X + 23, Y + 22, CLR_RED, DRO_FILL);
        GLn(Hps, X + 16, Y + 16, X + 25, Y + 25, CLR_GREEN);
      End;
    IC_TEMP :
      Begin
        { Statistiques de temperature : graphique en colonnes colorees du
          froid au chaud sur fond blanc et thermometre a bulbe rouge }
        FBox(Hps, X + 2, Y + 3, X + 22, Y + 26, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 4, Y + 10, X + 20, Y + 10, CLR_DARKGRAY);
        GBox(Hps, X + 5, Y + 6, X + 7, Y + 10, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 9, Y + 10, X + 11, Y + 14, CLR_CYAN, DRO_FILL);
        GBox(Hps, X + 13, Y + 10, X + 15, Y + 20, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 17, Y + 10, X + 19, Y + 23, CLR_RED, DRO_FILL);
        FBox(Hps, X + 24, Y + 8, X + 28, Y + 29, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 26, Y + 6, X + 26, Y + 22, CLR_RED, DRO_FILL);
        GDisc(Hps, X + 26, Y + 6, 3, CLR_BLACK);
        GDisc(Hps, X + 26, Y + 6, 2, CLR_RED);
      End;
    IC_GAMESTAT :
      Begin
        { Statistiques de jeu : graphique a barres sur fond blanc, medaille
          d'or en haut a droite }
        FBox(Hps, X + 2, Y + 3, X + 29, Y + 26, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 5, Y + 6, X + 26, Y + 6, CLR_DARKGRAY); GLn(Hps, X + 5, Y + 6, X + 5, Y + 23, CLR_DARKGRAY);
        GBox(Hps, X + 7, Y + 7, X + 10, Y + 13, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 12, Y + 7, X + 15, Y + 18, CLR_RED, DRO_FILL);
        GBox(Hps, X + 17, Y + 7, X + 20, Y + 15, CLR_DARKGREEN, DRO_FILL);
        GBox(Hps, X + 22, Y + 7, X + 25, Y + 11, CLR_DARKCYAN, DRO_FILL);
        GLn(Hps, X + 21, Y + 30, X + 24, Y + 24, CLR_BLUE); GLn(Hps, X + 27, Y + 30, X + 24, Y + 24, CLR_RED);
        GDisc(Hps, X + 24, Y + 21, 5, CLR_BROWN);
        GDisc(Hps, X + 24, Y + 21, 4, CLR_YELLOW);
        GDisc(Hps, X + 23, Y + 22, 1, CLR_WHITE);
      End;
    IC_CONVVID :
      Begin
        { convertisseur video : pellicule du haut (source, images bleues),
          fleche jaune de conversion, pellicule du bas (resultat, images
          rouge, jaune et verte) ; perforations blanches }
        FBox(Hps, X + 1, Y + 20, X + 30, Y + 29, CLR_BLACK, CLR_BLACK);
        FBox(Hps, X + 1, Y + 2, X + 30, Y + 11, CLR_BLACK, CLR_BLACK);
        For K := 0 To 6 Do
        Begin
          GBox(Hps, X + 3 + K * 4, Y + 27, X + 4 + K * 4, Y + 28, CLR_WHITE, DRO_FILL);
          GBox(Hps, X + 3 + K * 4, Y + 21, X + 4 + K * 4, Y + 22, CLR_WHITE, DRO_FILL);
          GBox(Hps, X + 3 + K * 4, Y + 9, X + 4 + K * 4, Y + 10, CLR_WHITE, DRO_FILL);
          GBox(Hps, X + 3 + K * 4, Y + 3, X + 4 + K * 4, Y + 4, CLR_WHITE, DRO_FILL);
        End;
        GBox(Hps, X + 3, Y + 23, X + 10, Y + 26, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 12, Y + 23, X + 19, Y + 26, CLR_CYAN, DRO_FILL);
        GBox(Hps, X + 21, Y + 23, X + 28, Y + 26, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 3, Y + 5, X + 10, Y + 8, CLR_RED, DRO_FILL);
        GBox(Hps, X + 12, Y + 5, X + 19, Y + 8, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 21, Y + 5, X + 28, Y + 8, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 14, Y + 17, X + 17, Y + 19, CLR_YELLOW, DRO_FILL);
        For K := 0 To 4 Do
          GLn(Hps, X + 11 + K, Y + 16 - K, X + 20 - K, Y + 16 - K, CLR_YELLOW);
      End;
    IC_VIDPLAY :
      Begin
        { visionneuse video : moniteur gris sur son pied, ecran bleu fonce
          avec le triangle blanc de lecture, temoin vert allume }
        GBox(Hps, X + 10, Y + 1, X + 21, Y + 3, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 14, Y + 3, X + 17, Y + 6, CLR_DARKGRAY, DRO_FILL);
        FBox(Hps, X + 1, Y + 6, X + 30, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X + 4, Y + 10, X + 27, Y + 26, CLR_DARKBLUE, CLR_BLACK);
        For K := 0 To 6 Do
          GLn(Hps, X + 12 + K, Y + 12 + K, X + 12 + K, Y + 24 - K, CLR_WHITE);
        GBox(Hps, X + 25, Y + 7, X + 27, Y + 8, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 4, Y + 7, X + 9, Y + 8, CLR_DARKGRAY, DRO_FILL);
      End;
    IC_DBMETER :
      Begin
        { sonometre : micro en boule au bout d'un col, boitier gris fonce,
          afficheur vert sombre avec des barres de niveau vertes, jaune et
          rouge, deux boutons }
        GLn(Hps, X + 16, Y + 24, X + 16, Y + 22, CLR_DARKGRAY);
        GDisc(Hps, X + 16, Y + 27, 4, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 27, 3, CLR_PALEGRAY);
        GDisc(Hps, X + 15, Y + 28, 1, CLR_WHITE);
        FBox(Hps, X + 7, Y + 1, X + 25, Y + 22, CLR_DARKGRAY, CLR_BLACK);
        FBox(Hps, X + 9, Y + 9, X + 23, Y + 20, CLR_DARKGREEN, CLR_BLACK);
        GBox(Hps, X + 11, Y + 11, X + 12, Y + 13, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 14, Y + 11, X + 15, Y + 15, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 17, Y + 11, X + 18, Y + 17, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 20, Y + 11, X + 21, Y + 18, CLR_RED, DRO_FILL);
        GBox(Hps, X + 10, Y + 4, X + 13, Y + 6, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 19, Y + 4, X + 22, Y + 6, CLR_RED, DRO_FILL);
      End;
    IC_GRAVEUR :
      Begin
        { disque argente (bord noir, anneaux cyan et magenta, trou
          central) et flamme orange et jaune en bas a droite }
        GDisc(Hps, X + 13, Y + 18, 12, CLR_BLACK);
        GDisc(Hps, X + 13, Y + 18, 11, CLR_PALEGRAY);
        GDisc(Hps, X + 13, Y + 18, 9, CLR_CYAN);
        GDisc(Hps, X + 13, Y + 18, 7, CLR_PALEGRAY);
        GDisc(Hps, X + 13, Y + 18, 5, CLR_PINK);
        GDisc(Hps, X + 13, Y + 18, 3, CLR_WHITE);
        GDisc(Hps, X + 13, Y + 18, 1, CLR_BLACK);
        GDisc(Hps, X + 24, Y + 6, 6, CLR_RED);
        GDisc(Hps, X + 24, Y + 6, 4, CLR_YELLOW);
        GLn(Hps, X + 24, Y + 12, X + 24, Y + 15, CLR_RED);
        GLn(Hps, X + 21, Y + 11, X + 20, Y + 13, CLR_RED);
        GLn(Hps, X + 27, Y + 11, X + 28, Y + 13, CLR_RED);
        GDisc(Hps, X + 24, Y + 5, 2, CLR_WHITE);
      End;
    IC_CAMERA :
      Begin
        { camera USB : pied gris, boitier noir arrondi, objectif bleu
          avec reflet blanc, temoin vert allume }
        GBox(Hps, X + 9, Y + 3, X + 22, Y + 5, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 14, Y + 5, X + 17, Y + 10, CLR_DARKGRAY, DRO_FILL);
        GDisc(Hps, X + 16, Y + 19, 11, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 19, 10, CLR_DARKGRAY);
        GDisc(Hps, X + 16, Y + 19, 7, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 19, 5, CLR_DARKBLUE);
        GDisc(Hps, X + 16, Y + 19, 3, CLR_BLUE);
        GDisc(Hps, X + 14, Y + 21, 1, CLR_WHITE);
        GDisc(Hps, X + 24, Y + 26, 1, CLR_GREEN);
      End;
    IC_QBASIC :
      Begin
        { ecran bleu de l'editeur : barre de menus grise, lignes de code
          blanches et jaunes }
        FBox(Hps, X + 1, Y + 3, X + 30, Y + 28, CLR_DARKBLUE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 24, X + 29, Y + 27, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 4, Y + 20, X + 16, Y + 20, CLR_WHITE);
        GLn(Hps, X + 4, Y + 17, X + 22, Y + 17, CLR_YELLOW);
        GLn(Hps, X + 7, Y + 14, X + 20, Y + 14, CLR_WHITE);
        GLn(Hps, X + 7, Y + 11, X + 18, Y + 11, CLR_WHITE);
        GLn(Hps, X + 4, Y + 8, X + 12, Y + 8, CLR_YELLOW);
        GBox(Hps, X + 2, Y + 4, X + 29, Y + 5, CLR_CYAN, DRO_FILL);
      End;
    IC_CSDEV :
      Begin
        { fenetre d'editeur (titre bleu, lignes de code colorees) et
          pastille violette portant le diese de C# }
        FBox(Hps, X + 1, Y + 6, X + 22, Y + 28, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 24, X + 21, Y + 27, CLR_DARKBLUE, DRO_FILL);
        GLn(Hps, X + 4, Y + 20, X + 12, Y + 20, CLR_BLUE);
        GLn(Hps, X + 6, Y + 17, X + 18, Y + 17, CLR_BLACK);
        GLn(Hps, X + 6, Y + 14, X + 14, Y + 14, CLR_DARKRED);
        GLn(Hps, X + 6, Y + 11, X + 16, Y + 11, CLR_DARKGREEN);
        GLn(Hps, X + 4, Y + 8, X + 8, Y + 8, CLR_BLUE);
        GDisc(Hps, X + 22, Y + 9, 8, CLR_BLACK);
        GDisc(Hps, X + 22, Y + 9, 7, CLR_DARKPINK);
        GLn(Hps, X + 20, Y + 4, X + 21, Y + 14, CLR_WHITE);
        GLn(Hps, X + 23, Y + 4, X + 24, Y + 14, CLR_WHITE);
        GLn(Hps, X + 17, Y + 11, X + 27, Y + 11, CLR_WHITE);
        GLn(Hps, X + 17, Y + 7, X + 27, Y + 7, CLR_WHITE);
      End;
    IC_NODEDEV :
      Begin
        { hexagone a pointe en haut (logo de Node.js) rempli ligne par
          ligne : bord vert fonce, interieur vert ; lettres JS en blanc }
        For K := -14 To 14 Do
        Begin
          If Abs(K) <= 7 Then R := 13 Else R := (13 * (14 - Abs(K))) Div 7;
          GLn(Hps, X + 16 - R, Y + 16 + K, X + 16 + R, Y + 16 + K, CLR_DARKGREEN);
          If (Abs(K) <= 12) Then
          Begin
            If Abs(K) <= 6 Then C := 11 Else C := (11 * (13 - Abs(K))) Div 7;
            If C > 0 Then GLn(Hps, X + 16 - C, Y + 16 + K, X + 16 + C, Y + 16 + K, CLR_GREEN);
          End;
        End;
        { J }
        GBox(Hps, X + 11, Y + 10, X + 12, Y + 21, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 7, Y + 10, X + 12, Y + 11, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 7, Y + 10, X + 8, Y + 13, CLR_WHITE, DRO_FILL);
        { S }
        GBox(Hps, X + 16, Y + 20, X + 23, Y + 21, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 16, Y + 15, X + 17, Y + 21, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 16, Y + 15, X + 23, Y + 16, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 22, Y + 10, X + 23, Y + 16, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 16, Y + 10, X + 23, Y + 11, CLR_WHITE, DRO_FILL);
      End;
    IC_ZGREP :
      Begin
        { deux pages de texte decalees, loupe dont le verre montre une
          ligne trouvee (surlignee en jaune) }
        FBox(Hps, X + 6, Y + 10, X + 24, Y + 30, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X + 1, Y + 6, X + 19, Y + 26, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 4, Y + 22, X + 15, Y + 22, CLR_DARKGRAY);
        GLn(Hps, X + 4, Y + 19, X + 13, Y + 19, CLR_DARKGRAY);
        GLn(Hps, X + 4, Y + 16, X + 15, Y + 16, CLR_DARKGRAY);
        GLn(Hps, X + 4, Y + 10, X + 9, Y + 10, CLR_DARKGRAY);
        GLn(Hps, X + 19, Y + 7, X + 28, Y + 1, CLR_DARKBLUE);
        GLn(Hps, X + 20, Y + 8, X + 29, Y + 2, CLR_DARKBLUE);
        GLn(Hps, X + 19, Y + 8, X + 28, Y + 2, CLR_DARKBLUE);
        GDisc(Hps, X + 15, Y + 11, 7, CLR_BLACK);
        GDisc(Hps, X + 15, Y + 11, 6, CLR_CYAN);
        GBox(Hps, X + 10, Y + 10, X + 20, Y + 12, CLR_YELLOW, DRO_FILL);
        GLn(Hps, X + 11, Y + 11, X + 19, Y + 11, CLR_BLACK);
      End;
    IC_CALENDAR :
      Begin
        { page de calendrier : bandeau rouge a deux spirales, grille des
          jours (4 rangees de 5), le jour courant en bleu }
        FBox(Hps, X + 2, Y + 1, X + 29, Y + 27, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 3, Y + 21, X + 28, Y + 26, CLR_RED, DRO_FILL);
        GBox(Hps, X + 8, Y + 24, X + 9, Y + 30, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 22, Y + 24, X + 23, Y + 30, CLR_DARKGRAY, DRO_FILL);
        For K := 0 To 4 Do
          For R := 0 To 3 Do
            GBox(Hps, X + 5 + K * 5, Y + 4 + R * 4, X + 7 + K * 5, Y + 5 + R * 4, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 14, Y + 7, X + 18, Y + 10, CLR_BLUE, DRO_FILL);
      End;
    IC_HORLOGE :
      Begin
        { cadran rond : bord noir, fond blanc, graduations de 12, 3, 6 et
          9 heures, aiguilles noires (10 h 10) et trotteuse rouge }
        GDisc(Hps, X + 16, Y + 16, 14, CLR_BLACK);
        GDisc(Hps, X + 16, Y + 16, 12, CLR_WHITE);
        GBox(Hps, X + 15, Y + 25, X + 16, Y + 27, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 15, Y + 5, X + 16, Y + 7, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 5, Y + 15, X + 7, Y + 16, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 25, Y + 15, X + 27, Y + 16, CLR_BLACK, DRO_FILL);
        GLn(Hps, X + 16, Y + 16, X + 10, Y + 20, CLR_BLACK);
        GLn(Hps, X + 16, Y + 17, X + 10, Y + 21, CLR_BLACK);
        GLn(Hps, X + 16, Y + 16, X + 23, Y + 23, CLR_BLACK);
        GLn(Hps, X + 16, Y + 16, X + 19, Y + 7, CLR_RED);
        GDisc(Hps, X + 16, Y + 16, 1, CLR_RED);
      End;
    IC_ZPSHELL :
      Begin
        { console : cadre gris, ecran bleu fonce, chevron > gris clair
          et curseur souligne }
        FBox(Hps, X + 1, Y + 4, X + 30, Y + 28, CLR_DARKBLUE, CLR_PALEGRAY);
        GBox(Hps, X + 2, Y + 25, X + 29, Y + 27, CLR_DARKGRAY, DRO_FILL);
        GLn(Hps, X + 5, Y + 20, X + 11, Y + 15, CLR_PALEGRAY);
        GLn(Hps, X + 6, Y + 20, X + 12, Y + 15, CLR_PALEGRAY);
        GLn(Hps, X + 11, Y + 15, X + 5, Y + 10, CLR_PALEGRAY);
        GLn(Hps, X + 12, Y + 15, X + 6, Y + 10, CLR_PALEGRAY);
        GBox(Hps, X + 15, Y + 9, X + 24, Y + 10, CLR_WHITE, DRO_FILL);
      End;
    IC_WINOS2WIN, IC_WINOS2FS :
      Begin
        If Icon = IC_WINOS2FS Then
        Begin
          { moniteur : bord noir, ecran noir, pied gris ; la petite
            fenetre de WIN-OS/2 occupe l'ecran }
          FBox(Hps, X + 1, Y + 6, X + 30, Y + 30, CLR_BLACK, CLR_DARKGRAY);
          GBox(Hps, X + 12, Y + 3, X + 19, Y + 5, CLR_PALEGRAY, DRO_FILL);
          GBox(Hps, X + 7, Y + 1, X + 24, Y + 2, CLR_PALEGRAY, DRO_FILL);
          R := 3;
        End
        Else R := 0;
        { fenetre blanche a bord noir, titre bleu fonce avec deux cases
          grises, barre de menus grise, deux icones de groupe }
        FBox(Hps, X + 2 + R, Y + 3 + R * 2, X + 29 - R, Y + 28, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 3 + R, Y + 24, X + 28 - R, Y + 27 - R Div 3, CLR_DARKBLUE, DRO_FILL);
        GBox(Hps, X + 4 + R, Y + 25, X + 6 + R, Y + 26 - R Div 3, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 25 - R, Y + 25, X + 27 - R, Y + 26 - R Div 3, CLR_PALEGRAY, DRO_FILL);
        GBox(Hps, X + 3 + R, Y + 20, X + 28 - R, Y + 23, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 3 + R, Y + 20, X + 28 - R, Y + 20, CLR_BLACK);
        GLn(Hps, X + 5 + R, Y + 22, X + 9 + R, Y + 22, CLR_BLACK);
        GLn(Hps, X + 12 + R, Y + 22, X + 16 + R, Y + 22, CLR_BLACK);
        FBox(Hps, X + 6 + R, Y + 9 + R, X + 12 + R, Y + 15 + R Div 2, CLR_YELLOW, CLR_BLACK);
        FBox(Hps, X + 17, Y + 9 + R, X + 23, Y + 15 + R Div 2, CLR_CYAN, CLR_BLACK);
        GLn(Hps, X + 6 + R, Y + 6 + R, X + 12 + R, Y + 6 + R, CLR_DARKGRAY);
        GLn(Hps, X + 17, Y + 6 + R, X + 23, Y + 6 + R, CLR_DARKGRAY);
      End;
    IC_BASH :
      Begin
        { ecran de terminal : cadre gris, ecran noir, invite verte $_ }
        FBox(Hps, X + 1, Y + 4, X + 30, Y + 28, CLR_BLACK, CLR_PALEGRAY);
        GBox(Hps, X + 2, Y + 25, X + 29, Y + 27, CLR_DARKGRAY, DRO_FILL);
        GText(Hps, X + 5, Y + 9, '$', CLR_GREEN, CLR_BLACK);
        GBox(Hps, X + 15, Y + 9, X + 22, Y + 10, CLR_GREEN, DRO_FILL);
      End;
    IC_HEXEDIT :
      Begin
        { page : colonne d'adresses grise, octets en blocs bleus par
          paires, colonne de texte, un octet en jaune }
        FBox(Hps, X + 1, Y + 2, X + 30, Y + 29, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 24, X + 29, Y + 28, CLR_DARKBLUE, DRO_FILL);
        For R := 0 To 4 Do
        Begin
          GBox(Hps, X + 3, Y + 4 + R * 4, X + 5, Y + 5 + R * 4, CLR_DARKGRAY, DRO_FILL);
          For K := 0 To 2 Do
            GBox(Hps, X + 8 + K * 5, Y + 4 + R * 4, X + 11 + K * 5, Y + 5 + R * 4, CLR_BLUE, DRO_FILL);
          GBox(Hps, X + 24, Y + 4 + R * 4, X + 28, Y + 5 + R * 4, CLR_DARKGREEN, DRO_FILL);
        End;
        GBox(Hps, X + 12, Y + 11, X + 17, Y + 14, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 13, Y + 12, X + 16, Y + 13, CLR_BLUE, DRO_FILL);
      End;
    IC_TORRENT :
      Begin
        { trois pairs (disques bleus) relies en triangle, fleche verte
          qui descend vers un plateau gris }
        GLn(Hps, X + 5, Y + 26, X + 26, Y + 26, CLR_DARKGRAY);
        GLn(Hps, X + 5, Y + 26, X + 15, Y + 19, CLR_DARKGRAY);
        GLn(Hps, X + 26, Y + 26, X + 16, Y + 19, CLR_DARKGRAY);
        GDisc(Hps, X + 5, Y + 26, 4, CLR_BLACK);
        GDisc(Hps, X + 5, Y + 26, 3, CLR_BLUE);
        GDisc(Hps, X + 26, Y + 26, 4, CLR_BLACK);
        GDisc(Hps, X + 26, Y + 26, 3, CLR_BLUE);
        GDisc(Hps, X + 15, Y + 19, 4, CLR_BLACK);
        GDisc(Hps, X + 15, Y + 19, 3, CLR_CYAN);
        GBox(Hps, X + 13, Y + 10, X + 18, Y + 15, CLR_GREEN, DRO_FILL);
        GLn(Hps, X + 8, Y + 10, X + 23, Y + 10, CLR_DARKGREEN);
        GLn(Hps, X + 9, Y + 9, X + 22, Y + 9, CLR_GREEN);
        GLn(Hps, X + 10, Y + 8, X + 21, Y + 8, CLR_GREEN);
        GLn(Hps, X + 11, Y + 7, X + 20, Y + 7, CLR_GREEN);
        GLn(Hps, X + 12, Y + 6, X + 19, Y + 6, CLR_GREEN);
        GLn(Hps, X + 13, Y + 5, X + 18, Y + 5, CLR_GREEN);
        GLn(Hps, X + 14, Y + 4, X + 17, Y + 4, CLR_DARKGREEN);
        FBox(Hps, X + 2, Y + 0, X + 29, Y + 3, CLR_PALEGRAY, CLR_BLACK);
      End;
    IC_CLEORIUM :
      Begin
        { cadenas : anse grise, corps jaune, trou de serrure noir }
        GBox(Hps, X + 9, Y + 16, X + 23, Y + 29, CLR_DARKGRAY, DRO_OUTLINE);
        GBox(Hps, X + 10, Y + 17, X + 22, Y + 28, CLR_DARKGRAY, DRO_OUTLINE);
        GBox(Hps, X + 11, Y + 18, X + 21, Y + 27, CLR_PALEGRAY, DRO_OUTLINE);
        FBox(Hps, X + 5, Y + 2, X + 27, Y + 18, CLR_YELLOW, CLR_BLACK);
        GLn(Hps, X + 6, Y + 16, X + 26, Y + 16, CLR_WHITE);
        GLn(Hps, X + 6, Y + 3, X + 26, Y + 3, CLR_BROWN);
        GDisc(Hps, X + 16, Y + 12, 2, CLR_BLACK);
        GBox(Hps, X + 15, Y + 6, X + 17, Y + 11, CLR_BLACK, DRO_FILL);
      End;
    IC_NES :
      Begin
        { manette grise : croix noire, Select et Start, deux boutons
          rouges, cordon }
        GLn(Hps, X + 16, Y + 22, X + 16, Y + 30, CLR_BLACK);
        FBox(Hps, X + 1, Y + 8, X + 30, Y + 22, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 2, Y + 21, X + 29, Y + 21, CLR_WHITE);
        GBox(Hps, X + 4, Y + 14, X + 12, Y + 16, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 7, Y + 11, X + 9, Y + 19, CLR_BLACK, DRO_FILL);
        GBox(Hps, X + 13, Y + 13, X + 15, Y + 14, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 17, Y + 13, X + 19, Y + 14, CLR_DARKGRAY, DRO_FILL);
        GDisc(Hps, X + 22, Y + 13, 2, CLR_RED);
        GDisc(Hps, X + 27, Y + 16, 2, CLR_RED);
      End;
    IC_PS1 :
      Begin
        { console grise vue de dessus : boitier, couvercle rond du
          lecteur avec un disque, deux boutons, voyant vert, cordon }
        GLn(Hps, X + 4, Y + 2, X + 4, Y + 6, CLR_BLACK);
        FBox(Hps, X + 1, Y + 6, X + 30, Y + 25, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 2, Y + 24, X + 29, Y + 24, CLR_WHITE);
        GDisc(Hps, X + 12, Y + 15, 8, CLR_DARKGRAY);
        GDisc(Hps, X + 12, Y + 15, 6, CLR_WHITE);
        GDisc(Hps, X + 12, Y + 15, 2, CLR_PALEGRAY);
        GDisc(Hps, X + 12, Y + 15, 1, CLR_DARKGRAY);
        GBox(Hps, X + 22, Y + 19, X + 27, Y + 21, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 22, Y + 14, X + 27, Y + 16, CLR_DARKGRAY, DRO_FILL);
        GBox(Hps, X + 24, Y + 9, X + 26, Y + 10, CLR_GREEN, DRO_FILL);
      End;
    IC_ARCHIVE :
      Begin
        { boite d'archives beige (couvercle plus fonce), sangle bleue
          verticale avec une boucle jaune, deux feuilles blanches qui
          depassent du couvercle }
        FBox(Hps, X + 7, Y + 19, X + 15, Y + 29, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 9, Y + 26, X + 13, Y + 26, CLR_DARKGRAY);
        FBox(Hps, X + 14, Y + 18, X + 22, Y + 27, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 16, Y + 24, X + 20, Y + 24, CLR_DARKGRAY);
        FBox(Hps, X + 2, Y + 2, X + 29, Y + 17, CLR_YELLOW, CLR_BLACK);
        FBox(Hps, X + 1, Y + 15, X + 30, Y + 20, CLR_BROWN, CLR_BLACK);
        GBox(Hps, X + 13, Y + 3, X + 18, Y + 19, CLR_BLUE, DRO_FILL);
        FBox(Hps, X + 12, Y + 8, X + 19, Y + 12, CLR_YELLOW, CLR_BLACK);
        GBox(Hps, X + 15, Y + 9, X + 16, Y + 11, CLR_BLACK, DRO_FILL);
      End;
    IC_SCANDISK :
      Begin
        { disque dur gris vu de face, loupe bleue et coche verte }
        FBox(Hps, X + 1, Y + 4, X + 24, Y + 16, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 3, Y + 7, X + 15, Y + 7, CLR_DARKGRAY);
        GDisc(Hps, X + 20, Y + 7, 1, CLR_GREEN);
        GBox(Hps, X + 3, Y + 11, X + 18, Y + 13, CLR_DARKGRAY, DRO_FILL);
        GLn(Hps, X + 16, Y + 17, X + 9, Y + 10, CLR_DARKBLUE);
        GLn(Hps, X + 17, Y + 17, X + 10, Y + 10, CLR_DARKBLUE);
        GLn(Hps, X + 16, Y + 16, X + 9, Y + 9, CLR_DARKBLUE);
        GDisc(Hps, X + 21, Y + 22, 7, CLR_BLACK);
        GDisc(Hps, X + 21, Y + 22, 5, CLR_CYAN);
        GLn(Hps, X + 18, Y + 22, X + 20, Y + 19, CLR_GREEN);
        GLn(Hps, X + 20, Y + 19, X + 25, Y + 25, CLR_GREEN);
        GLn(Hps, X + 18, Y + 23, X + 20, Y + 20, CLR_GREEN);
        GLn(Hps, X + 20, Y + 20, X + 25, Y + 26, CLR_GREEN);
      End;
    IC_ARCHITEC :
      Begin
        { plan d'architecte bleu : une couche en haut, deux au milieu, une en
          bas, reliees par des traits blancs }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_DARKBLUE, CLR_BLACK);
        GLn(Hps, X + 15, Y + 21, X + 15, Y + 18, CLR_WHITE);
        GLn(Hps, X + 9, Y + 18, X + 22, Y + 18, CLR_WHITE);
        GLn(Hps, X + 9, Y + 18, X + 9, Y + 17, CLR_WHITE);
        GLn(Hps, X + 22, Y + 18, X + 22, Y + 17, CLR_WHITE);
        GLn(Hps, X + 9, Y + 11, X + 9, Y + 9, CLR_WHITE);
        GLn(Hps, X + 22, Y + 11, X + 22, Y + 9, CLR_WHITE);
        FBox(Hps, X + 8, Y + 22, X + 23, Y + 27, CLR_YELLOW, CLR_BLACK);
        FBox(Hps, X + 3, Y + 12, X + 14, Y + 17, CLR_GREEN, CLR_BLACK);
        FBox(Hps, X + 17, Y + 12, X + 28, Y + 17, CLR_CYAN, CLR_BLACK);
        FBox(Hps, X + 3, Y + 3, X + 28, Y + 8, CLR_RED, CLR_BLACK);
      End;
    IC_MIGTOOLS :
      Begin
        { disque dur gris dont une fleche bleue monte vers un nuage blanc }
        FBox(Hps, X + 1, Y + 1, X + 17, Y + 12, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 3, Y + 4, X + 12, Y + 4, CLR_DARKGRAY);
        GDisc(Hps, X + 14, Y + 4, 1, CLR_GREEN);
        GBox(Hps, X + 3, Y + 8, X + 15, Y + 10, CLR_DARKGRAY, DRO_FILL);
        GDisc(Hps, X + 19, Y + 23, 5, CLR_WHITE);
        GDisc(Hps, X + 25, Y + 25, 5, CLR_WHITE);
        GDisc(Hps, X + 14, Y + 22, 4, CLR_WHITE);
        GBox(Hps, X + 11, Y + 18, X + 30, Y + 22, CLR_WHITE, DRO_FILL);
        GLn(Hps, X + 11, Y + 18, X + 30, Y + 18, CLR_DARKBLUE);
        GLn(Hps, X + 9, Y + 12, X + 9, Y + 17, CLR_BLUE);
        GLn(Hps, X + 10, Y + 12, X + 10, Y + 17, CLR_BLUE);
        GLn(Hps, X + 7, Y + 15, X + 9, Y + 17, CLR_BLUE);
        GLn(Hps, X + 12, Y + 15, X + 10, Y + 17, CLR_BLUE);
      End;
    IC_RDPSRV :
      Begin
        { serveur (tour grise) dont l'ecran part vers un moniteur distant,
          cadenas jaune (connexion chiffree) }
        FBox(Hps, X + 1, Y + 1, X + 11, Y + 26, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 3, Y + 22, X + 9, Y + 22, CLR_DARKGRAY);
        GLn(Hps, X + 3, Y + 19, X + 9, Y + 19, CLR_DARKGRAY);
        GDisc(Hps, X + 6, Y + 6, 1, CLR_GREEN);
        FBox(Hps, X + 14, Y + 12, X + 30, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 16, Y + 15, X + 28, Y + 27, CLR_DARKCYAN, DRO_FILL);
        GBox(Hps, X + 16, Y + 25, X + 28, Y + 27, CLR_DARKBLUE, DRO_FILL);
        GBox(Hps, X + 19, Y + 9, X + 25, Y + 11, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 11, Y + 14, X + 14, Y + 18, CLR_DARKBLUE);
        GLn(Hps, X + 12, Y + 18, X + 14, Y + 18, CLR_DARKBLUE);
        GLn(Hps, X + 14, Y + 16, X + 14, Y + 18, CLR_DARKBLUE);
        GBox(Hps, X + 18, Y + 1, X + 27, Y + 7, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 18, Y + 1, X + 27, Y + 7, CLR_BROWN, DRO_OUTLINE);
        GLn(Hps, X + 20, Y + 7, X + 20, Y + 10, CLR_DARKGRAY);
        GLn(Hps, X + 25, Y + 7, X + 25, Y + 10, CLR_DARKGRAY);
        GLn(Hps, X + 20, Y + 10, X + 25, Y + 10, CLR_DARKGRAY);
        GLn(Hps, X + 22, Y + 3, X + 22, Y + 5, CLR_BLACK);
      End;
    IC_PYTHON :
      Begin
        { Python 3 : les deux serpents entrelaces (bleu et jaune) en
          blocs arrondis, yeux blancs }
        FBox(Hps, X + 6, Y + 14, X + 17, Y + 29, CLR_BLUE, CLR_DARKBLUE);
        FBox(Hps, X + 2, Y + 9, X + 16, Y + 20, CLR_BLUE, CLR_DARKBLUE);
        GBox(Hps, X + 9, Y + 25, X + 11, Y + 27, CLR_WHITE, DRO_FILL);
        FBox(Hps, X + 15, Y + 2, X + 26, Y + 17, CLR_YELLOW, CLR_BROWN);
        FBox(Hps, X + 16, Y + 11, X + 30, Y + 22, CLR_YELLOW, CLR_BROWN);
        GBox(Hps, X + 21, Y + 4, X + 23, Y + 6, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 7, Y + 15, X + 15, Y + 19, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 17, Y + 12, X + 25, Y + 16, CLR_YELLOW, DRO_FILL);
      End;
    IC_SUMY :
      Begin
        { Sumy : page de texte (lignes grises) dont trois lignes surlignees
          en jaune passent, par une fleche, dans une petite fiche }
        FBox(Hps, X + 1, Y + 3, X + 19, Y + 29, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 4, Y + 25, X + 16, Y + 25, CLR_DARKGRAY);
        GBox(Hps, X + 3, Y + 20, X + 17, Y + 22, CLR_YELLOW, DRO_FILL);
        GLn(Hps, X + 4, Y + 21, X + 15, Y + 21, CLR_BLACK);
        GLn(Hps, X + 4, Y + 17, X + 16, Y + 17, CLR_DARKGRAY);
        GBox(Hps, X + 3, Y + 12, X + 17, Y + 14, CLR_YELLOW, DRO_FILL);
        GLn(Hps, X + 4, Y + 13, X + 14, Y + 13, CLR_BLACK);
        GLn(Hps, X + 4, Y + 9, X + 16, Y + 9, CLR_DARKGRAY);
        GLn(Hps, X + 4, Y + 6, X + 12, Y + 6, CLR_DARKGRAY);
        FBox(Hps, X + 20, Y + 3, X + 30, Y + 14, CLR_PALEGRAY, CLR_DARKBLUE);
        GLn(Hps, X + 22, Y + 10, X + 28, Y + 10, CLR_DARKBLUE);
        GLn(Hps, X + 22, Y + 7, X + 27, Y + 7, CLR_DARKBLUE);
        GLn(Hps, X + 19, Y + 19, X + 25, Y + 19, CLR_RED);
        GLn(Hps, X + 25, Y + 19, X + 25, Y + 15, CLR_RED);
        GLn(Hps, X + 23, Y + 17, X + 25, Y + 15, CLR_RED);
        GLn(Hps, X + 27, Y + 17, X + 25, Y + 15, CLR_RED);
      End;
    IC_AGENTIA :
      Begin
        { Agent conversationnel : deux bulles de dialogue (blanche pour la
          question, bleue pour la reponse) et une etincelle jaune }
        FBox(Hps, X + 1, Y + 15, X + 20, Y + 29, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 4, Y + 15, X + 4, Y + 11, CLR_BLACK);
        GLn(Hps, X + 4, Y + 11, X + 9, Y + 15, CLR_BLACK);
        GLn(Hps, X + 4, Y + 25, X + 16, Y + 25, CLR_DARKGRAY);
        GLn(Hps, X + 4, Y + 21, X + 12, Y + 21, CLR_DARKGRAY);
        FBox(Hps, X + 10, Y + 3, X + 30, Y + 17, CLR_DARKBLUE, CLR_BLACK);
        GLn(Hps, X + 26, Y + 3, X + 26, Y + 0, CLR_BLACK);
        GLn(Hps, X + 26, Y + 0, X + 22, Y + 3, CLR_BLACK);
        GLn(Hps, X + 13, Y + 13, X + 27, Y + 13, CLR_WHITE);
        GLn(Hps, X + 13, Y + 10, X + 25, Y + 10, CLR_WHITE);
        GLn(Hps, X + 13, Y + 7, X + 21, Y + 7, CLR_WHITE);
        GLn(Hps, X + 27, Y + 22, X + 27, Y + 30, CLR_YELLOW);
        GLn(Hps, X + 23, Y + 26, X + 31, Y + 26, CLR_YELLOW);
        GLn(Hps, X + 25, Y + 24, X + 29, Y + 28, CLR_YELLOW);
        GLn(Hps, X + 25, Y + 28, X + 29, Y + 24, CLR_YELLOW);
      End;
    IC_SOUFFLE :
      Begin
        { Soufflerie : veine bleu nuit, profil d'aile blanc (bord d'attaque
          arrondi, bord de fuite effile, legerement cabre) et filets d'air
          cyan qui le contournent }
        FBox(Hps, X + 1, Y + 3, X + 30, Y + 28, CLR_DARKBLUE, CLR_BLACK);
        For K := 0 To 18 Do
        Begin
          Case K Of
            0 : R := 1;
            1, 2 : R := 2;
            3..8 : R := 3;
            9..13 : R := 2;
          Else R := 1;
          End;
          C := Y + 17 - (K * 3) Div 18;
          GLn(Hps, X + 7 + K, C - R + 1 + K Div 10, X + 7 + K, C + R, CLR_WHITE);
        End;
        GLn(Hps, X + 7, Y + 16, X + 25, Y + 14, CLR_PALEGRAY);
        { filet du dessus : il monte au bord d'attaque et suit l'extrados }
        GLn(Hps, X + 2, Y + 21, X + 6, Y + 22, CLR_CYAN);
        GLn(Hps, X + 6, Y + 22, X + 12, Y + 23, CLR_CYAN);
        GLn(Hps, X + 12, Y + 23, X + 20, Y + 21, CLR_CYAN);
        GLn(Hps, X + 20, Y + 21, X + 29, Y + 17, CLR_CYAN);
        GLn(Hps, X + 2, Y + 25, X + 14, Y + 26, CLR_CYAN);
        GLn(Hps, X + 14, Y + 26, X + 29, Y + 23, CLR_CYAN);
        { filets du dessous : ils passent sous l'intrados }
        GLn(Hps, X + 2, Y + 12, X + 8, Y + 11, CLR_CYAN);
        GLn(Hps, X + 8, Y + 11, X + 18, Y + 11, CLR_CYAN);
        GLn(Hps, X + 18, Y + 11, X + 29, Y + 11, CLR_CYAN);
        GLn(Hps, X + 2, Y + 7, X + 29, Y + 7, CLR_CYAN);
        { point de stagnation (bord d'attaque) en jaune }
        GLn(Hps, X + 6, Y + 16, X + 6, Y + 17, CLR_YELLOW);
      End;
    IC_VCCTL :
      Begin
        { VCCTL : cube de microstructure (voxels de ciment gris, C-S-H
          vert, portlandite blanche, pores bleus) en perspective }
        For K := 0 To 3 Do
          For R := 0 To 3 Do
          Begin
            Case (K * 3 + R * 5) Mod 7 Of
              0, 4 : C := CLR_DARKGRAY;
              1 : C := CLR_GREEN;
              2 : C := CLR_BLUE;
              3 : C := CLR_WHITE;
            Else C := CLR_PALEGRAY;
            End;
            GBox(Hps, X + 2 + K * 5, Y + 2 + R * 5, X + 6 + K * 5, Y + 6 + R * 5, C, DRO_FILL);
          End;
        For K := 0 To 7 Do
        Begin
          GLn(Hps, X + 2 + K, Y + 22 + K, X + 21 + K, Y + 22 + K, CLR_PALEGRAY);
          GLn(Hps, X + 22 + K, Y + 2 + K, X + 22 + K, Y + 21 + K, CLR_DARKGRAY);
        End;
        GLn(Hps, X + 12, Y + 25, X + 16, Y + 25, CLR_GREEN);
        GLn(Hps, X + 24, Y + 12, X + 24, Y + 16, CLR_BLUE);
        GLn(Hps, X + 2, Y + 21, X + 21, Y + 21, CLR_BLACK);
        GLn(Hps, X + 21, Y + 2, X + 21, Y + 21, CLR_BLACK);
        GLn(Hps, X + 21, Y + 21, X + 29, Y + 29, CLR_BLACK);
        GLn(Hps, X + 2, Y + 21, X + 10, Y + 29, CLR_BLACK);
        GLn(Hps, X + 10, Y + 29, X + 29, Y + 29, CLR_BLACK);
        GLn(Hps, X + 29, Y + 10, X + 29, Y + 29, CLR_BLACK);
        GLn(Hps, X + 21, Y + 2, X + 29, Y + 10, CLR_BLACK);
      End;
    IC_CHAIRGUN :
      Begin
        { CHAIRGUN : trajectoire rouge en cloche au-dessus d'une lunette de
          visee (cercle noir, reticule et graduations mil-dot) }
        GDisc(Hps, X + 12, Y + 12, 11, CLR_BLACK);
        GDisc(Hps, X + 12, Y + 12, 9, CLR_PALEGRAY);
        GDisc(Hps, X + 12, Y + 12, 8, CLR_WHITE);
        GLn(Hps, X + 3, Y + 12, X + 21, Y + 12, CLR_BLACK);
        GLn(Hps, X + 12, Y + 3, X + 12, Y + 21, CLR_BLACK);
        For K := 1 To 3 Do
        Begin
          GLn(Hps, X + 11, Y + 12 - K * 2, X + 13, Y + 12 - K * 2, CLR_RED);
          GLn(Hps, X + 12 + K * 2, Y + 11, X + 12 + K * 2, Y + 13, CLR_DARKGRAY);
        End;
        GLn(Hps, X + 1, Y + 20, X + 8, Y + 26, CLR_RED);
        GLn(Hps, X + 8, Y + 26, X + 16, Y + 29, CLR_RED);
        GLn(Hps, X + 16, Y + 29, X + 24, Y + 28, CLR_RED);
        GLn(Hps, X + 24, Y + 28, X + 30, Y + 22, CLR_RED);
        GLn(Hps, X + 30, Y + 22, X + 31, Y + 18, CLR_RED);
        GDisc(Hps, X + 30, Y + 20, 1, CLR_DARKBLUE);
      End;
    IC_COMSOL :
      Begin
        { COMSOL : carte de couleurs d'un champ (chaud a gauche, froid a
          droite) sur un maillage carre gris, avec l'echelle de couleurs }
        For K := 0 To 4 Do
          For R := 0 To 4 Do
          Begin
            Case K + Abs(R - 2) Div 2 Of
              0 : C := CLR_RED;
              1 : C := CLR_YELLOW;
              2 : C := CLR_GREEN;
              3 : C := CLR_CYAN;
            Else C := CLR_BLUE;
            End;
            GBox(Hps, X + 1 + K * 5, Y + 4 + R * 5, X + 5 + K * 5, Y + 8 + R * 5, C, DRO_FILL);
          End;
        For K := 0 To 5 Do
        Begin
          GLn(Hps, X + 1 + K * 5, Y + 4, X + 1 + K * 5, Y + 29, CLR_DARKGRAY);
          GLn(Hps, X + 1, Y + 4 + K * 5, X + 26, Y + 4 + K * 5, CLR_DARKGRAY);
        End;
        GBox(Hps, X + 28, Y + 23, X + 31, Y + 29, CLR_RED, DRO_FILL);
        GBox(Hps, X + 28, Y + 17, X + 31, Y + 22, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 28, Y + 11, X + 31, Y + 16, CLR_GREEN, DRO_FILL);
        GBox(Hps, X + 28, Y + 4, X + 31, Y + 10, CLR_BLUE, DRO_FILL);
        GBox(Hps, X + 28, Y + 4, X + 31, Y + 29, CLR_BLACK, DRO_OUTLINE);
      End;
    IC_OPENVSP :
      Begin
        { OpenVSP : avion vu de dessus (fuselage, ailes en fleche,
          empennage) en fil de fer cyan sur fond noir, avec les axes }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_BLACK, CLR_DARKGRAY);
        GBox(Hps, X + 14, Y + 4, X + 17, Y + 28, CLR_PALEGRAY, DRO_FILL);
        GLn(Hps, X + 15, Y + 29, X + 16, Y + 29, CLR_PALEGRAY);
        For K := 0 To 3 Do
        Begin
          GLn(Hps, X + 14, Y + 19 - K, X + 3, Y + 13 - K, CLR_CYAN);
          GLn(Hps, X + 17, Y + 19 - K, X + 28, Y + 13 - K, CLR_CYAN);
        End;
        GLn(Hps, X + 14, Y + 7, X + 9, Y + 4, CLR_CYAN);
        GLn(Hps, X + 14, Y + 6, X + 9, Y + 3, CLR_CYAN);
        GLn(Hps, X + 17, Y + 7, X + 22, Y + 4, CLR_CYAN);
        GLn(Hps, X + 17, Y + 6, X + 22, Y + 3, CLR_CYAN);
        GLn(Hps, X + 3, Y + 10, X + 3, Y + 13, CLR_CYAN);
        GLn(Hps, X + 28, Y + 10, X + 28, Y + 13, CLR_CYAN);
        GLn(Hps, X + 3, Y + 3, X + 7, Y + 3, CLR_RED);
        GLn(Hps, X + 3, Y + 3, X + 3, Y + 7, CLR_GREEN);
      End;
    IC_CEMGEMS :
      Begin
        { CEMGEMS : aires empilees de l'assemblage de phases (C-S-H vert,
          portlandite rouge, ettringite bleue, clinker gris, eau bleu nuit)
          dans un cadre de graphique }
        FBox(Hps, X + 1, Y + 1, X + 30, Y + 30, CLR_WHITE, CLR_BLACK);
        For K := 0 To 13 Do
        Begin
          R := Y + 3 + K Div 2;
          C := R + 2 + K Div 4;
          GBox(Hps, X + 2 + K * 2, Y + 20 - K Div 2, X + 3 + K * 2, Y + 28, CLR_DARKBLUE, DRO_FILL);
          GBox(Hps, X + 2 + K * 2, C + 2, X + 3 + K * 2, Y + 20 - K Div 2, CLR_DARKGRAY, DRO_FILL);
          GBox(Hps, X + 2 + K * 2, C, X + 3 + K * 2, C + 2, CLR_BLUE, DRO_FILL);
          GBox(Hps, X + 2 + K * 2, R, X + 3 + K * 2, C, CLR_RED, DRO_FILL);
          GBox(Hps, X + 2 + K * 2, Y + 3, X + 3 + K * 2, R, CLR_GREEN, DRO_FILL);
        End;
      End;
    IC_SSHSRV :
      Begin
        { serveur (tour grise) et terminal noir a l'invite verte (>_),
          cadenas jaune (connexion chiffree) }
        FBox(Hps, X + 1, Y + 1, X + 11, Y + 26, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 3, Y + 22, X + 9, Y + 22, CLR_DARKGRAY);
        GLn(Hps, X + 3, Y + 19, X + 9, Y + 19, CLR_DARKGRAY);
        GDisc(Hps, X + 6, Y + 6, 1, CLR_GREEN);
        FBox(Hps, X + 13, Y + 11, X + 31, Y + 29, CLR_BLACK, CLR_DARKGRAY);
        GBox(Hps, X + 13, Y + 26, X + 31, Y + 29, CLR_DARKBLUE, DRO_FILL);
        GLn(Hps, X + 15, Y + 23, X + 18, Y + 20, CLR_GREEN);
        GLn(Hps, X + 15, Y + 17, X + 18, Y + 20, CLR_GREEN);
        GLn(Hps, X + 20, Y + 16, X + 25, Y + 16, CLR_GREEN);
        GBox(Hps, X + 19, Y + 1, X + 28, Y + 7, CLR_YELLOW, DRO_FILL);
        GBox(Hps, X + 19, Y + 1, X + 28, Y + 7, CLR_BROWN, DRO_OUTLINE);
        GLn(Hps, X + 21, Y + 7, X + 21, Y + 10, CLR_DARKGRAY);
        GLn(Hps, X + 26, Y + 7, X + 26, Y + 10, CLR_DARKGRAY);
        GLn(Hps, X + 21, Y + 10, X + 26, Y + 10, CLR_DARKGRAY);
        GLn(Hps, X + 23, Y + 3, X + 23, Y + 5, CLR_BLACK);
      End;
    IC_GAMESRV :
      Begin
        { serveur (tour grise) relie par deux fleches (envoi et reception)
          a une manette de jeu grise aux boutons de couleur }
        FBox(Hps, X + 1, Y + 1, X + 11, Y + 26, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 3, Y + 22, X + 9, Y + 22, CLR_DARKGRAY);
        GLn(Hps, X + 3, Y + 19, X + 9, Y + 19, CLR_DARKGRAY);
        GDisc(Hps, X + 6, Y + 6, 1, CLR_GREEN);
        GLn(Hps, X + 14, Y + 26, X + 29, Y + 26, CLR_DARKGREEN);
        GLn(Hps, X + 26, Y + 29, X + 29, Y + 26, CLR_DARKGREEN);
        GLn(Hps, X + 26, Y + 23, X + 29, Y + 26, CLR_DARKGREEN);
        GLn(Hps, X + 14, Y + 19, X + 29, Y + 19, CLR_DARKBLUE);
        GLn(Hps, X + 17, Y + 22, X + 14, Y + 19, CLR_DARKBLUE);
        GLn(Hps, X + 17, Y + 16, X + 14, Y + 19, CLR_DARKBLUE);
        GDisc(Hps, X + 16, Y + 5, 3, CLR_DARKGRAY);
        GDisc(Hps, X + 28, Y + 5, 3, CLR_DARKGRAY);
        FBox(Hps, X + 13, Y + 5, X + 31, Y + 13, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 15, Y + 9, X + 19, Y + 9, CLR_BLACK);
        GLn(Hps, X + 17, Y + 7, X + 17, Y + 11, CLR_BLACK);
        GDisc(Hps, X + 25, Y + 10, 1, CLR_RED);
        GDisc(Hps, X + 28, Y + 8, 1, CLR_BLUE);
        GDisc(Hps, X + 25, Y + 7, 1, CLR_GREEN);
      End;
    IC_MSTSC :
      Begin
        { ecran distant (bureau cyan dans un moniteur) devant un petit
          ordinateur, relies par un cable }
        FBox(Hps, X + 9, Y + 11, X + 30, Y + 29, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 11, Y + 14, X + 28, Y + 27, CLR_DARKCYAN, DRO_FILL);
        GBox(Hps, X + 11, Y + 25, X + 28, Y + 27, CLR_DARKBLUE, DRO_FILL);
        GBox(Hps, X + 13, Y + 16, X + 17, Y + 19, CLR_WHITE, DRO_FILL);
        GBox(Hps, X + 15, Y + 8, X + 24, Y + 10, CLR_PALEGRAY, DRO_FILL);
        FBox(Hps, X + 1, Y + 1, X + 13, Y + 12, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X + 3, Y + 4, X + 11, Y + 10, CLR_BLUE, DRO_FILL);
        GLn(Hps, X + 13, Y + 6, X + 19, Y + 6, CLR_DARKGREEN);
        GLn(Hps, X + 19, Y + 6, X + 19, Y + 8, CLR_DARKGREEN);
      End;
    IC_DEBUGGER :
      Begin
        { fenetre CPU (code colore sur fond blanc, ligne d'EIP jaune) et
          punaise rouge }
        FBox(Hps, X + 1, Y + 6, X + 26, Y + 29, CLR_WHITE, CLR_BLACK);
        GBox(Hps, X + 2, Y + 25, X + 25, Y + 28, CLR_DARKBLUE, DRO_FILL);
        GBox(Hps, X + 2, Y + 15, X + 25, Y + 18, CLR_YELLOW, DRO_FILL);
        GLn(Hps, X + 4, Y + 22, X + 9, Y + 22, CLR_DARKBLUE);
        GLn(Hps, X + 11, Y + 22, X + 17, Y + 22, CLR_DARKPINK);
        GLn(Hps, X + 4, Y + 16, X + 9, Y + 16, CLR_DARKRED);
        GLn(Hps, X + 11, Y + 16, X + 20, Y + 16, CLR_BROWN);
        GLn(Hps, X + 4, Y + 11, X + 9, Y + 11, CLR_DARKBLUE);
        GLn(Hps, X + 11, Y + 11, X + 15, Y + 11, CLR_DARKGREEN);
        { punaise : corps, tete, pattes }
        GBox(Hps, X + 19, Y + 1, X + 28, Y + 11, CLR_RED, DRO_FILL);
        GBox(Hps, X + 19, Y + 1, X + 28, Y + 11, CLR_DARKRED, DRO_OUTLINE);
        GLn(Hps, X + 23, Y + 2, X + 23, Y + 10, CLR_BLACK);
        GBox(Hps, X + 21, Y + 11, X + 26, Y + 14, CLR_BLACK, DRO_FILL);
        GLn(Hps, X + 16, Y + 9, X + 19, Y + 8, CLR_BLACK);
        GLn(Hps, X + 16, Y + 5, X + 19, Y + 5, CLR_BLACK);
        GLn(Hps, X + 16, Y + 1, X + 19, Y + 3, CLR_BLACK);
        GLn(Hps, X + 28, Y + 8, X + 31, Y + 9, CLR_BLACK);
        GLn(Hps, X + 28, Y + 5, X + 31, Y + 5, CLR_BLACK);
        GLn(Hps, X + 28, Y + 3, X + 31, Y + 1, CLR_BLACK);
      End;
    IC_PASDEV :
      Begin
        { feuille de source Pascal (lignes colorees) et plume }
        FBox(Hps, X + 4, Y + 2, X + 24, Y + 28, CLR_WHITE, CLR_BLACK);
        GLn(Hps, X + 7, Y + 24, X + 16, Y + 24, CLR_DARKBLUE);
        GLn(Hps, X + 9, Y + 21, X + 20, Y + 21, CLR_BLACK);
        GLn(Hps, X + 9, Y + 18, X + 18, Y + 18, CLR_DARKRED);
        GLn(Hps, X + 9, Y + 15, X + 21, Y + 15, CLR_BLACK);
        GLn(Hps, X + 7, Y + 12, X + 13, Y + 12, CLR_DARKBLUE);
        GText(Hps, X + 6, Y + 3, 'P', CLR_DARKBLUE, CLR_WHITE);
        GLn(Hps, X + 16, Y + 4, X + 29, Y + 20, CLR_BROWN);
        GLn(Hps, X + 17, Y + 4, X + 30, Y + 20, CLR_YELLOW);
        GLn(Hps, X + 15, Y + 3, X + 16, Y + 4, CLR_BLACK);
      End;
    IC_EXPLORER :
      Begin
        { dossier jaune et loupe (comme l'icone de l'Explorateur Pasdows) }
        FBox(Hps, X + 3, Y + 4, X + 28, Y + 22, CLR_YELLOW, CLR_BLACK);
        FBox(Hps, X + 3, Y + 21, X + 13, Y + 25, CLR_YELLOW, CLR_BLACK);
        GLn(Hps, X + 4, Y + 21, X + 27, Y + 21, CLR_WHITE);
        GBox(Hps, X + 13, Y + 8, X + 25, Y + 20, CLR_CYAN, DRO_FILL);
        GBox(Hps, X + 13, Y + 8, X + 25, Y + 20, CLR_DARKBLUE, DRO_OUTLINE);
        GLn(Hps, X + 14, Y + 8, X + 8, Y + 2, CLR_BLACK);
        GLn(Hps, X + 15, Y + 8, X + 9, Y + 2, CLR_BLACK);
      End;
    IC_CALC :
      Begin
        { calculatrice : boitier, affichage et touches }
        FBox(Hps, X + 5, Y + 1, X + 26, Y + 30, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X + 6, Y + 29, X + 25, Y + 29, CLR_WHITE);
        GLn(Hps, X + 6, Y + 2, X + 6, Y + 29, CLR_WHITE);
        FBox(Hps, X + 8, Y + 22, X + 23, Y + 27, CLR_WHITE, CLR_DARKGRAY);
        GLn(Hps, X + 16, Y + 24, X + 21, Y + 24, CLR_BLACK);
        For K := 0 To 3 Do
        Begin
          GBox(Hps, X + 8, Y + 15 - K * 4, X + 10, Y + 17 - K * 4, CLR_BLUE, DRO_FILL);
          GBox(Hps, X + 13, Y + 15 - K * 4, X + 15, Y + 17 - K * 4, CLR_BLUE, DRO_FILL);
          GBox(Hps, X + 18, Y + 15 - K * 4, X + 20, Y + 17 - K * 4, CLR_BLUE, DRO_FILL);
          GBox(Hps, X + 22, Y + 15 - K * 4, X + 23, Y + 17 - K * 4, CLR_RED, DRO_FILL);
        End;
        GBox(Hps, X + 8, Y + 19, X + 23, Y + 20, CLR_DARKRED, DRO_FILL);
      End;
    IC_INFO, IC_HELP :
      Begin
        FBox(Hps, X + 4, Y + 4, X + 27, Y + 27, CLR_BLUE, CLR_DARKBLUE);
        If Icon = IC_INFO Then GText(Hps, X + 12, Y + 8, 'i', CLR_WHITE, CLR_BLUE)
        Else GText(Hps, X + 12, Y + 8, '?', CLR_WHITE, CLR_BLUE);
      End;
  End;
End;

{ etiquette : premiere ligne de 13 caracteres au plus (la cellule en
  contient 14 : un espace reste entre deux etiquettes voisines, sinon
  "Navigateur Web" et "Aide du bureau" se touchent), seconde de 14 }
Procedure SplitLabel(S : String; Var L1, L2, L3 : String);
Var K : LongInt;

  { arabe (ordre visuel) : la ligne prend les mots de la fin de S, au
    plus W caracteres ; S garde le reste }
  Function TakeRight(Var S : String; W : LongInt) : String;
  Var P : LongInt;
  Begin
    If Length(S) <= W Then
    Begin
      TakeRight := S; S := '';
      Exit;
    End;
    P := Length(S) - W;
    While (P <= Length(S)) And (S[P] <> ' ') Do Inc(P);
    If P > Length(S) Then
    Begin
      TakeRight := Copy(S, Length(S) - W + 1, W); S := Copy(S, 1, Length(S) - W);
    End
    Else
    Begin
      TakeRight := Copy(S, P + 1, 255); S := Copy(S, 1, P - 1);
    End;
  End;

Begin
  L2 := ''; L3 := '';
  If (LangTr = 13) And (Length(S) > 13) Then
  Begin
    L1 := TakeRight(S, 13);
    L2 := TakeRight(S, 14);
    If S <> '' Then
    Begin
      L3 := TakeRight(S, 14);
      If S <> '' Then L3 := '..' + Copy(L3, 3, 255);
    End;
    Exit;
  End;
  { un seul mot de 14 caracteres (Virtualisation) tient dans la cellule :
    il n'est pas coupe }
  If (Length(S) <= 13) Or ((Length(S) = 14) And (Pos(' ', S) = 0)) Then
  Begin
    L1 := S;
    Exit;
  End;
  K := 14;
  While (K > 1) And (S[K] <> ' ') Do Dec(K);
  If (K <= 1) And (LangTr >= 9) And (LangTr <= 11) Then
  Begin
    { japonais, chinois, coreen : coupure entre deux caracteres a double
      octet (jamais au milieu d'un caractere), 14 octets au plus }
    K := 1;
    While (K <= Length(S)) And (K <= 14) Do
      If TrLead(Ord(S[K])) Then
      Begin
        If K + 1 > 14 Then Break;
        K := K + 2;
      End
      Else Inc(K);
    L1 := Copy(S, 1, K - 1); L2 := Copy(S, K, 255);
    If Length(L2) > 14 Then
    Begin
      K := 1;
      While (K <= Length(L2)) And (K <= 12) Do
        If TrLead(Ord(L2[K])) Then
        Begin
          If K + 1 > 12 Then Break;
          K := K + 2;
        End
        Else Inc(K);
      L2 := Copy(L2, 1, K - 1) + '..';
    End;
    Exit;
  End;
  If K <= 1 Then
  Begin
    L1 := Copy(S, 1, 13); L2 := Copy(S, 14, 255);
  End
  Else
  Begin
    L1 := Copy(S, 1, K - 1); L2 := Copy(S, K + 1, 255);
  End;
  { titre long (Telecharger le code source d'OS2-Zero) : une troisieme ligne }
  If Length(L2) > 14 Then
  Begin
    K := 15;
    While (K > 1) And (L2[K] <> ' ') Do Dec(K);
    If K > 1 Then
    Begin
      L3 := Copy(L2, K + 1, 255); L2 := Copy(L2, 1, K - 1);
      If Length(L3) > 14 Then L3 := Copy(L3, 1, 12) + '..';
    End
    Else L2 := Copy(L2, 1, 12) + '..';
  End;
End;

Procedure DrawItem(Hps, K, Fg, Bg : LongInt);
Var X1, Y1, X2, Y2, V : LongInt; L1, L2, L3 : String; Sel : Boolean;
Begin
  V := It(K)^.View;
  CellRect(K, X1, Y1, X2, Y2);
  Sel := (Vw(V)^.Sel = K) Or (It(K)^.Mark <> 0);
  DrawIcon(Hps, It(K)^.Icon, X1 + (CW - 32) Div 2, Y2 - 36);
  SplitLabel(Tr(It(K)^.Name), L1, L2, L3);
  { raccourci : titre en couleur (bleu, jaune sur le bureau) }
  If It(K)^.Shadow <> 0 Then
  Begin
    If Vw(V)^.Kind = VK_DESK Then Fg := CLR_YELLOW Else Fg := CLR_BLUE;
  End;
  If Sel Then
  Begin
    Fg := CLR_WHITE; Bg := CLR_DARKBLUE;
  End;
  GTextRaw(Hps, X1 + (CW - Length(L1) * 8) Div 2, Y2 - 56, L1, Fg, Bg);
  If L2 <> '' Then GTextRaw(Hps, X1 + (CW - Length(L2) * 8) Div 2, Y2 - 72, L2, Fg, Bg);
  If L3 <> '' Then GTextRaw(Hps, X1 + (CW - Length(L3) * 8) Div 2, Y2 - 88, L3, Fg, Bg);
End;

{ ==================================================================== }
{ Banderole des trophees du dossier Jeux (GAMERS.DLL)                   }
{ ==================================================================== }

{ appel d'une fonction d'une DLL par son adresse : quatre parametres
  sont toujours empiles et ESP est remis en place apres l'appel }
Function DllCall(F, P1, P2, P3, P4 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
      mov ebx,esp
      mov eax,P4
      push eax
      mov eax,P3
      push eax
      mov eax,P2
      push eax
      mov eax,P1
      push eax
      mov eax,F
      call eax
      mov esp,ebx
      pop edi
      pop esi
      pop ebx
      mov R,eax
    end;
  DllCall := R;
End;

Function BanProc(S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If (BanMod = 0) Or (DosQueryProcAddr(BanMod, 0, Z(S), LongInt(@A)) <> 0) Then A := 0;
  BanProc := A;
End;

{ charger GAMERS.DLL (une fois : la DLL reste ensuite en memoire) }
Procedure BanLoad;
Begin
  If BanMod <> 0 Then Exit;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMERS'), LongInt(@BanMod)) <> 0 Then
  Begin
    BanMod := 0;
    Exit;
  End;
  FnBanSerial := BanProc('GmSerial'); FnBanTroph := BanProc('GmTrophies');
  FnBanPlayer := BanProc('GmPlayer'); FnBanLaunched := BanProc('GmLaunched');
  FnBanExport := BanProc('GmExport');
  BanSerial := DllCall(FnBanSerial, 0, 0, 0, 0);
End;

{ medaille : ruban bleu et rouge, disque borde, reflet }
Procedure BanMedal(Hps, X, Y, Fill, Edge, Lite : LongInt);
Begin
  GLn(Hps, X - 5, Y + 17, X - 1, Y + 8, CLR_BLUE); GLn(Hps, X - 4, Y + 17, X, Y + 8, CLR_BLUE);
  GLn(Hps, X + 5, Y + 17, X + 1, Y + 8, CLR_RED); GLn(Hps, X + 4, Y + 17, X, Y + 8, CLR_RED);
  GDisc(Hps, X, Y, 10, Edge);
  GDisc(Hps, X, Y, 8, Fill);
  GDisc(Hps, X - 3, Y + 3, 2, Lite);
  GLn(Hps, X - 4, Y - 5, X + 4, Y - 5, Edge);
End;

{ banderole en haut du client : nom du joueur, trophees Or, Argent,
  Bronze, bouton des statistiques detaillees }
Procedure PaintBanner(Hps, V : LongInt);
Var W, H, Y1, X, I, N : LongInt; Nm : String; B : Array[0..63] Of Byte;
Begin
  W := ClientW(V); H := ClientH(V);
  Y1 := H - BanHt;
  FBox(Hps, 0, Y1, W - 1, H - 1, CLR_PALEGRAY, CLR_PALEGRAY);
  { relief : clair en haut et a gauche, sombre en bas et a droite }
  GLn(Hps, 0, H - 1, W - 1, H - 1, CLR_WHITE); GLn(Hps, 0, Y1 + 1, 0, H - 1, CLR_WHITE);
  GLn(Hps, 1, Y1 + 1, W - 1, Y1 + 1, CLR_DARKGRAY); GLn(Hps, W - 1, Y1 + 1, W - 1, H - 1, CLR_DARKGRAY);
  GLn(Hps, 0, Y1, W - 1, Y1, CLR_BLACK);
  If (BanMod = 0) Or (FnBanTroph = 0) Then
  Begin
    GText(Hps, 12, Y1 + 14, 'Statistiques de jeu non disponibles (GAMERS.DLL absente)', CLR_DARKGRAY, CLR_PALEGRAY);
    Exit;
  End;
  B[0] := 0;
  Dummy := DllCall(FnBanPlayer, LongInt(@B), 40, 0, 0);
  Nm := GetZ(LongInt(@B));
  If Length(Nm) > 17 Then Nm := Copy(Nm, 1, 16) + '.';
  { coupe stylisee a gauche }
  GBox(Hps, 12, Y1 + 8, 27, Y1 + 10, CLR_BROWN, DRO_FILL);
  GBox(Hps, 17, Y1 + 11, 22, Y1 + 15, CLR_BROWN, DRO_FILL);
  GBox(Hps, 13, Y1 + 16, 26, Y1 + 34, CLR_YELLOW, DRO_FILL);
  GBox(Hps, 13, Y1 + 16, 26, Y1 + 34, CLR_BROWN, DRO_OUTLINE);
  GLn(Hps, 10, Y1 + 31, 10, Y1 + 23, CLR_BROWN); GLn(Hps, 29, Y1 + 31, 29, Y1 + 23, CLR_BROWN);
  GLn(Hps, 10, Y1 + 31, 13, Y1 + 31, CLR_BROWN); GLn(Hps, 26, Y1 + 31, 29, Y1 + 31, CLR_BROWN);
  GLn(Hps, 10, Y1 + 23, 13, Y1 + 20, CLR_BROWN); GLn(Hps, 29, Y1 + 23, 26, Y1 + 20, CLR_BROWN);
  GLn(Hps, 16, Y1 + 31, 16, Y1 + 20, CLR_WHITE);
  GText(Hps, 36, Y1 + 23, 'Troph'#130'es de', CLR_DARKBLUE, CLR_PALEGRAY);
  GText(Hps, 36, Y1 + 5, Nm, CLR_BLACK, CLR_PALEGRAY);
  { les trois medailles et leur nombre }
  For I := 1 To 3 Do
  Begin
    X := 180 + (I - 1) * 96;
    N := DllCall(FnBanTroph, I, 0, 0, 0);
    If N < 0 Then N := 0;
    Case I Of
      1 : BanMedal(Hps, X, Y1 + 16, CLR_YELLOW, CLR_BROWN, CLR_WHITE);
      2 : BanMedal(Hps, X, Y1 + 16, CLR_WHITE, CLR_DARKGRAY, CLR_PALEGRAY);
      3 : BanMedal(Hps, X, Y1 + 16, CLR_BROWN, CLR_DARKRED, CLR_YELLOW);
    End;
    Case I Of
      1 : GText(Hps, X + 16, Y1 + 23, 'Or', CLR_DARKGRAY, CLR_PALEGRAY);
      2 : GText(Hps, X + 16, Y1 + 23, 'Argent', CLR_DARKGRAY, CLR_PALEGRAY);
      3 : GText(Hps, X + 16, Y1 + 23, 'Bronze', CLR_DARKGRAY, CLR_PALEGRAY);
    End;
    GText(Hps, X + 16, Y1 + 5, IStr(N), CLR_BLACK, CLR_PALEGRAY);
  End;
  { bouton des statistiques detaillees (si la fenetre est assez large) :
    131 points, assez pour 'detaillees...' (14 caracteres) centre, et
    a droite du libelle Bronze (qui finit a 436) }
  If W - 140 >= 440 Then
  Begin
    X := W - 140;
    FBox(Hps, X, Y1 + 5, W - 9, H - 6, CLR_PALEGRAY, CLR_BLACK);
    GLn(Hps, X + 1, H - 7, W - 10, H - 7, CLR_WHITE); GLn(Hps, X + 1, Y1 + 6, X + 1, H - 7, CLR_WHITE);
    GLn(Hps, X + 1, Y1 + 6, W - 10, Y1 + 6, CLR_DARKGRAY); GLn(Hps, W - 10, Y1 + 6, W - 10, H - 7, CLR_DARKGRAY);
    GText(Hps, X + 17, Y1 + 21, 'Statistiques', CLR_BLACK, CLR_PALEGRAY);
    GText(Hps, X + 9, Y1 + 7, 'd'#130'taill'#130'es...', CLR_BLACK, CLR_PALEGRAY);
  End;
End;

{ redessiner la banderole des dossiers Jeux ouverts }
Procedure BanInval;
Var V : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  For V := 0 To ViewCap - 1 Do
    If (Vw(V)^.Use <> 0) And (Vw(V)^.Kind = VK_GAMES) And (Vw(V)^.Client <> 0) Then
    Begin
      Rc[0] := 0; Rc[1] := ClientH(V) - BanHt; Rc[2] := ClientW(V); Rc[3] := ClientH(V);
      Dummy := WinInvalidateRect(Vw(V)^.Client, LongInt(@Rc), 1);
    End;
End;

{ minuterie du bureau (1 s) : un jeu a-t-il change les statistiques ? }
Procedure BanPoll;
Var S : LongInt;
Begin
  If FnBanSerial = 0 Then Exit;
  S := DllCall(FnBanSerial, 0, 0, 0, 0);
  If S <> BanSerial Then
  Begin
    BanSerial := S;
    BanInval;
  End;
End;

{ un jeu du dossier Jeux est lance : GAMERS.DLL compte les lancements }
Procedure BanLaunched(Nm : String);
Begin
  If FnBanLaunched <> 0 Then Dummy := DllCall(FnBanLaunched, Z(Nm), 0, 0, 0);
End;

Procedure PaintView(V : LongInt);
Var Hps, K, X1, Y1, X2, Y2, Fg, Bg : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(Vw(V)^.Client, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  If Vw(V)^.Kind = VK_DESK Then
  Begin
    Bg := DeskColor; Fg := CLR_WHITE;
  End
  Else
  Begin
    Bg := CLR_WHITE; Fg := CLR_BLACK;
  End;
  Dummy := WinFillRect(Hps, LongInt(@Rc), Bg);
  If Vw(V)^.Kind = VK_DESK Then
    GText(Hps, ScrW - 26 * 8, 4, 'OS/2-0  Workplace Shell', CLR_PALEGRAY, Bg);
  For K := 0 To ItemCap - 1 Do
    If (It(K)^.Use <> 0) And (It(K)^.View = V) Then
    Begin
      CellRect(K, X1, Y1, X2, Y2);
      If (X2 > Rc[0]) And (X1 < Rc[2]) And (Y2 > Rc[1]) And (Y1 - 16 < Rc[3]) Then DrawItem(Hps, K, Fg, Bg);
    End;
  { dossier Jeux : la banderole des trophees, par-dessus les objets qui
    defilent sous elle }
  If (BanH(V) > 0) And (Rc[3] > ClientH(V) - BanHt) Then PaintBanner(Hps, V);
  Dummy := WinEndPaint(Hps);
End;

{ ==================================================================== }
{ Menus contextuels                                                     }
{ ==================================================================== }

Procedure MenuStart;
Begin
  MenuLen := 6; MenuCnt := 0;
End;

{ article de menu ; Id 0 : separateur ; Off : grise (MIA_DISABLED) }
Procedure MenuAddX(Id : LongInt; S : String; Off : Boolean);
Var T : LongInt;
Begin
  { article et touche (texte#9touche) : seul le texte est traduit }
  T := Pos(Chr(9), S);
  If T > 0 Then S := Tr(Copy(S, 1, T - 1)) + Copy(S, T, 255)
  Else S := Tr(S);
  If Id = 0 Then WrW(LongInt(@MenuTpl) + MenuLen, 4) Else WrW(LongInt(@MenuTpl) + MenuLen, 1);
  If Off Then WrW(LongInt(@MenuTpl) + MenuLen + 2, MIA_DISABLED) Else WrW(LongInt(@MenuTpl) + MenuLen + 2, 0);
  WrW(LongInt(@MenuTpl) + MenuLen + 4, Id);
  MenuLen := MenuLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MenuTpl) + MenuLen, S);
    MenuLen := MenuLen + Length(S) + 1;
  End;
  Inc(MenuCnt);
End;

Procedure MenuAdd(Id : LongInt; S : String);
Begin
  MenuAddX(Id, S, False);
End;

{ article coche (MIA_CHECKED) ou non }
Procedure MenuAddC(Id : LongInt; S : String; Chk : Boolean);
Var P : LongInt;
Begin
  P := MenuLen;
  MenuAddX(Id, S, False);
  If Chk Then WrW(LongInt(@MenuTpl) + P + 2, MIA_CHECKED);
End;

{ Trier : non trie, ordre alphabetique, par categorie }
Procedure MenuSort(V : LongInt);
Var M : LongInt;
Begin
  M := SortMode(V);
  MenuSubBegin(198, '~Trier');
  MenuAddC(CM_SORTNONE, '~Non tri'#130, (M <> 1) And (M <> 2));
  MenuAddC(CM_SORTALPHA, 'Par ordre ~alphabetique', M = 1);
  MenuAddC(CM_SORTCAT, 'Par ~cat'#130'gorie', M = 2);
  MenuSubEnd;
End;

{ sous-menu : article MIS_SUBMENU puis son propre gabarit (MenuSubEnd) }
Procedure MenuSubBegin(Id : LongInt; S : String);
Begin
  S := Tr(S);
  WrW(LongInt(@MenuTpl) + MenuLen, $11);           { MIS_TEXT Or MIS_SUBMENU }
  WrW(LongInt(@MenuTpl) + MenuLen + 2, 0);
  WrW(LongInt(@MenuTpl) + MenuLen + 4, Id);
  MenuLen := MenuLen + 6;
  PutZ(LongInt(@MenuTpl) + MenuLen, S);
  MenuLen := MenuLen + Length(S) + 1;
  MenuSubOuter := MenuCnt + 1;
  MenuSubHdr := MenuLen;
  MenuLen := MenuLen + 6;
  MenuCnt := 0;
End;

Procedure MenuSubEnd;
Begin
  WrW(LongInt(@MenuTpl) + MenuSubHdr, MenuLen - MenuSubHdr);
  WrW(LongInt(@MenuTpl) + MenuSubHdr + 2, 0);
  WrW(LongInt(@MenuTpl) + MenuSubHdr + 4, MenuCnt);
  MenuCnt := MenuSubOuter;
End;

{ Nouveau : dossier, document texte, image bitmap, document HTML,
  fichier de commandes }
Procedure MenuNew;
Begin
  MenuSubBegin(199, '~Nouveau');
  MenuAdd(CM_NEWDIR, '~Dossier');
  MenuAdd(0, '');
  MenuAdd(CM_NEWTXT, 'Document ~texte');
  MenuAdd(CM_NEWBMP, '~Image bitmap');
  MenuAdd(CM_NEWHTML, 'Document ~HTML');
  MenuAdd(CM_NEWCMD, '~Fichier de commandes');
  MenuSubEnd;
End;

Procedure MenuShow(V, X, Y, First : LongInt);
Begin
  WrW(LongInt(@MenuTpl), MenuLen); WrW(LongInt(@MenuTpl) + 2, 0); WrW(LongInt(@MenuTpl) + 4, MenuCnt);
  If MenuH <> 0 Then Dummy := WinDestroyWindow(MenuH);
  MenuH := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuTpl));
  If MenuH <> 0 Then Dummy := WinPopupMenu(Vw(V)^.Client, Vw(V)^.Client, MenuH, X, Y, First, 0);
End;

{ menu contextuel de la banderole des trophees (bouton 2) }
Procedure BanMenu(V, X, Y : LongInt);
Begin
  MenuView := V; MenuItem := -1;
  MenuStart;
  MenuAddX(CM_BANEXP, '~Exporter les statistiques', FnBanExport = 0);
  MenuAddX(CM_BANIMP, '~Importer les statistiques...', Not FileExists(GameStatPath));
  MenuAdd(0, '');
  MenuAddX(CM_BANSTAT, '~Statistiques d'#130'taill'#130'es...', Not FileExists(GameStatPath));
  MenuShow(V, X, Y, CM_BANEXP);
End;

Function ClipAvail : Boolean; Forward;
Function IsFileItem(K : LongInt) : Boolean; Forward;
Function Deletable(K : LongInt) : Boolean; Forward;

{ vue d'un vrai repertoire (bureau ou dossier) : on peut y coller }
Function PasteView(V : LongInt) : Boolean;
Begin
  PasteView := (Vw(V)^.Kind = VK_DESK) Or (Vw(V)^.Kind = VK_DIR);
End;

{ lettre d'un objet qui est la racine d'un lecteur local ('D:\'), ou ' '
  (CD-ROM, lecteur reseau, autre objet) }
Function DriveOfItem(K : LongInt) : Char;
Var P : String; C : Char;
Begin
  DriveOfItem := ' ';
  If (K < 0) Or (It(K)^.Obj <> OB_DIR) Or (It(K)^.Icon = IC_CDROM) Then Exit;
  P := It(K)^.Path;
  { 'X:\' pour les disques, 'A:' pour la disquette }
  If (Length(P) = 3) And (P[3] = '\') Then P := Copy(P, 1, 2);
  If (Length(P) <> 2) Or (P[2] <> ':') Then Exit;
  C := UpCase(P[1]);
  If (C < 'A') Or (C > 'Z') Then Exit;
  If Ord(C) - 65 = KDiskCtl(12, 0, 0) Then Exit;
  If (C >= 'C') And (RemoteOf(Ord(C) - 65) <> '') Then Exit;
  DriveOfItem := C;
End;

Procedure ContextMenu(V, K, X, Y : LongInt);
Var J, Ob : LongInt; AllDel, AllFile, One : Boolean;
Begin
  MenuView := V; MenuItem := K;
  MenuStart;
  If K >= 0 Then
  Begin
    GatherSel(V, K);
    AllDel := True; AllFile := True;
    For J := 0 To SelN - 1 Do
    Begin
      If Not Deletable(SelK[J]) Then AllDel := False;
      If Not IsFileItem(SelK[J]) Or (It(SelK[J])^.Shadow <> 0) Then AllFile := False;
    End;
    One := SelN = 1;
    Ob := It(K)^.Obj;
    MenuAdd(CM_OPEN, '~Ouvrir');
    If One And (Ob = OB_DIR) And (It(K)^.Path <> '') Then
    Begin
      If ExplorerPath <> '' Then MenuAdd(CM_EXPLHERE, 'Ouvrir dans l''~Explorateur');
      MenuAdd(CM_CMDITEM, '~Invite de commandes ici');
    End;
    If One And ((Ob = OB_BATCH) Or (Ob = OB_HTML) Or (Ob = OB_DATA) Or (Ob = OB_TEXT)) And
       FileExists('C:\NOTEPAD.EXE') Then MenuAdd(CM_EDIT, '~Modifier (Bloc-notes)');
    { lecteur local (dossier Lecteurs ou son raccourci) : Analyser/Reparer
      (ScanDisk), Formater (Formatage), Copier le disque (Copie de disque) }
    If One And (DriveOfItem(K) <> ' ') Then
    Begin
      MenuAdd(0, '');
      MenuAddX(CM_CHKDISK, '~Analyser/R'#130'parer le disque...', Not FileExists('C:\SCANDISK.EXE'));
      MenuAddX(CM_FMTDISK, '~Formater le disque...', Not FileExists('C:\FORMATER.EXE'));
      MenuAddX(CM_COPYDISK, 'Co~pier le disque...', Not FileExists('C:\COPYDISK.EXE'));
    End;
    MenuAdd(0, '');
    MenuAddX(CM_CUT, 'Co~uper' + Chr(9) + 'Ctrl+X', Not AllDel);
    MenuAdd(CM_COPY, '~Copier' + Chr(9) + 'Ctrl+C');
    If One And (Ob = OB_DIR) And (It(K)^.Path <> '') Then
      MenuAddX(CM_PASTE, 'C~oller' + Chr(9) + 'Ctrl+V', Not ClipAvail);
    MenuAdd(0, '');
    If (Ob >= OB_TPLDIR) And (Ob <= OB_TPLCMD) Then MenuAdd(CM_CREATE, 'Cr'#130'er un ~autre')
    Else MenuAdd(CM_SHADOW, 'Cr'#130'er un ~raccourci');
    MenuAddX(CM_DELETE, '~Supprimer...' + Chr(9) + 'Suppr', Not AllDel);
    MenuAddX(CM_RENAME, 'Re~nommer...' + Chr(9) + 'F2', Not (One And Deletable(K)));
    MenuAdd(0, '');
    MenuAdd(CM_PROPS, '~Propri'#130't'#130's');
  End
  Else If Vw(V)^.Kind = VK_DESK Then
  Begin
    MenuNew;
    MenuAdd(0, '');
    MenuAddX(CM_PASTE, 'C~oller' + Chr(9) + 'Ctrl+V', Not ClipAvail);
    MenuAddX(CM_PASTESH, 'Coller le ra~ccourci', Not ClipAvail);
    MenuAdd(CM_SELALL, 'S'#130'lectionner ~tout' + Chr(9) + 'Ctrl+A');
    MenuAdd(0, '');
    MenuAdd(CM_REFRESH, '~Actualiser' + Chr(9) + 'F5');
    MenuAdd(CM_ARRANGE, '~R'#130'organiser');
    MenuSort(V);
    MenuAdd(0, '');
    MenuAdd(CM_WINLIST, '~Liste des fen'#136'tres');
    If TaskMgrPath <> '' Then MenuAdd(CM_TASKMGR, '~Gestionnaire des t'#131'ches');
    If ExplorerPath <> '' Then MenuAdd(CM_EXPLORER, '~Explorateur OS2-Zero');
    If BrowserPath <> '' Then MenuAdd(CM_BROWSER, '~Navigateur Web');
    MenuAdd(CM_INFO, '~Informations syst'#138'me');
    MenuAdd(CM_SETTINGS, '~Param'#138'tres du syst'#138'me...');
    MenuAdd(CM_HELP, 'Ai~de');
    MenuAdd(0, '');
    MenuAdd(CM_SHUTDOWN, 'A~rr'#136't...');
  End
  Else
  Begin
    If Vw(V)^.Kind = VK_DIR Then
    Begin
      MenuNew;
      MenuAdd(0, '');
      MenuAddX(CM_PASTE, 'C~oller' + Chr(9) + 'Ctrl+V', Not ClipAvail);
      MenuAddX(CM_PASTESH, 'Coller le ra~ccourci', Not ClipAvail);
    End;
    MenuAdd(CM_SELALL, 'S'#130'lectionner ~tout' + Chr(9) + 'Ctrl+A');
    MenuAdd(CM_SELINV, '~Inverser la s'#130'lection');
    MenuSort(V);
    MenuAdd(0, '');
    MenuAdd(CM_REFRESH, '~Actualiser' + Chr(9) + 'F5');
    If Vw(V)^.Kind = VK_DIR Then
    Begin
      MenuAdd(CM_PARENT, '~Dossier parent');
      If ExplorerPath <> '' Then MenuAdd(CM_EXPLHERE, 'Ouvrir dans l''~Explorateur');
      MenuAdd(CM_CMDHERE, '~Invite de commandes ici');
      MenuAdd(CM_PROPS, '~Propri'#130't'#130's');
    End;
    MenuAdd(0, '');
    MenuAdd(CM_CLOSE, '~Fermer');
  End;
  If K >= 0 Then MenuShow(V, X, Y, CM_OPEN)
  Else If (Vw(V)^.Kind = VK_DESK) Or (Vw(V)^.Kind = VK_DIR) Then MenuShow(V, X, Y, 199)
  Else MenuShow(V, X, Y, CM_SELALL);
End;

{ ==================================================================== }
{ Fenetres                                                              }
{ ==================================================================== }

Function NewView(Kind : LongInt; Path, Title : String) : LongInt;
Var K, F : LongInt;
Begin
  F := -1;
  For K := ViewCap - 1 DownTo 0 Do
    If Vw(K)^.Use = 0 Then F := K;
  If F < 0 Then
  Begin
    F := ViewCap;
    Grow(ViewBuf, ViewCap, SizeOf(TView));
  End;
  If F >= 0 Then
  Begin
    Vw(F)^.Use := 1; Vw(F)^.Kind := Kind; Vw(F)^.Path := Path; Vw(F)^.Title := Title; Vw(F)^.Sel := -1; Vw(F)^.Top := 0;
    Vw(F)^.Max := 0; Vw(F)^.Frame := 0; Vw(F)^.Client := 0; Vw(F)^.List := 0; Vw(F)^.Hidden := 0;
  End;
  NewView := F;
End;

{ la fenetre utilisee le plus recemment reprend la main }
Procedure ActivateLast;
Var K, B : LongInt;
Begin
  B := -1;
  For K := 0 To ViewCap - 1 Do
    If (Vw(K)^.Use <> 0) And (Vw(K)^.Frame <> 0) Then
      If (WinQueryWindowULong(Vw(K)^.Frame, QWL_STYLE) And WS_MINIMIZED) = 0 Then
        If (B < 0) Or (Vw(K)^.Stamp > Vw(B)^.Stamp) Then B := K;
  If B >= 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Vw(B)^.Frame)
  Else If Desk <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Desk);
End;

Procedure CloseView(V : LongInt);
Begin
  If (V < 0) Or (Vw(V)^.Use = 0) Or (Vw(V)^.Kind = VK_DESK) Then Exit;
  ClearItems(V);
  Vw(V)^.Use := 0;
  If Vw(V)^.Frame <> 0 Then Dummy := WinDestroyWindow(Vw(V)^.Frame);
  Vw(V)^.Frame := 0; Vw(V)^.Client := 0;
  ActivateLast;
End;

Function OpenFrame(V : LongInt; Cls : String; Fl, X, Y, W, H : LongInt) : Boolean;
Var Fr, Cl, Flags : LongInt;
Begin
  Flags := Fl;
  Creating := V;
  Cl := 0;
  Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flags), Z(Cls), Z2(TrTitle(Vw(V)^.Title)), 0, 0, 0, LongInt(@Cl));
  Creating := -1;
  If (Fr = 0) Or (Cl = 0) Then
  Begin
    Vw(V)^.Use := 0;
    OpenFrame := False;
    Exit;
  End;
  Vw(V)^.Frame := Fr; Vw(V)^.Client := Cl;
  Inc(Stamp);
  Vw(V)^.Stamp := Stamp;
  Dummy := WinSetWindowPos(Fr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
  OpenFrame := True;
End;

Function FindView(Kind : LongInt; Path : String) : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  For K := 0 To ViewCap - 1 Do
    If (Vw(K)^.Use <> 0) And (Vw(K)^.Kind = Kind) And (UpStr(Vw(K)^.Path) = UpStr(Path)) Then R := K;
  FindView := R;
End;

Procedure ActivateView(V : LongInt);
Begin
  Inc(Stamp);
  Vw(V)^.Stamp := Stamp;
  If Vw(V)^.Frame = 0 Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, Vw(V)^.Client);
    Exit;
  End;
  If (WinQueryWindowULong(Vw(V)^.Frame, QWL_STYLE) And WS_MINIMIZED) <> 0 Then
    Dummy := WinSetWindowPos(Vw(V)^.Frame, HWND_TOP, 0, 0, 0, 0, SWP_RESTORE Or SWP_ZORDER Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Vw(V)^.Frame);
End;

Function NViews : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To ViewCap - 1 Do
    If (Vw(K)^.Use <> 0) And (Vw(K)^.Kind <> VK_DESK) Then Inc(N);
  NViews := N;
End;

Procedure OpenFolder(Kind : LongInt; Path, Title : String);
Var V, N : LongInt;
Begin
  { parametres du systeme (Fenetre) : fenetre existante ou nouvelle }
  If CfgWin = 0 Then V := FindView(Kind, Path) Else V := -1;
  If V >= 0 Then
  Begin
    ActivateView(V);
    Exit;
  End;
  V := NewView(Kind, Path, Title);
  If V < 0 Then
  Begin
    ShowMsg('Trop de fen'#136'tres ouvertes. Fermez-en une.', 'Bureau', MB_OK Or MB_WARNING);
    Exit;
  End;
  N := NViews Mod 6;
  { le dossier Jeux (vingt jeux) s'ouvre plus grand : cinq colonnes }
  If Kind = VK_GAMES Then
  Begin
    { GAMERS.DLL : trophees du joueur dans la banderole du haut }
    BanLoad;
    If Not OpenFrame(V, 'WPFolder', FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or
                     FCF_SIZEBORDER Or FCF_VERTSCROLL, 8 + N * 12, MaxI(0, ScrH - 464 - N * 20), 612, 390 + BanHt) Then Exit;
  End
  Else If Not OpenFrame(V, 'WPFolder', FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or
               FCF_VERTSCROLL, 130 + N * 24, ScrH - 330 - N * 24, 420, 300) Then Exit;
  Begin
    Populate(V);
    { premier objet choisi (clavier) }
    For N := ItemCap - 1 DownTo 0 Do
      If (It(N)^.Use <> 0) And (It(N)^.View = V) Then Vw(V)^.Sel := N;
    Dummy := WinInvalidateRect(Vw(V)^.Client, 0, 1);
  End;
End;

{ visionneuse : lignes du fichier dans une liste }
Procedure OpenViewer(Path : String);
Var V, H, A, N, K, C, NLines : LongInt; LineS : String; B : Array[0..259] Of Byte;
Begin
  V := FindView(VK_VIEWER, Path);
  If V >= 0 Then
  Begin
    ActivateView(V);
    Exit;
  End;
  V := NewView(VK_VIEWER, Path, Path);
  If V < 0 Then Exit;
  If Not OpenFrame(V, 'WPView', FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER,
                   60, 60, 520, 360) Then Exit;
  H := 0; A := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then
  Begin
    PutZ(LongInt(@B), '(fichier illisible)');
    Dummy := WinSendMsg(Vw(V)^.List, LM_INSERTITEM, -1, LongInt(@B));
    Exit;
  End;
  LineS := ''; NLines := 0;
  Repeat
    N := 0;
    If DosRead(H, LongInt(@FileBuf), 4096, LongInt(@N)) <> 0 Then N := 0;
    For K := 0 To N - 1 Do
    Begin
      C := FileBuf[K];
      If C = 10 Then
      Begin
        If NLines < 2000 Then
        Begin
          PutZ(LongInt(@B), LineS);
          Dummy := WinSendMsg(Vw(V)^.List, LM_INSERTITEM, -1, LongInt(@B));
        End;
        Inc(NLines);
        LineS := '';
      End
      Else If C = 9 Then
      Begin
        Repeat
          If Length(LineS) < 250 Then LineS := LineS + ' ';
        Until (Length(LineS) Mod 8 = 0) Or (Length(LineS) >= 250);
      End
      Else If (C >= 32) And (Length(LineS) < 250) Then LineS := LineS + Chr(C);
    End;
  Until N <= 0;
  If (LineS <> '') And (NLines < 2000) Then
  Begin
    PutZ(LongInt(@B), LineS);
    Dummy := WinSendMsg(Vw(V)^.List, LM_INSERTITEM, -1, LongInt(@B));
  End;
  Dummy := DosClose(H);
  Dummy := WinSendMsg(Vw(V)^.List, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, Vw(V)^.List);
End;

{ liste des fenetres (Ctrl+Echap) }
Procedure FillWinList(V : LongInt);
Var K : LongInt; B : Array[0..259] Of Byte; Info : Array[0..15] Of LongInt;
Begin
  Dummy := WinSendMsg(Vw(V)^.List, LM_DELETEALL, 0, 0);
  PutZ(LongInt(@B), 'Bureau');
  Dummy := WinSendMsg(Vw(V)^.List, LM_INSERTITEM, -1, LongInt(@B));
  For K := 0 To ViewCap - 1 Do
    If (Vw(K)^.Use <> 0) And (Vw(K)^.Kind <> VK_DESK) And (Vw(K)^.Kind <> VK_LIST) Then
    Begin
      PutZ(LongInt(@B), Vw(K)^.Title);
      Dummy := WinSendMsg(Vw(V)^.List, LM_INSERTITEM, -1, LongInt(@B));
    End;
  { sessions plein ecran (programmes lances, mode texte ou graphique) }
  WlViews := WinSendMsg(Vw(V)^.List, LM_QUERYITEMCOUNT, 0, 0);
  WlNS := 0;
  For K := 0 To 15 Do
    If (WlNS < 32) And (KSes(7, K, LongInt(@Info)) = 1) Then
      { (les sessions graphiques plein ecran, comme WIN-OS/2, y sont aussi) }
      If (Info[3] > 0) And (K <> KSes(10, 0, 0)) Then
      Begin
        PutZ(LongInt(@B), GetZ(LongInt(@Info) + 16) + ' (plein '#130'cran)');
        Dummy := WinSendMsg(Vw(V)^.List, LM_INSERTITEM, -1, LongInt(@B));
        WlSess[WlNS] := K;
        Inc(WlNS);
      End;
  Dummy := WinSendMsg(Vw(V)^.List, LM_SELECTITEM, 0, 1);
End;

Procedure OpenWinList;
Var V : LongInt;
Begin
  V := FindView(VK_LIST, '');
  If V < 0 Then
  Begin
    V := NewView(VK_LIST, '', 'Liste des fen'#136'tres');
    If V < 0 Then Exit;
    If Not OpenFrame(V, 'WPList', FCF_TITLEBAR Or FCF_SYSMENU, (ScrW - 320) Div 2, (ScrH - 240) Div 2, 320, 240) Then
      Exit;
  End
  Else ActivateView(V);
  FillWinList(V);
  Dummy := WinSetFocus(HWND_DESKTOP, Vw(V)^.List);
End;

Procedure WinListChoose(V : LongInt);
Var Sel, K, N, T : LongInt;
Begin
  Sel := WinSendMsg(Vw(V)^.List, LM_QUERYSELECTION, -1, 0);
  T := -1;
  If (Sel >= WlViews) And (Sel - WlViews < WlNS) Then
  Begin
    { session plein ecran : au premier plan }
    CloseView(V);
    Dummy := KSes(3, WlSess[Sel - WlViews], 0);
    Exit;
  End;
  If Sel = 0 Then T := 0
  Else If Sel > 0 Then
  Begin
    N := 0;
    For K := 0 To ViewCap - 1 Do
      If (Vw(K)^.Use <> 0) And (Vw(K)^.Kind <> VK_DESK) And (Vw(K)^.Kind <> VK_LIST) Then
      Begin
        Inc(N);
        If N = Sel Then T := K;
      End;
  End;
  CloseView(V);
  If T = 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Desk)
  Else If T > 0 Then ActivateView(T);
End;

{ ==================================================================== }
{ Programmes                                                            }
{ ==================================================================== }

{ cacher les fenetres du bureau pendant un programme }
Procedure HideAll;
Var K : LongInt;
Begin
  If MenuH <> 0 Then Dummy := WinDestroyWindow(MenuH);
  MenuH := 0;
  For K := 0 To ViewCap - 1 Do
    If Vw(K)^.Use <> 0 Then
    Begin
      If Vw(K)^.Frame <> 0 Then
      Begin
        Vw(K)^.Hidden := WinIsWindowVisible(Vw(K)^.Frame);
        If Vw(K)^.Hidden <> 0 Then Dummy := WinShowWindow(Vw(K)^.Frame, 0);
      End;
    End;
  If Desk <> 0 Then Dummy := WinShowWindow(Desk, 0);
End;

Procedure SetDeskColor;
Var C : LongInt;
Begin
  C := DeskColor;
  Dummy := WinSetSysColors(HWND_DESKTOP, 0, 2, -24, 1, LongInt(@C));
End;

Procedure ShowAll(Act : LongInt);
Var K : LongInt;
Begin
  SetDeskColor;
  If Desk <> 0 Then Dummy := WinShowWindow(Desk, 1);
  For K := 0 To ViewCap - 1 Do
    If (Vw(K)^.Use <> 0) And (Vw(K)^.Frame <> 0) And (Vw(K)^.Hidden <> 0) Then Dummy := WinShowWindow(Vw(K)^.Frame, 1);
  If (Act <> 0) And (ViewOf(Act) >= 0) Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Act)
  Else If Desk <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Desk);
  Dummy := WinInvalidateRect(HWND_DESKTOP, 0, 1);
End;

{ attendre une touche (programme en mode texte) }
Procedure WaitKey(Code : LongInt);
Var Ki : Array[0..15] Of Byte; S : String; At : Byte;
Begin
  S := ' Programme termin'#130' (code ' + IStr(Code) + '). Appuyez sur une touche pour revenir au bureau. ';
  At := $70;
  Dummy := VioWrtCharStrAtt(Z(S), Length(S), 24, 0, LongInt(@At), 0);
  Dummy := KbdCharIn(LongInt(@Ki), 0, 0);
End;

{ lancer un programme (DosExecPgm synchrone) dans le repertoire Dir }
Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  BaseName := Copy(S, K + 1, 255);
End;

{ programme de Presentation Manager ? En-tete LX/LE (indicateurs du
  module : 300h, application PM), NE (type d'application 300h) ou PE
  (table d'importation : PMWIN, PMGPI ou PMMERGE). Un tel programme est
  lance dans la session de PM, comme les objets du bureau : une nouvelle
  session plein ecran passerait l'ecran en mode texte puis le rendrait a
  PM aussitot (affichage perdu en 1024 x 768 x 32 bits). }
Var
  PmH, PmNSec, PmOptEnd : LongInt;
  PmB : Array[0..255] Of Byte;
  { programme compresse par MKZEXE (descripteur 'OS2Z' en 1Ch de l'en-tete
    MZ) : le noyau lit le programme d'origine (KrnTaskCtl 130 ; l'en-tete
    et la table d'importation sont gardes en clair, rien n'est
    decompresse) }
  PmZip : Boolean;
  PmZName : Array[0..259] Of Byte;
  PmZBlk : Array[0..2] Of LongInt;

Function PmReadAt(Pos, N : LongInt) : Boolean;
Var A : LongInt;
Begin
  A := 0;
  PmReadAt := False;
  If PmZip Then
  Begin
    PmZBlk[0] := Pos; PmZBlk[1] := LongInt(@PmB); PmZBlk[2] := N;
    PmReadAt := KTrapCtl(130, LongInt(@PmZName), LongInt(@PmZBlk), 0) = N;
    Exit;
  End;
  If DosSetFilePtr(PmH, Pos, 0, LongInt(@A)) <> 0 Then Exit;
  A := 0;
  If DosRead(PmH, LongInt(@PmB), N, LongInt(@A)) <> 0 Then Exit;
  PmReadAt := A = N;
End;

Function PmW(I : LongInt) : LongInt;
Begin
  PmW := PmB[I] Or (PmB[I + 1] Shl 8);
End;

Function PmD(I : LongInt) : LongInt;
Begin
  PmD := PmW(I) Or (PmW(I + 2) Shl 16);
End;

{ deplacement dans le fichier d'une adresse virtuelle relative (PE) }
Function PmFileOfs(R : LongInt) : LongInt;
Var I, VS, VA, Raw, RS : LongInt;
Begin
  PmFileOfs := -1;
  For I := 0 To PmNSec - 1 Do
    If PmReadAt(PmOptEnd + I * 40, 40) Then
    Begin
      VS := PmD(8); VA := PmD(12); RS := PmD(16); Raw := PmD(20);
      If VS < RS Then VS := RS;
      If (R >= VA) And (R < VA + VS) Then
      Begin
        PmFileOfs := R - VA + Raw;
        Exit;
      End;
    End;
End;

Function IsPmProgram(Path : String) : Boolean;
Var A, Ne, Imp, Off, K, J, Rva, NmOff, Opt : LongInt; S : String; R : Boolean;
Begin
  IsPmProgram := False;
  R := False;
  PmH := 0; A := 0;
  PmZip := False;
  If DosOpen(Z(Path), LongInt(@PmH), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  If PmReadAt(0, 64) And (PmB[0] = Ord('M')) And (PmB[1] = Ord('Z')) Then
  Begin
    If PmD($1C) = $5A32534F Then
    Begin
      { 'OS2Z' : lectures suivantes par le noyau }
      For K := 1 To Length(Path) Do PmZName[K - 1] := Ord(Path[K]);
      PmZName[Length(Path)] := 0;
      PmZip := True;
    End;
    Ne := PmD($3C);
    If (Ne > 0) And PmReadAt(Ne, 248) Then
    Begin
      If (PmB[0] = Ord('L')) And ((PmB[1] = Ord('X')) Or (PmB[1] = Ord('E'))) Then
        R := (PmD($10) And $700) = $300
      Else If (PmB[0] = Ord('N')) And (PmB[1] = Ord('E')) Then
        R := (PmW($0C) And $300) = $300
      Else If (PmB[0] = Ord('P')) And (PmB[1] = Ord('E')) And (PmB[2] = 0) And (PmB[3] = 0) Then
      Begin
        PmNSec := PmW(6); Opt := Ne + 24; PmOptEnd := Opt + PmW(20);
        If PmW(24) = $20B Then Imp := PmD(24 + 120) Else Imp := PmD(24 + 104);
        Off := -1;
        If (Imp <> 0) And (PmNSec > 0) And (PmNSec < 64) Then Off := PmFileOfs(Imp);
        K := 0;
        While (Off > 0) And (K < 64) Do
        Begin
          If Not PmReadAt(Off + K * 20, 20) Then K := 64
          Else
          Begin
            Rva := PmD(12);
            If Rva = 0 Then K := 64
            Else
            Begin
              NmOff := PmFileOfs(Rva);
              S := '';
              If (NmOff > 0) And PmReadAt(NmOff, 16) Then
              Begin
                J := 0;
                While (J < 16) And (PmB[J] <> 0) Do
                Begin
                  S := S + UpCase(Chr(PmB[J]));
                  Inc(J);
                End;
              End;
              If (Copy(S, 1, 5) = 'PMWIN') Or (Copy(S, 1, 5) = 'PMGPI') Or (Copy(S, 1, 7) = 'PMMERGE') Then
              Begin
                R := True;
                K := 64;
              End;
              Inc(K);
            End;
          End;
        End;
      End;
    End;
  End;
  Dummy := DosClose(PmH);
  IsPmProgram := R;
End;


{ lancement d'un objet programme (RunPgmObj) : bloc d'environnement des
  parametres DOS (passe a DosExecPgm), parametres d'une fenetre (RunWindowOf)
  et titre de la session }
Var
  RunEnv : LongInt;
  RunArgs, RunTitle : String;
  RunEnvBuf : Array[0..8191] Of Byte;

Procedure RunProgram(Prog, Params, Dir : String; Pause : Boolean);
Var Res : Array[0..1] Of LongInt; Rc, Act, K, S : LongInt; D, T : String;
Begin
  Act := WinQueryActiveWindow(HWND_DESKTOP);
  If Dir <> '' Then
  Begin
    If (Length(Dir) >= 2) And (Dir[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(Dir[1])) - 64);
    D := Dir;
    If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
    Dummy := DosSetCurrentDir(Z(D));
  End;
  { arguments : programme, nul, parametres, nul, nul }
  PutZ(LongInt(@ArgBuf), Prog);
  K := Length(Prog) + 1;
  PutZ(LongInt(@ArgBuf) + K, Params);
  WrB(LongInt(@ArgBuf) + K + Length(Params) + 1, 0);
  { nouvelle session plein ecran (un programme de PM la quitte pour la
    session de Presentation Manager) ; le bureau continue de s'executer }
  If RunTitle <> '' Then T := RunTitle
  Else If (Params = '') And (Prog = Comspec) Then T := 'Invite de commandes OS/2'
  Else If (Params = '') And (UpStr(Prog) = 'C:\BASH.EXE') Then T := 'Bash'
  Else T := UpStr(BaseName(Prog));
  S := KSes(4, Z(T), 0);
  If S < 0 Then
  Begin
    ShowMsg('Trop de sessions : fermez un programme.', 'Bureau', MB_OK Or MB_WARNING);
    Exit;
  End;
  If Pause Then Dummy := KSes(16, S, 1);
  Dummy := KSes(12, S, 0);
  PutZ(LongInt(@NameZ2), Prog);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), RunEnv, LongInt(@Res), LongInt(@NameZ2));
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, S, 0);
    ShowMsg('SYS1041: Impossible de lancer ' + Prog + ' (erreur ' + IStr(Rc) + ').', 'Bureau', MB_OK Or MB_ERROR);
  End
  Else Dummy := KSes(3, S, 0);
End;

{ fenetre OS/2 : l'interpreteur de commandes dans une nouvelle session
  montree dans une fenetre de PM par PMVIOP.DLL (bouclier VIO) ; si la
  console ne peut etre creee, la session passe en plein ecran }
Procedure RunWindowOf(Prog, Title, Dir : String);
Var Res : Array[0..1] Of LongInt; Rc, K, S, Hc : LongInt; D : String;
Begin
  If Dir <> '' Then
  Begin
    If (Length(Dir) >= 2) And (Dir[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(Dir[1])) - 64);
    D := Dir;
    If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
    Dummy := DosSetCurrentDir(Z(D));
  End;
  PutZ(LongInt(@ArgBuf), Prog);
  K := Length(Prog) + 1;
  { parametres de l'objet programme (RunArgs, vide sinon) }
  PutZ(LongInt(@ArgBuf) + K, RunArgs);
  WrB(LongInt(@ArgBuf) + K + Length(RunArgs) + 1, 0);
  S := KSes(4, Z(Title), 0);
  If S < 0 Then
  Begin
    ShowMsg('Trop de sessions : fermez un programme.', 'Bureau', MB_OK Or MB_WARNING);
    Exit;
  End;
  Dummy := KSes(12, S, 0);
  PutZ(LongInt(@NameZ2), Prog);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), RunEnv, LongInt(@Res), LongInt(@NameZ2));
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, S, 0);
    ShowMsg('SYS1041: Impossible de lancer ' + Prog + ' (erreur ' + IStr(Rc) + ').', 'Bureau', MB_OK Or MB_ERROR);
    Exit;
  End;
  If ShieldOk = 0 Then
  Begin
    Dummy := WinInitShield(Hab, Hmq);
    ShieldOk := 1;
  End;
  Hc := 0;
  If WinCreateConsole(HWND_DESKTOP, Z(Title), 1 Or 2 Or (S Shl 8), LongInt(@Hc)) <> 0 Then
    Dummy := KSes(3, S, 0);
End;

Procedure RunWindow(Dir : String);
Begin
  RunWindowOf(Comspec, 'Fen'#136'tre OS/2', Dir);
End;

{ ==================================================================== }
{ Actions                                                               }
{ ==================================================================== }

Procedure SysInfo;
Var Q : Array[0..31] Of LongInt; T : String;
Begin
  Q[0] := 0;
  Dummy := DosQuerySysInfo(1, 26, LongInt(@Q), 104);
  T := 'OS/2-0, clone d''OS/2 (version ' + IStr(Q[10]) + '.' + IStr(Q[11]) + '). M'#130'moire : ' +
       IStr(Q[16] Div 1024) + ' Ko. Depuis le d'#130'marrage : ' + IStr(Q[13] Div 1000) + ' s. Bureau : PMSHELL.EXE.';
  ShowMsg(T, 'Informations syst'#138'me', MB_OK Or MB_INFORMATION);
End;

Procedure Help;
Begin
  ShowMsg('Souris : clic pour choisir, double clic pour ouvrir, bouton 2 pour le menu. Clavier : fl'#138'ches, Entr'#130'e, ' +
      'Maj+F10 (menu), Ctrl+'#144'chap (fen'#136'tres), F5, Suppr, Retour arri'#138're, Alt+F4.', 'Aide du bureau',
      MB_OK Or MB_INFORMATION);
End;

Procedure Shutdown;
Var Ki : Array[0..15] Of Byte; S : String; At : Byte; K : LongInt;
Begin
  If CfgConf[2] <> 0 Then
    If WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z('L''arr'#136't du syst'#138'me ferme toutes les fen'#136'tres. Voulez-vous ' +
                     'arr'#136'ter le syst'#138'me ?'), Z2('Arr'#136't'), 0, MB_OKCANCEL Or MB_QUERY Or MB_MOVEABLE) <> MBID_OK Then Exit;
  For K := 0 To ViewCap - 1 Do
    If (Vw(K)^.Use <> 0) And (Vw(K)^.Kind <> VK_DESK) Then CloseView(K);
  Dummy := DosShutdown(0);
  HideAll;
  Dummy := WinSuspendScreen;
  At := $1F;
  Ki[0] := 32; Ki[1] := $1F;
  Dummy := VioScrollUp(0, 0, 24, 79, 25, LongInt(@Ki), 0);
  S := 'L''arr'#136't est termin'#130'.';
  Dummy := VioWrtCharStrAtt(Z(S), Length(S), 10, (80 - Length(S)) Div 2, LongInt(@At), 0);
  S := 'Vous pouvez maintenant mettre l''ordinateur hors tension,';
  Dummy := VioWrtCharStrAtt(Z(S), Length(S), 12, (80 - Length(S)) Div 2, LongInt(@At), 0);
  S := 'ou appuyer sur Ctrl+Alt+Suppr pour red'#130'marrer.';
  Dummy := VioWrtCharStrAtt(Z(S), Length(S), 13, (80 - Length(S)) Div 2, LongInt(@At), 0);
  Dummy := VioSetCurPos(24, 79, 0);
  { mise hors tension (ACPI, etat S5 : VirtualBox, VMware, QEMU et les PC
    reels ferment la machine) ; si elle est impossible, le message reste }
  Dummy := DosSleep(700);
  Dummy := KDiskCtl(16, 0, 0);
  { Ctrl+Alt+Suppr est rendu au noyau (redemarrage) }
  Dummy := KSes(24, 2, 0);
  Repeat
    If KbdCharIn(LongInt(@Ki), 0, 0) <> 0 Then Dummy := DosSleep(100);
  Until False;
End;

{ argument d'un chemin avec des espaces : entre guillemets (le runtime
  d'OS2PC et CMD.EXE en font un seul parametre) }
Function QArg(S : String) : String;
Begin
  If (Pos(' ', S) > 0) And (Copy(S, 1, 1) <> '"') Then QArg := '"' + S + '"' Else QArg := S;
End;

Procedure RunPm(P, Params : String); Forward;

{ ==================================================================== }
{ Securite d'OS/2 (Ctrl+Alt+Suppr), comme Windows NT et Pasdows 95 : le  }
{ noyau signale la combinaison au bureau (KrnSesCtl 24) au lieu de       }
{ redemarrer ; boite Verrouiller l'ordinateur, Fermer la session,        }
{ Arreter, Gestionnaire des taches, Annuler                              }
{ ==================================================================== }

Const
  SEC_LOCK = 1; SEC_LOGOFF = 2; SEC_SHUT = 3; SEC_TASKS = 4; SEC_CANCEL = 5;

Function SecProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Ps, Fl, Ch, Vk, I2 : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  SecProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        DrawIcon(Ps, IC_SYSTEM, 16, Rc[3] - 50);
        GText(Ps, 64, Rc[3] - 28, 'OS/2-0', CLR_BLACK, CLR_PALEGRAY);
        GText(Ps, 65, Rc[3] - 28, 'OS/2-0', CLR_BLACK, CLR_PALEGRAY);
        GText(Ps, 64, Rc[3] - 48, 'Ouvert en tant que : Utilisateur', CLR_BLACK, CLR_PALEGRAY);
        GText(Ps, 16, Rc[3] - 86, 'Utilisez le Gestionnaire des t'#131'ches pour fermer une', CLR_BLACK, CLR_PALEGRAY);
        GText(Ps, 16, Rc[3] - 104, 'application qui ne r'#130'pond pas.', CLR_BLACK, CLR_PALEGRAY);
        GLn(Ps, 10, Rc[3] - 122, Rc[2] - 10, Rc[3] - 122, CLR_DARKGRAY);
        GLn(Ps, 10, Rc[3] - 123, Rc[2] - 10, Rc[3] - 123, CLR_WHITE);
        Dummy := WinEndPaint(Ps);
      End;
    WM_COMMAND :
      If (Lo16(Mp1) >= SEC_LOCK) And (Lo16(Mp1) <= SEC_CANCEL) Then SecEnd := Lo16(Mp1);
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Ch := Lo16(Mp2); Vk := Hi16(Mp2);
        SecProc := 1;
        If (Fl And KC_KEYUP) <> 0 Then SecProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ESC) Or (Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
        Begin
          SecEnd := SEC_CANCEL;
          If Vk <> VK_ESC Then
            For I2 := SEC_LOCK To SEC_TASKS Do
              If WinQueryFocus(HWND_DESKTOP) = WinWindowFromID(H, I2) Then SecEnd := I2;
        End
        Else If (Fl And KC_CHAR) <> 0 Then
          Case UpCase(Chr(Ch And 255)) Of
            'V' : SecEnd := SEC_LOCK;
            'F' : SecEnd := SEC_LOGOFF;
            'A' : SecEnd := SEC_SHUT;
            'G' : SecEnd := SEC_TASKS;
          Else
            SecProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          End
        Else SecProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : SecEnd := SEC_CANCEL;
  Else
    SecProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ecran verrouille : tout l'ecran (couleur du bureau) et un panneau ;
  clavier et souris ne vont plus aux programmes, qui continuent de
  tourner ; Ctrl+Alt+Suppr le deverrouille }
Function LockProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Ps, X1, Y1, X2, Y2 : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  LockProc := 1;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), DeskColor);
        X1 := (Rc[2] - 460) Div 2; Y1 := (Rc[3] - 180) Div 2; X2 := X1 + 460; Y2 := Y1 + 180;
        Rc[0] := X1; Rc[1] := Y1; Rc[2] := X2; Rc[3] := Y2;
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        GLn(Ps, X1, Y2, X2, Y2, CLR_WHITE); GLn(Ps, X1, Y1, X1, Y2, CLR_WHITE);
        GLn(Ps, X1, Y1, X2, Y1, CLR_BLACK); GLn(Ps, X2, Y1, X2, Y2, CLR_BLACK);
        Rc[0] := X1 + 3; Rc[1] := Y2 - 23; Rc[2] := X2 - 3; Rc[3] := Y2 - 3;
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_DARKBLUE);
        GText(Ps, X1 + 8, Y2 - 21, 'Ordinateur verrouill'#130, CLR_WHITE, CLR_DARKBLUE);
        DrawIcon(Ps, IC_SYSTEM, X1 + 16, Y2 - 72);
        GText(Ps, X1 + 64, Y2 - 52, 'Cet ordinateur est en cours d''utilisation', CLR_BLACK, CLR_PALEGRAY);
        GText(Ps, X1 + 64, Y2 - 70, 'et a '#130't'#130' verrouill'#130'.', CLR_BLACK, CLR_PALEGRAY);
        GText(Ps, X1 + 64, Y2 - 104, 'Appuyez sur Ctrl+Alt+Suppr pour le', CLR_BLACK, CLR_PALEGRAY);
        GText(Ps, X1 + 64, Y2 - 122, 'd'#130'verrouiller.', CLR_BLACK, CLR_PALEGRAY);
        GText(Ps, X1 + 64, Y2 - 156, '(VirtualBox : Ctrl droit+Suppr)', CLR_DARKGRAY, CLR_PALEGRAY);
        Dummy := WinEndPaint(Ps);
      End;
    WM_CHAR, WM_BUTTON1DOWN, WM_BUTTON1UP, WM_BUTTON2DOWN, WM_BUTTON2UP, WM_BUTTON1DBLCLK : ;
    WM_CLOSE : ;
  Else
    LockProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure LockOn;
Begin
  If Locked Then Exit;
  If Not SecReg Then
  Begin
    Dummy := WinRegisterClass(Hab, Z('WPSecurity'), LongInt(@SecProc), 0, 0);
    Dummy := WinRegisterClass(Hab, Z('WPLock'), LongInt(@LockProc), 0, 0);
    SecReg := True;
  End;
  LockH := WinCreateWindow(HWND_DESKTOP, Z('WPLock'), Z2('Ordinateur verrouill'#130), WS_VISIBLE, 0, 0, ScrW, ScrH,
                           0, HWND_TOP, 1, 0, 0);
  If LockH = 0 Then Exit;
  Locked := True;
  Dummy := KSes(24, 3, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, LockH);
  Dummy := WinSetFocus(HWND_DESKTOP, LockH);
  Dummy := WinSetCapture(HWND_DESKTOP, LockH);
End;

Procedure LockOff;
Begin
  If Not Locked Then Exit;
  Dummy := WinSetCapture(HWND_DESKTOP, 0);
  Dummy := WinDestroyWindow(LockH);
  LockH := 0;
  Locked := False;
  Dummy := KSes(24, 3, 0);
  Dummy := WinInvalidateRect(HWND_DESKTOP, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, Desk);
End;

{ Fermer la session : tous les programmes (sauf le bureau et le
  LaunchPad) et les dossiers ouverts ; le bureau reste }
Procedure Logoff;
Var K : LongInt; PB : Array[0..63] Of LongInt; Nm : String;
Begin
  For K := 0 To 63 Do
    If KTrapCtl(35, K, LongInt(@PB), 0) = 1 Then
      If (PB[6] And 8) = 0 Then
      Begin
        Nm := UpStr(GetZ(LongInt(@PB) + 32));
        If (Pos('PMSHELL', Nm) = 0) And (Pos('LAUNCHPD', Nm) = 0) Then Dummy := KTrapCtl(5, PB[0], 1, 0);
      End;
  For K := 0 To ViewCap - 1 Do
    If (Vw(K)^.Use <> 0) And (Vw(K)^.Kind <> VK_DESK) Then CloseView(K);
  Dummy := WinInvalidateRect(HWND_DESKTOP, 0, 1);
End;

Procedure SecButton(Cl, X, Y, W, Id : LongInt; T : String; Def : Boolean);
Var St : LongInt;
Begin
  St := WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  Dummy := WinCreateWindow(Cl, WC_BUTTON, Z(Tr(T)), St, X, Y, W, 26, Cl, HWND_TOP, Id, 0, 0);
End;

Procedure SecurityBox;
Var Fl, W, H, X, Y, R : LongInt; Rc : Array[0..3] Of LongInt; Qm : Array[0..7] Of LongInt;
Begin
  If SecOpen Then
  Begin
    If SecFr <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, SecFr);
    Exit;
  End;
  If Not SecReg Then
  Begin
    Dummy := WinRegisterClass(Hab, Z('WPSecurity'), LongInt(@SecProc), 0, 0);
    Dummy := WinRegisterClass(Hab, Z('WPLock'), LongInt(@LockProc), 0, 0);
    SecReg := True;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  SecCl := 0;
  SecFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('WPSecurity'), Z2(Tr('S'#130'curit'#130' d''OS/2')), 0, 0, 0,
                              LongInt(@SecCl));
  If SecFr = 0 Then Exit;
  SecOpen := True;
  W := 470; H := 240;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(SecFr, LongInt(@Rc), 0);
  X := MaxI(0, (ScrW - (Rc[2] - Rc[0])) Div 2);
  Y := MaxI(0, (ScrH - (Rc[3] - Rc[1])) Div 2);
  Dummy := WinSetWindowPos(SecFr, HWND_TOP, X, Y, Rc[2] - Rc[0], Rc[3] - Rc[1],
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  { deux colonnes, trois rangees ; Annuler en bas a droite }
  SecButton(SecCl, 16, H - 162, 212, SEC_LOCK, 'Verrouiller l''ordinateur', False);
  SecButton(SecCl, 242, H - 162, 212, SEC_LOGOFF, 'Fermer la session...', False);
  SecButton(SecCl, 16, H - 194, 212, SEC_SHUT, 'Arr'#136'ter...', False);
  SecButton(SecCl, 242, H - 194, 212, SEC_TASKS, 'Gestionnaire des t'#131'ches', False);
  SecButton(SecCl, 242, H - 226, 212, SEC_CANCEL, 'Annuler', True);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, SecFr);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(SecCl, SEC_CANCEL));
  SecEnd := 0;
  While SecEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qm), 0, 0, 0) = 0 Then SecEnd := SEC_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qm));
  R := SecEnd;
  Dummy := WinDestroyWindow(SecFr);
  SecFr := 0; SecCl := 0;
  SecOpen := False;
  Dummy := WinInvalidateRect(HWND_DESKTOP, 0, 1);
  Case R Of
    SEC_LOCK : LockOn;
    SEC_LOGOFF :
      If WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z('Voulez-vous vraiment fermer la session ? Les programmes ouverts ' +
                       'seront ferm'#130's.'), Z2('Fermer la session'), 0,
                       MB_YESNO Or MB_QUERY Or MB_MOVEABLE) = MBID_YES Then Logoff;
    SEC_SHUT : Shutdown;
    SEC_TASKS :
      If TaskMgrPath <> '' Then RunPm(TaskMgrPath, '')
      Else ShowMsg('Le Gestionnaire des t'#131'ches (TASKMGR.EXE) est introuvable.', 'S'#130'curit'#130' d''OS/2',
                   MB_OK Or MB_INFORMATION);
  End;
End;

{ toutes les 200 ms : Ctrl+Alt+Suppr presse ? (boite, ou deverrouiller) ;
  l'ecran verrouille reste devant }
Procedure SasPoll;
Begin
  If KSes(24, 0, 0) = 1 Then
  Begin
    If Locked Then LockOff Else SecurityBox;
    Exit;
  End;
  If Locked Then
    If WinQueryActiveWindow(HWND_DESKTOP) <> LockH Then
    Begin
      Dummy := WinSetWindowPos(LockH, HWND_TOP, 0, 0, ScrW, ScrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                               SWP_ACTIVATE);
      Dummy := WinSetActiveWindow(HWND_DESKTOP, LockH);
      Dummy := WinSetFocus(HWND_DESKTOP, LockH);
      Dummy := WinSetCapture(HWND_DESKTOP, LockH);
    End;
End;

Procedure Props(K : LongInt);
Var T, P, X : String; Drv : Boolean;
Begin
  { lecteur (dossier Lecteurs) : boite Proprietes de l'Explorateur OS2-Zero,
    avec l'espace utilise et libre en camembert (EXPLORER /PROPS:C:) }
  P := It(K)^.Path;
  Drv := False;
  If It(K)^.Obj = OB_DIR Then
    If Length(P) = 3 Then
      If (P[2] = ':') And (P[3] = '\') Then Drv := True;
  If Drv Then
  Begin
    X := ExplorerPath;
    If X <> '' Then
    Begin
      RunPm(X, '/PROPS:' + UpCase(P[1]) + ':');
      Exit;
    End;
  End;
  T := It(K)^.Name;
  Case It(K)^.Obj Of
    OB_DIR : T := T + ' : dossier ' + It(K)^.Path + '.';
    OB_EXE : T := T + ' : programme ' + It(K)^.Path + ' (' + IStr(It(K)^.Size) + ' octets).';
    OB_BATCH : T := T + ' : fichier de commandes ' + It(K)^.Path + ' (' + IStr(It(K)^.Size) + ' octets).';
    OB_DATA : T := T + ' : fichier de donn'#130'es ' + It(K)^.Path + ' (' + IStr(It(K)^.Size) + ' octets).';
    OB_HTML : T := T + ' : page HTML ' + It(K)^.Path + ' (' + IStr(It(K)^.Size) + ' octets), ouverte par le Navigateur Web.';
    OB_TEXT : T := T + ' : texte ' + It(K)^.Path + ' (' + IStr(It(K)^.Size) + ' octets), ouvert par le Bloc-notes.';
    OB_CMD : T := T + ' : ' + Comspec + ' (plein '#130'cran).';
    OB_CMDWIN : T := T + ' : ' + Comspec + ' dans une fen'#136'tre de PM (PMVIOP.DLL).';
    OB_DOSFS : T := T + ' : session DOS plein '#130'cran (machine virtuelle 8086, COMMAND.COM int'#130'gr'#130').';
    OB_DOSWIN : T := T + ' : session DOS dans une fen'#136'tre de PM (machine virtuelle 8086 ; plein '#130'cran pour les modes graphiques).';
    OB_DOSA : T := T + ' : session DOS plein '#130'cran qui d'#130'marre le DOS de la disquette A: (DOS_STARTUP_DRIVE).';
    OB_BASHFS : T := T + ' : interpr'#130'teur bash C:\BASH.EXE (plein '#130'cran).';
    OB_BASHWIN : T := T + ' : interpr'#130'teur bash C:\BASH.EXE dans une fen'#136'tre de PM (PMVIOP.DLL).';
    OB_WINOS2FS : T := T + ' : Windows 3.1 (programmes Windows 16 bits) dans sa propre session plein '#130'cran.';
    OB_WINOS2WIN : T := T + ' : Windows 3.1 (programmes Windows 16 bits) dans une fen'#136'tre de PM (session commune).';
    OB_ZPSFS : T := T + ' : interpr'#130'teur de commandes '#133' objets C:\ZPSHELL.EXE (plein '#130'cran).';
    OB_ZPSWIN : T := T + ' : interpr'#130'teur de commandes '#133' objets C:\ZPSHELL.EXE dans une fen'#136'tre de PM (PMVIOP.DLL).';
  Else
    T := T + ' : objet du syst'#138'me.';
  End;
  ShowMsg(T, 'Propri'#130't'#130's', MB_OK Or MB_INFORMATION);
End;

Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

{ vrai fichier (ou dossier) de sa vue : un repertoire, ou le bureau pour
  les fichiers de C:\DESKTOP. Les objets des dossiers du systeme (Jeux,
  Productivite, Systeme OS2-Zero...) et les programmes poses sur le bureau
  (Navigateur Web...) sont des objets programmes : comme dans le Workplace
  Shell, les deplacer ne deplace jamais leur executable (un raccourci est
  cree), et ils ne peuvent pas etre supprimes. }
Function IsFileItem(K : LongInt) : Boolean;
Var P, D : String; Kd : LongInt;
Begin
  IsFileItem := False;
  P := UpStr(It(K)^.Path);
  If P = '' Then Exit;
  If P[Length(P)] = '\' Then P := Copy(P, 1, Length(P) - 1);
  Kd := Vw(It(K)^.View)^.Kind;
  If Kd = VK_DIR Then D := UpStr(Vw(It(K)^.View)^.Path)
  Else If Kd = VK_DESK Then D := UpStr(DeskDir)
  Else Exit;
  If (D <> '') And (D[Length(D)] <> '\') Then D := D + '\';
  IsFileItem := DirOf(P) = D;
End;

{ actualiser les vues qui montrent le repertoire Dir (et le bureau pour
  C:\DESKTOP et les raccourcis) }
Procedure RefreshDir(Dir : String);
Var V : LongInt;
Begin
  Dir := UpStr(Dir);
  For V := 0 To ViewCap - 1 Do
    If Vw(V)^.Use <> 0 Then
      If ((Vw(V)^.Kind = VK_DIR) And (UpStr(Vw(V)^.Path) = Dir)) Or
         ((Vw(V)^.Kind = VK_DESK) And ((Dir = DeskDir) Or (Dir = ''))) Then
      Begin
        Populate(V);
        Dummy := WinInvalidateRect(Vw(V)^.Client, 0, 1);
      End;
End;

{ deposer l'objet S dans la vue TV (sur l'objet TK, ou -1) ; Kc : touches
  (Ctrl : copier, Ctrl+Maj : raccourci, sinon deplacer) }
Procedure DoDrop(S, TV, TK, Kc : LongInt);
Var Dest, Src, Nm, SrcDir : String; R : LongInt; Copy2 : Boolean;
Begin
  If (S < 0) Or (TV < 0) Or (TK = S) Then Exit;
  Dest := '';
  If TK >= 0 Then
  Begin
    If It(TK)^.Obj = OB_SHRED Then
    Begin
      SrcDir := DirOf(It(S)^.Path);
      If DoDelete(S, True) Then
      Begin
        RefreshDir(SrcDir);
        RefreshDir('');
        If It(S)^.Use <> 0 Then Refresh(It(S)^.View);
      End;
      Exit;
    End;
    If It(TK)^.Obj = OB_DIR Then Dest := It(TK)^.Path;
  End;
  If Dest = '' Then
  Begin
    If Vw(TV)^.Kind = VK_DESK Then Dest := DeskDir
    Else If Vw(TV)^.Kind = VK_DIR Then Dest := Vw(TV)^.Path
    Else
    Begin
      ShowMsg('Impossible de d'#130'poser un objet ici.', 'Bureau', MB_OK Or MB_WARNING);
      Exit;
    End;
  End;
  If Dest[Length(Dest)] <> '\' Then Dest := Dest + '\';
  { modele : un nouvel objet }
  If (It(S)^.Obj >= OB_TPLDIR) And (It(S)^.Obj <= OB_TPLCMD) Then
  Begin
    If CreateFromTemplate(It(S)^.Obj, Dest) Then RefreshDir(Dest)
    Else ShowMsg('Impossible de cr'#130'er l''objet dans ' + Dest + '.', 'Mod'#138'les', MB_OK Or MB_ERROR);
    Exit;
  End;
  { objet du systeme, raccourci, ou Ctrl+Maj : raccourci }
  If (It(S)^.Path = '') Or (It(S)^.Shadow <> 0) Or Not IsFileItem(S) Or
     ((Kc And (KC_CTRL Or KC_SHIFT)) = (KC_CTRL Or KC_SHIFT)) Then
  Begin
    MakeShadow(ContOf(Dest), It(S)^.Name, TargetOf(S));
    { un raccourci deplace (sans Ctrl) quitte son ancien dossier }
    If (It(S)^.Shadow <> 0) And ((Kc And KC_CTRL) = 0) Then
    Begin
      If Vw(It(S)^.View)^.Kind = VK_DESK Then DelShadow('BUREAU', It(S)^.Name)
      Else DelShadow(UpStr(Vw(It(S)^.View)^.Path), It(S)^.Name);
      Refresh(It(S)^.View);
    End;
    RefreshDir(Dest);
    Exit;
  End;
  { fichier ou dossier : deplacer (meme unite) ou copier (Ctrl, autre unite) }
  Src := It(S)^.Path;
  If Src[Length(Src)] = '\' Then Src := Copy(Src, 1, Length(Src) - 1);
  If Length(Src) <= 2 Then
  Begin
    ShowMsg('Une unit'#130' ne peut '#136'tre ni d'#130'plac'#130'e ni copi'#130'e ; Ctrl+Maj cr'#130'e un raccourci.', 'Bureau',
            MB_OK Or MB_WARNING);
    Exit;
  End;
  Nm := Src;
  While Pos('\', Nm) > 0 Do Delete(Nm, 1, Pos('\', Nm));
  SrcDir := DirOf(Src);
  If UpStr(SrcDir) = UpStr(Dest) Then Exit;
  If (Length(UpStr(Dest)) > Length(UpStr(Src))) And (Copy(UpStr(Dest), 1, Length(Src) + 1) = UpStr(Src) + '\') Then
  Begin
    ShowMsg('Un dossier ne peut pas '#136'tre d'#130'pos'#130' dans lui-m'#136'me.', 'Bureau', MB_OK Or MB_WARNING);
    Exit;
  End;
  { un objet du meme nom existe deja : numero ajoute (ou avertissement) }
  If FileExists(Dest + Nm) Then
  Begin
    R := Length(Nm);
    While (R > 0) And (Nm[R] <> '.') Do Dec(R);
    If R > 1 Then Nm := UniqueName(Dest, Copy(Nm, 1, R - 1), Copy(Nm, R, 255))
    Else Nm := UniqueName(Dest, Nm, '');
    If Nm = '' Then Exit;
  End;
  Copy2 := ((Kc And KC_CTRL) <> 0) Or (UpCase(Src[1]) <> UpCase(Dest[1]));
  If Copy2 Then R := DosCopy(Z(Src), Z2(Dest + Nm), 0)
  Else R := DosMove(Z(Src), Z2(Dest + Nm));
  If R <> 0 Then
  Begin
    If Copy2 Then ShowMsg('Copie impossible de ' + Src + ' vers ' + Dest + ' (erreur ' + IStr(R) + ').', 'Bureau',
                          MB_OK Or MB_ERROR)
    Else ShowMsg('D'#130'placement impossible de ' + Src + ' vers ' + Dest + ' (erreur ' + IStr(R) + ').', 'Bureau',
                 MB_OK Or MB_ERROR);
    Exit;
  End;
  RefreshDir(Dest);
  If Not Copy2 Then RefreshDir(SrcDir);
End;

{ fin d'un glisser : vue et objet sous le point (ecran) X, Y }
Procedure DropAt(X, Y, Kc : LongInt);
Var Pt : Array[0..1] Of LongInt; Hw, TV, TK, N, Lp : LongInt;
Begin
  Pt[0] := X; Pt[1] := Y;
  Hw := WinWindowFromPoint(HWND_DESKTOP, LongInt(@Pt), 1);
  { depot sur le LaunchPad : il ajoute l'objet }
  Lp := PrfInt('LAUNCHPAD', 'HWND');
  If (Lp <> 0) And (Hw = Lp) And (DSrc >= 0) Then
  Begin
    PrfSet('LAUNCHPAD', 'DEPOT', TargetOf(DSrc));
    PrfSet('LAUNCHPAD', 'DEPOTNOM', It(DSrc)^.Name);
    Dummy := WinPostMsg(Lp, WM_REQUEST, X, Y);
    Exit;
  End;
  TV := -1; N := 0;
  While (Hw > 1) And (TV < 0) And (N < 16) Do
  Begin
    TV := ViewOf(Hw);
    If TV < 0 Then Hw := WinQueryWindow(Hw, QW_PARENT);
    Inc(N);
  End;
  { fond de l'ecran : la fenetre du bureau }
  If (TV < 0) And (Hw <= 1) And (Desk <> 0) Then TV := ViewOf(Desk);
  If TV < 0 Then Exit;
  Pt[0] := X; Pt[1] := Y;
  Dummy := WinMapWindowPoints(HWND_DESKTOP, Vw(TV)^.Client, LongInt(@Pt), 1);
  TK := HitItem(TV, Pt[0], Pt[1]);
  DoDrop(DSrc, TV, TK, Kc);
End;

Procedure OpenNotebook(Tab : LongInt); Forward;
Procedure OpenNb(Kind, Tab : LongInt); Forward;

{ ==================================================================== }
{ Parametres d'un objet programme et parametres DOS                     }
{ ==================================================================== }
{ Comme le Workplace Shell d'OS/2 Warp 3, un objet programme (un .EXE ou
  un .COM d'un dossier ou du bureau, DOS plein ecran, Fenetre DOS) a un
  carnet Parametres (menu contextuel -> Proprietes) :
    Programme : chemin, parametres et repertoire de travail ;
    Session   : OS/2 plein ecran ou fenetre, DOS plein ecran ou fenetre,
                Presentation Manager (choisis selon le genre du programme),
                fermeture de la fenetre a la fin et bouton Parametres DOS
                (programmes DOS seulement) ;
    General   : titre de l'objet (titre de la session).
  Parametres DOS : boite des categories (Clavier, Memoire, Souris et ecran
  tactile, Imprimante, Affichage, Autres, Tous), puis boite des
  parametres (liste a gauche, valeur et description a droite ; boutons
  Enregistrer, Par defaut, Annuler, Imprimer, Charger, Aide). La table
  DsT donne les 52 parametres DOS de Warp 3 (sans les WIN_*) : genre
  (booleen, nombre, choix, texte, liste de lignes), defaut et bornes de
  Warp, description, et ce qu'OS2-Zero en fait (D2).
  Memorisation : OS2.INI, application PMSHELL_PGM, cles "<objet> <nom>"
  (objet : chemin en majuscules, *DOSFS ou *DOSWIN ; nom : DOS_RMSIZE...
  ou *EXE, *PARAMS, *DIR, *TYPE, *CLOSE, *TITLE) ; seules les valeurs
  differentes du defaut sont ecrites ("" : texte vide).
  Lancement : RunPgmObj lit ces valeurs ; pour un programme DOS, les
  parametres differents du defaut forment un bloc d'environnement
  (NOM=VALEUR, zero, ..., zero) passe a DosExecPgm (RunEnv) : le noyau
  (CreateProcessA -> VsTake, LoadDosProgram -> VsLoad) les applique a la
  machine virtuelle DOS, apres les SET DOS_... du systeme. }

Const
  PgApp = 'PMSHELL_PGM';
  DsMax = 64;

Type
  TDsPar = Record
    Cat, Kind, Lo, Hi, Step, App : LongInt;
    Name : String[24];
    Un : String[8];
    Def, Ch, D1, D2 : String;
  End;

Var
  DsT : Array[0..DsMax - 1] Of TDsPar;
  DsN : LongInt;
  DsVal, DsOld, DsUndo : Array[0..DsMax - 1] Of String;
  DsActive : Boolean;
  PgKey : String[160];
  PgName : String[47];
  PgPath, PgSrcPath, PgExe, PgPrm, PgDir, PgTitle, PgVDir, PgDirDef : String;
  PgOldExe, PgOldPrm, PgOldDir, PgOldTitle : String;
  PgObj, PgType, PgTypeDef, PgOldType, PgShown : LongInt;
  PgClose, PgCloseDef, PgOldClose, PgDos, PgPm : Boolean;
  PgTxt : Array[0..299] Of Byte;

Function DsTrim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] <= ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  DsTrim := S;
End;

Procedure DsAdd(Nm : String; Ct, Kd : LongInt; Df : String; L, H, St : LongInt; U, Chs : String; Ap : LongInt;
                A, B : String);
Begin
  If DsN >= DsMax Then Exit;
  DsT[DsN].Name := Nm; DsT[DsN].Cat := Ct; DsT[DsN].Kind := Kd; DsT[DsN].Def := Df;
  DsT[DsN].Lo := L; DsT[DsN].Hi := H; DsT[DsN].Step := St; DsT[DsN].Un := U; DsT[DsN].Ch := Chs;
  DsT[DsN].App := Ap; DsT[DsN].D1 := A; DsT[DsN].D2 := B;
  DsVal[DsN] := Df; DsOld[DsN] := Df;
  Inc(DsN);
End;

Procedure DsInit;
Begin
  If DsN > 0 Then Exit;
  DsAdd('KBD_ALTHOME_BYPASS', 1, 0, 'OFF', 0, 0, 0, '', '', 0,
        'Laisse la combinaison Alt+Origine au programme DOS au lieu de faire passer la session du plein '#130'cran '#133' la fen'#136'tre (et inversement).',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('KBD_BUFFER_EXTEND', 1, 0, 'ON', 0, 0, 0, '', '', 0,
        'Agrandit la m'#130'moire tampon du clavier de la session (16 frappes en DOS) pour qu''aucune frappe ne se perde quand le programme est occup'#130'.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('KBD_CTRL_BYPASS', 1, 2, 'NONE', 0, 0, 0, '', 'NONE|ALT_ESC|CTRL_ESC', 1,
        'Laisse au programme DOS une combinaison r'#130'serv'#130'e au syst'#138'me. ALT_ESC : Alt+'#144'chap ne change plus de session ; CTRL_ESC : Ctrl+'#144'chap n''affiche plus la liste des fen'#136'tres. NONE : les deux restent au syst'#138'me.',
        'Appliqu'#130' par OS2-Zero : tant que la session DOS est au premier plan, le noyau envoie la combinaison choisie au programme au lieu de changer de session.');
  DsAdd('KBD_RATE_LOCK', 1, 0, 'OFF', 0, 0, 0, '', '', 0,
        'Emp'#136'che le programme DOS de changer la vitesse de r'#130'p'#130'tition du clavier (INT 16h, fonction 03h), qui vaut pour tout le syst'#138'me.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('DOS_HIGH', 2, 0, 'OFF', 0, 0, 0, '', '', 2,
        'Charge DOS dans la zone de m'#130'moire haute (HMA, les 64 Ko au-dessus de 1 Mo), comme DOS=HIGH, pour laisser plus de m'#130'moire conventionnelle aux programmes.',
        'Appliqu'#130' en partie : 3306h signale DOS en HMA, XMS dit la HMA occup'#130'e (01h : erreur 91h), MEM l''affiche. Le DOS int'#130'gr'#130' est dans le noyau et n''occupe pas de m'#130'moire conventionnelle : rien '#133' y gagner.');
  DsAdd('DOS_RMSIZE', 2, 1, '640', 128, 640, 16, 'Ko', '', 1,
        'M'#130'moire conventionnelle (sous 640 Ko) donn'#130'e '#133' la session DOS. Une valeur plus petite simule une machine moins '#130'quip'#130'e ou laisse de la place '#133' la fen'#136'tre EMS.',
        'Appliqu'#130' par OS2-Zero : INT 12h, le mot 40h:13h du BIOS et le dernier bloc de m'#130'moire (MCB) suivent cette valeur.');
  DsAdd('DOS_UMB', 2, 0, 'OFF', 0, 0, 0, '', '', 1,
        'Laisse DOS g'#130'rer les blocs de m'#130'moire sup'#130'rieure (UMB, entre 640 Ko et 1 Mo), comme DOS=UMB : DEVICEHIGH et LOADHIGH peuvent alors s''en servir.',
        'Appliqu'#130' par OS2-Zero : la m'#130'moire libre de C800h '#133' EFFFh (hors cadre EMS) devient des UMB du DOS (LOADHIGH, INT 21h 5802h/5803h, strat'#130'gies 40h/80h, MEM) ; '#133' OFF, le pilote XMS les donne (10h '#133' 12h).');
  DsAdd('DPMI_DOS_API', 2, 2, 'AUTO', 0, 0, 0, '', 'AUTO|ENABLED|DISABLED', 1,
        'Traduction des appels DOS (INT 21h) faits en mode prot'#130'g'#130' par un programme DPMI. AUTO : selon le programme ; ENABLED : toujours ; DISABLED : jamais (le programme a son propre extenseur).',
        'Appliqu'#130' par OS2-Zero : AUTO traduit l''INT 21h du mode prot'#130'g'#130' ; ENABLED aussi les services du BIOS '#133' tampon (INT 10h, 15h C0h) ; DISABLED renvoie l''INT 21h en mode r'#130'el sans traduction (sauf 4Ch).');
  DsAdd('DPMI_MEMORY_LIMIT', 2, 1, '64', 0, 512, 1, 'Mo', '', 1,
        'M'#130'moire en mode prot'#130'g'#130' (DPMI 0.9) offerte aux programmes DOS '#133' extenseur (DOS4GW, Borland...). 0 : pas de serveur DPMI. Warp 3 donne 2 Mo par d'#130'faut ; OS2-Zero 64 Mo, comme Warp 4.',
        'Appliqu'#130' par OS2-Zero : les blocs DPMI (INT 31h 0501h) et l''information 0500h sont limit'#130's '#133' cette taille ; '#133' 0, INT 2Fh 1687h ne signale plus de serveur DPMI.');
  DsAdd('DPMI_NETWORK_BUFF_SIZE', 2, 1, '8', 1, 64, 1, 'Ko', '', 0,
        'Taille de la m'#130'moire tampon pour les appels r'#130'seau (NetBIOS, IPX) faits en mode prot'#130'g'#130' par un programme DPMI.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('EMS_FRAME_LOCATION', 2, 2, 'AUTO', 0, 0, 0, '', 'AUTO|NONE|C000|C400|C800|CC00|D000|D400|D800|DC00|8000|8400|8800|8C00|9000', 1,
        'Segment de la fen'#136'tre EMS (64 Ko, quatre pages de 16 Ko) dans le premier m'#130'gaoctet. NONE : pas de fen'#136'tre. Une fen'#136'tre entre 8000h et 9000h r'#130'duit la m'#130'moire conventionnelle.',
        'Appliqu'#130' par OS2-Zero : AUTO place la fen'#136'tre en E000h ; INT 67h 41h rend ce segment (erreur 80h avec NONE).');
  DsAdd('EMS_HIGH_OS_MAP_REGION', 2, 1, '32', 0, 96, 16, 'Ko', '', 0,
        'Taille de la r'#130'gion au-dessus de 640 Ko que le syst'#138'me peut projeter en plus de la fen'#136'tre EMS (gestionnaires de t'#131'ches, environnements DOS).',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('EMS_LOW_OS_MAP_REGION', 2, 1, '384', 0, 576, 16, 'Ko', '', 0,
        'Taille de la m'#130'moire conventionnelle que les programmes EMS 4.0 peuvent projeter (programmes qui permutent des t'#131'ches, comme DESQview).',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('EMS_MEMORY_LIMIT', 2, 1, '2048', 0, 32768, 16, 'Ko', '', 1,
        'M'#130'moire pagin'#130'e EMS (LIM 4.0, INT 67h) offerte au programme. 0 : pas de gestionnaire EMS.',
        'Appliqu'#130' par OS2-Zero : nombre de pages de 16 Ko de INT 67h 42h ; '#133' 0, le pilote EMMXXXX0 n''existe pas et INT 67h ne r'#130'pond plus.');
  DsAdd('MEM_EXCLUDE_REGIONS', 2, 3, '', 0, 0, 0, '', '', 0,
        'Zones de la m'#130'moire sup'#130'rieure que la session ne doit pas utiliser pour les EMS ni les UMB (m'#130'moire d''une carte), ex. C8000-CBFFF. Plusieurs zones : s'#130'par'#130'es par des virgules.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('MEM_INCLUDE_REGIONS', 2, 3, '', 0, 0, 0, '', '', 0,
        'Zones de la m'#130'moire sup'#130'rieure '#133' utiliser pour les EMS ou les UMB m'#136'me si elles semblent occup'#130'es, ex. B0000-B7FFF (carte monochrome absente).',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('XMS_HANDLES', 2, 1, '32', 0, 128, 1, '', '', 1,
        'Nombre de poign'#130'es XMS, c''est-'#133'-dire de blocs de m'#130'moire '#130'tendue que le programme peut garder en m'#136'me temps.',
        'Appliqu'#130' par OS2-Zero : le pilote XMS refuse un bloc de plus (erreur A1h) et la fonction 0Eh rend les poign'#130'es libres.');
  DsAdd('XMS_MEMORY_LIMIT', 2, 1, '2048', 0, 16384, 4, 'Ko', '', 1,
        'M'#130'moire '#130'tendue XMS (HIMEM, INT 2Fh 4310h) offerte au programme. 0 : pas de pilote XMS.',
        'Appliqu'#130' par OS2-Zero : la fonction 08h rend cette taille libre ; '#133' 0, INT 2Fh 4300h ne signale plus de pilote XMS.');
  DsAdd('XMS_MINIMUM_HMA', 2, 1, '0', 0, 63, 1, 'Ko', '', 1,
        'Taille minimale qu''un programme doit demander pour obtenir la zone de m'#130'moire haute (HMA) par XMS ; une demande plus petite est refus'#130'e.',
        'Appliqu'#130' par OS2-Zero : la fonction 01h du pilote XMS rend l''erreur 92h pour une demande plus petite.');
  DsAdd('MOUSE_EXCLUSIVE_ACCESS', 3, 0, 'OFF', 0, 0, 0, '', '', 0,
        'R'#130'serve la souris au programme DOS dans une fen'#136'tre : le pointeur de Presentation Manager dispara'#140't (utile quand deux pointeurs apparaissent).',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('TOUCH_EXCLUSIVE_ACCESS', 3, 0, 'OFF', 0, 0, 0, '', '', 0,
        'R'#130'serve l'''#130'cran tactile au programme DOS de la session.',
        'Sans effet dans OS2-Zero, qui n''a pas de pilote d'''#130'cran tactile ; la valeur est gard'#130'e et transmise '#133' la session.');
  DsAdd('PRINT_SEPARATE_OUTPUT', 4, 0, 'ON', 0, 0, 0, '', '', 0,
        'Chaque programme DOS imprime dans un travail s'#130'par'#130' du tampon d''impression, m'#136'me si la session en lance plusieurs.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('PRINT_TIMEOUT', 4, 1, '15', 0, 3600, 1, 's', '', 0,
        'D'#130'lai apr'#138's la derni'#138're '#130'criture vers l''imprimante (INT 17h, LPT1) au bout duquel le travail est remis au tampon d''impression.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('VIDEO_8514A_XGA_IOTRAP', 5, 0, 'ON', 0, 0, 0, '', '', 0,
        'Intercepte les ports d''entr'#130'e-sortie des cartes 8514/A et XGA pour qu''un programme DOS puisse s''en servir sans g'#136'ner le syst'#138'me.',
        'Sans effet dans OS2-Zero, qui ne g'#138're pas les cartes 8514/A ni XGA ; la valeur est gard'#130'e et transmise '#133' la session.');
  DsAdd('VIDEO_FASTPASTE', 5, 0, 'OFF', 0, 0, 0, '', '', 0,
        'Colle plus vite le texte du presse-papiers dans le programme DOS (les frappes sont envoy'#130'es sans attendre que le programme les lise).',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('VIDEO_MODE_RESTRICTION', 5, 2, 'NONE', 0, 0, 0, '', 'NONE|CGA|MONO', 2,
        'Limite la session '#133' l''affichage CGA ou monochrome pour lib'#130'rer la m'#130'moire vid'#130'o au-dessus de 640 Ko et l''ajouter '#133' la m'#130'moire conventionnelle.',
        'Appliqu'#130' en partie par OS2-Zero : CGA n''accepte que les modes 0 '#133' 6, MONO que le mode 7 (INT 10h 00h) ; la m'#130'moire vid'#130'o n''est pas encore ajout'#130'e '#133' la session.');
  DsAdd('VIDEO_ONDEMAND_MEMORY', 5, 0, 'ON', 0, 0, 0, '', '', 0,
        'R'#130'serve la m'#130'moire de sauvegarde de l'''#130'cran au moment du changement de session plut'#147't qu'''#133' son ouverture.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('VIDEO_RETRACE_EMULATION', 5, 0, 'ON', 0, 0, 0, '', '', 0,
        'Simule le retour du balayage vertical (port 3DAh) pour les programmes qui l''attendent avant d'''#130'crire '#133' l'''#130'cran.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('VIDEO_ROM_EMULATION', 5, 0, 'ON', 0, 0, 0, '', '', 0,
        'Les fonctions texte du BIOS vid'#130'o (INT 10h) sont faites par le syst'#138'me plut'#147't que par la m'#130'moire morte de la carte, ce qui est plus rapide.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('VIDEO_SWITCH_NOTIFICATION', 5, 0, 'OFF', 0, 0, 0, '', '', 0,
        'Avertit le programme DOS quand sa session passe '#133' l''arri'#138're-plan ou revient au premier plan, pour qu''il redessine lui-m'#136'me son '#130'cran.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('VIDEO_WINDOW_REFRESH', 5, 1, '1', 1, 600, 1, '1/10 s', '', 0,
        'D'#130'lai entre deux mises '#133' jour de la fen'#136'tre d''une session DOS, en dixi'#138'mes de seconde.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('COM_DIRECT_ACCESS', 6, 0, 'OFF', 0, 0, 0, '', '', 0,
        'Donne au programme DOS l''acc'#138's direct aux ports s'#130'rie (COM1 '#133' COM4), sans passer par le pilote de communication du syst'#138'me.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('COM_HOLD', 6, 0, 'OFF', 0, 0, 0, '', '', 0,
        'Garde le port s'#130'rie de la session tant qu''elle reste ouverte, m'#136'me entre deux programmes, pour qu''aucune autre session ne le prenne.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('COM_RECEIVE_BUFFER_FLUSH', 6, 2, 'NONE', 0, 0, 0, '', 'NONE|ALL|RECEIVE DATA INTERRUPT ENABLE|SWITCH TO FOREGROUND', 0,
        'Moment o'#151' les donn'#130'es re'#135'ues par le port s'#130'rie et pas encore lues sont jet'#130'es : jamais, toujours, '#133' l''activation de l''interruption de r'#130'ception ou au passage au premier plan.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('COM_SELECT', 6, 2, 'ALL', 0, 0, 0, '', 'ALL|COM1|COM2|COM3|COM4|NONE', 0,
        'Ports s'#130'rie que le programme DOS peut voir et utiliser (ALL : tous ; NONE : aucun).',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('DOS_AUTOEXEC', 6, 3, '', 0, 0, 0, '', '', 1,
        'Fichier de commandes ex'#130'cut'#130' au d'#130'but de la session, comme AUTOEXEC.BAT (vide : aucun). Les lignes ECHO, REM, @ et les '#130'tiquettes sont reconnues.',
        'Appliqu'#130' par OS2-Zero : l''interpr'#130'teur int'#130'gr'#130' (COMMAND.COM) ex'#130'cute le fichier avant son invite ; un autre programme est lanc'#130' apr'#138's le fichier, puis la session se ferme.');
  DsAdd('DOS_BACKGROUND_EXECUTION', 6, 0, 'ON', 0, 0, 0, '', '', 1,
        'Laisse le programme DOS s''ex'#130'cuter quand sa session est '#133' l''arri'#138're-plan. OFF : il est suspendu jusqu'''#133' son retour au premier plan.',
        'Appliqu'#130' par OS2-Zero : avec OFF, la machine virtuelle attend le retour au premier plan (sauf dans une fen'#136'tre de PM).');
  DsAdd('DOS_BREAK', 6, 0, 'OFF', 0, 0, 0, '', '', 1,
        'V'#130'rification de Ctrl+Pause (Ctrl+C) '#133' chaque appel DOS et non seulement aux entr'#130'es et sorties, comme BREAK=ON.',
        'Appliqu'#130' par OS2-Zero : l''indicateur BREAK (INT 21h 3300h) part de cette valeur.');
  DsAdd('DOS_DEVICE', 6, 4, '', 0, 0, 0, '', '', 0,
        'Pilotes de p'#130'riph'#130'riques DOS charg'#130's au d'#130'but de la session, une ligne par pilote, comme DEVICE= dans CONFIG.SYS (ex. C:\OS2\MDOS\ANSI.SYS).',
        'Pas encore appliqu'#130' par OS2-Zero : la machine virtuelle ne charge pas encore de pilotes DOS ; la liste est gard'#130'e et transmise '#133' la session.');
  DsAdd('DOS_FCBS', 6, 1, '16', 0, 255, 1, '', '', 0,
        'Nombre de blocs de contr'#147'le de fichier (FCB) que les programmes DOS peuvent ouvrir en m'#136'me temps, comme FCBS= dans CONFIG.SYS.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('DOS_FCBS_KEEP', 6, 1, '8', 0, 255, 1, '', '', 0,
        'Nombre de FCB prot'#130'g'#130's : ils ne sont pas ferm'#130's automatiquement quand un programme en ouvre plus que DOS_FCBS.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('DOS_FILES', 6, 1, '20', 20, 255, 1, '', '', 1,
        'Nombre de fichiers que la session DOS peut ouvrir en m'#136'me temps, comme FILES= dans CONFIG.SYS.',
        'Appliqu'#130' par OS2-Zero : taille de la table des fichiers du DOS int'#130'gr'#130' (un programme peut agrandir sa table de poign'#130'es par INT 21h 67h).');
  DsAdd('DOS_LASTDRIVE', 6, 2, 'Z', 0, 0, 0, '', 'C|D|E|F|G|H|I|J|K|L|M|N|O|P|Q|R|S|T|U|V|W|X|Y|Z', 1,
        'Derni'#138're lettre d''unit'#130' que voit le programme DOS, comme LASTDRIVE= dans CONFIG.SYS.',
        'Appliqu'#130' par OS2-Zero : les unit'#130's au-del'#133' de cette lettre n''existent pas pour la session (liste des listes, changement d''unit'#130').');
  DsAdd('DOS_SHELL', 6, 3, 'C:\COMMAND.COM', 0, 0, 0, '', '', 1,
        'Interpr'#130'teur de commandes de la session et ses param'#138'tres, comme SHELL= dans CONFIG.SYS.',
        'Appliqu'#130' par OS2-Zero : un autre programme DOS remplace l''interpr'#130'teur int'#130'gr'#130' quand l''objet lance COMMAND.COM.');
  DsAdd('DOS_STARTUP_DRIVE', 6, 3, '', 0, 0, 0, '', '', 1,
        'D'#130'marre une version particuli'#138're de DOS depuis une disquette ou une image de disquette (ex. A: ou C:\DOS\DOS622.IMG) au lieu du DOS int'#130'gr'#130'.',
        'Appliqu'#130' par OS2-Zero : la machine d'#130'marre le secteur d''amorce de A: (ou de l''image : disquette, ou disque dur au-del'#133' de 2,88 Mo) ; INT 13h lit et '#130'crit ce disque ; vide : DOS int'#130'gr'#130'.');
  DsAdd('DOS_VERSION', 6, 4, 'DCJSS02.EXE,3,40,255;DFIA0MOD.SYS,3,40,255;DXMA0MOD.SYS,3,40,255;FD16-700.SYS,3,40,255;LANMSGDD.SYS,3,40,255;NET3.COM,3,40,255;NETWKSTA.EXE,3,40,255;PSCPG.COM,3,40,255;SAF.EXE,3,40,255', 0, 0, 0, '', '', 1,
        'Version de DOS annonc'#130'e '#133' certains programmes : une ligne NOM,majeur,mineur,fois par programme (fois : nombre d''appels, 255 : toujours ; NOM * : tous les programmes).',
        'Appliqu'#130' par OS2-Zero : INT 21h 30h rend cette version au programme nomm'#130'. Par d'#130'faut : la liste de Warp, sans les lignes propres '#133' WIN-OS/2.');
  DsAdd('HW_NOSOUND', 6, 0, 'OFF', 0, 0, 0, '', '', 1,
        'Coupe le haut-parleur du PC pour le programme DOS (utile pour un jeu bruyant).',
        'Appliqu'#130' par OS2-Zero : les '#130'critures aux ports 42h, 43h et 61h (minuterie 2 et haut-parleur) sont ignor'#130'es.');
  DsAdd('HW_ROM_TO_RAM', 6, 0, 'OFF', 0, 0, 0, '', '', 0,
        'Copie la m'#130'moire morte (BIOS) en m'#130'moire vive pour l''ex'#130'cuter plus vite.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('HW_TIMER', 6, 0, 'OFF', 0, 0, 0, '', '', 0,
        'Donne au programme DOS l''acc'#138's direct aux ports de la minuterie (40h '#133' 43h), pour les programmes qui mesurent le temps de fa'#135'on tr'#138's pr'#130'cise.',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
  DsAdd('IDLE_SECONDS', 6, 1, '0', 0, 60, 1, 's', '', 1,
        'D'#130'lai apr'#138's la derni'#138're frappe pendant lequel le syst'#138'me ne ralentit pas un programme qui semble attendre (utile pour un jeu qui lit le clavier sans arr'#136't).',
        'Appliqu'#130' par OS2-Zero : la d'#130'tection d''inactivit'#130' de la machine virtuelle ne commence qu''apr'#138's ce d'#130'lai.');
  DsAdd('IDLE_SENSITIVITY', 6, 1, '75', 1, 100, 1, '%', '', 1,
        'Seuil de d'#130'tection d''un programme inactif qui lit le clavier sans arr'#136't : plus la valeur est petite, plus vite il est ralenti ; 100 : jamais.',
        'Appliqu'#130' par OS2-Zero : nombre de lectures du clavier sans frappe avant que la machine virtuelle c'#138'de le processeur (100 : jamais).');
  DsAdd('INT_DURING_IO', 6, 0, 'OFF', 0, 0, 0, '', '', 0,
        'Laisse arriver les interruptions pendant les lectures et '#130'critures de disque du programme DOS (utile pour la musique ou les communications).',
        'Pas encore appliqu'#130' par OS2-Zero : la valeur est gard'#130'e avec l''objet et transmise '#133' la session DOS, mais la machine virtuelle ne s''en sert pas encore.');
End;

Function DsFind(N : String) : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  N := UpStr(DsTrim(N));
  For K := 0 To DsN - 1 Do
    If DsT[K].Name = N Then R := K;
  DsFind := R;
End;

{ choix I (a partir de 0) d'un parametre de genre 2 (liste separee par |) }
Function DsChoice(K, I : LongInt) : String;
Var S : String; P : LongInt;
Begin
  S := DsT[K].Ch + '|';
  While I > 0 Do
  Begin
    P := Pos('|', S);
    Delete(S, 1, P);
    Dec(I);
  End;
  P := Pos('|', S);
  If P > 0 Then DsChoice := Copy(S, 1, P - 1) Else DsChoice := '';
End;

Function DsChoiceN(K : LongInt) : LongInt;
Var N, I : LongInt; S : String;
Begin
  S := DsT[K].Ch;
  N := 0;
  If S <> '' Then N := 1;
  For I := 1 To Length(S) Do
    If S[I] = '|' Then Inc(N);
  DsChoiceN := N;
End;

{ valeur V mise en forme pour le parametre K ; Ok faux si elle n'est pas
  valable }
Function DsNorm(K : LongInt; V : String; Var Ok : Boolean) : String;
Var N, E, I : LongInt; S : String;
Begin
  Ok := True;
  V := DsTrim(V);
  DsNorm := V;
  Case DsT[K].Kind Of
    0 :
      Begin
        S := UpStr(V);
        If (S = 'ON') Or (S = 'YES') Or (S = '1') Or (S = 'TRUE') Then DsNorm := 'ON'
        Else If (S = 'OFF') Or (S = 'NO') Or (S = '0') Or (S = 'FALSE') Then DsNorm := 'OFF'
        Else Ok := False;
      End;
    1 :
      Begin
        Val(V, N, E);
        If (E <> 0) Or (V = '') Then Ok := False
        Else
        Begin
          If N < DsT[K].Lo Then N := DsT[K].Lo;
          If N > DsT[K].Hi Then N := DsT[K].Hi;
          DsNorm := IStr(N);
        End;
      End;
    2 :
      Begin
        S := UpStr(V);
        If (Length(S) = 2) And (S[2] = ':') Then S := Copy(S, 1, 1);
        Ok := False;
        For I := 0 To DsChoiceN(K) - 1 Do
          If UpStr(DsChoice(K, I)) = S Then
          Begin
            DsNorm := DsChoice(K, I);
            Ok := True;
          End;
      End;
  Else
    If Length(V) > 250 Then DsNorm := Copy(V, 1, 250);
  End;
End;

{ valeur d'une cle de l'objet courant ('' : absente, defaut Def ; "" :
  texte vide) }
Function PgGet(Sub, Def : String) : String;
Var S : String;
Begin
  S := PrfStr(PgApp, PgKey + ' ' + Sub);
  If S = '' Then PgGet := Def
  Else If S = '""' Then PgGet := ''
  Else PgGet := S;
End;

{ ecrire une cle seulement si la valeur a change (PMMERGE ecrit OS2.INI a
  chaque ecriture) ; la valeur par defaut supprime la cle }
Procedure PgPut(Sub, V, Def, Old : String);
Begin
  If V = Old Then Exit;
  If V = Def Then PrfSet(PgApp, PgKey + ' ' + Sub, '')
  Else If V = '' Then PrfSet(PgApp, PgKey + ' ' + Sub, '""')
  Else PrfSet(PgApp, PgKey + ' ' + Sub, V);
End;

Function BStr(B : Boolean) : String;
Begin
  If B Then BStr := '1' Else BStr := '0';
End;

{ programme MS-DOS (comme IsDosFile du noyau) : .COM, ou en-tete MZ sans
  en-tete PE, LX, LE ou NE d'OS/2 (un NE de Borland Pascal, RTM, est un
  programme DOS en mode protege) }
Function IsDosProgram(Path : String) : Boolean;
Var A, L : LongInt; R : Boolean; E : String;
Begin
  IsDosProgram := False;
  E := ExtOf(Path);
  If UpStr(BaseName(Path)) = 'COMMAND.COM' Then
  Begin
    IsDosProgram := True;
    Exit;
  End;
  If (E <> 'EXE') And (E <> 'COM') Then Exit;
  PmH := 0; A := 0; PmZip := False;
  If DosOpen(Z(Path), LongInt(@PmH), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  R := E = 'COM';
  If PmReadAt(0, 64) And (((PmB[0] = Ord('M')) And (PmB[1] = Ord('Z'))) Or ((PmB[0] = Ord('Z')) And (PmB[1] = Ord('M')))) Then
  Begin
    R := True;
    L := PmD($3C);
    If PmD($1C) = $5A32534F Then R := False
    Else If (L >= 64) And PmReadAt(L, 4) Then
    Begin
      If (PmB[0] = Ord('P')) And (PmB[1] = Ord('E')) Then R := False;
      If (PmB[0] = Ord('L')) And ((PmB[1] = Ord('X')) Or (PmB[1] = Ord('E'))) Then R := False;
      If (PmB[0] = Ord('N')) And (PmB[1] = Ord('E')) Then
        If Not PmReadAt(L, 64) Then R := False
        Else If PmB[$36] <> 1 Then R := False;
    End;
  End;
  Dummy := DosClose(PmH);
  IsDosProgram := R;
End;

{ reglages de l'objet Obj (Path : son programme ; Name : son titre ;
  VDir : repertoire de sa vue, pour DOS plein ecran et Fenetre DOS) }
Procedure PgLoad(Obj : LongInt; Path, Name, VDir : String);
Var K, V, E : LongInt;
Begin
  DsInit;
  PgObj := Obj; PgName := Name; PgVDir := VDir; PgSrcPath := Path;
  { DOS_STARTUP_DRIVE : A: par defaut pour DOS a partir de A:, vide (DOS
    integre) pour les autres objets ; la table est commune aux objets }
  K := DsFind('DOS_STARTUP_DRIVE');
  If K >= 0 Then
    If Obj = OB_DOSA Then DsT[K].Def := 'A:' Else DsT[K].Def := '';
  If Obj = OB_DOSFS Then
  Begin
    PgKey := '*DOSFS'; PgPath := 'C:\COMMAND.COM';
  End
  Else If Obj = OB_DOSWIN Then
  Begin
    PgKey := '*DOSWIN'; PgPath := 'C:\COMMAND.COM';
  End
  Else If Obj = OB_DOSA Then
  Begin
    PgKey := '*DOSA'; PgPath := 'C:\COMMAND.COM';
  End
  Else
  Begin
    PgKey := UpStr(Path); PgPath := Path;
  End;
  PgExe := PgGet('*EXE', PgPath);
  PgPm := False; PgDos := False;
  If UpStr(BaseName(PgExe)) = 'COMMAND.COM' Then PgDos := True
  Else If IsPmProgram(PgExe) Then PgPm := True
  Else PgDos := IsDosProgram(PgExe);
  If PgPm Then PgTypeDef := 5
  Else If PgDos Then
  Begin
    If Obj = OB_DOSWIN Then PgTypeDef := 4 Else PgTypeDef := 3;
  End
  Else PgTypeDef := 1;
  Val(PgGet('*TYPE', ''), V, E);
  If E <> 0 Then V := PgTypeDef;
  If PgPm Then V := 5
  Else If PgDos And (V <> 3) And (V <> 4) Then V := PgTypeDef
  Else If Not PgDos And (V <> 1) And (V <> 2) Then V := PgTypeDef;
  PgType := V;
  { DOS plein ecran et Fenetre DOS se ferment a la fin ; un programme
    attend une touche (comme avant ce carnet) }
  PgCloseDef := (Obj = OB_DOSFS) Or (Obj = OB_DOSWIN) Or (Obj = OB_DOSA);
  PgClose := PgGet('*CLOSE', BStr(PgCloseDef)) = '1';
  PgPrm := PgGet('*PARAMS', '');
  If (Obj = OB_DOSFS) Or (Obj = OB_DOSWIN) Or (Obj = OB_DOSA) Then PgDirDef := VDir Else PgDirDef := DirOf(PgPath);
  PgDir := PgGet('*DIR', PgDirDef);
  PgTitle := PgGet('*TITLE', Name);
  For K := 0 To DsN - 1 Do
  Begin
    If PgDos Then DsVal[K] := PgGet(DsT[K].Name, DsT[K].Def) Else DsVal[K] := DsT[K].Def;
    DsOld[K] := DsVal[K];
  End;
  PgOldExe := PgExe; PgOldPrm := PgPrm; PgOldDir := PgDir; PgOldTitle := PgTitle;
  PgOldType := PgType; PgOldClose := PgClose;
End;

Procedure PgSave;
Var Re : Boolean;
Begin
  Re := UpStr(PgExe) <> UpStr(PgOldExe);
  PgPut('*EXE', PgExe, PgPath, PgOldExe);
  PgPut('*PARAMS', PgPrm, '', PgOldPrm);
  PgPut('*DIR', PgDir, PgDirDef, PgOldDir);
  PgPut('*TITLE', PgTitle, PgName, PgOldTitle);
  PgPut('*TYPE', IStr(PgType), IStr(PgTypeDef), IStr(PgOldType));
  PgPut('*CLOSE', BStr(PgClose), BStr(PgCloseDef), BStr(PgOldClose));
  PgOldExe := PgExe; PgOldPrm := PgPrm; PgOldDir := PgDir; PgOldTitle := PgTitle;
  PgOldType := PgType; PgOldClose := PgClose;
  { autre programme : genre de session recalcule }
  If Re Then PgLoad(PgObj, PgSrcPath, PgName, PgVDir);
End;

Procedure PgSaveDos;
Var K : LongInt;
Begin
  For K := 0 To DsN - 1 Do
  Begin
    PgPut(DsT[K].Name, DsVal[K], DsT[K].Def, DsOld[K]);
    DsOld[K] := DsVal[K];
  End;
End;

Function PgEntryText(Id : LongInt) : String;
Begin
  PgTxt[0] := 0;
  Dummy := WinQueryWindowText(WinWindowFromID(NbClient, Id), 256, LongInt(@PgTxt));
  PgEntryText := GetZ(LongInt(@PgTxt));
End;

{ valeurs des zones de saisie de la page affichee du carnet }
Procedure PgReadPage;
Begin
  If (NbKind <> 3) Or (NbClient = 0) Or (PgShown = 0) Then Exit;
  If PgShown = 1 Then
  Begin
    If WinWindowFromID(NbClient, 800) = 0 Then Exit;
    PgExe := DsTrim(PgEntryText(800));
    If PgExe = '' Then PgExe := PgPath;
    PgPrm := DsTrim(PgEntryText(801));
    PgDir := DsTrim(PgEntryText(802));
  End
  Else If PgShown = 3 Then
  Begin
    If WinWindowFromID(NbClient, 820) = 0 Then Exit;
    PgTitle := DsTrim(PgEntryText(820));
    If PgTitle = '' Then PgTitle := PgName;
  End;
End;

Procedure PgFlush;
Begin
  If NbKind <> 3 Then Exit;
  PgReadPage;
  PgSave;
End;

{ bloc d'environnement des parametres DOS differents du defaut }
Procedure PgEnv;
Var K, P : LongInt; S : String;
Begin
  P := 0;
  For K := 0 To DsN - 1 Do
    { DOS_STARTUP_DRIVE : toujours transmis (son defaut vaut A: pour
      l'objet DOS a partir de A:) }
    If (DsVal[K] <> DsT[K].Def) Or ((DsT[K].Name = 'DOS_STARTUP_DRIVE') And (DsVal[K] <> '')) Then
    Begin
      S := DsT[K].Name + '=' + DsVal[K];
      If P + Length(S) + 2 < SizeOf(RunEnvBuf) Then
      Begin
        PutZ(LongInt(@RunEnvBuf) + P, S);
        P := P + Length(S) + 1;
      End;
    End;
  RunEnvBuf[P] := 0; RunEnvBuf[P + 1] := 0;
  If P > 0 Then RunEnv := LongInt(@RunEnvBuf) Else RunEnv := 0;
End;

{ lancer l'objet courant selon ses reglages }
Procedure PgRun;
Var D : String;
Begin
  RunEnv := 0;
  If PgDos Then PgEnv;
  RunTitle := PgTitle;
  If PgType = 5 Then
  Begin
    D := PgDir;
    If (Length(D) >= 2) And (D[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(D[1])) - 64);
    If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
    If D <> '' Then Dummy := DosSetCurrentDir(Z(D));
    RunPm(PgExe, PgPrm);
  End
  Else If (PgType = 2) Or (PgType = 4) Then
  Begin
    RunArgs := PgPrm;
    RunWindowOf(PgExe, PgTitle, PgDir);
    RunArgs := '';
  End
  Else RunProgram(PgExe, PgPrm, PgDir, Not PgClose);
  RunEnv := 0; RunTitle := '';
End;

Procedure PgFromItem(K : LongInt);
Var VP : String;
Begin
  VP := '';
  If Vw(It(K)^.View)^.Kind = VK_DIR Then VP := Vw(It(K)^.View)^.Path;
  PgLoad(It(K)^.Obj, It(K)^.Path, It(K)^.Name, VP);
End;

{ ouvrir un objet programme (.EXE, .COM, DOS plein ecran, Fenetre DOS) ;
  le carnet ouvert pour un autre objet garde ses valeurs }
Procedure RunPgmObj(K : LongInt);
Var Open : Boolean; SObj : LongInt; SPath, SName, SDir : String;
Begin
  If DsActive Then
  Begin
    ShowMsg('Fermez d''abord la bo'#140'te Param'#138'tres DOS.', 'Bureau', MB_OK Or MB_WARNING);
    Exit;
  End;
  Open := (NbKind = 3) And (FindView(VK_NOTE, 'PGM') >= 0);
  SObj := 0; SPath := ''; SName := ''; SDir := '';
  If Open Then
  Begin
    PgFlush;
    SObj := PgObj; SPath := PgSrcPath; SName := PgName; SDir := PgVDir;
  End;
  PgFromItem(K);
  PgRun;
  If Open Then PgLoad(SObj, SPath, SName, SDir);
End;

{ objet programme : carnet Parametres }
Function PgIsObj(K : LongInt) : Boolean;
Begin
  PgIsObj := (It(K)^.Obj = OB_EXE) Or (It(K)^.Obj = OB_DOSFS) Or (It(K)^.Obj = OB_DOSWIN) Or
             (It(K)^.Obj = OB_DOSA);
End;

Procedure PgProps(K : LongInt);
Var W : LongInt;
Begin
  If DsActive Then Exit;
  W := FindView(VK_NOTE, 'PGM');
  If W >= 0 Then
  Begin
    PgFlush;
    PgShown := 0;
    CloseView(W);
  End;
  PgFromItem(K);
  OpenNb(3, 0);
End;

Procedure OpenItem(K : LongInt);
Var V : LongInt; P : String;
Begin
  If (K < 0) Or (It(K)^.Use = 0) Then Exit;
  V := It(K)^.View;
  Case It(K)^.Obj Of
    OB_SYS : OpenFolder(VK_SYS, '', 'Syst'#138'me OS2-Zero');
    OB_DRIVES : OpenFolder(VK_DRIVES, '', 'Lecteurs');
    OB_CMD :
      Begin
        If Vw(V)^.Kind = VK_DIR Then P := Vw(V)^.Path Else P := '';
        RunProgram(Comspec, '', P, False);
      End;
    OB_CMDWIN :
      Begin
        If Vw(V)^.Kind = VK_DIR Then P := Vw(V)^.Path Else P := '';
        RunWindow(P);
      End;
    OB_DOSFS :
      Begin
        { session DOS plein ecran : l'interpreteur de commandes integre
          de la machine virtuelle DOS (COMMAND.COM) }
        RunPgmObj(K);
      End;
    OB_DOSWIN :
      Begin
        { session DOS dans une fenetre de PM (PMVIOP.DLL) : COMMAND.COM de
          la machine virtuelle ; un mode graphique passe en plein ecran }
        RunPgmObj(K);
      End;
    OB_DOSA :
      Begin
        { DOS a partir de A: : session plein ecran dont la machine
          virtuelle demarre le DOS de la disquette (DOS_STARTUP_DRIVE) ;
          sans disquette, la session le dit et attend une touche }
        RunPgmObj(K);
      End;
    OB_BASHFS :
      Begin
        { Bash plein ecran : BASH.EXE dans une nouvelle session }
        If Vw(V)^.Kind = VK_DIR Then P := Vw(V)^.Path Else P := '';
        RunProgram('C:\BASH.EXE', '', P, False);
      End;
    OB_BASHWIN :
      Begin
        { Bash en fenetre : BASH.EXE dans une fenetre de PM (PMVIOP.DLL) }
        If Vw(V)^.Kind = VK_DIR Then P := Vw(V)^.Path Else P := '';
        RunWindowOf('C:\BASH.EXE', 'Bash', P);
      End;
    OB_ZPSFS :
      Begin
        { Zero PowerSheller plein ecran : ZPSHELL.EXE dans une nouvelle
          session }
        If Vw(V)^.Kind = VK_DIR Then P := Vw(V)^.Path Else P := '';
        RunProgram('C:\ZPSHELL.EXE', '', P, False);
      End;
    OB_ZPSWIN :
      Begin
        { Zero PowerSheller en fenetre : ZPSHELL.EXE dans une fenetre de
          PM (PMVIOP.DLL) }
        If Vw(V)^.Kind = VK_DIR Then P := Vw(V)^.Path Else P := '';
        RunWindowOf('C:\ZPSHELL.EXE', 'Zero PowerSheller', P);
      End;
    OB_WINOS2FS :
      Begin
        { WIN-OS/2 plein ecran : WINOS2.EXE /FS dans sa propre session
          (VGA 640 x 480 ; Ctrl+Echap revient au bureau) }
        If Vw(V)^.Kind = VK_DIR Then P := Vw(V)^.Path Else P := '';
        RunTitle := 'WIN-OS/2';
        RunProgram('C:\WINOS2.EXE', '/FS', P, False);
        RunTitle := '';
      End;
    OB_WINOS2WIN :
      Begin
        { WIN-OS/2 en fenetre : programme de PM, session WIN-OS/2 commune }
        RunPm('C:\WINOS2.EXE', '');
      End;
    OB_SHUTDOWN : Shutdown;
    OB_WINLIST : OpenWinList;
    OB_INFO : SysInfo;
    OB_HELP : Help;
    OB_DIR : OpenFolder(VK_DIR, It(K)^.Path, It(K)^.Path);
    OB_EXE :
      If IsPmProgram(It(K)^.Path) Then
      Begin
        { programme de PM : dans la session de Presentation Manager }
        P := DirOf(It(K)^.Path);
        If (Length(P) >= 2) And (P[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(P[1])) - 64);
        If (Length(P) > 3) And (P[Length(P)] = '\') Then P := Copy(P, 1, Length(P) - 1);
        Dummy := DosSetCurrentDir(Z(P));
        RunPm(It(K)^.Path, '');
      End
      { reglages du carnet Parametres de l'objet (session, parametres DOS) }
      Else RunPgmObj(K);
    OB_BATCH : RunProgram(Comspec, '/C ' + It(K)^.Path, DirOf(It(K)^.Path), True);
    OB_DATA : OpenViewer(It(K)^.Path);
    OB_TEMPLATES : OpenFolder(VK_TEMPL, '', 'Mod'#138'les');
    OB_SETUP : OpenFolder(VK_SETUP, '', 'Configuration du syst'#138'me');
    OB_SYSSET : OpenNotebook(0);
    OB_MOUSE : OpenNb(1, 0);
    OB_COLORS : OpenNotebook(6);
    OB_LANG : OpenNotebook(7);
    OB_COUNTRY : OpenNb(2, 0);
    OB_GAMES : OpenFolder(VK_GAMES, '', 'Jeux');
    OB_DEVKIT : OpenFolder(VK_DEVKIT, '', 'Developer Kit');
    OB_PRODUCT : OpenFolder(VK_PRODUCT, '', 'Productivit'#130);
    OB_GAME :
      { programme de PM : session de Presentation Manager ; programme en mode
        texte (VIO, ex. Python 3) : dans une fenetre OS/2 (bouclier VIO),
        comme le Workplace Shell d'OS/2 ; sans fenetre, il tournait cache }
    Begin
      { jeu lance du dossier Jeux : GAMERS.DLL compte les lancements }
      If (Vw(It(K)^.View)^.Kind = VK_GAMES) And (UpStr(It(K)^.Path) <> GameStatPath) Then
        BanLaunched(It(K)^.Name);
      { Reference des commandes : VIEW ouvre directement le livre
        CMDREF.INF (sans argument, il n'affichait que sa syntaxe) }
      If (UpStr(It(K)^.Path) = 'C:\VIEW.EXE') And FileExists('C:\CMDREF.INF') Then
        RunPm(It(K)^.Path, 'C:\CMDREF.INF')
      Else If IsPmProgram(It(K)^.Path) Then RunPm(It(K)^.Path, '')
      Else RunWindowOf(It(K)^.Path, It(K)^.Name, DirOf(It(K)^.Path));
    End;
    OB_MMFOLDER : OpenFolder(VK_MM, '', 'Multim'#130'dia');
    OB_LEISURE : OpenFolder(VK_LEISURE, '', 'Loisirs');
    OB_SCIENCE : OpenFolder(VK_SCIENCE, '', 'Science');
    OB_NETTOOLS : OpenFolder(VK_NETTOOLS, '', 'Outils r'#130'seau');
    OB_AITOOLS : OpenFolder(VK_AITOOLS, '', 'Outils IA');
    OB_TECHNO : OpenFolder(VK_TECHNO, '', 'Technologie');
    OB_SOUND :
      If FileExists('C:\DIGAUDIO.EXE') Then RunPm('C:\DIGAUDIO.EXE', QArg(It(K)^.Path)) Else OpenViewer(It(K)^.Path);
    OB_SONG : RunPm('C:\NOTATOR.EXE', QArg(It(K)^.Path));
    OB_MP3 : RunPm('C:\MP3PLAY.EXE', QArg(It(K)^.Path));
    OB_ARCFILE : RunPm('C:\ARCHIVE.EXE', QArg(It(K)^.Path));
    OB_IMAGE : RunPm(PaintPath, QArg(It(K)^.Path));
    OB_WORDDOC : RunPm(WordiumPath, QArg(It(K)^.Path));
    OB_XLSDOC : RunPm(ExcelsiorPath, QArg(It(K)^.Path));
    OB_HTML : RunPm(BrowserPath, QArg(It(K)^.Path));
    OB_TEXT : RunPm('C:\NOTEPAD.EXE', QArg(It(K)^.Path));
    OB_SHRED : ShowMsg('Glissez un objet sur le broyeur (bouton 2 de la souris) pour le supprimer.', 'Broyeur',
                       MB_OK Or MB_INFORMATION);
    OB_TPLDIR, OB_TPLDATA, OB_TPLCMD :
      If CreateFromTemplate(It(K)^.Obj, DeskDir) Then RefreshDir(DeskDir);
  End;
End;

{ un repertoire et son contenu }
Function RemoveTree(Dir : String) : LongInt;
Var H, N, Rc, A, K : LongInt; S : String; Fb : Array[0..299] Of Byte;
Begin
  If Dir[Length(Dir)] <> '\' Then Dir := Dir + '\';
  H := -1; N := 1;
  Rc := DosFindFirst(Z(Dir + '*.*'), LongInt(@H), $37, LongInt(@Fb), 300, LongInt(@N), 1);
  While (Rc = 0) And (N > 0) Do
  Begin
    A := RdL(LongInt(@Fb) + 24);
    S := '';
    For K := 0 To Fb[28] - 1 Do S := S + Chr(Fb[29 + K]);
    If (S <> '.') And (S <> '..') Then
    Begin
      If (A And $10) <> 0 Then Dummy := RemoveTree(Dir + S)
      Else Dummy := DosDelete(Z(Dir + S));
    End;
    N := 1;
    Rc := DosFindNext(H, LongInt(@Fb), 300, LongInt(@N));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
  RemoveTree := DosDeleteDir(Z(Copy(Dir, 1, Length(Dir) - 1)));
End;

{ l'objet K peut-il etre supprime ? (raccourci, fichier, dossier sauf la
  racine d'une unite) }
Function Deletable(K : LongInt) : Boolean;
Begin
  Deletable := (It(K)^.Shadow <> 0) Or IsFileItem(K) And ((It(K)^.Obj = OB_EXE) Or (It(K)^.Obj = OB_BATCH) Or
               (It(K)^.Obj = OB_DATA) Or (It(K)^.Obj = OB_HTML) Or (It(K)^.Obj = OB_TEXT) Or
               (It(K)^.Obj = OB_IMAGE) Or (It(K)^.Obj = OB_WORDDOC) Or (It(K)^.Obj = OB_XLSDOC) Or
               (It(K)^.Obj = OB_ARCFILE) Or
               ((It(K)^.Obj = OB_DIR) And (Length(It(K)^.Path) > 3)));
End;

{ supprimer l'objet K (Ask : confirmation) ; rend TRUE si fait }
Function DoDelete(K : LongInt; Ask : Boolean) : Boolean;
Var V, R : LongInt; T, Nm : String;
Begin
  DoDelete := False;
  If (K < 0) Or Not Deletable(K) Then Exit;
  V := It(K)^.View;
  If It(K)^.Shadow <> 0 Then T := 'le raccourci ' + It(K)^.Name
  Else If It(K)^.Obj = OB_DIR Then T := 'le dossier ' + It(K)^.Path + ' et son contenu'
  Else T := 'le fichier ' + It(K)^.Path;
  { parametres du systeme : confirmations }
  If (It(K)^.Obj = OB_DIR) And (It(K)^.Shadow = 0) Then Ask := Ask And (CfgConf[0] <> 0)
  Else Ask := Ask And (CfgConf[1] <> 0);
  If Ask Then
    If WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z('Supprimer ' + T + ' ?'), Z2('Supprimer'), 0,
                     MB_YESNO Or MB_WARNING Or MB_MOVEABLE) <> MBID_YES Then Exit;
  If It(K)^.Shadow <> 0 Then
  Begin
    If Vw(V)^.Kind = VK_DESK Then DelShadow('BUREAU', It(K)^.Name) Else DelShadow(UpStr(Vw(V)^.Path), It(K)^.Name);
    R := 0;
  End
  Else If It(K)^.Obj = OB_DIR Then R := RemoveTree(It(K)^.Path)
  Else R := DosDelete(Z(It(K)^.Path));
  If R <> 0 Then
    ShowMsg('Impossible de supprimer ' + T + ' (unit'#130' en lecture seule ?).', 'Supprimer', MB_OK Or MB_ERROR)
  Else DoDelete := True;
End;

Procedure DeleteItem(K : LongInt);
Var V : LongInt; P : String;
Begin
  If K < 0 Then Exit;
  V := It(K)^.View;
  P := DirOf(It(K)^.Path);
  If DoDelete(K, True) Then
  Begin
    Populate(V);
    Dummy := WinInvalidateRect(Vw(V)^.Client, 0, 1);
    If P <> '' Then RefreshDir(P);
  End;
End;

{ ==================================================================== }
{ Couper, Copier, Coller, Renommer, Proprietes (objets choisis)          }
{ ==================================================================== }
{ Le presse-papiers des fichiers et dossiers est celui de l'Explorateur
  OS2-Zero (memoire partagee \SHAREMEM\EXPLORER.CLP, texte CF_TEXT) : on
  copie sur le bureau et on colle dans l'Explorateur, ou l'inverse. Les
  objets du systeme (programmes, dossiers Jeux...) et les raccourcis
  copies deviennent des raccourcis au Coller. }

Function ClipMem : LongInt;
Var P : LongInt;
Begin
  P := 0;
  If DosGetNamedSharedMem(LongInt(@P), Z(ClipName), 3) <> 0 Then
  Begin
    P := 0;
    If DosAllocSharedMem(LongInt(@P), Z(ClipName), ClipSz, $13) <> 0 Then P := 0
    Else WrL(P, 0);
  End;
  ClipMem := P;
End;

{ texte de PM (CF_TEXT) egal a celui pose par Copier ? }
Function ClipCurrent(P : LongInt) : Boolean;
Var D, K : LongInt;
Begin
  ClipCurrent := False;
  If (P = 0) Or (RdL(P) = 0) Then Exit;
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  D := WinQueryClipbrdData(Hab, 1);
  If D <> 0 Then
  Begin
    K := 0;
    While (K < 16000) And (RdB(D + K) = RdB(P + ClipTxt + K)) And (RdB(D + K) <> 0) Do Inc(K);
    ClipCurrent := (RdB(D + K) = 0) And (RdB(P + ClipTxt + K) = 0);
  End;
  Dummy := WinCloseClipbrd(Hab);
End;

Function TextHash(A : LongInt) : LongInt;
Var H, K, C : LongInt;
Begin
  H := 5381; K := 0;
  C := RdB(A);
  While (C <> 0) And (K < 30000) Do
  Begin
    H := ((H Shl 5) + H + C) And $0FFFFFFF;
    Inc(K);
    C := RdB(A + K);
  End;
  TextHash := H;
End;

Function ObjValid(P : LongInt) : Boolean;
Begin
  ObjValid := (ObjN > 0) And (TextHash(P + ClipTxt) = ObjHash);
End;

Function ClipAvail : Boolean;
Var P : LongInt;
Begin
  P := ClipMem;
  ClipAvail := ClipCurrent(P) And ((RdL(P + 4) > 0) Or ObjValid(P));
End;

Function NoSlash(S : String) : String;
Begin
  If (Length(S) > 3) And (S[Length(S)] = '\') Then S := Copy(S, 1, Length(S) - 1);
  NoSlash := S;
End;

Function BaseOf(S : String) : String;
Begin
  S := NoSlash(S);
  While Pos('\', S) > 0 Do Delete(S, 1, Pos('\', S));
  BaseOf := S;
End;

{ conteneur des raccourcis de la vue d'un objet }
Function ViewCont(V : LongInt) : String;
Begin
  If Vw(V)^.Kind = VK_DESK Then ViewCont := 'BUREAU' Else ViewCont := UpStr(Vw(V)^.Path);
End;

{ Couper (Mode 2) ou Copier (Mode 1) les objets SelK[0..SelN-1] }
Procedure ClipPut(Mode : LongInt);
Var P, I, N, Q, T, K, S : LongInt; Nm : String; IsF : Boolean;
Begin
  If SelN = 0 Then Exit;
  P := ClipMem;
  If P = 0 Then Exit;
  N := 0; Q := P + 16; T := P + ClipTxt; ObjN := 0;
  For I := 0 To SelN - 1 Do
  Begin
    S := SelK[I];
    IsF := IsFileItem(S) And (It(S)^.Shadow = 0) And (Length(NoSlash(It(S)^.Path)) > 3);
    If IsF Then Nm := NoSlash(It(S)^.Path) Else Nm := It(S)^.Name;
    If (Q - P < ClipTxt - 300) And (T - P < ClipSz - 300) Then
    Begin
      If IsF Then
      Begin
        PutZ(Q, Nm); Q := Q + Length(Nm) + 1;
        Inc(N);
      End
      Else If ObjN < 32 Then
      Begin
        ObjName[ObjN] := It(S)^.Name;
        ObjTarget[ObjN] := TargetOf(S);
        If It(S)^.Shadow <> 0 Then ObjCont[ObjN] := ViewCont(It(S)^.View) Else ObjCont[ObjN] := '';
        Inc(ObjN);
      End;
      If T > P + ClipTxt Then
      Begin
        WrB(T, 13); WrB(T + 1, 10); T := T + 2;
      End;
      For K := 1 To Length(Nm) Do WrB(T + K - 1, Ord(Nm[K]));
      T := T + Length(Nm);
    End;
  End;
  WrB(T, 0);
  WrL(P + 4, N);
  WrL(P, Mode);
  ObjMode := Mode;
  ObjHash := TextHash(P + ClipTxt);
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, P + ClipTxt, 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

{ "Copie de nom", "Copie (2) de nom"... }
Function CopyName(Dir, Nm : String) : String;
Var K : LongInt; S : String;
Begin
  K := 1;
  Repeat
    If K = 1 Then S := 'Copie de ' + Nm Else S := 'Copie (' + IStr(K) + ') de ' + Nm;
    Inc(K);
  Until Not FileExists(Dir + S) Or (K > 99);
  CopyName := S;
End;

{ supprimer un fichier ou un dossier et son contenu }
Function KillPath(S : String) : LongInt;
Var Info : Array[0..63] Of Byte;
Begin
  KillPath := 0;
  If DosQueryPathInfo(Z(S), 1, LongInt(@Info), 64) <> 0 Then Exit;
  If (Info[20] And $10) <> 0 Then KillPath := RemoveTree(S) Else KillPath := DosDelete(Z(S));
End;

{ un fichier ou dossier S colle dans Dir (avec \) ; faux pour tout arreter }
Function PasteOne(S, Dir : String; Cut : Boolean) : Boolean;
Var Nm, D, US, UD : String; R : LongInt;
Begin
  PasteOne := True;
  Nm := BaseOf(S);
  US := UpStr(NoSlash(S)); UD := UpStr(Dir);
  If Not FileExists(S) Then
  Begin
    ShowMsg('Introuvable : ' + S + '.', 'Coller', MB_OK Or MB_ERROR);
    Exit;
  End;
  { un dossier dans lui-meme ou dans un de ses sous-dossiers }
  If Copy(UD, 1, Length(US) + 1) = US + '\' Then
  Begin
    ShowMsg('Impossible de copier ' + Nm + ' : le dossier de destination est un sous-dossier du dossier source.',
            'Coller', MB_OK Or MB_ERROR);
    Exit;
  End;
  If UpStr(DirOf(US)) = UD Then
  Begin
    If Cut Then Exit;                      { deja la }
    D := Dir + CopyName(Dir, Nm);
  End
  Else
  Begin
    D := Dir + Nm;
    If FileExists(D) Then
    Begin
      R := WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z('Ce dossier contient d'#130'j'#133' un objet nomm'#130' ' + Nm + '.' + Chr(10) +
                         Chr(10) + 'Voulez-vous le remplacer ?'), Z2('Confirmer le remplacement'), 0,
                         MB_YESNOCANCEL Or MB_QUERY Or MB_MOVEABLE);
      If R = MBID_CANCEL Then
      Begin
        PasteOne := False;
        Exit;
      End;
      If R <> MBID_YES Then Exit;
      R := KillPath(D);
      If R <> 0 Then
      Begin
        ShowMsg('Impossible de remplacer ' + D + ' (erreur ' + IStr(R) + ').', 'Coller', MB_OK Or MB_ERROR);
        Exit;
      End;
    End;
  End;
  If Cut And (UpCase(S[1]) = UpCase(D[1])) Then
  Begin
    R := DosMove(Z(NoSlash(S)), Z2(D));
    If R = 0 Then Exit;
  End;
  R := DosCopy(Z(NoSlash(S)), Z2(D), 0);
  If R <> 0 Then
  Begin
    ShowMsg('Copie impossible de ' + S + ' vers ' + Dir + ' (erreur ' + IStr(R) + ').', 'Coller', MB_OK Or MB_ERROR);
    Exit;
  End;
  If Cut Then
  Begin
    R := KillPath(NoSlash(S));
    If R <> 0 Then ShowMsg('Copie faite, mais ' + S + ' n''a pas pu '#136'tre supprim'#130' (erreur ' + IStr(R) + ').', 'Coller',
                           MB_OK Or MB_WARNING);
  End;
End;

{ actualiser le bureau et tous les dossiers ouverts }
Procedure RefreshAll;
Var V : LongInt;
Begin
  For V := 0 To ViewCap - 1 Do
    If (Vw(V)^.Use <> 0) And ((Vw(V)^.Kind = VK_DIR) Or (Vw(V)^.Kind = VK_DESK)) Then
    Begin
      Populate(V);
      Dummy := WinInvalidateRect(Vw(V)^.Client, 0, 1);
    End;
End;

{ Coller dans Dir (Shadow : Coller le raccourci) }
Procedure DoPaste(Dir : String; Shadow : Boolean);
Var P, N, I, Q, Mode : LongInt; S : String; Objs : Boolean;
Begin
  If Dir = '' Then Exit;
  If Dir[Length(Dir)] <> '\' Then Dir := Dir + '\';
  P := ClipMem;
  If Not ClipCurrent(P) Then
  Begin
    WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  Mode := RdL(P); N := RdL(P + 4);
  Objs := ObjValid(P);
  Q := P + 16;
  For I := 1 To N Do
  Begin
    S := GetZ(Q);
    Q := Q + Length(S) + 1;
    If Shadow Then MakeShadow(ContOf(Dir), BaseOf(S), NoSlash(S))
    Else If Not PasteOne(S, Dir, Mode = 2) Then Break;
  End;
  If Objs Then
    For I := 0 To ObjN - 1 Do
    Begin
      MakeShadow(ContOf(Dir), ObjName[I], ObjTarget[I]);
      { raccourci coupe : il quitte son ancien dossier }
      If (Mode = 2) And Not Shadow And (ObjCont[I] <> '') Then DelShadow(ObjCont[I], ObjName[I]);
    End;
  { Couper : la liste ne sert qu'une fois }
  If (Mode = 2) And Not Shadow Then
  Begin
    WrL(P, 0); ObjN := 0;
    If WinOpenClipbrd(Hab) <> 0 Then
    Begin
      Dummy := WinEmptyClipbrd(Hab);
      Dummy := WinCloseClipbrd(Hab);
    End;
  End;
  RefreshAll;
End;

{ repertoire ou se colle ce qui est depose dans la vue V (sur K : un dossier) }
Function PasteDir(V, K : LongInt) : String;
Begin
  PasteDir := '';
  If (K >= 0) And (It(K)^.Obj = OB_DIR) And (It(K)^.Path <> '') Then PasteDir := It(K)^.Path
  Else If K < 0 Then
  Begin
    If Vw(V)^.Kind = VK_DESK Then PasteDir := DeskDir
    Else If Vw(V)^.Kind = VK_DIR Then PasteDir := Vw(V)^.Path;
  End;
End;

{ supprimer les objets choisis (une seule confirmation) }
Procedure DeleteSel(V, K : LongInt);
Var I, N : LongInt; Ask : Boolean;
Begin
  GatherSel(V, K);
  If SelN = 0 Then Exit;
  If SelN = 1 Then
  Begin
    DeleteItem(SelK[0]);
    Exit;
  End;
  N := 0;
  For I := 0 To SelN - 1 Do If Deletable(SelK[I]) Then Inc(N);
  If N = 0 Then
  Begin
    WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  If (CfgConf[0] <> 0) Or (CfgConf[1] <> 0) Then
    If WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z('Supprimer ces ' + IStr(N) + ' objets ?'), Z2('Supprimer'), 0,
                     MB_YESNO Or MB_WARNING Or MB_MOVEABLE) <> MBID_YES Then Exit;
  For I := 0 To SelN - 1 Do
    If Deletable(SelK[I]) Then
      If Not DoDelete(SelK[I], False) Then Break;
  RefreshAll;
End;

{ ------------------------------------------------------ boite Renommer }

Function RnText : String;
Var N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  For N := 0 To 259 Do B[N] := 0;
  N := WinQueryWindowText(RnEd, 250, LongInt(@B));
  S := '';
  While (Length(S) < N) And (Length(S) < 250) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  RnText := S;
End;

Function RnProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Ps, Fl, Vk, F : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  RnProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        GText(Ps, 12, Rc[3] - 26, RnLabel, CLR_BLACK, CLR_PALEGRAY);
        Dummy := WinEndPaint(Ps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = 1 Then RnEnd := 1
      Else If Lo16(Mp1) = 2 Then RnEnd := 2;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        RnProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then RnProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Then
        Begin
          If WinQueryFocus(HWND_DESKTOP) = RnCaB Then RnEnd := 2 Else RnEnd := 1;
        End
        Else If Vk = VK_ESC Then RnEnd := 2
        Else If (Vk = VK_TAB) Or (Vk = VK_BACKTAB) Then
        Begin
          F := WinQueryFocus(HWND_DESKTOP);
          If ((Vk = VK_TAB) And ((Fl And KC_SHIFT) = 0)) Then
          Begin
            If F = RnEd Then F := RnOkB Else If F = RnOkB Then F := RnCaB Else F := RnEd;
          End
          Else If F = RnEd Then F := RnCaB Else If F = RnCaB Then F := RnOkB Else F := RnEd;
          Dummy := WinSetFocus(HWND_DESKTOP, F);
        End
        Else RnProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : RnEnd := 2;
  Else
    RnProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ demander un nouveau nom (Old : nom actuel) ; '' si Annuler }
Function AskName(Old : String) : String;
Var Fl, W, H, X, Y : LongInt; Rc : Array[0..3] Of LongInt; Qm : Array[0..7] Of LongInt; S : String;
Begin
  AskName := '';
  If Not RnReg Then
  Begin
    Dummy := WinRegisterClass(Hab, Z('WPRename'), LongInt(@RnProc), 0, 0);
    RnReg := True;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  RnCl := 0;
  RnFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('WPRename'), Z2(Tr('Renommer')), 0, 0, 0, LongInt(@RnCl));
  If RnFr = 0 Then Exit;
  W := 420; H := 100; RnH := H;
  RnLabel := 'Nouveau nom de ' + Old + ' :';
  If Length(RnLabel) > 50 Then RnLabel := 'Nouveau nom :';
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(RnFr, LongInt(@Rc), 0);
  X := MaxI(0, (ScrW - (Rc[2] - Rc[0])) Div 2);
  Y := MaxI(0, (ScrH - (Rc[3] - Rc[1])) Div 2);
  Dummy := WinSetWindowPos(RnFr, HWND_TOP, X, Y, Rc[2] - Rc[0], Rc[3] - Rc[1],
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  RnEd := WinCreateWindow(RnCl, WC_ENTRYFIELD, Z(Old), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                          12, H - 62, W - 24, 20, RnCl, HWND_TOP, 12, 0, 0);
  Dummy := WinSendMsg(RnEd, EM_SETTEXTLIMIT, 250, 0);
  RnOkB := WinCreateWindow(RnCl, WC_BUTTON, Z('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           W - 208, 8, 96, 26, RnCl, HWND_TOP, 1, 0, 0);
  RnCaB := WinCreateWindow(RnCl, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                           W - 104, 8, 96, 26, RnCl, HWND_TOP, 2, 0, 0);
  { nom sans l'extension choisi (comme l'Explorateur de Windows) }
  X := Length(Old);
  While (X > 0) And (Old[X] <> '.') Do Dec(X);
  If X <= 1 Then X := Length(Old) + 1;
  Dummy := WinSendMsg(RnEd, EM_SETSEL, (X - 1) Shl 16, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, RnFr);
  Dummy := WinSetFocus(HWND_DESKTOP, RnEd);
  RnEnd := 0;
  While RnEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qm), 0, 0, 0) = 0 Then RnEnd := 2
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qm));
  S := '';
  If RnEnd = 1 Then S := RnText;
  Dummy := WinDestroyWindow(RnFr);
  RnFr := 0;
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  AskName := S;
End;

Function BadName(S : String) : Boolean;
Var K : LongInt;
Begin
  BadName := (S = '') Or (S = '.') Or (S = '..');
  For K := 1 To Length(S) Do
    If (Pos(S[K], '\/:*?"<>|') > 0) Or (Ord(S[K]) < 32) Then BadName := True;
End;

{ Renommer l'objet K (fichier, dossier ou raccourci) }
Procedure RenameItem(K : LongInt);
Var V, R : LongInt; Old, Nw, Src, Dst, Pos0, Tg, Cont : String;
Begin
  If (K < 0) Or Not Deletable(K) Then
  Begin
    WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  V := It(K)^.View;
  If It(K)^.Shadow <> 0 Then Old := It(K)^.Name Else Old := BaseOf(It(K)^.Path);
  Nw := AskName(Old);
  If (Nw = '') Or (Nw = Old) Then Exit;
  If BadName(Nw) Then
  Begin
    ShowMsg('Un nom ne peut contenir aucun des caract'#138'res suivants : \ / : * ? " < > |', 'Renommer',
            MB_OK Or MB_WARNING);
    Exit;
  End;
  Pos0 := PrfStr('PMSHELL', 'POS ' + It(K)^.Name);
  If It(K)^.Shadow <> 0 Then
  Begin
    Cont := ViewCont(V);
    Tg := PrfStr(ShadowApp, Cont + '|' + Old);
    If ShadowExists(Cont, Nw) Then
    Begin
      ShowMsg('Un raccourci nomm'#130' ' + Nw + ' existe d'#130'j'#133'.', 'Renommer', MB_OK Or MB_WARNING);
      Exit;
    End;
    DelShadow(Cont, Old);
    MakeShadow(Cont, Nw, Tg);
  End
  Else
  Begin
    Src := NoSlash(It(K)^.Path);
    Dst := DirOf(Src) + Nw;
    If FileExists(Dst) And (UpStr(Dst) <> UpStr(Src)) Then
    Begin
      ShowMsg('Un objet nomm'#130' ' + Nw + ' existe d'#130'j'#133' dans ' + DirOf(Src) + '.', 'Renommer', MB_OK Or MB_WARNING);
      Exit;
    End;
    R := DosMove(Z(Src), Z2(Dst));
    If R <> 0 Then
    Begin
      ShowMsg('Impossible de renommer ' + Old + ' (erreur ' + IStr(R) + ').', 'Renommer', MB_OK Or MB_ERROR);
      Exit;
    End;
  End;
  { la position de l'icone sur le bureau suit le nom }
  If Pos0 <> '' Then
  Begin
    PrfSet('PMSHELL', 'POS ' + It(K)^.Name, '');
    PrfSet('PMSHELL', 'POS ' + Nw, Pos0);
  End;
  RefreshAll;
End;

{ Proprietes : boite de l'Explorateur OS2-Zero (EXPLORER /FPROPS) pour
  les fichiers et dossiers (dates, taille, attributs modifiables) }
Procedure PropsSel(V, K : LongInt);
Var I : LongInt; A : String; AllFile : Boolean;
Begin
  If K < 0 Then
  Begin
    If (Vw(V)^.Kind = VK_DIR) And (ExplorerPath <> '') Then
    Begin
      If Length(Vw(V)^.Path) <= 3 Then RunPm(ExplorerPath, '/PROPS:' + UpCase(Vw(V)^.Path[1]) + ':')
      Else RunPm(ExplorerPath, '/FPROPS ' + QArg(NoSlash(Vw(V)^.Path)));
    End;
    Exit;
  End;
  GatherSel(V, K);
  { objet programme : carnet Parametres (Programme, Session, General) }
  If (SelN = 1) And PgIsObj(K) Then
  Begin
    PgProps(K);
    Exit;
  End;
  AllFile := ExplorerPath <> '';
  For I := 0 To SelN - 1 Do
    If Not IsFileItem(SelK[I]) Or (It(SelK[I])^.Shadow <> 0) Or (Length(NoSlash(It(SelK[I])^.Path)) <= 3) Then
      AllFile := False;
  If Not AllFile Then
  Begin
    Props(K);
    Exit;
  End;
  A := '/FPROPS';
  For I := 0 To SelN - 1 Do
    If Length(A) + Length(It(SelK[I])^.Path) + 4 < 250 Then A := A + ' ' + QArg(NoSlash(It(SelK[I])^.Path));
  RunPm(ExplorerPath, A);
End;

Procedure ParentFolder(V : LongInt);
Var P : String; K : LongInt;
Begin
  If Vw(V)^.Kind <> VK_DIR Then Exit;
  P := Vw(V)^.Path;
  If Length(P) <= 3 Then
  Begin
    OpenFolder(VK_DRIVES, '', 'Lecteurs');
    Exit;
  End;
  K := Length(P) - 1;
  While (K > 0) And (P[K] <> '\') Do Dec(K);
  P := Copy(P, 1, K);
  OpenFolder(VK_DIR, P, P);
End;

Procedure Refresh(V : LongInt);
Begin
  If Vw(V)^.Kind = VK_DESK Then Layout(V) Else Populate(V);
  Dummy := WinInvalidateRect(Vw(V)^.Client, 0, 1);
End;

Procedure Arrange(V : LongInt);
Var K : LongInt; B : Array[0..3] Of Byte;
Begin
  B[0] := 0;
  For K := 0 To ItemCap - 1 Do
    If (It(K)^.Use <> 0) And (It(K)^.View = V) Then
      Dummy := PrfWriteProfileString(-1, Z('PMSHELL'), Z2('POS ' + It(K)^.Name), 0);
  Refresh(V);
End;

Procedure Command(V, Cmd : LongInt);
Var K, J : LongInt; D : String;
Begin
  K := MenuItem;
  If (K >= 0) And ((It(K)^.Use = 0) Or (It(K)^.View <> V)) Then K := -1;
  Case Cmd Of
    CM_BANSTAT : RunPm(GameStatPath, '');
    CM_BANIMP : RunPm(GameStatPath, '/IMPORT');
    CM_BANEXP :
      If FnBanExport <> 0 Then
      Begin
        D := DeskDir + 'STATJEUX.TXT';
        If DllCall(FnBanExport, Z(D), 0, 0, 0) = 0 Then
        Begin
          RefreshDir(DeskDir);
          ShowMsg('Statistiques export'#130'es dans ' + D + '.', 'Jeux', MB_OK Or MB_INFORMATION);
        End
        Else ShowMsg('Impossible d'''#130'crire ' + D + '.', 'Jeux', MB_OK Or MB_ERROR);
      End;
    CM_OPEN :
      Begin
        GatherSel(V, K);
        For J := 0 To MinI(SelN, 16) - 1 Do OpenItem(SelK[J]);
      End;
    CM_PROPS : PropsSel(V, K);
    CM_DELETE : DeleteSel(V, K);
    CM_CUT, CM_COPY :
      Begin
        GatherSel(V, K);
        If SelN = 0 Then Exit;
        If Cmd = CM_CUT Then
        Begin
          For J := 0 To SelN - 1 Do
            If Not Deletable(SelK[J]) Then
            Begin
              WinAlarm(HWND_DESKTOP, 0);
              Exit;
            End;
          ClipPut(2);
        End
        Else ClipPut(1);
      End;
    CM_PASTE, CM_PASTESH :
      Begin
        D := PasteDir(V, K);
        If D <> '' Then DoPaste(D, Cmd = CM_PASTESH) Else WinAlarm(HWND_DESKTOP, 0);
      End;
    CM_SORTNONE, CM_SORTALPHA, CM_SORTCAT :
      Begin
        If Cmd = CM_SORTALPHA Then PrfSet('PMSHELL', SortName(V), '1')
        Else If Cmd = CM_SORTCAT Then PrfSet('PMSHELL', SortName(V), '2')
        Else PrfSet('PMSHELL', SortName(V), '');
        { bureau : les positions gardees sont oubliees (Reorganiser) }
        If Vw(V)^.Kind = VK_DESK Then
          For J := 0 To ItemCap - 1 Do
            If (It(J)^.Use <> 0) And (It(J)^.View = V) Then
              Dummy := PrfWriteProfileString(-1, Z('PMSHELL'), Z2('POS ' + It(J)^.Name), 0);
        Populate(V);
        Vw(V)^.Top := 0;
        UpdScroll(V);
        Dummy := WinInvalidateRect(Vw(V)^.Client, 0, 1);
      End;
    CM_SELALL : SelectAll(V);
    CM_SELINV : SelectInvert(V);
    CM_RENAME : RenameItem(K);
    CM_EDIT : If K >= 0 Then RunPm('C:\NOTEPAD.EXE', QArg(It(K)^.Path));
    CM_CHKDISK : If DriveOfItem(K) <> ' ' Then RunPm('C:\SCANDISK.EXE', DriveOfItem(K) + ':');
    CM_FMTDISK : If DriveOfItem(K) <> ' ' Then RunPm('C:\FORMATER.EXE', DriveOfItem(K) + ':');
    CM_COPYDISK : If DriveOfItem(K) <> ' ' Then RunPm('C:\COPYDISK.EXE', DriveOfItem(K) + ':');
    CM_EXPLHERE :
      If (K >= 0) And (It(K)^.Path <> '') Then RunPm(ExplorerPath, QArg(NoSlash(It(K)^.Path)))
      Else If Vw(V)^.Kind = VK_DIR Then RunPm(ExplorerPath, QArg(NoSlash(Vw(V)^.Path)));
    CM_CMDITEM : If K >= 0 Then RunProgram(Comspec, '', It(K)^.Path, False);
    CM_REFRESH : Refresh(V);
    CM_ARRANGE : Arrange(V);
    CM_WINLIST : OpenWinList;
    CM_INFO : SysInfo;
    CM_HELP : Help;
    CM_SETTINGS : OpenNotebook(0);
    CM_SHUTDOWN : Shutdown;
    CM_TASKMGR : If TaskMgrPath <> '' Then RunPm(TaskMgrPath, '');
    CM_BROWSER : If BrowserPath <> '' Then RunPm(BrowserPath, '');
    CM_EXPLORER : If ExplorerPath <> '' Then RunPm(ExplorerPath, '');
    CM_CLOSE : CloseView(V);
    CM_PARENT : ParentFolder(V);
    CM_CMDHERE : RunProgram(Comspec, '', Vw(V)^.Path, False);
    CM_SHADOW :
      If K >= 0 Then
      Begin
        MakeShadow('BUREAU', It(K)^.Name, TargetOf(K));
        RefreshDir(DeskDir);
      End;
    CM_CREATE :
      If K >= 0 Then
      Begin
        If CreateFromTemplate(It(K)^.Obj, DeskDir) Then RefreshDir(DeskDir);
      End;
    CM_NEWDIR, CM_NEWTXT, CM_NEWHTML, CM_NEWBMP, CM_NEWCMD :
      If Vw(V)^.Kind = VK_DESK Then
      Begin
        If CreateNew(Cmd, DeskDir) Then RefreshDir(DeskDir);
      End
      Else If Vw(V)^.Kind = VK_DIR Then
      Begin
        If CreateNew(Cmd, Vw(V)^.Path) Then Refresh(V);
      End;
  End;
End;

{ objet suivant dans une direction (dx, dy : -1, 0, 1) }
Procedure MoveSel(V, Dx, Dy : LongInt);
Var K, B, Best, Cx, Cy, X, Y, D : LongInt;
Begin
  If (Vw(V)^.Sel < 0) Or (It(Vw(V)^.Sel)^.Use = 0) Then
  Begin
    B := -1;
    For K := ItemCap - 1 DownTo 0 Do
      If (It(K)^.Use <> 0) And (It(K)^.View = V) Then B := K;
    If B >= 0 Then SelectItem(V, B);
    Exit;
  End;
  Cx := It(Vw(V)^.Sel)^.X; Cy := It(Vw(V)^.Sel)^.Top;
  B := -1; Best := $7FFFFFFF;
  For K := 0 To ItemCap - 1 Do
    If (It(K)^.Use <> 0) And (It(K)^.View = V) And (K <> Vw(V)^.Sel) Then
    Begin
      X := It(K)^.X - Cx; Y := It(K)^.Top - Cy;
      If ((Dx > 0) And (X > 8)) Or ((Dx < 0) And (X < -8)) Or ((Dy > 0) And (Y > 8)) Or ((Dy < 0) And (Y < -8)) Then
      Begin
        If Dx <> 0 Then D := AbsI(X) + 3 * AbsI(Y) Else D := AbsI(Y) + 3 * AbsI(X);
        If D < Best Then
        Begin
          Best := D; B := K;
        End;
      End;
    End;
  If B >= 0 Then
  Begin
    SelectItem(V, B);
    ShowItem(B);
  End;
End;

Procedure SelEdge(V : LongInt; Last : Boolean);
Var K, B : LongInt;
Begin
  B := -1;
  For K := 0 To ItemCap - 1 Do
    If (It(K)^.Use <> 0) And (It(K)^.View = V) Then
      If Last Or (B < 0) Then B := K;
  If B >= 0 Then
  Begin
    SelectItem(V, B);
    ShowItem(B);
  End;
End;

Procedure SelLetter(V, Ch : LongInt);
Var K, Start, B, J : LongInt;
Begin
  Start := Vw(V)^.Sel;
  B := -1;
  For J := 1 To ItemCap Do
  Begin
    K := (Start + J + ItemCap) Mod ItemCap;
    If (B < 0) And (It(K)^.Use <> 0) And (It(K)^.View = V) And (Length(It(K)^.Name) > 0) Then
      If UpCase(It(K)^.Name[1]) = UpCase(Chr(Ch)) Then B := K;
  End;
  If B >= 0 Then
  Begin
    SelectItem(V, B);
    ShowItem(B);
  End;
End;

{ ==================================================================== }
{ Procedures des fenetres (convention Pascal)                           }
{ ==================================================================== }

Function ViewKey(V, Mp1, Mp2 : LongInt) : Boolean;
Var Fs, Vk, Ch, X1, Y1, X2, Y2, T0 : LongInt; Done : Boolean;
Begin
  ViewKey := True;
  Done := True;
  Fs := Lo16(Mp1); Vk := Hi16(Mp2); Ch := Lo16(Mp2);
  If (Fs And KC_KEYUP) <> 0 Then Exit;
  If (Fs And KC_VIRTUALKEY) <> 0 Then
  Begin
    If (Vk = VK_ESC) And ((Fs And KC_CTRL) <> 0) Then
    Begin
      OpenWinList;
      Exit;
    End;
    If (Vk = VK_F10) And ((Fs And KC_SHIFT) <> 0) Then
    Begin
      If (Vw(V)^.Sel >= 0) And (It(Vw(V)^.Sel)^.Use <> 0) Then
      Begin
        CellRect(Vw(V)^.Sel, X1, Y1, X2, Y2);
        ContextMenu(V, Vw(V)^.Sel, X1 + 40, Y1 + 20);
      End
      Else ContextMenu(V, -1, 40, ClientH(V) - 40);
      Exit;
    End;
    Case Vk Of
      VK_LEFT : MoveSel(V, -1, 0);
      VK_RIGHT : MoveSel(V, 1, 0);
      VK_UP : MoveSel(V, 0, -1);
      VK_DOWN : MoveSel(V, 0, 1);
      VK_HOME : SelEdge(V, False);
      VK_END : SelEdge(V, True);
      VK_ENTER, VK_NEWLINE : OpenItem(Vw(V)^.Sel);
      VK_F1 : Help;
      VK_F5 : Refresh(V);
      VK_DELETE : DeleteSel(V, Vw(V)^.Sel);
      VK_F2 : RenameItem(Vw(V)^.Sel);
      VK_BACKSPACE : ParentFolder(V);
      VK_PAGEUP :
        If Vw(V)^.Kind <> VK_DESK Then
        Begin
          T0 := Vw(V)^.Top;
          Vw(V)^.Top := Vw(V)^.Top - ClientH(V);
          UpdScroll(V);
          ScrollView(V, T0);
        End;
      VK_PAGEDOWN :
        If Vw(V)^.Kind <> VK_DESK Then
        Begin
          T0 := Vw(V)^.Top;
          Vw(V)^.Top := Vw(V)^.Top + ClientH(V);
          UpdScroll(V);
          ScrollView(V, T0);
        End;
    Else
      Done := False;
    End;
    If Done Then Exit;
  End;
  { Ctrl+A, Ctrl+X, Ctrl+C, Ctrl+V }
  If ((Fs And KC_CTRL) <> 0) And ((Fs And KC_ALT) = 0) And (Ch > 0) And (Ch < 256) Then
  Begin
    MenuItem := Vw(V)^.Sel;
    If (MenuItem >= 0) And (It(MenuItem)^.Use = 0) Then MenuItem := -1;
    If (Ch = 1) Or (UpCase(Chr(Ch)) = 'A') Then SelectAll(V)
    Else If (Ch = 24) Or (UpCase(Chr(Ch)) = 'X') Then Command(V, CM_CUT)
    Else If (Ch = 3) Or (UpCase(Chr(Ch)) = 'C') Then Command(V, CM_COPY)
    Else If (Ch = 22) Or (UpCase(Chr(Ch)) = 'V') Then
    Begin
      MenuItem := -1;
      If PasteView(V) Then Command(V, CM_PASTE) Else WinAlarm(HWND_DESKTOP, 0);
    End
    Else ViewKey := False;
    Exit;
  End;
  If ((Fs And KC_CHAR) <> 0) And (Ch > 32) And (Ch < 127) And ((Fs And (KC_CTRL Or KC_ALT)) = 0) Then
  Begin
    SelLetter(V, Ch);
    Exit;
  End;
  ViewKey := False;
End;

{ demande d'un autre programme (LaunchPad) : OS2.INI, PMSHELL, REQn }
Procedure DoRequest(N : LongInt);
Var S, Verb, Arg : String; P : LongInt;
Begin
  S := PrfStr('PMSHELL', 'REQ' + IStr(N));
  PrfSet('PMSHELL', 'REQ' + IStr(N), '');
  If S = '' Then Exit;
  P := Pos(' ', S);
  If P > 0 Then
  Begin
    Verb := UpStr(Copy(S, 1, P - 1)); Arg := Copy(S, P + 1, 255);
  End
  Else
  Begin
    Verb := UpStr(S); Arg := '';
  End;
  If Verb = 'OPEN' Then
  Begin
    If (Arg <> '') And (Arg[Length(Arg)] <> '\') Then Arg := Arg + '\';
    OpenFolder(VK_DIR, Arg, Arg);
  End
  Else If Verb = 'DRIVES' Then OpenFolder(VK_DRIVES, '', 'Lecteurs')
  Else If Verb = 'SYS' Then OpenFolder(VK_SYS, '', 'Syst'#138'me OS2-Zero')
  Else If Verb = 'TEMPL' Then OpenFolder(VK_TEMPL, '', 'Mod'#138'les')
  Else If Verb = 'CMD' Then RunProgram(Comspec, '', Arg, False)
  Else If Verb = 'RUN' Then RunProgram(Arg, '', DirOf(Arg), True)
  Else If Verb = 'BATCH' Then RunProgram(Comspec, '/C ' + Arg, DirOf(Arg), True)
  Else If Verb = 'VIEW' Then OpenViewer(Arg)
  Else If Verb = 'WINLIST' Then OpenWinList
  Else If Verb = 'HELP' Then Help
  Else If Verb = 'INFO' Then SysInfo
  Else If Verb = 'SHUTDOWN' Then Shutdown
  Else If Verb = 'SETTINGS' Then OpenNotebook(0);
End;

{ ==================================================================== }
{ Parametres du systeme : carnet "Systeme - Parametres"                 }
{ ==================================================================== }
{ Onglets : Ecran (resolution : modes VGA et VESA de VIOCALLS),
  Confirmations, Titre, Fenetre, Entree (souris), Logo, General
  (couleur du bureau). Les valeurs sont gardees dans OS2.INI
  (application PMSHELL ; resolution : PM_Display, RESOLUTION). }

Const
  NbTabName : Array[0..NbTabs - 1] Of String[16] = (#144'cran', 'Confirmations', 'Titre', 'Fen'#136'tre', 'Entr'#130'e', 'Logo',
                                                     'G'#130'n'#130'ral', 'Langue');
  { langue des programmes et du bureau : SET LANGUAGE= de CONFIG.SYS
    (convention de MSDOS-0, Pasdows95...) ; aussi reconnus : ES, DE, SQ,
    PRT, SWE, DNK, JPN, JA, ZH, CHN, ZHO, KO, KOR, RUS, ARA, ROU, RUM ;
    japonais, chinois, coreen, russe, arabe et roumain : CODEPAGE=850,932
    (1381, 949, 866, 864, 852) dans CONFIG.SYS }
  NLang = 15;
  LangCodes : Array[0..NLang - 1] Of String[3] = ('FR', 'EN', 'GR', 'SP', 'IT', 'ALB', 'PT', 'SE', 'DK', 'JP', 'CN',
                                                  'KR', 'RU', 'AR', 'RO');
  LangNames : Array[0..NLang - 1] Of String[24] = ('Francais (FR)', 'English (EN)', 'Deutsch (GR)', 'Espanol (SP)',
                                                   'Italiano (IT)', 'Shqip (ALB)', 'Portugues (PT)', 'Svenska (SE)',
                                                   'Dansk (DK)', 'Nihongo (JP)', 'Zhongwen (CN)',
                                                   'Hangugeo (KR)', 'Russkiy (RU)', 'Arabiya (AR)',
                                                   'Romana (RO)');
  ClrName : Array[0..15] Of String[16] = ('Cyan fonc'#130, 'Bleu fonc'#130, 'Vert fonc'#130, 'Rouge fonc'#130, 'Magenta fonc'#130,
                                          'Brun', 'Gris clair', 'Gris fonc'#130, 'Bleu', 'Vert', 'Cyan', 'Rouge', 'Magenta',
                                          'Jaune', 'Blanc', 'Noir');
  ClrRgbTab : Array[0..15] Of LongInt = ($008080, $000080, $008000, $800000, $800080, $808000, $C0C0C0, $808080,
                                         $0000FF, $00FF00, $00FFFF, $FF0000, $FF00FF, $FFFF00, $FFFFFF, $000000);
  DblTab : Array[0..4] Of LongInt = (200, 300, 500, 700, 1000);
  { carnet Souris : double clic (lent -> rapide), echelle de MOUCALLS
    (mickeys par 8 pels : petit = rapide) }
  DblSlide : Array[0..8] Of LongInt = (1000, 850, 700, 600, 500, 420, 350, 280, 200);
  SpeedCs : Array[0..8] Of LongInt = (16, 12, 10, 8, 6, 5, 4, 3, 2);
  CtyTabName : Array[0..4] Of String[16] = ('Pays', 'Heure', 'Date', 'Nombres', 'G'#130'n'#130'ral');
  { pays proposes (code de pays d'OS/2) }
  NCty = 20;
  CtyCodes : Array[0..NCty - 1] Of LongInt = (1, 2, 3, 31, 32, 33, 34, 39, 41, 44, 45, 46, 47, 49, 55, 61, 81, 351,
                                              355, 358);
  CtyNames : Array[0..NCty - 1] Of String[20] = (#144'tats-Unis', 'Canada', 'Am'#130'rique latine', 'Pays-Bas', 'Belgique',
                                                 'France', 'Espagne', 'Italie', 'Suisse', 'Royaume-Uni', 'Danemark',
                                                 'Su'#138'de', 'Norv'#138'ge', 'Allemagne', 'Br'#130'sil', 'Australie', 'Japon',
                                                 'Portugal', 'Albanie', 'Finlande');
  { drapeaux des pays (16 x 11 points, une ligne par chaine) : K noir,
    W blanc, R rouge (fonce, plus fidele que le rouge clair de VGA), B bleu, b bleu fonce, Y jaune, G vert, g vert fonce,
    - transparent (Amerique latine : un globe) }
  FlagPix : Array[0..NCty * 11 - 1] Of String[16] = (
    { US } 'bbbbbbbRRRRRRRRR', 'bWbWbWbWWWWWWWWW', 'bbWbWbbRRRRRRRRR', 'bWbWbWbWWWWWWWWW', 'bbWbWbbRRRRRRRRR', 'bbbbbbbWWWWWWWWW', 'RRRRRRRRRRRRRRRR', 'WWWWWWWWWWWWWWWW', 'RRRRRRRRRRRRRRRR', 'WWWWWWWWWWWWWWWW', 'RRRRRRRRRRRRRRRR',
    { CA } 'RRRRWWWWWWWWRRRR', 'RRRRWWWRRWWWRRRR', 'RRRRWRWRRWRWRRRR', 'RRRRWRRRRRRWRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRWRRRRRRWRRRR', 'RRRRWWRRRRWWRRRR', 'RRRRWRRRRRRWRRRR', 'RRRRWWWRRWWWRRRR', 'RRRRWWWRRWWWRRRR', 'RRRRWWWWWWWWRRRR',
    { LA } '-----BBBBBB-----', '---BBBGGBBBBB---', '--BBBGGGGBBBBB--', '-BBBBBGGGBBBBBB-', '-BBBBBBGBBBBBBB-', '-BBBBBBBGGGBBBB-', '-BBBBBBBGGGGBBB-', '-BBBBBBBBGGGBBB-', '--BBBBBBBGGBBB--', '---BBBBBBGBBB---', '-----BBBBBB-----',
    { NL } 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'bbbbbbbbbbbbbbbb', 'bbbbbbbbbbbbbbbb', 'bbbbbbbbbbbbbbbb', 'bbbbbbbbbbbbbbbb',
    { BE } 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR', 'KKKKKYYYYYYRRRRR',
    { FR } 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR', 'bbbbbWWWWWWRRRRR',
    { ES } 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { IT } 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR', 'gggggWWWWWWRRRRR',
    { CH } 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRWWWWRRRRRR', 'RRRRRRWWWWRRRRRR', 'RRRWWWWWWWWWWRRR', 'RRRWWWWWWWWWWRRR', 'RRRWWWWWWWWWWRRR', 'RRRRRRWWWWRRRRRR', 'RRRRRRWWWWRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR',
    { UK } 'WWbbbbWRRWbbbbWW', 'bWWbbbWRRWbbbWWb', 'bbWWbbWRRWbbWWbb', 'bbbWWbWRRWbWWbbb', 'WWWWWWWRRWWWWWWW', 'RRRRRRRRRRRRRRRR', 'WWWWWWWRRWWWWWWW', 'bbbWWbWRRWbWWbbb', 'bbWWbbWRRWbbWWbb', 'bWWbbbWRRWbbbWWb', 'WWbbbbWRRWbbbbWW',
    { DK } 'RRRRWWWRRRRRRRRR', 'RRRRWWWRRRRRRRRR', 'RRRRWWWRRRRRRRRR', 'RRRRWWWRRRRRRRRR', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'RRRRWWWRRRRRRRRR', 'RRRRWWWRRRRRRRRR', 'RRRRWWWRRRRRRRRR', 'RRRRWWWRRRRRRRRR',
    { SE } 'BBBBYYYBBBBBBBBB', 'BBBBYYYBBBBBBBBB', 'BBBBYYYBBBBBBBBB', 'BBBBYYYBBBBBBBBB', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'BBBBYYYBBBBBBBBB', 'BBBBYYYBBBBBBBBB', 'BBBBYYYBBBBBBBBB', 'BBBBYYYBBBBBBBBB',
    { NO } 'RRRWBBBWRRRRRRRR', 'RRRWBBBWRRRRRRRR', 'RRRWBBBWRRRRRRRR', 'WWWWBBBWWWWWWWWW', 'BBBBBBBBBBBBBBBB', 'BBBBBBBBBBBBBBBB', 'BBBBBBBBBBBBBBBB', 'WWWWBBBWWWWWWWWW', 'RRRWBBBWRRRRRRRR', 'RRRWBBBWRRRRRRRR', 'RRRWBBBWRRRRRRRR',
    { DE } 'KKKKKKKKKKKKKKKK', 'KKKKKKKKKKKKKKKK', 'KKKKKKKKKKKKKKKK', 'KKKKKKKKKKKKKKKK', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'RRRRRRRRRRRRRRRR', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY', 'YYYYYYYYYYYYYYYY',
    { BR } 'gggggggggggggggg', 'gggggggYYggggggg', 'gggggYYYYYYggggg', 'gggYYYbbbbYYYggg', 'gYYYYbbbbbbYYYYg', 'YYYYYWWWbbbYYYYY', 'gYYYYbbbbbbYYYYg', 'gggYYYbbbbYYYggg', 'gggggYYYYYYggggg', 'gggggggYYggggggg', 'gggggggggggggggg',
    { AU } 'WWbWRWbWbbbbbbbb', 'bWWWRWWbbbbbWbbb', 'RRRRRRRRbbbbbbbb', 'bWWWRWWbbbbbbbbb', 'WWbWRWbWbbbbbbWb', 'bbbbbbbbbbWbbbbb', 'bbbbbbbbbbbbbbbb', 'bbbWbbbbbbbbbWbb', 'bbWWWbbbbbbbbbbb', 'bbbWbbbbbbbbWbbb', 'bbbbbbbbbbbbbbbb',
    { JP } 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWRRRRWWWWWW', 'WWWWWRRRRRRWWWWW', 'WWWWRRRRRRRRWWWW', 'WWWWRRRRRRRRWWWW', 'WWWWRRRRRRRRWWWW', 'WWWWWRRRRRRWWWWW', 'WWWWWWRRRRWWWWWW', 'WWWWWWWWWWWWWWWW', 'WWWWWWWWWWWWWWWW',
    { PT } 'ggggggRRRRRRRRRR', 'ggggggRRRRRRRRRR', 'ggggggRRRRRRRRRR', 'ggggYYYYYRRRRRRR', 'ggggYWWWYRRRRRRR', 'ggggYWBWYRRRRRRR', 'ggggYWWWYRRRRRRR', 'ggggYYYYYRRRRRRR', 'ggggggRRRRRRRRRR', 'ggggggRRRRRRRRRR', 'ggggggRRRRRRRRRR',
    { AL } 'RRRRRRRRRRRRRRRR', 'RRRRRKRRRRKRRRRR', 'RRRRKKRRRRKKRRRR', 'RKRRRKKKKKKRRRKR', 'RKKRKKKKKKKKRKKR', 'RRKKKKKKKKKKKKRR', 'RRRKKKKKKKKKKRRR', 'RRRRRKKKKKKRRRRR', 'RRRRRRKKKKRRRRRR', 'RRRRRKKRRKKRRRRR', 'RRRRRRRRRRRRRRRR',
    { FI } 'WWWWBBBWWWWWWWWW', 'WWWWBBBWWWWWWWWW', 'WWWWBBBWWWWWWWWW', 'WWWWBBBWWWWWWWWW', 'BBBBBBBBBBBBBBBB', 'BBBBBBBBBBBBBBBB', 'BBBBBBBBBBBBBBBB', 'WWWWBBBWWWWWWWWW', 'WWWWBBBWWWWWWWWW', 'WWWWBBBWWWWWWWWW', 'WWWWBBBWWWWWWWWW');
  MouTabName : Array[0..5] Of String[16] = ('Minutage', 'Configuration', 'Affectations', 'Pointeurs', 'Com'#138'te',
                                            'G'#130'n'#130'ral');
  { fleche du pointeur (apercu) }
  PvB : Array[0..15] Of LongInt = ($8000, $C000, $A000, $9000, $8800, $8400, $8200, $8100,
                                   $8080, $83C0, $9200, $A900, $C900, $8480, $0480, $0300);
  PvW : Array[0..15] Of LongInt = ($0000, $0000, $4000, $6000, $7000, $7800, $7C00, $7E00,
                                   $7F00, $7C00, $6C00, $4600, $0600, $0300, $0300, $0000);

Function PrfNum(Key : String; Df : LongInt) : LongInt;
Var V, C : LongInt; S : String;
Begin
  S := PrfStr('PMSHELL', Key);
  Val(S, V, C);
  If (S = '') Or (C <> 0) Then V := Df;
  PrfNum := V;
End;

{ souris : echelle et acceleration de MOUCALLS (vitesse de deplacement) }
Procedure ApplyMouse;
Var Sc : Array[0..3] Of Byte; Th : Array[0..9] Of Byte; Cs : LongInt;
Begin
  If MouH = 0 Then Dummy := MouOpen(0, LongInt(@MouH));
  If MouH = 0 Then Exit;
  If (CfgSpeed < 0) Or (CfgSpeed > 8) Then CfgSpeed := 3;
  Cs := SpeedCs[CfgSpeed];
  WrW(LongInt(@Sc), Cs * 2); WrW(LongInt(@Sc) + 2, Cs);
  Dummy := MouSetScaleFact(LongInt(@Sc), MouH);
  WrW(LongInt(@Th), 10); WrW(LongInt(@Th) + 2, 4); WrW(LongInt(@Th) + 4, 1); WrW(LongInt(@Th) + 6, 12);
  If CfgSpeed >= 6 Then WrW(LongInt(@Th) + 8, 2) Else WrW(LongInt(@Th) + 8, 1);
  Dummy := MouSetThreshold(LongInt(@Th), MouH);
End;

{ pointeur : taille, couleurs, comete (PMWIN, WINSETPOINTERSTYLE) }
Procedure ApplyPointer;
Var L : LongInt;
Begin
  If CfgComet <> 0 Then L := MaxI(1, MinI(6, CfgCometLen)) Else L := 0;
  Dummy := WinSetPointerStyle(1 + CfgPtrBig, CfgPtrInv, L);
End;

Procedure ApplySettings;
Begin
  If (CfgClr < 0) Or (CfgClr > 15) Then CfgClr := 0;
  DeskColor := ClrRgbTab[CfgClr];
  Dummy := WinSetSysValue(HWND_DESKTOP, SV_DBLCLKTIME, CfgDbl);
  Dummy := WinSetSysValue(HWND_DESKTOP, SV_SWAPBUTTON, CfgSwap);
  ApplyMouse;
  ApplyPointer;
End;

Procedure LoadSettings;
Begin
  CfgConf[0] := PrfNum('CONF_DOSSIER', 1); CfgConf[1] := PrfNum('CONF_OBJET', 1); CfgConf[2] := PrfNum('CONF_ARRET', 1);
  CfgTitle := PrfNum('TITRE', 0); CfgWin := PrfNum('FENETRE', 0); CfgLogo := PrfNum('LOGO', 0);
  CfgDbl := PrfNum('DOUBLECLIC', 500); CfgSwap := PrfNum('GAUCHER', 0); CfgClr := PrfNum('COULEUR', 0);
  CfgSpeed := PrfNum('VITESSE', 3); CfgMapList := PrfNum('MAP_LISTE', 0); CfgMapMenu := PrfNum('MAP_MENU', 0);
  CfgMapDrag := PrfNum('MAP_GLISSER', 0); CfgPtrBig := PrfNum('PTR_GRAND', 0); CfgPtrInv := PrfNum('PTR_INVERSE', 0);
  CfgComet := PrfNum('COMETE', 0); CfgCometLen := PrfNum('COMETE_LONG', 4);
  MouseTitle := PrfStr('PMSHELL', 'TITRE_SOURIS');
  If MouseTitle = '' Then MouseTitle := 'Souris';
  ApplySettings;
End;

Procedure SaveSettings;
Begin
  PrfSet('PMSHELL', 'CONF_DOSSIER', IStr(CfgConf[0])); PrfSet('PMSHELL', 'CONF_OBJET', IStr(CfgConf[1]));
  PrfSet('PMSHELL', 'CONF_ARRET', IStr(CfgConf[2])); PrfSet('PMSHELL', 'TITRE', IStr(CfgTitle));
  PrfSet('PMSHELL', 'FENETRE', IStr(CfgWin)); PrfSet('PMSHELL', 'LOGO', IStr(CfgLogo));
  PrfSet('PMSHELL', 'DOUBLECLIC', IStr(CfgDbl)); PrfSet('PMSHELL', 'GAUCHER', IStr(CfgSwap));
  PrfSet('PMSHELL', 'COULEUR', IStr(CfgClr));
  PrfSet('PMSHELL', 'VITESSE', IStr(CfgSpeed)); PrfSet('PMSHELL', 'MAP_LISTE', IStr(CfgMapList));
  PrfSet('PMSHELL', 'MAP_MENU', IStr(CfgMapMenu)); PrfSet('PMSHELL', 'MAP_GLISSER', IStr(CfgMapDrag));
  PrfSet('PMSHELL', 'PTR_GRAND', IStr(CfgPtrBig)); PrfSet('PMSHELL', 'PTR_INVERSE', IStr(CfgPtrInv));
  PrfSet('PMSHELL', 'COMETE', IStr(CfgComet)); PrfSet('PMSHELL', 'COMETE_LONG', IStr(CfgCometLen));
  PrfSet('PMSHELL', 'TITRE_SOURIS', MouseTitle);
End;

{ nombre de couleurs d'un mode (texte du carnet) }
Function ColorsOf(B : LongInt) : String;
Begin
  Case B Of
    1 : ColorsOf := '2';
    4 : ColorsOf := '16';
    8 : ColorsOf := '256';
    15 : ColorsOf := '32 768';
    16 : ColorsOf := '65 536';
    24 : ColorsOf := '16 777 216';
  Else
    ColorsOf := '16 777 216 (32 bits)';
  End;
End;

{ modes de l'ecran (VIOQUERYMODES), tries par largeur, hauteur, couleurs }
Procedure LoadModes;
Var N, I, J, T : LongInt; M : Array[0..3] Of LongInt;
Begin
  NbModeN := 0;
  N := VioQueryModes(0, 0);
  For I := 0 To N - 1 Do
    If (NbModeN < 128) And (VioQueryModes(I, LongInt(@M)) <> 0) Then
    Begin
      NbMW[NbModeN] := M[0]; NbMH[NbModeN] := M[1]; NbMB[NbModeN] := M[2];
      Inc(NbModeN);
    End;
  If NbModeN = 0 Then
  Begin
    NbMW[0] := 640; NbMH[0] := 480; NbMB[0] := 4; NbModeN := 1;
  End;
  For I := 1 To NbModeN - 1 Do
  Begin
    J := I;
    While (J > 0) And ((NbMW[J - 1] > NbMW[J]) Or ((NbMW[J - 1] = NbMW[J]) And
          ((NbMH[J - 1] > NbMH[J]) Or ((NbMH[J - 1] = NbMH[J]) And (NbMB[J - 1] > NbMB[J]))))) Do
    Begin
      T := NbMW[J]; NbMW[J] := NbMW[J - 1]; NbMW[J - 1] := T;
      T := NbMH[J]; NbMH[J] := NbMH[J - 1]; NbMH[J - 1] := T;
      T := NbMB[J]; NbMB[J] := NbMB[J - 1]; NbMB[J - 1] := T;
      Dec(J);
    End;
  End;
End;

{ l'ecran a change de taille : bureau redimensionne, icones replacees }
Procedure ScreenResized;
Var M : Array[0..3] Of LongInt; V : LongInt;
Begin
  M[0] := 0;
  Dummy := WinQueryScreenMode(LongInt(@M));
  If M[0] <= 0 Then Exit;
  ScrW := M[0]; ScrH := M[1];
  If Desk <> 0 Then
  Begin
    Dummy := WinSetWindowPos(Desk, HWND_BOTTOM, 0, 0, ScrW, ScrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER);
    V := ViewOf(Desk);
    If V >= 0 Then Layout(V);
  End;
  Dummy := WinInvalidateRect(HWND_DESKTOP, 0, 1);
End;

{ choisir la resolution W x H x B ; elle est gardee (OS2.INI) si
  l'utilisateur la confirme, sinon l'ancienne est rendue }
Procedure ApplyResolution(W, H, B : LongInt);
Var M : Array[0..3] Of LongInt;
Begin
  M[0] := 640; M[1] := 480; M[2] := 4;
  Dummy := WinQueryScreenMode(LongInt(@M));
  If (M[0] = W) And (M[1] = H) And (M[2] = B) Then Exit;
  If WinSetScreenMode(W, H, B) = 0 Then
  Begin
    ShowMsg('La carte vid'#130'o ne peut pas afficher ' + IStr(W) + ' x ' + IStr(H) + ' x ' + ColorsOf(B) + ' couleurs.',
            #144'cran', MB_OK Or MB_ERROR);
    ScreenResized;
    Exit;
  End;
  ScreenResized;
  If WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z('Nouvelle r'#130'solution : ' + IStr(W) + ' x ' + IStr(H) + ' x ' +
                   ColorsOf(B) + ' couleurs. La conserver ?'), Z2(#144'cran'), 0,
                   MB_YESNO Or MB_QUERY Or MB_MOVEABLE) = MBID_YES Then
    PrfSet('PM_Display', 'RESOLUTION', IStr(W) + 'x' + IStr(H) + 'x' + IStr(B))
  Else
  Begin
    Dummy := WinSetScreenMode(M[0], M[1], M[2]);
    ScreenResized;
  End;
End;

{ --- controles d'une page (coordonnees depuis le haut de la page) --- }
Function NbAdd(Cls, Style, X, YTop, W, Hh, Id : LongInt; Text : String) : LongInt;
Var R : Array[0..3] Of LongInt; Hw : LongInt;
Begin
  Dummy := WinQueryWindowRect(NbClient, LongInt(@R));
  { HWND_BOTTOM : les controles restent dans l'ordre de creation (groupes
    de boutons radio, comme dans un dialogue) }
  Hw := WinCreateWindow(NbClient, Cls, Z(Text), WS_VISIBLE Or Style, 40 + X, R[3] - 18 - YTop - Hh, W, Hh, NbClient,
                        HWND_BOTTOM, Id, 0, 0);
  If NbN < 32 Then
  Begin
    NbCtl[NbN] := Hw;
    Inc(NbN);
  End;
  NbAdd := Hw;
End;

{ texte de la page (dessine par NbPaint, sur le fond de la page) }
Procedure NbText(X, YTop, W : LongInt; Text : String);
Begin
  If NbLblN < 16 Then
  Begin
    NbLblX[NbLblN] := X; NbLblY[NbLblN] := YTop; NbLblS[NbLblN] := Text;
    Inc(NbLblN);
  End;
End;

Function NbCheck(X, YTop, W, Id : LongInt; Text : String; On : Boolean; Style : LongInt) : LongInt;
Var Hw : LongInt;
Begin
  Text := Tr(Text);
  W := MinI(W, Length(Text) * 8 + 28);
  Hw := NbAdd(WC_BUTTON, Style Or WS_TABSTOP, X, YTop, W, 20, Id, Text);
  If On Then Dummy := WinSendMsg(Hw, BM_SETCHECK, 1, 0);
  NbCheck := Hw;
End;

Function NbButton(X, YTop, W, Id : LongInt; Text : String) : LongInt;
Begin
  NbButton := NbAdd(WC_BUTTON, BS_PUSHBUTTON Or WS_TABSTOP, X, YTop, W, 22, Id, Tr(Text));
End;

Function NbList(X, YTop, W, Hh, Id : LongInt) : LongInt;
Begin
  NbList := NbAdd(WC_LISTBOX, WS_TABSTOP, X, YTop, W, Hh, Id, '');
End;

Procedure NbItem(Lb : LongInt; S : String);
Var B : Array[0..259] Of Byte;
Begin
  PutZ(LongInt(@B), Tr(S));
  Dummy := WinSendMsg(Lb, LM_INSERTITEM, -1, LongInt(@B));
End;

{ langue courante (variable LANGUAGE de l'environnement) }
Function CurLang : LongInt;
Var S : String; K, R : LongInt;
Begin
  S := UpStr(GetEnvS('LANGUAGE'));
  If S = 'ES' Then S := 'SP';
  If S = 'DE' Then S := 'GR';
  If S = 'SQ' Then S := 'ALB';
  If S = 'PRT' Then S := 'PT';
  If S = 'SWE' Then S := 'SE';
  If S = 'DNK' Then S := 'DK';
  If (S = 'JPN') Or (S = 'JA') Then S := 'JP';
  If (S = 'ZH') Or (S = 'CHN') Or (S = 'ZHO') Then S := 'CN';
  If (S = 'KO') Or (S = 'KOR') Then S := 'KR';
  If S = 'RUS' Then S := 'RU';
  If S = 'ARA' Then S := 'AR';
  If (S = 'ROU') Or (S = 'RUM') Then S := 'RO';
  R := 0;
  For K := 0 To NLang - 1 Do
    If S = LangCodes[K] Then R := K;
  CurLang := R;
End;

{ nouvelle langue : environnement du systeme (programmes lances ensuite)
  et ligne SET LANGUAGE= de C:\CONFIG.SYS (ajoutee au besoin) ; le
  fichier est traite octet par octet (tampons CfgIn et CfgOut) }
{ ligne S (et CR LF) ajoutee a CfgOut en Out }
Procedure CfgLine(Var Out : LongInt; S : String);
Var J : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  J := 0;
  While (NameZ[J] <> 0) And (Out < 8180) Do
  Begin
    CfgOut[Out] := NameZ[J];
    Inc(Out); Inc(J);
  End;
  CfgOut[Out] := 13; CfgOut[Out + 1] := 10; Out := Out + 2;
End;

{ remplacer dans C:\CONFIG.SYS la ligne qui commence par Key (sans tenir
  compte de la casse) par Ln, ou l'ajouter a la fin }
Procedure SetCfgLine(Key, Ln : String);
Var H, A, Got, K, J, Out, St : LongInt; Found, Match : Boolean;
Begin
  H := 0; A := 0; Got := 0;
  If DosOpen(Z('C:\CONFIG.SYS'), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0 Then
  Begin
    Dummy := DosRead(H, LongInt(@CfgIn), 8000, LongInt(@Got));
    Dummy := DosClose(H);
  End;
  If (Got < 0) Or (Got > 8000) Then Got := 0;
  Key := UpStr(Key);
  Out := 0; Found := False; K := 0;
  While K < Got Do
  Begin
    St := K;
    Match := True;
    For J := 1 To Length(Key) Do
      If (St + J - 1 >= Got) Or (UpCase(Chr(CfgIn[St + J - 1])) <> Key[J]) Then Match := False;
    While (K < Got) And (CfgIn[K] <> 10) Do Inc(K);
    If K < Got Then Inc(K);
    If Match And Not Found Then
    Begin
      Found := True;
      CfgLine(Out, Ln);
    End
    Else
      For J := St To K - 1 Do
        If Out < 8180 Then
        Begin
          CfgOut[Out] := CfgIn[J];
          Inc(Out);
        End;
  End;
  If Not Found Then
  Begin
    If (Out > 0) And (CfgOut[Out - 1] <> 10) Then
    Begin
      CfgOut[Out] := 13; CfgOut[Out + 1] := 10; Out := Out + 2;
    End;
    CfgLine(Out, Ln);
  End;
  H := 0;
  If DosOpen(Z('C:\CONFIG.SYS'), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0 Then
  Begin
    Dummy := DosWrite(H, LongInt(@CfgOut), Out, LongInt(@Got));
    Dummy := DosClose(H);
  End;
End;

{ nom de la langue N dans la liste de l'onglet Langue : dans son
  ecriture quand la page de codes du bureau la contient (japonais,
  chinois et coreen dans une page asiatique, russe en page 866, arabe en
  page 864, ordre visuel, roumain en page 852), sinon en lettres
  latines }
Function LangLabel(N : LongInt) : String;
Begin
  LangLabel := LangNames[N];
  Case LangTr * 16 + N Of
    9 * 16 + 9 : LangLabel := #$93#$FA#$96#$7B#$8C#$EA' (JP)';
    9 * 16 + 10 : LangLabel := #$92#$86#$8D#$91#$8C#$EA' (CN)';
    9 * 16 + 11 : LangLabel := #$8A#$D8#$8D#$91#$8C#$EA' (KR)';
    10 * 16 + 9 : LangLabel := #$C8#$D5#$D3#$EF' (JP)';
    10 * 16 + 10 : LangLabel := #$D6#$D0#$CE#$C4' (CN)';
    10 * 16 + 11 : LangLabel := #$BA#$AB#$D3#$EF' (KR)';
    11 * 16 + 9 : LangLabel := #$C0#$CF#$BA#$BB#$BE#$EE' (JP)';
    11 * 16 + 10 : LangLabel := #$C1#$DF#$B1#$B9#$BE#$EE' (CN)';
    11 * 16 + 11 : LangLabel := #$C7#$D1#$B1#$B9#$BE#$EE' (KR)';
    12 * 16 + 12 : LangLabel := #$90#$E3#$E1#$E1#$AA#$A8#$A9' (RU)';
    13 * 16 + 13 : LangLabel := '(AR) '#$C9#$EA#$C8#$D1#$EC#$E4#$C7;
    14 * 16 + 14 : LangLabel := 'Rom'#$83'n'#$C7' (RO)';   { page 852 }
  End;
End;

{ le bureau passe dans la langue LangTr : titres des fenetres ouvertes,
  dossiers et bureau redessines, carnet reconstruit (message poste : la
  liste qui a change la langue est encore en train de notifier) }
Procedure LangReload;
Var K : LongInt;
Begin
  For K := 0 To ViewCap - 1 Do
    If Vw(K)^.Use <> 0 Then
    Begin
      If Vw(K)^.Frame <> 0 Then Dummy := WinSetWindowText(Vw(K)^.Frame, Z(TrTitle(Vw(K)^.Title)));
      If Vw(K)^.Client <> 0 Then Dummy := WinInvalidateRect(Vw(K)^.Client, 0, 1);
    End;
  If NbClient <> 0 Then Dummy := WinPostMsg(NbClient, WM_LANGRELOAD, 0, 0);
  { le LaunchPad suit (WM_USER + 3, mp1 : langue) }
  K := PrfInt('LAUNCHPAD', 'HWND');
  If K <> 0 Then Dummy := WinPostMsg(K, $1003, LangTr, 0);
End;

Procedure SetLanguage(N : LongInt);
Begin
  PutZ(LongInt(@NameZ2), LangCodes[N]);
  Dummy := KSetEnv(Z('LANGUAGE'), LongInt(@NameZ2));
  SetCfgLine('SET LANGUAGE=', 'SET LANGUAGE=' + LangCodes[N]);
  { page a double octet preparee pour le japonais, le chinois, le coreen ;
    page 866 (russe), 864 (arabe), 852 (roumain) }
  Case N Of
    9 : SetCfgLine('CODEPAGE=', 'CODEPAGE=850,932');
    10 : SetCfgLine('CODEPAGE=', 'CODEPAGE=850,1381');
    11 : SetCfgLine('CODEPAGE=', 'CODEPAGE=850,949');
    12 : SetCfgLine('CODEPAGE=', 'CODEPAGE=850,866');
    13 : SetCfgLine('CODEPAGE=', 'CODEPAGE=850,864');
    14 : SetCfgLine('CODEPAGE=', 'CODEPAGE=850,852');
  Else
    { retour a une langue latine : la page de la langue est retiree }
    If (Pos('932', GetEnvS('CODEPAGE')) > 0) Or (Pos('1381', GetEnvS('CODEPAGE')) > 0) Or
       (Pos('949', GetEnvS('CODEPAGE')) > 0) Or (Pos('866', GetEnvS('CODEPAGE')) > 0) Or
       (Pos('864', GetEnvS('CODEPAGE')) > 0) Or (Pos('852', GetEnvS('CODEPAGE')) > 0) Then SetCfgLine('CODEPAGE=', 'CODEPAGE=850,437');
  End;
  { le bureau change de langue aussitot }
  LangApply(N);
  LangReload;
End;

{ ==================================================================== }
{ Carnet "Pays - Parametres" (objet Pays de Configuration du systeme)   }
{ ==================================================================== }
{ Onglets : Pays (pays, mesures, separateur de liste), Heure (12 ou 24
  heures, AM et PM, separateur), Date (ordre, separateur), Nombres
  (separateurs des milliers et des decimales, decimales, zero initial,
  symbole monetaire et sa position), General (titre). Valeurs gardees
  dans OS2.INI, application PM_National (cles d'OS/2 : iCountry,
  iMeasurement, sList, iTime, s1159, s2359, sTime, iDate, sDate,
  sThousand, sDecimal, iDigits, iLzero, sCurrency, iCurrency) ; le pays
  est aussi la ligne COUNTRY= de CONFIG.SYS et la variable COUNTRY de
  l'environnement (DosQueryCtryInfo de DOSCALLS.DLL et NLS.DLL). }

Function NatKeyN(K : LongInt) : String;
Begin
  Case K Of
    0 : NatKeyN := 'iCountry';
    1 : NatKeyN := 'iMeasurement';
    2 : NatKeyN := 'iTime';
    3 : NatKeyN := 'iDate';
    4 : NatKeyN := 'iDigits';
    5 : NatKeyN := 'iLzero';
  Else
    NatKeyN := 'iCurrency';
  End;
End;

Function NatKeyS(K : LongInt) : String;
Begin
  Case K Of
    0 : NatKeyS := 'sList';
    1 : NatKeyS := 's1159';
    2 : NatKeyS := 's2359';
    3 : NatKeyS := 'sTime';
    4 : NatKeyS := 'sDate';
    5 : NatKeyS := 'sThousand';
    6 : NatKeyS := 'sDecimal';
  Else
    NatKeyS := 'sCurrency';
  End;
End;

Function CtyIndex(Code : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  For K := 0 To NCty - 1 Do
    If CtyCodes[K] = Code Then R := K;
  CtyIndex := R;
End;

{ valeurs d'un pays : COUNTRYINFO de DosQueryCtryInfo }
Procedure CountryDefaults(Code : LongInt);
Var Cc : Array[0..1] Of LongInt; Ci : Array[0..15] Of LongInt; N : LongInt;
Begin
  Cc[0] := Code; Cc[1] := 0;
  FillChar(Ci, SizeOf(Ci), 0);
  N := 0;
  If DosQueryCtryInfo(44, LongInt(@Cc), LongInt(@Ci), LongInt(@N)) <> 0 Then
  Begin
    Ci[2] := 1; PutZ(LongInt(@Ci) + 12, '$'); PutZ(LongInt(@Ci) + 17, ','); PutZ(LongInt(@Ci) + 19, '.');
    PutZ(LongInt(@Ci) + 21, '/'); PutZ(LongInt(@Ci) + 23, ':'); PutZ(LongInt(@Ci) + 32, ';');
    WrB(LongInt(@Ci) + 25, 0); WrB(LongInt(@Ci) + 26, 2); WrB(LongInt(@Ci) + 27, 1);
  End;
  NatN[0] := Code;
  If (Code = 1) Or (Code = 44) Then NatN[1] := 1 Else NatN[1] := 0;
  NatN[2] := RdB(LongInt(@Ci) + 27) And 1;
  NatN[3] := MinI(2, Ci[2]);
  NatN[4] := RdB(LongInt(@Ci) + 26);
  NatN[5] := 1;
  NatN[6] := RdB(LongInt(@Ci) + 25) And 3;
  NatS[0] := GetZ(LongInt(@Ci) + 32);
  If NatS[0] = '' Then NatS[0] := ';';
  NatS[1] := 'AM'; NatS[2] := 'PM';
  NatS[3] := GetZ(LongInt(@Ci) + 23);
  NatS[4] := GetZ(LongInt(@Ci) + 21);
  NatS[5] := GetZ(LongInt(@Ci) + 17);
  NatS[6] := GetZ(LongInt(@Ci) + 19);
  NatS[7] := GetZ(LongInt(@Ci) + 12);
End;

Procedure CountrySave;
Var K : LongInt;
Begin
  For K := 0 To 6 Do PrfSet('PM_National', NatKeyN(K), IStr(NatN[K]));
  For K := 0 To 7 Do
    If NatS[K] = '' Then PrfSet('PM_National', NatKeyS(K), ' ') Else PrfSet('PM_National', NatKeyS(K), NatS[K]);
  PrfSet('PMSHELL', 'TITRE_PAYS', CountryTitle);
End;

{ lecture d'OS2.INI (PM_National) ; sinon les valeurs du pays courant }
Procedure CountryLoad;
Var K, V, E : LongInt; S : String;
Begin
  CountryTitle := PrfStr('PMSHELL', 'TITRE_PAYS');
  If CountryTitle = '' Then CountryTitle := 'Pays';
  V := 0;
  S := GetEnvS('COUNTRY');
  If S <> '' Then Val(S, V, E);
  If CtyIndex(V) < 0 Then V := 2;
  CountryDefaults(V);
  S := PrfStr('PM_National', 'iCountry');
  If S = '' Then Exit;
  For K := 0 To 6 Do
  Begin
    S := PrfStr('PM_National', NatKeyN(K));
    Val(S, V, E);
    If (S <> '') And (E = 0) Then NatN[K] := V;
  End;
  For K := 0 To 7 Do
  Begin
    S := PrfStr('PM_National', NatKeyS(K));
    If S = ' ' Then NatS[K] := '' Else If S <> '' Then NatS[K] := S;
  End;
End;

Function Pad2(V : LongInt) : String;
Begin
  If V < 10 Then Pad2 := '0' + IStr(V) Else Pad2 := IStr(V);
End;

{ heure et date au format choisi }
Function NatTime(H, M, S : LongInt) : String;
Var T : String; H12 : LongInt;
Begin
  If NatN[2] = 1 Then T := Pad2(H) + NatS[3] + Pad2(M) + NatS[3] + Pad2(S)
  Else
  Begin
    H12 := H Mod 12;
    If H12 = 0 Then H12 := 12;
    T := IStr(H12) + NatS[3] + Pad2(M) + NatS[3] + Pad2(S);
    If H < 12 Then T := T + ' ' + NatS[1] Else T := T + ' ' + NatS[2];
  End;
  NatTime := T;
End;

Function NatDate(D, M, Y : LongInt) : String;
Begin
  Case NatN[3] Of
    0 : NatDate := Pad2(M) + NatS[4] + Pad2(D) + NatS[4] + IStr(Y);
    2 : NatDate := IStr(Y) + NatS[4] + Pad2(M) + NatS[4] + Pad2(D);
  Else
    NatDate := Pad2(D) + NatS[4] + Pad2(M) + NatS[4] + IStr(Y);
  End;
End;

{ nombre entier avec le separateur des milliers }
Function NatInt(V : LongInt) : String;
Var S, R : String; N : LongInt;
Begin
  S := IStr(V);
  R := ''; N := 0;
  While Length(S) > 0 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) And (S[Length(S)] <> '-') Then R := NatS[5] + R;
    R := S[Length(S)] + R;
    Delete(S, Length(S), 1);
    Inc(N);
  End;
  NatInt := R;
End;

{ montant (centiemes) avec decimales et symbole monetaire }
Function NatMoney(Cents : LongInt; WithCur : Boolean) : String;
Var S, F : String; K : LongInt;
Begin
  S := NatInt(Cents Div 100);
  If (S = '0') And (NatN[5] = 0) And (NatN[4] > 0) Then S := '';
  If NatN[4] > 0 Then
  Begin
    F := Pad2(Cents Mod 100);
    For K := 3 To NatN[4] Do F := F + '0';
    S := S + NatS[6] + Copy(F, 1, NatN[4]);
  End;
  If WithCur Then
    Case NatN[6] Of
      0 : S := NatS[7] + S;
      1 : S := S + NatS[7];
      2 : S := NatS[7] + ' ' + S;
    Else
      S := S + ' ' + NatS[7];
    End;
  NatMoney := S;
End;

Procedure CountryApply(Code : LongInt);
Begin
  CountryDefaults(Code);
  CountrySave;
  SetCfgLine('COUNTRY=', 'COUNTRY=' + Copy(IStr(1000 + Code), 2, 3) + ',C:\COUNTRY.SYS');
  PutZ(LongInt(@NameZ2), IStr(Code));
  Dummy := KSetEnv(Z('COUNTRY'), LongInt(@NameZ2));
End;

{ drapeau du pays C (rang de CtyCodes) : cadre gris de 18 x 13 points,
  coin bas gauche en (X, Y) ; segments horizontaux de meme couleur }
Function FlagClr(Ch : Char) : LongInt;
Begin
  Case Ch Of
    'K' : FlagClr := CLR_BLACK;
    'W' : FlagClr := CLR_WHITE;
    'R' : FlagClr := CLR_DARKRED;
    'B' : FlagClr := CLR_BLUE;
    'b' : FlagClr := CLR_DARKBLUE;
    'Y' : FlagClr := CLR_YELLOW;
    'G' : FlagClr := CLR_GREEN;
    'g' : FlagClr := CLR_DARKGREEN;
  Else
    FlagClr := -99;
  End;
End;

Procedure DrawFlag(Hps, X, Y, C : LongInt);
Var R, Col, Run, Cur, Cl, Yy : LongInt; S : String[16];
Begin
  If (C < 0) Or (C >= NCty) Then Exit;
  S := FlagPix[C * 11];
  If S[1] <> '-' Then GBox(Hps, X, Y, X + 17, Y + 12, CLR_DARKGRAY, DRO_OUTLINE);
  For R := 0 To 10 Do
  Begin
    S := FlagPix[C * 11 + R];
    Yy := Y + 11 - R;
    Cur := -99; Run := 0;
    For Col := 0 To 16 Do
    Begin
      If Col < 16 Then Cl := FlagClr(S[Col + 1]) Else Cl := -99;
      If Cl <> Cur Then
      Begin
        If Cur <> -99 Then GLn(Hps, X + 1 + Run, Yy, X + Col, Yy, Cur);
        Cur := Cl; Run := Col;
      End;
    End;
  End;
End;

Procedure NbCombo(X, YTop, W, Id : LongInt);
Begin
  Dummy := NbAdd(WC_COMBOBOX, WS_TABSTOP Or CBS_DROPDOWNLIST, X, YTop, W, 22, Id, '');
End;

Procedure NbComboItem(Id : LongInt; S : String);
Begin
  NbItem(WinWindowFromID(NbClient, Id), S);
End;

Procedure NbComboSel(Id, V : LongInt);
Begin
  Dummy := WinSendMsg(WinWindowFromID(NbClient, Id), LM_SELECTITEM, V, 1);
End;

Function NbEntryText(Id : LongInt) : String;
Var B : Array[0..63] Of Byte;
Begin
  B[0] := 0;
  Dummy := WinQueryWindowText(WinWindowFromID(NbClient, Id), 40, LongInt(@B));
  NbEntryText := GetZ(LongInt(@B));
End;

Function NbEntry(X, YTop, W, Id : LongInt; S : String) : LongInt;
Begin
  NbEntry := NbAdd(WC_ENTRYFIELD, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, YTop, W, 20, Id, S);
End;

Procedure CountryBuild;
Var K : LongInt;
Begin
  NbBusy := 1;
  Case NbTab Of
    0 :
      Begin
        NbText(0, 40, 200, 'Pays');
        { liste dessinee par le carnet (CBS_OWNERDRAW de PMWIN) : un
          drapeau devant chaque pays (WM_DRAWITEM de NotebookProc) }
        Dummy := NbAdd(WC_COMBOBOX, WS_TABSTOP Or CBS_DROPDOWNLIST Or CBS_OWNERDRAW, 0, 60, 240, 22, 500, '');
        For K := 0 To NCty - 1 Do NbComboItem(500, Tr(CtyNames[K]) + ' (' + IStr(CtyCodes[K]) + ')');
        NbComboSel(500, MaxI(0, CtyIndex(NatN[0])));
        NbText(0, 100, 200, 'Mesures');
        NbCombo(0, 120, 240, 501);
        NbComboItem(501, 'M'#130'trique'); NbComboItem(501, 'Anglo-saxonnes');
        NbComboSel(501, NatN[1]);
        NbText(0, 166, 200, 'S'#130'parateur de liste :');
        Dummy := NbEntry(184, 164, 40, 502, NatS[0]);
      End;
    1 :
      Begin
        NbText(0, 0, 330, 'Format de l''heure :');
        Dummy := NbCheck(10, 22, 160, 510, '12 heures', NatN[2] = 0, BS_AUTORADIOBUTTON Or WS_GROUP);
        Dummy := NbCheck(10, 44, 160, 511, '24 heures', NatN[2] = 1, BS_AUTORADIOBUTTON);
        NbText(0, 84, 200, 'Avant-midi (AM) :');
        Dummy := NbEntry(184, 82, 60, 512, NatS[1]);
        NbText(0, 112, 200, 'Apr'#138's-midi (PM) :');
        Dummy := NbEntry(184, 110, 60, 513, NatS[2]);
        NbText(0, 140, 200, 'S'#130'parateur :');
        Dummy := NbEntry(184, 138, 40, 514, NatS[3]);
      End;
    2 :
      Begin
        NbText(0, 0, 330, 'Ordre de la date :');
        NbCombo(0, 20, 270, 520);
        NbComboItem(520, 'Mois, jour, ann'#130'e (MM/JJ/AAAA)');
        NbComboItem(520, 'Jour, mois, ann'#130'e (JJ/MM/AAAA)');
        NbComboItem(520, 'Ann'#130'e, mois, jour (AAAA/MM/JJ)');
        NbComboSel(520, NatN[3]);
        NbText(0, 70, 200, 'S'#130'parateur :');
        Dummy := NbEntry(184, 68, 40, 521, NatS[4]);
      End;
    3 :
      Begin
        NbText(0, 2, 200, 'S'#130'parateur des milliers :');
        Dummy := NbEntry(214, 0, 40, 530, NatS[5]);
        NbText(0, 30, 200, 'S'#130'parateur d'#130'cimal :');
        Dummy := NbEntry(214, 28, 40, 531, NatS[6]);
        NbText(0, 58, 200, 'D'#130'cimales :');
        NbCombo(214, 56, 60, 532);
        For K := 0 To 3 Do NbComboItem(532, IStr(K));
        NbComboSel(532, MinI(3, NatN[4]));
        Dummy := NbCheck(0, 84, 300, 533, 'Z'#130'ro avant la virgule (0,5)', NatN[5] <> 0, BS_AUTOCHECKBOX);
        NbText(0, 114, 200, 'Symbole mon'#130'taire :');
        Dummy := NbEntry(214, 112, 60, 534, NatS[7]);
        NbText(0, 142, 200, 'Position du symbole :');
        NbCombo(214, 140, 100, 535);
        NbComboItem(535, NatS[7] + '1'); NbComboItem(535, '1' + NatS[7]);
        NbComboItem(535, NatS[7] + ' 1'); NbComboItem(535, '1 ' + NatS[7]);
        NbComboSel(535, NatN[6]);
      End;
    4 :
      Begin
        NbText(0, 0, 330, 'Titre :');
        Dummy := NbEntry(0, 22, 220, 540, CountryTitle);
        Dummy := NbButton(226, 20, 80, 541, 'Changer');
      End;
  End;
  If NbTab < 4 Then
  Begin
    Dummy := NbButton(0, 262, 80, 590, 'Annuler');
    Dummy := NbButton(86, 262, 90, 591, 'Par d'#130'faut');
    Dummy := NbButton(182, 262, 70, 592, 'Aide');
  End;
  NbBusy := 0;
End;

{ exemple de la page (dessine par NbPaint) }
Procedure CountryPaint(Hps, W, H : LongInt);
Var Dt : Array[0..15] Of Byte; Y : LongInt; S : String;
Begin
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Y := H - 18 - 230;
  Case NbTab Of
    0 : S := 'Exemple : 1' + NatS[0] + '2' + NatS[0] + '3';
    1 : S := 'Exemple : ' + NatTime(Dt[0], Dt[1], Dt[2]);
    2 : S := 'Exemple : ' + NatDate(Dt[4], Dt[5], Dt[6] Or (Dt[7] Shl 8));
    3 : S := 'Exemple : ' + NatMoney(123456789, False) + '   ' + NatMoney(1234550, True);
  Else
    S := '';
  End;
  If S <> '' Then GText(Hps, 40, Y, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure NbClear;
Var K : LongInt;
Begin
  For K := 0 To NbN - 1 Do
    If NbCtl[K] <> 0 Then Dummy := WinDestroyWindow(NbCtl[K]);
  NbN := 0;
End;

{ onglets du carnet courant }
Function TabCnt : LongInt;
Begin
  If NbKind = 1 Then TabCnt := 6 Else If NbKind = 2 Then TabCnt := 5 Else If NbKind = 3 Then TabCnt := 3
  Else TabCnt := NbTabs;
End;

Function TabName(K : LongInt) : String;
Begin
  If NbKind = 1 Then TabName := Tr(MouTabName[K]) Else If NbKind = 2 Then TabName := Tr(CtyTabName[K])
  Else If NbKind = 3 Then
  Begin
    If K = 0 Then TabName := Tr('Programme') Else If K = 1 Then TabName := Tr('Session')
    Else TabName := Tr('G'#130'n'#130'ral');
  End
  Else TabName := Tr(NbTabName[K]);
End;

{ --- carnet Souris : curseurs (sliders), cadres, zone d'essai --- }
Procedure SlAdd(Id, X, YTop, W, Cnt, Val : LongInt);
Begin
  If SlN >= 4 Then Exit;
  SlId[SlN] := Id; SlX[SlN] := X; SlY[SlN] := YTop; SlW[SlN] := W; SlCnt[SlN] := Cnt;
  SlVal[SlN] := MaxI(0, MinI(Cnt - 1, Val));
  Inc(SlN);
End;

Procedure GbAdd(X, YTop, W, Hh : LongInt; S : String);
Begin
  If GbN >= 4 Then Exit;
  GbX[GbN] := X; GbY[GbN] := YTop; GbW[GbN] := W; GbH[GbN] := Hh; GbS[GbN] := S;
  Inc(GbN);
End;

{ position (client) de la graduation V du curseur K ; Yc : axe }
Function SlPos(K, V : LongInt) : LongInt;
Begin
  SlPos := 40 + SlX[K] + 4 + (V * (SlW[K] - 8)) Div MaxI(1, SlCnt[K] - 1);
End;

Function SlAxis(K, H : LongInt) : LongInt;
Begin
  SlAxis := H - 18 - SlY[K] - 8;
End;

Procedure SlPaint(Hps, K, H : LongInt);
Var X1, X2, Yc, I, Tx : LongInt;
Begin
  X1 := 40 + SlX[K]; X2 := X1 + SlW[K]; Yc := SlAxis(K, H);
  FBox(Hps, X1, Yc - 2, X2, Yc + 2, CLR_WHITE, CLR_DARKGRAY);
  For I := 0 To SlCnt[K] - 1 Do
  Begin
    Tx := SlPos(K, I);
    GLn(Hps, Tx, Yc - 12, Tx, Yc - 8, CLR_BLACK);
  End;
  Tx := SlPos(K, SlVal[K]);
  FBox(Hps, Tx - 4, Yc - 8, Tx + 4, Yc + 8, CLR_PALEGRAY, CLR_BLACK);
  GLn(Hps, Tx - 3, Yc + 7, Tx + 3, Yc + 7, CLR_WHITE);
  GLn(Hps, Tx - 3, Yc - 7, Tx - 3, Yc + 7, CLR_WHITE);
  GLn(Hps, Tx, Yc - 4, Tx, Yc + 4, CLR_DARKGRAY);
  { fleches }
  FBox(Hps, X2 + 6, Yc - 6, X2 + 18, Yc + 6, CLR_PALEGRAY, CLR_BLACK);
  FBox(Hps, X2 + 19, Yc - 6, X2 + 31, Yc + 6, CLR_PALEGRAY, CLR_BLACK);
  For I := 0 To 3 Do
  Begin
    GLn(Hps, X2 + 10 + I, Yc - I, X2 + 10 + I, Yc + I, CLR_BLACK);
    GLn(Hps, X2 + 27 - I, Yc - I, X2 + 27 - I, Yc + I, CLR_BLACK);
  End;
End;

{ zone d'essai du double clic (coordonnees du client) }
Procedure TestRect(H : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Begin
  X1 := 40 + 240; X2 := X1 + 80; Y2 := H - 18 - 34; Y1 := Y2 - 70;
End;

{ fleche du pointeur, taille 1 ou 2, en (X, Y haut) : segments
  horizontaux de meme couleur }
Procedure PtrPreview(Hps, X, Y, K : LongInt);
Var R, C, N, Cur, Run, Col, Rr, Yy : LongInt;
Begin
  For R := 0 To 15 Do
  Begin
    Cur := -1; Run := 0;
    For C := 0 To 16 Do
    Begin
      Col := -1;
      If C < 16 Then
      Begin
        N := $8000 Shr C;
        If (PvB[R] And N) <> 0 Then
        Begin
          If CfgPtrInv = 0 Then Col := CLR_BLACK Else Col := CLR_WHITE;
        End
        Else If (PvW[R] And N) <> 0 Then
        Begin
          If CfgPtrInv = 0 Then Col := CLR_WHITE Else Col := CLR_BLACK;
        End;
      End;
      If Col <> Cur Then
      Begin
        If Cur <> -1 Then
          For Rr := 0 To K - 1 Do
          Begin
            Yy := Y - R * K - Rr - 1;
            GLn(Hps, X + Run * K, Yy, X + C * K - 1, Yy, Cur);
          End;
        Cur := Col; Run := C;
      End;
    End;
  End;
End;

{ dessins propres aux pages du carnet Souris }
Procedure MousePaint(Hps, W, H : LongInt);
Var K, X1, Y1, X2, Y2, Yt : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  For K := 0 To GbN - 1 Do
  Begin
    X1 := 40 + GbX[K]; X2 := X1 + GbW[K]; Y2 := H - 18 - GbY[K] - 8; Y1 := Y2 - GbH[K];
    GBox(Hps, X1, Y1, X2, Y2, CLR_DARKGRAY, DRO_OUTLINE);
    GBox(Hps, X1 + 1, Y1 - 1, X2 + 1, Y2 - 1, CLR_WHITE, DRO_OUTLINE);
    GText(Hps, X1 + 8, Y2 - 8, GbS[K], CLR_DARKBLUE, CLR_PALEGRAY);
  End;
  For K := 0 To SlN - 1 Do SlPaint(Hps, K, H);
  Case NbTab Of
    0 :
      Begin
        TestRect(H, X1, Y1, X2, Y2);
        GText(Hps, X1 + 6, Y2 + 2, 'Essai ici', CLR_DARKBLUE, CLR_PALEGRAY);
        If TestOn <> 0 Then FBox(Hps, X1, Y1, X2, Y2, CLR_DARKCYAN, CLR_BLACK)
        Else FBox(Hps, X1, Y1, X2, Y2, CLR_PALEGRAY, CLR_BLACK);
        GBox(Hps, X1 + 2, Y1 + 2, X2 - 2, Y2 - 2, CLR_WHITE, DRO_OUTLINE);
        If TestOn <> 0 Then GText(Hps, X1 + 11, Y1 + 28, 'R'#130'ussi', CLR_WHITE, CLR_DARKCYAN);
      End;
    1 :
      Begin
        { souris : boutons 1 et 2 selon la main }
        X1 := 40 + 230; Yt := H - 18 - 40;
        FBox(Hps, X1, Yt - 110, X1 + 80, Yt, CLR_WHITE, CLR_BLACK);
        FBox(Hps, X1 + 4, Yt - 40, X1 + 38, Yt - 4, CLR_PALEGRAY, CLR_BLACK);
        FBox(Hps, X1 + 42, Yt - 40, X1 + 76, Yt - 4, CLR_PALEGRAY, CLR_BLACK);
        GLn(Hps, X1 + 40, Yt, X1 + 40, Yt + 16, CLR_BLACK);
        If CfgSwap = 0 Then
        Begin
          GText(Hps, X1 + 17, Yt - 30, '1', CLR_BLACK, CLR_PALEGRAY); GText(Hps, X1 + 55, Yt - 30, '2', CLR_BLACK, CLR_PALEGRAY);
        End
        Else
        Begin
          GText(Hps, X1 + 17, Yt - 30, '2', CLR_BLACK, CLR_PALEGRAY); GText(Hps, X1 + 55, Yt - 30, '1', CLR_BLACK, CLR_PALEGRAY);
        End;
      End;
    3 :
      Begin
        GText(Hps, 40 + 220, H - 18 - 36, 'Aper'#135'u :', CLR_DARKBLUE, CLR_PALEGRAY);
        Rc[0] := 40 + 220; Rc[1] := H - 18 - 130; Rc[2] := 40 + 320; Rc[3] := H - 18 - 40;
        Dummy := WinFillRect(Hps, LongInt(@Rc), DeskColor);
        GBox(Hps, Rc[0], Rc[1], Rc[2], Rc[3], CLR_BLACK, DRO_OUTLINE);
        PtrPreview(Hps, 40 + 250, H - 18 - 60, 1 + CfgPtrBig);
      End;
  End;
End;

Procedure MouseBuild;
Var B, Hw, K_Dbl : LongInt;
Begin
  Case NbTab Of
    0 :
      Begin
        GbAdd(0, 0, 334, 120, 'Double clic');
        K_Dbl := 4;
        For B := 0 To 8 Do
          If DblSlide[B] >= CfgDbl Then K_Dbl := B;
        SlAdd(400, 10, 40, 180, 9, K_Dbl);
        NbText(10, 70, 60, 'Lent'); NbText(150, 70, 60, 'Rapide');
        GbAdd(0, 140, 260, 90, 'Vitesse de d'#130'placement');
        SlAdd(401, 10, 180, 180, 9, CfgSpeed);
        NbText(10, 210, 60, 'Lent'); NbText(150, 210, 60, 'Rapide');
        Dummy := NbButton(0, 262, 80, 470, 'Annuler');
        Dummy := NbButton(86, 262, 90, 471, 'Par d'#130'faut');
        Dummy := NbButton(182, 262, 70, 472, 'Aide');
      End;
    1 :
      Begin
        NbText(0, 0, 330, 'Configuration des boutons :');
        Dummy := NbCheck(10, 28, 200, 420, 'droitier', CfgSwap = 0, BS_AUTORADIOBUTTON Or WS_GROUP);
        Dummy := NbCheck(10, 52, 200, 421, 'gaucher', CfgSwap <> 0, BS_AUTORADIOBUTTON);
        NbText(0, 160, 220, 'Bouton 1 : choisir, ouvrir');
        NbText(0, 180, 220, 'Bouton 2 : menus, glisser');
      End;
    2 :
      Begin
        NbText(0, 0, 330, 'Liste des fen'#136'tres :');
        Dummy := NbCheck(10, 20, 320, 410, 'clic du bouton 3 (milieu)', CfgMapList = 0, BS_AUTORADIOBUTTON Or WS_GROUP);
        Dummy := NbCheck(10, 42, 320, 411, 'double clic du bouton 1 sur le bureau', CfgMapList = 1, BS_AUTORADIOBUTTON);
        Dummy := NbCheck(10, 64, 320, 412, 'aucun', CfgMapList = 2, BS_AUTORADIOBUTTON);
        NbText(0, 96, 330, 'Menus contextuels :');
        Dummy := NbCheck(10, 116, 320, 413, 'clic du bouton 2', CfgMapMenu = 0, BS_AUTORADIOBUTTON Or WS_GROUP);
        Dummy := NbCheck(10, 138, 320, 414, 'Maj + clic du bouton 1', CfgMapMenu <> 0, BS_AUTORADIOBUTTON);
        NbText(0, 170, 330, 'Glisser-d'#130'poser :');
        Dummy := NbCheck(10, 190, 320, 415, 'bouton 2 (et bouton 1)', CfgMapDrag = 0, BS_AUTORADIOBUTTON Or WS_GROUP);
        Dummy := NbCheck(10, 212, 320, 416, 'bouton 1 seulement', CfgMapDrag <> 0, BS_AUTORADIOBUTTON);
      End;
    3 :
      Begin
        NbText(0, 0, 200, 'Taille du pointeur :');
        Dummy := NbCheck(10, 20, 200, 450, 'normale (16 x 16)', CfgPtrBig = 0, BS_AUTORADIOBUTTON Or WS_GROUP);
        Dummy := NbCheck(10, 42, 200, 451, 'grande (32 x 32)', CfgPtrBig <> 0, BS_AUTORADIOBUTTON);
        NbText(0, 76, 200, 'Couleurs :');
        Dummy := NbCheck(10, 96, 200, 452, 'blanc, bord noir', CfgPtrInv = 0, BS_AUTORADIOBUTTON Or WS_GROUP);
        Dummy := NbCheck(10, 118, 200, 453, 'noir, bord blanc', CfgPtrInv <> 0, BS_AUTORADIOBUTTON);
      End;
    4 :
      Begin
        Dummy := NbCheck(0, 0, 320, 430, 'Pointeur com'#138'te (tra'#140'n'#130'e du pointeur)', CfgComet <> 0, BS_AUTOCHECKBOX);
        GbAdd(0, 40, 260, 90, 'Longueur de la tra'#140'n'#130'e');
        SlAdd(440, 10, 80, 150, 6, CfgCometLen - 1);
        NbText(10, 110, 60, 'Courte'); NbText(130, 110, 60, 'Longue');
      End;
    5 :
      Begin
        NbText(0, 0, 330, 'Titre de l''objet :');
        Hw := NbAdd(WC_ENTRYFIELD, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 0, 22, 220, 20, 460, MouseTitle);
        Dummy := NbButton(230, 21, 90, 461, 'Appliquer');
        B := 0;
        If MouH = 0 Then Dummy := MouOpen(0, LongInt(@MouH));
        If MouH <> 0 Then Dummy := MouGetNumButtons(LongInt(@B), MouH);
        If B > 0 Then NbText(0, 70, 330, 'Souris PS/2 a ' + IStr(B And $FFFF) + ' boutons.')
        Else NbText(0, 70, 330, 'Pas de souris.');
        NbText(0, 94, 330, 'Double clic : ' + IStr(CfgDbl) + ' ms ; vitesse ' + IStr(CfgSpeed + 1) + ' sur 9.');
      End;
  End;
End;

{ selection courante de la liste des resolutions }
{ --- carnet Parametres d'un objet programme (NbKind = 3) --- }
Procedure PgEntry(X, YTop, W, Id : LongInt; S : String);
Var H : LongInt;
Begin
  H := NbEntry(X, YTop, W, Id, '');
  Dummy := WinSendMsg(H, EM_SETTEXTLIMIT, 250, 0);
  Dummy := WinSetWindowText(H, Z(S));
End;

Procedure PgEnable(H : LongInt; On : Boolean);
Begin
  If Not On Then Dummy := WinEnableWindow(H, 0);
End;

Function PgKindText : String;
Begin
  If PgPm Then PgKindText := 'Programme de Presentation Manager'
  Else If PgDos And (PgObj = OB_DOSA) Then PgKindText := 'DOS d'#130'marr'#130' de A: (DOS_STARTUP_DRIVE)'
  Else If PgDos Then PgKindText := 'Programme DOS (machine virtuelle DOS)'
  Else PgKindText := 'Programme OS/2 en mode texte';
End;

Procedure PgBuild;
Var H : LongInt;
Begin
  NbBusy := 1;
  Case NbTab Of
    0 :
      Begin
        NbText(0, 0, 330, 'Chemin et nom du fichier :');
        PgEntry(0, 20, 330, 800, PgExe);
        NbText(0, 52, 330, 'Param'#138'tres :');
        PgEntry(0, 72, 330, 801, PgPrm);
        NbText(0, 104, 330, 'R'#130'pertoire de travail :');
        PgEntry(0, 124, 330, 802, PgDir);
        NbText(0, 160, 330, PgKindText);
        NbText(0, 184, 330, 'Les param'#138'tres suivent le nom du');
        NbText(0, 202, 330, 'programme au lancement de l''objet.');
        Dummy := NbButton(0, 236, 100, 806, 'Par d'#130'faut');
        Dummy := NbButton(106, 236, 80, 807, 'Aide');
      End;
    1 :
      Begin
        NbText(0, 0, 330, 'Genre de session :');
        H := NbCheck(10, 22, 320, 810, 'OS/2 plein '#130'cran', PgType = 1, BS_AUTORADIOBUTTON Or WS_GROUP);
        PgEnable(H, Not PgDos And Not PgPm);
        H := NbCheck(10, 46, 320, 811, 'Fen'#136'tre OS/2', PgType = 2, BS_AUTORADIOBUTTON);
        PgEnable(H, Not PgDos And Not PgPm);
        H := NbCheck(10, 70, 320, 812, 'DOS plein '#130'cran', PgType = 3, BS_AUTORADIOBUTTON);
        PgEnable(H, PgDos);
        H := NbCheck(10, 94, 320, 813, 'Fen'#136'tre DOS', PgType = 4, BS_AUTORADIOBUTTON);
        PgEnable(H, PgDos);
        H := NbCheck(10, 118, 320, 814, 'Presentation Manager', PgType = 5, BS_AUTORADIOBUTTON);
        PgEnable(H, PgPm);
        H := NbButton(10, 152, 170, 815, 'Param'#138'tres DOS...');
        PgEnable(H, PgDos);
        H := NbCheck(10, 192, 320, 816, 'Fermer la fen'#136'tre '#133' la fin', PgClose, BS_AUTOCHECKBOX Or WS_GROUP);
        PgEnable(H, (PgType = 1) Or (PgType = 3));
        If PgDos Then
        Begin
          NbText(0, 226, 330, 'Param'#138'tres DOS : m'#130'moire, EMS, XMS,');
          NbText(0, 244, 330, 'DPMI... de la machine virtuelle DOS,');
          NbText(0, 262, 330, 'appliqu'#130's au lancement de l''objet.');
        End;
      End;
    2 :
      Begin
        NbText(0, 0, 330, 'Titre :');
        PgEntry(0, 20, 330, 820, PgTitle);
        NbText(0, 56, 330, PgKindText);
        NbText(0, 76, 330, Copy(PgPath, 1, 40));
        H := NbButton(0, 108, 110, 821, 'Fichier...');
        PgEnable(H, (PgObj = OB_EXE) And (ExplorerPath <> ''));
        NbText(0, 144, 330, 'Fichier : propri'#130't'#130's du fichier du');
        NbText(0, 162, 330, 'programme (dates, taille, attributs).');
        NbText(0, 192, 330, 'Le titre est celui de la session.');
      End;
  End;
  PgShown := NbTab + 1;
  NbBusy := 0;
End;

Procedure NbSelectMode(W, H, B : LongInt);
Var K, Lb : LongInt;
Begin
  Lb := WinWindowFromID(NbClient, 300);
  For K := 0 To NbModeN - 1 Do
    If (NbMW[K] = W) And (NbMH[K] = H) And (NbMB[K] = B) Then Dummy := WinSendMsg(Lb, LM_SELECTITEM, K, 1);
End;

Procedure NbBuild;
Var Lb, K, Sel : LongInt; M : Array[0..3] Of LongInt; Vb : Array[0..31] Of LongInt; S : String;
Begin
  { carnet d'un objet programme : valeurs de la page quittee }
  If NbKind = 3 Then PgFlush;
  NbClear;
  NbLblN := 0; SlN := 0; GbN := 0; SlDrag := -1;
  If NbKind = 1 Then
  Begin
    MouseBuild;
    Dummy := WinInvalidateRect(NbClient, 0, 1);
    Exit;
  End;
  If NbKind = 2 Then
  Begin
    CountryBuild;
    Dummy := WinInvalidateRect(NbClient, 0, 1);
    Exit;
  End;
  If NbKind = 3 Then
  Begin
    PgBuild;
    Dummy := WinInvalidateRect(NbClient, 0, 1);
    Exit;
  End;
  Case NbTab Of
    0 :
      Begin
        Vb[0] := 0;
        If VioQueryVbe(LongInt(@Vb)) <> 0 Then
          S := 'VESA ' + IStr((Vb[0] Shr 8) And 255) + '.' + IStr(Vb[0] And 255) + ', ' + IStr(Vb[1]) + ' Ko'
        Else S := 'VGA';
        NbText(0, 0, 330, #144'cran choisi : ' + S);
        NbText(0, 24, 330, 'R'#130'solution de l'''#130'cran :');
        Lb := NbList(0, 44, 300, 124, 300);
        LoadModes;
        For K := 0 To NbModeN - 1 Do
          NbItem(Lb, IStr(NbMW[K]) + ' x ' + IStr(NbMH[K]) + ' x ' + ColorsOf(NbMB[K]));
        M[0] := 640; M[1] := 480; M[2] := 4;
        Dummy := WinQueryScreenMode(LongInt(@M));
        NbSelectMode(M[0], M[1], M[2]);
        NbText(0, 172, 330, 'largeur x hauteur x nombre de couleurs');
        NbText(0, 196, 330, 'Fr'#130'quence de balayage :');
        Lb := NbList(0, 216, 120, 36, 301);
        NbItem(Lb, '60');
        Dummy := WinSendMsg(Lb, LM_SELECTITEM, 0, 1);
        NbText(130, 226, 200, 'fr'#130'quence verticale en Hz');
        Dummy := NbButton(0, 262, 80, 310, 'Appliquer');
        Dummy := NbButton(86, 262, 80, 311, 'Annuler');
        Dummy := NbButton(172, 262, 80, 312, 'Par d'#130'faut');
        Dummy := NbButton(258, 262, 80, 313, 'Capacit'#130's');
      End;
    1 :
      Begin
        NbText(0, 0, 330, 'Demander une confirmation avant :');
        Dummy := NbCheck(10, 28, 320, 320, 'la suppression d''un dossier', CfgConf[0] <> 0, BS_AUTOCHECKBOX);
        Dummy := NbCheck(10, 52, 320, 321, 'la suppression d''un fichier ou d''un raccourci', CfgConf[1] <> 0,
                         BS_AUTOCHECKBOX);
        Dummy := NbCheck(10, 76, 320, 322, 'l''arr'#136't du syst'#138'me', CfgConf[2] <> 0, BS_AUTOCHECKBOX);
      End;
    2 :
      Begin
        NbText(0, 0, 330, 'Quand un objet du m'#136'me nom existe d'#130'j'#133' :');
        Dummy := NbCheck(10, 28, 320, 330, 'ajouter un num'#130'ro au nom', CfgTitle = 0, BS_AUTORADIOBUTTON Or WS_GROUP);
        Dummy := NbCheck(10, 52, 320, 331, 'avertir et ne pas cr'#130'er l''objet', CfgTitle <> 0, BS_AUTORADIOBUTTON);
      End;
    3 :
      Begin
        NbText(0, 0, 330, 'Ouverture d''un objet d'#130'j'#133' ouvert :');
        Dummy := NbCheck(10, 28, 320, 340, 'afficher la fen'#136'tre existante', CfgWin = 0, BS_AUTORADIOBUTTON Or WS_GROUP);
        Dummy := NbCheck(10, 52, 320, 341, 'ouvrir une nouvelle fen'#136'tre', CfgWin <> 0, BS_AUTORADIOBUTTON);
      End;
    4 :
      Begin
        NbText(0, 0, 330, 'Souris - d'#130'lai du double clic :');
        Lb := NbList(10, 22, 160, 96, 350);
        Sel := 2;
        For K := 0 To 4 Do
        Begin
          NbItem(Lb, IStr(DblTab[K]) + ' ms');
          If DblTab[K] = CfgDbl Then Sel := K;
        End;
        Dummy := WinSendMsg(Lb, LM_SELECTITEM, Sel, 1);
        Dummy := NbCheck(10, 128, 320, 351, 'boutons invers'#130's (gaucher)', CfgSwap <> 0, BS_AUTOCHECKBOX);
      End;
    5 :
      Begin
        NbText(0, 0, 330, 'Logo affich'#130' au d'#130'marrage du bureau :');
        Dummy := NbCheck(10, 28, 320, 360, 'aucun', CfgLogo = 0, BS_AUTORADIOBUTTON Or WS_GROUP);
        Dummy := NbCheck(10, 52, 320, 361, '3 secondes', CfgLogo = 3, BS_AUTORADIOBUTTON);
        Dummy := NbCheck(10, 76, 320, 362, '5 secondes', CfgLogo = 5, BS_AUTORADIOBUTTON);
        Dummy := NbCheck(10, 100, 320, 363, 'jusqu'''#133' un clic', CfgLogo < 0, BS_AUTORADIOBUTTON);
      End;
    6 :
      Begin
        NbText(0, 0, 330, 'Couleur du fond du bureau :');
        Lb := NbList(10, 22, 200, 196, 370);
        For K := 0 To 15 Do NbItem(Lb, ClrName[K]);
        Dummy := WinSendMsg(Lb, LM_SELECTITEM, CfgClr, 1);
      End;
    7 :
      Begin
        NbText(0, 0, 330, 'Langue des programmes (SET LANGUAGE=) :');
        Lb := NbList(10, 22, 220, 168, 380);
        For K := 0 To NLang - 1 Do NbItem(Lb, LangLabel(K));
        Dummy := WinSendMsg(Lb, LM_SELECTITEM, CurLang, 1);
        Dummy := WinSetFocus(HWND_DESKTOP, Lb);
        NbText(0, 200, 330, 'La langue est gard'#130'e dans CONFIG.SYS');
        NbText(0, 218, 330, 'et sert aux programmes lanc'#130's ensuite');
        NbText(0, 236, 330, '(CMD.EXE et les commandes).');
        NbText(0, 260, 330, 'Le bureau change de langue aussit'#147't.');
      End;
  End;
  Dummy := WinInvalidateRect(NbClient, 0, 1);
End;

Procedure NbSelect(T : LongInt);
Begin
  If (T < 0) Or (T >= TabCnt) Or (T = NbTab) Then Exit;
  NbTab := T;
  NbBuild;
End;

{ rectangle de l'onglet T (client de largeur W, hauteur H) }
Procedure TabRect(T, W, H : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Begin
  X1 := W - 116 + T * 2; X2 := W - 8;
  Y2 := H - 10 - T * 28; Y1 := Y2 - 24;
End;

Procedure NbPaint(H : LongInt);
Var Hps, K, X1, Y1, X2, Y2, Pr : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  Pr := Rc[2] - 120;
  { pages (avec l'epaisseur du carnet) et reliure a spirale }
  FBox(Hps, 30, 28, Pr + 4, Rc[3] - 4, CLR_PALEGRAY, CLR_DARKGRAY);
  FBox(Hps, 27, 31, Pr + 1, Rc[3] - 7, CLR_PALEGRAY, CLR_DARKGRAY);
  FBox(Hps, 24, 34, Pr - 2, Rc[3] - 10, CLR_PALEGRAY, CLR_BLACK);
  K := 40;
  While K < Rc[3] - 16 Do
  Begin
    GBox(Hps, 6, K, 30, K + 6, CLR_DARKGRAY, DRO_OUTLINE);
    GLn(Hps, 7, K + 5, 29, K + 5, CLR_WHITE);
    K := K + 16;
  End;
  { onglets }
  For K := 0 To TabCnt - 1 Do
  Begin
    TabRect(K, Rc[2], Rc[3], X1, Y1, X2, Y2);
    If K = NbTab Then
    Begin
      FBox(Hps, Pr - 3, Y1, X2, Y2, CLR_PALEGRAY, CLR_BLACK);
      GLn(Hps, Pr - 2, Y1 + 1, Pr - 2, Y2 - 1, CLR_PALEGRAY);
    End
    Else FBox(Hps, X1, Y1, X2, Y2, CLR_PALEGRAY, CLR_DARKGRAY);
    GLn(Hps, X1 + 1, Y2 - 1, X2 - 1, Y2 - 1, CLR_WHITE);
    GText(Hps, X1 + 6, Y1 + 4, TabName(K), CLR_BLACK, CLR_PALEGRAY);
  End;
  GTextRaw(Hps, Pr - 210, 8, TabName(NbTab) + ' - ' + Tr('Page 1 sur 1'), CLR_BLACK, CLR_PALEGRAY);
  If NbKind = 1 Then MousePaint(Hps, Rc[2], Rc[3]);
  If NbKind = 2 Then CountryPaint(Hps, Rc[2], Rc[3]);
  { textes de la page }
  For K := 0 To NbLblN - 1 Do
    GText(Hps, 40 + NbLblX[K], Rc[3] - 18 - NbLblY[K] - 16, NbLblS[K], CLR_DARKBLUE, CLR_PALEGRAY);
  Dummy := WinEndPaint(Hps);
End;

Function NbChecked(Id : LongInt) : Boolean;
Begin
  NbChecked := WinSendMsg(WinWindowFromID(NbClient, Id), BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure CountryControl(Id, Code : LongInt);
Var Sel : LongInt; Changed : Boolean;
Begin
  If NbBusy <> 0 Then Exit;
  Changed := False;
  Case Id Of
    500 : If Code = 3 Then
          Begin
            Sel := WinSendMsg(WinWindowFromID(NbClient, 500), LM_QUERYSELECTION, -1, 0);
            If (Sel >= 0) And (Sel < NCty) And (CtyCodes[Sel] <> NatN[0]) Then
            Begin
              CountryApply(CtyCodes[Sel]);
              NbBuild;
              Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(NbClient, 500));
              Exit;
            End;
          End;
    501, 520, 532, 535 :
      If Code = 3 Then
      Begin
        Sel := WinSendMsg(WinWindowFromID(NbClient, Id), LM_QUERYSELECTION, -1, 0);
        If Sel >= 0 Then
        Begin
          Case Id Of
            501 : NatN[1] := Sel;
            520 : NatN[3] := Sel;
            532 : NatN[4] := Sel;
          Else
            NatN[6] := Sel;
          End;
          Changed := True;
        End;
      End;
    510, 511 :
      Begin
        If NbChecked(511) Then NatN[2] := 1 Else NatN[2] := 0;
        Changed := True;
      End;
    533 :
      Begin
        NatN[5] := Ord(NbChecked(533));
        Changed := True;
      End;
    502, 512, 513, 514, 521, 530, 531, 534 :
      If Code = 4 Then
      Begin
        Case Id Of
          502 : NatS[0] := NbEntryText(502);
          512 : NatS[1] := NbEntryText(512);
          513 : NatS[2] := NbEntryText(513);
          514 : NatS[3] := NbEntryText(514);
          521 : NatS[4] := NbEntryText(521);
          530 : NatS[5] := NbEntryText(530);
          531 : NatS[6] := NbEntryText(531);
        Else
          NatS[7] := NbEntryText(534);
        End;
        Changed := True;
      End;
  End;
  If Changed Then
  Begin
    CountrySave;
    Dummy := WinInvalidateRect(NbClient, 0, 1);
  End;
End;

Procedure CountryCommand(Id : LongInt);
Var K, Sel : LongInt; S : String;
Begin
  Case Id Of
    590 :
      Begin
        For K := 0 To 6 Do NatN[K] := UndoN[K];
        For K := 0 To 7 Do NatS[K] := UndoS[K];
        CountrySave;
        SetCfgLine('COUNTRY=', 'COUNTRY=' + Copy(IStr(1000 + NatN[0]), 2, 3) + ',C:\COUNTRY.SYS');
        NbBuild;
      End;
    591 :
      Begin
        CountryApply(NatN[0]);
        NbBuild;
      End;
    592 : ShowMsg('Pays : codes et formats du pays (ligne COUNTRY= de CONFIG.SYS). Heure, Date, Nombres : formats ' +
                  'utilis'#130's par les programmes de Presentation Manager (OS2.INI, PM_National). Annuler : valeurs '#133' ' +
                  'l''ouverture du carnet ; Par d'#130'faut : valeurs du pays.', 'Aide - Pays', MB_OK Or MB_INFORMATION);
    541 :
      Begin
        S := NbEntryText(540);
        If S <> '' Then
        Begin
          CountryTitle := S;
          CountrySave;
          Dummy := WinSetWindowText(WinQueryWindow(NbClient, QW_PARENT), Z(CountryTitle + ' - Param'#138'tres'));
          Sel := FindView(VK_SETUP, '');
          If Sel >= 0 Then
          Begin
            Populate(Sel);
            Dummy := WinInvalidateRect(Vw(Sel)^.Client, 0, 1);
          End;
        End;
      End;
  End;
End;

{ --- boites Parametres DOS (modeles de dialogue en memoire, comme
  HORLOGE.PAS : unites de 2 pels, cadre FCF_DLGBORDER ; WinDefDlgProc
  ferme la boite sur WM_COMMAND, les boutons qui ne la ferment pas sont
  traites ici) --- }
Function WinCreateDlg(HPar, HOwn, Proc, T, PCreate : LongInt) : LongInt; External 'PMWIN';
Function WinProcessDlg(H : LongInt) : LongInt; External 'PMWIN';
Function WinDismissDlg(H, R : LongInt) : LongInt; External 'PMWIN';
Function WinDefDlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendDlgItemMsg(H, Id, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSetDlgItemText(H, Id, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryDlgItemText(H, Id, Cch, P : LongInt) : LongInt; External 'PMWIN';

Const
  DG_INITDLG = $003B; DG_WORDBREAK = $4000; DG_DLGBORDER = $80;
  DG_FRAME = 1; DG_BUTTON = 3; DG_STATIC = 5; DG_ENTRY = 6; DG_LIST = 7;
  DsW = 620; DsH = 408;

Var
  DgN, DgFoc : LongInt;
  DgCls, DgSt, DgX, DgY, DgW, DgH, DgId, DgLim : Array[0..47] Of LongInt;
  DgTxt : Array[0..47] Of String[100];
  DgTpl : Array[0..4095] Of Byte;
  DgTpl2 : Array[0..2047] Of Byte;
  DsHw, DsBusy, DsCur, DsLN, DsCatSel, DsLastCat : LongInt;
  DsIdx : Array[0..DsMax - 1] Of LongInt;
  DsAskS : String;
  DsBig : Array[0..599] Of Byte;
  DsFileB : Array[0..16383] Of Byte;

Procedure DgNew(T : String; W, H : LongInt);
Begin
  DgN := 1; DgFoc := 0;
  DgCls[0] := DG_FRAME; DgTxt[0] := T; DgW[0] := W; DgH[0] := H; DgId[0] := 100;
  DgSt[0] := WS_VISIBLE Or DG_DLGBORDER; DgLim[0] := 0; DgX[0] := 0; DgY[0] := 0;
End;

Procedure DgAdd(Cls : LongInt; T : String; St, X, Y, W, H, Id : LongInt);
Begin
  If DgN >= 48 Then Exit;
  DgCls[DgN] := Cls; DgTxt[DgN] := T; DgSt[DgN] := St Or WS_VISIBLE;
  DgX[DgN] := X; DgY[DgN] := Y; DgW[DgN] := W; DgH[DgN] := H; DgId[DgN] := Id; DgLim[DgN] := 0;
  Inc(DgN);
End;

Procedure DgItem(B, K, NCh, Cls, St, X, Y, Cx, Cy, Id, Ctl : LongInt);
Var A : LongInt;
Begin
  A := B + 14 + K * 30;
  WrW(A, 0); WrW(A + 2, NCh); WrW(A + 4, 0); WrW(A + 6, Cls); WrW(A + 8, 0); WrW(A + 10, 0);
  WrL(A + 12, St); WrW(A + 16, X); WrW(A + 18, Y); WrW(A + 20, Cx); WrW(A + 22, Cy); WrW(A + 24, Id);
  WrW(A + 26, $FFFF); WrW(A + 28, Ctl);
End;

{ modele (DLGTEMPLATE) dans B : boite centree sur l'ecran }
Procedure DgBuild(B, Sz : LongInt);
Var A, K, Off, FcOff, L, Wt, Ht, Fx, Fy : LongInt; S : String;
Begin
  For K := 0 To Sz - 1 Do WrB(B + K, 0);
  Off := 14 + DgN * 30;
  FcOff := Off;
  WrW(B + Off, 10); WrL(B + Off + 2, FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER);
  Off := Off + 10;
  Wt := DgW[0] + 6; Ht := DgH[0] + 26;
  Fx := MaxI(0, (ScrW - Wt) Div 2); Fy := MaxI(0, (ScrH - Ht) Div 2);
  DgItem(B, 0, DgN - 1, DG_FRAME, DgSt[0], Fx Div 2, Fy Div 2, Wt Div 2, Ht Div 2, DgId[0], FcOff);
  For K := 1 To DgN - 1 Do
  Begin
    L := $FFFF;
    If DgCls[K] = DG_ENTRY Then
    Begin
      L := Off;
      WrW(B + Off, 8); WrW(B + Off + 2, MaxI(DgLim[K], 1));
      Off := Off + 8;
    End;
    DgItem(B, K, 0, DgCls[K], DgSt[K], (3 + DgX[K]) Div 2, (3 + DgH[0] - DgY[K] - DgH[K]) Div 2, DgW[K] Div 2,
           DgH[K] Div 2, DgId[K], L);
  End;
  For K := 0 To DgN - 1 Do
  Begin
    S := DgTxt[K];
    A := B + 14 + K * 30;
    WrW(A + 8, Length(S)); WrW(A + 10, Off);
    PutZ(B + Off, S);
    Off := Off + Length(S) + 1;
  End;
  WrW(B, Off); WrW(B + 2, 0); WrW(B + 4, 850); WrW(B + 6, 14);
  L := $FFFF;
  For K := DgN - 1 DownTo 1 Do
    If (DgCls[K] = DG_BUTTON) And ((DgSt[K] And BS_DEFAULT) <> 0) Then L := K;
  If DgFoc > 0 Then L := DgFoc;
  WrW(B + 8, 1); WrW(B + 10, L); WrW(B + 12, 0);
End;

Function DgRun(Proc, B, Sz, Own : LongInt) : LongInt;
Var H, R : LongInt;
Begin
  DgBuild(B, Sz);
  H := WinCreateDlg(HWND_DESKTOP, Own, Proc, B, 0);
  If H = 0 Then
  Begin
    DgRun := 2;
    Exit;
  End;
  R := WinProcessDlg(H);
  Dummy := WinDestroyWindow(H);
  DgRun := R;
End;

Procedure DsSetTxt(Id : LongInt; S : String);
Begin
  PutZ(LongInt(@DsBig), S);
  Dummy := WinSetDlgItemText(DsHw, Id, LongInt(@DsBig));
End;

Function DsGetTxt(Id : LongInt) : String;
Begin
  DsBig[0] := 0;
  Dummy := WinQueryDlgItemText(DsHw, Id, 256, LongInt(@DsBig));
  DsGetTxt := GetZ(LongInt(@DsBig));
End;

Procedure DsShowId(Id : LongInt; On : Boolean);
Begin
  Dummy := WinShowWindow(WinWindowFromID(DsHw, Id), Ord(On));
End;

Procedure DsLbAdd(Id : LongInt; S : String);
Begin
  PutZ(LongInt(@DsBig), S);
  Dummy := WinSendDlgItemMsg(DsHw, Id, LM_INSERTITEM, -1, LongInt(@DsBig));
End;

Procedure DsMsg(Text, Cap : String; Fl : LongInt);
Begin
  PutZ(LongInt(@DsBig), Text);
  Dummy := WinMessageBox(HWND_DESKTOP, DsHw, LongInt(@DsBig), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Function DsCatName(C : LongInt) : String;
Begin
  Case C Of
    1 : DsCatName := 'Clavier';
    2 : DsCatName := 'M'#130'moire';
    3 : DsCatName := 'Souris et '#130'cran tactile';
    4 : DsCatName := 'Imprimante';
    5 : DsCatName := 'Affichage';
    6 : DsCatName := 'Autres param'#138'tres DOS';
  Else
    DsCatName := 'Tous les param'#138'tres DOS';
  End;
End;

{ une ligne de S tenant en W caracteres (coupure aux espaces, comme le
  texte DT_WORDBREAK de PMWIN) ; S perd cette ligne }
Function DsCut(Var S : String; W : LongInt) : String;
Var J, N, Sp, E, Nx : LongInt;
Begin
  N := 0; Sp := 0; E := Length(S); Nx := Length(S) + 1;
  J := 1;
  While J <= Length(S) Do
  Begin
    If S[J] = ' ' Then Sp := J;
    Inc(N);
    If N > W Then
    Begin
      If Sp > 1 Then
      Begin
        E := Sp - 1; Nx := Sp + 1;
      End
      Else
      Begin
        E := J - 1; Nx := J;
      End;
      J := Length(S);
    End;
    Inc(J);
  End;
  DsCut := Copy(S, 1, E);
  If Nx > Length(S) Then S := '' Else S := Copy(S, Nx, 255);
End;

Function DsLines(S : String; W : LongInt) : LongInt;
Var N : LongInt; L : String;
Begin
  N := 0;
  While S <> '' Do
  Begin
    L := DsCut(S, W);
    Inc(N);
  End;
  DsLines := N;
End;

{ lignes d'une valeur de genre 4 (separees par ;) }
Function DsLineN(S : String) : LongInt;
Var N, I : LongInt;
Begin
  N := 0;
  If S <> '' Then N := 1;
  For I := 1 To Length(S) Do
    If S[I] = ';' Then Inc(N);
  DsLineN := N;
End;

Function DsLine(S : String; I : LongInt) : String;
Var P : LongInt;
Begin
  S := S + ';';
  While I > 0 Do
  Begin
    P := Pos(';', S);
    Delete(S, 1, P);
    Dec(I);
  End;
  P := Pos(';', S);
  If P > 0 Then DsLine := Copy(S, 1, P - 1) Else DsLine := '';
End;

Function DsShort(S : String) : String;
Begin
  If S = '' Then S := '(vide)';
  If Length(S) > 18 Then S := Copy(S, 1, 15) + '...';
  DsShort := S;
End;

{ etat sous la liste : application par OS2-Zero, valeur modifiee }
Procedure DsStatus;
Var K, N : LongInt; S : String;
Begin
  If DsCur < 0 Then Exit;
  Case DsT[DsCur].App Of
    1 : S := 'OS2-Zero : appliqu'#130;
    2 : S := 'OS2-Zero : appliqu'#130' en partie';
  Else
    S := 'OS2-Zero : pas encore appliqu'#130;
  End;
  If DsVal[DsCur] = DsT[DsCur].Def Then S := S + #13#10 + 'Valeur par d'#130'faut'
  Else S := S + #13#10 + 'Valeur modifi'#130'e';
  N := 0;
  For K := 0 To DsN - 1 Do
    If DsVal[K] <> DsT[K].Def Then Inc(N);
  S := S + #13#10 + 'Diff'#130'rents du d'#130'faut : ' + IStr(N);
  DsSetTxt(704, S);
End;

{ deplacer le controle Id (coordonnees du modele, depuis le haut) }
Procedure DsPlace(Id, X, Y, W, Hh : LongInt);
Begin
  Dummy := WinSetWindowPos(WinWindowFromID(DsHw, Id), 0, 3 + X, 3 + DsH - Y - Hh, W, Hh, SWP_MOVE Or SWP_SIZE);
End;

Procedure DsFillLines;
Var I : LongInt;
Begin
  Dummy := WinSendDlgItemMsg(DsHw, 731, LM_DELETEALL, 0, 0);
  For I := 0 To DsLineN(DsVal[DsCur]) - 1 Do DsLbAdd(731, DsLine(DsVal[DsCur], I));
End;

{ afficher le parametre K a droite de la liste }
Procedure DsShow(K : LongInt);
Var I, N, Sel, Y : LongInt; S : String;
Begin
  DsBusy := 1;
  DsCur := K;
  For I := 720 To 731 Do DsShowId(I, False);
  S := DsT[K].Def;
  If DsT[K].Kind = 4 Then
  Begin
    If S = '' Then S := '(vide)' Else S := IStr(DsLineN(S)) + ' ligne(s)';
  End;
  { titre du cadre complete d'espaces : efface un titre plus long }
  S := 'Valeur (d'#130'faut : ' + DsShort(S) + ')';
  While Length(S) < 38 Do S := S + ' ';
  DsSetTxt(701, S);
  Case DsT[K].Kind Of
    0 :
      Begin
        Dummy := WinSendDlgItemMsg(DsHw, 720, BM_SETCHECK, Ord(DsVal[K] = 'ON'), 0);
        Dummy := WinSendDlgItemMsg(DsHw, 721, BM_SETCHECK, Ord(DsVal[K] <> 'ON'), 0);
        DsShowId(720, True); DsShowId(721, True);
      End;
    1 :
      Begin
        DsSetTxt(722, DsVal[K]);
        S := 'Valeurs de ' + IStr(DsT[K].Lo) + ' '#133' ' + IStr(DsT[K].Hi);
        If DsT[K].Un <> '' Then S := S + ' ' + DsT[K].Un;
        If DsT[K].Step > 1 Then S := S + ', par pas de ' + IStr(DsT[K].Step);
        DsSetTxt(725, S + '. Boutons + et - : valeur suivante.');
        DsShowId(722, True); DsShowId(723, True); DsShowId(724, True); DsShowId(725, True);
      End;
    2 :
      Begin
        Dummy := WinSendDlgItemMsg(DsHw, 726, LM_DELETEALL, 0, 0);
        Sel := 0;
        N := DsChoiceN(K);
        For I := 0 To N - 1 Do
        Begin
          DsLbAdd(726, DsChoice(K, I));
          If DsChoice(K, I) = DsVal[K] Then Sel := I;
        End;
        Dummy := WinSendDlgItemMsg(DsHw, 726, LM_SELECTITEM, Sel, 1);
        DsShowId(726, True);
      End;
    3 :
      Begin
        DsSetTxt(727, DsVal[K]);
        DsShowId(727, True);
      End;
    4 :
      Begin
        DsFillLines;
        DsSetTxt(728, '');
        DsShowId(731, True); DsShowId(728, True); DsShowId(729, True); DsShowId(730, True);
      End;
  End;
  { description, puis ce qu'OS2-Zero fait du parametre juste dessous }
  N := MaxI(1, DsLines(DsT[K].D1, 40));
  DsPlace(703, 280, 154, 324, N * 16);
  DsSetTxt(703, DsT[K].D1);
  Y := 154 + N * 16 + 10;
  DsPlace(706, 280, Y, 324, MaxI(16, 358 - Y));
  DsSetTxt(706, DsT[K].D2);
  DsStatus;
  DsBusy := 0;
End;

{ valeur des zones de saisie du parametre affiche }
Procedure DsCommit;
Var S : String; Ok : Boolean;
Begin
  If DsCur < 0 Then Exit;
  If DsT[DsCur].Kind = 1 Then
  Begin
    S := DsNorm(DsCur, DsGetTxt(722), Ok);
    If Ok Then DsVal[DsCur] := S;
  End
  Else If DsT[DsCur].Kind = 3 Then DsVal[DsCur] := DsNorm(DsCur, DsGetTxt(727), Ok);
End;

Procedure DsStep(Up : Boolean);
Var V, E : LongInt;
Begin
  If (DsCur < 0) Or (DsT[DsCur].Kind <> 1) Then Exit;
  DsCommit;
  Val(DsVal[DsCur], V, E);
  If E <> 0 Then V := DsT[DsCur].Lo;
  If Up Then V := V + MaxI(1, DsT[DsCur].Step) Else V := V - MaxI(1, DsT[DsCur].Step);
  If V < DsT[DsCur].Lo Then V := DsT[DsCur].Lo;
  If V > DsT[DsCur].Hi Then V := DsT[DsCur].Hi;
  DsVal[DsCur] := IStr(V);
  DsBusy := 1;
  DsSetTxt(722, DsVal[DsCur]);
  DsBusy := 0;
  DsStatus;
End;

Procedure DsLineAdd;
Var L : String; I : LongInt;
Begin
  If (DsCur < 0) Or (DsT[DsCur].Kind <> 4) Then Exit;
  L := DsTrim(DsGetTxt(728));
  For I := 1 To Length(L) Do
    If L[I] = ';' Then L[I] := ',';
  If L = '' Then Exit;
  If Length(DsVal[DsCur]) + Length(L) + 1 > 250 Then
  Begin
    DsMsg('La liste est pleine (250 caract'#138'res au plus) : retirez d''abord une ligne.', 'Param'#138'tres DOS',
          MB_OK Or MB_WARNING);
    Exit;
  End;
  If DsVal[DsCur] = '' Then DsVal[DsCur] := L Else DsVal[DsCur] := DsVal[DsCur] + ';' + L;
  DsBusy := 1;
  DsFillLines;
  DsSetTxt(728, '');
  DsBusy := 0;
  DsStatus;
End;

Procedure DsLineDel;
Var K, I : LongInt; S : String;
Begin
  If (DsCur < 0) Or (DsT[DsCur].Kind <> 4) Then Exit;
  K := WinSendDlgItemMsg(DsHw, 731, LM_QUERYSELECTION, -1, 0);
  If K < 0 Then Exit;
  S := '';
  For I := 0 To DsLineN(DsVal[DsCur]) - 1 Do
    If I <> K Then
    Begin
      If S = '' Then S := DsLine(DsVal[DsCur], I) Else S := S + ';' + DsLine(DsVal[DsCur], I);
    End;
  DsVal[DsCur] := S;
  DsBusy := 1;
  DsFillLines;
  DsBusy := 0;
  DsStatus;
End;

{ petite boite : nom de fichier }
Function DsAskProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  DsAskProc := 0;
  If Msg = DG_INITDLG Then
  Begin
    PutZ(LongInt(@DsBig), DsAskS);
    Dummy := WinSetDlgItemText(H, 750, LongInt(@DsBig));
    Exit;
  End;
  If (Msg = WM_COMMAND) And (Lo16(Mp1) = 1) Then
  Begin
    DsBig[0] := 0;
    Dummy := WinQueryDlgItemText(H, 750, 256, LongInt(@DsBig));
    DsAskS := GetZ(LongInt(@DsBig));
  End;
  DsAskProc := WinDefDlgProc(H, Msg, Mp1, Mp2);
End;

Function DsAsk(T, P, D : String) : String;
Begin
  DsAskS := D;
  DgNew(T, 420, 112);
  DgAdd(DG_STATIC, P, SS_TEXT, 12, 10, 396, 18, 99);
  DgFoc := DgN;
  DgAdd(DG_ENTRY, '', WS_TABSTOP Or ES_MARGIN Or ES_AUTOSCROLL, 12, 34, 396, 20, 750);
  DgLim[DgN - 1] := 200;
  DgAdd(DG_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP Or WS_GROUP, 12, 76, 90, 26, 1);
  DgAdd(DG_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, 110, 76, 90, 26, 2);
  If DgRun(LongInt(@DsAskProc), LongInt(@DgTpl2), SizeOf(DgTpl2), DsHw) = 1 Then DsAsk := DsTrim(DsAskS)
  Else DsAsk := '';
End;

Procedure DsWr(H : LongInt; S : String);
Var A : LongInt;
Begin
  S := Copy(S, 1, 253) + #13#10;
  PutZ(LongInt(@DsBig), S);
  A := 0;
  Dummy := DosWrite(H, LongInt(@DsBig), Length(S), LongInt(@A));
End;

Procedure DsWrWrap(H : LongInt; S : String);
Begin
  While S <> '' Do DsWr(H, ';   ' + DsCut(S, 70));
End;

{ Imprimer : la liste affichee dans un fichier texte (lignes NOM=VALEUR,
  relues par Charger ; descriptions en commentaires ;) }
Procedure DsPrint;
Var F : String; H, A, I, K : LongInt;
Begin
  DsCommit;
  F := DsAsk('Imprimer les param'#138'tres DOS', #144'crire la liste dans le fichier texte :', DeskDir + 'PARAMDOS.TXT');
  If F = '' Then Exit;
  H := 0; A := 0;
  If DosOpen(Z(F), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then
  Begin
    DsMsg('Impossible d'''#130'crire ' + F + '.', 'Param'#138'tres DOS', MB_OK Or MB_ERROR);
    Exit;
  End;
  DsWr(H, '; Param'#138'tres DOS de l''objet ' + PgTitle + ' (' + PgPath + ')');
  DsWr(H, '; Cat'#130'gorie : ' + DsCatName(DsCatSel));
  DsWr(H, '; '#144'crit par le bureau d''OS2-Zero ; Charger relit les lignes NOM=VALEUR.');
  DsWr(H, '');
  For I := 0 To DsLN - 1 Do
  Begin
    K := DsIdx[I];
    DsWr(H, DsT[K].Name + '=' + DsVal[K]);
    DsWr(H, ';   d'#130'faut : ' + DsT[K].Def);
    DsWrWrap(H, DsT[K].D1);
    DsWrWrap(H, DsT[K].D2);
    DsWr(H, '');
  End;
  Dummy := DosClose(H);
  DsMsg(IStr(DsLN) + ' param'#138'tre(s) '#130'crit(s) dans ' + F + '.', 'Param'#138'tres DOS', MB_OK Or MB_INFORMATION);
End;

{ Charger : lignes NOM=VALEUR d'un fichier texte (; : commentaire) }
Procedure DsLoadFile;
Var F, L, V : String; H, A, Got, P, K, N, Bad : LongInt; Ok : Boolean;
  { Q : position du signe = (P est l'indice de la boucle de lecture) }
  Procedure Line;
  Var Q : LongInt;
  Begin
    L := DsTrim(L);
    If (L <> '') And (L[1] <> ';') Then
    Begin
      Q := Pos('=', L);
      K := -1;
      If Q > 1 Then K := DsFind(Copy(L, 1, Q - 1));
      If K < 0 Then Inc(Bad)
      Else
      Begin
        V := DsNorm(K, Copy(L, Q + 1, 255), Ok);
        If Ok Then
        Begin
          DsVal[K] := V;
          Inc(N);
        End
        Else Inc(Bad);
      End;
    End;
    L := '';
  End;
Begin
  F := DsAsk('Charger des param'#138'tres DOS', 'Lire les lignes NOM=VALEUR du fichier :', DeskDir + 'PARAMDOS.TXT');
  If F = '' Then Exit;
  H := 0; A := 0; Got := 0;
  If DosOpen(Z(F), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then
  Begin
    DsMsg('Fichier introuvable : ' + F + '.', 'Param'#138'tres DOS', MB_OK Or MB_ERROR);
    Exit;
  End;
  Dummy := DosRead(H, LongInt(@DsFileB), SizeOf(DsFileB), LongInt(@Got));
  Dummy := DosClose(H);
  If (Got < 0) Or (Got > SizeOf(DsFileB)) Then Got := 0;
  N := 0; Bad := 0; L := '';
  For P := 0 To Got - 1 Do
    If (DsFileB[P] = 13) Or (DsFileB[P] = 10) Then Line
    Else If Length(L) < 255 Then L := L + Chr(DsFileB[P]);
  Line;
  If DsCur >= 0 Then DsShow(DsCur);
  V := IStr(N) + ' param'#138'tre(s) lu(s) dans ' + F + '.';
  If Bad > 0 Then V := V + ' ' + IStr(Bad) + ' ligne(s) ignor'#130'e(s).';
  DsMsg(V + ' Enregistrer les garde avec l''objet.', 'Param'#138'tres DOS', MB_OK Or MB_INFORMATION);
End;

Function DsParProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Id, Cd, K : LongInt;
Begin
  DsParProc := 0;
  DsHw := H;
  If Msg = DG_INITDLG Then
  Begin
    DsBusy := 1;
    DsCur := -1;
    For K := 720 To 731 Do DsShowId(K, False);
    For K := 0 To DsLN - 1 Do DsLbAdd(700, DsT[DsIdx[K]].Name);
    If DsLN > 0 Then
    Begin
      Dummy := WinSendDlgItemMsg(H, 700, LM_SELECTITEM, 0, 1);
      DsShow(DsIdx[0]);
    End;
    DsBusy := 0;
    Exit;
  End;
  If Msg = WM_CONTROL Then
  Begin
    Id := Lo16(Mp1); Cd := Hi16(Mp1);
    If DsBusy = 0 Then
      Case Id Of
        700 : If Cd = LN_SELECT Then
              Begin
                K := WinSendDlgItemMsg(H, 700, LM_QUERYSELECTION, -1, 0);
                If (K >= 0) And (K < DsLN) And (DsIdx[K] <> DsCur) Then
                Begin
                  DsCommit;
                  DsShow(DsIdx[K]);
                End;
              End;
        720, 721 : If (Cd = BN_CLICKED) And (DsCur >= 0) Then
                   Begin
                     If WinSendDlgItemMsg(H, 720, BM_QUERYCHECK, 0, 0) <> 0 Then DsVal[DsCur] := 'ON'
                     Else DsVal[DsCur] := 'OFF';
                     DsStatus;
                   End;
        726 : If (Cd = LN_SELECT) And (DsCur >= 0) Then
              Begin
                K := WinSendDlgItemMsg(H, 726, LM_QUERYSELECTION, -1, 0);
                If K >= 0 Then DsVal[DsCur] := DsChoice(DsCur, K);
                DsStatus;
              End;
        722, 727 : If Cd = 4 Then
                   Begin
                     DsCommit;
                     DsStatus;
                   End;
        731 : If (Cd = LN_SELECT) And (DsCur >= 0) Then
              Begin
                K := WinSendDlgItemMsg(H, 731, LM_QUERYSELECTION, -1, 0);
                If K >= 0 Then DsSetTxt(728, DsLine(DsVal[DsCur], K));
              End;
      End;
    Exit;
  End;
  If Msg = WM_COMMAND Then
  Begin
    Id := Lo16(Mp1);
    Case Id Of
      723 : DsStep(True);
      724 : DsStep(False);
      729 : DsLineAdd;
      730 : DsLineDel;
      711 :
        Begin
          For K := 0 To DsLN - 1 Do DsVal[DsIdx[K]] := DsT[DsIdx[K]].Def;
          If DsCur >= 0 Then DsShow(DsCur);
        End;
      713 : DsPrint;
      714 : DsLoadFile;
      715 : DsMsg('Choisissez un param'#138'tre dans la liste et changez sa valeur '#133' droite. Enregistrer : garde les valeurs ' +
                  'avec l''objet (OS2.INI), appliqu'#130'es au prochain lancement. Par d'#130'faut : valeurs d''origine de la liste. ' +
                  'Imprimer et Charger : fichier texte NOM=VALEUR.', 'Aide - Param'#138'tres DOS', MB_OK Or MB_INFORMATION);
      710 :
        Begin
          DsCommit;
          PgSaveDos;
          Dummy := WinDismissDlg(H, 710);
        End;
    Else
      DsParProc := WinDefDlgProc(H, Msg, Mp1, Mp2);
    End;
    Exit;
  End;
  DsParProc := WinDefDlgProc(H, Msg, Mp1, Mp2);
End;

Function DsCatProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var K : LongInt;
Begin
  DsCatProc := 0;
  If Msg = DG_INITDLG Then
  Begin
    If (DsLastCat < 1) Or (DsLastCat > 7) Then DsLastCat := 7;
    Dummy := WinSendDlgItemMsg(H, 600 + DsLastCat, BM_SETCHECK, 1, 0);
    Exit;
  End;
  If Msg = WM_COMMAND Then
  Begin
    If Lo16(Mp1) = 609 Then
    Begin
      DsHw := H;
      DsMsg('Les param'#138'tres DOS sont class'#130's comme dans OS/2 Warp : clavier, m'#130'moire (DOS_RMSIZE, EMS, XMS, ' +
            'DPMI...), souris, imprimante, affichage et autres. Choisissez une cat'#130'gorie, ou Tous les param'#138'tres DOS.',
            'Aide - Cat'#130'gories', MB_OK Or MB_INFORMATION);
      Exit;
    End;
    If Lo16(Mp1) = 1 Then
    Begin
      DsCatSel := 7;
      For K := 1 To 7 Do
        If WinSendDlgItemMsg(H, 600 + K, BM_QUERYCHECK, 0, 0) <> 0 Then DsCatSel := K;
      DsLastCat := DsCatSel;
    End;
  End;
  DsCatProc := WinDefDlgProc(H, Msg, Mp1, Mp2);
End;

Function DsCatDlg(Own : LongInt) : LongInt;
Var K, St : LongInt;
Begin
  DgNew('Param'#138'tres DOS - Cat'#130'gories', 320, 268);
  DgAdd(DG_STATIC, 'Param'#138'tres DOS '#133' afficher :', SS_TEXT, 12, 8, 296, 18, 99);
  For K := 1 To 7 Do
  Begin
    St := BS_AUTORADIOBUTTON Or WS_TABSTOP;
    If K = 1 Then St := St Or WS_GROUP;
    DgAdd(DG_BUTTON, DsCatName(K), St, 22, 30 + K * 24, 280, 20, 600 + K);
  End;
  DgAdd(DG_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP Or WS_GROUP, 12, 234, 90, 26, 1);
  DgAdd(DG_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, 110, 234, 90, 26, 2);
  DgAdd(DG_BUTTON, 'Aide', BS_PUSHBUTTON Or WS_TABSTOP, 208, 234, 90, 26, 609);
  { cadres en dernier : sous les boutons (sinon ils prennent les clics) }
  DgAdd(DG_STATIC, 'Cat'#130'gories', SS_GROUPBOX, 8, 30, 304, 192, 98);
  DsCatSel := 0;
  If DgRun(LongInt(@DsCatProc), LongInt(@DgTpl), SizeOf(DgTpl), Own) = 1 Then DsCatDlg := DsCatSel
  Else DsCatDlg := 0;
End;

Function DsParDlg(C, Own : LongInt) : LongInt;
Var K, Lb : LongInt;
Begin
  DsLN := 0;
  For K := 0 To DsN - 1 Do
    If (C = 7) Or (DsT[K].Cat = C) Then
    Begin
      DsIdx[DsLN] := K;
      Inc(DsLN);
    End;
  DgNew(Copy('Param'#138'tres DOS - ' + DsCatName(C) + ' - ' + PgTitle, 1, 90), DsW, DsH);
  DgAdd(DG_STATIC, 'Param'#138'tre :', SS_TEXT, 8, 4, 240, 16, 99);
  DgFoc := DgN;
  DgAdd(DG_LIST, '', WS_TABSTOP Or WS_GROUP, 8, 22, 250, 282, 700);
  DgAdd(DG_STATIC, '', SS_TEXT Or DG_WORDBREAK, 8, 312, 250, 54, 704);
  DgAdd(DG_BUTTON, 'Activ'#130' (ON)', BS_AUTORADIOBUTTON Or WS_GROUP Or WS_TABSTOP, 284, 28, 180, 20, 720);
  DgAdd(DG_BUTTON, 'D'#130'sactiv'#130' (OFF)', BS_AUTORADIOBUTTON, 284, 52, 180, 20, 721);
  DgAdd(DG_ENTRY, '', WS_TABSTOP Or WS_GROUP Or ES_MARGIN Or ES_AUTOSCROLL, 284, 30, 110, 20, 722);
  DgLim[DgN - 1] := 12;
  DgAdd(DG_BUTTON, '+', BS_PUSHBUTTON, 400, 27, 32, 26, 723);
  DgAdd(DG_BUTTON, '-', BS_PUSHBUTTON, 436, 27, 32, 26, 724);
  DgAdd(DG_STATIC, '', SS_TEXT Or DG_WORDBREAK, 284, 62, 320, 54, 725);
  DgAdd(DG_LIST, '', WS_TABSTOP Or WS_GROUP, 284, 24, 320, 96, 726);
  DgAdd(DG_ENTRY, '', WS_TABSTOP Or WS_GROUP Or ES_MARGIN Or ES_AUTOSCROLL, 284, 30, 320, 20, 727);
  DgLim[DgN - 1] := 250;
  DgAdd(DG_ENTRY, '', WS_TABSTOP Or WS_GROUP Or ES_MARGIN Or ES_AUTOSCROLL, 284, 100, 184, 20, 728);
  DgLim[DgN - 1] := 120;
  DgAdd(DG_BUTTON, 'Ajouter', BS_PUSHBUTTON Or WS_TABSTOP, 474, 97, 64, 26, 729);
  DgAdd(DG_BUTTON, 'Retirer', BS_PUSHBUTTON Or WS_TABSTOP, 542, 97, 64, 26, 730);
  DgAdd(DG_LIST, '', WS_TABSTOP Or WS_GROUP, 284, 22, 320, 72, 731);
  DgAdd(DG_STATIC, '', SS_TEXT Or DG_WORDBREAK, 280, 154, 324, 104, 703);
  DgAdd(DG_STATIC, '', SS_TEXT Or DG_WORDBREAK, 280, 262, 324, 96, 706);
  DgAdd(DG_BUTTON, 'Enregistrer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP Or WS_GROUP, 8, 376, 100, 26, 710);
  DgAdd(DG_BUTTON, 'Par d'#130'faut', BS_PUSHBUTTON Or WS_TABSTOP, 114, 376, 100, 26, 711);
  DgAdd(DG_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, 220, 376, 88, 26, 2);
  DgAdd(DG_BUTTON, 'Imprimer...', BS_PUSHBUTTON Or WS_TABSTOP, 314, 376, 100, 26, 713);
  DgAdd(DG_BUTTON, 'Charger...', BS_PUSHBUTTON Or WS_TABSTOP, 420, 376, 96, 26, 714);
  DgAdd(DG_BUTTON, 'Aide', BS_PUSHBUTTON Or WS_TABSTOP, 522, 376, 90, 26, 715);
  { cadres en dernier : sous les controles (sinon ils prennent les clics) }
  DgAdd(DG_STATIC, 'Valeur', SS_GROUPBOX, 268, 2, 344, 128, 701);
  DgAdd(DG_STATIC, 'Description', SS_GROUPBOX, 268, 134, 344, 232, 702);
  Lb := DgRun(LongInt(@DsParProc), LongInt(@DgTpl), SizeOf(DgTpl), Own);
  DsHw := 0;
  DsParDlg := Lb;
End;

{ bouton Parametres DOS... du carnet : categories puis parametres ;
  Annuler rend les valeurs d'avant la boite }
Procedure DsOpen;
Var C, R, K, Own : LongInt;
Begin
  If DsActive Then Exit;
  PgFlush;
  If Not PgDos Then Exit;
  Own := HWND_DESKTOP;
  If NbClient <> 0 Then Own := WinQueryWindow(NbClient, QW_PARENT);
  DsActive := True;
  C := DsCatDlg(Own);
  If C > 0 Then
  Begin
    For K := 0 To DsN - 1 Do DsUndo[K] := DsVal[K];
    R := DsParDlg(C, Own);
    If R <> 710 Then
      For K := 0 To DsN - 1 Do DsVal[K] := DsUndo[K];
  End;
  DsActive := False;
End;

Procedure PgControl(Id, Code : LongInt);
Begin
  If NbBusy <> 0 Then Exit;
  Case Id Of
    810, 811, 812, 813, 814 :
      If NbChecked(Id) And (PgType <> Id - 809) Then
      Begin
        PgType := Id - 809;
        PgSave;
        Dummy := WinEnableWindow(WinWindowFromID(NbClient, 816), Ord((PgType = 1) Or (PgType = 3)));
      End;
    816 :
      Begin
        PgClose := NbChecked(816);
        PgSave;
      End;
  End;
End;

Procedure PgCommand(Id : LongInt);
Begin
  Case Id Of
    806 :
      Begin
        Dummy := WinSetWindowText(WinWindowFromID(NbClient, 800), Z(PgPath));
        Dummy := WinSetWindowText(WinWindowFromID(NbClient, 801), Z(''));
        Dummy := WinSetWindowText(WinWindowFromID(NbClient, 802), Z(PgDirDef));
        PgFlush;
      End;
    807 : ShowMsg('Programme : fichier lanc'#130' par l''objet, param'#138'tres ajout'#130's apr'#138's son nom et r'#130'pertoire courant ' +
                  'au lancement. Session : plein '#130'cran ou fen'#136'tre ; Param'#138'tres DOS pour un programme DOS. Les ' +
                  'valeurs sont gard'#130'es dans OS2.INI.', 'Aide - Param'#138'tres du programme', MB_OK Or MB_INFORMATION);
    815 : DsOpen;
    821 : If ExplorerPath <> '' Then RunPm(ExplorerPath, '/FPROPS ' + QArg(NoSlash(PgPath)));
  End;
End;

Procedure NbControl(Id, Code : LongInt);
Var Sel : LongInt;
Begin
  If NbKind = 2 Then
  Begin
    CountryControl(Id, Code);
    Exit;
  End;
  If NbKind = 3 Then
  Begin
    PgControl(Id, Code);
    Exit;
  End;
  Case Id Of
    380 : If (Code = LN_SELECT) Or (Code = LN_ENTER) Then
          Begin
            Sel := WinSendMsg(WinWindowFromID(NbClient, 380), LM_QUERYSELECTION, -1, 0);
            If (Sel >= 0) And (Sel < NLang) And (Sel <> CurLang) Then SetLanguage(Sel);
          End;
    300 : If Code = LN_ENTER Then
          Begin
            Sel := WinSendMsg(WinWindowFromID(NbClient, 300), LM_QUERYSELECTION, -1, 0);
            If (Sel >= 0) And (Sel < NbModeN) Then ApplyResolution(NbMW[Sel], NbMH[Sel], NbMB[Sel]);
          End;
    320, 321, 322 :
      Begin
        If NbChecked(Id) Then CfgConf[Id - 320] := 1 Else CfgConf[Id - 320] := 0;
        SaveSettings;
      End;
    330, 331 :
      Begin
        If NbChecked(331) Then CfgTitle := 1 Else CfgTitle := 0;
        SaveSettings;
      End;
    340, 341 :
      Begin
        If NbChecked(341) Then CfgWin := 1 Else CfgWin := 0;
        SaveSettings;
      End;
    350 : If (Code = LN_SELECT) Or (Code = LN_ENTER) Then
          Begin
            Sel := WinSendMsg(WinWindowFromID(NbClient, 350), LM_QUERYSELECTION, -1, 0);
            If (Sel >= 0) And (Sel <= 4) Then CfgDbl := DblTab[Sel];
            ApplySettings; SaveSettings;
          End;
    351 :
      Begin
        If NbChecked(351) Then CfgSwap := 1 Else CfgSwap := 0;
        ApplySettings; SaveSettings;
      End;
    360, 361, 362, 363 :
      Begin
        If NbChecked(361) Then CfgLogo := 3
        Else If NbChecked(362) Then CfgLogo := 5
        Else If NbChecked(363) Then CfgLogo := -1
        Else CfgLogo := 0;
        SaveSettings;
      End;
    { carnet Souris }
    420, 421 :
      Begin
        If NbChecked(421) Then CfgSwap := 1 Else CfgSwap := 0;
        ApplySettings; SaveSettings;
        Dummy := WinInvalidateRect(NbClient, 0, 1);
      End;
    410, 411, 412 :
      Begin
        If NbChecked(411) Then CfgMapList := 1 Else If NbChecked(412) Then CfgMapList := 2 Else CfgMapList := 0;
        SaveSettings;
      End;
    413, 414 :
      Begin
        If NbChecked(414) Then CfgMapMenu := 1 Else CfgMapMenu := 0;
        SaveSettings;
      End;
    415, 416 :
      Begin
        If NbChecked(416) Then CfgMapDrag := 1 Else CfgMapDrag := 0;
        SaveSettings;
      End;
    450, 451, 452, 453 :
      Begin
        If NbChecked(451) Then CfgPtrBig := 1 Else CfgPtrBig := 0;
        If NbChecked(453) Then CfgPtrInv := 1 Else CfgPtrInv := 0;
        ApplyPointer; SaveSettings;
        Dummy := WinInvalidateRect(NbClient, 0, 1);
      End;
    430 :
      Begin
        If NbChecked(430) Then CfgComet := 1 Else CfgComet := 0;
        ApplyPointer; SaveSettings;
      End;
    370 : If (Code = LN_SELECT) Or (Code = LN_ENTER) Then
          Begin
            Sel := WinSendMsg(WinWindowFromID(NbClient, 370), LM_QUERYSELECTION, -1, 0);
            If (Sel >= 0) And (Sel <= 15) Then CfgClr := Sel;
            ApplySettings; SaveSettings;
            SetDeskColor;
            If Desk <> 0 Then Dummy := WinInvalidateRect(Desk, 0, 1);
          End;
  End;
End;

Procedure NbCommand(Id : LongInt);
Var Sel : LongInt; M : Array[0..3] Of LongInt; Vb : Array[0..31] Of LongInt; S : String;
Begin
  If NbKind = 2 Then
  Begin
    CountryCommand(Id);
    Exit;
  End;
  If NbKind = 3 Then
  Begin
    PgCommand(Id);
    Exit;
  End;
  Case Id Of
    310 :
      Begin
        Sel := WinSendMsg(WinWindowFromID(NbClient, 300), LM_QUERYSELECTION, -1, 0);
        If (Sel >= 0) And (Sel < NbModeN) Then ApplyResolution(NbMW[Sel], NbMH[Sel], NbMB[Sel]);
      End;
    311 :
      Begin
        M[0] := 640; M[1] := 480; M[2] := 4;
        Dummy := WinQueryScreenMode(LongInt(@M));
        NbSelectMode(M[0], M[1], M[2]);
      End;
    312 :
      Begin
        { par defaut : 640 x 480 en memoire lineaire (32, sinon 16 bits par
          pel), sinon les plans du VGA ; le dernier mode present l'emporte }
        NbSelectMode(640, 480, 4);
        NbSelectMode(640, 480, 16);
        NbSelectMode(640, 480, 32);
      End;
    470, 471 :
      Begin
        If Id = 470 Then
        Begin
          CfgDbl := UndoDbl; CfgSpeed := UndoSpeed;
        End
        Else
        Begin
          CfgDbl := 500; CfgSpeed := 3;
        End;
        ApplySettings; SaveSettings;
        NbBuild;
      End;
    472 : ShowMsg('Double clic : faites glisser le curseur, puis double-cliquez dans la zone d''essai (elle change ' +
                  'de couleur si le double clic est reconnu). Vitesse de d'#130'placement : distance parcourue par le ' +
                  'pointeur pour un m'#136'me mouvement de la souris.', 'Aide - Souris', MB_OK Or MB_INFORMATION);
    461 :
      Begin
        Vb[0] := 0;
        Dummy := WinQueryWindowText(WinWindowFromID(NbClient, 460), 40, LongInt(@Vb));
        S := GetZ(LongInt(@Vb));
        If S <> '' Then
        Begin
          MouseTitle := S;
          SaveSettings;
          Dummy := WinSetWindowText(WinQueryWindow(NbClient, QW_PARENT), Z(MouseTitle + ' - Param'#138'tres'));
          Sel := FindView(VK_SETUP, '');
          If Sel >= 0 Then
          Begin
            Populate(Sel);
            Dummy := WinInvalidateRect(Vw(Sel)^.Client, 0, 1);
          End;
        End;
      End;
    313 :
      Begin
        Vb[0] := 0;
        If VioQueryVbe(LongInt(@Vb)) <> 0 Then
          S := 'Carte VESA (VBE ' + IStr((Vb[0] Shr 8) And 255) + '.' + IStr(Vb[0] And 255) + ') : ' +
               GetZ(LongInt(@Vb) + 8) + '. M'#130'moire vid'#130'o : ' + IStr(Vb[1]) + ' Ko. ' + IStr(NbModeN) +
               ' r'#130'solutions (VGA et VESA '#133' m'#130'moire lin'#130'aire, 256 '#133' 16 777 216 couleurs).'
        Else S := 'Carte VGA sans BIOS VESA : 640 x 480 x 16 couleurs.';
        ShowMsg(S, 'Capacit'#130's de l'''#130'cran', MB_OK Or MB_INFORMATION);
      End;
  End;
End;

{ valeur choisie sur le curseur K }
Procedure SlCommit(K : LongInt);
Begin
  Case SlId[K] Of
    400 : CfgDbl := DblSlide[SlVal[K]];
    401 : CfgSpeed := SlVal[K];
    440 : CfgCometLen := SlVal[K] + 1;
  End;
  ApplySettings; SaveSettings;
End;

Procedure SlSet(K, V : LongInt; Commit : Boolean);
Begin
  V := MaxI(0, MinI(SlCnt[K] - 1, V));
  If V <> SlVal[K] Then
  Begin
    SlVal[K] := V;
    Dummy := WinInvalidateRect(NbClient, 0, 1);
  End;
  If Commit Then SlCommit(K);
End;

{ graduation la plus proche de x (client) sur le curseur K }
Function SlFromX(K, X : LongInt) : LongInt;
Var X1 : LongInt;
Begin
  X1 := 40 + SlX[K] + 4;
  SlFromX := ((X - X1) * (SlCnt[K] - 1) + (SlW[K] - 8) Div 2) Div MaxI(1, SlW[K] - 8);
End;

{ clic sur un curseur (vrai si traite) }
Function SlClick(X, Y, H : LongInt) : Boolean;
Var K, X1, X2, Yc : LongInt;
Begin
  SlClick := False;
  For K := 0 To SlN - 1 Do
  Begin
    X1 := 40 + SlX[K]; X2 := X1 + SlW[K]; Yc := SlAxis(K, H);
    If (Y >= Yc - 12) And (Y <= Yc + 12) Then
    Begin
      If (X >= X1 - 4) And (X <= X2 + 4) Then
      Begin
        SlDrag := K;
        SlSet(K, SlFromX(K, X), False);
        Dummy := WinSetCapture(HWND_DESKTOP, NbClient);
        SlClick := True;
      End
      Else If (X >= X2 + 6) And (X <= X2 + 18) Then
      Begin
        SlSet(K, SlVal[K] - 1, True);
        SlClick := True;
      End
      Else If (X >= X2 + 19) And (X <= X2 + 31) Then
      Begin
        SlSet(K, SlVal[K] + 1, True);
        SlClick := True;
      End;
    End;
  End;
End;

Function NotebookProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var V, X, Y, K, X1, Y1, X2, Y2, Fs, Vk : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  NotebookProc := 0;
  V := ViewOf(H);
  If (V < 0) And (Msg = WM_CREATE) And (Creating >= 0) Then
  Begin
    Vw(Creating)^.Client := H;
    NbClient := H; NbN := 0;
    Exit;
  End;
  Case Msg Of
    WM_SIZE : If NbN = 0 Then NbBuild;
    WM_LANGRELOAD : NbBuild;
    WM_PAINT : NbPaint(H);
    WM_BUTTON1DOWN :
      Begin
        NotebookProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
        X := S16(Mp1); Y := S16(Mp1 Shr 16);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        If SlClick(X, Y, Rc[3]) Then
        Begin
          NotebookProc := 1;
          Exit;
        End;
        For K := 0 To TabCnt - 1 Do
        Begin
          TabRect(K, Rc[2], Rc[3], X1, Y1, X2, Y2);
          If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) Then NbSelect(K);
        End;
        NotebookProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        If (SlDrag >= 0) And (SlDrag < SlN) Then SlSet(SlDrag, SlFromX(SlDrag, S16(Mp1)), False);
        NotebookProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1UP :
      Begin
        If (SlDrag >= 0) And (SlDrag < SlN) Then
        Begin
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
          SlSet(SlDrag, SlFromX(SlDrag, S16(Mp1)), True);
        End;
        SlDrag := -1;
        NotebookProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        { zone d'essai du double clic }
        X := S16(Mp1); Y := S16(Mp1 Shr 16);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        TestRect(Rc[3], X1, Y1, X2, Y2);
        If (NbKind = 1) And (NbTab = 0) And (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) Then
        Begin
          TestOn := 1 - TestOn;
          Dummy := WinInvalidateRect(H, 0, 1);
        End;
        NotebookProc := 1;
      End;
    WM_CONTROL : NbControl(Lo16(Mp1), Hi16(Mp1));
    WM_DRAWITEM :
      { liste des pays : drapeau devant le texte (OWNERITEM : hps en +4,
        rclItem en +24, idItem en +40) ; PMWIN ecrit le texte apres }
      If (NbKind = 2) And (Lo16(Mp1) = 500) Then
      Begin
        X := RdL(Mp2 + 24); Y := RdL(Mp2 + 28);
        DrawFlag(RdL(Mp2 + 4), X + 4, Y + 2, RdL(Mp2 + 40));
        WrL(Mp2 + 24, X + 28);
      End;
    WM_COMMAND : NbCommand(Lo16(Mp1));
    WM_CHAR :
      Begin
        Fs := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fs And KC_KEYUP) = 0) And ((Fs And KC_VIRTUALKEY) <> 0) And (Vk = VK_PAGEDOWN) Then
          NbSelect((NbTab + 1) Mod TabCnt)
        Else If ((Fs And KC_KEYUP) = 0) And ((Fs And KC_VIRTUALKEY) <> 0) And (Vk = VK_PAGEUP) Then
          NbSelect((NbTab + TabCnt - 1) Mod TabCnt)
        Else If ((Fs And KC_KEYUP) = 0) And ((Fs And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) And (V >= 0) Then
        Begin
          PgFlush;
          CloseView(V);
        End
        Else NotebookProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      If V >= 0 Then
      Begin
        PgFlush;
        PgShown := 0;
        NbN := 0; NbClient := 0;
        CloseView(V);
      End;
    WM_DESTROY :
      Begin
        PgShown := 0;
        NbN := 0; NbClient := 0;
      End;
  Else
    NotebookProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ carnet Kind (0 : Systeme, 1 : Souris, 2 : Pays, 3 : objet programme,
  reglages dans Pg*) ; un seul carnet ouvert a la fois }
Procedure OpenNb(Kind, Tab : LongInt);
Var V, K : LongInt; P, T : String;
Begin
  If Kind = 1 Then P := 'SOURIS' Else If Kind = 2 Then P := 'PAYS' Else If Kind = 3 Then P := 'PGM' Else P := '';
  V := FindView(VK_NOTE, P);
  If V >= 0 Then
  Begin
    ActivateView(V);
    NbSelect(Tab);
    Exit;
  End;
  For K := 0 To 3 Do
  Begin
    If K = 0 Then T := '' Else If K = 1 Then T := 'SOURIS' Else If K = 2 Then T := 'PAYS' Else T := 'PGM';
    If T <> P Then
    Begin
      V := FindView(VK_NOTE, T);
      If V >= 0 Then
      Begin
        { carnet d'un objet programme : ses valeurs sont gardees }
        If K = 3 Then
        Begin
          PgFlush;
          PgShown := 0;
        End;
        CloseView(V);
      End;
    End;
  End;
  If Kind = 1 Then T := MouseTitle + ' - Param'#138'tres' Else If Kind = 2 Then T := CountryTitle + ' - Param'#138'tres'
  Else If Kind = 3 Then T := Copy(PgTitle, 1, 100) + ' - Param'#138'tres'
  Else T := 'Syst'#138'me - Param'#138'tres';
  V := NewView(VK_NOTE, P, T);
  If V < 0 Then Exit;
  NbKind := Kind; NbTab := Tab; NbN := 0; SlN := 0; GbN := 0; SlDrag := -1; TestOn := 0;
  UndoDbl := CfgDbl; UndoSpeed := CfgSpeed;
  For K := 0 To 6 Do UndoN[K] := NatN[K];
  For K := 0 To 7 Do UndoS[K] := NatS[K];
  If Not OpenFrame(V, 'WPNotebook', FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON, MaxI(0, (ScrW - 500) Div 2),
                   MaxI(0, (ScrH - 440) Div 2), 500, 440) Then Exit;
  If NbN = 0 Then NbBuild;
End;

Procedure OpenNotebook(Tab : LongInt);
Begin
  OpenNb(0, Tab);
End;

{ --- logo du demarrage --- }
Function LogoProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  LogoProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, LongInt(@Rc));
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKBLUE);
        FBox(Hps, 4, 4, Rc[2] - 5, Rc[3] - 5, CLR_DARKBLUE, CLR_WHITE);
        FBox(Hps, 30, 60, 110, 140, CLR_RED, CLR_WHITE);
        FBox(Hps, 50, 80, 90, 120, CLR_DARKBLUE, CLR_WHITE);
        GText(Hps, 130, 110, 'OS/2-0', CLR_WHITE, CLR_DARKBLUE);
        GText(Hps, 130, 86, 'Workplace Shell', CLR_YELLOW, CLR_DARKBLUE);
        GText(Hps, 130, 62, 'version 0.1', CLR_WHITE, CLR_DARKBLUE);
        Dummy := WinEndPaint(Hps);
      End;
    WM_TIMER, WM_BUTTON1DOWN, WM_CHAR :
      Begin
        Dummy := WinStopTimer(Hab, H, 7);
        Dummy := WinDestroyWindow(H);
        LogoH := 0;
        LogoProc := 1;
      End;
  Else
    LogoProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ShowLogo;
Begin
  If CfgLogo = 0 Then Exit;
  LogoH := WinCreateWindow(HWND_DESKTOP, Z('WPLogo'), Z2('Logo'), WS_VISIBLE, (ScrW - 320) Div 2, (ScrH - 200) Div 2,
                           320, 200, 0, HWND_TOP, 9, 0, 0);
  If (LogoH <> 0) And (CfgLogo > 0) Then Dummy := WinStartTimer(Hab, LogoH, 7, CfgLogo * 1000);
  If LogoH <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, LogoH);
End;

{ un programme s'est arrete sur une exception (KrnTaskCtl 21) : boite
  SYS3175, comme OS/2 (sans elle, un programme de PM disparaissait sans
  message : l'ecran du noyau est cache par PM) }
Var TrapSeen : LongInt;
    TrapTxt : Array[0..299] Of Byte;

Procedure CheckTrap;
Var N : LongInt;
Begin
  N := KTrapCtl(21, LongInt(@TrapTxt), 300, 0);
  If N = TrapSeen Then Exit;
  TrapSeen := N;
  Dummy := WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, LongInt(@TrapTxt), Z2('SYS3175'), 0,
                         MB_OK Or MB_ERROR Or MB_MOVEABLE);
End;

Function ViewProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var V, K, X, Y, Dx, Dy, Sc, Hw : LongInt; Pt : Array[0..1] Of LongInt;
Begin
  ViewProc := 0;
  If (Msg = WM_TIMER) And ((Mp1 And $FFFF) = 11) Then
  Begin
    CheckTrap;
    BanPoll;
    Exit;
  End;
  If (Msg = WM_TIMER) And ((Mp1 And $FFFF) = 12) Then
  Begin
    SasPoll;
    Exit;
  End;
  V := ViewOf(H);
  If (V < 0) And (Msg = WM_CREATE) And (Creating >= 0) Then
  Begin
    Vw(Creating)^.Client := H;
    V := Creating;
  End;
  If V < 0 Then
  Begin
    ViewProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    Exit;
  End;
  Case Msg Of
    WM_SETFOCUS :
      If Lo16(Mp2) <> 0 Then
      Begin
        Inc(Stamp);
        Vw(V)^.Stamp := Stamp;
      End;
    WM_PAINT : PaintView(V);
    WM_SYSVALUECHANGED :
      { taille de l'ecran changee par l'hote (VirtualBox) : le bureau suit }
      If (H = Desk) And (Mp1 = 20) Then ScreenResized;
    WM_SIZE :
      If Vw(V)^.Kind <> VK_DESK Then
      Begin
        Layout(V);
        UpdScroll(V);
        Dummy := WinInvalidateRect(H, 0, 1);
      End;
    WM_ACTIVATE :
      { le bureau reste sous les autres fenetres }
      If (Vw(V)^.Kind = VK_DESK) And (Lo16(Mp1) <> 0) Then
        Dummy := WinSetWindowPos(H, HWND_BOTTOM, 0, 0, 0, 0, SWP_ZORDER);
    WM_BUTTON1DOWN :
      If InBanner(V, S16(Mp1 Shr 16)) Then
      Begin
        { banderole des trophees : statistiques detaillees }
        Dummy := WinDefWindowProc(H, Msg, Mp1, Mp2);
        If FileExists(GameStatPath) Then RunPm(GameStatPath, '');
        ViewProc := 1;
      End
      Else
      Begin
        If Vw(V)^.Kind = VK_DESK Then Dummy := WinSetFocus(HWND_DESKTOP, H)
        Else ViewProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
        X := S16(Mp1); Y := S16(Mp1 Shr 16);
        K := HitItem(V, X, Y);
        { Ctrl+clic : ajouter au choix ou en retirer ; clic sur un objet deja
          choisi : le choix reste (pour le glisser) }
        If ((Hi16(Mp2) And KC_CTRL) <> 0) And (K >= 0) Then ToggleItem(V, K)
        Else If (K < 0) Or Not IsSel(K) Then SelectItem(V, K)
        Else
        Begin
          InvalItem(Vw(V)^.Sel);
          Vw(V)^.Sel := K;
          InvalItem(K);
          PendSingle := K;
        End;
        { correspondances (carnet Souris) : Maj + clic du bouton 1 = menu }
        If (CfgMapMenu <> 0) And ((Hi16(Mp2) And KC_SHIFT) <> 0) Then
        Begin
          ContextMenu(V, K, X, Y);
          ViewProc := 1;
          Exit;
        End;
        If (K >= 0) And (Vw(V)^.Kind = VK_DESK) Then
        Begin
          DragItem := K; DragX0 := X; DragY0 := Y; DragIX := It(K)^.X; DragITop := It(K)^.Top; Dragging := 0;
          Dummy := WinSetCapture(HWND_DESKTOP, H);
        End
        Else If K >= 0 Then
        Begin
          { dossier : glisser avec le bouton 1 }
          DSrc := K; DActive := 1;
          Pt[0] := X; Pt[1] := Y;
          Dummy := WinMapWindowPoints(H, HWND_DESKTOP, LongInt(@Pt), 1);
          DX0 := Pt[0]; DY0 := Pt[1];
          Dummy := WinSetCapture(HWND_DESKTOP, H);
        End;
        ViewProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        If (DragItem >= 0) And (It(DragItem)^.View = V) Then
        Begin
          X := S16(Mp1); Y := S16(Mp1 Shr 16);
          Dx := X - DragX0; Dy := Y - DragY0;
          If (Dragging = 0) And (AbsI(Dx) + AbsI(Dy) > DragMin) Then Dragging := 1;
          If Dragging <> 0 Then
          Begin
            InvalItem(DragItem);
            It(DragItem)^.X := MaxI(0, MinI(ScrW - CW, DragIX + Dx));
            It(DragItem)^.Top := MaxI(0, MinI(ScrH - CH, DragITop - Dy));
            InvalItem(DragItem);
          End;
        End;
        ViewProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1UP :
      Begin
        { clic sans glisser sur un objet d'un choix multiple : lui seul }
        If PendSingle >= 0 Then
        Begin
          Pt[0] := S16(Mp1); Pt[1] := S16(Mp1 Shr 16);
          Dummy := WinMapWindowPoints(H, HWND_DESKTOP, LongInt(@Pt), 1);
          If ((DragItem >= 0) And (Dragging = 0)) Or
             ((DragItem < 0) And (DActive <> 0) And (AbsI(Pt[0] - DX0) + AbsI(Pt[1] - DY0) <= DragMin)) Then
            If It(PendSingle)^.Use <> 0 Then SelectItem(V, PendSingle);
          PendSingle := -1;
        End;
        If DragItem >= 0 Then
        Begin
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
          K := DragItem;
          DragItem := -1;
          If Dragging <> 0 Then
          Begin
            { lache hors du bureau (sur un dossier) : glisser-deposer }
            Pt[0] := S16(Mp1); Pt[1] := S16(Mp1 Shr 16);
            Dummy := WinMapWindowPoints(H, HWND_DESKTOP, LongInt(@Pt), 1);
            Hw := WinWindowFromPoint(HWND_DESKTOP, LongInt(@Pt), 1);
            If (Hw <> 0) And (Hw <> H) And (ViewOf(Hw) <> V) Then
            Begin
              It(K)^.X := DragIX; It(K)^.Top := DragITop;
              Dummy := WinInvalidateRect(H, 0, 1);
              DSrc := K;
              DropAt(Pt[0], Pt[1], Hi16(Mp2));
            End
            Else SavePos(K);
          End;
          Dragging := 0;
        End
        Else If DActive <> 0 Then
        Begin
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
          DActive := 0;
          Pt[0] := S16(Mp1); Pt[1] := S16(Mp1 Shr 16);
          Dummy := WinMapWindowPoints(H, HWND_DESKTOP, LongInt(@Pt), 1);
          If (AbsI(Pt[0] - DX0) + AbsI(Pt[1] - DY0) > DragMin) And (DSrc >= 0) Then DropAt(Pt[0], Pt[1], Hi16(Mp2));
          DSrc := -1;
        End;
        ViewProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      If InBanner(V, S16(Mp1 Shr 16)) Then ViewProc := 1
      Else
      Begin
        X := S16(Mp1); Y := S16(Mp1 Shr 16);
        DragItem := -1; Dragging := 0;
        { un double-clic n'est jamais un glisser }
        DActive := 0; DSrc := -1;
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        K := HitItem(V, X, Y);
        SelectItem(V, K);
        If K >= 0 Then OpenItem(K)
        Else If (CfgMapList = 1) And (Vw(V)^.Kind = VK_DESK) Then OpenWinList;
        ViewProc := 1;
      End;
    WM_BUTTON2DOWN :
      If InBanner(V, S16(Mp1 Shr 16)) Then
      Begin
        Dummy := WinDefWindowProc(H, Msg, Mp1, Mp2);
        NoMenu := 0;
        ViewProc := 1;
      End
      Else
      Begin
        If Vw(V)^.Kind = VK_DESK Then Dummy := WinSetFocus(HWND_DESKTOP, H)
        Else Dummy := WinDefWindowProc(H, Msg, Mp1, Mp2);
        { glisser avec le bouton 2 (comme le Workplace Shell) }
        X := S16(Mp1); Y := S16(Mp1 Shr 16);
        K := HitItem(V, X, Y);
        NoMenu := 0;
        { correspondances : glisser avec le bouton 1 seulement }
        If (K >= 0) And (CfgMapDrag = 0) Then
        Begin
          DSrc := K; DActive := 2;
          Pt[0] := X; Pt[1] := Y;
          Dummy := WinMapWindowPoints(H, HWND_DESKTOP, LongInt(@Pt), 1);
          DX0 := Pt[0]; DY0 := Pt[1];
          Dummy := WinSetCapture(HWND_DESKTOP, H);
        End;
        ViewProc := 1;
      End;
    WM_BUTTON2UP :
      Begin
        If DActive = 2 Then
        Begin
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
          DActive := 0;
          Pt[0] := S16(Mp1); Pt[1] := S16(Mp1 Shr 16);
          Dummy := WinMapWindowPoints(H, HWND_DESKTOP, LongInt(@Pt), 1);
          If (AbsI(Pt[0] - DX0) + AbsI(Pt[1] - DY0) > DragMin) And (DSrc >= 0) Then
          Begin
            NoMenu := 1;
            DropAt(Pt[0], Pt[1], Hi16(Mp2));
          End;
          DSrc := -1;
        End;
        ViewProc := 1;
      End;
    WM_BUTTON3CLICK :
      Begin
        { correspondances : liste des fenetres }
        If CfgMapList = 0 Then OpenWinList;
        ViewProc := 1;
      End;
    WM_BUTTON2CLICK :
      Begin
        If (NoMenu = 0) And (CfgMapMenu = 0) And InBanner(V, S16(Mp1 Shr 16)) Then
          BanMenu(V, S16(Mp1), S16(Mp1 Shr 16))
        Else If (NoMenu = 0) And (CfgMapMenu = 0) Then
        Begin
          X := S16(Mp1); Y := S16(Mp1 Shr 16);
          K := HitItem(V, X, Y);
          If (K >= 0) And Not IsSel(K) Then SelectItem(V, K);
          ContextMenu(V, K, X, Y);
        End;
        NoMenu := 0;
        ViewProc := 1;
      End;
    WM_COMMAND : Command(V, Lo16(Mp1));
    WM_REQUEST : If Vw(V)^.Kind = VK_DESK Then DoRequest(Mp1);
    WM_CHAR :
      If ViewKey(V, Mp1, Mp2) Then ViewProc := 1
      Else ViewProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_VSCROLL :
      If Vw(V)^.Kind = VK_DESK Then ViewProc := 1   { molette : le bureau ne defile pas }
      Else
      Begin
        Sc := Hi16(Mp2);
        Hw := Vw(V)^.Top;
        Case Sc Of
          SB_LINEUP : Vw(V)^.Top := Vw(V)^.Top - 16;
          SB_LINEDOWN : Vw(V)^.Top := Vw(V)^.Top + 16;
          SB_PAGEUP : Vw(V)^.Top := Vw(V)^.Top - ClientH(V);
          SB_PAGEDOWN : Vw(V)^.Top := Vw(V)^.Top + ClientH(V);
          SB_SLIDERTRACK, SB_SLIDERPOSITION : Vw(V)^.Top := S16(Mp2);
        End;
        UpdScroll(V);
        ScrollView(V, Hw);
      End;
    WM_SYSCOMMAND :
      If (Vw(V)^.Kind = VK_DESK) And (Lo16(Mp1) = SC_CLOSE) Then Shutdown
      Else ViewProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE :
      If Vw(V)^.Kind = VK_DESK Then Shutdown Else CloseView(V);
  Else
    ViewProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ visionneuse et liste des fenetres : une liste dans le client }
Function ListProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var V, Fs, Vk : LongInt;
Begin
  ListProc := 0;
  V := ViewOf(H);
  If (V < 0) And (Msg = WM_CREATE) And (Creating >= 0) Then
  Begin
    V := Creating;
    Vw(V)^.Client := H;
    Vw(V)^.List := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE, 0, 0, 100, 100, H, HWND_TOP, 1, 0, 0);
    Exit;
  End;
  If V < 0 Then
  Begin
    ListProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    Exit;
  End;
  Case Msg Of
    WM_SIZE :
      If Vw(V)^.List <> 0 Then
        Dummy := WinSetWindowPos(Vw(V)^.List, 0, 0, 0, Lo16(Mp2), Hi16(Mp2), SWP_SIZE Or SWP_MOVE);
    WM_CONTROL :
      If (Hi16(Mp1) = LN_ENTER) And (Vw(V)^.Kind = VK_LIST) Then WinListChoose(V);
    WM_CHAR :
      Begin
        Fs := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fs And KC_KEYUP) = 0) And ((Fs And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then CloseView(V)
        Else If ((Fs And KC_KEYUP) = 0) And ((Fs And KC_VIRTUALKEY) <> 0) And
                ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) And (Vw(V)^.Kind = VK_LIST) Then WinListChoose(V)
        Else ListProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : CloseView(V);
    WM_PAINT : ListProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    ListProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

{ programme de PM (jeux, Audio numerique) : il s'execute dans la session
  de Presentation Manager, en meme temps que le bureau }
Procedure RunPm(P, Params : String);
Var Res : Array[0..1] Of LongInt; Rc : LongInt;
Begin
  { arguments : programme, nul, parametres, nul, nul }
  PutZ(LongInt(@ArgBuf), P);
  PutZ(LongInt(@ArgBuf) + Length(P) + 1, Params);
  WrB(LongInt(@ArgBuf) + Length(P) + Length(Params) + 2, 0);
  PutZ(LongInt(@NameZ2), P);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), LongInt(@NameZ2));
  If Rc <> 0 Then
    ShowMsg('SYS1041: Impossible de lancer ' + P + ' (erreur ' + IStr(Rc) + ').', 'Bureau', MB_OK Or MB_ERROR);
End;

{ LaunchPad : programme de PM lance en arriere-plan dans la session de
  Presentation Manager (il s'execute en meme temps que le bureau) }
Procedure StartLaunchPad;
Var Res : Array[0..1] Of LongInt; P : String;
Begin
  If PrfStr('PMSHELL', 'LAUNCHPAD') = '0' Then Exit;
  P := 'C:\LAUNCHPD.EXE';
  If Not FileExists(P) Then Exit;
  PutZ(LongInt(@ArgBuf), P);
  WrB(LongInt(@ArgBuf) + Length(P) + 1, 0);
  WrB(LongInt(@ArgBuf) + Length(P) + 2, 0);
  PutZ(LongInt(@NameZ2), P);
  Res[0] := 0; Res[1] := 0;
  Dummy := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), LongInt(@NameZ2));
End;

{ resolution "LxHxB" (largeur, hauteur, bits par pel) ; faux si la
  chaine n'est pas valable }
Function ParseRes(S : String; Var W, H, B : LongInt) : Boolean;
Var P, C : LongInt;
Begin
  ParseRes := False;
  S := UpStr(S);
  P := Pos('X', S);
  If P < 2 Then Exit;
  Val(Copy(S, 1, P - 1), W, C);
  If C <> 0 Then Exit;
  S := Copy(S, P + 1, 255);
  P := Pos('X', S);
  If P < 2 Then Exit;
  Val(Copy(S, 1, P - 1), H, C);
  If C <> 0 Then Exit;
  Val(Copy(S, P + 1, 255), B, C);
  If C <> 0 Then Exit;
  ParseRes := (W >= 320) And (H >= 200) And (B >= 1);
End;

{ resolution de l'ecran : OS2.INI (PM_Display, RESOLUTION), sinon
  SET PMRESOLUTION=1024x768x16 dans CONFIG.SYS ; appliquee par PMWIN a
  la premiere file de messages (WINSETSCREENMODE) }
Procedure InitResolution;
Var S : String; W, H, B : LongInt;
Begin
  S := PrfStr('PM_Display', 'RESOLUTION');
  If S = '' Then S := GetEnvS('PMRESOLUTION');
  If ParseRes(S, W, H, B) Then Dummy := WinSetScreenMode(W, H, B);
End;

{ STARTUP.CMD : comme sous OS/2, apres l'ouverture du bureau, dans une
  session d'arriere-plan (un programme de PM qu'il lance rejoint le
  bureau) }
Procedure StartupCmd;
Var Res : Array[0..1] Of LongInt; S, D, Prm : String; K, Ses, Rc : LongInt;
Begin
  S := '';
  If FileExists('C:\STARTUP.CMD') Then S := 'C:\STARTUP.CMD'
  Else If FileExists('D:\STARTUP.CMD') Then S := 'D:\STARTUP.CMD';
  If S = '' Then Exit;
  D := DirOf(S);
  If (Length(D) >= 2) And (D[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(D[1])) - 64);
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  Dummy := DosSetCurrentDir(Z(D));
  Prm := '/C ' + S;
  PutZ(LongInt(@ArgBuf), Comspec);
  K := Length(Comspec) + 1;
  PutZ(LongInt(@ArgBuf) + K, Prm);
  WrB(LongInt(@ArgBuf) + K + Length(Prm) + 1, 0);
  Ses := KSes(4, Z('STARTUP.CMD'), 0);
  If Ses < 0 Then Exit;
  Dummy := KSes(12, Ses, 0);
  PutZ(LongInt(@NameZ2), Comspec);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), LongInt(@NameZ2));
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, Ses, 0);
  End;
End;

BEGIN
  Creating := -1; MenuH := 0; Desk := 0; DragItem := -1; Dragging := 0; MenuItem := -1; MenuView := 0;
  ItemBuf := 0; ItemCap := 0; ViewBuf := 0; ViewCap := 0; EntBuf := 0; EntCap := 0;
  DSrc := -1; DActive := 0; NoMenu := 0; PendSingle := -1; ObjN := 0; RnReg := False; RnFr := 0;
  { bureau : C:\DESKTOP, ou D:\DESKTOP si C: est en lecture seule (CD-ROM) }
  Dummy := DosCreateDir(Z('C:\DESKTOP'), 0);
  If FileExists('C:\DESKTOP') Then DeskDir := 'C:\DESKTOP\'
  Else
  Begin
    Dummy := DosCreateDir(Z('D:\DESKTOP'), 0);
    DeskDir := 'D:\DESKTOP\';
  End;
  Grow(ItemBuf, ItemCap, SizeOf(TItem));
  Grow(ViewBuf, ViewCap, SizeOf(TView));
  ShieldOk := 0;
  Hab := WinInitialize(0);
  InitResolution;
  Hmq := WinCreateMsgQueue(Hab, 64);
  If Hmq = 0 Then
  Begin
    WriteLn('PMSHELL : Presentation Manager (PMWIN.DLL) ne peut pas d'#130'marrer.');
    Halt(1);
  End;
  LoadSettings;
  { langue du bureau : SET LANGUAGE= }
  LangApply(CurLang);
  CountryLoad;
  NetRestore;
  SetDeskColor;
  ScrW := WinQuerySysValue(HWND_DESKTOP, 20); ScrH := WinQuerySysValue(HWND_DESKTOP, 21);
  If ScrW <= 0 Then ScrW := 640;
  If ScrH <= 0 Then ScrH := 480;
  Dummy := WinRegisterClass(Hab, Z('WPDesktop'), LongInt(@ViewProc), 0, 8);
  Dummy := WinRegisterClass(Hab, Z('WPFolder'), LongInt(@ViewProc), 0, 8);
  Dummy := WinRegisterClass(Hab, Z('WPView'), LongInt(@ListProc), 0, 8);
  Dummy := WinRegisterClass(Hab, Z('WPList'), LongInt(@ListProc), 0, 8);
  Dummy := WinRegisterClass(Hab, Z('WPNotebook'), LongInt(@NotebookProc), 0, 8);
  Dummy := WinRegisterClass(Hab, Z('WPLogo'), LongInt(@LogoProc), 0, 8);
  { bureau : fenetre de tout l'ecran, sous les autres }
  I := NewView(VK_DESK, '', 'Bureau');
  Creating := I;
  Desk := WinCreateWindow(HWND_DESKTOP, Z('WPDesktop'), Z2('Bureau'), WS_VISIBLE, 0, 0, ScrW, ScrH, 0, HWND_BOTTOM, 1, 0, 0);
  Creating := -1;
  Vw(I)^.Client := Desk; Vw(I)^.Frame := 0;
  Populate(I);
  Vw(I)^.Sel := -1;
  For I2 := 0 To ItemCap - 1 Do
    If (It(I2)^.Use <> 0) And (It(I2)^.View = I) And (Vw(I)^.Sel < 0) Then Vw(I)^.Sel := I2;
  Dummy := WinSetFocus(HWND_DESKTOP, Desk);
  Dummy := WinInvalidateRect(HWND_DESKTOP, 0, 1);
  PrfSet('PMSHELL', 'HWND', IStr(Desk));
  { exceptions des programmes : verifiees chaque seconde }
  TrapSeen := KTrapCtl(21, 0, 0, 0);
  Dummy := WinStartTimer(Hab, Desk, 11, 1000);
  { Ctrl+Alt+Suppr : boite Securite d'OS/2 (au lieu du redemarrage) }
  Dummy := KSes(24, 1, 0);
  Dummy := WinStartTimer(Hab, Desk, 12, 200);
  ShowLogo;
  StartLaunchPad;
  StartupCmd;
  { boucle des messages (WM_QUIT est ignore : le bureau ne se termine pas) }
  Repeat
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Then Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Until False;
END.
