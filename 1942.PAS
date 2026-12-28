{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026 (prototype), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: 1942 - Aviation de 1942, jeu de tir a defilement vertical pour
                le Presentation Manager d'OS2-Zero (dossier Jeux du bureau).
}

Program AVIA1942;

{$R-,S-,I-}
{$OPTIMIZATION REGVAR,PEEPHOLE}

{ Compilation : OS2PC 1942.PAS   (produit 1942.EXE)

  Realise a partir du prototype 1942.PAS du depot 7iles (un chasseur au
  dessus du Pacifique, trois sortes d'ennemis, des loopings, des nuages).
  Le jeu suit les regles du 1942 de la console NES ; les dessins, les
  vagues et les noms sont propres a OS2-Zero.

  Regles :
  - 32 etapes. Chaque etape commence par le decollage d'un porte-avions et
    finit par l'appontage sur un autre ; entre les deux, l'ocean, des iles
    et des nuages defilent et les escadrilles ennemies attaquent par vagues
    (par le haut, par les cotes, et parfois par l'arriere).
  - Le chasseur a deux canons. Il peut faire 3 loopings par etape (touche
    X) : pendant la boucle il est intouchable mais ne tire pas. Un avion
    perdu remet les loopings a 3.
  - Une escadrille rouge de 5 chasseurs passe deux fois par etape : si elle
    est abattue en entier, le dernier laisse une medaille POW dont la couleur
    donne l'effet : rouge, quatre canons (tir large) ; bleu, deux ailiers
    qui volent et tirent a cote du chasseur (ils sont perdus s'ils sont
    touches) ; blanc, tous les ennemis de l'ecran detruits ; jaune, un
    looping de plus ; vert, un avion de plus ; gris, 1 000 points.
  - Bombardiers moyens a partir de l'etape 3 ; a la fin des etapes 4, 8,
    12... une forteresse volante (grand bombardier a quatre moteurs) doit
    etre abattue avant l'appontage ; elle repart si on la laisse filer.
  - A l'appontage, le taux d'avions abattus donne une prime (100 points par
    pour cent, 10 000 de plus a 100 %).
  - Points : chasseur 50, chasseur rouge 100, piqueur 100, bombardier
    moyen 1 000, forteresse 10 000. Avion de plus a 20 000 et 80 000 points,
    puis tous les 100 000.

  Fenetre de Presentation Manager avec menus et apparence d'OS/2 : le
  champ de jeu (256 x 400 points, image en memoire recopiee par GpiDrawBits)
  et a cote un panneau gris d'OS/2 (score, record, etape, avions, loopings,
  armes, avions abattus, carte de l'etape), barre d'etat en bas. Le fond
  (ocean, iles avec plages et jungle, haut-fonds, porte-avions et sillage)
  est fabrique ligne par ligne dans un tampon circulaire au fil du
  defilement ; les avions ont une ombre portee sur la mer, les petits
  chasseurs sont dessines tournes dans 32 directions (calculees au
  demarrage), le looping et le decollage sont des mises a l'echelle.
  Le jeu avance au temps reel (un pas = 40 ms, jusqu'a 4 pas de rattrapage
  si l'image est lente a produire).

  Clavier : fleches (voler), Espace (tirer, si le tir automatique est
  arrete), X ou L (looping), Entree (commencer), P ou Echap (pause), F2
  (nouvelle partie), F1 (regles). Le Presentation Manager n'envoie pas le
  relachement des touches : une fleche reste enfoncee tant que la
  repetition du clavier arrive.
  Options : niveau (facile, normal, difficile), tir automatique, son,
  demonstration (l'ordinateur pilote).
  Parametres : /SEED:n ; /AUTO (demonstration) ; /ETAPE:n (commencer a
  l'etape n) ; /NOSOUND ; /TEST (dessins, vagues des 32 etapes, collisions,
  loopings, medailles, forteresse, parties pilotees par l'ordinateur ;
  resultats sur le port serie COM1) ; /BENCH (demande 340 : mesure, sans
  fenetre ni son, des dessins, du fond des etapes, d'une partie avec image,
  du panneau et de la simulation seule, trois tours ; temps et empreintes
  sur COM1). Sans MDM.DLL (composant Multimedia non installe), le jeu est
  muet.

  Manette de jeu (menu Manette) : GAMEPAD.DLL est chargee au demarrage
  par DosLoadModule et ses fonctions sont cherchees par nom
  (DosQueryProcAddr : GpOpen, GpClose, GpCount, GpPoll, GpInfo, GpRumble,
  GpHostCount), puis appelees par GpCall (adresse dans un registre, comme
  MdmPlay). Sans la DLL, ou sans manette branchee, le jeu se joue comme
  avant au clavier (le menu Manette est alors grise, sauf "Etat de la
  manette..."). GpOpen est appele une fois (pas en mode /TEST), GpPoll a
  chaque tic de la minuterie (WM_TIMER, 40 ms) quand le jeu est actif et
  GpClose en sortant. Commandes : stick gauche : vol libre, analogique
  (zone morte, vitesse proportionnelle a l'inclinaison, plus ou moins
  grande selon la sensibilite) ; croix : vol comme les fleches ; A ou
  gachette droite (RT) : tirer (si le tir automatique est arrete) ; B ou
  X : looping ; A : commencer, reprendre ou rejouer (comme Entree) ;
  Menu (Start) : pause, ou commencer depuis l'ecran titre ; Affichage
  (View/Back) : nouvelle partie, confirmee dans le jeu par A (B ou Menu :
  non) si une partie est en cours. Vibrations : une forte secousse quand
  l'avion est abattu et quand une forteresse volante tombe, une petite
  pour un bombardier abattu ou un ailier perdu, une toute petite pour un
  chasseur abattu, une legere pour une medaille POW ramassee (rien pendant
  la demonstration). Une manette debranchee pendant le vol met la partie
  en pause avec un message ; rebranchee, Menu, A ou P reprend. Reglages
  (en memoire, comme les autres options) : utiliser la manette,
  vibrations, sensibilite lente, normale ou rapide, manette 1 a 4. Pendant
  une boite de message, un menu ouvert ou quand la fenetre n'est pas
  active, la manette n'est pas lue et les vibrations sont coupees. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
  VK_DOWN = $18; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21; VK_PAUSE = $0D;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_PAUSE = 102; CM_QUIT = 103;
  CM_LV0 = 201; CM_LV1 = 202; CM_LV2 = 203; CM_AUTOF = 204; CM_SOUND = 205; CM_DEMO = 206;
  CM_RULES = 301; CM_KEYS = 302; CM_ABOUT = 303;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_SENS1 = 411; CM_SENS2 = 412; CM_SENS3 = 413;
  CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  MIA_DISABLED = $4000;
  { manette (GAMEPAD.DLL) : boutons de TGpState, zone morte du stick }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 8000;

  FW = 256; FH = 400;            { champ de jeu }
  PX0 = 264; PW = 168;           { panneau a droite du champ }
  BW = 432; BH = 400; OX = 8; OY = 8;
  CWant = 448; CHWant = 436;
  RBN = 512;                     { lignes du tampon circulaire du fond }
  NStage = 32;

  { palette : 0..15 fond, 16..31 fond a l'ombre, 32..47 sous un voile de nuage, 48..63 sous un nuage epais }
  C_SEA0 = 0; C_SEA1 = 1; C_SEA2 = 2; C_FOAM = 3; C_SHAL = 4; C_SHAL2 = 5; C_SAND = 6; C_SAND2 = 7;
  C_JUN = 8; C_JUN2 = 9; C_JUN3 = 10; C_ROCK = 11; C_DECK = 12; C_HULL = 13; C_MARK = 14; C_DARK = 15;
  C_BLACK = 64; C_WHITE = 65; C_PL1 = 66; C_PL2 = 67; C_PL3 = 68; C_CANOPY = 69; C_PROP = 70;
  C_EN1 = 71; C_EN2 = 72; C_EN3 = 73; C_RED1 = 74; C_RED2 = 75; C_RED3 = 76;
  C_KH1 = 77; C_KH2 = 78; C_KH3 = 79; C_BS1 = 80; C_BS2 = 81; C_BS3 = 82; C_BLUE = 83;
  C_BUL1 = 84; C_BUL2 = 85; C_EBUL = 86; C_EBUL2 = 87;
  C_EXP1 = 88; C_EXP2 = 89; C_EXP3 = 90; C_EXP4 = 91; C_SMOKE = 92;
  C_POWR = 93; C_POWB = 94; C_POWW = 95; C_POWY = 96; C_POWG = 97; C_POWS = 98;
  C_PANEL = 99; C_PDARK = 100; C_PWHITE = 101; C_PBLACK = 102; C_PNAVY = 103; C_PLCD = 104; C_PRED = 105;
  C_PGREEN = 106; C_GOLD = 107; C_YEL = 108; C_PROP2 = 109; C_LCDT = 110; C_LCDD = 111;

  { variantes de couleurs des dessins (a, b, c) }
  V_PLAYER = 0; V_GREEN = 1; V_RED = 2; V_KHAKI = 3; V_BOSS = 4; V_FLASH = 5; V_ESCORT = 6; V_GRAY = 7;

  { dessins (lignes de SprRow) }
  SP_PLAYER = 0; SP_SMALL = 1; SP_MEDIUM = 2; SP_BIG = 3; SP_ROT = 4;   { SP_ROT.. : petit chasseur tourne }
  NRot = 32;

  { sortes d'ennemis }
  K_FIGHTER = 0; K_RED = 1; K_DIVER = 2; K_MEDIUM = 3; K_BOSS = 4;
  MaxE = 40; MaxPS = 40; MaxEB = 80; MaxX = 24; MaxCl = 6; MaxIsl = 24; MaxW = 64;

  { etats }
  S_TAKEOFF = 1; S_FLY = 2; S_LANDING = 3; S_TALLY = 4; S_OVER = 5; S_WIN = 6;

  { medailles POW }
  W_QUAD = 0; W_ESCORT = 1; W_BOMB = 2; W_LOOP = 3; W_LIFE = 4; W_PTS = 5;

  C_SHADOW = C_BLACK;
  SndRate = 11025;
  NSprRow = 106;
  { P : ligne 0, 25 x 21 }
  { E : ligne 21, 15 x 13 }
  { MB : ligne 34, 35 x 28 }
  { GB : ligne 62, 67 x 44 }
  SprRow : Array[0..105] Of String[67] = (
    '......ppp.......ppp......',
    '.......k.........k.......',
    '......bab.......bab......',
    '......aca...c...aca......',
    '......aca..cac..aca......',
    '......aca..cgc..aca......',
    '......aca.cgwgc.aca......',
    '......aca.aggga.aca......',
    '.bccccacaccagaccacaccccb.',
    'baaaaaaaaaaaaaaaaaaaaaaab',
    '.bbbuwubbbbaaabbbbuwubbb.',
    '..bbbbabbb.aba.bbbabbbb..',
    '......aba..aba..aba......',
    '......aba...b...aba......',
    '......aba.......aba......',
    '......aba.......aba......',
    '......aba.......aba......',
    '......aba.......aba......',
    '...ccccacacccccacacccc...',
    '...bbbbbbbbbbbbbbbbbbb...',
    '.......b.........b.......',
    '......ppp......',
    '.......k.......',
    '......bab......',
    '......aca......',
    '.....bagab.....',
    '.ccccaagaacccc.',
    'baaaaaaaaaaaaab',
    '.bbyybbabbyybb.',
    '......aba......',
    '......aba......',
    '.....cabac.....',
    '....bbbabbb....',
    '.......b.......',
    '......pppppp...........pppppp......',
    '........kk......ccc......kk........',
    '........cc.....aaaaa.....cc........',
    '.......aaaa....aggga....aaaa.......',
    '.......aaac....agwga....caaa.......',
    '.......aaac....agwga....caaa.......',
    '.......aaac...bagggab...caaa.......',
    '.......aaac...baaaaab...caaa.......',
    '..cccccaaacccccccccccccccaaaccccc..',
    '.aaaaaaaaacaaaaaaaaaaaaacaaaaaaaaa.',
    'baayyaaaaacayyaaaaaaayyacaaaaayyaab',
    'baayyaaaaacayyaaaaaaayyacaaaaayyaab',
    '.aaaaaaaaacaaaaaaaaaaaaacaaaaaaaaa.',
    '.bbbbbbaaacbbbbbbbbbbbbbcaaabbbbbb.',
    '.......aaac...baaaaab...caaa.......',
    '.......aaac...baaaaab...caaa.......',
    '.......aaac...baaaaab...caaa.......',
    '.......aaac...baaaaab...caaa.......',
    '.......bbbb...baaaaab...bbbb.......',
    '..............baaaaab..............',
    '..............baaaaab..............',
    '..........ccccccccccccccc..........',
    '.........aaaaaaaaaaaaaaaaa.........',
    '.........aaaaaaaaaaaaaaaaa.........',
    '.........aaaaaaaaaaaaaaaaa.........',
    '.........bbbbbbbbbbbbbbbbb.........',
    '................bbb................',
    '................bbb................',
    '...............................bbbbb...............................',
    '..............................ccccccc..............................',
    '..............................ccccccc..............................',
    '.............................aaaaaaaaa.............................',
    '....ppppppppp..ppppppppp.....aagggggaa.....ppppppppp..ppppppppp....',
    '.......kkk........kkk........aagwwwgaa........kkk........kkk.......',
    '.......ccc........ccc........aagwwwgaa........ccc........ccc.......',
    '......aaaaa......aaaaa.......aagggggaa.......aaaaa......aaaaa......',
    '......aaaac......aaaac......baagggggaab......caaaa......caaaa......',
    '......abbbc......abbbc......baagggggaab......cbbba......cbbba......',
    '......abbbc......abbbc......baaaaaaaaab......cbbba......cbbba......',
    '......aaaac......aaaac......baaaaaaaaab......caaaa......caaaa......',
    '......aaaac......aaaac......bacccccccab......caaaa......caaaa......',
    '......aaaac......aaaac......bacccccccab......caaaa......caaaa......',
    '...cccaaaacccccccaaaacccccccccccccccccccccccccaaaacccccccaaaaccc...',
    '.aaaaaaaaacaaaaaaaaaacaaaaaaaaaaaaaaaaaaaaaaacaaaaaaaaaacaaaaaaaaa.',
    'baaaaaaaaacaaaaaaaaaacaaaaaaaaaaaaaaaaaaaaaaacaaaaaaaaaacaaaaaaaaab',
    'baaayyaaaacaaaaaaaaaacaaaayyaaaaaaaaaaayyaaaacaaaaaaaaaacaaaayyaaab',
    'baaayyaaaacaaaaaaaaaacaaaayyaaaaaaaaaaayyaaaacaaaaaaaaaacaaaayyaaab',
    'baaaaaaaaacaaaaaaaaaacaaaaaaaaaaaaaaaaaaaaaaacaaaaaaaaaacaaaaaaaaab',
    '.aaaaaaaaacaaaaaaaaaacaaaaaaaaaaaaaaaaaaaaaaacaaaaaaaaaacaaaaaaaaa.',
    '.bbbbbaaaacbbbbbbaaaacbbbbbbbbbbbbbbbbbbbbbbbcaaaabbbbbbcaaaabbbbb.',
    '..bbbbaaaacbbbbbbaaaacbbbbbbbacccccccabbbbbbbcaaaabbbbbbcaaaabbbb..',
    '......aaaac......aaaac......bacccccccab......caaaa......caaaa......',
    '......aaaac......aaaac......bacccccccab......caaaa......caaaa......',
    '......aaaac......aaaac......bacccccccab......caaaa......caaaa......',
    '......aaaaa......aaaaa......bacccccccab......aaaaa......aaaaa......',
    '......bbbbb......bbbbb......bacccccccab......bbbbb......bbbbb......',
    '............................bacccccccab............................',
    '............................bacccccccab............................',
    '............................bacccccccab............................',
    '............................baaaaaaaaab............................',
    '............................baaaaaaaaab............................',
    '............................baaaaaaaaab............................',
    '...................ccccccccccccccccccccccccccccc...................',
    '..................aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa..................',
    '..................aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa..................',
    '..................aaaaaaaaaaaaaabbbaaaaaaaaaaaaaa..................',
    '..................aaaaaaaaaaaaaabbbaaaaaaaaaaaaaa..................',
    '..................bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb..................',
    '...............................bbbbb...............................',
    '...............................bbbbb...............................',
    '...............................bbbbb...............................',
    '................................bbb................................');

  { quart de sinusoide (x 256), angle 0..255 pour un tour }
  SinQ : Array[0..64] Of LongInt = (
    0, 6, 13, 19, 25, 31, 38, 44, 50, 56, 62, 68, 74, 80, 86, 92,
    98, 104, 109, 115, 121, 126, 132, 137, 142, 147, 152, 157, 162, 167, 172, 177,
    181, 185, 190, 194, 198, 202, 206, 209, 213, 216, 220, 223, 226, 229, 231, 234,
    237, 239, 241, 243, 245, 247, 248, 250, 251, 252, 253, 254, 255, 255, 256, 256,
    256);

  { trajectoires : paires (duree en pas, virage en 1/4096 de tour par pas), 9999 = jusqu'a la sortie }
  P_STRAIGHT = 0; P_UTURN = 2; P_ARC = 8; P_LOOP = 14; P_ZIG = 20; P_SIDE = 34; P_SNAKE = 40;
  P_REAR = 48; P_WIDE = 54; P_HOME = 60;
  PatData : Array[0..63] Of LongInt = (
    9999, 0,                                        { 0  tout droit }
    38, 0, 40, 51, 9999, 0,                         { 2  demi-tour }
    20, 0, 64, 16, 9999, 0,                         { 8  quart de tour en arc }
    34, 0, 80, 51, 9999, 0,                         { 14 boucle complete }
    10, 40, 20, -40, 20, 40, 20, -40, 20, 40, 20, -40, 9999, 0,   { 20 zigzag }
    25, 0, 32, 32, 9999, 0,                         { 34 de cote puis vers le bas }
    18, 0, 48, 43, 48, -43, 9999, 0,                { 40 serpent (escadrille rouge) }
    46, 0, 40, -51, 9999, 0,                        { 48 par l'arriere puis demi-tour }
    30, 0, 128, 16, 9999, 0,                        { 54 grand demi-tour }
    9999, 0, 0, 0);                                 { 60 poursuite (virage vers le joueur) }

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  RB : Array[0..RBN * FW - 1] Of Byte;            { fond : tampon circulaire de lignes }
  SprPix : Array[0..39999] Of Byte;               { dessins decodes (0 transparent, 1..4 variante) }
  SprOfs, SprW, SprH : Array[0..47] Of LongInt;
  NSprPix : LongInt;
  VCol : Array[0..39] Of LongInt;                 { couleurs a, b, c, helice des variantes }
  CloudM : Array[0..4 * 128 * 48 - 1] Of Byte;    { 4 formes de nuages : 0 rien, 1 voile, 2 epais }
  CloudX0, CloudX1 : Array[0..4 * 48 - 1] Of LongInt;   { premier et dernier point non vide d'une rangee }
  SinT : Array[0..255] Of LongInt;
  SinT2, SinT3 : Array[0..255] Of LongInt;   { SinT Div 2 et SinT Div 3 (houle de GenRow) }

  { joueur }
  PX, PY, PAlive, PInv, LoopT, Loops, Lives, Quad, FireCD, DeadT, PScale, PShad, PBank : LongInt;
  Esc : Array[0..1] Of LongInt;
  Score, Best, NextLife, Stage, Level, AutoFire, FirstStage : LongInt;
  { ennemis }
  EOn, EK, EX, EY, EA, ESpd, EHP, ET, EPi, ESegT, EFire, EGrp, EFl, EVar, EPat, EMir, EVal : Array[0..MaxE - 1] Of LongInt;
  { tirs du joueur, balles ennemies, explosions }
  SOn, SX, SY, SVX, SVY : Array[0..MaxPS - 1] Of LongInt;
  BOn, BX, BY, BVX, BVY : Array[0..MaxEB - 1] Of LongInt;
  XOn, XX, XY, XT, XSz, XLen : Array[0..MaxX - 1] Of LongInt;
  { medaille POW }
  PowOn, PowX, PowY, PowK, PowT : LongInt;
  { escadrilles rouges }
  GrpLeft, GrpFail : Array[0..3] Of LongInt;
  NGrp : LongInt;
  { nuages }
  ClX, ClY, ClSh, ClSp : Array[0..MaxCl - 1] Of LongInt;
  { iles de l'etape : disques }
  IsY1, IsY2, IsX1, IsX2, IsD0, IsDN : Array[0..MaxIsl - 1] Of LongInt;
  DkX, DkY, DkR : Array[0..MaxIsl * 6 - 1] Of LongInt;
  NIsl, NDk : LongInt;
  { etape }
  StageLen, Scroll, ScrollF, GenTo, CarA, CarB, StageKill, StageSpawn, BossOn, BossT, BossHold, LandT : LongInt;
  WvAt, WvKind, WvN, WvX, WvMir : Array[0..MaxW - 1] Of LongInt;
  NWv, WvIdx, StSeed, GameSeed : LongInt;
  State, StT, Tally, TallyPct, TallyBonus, Paused : LongInt;
  { commandes }
  KeyT : Array[0..3] Of LongInt;
  FireT, LoopReq, InL, InR, InU, InD, InFire : LongInt;
  { divers }
  AutoAll, Attract, SoundOn, TestMode, Seed, Tick, Modal, MenuUp, MenuStale, WasActive : LongInt;
  LastMs, AccMs, PanelDirty, DemoT, Games, Frm, GodMode, Kills, CheapAI : LongInt;
  Msg, LastMsg, Banner, Banner2 : String;
  BannerT : LongInt;
  SndBuf : Array[0..63999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..15] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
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
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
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

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

{ montant avec espaces entre les milliers : 5 000 000 }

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

Function Rnd(N : LongInt) : LongInt; Register;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
End;

{ racine carree entiere par defaut (Newton). Le depart 2^B (4^B > N) est
  deja au-dessus de la racine : meme resultat qu'en partant de N, en
  quelques pas au lieu d'une quinzaine pour les grands N }
Function ISqrt(N : LongInt) : LongInt; Register;
Var X, Y, B : LongInt;
Begin
  If N <= 0 Then
  Begin
    ISqrt := 0;
    Exit;
  End;
  B := 0; X := N;
  While X > 0 Do
  Begin
    X := X Shr 2;
    Inc(B);
  End;
  X := 1 Shl B;
  Y := (X + N Div X) Div 2;
  While Y < X Do
  Begin
    X := Y;
    Y := (X + N Div X) Div 2;
  End;
  ISqrt := X;
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadSens, PadIdx : LongInt;
  PadConn, PadPrev, PadPend, PadAsk, PadAskPend, PadOff, RumbleT, RumbleBig : LongInt;
  PadDir, PadFire, PadVX, PadVY, InVX, InVY, PadNoteT : LongInt;   { commandes lues, message passager }
  PadNote : String;
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  GpInf : Array[0..511] Of Byte;       { TGpInfo }

{ appel d'une fonction de GAMEPAD.DLL par son adresse ; trois parametres
  sont toujours empiles (les derniers sont ignores par une fonction qui en
  prend moins) et ESP est remis en place apres l'appel }
Function GpCall(F, P1, P2, P3 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
      mov ebx,esp
      mov eax,P3
      push eax
      mov eax,P2
      push eax
      mov eax,P1
      push eax
      mov eax,F
      call eax
      mov esp,ebx
      pop ebx
      mov R,eax
    end;
  GpCall := R;
End;

Function GpProc(S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosQueryProcAddr(GpMod, 0, Z(S), LongInt(@A)) <> 0 Then A := 0;
  GpProc := A;
End;

{ chargement de GAMEPAD.DLL et GpOpen (une seule fois, au demarrage) ;
  sans la DLL, PadOk reste a 0 et le jeu se passe de la manette }
Procedure PadLoad;
Var Fail : Array[0..63] Of Byte; R : LongInt;
Begin
  PadOk := 0; PadErr := 0; GpMod := 0;
  FnOpen := 0; FnClose := 0; FnCount := 0; FnPoll := 0; FnInfo := 0; FnRumble := 0; FnHosts := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := GpProc('GpOpen'); FnClose := GpProc('GpClose'); FnCount := GpProc('GpCount');
  FnPoll := GpProc('GpPoll'); FnInfo := GpProc('GpInfo'); FnRumble := GpProc('GpRumble');
  FnHosts := GpProc('GpHostCount');
  If (FnOpen = 0) Or (FnClose = 0) Or (FnPoll = 0) Then
  Begin
    PadErr := -1000;
    Exit;
  End;
  R := GpCall(FnOpen, 0, 0, 0);
  If R < 0 Then
  Begin
    PadErr := R;
    Exit;
  End;
  PadOk := 1;
End;

{ manette prete a jouer }
Function PadReady : Boolean;
Begin
  PadReady := (PadOk <> 0) And (PadUse <> 0) And (PadConn <> 0);
End;

{ coupe les vibrations en cours }
Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) Then Dummy := GpCall(FnRumble, PadIdx, 0, 0);
  RumbleT := 0; RumbleBig := 0;
End;

{ vibration de T tics (40 ms) ; une petite (Big = 0) n'interrompt pas une
  grande ; rien pendant la demonstration }
Procedure PadRumble(L, R, T, Big : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Then Exit;
  If (Attract <> 0) Or (AutoAll <> 0) Then Exit;
  If (RumbleT > 0) And (RumbleBig <> 0) And (Big = 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T; RumbleBig := Big;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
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

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
End;
Procedure SetPal(I, C : LongInt); Register;
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Function Mix(C1, C2, N, D : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  R := ((C1 Shr 16) And 255) + (((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * N Div D;
  G := ((C1 Shr 8) And 255) + (((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * N Div D;
  B := (C1 And 255) + ((C2 And 255) - (C1 And 255)) * N Div D;
  Mix := (R Shl 16) Or (G Shl 8) Or B;
End;

Procedure Pix(X, Y, C : LongInt); Register;
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

{ remplit N octets (N > 0) a l'adresse Dst avec l'octet C : par mots de
  4 octets (REP STOSD), puis les 0 a 3 derniers (REP STOSB) }
Procedure FillB(Dst, N, C : LongInt); Register;
Begin
  asm
    push edi
    mov edi,Dst
    mov eax,C
    and eax,0FFh
    mov edx,01010101h
    mul edx
    mov ecx,N
    mov edx,ecx
    shr ecx,2
    cld
    rep stosd
    mov ecx,edx
    and ecx,3
    rep stosb
    pop edi
  end;
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If X2 < X1 Then Exit;
  If X2 - X1 >= 7 Then
    { rangees de 8 points ou plus : FillB (mots de 4 octets) }
    For Y := Y1 To Y2 Do FillB(LongInt(@Fb[(BH - 1 - Y) * BW + X1]), X2 - X1 + 1, C)
  Else
    For Y := Y1 To Y2 Do
    Begin
      B := (BH - 1 - Y) * BW;
      For X := X1 To X2 Do Fb[B + X] := C;
    End;
End;

Procedure Frame2(X1, Y1, X2, Y2, C : LongInt);
Begin
  Rect(X1, Y1, X2, Y1, C); Rect(X1, Y2, X2, Y2, C);
  Rect(X1, Y1, X1, Y2, C); Rect(X2, Y1, X2, Y2, C);
End;

Procedure Disc(Cx, Cy, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    W := ISqrt(R * R + R - Dy * Dy);
    Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

Procedure Ring(Cx, Cy, R, T, C : LongInt);
Var X, Y, D2 : LongInt;
Begin
  For Y := -R To R Do
    For X := -R To R Do
    Begin
      D2 := X * X + Y * Y;
      If (D2 <= R * R + R) And (D2 > (R - T) * (R - T) + (R - T)) Then Pix(Cx + X, Cy + Y, C);
    End;
End;

Procedure RRect(X1, Y1, X2, Y2, R, C : LongInt);
Var Y, D, W : LongInt;
Begin
  For Y := Y1 To Y2 Do
  Begin
    D := 0;
    If Y < Y1 + R Then D := Y1 + R - Y;
    If Y > Y2 - R Then D := Y - (Y2 - R);
    If D > 0 Then W := R - ISqrt(R * R - D * D) Else W := 0;
    Rect(X1 + W, Y, X2 - W, Y, C);
  End;
End;

{ les routines de texte lisent les N caracteres a l'adresse P + 1 (P : la
  chaine) : sans chaine a recopier, leurs variables vont dans les registres }
Procedure FbTextP(X, Y, P, N, C, Sc : LongInt);
Var I, R, K, B, F : LongInt;
Begin
  For I := 1 To N Do
  Begin
    F := RdB(P + I) * FontH;
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[F + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          If Sc = 1 Then Pix(X + (I - 1) * 8 + K, Y + R, C)
          Else Rect(X + ((I - 1) * 8 + K) * Sc, Y + R * Sc, X + ((I - 1) * 8 + K) * Sc + Sc - 1, Y + R * Sc + Sc - 1, C);
        End;
    End;
  End;
End;

Procedure FbText(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  If FontH = 0 Then Exit;
  FbTextP(X, Y, LongInt(@S), Length(S), C, Sc);
End;

Procedure FbTextSh(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  FbText(X + 1, Y + 1, S, C_SHADOW, Sc);
  If Sc > 1 Then FbText(X + 2, Y + 2, S, C_SHADOW, Sc);
  FbText(X, Y, S, C, Sc);
End;

Procedure FbCenter(Cx, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  FbTextSh(Cx - Length(S) * 4 * Sc, Y, S, C, Sc);
End;

Procedure FbMid(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  FbText(Cx - Length(S) * 4, Y, S, C, 1);
End;

{ chiffres etroits (colonnes 1 a 6 de la police, 7 points par chiffre) centres en Cx }
Procedure FbNarrowP(X, Y, P, N, C : LongInt);
Var I, R, K, B, F : LongInt;
Begin
  For I := 1 To N Do
  Begin
    F := RdB(P + I) * FontH;
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[F + R];
      For K := 1 To 6 Do
        If (B And ($80 Shr K)) <> 0 Then Pix(X + (I - 1) * 7 + K - 1, Y + R, C);
    End;
  End;
End;

Procedure FbNarrow(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  If FontH = 0 Then Exit;
  FbNarrowP(Cx - (Length(S) * 7 - 1) Div 2, Y, LongInt(@S), Length(S), C);
End;

Procedure MdmInit;
Var H : LongInt; Fail : Array[0..63] Of Byte;
Begin
  MdmFn := 0; H := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  If DosQueryProcAddr(H, 0, Z('MDMPLAY'), LongInt(@MdmFn)) <> 0 Then MdmFn := 0;
End;

{ appel MDM : debut }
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
{ appel MDM : fin }

Procedure MakeTone(N, F1, F2, Ms, Vol : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndOfs[N] := NSndBuf; SndLen[N] := Len; SndPri[N] := SndPrio;
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If K < 40 Then Env := K * 255 Div 40 Else Env := 255 * (Len - K) Div (Len - 40 + 1);
    If Ph < 32768 Then V := Vol Else V := -Vol;
    If (Ph < 2048) Or ((Ph >= 32768) And (Ph < 34816)) Then V := V Div 2;
    SndBuf[NSndBuf + K] := 128 + V * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
End;

Procedure MakeNoise(N, Ms, Vol, Hold : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndOfs[N] := NSndBuf; SndLen[N] := Len; SndPri[N] := SndPrio;
  R := 4321 + N; V := 0; H := 0;
  For K := 0 To Len - 1 Do
  Begin
    If H <= 0 Then
    Begin
      R := (R * 1103515245 + 12345) And $7FFFFFFF;
      V := ((R Shr 16) And 255) - 128;
      H := Hold;
    End;
    Dec(H);
    If K < 30 Then Env := K * 255 Div 30 Else Env := 255 * (Len - K) Div (Len - 30 + 1);
    SndBuf[NSndBuf + K] := 128 + V * Vol Div 128 * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
End;

Function SndNow : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  SndNow := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

Procedure PlaySnd(N : LongInt); Register;
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := SndNow;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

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
Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  P[0] := OX + X1; P[1] := CH - OY - 1 - Y2; P[2] := OX + X2 + 1; P[3] := CH - OY - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ ==================================================================== }
{ Palette, sinus, dessins                                               }
{ ==================================================================== }

Const
  BaseCol : Array[0..15] Of LongInt = (
    $1A4C8C, $205A9E, $3C78B8, $D2E2F0, $2E8CA8, $5AB4C0, $DCC88C, $BEA468,
    $3C8232, $286423, $1A4A1A, $7A6E5E, $5A5A60, $8A8A90, $E6E2C8, $2E2E34);

Procedure InitPal;
Var I, C : LongInt;
Begin
  For I := 0 To 255 Do SetPal(I, 0);
  For I := 0 To 15 Do
  Begin
    C := BaseCol[I];
    SetPal(I, C);
    SetPal(16 + I, Mix(C, $000814, 45, 100));
    SetPal(32 + I, Mix(C, $EEF2FA, 42, 100));
    SetPal(48 + I, Mix(C, $F4F6FC, 78, 100));
  End;
  SetPal(C_BLACK, $000000); SetPal(C_WHITE, $FFFFFF);
  SetPal(C_PL1, $B4BEC8); SetPal(C_PL2, $76808E); SetPal(C_PL3, $E4E8EE); SetPal(C_CANOPY, $50A8E0);
  SetPal(C_PROP, $F0DC50); SetPal(C_PROP2, $9A9AA0);
  SetPal(C_EN1, $5E7A48); SetPal(C_EN2, $3C5230); SetPal(C_EN3, $8EA46C);
  SetPal(C_RED1, $D23228); SetPal(C_RED2, $8C1E18); SetPal(C_RED3, $F87A5A);
  SetPal(C_KH1, $968C70); SetPal(C_KH2, $686050); SetPal(C_KH3, $BEB4A0);
  SetPal(C_BS1, $5E646E); SetPal(C_BS2, $3C414B); SetPal(C_BS3, $8C919B); SetPal(C_BLUE, $2848B4);
  SetPal(C_BUL1, $FFF078); SetPal(C_BUL2, $FFAA28); SetPal(C_EBUL, $FF6EB4); SetPal(C_EBUL2, $FFFFFF);
  SetPal(C_EXP1, $FFFAC8); SetPal(C_EXP2, $FFD23C); SetPal(C_EXP3, $F0781E); SetPal(C_EXP4, $B43214);
  SetPal(C_SMOKE, $5A504B);
  SetPal(C_POWR, $E62828); SetPal(C_POWB, $285AE6); SetPal(C_POWW, $F0F0F0); SetPal(C_POWY, $F0D228);
  SetPal(C_POWG, $28B43C); SetPal(C_POWS, $A0A0A0);
  SetPal(C_PANEL, $CCCCCC); SetPal(C_PDARK, $808080); SetPal(C_PWHITE, $FFFFFF); SetPal(C_PBLACK, $000000);
  SetPal(C_PNAVY, $000080); SetPal(C_PLCD, $FFFFFF); SetPal(C_PRED, $AA0000); SetPal(C_PGREEN, $006E00);
  SetPal(C_GOLD, $FFD700); SetPal(C_YEL, $FFFF60); SetPal(C_LCDT, $000000); SetPal(C_LCDD, $606060);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, BW); WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
End;

{ sinus (x 256) d'un angle 0..255 (un tour) }
Procedure InitSin;
Var I : LongInt;
Begin
  For I := 0 To 255 Do
    If I <= 64 Then SinT[I] := SinQ[I]
    Else If I <= 128 Then SinT[I] := SinQ[128 - I]
    Else If I <= 192 Then SinT[I] := -SinQ[I - 128]
    Else SinT[I] := -SinQ[256 - I];
  For I := 0 To 255 Do
  Begin
    SinT2[I] := SinT[I] Div 2; SinT3[I] := SinT[I] Div 3;
  End;
End;

Function SinA(A : LongInt) : LongInt; Register;
Begin
  SinA := SinT[A And 255];
End;

Function CosA(A : LongInt) : LongInt; Register;
Begin
  CosA := SinT[(A + 64) And 255];
End;

Procedure SetVar(V, A, B, C : LongInt);
Begin
  VCol[V * 4 + 1] := A; VCol[V * 4 + 2] := B; VCol[V * 4 + 3] := C;
End;

Function DecodeCh(Ch : Char) : LongInt;
Begin
  Case Ch Of
    'a' : DecodeCh := 1;
    'b' : DecodeCh := 2;
    'c' : DecodeCh := 3;
    'p' : DecodeCh := 4;
    'k' : DecodeCh := C_BLACK;
    'w' : DecodeCh := C_WHITE;
    'g' : DecodeCh := C_CANOPY;
    'y' : DecodeCh := C_POWY;
    'u' : DecodeCh := C_BLUE;
  Else
    DecodeCh := 0;
  End;
End;

{ decode les lignes R0..R0+H-1 de SprRow dans le dessin N }
Procedure AddSprite(N, R0, H : LongInt);
Var Y, X, W : LongInt; S : String;
Begin
  S := SprRow[R0]; W := Length(S);
  SprOfs[N] := NSprPix; SprW[N] := W; SprH[N] := H;
  For Y := 0 To H - 1 Do
  Begin
    S := SprRow[R0 + Y];
    For X := 0 To W - 1 Do
      If X < Length(S) Then SprPix[NSprPix + Y * W + X] := DecodeCh(S[X + 1])
      Else SprPix[NSprPix + Y * W + X] := 0;
  End;
  NSprPix := NSprPix + W * H;
End;

{ le petit chasseur tourne dans NRot directions (0 = nez en haut, sens des aiguilles d'une montre) }
Procedure MakeRotations;
Var D, A, X, Y, Sx, Sy, W, H, O, B, Sw, Sh, So, Cs, Sn : LongInt;
Begin
  Sw := SprW[SP_SMALL]; Sh := SprH[SP_SMALL]; So := SprOfs[SP_SMALL];
  W := 21; H := 21;
  For D := 0 To NRot - 1 Do
  Begin
    A := D * (256 Div NRot);
    Cs := CosA(A); Sn := SinA(A);
    O := NSprPix;
    SprOfs[SP_ROT + D] := O; SprW[SP_ROT + D] := W; SprH[SP_ROT + D] := H;
    For Y := 0 To H - 1 Do
      For X := 0 To W - 1 Do
      Begin
        { point de destination (X - 10, Y - 10) -> point source par la rotation inverse }
        Sx := ((X - 10) * Cs + (Y - 10) * Sn + 64 * 256 + 128) Div 256 - 64;
        Sy := (-(X - 10) * Sn + (Y - 10) * Cs + 64 * 256 + 128) Div 256 - 64;
        Sx := Sx + Sw Div 2; Sy := Sy + Sh Div 2;
        B := 0;
        If (Sx >= 0) And (Sx < Sw) And (Sy >= 0) And (Sy < Sh) Then B := SprPix[So + Sy * Sw + Sx];
        SprPix[O + Y * W + X] := B;
      End;
    NSprPix := NSprPix + W * H;
  End;
End;

{ nuages : quelques ellipses reunies, voile au bord et nuage epais au centre }
Procedure MakeClouds;
Var N, K, X, Y, Cx, Cy, Rx, Ry, D, V, O : LongInt;
Begin
  For K := 0 To 4 * 128 * 48 - 1 Do CloudM[K] := 0;
  For N := 0 To 3 Do
  Begin
    O := N * 128 * 48;
    For K := 0 To 4 + N Do
    Begin
      Rx := 16 + Rnd(18); Ry := 9 + Rnd(8);
      Cx := 22 + Rnd(84); Cy := 20 + Rnd(8);
      For Y := 0 To 47 Do
        For X := 0 To 127 Do
        Begin
          D := ((X - Cx) * (X - Cx) * 256) Div (Rx * Rx) + ((Y - Cy) * (Y - Cy) * 256) Div (Ry * Ry);
          If D < 256 Then
          Begin
            If D < 120 Then V := 2 Else V := 1;
            If CloudM[O + Y * 128 + X] < V Then CloudM[O + Y * 128 + X] := V;
          End;
        End;
    End;
  End;
  { pour RenderClouds : premier et dernier point non vide de chaque rangee (128, -1 : rangee vide) }
  For N := 0 To 4 * 48 - 1 Do
  Begin
    CloudX0[N] := 128; CloudX1[N] := -1;
    O := N * 128;
    For X := 0 To 127 Do
      If CloudM[O + X] <> 0 Then
      Begin
        If CloudX0[N] > X Then CloudX0[N] := X;
        CloudX1[N] := X;
      End;
  End;
End;

Procedure InitGraphics;
Begin
  InitSin;
  NSprPix := 0;
  AddSprite(SP_PLAYER, 0, 21);
  AddSprite(SP_SMALL, 21, 13);
  AddSprite(SP_MEDIUM, 34, 28);
  AddSprite(SP_BIG, 62, 44);
  MakeRotations;
  SetVar(V_PLAYER, C_PL1, C_PL2, C_PL3);
  SetVar(V_GREEN, C_EN1, C_EN2, C_EN3);
  SetVar(V_RED, C_RED1, C_RED2, C_RED3);
  SetVar(V_KHAKI, C_KH1, C_KH2, C_KH3);
  SetVar(V_BOSS, C_BS1, C_BS2, C_BS3);
  SetVar(V_FLASH, C_WHITE, C_YEL, C_WHITE);
  SetVar(V_ESCORT, C_PL1, C_PL2, C_PL3);
  SetVar(V_GRAY, C_PDARK, C_SMOKE, C_PANEL);
  MakeClouds;
End;

{ ==================================================================== }
{ Dessin dans le champ de jeu (coupe a 0..FW-1 x 0..FH-1)               }
{ ==================================================================== }

Function SprCol(B, V : LongInt) : LongInt; Register;
Begin
  If B >= 5 Then SprCol := B
  Else If B = 4 Then
  Begin
    If (Frm And 1) = 0 Then SprCol := C_PROP Else SprCol := C_PROP2;
  End
  Else SprCol := VCol[V * 4 + B];
End;

{ dessin N centre en (Cx, Cy) ; Flip : retourne de haut en bas }
Procedure DrawSpr(N, Cx, Cy, V : LongInt; Flip : Boolean);
Var W, H, O, X, Y, Sy, B, X0, Y0, D, Dy : LongInt;
Begin
  W := SprW[N]; H := SprH[N]; O := SprOfs[N];
  X0 := Cx - W Div 2; Y0 := Cy - H Div 2;
  For Y := 0 To H - 1 Do
  Begin
    Dy := Y0 + Y;
    If (Dy < 0) Or (Dy >= FH) Then Continue;
    If Flip Then Sy := H - 1 - Y Else Sy := Y;
    D := (BH - 1 - Dy) * BW;
    For X := 0 To W - 1 Do
    Begin
      B := SprPix[O + Sy * W + X];
      If (B <> 0) And (X0 + X >= 0) And (X0 + X < FW) Then Fb[D + X0 + X] := SprCol(B, V);
    End;
  End;
End;

{ dessin mis a l'echelle : Sx, Sy en 1/256 (Sy < 0 : retourne) }
Procedure DrawScaled(N, Cx, Cy, V, Sx, Sy : LongInt);
Var W, H, O, X, Y, Dw, Dh, Ax, Ay, B, D, Dx, Dy, Fl : LongInt;
Begin
  W := SprW[N]; H := SprH[N]; O := SprOfs[N];
  Fl := 0;
  If Sy < 0 Then
  Begin
    Fl := 1; Sy := -Sy;
  End;
  If (Sx < 8) Or (Sy < 8) Then Exit;
  Dw := W * Sx Div 256; Dh := H * Sy Div 256;
  If Dw < 1 Then Dw := 1;
  If Dh < 1 Then Dh := 1;
  For Y := 0 To Dh - 1 Do
  Begin
    Dy := Cy - Dh Div 2 + Y;
    If (Dy < 0) Or (Dy >= FH) Then Continue;
    Ay := Y * H Div Dh;
    If Fl <> 0 Then Ay := H - 1 - Ay;
    D := (BH - 1 - Dy) * BW;
    For X := 0 To Dw - 1 Do
    Begin
      Dx := Cx - Dw Div 2 + X;
      If (Dx < 0) Or (Dx >= FW) Then Continue;
      Ax := X * W Div Dw;
      B := SprPix[O + Ay * W + Ax];
      If B <> 0 Then Fb[D + Dx] := SprCol(B, V);
    End;
  End;
End;

{ ombre portee : assombrit le fond (couleurs 0..15) sous la silhouette }
Procedure DrawShadow(N, Cx, Cy, Sx, Sy : LongInt);
Var W, H, O, X, Y, Dw, Dh, Ax, Ay, D, Dx, Dy, P : LongInt;
Begin
  W := SprW[N]; H := SprH[N]; O := SprOfs[N];
  If Sy < 0 Then Sy := -Sy;
  If (Sx < 8) Or (Sy < 8) Then Exit;
  Dw := W * Sx Div 256; Dh := H * Sy Div 256;
  If (Dw < 1) Or (Dh < 1) Then Exit;
  For Y := 0 To Dh - 1 Do
  Begin
    Dy := Cy - Dh Div 2 + Y;
    If (Dy < 0) Or (Dy >= FH) Then Continue;
    Ay := Y * H Div Dh;
    D := (BH - 1 - Dy) * BW;
    For X := 0 To Dw - 1 Do
    Begin
      Dx := Cx - Dw Div 2 + X;
      If (Dx < 0) Or (Dx >= FW) Then Continue;
      Ax := X * W Div Dw;
      If SprPix[O + Ay * W + Ax] <> 0 Then
      Begin
        P := Fb[D + Dx];
        If P < 16 Then Fb[D + Dx] := P + 16;
      End;
    End;
  End;
End;

Procedure FPix(X, Y, C : LongInt); Register;
Begin
  If (X >= 0) And (X < FW) And (Y >= 0) And (Y < FH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Procedure FRect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > FW - 1 Then X2 := FW - 1;
  If Y2 > FH - 1 Then Y2 := FH - 1;
  If X2 < X1 Then Exit;
  If X2 - X1 >= 7 Then
    { rangees de 8 points ou plus : FillB (mots de 4 octets) }
    For Y := Y1 To Y2 Do FillB(LongInt(@Fb[(BH - 1 - Y) * BW + X1]), X2 - X1 + 1, C)
  Else
    For Y := Y1 To Y2 Do
    Begin
      B := (BH - 1 - Y) * BW;
      For X := X1 To X2 Do Fb[B + X] := C;
    End;
End;

Procedure FDisc(Cx, Cy, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  If R < 0 Then Exit;
  For Dy := -R To R Do
  Begin
    W := ISqrt(R * R + R - Dy * Dy);
    FRect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

{ texte dans le champ, ombre noire }
Procedure FTextP(X, Y, P, N, C : LongInt);
Var I, R, K, B, F : LongInt;
Begin
  For I := 1 To N Do
  Begin
    F := RdB(P + I) * FontH;
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[F + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          FPix(X + (I - 1) * 8 + K + 1, Y + R + 1, C_BLACK);
          FPix(X + (I - 1) * 8 + K, Y + R, C);
        End;
    End;
  End;
End;

Procedure FText(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  If FontH = 0 Then Exit;
  FTextP(Cx - Length(S) * 4, Y, LongInt(@S), Length(S), C);
End;

{ grand texte (double), ombre noire }
Procedure FBigP(X, Y, P, N, C : LongInt);
Var I, R, K, B, F : LongInt;
Begin
  For I := 1 To N Do
  Begin
    F := RdB(P + I) * FontH;
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[F + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          FRect(X + ((I - 1) * 8 + K) * 2 + 2, Y + R * 2 + 2, X + ((I - 1) * 8 + K) * 2 + 3, Y + R * 2 + 3, C_BLACK);
          FRect(X + ((I - 1) * 8 + K) * 2, Y + R * 2, X + ((I - 1) * 8 + K) * 2 + 1, Y + R * 2 + 1, C);
        End;
    End;
  End;
End;

Procedure FBig(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  If FontH = 0 Then Exit;
  FBigP(Cx - Length(S) * 8, Y, LongInt(@S), Length(S), C);
End;

{ voile sombre derriere un texte (assombrit le fond, garde les dessins) }
Procedure Dim(X1, Y1, X2, Y2 : LongInt);
Var X, Y, B, P : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > FW - 1 Then X2 := FW - 1;
  If Y2 > FH - 1 Then Y2 := FH - 1;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    For X := X1 To X2 Do
    Begin
      P := Fb[B + X];
      If P < 16 Then Fb[B + X] := P + 16
      Else If (P >= 32) And (P < 64) Then Fb[B + X] := 16 + (P And 15);
    End;
  End;
End;

{ ==================================================================== }
{ Le fond : ocean, iles, porte-avions (lignes du monde -> tampon RB)    }
{ ==================================================================== }

Function Hash(X, Y : LongInt) : LongInt; Register;
Var H : LongInt;
Begin
  H := (X * 374761393 + Y * 668265263 + StSeed * 1246822519) And $7FFFFFFF;
  H := ((H Xor (H Shr 13)) * 1274126177) And $7FFFFFFF;
  Hash := H Xor (H Shr 16);
End;

{ ile de l'etape : quelques disques ; une cote sur un bord certaines etapes }
Procedure AddIsland(Y, X, R, ND : LongInt);
Var K, Dx, Dy, Rr, X1, X2, Y1, Y2 : LongInt;
Begin
  If (NIsl >= MaxIsl) Or (NDk + ND > MaxIsl * 6) Then Exit;
  IsD0[NIsl] := NDk; IsDN[NIsl] := ND;
  X1 := 99999; X2 := -99999; Y1 := 99999; Y2 := -99999;
  For K := 0 To ND - 1 Do
  Begin
    If K = 0 Then
    Begin
      Dx := 0; Dy := 0; Rr := R;
    End
    Else
    Begin
      Dx := Rnd(R * 2 + 1) - R; Dy := Rnd(R * 2 + 1) - R; Rr := R Div 2 + Rnd(R Div 2 + 1);
    End;
    DkX[NDk] := X + Dx; DkY[NDk] := Y + Dy; DkR[NDk] := Rr;
    X1 := MinI(X1, X + Dx - Rr - 12); X2 := MaxI(X2, X + Dx + Rr + 12);
    Y1 := MinI(Y1, Y + Dy - Rr - 12); Y2 := MaxI(Y2, Y + Dy + Rr + 12);
    Inc(NDk);
  End;
  IsX1[NIsl] := X1; IsX2[NIsl] := X2; IsY1[NIsl] := Y1; IsY2[NIsl] := Y2;
  Inc(NIsl);
End;

Procedure MakeIslands;
Var Y, X, R, Coast : LongInt;
Begin
  NIsl := 0; NDk := 0;
  Coast := Stage Mod 3;
  Y := 420 + Rnd(200);
  While Y < StageLen - 420 Do
  Begin
    If (Coast = 2) And (Rnd(3) = 0) Then
    Begin
      { avancee d'une grande terre sur un cote }
      If Rnd(2) = 0 Then X := -150 - Rnd(40) Else X := FW + 150 + Rnd(40);
      AddIsland(Y, X, 190 + Rnd(30), 4);
      Y := Y + 380 + Rnd(200);
    End
    Else
    Begin
      R := 14 + Rnd(30);
      If Stage Mod 4 = 1 Then R := R + 10;
      X := 30 + Rnd(FW - 60);
      AddIsland(Y, X, R, 2 + Rnd(4));
      Y := Y + 2 * R + 160 + Rnd(320);
    End;
  End;
End;

{ fabrique la ligne Wy du monde dans RB }
Procedure GenRow(Wy : LongInt); Register;
Var X, O, C, V, K, I, Dx, Dy, D2, R, Dep, Best, H, Cy, Hw, Rel, A1, A2, A3, A4 : LongInt;
Begin
  O := (Wy And (RBN - 1)) * FW;
  { ocean : houle par deux sinusoides et quelques moutons d'ecume ; les angles
    (X * 2 + Wy * 3, X * 7 - Wy * 4 + 40, X * 13 + Wy * 11, Wy * 5 - X) avancent
    d'un pas fixe par point, les Div 2 et Div 3 sont lus dans SinT2 et SinT3,
    et Hash(X Div 2, Wy Div 2) sert a deux points }
  A1 := Wy * 3; A2 := 40 - Wy * 4; A3 := Wy * 11; A4 := Wy * 5;
  H := 0;
  For X := 0 To FW - 1 Do
  Begin
    V := SinT[A1 And 255] + SinT2[A2 And 255] + SinT3[A3 And 255] + SinT3[A4 And 255];
    A1 := A1 + 2; A2 := A2 + 7; A3 := A3 + 13; A4 := A4 - 1;
    If V > 300 Then C := C_SEA2 Else If V > 90 Then C := C_SEA1 Else C := C_SEA0;
    If (X And 1) = 0 Then H := Hash(X Div 2, Wy Div 2) Mod 700;
    If H = 0 Then C := C_FOAM Else If H < 3 Then C := C_SEA2;
    RB[O + X] := C;
  End;
  { iles }
  For I := 0 To NIsl - 1 Do
  Begin
    If (Wy < IsY1[I]) Or (Wy > IsY2[I]) Then Continue;
    For X := MaxI(0, IsX1[I]) To MinI(FW - 1, IsX2[I]) Do
    Begin
      Best := -999;
      For K := IsD0[I] To IsD0[I] + IsDN[I] - 1 Do
      Begin
        Dx := X - DkX[K]; Dy := Wy - DkY[K]; R := DkR[K];
        D2 := Dx * Dx + Dy * Dy;
        If D2 > (R + 12) * (R + 12) Then Continue;
        If (R > 14) And (D2 < (R - 14) * (R - 14)) Then Dep := 14 Else Dep := R - ISqrt(D2);
        If Dep > Best Then Best := Dep;
      End;
      If Best = -999 Then Continue;
      H := Hash(X, Wy) Mod 100;
      If Best > 9 Then
      Begin
        If H < 30 Then C := C_JUN3 Else If H < 75 Then C := C_JUN2 Else C := C_JUN;
        If (Hash(X Div 3, Wy Div 3) Mod 47) = 0 Then C := C_ROCK;
      End
      Else If Best > 3 Then
      Begin
        If H < 25 Then C := C_JUN2 Else C := C_JUN;
      End
      Else If Best > 0 Then
      Begin
        If H < 30 Then C := C_SAND2 Else C := C_SAND;
      End
      Else If Best > -2 Then C := C_FOAM
      Else If Best > -6 Then C := C_SHAL2
      Else C := C_SHAL;
      RB[O + X] := C;
    End;
  End;
  { porte-avions (decollage et appontage) et sillage }
  For K := 0 To 1 Do
  Begin
    If K = 0 Then Cy := CarA Else Cy := CarB;
    Rel := Wy - Cy;
    If (Rel >= -70) And (Rel < 0) Then
    Begin
      { sillage en V derriere la poupe }
      Hw := 22 + (-Rel) Div 2;
      For X := 128 - Hw To 128 + Hw Do
        If (X >= 0) And (X < FW) Then
        Begin
          Dx := Abs(X - 128);
          If (Dx > Hw - 3) Or ((Dx < 18) And (Hash(X, Wy) Mod 3 <> 0)) Then RB[O + X] := C_FOAM
          Else If Hash(X, Wy) Mod 5 = 0 Then RB[O + X] := C_SEA2;
        End;
    End;
    If (Rel >= 0) And (Rel < 240) Then
    Begin
      If Rel >= 196 Then Hw := 28 * (240 - Rel) Div 44 Else Hw := 28;
      For X := 128 - Hw - 2 To 128 + Hw + 1 Do
      Begin
        If (X < 0) Or (X >= FW) Then Continue;
        Dx := X - 128;
        If (Dx < -Hw) Or (Dx >= Hw) Then
        Begin
          If Hash(X, Wy) Mod 2 = 0 Then RB[O + X] := C_FOAM;
          Continue;
        End;
        If (Dx < -Hw + 2) Or (Dx >= Hw - 2) Then C := C_HULL Else C := C_DECK;
        { axe de piste en tirets, bandes de seuil, ascenseurs }
        If (Abs(Dx) <= 0) And ((Rel Div 8) Mod 2 = 0) And (Rel > 10) And (Rel < 230) Then C := C_MARK;
        If (Rel >= 6) And (Rel < 12) And (Abs(Dx) < 20) And ((Dx + 40) Mod 4 < 2) Then C := C_MARK;
        If (Rel >= 60) And (Rel < 76) And (Dx > -18) And (Dx < -4) Then C := C_HULL;
        If (Rel >= 150) And (Rel < 166) And (Dx > -18) And (Dx < -4) Then C := C_HULL;
        If (Rel > 2) And (Rel < 196) And ((Dx = -Hw + 4) Or (Dx = Hw - 5)) And ((Rel Div 4) Mod 2 = 0) Then C := C_MARK;
        RB[O + X] := C;
      End;
      { ilot (passerelle et cheminee) a tribord }
      If (Rel >= 100) And (Rel < 150) Then
        For X := 128 + 20 To 128 + 31 Do
          If X < FW Then
          Begin
            If (Rel >= 118) And (Rel < 130) And (X > 128 + 22) And (X < 128 + 29) Then RB[O + X] := C_BLACK
            Else If (X = 128 + 20) Or (Rel = 100) Then RB[O + X] := C_HULL
            Else RB[O + X] := C_DARK;
          End;
    End;
  End;
End;

{ fabrique les lignes jusqu'a Upto (haut de l'ecran + marge) }
Procedure GenUpTo(Upto : LongInt); Register;
Begin
  While GenTo < Upto Do
  Begin
    Inc(GenTo);
    GenRow(GenTo);
  End;
End;

{ copie de N mots de 4 octets (REP MOVSD : Move copie octet par octet) }
Procedure CopyL(Src, Dst, N : LongInt);
Begin
  asm
    push esi
    push edi
    mov esi,Src
    mov edi,Dst
    mov ecx,N
    cld
    rep movsd
    pop edi
    pop esi
  end;
End;

Procedure RenderBack;
Var Y, Wy, D : LongInt;
Begin
  GenUpTo(Scroll + FH + 2);
  For Y := 0 To FH - 1 Do
  Begin
    Wy := Scroll + FH - 1 - Y;
    D := (BH - 1 - Y) * BW;
    CopyL(LongInt(@RB[(Wy And (RBN - 1)) * FW]), LongInt(@Fb[D]), FW Div 4);
  End;
End;

{ ecran -> monde }
Function ScrOfWorld(Wy : LongInt) : LongInt; Register;
Begin
  ScrOfWorld := Scroll + FH - 1 - Wy;
End;

Procedure RenderClouds;
Var K, X, Y, Sx, Sy, O, M, B, P, X0, X1, R : LongInt;
Begin
  For K := 0 To MaxCl - 1 Do
  Begin
    Sx := ClX[K]; Sy := ClY[K] Div 16;
    If (Sy <= -48) Or (Sy >= FH) Then Continue;
    O := ClSh[K] * 128 * 48;
    For Y := 0 To 47 Do
    Begin
      If (Sy + Y < 0) Or (Sy + Y >= FH) Then Continue;
      { seulement les points non vides de la rangee, dans le champ (0 <= Sx + X < FW) }
      R := ClSh[K] * 48 + Y;
      X0 := CloudX0[R]; X1 := CloudX1[R];
      If X0 < -Sx Then X0 := -Sx;
      If X1 > FW - 1 - Sx Then X1 := FW - 1 - Sx;
      B := (BH - 1 - (Sy + Y)) * BW + Sx;
      R := O + Y * 128;
      For X := X0 To X1 Do
      Begin
        M := CloudM[R + X];
        If M = 0 Then Continue;
        P := Fb[B + X];
        If P < 32 Then
        Begin
          If M = 2 Then Fb[B + X] := 48 + (P And 15) Else Fb[B + X] := 32 + (P And 15);
        End
        Else If (P < 48) And (M = 2) Then Fb[B + X] := P + 16;
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Bruitages                                                             }
{ ==================================================================== }

Const
  SN_SHOT = 0; SN_HIT = 1; SN_BOOM = 2; SN_BIG = 3; SN_POW = 4; SN_LOOP = 5; SN_DIE = 6; SN_CLEAR = 7;
  SN_1UP = 8; SN_ALARM = 9;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 0; MakeNoise(SN_SHOT, 30, 35, 1);          { rafale }
  SndPrio := 1; MakeTone(SN_HIT, 900, 600, 35, 30);     { impact sur un gros avion }
  SndPrio := 2; MakeNoise(SN_BOOM, 260, 90, 3);         { chasseur abattu }
  SndPrio := 4; MakeNoise(SN_BIG, 900, 110, 6);         { bombardier, forteresse }
  SndPrio := 3; MakeTone(SN_POW, 600, 1800, 300, 40);   { medaille POW }
  SndPrio := 2; MakeTone(SN_LOOP, 300, 900, 400, 28);   { looping }
  SndPrio := 5; MakeNoise(SN_DIE, 1200, 120, 7);        { avion du joueur abattu }
  SndPrio := 5; MakeTone(SN_CLEAR, 500, 1500, 700, 40); { appontage }
  SndPrio := 4; MakeTone(SN_1UP, 1000, 2000, 400, 40);  { avion de plus }
  SndPrio := 4; MakeTone(SN_ALARM, 700, 400, 600, 40);  { la forteresse arrive }
  SndPrio := 0;
End;

{ ==================================================================== }
{ Objets du jeu                                                         }
{ ==================================================================== }

Const
  WK_DIVE = 0; WK_ARC = 1; WK_SIDE = 2; WK_V = 3; WK_LOOPER = 4; WK_ZIG = 5; WK_REAR = 6; WK_HOME = 7;
  WK_RED = 8; WK_MED = 9; WK_BOSS = 10;
  LoopLen = 44;

Procedure SetBanner(A, B : String; T : LongInt);
Begin
  Banner := A; Banner2 := B; BannerT := T;
End;

Procedure AddExp(X, Y, Sz, Len, Delay : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxX - 1 Do
    If XOn[K] = 0 Then
    Begin
      XOn[K] := 1; XX[K] := X; XY[K] := Y; XSz[K] := Sz; XLen[K] := Len; XT[K] := -Delay;
      Exit;
    End;
End;

Procedure AddBullet(X, Y, Vx, Vy : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxEB - 1 Do
    If BOn[K] = 0 Then
    Begin
      BOn[K] := 1; BX[K] := X; BY[K] := Y; BVX[K] := Vx; BVY[K] := Vy;
      Exit;
    End;
End;

Function BulletSpeed : LongInt;
Begin
  BulletSpeed := 36 + Level * 8 + MinI(Stage, 32) Div 3;
End;

{ balle visee sur le joueur, tournee de Off (1/256 de tour) }
Procedure AimBullet(X, Y, Spd, Off : LongInt);
Var Dx, Dy, L, Vx, Vy : LongInt;
Begin
  Dx := PX - X; Dy := PY - Y;
  L := ISqrt(Dx * Dx + Dy * Dy);
  If L < 16 Then Exit;
  Vx := Dx * Spd Div L; Vy := Dy * Spd Div L;
  If Off <> 0 Then AddBullet(X, Y, (Vx * CosA(Off) - Vy * SinA(Off)) Div 256, (Vx * SinA(Off) + Vy * CosA(Off)) Div 256)
  Else AddBullet(X, Y, Vx, Vy);
End;

{ nouvel ennemi : X, Y en points, A en 1/4096 de tour, Spd en 1/16 de point par pas }
Function Spawn(K, X, Y, A, Spd, Pat, Mir, Delay, Grp : LongInt) : LongInt;
Var I : LongInt;
Begin
  Spawn := -1;
  For I := 0 To MaxE - 1 Do
    If EOn[I] = 0 Then
    Begin
      EOn[I] := 1; EK[I] := K; EX[I] := X * 16; EY[I] := Y * 16; EA[I] := A And 4095; ESpd[I] := Spd;
      EPat[I] := Pat; EPi[I] := Pat; ESegT[I] := PatData[Pat]; EMir[I] := Mir; ET[I] := -Delay - 1;
      EGrp[I] := Grp; EFl[I] := 0; EFire[I] := 20 + Rnd(40); EVal[I] := 0;
      Case K Of
        K_RED : Begin EHP[I] := 1; EVar[I] := V_RED; End;
        K_DIVER : Begin EHP[I] := 1; EVar[I] := V_KHAKI; End;
        K_MEDIUM : Begin EHP[I] := 10 + Stage Div 3; EVar[I] := V_KHAKI; End;
        K_BOSS : Begin EHP[I] := 100 + Stage * 4 + Level * 20; EVar[I] := V_BOSS; End;
      Else
        EHP[I] := 1; EVar[I] := V_GREEN;
      End;
      Spawn := I;
      Exit;
    End;
End;

Procedure BoxOf(K : LongInt; Var Hw, Hh : LongInt); Register;
Begin
  Case K Of
    K_MEDIUM : Begin Hw := 16; Hh := 12; End;
    K_BOSS : Begin Hw := 31; Hh := 19; End;
  Else
    Hw := 8; Hh := 7;
  End;
End;

Procedure AddScore(N : LongInt); Register;
Begin
  If Attract <> 0 Then Exit;
  Score := Score + N;
  If Score > Best Then Best := Score;
  While Score >= NextLife Do
  Begin
    If Lives < 9 Then Inc(Lives);
    PlaySnd(SN_1UP);
    SetBanner('AVION DE PLUS', '', 50);
    If NextLife < 80000 Then NextLife := 80000 Else NextLife := NextLife + 100000;
  End;
  PanelDirty := 1;
End;

Procedure DropPow(X, Y : LongInt); Register;
Var R : LongInt;
Begin
  R := Rnd(100);
  If R < 25 Then PowK := W_QUAD
  Else If R < 45 Then PowK := W_ESCORT
  Else If R < 60 Then PowK := W_BOMB
  Else If R < 75 Then PowK := W_LOOP
  Else If R < 83 Then PowK := W_LIFE
  Else PowK := W_PTS;
  If (PowK = W_QUAD) And (Quad <> 0) Then PowK := W_PTS;
  If (PowK = W_ESCORT) And (Esc[0] <> 0) And (Esc[1] <> 0) Then PowK := W_PTS;
  PowOn := 1; PowX := X; PowY := Y; PowT := 0;
End;

Procedure KillEnemy(I : LongInt); Register;
Var X, Y, G, K : LongInt;
Begin
  X := EX[I] Div 16; Y := EY[I] Div 16;
  Inc(StageKill); Inc(Kills);
  Case EK[I] Of
    K_MEDIUM :
      Begin
        AddExp(X, Y, 22, 32, 0); AddExp(X - 10, Y + 4, 12, 20, 6); AddExp(X + 10, Y - 4, 12, 20, 10);
        AddScore(1000); PlaySnd(SN_BIG);
        PadRumble(80, 150, 6, 0);
      End;
    K_BOSS :
      Begin
        For K := 0 To 7 Do AddExp(X - 28 + Rnd(57), Y - 16 + Rnd(33), 12 + Rnd(10), 26, K * 6);
        AddExp(X, Y, 36, 44, 46);
        AddScore(10000); PlaySnd(SN_BIG);
        PadRumble(220, 220, 25, 1);
        BossOn := 0;
        SetBanner('FORTERESSE ABATTUE', '+10 000', 75);
      End;
    K_RED, K_DIVER :
      Begin
        AddExp(X, Y, 11, 18, 0); AddScore(100); PlaySnd(SN_BOOM);
        PadRumble(0, 60, 2, 0);
      End;
  Else
    AddExp(X, Y, 10, 18, 0); AddScore(50); PlaySnd(SN_BOOM);
    PadRumble(0, 50, 2, 0);
  End;
  G := EGrp[I];
  If (G >= 0) And (G < 4) Then
  Begin
    Dec(GrpLeft[G]);
    If (GrpLeft[G] = 0) And (GrpFail[G] = 0) Then DropPow(X, Y);
  End;
  EOn[I] := 0;
  PanelDirty := 1;
End;

{ ==================================================================== }
{ Etapes : iles, vagues                                                 }
{ ==================================================================== }

Procedure AddWave(At, Kind, N, X, Mir : LongInt);
Begin
  If NWv >= MaxW Then Exit;
  WvAt[NWv] := At; WvKind[NWv] := Kind; WvN[NWv] := N; WvX[NWv] := X; WvMir[NWv] := Mir;
  Inc(NWv);
End;

Procedure MakeWaves;
Var Pos, Gap, Kind, Opt, R1, R2, Last, Mir : LongInt;
Begin
  NWv := 0;
  Gap := 100 - Stage * 2 - Level * 10;
  If Gap < 50 Then Gap := 50;
  Opt := 4;
  If Stage >= 2 Then Opt := 6;
  If Stage >= 3 Then Opt := 8;
  If Stage >= 5 Then Opt := 9;
  Last := StageLen - FH - 220;
  R1 := Last * 30 Div 100; R2 := Last * 66 Div 100;
  Pos := 300;
  While Pos < Last Do
  Begin
    If Rnd(2) = 0 Then Mir := 1 Else Mir := -1;
    If (R1 > 0) And (Pos >= R1) Then
    Begin
      AddWave(Pos, WK_RED, 5, 0, Mir); R1 := 0;
    End
    Else If (R2 > 0) And (Pos >= R2) Then
    Begin
      AddWave(Pos, WK_RED, 5, 0, -Mir); R2 := 0;
    End
    Else
    Begin
      Kind := Rnd(Opt);
      If (Kind = WK_MED) Or (Kind = 8) Then Kind := WK_MED;
      Case Kind Of
        WK_DIVE : AddWave(Pos, Kind, 4 + Rnd(2) + Ord(Stage > 12), 40 + Rnd(176), Mir);
        WK_ARC : AddWave(Pos, Kind, 4 + Rnd(3), 0, Mir);
        WK_SIDE : AddWave(Pos, Kind, 4 + Ord(Stage > 8), 50 + Rnd(70), Mir);
        WK_V : AddWave(Pos, Kind, 5, 60 + Rnd(136), Mir);
        WK_LOOPER : AddWave(Pos, Kind, 3 + Rnd(2), 50 + Rnd(156), Mir);
        WK_ZIG : AddWave(Pos, Kind, 3 + Rnd(2), 40 + Rnd(176), Mir);
        WK_REAR : AddWave(Pos, Kind, 3 + Rnd(3), 0, Mir);
        WK_HOME : AddWave(Pos, Kind, 3, 0, Mir);
        WK_MED : AddWave(Pos, Kind, 1 + Ord(Stage > 10) + Ord(Stage > 22), 50 + Rnd(156), Mir);
      End;
    End;
    Pos := Pos + Gap + Rnd(Gap Div 2);
  End;
  If Stage Mod 4 = 0 Then AddWave(StageLen - FH - 140, WK_BOSS, 1, 128, 1);
End;

Procedure LaunchWave(W : LongInt);
Var N, K, X, Y, I, Mir, Spd, G, A : LongInt;
Begin
  N := WvN[W]; X := WvX[W]; Mir := WvMir[W];
  Spd := 38 + Level * 3 + Stage Div 4;
  Case WvKind[W] Of
    WK_DIVE :
      For K := 0 To N - 1 Do I := Spawn(K_FIGHTER, X, -12, 2048, Spd, P_UTURN, Mir, K * 9, -1);
    WK_ARC :
      For K := 0 To N - 1 Do
        If Mir > 0 Then I := Spawn(K_FIGHTER, 36, -12, 2048, Spd, P_ARC, -1, K * 8, -1)
        Else I := Spawn(K_FIGHTER, FW - 36, -12, 2048, Spd, P_ARC, 1, K * 8, -1);
    WK_SIDE :
      For K := 0 To N - 1 Do
        If Mir > 0 Then I := Spawn(K_FIGHTER, -12, X, 1024, Spd, P_SIDE, 1, K * 8, -1)
        Else I := Spawn(K_FIGHTER, FW + 12, X, 3072, Spd, P_SIDE, -1, K * 8, -1);
    WK_V :
      For K := 0 To N - 1 Do
      Begin
        A := (K + 1) Div 2;
        If K Mod 2 = 1 Then A := -A;
        I := Spawn(K_FIGHTER, X + A * 18, -12 - Abs(A) * 14, 2048, Spd - 6, P_STRAIGHT, 1, 0, -1);
        If I >= 0 Then EFire[I] := 10 + Rnd(30);
      End;
    WK_LOOPER :
      For K := 0 To N - 1 Do I := Spawn(K_FIGHTER, X, -12, 2048, Spd, P_LOOP, Mir, K * 12, -1);
    WK_ZIG :
      For K := 0 To N - 1 Do I := Spawn(K_DIVER, X + (K Mod 2) * 24 - 12, -12, 2048, Spd + 10, P_ZIG, Mir, K * 10, -1);
    WK_REAR :
      For K := 0 To N - 1 Do
        I := Spawn(K_FIGHTER, 30 + Rnd(FW - 60), FH + 12, 0, Spd + 14, P_REAR, Mir, K * 7, -1);
    WK_HOME :
      For K := 0 To N - 1 Do I := Spawn(K_DIVER, 30 + Rnd(FW - 60), -12, 2048, Spd + 4, P_HOME, 1, K * 14, -1);
    WK_RED :
      Begin
        G := NGrp And 3; Inc(NGrp);
        GrpLeft[G] := N; GrpFail[G] := 0;
        For K := 0 To N - 1 Do
          If Mir > 0 Then I := Spawn(K_RED, -12, 44, 1024, Spd + 4, P_SNAKE, 1, K * 7, G)
          Else I := Spawn(K_RED, FW + 12, 44, 3072, Spd + 4, P_SNAKE, -1, K * 7, G);
      End;
    WK_MED :
      For K := 0 To N - 1 Do
        If (Stage >= 6) And (Rnd(4) = 0) Then I := Spawn(K_MEDIUM, 40 + Rnd(FW - 80), FH + 20, 0, 22, P_STRAIGHT, 1, K * 30, -1)
        Else I := Spawn(K_MEDIUM, 40 + Rnd(FW - 80), -20, 2048, 14, P_STRAIGHT, 1, K * 30, -1);
    WK_BOSS :
      Begin
        I := Spawn(K_BOSS, 128, -30, 2048, 16, P_STRAIGHT, 1, 0, -1);
        If I >= 0 Then
        Begin
          BossOn := 1; BossT := 0; BossHold := 1;
          SetBanner('FORTERESSE VOLANTE', '', 60);
          PlaySnd(SN_ALARM);
        End;
      End;
  End;
End;

Procedure ClearObjects;
Var K : LongInt;
Begin
  For K := 0 To MaxE - 1 Do EOn[K] := 0;
  For K := 0 To MaxPS - 1 Do SOn[K] := 0;
  For K := 0 To MaxEB - 1 Do BOn[K] := 0;
  For K := 0 To MaxX - 1 Do XOn[K] := 0;
  PowOn := 0;
End;

Procedure StartStage(N : LongInt); Register;
Var K : LongInt;
Begin
  Stage := N;
  StSeed := GameSeed + N * 7919;
  Seed := StSeed;
  StageLen := 2400 + 40 * N;
  CarA := 20; CarB := StageLen;
  Scroll := 0; GenTo := -1;
  MakeIslands;
  MakeWaves;
  WvIdx := 0;
  GenUpTo(Scroll + FH + 2);
  ClearObjects;
  For K := 0 To MaxCl - 1 Do
  Begin
    ClX[K] := Rnd(FW + 60) - 90; ClY[K] := (Rnd(FH + 200) - 300) * 16; ClSh[K] := Rnd(4); ClSp[K] := 20 + Rnd(10);
  End;
  BossOn := 0; BossHold := 0; NGrp := 0;
  StageKill := 0; StageSpawn := 0;
  Loops := 3;
  PX := 128 * 16; PY := ScrOfWorld(CarA + 56) * 16;
  PAlive := 1; PInv := 0; LoopT := 0; FireCD := 0; PScale := 200; PShad := 2; PBank := 0;
  State := S_TAKEOFF; StT := 0;
  SetBanner('ETAPE ' + IStr(N), 'D' + Chr(130) + 'collage', 70);
  PanelDirty := 1;
End;

Procedure NewGame;
Begin
  Score := 0; Lives := 3;
  If Level = 0 Then Lives := 5;
  NextLife := 20000; Quad := 0; Esc[0] := 0; Esc[1] := 0;
  GameSeed := Seed Mod 100000;
  Kills := 0; Paused := 0;
  StartStage(FirstStage);
End;

{ ==================================================================== }
{ Deroulement d'un pas de jeu (40 ms)                                   }
{ ==================================================================== }

Function EscX(K : LongInt) : LongInt; Register;
Begin
  EscX := PX + (K * 2 - 1) * 24 * 16;
End;

Function EscY : LongInt;
Begin
  EscY := PY + 6 * 16;
End;

Function Vulnerable : Boolean;
Begin
  Vulnerable := (State = S_FLY) And (PAlive <> 0) And (LoopT = 0) And (PInv = 0);
End;

Procedure ClearBullets;
Var K : LongInt;
Begin
  For K := 0 To MaxEB - 1 Do BOn[K] := 0;
End;

Procedure PlayerHit;
Var K : LongInt;
Begin
  If GodMode <> 0 Then Exit;
  PAlive := 0; DeadT := 70;
  AddExp(PX Div 16, PY Div 16, 18, 40, 0); AddExp(PX Div 16 - 6, PY Div 16 + 4, 10, 24, 8);
  For K := 0 To 1 Do
    If Esc[K] <> 0 Then AddExp(EscX(K) Div 16, EscY Div 16, 9, 18, 4);
  Esc[0] := 0; Esc[1] := 0; Quad := 0; LoopT := 0;
  Dec(Lives);
  PlaySnd(SN_DIE);
  PadRumble(230, 180, 15, 1);
  PanelDirty := 1;
End;

Procedure LoseEscort(K : LongInt); Register;
Begin
  Esc[K] := 0;
  AddExp(EscX(K) Div 16, EscY Div 16, 9, 18, 0);
  PlaySnd(SN_BOOM);
  PadRumble(60, 120, 4, 0);
  PanelDirty := 1;
End;

Procedure AddShot(X, Y, Vx, Vy : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxPS - 1 Do
    If SOn[K] = 0 Then
    Begin
      SOn[K] := 1; SX[K] := X; SY[K] := Y; SVX[K] := Vx; SVY[K] := Vy;
      Exit;
    End;
End;

Procedure FireShots;
Var K : LongInt;
Begin
  AddShot(PX - 5 * 16, PY - 10 * 16, 0, -160); AddShot(PX + 5 * 16, PY - 10 * 16, 0, -160);
  If Quad <> 0 Then
  Begin
    AddShot(PX - 11 * 16, PY - 4 * 16, -22, -154); AddShot(PX + 11 * 16, PY - 4 * 16, 22, -154);
  End;
  For K := 0 To 1 Do
    If Esc[K] <> 0 Then AddShot(EscX(K), EscY - 8 * 16, 0, -160);
  FireCD := 5;
  If (Frm Mod 10) < 5 Then PlaySnd(SN_SHOT);
End;

Procedure ApplyPow(K : LongInt); Register;
Var I : LongInt;
Begin
  Case K Of
    W_QUAD : Begin Quad := 1; SetBanner('QUATRE CANONS', '', 50); End;
    W_ESCORT : Begin Esc[0] := 1; Esc[1] := 1; SetBanner('DEUX AILIERS', '', 50); End;
    W_BOMB :
      Begin
        For I := 0 To MaxE - 1 Do
          If (EOn[I] <> 0) And (ET[I] >= 0) And (EY[I] > -8 * 16) And (EY[I] < FH * 16) Then
          Begin
            If EK[I] = K_BOSS Then
            Begin
              EHP[I] := EHP[I] - 10; EFl[I] := 6;
              If EHP[I] <= 0 Then KillEnemy(I);
            End
            Else KillEnemy(I);
          End;
        ClearBullets;
        SetBanner('ECLAIR', 'ennemis d' + Chr(130) + 'truits', 50);
      End;
    W_LOOP : Begin Inc(Loops); SetBanner('LOOPING DE PLUS', '', 50); End;
    W_LIFE :
      Begin
        If Lives < 9 Then Inc(Lives);
        SetBanner('AVION DE PLUS', '', 50);
      End;
    W_PTS : Begin AddScore(1000); SetBanner('1 000 POINTS', '', 50); End;
  End;
  PlaySnd(SN_POW);
  PadRumble(0, 90, 3, 0);
  PanelDirty := 1;
End;

Procedure MovePlayer;
Var Dx, Dy, Spd, Tx, Ty : LongInt;
Begin
  If PAlive = 0 Then
  Begin
    Dec(DeadT);
    If DeadT <= 0 Then
    Begin
      If Lives > 0 Then
      Begin
        PX := 128 * 16; PY := (FH - 50) * 16; PAlive := 1; PInv := 80; Loops := 3; LoopT := 0;
        ClearBullets;
        PanelDirty := 1;
      End
      Else If (State <> S_OVER) Then
      Begin
        State := S_OVER; StT := 0;
        SetBanner('FIN DE LA PARTIE', '', 0);
        If (Attract = 0) And (AutoAll = 0) Then Inc(Games);
        PanelDirty := 1;
      End;
    End;
    Exit;
  End;
  If PInv > 0 Then Dec(PInv);
  If FireCD > 0 Then Dec(FireCD);
  Case State Of
    S_TAKEOFF :
      Begin
        PScale := 200 + StT * 56 Div 70; PShad := 2 + StT * 12 Div 70;
        If StT >= 70 Then
        Begin
          State := S_FLY; StT := 0; PScale := 256; PShad := 14;
        End;
      End;
    S_FLY :
      Begin
        If LoopT > 0 Then
        Begin
          Inc(LoopT);
          If LoopT >= LoopLen Then LoopT := 0;
        End
        Else If (LoopReq <> 0) And (Loops > 0) Then
        Begin
          LoopT := 1; Dec(Loops);
          PlaySnd(SN_LOOP);
          PanelDirty := 1;
        End;
        Dx := InR - InL; Dy := InD - InU;
        If LoopT > 0 Then Spd := 24 Else Spd := 48;
        If (Dx = 0) And (Dy = 0) And ((InVX <> 0) Or (InVY <> 0)) Then
        Begin
          { stick de la manette : vitesse proportionnelle (InVX, InVY en 1/16
            de point par pas, 48 pour une fleche) }
          PX := PX + InVX * Spd Div 48; PY := PY + InVY * Spd Div 48;
          If InVX > 16 Then Dx := 1 Else If InVX < -16 Then Dx := -1;
        End
        Else
        Begin
          PX := PX + Dx * Spd; PY := PY + Dy * Spd;
        End;
        If PX < 14 * 16 Then PX := 14 * 16;
        If PX > (FW - 14) * 16 Then PX := (FW - 14) * 16;
        If PY < 40 * 16 Then PY := 40 * 16;
        If PY > (FH - 16) * 16 Then PY := (FH - 16) * 16;
        PBank := Dx;
        If (LoopT = 0) And (InFire <> 0) And (FireCD <= 0) Then FireShots;
      End;
    S_LANDING :
      Begin
        Tx := 128 * 16; Ty := ScrOfWorld(CarB + 96) * 16;
        Dx := Tx - PX; Dy := Ty - PY;
        If Dx > 32 Then Dx := 32;
        If Dx < -32 Then Dx := -32;
        If Dy > 40 Then Dy := 40;
        If Dy < -40 Then Dy := -40;
        PX := PX + Dx; PY := PY + Dy; PBank := 0; LoopT := 0;
        If (Scroll >= StageLen - 40) And (Abs(Tx - PX) <= 32) And (Abs(Ty - PY) <= 40) Then
        Begin
          Inc(LandT);
          PScale := 256 - LandT * 56 Div 40; PShad := 14 - LandT * 12 Div 40;
          If LandT >= 40 Then
          Begin
            State := S_TALLY; StT := 0;
            If StageSpawn > 0 Then TallyPct := StageKill * 100 Div StageSpawn Else TallyPct := 100;
            If TallyPct > 100 Then TallyPct := 100;
            TallyBonus := TallyPct * 100;
            If TallyPct = 100 Then TallyBonus := TallyBonus + 10000;
            PlaySnd(SN_CLEAR);
            PanelDirty := 1;
          End;
        End;
      End;
  End;
  LoopReq := 0;
End;

Procedure MoveBoss(I : LongInt); Register;
Var Spd : LongInt;
Begin
  Inc(BossT);
  Spd := BulletSpeed - 4;
  If BossT < 130 Then EY[I] := EY[I] + 16
  Else If BossT < 1380 Then
  Begin
    EX[I] := 128 * 16 + 70 * SinA((BossT - 130) Div 2) Div 16;
    EY[I] := 100 * 16 + 20 * SinA(BossT - 130) Div 16;
    If (State = S_FLY) And (PAlive <> 0) Then
    Begin
      If BossT Mod 56 = 0 Then
      Begin
        AimBullet(EX[I], EY[I] + 18 * 16, Spd, -20); AimBullet(EX[I], EY[I] + 18 * 16, Spd, -10);
        AimBullet(EX[I], EY[I] + 18 * 16, Spd, 0);
        AimBullet(EX[I], EY[I] + 18 * 16, Spd, 10); AimBullet(EX[I], EY[I] + 18 * 16, Spd, 20);
      End;
      If (BossT Mod 56 = 28) And (Stage >= 8) Then
      Begin
        AimBullet(EX[I] - 22 * 16, EY[I], Spd + 4, 0); AimBullet(EX[I] + 22 * 16, EY[I], Spd + 4, 0);
      End;
      If (BossT Mod 56 = 40) And (Level >= 1) Then AimBullet(EX[I], EY[I], Spd + 8, 0);
    End;
  End
  Else
  Begin
    EY[I] := EY[I] - 28;
    If EY[I] < -50 * 16 Then
    Begin
      EOn[I] := 0; BossOn := 0;
      SetBanner('LA FORTERESSE', 's''est ' + Chr(130) + 'chapp' + Chr(130) + 'e', 70);
    End;
  End;
End;

Function FireRate : LongInt;
Var R : LongInt;
Begin
  R := (6 + Stage Div 2) * (Level + 2) Div 3;
  If R > 40 Then R := 40;
  FireRate := R;
End;

Procedure MoveEnemies;
Var I, D, Turn, Hx, Hy, Cr, Hw, Hh, K : LongInt; Shoot : Boolean;
Begin
  Shoot := (State = S_FLY) And (PAlive <> 0);
  For I := 0 To MaxE - 1 Do
  Begin
    If EOn[I] = 0 Then Continue;
    If ET[I] < 0 Then
    Begin
      Inc(ET[I]);
      If ET[I] = 0 Then Inc(StageSpawn);
      Continue;
    End;
    Inc(ET[I]);
    If EFl[I] > 0 Then Dec(EFl[I]);
    If EK[I] = K_BOSS Then MoveBoss(I)
    Else
    Begin
      Dec(ESegT[I]);
      If (ESegT[I] <= 0) And (PatData[EPi[I]] <> 9999) Then
      Begin
        EPi[I] := EPi[I] + 2;
        ESegT[I] := PatData[EPi[I]];
      End;
      Turn := PatData[EPi[I] + 1] * EMir[I];
      If (EPat[I] = P_HOME) And (EY[I] < PY - 70 * 16) And (ET[I] > 10) Then
      Begin
        Hx := SinA(EA[I] Shr 4); Hy := -CosA(EA[I] Shr 4);
        Cr := Hx * ((PY - EY[I]) Div 16) - Hy * ((PX - EX[I]) Div 16);
        If Cr > 0 Then Turn := 22 Else If Cr < 0 Then Turn := -22;
      End;
      EA[I] := (EA[I] + Turn) And 4095;
      D := EA[I] Shr 4;
      EX[I] := EX[I] + ESpd[I] * SinA(D) Div 256;
      EY[I] := EY[I] - ESpd[I] * CosA(D) Div 256;
    End;
    If EOn[I] = 0 Then Continue;
    { sortie de l'ecran }
    If (ET[I] > 40) And (EK[I] <> K_BOSS) And ((EX[I] < -30 * 16) Or (EX[I] > (FW + 30) * 16) Or (EY[I] < -40 * 16) Or
       (EY[I] > (FH + 40) * 16)) Then
    Begin
      EOn[I] := 0;
      If (EGrp[I] >= 0) And (EGrp[I] < 4) Then GrpFail[EGrp[I]] := 1;
      Continue;
    End;
    { tir }
    If Shoot And (EY[I] > 8 * 16) And (EY[I] < FH * 16) Then
    Begin
      If EFire[I] > 0 Then Dec(EFire[I]);
      If EK[I] = K_MEDIUM Then
      Begin
        If (EFire[I] <= 0) And (EY[I] < PY - 30 * 16) Then
        Begin
          AimBullet(EX[I], EY[I] + 10 * 16, BulletSpeed, -12); AimBullet(EX[I], EY[I] + 10 * 16, BulletSpeed, 0);
          AimBullet(EX[I], EY[I] + 10 * 16, BulletSpeed, 12);
          EFire[I] := 75 - Level * 12;
        End;
      End
      Else If EK[I] <> K_BOSS Then
        If (EFire[I] <= 0) And (EY[I] < PY - 48 * 16) And (Rnd(1000) < FireRate) Then
        Begin
          AimBullet(EX[I], EY[I], BulletSpeed, 0);
          EFire[I] := 50 - Level * 10;
        End;
    End;
    { collision avec le chasseur ou un ailier }
    BoxOf(EK[I], Hw, Hh);
    If Vulnerable And (Abs(EX[I] - PX) < (Hw + 6) * 16) And (Abs(EY[I] - PY) < (Hh + 6) * 16) Then
    Begin
      PlayerHit;
      If (EK[I] <> K_BOSS) And (EK[I] <> K_MEDIUM) Then KillEnemy(I);
      Continue;
    End;
    If (State = S_FLY) And (PAlive <> 0) And (LoopT = 0) And (EK[I] <> K_BOSS) Then
      For K := 0 To 1 Do
        If (EOn[I] <> 0) And (Esc[K] <> 0) And (Abs(EX[I] - EscX(K)) < (Hw + 5) * 16) And
           (Abs(EY[I] - EscY) < (Hh + 5) * 16) Then
        Begin
          LoseEscort(K);
          If EK[I] <> K_MEDIUM Then KillEnemy(I);
        End;
  End;
End;

Procedure MoveShots;
Var K, I, Hw, Hh : LongInt;
Begin
  For K := 0 To MaxPS - 1 Do
  Begin
    If SOn[K] = 0 Then Continue;
    SX[K] := SX[K] + SVX[K]; SY[K] := SY[K] + SVY[K];
    If (SY[K] < -16 * 16) Or (SX[K] < -8 * 16) Or (SX[K] > (FW + 8) * 16) Then
    Begin
      SOn[K] := 0;
      Continue;
    End;
    For I := 0 To MaxE - 1 Do
    Begin
      If (EOn[I] = 0) Or (ET[I] < 0) Then Continue;
      BoxOf(EK[I], Hw, Hh);
      If (Abs(SX[K] - EX[I]) < (Hw + 2) * 16) And (Abs(SY[K] - EY[I]) < (Hh + 4) * 16) Then
      Begin
        SOn[K] := 0;
        Dec(EHP[I]); EFl[I] := 3;
        If EHP[I] <= 0 Then KillEnemy(I)
        Else
        Begin
          AddExp(SX[K] Div 16, SY[K] Div 16, 3, 6, 0);
          PlaySnd(SN_HIT);
        End;
        Break;
      End;
    End;
  End;
End;

Procedure MoveBullets;
Var K, J : LongInt;
Begin
  For K := 0 To MaxEB - 1 Do
  Begin
    If BOn[K] = 0 Then Continue;
    BX[K] := BX[K] + BVX[K]; BY[K] := BY[K] + BVY[K];
    If (BX[K] < -6 * 16) Or (BX[K] > (FW + 6) * 16) Or (BY[K] < -6 * 16) Or (BY[K] > (FH + 6) * 16) Then
    Begin
      BOn[K] := 0;
      Continue;
    End;
    If Vulnerable And (Abs(BX[K] - PX) < 4 * 16) And (Abs(BY[K] - (PY + 16)) < 5 * 16) Then
    Begin
      BOn[K] := 0;
      PlayerHit;
      Continue;
    End;
    If (State = S_FLY) And (PAlive <> 0) And (LoopT = 0) Then
      For J := 0 To 1 Do
        If (BOn[K] <> 0) And (Esc[J] <> 0) And (Abs(BX[K] - EscX(J)) < 6 * 16) And (Abs(BY[K] - EscY) < 5 * 16) Then
        Begin
          BOn[K] := 0;
          LoseEscort(J);
        End;
  End;
End;

Procedure MoveMisc;
Var K : LongInt;
Begin
  { medaille }
  If PowOn <> 0 Then
  Begin
    Inc(PowT);
    If PowT Mod 4 <> 0 Then Inc(PowY);
    If (PAlive <> 0) And (State = S_FLY) And (Abs(PowX * 16 - PX) < 16 * 16) And (Abs(PowY * 16 - PY) < 16 * 16) Then
    Begin
      PowOn := 0;
      ApplyPow(PowK);
    End
    Else If PowY > FH + 12 Then PowOn := 0;
  End;
  { nuages }
  For K := 0 To MaxCl - 1 Do
  Begin
    ClY[K] := ClY[K] + ClSp[K];
    If ClY[K] > FH * 16 Then
    Begin
      ClY[K] := (-48 - Rnd(220)) * 16; ClX[K] := Rnd(FW + 60) - 90; ClSh[K] := Rnd(4); ClSp[K] := 20 + Rnd(10);
    End;
  End;
  { explosions }
  For K := 0 To MaxX - 1 Do
    If XOn[K] <> 0 Then
    Begin
      Inc(XT[K]);
      If XT[K] >= XLen[K] Then XOn[K] := 0;
    End;
End;

{ ==================================================================== }
{ Pilote automatique (demonstration et essais)                          }
{ ==================================================================== }

{ positions prevues des balles et des ennemis aux pas T = 1 a 10 (elles ne
  dependent pas du mouvement essaye) : DpX, DpY, et la marge a retirer
  (0 pour une balle ; Hw + 2, Hh + 2 pour un ennemi) ; DpN[T] entrees au
  pas T, a partir de DpO[T] }
Var
  DpX, DpY, DpW, DpH : Array[0..(MaxEB + MaxE) * 10 - 1] Of LongInt;
  DpO, DpN : Array[1..10] Of LongInt;

Procedure DemoPilot;
Var M, Mx, My, T, K, Px1, Py1, Ex1, Ey1, D, Dmin, Sc, BestSc, BestM, Tx, Ty, BestD, Hw, Hh, Dd, Sp, J, J1, N : LongInt;
    Vx, Vy, E : Array[0..MaxE - 1] Of LongInt;
    NE : LongInt;
Begin
  { cible : la medaille, sinon l'ennemi le plus commode au-dessus }
  Tx := 128; Ty := 330;
  If PowOn <> 0 Then
  Begin
    Tx := PowX; Ty := MaxI(200, MinI(370, PowY));
  End
  Else
  Begin
    BestD := 999999;
    For K := 0 To MaxE - 1 Do
      If (EOn[K] <> 0) And (ET[K] >= 0) And (EY[K] > 0) And (EY[K] < PY - 40 * 16) Then
      Begin
        D := Abs(EX[K] - PX) Div 16 + (PY - EY[K]) Div 64;
        If EK[K] = K_RED Then D := D - 40;
        If D < BestD Then
        Begin
          BestD := D; Tx := EX[K] Div 16;
        End;
      End;
  End;
  If CheapAI <> 0 Then
  Begin
    { essais : pilote simple, sans esquive }
    InL := Ord(Tx < PX Div 16 - 2); InR := Ord(Tx > PX Div 16 + 2); InU := Ord(Ty < PY Div 16 - 2);
    InD := Ord(Ty > PY Div 16 + 2); InFire := 1;
    Exit;
  End;
  { vitesses des ennemis (le boss reste en place dans la prevision) }
  NE := 0;
  For K := 0 To MaxE - 1 Do
    If (EOn[K] <> 0) And (ET[K] >= 0) Then
    Begin
      E[NE] := K;
      If EK[K] = K_BOSS Then
      Begin
        Vx[NE] := 0; Vy[NE] := 0;
      End
      Else
      Begin
        Sp := ESpd[K];
        Vx[NE] := Sp * SinA(EA[K] Shr 4) Div 256;
        Vy[NE] := Sp * CosA(EA[K] Shr 4) Div 256;
      End;
      Inc(NE);
    End;
  N := 0;
  For T := 1 To 10 Do
  Begin
    DpO[T] := N;
    For K := 0 To MaxEB - 1 Do
      If BOn[K] <> 0 Then
      Begin
        DpX[N] := (BX[K] + BVX[K] * T) Div 16; DpY[N] := (BY[K] + BVY[K] * T) Div 16 - 1;
        DpW[N] := 0; DpH[N] := 0;
        Inc(N);
      End;
    For J := 0 To NE - 1 Do
    Begin
      K := E[J];
      BoxOf(EK[K], Hw, Hh);
      DpX[N] := (EX[K] + Vx[J] * T) Div 16; DpY[N] := (EY[K] - Vy[J] * T) Div 16;
      DpW[N] := Hw + 2; DpH[N] := Hh + 2;
      Inc(N);
    End;
    DpN[T] := N - DpO[T];
  End;
  BestSc := -999999; BestM := 4;
  For M := 0 To 8 Do
  Begin
    Mx := M Mod 3 - 1; My := M Div 3 - 1;
    Dmin := 60;
    For T := 1 To 10 Do
    Begin
      Px1 := PX Div 16 + Mx * 3 * T; Py1 := PY Div 16 + My * 3 * T;
      If (Px1 < 14) Or (Px1 > FW - 14) Or (Py1 < 40) Or (Py1 > FH - 16) Then
      Begin
        Px1 := MaxI(14, MinI(FW - 14, Px1)); Py1 := MaxI(40, MinI(FH - 16, Py1));
      End;
      { distance (la plus grande des deux, moins la marge) a chaque balle et a chaque ennemi }
      J1 := DpO[T] + DpN[T] - 1;
      For J := DpO[T] To J1 Do
      Begin
        Ex1 := Abs(DpX[J] - Px1) - DpW[J]; Ey1 := Abs(DpY[J] - Py1) - DpH[J];
        If Ex1 > Ey1 Then D := Ex1 Else D := Ey1;
        If D < Dmin Then Dmin := D;
      End;
    End;
    Px1 := PX Div 16 + Mx * 30; Py1 := PY Div 16 + My * 30;
    Dd := Abs(Tx - Px1) + Abs(Ty - Py1) Div 3;
    If Dmin > 24 Then Sc := 24 * 100 Else Sc := Dmin * 100;
    Sc := Sc - Dd * 4;
    If Sc > BestSc Then
    Begin
      BestSc := Sc; BestM := M;
    End;
  End;
  Mx := BestM Mod 3 - 1; My := BestM Div 3 - 1;
  InL := Ord(Mx < 0); InR := Ord(Mx > 0); InU := Ord(My < 0); InD := Ord(My > 0);
  InFire := 1;
  If (BestSc < 600) And (Loops > 0) And (LoopT = 0) And (State = S_FLY) Then LoopReq := 1;
End;

Procedure ReadControls;
Var K : LongInt;
Begin
  If (AutoAll <> 0) Or (Attract <> 0) Then DemoPilot
  Else
  Begin
    InL := Ord(KeyT[0] > 0); InR := Ord(KeyT[1] > 0); InU := Ord(KeyT[2] > 0); InD := Ord(KeyT[3] > 0);
    InFire := Ord((AutoFire <> 0) Or (FireT > 0));
    { manette (lue par PadPoll) : croix comme les fleches, A ou gachette
      droite comme Espace, stick gauche en analogique (InVX, InVY) }
    If (PadDir And 1) <> 0 Then InL := 1;
    If (PadDir And 2) <> 0 Then InR := 1;
    If (PadDir And 4) <> 0 Then InU := 1;
    If (PadDir And 8) <> 0 Then InD := 1;
    If PadFire <> 0 Then InFire := 1;
  End;
  If (AutoAll = 0) And (Attract = 0) Then
  Begin
    InVX := PadVX; InVY := PadVY;
  End
  Else
  Begin
    InVX := 0; InVY := 0;
  End;
  For K := 0 To 3 Do
    If KeyT[K] > 0 Then Dec(KeyT[K]);
  If FireT > 0 Then Dec(FireT);
End;

Procedure GameStep;
Begin
  Inc(Frm); Inc(StT);
  If BannerT > 0 Then Dec(BannerT);
  ReadControls;
  { defilement : arrete pendant la forteresse et a l'appontage }
  If BossOn = 0 Then BossHold := 0;
  If ((State = S_TAKEOFF) Or (State = S_FLY)) And (BossHold = 0) Then Inc(Scroll)
  Else If (State = S_LANDING) And (Scroll < StageLen - 40) Then Inc(Scroll);
  If State = S_FLY Then
    While (WvIdx < NWv) And (WvAt[WvIdx] <= Scroll) Do
    Begin
      LaunchWave(WvIdx);
      Inc(WvIdx);
    End;
  MovePlayer;
  MoveEnemies;
  MoveShots;
  MoveBullets;
  MoveMisc;
  Case State Of
    S_FLY :
      If (Scroll >= StageLen - FH + 40) And (BossOn = 0) And (PAlive <> 0) Then
      Begin
        State := S_LANDING; StT := 0; LandT := 0;
        ClearBullets;
        SetBanner('APPONTAGE', '', 60);
      End;
    S_TALLY :
      Begin
        If StT = 60 Then AddScore(TallyBonus);
        If StT >= 150 Then
        Begin
          If Stage >= NStage Then
          Begin
            State := S_WIN; StT := 0;
            SetBanner('MISSION ACCOMPLIE', '', 0);
            If (Attract = 0) And (AutoAll = 0) Then Inc(Games);
          End
          Else StartStage(Stage + 1);
        End;
      End;
    S_OVER, S_WIN :
      If ((AutoAll <> 0) Or (Attract <> 0)) And (StT > 150) Then
      Begin
        FirstStage := 1;
        NewGame;
      End;
  End;
End;

{ ==================================================================== }
{ Image du champ de jeu                                                 }
{ ==================================================================== }

Function SmallDir(I : LongInt) : LongInt; Register;
Begin
  SmallDir := SP_ROT + (((EA[I] + 64) Shr 7) And (NRot - 1));
End;

Function HeadingDown(I : LongInt) : Boolean; Register;
Begin
  HeadingDown := (EA[I] > 1024) And (EA[I] < 3072);
End;

Procedure DrawPow;
Var C, X, Y : LongInt;
Begin
  If PowOn = 0 Then Exit;
  Case PowK Of
    W_QUAD : C := C_POWR;
    W_ESCORT : C := C_POWB;
    W_BOMB : C := C_POWW;
    W_LOOP : C := C_POWY;
    W_LIFE : C := C_POWG;
  Else
    C := C_POWS;
  End;
  X := PowX + SinA(PowT * 4) * 6 Div 256; Y := PowY;
  If (PowT Div 6) Mod 2 = 0 Then FDisc(X, Y, 10, C_WHITE) Else FDisc(X, Y, 10, C_GOLD);
  FDisc(X, Y, 8, C);
  { lettres P O W en points }
  FRect(X - 6, Y - 2, X - 6, Y + 2, C_BLACK); FRect(X - 5, Y - 2, X - 4, Y - 2, C_BLACK);
  FRect(X - 4, Y - 1, X - 4, Y - 1, C_BLACK); FRect(X - 5, Y, X - 4, Y, C_BLACK);
  FRect(X - 2, Y - 2, X, Y - 2, C_BLACK); FRect(X - 2, Y + 2, X, Y + 2, C_BLACK);
  FRect(X - 2, Y - 1, X - 2, Y + 1, C_BLACK); FRect(X, Y - 1, X, Y + 1, C_BLACK);
  FRect(X + 2, Y - 2, X + 2, Y + 2, C_BLACK); FRect(X + 6, Y - 2, X + 6, Y + 2, C_BLACK);
  FRect(X + 3, Y + 1, X + 3, Y + 1, C_BLACK); FRect(X + 4, Y, X + 4, Y, C_BLACK);
  FRect(X + 5, Y + 1, X + 5, Y + 1, C_BLACK);
End;

Procedure DrawExplosions;
Var K, P, R, X, Y, J, A, D : LongInt;
Begin
  For K := 0 To MaxX - 1 Do
  Begin
    If (XOn[K] = 0) Or (XT[K] < 0) Then Continue;
    P := XT[K] * 256 Div XLen[K];
    R := XSz[K] * MinI(256, P * 3) Div 256;
    X := XX[K]; Y := XY[K];
    If P < 70 Then
    Begin
      FDisc(X, Y, R, C_EXP2); FDisc(X, Y, R * 2 Div 3, C_EXP1);
    End
    Else If P < 140 Then
    Begin
      FDisc(X, Y, R, C_EXP3); FDisc(X, Y, R * 2 Div 3, C_EXP2); FDisc(X, Y, R Div 3, C_EXP1);
    End
    Else If P < 200 Then
    Begin
      FDisc(X, Y, R, C_EXP4); FDisc(X, Y, R Div 2, C_EXP3);
    End
    Else
    Begin
      FDisc(X, Y - (P - 200) Div 16, R * (300 - P) Div 100, C_SMOKE);
    End;
    If (P < 180) And (XSz[K] >= 8) Then
      For J := 0 To 5 Do
      Begin
        A := J * 43 + XSz[K] * 7;
        D := R + P Div 10;
        FPix(X + SinA(A) * D Div 256, Y - CosA(A) * D Div 256, C_EXP2);
        FPix(X + SinA(A) * D Div 256 + 1, Y - CosA(A) * D Div 256, C_EXP1);
      End;
  End;
End;

Procedure DrawPlayer;
Var X, Y, Ph, Sx, Sy, Oy, K : LongInt;
Begin
  If PAlive = 0 Then Exit;
  If (PInv > 0) And ((Frm Div 3) Mod 2 = 0) Then Exit;
  X := PX Div 16; Y := PY Div 16;
  Sx := PScale; Sy := PScale; Oy := 0;
  If LoopT > 0 Then
  Begin
    Ph := LoopT * 256 Div LoopLen;
    Sy := PScale * CosA(Ph) Div 256;
    Sx := PScale - Abs(SinA(Ph)) Div 6;
    Oy := -SinA(Ph Div 2) * 34 Div 256;
  End
  Else If PBank <> 0 Then Sx := PScale - 26;
  { ailiers }
  For K := 0 To 1 Do
    If Esc[K] <> 0 Then
      DrawScaled(SP_SMALL, EscX(K) Div 16, EscY Div 16 + Oy, V_ESCORT, Sx * 15 Div 16, Sy * 15 Div 16);
  DrawScaled(SP_PLAYER, X, Y + Oy, V_PLAYER, Sx, Sy);
End;

Procedure DrawShadows;
Var I, X, Y, Sx, Sy, Ph, K, Sh : LongInt;
Begin
  For I := 0 To MaxE - 1 Do
  Begin
    If (EOn[I] = 0) Or (ET[I] < 0) Then Continue;
    X := EX[I] Div 16; Y := EY[I] Div 16;
    Case EK[I] Of
      K_MEDIUM : DrawShadow(SP_MEDIUM, X + 12, Y + 18, 230, 230);
      K_BOSS : DrawShadow(SP_BIG, X + 18, Y + 28, 220, 220);
    Else
      DrawShadow(SmallDir(I), X + 9, Y + 13, 220, 220);
    End;
  End;
  If PAlive <> 0 Then
  Begin
    Sx := PScale * 9 Div 10; Sy := Sx; Sh := PShad;
    If LoopT > 0 Then
    Begin
      Ph := LoopT * 256 Div LoopLen;
      Sy := Sx * CosA(Ph) Div 256;
      Sh := PShad + Abs(SinA(Ph Div 2)) * 10 Div 256;
    End;
    X := PX Div 16 + Sh * 2 Div 3; Y := PY Div 16 + Sh;
    DrawShadow(SP_PLAYER, X, Y, Sx, Sy);
    For K := 0 To 1 Do
      If Esc[K] <> 0 Then DrawShadow(SP_SMALL, EscX(K) Div 16 + Sh * 2 Div 3, EscY Div 16 + Sh, Sx * 15 Div 16, Sy * 15 Div 16);
  End;
End;

Procedure DrawEnemies;
Var I, V : LongInt;
Begin
  For I := 0 To MaxE - 1 Do
  Begin
    If (EOn[I] = 0) Or (ET[I] < 0) Then Continue;
    V := EVar[I];
    If EFl[I] > 0 Then V := V_FLASH;
    Case EK[I] Of
      K_MEDIUM : DrawSpr(SP_MEDIUM, EX[I] Div 16, EY[I] Div 16, V, HeadingDown(I));
      K_BOSS : DrawSpr(SP_BIG, EX[I] Div 16, EY[I] Div 16, V, (BossT < 1380));
    Else
      DrawSpr(SmallDir(I), EX[I] Div 16, EY[I] Div 16, V, False);
    End;
  End;
End;

Procedure DrawShots;
Var K, X, Y, C : LongInt;
Begin
  For K := 0 To MaxPS - 1 Do
    If SOn[K] <> 0 Then
    Begin
      X := SX[K] Div 16; Y := SY[K] Div 16;
      FRect(X, Y, X + 1, Y + 2, C_BUL1); FRect(X, Y + 3, X + 1, Y + 6, C_BUL2);
    End;
  For K := 0 To MaxEB - 1 Do
    If BOn[K] <> 0 Then
    Begin
      X := BX[K] Div 16; Y := BY[K] Div 16;
      If ((Frm + K) Div 3) Mod 2 = 0 Then C := C_EBUL Else C := C_EXP3;
      FRect(X - 1, Y - 2, X + 1, Y + 2, C); FRect(X - 2, Y - 1, X + 2, Y + 1, C);
      FRect(X - 1, Y - 1, X + 1, Y + 1, C_EBUL2);
    End;
End;

Procedure DrawOverlay;
Var S : String; Y : LongInt;
Begin
  If Attract <> 0 Then
  Begin
    Dim(16, 92, FW - 17, 252);
    FBig(128, 100, 'AVIATION', C_GOLD);
    FBig(128, 136, 'DE 1942', C_GOLD);
    FText(128, 184, '32 ' + Chr(130) + 'tapes - 3 loopings', C_WHITE);
    If (Frm Div 20) Mod 2 = 0 Then
    Begin
      If PadReady Then FText(128, 222, 'Entr' + Chr(130) + 'e ou A : jouer', C_YEL)
      Else FText(128, 222, 'Entr' + Chr(130) + 'e : nouvelle partie', C_YEL);
    End;
    Exit;
  End;
  If State = S_TALLY Then
  Begin
    Dim(16, 110, FW - 17, 262);
    FText(128, 120, Chr(144) + 'TAPE ' + IStr(Stage) + ' TERMIN' + Chr(144) + 'E', C_GOLD);
    FText(128, 150, 'Avions abattus', C_WHITE);
    FBig(128, 172, IStr(StageKill) + '/' + IStr(StageSpawn) + '  ' + IStr(TallyPct) + '%', C_WHITE);
    If StT >= 30 Then FText(128, 214, 'Prime : ' + IStr(TallyBonus) + ' points', C_YEL);
    If (TallyPct = 100) And (StT >= 30) Then FText(128, 236, 'Tableau parfait !', C_GOLD);
    Exit;
  End;
  If (State = S_OVER) Or (State = S_WIN) Then
  Begin
    Dim(12, 120, FW - 13, 262);
    If State = S_OVER Then FBig(128, 130, 'FIN DE PARTIE', C_GOLD) Else FBig(128, 130, 'VICTOIRE', C_GOLD);
    If State = S_WIN Then FText(128, 168, 'Les 32 ' + Chr(130) + 'tapes sont gagn' + Chr(130) + 'es', C_WHITE)
    Else FText(128, 168, 'Arriv' + Chr(130) + ' ' + Chr(133) + ' l''' + Chr(130) + 'tape ' + IStr(Stage), C_WHITE);
    FText(128, 190, 'Score : ' + IStr(Score), C_WHITE);
    If (AutoAll = 0) And ((Frm Div 20) Mod 2 = 0) Then
    Begin
      If PadReady Then FText(128, 228, 'Entr' + Chr(130) + 'e ou A : rejouer', C_YEL)
      Else FText(128, 228, 'Entr' + Chr(130) + 'e : rejouer', C_YEL);
    End;
    Exit;
  End;
  If Paused <> 0 Then
  Begin
    { manette : question "Nouvelle partie ?" ou manette debranchee }
    If (PadAsk <> 0) Or (PadOff <> 0) Then
    Begin
      Dim(16, 160, FW - 17, 262);
      FBig(128, 172, 'PAUSE', C_WHITE);
      If PadAsk <> 0 Then
      Begin
        FText(128, 214, 'Nouvelle partie ?', C_YEL);
        FText(128, 236, 'A : oui     B : non', C_WHITE);
      End
      Else
      Begin
        FText(128, 214, 'Manette d' + Chr(130) + 'branch' + Chr(130) + 'e', C_YEL);
        FText(128, 236, 'Menu, A ou P : reprendre', C_WHITE);
      End;
      Exit;
    End;
    Dim(40, 170, FW - 41, 230);
    FBig(128, 184, 'PAUSE', C_WHITE);
    Exit;
  End;
  If (BannerT > 0) And (Banner <> '') Then
  Begin
    Y := 150;
    If Length(Banner) > 15 Then FText(128, Y + 8, Banner, C_GOLD) Else FBig(128, Y, Banner, C_GOLD);
    S := Banner2;
    If S <> '' Then FText(128, Y + 40, S, C_WHITE);
  End;
  If AutoAll <> 0 Then FText(128, FH - 20, 'D' + Chr(130) + 'monstration', C_WHITE);
End;

Procedure RenderField;
Begin
  RenderBack;
  DrawShadows;
  RenderClouds;
  DrawPow;
  DrawEnemies;
  DrawShots;
  DrawPlayer;
  DrawExplosions;
  DrawOverlay;
End;

{ ==================================================================== }
{ Panneau gris a droite (dans l'image, x >= PX0)                         }
{ ==================================================================== }

Procedure Sunken(X1, Y1, X2, Y2 : LongInt);
Begin
  Rect(X1, Y1, X2, Y2, C_PLCD);
  Rect(X1, Y1, X2, Y1, C_PDARK); Rect(X1, Y1, X1, Y2, C_PDARK);
  Rect(X1, Y2, X2, Y2, C_PWHITE); Rect(X2, Y1, X2, Y2, C_PWHITE);
  Rect(X1 + 1, Y1 + 1, X2 - 1, Y1 + 1, C_PBLACK); Rect(X1 + 1, Y1 + 1, X1 + 1, Y2 - 1, C_PBLACK);
End;

Procedure Field(Y : LongInt; Lbl, Val : String);
Begin
  FbText(PX0 + 8, Y, Lbl, C_PBLACK, 1);
  Sunken(PX0 + 8, Y + 17, PX0 + PW - 9, Y + 38);
  FbText(PX0 + PW - 13 - Length(Val) * 8, Y + 20, Val, C_PBLACK, 1);
End;

{ petit dessin du panneau : un point sur deux }
Procedure PSpr(N, X0, Y0, V : LongInt);
Var W, H, O, X, Y, B : LongInt;
Begin
  W := SprW[N]; H := SprH[N]; O := SprOfs[N];
  Y := 0;
  While Y < H Do
  Begin
    X := 0;
    While X < W Do
    Begin
      B := SprPix[O + Y * W + X];
      If B <> 0 Then
      Begin
        If B = 4 Then B := C_PROP2 Else B := SprCol(B, V);
        Pix(X0 + X Div 2, Y0 + Y Div 2, B);
      End;
      X := X + 2;
    End;
    Y := Y + 2;
  End;
End;

Procedure RenderPanel;
Var K, Pct, W, X : LongInt; S : String;
Begin
  Rect(PX0, 0, PX0 + PW - 1, BH - 1, C_PANEL);
  Rect(PX0, 0, PX0 + PW - 1, 0, C_PWHITE); Rect(PX0, 0, PX0, BH - 1, C_PWHITE);
  Rect(PX0, BH - 1, PX0 + PW - 1, BH - 1, C_PDARK); Rect(PX0 + PW - 1, 0, PX0 + PW - 1, BH - 1, C_PDARK);
  FbText(PX0 + (PW - 16 * 8) Div 2, 5, 'Aviation de 1942', C_PNAVY, 1);
  Rect(PX0 + 6, 24, PX0 + PW - 7, 24, C_PDARK); Rect(PX0 + 6, 25, PX0 + PW - 7, 25, C_PWHITE);
  Field(28, 'Score', IStr(Score));
  Field(70, 'Record', IStr(Best));
  If (State = S_OVER) Or (State = S_WIN) Then S := IStr(Stage) + ' / ' + IStr(NStage)
  Else S := IStr(Stage) + ' / ' + IStr(NStage);
  Field(112, Chr(144) + 'tape', S);
  { avions de reserve }
  FbText(PX0 + 8, 154, 'Avions', C_PBLACK, 1);
  For K := 0 To MinI(Lives, 9) - 2 Do PSpr(SP_PLAYER, PX0 + 8 + K * 16, 172, V_PLAYER);
  If Lives <= 1 Then FbText(PX0 + 8, 172, '(dernier)', C_PDARK, 1);
  { loopings }
  FbText(PX0 + 8, 190, 'Loopings', C_PBLACK, 1);
  For K := 0 To MinI(Loops, 8) - 1 Do
  Begin
    Ring(PX0 + 14 + K * 17, 214, 6, 2, C_PNAVY);
    Rect(PX0 + 14 + K * 17 + 3, 207, PX0 + 14 + K * 17 + 6, 208, C_PANEL);
    Pix(PX0 + 14 + K * 17 + 6, 206, C_PNAVY); Pix(PX0 + 14 + K * 17 + 7, 207, C_PNAVY);
  End;
  If Loops = 0 Then FbText(PX0 + 8, 206, '(aucun)', C_PDARK, 1);
  { armes }
  FbText(PX0 + 8, 226, 'Armes', C_PBLACK, 1);
  If Quad <> 0 Then FbText(PX0 + 16, 244, '4 canons', C_PRED, 1) Else FbText(PX0 + 16, 244, '2 canons', C_PBLACK, 1);
  K := Esc[0] + Esc[1];
  If K = 0 Then FbText(PX0 + 16, 260, 'sans ailier', C_PDARK, 1)
  Else If K = 1 Then FbText(PX0 + 16, 260, '1 ailier', C_PGREEN, 1)
  Else FbText(PX0 + 16, 260, '2 ailiers', C_PGREEN, 1);
  { avions abattus dans l'etape }
  If StageSpawn > 0 Then Pct := StageKill * 100 Div StageSpawn Else Pct := 0;
  Field(280, 'Abattus', IStr(StageKill) + '/' + IStr(StageSpawn) + '  ' + IStr(Pct) + '%');
  { parcours de l'etape : porte-avions au depart et a l'arrivee }
  FbText(PX0 + 8, 324, 'Parcours', C_PBLACK, 1);
  Sunken(PX0 + 8, 342, PX0 + PW - 9, 356);
  W := PW - 22;
  If StageLen > 0 Then X := MinI(W, Scroll * W Div StageLen) Else X := 0;
  Rect(PX0 + 10, 344, PX0 + 10 + X, 354, C_POWB);
  Rect(PX0 + 10, 348, PX0 + 13, 350, C_PDARK); Rect(PX0 + PW - 15, 348, PX0 + PW - 11, 350, C_PDARK);
  { niveau et options }
  Case Level Of
    0 : S := 'facile';
    1 : S := 'normal';
  Else
    S := 'difficile';
  End;
  FbText(PX0 + 8, 364, 'Niveau ' + S, C_PDARK, 1);
  If AutoFire <> 0 Then FbText(PX0 + 8, 380, 'Tir automatique', C_PDARK, 1)
  Else FbText(PX0 + 8, 380, 'Tir : Espace', C_PDARK, 1);
  PanelDirty := 0;
End;

{ ==================================================================== }
{ Fenetre : dessin, minuterie                                           }
{ ==================================================================== }

Procedure SetMsg;
Begin
  { message passager de la manette (branchee, debranchee, choisie) }
  If PadNoteT > 0 Then
  Begin
    Msg := PadNote;
    Exit;
  End;
  If (Paused <> 0) And (PadOff <> 0) Then
  Begin
    Msg := 'Manette d' + Chr(130) + 'branch' + Chr(130) + 'e : pause (Menu, A ou P).';
    Exit;
  End;
  If PadReady And (AutoAll = 0) Then
  Begin
    If Attract <> 0 Then Msg := 'Entr' + Chr(130) + 'e ou A : nouvelle partie   F1 : r' + Chr(138) + 'gles'
    Else If (State = S_OVER) Or (State = S_WIN) Then
      Msg := 'Partie termin' + Chr(130) + 'e : Entr' + Chr(130) + 'e ou A pour rejouer.'
    Else If (Paused <> 0) And (PadAsk <> 0) Then Msg := 'Nouvelle partie ? A : oui ; B ou Menu : non.'
    Else If Paused <> 0 Then Msg := 'Pause : P, Echap, Menu ou A pour reprendre.'
    Else If AutoFire <> 0 Then Msg := 'Manette : stick ou croix, B ou X : looping'
    Else Msg := 'Manette : stick, A : tir, B ou X : looping';
    Exit;
  End;
  If AutoAll <> 0 Then Msg := 'D' + Chr(130) + 'monstration : l''ordinateur pilote (F2 : jouer).'
  Else If Attract <> 0 Then Msg := 'Entr' + Chr(130) + 'e : nouvelle partie     F1 : r' + Chr(138) + 'gles du jeu'
  Else If (State = S_OVER) Or (State = S_WIN) Then Msg := 'Partie termin' + Chr(130) + 'e : Entr' + Chr(130) + 'e pour rejouer.'
  Else If Paused <> 0 Then Msg := 'Pause : P ou Echap pour reprendre.'
  Else If AutoFire <> 0 Then Msg := 'Fl' + Chr(138) + 'ches : voler    X : looping    P : pause'
  Else Msg := 'Fl' + Chr(138) + 'ches : voler  Espace : tir  X : looping  P : pause';
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Copy(Msg, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + FW + 1, OY + FH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + FW, OY + FH, CLR_BLACK, CLR_PALEGRAY);
  RenderField;
  RenderPanel;
  BlitRect(Hps, 0, 0, FW - 1, FH - 1);
  BlitRect(Hps, PX0, 0, PX0 + PW - 1, BH - 1);
  SetMsg;
  DrawStatus;
  LastMsg := Msg;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ le jeu avance au temps reel (un pas = 40 ms) : si l'image est lente a produire,
  jusqu'a quatre pas de rattrapage ; l'affichage saute des images mais l'action
  garde sa cadence }
Procedure PadPoll; Forward;

Procedure TimerTick;
Var K, Now, Steps, N, Cap : LongInt;
Begin
  If (Modal <> 0) Or (Client = 0) Then Exit;
  { PM ne decoupe pas le dessin par les fenetres qui recouvrent celle-ci : pendant qu'un menu est
    ouvert ou qu'une autre fenetre est active, le jeu est suspendu et rien n'est dessine hors de
    WM_PAINT ; tout est redessine au retour }
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  If (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Or (WinQueryActiveWindow(HWND_DESKTOP) <> Frame) Then
  Begin
    WasActive := 0;
    LastMs := SndNow;
    PadQuiet;
    Exit;
  End;
  If WasActive = 0 Then
  Begin
    WasActive := 1;
    LastMs := SndNow;
    Redraw;
    Exit;
  End;
  PadPoll;
  Now := SndNow;
  K := Now - LastMs;
  LastMs := Now;
  If (K < 0) Or (K > 1000) Then K := 40;
  AccMs := AccMs + K;
  Steps := AccMs Div 40;
  AccMs := AccMs Mod 40;
  If Steps > 4 Then Steps := 4;
  If Paused <> 0 Then Steps := 0;
  For N := 1 To Steps Do
  Begin
    Inc(Tick);
    GameStep;
  End;
  If (Steps = 0) And (Paused = 0) Then Exit;
  If Tick Mod 25 = 0 Then PanelDirty := 1;
  RenderField;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitRect(Hps, 0, 0, FW - 1, FH - 1);
  If PanelDirty <> 0 Then
  Begin
    RenderPanel;
    BlitRect(Hps, PX0, 0, PX0 + PW - 1, BH - 1);
  End;
  SetMsg;
  If Msg <> LastMsg Then
  Begin
    LastMsg := Msg;
    DrawStatus;
  End;
  Dummy := WinReleasePS(Hps);
End;

{ ==================================================================== }
{ Commandes, clavier                                                    }
{ ==================================================================== }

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
  SetMark(CM_LV0, Level = 0); SetMark(CM_LV1, Level = 1); SetMark(CM_LV2, Level = 2);
  SetMark(CM_AUTOF, AutoFire <> 0); SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, AutoAll <> 0);
  SetMark(CM_PAUSE, Paused <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 2 Do SetMark(CM_SENS1 + K, PadSens = K);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ ==================================================================== }
{ Manette : etat, choix                                                 }
{ ==================================================================== }

{ chaine ASCIIZ de TGpInfo (64 octets au plus) }
Function GpZStr(Ofs : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := ''; K := 0;
  While (K < 63) And (GpInf[Ofs + K] <> 0) Do
  Begin
    S := S + Chr(GpInf[Ofs + K]);
    Inc(K);
  End;
  GpZStr := S;
End;

{ nom de la manette choisie, entre parentheses, ou rien }
Function PadName : String;
Var S : String;
Begin
  PadName := '';
  If (FnInfo = 0) Or (GpCall(FnInfo, PadIdx, LongInt(@GpInf), 0) <> 0) Then Exit;
  S := GpZStr(192);
  If Length(S) > 32 Then S := Copy(S, 1, 32);
  If S <> '' Then PadName := ' (' + S + ')';
End;

Function Hex4(V : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 3 DownTo 0 Do S := S + Copy('0123456789ABCDEF', ((V Shr (K * 4)) And 15) + 1, 1);
  Hex4 := S;
End;

{ Manette -> Etat de la manette... }
Procedure PadStatus;
Var R, N, Cn : LongInt;
Begin
  LClr;
  If GpMod = 0 Then
  Begin
    LAdd('GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue au ' +
         'clavier.');
    Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If PadOk = 0 Then
  Begin
    If PadErr = -1000 Then LAdd('GAMEPAD.DLL est charg' + Chr(130) + 'e, mais il lui manque des fonctions ' +
                               '(GpOpen, GpPoll ou GpClose).')
    Else LAdd('GAMEPAD.DLL est charg' + Chr(130) + 'e, mais GpOpen a ' + Chr(130) + 'chou' + Chr(130) +
              ' (code ' + IStr(PadErr) + ') : pas de contr' + Chr(147) + 'leur USB utilisable.');
    Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  N := GpCall(FnCount, 0, 0, 0);
  LAdd('Manette choisie : ' + IStr(PadIdx + 1));
  If PadUse <> 0 Then LAdd(' (utilis' + Chr(130) + 'e par le jeu).' + Chr(10))
  Else LAdd(' (le jeu ne l''utilise pas : menu Manette).' + Chr(10));
  If Cn <> 0 Then LAdd('Connexion : branch' + Chr(130) + 'e et pr' + Chr(136) + 'te (' + IStr(GpSt[8]) +
                       ' rapports re' + Chr(135) + 'us).' + Chr(10))
  Else If PadIdx < N Then LAdd('Connexion : d' + Chr(130) + 'branch' + Chr(130) + 'e.' + Chr(10))
  Else LAdd('Connexion : aucune manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'tect' + Chr(130) + 'e.' + Chr(10));
  If (PadIdx < N) And (FnInfo <> 0) And (GpCall(FnInfo, PadIdx, LongInt(@GpInf), 0) = 0) Then
  Begin
    LAdd('Nom : ' + GpZStr(192) + Chr(10));
    If GpZStr(128) <> '' Then LAdd('Fabricant : ' + GpZStr(128) + Chr(10));
    LAdd('Protocole : ' + GpZStr(320) + Chr(10));
    LAdd('Identifiant USB : ' + Hex4(RdL(LongInt(@GpInf))) + ':' + Hex4(RdL(LongInt(@GpInf) + 4)));
    If RdL(LongInt(@GpInf) + 64) <> 0 Then LAdd(' ; vibreur : oui' + Chr(10)) Else LAdd(' ; vibreur : non' + Chr(10));
    LAdd('Contr' + Chr(147) + 'leur : ' + GpZStr(384) + ', port ' + IStr(RdL(LongInt(@GpInf) + 20)) + Chr(10));
  End;
  LAdd(Chr(10) + 'Manettes connues : ' + IStr(N));
  If FnHosts <> 0 Then LAdd(' ; contr' + Chr(147) + 'leurs USB : ' + IStr(GpCall(FnHosts, 0, 0, 0)));
  LAdd('.');
  Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
End;

{ changement de manette ou arret : on repart sans etat ni vibration }
Procedure PadReset;
Begin
  PadQuiet;
  PadConn := 0; PadPend := 0; PadAsk := 0; PadAskPend := 0; PadPrev := 0;
  PadDir := 0; PadFire := 0; PadVX := 0; PadVY := 0;
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Aux commandes d''un chasseur bimoteur, traversez les 32 ' + Chr(130) + 'tapes du Pacifique : d' + Chr(130) +
       'collage d''un porte-avions, combat contre les escadrilles ennemies, appontage sur un autre porte-avions. ');
  LAdd('Le taux d''avions abattus donne une prime ' + Chr(133) + ' l''appontage (100 points par pour cent, 10 000 de ' +
       'plus ' + Chr(133) + ' 100 %).' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('Looping (X, ou B ou X de la manette : voir Aide, Commandes) : 3 par ' + Chr(130) + 'tape ; pendant la boucle, le chasseur est intouchable mais ne tire pas.' +
       Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('Abattez toute l''escadrille rouge (5 chasseurs) : le dernier l' + Chr(131) + 'che une m' + Chr(130) +
       'daille POW. Rouge : 4 canons. Bleu : 2 ailiers. Blanc : ' + Chr(130) + 'clair qui d' + Chr(130) + 'truit ');
  LAdd('les ennemis de l''' + Chr(130) + 'cran. Jaune : un looping. Vert : un avion. Gris : 1 000 points.' + Chr(13) +
       Chr(10) + Chr(13) + Chr(10));
  LAdd('Toutes les 4 ' + Chr(130) + 'tapes, une forteresse volante garde l''arriv' + Chr(130) +
       'e : abattez-la avant qu''elle reparte.' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('Points : chasseur 50, rouge ou piqueur 100, bombardier 1 000, forteresse 10 000. Avion de plus ' + Chr(133) +
       ' 20 000 et 80 000 points, puis tous les 100 000.');
  Dummy := LMsgBox('R' + Chr(138) + 'gles d''Aviation de 1942', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Fl' + Chr(138) + 'ches : voler (diagonales en tenant deux fl' + Chr(138) + 'ches)' + Chr(13) + Chr(10));
  LAdd('Espace : tirer (si le tir automatique est arr' + Chr(136) + 't' + Chr(130) + ')' + Chr(13) + Chr(10));
  LAdd('X ou L : looping' + Chr(13) + Chr(10));
  LAdd('Entr' + Chr(130) + 'e : commencer une partie' + Chr(13) + Chr(10));
  LAdd('P ou Echap : pause' + Chr(13) + Chr(10));
  LAdd('F2 : nouvelle partie     F1 : r' + Chr(138) + 'gles' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('Le tir automatique (menu Options) tire sans arr' + Chr(136) + 't : on peut alors voler et tirer en ' +
       'm' + Chr(136) + 'me temps.');
  LAdd(Chr(13) + Chr(10) + Chr(13) + Chr(10) + 'Manette de jeu (menu Manette, avec GAMEPAD.DLL) : stick gauche : ' +
       'vol (plus ou moins vite selon l''inclinaison) ; croix : comme les fl' + Chr(138) + 'ches ; A ou ' +
       'g' + Chr(131) + 'chette droite : tirer ; B ou X : looping ; ');
  LAdd('A : commencer ou rejouer ; Menu (Start) : pause ; Affichage (View/Back) : nouvelle partie, confirm' +
       Chr(130) + 'e par A (B : non). Vibrations quand l''avion est abattu, pour les gros avions abattus et, ');
  LAdd('l' + Chr(130) + 'g' + Chr(138) + 'res, pour les chasseurs. Une manette d' + Chr(130) + 'branch' + Chr(130) +
       'e met la partie en pause.');
  Dummy := LMsgBox('Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure StartHuman;
Begin
  Attract := 0; AutoAll := 0; PadAsk := 0; PadOff := 0; PadAskPend := 0;
  NewGame;
  SetMarks;
  Redraw;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW : StartHuman;
    CM_PAUSE :
      If (Attract = 0) And (AutoAll = 0) And ((State = S_FLY) Or (State = S_TAKEOFF) Or (State = S_LANDING)) Then
      Begin
        Paused := 1 - Paused;
        PadAsk := 0; PadOff := 0;
        LastMs := SndNow;
        SetMarks;
        Redraw;
      End;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_LV0, CM_LV1, CM_LV2 :
      Begin
        Level := Id - CM_LV0;
        SetMarks; PanelDirty := 1;
        Redraw;
      End;
    CM_AUTOF :
      Begin
        AutoFire := 1 - AutoFire;
        SetMarks; PanelDirty := 1;
        Redraw;
      End;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
      End;
    CM_DEMO :
      Begin
        AutoAll := 1 - AutoAll;
        Attract := 1 - AutoAll;
        Paused := 0; PadAsk := 0; PadOff := 0; PadAskPend := 0;
        NewGame;
        SetMarks;
        Redraw;
      End;
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        If PadUse <> 0 Then
        Begin
          PadUse := 0;
          PadNote := 'Manette de jeu d' + Chr(130) + 'sactiv' + Chr(130) + 'e.'; PadNoteT := 50;
        End
        Else
        Begin
          PadUse := 1;
          PadNote := 'Manette de jeu activ' + Chr(130) + 'e.'; PadNoteT := 50;
        End;
        SetMarks; PanelDirty := 1;
        Redraw;
      End;
    CM_PADVIB :
      Begin
        If PadVib <> 0 Then PadVib := 0 Else PadVib := 1;
        PadQuiet;
        SetMarks;
      End;
    CM_SENS1, CM_SENS2, CM_SENS3 :
      Begin
        PadSens := Id - CM_SENS1;
        SetMarks;
      End;
    CM_PAD1, CM_PAD2, CM_PAD3, CM_PAD4 :
      If PadIdx <> Id - CM_PAD1 Then
      Begin
        PadReset;
        PadIdx := Id - CM_PAD1;
        PadNote := 'Manette ' + IStr(PadIdx + 1) + ' choisie.'; PadNoteT := 50;
        SetMarks; PanelDirty := 1;
        Redraw;
      End;
    CM_PADINFO : PadStatus;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
    CM_ABOUT :
      Begin
        LClr;
        LAdd('Aviation de 1942 pour OS2-Zero' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
        LAdd('Jeu de tir ' + Chr(133) + ' d' + Chr(130) + 'filement vertical selon les r' + Chr(138) +
             'gles du 1942 de la console NES : 32 ' + Chr(130) + 'tapes, loopings, escadrilles rouges et ');
        LAdd('m' + Chr(130) + 'dailles POW, forteresses volantes, prime d''appontage. Dessins et vagues propres ' +
             Chr(133) + ' OS2-Zero.' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
        LAdd('D''apr' + Chr(138) + 's le prototype 1942.PAS du d' + Chr(130) + 'p' + Chr(147) + 't 7iles.' + Chr(13) +
             Chr(10) + 'Sylvain Maltais - www.gladir.com/os2-0');
        Dummy := LMsgBox('A propos d''Aviation de 1942', MB_OK Or MB_INFORMATION);
      End;
  End;
End;

Procedure Arrow(K : LongInt);
Var J : LongInt;
Begin
  If KeyT[K] > 0 Then KeyT[K] := 6 Else KeyT[K] := 14;
  KeyT[K Xor 1] := 0;
  { la direction perpendiculaire tenue est maintenue (diagonale) }
  For J := 0 To 3 Do
    If (J Shr 1 <> K Shr 1) And (KeyT[J] > 0) And (KeyT[J] < 6) Then KeyT[J] := 6;
  { le tir tenu est maintenu aussi }
  If (FireT > 0) And (FireT < 6) Then FireT := 6;
End;

Procedure KeyEnter;
Begin
  If (Attract <> 0) Or (AutoAll <> 0) Or (State = S_OVER) Or (State = S_WIN) Then StartHuman;
End;

{ ==================================================================== }
{ Manette : lecture a chaque tic de la minuterie (jeu actif)            }
{ ==================================================================== }

{ partie commencee (une nouvelle partie demande alors confirmation) }
Function GameRunning : Boolean;
Begin
  GameRunning := (Attract = 0) And (AutoAll = 0) And (State <> S_OVER) And (State <> S_WIN) And
                 ((Score > 0) Or (Stage <> FirstStage) Or (State <> S_TAKEOFF));
End;

{ etats ou la pause est possible (comme P) }
Function CanPause : Boolean;
Begin
  CanPause := (Attract = 0) And (AutoAll = 0) And ((State = S_FLY) Or (State = S_TAKEOFF) Or (State = S_LANDING));
End;

{ Affichage (View/Back) pendant une partie : pause et question dans le jeu,
  pour y repondre avec la manette (A ou Affichage : oui ; B ou Menu : non) }
Procedure PadAskNew;
Begin
  If Not CanPause Then
  Begin
    { decompte de l'appontage : la question attend l'etape suivante }
    PadAskPend := 1;
    Exit;
  End;
  PadAskPend := 0;
  Paused := 1; PadAsk := 1; PadOff := 0;
  LastMs := SndNow;
  SetMarks;
End;

{ composante analogique d'un axe du stick : 0 dans la zone morte, sinon
  1..Mx selon l'inclinaison }
Function PadAxis(V, Mx : LongInt) : LongInt; Register;
Begin
  PadAxis := 0;
  If V > GP_DZ Then PadAxis := 1 + (V - GP_DZ) * (Mx - 1) Div (32767 - GP_DZ)
  Else If V < -GP_DZ Then PadAxis := -1 - (-V - GP_DZ) * (Mx - 1) Div (32768 - GP_DZ);
End;

Procedure PadPoll;
Var R, B, Nw, Mx, Cn, Hat : LongInt;
Begin
  PadDir := 0; PadFire := 0; PadVX := 0; PadVY := 0;
  If PadNoteT > 0 Then Dec(PadNoteT);
  If (PadOk = 0) Or (PadUse = 0) Then Exit;
  If RumbleT > 0 Then
  Begin
    Dec(RumbleT);
    If RumbleT = 0 Then
    Begin
      Dummy := GpCall(FnRumble, PadIdx, 0, 0);
      RumbleBig := 0;
    End;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  { branchement, debranchement }
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    If Cn <> 0 Then
    Begin
      PadPend := 0; PadPrev := GpSt[1]; PadOff := 0;
      PadNote := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
    End
    Else
    Begin
      RumbleT := 0; RumbleBig := 0; PadAskPend := 0;
      If PadAsk <> 0 Then
      Begin
        PadAsk := 0; PadOff := 1;
      End;
      If (Attract = 0) And (AutoAll = 0) And (State <> S_OVER) And (State <> S_WIN) Then PadPend := 1;
      PadNote := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    End;
    PadNoteT := 75;
    PanelDirty := 1;
  End;
  If PadConn = 0 Then
  Begin
    { debranchee pendant le vol : pause avec un message (decompte de
      l'appontage : des l'etape suivante) }
    If (State = S_OVER) Or (State = S_WIN) Or (Attract <> 0) Or (AutoAll <> 0) Then PadPend := 0;
    If (PadPend <> 0) And (CanPause Or (Paused <> 0)) Then
    Begin
      PadPend := 0;
      Paused := 1; PadAsk := 0; PadOff := 1; PadNoteT := 0;
      LastMs := SndNow;
      SetMarks;
    End;
    Exit;
  End;
  B := GpSt[1];
  Nw := B And Not PadPrev;
  PadPrev := B;
  { question "Nouvelle partie ?" }
  If (PadAsk <> 0) And (Paused = 0) Then PadAsk := 0;
  If PadAsk <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_VIEW)) <> 0 Then StartHuman
    Else If (Nw And (GB_B Or GB_MENU)) <> 0 Then Command(CM_PAUSE);
    Exit;
  End;
  If (State = S_OVER) Or (State = S_WIN) Or (Attract <> 0) Or (AutoAll <> 0) Then PadAskPend := 0;
  If (PadAskPend <> 0) And (Paused = 0) And CanPause Then
  Begin
    PadAskNew;
    Exit;
  End;
  { vol : stick gauche analogique (au plus Mx / 16 de point par pas ; une
    fleche : 48), croix comme les fleches ; tir : A ou gachette droite }
  Case PadSens Of
    0 : Mx := 32;
    2 : Mx := 64;
  Else
    Mx := 48;
  End;
  PadVX := PadAxis(GpSt[2], Mx);
  PadVY := -PadAxis(GpSt[3], Mx);
  Hat := GpSt[10];
  If ((B And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Then PadDir := PadDir Or 1;
  If ((B And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Then PadDir := PadDir Or 2;
  If ((B And GB_UP) <> 0) Or (Hat = 7) Or (Hat = 0) Or (Hat = 1) Then PadDir := PadDir Or 4;
  If ((B And GB_DOWN) <> 0) Or ((Hat >= 3) And (Hat <= 5)) Then PadDir := PadDir Or 8;
  If ((B And GB_A) <> 0) Or (GpSt[7] > 100) Then PadFire := 1;
  { boutons (a l'appui) : B ou X : looping ; A comme Entree (ou reprendre
    la pause) ; Menu comme P (ou commencer) ; Affichage : nouvelle partie }
  If ((Nw And (GB_B Or GB_X)) <> 0) And (Paused = 0) And CanPause Then LoopReq := 1;
  If (Nw And GB_A) <> 0 Then
  Begin
    If (Attract <> 0) Or (AutoAll <> 0) Or (State = S_OVER) Or (State = S_WIN) Then KeyEnter
    Else If Paused <> 0 Then Command(CM_PAUSE);
  End
  Else If (Nw And GB_MENU) <> 0 Then
  Begin
    If (Attract <> 0) Or (AutoAll <> 0) Or (State = S_OVER) Or (State = S_WIN) Then KeyEnter
    Else Command(CM_PAUSE);
  End
  Else If (Nw And GB_VIEW) <> 0 Then
  Begin
    If GameRunning Then PadAskNew Else StartHuman;
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If ((Fl And KC_KEYUP) <> 0) Or ((Fl And (KC_CTRL Or KC_ALT)) <> 0) Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
      VK_PAUSE, VK_ESC : Begin Command(CM_PAUSE); Exit; End;
      VK_LEFT : Begin Arrow(0); Exit; End;
      VK_RIGHT : Begin Arrow(1); Exit; End;
      VK_UP : Begin Arrow(2); Exit; End;
      VK_DOWN : Begin Arrow(3); Exit; End;
      VK_SPACE : Begin FireT := 8; Exit; End;
      VK_NEWLINE, VK_ENTER : Begin KeyEnter; Exit; End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      ' ' : FireT := 8;
      'X', 'L' : LoopReq := 1;
      'P' : Command(CM_PAUSE);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

Function MainProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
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
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST)                                                        }
{ ==================================================================== }

Var
  TOk, TBad : LongInt;

Procedure Bad(S : String);
Begin
  Inc(TBad);
  Log('  erreur : ' + S);
End;

Procedure Verdict(N : LongInt; S : String);
Begin
  If TBad = 0 Then
  Begin
    Inc(TOk);
    Log('TEST' + IStr(N) + ' OK ' + S);
  End
  Else Log('TEST' + IStr(N) + ' ECHEC ' + S + ' (' + IStr(TBad) + ' erreurs)');
  TBad := 0;
End;

Function CountPix(N, V : LongInt) : LongInt; Register;
Var K, C : LongInt;
Begin
  C := 0;
  For K := 0 To SprW[N] * SprH[N] - 1 Do
    If (V < 0) And (SprPix[SprOfs[N] + K] <> 0) Then Inc(C)
    Else If (V >= 0) And (SprPix[SprOfs[N] + K] = V) Then Inc(C);
  CountPix := C;
End;

Procedure RunSteps(N : LongInt); Register;
Var K : LongInt;
Begin
  For K := 1 To N Do GameStep;
End;

Procedure ResetTest;
Begin
  Attract := 0; AutoAll := 0; GodMode := 0; CheapAI := 0; Level := 1; AutoFire := 1;
  FirstStage := 1; Score := 0; Lives := 3; Quad := 0; Esc[0] := 0; Esc[1] := 0; NextLife := 20000;
  KeyT[0] := 0; KeyT[1] := 0; KeyT[2] := 0; KeyT[3] := 0; FireT := 0; LoopReq := 0;
End;

Procedure RunTests;
Var K, N, I, J, C0, C1, X, Y, A, S0, Sc, Steps, St, Land, Red, Boss, Wv, Mx, Kx : LongInt;
Begin
  TOk := 0; TBad := 0;
  Log('1942 /TEST : Aviation de 1942');
  InitPal;
  InitGraphics;
  GameSeed := 12345;
  { TEST1 : dessins }
  If (SprW[SP_PLAYER] <> 25) Or (SprH[SP_PLAYER] <> 21) Then Bad('chasseur');
  If (SprW[SP_SMALL] <> 15) Or (SprH[SP_SMALL] <> 13) Then Bad('petit chasseur');
  If (SprW[SP_MEDIUM] <> 35) Or (SprH[SP_MEDIUM] <> 28) Then Bad('bombardier');
  If (SprW[SP_BIG] <> 67) Or (SprH[SP_BIG] <> 44) Then Bad('forteresse');
  For N := SP_PLAYER To SP_BIG Do
    For Y := 0 To SprH[N] - 1 Do
      For X := 0 To SprW[N] - 1 Do
        If SprPix[SprOfs[N] + Y * SprW[N] + X] <> SprPix[SprOfs[N] + Y * SprW[N] + SprW[N] - 1 - X] Then
        Begin
          Bad('dessin ' + IStr(N) + ' non symetrique ligne ' + IStr(Y));
          Break;
        End;
  C0 := CountPix(SP_SMALL, -1);
  For K := 0 To NRot - 1 Do
  Begin
    C1 := CountPix(SP_ROT + K, -1);
    If (C1 * 100 < C0 * 75) Or (C1 * 100 > C0 * 125) Then Bad('rotation ' + IStr(K) + ' : ' + IStr(C1) + ' points');
  End;
  { a 90 degres (direction 8), le nez (helice) est a droite }
  A := 0; N := 0;
  For K := 0 To 21 * 21 - 1 Do
    If SprPix[SprOfs[SP_ROT + 8] + K] = 4 Then
    Begin
      A := A + K Mod 21; Inc(N);
    End;
  If (N = 0) Or (A Div N < 14) Then Bad('rotation vers l''est');
  Verdict(1, 'dessins (4 avions symetriques, ' + IStr(NRot) + ' rotations de ' + IStr(C0) + ' points)');

  { TEST2 : fond (iles, porte-avions) et vagues des 32 etapes }
  ResetTest;
  Red := 0; Boss := 0; Wv := 0;
  For N := 1 To NStage Do
  Begin
    StartStage(N);
    If NIsl = 0 Then Bad('etape ' + IStr(N) + ' sans ile');
    C0 := 0; C1 := 0;
    For K := 0 To NWv - 1 Do
    Begin
      If WvKind[K] = WK_RED Then Inc(C0);
      If WvKind[K] = WK_BOSS Then Inc(C1);
    End;
    If C0 <> 2 Then Bad('etape ' + IStr(N) + ' : ' + IStr(C0) + ' escadrilles rouges');
    If (C1 = 1) <> (N Mod 4 = 0) Then Bad('etape ' + IStr(N) + ' : forteresse');
    If NWv < 14 Then Bad('etape ' + IStr(N) + ' : ' + IStr(NWv) + ' vagues');
    Red := Red + C0; Boss := Boss + C1; Wv := Wv + NWv;
    { le chasseur part du pont du porte-avions }
    RenderField;
    C0 := Fb[(BH - 1 - PY Div 16) * BW + 128 - 20];
    C0 := C0 And 15;
    If (C0 <> C_DECK) And (C0 <> C_HULL) And (C0 <> C_MARK) Then
      Bad('etape ' + IStr(N) + ' : pas de pont sous le chasseur (' + IStr(C0) + ')');
  End;
  { terre dans les lignes du monde (etape 3 : cote) }
  StartStage(3);
  C0 := 0;
  For Y := 0 To StageLen Do
  Begin
    GenRow(Y);
    For X := 0 To FW - 1 Do
      If (RB[(Y And (RBN - 1)) * FW + X] >= C_SAND) And (RB[(Y And (RBN - 1)) * FW + X] <= C_ROCK) Then Inc(C0);
  End;
  If C0 < 5000 Then Bad('peu de terre : ' + IStr(C0));
  Verdict(2, IStr(Wv) + ' vagues, ' + IStr(Red) + ' escadrilles rouges, ' + IStr(Boss) + ' forteresses, ' + IStr(C0) +
          ' points de terre a l''etape 3');

  { TEST3 : trajectoires : chaque ennemi finit par sortir de l'ecran }
  ResetTest;
  StartStage(5);
  State := S_LANDING;
  N := 0; Mx := 0;
  For J := 0 To 8 Do
  Begin
    For K := 0 To MaxE - 1 Do EOn[K] := 0;
    WvAt[0] := 0; WvKind[0] := J; WvN[0] := 4; WvX[0] := 100; WvMir[0] := 1 - 2 * (J Mod 2);
    LaunchWave(0);
    Steps := 0;
    Repeat
      MoveEnemies;
      Inc(Steps);
      C0 := 0;
      For K := 0 To MaxE - 1 Do Inc(C0, EOn[K]);
    Until (C0 = 0) Or (Steps > 2000);
    If C0 <> 0 Then Bad('vague ' + IStr(J) + ' encore a l''ecran apres 2000 pas');
    If Steps > Mx Then Mx := Steps;
    Inc(N);
  End;
  { le demi-tour finit vers le haut }
  For K := 0 To MaxE - 1 Do EOn[K] := 0;
  I := Spawn(K_FIGHTER, 100, -12, 2048, 40, P_UTURN, 1, 0, -1);
  For K := 1 To 90 Do MoveEnemies;
  If (EOn[I] = 0) Or ((EA[I] > 200) And (EA[I] < 3896)) Then Bad('demi-tour : cap ' + IStr(EA[I]));
  Verdict(3, IStr(N) + ' sortes de vagues sorties de l''ecran (au plus ' + IStr(Mx) + ' pas), demi-tour');

  { TEST4 : collisions, loopings, tirs }
  ResetTest;
  NewGame;
  State := S_FLY; PScale := 256; PInv := 0; ClearObjects;
  AddBullet(PX, PY, 0, 0);
  MoveBullets;
  If (PAlive <> 0) Or (Lives <> 2) Then Bad('balle sur le chasseur');
  For K := 1 To 75 Do MovePlayer;
  If (PAlive = 0) Or (PInv = 0) Or (Loops <> 3) Then Bad('retour du chasseur');
  PInv := 0;
  LoopReq := 1; MovePlayer;
  If (LoopT = 0) Or (Loops <> 2) Then Bad('looping');
  AddBullet(PX, PY, 0, 0); MoveBullets;
  If PAlive = 0 Then Bad('touche pendant le looping');
  For K := 1 To LoopLen Do MovePlayer;
  If LoopT <> 0 Then Bad('fin du looping');
  { deux tirs abattent un petit chasseur }
  ClearObjects; Sc := Score;
  I := Spawn(K_FIGHTER, PX Div 16, PY Div 16 - 120, 0, 0, P_STRAIGHT, 1, 0, -1);
  InFire := 1; FireCD := 0;
  For K := 1 To 20 Do
  Begin
    MovePlayer; MoveEnemies; MoveShots;
  End;
  If (EOn[I] <> 0) Or (Score <> Sc + 50) Then Bad('tir : score ' + IStr(Score - Sc));
  { un ailier perdu sur une balle, sans perdre d'avion }
  Esc[0] := 1; Esc[1] := 1; N := Lives;
  AddBullet(EscX(0), EscY, 0, 0); MoveBullets;
  If (Esc[0] <> 0) Or (Esc[1] = 0) Or (Lives <> N) Or (PAlive = 0) Then Bad('ailier');
  Verdict(4, 'balle, retour, looping intouchable, tir, ailier');

  { TEST5 : escadrille rouge et medailles POW }
  ResetTest;
  NewGame;
  State := S_FLY; ClearObjects;
  WvAt[0] := 0; WvKind[0] := WK_RED; WvN[0] := 5; WvX[0] := 0; WvMir[0] := 1;
  LaunchWave(0);
  For K := 0 To MaxE - 1 Do
    If EOn[K] <> 0 Then
    Begin
      ET[K] := 0; KillEnemy(K);
    End;
  If PowOn = 0 Then Bad('pas de medaille apres l''escadrille');
  PowOn := 0;
  LaunchWave(0);
  N := 0;
  For K := 0 To MaxE - 1 Do
    If EOn[K] <> 0 Then
    Begin
      If N = 0 Then
      Begin
        EX[K] := -100 * 16; ET[K] := 50; MoveEnemies;
      End
      Else KillEnemy(K);
      Inc(N);
    End;
  If PowOn <> 0 Then Bad('medaille malgre un chasseur rouge echappe');
  ApplyPow(W_QUAD); If Quad = 0 Then Bad('quatre canons');
  ApplyPow(W_ESCORT); If (Esc[0] = 0) Or (Esc[1] = 0) Then Bad('ailiers');
  N := Loops; ApplyPow(W_LOOP); If Loops <> N + 1 Then Bad('looping de plus');
  N := Lives; ApplyPow(W_LIFE); If Lives <> N + 1 Then Bad('avion de plus');
  Sc := Score; ApplyPow(W_PTS); If Score <> Sc + 1000 Then Bad('1000 points');
  ClearObjects;
  For K := 0 To 3 Do
  Begin
    I := Spawn(K_FIGHTER, 40 + K * 50, 100, 2048, 30, P_STRAIGHT, 1, 0, -1);
    ET[I] := 5;
  End;
  AddBullet(100 * 16, 100 * 16, 0, 16);
  ApplyPow(W_BOMB);
  C0 := 0;
  For K := 0 To MaxE - 1 Do Inc(C0, EOn[K]);
  For K := 0 To MaxEB - 1 Do Inc(C0, BOn[K]);
  If C0 <> 0 Then Bad('eclair : ' + IStr(C0) + ' restes');
  Verdict(5, 'medaille POW, escadrille incomplete, 6 effets');

  { TEST6 : forteresse de l'etape 4 : le defilement s'arrete, elle est abattue, appontage, prime }
  ResetTest;
  FirstStage := 4; NewGame;
  GodMode := 1; AutoAll := 1; CheapAI := 1;
  RunSteps(80);
  Scroll := WvAt[NWv - 1] - 2;
  For K := 0 To NWv - 2 Do WvAt[K] := -1;
  WvIdx := NWv - 1;
  RunSteps(10);
  If BossOn = 0 Then Bad('pas de forteresse');
  S0 := Scroll; Sc := Score;
  RunSteps(40);
  If (BossOn <> 0) And (Scroll <> S0) Then Bad('le defilement continue pendant la forteresse');
  Steps := 40;
  While (BossOn <> 0) And (Steps < 3000) Do
  Begin
    GameStep; Inc(Steps);
  End;
  If (BossOn <> 0) Or (Score < Sc + 10000) Then Bad('forteresse non abattue');
  Land := 0;
  While (State <> S_TALLY) And (Land < 2000) Do
  Begin
    GameStep; Inc(Land);
  End;
  If State <> S_TALLY Then Bad('pas d''appontage');
  RunSteps(160);
  If Stage <> 5 Then Bad('etape suivante');
  Verdict(6, 'forteresse abattue en ' + IStr(Steps) + ' pas, appontage en ' + IStr(Land) + ' pas, prime ' +
          IStr(TallyBonus));

  { TEST7 : parties pilotees par l'ordinateur (niveau normal) }
  ResetTest;
  AutoAll := 1;
  C1 := 0; Sc := 0; St := 0; Kx := 0;
  For J := 1 To 2 Do
  Begin
    Seed := J * 777; FirstStage := 1; NewGame;
    Steps := 0;
    While (State <> S_OVER) And (Steps < 9000) Do
    Begin
      GameStep; Inc(Steps);
      If Steps Mod 500 = 0 Then
      Begin
        RenderField; RenderPanel;
      End;
    End;
    Sc := Sc + Score; St := St + Stage; Kx := Kx + Kills;
    If Stage >= 2 Then Inc(C1);
  End;
  If C1 = 0 Then Bad('l''ordinateur ne finit jamais l''etape 1');
  Verdict(7, '2 parties : etapes ' + IStr(St) + ', ' + IStr(Kx) + ' avions abattus, ' + IStr(Sc) + ' points');

  { TEST8 : les 32 etapes traversees (chasseur intouchable) }
  ResetTest;
  GodMode := 1; AutoAll := 1; CheapAI := 1;
  FirstStage := 1; NewGame;
  Steps := 0; C0 := 0; C1 := 0;
  While (State <> S_WIN) And (Steps < 32 * 4200) Do
  Begin
    GameStep; Inc(Steps);
    If StageKill > StageSpawn Then C1 := 1;
    If State = S_TALLY Then
      If StT = 1 Then C0 := C0 + TallyPct;
  End;
  If State <> S_WIN Then Bad('arrete a l''etape ' + IStr(Stage));
  If C1 <> 0 Then Bad('plus d''avions abattus que d''avions venus');
  Verdict(8, '32 etapes en ' + IStr(Steps) + ' pas, taux moyen ' + IStr(C0 Div 32) + ' %, score ' + IStr(Score));
  Log('1942 /TEST : ' + IStr(TOk) + '/8 essais reussis');
  Log('1942 /TEST : fin');
End;

{ ==================================================================== }
{ Mesure (/BENCH) : sans fenetre ni son, resultats sur COM1             }
{ ==================================================================== }

{ Trois tours ; dans chaque tour : fabrication des dessins (rotations du
  petit chasseur, nuages) et des sons, fond des etapes 1 a 8 (GenRow),
  une partie pilotee par l'ordinateur avec l'image de chaque pas (comme
  TimerTick : RenderField a chaque pas, RenderPanel tous les 25 pas),
  le panneau seul, puis la simulation seule (deux parties, comme
  l'essai 7). Les empreintes (hachage des tampons, une image sur 32)
  doivent etre les memes d'une version du programme a l'autre ; le
  temps du hachage est retire des mesures. }

Var
  BenchH, BenchHT : LongInt;

Procedure BenchBuf(A, N : LongInt);
Var I, H, T : LongInt; P : PByte;
Begin
  T := KTicks;
  H := BenchH;
  For I := 0 To N - 1 Do
  Begin
    P := Pointer(A + I);
    H := H * 31 + P^;
  End;
  BenchH := H;
  BenchHT := BenchHT + KTicks - T;
End;

Procedure BenchLog(Tour : LongInt; S : String; T : LongInt);
Begin
  Log('1942 /BENCH : tour ' + IStr(Tour) + ' : ' + S + ' ' + IStr(T) + ' ms, empreinte ' + IStr(BenchH));
End;

Procedure RunBench;
Var Tour, K, N, T, Tot, Sc, St, Kx : LongInt;
Begin
  Log('1942 /BENCH : debut');
  LoadFont;
  InitPal;
  For Tour := 1 To 3 Do
  Begin
    Tot := 0; Best := 0;
    { dessins et sons }
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For K := 1 To 5 Do
    Begin
      Seed := 4242;
      InitGraphics;
      MakeSounds;
    End;
    T := KTicks - T;
    BenchBuf(LongInt(@SprPix), NSprPix);
    BenchBuf(LongInt(@CloudM), SizeOf(CloudM));
    BenchBuf(LongInt(@SndBuf), NSndBuf);
    BenchLog(Tour, 'dessins et sons (x5)', T); Tot := Tot + T;
    { fond des etapes 1 a 8 }
    ResetTest;
    GameSeed := 12345;
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For K := 1 To 8 Do
    Begin
      StartStage(K);
      While GenTo < StageLen + FH Do
      Begin
        GenUpTo(GenTo + RBN);
        BenchBuf(LongInt(@RB), SizeOf(RB));
      End;
    End;
    T := KTicks - T - BenchHT;
    BenchLog(Tour, 'fond des etapes 1 a 8', T); Tot := Tot + T;
    { partie pilotee avec l'image de chaque pas }
    ResetTest;
    AutoAll := 1; Seed := 777; FirstStage := 1; NewGame; Frm := 0;
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For N := 1 To 3000 Do
    Begin
      GameStep;
      RenderField;
      If N Mod 25 = 0 Then RenderPanel;
      If N Mod 32 = 0 Then BenchBuf(LongInt(@Fb), SizeOf(Fb));
    End;
    T := KTicks - T - BenchHT;
    BenchH := BenchH * 31 + Score; BenchH := BenchH * 31 + Stage; BenchH := BenchH * 31 + Kills;
    BenchLog(Tour, 'partie de 3000 pas avec image (etape ' + IStr(Stage) + ', ' + IStr(Kills) + ' abattus, ' +
             IStr(Score) + ' points)', T); Tot := Tot + T;
    { panneau seul }
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For N := 1 To 300 Do
    Begin
      Score := N * 1370; StageKill := N Mod 40; StageSpawn := 40; Loops := N Mod 5; Lives := 1 + N Mod 6;
      Quad := N And 1; Esc[0] := (N Shr 1) And 1; Scroll := N * 7;
      RenderPanel;
      If N Mod 32 = 0 Then BenchBuf(LongInt(@Fb), SizeOf(Fb));
    End;
    T := KTicks - T - BenchHT;
    BenchLog(Tour, 'panneau (x300)', T); Tot := Tot + T;
    { simulation seule : deux parties pilotees (comme l'essai 7) }
    ResetTest;
    AutoAll := 1;
    Sc := 0; St := 0; Kx := 0; N := 0;
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For K := 1 To 2 Do
    Begin
      Seed := K * 777; FirstStage := 1; NewGame;
      While (State <> S_OVER) And (N < K * 9000) Do
      Begin
        GameStep; Inc(N);
      End;
      Sc := Sc + Score; St := St + Stage; Kx := Kx + Kills;
    End;
    T := KTicks - T;
    BenchH := (Sc * 31 + St) * 31 + Kx;
    BenchLog(Tour, 'simulation seule ' + IStr(N) + ' pas (etapes ' + IStr(St) + ', ' + IStr(Kx) + ' abattus, ' +
             IStr(Sc) + ' points)', T); Tot := Tot + T;
    Log('1942 /BENCH : tour ' + IStr(Tour) + ' : total ' + IStr(Tot) + ' ms');
  End;
  Log('1942 /BENCH : fin');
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

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Procedure MenuOpen;
Begin
  MStk[MDepth] := MenuLen; MCnt[MDepth] := 0;
  Inc(MDepth);
  MW(0); MW(0); MW(0);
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
  MW(Style_); MW(Attr); MW(Id);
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

Procedure BuildMenu;
Var Dis, K : LongInt;
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause' + Chr(9) + 'P');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_LV0, 'Niveau ~facile (5 avions)');
  MItem(MIS_TEXT, 0, CM_LV1, 'Niveau ~normal');
  MItem(MIS_TEXT, 0, CM_LV2, 'Niveau ~difficile');
  MSep;
  MItem(MIS_TEXT, 0, CM_AUTOF, '~Tir automatique');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + 'm~onstration');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MSep;
  MItem(MIS_TEXT, Dis, CM_SENS1, 'Sensibilit' + Chr(130) + ' ~lente');
  MItem(MIS_TEXT, Dis, CM_SENS2, 'Sensibilit' + Chr(130) + ' ~normale');
  MItem(MIS_TEXT, Dis, CM_SENS3, 'Sensibilit' + Chr(130) + ' ~rapide');
  MSep;
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MSep;
  MItem(MIS_TEXT, 0, CM_PADINFO, Chr(144) + 'tat de la ~manette...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + Chr(138) + 'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos d''Aviation de 1942');
  MenuClose;
  MenuClose;
End;

Var
  Flg, Sw, Sh, FrW, FrH, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '-'; AutoAll := 0; Attract := 1; Banner := ''; Banner2 := ''; BannerT := 0;
  Tick := 0; Client := 0; Frame := 0; Frm := 0;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Modal := 0; Paused := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant;
  MdmFn := 0; FontH := 0; Level := 1; AutoFire := 1; Best := 0; Games := 0; GodMode := 0; CheapAI := 0;
  FirstStage := 1; PanelDirty := 1; FireT := 0; LoopReq := 0;
  For K := 0 To 3 Do KeyT[K] := 0;
  { manette : rien tant que GAMEPAD.DLL n'est pas chargee (pas en /TEST) }
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 0; PadVib := 1; PadSens := 1; PadIdx := 0;
  PadConn := 0; PadPrev := 0; PadPend := 0; PadAsk := 0; PadAskPend := 0; PadOff := 0;
  RumbleT := 0; RumbleBig := 0; PadDir := 0; PadFire := 0; PadVX := 0; PadVY := 0; InVX := 0; InVY := 0;
  PadNote := ''; PadNoteT := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/ETAPE:') Then
    Begin
      Val(Copy(S, 8, 20), FirstStage, E);
      If (FirstStage < 1) Or (FirstStage > NStage) Then FirstStage := 1;
    End;
    If S = '/AUTO' Then
    Begin
      AutoAll := 1; Attract := 0;
    End;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
    If S = '/BENCH' Then TestMode := 2;
  End;
  If TestMode = 2 Then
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
  MdmInit;
  PadLoad;
  If PadOk <> 0 Then
  Begin
    PadUse := 1;
    { manette deja branchee : les messages de la premiere partie la citent }
    FillChar(GpSt, SizeOf(GpSt), 0);
    If (GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0) = 0) And (GpSt[0] = 1) Then
    Begin
      PadConn := 1;
      PadPrev := GpSt[1];
    End;
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitPal;
  InitGraphics;
  Dummy := WinRegisterClass(Hab, Z('AVIA1942'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('AVIA1942'), Z2('Aviation de 1942'), 0, 0, 0,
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
  NewGame;
  SetMarks;
  LastMs := SndNow; AccMs := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 40);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
