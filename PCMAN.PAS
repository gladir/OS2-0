{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PCMAN - Croque-Bonbons, jeu de labyrinthe dans le genre de
                PC-Man (DOS, 1982), pour le Presentation Manager
                d'OS2-Zero (dossier Jeux du bureau).
}

Program PCMAN;

{$R-,S-,I-}

{ Compilation : OS2PC PCMAN.PAS   (produit PCMAN.EXE)

  Croque-Bonbons est un jeu de labyrinthe et de poursuite dans le genre de
  PC-Man (jeu DOS de 1982, lui-meme une variante du celebre jeu d'arcade,
  ou l'on trouvait des bonbons a la place des fruits). C'est une
  realisation originale d'OS2-Zero : labyrinthes, dessins, personnages,
  noms et sons sont propres a ce jeu.

  Le jeu
  ------
  Le heros est un glouton rond, jaune, avec un petit oeil, qui ouvre la
  bouche dans la direction ou il va. Il parcourt le labyrinthe et mange
  les pastilles (10 points). Les quatre grosses pastilles d'energie (50
  points) rendent les poursuivants vulnerables pendant un temps qui
  raccourcit avec les niveaux : ils deviennent bleus, ralentissent, se
  deplacent au hasard et clignotent en blanc quand l'effet va finir. Le
  glouton peut alors les manger : 200, 400, 800 puis 1 600 points pour le
  quatrieme mange avec la meme pastille d'energie. Il ne reste d'un
  poursuivant mange que ses yeux, qui retournent a la maison centrale (par
  le plus court chemin) ; il y reprend forme et ressort.

  Les quatre poursuivants (les Garnements) ont chacun leur facon de
  chasser :
  - Bougon (rouge, sourcils fronces) fonce droit sur le glouton ; il
    accelere quand il reste peu de pastilles (20, puis 10) et ne se
    disperse plus alors ;
  - Malice (rose, une antenne) vise quatre cases devant le glouton, pour
    lui couper la route ;
  - Zigzag (vert, deux antennes) attaque en tenaille : il prend le point
    situe deux cases devant le glouton et double le vecteur qui va de
    Bougon a ce point ;
  - Frousse (cyan, une houppe) chasse le glouton quand il est loin, mais
    s'enfuit vers son coin des qu'il est a moins de huit cases.
  Les poursuivants alternent dispersion (chacun vers son coin du
  labyrinthe) et poursuite selon un horaire qui change avec les niveaux
  (dispersions de plus en plus courtes) ; a chaque changement ils font
  demi-tour. L'horaire s'arrete pendant l'effet d'une pastille
  d'energie. Ils ne font jamais demi-tour d'eux-memes : a chaque case, ils
  prennent la direction qui les rapproche le plus de leur cible (a
  egalite : haut, gauche, bas, droite).
  Bougon commence dehors ; les trois autres sortent de la maison l'un
  apres l'autre (selon le temps et le nombre de pastilles mangees, et
  aussitot si le glouton ne mange plus rien pendant quatre secondes).

  Les tunnels de cote (une ou deux rangees selon le labyrinthe) font
  passer d'un bord a l'autre ; les poursuivants y vont deux fois moins
  vite.

  Les bonbons (a la place des fruits) apparaissent deux fois par niveau,
  sous la maison, apres 70 et 170 pastilles mangees, pour une dizaine de
  secondes. Ils changent avec les niveaux et valent de plus en plus :
  sucette 100 (niveau 1), reglisse 300 (2), caramel 500 (3-4), bonbon a
  la menthe 700 (5-6), guimauve 1 000 (7-8), jujube 2 000 (9-10),
  berlingot 3 000 (11-12), dragee 5 000 (13 et plus). Chacun a son
  dessin : sucette a spirale, roue de reglisse, caramel dans sa
  papillote, pastille de menthe rayee, guimauve, jujube sucre, berlingot
  raye, dragee.

  Trois vies ; une vie en prime a 10 000 points. Toucher un poursuivant
  qui n'est pas bleu coute une vie. Quand toutes les pastilles sont
  mangees, le labyrinthe clignote, puis un bandeau annonce le niveau
  suivant (avec son labyrinthe, son bonbon et un glouton qui court apres
  le bonbon). Les niveaux sont de plus en plus rapides (glouton et
  poursuivants) et l'effet des pastilles d'energie raccourcit.

  Quatre labyrinthes originaux de 27 x 25 cases (symetriques ; chaque
  rangee est ecrite par sa moitie gauche, colonne du milieu comprise) :
  La Confiserie (niveaux 1-2), Le Moulin a sucre (3-5), La Bonbonniere
  (6-8), Le Grand Bocal (9-11), puis ils reviennent tous les trois
  niveaux. Chacun a ses couleurs de murs. Aucun cul-de-sac, pas de bloc
  ouvert de 2 x 2 cases (verifie en /TEST).

  Trophees (GAMERS.DLL) a la fin de la partie selon les niveaux reussis :
  or (7 et plus), argent (4 et plus), bronze (2 et plus) ; en Facile, un
  rang de moins. Une partie qui donne un trophee compte comme gagnee.

  Commandes
  ---------
  Fleches : le glouton garde sa direction ; un virage demande est
  memorise jusqu'a ce qu'il soit possible ; un demi-tour se fait tout de
  suite. P ou Echap : pause. F2 : nouvelle partie. F1 : regles. F3 :
  legende. Entree ou Espace : jouer depuis l'ecran de titre. Souris : un
  clic dans le labyrinthe dirige le glouton vers le point clique (l'axe
  le plus eloigne l'emporte).
  Manette (menu Manette, GAMEPAD.DLL chargee par DosLoadModule) : stick
  gauche ou croix (direction), A (jouer, reprendre), Menu (pause),
  Affichage (nouvelle partie) ; vibration quand le glouton est attrape.
  Options : Facile, Normal, Difficile (vitesse des poursuivants, duree de
  l'effet des pastilles d'energie, sortie de la maison), jeu lent, normal
  ou rapide (duree d'un pas : 40, 30 ou 23 ms), son (coupe ou non),
  demonstration.

  Fonctionnement interne
  ----------------------
  Les positions sont en 1/256 de case : le centre d'une case est a 128.
  Un personnage avance de sa vitesse (en 1/256 de case par pas) et
  s'arrete exactement au centre de chaque case pour decider ; il ne tourne
  qu'au centre d'une case. Le labyrinthe (murs dessines d'apres la
  distance de chaque point aux couloirs : coins arrondis, bord clair,
  interieur sombre) et les pastilles sont dans une image de fond ; a
  chaque pas, le fond est recopie dans l'image de la vue (384 x 352,
  256 couleurs), on y dessine les pastilles d'energie, le bonbon, les
  poursuivants et le glouton, puis l'image est envoyee par GpiDrawBits.
  Le panneau de droite (pointage, record, niveau, vies, bonbons, mode)
  est une seconde image. Les couleurs restent lisibles en 16 couleurs
  (VGA). Le clignotement du labyrinthe change seulement la palette.

  Demonstration (/AUTO) : a chaque case, une recherche en largeur depuis
  le glouton vers la pastille, le bonbon ou le poursuivant bleu le plus
  proche, en evitant les cases que les poursuivants dangereux atteignent
  avant lui (une autre recherche en largeur part des poursuivants) ; sans
  chemin sur, il s'eloigne d'eux. Il garde les pastilles d'energie pour
  le moment ou un poursuivant s'approche.

  GAMERS.DLL (statistiques du joueur) est chargee au demarrage par
  DosLoadModule (le jeu s'en passe si elle manque) : GmGameStart au debut
  d'une partie, GmGameEnd a la fin (gagnee, perdue ou abandonnee), GmAward
  pour le trophee, GmBestScore pour le record affiche.

  Parametres : /SEED:n ; /AUTO (demonstration) ; /NOSOUND ; /TEST (essais
  sans fenetre, resultats sur le port serie COM1 : labyrinthes,
  deplacements, virage memorise, demi-tour, tunnel, pastilles, pastilles
  d'energie et pointage des poursuivants, yeux qui rentrent a la maison,
  cibles des quatre poursuivants, dispersion et poursuite, tunnel lent,
  bonbons, vie en prime, mort, niveau suivant, vitesses, GAMERS.DLL,
  parties jouees par l'ordinateur). }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
  MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
  VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_PAUSE = $0D;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_PAUSE = 102; CM_QUIT = 103; CM_STATS = 104;
  CM_EASY = 201; CM_NORMAL = 202; CM_HARD = 203; CM_SPD0 = 211; CM_SPD1 = 212; CM_SPD2 = 213;
  CM_SOUND = 221; CM_DEMO = 222;
  CM_RULES = 301; CM_KEYS = 302; CM_LEGEND = 303; CM_ABOUT = 304;
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 9000;

  { labyrinthe : 27 x 25 cases de 14 points ; positions en 1/256 de case }
  MW = 27; MH = 25; NCell = MW * MH; TS = 14; TU = 256; NMaze = 4; NCandy = 8;
  { vue (image en memoire), panneau, fenetre }
  VW = 384; VH = 352; OX = 8; OY = 8; MX0 = 3; MY0 = 1;
  PW = 192; PH = 352; PX0 = 400;
  CWant = 600; CHWant = 390;
  { cases }
  CL_WALL = 1; CL_DOOR = 2; CL_HOUSE = 4; CL_TUNNEL = 8;
  { etats de la partie }
  S_TITLE = 0; S_READY = 1; S_PLAY = 2; S_DYING = 3; S_CLEAR = 4; S_INTER = 5; S_OVER = 6;
  { etats d'un poursuivant }
  G_HOUSE = 0; G_LEAVE = 1; G_ACTIVE = 2; G_EYES = 3; G_ENTER = 4;
  SPS = 33;                      { pas par seconde (un pas = 30 ms au jeu normal) }
  SndRate = 11025;

  { couleurs (palette des images en memoire) }
  C_BLACK = 0; C_WALL1 = 1; C_WALL2 = 2; C_WALL3 = 3; C_DOOR = 4; C_DOT = 5; C_POWER = 6;
  C_HERO = 7; C_HERO2 = 8; C_HERO3 = 9; C_EYE = 10; C_G0 = 11; C_G0D = 15; C_FRI = 19; C_FRI2 = 20;
  C_FLASH = 21; C_FLASH2 = 22; C_WHITE = 23; C_PUPIL = 24; C_TEXT = 25; C_DIM = 26; C_YEL = 27; C_RED = 28;
  C_PANEL = 29; C_PANEL2 = 30; C_SHADOW = 31;
  C_CRED = 32; C_CWHITE = 33; C_STICK = 34; C_LIC1 = 35; C_LIC2 = 36; C_LPINK = 37; C_GOLD = 38; C_GOLD2 = 39;
  C_WRAP = 40; C_MINT = 41; C_PINK = 42; C_PINK2 = 43; C_JUJ = 44; C_BBLUE = 45; C_ALM = 46; C_ALM2 = 47;
  C_CYAN = 48; C_GREEN = 49; C_ORANGE = 50; C_ANT = 51; C_FACE = 52; C_FLASHD = 53;

  DirX : Array[0..4] Of LongInt = (0, 1, 0, -1, 0);
  DirY : Array[0..4] Of LongInt = (0, 0, -1, 0, 1);
  DOrd : Array[0..3] Of LongInt = (2, 3, 4, 1);

  { labyrinthes : moitie gauche de chaque rangee (colonnes 0 a 13, la
    colonne 13 est l'axe de symetrie). # mur, . pastille, o pastille
    d'energie, T tunnel, = porte de la maison, H maison, P depart du
    glouton, * place des bonbons, espace : couloir sans pastille }
  MazeHalf : Array[0..NMaze * MH - 1] Of String[14] = (
    { 0 }
    '##############',
    '#.....#.......',
    '#.###.#.#####.',
    '#o###.......#.',
    '#.###.#####.#.',
    '#.....#.......',
    '###.#.#.###.##',
    '###.#...###...',
    '###.#######.##',
    '###...........',
    '#####.###.###=',
    '#####.###.#HHH',
    'TTTTT.....#HHH',
    '#####.###.####',
    '#####.###....*',
    '#.......#.###.',
    '#.#####.#.###.',
    '#o..#........P',
    '###.#.#.#####.',
    '#.....#.....#.',
    '#.###.#####.#.',
    '#.###.........',
    '#.###.#####.##',
    '#.............',
    '##############',
    { 1 }
    '##############',
    '#......#......',
    '#.####.#.####.',
    '#.####.#.####.',
    '#o.......#....',
    '###.####.#.###',
    'TTT.#......#..',
    '###.#.######.#',
    '#...#.######.#',
    '#.###.#.......',
    '#.....#.#.###=',
    '###.###.#.#HHH',
    '###.......#HHH',
    '###.#####.####',
    '#.......#....*',
    '#.#####.#.###.',
    '#o......#.....',
    '###.#.###.##.#',
    'TTT.#.........',
    '###.#.#####.##',
    '#.....#...#..P',
    '#.###.#.#.#.##',
    '#.###.#.#.....',
    '#.......######',
    '##############',
    { 2 }
    '##############',
    '#.....#.......',
    '#.###.#.#####.',
    'TT.#....#.....',
    '##.#.####.####',
    '#o....##.....#',
    '#.#.#.##.###.#',
    '#.#.#.....#...',
    '#...#####.#.##',
    '###.......#...',
    '###.###.#.###=',
    '#...#...#.#HHH',
    '#.#.#.###.#HHH',
    '#.#...#...####',
    '#.###.#.#....*',
    '#.....#.#.##.#',
    '####.##.#.#...',
    '#o...#....#.##',
    '#.#.##.####...',
    '#...##.#....#.',
    '###.##.#.##.#.',
    'TT.....#.....P',
    '##.#.#.#.###.#',
    '##............',
    '##############',
    { 3 }
    '##############',
    '#.......#.....',
    '#.#.###.#.###.',
    '#o#.....#.#...',
    '#.#.#.###.#.#.',
    '#...#.......#.',
    '###.#.#.#.###.',
    '#...#.#.#.....',
    '#.###.#.#.####',
    '#.....#.......',
    '#.###.###.###=',
    '#.#.....#.#HHH',
    'TT..###.#.#HHH',
    '#.#.....#.####',
    '#.###.###....*',
    '#.....#...##.#',
    '###.#.#.#.#...',
    '#o..#...#.#.##',
    '#.#####.#.....',
    '#.##....###.#.',
    '#.##.##.....#.',
    '#....#..#.#..P',
    '#.##.#.##.#.#.',
    '#......##.....',
    '##############'
  );
  MazeName : Array[0..NMaze - 1] Of String[24] = (
    'La Confiserie', 'Le Moulin '#133' sucre', 'La Bonbonni'#138're', 'Le Grand Bocal');
  { themes des murs : bord clair, milieu, interieur }
  ThemeA : Array[0..NMaze - 1] Of LongInt = ($4868FF, $38D868, $D458F4, $FF8838);
  ThemeB : Array[0..NMaze - 1] Of LongInt = ($2C40C0, $1E8C3C, $84309C, $A84C1C);
  ThemeC : Array[0..NMaze - 1] Of LongInt = ($0C1448, $082A10, $280C34, $341406);

  GhostName : Array[0..3] Of String[8] = ('Bougon', 'Malice', 'Zigzag', 'Frousse');
  GhostDesc : Array[0..3] Of String[28] = ('fonce droit sur vous', 'vous coupe la route',
    'attaque en tenaille', 'fuit quand il est pr'#138's');
  GhostCol : Array[0..3] Of LongInt = ($FF3C3C, $FF68D8, $4CE04C, $48DCF0);
  GhostDark : Array[0..3] Of LongInt = ($A41C1C, $A8348C, $208C24, $1C8494);
  GhostColNm : Array[0..3] Of String[6] = ('rouge', 'rose', 'vert', 'cyan');
  CornerX : Array[0..3] Of LongInt = (25, 1, 26, 0);
  CornerY : Array[0..3] Of LongInt = (-3, -3, 26, 26);

  CandyName : Array[0..NCandy - 1] Of String[20] = ('Sucette', 'R'#130'glisse', 'Caramel',
    'Bonbon '#133' la menthe', 'Guimauve', 'Jujube', 'Berlingot', 'Drag'#130'e');
  CandyShort : Array[0..NCandy - 1] Of String[10] = ('Sucette', 'R'#130'glisse', 'Caramel', 'Menthe',
    'Guimauve', 'Jujube', 'Berlingot', 'Drag'#130'e');
  CandyVal : Array[0..NCandy - 1] Of LongInt = (100, 300, 500, 700, 1000, 2000, 3000, 5000);

  { horaires dispersion / poursuite (secondes ; rang pair : dispersion) }
  ModeA : Array[0..6] Of LongInt = (7, 20, 7, 20, 5, 20, 5);
  ModeB : Array[0..6] Of LongInt = (6, 20, 6, 20, 4, 25, 2);
  ModeC : Array[0..6] Of LongInt = (5, 20, 4, 20, 3, 30, 1);

  MouthT : Array[0..5] Of LongInt = (0, 60, 140, 240, 140, 60);

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  { labyrinthe }
  Cell, Dot : Array[0..NCell - 1] Of Byte;
  HomeD : Array[0..NCell - 1] Of LongInt;
  CurMaze, NDots, TotDots, NPower, DoorC, DoorR, StartC, StartR, CandyC, CandyR, HouseY : LongInt;
  { images : fond, vue, panneau }
  Back, Fb : Array[0..VW * VH - 1] Of Byte;
  Pb : Array[0..PW * PH - 1] Of Byte;
  Bmi, BmiP : Array[0..16 + 256 * 4 - 1] Of Byte;
  Pal : Array[0..255] Of LongInt;
  TgtW, TgtH, TgtA, ClipL, ClipR : LongInt;
  { glouton (positions en 1/256 de case) }
  HX, HY, HDir, HWant, HFace, HAnim, HStop, HSlow, Moved : LongInt;
  { poursuivants }
  GX, GY, GDir, GMode, GFright, GRev : Array[0..3] Of LongInt;
  { partie }
  State, StT, Score, Best, Lives, Level, ExtraDone, Diff, Speed, SoundOn, AutoAll, TestMode, Seed : LongInt;
  Paused, Frm, GameMs, Reported, Medal, Invuln : LongInt;
  ModeIdx, ModeT, Chase, FrightT, FrightLen, Combo, FreezeT, PopX, PopY, PopV, PopT, PopG : LongInt;
  CandyT, CandyK, EatenLevel, EatenLife, LifeT, NoEatT, DotSnd, ReadyLen : LongInt;
  GhostsEaten, CandiesEaten, LevelsDone, AiDeaths, AiLast : LongInt;
  Modal, MenuUp, MenuStale, WasActive, LastMs, AccMs, PanelDirty, MsgT : LongInt;
  Msg, LastMsg, PlayerNm : String;
  { sons }
  SndBuf : Array[0..65535] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..15] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen, MDepth : LongInt;
  MStk, MCnt : Array[0..7] Of LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
  { recherches en largeur (demonstration, yeux) }
  BQ : Array[0..NCell] Of LongInt;
  GD, HD, FDir, Par : Array[0..NCell - 1] Of LongInt;
  SimP : Array[0..63] Of LongInt;
  SimOn, SimI, SimLen, SimEn, SimS : LongInt;
  { GAMERS.DLL }
  GmMod, FnGmStart, FnGmEnd, FnGmAward, FnGmBest, FnGmPlayer, GmId : LongInt;
  { GAMEPAD.DLL }
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble : LongInt;
  PadOk, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT : LongInt;
  GpSt : Array[0..15] Of LongInt;
  GpInf : Array[0..511] Of Byte;
  FailBuf : Array[0..127] Of Byte;
  ArgBuf : Array[0..511] Of Byte;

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
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';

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

{ nombre avec espaces entre les milliers : 12 500 }
Function NStr(V : LongInt) : String;
Var S, R : String; N : LongInt; Neg : Boolean;
Begin
  Neg := V < 0;
  If Neg Then V := -V;
  S := IStr(V); R := '';
  N := 0;
  While Length(S) > 0 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) Then R := ' ' + R;
    R := S[Length(S)] + R;
    Delete(S, Length(S), 1);
    Inc(N);
  End;
  If Neg Then R := '-' + R;
  NStr := R;
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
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

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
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

{ division entiere arrondie vers le bas (nombres negatifs compris) }
Function FDiv(A, B : LongInt) : LongInt;
Begin
  If A >= 0 Then FDiv := A Div B Else FDiv := -((-A + B - 1) Div B);
End;

Function Opp(D : LongInt) : LongInt;
Begin
  If D = 0 Then Opp := 0 Else Opp := ((D + 1) Mod 4) + 1;
End;

{ port serie COM1 (/TEST) }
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

Procedure PadQuiet; Forward;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
  LastMs := 0;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
  LastMs := 0;
End;

{ appel d'une fonction d'une DLL par son adresse : quatre parametres
  sont toujours empiles (une fonction qui en prend moins ignore les
  derniers) et ESP est remis en place apres l'appel }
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

{ ==================================================================== }
{ GAMERS.DLL : statistiques du joueur                                   }
{ ==================================================================== }

Const
  GameName = 'Croque-Bonbons';

Procedure GmLoad;
Var B : Array[0..63] Of Byte;
Begin
  GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; FnGmBest := 0; FnGmPlayer := 0; GmId := -1;
  PlayerNm := '';
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMERS'), LongInt(@GmMod)) <> 0 Then
  Begin
    GmMod := 0;
    Exit;
  End;
  FnGmStart := ProcOf(GmMod, 'GmGameStart'); FnGmEnd := ProcOf(GmMod, 'GmGameEnd');
  FnGmAward := ProcOf(GmMod, 'GmAward'); FnGmBest := ProcOf(GmMod, 'GmBestScore');
  FnGmPlayer := ProcOf(GmMod, 'GmPlayer');
  If FnGmPlayer <> 0 Then
  Begin
    B[0] := 0;
    Dummy := DllCall(FnGmPlayer, LongInt(@B), 40, 0, 0);
    PlayerNm := GetZ(LongInt(@B));
  End;
End;

Function GmBest : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If FnGmBest <> 0 Then R := DllCall(FnGmBest, Z(GameName), 0, 0, 0);
  If R < 0 Then R := 0;
  GmBest := R;
End;

{ ==================================================================== }
{ Manette de jeu (GAMEPAD.DLL)                                          }
{ ==================================================================== }

Procedure PadLoad;
Var R : LongInt;
Begin
  PadOk := 0; GpMod := 0;
  FnOpen := 0; FnClose := 0; FnCount := 0; FnPoll := 0; FnInfo := 0; FnRumble := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := ProcOf(GpMod, 'GpOpen'); FnClose := ProcOf(GpMod, 'GpClose'); FnCount := ProcOf(GpMod, 'GpCount');
  FnPoll := ProcOf(GpMod, 'GpPoll'); FnInfo := ProcOf(GpMod, 'GpInfo'); FnRumble := ProcOf(GpMod, 'GpRumble');
  If (FnOpen = 0) Or (FnClose = 0) Or (FnPoll = 0) Then Exit;
  R := DllCall(FnOpen, 0, 0, 0, 0);
  If R < 0 Then Exit;
  PadOk := 1;
End;

Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) Then Dummy := DllCall(FnRumble, PadIdx, 0, 0, 0);
  RumbleT := 0;
End;

Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (AutoAll <> 0) Then Exit;
  Dummy := DllCall(FnRumble, PadIdx, L, R, 0);
  RumbleT := T;
End;

{ ==================================================================== }
{ Sons (MDM.DLL)                                                        }
{ ==================================================================== }

Const
  SN_DOT1 = 0; SN_DOT2 = 1; SN_POWER = 2; SN_GHOST = 3; SN_CANDY = 4; SN_DIE = 5; SN_LIFE = 6; SN_START = 7;
  SN_CLEAR = 8; SN_OVER = 9;

Procedure MdmInit;
Var H : LongInt;
Begin
  MdmFn := 0; H := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  MdmFn := ProcOf(H, 'MDMPLAY');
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

{ ton (onde carree adoucie) de F1 a F2 Hz, ajoute a la suite du son N }
Procedure AddTone(N, F1, F2, Ms, Vol : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  If SndLen[N] = 0 Then
  Begin
    SndOfs[N] := NSndBuf; SndPri[N] := SndPrio;
  End;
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
  SndLen[N] := SndLen[N] + Len;
End;

{ silence de Ms millisecondes a la suite du son N }
Procedure AddRest(N, Ms : LongInt);
Var K, Len : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  If SndLen[N] = 0 Then
  Begin
    SndOfs[N] := NSndBuf; SndPri[N] := SndPrio;
  End;
  For K := 0 To Len - 1 Do SndBuf[NSndBuf + K] := 128;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

Procedure MakeSounds;
Var K : LongInt;
Begin
  NSndBuf := 0;
  For K := 0 To 15 Do SndLen[K] := 0;
  SndPrio := 1; AddTone(SN_DOT1, 480, 620, 32, 45);
  SndPrio := 1; AddTone(SN_DOT2, 620, 480, 32, 45);
  SndPrio := 2; AddTone(SN_POWER, 260, 520, 70, 60); AddTone(SN_POWER, 520, 300, 70, 60);
  SndPrio := 3; AddTone(SN_GHOST, 350, 1500, 160, 60);
  SndPrio := 3; AddTone(SN_CANDY, 988, 988, 55, 55); AddTone(SN_CANDY, 1319, 1319, 55, 55);
  AddTone(SN_CANDY, 1760, 1760, 90, 55);
  SndPrio := 5;
  AddTone(SN_DIE, 880, 620, 160, 70); AddTone(SN_DIE, 700, 460, 160, 70); AddTone(SN_DIE, 520, 300, 180, 70);
  AddTone(SN_DIE, 340, 90, 360, 75);
  SndPrio := 4;
  AddTone(SN_LIFE, 1568, 1568, 70, 55); AddRest(SN_LIFE, 40); AddTone(SN_LIFE, 1568, 1568, 70, 55);
  AddRest(SN_LIFE, 40); AddTone(SN_LIFE, 2093, 2093, 140, 55);
  { petit air de depart (original) }
  SndPrio := 5;
  AddTone(SN_START, 523, 523, 140, 50); AddTone(SN_START, 659, 659, 140, 50); AddTone(SN_START, 587, 587, 140, 50);
  AddTone(SN_START, 784, 784, 200, 55); AddRest(SN_START, 60); AddTone(SN_START, 698, 698, 140, 50);
  AddTone(SN_START, 880, 880, 140, 50); AddTone(SN_START, 1047, 1047, 320, 60);
  SndPrio := 5;
  AddTone(SN_CLEAR, 784, 784, 100, 55); AddTone(SN_CLEAR, 1047, 1047, 100, 55);
  AddTone(SN_CLEAR, 1319, 1319, 100, 55); AddTone(SN_CLEAR, 1568, 1568, 260, 60);
  SndPrio := 5;
  AddTone(SN_OVER, 440, 440, 220, 60); AddTone(SN_OVER, 370, 370, 220, 60); AddTone(SN_OVER, 294, 200, 520, 70);
End;

Function NowMs : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  NowMs := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (AutoAll <> 0) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := NowMs;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ==================================================================== }
{ Palette et dessin dans les images en memoire                          }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt);
Begin
  Pal[I] := C;
End;

Procedure PalToBmi;
Var K, A : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    A := LongInt(@Bmi) + 16 + K * 4;
    WrB(A, Pal[K] And 255); WrB(A + 1, (Pal[K] Shr 8) And 255); WrB(A + 2, (Pal[K] Shr 16) And 255);
    A := LongInt(@BmiP) + 16 + K * 4;
    WrB(A, Pal[K] And 255); WrB(A + 1, (Pal[K] Shr 8) And 255); WrB(A + 2, (Pal[K] Shr 16) And 255);
  End;
End;

{ couleurs des murs du labyrinthe M ; Fl : clignotement de fin de niveau }
Procedure SetTheme(M, Fl : LongInt);
Begin
  If Fl <> 0 Then
  Begin
    SetPal(C_WALL1, $FFFFFF); SetPal(C_WALL2, $B0B0B0); SetPal(C_WALL3, $303030);
  End
  Else
  Begin
    SetPal(C_WALL1, ThemeA[M]); SetPal(C_WALL2, ThemeB[M]); SetPal(C_WALL3, ThemeC[M]);
  End;
  PalToBmi;
End;

Procedure InitPal;
Var K : LongInt;
Begin
  For K := 0 To 255 Do Pal[K] := 0;
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, VW); WrL(LongInt(@Bmi) + 8, VH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
  FillChar(BmiP, SizeOf(BmiP), 0);
  WrL(LongInt(@BmiP), 16); WrL(LongInt(@BmiP) + 4, PW); WrL(LongInt(@BmiP) + 8, PH);
  WrW(LongInt(@BmiP) + 12, 1); WrW(LongInt(@BmiP) + 14, 8);
  SetPal(C_BLACK, $000000); SetPal(C_DOOR, $FFA8D0); SetPal(C_DOT, $FFD0A8); SetPal(C_POWER, $FFE4C8);
  SetPal(C_HERO, $FFE030); SetPal(C_HERO2, $C89C10); SetPal(C_HERO3, $FFF8B0); SetPal(C_EYE, $302008);
  For K := 0 To 3 Do
  Begin
    SetPal(C_G0 + K, GhostCol[K]); SetPal(C_G0D + K, GhostDark[K]);
  End;
  SetPal(C_FRI, $2C3CF0); SetPal(C_FRI2, $1A2490); SetPal(C_FACE, $FFD0A8);
  SetPal(C_FLASH, $F4F4F4); SetPal(C_FLASHD, $B4B4C8); SetPal(C_FLASH2, $FF3030);
  SetPal(C_WHITE, $FFFFFF); SetPal(C_PUPIL, $1828A0); SetPal(C_TEXT, $E8ECFF); SetPal(C_DIM, $98A4C8);
  SetPal(C_YEL, $FFE040); SetPal(C_RED, $FF4040); SetPal(C_PANEL, $101834); SetPal(C_PANEL2, $28345C);
  SetPal(C_SHADOW, $000000);
  SetPal(C_CRED, $E82828); SetPal(C_CWHITE, $FFFFFF); SetPal(C_STICK, $E8DCC0); SetPal(C_LIC1, $6C5C70);
  SetPal(C_LIC2, $201820); SetPal(C_LPINK, $FF70B0); SetPal(C_GOLD, $E0A030); SetPal(C_GOLD2, $9C6418);
  SetPal(C_WRAP, $FFF070); SetPal(C_MINT, $20C060); SetPal(C_PINK, $FFA0C8); SetPal(C_PINK2, $D86C9C);
  SetPal(C_JUJ, $F03048); SetPal(C_BBLUE, $3070FF); SetPal(C_ALM, $A8D8FF); SetPal(C_ALM2, $6C98C8);
  SetPal(C_CYAN, $48DCF0); SetPal(C_GREEN, $4CE04C); SetPal(C_ORANGE, $FF9830); SetPal(C_ANT, $FFF080);
  SetTheme(0, 0);
End;

{ cible du dessin : 0 = vue (Fb), 1 = panneau (Pb), 2 = fond (Back) }
Procedure Target(N : LongInt);
Begin
  Case N Of
    0 : Begin TgtA := LongInt(@Fb); TgtW := VW; TgtH := VH; End;
    1 : Begin TgtA := LongInt(@Pb); TgtW := PW; TgtH := PH; End;
  Else
    TgtA := LongInt(@Back); TgtW := VW; TgtH := VH;
  End;
  ClipL := 0; ClipR := TgtW - 1;
End;

{ les personnages ne debordent pas du labyrinthe (tunnels) }
Procedure ClipMaze;
Begin
  ClipL := MX0; ClipR := MX0 + MW * TS - 1;
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= ClipL) And (X <= ClipR) And (Y >= 0) And (Y < TgtH) Then WrB(TgtA + (TgtH - 1 - Y) * TgtW + X, C);
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < ClipL Then X1 := ClipL;
  If Y1 < 0 Then Y1 := 0;
  If X2 > ClipR Then X2 := ClipR;
  If Y2 > TgtH - 1 Then Y2 := TgtH - 1;
  For Y := Y1 To Y2 Do
  Begin
    B := TgtA + (TgtH - 1 - Y) * TgtW;
    For X := X1 To X2 Do WrB(B + X, C);
  End;
End;

Procedure Frame2(X1, Y1, X2, Y2, C : LongInt);
Begin
  Rect(X1, Y1, X2, Y1, C); Rect(X1, Y2, X2, Y2, C);
  Rect(X1, Y1, X1, Y2, C); Rect(X2, Y1, X2, Y2, C);
End;

Procedure FbText(X, Y : LongInt; S : String; C, Sc : LongInt);
Var I, R, K, B : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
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
  FbText(X + 1, Y + 1, S, C_SHADOW, Sc);
  If Sc > 1 Then FbText(X + 2, Y + 2, S, C_SHADOW, Sc);
  FbText(X, Y, S, C, Sc);
End;

Procedure FbCenter(Cx, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  FbTextSh(Cx - Length(S) * 4 * Sc, Y, S, C, Sc);
End;

{ ==================================================================== }
{ Labyrinthe                                                            }
{ ==================================================================== }

{ colonne ramenee dans le labyrinthe (tunnels) }
Function WrapC(C : LongInt) : LongInt;
Begin
  While C < 0 Do C := C + MW;
  While C >= MW Do C := C - MW;
  WrapC := C;
End;

{ case (C, R) praticable ? Who : 0 glouton, 1 poursuivant dehors }
Function Passable(C, R, Who : LongInt) : Boolean;
Var K : LongInt;
Begin
  Passable := False;
  If (R < 0) Or (R >= MH) Then Exit;
  K := Cell[R * MW + WrapC(C)];
  If (K And (CL_WALL Or CL_DOOR Or CL_HOUSE)) <> 0 Then Exit;
  Passable := True;
End;

Function MazeOf(L : LongInt) : LongInt;
Begin
  If L <= 2 Then MazeOf := 0
  Else MazeOf := ((L - 3) Div 3 + 1) Mod NMaze;
End;

Function CandyOf(L : LongInt) : LongInt;
Begin
  Case L Of
    1 : CandyOf := 0;
    2 : CandyOf := 1;
    3, 4 : CandyOf := 2;
    5, 6 : CandyOf := 3;
    7, 8 : CandyOf := 4;
    9, 10 : CandyOf := 5;
    11, 12 : CandyOf := 6;
  Else
    CandyOf := 7;
  End;
End;

{ distances (en cases) jusqu'a la case au-dessus de la porte : chemin
  des yeux d'un poursuivant mange }
Procedure BuildHome;
Var K, Head, Tail, T, C, R, D, N : LongInt;
Begin
  For K := 0 To NCell - 1 Do HomeD[K] := 9999;
  T := (DoorR - 1) * MW + DoorC;
  HomeD[T] := 0;
  Head := 0; Tail := 0;
  BQ[Tail] := T; Inc(Tail);
  While Head < Tail Do
  Begin
    T := BQ[Head]; Inc(Head);
    C := T Mod MW; R := T Div MW;
    For D := 1 To 4 Do
      If Passable(C + DirX[D], R + DirY[D], 1) Then
      Begin
        N := (R + DirY[D]) * MW + WrapC(C + DirX[D]);
        If HomeD[N] = 9999 Then
        Begin
          HomeD[N] := HomeD[T] + 1;
          BQ[Tail] := N; Inc(Tail);
        End;
      End;
  End;
End;

Procedure LoadMaze(M : LongInt);
Var R, C, K : LongInt; S : String; Ch : Char;
Begin
  CurMaze := M; NDots := 0; NPower := 0;
  DoorC := 13; DoorR := 10; StartC := 13; StartR := 17; CandyC := 13; CandyR := 14;
  For R := 0 To MH - 1 Do
  Begin
    S := MazeHalf[M * MH + R];
    For C := 0 To MW - 1 Do
    Begin
      If C <= 13 Then Ch := S[C + 1] Else Ch := S[MW - C];
      K := R * MW + C;
      Cell[K] := 0; Dot[K] := 0;
      Case Ch Of
        '#' : Cell[K] := CL_WALL;
        '.' : Dot[K] := 1;
        'o' : Dot[K] := 2;
        'T' : Cell[K] := CL_TUNNEL;
        '=' :
          Begin
            Cell[K] := CL_DOOR; DoorC := C; DoorR := R;
          End;
        'H' : Cell[K] := CL_HOUSE;
        'P' :
          Begin
            StartC := C; StartR := R;
          End;
        '*' :
          Begin
            CandyC := C; CandyR := R;
          End;
      End;
      If Dot[K] <> 0 Then Inc(NDots);
      If Dot[K] = 2 Then Inc(NPower);
    End;
  End;
  TotDots := NDots;
  HouseY := (DoorR + 2) * TU;
  BuildHome;
End;

{ ==================================================================== }
{ Vitesses, durees                                                      }
{ ==================================================================== }

{ vitesses en 1/256 de case par pas }
Function HeroSpd : LongInt;
Var S : LongInt;
Begin
  S := 54 + 2 * MinI(Level - 1, 8);
  If FrightT > 0 Then S := S + 4;
  HeroSpd := S;
End;

Function GhostBase : LongInt;
Var S : LongInt;
Begin
  S := 50 + 3 * MinI(Level - 1, 8);
  Case Diff Of
    0 : S := S - 6;
    2 : S := S + 4;
  End;
  GhostBase := S;
End;

{ Bougon accelere quand il reste peu de pastilles }
Function Elroy : LongInt;
Begin
  If NDots <= 10 Then Elroy := 8
  Else If NDots <= 20 Then Elroy := 4
  Else Elroy := 0;
End;

Function GhostSpd(G : LongInt) : LongInt;
Var S, C, R : LongInt;
Begin
  Case GMode[G] Of
    G_EYES : S := 120;
    G_ENTER : S := 64;
    G_LEAVE : S := 32;
    G_HOUSE : S := 0;
  Else
    Begin
      C := WrapC(GX[G] Div TU); R := GY[G] Div TU;
      S := GhostBase;
      If (G = 0) And (GFright[G] = 0) Then S := S + Elroy;
      If (Cell[R * MW + C] And CL_TUNNEL) <> 0 Then S := GhostBase Div 2
      Else If GFright[G] <> 0 Then S := GhostBase * 6 Div 10;
    End;
  End;
  GhostSpd := S;
End;

{ duree de l'effet d'une pastille d'energie (en pas) }
Function FrightSteps : LongInt;
Var S : LongInt;
Begin
  Case Diff Of
    0 : S := MaxI(2, 9 - Level);
    1 : S := MaxI(1, 7 - Level);
  Else
    S := MaxI(0, 6 - Level);
  End;
  FrightSteps := S * SPS;
End;

{ duree (en pas) de la phase I de l'horaire dispersion/poursuite ; 0 : sans fin }
Function ModeLen(I : LongInt) : LongInt;
Var S : LongInt;
Begin
  If I > 6 Then
  Begin
    ModeLen := 0;
    Exit;
  End;
  If Level <= 1 Then S := ModeA[I]
  Else If Level <= 4 Then S := ModeB[I]
  Else S := ModeC[I];
  ModeLen := S * SPS;
End;

{ sortie de la maison : apres un temps (en pas) ou un nombre de pastilles }
Function RelTime(G : LongInt) : LongInt;
Var T : LongInt;
Begin
  Case G Of
    1 : T := 30;
    2 : T := 210;
  Else
    T := 400;
  End;
  If Level >= 5 Then T := T Div 3
  Else If Level >= 2 Then T := T Div 2;
  If Diff = 0 Then T := T * 3 Div 2;
  RelTime := T;
End;

Function RelDots(G : LongInt) : LongInt;
Var T : LongInt;
Begin
  Case G Of
    1 : T := 0;
    2 : T := 30;
  Else
    T := 60;
  End;
  If Level >= 3 Then T := 0
  Else If Level = 2 Then T := T Div 3;
  RelDots := T;
End;

{ ==================================================================== }
{ Personnages                                                           }
{ ==================================================================== }

Function AtCenter(X, Y : LongInt) : Boolean;
Begin
  AtCenter := ((X Mod TU) = 128) And ((Y Mod TU) = 128);
End;

{ distance (1/256 de case) jusqu'au prochain centre de case dans la direction D }
Function DistTo(X, Y, D : LongInt) : LongInt;
Var Ox, Oy, R : LongInt;
Begin
  Ox := (X + MW * TU - 128) Mod TU; Oy := (Y + MH * TU - 128) Mod TU;
  Case D Of
    1 : If Ox = 0 Then R := TU Else R := TU - Ox;
    3 : If Ox = 0 Then R := TU Else R := Ox;
    2 : If Oy = 0 Then R := TU Else R := Oy;
  Else
    If Oy = 0 Then R := TU Else R := TU - Oy;
  End;
  DistTo := R;
End;

Procedure WrapX(Var X : LongInt);
Begin
  If X < 0 Then X := X + MW * TU
  Else If X >= MW * TU Then X := X - MW * TU;
End;

Procedure SetMsg(S : String);
Begin
  Msg := S; MsgT := 150;
End;

Procedure ResetActors;
Var G : LongInt;
Begin
  HX := StartC * TU + 128; HY := StartR * TU + 128;
  HDir := 3; HWant := 3; HFace := 3; HAnim := 0; HStop := 0; HSlow := 0;
  For G := 0 To 3 Do
  Begin
    GFright[G] := 0; GRev[G] := 0;
    GX[G] := DoorC * TU + 128; GY[G] := HouseY; GMode[G] := G_HOUSE; GDir[G] := 2;
  End;
  GY[0] := (DoorR - 1) * TU + 128; GMode[0] := G_ACTIVE; GDir[0] := 3;
  GX[2] := (DoorC - 2) * TU + 128; GDir[2] := 4;
  GX[3] := (DoorC + 2) * TU + 128; GDir[3] := 4;
  FrightT := 0; FrightLen := 0; Combo := 0; ModeIdx := 0; ModeT := ModeLen(0); Chase := 0;
  LifeT := 0; NoEatT := 0; FreezeT := 0; PopT := 0; CandyT := 0; EatenLife := 0; AiLast := -1;
End;

Procedure AddScore(N : LongInt);
Begin
  Score := Score + N;
  PanelDirty := 1;
  If (ExtraDone = 0) And (Score >= 10000) Then
  Begin
    ExtraDone := 1;
    Inc(Lives);
    SetMsg('10 000 points : une vie en prime !');
    PlaySnd(SN_LIFE);
  End;
End;

{ ----- glouton ----- }

{ direction de la case A vers la case voisine B }
Function DirBetween(A, B : LongInt) : LongInt;
Begin
  If B Div MW = A Div MW - 1 Then DirBetween := 2
  Else If B Div MW = A Div MW + 1 Then DirBetween := 4
  Else If B Mod MW = WrapC(A Mod MW + 1) Then DirBetween := 1
  Else DirBetween := 3;
End;

{ simulation (demonstration) : le glouton suit le chemin SimP, puis
  s'eloigne des poursuivants dangereux (sans faire demi-tour) }
Procedure SimSteer(C, R : LongInt);
Var D, G, N, Nc, Nr, Dx, Dy, V, Bv, Bd : LongInt;
Begin
  If (SimI < SimLen) And (SimP[SimI] = R * MW + C) Then
  Begin
    If SimI + 1 < SimLen Then HWant := DirBetween(SimP[SimI], SimP[SimI + 1]);
    Inc(SimI);
    If SimI < SimLen Then Exit;
  End;
  If (SimI < SimLen) Or ((SimI = 0) And (R * MW + C = SimS)) Then Exit;
  Bv := -1; Bd := HDir;
  For D := 1 To 4 Do
    If (D <> Opp(HDir)) And Passable(C + DirX[D], R + DirY[D], 0) Then
    Begin
      Nc := C + DirX[D]; Nr := R + DirY[D];
      V := 1000000;
      For G := 0 To 3 Do
        If (GMode[G] = G_ACTIVE) And ((GFright[G] = 0) Or (FrightT < 20)) Then
        Begin
          Dx := AbsI(Nc - GX[G] Div TU);
          If Dx > MW Div 2 Then Dx := MW - Dx;
          Dy := Nr - GY[G] Div TU;
          N := Dx * Dx + Dy * Dy;
          If N < V Then V := N;
        End;
      If V > Bv Then
      Begin
        Bv := V; Bd := D;
      End;
    End;
  HWant := Bd;
End;

Procedure StepHero;
Var Sp, Dist, M, C, R : LongInt;
Begin
  Sp := HeroSpd;
  If HSlow > 0 Then
  Begin
    Sp := Sp - 6 * HSlow;
    HSlow := 0;
  End;
  { demi-tour : tout de suite }
  If (HWant <> 0) And (HDir <> 0) And (HWant = Opp(HDir)) Then HDir := HWant;
  Moved := 0;
  While Sp > 0 Do
  Begin
    If AtCenter(HX, HY) Then
    Begin
      C := HX Div TU; R := HY Div TU;
      If SimOn <> 0 Then SimSteer(C, R);
      { virage memorise : pris des qu'il est possible }
      If (HWant <> 0) And Passable(C + DirX[HWant], R + DirY[HWant], 0) Then HDir := HWant;
      If (HDir = 0) Or Not Passable(C + DirX[HDir], R + DirY[HDir], 0) Then
      Begin
        HStop := 1;
        Break;
      End;
      Dist := TU;
    End
    Else Dist := DistTo(HX, HY, HDir);
    HStop := 0;
    M := MinI(Sp, Dist);
    HX := HX + DirX[HDir] * M; HY := HY + DirY[HDir] * M;
    WrapX(HX);
    Sp := Sp - M;
    Moved := Moved + M;
  End;
  If HDir <> 0 Then HFace := HDir;
  HAnim := HAnim + Moved;
End;

{ ----- poursuivants ----- }

Procedure GhostTarget(G : LongInt; Var Tx, Ty : LongInt);
Var Hc, Hr, D, Px, Py, Dx, Dy : LongInt;
Begin
  Hc := HX Div TU; Hr := HY Div TU; D := HFace;
  If D = 0 Then D := 3;
  If (Chase = 0) And Not ((G = 0) And (Elroy > 0)) Then
  Begin
    Tx := CornerX[G]; Ty := CornerY[G];
    Exit;
  End;
  Case G Of
    0 :
      Begin
        Tx := Hc; Ty := Hr;
      End;
    1 :
      Begin
        Tx := Hc + 4 * DirX[D]; Ty := Hr + 4 * DirY[D];
      End;
    2 :
      Begin
        Px := Hc + 2 * DirX[D]; Py := Hr + 2 * DirY[D];
        Tx := 2 * Px - GX[0] Div TU; Ty := 2 * Py - GY[0] Div TU;
      End;
  Else
    Begin
      Dx := GX[3] Div TU - Hc; Dy := GY[3] Div TU - Hr;
      If Dx * Dx + Dy * Dy > 64 Then
      Begin
        Tx := Hc; Ty := Hr;
      End
      Else
      Begin
        Tx := CornerX[3]; Ty := CornerY[3];
      End;
    End;
  End;
End;

{ direction choisie au centre de la case (C, R) }
Function Decide(G, C, R : LongInt) : LongInt;
Var K, D, Rev, Best, BestV, V, N, Tx, Ty, Nc, Nr : LongInt; Cand : Array[0..3] Of LongInt;
Begin
  Rev := Opp(GDir[G]);
  Best := 0; BestV := 2000000000; N := 0;
  Tx := 0; Ty := 0;
  If (GMode[G] = G_ACTIVE) And (GFright[G] = 0) Then GhostTarget(G, Tx, Ty);
  For K := 0 To 3 Do
  Begin
    D := DOrd[K];
    Nc := C + DirX[D]; Nr := R + DirY[D];
    If ((D <> Rev) Or (GMode[G] = G_EYES)) And Passable(Nc, Nr, 1) Then
    Begin
      If GMode[G] = G_EYES Then V := HomeD[Nr * MW + WrapC(Nc)] * 4 + Ord(D = Rev)
      Else If GFright[G] <> 0 Then V := 0
      Else V := (Nc - Tx) * (Nc - Tx) + (Nr - Ty) * (Nr - Ty);
      Cand[N] := D; Inc(N);
      If V < BestV Then
      Begin
        BestV := V; Best := D;
      End;
    End;
  End;
  If (GMode[G] = G_ACTIVE) And (GFright[G] <> 0) And (N > 0) Then Best := Cand[Rnd(N)];
  If Best = 0 Then Best := Rev;
  Decide := Best;
End;

Procedure StepGhost(G : LongInt);
Var Sp, Dist, M, C, R, Tx : LongInt;
Begin
  Case GMode[G] Of
    G_HOUSE : Exit;
    G_LEAVE :
      Begin
        Tx := DoorC * TU + 128;
        Sp := GhostSpd(G);
        If GX[G] <> Tx Then
        Begin
          M := MinI(Sp, AbsI(Tx - GX[G]));
          If GX[G] < Tx Then
          Begin
            GX[G] := GX[G] + M; GDir[G] := 1;
          End
          Else
          Begin
            GX[G] := GX[G] - M; GDir[G] := 3;
          End;
        End
        Else
        Begin
          GY[G] := GY[G] - Sp; GDir[G] := 2;
          If GY[G] <= (DoorR - 1) * TU + 128 Then
          Begin
            GY[G] := (DoorR - 1) * TU + 128;
            GMode[G] := G_ACTIVE; GRev[G] := 0;
            If Rnd(2) = 0 Then GDir[G] := 3 Else GDir[G] := 1;
          End;
        End;
        Exit;
      End;
    G_ENTER :
      Begin
        GY[G] := GY[G] + GhostSpd(G); GDir[G] := 4;
        If GY[G] >= HouseY Then
        Begin
          GY[G] := HouseY;
          GFright[G] := 0;
          GMode[G] := G_LEAVE;
        End;
        Exit;
      End;
  End;
  Sp := GhostSpd(G);
  If GRev[G] <> 0 Then
  Begin
    GRev[G] := 0;
    If GMode[G] = G_ACTIVE Then GDir[G] := Opp(GDir[G]);
  End;
  While Sp > 0 Do
  Begin
    If AtCenter(GX[G], GY[G]) Then
    Begin
      C := GX[G] Div TU; R := GY[G] Div TU;
      If (GMode[G] = G_EYES) And (C = DoorC) And (R = DoorR - 1) Then
      Begin
        GMode[G] := G_ENTER;
        Exit;
      End;
      GDir[G] := Decide(G, C, R);
      If Not Passable(C + DirX[GDir[G]], R + DirY[GDir[G]], 1) Then Exit;
      Dist := TU;
    End
    Else Dist := DistTo(GX[G], GY[G], GDir[G]);
    M := MinI(Sp, Dist);
    GX[G] := GX[G] + DirX[GDir[G]] * M; GY[G] := GY[G] + DirY[GDir[G]] * M;
    WrapX(GX[G]);
    Sp := Sp - M;
  End;
End;

{ ==================================================================== }
{ Regles                                                                }
{ ==================================================================== }

Procedure EraseDot(C, R : LongInt);
Var X, Y : LongInt;
Begin
  Target(2);
  X := MX0 + C * TS; Y := MY0 + R * TS;
  Rect(X + 4, Y + 4, X + 9, Y + 9, C_BLACK);
End;

Function DiffName : String;
Begin
  Case Diff Of
    0 : DiffName := 'Facile';
    1 : DiffName := 'Normal';
  Else
    DiffName := 'Difficile';
  End;
End;

Function MedalName(M : LongInt) : String;
Begin
  Case M Of
    1 : MedalName := 'or';
    2 : MedalName := 'argent';
  Else
    MedalName := 'bronze';
  End;
End;

Procedure Report(Res : LongInt);
Begin
  If (Reported <> 0) Or (GmId < 0) Or (AutoAll <> 0) Then Exit;
  Reported := 1;
  Dummy := DllCall(FnGmEnd, GmId, Score, Res, GameMs Div 1000);
End;

{ trophee selon les niveaux reussis }
Function MedalFor(Done : LongInt) : LongInt;
Var M : LongInt;
Begin
  If Done >= 7 Then M := 1
  Else If Done >= 4 Then M := 2
  Else If Done >= 2 Then M := 3
  Else M := 0;
  If (Diff = 0) And (M > 0) Then
  Begin
    Inc(M);
    If M > 3 Then M := 0;
  End;
  MedalFor := M;
End;

Procedure GameOver;
Var R : String;
Begin
  State := S_OVER; StT := 0;
  Medal := MedalFor(LevelsDone);
  If Score > Best Then Best := Score;
  If Medal > 0 Then
    SetMsg('Partie termin' + #130 + 'e : ' + NStr(Score) + ' points, ' + IStr(LevelsDone) + ' niveau(x) r' + #130 +
           'ussi(s), troph' + #130 + 'e ' + MedalName(Medal) + '. F2 : nouvelle partie.')
  Else SetMsg('Partie termin' + #130 + 'e : ' + NStr(Score) + ' points. F2 ou Entr' + #130 + 'e : nouvelle partie.');
  If (GmId >= 0) And (AutoAll = 0) And (Reported = 0) And (Medal > 0) Then
  Begin
    R := IStr(LevelsDone) + ' niveaux r' + #130 + 'ussis, ' + NStr(Score) + ' points (' + DiffName + ')';
    Dummy := DllCall(FnGmAward, GmId, Medal, Z(R), Score);
  End;
  If Medal > 0 Then Report(1) Else Report(0);
  PlaySnd(SN_OVER);
  PanelDirty := 1;
End;

Procedure KillHero;
Begin
  If (State <> S_PLAY) Or (Invuln <> 0) Then Exit;
  State := S_DYING; StT := 0;
  Dec(Lives);
  CandyT := 0;
  If AutoAll <> 0 Then Inc(AiDeaths);
  SetMsg('Attrap' + #130 + ' !');
  PlaySnd(SN_DIE);
  PadRumble(50000, 50000, 25);
  PanelDirty := 1;
End;

Procedure EatGhost(G : LongInt);
Var P : LongInt;
Begin
  P := 200;
  If Combo >= 1 Then P := 400;
  If Combo >= 2 Then P := 800;
  If Combo >= 3 Then P := 1600;
  Inc(Combo);
  AddScore(P);
  GMode[G] := G_EYES; GFright[G] := 0;
  PopX := GX[G]; PopY := GY[G]; PopV := P; PopT := 30; PopG := G;
  FreezeT := 14;
  Inc(GhostsEaten);
  PlaySnd(SN_GHOST);
  PadRumble(15000, 15000, 5);
  SetMsg(GhostName[G] + ' est mang' + #130 + ' : ' + IStr(P) + ' points. Ses yeux rentrent ' + #133 + ' la maison.');
End;

Procedure CheckHit;
Var G, Dx, Dy : LongInt;
Begin
  For G := 0 To 3 Do
    If (State = S_PLAY) And (GMode[G] = G_ACTIVE) Then
    Begin
      Dx := AbsI(HX - GX[G]);
      If Dx > MW * TU Div 2 Then Dx := MW * TU - Dx;
      Dy := AbsI(HY - GY[G]);
      If (Dx < 128) And (Dy < 128) Then
      Begin
        If GFright[G] <> 0 Then EatGhost(G)
        Else KillHero;
      End;
    End;
End;

Procedure Energize;
Var G : LongInt;
Begin
  FrightLen := FrightSteps;
  FrightT := FrightLen;
  Combo := 0;
  For G := 0 To 3 Do
  Begin
    If GMode[G] = G_ACTIVE Then GRev[G] := 1;
    If (FrightLen > 0) And (GMode[G] <> G_EYES) And (GMode[G] <> G_ENTER) Then GFright[G] := 1;
  End;
  If FrightLen > 0 Then SetMsg('Pastille d''' + #130 + 'nergie : les poursuivants sont vuln' + #130 + 'rables !');
  PlaySnd(SN_POWER);
End;

Procedure LevelClear;
Begin
  State := S_CLEAR; StT := 0;
  Inc(LevelsDone);
  CandyT := 0; FrightT := 0;
  SetMsg('Niveau ' + IStr(Level) + ' r' + #130 + 'ussi !');
  PlaySnd(SN_CLEAR);
  PadRumble(20000, 20000, 10);
End;

{ le glouton mange ce qui est sur sa case }
Procedure EatHere;
Var C, R, K : LongInt;
Begin
  C := HX Div TU; R := HY Div TU;
  K := R * MW + C;
  If Dot[K] <> 0 Then
  Begin
    If Dot[K] = 1 Then
    Begin
      AddScore(10); HSlow := 1;
      If DotSnd = 0 Then PlaySnd(SN_DOT1) Else PlaySnd(SN_DOT2);
      DotSnd := 1 - DotSnd;
    End
    Else
    Begin
      AddScore(50); HSlow := 2; Dec(NPower);
      Energize;
    End;
    Dot[K] := 0;
    EraseDot(C, R);
    Dec(NDots); Inc(EatenLevel); Inc(EatenLife);
    NoEatT := 0;
    If (EatenLevel = 70) Or (EatenLevel = 170) Then
    Begin
      CandyK := CandyOf(Level);
      CandyT := 10 * SPS - Rnd(SPS);
      SetMsg('Un bonbon est apparu sous la maison : ' + CandyName[CandyK] + ' (' + IStr(CandyVal[CandyK]) + ' points).');
    End;
    If NDots = 0 Then
    Begin
      LevelClear;
      Exit;
    End;
  End;
  If (CandyT > 0) And (C = CandyC) And (R = CandyR) Then
  Begin
    AddScore(CandyVal[CandyK]);
    PopX := CandyC * TU + 128; PopY := CandyR * TU + 128; PopV := CandyVal[CandyK]; PopT := 45; PopG := -1;
    CandyT := 0;
    Inc(CandiesEaten);
    PlaySnd(SN_CANDY);
    SetMsg(CandyName[CandyK] + ' : ' + IStr(CandyVal[CandyK]) + ' points.');
  End;
End;

{ fin de l'effet des pastilles d'energie ; horaire dispersion/poursuite }
Procedure UpdateModes;
Var G : LongInt;
Begin
  If FrightT > 0 Then
  Begin
    Dec(FrightT);
    If FrightT = 0 Then
      For G := 0 To 3 Do GFright[G] := 0;
    Exit;
  End;
  If ModeT > 0 Then
  Begin
    Dec(ModeT);
    If ModeT = 0 Then
    Begin
      Inc(ModeIdx);
      Chase := ModeIdx And 1;
      ModeT := ModeLen(ModeIdx);
      For G := 0 To 3 Do
        If GMode[G] = G_ACTIVE Then GRev[G] := 1;
    End;
  End;
End;

Procedure ReleaseGhosts;
Var G : LongInt;
Begin
  For G := 1 To 3 Do
    If GMode[G] = G_HOUSE Then
    Begin
      If (LifeT >= RelTime(G)) Or ((EatenLife >= RelDots(G)) And (LifeT >= 20)) Then GMode[G] := G_LEAVE
      Else If NoEatT >= 4 * SPS Then
      Begin
        GMode[G] := G_LEAVE;
        NoEatT := 0;
      End;
      Exit;
    End;
End;

Procedure NextLevel;
Begin
  Inc(Level);
  LoadMaze(MazeOf(Level));
  SetTheme(CurMaze, 0);
  EatenLevel := 0;
  ResetActors;
  State := S_READY; StT := 0; ReadyLen := 50;
  SetMsg('Niveau ' + IStr(Level) + ' : ' + MazeName[CurMaze] + '. Bonbon : ' + CandyName[CandyOf(Level)] + ' (' +
         IStr(CandyVal[CandyOf(Level)]) + ' points).');
  PanelDirty := 1;
End;

Procedure BuildBack; Forward;

Procedure NewGame;
Begin
  If (State = S_PLAY) Or (State = S_READY) Or (State = S_DYING) Or (State = S_CLEAR) Or (State = S_INTER) Then
    If (GameMs > 5000) Or (Score > 0) Then Report(2);
  Score := 0; Lives := 3; Level := 1; ExtraDone := 0; GameMs := 0; Medal := 0; Reported := 0; Paused := 0;
  LevelsDone := 0; GhostsEaten := 0; CandiesEaten := 0; EatenLevel := 0;
  LoadMaze(MazeOf(1));
  If TestMode = 0 Then
  Begin
    SetTheme(CurMaze, 0);
    BuildBack;
  End;
  ResetActors;
  State := S_READY; StT := 0; ReadyLen := 75;
  GmId := -1;
  If (FnGmStart <> 0) And (AutoAll = 0) And (TestMode = 0) Then GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
  If GmMod <> 0 Then Best := MaxI(Best, GmBest);
  If AutoAll <> 0 Then SetMsg('D' + #130 + 'monstration : une touche pour jouer.')
  Else SetMsg('Niveau 1 : ' + MazeName[CurMaze] + '. Fl' + #138 + 'ches : diriger le glouton ; P : pause ; F1 : r' +
              #138 + 'gles.');
  PlaySnd(SN_START);
  PanelDirty := 1;
End;

{ ==================================================================== }
{ Demonstration : pilote automatique                                    }
{ ==================================================================== }

{ poursuivant dangereux (pas bleu, ou bleu qui va redevenir normal) }
Function Danger(G : LongInt) : Boolean;
Begin
  Danger := ((GMode[G] = G_ACTIVE) And ((GFright[G] = 0) Or (FrightT < 45))) Or (GMode[G] = G_LEAVE);
End;

{ case ou un personnage arrive au prochain centre }
Function AheadCell(X, Y, D : LongInt) : LongInt;
Var C, R, Ox, Oy : LongInt;
Begin
  C := X Div TU; R := Y Div TU; Ox := X Mod TU; Oy := Y Mod TU;
  Case D Of
    1 : If Ox > 128 Then C := C + 1;
    3 : If Ox < 128 Then C := C - 1;
    2 : If Oy < 128 Then R := R - 1;
    4 : If Oy > 128 Then R := R + 1;
  End;
  If R < 0 Then R := 0;
  If R >= MH Then R := MH - 1;
  AheadCell := R * MW + WrapC(C);
End;

{ distances (en cases) depuis les poursuivants dangereux ; un
  poursuivant ne revient pas en arriere (sauf pres d'un changement de
  l'horaire dispersion/poursuite) }
Procedure DangerMap;
Var K, G, Head, Tail, T, C, R, D, N, Sk : LongInt;
Begin
  For K := 0 To NCell - 1 Do
  Begin
    GD[K] := 999; FDir[K] := 0;
  End;
  Head := 0; Tail := 0;
  For G := 0 To 3 Do
    If Danger(G) Then
    Begin
      If GMode[G] = G_LEAVE Then
      Begin
        T := (DoorR - 1) * MW + DoorC;
        If GD[T] > 1 Then
        Begin
          GD[T] := 1; BQ[Tail] := T; Inc(Tail);
        End;
      End
      Else
      Begin
        T := (GY[G] Div TU) * MW + WrapC(GX[G] Div TU);
        If GD[T] > 0 Then
        Begin
          GD[T] := 0; BQ[Tail] := T; Inc(Tail);
          Sk := Opp(GDir[G]);
          If (FrightT = 0) And (ModeT > 0) And (ModeT < 25) Then Sk := 0;
          FDir[T] := Sk;
        End
        Else FDir[T] := 0;
        T := AheadCell(GX[G], GY[G], GDir[G]);
        If GD[T] > 0 Then
        Begin
          GD[T] := 0; BQ[Tail] := T; Inc(Tail);
        End;
      End;
    End;
  While Head < Tail Do
  Begin
    T := BQ[Head]; Inc(Head);
    If GD[T] >= 16 Then Continue;
    C := T Mod MW; R := T Div MW;
    For D := 1 To 4 Do
      If (D <> FDir[T]) And Passable(C + DirX[D], R + DirY[D], 1) Then
      Begin
        N := (R + DirY[D]) * MW + WrapC(C + DirX[D]);
        If GD[N] > GD[T] + 1 Then
        Begin
          GD[N] := GD[T] + 1;
          BQ[Tail] := N; Inc(Tail);
        End;
      End;
  End;
End;

{ evaluation d'une direction D depuis la case S : nombre de cases sures
  atteignables (Reach), distance de la cible la plus proche (TDist) et
  chemin jusqu'a elle (SimP) }
Procedure AiEval(S, D, EnOk : LongInt; Var Reach, TDist : LongInt);
Var K, G, Head, Tail, T, C, R, E, N, Nd, N1, TT, L : LongInt;
Begin
  Reach := 0; TDist := 9999; TT := -1; SimLen := 0;
  C := S Mod MW; R := S Div MW;
  If Not Passable(C + DirX[D], R + DirY[D], 0) Then Exit;
  N1 := (R + DirY[D]) * MW + WrapC(C + DirX[D]);
  If GD[N1] <= 3 Then Exit;
  For K := 0 To NCell - 1 Do HD[K] := -1;
  HD[S] := 0; HD[N1] := 1; Par[N1] := S;
  Head := 0; Tail := 0;
  BQ[Tail] := N1; Inc(Tail);
  While Head < Tail Do
  Begin
    T := BQ[Head]; Inc(Head);
    Inc(Reach);
    If TDist = 9999 Then
    Begin
      If (Dot[T] = 1) Or ((Dot[T] = 2) And (EnOk <> 0)) Or ((CandyT > HD[T] * 5 + 10) And (T = CandyR * MW + CandyC)) Then
      Begin
        TDist := HD[T]; TT := T;
      End;
      If (HD[T] <= 10) And (FrightT > HD[T] * 9 + 25) Then
        For G := 0 To 3 Do
          If (GMode[G] = G_ACTIVE) And (GFright[G] <> 0) And ((GY[G] Div TU) * MW + WrapC(GX[G] Div TU) = T) Then
          Begin
            TDist := MaxI(0, HD[T] - 6); TT := T;
          End;
    End;
    If (Reach >= 40) And (TDist < 9999) Then Break;
    C := T Mod MW; R := T Div MW;
    For E := 1 To 4 Do
      If Passable(C + DirX[E], R + DirY[E], 0) Then
      Begin
        N := (R + DirY[E]) * MW + WrapC(C + DirX[E]);
        Nd := HD[T] + 1;
        If (HD[N] < 0) And (GD[N] > Nd + 2) Then
        Begin
          HD[N] := Nd; Par[N] := T;
          BQ[Tail] := N; Inc(Tail);
        End;
      End;
  End;
  { chemin S -> cible (au plus 64 cases) ; sans cible : tout droit }
  If TT < 0 Then TT := N1;
  L := HD[TT];
  If L > 64 Then L := 64;
  SimLen := L;
  T := TT;
  While HD[T] > 64 Do T := Par[T];
  K := HD[T] - 1;
  While (K >= 0) And (T <> S) Do
  Begin
    SimP[K] := T;
    T := Par[T];
    Dec(K);
  End;
End;

{ simulation de 60 pas : le glouton suit le chemin SimP apres avoir pris
  la direction D ; les poursuivants suivent leurs regles. Faux si le
  glouton est attrape. Tout l'etat est remis en place. }
Function SimSafe(D : LongInt) : Boolean;
Var SX_, SY_, SDir, SWant, SFace, SStop, SSlow, SAnim, SMoved, SFr, SMT, SMI, SCh, SLT, SNE, SEL, SSeed, SCombo : LongInt;
    SGX, SGY, SGDir, SGMode, SGFr, SGRev : Array[0..3] Of LongInt;
    K, G, Dx, Dy, Dead, T : LongInt;
Begin
  SX_ := HX; SY_ := HY; SDir := HDir; SWant := HWant; SFace := HFace; SStop := HStop; SSlow := HSlow; SAnim := HAnim;
  SMoved := Moved; SFr := FrightT; SMT := ModeT; SMI := ModeIdx; SCh := Chase; SLT := LifeT; SNE := NoEatT;
  SEL := EatenLife; SSeed := Seed; SCombo := Combo;
  For G := 0 To 3 Do
  Begin
    SGX[G] := GX[G]; SGY[G] := GY[G]; SGDir[G] := GDir[G]; SGMode[G] := GMode[G]; SGFr[G] := GFright[G];
    SGRev[G] := GRev[G];
  End;
  SimOn := 1; SimI := 0; SimEn := 0;
  HWant := D;
  Dead := 0;
  For K := 1 To 60 Do
  Begin
    T := (HY Div TU) * MW + WrapC(HX Div TU);
    If Dot[T] = 1 Then HSlow := 1;
    If (Dot[T] = 2) And (SimEn = 0) Then
    Begin
      SimEn := 1;
      If FrightSteps > 0 Then
      Begin
        FrightT := FrightSteps;
        For G := 0 To 3 Do
        Begin
          If GMode[G] = G_ACTIVE Then GRev[G] := 1;
          If (GMode[G] <> G_EYES) And (GMode[G] <> G_ENTER) Then GFright[G] := 1;
        End;
      End;
    End;
    StepHero;
    For G := 0 To 3 Do
      If GMode[G] = G_ACTIVE Then
      Begin
        Dx := AbsI(HX - GX[G]);
        If Dx > MW * TU Div 2 Then Dx := MW * TU - Dx;
        Dy := AbsI(HY - GY[G]);
        If (Dx < 160) And (Dy < 160) Then
        Begin
          If (GFright[G] <> 0) And (FrightT > 8) Then GMode[G] := G_EYES Else Dead := 1;
        End;
      End;
    If Dead <> 0 Then Break;
    UpdateModes;
    ReleaseGhosts;
    For G := 0 To 3 Do StepGhost(G);
    For G := 0 To 3 Do
      If GMode[G] = G_ACTIVE Then
      Begin
        Dx := AbsI(HX - GX[G]);
        If Dx > MW * TU Div 2 Then Dx := MW * TU - Dx;
        Dy := AbsI(HY - GY[G]);
        If (Dx < 160) And (Dy < 160) And Not ((GFright[G] <> 0) And (FrightT > 8)) Then Dead := 1;
      End;
    If Dead <> 0 Then Break;
  End;
  SimOn := 0;
  HX := SX_; HY := SY_; HDir := SDir; HWant := SWant; HFace := SFace; HStop := SStop; HSlow := SSlow; HAnim := SAnim;
  Moved := SMoved; FrightT := SFr; ModeT := SMT; ModeIdx := SMI; Chase := SCh; LifeT := SLT; NoEatT := SNE;
  EatenLife := SEL; Seed := SSeed; Combo := SCombo;
  For G := 0 To 3 Do
  Begin
    GX[G] := SGX[G]; GY[G] := SGY[G]; GDir[G] := SGDir[G]; GMode[G] := SGMode[G]; GFright[G] := SGFr[G];
    GRev[G] := SGRev[G];
  End;
  SimSafe := Dead = 0;
End;

Procedure AiPilot;
Var H, S, D, Back_, EnOk, Rch, Td, BestD, C, R, N, Bv, K, J, Tmp : LongInt;
    Vd, Od : Array[0..3] Of LongInt;
Begin
  DangerMap;
  H := (HY Div TU) * MW + WrapC(HX Div TU);
  Back_ := 0;
  If AtCenter(HX, HY) Or (HStop <> 0) Then S := H
  Else
  Begin
    S := AheadCell(HX, HY, HDir);
    Back_ := Opp(HDir);
  End;
  { une decision par case (celle dont le glouton va atteindre le centre),
    revue si un poursuivant s'approche }
  If (S = AiLast) And (HStop = 0) And (GD[S] > 3) Then Exit;
  AiLast := S; SimS := S;
  EnOk := Ord((GD[S] <= 7) Or (NDots <= NPower));
  For D := 1 To 4 Do
  Begin
    AiEval(S, D, EnOk, Rch, Td);
    If Rch = 0 Then Vd[D - 1] := 999999
    Else If Rch >= 30 Then Vd[D - 1] := Td * 4
    Else Vd[D - 1] := 100000 - Rch * 4;
    If (D = Back_) And (Back_ <> 0) Then Vd[D - 1] := Vd[D - 1] + 12;
    If D = HDir Then Vd[D - 1] := Vd[D - 1] - 1;
    Od[D - 1] := D;
  End;
  For K := 0 To 2 Do
    For J := K + 1 To 3 Do
      If Vd[J] < Vd[K] Then
      Begin
        Tmp := Vd[J]; Vd[J] := Vd[K]; Vd[K] := Tmp;
        Tmp := Od[J]; Od[J] := Od[K]; Od[K] := Tmp;
      End;
  { la meilleure direction dont la simulation ne finit pas mal }
  For K := 0 To 3 Do
    If Vd[K] < 999999 Then
    Begin
      AiEval(S, Od[K], EnOk, Rch, Td);
      If SimSafe(Od[K]) Then
      Begin
        HWant := Od[K];
        Exit;
      End;
    End;
  { rien de sur : tout droit dans une direction qui tient, sinon
    s'eloigner le plus possible }
  C := S Mod MW; R := S Div MW; Bv := -1; BestD := HWant;
  For D := 1 To 4 Do
    If Passable(C + DirX[D], R + DirY[D], 0) Then
    Begin
      N := (R + DirY[D]) * MW + WrapC(C + DirX[D]);
      SimLen := 0;
      If SimSafe(D) Then
      Begin
        HWant := D;
        AiLast := -1;
        Exit;
      End;
      If GD[N] > Bv Then
      Begin
        Bv := GD[N]; BestD := D;
      End;
    End;
  AiLast := -1;
  HWant := BestD;
End;

{ ==================================================================== }
{ Deroulement                                                           }
{ ==================================================================== }

Procedure GameStep;
Var G : LongInt;
Begin
  Inc(StT);
  Inc(Frm);
  If MsgT > 0 Then Dec(MsgT);
  Case State Of
    S_READY :
      If StT >= ReadyLen Then
      Begin
        State := S_PLAY; StT := 0;
      End;
    S_PLAY :
      Begin
        If FreezeT > 0 Then
        Begin
          Dec(FreezeT);
          Exit;
        End;
        If PopT > 0 Then Dec(PopT);
        GameMs := GameMs + 30;
        Inc(LifeT); Inc(NoEatT);
        If AutoAll <> 0 Then AiPilot;
        StepHero;
        EatHere;
        If State <> S_PLAY Then Exit;
        CheckHit;
        If (State <> S_PLAY) Or (FreezeT > 0) Then Exit;
        UpdateModes;
        ReleaseGhosts;
        For G := 0 To 3 Do StepGhost(G);
        CheckHit;
        If CandyT > 0 Then Dec(CandyT);
      End;
    S_DYING :
      If StT >= 100 Then
      Begin
        If Lives <= 0 Then GameOver
        Else
        Begin
          ResetActors;
          State := S_READY; StT := 0; ReadyLen := 50;
        End;
      End;
    S_CLEAR :
      Begin
        If TestMode = 0 Then SetTheme(CurMaze, Ord((StT Div 8) And 1 = 1));
        If StT >= 66 Then
        Begin
          If TestMode = 0 Then SetTheme(CurMaze, 0);
          State := S_INTER; StT := 0;
        End;
      End;
    S_INTER :
      If StT >= 110 Then
      Begin
        NextLevel;
        If TestMode = 0 Then BuildBack;
      End;
    S_OVER :
      If (AutoAll <> 0) And (StT > 150) Then NewGame;
  End;
  PanelDirty := 1;
End;

{ ==================================================================== }
{ Dessins                                                               }
{ ==================================================================== }

{ case ouverte (pour le dessin des murs) ; hors du labyrinthe : mur }
Function OpenT(C, R : LongInt) : Boolean;
Begin
  If (C < 0) Or (C >= MW) Or (R < 0) Or (R >= MH) Then OpenT := False
  Else OpenT := (Cell[R * MW + C] And CL_WALL) = 0;
End;

{ murs : couleur d'apres la distance (demi-points, au carre) au couloir le plus proche }
Procedure DrawWall(C, R : LongInt);
Var Px, Py, D2, M, A, B, Col, X0, Y0 : LongInt;
Begin
  X0 := MX0 + C * TS; Y0 := MY0 + R * TS;
  For Py := 0 To TS - 1 Do
    For Px := 0 To TS - 1 Do
    Begin
      M := 99999;
      A := 2 * Px + 1; B := 2 * Py + 1;
      If OpenT(C - 1, R) Then M := MinI(M, A * A);
      If OpenT(C + 1, R) Then M := MinI(M, (2 * TS - A) * (2 * TS - A));
      If OpenT(C, R - 1) Then M := MinI(M, B * B);
      If OpenT(C, R + 1) Then M := MinI(M, (2 * TS - B) * (2 * TS - B));
      If OpenT(C - 1, R - 1) Then M := MinI(M, A * A + B * B);
      If OpenT(C + 1, R - 1) Then M := MinI(M, (2 * TS - A) * (2 * TS - A) + B * B);
      If OpenT(C - 1, R + 1) Then M := MinI(M, A * A + (2 * TS - B) * (2 * TS - B));
      If OpenT(C + 1, R + 1) Then M := MinI(M, (2 * TS - A) * (2 * TS - A) + (2 * TS - B) * (2 * TS - B));
      D2 := M;
      If D2 < 5 Then Col := C_BLACK
      Else If D2 < 30 Then Col := C_WALL1
      Else If D2 < 64 Then Col := C_WALL2
      Else Col := C_WALL3;
      Pix(X0 + Px, Y0 + Py, Col);
    End;
End;

Procedure BuildBack;
Var C, R, K, X, Y : LongInt;
Begin
  Target(2);
  Rect(0, 0, VW - 1, VH - 1, C_BLACK);
  For R := 0 To MH - 1 Do
    For C := 0 To MW - 1 Do
    Begin
      K := R * MW + C;
      X := MX0 + C * TS; Y := MY0 + R * TS;
      If (Cell[K] And CL_WALL) <> 0 Then DrawWall(C, R)
      Else If (Cell[K] And CL_DOOR) <> 0 Then Rect(X, Y + 5, X + TS - 1, Y + 8, C_DOOR)
      Else If Dot[K] = 1 Then
      Begin
        Rect(X + 5, Y + 6, X + 8, Y + 7, C_DOT);
        Rect(X + 6, Y + 5, X + 7, Y + 8, C_DOT);
      End;
    End;
End;

{ le glouton : centre en demi-points (Cx2, Cy2), rayon Rh (demi-points),
  ouverture de la bouche T (tangente du demi-angle x 256) }
Procedure DrawHero(Cx2, Cy2, Dir, T, Rh : LongInt; Eye : Boolean);
Var X, Y, Cx, Cy, Vx, Vy, D2, Ux, Uy, Dt, Cr, Col, Rr, Ri, Px, Py, Ex, Ey : LongInt;
Begin
  If Dir = 0 Then Dir := 3;
  Ux := DirX[Dir]; Uy := DirY[Dir];
  Cx := FDiv(Cx2, 2); Cy := FDiv(Cy2, 2);
  Rr := Rh * Rh; Ri := (Rh - 3) * (Rh - 3);
  For Y := Cy - 8 To Cy + 8 Do
    For X := Cx - 8 To Cx + 8 Do
    Begin
      Vx := 2 * X + 1 - Cx2; Vy := 2 * Y + 1 - Cy2;
      D2 := Vx * Vx + Vy * Vy;
      If D2 <= Rr Then
      Begin
        Dt := Vx * Ux + Vy * Uy; Cr := AbsI(Vx * Uy - Vy * Ux);
        If Not ((T > 0) And (Dt > 0) And (Cr * 256 <= Dt * T)) Then
        Begin
          If D2 > Ri Then Col := C_HERO2
          Else If (Vx < -2) And (Vy < -2) And ((Vx + 6) * (Vx + 6) + (Vy + 6) * (Vy + 6) < 20) Then Col := C_HERO3
          Else Col := C_HERO;
          Pix(X, Y, Col);
        End;
      End;
    End;
  If Eye And (Rh >= 9) Then
  Begin
    If Ux <> 0 Then
    Begin
      Px := 0; Py := -1;
    End
    Else
    Begin
      Px := -1; Py := 0;
    End;
    Ex := FDiv(Cx2 + Ux * 3 + Px * 7, 2); Ey := FDiv(Cy2 + Uy * 3 + Py * 7, 2);
    Rect(Ex - 1, Ey - 1, Ex, Ey, C_EYE);
  End;
End;

{ un Garnement : Kind 0..3 (couleur), 4 bleu, 5 blanc (clignote), 6 yeux seuls }
Procedure DrawCreature(Kind, Cx2, Cy2, Dir, Anim : LongInt);
Var X, Y, Cx, Cy, Vx, Vy, D2, Body, Shade, F, Ox, Oy, Mc : LongInt;
Begin
  Cx := FDiv(Cx2, 2); Cy := FDiv(Cy2, 2);
  If Kind <> 6 Then
  Begin
    Case Kind Of
      4 :
        Begin
          Body := C_FRI; Shade := C_FRI2;
        End;
      5 :
        Begin
          Body := C_FLASH; Shade := C_FLASHD;
        End;
    Else
      Begin
        Body := C_G0 + Kind; Shade := C_G0D + Kind;
      End;
    End;
    { corps rond }
    For Y := Cy - 8 To Cy + 6 Do
      For X := Cx - 7 To Cx + 6 Do
      Begin
        Vx := 2 * X + 1 - Cx2; Vy := 2 * Y + 1 - (Cy2 - 2);
        D2 := Vx * Vx + Vy * Vy;
        If D2 <= 160 Then
        Begin
          If (D2 > 90) And (Vx + Vy > 4) Then Pix(X, Y, Shade) Else Pix(X, Y, Body);
        End;
      End;
    { pieds qui marchent }
    F := (Anim Div 5) And 1;
    Rect(Cx - 5, Cy + 5 + F, Cx - 2, Cy + 6 + F, Shade);
    Rect(Cx + 1, Cy + 6 - F, Cx + 4, Cy + 7 - F, Shade);
    { signe distinctif }
    Case Kind Of
      0 :
        Begin
          Pix(Cx - 5, Cy - 7, C_PUPIL); Pix(Cx - 4, Cy - 7, C_PUPIL); Pix(Cx - 3, Cy - 6, C_PUPIL);
          Pix(Cx + 4, Cy - 7, C_PUPIL); Pix(Cx + 3, Cy - 7, C_PUPIL); Pix(Cx + 2, Cy - 6, C_PUPIL);
        End;
      1 :
        Begin
          Pix(Cx, Cy - 9, Shade); Pix(Cx + 1, Cy - 10, Shade);
          Rect(Cx + 1, Cy - 12, Cx + 2, Cy - 11, C_ANT);
        End;
      2 :
        Begin
          Pix(Cx - 3, Cy - 9, Shade); Pix(Cx - 4, Cy - 10, Shade); Pix(Cx - 3, Cy - 11, C_ANT);
          Pix(Cx + 2, Cy - 9, Shade); Pix(Cx + 3, Cy - 10, Shade); Pix(Cx + 2, Cy - 11, C_ANT);
        End;
      3 :
        Begin
          Rect(Cx - 2, Cy - 10, Cx - 2, Cy - 9, Shade); Rect(Cx, Cy - 11, Cx, Cy - 9, Shade);
          Rect(Cx + 2, Cy - 10, Cx + 2, Cy - 9, Shade);
        End;
    End;
    { bouche }
    If (Kind = 4) Or (Kind = 5) Then
    Begin
      If Kind = 4 Then Mc := C_FACE Else Mc := C_FLASH2;
      For X := Cx - 4 To Cx + 3 Do Pix(X, Cy + 2 + (X And 1), Mc);
      Rect(Cx - 3, Cy - 4, Cx - 2, Cy - 3, Mc);
      Rect(Cx + 1, Cy - 4, Cx + 2, Cy - 3, Mc);
      Exit;
    End;
    If Kind = 0 Then
    Begin
      Pix(Cx - 2, Cy + 3, C_PUPIL); Rect(Cx - 1, Cy + 2, Cx, Cy + 2, C_PUPIL); Pix(Cx + 1, Cy + 3, C_PUPIL);
    End
    Else Rect(Cx - 1, Cy + 2, Cx, Cy + 2, C_PUPIL);
  End;
  { yeux : le regard suit la direction }
  Rect(Cx - 4, Cy - 5, Cx - 2, Cy - 2, C_WHITE);
  Rect(Cx + 1, Cy - 5, Cx + 3, Cy - 2, C_WHITE);
  Case Dir Of
    1 : Begin Ox := 1; Oy := 1; End;
    3 : Begin Ox := 0; Oy := 1; End;
    2 : Begin Ox := 0; Oy := 0; End;
  Else
    Begin Ox := 1; Oy := 2; End;
  End;
  Rect(Cx - 4 + Ox, Cy - 5 + Oy, Cx - 3 + Ox, Cy - 4 + Oy, C_PUPIL);
  Rect(Cx + 1 + Ox, Cy - 5 + Oy, Cx + 2 + Ox, Cy - 4 + Oy, C_PUPIL);
End;

{ bonbon K, centre (Cx, Cy), echelle S (dessin de 15 x 15 a l'echelle 1) }
Procedure CP(Cx, Cy, S, X, Y, C : LongInt);
Begin
  Rect(Cx + X * S, Cy + Y * S, Cx + X * S + S - 1, Cy + Y * S + S - 1, C);
End;

Procedure DrawCandy(K, Cx, Cy, S : LongInt);
Var X, Y, D2, A, H, C : LongInt;
Begin
  Case K Of
    0 :
      Begin
        { sucette : spirale rouge et blanche sur un baton }
        For Y := 1 To 7 Do CP(Cx, Cy, S, 0, Y, C_STICK);
        For Y := -8 To 2 Do
          For X := -6 To 6 Do
          Begin
            D2 := X * X + (Y + 3) * (Y + 3);
            If D2 <= 26 Then
            Begin
              If X >= 0 Then A := 0 Else A := 2;
              If (Y + 3) * X > 0 Then A := A + 1;
              If ((ISqrt(D2 * 4) Div 3 + A) And 1) = 0 Then C := C_CRED Else C := C_CWHITE;
              CP(Cx, Cy, S, X, Y, C);
            End;
          End;
        CP(Cx, Cy, S, -2, -5, C_CWHITE);
      End;
    1 :
      Begin
        { roue de reglisse au coeur rose }
        For Y := -6 To 6 Do
          For X := -6 To 6 Do
          Begin
            D2 := X * X + Y * Y;
            If D2 <= 38 Then
            Begin
              If D2 <= 2 Then C := C_LPINK
              Else If D2 > 30 Then C := C_LIC1
              Else If ((D2 Div 6) And 1) = 0 Then C := C_LIC2
              Else C := C_LIC1;
              CP(Cx, Cy, S, X, Y, C);
            End;
          End;
        CP(Cx, Cy, S, -3, -4, C_DIM);
      End;
    2 :
      Begin
        { caramel dans sa papillote }
        For Y := -3 To 3 Do
          For X := -3 To 3 Do
          Begin
            If (AbsI(X) = 3) Or (AbsI(Y) = 3) Then C := C_GOLD2 Else C := C_GOLD;
            If Not ((AbsI(X) = 3) And (AbsI(Y) = 3)) Then CP(Cx, Cy, S, X, Y, C);
          End;
        CP(Cx, Cy, S, -1, -1, C_WRAP);
        For X := 4 To 7 Do
          For Y := -(X - 3) To X - 3 Do
          Begin
            If (Y And 1) = 0 Then C := C_WRAP Else C := C_GOLD;
            CP(Cx, Cy, S, X, Y, C);
            CP(Cx, Cy, S, -X, Y, C);
          End;
      End;
    3 :
      Begin
        { pastille de menthe rayee }
        For Y := -6 To 6 Do
          For X := -6 To 6 Do
          Begin
            D2 := X * X + Y * Y;
            If D2 <= 32 Then
            Begin
              If (D2 <= 2) Or (X = 0) Or (Y = 0) Or (AbsI(X) = AbsI(Y)) Then C := C_MINT Else C := C_CWHITE;
              If D2 > 26 Then C := C_DIM;
              CP(Cx, Cy, S, X, Y, C);
            End;
          End;
      End;
    4 :
      Begin
        { guimauve : cylindre rose, dessus clair }
        For Y := -2 To 5 Do
          For X := -5 To 5 Do
            If Not ((Y = 5) And (AbsI(X) = 5)) Then
            Begin
              If X >= 3 Then C := C_PINK2 Else C := C_PINK;
              CP(Cx, Cy, S, X, Y, C);
            End;
        For Y := -5 To 0 Do
          For X := -5 To 5 Do
            If 6 * X * X + 30 * (Y + 2) * (Y + 2) <= 190 Then
            Begin
              If (Y + 2) * (Y + 2) * 30 + 6 * X * X <= 100 Then C := C_CWHITE Else C := C_PINK;
              CP(Cx, Cy, S, X, Y, C);
            End;
      End;
    5 :
      Begin
        { jujube : boule de gomme sucree }
        For Y := -6 To 5 Do
          For X := -6 To 6 Do
          Begin
            If Y <= 0 Then H := X * X + Y * Y * 36 Div 25 Else H := X * X;
            If (H <= 36) And Not ((Y = 5) And (AbsI(X) = 6)) Then
            Begin
              If ((X * 7 + Y * 13 + 100) Mod 5) = 0 Then C := C_CWHITE
              Else If X >= 4 Then C := C_CRED
              Else C := C_JUJ;
              CP(Cx, Cy, S, X, Y, C);
            End;
          End;
      End;
    6 :
      Begin
        { berlingot : pyramide rayee }
        For Y := -6 To 5 Do
        Begin
          H := (Y + 6) * 6 Div 11;
          For X := -H To H Do
          Begin
            If ((X + Y + 20) Mod 4) < 2 Then C := C_BBLUE Else C := C_CWHITE;
            CP(Cx, Cy, S, X, Y, C);
          End;
        End;
      End;
  Else
    Begin
      { dragee : amande bleu pale }
      For Y := -4 To 4 Do
        For X := -7 To 7 Do
          If 3 * X * X + 9 * Y * Y <= 130 Then
          Begin
            If (X + 2) * (X + 2) + (Y + 2) * (Y + 2) <= 3 Then C := C_CWHITE
            Else If (Y >= 2) Or (X >= 5) Then C := C_ALM2
            Else C := C_ALM;
            CP(Cx, Cy, S, X, Y, C);
          End;
    End;
  End;
End;

{ position a l'ecran (demi-points) d'une position du labyrinthe }
Function SX2(X : LongInt) : LongInt;
Begin
  SX2 := 2 * MX0 + X * (2 * TS) Div TU;
End;

Function SY2(Y : LongInt) : LongInt;
Begin
  SY2 := 2 * MY0 + Y * (2 * TS) Div TU;
End;

{ un personnage pres d'un bord (tunnel) est dessine des deux cotes }
Procedure DrawGhost(G : LongInt);
Var K, X2, Y2, Bob, W : LongInt;
Begin
  If (FreezeT > 0) And (G = PopG) Then Exit;
  If GMode[G] = G_EYES Then K := 6
  Else If GMode[G] = G_ENTER Then K := 6
  Else If GFright[G] <> 0 Then
  Begin
    K := 4;
    If (FrightT < 66) And (((FrightT Div 8) And 1) = 0) Then K := 5;
  End
  Else K := G;
  X2 := SX2(GX[G]); Y2 := SY2(GY[G]);
  Bob := 0;
  If GMode[G] = G_HOUSE Then
  Begin
    Bob := (Frm Div 4) Mod 8;
    If Bob > 4 Then Bob := 8 - Bob;
    Bob := Bob * 2 - 4;
  End;
  W := MW * 2 * TS;
  DrawCreature(K, X2, Y2 + Bob, GDir[G], Frm + G * 3);
  If X2 < 2 * MX0 + 30 Then DrawCreature(K, X2 + W, Y2 + Bob, GDir[G], Frm + G * 3);
  If X2 > 2 * MX0 + W - 30 Then DrawCreature(K, X2 - W, Y2 + Bob, GDir[G], Frm + G * 3);
End;

Procedure DrawPlayer;
Var X2, Y2, T, Rh, D, K, A, W : LongInt;
Begin
  X2 := SX2(HX); Y2 := SY2(HY);
  W := MW * 2 * TS;
  If State = S_DYING Then
  Begin
    If StT < 25 Then
    Begin
      DrawHero(X2, Y2, HFace, 140, 13, True);
      Exit;
    End;
    If StT < 75 Then
    Begin
      { le glouton tourne sur lui-meme et se degonfle }
      Rh := 13 * (75 - StT) Div 50;
      D := ((StT Div 4) Mod 4) + 1;
      If Rh >= 2 Then DrawHero(X2, Y2, D, 120 + (StT - 25) * 4, Rh, Rh >= 9);
      Exit;
    End;
    If StT < 95 Then
    Begin
      { petites etincelles }
      A := (StT - 74) * 2;
      For K := 0 To 7 Do
        Rect(FDiv(X2, 2) + DirX[(K Mod 4) + 1] * A + (K Div 4) * DirY[(K Mod 4) + 1] * A,
             FDiv(Y2, 2) + DirY[(K Mod 4) + 1] * A - (K Div 4) * DirX[(K Mod 4) + 1] * A,
             FDiv(X2, 2) + DirX[(K Mod 4) + 1] * A + (K Div 4) * DirY[(K Mod 4) + 1] * A,
             FDiv(Y2, 2) + DirY[(K Mod 4) + 1] * A - (K Div 4) * DirX[(K Mod 4) + 1] * A, C_HERO3);
    End;
    Exit;
  End;
  If (HStop <> 0) Or (State <> S_PLAY) Then T := 140
  Else T := MouthT[(HAnim Div 48) Mod 6];
  DrawHero(X2, Y2, HFace, T, 13, True);
  If X2 < 2 * MX0 + 30 Then DrawHero(X2 + W, Y2, HFace, T, 13, True);
  If X2 > 2 * MX0 + W - 30 Then DrawHero(X2 - W, Y2, HFace, T, 13, True);
End;

Procedure DrawPowers;
Var C, R, K, X, Y : LongInt;
Begin
  If (State = S_PLAY) And (((Frm Div 10) And 1) = 1) Then Exit;
  For R := 0 To MH - 1 Do
    For C := 0 To MW - 1 Do
    Begin
      K := R * MW + C;
      If Dot[K] = 2 Then
      Begin
        X := MX0 + C * TS; Y := MY0 + R * TS;
        Rect(X + 4, Y + 2, X + 9, Y + 11, C_POWER);
        Rect(X + 2, Y + 4, X + 11, Y + 9, C_POWER);
        Rect(X + 3, Y + 3, X + 10, Y + 10, C_POWER);
      End;
    End;
End;

Procedure DrawTitle;
Var G, K, X, Y : LongInt;
Begin
  Rect(0, 0, VW - 1, VH - 1, C_BLACK);
  FbCenter(VW Div 2, 6, 'CROQUE-BONBONS', C_YEL, 2);
  FbCenter(VW Div 2, 42, 'un jeu de labyrinthe pour OS2-Zero', C_DIM, 1);
  DrawHero(2 * 28, 2 * 22, 1, MouthT[(Frm Div 4) Mod 6], 13, True);
  DrawCreature(Frm Div 40 Mod 4, 2 * (VW - 28), 2 * 22, 3, Frm);
  FbCenter(VW Div 2, 64, 'LES POURSUIVANTS', C_TEXT, 1);
  For G := 0 To 3 Do
  Begin
    Y := 86 + G * 22;
    DrawCreature(G, 2 * 30, 2 * (Y + 8), 1, Frm + G * 7);
    FbTextSh(48, Y, GhostName[G], C_G0 + G, 1);
    FbTextSh(112, Y, '- ' + GhostDesc[G], C_TEXT, 1);
  End;
  FbCenter(VW Div 2, 180, 'LES BONBONS', C_TEXT, 1);
  For K := 0 To NCandy - 1 Do
  Begin
    X := 20 + (K Mod 2) * 186; Y := 202 + (K Div 2) * 24;
    DrawCandy(K, X + 8, Y + 8, 1);
    FbTextSh(X + 22, Y, CandyShort[K], C_TEXT, 1);
    FbTextSh(X + 110, Y, IStr(CandyVal[K]), C_YEL, 1);
  End;
  Y := 302;
  Rect(28, Y + 7, 31, Y + 8, C_DOT); Rect(29, Y + 6, 30, Y + 9, C_DOT);
  FbTextSh(40, Y, '10', C_TEXT, 1);
  Rect(83, Y + 4, 88, Y + 13, C_POWER); Rect(81, Y + 6, 90, Y + 11, C_POWER); Rect(82, Y + 5, 89, Y + 12, C_POWER);
  FbTextSh(96, Y, '50', C_TEXT, 1);
  DrawCreature(4, 2 * 148, 2 * (Y + 8), 1, Frm);
  FbTextSh(162, Y, '200 400 800 1600', C_CYAN, 1);
  If ((Frm Div 15) And 1) = 0 Then
    FbCenter(VW Div 2, 328, 'Entr' + #130 + 'e, Espace ou F2 : jouer', C_YEL, 1);
End;

{ bandeau entre deux niveaux }
Procedure DrawInter;
Var X, K, L, B, Hx : LongInt;
Begin
  Rect(0, 0, VW - 1, VH - 1, C_BLACK);
  L := Level + 1;
  FbCenter(VW Div 2, 24, 'NIVEAU ' + IStr(L), C_YEL, 2);
  FbCenter(VW Div 2, 64, MazeName[MazeOf(L)], C_TEXT, 1);
  DrawCandy(CandyOf(L), VW Div 2 - 1, 128, 3);
  FbCenter(VW Div 2, 166, CandyName[CandyOf(L)] + ' : ' + IStr(CandyVal[CandyOf(L)]) + ' points', C_TEXT, 1);
  { le glouton court apres le bonbon et mange les pastilles }
  Hx := -20 + StT * 4;
  For K := 0 To 22 Do
  Begin
    X := 16 + K * 16;
    If X > Hx Then
    Begin
      Rect(X - 2, 249, X + 1, 250, C_DOT); Rect(X - 1, 248, X, 251, C_DOT);
    End;
  End;
  B := AbsI(((StT * 3) Mod 24) - 12);
  DrawCandy(CandyOf(L), Hx + 44, 240 - B, 1);
  DrawHero(2 * Hx, 2 * 250, 1, MouthT[(StT Div 3) Mod 6], 13, True);
  FbCenter(VW Div 2, 290, 'Pointage : ' + NStr(Score), C_TEXT, 1);
  If Level >= 1 Then FbCenter(VW Div 2, 312, 'Les poursuivants vont plus vite...', C_DIM, 1);
End;

Procedure RenderView;
Var G, X, Y : LongInt;
Begin
  Target(0);
  If State = S_TITLE Then
  Begin
    DrawTitle;
    Exit;
  End;
  If State = S_INTER Then
  Begin
    DrawInter;
    Exit;
  End;
  Move(Back, Fb, SizeOf(Fb));
  DrawPowers;
  ClipMaze;
  If CandyT > 0 Then
    If (CandyT > 60) Or (((CandyT Div 5) And 1) = 0) Then
      DrawCandy(CandyK, MX0 + CandyC * TS + 7, MY0 + CandyR * TS + 7, 1);
  If (State <> S_CLEAR) And Not ((State = S_DYING) And (StT >= 25)) And (State <> S_OVER) Then
  Begin
    For G := 3 DownTo 0 Do
      If GMode[G] = G_HOUSE Then DrawGhost(G);
    For G := 3 DownTo 0 Do
      If GMode[G] <> G_HOUSE Then DrawGhost(G);
  End;
  If State <> S_OVER Then DrawPlayer;
  If PopT > 0 Then
  Begin
    X := FDiv(SX2(PopX), 2); Y := FDiv(SY2(PopY), 2);
    FbTextSh(X - Length(IStr(PopV)) * 4, Y - 8, IStr(PopV), C_CYAN, 1);
  End;
  Target(0);
  Y := MY0 + (DoorR + 4) * TS - 1;
  If State = S_READY Then FbCenter(VW Div 2, Y, 'Pr'#136't !', C_YEL, 1);
  If State = S_OVER Then FbCenter(VW Div 2, Y, 'PARTIE TERMIN'#144'E', C_RED, 1);
  If Paused <> 0 Then
  Begin
    FbCenter(VW Div 2, VH Div 2 - 40, 'PAUSE', C_YEL, 2);
    FbCenter(VW Div 2, VH Div 2, 'P ou ' + #144 + 'chap : reprendre', C_WHITE, 1);
  End;
End;

{ ----- panneau de droite ----- }

Procedure RenderPanel;
Var K, X, Y, L0, W : LongInt; S : String;
Begin
  Target(1);
  Rect(0, 0, PW - 1, PH - 1, C_PANEL);
  FbCenter(PW Div 2, 4, 'CROQUE', C_YEL, 2);
  FbCenter(PW Div 2, 36, 'BONBONS', C_LPINK, 2);
  Rect(8, 72, PW - 9, 72, C_PANEL2);
  FbText(8, 80, 'Pointage', C_DIM, 1);
  S := NStr(Score);
  FbText(PW - 8 - Length(S) * 8, 80, S, C_YEL, 1);
  FbText(8, 98, 'Record', C_DIM, 1);
  S := NStr(MaxI(Best, Score));
  FbText(PW - 8 - Length(S) * 8, 98, S, C_TEXT, 1);
  FbText(8, 122, 'Niveau', C_DIM, 1);
  S := IStr(Level);
  If State = S_TITLE Then S := '-';
  FbText(PW - 8 - Length(S) * 8, 122, S, C_TEXT, 1);
  If State <> S_TITLE Then FbText(8, 140, MazeName[CurMaze], C_TEXT, 1);
  FbText(8, 164, 'Vies', C_DIM, 1);
  If State <> S_TITLE Then
  Begin
    K := Lives;
    If (State = S_PLAY) Or (State = S_READY) Or (State = S_CLEAR) Or (State = S_INTER) Then K := Lives - 1;
    For X := 0 To MinI(K, 6) - 1 Do DrawHero(2 * (60 + X * 18), 2 * 172, 3, 140, 13, True);
  End;
  FbText(8, 192, 'Bonbons', C_DIM, 1);
  If State <> S_TITLE Then
  Begin
    L0 := MaxI(1, Level - 6);
    For K := L0 To Level Do DrawCandy(CandyOf(K), 16 + (K - L0) * 24, 222, 1);
  End;
  Rect(8, 238, PW - 9, 238, C_PANEL2);
  Y := 246;
  If (State = S_PLAY) Or (State = S_READY) Then
  Begin
    If FrightT > 0 Then
    Begin
      FbText(8, Y, 'Poursuivants bleus', C_CYAN, 1);
      Rect(8, Y + 20, PW - 9, Y + 27, C_PANEL2);
      If FrightLen > 0 Then
      Begin
        W := (PW - 20) * FrightT Div FrightLen;
        If W > 0 Then Rect(10, Y + 22, 10 + W - 1, Y + 25, C_FRI);
      End;
    End
    Else If (Chase = 0) And (Elroy = 0) Then FbText(8, Y, 'Dispersion', C_TEXT, 1)
    Else FbText(8, Y, 'Poursuite', C_RED, 1);
    S := IStr(NDots);
    FbText(8, Y + 34, 'Pastilles', C_DIM, 1);
    FbText(PW - 8 - Length(S) * 8, Y + 34, S, C_TEXT, 1);
  End;
  S := DiffName;
  Case Speed Of
    0 : S := S + ', lent';
    2 : S := S + ', rapide';
  End;
  FbText(8, 300, S, C_DIM, 1);
  If AutoAll <> 0 Then S := 'D' + #130 + 'monstration'
  Else If PlayerNm <> '' Then S := 'Joueur : ' + PlayerNm
  Else S := '';
  If Length(S) > 22 Then S := Copy(S, 1, 22);
  FbText(8, 322, S, C_DIM, 1);
End;

{ ==================================================================== }
{ Fenetre                                                               }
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

Procedure BlitView(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := OX; P[1] := CH - OY - VH; P[2] := OX + VW; P[3] := CH - OY;
  P[4] := 0; P[5] := 0; P[6] := VW; P[7] := VH;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure BlitPanel(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := PX0; P[1] := CH - OY - PH; P[2] := PX0 + PW; P[3] := CH - OY;
  P[4] := 0; P[5] := 0; P[6] := PW; P[7] := PH;
  Dummy := GpiDrawBits(H, LongInt(@Pb), LongInt(@BmiP), 4, LongInt(@P), $CC, 0);
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  LastMsg := Msg;
  OutTxt(8, CH - 19, Copy(Msg, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + VW + 1, OY + VH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + VW, OY + VH, CLR_BLACK, CLR_PALEGRAY);
  Edge(PX0 - 2, OY - 2, PX0 + PW + 1, OY + PH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(PX0 - 1, OY - 1, PX0 + PW, OY + PH, CLR_BLACK, CLR_PALEGRAY);
  RenderView;
  RenderPanel;
  BlitView(Hps);
  BlitPanel(Hps);
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

Function StepMs : LongInt;
Begin
  Case Speed Of
    0 : StepMs := 40;
    1 : StepMs := 30;
  Else
    StepMs := 23;
  End;
End;

Procedure PadPoll; Forward;

Procedure TimerTick;
Var K, Now, Steps, N, Cap : LongInt;
Begin
  If (Modal <> 0) Or (Client = 0) Then Exit;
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
    LastMs := NowMs;
    PadQuiet;
    Exit;
  End;
  If WasActive = 0 Then
  Begin
    WasActive := 1;
    LastMs := NowMs;
    Redraw;
    Exit;
  End;
  PadPoll;
  Now := NowMs;
  K := Now - LastMs;
  LastMs := Now;
  If (K < 0) Or (K > 1000) Then K := 30;
  AccMs := AccMs + K;
  Steps := AccMs Div StepMs;
  AccMs := AccMs Mod StepMs;
  If Steps > 3 Then Steps := 3;
  If Paused <> 0 Then Steps := 0;
  For N := 1 To Steps Do GameStep;
  If Steps = 0 Then Exit;
  RenderView;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitView(Hps);
  If (PanelDirty <> 0) And ((Frm And 1) = 0) Then
  Begin
    RenderPanel;
    BlitPanel(Hps);
    PanelDirty := 0;
  End;
  If Msg <> LastMsg Then DrawStatus;
  Dummy := WinReleasePS(Hps);
End;

{ ==================================================================== }
{ Commandes, aide                                                       }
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
  SetMark(CM_EASY, Diff = 0); SetMark(CM_NORMAL, Diff = 1); SetMark(CM_HARD, Diff = 2);
  SetMark(CM_SPD0, Speed = 0); SetMark(CM_SPD1, Speed = 1); SetMark(CM_SPD2, Speed = 2);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, AutoAll <> 0); SetMark(CM_PAUSE, Paused <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

Function GameRunning : Boolean;
Begin
  GameRunning := (AutoAll = 0) And ((State = S_PLAY) Or (State = S_DYING) Or (State = S_READY) Or
                 (State = S_CLEAR) Or (State = S_INTER)) And ((Score > 0) Or (GameMs > 5000));
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Dirigez le glouton dans le labyrinthe et mangez toutes les pastilles (10 points) pour passer au ' +
       'niveau suivant. Les quatre grosses pastilles d''' + #130 + 'nergie (50 points) rendent les ' +
       'poursuivants bleus et vuln' + #130 + 'rables pendant un moment : mangez-les ! ');
  LAdd('Le premier rapporte 200 points, puis 400, 800 et 1 600 avec la m' + #136 + 'me pastille. Ils ' +
       'clignotent quand l''effet va finir, et cet effet raccourcit avec les niveaux. Les yeux d''un ' +
       'poursuivant mang' + #130 + ' rentrent ' + #133 + ' la maison.' + #13#10#13#10);
  LAdd('Toucher un poursuivant qui n''est pas bleu co' + #150 + 'te une vie. Vous en avez trois, et une de ' +
       'plus ' + #133 + ' 10 000 points. Les poursuivants alternent dispersion (chacun vers son coin) et ' +
       'poursuite ; ils vont deux fois moins vite dans les tunnels de c' + #147 + 't' + #130 + '. ');
  LAdd('Bougon acc' + #130 + 'l' + #138 + 're quand il reste peu de pastilles.' + #13#10#13#10 +
       'Deux fois par niveau, un bonbon appara' + #140 + 't sous la maison une dizaine de secondes : ' +
       'sucette, r' + #130 + 'glisse, caramel, bonbon ' + #133 + ' la menthe, guimauve, jujube, berlingot, ');
  LAdd('drag' + #130 + 'e, de 100 ' + #133 + ' 5 000 points selon le niveau. Quatre labyrinthes se ' +
       'succ' + #138 + 'dent, et chaque niveau est un peu plus rapide. ' +
       'Troph' + #130 + 'es (GAMERS.DLL) : or ' + #133 + ' 7 niveaux r' + #130 + 'ussis, argent ' + #133 + ' 4, ');
  LAdd('bronze ' + #133 + ' 2 ; un rang de moins en Facile.');
  Dummy := LMsgBox('Croque-Bonbons - R' + #138 + 'gles', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Fl' + #138 + 'ches : direction du glouton. Il garde sa direction ; un virage demand' + #130 +
       ' est m' + #130 + 'moris' + #130 + ' jusqu''' + #133 + ' ce qu''il soit possible.' + #13#10);
  LAdd('Souris : un clic dans le labyrinthe dirige le glouton vers ce point.' + #13#10);
  LAdd('P ou ' + #144 + 'chap : pause' + #13#10);
  LAdd('Entr' + #130 + 'e ou Espace : jouer (' + #130 + 'cran de titre)' + #13#10);
  LAdd('F1 : r' + #138 + 'gles   F2 : nouvelle partie   F3 : l' + #130 + 'gende' + #13#10#13#10);
  LAdd('Manette de jeu (menu Manette) :' + #13#10);
  LAdd('Stick gauche ou croix : direction ; A : jouer ou reprendre' + #13#10);
  LAdd('Menu (Start) : pause ; Affichage (View) : nouvelle partie');
  Dummy := LMsgBox('Croque-Bonbons - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure ShowLegend;
Var K : LongInt;
Begin
  LClr;
  LAdd('Les poursuivants :' + #13#10);
  For K := 0 To 3 Do
    LAdd('  ' + GhostName[K] + ' (' + GhostColNm[K] + ') : ' + GhostDesc[K] + #13#10);
  LAdd('  Bleus, ils sont vuln' + #130 + 'rables : 200, 400, 800, 1 600 points.' + #13#10#13#10);
  LAdd('Les bonbons :' + #13#10);
  For K := 0 To NCandy - 1 Do
  Begin
    LAdd('  ' + CandyName[K] + ' : ' + NStr(CandyVal[K]) + ' points');
    Case K Of
      0 : LAdd(' (niveau 1)');
      1 : LAdd(' (niveau 2)');
      7 : LAdd(' (niveau 13 et plus)');
    Else
      LAdd(' (niveaux ' + IStr(2 * K - 1) + ' et ' + IStr(2 * K) + ')');
    End;
    LAdd(#13#10);
  End;
  LAdd(#13#10 + 'Pastille : 10 points ; pastille d''' + #130 + 'nergie : 50 points.');
  Dummy := LMsgBox('Croque-Bonbons - L' + #130 + 'gende', MB_OK Or MB_INFORMATION);
End;

Procedure RunStats;
Var Res : Array[0..1] Of LongInt; P : String; Rc : LongInt;
Begin
  P := 'C:\GAMESTAT.EXE';
  PutZ(LongInt(@ArgBuf), P);
  WrB(LongInt(@ArgBuf) + Length(P) + 1, 0);
  WrB(LongInt(@ArgBuf) + Length(P) + 2, 0);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z2(P));
  If Rc <> 0 Then Dummy := Ask('Statistiques de jeu (GAMESTAT.EXE) introuvable.', 'Croque-Bonbons',
                               MB_OK Or MB_WARNING);
End;

Procedure StartNew;
Begin
  If GameRunning Then
    If Ask('Abandonner la partie en cours ?', 'Croque-Bonbons', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  NewGame;
End;

Procedure PadStatus;
Var R, N, K : LongInt; S : String;
Begin
  LClr;
  If GpMod = 0 Then LAdd('GAMEPAD.DLL est introuvable : le jeu se joue au clavier.')
  Else If PadOk = 0 Then LAdd('GAMEPAD.DLL est charg' + #130 + 'e, mais aucun contr' + #147 + 'leur USB n''est utilisable.')
  Else
  Begin
    FillChar(GpSt, SizeOf(GpSt), 0);
    R := DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0);
    N := DllCall(FnCount, 0, 0, 0, 0);
    LAdd('Manette choisie : ' + IStr(PadIdx + 1) + #13#10);
    If (R = 0) And (GpSt[0] = 1) Then LAdd('Connexion : branch' + #130 + 'e.' + #13#10)
    Else LAdd('Connexion : aucune manette ' + IStr(PadIdx + 1) + '.' + #13#10);
    If (PadIdx < N) And (FnInfo <> 0) And (DllCall(FnInfo, PadIdx, LongInt(@GpInf), 0, 0) = 0) Then
    Begin
      S := '';
      K := 192;
      While (K < 255) And (GpInf[K] <> 0) Do
      Begin
        S := S + Chr(GpInf[K]);
        Inc(K);
      End;
      LAdd('Nom : ' + S + #13#10);
    End;
    LAdd('Manettes connues : ' + IStr(N) + '.');
  End;
  Dummy := LMsgBox(#144 + 'tat de la manette', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW :
      Begin
        If AutoAll <> 0 Then
        Begin
          AutoAll := 0;
          NewGame;
        End
        Else StartNew;
      End;
    CM_PAUSE :
      If (State <> S_OVER) And (State <> S_TITLE) Then
      Begin
        Paused := 1 - Paused;
        LastMs := NowMs;
        If Paused <> 0 Then PadQuiet;
      End;
    CM_STATS : RunStats;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_EASY, CM_NORMAL, CM_HARD :
      If Diff <> Id - CM_EASY Then
      Begin
        If GameRunning Then
          If Ask('Changer de difficult' + #130 + ' commence une nouvelle partie. Continuer ?', 'Croque-Bonbons',
                 MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
        Diff := Id - CM_EASY;
        If State <> S_TITLE Then NewGame;
      End;
    CM_SPD0 : Speed := 0;
    CM_SPD1 : Speed := 1;
    CM_SPD2 : Speed := 2;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_DEMO :
      Begin
        AutoAll := 1 - AutoAll;
        Paused := 0;
        NewGame;
      End;
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadQuiet;
        PadUse := 1 - PadUse;
      End;
    CM_PADVIB :
      Begin
        PadVib := 1 - PadVib;
        PadQuiet;
      End;
    CM_PAD1, CM_PAD1 + 1, CM_PAD1 + 2, CM_PAD1 + 3 :
      Begin
        PadQuiet;
        PadIdx := Id - CM_PAD1;
        PadConn := 0; PadPrev := 0;
      End;
    CM_PADINFO : PadStatus;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
    CM_LEGEND : ShowLegend;
    CM_ABOUT :
      Begin
        LClr;
        LAdd('Croque-Bonbons pour OS2-Zero' + #13#10#13#10);
        LAdd('Un glouton mange les pastilles et les bonbons d''un labyrinthe, poursuivi par quatre ' +
             'Garnements. Jeu de labyrinthe dans le genre de PC-Man (DOS, 1982) : labyrinthes, ' +
             'personnages, dessins et sons originaux.' + #13#10#13#10);
        LAdd('Sylvain Maltais - www.gladir.com/os2-0');
        Dummy := LMsgBox('A propos de Croque-Bonbons', MB_OK Or MB_INFORMATION);
      End;
  End;
  SetMarks;
  Redraw;
End;

{ depuis l'ecran de titre ou la fin de partie : une partie commence }
Function StartFromIdle : Boolean;
Begin
  StartFromIdle := False;
  If (State = S_TITLE) Or ((State = S_OVER) And (StT > 30)) Then
  Begin
    NewGame;
    SetMarks;
    StartFromIdle := True;
  End;
End;

Procedure Want(D : LongInt);
Begin
  If StartFromIdle Then Exit;
  HWant := D;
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
  If AutoAll <> 0 Then
    If ((Fl And KC_VIRTUALKEY) = 0) Or ((Vk <> VK_F1) And (Vk <> VK_F3)) Then
    Begin
      AutoAll := 0;
      NewGame;
      SetMarks;
      Exit;
    End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
      VK_F3 : Begin Command(CM_LEGEND); Exit; End;
      VK_PAUSE, VK_ESC : Begin Command(CM_PAUSE); Exit; End;
      VK_ENTER, VK_NEWLINE, VK_SPACE : Begin Dummy := Ord(StartFromIdle); Exit; End;
      VK_RIGHT : Begin Want(1); Exit; End;
      VK_UP : Begin Want(2); Exit; End;
      VK_LEFT : Begin Want(3); Exit; End;
      VK_DOWN : Begin Want(4); Exit; End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      'P' : Command(CM_PAUSE);
      ' ' : Dummy := Ord(StartFromIdle);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

{ clic dans le labyrinthe : le glouton va vers le point clique }
Procedure Click(Mp1 : LongInt);
Var X, Y, Dx, Dy : LongInt;
Begin
  X := Lo16(Mp1); Y := CH - 1 - Hi16(Mp1);
  If (X < OX) Or (X >= OX + VW) Or (Y < OY) Or (Y >= OY + VH) Then Exit;
  If AutoAll <> 0 Then
  Begin
    AutoAll := 0;
    NewGame;
    SetMarks;
    Exit;
  End;
  If StartFromIdle Then Exit;
  If (State <> S_PLAY) And (State <> S_READY) Then Exit;
  Dx := (X - OX - MX0) - HX * TS Div TU;
  Dy := (Y - OY - MY0) - HY * TS Div TU;
  If (AbsI(Dx) < 4) And (AbsI(Dy) < 4) Then Exit;
  If AbsI(Dx) >= AbsI(Dy) Then
  Begin
    If Dx > 0 Then HWant := 1 Else HWant := 3;
  End
  Else
  Begin
    If Dy > 0 Then HWant := 4 Else HWant := 2;
  End;
End;

{ manette : direction par le stick ou la croix }
Procedure PadPoll;
Var R, B, Nw, X, Y, Cn : LongInt;
Begin
  If (PadOk = 0) Or (PadUse = 0) Then Exit;
  If RumbleT > 0 Then
  Begin
    Dec(RumbleT);
    If RumbleT = 0 Then Dummy := DllCall(FnRumble, PadIdx, 0, 0, 0);
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    PadPrev := GpSt[1];
    If Cn <> 0 Then SetMsg('Manette ' + IStr(PadIdx + 1) + ' branch' + #130 + 'e.')
    Else
    Begin
      SetMsg('Manette d' + #130 + 'branch' + #130 + 'e : pause.');
      If (State = S_PLAY) And (AutoAll = 0) Then Paused := 1;
    End;
    Exit;
  End;
  If Cn = 0 Then Exit;
  B := GpSt[1];
  Nw := B And Not PadPrev;
  PadPrev := B;
  If AutoAll <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_B Or GB_MENU Or GB_VIEW)) <> 0 Then
    Begin
      AutoAll := 0;
      NewGame;
      SetMarks;
    End;
    Exit;
  End;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    Command(CM_PAUSE);
    Exit;
  End;
  If (Nw And GB_VIEW) <> 0 Then
  Begin
    Command(CM_NEW);
    Exit;
  End;
  If Paused <> 0 Then
  Begin
    If (Nw And GB_A) <> 0 Then Command(CM_PAUSE);
    Exit;
  End;
  If ((Nw And GB_A) <> 0) And StartFromIdle Then Exit;
  X := GpSt[2]; Y := GpSt[3];
  If ((B And GB_RIGHT) <> 0) Or (X > GP_DZ) And (AbsI(X) >= AbsI(Y)) Then HWant := 1
  Else If ((B And GB_LEFT) <> 0) Or (X < -GP_DZ) And (AbsI(X) >= AbsI(Y)) Then HWant := 3
  Else If ((B And GB_UP) <> 0) Or (Y > GP_DZ) Then HWant := 2
  Else If ((B And GB_DOWN) <> 0) Or (Y < -GP_DZ) Then HWant := 4;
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
        Click(Mp1);
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        If GameRunning Then Report(2);
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST)                                                        }
{ ==================================================================== }

Var
  TOk, TBad : LongInt;

Procedure Verdict(Ok : Boolean; S : String);
Begin
  If Ok Then
  Begin
    Inc(TOk);
    Log('  OK      ' + S);
  End
  Else
  Begin
    Inc(TBad);
    Log('  ECHEC   ' + S);
  End;
End;

Procedure PlaceHero(C, R, D : LongInt);
Begin
  HX := C * TU + 128; HY := R * TU + 128; HDir := D; HWant := D; HFace := D; HStop := 0; HSlow := 0;
  If Dot[R * MW + C] <> 0 Then
  Begin
    If Dot[R * MW + C] = 2 Then Dec(NPower);
    Dot[R * MW + C] := 0;
    Dec(NDots);
  End;
End;

Procedure HeroSteps(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do
    If State = S_PLAY Then
    Begin
      StepHero;
      EatHere;
    End;
End;

{ tous les poursuivants loin du glouton, hors de la maison }
Procedure GhostsAway;
Var G : LongInt;
Begin
  For G := 0 To 3 Do
  Begin
    GMode[G] := G_ACTIVE; GFright[G] := 0; GRev[G] := 0; GDir[G] := 3;
    GX[G] := DoorC * TU + 128; GY[G] := (DoorR - 1) * TU + 128;
  End;
End;

Procedure RunTests;
Var M, K, R, C, D, N, Bad, Dead, Blk, Reach, Tot, Sym, Tun, Head, Tail, T, X0, Y0, G, Tx, Ty, St, Wins, Ok_ : LongInt;
    F1, F3, F5, FE, V0, Tr0, Gm0, MaxDone, Wall : LongInt;
    S : String;
Begin
  TOk := 0; TBad := 0;
  Log('PCMAN /TEST : Croque-Bonbons');
  Diff := 1; Level := 1; Seed := 777; Invuln := 0; AutoAll := 0;
  { ----- labyrinthes ----- }
  For M := 0 To NMaze - 1 Do
  Begin
    LoadMaze(M);
    Sym := 1; Dead := 0; Blk := 0; Tot := 0; Tun := 0;
    For R := 0 To MH - 1 Do
    Begin
      If ((Cell[R * MW] And CL_TUNNEL) <> 0) And ((Cell[R * MW + MW - 1] And CL_TUNNEL) <> 0) Then Inc(Tun);
      For C := 0 To MW - 1 Do
      Begin
        If (Cell[R * MW + C] <> Cell[R * MW + MW - 1 - C]) Or (Dot[R * MW + C] <> Dot[R * MW + MW - 1 - C]) Then Sym := 0;
        If Passable(C, R, 0) Then
        Begin
          Inc(Tot);
          N := 0;
          For D := 1 To 4 Do
            If Passable(C + DirX[D], R + DirY[D], 0) Then Inc(N);
          If N < 2 Then Inc(Dead);
          If (C + 1 < MW) And (R + 1 < MH) Then
            If Passable(C + 1, R, 0) And Passable(C, R + 1, 0) And Passable(C + 1, R + 1, 0) Then Inc(Blk);
        End;
      End;
    End;
    { tout est atteignable depuis le depart du glouton }
    For K := 0 To NCell - 1 Do HD[K] := -1;
    T := StartR * MW + StartC;
    HD[T] := 0; Head := 0; Tail := 0; BQ[Tail] := T; Inc(Tail);
    While Head < Tail Do
    Begin
      T := BQ[Head]; Inc(Head);
      C := T Mod MW; R := T Div MW;
      For D := 1 To 4 Do
        If Passable(C + DirX[D], R + DirY[D], 0) Then
        Begin
          N := (R + DirY[D]) * MW + WrapC(C + DirX[D]);
          If HD[N] < 0 Then
          Begin
            HD[N] := HD[T] + 1;
            BQ[Tail] := N; Inc(Tail);
          End;
        End;
    End;
    Reach := Tail;
    Bad := 0;
    For K := 0 To NCell - 1 Do
    Begin
      If (Dot[K] <> 0) And (HD[K] < 0) Then Inc(Bad);
      If Passable(K Mod MW, K Div MW, 1) And (HomeD[K] >= 9999) Then Inc(Bad);
    End;
    Ok_ := Ord((Sym = 1) And (NPower = 4) And (Dead = 0) And (Blk = 0) And (Reach = Tot) And (Bad = 0) And (Tun > 0) And
               Passable(StartC, StartR, 0) And Passable(CandyC, CandyR, 0) And Passable(DoorC, DoorR - 1, 1) And
               ((Cell[(DoorR + 1) * MW + DoorC] And CL_HOUSE) <> 0) And (DoorC = 13));
    Verdict(Ok_ <> 0, MazeName[M] + ' : ' + IStr(NDots) + ' pastilles, ' + IStr(NPower) + ' d''energie, ' +
            IStr(Tun) + ' tunnel(s), symetrique ' + IStr(Sym) + ', culs-de-sac ' + IStr(Dead) + ', blocs 2x2 ' +
            IStr(Blk) + ', atteint ' + IStr(Reach) + '/' + IStr(Tot));
  End;
  N := 0;
  For K := 1 To 12 Do
    If (K = 1) Or (MazeOf(K) <> MazeOf(K - 1)) Then Inc(N);
  Verdict((MazeOf(1) = 0) And (MazeOf(3) = 1) And (MazeOf(6) = 2) And (MazeOf(9) = 3) And (MazeOf(12) = 0),
          'les labyrinthes changent avec les niveaux (' + IStr(N) + ' changements en 12 niveaux)');
  { ----- deplacements ----- }
  LoadMaze(0); Level := 1; Score := 0; Lives := 3; ExtraDone := 0;
  ResetActors; State := S_PLAY; Invuln := 1;
  X0 := HX;
  StepHero;
  Verdict((HX = X0 - HeroSpd) And (HY = StartR * TU + 128), 'le glouton avance de ' + IStr(HeroSpd) +
          '/256 de case par pas');
  PlaceHero(1, 1, 3);
  StepHero;
  Verdict((HX = TU + 128) And (HStop = 1), 'arret contre un mur');
  { virage memorise : vers le bas, pris a la premiere ouverture }
  PlaceHero(4, 1, 3); HWant := 4;
  C := 4;
  While (C > 0) And Not Passable(C, 2, 0) Do Dec(C);
  St := 0;
  While (HDir <> 4) And (St < 200) Do
  Begin
    StepHero; Inc(St);
  End;
  Verdict((HDir = 4) And (HX = C * TU + 128) And (C < 4), 'virage memorise : pris a la colonne ' + IStr(C) +
          ' (premiere ouverture vers le bas)');
  PlaceHero(3, 1, 3); HX := HX - 100; HWant := 1; X0 := HX;
  StepHero;
  Verdict((HDir = 1) And (HX > X0), 'demi-tour immediat entre deux cases');
  { tunnel }
  R := -1;
  For K := 0 To MH - 1 Do
    If (R < 0) And ((Cell[K * MW] And CL_TUNNEL) <> 0) Then R := K;
  PlaceHero(2, R, 3);
  St := 0; N := 0;
  While (St < 60) And (N = 0) Do
  Begin
    X0 := HX;
    StepHero; Inc(St);
    If HX > X0 + TU Then N := 1;
  End;
  Verdict((N = 1) And (HX Div TU >= MW - 2) And (HY = R * TU + 128), 'tunnel : le glouton sort de l''autre cote (rangee ' +
          IStr(R) + ', colonne ' + IStr(HX Div TU) + ')');
  { ----- pastilles ----- }
  LoadMaze(0);
  GhostsAway;
  PlaceHero(2, 1, 3); Score := 0; N := NDots;
  HeroSteps(6);
  Verdict((Score = 10) And (NDots = N - 1) And (Dot[MW + 1] = 0), 'pastille : +10 (' + IStr(Score) + ')');
  PlaceHero(1, 4, 2); Score := 0;
  HeroSteps(6);
  Verdict((Score = 50) And (FrightT > 0) And (GFright[0] + GFright[1] + GFright[2] + GFright[3] = 4) And (GRev[0] = 1),
          'pastille d''energie : +50, poursuivants bleus pendant ' + IStr(FrightT) + ' pas, demi-tour');
  Level := 1; F1 := FrightSteps; Level := 3; F3 := FrightSteps; Level := 5; F5 := FrightSteps;
  Diff := 0; Level := 3; FE := FrightSteps; Diff := 1; Level := 1;
  Verdict((F1 > F3) And (F3 > F5) And (F5 >= SPS) And (FE > F3), 'duree de l''effet : ' + IStr(F1 Div SPS) + ' s (niveau 1), ' +
          IStr(F3 Div SPS) + ' s (3), ' + IStr(F5 Div SPS) + ' s (5) ; Facile ' + IStr(FE Div SPS) + ' s (3)');
  { pointage des poursuivants manges : 200, 400, 800, 1600 }
  Score := 0; Combo := 0; FrightT := 200;
  S := '';
  For G := 0 To 3 Do
  Begin
    GMode[G] := G_ACTIVE; GFright[G] := 1; GX[G] := HX; GY[G] := HY;
    V0 := Score;
    CheckHit;
    FreezeT := 0;
    S := S + ' ' + IStr(Score - V0);
  End;
  Verdict((Score = 3000) And (GMode[0] = G_EYES) And (GMode[3] = G_EYES) And (State = S_PLAY),
          'poursuivants manges :' + S + ' (total ' + IStr(Score) + ')');
  { les yeux rentrent a la maison, le poursuivant ressort }
  GX[0] := TU + 128; GY[0] := 23 * TU + 128; GDir[0] := 1; GMode[0] := G_EYES;
  St := 0; N := 0;
  While (St < 3000) And (GMode[0] <> G_ACTIVE) Do
  Begin
    StepGhost(0); Inc(St);
    If GMode[0] = G_ENTER Then N := 1;
  End;
  Verdict((N = 1) And (GMode[0] = G_ACTIVE) And (GFright[0] = 0) And (GY[0] = (DoorR - 1) * TU + 128),
          'yeux : retour a la maison et sortie en ' + IStr(St) + ' pas');
  { ----- cibles des poursuivants ----- }
  FrightT := 0;
  GhostsAway;
  NDots := 100;
  PlaceHero(5, 5, 1); Chase := 1;
  GX[0] := 13 * TU + 128; GY[0] := 9 * TU + 128;
  GhostTarget(0, Tx, Ty); Ok_ := Ord((Tx = 5) And (Ty = 5));
  GhostTarget(1, Tx, Ty); Ok_ := Ok_ And Ord((Tx = 9) And (Ty = 5));
  Verdict(Ok_ <> 0, 'Bougon vise le glouton, Malice quatre cases devant lui');
  GhostTarget(2, Tx, Ty);
  Verdict((Tx = 1) And (Ty = 1), 'Zigzag : 2 x (deux cases devant le glouton) - Bougon = (' + IStr(Tx) + ',' + IStr(Ty) + ')');
  GX[3] := 25 * TU + 128; GY[3] := 23 * TU + 128;
  GhostTarget(3, Tx, Ty); Ok_ := Ord((Tx = 5) And (Ty = 5));
  GX[3] := 6 * TU + 128; GY[3] := 6 * TU + 128;
  GhostTarget(3, Tx, Ty); Ok_ := Ok_ And Ord((Tx = CornerX[3]) And (Ty = CornerY[3]));
  Verdict(Ok_ <> 0, 'Frousse chasse de loin et fuit vers son coin quand il est proche');
  Chase := 0;
  GhostTarget(1, Tx, Ty); Ok_ := Ord((Tx = CornerX[1]) And (Ty = CornerY[1]));
  GhostTarget(0, Tx, Ty); Ok_ := Ok_ And Ord((Tx = CornerX[0]) And (Ty = CornerY[0]));
  NDots := 15;
  GhostTarget(0, Tx, Ty); Ok_ := Ok_ And Ord((Tx = 5) And (Ty = 5));
  Verdict(Ok_ <> 0, 'dispersion : chacun vers son coin ; Bougon presse (15 pastilles) poursuit toujours');
  NDots := 100;
  { simulation du pilote automatique : vers un poursuivant qui arrive en
    face, le glouton est attrape ; dans l'autre sens, non }
  LoadMaze(0); ResetActors; GhostsAway; State := S_PLAY; Chase := 1; FrightT := 0;
  PlaceHero(9, 9, 1);
  For G := 1 To 3 Do
  Begin
    GMode[G] := G_HOUSE; GX[G] := DoorC * TU + 128; GY[G] := HouseY;
  End;
  LifeT := -100000;
  GX[0] := 11 * TU + 128; GY[0] := 9 * TU + 128; GDir[0] := 3;
  SimS := 9 * MW + 9;
  SimLen := 0; Ok_ := Ord(Not SimSafe(1));
  SimLen := 0;
  Verdict((Ok_ <> 0) And SimSafe(3) And (HX = 9 * TU + 128) And (GX[0] = 11 * TU + 128),
          'simulation (demonstration) : foncer sur Bougon finit mal, s''en eloigner non ; etat remis en place');
  { ----- dispersion et poursuite ----- }
  ResetActors; GhostsAway; State := S_PLAY;
  St := 0;
  While (Chase = 0) And (St < 2000) Do
  Begin
    UpdateModes; Inc(St);
  End;
  N := St; Ok_ := Ord(GRev[0] = 1);
  St := 0;
  While (Chase = 1) And (St < 2000) Do
  Begin
    UpdateModes; Inc(St);
  End;
  Verdict((N = 7 * SPS) And (St = 20 * SPS) And (Ok_ <> 0), 'dispersion ' + IStr(N Div SPS) + ' s, poursuite ' +
          IStr(St Div SPS) + ' s, demi-tour a chaque changement');
  FrightT := 40; V0 := ModeT;
  For K := 1 To 10 Do UpdateModes;
  Verdict((ModeT = V0) And (FrightT = 30), 'l''horaire s''arrete pendant l''effet d''une pastille d''energie');
  FrightT := 0;
  For K := 1 To 20 Do
  Begin
    UpdateModes;
    ModeT := MinI(ModeT, 1);
  End;
  Verdict((ModeIdx >= 7) And (ModeT = 0) And (Chase = 1), 'apres sept phases : poursuite sans fin');
  { ----- tunnel lent ----- }
  ResetActors; GhostsAway;
  GX[0] := R * 0 + TU + 128; GY[0] := R * TU + 128;
  V0 := GhostSpd(0);
  GX[0] := 13 * TU + 128; GY[0] := 9 * TU + 128;
  N := GhostSpd(0);
  GFright[0] := 1; FrightT := 100;
  M := GhostSpd(0);
  Verdict((V0 * 2 <= N) And (M < N) And (N < HeroSpd + 4), 'vitesses des poursuivants : ' + IStr(N) + ', tunnel ' + IStr(V0) +
          ', bleus ' + IStr(M) + ' (glouton ' + IStr(HeroSpd) + ')');
  FrightT := 0; GFright[0] := 0;
  { ----- bonbons ----- }
  LoadMaze(0); ResetActors; GhostsAway; State := S_PLAY; Score := 0;
  EatenLevel := 69;
  PlaceHero(2, 1, 3);
  HeroSteps(6);
  Ok_ := Ord((CandyT > 0) And (CandyK = 0));
  PlaceHero(CandyC, CandyR, 3); Score := 0;
  EatHere;
  Verdict((Ok_ <> 0) And (Score = 100) And (CandyT = 0), 'bonbon apres 70 pastilles, sous la maison : ' + CandyName[0] + ' ' +
          IStr(Score));
  EatenLevel := 169;
  PlaceHero(4, 1, 3);
  HeroSteps(6);
  Verdict(CandyT > 0, 'second bonbon apres 170 pastilles');
  CandyT := 0;
  Ok_ := 1; N := 0; S := '';
  For K := 1 To 14 Do
  Begin
    If (K > 1) And (CandyVal[CandyOf(K)] < CandyVal[CandyOf(K - 1)]) Then Ok_ := 0;
    If (K = 1) Or (CandyOf(K) <> CandyOf(K - 1)) Then
    Begin
      Inc(N);
      S := S + ' ' + IStr(CandyVal[CandyOf(K)]);
    End;
  End;
  Verdict((Ok_ <> 0) And (N = NCandy), IStr(N) + ' bonbons de valeur croissante :' + S);
  { ----- vie en prime ----- }
  Score := 9990; Lives := 3; ExtraDone := 0;
  PlaceHero(2, 5, 3);
  HeroSteps(6);
  V0 := Lives;
  AddScore(10000);
  Verdict((V0 = 4) And (Lives = 4) And (ExtraDone = 1), 'vie en prime a 10 000 points, une seule fois (vies ' + IStr(Lives) + ')');
  { ----- mort ----- }
  Invuln := 0;
  ResetActors; GhostsAway; State := S_PLAY; Lives := 2;
  GX[0] := HX; GY[0] := HY;
  CheckHit;
  Ok_ := Ord((State = S_DYING) And (Lives = 1));
  For K := 1 To 110 Do GameStep;
  Verdict((Ok_ <> 0) And (State = S_READY) And (HX = StartC * TU + 128), 'attrape : une vie de moins, le glouton repart');
  For K := 1 To 60 Do GameStep;
  GhostsAway; GX[1] := HX; GY[1] := HY;
  CheckHit;
  For K := 1 To 110 Do GameStep;
  Verdict((State = S_OVER) And (Lives = 0), 'derniere vie perdue : partie terminee');
  { ----- niveau suivant ----- }
  Level := 1; LevelsDone := 0; Lives := 3; Score := 0;
  LoadMaze(0); ResetActors; GhostsAway; State := S_PLAY; Invuln := 1;
  For K := 0 To NCell - 1 Do Dot[K] := 0;
  Dot[StartR * MW + StartC - 1] := 1; NDots := 1;
  F1 := HeroSpd; F3 := GhostBase;
  HeroSteps(10);
  Ok_ := Ord(State = S_CLEAR);
  St := 0;
  While (State <> S_READY) And (St < 400) Do
  Begin
    GameStep; Inc(St);
  End;
  Verdict((Ok_ <> 0) And (State = S_READY) And (Level = 2) And (LevelsDone = 1) And (NDots = TotDots) And (NDots > 200),
          'toutes les pastilles mangees : clignotement, bandeau, niveau 2 (' + IStr(St) + ' pas)');
  Verdict((HeroSpd > F1) And (GhostBase > F3), 'niveau 2 plus rapide : glouton ' + IStr(F1) + ' -> ' + IStr(HeroSpd) +
          ', poursuivants ' + IStr(F3) + ' -> ' + IStr(GhostBase));
  Level := 9;
  Verdict(GhostBase > HeroSpd, 'niveau 9 : poursuivants (' + IStr(GhostBase) + ') plus rapides que le glouton (' +
          IStr(HeroSpd) + ')');
  { ----- sortie de la maison ----- }
  Level := 1; LoadMaze(0); ResetActors; State := S_PLAY; Invuln := 1;
  St := 0;
  While (St < 900) And ((GMode[1] = G_HOUSE) Or (GMode[2] = G_HOUSE) Or (GMode[3] = G_HOUSE) Or
        (GMode[1] = G_LEAVE) Or (GMode[2] = G_LEAVE) Or (GMode[3] = G_LEAVE)) Do
  Begin
    Inc(LifeT);
    ReleaseGhosts;
    For G := 0 To 3 Do StepGhost(G);
    Inc(St);
  End;
  Verdict(St < 900, 'les trois poursuivants sortent de la maison (' + IStr(St) + ' pas)');
  Invuln := 0;
  { ----- GAMERS.DLL ----- }
  GmLoad;
  If GmMod = 0 Then Log('  (GAMERS.DLL absente : essais de la DLL sautes)')
  Else
  Begin
    TestMode := 0;
    N := ProcOf(GmMod, 'GmTrophies');
    Tr0 := DllCall(N, 2, 0, 0, 0);
    Gm0 := GmBest;
    AutoAll := 0; Diff := 1;
    NewGame;
    Verdict(GmId >= 0, 'GmGameStart : identifiant ' + IStr(GmId) + ' (joueur ' + PlayerNm + ')');
    LevelsDone := 4; Score := Gm0 + 12345; Lives := 1; State := S_PLAY; GameMs := 100000;
    GhostsAway; GX[2] := HX; GY[2] := HY;
    CheckHit;
    For K := 1 To 110 Do GameStep;
    Verdict((State = S_OVER) And (Medal = 2), 'partie finie apres 4 niveaux : trophee ' + MedalName(Medal));
    Verdict(DllCall(N, 2, 0, 0, 0) = Tr0 + 1, 'GmAward : un trophee d''argent de plus (' + IStr(DllCall(N, 2, 0, 0, 0)) + ')');
    Verdict(GmBest >= Gm0 + 12345, 'GmGameEnd : meilleur pointage ' + IStr(GmBest));
    TestMode := 1;
  End;
  { ----- parties jouees par l'ordinateur ----- }
  Wins := 0; MaxDone := 0; Wall := 0;
  For K := 1 To 2 Do
  Begin
    Seed := 1000 + K * 37; Diff := 0; AutoAll := 1;
    NewGame;
    St := 0;
    While (St < 40000) And (State <> S_OVER) Do
    Begin
      GameStep;
      Inc(St);
      For G := 0 To 3 Do
        If (GMode[G] = G_ACTIVE) And ((Cell[(GY[G] Div TU) * MW + WrapC(GX[G] Div TU)] And CL_WALL) <> 0) Then Inc(Wall);
      If (Cell[(HY Div TU) * MW + WrapC(HX Div TU)] And (CL_WALL Or CL_HOUSE Or CL_DOOR)) <> 0 Then Inc(Wall);
    End;
    If LevelsDone >= 1 Then Inc(Wins);
    MaxDone := MaxI(MaxDone, LevelsDone);
    Log('    partie ' + IStr(K) + ' (Facile, ordinateur) : ' + IStr(St) + ' pas, niveau ' + IStr(Level) + ', ' +
        IStr(LevelsDone) + ' niveau(x) reussi(s), pointage ' + IStr(Score) + ', poursuivants manges ' + IStr(GhostsEaten) +
        ', bonbons ' + IStr(CandiesEaten) + ', vies ' + IStr(Lives));
  End;
  AutoAll := 0;
  Verdict(Wall = 0, 'personne n''entre jamais dans un mur (' + IStr(Wall) + ')');
  Verdict(Wins >= 1, 'l''ordinateur reussit au moins un niveau (' + IStr(Wins) + '/2 parties, au mieux ' + IStr(MaxDone) +
          ' niveaux)');
  Log('PCMAN /TEST : ' + IStr(TOk) + ' bons, ' + IStr(TBad) + ' echecs.');
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MWd(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Procedure MSubBegin;
Begin
  MStk[MDepth] := MenuLen; MCnt[MDepth] := 0;
  Inc(MDepth);
  MWd(0); MWd(0); MWd(0);
End;

Procedure MSubEnd;
Var H : LongInt;
Begin
  Dec(MDepth);
  H := MStk[MDepth];
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, MCnt[MDepth]);
End;

Procedure MAdd(Style_, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  If MDepth > 0 Then Inc(MCnt[MDepth - 1]);
  MWd(Style_); MWd(Attr); MWd(Id);
  If (Style_ And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure MSep;
Begin
  MAdd(MIS_SEPARATOR, 0, 0, '');
End;

Procedure BuildMenu;
Var Dis, K : LongInt;
Begin
  MenuLen := 0; MDepth := 0;
  MSubBegin;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  MSubBegin;
  MAdd(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + #9 + 'F2');
  MSep;
  MAdd(MIS_TEXT, 0, CM_PAUSE, 'P~ause' + #9 + 'P');
  MSep;
  MAdd(MIS_TEXT, 0, CM_STATS, '~Statistiques de jeu...');
  MSep;
  MAdd(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MSubEnd;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MSubBegin;
  MAdd(MIS_TEXT, 0, CM_EASY, '~Facile');
  MAdd(MIS_TEXT, 0, CM_NORMAL, '~Normal');
  MAdd(MIS_TEXT, 0, CM_HARD, '~Difficile');
  MSep;
  MAdd(MIS_TEXT, 0, CM_SPD0, 'Jeu ~lent');
  MAdd(MIS_TEXT, 0, CM_SPD1, 'Jeu n~ormal');
  MAdd(MIS_TEXT, 0, CM_SPD2, 'Jeu ~rapide');
  MSep;
  MAdd(MIS_TEXT, 0, CM_SOUND, '~Son');
  MAdd(MIS_TEXT, 0, CM_DEMO, 'D' + #130 + 'mons~tration');
  MSubEnd;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  MSubBegin;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MAdd(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MAdd(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MSep;
  For K := 0 To 3 Do MAdd(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MSep;
  MAdd(MIS_TEXT, 0, CM_PADINFO, #144 + 'tat de la ~manette...');
  MSubEnd;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  MSubBegin;
  MAdd(MIS_TEXT, 0, CM_RULES, '~R' + #138 + 'gles du jeu' + #9 + 'F1');
  MAdd(MIS_TEXT, 0, CM_LEGEND, '~L' + #130 + 'gende' + #9 + 'F3');
  MAdd(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MSep;
  MAdd(MIS_TEXT, 0, CM_ABOUT, '~A propos de Croque-Bonbons');
  MSubEnd;
  MSubEnd;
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

Var
  Flg, Sw, Sh, FrW, FrH, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '-'; PlayerNm := '';
  Client := 0; Frame := 0; Frm := 0; Invuln := 0; DotSnd := 0; PopG := -1; SimOn := 0; AiLast := -1;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Modal := 0; Paused := 0; AutoAll := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; Speed := 1; Best := 0; Diff := 1;
  MdmFn := 0; FontH := 0; State := S_TITLE; StT := 0; GmId := -1; GmMod := 0; FnGmStart := 0; FnGmEnd := 0;
  FnGmAward := 0; FnGmBest := 0; FnGmPlayer := 0; Reported := 1; MsgT := 0; PanelDirty := 1;
  PadOk := 0; GpMod := 0; PadUse := 0; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0; RumbleT := 0;
  Level := 1; Score := 0; Lives := 3; LevelsDone := 0; GameMs := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
  End;
  If TestMode <> 0 Then
  Begin
    SoundOn := 0;
    RunTests;
    Halt(0);
  End;
  GmLoad;
  PadUse := 1;
  PadLoad;
  If PadOk = 0 Then PadUse := 0;
  MakeSounds;
  MdmInit;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitPal;
  LoadMaze(0);
  BuildBack;
  ResetActors;
  If GmMod <> 0 Then Best := GmBest;
  Dummy := WinRegisterClass(Hab, Z('PCMAN'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('PCMAN'), Z2('Croque-Bonbons'), 0, 0, 0,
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
  If AutoAll <> 0 Then NewGame
  Else SetMsg('Croque-Bonbons : Entr' + #130 + 'e ou F2 pour jouer ; F1 : r' + #138 + 'gles ; F3 : l' + #130 + 'gende.');
  SetMarks;
  LastMs := NowMs; AccMs := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 20);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := DllCall(FnClose, 0, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
