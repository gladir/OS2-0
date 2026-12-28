{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: APOCAL - L'Apocalypse des Smilings, jeu de tir a la premiere
                personne pour Presentation Manager : le pere Noel bleu et
                ses jouets a peinture contre les Smilings (27 niveaux en 3
                episodes, 7 armes a peinture, 7 sortes de Smilings).
}

{ L'Apocalypse des Smilings
  =========================
  "Quand le sourire devient une menace..."

  A quelques jours de Noel, une machine a repandre le bonheur, dans une
  usine de jouets, donne vie a des milliers de Smilings, petits bonshommes
  sourire qui veulent rendre tout le monde eternellement souriant. Le pere
  Noel bleu, dernier gardien de la liberte des emotions, decouvre qu'ils
  ne supportent pas la peinture multicolore : arme de son equipement de
  paintball (des jouets !), il traverse les installations pour detruire
  la machine a sourires.

  Jeu de tir a la premiere personne dans la tradition des jeux des annees
  1990, propre a OS2-Zero : moteur, niveaux, dessins, sons et musiques
  sont faits pour ce jeu (aucune image, carte ou son d'un autre jeu). Les
  Smilings sont ceux du jeu Les Smilings d'OS2-Zero (SMILINGS.PAS) : des
  bonshommes sourire ronds, gentils et rigolos. Pas de sang : de la
  peinture. Un seul fichier compile par OS2PC (APOCAL.EXE, dossier Jeux).

  Moteur
  ------
  Lancer de rayons sur une grille de 64 x 64 cases (une case = 1024
  unites), un rayon par colonne (parcours case par case, distances en
  virgule fixe, aucune virgule flottante pendant le jeu). Murs textures
  de 64 x 64, portes coulissantes au milieu de leur case (le rayon coupe
  le plan de la porte), murs secrets qui reculent (bloc partiel de la
  case), interrupteurs, sols et plafonds textures (projection ligne par
  ligne), ciel des cours exterieures, eclairage par piece (lampes qui
  vacillent) et brouillard (assombrissement par la distance). Sprites en
  panneaux (Smilings, objets, decor, billes de peinture) tries du plus
  loin au plus proche, caches colonne par colonne par le tampon de
  profondeur des murs.
  Palette de 256 couleurs : 16 teintes de 16 niveaux (couleur = teinte x 16
  + niveau) ; l'ombre est une table (niveau de lumiere, couleur) ; les
  teintes 11 a 14 changent selon l'episode (usine sarcelle, laboratoire
  rouge et gelee verte lumineuse, forteresse de pierre, feu et lave).
  Textures, Smilings, objets, armes et visage du pere Noel sont dessines
  par le programme au demarrage (formes, ombrages, contours).
  Peinture : un mur ou un sol touche recoit une copie de sa texture
  (reserve de 160 textures) ou l'eclaboussure est dessinee ; chaque
  Smiling a un masque de peinture de 32 x 32 applique a son dessin.

  Affichage et performance
  ------------------------
  La vue 3D est calculee dans une image en memoire puis recopiee par
  GpiDrawBits (seulement la vue ; la barre d'etat seulement quand elle
  change). GpiDrawBits coute surtout par point affiche (la voie rapide
  de PMGPI ne sait pas agrandir), d'ou le menu Options -> Taille de la vue
  (de 256 x 152 a 624 x 372) et Detail (bas : la vue est calculee a la
  moitie de la resolution puis doublee). La simulation avance a pas fixe
  (30 ms) independamment de l'affichage ; la minuterie rattrape les pas
  en retard. /PERF ecrit sur COM1 le temps du calcul et de la copie.
  Mesures dans QEMU (emulation TCG, niveau 1-1, 16 Smilings) : vue
  400 x 238 (taille 3, par defaut) 13 images/s (calcul 11 ms, copie
  63 ms) ; 480 x 286 : 9 images/s ; 560 x 334 : 6 images/s (copie
  120 ms). La copie domine : PMGPI traite chaque point (InClip, TgPut).

  Commandes
  ---------
  W ou fleche haut : avancer ; S ou fleche bas : reculer ; A / D : pas
  lateraux (Z Q S D sur un clavier AZERTY : les touches sont lues par leur
  code) ; fleches gauche / droite : tourner ; souris : regarder (clic dans
  la vue pour la capturer, Echap la rend) ; Ctrl ou bouton gauche : tirer ;
  R : recharger ; E ou Espace : ouvrir / activer ; Maj : courir ; 1 a 7 :
  armes ; C : couleur de la peinture ; Tab : carte ; P : pause ; F1 :
  aide ; F2 : sauvegarder ; F3 : charger ; F5 : sauvegarde rapide ; F9 :
  chargement rapide ; Echap : menu principal. F10 appartient au menu
  d'OS/2.

  Clavier : PM ne signale pas qu'une touche est relachee (KBDCALLS jette
  les relachements et le noyau ne garde pas l'etat des touches) : une
  touche est tenue tant que la repetition automatique arrive ; pendant la
  partie la repetition est rapide (KrnKbdCtl 9, 30 par seconde). Une
  touche tenue reste tenue tant qu'une autre touche (qui seule se repete)
  l'est. Maj et Ctrl sont lus par KrnKbdCtl 0. La souris et la manette
  n'ont pas ces limites.

  Manette (GAMEPAD.DLL, menu Manette) : stick gauche avancer / pas
  lateraux, stick droit ou croix gauche / droite tourner, croix haut /
  bas avancer / reculer, gachette droite ou A tirer, B ouvrir / activer,
  X recharger, LB / RB arme precedente / suivante, Y carte, Menu pause,
  Affichage couleur de la peinture, gachette gauche ou clic du stick
  gauche courir ; ecran titre et ecrans du jeu : croix ou stick haut / bas
  pour choisir, A pour valider, B pour revenir. Vibrations aux coups
  recus et aux tirs lourds.

  Regles
  ------
  Sante 100 % au depart (200 % au plus avec les bonus), armure 0 ;
  l'armure absorbe un tiers (manteau renforce) ou la moitie (manteau
  magique) des degats. Cles rouge, bleue, jaune (gardees jusqu'a la fin
  du niveau). Portes : simples (s'ouvrent et se referment seules), a
  cle, a interrupteur, temporisees (un interrupteur les ouvre quelques
  secondes), secretes (murs qui reculent), du gardien (ouvertes quand le
  chef est neutralise). Ascenseurs : une plaque jaune et noire ; E pour
  monter ou descendre (fondu, puis l'autre etage).
  Couleurs de peinture (touche C) : multicolore (normale), rouge (+50 %
  de degats), bleue (ralentit), jaune (desoriente), verte (immobilise un
  moment) ; les pots de pigment ramasses donnent 40 tirs de leur couleur.

  Armes : 1 Pinceau de combat (10, illimite), 2 Pistolet a peinture (15,
  billes), 3 Fusil a peinture (7 jets de 10, cartouches), 4 Mitraillette
  a peinture (12 par bille), 5 Lance-grenades chromatiques (150 sur la
  zone, grenades), 6 Canon a peinture liquide (25 par impulsion,
  reservoir), 7 Canon apocalypse multicolore (600, capsules).

  Smilings (resistance) : ordinaire 20, furieux 60, cracheur 80 (gelee
  collante qui ralentit), blinde 200 (la peinture glisse sur l'armure :
  moitie des degats), volant 100, multiplicateur 150 (fait naitre des
  Smilings ordinaires), Roi des Smilings 3000 ; chefs : le Premier
  gardien (blinde geant, 1200) et le Smiling supreme (multiplicateur
  geant, 2000). IA : repos, alerte, poursuite, attaque, douleur, recul,
  neutralise ; vue (champ de vision, lumiere) et bruit des tirs ;
  poursuite par un champ de distances (parcours en largeur depuis le
  joueur, recalcule regulierement) ; les Smilings ouvrent les portes
  simples.

  Niveaux
  -------
  27 niveaux (3 episodes de 9, dont un niveau secret par episode, atteint
  par une sortie secrete cachee dans un niveau de l'episode). Chaque niveau
  est fabrique au chargement a partir d'une graine fixe et de ses
  parametres (taille, cles, ascenseurs, zones dangereuses, salles, nuit,
  cours exterieures) : grille de 6 x 6 emplacements de 10 cases, salles
  (certaines doubles ou quadruples), arbre couvrant, couloirs qui ne se
  touchent jamais, chemin de l'entree a la sortie coupe par les portes a
  cle (chaque cle est placee avant sa porte, si possible dans une salle a
  l'ecart), portes a interrupteur et temporisees, boucles dans une meme
  zone, salles secretes (mur qui recule), sortie, sortie secrete, chefs
  (niveaux 8), machine a sourires (niveau 3-8). /TEST verifie par un
  parcours en largeur (cles, interrupteurs, ascenseurs, murs secrets) que
  chaque niveau peut etre fini et que chaque secret est atteignable.

  Modes : Campagne, Survie (vagues successives dans l'arene), Contre-la-
  montre (chaque niveau a un temps limite), Nettoyage integral (la sortie
  ne s'ouvre que quand tous les Smilings sont neutralises). Difficultes :
  Noel tranquille, Un sourire de trop, La guerre des sourires, L'enfer
  multicolore, Apocalypse absolue (les Smilings neutralises peuvent se
  relever).

  Son : bruitages fabriques par le programme (rires, pleurs, eclaboussures)
  et musique de Noel arrangee "rock" (airs du domaine public : Vive le vent,
  Deck the Halls, We Wish You a Merry Christmas, Mon beau sapin),
  synthetisees et melangees dans un flux de
  MDM.DLL (MDMSTREAM, MDMFEED) ; sans flux, les bruitages passent par
  MDMPLAY. Options -> Son et Options -> Musique.

  Fichiers : APOCAL.INI (options, dix meilleurs scores), APOCAL1.SAV a
  APOCAL8.SAV et APOCALQ.SAV (sauvegarde rapide), a cote de APOCAL.EXE.

  Parametres : /SEED:n, /NOSOUND, /NIVEAU:e-n (ex. /NIVEAU:2-5), /DIFF:n
  (1 a 5), /MODE:n (1 Campagne, 2 Survie, 3 Contre-la-montre, 4 Nettoyage),
  /ECRAN:n (0 titre, 1 partie, 2 carte, 3 fin de niveau, 4 fin d'episode,
  5 mort, 6 fiches des Smilings, 7 fiches des armes), /DIEU (invincible),
  /ARMES (toutes les armes), /VUE:n (taille de la vue 1 a 6),
  /POS:x,y,a (case de depart et direction en degres, avec /NIVEAU), /NOINI,
  /PERF (temps de rendu et de GpiDrawBits sur COM1), /TEST (essais sur
  COM1, derniere ligne "APOCAL /TEST : n essais, n OK, 0 ECHEC"), /BENCH
  (banc d'essai sans fenetre, sur COM1 : textures, images, fabrication
  des 28 niveaux, trois parties simulees avec une image tous les 4 pas,
  vues de 6 tailles ; temps en ms et empreinte de chaque resultat).

  Optimisations (demande 344) : OPTIMIZATION REGVAR,PEEPHOLE dans tout
  le programme (sauf les essais et le banc) et Register sur les petites
  routines (MinI, Clamp, Hash, CHue, TPut, CvP, CellOf...). Le rayon de
  chaque colonne trace le mur et le sol dans deux routines a part
  (WallCol, FloorCol) dont les boucles ont les registres ; un mur proche
  ombre sa colonne de texture une fois (ColLit) ; la division par FogDiv
  du sol est lue dans RowFog ; DrawSprite et l'arme lisent la rangee de
  l'image dans une table au lieu d'une division par point. Les images
  sont identiques (empreintes du banc).
}

Program APOCAL;

{$R-,S-,I-}
{ optimiseur d'OS2PC (demande 344) : variables dans EBX, ESI, EDI et
  optimisations a lucarne, dans tout le programme sauf les essais }
{$OPTIMIZATION REGVAR,PEEPHOLE}

Const
  { ---- Presentation Manager ---- }
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_SYSCOMMAND = $0021; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITMENU = $0033; WM_MENUEND = $0035;
  WM_INITDLG = $003B; WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
  MBID_YES = 6;
  SC_APPMENU = $8006;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = 5; VK_TAB = 6; VK_BACKTAB = 7; VK_NEWLINE = $08; VK_SHIFT = 9; VK_CTRL = $0A; VK_ALT = $0B;
  VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F4 = $23; VK_F5 = $24; VK_F9 = $28;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  { boites de dialogue (modeles construits en memoire) }
  FS_DLGBORDER = $80;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2; DT_WORDBREAK = $4000;
  ES_MARGIN = 8; ES_AUTOSCROLL = 4;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  CBS_DROPDOWNLIST = 4;
  DID_OK = 1; DID_CANCEL = 2;
  WCC_FRAME = 1; WCC_COMBO = 2; WCC_BUTTON = 3; WCC_STATIC = 5; WCC_ENTRY = 6; WCC_LIST = 7;

  { ---- commandes des menus ---- }
  CM_NEW = 101; CM_LOAD = 102; CM_SAVE = 103; CM_QSAVE = 104; CM_QLOAD = 105; CM_PAUSE = 106;
  CM_SCORES = 107; CM_QUIT = 108; CM_TITLE = 109; CM_RESTART = 110;
  CM_DIFF0 = 120;                              { 120..124 : difficulte }
  CM_SOUND = 130; CM_MUSIC = 131;
  CM_VIEW0 = 140;                              { 140..145 : taille de la vue }
  CM_DETAIL = 150;
  CM_SENS0 = 160;                              { 160..164 : sensibilite de la souris }
  CM_STORY = 301; CM_RULES = 302; CM_KEYS = 303; CM_SMIL = 304; CM_WEAP = 305; CM_ITEMS = 306; CM_ABOUT = 307;
  CM_MODES = 308;
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_LS = $100; GB_RS = $200;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 8000;

  { ---- fenetre ---- }
  BW = 624; BH = 420;                          { image de la fenetre }
  CWant = 624; CHWant = 420;
  HudY = 372; HudH = 48;                       { barre d'etat du jeu en bas }
  VAH = 372;                                   { hauteur de la zone de la vue }
  MaxVW = 624; MaxVH = 372;
  NViews = 6;
  ViewWT : Array[0..NViews - 1] Of LongInt = (256, 320, 400, 480, 560, 624);
  ViewHT : Array[0..NViews - 1] Of LongInt = (152, 190, 238, 286, 334, 372);

  { ---- monde ---- }
  MS = 64;                                     { carte de 64 x 64 cases }
  MCells = 4096;
  FU = 1024;                                   { unites par case }
  ANG = 4096;                                  { tour complet }
  StepMs = 30;                                 { pas de la simulation }
  SPS = 33;                                    { pas par seconde (environ) }
  PlaneL = 10640;                              { demi-largeur du plan de la camera (tan 33 degres x 16384) }
  { sortes de cases }
  MK_EMPTY = 0; MK_WALL = 1; MK_DOOR = 2; MK_SECRET = 3; MK_SWITCH = 4; MK_EXIT = 5; MK_SEXIT = 6;
  MK_MACHINE = 7;
  { drapeaux du sol }
  MF_HAZ = 1; MF_LIFT = 2; MF_SKY = 4; MF_SEEN = 8; MF_BLOCK = 16; MF_RES = 32; MF_KNOWN = 64;
  { portes : verrous }
  DL_NONE = 0; DL_RED = 1; DL_BLUE = 2; DL_YELLOW = 3; DL_SWITCH = 4; DL_BOSS = 5; DL_TIMED = 6;
  MaxDoor = 96;

  { ---- textures (64 x 64, par colonnes) ---- }
  NTex = 56;                                   { textures de base }
  NPool = 160;                                 { textures peintes }
  T_WALL0 = 0;                                 { 0..7 : murs de l'episode }
  T_CORR = 8; T_JAMB = 9;
  T_DOOR = 10; T_DOORR = 11; T_DOORB = 12; T_DOORY = 13; T_DOORS = 14; T_DOORG = 15; T_DOORT = 16;
  T_SWOFF = 17; T_SWON = 18; T_EXIT = 19; T_SEXIT = 20; T_LIFTW = 21; T_MACH = 22; T_MACHOFF = 23;
  T_FLOOR0 = 24;                               { 24..27 : sols }
  T_CEIL0 = 28;                                { 28..30 : plafonds }
  T_LAMPC = 31;                                { plafond a lampe }
  T_LIFTF = 32;                                { plaque d'ascenseur }
  T_HAZ0 = 33;                                 { 33..36 : zone dangereuse (4 images) }
  T_SECRW = 37;                                { mur secret (presque comme les autres) }
  T_EXITF = 38;                                { sol de la sortie }

  { ---- palette : 16 teintes x 16 niveaux ---- }
  H_GRAY = 0; H_YEL = 1; H_ORA = 2; H_RED = 3; H_PINK = 4; H_VIO = 5; H_BLUE = 6; H_TEAL = 7; H_GRN = 8;
  H_BRN = 9; H_SKIN = 10; H_E1 = 11; H_E2 = 12; H_E3 = 13; H_GLOW = 14; H_STEEL = 15;
  C_BLACK = 0; C_OUT = 1; C_WHITE = 15; C_OS2 = 12; C_OS2D = 8; C_OS2L = 14;

  { ---- son ---- }
  SndRate = 11025;
  OutRate = 44100;
  RingS = 8192;
  RingBytes = RingS * 16;
  SN_PAINT = 0; SN_BRUSH = 1; SN_SPRAY = 2; SN_GREN = 3; SN_SPLASH = 4; SN_BIGBOOM = 5; SN_LIQ = 6;
  SN_LAUGH = 7; SN_CRY = 8; SN_OUCH = 9; SN_PICK = 10; SN_KEY = 11; SN_DOOR = 12; SN_SWITCH = 13;
  SN_HURT = 14; SN_DIE = 15; SN_EXIT = 16; SN_SECRET = 17; SN_SPIT = 18; SN_SPARK = 19; SN_ROAR = 20;
  SN_LIFT = 21; SN_EMPTY = 22; SN_RELOAD = 23; SN_POWER = 24; SN_WEAPON = 25; SN_BOING = 26; SN_SUMMON = 27;
  SN_ALERT = 28; SN_DENY = 29;
  NSnd = 30;

  { ---- ecrans ---- }
  SC_TITLE = 0; SC_PLAY = 1; SC_INTER = 2; SC_EPEND = 3; SC_INFO = 4;
  { modes }
  GM_CAMP = 0; GM_SURV = 1; GM_TIME = 2; GM_CLEAN = 3;
  NModes = 4;
  NDiff = 5;

  ModeName : Array[0..NModes - 1] Of String[22] = ('Campagne', 'Survie', 'Contre-la-montre', 'Nettoyage int'#130'gral');
  DiffName : Array[0..NDiff - 1] Of String[24] = ('No'#137'l tranquille', 'Un sourire de trop', 'La guerre des sourires',
    'L''enfer multicolore', 'Apocalypse absolue');
  DiffDmg : Array[0..NDiff - 1] Of LongInt = (50, 75, 100, 150, 200);
  DiffEn : Array[0..NDiff - 1] Of LongInt = (50, 75, 100, 150, 200);
  DiffAmmo : Array[0..NDiff - 1] Of LongInt = (200, 150, 100, 75, 50);
  EpName : Array[0..2] Of String[26] = ('L''usine du bonheur', 'L''invasion chromatique', 'Le royaume des sourires');
  LevName : Array[0..26] Of String[28] = (
    'L''entrep'#147't des jouets', 'La cha'#140'ne de montage', 'La salle des emballages', 'Les bureaux d'#130'sert'#130's',
    'Le d'#130'p'#147't de peinture', 'La chambre froide', 'L''usine contamin'#130'e', 'Le premier gardien',
    'L''atelier secret',
    'Le laboratoire abandonn'#130, 'Les '#130'gouts multicolores', 'La centrale '#130'nerg'#130'tique',
    'Les tunnels contamin'#130's', 'Le centre de recherche', 'Le r'#130'acteur chromatique', 'Le complexe souterrain',
    'Le Smiling supr'#136'me', 'La dimension color'#130'e',
    'Les portes du royaume', 'La cit'#130' des sourires', 'Les catacombes', 'La prison du bonheur',
    'Le temple chromatique', 'La tour infernale', 'La forteresse royale', 'Le Roi des Smilings', 'Le No'#137'l interdit');
  { niveau (0..7) de chaque episode qui cache la sortie secrete }
  SecretFrom : Array[0..2] Of LongInt = (2, 4, 5);
  { parametres des niveaux : largeur et hauteur de la grille, cles, drapeaux }
  LF_HALLS = 1; LF_HAZ = 2; LF_DARK = 4; LF_SMALL = 8; LF_LIFTS = 16; LF_SKY = 32; LF_BOSS = 64; LF_SEXIT = 128;
  LF_COLD = 256; LF_MAZE = 512; LF_TREES = 1024;
  LvGW : Array[0..26] Of LongInt = (4, 5, 5, 5, 5, 5, 6, 5, 5,  5, 5, 6, 6, 6, 5, 6, 5, 5,  5, 6, 6, 6, 5, 5, 6, 5, 5);
  LvGH : Array[0..26] Of LongInt = (4, 4, 5, 5, 5, 5, 5, 5, 4,  4, 5, 5, 5, 5, 5, 6, 5, 5,  5, 5, 6, 5, 5, 6, 6, 5, 5);
  LvKeys : Array[0..26] Of LongInt = (0, 1, 2, 2, 2, 2, 3, 1, 2,  1, 2, 2, 2, 3, 3, 3, 1, 2,  1, 2, 2, 3, 3, 3, 3, 1, 2);
  LvFlags : Array[0..26] Of LongInt = (
    LF_HALLS, LF_HALLS Or LF_LIFTS, LF_SEXIT, LF_SMALL Or LF_DARK, LF_HAZ Or LF_LIFTS, LF_COLD Or LF_DARK,
    LF_HAZ Or LF_LIFTS Or LF_HALLS, LF_BOSS Or LF_HALLS, LF_LIFTS Or LF_HALLS Or LF_TREES,
    LF_DARK, LF_HAZ Or LF_MAZE, LF_LIFTS Or LF_HALLS, LF_HAZ Or LF_MAZE Or LF_DARK, LF_SEXIT Or LF_SMALL,
    LF_HAZ Or LF_HALLS, LF_LIFTS Or LF_DARK, LF_BOSS, LF_HALLS Or LF_HAZ,
    LF_SKY Or LF_HALLS, LF_SKY Or LF_HALLS Or LF_LIFTS, LF_MAZE Or LF_DARK Or LF_SMALL, LF_SMALL Or LF_LIFTS,
    LF_HALLS Or LF_HAZ, LF_LIFTS Or LF_HAZ Or LF_SEXIT, LF_HALLS Or LF_HAZ Or LF_DARK, LF_BOSS Or LF_HAZ,
    LF_SKY Or LF_TREES Or LF_HALLS);

  { ---- les Smilings ---- }
  NAType = 7;
  AT_ORD = 0; AT_FUR = 1; AT_SPIT = 2; AT_ARM = 3; AT_FLY = 4; AT_MULT = 5; AT_KING = 6;
  ATName : Array[0..NAType - 1] Of String[26] = ('Smiling ordinaire', 'Smiling furieux', 'Smiling cracheur',
    'Smiling blind'#130, 'Smiling volant', 'Smiling multiplicateur', 'Roi des Smilings');
  ATHp : Array[0..NAType - 1] Of LongInt = (20, 60, 80, 200, 100, 150, 3000);
  ATSpeed : Array[0..NAType - 1] Of LongInt = (40, 52, 34, 24, 48, 30, 42);
  ATScore : Array[0..NAType - 1] Of LongInt = (100, 250, 350, 500, 400, 750, 10000);
  ATRad : Array[0..NAType - 1] Of LongInt = (300, 300, 300, 330, 300, 320, 520);
  ATHt : Array[0..NAType - 1] Of LongInt = (760, 760, 760, 820, 700, 780, 1000);
  ATPain : Array[0..NAType - 1] Of LongInt = (70, 50, 55, 25, 45, 35, 8);   { chance de douleur (%) }
  ATMelee : Array[0..NAType - 1] Of LongInt = (6, 12, 6, 15, 0, 0, 25);
  ATHue : Array[0..NAType - 1] Of LongInt = (H_YEL, H_ORA, H_GRN, H_STEEL, H_YEL, H_VIO, H_ORA);
  ATHue2 : Array[0..NAType - 1] Of LongInt = (H_YEL, H_RED, H_GRN, H_YEL, H_YEL, H_VIO, H_YEL);
  NAF = 12;                                    { images par sorte de Smiling }
  AF_WALK = 0; AF_WORRY = 2; AF_SCARED = 4; AF_ATTACK = 6; AF_PAIN = 7; AF_FALL = 8; AF_DOWN = 9; AF_LAUGH = 10;
  AF_DOWN2 = 11;
  { etats }
  S_IDLE = 0; S_ALERT = 1; S_CHASE = 2; S_ATTACK = 3; S_PAIN = 4; S_RETREAT = 5; S_DEAD = 6;
  StName : Array[0..6] Of String[10] = ('repos', 'alerte', 'poursuite', 'attaque', 'douleur', 'recul', 'neutralis'#130);
  MaxAct = 192;

  { ---- armes ---- }
  NWeap = 7;
  WName : Array[1..NWeap] Of String[30] = ('Pinceau de combat', 'Pistolet '#133' peinture', 'Fusil '#133' peinture',
    'Mitraillette '#133' peinture', 'Lance-grenades chromatiques', 'Canon '#133' peinture liquide',
    'Canon apocalypse multicolore');
  WDmg : Array[1..NWeap] Of LongInt = (10, 15, 10, 12, 150, 25, 600);
  WAmmo : Array[1..NWeap] Of LongInt = (0, 1, 2, 1, 3, 4, 5);
  WMag : Array[1..NWeap] Of LongInt = (0, 12, 4, 40, 4, 0, 1);
  WRate : Array[1..NWeap] Of LongInt = (13, 8, 26, 3, 24, 3, 40);
  WReload : Array[1..NWeap] Of LongInt = (0, 30, 45, 40, 48, 0, 50);
  NAmmo = 5;
  AmName : Array[1..NAmmo] Of String[12] = ('billes', 'cartouches', 'grenades', 'peinture', 'capsules');
  AmMax : Array[1..NAmmo] Of LongInt = (200, 50, 30, 200, 10);

  { ---- objets ---- }
  IT_COOKIE = 0; IT_MILK = 1; IT_CHOCO = 2; IT_GIFT = 3; IT_COAT = 4; IT_MCOAT = 5; IT_BALLS = 6; IT_BALLBOX = 7;
  IT_TANK = 8; IT_SHELLS = 9; IT_GRENS = 10; IT_CAPS = 11; IT_SACK = 12; IT_STAR = 13; IT_HAT = 14; IT_CANE = 15;
  IT_GOGGLE = 16; IT_BOOTS = 17; IT_MAP = 18; IT_PIGR = 19; IT_PIGB = 20; IT_PIGY = 21; IT_PIGG = 22;
  IT_KEYR = 23; IT_KEYB = 24; IT_KEYY = 25; IT_W3 = 26; IT_W4 = 27; IT_W5 = 28; IT_W6 = 29; IT_W7 = 30;
  NItKind = 31;
  ItName : Array[0..NItKind - 1] Of String[28] = ('Biscuit de No'#137'l', 'Verre de lait', 'Bo'#140'te de chocolats',
    'Cadeau magique', 'Manteau renforc'#130, 'Manteau magique', 'Bo'#140'te de billes', 'Caisse de billes',
    'R'#130'servoir de peinture', 'Bo'#140'te de cartouches', 'Grenades chromatiques', 'Capsules apocalypse',
    'Sac du p'#138're No'#137'l', #144'toile magique', 'Bonnet invisible', 'Sucre d''orge', 'Lunettes magiques',
    'Bottes protectrices', 'Carte du niveau', 'Pigment rouge', 'Pigment bleu', 'Pigment jaune', 'Pigment vert',
    'Cl'#130' rouge', 'Cl'#130' bleue', 'Cl'#130' jaune', 'Fusil '#133' peinture', 'Mitraillette '#133' peinture',
    'Lance-grenades', 'Canon '#133' peinture', 'Canon apocalypse');
  MaxItem = 360;
  { decor }
  DK_LAMP = 0; DK_BARREL = 1; DK_CRATE = 2; DK_TREE = 3; DK_VAT = 4; DK_FLASK = 5; DK_BRAZ = 6; DK_STATUE = 7;
  DK_TOY = 8; DK_PIPE = 9; DK_SNOWMAN = 10; DK_MACHINE = 11; DK_TORCH = 12;
  NDeco = 13;
  DecoSolid : Array[0..NDeco - 1] Of LongInt = (0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0);
  MaxDeco = 220;
  { couleurs de peinture }
  PC_MULTI = 0; PC_RED = 1; PC_BLUE = 2; PC_YEL = 3; PC_GRN = 4;
  PCName : Array[0..4] Of String[12] = ('multicolore', 'rouge', 'bleue', 'jaune', 'verte');
  PCHue : Array[0..4] Of LongInt = (H_PINK, H_RED, H_BLUE, H_YEL, H_GRN);
  MultiHue : Array[0..6] Of LongInt = (H_RED, H_PINK, H_BLUE, H_GRN, H_ORA, H_VIO, H_TEAL);

  { ---- sprites ---- }
  SF_ITEM = NAType * NAF;                      { images des objets }
  SF_DECO = SF_ITEM + NItKind;                 { images du decor (2 par sorte) }
  NSprF = SF_DECO + NDeco * 2;
  SprMax = 1000000;

Type
  PByte = ^Byte;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb : Array[0..BW * BH - 1] Of Byte;          { image de la fenetre, de bas en haut }
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  SinT : Array[0..ANG - 1] Of LongInt;         { sinus x 16384 }
  AtT : Array[0..256] Of LongInt;              { arc tangente (0..1) en 1/4096 de tour }
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
  FailBuf : Array[0..63] Of Byte;
  Seed, TestMode, SoundOn, MusicOn, Modal, MenuUp, MenuStale, WasActive, InDlg, LastMs, AccMs, Tick : LongInt;
  NoIni, PerfOn, GodArg, ArmsArg, BenchArg : LongInt;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(HPar, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinCreateDlg(HPar, HOwn, Proc, P, PCr : LongInt) : LongInt; External 'PMWIN';
Function WinProcessDlg(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefDlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSetDlgItemText(H, Id, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryDlgItemText(H, Id, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSendDlgItemMsg(H, Id, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSetPointerPos(HD, X, Y : LongInt) : LongInt; External 'PMWIN';
Function WinQueryPointerPos(HD, P : LongInt) : LongInt; External 'PMWIN';
Function WinShowPointer(HD, Show : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function KrnKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';

{ ==================================================================== }
{ Outils                                                                }
{ ==================================================================== }

Procedure WrB(A, V : LongInt); Register;
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdB(A : LongInt) : LongInt; Register;
Var Q : PByte;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrW(A, V : LongInt); Register;
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt); Register;
Begin
  WrW(A, V And $FFFF);
  WrW(A + 2, (V Shr 16) And $FFFF);
End;

Function RdW(A : LongInt) : LongInt; Register;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Function RdL(A : LongInt) : LongInt; Register;
Begin
  RdL := RdB(A) Or (RdB(A + 1) Shl 8) Or (RdB(A + 2) Shl 16) Or (RdB(A + 3) Shl 24);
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

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  While Length(S) < 200 Do
  Begin
    C := RdB(A + Length(S));
    If C = 0 Then Break;
    S := S + Chr(C);
  End;
  GetZ := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function IStr2(V : LongInt) : String;
Begin
  If V < 10 Then IStr2 := '0' + IStr(V) Else IStr2 := IStr(V);
End;

Function Lo16(V : LongInt) : LongInt; Register;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt; Register;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function S16(V : LongInt) : LongInt; Register;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  S16 := V;
End;

Function MinI(A, B : LongInt) : LongInt; Register;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt; Register;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function AbsI(A : LongInt) : LongInt; Register;
Begin
  If A < 0 Then AbsI := -A Else AbsI := A;
End;

Function Clamp(V, A, B : LongInt) : LongInt; Register;
Begin
  If V < A Then V := A;
  If V > B Then V := B;
  Clamp := V;
End;

Function Rnd(N : LongInt) : LongInt; Register;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
End;

{ hasard de l'affichage (particules) : ne touche pas a la simulation }
Var
  FxSeed, GenSeed : LongInt;

Function FxRnd(N : LongInt) : LongInt; Register;
Begin
  FxSeed := (FxSeed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then FxRnd := 0 Else FxRnd := (FxSeed Shr 8) Mod N;
End;

{ hasard de la fabrication des niveaux (graine fixe par niveau) }
Function GRnd(N : LongInt) : LongInt; Register;
Begin
  GenSeed := (GenSeed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then GRnd := 0 Else GRnd := (GenSeed Shr 8) Mod N;
End;

{ bruit fixe d'un point (textures) }
Function Hash(X, Y, S : LongInt) : LongInt; Register;
Var H : LongInt;
Begin
  H := X * 374761393 + Y * 668265263 + S * 1274126177;
  H := (H Xor (H Shr 13)) * 1274126177;
  H := H Xor (H Shr 16);
  Hash := H And 255;
End;

Function ISqrt(N : LongInt) : LongInt; Register;
Var X, Y : LongInt;
Begin
  If N <= 0 Then
  Begin
    ISqrt := 0;
    Exit;
  End;
  X := N;
  Y := (X + 1) Div 2;
  While Y < X Do
  Begin
    X := Y;
    Y := (X + N Div X) Div 2;
  End;
  ISqrt := X;
End;

{ trigonometrie entiere : angle sur 4096, sinus x 16384 }
Procedure InitTrig;
Var A : LongInt;
Begin
  For A := 0 To ANG - 1 Do SinT[A] := Round(Sin(A * 2 * Pi / ANG) * 16384);
  For A := 0 To 256 Do AtT[A] := Round(ArcTan(A / 256) * ANG / (2 * Pi));
End;

Function SinA(A : LongInt) : LongInt; Register;
Begin
  SinA := SinT[A And (ANG - 1)];
End;

Function CosA(A : LongInt) : LongInt; Register;
Begin
  CosA := SinT[(A + ANG Div 4) And (ANG - 1)];
End;

{ angle (0 a 4095, 0 vers +x, sens des y croissants) du vecteur (Dx, Dy) }
Function AngOf(Dx, Dy : LongInt) : LongInt; Register;
Var Ax, Ay, A : LongInt;
Begin
  Ax := AbsI(Dx); Ay := AbsI(Dy);
  If (Ax = 0) And (Ay = 0) Then
  Begin
    AngOf := 0;
    Exit;
  End;
  While (Ax > $3FFFFF) Or (Ay > $3FFFFF) Do
  Begin
    Ax := Ax Shr 1; Ay := Ay Shr 1;
  End;
  If Ay <= Ax Then A := AtT[Ay * 256 Div Ax]
  Else A := ANG Div 4 - AtT[Ax * 256 Div Ay];
  If Dx < 0 Then A := ANG Div 2 - A;
  If Dy < 0 Then A := ANG - A;
  AngOf := A And (ANG - 1);
End;

Function ADiff(A, B : LongInt) : LongInt; Register;
Var D : LongInt;
Begin
  D := (A - B) And (ANG - 1);
  If D >= ANG Div 2 Then D := D - ANG;
  ADiff := D;
End;

Function Dist2(Dx, Dy : LongInt) : LongInt; Register;
Begin
  Dx := AbsI(Dx); Dy := AbsI(Dy);
  If (Dx > 40000) Or (Dy > 40000) Then Dist2 := 2000000000 Else Dist2 := Dx * Dx + Dy * Dy;
End;

Function DistI(Dx, Dy : LongInt) : LongInt; Register;
Begin
  DistI := ISqrt(Dist2(Dx, Dy));
End;

{ appel d'une fonction d'une DLL par son adresse }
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

Function DllCall5(F, A1, A2, A3, A4, A5 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
      mov ebx,esp
      mov eax,A5
      push eax
      mov eax,A4
      push eax
      mov eax,A3
      push eax
      mov eax,A2
      push eax
      mov eax,A1
      push eax
      mov eax,F
      call eax
      mov esp,ebx
      pop edi
      pop esi
      pop ebx
      mov R,eax
    end;
  DllCall5 := R;
End;

Function ProcOf(M : LongInt; S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If (M = 0) Or (DosQueryProcAddr(M, 0, Z(S), LongInt(@A)) <> 0) Then A := 0;
  ProcOf := A;
End;

{ heure en millisecondes }
Function NowMs : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  NowMs := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

Function DateStr : String;
Var T : Array[0..15] Of Byte;
Begin
  FillChar(T, SizeOf(T), 0);
  Dummy := DosGetDateTime(LongInt(@T));
  DateStr := IStr2(T[4]) + '/' + IStr2(T[5]) + '/' + IStr(T[6] Or (T[7] Shl 8)) + ' ' + IStr2(T[0]) + ':' + IStr2(T[1]);
End;

{ journal : port serie COM1 }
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

{ textes de plus de 255 caracteres : cumules dans LBuf }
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

Procedure LNl;
Begin
  LAdd(Chr(13) + Chr(10));
End;

Procedure L2;
Begin
  LNl; LNl;
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx : LongInt;
  PadConn, PadPrev, RumbleT, RumbleBig : LongInt;
  PadNoteT : LongInt;
  PadNote : String;
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  { commandes de la manette pour ce pas (PadDecode) }
  PdFwd, PdSide, PdTurn, PdBits, PdNew : LongInt;

Const
  { bits de PdBits / PdNew }
  PB_FIRE = 1; PB_USE = 2; PB_RELOAD = 4; PB_PREV = 8; PB_NEXT = 16; PB_MAP = 32; PB_PAUSE = 64; PB_RUN = 128;
  PB_COLOR = 256; PB_UP = 512; PB_DOWN = 1024; PB_OK = 2048; PB_BACK = 4096; PB_LEFT = 8192; PB_RIGHT = 16384;

Procedure PadLoad;
Var R : LongInt;
Begin
  PadOk := 0; PadErr := 0; GpMod := 0;
  FnOpen := 0; FnClose := 0; FnCount := 0; FnPoll := 0; FnInfo := 0; FnRumble := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := ProcOf(GpMod, 'GpOpen'); FnClose := ProcOf(GpMod, 'GpClose'); FnCount := ProcOf(GpMod, 'GpCount');
  FnPoll := ProcOf(GpMod, 'GpPoll'); FnInfo := ProcOf(GpMod, 'GpInfo'); FnRumble := ProcOf(GpMod, 'GpRumble');
  If (FnOpen = 0) Or (FnClose = 0) Or (FnPoll = 0) Then
  Begin
    PadErr := -1000;
    Exit;
  End;
  R := DllCall(FnOpen, 0, 0, 0, 0);
  If R < 0 Then
  Begin
    PadErr := R;
    Exit;
  End;
  PadOk := 1;
End;

Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) Then Dummy := DllCall(FnRumble, PadIdx, 0, 0, 0);
  RumbleT := 0; RumbleBig := 0;
End;

{ vibration de T pas ; une petite (Big = 0) n'interrompt pas une grande }
Procedure PadRumble(L, R, T, Big : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (TestMode <> 0) Then Exit;
  If (RumbleT > 0) And (RumbleBig <> 0) And (Big = 0) Then Exit;
  Dummy := DllCall(FnRumble, PadIdx, L, R, 0);
  RumbleT := T; RumbleBig := Big;
End;

{ decodage d'un etat de la manette (TGpState) en commandes du jeu :
  avancer (-127..127), pas lateral, rotation, boutons tenus (PdBits) et
  nouvellement appuyes (PdNew, d'apres l'etat precedent Prev) }
Procedure PadDecode(Btn, Prev, LX, LY, RX, LT, RT, Hat : LongInt);
Var B, V : LongInt;
Begin
  PdFwd := 0; PdSide := 0; PdTurn := 0; B := 0;
  If AbsI(LY) > GP_DZ Then PdFwd := Clamp(LY Div 256, -127, 127);
  If AbsI(LX) > GP_DZ Then PdSide := Clamp(LX Div 256, -127, 127);
  If AbsI(RX) > GP_DZ Then PdTurn := Clamp(RX Div 256, -127, 127);
  { croix : boutons ou chapeau }
  If ((Btn And GB_UP) <> 0) Or (Hat = 7) Or (Hat = 0) Or (Hat = 1) Then
  Begin
    PdFwd := 127; B := B Or PB_UP;
  End;
  If ((Btn And GB_DOWN) <> 0) Or ((Hat >= 3) And (Hat <= 5)) Then
  Begin
    PdFwd := -127; B := B Or PB_DOWN;
  End;
  If ((Btn And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Then
  Begin
    PdTurn := -127; B := B Or PB_LEFT;
  End;
  If ((Btn And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Then
  Begin
    PdTurn := 127; B := B Or PB_RIGHT;
  End;
  If LY > 16000 Then B := B Or PB_UP;
  If LY < -16000 Then B := B Or PB_DOWN;
  If LX < -16000 Then B := B Or PB_LEFT;
  If LX > 16000 Then B := B Or PB_RIGHT;
  If ((Btn And GB_A) <> 0) Or (RT > 100) Then B := B Or PB_FIRE;
  If (Btn And GB_A) <> 0 Then B := B Or PB_OK;
  If (Btn And GB_B) <> 0 Then B := B Or PB_USE Or PB_BACK;
  If (Btn And GB_X) <> 0 Then B := B Or PB_RELOAD;
  If (Btn And GB_Y) <> 0 Then B := B Or PB_MAP;
  If (Btn And GB_LB) <> 0 Then B := B Or PB_PREV;
  If (Btn And GB_RB) <> 0 Then B := B Or PB_NEXT;
  If (Btn And GB_MENU) <> 0 Then B := B Or PB_PAUSE;
  If (Btn And GB_VIEW) <> 0 Then B := B Or PB_COLOR;
  If ((Btn And GB_LS) <> 0) Or (LT > 100) Then B := B Or PB_RUN;
  V := PdBits;
  PdBits := B;
  PdNew := B And Not Prev;
  If V = 0 Then;
End;

Procedure PadReset;
Begin
  PdFwd := 0; PdSide := 0; PdTurn := 0; PdBits := 0; PdNew := 0;
End;

{ lecture de la manette (une fois par pas) }
Procedure PadPoll;
Var R, Cn, Old : LongInt;
Begin
  If (PadOk = 0) Or (PadUse = 0) Then
  Begin
    PadReset;
    Exit;
  End;
  If RumbleT > 0 Then
  Begin
    Dec(RumbleT);
    If RumbleT = 0 Then
    Begin
      Dummy := DllCall(FnRumble, PadIdx, 0, 0, 0);
      RumbleBig := 0;
    End;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    If Cn <> 0 Then PadNote := 'Manette ' + IStr(PadIdx + 1) + ' branch'#130'e.'
    Else PadNote := 'Manette ' + IStr(PadIdx + 1) + ' d'#130'branch'#130'e.';
    PadNoteT := 75;
    PadPrev := 0;
  End;
  If PadConn = 0 Then
  Begin
    PadReset;
    Exit;
  End;
  Old := PdBits;
  PadDecode(GpSt[1], Old, GpSt[2], GpSt[3], GpSt[4], GpSt[6], GpSt[7], GpSt[10]);
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
  LastMs := 0;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
  LastMs := 0;
End;

{ ==================================================================== }
{ Image : palette, points, texte                                        }
{ ==================================================================== }

Var
  PalRGB : Array[0..255] Of LongInt;
  LTab : Array[0..16 * 256 - 1] Of Byte;       { ombre : niveau de lumiere x 256 + couleur }
  TintR, TintY, TintG, TintW : Array[0..255] Of Byte;
  CurEp : LongInt;                             { episode des couleurs 11 a 14 }

Procedure SetPal(I, C : LongInt);
Var A : LongInt;
Begin
  PalRGB[I] := C;
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Function Mix(C1, C2, K, N : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  R := ((C1 Shr 16) And 255) + (((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * K Div N;
  G := ((C1 Shr 8) And 255) + (((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * K Div N;
  B := (C1 And 255) + ((C2 And 255) - (C1 And 255)) * K Div N;
  Mix := (R Shl 16) Or (G Shl 8) Or B;
End;

{ une teinte : niveau 0 noir, niveau 11 la couleur, niveau 15 la couleur eclaircie }
Procedure Hue(H, Base, Light : LongInt);
Var L : LongInt;
Begin
  For L := 0 To 15 Do
    If L <= 11 Then SetPal(H * 16 + L, Mix($000000, Base, L, 11))
    Else SetPal(H * 16 + L, Mix(Base, Light, L - 11, 4));
End;

Procedure EpHues(E : LongInt);
Begin
  CurEp := E;
  Case E Of
    0 : Begin
          Hue(H_E1, $2E6E70, $9CD0CC); Hue(H_E2, $8A5434, $D8A880); Hue(H_E3, $5A6A64, $B8C8C0);
          Hue(H_GLOW, $E8C860, $FFF8D0);
        End;
    1 : Begin
          Hue(H_E1, $8C1C1C, $E89090); Hue(H_E2, $B4A8A0, $F4F0EC); Hue(H_E3, $4A3438, $A89098);
          Hue(H_GLOW, $40F040, $D0FFD0);
        End;
  Else
    Begin
      Hue(H_E1, $6E6458, $C8C0B0); Hue(H_E2, $4C4450, $A8A0B0); Hue(H_E3, $7A5038, $D8A888);
      Hue(H_GLOW, $FF9818, $FFF0B0);
    End;
  End;
End;

Procedure InitPal;
Var I, L, H, C, V : LongInt;
Begin
  For I := 0 To 15 Do SetPal(I, I * 17 * $10101);
  Hue(H_YEL, $F0C818, $FFF6A8); Hue(H_ORA, $F07818, $FFD090); Hue(H_RED, $D82020, $FF9890);
  Hue(H_PINK, $E83CA8, $FFB0E8); Hue(H_VIO, $8C3CC8, $D8A8FF); Hue(H_BLUE, $2850D8, $A8C0FF);
  Hue(H_TEAL, $189C9C, $A0F0EC); Hue(H_GRN, $30B830, $B8FFA0); Hue(H_BRN, $8C5A2C, $E0B888);
  Hue(H_SKIN, $E8A88C, $FFE8DC); Hue(H_STEEL, $7888A0, $DCE4F0);
  EpHues(0);
  { table des ombres : niveau de lumiere L (0..15) ; la teinte des
    lumieres (14) reste vive a partir du niveau 8 }
  For L := 0 To 15 Do
    For C := 0 To 255 Do
    Begin
      H := C Shr 4; V := C And 15;
      If (H = H_GLOW) And (V >= 8) Then V := V
      Else V := (V * (L + 1) + 8) Div 16;
      If (C <> 0) And (V = 0) And (L > 2) Then V := 1;
      LTab[L * 256 + C] := H * 16 + V;
    End;
  For C := 0 To 255 Do
  Begin
    V := C And 15;
    TintR[C] := H_RED * 16 + MaxI(V, 3);
    TintY[C] := H_YEL * 16 + MaxI(V, 4);
    TintG[C] := H_GRN * 16 + MinI(15, V + 2);
    TintW[C] := MinI(15, V + 5);
  End;
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, BW); WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
End;

Function CHue(H, L : LongInt) : LongInt; Register;
Begin
  CHue := H * 16 + Clamp(L, 0, 15);
End;

Procedure Pix(X, Y, C : LongInt); Register;
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Function GetPix(X, Y : LongInt) : LongInt; Register;
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then GetPix := Fb[(BH - 1 - Y) * BW + X] Else GetPix := 0;
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    FillChar(Fb[B + X1], X2 - X1 + 1, C);
  End;
End;

Procedure Frame1(X1, Y1, X2, Y2, C : LongInt);
Begin
  Rect(X1, Y1, X2, Y1, C); Rect(X1, Y2, X2, Y2, C);
  Rect(X1, Y1, X1, Y2, C); Rect(X2, Y1, X2, Y2, C);
End;

{ relief a l'OS/2 : bord clair en haut a gauche, sombre en bas a droite }
Procedure Bevel(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  Rect(X1, Y1, X2, Y1, Lt); Rect(X1, Y1, X1, Y2, Lt);
  Rect(X1, Y2, X2, Y2, Dk); Rect(X2, Y1, X2, Y2, Dk);
End;

{ panneau gris d'OS/2 en relief ; Sunk : enfonce }
Procedure Panel(X1, Y1, X2, Y2 : LongInt; Sunk : Boolean);
Begin
  Rect(X1, Y1, X2, Y2, C_OS2);
  If Sunk Then Bevel(X1, Y1, X2, Y2, C_OS2D, C_WHITE) Else Bevel(X1, Y1, X2, Y2, C_WHITE, C_OS2D);
End;

Procedure DLine(X1, Y1, X2, Y2, C : LongInt);
Var N, K, Dx, Dy : LongInt;
Begin
  Dx := X2 - X1; Dy := Y2 - Y1;
  N := MaxI(AbsI(Dx), AbsI(Dy));
  If N = 0 Then
  Begin
    Pix(X1, Y1, C);
    Exit;
  End;
  If N > 2000 Then N := 2000;
  For K := 0 To N Do Pix(X1 + Dx * K Div N, Y1 + Dy * K Div N, C);
End;

Procedure FDisc(Cx, Cy, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  If R < 0 Then Exit;
  For Dy := -R To R Do
  Begin
    W := ISqrt(R * R - Dy * Dy);
    Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

{ assombrir un rectangle de l'image (fond des encadres) }
Procedure DimRect(X1, Y1, X2, Y2 : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    For X := X1 To X2 Do Fb[B + X] := LTab[4 * 256 + Fb[B + X]];
  End;
End;

{ ---- texte dans l'image : police 8 x 16 du VGA (VIOCALLS) ---- }
Procedure FbText(X, Y : LongInt; S : String; C, Sc : LongInt);
Var I, R, K, B : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      If B <> 0 Then
        For K := 0 To 7 Do
          If (B And ($80 Shr K)) <> 0 Then
          Begin
            If Sc = 1 Then Pix(X + (I - 1) * 8 + K, Y + R, C)
            Else Rect(X + ((I - 1) * 8 + K) * Sc, Y + R * Sc, X + ((I - 1) * 8 + K) * Sc + Sc - 1, Y + R * Sc + Sc - 1, C);
          End;
    End;
End;

Procedure FbTextSh(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  FbText(X + 1, Y + 1, S, C_BLACK, Sc);
  If Sc > 1 Then FbText(X + 2, Y + 2, S, C_BLACK, Sc);
  FbText(X, Y, S, C, Sc);
End;

Procedure FbCenter(Cx, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  FbTextSh(Cx - Length(S) * 4 * Sc, Y, S, C, Sc);
End;

{ texte entoure d'un contour noir (titres) }
Procedure FbOutline(X, Y : LongInt; S : String; C, Sc : LongInt);
Var Dx, Dy : LongInt;
Begin
  For Dy := -2 To 2 Do
    For Dx := -2 To 2 Do
      If (AbsI(Dx) + AbsI(Dy) > 0) And (AbsI(Dx) + AbsI(Dy) <= 3) Then FbText(X + Dx, Y + Dy, S, C_OUT, Sc);
  FbText(X, Y, S, C, Sc);
End;

{ petite police (8 points de haut, 7 de large) }
Procedure FbSmall(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B, H : LongInt;
Begin
  If FontH = 0 Then Exit;
  H := FontH Div 2;
  For I := 1 To Length(S) Do
    For R := 0 To H - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R * 2] Or Font[Ord(S[I]) * FontH + R * 2 + 1];
      If B <> 0 Then
        For K := 0 To 6 Do
          If (B And ($80 Shr K)) <> 0 Then Pix(X + (I - 1) * 7 + K, Y + R, C);
    End;
End;

Procedure FbSmallSh(X, Y : LongInt; S : String; C : LongInt);
Begin
  FbSmall(X + 1, Y + 1, S, C_BLACK);
  FbSmall(X, Y, S, C);
End;

{ police 8 x 16 du VGA (VIOCALLS) }
Procedure LoadFont;
Var P, K : LongInt; Inf : Array[0..15] Of Byte;
Begin
  FontH := 0;
  For K := 0 To 15 Do Inf[K] := 0;
  WrW(LongInt(@Inf), 14); WrW(LongInt(@Inf) + 2, 1);
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := RdL(LongInt(@Inf) + 8);
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = 0) Or (K < 8) Or (K > 16) Then Exit;
  FontH := K;
  For K := 0 To 256 * FontH - 1 Do Font[K] := RdB(P + K);
End;

{ decoupe d'un texte en lignes de N caracteres au plus }
Var
  WrapL : Array[0..39] Of String[90];
  WrapN : LongInt;

Procedure Wrap(S : String; N : LongInt);
Var P, Q : LongInt;
Begin
  While (S <> '') And (WrapN < 40) Do
  Begin
    If Length(S) <= N Then
    Begin
      WrapL[WrapN] := S; Inc(WrapN);
      S := '';
    End
    Else
    Begin
      P := N + 1;
      While (P > 1) And (S[P] <> ' ') Do Dec(P);
      If P <= 1 Then P := N + 1;
      WrapL[WrapN] := Copy(S, 1, P - 1); Inc(WrapN);
      Q := P;
      While (Q <= Length(S)) And (S[Q] = ' ') Do Inc(Q);
      S := Copy(S, Q, 255);
    End;
  End;
End;

{ ==================================================================== }
{ Son : bruitages (fabriques ici) et musique de Noel "rock"             }
{ ==================================================================== }

{ Le son est un flux de MDM.DLL (MDMSTREAM, MDMFEED), fabrique a
  11 025 Hz (musique + trois bruitages melanges) et joue a 44 100 Hz,
  16 bits, stereo : a chaque tic de la minuterie, le jeu ecrit 0,22 s
  d'avance dans un anneau de 8192 echantillons (comme MARSIEN.PAS). Sans
  MDMSTREAM, les bruitages passent par MDMPLAY (un seul a la fois, sans
  musique).

  Musique : airs de Noel du domaine public, arranges "rock" : melodie en
  onde carree (vibrato), guitare rythmique (quinte en dents de scie
  saturee, croches etouffees), basse, batterie (grosse caisse, caisse
  claire, charleston). Vive le vent (Jingle Bells, J. Pierpont, 1857),
  Deck the Halls (air gallois), We Wish You a Merry Christmas (anglais
  traditionnel), Mon beau sapin (O Tannenbaum, allemand traditionnel). }

Var
  SndBuf : Array[0..259999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn : LongInt;
  FnStream, FnFeed, FnStop, StreamOn, StrRetry, SndT0, Fed, LastL, LastR : LongInt;
  SRing : Array[0..RingBytes - 1] Of Byte;
  VxPos, VxEnd, VxPri : Array[0..2] Of LongInt;
  PIncT : Array[0..127] Of LongInt;             { pas de phase (24 bits) de chaque note MIDI }

Procedure MdmInit;
Var H : LongInt;
Begin
  MdmFn := 0; H := 0; FnStream := 0; FnFeed := 0; FnStop := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  If DosQueryProcAddr(H, 0, Z('MDMPLAY'), LongInt(@MdmFn)) <> 0 Then MdmFn := 0;
  If DosQueryProcAddr(H, 0, Z('MDMSTREAM'), LongInt(@FnStream)) <> 0 Then FnStream := 0;
  If DosQueryProcAddr(H, 0, Z('MDMFEED'), LongInt(@FnFeed)) <> 0 Then FnFeed := 0;
  If DosQueryProcAddr(H, 0, Z('MDMSTOP'), LongInt(@FnStop)) <> 0 Then FnStop := 0;
  If (FnFeed = 0) Or (FnStop = 0) Then FnStream := 0;
End;

Function MdmPlay(PData, Bytes, Rate, Bits, Ch : LongInt) : LongInt;
Begin
  MdmPlay := DllCall5(MdmFn, PData, Bytes, Rate, Bits, Ch);
End;

{ note : onde carree adoucie, glissando de F1 a F2 }
Procedure AddTone(F1, F2, Ms, Vol : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If K < 40 Then Env := K * 255 Div 40 Else Env := 255 * (Len - K) Div (Len - 40 + 1);
    If F1 = 0 Then V := 0
    Else If Ph < 32768 Then V := Vol Else V := -Vol;
    SndBuf[NSndBuf + K] := 128 + V * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
End;

{ sinus (son plus doux), glissando et vibrato (Vib en Hz de profondeur) }
Procedure AddSine(F1, F2, Ms, Vol, Vib : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * K Div Len;
    If Vib <> 0 Then F := F + Vib * SinT[(K * 24576 Div SndRate) And 4095] Div 16384;
    If F < 20 Then F := 20;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If K < 60 Then Env := K * 255 Div 60 Else Env := 255 * (Len - K) Div (Len - 60 + 1);
    V := SinT[Ph Shr 4] Div 128 * Vol Div 128;
    SndBuf[NSndBuf + K] := Clamp(128 + V * Env Div 255, 0, 255);
  End;
  NSndBuf := NSndBuf + Len;
End;

{ bruit : Hold echantillons tenus, de plus en plus grave }
Procedure AddNoise(Ms, Vol, Hold : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  R := 4321 + NSndBuf; V := 0; H := 0;
  For K := 0 To Len - 1 Do
  Begin
    If H <= 0 Then
    Begin
      R := (R * 1103515245 + 12345) And $7FFFFFFF;
      V := ((R Shr 16) And 255) - 128;
      H := Hold + K * Hold Div (Len + 1);
    End;
    Dec(H);
    If K < 30 Then Env := K * 255 Div 30 Else Env := 255 * (Len - K) Div (Len - 30 + 1);
    SndBuf[NSndBuf + K] := 128 + V * Vol Div 128 * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
End;

Procedure Silence(Ms : LongInt);
Begin
  AddTone(0, 0, Ms, 0);
End;

{ rire de Smiling : "hi hi hi" (Base : hauteur) }
Procedure AddLaugh(Base, N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do
  Begin
    AddSine(Base + 120, Base - 80, 75, 110, 40);
    Silence(45);
  End;
End;

Procedure SndBegin(N : LongInt);
Begin
  SndOfs[N] := NSndBuf; SndPri[N] := SndPrio;
End;

Procedure SndEndOf(N : LongInt);
Begin
  SndLen[N] := NSndBuf - SndOfs[N];
End;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 1; SndBegin(SN_PAINT); AddNoise(25, 70, 1); AddSine(520, 180, 55, 110, 0); SndEndOf(SN_PAINT);
  SndPrio := 1; SndBegin(SN_BRUSH); AddNoise(140, 50, 3); SndEndOf(SN_BRUSH);
  SndPrio := 2; SndBegin(SN_SPRAY); AddNoise(60, 110, 1); AddSine(380, 120, 90, 120, 0); SndEndOf(SN_SPRAY);
  SndPrio := 2; SndBegin(SN_GREN); AddSine(160, 70, 140, 127, 0); AddNoise(40, 40, 2); SndEndOf(SN_GREN);
  SndPrio := 2; SndBegin(SN_SPLASH); AddNoise(90, 90, 2); AddSine(300, 90, 80, 90, 0); SndEndOf(SN_SPLASH);
  SndPrio := 5; SndBegin(SN_BIGBOOM); AddNoise(500, 127, 6); AddSine(110, 40, 300, 127, 0); SndEndOf(SN_BIGBOOM);
  SndPrio := 1; SndBegin(SN_LIQ); AddNoise(70, 55, 1); SndEndOf(SN_LIQ);
  SndPrio := 3; SndBegin(SN_LAUGH); AddLaugh(900, 3); SndEndOf(SN_LAUGH);
  SndPrio := 3; SndBegin(SN_CRY); AddSine(700, 520, 260, 120, 60); AddSine(620, 380, 380, 120, 70); SndEndOf(SN_CRY);
  SndPrio := 2; SndBegin(SN_OUCH); AddSine(1200, 600, 110, 120, 0); SndEndOf(SN_OUCH);
  SndPrio := 4; SndBegin(SN_PICK); AddTone(880, 880, 50, 34); AddTone(1320, 1760, 80, 34); SndEndOf(SN_PICK);
  SndPrio := 5; SndBegin(SN_KEY);
  AddSine(1568, 1568, 70, 100, 0); AddSine(2093, 2093, 70, 100, 0); AddSine(1568, 1568, 70, 100, 0);
  AddSine(2637, 2637, 160, 100, 30);
  SndEndOf(SN_KEY);
  SndPrio := 2; SndBegin(SN_DOOR); AddNoise(320, 50, 9); SndEndOf(SN_DOOR);
  SndPrio := 3; SndBegin(SN_SWITCH); AddTone(300, 300, 25, 40); Silence(30); AddTone(500, 500, 30, 40); SndEndOf(SN_SWITCH);
  SndPrio := 4; SndBegin(SN_HURT); AddTone(260, 170, 160, 45); SndEndOf(SN_HURT);
  SndPrio := 8; SndBegin(SN_DIE);
  AddSine(392, 392, 220, 120, 10); Silence(60); AddSine(330, 330, 220, 120, 10); Silence(60);
  AddSine(262, 196, 700, 120, 20);
  SndEndOf(SN_DIE);
  SndPrio := 8; SndBegin(SN_EXIT);
  AddTone(523, 523, 120, 38); AddTone(659, 659, 120, 38); AddTone(784, 784, 120, 38); AddTone(1046, 1046, 300, 38);
  AddTone(784, 784, 110, 38); AddTone(1046, 1046, 420, 38);
  SndEndOf(SN_EXIT);
  SndPrio := 6; SndBegin(SN_SECRET);
  AddSine(784, 784, 80, 100, 0); AddSine(988, 988, 80, 100, 0); AddSine(1175, 1175, 80, 100, 0);
  AddSine(1568, 1568, 220, 100, 20);
  SndEndOf(SN_SECRET);
  SndPrio := 2; SndBegin(SN_SPIT); AddSine(240, 420, 70, 120, 80); AddSine(420, 160, 90, 110, 60); SndEndOf(SN_SPIT);
  SndPrio := 2; SndBegin(SN_SPARK); AddSine(1800, 2600, 90, 80, 300); SndEndOf(SN_SPARK);
  SndPrio := 6; SndBegin(SN_ROAR);
  AddTone(220, 180, 140, 50); Silence(50); AddTone(220, 180, 140, 50); Silence(50); AddTone(240, 140, 260, 55);
  SndEndOf(SN_ROAR);
  SndPrio := 5; SndBegin(SN_LIFT); AddTone(110, 160, 500, 30); AddSine(440, 880, 200, 80, 0); SndEndOf(SN_LIFT);
  SndPrio := 1; SndBegin(SN_EMPTY); AddTone(1500, 1500, 15, 30); SndEndOf(SN_EMPTY);
  SndPrio := 2; SndBegin(SN_RELOAD); AddNoise(30, 80, 1); Silence(90); AddNoise(40, 90, 2); SndEndOf(SN_RELOAD);
  SndPrio := 5; SndBegin(SN_POWER);
  AddSine(523, 523, 70, 110, 0); AddSine(659, 659, 70, 110, 0); AddSine(784, 784, 70, 110, 0);
  AddSine(1046, 1318, 200, 110, 40);
  SndEndOf(SN_POWER);
  SndPrio := 5; SndBegin(SN_WEAPON); AddTone(392, 392, 90, 40); AddTone(523, 523, 90, 40); AddTone(784, 784, 200, 40);
  SndEndOf(SN_WEAPON);
  SndPrio := 1; SndBegin(SN_BOING); AddSine(200, 600, 120, 110, 0); SndEndOf(SN_BOING);
  SndPrio := 5; SndBegin(SN_SUMMON); AddSine(300, 1500, 350, 110, 120); SndEndOf(SN_SUMMON);
  SndPrio := 2; SndBegin(SN_ALERT); AddSine(500, 900, 90, 110, 0); AddLaugh(1000, 1); SndEndOf(SN_ALERT);
  SndPrio := 1; SndBegin(SN_DENY); AddTone(180, 160, 90, 30); SndEndOf(SN_DENY);
End;

{ ---------------- musique ---------------- }

Const
  NTune = 4;
  { notes (MIDI ; 0 silence) et durees en croches }
  { Vive le vent (Jingle Bells), en sol : couplet puis refrain }
  Tune0 : Array[0..103] Of LongInt = (
    62, 2, 71, 2, 69, 2, 67, 2,  62, 6, 62, 1, 62, 1,  62, 2, 71, 2, 69, 2, 67, 2,  64, 8,
    64, 2, 72, 2, 71, 2, 69, 2,  66, 8,  74, 2, 74, 2, 72, 2, 69, 2,  71, 8,
    71, 2, 71, 2, 71, 4,  71, 2, 71, 2, 71, 4,  71, 2, 74, 2, 67, 3, 69, 1,  71, 8,
    72, 2, 72, 2, 72, 3, 72, 1,  72, 2, 71, 2, 71, 2, 71, 1, 71, 1,  71, 2, 69, 2, 69, 2, 71, 2,  69, 4, 74, 4,
    -1, 0, 0, 0, 0, 0, 0, 0);
  Tune0B : Array[0..23] Of LongInt = (43, 43, 43, 48, 48, 50, 50, 43, 43, 43, 43, 43, 48, 43, 45, 50, -1, 0, 0, 0, 0, 0, 0, 0);
  { Deck the Halls, en sol }
  Tune1 : Array[0..143] Of LongInt = (
    74, 3, 72, 1, 71, 2, 69, 2,  67, 2, 69, 2, 71, 2, 67, 2,  69, 1, 71, 1, 72, 1, 69, 1, 71, 3, 69, 1,  67, 2, 66, 2, 67, 4,
    74, 3, 72, 1, 71, 2, 69, 2,  67, 2, 69, 2, 71, 2, 67, 2,  69, 1, 71, 1, 72, 1, 69, 1, 71, 3, 69, 1,  67, 2, 66, 2, 67, 4,
    69, 3, 71, 1, 72, 2, 69, 2,  71, 3, 72, 1, 74, 2, 69, 2,  71, 1, 73, 1, 74, 2, 76, 1, 78, 1, 79, 2,  78, 2, 76, 2, 74, 4,
    74, 3, 72, 1, 71, 2, 69, 2,  67, 2, 69, 2, 71, 2, 67, 2,  76, 1, 76, 1, 76, 1, 76, 1, 74, 3, 72, 1,  71, 2, 69, 2, 67, 4,
    -1, 0, 0, 0, 0, 0, 0, 0);
  Tune1B : Array[0..23] Of LongInt = (43, 43, 50, 43, 43, 43, 50, 43, 50, 50, 45, 50, 43, 43, 48, 43, -1, 0, 0, 0, 0, 0, 0, 0);
  { We Wish You a Merry Christmas, en sol (3/4) }
  Tune2 : Array[0..113] Of LongInt = (
    0, 4, 62, 2,
    67, 2, 67, 1, 69, 1, 67, 1, 66, 1,  64, 2, 64, 2, 64, 2,  69, 2, 69, 1, 71, 1, 69, 1, 67, 1,  66, 2, 62, 2, 62, 2,
    71, 2, 71, 1, 72, 1, 71, 1, 69, 1,  67, 2, 64, 2, 62, 1, 62, 1,  64, 2, 69, 2, 66, 2,  67, 4, 62, 2,
    67, 2, 67, 2, 67, 2,  66, 4, 66, 2,  67, 2, 66, 2, 64, 2,  62, 4, 69, 2,
    71, 2, 69, 1, 69, 1, 67, 1, 67, 1,  74, 2, 62, 2, 62, 1, 62, 1,  64, 2, 69, 2, 66, 2,  67, 6,
    -1, 0, 0, 0);
  Tune2B : Array[0..23] Of LongInt = (43, 43, 48, 45, 50, 52, 48, 50, 43, 43, 50, 43, 50, 43, 48, 50, 43, -1, 0, 0, 0, 0, 0, 0);
  { Mon beau sapin (O Tannenbaum), en sol (3/4) }
  Tune3 : Array[0..125] Of LongInt = (
    0, 4, 62, 2,
    67, 1, 67, 1, 67, 3, 69, 1,  71, 1, 71, 1, 71, 3, 71, 1,  69, 1, 71, 1, 72, 2, 66, 2,  69, 2, 67, 2, 62, 2,
    67, 1, 67, 1, 67, 3, 69, 1,  71, 1, 71, 1, 71, 3, 71, 1,  69, 1, 71, 1, 72, 2, 66, 2,  69, 2, 67, 2, 74, 2,
    74, 1, 71, 1, 76, 3, 74, 1,  74, 1, 72, 1, 72, 3, 72, 1,  72, 1, 69, 1, 74, 3, 72, 1,  72, 1, 71, 1, 71, 2, 62, 2,
    67, 1, 67, 1, 67, 3, 69, 1,  71, 1, 71, 1, 71, 3, 71, 1,  69, 1, 71, 1, 72, 2, 66, 2,  69, 2, 67, 4,
    -1, 0);
  Tune3B : Array[0..23] Of LongInt = (43, 43, 43, 50, 43, 43, 43, 50, 43, 52, 45, 50, 43, 43, 43, 50, 43, -1, 0, 0, 0, 0, 0, 0);
  TuneBar : Array[0..NTune - 1] Of LongInt = (8, 8, 6, 6);     { croches par mesure }
  TuneTempo : Array[0..NTune - 1] Of LongInt = (2205, 2100, 2000, 2150);  { echantillons par croche }

Var
  MTune, MNote, MLeft, MEighth, MSmp, MBarPos, MBar, MRoot : LongInt;
  LdPh, LdInc, LdEnv, LdOn, LdVib, LdTgt : LongInt;
  GtPh1, GtPh2, GtPh3, GtEnv, BsPh, BsEnv : LongInt;
  KkT, SnT, HhT, NzSeed, NzPrev, DrumBar : LongInt;
  MusicWant : LongInt;                         { air voulu (-1 : aucun) }

{ chaque air fait un nombre entier de mesures : les tableaux ont exactement
  la taille des notes (avant, le reste rempli de zeros ajoutait un silence
  de 8 a 15 croches a chaque reprise et decalait la mesure) }
Function TuneVal(T, I : LongInt) : LongInt; Register;
Begin
  TuneVal := -1;
  Case T Of
    0 : If I <= 103 Then TuneVal := Tune0[I];
    1 : If I <= 143 Then TuneVal := Tune1[I];
    2 : If I <= 113 Then TuneVal := Tune2[I];
    3 : If I <= 125 Then TuneVal := Tune3[I];
  End;
End;

Function TuneBass(T, B : LongInt) : LongInt; Register;
Var V : LongInt;
Begin
  V := -1;
  If (B >= 0) And (B <= 23) Then
    Case T Of
      0 : V := Tune0B[B];
      1 : V := Tune1B[B];
      2 : V := Tune2B[B];
      3 : V := Tune3B[B];
    End;
  TuneBass := V;
End;

Procedure InitNotes;
Var M : LongInt;
Begin
  For M := 0 To 127 Do
    If (M >= 24) And (M <= 108) Then PIncT[M] := Round(440 * Exp(Ln(2) * (M - 69) / 12) * 16777216 / SndRate)
    Else PIncT[M] := 0;
End;

Procedure MusReset(T : LongInt);
Begin
  MTune := T; MNote := 0; MLeft := 0; MEighth := 0; MSmp := 0; MBarPos := 0; MBar := 0;
  LdOn := 0; LdEnv := 0; LdPh := 0; LdInc := 0; LdVib := 0; LdTgt := 0;
  GtEnv := 0; BsEnv := 0; KkT := 9999; SnT := 9999; HhT := 9999; NzSeed := 777; NzPrev := 0;
  MRoot := 43;
End;

{ une croche de la musique : notes, accords, batterie }
Procedure MusEighth;
Var N, D, R, Bp : LongInt;
Begin
  If MTune < 0 Then Exit;
  { melodie }
  If MLeft <= 0 Then
  Begin
    N := TuneVal(MTune, MNote * 2);
    If N < 0 Then
    Begin
      MNote := 0; MBar := 0; MBarPos := 0;
      N := TuneVal(MTune, 0);
    End;
    D := TuneVal(MTune, MNote * 2 + 1);
    Inc(MNote);
    MLeft := MaxI(1, D);
    If N > 0 Then
    Begin
      LdTgt := PIncT[N + 12];
      If (LdOn = 0) Or (LdEnv < 200) Then LdInc := LdTgt;
      LdOn := 1; LdEnv := 4096; LdVib := 0;
    End
    Else LdOn := 0;
  End;
  Dec(MLeft);
  { accord de la mesure }
  If MBarPos = 0 Then
  Begin
    R := TuneBass(MTune, MBar);
    If R < 0 Then
    Begin
      MBar := 0;
      R := TuneBass(MTune, 0);
    End;
    MRoot := R;
  End;
  { guitare : croches etouffees, plus longues sur le premier temps }
  GtEnv := 4096;
  BsEnv := 4096;
  Bp := MBarPos;
  { batterie : grosse caisse aux temps 1 (et 3), caisse claire aux temps 2 et 4 }
  If TuneBar[MTune] = 8 Then
  Begin
    If (Bp = 0) Or (Bp = 4) Or (Bp = 5) Then KkT := 0;
    If (Bp = 2) Or (Bp = 6) Then SnT := 0;
  End
  Else
  Begin
    If Bp = 0 Then KkT := 0;
    If (Bp = 2) Or (Bp = 4) Then SnT := 0;
  End;
  HhT := 0;
  Inc(MBarPos);
  If MBarPos >= TuneBar[MTune] Then
  Begin
    MBarPos := 0;
    Inc(MBar);
  End;
End;

Function Noise : LongInt;
Begin
  NzSeed := (NzSeed * 1103515245 + 12345) And $7FFFFFFF;
  Noise := ((NzSeed Shr 16) And 255) - 128;
End;

{ un echantillon de musique (environ -100 a 100) }
Function MusSample : LongInt;
Var V, Ld, Gt, Bs, Dr, Ph, I, F : LongInt;
Begin
  If MTune < 0 Then
  Begin
    MusSample := 0;
    Exit;
  End;
  If MSmp = 0 Then MusEighth;
  Inc(MSmp);
  If MSmp >= TuneTempo[MTune] Then MSmp := 0;
  { melodie : carree a 25 %, vibrato qui vient apres l'attaque }
  Ld := 0;
  If LdOn <> 0 Then
  Begin
    LdInc := LdInc + (LdTgt - LdInc) Div 64;
    If LdVib < 2048 Then Inc(LdVib);
    I := LdInc + (LdInc Div 200) * SinT[(LdVib * 7) And 4095] Div 16384 * LdVib Div 2048;
    LdPh := (LdPh + I) And $FFFFFF;
    If LdEnv > 2600 Then LdEnv := LdEnv - 2;
    If ((LdPh Shr 22) And 3) = 0 Then Ld := 34 Else Ld := -12;
    Ld := Ld * LdEnv Div 4096;
  End
  Else If LdEnv > 0 Then LdEnv := 0;
  { guitare : quinte en dents de scie, saturee }
  Gt := 0;
  If GtEnv > 64 Then
  Begin
    F := PIncT[MRoot + 12];
    GtPh1 := (GtPh1 + F) And $FFFFFF;
    GtPh2 := (GtPh2 + F * 3 Div 2) And $FFFFFF;
    GtPh3 := (GtPh3 + F * 2 + 300) And $FFFFFF;
    V := ((GtPh1 Shr 16) - 128) + ((GtPh2 Shr 16) - 128) + ((GtPh3 Shr 16) - 128) Div 2;
    V := V * 2;
    If V > 120 Then V := 120;
    If V < -120 Then V := -120;
    Gt := V * GtEnv Div 4096 Div 5;
    GtEnv := GtEnv - GtEnv Div 900 - 1;
  End;
  { basse : carree sur la fondamentale }
  Bs := 0;
  If BsEnv > 64 Then
  Begin
    BsPh := (BsPh + PIncT[MRoot]) And $FFFFFF;
    If BsPh < $800000 Then Bs := 26 Else Bs := -26;
    Bs := Bs * BsEnv Div 4096;
    BsEnv := BsEnv - BsEnv Div 1500;
  End;
  { batterie }
  Dr := 0;
  If KkT < 900 Then
  Begin
    F := 1800000 - KkT * 1500;
    Ph := (KkT * KkT Div 2 + KkT * 300) And 4095;
    Dr := Dr + SinT[(KkT * (190 - KkT Div 8) * 4096 Div SndRate) And 4095] Div 300 * (900 - KkT) Div 900;
    Inc(KkT);
    If (F = 0) Or (Ph = 0) Then;
  End;
  If SnT < 1200 Then
  Begin
    Dr := Dr + Noise * (1200 - SnT) Div 1200 Div 3 + SinT[(SnT * 190 * 4096 Div SndRate) And 4095] Div 900 * (1200 - SnT) Div 1200;
    Inc(SnT);
  End;
  If HhT < 260 Then
  Begin
    V := Noise;
    Dr := Dr + (V - NzPrev) * (260 - HhT) Div 260 Div 9;
    NzPrev := V;
    Inc(HhT);
  End;
  MusSample := Ld + Gt + Bs + Dr;
End;

{ fabrique N echantillons a la position Fed de l'anneau }
Procedure Synth(N : LongInt);
Var K, M, L, Ph, P, A, V : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    M := 0;
    If (MusicOn <> 0) And (SoundOn <> 0) Then M := MusSample * 3 Div 4;
    For V := 0 To 2 Do
      If VxPos[V] < VxEnd[V] Then
      Begin
        M := M + (SndBuf[VxPos[V]] - 128);
        Inc(VxPos[V]);
      End;
    If M > 127 Then M := 127;
    If M < -127 Then M := -127;
    L := M * 200;
    P := LongInt(@SRing) + ((Fed + K) Mod RingS) * 16;
    For Ph := 1 To 4 Do
    Begin
      A := LastL + (L - LastL) * Ph Div 4;
      WrW(P, A And $FFFF); WrW(P + 2, A And $FFFF);
      P := P + 4;
    End;
    LastL := L;
  End;
End;

Procedure SndStop;
Begin
  If (StreamOn <> 0) And (FnStop <> 0) Then Dummy := DllCall5(FnStop, 0, 0, 0, 0, 0);
  StreamOn := 0;
End;

Procedure SndStart;
Begin
  StreamOn := 0; Fed := 0;
  If (SoundOn = 0) Or (TestMode <> 0) Or (FnStream = 0) Then Exit;
  FillChar(SRing, RingBytes, 0); LastL := 0; LastR := 0;
  Synth(2400);
  Fed := 2400;
  SndT0 := NowMs;
  If DllCall5(FnStream, LongInt(@SRing), RingBytes, OutRate, 16, 2) = 0 Then
  Begin
    StreamOn := 1;
    Dummy := DllCall5(FnFeed, Fed * 16, 0, 0, 0, 0);
  End;
End;

{ a chaque tic : ecrire le son 0,22 s en avance }
Procedure SndPump(Want : Boolean);
Var Played, Target, N, Lim : LongInt;
Begin
  If FnStream = 0 Then Exit;
  If MusicWant <> MTune Then MusReset(MusicWant);
  If (Not Want) Or (SoundOn = 0) Or (TestMode <> 0) Then
  Begin
    SndStop;
    Exit;
  End;
  If StreamOn = 0 Then
  Begin
    If (StrRetry = 0) Or (NowMs - StrRetry > 1000) Or (NowMs < StrRetry) Then
    Begin
      StrRetry := NowMs;
      SndStart;
    End;
    Exit;
  End;
  Played := DllCall5(FnFeed, Fed * 16, 0, 0, 0, 0);
  If Played < 0 Then
  Begin
    StreamOn := 0;
    Exit;
  End;
  Played := Played Div 16;
  Target := (NowMs - SndT0) * (SndRate Div 25) Div 40 + 2400;
  If Target < Played + 2400 Then
  Begin
    Target := Played + 2400;
    SndT0 := NowMs - (Target - 2400) * 40 Div (SndRate Div 25);
  End;
  Lim := Played + RingS - 256;
  If Target > Lim Then
  Begin
    Target := Lim;
    SndT0 := NowMs - (Target - 2400) * 40 Div (SndRate Div 25);
  End;
  N := Target - Fed;
  If N > 4000 Then N := 4000;
  If N > 0 Then
  Begin
    Synth(N);
    Fed := Fed + N;
    Dummy := DllCall5(FnFeed, Fed * 16, 0, 0, 0, 0);
  End;
End;

{ avant une boite modale : presque un anneau d'avance }
Procedure SndAhead;
Var Played, N : LongInt;
Begin
  If StreamOn = 0 Then Exit;
  Played := DllCall5(FnFeed, Fed * 16, 0, 0, 0, 0);
  If Played < 0 Then
  Begin
    StreamOn := 0;
    Exit;
  End;
  N := Played Div 16 + RingS - 512 - Fed;
  If N > 0 Then
  Begin
    Synth(N);
    Fed := Fed + N;
    Dummy := DllCall5(FnFeed, Fed * 16, 0, 0, 0, 0);
  End;
End;

Procedure PlaySnd(N : LongInt);
Var T, V, Best : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (N < 0) Or (N >= NSnd) Or (SndLen[N] = 0) Then Exit;
  If (FnStream <> 0) And (StreamOn <> 0) Then
  Begin
    { voix libre, sinon celle de plus faible priorite }
    Best := -1;
    For V := 0 To 2 Do
      If (Best < 0) And (VxPos[V] >= VxEnd[V]) Then Best := V;
    If Best < 0 Then
    Begin
      Best := 0;
      For V := 1 To 2 Do
        If VxPri[V] < VxPri[Best] Then Best := V;
      If VxPri[Best] > SndPri[N] Then Exit;
    End;
    VxPos[Best] := SndOfs[N]; VxEnd[Best] := SndOfs[N] + SndLen[N]; VxPri[Best] := SndPri[N];
    Exit;
  End;
  If MdmFn = 0 Then Exit;
  T := NowMs;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ==================================================================== }
{ Textures (64 x 64), fabriquees pour chaque episode                    }
{ ==================================================================== }

Var
  TexAll : Array[0..(NTex + NPool) * 4096 - 1] Of Byte;  { par colonnes : t * 4096 + x * 64 + y }
  TT : Array[0..4095] Of Byte;                           { texture en cours (par lignes) }

Procedure TPut(X, Y, C : LongInt); Register;
Begin
  If (X >= 0) And (X < 64) And (Y >= 0) And (Y < 64) Then TT[Y * 64 + X] := C;
End;

Function TGet(X, Y : LongInt) : LongInt; Register;
Begin
  TGet := TT[(Y And 63) * 64 + (X And 63)];
End;

Procedure TRect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do TPut(X, Y, C);
End;

{ bruit : niveau L0 + variation de +-Va sur la teinte H }
Procedure TNoise(H, L0, Va, S : LongInt);
Var X, Y : LongInt;
Begin
  For Y := 0 To 63 Do
    For X := 0 To 63 Do TT[Y * 64 + X] := CHue(H, L0 + (Hash(X, Y, S) * (2 * Va + 1)) Div 256 - Va);
End;

{ bruit ajoute (assombrit ou eclaircit) dans un rectangle }
Procedure TGrain(X1, Y1, X2, Y2, Va, S : LongInt);
Var X, Y, C : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
    Begin
      C := TGet(X, Y);
      TPut(X, Y, CHue(C Shr 4, (C And 15) + (Hash(X, Y, S) * (2 * Va + 1)) Div 256 - Va));
    End;
End;

{ relief : bord haut et gauche eclaircis, bas et droite assombris }
Procedure TBevel(X1, Y1, X2, Y2, D : LongInt);
Var X, Y, C : LongInt;
Begin
  For X := X1 To X2 Do
  Begin
    C := TGet(X, Y1); TPut(X, Y1, CHue(C Shr 4, (C And 15) + D));
    C := TGet(X, Y2); TPut(X, Y2, CHue(C Shr 4, (C And 15) - D));
  End;
  For Y := Y1 + 1 To Y2 - 1 Do
  Begin
    C := TGet(X1, Y); TPut(X1, Y, CHue(C Shr 4, (C And 15) + D));
    C := TGet(X2, Y); TPut(X2, Y, CHue(C Shr 4, (C And 15) - D));
  End;
End;

Procedure TShade(X1, Y1, X2, Y2, D : LongInt);
Var X, Y, C : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
    Begin
      C := TGet(X, Y);
      TPut(X, Y, CHue(C Shr 4, (C And 15) + D));
    End;
End;

Procedure TRivet(X, Y, H : LongInt);
Begin
  TPut(X, Y, CHue(H, 14)); TPut(X + 1, Y, CHue(H, 11)); TPut(X, Y + 1, CHue(H, 10)); TPut(X + 1, Y + 1, CHue(H, 4));
End;

Procedure TDisc(Cx, Cy, R, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := -R To R Do
    For X := -R To R Do
      If X * X + Y * Y <= R * R + R Then TPut(Cx + X, Cy + Y, C);
End;

Procedure TRing(Cx, Cy, R, C : LongInt);
Var X, Y, D : LongInt;
Begin
  For Y := -R To R Do
    For X := -R To R Do
    Begin
      D := X * X + Y * Y;
      If (D <= R * R + R) And (D >= (R - 1) * (R - 1) - R + 1) Then TPut(Cx + X, Cy + Y, C);
    End;
End;

Procedure TLine(X1, Y1, X2, Y2, C : LongInt);
Var N, K : LongInt;
Begin
  N := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  If N = 0 Then N := 1;
  For K := 0 To N Do TPut(X1 + (X2 - X1) * K Div N, Y1 + (Y2 - Y1) * K Div N, C);
End;

{ texte en police 8 x 16 (ou petite 7 x 8 si Small) }
Procedure TText(X, Y : LongInt; S : String; C : LongInt; Small : Boolean);
Var I, R, K, B, H : LongInt;
Begin
  If FontH = 0 Then Exit;
  If Small Then H := FontH Div 2 Else H := FontH;
  For I := 1 To Length(S) Do
    For R := 0 To H - 1 Do
    Begin
      If Small Then B := Font[Ord(S[I]) * FontH + R * 2] Or Font[Ord(S[I]) * FontH + R * 2 + 1]
      Else B := Font[Ord(S[I]) * FontH + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          If Small Then TPut(X + (I - 1) * 7 + K, Y + R, C) Else TPut(X + (I - 1) * 8 + K, Y + R, C);
        End;
    End;
End;

{ briques : Rows rangees, Cols par rangee, joints de couleur Mc }
Procedure TBricks(H, L0, Rows, Cols, Mc, S : LongInt);
Var X, Y, R, Bh, Bw, Ofs, Bx, Lv : LongInt;
Begin
  Bh := 64 Div Rows; Bw := 64 Div Cols;
  For Y := 0 To 63 Do
  Begin
    R := Y Div Bh;
    If Odd(R) Then Ofs := Bw Div 2 Else Ofs := 0;
    For X := 0 To 63 Do
    Begin
      Bx := ((X + Ofs) Mod 64) Div Bw;
      Lv := L0 + Hash(Bx, R, S) Mod 3 - 1 + (Hash(X, Y, S + 1) * 3) Div 256 - 1;
      If (Y Mod Bh = 0) Or ((X + Ofs) Mod Bw = 0) Then TT[Y * 64 + X] := Mc
      Else If (Y Mod Bh = 1) Then TT[Y * 64 + X] := CHue(H, Lv + 2)
      Else If (Y Mod Bh = Bh - 1) Then TT[Y * 64 + X] := CHue(H, Lv - 2)
      Else TT[Y * 64 + X] := CHue(H, Lv);
    End;
  End;
End;

{ taches de rouille, de mousse ou de suie }
Procedure TStains(H, L, N, S : LongInt);
Var K, Cx, Cy, R, X, Y : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    Cx := Hash(K, 1, S) Mod 64; Cy := Hash(K, 2, S) Mod 64; R := 2 + Hash(K, 3, S) Mod 5;
    For Y := -R To R Do
      For X := -R To R Do
        If (X * X + Y * Y <= R * R) And (Hash(Cx + X, Cy + Y, S + 9) < 170) Then
          TPut((Cx + X) And 63, (Cy + Y) And 63, CHue(H, L + Hash(X, Y, S) Mod 3 - 1));
  End;
End;

{ ranger TT dans la texture N (par colonnes) }
Procedure TStore(N : LongInt);
Var X, Y, B : LongInt;
Begin
  B := N * 4096;
  For X := 0 To 63 Do
    For Y := 0 To 63 Do TexAll[B + X * 64 + Y] := TT[Y * 64 + X];
End;

Procedure TLoad(N : LongInt);
Var X, Y, B : LongInt;
Begin
  B := N * 4096;
  For X := 0 To 63 Do
    For Y := 0 To 63 Do TT[Y * 64 + X] := TexAll[B + X * 64 + Y];
End;

{ petit Smiling peint (affiches, bannieres, embleme) }
Procedure TSmiley(Cx, Cy, R, H : LongInt);
Var X, Y : LongInt;
Begin
  TDisc(Cx, Cy, R, CHue(H, 11));
  TRing(Cx, Cy, R, C_OUT);
  TDisc(Cx - R Div 3, Cy - R Div 3, MaxI(1, R Div 6), C_OUT);
  TDisc(Cx + R Div 3, Cy - R Div 3, MaxI(1, R Div 6), C_OUT);
  For X := -R * 2 Div 3 To R * 2 Div 3 Do
  Begin
    Y := Cy + R Div 4 + (R * R * 4 Div 9 - X * X) * 2 Div (3 * MaxI(1, R));
    TPut(Cx + X, Y, C_OUT);
    TPut(Cx + X, Y - 1, C_OUT);
  End;
End;

{ ---- murs de chaque episode ---- }

Procedure WallE1(K : LongInt);
Var X, Y, I, C : LongInt;
Begin
  Case K Of
    0 : Begin                                  { panneaux metalliques sarcelle rivetes }
          TNoise(H_E1, 8, 1, 11);
          For I := 0 To 1 Do
            For C := 0 To 1 Do TBevel(C * 32, I * 32, C * 32 + 31, I * 32 + 31, 2);
          For I := 0 To 1 Do
            For C := 0 To 1 Do
            Begin
              TRivet(C * 32 + 3, I * 32 + 3, H_E1); TRivet(C * 32 + 27, I * 32 + 3, H_E1);
              TRivet(C * 32 + 3, I * 32 + 27, H_E1); TRivet(C * 32 + 27, I * 32 + 27, H_E1);
            End;
          TStains(H_E2, 6, 4, 12);
        End;
    1 : Begin                                  { tole ondulee rouillee }
          For Y := 0 To 63 Do
            For X := 0 To 63 Do TT[Y * 64 + X] := CHue(H_E1, 6 + SinT[(X * 4096 Div 8) And 4095] * 3 Div 16384 + Hash(X, Y, 21) Mod 2);
          TStains(H_E2, 7, 9, 22);
          TStains(H_E2, 4, 4, 23);
          TRect(0, 0, 63, 1, CHue(H_STEEL, 4)); TRect(0, 62, 63, 63, CHue(H_STEEL, 3));
        End;
    2 : Begin                                  { briques sombres }
          TBricks(H_E3, 7, 8, 4, CHue(H_GRAY, 3), 31);
          TStains(H_E1, 5, 3, 32);
        End;
    3 : Begin                                  { etageres de jouets }
          TNoise(H_BRN, 3, 1, 41);
          For I := 0 To 2 Do
          Begin
            TRect(0, I * 21 + 18, 63, I * 21 + 20, CHue(H_BRN, 9));
            TRect(0, I * 21 + 20, 63, I * 21 + 20, CHue(H_BRN, 5));
            X := 2;
            C := 0;
            While X < 58 Do
            Begin
              Y := 5 + Hash(X, I, 42) Mod 8;
              Case (C + I) Mod 5 Of
                0 : Begin TRect(X, I * 21 + Y, X + 8, I * 21 + 17, CHue(H_RED, 10)); TRect(X + 4, I * 21 + Y, X + 4, I * 21 + 17, CHue(H_YEL, 13)); End;
                1 : TDisc(X + 4, I * 21 + 13, 4, CHue(H_BLUE, 11));
                2 : Begin TRect(X, I * 21 + Y, X + 7, I * 21 + 17, CHue(H_GRN, 10)); TBevel(X, I * 21 + Y, X + 7, I * 21 + 17, 2); End;
                3 : Begin TDisc(X + 4, I * 21 + 11, 3, CHue(H_BRN, 10)); TRect(X + 1, I * 21 + 13, X + 7, I * 21 + 17, CHue(H_BRN, 9)); End;
                4 : Begin TRect(X, I * 21 + Y, X + 8, I * 21 + 17, CHue(H_PINK, 10)); TRect(X, I * 21 + Y + 3, X + 8, I * 21 + Y + 3, CHue(H_YEL, 13)); End;
              End;
              X := X + 11;
              Inc(C);
            End;
          End;
          TBevel(0, 0, 63, 63, 2);
        End;
    4 : Begin                                  { panneau de machine : cadrans et voyants }
          TNoise(H_STEEL, 6, 1, 51);
          TRect(4, 4, 59, 59, CHue(H_E1, 5)); TBevel(4, 4, 59, 59, -2);
          TDisc(18, 20, 9, CHue(H_GRAY, 14)); TRing(18, 20, 9, C_OUT); TLine(18, 20, 24, 15, CHue(H_RED, 9));
          TDisc(45, 20, 9, CHue(H_GRAY, 14)); TRing(45, 20, 9, C_OUT); TLine(45, 20, 40, 26, CHue(H_RED, 9));
          For I := 0 To 4 Do TDisc(12 + I * 10, 40, 2, CHue(H_GLOW, 14 - (I Mod 2) * 4));
          For I := 0 To 3 Do TRect(10 + I * 12, 48, 16 + I * 12, 55, CHue(H_GRAY, 3 + I * 2));
        End;
    5 : Begin                                  { caisses en bois }
          TNoise(H_BRN, 8, 1, 61);
          For Y := 0 To 63 Do
            For X := 0 To 63 Do
              If Hash(X Div 2, Y Div 16, 62) < 40 Then TT[Y * 64 + X] := CHue(H_BRN, 6);
          TBevel(0, 0, 31, 31, 2); TBevel(32, 0, 63, 31, 2); TBevel(0, 32, 31, 63, 2); TBevel(32, 32, 63, 63, 2);
          TLine(1, 1, 30, 30, CHue(H_BRN, 5)); TLine(33, 33, 62, 62, CHue(H_BRN, 5));
          TLine(33, 30, 62, 1, CHue(H_BRN, 5)); TLine(1, 62, 30, 33, CHue(H_BRN, 5));
        End;
    6 : Begin                                  { affiche de Noel sur metal }
          TNoise(H_E1, 7, 1, 71);
          TRect(10, 6, 53, 57, CHue(H_GRAY, 14)); TBevel(10, 6, 53, 57, -1);
          For I := 0 To 14 Do TLine(32 - I, 14 + I * 2, 32 + I, 14 + I * 2, CHue(H_GRN, 8 + I Mod 3));
          For I := 0 To 14 Do TLine(32 - I, 15 + I * 2, 32 + I, 15 + I * 2, CHue(H_GRN, 7));
          TRect(30, 44, 34, 49, CHue(H_BRN, 6));
          TDisc(32, 12, 2, CHue(H_YEL, 14));
          TDisc(27, 30, 1, CHue(H_RED, 11)); TDisc(36, 36, 1, CHue(H_BLUE, 12)); TDisc(30, 40, 1, CHue(H_YEL, 12));
          TText(13, 51, 'NOEL', CHue(H_RED, 9), True);
        End;
    7 : Begin                                  { tuyaux }
          TNoise(H_E3, 5, 1, 81);
          For I := 0 To 2 Do
            For Y := 0 To 9 Do
              For X := 0 To 63 Do TPut(X, I * 21 + 4 + Y, CHue(H_E1, 4 + (10 - AbsI(Y * 2 - 9)) * 9 Div 10));
          For I := 0 To 2 Do
          Begin
            TRect(20, I * 21 + 3, 23, I * 21 + 15, CHue(H_STEEL, 9));
            TRect(50, I * 21 + 3, 53, I * 21 + 15, CHue(H_STEEL, 9));
          End;
        End;
  End;
End;

Procedure WallE2(K : LongInt);
Var X, Y, I, C : LongInt;
Begin
  Case K Of
    0 : Begin                                  { carrelage de laboratoire }
          For Y := 0 To 63 Do
            For X := 0 To 63 Do
              If (X Mod 16 = 0) Or (Y Mod 16 = 0) Then TT[Y * 64 + X] := CHue(H_E2, 5)
              Else TT[Y * 64 + X] := CHue(H_E2, 10 + Hash(X Div 16, Y Div 16, 91) Mod 2 + Hash(X, Y, 92) Mod 2);
          TRect(0, 40, 63, 44, CHue(H_E1, 9));
          TStains(H_E3, 6, 3, 93);
        End;
    1 : Begin                                  { briques rouges sombres }
          TBricks(H_E1, 7, 8, 4, CHue(H_GRAY, 2), 101);
        End;
    2 : Begin                                  { panneau d'instruments }
          TNoise(H_E3, 6, 1, 111);
          TRect(6, 6, 57, 30, CHue(H_GRAY, 1)); TBevel(6, 6, 57, 30, -2);
          For X := 8 To 55 Do TPut(X, 18 + SinT[(X * 4096 Div 16) And 4095] * 7 Div 16384, CHue(H_GLOW, 13));
          For I := 0 To 5 Do TDisc(10 + I * 9, 40, 2, CHue(H_GLOW, 10 + (I Mod 3) * 2));
          For I := 0 To 5 Do TDisc(10 + I * 9, 48, 2, CHue(H_RED, 8 + (I Mod 2) * 4));
          TRect(8, 54, 55, 58, CHue(H_STEEL, 7));
        End;
    3 : Begin                                  { vitre de gelee verte }
          TNoise(H_E1, 6, 1, 121);
          TRect(10, 6, 53, 57, CHue(H_STEEL, 8)); TBevel(10, 6, 53, 57, 2);
          For Y := 9 To 54 Do
            For X := 13 To 50 Do TPut(X, Y, CHue(H_GLOW, 8 + (Y - 9) * 6 Div 46 + Hash(X, Y, 122) Mod 2));
          For I := 0 To 6 Do TDisc(16 + Hash(I, 1, 123) Mod 32, 14 + Hash(I, 2, 123) Mod 36, 1 + I Mod 2, CHue(H_GLOW, 15));
        End;
    4 : Begin                                  { plaques rouges rivetees }
          TNoise(H_E1, 8, 1, 131);
          TBevel(0, 0, 63, 31, 2); TBevel(0, 32, 63, 63, 2);
          For I := 0 To 3 Do
          Begin
            TRivet(4 + I * 18, 3, H_E1); TRivet(4 + I * 18, 28, H_E1); TRivet(4 + I * 18, 35, H_E1); TRivet(4 + I * 18, 60, H_E1);
          End;
        End;
    5 : Begin                                  { armoires de laboratoire }
          TNoise(H_E2, 9, 1, 141);
          TBevel(1, 1, 30, 62, 2); TBevel(33, 1, 62, 62, 2);
          TRect(26, 28, 27, 36, CHue(H_STEEL, 5)); TRect(36, 28, 37, 36, CHue(H_STEEL, 5));
          TRect(4, 40, 27, 41, CHue(H_E1, 8)); TRect(36, 40, 59, 41, CHue(H_E1, 8));
          TText(5, 8, 'LABO', CHue(H_E1, 7), True);
        End;
    6 : Begin                                  { tuyaux verts }
          TNoise(H_E3, 5, 1, 151);
          For I := 0 To 3 Do
            For X := 0 To 9 Do
              For Y := 0 To 63 Do TPut(I * 16 + 3 + X, Y, CHue(H_GRN, 3 + (10 - AbsI(X * 2 - 9)) * 8 Div 10));
          For I := 0 To 3 Do TRect(I * 16 + 2, 30, I * 16 + 13, 33, CHue(H_STEEL, 9));
        End;
    7 : Begin                                  { grille de ventilation }
          TNoise(H_E1, 7, 1, 161);
          TRect(8, 8, 55, 55, CHue(H_GRAY, 2));
          For Y := 10 To 53 Do
            If Y Mod 4 < 2 Then TRect(10, Y, 53, Y, CHue(H_STEEL, 7 + (Y Mod 4)));
          TBevel(8, 8, 55, 55, -2);
          TRivet(4, 4, H_E1); TRivet(58, 4, H_E1); TRivet(4, 58, H_E1); TRivet(58, 58, H_E1);
        End;
  End;
  If C = 0 Then;
End;

Procedure WallE3(K : LongInt);
Var X, Y, I, C : LongInt;
Begin
  Case K Of
    0 : Begin                                  { blocs de pierre }
          TBricks(H_E1, 8, 4, 2, CHue(H_GRAY, 2), 171);
          TGrain(0, 0, 63, 63, 1, 172);
        End;
    1 : Begin                                  { pierre sombre rugueuse }
          TNoise(H_E2, 6, 2, 181);
          TBricks(H_E2, 6, 4, 3, CHue(H_GRAY, 1), 182);
          TGrain(0, 0, 63, 63, 2, 183);
        End;
    2 : Begin                                  { pierre avec torche }
          TBricks(H_E1, 7, 4, 2, CHue(H_GRAY, 2), 191);
          TRect(29, 30, 34, 50, CHue(H_BRN, 5)); TRect(27, 28, 36, 31, CHue(H_STEEL, 6));
          For Y := 10 To 28 Do
            For X := 24 To 39 Do
              If AbsI(X - 31) * 28 < (Y - 6) * 8 Then TPut(X, Y, CHue(H_GLOW, 8 + (Y - 10) Div 3));
          TDisc(31, 22, 3, CHue(H_YEL, 15));
        End;
    3 : Begin                                  { banniere royale }
          TBricks(H_E1, 7, 4, 2, CHue(H_GRAY, 2), 201);
          TRect(14, 0, 49, 52, CHue(H_RED, 8));
          For X := 14 To 49 Do TRect(X, 52, X, 52 + 8 - AbsI(X - 31) Div 2, CHue(H_RED, 8));
          TRect(14, 0, 15, 52, CHue(H_YEL, 12)); TRect(48, 0, 49, 52, CHue(H_YEL, 12));
          TSmiley(31, 24, 11, H_YEL);
        End;
    4 : Begin                                  { roche fissuree de lave }
          TNoise(H_E2, 4, 2, 211);
          For I := 0 To 5 Do
          Begin
            X := Hash(I, 1, 212) Mod 64; Y := 0;
            While Y < 64 Do
            Begin
              TPut(X And 63, Y, CHue(H_GLOW, 12)); TPut((X + 1) And 63, Y, CHue(H_GLOW, 9));
              X := X + Hash(X, Y, 213) Mod 3 - 1;
              Inc(Y);
            End;
          End;
        End;
    5 : Begin                                  { bois de chateau }
          For Y := 0 To 63 Do
            For X := 0 To 63 Do TT[Y * 64 + X] := CHue(H_BRN, 5 + Hash(X Div 8, Y Div 64, 221) Mod 2 + Hash(X, Y Div 3, 222) Mod 2);
          For X := 0 To 7 Do TRect(X * 8, 0, X * 8, 63, CHue(H_BRN, 2));
          TRect(0, 10, 63, 14, CHue(H_STEEL, 5)); TRect(0, 48, 63, 52, CHue(H_STEEL, 5));
          For X := 0 To 3 Do
          Begin
            TRivet(X * 16 + 6, 11, H_STEEL); TRivet(X * 16 + 6, 49, H_STEEL);
          End;
        End;
    6 : Begin                                  { mur dore }
          TBricks(H_E1, 9, 4, 2, CHue(H_GRAY, 3), 231);
          TRect(0, 26, 63, 37, CHue(H_YEL, 10)); TBevel(0, 26, 63, 37, 2);
          For I := 0 To 3 Do TDisc(8 + I * 16, 31, 3, CHue(H_RED, 9));
        End;
    7 : Begin                                  { grille de prison }
          TBricks(H_E2, 6, 4, 2, CHue(H_GRAY, 1), 241);
          TRect(6, 6, 57, 57, CHue(H_GRAY, 1));
          For I := 0 To 5 Do TRect(9 + I * 9, 6, 11 + I * 9, 57, CHue(H_STEEL, 8));
          TRect(6, 14, 57, 16, CHue(H_STEEL, 7)); TRect(6, 46, 57, 48, CHue(H_STEEL, 7));
        End;
  End;
  If C = 0 Then;
End;

{ porte de l'episode, puis variantes (cles, interrupteur, gardien, minuterie) }
Procedure DoorBase(E : LongInt);
Var X, Y : LongInt;
Begin
  Case E Of
    0 : Begin
          TNoise(H_STEEL, 8, 1, 301);
          For Y := 0 To 7 Do
            For X := 0 To 63 Do
              If ((X + Y) Div 4) Mod 2 = 0 Then TPut(X, Y + 54, CHue(H_YEL, 11)) Else TPut(X, Y + 54, CHue(H_GRAY, 2));
          TBevel(0, 0, 63, 63, 2); TRect(31, 0, 32, 53, CHue(H_STEEL, 4));
          TRect(4, 20, 27, 24, CHue(H_E1, 7)); TRect(36, 20, 59, 24, CHue(H_E1, 7));
        End;
    1 : Begin
          TNoise(H_E2, 10, 1, 311);
          TRect(0, 0, 63, 5, CHue(H_E1, 8)); TRect(0, 58, 63, 63, CHue(H_E1, 8));
          TRect(20, 14, 43, 34, CHue(H_TEAL, 6)); TBevel(20, 14, 43, 34, -2);
          TBevel(0, 0, 63, 63, 2); TRect(31, 6, 32, 57, CHue(H_E2, 6));
        End;
  Else
    Begin
      For Y := 0 To 63 Do
        For X := 0 To 63 Do TT[Y * 64 + X] := CHue(H_BRN, 5 + Hash(X Div 10, 0, 321) Mod 2 + Hash(X, Y Div 4, 322) Mod 2);
      For X := 0 To 6 Do TRect(X * 10, 0, X * 10, 63, CHue(H_BRN, 2));
      TRect(0, 8, 63, 12, CHue(H_STEEL, 6)); TRect(0, 51, 63, 55, CHue(H_STEEL, 6));
      TDisc(50, 32, 3, CHue(H_STEEL, 11));
    End;
  End;
End;

{ cle (icone) de la couleur H }
Procedure TKeyIcon(Cx, Cy, H : LongInt);
Begin
  TRing(Cx - 6, Cy, 5, CHue(H, 13)); TRing(Cx - 6, Cy, 4, CHue(H, 10));
  TRect(Cx - 1, Cy - 1, Cx + 10, Cy + 1, CHue(H, 12));
  TRect(Cx + 6, Cy + 1, Cx + 7, Cy + 4, CHue(H, 12)); TRect(Cx + 9, Cy + 1, Cx + 10, Cy + 5, CHue(H, 12));
End;

Procedure MakeDoors(E : LongInt);
Var I : LongInt;
Begin
  DoorBase(E); TStore(T_DOOR);
  For I := 0 To 2 Do
  Begin
    DoorBase(E);
    Case I Of
      0 : TRect(0, 26, 63, 37, CHue(H_RED, 9));
      1 : TRect(0, 26, 63, 37, CHue(H_BLUE, 10));
      2 : TRect(0, 26, 63, 37, CHue(H_YEL, 11));
    End;
    TBevel(0, 26, 63, 37, 2);
    TRect(22, 25, 41, 38, CHue(H_GRAY, 2));
    Case I Of
      0 : TKeyIcon(31, 31, H_RED);
      1 : TKeyIcon(31, 31, H_BLUE);
      2 : TKeyIcon(31, 31, H_YEL);
    End;
    TStore(T_DOORR + I);
  End;
  { porte a interrupteur : bandes et voyant }
  DoorBase(E);
  For I := 0 To 7 Do TRect(I * 8, 26, I * 8 + 3, 37, CHue(H_ORA, 10));
  TDisc(31, 31, 4, CHue(H_RED, 12)); TRing(31, 31, 4, C_OUT);
  TStore(T_DOORS);
  { porte du gardien : grand Smiling dore }
  DoorBase(E);
  TRect(8, 8, 55, 55, CHue(H_GRAY, 2)); TBevel(8, 8, 55, 55, -2);
  TSmiley(31, 31, 18, H_YEL);
  TStore(T_DOORG);
  { porte temporisee : horloge }
  DoorBase(E);
  TDisc(31, 31, 10, CHue(H_GRAY, 14)); TRing(31, 31, 10, C_OUT);
  TLine(31, 31, 31, 24, C_OUT); TLine(31, 31, 36, 33, C_OUT);
  TStore(T_DOORT);
End;

Procedure MakeTextures(E : LongInt);
Var K, X, Y, I : LongInt;
Begin
  EpHues(E);
  For K := 0 To 7 Do
  Begin
    Case E Of
      0 : WallE1(K);
      1 : WallE2(K);
    Else
      WallE3(K);
    End;
    TStore(T_WALL0 + K);
  End;
  { couloirs et montants des portes }
  Case E Of
    0 : Begin TNoise(H_E1, 5, 1, 401); TBevel(0, 0, 63, 63, 1); TRect(0, 30, 63, 33, CHue(H_E1, 3)); End;
    1 : Begin TNoise(H_E1, 5, 1, 402); TRect(0, 40, 63, 42, CHue(H_E2, 8)); End;
  Else
    Begin TBricks(H_E2, 5, 8, 2, CHue(H_GRAY, 1), 403); End;
  End;
  TStore(T_CORR);
  TNoise(H_STEEL, 7, 1, 404);
  For Y := 0 To 63 Do
    If (Y Div 8) Mod 2 = 0 Then TRect(0, Y, 63, Y, CHue(H_STEEL, 9));
  TStore(T_JAMB);
  MakeDoors(E);
  { interrupteurs : sur le premier mur }
  For I := 0 To 1 Do
  Begin
    TLoad(T_WALL0);
    TRect(20, 14, 43, 49, CHue(H_STEEL, 8)); TBevel(20, 14, 43, 49, 2);
    TRect(29, 20, 34, 43, CHue(H_GRAY, 2));
    If I = 0 Then
    Begin
      TRect(30, 32, 33, 42, CHue(H_STEEL, 12)); TDisc(31, 42, 3, CHue(H_RED, 10));
      TDisc(31, 17, 1, CHue(H_RED, 13));
    End
    Else
    Begin
      TRect(30, 21, 33, 31, CHue(H_STEEL, 12)); TDisc(31, 21, 3, CHue(H_GRN, 11));
      TDisc(31, 17, 1, CHue(H_GRN, 14));
    End;
    TStore(T_SWOFF + I);
  End;
  { sortie et sortie secrete }
  For I := 0 To 1 Do
  Begin
    TLoad(T_WALL0);
    TRect(6, 10, 57, 53, CHue(H_GRAY, 2)); TBevel(6, 10, 57, 53, -2);
    If I = 0 Then
    Begin
      TRect(9, 13, 54, 30, CHue(H_GRN, 8)); TText(11, 18, 'SORTIE', CHue(H_GRN, 15), True);
      For X := 0 To 8 Do TLine(24 + X, 36 + X, 24 + X, 50 - X, CHue(H_GRN, 12));
      TRect(16, 41, 24, 45, CHue(H_GRN, 12));
    End
    Else
    Begin
      TRect(9, 13, 54, 30, CHue(H_VIO, 8)); TText(11, 18, 'SECRET', CHue(H_VIO, 15), True);
      TDisc(31, 42, 6, CHue(H_YEL, 13)); TRing(31, 42, 6, C_OUT);
    End;
    TStore(T_EXIT + I);
  End;
  { mur d'ascenseur }
  TNoise(H_STEEL, 7, 1, 411);
  For Y := 0 To 63 Do
    For X := 0 To 5 Do
    Begin
      If ((X + Y) Div 3) Mod 2 = 0 Then I := CHue(H_YEL, 11) Else I := CHue(H_GRAY, 2);
      TPut(X, Y, I); TPut(63 - X, Y, I);
    End;
  TRect(22, 12, 41, 51, CHue(H_GRAY, 3)); TBevel(22, 12, 41, 51, -2);
  For I := 0 To 5 Do TLine(31 - I, 18 + I, 32 + I, 18 + I, CHue(H_GLOW, 13));
  For I := 0 To 5 Do TLine(31 - I, 45 - I, 32 + I, 45 - I, CHue(H_GLOW, 13));
  TStore(T_LIFTW);
  { machine a sourires (allumee, eteinte) }
  For I := 0 To 1 Do
  Begin
    TNoise(H_STEEL, 6, 1, 421);
    TRect(4, 4, 59, 59, CHue(H_GRAY, 2)); TBevel(4, 4, 59, 59, 2);
    For K := 0 To 7 Do
      TDisc(31 + CosA(K * 512) * 22 Div 16384, 31 + SinA(K * 512) * 22 Div 16384, 3, CHue(H_STEEL, 9));
    TRing(31, 31, 20, CHue(H_STEEL, 10));
    If I = 0 Then TSmiley(31, 31, 15, H_YEL) Else TSmiley(31, 31, 15, H_GRAY);
    If I = 0 Then
    Begin
      TDisc(10, 10, 2, CHue(H_RED, 14)); TDisc(53, 10, 2, CHue(H_GRN, 14));
    End;
    TStore(T_MACH + I);
  End;
  { sols }
  Case E Of
    0 : Begin
          { grille metallique }
          TNoise(H_STEEL, 5, 1, 501);
          For Y := 0 To 63 Do
            For X := 0 To 63 Do
              If (X Mod 8 = 0) Or (Y Mod 8 = 0) Then TPut(X, Y, CHue(H_STEEL, 3))
              Else If (X Mod 8 = 1) Or (Y Mod 8 = 1) Then TPut(X, Y, CHue(H_STEEL, 8));
          TStore(T_FLOOR0);
          TNoise(H_E3, 6, 1, 502); TStains(H_E3, 4, 3, 503); TStore(T_FLOOR0 + 1);
          For Y := 0 To 63 Do
            For X := 0 To 63 Do TT[Y * 64 + X] := CHue(H_BRN, 6 + Hash(X Div 64, Y Div 8, 504) Mod 2 + Hash(X Div 4, Y, 505) Mod 2);
          For Y := 0 To 7 Do TRect(0, Y * 8, 63, Y * 8, CHue(H_BRN, 3));
          TStore(T_FLOOR0 + 2);
          For Y := 0 To 63 Do
            For X := 0 To 63 Do
              If ((X Div 16) + (Y Div 16)) Mod 2 = 0 Then TT[Y * 64 + X] := CHue(H_E1, 6) Else TT[Y * 64 + X] := CHue(H_E3, 8);
          TStore(T_FLOOR0 + 3);
          TNoise(H_E1, 3, 1, 511); TBevel(0, 0, 31, 31, 1); TBevel(32, 0, 63, 31, 1); TBevel(0, 32, 31, 63, 1);
          TBevel(32, 32, 63, 63, 1); TStore(T_CEIL0);
          TNoise(H_GRAY, 4, 1, 512); TStore(T_CEIL0 + 1);
          TNoise(H_E3, 3, 1, 513); For Y := 0 To 3 Do TRect(0, Y * 16, 63, Y * 16 + 1, CHue(H_E1, 2)); TStore(T_CEIL0 + 2);
        End;
    1 : Begin
          For Y := 0 To 63 Do
            For X := 0 To 63 Do
              If (X Mod 16 = 0) Or (Y Mod 16 = 0) Then TT[Y * 64 + X] := CHue(H_E3, 3)
              Else TT[Y * 64 + X] := CHue(H_E1, 5 + Hash(X Div 16, Y Div 16, 521) Mod 2);
          TStore(T_FLOOR0);
          TNoise(H_STEEL, 5, 1, 522);
          For Y := 0 To 63 Do
            For X := 0 To 63 Do
              If ((X + Y * 2) Mod 12 = 0) Then TPut(X, Y, CHue(H_STEEL, 9));
          TStore(T_FLOOR0 + 1);
          TNoise(H_GRAY, 3, 1, 523);
          For Y := 0 To 63 Do
            For X := 0 To 63 Do
              If (X Mod 6 < 2) Then TPut(X, Y, CHue(H_STEEL, 6));
          TStore(T_FLOOR0 + 2);
          TNoise(H_E3, 5, 1, 524); TStains(H_GRN, 3, 2, 525); TStore(T_FLOOR0 + 3);
          TNoise(H_E3, 3, 1, 531); TStore(T_CEIL0);
          TNoise(H_E1, 2, 1, 532); TStore(T_CEIL0 + 1);
          TNoise(H_GRAY, 3, 1, 533); TStore(T_CEIL0 + 2);
        End;
  Else
    Begin
      TBricks(H_E3, 6, 4, 2, CHue(H_GRAY, 2), 541); TGrain(0, 0, 63, 63, 1, 542); TStore(T_FLOOR0);
      TNoise(H_E2, 5, 2, 543); TStore(T_FLOOR0 + 1);
      TNoise(H_RED, 5, 1, 544); TRect(0, 0, 63, 3, CHue(H_YEL, 9)); TRect(0, 60, 63, 63, CHue(H_YEL, 9)); TStore(T_FLOOR0 + 2);
      For Y := 0 To 63 Do
        For X := 0 To 63 Do TT[Y * 64 + X] := CHue(H_BRN, 4 + Hash(X Div 64, Y Div 8, 545) Mod 2 + Hash(X Div 4, Y, 546) Mod 2);
      TStore(T_FLOOR0 + 3);
      TBricks(H_E2, 4, 4, 2, CHue(H_GRAY, 1), 551); TStore(T_CEIL0);
      TNoise(H_E2, 3, 1, 552); TStore(T_CEIL0 + 1);
      TNoise(H_GRAY, 2, 1, 553); TStore(T_CEIL0 + 2);
    End;
  End;
  { plafond a lampe }
  TLoad(T_CEIL0);
  TRect(18, 18, 45, 45, CHue(H_STEEL, 5));
  TRect(21, 21, 42, 42, CHue(H_GLOW, 15));
  TStore(T_LAMPC);
  { plaque d'ascenseur }
  For Y := 0 To 63 Do
    For X := 0 To 63 Do
      If ((X + Y) Div 8) Mod 2 = 0 Then TT[Y * 64 + X] := CHue(H_YEL, 11) Else TT[Y * 64 + X] := CHue(H_GRAY, 2);
  TRect(16, 16, 47, 47, CHue(H_STEEL, 7)); TBevel(16, 16, 47, 47, 2);
  For I := 0 To 7 Do TLine(31 - I, 22 + I, 32 + I, 22 + I, CHue(H_GLOW, 13));
  For I := 0 To 7 Do TLine(31 - I, 41 - I, 32 + I, 41 - I, CHue(H_GLOW, 13));
  TStore(T_LIFTF);
  { zone dangereuse : 4 images (peinture corrosive, gelee, lave) }
  For I := 0 To 3 Do
  Begin
    For Y := 0 To 63 Do
      For X := 0 To 63 Do
      Begin
        K := SinT[((X * 64 + I * 1024 + Y * 32) And 4095)] Div 4096 + SinT[((Y * 96 - I * 1024 + X * 16) And 4095)] Div 4096;
        Case E Of
          0 : TT[Y * 64 + X] := CHue(H_PINK, 8 + K + Hash(X, Y, 600 + I) Mod 2);
          1 : TT[Y * 64 + X] := CHue(H_GLOW, 9 + K + Hash(X, Y, 610 + I) Mod 2);
        Else
          TT[Y * 64 + X] := CHue(H_GLOW, 9 + K + Hash(X, Y, 620 + I) Mod 2);
        End;
      End;
    For K := 0 To 3 Do
    Begin
      X := Hash(K, I, 630) Mod 60 + 2; Y := Hash(K, I + 9, 631) Mod 60 + 2;
      If E = 0 Then TRing(X, Y, 2, CHue(H_PINK, 14)) Else TRing(X, Y, 2, CHue(H_GLOW, 15));
    End;
    TStore(T_HAZ0 + I);
  End;
  { sol de la sortie }
  TLoad(T_FLOOR0);
  TRect(12, 12, 51, 51, CHue(H_GRN, 7)); TBevel(12, 12, 51, 51, 2);
  TStore(T_EXITF);
  TLoad(T_WALL0); TStore(T_SECRW);
End;

{ ==================================================================== }
{ Sprites : Smilings, objets, decor, armes, visage du pere Noel          }
{ ==================================================================== }

{ Tout est dessine au demarrage sur une toile (CvB, par lignes, 0 =
  transparent) avec des formes simples : boules ombrees (lumiere en haut
  a gauche), ellipses, traits epais, polygones ; un contour sombre est
  ajoute autour des formes ; la toile est rangee par colonnes dans Spr
  (le moteur dessine les sprites colonne par colonne). Les Smilings sont
  ronds et gentils : yeux ovales, grand sourire ; le furieux fronce les
  sourcils, le Roi rit fort ; au plus une rangee de dents carrees, jamais
  de crocs. Expressions : content, inquiet, effraye, douleur, chute,
  pleurs (neutralise), rire. }

Const
  SF_WEAP = NSprF;                             { 7 armes x 2 images (repos, tir) }
  NFace = 27;
  SF_FACE = SF_WEAP + 14;                      { visage : niveau x 5 + regard ; 25 vaincu, 26 invincible }
  SF_SANTA = SF_FACE + NFace;                  { grand pere Noel de l'ecran titre }
  SF_TOTAL = SF_SANTA + 1;
  CvMax = 200;
  WpW = 160; WpH = 110;                        { image d'une arme }
  FcW = 36; FcH = 42;                          { visage de la barre d'etat }
  { expressions }
  EX_HAPPY = 0; EX_WORRY = 1; EX_SCARED = 2; EX_PAIN = 3; EX_CRY = 4; EX_LAUGH = 5; EX_ANGRY = 6; EX_DIZZY = 7;
  EX_PUFF = 8;

Var
  Spr : Array[0..SprMax - 1] Of Byte;
  SprOfs, SprW, SprH : Array[0..SF_TOTAL - 1] Of LongInt;
  SprUsed : LongInt;
  CvB, CvT : Array[0..CvMax * CvMax - 1] Of Byte;
  CvW, CvH : LongInt;
  PolX, PolY : Array[0..15] Of LongInt;
  PolN : LongInt;

Procedure CvClear(W, H : LongInt);
Begin
  CvW := W; CvH := H;
  FillChar(CvB, SizeOf(CvB), 0);
End;

Procedure CvP(X, Y, C : LongInt); Register;
Begin
  If (X >= 0) And (X < CvW) And (Y >= 0) And (Y < CvH) Then CvB[Y * CvW + X] := C;
End;

Function CvG(X, Y : LongInt) : LongInt; Register;
Begin
  If (X >= 0) And (X < CvW) And (Y >= 0) And (Y < CvH) Then CvG := CvB[Y * CvW + X] Else CvG := 0;
End;

Procedure CvRect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do CvP(X, Y, C);
End;

Procedure CvEll(Cx, Cy, Rx, Ry, C : LongInt);
Var X, Y : LongInt;
Begin
  If Rx < 1 Then Rx := 1;
  If Ry < 1 Then Ry := 1;
  For Y := -Ry To Ry Do
    For X := -Rx To Rx Do
      If (X * X * Ry * Ry + Y * Y * Rx * Rx) <= Rx * Rx * Ry * Ry + (Rx * Ry) Div 2 Then CvP(Cx + X, Cy + Y, C);
End;

{ anneau d'ellipse d'epaisseur 1 }
Procedure CvEllRing(Cx, Cy, Rx, Ry, C : LongInt);
Var X, Y, D, A, B : LongInt;
Begin
  If Rx < 2 Then Rx := 2;
  If Ry < 2 Then Ry := 2;
  For Y := -Ry To Ry Do
    For X := -Rx To Rx Do
    Begin
      D := X * X * 256 Div (Rx * Rx) + Y * Y * 256 Div (Ry * Ry);
      A := 256 + 512 Div MinI(Rx, Ry);
      B := 256 - 512 Div MinI(Rx, Ry);
      If (D <= A) And (D > B) Then CvP(Cx + X, Cy + Y, C);
    End;
End;

{ boule ombree : teinte H, niveau de base Lb (lumiere en haut a gauche) }
Procedure CvBall(Cx, Cy, Rx, Ry, H, Lb : LongInt);
Var X, Y, Nx, Ny, Lx, Ly, Q, L : LongInt;
Begin
  If Rx < 1 Then Rx := 1;
  If Ry < 1 Then Ry := 1;
  For Y := -Ry To Ry Do
    For X := -Rx To Rx Do
    Begin
      Nx := X * 256 Div Rx; Ny := Y * 256 Div Ry;
      If Nx * Nx + Ny * Ny <= 65536 + 256 Then
      Begin
        Lx := Nx + 90; Ly := Ny + 100;
        Q := (Lx * Lx + Ly * Ly) Shr 8;
        L := Lb + 3 - Q * 8 Div 600;
        If Q < 14 Then L := 15;
        CvP(Cx + X, Cy + Y, CHue(H, Clamp(L, 2, 15)));
      End;
    End;
End;

{ boule ombree avec son contour }
Procedure CvBallO(Cx, Cy, Rx, Ry, H, Lb : LongInt);
Begin
  CvEll(Cx, Cy, Rx + 1, Ry + 1, C_OUT);
  CvBall(Cx, Cy, Rx, Ry, H, Lb);
End;

{ trait epais (disques) }
Procedure CvLine(X1, Y1, X2, Y2, Th, C : LongInt);
Var N, K, R : LongInt;
Begin
  N := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  If N = 0 Then N := 1;
  R := Th Div 2;
  For K := 0 To N Do
    If R <= 0 Then CvP(X1 + (X2 - X1) * K Div N, Y1 + (Y2 - Y1) * K Div N, C)
    Else CvEll(X1 + (X2 - X1) * K Div N, Y1 + (Y2 - Y1) * K Div N, R, R, C);
End;

{ membre : trait sombre puis clair (contour) }
Procedure CvLimb(X1, Y1, X2, Y2, Th, C : LongInt);
Begin
  CvLine(X1, Y1, X2, Y2, Th + 2, C_OUT);
  CvLine(X1, Y1, X2, Y2, Th, C);
End;

{ arc d'ellipse de l'angle A0 a A1 (sur 4096, sens horaire a l'ecran) }
Procedure CvArc(Cx, Cy, Rx, Ry, A0, A1, Th, C : LongInt);
Var A, X, Y, St : LongInt;
Begin
  St := 4096 Div (4 * MaxI(Rx, Ry) + 8);
  If St < 4 Then St := 4;
  A := A0;
  While A <= A1 Do
  Begin
    X := Cx + CosA(A) * Rx Div 16384; Y := Cy + SinA(A) * Ry Div 16384;
    If Th <= 1 Then CvP(X, Y, C) Else CvEll(X, Y, Th Div 2, Th Div 2, C);
    A := A + St;
  End;
End;

{ demi-ellipse du bas pleine (bouche ouverte) }
Procedure CvHalfEll(Cx, Cy, Rx, Ry, C : LongInt);
Var X, Y : LongInt;
Begin
  If Rx < 1 Then Rx := 1;
  If Ry < 1 Then Ry := 1;
  For Y := 0 To Ry Do
    For X := -Rx To Rx Do
      If (X * X * Ry * Ry + Y * Y * Rx * Rx) <= Rx * Rx * Ry * Ry Then CvP(Cx + X, Cy + Y, C);
End;

{ polygone plein (PolX, PolY, PolN) }
Procedure PolBegin;
Begin
  PolN := 0;
End;

Procedure PolAdd(X, Y : LongInt);
Begin
  If PolN < 16 Then
  Begin
    PolX[PolN] := X; PolY[PolN] := Y;
    Inc(PolN);
  End;
End;

Procedure PolFill(C : LongInt);
Var Y, I, J, Y0, Y1, N, K, T, X : LongInt;
    Xs : Array[0..15] Of LongInt;
Begin
  If PolN < 3 Then Exit;
  Y0 := PolY[0]; Y1 := PolY[0];
  For I := 1 To PolN - 1 Do
  Begin
    Y0 := MinI(Y0, PolY[I]); Y1 := MaxI(Y1, PolY[I]);
  End;
  For Y := Y0 To Y1 Do
  Begin
    N := 0;
    For I := 0 To PolN - 1 Do
    Begin
      J := (I + 1) Mod PolN;
      If ((PolY[I] <= Y) And (PolY[J] > Y)) Or ((PolY[J] <= Y) And (PolY[I] > Y)) Then
        If N < 16 Then
        Begin
          Xs[N] := PolX[I] + (Y - PolY[I]) * (PolX[J] - PolX[I]) Div (PolY[J] - PolY[I]);
          Inc(N);
        End;
    End;
    For I := 1 To N - 1 Do
    Begin
      T := Xs[I]; K := I - 1;
      While (K >= 0) And (Xs[K] > T) Do
      Begin
        Xs[K + 1] := Xs[K];
        Dec(K);
      End;
      Xs[K + 1] := T;
    End;
    I := 0;
    While I + 1 < N Do
    Begin
      For X := Xs[I] To Xs[I + 1] Do CvP(X, Y, C);
      I := I + 2;
    End;
  End;
End;

{ polygone avec degrade horizontal de la teinte H (cylindre) }
Procedure PolShade(H, Lb : LongInt);
Var Y, I, J, Y0, Y1, N, K, T, X, W : LongInt;
    Xs : Array[0..15] Of LongInt;
Begin
  If PolN < 3 Then Exit;
  Y0 := PolY[0]; Y1 := PolY[0];
  For I := 1 To PolN - 1 Do
  Begin
    Y0 := MinI(Y0, PolY[I]); Y1 := MaxI(Y1, PolY[I]);
  End;
  For Y := Y0 To Y1 Do
  Begin
    N := 0;
    For I := 0 To PolN - 1 Do
    Begin
      J := (I + 1) Mod PolN;
      If ((PolY[I] <= Y) And (PolY[J] > Y)) Or ((PolY[J] <= Y) And (PolY[I] > Y)) Then
        If N < 16 Then
        Begin
          Xs[N] := PolX[I] + (Y - PolY[I]) * (PolX[J] - PolX[I]) Div (PolY[J] - PolY[I]);
          Inc(N);
        End;
    End;
    For I := 1 To N - 1 Do
    Begin
      T := Xs[I]; K := I - 1;
      While (K >= 0) And (Xs[K] > T) Do
      Begin
        Xs[K + 1] := Xs[K];
        Dec(K);
      End;
      Xs[K + 1] := T;
    End;
    I := 0;
    While I + 1 < N Do
    Begin
      W := MaxI(1, Xs[I + 1] - Xs[I]);
      For X := Xs[I] To Xs[I + 1] Do
      Begin
        T := (X - Xs[I]) * 16 Div W;
        If T < 3 Then K := Lb + 3 - T Else If T < 6 Then K := Lb + 1 Else K := Lb + 1 - (T - 6) * 6 Div 10;
        If (X = Xs[I]) Or (X = Xs[I + 1]) Then CvP(X, Y, C_OUT) Else CvP(X, Y, CHue(H, Clamp(K, 1, 15)));
      End;
      I := I + 2;
    End;
  End;
  { bords haut et bas }
  For I := 0 To PolN - 1 Do
  Begin
    J := (I + 1) Mod PolN;
    If PolY[I] = PolY[J] Then
      For X := MinI(PolX[I], PolX[J]) To MaxI(PolX[I], PolX[J]) Do CvP(X, PolY[I], C_OUT);
  End;
End;

{ rectangle en relief (boite) }
Procedure CvBox(X1, Y1, X2, Y2, H, Lb : LongInt);
Begin
  CvRect(X1 - 1, Y1 - 1, X2 + 1, Y2 + 1, C_OUT);
  CvRect(X1, Y1, X2, Y2, CHue(H, Lb));
  CvRect(X1, Y1, X2, Y1, CHue(H, Lb + 3)); CvRect(X1, Y1, X1, Y2, CHue(H, Lb + 2));
  CvRect(X1, Y2, X2, Y2, CHue(H, Lb - 3)); CvRect(X2, Y1, X2, Y2, CHue(H, Lb - 3));
End;

{ contour sombre autour des formes }
Procedure CvOutline;
Var X, Y, C, I : LongInt;
Begin
  Move(CvB, CvT, CvW * CvH);
  For Y := 0 To CvH - 1 Do
    For X := 0 To CvW - 1 Do
    Begin
      I := Y * CvW + X;
      If CvT[I] = 0 Then
      Begin
        C := 0;
        If (X > 0) And (CvT[I - 1] <> 0) Then C := 1;
        If (X < CvW - 1) And (CvT[I + 1] <> 0) Then C := 1;
        If (Y > 0) And (CvT[I - CvW] <> 0) Then C := 1;
        If (Y < CvH - 1) And (CvT[I + CvW] <> 0) Then C := 1;
        If C <> 0 Then CvB[I] := C_OUT;
      End;
    End;
End;

{ etincelle (petite etoile) }
Procedure CvSpark(X, Y, R, C : LongInt);
Begin
  CvLine(X - R, Y, X + R, Y, 1, C); CvLine(X, Y - R, X, Y + R, 1, C);
  CvP(X - 1, Y - 1, C); CvP(X + 1, Y + 1, C); CvP(X + 1, Y - 1, C); CvP(X - 1, Y + 1, C);
End;

{ eclaboussure de peinture (etoile irreguliere) }
Procedure CvSplat(Cx, Cy, R, H, S : LongInt);
Var K, A, L : LongInt;
Begin
  CvEll(Cx, Cy, R * 2 Div 3, R * 2 Div 3, CHue(H, 11));
  For K := 0 To 6 Do
  Begin
    A := K * 585 + Hash(K, S, 7) * 4;
    L := R * (60 + Hash(K, S, 8) Mod 50) Div 100;
    CvLine(Cx, Cy, Cx + CosA(A) * L Div 16384, Cy + SinA(A) * L Div 16384, MaxI(1, R Div 4), CHue(H, 11));
    CvEll(Cx + CosA(A) * L Div 16384, Cy + SinA(A) * L Div 16384, MaxI(1, R Div 5), MaxI(1, R Div 5), CHue(H, 12));
  End;
  CvEll(Cx - R Div 4, Cy - R Div 4, MaxI(1, R Div 5), MaxI(1, R Div 6), CHue(H, 14));
End;

{ ranger la toile dans l'image F (par colonnes) }
Procedure CvStore(F : LongInt);
Var X, Y, B : LongInt;
Begin
  If (F < 0) Or (F >= SF_TOTAL) Then Exit;
  If SprUsed + CvW * CvH > SprMax Then Exit;
  SprOfs[F] := SprUsed; SprW[F] := CvW; SprH[F] := CvH;
  B := SprUsed;
  For X := 0 To CvW - 1 Do
    For Y := 0 To CvH - 1 Do Spr[B + X * CvH + Y] := CvB[Y * CvW + X];
  SprUsed := SprUsed + CvW * CvH;
End;

{ ---- visages des Smilings ---- }

{ yeux ovales noirs (avec reflet) }
Procedure EyeDot(X, Y, Rx, Ry : LongInt);
Begin
  CvEll(X, Y, Rx, Ry, C_OUT);
  CvP(X - Rx Div 2, Y - Ry Div 2, C_WHITE);
  If Rx >= 3 Then CvP(X - Rx Div 2 + 1, Y - Ry Div 2, C_WHITE);
End;

{ grand oeil blanc a pupille (cracheur, effraye) }
Procedure EyeBig(X, Y, R, Px, Py : LongInt);
Begin
  CvEll(X, Y, R + 1, R + 1, C_OUT);
  CvEll(X, Y, R, R, C_WHITE);
  CvEll(X + Px, Y + Py, MaxI(1, R * 4 Div 10), MaxI(1, R * 4 Div 10), C_OUT);
  CvP(X + Px - 1, Y + Py - 1, C_WHITE);
End;

{ bouche ouverte souriante : demi-ellipse sombre, une rangee de dents
  carrees en haut (si Teeth), langue rose en bas }
Procedure MouthOpen(Cx, Cy, Rx, Ry : LongInt; Teeth : Boolean);
Var X, Y, Tw : LongInt;
Begin
  CvHalfEll(Cx, Cy - 1, Rx + 1, Ry + 2, C_OUT);
  CvHalfEll(Cx, Cy, Rx, Ry, CHue(H_RED, 4));
  { langue }
  For Y := Cy + Ry * 4 Div 10 To Cy + Ry Do
    For X := Cx - Rx Div 2 To Cx + Rx Div 2 Do
      If (CvG(X, Y) = CHue(H_RED, 4)) And (((X - Cx) * (X - Cx) * 4 * Ry * Ry Div MaxI(1, Rx * Rx)) + (Y - Cy - Ry) * (Y - Cy - Ry) * 3 <= Ry * Ry * 2) Then
        CvP(X, Y, CHue(H_PINK, 11));
  If Teeth Then
  Begin
    Tw := MaxI(1, Ry Div 4);
    For X := Cx - Rx + 2 To Cx + Rx - 2 Do
      For Y := Cy To Cy + Tw Do
        If CvG(X, Y) = CHue(H_RED, 4) Then CvP(X, Y, C_WHITE);
  End;
End;

{ rangee de dents carrees serrees (furieux, Roi) : sourire en coin }
Procedure MouthGrin(Cx, Cy, Rx, Ry : LongInt);
Var X, K : LongInt;
Begin
  CvEll(Cx, Cy, Rx + 1, Ry + 1, C_OUT);
  CvEll(Cx, Cy, Rx, Ry, C_WHITE);
  K := MaxI(3, Rx Div 3);
  X := Cx - Rx + K;
  While X < Cx + Rx Do
  Begin
    CvLine(X, Cy - Ry, X, Cy + Ry, 1, CHue(H_GRAY, 9));
    X := X + K;
  End;
  { une seule rangee : pas de trait horizontal (dents carrees, jamais
    pointues ni sur deux rangees) }
End;

{ visage d'expression E, centre (Cx, Cy), rayon R }
Procedure FaceExpr(Cx, Cy, R, E, Typ : LongInt);
Var Ex, Ey, Er, My, K : LongInt;
Begin
  Ex := R * 36 Div 100; Ey := Cy - R * 22 Div 100; Er := MaxI(1, R * 11 Div 100);
  My := Cy + R * 22 Div 100;
  Case E Of
    EX_HAPPY :
      Begin
        If Typ = AT_SPIT Then
        Begin
          EyeBig(Cx - Ex, Ey, Er + 2, 1, 0); EyeBig(Cx + Ex, Ey, Er + 2, -1, 0);
        End
        Else
        Begin
          EyeDot(Cx - Ex, Ey, Er, Er * 17 Div 10); EyeDot(Cx + Ex, Ey, Er, Er * 17 Div 10);
        End;
        MouthOpen(Cx, My, R * 55 Div 100, R * 40 Div 100, True);
      End;
    EX_LAUGH :
      Begin
        CvArc(Cx - Ex, Ey + Er, Er + 2, Er + 2, 2048 + 200, 4096 - 200, 2, C_OUT);
        CvArc(Cx + Ex, Ey + Er, Er + 2, Er + 2, 2048 + 200, 4096 - 200, 2, C_OUT);
        MouthOpen(Cx, My - R Div 10, R * 62 Div 100, R * 50 Div 100, True);
      End;
    EX_WORRY :
      Begin
        EyeDot(Cx - Ex, Ey + 1, Er, Er * 14 Div 10); EyeDot(Cx + Ex, Ey + 1, Er, Er * 14 Div 10);
        { sourcils releves au milieu }
        CvLine(Cx - Ex - Er - 1, Ey - Er * 2, Cx - Ex + Er + 1, Ey - Er * 3 - 1, 1, C_OUT);
        CvLine(Cx + Ex + Er + 1, Ey - Er * 2, Cx + Ex - Er - 1, Ey - Er * 3 - 1, 1, C_OUT);
        { bouche ondulee }
        For K := -R * 35 Div 100 To R * 35 Div 100 Do
          CvP(Cx + K, My + R Div 10 + SinA(K * 4096 Div MaxI(1, R * 35 Div 100)) * MaxI(1, R Div 14) Div 16384, C_OUT);
        For K := -R * 35 Div 100 To R * 35 Div 100 Do
          CvP(Cx + K, My + R Div 10 + 1 + SinA(K * 4096 Div MaxI(1, R * 35 Div 100)) * MaxI(1, R Div 14) Div 16384, C_OUT);
      End;
    EX_SCARED :
      Begin
        EyeBig(Cx - Ex, Ey, Er + 2, 0, -1); EyeBig(Cx + Ex, Ey, Er + 2, 0, -1);
        CvLine(Cx - Ex - Er - 1, Ey - Er * 3 + 1, Cx - Ex + Er + 1, Ey - Er * 4, 1, C_OUT);
        CvLine(Cx + Ex + Er + 1, Ey - Er * 3 + 1, Cx + Ex - Er - 1, Ey - Er * 4, 1, C_OUT);
        CvEll(Cx, My + R Div 8, R * 18 Div 100 + 1, R * 24 Div 100 + 1, C_OUT);
        CvEll(Cx, My + R Div 8, R * 18 Div 100, R * 24 Div 100, CHue(H_RED, 4));
        CvEll(Cx, My + R Div 8 + R * 12 Div 100, R * 10 Div 100, R * 8 Div 100, CHue(H_PINK, 10));
      End;
    EX_PAIN, EX_DIZZY :
      Begin
        If E = EX_PAIN Then
        Begin
          CvLine(Cx - Ex - Er, Ey - Er, Cx - Ex + Er, Ey, 2, C_OUT); CvLine(Cx - Ex + Er, Ey, Cx - Ex - Er, Ey + Er, 2, C_OUT);
          CvLine(Cx + Ex + Er, Ey - Er, Cx + Ex - Er, Ey, 2, C_OUT); CvLine(Cx + Ex - Er, Ey, Cx + Ex + Er, Ey + Er, 2, C_OUT);
        End
        Else
        Begin
          CvArc(Cx - Ex, Ey, Er + 1, Er + 1, 0, 3600, 1, C_OUT); CvEll(Cx - Ex, Ey, 1, 1, C_OUT);
          CvArc(Cx + Ex, Ey, Er + 1, Er + 1, 0, 3600, 1, C_OUT); CvEll(Cx + Ex, Ey, 1, 1, C_OUT);
        End;
        CvEll(Cx, My + R Div 10, R * 30 Div 100 + 1, R * 20 Div 100 + 1, C_OUT);
        CvEll(Cx, My + R Div 10, R * 30 Div 100, R * 20 Div 100, CHue(H_RED, 4));
      End;
    EX_CRY :
      Begin
        { yeux fermes vers le bas, larmes, bouche qui pleure }
        CvArc(Cx - Ex, Ey - Er, Er + 2, Er + 2, 300, 1748, 2, C_OUT);
        CvArc(Cx + Ex, Ey - Er, Er + 2, Er + 2, 300, 1748, 2, C_OUT);
        CvLine(Cx - Ex - Er, Ey + 2, Cx - Ex - Er - 2, Cy + R * 6 Div 10, MaxI(2, R Div 8), CHue(H_BLUE, 14));
        CvLine(Cx + Ex + Er, Ey + 2, Cx + Ex + Er + 2, Cy + R * 6 Div 10, MaxI(2, R Div 8), CHue(H_BLUE, 14));
        CvEll(Cx, My + R Div 8, R * 34 Div 100 + 1, R * 26 Div 100 + 1, C_OUT);
        CvEll(Cx, My + R Div 8, R * 34 Div 100, R * 26 Div 100, CHue(H_RED, 4));
        CvEll(Cx, My + R Div 8 + R * 14 Div 100, R * 18 Div 100, R * 10 Div 100, CHue(H_PINK, 10));
      End;
    EX_ANGRY :
      Begin
        EyeDot(Cx - Ex, Ey + 1, Er, Er * 13 Div 10); EyeDot(Cx + Ex, Ey + 1, Er, Er * 13 Div 10);
        { sourcils fronces (vers le centre) : en colere mais rigolo }
        CvLine(Cx - Ex - Er - 2, Ey - Er * 3, Cx - Ex + Er + 2, Ey - Er - 1, 2, C_OUT);
        CvLine(Cx + Ex + Er + 2, Ey - Er * 3, Cx + Ex - Er - 2, Ey - Er - 1, 2, C_OUT);
        MouthGrin(Cx, My + R Div 12, R * 48 Div 100, R * 16 Div 100);
      End;
    EX_PUFF :
      Begin
        EyeBig(Cx - Ex, Ey, Er + 2, 1, 0); EyeBig(Cx + Ex, Ey, Er + 2, -1, 0);
        CvBall(Cx - R * 45 Div 100, My, R * 22 Div 100, R * 18 Div 100, H_GRN, 12);
        CvBall(Cx + R * 45 Div 100, My, R * 22 Div 100, R * 18 Div 100, H_GRN, 12);
        CvEll(Cx, My + R Div 10, R * 12 Div 100 + 1, R * 12 Div 100 + 1, C_OUT);
        CvEll(Cx, My + R Div 10, R * 12 Div 100, R * 12 Div 100, CHue(H_RED, 4));
      End;
  End;
End;

{ expression de l'image F d'un Smiling de sorte T }
Function FrameExpr(T, F : LongInt) : LongInt; Register;
Var E : LongInt;
Begin
  Case F Of
    0, 1 : If (T = AT_FUR) Or (T = AT_MULT) Then E := EX_ANGRY Else If T = AT_KING Then E := EX_LAUGH Else E := EX_HAPPY;
    2, 3 : E := EX_WORRY;
    4, 5 : E := EX_SCARED;
    AF_ATTACK : If T = AT_SPIT Then E := EX_PUFF Else If (T = AT_FUR) Or (T = AT_MULT) Then E := EX_ANGRY Else E := EX_LAUGH;
    AF_PAIN : E := EX_PAIN;
    AF_FALL : E := EX_DIZZY;
    AF_DOWN, AF_DOWN2 : E := EX_CRY;
  Else
    E := EX_LAUGH;
  End;
  FrameExpr := E;
End;

{ jambes et pieds (Ph : pas 0 / 1 ; Bx, By : hanche) }
Procedure Legs(Bx, By, Sp, Len, Ph, H, Lb : LongInt);
Var D : LongInt;
Begin
  If Ph = 0 Then D := 3 Else D := -3;
  CvLimb(Bx - Sp, By, Bx - Sp - D, By + Len, 3, CHue(H, Lb));
  CvLimb(Bx + Sp, By, Bx + Sp - D, By + Len - 1, 3, CHue(H, Lb));
  CvEll(Bx - Sp - D - 2, By + Len + 1, 5, 3, C_OUT); CvEll(Bx - Sp - D - 2, By + Len + 1, 4, 2, CHue(H_BRN, 7));
  CvEll(Bx + Sp - D + 2, By + Len, 5, 3, C_OUT); CvEll(Bx + Sp - D + 2, By + Len, 4, 2, CHue(H_BRN, 7));
End;

{ disque bien rond (sans pointes sur les axes) }
Procedure CvDisc(Cx, Cy, R, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := -R To R Do
    For X := -R To R Do
      If X * X + Y * Y <= R * R + R Div 2 Then CvP(Cx + X, Cy + Y, C);
End;

{ gant blanc arrondi (moufle de dessin anime, avec son pouce) }
Procedure Glove(X, Y, R : LongInt);
Var T : LongInt;
Begin
  T := MaxI(1, R Div 2);
  CvDisc(X, Y, R + 1, C_OUT);
  CvDisc(X + R, Y - T, T + 1, C_OUT);
  CvDisc(X, Y, R, CHue(H_GRAY, 13));
  CvDisc(X + R, Y - T, T, CHue(H_GRAY, 13));
  CvDisc(X - 1, Y - 1, MaxI(1, R - 2), CHue(H_GRAY, 15));
End;

{ dessine l'image F du Smiling de sorte T sur la toile }
Procedure DrawSmiling(T, F : LongInt);
Var S, Cx, Cy, R, Ry, E, Ph, H, Hy, Ax, Ay, K, Lb : LongInt;
    Down, Fall : Boolean;
Begin
  If T = AT_KING Then S := 96 Else S := 64;
  CvClear(S, S);
  Ph := F And 1;
  If F >= AF_ATTACK Then Ph := 0;
  E := FrameExpr(T, F);
  Down := (F = AF_DOWN) Or (F = AF_DOWN2);
  Fall := F = AF_FALL;
  H := ATHue[T]; Lb := 11;
  If T = AT_KING Then
  Begin
    Cx := 48; Cy := 50; R := 28;
  End
  Else If T = AT_FLY Then
  Begin
    Cx := 32; Cy := 26; R := 16;
  End
  Else
  Begin
    Cx := 32; Cy := 30; R := 18;
  End;
  If T = AT_MULT Then R := 19;
  Ry := R;
  If T = AT_SPIT Then Ry := R + 2;
  If Down Then Cy := S - R - 3;
  If Fall Then Cy := Cy + R Div 2;
  { ---- derriere la boule : cape, ailes ---- }
  If T = AT_KING Then
  Begin
    PolBegin; PolAdd(Cx - 18, Cy - 22); PolAdd(Cx + 18, Cy - 22); PolAdd(Cx + 38, Cy + 40); PolAdd(Cx - 38, Cy + 40);
    If Down Then
    Begin
      PolBegin; PolAdd(Cx - 30, Cy - 4); PolAdd(Cx + 30, Cy - 4); PolAdd(Cx + 46, Cy + 26); PolAdd(Cx - 46, Cy + 26);
    End;
    PolFill(C_OUT);
    For K := 0 To PolN - 1 Do
      If PolX[K] < Cx Then PolX[K] := PolX[K] + 1 Else PolX[K] := PolX[K] - 1;
    PolShade(H_RED, 8);
  End;
  If T = AT_FLY Then
  Begin
    If Down Then
    Begin
      CvEll(Cx - R - 8, Cy + 6, 10, 5, C_OUT); CvEll(Cx - R - 8, Cy + 6, 9, 4, C_WHITE);
      CvEll(Cx + R + 8, Cy + 6, 10, 5, C_OUT); CvEll(Cx + R + 8, Cy + 6, 9, 4, C_WHITE);
    End
    Else
    Begin
      If Ph = 0 Then K := -8 Else K := 4;
      For Ax := 0 To 2 Do
      Begin
        CvEll(Cx - R - 6 - Ax * 3, Cy + K - 4 + Ax * 4, 9 - Ax, 4, C_OUT); CvEll(Cx - R - 6 - Ax * 3, Cy + K - 4 + Ax * 4, 8 - Ax, 3, CHue(H_GRAY, 15 - Ax));
        CvEll(Cx + R + 6 + Ax * 3, Cy + K - 4 + Ax * 4, 9 - Ax, 4, C_OUT); CvEll(Cx + R + 6 + Ax * 3, Cy + K - 4 + Ax * 4, 8 - Ax, 3, CHue(H_GRAY, 15 - Ax));
      End;
    End;
  End;
  { ---- jambes ---- }
  If Down Then
  Begin
    Hy := Cy + R - 4;
    CvLimb(Cx - R Div 3, Hy, Cx - R - 6, S - 3, 3, CHue(H, 9));
    CvLimb(Cx + R Div 3, Hy, Cx + R + 6, S - 4, 3, CHue(H, 9));
    CvEll(Cx - R - 8, S - 4, 4, 3, CHue(H_BRN, 7)); CvEll(Cx + R + 8, S - 5, 4, 3, CHue(H_BRN, 7));
  End
  Else If Fall Then
  Begin
    CvLimb(Cx - 4, Cy + R - 2, Cx - R, Cy - R + 4, 3, CHue(H, 9));
    CvLimb(Cx + 4, Cy + R - 2, Cx + R + 4, Cy - 2, 3, CHue(H, 9));
  End
  Else If T = AT_FLY Then
  Begin
    CvLimb(Cx - 5, Cy + R - 2, Cx - 6 + Ph * 2, Cy + R + 10, 2, CHue(H, 9));
    CvLimb(Cx + 5, Cy + R - 2, Cx + 6 - Ph * 2, Cy + R + 9, 2, CHue(H, 9));
    CvEll(Cx - 7 + Ph * 2, Cy + R + 11, 3, 2, CHue(H_BRN, 7)); CvEll(Cx + 7 - Ph * 2, Cy + R + 10, 3, 2, CHue(H_BRN, 7));
  End
  Else If T = AT_ARM Then
  Begin
    { jambes en armure }
    If Ph = 0 Then K := 2 Else K := -2;
    CvBox(Cx - 11 + K, Cy + R - 4, Cx - 3 + K, S - 6, H_STEEL, 9);
    CvBox(Cx + 3 - K, Cy + R - 4, Cx + 11 - K, S - 7, H_STEEL, 9);
    CvBox(Cx - 13 + K, S - 6, Cx - 2 + K, S - 3, H_STEEL, 6);
    CvBox(Cx + 2 - K, S - 7, Cx + 13 - K, S - 4, H_STEEL, 6);
  End
  Else If T = AT_KING Then
    Legs(Cx, Cy + R - 4, 11, 16, Ph, H_RED, 7)
  Else
    Legs(Cx, Cy + R - 4, 7, S - Cy - R - 1, Ph, H, 9);
  { ---- bras ---- }
  If Down Then
  Begin
    { une main sur la tete, l'autre par terre }
    CvLimb(Cx - R + 2, Cy, Cx - R - 4, Cy - R + 2, 3, CHue(H, 9));
    CvLimb(Cx + R - 2, Cy + 4, Cx + R + 8, Cy + R - 2, 3, CHue(H, 9));
  End
  Else If Fall Then
  Begin
    CvLimb(Cx - R + 2, Cy - 2, Cx - R - 8, Cy - R, 3, CHue(H, 9));
    CvLimb(Cx + R - 2, Cy - 2, Cx + R + 8, Cy - R + 2, 3, CHue(H, 9));
  End
  Else If T <> AT_ARM Then
  Begin
    If F = AF_ATTACK Then
    Begin
      If (T = AT_FUR) Or (T = AT_KING) Then
      Begin
        CvLimb(Cx - R + 2, Cy, Cx - R - 6, Cy - R + 4, 3, CHue(H, 9));
        CvLimb(Cx + R - 2, Cy, Cx + R + 6, Cy - R + 4, 3, CHue(H, 9));
      End
      Else
      Begin
        CvLimb(Cx - R + 2, Cy + 2, Cx - 6, Cy + R - 2, 3, CHue(H, 9));
        CvLimb(Cx + R - 2, Cy + 2, Cx + 6, Cy + R - 2, 3, CHue(H, 9));
      End;
    End
    Else If (F = 4) Or (F = 5) Or (F = AF_PAIN) Then
    Begin
      CvLimb(Cx - R + 2, Cy, Cx - R - 6, Cy - R + 2 + Ph * 3, 3, CHue(H, 9));
      CvLimb(Cx + R - 2, Cy, Cx + R + 6, Cy - R + 5 - Ph * 3, 3, CHue(H, 9));
    End
    Else
    Begin
      If Ph = 0 Then K := 3 Else K := -3;
      CvLimb(Cx - R + 2, Cy + 2, Cx - R - 6, Cy + R Div 2 + 4 + K, 3, CHue(H, 9));
      CvLimb(Cx + R - 2, Cy + 2, Cx + R + 6, Cy + R Div 2 + 4 - K, 3, CHue(H, 9));
    End;
  End;
  { ---- corps ---- }
  If T = AT_ARM Then
  Begin
    { armure : epaulieres, plastron, casque avec ouverture du visage }
    CvBallO(Cx, Cy + 4, R + 2, R, H_STEEL, 10);
    CvBallO(Cx - R - 1, Cy - 2, 6, 5, H_STEEL, 11); CvBallO(Cx + R + 1, Cy - 2, 6, 5, H_STEEL, 11);
    If Not Down Then
    Begin
      If F = AF_ATTACK Then
      Begin
        CvLimb(Cx - R - 2, Cy + 2, Cx - 4, Cy + R, 4, CHue(H_STEEL, 9));
        CvLimb(Cx + R + 2, Cy + 2, Cx + 4, Cy + R, 4, CHue(H_STEEL, 9));
        Glove(Cx - 3, Cy + R, 4); Glove(Cx + 3, Cy + R, 4);
      End
      Else
      Begin
        If Ph = 0 Then K := 3 Else K := -3;
        CvLimb(Cx - R - 2, Cy + 2, Cx - R - 5, Cy + R + K, 4, CHue(H_STEEL, 9));
        CvLimb(Cx + R + 2, Cy + 2, Cx + R + 5, Cy + R - K, 4, CHue(H_STEEL, 9));
        Glove(Cx - R - 5, Cy + R + K, 3); Glove(Cx + R + 5, Cy + R - K, 3);
      End;
    End;
    CvEllRing(Cx, Cy + 10, R - 6, 5, CHue(H_STEEL, 6));
    CvEll(Cx, Cy - 4, R * 7 Div 10 + 1, R * 6 Div 10 + 1, C_OUT);
    CvBall(Cx, Cy - 4, R * 7 Div 10, R * 6 Div 10, H_YEL, 11);
    FaceExpr(Cx, Cy - 3, R * 7 Div 10, E, T);
    { visiere relevee et cimier rond }
    CvRect(Cx - R * 7 Div 10, Cy - 4 - R * 6 Div 10 - 3, Cx + R * 7 Div 10, Cy - 4 - R * 6 Div 10 - 1, CHue(H_STEEL, 12));
    CvBallO(Cx, Cy - R - 3, 4, 3, H_RED, 10);
  End
  Else
  Begin
    CvBallO(Cx, Cy, R, Ry, H, Lb);
    If T = AT_SPIT Then
    Begin
      { deux petites antennes rondes }
      CvLimb(Cx - R Div 2, Cy - Ry + 3, Cx - R Div 2 - 3, Cy - Ry - 4, 2, CHue(H_GRN, 9));
      CvLimb(Cx + R Div 2, Cy - Ry + 3, Cx + R Div 2 + 3, Cy - Ry - 4, 2, CHue(H_GRN, 9));
      CvBallO(Cx - R Div 2 - 3, Cy - Ry - 5, 3, 3, H_GRN, 12); CvBallO(Cx + R Div 2 + 3, Cy - Ry - 5, 3, 3, H_GRN, 12);
      { taches }
      CvEll(Cx + R Div 2, Cy + R Div 2, 2, 2, CHue(H_GRN, 9)); CvEll(Cx - R Div 2 - 2, Cy + R Div 3, 1, 1, CHue(H_GRN, 9));
    End;
    If T = AT_MULT Then
    Begin
      { petites cornes arrondies (taquin, pas mechant) }
      CvBallO(Cx - R Div 2 - 2, Cy - R + 1, 4, 5, H_VIO, 8); CvBallO(Cx + R Div 2 + 2, Cy - R + 1, 4, 5, H_VIO, 8);
      CvBall(Cx, Cy, R - 1, Ry - 1, H, Lb);
    End;
    If T = AT_FUR Then
      { joues rouges }
      If (E = EX_ANGRY) Then
      Begin
        CvEll(Cx - R * 6 Div 10, Cy + R Div 5, 3, 2, CHue(H_RED, 9)); CvEll(Cx + R * 6 Div 10, Cy + R Div 5, 3, 2, CHue(H_RED, 9));
      End;
    FaceExpr(Cx, Cy, R, E, T);
    If T = AT_FLY Then
    Begin
      { aureole doree }
      If Down Then CvEllRing(Cx + R, S - 5, 7, 2, CHue(H_YEL, 14)) Else
      Begin
        CvEllRing(Cx, Cy - R - 5, 9, 3, C_OUT); CvEllRing(Cx, Cy - R - 5, 8, 2, CHue(H_YEL, 14));
      End;
    End;
    If T = AT_KING Then
    Begin
      { couronne (pointes arrondies a boules) }
      If Down Then
      Begin
        Ax := Cx + R + 6; Ay := S - 12;
      End
      Else
      Begin
        Ax := Cx; Ay := Cy - R + 2;
      End;
      PolBegin; PolAdd(Ax - 16, Ay); PolAdd(Ax - 16, Ay - 12); PolAdd(Ax - 9, Ay - 6); PolAdd(Ax, Ay - 15);
      PolAdd(Ax + 9, Ay - 6); PolAdd(Ax + 16, Ay - 12); PolAdd(Ax + 16, Ay);
      PolFill(C_OUT);
      For K := 0 To PolN - 1 Do
      Begin
        If PolX[K] < Ax Then PolX[K] := PolX[K] + 1 Else If PolX[K] > Ax Then PolX[K] := PolX[K] - 1;
        If PolY[K] < Ay Then PolY[K] := PolY[K] + 1 Else PolY[K] := PolY[K] - 1;
      End;
      PolShade(H_YEL, 11);
      CvBallO(Ax - 16, Ay - 13, 2, 2, H_YEL, 13); CvBallO(Ax, Ay - 16, 3, 3, H_YEL, 13); CvBallO(Ax + 16, Ay - 13, 2, 2, H_YEL, 13);
      CvBallO(Ax - 8, Ay - 4, 2, 2, H_RED, 11); CvBallO(Ax, Ay - 5, 2, 2, H_BLUE, 12); CvBallO(Ax + 8, Ay - 4, 2, 2, H_GRN, 11);
      { gants rouges et sceptre }
      If Not Down Then
      Begin
        If F = AF_ATTACK Then
        Begin
          CvBallO(Cx - R - 6, Cy - R + 4, 5, 5, H_RED, 10);
          CvLimb(Cx + R + 6, Cy - R + 4, Cx + R + 10, Cy - R - 14, 2, CHue(H_YEL, 10));
          CvBallO(Cx + R + 10, Cy - R - 16, 5, 5, H_YEL, 12);
          CvBallO(Cx + R + 6, Cy - R + 4, 5, 5, H_RED, 10);
        End
        Else
        Begin
          CvBallO(Cx - R - 6, Cy + R Div 2 + 4, 5, 5, H_RED, 10);
          CvLimb(Cx + R + 6, Cy + R Div 2 + 8, Cx + R + 8, Cy - R + 2, 2, CHue(H_YEL, 10));
          CvBallO(Cx + R + 8, Cy - R, 5, 5, H_YEL, 12);
          CvBallO(Cx + R + 6, Cy + R Div 2 + 4, 5, 5, H_RED, 10);
        End;
      End;
    End;
  End;
  { mains (gants blancs) }
  If (T <> AT_ARM) And (T <> AT_KING) Then
  Begin
    If Down Then
    Begin
      Glove(Cx - R - 4, Cy - R + 2, 3); Glove(Cx + R + 8, Cy + R - 2, 3);
    End
    Else If Fall Then
    Begin
      Glove(Cx - R - 8, Cy - R, 3); Glove(Cx + R + 8, Cy - R + 2, 3);
    End
    Else If F = AF_ATTACK Then
    Begin
      If T = AT_FUR Then
      Begin
        Glove(Cx - R - 6, Cy - R + 4, 4); Glove(Cx + R + 6, Cy - R + 4, 4);
      End
      Else
      Begin
        Glove(Cx - 6, Cy + R - 2, 3); Glove(Cx + 6, Cy + R - 2, 3);
      End;
    End
    Else If (F = 4) Or (F = 5) Or (F = AF_PAIN) Then
    Begin
      Glove(Cx - R - 6, Cy - R + 2 + Ph * 3, 3); Glove(Cx + R + 6, Cy - R + 5 - Ph * 3, 3);
    End
    Else
    Begin
      If Ph = 0 Then K := 3 Else K := -3;
      Glove(Cx - R - 6, Cy + R Div 2 + 4 + K, 3); Glove(Cx + R + 6, Cy + R Div 2 + 4 - K, 3);
    End;
  End;
  { projectiles tenus a l'attaque }
  If F = AF_ATTACK Then
  Begin
    If T = AT_SPIT Then CvBallO(Cx, Cy + R + 2, 5, 4, H_GRN, 13);
    If T = AT_FLY Then CvBallO(Cx, Cy + R + 4, 4, 4, H_PINK, 12);
    If T = AT_MULT Then
    Begin
      CvSpark(Cx - R - 4, Cy - R, 3, CHue(H_YEL, 15)); CvSpark(Cx + R + 4, Cy - R + 4, 3, CHue(H_YEL, 15));
      CvSpark(Cx, Cy - R - 6, 3, CHue(H_PINK, 15));
    End;
  End;
  { flaque de larmes sous le Smiling neutralise }
  If F = AF_DOWN2 Then
  Begin
    CvEll(Cx - R - 2, S - 2, 6, 1, CHue(H_BLUE, 13)); CvEll(Cx + R + 2, S - 2, 6, 1, CHue(H_BLUE, 13));
  End;
  If Lb = 0 Then;
End;

{ ---- objets (32 x 32) ---- }

Procedure CvKey(Cx, Cy, H : LongInt);
Begin
  CvEll(Cx - 6, Cy, 6, 6, C_OUT); CvEll(Cx - 6, Cy, 5, 5, CHue(H, 12)); CvEll(Cx - 6, Cy, 2, 2, 0);
  CvBox(Cx - 1, Cy - 1, Cx + 11, Cy + 1, H, 12);
  CvBox(Cx + 6, Cy + 2, Cx + 7, Cy + 5, H, 11); CvBox(Cx + 10, Cy + 2, Cx + 11, Cy + 6, H, 11);
  CvP(Cx - 9, Cy - 3, C_WHITE);
End;

{ pot de pigment }
Procedure CvPot(H : LongInt);
Begin
  PolBegin; PolAdd(8, 12); PolAdd(23, 12); PolAdd(22, 29); PolAdd(9, 29); PolShade(H_STEEL, 9);
  CvEll(15, 12, 8, 3, C_OUT); CvEll(15, 12, 7, 2, CHue(H, 11));
  CvLine(13, 12, 11, 20, 2, CHue(H, 11)); CvLine(17, 12, 18, 23, 2, CHue(H, 12));
  CvRect(10, 17, 21, 24, CHue(H, 10)); CvEll(15, 20, 3, 3, C_WHITE); CvEll(15, 20, 2, 2, CHue(H, 12));
End;

Procedure DrawItem(I : LongInt);
Var K : LongInt;
Begin
  CvClear(32, 32);
  Case I Of
    IT_COOKIE :
      Begin
        CvBallO(16, 20, 11, 9, H_BRN, 11);
        For K := 0 To 5 Do CvEll(9 + Hash(K, 1, 3) Mod 14, 15 + Hash(K, 2, 3) Mod 10, 1, 1, CHue(H_BRN, 3));
        CvEll(16, 14, 3, 1, C_WHITE);
      End;
    IT_MILK :
      Begin
        PolBegin; PolAdd(9, 6); PolAdd(22, 6); PolAdd(20, 29); PolAdd(11, 29); PolShade(H_STEEL, 11);
        CvRect(11, 11, 20, 27, CHue(H_GRAY, 15)); CvRect(11, 11, 12, 27, CHue(H_GRAY, 13));
        CvEll(15, 6, 6, 1, CHue(H_STEEL, 13));
      End;
    IT_CHOCO :
      Begin
        CvBallO(11, 14, 7, 7, H_RED, 10); CvBallO(21, 14, 7, 7, H_RED, 10);
        PolBegin; PolAdd(4, 16); PolAdd(28, 16); PolAdd(16, 29); PolFill(CHue(H_RED, 10));
        CvBall(11, 14, 6, 6, H_RED, 10); CvBall(21, 14, 6, 6, H_RED, 10);
        CvLine(16, 8, 16, 28, 2, CHue(H_YEL, 13));
        CvEll(16, 9, 3, 2, CHue(H_YEL, 14));
      End;
    IT_GIFT :
      Begin
        CvBox(6, 12, 25, 29, H_BLUE, 10);
        CvRect(14, 12, 17, 29, CHue(H_YEL, 13)); CvRect(6, 18, 25, 21, CHue(H_YEL, 13));
        CvBallO(12, 9, 4, 3, H_YEL, 12); CvBallO(19, 9, 4, 3, H_YEL, 12);
        CvSpark(4, 5, 2, CHue(H_YEL, 15)); CvSpark(28, 8, 2, CHue(H_YEL, 15));
      End;
    IT_COAT, IT_MCOAT :
      Begin
        If I = IT_COAT Then K := H_BLUE Else K := H_VIO;
        PolBegin; PolAdd(10, 4); PolAdd(21, 4); PolAdd(29, 10); PolAdd(26, 16); PolAdd(23, 13); PolAdd(24, 29);
        PolAdd(7, 29); PolAdd(8, 13); PolAdd(5, 16); PolAdd(2, 10);
        PolFill(C_OUT);
        PolBegin; PolAdd(11, 5); PolAdd(20, 5); PolAdd(28, 10); PolAdd(26, 15); PolAdd(22, 12); PolAdd(23, 28);
        PolAdd(8, 28); PolAdd(9, 12); PolAdd(5, 15); PolAdd(3, 10);
        PolFill(CHue(K, 10));
        CvRect(7, 26, 24, 28, C_WHITE); CvRect(15, 5, 16, 28, C_WHITE);
        CvRect(11, 4, 20, 6, C_WHITE);
        If I = IT_MCOAT Then
        Begin
          CvSpark(6, 4, 2, CHue(H_YEL, 15)); CvSpark(26, 22, 2, CHue(H_YEL, 15)); CvEll(12, 18, 1, 1, CHue(H_YEL, 14));
          CvEll(20, 20, 1, 1, CHue(H_YEL, 14));
        End;
      End;
    IT_BALLS, IT_BALLBOX :
      Begin
        If I = IT_BALLS Then
        Begin
          CvBox(7, 14, 24, 28, H_ORA, 10);
          For K := 0 To 4 Do CvBallO(10 + K * 3, 11 + (K Mod 2) * 2, 2, 2, MultiHue[K], 12);
        End
        Else
        Begin
          CvBox(2, 12, 29, 29, H_BRN, 9); CvRect(2, 19, 29, 20, CHue(H_BRN, 6));
          For K := 0 To 9 Do CvBallO(5 + (K Mod 5) * 5, 8 + (K Div 5) * 3, 2, 2, MultiHue[K Mod 7], 12);
        End;
      End;
    IT_TANK :
      Begin
        PolBegin; PolAdd(8, 6); PolAdd(23, 6); PolAdd(23, 29); PolAdd(8, 29); PolShade(H_STEEL, 10);
        For K := 0 To 3 Do CvRect(10, 10 + K * 4, 21, 12 + K * 4, CHue(MultiHue[K], 11));
        CvBox(13, 2, 18, 5, H_GRAY, 6);
      End;
    IT_SHELLS :
      Begin
        CvBox(3, 16, 28, 29, H_GRN, 8);
        For K := 0 To 4 Do
        Begin
          CvBox(5 + K * 5, 7, 7 + K * 5, 15, MultiHue[K], 11);
          CvRect(5 + K * 5, 13, 7 + K * 5, 15, CHue(H_YEL, 13));
        End;
      End;
    IT_GRENS :
      Begin
        CvBallO(10, 20, 7, 7, H_PINK, 11); CvBox(8, 11, 12, 13, H_STEEL, 9);
        CvBallO(22, 22, 7, 7, H_TEAL, 11); CvBox(20, 13, 24, 15, H_STEEL, 9);
      End;
    IT_CAPS :
      Begin
        CvBallO(16, 16, 12, 6, H_VIO, 11);
        CvRect(16, 11, 27, 21, CHue(H_YEL, 12)); CvBall(22, 16, 5, 5, H_YEL, 12);
        CvSpark(5, 5, 2, CHue(H_PINK, 15)); CvSpark(27, 27, 2, CHue(H_TEAL, 15));
      End;
    IT_SACK :
      Begin
        CvBallO(16, 20, 11, 10, H_BRN, 10);
        CvBallO(16, 8, 5, 3, H_BRN, 9); CvLine(12, 11, 20, 11, 2, CHue(H_RED, 10));
        CvEll(16, 21, 4, 4, CHue(H_YEL, 13));
      End;
    IT_STAR :
      Begin
        PolBegin;
        For K := 0 To 9 Do
          If Odd(K) Then PolAdd(16 + CosA(K * 410 - 1024) * 6 Div 16384, 17 + SinA(K * 410 - 1024) * 6 Div 16384)
          Else PolAdd(16 + CosA(K * 410 - 1024) * 14 Div 16384, 17 + SinA(K * 410 - 1024) * 14 Div 16384);
        PolFill(CHue(H_YEL, 13));
        CvEll(14, 14, 2, 2, C_WHITE);
      End;
    IT_HAT :
      Begin
        PolBegin; PolAdd(6, 24); PolAdd(14, 6); PolAdd(25, 13); PolAdd(26, 24); PolFill(CHue(H_BLUE, 12));
        CvRect(4, 23, 27, 28, C_WHITE); CvBallO(26, 12, 3, 3, H_GRAY, 14);
        For K := 0 To 5 Do CvP(6 + Hash(K, 3, 9) Mod 20, 8 + Hash(K, 4, 9) Mod 14, CHue(H_TEAL, 15));
      End;
    IT_CANE :
      Begin
        CvArc(12, 9, 6, 6, 2048, 4096, 4, C_OUT); CvLine(18, 9, 18, 29, 4, C_OUT);
        CvArc(12, 9, 6, 6, 2048, 4096, 2, C_WHITE); CvLine(18, 9, 18, 29, 2, C_WHITE);
        For K := 0 To 4 Do CvLine(17, 12 + K * 4, 19, 10 + K * 4, 1, CHue(H_RED, 11));
        CvP(7, 9, CHue(H_RED, 11)); CvP(10, 4, CHue(H_RED, 11)); CvP(15, 4, CHue(H_RED, 11));
      End;
    IT_GOGGLE :
      Begin
        CvLine(3, 16, 28, 16, 2, CHue(H_BRN, 6));
        CvBallO(10, 16, 6, 5, H_GRN, 12); CvBallO(21, 16, 6, 5, H_GRN, 12);
        CvEllRing(10, 16, 6, 5, CHue(H_STEEL, 9)); CvEllRing(21, 16, 6, 5, CHue(H_STEEL, 9));
      End;
    IT_BOOTS :
      Begin
        CvBox(5, 8, 11, 24, H_GRAY, 4); CvBox(5, 24, 15, 28, H_GRAY, 4); CvRect(5, 8, 11, 11, C_WHITE);
        CvBox(18, 6, 24, 22, H_GRAY, 4); CvBox(18, 22, 28, 26, H_GRAY, 4); CvRect(18, 6, 24, 9, C_WHITE);
      End;
    IT_MAP :
      Begin
        CvBox(4, 7, 27, 25, H_YEL, 14);
        CvLine(7, 12, 14, 12, 1, CHue(H_BRN, 5)); CvLine(14, 12, 14, 20, 1, CHue(H_BRN, 5)); CvLine(14, 20, 24, 20, 1, CHue(H_BRN, 5));
        CvLine(20, 10, 24, 14, 1, CHue(H_RED, 9)); CvLine(24, 10, 20, 14, 1, CHue(H_RED, 9));
        CvBallO(4, 16, 2, 9, H_YEL, 12); CvBallO(27, 16, 2, 9, H_YEL, 12);
      End;
    IT_PIGR : CvPot(H_RED);
    IT_PIGB : CvPot(H_BLUE);
    IT_PIGY : CvPot(H_YEL);
    IT_PIGG : CvPot(H_GRN);
    IT_KEYR : CvKey(16, 16, H_RED);
    IT_KEYB : CvKey(16, 16, H_BLUE);
    IT_KEYY : CvKey(16, 16, H_YEL);
    IT_W3 :
      Begin
        PolBegin; PolAdd(2, 14); PolAdd(28, 12); PolAdd(28, 17); PolAdd(2, 19); PolShade(H_GRN, 10);
        CvBox(10, 18, 17, 22, H_YEL, 11); CvBox(4, 18, 8, 26, H_GRN, 8);
      End;
    IT_W4 :
      Begin
        PolBegin; PolAdd(3, 15); PolAdd(28, 14); PolAdd(28, 19); PolAdd(3, 20); PolShade(H_BLUE, 10);
        CvBallO(15, 9, 5, 5, H_GRAY, 14); For K := 0 To 3 Do CvP(13 + K, 9 + K Mod 2, CHue(MultiHue[K], 11));
        CvBox(8, 20, 11, 27, H_ORA, 10);
      End;
    IT_W5 :
      Begin
        CvBallO(13, 16, 8, 8, H_VIO, 10); For K := 0 To 5 Do CvEll(13 + CosA(K * 682) * 5 Div 16384, 16 + SinA(K * 682) * 5 Div 16384, 1, 1, CHue(MultiHue[K], 12));
        PolBegin; PolAdd(18, 12); PolAdd(30, 11); PolAdd(30, 21); PolAdd(18, 20); PolShade(H_ORA, 10);
      End;
    IT_W6 :
      Begin
        PolBegin; PolAdd(2, 16); PolAdd(30, 14); PolAdd(30, 19); PolAdd(2, 21); PolShade(H_TEAL, 10);
        CvBallO(12, 9, 7, 6, H_PINK, 11); CvBox(20, 19, 24, 27, H_YEL, 11);
      End;
    IT_W7 :
      Begin
        PolBegin; PolAdd(1, 11); PolAdd(30, 9); PolAdd(30, 23); PolAdd(1, 21); PolShade(H_VIO, 9);
        For K := 0 To 4 Do CvRect(6 + K * 5, 11, 9 + K * 5, 20, CHue(MultiHue[K], 11));
        CvBallO(29, 16, 3, 6, H_YEL, 13);
      End;
  End;
  CvOutline;
End;

{ ---- decor (64 x 64, 2 images) ---- }

Procedure DrawDeco(D, Fr : LongInt);
Var K, X, Y, H : LongInt;
Begin
  CvClear(64, 64);
  Case D Of
    DK_LAMP :
      Begin
        CvBox(30, 14, 33, 60, H_STEEL, 8); CvBox(24, 59, 39, 63, H_STEEL, 6);
        PolBegin; PolAdd(20, 14); PolAdd(43, 14); PolAdd(37, 2); PolAdd(26, 2); PolShade(H_E1, 9);
        If Fr = 0 Then CvBallO(31, 15, 7, 4, H_GLOW, 15) Else CvBallO(31, 15, 7, 4, H_GLOW, 12);
      End;
    DK_BARREL :
      Begin
        PolBegin; PolAdd(16, 22); PolAdd(47, 22); PolAdd(49, 42); PolAdd(47, 63); PolAdd(16, 63); PolAdd(14, 42);
        PolShade(H_BLUE, 8);
        CvRect(15, 30, 48, 32, CHue(H_STEEL, 9)); CvRect(15, 52, 48, 54, CHue(H_STEEL, 9));
        CvEll(31, 22, 16, 4, C_OUT); CvEll(31, 22, 15, 3, CHue(MultiHue[Fr * 3], 11));
        For K := 0 To 3 Do CvLine(20 + K * 8, 22, 20 + K * 8, 28 + Hash(K, Fr, 5) Mod 10, 2, CHue(MultiHue[(K + Fr * 3) Mod 7], 11));
      End;
    DK_CRATE :
      Begin
        CvBox(10, 26, 53, 63, H_RED, 9);
        CvRect(28, 26, 35, 63, CHue(H_YEL, 12)); CvRect(10, 40, 53, 46, CHue(H_YEL, 12));
        CvBallO(25, 22, 7, 4, H_YEL, 12); CvBallO(38, 22, 7, 4, H_YEL, 12);
      End;
    DK_TREE :
      Begin
        CvBox(28, 54, 35, 63, H_BRN, 7);
        For K := 0 To 3 Do
        Begin
          PolBegin; PolAdd(31, 4 + K * 12); PolAdd(31 + 10 + K * 6, 22 + K * 12); PolAdd(31 - 10 - K * 6, 22 + K * 12);
          PolFill(C_OUT);
          PolBegin; PolAdd(31, 6 + K * 12); PolAdd(31 + 8 + K * 6, 21 + K * 12); PolAdd(31 - 8 - K * 6, 21 + K * 12);
          PolFill(CHue(H_GRN, 7 + K Mod 2));
        End;
        For K := 0 To 9 Do
        Begin
          X := 31 + (Hash(K, 1, 77) Mod 30) - 15; Y := 14 + Hash(K, 2, 77) Mod 38;
          If AbsI(X - 31) * 40 < (Y - 4) * 22 Then CvBallO(X, Y, 1, 1, MultiHue[(K + Fr) Mod 7], 13);
        End;
        If Fr = 0 Then CvSpark(31, 4, 3, CHue(H_YEL, 15)) Else CvSpark(31, 4, 4, CHue(H_YEL, 13));
      End;
    DK_VAT :
      Begin
        PolBegin; PolAdd(12, 18); PolAdd(51, 18); PolAdd(51, 63); PolAdd(12, 63); PolShade(H_STEEL, 7);
        CvRect(15, 24, 48, 56, CHue(H_GLOW, 9));
        For Y := 24 To 56 Do
          For X := 15 To 48 Do
            If Hash(X Div 2, (Y + Fr * 5) Div 2, 81) < 30 Then CvP(X, Y, CHue(H_GLOW, 14));
        CvBallO(22, 40 - Fr * 6, 2, 2, H_GLOW, 15); CvBallO(38, 34 + Fr * 5, 3, 3, H_GLOW, 15);
        CvEll(31, 18, 20, 4, C_OUT); CvEll(31, 18, 19, 3, CHue(H_STEEL, 10));
      End;
    DK_FLASK :
      Begin
        CvBox(14, 54, 49, 63, H_STEEL, 6);
        CvBox(28, 14, 35, 30, H_STEEL, 12);
        CvBallO(31, 40, 14, 14, H_STEEL, 12);
        CvBall(31, 44, 12, 9, H_GLOW, 10 + Fr * 2);
        CvEll(26, 34, 2, 3, C_WHITE);
      End;
    DK_BRAZ :
      Begin
        PolBegin; PolAdd(16, 34); PolAdd(47, 34); PolAdd(40, 46); PolAdd(23, 46); PolShade(H_STEEL, 6);
        CvBox(29, 46, 34, 60, H_STEEL, 5); CvBox(22, 60, 41, 63, H_STEEL, 5);
        For K := 0 To 6 Do
        Begin
          X := 20 + K * 4; Y := 8 + Hash(K, Fr, 91) Mod 12;
          CvLine(X, 34, X + 2 - Fr * 2, Y, 4, CHue(H_GLOW, 9));
        End;
        For K := 0 To 4 Do CvLine(23 + K * 4, 34, 24 + K * 4, Y + 10, 2, CHue(H_YEL, 14));
      End;
    DK_STATUE :
      Begin
        CvBox(16, 50, 47, 63, H_GRAY, 8);
        CvBallO(31, 30, 15, 15, H_YEL, 10);
        CvEll(25, 25, 2, 3, C_OUT); CvEll(37, 25, 2, 3, C_OUT);
        MouthOpen(31, 34, 8, 6, True);
        CvBox(25, 45, 38, 49, H_YEL, 8);
      End;
    DK_TOY :
      Begin
        { ours en peluche geant }
        CvBallO(31, 46, 15, 16, H_BRN, 10);
        CvBallO(17, 56, 6, 6, H_BRN, 9); CvBallO(45, 56, 6, 6, H_BRN, 9);
        CvBallO(31, 20, 12, 11, H_BRN, 11);
        CvBallO(21, 10, 4, 4, H_BRN, 9); CvBallO(41, 10, 4, 4, H_BRN, 9);
        CvEll(31, 24, 5, 4, CHue(H_BRN, 13)); CvEll(31, 22, 2, 1, C_OUT);
        CvEll(26, 17, 1, 2, C_OUT); CvEll(36, 17, 1, 2, C_OUT);
        CvArc(31, 24, 3, 2, 300, 1748, 1, C_OUT);
        CvRect(24, 31, 38, 33, CHue(H_RED, 10 + Fr));
      End;
    DK_PIPE :
      Begin
        PolBegin; PolAdd(22, 0); PolAdd(41, 0); PolAdd(41, 63); PolAdd(22, 63); PolShade(H_E1, 8);
        CvBox(19, 10, 44, 14, H_STEEL, 8); CvBox(19, 48, 44, 52, H_STEEL, 8);
        CvBallO(31, 30, 4, 4, H_RED, 9 + Fr * 2);
      End;
    DK_SNOWMAN :
      Begin
        CvBallO(31, 50, 14, 13, H_GRAY, 14);
        CvBallO(31, 26, 10, 10, H_GRAY, 14);
        CvEll(27, 23, 1, 1, C_OUT); CvEll(35, 23, 1, 1, C_OUT);
        CvLine(31, 27, 38, 28, 2, CHue(H_ORA, 11));
        CvArc(31, 28, 5, 3, 400, 1648, 1, C_OUT);
        CvBox(22, 12, 40, 15, H_BLUE, 8); CvBox(25, 2, 37, 12, H_BLUE, 8);
        CvRect(20, 35, 42, 37, CHue(H_RED, 10));
        CvEll(31, 45, 1, 1, C_OUT); CvEll(31, 51, 1, 1, C_OUT);
        If Fr = 1 Then CvSpark(48, 10, 2, C_WHITE);
      End;
    DK_MACHINE :
      Begin
        CvBox(8, 20, 55, 63, H_STEEL, 7);
        CvBox(14, 26, 49, 44, H_GRAY, 2);
        For K := 0 To 3 Do CvEll(19 + K * 9, 35, 3, 3, CHue(MultiHue[(K + Fr) Mod 7], 12));
        CvBox(14, 50, 49, 56, H_STEEL, 10);
        CvBallO(31, 14, 8, 8, H_YEL, 11); CvEll(28, 12, 1, 1, C_OUT); CvEll(34, 12, 1, 1, C_OUT);
        CvArc(31, 14, 5, 4, 300, 1748, 1, C_OUT);
      End;
    DK_TORCH :
      Begin
        CvBox(29, 30, 34, 63, H_BRN, 6); CvBox(26, 28, 37, 32, H_STEEL, 6);
        For K := 0 To 4 Do
        Begin
          X := 25 + K * 3; Y := 8 + Hash(K, Fr, 93) Mod 10;
          CvLine(X, 28, X + 2 - Fr * 2, Y, 3, CHue(H_GLOW, 9));
        End;
        CvBallO(31, 22, 3, 5, H_YEL, 14);
      End;
  End;
  If H = 0 Then;
  CvOutline;
End;
{ ---- armes vues a la premiere personne (160 x 110) ---- }

{ Ce sont des jouets de paintball : formes rondes, couleurs vives,
  reservoirs transparents de billes ; le pere Noel les tient avec ses
  gants, manches bleues a revers de fourrure blanche. }

{ manche bleue venant du bas, revers blanc, gant en (X, Y) }
Procedure Sleeve(X, Y, Bx : LongInt);
Begin
  PolBegin; PolAdd(Bx - 22, WpH); PolAdd(X - 10, Y + 10); PolAdd(X + 10, Y + 10); PolAdd(Bx + 22, WpH);
  PolShade(H_BLUE, 8);
  CvBallO(X, Y + 11, 13, 7, H_GRAY, 13);
  CvBallO(X, Y, 9, 8, H_BRN, 5);
  CvEll(X - 3, Y - 3, 2, 1, CHue(H_BRN, 9));
End;

Procedure Hopper(Cx, Cy, Rx, Ry, S : LongInt);
Var K : LongInt;
Begin
  CvEll(Cx, Cy, Rx + 1, Ry + 1, C_OUT);
  CvEll(Cx, Cy, Rx, Ry, CHue(H_STEEL, 14));
  For K := 0 To Rx * Ry Div 5 Do
    CvBallO(Cx - Rx + 3 + Hash(K, 1, S) Mod MaxI(1, 2 * Rx - 5), Cy - Ry Div 4 + Hash(K, 2, S) Mod MaxI(1, Ry + Ry Div 4 - 2), 2, 2, MultiHue[K Mod 7], 12);
  CvEll(Cx - Rx Div 2, Cy - Ry Div 2, 2, MaxI(2, Ry Div 3), C_WHITE);
  CvBox(Cx - Rx Div 2, Cy - Ry - 4, Cx + Rx Div 2, Cy - Ry, H_STEEL, 9);
End;

Procedure Muzzle(X, Y, R, S : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 4 Do
    CvSplat(X + Hash(K, 1, S) Mod (R + 1) - R Div 2, Y + Hash(K, 2, S) Mod (R + 1) - R Div 2, R Div 2 + 2, MultiHue[(K + S) Mod 7], S + K);
  CvEll(X, Y, R Div 3 + 1, R Div 3 + 1, CHue(H_YEL, 15));
End;

Procedure DrawWeapon(W, Fire : LongInt);
Var K, X, Y : LongInt;
Begin
  CvClear(WpW, WpH);
  Case W Of
    1 : Begin
          If Fire = 0 Then
          Begin
            CvLimb(112, 104, 86, 40, 8, CHue(H_BRN, 10));
            PolBegin; PolAdd(80, 42); PolAdd(92, 42); PolAdd(90, 28); PolAdd(82, 28); PolShade(H_STEEL, 10);
            CvBallO(84, 16, 10, 15, H_BRN, 13);
            CvBall(83, 8, 8, 8, H_PINK, 11);
            For K := 0 To 4 Do CvLine(77 + K * 3, 20, 76 + K * 3, 28, 1, CHue(H_BRN, 9));
            Sleeve(104, 86, 120);
          End
          Else
          Begin
            CvLimb(108, 104, 52, 52, 8, CHue(H_BRN, 10));
            PolBegin; PolAdd(46, 58); PolAdd(56, 48); PolAdd(46, 40); PolAdd(38, 50); PolShade(H_STEEL, 10);
            CvBallO(36, 36, 13, 10, H_BRN, 13);
            CvBall(30, 30, 9, 7, H_PINK, 11);
            For K := 0 To 5 Do CvSplat(20 + K * 14, 14 + (K Mod 2) * 8, 5, MultiHue[K], 40 + K);
            Sleeve(96, 88, 116);
          End;
        End;
    2 : Begin
          { pistolet : corps orange trapu, canon sarcelle, petit reservoir }
          PolBegin; PolAdd(76, 34); PolAdd(90, 34); PolAdd(100, 84); PolAdd(68, 84); PolShade(H_ORA, 10);
          PolBegin; PolAdd(78, 22); PolAdd(88, 22); PolAdd(90, 36); PolAdd(76, 36); PolShade(H_TEAL, 10);
          CvEll(83, 22, 6, 3, C_OUT); CvEll(83, 22, 4, 2, CHue(H_GRAY, 3));
          Hopper(83, 54, 10, 9, 21);
          CvBox(70, 70, 98, 74, H_BLUE, 10);
          Sleeve(90, 94, 110);
          If Fire <> 0 Then Muzzle(83, 14, 14, 3);
        End;
    3 : Begin
          { fusil a pompe : long canon vert, pompe jaune }
          PolBegin; PolAdd(78, 6); PolAdd(88, 6); PolAdd(100, 92); PolAdd(66, 92); PolShade(H_GRN, 9);
          CvEll(83, 6, 6, 3, C_OUT); CvEll(83, 6, 4, 2, CHue(H_GRAY, 3));
          PolBegin; PolAdd(72, 44); PolAdd(94, 44); PolAdd(96, 58); PolAdd(70, 58); PolShade(H_YEL, 11);
          For K := 0 To 3 Do CvRect(71, 47 + K * 3, 95, 47 + K * 3, CHue(H_YEL, 7));
          For K := 0 To 4 Do CvBallO(70 + K * 7, 76, 2, 2, MultiHue[K], 12);
          Sleeve(78, 58, 50);
          Sleeve(100, 98, 124);
          If Fire <> 0 Then Muzzle(83, 4, 20, 5);
        End;
    4 : Begin
          { mitraillette : corps bleu rayure de couleurs, grand bocal de billes }
          PolBegin; PolAdd(74, 18); PolAdd(88, 18); PolAdd(104, 90); PolAdd(62, 90); PolShade(H_BLUE, 9);
          For K := 0 To 5 Do
          Begin
            Y := 30 + K * 10;
            X := 7 + (Y - 18) * 21 Div 72;
            CvRect(81 - X + 2, Y, 81 + X - 2, Y + 2, CHue(MultiHue[K], 11));
          End;
          PolBegin; PolAdd(77, 6); PolAdd(87, 6); PolAdd(88, 20); PolAdd(76, 20); PolShade(H_TEAL, 10);
          CvEll(82, 6, 6, 3, C_OUT); CvEll(82, 6, 4, 2, CHue(H_GRAY, 3));
          Hopper(110, 40, 17, 19, 33);
          Sleeve(70, 70, 46);
          Sleeve(102, 98, 126);
          If Fire <> 0 Then Muzzle(82, 4, 16, 9);
        End;
    5 : Begin
          { lance-grenades : gros canon orange, barillet violet de grenades }
          PolBegin; PolAdd(68, 14); PolAdd(98, 14); PolAdd(108, 76); PolAdd(58, 76); PolShade(H_ORA, 9);
          CvEll(83, 14, 16, 6, C_OUT); CvEll(83, 14, 13, 4, CHue(H_GRAY, 2));
          CvBallO(83, 78, 30, 15, H_VIO, 9);
          For K := 0 To 5 Do CvBallO(60 + K * 9, 80 - (AbsI(K * 2 - 5) Div 2) * 2, 4, 4, MultiHue[K], 12);
          Sleeve(58, 76, 30);
          Sleeve(110, 96, 136);
          If Fire <> 0 Then Muzzle(83, 10, 24, 12);
        End;
    6 : Begin
          { canon a peinture liquide : reservoir rose, long bec sarcelle }
          PolBegin; PolAdd(79, 8); PolAdd(87, 8); PolAdd(94, 66); PolAdd(72, 66); PolShade(H_TEAL, 10);
          CvBallO(108, 56, 22, 20, H_PINK, 9);
          CvBall(108, 62, 18, 12, H_PINK, 12);
          CvEll(100, 46, 4, 3, C_WHITE);
          PolBegin; PolAdd(70, 62); PolAdd(96, 62); PolAdd(98, 76); PolAdd(68, 76); PolShade(H_YEL, 11);
          Sleeve(70, 76, 44);
          Sleeve(112, 100, 136);
          If Fire <> 0 Then
          Begin
            For K := 0 To 5 Do CvBallO(83 + Hash(K, Fire, 7) Mod 5 - 2, 6 - K, 4 - K Div 2, 4 - K Div 2, H_PINK, 12);
            CvSplat(83, 4, 6, H_PINK, 17);
          End;
        End;
  Else
    Begin
      { canon apocalypse : enorme canon arc-en-ciel au coeur lumineux }
      PolBegin; PolAdd(60, 16); PolAdd(106, 16); PolAdd(122, 104); PolAdd(44, 104); PolFill(C_OUT);
      For K := 0 To 6 Do
      Begin
        PolBegin;
        PolAdd(61 + K * 44 Div 7, 17); PolAdd(61 + (K + 1) * 44 Div 7, 17);
        PolAdd(45 + (K + 1) * 76 Div 7, 103); PolAdd(45 + K * 76 Div 7, 103);
        PolFill(CHue(MultiHue[K], 9 + (3 - AbsI(K - 2)) Div 2));
      End;
      CvBallO(83, 56, 14, 14, H_YEL, 13);
      CvBall(83, 56, 9, 9, H_GLOW, 15);
      CvEll(83, 16, 24, 7, C_OUT); CvEll(83, 16, 22, 5, CHue(H_YEL, 12)); CvEll(83, 16, 16, 3, CHue(H_GRAY, 2));
      Sleeve(52, 90, 26);
      Sleeve(116, 96, 140);
      If Fire <> 0 Then
      Begin
        For K := 0 To 6 Do CvEllRing(83, 10, 10 + K * 3, 4 + K, CHue(MultiHue[K], 12));
        CvEll(83, 10, 9, 4, C_WHITE);
      End;
    End;
  End;
End;

{ ---- visage du pere Noel (barre d'etat, 36 x 42) ---- }
{ Lv : 0 (en pleine forme) a 4 (tres fatigue) ; Lk : 0 face, 1 gauche,
  2 droite, 3 aie, 4 grand sourire ; 25 vaincu ; 26 invincible }
Procedure DrawFace(Idx : LongInt);
Var Lv, Lk, Dx, K, Ey : LongInt;
Begin
  CvClear(FcW, FcH);
  If Idx < 25 Then
  Begin
    Lv := Idx Div 5; Lk := Idx Mod 5;
  End
  Else
  Begin
    Lv := 4; Lk := 0;
  End;
  Dx := 0;
  If Lk = 1 Then Dx := -2;
  If Lk = 2 Then Dx := 2;
  { visage }
  CvBallO(18 + Dx, 21, 11, 12, H_SKIN, 11);
  { barbe et moustache }
  CvBallO(18 + Dx, 31, 13, 10, H_GRAY, 14);
  CvBall(18 + Dx, 33, 11, 8, H_GRAY, 13);
  { bonnet bleu, revers blanc, pompon }
  If Lv = 4 Then K := 3 Else K := 0;
  PolBegin; PolAdd(6 + Dx, 13); PolAdd(30 + Dx, 13); PolAdd(31 + Dx + K, 3); PolAdd(14 + Dx, 1); PolFill(C_OUT);
  PolBegin; PolAdd(7 + Dx, 12); PolAdd(29 + Dx, 12); PolAdd(30 + Dx + K, 4); PolAdd(15 + Dx, 2); PolFill(CHue(H_BLUE, 10));
  CvBallO(33 + K Div 2, 5 + K, 3, 3, H_GRAY, 14);
  CvBallO(18 + Dx, 13, 13, 3, H_GRAY, 14);
  { yeux }
  Ey := 19;
  If Idx = 25 Then
  Begin
    CvArc(13 + Dx, Ey, 2, 2, 0, 3800, 1, C_OUT); CvArc(23 + Dx, Ey, 2, 2, 0, 3800, 1, C_OUT);
  End
  Else If Idx = 26 Then
  Begin
    CvRect(9 + Dx, Ey - 2, 27 + Dx, Ey + 1, C_OUT);
    CvRect(10 + Dx, Ey - 1, 16 + Dx, Ey, CHue(H_YEL, 13)); CvRect(20 + Dx, Ey - 1, 26 + Dx, Ey, CHue(H_YEL, 13));
  End
  Else If Lk = 3 Then
  Begin
    CvLine(11 + Dx, Ey - 2, 15 + Dx, Ey, 1, C_OUT); CvLine(11 + Dx, Ey + 1, 15 + Dx, Ey, 1, C_OUT);
    CvLine(25 + Dx, Ey - 2, 21 + Dx, Ey, 1, C_OUT); CvLine(25 + Dx, Ey + 1, 21 + Dx, Ey, 1, C_OUT);
  End
  Else
  Begin
    CvEll(13 + Dx, Ey, 2, 2, C_WHITE); CvEll(23 + Dx, Ey, 2, 2, C_WHITE);
    CvEll(13 + Dx + Dx Div 2, Ey, 1, 1, CHue(H_BLUE, 6)); CvEll(23 + Dx + Dx Div 2, Ey, 1, 1, CHue(H_BLUE, 6));
    If Lv >= 3 Then
    Begin
      CvRect(11 + Dx, Ey - 2, 15 + Dx, Ey - 1, CHue(H_SKIN, 8)); CvRect(21 + Dx, Ey - 2, 25 + Dx, Ey - 1, CHue(H_SKIN, 8));
    End;
    { sourcils blancs }
    If Lv >= 2 Then
    Begin
      CvLine(10 + Dx, Ey - 3, 15 + Dx, Ey - 5, 1, C_WHITE); CvLine(26 + Dx, Ey - 3, 21 + Dx, Ey - 5, 1, C_WHITE);
    End
    Else
    Begin
      CvLine(10 + Dx, Ey - 4, 15 + Dx, Ey - 4, 1, C_WHITE); CvLine(21 + Dx, Ey - 4, 26 + Dx, Ey - 4, 1, C_WHITE);
    End;
  End;
  { nez rouge et joues }
  CvBallO(18 + Dx, 24, 2, 2, H_RED, 11);
  If Lv <= 1 Then
  Begin
    CvEll(11 + Dx, 24, 2, 1, CHue(H_PINK, 12)); CvEll(25 + Dx, 24, 2, 1, CHue(H_PINK, 12));
  End;
  { moustache et bouche }
  CvEll(14 + Dx, 27, 4, 2, CHue(H_GRAY, 15)); CvEll(22 + Dx, 27, 4, 2, CHue(H_GRAY, 15));
  If (Lk = 3) Or (Idx = 25) Then
  Begin
    CvEll(18 + Dx, 31, 3, 3, C_OUT); CvEll(18 + Dx, 31, 2, 2, CHue(H_RED, 4));
  End
  Else If (Lk = 4) Or (Lv = 0) Or (Idx = 26) Then
  Begin
    CvHalfEll(18 + Dx, 30, 5, 3, C_OUT); CvHalfEll(18 + Dx, 30, 4, 2, CHue(H_RED, 5)); CvRect(15 + Dx, 30, 21 + Dx, 30, C_WHITE);
  End
  Else If Lv <= 2 Then CvArc(18 + Dx, 28, 4, 3, 400, 1648, 1, C_OUT)
  Else CvArc(18 + Dx, 33, 4, 3, 2448, 3696, 1, C_OUT);
  { peinture recue (taches) selon la fatigue }
  For K := 0 To Lv * 2 - 1 Do
    CvEll(6 + Hash(K, Lv, 91) Mod 24, 8 + Hash(K, Lv, 92) Mod 30, 1 + K Mod 2, 1, CHue(MultiHue[K Mod 7], 11));
  If Idx = 25 Then
    For K := 0 To 7 Do CvEll(5 + Hash(K, 5, 93) Mod 26, 6 + Hash(K, 6, 93) Mod 32, 2, 2, CHue(MultiHue[K Mod 7], 11));
  If Idx = 26 Then
  Begin
    CvSpark(4, 6, 2, CHue(H_YEL, 15)); CvSpark(32, 30, 2, CHue(H_YEL, 15));
  End;
End;

{ ---- grand pere Noel bleu de l'ecran titre (120 x 160) ---- }
Procedure DrawSanta;
Var K : LongInt;
Begin
  CvClear(120, 160);
  { bottes et jambes }
  CvBox(36, 130, 54, 150, H_BLUE, 8); CvBox(66, 130, 84, 150, H_BLUE, 8);
  CvBallO(42, 153, 14, 6, H_GRAY, 3); CvBallO(78, 153, 14, 6, H_GRAY, 3);
  { manteau bleu }
  PolBegin; PolAdd(30, 70); PolAdd(90, 70); PolAdd(100, 134); PolAdd(20, 134); PolShade(H_BLUE, 9);
  CvRect(22, 128, 98, 134, C_WHITE); CvRect(56, 70, 64, 134, C_WHITE);
  CvRect(21, 128, 21, 134, C_OUT); CvRect(99, 128, 99, 134, C_OUT); CvRect(21, 135, 99, 135, C_OUT);
  { ceinture noire a boucle doree (pas de cartouchiere !) }
  CvRect(24, 104, 96, 111, CHue(H_GRAY, 2)); CvBox(52, 102, 68, 113, H_YEL, 11); CvRect(56, 105, 64, 110, CHue(H_GRAY, 2));
  { bras }
  CvLimb(32, 78, 22, 108, 12, CHue(H_BLUE, 9));
  CvLimb(88, 78, 100, 100, 12, CHue(H_BLUE, 9));
  { tete }
  CvBallO(60, 44, 20, 21, H_SKIN, 11);
  CvBallO(60, 64, 26, 20, H_GRAY, 14);
  CvBall(60, 68, 22, 15, H_GRAY, 13);
  CvEll(50, 56, 9, 4, CHue(H_GRAY, 15)); CvEll(70, 56, 9, 4, CHue(H_GRAY, 15));
  CvBallO(60, 50, 4, 4, H_RED, 11);
  CvEll(51, 40, 3, 3, C_WHITE); CvEll(69, 40, 3, 3, C_WHITE);
  CvEll(52, 40, 2, 2, CHue(H_BLUE, 6)); CvEll(70, 40, 2, 2, CHue(H_BLUE, 6));
  CvLine(46, 34, 55, 33, 2, C_WHITE); CvLine(65, 33, 74, 34, 2, C_WHITE);
  CvEll(44, 48, 4, 2, CHue(H_PINK, 12)); CvEll(76, 48, 4, 2, CHue(H_PINK, 12));
  CvHalfEll(60, 60, 7, 4, C_OUT); CvHalfEll(60, 60, 6, 3, CHue(H_RED, 5));
  { bonnet bleu }
  PolBegin; PolAdd(37, 30); PolAdd(83, 30); PolAdd(100, 12); PolAdd(66, 2); PolAdd(48, 8); PolFill(C_OUT);
  PolBegin; PolAdd(38, 29); PolAdd(82, 29); PolAdd(98, 13); PolAdd(66, 3); PolAdd(49, 9); PolFill(CHue(H_BLUE, 10));
  CvBallO(101, 15, 7, 7, H_GRAY, 14);
  CvBallO(60, 29, 25, 6, H_GRAY, 14);
  { mitraillette a peinture tenue en travers }
  PolBegin; PolAdd(14, 104); PolAdd(96, 84); PolAdd(100, 96); PolAdd(18, 116); PolShade(H_ORA, 10);
  For K := 0 To 5 Do CvRect(28 + K * 10, 101 - K * 2, 32 + K * 10, 106 - K * 2, CHue(MultiHue[K], 11));
  Hopper(70, 80, 10, 11, 51);
  PolBegin; PolAdd(96, 82); PolAdd(112, 78); PolAdd(114, 90); PolAdd(100, 96); PolShade(H_TEAL, 10);
  CvBallO(22, 108, 7, 6, H_BRN, 5); CvBallO(98, 98, 7, 6, H_BRN, 5);
  CvBallO(22, 99, 9, 4, H_GRAY, 13); CvBallO(98, 89, 9, 4, H_GRAY, 13);
  CvOutline;
End;

{ fabrique toutes les images }
Procedure MakeSprites;
Var T, F, K : LongInt;
Begin
  SprUsed := 0;
  For T := 0 To NAType - 1 Do
    For F := 0 To NAF - 1 Do
    Begin
      DrawSmiling(T, F);
      CvOutline;
      CvStore(T * NAF + F);
    End;
  For K := 0 To NItKind - 1 Do
  Begin
    DrawItem(K);
    CvStore(SF_ITEM + K);
  End;
  For K := 0 To NDeco - 1 Do
    For F := 0 To 1 Do
    Begin
      DrawDeco(K, F);
      CvStore(SF_DECO + K * 2 + F);
    End;
  For K := 1 To NWeap Do
    For F := 0 To 1 Do
    Begin
      DrawWeapon(K, F);
      CvOutline;
      CvStore(SF_WEAP + (K - 1) * 2 + F);
    End;
  For K := 0 To NFace - 1 Do
  Begin
    DrawFace(K);
    CvStore(SF_FACE + K);
  End;
  DrawSanta;
  CvStore(SF_SANTA);
End;

{ dessin d'une image dans l'image de la fenetre (ecrans, barre d'etat) :
  coin haut gauche (X, Y), agrandie Num / Den }
Procedure SprBlit(F, X, Y, Num, Den : LongInt);
Var W, H, Dw, Dh, I, J, Sx, Sy, C, B : LongInt;
Begin
  If (F < 0) Or (F >= SF_TOTAL) Then Exit;
  W := SprW[F]; H := SprH[F];
  If (W = 0) Or (Den <= 0) Then Exit;
  Dw := W * Num Div Den; Dh := H * Num Div Den;
  For I := 0 To Dw - 1 Do
  Begin
    If (X + I < 0) Or (X + I >= BW) Then Continue;
    Sx := I * Den Div Num;
    B := SprOfs[F] + Sx * H;
    For J := 0 To Dh - 1 Do
    Begin
      Sy := J * Den Div Num;
      C := Spr[B + Sy];
      If C <> 0 Then Pix(X + I, Y + J, C);
    End;
  End;
End;

{ meme chose, assombri (ombre) ou d'une seule couleur }
Procedure SprBlitC(F, X, Y, Num, Den, Col : LongInt);
Var W, H, Dw, Dh, I, J, Sx, Sy, B : LongInt;
Begin
  If (F < 0) Or (F >= SF_TOTAL) Then Exit;
  W := SprW[F]; H := SprH[F];
  If (W = 0) Or (Den <= 0) Then Exit;
  Dw := W * Num Div Den; Dh := H * Num Div Den;
  For I := 0 To Dw - 1 Do
  Begin
    Sx := I * Den Div Num;
    B := SprOfs[F] + Sx * H;
    For J := 0 To Dh - 1 Do
    Begin
      Sy := J * Den Div Num;
      If Spr[B + Sy] <> 0 Then Pix(X + I, Y + J, Col);
    End;
  End;
End;
{ ==================================================================== }
{ Le monde : carte, portes, murs secrets, fabrication des niveaux        }
{ ==================================================================== }

Const
  MF_SEC = 128;                                { case d'une salle secrete }
  MaxRoom = 40;
  MaxEdge = 140;
  MaxSec = 12;
  MaxSecW = 24;
  { sortes de liaisons }
  ET_OPEN = 0; ET_DOOR = 1; ET_KEY = 2; ET_SWITCH = 3; ET_TIMED = 4; ET_BOSS = 5; ET_SECRET = 6; ET_LIFT = 7;
  ET_NONE = 8;
  NoTex = 255;

Var
  { carte (case = y * 64 + x) }
  MKind, MTex, MFloor, MCeil, MFlag, MLight, MLBase, MDoor, MFPaint, MZone, MSecId : Array[0..MCells - 1] Of Byte;
  MPaint : Array[0..MCells * 4 - 1] Of Byte;   { texture peinte de chaque face (+1) }
  MLift : Array[0..MCells - 1] Of LongInt;     { case d'arrivee de l'ascenseur (-1) }
  { portes }
  NDoor : LongInt;
  DCell, DLock, DOpen, DState, DTimer, DVert, DTex : Array[0..MaxDoor - 1] Of LongInt;
  { interrupteurs : case -> porte (MDoor = porte + 1 ; 0 = sans porte) }
  { murs secrets }
  NSecW : LongInt;
  SwCell, SwOfs, SwState, SwDx, SwDy : Array[0..MaxSecW - 1] Of LongInt;
  NSecret : LongInt;                            { salles secretes du niveau }
  SecFound : Array[0..MaxSec - 1] Of LongInt;
  { salles (fabrication) }
  NRoom : LongInt;
  RX1, RY1, RX2, RY2, RZone, RFlag, RTex, RLight, RSlot : Array[0..MaxRoom - 1] Of LongInt;
  SlotRoom : Array[0..35] Of LongInt;
  NEdge : LongInt;
  EA, EB, ESa, ESb, EType, EKey, ETree, EDoorC, ESwC : Array[0..MaxEdge - 1] Of LongInt;
  BossExit, GW, GH, GOx, GOy, StartRoom, ExitRoom, ArenaRoom, BossRoom : LongInt;
  StartX, StartY, StartA : LongInt;
  LevIdx, LevEp, LevFlags, LevKeys, LevSeed : LongInt;
  GenOk : LongInt;
  { parcours (champ de distances, faisabilite) }
  FlowD : Array[0..MCells - 1] Of LongInt;
  BfsQ : Array[0..MCells - 1] Of LongInt;
  Reach : Array[0..MCells - 1] Of Byte;
  RTmp : Array[0..MaxRoom - 1] Of LongInt;
  LevelBaseLight : LongInt;
  UsedDoorway : Array[0..MCells - 1] Of Byte;

Function CellOf(X, Y : LongInt) : LongInt; Register;
Begin
  CellOf := (Y And 63) * 64 + (X And 63);
End;

Function InMap(X, Y : LongInt) : Boolean; Register;
Begin
  InMap := (X >= 0) And (X < MS) And (Y >= 0) And (Y < MS);
End;

{ case qui arrete le joueur et les Smilings }
Function Solid(C : LongInt) : Boolean; Register;
Var K, D : LongInt;
Begin
  If (C < 0) Or (C >= MCells) Then
  Begin
    Solid := True;
    Exit;
  End;
  K := MKind[C];
  If K = MK_EMPTY Then Solid := (MFlag[C] And MF_BLOCK) <> 0
  Else If K = MK_DOOR Then
  Begin
    D := MDoor[C] - 1;
    Solid := (D < 0) Or (DOpen[D] < 900);
  End
  Else Solid := True;
End;

Function SolidXY(X, Y : LongInt) : Boolean; Register;
Begin
  If (X < 0) Or (Y < 0) Or (X >= MS * FU) Or (Y >= MS * FU) Then SolidXY := True
  Else SolidXY := Solid((Y Shr 10) * 64 + (X Shr 10));
End;

{ ---- fabrication ---- }

Procedure SetWall(C, T : LongInt); Register;
Begin
  MKind[C] := MK_WALL;
  MTex[C] := T;
End;

Procedure CarveCell(C, Room : LongInt);
Var X, Y, K, N : LongInt;
Begin
  If MKind[C] <> MK_EMPTY Then
  Begin
    MKind[C] := MK_EMPTY;
    MFlag[C] := MFlag[C] And Not MF_BLOCK;
  End;
  X := C And 63; Y := C Shr 6;
  { murs voisins sans texture : couloir }
  For K := 0 To 3 Do
  Begin
    Case K Of
      0 : N := CellOf(X - 1, Y);
      1 : N := CellOf(X + 1, Y);
      2 : N := CellOf(X, Y - 1);
    Else
      N := CellOf(X, Y + 1);
    End;
    If (MKind[N] = MK_WALL) And (MTex[N] = NoTex) Then MTex[N] := T_CORR;
  End;
  If Room >= 0 Then
  Begin
    MFloor[C] := T_FLOOR0 + (RTex[Room] Shr 4) And 3;
    MCeil[C] := T_CEIL0 + (RTex[Room] Shr 6) Mod 3;
    MLight[C] := RLight[Room];
    MZone[C] := Room;
  End
  Else
  Begin
    MFloor[C] := T_FLOOR0 + 1;
    MCeil[C] := T_CEIL0 + 1;
    MLight[C] := MaxI(3, LevelBaseLight - 2);
    MZone[C] := 255;
  End;
End;

Function SlotX(S : LongInt) : LongInt; Register;
Begin
  SlotX := GOx + (S Mod GW) * 10;
End;

Function SlotY(S : LongInt) : LongInt; Register;
Begin
  SlotY := GOy + (S Div GW) * 10;
End;

Procedure AddEdge(A, B, Sa, Sb : LongInt);
Var K : LongInt;
Begin
  If (A = B) Or (NEdge >= MaxEdge) Then Exit;
  For K := 0 To NEdge - 1 Do
    If (ESa[K] = Sa) And (ESb[K] = Sb) Then Exit;
  EA[NEdge] := A; EB[NEdge] := B; ESa[NEdge] := Sa; ESb[NEdge] := Sb;
  EType[NEdge] := ET_OPEN; EKey[NEdge] := 0; ETree[NEdge] := 0; EDoorC[NEdge] := -1; ESwC[NEdge] := -1;
  Inc(NEdge);
End;

{ graphe des emplacements voisins (une liaison possible par paire) }
Procedure BuildEdges;
Var S, X, Y, A, B : LongInt;
Begin
  NEdge := 0;
  For S := 0 To GW * GH - 1 Do
  Begin
    X := S Mod GW; Y := S Div GW;
    A := SlotRoom[S];
    If A < 0 Then Continue;
    If X < GW - 1 Then
    Begin
      B := SlotRoom[S + 1];
      If (B >= 0) And (B <> A) Then AddEdge(A, B, S, S + 1);
    End;
    If Y < GH - 1 Then
    Begin
      B := SlotRoom[S + GW];
      If (B >= 0) And (B <> A) Then AddEdge(A, B, S, S + GW);
    End;
  End;
End;

{ arbre couvrant (Prim au hasard) a partir de la salle de depart }
Var
  RIn, RPar, RDep, RParE : Array[0..MaxRoom - 1] Of LongInt;

Procedure SpanTree;
Var N, K, Pick, Cnt, A, B : LongInt;
Begin
  For K := 0 To NRoom - 1 Do
  Begin
    RIn[K] := 0; RPar[K] := -1; RDep[K] := 0; RParE[K] := -1;
  End;
  RIn[StartRoom] := 1;
  N := 1;
  While N < NRoom Do
  Begin
    Cnt := 0;
    For K := 0 To NEdge - 1 Do
      If (EType[K] <> ET_NONE) And (RIn[EA[K]] <> RIn[EB[K]]) Then Inc(Cnt);
    If Cnt = 0 Then Break;
    Pick := GRnd(Cnt);
    For K := 0 To NEdge - 1 Do
      If (EType[K] <> ET_NONE) And (RIn[EA[K]] <> RIn[EB[K]]) Then
      Begin
        If Pick = 0 Then
        Begin
          A := EA[K]; B := EB[K];
          If RIn[A] = 0 Then
          Begin
            A := EB[K]; B := EA[K];
          End;
          RIn[B] := 1; RPar[B] := A; RParE[B] := K; RDep[B] := RDep[A] + 1;
          ETree[K] := 1;
          Inc(N);
        End;
        Dec(Pick);
      End;
  End;
End;

Function IsAnc(A, B : LongInt) : Boolean; Register;     { A est-il un ancetre de B (ou B) ? }
Begin
  While (B >= 0) And (B <> A) Do B := RPar[B];
  IsAnc := B = A;
End;

Function Children(R : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NRoom - 1 Do
    If RPar[K] = R Then Inc(N);
  Children := N;
End;

{ case interieure libre d'une salle (pas reservee, pas sur un passage) }
Function RoomCell(R : LongInt; Edge : Boolean) : LongInt;
Var T, X, Y, C : LongInt;
Begin
  For T := 0 To 60 Do
  Begin
    X := RX1[R] + GRnd(RX2[R] - RX1[R] + 1);
    Y := RY1[R] + GRnd(RY2[R] - RY1[R] + 1);
    C := Y * 64 + X;
    If (MKind[C] = MK_EMPTY) And ((MFlag[C] And (MF_RES Or MF_BLOCK Or MF_LIFT)) = 0) Then
    Begin
      RoomCell := C;
      Exit;
    End;
  End;
  RoomCell := -1;
  { repli : n'importe quelle case libre (meme reservee) }
  For Y := RY1[R] To RY2[R] Do
    For X := RX1[R] To RX2[R] Do
    Begin
      C := Y * 64 + X;
      If (MKind[C] = MK_EMPTY) And ((MFlag[C] And (MF_BLOCK Or MF_LIFT)) = 0) And Edge Then
      Begin
        RoomCell := C;
        Exit;
      End;
    End;
End;

{ creuse la liaison E (couloir d'un emplacement a l'autre) ; renvoie les
  deux passages dans le mur des salles (Pa du cote de A, Pb de B) }
Procedure CarveEdge(E : LongInt; Var Pa, Pb : LongInt);
Var Sa, Sb, A, B, Ya, Yb, Xa, Xb, C, X, Y, T, Lo, Hi : LongInt;
    Horiz : Boolean;
Begin
  Sa := ESa[E]; Sb := ESb[E]; A := EA[E]; B := EB[E];
  Horiz := (Sb = Sa + 1);
  If Horiz Then
  Begin
    { A a l'ouest, B a l'est ; rangees dans la bande de l'emplacement }
    Lo := MaxI(RY1[A], SlotY(Sa) + 2); Hi := MinI(RY2[A], SlotY(Sa) + 7);
    Ya := Lo + GRnd(Hi - Lo + 1);
    For T := 0 To 6 Do
      If (UsedDoorway[CellOf(RX2[A] + 1, Ya - 1)] <> 0) Or (UsedDoorway[CellOf(RX2[A] + 1, Ya + 1)] <> 0) Then Ya := Lo + GRnd(Hi - Lo + 1);
    Lo := MaxI(RY1[B], SlotY(Sb) + 2); Hi := MinI(RY2[B], SlotY(Sb) + 7);
    Yb := Lo + GRnd(Hi - Lo + 1);
    For T := 0 To 6 Do
      If (UsedDoorway[CellOf(RX1[B] - 1, Yb - 1)] <> 0) Or (UsedDoorway[CellOf(RX1[B] - 1, Yb + 1)] <> 0) Then Yb := Lo + GRnd(Hi - Lo + 1);
    Xa := RX2[A] + 1; Xb := RX1[B] - 1;
    C := SlotX(Sa) + 9;
    Pa := Ya * 64 + Xa; Pb := Yb * 64 + Xb;
    For X := Xa To C Do CarveCell(Ya * 64 + X, -1);
    For Y := MinI(Ya, Yb) To MaxI(Ya, Yb) Do CarveCell(Y * 64 + C, -1);
    For X := C To Xb Do CarveCell(Yb * 64 + X, -1);
  End
  Else
  Begin
    Lo := MaxI(RX1[A], SlotX(Sa) + 2); Hi := MinI(RX2[A], SlotX(Sa) + 7);
    Xa := Lo + GRnd(Hi - Lo + 1);
    For T := 0 To 6 Do
      If (UsedDoorway[CellOf(Xa - 1, RY2[A] + 1)] <> 0) Or (UsedDoorway[CellOf(Xa + 1, RY2[A] + 1)] <> 0) Then Xa := Lo + GRnd(Hi - Lo + 1);
    Lo := MaxI(RX1[B], SlotX(Sb) + 2); Hi := MinI(RX2[B], SlotX(Sb) + 7);
    Xb := Lo + GRnd(Hi - Lo + 1);
    For T := 0 To 6 Do
      If (UsedDoorway[CellOf(Xb - 1, RY1[B] - 1)] <> 0) Or (UsedDoorway[CellOf(Xb + 1, RY1[B] - 1)] <> 0) Then Xb := Lo + GRnd(Hi - Lo + 1);
    Ya := RY2[A] + 1; Yb := RY1[B] - 1;
    C := SlotY(Sa) + 9;
    Pa := Ya * 64 + Xa; Pb := Yb * 64 + Xb;
    For Y := Ya To C Do CarveCell(Y * 64 + Xa, -1);
    For X := MinI(Xa, Xb) To MaxI(Xa, Xb) Do CarveCell(C * 64 + X, -1);
    For Y := C To Yb Do CarveCell(Y * 64 + Xb, -1);
  End;
  UsedDoorway[Pa] := 1; UsedDoorway[Pb] := 1;
  { les cases juste derriere les passages restent libres }
  If Horiz Then
  Begin
    MFlag[Pa - 1] := MFlag[Pa - 1] Or MF_RES; MFlag[Pb + 1] := MFlag[Pb + 1] Or MF_RES;
  End
  Else
  Begin
    MFlag[Pa - 64] := MFlag[Pa - 64] Or MF_RES; MFlag[Pb + 64] := MFlag[Pb + 64] Or MF_RES;
  End;
  MFlag[Pa] := MFlag[Pa] Or MF_RES; MFlag[Pb] := MFlag[Pb] Or MF_RES;
End;

Function AddDoor(C, Lock : LongInt) : LongInt;
Var X, Y : LongInt;
Begin
  AddDoor := -1;
  If NDoor >= MaxDoor Then Exit;
  X := C And 63; Y := C Shr 6;
  MKind[C] := MK_DOOR;
  MDoor[C] := NDoor + 1;
  DCell[NDoor] := C; DLock[NDoor] := Lock; DOpen[NDoor] := 0; DState[NDoor] := 0; DTimer[NDoor] := 0;
  { plan de la porte : perpendiculaire au passage }
  If (MKind[CellOf(X - 1, Y)] = MK_EMPTY) Or (MKind[CellOf(X + 1, Y)] = MK_EMPTY) Then DVert[NDoor] := 1 Else DVert[NDoor] := 0;
  Case Lock Of
    DL_RED : DTex[NDoor] := T_DOORR;
    DL_BLUE : DTex[NDoor] := T_DOORB;
    DL_YELLOW : DTex[NDoor] := T_DOORY;
    DL_SWITCH : DTex[NDoor] := T_DOORS;
    DL_BOSS : DTex[NDoor] := T_DOORG;
    DL_TIMED : DTex[NDoor] := T_DOORT;
  Else
    DTex[NDoor] := T_DOOR;
  End;
  AddDoor := NDoor;
  Inc(NDoor);
End;

Function AddSecretWall(C, Dx, Dy : LongInt) : LongInt;
Begin
  AddSecretWall := -1;
  If NSecW >= MaxSecW Then Exit;
  MKind[C] := MK_SECRET;
  If MTex[C] = NoTex Then MTex[C] := T_SECRW;
  SwCell[NSecW] := C; SwOfs[NSecW] := 0; SwState[NSecW] := 0; SwDx[NSecW] := Dx; SwDy[NSecW] := Dy;
  MDoor[C] := NSecW + 1;
  AddSecretWall := NSecW;
  Inc(NSecW);
End;

{ un mur de la salle R (case du contour) face a l'interieur, pour un
  interrupteur ou la sortie ; renvoie la case du mur }
Function RingWall(R : LongInt) : LongInt;
Var T, X, Y, C, In0 : LongInt;
Begin
  RingWall := -1;
  For T := 0 To 80 Do
  Begin
    Case GRnd(4) Of
      0 : Begin X := RX1[R] + GRnd(RX2[R] - RX1[R] + 1); Y := RY1[R] - 1; In0 := CellOf(X, Y + 1); End;
      1 : Begin X := RX1[R] + GRnd(RX2[R] - RX1[R] + 1); Y := RY2[R] + 1; In0 := CellOf(X, Y - 1); End;
      2 : Begin X := RX1[R] - 1; Y := RY1[R] + GRnd(RY2[R] - RY1[R] + 1); In0 := CellOf(X + 1, Y); End;
    Else
      Begin X := RX2[R] + 1; Y := RY1[R] + GRnd(RY2[R] - RY1[R] + 1); In0 := CellOf(X - 1, Y); End;
    End;
    C := CellOf(X, Y);
    If (MKind[C] = MK_WALL) And (UsedDoorway[C] = 0) And ((MFlag[In0] And (MF_RES Or MF_BLOCK)) = 0) And
       (MKind[In0] = MK_EMPTY) Then
    Begin
      MFlag[In0] := MFlag[In0] Or MF_RES;
      UsedDoorway[C] := 1;
      RingWall := C;
      Exit;
    End;
  End;
End;

{ ---- objets et Smilings du niveau (remplis par la fabrication) ---- }
Var
  NItem : LongInt;
  IX, IY, IKind, IAlive, ISec : Array[0..MaxItem - 1] Of LongInt;
  NDec : LongInt;
  DcX, DcY, DcKind : Array[0..MaxDeco - 1] Of LongInt;
  NAct : LongInt;
  AcX, AcY, AcZ, AcT, AHp, AMaxHp, AState, ATimer, AAng, ACool, ASlow, ADizzy, AGlue, ABoss, ASx, ASy, ADeadT,
  APhase, ACount, AWake, ASize, ASumm : Array[0..MaxAct - 1] Of LongInt;
  TotalEn, TotalIt : LongInt;

Procedure AddItem(C, K : LongInt);
Begin
  If (C < 0) Or (NItem >= MaxItem) Then Exit;
  IX[NItem] := (C And 63) * FU + 512 + GRnd(200) - 100; IY[NItem] := (C Shr 6) * FU + 512 + GRnd(200) - 100;
  IKind[NItem] := K; IAlive[NItem] := 1; ISec[NItem] := MSecId[C];
  MFlag[C] := MFlag[C] Or MF_RES;
  Inc(NItem);
End;

Procedure AddDeco(C, K : LongInt);
Begin
  If (C < 0) Or (NDec >= MaxDeco) Then Exit;
  DcX[NDec] := (C And 63) * FU + 512; DcY[NDec] := (C Shr 6) * FU + 512; DcKind[NDec] := K;
  If DecoSolid[K] <> 0 Then MFlag[C] := MFlag[C] Or MF_BLOCK;
  MFlag[C] := MFlag[C] Or MF_RES;
  Inc(NDec);
End;

Procedure AddActor(C, T : LongInt);
Var Hp : LongInt;
Begin
  If (C < 0) Or (NAct >= MaxAct) Then Exit;
  AcX[NAct] := (C And 63) * FU + 512; AcY[NAct] := (C Shr 6) * FU + 512; AcZ[NAct] := 0;
  If T = AT_FLY Then AcZ[NAct] := 260;
  AcT[NAct] := T;
  Hp := ATHp[T];
  AHp[NAct] := Hp; AMaxHp[NAct] := Hp;
  AState[NAct] := S_IDLE; ATimer[NAct] := GRnd(30); AAng[NAct] := GRnd(4096); ACool[NAct] := 0;
  ASlow[NAct] := 0; ADizzy[NAct] := 0; AGlue[NAct] := 0; ABoss[NAct] := 0; ASx[NAct] := AcX[NAct]; ASy[NAct] := AcY[NAct];
  ADeadT[NAct] := 0; APhase[NAct] := GRnd(8); ACount[NAct] := 1; AWake[NAct] := 0; ASize[NAct] := 100; ASumm[NAct] := -1;
  MFlag[C] := MFlag[C] Or MF_RES;
  Inc(NAct);
End;

{ sortes de Smilings permises dans le niveau L }
Function PickEnemy(L : LongInt) : LongInt;
Var R, E, N : LongInt;
Begin
  E := L Div 9; N := L Mod 9;
  R := GRnd(100);
  If E = 0 Then
  Begin
    If (N >= 2) And (R < 25) Then PickEnemy := AT_FUR
    Else If (N >= 4) And (R < 38) Then PickEnemy := AT_SPIT
    Else If (N >= 6) And (R < 45) Then PickEnemy := AT_ARM
    Else PickEnemy := AT_ORD;
  End
  Else If E = 1 Then
  Begin
    If R < 22 Then PickEnemy := AT_FUR
    Else If R < 40 Then PickEnemy := AT_SPIT
    Else If R < 52 Then PickEnemy := AT_FLY
    Else If (N >= 2) And (R < 62) Then PickEnemy := AT_ARM
    Else If (N >= 5) And (R < 68) Then PickEnemy := AT_MULT
    Else PickEnemy := AT_ORD;
  End
  Else
  Begin
    If R < 20 Then PickEnemy := AT_FUR
    Else If R < 34 Then PickEnemy := AT_SPIT
    Else If R < 48 Then PickEnemy := AT_FLY
    Else If R < 62 Then PickEnemy := AT_ARM
    Else If R < 72 Then PickEnemy := AT_MULT
    Else PickEnemy := AT_ORD;
  End;
End;

Var
  GenDiff, GenMode : LongInt;                  { difficulte et mode pour la fabrication }

{ fabrique le niveau L (0..26 ; 27 = arene de survie) }
Procedure GenLevel(L : LongInt);
Var S, X, Y, K, R, W, H, T, A, B, C, N, NK, E, Pa, Pb, Path, Cnt, Z, D, Lim : LongInt;
    PathR : Array[0..MaxRoom - 1] Of LongInt;
    KeyRoom : Array[0..3] Of LongInt;
    Ok : Boolean;
Begin
  LevIdx := L;
  If L >= 27 Then
  Begin
    LevEp := 2; LevFlags := LF_HALLS Or LF_SKY; LevKeys := 0; GW := 4; GH := 4;
  End
  Else
  Begin
    LevEp := L Div 9; LevFlags := LvFlags[L]; LevKeys := LvKeys[L]; GW := LvGW[L]; GH := LvGH[L];
  End;
  LevSeed := 1000 + L * 7919;
  GenSeed := LevSeed;
  GOx := (MS - GW * 10) Div 2; GOy := (MS - GH * 10) Div 2;
  FillChar(MKind, SizeOf(MKind), MK_WALL);
  FillChar(MTex, SizeOf(MTex), NoTex);
  FillChar(MFloor, SizeOf(MFloor), T_FLOOR0);
  FillChar(MCeil, SizeOf(MCeil), T_CEIL0);
  FillChar(MFlag, SizeOf(MFlag), 0);
  FillChar(MLight, SizeOf(MLight), 8);
  FillChar(MDoor, SizeOf(MDoor), 0);
  FillChar(MPaint, SizeOf(MPaint), 0);
  FillChar(MFPaint, SizeOf(MFPaint), 0);
  FillChar(MZone, SizeOf(MZone), 255);
  FillChar(MSecId, SizeOf(MSecId), 0);
  FillChar(UsedDoorway, SizeOf(UsedDoorway), 0);
  For C := 0 To MCells - 1 Do MLift[C] := -1;
  NDoor := 0; NSecW := 0; NSecret := 0; NItem := 0; NDec := 0; NAct := 0;
  For K := 0 To MaxSec - 1 Do SecFound[K] := 0;
  If (LevFlags And LF_DARK) <> 0 Then LevelBaseLight := 8 Else LevelBaseLight := 12;
  { ---- salles ---- }
  For S := 0 To 35 Do SlotRoom[S] := -1;
  NRoom := 0;
  ArenaRoom := -1; BossRoom := -1;
  { arene des chefs (2 x 2) dans un coin ; arene de survie au centre }
  If ((LevFlags And LF_BOSS) <> 0) Or (L >= 27) Then
  Begin
    If L >= 27 Then
    Begin
      X := 1; Y := 1;
    End
    Else
    Begin
      X := GW - 2; Y := GH - 2;
    End;
    R := NRoom; Inc(NRoom);
    RX1[R] := SlotX(Y * GW + X) + 2; RY1[R] := SlotY(Y * GW + X) + 2;
    RX2[R] := SlotX(Y * GW + X + 1) + 7; RY2[R] := SlotY((Y + 1) * GW + X) + 7;
    RFlag[R] := 1; RSlot[R] := Y * GW + X;
    SlotRoom[Y * GW + X] := R; SlotRoom[Y * GW + X + 1] := R; SlotRoom[(Y + 1) * GW + X] := R; SlotRoom[(Y + 1) * GW + X + 1] := R;
    ArenaRoom := R;
  End;
  BossExit := -1;
  If (ArenaRoom >= 0) And (L < 27) Then
  Begin
    If GRnd(2) = 0 Then BossExit := (GH - 1) * GW + GW - 3 Else BossExit := (GH - 3) * GW + GW - 1;
  End;
  For S := 0 To GW * GH - 1 Do
  Begin
    If SlotRoom[S] >= 0 Then Continue;
    R := NRoom; Inc(NRoom);
    RFlag[R] := 0; RSlot[R] := S;
    SlotRoom[S] := R;
    X := S Mod GW; Y := S Div GW;
    If S = BossExit Then
    Begin
      W := 3 + GRnd(3); H := 3 + GRnd(3);
      RX1[R] := SlotX(S) + 2 + GRnd(6 - W + 1); RX2[R] := RX1[R] + W - 1;
      RY1[R] := SlotY(S) + 2 + GRnd(6 - H + 1); RY2[R] := RY1[R] + H - 1;
      Continue;
    End;
    { grande salle sur deux emplacements }
    If ((LevFlags And LF_HALLS) <> 0) And (GRnd(100) < 30) Then
    Begin
      If (X < GW - 1) And (SlotRoom[S + 1] < 0) And (S + 1 <> BossExit) And (GRnd(2) = 0) Then
      Begin
        SlotRoom[S + 1] := R;
        RX1[R] := SlotX(S) + 2 + GRnd(2); RX2[R] := SlotX(S + 1) + 7 - GRnd(2);
        H := 3 + GRnd(4); RY1[R] := SlotY(S) + 2 + GRnd(6 - H + 1); RY2[R] := RY1[R] + H - 1;
        RFlag[R] := 2;
        Continue;
      End;
      If (Y < GH - 1) And (SlotRoom[S + GW] < 0) And (S + GW <> BossExit) Then
      Begin
        SlotRoom[S + GW] := R;
        RY1[R] := SlotY(S) + 2 + GRnd(2); RY2[R] := SlotY(S + GW) + 7 - GRnd(2);
        W := 3 + GRnd(4); RX1[R] := SlotX(S) + 2 + GRnd(6 - W + 1); RX2[R] := RX1[R] + W - 1;
        RFlag[R] := 2;
        Continue;
      End;
    End;
    { salle simple ou carrefour }
    If (GRnd(100) < 12) Or (((LevFlags And LF_MAZE) <> 0) And (GRnd(100) < 35)) Then
    Begin
      W := 1; H := 1;
    End
    Else If (LevFlags And LF_SMALL) <> 0 Then
    Begin
      W := 2 + GRnd(3); H := 2 + GRnd(3);
    End
    Else
    Begin
      W := 3 + GRnd(4); H := 3 + GRnd(4);
    End;
    RX1[R] := SlotX(S) + 2 + GRnd(6 - W + 1); RX2[R] := RX1[R] + W - 1;
    RY1[R] := SlotY(S) + 2 + GRnd(6 - H + 1); RY2[R] := RY1[R] + H - 1;
  End;
  { apparence et lumiere de chaque salle }
  For R := 0 To NRoom - 1 Do
  Begin
    RTex[R] := GRnd(8) Or (GRnd(4) Shl 4) Or (GRnd(3) Shl 6);
    RLight[R] := Clamp(LevelBaseLight + GRnd(4) - 1, 4, 15);
    If R = ArenaRoom Then RLight[R] := MaxI(RLight[R], 12);
  End;
  { creuser les salles, contour de la texture de la salle }
  For R := 0 To NRoom - 1 Do
  Begin
    For Y := RY1[R] - 1 To RY2[R] + 1 Do
      For X := RX1[R] - 1 To RX2[R] + 1 Do
      Begin
        C := CellOf(X, Y);
        If (X < RX1[R]) Or (X > RX2[R]) Or (Y < RY1[R]) Or (Y > RY2[R]) Then
        Begin
          If MKind[C] = MK_WALL Then MTex[C] := T_WALL0 + (RTex[R] And 7);
        End
        Else CarveCell(C, R);
      End;
    { ciel des grandes salles (cours) }
    If ((LevFlags And LF_SKY) <> 0) And (RFlag[R] <> 0) Then
      For Y := RY1[R] To RY2[R] Do
        For X := RX1[R] To RX2[R] Do MFlag[Y * 64 + X] := MFlag[Y * 64 + X] Or MF_SKY;
  End;
  { ---- depart, sortie, arbre ---- }
  If L >= 27 Then StartRoom := ArenaRoom Else StartRoom := SlotRoom[0];
  BuildEdges;
  { la salle de sortie des niveaux de chef : a cote de l'arene, une seule liaison }
  ExitRoom := -1;
  If (ArenaRoom >= 0) And (L < 27) Then
  Begin
    { emplacement voisin de l'arene, le plus loin du depart }
    ExitRoom := SlotRoom[BossExit];
    For K := 0 To NEdge - 1 Do
      If ((EA[K] = ExitRoom) Or (EB[K] = ExitRoom)) And (EA[K] <> ArenaRoom) And (EB[K] <> ArenaRoom) Then EType[K] := ET_NONE;
  End;
  SpanTree;
  If ExitRoom < 0 Then
  Begin
    { la salle la plus profonde de l'arbre }
    ExitRoom := StartRoom;
    For R := 0 To NRoom - 1 Do
      If ((RX2[R] - RX1[R] + 1) * (RY2[R] - RY1[R] + 1) >= 4) And ((RDep[R] > RDep[ExitRoom]) Or (ExitRoom = StartRoom)) Then ExitRoom := R;
    If L >= 27 Then ExitRoom := -1;
  End;
  { chemin de l'entree a la sortie }
  Path := 0;
  If ExitRoom >= 0 Then
  Begin
    R := ExitRoom;
    While R >= 0 Do
    Begin
      PathR[Path] := R; Inc(Path);
      R := RPar[R];
    End;
  End;
  { PathR[Path - 1] = depart ... PathR[0] = sortie }
  For K := 0 To NRoom - 1 Do RZone[K] := 0;
  { ---- verrous sur le chemin : porte de la cle k (1..K) ---- }
  NK := LevKeys;
  If Path < 3 Then NK := 0;
  If NK > Path - 2 Then NK := MaxI(0, Path - 2);
  For K := 0 To 3 Do KeyRoom[K] := -1;
  For K := 1 To NK Do
  Begin
    { chambre B (cote loin) de la porte k : position k / (N + 1) sur le chemin }
    T := Path - 1 - (K * (Path - 1)) Div (NK + 1);
    If T >= Path - 1 Then T := Path - 2;
    If T < 0 Then T := 0;
    B := PathR[T];
    If (ArenaRoom >= 0) And (B = ExitRoom) And (K = NK) And (T + 1 < Path - 1) Then
    Begin
      B := PathR[T + 1];
    End;
    E := RParE[B];
    If (E >= 0) And (EType[E] = ET_OPEN) Then
    Begin
      EType[E] := ET_KEY; EKey[E] := K;
    End;
  End;
  { boss : la porte de l'arene vers la sortie }
  If (ArenaRoom >= 0) And (ExitRoom >= 0) Then
  Begin
    E := RParE[ExitRoom];
    If E >= 0 Then
    Begin
      EType[E] := ET_BOSS; EKey[E] := 0;
    End;
  End;
  { zones : nombre de portes a cle entre le depart et la salle }
  For R := 0 To NRoom - 1 Do
  Begin
    Z := 0; A := R;
    While RPar[A] >= 0 Do
    Begin
      If EType[RParE[A]] = ET_KEY Then Z := MaxI(Z, EKey[RParE[A]]);
      A := RPar[A];
    End;
    RZone[R] := Z;
  End;
  { cle k : dans une salle de la zone k - 1, a l'ecart du chemin si possible }
  For K := 1 To NK Do
  Begin
    Cnt := 0;
    For R := 0 To NRoom - 1 Do RTmp[R] := 0;
    For R := 0 To NRoom - 1 Do
      If (RZone[R] = K - 1) And (R <> StartRoom) And (R <> ExitRoom) And (R <> ArenaRoom) Then
      Begin
        Ok := True;
        For T := 0 To Path - 1 Do
          If PathR[T] = R Then Ok := False;
        For T := 1 To 3 Do
          If KeyRoom[T] = R Then Ok := False;
        If Ok Then
        Begin
          RTmp[R] := 1; Inc(Cnt);
        End;
      End;
    If Cnt = 0 Then
      For R := 0 To NRoom - 1 Do
        If (RZone[R] = K - 1) And (R <> ExitRoom) And (R <> ArenaRoom) And ((R <> StartRoom) Or (K = 1)) Then
        Begin
          Ok := True;
          For T := 1 To 3 Do
            If KeyRoom[T] = R Then Ok := False;
          If Ok Then
          Begin
            RTmp[R] := 1; Inc(Cnt);
          End;
        End;
    If Cnt = 0 Then
    Begin
      RTmp[StartRoom] := 1; Cnt := 1;
    End;
    T := GRnd(Cnt);
    For R := 0 To NRoom - 1 Do
      If RTmp[R] <> 0 Then
      Begin
        If T = 0 Then KeyRoom[K] := R;
        Dec(T);
      End;
  End;
  { boucles dans une meme zone (pas pour la sortie des chefs) }
  If (LevFlags And LF_MAZE) <> 0 Then Lim := 45 Else Lim := 25;
  For K := 0 To NEdge - 1 Do
    If (ETree[K] = 0) And (EType[K] = ET_OPEN) Then
    Begin
      If (RZone[EA[K]] = RZone[EB[K]]) And (EA[K] <> ExitRoom) And (EB[K] <> ExitRoom) And (GRnd(100) < Lim) Then ETree[K] := 2
      Else EType[K] := ET_NONE;
    End;
  { salle d'ascenseur : une feuille reliee seulement par l'ascenseur }
  A := -1;
  If ((LevFlags And LF_LIFTS) <> 0) Then
  Begin
    For R := NRoom - 1 DownTo 0 Do
      If (A < 0) And (R <> StartRoom) And (R <> ExitRoom) And (R <> ArenaRoom) And (Children(R) = 0) And (RPar[R] >= 0) And
         (RX2[R] > RX1[R]) And (R <> KeyRoom[1]) And (R <> KeyRoom[2]) And (R <> KeyRoom[3]) Then
      Begin
        Ok := True;
        For K := 0 To NEdge - 1 Do
          If (ETree[K] = 2) And ((EA[K] = R) Or (EB[K] = R)) Then Ok := False;
        If Ok And (EType[RParE[R]] = ET_OPEN) Then A := R;
      End;
    If A >= 0 Then EType[RParE[A]] := ET_LIFT;
  End;
  { portes simples, interrupteurs, portes temporisees sur les branches }
  For K := 0 To NEdge - 1 Do
    If (EType[K] = ET_OPEN) And (ETree[K] <> 0) Then
    Begin
      T := GRnd(100);
      If T < 45 Then EType[K] := ET_DOOR
      Else If (T < 57) And (L > 0) Then EType[K] := ET_SWITCH
      Else If (T < 64) And (L > 2) Then EType[K] := ET_TIMED;
      { pas d'interrupteur sur le chemin ni vers une salle a cle }
      If (EType[K] = ET_SWITCH) Or (EType[K] = ET_TIMED) Then
        For T := 0 To Path - 1 Do
          If (PathR[T] = EA[K]) Or (PathR[T] = EB[K]) Then EType[K] := ET_DOOR;
    End;
  { salles secretes : feuilles libres }
  Cnt := 0;
  For R := 0 To NRoom - 1 Do
    If (R <> StartRoom) And (R <> ExitRoom) And (R <> ArenaRoom) And (Children(R) = 0) And (RPar[R] >= 0) And
       (R <> KeyRoom[1]) And (R <> KeyRoom[2]) And (R <> KeyRoom[3]) And (R <> A) And (Cnt < 2) Then
    Begin
      Ok := ((EType[RParE[R]] = ET_OPEN) Or (EType[RParE[R]] = ET_DOOR)) And ((RX2[R] - RX1[R] + 1) * (RY2[R] - RY1[R] + 1) <= 30);
      For K := 0 To NEdge - 1 Do
        If (ETree[K] = 2) And (EType[K] <> ET_NONE) And ((EA[K] = R) Or (EB[K] = R)) Then Ok := False;
      If Ok And (GRnd(100) < 70) Then
      Begin
        EType[RParE[R]] := ET_SECRET;
        RFlag[R] := RFlag[R] Or 4;
        Inc(Cnt);
      End;
    End;
  { ---- creuser les liaisons ---- }
  For K := 0 To NEdge - 1 Do
  Begin
    If (EType[K] = ET_NONE) Or (EType[K] = ET_LIFT) Then Continue;
    If (ETree[K] = 0) Then Continue;
    CarveEdge(K, Pa, Pb);
    { la porte du cote de la salle la plus loin du depart }
    If RDep[EB[K]] >= RDep[EA[K]] Then C := Pb Else C := Pa;
    If ((EType[K] = ET_KEY) Or (EType[K] = ET_BOSS)) And (RPar[EA[K]] = EB[K]) Then C := Pa;
    If ((EType[K] = ET_KEY) Or (EType[K] = ET_BOSS)) And (RPar[EB[K]] = EA[K]) Then C := Pb;
    EDoorC[K] := C;
    Case EType[K] Of
      ET_DOOR : D := AddDoor(C, DL_NONE);
      ET_KEY : D := AddDoor(C, EKey[K]);
      ET_BOSS : D := AddDoor(C, DL_BOSS);
      ET_SWITCH : D := AddDoor(C, DL_SWITCH);
      ET_TIMED : D := AddDoor(C, DL_TIMED);
      ET_SECRET : D := -1;
    Else
      D := -1;
    End;
    If D < 0 Then;
  End;
  { murs secrets : le passage du cote de la salle secrete devient un mur qui recule }
  For K := 0 To NEdge - 1 Do
    If (EType[K] = ET_SECRET) And (ETree[K] <> 0) Then
    Begin
      If (RFlag[EA[K]] And 4) <> 0 Then R := EA[K] Else R := EB[K];
      C := EDoorC[K];
      { case du passage contre la salle secrete }
      X := C And 63; Y := C Shr 6;
      If (X >= RX1[R] - 1) And (X <= RX2[R] + 1) And (Y >= RY1[R] - 1) And (Y <= RY2[R] + 1) Then
      Begin
        If X = RX1[R] - 1 Then AddSecretWall(C, 1, 0)
        Else If X = RX2[R] + 1 Then AddSecretWall(C, -1, 0)
        Else If Y = RY1[R] - 1 Then AddSecretWall(C, 0, 1)
        Else AddSecretWall(C, 0, -1);
        MTex[C] := T_WALL0 + (RTex[R] And 7);
      End;
    End;
  { cases des salles secretes }
  For R := 0 To NRoom - 1 Do
    If ((RFlag[R] And 4) <> 0) And (NSecret < MaxSec) Then
    Begin
      Inc(NSecret);
      For Y := RY1[R] To RY2[R] Do
        For X := RX1[R] To RX2[R] Do
        Begin
          MFlag[Y * 64 + X] := MFlag[Y * 64 + X] Or MF_SEC;
          MSecId[Y * 64 + X] := NSecret;
        End;
    End;
  { niche secrete garantie : une case derriere un mur d'une salle }
  If NSecret < MaxSec Then
    For T := 0 To 200 Do
    Begin
      R := GRnd(NRoom);
      If (R = StartRoom) Or ((RFlag[R] And 4) <> 0) Then Continue;
      C := RingWall(R);
      If C < 0 Then Continue;
      X := C And 63; Y := C Shr 6;
      { direction vers l'exterieur }
      If X = RX1[R] - 1 Then
      Begin
        A := -1; B := 0;
      End
      Else If X = RX2[R] + 1 Then
      Begin
        A := 1; B := 0;
      End
      Else If Y = RY1[R] - 1 Then
      Begin
        A := 0; B := -1;
      End
      Else
      Begin
        A := 0; B := 1;
      End;
      D := CellOf(X + A, Y + B);
      { la niche et ses voisines doivent etre des murs intacts }
      Ok := InMap(X + A * 2, Y + B * 2) And (X + A * 2 > 0) And (Y + B * 2 > 0) And (X + A * 2 < MS - 1) And (Y + B * 2 < MS - 1);
      If Ok Then
        For K := -1 To 1 Do
          For E := 0 To 2 Do
          Begin
            N := CellOf(X + A * E + B * K, Y + B * E + A * K);
            If (E > 0) Or (K <> 0) Then
              If (MKind[N] <> MK_WALL) Or (UsedDoorway[N] <> 0) Then Ok := False;
          End;
      If Not Ok Then
      Begin
        UsedDoorway[C] := 0;
        Continue;
      End;
      CarveCell(D, R);
      MTex[CellOf(X + A * 2, Y + B * 2)] := T_WALL0 + (RTex[R] And 7);
      AddSecretWall(C, A, B);
      MTex[C] := T_WALL0 + (RTex[R] And 7);
      Inc(NSecret);
      MFlag[D] := MFlag[D] Or MF_SEC; MSecId[D] := NSecret;
      Case GRnd(5) Of
        0 : AddItem(D, IT_STAR);
        1 : AddItem(D, IT_GIFT);
        2 : AddItem(D, IT_MCOAT);
        3 : AddItem(D, IT_BALLBOX);
      Else
        AddItem(D, IT_SACK);
      End;
      MFlag[D] := MFlag[D] And Not MF_RES;
      Break;
    End;
  { ---- ascenseur ---- }
  If (LevFlags And LF_LIFTS) <> 0 Then
  Begin
    For K := 0 To NEdge - 1 Do
      If EType[K] = ET_LIFT Then
      Begin
        If RPar[EA[K]] = EB[K] Then A := EA[K] Else A := EB[K];
        { autre bout : une salle de la meme zone, loin }
        B := -1;
        For R := 0 To NRoom - 1 Do
          If (R <> A) And (RZone[R] = RZone[A]) And (R <> ExitRoom) And ((RFlag[R] And 4) = 0) And (R <> ArenaRoom) Then
            If (B < 0) Or (AbsI(RX1[R] - RX1[A]) + AbsI(RY1[R] - RY1[A]) > AbsI(RX1[B] - RX1[A]) + AbsI(RY1[B] - RY1[A])) Then B := R;
        If B < 0 Then B := StartRoom;
        Pa := RoomCell(A, False); Pb := RoomCell(B, False);
        If (Pa >= 0) And (Pb >= 0) Then
        Begin
          MFlag[Pa] := MFlag[Pa] Or MF_LIFT Or MF_RES; MFlag[Pb] := MFlag[Pb] Or MF_LIFT Or MF_RES;
          MFloor[Pa] := T_LIFTF; MFloor[Pb] := T_LIFTF;
          MLift[Pa] := Pb; MLift[Pb] := Pa;
        End;
      End;
  End;
  { ---- depart ---- }
  R := StartRoom;
  X := (RX1[R] + RX2[R]) Div 2; Y := (RY1[R] + RY2[R]) Div 2;
  StartX := X * FU + 512; StartY := Y * FU + 512;
  StartA := 0;
  MFlag[Y * 64 + X] := MFlag[Y * 64 + X] Or MF_RES;
  { ---- sortie ---- }
  If (ExitRoom >= 0) And (L <> 25) Then
  Begin
    C := RingWall(ExitRoom);
    If C >= 0 Then
    Begin
      MKind[C] := MK_EXIT; MTex[C] := T_EXIT;
    End;
    For Y := RY1[ExitRoom] To RY2[ExitRoom] Do
      For X := RX1[ExitRoom] To RX2[ExitRoom] Do
        If (MFlag[Y * 64 + X] And MF_LIFT) = 0 Then MFloor[Y * 64 + X] := T_EXITF;
  End;
  { machine a sourires (dernier niveau) : dans l'arene }
  If L = 25 Then
    For K := 0 To 2 Do
    Begin
      C := RingWall(ArenaRoom);
      If C >= 0 Then
      Begin
        MKind[C] := MK_MACHINE; MTex[C] := T_MACH;
      End;
    End;
  { sortie secrete : au fond d'une salle secrete }
  If ((LevFlags And LF_SEXIT) <> 0) Then
  Begin
    C := -1;
    For R := 0 To NRoom - 1 Do
      If (C < 0) And ((RFlag[R] And 4) <> 0) Then C := RingWall(R);
    If C < 0 Then
      For R := NRoom - 1 DownTo 0 Do
        If (C < 0) And (R <> StartRoom) And (R <> ExitRoom) Then C := RingWall(R);
    If C >= 0 Then
    Begin
      MKind[C] := MK_SEXIT; MTex[C] := T_SEXIT;
    End;
  End;
  { ---- interrupteurs des portes ---- }
  For K := 0 To NEdge - 1 Do
    If ((EType[K] = ET_SWITCH) Or (EType[K] = ET_TIMED)) And (EDoorC[K] >= 0) Then
    Begin
      { salle du cote du depart }
      If RDep[EA[K]] <= RDep[EB[K]] Then R := EA[K] Else R := EB[K];
      C := RingWall(R);
      If C >= 0 Then
      Begin
        MKind[C] := MK_SWITCH; MTex[C] := T_SWOFF;
        MDoor[C] := MDoor[EDoorC[K]];
        ESwC[K] := C;
      End
      Else
      Begin
        { pas de place : porte simple }
        DLock[MDoor[EDoorC[K]] - 1] := DL_NONE; DTex[MDoor[EDoorC[K]] - 1] := T_DOOR;
      End;
    End;
  { ---- cles ---- }
  For K := 1 To NK Do
    If KeyRoom[K] >= 0 Then AddItem(RoomCell(KeyRoom[K], True), IT_KEYR + K - 1);
  { ---- decor : coins des salles et piliers ---- }
  For R := 0 To NRoom - 1 Do
  Begin
    If (RX2[R] - RX1[R] < 2) Or (RY2[R] - RY1[R] < 2) Then Continue;
    For K := 0 To 3 Do
    Begin
      If GRnd(100) > 55 Then Continue;
      If K And 1 = 0 Then X := RX1[R] Else X := RX2[R];
      If K And 2 = 0 Then Y := RY1[R] Else Y := RY2[R];
      C := Y * 64 + X;
      If (MFlag[C] And (MF_RES Or MF_LIFT)) <> 0 Then Continue;
      Case LevEp Of
        0 : Case GRnd(6) Of
              0 : T := DK_LAMP; 1 : T := DK_BARREL; 2 : T := DK_CRATE; 3 : T := DK_TOY;
              4 : If (LevFlags And LF_COLD) <> 0 Then T := DK_SNOWMAN Else T := DK_TREE;
            Else T := DK_PIPE;
            End;
        1 : Case GRnd(6) Of
              0 : T := DK_LAMP; 1 : T := DK_VAT; 2 : T := DK_FLASK; 3 : T := DK_BARREL; 4 : T := DK_PIPE;
            Else T := DK_MACHINE;
            End;
      Else
        Case GRnd(6) Of
          0 : T := DK_TORCH; 1 : T := DK_BRAZ; 2 : T := DK_STATUE; 3 : T := DK_BARREL; 4 : T := DK_TORCH;
        Else T := DK_CRATE;
        End;
      End;
      If ((LevFlags And LF_TREES) <> 0) And (GRnd(2) = 0) Then T := DK_TREE;
      AddDeco(C, T);
    End;
    { pilier au centre des grandes salles }
    If (RX2[R] - RX1[R] >= 5) And (RY2[R] - RY1[R] >= 4) And (GRnd(2) = 0) Then
    Begin
      X := (RX1[R] + RX2[R]) Div 2; Y := (RY1[R] + RY2[R]) Div 2;
      C := Y * 64 + X;
      If (MFlag[C] And (MF_RES Or MF_LIFT)) = 0 Then
      Begin
        SetWall(C, T_WALL0 + ((RTex[R] + 3) And 7));
        MFlag[C] := MFlag[C] Or MF_RES;
      End;
    End;
    { lampes au plafond }
    If (MFlag[((RY1[R] + RY2[R]) Div 2) * 64 + (RX1[R] + RX2[R]) Div 2] And MF_SKY) = 0 Then
      MCeil[((RY1[R] + RY2[R]) Div 2) * 64 + (RX1[R] + RX2[R]) Div 2] := T_LAMPC;
  End;
  { ---- zones dangereuses ---- }
  If (LevFlags And LF_HAZ) <> 0 Then
    For R := 0 To NRoom - 1 Do
    Begin
      If (R = StartRoom) Or (R = ExitRoom) Or (RX2[R] - RX1[R] < 3) Or (RY2[R] - RY1[R] < 3) Or (GRnd(100) > 45) Then Continue;
      W := 1 + GRnd(MaxI(1, (RX2[R] - RX1[R]) Div 2)); H := 1 + GRnd(MaxI(1, (RY2[R] - RY1[R]) Div 2));
      X := RX1[R] + 1 + GRnd(MaxI(1, RX2[R] - RX1[R] - W)); Y := RY1[R] + 1 + GRnd(MaxI(1, RY2[R] - RY1[R] - H));
      For B := Y To MinI(Y + H - 1, RY2[R] - 1) Do
        For A := X To MinI(X + W - 1, RX2[R] - 1) Do
        Begin
          C := B * 64 + A;
          If (MFlag[C] And (MF_RES Or MF_LIFT Or MF_BLOCK)) = 0 Then
          Begin
            MFlag[C] := MFlag[C] Or MF_HAZ;
            MFloor[C] := T_HAZ0;
            MLight[C] := MinI(15, MLight[C] + 2);
          End;
        End;
    End;
  For C := 0 To MCells - 1 Do
  Begin
    If (MKind[C] = MK_WALL) And (MTex[C] = NoTex) Then MTex[C] := T_CORR;
    MLBase[C] := MLight[C];
  End;
  GenOk := 1;
End;

{ ---- objets et Smilings selon la difficulte ---- }
Procedure PopulateLevel(L, Diff, Mode : LongInt);
Var R, K, N, C, T, Am, E, Base : LongInt;
Begin
  GenSeed := LevSeed + 77 + Diff * 13;
  E := L Div 9;
  If L >= 27 Then E := 2;
  Am := DiffAmmo[Diff];
  For R := 0 To NRoom - 1 Do
  Begin
    If L >= 27 Then Break;
    N := ((RX2[R] - RX1[R] + 1) * (RY2[R] - RY1[R] + 1)) Div 9;
    N := (N * (100 + (L Mod 9) * 12)) Div 100;
    If R = StartRoom Then N := 0;
    If (RFlag[R] And 4) <> 0 Then N := N Div 2;
    N := (N * DiffEn[Diff] + 50) Div 100;
    If (R <> StartRoom) And (N = 0) And (GRnd(100) < DiffEn[Diff] * 2 Div 3) Then N := 1;
    If N > 5 Then N := 5;
    For K := 1 To N Do
      If NAct < (16 + (L Mod 9) * 4 + E * 5) * DiffEn[Diff] Div 100 Then AddActor(RoomCell(R, False), PickEnemy(L));
    { objets }
    If R = StartRoom Then
    Begin
      If L Mod 9 = 0 Then AddItem(RoomCell(R, False), IT_BALLS);
      Continue;
    End;
    T := GRnd(100);
    If T < 30 Then AddItem(RoomCell(R, False), IT_COOKIE)
    Else If T < 45 Then AddItem(RoomCell(R, False), IT_MILK)
    Else If T < 52 Then AddItem(RoomCell(R, False), IT_CHOCO);
    If GRnd(100) < Am * 55 Div 100 Then AddItem(RoomCell(R, False), IT_BALLS);
    If (GRnd(100) < Am * 30 Div 100) Then
      Case GRnd(5) Of
        0 : AddItem(RoomCell(R, False), IT_SHELLS);
        1 : If L >= 3 Then AddItem(RoomCell(R, False), IT_GRENS) Else AddItem(RoomCell(R, False), IT_BALLS);
        2 : If L >= 9 Then AddItem(RoomCell(R, False), IT_TANK) Else AddItem(RoomCell(R, False), IT_SHELLS);
        3 : AddItem(RoomCell(R, False), IT_BALLBOX);
      Else
        If L >= 15 Then AddItem(RoomCell(R, False), IT_CAPS) Else AddItem(RoomCell(R, False), IT_BALLS);
      End;
    If GRnd(100) < 9 Then AddItem(RoomCell(R, False), IT_COAT);
    If GRnd(100) < 7 Then AddItem(RoomCell(R, False), IT_PIGR + GRnd(4));
    If ((RFlag[R] And 4) <> 0) Then
    Begin
      AddItem(RoomCell(R, False), IT_GIFT);
      Case GRnd(6) Of
        0 : AddItem(RoomCell(R, False), IT_HAT);
        1 : AddItem(RoomCell(R, False), IT_CANE);
        2 : AddItem(RoomCell(R, False), IT_GOGGLE);
        3 : AddItem(RoomCell(R, False), IT_MAP);
        4 : AddItem(RoomCell(R, False), IT_SACK);
      Else
        AddItem(RoomCell(R, False), IT_STAR);
      End;
    End;
  End;
  If L < 27 Then
  Begin
    { armes : au debut de l'episode et dans les niveaux secrets }
    R := RPar[ExitRoom];
    If (R < 0) Or (R = StartRoom) Then R := ExitRoom;
    { une salle proche du depart }
    C := -1;
    For K := 0 To NRoom - 1 Do
      If (RPar[K] = StartRoom) And (C < 0) And ((RFlag[K] And 4) = 0) Then C := K;
    If C < 0 Then C := StartRoom;
    Base := L Mod 9;
    If (E = 0) And (Base = 1) Then AddItem(RoomCell(C, False), IT_W3);
    If (E = 0) And (Base = 2) Then AddItem(RoomCell(C, False), IT_W4);
    If (E = 0) And (Base = 4) Then AddItem(RoomCell(C, False), IT_W5);
    If (E = 0) And (Base = 6) Then AddItem(RoomCell(C, False), IT_W6);
    If (E = 0) And (Base = 8) Then AddItem(RoomCell(C, False), IT_W7);
    If (E = 1) And (Base = 0) Then
    Begin
      AddItem(RoomCell(C, False), IT_W3); AddItem(RoomCell(C, False), IT_W4);
    End;
    If (E = 1) And (Base = 2) Then AddItem(RoomCell(C, False), IT_W5);
    If (E = 1) And (Base = 3) Then AddItem(RoomCell(C, False), IT_W6);
    If (E = 1) And (Base = 6) Then AddItem(RoomCell(C, False), IT_W7);
    If (E = 2) And (Base = 0) Then
    Begin
      AddItem(RoomCell(C, False), IT_W3); AddItem(RoomCell(C, False), IT_W4); AddItem(RoomCell(C, False), IT_W5);
    End;
    If (E = 2) And (Base = 1) Then AddItem(RoomCell(C, False), IT_W6);
    If (E = 2) And (Base = 3) Then AddItem(RoomCell(C, False), IT_W7);
    { munitions de depart de la salle voisine }
    AddItem(RoomCell(C, False), IT_BALLS);
    { sac magique, carte, bottes dans les niveaux dangereux }
    If (LevFlags And LF_HAZ) <> 0 Then AddItem(RoomCell(C, False), IT_BOOTS);
    If (Base = 3) Then AddItem(RoomCell(R, False), IT_SACK);
    If (LevFlags And LF_DARK) <> 0 Then AddItem(RoomCell(C, False), IT_GOGGLE);
    { chefs }
    If (ArenaRoom >= 0) Then
    Begin
      C := ((RY1[ArenaRoom] + RY2[ArenaRoom]) Div 2) * 64 + (RX1[ArenaRoom] + RX2[ArenaRoom]) Div 2 + 2;
      If (MFlag[C] And MF_BLOCK) <> 0 Then C := RoomCell(ArenaRoom, False);
      If E = 0 Then T := AT_ARM Else If E = 1 Then T := AT_MULT Else T := AT_KING;
      MFlag[C] := MFlag[C] And Not MF_RES;
      AddActor(C, T);
      BossRoom := NAct - 1;
      If E = 0 Then
      Begin
        AHp[BossRoom] := 1200; ASize[BossRoom] := 170;
      End
      Else If E = 1 Then
      Begin
        AHp[BossRoom] := 2000; ASize[BossRoom] := 180;
      End;
      AHp[BossRoom] := AHp[BossRoom] * (50 + DiffEn[Diff] Div 2) Div 100;
      AMaxHp[BossRoom] := AHp[BossRoom];
      ABoss[BossRoom] := 1;
      { soins et munitions dans l'arene }
      AddItem(RoomCell(ArenaRoom, False), IT_GIFT); AddItem(RoomCell(ArenaRoom, False), IT_BALLBOX);
      AddItem(RoomCell(ArenaRoom, False), IT_SHELLS); AddItem(RoomCell(ArenaRoom, False), IT_GRENS);
      For K := 1 To 3 + Diff Do AddActor(RoomCell(ArenaRoom, False), PickEnemy(L));
    End;
  End;
  TotalEn := NAct;
  TotalIt := 0;
  For K := 0 To NItem - 1 Do
    If (IKind[K] < IT_KEYR) Or (IKind[K] > IT_KEYY) Then Inc(TotalIt);
  If Mode = 0 Then;
End;

{ ---- parcours en largeur ---- }

{ case traversable pour la faisabilite (avec les cles Keys, interrupteurs
  actives Sw (tableau Reach bit 2), chef vaincu) }
Var
  FeasKeys, FeasBoss : LongInt;
  FeasSwOn : Array[0..MaxDoor - 1] Of Byte;

Function FeasPass(C : LongInt) : Boolean; Register;
Var K, D : LongInt;
Begin
  K := MKind[C];
  If K = MK_EMPTY Then FeasPass := (MFlag[C] And MF_BLOCK) = 0
  Else If K = MK_SECRET Then FeasPass := True
  Else If K = MK_DOOR Then
  Begin
    D := MDoor[C] - 1;
    Case DLock[D] Of
      DL_NONE : FeasPass := True;
      DL_RED, DL_BLUE, DL_YELLOW : FeasPass := (FeasKeys And (1 Shl DLock[D])) <> 0;
      DL_SWITCH, DL_TIMED : FeasPass := FeasSwOn[D] <> 0;
      DL_BOSS : FeasPass := FeasBoss <> 0;
    Else
      FeasPass := False;
    End;
  End
  Else FeasPass := False;
End;

{ parcours depuis le depart ; renvoie le nombre de cases atteintes }
Function FeasBfs : LongInt;
Var H, T, C, X, Y, K, N : LongInt;
Begin
  FillChar(Reach, SizeOf(Reach), 0);
  C := (StartY Shr 10) * 64 + (StartX Shr 10);
  H := 0; T := 0;
  BfsQ[T] := C; Inc(T); Reach[C] := 1;
  While H < T Do
  Begin
    C := BfsQ[H]; Inc(H);
    X := C And 63; Y := C Shr 6;
    For K := 0 To 4 Do
    Begin
      Case K Of
        0 : N := CellOf(X - 1, Y);
        1 : N := CellOf(X + 1, Y);
        2 : N := CellOf(X, Y - 1);
        3 : N := CellOf(X, Y + 1);
      Else
        N := MLift[C];
      End;
      If (N >= 0) And (Reach[N] = 0) And FeasPass(N) Then
      Begin
        Reach[N] := 1;
        BfsQ[T] := N; Inc(T);
      End;
    End;
  End;
  FeasBfs := T;
End;

Function NearReach(C : LongInt) : Boolean; Register;
Var X, Y : LongInt;
Begin
  X := C And 63; Y := C Shr 6;
  NearReach := (Reach[CellOf(X - 1, Y)] <> 0) Or (Reach[CellOf(X + 1, Y)] <> 0) Or (Reach[CellOf(X, Y - 1)] <> 0) Or
    (Reach[CellOf(X, Y + 1)] <> 0);
End;

{ faisabilite : 0 = sortie (ou machine) atteignable ; bits d'erreur sinon
  (1 sortie, 2 secret, 4 sortie secrete) }
Function Feasible : LongInt;
Var Changed : Boolean;
    K, C, R, Res, Kd : LongInt;
Begin
  FeasKeys := 0; FeasBoss := 0;
  FillChar(FeasSwOn, SizeOf(FeasSwOn), 0);
  Repeat
    Changed := False;
    R := FeasBfs;
    For K := 0 To NItem - 1 Do
      If (IKind[K] >= IT_KEYR) And (IKind[K] <= IT_KEYY) Then
      Begin
        C := (IY[K] Shr 10) * 64 + (IX[K] Shr 10);
        Kd := IKind[K] - IT_KEYR + 1;
        If (Reach[C] <> 0) And ((FeasKeys And (1 Shl Kd)) = 0) Then
        Begin
          FeasKeys := FeasKeys Or (1 Shl Kd);
          Changed := True;
        End;
      End;
    For C := 0 To MCells - 1 Do
      If (MKind[C] = MK_SWITCH) And (MDoor[C] > 0) And NearReach(C) And (FeasSwOn[MDoor[C] - 1] = 0) Then
      Begin
        FeasSwOn[MDoor[C] - 1] := 1;
        Changed := True;
      End;
    If (FeasBoss = 0) And (BossRoom >= 0) Then
      If Reach[(AcY[BossRoom] Shr 10) * 64 + (AcX[BossRoom] Shr 10)] <> 0 Then
      Begin
        FeasBoss := 1;
        Changed := True;
      End;
  Until Not Changed;
  Res := 1;
  For C := 0 To MCells - 1 Do
    If ((MKind[C] = MK_EXIT) Or (MKind[C] = MK_MACHINE)) And NearReach(C) Then Res := 0;
  If LevIdx >= 27 Then Res := 0;
  { secrets }
  For K := 1 To NSecret Do
  Begin
    Kd := 0;
    For C := 0 To MCells - 1 Do
      If (MSecId[C] = K) And (Reach[C] <> 0) Then Kd := 1;
    If Kd = 0 Then Res := Res Or 2;
  End;
  If (LevFlags And LF_SEXIT) <> 0 Then
  Begin
    Kd := 0;
    For C := 0 To MCells - 1 Do
      If (MKind[C] = MK_SEXIT) And NearReach(C) Then Kd := 1;
    If Kd = 0 Then Res := Res Or 4;
  End;
  If R = 0 Then;
  Feasible := Res;
End;
{ ==================================================================== }
{ La partie : joueur, armes, billes de peinture, objets, peinture        }
{ ==================================================================== }

Const
  MaxProj = 96;
  MaxPart = 160;
  MaxSpl = 1500;
  PK_BALL = 0; PK_GREN = 1; PK_LIQ = 2; PK_APO = 3; PK_SPIT = 4; PK_DROP = 5; PK_KING = 6;
  PR = 250;                                    { rayon du joueur }
  EX_NONE = 0; EX_NORMAL = 1; EX_SECRET = 2; EX_VICTORY = 3; EX_TIMEOUT = 4;
  LvSnapN = 24;

Var
  { partie }
  GameOn, Screen, GMode, GDiff, GEp, GLev, CurLev, PrevLev : LongInt;
  { joueur }
  PX, PY, PA16, PA, PVx, PVy : LongInt;
  PHp, PArm, PArmT, AmMul, CurW, WantW, WCool, WReloadT, WSwitchT, WFireT, WFireF : LongInt;
  Am : Array[1..NAmmo] Of LongInt;
  PWeap, WClip : Array[1..NWeap] Of LongInt;
  PKeys, PInvT, PInvisT, PSpeedT, PNightT, PBootsT, PMapOn, PSlowT, PCol : LongInt;
  PColN : Array[0..4] Of LongInt;
  PDead, PDeadT, PHurtT, PPickT, PHurtLook, PLookT, PGrinT, PBob, PMoving, HazT : LongInt;
  GodMode : LongInt;
  { statistiques }
  Kills, Items, Secrets, LevTicks, Score, LevScore, ScoreAtStart, ParTime, TimeLimit : LongInt;
  { ascenseur }
  LiftT, LiftDest : LongInt;
  { fin du niveau }
  ExitKind, BossDown, MachineOff : LongInt;
  { messages }
  MsgS : String[80];
  MsgT, MsgC : LongInt;
  { bruit des tirs }
  NoiseT, NoiseC : LongInt;
  { survie }
  Wave, WaveT : LongInt;
  { billes }
  NProj : LongInt;
  BX, BY, BZ, BVx, BVy, BVz, BKind, BOwn, BDmg, BLife, BHue, BCol, BSrc : Array[0..MaxProj - 1] Of LongInt;
  { gouttes (affichage seulement) }
  QX, QY, QZ, QVx, QVy, QVz, QLife, QHue : Array[0..MaxPart - 1] Of LongInt;
  { peinture : journal des taches (pour les sauvegardes) }
  SplN, PoolNext : LongInt;
  SplFace, SplU, SplV, SplHue, SplR, SplSeed : Array[0..MaxSpl - 1] Of LongInt;
  PoolOwner : Array[0..NPool - 1] Of LongInt;
  AMask : Array[0..MaxAct * 1024 - 1] Of Byte;
  { etat du joueur au debut du niveau (pour recommencer) }
  LvSnap : Array[0..LvSnapN - 1] Of LongInt;
  { commandes de ce pas }
  CFwd, CSide, CTurn, CFire, CUse, CRun, CReload, CWeap, CNextW, CColor, CMap : LongInt;
  CUsePrev, CFirePrev, CMapPrev, CColorPrev, CReloadPrev : LongInt;
  MapView, Paused : LongInt;

Procedure Msg(S : String);
Begin
  MsgS := S; MsgT := 110; MsgC := C_WHITE;
End;

Procedure MsgCol(S : String; C : LongInt);
Begin
  MsgS := S; MsgT := 110; MsgC := C;
End;

Procedure AddScore(N : LongInt);
Begin
  Score := Score + N; LevScore := LevScore + N;
End;

Function AmmoMax(K : LongInt) : LongInt; Register;
Begin
  AmmoMax := AmMax[K] * AmMul;
End;

{ ---- peinture sur les murs, les sols et les Smilings ---- }

{ reserve une texture peinte pour la face Fc (mur : case * 4 + cote ;
  sol : 16384 + case) ; renvoie son numero de texture ou -1 }
Function PoolFor(Fc : LongInt) : LongInt;
Var S, O, Base, C : LongInt;
Begin
  PoolFor := -1;
  If Fc < 16384 Then
  Begin
    If MPaint[Fc] <> 0 Then
    Begin
      PoolFor := NTex + MPaint[Fc] - 1;
      Exit;
    End;
    C := Fc Shr 2;
    If MKind[C] <> MK_WALL Then Exit;
    Base := MTex[C];
  End
  Else
  Begin
    C := Fc - 16384;
    If (C < 0) Or (C >= MCells) Then Exit;
    If MFPaint[C] <> 0 Then
    Begin
      PoolFor := NTex + MFPaint[C] - 1;
      Exit;
    End;
    If (MFlag[C] And (MF_HAZ Or MF_LIFT)) <> 0 Then Exit;
    Base := MFloor[C];
  End;
  S := PoolNext;
  PoolNext := (PoolNext + 1) Mod NPool;
  O := PoolOwner[S];
  If O >= 0 Then
  Begin
    If O < 16384 Then MPaint[O] := 0 Else MFPaint[O - 16384] := 0;
  End;
  PoolOwner[S] := Fc;
  Move(TexAll[Base * 4096], TexAll[(NTex + S) * 4096], 4096);
  If Fc < 16384 Then MPaint[Fc] := S + 1 Else MFPaint[Fc - 16384] := S + 1;
  PoolFor := NTex + S;
End;

{ tache de peinture (rayon R texels) dans la texture T (par colonnes) }
Procedure SplatTex(T, U, V, Hue, R, Sd : LongInt);
Var X, Y, D, K, A, L, Px, Py, B, J : LongInt;
Begin
  B := T * 4096;
  For Y := -R To R Do
    For X := -R To R Do
    Begin
      D := X * X + Y * Y;
      If D <= R * R * (180 + Hash(X, Y, Sd) Mod 76) Div 256 Then
      Begin
        Px := U + X; Py := V + Y;
        If (Px >= 0) And (Px < 64) And (Py >= 0) And (Py < 64) Then
          TexAll[B + Px * 64 + Py] := CHue(Hue, 10 + Hash(X, Y, Sd + 1) Mod 3);
      End;
    End;
  { eclats et coulures }
  For K := 0 To 5 Do
  Begin
    A := Hash(K, Sd, 3) * 16;
    L := R + 1 + Hash(K, Sd, 4) Mod (R + 2);
    For J := R Div 2 To L Do
    Begin
      Px := U + CosA(A) * J Div 16384; Py := V + SinA(A) * J Div 16384;
      If (Px >= 0) And (Px < 64) And (Py >= 0) And (Py < 64) Then TexAll[B + Px * 64 + Py] := CHue(Hue, 11);
    End;
  End;
  { coulure vers le bas }
  If Hash(Sd, 7, 7) < 140 Then
  Begin
    Px := U + Hash(Sd, 8, 8) Mod 5 - 2;
    For J := 0 To 4 + Hash(Sd, 9, 9) Mod 8 Do
      If (Px >= 0) And (Px < 64) And (V + R + J < 64) And (V + R + J >= 0) Then TexAll[B + Px * 64 + V + R + J] := CHue(Hue, 9);
  End;
  { reflet }
  Px := U - R Div 3; Py := V - R Div 3;
  If (Px >= 0) And (Px < 64) And (Py >= 0) And (Py < 64) Then TexAll[B + Px * 64 + Py] := CHue(Hue, 15);
End;

Procedure LogSplat(Fc, U, V, Hue, R, Sd : LongInt);
Begin
  { journal plein : les plus vieilles taches (deja recouvertes, le plus
    souvent) sont oubliees }
  If SplN >= MaxSpl Then
  Begin
    Move(SplFace[300], SplFace[0], (MaxSpl - 300) * 4); Move(SplU[300], SplU[0], (MaxSpl - 300) * 4);
    Move(SplV[300], SplV[0], (MaxSpl - 300) * 4); Move(SplHue[300], SplHue[0], (MaxSpl - 300) * 4);
    Move(SplR[300], SplR[0], (MaxSpl - 300) * 4); Move(SplSeed[300], SplSeed[0], (MaxSpl - 300) * 4);
    SplN := MaxSpl - 300;
  End;
  SplFace[SplN] := Fc; SplU[SplN] := U; SplV[SplN] := V; SplHue[SplN] := Hue; SplR[SplN] := R; SplSeed[SplN] := Sd;
  Inc(SplN);
End;

Procedure PaintFace(Fc, U, V, Hue, R : LongInt);
Var T, Sd : LongInt;
Begin
  T := PoolFor(Fc);
  If T < 0 Then Exit;
  Sd := (Fc * 31 + U * 7 + V * 13 + SplN) And $FFFF;
  SplatTex(T, Clamp(U, 0, 63), Clamp(V, 0, 63), Hue, R, Sd);
  LogSplat(Fc, U, V, Hue, R, Sd);
End;

{ refait toute la peinture d'apres le journal (apres un chargement) }
Procedure ReplaySplats;
Var K, N, T : LongInt;
Begin
  N := SplN;
  FillChar(MPaint, SizeOf(MPaint), 0);
  FillChar(MFPaint, SizeOf(MFPaint), 0);
  For K := 0 To NPool - 1 Do PoolOwner[K] := -1;
  PoolNext := 0;
  For K := 0 To N - 1 Do
  Begin
    T := PoolFor(SplFace[K]);
    If T >= 0 Then SplatTex(T, Clamp(SplU[K], 0, 63), Clamp(SplV[K], 0, 63), SplHue[K], SplR[K], SplSeed[K]);
  End;
End;

{ peinture sur un Smiling : masque de 32 x 32 }
Procedure PaintActor(A, U, V, Hue, R : LongInt);
Var X, Y, B, Sd : LongInt;
Begin
  B := A * 1024;
  Sd := A * 7 + U * 3 + V;
  For Y := -R To R Do
    For X := -R To R Do
      If (X * X + Y * Y <= R * R * (170 + Hash(X, Y, Sd) Mod 86) Div 256) And (U + X >= 0) And (U + X < 32) And (V + Y >= 0) And (V + Y < 32) Then
        AMask[B + (V + Y) * 32 + U + X] := CHue(Hue, 10 + Hash(X, Y, Sd + 1) Mod 3);
End;

{ couleur d'une bille : selon la couleur choisie ou au hasard (multicolore) }
Function ShotHue(Col : LongInt) : LongInt; Register;
Begin
  If Col = PC_MULTI Then ShotHue := MultiHue[Rnd(7)] Else ShotHue := PCHue[Col];
End;

{ gouttes de peinture (affichage) }
Procedure Spray(X, Y, Z, Hue, N, Sp : LongInt);
Var K, I, A : LongInt;
Begin
  For K := 1 To N Do
  Begin
    I := -1;
    For A := 0 To MaxPart - 1 Do
      If (I < 0) And (QLife[A] <= 0) Then I := A;
    If I < 0 Then I := FxRnd(MaxPart);
    A := FxRnd(4096);
    QX[I] := X; QY[I] := Y; QZ[I] := Z;
    QVx[I] := CosA(A) * (Sp Div 2 + FxRnd(Sp)) Div 16384; QVy[I] := SinA(A) * (Sp Div 2 + FxRnd(Sp)) Div 16384;
    QVz[I] := 20 + FxRnd(50);
    QLife[I] := 12 + FxRnd(14);
    If Hue < 0 Then QHue[I] := MultiHue[FxRnd(7)] Else QHue[I] := Hue;
  End;
End;

{ ---- Smilings : degats ---- }

Procedure OpenBossDoors;
Var D : LongInt;
Begin
  For D := 0 To NDoor - 1 Do
    If DLock[D] = DL_BOSS Then
    Begin
      DState[D] := 1; DTimer[D] := 0;
    End;
End;

Procedure KillActor(A : LongInt);
Var Sc : LongInt;
Begin
  AState[A] := S_DEAD; ATimer[A] := 0; ADeadT[A] := 0;
  If ACount[A] <> 0 Then
  Begin
    Inc(Kills);
    ACount[A] := 0;
  End;
  Sc := ATScore[AcT[A]];
  If ABoss[A] <> 0 Then Sc := Sc * 4;
  AddScore(Sc);
  PlaySnd(SN_CRY);
  Spray(AcX[A], AcY[A], 400, -1, 10, 60);
  If ABoss[A] <> 0 Then
  Begin
    BossDown := 1;
    OpenBossDoors;
    If AcT[A] = AT_KING Then MsgCol('Le Roi des Smilings pleure : arr'#136'tez la machine '#133' sourires !', CHue(H_YEL, 14))
    Else MsgCol('Le chef est neutralis'#130' : la porte du gardien s''ouvre !', CHue(H_YEL, 14));
    PadRumble(200, 200, 20, 1);
  End;
  If (GMode = GM_CLEAN) And (Kills >= TotalEn) And (TotalEn > 0) Then MsgCol('Tous les Smilings sont neutralis'#130's : la sortie est libre !', CHue(H_GRN, 14));
End;

Procedure HurtActor(A, Dmg, Col, U, V, Hue : LongInt);
Begin
  If (A < 0) Or (AState[A] = S_DEAD) Then Exit;
  If Col = PC_RED Then Dmg := Dmg * 3 Div 2;
  If AcT[A] = AT_ARM Then Dmg := (Dmg + 1) Div 2;
  If Dmg < 1 Then Dmg := 1;
  AHp[A] := AHp[A] - Dmg;
  PaintActor(A, Clamp(U, 0, 31), Clamp(V, 0, 31), Hue, 3 + MinI(3, Dmg Div 20));
  Case Col Of
    PC_BLUE : ASlow[A] := 90;
    PC_YEL : ADizzy[A] := 60;
    PC_GRN : AGlue[A] := 45;
  End;
  AWake[A] := 1;
  If AHp[A] <= 0 Then
  Begin
    KillActor(A);
    Exit;
  End;
  If AState[A] = S_IDLE Then
  Begin
    AState[A] := S_CHASE;
    PlaySnd(SN_ALERT);
  End;
  If Rnd(100) < ATPain[AcT[A]] Then
  Begin
    AState[A] := S_PAIN; ATimer[A] := 6 + Rnd(4);
    PlaySnd(SN_OUCH);
  End;
End;

{ ---- joueur : degats ---- }

Procedure HurtPlayer(Dmg, SrcX, SrcY : LongInt);
Var Ab, D : LongInt;
Begin
  If (PDead <> 0) Or (Dmg <= 0) Then Exit;
  Dmg := Dmg * DiffDmg[GDiff] Div 100;
  If Dmg < 1 Then Dmg := 1;
  If (PInvT > 0) Or (GodMode <> 0) Then
  Begin
    PHurtT := MaxI(PHurtT, 2);
    Exit;
  End;
  If PArm > 0 Then
  Begin
    If PArmT = 2 Then Ab := Dmg Div 2 Else Ab := Dmg Div 3;
    If Ab > PArm Then Ab := PArm;
    PArm := PArm - Ab;
    Dmg := Dmg - Ab;
    If PArm = 0 Then PArmT := 0;
  End;
  PHp := PHp - Dmg;
  PHurtT := MinI(30, PHurtT + 6 + Dmg Div 2);
  { le visage regarde d'ou vient le coup }
  D := ADiff(AngOf(SrcX - PX, SrcY - PY), PA);
  If D < -300 Then PHurtLook := 1 Else If D > 300 Then PHurtLook := 2 Else PHurtLook := 3;
  PLookT := 20;
  PlaySnd(SN_HURT);
  PadRumble(90 + MinI(160, Dmg * 6), 60 + MinI(160, Dmg * 4), 6, 0);
  If PHp <= 0 Then
  Begin
    PHp := 0;
    PDead := 1; PDeadT := 0;
    PlaySnd(SN_DIE);
    PadRumble(255, 255, 25, 1);
  End;
End;

{ ---- objets ---- }

Function GiveAmmo(K, N : LongInt) : Boolean;
Begin
  GiveAmmo := False;
  If Am[K] >= AmmoMax(K) Then Exit;
  N := MaxI(1, N * DiffAmmo[GDiff] Div 100);
  Am[K] := MinI(AmmoMax(K), Am[K] + N);
  GiveAmmo := True;
End;

Function GiveHealth(N, Cap : LongInt) : Boolean;
Begin
  GiveHealth := False;
  If PHp >= Cap Then Exit;
  PHp := MinI(Cap, PHp + N);
  GiveHealth := True;
End;

{ ramasse l'objet I ; renvoie Vrai s'il a servi }
Function TakeItem(I : LongInt) : Boolean;
Var K, W : LongInt;
    Ok : Boolean;
Begin
  K := IKind[I];
  Ok := True;
  Case K Of
    IT_COOKIE : Ok := GiveHealth(10, 100);
    IT_MILK : Ok := GiveHealth(25, 100);
    IT_CHOCO : Ok := GiveHealth(50, 100);
    IT_GIFT : Ok := GiveHealth(100, 200);
    IT_COAT : If PArm < 100 Then
              Begin
                PArm := 100; PArmT := 1;
              End
              Else Ok := False;
    IT_MCOAT : If PArm < 200 Then
               Begin
                 PArm := 200; PArmT := 2;
               End
               Else Ok := False;
    IT_BALLS : Ok := GiveAmmo(1, 20);
    IT_BALLBOX : Ok := GiveAmmo(1, 100);
    IT_TANK : Ok := GiveAmmo(4, 50);
    IT_SHELLS : Ok := GiveAmmo(2, 8);
    IT_GRENS : Ok := GiveAmmo(3, 4);
    IT_CAPS : Ok := GiveAmmo(5, 2);
    IT_SACK :
      Begin
        AmMul := 2;
        For W := 1 To NAmmo Do Am[W] := MinI(AmmoMax(W), Am[W] + AmMax[W] Div 5);
      End;
    IT_STAR : PInvT := 1000;
    IT_HAT : PInvisT := 2000;
    IT_CANE : PSpeedT := 1000;
    IT_GOGGLE : PNightT := 2000;
    IT_BOOTS : PBootsT := 2000;
    IT_MAP : PMapOn := 1;
    IT_PIGR, IT_PIGB, IT_PIGY, IT_PIGG :
      Begin
        W := K - IT_PIGR + 1;
        PColN[W] := PColN[W] + 40;
        PCol := W;
      End;
    IT_KEYR, IT_KEYB, IT_KEYY :
      Begin
        PKeys := PKeys Or (1 Shl (K - IT_KEYR + 1));
        AddScore(250);
      End;
    IT_W3, IT_W4, IT_W5, IT_W6, IT_W7 :
      Begin
        W := K - IT_W3 + 3;
        If PWeap[W] = 0 Then
        Begin
          PWeap[W] := 1;
          WantW := W;
          WClip[W] := WMag[W];
        End;
        Dummy := Ord(GiveAmmo(WAmmo[W], AmMax[WAmmo[W]] Div 4));
      End;
  End;
  If Ok Then
  Begin
    If (K >= IT_KEYR) And (K <= IT_KEYY) Then PlaySnd(SN_KEY)
    Else If (K >= IT_W3) Then PlaySnd(SN_WEAPON)
    Else If (K = IT_STAR) Or (K = IT_HAT) Or (K = IT_CANE) Or (K = IT_GOGGLE) Or (K = IT_BOOTS) Or (K = IT_SACK) Or (K = IT_MCOAT) Then PlaySnd(SN_POWER)
    Else PlaySnd(SN_PICK);
    MsgCol(ItName[K], CHue(H_YEL, 14));
    PPickT := 6;
    If (K >= IT_W3) Or (K = IT_STAR) Or (K = IT_GIFT) Then PGrinT := 40;
  End;
  TakeItem := Ok;
End;

{ ---- mouvement et collisions ---- }

Function Blocked(X, Y, R : LongInt) : Boolean; Register;
Begin
  Blocked := SolidXY(X - R, Y - R) Or SolidXY(X + R, Y - R) Or SolidXY(X - R, Y + R) Or SolidXY(X + R, Y + R);
End;

{ Smiling vivant trop proche (collision du joueur) }
Function ActorAt(X, Y, R, Skip : LongInt) : LongInt;
Var K, D : LongInt;
Begin
  ActorAt := -1;
  For K := 0 To NAct - 1 Do
    If (K <> Skip) And (AState[K] <> S_DEAD) Then
    Begin
      D := R + ATRad[AcT[K]] * ASize[K] Div 100 - 60;
      If (AbsI(AcX[K] - X) < D) And (AbsI(AcY[K] - Y) < D) Then
      Begin
        ActorAt := K;
        Exit;
      End;
    End;
End;

{ deplacement avec glissement le long des murs ; renvoie Vrai si bloque }
Function MoveSlide(Var X, Y : LongInt; Dx, Dy, R, Self : LongInt) : Boolean;
Var B : Boolean;
Begin
  B := False;
  If Dx <> 0 Then
  Begin
    If Not Blocked(X + Dx, Y, R) And ((Self < -1) Or (ActorAt(X + Dx, Y, R, Self) < 0) Or (ActorAt(X, Y, R, Self) >= 0)) Then X := X + Dx
    Else B := True;
  End;
  If Dy <> 0 Then
  Begin
    If Not Blocked(X, Y + Dy, R) And ((Self < -1) Or (ActorAt(X, Y + Dy, R, Self) < 0) Or (ActorAt(X, Y, R, Self) >= 0)) Then Y := Y + Dy
    Else B := True;
  End;
  MoveSlide := B;
End;

{ ---- portes, interrupteurs, murs secrets ---- }

Function DoorFree(D : LongInt) : Boolean; Register;
Var C, K : LongInt;
Begin
  C := DCell[D];
  DoorFree := True;
  If ((PY Shr 10) * 64 + (PX Shr 10) = C) Then DoorFree := False;
  If (((PY - PR) Shr 10) * 64 + ((PX - PR) Shr 10) = C) Or (((PY + PR) Shr 10) * 64 + ((PX + PR) Shr 10) = C) Then DoorFree := False;
  For K := 0 To NAct - 1 Do
    If (AState[K] <> S_DEAD) And ((AcY[K] Shr 10) * 64 + (AcX[K] Shr 10) = C) Then DoorFree := False;
End;

Procedure OpenDoor(D : LongInt);
Begin
  If (DState[D] = 0) Or (DState[D] = 3) Then
  Begin
    DState[D] := 1;
    PlaySnd(SN_DOOR);
  End;
  If DLock[D] = DL_TIMED Then DTimer[D] := 400 Else DTimer[D] := 0;
End;

{ le joueur essaie d'ouvrir la porte D ; Quiet : sans message (en marchant) }
Procedure PlayerDoor(D : LongInt; Quiet : Boolean);
Var K : LongInt;
Begin
  If DState[D] = 2 Then
  Begin
    DTimer[D] := 0;
    Exit;
  End;
  K := DLock[D];
  Case K Of
    DL_NONE : OpenDoor(D);
    DL_RED, DL_BLUE, DL_YELLOW :
      If (PKeys And (1 Shl K)) <> 0 Then OpenDoor(D)
      Else If Not Quiet Then
      Begin
        Case K Of
          DL_RED : MsgCol('Il faut la cl'#130' rouge.', CHue(H_RED, 13));
          DL_BLUE : MsgCol('Il faut la cl'#130' bleue.', CHue(H_BLUE, 14));
        Else
          MsgCol('Il faut la cl'#130' jaune.', CHue(H_YEL, 14));
        End;
        PlaySnd(SN_DENY);
      End;
    DL_SWITCH, DL_TIMED :
      If Not Quiet Then
      Begin
        Msg('Cette porte s''ouvre par un interrupteur.');
        PlaySnd(SN_DENY);
      End;
    DL_BOSS :
      If BossDown <> 0 Then OpenDoor(D)
      Else If Not Quiet Then
      Begin
        Msg('La porte du gardien : neutralisez d''abord le chef !');
        PlaySnd(SN_DENY);
      End;
  End;
End;

Procedure UpdateDoors;
Var D : LongInt;
Begin
  For D := 0 To NDoor - 1 Do
  Begin
    Case DState[D] Of
      1 : Begin
            DOpen[D] := DOpen[D] + 64;
            If DOpen[D] >= 1024 Then
            Begin
              DOpen[D] := 1024; DState[D] := 2; DTimer[D] := 0;
            End;
          End;
      2 : Begin
            Inc(DTimer[D]);
            If ((DLock[D] = DL_NONE) Or ((DLock[D] >= DL_RED) And (DLock[D] <= DL_YELLOW))) And (DTimer[D] > 150) And DoorFree(D) Then
            Begin
              DState[D] := 3;
              PlaySnd(SN_DOOR);
            End;
            If (DLock[D] = DL_TIMED) And (DTimer[D] > 400) And DoorFree(D) Then
            Begin
              DState[D] := 3;
              PlaySnd(SN_DOOR);
            End;
          End;
      3 : Begin
            If Not DoorFree(D) Then DState[D] := 1
            Else
            Begin
              DOpen[D] := DOpen[D] - 64;
              If DOpen[D] <= 0 Then
              Begin
                DOpen[D] := 0; DState[D] := 0;
              End;
            End;
          End;
    End;
  End;
End;

{ remettre l'interrupteur d'une porte temporisee refermee }
Procedure UpdateSwitches;
Var C, D : LongInt;
Begin
  If (LevTicks And 15) <> 0 Then Exit;
  For C := 0 To MCells - 1 Do
    If (MKind[C] = MK_SWITCH) And (MTex[C] = T_SWON) And (MDoor[C] > 0) Then
    Begin
      D := MDoor[C] - 1;
      If (DLock[D] = DL_TIMED) And (DState[D] = 0) Then MTex[C] := T_SWOFF;
    End;
End;

Procedure UpdateSecrets;
Var S, C : LongInt;
Begin
  For S := 0 To NSecW - 1 Do
    If SwState[S] = 1 Then
    Begin
      SwOfs[S] := SwOfs[S] + 32;
      If SwOfs[S] >= 1024 Then
      Begin
        SwOfs[S] := 1024; SwState[S] := 2;
        C := SwCell[S];
        MKind[C] := MK_EMPTY;
        MDoor[C] := 0;
      End;
    End;
End;

{ case visee devant le joueur (a portee de main) ; renvoie -1 si rien }
Function FacingCell(Var Fc : LongInt) : LongInt;
Var K, X, Y, C : LongInt;
Begin
  FacingCell := -1; Fc := -1;
  For K := 1 To 12 Do
  Begin
    X := PX + CosA(PA) * K * 128 Div 16384; Y := PY + SinA(PA) * K * 128 Div 16384;
    C := (Y Shr 10) * 64 + (X Shr 10);
    If (MKind[C] <> MK_EMPTY) Then
    Begin
      FacingCell := C;
      Exit;
    End;
  End;
End;

Procedure LevelEnd(K : LongInt);
Begin
  If ExitKind <> EX_NONE Then Exit;
  ExitKind := K;
  PlaySnd(SN_EXIT);
  PadRumble(120, 120, 10, 1);
End;

{ E / Espace / bouton B : ouvrir, actionner }
Procedure UseAction;
Var C, Fc, D, K, S : LongInt;
Begin
  { ascenseur sous les pieds }
  C := (PY Shr 10) * 64 + (PX Shr 10);
  If ((MFlag[C] And MF_LIFT) <> 0) And (MLift[C] >= 0) And (LiftT = 0) Then
  Begin
    LiftT := 1; LiftDest := MLift[C];
    PlaySnd(SN_LIFT);
    Exit;
  End;
  C := FacingCell(Fc);
  If C < 0 Then Exit;
  Case MKind[C] Of
    MK_DOOR : PlayerDoor(MDoor[C] - 1, False);
    MK_SWITCH :
      Begin
        If MTex[C] = T_SWOFF Then
        Begin
          MTex[C] := T_SWON;
          PlaySnd(SN_SWITCH);
          If MDoor[C] > 0 Then
          Begin
            D := MDoor[C] - 1;
            OpenDoor(D);
            If DLock[D] = DL_TIMED Then Msg('Une porte s''ouvre pour quelques secondes... vite !')
            Else Msg('Un interrupteur : une porte s''ouvre quelque part.');
          End;
        End;
      End;
    MK_EXIT :
      Begin
        If (GMode = GM_CLEAN) And (Kills < TotalEn) Then
        Begin
          MsgCol('Nettoyage int'#130'gral : il reste ' + IStr(TotalEn - Kills) + ' Smilings !', CHue(H_ORA, 14));
          PlaySnd(SN_DENY);
        End
        Else
        Begin
          MTex[C] := T_SWON;
          LevelEnd(EX_NORMAL);
        End;
      End;
    MK_SEXIT : LevelEnd(EX_SECRET);
    MK_MACHINE :
      Begin
        If (BossRoom >= 0) And (AState[BossRoom] <> S_DEAD) Then
        Begin
          MsgCol('Le Roi des Smilings prot'#138'ge la machine !', CHue(H_ORA, 14));
          PlaySnd(SN_LAUGH);
        End
        Else
        Begin
          For K := 0 To MCells - 1 Do
            If MKind[K] = MK_MACHINE Then MTex[K] := T_MACHOFF;
          MachineOff := 1;
          LevelEnd(EX_VICTORY);
        End;
      End;
    MK_SECRET :
      Begin
        S := MDoor[C] - 1;
        If (S >= 0) And (SwState[S] = 0) Then
        Begin
          SwState[S] := 1;
          PlaySnd(SN_DOOR);
        End;
      End;
    MK_WALL : PlaySnd(SN_BOING);
  End;
End;

{ ---- armes ---- }

Function HasAmmoFor(W : LongInt) : Boolean; Register;
Begin
  If W = 1 Then HasAmmoFor := True
  Else If WMag[W] > 0 Then HasAmmoFor := (WClip[W] > 0) Or (Am[WAmmo[W]] > 0)
  Else HasAmmoFor := Am[WAmmo[W]] > 0;
End;

Procedure SelectWeapon(W : LongInt);
Begin
  If (W < 1) Or (W > NWeap) Or (PWeap[W] = 0) Or (W = CurW) Then Exit;
  WantW := W;
End;

Procedure CycleWeapon(Dir : LongInt);
Var W, K : LongInt;
Begin
  W := CurW;
  If WantW <> 0 Then W := WantW;
  For K := 1 To NWeap Do
  Begin
    W := W + Dir;
    If W > NWeap Then W := 1;
    If W < 1 Then W := NWeap;
    If (PWeap[W] <> 0) And HasAmmoFor(W) Then
    Begin
      SelectWeapon(W);
      Exit;
    End;
  End;
End;

Procedure StartReload;
Var W : LongInt;
Begin
  W := CurW;
  If (WMag[W] = 0) Or (WReloadT > 0) Or (WClip[W] >= WMag[W]) Or (Am[WAmmo[W]] = 0) Then Exit;
  WReloadT := WReload[W];
  PlaySnd(SN_RELOAD);
End;

Procedure FinishReload;
Var W, N : LongInt;
Begin
  W := CurW;
  N := MinI(WMag[W] - WClip[W], Am[WAmmo[W]]);
  WClip[W] := WClip[W] + N;
  Am[WAmmo[W]] := Am[WAmmo[W]] - N;
End;

Function NewProj(X, Y, Z, A, Sp, Kind, Own, Dmg, Hue, Col, Src : LongInt) : LongInt;
Var I, K : LongInt;
Begin
  I := -1;
  For K := 0 To MaxProj - 1 Do
    If (I < 0) And (BLife[K] <= 0) Then I := K;
  NewProj := I;
  If I < 0 Then Exit;
  If I >= NProj Then NProj := I + 1;
  BX[I] := X; BY[I] := Y; BZ[I] := Z;
  BVx[I] := CosA(A) * Sp Div 16384; BVy[I] := SinA(A) * Sp Div 16384; BVz[I] := 0;
  BKind[I] := Kind; BOwn[I] := Own; BDmg[I] := Dmg; BHue[I] := Hue; BCol[I] := Col; BSrc[I] := Src;
  BLife[I] := 90;
  If Kind = PK_LIQ Then BLife[I] := 13;
End;

{ coup de pinceau : le Smiling le plus proche devant, sinon le mur }
Procedure BrushHit;
Var K, Best, Bd, D, A, Fc, C, Hu : LongInt;
Begin
  Best := -1; Bd := 1500;
  Hu := ShotHue(PCol);
  For K := 0 To NAct - 1 Do
    If AState[K] <> S_DEAD Then
    Begin
      D := DistI(AcX[K] - PX, AcY[K] - PY);
      A := AbsI(ADiff(AngOf(AcX[K] - PX, AcY[K] - PY), PA));
      If (D < Bd) And (A < 400) Then
      Begin
        Bd := D; Best := K;
      End;
    End;
  If Best >= 0 Then
  Begin
    HurtActor(Best, WDmg[1], PCol, 8 + Rnd(16), 10 + Rnd(12), Hu);
    Spray(AcX[Best], AcY[Best], 400, Hu, 5, 40);
    PlaySnd(SN_SPLASH);
  End
  Else
  Begin
    C := FacingCell(Fc);
    If (C >= 0) And (MKind[C] = MK_WALL) Then
    Begin
      { face visee }
      If AbsI(CosA(PA)) > AbsI(SinA(PA)) Then
      Begin
        If CosA(PA) > 0 Then Fc := C * 4 Else Fc := C * 4 + 1;
      End
      Else If SinA(PA) > 0 Then Fc := C * 4 + 2 Else Fc := C * 4 + 3;
      PaintFace(Fc, 20 + Rnd(24), 18 + Rnd(20), Hu, 6);
      PlaySnd(SN_SPLASH);
    End;
  End;
End;

Procedure FireWeapon;
Var W, K, Hu, A, Ox, Oy : LongInt;
Begin
  W := CurW;
  If (WCool > 0) Or (WReloadT > 0) Or (WSwitchT > 0) Then Exit;
  { munitions }
  If W > 1 Then
  Begin
    If WMag[W] > 0 Then
    Begin
      If WClip[W] <= 0 Then
      Begin
        If Am[WAmmo[W]] > 0 Then StartReload
        Else
        Begin
          PlaySnd(SN_EMPTY);
          WCool := 10;
          CycleWeapon(-1);
        End;
        Exit;
      End;
      Dec(WClip[W]);
    End
    Else
    Begin
      If Am[WAmmo[W]] <= 0 Then
      Begin
        PlaySnd(SN_EMPTY);
        WCool := 10;
        CycleWeapon(-1);
        Exit;
      End;
      Dec(Am[WAmmo[W]]);
    End;
  End;
  { couleur choisie : une charge par tir }
  If (PCol <> PC_MULTI) And (W > 1) Then
  Begin
    Dec(PColN[PCol]);
    If PColN[PCol] <= 0 Then
    Begin
      PColN[PCol] := 0; PCol := PC_MULTI;
      Msg('Plus de pigment : peinture multicolore.');
    End;
  End;
  WCool := WRate[W];
  WFireT := 4; WFireF := 1;
  If W > 1 Then
  Begin
    NoiseT := 40; NoiseC := (PY Shr 10) * 64 + (PX Shr 10);
  End;
  Ox := PX + CosA(PA) * 200 Div 16384; Oy := PY + SinA(PA) * 200 Div 16384;
  Case W Of
    1 : Begin
          WFireT := 8;
          PlaySnd(SN_BRUSH);
          BrushHit;
        End;
    2 : Begin
          Dummy := NewProj(Ox, Oy, 430, PA + Rnd(41) - 20, 380, PK_BALL, 0, WDmg[2], ShotHue(PCol), PCol, -1);
          PlaySnd(SN_PAINT);
          PadRumble(60, 30, 2, 0);
        End;
    3 : Begin
          For K := 0 To 6 Do
            Dummy := NewProj(Ox, Oy, 400 + Rnd(60), PA + (K - 3) * 40 + Rnd(31) - 15, 360, PK_BALL, 0, WDmg[3], ShotHue(PCol), PCol, -1);
          PlaySnd(SN_SPRAY);
          PadRumble(150, 110, 5, 0);
        End;
    4 : Begin
          Dummy := NewProj(Ox, Oy, 420 + Rnd(30), PA + Rnd(61) - 30, 400, PK_BALL, 0, WDmg[4], ShotHue(PCol), PCol, -1);
          PlaySnd(SN_PAINT);
          PadRumble(70, 40, 2, 0);
        End;
    5 : Begin
          K := NewProj(Ox, Oy, 420, PA, 220, PK_GREN, 0, WDmg[5], ShotHue(PCol), PCol, -1);
          If K >= 0 Then BVz[K] := 30;
          PlaySnd(SN_GREN);
          PadRumble(160, 120, 6, 0);
        End;
    6 : Begin
          For K := 0 To 1 Do
          Begin
            A := NewProj(Ox, Oy, 380 + Rnd(40), PA + Rnd(81) - 40, 240 + Rnd(40), PK_LIQ, 0, WDmg[6] Div 2, ShotHue(PCol), PCol, -1);
            If A >= 0 Then BVz[A] := 10;
          End;
          If (LevTicks And 3) = 0 Then PlaySnd(SN_LIQ);
          PadRumble(50, 50, 2, 0);
        End;
    7 : Begin
          Dummy := NewProj(Ox, Oy, 450, PA, 260, PK_APO, 0, WDmg[7], -1, PCol, -1);
          PlaySnd(SN_BIGBOOM);
          PadRumble(255, 220, 14, 1);
        End;
  End;
  Hu := 0;
  If Hu <> 0 Then;
End;

{ explosion de peinture (grenade, canon apocalypse) }
Procedure Burst(X, Y, R, Dmg, Col, Own : LongInt);
Var K, D, C, Cx, Cy, Dx, Dy, Hu : LongInt;
Begin
  PlaySnd(SN_BIGBOOM);
  Spray(X, Y, 300, -1, 24, 120);
  If Own = 0 Then
  Begin
    For K := 0 To NAct - 1 Do
      If AState[K] <> S_DEAD Then
      Begin
        D := DistI(AcX[K] - X, AcY[K] - Y);
        If D < R Then HurtActor(K, Dmg * (R - D) Div R + Dmg Div 4, Col, 4 + Rnd(24), 6 + Rnd(20), ShotHue(Col));
      End;
    PadRumble(200, 200, 8, 1);
  End;
  D := DistI(PX - X, PY - Y);
  If (D < R) And (Own <> 0) Then HurtPlayer(Dmg * (R - D) Div R, X, Y);
  { flaques au sol et taches sur les murs proches }
  Cx := X Shr 10; Cy := Y Shr 10;
  For Dy := -1 To 1 Do
    For Dx := -1 To 1 Do
    Begin
      C := CellOf(Cx + Dx, Cy + Dy);
      Hu := MultiHue[Rnd(7)];
      If Col <> PC_MULTI Then Hu := PCHue[Col];
      If MKind[C] = MK_EMPTY Then PaintFace(16384 + C, 16 + Rnd(32), 16 + Rnd(32), Hu, 7 + Rnd(5))
      Else If MKind[C] = MK_WALL Then
      Begin
        If Dx = -1 Then PaintFace(C * 4 + 1, 16 + Rnd(32), 20 + Rnd(30), Hu, 6)
        Else If Dx = 1 Then PaintFace(C * 4, 16 + Rnd(32), 20 + Rnd(30), Hu, 6)
        Else If Dy = -1 Then PaintFace(C * 4 + 3, 16 + Rnd(32), 20 + Rnd(30), Hu, 6)
        Else If Dy = 1 Then PaintFace(C * 4 + 2, 16 + Rnd(32), 20 + Rnd(30), Hu, 6);
      End;
    End;
End;

{ une bille touche un mur : tache sur la face traversee }
Procedure WallSplat(I, OldX, OldY, NewX, NewY : LongInt);
Var C, Ox, Oy, Fc, U, V : LongInt;
Begin
  C := (NewY Shr 10) * 64 + (NewX Shr 10);
  Ox := OldX Shr 10; Oy := OldY Shr 10;
  If Ox < (NewX Shr 10) Then
  Begin
    Fc := C * 4; U := (NewY And 1023) Shr 4;
  End
  Else If Ox > (NewX Shr 10) Then
  Begin
    Fc := C * 4 + 1; U := 63 - ((NewY And 1023) Shr 4);
  End
  Else If Oy < (NewY Shr 10) Then
  Begin
    Fc := C * 4 + 2; U := 63 - ((NewX And 1023) Shr 4);
  End
  Else
  Begin
    Fc := C * 4 + 3; U := (NewX And 1023) Shr 4;
  End;
  V := Clamp((1024 - BZ[I]) Shr 4, 2, 61);
  If BKind[I] = PK_SPIT Then PaintFace(Fc, U, V, H_GRN, 4)
  Else If BKind[I] = PK_LIQ Then PaintFace(Fc, U, V, BHue[I], 3)
  Else If BKind[I] = PK_KING Then PaintFace(Fc, U, V, BHue[I], 6)
  Else PaintFace(Fc, U, V, BHue[I], 4);
End;

Procedure UpdateProj;
Var I, K, St, Ox, Oy, Nx, Ny, D, R, U, Hu : LongInt;
    Hit : Boolean;
Begin
  For I := 0 To NProj - 1 Do
  Begin
    If BLife[I] <= 0 Then Continue;
    Dec(BLife[I]);
    Hit := False;
    { petits pas pour ne pas traverser les murs }
    For St := 1 To 4 Do
    Begin
      If Hit Then Break;
      Ox := BX[I]; Oy := BY[I];
      Nx := Ox + BVx[I] Div 4; Ny := Oy + BVy[I] Div 4;
      BZ[I] := BZ[I] + BVz[I] Div 4;
      If (BKind[I] = PK_GREN) Or (BKind[I] = PK_LIQ) Then BVz[I] := BVz[I] - 2;
      If BZ[I] <= 8 Then
      Begin
        { tombe au sol }
        Hit := True;
        BX[I] := Nx; BY[I] := Ny;
        Hu := BHue[I];
        If Hu < 0 Then Hu := MultiHue[Rnd(7)];
        If BKind[I] = PK_GREN Then Burst(Nx, Ny, 2300, BDmg[I], BCol[I], BOwn[I])
        Else
        Begin
          PaintFace(16384 + (Ny Shr 10) * 64 + (Nx Shr 10), (Nx And 1023) Shr 4, (Ny And 1023) Shr 4, Hu, 3);
          Spray(Nx, Ny, 10, Hu, 3, 30);
        End;
        Break;
      End;
      If SolidXY(Nx, Ny) Then
      Begin
        Hit := True;
        If (BKind[I] = PK_GREN) Or (BKind[I] = PK_APO) Then
        Begin
          If BKind[I] = PK_APO Then Burst(Ox, Oy, 3500, BDmg[I], BCol[I], BOwn[I])
          Else Burst(Ox, Oy, 2300, BDmg[I], BCol[I], BOwn[I]);
        End
        Else
        Begin
          WallSplat(I, Ox, Oy, Nx, Ny);
          Hu := BHue[I];
          If Hu < 0 Then Hu := H_PINK;
          Spray(Ox, Oy, BZ[I], Hu, 4, 40);
          If (LevTicks And 1) = 0 Then PlaySnd(SN_SPLASH);
        End;
        Break;
      End;
      BX[I] := Nx; BY[I] := Ny;
      { touche un Smiling ou le joueur }
      If BOwn[I] = 0 Then
      Begin
        For K := 0 To NAct - 1 Do
          If (AState[K] <> S_DEAD) And (K <> BSrc[I]) Then
          Begin
            R := ATRad[AcT[K]] * ASize[K] Div 100 + 60;
            If (AbsI(AcX[K] - Nx) < R) And (AbsI(AcY[K] - Ny) < R) And (BZ[I] >= AcZ[K]) And (BZ[I] <= AcZ[K] + ATHt[AcT[K]] * ASize[K] Div 100) Then
            Begin
              Hit := True;
              { position de l'impact sur le Smiling (masque 32 x 32) }
              D := (Nx - AcX[K]) * SinA(PA) Div 16384 - (Ny - AcY[K]) * CosA(PA) Div 16384;
              U := Clamp(16 - D * 16 Div MaxI(1, R), 0, 31);
              D := (AcZ[K] + ATHt[AcT[K]] * ASize[K] Div 100 - BZ[I]) * 32 Div MaxI(1, ATHt[AcT[K]] * ASize[K] Div 100);
              Hu := BHue[I];
              If Hu < 0 Then Hu := MultiHue[Rnd(7)];
              If (BKind[I] = PK_GREN) Or (BKind[I] = PK_APO) Then
              Begin
                If BKind[I] = PK_APO Then Burst(Nx, Ny, 3500, BDmg[I], BCol[I], 0) Else Burst(Nx, Ny, 2300, BDmg[I], BCol[I], 0);
              End
              Else
              Begin
                HurtActor(K, BDmg[I], BCol[I], U, Clamp(D, 0, 31), Hu);
                Spray(Nx, Ny, BZ[I], Hu, 4, 40);
                PlaySnd(SN_SPLASH);
              End;
              Break;
            End;
          End;
      End
      Else
      Begin
        If (AbsI(PX - Nx) < PR + 80) And (AbsI(PY - Ny) < PR + 80) Then
        Begin
          Hit := True;
          HurtPlayer(BDmg[I], Ox - BVx[I], Oy - BVy[I]);
          If BKind[I] = PK_SPIT Then PSlowT := MaxI(PSlowT, 70);
          Hu := BHue[I];
          If Hu < 0 Then Hu := H_GRN;
          Spray(Nx, Ny, 400, Hu, 4, 40);
        End;
      End;
    End;
    If Hit Then BLife[I] := 0;
    { fin de course d'un jet de peinture liquide }
    If (BLife[I] = 0) And Not Hit And (BKind[I] = PK_LIQ) Then
      PaintFace(16384 + (BY[I] Shr 10) * 64 + (BX[I] Shr 10), (BX[I] And 1023) Shr 4, (BY[I] And 1023) Shr 4, BHue[I], 3);
  End;
  While (NProj > 0) And (BLife[NProj - 1] <= 0) Do Dec(NProj);
End;

Procedure UpdateParts;
Var I : LongInt;
Begin
  For I := 0 To MaxPart - 1 Do
    If QLife[I] > 0 Then
    Begin
      Dec(QLife[I]);
      QX[I] := QX[I] + QVx[I]; QY[I] := QY[I] + QVy[I];
      QZ[I] := QZ[I] + QVz[I];
      QVz[I] := QVz[I] - 8;
      If QZ[I] < 0 Then
      Begin
        QZ[I] := 0; QLife[I] := 0;
      End;
    End;
End;

{ ---- joueur : un pas ---- }

Procedure PlayerStep;
Var Sp, Dx, Dy, C, K, Ox, Oy, T, Fc : LongInt;
Begin
  If PDead <> 0 Then
  Begin
    Inc(PDeadT);
    Exit;
  End;
  { rotation }
  PA16 := (PA16 + CTurn) And $FFFF;
  PA := PA16 Shr 4;
  { vitesse }
  If CRun <> 0 Then Sp := 112 Else Sp := 64;
  If PSpeedT > 0 Then Sp := Sp * 3 Div 2;
  If PSlowT > 0 Then Sp := Sp Div 2;
  Dx := (CosA(PA) * CFwd - SinA(PA) * CSide) Div 127 * Sp Div 16384;
  Dy := (SinA(PA) * CFwd + CosA(PA) * CSide) Div 127 * Sp Div 16384;
  { un peu d'elan }
  PVx := (PVx + Dx * 2) Div 3; PVy := (PVy + Dy * 2) Div 3;
  PMoving := Ord((AbsI(PVx) + AbsI(PVy)) > 8);
  If PMoving <> 0 Then PBob := PBob + Sp Div 8;
  Ox := PX; Oy := PY;
  If MoveSlide(PX, PY, PVx, PVy, PR, -1) Then
  Begin
    { porte qui bloque : l'ouvrir en marchant }
    C := (((PY + PVy * 4) Shr 10) And 63) * 64 + (((PX + PVx * 4) Shr 10) And 63);
    If (MKind[C] = MK_DOOR) And (MDoor[C] > 0) Then PlayerDoor(MDoor[C] - 1, True);
  End;
  If (PX = Ox) And (PY = Oy) Then;
  C := (PY Shr 10) * 64 + (PX Shr 10);
  { objets }
  For K := 0 To NItem - 1 Do
    If (IAlive[K] <> 0) And (AbsI(IX[K] - PX) < 420) And (AbsI(IY[K] - PY) < 420) Then
      If TakeItem(K) Then
      Begin
        IAlive[K] := 0;
        If (IKind[K] < IT_KEYR) Or (IKind[K] > IT_KEYY) Then Inc(Items);
      End;
  { salle secrete trouvee }
  If (MSecId[C] > 0) And (MSecId[C] <= MaxSec) Then
    If SecFound[MSecId[C] - 1] = 0 Then
    Begin
      SecFound[MSecId[C] - 1] := 1;
      Inc(Secrets);
      AddScore(1000);
      MsgCol('Un secret ! +1000', CHue(H_VIO, 15));
      PlaySnd(SN_SECRET);
    End;
  { zone dangereuse }
  If (MFlag[C] And MF_HAZ) <> 0 Then
  Begin
    Inc(HazT);
    If (PBootsT = 0) And (HazT Mod 30 = 1) Then
    Begin
      If LevEp = 2 Then T := 10 Else T := 5;
      HurtPlayer(T, PX, PY);
      If LevEp = 1 Then PSlowT := MaxI(PSlowT, 20);
    End;
  End
  Else HazT := 0;
  { carte connue }
  MFlag[C] := MFlag[C] Or MF_KNOWN;
  { minuteries }
  If PInvT > 0 Then Dec(PInvT);
  If PInvisT > 0 Then Dec(PInvisT);
  If PSpeedT > 0 Then Dec(PSpeedT);
  If PNightT > 0 Then Dec(PNightT);
  If PBootsT > 0 Then Dec(PBootsT);
  If PSlowT > 0 Then Dec(PSlowT);
  If PHurtT > 0 Then Dec(PHurtT);
  If PPickT > 0 Then Dec(PPickT);
  If PLookT > 0 Then Dec(PLookT);
  If PGrinT > 0 Then Dec(PGrinT);
  If NoiseT > 0 Then Dec(NoiseT);
  { armes }
  If WCool > 0 Then Dec(WCool);
  If WFireT > 0 Then Dec(WFireT);
  If WReloadT > 0 Then
  Begin
    Dec(WReloadT);
    If WReloadT = 0 Then FinishReload;
  End;
  If WSwitchT > 0 Then
  Begin
    Dec(WSwitchT);
    If (WSwitchT = 6) And (WantW <> 0) Then
    Begin
      CurW := WantW; WantW := 0;
      WReloadT := 0;
    End;
  End
  Else If (WantW <> 0) And (WantW <> CurW) Then WSwitchT := 12
  Else WantW := 0;
  If CWeap <> 0 Then SelectWeapon(CWeap);
  If CNextW <> 0 Then CycleWeapon(CNextW);
  If (CReload <> 0) And (CReloadPrev = 0) Then StartReload;
  If (CColor <> 0) And (CColorPrev = 0) Then
  Begin
    { couleur suivante qui a des charges }
    For K := 1 To 5 Do
    Begin
      PCol := (PCol + 1) Mod 5;
      If (PCol = PC_MULTI) Or (PColN[PCol] > 0) Then Break;
    End;
    MsgCol('Peinture ' + PCName[PCol], CHue(PCHue[PCol], 14));
  End;
  If (CFire <> 0) And ((CurW <> 1) Or (CFirePrev = 0) Or (WCool = 0)) Then FireWeapon;
  If (CUse <> 0) And (CUsePrev = 0) Then UseAction;
  { recharge automatique }
  If (WMag[CurW] > 0) And (WClip[CurW] = 0) And (WReloadT = 0) And (Am[WAmmo[CurW]] > 0) And (WCool = 0) Then StartReload;
  { ascenseur : fondu puis l'autre etage }
  If LiftT > 0 Then
  Begin
    Inc(LiftT);
    If LiftT = 15 Then
    Begin
      PX := (LiftDest And 63) * FU + 512; PY := (LiftDest Shr 6) * FU + 512;
      PVx := 0; PVy := 0;
      Msg('Ascenseur : un autre '#130'tage.');
    End;
    If LiftT >= 30 Then LiftT := 0;
  End;
  CUsePrev := CUse; CFirePrev := CFire; CColorPrev := CColor; CReloadPrev := CReload;
  If Fc = 0 Then;
End;
{ ==================================================================== }
{ Intelligence des Smilings, deroulement des niveaux                     }
{ ==================================================================== }

Var
  ASee : Array[0..MaxAct - 1] Of LongInt;
  FlowCell : LongInt;
  BonusAll, BonusSec, NextLev, EpEndShow : LongInt;

{ champ de distances depuis le joueur (les Smilings le descendent) }
Procedure ComputeFlow;
Var H, T, C, X, Y, K, N, D : LongInt;
Begin
  For C := 0 To MCells - 1 Do FlowD[C] := 9999;
  C := (PY Shr 10) * 64 + (PX Shr 10);
  FlowCell := C;
  H := 0; T := 0;
  BfsQ[T] := C; Inc(T); FlowD[C] := 0;
  While H < T Do
  Begin
    C := BfsQ[H]; Inc(H);
    X := C And 63; Y := C Shr 6;
    D := FlowD[C] + 1;
    If D > 60 Then Continue;
    For K := 0 To 3 Do
    Begin
      Case K Of
        0 : N := CellOf(X - 1, Y);
        1 : N := CellOf(X + 1, Y);
        2 : N := CellOf(X, Y - 1);
      Else
        N := CellOf(X, Y + 1);
      End;
      If FlowD[N] <= D Then Continue;
      If MKind[N] = MK_EMPTY Then
      Begin
        If (MFlag[N] And MF_BLOCK) <> 0 Then Continue;
      End
      Else If MKind[N] = MK_DOOR Then
      Begin
        If (DLock[MDoor[N] - 1] <> DL_NONE) And (DOpen[MDoor[N] - 1] < 900) Then Continue;
      End
      Else Continue;
      FlowD[N] := D;
      BfsQ[T] := N; Inc(T);
    End;
  End;
End;

{ ligne de vue entre deux points (portes fermees opaques) }
Function LineClear(X1, Y1, X2, Y2 : LongInt) : Boolean;
Var N, K, D : LongInt;
Begin
  D := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  N := D Div 200 + 1;
  For K := 1 To N - 1 Do
    If SolidXY(X1 + (X2 - X1) * K Div N, Y1 + (Y2 - Y1) * K Div N) Then
    Begin
      LineClear := False;
      Exit;
    End;
  LineClear := True;
End;

Function CanSee(A : LongInt) : Boolean;
Var D, An, C : LongInt;
Begin
  CanSee := False;
  If PDead <> 0 Then Exit;
  D := DistI(PX - AcX[A], PY - AcY[A]);
  If D > 22 * FU Then Exit;
  If (PInvisT > 0) And (D > 2 * FU) Then Exit;
  An := AbsI(ADiff(AngOf(PX - AcX[A], PY - AcY[A]), AAng[A]));
  If (An > 1100) And (D > 3 * FU) And (AWake[A] = 0) Then Exit;
  C := (PY Shr 10) * 64 + (PX Shr 10);
  If (MLight[C] < 5) And (D > 6 * FU) And (PNightT = 0) Then Exit;
  CanSee := LineClear(AcX[A], AcY[A], PX, PY);
End;

Function AliveCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NAct - 1 Do
    If AState[K] <> S_DEAD Then Inc(N);
  AliveCount := N;
End;

{ ajoute un Smiling pendant la partie (multiplicateur, vagues de survie) }
Function SpawnActor(X, Y, T, Parent : LongInt) : LongInt;
Var K, I : LongInt;
Begin
  SpawnActor := -1;
  I := -1;
  { reutiliser un Smiling neutralise depuis longtemps et loin }
  If NAct >= MaxAct Then
  Begin
    For K := 0 To NAct - 1 Do
      If (I < 0) And (AState[K] = S_DEAD) And (ADeadT[K] > 300) Then I := K;
    If I < 0 Then Exit;
  End
  Else
  Begin
    I := NAct; Inc(NAct);
  End;
  AcX[I] := X; AcY[I] := Y; AcZ[I] := 0;
  If T = AT_FLY Then AcZ[I] := 260;
  AcT[I] := T; AHp[I] := ATHp[T]; AMaxHp[I] := ATHp[T];
  AState[I] := S_ALERT; ATimer[I] := 10; AAng[I] := AngOf(PX - X, PY - Y); ACool[I] := 30;
  ASlow[I] := 0; ADizzy[I] := 0; AGlue[I] := 0; ABoss[I] := 0; ASx[I] := X; ASy[I] := Y; ADeadT[I] := 0;
  APhase[I] := 0; ACount[I] := 1; AWake[I] := 1; ASize[I] := 100; ASumm[I] := Parent; ASee[I] := 0;
  FillChar(AMask[I * 1024], 1024, 0);
  Inc(TotalEn);
  SpawnActor := I;
End;

{ case libre pres de (X, Y) pour faire naitre un Smiling }
Function FreeNear(X, Y : LongInt; Var Nx, Ny : LongInt) : Boolean;
Var K, A, Tx, Ty : LongInt;
Begin
  FreeNear := False;
  For K := 0 To 11 Do
  Begin
    A := K * 341 + Rnd(200);
    Tx := X + CosA(A) * 700 Div 16384; Ty := Y + SinA(A) * 700 Div 16384;
    If Not Blocked(Tx, Ty, 300) And (ActorAt(Tx, Ty, 300, -1) < 0) And (DistI(Tx - PX, Ty - PY) > 700) Then
    Begin
      Nx := Tx; Ny := Ty;
      FreeNear := True;
      Exit;
    End;
  End;
End;

{ l'attaque de A (au milieu de son animation) }
Procedure DoAttack(A : LongInt);
Var T, D, An, K, N, Nx, Ny, Dm, Sp : LongInt;
Begin
  T := AcT[A];
  D := DistI(PX - AcX[A], PY - AcY[A]);
  An := AngOf(PX - AcX[A], PY - AcY[A]);
  If ADizzy[A] > 0 Then An := An + Rnd(801) - 400;
  Dm := 1;
  If ABoss[A] <> 0 Then Dm := 2;
  Case T Of
    AT_ORD, AT_FUR, AT_ARM :
      Begin
        If ((ABoss[A] <> 0) And (D > 1600)) Then
        Begin
          { le Premier gardien lance de grosses boules de peinture }
          For K := -1 To 1 Do
            Dummy := NewProj(AcX[A], AcY[A], 500, An + K * 120, 170, PK_KING, 1, 14, H_STEEL, PC_MULTI, A);
          PlaySnd(SN_SPIT);
        End
        Else If D < ATRad[T] * ASize[A] Div 100 + PR + 260 Then
        Begin
          HurtPlayer(ATMelee[T] * Dm + Rnd(4), AcX[A], AcY[A]);
          PlaySnd(SN_BOING);
        End;
      End;
    AT_SPIT :
      Begin
        Dummy := NewProj(AcX[A], AcY[A], 420, An, 150, PK_SPIT, 1, 8, H_GRN, PC_MULTI, A);
        PlaySnd(SN_SPIT);
      End;
    AT_FLY :
      Begin
        Dummy := NewProj(AcX[A], AcY[A], AcZ[A] + 300, An, 170, PK_DROP, 1, 10, MultiHue[Rnd(7)], PC_MULTI, A);
        K := Dummy;
        PlaySnd(SN_PAINT);
      End;
    AT_MULT, AT_KING :
      Begin
        N := 0;
        For K := 0 To NAct - 1 Do
          If (ASumm[K] = A) And (AState[K] <> S_DEAD) Then Inc(N);
        If (N < 3 + Dm * 2) And ((T = AT_MULT) Or (Rnd(3) = 0)) Then
        Begin
          { fait naitre des Smilings ordinaires }
          For K := 1 To Dm Do
            If FreeNear(AcX[A], AcY[A], Nx, Ny) Then Dummy := SpawnActor(Nx, Ny, AT_ORD, A);
          PlaySnd(SN_SUMMON);
          Spray(AcX[A], AcY[A], 600, -1, 10, 50);
        End
        Else
        Begin
          { boules de peinture multicolores }
          If T = AT_KING Then
          Begin
            Sp := 190;
            For K := -2 To 2 Do
              Dummy := NewProj(AcX[A], AcY[A], 600, An + K * 140, Sp, PK_KING, 1, 18, MultiHue[(K + 2) Mod 7], PC_MULTI, A);
            PlaySnd(SN_ROAR);
          End
          Else
          Begin
            Dummy := NewProj(AcX[A], AcY[A], 450, An, 160, PK_SPIT, 1, 10, H_VIO, PC_MULTI, A);
            PlaySnd(SN_SPIT);
          End;
        End;
        If (T = AT_KING) And (D < 1500) Then HurtPlayer(ATMelee[T], AcX[A], AcY[A]);
      End;
  End;
End;

Procedure ActorStep(A : LongInt);
Var T, D, Sp, Dx, Dy, C, X, Y, K, N, Best, Bd, Tx, Ty, An, Rad, Cool : LongInt;
    B : Boolean;
Begin
  T := AcT[A];
  Inc(APhase[A]);
  If AState[A] = S_DEAD Then
  Begin
    Inc(ADeadT[A]);
    { Apocalypse absolue : un Smiling neutralise peut se relever }
    If (GDiff = 4) And (ABoss[A] = 0) And (ADeadT[A] > 900) And (Rnd(1500) < 2) And (DistI(PX - AcX[A], PY - AcY[A]) > 5 * FU) Then
    Begin
      AState[A] := S_CHASE; AHp[A] := AMaxHp[A] Div 2; ADeadT[A] := 0;
      PlaySnd(SN_LAUGH);
    End;
    Exit;
  End;
  D := DistI(PX - AcX[A], PY - AcY[A]);
  Rad := ATRad[T] * ASize[A] Div 100;
  If ASlow[A] > 0 Then Dec(ASlow[A]);
  If ADizzy[A] > 0 Then Dec(ADizzy[A]);
  If ACool[A] > 0 Then Dec(ACool[A]);
  { tres loin et endormi : rien }
  If (AState[A] = S_IDLE) And (D > 26 * FU) Then Exit;
  Case AState[A] Of
    S_IDLE :
      Begin
        If ((A + LevTicks) Mod 6 = 0) Then
        Begin
          C := (AcY[A] Shr 10) * 64 + (AcX[A] Shr 10);
          If CanSee(A) Or (AWake[A] <> 0) Or ((NoiseT > 0) And (FlowD[C] <= 14)) Then
          Begin
            AState[A] := S_ALERT; ATimer[A] := 8;
            AAng[A] := AngOf(PX - AcX[A], PY - AcY[A]);
            If Rnd(3) = 0 Then PlaySnd(SN_ALERT);
          End;
        End;
      End;
    S_ALERT :
      Begin
        Dec(ATimer[A]);
        If ATimer[A] <= 0 Then AState[A] := S_CHASE;
      End;
    S_PAIN :
      Begin
        Dec(ATimer[A]);
        If ATimer[A] <= 0 Then AState[A] := S_CHASE;
      End;
    S_ATTACK :
      Begin
        AAng[A] := AngOf(PX - AcX[A], PY - AcY[A]);
        Dec(ATimer[A]);
        If ATimer[A] = 6 Then DoAttack(A);
        If ATimer[A] <= 0 Then
        Begin
          AState[A] := S_CHASE;
          If ((T = AT_ORD) Or (T = AT_FUR) Or (T = AT_ARM)) Then Cool := 18 Else Cool := 45;
          If ABoss[A] <> 0 Then Cool := Cool * 2 Div 3;
          ACool[A] := Cool + Rnd(20);
        End;
      End;
    S_CHASE, S_RETREAT :
      Begin
        If AGlue[A] > 0 Then
        Begin
          Dec(AGlue[A]);
          Exit;
        End;
        If (A + LevTicks) Mod 4 = 0 Then ASee[A] := Ord(CanSee(A));
        Sp := ATSpeed[T];
        If ASlow[A] > 0 Then Sp := Sp Div 2;
        If PDead <> 0 Then Sp := Sp Div 2;
        { recul quand il a peur }
        If (AState[A] = S_CHASE) And (ABoss[A] = 0) And (AHp[A] * 4 < AMaxHp[A]) And (Rnd(400) = 0) Then
        Begin
          AState[A] := S_RETREAT; ATimer[A] := 40;
        End;
        If AState[A] = S_RETREAT Then
        Begin
          Dec(ATimer[A]);
          If ATimer[A] <= 0 Then AState[A] := S_CHASE;
          An := AngOf(AcX[A] - PX, AcY[A] - PY);
        End
        Else If ADizzy[A] > 0 Then
        Begin
          If APhase[A] Mod 10 = 0 Then AAng[A] := Rnd(4096);
          An := AAng[A];
        End
        Else If (ASee[A] <> 0) And (D < 6 * FU) Then An := AngOf(PX - AcX[A], PY - AcY[A])
        Else
        Begin
          { descendre le champ de distances }
          X := AcX[A] Shr 10; Y := AcY[A] Shr 10;
          C := Y * 64 + X;
          Best := C; Bd := FlowD[C];
          For K := 0 To 3 Do
          Begin
            Case K Of
              0 : N := CellOf(X - 1, Y);
              1 : N := CellOf(X + 1, Y);
              2 : N := CellOf(X, Y - 1);
            Else
              N := CellOf(X, Y + 1);
            End;
            If FlowD[N] < Bd Then
            Begin
              Bd := FlowD[N]; Best := N;
            End;
          End;
          If Best = C Then An := AngOf(PX - AcX[A], PY - AcY[A])
          Else
          Begin
            Tx := (Best And 63) * FU + 512; Ty := (Best Shr 6) * FU + 512;
            An := AngOf(Tx - AcX[A], Ty - AcY[A]);
            { porte simple fermee : l'ouvrir }
            If (MKind[Best] = MK_DOOR) And (MDoor[Best] > 0) Then
              If (DLock[MDoor[Best] - 1] = DL_NONE) And (DState[MDoor[Best] - 1] <> 2) And (DistI(Tx - AcX[A], Ty - AcY[A]) < 1300) Then
                OpenDoor(MDoor[Best] - 1);
          End;
        End;
        AAng[A] := An;
        { ne pas entrer dans le pere Noel }
        If (AState[A] = S_CHASE) And (D < Rad + PR + 120) Then Sp := 0;
        Dx := CosA(An) * Sp Div 16384; Dy := SinA(An) * Sp Div 16384;
        B := MoveSlide(AcX[A], AcY[A], Dx, Dy, Rad - 40, A);
        If B And (Rnd(8) = 0) Then AAng[A] := AAng[A] + 1024 * (Rnd(2) * 2 - 1);
        { decider d'attaquer }
        If (AState[A] = S_CHASE) And (ACool[A] = 0) And (ADizzy[A] = 0) And (PDead = 0) Then
        Begin
          If (((T = AT_ORD) Or (T = AT_FUR) Or (T = AT_ARM))) And (D < Rad + PR + 200) Then
          Begin
            AState[A] := S_ATTACK; ATimer[A] := 12;
          End
          Else If (ASee[A] <> 0) And (D < 14 * FU) Then
          Begin
            If ((T = AT_SPIT) Or (T = AT_FLY)) And (Rnd(100) < 7) Then
            Begin
              AState[A] := S_ATTACK; ATimer[A] := 12;
            End
            Else If ((T = AT_MULT) Or (T = AT_KING)) And (Rnd(100) < 5) Then
            Begin
              AState[A] := S_ATTACK; ATimer[A] := 14;
            End
            Else If (T = AT_ARM) And (ABoss[A] <> 0) And (D > 1600) And (Rnd(100) < 4) Then
            Begin
              AState[A] := S_ATTACK; ATimer[A] := 14;
            End;
          End;
        End;
      End;
  End;
End;

Procedure UpdateActors;
Var A : LongInt;
Begin
  If ((LevTicks And 7) = 0) Or (FlowCell <> (PY Shr 10) * 64 + (PX Shr 10)) Then ComputeFlow;
  For A := 0 To NAct - 1 Do ActorStep(A);
End;

{ ---- vagues du mode Survie ---- }
Procedure SurvivalStep;
Var K, N, T, C, X, Y, Tries : LongInt;
Begin
  If AliveCount > 0 Then Exit;
  If WaveT > 0 Then
  Begin
    Dec(WaveT);
    Exit;
  End;
  Inc(Wave);
  N := (4 + Wave * 2) * DiffEn[GDiff] Div 100;
  If N < 2 Then N := 2;
  For K := 1 To N Do
  Begin
    For Tries := 0 To 40 Do
    Begin
      X := GOx + 2 + Rnd(GW * 10 - 4); Y := GOy + 2 + Rnd(GH * 10 - 4);
      C := Y * 64 + X;
      If (MKind[C] = MK_EMPTY) And ((MFlag[C] And MF_BLOCK) = 0) And (DistI(X * FU + 512 - PX, Y * FU + 512 - PY) > 7 * FU) Then
      Begin
        T := AT_ORD;
        Case Rnd(MinI(7, 2 + Wave)) Of
          1 : T := AT_FUR;
          2 : T := AT_SPIT;
          3 : T := AT_FLY;
          4 : T := AT_ARM;
          5 : T := AT_MULT;
        End;
        Dummy := SpawnActor(X * FU + 512, Y * FU + 512, T, -1);
        Break;
      End;
    End;
  End;
  { ravitaillement }
  For K := 1 To 3 Do
  Begin
    For Tries := 0 To 30 Do
    Begin
      X := GOx + 2 + Rnd(GW * 10 - 4); Y := GOy + 2 + Rnd(GH * 10 - 4);
      C := Y * 64 + X;
      If (MKind[C] = MK_EMPTY) And ((MFlag[C] And MF_BLOCK) = 0) And (NItem < MaxItem) Then
      Begin
        IX[NItem] := X * FU + 512; IY[NItem] := Y * FU + 512; IAlive[NItem] := 1; ISec[NItem] := 0;
        Case Rnd(6) Of
          0 : IKind[NItem] := IT_MILK;
          1 : IKind[NItem] := IT_BALLBOX;
          2 : IKind[NItem] := IT_SHELLS;
          3 : IKind[NItem] := IT_GRENS;
          4 : IKind[NItem] := IT_TANK;
        Else
          IKind[NItem] := IT_CHOCO;
        End;
        Inc(NItem);
        Break;
      End;
    End;
  End;
  AddScore(Wave * 500);
  MsgCol('Vague ' + IStr(Wave) + ' : ' + IStr(N) + ' Smilings !', CHue(H_ORA, 14));
  PlaySnd(SN_ROAR);
  WaveT := 100;
End;

{ ---- debut de partie et de niveau ---- }

Procedure SaveSnap;
Var K : LongInt;
Begin
  LvSnap[0] := PHp; LvSnap[1] := PArm; LvSnap[2] := PArmT; LvSnap[3] := AmMul; LvSnap[4] := CurW;
  For K := 1 To NAmmo Do LvSnap[4 + K] := Am[K];
  For K := 1 To NWeap Do LvSnap[9 + K] := PWeap[K] Or (WClip[K] Shl 8);
  LvSnap[17] := Score; LvSnap[18] := PCol;
  For K := 1 To 4 Do LvSnap[18 + K] := PColN[K];
End;

Procedure LoadSnap;
Var K : LongInt;
Begin
  PHp := LvSnap[0]; PArm := LvSnap[1]; PArmT := LvSnap[2]; AmMul := LvSnap[3]; CurW := LvSnap[4];
  For K := 1 To NAmmo Do Am[K] := LvSnap[4 + K];
  For K := 1 To NWeap Do
  Begin
    PWeap[K] := LvSnap[9 + K] And 255; WClip[K] := LvSnap[9 + K] Shr 8;
  End;
  Score := LvSnap[17]; PCol := LvSnap[18];
  For K := 1 To 4 Do PColN[K] := LvSnap[18 + K];
End;

Procedure ResetLevelState;
Var K : LongInt;
Begin
  NProj := 0;
  For K := 0 To MaxProj - 1 Do BLife[K] := 0;
  For K := 0 To MaxPart - 1 Do QLife[K] := 0;
  SplN := 0; PoolNext := 0;
  For K := 0 To NPool - 1 Do PoolOwner[K] := -1;
  FillChar(AMask, SizeOf(AMask), 0);
  For K := 0 To MaxAct - 1 Do ASee[K] := 0;
  Kills := 0; Items := 0; Secrets := 0; LevTicks := 0; LevScore := 0; PKeys := 0;
  BossDown := 0; MachineOff := 0; ExitKind := EX_NONE; LiftT := 0; PMapOn := 0;
  PInvT := 0; PInvisT := 0; PSpeedT := 0; PNightT := 0; PBootsT := 0; PSlowT := 0;
  PHurtT := 0; PPickT := 0; PLookT := 0; PGrinT := 0; HazT := 0;
  PDead := 0; PDeadT := 0; WCool := 0; WReloadT := 0; WSwitchT := 0; WantW := 0; WFireT := 0;
  NoiseT := 0; MsgT := 0; MapView := 0;
  PVx := 0; PVy := 0;
  Wave := 0; WaveT := 60;
  FlowCell := -1;
End;

{ direction de depart : vers le cote le plus ouvert }
Function OpenDir(X, Y : LongInt) : LongInt;
Var K, N, Best, Bn, Cx, Cy : LongInt;
Begin
  Best := 0; Bn := -1;
  For K := 0 To 3 Do
  Begin
    N := 0;
    Cx := X Shr 10; Cy := Y Shr 10;
    Repeat
      Case K Of
        0 : Inc(Cx);
        1 : Inc(Cy);
        2 : Dec(Cx);
      Else
        Dec(Cy);
      End;
      Inc(N);
    Until (N > 20) Or Solid(CellOf(Cx, Cy));
    If N > Bn Then
    Begin
      Bn := N; Best := K;
    End;
  End;
  OpenDir := Best * 1024;
End;

Procedure StartLevel(L : LongInt);
Begin
  CurLev := L;
  If L >= 27 Then MakeTextures(2) Else MakeTextures(L Div 9);
  GenLevel(L);
  PopulateLevel(L, GDiff, GMode);
  ResetLevelState;
  PX := StartX; PY := StartY;
  PA := OpenDir(PX, PY); PA16 := PA * 16;
  ParTime := (40 + NRoom * 9) * SPS;
  TimeLimit := ParTime * 2;
  ScoreAtStart := Score;
  SaveSnap;
  If L >= 27 Then MusicWant := 0 Else MusicWant := (L Div 9 + L Mod 3) Mod NTune;
  If L >= 27 Then MsgCol('Survie : tenez le plus longtemps possible !', CHue(H_YEL, 14))
  Else MsgCol(LevName[L], CHue(H_YEL, 14));
  If GMode = GM_TIME Then MsgCol(LevName[L MOD 27] + ' : ' + IStr(TimeLimit Div SPS) + ' s', CHue(H_YEL, 14));
  ComputeFlow;
  Screen := SC_PLAY;
End;

Procedure RestartLevel;
Begin
  LoadSnap;
  If PHp < 100 Then PHp := 100;
  StartLevel(CurLev);
End;

Procedure NewGame(Mode, Ep, Diff : LongInt);
Var K : LongInt;
Begin
  GMode := Mode; GEp := Ep; GDiff := Diff;
  PHp := 100; PArm := 0; PArmT := 0; AmMul := 1;
  For K := 1 To NAmmo Do Am[K] := 0;
  For K := 1 To NWeap Do
  Begin
    PWeap[K] := 0; WClip[K] := 0;
  End;
  PWeap[1] := 1; PWeap[2] := 1;
  WClip[2] := 12; Am[1] := 38;
  CurW := 2;
  PCol := PC_MULTI;
  For K := 0 To 4 Do PColN[K] := 0;
  Score := 0;
  If ArmsArg <> 0 Then
  Begin
    For K := 1 To NWeap Do
    Begin
      PWeap[K] := 1; WClip[K] := WMag[K];
    End;
    For K := 1 To NAmmo Do Am[K] := AmMax[K];
  End;
  GameOn := 1;
  If Mode = GM_SURV Then StartLevel(27) Else StartLevel(Ep * 9);
End;

{ bonus et niveau suivant quand la sortie est atteinte }
Procedure FinishLevel;
Var E, N : LongInt;
Begin
  E := CurLev Div 9; N := CurLev Mod 9;
  BonusAll := 0; BonusSec := 0;
  If ExitKind <> EX_TIMEOUT Then
  Begin
    AddScore(2000);
    If (TotalEn > 0) And (Kills >= TotalEn) Then
    Begin
      BonusAll := 5000; AddScore(5000);
    End;
    If (NSecret > 0) And (Secrets >= NSecret) Then
    Begin
      BonusSec := 5000; AddScore(5000);
    End;
  End;
  EpEndShow := 0;
  If ExitKind = EX_SECRET Then NextLev := E * 9 + 8
  Else If ExitKind = EX_VICTORY Then
  Begin
    NextLev := -1; EpEndShow := 3;
  End
  Else If ExitKind = EX_TIMEOUT Then NextLev := CurLev
  Else If N = 8 Then NextLev := E * 9 + SecretFrom[E] + 1
  Else If N = 7 Then
  Begin
    EpEndShow := E + 1;
    If E < 2 Then NextLev := (E + 1) * 9 Else NextLev := -1;
  End
  Else NextLev := CurLev + 1;
  If (EpEndShow = 3) And (E < 2) Then;
  Screen := SC_INTER;
  MusicWant := 1;
End;

{ un pas de la simulation }
Procedure GameStep;
Begin
  If (Screen <> SC_PLAY) Or (GameOn = 0) Or (Paused <> 0) Then Exit;
  Inc(LevTicks);
  PlayerStep;
  UpdateActors;
  UpdateProj;
  UpdateParts;
  UpdateDoors;
  UpdateSecrets;
  UpdateSwitches;
  If MsgT > 0 Then Dec(MsgT);
  If GMode = GM_SURV Then SurvivalStep;
  If (GMode = GM_TIME) And (LevTicks > TimeLimit) And (ExitKind = EX_NONE) And (PDead = 0) Then
  Begin
    ExitKind := EX_TIMEOUT;
    MsgCol('Temps '#130'coul'#130' !', CHue(H_RED, 13));
  End;
  If (ExitKind <> EX_NONE) And (PDead = 0) Then FinishLevel;
End;
{ ==================================================================== }
{ Rendu 3D : lancer de rayons, sols et plafonds, sprites, arme           }
{ ==================================================================== }

Const
  FogDiv = 1400;                               { distance pour perdre un niveau de lumiere }
  MaxSprL = 420;
  DecoH : Array[0..NDeco - 1] Of LongInt = (1000, 760, 700, 1000, 950, 800, 800, 1000, 900, 1024, 950, 900, 950);

Var
  ViewIdx, DetLow, VW, VH, DetS, RW, RH, VX0, VY0, FxR : LongInt;
  VB : Array[0..MaxVW * MaxVH - 1] Of Byte;
  ZB, CamT, ColTop, ColBot : Array[0..MaxVW - 1] Of LongInt;
  RowDist : Array[0..MaxVH - 1] Of LongInt;
  RowFog : Array[0..MaxVH - 1] Of LongInt;     { RowDist[Y] Div FogDiv }
  SkyRow : Array[0..MaxVH - 1] Of Byte;
  { sprites a dessiner }
  SlN : LongInt;
  SlD, SlK, SlI : Array[0..MaxSprL - 1] Of LongInt;
  HazFrame, RenderMs, BlitMs, FrameN, ModLatch : LongInt;
  CosP, SinP : LongInt;

{ Ctrl (tir) n'envoie pas de WM_CHAR : son etat est lu plusieurs fois
  par image (avant et pendant le calcul, apres la copie) et retenu
  jusqu'au pas suivant, pour qu'un appui bref ne soit pas manque }
Procedure SampleMods;
Begin
  If TestMode = 0 Then ModLatch := ModLatch Or (KrnKbdCtl(0, 0) And 4);
End;

Procedure SetupView;
Var X, Y, D : LongInt;
Begin
  VW := ViewWT[ViewIdx]; VH := ViewHT[ViewIdx];
  If DetLow <> 0 Then DetS := 2 Else DetS := 1;
  RW := VW Div DetS; RH := VH Div DetS;
  VX0 := (BW - VW) Div 2; VY0 := (VAH - VH) Div 2;
  FxR := (RW Div 2) * 16384 Div PlaneL;
  For X := 0 To RW - 1 Do CamT[X] := (2 * X + 1 - RW) * PlaneL Div RW;
  For Y := 0 To RH - 1 Do
  Begin
    D := 2 * Y + 1 - RH;
    If D <= 0 Then RowDist[Y] := 40000
    Else RowDist[Y] := MinI(40000, FxR * 1024 Div D);
    RowFog[Y] := RowDist[Y] Div FogDiv;
    SkyRow[Y] := CHue(H_BLUE, Clamp(1 + Y * 5 Div MaxI(1, RH Div 2), 1, 6));
  End;
End;

{ case connue (carte) }
Procedure MarkKnown(C : LongInt); Register;
Begin
  MFlag[C] := MFlag[C] Or MF_KNOWN;
End;

{ colonne du mur (lignes Y0 a Y1 de la colonne X) : texture WcBase,
  coordonnee WcV (16.16) et pas WcVs, niveau de lumiere WcL (x 256) ;
  routine a part pour que ses variables aient les registres }
Var
  WcV, WcVs, WcBase, WcL, FcRdx, FcRdy : LongInt;

Var
  ColLit : Array[0..63] Of Byte;    { les 64 points de la colonne de texture, deja ombres }

Procedure WallCol(X, Y0, Y1 : LongInt); Register;
Var Idx, V, Y, Vs, Base, L, K : LongInt;
Begin
  V := WcV; Vs := WcVs; Base := WcBase; L := WcL;
  Idx := Y0 * RW + X;
  If Y1 - Y0 >= 48 Then
  Begin
    { mur haut (proche) : la colonne de texture ombree une fois (64
      points), puis une seule lecture par point }
    For K := 0 To 63 Do ColLit[K] := LTab[L + TexAll[Base + K]];
    For Y := Y0 To Y1 Do
    Begin
      VB[Idx] := ColLit[(V Shr 16) And 63];
      V := V + Vs;
      Idx := Idx + RW;
    End;
  End
  Else
    For Y := Y0 To Y1 Do
    Begin
      VB[Idx] := LTab[L + TexAll[Base + ((V Shr 16) And 63)]];
      V := V + Vs;
      Idx := Idx + RW;
    End;
End;

{ sol et plafond de la colonne X sous la ligne Y1 (rayon FcRdx, FcRdy) ;
  memes calculs qu'avant, avec les index de VB avances d'une ligne a
  l'autre et la division par FogDiv lue dans RowFog }
Procedure FloorCol(X, Y1 : LongInt); Register;
Var Y, Tt, Wx, Wy, C, Bx, L, Cl, Pc, Ft, Ct, Ib, It, Rdx, Rdy, Night : LongInt;
Begin
  Rdx := FcRdx; Rdy := FcRdy; Night := PNightT;
  Ib := (Y1 + 1) * RW + X;
  It := (RH - 2 - Y1) * RW + X;
  For Y := Y1 + 1 To RH - 1 Do
  Begin
    Tt := RowDist[Y];
    Wx := PX + ((Tt * Rdx + $40000000) Shr 14) - 65536;
    Wy := PY + ((Tt * Rdy + $40000000) Shr 14) - 65536;
    { hors de la carte : Wx ou Wy < 0 ou >= 65536 (un seul test) }
    If ((Wx Or Wy) And $FFFF0000) <> 0 Then
    Begin
      VB[Ib] := 0; VB[It] := 0;
    End
    Else
    Begin
      C := ((Wy Shr 10) Shl 6) Or (Wx Shr 10);
      Bx := (((Wx Shr 4) And 63) Shl 6) Or ((Wy Shr 4) And 63);
      If Night > 0 Then L := 15 Else L := MLight[C] - RowFog[Y];
      If L < 0 Then L := 0;
      Cl := L Shl 8;
      Pc := MFPaint[C];
      If Pc <> 0 Then Ft := NTex + Pc - 1
      Else
      Begin
        Ft := MFloor[C];
        If Ft = T_HAZ0 Then Ft := T_HAZ0 + HazFrame;
      End;
      VB[Ib] := LTab[Cl + TexAll[(Ft Shl 12) + Bx]];
      If (MFlag[C] And MF_SKY) <> 0 Then
      Begin
        Ct := RH - 1 - Y;
        If Hash((PA Shr 3) + X, Ct, 5) < 3 Then VB[It] := C_WHITE Else VB[It] := SkyRow[Ct];
      End
      Else
      Begin
        Ct := MCeil[C];
        If (Ct = T_LAMPC) And (Night = 0) Then Cl := MinI(15, L + 3) * 256;
        VB[It] := LTab[Cl + TexAll[(Ct Shl 12) + Bx]];
      End;
    End;
    Ib := Ib + RW;
    It := It - RW;
  End;
End;

{ un rayon (colonne X de la vue) : mur, porte, sol et plafond }
Procedure CastColumn(X : LongInt);
Var Rdx, Rdy, Mx, My, StX, StY, DdX, DdY, SdX, SdY, Side, C, K, T, Hit, Tex, U, Fr, Lh, Top, Bot, Y0, Y1,
    L, Lb, Prev, Cx, Cy, Td, Tn, D, Fc : LongInt;
Begin
  Rdx := CosP - SinP * CamT[X] Div 16384;
  Rdy := SinP + CosP * CamT[X] Div 16384;
  Mx := PX Shr 10; My := PY Shr 10;
  If Rdx = 0 Then DdX := 1 Shl 24 Else DdX := MinI(1 Shl 24, (1024 * 16384) Div AbsI(Rdx));
  If Rdy = 0 Then DdY := 1 Shl 24 Else DdY := MinI(1 Shl 24, (1024 * 16384) Div AbsI(Rdy));
  If Rdx < 0 Then
  Begin
    StX := -1; SdX := (PX And 1023) * (DdX Shr 4) Shr 6;
  End
  Else
  Begin
    StX := 1; SdX := (1024 - (PX And 1023)) * (DdX Shr 4) Shr 6;
  End;
  If Rdy < 0 Then
  Begin
    StY := -1; SdY := (PY And 1023) * (DdY Shr 4) Shr 6;
  End
  Else
  Begin
    StY := 1; SdY := (1024 - (PY And 1023)) * (DdY Shr 4) Shr 6;
  End;
  Hit := 0; T := 0; Tex := T_CORR; U := 0; Side := 0;
  Prev := My * 64 + Mx;
  MFlag[Prev] := MFlag[Prev] Or MF_KNOWN;
  K := 0;
  While (Hit = 0) And (K < 80) Do
  Begin
    Inc(K);
    If SdX < SdY Then
    Begin
      Td := SdX; SdX := SdX + DdX; Mx := Mx + StX; Side := 0;
    End
    Else
    Begin
      Td := SdY; SdY := SdY + DdY; My := My + StY; Side := 1;
    End;
    If (Mx < 0) Or (My < 0) Or (Mx >= MS) Or (My >= MS) Then
    Begin
      Hit := 1; T := Td; Tex := T_CORR; C := -1;
      Break;
    End;
    C := My * 64 + Mx;
    MFlag[C] := MFlag[C] Or MF_KNOWN;
    Case MKind[C] Of
      MK_EMPTY :
        Begin
          Prev := C;
          Continue;
        End;
      MK_DOOR :
        Begin
          D := MDoor[C] - 1;
          Tn := MinI(SdX, SdY);                { sortie de la case }
          If DVert[D] <> 0 Then
          Begin
            If Rdx = 0 Then Continue;
            Cx := Mx * 1024 + 512;
            T := (Cx - PX) * 16384 Div Rdx;
            If (T < Td) Or (T > Tn) Then Continue;
            Fr := (PY + T * (Rdy Div 4) Div 4096) And 1023;
          End
          Else
          Begin
            If Rdy = 0 Then Continue;
            Cy := My * 1024 + 512;
            T := (Cy - PY) * 16384 Div Rdy;
            If (T < Td) Or (T > Tn) Then Continue;
            Fr := (PX + T * (Rdx Div 4) Div 4096) And 1023;
          End;
          If Fr < DOpen[D] Then Continue;
          U := (Fr - DOpen[D]) Shr 4;
          Tex := DTex[D];
          Hit := 2;
          Break;
        End;
      MK_SECRET :
        Begin
          D := MDoor[C] - 1;
          If (D >= 0) And (SwState[D] = 1) Then
          Begin
            Tn := MinI(SdX, SdY);
            If SwDx[D] <> 0 Then
            Begin
              If Rdx = 0 Then Continue;
              If SwDx[D] > 0 Then Cx := Mx * 1024 + SwOfs[D] Else Cx := Mx * 1024 + 1024 - SwOfs[D];
              T := (Cx - PX) * 16384 Div Rdx;
              If (T < Td) Or (T > Tn) Then Continue;
              Fr := (PY + T * (Rdy Div 4) Div 4096) And 1023;
            End
            Else
            Begin
              If Rdy = 0 Then Continue;
              If SwDy[D] > 0 Then Cy := My * 1024 + SwOfs[D] Else Cy := My * 1024 + 1024 - SwOfs[D];
              T := (Cy - PY) * 16384 Div Rdy;
              If (T < Td) Or (T > Tn) Then Continue;
              Fr := (PX + T * (Rdx Div 4) Div 4096) And 1023;
            End;
            U := Fr Shr 4;
            Tex := MTex[C];
            Hit := 2;
            Break;
          End;
          Hit := 1; T := Td;
          Break;
        End;
    Else
      Begin
        Hit := 1; T := Td;
        Break;
      End;
    End;
  End;
  If Hit = 0 Then T := 60000;
  If T < 16 Then T := 16;
  Fc := -1;
  If Hit = 1 Then
  Begin
    { face du mur touchee et colonne de la texture }
    If Side = 0 Then
    Begin
      Fr := (PY + T * (Rdy Div 4) Div 4096) And 1023;
      If StX > 0 Then
      Begin
        U := Fr Shr 4; Fc := C * 4;
      End
      Else
      Begin
        U := 63 - (Fr Shr 4); Fc := C * 4 + 1;
      End;
    End
    Else
    Begin
      Fr := (PX + T * (Rdx Div 4) Div 4096) And 1023;
      If StY > 0 Then
      Begin
        U := 63 - (Fr Shr 4); Fc := C * 4 + 2;
      End
      Else
      Begin
        U := Fr Shr 4; Fc := C * 4 + 3;
      End;
    End;
    If C < 0 Then Fc := -1;
    If (C >= 0) And (C < MCells) Then
    Begin
      Tex := MTex[C];
      If MKind[Prev] = MK_DOOR Then Tex := T_JAMB
      Else If MPaint[Fc] <> 0 Then Tex := NTex + MPaint[Fc] - 1;
    End;
  End;
  ZB[X] := T;
  { lumiere du mur : celle de la case d'ou vient le rayon }
  Lb := MLight[Prev];
  If PNightT > 0 Then L := 15 Else L := Lb - T Div FogDiv;
  If Side = 1 Then Dec(L);
  If L < 0 Then L := 0;
  If L > 15 Then L := 15;
  Lh := FxR * 1024 Div T;
  If Lh > 30000 Then Lh := 30000;
  Top := (RH - Lh) Div 2;
  Bot := Top + Lh - 1;
  Y0 := MaxI(0, Top); Y1 := MinI(RH - 1, Bot);
  ColTop[X] := Y0; ColBot[X] := Y1;
  If Hit <> 0 Then
  Begin
    WcVs := (64 Shl 16) Div MaxI(1, Lh);
    WcV := (Y0 - Top) * WcVs;
    WcBase := Tex * 4096 + (U And 63) * 64;
    WcL := L * 256;
    WallCol(X, Y0, Y1);
  End;
  { sol et plafond }
  FcRdx := Rdx; FcRdy := Rdy;
  FloorCol(X, Y1);
End;

{ ---- sprites ---- }

Procedure AddSpr(D, K, I : LongInt); Register;
Begin
  If SlN >= MaxSprL Then Exit;
  SlD[SlN] := D; SlK[SlN] := K; SlI[SlN] := I;
  Inc(SlN);
End;

{ image d'un Smiling selon son etat }
Function ActorFrame(A : LongInt) : LongInt; Register;
Var F, P, T : LongInt;
Begin
  T := AcT[A];
  P := (APhase[A] Div 5) And 1;
  Case AState[A] Of
    S_DEAD : If ADeadT[A] < 8 Then F := AF_FALL Else If (ADeadT[A] Div 16) And 1 = 0 Then F := AF_DOWN Else F := AF_DOWN2;
    S_PAIN : F := AF_PAIN;
    S_ATTACK : F := AF_ATTACK;
    S_RETREAT : F := AF_SCARED + P;
    S_IDLE : If (APhase[A] Mod 90) < 14 Then F := AF_LAUGH Else F := 0;
    S_ALERT : F := AF_LAUGH;
  Else
    Begin
      If AHp[A] * 4 > AMaxHp[A] * 3 Then F := AF_WALK + P
      Else If AHp[A] * 2 > AMaxHp[A] Then F := AF_WORRY + P
      Else F := AF_SCARED + P;
    End;
  End;
  ActorFrame := T * NAF + F;
End;

{ dessine l'image F (centre X du monde Lat/Depth deja calcule) }
Procedure DrawSprite(F, Sx, Depth, Wh, Z, Light, Act : LongInt);
Var H, W, X0, Y0, X1, Y1, X, Y, Us, Vs, U, V, Sw, Sh, B, C, L, Yf, Idx, Mb, Mv, Ye, K : LongInt;
    MRow : Array[0..255] Of LongInt;   { rangee du masque (x 32) de chaque rangee de l'image }
Begin
  If (F < 0) Or (F >= SF_TOTAL) Then Exit;
  Sw := SprW[F]; Sh := SprH[F];
  If Sw = 0 Then Exit;
  H := FxR * Wh Div Depth;
  If H < 2 Then Exit;
  If H > 4000 Then Exit;
  W := H * Sw Div Sh;
  Yf := RH Div 2 + FxR * (512 - Z) Div Depth;
  Y0 := Yf - H; X0 := Sx - W Div 2;
  X1 := X0 + W - 1; Y1 := Yf - 1;
  If (X1 < 0) Or (X0 >= RW) Or (Y1 < 0) Or (Y0 >= RH) Then Exit;
  Us := (Sw Shl 16) Div W; Vs := (Sh Shl 16) Div H;
  If PNightT > 0 Then L := 15 Else L := Light - Depth Div FogDiv;
  L := Clamp(L, 1, 15) * 256;
  If (Act >= 0) And (Sh <= 256) Then
    For K := 0 To Sh - 1 Do MRow[K] := (K * 32 Div Sh) * 32;
  Ye := MinI(RH - 1, Y1);
  For X := MaxI(0, X0) To MinI(RW - 1, X1) Do
  Begin
    If Depth >= ZB[X] Then Continue;
    U := ((X - X0) * Us) Shr 16;
    If U >= Sw Then U := Sw - 1;
    B := SprOfs[F] + U * Sh;
    Mb := -1;
    If Act >= 0 Then Mb := Act * 1024 + U * 32 Div Sw;
    Y := MaxI(0, Y0);
    V := (Y - Y0) * Vs;
    Idx := Y * RW + X;
    While Y <= Ye Do
    Begin
      C := Spr[B + (V Shr 16)];
      If C <> 0 Then
      Begin
        If (Mb >= 0) And (C <> C_OUT) Then
        Begin
          If Sh <= 256 Then Mv := AMask[Mb + MRow[V Shr 16]]
          Else Mv := AMask[Mb + ((V Shr 16) * 32 Div Sh) * 32];
          If Mv <> 0 Then C := Mv;
        End;
        VB[Idx] := LTab[L + C];
      End;
      V := V + Vs;
      Inc(Y);
      Idx := Idx + RW;
    End;
  End;
End;

{ bille de peinture : disque ombre }
Procedure DrawBall(Sx, Depth, R, Z, Hue : LongInt);
Var Rp, Yc, X, Y, Dx, Dy, C : LongInt;
Begin
  Rp := FxR * R Div Depth;
  If Rp < 1 Then Rp := 1;
  If Rp > 200 Then Exit;
  Yc := RH Div 2 + FxR * (512 - Z) Div Depth;
  For X := MaxI(0, Sx - Rp) To MinI(RW - 1, Sx + Rp) Do
  Begin
    If Depth >= ZB[X] Then Continue;
    Dx := X - Sx;
    For Y := MaxI(0, Yc - Rp) To MinI(RH - 1, Yc + Rp) Do
    Begin
      Dy := Y - Yc;
      If Dx * Dx + Dy * Dy <= Rp * Rp Then
      Begin
        If (Dx + Rp Div 3) * (Dx + Rp Div 3) + (Dy + Rp Div 3) * (Dy + Rp Div 3) * 1 < (Rp * Rp) Div 5 Then C := CHue(Hue, 15)
        Else If Dx * Dx + Dy * Dy > (Rp * Rp) * 3 Div 4 Then C := CHue(Hue, 8)
        Else C := CHue(Hue, 12);
        VB[Y * RW + X] := C;
      End;
    End;
  End;
End;

Procedure Project(Wx, Wy : LongInt; Var Sx, Depth : LongInt);
Var Dx, Dy, Lat : LongInt;
Begin
  Dx := Wx - PX; Dy := Wy - PY;
  Depth := (Dx * CosP + Dy * SinP) Div 16384;
  Lat := (Dy * CosP - Dx * SinP) Div 16384;
  If Depth < 64 Then
  Begin
    Depth := 0;
    Exit;
  End;
  Sx := RW Div 2 + FxR * Lat Div Depth;
End;

Procedure DrawSprites;
Var K, J, D, Sx, I, T, Tk, Ti, L, F, Z, Wh : LongInt;
Begin
  SlN := 0;
  For I := 0 To NAct - 1 Do
  Begin
    Project(AcX[I], AcY[I], Sx, D);
    If (D > 0) And (D < 40000) And (Sx > -RW) And (Sx < RW * 2) Then AddSpr(D, 0, I);
  End;
  For I := 0 To NItem - 1 Do
    If IAlive[I] <> 0 Then
    Begin
      Project(IX[I], IY[I], Sx, D);
      If (D > 0) And (D < 30000) And (Sx > -RW) And (Sx < RW * 2) Then AddSpr(D, 1, I);
    End;
  For I := 0 To NDec - 1 Do
  Begin
    Project(DcX[I], DcY[I], Sx, D);
    If (D > 0) And (D < 40000) And (Sx > -RW) And (Sx < RW * 2) Then AddSpr(D, 2, I);
  End;
  For I := 0 To NProj - 1 Do
    If BLife[I] > 0 Then
    Begin
      Project(BX[I], BY[I], Sx, D);
      If (D > 0) And (D < 30000) Then AddSpr(D, 3, I);
    End;
  For I := 0 To MaxPart - 1 Do
    If QLife[I] > 0 Then
    Begin
      Project(QX[I], QY[I], Sx, D);
      If (D > 0) And (D < 20000) Then AddSpr(D, 4, I);
    End;
  { du plus loin au plus proche (tri par insertion) }
  For K := 1 To SlN - 1 Do
  Begin
    D := SlD[K]; Tk := SlK[K]; Ti := SlI[K];
    J := K - 1;
    While (J >= 0) And (SlD[J] < D) Do
    Begin
      SlD[J + 1] := SlD[J]; SlK[J + 1] := SlK[J]; SlI[J + 1] := SlI[J];
      Dec(J);
    End;
    SlD[J + 1] := D; SlK[J + 1] := Tk; SlI[J + 1] := Ti;
  End;
  For K := 0 To SlN - 1 Do
  Begin
    I := SlI[K];
    Case SlK[K] Of
      0 : Begin
            Project(AcX[I], AcY[I], Sx, D);
            T := AcT[I];
            L := MLight[(AcY[I] Shr 10) * 64 + (AcX[I] Shr 10)];
            Wh := ATHt[T] * ASize[I] Div 100;
            If T = AT_KING Then Wh := Wh * 3 Div 2;
            Z := AcZ[I];
            If (T = AT_FLY) And (AState[I] <> S_DEAD) Then Z := Z + SinA(APhase[I] * 80) * 60 Div 16384;
            If (AState[I] = S_DEAD) Then Z := 0;
            If (AState[I] = S_PAIN) Or (ASlow[I] > 0) Or (AGlue[I] > 0) Then;
            DrawSprite(ActorFrame(I), Sx, D, Wh, Z, L, I);
          End;
      1 : Begin
            Project(IX[I], IY[I], Sx, D);
            L := MLight[(IY[I] Shr 10) * 64 + (IX[I] Shr 10)] + 1;
            Z := 0;
            If (IKind[I] >= IT_KEYR) Or (IKind[I] = IT_STAR) Then Z := 40 + SinA(LevTicks * 60 + I * 300) * 40 Div 16384;
            DrawSprite(SF_ITEM + IKind[I], Sx, D, 380, Z, L, -1);
          End;
      2 : Begin
            Project(DcX[I], DcY[I], Sx, D);
            T := DcKind[I];
            L := MLight[(DcY[I] Shr 10) * 64 + (DcX[I] Shr 10)];
            If (T = DK_LAMP) Or (T = DK_BRAZ) Or (T = DK_TORCH) Or (T = DK_VAT) Then L := 15;
            F := SF_DECO + T * 2 + ((LevTicks Div 10 + I) And 1);
            DrawSprite(F, Sx, D, DecoH[T], 0, L, -1);
          End;
      3 : Begin
            Project(BX[I], BY[I], Sx, D);
            T := BHue[I];
            If T < 0 Then T := MultiHue[(LevTicks + I) Mod 7];
            Case BKind[I] Of
              PK_GREN : DrawBall(Sx, D, 110, BZ[I], T);
              PK_APO : DrawBall(Sx, D, 170, BZ[I], T);
              PK_KING : DrawBall(Sx, D, 130, BZ[I], T);
              PK_SPIT : DrawBall(Sx, D, 100, BZ[I], T);
              PK_LIQ : DrawBall(Sx, D, 70, BZ[I], T);
            Else
              DrawBall(Sx, D, 55, BZ[I], T);
            End;
          End;
      4 : Begin
            Project(QX[I], QY[I], Sx, D);
            DrawBall(Sx, D, 28, QZ[I], QHue[I]);
          End;
    End;
  End;
End;

{ ---- arme, viseur, teintes ---- }

Var
  WpSyT : Array[0..MaxVH - 1] Of LongInt;   { rangee de l'image de l'arme de chaque ligne de la vue }
  WpYs, WpYe : LongInt;                     { lignes de la vue ou l'arme est dessinee }

{ une colonne de l'arme : rangees WpSyT de la colonne B de l'image, a
  partir du point Idx de la vue (routine a part : ses variables ont les
  registres) }
Procedure WeapCol(B, Idx : LongInt); Register;
Var Y, C : LongInt;
Begin
  For Y := WpYs To WpYe Do
  Begin
    C := Spr[B + WpSyT[Y]];
    If C <> 0 Then VB[Idx] := C;
    Idx := Idx + RW;
  End;
End;

Procedure DrawWeaponView;
Var F, W, H, X0, Y0, X, Y, Sx, Sy, Bob, Dip, Num, Den, Sw, Sh, B, Ye, Ys : LongInt;
Begin
  If (PDead <> 0) Or (CurW < 1) Then Exit;
  F := SF_WEAP + (CurW - 1) * 2;
  If WFireT > 0 Then F := F + 1;
  Sw := SprW[F]; Sh := SprH[F];
  If Sw = 0 Then Exit;
  Num := RW * 5; Den := 320 * 4;
  W := Sw * Num Div Den; H := Sh * Num Div Den;
  Bob := 0;
  If PMoving <> 0 Then Bob := SinA(PBob * 8) * RW Div 16384 Div 40;
  Dip := 0;
  If WSwitchT > 0 Then Dip := (6 - AbsI(WSwitchT - 6)) * H Div 7;
  If WReloadT > 0 Then Dip := MaxI(Dip, H Div 5);
  If (WFireT > 0) And (CurW > 1) Then Dip := Dip - RH Div 60;
  X0 := RW Div 2 - W Div 2 + AbsI(Bob) + RW Div 16;
  Y0 := RH - H + AbsI(Bob) Div 2 + Dip + RH Div 40;
  { lignes Ys..Ye : celles ou la rangee de l'image reste dans l'image
    (la boucle d'avant s'arretait a la premiere rangee >= Sh) }
  Ys := MaxI(0, Y0);
  Ye := Ys - 1;
  For Y := Ys To RH - 1 Do
  Begin
    Sy := (Y - Y0) * Den Div Num;
    If Sy >= Sh Then Break;
    WpSyT[Y] := Sy;
    Ye := Y;
  End;
  WpYs := Ys; WpYe := Ye;
  For X := MaxI(0, X0) To MinI(RW - 1, X0 + W - 1) Do
  Begin
    Sx := (X - X0) * Den Div Num;
    If Sx >= Sw Then Sx := Sw - 1;
    B := SprOfs[F] + Sx * Sh;
    WeapCol(B, Ys * RW + X);
  End;
End;

Procedure DrawCross;
Var Cx, Cy, K : LongInt;
Begin
  Cx := RW Div 2; Cy := RH Div 2;
  For K := 2 To 4 Do
  Begin
    VB[Cy * RW + Cx - K] := C_WHITE; VB[Cy * RW + Cx + K] := C_WHITE;
    VB[(Cy - K) * RW + Cx] := C_WHITE; VB[(Cy + K) * RW + Cx] := C_WHITE;
  End;
End;

{ teinte de l'ecran : rouge (coup), jaune (objet), or (invincible), vert (lunettes) }
Procedure TintView;
Var N, K, Ph, X, Y, S : LongInt;
Begin
  N := RW * RH;
  If PNightT > 0 Then
    For K := 0 To N - 1 Do VB[K] := TintG[VB[K]];
  S := 0;
  If PHurtT > 0 Then S := 1
  Else If PPickT > 0 Then S := 2
  Else If (PInvT > 0) And ((PInvT > 90) Or ((PInvT Div 6) And 1 = 0)) Then S := 3;
  If S <> 0 Then
  Begin
    Ph := LevTicks And 1;
    For Y := 0 To RH - 1 Do
    Begin
      K := Y * RW + ((Y + Ph) And 1);
      For X := 0 To RW Div 2 - 1 Do
      Begin
        Case S Of
          1 : VB[K] := TintR[VB[K]];
          2 : VB[K] := TintY[VB[K]];
        Else
          VB[K] := TintY[VB[K]];
        End;
        K := K + 2;
      End;
    End;
  End;
  { fondu de l'ascenseur ou de la mort }
  K := 0;
  If LiftT > 0 Then K := 15 - AbsI(15 - LiftT);
  If PDead <> 0 Then K := MinI(10, PDeadT Div 3);
  If K > 0 Then
  Begin
    K := Clamp(15 - K, 0, 15) * 256;
    For X := 0 To N - 1 Do VB[X] := LTab[K + VB[X]];
  End;
End;

{ copie de la vue dans l'image de la fenetre (doublee en detail bas) }
Procedure PresentView;
Var Y, X, S, D, C : LongInt;
Begin
  If DetS = 1 Then
  Begin
    For Y := 0 To VH - 1 Do Move(VB[Y * RW], Fb[(BH - 1 - (VY0 + Y)) * BW + VX0], VW);
  End
  Else
    For Y := 0 To VH - 1 Do
    Begin
      S := (Y Shr 1) * RW;
      D := (BH - 1 - (VY0 + Y)) * BW + VX0;
      For X := 0 To RW - 1 Do
      Begin
        C := VB[S + X];
        Fb[D] := C; Fb[D + 1] := C;
        D := D + 2;
      End;
    End;
End;

Procedure RenderView;
Var X : LongInt;
Begin
  CosP := CosA(PA); SinP := SinA(PA);
  HazFrame := (LevTicks Div 8) And 3;
  For X := 0 To RW - 1 Do
  Begin
    CastColumn(X);
    If X = RW Div 2 Then SampleMods;
  End;
  DrawSprites;
  DrawWeaponView;
  If PDead = 0 Then DrawCross;
  TintView;
  PresentView;
End;
{ ==================================================================== }
{ Barre d'etat, carte, ecrans (titre, fin de niveau, histoire, fiches)   }
{ ==================================================================== }

Const
  NTitleItem = 8;
  TitleItem : Array[0..NTitleItem - 1] Of String[24] = ('Nouvelle partie', 'Reprendre la partie', 'Charger une partie',
    'Sauvegarder la partie', 'Options', 'Meilleurs scores', 'Aide', 'Quitter');
  C_DIG = 3 * 16 + 13;                         { chiffres rouges de la barre d'etat }

Var
  HudSig, HudDirty, TitleSel, InfoPage, ViewBorderDone, SnowPh : LongInt;
  TitleY0 : LongInt;

Function Pct(A, B : LongInt) : LongInt; Register;
Begin
  If B <= 0 Then Pct := 100 Else Pct := A * 100 Div B;
End;

Function TimeStr(Steps : LongInt) : String;
Var S : LongInt;
Begin
  S := Steps * StepMs Div 1000;
  TimeStr := IStr(S Div 60) + ':' + IStr2(S Mod 60);
End;

{ ---- barre d'etat (en bas, style des panneaux d'OS/2) ---- }

Procedure HudBox(X1, X2 : LongInt; Lab : String);
Begin
  Panel(X1, HudY + 1, X2, BH - 2, False);
  FbSmall(X1 + (X2 - X1 + 1 - Length(Lab) * 7) Div 2, HudY + 4, Lab, C_BLACK);
  Rect(X1 + 4, HudY + 14, X2 - 4, BH - 6, C_BLACK);
  Bevel(X1 + 3, HudY + 13, X2 - 3, BH - 5, C_OS2D, C_WHITE);
End;

Function FaceIndex : LongInt;
Var Lv, Lk : LongInt;
Begin
  If PDead <> 0 Then
  Begin
    FaceIndex := 25;
    Exit;
  End;
  If (PInvT > 0) Or (GodMode <> 0) Then
  Begin
    FaceIndex := 26;
    Exit;
  End;
  If PHp > 80 Then Lv := 0 Else If PHp > 60 Then Lv := 1 Else If PHp > 40 Then Lv := 2 Else If PHp > 20 Then Lv := 3 Else Lv := 4;
  Lk := 0;
  If PGrinT > 0 Then Lk := 4;
  If PLookT > 0 Then Lk := PHurtLook
  Else If (Lk = 0) Then
    Case (LevTicks Div 60) Mod 6 Of
      2 : Lk := 1;
      4 : Lk := 2;
    End;
  FaceIndex := Lv * 5 + Lk;
End;

Function HudSignature : LongInt;
Var S, K : LongInt;
Begin
  S := PHp * 7 + PArm * 131 + CurW * 3001 + WClip[CurW] * 17 + Am[WAmmo[CurW]] * 37 + PKeys * 9001 + FaceIndex * 5113 + PCol * 77 +
    PColN[PCol] * 3;
  For K := 1 To NWeap Do S := S + PWeap[K] * K * 100003;
  S := S + Score * 13 + Ord(WantW <> 0) + AmMul * 999;
  HudSignature := S;
End;

Procedure DrawHud;
Var S, Lab : String;
    K, X, C, A : LongInt;
Begin
  Rect(0, HudY, BW - 1, BH - 1, C_OS2);
  Rect(0, HudY, BW - 1, HudY, C_WHITE);
  { sante }
  HudBox(2, 112, 'SANT'#144);
  S := IStr(PHp) + '%';
  If PHp <= 25 Then C := CHue(H_RED, 15) Else C := C_DIG;
  FbText(57 - Length(S) * 8, HudY + 15, S, C, 2);
  { armure }
  HudBox(115, 222, 'ARMURE');
  S := IStr(PArm) + '%';
  If PArmT = 2 Then C := CHue(H_VIO, 14) Else C := CHue(H_BLUE, 14);
  FbText(168 - Length(S) * 8, HudY + 15, S, C, 2);
  { visage }
  Panel(225, HudY + 1, 268, BH - 2, True);
  Rect(227, HudY + 3, 266, BH - 4, CHue(H_BLUE, 3));
  SprBlit(SF_FACE + FaceIndex, 229, HudY + 4, 1, 1);
  { munitions }
  A := WAmmo[CurW];
  { l'etiquette nomme la munition de l'arme (billes, cartouches...) }
  If CurW = 1 Then HudBox(271, 404, 'MUNITIONS')
  Else
  Begin
    Lab := AmName[A];
    For K := 1 To Length(Lab) Do Lab[K] := UpCase(Lab[K]);
    If Length(Lab) > 6 Then HudBox(271, 404, Lab) Else HudBox(271, 404, 'MUNITIONS : ' + Lab);
  End;
  If CurW = 1 Then S := '--'
  Else If WMag[CurW] > 0 Then S := IStr(WClip[CurW]) + '/' + IStr(Am[A])
  Else S := IStr(Am[A]);
  If Length(S) > 7 Then FbText(337 - Length(S) * 4, HudY + 22, S, C_DIG, 1)
  Else FbText(337 - Length(S) * 8, HudY + 15, S, C_DIG, 2);
  { armes }
  HudBox(407, 500, 'ARMES');
  For K := 1 To NWeap Do
  Begin
    X := 413 + ((K - 1) Mod 4) * 21;
    If K <= 4 Then C := HudY + 15 Else C := HudY + 30;
    If K = CurW Then Rect(X - 2, C - 1, X + 13, C + 13, CHue(H_YEL, 5));
    If PWeap[K] <> 0 Then FbText(X + 2, C - 2, IStr(K), CHue(H_YEL, 14), 1)
    Else FbText(X + 2, C - 2, IStr(K), CHue(H_GRAY, 5), 1);
  End;
  { cles, couleur, score }
  Panel(503, HudY + 1, BW - 3, BH - 2, False);
  FbSmall(510, HudY + 4, 'CL'#144'S', C_BLACK);
  For K := 1 To 3 Do
  Begin
    Rect(507 + (K - 1) * 19, HudY + 13, 522 + (K - 1) * 19, HudY + 28, C_OS2D);
    If (PKeys And (1 Shl K)) <> 0 Then SprBlit(SF_ITEM + IT_KEYR + K - 1, 507 + (K - 1) * 19, HudY + 13, 1, 2);
  End;
  { couleur de la peinture }
  Rect(570, HudY + 13, 616, HudY + 28, C_BLACK);
  If PCol = PC_MULTI Then
  Begin
    For K := 0 To 6 Do Rect(572 + K * 6, HudY + 15, 576 + K * 6, HudY + 26, CHue(MultiHue[K], 11));
  End
  Else
  Begin
    Rect(572, HudY + 15, 590, HudY + 26, CHue(PCHue[PCol], 11));
    FbSmall(593, HudY + 17, IStr(PColN[PCol]), C_WHITE);
  End;
  FbSmall(510, HudY + 34, 'SCORE ' + IStr(Score), C_BLACK);
  If AmMul > 1 Then FbSmall(570, HudY + 4, 'SAC', CHue(H_BRN, 6));
End;

{ ---- carte (Tab) ---- }

Procedure DrawMap;
Var X, Y, C, Sx, Sy, Cs, Col, K, X0, Y0, A : LongInt;
    Known : Boolean;
Begin
  Rect(0, 0, BW - 1, VAH - 1, CHue(H_BLUE, 1));
  Cs := 6;
  X0 := (BW - GW * 10 * Cs) Div 2 - GOx * Cs; Y0 := (VAH - GH * 10 * Cs) Div 2 - GOy * Cs;
  For Y := GOy To GOy + GH * 10 Do
    For X := GOx To GOx + GW * 10 Do
    Begin
      C := Y * 64 + X;
      Known := ((MFlag[C] And MF_KNOWN) <> 0) Or (PMapOn <> 0);
      If Not Known Then Continue;
      Sx := X0 + X * Cs; Sy := Y0 + Y * Cs;
      Col := -1;
      Case MKind[C] Of
        MK_EMPTY : If (MFlag[C] And MF_HAZ) <> 0 Then Col := CHue(H_GLOW, 6)
                   Else If (MFlag[C] And MF_LIFT) <> 0 Then Col := CHue(H_YEL, 8)
                   Else If (MFlag[C] And MF_KNOWN) <> 0 Then Col := CHue(H_GRAY, 4)
                   Else Col := CHue(H_GRAY, 2);
        MK_DOOR : Case DLock[MDoor[C] - 1] Of
                    DL_RED : Col := CHue(H_RED, 12);
                    DL_BLUE : Col := CHue(H_BLUE, 13);
                    DL_YELLOW : Col := CHue(H_YEL, 13);
                    DL_BOSS : Col := CHue(H_VIO, 13);
                  Else
                    Col := CHue(H_BRN, 11);
                  End;
        MK_EXIT : Col := CHue(H_GRN, 14);
        MK_SEXIT : If (MFlag[C] And MF_KNOWN) <> 0 Then Col := CHue(H_VIO, 14) Else Col := CHue(H_GRAY, 9);
        MK_SWITCH : Col := CHue(H_ORA, 13);
        MK_MACHINE : Col := CHue(H_YEL, 15);
      Else
        Begin
          { mur : seulement s'il borde une case libre connue }
          A := 0;
          For K := 0 To 3 Do
            Case K Of
              0 : If (MKind[CellOf(X - 1, Y)] = MK_EMPTY) Then A := 1;
              1 : If (MKind[CellOf(X + 1, Y)] = MK_EMPTY) Then A := 1;
              2 : If (MKind[CellOf(X, Y - 1)] = MK_EMPTY) Then A := 1;
              3 : If (MKind[CellOf(X, Y + 1)] = MK_EMPTY) Then A := 1;
            End;
          If A <> 0 Then Col := CHue(H_STEEL, 10);
        End;
      End;
      If Col >= 0 Then Rect(Sx, Sy, Sx + Cs - 1, Sy + Cs - 1, Col);
    End;
  { cles connues }
  For K := 0 To NItem - 1 Do
    If (IAlive[K] <> 0) And (IKind[K] >= IT_KEYR) And (IKind[K] <= IT_KEYY) Then
    Begin
      C := (IY[K] Shr 10) * 64 + (IX[K] Shr 10);
      If ((MFlag[C] And MF_KNOWN) <> 0) Or (PMapOn <> 0) Then
        FDisc(X0 + (IX[K] * Cs) Div FU, Y0 + (IY[K] * Cs) Div FU, 2, CHue(H_RED + (IKind[K] - IT_KEYR) * 3, 14));
    End;
  { joueur : fleche }
  Sx := X0 + PX * Cs Div FU; Sy := Y0 + PY * Cs Div FU;
  DLine(Sx, Sy, Sx + CosA(PA) * 9 Div 16384, Sy + SinA(PA) * 9 Div 16384, CHue(H_YEL, 15));
  FDisc(Sx, Sy, 2, CHue(H_YEL, 15));
  FbTextSh(8, 6, 'Carte : ' + LevName[CurLev Mod 27], C_WHITE, 1);
  If CurLev >= 27 Then FbTextSh(8, 6, 'Carte : ar'#138'ne de survie        ', C_WHITE, 1);
  FbSmallSh(8, VAH - 14, 'Tab : revenir au jeu   vert : sortie   orange : interrupteur', CHue(H_GRAY, 12));
End;

{ ---- fond de la zone de la vue (quand la vue est plus petite) ---- }
Procedure DrawViewBorder;
Var X, Y : LongInt;
Begin
  For Y := 0 To VAH - 1 Do
    For X := 0 To BW - 1 Do
      If ((X + Y) Mod 8 < 2) Then Pix(X, Y, CHue(H_E1, 5)) Else Pix(X, Y, CHue(H_E1, 3));
  If (VW < BW) Or (VH < VAH) Then Bevel(VX0 - 2, VY0 - 2, VX0 + VW + 1, VY0 + VH + 1, C_OS2D, C_WHITE);
  ViewBorderDone := 1;
End;

{ textes par-dessus la vue (dans l'image de la fenetre) }
Procedure DrawOverlay;
Var Y, K, N, I : LongInt;
    S : String;
Begin
  If MsgT > 0 Then
  Begin
    { message en haut de la vue, sur deux lignes si la vue est etroite }
    N := (VW - 12) Div 8;
    If Length(MsgS) <= N Then FbTextSh(VX0 + 6, VY0 + 4, MsgS, MsgC, 1)
    Else
    Begin
      I := N + 1;
      While (I > 1) And (MsgS[I] <> ' ') Do Dec(I);
      If I <= 1 Then I := N + 1;
      FbTextSh(VX0 + 6, VY0 + 4, Copy(MsgS, 1, I - 1), MsgC, 1);
      FbTextSh(VX0 + 6, VY0 + 21, Copy(MsgS, I + 1, N), MsgC, 1);
    End;
  End;
  { objets actifs }
  Y := VY0 + 4;
  S := '';
  If PInvT > 0 Then S := S + ' Etoile ' + IStr(PInvT Div SPS);
  If PInvisT > 0 Then S := S + ' Bonnet ' + IStr(PInvisT Div SPS);
  If PSpeedT > 0 Then S := S + ' Sucre ' + IStr(PSpeedT Div SPS);
  If PNightT > 0 Then S := S + ' Lunettes ' + IStr(PNightT Div SPS);
  If PBootsT > 0 Then S := S + ' Bottes ' + IStr(PBootsT Div SPS);
  If PSlowT > 0 Then S := S + ' Gel'#130'e !';
  If S <> '' Then FbSmallSh(VX0 + VW - 4 - Length(S) * 7, VY0 + VH - 12, S, CHue(H_YEL, 14));
  If GMode = GM_TIME Then
  Begin
    K := (TimeLimit - LevTicks);
    If K < 0 Then K := 0;
    FbTextSh(VX0 + VW - 60, Y + 18, TimeStr(K), CHue(H_ORA, 14), 1);
  End;
  If GMode = GM_SURV Then FbTextSh(VX0 + VW - 90, Y + 18, 'Vague ' + IStr(Wave), CHue(H_ORA, 14), 1);
  If GMode = GM_CLEAN Then FbSmallSh(VX0 + VW - 120, Y + 20, 'Smilings ' + IStr(Kills) + '/' + IStr(TotalEn), CHue(H_GRN, 14));
  If Paused <> 0 Then
  Begin
    FbOutline(BW Div 2 - 40, VAH Div 2 - 32, 'PAUSE', CHue(H_YEL, 14), 2);
    FbCenter(BW Div 2, VAH Div 2 + 8, 'P, Menu ou Echap', C_WHITE, 1);
  End;
  If (PDead <> 0) And (PDeadT > 20) Then
  Begin
    DimRect(VX0 + VW Div 8, VY0 + VH Div 2 - 46, VX0 + VW - VW Div 8, VY0 + VH Div 2 + 54);
    FbCenter(BW Div 2, VY0 + VH Div 2 - 38, 'Le p'#138're No'#137'l s''effondre...', CHue(H_RED, 14), 1);
    FbCenter(BW Div 2, VY0 + VH Div 2 - 16, 'Entr'#130'e / A : recharger la partie', C_WHITE, 1);
    FbCenter(BW Div 2, VY0 + VH Div 2 + 4, 'R / X : recommencer le niveau', C_WHITE, 1);
    FbCenter(BW Div 2, VY0 + VH Div 2 + 24, 'Echap / B : menu principal', C_WHITE, 1);
  End;
End;

{ ---- fond de neige (ecrans) ---- }
Procedure SnowBack(H1 : LongInt);
Var Y, X, K : LongInt;
Begin
  For Y := 0 To H1 - 1 Do Rect(0, Y, BW - 1, Y, CHue(H_BLUE, 1 + Y * 5 Div H1));
  For K := 0 To 120 Do
  Begin
    X := Hash(K, 1, 33) * BW Div 256 + Hash(K, 2, 33) Mod 3;
    Y := (Hash(K, 3, 33) * H1 Div 256 + SnowPh * (1 + K Mod 3)) Mod H1;
    Pix(X, Y, C_WHITE);
    If K Mod 3 = 0 Then Pix(X + 1, Y, CHue(H_GRAY, 12));
  End;
  { sol enneige }
  For X := 0 To BW - 1 Do
    Rect(X, H1 - 18 - SinA(X * 24) * 6 Div 16384, X, H1 - 1, CHue(H_GRAY, 14 - (X Div 7) Mod 2));
End;

Procedure DrawTitle;
Var K, Y, C, X : LongInt;
Begin
  SnowBack(BH);
  FbOutline(BW Div 2 - 25 * 8 + 1, 14, 'L''Apocalypse des Smilings', CHue(H_YEL, 13), 2);
  FbCenter(BW Div 2, 52, 'Quand le sourire devient une menace...', CHue(H_PINK, 14), 1);
  SprBlit(SF_SANTA, 20, 140, 3, 2);
  { une troupe de Smilings }
  SprBlit(AT_KING * NAF + AF_LAUGH, 470, 120, 1, 1);
  SprBlit(AT_ORD * NAF + 0, 440, 232, 1, 1);
  SprBlit(AT_FUR * NAF + 1, 500, 236, 1, 1);
  SprBlit(AT_SPIT * NAF + 0, 556, 230, 1, 1);
  SprBlit(AT_FLY * NAF + 1, 400, 160, 1, 1);
  SprBlit(AT_MULT * NAF + AF_LAUGH, 560, 150, 1, 1);
  SprBlit(AT_ARM * NAF + 0, 420, 300, 1, 1);
  SprBlit(AT_ORD * NAF + AF_DOWN, 520, 320, 1, 1);
  { menu }
  TitleY0 := 96;
  Panel(BW Div 2 - 110, TitleY0 - 8, BW Div 2 + 110, TitleY0 + NTitleItem * 24 + 6, False);
  For K := 0 To NTitleItem - 1 Do
  Begin
    Y := TitleY0 + K * 24;
    If ((K = 1) Or (K = 3)) And (GameOn = 0) Then C := C_OS2D Else C := C_BLACK;
    If K = TitleSel Then
    Begin
      Rect(BW Div 2 - 104, Y - 2, BW Div 2 + 104, Y + 18, CHue(H_BLUE, 8));
      C := C_WHITE;
    End;
    FbText(BW Div 2 - Length(TitleItem[K]) * 4, Y, TitleItem[K], C, 1);
  End;
  DimRect(0, BH - 44, BW - 1, BH - 1);
  FbCenter(BW Div 2, BH - 41, 'Fl'#138'ches / Entr'#130'e, souris ou manette   -   F1 : aide', C_WHITE, 1);
  FbCenter(BW Div 2, BH - 21, 'OS2-Zero  -  Gladir.com  -  2026', CHue(H_YEL, 13), 1);
  X := 0;
  If X = 0 Then;
End;

Function NextLevName : String;
Begin
  If NextLev < 0 Then NextLevName := 'fin de la campagne'
  Else NextLevName := LevName[NextLev];
End;

Procedure DrawInter;
Var Y, Cx : LongInt;
Begin
  SnowBack(BH);
  Cx := BW Div 2;
  Panel(70, 30, BW - 70, BH - 30, False);
  Rect(76, 36, BW - 76, BH - 36, CHue(H_E1, 2));
  If CurLev >= 27 Then FbCenter(Cx, 46, 'Ar'#138'ne de survie', CHue(H_YEL, 14), 1)
  Else FbCenter(Cx, 46, IStr(CurLev Div 9 + 1) + '-' + IStr(CurLev Mod 9 + 1) + '  ' + LevName[CurLev], CHue(H_YEL, 14), 1);
  If ExitKind = EX_TIMEOUT Then FbOutline(Cx - 13 * 8, 70, 'TEMPS ECOULE', CHue(H_RED, 13), 2)
  Else FbOutline(Cx - 17 * 8, 70, 'MISSION ACCOMPLIE', CHue(H_GRN, 14), 2);
  Y := 120;
  FbTextSh(130, Y, 'Smilings neutralis'#130's', C_WHITE, 1); FbTextSh(420, Y, IStr(Pct(Kills, TotalEn)) + ' %', CHue(H_YEL, 14), 1);
  Y := Y + 22;
  FbTextSh(130, Y, 'Objets ramass'#130's', C_WHITE, 1); FbTextSh(420, Y, IStr(Pct(Items, TotalIt)) + ' %', CHue(H_YEL, 14), 1);
  Y := Y + 22;
  FbTextSh(130, Y, 'Secrets trouv'#130's', C_WHITE, 1); FbTextSh(420, Y, IStr(Pct(Secrets, NSecret)) + ' %', CHue(H_YEL, 14), 1);
  Y := Y + 22;
  FbTextSh(130, Y, 'Temps', C_WHITE, 1); FbTextSh(420, Y, TimeStr(LevTicks), CHue(H_YEL, 14), 1);
  Y := Y + 22;
  FbTextSh(130, Y, 'Temps de r'#130'f'#130'rence', C_WHITE, 1); FbTextSh(420, Y, TimeStr(ParTime), CHue(H_YEL, 14), 1);
  Y := Y + 22;
  FbTextSh(130, Y, 'Score du niveau', C_WHITE, 1); FbTextSh(420, Y, IStr(LevScore), CHue(H_YEL, 14), 1);
  Y := Y + 22;
  FbTextSh(130, Y, 'Score total', C_WHITE, 1); FbTextSh(420, Y, IStr(Score), CHue(H_YEL, 15), 1);
  Y := Y + 26;
  If BonusAll > 0 Then FbCenter(Cx, Y, 'Tous les Smilings : +5000', CHue(H_GRN, 14), 1);
  If BonusSec > 0 Then FbCenter(Cx, Y + 16, 'Tous les secrets : +5000', CHue(H_VIO, 15), 1);
  If ExitKind = EX_TIMEOUT Then FbCenter(Cx, BH - 74, 'Le niveau recommence.', C_WHITE, 1)
  Else FbCenter(Cx, BH - 74, 'Prochain niveau : ' + NextLevName, C_WHITE, 1);
  FbCenter(Cx, BH - 54, 'Entr'#130'e, clic ou A : continuer', CHue(H_GRAY, 12), 1);
  SprBlit(SF_FACE + 4, 86, 44, 1, 1);
  SprBlit(AT_ORD * NAF + AF_DOWN, BW - 150, BH - 110, 1, 1);
End;

{ ---- textes de fin d'episode ---- }
Procedure EpText(E : LongInt);
Begin
  LClr;
  Case E Of
    1 : Begin
          LAdd('Le Premier gardien, un Smiling blind'#130' g'#130'ant, s''est assis par terre en pleurant de grosses larmes ');
          LAdd('multicolores. L''usine du bonheur est silencieuse... Mais au fond de l''atelier, le p'#138're No'#137'l ');
          LAdd('d'#130'couvre des tuyaux remplis de gel'#130'e verte qui descendent vers un laboratoire secret : ');
          LAdd('les Smilings ne sont pas fabriqu'#130's ici, ils arrivent d''ailleurs ! ');
          LAdd('Il recharge son pistolet '#133' peinture et descend dans les profondeurs.');
        End;
    2 : Begin
          LAdd('Le Smiling supr'#136'me s''effondre dans une flaque arc-en-ciel. Dans ses carnets de laboratoire, ');
          LAdd('le p'#138're No'#137'l lit enfin la v'#130'rit'#130' : une machine '#133' sourires, cach'#130'e au c'#140'ur du ');
          LAdd('royaume des Smilings, veut rendre le monde entier '#130'ternellement souriant. ');
          LAdd('Plus personne n''aurait le droit d'#136'tre triste, surpris ou simplement songeur le matin de No'#137'l. ');
          LAdd('Le p'#138're No'#137'l enfile son manteau bleu et part pour la forteresse royale.');
        End;
  Else
    Begin
      LAdd('La machine '#133' sourires s''arr'#136'te dans un dernier hoquet joyeux. Le Roi des Smilings, assis sur ');
      LAdd('sa couronne, pleure, puis... rit, puis boude, puis sourit doucement : il d'#130'couvre qu''on peut ');
      LAdd('ressentir toutes les '#130'motions. Les Smilings rentrent chez eux couverts de peinture, ');
      LAdd('et le p'#138're No'#137'l peut enfin distribuer ses cadeaux. Joyeux No'#137'l '#133' tous, ');
      LAdd('souriants ou pas !');
    End;
  End;
End;

Procedure DrawEpEnd;
Var K, Y, I : LongInt;
    S, W : String;
    C : Char;
Begin
  SnowBack(BH);
  Panel(40, 24, BW - 40, BH - 24, False);
  Rect(46, 30, BW - 46, BH - 30, CHue(H_E1, 2));
  If EpEndShow >= 3 Then FbOutline(BW Div 2 - 8 * 8, 40, 'VICTOIRE', CHue(H_YEL, 14), 2)
  Else FbOutline(BW Div 2 - 15 * 8, 40, 'FIN DE L''EPISODE', CHue(H_YEL, 14), 2);
  If (EpEndShow >= 1) And (EpEndShow <= 3) Then FbCenter(BW Div 2, 80, EpName[EpEndShow - 1], C_WHITE, 1);
  EpText(EpEndShow);
  { decoupe du texte, mot par mot (65 caracteres par ligne au plus) }
  WrapN := 0;
  S := ''; W := '';
  For I := 0 To LLen Do
  Begin
    If I < LLen Then C := Chr(LBuf[I]) Else C := ' ';
    If C = ' ' Then
    Begin
      If W <> '' Then
      Begin
        If S = '' Then S := W
        Else If Length(S) + 1 + Length(W) > 65 Then
        Begin
          If WrapN < 40 Then Begin WrapL[WrapN] := S; Inc(WrapN); End;
          S := W;
        End
        Else S := S + ' ' + W;
        W := '';
      End;
    End
    Else If Length(W) < 60 Then W := W + C;
  End;
  If (S <> '') And (WrapN < 40) Then Begin WrapL[WrapN] := S; Inc(WrapN); End;
  Y := 98;
  For K := 0 To WrapN - 1 Do
  Begin
    FbTextSh(56, Y, WrapL[K], C_WHITE, 1);
    Y := Y + 16;
  End;
  SprBlit(SF_SANTA, 60, BH - 190, 1, 1);
  If EpEndShow >= 3 Then
  Begin
    { victoire : le Roi assis pleure... puis sourit, entoure de Smilings }
    SprBlit(AT_KING * NAF + AF_DOWN, 280, BH - 158, 1, 1);
    SprBlit(AT_ORD * NAF + AF_WALK, 400, BH - 126, 1, 1);
    SprBlit(AT_MULT * NAF + AF_WALK, 470, BH - 126, 1, 1);
  End
  Else
    For K := 0 To 3 Do SprBlit(K * NAF + AF_DOWN + (K And 1) * 2, 260 + K * 70, BH - 126, 1, 1);
  FbCenter(BW Div 2, BH - 46, 'Entr'#130'e, clic ou A : continuer', CHue(H_GRAY, 12), 1);
End;

{ ---- fiches : les Smilings, les armes, les objets ---- }
Procedure DrawInfo;
Var K, X, Y, J, I : LongInt; S : String;
Begin
  SnowBack(BH);
  Panel(8, 8, BW - 8, BH - 8, False);
  Rect(12, 12, BW - 12, BH - 12, CHue(H_E1, 2));
  Case InfoPage Of
    0 : Begin
          FbOutline(BW Div 2 - 11 * 8, 16, 'LES SMILINGS', CHue(H_YEL, 14), 2);
          For K := 0 To 5 Do
          Begin
            X := 20 + (K Mod 2) * 300; Y := 56 + (K Div 2) * 112;
            FbTextSh(X, Y, ATName[K], CHue(H_YEL, 14), 1);
            FbSmallSh(X, Y + 16, 'R'#130'sistance ' + IStr(ATHp[K]) + '   ' + IStr(ATScore[K]) + ' points', C_WHITE);
            For J := 0 To 3 Do
              Case J Of
                0 : SprBlit(K * NAF + 0, X + J * 70, Y + 28, 1, 1);
                1 : SprBlit(K * NAF + AF_WORRY, X + J * 70, Y + 28, 1, 1);
                2 : SprBlit(K * NAF + AF_SCARED, X + J * 70, Y + 28, 1, 1);
              Else
                SprBlit(K * NAF + AF_DOWN, X + J * 70, Y + 28, 1, 1);
              End;
          End;
          FbSmallSh(20, BH - 28, '100 %, 75 %, 50 %, neutralis'#130'  -  le Roi des Smilings (3000) : page suivante', C_WHITE);
        End;
    1 : Begin
          FbOutline(BW Div 2 - 16 * 8, 16, 'LE ROI DES SMILINGS', CHue(H_YEL, 14), 2);
          For J := 0 To 5 Do
            Case J Of
              0 : SprBlit(AT_KING * NAF + 0, 24 + J * 98, 80, 1, 1);
              1 : SprBlit(AT_KING * NAF + AF_WORRY, 24 + J * 98, 80, 1, 1);
              2 : SprBlit(AT_KING * NAF + AF_SCARED, 24 + J * 98, 80, 1, 1);
              3 : SprBlit(AT_KING * NAF + AF_ATTACK, 24 + J * 98, 80, 1, 1);
              4 : SprBlit(AT_KING * NAF + AF_PAIN, 24 + J * 98, 80, 1, 1);
            Else
              SprBlit(AT_KING * NAF + AF_DOWN, 24 + J * 98, 80, 1, 1);
            End;
          FbTextSh(24, 200, 'R'#130'sistance 3000 - 10000 points. Il lance des boules de peinture', C_WHITE, 1);
          FbTextSh(24, 218, 'multicolores et fait na'#140'tre des Smilings ordinaires.', C_WHITE, 1);
          FbTextSh(24, 250, 'Chefs : le Premier gardien (blind'#130' g'#130'ant, 1200) et le', C_WHITE, 1);
          FbTextSh(24, 268, 'Smiling supr'#136'me (multiplicateur g'#130'ant, 2000).', C_WHITE, 1);
          SprBlit(AT_ARM * NAF + AF_ATTACK, 160, 300, 3, 2);
          SprBlit(AT_MULT * NAF + AF_ATTACK, 340, 300, 3, 2);
        End;
    2 : Begin
          FbOutline(BW Div 2 - 9 * 8, 16, 'LES ARMES', CHue(H_YEL, 14), 2);
          For K := 1 To NWeap Do
          Begin
            X := 12 + ((K - 1) Mod 4) * 152; Y := 52 + ((K - 1) Div 4) * 170;
            SprBlit(SF_WEAP + (K - 1) * 2 + 1, X, Y, 7, 8);
            { le nom sur deux lignes : le premier mot, puis le reste }
            S := WName[K]; I := Pos(' ', S);
            If I > 0 Then
            Begin
              FbSmallSh(X, Y + 100, IStr(K) + ' ' + Copy(S, 1, I - 1), CHue(H_YEL, 14));
              FbSmallSh(X + 16, Y + 112, Copy(S, I + 1, 40), CHue(H_YEL, 14));
            End
            Else FbSmallSh(X, Y + 100, IStr(K) + ' ' + S, CHue(H_YEL, 14));
            If K = 1 Then FbSmallSh(X, Y + 126, 'D'#130'g'#131'ts 10, illimit'#130, C_WHITE)
            Else If K = 3 Then FbSmallSh(X, Y + 126, 'D'#130'g'#131'ts 70 (7 x 10)', C_WHITE)
            Else FbSmallSh(X, Y + 126, 'D'#130'g'#131'ts ' + IStr(WDmg[K]), C_WHITE);
            If K > 1 Then FbSmallSh(X, Y + 138, 'Charge : ' + AmName[WAmmo[K]], C_WHITE);
          End;
          FbSmallSh(480, 290, 'Des jouets de', C_WHITE);
          FbSmallSh(480, 302, 'paintball : billes,', C_WHITE);
          FbSmallSh(480, 314, 'cartouches, grenades', C_WHITE);
          FbSmallSh(480, 326, 'et capsules de', C_WHITE);
          FbSmallSh(480, 338, 'peinture.', C_WHITE);
        End;
  Else
    Begin
      FbOutline(BW Div 2 - 10 * 8, 16, 'LES OBJETS', CHue(H_YEL, 14), 2);
      For K := 0 To NItKind - 1 Do
      Begin
        X := 20 + (K Mod 3) * 200; Y := 54 + (K Div 3) * 32;
        SprBlit(SF_ITEM + K, X, Y - 4, 1, 1);
        FbSmallSh(X + 36, Y + 8, ItName[K], C_WHITE);
      End;
    End;
  End;
  FbSmallSh(BW - 250, BH - 20, 'Fl'#138'ches : page   Echap : retour', CHue(H_GRAY, 12));
End;
{ ==================================================================== }
{ Sauvegardes (APOCAL1..8.SAV, APOCALQ.SAV), APOCAL.INI, meilleurs scores }
{ ==================================================================== }

Const
  NHigh = 10;
  SBufMax = 720000;
  SaveMagic = 'APOCAL01';

Type
  TBigBuf = Array[0..SBufMax - 1] Of Byte;
  PBigBuf = ^TBigBuf;

Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';

Var
  ExeDir : String;
  IniBuf : Array[0..8191] Of Byte;
  IniLen : LongInt;
  HsS : Array[0..NHigh - 1] Of LongInt;
  HsN : Array[0..NHigh - 1] Of String[16];
  HsI : Array[0..NHigh - 1] Of String[40];
  PlayerName : String[16];
  MouseSens, DefDiff : LongInt;
  SBuf, SBuf2, FileBuf : PBigBuf;          { alloues par DosAllocMem }
  SPos, SSave, SOver : LongInt;
  SlotInfo : Array[0..8] Of String[60];

{ tampons de sauvegarde sur le tas : l'image du programme doit tenir
  dans la fenetre de 4 Mo d'un processus }
Function BigAlloc : PBigBuf;
Var A : LongInt;
Begin
  A := 0;
  If DosAllocMem(LongInt(@A), SBufMax, $13) <> 0 Then A := 0;
  If A <> 0 Then FillChar(PBigBuf(A)^, SBufMax, 0);
  BigAlloc := PBigBuf(A);
End;

Procedure ExeDirSet;
Var S : String;
    K : LongInt;
Begin
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, K) Else S := 'C:\';
  ExeDir := S;
End;

{ ---- APOCAL.INI ---- }

Procedure IniPut(S : String);
Var K : LongInt;
Begin
  S := S + Chr(13) + Chr(10);
  For K := 1 To Length(S) Do
    If IniLen < SizeOf(IniBuf) Then
    Begin
      IniBuf[IniLen] := Ord(S[K]);
      Inc(IniLen);
    End;
End;

Procedure SaveIni;
Var H, Act, K : LongInt;
Begin
  If (TestMode <> 0) Or (NoIni <> 0) Then Exit;
  IniLen := 0;
  IniPut('[Apocalypse des Smilings]');
  IniPut('Nom=' + PlayerName);
  IniPut('Difficulte=' + IStr(DefDiff));
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Musique=' + IStr(MusicOn));
  IniPut('Vue=' + IStr(ViewIdx));
  IniPut('Detail=' + IStr(DetLow));
  IniPut('Souris=' + IStr(MouseSens));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  IniPut('NumeroManette=' + IStr(PadIdx));
  IniPut('; ScoreN=score,nom,partie');
  For K := 0 To NHigh - 1 Do
    If HsS[K] > 0 Then IniPut('Score' + IStr(K) + '=' + IStr(HsS[K]) + ',' + HsN[K] + ',' + HsI[K]);
  H := 0; Act := 0;
  If DosOpen(Z(ExeDir + 'APOCAL.INI'), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Dummy := DosWrite(H, LongInt(@IniBuf), IniLen, LongInt(@Act));
  Dummy := DosClose(H);
End;

Function NextField(Var S : String) : String;
Var Q : LongInt;
Begin
  Q := Pos(',', S);
  If Q = 0 Then
  Begin
    NextField := S; S := '';
  End
  Else
  Begin
    NextField := Copy(S, 1, Q - 1); S := Copy(S, Q + 1, 200);
  End;
End;

Function ValI(S : String) : LongInt;
Var V, E : LongInt;
Begin
  Val(S, V, E);
  If E <> 0 Then V := 0;
  ValI := V;
End;

Procedure IniLine(S : String);
Var Key, V1 : String;
    P, V, K : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := Copy(S, 1, P - 1);
  For K := 1 To Length(Key) Do Key[K] := UpCase(Key[K]);
  V1 := Copy(S, P + 1, 160);
  If (Copy(Key, 1, 5) = 'SCORE') And (Length(Key) = 6) Then
  Begin
    K := Ord(Key[6]) - 48;
    If (K < 0) Or (K >= NHigh) Then Exit;
    HsS[K] := MaxI(0, ValI(NextField(V1)));
    HsN[K] := Copy(NextField(V1), 1, 16);
    HsI[K] := Copy(V1, 1, 40);
    Exit;
  End;
  If Key = 'NOM' Then
  Begin
    If V1 <> '' Then PlayerName := Copy(V1, 1, 16);
    Exit;
  End;
  V := ValI(V1);
  If Key = 'DIFFICULTE' Then DefDiff := Clamp(V, 0, NDiff - 1)
  Else If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'MUSIQUE' Then MusicOn := Ord(V <> 0)
  Else If Key = 'VUE' Then ViewIdx := Clamp(V, 0, NViews - 1)
  Else If Key = 'DETAIL' Then DetLow := Ord(V <> 0)
  Else If Key = 'SOURIS' Then MouseSens := Clamp(V, 0, 4)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0)
  Else If Key = 'NUMEROMANETTE' Then PadIdx := Clamp(V, 0, 3);
End;

Procedure LoadIni;
Var H, Act, K : LongInt;
    S : String;
Begin
  If NoIni <> 0 Then Exit;
  H := 0; Act := 0; IniLen := 0;
  If DosOpen(Z(ExeDir + 'APOCAL.INI'), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  If DosRead(H, LongInt(@IniBuf), SizeOf(IniBuf), LongInt(@IniLen)) <> 0 Then IniLen := 0;
  Dummy := DosClose(H);
  If (IniLen < 0) Or (IniLen > SizeOf(IniBuf)) Then IniLen := 0;
  S := '';
  For K := 0 To IniLen Do
    If (K = IniLen) Or (IniBuf[K] = 13) Or (IniBuf[K] = 10) Then
    Begin
      If (S <> '') And (S[1] <> ';') Then IniLine(S);
      S := '';
    End
    Else If Length(S) < 200 Then S := S + Chr(IniBuf[K]);
End;

{ rang du score dans le tableau (-1 : pas classe) }
Function HighRank(Sc : LongInt) : LongInt;
Var K : LongInt;
Begin
  HighRank := -1;
  If Sc <= 0 Then Exit;
  K := 0;
  While (K < NHigh) And (HsS[K] >= Sc) Do Inc(K);
  If K < NHigh Then HighRank := K;
End;

Procedure AddHigh(Sc : LongInt; Nm, Info : String);
Var K, J : LongInt;
Begin
  K := HighRank(Sc);
  If K < 0 Then Exit;
  For J := NHigh - 1 DownTo K + 1 Do
  Begin
    HsS[J] := HsS[J - 1]; HsN[J] := HsN[J - 1]; HsI[J] := HsI[J - 1];
  End;
  HsS[K] := Sc; HsN[K] := Copy(Nm, 1, 16); HsI[K] := Copy(Info, 1, 40);
  SaveIni;
End;

{ ---- etat de la partie : ecriture et lecture symetriques ---- }

Procedure SIO(A, N : LongInt);
Var Q : PByte;
Begin
  If N <= 0 Then Exit;
  If SPos + N > SBufMax Then
  Begin
    SOver := 1;
    Exit;
  End;
  Q := Pointer(A);
  If SSave <> 0 Then Move(Q^, SBuf^[SPos], N) Else Move(SBuf^[SPos], Q^, N);
  SPos := SPos + N;
End;

Procedure SIL(Var V : LongInt);
Begin
  SIO(LongInt(@V), 4);
End;

Procedure StateIO(Save : Boolean);
Begin
  SPos := 0; SOver := 0;
  SSave := Ord(Save);
  { partie et joueur }
  SIL(GameOn); SIL(GMode); SIL(GEp); SIL(GDiff); SIL(CurLev);
  SIL(PX); SIL(PY); SIL(PA16); SIL(PA); SIL(PVx); SIL(PVy);
  SIL(PHp); SIL(PArm); SIL(PArmT); SIL(AmMul); SIL(CurW); SIL(WantW); SIL(WCool); SIL(WReloadT); SIL(WSwitchT);
  SIO(LongInt(@Am), SizeOf(Am)); SIO(LongInt(@PWeap), SizeOf(PWeap)); SIO(LongInt(@WClip), SizeOf(WClip));
  SIL(PKeys); SIL(PInvT); SIL(PInvisT); SIL(PSpeedT); SIL(PNightT); SIL(PBootsT); SIL(PMapOn); SIL(PSlowT); SIL(PCol);
  SIO(LongInt(@PColN), SizeOf(PColN));
  SIL(Kills); SIL(Items); SIL(Secrets); SIL(LevTicks); SIL(Score); SIL(LevScore); SIL(ScoreAtStart);
  SIL(ParTime); SIL(TimeLimit); SIL(BossDown); SIL(MachineOff); SIL(Wave); SIL(WaveT);
  SIO(LongInt(@LvSnap), SizeOf(LvSnap));
  SIL(GW); SIL(GH); SIL(GOx); SIL(GOy); SIL(LevIdx); SIL(LevEp); SIL(LevFlags); SIL(LevKeys); SIL(LevSeed);
  SIL(BossRoom); SIL(StartX); SIL(StartY); SIL(NSecret); SIL(TotalEn); SIL(TotalIt); SIL(Seed); SIL(NRoom);
  { carte }
  SIO(LongInt(@MKind), MCells); SIO(LongInt(@MTex), MCells); SIO(LongInt(@MFloor), MCells); SIO(LongInt(@MCeil), MCells);
  SIO(LongInt(@MFlag), MCells); SIO(LongInt(@MLight), MCells); SIO(LongInt(@MLBase), MCells); SIO(LongInt(@MDoor), MCells);
  SIO(LongInt(@MZone), MCells); SIO(LongInt(@MSecId), MCells); SIO(LongInt(@MLift), SizeOf(MLift));
  { portes, murs secrets }
  SIL(NDoor);
  SIO(LongInt(@DCell), SizeOf(DCell)); SIO(LongInt(@DLock), SizeOf(DLock)); SIO(LongInt(@DOpen), SizeOf(DOpen));
  SIO(LongInt(@DState), SizeOf(DState)); SIO(LongInt(@DTimer), SizeOf(DTimer)); SIO(LongInt(@DVert), SizeOf(DVert));
  SIO(LongInt(@DTex), SizeOf(DTex));
  SIL(NSecW);
  SIO(LongInt(@SwCell), SizeOf(SwCell)); SIO(LongInt(@SwOfs), SizeOf(SwOfs)); SIO(LongInt(@SwState), SizeOf(SwState));
  SIO(LongInt(@SwDx), SizeOf(SwDx)); SIO(LongInt(@SwDy), SizeOf(SwDy)); SIO(LongInt(@SecFound), SizeOf(SecFound));
  { objets, decor }
  SIL(NItem);
  SIO(LongInt(@IX), SizeOf(IX)); SIO(LongInt(@IY), SizeOf(IY)); SIO(LongInt(@IKind), SizeOf(IKind));
  SIO(LongInt(@IAlive), SizeOf(IAlive)); SIO(LongInt(@ISec), SizeOf(ISec));
  SIL(NDec);
  SIO(LongInt(@DcX), SizeOf(DcX)); SIO(LongInt(@DcY), SizeOf(DcY)); SIO(LongInt(@DcKind), SizeOf(DcKind));
  { Smilings }
  SIL(NAct);
  SIO(LongInt(@AcX), SizeOf(AcX)); SIO(LongInt(@AcY), SizeOf(AcY)); SIO(LongInt(@AcZ), SizeOf(AcZ)); SIO(LongInt(@AcT), SizeOf(AcT));
  SIO(LongInt(@AHp), SizeOf(AHp)); SIO(LongInt(@AMaxHp), SizeOf(AMaxHp)); SIO(LongInt(@AState), SizeOf(AState));
  SIO(LongInt(@ATimer), SizeOf(ATimer)); SIO(LongInt(@AAng), SizeOf(AAng)); SIO(LongInt(@ACool), SizeOf(ACool));
  SIO(LongInt(@ASlow), SizeOf(ASlow)); SIO(LongInt(@ADizzy), SizeOf(ADizzy)); SIO(LongInt(@AGlue), SizeOf(AGlue));
  SIO(LongInt(@ABoss), SizeOf(ABoss)); SIO(LongInt(@ASx), SizeOf(ASx)); SIO(LongInt(@ASy), SizeOf(ASy));
  SIO(LongInt(@ADeadT), SizeOf(ADeadT)); SIO(LongInt(@APhase), SizeOf(APhase)); SIO(LongInt(@ACount), SizeOf(ACount));
  SIO(LongInt(@AWake), SizeOf(AWake)); SIO(LongInt(@ASize), SizeOf(ASize)); SIO(LongInt(@ASumm), SizeOf(ASumm));
  SIO(LongInt(@ASee), SizeOf(ASee));
  SIO(LongInt(@AMask), NAct * 1024);
  { billes }
  SIL(NProj);
  SIO(LongInt(@BX), SizeOf(BX)); SIO(LongInt(@BY), SizeOf(BY)); SIO(LongInt(@BZ), SizeOf(BZ));
  SIO(LongInt(@BVx), SizeOf(BVx)); SIO(LongInt(@BVy), SizeOf(BVy)); SIO(LongInt(@BVz), SizeOf(BVz));
  SIO(LongInt(@BKind), SizeOf(BKind)); SIO(LongInt(@BOwn), SizeOf(BOwn)); SIO(LongInt(@BDmg), SizeOf(BDmg));
  SIO(LongInt(@BLife), SizeOf(BLife)); SIO(LongInt(@BHue), SizeOf(BHue)); SIO(LongInt(@BCol), SizeOf(BCol));
  SIO(LongInt(@BSrc), SizeOf(BSrc));
  { journal de la peinture }
  SIL(SplN);
  SIO(LongInt(@SplFace), SplN * 4); SIO(LongInt(@SplU), SplN * 4); SIO(LongInt(@SplV), SplN * 4);
  SIO(LongInt(@SplHue), SplN * 4); SIO(LongInt(@SplR), SplN * 4); SIO(LongInt(@SplSeed), SplN * 4);
End;

{ apres un chargement : textures de l'episode et peinture }
Procedure AfterLoad;
Begin
  If CurLev >= 27 Then MakeTextures(2) Else MakeTextures(CurLev Div 9);
  ReplaySplats;
  FillChar(QLife, SizeOf(QLife), 0);
  FlowCell := -1;
  ComputeFlow;
  MsgT := 0;
  ExitKind := EX_NONE;
  Screen := SC_PLAY;
  If CurLev >= 27 Then MusicWant := 0 Else MusicWant := (CurLev Div 9 + CurLev Mod 3) Mod NTune;
End;

Function SlotName(N : LongInt) : String;
Begin
  If N = 0 Then SlotName := ExeDir + 'APOCALQ.SAV' Else SlotName := ExeDir + 'APOCAL' + IStr(N) + '.SAV';
End;

{ compression simple : suites de zeros }
Function Pack(Src, N, Dst : LongInt) : LongInt;
Var I, O, R : LongInt;
Begin
  I := 0; O := 0;
  While I < N Do
  Begin
    If RdB(Src + I) = 0 Then
    Begin
      R := 0;
      While (I < N) And (RdB(Src + I) = 0) And (R < 255) Do
      Begin
        Inc(I); Inc(R);
      End;
      WrB(Dst + O, 0); WrB(Dst + O + 1, R);
      O := O + 2;
    End
    Else
    Begin
      WrB(Dst + O, RdB(Src + I));
      Inc(O); Inc(I);
    End;
  End;
  Pack := O;
End;

Function Unpack(Src, N, Dst, Max : LongInt) : LongInt;
Var I, O, R, K : LongInt;
Begin
  I := 0; O := 0;
  While (I < N) And (O < Max) Do
  Begin
    If RdB(Src + I) = 0 Then
    Begin
      R := RdB(Src + I + 1);
      For K := 1 To R Do
        If O < Max Then
        Begin
          WrB(Dst + O, 0);
          Inc(O);
        End;
      I := I + 2;
    End
    Else
    Begin
      WrB(Dst + O, RdB(Src + I));
      Inc(O); Inc(I);
    End;
  End;
  Unpack := O;
End;

{ en-tete : 8 octets magiques, 60 octets de description, taille }
Function SaveGame(N : LongInt; Desc : String) : Boolean;
Var H, Act, L, K : LongInt;
Begin
  SaveGame := False;
  If (GameOn = 0) Or (LongInt(SBuf) = 0) Or (LongInt(FileBuf) = 0) Then Exit;
  StateIO(True);
  If SOver <> 0 Then Exit;
  For K := 0 To 7 Do FileBuf^[K] := Ord(SaveMagic[K + 1]);
  FillChar(FileBuf^[8], 64, 0);
  For K := 1 To MinI(60, Length(Desc)) Do FileBuf^[7 + K] := Ord(Desc[K]);
  WrL(LongInt(@FileBuf^[68]), SPos);
  L := Pack(LongInt(SBuf), SPos, LongInt(@FileBuf^[72]));
  H := 0; Act := 0;
  If DosOpen(Z(SlotName(N)), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  If DosWrite(H, LongInt(FileBuf), L + 72, LongInt(@Act)) <> 0 Then Act := 0;
  Dummy := DosClose(H);
  SaveGame := Act = L + 72;
End;

{ lit un fichier ; Header : seulement la description }
Function ReadSave(N : LongInt; Header : Boolean; Var Desc : String) : Boolean;
Var H, Act, Len, K, U : LongInt;
Begin
  ReadSave := False; Desc := '';
  If (LongInt(SBuf) = 0) Or (LongInt(FileBuf) = 0) Then Exit;
  H := 0; Act := 0; Len := 0;
  If DosOpen(Z(SlotName(N)), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  If DosRead(H, LongInt(FileBuf), SBufMax, LongInt(@Len)) <> 0 Then Len := 0;
  Dummy := DosClose(H);
  If Len < 72 Then Exit;
  { signature APOCAL01 ; les parties enregistrees avant la correction
    d'OS2PC (constante chaine indexee : caractere suivant) portent
    POCAL01 suivi d'un #0 : elles restent lisibles }
  U := 0;
  For K := 0 To 7 Do
    If FileBuf^[K] <> Ord(SaveMagic[K + 1]) Then U := 1;
  If U <> 0 Then
  Begin
    For K := 0 To 6 Do
      If FileBuf^[K] <> Ord(SaveMagic[K + 2]) Then Exit;
    If FileBuf^[7] <> 0 Then Exit;
  End;
  K := 8;
  While (K < 68) And (FileBuf^[K] <> 0) Do
  Begin
    Desc := Desc + Chr(FileBuf^[K]);
    Inc(K);
  End;
  If Header Then
  Begin
    ReadSave := True;
    Exit;
  End;
  U := Unpack(LongInt(@FileBuf^[72]), Len - 72, LongInt(SBuf), SBufMax);
  If U <> RdL(LongInt(@FileBuf^[68])) Then Exit;
  StateIO(False);
  If SOver <> 0 Then Exit;
  AfterLoad;
  ReadSave := True;
End;

Procedure ScanSlots;
Var K : LongInt;
    D : String;
Begin
  For K := 0 To 8 Do
    If ReadSave(K, True, D) Then SlotInfo[K] := D Else SlotInfo[K] := '';
End;

Function SaveDesc : String;
Var S : String;
Begin
  If CurLev >= 27 Then S := 'Survie, vague ' + IStr(Wave)
  Else S := IStr(CurLev Div 9 + 1) + '-' + IStr(CurLev Mod 9 + 1) + ' ' + LevName[CurLev];
  SaveDesc := Copy(S + ' - ' + DateStr, 1, 60);
End;
{ ==================================================================== }
{ Menus de PM, pages du menu du jeu (titre), aide                       }
{ ==================================================================== }

Const
  TP_MAIN = 0; TP_NEW = 1; TP_LOAD = 2; TP_SAVE = 3; TP_OPT = 4; TP_HIGH = 5;
  PgY0 = 104; PgRowH = 23;
  ModeDesc : Array[0..NModes - 1] Of String[60] = ('Les 3 '#130'pisodes et leurs 27 niveaux.',
    'Des vagues de Smilings sans fin dans une ar'#138'ne.', 'Chaque niveau a une limite de temps.',
    'La sortie ne s''ouvre que sans aucun Smiling.');
  SensF : Array[0..4] Of LongInt = (2, 3, 4, 6, 8);   { unites d'angle par point de souris }

Var
  TPage, PageSel, NgMode, NgEp, NgDiff, InfoBack, HsDone, FullDraw : LongInt;
  MStk, MCnt : Array[0..7] Of LongInt;
  MDepth : LongInt;

Procedure Redraw;
Begin
  FullDraw := 1;
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ ---- gabarit du menu (en memoire) ---- }

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW_(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Procedure MenuOpen;
Begin
  MStk[MDepth] := MenuLen; MCnt[MDepth] := 0;
  Inc(MDepth);
  MW_(0); MW_(0); MW_(0);
End;

Procedure MenuClose;
Var H : LongInt;
Begin
  Dec(MDepth);
  H := MStk[MDepth];
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, MCnt[MDepth]);
End;

Procedure MItem(Style_, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  If MDepth > 0 Then Inc(MCnt[MDepth - 1]);
  MW_(Style_); MW_(Attr); MW_(Id);
  If (Style_ And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

Procedure BuildMenu;
Var Dis, K : LongInt;
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie...');
  MItem(MIS_TEXT, 0, CM_RESTART, '~Recommencer le niveau');
  MSep;
  MItem(MIS_TEXT, 0, CM_LOAD, '~Charger une partie...' + Chr(9) + 'F3');
  MItem(MIS_TEXT, 0, CM_SAVE, '~Sauvegarder la partie...' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_QSAVE, 'Sauvegarde ~rapide' + Chr(9) + 'F5');
  MItem(MIS_TEXT, 0, CM_QLOAD, 'Chargement r~apide' + Chr(9) + 'F9');
  MSep;
  MItem(MIS_TEXT, 0, CM_PAUSE, 'Pa~use' + Chr(9) + 'P');
  MItem(MIS_TEXT, 0, CM_TITLE, 'Menu du ~jeu' + Chr(9) + #144'chap');
  MItem(MIS_TEXT, 0, CM_SCORES, '~Meilleurs scores...');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 201, '~Difficult'#130' (prochaine partie)');
  MenuOpen;
  For K := 0 To NDiff - 1 Do MItem(MIS_TEXT, 0, CM_DIFF0 + K, IStr(K + 1) + ' - ' + DiffName[K]);
  MenuClose;
  MSep;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_TEXT, 0, CM_MUSIC, '~Musique de No'#137'l');
  MSep;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 202, '~Taille de la vue');
  MenuOpen;
  For K := 0 To NViews - 1 Do MItem(MIS_TEXT, 0, CM_VIEW0 + K, IStr(ViewWT[K]) + ' x ' + IStr(ViewHT[K]));
  MenuClose;
  MItem(MIS_TEXT, 0, CM_DETAIL, 'D'#130'tail ~r'#130'duit (plus rapide)');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 203, 'Sensibilit'#130' de la so~uris');
  MenuOpen;
  For K := 0 To 4 Do MItem(MIS_TEXT, 0, CM_SENS0 + K, IStr(K + 1));
  MenuClose;
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MSep;
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MSep;
  MItem(MIS_TEXT, 0, CM_PADINFO, #144'tat de la ~manette...');
  MItem(MIS_TEXT, 0, CM_PADINFO + 1, '~Boutons de la manette...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_STORY, '~Histoire');
  MItem(MIS_TEXT, 0, CM_RULES, '~R'#138'gles du jeu');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_MODES, 'Modes et ~difficult'#130's');
  MSep;
  MItem(MIS_TEXT, 0, CM_SMIL, 'Les ~Smilings');
  MItem(MIS_TEXT, 0, CM_WEAP, 'Les ~armes');
  MItem(MIS_TEXT, 0, CM_ITEMS, 'Les ~objets');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de l''Apocalypse des Smilings');
  MenuClose;
  MenuClose;
End;

Procedure SetMark(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  M := WinWindowFromID(Frame, $8005);
  If M = 0 Then Exit;
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SetMarks;
Var K : LongInt;
Begin
  If Frame = 0 Then Exit;
  For K := 0 To NDiff - 1 Do SetMark(CM_DIFF0 + K, DefDiff = K);
  For K := 0 To NViews - 1 Do SetMark(CM_VIEW0 + K, ViewIdx = K);
  For K := 0 To 4 Do SetMark(CM_SENS0 + K, MouseSens = K);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_MUSIC, MusicOn <> 0); SetMark(CM_DETAIL, DetLow <> 0);
  SetMark(CM_PAUSE, Paused <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ ==================================================================== }
{ Aide (boites de message)                                              }
{ ==================================================================== }

Procedure ShowStory;
Begin
  LClr;
  LAdd('L''Apocalypse des Smilings - Quand le sourire devient une menace...'); L2;
  LAdd('Une nuit de d'#130'cembre, les Smilings, de petites boules jaunes toujours souriantes, se sont ');
  LAdd('multipli'#130's dans l''usine de jouets du p'#138're No'#137'l. Au d'#130'but, c'#130'tait charmant. ');
  LAdd('Puis ils ont d'#130'cid'#130' que le monde entier devait sourire, tout le temps, de force.'); L2;
  LAdd('Le p'#138're No'#137'l, en manteau bleu bord'#130' de fourrure blanche, prend son pinceau et ses ');
  LAdd('jouets '#133' peinture. Personne n''est bless'#130' : les Smilings couverts de peinture ');
  LAdd('s''effondrent en pleurant de grosses larmes multicolores, puis rentrent chez eux.'); L2;
  LAdd('Episode 1 : L''usine du bonheur (atelier de jouets, couleurs vives).'); LNl;
  LAdd('Episode 2 : L''invasion chromatique (laboratoire rouge, gel'#130'e verte lumineuse).'); LNl;
  LAdd('Episode 3 : Le royaume des sourires (forteresse de pierre, feu et lave).'); L2;
  LAdd('Au bout de la campagne : le Roi des Smilings et sa machine '#133' sourires.');
  Dummy := LMsgBox('Histoire', MB_OK Or MB_INFORMATION);
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Trouvez la sortie de chaque niveau (un panneau vert, '#133' activer avec E ou Espace). ');
  LAdd('Les portes de couleur demandent la cl'#130' de la m'#136'me couleur (rouge, bleue, jaune) ; ');
  LAdd('d''autres s''ouvrent par un interrupteur, certaines ne restent ouvertes que quelques secondes. ');
  LAdd('Des murs secrets reculent quand on les pousse : derri'#138're, des objets et parfois ');
  LAdd('une sortie secr'#138'te vers le niveau 9 de l'''#130'pisode.'); L2;
  LAdd('Les Smilings changent de visage avec leur r'#130'sistance : ravis '#133' 100 %, inquiets '#133' 75 %, ');
  LAdd('effray'#130's '#133' 50 %, puis ils s''effondrent en pleurant. Le cracheur vous englue (vous ralentit), ');
  LAdd('le blind'#130' r'#130'siste '#133' la peinture, le multiplicateur fait na'#140're d''autres Smilings.'); L2;
  LAdd('SANTE : 0 % et le p'#138're No'#137'l s''effondre. L''ARMURE (gilet, manteau) absorbe une partie ');
  LAdd('des coups. Biscuits, lait, chocolats et b'#150'che soignent (jusqu'''#133' 200 %).'); L2;
  LAdd('Score : Smilings, objets, secrets (+1000), sortie (+2000), tous les Smilings (+5000), ');
  LAdd('tous les secrets (+5000). Peinture : touche C (multicolore ou pots de pigment).');
  Dummy := LMsgBox('R'#138'gles du jeu', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Avancer, reculer : W / S (Z / S en AZERTY) ou fl'#138'ches haut et bas.'); LNl;
  LAdd('Pas de c'#147't'#130' : A / D (Q / D en AZERTY), ou Alt + fl'#138'che.'); LNl;
  LAdd('Tourner : fl'#138'ches gauche et droite, ou la souris (cliquez dans la vue).'); LNl;
  LAdd('Tirer : Ctrl ou bouton gauche.  Ouvrir, activer : E, Espace ou bouton droit.'); LNl;
  LAdd('Courir : Maj.  Recharger : R.  Armes : 1 '#133' 7 ; arme pr'#130'c'#130'dente et suivante : virgule et point.'); LNl;
  LAdd('Couleur de la peinture : C.  Carte : Tab.  Pause : P.'); LNl;
  LAdd('Taille de la vue : + et -.  Aide : F1.'); LNl;
  LAdd('Sauvegarder : F2.  Charger : F3.  Sauvegarde rapide : F5.  Chargement rapide : F9.'); LNl;
  LAdd(#144'chap : lib'#138're la souris, puis ouvre le menu du jeu.'); L2;
  LAdd('Le clavier ne signale pas qu''une touche est rel'#131'ch'#130'e : une touche reste tenue tant ');
  LAdd('qu''elle se r'#130'p'#138'te. Maj, Ctrl et Alt sont toujours exacts. La manette et la souris ');
  LAdd('donnent un contr'#147'le plus fin.');
  Dummy := LMsgBox('Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure ShowPadKeys;
Begin
  LClr;
  LAdd('Stick gauche : avancer, reculer, pas de c'#147't'#130'.'); LNl;
  LAdd('Stick droit : tourner.  Croix : haut/bas avancer et reculer, gauche/droite tourner.'); LNl;
  LAdd('G'#131'chette droite (RT) ou A : tirer.  B : ouvrir, activer.  X : recharger.'); LNl;
  LAdd('Y : carte.  LB / RB : arme pr'#130'c'#130'dente / suivante.'); LNl;
  LAdd('G'#131'chette gauche (LT) ou clic du stick gauche : courir.'); LNl;
  LAdd('View : couleur de la peinture.  Menu : pause (B en pause : menu du jeu).'); L2;
  LAdd('Dans les menus du jeu : croix ou stick pour choisir, A pour valider, B pour revenir, ');
  LAdd('gauche et droite pour changer une valeur. Les vibrations accompagnent les coups ');
  LAdd('re'#135'us, les tirs lourds et les explosions (menu Manette -> Vibrations).');
  Dummy := LMsgBox('Boutons de la manette', MB_OK Or MB_INFORMATION);
End;

Procedure ShowModes;
Var K : LongInt;
Begin
  LClr;
  For K := 0 To NModes - 1 Do
  Begin
    LAdd(ModeName[K] + ' : ' + ModeDesc[K]); LNl;
  End;
  LNl;
  LAdd('Difficult'#130's (d'#130'g'#131'ts re'#135'us / nombre de Smilings / munitions trouv'#130'es) :'); LNl;
  For K := 0 To NDiff - 1 Do
  Begin
    LAdd(IStr(K + 1) + '. ' + DiffName[K] + ' : ' + IStr(DiffDmg[K]) + ' % / ' + IStr(DiffEn[K]) + ' % / ' +
         IStr(DiffAmmo[K]) + ' %');
    LNl;
  End;
  LAdd('A l''Apocalypse absolue, les Smilings neutralis'#130's se rel'#138'vent apr'#138's un moment.');
  Dummy := LMsgBox('Modes et difficult'#130's', MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  LClr;
  LAdd('L''Apocalypse des Smilings'); LNl;
  LAdd('Quand le sourire devient une menace...'); L2;
  LAdd('Un jeu de tir '#133' la premi'#138're personne, dans la tradition des jeux des ann'#130'es 1990, ');
  LAdd('pour le Presentation Manager d''OS2-Zero : lancer de rayons, 27 niveaux, 7 jouets '#133' ');
  LAdd('peinture, 7 sortes de Smilings. Musique : airs de No'#137'l du domaine public, arrang'#130's rock.'); L2;
  LAdd('Sylvain Maltais - Gladir.com - 2026'); LNl;
  LAdd('www.gladir.com/os2-0');
  Dummy := LMsgBox('A propos', MB_OK Or MB_INFORMATION);
End;

Procedure ShowHigh;
Var K : LongInt;
Begin
  LClr;
  If HsS[0] = 0 Then LAdd('Aucun score pour l''instant.')
  Else
    For K := 0 To NHigh - 1 Do
      If HsS[K] > 0 Then
      Begin
        LAdd(IStr(K + 1) + '. ' + IStr(HsS[K]) + '  ' + HsN[K] + '  (' + HsI[K] + ')');
        LNl;
      End;
  Dummy := LMsgBox('Meilleurs scores', MB_OK Or MB_INFORMATION);
End;

Procedure PadInfo;
Begin
  LClr;
  If GpMod = 0 Then LAdd('GAMEPAD.DLL est introuvable : le jeu se joue au clavier et '#133' la souris.')
  Else If PadOk = 0 Then LAdd('GAMEPAD.DLL est charg'#130'e, mais aucun contr'#147'leur USB n''est utilisable (code ' +
                              IStr(PadErr) + ').')
  Else If PadConn <> 0 Then LAdd('Manette ' + IStr(PadIdx + 1) + ' branch'#130'e et pr'#136'te.')
  Else LAdd('Manette ' + IStr(PadIdx + 1) + ' : non branch'#130'e.');
  Dummy := LMsgBox(#144'tat de la manette', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Pages du menu du jeu                                                  }
{ ==================================================================== }

Function PageRows(P : LongInt) : LongInt;
Begin
  Case P Of
    TP_MAIN : PageRows := NTitleItem;
    TP_NEW : PageRows := 6;
    TP_LOAD : PageRows := 10;
    TP_SAVE : PageRows := 9;
    TP_OPT : PageRows := 9;
  Else
    PageRows := 1;
  End;
End;

Function OnOff(V : LongInt) : String;
Begin
  If V <> 0 Then OnOff := 'oui' Else OnOff := 'non';
End;

Function PageLabel(P, R : LongInt; Var Value : String) : String;
Var S : String;
Begin
  S := ''; Value := '';
  Case P Of
    TP_NEW :
      Case R Of
        0 : Begin S := 'Mode'; Value := ModeName[NgMode]; End;
        1 : Begin
              S := #144'pisode';
              If NgMode = GM_SURV Then Value := '(ar'#138'ne)' Else Value := IStr(NgEp + 1) + ' - ' + EpName[NgEp];
            End;
        2 : Begin S := 'Difficult'#130; Value := DiffName[NgDiff]; End;
        3 : Begin S := 'Nom'; Value := PlayerName + '_'; End;
        4 : S := 'Commencer la partie';
      Else
        S := 'Retour';
      End;
    TP_LOAD :
      If R = 9 Then S := 'Retour'
      Else
      Begin
        If R = 0 Then S := 'Rapide' Else S := 'Partie ' + IStr(R);
        If SlotInfo[R] <> '' Then Value := SlotInfo[R] Else Value := '(vide)';
      End;
    TP_SAVE :
      If R = 8 Then S := 'Retour'
      Else
      Begin
        S := 'Partie ' + IStr(R + 1);
        If SlotInfo[R + 1] <> '' Then Value := SlotInfo[R + 1] Else Value := '(vide)';
      End;
    TP_OPT :
      Case R Of
        0 : Begin S := 'Son'; Value := OnOff(SoundOn); End;
        1 : Begin S := 'Musique de No'#137'l'; Value := OnOff(MusicOn); End;
        2 : Begin S := 'Taille de la vue'; Value := IStr(ViewIdx + 1) + ' (' + IStr(ViewWT[ViewIdx]) + ' x ' + IStr(ViewHT[ViewIdx]) + ')'; End;
        3 : Begin S := 'D'#130'tail'; If DetLow <> 0 Then Value := 'r'#130'duit' Else Value := 'normal'; End;
        4 : Begin S := 'Souris'; Value := 'sensibilit'#130' ' + IStr(MouseSens + 1); End;
        5 : Begin
              S := 'Manette';
              If PadOk = 0 Then Value := 'absente' Else Value := OnOff(PadUse);
            End;
        6 : Begin S := 'Vibrations'; Value := OnOff(PadVib); End;
        7 : Begin S := 'Num'#130'ro de manette'; Value := IStr(PadIdx + 1); End;
      Else
        S := 'Retour';
      End;
  Else
    S := 'Retour';
  End;
  PageLabel := S;
End;

Function PageTitle(P : LongInt) : String;
Begin
  Case P Of
    TP_NEW : PageTitle := 'Nouvelle partie';
    TP_LOAD : PageTitle := 'Charger une partie';
    TP_SAVE : PageTitle := 'Sauvegarder la partie';
    TP_OPT : PageTitle := 'Options';
  Else
    PageTitle := 'Meilleurs scores';
  End;
End;

{ ordonnee d'une ligne de la page }
Function RowY(P, R : LongInt) : LongInt;
Begin
  If P = TP_MAIN Then RowY := TitleY0 + R * 24
  Else If P = TP_HIGH Then RowY := PgY0 + 11 * 20
  Else RowY := PgY0 + R * PgRowH;
End;

Procedure DrawPage;
Var K, Y, C, N, X1, X2, I : LongInt;
    S, V, D : String;
Begin
  SnowBack(BH);
  FbOutline(BW Div 2 - 25 * 8 + 1, 10, 'L''Apocalypse des Smilings', CHue(H_YEL, 13), 2);
  X1 := 52; X2 := BW - 52;
  Panel(X1, 52, X2, BH - 30, False);
  Rect(X1 + 3, 55, X2 - 3, 73, C_OS2D);
  FbCenter(BW Div 2, 56, PageTitle(TPage), C_WHITE, 1);
  If TPage = TP_HIGH Then
  Begin
    Y := PgY0 - 24;
    If HsS[0] = 0 Then FbCenter(BW Div 2, Y + 40, 'Aucun score pour l''instant.', C_BLACK, 1);
    For K := 0 To NHigh - 1 Do
      If HsS[K] > 0 Then
      Begin
        FbText(X1 + 14, Y + K * 20, IStr(K + 1) + '.', C_BLACK, 1);
        FbText(X1 + 46, Y + K * 20, IStr(HsS[K]), CHue(H_BLUE, 7), 1);
        FbText(X1 + 136, Y + K * 20, HsN[K], C_BLACK, 1);
        FbSmall(X1 + 276, Y + K * 20 + 4, Copy(HsI[K], 1, 34), CHue(H_BLUE, 4));
      End;
  End;
  N := PageRows(TPage);
  For K := 0 To N - 1 Do
  Begin
    Y := RowY(TPage, K);
    S := PageLabel(TPage, K, V);
    C := C_BLACK;
    If (TPage = TP_NEW) And (K = 1) And (NgMode = GM_SURV) Then C := C_OS2D;
    If (TPage = TP_OPT) And (K >= 5) And (K <= 7) And (PadOk = 0) Then C := C_OS2D;
    If K = PageSel Then
    Begin
      Rect(X1 + 8, Y - 3, X2 - 8, Y + 18, CHue(H_BLUE, 8));
      C := C_WHITE;
    End;
    If V = '' Then FbCenter(BW Div 2, Y, S, C, 1)
    Else
    Begin
      FbText(X1 + 16, Y, S, C, 1);
      If (K = PageSel) And ((TPage = TP_NEW) Or (TPage = TP_OPT)) And Not ((TPage = TP_NEW) And (K = 3)) Then
        V := '< ' + V + ' >';
      { partie enregistree : niveau puis date courte (jj/mm hh:mm) }
      I := Pos(' - ', V);
      If ((TPage = TP_LOAD) Or (TPage = TP_SAVE)) And (I > 0) Then
      Begin
        D := Copy(V, I + 3, 40);
        If Length(D) >= 16 Then D := Copy(D, 1, 5) + Copy(D, 11, 6);
        V := Copy(V, 1, MinI(I - 1, 26));
        While Length(V) < 27 Do V := V + ' ';
        V := V + D;
      End;
      FbText(X1 + 196, Y, Copy(V, 1, 39), C, 1);
    End;
  End;
  { explications }
  Y := BH - 128;
  C := CHue(H_BLUE, 4);
  If TPage = TP_NEW Then
  Begin
    FbText(X1 + 16, Y, ModeDesc[NgMode], C, 1);
    FbText(X1 + 16, Y + 17, 'D'#130'g'#131'ts re'#135'us ' + IStr(DiffDmg[NgDiff]) + ' %, Smilings ' + IStr(DiffEn[NgDiff]) +
           ' %, munitions ' + IStr(DiffAmmo[NgDiff]) + ' %', C, 1);
    If NgDiff = NDiff - 1 Then FbText(X1 + 16, Y + 34, 'Les Smilings neutralis'#130's se rel'#138'vent !', CHue(H_RED, 8), 1);
  End;
  If TPage = TP_SAVE Then FbText(X1 + 16, Y + 17, 'Fichiers APOCAL1.SAV '#133' APOCAL8.SAV, '#133' c'#147't'#130' du jeu.', C, 1);
  Rect(X1 + 8, BH - 72, X2 - 8, BH - 72, C_OS2D);
  FbCenter(BW Div 2, BH - 68, 'Haut, bas : choisir    Gauche, droite : changer', C_WHITE, 1);
  FbCenter(BW Div 2, BH - 50, 'Entr'#130'e ou A : valider    '#144'chap ou B : retour', C_WHITE, 1);
End;

{ page des commandes (fiche 4 de l'aide) }
Procedure DrawCmdPage;
Var Y : LongInt;
Procedure Ln2(A, B : String);
Begin
  FbSmallSh(24, Y, A, CHue(H_YEL, 14));
  FbSmallSh(200, Y, B, C_WHITE);
  Y := Y + 14;
End;
Begin
  SnowBack(BH);
  Panel(8, 8, BW - 8, BH - 8, False);
  Rect(12, 12, BW - 12, BH - 12, CHue(H_E1, 2));
  FbOutline(BW Div 2 - 13 * 8, 16, 'LES COMMANDES', CHue(H_YEL, 14), 2);
  Y := 54;
  FbTextSh(24, Y, 'Clavier et souris', C_WHITE, 1); Y := Y + 20;
  Ln2('W S  /  Z S (AZERTY)', 'avancer, reculer (ou fl'#138'ches haut et bas)');
  Ln2('A D  /  Q D (AZERTY)', 'pas de c'#147't'#130' (ou Alt + fl'#138'che)');
  Ln2('Fl'#138'ches, souris', 'tourner (cliquez dans la vue pour la souris)');
  Ln2('Ctrl, bouton gauche', 'tirer');
  Ln2('E, Espace, bouton droit', 'ouvrir, activer');
  Ln2('Maj', 'courir');
  Ln2('1 '#133' 7   ,  .', 'choisir une arme, arme pr'#130'c'#130'dente / suivante');
  Ln2('R   C   Tab   P', 'recharger, couleur, carte, pause');
  Ln2('F2 F3 F5 F9', 'sauvegarder, charger, sauvegarde et chargement rapides');
  Ln2('+  -   F1   '#144'chap', 'taille de la vue, aide, menu du jeu');
  Y := Y + 8;
  FbTextSh(24, Y, 'Manette', C_WHITE, 1); Y := Y + 20;
  Ln2('Stick gauche', 'avancer, reculer, pas de c'#147't'#130);
  Ln2('Stick droit, croix', 'tourner (croix haut/bas : avancer, reculer)');
  Ln2('RT ou A', 'tirer');
  Ln2('B   X   Y', 'ouvrir, recharger, carte');
  Ln2('LB  RB', 'arme pr'#130'c'#130'dente, suivante');
  Ln2('LT ou stick gauche', 'courir');
  Ln2('View   Menu', 'couleur de la peinture, pause');
  FbSmallSh(BW - 250, BH - 20, 'Fl'#138'ches : page   Echap : retour', CHue(H_GRAY, 12));
End;
{ ==================================================================== }
{ Deroulement : pages, partie, clavier, souris, manette, minuterie       }
{ ==================================================================== }

Const
  WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075;
  KS_UP = 120; KS_DOWN = 121; KS_LEFT = 122; KS_RIGHT = 123;
  { codes de touche (position, donc aussi justes en AZERTY) }
  SC_KW = $11; SC_KS = $1F; SC_KA = $1E; SC_KD = $20; SC_KE = $12; SC_KR = $13; SC_KC = $2E; SC_KP = $19;
  SC_KSPACE = $39; SC_KTAB = $0F; SC_KCOMMA = $33; SC_KDOT = $34;
  NDirtyMax = 4;

Var
  KHold, KSeq : Array[0..127] Of LongInt;
  KSeqN, FirstHold, RepHold, TypeOld, TypeOn : LongInt;
  RqWeap, RqNext : LongInt;
  MouseCap, MouseFire, MouseUse, MouseDx, AncX, AncY : LongInt;
  LastScreen, LastLev, AnimN, KbMods : LongInt;
  DrX, DrY, DrW, DrH : Array[0..NDirtyMax - 1] Of LongInt;
  NDirty : LongInt;
  PerfN, PerfT0, PerfR, PerfB : LongInt;

Procedure TypeSet(On : Boolean);
Var V : LongInt;
Begin
  If TestMode <> 0 Then Exit;
  If On And (TypeOn = 0) Then
  Begin
    TypeOld := KrnKbdCtl(9, -1);
    Dummy := KrnKbdCtl(9, 0);
    V := KrnKbdCtl(9, -1);
    TypeOn := 1;
    If V = 0 Then
    Begin
      FirstHold := 10; RepHold := 4;
    End
    Else
    Begin
      FirstHold := 19; RepHold := 6;
    End;
  End
  Else If (Not On) And (TypeOn <> 0) Then
  Begin
    Dummy := KrnKbdCtl(9, TypeOld);
    TypeOn := 0;
  End;
End;

Procedure ResetInput;
Var K : LongInt;
Begin
  For K := 0 To 127 Do
  Begin
    KHold[K] := 0; KSeq[K] := 0;
  End;
  RqWeap := 0; RqNext := 0; MouseFire := 0; MouseUse := 0; MouseDx := 0;
  ModLatch := 0; CFwd := 0; CSide := 0; CTurn := 0; CFire := 0; CUse := 0; CRun := 0; CReload := 0; CWeap := 0; CNextW := 0;
  CColor := 0; CMap := 0;
End;

{ ---- souris : capturee dans la vue (regard) ---- }

Procedure ReleaseMouse;
Begin
  If MouseCap = 0 Then Exit;
  MouseCap := 0; MouseFire := 0; MouseUse := 0;
  If WinQueryCapture(HWND_DESKTOP) = Client Then Dummy := WinSetCapture(HWND_DESKTOP, 0);
  Dummy := WinShowPointer(HWND_DESKTOP, 1);
End;

Procedure CaptureMouse;
Var Swp : Array[0..8] Of LongInt;
    K : LongInt;
Begin
  If (MouseCap <> 0) Or (TestMode <> 0) Then Exit;
  For K := 0 To 8 Do Swp[K] := 0;
  Dummy := WinQueryWindowPos(Frame, LongInt(@Swp));
  AncX := Swp[4] + Swp[2] Div 2; AncY := Swp[3] + Swp[1] Div 2;
  MouseCap := 1; MouseDx := 0;
  Dummy := WinSetCapture(HWND_DESKTOP, Client);
  Dummy := WinShowPointer(HWND_DESKTOP, 0);
  Dummy := WinSetPointerPos(HWND_DESKTOP, AncX, AncY);
  Msg('Souris : regard. '#144'chap la lib'#138're.');
End;

Procedure MousePoll;
Var Pt : Array[0..1] Of LongInt;
Begin
  If MouseCap = 0 Then Exit;
  Pt[0] := AncX; Pt[1] := AncY;
  Dummy := WinQueryPointerPos(HWND_DESKTOP, LongInt(@Pt));
  If Pt[0] <> AncX Then
  Begin
    MouseDx := MouseDx + Pt[0] - AncX;
    Dummy := WinSetPointerPos(HWND_DESKTOP, AncX, AncY);
  End
  Else If Pt[1] <> AncY Then Dummy := WinSetPointerPos(HWND_DESKTOP, AncX, AncY);
End;

{ ---- partie ---- }

Function GameInfo : String;
Var S : String;
Begin
  If CurLev >= 27 Then S := 'Survie, vague ' + IStr(Wave)
  Else S := ModeName[GMode] + ', ' + IStr(CurLev Div 9 + 1) + '-' + IStr(CurLev Mod 9 + 1);
  GameInfo := S + ', diff. ' + IStr(GDiff + 1);
End;

{ fin ou abandon d'une partie : le score va au tableau }
Procedure Abandon;
Begin
  If (GameOn <> 0) And (HsDone = 0) And (Score > 0) Then AddHigh(Score, PlayerName, GameInfo);
  HsDone := 1;
End;

Procedure ApplyView;
Begin
  SetupView;
  ViewBorderDone := 0; HudSig := -1;
  Redraw;
End;

Procedure GoTitle(P : LongInt);
Begin
  ReleaseMouse;
  Screen := SC_TITLE; TPage := P; PageSel := 0;
  If P = TP_MAIN Then
  Begin
    If GameOn <> 0 Then TitleSel := 1 Else TitleSel := 0;
  End;
  If (P = TP_LOAD) Or (P = TP_SAVE) Then ScanSlots;
  If P = TP_NEW Then NgDiff := DefDiff;
  MusicWant := 1;
  Redraw;
End;

Procedure AfterStart;
Begin
  ResetInput;
  Paused := 0; MapView := 0;
  ViewBorderDone := 0; HudSig := -1;
  SetupView;
  Redraw;
End;

Procedure StartNewGame;
Begin
  Abandon;
  NewGame(NgMode, NgEp, NgDiff);
  HsDone := 0;
  GodMode := GodArg;
  AfterStart;
  SaveIni;
End;

Procedure GoLevel(L : LongInt);
Begin
  StartLevel(L);
  AfterStart;
End;

Procedure GameWon;
Begin
  Abandon;
  GameOn := 0;
  GoTitle(TP_HIGH);
End;

Function DoLoad(N : LongInt) : Boolean;
Var D : String;
Begin
  DoLoad := False;
  If Not ReadSave(N, False, D) Then Exit;
  DoLoad := True;
  HsDone := 0;
  PDead := 0; PDeadT := 0; LiftT := 0; PHurtT := 0; PPickT := 0;
  AfterStart;
  If Pos(' - ', D) > 0 Then D := Copy(D, 1, Pos(' - ', D) - 1);
  MsgCol('Partie charg'#130'e : ' + D, CHue(H_GRN, 14));
End;

Function CanSave : Boolean;
Begin
  CanSave := (GameOn <> 0) And (PDead = 0) And (ExitKind = EX_NONE);
End;

Procedure DoSave(N : LongInt);
Begin
  If Not CanSave Then
  Begin
    Dummy := Ask('Il n''y a pas de partie '#133' sauvegarder.', 'Sauvegarder', MB_OK Or MB_WARNING);
    Exit;
  End;
  If SaveGame(N, SaveDesc) Then
  Begin
    If N = 0 Then MsgCol('Sauvegarde rapide.', CHue(H_GRN, 14))
    Else MsgCol('Partie sauvegard'#130'e (' + IStr(N) + ').', CHue(H_GRN, 14));
  End
  Else Dummy := Ask('La sauvegarde n''a pas pu '#136'tre '#130'crite.', 'Sauvegarder', MB_OK Or MB_WARNING);
End;

Procedure QuickLoad;
Begin
  If Not DoLoad(0) Then Dummy := Ask('Aucune sauvegarde rapide (F5).', 'Chargement rapide', MB_OK Or MB_INFORMATION);
End;

{ mort : recharger (sauvegarde rapide, sinon debut du niveau) }
Procedure DeathReload;
Begin
  If Not DoLoad(0) Then
  Begin
    RestartLevel;
    AfterStart;
  End;
End;

Procedure DeathRestart;
Begin
  RestartLevel;
  AfterStart;
End;

{ suite apres la fin d'un niveau ou d'un episode }
Procedure NextScreen;
Begin
  If Screen = SC_INTER Then
  Begin
    If EpEndShow > 0 Then
    Begin
      Screen := SC_EPEND;
      Redraw;
    End
    Else If ExitKind = EX_TIMEOUT Then DeathRestart
    Else If NextLev >= 0 Then GoLevel(NextLev)
    Else GameWon;
  End
  Else If Screen = SC_EPEND Then
  Begin
    If (EpEndShow >= 3) Or (NextLev < 0) Then GameWon
    Else GoLevel(NextLev);
  End;
End;

Procedure ShowInfo(P : LongInt);
Begin
  If Screen <> SC_INFO Then InfoBack := Screen;
  ReleaseMouse;
  InfoPage := P;
  Screen := SC_INFO;
  Redraw;
End;

Procedure InfoDone;
Begin
  Screen := InfoBack;
  If Screen = SC_INFO Then Screen := SC_TITLE;
  Redraw;
End;

Procedure TogglePause;
Begin
  If (Screen <> SC_PLAY) Or (GameOn = 0) Then Exit;
  Paused := 1 - Paused;
  If Paused <> 0 Then ReleaseMouse;
  PadQuiet;
  SetMarks;
  FullDraw := 1;
End;

Procedure ResumeGame;
Begin
  If GameOn = 0 Then Exit;
  Screen := SC_PLAY;
  Paused := 0;
  AfterStart;
  If CurLev >= 27 Then MusicWant := 0 Else MusicWant := (CurLev Div 9 + CurLev Mod 3) Mod NTune;
End;

{ ---- pages du menu du jeu ---- }

Procedure TitleActivate(K : LongInt);
Begin
  Case K Of
    0 : GoTitle(TP_NEW);
    1 : ResumeGame;
    2 : GoTitle(TP_LOAD);
    3 : If CanSave Then GoTitle(TP_SAVE) Else PlaySnd(SN_DENY);
    4 : GoTitle(TP_OPT);
    5 : GoTitle(TP_HIGH);
    6 : ShowInfo(0);
    7 : Dummy := WinPostMsg(Frame, WM_CLOSE, 0, 0);
  End;
End;

{ valeur d'une ligne : gauche (-1) ou droite (+1) }
Procedure PageChange(Dir : LongInt);
Begin
  Case TPage Of
    TP_NEW :
      Case PageSel Of
        0 : NgMode := (NgMode + NModes + Dir) Mod NModes;
        1 : If NgMode <> GM_SURV Then NgEp := (NgEp + 3 + Dir) Mod 3;
        2 : NgDiff := (NgDiff + NDiff + Dir) Mod NDiff;
      End;
    TP_OPT :
      Begin
        Case PageSel Of
          0 : Begin SoundOn := 1 - SoundOn; If SoundOn = 0 Then SndStop; End;
          1 : MusicOn := 1 - MusicOn;
          2 : Begin ViewIdx := Clamp(ViewIdx + Dir, 0, NViews - 1); ApplyView; End;
          3 : Begin DetLow := 1 - DetLow; ApplyView; End;
          4 : MouseSens := Clamp(MouseSens + Dir, 0, 4);
          5 : If PadOk <> 0 Then Begin PadUse := 1 - PadUse; PadQuiet; End;
          6 : Begin PadVib := 1 - PadVib; PadQuiet; End;
          7 : Begin PadQuiet; PadIdx := (PadIdx + 4 + Dir) Mod 4; PadConn := 0; End;
        End;
        SaveIni;
        SetMarks;
      End;
  End;
  PlaySnd(SN_PICK);
  FullDraw := 1;
End;

Procedure PageBack;
Begin
  If TPage <> TP_MAIN Then GoTitle(TP_MAIN)
  Else If GameOn <> 0 Then ResumeGame;
End;

Procedure PageEnter;
Var N : LongInt;
Begin
  N := PageRows(TPage);
  If TPage = TP_MAIN Then
  Begin
    TitleActivate(TitleSel);
    Exit;
  End;
  If (PageSel = N - 1) Or (TPage = TP_HIGH) Then
  Begin
    PageBack;
    Exit;
  End;
  Case TPage Of
    TP_NEW :
      If PageSel = 4 Then StartNewGame Else PageChange(1);
    TP_LOAD :
      If SlotInfo[PageSel] = '' Then PlaySnd(SN_DENY)
      Else If Not DoLoad(PageSel) Then Dummy := Ask('Cette sauvegarde est illisible.', 'Charger', MB_OK Or MB_WARNING);
    TP_SAVE :
      Begin
        DoSave(PageSel + 1);
        ResumeGame;
      End;
    TP_OPT : PageChange(1);
  End;
End;

Procedure PageMove(Dir : LongInt);
Var N : LongInt;
Begin
  If TPage = TP_MAIN Then
  Begin
    TitleSel := (TitleSel + NTitleItem + Dir) Mod NTitleItem;
    If (GameOn = 0) And ((TitleSel = 1) Or (TitleSel = 3)) Then TitleSel := (TitleSel + NTitleItem + Dir) Mod NTitleItem;
  End
  Else
  Begin
    N := PageRows(TPage);
    PageSel := (PageSel + N + Dir) Mod N;
  End;
  FullDraw := 1;
End;

Procedure PageClick(X, Y : LongInt);
Var K, N : LongInt;
Begin
  N := PageRows(TPage);
  For K := 0 To N - 1 Do
    If (Y >= RowY(TPage, K) - 3) And (Y < RowY(TPage, K) + 19) And (X > 40) And (X < BW - 40) Then
    Begin
      If TPage = TP_MAIN Then TitleSel := K Else PageSel := K;
      If (TPage = TP_NEW) Or (TPage = TP_OPT) Then
      Begin
        If (TPage = TP_NEW) And (K >= 4) Then PageEnter
        Else If (TPage = TP_OPT) And (K = N - 1) Then PageEnter
        Else If X < BW Div 2 + 80 Then PageChange(-1)
        Else PageChange(1);
      End
      Else PageEnter;
      FullDraw := 1;
      Exit;
    End;
End;

{ ---- commandes des menus ---- }

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW : GoTitle(TP_NEW);
    CM_RESTART :
      If (GameOn <> 0) And (Screen = SC_PLAY) Then
      Begin
        If Ask('Recommencer ce niveau depuis le d'#130'but ?', 'Recommencer', MB_YESNO Or MB_QUERY) = MBID_YES Then
          DeathRestart;
      End;
    CM_LOAD : GoTitle(TP_LOAD);
    CM_SAVE : If CanSave Then GoTitle(TP_SAVE)
              Else Dummy := Ask('Il n''y a pas de partie '#133' sauvegarder.', 'Sauvegarder', MB_OK Or MB_WARNING);
    CM_QSAVE : DoSave(0);
    CM_QLOAD : QuickLoad;
    CM_PAUSE : TogglePause;
    CM_TITLE : GoTitle(TP_MAIN);
    CM_SCORES : ShowHigh;
    CM_QUIT : Dummy := WinPostMsg(Frame, WM_CLOSE, 0, 0);
    CM_SOUND : Begin SoundOn := 1 - SoundOn; If SoundOn = 0 Then SndStop; End;
    CM_MUSIC : MusicOn := 1 - MusicOn;
    CM_DETAIL : Begin DetLow := 1 - DetLow; ApplyView; End;
    CM_STORY : ShowStory;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
    CM_MODES : ShowModes;
    CM_ABOUT : ShowAbout;
    CM_SMIL : ShowInfo(0);
    CM_WEAP : ShowInfo(2);
    CM_ITEMS : ShowInfo(3);
    CM_PADUSE : Begin PadUse := 1 - PadUse; PadQuiet; End;
    CM_PADVIB : Begin PadVib := 1 - PadVib; PadQuiet; End;
    CM_PADINFO : PadInfo;
    CM_PADINFO + 1 : ShowPadKeys;
  Else
    If (Id >= CM_DIFF0) And (Id < CM_DIFF0 + NDiff) Then
    Begin
      DefDiff := Id - CM_DIFF0; NgDiff := DefDiff;
      If GameOn <> 0 Then Msg('Difficult'#130' : ' + DiffName[DefDiff] + ' (prochaine partie).');
    End
    Else If (Id >= CM_VIEW0) And (Id < CM_VIEW0 + NViews) Then
    Begin
      ViewIdx := Id - CM_VIEW0;
      ApplyView;
    End
    Else If (Id >= CM_SENS0) And (Id <= CM_SENS0 + 4) Then MouseSens := Id - CM_SENS0
    Else If (Id >= CM_PAD1) And (Id <= CM_PAD1 + 3) Then
    Begin
      PadQuiet;
      PadIdx := Id - CM_PAD1; PadConn := 0;
    End;
  End;
  If Id <> CM_QUIT Then SaveIni;
  SetMarks;
  Redraw;
End;

{ ==================================================================== }
{ Clavier                                                               }
{ ==================================================================== }

{ une touche arrive (enfoncee ou repetee) : tenue pendant quelques pas }
Procedure Hold(S : LongInt);
Begin
  If (S < 0) Or (S > 127) Then Exit;
  If KHold[S] > 0 Then KHold[S] := MaxI(KHold[S], RepHold)
  Else
  Begin
    KHold[S] := FirstHold;
    Inc(KSeqN);
    KSeq[S] := KSeqN;
  End;
  { les directions opposees s'annulent }
  If (S = SC_KW) Or (S = KS_UP) Then
  Begin
    KHold[SC_KS] := 0; KHold[KS_DOWN] := 0;
  End;
  If (S = SC_KS) Or (S = KS_DOWN) Then
  Begin
    KHold[SC_KW] := 0; KHold[KS_UP] := 0;
  End;
  If S = SC_KA Then KHold[SC_KD] := 0;
  If S = SC_KD Then KHold[SC_KA] := 0;
  If S = KS_LEFT Then KHold[KS_RIGHT] := 0;
  If S = KS_RIGHT Then KHold[KS_LEFT] := 0;
End;

{ un pas : les touches qui ne se repetent plus sont relachees, sauf
  quand une autre touche plus recente (ou Maj, Ctrl, Alt) les a fait
  taire : le clavier ne repete que la derniere touche enfoncee }
Procedure DecayKeys;
Var S, Mx : LongInt;
Begin
  Mx := 0;
  For S := 0 To 127 Do
    If (KHold[S] > 1) And (KSeq[S] > Mx) Then Mx := KSeq[S];
  For S := 0 To 127 Do
    If KHold[S] > 0 Then
      If Not ((KHold[S] = 1) And ((KbMods <> 0) Or (Mx > KSeq[S]))) Then Dec(KHold[S]);
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk, Sc, Was : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2); Sc := (Mp1 Shr 24) And 255;
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    { si le systeme signale un jour le relachement, il est pris tel quel }
    If (Sc > 0) And (Sc < 120) Then KHold[Sc] := 0;
    Case Vk Of
      VK_UP : KHold[KS_UP] := 0;
      VK_DOWN : KHold[KS_DOWN] := 0;
      VK_LEFT : KHold[KS_LEFT] := 0;
      VK_RIGHT : KHold[KS_RIGHT] := 0;
    End;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) = 0 Then Vk := 0;
  If (Fl And KC_SCANCODE) = 0 Then Sc := 0;
  If (Fl And KC_ALT) <> 0 Then
    If (Vk <> VK_LEFT) And (Vk <> VK_RIGHT) Then
    Begin
      KeyChar := False;
      Exit;
    End;
  Case Vk Of
    VK_F1 : Begin If Screen = SC_TITLE Then ShowInfo(4) Else ShowKeys; Exit; End;
    VK_F2 : Begin Command(CM_SAVE); Exit; End;
    VK_F3 : Begin Command(CM_LOAD); Exit; End;
    VK_F5 : Begin Command(CM_QSAVE); Exit; End;
    VK_F9 : Begin Command(CM_QLOAD); Exit; End;
  End;
  Case Screen Of
    SC_TITLE :
      Begin
        Case Vk Of
          VK_UP : PageMove(-1);
          VK_DOWN : PageMove(1);
          VK_LEFT : PageChange(-1);
          VK_RIGHT : PageChange(1);
          VK_NEWLINE, VK_ENTER : PageEnter;
          VK_ESC : PageBack;
          VK_BACKSPACE :
            If (TPage = TP_NEW) And (PageSel = 3) And (PlayerName <> '') Then
              PlayerName := Copy(PlayerName, 1, Length(PlayerName) - 1);
        Else
          If (TPage = TP_NEW) And (PageSel = 3) And ((Fl And KC_CHAR) <> 0) And (Ch >= 32) And (Ch < 255) And
             (Ch <> Ord(',')) And (Ch <> Ord('=')) And (Length(PlayerName) < 16) Then PlayerName := PlayerName + Chr(Ch)
          Else If (Vk = VK_SPACE) Then PageEnter
          Else KeyChar := False;
        End;
        FullDraw := 1;
      End;
    SC_INFO :
      Case Vk Of
        VK_LEFT, VK_UP : Begin InfoPage := (InfoPage + 4) Mod 5; FullDraw := 1; End;
        VK_RIGHT, VK_DOWN, VK_SPACE : Begin InfoPage := (InfoPage + 1) Mod 5; FullDraw := 1; End;
        VK_ESC, VK_NEWLINE, VK_ENTER : InfoDone;
      Else
        KeyChar := False;
      End;
    SC_INTER, SC_EPEND :
      If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Or (Vk = VK_SPACE) Or (Vk = VK_ESC) Then NextScreen
      Else KeyChar := False;
  Else
    Begin
      { en jeu }
      If PDead <> 0 Then
      Begin
        If PDeadT < 20 Then Exit;
        If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then DeathReload
        Else If Sc = SC_KR Then DeathRestart
        Else If Vk = VK_ESC Then GoTitle(TP_MAIN)
        Else KeyChar := False;
        Exit;
      End;
      If Vk = VK_ESC Then
      Begin
        If MouseCap <> 0 Then ReleaseMouse
        Else If MapView <> 0 Then
        Begin
          MapView := 0; ViewBorderDone := 0;
        End
        Else If Paused <> 0 Then TogglePause
        Else GoTitle(TP_MAIN);
        Exit;
      End;
      If (Vk = VK_PAUSE) Or (Sc = SC_KP) Then
      Begin
        If KHold[SC_KP] = 0 Then TogglePause;
        KHold[SC_KP] := FirstHold;
        Exit;
      End;
      If Paused <> 0 Then
      Begin
        KeyChar := Vk <> 0;
        Exit;
      End;
      Case Vk Of
        VK_UP : Begin Hold(KS_UP); Exit; End;
        VK_DOWN : Begin Hold(KS_DOWN); Exit; End;
        VK_LEFT : Begin Hold(KS_LEFT); Exit; End;
        VK_RIGHT : Begin Hold(KS_RIGHT); Exit; End;
        VK_TAB, VK_BACKTAB :
          Begin
            If KHold[SC_KTAB] = 0 Then
            Begin
              MapView := 1 - MapView; ViewBorderDone := 0;
            End;
            KHold[SC_KTAB] := FirstHold;
            Exit;
          End;
      End;
      If (Sc >= $02) And (Sc <= $08) Then
      Begin
        RqWeap := Sc - 1;
        Exit;
      End;
      Was := 0;
      If (Sc > 0) And (Sc < 120) Then Was := KHold[Sc];
      Case Sc Of
        SC_KW, SC_KS, SC_KA, SC_KD, SC_KE, SC_KR, SC_KC, SC_KSPACE : Hold(Sc);
        SC_KCOMMA : Begin If Was = 0 Then RqNext := -1; KHold[Sc] := FirstHold; End;
        SC_KDOT : Begin If Was = 0 Then RqNext := 1; KHold[Sc] := FirstHold; End;
        $0D, $4E : Begin If Was = 0 Then Begin ViewIdx := MinI(ViewIdx + 1, NViews - 1); ApplyView; SaveIni; SetMarks; End;
                     KHold[Sc] := FirstHold; End;
        $0C, $4A : Begin If Was = 0 Then Begin ViewIdx := MaxI(ViewIdx - 1, 0); ApplyView; SaveIni; SetMarks; End;
                     KHold[Sc] := FirstHold; End;
      Else
        KeyChar := Vk <> 0;
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Commandes d'un pas : clavier + souris + manette                       }
{ ==================================================================== }

Function Held(S : LongInt) : Boolean;
Begin
  Held := KHold[S] > 0;
End;

Procedure BuildCmds(First : Boolean);
Var St, Fwd, Side, Turn, TurnSp, Alt : LongInt;
Begin
  If TestMode <> 0 Then St := 0 Else St := KrnKbdCtl(0, 0);
  If First Then
  Begin
    St := St Or ModLatch;
    ModLatch := 0;
  End;
  KbMods := St And $0F;
  Alt := St And 8;
  Fwd := 0; Side := 0; Turn := 0;
  If Held(SC_KW) Or Held(KS_UP) Then Fwd := Fwd + 127;
  If Held(SC_KS) Or Held(KS_DOWN) Then Fwd := Fwd - 127;
  If Held(SC_KA) Then Side := Side - 127;
  If Held(SC_KD) Then Side := Side + 127;
  If Held(KS_LEFT) Then
  Begin
    If Alt <> 0 Then Side := Side - 127 Else Turn := Turn - 127;
  End;
  If Held(KS_RIGHT) Then
  Begin
    If Alt <> 0 Then Side := Side + 127 Else Turn := Turn + 127;
  End;
  CRun := Ord(((St And 3) <> 0) Or ((PdBits And PB_RUN) <> 0));
  CFwd := Clamp(Fwd + PdFwd, -127, 127);
  CSide := Clamp(Side + PdSide, -127, 127);
  Turn := Clamp(Turn + PdTurn, -127, 127);
  If CRun <> 0 Then TurnSp := 1150 Else TurnSp := 860;
  CTurn := Turn * TurnSp Div 127;
  If First Then
  Begin
    CTurn := CTurn + MouseDx * SensF[MouseSens] * 16;
    MouseDx := 0;
  End;
  CFire := Ord(((St And 4) <> 0) Or (MouseFire <> 0) Or ((PdBits And PB_FIRE) <> 0));
  CUse := Ord(Held(SC_KE) Or Held(SC_KSPACE) Or (MouseUse <> 0) Or ((PdBits And PB_USE) <> 0));
  CReload := Ord(Held(SC_KR) Or ((PdBits And PB_RELOAD) <> 0));
  CColor := Ord(Held(SC_KC) Or ((PdBits And PB_COLOR) <> 0));
  CWeap := 0; CNextW := 0;
  If First Then
  Begin
    CWeap := RqWeap; RqWeap := 0;
    CNextW := RqNext; RqNext := 0;
    If (PdNew And PB_PREV) <> 0 Then CNextW := -1;
    If (PdNew And PB_NEXT) <> 0 Then CNextW := 1;
  End;
End;

{ boutons de la manette hors du jeu (menus, pause, mort, carte) : une
  fois par tic, sur les appuis nouveaux }
Procedure PadNav;
Var B : LongInt;
Begin
  B := PdNew;
  If B = 0 Then Exit;
  Case Screen Of
    SC_TITLE :
      Begin
        If (B And PB_UP) <> 0 Then PageMove(-1);
        If (B And PB_DOWN) <> 0 Then PageMove(1);
        If (B And PB_LEFT) <> 0 Then PageChange(-1);
        If (B And PB_RIGHT) <> 0 Then PageChange(1);
        If (B And PB_OK) <> 0 Then PageEnter
        Else If (B And PB_BACK) <> 0 Then PageBack
        Else If ((B And PB_PAUSE) <> 0) And (GameOn <> 0) Then ResumeGame;
      End;
    SC_INFO :
      Begin
        If (B And (PB_LEFT Or PB_UP)) <> 0 Then InfoPage := (InfoPage + 4) Mod 5;
        If (B And (PB_RIGHT Or PB_DOWN)) <> 0 Then InfoPage := (InfoPage + 1) Mod 5;
        If (B And (PB_OK Or PB_BACK Or PB_PAUSE)) <> 0 Then InfoDone;
        FullDraw := 1;
      End;
    SC_INTER, SC_EPEND :
      If (B And (PB_OK Or PB_PAUSE)) <> 0 Then NextScreen;
    SC_PLAY :
      Begin
        If PDead <> 0 Then
        Begin
          If PDeadT < 20 Then Exit;
          If (B And PB_OK) <> 0 Then DeathReload
          Else If (B And PB_RELOAD) <> 0 Then DeathRestart
          Else If (B And PB_BACK) <> 0 Then GoTitle(TP_MAIN);
          Exit;
        End;
        If (B And PB_PAUSE) <> 0 Then
        Begin
          TogglePause;
          Exit;
        End;
        If Paused <> 0 Then
        Begin
          If (B And PB_BACK) <> 0 Then
          Begin
            Paused := 0;
            GoTitle(TP_MAIN);
          End
          Else If (B And PB_OK) <> 0 Then TogglePause;
          Exit;
        End;
        If (B And PB_MAP) <> 0 Then
        Begin
          MapView := 1 - MapView; ViewBorderDone := 0;
        End;
      End;
  End;
End;

{ ==================================================================== }
{ Dessin et copie a l'ecran                                             }
{ ==================================================================== }

Procedure AddDirty(X, Y, W, H : LongInt);
Begin
  If NDirty >= NDirtyMax Then Exit;
  DrX[NDirty] := X; DrY[NDirty] := Y; DrW[NDirty] := W; DrH[NDirty] := H;
  Inc(NDirty);
End;

Procedure BlitRect(H, X, Y, W, Hh : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := X; P[1] := CH - (Y + Hh); P[2] := X + W; P[3] := CH - Y;
  P[4] := X; P[5] := BH - (Y + Hh); P[6] := X + W; P[7] := BH - Y;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure DrawFrame(Full : Boolean);
Var S : LongInt;
Begin
  NDirty := 0;
  Case Screen Of
    SC_PLAY :
      Begin
        If ViewBorderDone = 0 Then Full := True;
        If Full Then
        Begin
          If (VW < BW) Or (VH < VAH) Or (MapView <> 0) Then DrawViewBorder;
          ViewBorderDone := 1;
        End;
        If MapView <> 0 Then
        Begin
          DrawMap;
          AddDirty(0, 0, BW, VAH);
        End
        Else
        Begin
          RenderView;
          DrawOverlay;
          If Full Then AddDirty(0, 0, BW, VAH) Else AddDirty(VX0, VY0, VW, VH);
        End;
        S := HudSignature;
        If Full Or (S <> HudSig) Or (HudDirty <> 0) Then
        Begin
          DrawHud;
          HudSig := S; HudDirty := 0;
          AddDirty(0, HudY, BW, BH - HudY);
        End;
      End;
    SC_TITLE :
      Begin
        If TPage = TP_MAIN Then DrawTitle Else DrawPage;
        AddDirty(0, 0, BW, BH);
      End;
    SC_INTER :
      Begin
        DrawInter;
        AddDirty(0, 0, BW, BH);
      End;
    SC_EPEND :
      Begin
        DrawEpEnd;
        AddDirty(0, 0, BW, BH);
      End;
  Else
    Begin
      If InfoPage = 4 Then DrawCmdPage Else DrawInfo;
      AddDirty(0, 0, BW, BH);
    End;
  End;
End;

Procedure BlitDirty(H : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NDirty - 1 Do BlitRect(H, DrX[K], DrY[K], DrW[K], DrH[K]);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  If Screen = SC_PLAY Then ViewBorderDone := 0;
  DrawFrame(True);
  BlitRect(Hps, 0, 0, BW, BH);
  FullDraw := 0;
  Dummy := WinEndPaint(Hps);
End;

{ ==================================================================== }
{ Minuterie : un tic toutes les 30 ms                                   }
{ ==================================================================== }

Procedure TimerTick;
Var K, Now, Steps, N, Cap, Hidden, T0, T1, T2 : LongInt;
    Full : Boolean;
Begin
  If Client = 0 Then Exit;
  If (Modal <> 0) Or (InDlg > 0) Then
  Begin
    SndPump(True);
    LastMs := NowMs;
    Exit;
  End;
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  Hidden := Ord((MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Or (WinQueryActiveWindow(HWND_DESKTOP) <> Frame));
  TypeSet((Hidden = 0) And (Screen = SC_PLAY));
  SndPump(True);
  If Hidden <> 0 Then
  Begin
    ReleaseMouse;
    WasActive := 0;
    PadQuiet;
    LastMs := NowMs;
    Exit;
  End
  Else If WasActive = 0 Then
  Begin
    WasActive := 1;
    FullDraw := 1;
  End;
  PadPoll;
  If PadNoteT > 0 Then
  Begin
    Dec(PadNoteT);
    If PadNote <> '' Then
    Begin
      If Screen = SC_PLAY Then Msg(PadNote);
      PadNote := '';
    End;
  End;
  MousePoll;
  PadNav;
  Now := NowMs;
  K := Now - LastMs;
  LastMs := Now;
  If (K < 0) Or (K > 1000) Then K := StepMs;
  AccMs := AccMs + K;
  Steps := AccMs Div StepMs;
  AccMs := AccMs Mod StepMs;
  { 4 pas au plus par image : sous 8 images par seconde, le jeu ralentit }
  If Steps > 4 Then Steps := 4;
  For N := 1 To Steps Do
  Begin
    If Screen = SC_PLAY Then
    Begin
      BuildCmds(N = 1);
      GameStep;
      DecayKeys;
    End;
    Inc(Tick);
  End;
  If (Screen = SC_PLAY) And (PDead <> 0) And (GMode = GM_SURV) And (HsDone = 0) Then Abandon;
  If (Screen <> LastScreen) Or (CurLev <> LastLev) Then
  Begin
    LastScreen := Screen; LastLev := CurLev;
    FullDraw := 1;
    If Screen <> SC_PLAY Then ReleaseMouse;
  End;
  If (Steps = 0) And (FullDraw = 0) Then Exit;
  If Screen <> SC_PLAY Then
  Begin
    Inc(AnimN);
    If (AnimN Mod 3 <> 0) And (FullDraw = 0) Then Exit;
    Inc(SnowPh);
  End
  Else If (Paused <> 0) And (FullDraw = 0) Then Exit;
  Full := FullDraw <> 0;
  FullDraw := 0;
  T0 := NowMs;
  SampleMods;
  DrawFrame(Full);
  SampleMods;
  T1 := NowMs;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitDirty(Hps);
  Dummy := WinReleasePS(Hps);
  SampleMods;
  T2 := NowMs;
  If (T1 >= T0) And (T1 - T0 < 2000) Then RenderMs := (RenderMs * 3 + (T1 - T0)) Div 4;
  If (T2 >= T1) And (T2 - T1 < 2000) Then BlitMs := (BlitMs * 3 + (T2 - T1)) Div 4;
  If (PerfOn <> 0) And (Screen = SC_PLAY) And (Paused = 0) And (MapView = 0) Then
  Begin
    If PerfN = 0 Then
    Begin
      PerfT0 := T0; PerfR := 0; PerfB := 0;
    End;
    Inc(PerfN);
    If T1 >= T0 Then PerfR := PerfR + T1 - T0;
    If T2 >= T1 Then PerfB := PerfB + T2 - T1;
    If PerfN = 101 Then
    Begin
      K := T2 - PerfT0;
      If K <= 0 Then K := 1;
      Log('PERF : 100 images en ' + IStr(K) + ' ms (' + IStr(100000 Div K) + ' img/s), rendu ' + IStr(PerfR Div 101) +
          ' ms, GpiDrawBits ' + IStr(PerfB Div 101) + ' ms, vue ' + IStr(VW) + 'x' + IStr(VH) + ' detail ' +
          IStr(2 - DetS) + ', niveau ' + IStr(CurLev + 1) + ', Smilings ' + IStr(NAct));
      PerfN := 0;
    End;
  End;
End;

Function MainProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
    X, Y : LongInt;
Begin
  MainProc := 0;
  Case Msg_ Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        X := S16(Lo16(Mp1)); Y := CH - 1 - S16(Hi16(Mp1));
        Case Screen Of
          SC_PLAY :
            If PDead <> 0 Then
            Begin
              If PDeadT >= 20 Then DeathReload;
            End
            Else If Paused <> 0 Then TogglePause
            Else If Y < VAH Then
            Begin
              CaptureMouse;
              MouseFire := 1;
            End;
          SC_TITLE : PageClick(X, Y);
          SC_INFO :
            Begin
              InfoPage := (InfoPage + 1) Mod 5;
              FullDraw := 1;
            End;
          SC_INTER, SC_EPEND : NextScreen;
        End;
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        MouseFire := 0;
        MainProc := 1;
      End;
    WM_BUTTON2DOWN :
      Begin
        If (Screen = SC_PLAY) And (PDead = 0) Then MouseUse := 1
        Else If Screen = SC_INFO Then InfoDone
        Else If Screen = SC_TITLE Then PageBack;
        MainProc := 1;
      End;
    WM_BUTTON2UP :
      Begin
        MouseUse := 0;
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU :
      Begin
        MenuUp := 1;
        ReleaseMouse;
      End;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        Abandon;
        ReleaseMouse;
        TypeSet(False);
        SaveIni;
        SndStop;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;
{ ==================================================================== }
{ Essais (/TEST) : resultats sur COM1                                   }
{ ==================================================================== }

{ les essais et le banc (/BENCH) sont compiles sans l'optimiseur : le
  banc coute le meme temps avec et sans les optimisations mesurees }
{$OPTIMIZATION OFF}

Var
  TOk, TBad, TN : LongInt;
  SimDist : Array[0..MCells - 1] Of LongInt;

Procedure Check(B : Boolean; S : String);
Begin
  Inc(TN);
  If B Then
  Begin
    Inc(TOk);
    Log('OK     ' + S);
  End
  Else
  Begin
    Inc(TBad);
    Log('ECHEC  ' + S);
  End;
End;

{ salle d'essai : 10 x 10 cases vides (10..19), murs autour }
Procedure TRoom;
Var X, Y, K : LongInt;
Begin
  FillChar(MKind, MCells, MK_WALL);
  FillChar(MTex, MCells, 0);
  FillChar(MFloor, MCells, T_FLOOR0);
  FillChar(MCeil, MCells, T_CEIL0);
  FillChar(MFlag, MCells, 0);
  FillChar(MLight, MCells, 12);
  FillChar(MLBase, MCells, 12);
  FillChar(MDoor, MCells, 0);
  FillChar(MFPaint, MCells, 0);
  FillChar(MZone, MCells, 0);
  FillChar(MSecId, MCells, 0);
  FillChar(MPaint, SizeOf(MPaint), 0);
  For K := 0 To MCells - 1 Do MLift[K] := -1;
  For Y := 10 To 19 Do
    For X := 10 To 19 Do MKind[Y * 64 + X] := MK_EMPTY;
  NDoor := 0; NSecW := 0; NItem := 0; NDec := 0; NAct := 0; NSecret := 0;
  For K := 0 To MaxSec - 1 Do SecFound[K] := 0;
  ResetLevelState;
  BossRoom := -1; LevEp := 0; LevIdx := 0; LevFlags := 0; CurLev := 0;
  GDiff := 2; GMode := GM_CAMP; GodMode := 0; GameOn := 1; Screen := SC_PLAY;
  PHp := 100; PArm := 0; PArmT := 0; AmMul := 1; PCol := PC_MULTI;
  For K := 0 To 4 Do PColN[K] := 0;
  PX := 12 * FU + 512; PY := 15 * FU + 512; PA := 0; PA16 := 0;
  CFwd := 0; CSide := 0; CTurn := 0; CFire := 0; CUse := 0; CRun := 0; CReload := 0; CWeap := 0; CNextW := 0; CColor := 0;
  CUsePrev := 0; CFirePrev := 0; CColorPrev := 0; CReloadPrev := 0;
  TotalEn := 0; TotalIt := 0; Score := 0; LevScore := 0;
End;

{ ---- manette : decodage ---- }
Procedure TestPad;
Begin
  PdBits := 0;
  PadDecode(0, 0, 0, 0, 0, 0, 0, -1);
  Check((PdFwd = 0) And (PdSide = 0) And (PdTurn = 0) And (PdBits = 0), 'manette : repos (chapeau -1) = aucune commande');
  PadDecode(0, 0, 0, 32767, 0, 0, 0, -1);
  Check((PdFwd = 127) And ((PdBits And PB_UP) <> 0), 'manette : stick gauche en haut = avancer + haut');
  PadDecode(0, 0, 0, -32768, 0, 0, 0, -1);
  Check((PdFwd = -127) And ((PdBits And PB_DOWN) <> 0), 'manette : stick gauche en bas = reculer + bas');
  PadDecode(0, 0, 5000, 0, 0, 0, 0, -1);
  Check(PdSide = 0, 'manette : zone morte du stick gauche');
  PadDecode(0, 0, 20000, 0, 0, 0, 0, -1);
  Check((PdSide = 78) And ((PdBits And PB_RIGHT) <> 0), 'manette : stick gauche a droite = pas de cote droit (78)');
  PadDecode(0, 0, 0, 0, -32768, 0, 0, -1);
  Check(PdTurn = -127, 'manette : stick droit a gauche = tourner a gauche');
  PadDecode(0, 0, 0, 0, 0, 0, 0, 0);
  Check((PdFwd = 127) And ((PdBits And PB_UP) <> 0), 'manette : chapeau 0 (haut) = avancer');
  PadDecode(0, 0, 0, 0, 0, 0, 0, 2);
  Check((PdTurn = 127) And ((PdBits And PB_RIGHT) <> 0), 'manette : chapeau 2 (droite) = tourner a droite');
  PadDecode(0, 0, 0, 0, 0, 0, 0, 4);
  Check((PdFwd = -127) And ((PdBits And PB_DOWN) <> 0), 'manette : chapeau 4 (bas) = reculer');
  PadDecode(0, 0, 0, 0, 0, 0, 0, 6);
  Check((PdTurn = -127) And ((PdBits And PB_LEFT) <> 0), 'manette : chapeau 6 (gauche) = tourner a gauche');
  PadDecode(GB_UP Or GB_RIGHT, 0, 0, 0, 0, 0, 0, -1);
  Check((PdFwd = 127) And (PdTurn = 127), 'manette : croix (boutons) haut + droite');
  PadDecode(GB_A, 0, 0, 0, 0, 0, 0, -1);
  Check((PdBits And (PB_FIRE Or PB_OK)) = (PB_FIRE Or PB_OK), 'manette : A = tirer et valider');
  PadDecode(0, 0, 0, 0, 0, 0, 200, -1);
  Check((PdBits = PB_FIRE), 'manette : gachette droite = tirer seulement');
  PadDecode(0, 0, 0, 0, 0, 0, 50, -1);
  Check(PdBits = 0, 'manette : gachette droite peu enfoncee = rien');
  PadDecode(GB_B, 0, 0, 0, 0, 0, 0, -1);
  Check(PdBits = PB_USE Or PB_BACK, 'manette : B = ouvrir et retour');
  PadDecode(GB_X, 0, 0, 0, 0, 0, 0, -1);
  Check(PdBits = PB_RELOAD, 'manette : X = recharger');
  PadDecode(GB_Y, 0, 0, 0, 0, 0, 0, -1);
  Check(PdBits = PB_MAP, 'manette : Y = carte');
  PadDecode(GB_LB, 0, 0, 0, 0, 0, 0, -1);
  Check(PdBits = PB_PREV, 'manette : LB = arme precedente');
  PadDecode(GB_RB, 0, 0, 0, 0, 0, 0, -1);
  Check(PdBits = PB_NEXT, 'manette : RB = arme suivante');
  PadDecode(GB_MENU, 0, 0, 0, 0, 0, 0, -1);
  Check(PdBits = PB_PAUSE, 'manette : Menu = pause');
  PadDecode(GB_VIEW, 0, 0, 0, 0, 0, 0, -1);
  Check(PdBits = PB_COLOR, 'manette : View = couleur de la peinture');
  PadDecode(GB_LS, 0, 0, 0, 0, 0, 0, -1);
  Check(PdBits = PB_RUN, 'manette : clic du stick gauche = courir');
  PadDecode(0, 0, 0, 0, 0, 200, 0, -1);
  Check(PdBits = PB_RUN, 'manette : gachette gauche = courir');
  PadDecode(GB_A, PB_FIRE Or PB_OK, 0, 0, 0, 0, 0, -1);
  Check(PdNew = 0, 'manette : bouton tenu = pas de nouvel appui');
  PadDecode(GB_A Or GB_RB, PB_FIRE Or PB_OK, 0, 0, 0, 0, 0, -1);
  Check(PdNew = PB_NEXT, 'manette : nouvel appui detecte (RB)');
  { commandes du jeu tirees de la manette }
  ResetInput;
  PadDecode(GB_RB, 0, 0, 32767, -32768, 0, 200, -1);
  BuildCmds(True);
  Check((CFwd = 127) And (CTurn < 0) And (CFire = 1) And (CNextW = 1), 'manette -> jeu : avancer, tourner, tirer, arme suivante');
  PadDecode(GB_B Or GB_X Or GB_VIEW, 0, 0, 0, 0, 200, 0, -1);
  BuildCmds(True);
  Check((CUse = 1) And (CReload = 1) And (CColor = 1) And (CRun = 1) And (CFwd = 0), 'manette -> jeu : ouvrir, recharger, couleur, courir');
  PadReset;
End;

{ ---- clavier : touches tenues sans relachement ---- }
Procedure TestKeys;
Var K : LongInt;
    B : Boolean;
Begin
  ResetInput; PadReset;
  FirstHold := 10; RepHold := 4; KbMods := 0;
  Screen := SC_PLAY; PDead := 0; Paused := 0;
  B := KeyChar(KC_SCANCODE Or KC_CHAR Or (SC_KW Shl 24), Ord('w'));
  Check(B And (KHold[SC_KW] = FirstHold), 'clavier : W (code 11h) tenu');
  BuildCmds(True);
  Check(CFwd = 127, 'clavier : W = avancer');
  B := KeyChar(KC_SCANCODE Or KC_CHAR Or (SC_KS Shl 24), Ord('s'));
  Check((KHold[SC_KW] = 0) And (KHold[SC_KS] > 0), 'clavier : S annule W');
  For K := 1 To 12 Do DecayKeys;
  Check(KHold[SC_KS] = 0, 'clavier : une touche qui ne se repete plus est relachee');
  B := KeyChar(KC_SCANCODE Or KC_CHAR Or (SC_KW Shl 24), Ord('z'));
  B := KeyChar(KC_SCANCODE Or KC_CHAR Or (SC_KD Shl 24), Ord('d'));
  For K := 1 To 30 Do
  Begin
    If K Mod 2 = 0 Then B := KeyChar(KC_SCANCODE Or KC_CHAR Or (SC_KD Shl 24), Ord('d'));
    DecayKeys;
  End;
  BuildCmds(True);
  Check((CFwd = 127) And (CSide = 127), 'clavier : W reste tenu pendant que D se repete');
  For K := 1 To 12 Do DecayKeys;
  BuildCmds(True);
  Check((CFwd = 0) And (CSide = 0), 'clavier : tout est relache quand plus rien ne se repete');
  B := KeyChar(KC_VIRTUALKEY, VK_LEFT Shl 16);
  BuildCmds(True);
  Check(CTurn < 0, 'clavier : fleche gauche = tourner a gauche');
  B := KeyChar(KC_SCANCODE Or KC_KEYUP Or (SC_KW Shl 24), 0);
  Check(KHold[SC_KW] = 0, 'clavier : un relachement signale est pris tel quel');
  B := KeyChar(KC_SCANCODE Or ($04 Shl 24), Ord('3'));
  BuildCmds(True);
  Check(CWeap = 3, 'clavier : touche 3 (code 04h, aussi en AZERTY) = arme 3');
  ResetInput;
End;

{ ---- lancer de rayons ---- }
Procedure TestRay;
Var Ex, A, Got, Want : LongInt;
Begin
  TRoom;
  ViewIdx := 5; DetLow := 0;
  SetupView;
  PA := 0; CosP := CosA(PA); SinP := SinA(PA);
  CastColumn(RW Div 2);
  Check(AbsI(ZB[RW Div 2] - 7680) <= 16, 'rayon : mur a 7,5 cases droit devant (' + IStr(ZB[RW Div 2]) + ')');
  PA := 1024; CosP := CosA(PA); SinP := SinA(PA);
  CastColumn(RW Div 2);
  Check(AbsI(ZB[RW Div 2] - 4608) <= 16, 'rayon : mur a 4,5 cases vers +y (' + IStr(ZB[RW Div 2]) + ')');
  { angle quelconque : distance perpendiculaire comparee au calcul flottant }
  PX := 15 * FU + 100; PY := 14 * FU + 700;
  Ex := 0;
  For A := 0 To 15 Do
  Begin
    PA := A * 256 + 37; CosP := CosA(PA); SinP := SinA(PA);
    CastColumn(RW Div 2);
    Got := ZB[RW Div 2];
    { murs interieurs x = 10..19 : distance au bord de la salle }
    If CosP > 0 Then Want := (20 * FU - PX) * 16384 Div CosP Else If CosP < 0 Then Want := (10 * FU - PX) * 16384 Div CosP
    Else Want := 1000000;
    If SinP > 0 Then Want := MinI(Want, (20 * FU - PY) * 16384 Div SinP)
    Else If SinP < 0 Then Want := MinI(Want, (10 * FU - PY) * 16384 Div SinP);
    If AbsI(Got - Want) > 24 + Want Div 100 Then Inc(Ex);
  End;
  Check(Ex = 0, 'rayon : 16 directions conformes au calcul exact');
  RenderView;
  Ex := 0;
  For A := 0 To RW - 1 Do
    If VB[(RH Div 2) * RW + A] <> 0 Then Inc(Ex);
  Check(Ex > RW Div 2, 'rayon : image de la vue dessinee (' + IStr(Ex) + ' points)');
End;

{ ---- collisions ---- }
Procedure TestCollide;
Var X, Y : LongInt;
    B : Boolean;
Begin
  TRoom;
  X := 19 * FU + 512; Y := 15 * FU + 512;
  B := MoveSlide(X, Y, 600, 0, PR, -1);
  Check(B And (X = 19 * FU + 512), 'collision : arret contre le mur');
  X := 19 * FU + 512; Y := 15 * FU + 512;
  B := MoveSlide(X, Y, 600, 300, PR, -1);
  Check(B And (X = 19 * FU + 512) And (Y = 15 * FU + 812), 'collision : glissement le long du mur');
  X := 15 * FU; Y := 15 * FU;
  B := MoveSlide(X, Y, 100, -100, PR, -1);
  Check((Not B) And (X = 15 * FU + 100), 'collision : deplacement libre');
  NAct := 0;
  AddActor(15 * 64 + 16, AT_ORD);
  X := 16 * FU - 100; Y := 15 * FU + 512;
  B := MoveSlide(X, Y, 300, 0, PR, -1);
  Check(B, 'collision : un Smiling bloque le passage');
End;

{ ---- portes, cles, interrupteurs, mur secret ---- }
Procedure TestDoors;
Var D, D2, S, Y, K, C : LongInt;
Begin
  TRoom;
  For Y := 10 To 19 Do MKind[Y * 64 + 16] := MK_WALL;
  D := AddDoor(15 * 64 + 16, DL_RED);
  PX := 15 * FU + 512; PY := 15 * FU + 512; PA := 0; PA16 := 0;
  PKeys := 0;
  UseAction;
  Check(DState[D] = 0, 'porte rouge : fermee sans la cle');
  PKeys := 1 Shl DL_RED;
  UseAction;
  For K := 1 To 20 Do UpdateDoors;
  Check((DState[D] = 2) And Not Solid(15 * 64 + 16), 'porte rouge : ouverte avec la cle, passage libre');
  For K := 1 To 200 Do UpdateDoors;
  Check((DState[D] = 0) And Solid(15 * 64 + 16), 'porte rouge : se referme seule');
  { interrupteur }
  D2 := AddDoor(12 * 64 + 16, DL_SWITCH);
  PlayerDoor(D2, False);
  Check(DState[D2] = 0, 'porte a interrupteur : ne s''ouvre pas a la main');
  C := 17 * 64 + 16;
  MKind[C] := MK_SWITCH; MTex[C] := T_SWOFF; MDoor[C] := D2 + 1;
  PX := 15 * FU + 512; PY := 17 * FU + 512;
  UseAction;
  For K := 1 To 20 Do UpdateDoors;
  Check((MTex[C] = T_SWON) And (DState[D2] = 2), 'interrupteur : la porte s''ouvre');
  { mur secret et salle secrete }
  S := AddSecretWall(13 * 64 + 16, 1, 0);
  MSecId[13 * 64 + 17] := 1; NSecret := 1;
  PX := 15 * FU + 512; PY := 13 * FU + 512;
  Check(Solid(13 * 64 + 16), 'mur secret : plein au depart');
  UseAction;
  For K := 1 To 40 Do UpdateSecrets;
  Check((SwState[S] = 2) And Not Solid(13 * 64 + 16), 'mur secret : recule et libere le passage');
  Score := 0; Secrets := 0;
  PX := 17 * FU + 512;
  PlayerStep;
  Check((Secrets = 1) And (Score = 1000), 'salle secrete : trouvee (+1000)');
  { porte du gardien }
  D := AddDoor(18 * 64 + 16, DL_BOSS);
  BossDown := 0;
  PlayerDoor(D, True);
  Check(DState[D] = 0, 'porte du gardien : fermee tant que le chef est debout');
  BossDown := 1;
  PlayerDoor(D, True);
  Check(DState[D] = 1, 'porte du gardien : s''ouvre apres le chef');
End;

{ ---- degats, armure, difficulte ---- }
Procedure TestDamage;
Begin
  TRoom;
  PHp := 100; PArm := 100; PArmT := 1;
  HurtPlayer(30, PX + 1000, PY);
  Check((PHp = 80) And (PArm = 90), 'armure (manteau) : absorbe un tiers');
  PHp := 100; PArm := 200; PArmT := 2;
  HurtPlayer(30, PX, PY + 1000);
  Check((PHp = 85) And (PArm = 185), 'armure magique : absorbe la moitie');
  PArm := 0; PHp := 100; GDiff := 0;
  HurtPlayer(20, PX, PY);
  Check(PHp = 90, 'difficulte 1 : degats 50 %');
  PHp := 100; GDiff := 4;
  HurtPlayer(20, PX, PY);
  Check(PHp = 60, 'difficulte 5 : degats 200 %');
  GDiff := 2; PHp := 100; GodMode := 1;
  HurtPlayer(50, PX, PY);
  Check(PHp = 100, 'mode /DIEU : invincible');
  GodMode := 0; PInvT := 100;
  HurtPlayer(50, PX, PY);
  Check(PHp = 100, 'etoile magique : invincible');
  PInvT := 0; PHp := 10;
  HurtPlayer(30, PX, PY);
  Check((PHp = 0) And (PDead = 1), 'sante 0 : le pere Noel s''effondre');
  PDead := 0; PHp := 100;
  HurtPlayer(10, PX, PY - 2000);
  Check(PHurtLook <> 0, 'visage : regarde d''ou vient le coup');
End;

{ ---- armes ---- }
Function LiveProj : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxProj - 1 Do
    If BLife[K] > 0 Then Inc(N);
  LiveProj := N;
End;

Procedure TestWeapons;
Var K, N : LongInt;
Begin
  TRoom;
  Check((WDmg[1] = 10) And (WDmg[2] = 15) And (WDmg[3] * 7 = 70) And (WDmg[4] = 12) And (WDmg[5] = 150) And
        (WDmg[6] = 25) And (WDmg[7] = 600), 'armes : degats 10, 15, 70, 12, 150, 25, 600');
  NewGame(GM_CAMP, 0, 2);
  Check((PWeap[1] = 1) And (PWeap[2] = 1) And (WClip[2] + Am[1] = 50) And (CurW = 2), 'depart : pinceau, pistolet, 50 billes');
  TRoom;
  For K := 1 To NWeap Do PWeap[K] := 1;
  CurW := 2; WClip[2] := 12; Am[1] := 30; WCool := 0; WReloadT := 0; WSwitchT := 0;
  FireWeapon;
  Check((WClip[2] = 11) And (LiveProj = 1), 'pistolet : une bille, chargeur -1');
  WClip[2] := 0; WCool := 0;
  StartReload;
  For K := 1 To 40 Do PlayerStep;
  Check((WClip[2] = 12) And (Am[1] = 18), 'pistolet : rechargement (R)');
  CurW := 3; WClip[3] := 4; Am[2] := 10; WCool := 0; N := LiveProj;
  FireWeapon;
  Check(LiveProj - N = 7, 'fusil : 7 billes par cartouche');
  CurW := 1; WCool := 0; N := Am[1];
  FireWeapon;
  Check(Am[1] = N, 'pinceau : sans munitions');
  CurW := 7; WClip[7] := 1; Am[5] := 0; WCool := 0;
  FireWeapon;
  Check(WClip[7] = 0, 'canon apocalypse : une capsule');
  PWeap[5] := 0; CurW := 2; WantW := 0;
  SelectWeapon(5);
  Check((WantW = 0) Or (WantW = 2), 'armes : impossible de prendre une arme absente');
  PWeap[5] := 1; Am[3] := 4;
  SelectWeapon(5);
  Check(WantW = 5, 'armes : changement d''arme (5)');
  { recharge automatique quand le chargeur est vide }
  CurW := 4; WantW := 0; WSwitchT := 0; WClip[4] := 0; Am[1] := 100; WCool := 0; WReloadT := 0;
  PlayerStep;
  Check(WReloadT > 0, 'mitraillette : rechargement automatique');
End;

{ ---- objets et plafonds ---- }
Procedure TestItems;
Begin
  TRoom;
  NItem := 1; IAlive[0] := 1;
  PHp := 95; IKind[0] := IT_COOKIE;
  Check(TakeItem(0) And (PHp = 100), 'biscuit : sante plafonnee a 100 %');
  Check(Not TakeItem(0), 'biscuit : laisse sur place a 100 %');
  PHp := 150; IKind[0] := IT_GIFT;
  Check(TakeItem(0) And (PHp = 200), 'cadeau magique : jusqu''a 200 %');
  Am[1] := 195; IKind[0] := IT_BALLBOX; AmMul := 1;
  Check(TakeItem(0) And (Am[1] = 200), 'billes : plafond 200');
  IKind[0] := IT_SACK;
  Check(TakeItem(0) And (AmmoMax(1) = 400) And (AmMul = 2), 'sac magique : capacite doublee');
  PArm := 50; IKind[0] := IT_COAT;
  Check(TakeItem(0) And (PArm = 100) And (PArmT = 1), 'manteau renforce : armure 100');
  IKind[0] := IT_KEYB; PKeys := 0;
  Check(TakeItem(0) And ((PKeys And (1 Shl DL_BLUE)) <> 0), 'cle bleue ramassee');
  IKind[0] := IT_PIGY; PColN[PC_YEL] := 0;
  Check(TakeItem(0) And (PColN[PC_YEL] = 40) And (PCol = PC_YEL), 'pot de pigment jaune : 40 charges');
  PWeap[4] := 0; IKind[0] := IT_W4;
  Check(TakeItem(0) And (PWeap[4] = 1) And (WantW = 4), 'mitraillette ramassee et prise en main');
  GDiff := 0; Am[2] := 0; IKind[0] := IT_SHELLS;
  Check(TakeItem(0) And (Am[2] = 16), 'difficulte 1 : munitions 200 %');
  GDiff := 4; Am[2] := 0;
  Check(TakeItem(0) And (Am[2] = 4), 'difficulte 5 : munitions 50 %');
  GDiff := 2;
End;

{ ---- Smilings : etats, couleurs, cracheur, multiplicateur ---- }
Procedure TestAI;
Var A, K, N, Pn, F, X0, Y0, D1, D2 : LongInt;
    Ok : Boolean;
Begin
  TRoom;
  PX := 11 * FU + 512; PY := 15 * FU + 512; PA := 0;
  AddActor(15 * 64 + 17, AT_ORD);
  A := 0;
  AAng[A] := 2048;
  ComputeFlow;
  Check(AState[A] = S_IDLE, 'Smiling : au repos au depart');
  For K := 1 To 14 Do
  Begin
    Inc(LevTicks);
    ActorStep(A);
  End;
  Check((AState[A] = S_ALERT) Or (AState[A] = S_CHASE), 'Smiling : repos -> alerte quand il voit le joueur');
  For K := 1 To 12 Do
  Begin
    Inc(LevTicks);
    ActorStep(A);
  End;
  Check((AState[A] = S_CHASE) Or (AState[A] = S_ATTACK), 'Smiling : alerte -> poursuite');
  AHp[A] := 20; AMaxHp[A] := 20; AState[A] := S_CHASE;
  Check(ActorFrame(A) Mod NAF <= AF_WALK + 1, 'expression 100 % : ravi');
  AHp[A] := 14;
  F := ActorFrame(A) Mod NAF;
  Check((F = AF_WORRY) Or (F = AF_WORRY + 1), 'expression 70 % : inquiet');
  AHp[A] := 8;
  F := ActorFrame(A) Mod NAF;
  Check((F = AF_SCARED) Or (F = AF_SCARED + 1), 'expression 40 % : effraye');
  { attaque au corps a corps }
  AcX[A] := PX + 600; AcY[A] := PY; ACool[A] := 0; ADizzy[A] := 0; AGlue[A] := 0; AHp[A] := 20;
  ActorStep(A);
  Check(AState[A] = S_ATTACK, 'Smiling : poursuite -> attaque pres du joueur');
  PHp := 100;
  For K := 1 To 12 Do ActorStep(A);
  Check((PHp < 100) And (AState[A] = S_CHASE), 'Smiling : l''attaque touche, retour a la poursuite');
  { douleur }
  AHp[A] := 5000; AMaxHp[A] := 5000; Ok := False;
  For K := 1 To 30 Do
  Begin
    AState[A] := S_CHASE;
    HurtActor(A, 1, PC_MULTI, 10, 10, H_RED);
    If AState[A] = S_PAIN Then Ok := True;
  End;
  Check(Ok, 'Smiling : douleur quand il est touche');
  { couleurs }
  AHp[A] := 1000;
  HurtActor(A, 10, PC_RED, 10, 10, H_RED);
  Check(AHp[A] = 985, 'peinture rouge : degats x 1,5');
  HurtActor(A, 10, PC_BLUE, 10, 10, H_BLUE);
  Check(ASlow[A] = 90, 'peinture bleue : ralentit');
  HurtActor(A, 10, PC_YEL, 10, 10, H_YEL);
  Check(ADizzy[A] = 60, 'peinture jaune : etourdit');
  HurtActor(A, 10, PC_GRN, 10, 10, H_GRN);
  Check(AGlue[A] = 45, 'peinture verte : colle sur place');
  K := 0;
  For N := 0 To 1023 Do
    If AMask[A * 1024 + N] <> 0 Then Inc(K);
  Check(K > 20, 'peinture visible sur le Smiling (' + IStr(K) + ' points)');
  { blinde }
  AddActor(12 * 64 + 17, AT_ARM);
  HurtActor(1, 10, PC_MULTI, 10, 10, H_RED);
  Check(AHp[1] = 195, 'Smiling blinde : resiste a la peinture (moitie)');
  { neutralise }
  Kills := 0; Score := 0;
  HurtActor(A, 5000, PC_MULTI, 10, 10, H_RED);
  Check((AState[A] = S_DEAD) And (Kills = 1) And (Score = 100), 'Smiling neutralise : +100, compte');
  F := ActorFrame(A) Mod NAF;
  Check((F = AF_FALL) Or (F = AF_DOWN) Or (F = AF_DOWN2), 'expression 0 % : effondre en pleurs');
  { cracheur : englue le joueur }
  TRoom;
  PX := 11 * FU + 512; PY := 15 * FU + 512;
  AddActor(15 * 64 + 17, AT_SPIT);
  DoAttack(0);
  Check(LiveProj = 1, 'cracheur : crache de la gelee');
  PHp := 100; PSlowT := 0;
  For K := 1 To 80 Do UpdateProj;
  Check((PSlowT > 0) And (PHp < 100), 'cracheur : le joueur est englue');
  X0 := PX; PVx := 0; PVy := 0; CFwd := 127; PA := 0; PA16 := 0;
  PlayerStep;
  D1 := PX - X0;
  PSlowT := 0; X0 := PX; PVx := 0; PVy := 0;
  PlayerStep;
  D2 := PX - X0;
  Check((D1 > 0) And (D1 * 3 < D2 * 2), 'cracheur : vitesse reduite (' + IStr(D1) + ' / ' + IStr(D2) + ')');
  CFwd := 0;
  { multiplicateur }
  TRoom;
  PX := 11 * FU + 512; PY := 11 * FU + 512;
  AddActor(16 * 64 + 16, AT_MULT);
  N := NAct; Pn := TotalEn;
  For K := 1 To 3 Do DoAttack(0);
  Check((NAct > N) And (ASumm[NAct - 1] = 0) And (TotalEn > Pn), 'multiplicateur : fait naitre des Smilings (' + IStr(NAct - N) + ')');
  { Apocalypse absolue : relevement }
  TRoom;
  PX := 11 * FU + 512; PY := 11 * FU + 512;
  AddActor(18 * 64 + 18, AT_ORD);
  AState[0] := S_DEAD; ADeadT[0] := 0; GDiff := 4; Ok := False;
  For K := 1 To 20000 Do
    If Not Ok Then
    Begin
      ActorStep(0);
      If AState[0] <> S_DEAD Then Ok := True;
    End;
  Check(Ok, 'Apocalypse absolue : un Smiling neutralise se releve');
  GDiff := 2;
  Y0 := 0;
  If Y0 = 0 Then;
End;

{ ---- couleurs de peinture et score ---- }
Procedure TestColorScore;
Var K : LongInt;
Begin
  TRoom;
  PCol := PC_MULTI; CColor := 1; CColorPrev := 0;
  PlayerStep;
  Check(PCol = PC_MULTI, 'couleur : multicolore sans pigment');
  PColN[PC_BLUE] := 40; CColor := 1; CColorPrev := 0;
  PlayerStep;
  Check(PCol = PC_BLUE, 'couleur : touche C -> bleu (pigment)');
  CColor := 0;
  CurW := 2; WClip[2] := 5; WCool := 0; WReloadT := 0; WSwitchT := 0;
  FireWeapon;
  Check(PColN[PC_BLUE] = 39, 'couleur : une charge de pigment par tir');
  { peinture sur les murs }
  PA := 0; PX := 18 * FU + 512; PY := 15 * FU + 512;
  For K := 1 To 30 Do UpdateProj;
  CurW := 1; WCool := 0;
  FireWeapon;
  Check(MPaint[(15 * 64 + 20) * 4] <> 0, 'peinture : tache sur le mur vise');
  { score de fin de niveau }
  Score := 0; LevScore := 0; CurLev := 3; ExitKind := EX_NORMAL; TotalEn := 5; Kills := 5; NSecret := 2; Secrets := 2;
  FinishLevel;
  Check((Score = 12000) And (NextLev = 4), 'score : sortie 2000 + tous les Smilings 5000 + tous les secrets 5000');
  Score := 0; CurLev := 2; ExitKind := EX_SECRET; Kills := 0;  Secrets := 0;
  FinishLevel;
  Check(NextLev = 8, 'sortie secrete 1-3 -> niveau secret 1-9');
  CurLev := 8; ExitKind := EX_NORMAL;
  FinishLevel;
  Check(NextLev = 3, 'niveau secret 1-9 -> retour au niveau 1-4');
  CurLev := 7; ExitKind := EX_NORMAL;
  FinishLevel;
  Check((EpEndShow = 1) And (NextLev = 9), 'fin de l''episode 1 -> episode 2');
  CurLev := 25; ExitKind := EX_VICTORY;
  FinishLevel;
  Check((EpEndShow = 3) And (NextLev = -1), 'machine arretee : victoire');
  Score := 0; CurLev := 4; ExitKind := EX_TIMEOUT;
  FinishLevel;
  Check((Score = 0) And (NextLev = 4), 'contre-la-montre : temps ecoule, le niveau recommence');
  ExitKind := EX_NONE;
  Score := 0;
  AddScore(ATScore[AT_KING]);
  Check(Score = 10000, 'score : Roi des Smilings 10000');
End;

{ ---- les 27 niveaux : faisabilite ---- }
Procedure TestLevels;
Var L, F, Bad, BadS, BadX, NoKey, NoSec, NoBoss, C, D, K, N : LongInt;
    Msg2 : String;
Begin
  Bad := 0; BadS := 0; BadX := 0; NoKey := 0; NoSec := 0; NoBoss := 0;
  Msg2 := '';
  For L := 0 To 27 Do
  Begin
    GMode := GM_CAMP; GDiff := 2;
    GenLevel(L);
    PopulateLevel(L, 2, GM_CAMP);
    F := Feasible;
    If (F And 1) <> 0 Then
    Begin
      Inc(Bad); Msg2 := Msg2 + ' ' + IStr(L + 1);
    End;
    If (F And 2) <> 0 Then Inc(BadS);
    If (F And 4) <> 0 Then Inc(BadX);
    If L < 27 Then
    Begin
      If NSecret < 1 Then Inc(NoSec);
      N := 0;
      For D := 0 To NDoor - 1 Do
        If (DLock[D] >= DL_RED) And (DLock[D] <= DL_YELLOW) Then Inc(N);
      If (L Mod 9 >= 1) And (N = 0) Then Inc(NoKey);
      If (L Mod 9 = 7) And (BossRoom < 0) Then Inc(NoBoss);
    End;
    K := 0;
    For C := 0 To MCells - 1 Do
      If MKind[C] = MK_EXIT Then Inc(K);
    If (L < 27) And (L <> 25) And (K = 0) Then
    Begin
      Inc(Bad); Msg2 := Msg2 + ' x' + IStr(L + 1);
    End;
  End;
  Check(Bad = 0, 'niveaux : les 27 niveaux et l''arene ont une sortie atteignable' + Msg2);
  Check(BadS = 0, 'niveaux : tous les secrets sont atteignables');
  Check(BadX = 0, 'niveaux : les sorties secretes sont atteignables');
  Check(NoSec = 0, 'niveaux : au moins un secret par niveau');
  Check(NoKey = 0, 'niveaux : au moins une porte a cle a partir du niveau 2');
  Check(NoBoss = 0, 'niveaux : un chef au niveau 8 de chaque episode');
  { la machine a sourires du dernier niveau }
  GenLevel(25); PopulateLevel(25, 2, GM_CAMP);
  K := 0;
  For C := 0 To MCells - 1 Do
    If MKind[C] = MK_MACHINE Then Inc(K);
  Check((K > 0) And (BossRoom >= 0) And (AcT[BossRoom] = AT_KING), 'niveau 3-8 : le Roi des Smilings et sa machine');
  { difficulte : nombre de Smilings }
  GenLevel(4); PopulateLevel(4, 0, GM_CAMP); N := NAct;
  GenLevel(4); PopulateLevel(4, 4, GM_CAMP);
  Check(NAct > N, 'difficulte : plus de Smilings en Apocalypse absolue (' + IStr(N) + ' -> ' + IStr(NAct) + ')');
  { meme niveau, meme plan }
  GenLevel(10); K := 0;
  For C := 0 To MCells - 1 Do K := K + MKind[C] * (C Mod 97);
  GenLevel(10); N := 0;
  For C := 0 To MCells - 1 Do N := N + MKind[C] * (C Mod 97);
  Check(K = N, 'niveaux : le plan d''un niveau est toujours le meme');
End;

{ ---- survie ---- }
Procedure TestSurvival;
Var K : LongInt;
Begin
  NewGame(GM_SURV, 0, 2);
  GodMode := 1;
  For K := 1 To 80 Do SurvivalStep;
  Check((Wave = 1) And (AliveCount > 0), 'survie : premiere vague (' + IStr(AliveCount) + ' Smilings)');
  GodMode := 0;
End;

{ ---- sauvegarde et chargement ---- }
Function PoolSum : LongInt;
Var K, S : LongInt;
Begin
  S := 0;
  For K := NTex * 4096 To (NTex + NPool) * 4096 - 1 Do S := S * 31 + TexAll[K];
  For K := 0 To MCells * 4 - 1 Do S := S * 7 + MPaint[K];
  PoolSum := S;
End;

Procedure TestSave;
Var K, N, Diff, P1, S1, U : LongInt;
Begin
  NewGame(GM_CAMP, 0, 2);
  GodMode := 1;
  { un peu de jeu : tirs et peinture }
  For K := 1 To 200 Do
  Begin
    CFire := Ord(K Mod 20 < 10); CTurn := 300; CFwd := 0;
    GameStep;
  End;
  CFire := 0; CTurn := 0;
  P1 := PoolSum; S1 := Score;
  StateIO(True);
  N := SPos;
  Check((SOver = 0) And (N > 1000), 'sauvegarde : etat ecrit (' + IStr(N) + ' octets, ' + IStr(SplN) + ' taches)');
  Move(SBuf^, SBuf2^, N);
  K := Pack(LongInt(SBuf), N, LongInt(FileBuf));
  FillChar(SBuf^, N, $55);
  U := Unpack(LongInt(FileBuf), K, LongInt(SBuf), SBufMax);
  Diff := 0;
  For K := 0 To N - 1 Do
    If SBuf^[K] <> SBuf2^[K] Then Inc(Diff);
  Check((U = N) And (Diff = 0), 'sauvegarde : compression et decompression identiques');
  { tout casser puis recharger }
  StartLevel(5);
  StateIO(False);
  AfterLoad;
  Check(PoolSum = P1, 'chargement : peinture des murs refaite a l''identique');
  StateIO(True);
  Diff := 0;
  For K := 0 To N - 1 Do
    If SBuf^[K] <> SBuf2^[K] Then Inc(Diff);
  Check((SPos = N) And (Diff = 0) And (Score = S1), 'chargement : etat identique octet par octet');
  GodMode := 0;
End;

{ ---- partie simulee : pilote automatique jusqu'a la sortie ---- }
Function SimPass(C : LongInt) : Boolean;
Begin
  SimPass := False;
  If (C < 0) Or (C >= MCells) Then Exit;
  If MKind[C] = MK_DOOR Then SimPass := True
  Else If MKind[C] = MK_EMPTY Then SimPass := (MFlag[C] And MF_BLOCK) = 0;
End;

Procedure SimField(Goal : LongInt);
Var H, T, C, N, K, X, Y : LongInt;
Begin
  For C := 0 To MCells - 1 Do SimDist[C] := 99999;
  H := 0; T := 0;
  X := Goal And 63; Y := Goal Shr 6;
  For K := 0 To 3 Do
  Begin
    Case K Of
      0 : N := CellOf(X - 1, Y);
      1 : N := CellOf(X + 1, Y);
      2 : N := CellOf(X, Y - 1);
    Else
      N := CellOf(X, Y + 1);
    End;
    If SimPass(N) And (SimDist[N] > 0) Then
    Begin
      SimDist[N] := 0; BfsQ[T] := N; Inc(T);
    End;
  End;
  While H < T Do
  Begin
    C := BfsQ[H]; Inc(H);
    X := C And 63; Y := C Shr 6;
    For K := 0 To 3 Do
    Begin
      Case K Of
        0 : N := CellOf(X - 1, Y);
        1 : N := CellOf(X + 1, Y);
        2 : N := CellOf(X, Y - 1);
      Else
        N := CellOf(X, Y + 1);
      End;
      If SimPass(N) And (SimDist[N] > SimDist[C] + 1) And (T < MCells) Then
      Begin
        SimDist[N] := SimDist[C] + 1; BfsQ[T] := N; Inc(T);
      End;
    End;
    { ascenseurs : une case dont l'ascenseur mene ici }
    For N := 0 To MCells - 1 Do
      If (MLift[N] = C) And ((MFlag[N] And MF_LIFT) <> 0) And (SimDist[N] > SimDist[C] + 1) And (T < MCells) Then
      Begin
        SimDist[N] := SimDist[C] + 1; BfsQ[T] := N; Inc(T);
      End;
  End;
End;

{ ---- banc d'essai (/BENCH) : images rendues pendant une partie simulee ---- }

Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

Type
  TBnLongs = Array[0..$3FFFFF] Of LongInt;
  PBnLongs = ^TBnLongs;

Var
  BenchOn, BnRen, BnFrames, BnHash : LongInt;

{ empreinte de N octets (multiple de 4) ajoutee a H }
Function BnMix(H : LongInt; P : Pointer; N : LongInt) : LongInt;
Var K : LongInt;
    Q : PBnLongs;
Begin
  Q := PBnLongs(P);
  For K := 0 To N Div 4 - 1 Do H := ((H Xor Q^[K]) * 16777619) Xor (H Shr 15);
  BnMix := H;
End;

{ appele par SimLevel apres chaque pas : une image tous les 4 pas }
Procedure BenchFrame(Steps : LongInt);
Var T : LongInt;
Begin
  If (BenchOn = 0) Or ((Steps And 3) <> 0) Or (Screen <> SC_PLAY) Then Exit;
  T := KTicks;
  RenderView;
  BnRen := BnRen + KTicks - T;
  Inc(BnFrames);
  BnHash := BnMix(BnHash, @VB, (RW * RH) And (Not 3));
End;

Function SimLevel(L, MaxSteps : LongInt; Var Steps : LongInt) : Boolean;
Var Goal, C, K, N, Best, Bd, X, Y, Tx, Ty, Want, Stuck, Ox, Oy : LongInt;
Begin
  SimLevel := False;
  NewGame(GM_CAMP, L Div 9, 2);
  If L <> (L Div 9) * 9 Then StartLevel(L);
  GodMode := 1; PKeys := 14;
  For K := 1 To NWeap Do
  Begin
    PWeap[K] := 1; WClip[K] := WMag[K];
  End;
  CurW := 4;
  For K := 0 To NDoor - 1 Do
    If (DLock[K] = DL_SWITCH) Or (DLock[K] = DL_TIMED) Or (DLock[K] = DL_BOSS) Then DLock[K] := DL_NONE;
  Goal := -1;
  For C := 0 To MCells - 1 Do
    If MKind[C] = MK_EXIT Then Goal := C;
  If Goal < 0 Then Exit;
  SimField(Goal);
  Stuck := 0; Ox := PX; Oy := PY;
  Steps := 0;
  While (Steps < MaxSteps) And (Screen = SC_PLAY) Do
  Begin
    Inc(Steps);
    For K := 1 To NAmmo Do Am[K] := AmMax[K];
    C := (PY Shr 10) * 64 + (PX Shr 10);
    CFwd := 0; CSide := 0; CTurn := 0; CUse := 0; CFire := 0; CRun := 1;
    If SimDist[C] = 0 Then
    Begin
      { devant la sortie : la regarder et l'activer }
      Tx := (Goal And 63) * FU + 512; Ty := (Goal Shr 6) * FU + 512;
      Want := AngOf(Tx - PX, Ty - PY);
      CTurn := ((Want * 16 - PA16 + 32768) And $FFFF) - 32768;
      CUse := Steps And 1;
      If DistI(Tx - PX, Ty - PY) > 900 Then CFwd := 60;
    End
    Else
    Begin
      If ((MFlag[C] And MF_LIFT) <> 0) And (MLift[C] >= 0) And (SimDist[MLift[C]] < SimDist[C]) Then CUse := Steps And 1;
      X := C And 63; Y := C Shr 6;
      Best := C; Bd := SimDist[C];
      For K := 0 To 3 Do
      Begin
        Case K Of
          0 : N := CellOf(X - 1, Y);
          1 : N := CellOf(X + 1, Y);
          2 : N := CellOf(X, Y - 1);
        Else
          N := CellOf(X, Y + 1);
        End;
        If SimDist[N] < Bd Then
        Begin
          Bd := SimDist[N]; Best := N;
        End;
      End;
      Tx := (Best And 63) * FU + 512; Ty := (Best Shr 6) * FU + 512;
      Want := AngOf(Tx - PX, Ty - PY);
      CTurn := ((Want * 16 - PA16 + 32768) And $FFFF) - 32768;
      CFwd := 127;
      { un Smiling vivant tout pres : peindre devant soi }
      For K := 0 To NAct - 1 Do
        If (AState[K] <> S_DEAD) And (DistI(AcX[K] - PX, AcY[K] - PY) < 3000) Then CFire := 1;
      If Stuck > 40 Then
      Begin
        CUse := Steps And 1; CFire := 1;
        If Stuck > 80 Then CSide := 127 - 254 * ((Steps Div 25) And 1);
      End;
    End;
    GameStep;
    If BenchOn <> 0 Then BenchFrame(Steps);
    If (AbsI(PX - Ox) + AbsI(PY - Oy) < 20) And (LiftT = 0) Then Inc(Stuck) Else Stuck := 0;
    Ox := PX; Oy := PY;
  End;
  SimLevel := (Screen = SC_INTER) And (ExitKind = EX_NORMAL);
  CFwd := 0; CSide := 0; CTurn := 0; CUse := 0; CFire := 0; CRun := 0;
End;

Procedure TestSim;
Var Lv, St, K, Bad : LongInt;
    Ok : Boolean;
Begin
  For K := 0 To 3 Do
  Begin
    Case K Of
      0 : Lv := 0;
      1 : Lv := 1;
      2 : Lv := 10;
    Else
      Lv := 20;
    End;
    Ok := SimLevel(Lv, 9000, St);
    Check(Ok, 'partie simulee : niveau ' + IStr(Lv Div 9 + 1) + '-' + IStr(Lv Mod 9 + 1) + ' termine en ' + IStr(St) +
          ' pas (' + IStr(Kills) + '/' + IStr(TotalEn) + ' Smilings, score ' + IStr(Score) + ')');
    { invariants : personne dans les murs }
    Bad := 0;
    For St := 0 To NAct - 1 Do
      If (AState[St] <> S_DEAD) And (AcT[St] <> AT_FLY) And SolidXY(AcX[St], AcY[St]) Then Inc(Bad);
    Check(Bad = 0, 'partie simulee : aucun Smiling dans un mur');
  End;
  GodMode := 0;
End;

Procedure RunTests;
Begin
  TOk := 0; TBad := 0; TN := 0;
  Log('APOCAL /TEST : debut des essais');
  InitPal;
  MakeTextures(0);
  MakeSprites;
  Check(SprUsed <= SprMax, 'images : ' + IStr(SprUsed) + ' octets de sprites');
  TestPad;
  TestKeys;
  TestRay;
  TestCollide;
  TestDoors;
  TestDamage;
  TestWeapons;
  TestItems;
  TestAI;
  TestColorScore;
  TestLevels;
  TestSurvival;
  TestSave;
  TestSim;
  Log('APOCAL /TEST : ' + IStr(TN) + ' essais, ' + IStr(TOk) + ' OK, ' + IStr(TBad) + ' ECHEC');
End;


{ ==================================================================== }
{ Banc d'essai (/BENCH) : temps (ms, horloge du noyau) et empreintes    }
{ des resultats sur COM1 ; les empreintes ne doivent pas changer d'une  }
{ version du programme a l'autre                                        }
{ ==================================================================== }

Function BnHex(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var S : String;
    K : LongInt;
Begin
  S := '';
  For K := 7 DownTo 0 Do S := S + Hx[((V Shr (K * 4)) And 15) + 1];
  BnHex := S;
End;

Procedure RunBench;
Var T0, T, Tall, E, L, H, F, K, V, Dl, St, Lv : LongInt;
    Ok : Boolean;
Begin
  Log('APOCAL /BENCH : debut');
  Seed := 12345; FxSeed := 99;
  Tall := KTicks;
  { textures des trois episodes }
  InitPal;
  T := KTicks; H := 0;
  For E := 0 To 2 Do
  Begin
    MakeTextures(E);
    H := BnMix(H, @TexAll, SizeOf(TexAll));
  End;
  Log('textures (3 episodes) : ' + IStr(KTicks - T) + ' ms, empreinte ' + BnHex(H));
  T := KTicks;
  MakeSprites;
  H := BnMix(SprUsed, @Spr, SprUsed And (Not 3));
  Log('images (sprites) : ' + IStr(KTicks - T) + ' ms, empreinte ' + BnHex(H));
  { fabrication des 28 niveaux et parcours en largeur }
  T := KTicks; H := 0;
  For L := 0 To 27 Do
  Begin
    GMode := GM_CAMP; GDiff := 2;
    GenLevel(L);
    PopulateLevel(L, 2, GM_CAMP);
    F := Feasible;
    H := BnMix(H, @MKind, MCells); H := BnMix(H, @MTex, MCells); H := BnMix(H, @MFloor, MCells);
    H := BnMix(H, @MCeil, MCells); H := BnMix(H, @MLight, MCells); H := BnMix(H, @MDoor, MCells);
    H := H Xor (F * 7 + NAct * 131 + NItem * 9973 + NDec * 31);
  End;
  Log('niveaux (28 fabriques, parcours) : ' + IStr(KTicks - T) + ' ms, empreinte ' + BnHex(H));
  { parties simulees avec une image tous les 4 pas (vue 400 x 238) }
  ViewIdx := 2; DetLow := 0; SetupView;
  For K := 0 To 2 Do
  Begin
    Case K Of
      0 : Lv := 0;
      1 : Lv := 10;
    Else
      Lv := 20;
    End;
    Seed := 12345 + K; FxSeed := 99;
    BenchOn := 1; BnRen := 0; BnFrames := 0; BnHash := 0;
    T := KTicks;
    Ok := SimLevel(Lv, 9000, St);
    T := KTicks - T;
    BenchOn := 0;
    H := Score * 31 + Kills * 7 + PX * 3 + PY + LevTicks * 131;
    If Ok Then H := H + 1;
    Log('partie ' + IStr(Lv Div 9 + 1) + '-' + IStr(Lv Mod 9 + 1) + ' : ' + IStr(St) + ' pas, ' + IStr(BnFrames) +
        ' images ; rendu ' + IStr(BnRen) + ' ms, simulation ' + IStr(T - BnRen) + ' ms ; empreintes ' + BnHex(BnHash) +
        ' ' + BnHex(H));
  End;
  GodMode := 0;
  { les 6 tailles de vue, detail normal et bas, 16 directions }
  Seed := 12345; FxSeed := 99;
  NewGame(GM_CAMP, 0, 2);
  T := KTicks; H := 0; F := 0;
  For V := 0 To NViews - 1 Do
    For Dl := 0 To 1 Do
    Begin
      ViewIdx := V; DetLow := Dl; SetupView;
      For K := 0 To 15 Do
      Begin
        PA := K * (ANG Div 16); PA16 := PA * 16;
        RenderView;
        Inc(F);
        H := BnMix(H, @VB, (RW * RH) And (Not 3));
      End;
    End;
  H := BnMix(H, @Fb, SizeOf(Fb));
  Log('vues (6 tailles x 2 details x 16 directions, ' + IStr(F) + ' images) : ' + IStr(KTicks - T) + ' ms, empreinte ' + BnHex(H));
  Log('APOCAL /BENCH : total ' + IStr(KTicks - Tall) + ' ms');
End;
{$OPTIMIZATION REGVAR,PEEPHOLE}

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Flg, Sw, Sh, FrW, FrH, M, K, E, X, Y, StartScr, LevArg, DiffArg, ModeArg, ViewArg, PosX, PosY, PosA : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  FxSeed := 99;
  Tick := 0; Client := 0; Frame := 0; Hps := 0; CW := CWant; CH := CHWant;
  SoundOn := 1; MusicOn := 1; TestMode := 0; Modal := 0; Paused := 0; InDlg := 0; MenuUp := 0; MenuStale := 0;
  WasActive := 1; NoIni := 0; PerfOn := 0; GodArg := 0; ArmsArg := 0; BenchArg := 0; BenchOn := 0;
  MdmFn := 0; FnStream := 0; StreamOn := 0; StrRetry := 0; MusicWant := 1; MTune := -2; FontH := 0;
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0;
  RumbleT := 0; RumbleBig := 0; PadNote := ''; PadNoteT := 0;
  ViewIdx := 2; DetLow := 0; MouseSens := 2; DefDiff := 2; PlayerName := 'Pere Noel';
  GameOn := 0; Screen := SC_TITLE; TPage := TP_MAIN; TitleSel := 0; PageSel := 0; InfoPage := 0; InfoBack := SC_TITLE;
  NgMode := GM_CAMP; NgEp := 0; NgDiff := 2; HsDone := 1; FullDraw := 1;
  MouseCap := 0; TypeOn := 0; FirstHold := 19; RepHold := 6; KSeqN := 0;
  LastScreen := -1; LastLev := -1; AnimN := 0; SnowPh := 0; HudSig := -1; HudDirty := 0; ViewBorderDone := 0;
  RenderMs := 0; BlitMs := 0; PerfN := 0; CurLev := 0; MapView := 0;
  StartScr := 0; LevArg := -1; DiffArg := -1; ModeArg := -1; ViewArg := -1; PosX := -1; PosY := -1; PosA := 0;
  For K := 0 To NSnd - 1 Do SndLen[K] := 0;
  For K := 0 To NHigh - 1 Do
  Begin
    HsS[K] := 0; HsN[K] := ''; HsI[K] := '';
  End;
  For K := 0 To 8 Do SlotInfo[K] := '';
  ResetInput;
  ExeDirSet;
  SBuf := BigAlloc; SBuf2 := BigAlloc; FileBuf := BigAlloc;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If S = '/NOINI' Then NoIni := 1;
    If S = '/PERF' Then PerfOn := 1;
    If S = '/TEST' Then TestMode := 1;
    If S = '/BENCH' Then
    Begin
      TestMode := 1; BenchArg := 1;
    End;
  End;
  If (TestMode = 0) And (NoIni = 0) Then LoadIni;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/ECRAN:') Then Val(Copy(S, 8, 20), StartScr, E);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/DIFF:') Then
    Begin
      Val(Copy(S, 7, 20), DiffArg, E);
      DiffArg := Clamp(DiffArg - 1, 0, NDiff - 1);
    End;
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/MODE:') Then
    Begin
      Val(Copy(S, 7, 20), ModeArg, E);
      ModeArg := Clamp(ModeArg - 1, 0, NModes - 1);
    End;
    If (Length(S) > 5) And (Copy(S, 1, 5) = '/VUE:') Then
    Begin
      Val(Copy(S, 6, 20), ViewArg, E);
      ViewIdx := Clamp(ViewArg - 1, 0, NViews - 1);
    End;
    If (Length(S) >= 11) And (Copy(S, 1, 8) = '/NIVEAU:') Then
    Begin
      X := Ord(S[9]) - 48; Y := 0;
      Val(Copy(S, 11, 20), Y, E);
      If (X >= 1) And (X <= 3) And (Y >= 1) And (Y <= 9) Then LevArg := (X - 1) * 9 + Y - 1;
    End;
    If (Length(S) > 5) And (Copy(S, 1, 5) = '/POS:') Then
    Begin
      { /POS:x,y,a : case de depart (x, y) et direction en degres }
      S := Copy(S, 6, 40);
      Val(NextField(S), PosX, E); Val(NextField(S), PosY, E); Val(NextField(S), PosA, E);
    End;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/DIEU' Then GodArg := 1;
    If S = '/ARMES' Then ArmsArg := 1;
  End;
  If DiffArg >= 0 Then DefDiff := DiffArg;
  NgDiff := DefDiff;
  If ModeArg >= 0 Then NgMode := ModeArg;
  InitTrig;
  If BenchArg <> 0 Then
  Begin
    RunBench;
    Halt(0);
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MakeSounds;
  InitNotes;
  MdmInit;
  PadLoad;
  If PadOk <> 0 Then
  Begin
    FillChar(GpSt, SizeOf(GpSt), 0);
    If (DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0) = 0) And (GpSt[0] = 1) Then
    Begin
      PadConn := 1;
      PadPrev := GpSt[1];
    End;
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitPal;
  MakeTextures(0);
  MakeSprites;
  SetupView;
  Dummy := WinRegisterClass(Hab, Z('APOCALYPSE'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('APOCALYPSE'), Z2('L''Apocalypse des Smilings'), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  FrW := Rc[2] - Rc[0]; FrH := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - FrW) Div 2; Y := (Sh - FrH) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - FrH;
  { ecran de depart (/ECRAN, /NIVEAU) }
  If (LevArg >= 0) Or ((StartScr >= 1) And (StartScr <= 5)) Then
  Begin
    NgEp := MaxI(0, LevArg) Div 9;
    StartNewGame;
    If (LevArg >= 0) And (LevArg Mod 9 <> 0) Then GoLevel(LevArg);
    If (PosX > 0) And (PosX < 63) And (PosY > 0) And (PosY < 63) Then
    Begin
      PX := PosX * FU + 512; PY := PosY * FU + 512;
      PA := (PosA * ANG Div 360) And (ANG - 1); PA16 := PA * 16;
      ComputeFlow;
    End;
    Case StartScr Of
      2 : Begin
            { carte avec l'objet Carte du niveau (tout le plan) }
            PMapOn := 1; MapView := 1;
          End;
      3 : Begin
            Kills := TotalEn * 3 Div 4; Items := TotalIt Div 2; Secrets := NSecret; LevTicks := ParTime - 200;
            AddScore(Kills * 150);
            ExitKind := EX_NORMAL;
            FinishLevel;
          End;
      4 : Begin
            EpEndShow := CurLev Div 9 + 1; NextLev := -1;
            If EpEndShow < 3 Then NextLev := EpEndShow * 9;
            Screen := SC_EPEND;
          End;
      5 : Begin
            PHp := 0; PDead := 1; PDeadT := 40;
          End;
    End;
  End
  Else If StartScr = 6 Then ShowInfo(0)
  Else If StartScr = 7 Then ShowInfo(2);
  SetMarks;
  LastMs := NowMs; AccMs := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, StepMs);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  ReleaseMouse;
  TypeSet(False);
  SndStop;
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := DllCall(FnClose, 0, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
