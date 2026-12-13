{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SPACE - ZeroSpace, combat de vaisseaux en arene pour
                Presentation Manager : 8 vaisseaux, 7 modes de jeu, robots,
                l'Etoile OS2-Zero de la mort et jeu en ligne par le Serveur
                de jeux (GAMENET.DLL).
}

{ ZeroSpace
  =========
  "ZeroSpace - L'espace est sans limites, la survie ne l'est pas."

  Jeu d'action dans le genre des grands combats spatiaux en arene vus de
  dessus : chaque joueur pilote un petit vaisseau dans une immense carte
  faite de tuyaux metalliques, d'asteroides, de portes a champ de force et
  de portails. Realisation propre a OS2-Zero : vaisseaux, cartes, noms et
  regles sont originaux. Un seul fichier, compile par OS2PC (SPACE.EXE,
  dossier Jeux du bureau).

  Physique
  --------
  Positions en virgule fixe (256 unites par point), angles sur 4096 (0 vers
  la droite, sens horaire, l'axe y descend), trigonometrie entiere (sinus
  x 1024). Aucune friction : un vaisseau lance garde sa vitesse ; seule la
  vitesse maximale (vitesse du vaisseau + capsules jaunes, x 1,5 en
  postcombustion) la limite. Sur un mur, la composante de la vitesse est
  reflechie (55 %). Pas fixe de simulation : 30 ms (33 par seconde) ; la
  minuterie de PM rattrape jusqu'a 4 pas.

  Energie (x 100 dans le code)
  ----------------------------
  1000 au plus (selon la resistance du vaisseau), recharge 50 par seconde.
  Tir 25 (laser), 35 (double), 50 (multiple) ; bombe 150 ; mine 200 ;
  postcombustion 100 par seconde. Un tir est refuse si l'energie ne suffit
  pas. L'energie est aussi la vie : un projectile enleve 100 (plus avec le
  canon ameliore), une bombe 400 au plus, moins loin du centre.

  Les 8 vaisseaux (vitesse / armement / resistance sur 5)
  -------------------------------------------------------
  Falcon (chasseur polyvalent, bleu, 4/3/3), Interceptor (intercepteur
  rapide, orange, 5/3/2), Spectre (furtif, violet, camouflage, 4/3/2),
  Titan (bombardier lourd, gris, 2/5/5), Guardian (defensif, vert d'eau,
  anti-teleportation, 3/3/5), Phantom (saboteur et espion, rose-magenta,
  furtivite et radar, 4/2/2), Destroyer (assaut, rouge brique, 3/5/4),
  Sentinel (poseur de mines, vert olive, radar, 2/4/4). Chaque vaisseau est
  dessine en triangles (ShipTri), tourne en 64 images de 32 x 32 au
  demarrage, et a une icone de 56 x 56 (fond bleu nuit etoile, flamme
  orange) avec trois jauges de cinq traits.

  Armes, equipements, capsules
  ----------------------------
  Laser, laser double, laser multiple, bombe (rebondissante sur Spectre et
  Sentinel), mine, missile a tete chercheuse, bombe spectrale (traverse les
  murs), onde de repulsion (Q). Equipements (touches 1 a 9, 0, -) :
  bouclier, camouflage, furtivite, leurre, teleporteur, portail, mur
  temporaire, reparation, rafale, missile, bombe spectrale ; capacites :
  radar avance, anti-teleportation. Capsules : verte (au hasard), bleue
  (energie), rouge (armes), jaune (vitesse), violette (equipement), blanche
  (bouclier).

  Cartes
  ------
  La grande arene fait 257 x 257 tuiles de 16 points (16 x 16 salles de 16
  tuiles) ; un quart est cree par un parcours en profondeur (ouvertures,
  portes, murs), puis reflete en quatre : les quatre bases sont a egalite.
  Zones securisees aux coins (ni tir ni degat), salles de bonus, portails
  relies en diagonale, centre degage pour l'Etoile. Le duel a sa petite
  arene de 65 x 65 tuiles. Les tuyaux sont choisis d'apres leurs voisins
  (16 formes, brides et lampes vertes).

  L'Etoile OS2-Zero de la mort
  ----------------------------
  Sphere grise au centre (Chaos, Equipes, Survie) : 6 tourelles qui tirent
  sur tous ; au repos un moment, puis la parabole clignote 4 s ("L'Etoile
  OS2-Zero de la mort charge son rayon !"), puis le rayon geant balaie le
  secteur de la parabole pendant 3 s et detruit tout vaisseau touche.
  Point faible : la parabole (2500 points de structure) ; detruite, elle
  explose (+500 au tireur, degats alentour), puis elle est reconstruite.

  Modes
  -----
  Chaos (chacun pour soi), Combat par equipes (2 a 4, 25 destructions),
  Capture du drapeau (3 captures), Survie (vagues, une vie), Dernier
  survivant, Domination (zones A, B, C, 150 points), Duel (5 manches).
  Pointage : ennemi +100, aide +25, capsule +10, zone +200, drapeau +500,
  victoire +1000, detruit -25, allie -100, autodestruction -50.

  Robots
  ------
  Cinq niveaux (Debutant a Expert). Ils naviguent de salle en salle
  (parcours en largeur sur le graphe des salles), visent avec anticipation,
  esquivent, fuient le rayon de l'Etoile, ramassent les capsules et
  utilisent leurs equipements. Les memes regles s'appliquent a eux.

  Ecran et tableau de bord
  ------------------------
  Image de 624 x 398 en 256 couleurs dessinee en memoire et recopiee par
  GpiDrawBits, plus une barre d'etat. Fond noir a fine grille et etoiles en
  parallaxe. Energie en gros chiffres et barre segmentee en haut a droite,
  vitesse et postcombustion, colonne des equipements avec leurs nombres,
  joueurs et scores a gauche, journal "X a detruit Y" en haut au centre,
  discussion en bas a gauche, minicarte en bas a droite ; noms
  "Nom(score)[energie]" sous les vaisseaux, aux couleurs des equipes. Alt
  tenu : carte generale ; Espace tenu : classement.

  Clavier
  -------
  PM ne signale pas qu'une touche est relachee : une fleche est tenue tant
  que la repetition du clavier arrive (cadence rapide pendant la partie,
  KrnKbdCtl 9), et reste tenue tant que Ctrl, Maj ou Alt est appuyee (le
  clavier ne repete alors plus la fleche). Ctrl (tir), Maj
  (postcombustion) et Alt (carte) sont lus par KrnKbdCtl(0). F10 appartient
  au menu d'OS/2 : la messagerie s'ouvre par Entree. Les chiffres sont lus
  par leur code de touche (claviers AZERTY).

  Jeu en ligne
  ------------
  Partie -> Jouer en ligne : boite de GAMENET.DLL (Serveur de jeux GAMESRV,
  port TCP 7700, jeu 'ZEROSPAC', 6 joueurs par salon). L'hote fait la
  simulation et envoie l'etat ('S', 'T', 'E', 'P') ; les invites envoient
  leurs commandes ('I') et extrapolent les positions. Les robots completent
  la partie et remplacent les joueurs partis. Messages par GnChat ;
  resultat par GnResult (classement du serveur).

  Fichiers : SPACE.INI (a cote de SPACE.EXE) garde le nom du pilote, le
  vaisseau, le mode, les options et les dix meilleurs scores (nom, score,
  victoires, destructions, deces, temps ; le ratio en est tire).

  Parametres : /SEED:n (hasard), /NOSOUND, /DEMO (les robots jouent),
  /ROBOTS:n, /VAISSEAU:n (1 a 8), /MODE:n (1 a 7), /ECRAN:n (0 accueil,
  1 partie, 2 fiches des vaisseaux, 3 fiche de l'Etoile), /NOINI, /TEST
  (essais sur COM1 : physique, energie, armes, capsules, pointage,
  reapparition, Etoile, robots, paquets reseau ; derniere ligne
  "ZEROSPACE /TEST : n essais, n OK, n ECHEC"), /PERF (toutes les 100
  images, le temps ecoule et le temps moyen de dessin sur COM1).
}


Program SPACE;

{$R-,S-,I-}

Const
  { ---- Presentation Manager ---- }
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_SYSCOMMAND = $0021; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITMENU = $0033; WM_MENUEND = $0035;
  WM_INITDLG = $003B; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
  MBID_YES = 6;
  SC_APPMENU = $8006;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = 5; VK_TAB = 6; VK_BACKTAB = 7; VK_NEWLINE = $08; VK_SHIFT = 9; VK_CTRL = $0A; VK_ALT = $0B;
  VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  { boites de dialogue (modeles construits en memoire) }
  FS_DLGBORDER = $80;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_WORDBREAK = $4000;
  ES_MARGIN = 8; ES_AUTOSCROLL = 4;
  DID_OK = 1; DID_CANCEL = 2;
  WCC_FRAME = 1; WCC_BUTTON = 3; WCC_STATIC = 5; WCC_ENTRY = 6;

  { ---- commandes des menus ---- }
  CM_NEW = 101; CM_ONLINE = 102; CM_PAUSE = 103; CM_DEMO = 104; CM_SCORES = 105; CM_QUIT = 106;
  CM_WELCOME = 107; CM_CHAT = 108; CM_RANK = 109;
  CM_MODE0 = 120;                              { 120..126 : modes de jeu }
  CM_SHIP0 = 140;                              { 140..147 : vaisseaux }
  CM_SOUND = 201;
  CM_BOT0 = 210;                               { 210..217 : nombre de robots }
  CM_LVL0 = 230;                               { 230..234 : difficulte }
  CM_TEAM0 = 240;                              { 240..242 : 2, 3 ou 4 equipes }
  CM_RULES = 301; CM_KEYS = 302; CM_SHIPS = 303; CM_MODES = 304; CM_ITEMS = 305; CM_STAR = 306; CM_ABOUT = 307;
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 9000;
  { jeu en ligne (types rendus par GnNext) }
  NET_DENIED = $83; NET_BYE = $8F; NET_PEERLEFT = $93; NET_START = $94; NET_DATA = $A0; NET_CHAT = $A3;
  NetGameId = 'ZEROSPAC';
  NetMaxPl = 6;                                { places d'un salon : limite de GAMENET.DLL et GAMESRV }

  { ---- fenetre ---- }
  BW = 624; BH = 398;                          { image du jeu (vue + tableau de bord) }
  StatH = 22;
  CWant = 624; CHWant = BH + StatH;
  { ---- monde ---- }
  TS = 16;                                     { tuile : 16 x 16 points }
  UP = 256;                                    { unites par point (virgule fixe) }
  MaxMW = 256;                                 { carte : 256 x 256 tuiles au plus }
  RoomT = 16;                                  { salle : 16 x 16 tuiles }
  MaxRooms = 16;                               { salles par cote au plus }
  StepMs = 30;                                 { pas de la simulation (33 par seconde) }
  ANG = 4096;                                  { tour complet }
  { tuiles }
  T_EMPTY = 0; T_WALL = 1; T_DOOR = 2; T_DOOROPEN = 3; T_ROCK = 4; T_PORTAL = 5; T_TWALL = 6;
  { ---- vaisseaux ---- }
  NCls = 8;
  MaxShip = 16;
  ShipR = 11;                                  { rayon de collision (points) }
  NAngS = 64;                                  { images d'un vaisseau (une tous les 5,6 degres) }
  SprW = 32;
  IconW = 56;
  { objets speciaux (touches 1 a 9, 0, -) }
  IT_SHIELD = 0; IT_CLOAK = 1; IT_STEALTH = 2; IT_DECOY = 3; IT_TELE = 4; IT_PORTAL = 5; IT_WALL = 6;
  IT_REPAIR = 7; IT_BURST = 8; IT_MISSILE = 9; IT_SPECTRAL = 10;
  NIt = 11;
  { autres reserves : mines, ondes de repulsion }
  { capacites permanentes (bits) }
  AB_CLOAK = 1; AB_STEALTH = 2; AB_RADAR = 4; AB_ANTITP = 8;
  { projectiles }
  MaxShot = 220;
  PK_BULLET = 1; PK_BOMB = 2; PK_MINE = 3; PK_MISSILE = 4; PK_SPECTRAL = 5; PK_DECOY = 6; PK_TURRET = 7;
  { capsules : verte, bleue, rouge, jaune, violette, blanche }
  MaxBon = 90;
  CP_GREEN = 0; CP_BLUE = 1; CP_RED = 2; CP_YELLOW = 3; CP_VIOLET = 4; CP_WHITE = 5;
  { particules }
  MaxPart = 500;
  MaxRing = 24;
  { modes de jeu }
  GM_CHAOS = 0; GM_TEAMS = 1; GM_CTF = 2; GM_SURV = 3; GM_LAST = 4; GM_DOM = 5; GM_DUEL = 6;
  NModes = 7;
  { niveaux de l'ordinateur }
  NLvl = 5;
  { etats d'un vaisseau }
  SO_NONE = 0; SO_LIVE = 1; SO_DEAD = 2; SO_SPEC = 3;
  { sorte de pilote }
  PI_BOT = 0; PI_LOCAL = 1; PI_REMOTE = 2;
  { ecrans }
  SC_WELCOME = 0; SC_PLAY = 1; SC_OVER = 2; SC_INFO = 3;
  { entrees (bits) }
  IN_THRUST = 1; IN_BACK = 2; IN_LEFT = 4; IN_RIGHT = 8; IN_BURN = 16; IN_FIRE = 32; IN_BOMB = 64; IN_MINE = 128;
  IN_REPEL = 256;
  { etoile de la mort }
  DsR = 88;                                    { rayon (points) }
  DsTur = 6;                                   { tourelles }
  DS_IDLE = 0; DS_CHARGE = 1; DS_FIRE = 2; DS_DEAD = 3; DS_BUILD = 4;
  DsDishA = 3584;                              { la parabole regarde en haut a droite (315 degres) }
  DsDishR = 30;                                { rayon de la parabole }
  DsDishD = 46;                                { distance du centre de la parabole au centre }
  DsBeamLen = 1400;                            { longueur du rayon (points) }
  { journaux }
  NKill = 5; NChat = 6;
  SndRate = 11025;
  { bruitages }
  SN_LASER = 0; SN_BOMB = 1; SN_BOOM = 2; SN_BIGBOOM = 3; SN_PICK = 4; SN_HIT = 5; SN_SHIELD = 6; SN_TELE = 7;
  SN_MINE = 8; SN_REPEL = 9; SN_ALARM = 10; SN_BEAM = 11; SN_STARBOOM = 12; SN_CHAT = 13; SN_START = 14;
  SN_WIN = 15; SN_LOSE = 16; SN_MISSILE = 17; SN_ITEM = 18; SN_DENY = 19;
  NSnd = 20;

  { ---- palette ---- }
  C_BG = 0;
  C_GRAY = 1;                                  { 1..16 : gris du plus sombre au plus clair }
  C_WHITE = 17; C_BLACK = 18; C_PANEL = 19; C_PDARK = 20; C_NAVY = 21; C_RED = 22; C_GREEN = 23; C_YELLOW = 24;
  C_ORANGE = 25; C_CYAN = 26; C_MAGENTA = 27; C_BLUE = 28; C_DKRED = 29; C_DKGREEN = 30; C_LTGRAY = 31;
  C_SHIP = 32;                                 { 32..95 : 8 classes x 8 nuances }
  C_TEAM = 96;                                 { 96..105 : couleurs des equipes et du joueur }
  C_FIRE = 112;                                { 112..127 : feu, du blanc au rouge sombre }
  C_PLASMA = 128;                              { 128..143 : plasma bleu }
  C_GRN = 144;                                 { 144..159 : vert du radar }
  C_CAPS = 160;                                { 160..171 : capsules (2 nuances x 6) }
  C_GRID = 176; C_STAR1 = 177; C_STAR2 = 178; C_STAR3 = 179; C_SPACE1 = 180; C_SPACE2 = 181;
  C_ICONBG = 182; C_ICONBG2 = 183; C_FLAME1 = 184; C_FLAME2 = 185; C_FLAME3 = 186; C_COCK = 187;
  C_GAUGE0 = 188; C_ROCK = 190;                { 190..197 : asteroides }
  C_DOOR = 198; C_DOOR2 = 199; C_LAMP = 200; C_LAMP2 = 201; C_PORT1 = 202; C_PORT2 = 203; C_PORT3 = 204;
  C_SAFE = 205; C_HUDBG = 206; C_HUDLN = 207; C_BEAM1 = 208; C_BEAM2 = 209; C_BEAM3 = 210;
  C_DISH = 211; C_DISH2 = 212; C_DISHHOT = 213; C_TRENCH = 214; C_ZONE = 215; C_SEL = 216;
  C_PIPE = 224;                                { 224..239 : tuyaux (16 nuances d'acier) }
  C_DS = 240;                                  { 240..255 : gris de l'etoile }

  { ---- les 8 vaisseaux : notes sur 5 (vitesse, armement, resistance) ---- }
  ClsName : Array[0..NCls - 1] Of String[12] = ('Falcon', 'Interceptor', 'Spectre', 'Titan', 'Guardian', 'Phantom',
    'Destroyer', 'Sentinel');
  ClsSpd : Array[0..NCls - 1] Of LongInt = (4, 5, 4, 2, 3, 4, 3, 2);
  ClsArm : Array[0..NCls - 1] Of LongInt = (3, 3, 3, 5, 3, 2, 5, 4);
  ClsRes : Array[0..NCls - 1] Of LongInt = (3, 2, 2, 5, 5, 2, 4, 4);
  { couleur de base (RVB) de chaque vaisseau }
  ClsRGB : Array[0..NCls - 1] Of LongInt = ($3C78E6, $F08C28, $9A50E0, $9AA0AA, $3CBCA8, $E050B4, $C04432, $A0B432);
  { canon : 1 laser, 2 double, 3 multiple ; niveau du canon ; niveau des bombes ; rebonds des bombes }
  ClsGun : Array[0..NCls - 1] Of LongInt = (2, 1, 1, 2, 2, 1, 3, 2);
  ClsGunL : Array[0..NCls - 1] Of LongInt = (1, 2, 2, 2, 1, 1, 2, 1);
  ClsBombL : Array[0..NCls - 1] Of LongInt = (1, 1, 2, 3, 1, 1, 2, 2);
  ClsBounce : Array[0..NCls - 1] Of LongInt = (0, 0, 1, 0, 0, 0, 0, 1);
  ClsMines : Array[0..NCls - 1] Of LongInt = (2, 1, 2, 2, 2, 2, 2, 8);
  ClsAb : Array[0..NCls - 1] Of LongInt = (0, 0, AB_CLOAK, 0, AB_ANTITP, AB_STEALTH Or AB_RADAR, 0, AB_RADAR);

  { noms des objets }
  ItName : Array[0..NIt - 1] Of String[18] = ('Bouclier', 'Camouflage', 'Furtivit'#130, 'Leurre', 'T'#130'l'#130'porteur',
    'Portail', 'Mur temporaire', 'R'#130'paration', 'Rafale', 'Missile', 'Bombe spectrale');
  ItKey : Array[0..NIt - 1] Of String[1] = ('1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '-');
  CapName : Array[0..5] Of String[10] = ('verte', 'bleue', 'rouge', 'jaune', 'violette', 'blanche');
  ModeName : Array[0..NModes - 1] Of String[22] = ('Chaos', 'Combat par '#130'quipes', 'Capture du drapeau', 'Survie',
    'Dernier survivant', 'Domination', 'Duel');
  LvlName : Array[0..NLvl - 1] Of String[10] = ('D'#130'butant', 'Facile', 'Normal', 'Difficile', 'Expert');
  BotChoice : Array[0..7] Of LongInt = (0, 1, 3, 5, 7, 9, 11, 15);
  TeamRGB : Array[0..3] Of LongInt = ($F0D23C, $5A8CFF, $F05050, $50DC64);
  TeamName : Array[0..3] Of String[8] = ('Jaune', 'Bleue', 'Rouge', 'Verte');
  BotNames : Array[0..15] Of String[10] = ('Orion', 'Vega', 'Rigel', 'Deneb', 'Altair', 'Lyra', 'Sirius', 'Capella',
    'Antares', 'Mira', 'Castor', 'Pollux', 'Spica', 'Ariel', 'Titania', 'Electre');

Type
  PByte = ^Byte;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb : Array[0..BW * BH - 1] Of Byte;          { image de la fenetre, de bas en haut }
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  SinT : Array[0..ANG - 1] Of LongInt;         { sinus x 1024 }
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
  Seed, TestMode, SoundOn, Modal, MenuUp, MenuStale, WasActive, InDlg, LastMs, AccMs, Tick : LongInt;
  Msg, LastMsg : String;
  NoIni, ShotNum, FixedSeed, SeedArg : LongInt;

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
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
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
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinCreateDlg(HPar, HOwn, Proc, P, PCr : LongInt) : LongInt; External 'PMWIN';
Function WinProcessDlg(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefDlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSetDlgItemText(H, Id, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryDlgItemText(H, Id, Cch, P : LongInt) : LongInt; External 'PMWIN';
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

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt);
Begin
  WrW(A, V And $FFFF);
  WrW(A + 2, (V Shr 16) And $FFFF);
End;

Function RdL(A : LongInt) : LongInt;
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

Function AbsI(A : LongInt) : LongInt;
Begin
  If A < 0 Then AbsI := -A Else AbsI := A;
End;

Function Clamp(V, A, B : LongInt) : LongInt;
Begin
  If V < A Then V := A;
  If V > B Then V := B;
  Clamp := V;
End;

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
End;

{ hasard propre a l'affichage (particules, etoiles) : il ne touche pas a
  la suite de la simulation (parties rejouables a l'identique) }
Var
  FxSeed : LongInt;

Function FxRnd(N : LongInt) : LongInt;
Begin
  FxSeed := (FxSeed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then FxRnd := 0 Else FxRnd := (FxSeed Shr 8) Mod N;
End;

Function ISqrt(N : LongInt) : LongInt;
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

{ trigonometrie entiere : angle sur 4096, sinus x 1024 }
Procedure InitTrig;
Var A : LongInt;
Begin
  For A := 0 To ANG - 1 Do SinT[A] := Round(Sin(A * 2 * Pi / ANG) * 1024);
  For A := 0 To 256 Do AtT[A] := Round(ArcTan(A / 256) * ANG / (2 * Pi));
End;

Function SinA(A : LongInt) : LongInt;
Begin
  SinA := SinT[A And (ANG - 1)];
End;

Function CosA(A : LongInt) : LongInt;
Begin
  CosA := SinT[(A + ANG Div 4) And (ANG - 1)];
End;

{ angle (0 a 4095, 0 vers la droite, y vers le bas : sens horaire) du vecteur (Dx, Dy) }
Function AngOf(Dx, Dy : LongInt) : LongInt;
Var Ax, Ay, A : LongInt;
Begin
  Ax := AbsI(Dx); Ay := AbsI(Dy);
  If (Ax = 0) And (Ay = 0) Then
  Begin
    AngOf := 0;
    Exit;
  End;
  { ramener les grands nombres pour eviter le debordement }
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

{ difference d'angles ramenee entre -2048 et 2047 }
Function ADiff(A, B : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := (A - B) And (ANG - 1);
  If D >= ANG Div 2 Then D := D - ANG;
  ADiff := D;
End;

{ appel d'une fonction d'une DLL par son adresse (quatre parametres) }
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

Function ProcOf(M : LongInt; S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If (M = 0) Or (DosQueryProcAddr(M, 0, Z(S), LongInt(@A)) <> 0) Then A := 0;
  ProcOf := A;
End;

Function SndNow : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  SndNow := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

{ journal : port serie COM1 (mode /TEST) }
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

{ messages de plus de 255 caracteres : texte cumule dans LBuf }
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

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx : LongInt;
  PadConn, PadPrev, PadPend, PadOff, RumbleT, RumbleBig : LongInt;
  PadIn, PadNoteT, PadItemSel : LongInt;
  PadNote : String;
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  GpInf : Array[0..511] Of Byte;       { TGpInfo }

Procedure PadLoad;
Var R : LongInt;
Begin
  PadOk := 0; PadErr := 0; GpMod := 0;
  FnOpen := 0; FnClose := 0; FnCount := 0; FnPoll := 0; FnInfo := 0; FnRumble := 0; FnHosts := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := ProcOf(GpMod, 'GpOpen'); FnClose := ProcOf(GpMod, 'GpClose'); FnCount := ProcOf(GpMod, 'GpCount');
  FnPoll := ProcOf(GpMod, 'GpPoll'); FnInfo := ProcOf(GpMod, 'GpInfo'); FnRumble := ProcOf(GpMod, 'GpRumble');
  FnHosts := ProcOf(GpMod, 'GpHostCount');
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

Function PadReady : Boolean;
Begin
  PadReady := (PadOk <> 0) And (PadUse <> 0) And (PadConn <> 0);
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
{ GAMERS.DLL : statistiques du joueur (facultative)                     }
{ ==================================================================== }

Const
  GameName = 'ZeroSpace';

Var
  GmMod, FnGmStart, FnGmEnd, FnGmAward, GmId, GmReported, GameMs : LongInt;

Procedure GmLoad;
Begin
  GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; GmId := -1; GmReported := 1;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMERS'), LongInt(@GmMod)) <> 0 Then
  Begin
    GmMod := 0;
    Exit;
  End;
  FnGmStart := ProcOf(GmMod, 'GmGameStart'); FnGmEnd := ProcOf(GmMod, 'GmGameEnd');
  FnGmAward := ProcOf(GmMod, 'GmAward');
End;

Procedure GmStart;
Begin
  GmId := -1; GmReported := 1;
  If (FnGmStart <> 0) And (TestMode = 0) Then
  Begin
    GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
    If GmId >= 0 Then GmReported := 0;
  End;
End;

{ fin de partie : Res 1 gagnee, 0 perdue, 2 abandonnee ; Medal 0 : aucun trophee }
Procedure GmFinish(Score, Res, Medal : LongInt; Why : String);
Begin
  If (GmReported <> 0) Or (GmId < 0) Then Exit;
  GmReported := 1;
  If Score < 0 Then Score := 0;
  If (Medal > 0) And (FnGmAward <> 0) Then Dummy := DllCall(FnGmAward, GmId, Medal, Z(Why), Score);
  If FnGmEnd <> 0 Then Dummy := DllCall(FnGmEnd, GmId, Score, Res, GameMs Div 1000);
End;

{ ==================================================================== }
{ Image : palette, points, texte                                        }
{ ==================================================================== }

Var
  PalRGB : Array[0..255] Of LongInt;

Procedure SetPal(I, C : LongInt);
Var A : LongInt;
Begin
  PalRGB[I] := C;
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

{ couleur C eclaircie ou assombrie : F en pour cent (100 : telle quelle ;
  au-dela, melange vers le blanc) }
Function Shade(C, F : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  R := (C Shr 16) And 255; G := (C Shr 8) And 255; B := C And 255;
  If F <= 100 Then
  Begin
    R := R * F Div 100; G := G * F Div 100; B := B * F Div 100;
  End
  Else
  Begin
    F := MinI(F - 100, 100);
    R := R + (255 - R) * F Div 100; G := G + (255 - G) * F Div 100; B := B + (255 - B) * F Div 100;
  End;
  Shade := (R Shl 16) Or (G Shl 8) Or B;
End;

{ degrade de N couleurs de C1 a C2 }
Procedure Ramp(I0, N, C1, C2 : LongInt);
Var K, R, G, B : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    R := ((C1 Shr 16) And 255) + (((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * K Div (N - 1);
    G := ((C1 Shr 8) And 255) + (((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * K Div (N - 1);
    B := (C1 And 255) + ((C2 And 255) - (C1 And 255)) * K Div (N - 1);
    SetPal(I0 + K, (R Shl 16) Or (G Shl 8) Or B);
  End;
End;

Procedure InitPal;
Var I, K : LongInt;
Begin
  For I := 0 To 255 Do SetPal(I, 0);
  SetPal(C_BG, $000000);
  For I := 0 To 15 Do SetPal(C_GRAY + I, I * 17 * $10101);
  SetPal(C_WHITE, $FFFFFF); SetPal(C_BLACK, $000000); SetPal(C_PANEL, $CCCCCC); SetPal(C_PDARK, $808080);
  SetPal(C_NAVY, $000080); SetPal(C_RED, $E62828); SetPal(C_GREEN, $28C83C); SetPal(C_YELLOW, $FFE132);
  SetPal(C_ORANGE, $FF9628); SetPal(C_CYAN, $3CDCF0); SetPal(C_MAGENTA, $E650DC); SetPal(C_BLUE, $3C64FF);
  SetPal(C_DKRED, $820A0A); SetPal(C_DKGREEN, $0A640A); SetPal(C_LTGRAY, $E6E6E6);
  For I := 0 To NCls - 1 Do
    For K := 0 To 7 Do SetPal(C_SHIP + I * 8 + K, Shade(ClsRGB[I], 35 + K * 17));
  For I := 0 To 3 Do
  Begin
    SetPal(C_TEAM + I, TeamRGB[I]);
    SetPal(C_TEAM + 4 + I, Shade(TeamRGB[I], 45));
  End;
  SetPal(C_TEAM + 8, $DCDCDC);                   { chacun pour soi : nom gris clair }
  SetPal(C_TEAM + 9, $FFFF78);                   { le joueur de ce poste }
  Ramp(C_FIRE, 6, $FFFFFF, $FFE650);
  Ramp(C_FIRE + 5, 6, $FFE650, $F06414);
  Ramp(C_FIRE + 10, 6, $F06414, $3C0A04);
  Ramp(C_PLASMA, 8, $FFFFFF, $5AA0FF);
  Ramp(C_PLASMA + 7, 9, $5AA0FF, $0A1446);
  Ramp(C_GRN, 16, $032008, $78FF8C);
  { capsules : couleur vive et ombre }
  SetPal(C_CAPS + 0, $3CE650); SetPal(C_CAPS + 1, $0A7814);
  SetPal(C_CAPS + 2, $3CA0FF); SetPal(C_CAPS + 3, $0A3C96);
  SetPal(C_CAPS + 4, $FF3C3C); SetPal(C_CAPS + 5, $8C0A0A);
  SetPal(C_CAPS + 6, $FFE628); SetPal(C_CAPS + 7, $968200);
  SetPal(C_CAPS + 8, $C850FF); SetPal(C_CAPS + 9, $5A1496);
  SetPal(C_CAPS + 10, $FFFFFF); SetPal(C_CAPS + 11, $8C8C9A);
  SetPal(C_GRID, $0E1218); SetPal(C_STAR1, $5A5A6E); SetPal(C_STAR2, $A0A0B4); SetPal(C_STAR3, $F0F0FF);
  SetPal(C_SPACE1, $04060C); SetPal(C_SPACE2, $080C18);
  SetPal(C_ICONBG, $0A1430); SetPal(C_ICONBG2, $14244C);
  SetPal(C_FLAME1, $FFF0A0); SetPal(C_FLAME2, $FFA028); SetPal(C_FLAME3, $C83C0A); SetPal(C_COCK, $141820);
  SetPal(C_GAUGE0, $C8C8CC); SetPal(C_GAUGE0 + 1, $6E6E74);
  Ramp(C_ROCK, 8, $2A2018, $A08C70);
  SetPal(C_DOOR, $28FF6E); SetPal(C_DOOR2, $0A8C32); SetPal(C_LAMP, $5AFF5A); SetPal(C_LAMP2, $147814);
  SetPal(C_PORT1, $B4F0FF); SetPal(C_PORT2, $5078FF); SetPal(C_PORT3, $281E78);
  SetPal(C_SAFE, $1E5A32); SetPal(C_HUDBG, $10141C); SetPal(C_HUDLN, $3C4656);
  SetPal(C_BEAM1, $FFFFFF); SetPal(C_BEAM2, $8CFF78); SetPal(C_BEAM3, $14B428);
  SetPal(C_DISH, $5A5A62); SetPal(C_DISH2, $2E2E34); SetPal(C_DISHHOT, $78FF64); SetPal(C_TRENCH, $1A1A1E);
  SetPal(C_ZONE, $3CC8FF); SetPal(C_SEL, $FFDC28);
  Ramp(C_PIPE, 16, $14181E, $E8ECF2);
  Ramp(C_DS, 16, $16161A, $DCDCE0);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, BW); WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
End;

{ couleur d'equipe d'un indice }
Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Function GetPix(X, Y : LongInt) : LongInt;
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

{ assombrir un rectangle (fond des panneaux du tableau de bord) }
Var
  DimTab : Array[0..255] Of Byte;

Procedure Dim(X1, Y1, X2, Y2 : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    For X := X1 To X2 Do Fb[B + X] := DimTab[Fb[B + X]];
  End;
End;

{ table d'assombrissement : la couleur la plus proche de la moitie }
Procedure InitDim;
Var I, J, R, G, B, Best, BD, D, R2, G2, B2 : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    R := ((PalRGB[I] Shr 16) And 255) Div 3; G := ((PalRGB[I] Shr 8) And 255) Div 3; B := (PalRGB[I] And 255) Div 3;
    Best := 0; BD := $7FFFFFFF;
    For J := 0 To 255 Do
    Begin
      R2 := (PalRGB[J] Shr 16) And 255; G2 := (PalRGB[J] Shr 8) And 255; B2 := PalRGB[J] And 255;
      D := (R - R2) * (R - R2) + (G - G2) * (G - G2) + (B - B2) * (B - B2);
      If D < BD Then
      Begin
        BD := D; Best := J;
      End;
    End;
    DimTab[I] := Best;
  End;
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Begin
  Rect(X1, Y, X2, Y, C);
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
    HLine(Cx - W, Cx + W, Cy + Dy, C);
  End;
End;

Procedure Circle(Cx, Cy, R, C : LongInt);
Var K, N : LongInt;
Begin
  If R <= 0 Then Exit;
  N := MaxI(16, R * 6);
  If N > 1024 Then N := 1024;
  For K := 0 To N - 1 Do Pix(Cx + CosA(K * ANG Div N) * R Div 1024, Cy + SinA(K * ANG Div N) * R Div 1024, C);
End;

Procedure FillTri(X1, Y1, X2, Y2, X3, Y3, C : LongInt);
Var T, Y, Xa, Xb : LongInt;
Begin
  If Y2 < Y1 Then Begin T := X1; X1 := X2; X2 := T; T := Y1; Y1 := Y2; Y2 := T; End;
  If Y3 < Y1 Then Begin T := X1; X1 := X3; X3 := T; T := Y1; Y1 := Y3; Y3 := T; End;
  If Y3 < Y2 Then Begin T := X2; X2 := X3; X3 := T; T := Y2; Y2 := Y3; Y3 := T; End;
  If Y3 = Y1 Then
  Begin
    HLine(MinI(X1, MinI(X2, X3)), MaxI(X1, MaxI(X2, X3)), Y1, C);
    Exit;
  End;
  For Y := Y1 To Y3 Do
  Begin
    Xa := X1 + (X3 - X1) * (Y - Y1) Div (Y3 - Y1);
    If Y < Y2 Then Xb := X1 + (X2 - X1) * (Y - Y1) Div (Y2 - Y1)
    Else If Y3 = Y2 Then Xb := X2
    Else Xb := X2 + (X3 - X2) * (Y - Y2) Div (Y3 - Y2);
    If Xa > Xb Then Begin T := Xa; Xa := Xb; Xb := T; End;
    HLine(Xa, Xb, Y, C);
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

{ police 8 x 16 serree a 7 points par lettre (la 8e colonne du VGA est
  presque toujours vide) : un nom un peu long tient dans une carte }
Procedure FbText7(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      If B <> 0 Then
        For K := 0 To 7 Do
          If (B And ($80 Shr K)) <> 0 Then Pix(X + (I - 1) * 7 + K, Y + R, C);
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

{ petite police (8 points de haut, 7 de large) : deux rangees du VGA
  fondues en une }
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

Function SmallW(S : String) : LongInt;
Begin
  SmallW := Length(S) * 7;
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

{ ==================================================================== }
{ Sons (MDM.DLL)                                                        }
{ ==================================================================== }

Var
  SndBuf : Array[0..199999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn : LongInt;

Procedure MdmInit;
Var H : LongInt;
Begin
  MdmFn := 0; H := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  If DosQueryProcAddr(H, 0, Z('MDMPLAY'), LongInt(@MdmFn)) <> 0 Then MdmFn := 0;
End;

Function MdmPlay(PData, Bytes, Rate, Bits, Ch : LongInt) : LongInt;
Var F, R : LongInt;
Begin
  F := MdmFn; R := 0;
  If F <> 0 Then
    asm
      push ebx
      mov ebx,esp
      mov eax,Ch
      push eax
      mov eax,Bits
      push eax
      mov eax,Rate
      push eax
      mov eax,Bytes
      push eax
      mov eax,PData
      push eax
      mov eax,F
      call eax
      mov esp,ebx
      pop ebx
      mov R,eax
    end;
  MdmPlay := R;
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

{ bruit (explosions) : Hold echantillons tenus, de plus en plus grave }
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

Procedure SndBegin(N : LongInt);
Begin
  SndOfs[N] := NSndBuf; SndPri[N] := SndPrio;
End;

Procedure SndEndOf(N : LongInt);
Begin
  SndLen[N] := NSndBuf - SndOfs[N];
End;

{ sons composes pour ZeroSpace }
Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 1; SndBegin(SN_LASER); AddTone(1500, 600, 45, 30); SndEndOf(SN_LASER);
  SndPrio := 2; SndBegin(SN_BOMB); AddTone(300, 140, 120, 40); SndEndOf(SN_BOMB);
  SndPrio := 3; SndBegin(SN_BOOM); AddNoise(260, 100, 4); SndEndOf(SN_BOOM);
  SndPrio := 5; SndBegin(SN_BIGBOOM); AddNoise(600, 120, 7); AddTone(110, 55, 200, 30); SndEndOf(SN_BIGBOOM);
  SndPrio := 4; SndBegin(SN_PICK); AddTone(880, 880, 50, 34); AddTone(1320, 1760, 80, 34); SndEndOf(SN_PICK);
  SndPrio := 3; SndBegin(SN_HIT); AddNoise(70, 80, 2); SndEndOf(SN_HIT);
  SndPrio := 4; SndBegin(SN_SHIELD); AddTone(400, 1200, 220, 30); SndEndOf(SN_SHIELD);
  SndPrio := 4; SndBegin(SN_TELE); AddTone(2000, 300, 160, 30); AddTone(300, 2000, 160, 30); SndEndOf(SN_TELE);
  SndPrio := 2; SndBegin(SN_MINE); AddTone(700, 700, 40, 30); AddTone(0, 0, 30, 0); AddTone(500, 500, 40, 30);
  SndEndOf(SN_MINE);
  SndPrio := 4; SndBegin(SN_REPEL); AddTone(180, 900, 200, 40); AddNoise(120, 60, 1); SndEndOf(SN_REPEL);
  SndPrio := 7; SndBegin(SN_ALARM);
  AddTone(660, 880, 220, 36); AddTone(880, 660, 220, 36); AddTone(660, 880, 220, 36); AddTone(880, 660, 220, 36);
  SndEndOf(SN_ALARM);
  SndPrio := 7; SndBegin(SN_BEAM); AddTone(90, 140, 400, 44); AddNoise(600, 90, 2); SndEndOf(SN_BEAM);
  SndPrio := 8; SndBegin(SN_STARBOOM); AddNoise(1400, 127, 12); AddTone(80, 40, 400, 40); SndEndOf(SN_STARBOOM);
  SndPrio := 6; SndBegin(SN_CHAT); AddTone(1200, 1200, 40, 26); AddTone(1600, 1600, 60, 26); SndEndOf(SN_CHAT);
  SndPrio := 7; SndBegin(SN_START);
  AddTone(330, 330, 110, 36); AddTone(494, 494, 110, 36); AddTone(659, 659, 110, 36); AddTone(0, 0, 30, 0);
  AddTone(587, 587, 110, 36); AddTone(880, 880, 260, 36);
  SndEndOf(SN_START);
  SndPrio := 8; SndBegin(SN_WIN);
  AddTone(523, 523, 120, 38); AddTone(659, 659, 120, 38); AddTone(784, 784, 120, 38); AddTone(1046, 1046, 300, 38);
  AddTone(784, 784, 110, 38); AddTone(1046, 1046, 420, 38);
  SndEndOf(SN_WIN);
  SndPrio := 8; SndBegin(SN_LOSE);
  AddTone(440, 440, 200, 38); AddTone(392, 392, 200, 38); AddTone(330, 330, 200, 38); AddTone(262, 196, 600, 38);
  SndEndOf(SN_LOSE);
  SndPrio := 2; SndBegin(SN_MISSILE); AddNoise(90, 60, 1); AddTone(900, 1400, 120, 28); SndEndOf(SN_MISSILE);
  SndPrio := 4; SndBegin(SN_ITEM); AddTone(1000, 1000, 40, 30); AddTone(1500, 1500, 60, 30); SndEndOf(SN_ITEM);
  SndPrio := 1; SndBegin(SN_DENY); AddTone(180, 160, 90, 30); SndEndOf(SN_DENY);
End;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (N < 0) Or (N >= NSnd) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := SndNow;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ==================================================================== }
{ Dessins : vaisseaux, icones, etoile, tuiles (faits au demarrage)      }
{ ==================================================================== }

Const
  { vaisseaux dessines pointe en haut, en triangles (unites : demi-point,
    origine au centre) : x1, y1, x2, y2, x3, y3, nuance (0..7 nuances de
    la couleur du vaisseau, 8 cockpit sombre, 9 reacteur orange, 10 blanc) }
  NTri = 96;
  ShipTri : Array[0..NTri * 7 - 1] Of LongInt = (
    { 0 Falcon : fleche en A, bleu }
    0, -26, -20, 22, 0, 12, 6,   0, -26, 0, 12, 20, 22, 3,   0, -16, -9, 10, 9, 10, 7,
    -20, 22, -14, 24, -10, 14, 4,   20, 22, 14, 24, 10, 14, 2,   0, -10, -4, 3, 4, 3, 8,
    -6, 12, -2, 12, -4, 17, 9,   2, 12, 6, 12, 4, 17, 9,   0, 0, 0, 0, 0, 0, -1,
    0, 0, 0, 0, 0, 0, -1,   0, 0, 0, 0, 0, 0, -1,   0, 0, 0, 0, 0, 0, -1,
    { 1 Interceptor : A effile, orange }
    0, -30, -12, 24, 0, 16, 6,   0, -30, 0, 16, 12, 24, 3,   -10, 6, -24, 26, -8, 22, 5,
    10, 6, 24, 26, 8, 22, 2,   0, -18, -5, 10, 5, 10, 7,   0, -14, -3, 0, 3, 0, 8,
    -3, 16, 3, 16, 0, 22, 9,   -24, 26, -22, 14, -21, 26, 7,   24, 26, 22, 14, 21, 26, 4,
    0, 0, 0, 0, 0, 0, -1,   0, 0, 0, 0, 0, 0, -1,   0, 0, 0, 0, 0, 0, -1,
    { 2 Spectre : aile en delta large, violet }
    0, -22, -29, 20, 0, 10, 6,   0, -22, 0, 10, 29, 20, 3,   0, -14, -14, 12, 14, 12, 5,
    -29, 20, -20, 22, -16, 14, 4,   29, 20, 20, 22, 16, 14, 2,   0, -8, -4, 4, 4, 4, 8,
    -5, 10, 5, 10, 0, 16, 9,   0, -22, -3, -10, 3, -10, 7,   0, 0, 0, 0, 0, 0, -1,
    0, 0, 0, 0, 0, 0, -1,   0, 0, 0, 0, 0, 0, -1,   0, 0, 0, 0, 0, 0, -1,
    { 3 Titan : coque trapue, epaules biseautees, gris }
    -12, -24, 12, -24, 20, -14, 6,   -12, -24, 20, -14, -20, -14, 6,   -20, -14, 20, -14, 20, 22, 3,
    -20, -14, 20, 22, -20, 22, 5,   -6, -24, 6, -24, 6, 22, 7,   -6, -24, 6, 22, -6, 22, 7,
    0, -18, -5, -7, 5, -7, 8,   -16, 22, -8, 22, -12, 27, 9,   8, 22, 16, 22, 12, 27, 9,
    -20, 0, -16, 0, -18, 18, 1,   16, 0, 20, 0, 18, 18, 1,   0, 0, 0, 0, 0, 0, -1,
    { 4 Guardian : pentagone, vert d'eau }
    0, 0, 0, -26, 24, -6, 5,   0, 0, 24, -6, 16, 22, 3,   0, 0, 16, 22, -16, 22, 2,
    0, 0, -16, 22, -24, -6, 4,   0, 0, -24, -6, 0, -26, 6,   0, -12, -5, 0, 5, 0, 8,
    -10, 22, -2, 22, -6, 27, 9,   2, 22, 10, 22, 6, 27, 9,   0, -26, -6, -14, 6, -14, 7,
    0, 0, 0, 0, 0, 0, -1,   0, 0, 0, 0, 0, 0, -1,   0, 0, 0, 0, 0, 0, -1,
    { 5 Phantom : losange a ailes en fleche, rose-magenta }
    0, -26, -10, 0, 0, 20, 6,   0, -26, 0, 20, 10, 0, 3,   -6, 2, -27, 18, -8, 13, 5,
    6, 2, 27, 18, 8, 13, 2,   -27, 18, -22, 22, -16, 15, 4,   27, 18, 22, 22, 16, 15, 1,
    0, -10, -3, 1, 3, 1, 8,   -3, 16, 3, 16, 0, 23, 9,   0, -26, -2, -14, 2, -14, 7,
    0, 0, 0, 0, 0, 0, -1,   0, 0, 0, 0, 0, 0, -1,   0, 0, 0, 0, 0, 0, -1,
    { 6 Destroyer : A large a ailes basses, rouge brique }
    0, -26, -12, 20, 0, 14, 6,   0, -26, 0, 14, 12, 20, 3,   -8, 4, -29, 22, -6, 20, 5,
    8, 4, 29, 22, 6, 20, 2,   -23, 8, -20, 8, -20, 22, 7,   20, 8, 23, 8, 23, 22, 4,
    0, -10, -4, 2, 4, 2, 8,   -8, 16, -2, 16, -5, 22, 9,   2, 16, 8, 16, 5, 22, 9,
    0, -20, -4, -4, 4, -4, 7,   0, 0, 0, 0, 0, 0, -1,   0, 0, 0, 0, 0, 0, -1,
    { 7 Sentinel : ecusson trapeze (plus large en haut), vert olive }
    -20, -22, 20, -22, 0, 0, 6,   20, -22, 12, 18, 0, 0, 3,   12, 18, -12, 18, 0, 0, 4,
    -12, 18, -20, -22, 0, 0, 5,   -12, 18, 12, 18, 0, 26, 2,   0, -10, -4, 2, 4, 2, 8,
    -14, -22, 14, -22, 0, -16, 7,   -4, 20, 4, 20, 0, 25, 9,   -16, -6, -12, -6, -14, 8, 1,
    12, -6, 16, -6, 14, 8, 1,   0, 0, 0, 0, 0, 0, -1,   0, 0, 0, 0, 0, 0, -1);

Var
  Art : Array[0..64 * 64 - 1] Of Byte;                   { dessin d'un vaisseau, deux fois plus grand }
  SprImg : Array[0..NCls * NAngS * SprW * SprW - 1] Of Byte;
  IconImg : Array[0..NCls * IconW * IconW - 1] Of Byte;
  MiniIc : Array[0..NCls * 100 - 1] Of Byte;            { icone 10 x 10 (liste des joueurs) }
  DsImg : Array[0..(2 * DsR + 1) * (2 * DsR + 1) - 1] Of Byte;
  TileImg : Array[0..64 * 256 - 1] Of Byte;              { 0..31 tuyaux (masque x 2), 32..36 portes, murs ; 40..55 asteroides }

{ trace des triangles d'une classe dans Art (64 x 64) }
Procedure ArtTri(X1, Y1, X2, Y2, X3, Y3, C : LongInt);
Var T, Y, Xa, Xb, X : LongInt;
Begin
  If Y2 < Y1 Then Begin T := X1; X1 := X2; X2 := T; T := Y1; Y1 := Y2; Y2 := T; End;
  If Y3 < Y1 Then Begin T := X1; X1 := X3; X3 := T; T := Y1; Y1 := Y3; Y3 := T; End;
  If Y3 < Y2 Then Begin T := X2; X2 := X3; X3 := T; T := Y2; Y2 := Y3; Y3 := T; End;
  If Y3 = Y1 Then Exit;
  For Y := Y1 To Y3 Do
  Begin
    Xa := X1 + (X3 - X1) * (Y - Y1) Div (Y3 - Y1);
    If Y < Y2 Then Xb := X1 + (X2 - X1) * (Y - Y1) Div (Y2 - Y1)
    Else If Y3 = Y2 Then Xb := X2
    Else Xb := X2 + (X3 - X2) * (Y - Y2) Div (Y3 - Y2);
    If Xa > Xb Then Begin T := Xa; Xa := Xb; Xb := T; End;
    For X := Xa To Xb Do
      If (X + 32 >= 0) And (X + 32 < 64) And (Y + 32 >= 0) And (Y + 32 < 64) Then Art[(Y + 32) * 64 + X + 32] := C;
  End;
End;

Procedure MakeArt(Cls : LongInt);
Var K, S, C, B : LongInt;
Begin
  FillChar(Art, SizeOf(Art), 0);
  For K := 0 To 11 Do
  Begin
    B := (Cls * 12 + K) * 7;
    S := ShipTri[B + 6];
    If S >= 0 Then
    Begin
      If S <= 7 Then C := C_SHIP + Cls * 8 + S
      Else If S = 8 Then C := C_COCK
      Else If S = 9 Then C := C_FLAME2
      Else C := C_WHITE;
      ArtTri(ShipTri[B], ShipTri[B + 1], ShipTri[B + 2], ShipTri[B + 3], ShipTri[B + 4], ShipTri[B + 5], C);
    End;
  End;
End;

{ images tournees (64 angles) et contour sombre }
Procedure MakeSprites;
Var Cls, A, X, Y, Dx, Dy, Ax, Ay, R, Cr, Sr, B, C : LongInt; Tmp : Array[0..SprW * SprW - 1] Of Byte;
Begin
  For Cls := 0 To NCls - 1 Do
  Begin
    MakeArt(Cls);
    For A := 0 To NAngS - 1 Do
    Begin
      R := A * (ANG Div NAngS) - 3 * ANG Div 4;
      Cr := CosA(R); Sr := SinA(R);
      For Y := 0 To SprW - 1 Do
        For X := 0 To SprW - 1 Do
        Begin
          { centre du point (en quarts de point), puis repere du dessin }
          Dx := X * 4 - 62; Dy := Y * 4 - 62;
          Ax := (Dx * Cr + Dy * Sr) Div 2048;
          Ay := (-Dx * Sr + Dy * Cr) Div 2048;
          If (Ax >= -32) And (Ax < 32) And (Ay >= -32) And (Ay < 32) Then C := Art[(Ay + 32) * 64 + Ax + 32]
          Else C := 0;
          Tmp[Y * SprW + X] := C;
        End;
      B := (Cls * NAngS + A) * SprW * SprW;
      For Y := 0 To SprW - 1 Do
        For X := 0 To SprW - 1 Do
        Begin
          C := Tmp[Y * SprW + X];
          If C = 0 Then
            If ((X > 0) And (Tmp[Y * SprW + X - 1] <> 0)) Or ((X < SprW - 1) And (Tmp[Y * SprW + X + 1] <> 0)) Or
               ((Y > 0) And (Tmp[(Y - 1) * SprW + X] <> 0)) Or ((Y < SprW - 1) And (Tmp[(Y + 1) * SprW + X] <> 0)) Then
              C := C_BLACK;
          SprImg[B + Y * SprW + X] := C;
        End;
    End;
  End;
End;

{ icone 56 x 56 : fond bleu nuit etoile, vaisseau pointe en haut, flamme
  orange du reacteur dessous ; et petite icone 10 x 10 }
Procedure MakeIcons;
Var Cls, X, Y, Ax, Ay, C, B, K, Fy : LongInt;
Begin
  For Cls := 0 To NCls - 1 Do
  Begin
    MakeArt(Cls);
    B := Cls * IconW * IconW;
    For Y := 0 To IconW - 1 Do
      For X := 0 To IconW - 1 Do
      Begin
        If Y < IconW Div 2 Then C := C_ICONBG Else C := C_ICONBG2;
        IconImg[B + Y * IconW + X] := C;
      End;
    { etoiles }
    For K := 0 To 9 Do
    Begin
      X := (K * 37 + Cls * 11) Mod IconW; Y := (K * 23 + Cls * 7 + 5) Mod IconW;
      If K Mod 3 = 0 Then C := C_STAR3 Else C := C_STAR1;
      IconImg[B + Y * IconW + X] := C;
    End;
    { flamme sous le vaisseau }
    For Y := 0 To 9 Do
      For X := -4 + Y Div 3 To 4 - Y Div 3 Do
      Begin
        Fy := 44 + Y;
        If Fy < IconW Then
        Begin
          If (AbsI(X) <= 1) And (Y < 6) Then C := C_FLAME1 Else If Y < 6 Then C := C_FLAME2 Else C := C_FLAME3;
          IconImg[B + Fy * IconW + 28 + X] := C;
        End;
      End;
    { vaisseau (dessin de 64 ramene a 48) }
    For Y := 0 To 47 Do
      For X := 0 To 47 Do
      Begin
        Ax := X * 64 Div 48; Ay := Y * 64 Div 48;
        C := Art[Ay * 64 + Ax];
        If C <> 0 Then IconImg[B + (Y + 2) * IconW + X + 4] := C;
      End;
    { petite icone }
    For Y := 0 To 9 Do
      For X := 0 To 9 Do MiniIc[Cls * 100 + Y * 10 + X] := Art[(Y * 64 Div 10 + 3) * 64 + X * 64 Div 10 + 3];
  End;
End;

{ l'Etoile OS2-Zero de la mort : sphere grise eclairee en haut a gauche,
  tranchee equatoriale, panneaux, parabole concave en haut a droite }
Procedure MakeStar;
Var X, Y, D2, Zz, L, C, W, Lat, Lon, Ty, Ddx, Ddy, Dd, Px, Py, H : LongInt;
Begin
  W := 2 * DsR + 1;
  Px := CosA(DsDishA) * DsDishD Div 1024; Py := SinA(DsDishA) * DsDishD Div 1024;
  For Y := -DsR To DsR Do
    For X := -DsR To DsR Do
    Begin
      D2 := X * X + Y * Y;
      C := 0;
      If D2 <= DsR * DsR Then
      Begin
        Zz := ISqrt(DsR * DsR - D2);
        { eclairage : lumiere (-0,45 ; -0,55 ; 0,70) }
        L := (-45 * X - 55 * Y + 70 * Zz) Div DsR;           { -100..100 }
        L := 3 + (L + 30) * 12 Div 130;
        { panneaux : meridiens et paralleles }
        Lat := (Y + DsR) * 12 Div (2 * DsR + 1);
        Lon := AngOf(Zz + 1, X) Div 160;
        H := (Lat * 7 + Lon * 13) Mod 5;
        If H = 0 Then Inc(L) Else If H = 3 Then Dec(L);
        If ((Y + DsR) Mod 15 = 0) Or (AngOf(Zz + 1, X) Mod 160 < 8) Then Dec(L, 2);
        { tranchee equatoriale (vue un peu d'en haut) }
        Ty := Zz * 14 Div 100;
        If AbsI(Y - Ty) <= 2 Then L := 1
        Else If (Y - Ty = 3) Or (Y - Ty = -3) Then L := L + 2;
        { bord assombri }
        If D2 > (DsR - 2) * (DsR - 2) Then L := L - 3;
        L := Clamp(L, 0, 15);
        C := C_DS + L;
        { parabole concave : eclairage inverse, anneaux }
        Ddx := X - Px; Ddy := Y - Py;
        Dd := Ddx * Ddx + Ddy * Ddy;
        If Dd <= DsDishR * DsDishR Then
        Begin
          L := (45 * Ddx + 55 * Ddy) * 6 Div (DsDishR * 100) + 6;
          If (ISqrt(Dd) Mod 7) = 0 Then L := L - 2;
          If Dd > (DsDishR - 2) * (DsDishR - 2) Then L := 2;
          L := Clamp(L, 0, 15);
          C := C_DS + L;
          If Dd <= 9 Then C := C_DISH;
        End;
      End;
      DsImg[(Y + DsR) * W + X + DsR] := C;
    End;
End;

{ tuyaux : masque des voisins (1 haut, 2 droite, 4 bas, 8 gauche) ;
  variante 1 : bride ou lampe verte }
Function PipeC(D : LongInt) : LongInt;
Begin
  { D : distance au centre du tuyau (0..5) }
  PipeC := C_PIPE + Clamp(14 - D * D Div 2 - D, 1, 15);
End;

Procedure MakeTiles;
Var M, V, X, Y, B, C, D, K, Cut : LongInt;
Begin
  FillChar(TileImg, SizeOf(TileImg), 0);
  For M := 0 To 15 Do
    For V := 0 To 1 Do
    Begin
      B := (M * 2 + V) * 256;
      If (M = 10) Or (M = 5) Then
      Begin
        { droit : horizontal (gauche + droite) ou vertical }
        For Y := 0 To 15 Do
          For X := 0 To 15 Do
          Begin
            If M = 10 Then D := AbsI(Y * 2 - 15) Div 2 Else D := AbsI(X * 2 - 15) Div 2;
            If D <= 5 Then TileImg[B + Y * 16 + X] := PipeC(D);
            { bride }
            If V = 1 Then
            Begin
              If M = 10 Then K := X Else K := Y;
              If (K <= 1) And (D <= 6) Then
              Begin
                If K = 0 Then C := C_PIPE + 4 Else C := C_PIPE + 12;
                If D = 6 Then C := C_PIPE + 3;
                TileImg[B + Y * 16 + X] := C;
              End;
            End;
          End;
      End
      Else
      Begin
        { bras vers les voisins }
        For Y := 0 To 15 Do
          For X := 0 To 15 Do
          Begin
            C := 0;
            If ((M And 1) <> 0) And (Y < 8) Then
            Begin
              D := AbsI(X * 2 - 15) Div 2;
              If D <= 5 Then C := PipeC(D);
            End;
            If ((M And 4) <> 0) And (Y >= 8) Then
            Begin
              D := AbsI(X * 2 - 15) Div 2;
              If D <= 5 Then C := PipeC(D);
            End;
            If ((M And 8) <> 0) And (X < 8) Then
            Begin
              D := AbsI(Y * 2 - 15) Div 2;
              If D <= 5 Then C := PipeC(D);
            End;
            If ((M And 2) <> 0) And (X >= 8) Then
            Begin
              D := AbsI(Y * 2 - 15) Div 2;
              If D <= 5 Then C := PipeC(D);
            End;
            If C <> 0 Then TileImg[B + Y * 16 + X] := C;
          End;
        { raccord carre en relief, coins en biseau }
        For Y := 1 To 14 Do
          For X := 1 To 14 Do
          Begin
            Cut := 0;
            If (X + Y < 4) Or ((15 - X) + Y < 4) Or (X + (15 - Y) < 4) Or ((15 - X) + (15 - Y) < 4) Then Cut := 1;
            If Cut = 0 Then
            Begin
              If (X = 1) Or (Y = 1) Or (X + Y = 4) Then C := C_PIPE + 14
              Else If (X = 14) Or (Y = 14) Or ((15 - X) + (15 - Y) = 4) Then C := C_PIPE + 3
              Else If (X = 2) Or (Y = 2) Then C := C_PIPE + 12
              Else If (X = 13) Or (Y = 13) Then C := C_PIPE + 5
              Else C := C_PIPE + 9 - (X + Y) Div 8;
              TileImg[B + Y * 16 + X] := C;
            End;
          End;
        { rivets }
        TileImg[B + 4 * 16 + 4] := C_PIPE + 15; TileImg[B + 4 * 16 + 11] := C_PIPE + 15;
        TileImg[B + 11 * 16 + 4] := C_PIPE + 4; TileImg[B + 11 * 16 + 11] := C_PIPE + 4;
        { lampe verte }
        If V = 1 Then
          For Y := 6 To 9 Do
            For X := 6 To 9 Do
            Begin
              If (Y = 6) And (X = 6) Or (Y = 6) And (X = 9) Or (Y = 9) And (X = 6) Or (Y = 9) And (X = 9) Then C := C_PIPE + 6
              Else If (X = 7) And (Y = 7) Then C := C_WHITE
              Else If (X + Y < 15) Then C := C_LAMP Else C := C_LAMP2;
              TileImg[B + Y * 16 + X] := C;
            End;
      End;
    End;
  { 32 : porte fermee (champ de force vertical), 33 : horizontal ;
    34, 35 : porte ouverte (cadre seul) ; 36 : mur temporaire }
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      If X Mod 4 = 1 Then C := C_DOOR Else If X Mod 4 = 2 Then C := C_DOOR2 Else C := 0;
      If (Y Mod 5 = 0) And (C = 0) Then C := C_DOOR2;
      TileImg[32 * 256 + Y * 16 + X] := C;
      If Y Mod 4 = 1 Then C := C_DOOR Else If Y Mod 4 = 2 Then C := C_DOOR2 Else C := 0;
      If (X Mod 5 = 0) And (C = 0) Then C := C_DOOR2;
      TileImg[33 * 256 + Y * 16 + X] := C;
      If ((X = 0) Or (X = 15)) And (Y Mod 3 = 0) Then TileImg[34 * 256 + Y * 16 + X] := C_DOOR2;
      If ((Y = 0) Or (Y = 15)) And (X Mod 3 = 0) Then TileImg[35 * 256 + Y * 16 + X] := C_DOOR2;
      { mur temporaire : briques orangees }
      If (Y Mod 4 = 3) Or (((X + (Y Div 4) * 4) Mod 8) = 0) Then C := C_FIRE + 13
      Else If Y Mod 4 = 0 Then C := C_FIRE + 8 Else C := C_FIRE + 10;
      TileImg[36 * 256 + Y * 16 + X] := C;
    End;
  { asteroides : texture granuleuse, coins arrondis selon les voisins }
  For M := 0 To 15 Do
    For Y := 0 To 15 Do
      For X := 0 To 15 Do
      Begin
        K := ((X * 7 + Y * 13 + (X * Y) Mod 5) * 2654435) Shr 9;
        C := C_ROCK + 2 + (K Mod 3);
        If (X + Y) < 8 Then Inc(C);
        If (X + Y) > 24 Then Dec(C);
        If ((X * 3 + Y * 5) Mod 11 = 0) Then C := C_ROCK + 1;
        Cut := 0;
        If ((M And 1) = 0) And ((M And 8) = 0) And ((7 - X) * (7 - X) + (7 - Y) * (7 - Y) > 49) And (X < 8) And (Y < 8) Then Cut := 1;
        If ((M And 1) = 0) And ((M And 2) = 0) And ((X - 8) * (X - 8) + (7 - Y) * (7 - Y) > 49) And (X >= 8) And (Y < 8) Then Cut := 1;
        If ((M And 4) = 0) And ((M And 8) = 0) And ((7 - X) * (7 - X) + (Y - 8) * (Y - 8) > 49) And (X < 8) And (Y >= 8) Then Cut := 1;
        If ((M And 4) = 0) And ((M And 2) = 0) And ((X - 8) * (X - 8) + (Y - 8) * (Y - 8) > 49) And (X >= 8) And (Y >= 8) Then Cut := 1;
        If Cut <> 0 Then C := 0;
        TileImg[(40 + M) * 256 + Y * 16 + X] := C;
      End;
End;

{ ==================================================================== }
{ Cartes : la grande arene (257 x 257 tuiles) et l'arene du duel        }
{ ==================================================================== }

Const
  BR_OPEN = 0; BR_GAP = 1; BR_DOOR = 2; BR_WALL = 3;
  MaxPortal = 8;
  MaxSpawnPt = 64;

Var
  Mp : Array[0..MaxMW * MaxMW + 600] Of Byte;  { 257 x 257 tuiles au plus }
  MW, MH, NRm, WorldW, WorldH : LongInt;        { tuiles ; salles par cote ; taille en points }
  BrV, BrH : Array[0..MaxRooms * MaxRooms - 1] Of Byte;
  RoomKind : Array[0..MaxRooms * MaxRooms - 1] Of Byte;   { 1 base, 2 centre, 3 zone de bonus }
  QV, QH, QK : Array[0..63] Of Byte;            { quart de carte : bordures et salles }
  MapSeed : LongInt;
  PoN : LongInt;
  PoX, PoY, PoDst : Array[0..MaxPortal - 1] Of LongInt;      { portails (points) }
  CenterX, CenterY : LongInt;                   { centre de la carte (points) }
  BaseX, BaseY : Array[0..3] Of LongInt;        { centre des bases (points) }
  SafeX1, SafeY1, SafeX2, SafeY2 : Array[0..3] Of LongInt; { zones securisees (points) }
  SafeOn : LongInt;
  ZnN : LongInt;
  ZnX, ZnY, ZnOwn, ZnProg, ZnBy : Array[0..4] Of LongInt;  { zones de domination }
  MiniMap : Array[0..129 * 129 - 1] Of Byte;    { minicarte (un point pour deux tuiles) }
  MiniW : LongInt;
  DuelMap : LongInt;

Function MapRnd(N : LongInt) : LongInt;
Begin
  MapSeed := (MapSeed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then MapRnd := 0 Else MapRnd := (MapSeed Shr 8) Mod N;
End;

Function TileAt(Tx, Ty : LongInt) : LongInt;
Begin
  If (Tx < 0) Or (Ty < 0) Or (Tx >= MW) Or (Ty >= MH) Then TileAt := T_WALL Else TileAt := Mp[Ty * MW + Tx];
End;

Procedure SetTile(Tx, Ty, V : LongInt);
Begin
  If (Tx >= 0) And (Ty >= 0) And (Tx < MW) And (Ty < MH) Then Mp[Ty * MW + Tx] := V;
End;

{ portes a champ de force : fermees 2 s sur 5, en decale }
Function DoorClosed(Tx, Ty : LongInt) : Boolean;
Begin
  DoorClosed := ((Tick + ((Tx Div RoomT + Ty Div RoomT) Mod 2) * 80) Mod 160) < 64;
End;

Function SolidT(Tx, Ty : LongInt) : Boolean;
Var V : LongInt;
Begin
  V := TileAt(Tx, Ty);
  If V = T_EMPTY Then SolidT := False
  Else If V = T_DOOR Then SolidT := DoorClosed(Tx, Ty)
  Else If V = T_PORTAL Then SolidT := False
  Else SolidT := True;
End;

{ un point du monde (en points) est-il dans un mur ? }
Function SolidP(X, Y : LongInt) : Boolean;
Begin
  If (X < 0) Or (Y < 0) Then SolidP := True Else SolidP := SolidT(X Div TS, Y Div TS);
End;

{ ligne de vue entre deux points (en points), pas de 8 points }
Function LosP(X1, Y1, X2, Y2 : LongInt) : Boolean;
Var N, K, Dx, Dy : LongInt;
Begin
  LosP := False;
  Dx := X2 - X1; Dy := Y2 - Y1;
  N := MaxI(AbsI(Dx), AbsI(Dy)) Div 8;
  If N > 300 Then Exit;
  For K := 1 To N Do
    If SolidP(X1 + Dx * K Div (N + 1), Y1 + Dy * K Div (N + 1)) Then Exit;
  LosP := True;
End;

Function RoomOf(X, Y : LongInt) : LongInt;
Var Rx, Ry : LongInt;
Begin
  Rx := Clamp(X Div (TS * RoomT), 0, NRm - 1); Ry := Clamp(Y Div (TS * RoomT), 0, NRm - 1);
  RoomOf := Ry * NRm + Rx;
End;

{ bordure entre deux salles voisines (BR_*), BR_WALL si elles ne le sont pas }
Function Border(A, B : LongInt) : LongInt;
Var T : LongInt;
Begin
  Border := BR_WALL;
  If A > B Then
  Begin
    T := A; A := B; B := T;
  End;
  If (B = A + 1) And (A Mod NRm <> NRm - 1) Then Border := BrV[(A Div NRm) * MaxRooms + A Mod NRm]
  Else If B = A + NRm Then Border := BrH[(A Div NRm) * MaxRooms + A Mod NRm];
End;

{ point de passage (centre de l'ouverture) entre deux salles voisines }
Procedure DoorPt(A, B : LongInt; Var X, Y : LongInt);
Var T, R, C : LongInt;
Begin
  If A > B Then
  Begin
    T := A; A := B; B := T;
  End;
  R := A Div NRm; C := A Mod NRm;
  If B = A + 1 Then
  Begin
    X := (RoomT * (C + 1)) * TS + TS Div 2; Y := (RoomT * R + 8) * TS + TS Div 2;
  End
  Else
  Begin
    X := (RoomT * C + 8) * TS + TS Div 2; Y := (RoomT * (R + 1)) * TS + TS Div 2;
  End;
End;

{ ligne de mur sur une bordure : verticale (V) ou horizontale }
Procedure WallLine(Vert : Boolean; R, C, Kind : LongInt);
Var K, X, Y, V : LongInt;
Begin
  If Kind = BR_OPEN Then Exit;
  For K := 0 To RoomT Do
  Begin
    V := T_WALL;
    If (Kind <> BR_WALL) And (K >= 6) And (K <= 10) Then
    Begin
      If Kind = BR_DOOR Then V := T_DOOR Else V := T_EMPTY;
    End;
    If Vert Then
    Begin
      X := RoomT * (C + 1); Y := RoomT * R + K;
    End
    Else
    Begin
      X := RoomT * C + K; Y := RoomT * (R + 1);
    End;
    If (V <> T_EMPTY) Or (TileAt(X, Y) <> T_WALL) Or ((K <> 0) And (K <> RoomT)) Then SetTile(X, Y, V);
  End;
End;

{ bordures du quart (salles 0..H-1) : H = NRm / 2 ; indice r * 8 + c }
Function QIdx(R, C : LongInt) : LongInt;
Begin
  QIdx := R * 8 + C;
End;

{ labyrinthe du quart : arbre couvrant (parcours en profondeur), puis
  ouvertures supplementaires }
Procedure MakeQuarter(H : LongInt; Duel : Boolean);
Var Stk : Array[0..63] Of LongInt; Seen : Array[0..63] Of Byte; Sp, Cur, R, C, N, K, D, Nr, Nc, Pick : LongInt;
    Cand : Array[0..3] Of LongInt;
Begin
  For K := 0 To 63 Do
  Begin
    QV[K] := BR_WALL; QH[K] := BR_WALL; QK[K] := 0; Seen[K] := 0;
  End;
  Sp := 0; Stk[0] := 0; Seen[0] := 1;
  While Sp >= 0 Do
  Begin
    Cur := Stk[Sp]; R := Cur Div 8; C := Cur Mod 8;
    N := 0;
    For D := 0 To 3 Do
    Begin
      Nr := R; Nc := C;
      Case D Of
        0 : Dec(Nr);
        1 : Inc(Nc);
        2 : Inc(Nr);
        3 : Dec(Nc);
      End;
      If (Nr >= 0) And (Nc >= 0) And (Nr < H) And (Nc < H) Then
        If Seen[QIdx(Nr, Nc)] = 0 Then
        Begin
          Cand[N] := D;
          Inc(N);
        End;
    End;
    If N = 0 Then Dec(Sp)
    Else
    Begin
      D := Cand[MapRnd(N)];
      Nr := R; Nc := C;
      Case D Of
        0 : Dec(Nr);
        1 : Inc(Nc);
        2 : Inc(Nr);
        3 : Dec(Nc);
      End;
      Pick := MapRnd(100);
      If Pick < 20 Then K := BR_OPEN Else If Pick < 34 Then K := BR_DOOR Else K := BR_GAP;
      If Duel Then K := BR_OPEN;
      Case D Of
        0 : QH[QIdx(Nr, Nc)] := K;
        1 : QV[QIdx(R, C)] := K;
        2 : QH[QIdx(R, C)] := K;
        3 : QV[QIdx(Nr, Nc)] := K;
      End;
      Seen[QIdx(Nr, Nc)] := 1;
      Inc(Sp);
      Stk[Sp] := QIdx(Nr, Nc);
    End;
  End;
  { ouvertures en plus (les boucles evitent les culs-de-sac) ; bordures sur
    l'axe (colonne ou rangee H - 1 vers H) }
  For R := 0 To H - 1 Do
    For C := 0 To H - 1 Do
    Begin
      If (QV[QIdx(R, C)] = BR_WALL) And (MapRnd(100) < 45) Then
        If MapRnd(3) = 0 Then QV[QIdx(R, C)] := BR_DOOR Else QV[QIdx(R, C)] := BR_GAP;
      If (QH[QIdx(R, C)] = BR_WALL) And (MapRnd(100) < 45) Then
        If MapRnd(3) = 0 Then QH[QIdx(R, C)] := BR_DOOR Else QH[QIdx(R, C)] := BR_GAP;
      If Duel And (MapRnd(100) < 75) Then
      Begin
        QV[QIdx(R, C)] := BR_OPEN; QH[QIdx(R, C)] := BR_OPEN;
      End;
    End;
  If Not Duel Then
  Begin
    { base en coin (2 x 2 salles ouvertes) et centre ouvert (l'etoile) }
    QV[QIdx(0, 0)] := BR_OPEN; QV[QIdx(1, 0)] := BR_OPEN; QH[QIdx(0, 0)] := BR_OPEN; QH[QIdx(0, 1)] := BR_OPEN;
    QV[QIdx(1, 1)] := BR_GAP; QH[QIdx(1, 1)] := BR_GAP; QV[QIdx(0, 1)] := BR_GAP; QH[QIdx(1, 0)] := BR_GAP;
    QK[QIdx(0, 0)] := 1; QK[QIdx(0, 1)] := 1; QK[QIdx(1, 0)] := 1; QK[QIdx(1, 1)] := 1;
    For R := H - 2 To H - 1 Do
      For C := H - 2 To H - 1 Do
      Begin
        QV[QIdx(R, C)] := BR_OPEN; QH[QIdx(R, C)] := BR_OPEN; QK[QIdx(R, C)] := 2;
      End;
    QV[QIdx(H - 2, H - 3)] := BR_GAP; QV[QIdx(H - 1, H - 3)] := BR_GAP;
    QH[QIdx(H - 3, H - 2)] := BR_GAP; QH[QIdx(H - 3, H - 1)] := BR_GAP;
    { quelques salles de bonus }
    For K := 0 To 4 Do
    Begin
      R := 2 + MapRnd(H - 4); C := MapRnd(H - 2);
      If QK[QIdx(R, C)] = 0 Then QK[QIdx(R, C)] := 3;
    End;
  End;
End;

{ pose d'une tuile dans le quart et ses trois reflets }
Procedure Put4(X, Y, V : LongInt);
Begin
  SetTile(X, Y, V); SetTile(MW - 1 - X, Y, V); SetTile(X, MH - 1 - Y, V); SetTile(MW - 1 - X, MH - 1 - Y, V);
End;

Function FreeArea(X, Y, R : LongInt) : Boolean;
Var I, J : LongInt;
Begin
  FreeArea := False;
  For J := Y - R To Y + R Do
    For I := X - R To X + R Do
      If TileAt(I, J) <> T_EMPTY Then Exit;
  FreeArea := True;
End;

Procedure BuildMap(Duel : Boolean);
Var H, R, C, Fr, Fc, K, X, Y, X0, Y0, Rad, I, J, Len, Dir, Q : LongInt;
Begin
  If Duel Then
  Begin
    NRm := 4; MapSeed := 1907;
  End
  Else
  Begin
    NRm := 16; MapSeed := 2026;
  End;
  DuelMap := Ord(Duel);
  MW := NRm * RoomT + 1; MH := MW;
  WorldW := MW * TS; WorldH := MH * TS;
  H := NRm Div 2;
  FillChar(Mp, SizeOf(Mp), 0);
  MakeQuarter(H, Duel);
  { bordures de toute la carte, par symetrie }
  For R := 0 To NRm - 1 Do
    For C := 0 To NRm - 1 Do
    Begin
      If R < H Then Fr := R Else Fr := NRm - 1 - R;
      If C < H Then Fc := C Else Fc := NRm - 2 - C;
      If C < NRm - 1 Then BrV[R * MaxRooms + C] := QV[QIdx(Fr, Fc)];
      If R < H Then Fr := R Else Fr := NRm - 2 - R;
      If C < H Then Fc := C Else Fc := NRm - 1 - C;
      If R < NRm - 1 Then BrH[R * MaxRooms + C] := QH[QIdx(Fr, Fc)];
      If R < H Then Fr := R Else Fr := NRm - 1 - R;
      If C < H Then Fc := C Else Fc := NRm - 1 - C;
      RoomKind[R * MaxRooms + C] := QK[QIdx(Fr, Fc)];
    End;
  { murs du pourtour }
  For K := 0 To MW - 1 Do
  Begin
    SetTile(K, 0, T_WALL); SetTile(K, MH - 1, T_WALL); SetTile(0, K, T_WALL); SetTile(MW - 1, K, T_WALL);
  End;
  For R := 0 To NRm - 1 Do
    For C := 0 To NRm - 1 Do
    Begin
      If C < NRm - 1 Then WallLine(True, R, C, BrV[R * MaxRooms + C]);
      If R < NRm - 1 Then WallLine(False, R, C, BrH[R * MaxRooms + C]);
    End;
  { decor des salles du quart (asteroides, bouts de tuyaux), reflete }
  For R := 0 To H - 1 Do
    For C := 0 To H - 1 Do
    Begin
      If (QK[QIdx(R, C)] = 1) Or (QK[QIdx(R, C)] = 2) Then Continue;
      X0 := C * RoomT; Y0 := R * RoomT;
      K := MapRnd(100);
      If Duel Then K := K Div 2 + 25;
      If K < 34 Then
      Begin
        { amas d'asteroides }
        X := X0 + 4 + MapRnd(9); Y := Y0 + 4 + MapRnd(9);
        Rad := 1 + MapRnd(2);
        For J := -Rad To Rad Do
          For I := -Rad - 1 To Rad + 1 Do
            If I * I * 2 + J * J * 3 <= Rad * Rad * 4 + MapRnd(3) Then
              If (X + I > X0 + 2) And (X + I < X0 + RoomT - 2) And (Y + J > Y0 + 2) And (Y + J < Y0 + RoomT - 2) Then
                Put4(X + I, Y + J, T_ROCK);
      End
      Else If K < 62 Then
      Begin
        { bout de tuyau en L ou droit }
        X := X0 + 4 + MapRnd(8); Y := Y0 + 4 + MapRnd(8);
        Len := 3 + MapRnd(4); Dir := MapRnd(2);
        For I := 0 To Len - 1 Do
          If Dir = 0 Then
          Begin
            If X + I < X0 + RoomT - 3 Then Put4(X + I, Y, T_WALL);
          End
          Else If Y + I < Y0 + RoomT - 3 Then Put4(X, Y + I, T_WALL);
        If MapRnd(2) = 0 Then
          For I := 1 To 2 + MapRnd(2) Do
            If Dir = 0 Then Put4(X, Y + I, T_WALL) Else Put4(X + I, Y, T_WALL);
      End;
    End;
  { le centre exact (axes) peut avoir recu des murs : on le degage }
  CenterX := (MW Div 2) * TS + TS Div 2; CenterY := (MH Div 2) * TS + TS Div 2;
  If Not Duel Then
    For J := -14 To 14 Do
      For I := -14 To 14 Do
        If TileAt(MW Div 2 + I, MH Div 2 + J) <> T_EMPTY Then SetTile(MW Div 2 + I, MH Div 2 + J, T_EMPTY);
  { portails : deux par quart, relies en diagonale }
  PoN := 0;
  If Not Duel Then
    For K := 0 To 1 Do
    Begin
      Q := 0;
      Repeat
        If K = 0 Then
        Begin
          R := 2 + MapRnd(H - 4); C := 4 + MapRnd(H - 5);
        End
        Else
        Begin
          R := 4 + MapRnd(H - 5); C := 2 + MapRnd(H - 4);
        End;
        X := C * RoomT + 8; Y := R * RoomT + 8;
        Inc(Q);
      { pas de portail au milieu d'une zone de domination }
      Until (FreeArea(X, Y, 2) And (QK[QIdx(R, C)] = 0) And
             Not (((AbsI(X - (4 * RoomT + 8)) < 12) Or (AbsI(MW - 1 - X - (4 * RoomT + 8)) < 12)) And
                  ((AbsI(Y - (4 * RoomT + 8)) < 12) Or (AbsI(MH - 1 - Y - (4 * RoomT + 8)) < 12)))) Or (Q > 60);
      For J := 0 To 3 Do
      Begin
        If (J = 1) Or (J = 3) Then I := MW - 1 - X Else I := X;
        If J >= 2 Then Q := MH - 1 - Y Else Q := Y;
        PoX[PoN] := I * TS + TS Div 2; PoY[PoN] := Q * TS + TS Div 2;
        SetTile(I, Q, T_PORTAL);
        Inc(PoN);
      End;
      { 0 <-> 3, 1 <-> 2 (diagonales) }
      PoDst[PoN - 4] := PoN - 1; PoDst[PoN - 1] := PoN - 4; PoDst[PoN - 3] := PoN - 2; PoDst[PoN - 2] := PoN - 3;
    End;
  { bases : 0 en haut a gauche, 1 en bas a droite, 2 en haut a droite, 3 en bas a gauche }
  If Duel Then
  Begin
    BaseX[0] := (RoomT Div 2) * TS + 8; BaseY[0] := (RoomT Div 2) * TS + 8;
  End
  Else
  Begin
    BaseX[0] := RoomT * TS + 8; BaseY[0] := RoomT * TS + 8;
  End;
  BaseX[1] := WorldW - BaseX[0]; BaseY[1] := WorldH - BaseY[0];
  BaseX[2] := WorldW - BaseX[0]; BaseY[2] := BaseY[0];
  BaseX[3] := BaseX[0]; BaseY[3] := WorldH - BaseY[0];
  { le coin exact de la base (croisement des bordures ouvertes) est libre }
  For K := 0 To 3 Do
    For J := -1 To 1 Do
      For I := -1 To 1 Do
        If TileAt(BaseX[K] Div TS + I, BaseY[K] Div TS + J) = T_WALL Then SetTile(BaseX[K] Div TS + I, BaseY[K] Div TS + J, T_EMPTY);
  { zones securisees : la premiere salle de chaque coin }
  For K := 0 To 3 Do
  Begin
    If (K = 0) Or (K = 3) Then SafeX1[K] := TS + 8 Else SafeX1[K] := WorldW - RoomT * TS + 8;
    If (K = 0) Or (K = 2) Then SafeY1[K] := TS + 8 Else SafeY1[K] := WorldH - RoomT * TS + 8;
    SafeX2[K] := SafeX1[K] + (RoomT - 1) * TS - 16; SafeY2[K] := SafeY1[K] + (RoomT - 1) * TS - 16;
  End;
  { zones de domination : centre et deux sur l'autre diagonale }
  ZnN := 3;
  ZnX[0] := CenterX; ZnY[0] := CenterY;
  ZnX[1] := (4 * RoomT + 8) * TS; ZnY[1] := WorldH - ZnX[1];
  ZnX[2] := WorldW - ZnX[1]; ZnY[2] := ZnX[1];
  For K := 1 To 2 Do
    For J := -4 To 4 Do
      For I := -4 To 4 Do SetTile(ZnX[K] Div TS + I, ZnY[K] Div TS + J, T_EMPTY);
  { minicarte : un point pour deux tuiles }
  MiniW := (MW + 1) Div 2;
  For J := 0 To MiniW - 1 Do
    For I := 0 To MiniW - 1 Do
    Begin
      K := 0;
      For Y := 0 To 1 Do
        For X := 0 To 1 Do
        Begin
          Q := TileAt(I * 2 + X, J * 2 + Y);
          If (Q = T_WALL) Or (Q = T_ROCK) Then K := MaxI(K, 2)
          Else If Q = T_DOOR Then K := MaxI(K, 1);
        End;
      MiniMap[J * MiniW + I] := K;
    End;
End;

{ ==================================================================== }
{ Etat de la partie                                                     }
{ ==================================================================== }

Var
  { vaisseaux }
  NShip : LongInt;
  SOn, SCls, SNextCls, STeam, SPilot, SX, SY, SVX, SVY, SA, SE, SEMax : Array[0..MaxShip - 1] Of LongInt;
  SScore, SKills, SDeaths, SAssists, SWins, SFireT, SBombT, SRepT, SItemT, SGun, SGunL, SBombL, SBounce : Array[0..MaxShip - 1] Of LongInt;
  SUpSpd, SUpRot, SUpRch, SUpEne, SAb, SCloak, SStealth, SShieldT, SBurn, SThr, SRespT, SLives : Array[0..MaxShip - 1] Of LongInt;
  SHit1, SHit1T, SHit2, SHit2T, SPortT, SMarkX, SMarkY, SRepels, SInp, SItemReq, SSpawnT, SFlag : Array[0..MaxShip - 1] Of LongInt;
  SAliveT, SLvl, SHurtT, SSlot, SDuelW, SPlayMs : Array[0..MaxShip - 1] Of LongInt;
  SIt : Array[0..MaxShip * NIt - 1] Of LongInt;
  SName : Array[0..MaxShip - 1] Of String[14];
  { projectiles }
  PK, POw, PTm, PX, PY, PVX, PVY, PT, PL, PB, PArm, PTgt : Array[0..MaxShot - 1] Of LongInt;
  { capsules }
  BOn, BK, BX, BY, BT : Array[0..MaxBon - 1] Of LongInt;
  NBon : LongInt;
  { particules et ondes de choc (affichage seulement) }
  QT, QX, QY, QVX, QVY, QC : Array[0..MaxPart - 1] Of LongInt;
  QNext : LongInt;
  RgT, RgX, RgY, RgR, RgV, RgC : Array[0..MaxRing - 1] Of LongInt;
  { boules de feu des explosions : rayon maximal, duree, age }
  BlX, BlY, BlR, BlT, BlA : Array[0..15] Of LongInt;
  { murs temporaires }
  TwN : LongInt;
  TwX, TwY, TwT : Array[0..63] Of LongInt;
  { etoile de la mort }
  DsOn, DsSt, DsT, DsHP, DsBeamA, DsBeamV, DsBy, DsKills, DsStarted : LongInt;
  TrHP, TrT, TrA : Array[0..DsTur - 1] Of LongInt;
  { equipes, drapeaux, vagues, duel }
  GMode, NTeams, Diff, NBots, Scr, Paused, GameOver, Winner, WinTeam, OverT, EndT, MyShip : LongInt;
  TeamPts, TeamKills, FlX, FlY, FlSt, FlCar, FlT : Array[0..3] Of LongInt;
  Wave, WaveT, RoundT, DuelGoal, TeamGoal, CtfGoal, DomGoal, PlayCls, DemoOn : LongInt;
  { journaux }
  KlA, KlB : Array[0..NKill - 1] Of String[60];
  KlCA, KlCB, KlT : Array[0..NKill - 1] Of LongInt;
  ChTx : Array[0..NChat - 1] Of String[80];
  ChC, ChT : Array[0..NChat - 1] Of LongInt;
  Banner : String[80];
  BannerT, BannerC : LongInt;
  PlayerName : String[14];
  { evenements a transmettre (hote en ligne) }
  EvBuf : Array[0..1023] Of Byte;
  EvLen, NetOn, NetHost, NetMe : LongInt;
  SimOnly : LongInt;                             { 1 : pas d'affichage ni de son (essais, invite) }

Function Enemy(I, J : LongInt) : Boolean;
Begin
  If I = J Then Enemy := False
  Else If (I < 0) Or (J < 0) Then Enemy := True
  Else If (STeam[I] < 0) Or (STeam[J] < 0) Then Enemy := True
  Else Enemy := STeam[I] <> STeam[J];
End;

Function Alive(I : LongInt) : Boolean;
Begin
  Alive := (I >= 0) And (I < MaxShip) And (SOn[I] = SO_LIVE);
End;

{ couleur du nom d'un vaisseau (equipe ; chacun pour soi : gris clair, le
  joueur de ce poste en jaune pale) }
Function NameCol(I : LongInt) : LongInt;
Begin
  If (I < 0) Or (I >= MaxShip) Then NameCol := C_LTGRAY
  Else If STeam[I] >= 0 Then NameCol := C_TEAM + STeam[I]
  Else If I = MyShip Then NameCol := C_TEAM + 9
  Else NameCol := C_TEAM + 8;
End;

Function InSafe(X, Y : LongInt) : Boolean;
Var K : LongInt;
Begin
  InSafe := False;
  If SafeOn = 0 Then Exit;
  For K := 0 To 3 Do
    If (X >= SafeX1[K] * UP) And (X <= SafeX2[K] * UP) And (Y >= SafeY1[K] * UP) And (Y <= SafeY2[K] * UP) Then
    Begin
      InSafe := True;
      Exit;
    End;
End;

{ ---- caracteristiques d'un vaisseau (notes du vaisseau + ameliorations) ---- }
Function MaxSpd(I : LongInt) : LongInt;
Begin
  MaxSpd := 620 + 150 * ClsSpd[SCls[I]] + 90 * SUpSpd[I];
End;

Function AccelOf(I : LongInt) : LongInt;
Begin
  AccelOf := 16 + 6 * ClsSpd[SCls[I]] + 4 * SUpSpd[I];
End;

Function RotOf(I : LongInt) : LongInt;
Begin
  RotOf := 52 + 10 * ClsSpd[SCls[I]] + 8 * SUpRot[I];
End;

Function EMaxOf(I : LongInt) : LongInt;
Begin
  EMaxOf := (700 + 100 * ClsRes[SCls[I]] + 100 * SUpEne[I]) * 100;
End;

{ recharge par pas : 50 par seconde (x 100, pas de 30 ms) }
Function RechOf(I : LongInt) : LongInt;
Begin
  RechOf := 150 + 30 * SUpRch[I];
End;

Function GunDmg(I : LongInt) : LongInt;
Begin
  GunDmg := 100 + 25 * (SGunL[I] - 1);
End;

{ ==================================================================== }
{ Effets (particules, ondes, journaux) : aussi rejoues chez l'invite     }
{ ==================================================================== }

Procedure EvPut(B : LongInt);
Begin
  If EvLen < 1000 Then
  Begin
    EvBuf[EvLen] := B And 255;
    Inc(EvLen);
  End;
End;

Procedure EvPutW(V : LongInt);
Begin
  EvPut(V And 255); EvPut((V Shr 8) And 255);
End;

Function Recording : Boolean;
Begin
  Recording := (NetOn <> 0) And (NetHost <> 0);
End;

Procedure Part(X, Y, VX, VY, T, C : LongInt);
Begin
  If SimOnly <> 0 Then Exit;
  QNext := (QNext + 1) Mod MaxPart;
  QX[QNext] := X; QY[QNext] := Y; QVX[QNext] := VX; QVY[QNext] := VY; QT[QNext] := T; QC[QNext] := C;
End;

Procedure Ring(X, Y, V, Max, C : LongInt);
Var K, B : LongInt;
Begin
  If SimOnly <> 0 Then Exit;
  B := 0;
  For K := 0 To MaxRing - 1 Do If RgT[K] < RgT[B] Then B := K;
  RgX[B] := X; RgY[B] := Y; RgR[B] := 2; RgV[B] := V; RgT[B] := Max; RgC[B] := C;
End;

Procedure Ball(X, Y, R, T : LongInt);
Var K, B : LongInt;
Begin
  If SimOnly <> 0 Then Exit;
  B := 0;
  For K := 0 To 15 Do If BlT[K] - BlA[K] < BlT[B] - BlA[B] Then B := K;
  BlX[B] := X; BlY[B] := Y; BlR[B] := R; BlT[B] := T; BlA[B] := 0;
End;

{ explosion : X, Y en points ; Size 0 petite, 1 vaisseau, 2 bombe, 3 etoile }
Procedure FxBoom(X, Y, Size : LongInt);
Var K, N, A, Sp : LongInt;
Begin
  If Recording Then
  Begin
    EvPut(1); EvPutW(X); EvPutW(Y); EvPut(Size);
  End;
  Case Size Of
    0 : N := 6;
    1 : N := 40;
    2 : N := 50;
  Else
    N := 200;
  End;
  For K := 1 To N Do
  Begin
    A := FxRnd(ANG);
    Sp := FxRnd(200 + Size * 220) + 40;
    If Size = 3 Then Sp := Sp * 2;
    Part(X * UP, Y * UP, CosA(A) * Sp Div 1024, SinA(A) * Sp Div 1024, 12 + FxRnd(14 + Size * 8), C_FIRE + FxRnd(4));
  End;
  If Size >= 1 Then
    For K := 1 To N Div 3 Do
    Begin
      A := FxRnd(ANG);
      Sp := FxRnd(120) + 30;
      Part(X * UP, Y * UP, CosA(A) * Sp Div 1024, SinA(A) * Sp Div 1024, 30 + FxRnd(30), C_PLASMA + 2 + FxRnd(4));
    End;
  Case Size Of
    0 : PlaySnd(SN_HIT);
    1 :
      Begin
        Ring(X, Y, 3, 14, C_FIRE + 6);
        Ball(X, Y, 16, 16);
        PlaySnd(SN_BOOM);
      End;
    2 :
      Begin
        Ring(X, Y, 4, 16, C_FIRE + 4); Ring(X, Y, 2, 20, C_PLASMA + 4);
        Ball(X, Y, 26, 18);
        PlaySnd(SN_BIGBOOM);
      End;
  Else
    Begin
      Ring(X, Y, 7, 50, C_FIRE + 3); Ring(X, Y, 5, 60, C_PLASMA + 3); Ring(X, Y, 3, 70, C_WHITE);
      Ball(X, Y, 90, 40);
      For K := 0 To 5 Do Ball(X + CosA(K * 683) * 60 Div 1024, Y + SinA(K * 683) * 60 Div 1024, 40, 30 + K * 2);
      PlaySnd(SN_STARBOOM);
    End;
  End;
End;

Procedure FxSnd(N : LongInt);
Begin
  If Recording Then
  Begin
    EvPut(2); EvPut(N);
  End;
  PlaySnd(N);
End;

Procedure FxRing(X, Y, V, Max, C : LongInt);
Begin
  If Recording Then
  Begin
    EvPut(3); EvPutW(X); EvPutW(Y); EvPut(V); EvPut(Max); EvPut(C);
  End;
  Ring(X, Y, V, Max, C);
End;

Procedure AddKillLine(A, B : String; Ca, Cb : LongInt);
Var K : LongInt;
Begin
  For K := NKill - 1 DownTo 1 Do
  Begin
    KlA[K] := KlA[K - 1]; KlB[K] := KlB[K - 1]; KlCA[K] := KlCA[K - 1]; KlCB[K] := KlCB[K - 1]; KlT[K] := KlT[K - 1];
  End;
  KlA[0] := A; KlB[0] := B; KlCA[0] := Ca; KlCB[0] := Cb; KlT[0] := 200;
End;

{ ligne du journal des destructions : "A a detruit B" }
Procedure FxKill(A, B : String; Ca, Cb : LongInt);
Var K : LongInt;
Begin
  If Recording Then
  Begin
    EvPut(4); EvPut(Ca); EvPut(Cb); EvPut(Length(A));
    For K := 1 To Length(A) Do EvPut(Ord(A[K]));
    EvPut(Length(B));
    For K := 1 To Length(B) Do EvPut(Ord(B[K]));
  End;
  AddKillLine(A, B, Ca, Cb);
End;

Procedure AddChat(S : String; C : LongInt);
Var K : LongInt;
Begin
  For K := NChat - 1 DownTo 1 Do
  Begin
    ChTx[K] := ChTx[K - 1]; ChC[K] := ChC[K - 1]; ChT[K] := ChT[K - 1];
  End;
  ChTx[0] := Copy(S, 1, 80); ChC[0] := C; ChT[0] := 400;
End;

{ bandeau au centre de l'ecran }
Procedure FxBanner(S : String; C, T : LongInt);
Var K : LongInt;
Begin
  If Recording Then
  Begin
    EvPut(5); EvPut(C); EvPut(T Div 4); EvPut(Length(S));
    For K := 1 To Length(S) Do EvPut(Ord(S[K]));
  End;
  Banner := S; BannerC := C; BannerT := T;
End;

{ vibration de la manette pour le vaisseau I (s'il est pilote ici ; en
  ligne, l'invite la recoit par un evenement) }
Procedure FxRumble(I, L, R, T, Big : LongInt);
Begin
  If I = MyShip Then PadRumble(L, R, T, Big)
  Else If Recording And (SPilot[I] = PI_REMOTE) Then
  Begin
    EvPut(6); EvPut(I); EvPut(L); EvPut(R); EvPut(T); EvPut(Big);
  End;
End;

{ ==================================================================== }
{ Capsules                                                              }
{ ==================================================================== }

Function FreeSpot(X, Y : LongInt) : Boolean;
Var I, J : LongInt;
Begin
  FreeSpot := False;
  For J := -1 To 1 Do
    For I := -1 To 1 Do
      If TileAt(X + I, Y + J) <> T_EMPTY Then Exit;
  FreeSpot := True;
End;

{ place libre au hasard (en points), loin des zones securisees ; les salles
  de bonus sont preferees }
Procedure RandomSpot(Var X, Y : LongInt; Bonus : Boolean);
Var K, Tx, Ty, R : LongInt;
Begin
  For K := 0 To 200 Do
  Begin
    Tx := 2 + Rnd(MW - 4); Ty := 2 + Rnd(MH - 4);
    If Bonus And (K < 80) And (Rnd(2) = 0) Then
    Begin
      R := Rnd(NRm * NRm);
      If RoomKind[(R Div NRm) * MaxRooms + R Mod NRm] = 3 Then
      Begin
        Tx := (R Mod NRm) * RoomT + 2 + Rnd(RoomT - 3); Ty := (R Div NRm) * RoomT + 2 + Rnd(RoomT - 3);
      End;
    End;
    If FreeSpot(Tx, Ty) And Not InSafe(Tx * TS * UP, Ty * TS * UP) Then
      If (DsOn = 0) Or ((Tx * TS - CenterX) * (Tx * TS - CenterX) + (Ty * TS - CenterY) * (Ty * TS - CenterY) >
         (DsR + 40) * (DsR + 40)) Then
      Begin
        X := Tx * TS + TS Div 2; Y := Ty * TS + TS Div 2;
        Exit;
      End;
  End;
  X := CenterX; Y := CenterY + 300;
End;

Procedure SpawnBonus(K : LongInt);
Var X, Y, R : LongInt;
Begin
  RandomSpot(X, Y, True);
  BOn[K] := 1; BX[K] := X; BY[K] := Y;
  R := Rnd(100);
  If R < 22 Then BK[K] := CP_GREEN
  Else If R < 44 Then BK[K] := CP_BLUE
  Else If R < 60 Then BK[K] := CP_RED
  Else If R < 74 Then BK[K] := CP_YELLOW
  Else If R < 88 Then BK[K] := CP_VIOLET
  Else BK[K] := CP_WHITE;
  BT[K] := 0;
End;

{ ==================================================================== }
{ Vaisseaux : armement de depart, apparition                            }
{ ==================================================================== }

Procedure Outfit(I : LongInt);
Var C, K : LongInt;
Begin
  C := SCls[I];
  SGun[I] := ClsGun[C]; SGunL[I] := ClsGunL[C]; SBombL[I] := ClsBombL[C]; SBounce[I] := ClsBounce[C];
  SUpSpd[I] := 0; SUpRot[I] := 0; SUpRch[I] := 0; SUpEne[I] := 0;
  SAb[I] := ClsAb[C];
  For K := 0 To NIt - 1 Do SIt[I * NIt + K] := 0;
  SIt[I * NIt + IT_SHIELD] := 1; SIt[I * NIt + IT_REPAIR] := 1;
  SRepels[I] := 2;
  Case C Of
    0 : Begin SIt[I * NIt + IT_MISSILE] := 2; SIt[I * NIt + IT_BURST] := 1; End;
    1 : Begin SIt[I * NIt + IT_TELE] := 1; SIt[I * NIt + IT_PORTAL] := 1; End;
    2 : Begin SIt[I * NIt + IT_SPECTRAL] := 2; SIt[I * NIt + IT_DECOY] := 1; End;
    3 : Begin SIt[I * NIt + IT_SPECTRAL] := 2; SIt[I * NIt + IT_MISSILE] := 1; End;
    4 : Begin SIt[I * NIt + IT_SHIELD] := 3; SIt[I * NIt + IT_REPAIR] := 2; SRepels[I] := 4; SIt[I * NIt + IT_WALL] := 1; End;
    5 : Begin SIt[I * NIt + IT_DECOY] := 3; SIt[I * NIt + IT_TELE] := 2; SIt[I * NIt + IT_PORTAL] := 1; End;
    6 : Begin SIt[I * NIt + IT_MISSILE] := 4; SIt[I * NIt + IT_BURST] := 2; End;
    7 : Begin SIt[I * NIt + IT_WALL] := 3; SIt[I * NIt + IT_REPAIR] := 2; End;
  End;
  SCloak[I] := 0; SStealth[I] := 0; SShieldT[I] := 0;
  SEMax[I] := EMaxOf(I); SE[I] := SEMax[I];
  SMarkX[I] := -1; SMarkY[I] := -1;
End;

{ point d'apparition : base de l'equipe, sinon la place la plus eloignee
  des ennemis parmi quelques essais }
Procedure FindSpawn(I : LongInt; Var X, Y : LongInt);
Var K, J, Tx, Ty, Bx, By, D, Best, M, T : LongInt;
Begin
  If (STeam[I] >= 0) And (GMode <> GM_SURV) Then
  Begin
    T := STeam[I] Mod 4;
    For K := 0 To 40 Do
    Begin
      If DuelMap <> 0 Then
      Begin
        Tx := BaseX[T] Div TS - 4 + Rnd(9); Ty := BaseY[T] Div TS - 4 + Rnd(9);
      End
      Else
      Begin
        Tx := BaseX[T] Div TS - 10 + Rnd(21); Ty := BaseY[T] Div TS - 10 + Rnd(21);
      End;
      If FreeSpot(Tx, Ty) Then
      Begin
        X := Tx * TS + 8; Y := Ty * TS + 8;
        Exit;
      End;
    End;
    X := BaseX[T]; Y := BaseY[T];
    Exit;
  End;
  Best := -1; Bx := CenterX; By := CenterY + 400;
  For K := 0 To 11 Do
  Begin
    RandomSpot(Tx, Ty, False);
    M := $7FFFFFF;
    For J := 0 To MaxShip - 1 Do
      If (J <> I) And Alive(J) And Enemy(I, J) Then
      Begin
        D := AbsI(SX[J] Div UP - Tx) + AbsI(SY[J] Div UP - Ty);
        If D < M Then M := D;
      End;
    If (GMode = GM_SURV) And (STeam[I] = 0) Then M := M - AbsI(Tx - BaseX[0]) Div 4;
    If M > Best Then
    Begin
      Best := M; Bx := Tx; By := Ty;
    End;
  End;
  X := Bx; Y := By;
End;

Procedure Spawn(I : LongInt);
Var X, Y : LongInt;
Begin
  If SNextCls[I] <> SCls[I] Then SCls[I] := SNextCls[I];
  Outfit(I);
  FindSpawn(I, X, Y);
  SX[I] := X * UP; SY[I] := Y * UP; SVX[I] := 0; SVY[I] := 0;
  SA[I] := Rnd(ANG);
  If (STeam[I] >= 0) And (GMode <> GM_SURV) Then SA[I] := AngOf(CenterX - X, CenterY - Y);
  SOn[I] := SO_LIVE; SSpawnT[I] := 60; SRespT[I] := 0; SFireT[I] := 0; SBombT[I] := 0; SRepT[I] := 0; SItemT[I] := 0;
  SHit1[I] := -1; SHit2[I] := -1; SPortT[I] := 0; SInp[I] := 0; SItemReq[I] := -1; SFlag[I] := -1; SBurn[I] := 0;
  SAliveT[I] := 0; SHurtT[I] := 0;
  If SimOnly = 0 Then FxRing(X, Y, 2, 12, C_PLASMA + 3);
End;

{ ==================================================================== }
{ Projectiles                                                           }
{ ==================================================================== }

Function NewShot : LongInt;
Var K : LongInt;
Begin
  NewShot := -1;
  For K := 0 To MaxShot - 1 Do
    If PK[K] = 0 Then
    Begin
      NewShot := K;
      Exit;
    End;
End;

Function AddShot(Kind, Ow, X, Y, VX, VY, T, L : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := NewShot;
  AddShot := K;
  If K < 0 Then Exit;
  PK[K] := Kind; POw[K] := Ow; PX[K] := X; PY[K] := Y; PVX[K] := VX; PVY[K] := VY; PT[K] := T; PL[K] := L;
  PB[K] := 0; PArm[K] := 0; PTgt[K] := -1;
  If (Ow >= 0) And (Ow < MaxShip) Then PTm[K] := STeam[Ow] Else PTm[K] := -9;
End;

Procedure FireGun(I : LongInt; Spread : Boolean);
Var A, K, N, Sp, Ox, Oy, Off, B : LongInt;
Begin
  Sp := 2900 + 200 * SGunL[I];
  If Spread Then
  Begin
    { rafale : 16 balles tout autour }
    For K := 0 To 15 Do
    Begin
      A := SA[I] + K * (ANG Div 16);
      B := AddShot(PK_BULLET, I, SX[I], SY[I], SVX[I] + CosA(A) * Sp Div 1024, SVY[I] + SinA(A) * Sp Div 1024, 34, GunDmg(I));
    End;
    Exit;
  End;
  Case SGun[I] Of
    1 : N := 1;
    2 : N := 2;
  Else
    N := 3;
  End;
  For K := 0 To N - 1 Do
  Begin
    A := SA[I];
    Ox := 0; Oy := 0;
    If SGun[I] = 2 Then
    Begin
      { canon double : deux balles paralleles }
      If K = 0 Then Off := -6 Else Off := 6;
      Ox := -SinA(A) * Off * UP Div 1024; Oy := CosA(A) * Off * UP Div 1024;
    End
    Else If SGun[I] = 3 Then A := A + (K - 1) * 140;
    B := AddShot(PK_BULLET, I, SX[I] + Ox + CosA(A) * 12 * UP Div 1024, SY[I] + Oy + SinA(A) * 12 * UP Div 1024,
                 SVX[I] + CosA(A) * Sp Div 1024, SVY[I] + SinA(A) * Sp Div 1024, 40, GunDmg(I));
  End;
End;

Procedure DropBomb(I, Kind : LongInt);
Var A, Sp, K, T : LongInt;
Begin
  A := SA[I];
  Sp := 1800;
  T := 100;
  If Kind = PK_MINE Then
  Begin
    K := AddShot(PK_MINE, I, SX[I] - CosA(A) * 14 * UP Div 1024, SY[I] - SinA(A) * 14 * UP Div 1024, 0, 0, 3600,
                 SBombL[I]);
    If K >= 0 Then PArm[K] := 30;
    Exit;
  End;
  If Kind = PK_MISSILE Then
  Begin
    Sp := 2600; T := 90;
  End;
  If Kind = PK_SPECTRAL Then T := 80;
  K := AddShot(Kind, I, SX[I] + CosA(A) * 14 * UP Div 1024, SY[I] + SinA(A) * 14 * UP Div 1024,
               SVX[I] + CosA(A) * Sp Div 1024, SVY[I] + SinA(A) * Sp Div 1024, T, SBombL[I]);
  If (K >= 0) And (Kind = PK_BOMB) Then PB[K] := SBounce[I];
End;

Function ActiveMines(I : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxShot - 1 Do If (PK[K] = PK_MINE) And (POw[K] = I) Then Inc(N);
  ActiveMines := N;
End;

{ ==================================================================== }
{ Degats, destructions, pointage                                        }
{ ==================================================================== }

Const
  StarName = 'L'''#144'toile OS2-Zero de la mort';

Procedure EndGame(WT, WS : LongInt); Forward;

Procedure KillShip(I, By : LongInt);
Var H, K, F : LongInt;
Begin
  If Not Alive(I) Then Exit;
  SE[I] := 0; SOn[I] := SO_DEAD; SRespT[I] := 100; Inc(SDeaths[I]);
  SCloak[I] := 0; SStealth[I] := 0; SShieldT[I] := 0; SBurn[I] := 0;
  FxBoom(SX[I] Div UP, SY[I] Div UP, 1);
  FxRumble(I, 255, 255, 22, 1);
  If By = I Then
  Begin
    SScore[I] := SScore[I] - 50;
    FxKill(SName[I], '', NameCol(I), 0);
  End
  Else
  Begin
    SScore[I] := SScore[I] - 25;
    If By = -2 Then FxKill(StarName, SName[I], C_LTGRAY, NameCol(I))
    Else If (By >= 0) And (By < MaxShip) Then
    Begin
      If Enemy(By, I) Then
      Begin
        SScore[By] := SScore[By] + 100;
        Inc(SKills[By]);
        If STeam[By] >= 0 Then Inc(TeamKills[STeam[By] Mod 4]);
      End
      Else SScore[By] := SScore[By] - 100;
      FxKill(SName[By], SName[I], NameCol(By), NameCol(I));
      If By = MyShip Then FxRumble(By, 90, 140, 8, 0);
    End;
  End;
  { aides : les autres tireurs recents }
  For K := 0 To 1 Do
  Begin
    If K = 0 Then H := SHit1[I] Else H := SHit2[I];
    If (H >= 0) And (H < MaxShip) And (H <> By) And (H <> I) Then
      If ((K = 0) And (SHit1T[I] > 0)) Or ((K = 1) And (SHit2T[I] > 0)) Then
        If Enemy(H, I) Then
        Begin
          SScore[H] := SScore[H] + 25;
          Inc(SAssists[H]);
        End;
  End;
  { drapeau lache }
  F := SFlag[I];
  If (F >= 0) And (F < 4) Then
  Begin
    FlSt[F] := 2; FlX[F] := SX[I] Div UP; FlY[F] := SY[I] Div UP; FlT[F] := 600; FlCar[F] := -1;
    SFlag[I] := -1;
  End;
  If SLives[I] > 0 Then
  Begin
    Dec(SLives[I]);
    If SLives[I] = 0 Then
    Begin
      If (GMode = GM_SURV) And (SPilot[I] = PI_BOT) Then SOn[I] := SO_NONE Else SOn[I] := SO_SPEC;
    End;
  End;
  If GMode = GM_DUEL Then
  Begin
    If (By >= 0) And (By <> I) Then Inc(SDuelW[By])
    Else
      For K := 0 To MaxShip - 1 Do If (K <> I) And (SOn[K] <> SO_NONE) Then Inc(SDuelW[K]);
    RoundT := 75;
  End;
End;

Procedure Damage(I, Dmg, By : LongInt);
Begin
  If Not Alive(I) Or (SSpawnT[I] > 0) Or (GameOver <> 0) Then Exit;
  If InSafe(SX[I], SY[I]) Then Exit;
  If SShieldT[I] > 0 Then Dmg := Dmg Div 3;
  If Dmg <= 0 Then Exit;
  SE[I] := SE[I] - Dmg * 100;
  SHurtT[I] := 6;
  If (By >= 0) And (By <> I) Then
  Begin
    If By <> SHit1[I] Then
    Begin
      SHit2[I] := SHit1[I]; SHit2T[I] := SHit1T[I];
    End;
    SHit1[I] := By; SHit1T[I] := 150;
  End;
  FxRumble(I, 150, 110, 6, 0);
  If SE[I] <= 0 Then KillShip(I, By);
End;

{ ==================================================================== }
{ L'Etoile OS2-Zero de la mort                                          }
{ ==================================================================== }

Function DsSolid : Boolean;
Begin
  DsSolid := (DsOn <> 0) And (DsSt <> DS_DEAD);
End;

Procedure DishPos(Var X, Y : LongInt);
Begin
  X := CenterX + CosA(DsDishA) * DsDishD Div 1024; Y := CenterY + SinA(DsDishA) * DsDishD Div 1024;
End;

Procedure TurPos(K : LongInt; Var X, Y : LongInt);
Var A : LongInt;
Begin
  A := K * (ANG Div DsTur) + 341;
  X := CenterX + CosA(A) * (DsR - 6) Div 1024; Y := CenterY + SinA(A) * (DsR - 6) Div 1024;
End;

Procedure DsReset;
Var K : LongInt;
Begin
  DsSt := DS_IDLE; DsT := 900; DsHP := 2500; DsBeamA := DsDishA; DsBeamV := 0; DsBy := -1;
  For K := 0 To DsTur - 1 Do
  Begin
    TrHP[K] := 400; TrT[K] := 30 + K * 7; TrA[K] := K * (ANG Div DsTur) + 341;
  End;
End;

Procedure DsDestroy(By : LongInt);
Var J, D, Dx, Dy : LongInt;
Begin
  DsSt := DS_DEAD; DsT := 1800; DsBy := By; Inc(DsKills);
  FxBoom(CenterX, CenterY, 3);
  FxBanner(StarName + ' est d'#130'truite !', C_YELLOW, 150);
  For J := 0 To MaxShip - 1 Do
    If Alive(J) Then
    Begin
      Dx := SX[J] Div UP - CenterX; Dy := SY[J] Div UP - CenterY;
      D := ISqrt(Dx * Dx + Dy * Dy);
      If D < 260 Then Damage(J, 400 * (260 - D) Div 260, -2);
    End;
  If (By >= 0) And (By < MaxShip) Then
  Begin
    SScore[By] := SScore[By] + 500;
    If STeam[By] >= 0 Then TeamKills[STeam[By] Mod 4] := TeamKills[STeam[By] Mod 4] + 3;
    FxKill(SName[By], StarName, NameCol(By), C_LTGRAY);
    FxRumble(By, 255, 255, 30, 1);
  End;
End;

Procedure DsHit(Dmg, By : LongInt);
Var X, Y : LongInt;
Begin
  If (DsOn = 0) Or (DsSt = DS_DEAD) Or (DsSt = DS_BUILD) Then Exit;
  DsHP := DsHP - Dmg;
  DishPos(X, Y);
  If SimOnly = 0 Then Part(X * UP, Y * UP, 0, 0, 8, C_PLASMA + 1);
  If DsHP <= 0 Then DsDestroy(By);
End;

Procedure TurHit(K, Dmg, By : LongInt);
Var X, Y : LongInt;
Begin
  If TrHP[K] <= 0 Then Exit;
  TrHP[K] := TrHP[K] - Dmg;
  If TrHP[K] <= 0 Then
  Begin
    TurPos(K, X, Y);
    FxBoom(X, Y, 1);
    If (By >= 0) And (By < MaxShip) Then SScore[By] := SScore[By] + 50;
  End;
End;

{ un projectile au point (X, Y) touche-t-il l'etoile ? 0 non, 1 coque,
  2 parabole, 10 + K tourelle K }
Function DsTouch(X, Y : LongInt) : LongInt;
Var Dx, Dy, K, Tx, Ty : LongInt;
Begin
  DsTouch := 0;
  If Not DsSolid Then Exit;
  Dx := X - CenterX; Dy := Y - CenterY;
  If Dx * Dx + Dy * Dy > (DsR + 4) * (DsR + 4) Then Exit;
  For K := 0 To DsTur - 1 Do
    If TrHP[K] > 0 Then
    Begin
      TurPos(K, Tx, Ty);
      If (X - Tx) * (X - Tx) + (Y - Ty) * (Y - Ty) < 81 Then
      Begin
        DsTouch := 10 + K;
        Exit;
      End;
    End;
  If Dx * Dx + Dy * Dy > DsR * DsR Then Exit;
  DishPos(Tx, Ty);
  If (X - Tx) * (X - Tx) + (Y - Ty) * (Y - Ty) < DsDishR * DsDishR Then DsTouch := 2 Else DsTouch := 1;
End;

Procedure DsStep;
Var K, J, Best, Bd, D, Dx, Dy, X, Y, Al, Pe, A : LongInt;
Begin
  If DsOn = 0 Then Exit;
  Case DsSt Of
    DS_DEAD :
      Begin
        Dec(DsT);
        If (DsT Mod 9 = 0) And (DsT > 1500) Then FxBoom(CenterX - 70 + Rnd(140), CenterY - 70 + Rnd(140), 0);
        If DsT <= 0 Then
        Begin
          DsSt := DS_BUILD; DsT := 300;
        End;
        Exit;
      End;
    DS_BUILD :
      Begin
        Dec(DsT);
        If DsT <= 0 Then
        Begin
          DsReset;
          FxBanner(StarName + ' est reconstruite.', C_LTGRAY, 90);
        End;
        Exit;
      End;
  End;
  { tourelles : tirent sur le vaisseau le plus proche (tous camps) }
  For K := 0 To DsTur - 1 Do
    If TrHP[K] > 0 Then
    Begin
      If TrT[K] > 0 Then Dec(TrT[K]);
      If TrT[K] = 0 Then
      Begin
        TurPos(K, X, Y);
        Best := -1; Bd := 380 * 380;
        For J := 0 To MaxShip - 1 Do
          If Alive(J) And (SSpawnT[J] = 0) And (SCloak[J] = 0) Then
          Begin
            Dx := SX[J] Div UP - X; Dy := SY[J] Div UP - Y;
            D := Dx * Dx + Dy * Dy;
            If (D < Bd) And (Dx * (X - CenterX) + Dy * (Y - CenterY) > 0) Then
            Begin
              Bd := D; Best := J;
            End;
          End;
        If Best >= 0 Then
        Begin
          TrA[K] := AngOf(SX[Best] Div UP + SVX[Best] * 12 Div UP - X, SY[Best] Div UP + SVY[Best] * 12 Div UP - Y);
          J := AddShot(PK_TURRET, -2, X * UP + CosA(TrA[K]) * 8 * UP Div 1024, Y * UP + SinA(TrA[K]) * 8 * UP Div 1024,
                       CosA(TrA[K]) * 2300 Div 1024, SinA(TrA[K]) * 2300 Div 1024, 50, 50 + 10 * Diff);
          TrT[K] := 56 - Diff * 6 + Rnd(16);
        End
        Else TrT[K] := 15;
      End;
    End;
  Case DsSt Of
    DS_IDLE :
      Begin
        Dec(DsT);
        If DsT <= 0 Then
        Begin
          DsSt := DS_CHARGE; DsT := 133;
          FxSnd(SN_ALARM);
          FxBanner(StarName + ' charge son rayon !', C_RED, 133);
          { vise le vaisseau le plus proche dans le secteur de la parabole }
          DishPos(X, Y);
          A := DsDishA - 400 + Rnd(800);
          Bd := DsBeamLen * DsBeamLen;
          For J := 0 To MaxShip - 1 Do
            If Alive(J) Then
            Begin
              Dx := SX[J] Div UP - X; Dy := SY[J] Div UP - Y;
              D := Dx * Dx + Dy * Dy;
              If (D < Bd) And (AbsI(ADiff(AngOf(Dx, Dy), DsDishA)) < 800) Then
              Begin
                Bd := D; A := AngOf(Dx, Dy);
              End;
            End;
          If Rnd(2) = 0 Then
          Begin
            DsBeamA := A - 420; DsBeamV := 9;
          End
          Else
          Begin
            DsBeamA := A + 420; DsBeamV := -9;
          End;
        End;
      End;
    DS_CHARGE :
      Begin
        Dec(DsT);
        If DsT <= 0 Then
        Begin
          DsSt := DS_FIRE; DsT := 100;
          FxSnd(SN_BEAM);
        End;
      End;
    DS_FIRE :
      Begin
        DsBeamA := (DsBeamA + DsBeamV) And (ANG - 1);
        DishPos(X, Y);
        For J := 0 To MaxShip - 1 Do
          If Alive(J) Then
          Begin
            Dx := SX[J] Div UP - X; Dy := SY[J] Div UP - Y;
            Al := (Dx * CosA(DsBeamA) + Dy * SinA(DsBeamA)) Div 1024;
            Pe := AbsI(-Dx * SinA(DsBeamA) + Dy * CosA(DsBeamA)) Div 1024;
            If (Al > 0) And (Al < DsBeamLen) And (Pe < 16) Then
            Begin
              SShieldT[J] := 0; SSpawnT[J] := 0;
              Damage(J, 5000, -2);
              If Alive(J) Then KillShip(J, -2);
            End;
          End;
        { le rayon detruit aussi les mines et les capsules sur son passage }
        For K := 0 To MaxShot - 1 Do
          If PK[K] = PK_MINE Then
          Begin
            Dx := PX[K] Div UP - X; Dy := PY[K] Div UP - Y;
            Al := (Dx * CosA(DsBeamA) + Dy * SinA(DsBeamA)) Div 1024;
            Pe := AbsI(-Dx * SinA(DsBeamA) + Dy * CosA(DsBeamA)) Div 1024;
            If (Al > 0) And (Al < DsBeamLen) And (Pe < 14) Then
            Begin
              FxBoom(PX[K] Div UP, PY[K] Div UP, 0);
              PK[K] := 0;
            End;
          End;
        Dec(DsT);
        If DsT <= 0 Then
        Begin
          DsSt := DS_IDLE; DsT := 1500 + Rnd(900);
        End;
      End;
  End;
End;

{ ==================================================================== }
{ Explosions de zone                                                    }
{ ==================================================================== }

Procedure Explosion(X, Y, R, MaxDmg, Owner : LongInt);
Var J, D, Dx, Dy, K, Tx, Ty, Dmg : LongInt;
Begin
  If R > 60 Then FxBoom(X, Y, 2) Else FxBoom(X, Y, 1);
  For J := 0 To MaxShip - 1 Do
    If Alive(J) Then
    Begin
      Dx := SX[J] Div UP - X; Dy := SY[J] Div UP - Y;
      If (AbsI(Dx) < R) And (AbsI(Dy) < R) Then
      Begin
        D := ISqrt(Dx * Dx + Dy * Dy);
        If D < R Then
        Begin
          Dmg := MaxDmg * (R - D) Div R;
          If J = Owner Then Dmg := Dmg Div 2;
          Damage(J, Dmg, Owner);
        End;
      End;
    End;
  If DsSolid And (DsSt <> DS_BUILD) Then
  Begin
    DishPos(Tx, Ty);
    Dx := X - Tx; Dy := Y - Ty;
    If Dx * Dx + Dy * Dy < (R + DsDishR) * (R + DsDishR) Then DsHit(MaxDmg, Owner);
    For K := 0 To DsTur - 1 Do
    Begin
      TurPos(K, Tx, Ty);
      If (X - Tx) * (X - Tx) + (Y - Ty) * (Y - Ty) < R * R Then TurHit(K, MaxDmg, Owner);
    End;
  End;
End;

Procedure BombBoom(K : LongInt);
Var R, Dmg : LongInt;
Begin
  R := 34 + 14 * PL[K];
  Dmg := 250 + 50 * PL[K];
  If PK[K] = PK_MISSILE Then
  Begin
    R := 30; Dmg := 260;
  End;
  If PK[K] = PK_MINE Then
  Begin
    R := 44 + 10 * PL[K]; Dmg := 300 + 40 * PL[K];
  End;
  Explosion(PX[K] Div UP, PY[K] Div UP, R, MinI(Dmg, 400), POw[K]);
  PK[K] := 0;
End;

{ ==================================================================== }
{ Objets speciaux                                                       }
{ ==================================================================== }

Var
  ItemMsg : String[60];
  ItemMsgT : LongInt;

Procedure Note(I : LongInt; S : String);
Var K : LongInt;
Begin
  If I = MyShip Then
  Begin
    ItemMsg := S; ItemMsgT := 70;
  End
  Else If Recording And (SPilot[I] = PI_REMOTE) Then
  Begin
    EvPut(7); EvPut(I); EvPut(Length(S));
    For K := 1 To Length(S) Do EvPut(Ord(S[K]));
  End;
End;

Function TeleBlocked(I : LongInt) : Boolean;
Var J, Dx, Dy : LongInt;
Begin
  TeleBlocked := False;
  For J := 0 To MaxShip - 1 Do
    If Alive(J) And Enemy(I, J) And ((SAb[J] And AB_ANTITP) <> 0) Then
    Begin
      Dx := (SX[J] - SX[I]) Div UP; Dy := (SY[J] - SY[I]) Div UP;
      If Dx * Dx + Dy * Dy < 400 * 400 Then
      Begin
        TeleBlocked := True;
        Exit;
      End;
    End;
End;

Procedure TeleTo(I, X, Y : LongInt);
Begin
  FxRing(SX[I] Div UP, SY[I] Div UP, 3, 12, C_PORT1);
  SX[I] := X * UP; SY[I] := Y * UP;
  FxRing(X, Y, 3, 14, C_PORT2);
  FxSnd(SN_TELE);
End;

Procedure Repel(I : LongInt);
Var J, K, Dx, Dy, D : LongInt;
Begin
  If (SRepels[I] <= 0) Or (SRepT[I] > 0) Then Exit;
  Dec(SRepels[I]); SRepT[I] := 20;
  FxRing(SX[I] Div UP, SY[I] Div UP, 8, 18, C_PLASMA + 4);
  FxSnd(SN_REPEL);
  For J := 0 To MaxShip - 1 Do
    If Alive(J) And (J <> I) Then
    Begin
      Dx := (SX[J] - SX[I]) Div UP; Dy := (SY[J] - SY[I]) Div UP;
      D := ISqrt(Dx * Dx + Dy * Dy);
      If (D < 150) And (D > 0) Then
      Begin
        SVX[J] := SVX[J] + Dx * 1800 Div D; SVY[J] := SVY[J] + Dy * 1800 Div D;
      End;
    End;
  For K := 0 To MaxShot - 1 Do
    If (PK[K] <> 0) And (POw[K] <> I) And (PK[K] <> PK_DECOY) Then
    Begin
      Dx := (PX[K] - SX[I]) Div UP; Dy := (PY[K] - SY[I]) Div UP;
      If Dx * Dx + Dy * Dy < 150 * 150 Then
      Begin
        If PK[K] = PK_MINE Then
        Begin
          D := ISqrt(Dx * Dx + Dy * Dy) + 1;
          PVX[K] := Dx * 1500 Div D; PVY[K] := Dy * 1500 Div D; PK[K] := PK_BOMB; PT[K] := 40;
        End
        Else
        Begin
          PVX[K] := -PVX[K]; PVY[K] := -PVY[K];
        End;
        POw[K] := I; PTm[K] := STeam[I];
      End;
    End;
End;

Procedure PlaceWall(I : LongInt);
Var K, Cx, Cy, Px, Py, Tx, Ty, N : LongInt;
Begin
  Cx := SX[I] Div UP - CosA(SA[I]) * 44 Div 1024; Cy := SY[I] Div UP - SinA(SA[I]) * 44 Div 1024;
  If AbsI(CosA(SA[I])) > AbsI(SinA(SA[I])) Then
  Begin
    Px := 0; Py := 1;
  End
  Else
  Begin
    Px := 1; Py := 0;
  End;
  N := 0;
  For K := -2 To 2 Do
  Begin
    Tx := Cx Div TS + K * Px; Ty := Cy Div TS + K * Py;
    If (TileAt(Tx, Ty) = T_EMPTY) And (TwN < 64) Then
    Begin
      SetTile(Tx, Ty, T_TWALL);
      TwX[TwN] := Tx; TwY[TwN] := Ty; TwT[TwN] := 300;
      Inc(TwN); Inc(N);
    End;
  End;
  If N > 0 Then FxSnd(SN_ITEM);
End;

Procedure UseItem(I, It : LongInt);
Var Q, X, Y, K : LongInt;
Begin
  If (It < 0) Or (It >= NIt) Or (SItemT[I] > 0) Then Exit;
  Q := I * NIt + It;
  SItemT[I] := 8;
  Case It Of
    IT_CLOAK :
      Begin
        If ((SAb[I] And AB_CLOAK) = 0) Then
        Begin
          Note(I, 'Pas de camouflage sur ce vaisseau.');
          Exit;
        End;
        SCloak[I] := 1 - SCloak[I];
        If SCloak[I] <> 0 Then Note(I, 'Camouflage : invisible.') Else Note(I, 'Camouflage coup'#130'.');
        FxSnd(SN_ITEM);
        Exit;
      End;
    IT_STEALTH :
      Begin
        If ((SAb[I] And AB_STEALTH) = 0) Then
        Begin
          Note(I, 'Pas de furtivit'#130' sur ce vaisseau.');
          Exit;
        End;
        SStealth[I] := 1 - SStealth[I];
        If SStealth[I] <> 0 Then Note(I, 'Furtivit'#130' : absent des radars.') Else Note(I, 'Furtivit'#130' coup'#130'e.');
        FxSnd(SN_ITEM);
        Exit;
      End;
    IT_PORTAL :
      If SMarkX[I] < 0 Then
      Begin
        SMarkX[I] := SX[I] Div UP; SMarkY[I] := SY[I] Div UP;
        Note(I, 'Portail : position m'#130'moris'#130'e.');
        FxSnd(SN_ITEM);
        Exit;
      End;
  End;
  If SIt[Q] <= 0 Then
  Begin
    Note(I, ItName[It] + ' : il n''en reste plus.');
    If I = MyShip Then PlaySnd(SN_DENY);
    Exit;
  End;
  Case It Of
    IT_SHIELD :
      Begin
        SShieldT[I] := 240;
        FxSnd(SN_SHIELD);
      End;
    IT_DECOY :
      Begin
        K := AddShot(PK_DECOY, I, SX[I], SY[I], SVX[I] + CosA(SA[I]) * 600 Div 1024, SVY[I] + SinA(SA[I]) * 600 Div 1024,
                     200, SCls[I]);
        If K >= 0 Then PB[K] := SA[I];
        FxSnd(SN_ITEM);
      End;
    IT_TELE :
      Begin
        If TeleBlocked(I) Then
        Begin
          Note(I, 'T'#130'l'#130'portation bloqu'#130'e (anti-t'#130'l'#130'portation).');
          Exit;
        End;
        RandomSpot(X, Y, False);
        TeleTo(I, X, Y);
      End;
    IT_PORTAL :
      Begin
        If TeleBlocked(I) Then
        Begin
          Note(I, 'Retour bloqu'#130' (anti-t'#130'l'#130'portation).');
          Exit;
        End;
        TeleTo(I, SMarkX[I], SMarkY[I]);
        SVX[I] := 0; SVY[I] := 0;
        SMarkX[I] := -1;
      End;
    IT_WALL : PlaceWall(I);
    IT_REPAIR :
      Begin
        SE[I] := MinI(SEMax[I], SE[I] + 60000);
        FxSnd(SN_SHIELD);
      End;
    IT_BURST :
      Begin
        FireGun(I, True);
        FxSnd(SN_LASER);
      End;
    IT_MISSILE :
      Begin
        DropBomb(I, PK_MISSILE);
        FxSnd(SN_MISSILE);
      End;
    IT_SPECTRAL :
      Begin
        DropBomb(I, PK_SPECTRAL);
        FxSnd(SN_BOMB);
      End;
  End;
  Dec(SIt[Q]);
  Note(I, ItName[It] + ' (reste ' + IStr(SIt[Q]) + ').');
End;

{ ==================================================================== }
{ Capsules ramassees                                                    }
{ ==================================================================== }

Procedure TakeCapsule(I, K : LongInt);
Var R, It : LongInt;
Begin
  SScore[I] := SScore[I] + 10;
  R := BK[K];
  If R = CP_GREEN Then R := 10 + Rnd(6);
  Case R Of
    CP_BLUE :
      Begin
        SE[I] := SEMax[I];
        Note(I, 'Capsule bleue : '#130'nergie recharg'#130'e.');
      End;
    CP_RED, 14, 15 :
      Begin
        If (SGunL[I] < 3) And (R <> 15) Then
        Begin
          Inc(SGunL[I]);
          Note(I, 'Capsule rouge : canon niveau ' + IStr(SGunL[I]) + '.');
        End
        Else If SBombL[I] < 3 Then
        Begin
          Inc(SBombL[I]);
          Note(I, 'Capsule rouge : bombes niveau ' + IStr(SBombL[I]) + '.');
        End
        Else If SGun[I] < 3 Then
        Begin
          Inc(SGun[I]);
          If SGun[I] = 2 Then Note(I, 'Capsule rouge : canon double.') Else Note(I, 'Capsule rouge : canon multiple.');
        End
        Else
        Begin
          SBounce[I] := MinI(SBounce[I] + 1, 3);
          Note(I, 'Capsule rouge : bombes rebondissantes.');
        End;
      End;
    CP_YELLOW, 10 :
      Begin
        SUpSpd[I] := MinI(SUpSpd[I] + 1, 3);
        If R = CP_YELLOW Then SUpRot[I] := MinI(SUpRot[I] + 1, 3);
        Note(I, 'Capsule jaune : vitesse +' + IStr(SUpSpd[I]) + '.');
      End;
    11 :
      Begin
        SUpRot[I] := MinI(SUpRot[I] + 1, 3);
        Note(I, 'Capsule verte : rotation +' + IStr(SUpRot[I]) + '.');
      End;
    12 :
      Begin
        SUpRch[I] := MinI(SUpRch[I] + 1, 3);
        Note(I, 'Capsule verte : recharge +' + IStr(SUpRch[I]) + '.');
      End;
    13 :
      Begin
        SUpEne[I] := MinI(SUpEne[I] + 1, 3);
        SEMax[I] := EMaxOf(I);
        SE[I] := MinI(SE[I] + 10000, SEMax[I]);
        Note(I, 'Capsule verte : '#130'nergie maximale ' + IStr(SEMax[I] Div 100) + '.');
      End;
    CP_VIOLET :
      Begin
        It := Rnd(NIt + 2);
        If It = IT_CLOAK Then
        Begin
          If (SAb[I] And AB_CLOAK) = 0 Then
          Begin
            SAb[I] := SAb[I] Or AB_CLOAK;
            Note(I, 'Capsule violette : camouflage (touche 2).');
          End
          Else It := IT_SHIELD;
        End;
        If It = IT_STEALTH Then
        Begin
          If (SAb[I] And AB_STEALTH) = 0 Then
          Begin
            SAb[I] := SAb[I] Or AB_STEALTH;
            Note(I, 'Capsule violette : furtivit'#130' (touche 3).');
          End
          Else It := IT_DECOY;
        End;
        If It = NIt Then
        Begin
          SAb[I] := SAb[I] Or AB_RADAR;
          Note(I, 'Capsule violette : radar avanc'#130'.');
        End
        Else If It = NIt + 1 Then
        Begin
          SAb[I] := SAb[I] Or AB_ANTITP;
          Note(I, 'Capsule violette : anti-t'#130'l'#130'portation.');
        End
        Else If (It <> IT_CLOAK) And (It <> IT_STEALTH) Then
        Begin
          Inc(SIt[I * NIt + It]);
          Note(I, 'Capsule violette : ' + ItName[It] + ' (touche ' + ItKey[It] + ').');
        End;
      End;
    CP_WHITE :
      Begin
        SShieldT[I] := MaxI(SShieldT[I], 180);
        Note(I, 'Capsule blanche : bouclier temporaire.');
      End;
  End;
  BOn[K] := 0; BT[K] := 500 + Rnd(500);
  If I = MyShip Then PlaySnd(SN_PICK) Else If Recording And (SPilot[I] = PI_REMOTE) Then FxSnd(SN_PICK);
  If SimOnly = 0 Then FxRing(BX[K], BY[K], 2, 8, C_CAPS + BK[K] * 2);
End;

{ ==================================================================== }
{ Simulation : un pas de 30 ms                                          }
{ ==================================================================== }

Var
  ViewX, ViewY : LongInt;                        { centre de la vue (points) : sons proches }

{ son d'un evenement situe en (X, Y) : entendu s'il est pres de la vue }
Procedure FxSndAt(N, X, Y : LongInt);
Begin
  If Recording Then
  Begin
    EvPut(8); EvPut(N); EvPutW(X); EvPutW(Y);
  End;
  If (AbsI(X - ViewX) < 420) And (AbsI(Y - ViewY) < 320) Then PlaySnd(N);
End;

{ le cercle du vaisseau (rayon 10 points) touche-t-il un mur ? }
Function HitWall(X, Y : LongInt) : Boolean;
Begin
  HitWall := SolidP(X - 10, Y) Or SolidP(X + 10, Y) Or SolidP(X, Y - 10) Or SolidP(X, Y + 10) Or
             SolidP(X - 7, Y - 7) Or SolidP(X + 7, Y - 7) Or SolidP(X - 7, Y + 7) Or SolidP(X + 7, Y + 7);
End;

{ vaisseau coince (porte qui se ferme, mur temporaire) : on le sort }
Procedure Unstick(I : LongInt);
Var R, A, X, Y : LongInt;
Begin
  For R := 1 To 6 Do
    For A := 0 To 7 Do
    Begin
      X := SX[I] Div UP + CosA(A * 512) * R * 6 Div 1024; Y := SY[I] Div UP + SinA(A * 512) * R * 6 Div 1024;
      If Not HitWall(X, Y) Then
      Begin
        SX[I] := X * UP; SY[I] := Y * UP;
        Exit;
      End;
    End;
End;

Procedure ShipMove(I : LongInt);
Var Nx, Ny, Dx, Dy, D, Vn, K, Q, Sp : LongInt;
Begin
  If HitWall(SX[I] Div UP, SY[I] Div UP) Then Unstick(I);
  Nx := SX[I] + SVX[I];
  If HitWall(Nx Div UP, SY[I] Div UP) Then
  Begin
    { rebond amorti : la vitesse est reflechie selon le mur }
    If AbsI(SVX[I]) > 900 Then FxSndAt(SN_HIT, SX[I] Div UP, SY[I] Div UP);
    SVX[I] := -SVX[I] * 55 Div 100;
  End
  Else SX[I] := Nx;
  Ny := SY[I] + SVY[I];
  If HitWall(SX[I] Div UP, Ny Div UP) Then
  Begin
    If AbsI(SVY[I]) > 900 Then FxSndAt(SN_HIT, SX[I] Div UP, SY[I] Div UP);
    SVY[I] := -SVY[I] * 55 Div 100;
  End
  Else SY[I] := Ny;
  SX[I] := Clamp(SX[I], 12 * UP, (WorldW - 12) * UP); SY[I] := Clamp(SY[I], 12 * UP, (WorldH - 12) * UP);
  { la sphere de l'etoile }
  If DsSolid Then
  Begin
    Dx := SX[I] Div UP - CenterX; Dy := SY[I] Div UP - CenterY;
    D := Dx * Dx + Dy * Dy;
    If D < (DsR + ShipR) * (DsR + ShipR) Then
    Begin
      D := ISqrt(D);
      If D = 0 Then
      Begin
        D := 1; Dx := 1;
      End;
      SX[I] := (CenterX + Dx * (DsR + ShipR + 1) Div D) * UP; SY[I] := (CenterY + Dy * (DsR + ShipR + 1) Div D) * UP;
      Vn := (SVX[I] * Dx + SVY[I] * Dy) Div D;
      If Vn < 0 Then
      Begin
        SVX[I] := SVX[I] - Dx * Vn * 16 Div (10 * D); SVY[I] := SVY[I] - Dy * Vn * 16 Div (10 * D);
      End;
    End;
  End;
  { portails }
  If SPortT[I] > 0 Then Dec(SPortT[I])
  Else
    For K := 0 To PoN - 1 Do
      If (AbsI(SX[I] Div UP - PoX[K]) < 10) And (AbsI(SY[I] Div UP - PoY[K]) < 10) Then
      Begin
        Q := PoDst[K];
        Sp := ISqrt(SVX[I] * SVX[I] + SVY[I] * SVY[I]);
        If Sp < 200 Then
        Begin
          Dx := CosA(SA[I]); Dy := SinA(SA[I]);
        End
        Else
        Begin
          Dx := SVX[I] * 1024 Div Sp; Dy := SVY[I] * 1024 Div Sp;
        End;
        FxRing(SX[I] Div UP, SY[I] Div UP, 3, 10, C_PORT1);
        SX[I] := (PoX[Q] + Dx * 26 Div 1024) * UP; SY[I] := (PoY[Q] + Dy * 26 Div 1024) * UP;
        If HitWall(SX[I] Div UP, SY[I] Div UP) Then Unstick(I);
        SPortT[I] := 45;
        FxRing(PoX[Q], PoY[Q], 3, 12, C_PORT2);
        FxSndAt(SN_TELE, PoX[Q], PoY[Q]);
        Break;
      End;
End;

Procedure ShipStep(I : LongInt);
Var In_, Rot, Acc, Mx, Sp, Ns, Cost, Safe : LongInt;
Begin
  If SOn[I] = SO_DEAD Then
  Begin
    If GMode = GM_DUEL Then Exit;
    If SRespT[I] > 0 Then Dec(SRespT[I]);
    If (SRespT[I] = 0) And (GameOver = 0) Then Spawn(I);
    Exit;
  End;
  If SOn[I] <> SO_LIVE Then Exit;
  Inc(SAliveT[I]);
  In_ := SInp[I];
  If GameOver <> 0 Then In_ := 0;
  { rotation, poussee, postcombustion }
  Rot := RotOf(I);
  If (In_ And IN_LEFT) <> 0 Then SA[I] := (SA[I] - Rot) And (ANG - 1);
  If (In_ And IN_RIGHT) <> 0 Then SA[I] := (SA[I] + Rot) And (ANG - 1);
  SBurn[I] := 0;
  If ((In_ And IN_BURN) <> 0) And (SE[I] > 300 + 2000) Then
  Begin
    SBurn[I] := 1;
    SE[I] := SE[I] - 300;
  End;
  Acc := AccelOf(I); Mx := MaxSpd(I);
  If SBurn[I] <> 0 Then
  Begin
    Acc := Acc * 2; Mx := Mx * 3 Div 2;
  End;
  SThr[I] := 0;
  If ((In_ And IN_THRUST) <> 0) Or (SBurn[I] <> 0) Then
  Begin
    SVX[I] := SVX[I] + CosA(SA[I]) * Acc Div 1024; SVY[I] := SVY[I] + SinA(SA[I]) * Acc Div 1024;
    SThr[I] := 1 + SBurn[I];
  End
  Else If (In_ And IN_BACK) <> 0 Then
  Begin
    SVX[I] := SVX[I] - CosA(SA[I]) * Acc * 2 Div 3072; SVY[I] := SVY[I] - SinA(SA[I]) * Acc * 2 Div 3072;
    SThr[I] := 3;
  End;
  { aucune friction : la vitesse n'est ramenee qu'a la vitesse maximale }
  Sp := ISqrt(SVX[I] * SVX[I] + SVY[I] * SVY[I]);
  If Sp > Mx Then
  Begin
    Ns := MaxI(Mx, Sp - Acc);
    SVX[I] := SVX[I] * Ns Div Sp; SVY[I] := SVY[I] * Ns Div Sp;
  End;
  ShipMove(I);
  { minuteries }
  If SFireT[I] > 0 Then Dec(SFireT[I]);
  If SBombT[I] > 0 Then Dec(SBombT[I]);
  If SRepT[I] > 0 Then Dec(SRepT[I]);
  If SItemT[I] > 0 Then Dec(SItemT[I]);
  If SShieldT[I] > 0 Then Dec(SShieldT[I]);
  If SSpawnT[I] > 0 Then Dec(SSpawnT[I]);
  If SHit1T[I] > 0 Then Dec(SHit1T[I]);
  If SHit2T[I] > 0 Then Dec(SHit2T[I]);
  If SHurtT[I] > 0 Then Dec(SHurtT[I]);
  { energie : recharge, camouflage et furtivite }
  SE[I] := SE[I] + RechOf(I);
  If SCloak[I] <> 0 Then SE[I] := SE[I] - 90;
  If SStealth[I] <> 0 Then SE[I] := SE[I] - 40;
  If (SE[I] < 3000) And ((SCloak[I] <> 0) Or (SStealth[I] <> 0)) Then
  Begin
    SCloak[I] := 0; SStealth[I] := 0;
    Note(I, Chr(144) + 'nergie trop basse : camouflage coup'#130'.');
  End;
  If SE[I] > SEMax[I] Then SE[I] := SEMax[I];
  { armes : interdites en zone securisee ; l'energie doit suffire }
  Safe := Ord(InSafe(SX[I], SY[I]));
  If ((In_ And IN_FIRE) <> 0) And (SFireT[I] = 0) And (Safe = 0) Then
  Begin
    Case SGun[I] Of
      1 : Cost := 2500;
      2 : Cost := 3500;
    Else
      Cost := 5000;
    End;
    If SE[I] > Cost + 500 Then
    Begin
      SE[I] := SE[I] - Cost;
      FireGun(I, False);
      SFireT[I] := 3 + SGun[I] * 2 - ClsSpd[SCls[I]] Div 4;
      SSpawnT[I] := 0;
      FxSndAt(SN_LASER, SX[I] Div UP, SY[I] Div UP);
    End;
  End;
  If ((In_ And IN_BOMB) <> 0) And (SBombT[I] = 0) And (Safe = 0) And (SE[I] > 15000 + 500) Then
  Begin
    SE[I] := SE[I] - 15000;
    DropBomb(I, PK_BOMB);
    SBombT[I] := 22; SSpawnT[I] := 0;
    FxSndAt(SN_BOMB, SX[I] Div UP, SY[I] Div UP);
  End;
  If ((In_ And IN_MINE) <> 0) And (SBombT[I] = 0) And (Safe = 0) Then
  Begin
    If ActiveMines(I) >= ClsMines[SCls[I]] Then Note(I, 'Trop de mines pos'#130'es (' + IStr(ClsMines[SCls[I]]) + ' au plus).')
    Else If SE[I] > 20000 + 500 Then
    Begin
      SE[I] := SE[I] - 20000;
      DropBomb(I, PK_MINE);
      SBombT[I] := 22; SSpawnT[I] := 0;
      FxSndAt(SN_MINE, SX[I] Div UP, SY[I] Div UP);
    End;
  End;
  If (In_ And IN_REPEL) <> 0 Then Repel(I);
  If SItemReq[I] >= 0 Then
  Begin
    UseItem(I, SItemReq[I]);
    SItemReq[I] := -1;
  End;
End;

{ ==================================================================== }
{ Projectiles                                                           }
{ ==================================================================== }

Procedure Spark(X, Y, C : LongInt);
Var K : LongInt;
Begin
  If SimOnly <> 0 Then Exit;
  For K := 1 To 4 Do Part(X, Y, FxRnd(300) - 150, FxRnd(300) - 150, 6 + FxRnd(6), C);
End;

Function Bombish(K : LongInt) : Boolean;
Begin
  Bombish := (PK[K] = PK_BOMB) Or (PK[K] = PK_MISSILE) Or (PK[K] = PK_SPECTRAL) Or (PK[K] = PK_MINE);
End;

Procedure ShotStep;
Var K, J, Nx, Ny, Dx, Dy, T, Best, Bd, D, A, Va, Sp, Ow, Hit : LongInt;
Begin
  For K := 0 To MaxShot - 1 Do
  Begin
    If PK[K] = 0 Then Continue;
    Dec(PT[K]);
    If PT[K] <= 0 Then
    Begin
      If Bombish(K) Then BombBoom(K) Else PK[K] := 0;
      Continue;
    End;
    Ow := POw[K];
    If PK[K] = PK_MINE Then
    Begin
      If PArm[K] > 0 Then Dec(PArm[K])
      Else
        For J := 0 To MaxShip - 1 Do
          If Alive(J) And (J <> Ow) And ((Ow < 0) Or Enemy(Ow, J)) Then
            If (AbsI(SX[J] - PX[K]) < 26 * UP) And (AbsI(SY[J] - PY[K]) < 26 * UP) Then
            Begin
              BombBoom(K);
              Break;
            End;
      Continue;
    End;
    If PK[K] = PK_MISSILE Then
    Begin
      { tete chercheuse : l'ennemi le plus proche devant le missile }
      Va := AngOf(PVX[K], PVY[K]);
      Best := -1; Bd := 500 * 500;
      For J := 0 To MaxShip - 1 Do
        If Alive(J) And (Ow >= 0) And Enemy(Ow, J) And (SCloak[J] = 0) Then
        Begin
          Dx := (SX[J] - PX[K]) Div UP; Dy := (SY[J] - PY[K]) Div UP;
          D := Dx * Dx + Dy * Dy;
          If (D < Bd) And (AbsI(ADiff(AngOf(Dx, Dy), Va)) < 700) Then
          Begin
            Bd := D; Best := J;
          End;
        End;
      If Best >= 0 Then
      Begin
        A := AngOf(SX[Best] - PX[K], SY[Best] - PY[K]);
        D := ADiff(A, Va);
        If D > 70 Then D := 70;
        If D < -70 Then D := -70;
        Va := Va + D;
        Sp := ISqrt(PVX[K] * PVX[K] + PVY[K] * PVY[K]);
        PVX[K] := CosA(Va) * Sp Div 1024; PVY[K] := SinA(Va) * Sp Div 1024;
      End;
      If (PT[K] Mod 2 = 0) And (SimOnly = 0) Then Part(PX[K], PY[K], 0, 0, 10, C_FIRE + 8);
    End;
    Nx := PX[K] + PVX[K]; Ny := PY[K] + PVY[K];
    If (Nx < 0) Or (Ny < 0) Or (Nx >= WorldW * UP) Or (Ny >= WorldH * UP) Then
    Begin
      PK[K] := 0;
      Continue;
    End;
    If (PK[K] <> PK_SPECTRAL) And SolidP(Nx Div UP, Ny Div UP) Then
    Begin
      If (PB[K] > 0) Or (PK[K] = PK_DECOY) Then
      Begin
        T := 0;
        If SolidP(Nx Div UP, PY[K] Div UP) Then
        Begin
          PVX[K] := -PVX[K]; T := 1;
        End;
        If SolidP(PX[K] Div UP, Ny Div UP) Then
        Begin
          PVY[K] := -PVY[K]; T := 1;
        End;
        If T = 0 Then
        Begin
          PVX[K] := -PVX[K]; PVY[K] := -PVY[K];
        End;
        If PK[K] <> PK_DECOY Then Dec(PB[K]);
        Continue;
      End;
      If Bombish(K) Then BombBoom(K)
      Else
      Begin
        Spark(PX[K], PY[K], C_FIRE + 3);
        PK[K] := 0;
      End;
      Continue;
    End;
    PX[K] := Nx; PY[K] := Ny;
    If PK[K] = PK_DECOY Then Continue;
    { l'etoile }
    If Ow <> -2 Then
    Begin
      T := DsTouch(PX[K] Div UP, PY[K] Div UP);
      If T > 0 Then
      Begin
        If Bombish(K) Then BombBoom(K)
        Else
        Begin
          If T = 2 Then DsHit(PL[K], Ow)
          Else If T >= 10 Then TurHit(T - 10, PL[K], Ow);
          Spark(PX[K], PY[K], C_PLASMA + 3);
          PK[K] := 0;
        End;
        Continue;
      End;
    End;
    { vaisseaux }
    Hit := -1;
    For J := 0 To MaxShip - 1 Do
      If Alive(J) And (J <> Ow) Then
        If (Ow < 0) Or Enemy(Ow, J) Or Bombish(K) Then
          If (AbsI(SX[J] - PX[K]) < (ShipR + 2) * UP) And (AbsI(SY[J] - PY[K]) < (ShipR + 2) * UP) Then
          Begin
            Hit := J;
            Break;
          End;
    If Hit >= 0 Then
    Begin
      If Bombish(K) Then BombBoom(K)
      Else
      Begin
        Spark(PX[K], PY[K], C_FIRE + 2);
        If SimOnly = 0 Then FxSndAt(SN_HIT, PX[K] Div UP, PY[K] Div UP);
        Damage(Hit, PL[K], Ow);
        PK[K] := 0;
      End;
      Continue;
    End;
    { leurres ennemis touches par une balle }
    If PK[K] = PK_BULLET Then
      For J := 0 To MaxShot - 1 Do
        If (PK[J] = PK_DECOY) And (POw[J] <> Ow) Then
          If (AbsI(PX[J] - PX[K]) < 10 * UP) And (AbsI(PY[J] - PY[K]) < 10 * UP) Then
          Begin
            FxBoom(PX[J] Div UP, PY[J] Div UP, 0);
            PK[J] := 0; PK[K] := 0;
            Break;
          End;
  End;
End;

{ ==================================================================== }
{ Capsules, drapeaux, zones, murs temporaires                           }
{ ==================================================================== }

Procedure BonusStep;
Var K, J : LongInt;
Begin
  For K := 0 To NBon - 1 Do
    If BOn[K] = 0 Then
    Begin
      If BT[K] > 0 Then Dec(BT[K]);
      If BT[K] = 0 Then SpawnBonus(K);
    End
    Else
      For J := 0 To MaxShip - 1 Do
        If Alive(J) Then
          If (AbsI(SX[J] Div UP - BX[K]) < 14) And (AbsI(SY[J] Div UP - BY[K]) < 14) Then
          Begin
            TakeCapsule(J, K);
            Break;
          End;
End;

Procedure FlagStep;
Var F, J, E : LongInt;
Begin
  For F := 0 To 1 Do
  Begin
    Case FlSt[F] Of
      0 : Begin FlX[F] := BaseX[F]; FlY[F] := BaseY[F]; End;
      1 :
        Begin
          J := FlCar[F];
          If Alive(J) Then
          Begin
            FlX[F] := SX[J] Div UP; FlY[F] := SY[J] Div UP;
          End
          Else
          Begin
            FlSt[F] := 2; FlT[F] := 600; FlCar[F] := -1;
          End;
        End;
      2 :
        Begin
          Dec(FlT[F]);
          If FlT[F] <= 0 Then
          Begin
            FlSt[F] := 0;
            FxBanner('Le drapeau ' + TeamName[F] + ' revient '#133' sa base.', C_TEAM + F, 60);
          End;
        End;
    End;
    For J := 0 To MaxShip - 1 Do
      If Alive(J) And (FlSt[F] <> 1) Then
        If (AbsI(SX[J] Div UP - FlX[F]) < 18) And (AbsI(SY[J] Div UP - FlY[F]) < 18) Then
        Begin
          If STeam[J] = F Then
          Begin
            If FlSt[F] = 2 Then
            Begin
              FlSt[F] := 0; SScore[J] := SScore[J] + 25;
              FxBanner(SName[J] + ' ram'#138'ne le drapeau ' + TeamName[F] + '.', C_TEAM + F, 60);
            End
            Else If (SFlag[J] >= 0) And (SFlag[J] <> F) Then
            Begin
              E := SFlag[J];
              Inc(TeamPts[F]);
              SScore[J] := SScore[J] + 500;
              FlSt[E] := 0; FlCar[E] := -1; SFlag[J] := -1;
              FxBanner(SName[J] + ' capture le drapeau ' + TeamName[E] + ' !', C_TEAM + F, 90);
              FxSnd(SN_WIN);
            End;
          End
          Else If (STeam[J] >= 0) And (SFlag[J] < 0) Then
          Begin
            FlSt[F] := 1; FlCar[F] := J; SFlag[J] := F;
            FxBanner(SName[J] + ' prend le drapeau ' + TeamName[F] + ' !', C_TEAM + STeam[J], 60);
            FxSnd(SN_ITEM);
          End;
        End;
  End;
End;

Procedure DomStep;
Var Z, J, T, Mask, N : LongInt;
Begin
  For Z := 0 To ZnN - 1 Do
  Begin
    Mask := 0; T := -1;
    For J := 0 To MaxShip - 1 Do
      If Alive(J) And (STeam[J] >= 0) Then
        If (AbsI(SX[J] Div UP - ZnX[Z]) < 72) And (AbsI(SY[J] Div UP - ZnY[Z]) < 72) Then
        Begin
          Mask := Mask Or (1 Shl STeam[J]);
          T := STeam[J];
        End;
    If (Mask = 1) Or (Mask = 2) Or (Mask = 4) Or (Mask = 8) Then
    Begin
      If T <> ZnOwn[Z] Then
      Begin
        If ZnBy[Z] <> T Then
        Begin
          ZnBy[Z] := T; ZnProg[Z] := 0;
        End;
        Inc(ZnProg[Z]);
        If ZnProg[Z] >= 90 Then
        Begin
          ZnOwn[Z] := T; ZnProg[Z] := 0; ZnBy[Z] := -1;
          N := 0;
          For J := 0 To MaxShip - 1 Do
            If Alive(J) And (STeam[J] = T) Then
              If (AbsI(SX[J] Div UP - ZnX[Z]) < 72) And (AbsI(SY[J] Div UP - ZnY[Z]) < 72) Then
                SScore[J] := SScore[J] + 200;
          FxBanner('L'''#130'quipe ' + TeamName[T] + ' prend la zone ' + Chr(65 + Z) + '.', C_TEAM + T, 60);
          FxSnd(SN_ITEM);
        End;
      End;
    End
    Else If Mask = 0 Then
    Begin
      If ZnProg[Z] > 0 Then Dec(ZnProg[Z]);
    End;
    If (ZnOwn[Z] >= 0) And (Tick Mod 30 = 0) Then Inc(TeamPts[ZnOwn[Z]]);
  End;
End;

Procedure WallStep;
Var K : LongInt;
Begin
  K := 0;
  While K < TwN Do
  Begin
    Dec(TwT[K]);
    If TwT[K] <= 0 Then
    Begin
      If TileAt(TwX[K], TwY[K]) = T_TWALL Then SetTile(TwX[K], TwY[K], T_EMPTY);
      TwX[K] := TwX[TwN - 1]; TwY[K] := TwY[TwN - 1]; TwT[K] := TwT[TwN - 1];
      Dec(TwN);
    End
    Else Inc(K);
  End;
End;

{ ==================================================================== }
{ Modes de jeu                                                          }
{ ==================================================================== }

Var
  FirstBot : LongInt;                            { premier indice des robots }

Procedure SetupShip(I, Pilot, Team, Cls, Lvl : LongInt; Nm : String);
Begin
  SOn[I] := SO_DEAD; SPilot[I] := Pilot; STeam[I] := Team; SCls[I] := Cls; SNextCls[I] := Cls; SLvl[I] := Lvl;
  SName[I] := Nm; SScore[I] := 0; SKills[I] := 0; SDeaths[I] := 0; SAssists[I] := 0; SWins[I] := 0; SDuelW[I] := 0;
  SLives[I] := -1; SRespT[I] := 1; SPlayMs[I] := 0; SFlag[I] := -1;
  If (GMode = GM_LAST) Or (GMode = GM_SURV) Then SLives[I] := 1;
  Spawn(I);
End;

Procedure NextWave;
Var N, K, I, L : LongInt;
Begin
  Inc(Wave);
  N := MinI(1 + Wave, MaxShip - FirstBot);
  L := MinI(4, (Wave - 1) Div 2);
  K := 0;
  For I := FirstBot To MaxShip - 1 Do
    If (K < N) And (SOn[I] = SO_NONE) Then
    Begin
      SetupShip(I, PI_BOT, 1, Rnd(NCls), L, BotNames[I Mod 16]);
      Inc(K);
    End;
  FxBanner('Vague ' + IStr(Wave) + ' : ' + IStr(K) + ' ennemis (' + LvlName[L] + ')', C_ORANGE, 90);
  FxSnd(SN_ALARM);
  WaveT := 120;
End;

Procedure EndGame(WT, WS : LongInt);
Var J : LongInt;
Begin
  If GameOver <> 0 Then Exit;
  GameOver := 1; Winner := WS; WinTeam := WT; OverT := 170;
  For J := 0 To MaxShip - 1 Do
    If SOn[J] <> SO_NONE Then
      If ((WT >= 0) And (STeam[J] = WT)) Or ((WS >= 0) And (J = WS)) Then
      Begin
        SScore[J] := SScore[J] + 1000;
        Inc(SWins[J]);
      End;
  If WS >= 0 Then FxBanner(SName[WS] + ' remporte la partie !', NameCol(WS), 170)
  Else If WT >= 0 Then FxBanner('L'''#130'quipe ' + TeamName[WT] + ' remporte la partie !', C_TEAM + WT, 170)
  Else FxBanner('Partie termin'#130'e.', C_LTGRAY, 170);
End;

Procedure ModeStep;
Var J, N, Last, T : LongInt;
Begin
  If GameOver <> 0 Then Exit;
  Case GMode Of
    GM_TEAMS :
      For T := 0 To NTeams - 1 Do If TeamKills[T] >= TeamGoal Then EndGame(T, -1);
    GM_CTF :
      Begin
        FlagStep;
        For T := 0 To 1 Do If TeamPts[T] >= CtfGoal Then EndGame(T, -1);
      End;
    GM_DOM :
      Begin
        DomStep;
        For T := 0 To 1 Do If TeamPts[T] >= DomGoal Then EndGame(T, -1);
      End;
    GM_LAST :
      Begin
        N := 0; Last := -1;
        For J := 0 To MaxShip - 1 Do
          If (SOn[J] = SO_LIVE) Or (SOn[J] = SO_DEAD) Then
          Begin
            Inc(N); Last := J;
          End;
        If N <= 1 Then EndGame(-1, Last);
      End;
    GM_SURV :
      Begin
        N := 0;
        For J := 0 To MaxShip - 1 Do
          If (STeam[J] = 0) And ((SOn[J] = SO_LIVE) Or (SOn[J] = SO_DEAD)) Then Inc(N);
        If N = 0 Then
        Begin
          EndGame(1, -1);
          Exit;
        End;
        N := 0;
        For J := FirstBot To MaxShip - 1 Do If SOn[J] <> SO_NONE Then Inc(N);
        If N = 0 Then
        Begin
          If WaveT > 0 Then Dec(WaveT)
          Else
          Begin
            If Wave > 0 Then
              For J := 0 To FirstBot - 1 Do
                If (STeam[J] = 0) And (SOn[J] = SO_LIVE) Then SScore[J] := SScore[J] + 50 * Wave;
            NextWave;
          End;
        End;
      End;
    GM_DUEL :
      If RoundT > 0 Then
      Begin
        Dec(RoundT);
        If RoundT = 0 Then
        Begin
          Last := -1;
          For J := 0 To MaxShip - 1 Do
            If (SOn[J] <> SO_NONE) And (SDuelW[J] >= DuelGoal) Then Last := J;
          If Last >= 0 Then EndGame(-1, Last)
          Else
          Begin
            For J := 0 To MaxShip - 1 Do If SOn[J] <> SO_NONE Then Spawn(J);
            FxBanner('Manche ' + IStr(SDuelW[0] + SDuelW[1] + 1), C_LTGRAY, 50);
          End;
        End;
      End;
  End;
End;

{ un pas complet de la simulation (les commandes SInp sont deja posees) }
Procedure SimStep;
Var I, K : LongInt;
Begin
  Inc(Tick);
  GameMs := GameMs + StepMs;
  For I := 0 To MaxShip - 1 Do
    If SOn[I] <> SO_NONE Then
    Begin
      ShipStep(I);
      If SOn[I] = SO_LIVE Then SPlayMs[I] := SPlayMs[I] + StepMs;
    End;
  ShotStep;
  BonusStep;
  DsStep;
  WallStep;
  ModeStep;
  For K := 0 To NKill - 1 Do If KlT[K] > 0 Then Dec(KlT[K]);
  If BannerT > 0 Then Dec(BannerT);
  If ItemMsgT > 0 Then Dec(ItemMsgT);
  If GameOver <> 0 Then
    If OverT > 0 Then Dec(OverT);
End;

{ nouvelle partie hors ligne (ou chez l'hote : les places des joueurs
  distants sont posees ensuite par le reseau) }
Procedure ClearWorld;
Var K : LongInt;
Begin
  For K := 0 To MaxShip - 1 Do
  Begin
    SOn[K] := SO_NONE; SPilot[K] := PI_BOT; STeam[K] := -1; SName[K] := ''; SScore[K] := 0; SInp[K] := 0;
    SItemReq[K] := -1; SSlot[K] := -1; SFlag[K] := -1; SKills[K] := 0; SDeaths[K] := 0;
  End;
  For K := 0 To MaxShot - 1 Do PK[K] := 0;
  For K := 0 To MaxPart - 1 Do QT[K] := 0;
  For K := 0 To MaxRing - 1 Do RgT[K] := 0;
  For K := 0 To 15 Do
  Begin
    BlT[K] := 0; BlA[K] := 0;
  End;
  For K := 0 To NKill - 1 Do KlT[K] := 0;
  For K := 0 To 3 Do
  Begin
    TeamPts[K] := 0; TeamKills[K] := 0; FlSt[K] := 0; FlCar[K] := -1; FlT[K] := 0; FlX[K] := BaseX[K]; FlY[K] := BaseY[K];
  End;
  For K := 0 To 4 Do
  Begin
    ZnOwn[K] := -1; ZnProg[K] := 0; ZnBy[K] := -1;
  End;
  TwN := 0; Banner := ''; BannerT := 0; ItemMsgT := 0; EvLen := 0;
  GameOver := 0; Winner := -1; WinTeam := -1; OverT := 0; Wave := 0; WaveT := 90; RoundT := 0;
  GameMs := 0;
End;

Procedure SetupMode(Mode : LongInt);
Var K : LongInt;
Begin
  GMode := Mode;
  BuildMap(Mode = GM_DUEL);
  ClearWorld;
  SafeOn := Ord((Mode = GM_CHAOS) Or (Mode = GM_TEAMS) Or (Mode = GM_DOM));
  DsOn := Ord((Mode = GM_CHAOS) Or (Mode = GM_TEAMS) Or (Mode = GM_SURV));
  DsReset;
  If DsOn = 0 Then DsSt := DS_DEAD;
  DsKills := 0;
  Case Mode Of
    GM_TEAMS : NTeams := Clamp(NTeams, 2, 4);
    GM_CTF, GM_DOM, GM_SURV, GM_DUEL : NTeams := 2;
  End;
  DuelGoal := 5; TeamGoal := 25; CtfGoal := 3; DomGoal := 150;
  If Mode = GM_DUEL Then NBon := 10 Else NBon := 64;
  For K := 0 To MaxBon - 1 Do
  Begin
    BOn[K] := 0; BT[K] := 0;
  End;
  For K := 0 To NBon - 1 Do SpawnBonus(K);
End;

Function TeamOf(Mode, K : LongInt) : LongInt;
Begin
  Case Mode Of
    GM_CHAOS, GM_LAST : TeamOf := -1;
    GM_SURV : TeamOf := 0;
  Else
    If Mode = GM_TEAMS Then TeamOf := K Mod NTeams Else TeamOf := K Mod 2;
  End;
End;

Procedure NewGameOffline;
Var K, N, L : LongInt;
Begin
  SetupMode(GMode);
  MyShip := 0; FirstBot := 1;
  SetupShip(0, PI_LOCAL, TeamOf(GMode, 0), PlayCls, 0, PlayerName);
  If DemoOn <> 0 Then SPilot[0] := PI_BOT;
  SLvl[0] := 3;
  If GMode = GM_DUEL Then N := 1
  Else If GMode = GM_SURV Then N := 0
  Else N := MinI(NBots, MaxShip - 1);
  If (N = 0) And (GMode <> GM_SURV) And (GMode <> GM_CHAOS) Then N := 1;
  For K := 1 To N Do
  Begin
    L := Diff;
    SetupShip(K, PI_BOT, TeamOf(GMode, K), Rnd(NCls), L, BotNames[(K - 1) Mod 16]);
  End;
  Scr := SC_PLAY; Paused := 0; Tick := 0;
  GmStart;
End;

{ ==================================================================== }
{ Adversaires ordinateur (robots) : memes regles que les humains        }
{ ==================================================================== }

Var
  AiTgt, AiT, AiGx, AiGy, AiGoalR, AiNavT, AiLX, AiLY, AiStuckT, AiBackT, AiErr, AiDodgeT, AiDodgeA : Array[0..MaxShip - 1] Of LongInt;
  AiWx, AiWy, AiWT : Array[0..MaxShip - 1] Of LongInt;
  NavD : Array[0..MaxShip * 256 - 1] Of Byte;

{ distances (en salles) jusqu'a la salle G, pour le robot I }
Procedure NavBuild(I, G : LongInt);
Var Q : Array[0..255] Of LongInt; H, T, R, N, D, K, B : LongInt;
Begin
  B := I * 256;
  For K := 0 To NRm * NRm - 1 Do NavD[B + K] := 255;
  If (G < 0) Or (G >= NRm * NRm) Then Exit;
  NavD[B + G] := 0;
  H := 0; T := 1; Q[0] := G;
  While H < T Do
  Begin
    R := Q[H]; Inc(H);
    D := NavD[B + R];
    For K := 0 To 3 Do
    Begin
      N := -1;
      Case K Of
        0 : If R >= NRm Then N := R - NRm;
        1 : If R Mod NRm < NRm - 1 Then N := R + 1;
        2 : If R < NRm * (NRm - 1) Then N := R + NRm;
        3 : If R Mod NRm > 0 Then N := R - 1;
      End;
      If N >= 0 Then
        If (NavD[B + N] = 255) And (Border(R, N) <> BR_WALL) Then
        Begin
          NavD[B + N] := D + 1;
          Q[T] := N; Inc(T);
        End;
    End;
  End;
End;

Function NextRoom(I, R : LongInt) : LongInt;
Var K, N, Best, Bd, B : LongInt;
Begin
  B := I * 256;
  Best := -1; Bd := NavD[B + R];
  For K := 0 To 3 Do
  Begin
    N := -1;
    Case K Of
      0 : If R >= NRm Then N := R - NRm;
      1 : If R Mod NRm < NRm - 1 Then N := R + 1;
      2 : If R < NRm * (NRm - 1) Then N := R + NRm;
      3 : If R Mod NRm > 0 Then N := R - 1;
    End;
    If N >= 0 Then
      If (NavD[B + N] < Bd) And (Border(R, N) <> BR_WALL) Then
      Begin
        Bd := NavD[B + N]; Best := N;
      End;
  End;
  NextRoom := Best;
End;

Function Dist2(X1, Y1, X2, Y2 : LongInt) : LongInt;
Begin
  Dist2 := (X1 - X2) * (X1 - X2) + (Y1 - Y2) * (Y1 - Y2);
End;

{ la cible : ennemi visible le plus proche (les vaisseaux camoufles ne
  sont vus que de tout pres, ou avec le radar avance) }
Procedure AiPickTarget(I : LongInt);
Var J, X, Y, Jx, Jy, D, Best, Bd, Lim : LongInt;
Begin
  X := SX[I] Div UP; Y := SY[I] Div UP;
  Best := -1; Bd := $7FFFFFF;
  Lim := 1100 + SLvl[I] * 150;
  For J := 0 To MaxShip - 1 Do
    If Alive(J) And Enemy(I, J) Then
    Begin
      Jx := SX[J] Div UP; Jy := SY[J] Div UP;
      If (AbsI(Jx - X) > Lim) Or (AbsI(Jy - Y) > Lim) Then Continue;
      D := Dist2(X, Y, Jx, Jy);
      If (SCloak[J] <> 0) And ((SAb[I] And AB_RADAR) = 0) And (D > 90 * 90) Then Continue;
      If InSafe(SX[J], SY[J]) Then D := D * 9;
      If Not LosP(X, Y, Jx, Jy) Then D := D * 4;
      If (SLvl[I] >= 4) Then D := D Div 900 * (SE[J] Div 100 + 300);
      If D < Bd Then
      Begin
        Bd := D; Best := J;
      End;
    End;
  AiTgt[I] := Best;
End;

{ capsule la plus proche (dans R points) ; Kind -1 : n'importe laquelle }
Function NearCapsule(I, R, Kind : LongInt) : LongInt;
Var K, D, Bd, Best, X, Y : LongInt;
Begin
  X := SX[I] Div UP; Y := SY[I] Div UP;
  Best := -1; Bd := R * R;
  For K := 0 To NBon - 1 Do
    If (BOn[K] <> 0) And ((Kind < 0) Or (BK[K] = Kind)) Then
      If (AbsI(BX[K] - X) < R) And (AbsI(BY[K] - Y) < R) Then
      Begin
        D := Dist2(X, Y, BX[K], BY[K]);
        If D < Bd Then
        Begin
          Bd := D; Best := K;
        End;
      End;
  NearCapsule := Best;
End;

{ le robot est-il dans le secteur que balaie le rayon ? }
Function InBeamZone(I : LongInt) : Boolean;
Var X, Y, Dx, Dy : LongInt;
Begin
  InBeamZone := False;
  If (DsOn = 0) Or ((DsSt <> DS_CHARGE) And (DsSt <> DS_FIRE)) Then Exit;
  DishPos(X, Y);
  Dx := SX[I] Div UP - X; Dy := SY[I] Div UP - Y;
  If Dx * Dx + Dy * Dy > (DsBeamLen + 150) * (DsBeamLen + 150) Then Exit;
  InBeamZone := AbsI(ADiff(AngOf(Dx, Dy), DsDishA)) < 1100;
End;

Procedure AiGoal(I : LongInt);
Var X, Y, T, K, R, F : LongInt;
Begin
  X := SX[I] Div UP; Y := SY[I] Div UP;
  T := AiTgt[I];
  { fuir le rayon de l'etoile : derriere elle }
  If InBeamZone(I) Then
  Begin
    AiGx[I] := CenterX - CosA(DsDishA) * (DsR + 140) Div 1024; AiGy[I] := CenterY - SinA(DsDishA) * (DsR + 140) Div 1024;
    Exit;
  End;
  { energie basse : capsule bleue ou fuite (Normal et plus) }
  If (SLvl[I] >= 2) And (SE[I] < SEMax[I] Div 4) Then
  Begin
    K := NearCapsule(I, 500, CP_BLUE);
    If K >= 0 Then
    Begin
      AiGx[I] := BX[K]; AiGy[I] := BY[K];
      Exit;
    End;
    If T >= 0 Then
    Begin
      AiGx[I] := X + (X - SX[T] Div UP); AiGy[I] := Y + (Y - SY[T] Div UP);
      Exit;
    End;
  End;
  { objectifs des modes }
  If GMode = GM_CTF Then
  Begin
    F := 1 - STeam[I];
    If SFlag[I] >= 0 Then
    Begin
      AiGx[I] := BaseX[STeam[I]]; AiGy[I] := BaseY[STeam[I]];
      Exit;
    End;
    If (FlSt[STeam[I]] <> 0) And ((T < 0) Or (I Mod 2 = 0)) Then
    Begin
      AiGx[I] := FlX[STeam[I]]; AiGy[I] := FlY[STeam[I]];
      Exit;
    End;
    If (I Mod 3 = 0) And ((T < 0) Or (Dist2(X, Y, BaseX[STeam[I]], BaseY[STeam[I]]) > 500 * 500)) Then
    Begin
      AiGx[I] := BaseX[STeam[I]] + 60; AiGy[I] := BaseY[STeam[I]] + 60;
      Exit;
    End;
    If (T < 0) Or (Dist2(X, Y, SX[T] Div UP, SY[T] Div UP) > 350 * 350) Then
    Begin
      AiGx[I] := FlX[F]; AiGy[I] := FlY[F];
      Exit;
    End;
  End;
  If GMode = GM_DOM Then
    If (T < 0) Or (Dist2(X, Y, SX[T] Div UP, SY[T] Div UP) > 300 * 300) Then
    Begin
      R := -1; F := $7FFFFFF;
      For K := 0 To ZnN - 1 Do
        If ZnOwn[K] <> STeam[I] Then
          If Dist2(X, Y, ZnX[K], ZnY[K]) + (I Mod 3) * 90000 < F Then
          Begin
            F := Dist2(X, Y, ZnX[K], ZnY[K]) + (I Mod 3) * 90000; R := K;
          End;
      If R < 0 Then R := I Mod ZnN;
      AiGx[I] := ZnX[R] + (I Mod 3) * 20 - 20; AiGy[I] := ZnY[R];
      Exit;
    End;
  If T >= 0 Then
  Begin
    AiGx[I] := SX[T] Div UP; AiGy[I] := SY[T] Div UP;
    Exit;
  End;
  { pas d'ennemi en vue : capsule proche, sinon chasse ou promenade }
  K := NearCapsule(I, 450, -1);
  If (K >= 0) And (SLvl[I] >= 1) Then
  Begin
    AiGx[I] := BX[K]; AiGy[I] := BY[K];
    Exit;
  End;
  If (AiWT[I] <= 0) Or (Dist2(X, Y, AiWx[I], AiWy[I]) < 80 * 80) Then
  Begin
    { promenade : vers l'ennemi le plus proche (meme cache), sinon une salle }
    F := $7FFFFFF; R := -1;
    For K := 0 To MaxShip - 1 Do
      If Alive(K) And Enemy(I, K) Then
        If Dist2(X, Y, SX[K] Div UP, SY[K] Div UP) < F Then
        Begin
          F := Dist2(X, Y, SX[K] Div UP, SY[K] Div UP); R := K;
        End;
    If (R >= 0) And (Rnd(3) > 0) Then
    Begin
      AiWx[I] := SX[R] Div UP; AiWy[I] := SY[R] Div UP;
    End
    Else RandomSpot(AiWx[I], AiWy[I], True);
    AiWT[I] := 300;
  End;
  AiGx[I] := AiWx[I]; AiGy[I] := AiWy[I];
End;

{ point libre dans une direction (sondes contre les murs) }
Function Clear(X, Y, A, D : LongInt) : Boolean;
Begin
  Clear := Not HitWall(X + CosA(A) * D Div 1024, Y + SinA(A) * D Div 1024) And
           Not SolidP(X + CosA(A) * D Div 2048, Y + SinA(A) * D Div 2048);
End;

Procedure AiThink(I : LongInt);
Var X, Y, Gx, Gy, Wx, Wy, R, G, N, Dx, Dy, D, Mx, Vdx, Vdy, Evx, Evy, Hd, Ha, T, Tx, Ty, L, In_, Tol, Df : LongInt;
    Combat, Aligned : Boolean; K, Sp, Pa : LongInt;
Begin
  SInp[I] := 0; SItemReq[I] := -1;
  If Not Alive(I) Then Exit;
  L := SLvl[I];
  X := SX[I] Div UP; Y := SY[I] Div UP;
  Dec(AiT[I]); Dec(AiWT[I]);
  If AiT[I] <= 0 Then
  Begin
    AiT[I] := 10 - L + Rnd(4);
    AiPickTarget(I);
    AiGoal(I);
    AiErr[I] := Rnd(2 * (260 - L * 55) + 1) - (260 - L * 55);
  End;
  T := AiTgt[I];
  If (T >= 0) And Not Alive(T) Then
  Begin
    T := -1; AiTgt[I] := -1; AiT[I] := 0;
  End;
  Gx := AiGx[I]; Gy := AiGy[I];
  If (T >= 0) And (Gx = AiGx[I]) Then
    If (AbsI(SX[T] Div UP - Gx) < 200) And (AbsI(SY[T] Div UP - Gy) < 200) Then
    Begin
      Gx := SX[T] Div UP; Gy := SY[T] Div UP;
    End;
  { chemin : direct si on voit le but, sinon de salle en salle }
  Wx := Gx; Wy := Gy;
  If Not LosP(X, Y, Gx, Gy) Then
  Begin
    R := RoomOf(X, Y); G := RoomOf(Gx, Gy);
    If (G <> AiGoalR[I]) Or (AiNavT[I] <= 0) Then
    Begin
      NavBuild(I, G);
      AiGoalR[I] := G; AiNavT[I] := 90;
    End;
    Dec(AiNavT[I]);
    If R <> G Then
    Begin
      N := NextRoom(I, R);
      If N >= 0 Then
      Begin
        DoorPt(R, N, Wx, Wy);
        If Dist2(X, Y, Wx, Wy) < 30 * 30 Then
        Begin
          { a travers l'ouverture, vers le centre de la salle suivante }
          Wx := (N Mod NRm) * RoomT * TS + RoomT * TS Div 2; Wy := (N Div NRm) * RoomT * TS + RoomT * TS Div 2;
        End;
      End;
    End;
  End;
  { combat }
  Combat := False; Ha := SA[I]; D := 0;
  If T >= 0 Then
  Begin
    Tx := SX[T] Div UP; Ty := SY[T] Div UP;
    D := ISqrt(Dist2(X, Y, Tx, Ty));
    If (D < 520) And LosP(X, Y, Tx, Ty) Then
    Begin
      Combat := True;
      If L >= 3 Then
      Begin
        { tir anticipe : position de la cible a l'arrivee de la balle }
        K := D * UP Div 3100;
        Tx := Tx + (SVX[T] - SVX[I]) * K Div UP; Ty := Ty + (SVY[T] - SVY[I]) * K Div UP;
      End
      Else If L >= 1 Then
      Begin
        Tx := Tx + (SVX[T] - SVX[I]) * 4 Div UP; Ty := Ty + (SVY[T] - SVY[I]) * 4 Div UP;
      End;
      Ha := (AngOf(Tx - X, Ty - Y) + AiErr[I]) And (ANG - 1);
      { distance preferee : on garde ses distances quand on est pres }
      If (D < 170) And (L >= 1) And Not InBeamZone(I) Then
      Begin
        Wx := X - (SX[T] Div UP - X); Wy := Y - (SY[T] Div UP - Y);
        If (L >= 3) Then
        Begin
          Pa := AngOf(SX[T] Div UP - X, SY[T] Div UP - Y) + ANG Div 4 + (I Mod 2) * (ANG Div 2);
          Wx := X + CosA(Pa) * 100 Div 1024; Wy := Y + SinA(Pa) * 100 Div 1024;
        End;
      End;
    End;
  End;
  { esquive des balles (Difficile, Expert) }
  If (L >= 3) And (AiDodgeT[I] <= 0) Then
    For K := 0 To MaxShot - 1 Do
      If ((PK[K] = PK_BULLET) Or (PK[K] = PK_BOMB) Or (PK[K] = PK_TURRET)) And (POw[K] <> I) Then
        If (POw[K] < 0) Or Enemy(POw[K], I) Then
        Begin
          Dx := X - PX[K] Div UP; Dy := Y - PY[K] Div UP;
          If (AbsI(Dx) < 110) And (AbsI(Dy) < 110) Then
            If (Dx * PVX[K] + Dy * PVY[K] > 0) Then
            Begin
              AiDodgeT[I] := 12;
              AiDodgeA[I] := AngOf(PVX[K], PVY[K]) + ANG Div 4 + Rnd(2) * (ANG Div 2);
              Break;
            End;
        End;
  If AiDodgeT[I] > 0 Then
  Begin
    Dec(AiDodgeT[I]);
    Wx := X + CosA(AiDodgeA[I]) * 120 Div 1024; Wy := Y + SinA(AiDodgeA[I]) * 120 Div 1024;
  End;
  { coince : on recule un moment vers un point au hasard }
  Dec(AiStuckT[I]);
  If AiStuckT[I] <= 0 Then
  Begin
    If Dist2(X, Y, AiLX[I], AiLY[I]) < 24 * 24 Then
    Begin
      AiBackT[I] := 18;
      AiWT[I] := 0;
    End;
    AiLX[I] := X; AiLY[I] := Y; AiStuckT[I] := 50;
  End;
  { vitesse voulue vers le point de passage, moins vite pres du but }
  Mx := MaxSpd(I) * (60 + L * 8) Div 100;
  Dx := Wx - X; Dy := Wy - Y;
  D := ISqrt(Dx * Dx + Dy * Dy);
  If D > 0 Then
  Begin
    If D < 120 Then Mx := Mx * (D + 30) Div 150;
    Vdx := Dx * Mx Div D; Vdy := Dy * Mx Div D;
  End
  Else
  Begin
    Vdx := 0; Vdy := 0;
  End;
  { murs devant : on devie vers le cote libre }
  Sp := ISqrt(SVX[I] * SVX[I] + SVY[I] * SVY[I]);
  If Sp > 300 Then
  Begin
    Hd := AngOf(SVX[I], SVY[I]);
    If Not Clear(X, Y, Hd, 24 + Sp Div 40) Then
    Begin
      If Clear(X, Y, Hd + 700, 40) Then Pa := Hd + 1100 Else Pa := Hd - 1100;
      Vdx := CosA(Pa) * Mx Div 1024; Vdy := SinA(Pa) * Mx Div 1024;
    End;
  End;
  If AiBackT[I] > 0 Then
  Begin
    Dec(AiBackT[I]);
    Vdx := -CosA(SA[I]) * 600 Div 1024; Vdy := -SinA(SA[I]) * 600 Div 1024;
  End;
  Evx := Vdx - SVX[I]; Evy := Vdy - SVY[I];
  In_ := 0;
  If (AbsI(Evx) + AbsI(Evy) > 160) Then Hd := AngOf(Evx, Evy) Else Hd := -1;
  { cap : viser la cible au combat, sinon le vecteur de pilotage }
  If Combat And ((Hd < 0) Or (AbsI(ADiff(Hd, Ha)) < 900) Or (D < 300)) And (AiDodgeT[I] <= 0) Then Df := ADiff(Ha, SA[I])
  Else If Hd >= 0 Then Df := ADiff(Hd, SA[I])
  Else Df := 0;
  If Df > RotOf(I) Div 2 Then In_ := In_ Or IN_RIGHT
  Else If Df < -RotOf(I) Div 2 Then In_ := In_ Or IN_LEFT;
  If Hd >= 0 Then
  Begin
    Aligned := AbsI(ADiff(Hd, SA[I])) < 400 - L * 30;
    If Aligned Then In_ := In_ Or IN_THRUST
    Else If (AbsI(ADiff(Hd, SA[I] + ANG Div 2)) < 300) And (AiBackT[I] > 0) Then In_ := In_ Or IN_BACK;
  End;
  { postcombustion : fuite du rayon, longue poursuite }
  If (L >= 2) And ((In_ And IN_THRUST) <> 0) And (SE[I] > SEMax[I] * 6 Div 10) Then
    If InBeamZone(I) Or ((T >= 0) And (D > 600) And (Rnd(4) = 0)) Then In_ := In_ Or IN_BURN;
  If InBeamZone(I) And ((In_ And IN_THRUST) <> 0) And (SE[I] > 5000) Then In_ := In_ Or IN_BURN;
  { tir }
  If Combat Then
  Begin
    Tol := 300 - L * 50;
    If L = 0 Then Tol := 420;
    Ha := AngOf(SX[T] Div UP - X, SY[T] Div UP - Y);
    If (AbsI(ADiff(SA[I], (Ha + AiErr[I]) And (ANG - 1))) < Tol) And (D < 470) Then
    Begin
      If (L < 2) Or (SE[I] > SEMax[I] * 3 Div 10) Or (D < 150) Then In_ := In_ Or IN_FIRE;
      If (L >= 1) And (D > 110) And (D < 380) And (SE[I] > SEMax[I] Div 2) And (Rnd(28 - L * 4) = 0) Then In_ := In_ Or IN_BOMB;
      If (L >= 3) And (D > 200) And (D < 500) And (Rnd(60) = 0) Then SItemReq[I] := IT_MISSILE;
    End;
    { mine quand on est poursuivi (Difficile, Expert) }
    If (L >= 3) And (D < 220) And (AbsI(ADiff(SA[I], Ha)) > 1400) And (Rnd(30) = 0) Then In_ := In_ Or IN_MINE;
    { equipements (Expert) }
    If L >= 4 Then
    Begin
      If (D < 90) And (Rnd(12) = 0) Then In_ := In_ Or IN_REPEL;
      If (SE[I] < SEMax[I] * 3 Div 10) And (SHurtT[I] > 0) And (SShieldT[I] = 0) Then SItemReq[I] := IT_SHIELD;
      If (SE[I] < SEMax[I] Div 5) Then SItemReq[I] := IT_REPAIR;
      If (SE[I] < SEMax[I] Div 6) And (Rnd(20) = 0) Then SItemReq[I] := IT_TELE;
      If ((SAb[I] And AB_CLOAK) <> 0) And (SCloak[I] = 0) And (D > 250) And (SE[I] > SEMax[I] Div 2) Then
        SItemReq[I] := IT_CLOAK;
    End;
  End
  Else If (L >= 4) And (SCloak[I] <> 0) And (SE[I] < SEMax[I] Div 3) Then SItemReq[I] := IT_CLOAK;
  If (SItemReq[I] >= 0) And (SIt[I * NIt + SItemReq[I]] <= 0) And (SItemReq[I] <> IT_CLOAK) Then SItemReq[I] := -1;
  SInp[I] := In_;
End;

{ ==================================================================== }
{ Rendu du monde : fond, tuiles, objets, vaisseaux, etoile              }
{ ==================================================================== }

Var
  Cam, VX0, VY0 : LongInt;                       { vaisseau suivi ; coin haut gauche de la vue (points) }
  StX, StY, StC : Array[0..299] Of LongInt;      { etoiles du fond (parallaxe) }
  RadarImg : Array[0..100 * 100 - 1] Of Byte;    { minicarte reduite (100 x 100) }
  RadarMap : LongInt;                            { carte pour laquelle RadarImg est faite (-1 : a refaire) }
  BigImg : Array[0..300 * 300 - 1] Of Byte;      { carte generale (300 x 300) }
  BigMap : LongInt;

Procedure InitStars;
Var K : LongInt;
Begin
  FxSeed := 4242;
  For K := 0 To 299 Do
  Begin
    StX[K] := FxRnd(1024); StY[K] := FxRnd(1024);
    If K Mod 7 = 0 Then StC[K] := C_STAR3 Else If K Mod 3 = 0 Then StC[K] := C_STAR2 Else StC[K] := C_STAR1;
  End;
End;

{ division vers le bas (pour les coordonnees negatives) }
Function FDiv(A, B : LongInt) : LongInt;
Begin
  If A >= 0 Then FDiv := A Div B Else FDiv := -((-A + B - 1) Div B);
End;

Function PMod(A, B : LongInt) : LongInt;
Begin
  A := A Mod B;
  If A < 0 Then A := A + B;
  PMod := A;
End;

{ effets d'affichage : particules et ondes avancent d'un pas }
Procedure FxStep;
Var K : LongInt;
Begin
  For K := 0 To MaxPart - 1 Do
    If QT[K] > 0 Then
    Begin
      QX[K] := QX[K] + QVX[K]; QY[K] := QY[K] + QVY[K];
      Dec(QT[K]);
    End;
  For K := 0 To MaxRing - 1 Do
    If RgT[K] > 0 Then
    Begin
      RgR[K] := RgR[K] + RgV[K];
      Dec(RgT[K]);
    End;
  For K := 0 To 15 Do If BlA[K] < BlT[K] Then Inc(BlA[K]);
  For K := 0 To NChat - 1 Do If ChT[K] > 0 Then Dec(ChT[K]);
End;

Procedure DrawBack;
Var X, Y, K, Sx, Sy, Gx, Gy : LongInt;
Begin
  FillChar(Fb, SizeOf(Fb), C_BG);
  { etoiles lointaines (un tiers de la vitesse) }
  For K := 0 To 299 Do
  Begin
    Sx := PMod(StX[K] - VX0 Div 3, 1024); Sy := PMod(StY[K] - VY0 Div 3, 1024);
    If (Sx < BW) And (Sy < BH) Then Fb[(BH - 1 - Sy) * BW + Sx] := StC[K];
  End;
  { fine grille sombre (64 points) }
  Gx := PMod(-VX0, 64);
  While Gx < BW Do
  Begin
    For Y := 0 To BH - 1 Do
      If Fb[(BH - 1 - Y) * BW + Gx] = C_BG Then Fb[(BH - 1 - Y) * BW + Gx] := C_GRID;
    Gx := Gx + 64;
  End;
  Gy := PMod(-VY0, 64);
  While Gy < BH Do
  Begin
    For X := 0 To BW - 1 Do
      If Fb[(BH - 1 - Gy) * BW + X] = C_BG Then Fb[(BH - 1 - Gy) * BW + X] := C_GRID;
    Gy := Gy + 64;
  End;
End;

{ tuile N de TileImg en (Sx, Sy), 0 transparent ; Sh : decalage vertical
  de l'image (portes animees) }
Procedure BlitTile(N, Sx, Sy, Sh : LongInt);
Var R, X, C, B, Ry, D : LongInt;
Begin
  For R := 0 To 15 Do
  Begin
    Ry := Sy + R;
    If (Ry < 0) Or (Ry >= BH) Then Continue;
    B := N * 256 + ((R + Sh) And 15) * 16;
    D := (BH - 1 - Ry) * BW;
    For X := 0 To 15 Do
    Begin
      C := TileImg[B + X];
      If (C <> 0) And (Sx + X >= 0) And (Sx + X < BW) Then Fb[D + Sx + X] := C;
    End;
  End;
End;

Function IsPipe(Tx, Ty : LongInt) : Boolean;
Var V : LongInt;
Begin
  V := TileAt(Tx, Ty);
  IsPipe := (V = T_WALL) Or (V = T_DOOR);
End;

Procedure DrawPortal(Sx, Sy : LongInt);
Var K, A, R, C : LongInt;
Begin
  FDisc(Sx, Sy, 9, C_PORT3);
  For K := 0 To 2 Do
  Begin
    R := 3 + K * 3;
    For A := 0 To 11 Do
    Begin
      If (A + Tick Div 2 + K * 2) Mod 4 = 0 Then C := C_PORT1 Else If A Mod 2 = 0 Then C := C_PORT2 Else C := C_PORT3;
      Pix(Sx + CosA(A * 341 + Tick * (12 - K * 5)) * R Div 1024, Sy + SinA(A * 341 + Tick * (12 - K * 5)) * R Div 1024, C);
    End;
  End;
  Pix(Sx, Sy, C_WHITE);
  Circle(Sx, Sy, 10, C_PORT2);
End;

Procedure DrawTiles;
Var Tx0, Ty0, Tx1, Ty1, Tx, Ty, V, M, Sx, Sy, N : LongInt;
Begin
  Tx0 := FDiv(VX0, TS); Ty0 := FDiv(VY0, TS);
  Tx1 := FDiv(VX0 + BW - 1, TS); Ty1 := FDiv(VY0 + BH - 1, TS);
  If Tx0 < 0 Then Tx0 := 0;
  If Ty0 < 0 Then Ty0 := 0;
  If Tx1 > MW - 1 Then Tx1 := MW - 1;
  If Ty1 > MH - 1 Then Ty1 := MH - 1;
  For Ty := Ty0 To Ty1 Do
    For Tx := Tx0 To Tx1 Do
    Begin
      V := Mp[Ty * MW + Tx];
      If V = T_EMPTY Then Continue;
      Sx := Tx * TS - VX0; Sy := Ty * TS - VY0;
      Case V Of
        T_WALL :
          Begin
            M := 0;
            If IsPipe(Tx, Ty - 1) Then M := M Or 1;
            If IsPipe(Tx + 1, Ty) Then M := M Or 2;
            If IsPipe(Tx, Ty + 1) Then M := M Or 4;
            If IsPipe(Tx - 1, Ty) Then M := M Or 8;
            N := M * 2;
            If ((Tx * 7 + Ty * 13) Mod 6) = 0 Then Inc(N);
            BlitTile(N, Sx, Sy, 0);
          End;
        T_ROCK :
          Begin
            M := 0;
            If TileAt(Tx, Ty - 1) = T_ROCK Then M := M Or 1;
            If TileAt(Tx + 1, Ty) = T_ROCK Then M := M Or 2;
            If TileAt(Tx, Ty + 1) = T_ROCK Then M := M Or 4;
            If TileAt(Tx - 1, Ty) = T_ROCK Then M := M Or 8;
            BlitTile(40 + M, Sx, Sy, 0);
          End;
        T_DOOR :
          Begin
            If IsPipe(Tx, Ty - 1) Or IsPipe(Tx, Ty + 1) Then N := 0 Else N := 1;
            If DoorClosed(Tx, Ty) Then
            Begin
              If N = 0 Then BlitTile(32, Sx, Sy, Tick Div 2) Else BlitTile(33 + 0, Sx, Sy, 0);
            End
            Else BlitTile(34 + N, Sx, Sy, 0);
          End;
        T_PORTAL : DrawPortal(Sx + 8, Sy + 8);
        T_TWALL : BlitTile(36, Sx, Sy, 0);
      End;
    End;
End;

{ zones securisees, bases, zones de domination, drapeaux }
Procedure DrawZones;
Var K, X1, Y1, X2, Y2, X, Y, C, Cx, Cy, W : LongInt;
Begin
  If SafeOn <> 0 Then
    For K := 0 To 3 Do
    Begin
      X1 := SafeX1[K] - VX0; Y1 := SafeY1[K] - VY0; X2 := SafeX2[K] - VX0; Y2 := SafeY2[K] - VY0;
      If (X2 < 0) Or (Y2 < 0) Or (X1 >= BW) Or (Y1 >= BH) Then Continue;
      Y := Y1;
      If Y < 0 Then Y := Y1 + ((-Y1 + 11) Div 12) * 12;
      While Y <= MinI(Y2, BH - 1) Do
      Begin
        X := X1;
        If X < 0 Then X := X1 + ((-X1 + 11) Div 12) * 12;
        While X <= MinI(X2, BW - 1) Do
        Begin
          If GetPix(X, Y) = C_BG Then Pix(X, Y, C_SAFE);
          X := X + 12;
        End;
        Y := Y + 12;
      End;
      For X := X1 To X2 Do
        If (X - X1) Mod 8 < 5 Then
        Begin
          Pix(X, Y1, C_SAFE); Pix(X, Y2, C_SAFE);
        End;
      For Y := Y1 To Y2 Do
        If (Y - Y1) Mod 8 < 5 Then
        Begin
          Pix(X1, Y, C_SAFE); Pix(X2, Y, C_SAFE);
        End;
      FbSmall(X1 + 6, Y1 + 5, 'ZONE S'#144'CURIS'#144'E', C_GREEN);
    End;
  { bases des equipes }
  If (GMode = GM_TEAMS) Or (GMode = GM_CTF) Or (GMode = GM_DOM) Then
    For K := 0 To NTeams - 1 Do
    Begin
      Cx := BaseX[K] - VX0; Cy := BaseY[K] - VY0;
      If (Cx < -60) Or (Cy < -60) Or (Cx > BW + 60) Or (Cy > BH + 60) Then Continue;
      Circle(Cx, Cy, 40, C_TEAM + 4 + K); Circle(Cx, Cy, 42, C_TEAM + 4 + K);
      FbSmall(Cx - SmallW('BASE ' + TeamName[K]) Div 2, Cy + 46, 'BASE ' + TeamName[K], C_TEAM + K);
    End;
  { zones de domination }
  If GMode = GM_DOM Then
    For K := 0 To ZnN - 1 Do
    Begin
      Cx := ZnX[K] - VX0; Cy := ZnY[K] - VY0;
      If (Cx < -90) Or (Cy < -90) Or (Cx > BW + 90) Or (Cy > BH + 90) Then Continue;
      If ZnOwn[K] >= 0 Then C := C_TEAM + ZnOwn[K] Else C := C_ZONE;
      For X := -72 To 72 Do
        If (X + Tick) Mod 6 < 3 Then
        Begin
          Pix(Cx + X, Cy - 72, C); Pix(Cx + X, Cy + 72, C); Pix(Cx - 72, Cy + X, C); Pix(Cx + 72, Cy + X, C);
        End;
      FbTextSh(Cx - 4, Cy - 8, Chr(65 + K), C, 1);
      If (ZnProg[K] > 0) And (ZnBy[K] >= 0) Then
      Begin
        W := ZnProg[K] * 60 Div 90;
        Rect(Cx - 30, Cy + 12, Cx + 30, Cy + 15, C_GRAY + 3);
        Rect(Cx - 30, Cy + 12, Cx - 30 + W, Cy + 15, C_TEAM + ZnBy[K]);
      End;
    End;
  { drapeaux }
  If GMode = GM_CTF Then
    For K := 0 To 1 Do
    Begin
      Cx := FlX[K] - VX0; Cy := FlY[K] - VY0;
      If (Cx < -20) Or (Cy < -30) Or (Cx > BW + 20) Or (Cy > BH + 30) Then Continue;
      If FlSt[K] = 1 Then Cy := Cy - 18;
      Rect(Cx, Cy - 14, Cx, Cy + 6, C_LTGRAY);
      FillTri(Cx + 1, Cy - 14, Cx + 1, Cy - 4, Cx + 12, Cy - 9 + (Tick Div 4) Mod 2, C_TEAM + K);
      If FlSt[K] = 0 Then Circle(Cx, Cy, 14, C_TEAM + 4 + K);
    End;
End;

Procedure DrawCapsules;
Var K, Sx, Sy, C, D : LongInt;
Begin
  For K := 0 To NBon - 1 Do
    If BOn[K] <> 0 Then
    Begin
      Sx := BX[K] - VX0; Sy := BY[K] - VY0;
      If (Sx < -8) Or (Sy < -8) Or (Sx > BW + 8) Or (Sy > BH + 8) Then Continue;
      C := C_CAPS + BK[K] * 2;
      Rect(Sx - 3, Sy - 5, Sx + 3, Sy + 5, C + 1);
      Rect(Sx - 5, Sy - 3, Sx + 5, Sy + 3, C + 1);
      Rect(Sx - 3, Sy - 4, Sx + 3, Sy + 4, C);
      Rect(Sx - 4, Sy - 3, Sx + 4, Sy + 3, C);
      D := (Tick + K * 5) Mod 24;
      If D < 12 Then Rect(Sx - 1, Sy - 2, Sx, Sy - 1, C_WHITE) Else Pix(Sx - 1, Sy - 2, C_WHITE);
      { halo qui bat : une capsule se voit de loin }
      Circle(Sx, Sy, 7 + D Div 8, C + 1);
    End;
End;

{ vaisseau en image (classe, angle) ; Mode 0 normal, 1 trame, 2 blanc }
Procedure DrawSprite(Cls, A, Sx, Sy, Mode : LongInt);
Var B, X, Y, C, Px, Py, D : LongInt;
Begin
  B := (Cls * NAngS + (((A + 32) Div 64) And (NAngS - 1))) * SprW * SprW;
  For Y := 0 To SprW - 1 Do
  Begin
    Py := Sy - 16 + Y;
    If (Py < 0) Or (Py >= BH) Then Continue;
    D := (BH - 1 - Py) * BW;
    For X := 0 To SprW - 1 Do
    Begin
      C := SprImg[B + Y * SprW + X];
      If C = 0 Then Continue;
      Px := Sx - 16 + X;
      If (Px < 0) Or (Px >= BW) Then Continue;
      If Mode = 1 Then
      Begin
        If ((X + Y + Tick) And 1) = 0 Then Continue;
      End
      Else If Mode = 2 Then C := C_WHITE
      Else If Mode = 3 Then
      Begin
        If ((X * 3 + Y * 5 + Tick) Mod 5) <> 0 Then Continue;
        C := C_GRAY + 9;
      End;
      Fb[D + Px] := C;
    End;
  End;
End;

Function Label_(I : LongInt) : String;
Begin
  Label_ := SName[I] + '(' + IStr(SScore[I]) + ')[' + IStr(SE[I] Div 100) + ']';
End;

Procedure DrawFlame(I, Sx, Sy : LongInt);
Var Bx, By, Px, Py, L, C, A : LongInt;
Begin
  A := SA[I];
  If SThr[I] = 3 Then
  Begin
    { propulsion inverse : deux bouffees a l'avant }
    Px := Sx + CosA(A) * 12 Div 1024; Py := Sy + SinA(A) * 12 Div 1024;
    Pix(Px - SinA(A) * 5 Div 1024, Py + CosA(A) * 5 Div 1024, C_FLAME2);
    Pix(Px + SinA(A) * 5 Div 1024, Py - CosA(A) * 5 Div 1024, C_FLAME2);
    Exit;
  End;
  If SThr[I] = 2 Then L := 16 + FxRnd(6) Else L := 8 + FxRnd(4);
  Bx := Sx - CosA(A) * 11 Div 1024; By := Sy - SinA(A) * 11 Div 1024;
  Px := Bx - CosA(A) * L Div 1024; Py := By - SinA(A) * L Div 1024;
  If SThr[I] = 2 Then C := C_PLASMA + 3 Else C := C_FLAME3;
  FillTri(Bx - SinA(A) * 4 Div 1024, By + CosA(A) * 4 Div 1024, Bx + SinA(A) * 4 Div 1024, By - CosA(A) * 4 Div 1024,
          Px, Py, C);
  L := L * 6 Div 10;
  Px := Bx - CosA(A) * L Div 1024; Py := By - SinA(A) * L Div 1024;
  If SThr[I] = 2 Then C := C_PLASMA Else C := C_FLAME1;
  FillTri(Bx - SinA(A) * 2 Div 1024, By + CosA(A) * 2 Div 1024, Bx + SinA(A) * 2 Div 1024, By - CosA(A) * 2 Div 1024,
          Px, Py, C);
End;

{ le vaisseau I est-il visible de la camera ? 0 non, 1 trame (allie
  camoufle), 2 oui }
Function SeeShip(I : LongInt) : LongInt;
Var D : LongInt;
Begin
  SeeShip := 2;
  If SCloak[I] = 0 Then Exit;
  If (I = Cam) Or ((Cam >= 0) And Not Enemy(Cam, I)) Then
  Begin
    SeeShip := 1;
    Exit;
  End;
  SeeShip := 0;
  If Cam >= 0 Then
  Begin
    D := AbsI(SX[I] - SX[Cam]) Div UP + AbsI(SY[I] - SY[Cam]) Div UP;
    If D < 46 Then SeeShip := 3;
  End;
End;

Procedure DrawShips;
Var I, Ox, Oy, V, Md, W : LongInt; S : String;
Begin
  For I := 0 To MaxShip - 1 Do
  Begin
    If SOn[I] <> SO_LIVE Then Continue;
    Ox := SX[I] Div UP - VX0; Oy := SY[I] Div UP - VY0;
    If (Ox < -60) Or (Oy < -40) Or (Ox > BW + 60) Or (Oy > BH + 40) Then Continue;
    V := SeeShip(I);
    If V = 0 Then Continue;
    If (SSpawnT[I] > 0) And ((Tick Div 3) Mod 2 = 0) And (V = 2) Then Continue;
    If (SThr[I] <> 0) And (V = 2) Then DrawFlame(I, Ox, Oy);
    Md := 0;
    If V = 1 Then Md := 1 Else If V = 3 Then Md := 3;
    If (SHurtT[I] > 0) And (SHurtT[I] Mod 2 = 1) And (Md = 0) Then Md := 2;
    DrawSprite(SCls[I], SA[I], Ox, Oy, Md);
    If (SShieldT[I] > 0) And ((SShieldT[I] > 60) Or ((Tick Div 3) Mod 2 = 0)) Then
    Begin
      Circle(Ox, Oy, 16, C_PLASMA + 4); Circle(Ox, Oy, 17, C_PLASMA + 8);
    End;
    If (SFlag[I] >= 0) And (SFlag[I] < 4) Then
    Begin
      Rect(Ox + 12, Oy - 22, Ox + 12, Oy - 10, C_LTGRAY);
      FillTri(Ox + 13, Oy - 22, Ox + 13, Oy - 15, Ox + 21, Oy - 18, C_TEAM + SFlag[I]);
    End;
    If V >= 2 Then
    Begin
      S := Label_(I);
      W := SmallW(S);
      FbSmallSh(Ox - W Div 2, Oy + 17, S, NameCol(I));
    End;
  End;
End;

Procedure DrawShots;
Var K, Sx, Sy, C, A, Ow : LongInt;
Begin
  For K := 0 To MaxShot - 1 Do
  Begin
    If PK[K] = 0 Then Continue;
    Sx := PX[K] Div UP - VX0; Sy := PY[K] Div UP - VY0;
    If (Sx < -30) Or (Sy < -30) Or (Sx > BW + 30) Or (Sy > BH + 30) Then Continue;
    Case PK[K] Of
      PK_BULLET :
        Begin
          If PL[K] >= 150 Then C := C_RED Else If PL[K] >= 125 Then C := C_YELLOW Else C := C_PLASMA + 6;
          { trainee de 7 points dans le sens oppose a la course, puis le noyau }
          A := AngOf(PVX[K], PVY[K]);
          DLine(Sx, Sy, Sx - CosA(A) * 7 Div 1024, Sy - SinA(A) * 7 Div 1024, C);
          Rect(Sx - 1, Sy - 1, Sx + 1, Sy + 1, C);
          Rect(Sx, Sy - 1, Sx + 1, Sy, C_WHITE);
        End;
      PK_TURRET :
        Begin
          Rect(Sx - 1, Sy - 1, Sx + 1, Sy + 1, C_BEAM3);
          Pix(Sx, Sy, C_BEAM2);
        End;
      PK_BOMB :
        Begin
          FDisc(Sx, Sy, 4, C_FIRE + 7 + (Tick Mod 3));
          FDisc(Sx, Sy, 2, C_FIRE + 2);
          Pix(Sx, Sy, C_WHITE);
        End;
      PK_MINE :
        Begin
          FDisc(Sx, Sy, 5, C_GRAY + 4);
          Circle(Sx, Sy, 5, C_GRAY + 9);
          Pix(Sx - 6, Sy, C_GRAY + 9); Pix(Sx + 6, Sy, C_GRAY + 9); Pix(Sx, Sy - 6, C_GRAY + 9); Pix(Sx, Sy + 6, C_GRAY + 9);
          If (PArm[K] = 0) And ((Tick + K) Mod 20 < 8) Then Rect(Sx - 1, Sy - 1, Sx + 1, Sy + 1, C_RED)
          Else Pix(Sx, Sy, C_DKRED);
        End;
      PK_MISSILE :
        Begin
          A := AngOf(PVX[K], PVY[K]);
          DLine(Sx, Sy, Sx - CosA(A) * 7 Div 1024, Sy - SinA(A) * 7 Div 1024, C_LTGRAY);
          Pix(Sx, Sy, C_RED);
          Pix(Sx - CosA(A) * 8 Div 1024, Sy - SinA(A) * 8 Div 1024, C_FIRE + 3);
        End;
      PK_SPECTRAL :
        Begin
          FDisc(Sx, Sy, 4, C_MAGENTA);
          Circle(Sx, Sy, 6 + (Tick Mod 3), C_CAPS + 8);
          Pix(Sx, Sy, C_WHITE);
        End;
      PK_DECOY :
        Begin
          Ow := POw[K];
          If (Ow >= 0) And (Ow < MaxShip) Then
          Begin
            DrawSprite(SCls[Ow], AngOf(PVX[K], PVY[K]), Sx, Sy, 0);
            FbSmallSh(Sx - SmallW(Label_(Ow)) Div 2, Sy + 17, Label_(Ow), NameCol(Ow));
          End;
        End;
    End;
  End;
End;

Procedure DrawFx;
Var K, Sx, Sy, C, R, F : LongInt;
Begin
  { boules de feu : elles gonflent vite puis s'eteignent (blanc, jaune,
    orange, rouge sombre) }
  For K := 0 To 15 Do
    If BlA[K] < BlT[K] Then
    Begin
      Sx := BlX[K] - VX0; Sy := BlY[K] - VY0;
      If (Sx < -BlR[K]) Or (Sy < -BlR[K]) Or (Sx > BW + BlR[K]) Or (Sy > BH + BlR[K]) Then Continue;
      If BlA[K] < 4 Then R := BlR[K] * (BlA[K] + 2) Div 6 Else R := BlR[K];
      F := BlA[K] * 10 Div BlT[K];
      FDisc(Sx, Sy, R, C_FIRE + MinI(15, 6 + F));
      If F < 8 Then FDisc(Sx, Sy, R * 2 Div 3, C_FIRE + MinI(15, 3 + F));
      If F < 5 Then FDisc(Sx, Sy, R Div 3, C_FIRE + F);
    End;
  For K := 0 To MaxPart - 1 Do
    If QT[K] > 0 Then
    Begin
      Sx := QX[K] Div UP - VX0; Sy := QY[K] Div UP - VY0;
      If (Sx < 0) Or (Sy < 0) Or (Sx >= BW) Or (Sy >= BH) Then Continue;
      C := QC[K];
      If (QT[K] < 6) And (C >= C_FIRE) And (C < C_FIRE + 12) Then C := C + 4;
      Fb[(BH - 1 - Sy) * BW + Sx] := C;
      If QT[K] > 14 Then Pix(Sx + 1, Sy, C);
    End;
  For K := 0 To MaxRing - 1 Do
    If RgT[K] > 0 Then
    Begin
      Sx := RgX[K] - VX0; Sy := RgY[K] - VY0;
      If (Sx < -RgR[K]) Or (Sy < -RgR[K]) Or (Sx > BW + RgR[K]) Or (Sy > BH + RgR[K]) Then Continue;
      Circle(Sx, Sy, RgR[K], RgC[K]);
    End;
End;

{ ---- l'Etoile OS2-Zero de la mort ---- }
Procedure DrawStar;
Var Cx, Cy, W, X, Y, C, Dx, Dy, Px, Py, K, Tx, Ty, Off, R, H, Lim, L : LongInt;
Begin
  If DsOn = 0 Then Exit;
  Cx := CenterX - VX0; Cy := CenterY - VY0;
  If (Cx < -DsBeamLen) Or (Cy < -DsBeamLen) Or (Cx > BW + DsBeamLen) Or (Cy > BH + DsBeamLen) Then Exit;
  W := 2 * DsR + 1;
  DishPos(Px, Py);
  Px := Px - VX0; Py := Py - VY0;
  If (Cx > -DsR) And (Cy > -DsR) And (Cx < BW + DsR) And (Cy < BH + DsR) Then
  Begin
    Lim := -DsR - 1;
    If DsSt = DS_BUILD Then Lim := DsR - (300 - DsT) * W Div 300;
    For Y := -DsR To DsR Do
    Begin
      If (Cy + Y < 0) Or (Cy + Y >= BH) Then Continue;
      For X := -DsR To DsR Do
      Begin
        C := DsImg[(Y + DsR) * W + X + DsR];
        If C = 0 Then Continue;
        If (Cx + X < 0) Or (Cx + X >= BW) Then Continue;
        If DsSt = DS_DEAD Then
        Begin
          { epave : morceaux epars, assombris }
          H := (((X + DsR) Div 11) * 7 + ((Y + DsR) Div 11) * 13) Mod 5;
          If H < 2 Then Continue;
          C := DimTab[C];
        End
        Else If DsSt = DS_BUILD Then
        Begin
          If Y < Lim Then
          Begin
            { echafaudage au-dessus de la partie reconstruite }
            If ((X + DsR) Mod 12 = 0) Or ((Y + DsR) Mod 12 = 0) Then C := C_YELLOW Else Continue;
          End;
        End
        Else If (DsSt = DS_CHARGE) Or (DsSt = DS_FIRE) Then
        Begin
          Dx := Cx + X - Px; Dy := Cy + Y - Py;
          R := Dx * Dx + Dy * Dy;
          If DsSt = DS_FIRE Then L := DsDishR Else L := DsDishR * (133 - DsT) Div 133;
          If (R < L * L) And ((DsSt = DS_FIRE) Or ((DsT Div 5) Mod 2 = 0)) Then
          Begin
            If R < (L * L) Div 3 Then C := C_BEAM1 Else C := C_DISHHOT;
          End;
        End;
        Fb[(BH - 1 - Cy - Y) * BW + Cx + X] := C;
      End;
    End;
    { tourelles }
    If (DsSt <> DS_DEAD) And (DsSt <> DS_BUILD) Then
      For K := 0 To DsTur - 1 Do
      Begin
        TurPos(K, Tx, Ty);
        Tx := Tx - VX0; Ty := Ty - VY0;
        If TrHP[K] > 0 Then
        Begin
          FDisc(Tx, Ty, 5, C_DS + 3);
          FDisc(Tx, Ty, 3, C_DS + 10);
          DLine(Tx, Ty, Tx + CosA(TrA[K]) * 8 Div 1024, Ty + SinA(TrA[K]) * 8 Div 1024, C_DS + 14);
          Pix(Tx, Ty, C_RED);
        End
        Else FDisc(Tx, Ty, 4, C_DS + 1);
      End;
    { points de structure }
    If ((DsSt = DS_IDLE) Or (DsSt = DS_CHARGE) Or (DsSt = DS_FIRE)) And (DsHP < 2500) Then
    Begin
      Rect(Cx - 40, Cy - DsR - 12, Cx + 40, Cy - DsR - 9, C_GRAY + 3);
      Rect(Cx - 40, Cy - DsR - 12, Cx - 40 + DsHP * 80 Div 2500, Cy - DsR - 9, C_RED);
    End;
    If DsSt = DS_BUILD Then
      FbCenter(Cx, Cy - DsR - 22, 'Reconstruction ' + IStr((300 - DsT) * 100 Div 300) + ' %', C_YELLOW, 1);
  End;
  { le rayon }
  If DsSt = DS_FIRE Then
    { 29 points de large, comme la bande qui detruit (16 points de chaque
      cote) : coeur blanc, vert vif, halo vert sombre qui scintille ; chaque
      trait est double d'un point pour ne pas laisser de trous en biais }
    For Off := -14 To 14 Do
    Begin
      If AbsI(Off) <= 3 Then C := C_BEAM1 Else If AbsI(Off) <= 8 Then C := C_BEAM2 Else C := C_BEAM3;
      If (AbsI(Off) >= 12) And ((Tick + Off) Mod 2 = 0) Then Continue;
      X := Px - SinA(DsBeamA) * Off Div 1024; Y := Py + CosA(DsBeamA) * Off Div 1024;
      DLine(X, Y, X + CosA(DsBeamA) * DsBeamLen Div 1024, Y + SinA(DsBeamA) * DsBeamLen Div 1024, C);
      DLine(X + 1, Y, X + 1 + CosA(DsBeamA) * DsBeamLen Div 1024, Y + SinA(DsBeamA) * DsBeamLen Div 1024, C);
    End;
End;

{ la vue entiere }
Procedure DrawWorld;
Begin
  If (Cam >= 0) And (SOn[Cam] <> SO_NONE) Then
  Begin
    ViewX := SX[Cam] Div UP; ViewY := SY[Cam] Div UP;
  End;
  VX0 := ViewX - BW Div 2; VY0 := ViewY - BH Div 2;
  DrawBack;
  DrawZones;
  DrawTiles;
  DrawStar;
  DrawCapsules;
  DrawShots;
  DrawShips;
  DrawFx;
End;

{ ==================================================================== }
{ Tableau de bord (HUD), minicarte, carte generale, classement          }
{ ==================================================================== }

Var
  ChatOn, ItemSel, ShowRank, ShowMap : LongInt;
  ChatTxt : String[60];
  Order : Array[0..MaxShip - 1] Of LongInt;
  NOrder : LongInt;

{ vaisseaux en jeu tries par pointage }
Procedure SortShips;
Var I, J, T : LongInt;
Begin
  NOrder := 0;
  For I := 0 To MaxShip - 1 Do
    If SOn[I] <> SO_NONE Then
    Begin
      Order[NOrder] := I;
      Inc(NOrder);
    End;
  For I := 1 To NOrder - 1 Do
  Begin
    J := I;
    While (J > 0) And (SScore[Order[J]] > SScore[Order[J - 1]]) Do
    Begin
      T := Order[J]; Order[J] := Order[J - 1]; Order[J - 1] := T;
      Dec(J);
    End;
  End;
End;

{ petites icones des objets (12 x 12), N = 11 onde, 12 mines }
Procedure ItemIcon(N, X, Y : LongInt; On : Boolean);
Var C, K : LongInt;
Begin
  Rect(X, Y, X + 11, Y + 11, C_ICONBG);
  Frame1(X, Y, X + 11, Y + 11, C_HUDLN);
  Case N Of
    IT_SHIELD : Begin Circle(X + 6, Y + 6, 4, C_PLASMA + 4); Circle(X + 6, Y + 6, 3, C_PLASMA + 2); End;
    IT_CLOAK : Begin FDisc(X + 6, Y + 5, 3, C_GRAY + 10); Rect(X + 3, Y + 5, X + 9, Y + 9, C_GRAY + 10);
                 Pix(X + 4, Y + 10, C_GRAY + 10); Pix(X + 8, Y + 10, C_GRAY + 10); Pix(X + 5, Y + 5, C_BLACK);
                 Pix(X + 7, Y + 5, C_BLACK); End;
    IT_STEALTH : Begin Circle(X + 6, Y + 6, 4, C_GRN + 10); DLine(X + 2, Y + 10, X + 10, Y + 2, C_RED); End;
    IT_DECOY : Begin FillTri(X + 6, Y + 2, X + 2, Y + 10, X + 10, Y + 10, C_SHIP + 6); Pix(X + 6, Y + 6, C_COCK); End;
    IT_TELE : Begin Circle(X + 6, Y + 6, 4, C_MAGENTA); Circle(X + 6, Y + 6, 2, C_CAPS + 8); Pix(X + 6, Y + 6, C_WHITE); End;
    IT_PORTAL : Begin Circle(X + 4, Y + 6, 2, C_PORT2); Circle(X + 8, Y + 6, 2, C_PORT1); End;
    IT_WALL : Begin Rect(X + 2, Y + 3, X + 9, Y + 9, C_FIRE + 10); HLine(X + 2, X + 9, Y + 6, C_FIRE + 13);
                Pix(X + 5, Y + 4, C_FIRE + 13); Pix(X + 7, Y + 8, C_FIRE + 13); End;
    IT_REPAIR : Begin Rect(X + 5, Y + 2, X + 6, Y + 9, C_GREEN); Rect(X + 2, Y + 5, X + 9, Y + 6, C_GREEN); End;
    IT_BURST : For K := 0 To 7 Do DLine(X + 6, Y + 6, X + 6 + CosA(K * 512) * 4 Div 1024, Y + 6 + SinA(K * 512) * 4 Div 1024, C_YELLOW);
    IT_MISSILE : Begin DLine(X + 2, Y + 9, X + 9, Y + 2, C_LTGRAY); Pix(X + 9, Y + 2, C_RED); Pix(X + 2, Y + 9, C_FIRE + 3); End;
    IT_SPECTRAL : Begin FDisc(X + 6, Y + 6, 3, C_MAGENTA); Pix(X + 6, Y + 6, C_WHITE); End;
    11 : Begin Circle(X + 6, Y + 6, 2, C_WHITE); Circle(X + 6, Y + 6, 4, C_PLASMA + 3); End;
    12 : Begin FDisc(X + 6, Y + 6, 3, C_GRAY + 7); Pix(X + 6, Y + 6, C_RED); Pix(X + 6, Y + 1, C_GRAY + 9);
           Pix(X + 6, Y + 11, C_GRAY + 9); Pix(X + 1, Y + 6, C_GRAY + 9); Pix(X + 11, Y + 6, C_GRAY + 9); End;
  End;
  If Not On Then Dim(X + 1, Y + 1, X + 10, Y + 10);
End;

Function GunName(I : LongInt) : String;
Begin
  Case SGun[I] Of
    1 : GunName := 'Laser';
    2 : GunName := 'Double';
  Else
    GunName := 'Multiple';
  End;
End;

Procedure DrawEnergy(I : LongInt);
Var X0, E, Em, N, K, C, Sp, Mx : LongInt; S : String;
Begin
  X0 := BW - 152;
  Dim(X0, 2, BW - 3, 86);
  Frame1(X0, 2, BW - 3, 86, C_HUDLN);
  E := SE[I] Div 100; Em := MaxI(1, SEMax[I] Div 100);
  If E < 0 Then E := 0;
  If E * 100 > Em * 50 Then C := C_GREEN Else If E * 100 > Em * 25 Then C := C_YELLOW Else C := C_RED;
  FbSmall(X0 + 5, 5, Chr(144) + 'NERGIE', C_LTGRAY);
  FbSmall(X0 + 5, 15, '/ ' + IStr(Em), C_GRAY + 9);
  S := IStr(E);
  If Not ((C = C_RED) And ((Tick Div 6) Mod 2 = 0) And (E * 100 < Em * 15)) Then FbTextSh(BW - 8 - Length(S) * 16, 4, S, C, 2);
  { barre de 20 segments }
  N := E * 20 Div Em;
  For K := 0 To 19 Do
  Begin
    If K >= N Then C := C_GRAY + 3
    Else If K < 4 Then C := C_RED
    Else If K < 9 Then C := C_YELLOW
    Else C := C_GREEN;
    Rect(X0 + 5 + K * 7, 41, X0 + 9 + K * 7, 47, C);
  End;
  { vitesse }
  Sp := ISqrt(SVX[I] * SVX[I] + SVY[I] * SVY[I]);
  Mx := MaxI(1, MaxSpd(I) * 3 Div 2);
  FbSmall(X0 + 5, 52, 'Vitesse ' + IStr(Sp * 33 Div UP), C_LTGRAY);
  N := Sp * 10 Div Mx;
  For K := 0 To 9 Do
  Begin
    If K < N Then C := C_CYAN Else C := C_GRAY + 3;
    Rect(X0 + 84 + K * 6, 53, X0 + 88 + K * 6, 59, C);
  End;
  If SBurn[I] <> 0 Then FbSmall(X0 + 5, 63, 'POSTCOMBUSTION', C_ORANGE)
  Else FbSmall(X0 + 5, 63, 'Postcombustion', C_GRAY + 6);
  FbSmall(X0 + 5, 74, GunName(I) + ' ' + IStr(SGunL[I]) + '  Bombe ' + IStr(SBombL[I]), C_LTGRAY);
End;

Procedure DrawItems(I : LongInt);
Var X0, Y, N, K, C : LongInt; S : String; On : Boolean;
Begin
  X0 := BW - 66;
  Dim(X0, 90, BW - 3, 90 + 13 * 14 + 3);
  For N := 0 To 12 Do
  Begin
    Y := 92 + N * 14;
    If N < NIt Then
    Begin
      K := SIt[I * NIt + N];
      S := IStr(K);
      On := K > 0;
      If (N = IT_CLOAK) Or (N = IT_STEALTH) Then
      Begin
        If N = IT_CLOAK Then C := AB_CLOAK Else C := AB_STEALTH;
        If (SAb[I] And C) <> 0 Then
        Begin
          On := True;
          If ((N = IT_CLOAK) And (SCloak[I] <> 0)) Or ((N = IT_STEALTH) And (SStealth[I] <> 0)) Then S := 'ON' Else S := 'pr'#136't';
        End
        Else
        Begin
          On := False; S := '-';
        End;
      End;
      FbSmall(X0 + 2, Y + 2, ItKey[N], C_GRAY + 9);
    End
    Else If N = 11 Then
    Begin
      S := IStr(SRepels[I]); On := SRepels[I] > 0;
      FbSmall(X0 + 2, Y + 2, 'Q', C_GRAY + 9);
    End
    Else
    Begin
      K := MaxI(0, ClsMines[SCls[I]] - ActiveMines(I));
      S := IStr(K); On := K > 0;
      FbSmall(X0 + 2, Y + 2, 'M', C_GRAY + 9);
    End;
    ItemIcon(N, X0 + 11, Y, On);
    If On Then C := C_LTGRAY Else C := C_GRAY + 6;
    FbSmall(X0 + 27, Y + 2, S, C);
    If (N = ItemSel) And (PadReady) Then Frame1(X0 + 10, Y - 1, X0 + 23, Y + 12, C_SEL);
  End;
End;

{ liste des joueurs et scores des equipes (a gauche) }
Procedure DrawList;
Var Y, K, I, T, N, H, C : LongInt; S : String;
Begin
  SortShips;
  N := MinI(NOrder, 16);
  H := 14;
  If (GMode = GM_TEAMS) Or (GMode = GM_CTF) Or (GMode = GM_DOM) Then H := H + NTeams * 10;
  If (GMode = GM_SURV) Or (GMode = GM_DUEL) Then H := H + 10;
  H := H + N * 11 + 4;
  Dim(2, 2, 150, 2 + H);
  Frame1(2, 2, 150, 2 + H, C_HUDLN);
  FbSmall(6, 5, ModeName[GMode], C_WHITE);
  Y := 17;
  Case GMode Of
    GM_TEAMS, GM_CTF, GM_DOM :
      For T := 0 To NTeams - 1 Do
      Begin
        If GMode = GM_TEAMS Then S := IStr(TeamKills[T]) + ' / ' + IStr(TeamGoal)
        Else If GMode = GM_CTF Then S := IStr(TeamPts[T]) + ' / ' + IStr(CtfGoal)
        Else S := IStr(TeamPts[T]) + ' / ' + IStr(DomGoal);
        FbSmall(6, Y, Chr(144) + 'quipe ' + TeamName[T], C_TEAM + T);
        FbSmall(146 - SmallW(S), Y, S, C_TEAM + T);
        Y := Y + 10;
      End;
    GM_SURV :
      Begin
        FbSmall(6, Y, 'Vague ' + IStr(Wave), C_ORANGE);
        Y := Y + 10;
      End;
    GM_DUEL :
      Begin
        S := '';
        For K := 0 To MaxShip - 1 Do
          If SOn[K] <> SO_NONE Then
          Begin
            If S <> '' Then S := S + ' - ';
            S := S + IStr(SDuelW[K]);
          End;
        FbSmall(6, Y, 'Manches ' + S + ' (' + IStr(DuelGoal) + ')', C_ORANGE);
        Y := Y + 10;
      End;
  End;
  For K := 0 To N - 1 Do
  Begin
    I := Order[K];
    For T := 0 To 99 Do
      If MiniIc[SCls[I] * 100 + T] <> 0 Then Pix(6 + T Mod 10, Y + T Div 10, MiniIc[SCls[I] * 100 + T]);
    C := NameCol(I);
    If SOn[I] <> SO_LIVE Then C := C_GRAY + 7;
    S := SName[I];
    FbSmall(19, Y + 1, S, C);
    { robot : un petit point gris apres le nom }
    If SPilot[I] = PI_BOT Then Rect(19 + SmallW(S) + 2, Y + 5, 19 + SmallW(S) + 3, Y + 6, C_GRAY + 8);
    S := IStr(SScore[I]);
    FbSmall(146 - SmallW(S), Y + 1, S, C);
    If I = Cam Then Frame1(4, Y - 1, 148, Y + 10, C_HUDLN);
    Y := Y + 11;
  End;
End;

{ journal des destructions (en haut au centre) }
Procedure DrawKills;
Var K, Y, W, X : LongInt; Mid : String;
Begin
  Y := 4;
  For K := 0 To NKill - 1 Do
    If KlT[K] > 0 Then
    Begin
      If KlB[K] = '' Then Mid := ' s''est autod'#130'truit'
      Else Mid := ' a d'#130'truit ';
      W := SmallW(KlA[K]) + SmallW(Mid) + SmallW(KlB[K]);
      X := BW Div 2 - W Div 2;
      FbSmallSh(X, Y, KlA[K], KlCA[K]);
      X := X + SmallW(KlA[K]);
      FbSmallSh(X, Y, Mid, C_GRAY + 11);
      X := X + SmallW(Mid);
      If KlB[K] <> '' Then FbSmallSh(X, Y, KlB[K], KlCB[K]);
      Y := Y + 10;
    End;
End;

{ discussion (en bas a gauche) }
Procedure DrawChat;
Var K, Y : LongInt;
Begin
  Y := BH - 12;
  If ChatOn <> 0 Then
  Begin
    Dim(2, Y - 2, 420, Y + 9);
    If (Tick Div 8) Mod 2 = 0 Then FbSmall(5, Y, PlayerName + '> ' + ChatTxt + '_', C_WHITE)
    Else FbSmall(5, Y, PlayerName + '> ' + ChatTxt, C_WHITE);
    Y := Y - 11;
  End;
  For K := 0 To NChat - 1 Do
    If (ChT[K] > 0) Or (ChatOn <> 0) Then
      If ChTx[K] <> '' Then
      Begin
        FbSmallSh(5, Y, ChTx[K], ChC[K]);
        Y := Y - 10;
      End;
End;

Function RadarSees(I : LongInt) : Boolean;
Var D : LongInt;
Begin
  RadarSees := True;
  If (Cam < 0) Or (I = Cam) Or Not Enemy(Cam, I) Then Exit;
  RadarSees := False;
  If SCloak[I] <> 0 Then Exit;
  D := AbsI(SX[I] - SX[Cam]) Div UP + AbsI(SY[I] - SY[Cam]) Div UP;
  If SStealth[I] <> 0 Then
  Begin
    RadarSees := D < 160;
    Exit;
  End;
  RadarSees := (D < 900) Or ((SAb[Cam] And AB_RADAR) <> 0);
End;

{ image d'une carte reduite a S x S (S = 100 : minicarte, 300 : carte
  generale) }
Procedure MakeMapImg(Img, S : LongInt);
Var X, Y, Tx, Ty, V, C : LongInt;
Begin
  For Y := 0 To S - 1 Do
    For X := 0 To S - 1 Do
    Begin
      Tx := X * MW Div S; Ty := Y * MH Div S;
      V := TileAt(Tx, Ty);
      If (V = T_WALL) Or (V = T_ROCK) Then C := C_GRN + 7
      Else If V = T_DOOR Then C := C_DOOR2
      Else If V = T_PORTAL Then C := C_PORT2
      Else
      Begin
        V := TileAt(Tx + 1, Ty);
        If S < 200 Then
        Begin
          If (V = T_WALL) Or (V = T_ROCK) Then C := C_GRN + 4 Else C := 0;
        End
        Else C := 0;
      End;
      WrB(Img + Y * S + X, C);
    End;
End;

{ objets sur une carte reduite : X0, Y0 coin, S taille }
Procedure MapMarks(X0, Y0, S : LongInt; Big : Boolean);
Var I, X, Y, C, K : LongInt;
Begin
  If DsOn <> 0 Then
  Begin
    X := X0 + CenterX * S Div WorldW; Y := Y0 + CenterY * S Div WorldH;
    If DsSt = DS_DEAD Then C := C_GRAY + 5 Else C := C_GRAY + 11;
    FDisc(X, Y, MaxI(2, DsR * S Div WorldW), C);
  End;
  If Big Then
    For K := 0 To NBon - 1 Do
      If BOn[K] <> 0 Then Pix(X0 + BX[K] * S Div WorldW, Y0 + BY[K] * S Div WorldH, C_CAPS + BK[K] * 2);
  If GMode = GM_CTF Then
    For K := 0 To 1 Do
      Rect(X0 + FlX[K] * S Div WorldW - 1, Y0 + FlY[K] * S Div WorldH - 2, X0 + FlX[K] * S Div WorldW + 1,
           Y0 + FlY[K] * S Div WorldH, C_TEAM + K);
  If GMode = GM_DOM Then
    For K := 0 To ZnN - 1 Do
    Begin
      If ZnOwn[K] >= 0 Then C := C_TEAM + ZnOwn[K] Else C := C_ZONE;
      X := X0 + ZnX[K] * S Div WorldW; Y := Y0 + ZnY[K] * S Div WorldH;
      Frame1(X - 3, Y - 3, X + 3, Y + 3, C);
    End;
  For I := 0 To MaxShip - 1 Do
    If (SOn[I] = SO_LIVE) And RadarSees(I) Then
    Begin
      X := X0 + SX[I] Div UP * S Div WorldW; Y := Y0 + SY[I] Div UP * S Div WorldH;
      If I = Cam Then
      Begin
        If (Tick Div 5) Mod 2 = 0 Then C := C_WHITE Else C := C_YELLOW;
      End
      Else If Not Enemy(Cam, I) Then C := NameCol(I)
      Else If STeam[I] >= 0 Then C := C_TEAM + STeam[I]
      Else C := C_RED;
      Rect(X - 1, Y - 1, X + 1, Y + 1, C);
      If Big And (I <> Cam) Then FbSmall(X + 3, Y - 3, SName[I], C);
    End;
End;

Procedure DrawRadar;
Var X0, Y0, X, Y, C, Vx, Vy : LongInt;
Begin
  If RadarMap <> DuelMap Then
  Begin
    MakeMapImg(LongInt(@RadarImg), 100);
    RadarMap := DuelMap;
  End;
  X0 := BW - 106; Y0 := BH - 106;
  Rect(X0 - 2, Y0 - 2, X0 + 101, Y0 + 101, C_BLACK);
  Frame1(X0 - 3, Y0 - 3, X0 + 102, Y0 + 102, C_HUDLN);
  For Y := 0 To 99 Do
    For X := 0 To 99 Do
    Begin
      C := RadarImg[Y * 100 + X];
      If C <> 0 Then Fb[(BH - 1 - Y0 - Y) * BW + X0 + X] := C;
    End;
  { la vue }
  Vx := X0 + VX0 * 100 Div WorldW; Vy := Y0 + VY0 * 100 Div WorldH;
  Frame1(MaxI(X0, Vx), MaxI(Y0, Vy), MinI(X0 + 99, Vx + BW * 100 Div WorldW), MinI(Y0 + 99, Vy + BH * 100 Div WorldH),
         C_GRN + 15);
  MapMarks(X0, Y0, 100, False);
End;

Procedure DrawBigMap;
Var X0, Y0, X, Y, C : LongInt;
Begin
  If BigMap <> DuelMap Then
  Begin
    MakeMapImg(LongInt(@BigImg), 300);
    BigMap := DuelMap;
  End;
  X0 := BW Div 2 - 150; Y0 := BH Div 2 - 150 + 4;
  Rect(X0 - 4, Y0 - 18, X0 + 303, Y0 + 303, C_BLACK);
  Frame1(X0 - 5, Y0 - 19, X0 + 304, Y0 + 304, C_HUDLN);
  FbSmall(X0, Y0 - 14, 'Carte g'#130'n'#130'rale (Alt)', C_GRN + 15);
  For Y := 0 To 299 Do
    For X := 0 To 299 Do
    Begin
      C := BigImg[Y * 300 + X];
      If C <> 0 Then Fb[(BH - 1 - Y0 - Y) * BW + X0 + X] := C;
    End;
  If SafeOn <> 0 Then
    For C := 0 To 3 Do
      Frame1(X0 + SafeX1[C] * 300 Div WorldW, Y0 + SafeY1[C] * 300 Div WorldH, X0 + SafeX2[C] * 300 Div WorldW,
             Y0 + SafeY2[C] * 300 Div WorldH, C_SAFE);
  MapMarks(X0, Y0, 300, True);
End;

Function Ratio(K, D : LongInt) : String;
Var R : LongInt;
Begin
  R := K * 10 Div MaxI(1, D);
  Ratio := IStr(R Div 10) + ',' + IStr(R Mod 10);
End;

Function MinSec(Ms : LongInt) : String;
Var S : LongInt; T : String;
Begin
  S := Ms Div 1000;
  T := IStr(S Mod 60);
  If Length(T) < 2 Then T := '0' + T;
  MinSec := IStr(S Div 60) + ':' + T;
End;

Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  PadR := Copy(S, 1, N);
End;

{ classement (Espace, fin de partie) }
Procedure DrawRank(Title : String);
Var X0, Y0, H, K, I, C, Y : LongInt; S : String;
Begin
  SortShips;
  H := 52 + NOrder * 16;
  X0 := BW Div 2 - 252; Y0 := MaxI(20, BH Div 2 - H Div 2);
  Dim(X0, Y0, X0 + 504, Y0 + H);
  Frame1(X0, Y0, X0 + 504, Y0 + H, C_HUDLN);
  FbCenter(BW Div 2, Y0 + 6, Title, C_WHITE, 1);
  S := PadR('Pilote', 15) + PadR(Chr(144) + 'quipe', 7) + PadL('Score', 6) + PadL('Vict', 5) + PadL('Destr', 6) +
       PadL('D'#130'c'#138's', 6) + PadL('Ratio', 6) + PadL('Temps', 7);
  FbText(X0 + 8, Y0 + 28, S, C_GRAY + 10, 1);
  Y := Y0 + 46;
  For K := 0 To NOrder - 1 Do
  Begin
    I := Order[K];
    If STeam[I] >= 0 Then S := TeamName[STeam[I] Mod 4] Else S := '-';
    S := PadR(SName[I], 15) + PadR(S, 7) + PadL(IStr(SScore[I]), 6) + PadL(IStr(SWins[I]), 5) + PadL(IStr(SKills[I]), 6) +
         PadL(IStr(SDeaths[I]), 6) + PadL(Ratio(SKills[I], SDeaths[I]), 6) + PadL(MinSec(SPlayMs[I]), 7);
    C := NameCol(I);
    If I = Cam Then Rect(X0 + 4, Y - 1, X0 + 500, Y + 15, C_NAVY);
    FbText(X0 + 8, Y, S, C, 1);
    Y := Y + 16;
  End;
End;

Procedure DrawHud;
Var S : String; C : LongInt;
Begin
  If (Cam >= 0) And (SOn[Cam] <> SO_NONE) Then
  Begin
    DrawEnergy(Cam);
    DrawItems(Cam);
  End;
  DrawList;
  DrawKills;
  DrawChat;
  DrawRadar;
  If BannerT > 0 Then FbCenter(BW Div 2, 104, Banner, BannerC, 1);
  If (ItemMsgT > 0) And (Cam = MyShip) Then FbCenter(BW Div 2, 124, ItemMsg, C_LTGRAY, 1);
  If (Cam >= 0) And (Cam = MyShip) And (GameOver = 0) Then
  Begin
    If SOn[Cam] = SO_DEAD Then
    Begin
      If GMode = GM_DUEL Then S := 'Manche perdue...'
      Else S := 'D'#130'truit ! R'#130'apparition dans ' + IStr((SRespT[Cam] * StepMs + 999) Div 1000) + ' s';
      FbCenter(BW Div 2, BH Div 2 + 30, S, C_ORANGE, 1);
    End
    Else If SOn[Cam] = SO_SPEC Then
      FbCenter(BW Div 2, BH Div 2 + 30, #144'limin'#130' : vous regardez la fin de la partie.', C_ORANGE, 1);
  End;
  If DemoOn <> 0 Then
  Begin
    C := C_YELLOW;
    If (Tick Div 20) Mod 2 = 0 Then C := C_ORANGE;
    FbCenter(BW Div 2, BH - 40, 'D'#130'monstration - Entr'#130'e : jouer', C, 1);
  End;
  If ShowMap <> 0 Then DrawBigMap;
  If ShowRank <> 0 Then DrawRank('Classement');
  If (Paused <> 0) And (ShowRank = 0) And (ShowMap = 0) Then FbCenter(BW Div 2, BH Div 2 - 40, 'PAUSE', C_WHITE, 3);
End;

{ ==================================================================== }
{ Ecrans : accueil (choix du vaisseau), fiches, fin de partie           }
{ ==================================================================== }

Const
  ClsRole : Array[0..NCls - 1] Of String[24] = ('Chasseur polyvalent', 'Intercepteur rapide', 'Vaisseau furtif',
    'Bombardier lourd', 'Vaisseau d'#130'fensif', 'Saboteur et espion', 'Vaisseau d''assaut', 'Poseur de mines');
  Slogan = 'ZeroSpace - L''espace est sans limites, la survie ne l''est pas.';

Var
  InfoPage, InfoBack, WelT : LongInt;

Procedure BlitIcon(Cls, X0, Y0 : LongInt);
Var X, Y, B : LongInt;
Begin
  B := Cls * IconW * IconW;
  For Y := 0 To IconW - 1 Do
    For X := 0 To IconW - 1 Do Pix(X0 + X, Y0 + Y, IconImg[B + Y * IconW + X]);
  Frame1(X0 - 1, Y0 - 1, X0 + IconW, Y0 + IconW, C_HUDLN);
End;

{ jauge de 5 traits arrondis }
Procedure Gauge(X, Y, N, C : LongInt);
Var K, Cc : LongInt;
Begin
  For K := 0 To 4 Do
  Begin
    If K < N Then Cc := C Else Cc := C_GAUGE0;
    Rect(X + K * 12 + 1, Y, X + K * 12 + 8, Y + 5, Cc);
    Rect(X + K * 12, Y + 1, X + K * 12 + 9, Y + 4, Cc);
  End;
End;

Procedure ShipGauges(Cls, X, Y, Lw, Dy : LongInt);
Var C : LongInt;
Begin
  C := C_SHIP + Cls * 8 + 5;
  FbSmall(X, Y, 'Vitesse', C_LTGRAY); Gauge(X + Lw, Y, ClsSpd[Cls], C);
  FbSmall(X, Y + Dy, 'Armement', C_LTGRAY); Gauge(X + Lw, Y + Dy, ClsArm[Cls], C);
  FbSmall(X, Y + 2 * Dy, 'R'#130'sistance', C_LTGRAY); Gauge(X + Lw, Y + 2 * Dy, ClsRes[Cls], C);
End;

Procedure Card(Cls, X, Y : LongInt; Sel : Boolean);
Var S, A, B : String; P : LongInt;
Begin
  Rect(X, Y, X + 141, Y + 111, C_HUDBG);
  Frame1(X, Y, X + 141, Y + 111, C_HUDLN);
  If Sel Then
  Begin
    Frame1(X - 1, Y - 1, X + 142, Y + 112, C_SEL);
    If (WelT Div 10) Mod 2 = 0 Then Frame1(X - 2, Y - 2, X + 143, Y + 113, C_SEL);
  End;
  BlitIcon(Cls, X + 4, Y + 4);
  { un nom de plus de 9 lettres (Interceptor) : lettres serrees }
  If Length(ClsName[Cls]) <= 9 Then FbText(X + 64, Y + 6, ClsName[Cls], C_SHIP + Cls * 8 + 7, 1)
  Else FbText7(X + 62, Y + 6, ClsName[Cls], C_SHIP + Cls * 8 + 7);
  S := ClsRole[Cls];
  P := Pos(' ', S);
  If P > 0 Then
  Begin
    A := Copy(S, 1, P - 1); B := Copy(S, P + 1, 30);
  End
  Else
  Begin
    A := S; B := '';
  End;
  { un mot trop long pour la carte (Intercepteur) : lettres serrees }
  If SmallW(A) > 76 Then
  Begin
    For P := 1 To Length(A) Do FbSmall(X + 64 + (P - 1) * 6, Y + 26, A[P], C_GRAY + 11);
  End
  Else FbSmall(X + 64, Y + 26, A, C_GRAY + 11);
  FbSmall(X + 64, Y + 36, B, C_GRAY + 11);
  FbSmall(X + 128, Y + 48, IStr(Cls + 1), C_GRAY + 7);
  ShipGauges(Cls, X + 5, Y + 66, 74, 14);
End;

Procedure ArrowBox(X, Y : LongInt; S : String);
Begin
  Rect(X, Y, X + 13, Y + 15, C_PANEL);
  Bevel(X, Y, X + 13, Y + 15, C_WHITE, C_PDARK);
  FbText(X + 3, Y, S, C_BLACK, 1);
End;

Procedure DrawWelcome;
Var K, X, Y, C : LongInt; S : String;
Begin
  Inc(WelT);
  VX0 := WelT * 2; VY0 := WelT;
  DrawBack;
  { titre }
  X := BW Div 2 - 9 * 16;
  FbTextSh(X, 8, 'Zero', C_WHITE, 4);
  FbTextSh(X + 4 * 32, 8, 'Space', C_CYAN, 4);
  FbCenter(BW Div 2, 76, Slogan, C_LTGRAY, 1);
  For K := 0 To NCls - 1 Do Card(K, 16 + (K Mod 4) * 150, 98 + (K Div 4) * 118, K = PlayCls);
  { pilote, mode, robots }
  Y := 336;
  FbText(16, Y, 'Pilote', C_LTGRAY, 1);
  Rect(80, Y - 1, 290, Y + 16, C_WHITE);
  Bevel(79, Y - 2, 291, Y + 17, C_PDARK, C_PANEL);
  S := PlayerName;
  If (WelT Div 8) Mod 2 = 0 Then S := S + '_';
  FbText(84, Y, S, C_BLACK, 1);
  Y := 358;
  FbText(16, Y, 'Mode', C_LTGRAY, 1);
  ArrowBox(80, Y, '<'); ArrowBox(277, Y, '>');
  FbText(100, Y, ModeName[GMode], C_YELLOW, 1);
  Y := 378;
  FbText(16, Y, 'Robots', C_LTGRAY, 1);
  ArrowBox(80, Y, '<'); ArrowBox(277, Y, '>');
  If GMode = GM_DUEL Then S := '1 adversaire'
  Else If GMode = GM_SURV Then S := 'par vagues'
  Else S := IStr(NBots) + ', ' + LvlName[Diff];
  FbText(100, Y, S, C_YELLOW, 1);
  { touches }
  FbSmall(306, 338, 'Fl'#138'ches : vaisseau', C_GRAY + 10);
  FbSmall(306, 350, 'Tab : mode', C_GRAY + 10);
  FbSmall(306, 362, 'Lettres : nom du pilote', C_GRAY + 10);
  FbSmall(306, 374, 'F1 : aide', C_GRAY + 10);
  { bouton JOUER }
  C := C_PANEL;
  Rect(470, 340, 607, 388, C);
  Bevel(470, 340, 607, 388, C_WHITE, C_PDARK);
  Bevel(471, 341, 606, 387, C_WHITE, C_PDARK);
  FbText(499, 348, 'JOUER', C_BLACK, 2);
End;

{ clic dans l'accueil : rend 1 pour JOUER }
Function WelcomeClick(X, Y : LongInt) : LongInt;
Var K, Cx, Cy : LongInt;
Begin
  WelcomeClick := 0;
  For K := 0 To NCls - 1 Do
  Begin
    Cx := 16 + (K Mod 4) * 150; Cy := 98 + (K Div 4) * 118;
    If (X >= Cx) And (X <= Cx + 141) And (Y >= Cy) And (Y <= Cy + 111) Then
    Begin
      If PlayCls = K Then WelcomeClick := 2;
      PlayCls := K;
      PlaySnd(SN_ITEM);
      Exit;
    End;
  End;
  If (Y >= 358) And (Y <= 374) Then
  Begin
    If (X >= 80) And (X <= 93) Then GMode := (GMode + NModes - 1) Mod NModes;
    If (X >= 277) And (X <= 290) Then GMode := (GMode + 1) Mod NModes;
  End;
  If (Y >= 378) And (Y <= 394) Then
  Begin
    If (X >= 80) And (X <= 93) And (NBots > 0) Then Dec(NBots);
    If (X >= 277) And (X <= 290) And (NBots < MaxShip - 1) Then Inc(NBots);
  End;
  If (X >= 470) And (X <= 607) And (Y >= 340) And (Y <= 388) Then WelcomeClick := 1;
End;

{ ---- fiches : vaisseaux, etoile ---- }
Function ArmText(Cls : LongInt) : String;
Var S : String;
Begin
  Case ClsGun[Cls] Of
    1 : S := 'Laser';
    2 : S := 'Laser double';
  Else
    S := 'Laser multiple';
  End;
  S := S + ' ' + IStr(ClsGunL[Cls]) + ', bombes ' + IStr(ClsBombL[Cls]);
  If ClsBounce[Cls] > 0 Then S := S + ' rebond.';
  S := S + ', ' + IStr(ClsMines[Cls]) + ' mines';
  ArmText := S;
End;

Function AbText(Cls : LongInt) : String;
Var S : String;
Begin
  S := '';
  If (ClsAb[Cls] And AB_CLOAK) <> 0 Then S := S + 'camouflage ';
  If (ClsAb[Cls] And AB_STEALTH) <> 0 Then S := S + 'furtivit'#130' ';
  If (ClsAb[Cls] And AB_RADAR) <> 0 Then S := S + 'radar avanc'#130' ';
  If (ClsAb[Cls] And AB_ANTITP) <> 0 Then S := S + 'anti-t'#130'l'#130'portation ';
  If S = '' Then S := 'aucune capacit'#130' sp'#130'ciale';
  AbText := S;
End;

Procedure DrawShipsPage;
Var K, X, Y : LongInt;
Begin
  FillChar(Fb, SizeOf(Fb), C_HUDBG);
  FbCenter(BW Div 2, 2, 'Les huit vaisseaux de ZeroSpace', C_WHITE, 1);
  For K := 0 To NCls - 1 Do
  Begin
    X := 6 + (K Mod 2) * 310; Y := 22 + (K Div 2) * 93;
    Frame1(X, Y, X + 302, Y + 88, C_HUDLN);
    BlitIcon(K, X + 4, Y + 4);
    FbText(X + 68, Y + 2, ClsName[K], C_SHIP + K * 8 + 7, 1);
    FbSmall(X + 68 + Length(ClsName[K]) * 8 + 8, Y + 6, ClsRole[K], C_GRAY + 11);
    ShipGauges(K, X + 68, Y + 22, 76, 12);
    FbSmall(X + 6, Y + 66, ArmText(K), C_LTGRAY);
    FbSmall(X + 6, Y + 76, AbText(K), C_CYAN);
  End;
End;

Procedure DrawStarPage;
Var X, Y, C, W, Cx, Cy, K, Tx, Ty : LongInt;
Begin
  FillChar(Fb, SizeOf(Fb), C_BG);
  VX0 := 0; VY0 := 0;
  For K := 0 To 299 Do Pix(StX[K] Mod BW, StY[K] Mod BH, StC[K]);
  FbCenter(BW Div 2, 4, StarName, C_WHITE, 1);
  W := 2 * DsR + 1;
  Cx := 120; Cy := 150;
  For Y := -DsR To DsR Do
    For X := -DsR To DsR Do
    Begin
      C := DsImg[(Y + DsR) * W + X + DsR];
      If C <> 0 Then Pix(Cx + X, Cy + Y, C);
    End;
  For K := 0 To DsTur - 1 Do
  Begin
    TurPos(K, Tx, Ty);
    Tx := Tx - CenterX + Cx; Ty := Ty - CenterY + Cy;
    FDisc(Tx, Ty, 5, C_DS + 3); FDisc(Tx, Ty, 3, C_DS + 10); Pix(Tx, Ty, C_RED);
  End;
  Y := 34;
  FbText(232, Y, 'Une forteresse grise au centre de la carte', C_LTGRAY, 1); Inc(Y, 18);
  FbText(232, Y, '(modes Chaos, '#144'quipes et Survie).', C_LTGRAY, 1); Inc(Y, 26);
  FbText(232, Y, '- 6 tourelles tirent sur tous les camps.', C_LTGRAY, 1); Inc(Y, 18);
  FbText(232, Y, '- Avertissement : la parabole clignote', C_YELLOW, 1); Inc(Y, 18);
  FbText(232, Y, '  et un message annonce la charge.', C_YELLOW, 1); Inc(Y, 18);
  FbText(232, Y, '- Le rayon g'#130'ant balaie le secteur de', C_BEAM2, 1); Inc(Y, 18);
  FbText(232, Y, '  la parabole : il d'#130'truit tout.', C_BEAM2, 1); Inc(Y, 18);
  FbText(232, Y, '- Point faible : la parabole concave.', C_ORANGE, 1); Inc(Y, 18);
  FbText(232, Y, '  Tirez-y : +500 points et une grosse', C_ORANGE, 1); Inc(Y, 18);
  FbText(232, Y, '  explosion qui balaie les environs.', C_ORANGE, 1); Inc(Y, 18);
  FbText(232, Y, '- L'''#144'toile est reconstruite ensuite.', C_LTGRAY, 1); Inc(Y, 18);
  FbText(232, Y, '- Les zones s'#130'curis'#130'es ne prot'#138'gent', C_LTGRAY, 1); Inc(Y, 18);
  FbText(232, Y, '  pas du rayon.', C_LTGRAY, 1);
  FbText(24, 262, 'Parabole', C_DISHHOT, 1);
  DLine(80, 270, Cx + CosA(DsDishA) * DsDishD Div 1024, Cy + SinA(DsDishA) * DsDishD Div 1024, C_DISHHOT);
  FbCenter(BW Div 2, BH - 16, 'Entr'#130'e, '#144'chap ou clic : retour', C_GRAY + 9, 1);
End;

Procedure DrawOver;
Var S : String; C : LongInt;
Begin
  DrawWorld;
  If GameOver <> 0 Then
  Begin
    C := C_LTGRAY;
    If Winner >= 0 Then
    Begin
      If Winner = MyShip Then S := 'Victoire ! ' + SName[Winner] + ' remporte la partie.'
      Else S := SName[Winner] + ' remporte la partie.';
      C := NameCol(Winner);
    End
    Else If WinTeam >= 0 Then
    Begin
      S := 'L'''#130'quipe ' + TeamName[WinTeam Mod 4] + ' remporte la partie.';
      C := C_TEAM + (WinTeam Mod 4);
    End
    Else S := 'Partie termin'#130'e.';
  End
  Else S := 'Partie termin'#130'e.';
  DrawRank(S);
  FbCenter(BW Div 2, BH - 22, 'Entr'#130'e : rejouer    '#144'chap : accueil', C_YELLOW, 1);

End;

{ ==================================================================== }
{ Jeu en ligne : Serveur de jeux (GAMENET.DLL, GAMESRV, TCP 7700)        }
{ ==================================================================== }
{ L'hote (la place de l'hote du salon) fait toute la simulation ; il
  envoie tous les deux pas 'S' (vaisseaux, etoile, equipes, capsules par
  morceaux, murs, un nom), 'T' (projectiles), 'E' (evenements : explosions,
  sons, journal, bandeaux) et, a chaque joueur distant, 'P' (son inventaire).
  Les invites envoient 'I' (commandes, objet demande, vaisseau voulu, nom) et
  extrapolent les positions entre deux etats. Places : vaisseaux 0 a 5 ;
  les robots prennent les places 6 a 15. }

Var
  NetMod, FnLobby, FnSend, FnNext, FnNInfo, FnResult, FnNClose, FnPeer, FnChat : LongInt;
  NetH, NetHostSl, NetSlots, NetResSent, NetMode, NetInT, NetLastIn, NetCapB, NetNameI, NetGotS : LongInt;
  ItemSeq, NetIOut : LongInt;
  NetSeqIn : Array[0..MaxShip - 1] Of LongInt;
  NetBuf, RxB : Array[0..1023] Of Byte;
  NetInf : Array[0..8] Of LongInt;
  NetTwX, NetTwY : Array[0..15] Of LongInt;
  NetTwN : LongInt;
  NetPos : LongInt;

Procedure NetLoad;
Begin
  NetMod := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMENET'), LongInt(@NetMod)) <> 0 Then
  Begin
    NetMod := 0;
    Exit;
  End;
  FnLobby := ProcOf(NetMod, 'GNLOBBY'); FnSend := ProcOf(NetMod, 'GNSEND'); FnNext := ProcOf(NetMod, 'GNNEXT');
  FnNInfo := ProcOf(NetMod, 'GNINFO'); FnResult := ProcOf(NetMod, 'GNRESULT'); FnNClose := ProcOf(NetMod, 'GNCLOSE');
  FnPeer := ProcOf(NetMod, 'GNPEERNAME'); FnChat := ProcOf(NetMod, 'GNCHAT');
  If (FnLobby = 0) Or (FnSend = 0) Or (FnNext = 0) Or (FnNInfo = 0) Or (FnNClose = 0) Then NetMod := 0;
End;

{ ---- ecriture et lecture des trames ---- }
Procedure OB(V : LongInt);
Begin
  If NetPos < 1023 Then
  Begin
    NetBuf[NetPos] := V And 255;
    Inc(NetPos);
  End;
End;

Procedure OW(V : LongInt);
Begin
  OB(V); OB(V Shr 8);
End;

Procedure OL(V : LongInt);
Begin
  OW(V And $FFFF); OW((V Shr 16) And $FFFF);
End;

Function IB_(Var P : LongInt) : LongInt;
Begin
  IB_ := RxB[P];
  Inc(P);
End;

Function IW(Var P : LongInt) : LongInt;
Begin
  IW := RxB[P] Or (RxB[P + 1] Shl 8);
  P := P + 2;
End;

Function ISW(Var P : LongInt) : LongInt;
Begin
  ISW := S16(RxB[P] Or (RxB[P + 1] Shl 8));
  P := P + 2;
End;

Function IL(Var P : LongInt) : LongInt;
Begin
  IL := RxB[P] Or (RxB[P + 1] Shl 8) Or (RxB[P + 2] Shl 16) Or (RxB[P + 3] Shl 24);
  P := P + 4;
End;

Function SB(V : LongInt) : LongInt;
Begin
  V := V And 255;
  If V >= 128 Then V := V - 256;
  SB := V;
End;

Procedure NetSendTo(Dst : LongInt);
Begin
  If (NetOn = 0) Or (NetH = 0) Or (NetPos <= 0) Then Exit;
  Dummy := DllCall(FnSend, NetH, Dst, LongInt(@NetBuf), NetPos);
End;

{ ---- hote -> invites ---- }
Procedure EncodeS;
Var I, N, K, B, F : LongInt;
Begin
  NetPos := 0;
  OB(Ord('S')); OB(GMode); OB(NTeams); OL(Tick); OB(GameOver); OB(Winner + 1); OB(WinTeam + 1); OB(Paused);
  N := 0;
  For I := 0 To MaxShip - 1 Do If SOn[I] <> SO_NONE Then Inc(N);
  OB(N);
  For I := 0 To MaxShip - 1 Do
    If SOn[I] <> SO_NONE Then
    Begin
      OB(I); OB(SOn[I] Or (SPilot[I] Shl 4)); OB(SCls[I] Or ((STeam[I] + 1) Shl 4));
      OW(SX[I] Div 32); OW(SY[I] Div 32); OW(SVX[I]); OW(SVY[I]);
      OW(SA[I] Or (SThr[I] Shl 12));
      OW(MaxI(0, SE[I] Div 100)); OW(SEMax[I] Div 100); OW(SScore[I]);
      OB(SKills[I]); OB(SDeaths[I]); OB(SWins[I]);
      B := 0;
      If SCloak[I] <> 0 Then B := B Or 1;
      If SStealth[I] <> 0 Then B := B Or 2;
      If SShieldT[I] > 0 Then B := B Or 4;
      If SSpawnT[I] > 0 Then B := B Or 8;
      If SBurn[I] <> 0 Then B := B Or 16;
      If SHurtT[I] > 0 Then B := B Or 32;
      OB(B); OB(SFlag[I] + 1); OB(MinI(255, SRespT[I])); OB(SDuelW[I]); OW(SPlayMs[I] Div 1000); OB(SAb[I]);
      OB(SShieldT[I]);
    End;
  { etoile }
  OB(DsOn); OB(DsSt); OW(DsT); OW(DsHP); OW(DsBeamA);
  F := 0;
  For K := 0 To DsTur - 1 Do
  Begin
    If TrHP[K] > 0 Then F := F Or (1 Shl K);
  End;
  OB(F);
  For K := 0 To DsTur - 1 Do OB(TrA[K] Shr 4);
  { equipes, drapeaux, zones, vagues }
  For K := 0 To 3 Do
  Begin
    OW(TeamPts[K]); OB(TeamKills[K]);
  End;
  For K := 0 To 1 Do
  Begin
    OB(FlSt[K]); OW(FlX[K]); OW(FlY[K]);
  End;
  For K := 0 To 2 Do
  Begin
    OB(ZnOwn[K] + 1); OB(ZnProg[K]); OB(ZnBy[K] + 1);
  End;
  OB(Wave);
  { capsules : huit par trame }
  OB(NetCapB);
  For K := NetCapB To NetCapB + 7 Do
    If K < MaxBon Then
    Begin
      OB(BOn[K] Or (BK[K] Shl 1)); OW(BX[K]); OW(BY[K]);
    End
    Else
    Begin
      OB(0); OW(0); OW(0);
    End;
  NetCapB := NetCapB + 8;
  If NetCapB >= NBon Then NetCapB := 0;
  { murs temporaires }
  N := MinI(TwN, 16);
  OB(N);
  For K := 0 To N - 1 Do
  Begin
    OW(TwX[K]); OW(TwY[K]);
  End;
  { un nom }
  For K := 1 To MaxShip Do
  Begin
    NetNameI := (NetNameI + 1) Mod MaxShip;
    If SOn[NetNameI] <> SO_NONE Then Break;
  End;
  OB(NetNameI); OB(Length(SName[NetNameI]));
  For K := 1 To Length(SName[NetNameI]) Do OB(Ord(SName[NetNameI][K]));
  NetSendTo(255);
End;

Procedure EncodeT;
Var K, N, P0 : LongInt;
Begin
  NetPos := 0;
  OB(Ord('T'));
  P0 := NetPos;
  OB(0);
  N := 0;
  For K := 0 To MaxShot - 1 Do
    If (PK[K] <> 0) And (N < 125) Then
    Begin
      OB(PK[K] Or (Ord(PArm[K] > 0) Shl 4)); OB(POw[K] + 2);
      OW(PX[K] Div 32); OW(PY[K] Div 32);
      OB(Clamp(PVX[K] Div 32, -127, 127)); OB(Clamp(PVY[K] Div 32, -127, 127));
      Inc(N);
    End;
  NetBuf[P0] := N;
  NetSendTo(255);
End;

Procedure EncodeE;
Var K : LongInt;
Begin
  If EvLen <= 0 Then Exit;
  NetPos := 0;
  OB(Ord('E'));
  For K := 0 To EvLen - 1 Do OB(EvBuf[K]);
  EvLen := 0;
  NetSendTo(255);
End;

Procedure EncodeP(I : LongInt);
Var K : LongInt;
Begin
  NetPos := 0;
  OB(Ord('P'));
  For K := 0 To NIt - 1 Do OB(SIt[I * NIt + K]);
  OB(SRepels[I]); OB(SGun[I]); OB(SGunL[I]); OB(SBombL[I]); OB(SUpSpd[I]); OB(SUpRch[I]); OB(SUpEne[I]);
  NetSendTo(I);
End;

{ ---- invite : application de l'etat ---- }
Procedure ApplyS(N : LongInt);
Var P, I, K, M, B, Ns, L, Tx, Ty : LongInt; Seen : Array[0..MaxShip - 1] Of LongInt; S : String;
Begin
  P := 1;
  M := IB_(P);
  If M <> NetMode Then
  Begin
    GMode := M;
    SetupMode(M);
    NetMode := M;
    For K := 0 To MaxBon - 1 Do BOn[K] := 0;
    NetTwN := 0;
  End;
  NTeams := IB_(P); Tick := IL(P);
  K := IB_(P);
  If (K <> 0) And (GameOver = 0) Then OverT := 170;
  GameOver := K;
  Winner := IB_(P) - 1; WinTeam := IB_(P) - 1; Paused := IB_(P);
  For I := 0 To MaxShip - 1 Do Seen[I] := 0;
  Ns := IB_(P);
  For K := 1 To Ns Do
  Begin
    If P + 30 > N Then Exit;
    I := IB_(P) And (MaxShip - 1);
    Seen[I] := 1;
    B := IB_(P);
    SOn[I] := B And 15; SPilot[I] := (B Shr 4) And 15;
    B := IB_(P);
    SCls[I] := (B And 15) Mod NCls; STeam[I] := (B Shr 4) - 1;
    SX[I] := IW(P) * 32; SY[I] := IW(P) * 32; SVX[I] := ISW(P); SVY[I] := ISW(P);
    B := IW(P);
    SA[I] := B And (ANG - 1); SThr[I] := B Shr 12;
    SE[I] := IW(P) * 100; SEMax[I] := IW(P) * 100; SScore[I] := ISW(P);
    SKills[I] := IB_(P); SDeaths[I] := IB_(P); SWins[I] := IB_(P);
    B := IB_(P);
    SCloak[I] := B And 1; SStealth[I] := (B Shr 1) And 1;
    If (B And 8) <> 0 Then SSpawnT[I] := 2 Else SSpawnT[I] := 0;
    SBurn[I] := (B Shr 4) And 1;
    If (B And 32) <> 0 Then SHurtT[I] := 3;
    SFlag[I] := IB_(P) - 1; SRespT[I] := IB_(P); SDuelW[I] := IB_(P); SPlayMs[I] := IW(P) * 1000; SAb[I] := IB_(P);
    SShieldT[I] := IB_(P);
    If (B And 4) <> 0 Then SShieldT[I] := MaxI(SShieldT[I], 1);
    If SName[I] = '' Then SName[I] := 'Joueur ' + IStr(I + 1);
  End;
  For I := 0 To MaxShip - 1 Do If Seen[I] = 0 Then SOn[I] := SO_NONE;
  { etoile }
  DsOn := IB_(P); DsSt := IB_(P); DsT := IW(P); DsHP := IW(P); DsBeamA := IW(P);
  B := IB_(P);
  For K := 0 To DsTur - 1 Do
  Begin
    If (B And (1 Shl K)) <> 0 Then TrHP[K] := 1 Else TrHP[K] := 0;
  End;
  For K := 0 To DsTur - 1 Do TrA[K] := IB_(P) Shl 4;
  For K := 0 To 3 Do
  Begin
    TeamPts[K] := IW(P); TeamKills[K] := IB_(P);
  End;
  For K := 0 To 1 Do
  Begin
    FlSt[K] := IB_(P); FlX[K] := IW(P); FlY[K] := IW(P);
  End;
  For K := 0 To 2 Do
  Begin
    ZnOwn[K] := IB_(P) - 1; ZnProg[K] := IB_(P); ZnBy[K] := IB_(P) - 1;
  End;
  Wave := IB_(P);
  B := IB_(P);
  For K := B To B + 7 Do
  Begin
    M := IB_(P); Tx := IW(P); Ty := IW(P);
    If K < MaxBon Then
    Begin
      BOn[K] := M And 1; BK[K] := (M Shr 1) Mod 6; BX[K] := Tx; BY[K] := Ty;
    End;
  End;
  { murs temporaires : les anciens disparaissent, les nouveaux sont poses }
  For K := 0 To NetTwN - 1 Do
    If TileAt(NetTwX[K], NetTwY[K]) = T_TWALL Then SetTile(NetTwX[K], NetTwY[K], T_EMPTY);
  NetTwN := MinI(IB_(P), 16);
  For K := 0 To NetTwN - 1 Do
  Begin
    NetTwX[K] := IW(P); NetTwY[K] := IW(P);
    If TileAt(NetTwX[K], NetTwY[K]) = T_EMPTY Then SetTile(NetTwX[K], NetTwY[K], T_TWALL);
  End;
  I := IB_(P) And (MaxShip - 1);
  L := IB_(P);
  S := '';
  For K := 1 To L Do If P < N Then S := S + Chr(IB_(P));
  If (S <> '') And (L <= 14) Then SName[I] := S;
  NetGotS := 1;
End;

Procedure ApplyT(N : LongInt);
Var P, K, C, B : LongInt;
Begin
  For K := 0 To MaxShot - 1 Do PK[K] := 0;
  P := 1;
  C := IB_(P);
  For K := 0 To C - 1 Do
  Begin
    If (K >= MaxShot) Or (P + 8 > N) Then Exit;
    B := IB_(P);
    PK[K] := B And 15;
    If (B And 16) <> 0 Then PArm[K] := 1 Else PArm[K] := 0;
    POw[K] := IB_(P) - 2;
    PX[K] := IW(P) * 32; PY[K] := IW(P) * 32;
    PVX[K] := SB(IB_(P)) * 32; PVY[K] := SB(IB_(P)) * 32;
    PL[K] := 100;
    If (POw[K] >= 0) And (POw[K] < MaxShip) Then PL[K] := 100 + 25 * (ClsGunL[SCls[POw[K]]] - 1);
  End;
End;

{ evenements de l'hote rejoues ici (memes effets, memes sons) }
Procedure ApplyE(N : LongInt);
Var P, T, X, Y, A, B, C, D, E, L, K : LongInt; S1, S2 : String;
Begin
  P := 1;
  While P < N Do
  Begin
    T := IB_(P);
    Case T Of
      1 :
        Begin
          X := IW(P); Y := IW(P); A := IB_(P);
          FxBoom(X, Y, A);
        End;
      2 : PlaySnd(IB_(P));
      3 :
        Begin
          X := IW(P); Y := IW(P); A := IB_(P); B := IB_(P); C := IB_(P);
          Ring(X, Y, A, B, C);
        End;
      4 :
        Begin
          A := IB_(P); B := IB_(P);
          L := IB_(P); S1 := '';
          For K := 1 To L Do S1 := S1 + Chr(IB_(P));
          L := IB_(P); S2 := '';
          For K := 1 To L Do S2 := S2 + Chr(IB_(P));
          AddKillLine(S1, S2, A, B);
        End;
      5 :
        Begin
          A := IB_(P); B := IB_(P) * 4;
          L := IB_(P); S1 := '';
          For K := 1 To L Do S1 := S1 + Chr(IB_(P));
          Banner := S1; BannerC := A; BannerT := B;
        End;
      6 :
        Begin
          A := IB_(P); B := IB_(P); C := IB_(P); D := IB_(P); E := IB_(P);
          If A = MyShip Then PadRumble(B, C, D, E);
        End;
      7 :
        Begin
          A := IB_(P);
          L := IB_(P); S1 := '';
          For K := 1 To L Do S1 := S1 + Chr(IB_(P));
          If A = MyShip Then
          Begin
            ItemMsg := S1; ItemMsgT := 70;
          End;
        End;
      8 :
        Begin
          A := IB_(P); X := IW(P); Y := IW(P);
          If (AbsI(X - ViewX) < 420) And (AbsI(Y - ViewY) < 320) Then PlaySnd(A);
        End;
    Else
      Exit;
    End;
  End;
End;

Procedure ApplyP(N : LongInt);
Var P, K : LongInt;
Begin
  If N < NIt + 8 Then Exit;
  P := 1;
  For K := 0 To NIt - 1 Do SIt[MyShip * NIt + K] := IB_(P);
  SRepels[MyShip] := IB_(P); SGun[MyShip] := IB_(P); SGunL[MyShip] := IB_(P); SBombL[MyShip] := IB_(P);
  SUpSpd[MyShip] := IB_(P); SUpRch[MyShip] := IB_(P); SUpEne[MyShip] := IB_(P);
End;

{ ---- invite -> hote ---- }
Procedure GuestSend(In_, Item : LongInt);
Var K : LongInt;
Begin
  If Item >= 0 Then
  Begin
    ItemSeq := (ItemSeq + 1) And 255;
    NetIOut := Item;
  End;
  Inc(NetInT);
  If (In_ = NetLastIn) And (Item < 0) And (NetInT < 5) Then Exit;
  NetPos := 0;
  OB(Ord('I')); OW(In_); OB(ItemSeq); OB(NetIOut); OB(PlayCls); OB(Length(PlayerName));
  For K := 1 To Length(PlayerName) Do OB(Ord(PlayerName[K]));
  NetSendTo(NetHostSl);
  NetLastIn := In_; NetInT := 0;
End;

Procedure HostGotI(Fr, N : LongInt);
Var P, I, S, It, C, L, K : LongInt; Nm : String;
Begin
  If (Fr < 0) Or (Fr >= NetMaxPl) Or (N < 7) Then Exit;
  I := Fr;
  If SPilot[I] <> PI_REMOTE Then Exit;
  P := 1;
  SInp[I] := IW(P);
  S := IB_(P); It := IB_(P); C := IB_(P) Mod NCls;
  If S <> NetSeqIn[I] Then
  Begin
    NetSeqIn[I] := S;
    If (It >= 0) And (It < NIt) Then SItemReq[I] := It;
  End;
  If C <> SNextCls[I] Then
  Begin
    SNextCls[I] := C;
    { debut de partie : le vaisseau choisi tout de suite }
    If (Tick < 150) And Alive(I) Then Spawn(I);
  End;
  L := IB_(P); Nm := '';
  For K := 1 To L Do If P < N Then Nm := Nm + Chr(IB_(P));
  If (Nm <> '') And (L <= 14) Then SName[I] := Nm;
End;

{ ---- debut, fin ---- }
Procedure NetStop;
Begin
  If NetOn = 0 Then Exit;
  If (FnResult <> 0) And (NetResSent = 0) Then Dummy := DllCall(FnResult, NetH, MaxI(0, SScore[MyShip]), 2, 0);
  Dummy := DllCall(FnNClose, NetH, 0, 0, 0);
  NetH := 0; NetOn := 0; NetHost := 0;
End;

{ partie finie : resultat au serveur (classement) }
Procedure NetResult;
Var R : LongInt;
Begin
  If (NetOn = 0) Or (NetResSent <> 0) Then Exit;
  NetResSent := 1;
  R := 0;
  If (Winner = MyShip) Or ((WinTeam >= 0) And (STeam[MyShip] = WinTeam)) Then R := 1;
  If FnResult <> 0 Then Dummy := DllCall(FnResult, NetH, MaxI(0, SScore[MyShip]), R, 0);
End;

{ connexion perdue }
Procedure NetLost(Why : String);
Var K : LongInt;
Begin
  Dummy := DllCall(FnNClose, NetH, 0, 0, 0);
  NetH := 0; NetOn := 0;
  AddChat(Why, C_ORANGE);
  If NetHost <> 0 Then
  Begin
    { l'hote garde sa partie : les joueurs distants deviennent des robots }
    For K := 0 To MaxShip - 1 Do
      If SPilot[K] = PI_REMOTE Then
      Begin
        SPilot[K] := PI_BOT; SLvl[K] := Diff;
      End;
    NetHost := 0;
  End
  Else
  Begin
    If GameOver = 0 Then FxBanner('Connexion perdue : partie en ligne arr'#136't'#130'e.', C_ORANGE, 200);
    GameOver := 1; OverT := 1;
  End;
End;

Procedure NetPoll;
Var T, K, N, Fr, I : LongInt; Inf : Array[0..1] Of LongInt; S : String;
Begin
  For K := 1 To 40 Do
  Begin
    If (NetOn = 0) Or (NetH = 0) Then Exit;
    Inf[0] := 0; Inf[1] := -1;
    T := DllCall(FnNext, NetH, LongInt(@RxB), 1024, LongInt(@Inf));
    If T = 0 Then Exit;
    If (T < 0) Or (T = NET_BYE) Or (T = NET_DENIED) Then
    Begin
      NetLost('Connexion au serveur de jeux perdue.');
      Exit;
    End;
    N := Inf[0]; Fr := Inf[1];
    If N > 1024 Then N := 1024;
    If (T = NET_DATA) And (N >= 1) Then
    Begin
      Case Chr(RxB[0]) Of
        'I' : If NetHost <> 0 Then HostGotI(Fr, N);
        'S' : If NetHost = 0 Then ApplyS(N);
        'T' : If (NetHost = 0) And (NetGotS <> 0) Then ApplyT(N);
        'E' : If NetHost = 0 Then ApplyE(N);
        'P' : If NetHost = 0 Then ApplyP(N);
      End;
    End
    Else If (T = NET_CHAT) And (N >= 1) Then
    Begin
      S := '';
      For I := 1 To RxB[0] Do If I < N Then S := S + Chr(RxB[I]);
      If (Fr >= 0) And (Fr < MaxShip) Then AddChat(SName[Fr] + '> ' + S, NameCol(Fr))
      Else AddChat('Serveur> ' + S, C_LTGRAY);
      PlaySnd(SN_CHAT);
    End
    Else If (T = NET_PEERLEFT) And (N >= 1) Then
    Begin
      Fr := RxB[0];
      If (Fr >= 0) And (Fr < MaxShip) Then
      Begin
        If (NetHost = 0) And (Fr = NetHostSl) Then
        Begin
          NetLost('L''h'#147'te a quitt'#130' la partie.');
          Exit;
        End;
        AddChat(SName[Fr] + ' a quitt'#130' la partie : un robot le remplace.', C_LTGRAY);
        If (NetHost <> 0) And (SPilot[Fr] = PI_REMOTE) Then
        Begin
          SPilot[Fr] := PI_BOT; SLvl[Fr] := Diff;
        End;
      End;
    End;
  End;
End;

{ hote : un depart de partie en ligne }
Procedure NetHostGame;
Var K, N, Nm : LongInt; B : Array[0..63] Of Byte; S : String;
Begin
  SetupMode(GMode);
  MyShip := NetMe; FirstBot := NetMaxPl;
  Nm := 0;
  For K := 0 To NetMaxPl - 1 Do
  Begin
    S := '';
    If (K < NetSlots) And (FnPeer <> 0) Then
    Begin
      FillChar(B, SizeOf(B), 0);
      If DllCall(FnPeer, NetH, K, LongInt(@B), 40) > 0 Then S := Copy(GetZ(LongInt(@B)), 1, 14);
    End;
    If K = NetMe Then
    Begin
      SetupShip(K, PI_LOCAL, TeamOf(GMode, Nm), PlayCls, 0, PlayerName);
      Inc(Nm);
    End
    Else If S <> '' Then
    Begin
      SetupShip(K, PI_REMOTE, TeamOf(GMode, Nm), Rnd(NCls), 0, S);
      Inc(Nm);
    End;
    NetSeqIn[K] := -1;
  End;
  If GMode = GM_SURV Then N := 0
  Else If GMode = GM_DUEL Then N := Ord(Nm < 2)
  Else N := MinI(NBots, MaxShip - NetMaxPl);
  For K := 0 To N - 1 Do
    SetupShip(NetMaxPl + K, PI_BOT, TeamOf(GMode, Nm + K), Rnd(NCls), Diff, BotNames[K Mod 16]);
  Scr := SC_PLAY; Paused := 0; Tick := 0;
  GmStart;
End;

{ un pas de l'hote : etat tous les deux pas, inventaires tous les dix }
Procedure HostSend;
Var K : LongInt;
Begin
  If (NetOn = 0) Or (NetHost = 0) Then Exit;
  If Tick Mod 2 = 0 Then
  Begin
    EncodeS;
    EncodeT;
    EncodeE;
  End;
  If Tick Mod 10 = 5 Then
    For K := 0 To NetMaxPl - 1 Do
      If SPilot[K] = PI_REMOTE Then EncodeP(K);
End;

{ invite : extrapolation entre deux etats }
Procedure GuestStep;
Var K : LongInt;
Begin
  Inc(Tick);
  For K := 0 To MaxShip - 1 Do
    If SOn[K] = SO_LIVE Then
    Begin
      SX[K] := Clamp(SX[K] + SVX[K], 0, WorldW * UP); SY[K] := Clamp(SY[K] + SVY[K], 0, WorldH * UP);
    End;
  For K := 0 To MaxShot - 1 Do
    If PK[K] <> 0 Then
    Begin
      PX[K] := PX[K] + PVX[K]; PY[K] := PY[K] + PVY[K];
    End;
  For K := 0 To NKill - 1 Do If KlT[K] > 0 Then Dec(KlT[K]);
  If BannerT > 0 Then Dec(BannerT);
  If ItemMsgT > 0 Then Dec(ItemMsgT);
  If (GameOver <> 0) And (OverT > 0) Then Dec(OverT);
  GameMs := GameMs + StepMs;
End;

{ ==================================================================== }
{ SPACE.INI : options et meilleurs scores                               }
{ ==================================================================== }

Const
  NHigh = 10;

Var
  IniPath : String;
  IniBuf : Array[0..8191] Of Byte;
  IniLen : LongInt;
  HsN : Array[0..NHigh - 1] Of String[14];
  HsS, HsW, HsK, HsD, HsT, HsM : Array[0..NHigh - 1] Of LongInt;
  Games : LongInt;

Procedure IniPathSet;
Var S : String; K : LongInt;
Begin
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, K) Else S := 'C:\';
  IniPath := S + 'SPACE.INI';
End;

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
  IniPut('[ZeroSpace]');
  IniPut('Nom=' + PlayerName);
  IniPut('Vaisseau=' + IStr(PlayCls));
  IniPut('Mode=' + IStr(GMode));
  IniPut('Robots=' + IStr(NBots));
  IniPut('Difficulte=' + IStr(Diff));
  IniPut('Equipes=' + IStr(NTeams));
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  IniPut('Parties=' + IStr(Games));
  IniPut('; ScoreN=score,victoires,destructions,deces,secondes,mode,nom');
  For K := 0 To NHigh - 1 Do
    If HsS[K] > 0 Then
      IniPut('Score' + IStr(K) + '=' + IStr(HsS[K]) + ',' + IStr(HsW[K]) + ',' + IStr(HsK[K]) + ',' + IStr(HsD[K]) + ',' +
             IStr(HsT[K]) + ',' + IStr(HsM[K]) + ',' + HsN[K]);
  H := 0; Act := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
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
Var Key, V1 : String; P, V, K : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := Copy(S, 1, P - 1);
  For K := 1 To Length(Key) Do Key[K] := UpCase(Key[K]);
  V1 := Copy(S, P + 1, 120);
  If (Copy(Key, 1, 5) = 'SCORE') And (Length(Key) = 6) Then
  Begin
    K := Ord(Key[6]) - 48;
    If (K < 0) Or (K >= NHigh) Then Exit;
    HsS[K] := MaxI(0, ValI(NextField(V1))); HsW[K] := ValI(NextField(V1)); HsK[K] := ValI(NextField(V1));
    HsD[K] := ValI(NextField(V1)); HsT[K] := ValI(NextField(V1)); HsM[K] := Clamp(ValI(NextField(V1)), 0, NModes - 1);
    HsN[K] := Copy(V1, 1, 14);
    Exit;
  End;
  If Key = 'NOM' Then
  Begin
    If V1 <> '' Then PlayerName := Copy(V1, 1, 14);
    Exit;
  End;
  V := ValI(V1);
  If Key = 'VAISSEAU' Then PlayCls := Clamp(V, 0, NCls - 1)
  Else If Key = 'MODE' Then GMode := Clamp(V, 0, NModes - 1)
  Else If Key = 'ROBOTS' Then NBots := Clamp(V, 0, MaxShip - 1)
  Else If Key = 'DIFFICULTE' Then Diff := Clamp(V, 0, NLvl - 1)
  Else If Key = 'EQUIPES' Then NTeams := Clamp(V, 2, 4)
  Else If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0)
  Else If Key = 'PARTIES' Then Games := MaxI(0, V);
End;

Procedure LoadIni;
Var H, Act, K : LongInt; S : String;
Begin
  If NoIni <> 0 Then Exit;
  H := 0; Act := 0; IniLen := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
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
    Else If Length(S) < 160 Then S := S + Chr(IniBuf[K]);
End;

{ partie finie : place dans les meilleurs scores }
Procedure AddHigh(I : LongInt);
Var K, J : LongInt; Nm : String;
Begin
  If (DemoOn <> 0) Or (I < 0) Or (SScore[I] <= 0) Then Exit;
  K := 0;
  While (K < NHigh) And (HsS[K] >= SScore[I]) Do Inc(K);
  If K >= NHigh Then Exit;
  For J := NHigh - 1 DownTo K + 1 Do
  Begin
    HsS[J] := HsS[J - 1]; HsW[J] := HsW[J - 1]; HsK[J] := HsK[J - 1]; HsD[J] := HsD[J - 1]; HsT[J] := HsT[J - 1];
    HsM[J] := HsM[J - 1]; HsN[J] := HsN[J - 1];
  End;
  Nm := SName[I];
  For J := 1 To Length(Nm) Do If Nm[J] = ',' Then Nm[J] := ' ';
  HsS[K] := SScore[I]; HsW[K] := SWins[I]; HsK[K] := SKills[I]; HsD[K] := SDeaths[I]; HsT[K] := SPlayMs[I] Div 1000;
  HsM[K] := GMode; HsN[K] := Nm;
End;

{ ==================================================================== }
{ Fenetre : barre d'etat, dessin                                        }
{ ==================================================================== }

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure Edge(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  FBar(X1, Y1, X2, Y1, Lt); FBar(X1, Y1, X1, Y2, Lt);
  FBar(X1, Y2, X2, Y2, Dk); FBar(X2, Y1, X2, Y2, Dk);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure BlitAll(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := 0; P[1] := CH - BH; P[2] := BW; P[3] := CH;
  P[4] := 0; P[5] := 0; P[6] := BW; P[7] := BH;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Var
  PadNoteSet : LongInt;
  RenderMs, SkipN, PerfOn, PerfN, PerfMs, PerfT0, PerfR : LongInt;   { /PERF : mesures sur COM1 }

Procedure SetMsg;
Begin
  If PadNoteT > 0 Then
  Begin
    Msg := PadNote;
    Exit;
  End;
  Case Scr Of
    SC_WELCOME : Msg := 'Choisissez un vaisseau puis JOUER. En r'#130'seau : Partie -> Jouer en ligne.';
    SC_INFO : Msg := 'Entr'#130'e ou '#144'chap : retour.';
    SC_OVER : Msg := 'Partie termin'#130'e : Entr'#130'e pour rejouer, '#144'chap pour l''accueil.';
  Else
    If DemoOn <> 0 Then Msg := 'D'#130'monstration : les robots jouent. Entr'#130'e : jouer.'
    Else If ChatOn <> 0 Then Msg := 'Message : Entr'#130'e pour envoyer, '#144'chap pour annuler.'
    Else If Paused <> 0 Then Msg := 'Pause : P pour reprendre.'
    Else If NetOn <> 0 Then
    Begin
      If NetHost <> 0 Then Msg := 'En ligne (h'#147'te) : ' Else Msg := 'En ligne : ';
      Msg := Msg + ModeName[GMode] + '. Entr'#130'e : message, Espace : classement, Alt : carte.';
    End
    Else Msg := ModeName[GMode] + ' - Fl'#138'ches, Ctrl : tir, Tab : bombe, Maj : turbo, F1 : aide';
  End;
End;

Procedure DrawStatus;
Begin
  FBar(0, BH, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, BH + 1, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, BH + 3, Copy(Msg, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure Render;
Begin
  Case Scr Of
    SC_WELCOME : DrawWelcome;
    SC_INFO : If InfoPage = 0 Then DrawShipsPage Else DrawStarPage;
    SC_OVER : DrawOver;
  Else
    DrawWorld;
    DrawHud;
  End;
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Render;
  BlitAll(Hps);
  SetMsg;
  DrawStatus;
  LastMsg := Msg;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Var
  MStk, MCnt : Array[0..7] Of LongInt;
  MDepth : LongInt;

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
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 110, '~Mode de jeu');
  MenuOpen;
  For K := 0 To NModes - 1 Do MItem(MIS_TEXT, 0, CM_MODE0 + K, ModeName[K]);
  MenuClose;
  MItem(MIS_TEXT, 0, CM_ONLINE, 'Jouer en ~ligne...');
  MItem(MIS_TEXT, 0, CM_CHAT, 'Message aux ~joueurs' + Chr(9) + 'Entr'#130'e');
  MItem(MIS_TEXT, 0, CM_WELCOME, '~Choisir le vaisseau');
  MItem(MIS_TEXT, 0, CM_PAUSE, 'Pa~use' + Chr(9) + 'P');
  MItem(MIS_TEXT, 0, CM_DEMO, '~D'#130'monstration');
  MItem(MIS_TEXT, 0, CM_SCORES, 'Meilleurs ~scores...');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 202, '~Nombre de robots');
  MenuOpen;
  For K := 0 To 7 Do MItem(MIS_TEXT, 0, CM_BOT0 + K, IStr(BotChoice[K]) + ' robot' + Copy('s', 1, Ord(BotChoice[K] > 1)));
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 203, '~Difficult'#130);
  MenuOpen;
  For K := 0 To NLvl - 1 Do MItem(MIS_TEXT, 0, CM_LVL0 + K, LvlName[K]);
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 204, #144'~quipes');
  MenuOpen;
  For K := 0 To 2 Do MItem(MIS_TEXT, 0, CM_TEAM0 + K, IStr(K + 2) + ' '#130'quipes');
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
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R'#138'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_SHIPS, '~Vaisseaux');
  MItem(MIS_TEXT, 0, CM_MODES, '~Modes de jeu');
  MItem(MIS_TEXT, 0, CM_ITEMS, #144'~quipements et capsules');
  MItem(MIS_TEXT, 0, CM_STAR, 'L'''#144'~toile OS2-Zero de la mort');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de ZeroSpace');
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
  For K := 0 To NModes - 1 Do SetMark(CM_MODE0 + K, GMode = K);
  For K := 0 To 7 Do SetMark(CM_BOT0 + K, NBots = BotChoice[K]);
  For K := 0 To NLvl - 1 Do SetMark(CM_LVL0 + K, Diff = K);
  For K := 0 To 2 Do SetMark(CM_TEAM0 + K, NTeams = K + 2);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, DemoOn <> 0); SetMark(CM_PAUSE, Paused <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ ==================================================================== }
{ Aide                                                                  }
{ ==================================================================== }

Procedure L2;
Begin
  LNl; LNl;
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Combat de vaisseaux sans friction : un vaisseau lanc'#130' garde sa vitesse et rebondit sur les murs. ' +
       'L'''#130'nergie (1000 au plus, recharge 50/s) est aussi la vie : un tir enl'#138've 100, une bombe ');
  LAdd('jusqu'''#133' 400. Co'#251'ts : tir 25, bombe 150, mine 200, postcombustion 100/s ; sans assez d'''#130'nergie, ' +
       'pas de tir.');
  L2;
  LAdd('Points : ennemi d'#130'truit +100, aide +25, capsule +10, zone +200, drapeau +500, victoire +1000 ; ' +
       'd'#130'truit -25, alli'#130' d'#130'truit -100, autodestruction -50.');
  L2;
  LAdd('Capsules : verte (au hasard), bleue ('#130'nergie), rouge (armes), jaune (vitesse), violette ('#130'quipement), ' +
       'blanche (bouclier). Zones s'#130'curis'#130'es (coins verts) : ni tir ni d'#130'g'#131't.');
  L2;
  LAdd('Au centre, l'''#144'toile OS2-Zero de la mort : ses tourelles tirent sur tous ; quand sa parabole clignote, ' +
       'son rayon va balayer le secteur. Visez la parabole (+500).');
  L2;
  LAdd('Portails bleus : vers le portail oppos'#130'. Portes vertes : champ de force. Un point gris suit le nom ' +
       'des robots.');
  Dummy := LMsgBox('R'#138'gles de ZeroSpace', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Haut (W) : acc'#130'l'#130'rer       Bas (S) : propulsion inverse'); LNl;
  LAdd('Gauche, droite (A, D) : rotation    Maj : postcombustion'); LNl;
  LAdd('Ctrl : tir      Tab : bombe      Maj+Tab : mine'); LNl;
  LAdd('Q : onde de r'#130'pulsion      1 '#133' 9, 0, - : '#130'quipements'); LNl;
  LAdd('Alt (tenu) : carte      Espace (tenu) : classement'); LNl;
  LAdd('Entr'#130'e : message      '#144'chap : menu      P : pause'); LNl;
  LAdd('F1 : aide      F2 : nouvelle partie      F10 : menu d''OS/2'); L2;
  LAdd('Le clavier ne signale pas une touche rel'#131'ch'#130'e : une fl'#138'che agit tant que sa r'#130'p'#130'tition ' +
       'arrive, et reste tenue tant que Ctrl, Maj ou Alt est appuy'#130'e.'); L2;
  LAdd('Manette Xbox : stick ou croix (rotation ; haut : acc'#130'l'#130'rer ; bas : inverse), A ou g'#131'chette ' +
       'droite : tir, B : bombe, X ou g'#131'chette gauche : postcombustion, Y : '#130'quipement choisi, ');
  LAdd('LB/RB : choisir l'''#130'quipement, Menu : pause, Affichage (tenu) : classement. Vibrations quand on est ' +
       'touch'#130'.');
  Dummy := LMsgBox('Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure ShowModes;
Begin
  LClr;
  LAdd('Chaos : chacun pour soi, sans fin ; '#133' vous de faire le meilleur score.'); LNl;
  LAdd('Combat par '#130'quipes : 2 '#133' 4 '#130'quipes ; la premi'#138're '#133' 25 destructions gagne.'); LNl;
  LAdd('Capture du drapeau : prenez le drapeau adverse et ramenez-le '#133' votre base (3 captures).'); LNl;
  LAdd('Survie : vagues d''ennemis de plus en plus forts ; une seule vie.'); LNl;
  LAdd('Dernier survivant : une seule vie ; le dernier en jeu gagne.'); LNl;
  LAdd('Domination : tenez les zones A, B, C ; 150 points pour gagner.'); LNl;
  LAdd('Duel : un contre un dans une petite ar'#138'ne, en 5 manches gagnantes.'); L2;
  LAdd('L'''#144'toile OS2-Zero de la mort est pr'#130'sente en Chaos, '#144'quipes et Survie. Hors ligne, les ' +
       'robots compl'#138'tent les parties ; en ligne (Serveur de jeux, 6 joueurs par salon), ils remplacent aussi ' +
       'les joueurs partis.');
  Dummy := LMsgBox('Modes de jeu', MB_OK Or MB_INFORMATION);
End;

Procedure ShowItems;
Var K : LongInt;
Begin
  LClr;
  LAdd('Armes : laser, laser double, laser multiple, bombe (rebondissante sur certains vaisseaux), mine, missile ' +
       '(t'#136'te chercheuse), bombe spectrale (traverse les murs), onde de r'#130'pulsion (Q).'); L2;
  LAdd(#144'quipements (touche) : ');
  For K := 0 To NIt - 1 Do
  Begin
    LAdd(ItName[K] + ' (' + ItKey[K] + ')');
    If K < NIt - 1 Then LAdd(', ') Else LAdd('.');
  End;
  L2;
  LAdd('Bouclier : d'#130'g'#131'ts divis'#130's par trois. Camouflage : invisible (co'#251'te de l'''#130'nergie). Furtivit'#130' : ' +
       'absent des radars. Leurre : faux vaisseau. T'#130'l'#130'porteur : retour au point d''apparition. ');
  LAdd('Portail : premier appui pose la marque, second appui y ram'#138'ne. Mur temporaire, r'#130'paration, rafale ' +
       '(16 tirs autour). Radar avanc'#130' et anti-t'#130'l'#130'portation : capacit'#130's permanentes.'); L2;
  LAdd('Capsules : verte (am'#130'lioration au hasard), bleue ('#130'nergie pleine), rouge (canon, bombes), jaune ' +
       '(vitesse), violette ('#130'quipement), blanche (bouclier temporaire).');
  Dummy := LMsgBox(#144'quipements et capsules', MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  LClr;
  LAdd('ZeroSpace pour OS2-Zero'); L2;
  LAdd(Slogan); L2;
  LAdd('Combat spatial en ar'#138'ne : 8 vaisseaux, 7 modes de jeu, robots de 5 niveaux, l'''#144'toile OS2-Zero de la ' +
       'mort, jeu en ligne par le Serveur de jeux (GAMENET.DLL, 6 joueurs par salon).'); L2;
  LAdd('Sylvain Maltais - www.gladir.com/os2-0 - 2026');
  Dummy := LMsgBox('A propos de ZeroSpace', MB_OK Or MB_INFORMATION);
End;

Procedure ShowHigh;
Var K : LongInt;
Begin
  LClr;
  If HsS[0] <= 0 Then LAdd('Aucun score pour l''instant.')
  Else
    For K := 0 To NHigh - 1 Do
      If HsS[K] > 0 Then
      Begin
        LAdd(IStr(K + 1) + '. ' + HsN[K] + ' : ' + IStr(HsS[K]) + ' points, ' + IStr(HsW[K]) + ' vict., ' +
             IStr(HsK[K]) + ' destr., ' + IStr(HsD[K]) + ' d'#130'c'#138's, ratio ' + Ratio(HsK[K], HsD[K]) + ', ' +
             MinSec(HsT[K] * 1000) + ' (' + ModeName[HsM[K]] + ')');
        LNl;
      End;
  LNl;
  LAdd('Parties jou'#130'es : ' + IStr(Games) + '.');
  Dummy := LMsgBox('Meilleurs scores', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Deroulement des parties                                               }
{ ==================================================================== }

Var
  KH : Array[0..3] Of LongInt;                   { haut, bas, gauche, droite : tenues (pas) }
  FirstHold, RepHold, TypeOld, TypeOn : LongInt;
  BombReq, MineReq, RepelReq, ItemReq, RankHold : LongInt;
  PadBurn, PadItem, PadRank : LongInt;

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
      FirstHold := 10; RepHold := 3;
    End
    Else
    Begin
      FirstHold := 19; RepHold := 5;
    End;
  End
  Else If (Not On) And (TypeOn <> 0) Then
  Begin
    Dummy := KrnKbdCtl(9, TypeOld);
    TypeOn := 0;
  End;
End;

Function GameRunning : Boolean;
Begin
  GameRunning := (Scr = SC_PLAY) And (DemoOn = 0) And (GameOver = 0);
End;

{ fin de la partie (apres la scene de fin) }
Procedure FinishGame;
Var R : LongInt;
Begin
  If Scr <> SC_PLAY Then Exit;
  Scr := SC_OVER;
  If DemoOn <> 0 Then Exit;
  R := 0;
  If (Winner = MyShip) Or ((WinTeam >= 0) And (STeam[MyShip] = WinTeam)) Then R := 1;
  If R <> 0 Then PlaySnd(SN_WIN) Else PlaySnd(SN_LOSE);
  NetResult;
  GmFinish(SScore[MyShip], R, 0, '');
  AddHigh(MyShip);
  Inc(Games);
  SaveIni;
End;

{ abandon d'une partie en cours (statistiques) }
Procedure Abandon;
Begin
  If GameRunning Then
  Begin
    GmFinish(SScore[MyShip], 2, 0, '');
    If SScore[MyShip] > 0 Then
    Begin
      AddHigh(MyShip);
      SaveIni;
    End;
  End;
  NetStop;
End;

Procedure ResetInput;
Var K : LongInt;
Begin
  For K := 0 To 3 Do KH[K] := 0;
  BombReq := 0; MineReq := 0; RepelReq := 0; ItemReq := -1; RankHold := 0; ChatOn := 0;
  ShowMap := 0; ShowRank := 0;
End;

Procedure StartGame;
Begin
  Abandon;
  DemoOn := 0;
  ResetInput;
  NetOn := 0; NetHost := 0;
  If PlayerName = '' Then PlayerName := 'Pilote';
  NewGameOffline;
  Cam := MyShip;
  PlaySnd(SN_START);
  FxBanner(ModeName[GMode] + ' : bonne chance, ' + PlayerName + ' !', C_WHITE, 70);
  SaveIni;
  SetMarks;
  Redraw;
End;

Procedure StartDemo;
Begin
  Abandon;
  ResetInput;
  DemoOn := 1;
  If NBots < 3 Then NBots := 7;
  NewGameOffline;
  Cam := 0;
  SetMarks;
  Redraw;
End;

Procedure GoWelcome;
Begin
  Abandon;
  DemoOn := 0;
  ResetInput;
  Scr := SC_WELCOME;
  SetMarks;
  Redraw;
End;

Procedure ShowInfo(P : LongInt);
Begin
  If Scr <> SC_INFO Then InfoBack := Scr;
  If (Scr = SC_PLAY) And (NetOn = 0) And (DemoOn = 0) Then Paused := 1;
  InfoPage := P;
  Scr := SC_INFO;
  Redraw;
End;

Procedure InfoDone;
Begin
  Scr := InfoBack;
  If Scr = SC_INFO Then Scr := SC_WELCOME;
  LastMs := SndNow;
  Redraw;
End;

Procedure TogglePause;
Begin
  If (Scr <> SC_PLAY) Or (NetOn <> 0) Or (DemoOn <> 0) Then Exit;
  Paused := 1 - Paused;
  LastMs := SndNow;
  SetMarks;
End;

{ Partie -> Jouer en ligne... }
Procedure NetStart;
Var H, K : LongInt; NmB : Array[0..63] Of Byte;
Begin
  If NetOn <> 0 Then
  Begin
    Dummy := Ask('Une partie en ligne est d'#130'j'#133' en cours.', 'Jouer en ligne', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If NetMod = 0 Then NetLoad;
  If NetMod = 0 Then
  Begin
    Dummy := Ask('Le jeu en ligne demande GAMENET.DLL et le r'#130'seau TCP/IP (composant R'#130'seau de ' +
                 'l''installation).', 'Jouer en ligne', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If GameRunning Then
    If Ask('Abandonner la partie en cours pour jouer en ligne ?', 'ZeroSpace', MB_YESNO Or MB_QUERY) <> MBID_YES Then
      Exit;
  Inc(InDlg);
  Modal := 1;
  PadQuiet;
  TypeSet(False);
  H := DllCall(FnLobby, Frame, Z(NetGameId), Z2('ZeroSpace'), NetMaxPl);
  Modal := 0;
  Dec(InDlg);
  If Client <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Client);
  LastMs := SndNow;
  If H <= 0 Then
  Begin
    PadNote := 'Partie en ligne annul'#130'e.'; PadNoteT := 75;
    Redraw;
    Exit;
  End;
  Abandon;
  DemoOn := 0;
  ResetInput;
  FillChar(NetInf, SizeOf(NetInf), 0);
  Dummy := DllCall(FnNInfo, H, LongInt(@NetInf), 0, 0);
  NetH := H; NetOn := 1; NetResSent := 0; NetGotS := 0; NetMode := -1; NetInT := 99; NetLastIn := -1;
  ItemSeq := 0; NetIOut := 255; NetCapB := 0; NetNameI := 0; NetTwN := 0;
  NetMe := NetInf[2]; NetHostSl := NetInf[7]; NetSlots := NetInf[4];
  If (NetMe < 0) Or (NetMe >= NetMaxPl) Then NetMe := 0;
  If (NetHostSl < 0) Or (NetHostSl >= NetMaxPl) Then NetHostSl := 0;
  If NetSlots > NetMaxPl Then NetSlots := NetMaxPl;
  NetHost := Ord(NetMe = NetHostSl);
  Seed := (NetInf[5] And $7FFFFFFF) Or 1;
  If PlayerName = '' Then PlayerName := 'Pilote';
  { nom par defaut : on prend celui du compte du Serveur de jeux }
  If (PlayerName = 'Pilote') And (FnPeer <> 0) Then
  Begin
    FillChar(NmB, SizeOf(NmB), 0);
    If DllCall(FnPeer, NetH, NetMe, LongInt(@NmB), 40) > 0 Then
      If GetZ(LongInt(@NmB)) <> '' Then PlayerName := Copy(GetZ(LongInt(@NmB)), 1, 14);
  End;
  If NetHost <> 0 Then
  Begin
    NetHostGame;
    FxBanner('En ligne : ' + ModeName[GMode] + ' (vous '#136'tes l''h'#147'te)', C_WHITE, 90);
    HostSend;
  End
  Else
  Begin
    { invite : le monde arrive avec le premier etat de l'hote }
    ClearWorld;
    For K := 0 To MaxShip - 1 Do SOn[K] := SO_NONE;
    MyShip := NetMe;
    SName[MyShip] := PlayerName;
    Scr := SC_PLAY; Paused := 0; GameOver := 0;
    FxBanner('En ligne : en attente de l''h'#147'te...', C_WHITE, 90);
    GuestSend(0, -1);
    GmStart;
  End;
  Cam := MyShip;
  PlaySnd(SN_START);
  SetMarks;
  Redraw;
End;

Procedure SendChat;
Var S : String;
Begin
  S := ChatTxt;
  ChatOn := 0; ChatTxt := '';
  If S = '' Then Exit;
  If (NetOn <> 0) And (FnChat <> 0) Then Dummy := DllCall(FnChat, NetH, Z(S), 0, 0)
  Else
  Begin
    AddChat(PlayerName + '> ' + S, NameCol(MyShip));
    PlaySnd(SN_CHAT);
  End;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW : If Scr = SC_WELCOME Then StartGame
             Else If NetOn <> 0 Then
             Begin
               If Ask('Quitter la partie en ligne ?', 'ZeroSpace', MB_YESNO Or MB_QUERY) = MBID_YES Then GoWelcome;
             End
             Else StartGame;
    CM_ONLINE : NetStart;
    CM_CHAT : If Scr = SC_PLAY Then
              Begin
                ChatOn := 1; ChatTxt := '';
              End;
    CM_WELCOME : GoWelcome;
    CM_PAUSE : TogglePause;
    CM_DEMO : If DemoOn <> 0 Then GoWelcome Else StartDemo;
    CM_SCORES : ShowHigh;
    CM_QUIT : Dummy := WinPostMsg(Frame, WM_CLOSE, 0, 0);
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
    CM_SHIPS : ShowInfo(0);
    CM_STAR : ShowInfo(1);
    CM_MODES : ShowModes;
    CM_ITEMS : ShowItems;
    CM_ABOUT : ShowAbout;
    CM_PADUSE : Begin PadUse := 1 - PadUse; PadQuiet; End;
    CM_PADVIB : Begin PadVib := 1 - PadVib; PadQuiet; End;
    CM_PADINFO :
      Begin
        LClr;
        If GpMod = 0 Then LAdd('GAMEPAD.DLL est introuvable : le jeu se joue au clavier.')
        Else If PadOk = 0 Then LAdd('GAMEPAD.DLL est charg'#130'e, mais aucun contr'#147'leur USB n''est utilisable (code ' +
                                    IStr(PadErr) + ').')
        Else If PadConn <> 0 Then LAdd('Manette ' + IStr(PadIdx + 1) + ' branch'#130'e et pr'#136'te.')
        Else LAdd('Manette ' + IStr(PadIdx + 1) + ' : non branch'#130'e.');
        Dummy := LMsgBox(#144'tat de la manette', MB_OK Or MB_INFORMATION);
      End;
  Else
    If (Id >= CM_MODE0) And (Id < CM_MODE0 + NModes) Then
    Begin
      GMode := Id - CM_MODE0;
      If (Scr = SC_PLAY) And (NetOn = 0) And (DemoOn = 0) Then
      Begin
        If Ask('Commencer une partie en mode ' + ModeName[GMode] + ' ?', 'ZeroSpace', MB_YESNO Or MB_QUERY) = MBID_YES Then
          StartGame;
      End;
    End
    Else If (Id >= CM_BOT0) And (Id <= CM_BOT0 + 7) Then NBots := BotChoice[Id - CM_BOT0]
    Else If (Id >= CM_LVL0) And (Id < CM_LVL0 + NLvl) Then Diff := Id - CM_LVL0
    Else If (Id >= CM_TEAM0) And (Id <= CM_TEAM0 + 2) Then NTeams := Id - CM_TEAM0 + 2
    Else If (Id >= CM_PAD1) And (Id <= CM_PAD1 + 3) Then
    Begin
      PadQuiet;
      PadIdx := Id - CM_PAD1; PadConn := 0;
    End;
  End;
  If (Id <> CM_QUIT) Then SaveIni;
  SetMarks;
  Redraw;
End;

{ ==================================================================== }
{ Entrees : clavier, manette                                            }
{ ==================================================================== }

Procedure Arrow(K : LongInt);
Begin
  If KH[K] > 0 Then KH[K] := MaxI(KH[K], RepHold) Else KH[K] := FirstHold;
  If K = 2 Then KH[3] := 0;
  If K = 3 Then KH[2] := 0;
  If K = 0 Then KH[1] := 0;
  If K = 1 Then KH[0] := 0;
End;

Procedure KeyEnter;
Begin
  Case Scr Of
    SC_WELCOME : StartGame;
    SC_INFO : InfoDone;
    SC_OVER : If NetOn <> 0 Then GoWelcome Else StartGame;
  Else
    If DemoOn <> 0 Then GoWelcome
    Else If ChatOn <> 0 Then SendChat
    Else
    Begin
      ChatOn := 1; ChatTxt := '';
    End;
  End;
End;

Procedure KeyEsc;
Begin
  Case Scr Of
    SC_INFO : InfoDone;
    SC_OVER : GoWelcome;
    SC_WELCOME : ;
  Else
    If ChatOn <> 0 Then
    Begin
      ChatOn := 0; ChatTxt := '';
    End
    Else If DemoOn <> 0 Then GoWelcome
    Else If Frame <> 0 Then Dummy := WinPostMsg(Frame, WM_SYSCOMMAND, SC_APPMENU, 0);
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk, Sc : LongInt; C : Char;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2); Sc := (Mp1 Shr 24) And 255;
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) = 0 Then Vk := 0;
  { saisie d'un message }
  If (ChatOn <> 0) And (Scr = SC_PLAY) Then
  Begin
    If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then SendChat
    Else If Vk = VK_ESC Then
    Begin
      ChatOn := 0; ChatTxt := '';
    End
    Else If Vk = VK_BACKSPACE Then
    Begin
      If ChatTxt <> '' Then ChatTxt := Copy(ChatTxt, 1, Length(ChatTxt) - 1);
    End
    Else If ((Fl And KC_CHAR) <> 0) And (Ch >= 32) And (Length(ChatTxt) < 50) Then ChatTxt := ChatTxt + Chr(Ch);
    Exit;
  End;
  Case Vk Of
    VK_F1 : Begin ShowRules; Exit; End;
    VK_F2 : Begin Command(CM_NEW); Exit; End;
    VK_NEWLINE, VK_ENTER : Begin KeyEnter; Exit; End;
    VK_ESC : Begin KeyEsc; Exit; End;
  End;
  If Scr = SC_INFO Then
  Begin
    If Vk <> 0 Then InfoDone;
    Exit;
  End;
  If Scr = SC_WELCOME Then
  Begin
    Case Vk Of
      VK_LEFT : PlayCls := (PlayCls + NCls - 1) Mod NCls;
      VK_RIGHT : PlayCls := (PlayCls + 1) Mod NCls;
      VK_UP, VK_DOWN : PlayCls := (PlayCls + 4) Mod NCls;
      VK_TAB : GMode := (GMode + 1) Mod NModes;
      VK_BACKTAB : GMode := (GMode + NModes - 1) Mod NModes;
      VK_BACKSPACE : If PlayerName <> '' Then PlayerName := Copy(PlayerName, 1, Length(PlayerName) - 1);
    Else
      If ((Fl And KC_CHAR) <> 0) And (Ch > 32) And (Ch < 255) And (Ch <> Ord(',')) And (Ch <> Ord('=')) And
         (Length(PlayerName) < 14) Then PlayerName := PlayerName + Chr(Ch)
      Else If ((Fl And KC_CHAR) <> 0) And (Ch = 32) And (PlayerName <> '') And (Length(PlayerName) < 14) Then
        PlayerName := PlayerName + ' '
      Else KeyChar := False;
    End;
    SetMarks;
    Exit;
  End;
  If Scr = SC_OVER Then
  Begin
    KeyChar := False;
    Exit;
  End;
  { en jeu }
  Case Vk Of
    VK_UP : Begin Arrow(0); Exit; End;
    VK_DOWN : Begin Arrow(1); Exit; End;
    VK_LEFT : Begin Arrow(2); Exit; End;
    VK_RIGHT : Begin Arrow(3); Exit; End;
    VK_TAB : Begin BombReq := 1; Exit; End;
    VK_BACKTAB : Begin MineReq := 1; Exit; End;
    VK_SPACE : Begin RankHold := MaxI(RankHold, FirstHold); Exit; End;
    VK_PAUSE : Begin TogglePause; Exit; End;
  End;
  { chiffres 1 a 0 et '-' : par le code de touche (claviers AZERTY) }
  If (Sc >= $02) And (Sc <= $0C) Then
  Begin
    ItemReq := Sc - 2;
    Exit;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    C := UpCase(Chr(Ch));
    Case C Of
      'W' : Arrow(0);
      'S' : Arrow(1);
      'A' : Arrow(2);
      'D' : Arrow(3);
      'Q' : RepelReq := 1;
      'P' : TogglePause;
      ' ' : RankHold := MaxI(RankHold, FirstHold);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

Procedure PadPoll;
Var R, B, Nw, Cn, Hat, Ax, Ay : LongInt; U, Dn, L, Rt : Boolean;
Begin
  PadIn := 0; PadRank := 0;
  If (PadOk = 0) Or (PadUse = 0) Then Exit;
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
    Else
    Begin
      PadNote := 'Manette ' + IStr(PadIdx + 1) + ' d'#130'branch'#130'e.';
      If GameRunning And (NetOn = 0) Then Paused := 1;
    End;
    PadNoteT := 75;
    PadPrev := GpSt[1];
  End;
  If PadConn = 0 Then Exit;
  B := GpSt[1];
  Nw := B And Not PadPrev;
  PadPrev := B;
  Hat := GpSt[10];
  Ax := GpSt[2]; Ay := GpSt[3];
  L := ((B And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Or (Ax < -GP_DZ);
  Rt := ((B And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Or (Ax > GP_DZ);
  U := ((B And GB_UP) <> 0) Or (Hat = 7) Or (Hat = 0) Or (Hat = 1) Or (Ay > GP_DZ * 2);
  Dn := ((B And GB_DOWN) <> 0) Or ((Hat >= 3) And (Hat <= 5)) Or (Ay < -GP_DZ * 2);
  If Scr = SC_WELCOME Then
  Begin
    If (Nw And GB_LEFT) <> 0 Then PlayCls := (PlayCls + NCls - 1) Mod NCls;
    If (Nw And GB_RIGHT) <> 0 Then PlayCls := (PlayCls + 1) Mod NCls;
    If (Nw And (GB_UP Or GB_DOWN)) <> 0 Then PlayCls := (PlayCls + 4) Mod NCls;
    If (Nw And (GB_A Or GB_MENU)) <> 0 Then StartGame;
    Exit;
  End;
  If (Scr = SC_OVER) Or (Scr = SC_INFO) Then
  Begin
    If (Nw And (GB_A Or GB_MENU)) <> 0 Then KeyEnter;
    If (Nw And GB_B) <> 0 Then KeyEsc;
    Exit;
  End;
  If DemoOn <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_MENU)) <> 0 Then StartGame;
    Exit;
  End;
  If (Nw And GB_MENU) <> 0 Then TogglePause;
  If U Then PadIn := PadIn Or IN_THRUST;
  If Dn Then PadIn := PadIn Or IN_BACK;
  If L Then PadIn := PadIn Or IN_LEFT;
  If Rt Then PadIn := PadIn Or IN_RIGHT;
  If ((B And GB_A) <> 0) Or (GpSt[7] > 100) Then PadIn := PadIn Or IN_FIRE;
  If ((B And GB_X) <> 0) Or (GpSt[6] > 100) Then PadIn := PadIn Or IN_BURN;
  If (Nw And GB_B) <> 0 Then BombReq := 1;
  If (Nw And GB_LB) <> 0 Then ItemSel := (ItemSel + NIt - 1) Mod NIt;
  If (Nw And GB_RB) <> 0 Then ItemSel := (ItemSel + 1) Mod NIt;
  If (Nw And GB_Y) <> 0 Then ItemReq := ItemSel;
  If (B And GB_VIEW) <> 0 Then PadRank := 1;
End;

{ commandes du joueur pour ce pas }
Function LocalInput : LongInt;
Var In_, St, Mods, K : LongInt;
Begin
  In_ := 0;
  If TestMode <> 0 Then St := 0 Else St := KrnKbdCtl(0, 0);
  Mods := St And $0F;
  If ChatOn = 0 Then
  Begin
    If KH[0] > 0 Then In_ := In_ Or IN_THRUST;
    If KH[1] > 0 Then In_ := In_ Or IN_BACK;
    If KH[2] > 0 Then In_ := In_ Or IN_LEFT;
    If KH[3] > 0 Then In_ := In_ Or IN_RIGHT;
    If (St And 4) <> 0 Then In_ := In_ Or IN_FIRE;
    If (St And 3) <> 0 Then In_ := In_ Or IN_BURN;
    If BombReq <> 0 Then In_ := In_ Or IN_BOMB;
    If MineReq <> 0 Then In_ := (In_ Or IN_MINE) And Not IN_BURN;
    If RepelReq <> 0 Then In_ := In_ Or IN_REPEL;
  End;
  In_ := In_ Or PadIn;
  { une fleche tenue reste tenue tant qu'une touche de controle l'est
    (le clavier ne repete plus la fleche) }
  For K := 0 To 3 Do
    If (KH[K] > 0) And ((Mods = 0) Or (KH[K] > 1)) Then Dec(KH[K]);
  BombReq := 0; MineReq := 0; RepelReq := 0;
  ShowMap := Ord(((St And 8) <> 0) And (ChatOn = 0));
  If RankHold > 0 Then Dec(RankHold);
  ShowRank := Ord((RankHold > 0) Or (PadRank <> 0));
  LocalInput := In_;
End;

{ demonstration : la camera passe d'un vaisseau a l'autre (toutes les
  9 secondes, ou quand celui qu'elle suit est detruit) et montre l'Etoile
  pendant que son rayon se charge et balaie le secteur }
Procedure DemoCam;
Var I, K : LongInt;
Begin
  If (DsOn <> 0) And ((DsSt = DS_CHARGE) Or (DsSt = DS_FIRE)) Then
  Begin
    Cam := -1;
    ViewX := CenterX; ViewY := CenterY;
    Exit;
  End;
  If (Cam >= 0) And (SOn[Cam] = SO_LIVE) And (Tick Mod 300 <> 0) Then Exit;
  K := Cam;
  If K < 0 Then K := 0;
  For I := 1 To MaxShip Do
    If SOn[(K + I) Mod MaxShip] = SO_LIVE Then
    Begin
      Cam := (K + I) Mod MaxShip;
      Exit;
    End;
End;

{ un pas de partie }
Procedure PlayStep(Vis : LongInt);
Var I, In_, It : LongInt;
Begin
  In_ := 0;
  If Vis <> 0 Then In_ := LocalInput;
  It := ItemReq;
  ItemReq := -1;
  If (NetOn <> 0) And (NetHost = 0) Then
  Begin
    GuestStep;
    GuestSend(In_, It);
  End
  Else
  Begin
    If (DemoOn = 0) And (SPilot[MyShip] = PI_LOCAL) Then
    Begin
      SInp[MyShip] := In_;
      If It >= 0 Then SItemReq[MyShip] := It;
    End;
    For I := 0 To MaxShip - 1 Do
      If (SOn[I] = SO_LIVE) And (SPilot[I] = PI_BOT) Then AiThink(I);
    SimStep;
    If NetOn <> 0 Then HostSend;
  End;
  FxStep;
  If (Cam >= 0) And (SOn[Cam] = SO_NONE) Then Cam := MyShip;
  { spectateur : on suit un vaisseau encore en jeu }
  If (Cam >= 0) And (SOn[Cam] = SO_SPEC) And (Tick Mod 150 = 0) Then
    For I := 0 To MaxShip - 1 Do
      If SOn[I] = SO_LIVE Then
      Begin
        Cam := I;
        Break;
      End;
  If DemoOn <> 0 Then DemoCam
  Else If (Cam >= 0) And (Cam <> MyShip) And (SOn[MyShip] = SO_LIVE) Then Cam := MyShip;
  If (GameOver <> 0) And (OverT <= 0) Then
  Begin
    NetResult;
    If DemoOn <> 0 Then StartDemo Else FinishGame;
  End;
End;

{ la minuterie (30 ms) }
Procedure TimerTick;
Var K, Now, Steps, N, Cap, Vis, Hidden, T0 : LongInt;
Begin
  If (InDlg > 0) Or (Client = 0) Then Exit;
  If (Modal <> 0) And (NetOn = 0) Then Exit;
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  Hidden := Ord((Modal <> 0) Or (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Or
                (WinQueryActiveWindow(HWND_DESKTOP) <> Frame));
  TypeSet((Hidden = 0) And (Scr = SC_PLAY) And (DemoOn = 0));
  Vis := 1;
  If Hidden <> 0 Then
  Begin
    WasActive := 0;
    PadQuiet;
    If (NetOn = 0) And (DemoOn = 0) Then
    Begin
      LastMs := SndNow;
      Exit;
    End;
    Vis := 0;
  End
  Else If WasActive = 0 Then
  Begin
    WasActive := 1;
    Redraw;
  End;
  If Vis <> 0 Then PadPoll Else PadIn := 0;
  If NetOn <> 0 Then NetPoll;
  Now := SndNow;
  K := Now - LastMs;
  LastMs := Now;
  If (K < 0) Or (K > 1000) Then K := StepMs;
  AccMs := AccMs + K;
  Steps := AccMs Div StepMs;
  AccMs := AccMs Mod StepMs;
  { jusqu'a 7 pas par image : le temps du jeu reste juste meme a 5 images
    par seconde (machine lente ou emulee) }
  If Steps > 7 Then Steps := 7;
  If (Scr = SC_PLAY) And (Paused <> 0) And (NetOn = 0) Then
  Begin
    Steps := 0;
    { en pause, Espace montre aussi le classement }
    If RankHold > 0 Then Dec(RankHold);
    ShowRank := Ord((RankHold > 0) Or (PadRank <> 0));
    ShowMap := Ord(((KrnKbdCtl(0, 0) And 8) <> 0) And (ChatOn = 0) And (Hidden = 0));
  End;
  For N := 1 To Steps Do
    If Scr = SC_PLAY Then PlayStep(Vis)
    Else FxStep;
  If PadNoteT > 0 Then Dec(PadNoteT);
  If Vis = 0 Then Exit;
  If (Steps = 0) And (Scr = SC_PLAY) And (Paused = 0) Then Exit;
  { image : une sur deux si le dessin est trop lent }
  Inc(SkipN);
  If (RenderMs > 45) And (SkipN Mod 2 = 0) Then Exit;
  T0 := SndNow;
  Render;
  If PerfOn <> 0 Then PerfR := PerfR + SndNow - T0;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitAll(Hps);
  SetMsg;
  If Msg <> LastMsg Then
  Begin
    LastMsg := Msg;
    DrawStatus;
  End;
  Dummy := WinReleasePS(Hps);
  K := SndNow - T0;
  If (K >= 0) And (K < 2000) Then RenderMs := (RenderMs * 3 + K) Div 4;
  If PerfOn <> 0 Then
  Begin
    If PerfN = 0 Then
    Begin
      PerfT0 := SndNow; PerfMs := 0; PerfR := 0;
    End;
    Inc(PerfN); PerfMs := PerfMs + K;
    If PerfN = 101 Then
    Begin
      Log('PERF : 100 images en ' + IStr(SndNow - PerfT0) + ' ms, dessin moyen ' + IStr(PerfMs Div 101) + ' ms (calcul de l''image ' + IStr(PerfR Div 101) + ' ms), pas ' +
          IStr(Tick));
      PerfN := 0;
    End;
  End;
End;

Function MainProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; X, Y, R : LongInt;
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
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        X := S16(Lo16(Mp1)); Y := CH - 1 - S16(Hi16(Mp1));
        Case Scr Of
          SC_WELCOME :
            Begin
              R := WelcomeClick(X, Y);
              If R = 1 Then StartGame;
              SetMarks;
            End;
          SC_INFO : InfoDone;
          SC_OVER : KeyEnter;
        End;
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        Abandon;
        TypeSet(False);
        SaveIni;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST) : resultats sur COM1                                   }
{ ==================================================================== }

Var
  TOk, TBad, TN : LongInt;

Procedure Check(B : Boolean; S : String);
Begin
  Inc(TN);
  If B Then
  Begin
    Inc(TOk);
    Log('  OK     ' + S);
  End
  Else
  Begin
    Inc(TBad);
    Log('  ECHEC  ' + S);
  End;
End;

{ une place libre (rayon R tuiles) loin du centre, en points }
Procedure OpenSpot(R : LongInt; Var X, Y : LongInt);
Var Tx, Ty : LongInt;
Begin
  For Ty := 3 + R To MH - 4 - R Do
    For Tx := 3 + R To MW - 4 - R Do
      If FreeArea(Tx, Ty, R) And Not InSafe(Tx * TS * UP, Ty * TS * UP) Then
        If AbsI(Tx * TS - CenterX) + AbsI(Ty * TS - CenterY) > 600 Then
        Begin
          X := Tx * TS + 8; Y := Ty * TS + 8;
          Exit;
        End;
  X := CenterX; Y := CenterY + 400;
End;

Procedure TWorld(Mode, NB : LongInt);
Var K : LongInt;
Begin
  SimOnly := 1; NetOn := 0; NetHost := 0; DemoOn := 0;
  GMode := Mode;
  SetupMode(Mode);
  MyShip := 0; FirstBot := 1;
  SetupShip(0, PI_LOCAL, TeamOf(Mode, 0), 1, 0, 'Essai');
  For K := 1 To NB Do SetupShip(K, PI_BOT, TeamOf(Mode, K), K Mod NCls, 2, BotNames[K]);
  For K := 0 To MaxShip - 1 Do SSpawnT[K] := 0;
  Tick := 0;
End;

Procedure Park(I, X, Y : LongInt);
Begin
  SX[I] := X * UP; SY[I] := Y * UP; SVX[I] := 0; SVY[I] := 0; SA[I] := 0; SInp[I] := 0; SSpawnT[I] := 0;
  SShieldT[I] := 0; SE[I] := SEMax[I]; SOn[I] := SO_LIVE;
End;

Function ShotCount(Kind : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxShot - 1 Do If PK[K] = Kind Then Inc(N);
  ShotCount := N;
End;

Procedure Steps(N : LongInt);
Var K, I : LongInt;
Begin
  For K := 1 To N Do
  Begin
    For I := 0 To MaxShip - 1 Do
      If (SOn[I] = SO_LIVE) And (SPilot[I] = PI_BOT) Then AiThink(I);
    SimStep;
  End;
End;

Procedure RunTests;
Var X, Y, K, E0, S0, S1, B0, I, J, N, A, Sp, Ok, Tx, Ty, Mx : LongInt;
    KpX, KpA, KpE, KpS : Array[0..MaxShip - 1] Of LongInt; Nm : String;
Begin
  TOk := 0; TBad := 0; TN := 0;
  Log('ZEROSPACE /TEST : debut');
  { ---- cartes ---- }
  BuildMap(False);
  Check((MW = 257) And (WorldW = 257 * TS) And (PoN = 8), 'grande arene 257 x 257 tuiles, 8 portails');
  Ok := 1;
  For Y := 0 To MH - 1 Do
    For X := 0 To MW - 1 Do
      If TileAt(X, Y) <> TileAt(MW - 1 - X, MH - 1 - Y) Then Ok := 0;
  Check(Ok <> 0, 'carte symetrique (4 equipes a egalite)');
  BuildMap(True);
  Check(MW = 65, 'arene du duel 65 x 65 tuiles');
  { ---- physique ---- }
  TWorld(GM_CHAOS, 1);
  DsOn := 0; DsSt := DS_DEAD;
  OpenSpot(6, X, Y);
  Park(0, X, Y); Park(1, X + 3000, Y);
  SPilot[1] := PI_LOCAL;
  SVX[0] := 500;
  Steps(10);
  Check((SVX[0] = 500) And (SX[0] = X * UP + 5000), 'aucune friction : vitesse constante sans poussee');
  Park(0, X, Y);
  SInp[0] := IN_THRUST;
  Steps(3);
  Check(SVX[0] = 3 * AccelOf(0), 'poussee : acceleration ' + IStr(AccelOf(0)) + ' par pas');
  Park(0, X, Y);
  SVX[0] := MaxSpd(0) - 10; SInp[0] := IN_THRUST;
  Steps(4);
  Sp := ISqrt(SVX[0] * SVX[0] + SVY[0] * SVY[0]);
  Check(Sp <= MaxSpd(0), 'vitesse maximale respectee (' + IStr(Sp) + ' <= ' + IStr(MaxSpd(0)) + ')');
  Park(0, X, Y);
  For K := -3 To 3 Do SetTile(X Div TS + 3, Y Div TS + K, T_WALL);
  SVX[0] := 800; SInp[0] := 0;
  Steps(12);
  Check(SVX[0] = -440, 'reflexion sur un mur (vitesse -800 x 55 %)');
  For K := -3 To 3 Do SetTile(X Div TS + 3, Y Div TS + K, T_EMPTY);
  Park(0, X, Y);
  A := SA[0];
  SInp[0] := IN_RIGHT;
  Steps(2);
  Check(SA[0] = (A + 2 * RotOf(0)) And (ANG - 1), 'rotation');
  { ---- energie ---- }
  Park(0, X, Y);
  SE[0] := 50000; SInp[0] := 0;
  Steps(33);
  E0 := SE[0] - 50000;
  Check((E0 >= 4900) And (E0 <= 5000), 'recharge de 50 par seconde (' + IStr(E0 Div 100) + ' en 33 pas)');
  Check(EMaxOf(0) <= 100000, 'energie maximale de 1000 au plus');
  Park(0, X, Y);
  SGun[0] := 1;
  E0 := SE[0] - 1000; SE[0] := E0;
  B0 := ShotCount(PK_BULLET);
  SInp[0] := IN_FIRE;
  Steps(1);
  Check((ShotCount(PK_BULLET) = B0 + 1) And (SE[0] = E0 - 2500 + RechOf(0)), 'tir : cout 25 (' + IStr((E0 + RechOf(0) - SE[0]) Div 100) + ')');
  Park(0, X, Y);
  SE[0] := 2000; SFireT[0] := 0;
  B0 := ShotCount(PK_BULLET);
  SInp[0] := IN_FIRE;
  Steps(1);
  Check(ShotCount(PK_BULLET) = B0, 'tir refuse si l''energie ne suffit pas');
  Park(0, X, Y);
  E0 := SE[0] - 1000; SE[0] := E0;
  SInp[0] := IN_BOMB;
  Steps(1);
  Check((ShotCount(PK_BOMB) = 1) And (SE[0] = E0 - 15000 + RechOf(0)), 'bombe : cout 150');
  For K := 0 To MaxShot - 1 Do PK[K] := 0;
  Park(0, X, Y);
  E0 := SE[0] - 1000; SE[0] := E0; SBombT[0] := 0;
  SInp[0] := IN_MINE;
  Steps(1);
  Check((ShotCount(PK_MINE) = 1) And (SE[0] = E0 - 20000 + RechOf(0)), 'mine : cout 200');
  For K := 1 To 10 Do
  Begin
    SBombT[0] := 0; SE[0] := SEMax[0]; SInp[0] := IN_MINE;
    Steps(1);
  End;
  Check(ShotCount(PK_MINE) = ClsMines[SCls[0]], 'mines limitees (' + IStr(ClsMines[SCls[0]]) + ' pour ' + ClsName[SCls[0]] + ')');
  For K := 0 To MaxShot - 1 Do PK[K] := 0;
  Park(0, X, Y);
  SInp[0] := IN_BURN;
  E0 := SE[0] - 10000; SE[0] := E0;
  Steps(1);
  Check((SE[0] = E0 - 300 + RechOf(0)) And (SBurn[0] <> 0), 'postcombustion : 100 par seconde');
  { ---- armes et degats ---- }
  Park(0, X, Y); Park(1, X + 60, Y);
  SGun[0] := 1; SGunL[0] := 1;
  SE[1] := SEMax[1] - 20000;
  E0 := SE[1];
  SInp[0] := IN_FIRE;
  Steps(1);
  SInp[0] := 0;
  Steps(8);
  Check(E0 - SE[1] = 10000 - 9 * RechOf(1), 'projectile : 100 de degats (' + IStr((E0 - SE[1] + 9 * RechOf(1)) Div 100) + ')');
  Park(1, X + 60, Y);
  E0 := SE[1];
  Explosion(X + 60, Y, 60, 400, 0);
  Check(E0 - SE[1] = 40000, 'bombe : 400 au centre');
  Park(1, X + 60, Y);
  E0 := SE[1];
  Explosion(X + 30, Y, 60, 400, 0);
  Check(E0 - SE[1] = 20000, 'bombe : degats decroissants avec la distance (200 a mi-rayon)');
  Park(1, X + 60, Y);
  SShieldT[1] := 100;
  E0 := SE[1];
  Damage(1, 300, 0);
  Check(E0 - SE[1] = 10000, 'bouclier : degats divises par trois');
  { ---- pointage ---- }
  Park(0, X, Y); Park(1, X + 60, Y);
  S0 := SScore[0]; S1 := SScore[1]; K := SKills[0];
  Damage(1, 5000, 0);
  Check((SOn[1] = SO_DEAD) And (SScore[0] = S0 + 100) And (SScore[1] = S1 - 25) And (SKills[0] = K + 1),
        'ennemi detruit +100, detruit -25');
  Check(KlA[0] = SName[0], 'journal : "' + KlA[0] + ' a detruit ' + KlB[0] + '"');
  S0 := SScore[0];
  KillShip(0, 0);
  Check(SScore[0] = S0 - 50, 'autodestruction -50');
  { reapparition }
  N := 0;
  For K := 1 To 200 Do
  Begin
    SimStep;
    If (N = 0) And (SOn[1] = SO_LIVE) Then N := K;
  End;
  Check((N > 90) And (SOn[1] = SO_LIVE) And (SE[1] >= SEMax[1] - 20000), 'reapparition apres ' + IStr(N) + ' pas');
  { aide et allie (equipes) }
  TWorld(GM_TEAMS, 3);
  DsOn := 0; DsSt := DS_DEAD;
  OpenSpot(6, X, Y);
  For K := 0 To 3 Do Park(K, X + K * 40, Y);
  For K := 1 To 3 Do SPilot[K] := PI_LOCAL;
  { 0 et 2 equipe 0, 1 et 3 equipe 1 }
  S0 := SScore[2];
  Damage(1, 50, 2);
  S1 := SScore[0];
  Damage(1, 5000, 0);
  Check((SScore[2] = S0 + 25) And (SScore[0] = S1 + 100), 'aide +25');
  S0 := SScore[0];
  KillShip(2, 0);
  Check(SScore[0] = S0 - 100, 'allie detruit -100');
  S0 := SScore[0];
  EndGame(0, -1);
  Check((SScore[0] = S0 + 1000) And (SWins[0] = 1), 'victoire +1000');
  { ---- capsules ---- }
  TWorld(GM_CHAOS, 0);
  OpenSpot(4, X, Y);
  Park(0, X, Y);
  NBon := 6;
  For K := 0 To 5 Do
  Begin
    BOn[K] := 1; BK[K] := K; BX[K] := X; BY[K] := Y + 300;
  End;
  SE[0] := 10000; S0 := SScore[0];
  TakeCapsule(0, CP_BLUE);
  Check((SE[0] = SEMax[0]) And (SScore[0] = S0 + 10) And (BOn[CP_BLUE] = 0), 'capsule bleue : energie, +10');
  A := SGunL[0];
  TakeCapsule(0, CP_RED);
  Check(SGunL[0] = A + 1, 'capsule rouge : canon ameliore');
  A := SUpSpd[0];
  TakeCapsule(0, CP_YELLOW);
  Check((SUpSpd[0] = A + 1) And (MaxSpd(0) > 620 + 150 * ClsSpd[SCls[0]]), 'capsule jaune : vitesse');
  TakeCapsule(0, CP_WHITE);
  Check(SShieldT[0] = 180, 'capsule blanche : bouclier');
  N := 0;
  For K := 0 To NIt - 1 Do N := N + SIt[K];
  A := SAb[0];
  TakeCapsule(0, CP_VIOLET);
  J := 0;
  For K := 0 To NIt - 1 Do J := J + SIt[K];
  Check((J = N + 1) Or (SAb[0] <> A), 'capsule violette : equipement');
  A := SUpSpd[0] + SUpRot[0] + SUpRch[0] + SUpEne[0] + SGunL[0] + SBombL[0] + SGun[0] + SBounce[0];
  TakeCapsule(0, CP_GREEN);
  Check(SUpSpd[0] + SUpRot[0] + SUpRch[0] + SUpEne[0] + SGunL[0] + SBombL[0] + SGun[0] + SBounce[0] <> A,
        'capsule verte : amelioration au hasard');
  Park(0, X, Y);
  BOn[0] := 1; BK[0] := CP_BLUE; BX[0] := X + 5; BY[0] := Y;
  SE[0] := 20000;
  Steps(1);
  Check((BOn[0] = 0) And (SE[0] = SEMax[0]), 'capsule ramassee en passant dessus');
  { objets }
  Park(0, X, Y);
  SE[0] := 30000; SIt[IT_REPAIR] := 1; SItemT[0] := 0;
  UseItem(0, IT_REPAIR);
  Check((SE[0] > 30000) And (SIt[IT_REPAIR] = 0), 'reparation');
  { ---- zones securisees ---- }
  TWorld(GM_CHAOS, 1);
  Park(0, SafeX1[0] + 60, SafeY1[0] + 60);
  Park(1, SafeX1[0] + 100, SafeY1[0] + 60);
  B0 := ShotCount(PK_BULLET);
  SPilot[1] := PI_LOCAL;
  SInp[0] := IN_FIRE;
  Steps(1);
  E0 := SE[1];
  Damage(1, 500, 0);
  Check((ShotCount(PK_BULLET) = B0) And (SE[1] = E0), 'zone securisee : ni tir ni degat');
  { ---- l'Etoile ---- }
  TWorld(GM_CHAOS, 1);
  SPilot[1] := PI_LOCAL;
  Check(DsOn <> 0, 'Etoile presente en Chaos');
  For K := 0 To DsTur - 1 Do TrHP[K] := 0;
  DsT := 1;
  Steps(1);
  Check((DsSt = DS_CHARGE) And (Banner = StarName + ' charge son rayon !'), 'Etoile : avertissement "' + Banner + '"');
  Check(Copy(StarName, 3, 1) = Chr(144), 'nom de l''Etoile avec E majuscule accentue (CP850 #144)');
  Steps(133);
  Check(DsSt = DS_FIRE, 'Etoile : le rayon part apres la charge');
  DishPos(Tx, Ty);
  Park(1, Tx + CosA(DsBeamA) * 150 Div 1024, Ty + SinA(DsBeamA) * 150 Div 1024);
  SShieldT[1] := 200;
  K := SDeaths[1];
  Steps(1);
  Check(SDeaths[1] = K + 1, 'Etoile : le rayon detruit le vaisseau, bouclier compris (' + IStr(SX[1] Div UP - Tx) + ',' + IStr(SY[1] Div UP - Ty) + ')');
  S0 := SScore[0];
  DsSt := DS_IDLE; DsT := 500; DsHP := 2500;
  Park(0, CenterX + 300, CenterY + 300);
  DishPos(Tx, Ty);
  { tirs sur la parabole }
  For K := 1 To 30 Do DsHit(100, 0);
  Check((DsSt = DS_DEAD) And (SScore[0] >= S0 + 500), 'Etoile detruite par sa parabole : +500');
  Steps(1801 + 301);
  Check(DsSt = DS_IDLE, 'Etoile reconstruite');
  Check(DsTouch(CenterX + DsR - 10, CenterY) = 1, 'Etoile : la coque arrete les tirs (' + IStr(DsTouch(CenterX + DsR - 10, CenterY)) + ')');
  Check(DsTouch(Tx, Ty) = 2, 'Etoile : point faible (parabole) (' + IStr(DsTouch(Tx, Ty)) + ' ' + IStr(Tx - CenterX) + ',' + IStr(Ty - CenterY) + ')');
  { ---- robots ---- }
  Seed := 777;
  TWorld(GM_CHAOS, 7);
  SPilot[0] := PI_BOT; SLvl[0] := 4;
  For K := 0 To 7 Do
  Begin
    KpX[K] := SX[K]; SLvl[K] := 1 + K Mod 4;
  End;
  Steps(3000);
  N := 0; J := 0;
  For K := 0 To 7 Do
  Begin
    N := N + SKills[K];
    If SX[K] <> KpX[K] Then Inc(J);
  End;
  Check(J >= 7, 'robots : ils se deplacent (' + IStr(J) + '/8)');
  Check(N > 0, 'robots : ' + IStr(N) + ' destructions en 90 s (Chaos)');
  Seed := 778;
  TWorld(GM_SURV, 0);
  SPilot[0] := PI_BOT; SLvl[0] := 4;
  Steps(400);
  Check(Wave >= 1, 'survie : vague ' + IStr(Wave));
  Seed := 779;
  TWorld(GM_DUEL, 1);
  SPilot[0] := PI_BOT; SLvl[0] := 4; SLvl[1] := 4;
  K := 0;
  While (GameOver = 0) And (K < 40000) Do
  Begin
    Steps(100);
    K := K + 100;
  End;
  Check((GameOver <> 0) And ((SDuelW[0] >= 5) Or (SDuelW[1] >= 5)), 'duel : fin en 5 manches (' + IStr(SDuelW[0]) + '-' +
        IStr(SDuelW[1]) + ', ' + IStr(K) + ' pas)');
  Seed := 780;
  TWorld(GM_TEAMS, 7);
  SPilot[0] := PI_BOT;
  Steps(1500);
  Check(TeamKills[0] + TeamKills[1] > 0, 'equipes : ' + IStr(TeamKills[0]) + ' - ' + IStr(TeamKills[1]));
  { ---- drapeau, domination ---- }
  TWorld(GM_CTF, 1);
  SPilot[1] := PI_LOCAL;
  Park(0, BaseX[1], BaseY[1]);
  Steps(1);
  Check((FlSt[1] = 1) And (SFlag[0] = 1), 'drapeau adverse pris');
  S0 := SScore[0];
  Park(0, BaseX[0], BaseY[0]);
  Steps(1);
  Check((TeamPts[0] = 1) And (SScore[0] = S0 + 500), 'drapeau rapporte : +500');
  TWorld(GM_DOM, 1);
  SPilot[1] := PI_LOCAL;
  Park(1, BaseX[1], BaseY[1]);
  Park(0, ZnX[1], ZnY[1]);
  S0 := SScore[0];
  Steps(95);
  Check((ZnOwn[1] = 0) And (SScore[0] = S0 + 200), 'zone prise : +200 (' + IStr(ZnOwn[1]) + ' ' + IStr(ZnProg[1]) + ' ' + IStr(ZnBy[1]) + ' ' + IStr(SScore[0] - S0) + ' n' + IStr(ZnN) + ' t' + IStr(STeam[0]) + ' on' + IStr(SOn[0]) + ' d' + IStr(SX[0] Div UP - ZnX[1]) + ',' + IStr(SY[0] Div UP - ZnY[1]) + ')');
  { ---- paquets reseau ---- }
  Seed := 900;
  TWorld(GM_TEAMS, 15);
  SimOnly := 1;
  Steps(200);
  For K := 0 To MaxShot - 1 Do
    If PK[K] = 0 Then
    Begin
      PK[K] := PK_BULLET; POw[K] := 1; PX[K] := 1000 * UP; PY[K] := 1000 * UP; PVX[K] := 3000; PVY[K] := -100;
    End;
  EncodeS;
  N := NetPos;
  Check((N > 100) And (N < 1024), 'paquet S : ' + IStr(N) + ' octets (16 vaisseaux)');
  For K := 0 To 1023 Do RxB[K] := NetBuf[K];
  For K := 0 To MaxShip - 1 Do
  Begin
    KpX[K] := SX[K]; KpA[K] := SA[K]; KpE[K] := SE[K] Div 100; KpS[K] := SScore[K];
  End;
  Nm := SName[NetNameI]; I := NetNameI;
  For K := 0 To MaxShip - 1 Do
  Begin
    SX[K] := 0; SA[K] := 0; SE[K] := 0; SScore[K] := 0; SOn[K] := SO_NONE;
  End;
  SName[I] := '';
  NetMode := GMode;
  ApplyS(N);
  Ok := 1;
  For K := 0 To MaxShip - 1 Do
    If (AbsI(SX[K] - KpX[K]) > 32) Or (SA[K] <> KpA[K]) Or (SE[K] Div 100 <> KpE[K]) Or (SScore[K] <> KpS[K]) Then Ok := 0;
  Check((Ok <> 0) And (SName[I] = Nm), 'paquet S : positions, energie, scores et noms relus');
  EncodeT;
  N := NetPos;
  For K := 0 To 1023 Do RxB[K] := NetBuf[K];
  Check((N < 1024) And (RxB[1] = 125), 'paquet T : ' + IStr(RxB[1]) + ' projectiles en ' + IStr(N) + ' octets');
  ApplyT(N);
  Check((PK[0] <> 0) And (PK[125] = 0), 'paquet T relu');
  EvLen := 0; NetOn := 1; NetHost := 1;
  FxKill('Vega', 'Rigel', C_TEAM, C_TEAM + 1);
  FxBanner('Essai', C_RED, 40);
  NetOn := 0; NetHost := 0;
  EncodeE;
  N := NetPos;
  For K := 0 To 1023 Do RxB[K] := NetBuf[K];
  KlA[0] := ''; Banner := '';
  ApplyE(N);
  Check((KlA[0] = 'Vega') And (KlB[0] = 'Rigel') And (Banner = 'Essai') And (EvLen = 0), 'paquet E : journal et bandeau');
  PlayerName := 'Invite'; PlayCls := 3; ItemSeq := 0; NetIOut := 255; NetInT := 99; NetLastIn := -1;
  GuestSend(IN_THRUST Or IN_FIRE, IT_SHIELD);
  N := NetPos;
  For K := 0 To 1023 Do RxB[K] := NetBuf[K];
  SPilot[2] := PI_REMOTE; NetSeqIn[2] := -1; SItemReq[2] := -1;
  HostGotI(2, N);
  Check((SInp[2] = IN_THRUST Or IN_FIRE) And (SItemReq[2] = IT_SHIELD) And (SName[2] = 'Invite') And (SNextCls[2] = 3),
        'paquet I : commandes, objet, vaisseau, nom');
  SItemReq[2] := -1;
  HostGotI(2, N);
  Check(SItemReq[2] = -1, 'paquet I : un objet n''est demande qu''une fois');
  MyShip := 3;
  EncodeP(3);
  N := NetPos;
  For K := 0 To 1023 Do RxB[K] := NetBuf[K];
  For K := 0 To NIt - 1 Do SIt[3 * NIt + K] := 0;
  SIt[3 * NIt + IT_TELE] := 0;
  ApplyP(N);
  Check(SIt[3 * NIt + IT_SHIELD] > 0, 'paquet P : inventaire');
  MyShip := 0;
  Log('ZEROSPACE /TEST : ' + IStr(TN) + ' essais, ' + IStr(TOk) + ' OK, ' + IStr(TBad) + ' ECHEC');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Flg, Sw, Sh, FrW, FrH, M, K, E, X, Y, StartScr, ModeArg : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  FxSeed := 99;
  Msg := ''; LastMsg := '-'; Banner := ''; BannerT := 0; ItemMsg := ''; ItemMsgT := 0;
  Tick := 0; Client := 0; Frame := 0; Hps := 0;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Modal := 0; Paused := 0; InDlg := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant;
  MdmFn := 0; FontH := 0; Diff := 2; NBots := 7; NTeams := 2; GMode := GM_CHAOS; PlayCls := 0; Games := 0;
  PlayerName := 'Pilote'; DemoOn := 0; NoIni := 0; StartScr := 0; ModeArg := -1;
  NetOn := 0; NetHost := 0; NetMe := 0; NetMod := 0; NetH := 0; SimOnly := 0; EvLen := 0;
  Cam := 0; MyShip := 0; RadarMap := -1; BigMap := -1; ItemSel := 0; RenderMs := 0; SkipN := 0; PerfOn := 0; PerfN := 0;
  FirstHold := 19; RepHold := 5; TypeOn := 0; PadIn := 0; PadRank := 0;
  GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; GmId := -1; GmReported := 1;
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0;
  PadConn := 0; PadPrev := 0; PadPend := 0; PadOff := 0; RumbleT := 0; RumbleBig := 0;
  PadNote := ''; PadNoteT := 0;
  For K := 0 To NSnd - 1 Do SndLen[K] := 0;
  For K := 0 To NHigh - 1 Do
  Begin
    HsS[K] := 0; HsN[K] := '';
  End;
  ResetInput;
  IniPathSet;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If S = '/NOINI' Then NoIni := 1;
    If S = '/PERF' Then PerfOn := 1;
    If S = '/TEST' Then TestMode := 1;
  End;
  If (TestMode = 0) And (NoIni = 0) Then LoadIni;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If (Length(S) > 8) And (Copy(S, 1, 8) = '/ROBOTS:') Then
    Begin
      Val(Copy(S, 9, 20), NBots, E);
      NBots := Clamp(NBots, 0, MaxShip - 1);
    End;
    If (Length(S) > 10) And (Copy(S, 1, 10) = '/VAISSEAU:') Then
    Begin
      Val(Copy(S, 11, 20), PlayCls, E);
      PlayCls := Clamp(PlayCls - 1, 0, NCls - 1);
    End;
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/ECRAN:') Then Val(Copy(S, 8, 20), StartScr, E);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/MODE:') Then
    Begin
      Val(Copy(S, 7, 20), ModeArg, E);
      GMode := Clamp(ModeArg - 1, 0, NModes - 1);
    End;
    If S = '/DEMO' Then DemoOn := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
  End;
  InitTrig;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MakeSounds;
  MdmInit;
  GmLoad;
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
  InitDim;
  MakeSprites;
  MakeIcons;
  MakeStar;
  MakeTiles;
  InitStars;
  Dummy := WinRegisterClass(Hab, Z('ZEROSPACE'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('ZEROSPACE'), Z2('ZeroSpace'), 0, 0, 0,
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
  Scr := SC_WELCOME;
  BuildMap(False);
  ViewX := CenterX; ViewY := CenterY;
  If DemoOn <> 0 Then StartDemo
  Else
    Case StartScr Of
      1 : StartGame;
      2 : ShowInfo(0);
      3 : ShowInfo(1);
    End;
  SetMarks;
  LastMs := SndNow; AccMs := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, StepMs);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  TypeSet(False);
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := DllCall(FnClose, 0, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
