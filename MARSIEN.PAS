{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: MARSIEN - Les bulles du marsien, jeu de plates-formes a bulles
                pour le Presentation Manager d'OS2-Zero (dossier Jeux du bureau).
}

Program MARSIEN;

{$R-,S-,I-}

{ Compilation : OS2PC MARSIEN.PAS   (produit MARSIEN.EXE)

  Jeu de plates-formes du genre "a bulles", realisation originale d'OS2-Zero :
  un petit marsien vert, tres faible, explore un immeuble ou rodent des
  robots, des gelees sauteuses et des drones. Sa seule arme : des bulles.
  Une bulle lancee qui touche un ennemi l'emprisonne ; les bulles flottent
  ensuite d'elles-memes vers la soucoupe volante posee sur le toit, par la
  trappe du toit, et chaque ennemi prisonnier est aspire dans le vaisseau
  (1 000 points) ; la soucoupe lache alors un bonus (cristal, boulon,
  etoile). Un ennemi qui touche le marsien lui coute une vie.

  A chaque niveau, on voit la soucoupe atterrir sur le toit de l'immeuble ;
  quand tous les ennemis sont dans le vaisseau, elle redecolle. Cinq
  niveaux (le hall d'entree, les bureaux, la cage d'escalier, le grand
  atelier, le toit-terrasse), originaux. Apres une minute, les ennemis
  se fachent (rouges, plus rapides). Trois vies, une de plus a 30 000
  points.

  Regles de mouvement : le marsien court, saute a travers les plates-formes
  par-dessous et retombe dessus ; les murs et le toit l'arretent. Les
  robots marchent et sautent vers lui, les gelees sautillent, les drones
  volent en diagonale et traversent les plates-formes.

  Fenetre de Presentation Manager avec menus et apparence d'OS/2 : le
  tableau de 32 x 22 cases de 16 points (ciel etoile et soucoupe en haut,
  immeuble dessous ; seules les cases qui changent sont recopiees par
  GpiDrawBits), bande d'etat (score, record, vies, niveau), barre d'etat.

  Clavier : fleches gauche et droite (courir), haut ou Z (sauter), Espace
  ou X (bulle), P ou Echap (pause), F2 (nouvelle partie), F1 (regles).
  Le Presentation Manager n'envoie pas le relachement des touches : une
  fleche reste enfoncee tant que la repetition du clavier arrive.
  Parametres : /SEED:n ; /NIVEAU:n ; /AUTO (demonstration) ; /NOSOUND ;
  /NOMUSIC (sans la musique) ;
  /TEST (niveaux, sauts et plates-formes, bulle et capture, soucoupe et
  bonus, contact, les 5 niveaux joues par l'ordinateur ; resultats sur le
  port serie COM1).

  Musique (Options -> Musique, coche ; /NOMUSIC) : une musique d'ambiance
  originale, lente et mysterieuse dans le genre des series de science-
  fiction et d'enquetes sur les ovnis : arpeges de piano electrique en
  re mineur (Re m, Si b, Sol m, La sus4 -> La, Mi b), nappe grave qui
  respire, melodie sifflee (sinus avec vibrato et glissando), cloche aux
  partiels inharmoniques au debut des phrases, vent qui enfle dans
  l'introduction et la coda, et un echo stereo a la croche pointee (la
  tonalite, les accords et la melodie sont propres au jeu). 24 mesures,
  environ 55 s, jouees en boucle. Le son est un flux de MDM.DLL
  (MDMSTREAM, MDMFEED) fabrique a 11 025 Hz et joue a 44 100 Hz, 16 bits,
  stereo : a chaque tic de la minuterie, le jeu ecrit 0,22 s d'avance
  dans un anneau de 8192 echantillons, en melangeant la musique et le
  bruitage en cours (MDM ne joue qu'un son a la fois). Le flux s'arrete
  quand une autre fenetre est active (les autres programmes retrouvent
  la carte son) et reprend au retour ; sans MDMSTREAM, les bruitages
  sont joues comme avant par MDMPLAY, sans musique. Son et Musique se
  cochent separement ; /NOSOUND coupe les deux.

  Manette de jeu (menu Manette) : GAMEPAD.DLL est chargee au demarrage
  par DosLoadModule et ses fonctions sont cherchees par nom
  (DosQueryProcAddr : GpOpen, GpClose, GpCount, GpPoll, GpInfo, GpRumble,
  GpHostCount), puis appelees par GpCall (adresse dans un registre, comme
  MdmPlay plus bas et au Casse-Brique). Sans la DLL, ou sans manette
  branchee, le jeu se joue comme avant au clavier (le menu Manette est
  alors grise, sauf "Etat de la manette..."). GpOpen est appele une fois,
  GpPoll a chaque tic de la minuterie (WM_TIMER, 30 ms) quand le jeu
  tourne (pas pendant un menu ou une boite de message) et GpClose en
  sortant. Commandes : stick gauche (zone morte) ou croix gauche et
  droite : courir ; A ou croix haut : sauter ; B ou X : souffler une
  bulle (tenus, ils agissent comme une touche qui se repete) ; Menu
  (Start) : pause ; Affichage (View/Back) : nouvelle partie, confirmee
  dans le jeu par A (B ou Menu : non) si une partie est en cours.
  Pendant la demonstration, A, B, X, Menu ou Affichage l'arretent (comme
  une touche). La course n'est pas analogique : pas de reglage de
  sensibilite. Vibrations : toute petite quand un ennemi est pris dans une
  bulle, petite quand il est aspire dans la soucoupe ou quand le niveau
  est termine, forte quand le marsien perd une vie, plus longue quand la
  partie est perdue (aucune pendant la demonstration). Une manette
  debranchee pendant la partie la met en pause avec un message ;
  rebranchee, Menu, A ou P reprend. Reglages (en memoire) : utiliser la
  manette, vibrations, manette 1 a 4. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_F1 = $20;
  VK_F2 = $21; VK_PAUSE = $0D;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_PAUSE = 102; CM_QUIT = 103;
  CM_SPD0 = 201; CM_SPD1 = 202; CM_SPD2 = 203; CM_SOUND = 204; CM_DEMO = 205; CM_MUSIC = 206;
  CM_RULES = 301; CM_ABOUT = 302; CM_KEYS = 303;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402;
  CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, zone morte du stick }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_VIEW = $40; GB_MENU = $80; GB_UP = $800; GB_LEFT = $2000;
  GB_RIGHT = $4000;
  GP_DZ = 8000;

  TS = 16; MW = 32; MH = 22; NCell = MW * MH;
  FW = MW * TS; FH = MH * TS;
  BW = 512; BH = 376; OX = 8; OY = 8;
  CWant = 528; CHWant = 412;
  MaxEn = 12; MaxBub = 10; MaxIt = 8;
  { cases }
  T_EMPTY = 0; T_PLAT = 1; T_WALL = 2;
  { etats }
  S_LAND = 0; S_READY = 1; S_PLAY = 2; S_CLEAR = 3; S_TAKEOFF = 4; S_OVER = 5; S_WIN = 6;
  { sortes d'ennemis }
  E_ROBOT = 0; E_BLOB = 1; E_DRONE = 2;
  { soucoupe : centre, hauteur posee (bas de la coque sur le toit) }
  UfoX = 256; UfoLandY = 46; HatchY = 52;
  F16 = 16;

  C_SKY = 0; C_SKY2 = 1; C_STAR = 2; C_WALL = 3; C_WALL2 = 4; C_WALL3 = 5; C_PLAT = 6; C_PLAT2 = 7; C_PLAT3 = 8;
  C_BLACK = 9; C_WHITE = 10; C_GREEN = 11; C_GREEN2 = 12; C_ANT = 13; C_SILVER = 14; C_SILVER2 = 15; C_RED = 16;
  C_PURPLE = 17; C_PURPLE2 = 18; C_CYAN = 19; C_BLADE = 20; C_BUB = 21; C_BUB2 = 22; C_BUB3 = 23; C_UFO = 24;
  C_UFO2 = 25; C_UFO3 = 26; C_DOME = 27; C_DOME2 = 28; C_LIGHT1 = 29; C_LIGHT2 = 30; C_LIGHT3 = 31; C_BEAM = 32;
  C_GOLD = 33; C_GOLD2 = 34; C_BAR = 35; C_BAR2 = 36; C_TEXT = 37; C_YEL = 38; C_DIM = 39; C_MOON = 40;
  C_ANGRY = 41; C_ANGRY2 = 42; C_SHADOW = 43; C_HATCH = 44; C_GREEN3 = 45;
  SndRate = 11025;
  { flux : sons fabriques a 11 025 Hz, joues a 44 100 Hz, 16 bits, stereo }
  OutRate = 44100;
  RingS = 8192;                   { anneau : 8192 echantillons (0,74 s) }
  RingBytes = RingS * 16;         { 4 trames de 4 octets par echantillon }
  SndLead = 2400;                 { avance ecrite a chaque tic : 0,22 s }
  SndSlack = 400;                 { avance toleree en plus (36 ms) }
  { musique : une croche = 3150 echantillons (105 a la noire) }
  MStep = 3150;
  NBar = 24;
  DlyLen = 4725;                  { echo a la croche pointee }
  { accords des 24 mesures : fondamentale (MIDI, octave des arpeges) et
    sorte (0 mineur, 1 majeur, 2 quarte suspendue) }
  BarRoot : Array[0..NBar - 1] Of LongInt = (
    62, 62, 58, 57,                                    { introduction }
    62, 62, 58, 58, 55, 55, 57, 57, 62, 62, 58, 55, 63, 63, 57, 57,
    55, 63, 57, 57);                                   { coda }
  BarKind : Array[0..NBar - 1] Of LongInt = (
    0, 0, 1, 2,
    0, 0, 1, 1, 0, 0, 2, 1, 0, 0, 1, 0, 1, 1, 2, 1,
    0, 1, 2, 1);
  { ordre des notes de l'arpege : 0 fondamentale, 1 tierce, 2 quinte,
    3 neuvieme, 4 octave }
  ArpOrd : Array[0..7] Of LongInt = (0, 2, 1, 2, 3, 2, 1, 4);
  { melodie sifflee des 16 mesures du theme (croches) : note MIDI,
    0 = tenue, -1 = silence }
  LeadT : Array[0..127] Of LongInt = (
    69, 0, 0, 0, 0, 0, 74, 0,      0, 0, 0, 72, 0, 69, 0, 0,
    70, 0, 0, 0, 0, 0, 0, 0,       0, 0, 0, 0, 69, 0, 65, 0,
    67, 0, 0, 0, 0, 0, 70, 0,      0, 0, 69, 0, 67, 0, 65, 0,
    64, 0, 0, 0, 0, 0, 0, 0,       0, 0, 0, 0, -1, -1, -1, -1,
    74, 0, 0, 0, 0, 0, 77, 0,      0, 0, 76, 0, 74, 0, 0, 0,
    72, 0, 0, 0, 70, 0, 0, 0,      69, 0, 0, 0, 67, 0, 0, 0,
    70, 0, 0, 0, 0, 0, 0, 0,       0, 0, 0, 0, 67, 0, 0, 0,
    73, 0, 0, 0, 0, 0, 0, 0,       0, 0, 0, 0, 0, 0, -1, -1);
  NLev = 5;
  LevName : Array[0..4] Of String[24] = (
    'Le hall d''entr'#130'e',
    'Les bureaux',
    'La cage d''escalier',
    'Le grand atelier',
    'Le toit-terrasse');
  LevRow : Array[0..109] Of String[32] = (
    { 1 }
    '                                ',
    '                                ',
    '                                ',
    'WWWWWWWWWWWWWW    WWWWWWWWWWWWWW',
    'WW                            WW',
    'WW                            WW',
    'WW        ############        WW',
    'WW                            WW',
    'WW    b                  b    WW',
    'WW##########        ##########WW',
    'WW                            WW',
    'WW                            WW',
    'WW             r              WW',
    'WW    ####################    WW',
    'WW                            WW',
    'WW                            WW',
    'WW      r               r     WW',
    'WW########            ########WW',
    'WW                            WW',
    'WW                            WW',
    'WW  P                         WW',
    'WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW',
    { 2 }
    '                                ',
    '                                ',
    '                                ',
    'WWWWWWWWWWWWWW    WWWWWWWWWWWWWW',
    'WW                            WW',
    'WW             v              WW',
    'WW         ##########         WW',
    'WW######                ######WW',
    'WW                            WW',
    'WW                            WW',
    'WW   b       ######       b   WW',
    'WW  ######            ######  WW',
    'WW                            WW',
    'WW             b              WW',
    'WW        ############        WW',
    'WW#####                  #####WW',
    'WW                            WW',
    'WW      r              r      WW',
    'WW  ##########    ##########  WW',
    'WW                            WW',
    'WW  P                         WW',
    'WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW',
    { 3 }
    '                                ',
    '                                ',
    '                                ',
    'WWWWWWWWWWWWWW    WWWWWWWWWWWWWW',
    'WW                            WW',
    'WW  ######                    WW',
    'WW             v              WW',
    'WW                            WW',
    'WW      v   ###########       WW',
    'WW#######                 r   WW',
    'WW                      ######WW',
    'WW                     b      WW',
    'WW   #######         ######   WW',
    'WW               b            WW',
    'WW             ######         WW',
    'WW####                        WW',
    'WW       ######               WW',
    'WW   r                    r   WW',
    'WW#######              #######WW',
    'WW                            WW',
    'WW  P                         WW',
    'WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW',
    { 4 }
    '                                ',
    '                                ',
    '                                ',
    'WWWWWWWWWWWWWW    WWWWWWWWWWWWWW',
    'WW                            WW',
    'WW       r                    WW',
    'WW    ########    ########    WW',
    'WW                            WW',
    'WW   b                    b   WW',
    'WW#########          #########WW',
    'WW                            WW',
    'WW             v              WW',
    'WW    ####################    WW',
    'WW                            WW',
    'WW   r                    r   WW',
    'WW#########          #########WW',
    'WW                            WW',
    'WW        b         b         WW',
    'WW    ####################    WW',
    'WW                            WW',
    'WW  P                         WW',
    'WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW',
    { 5 }
    '                                ',
    '                                ',
    '                                ',
    'WWWWWWWWWWWWWW    WWWWWWWWWWWWWW',
    'WW                            WW',
    'WW  b                     b   WW',
    'WW #####     ######     ##### WW',
    'WW                            WW',
    'WW             v              WW',
    'WW     ######      ######     WW',
    'WW                            WW',
    'WW             b              WW',
    'WW#####      ######      #####WW',
    'WW                            WW',
    'WW       v           v        WW',
    'WW     ######      ######     WW',
    'WW                            WW',
    'WW   r         b          r   WW',
    'WW #####    ########    ##### WW',
    'WW                            WW',
    'WW  P                         WW',
    'WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW');
  { dessins 16 x 16 : m0 m1 m2 r0 r1 b0 b1 v0 v1 }
  SprRow : Array[0..143] Of String[16] = (
    '...o........o...',
    '....k......k....',
    '.....k....k.....',
    '....kkkkkkkk....',
    '...kgggggggggk..',
    '..kggwwkggwwkgk.',
    '..kggwkkggwkkgk.',
    '..kgggkkgggkkgk.',
    '..kgggggggggggk.',
    '...kgggggdggggk.',
    '....kkgggggkkk..',
    '.....kgggggk....',
    '....kggkggkgg...',
    '....k.kgggk.....',
    '.....kgk.kgk....',
    '....kkk...kkk...',
    '...o........o...',
    '....k......k....',
    '.....k....k.....',
    '....kkkkkkkk....',
    '...kgggggggggk..',
    '..kggwwkggwwkgk.',
    '..kggwkkggwkkgk.',
    '..kgggkkgggkkgk.',
    '..kgggggggggggk.',
    '...kgggggdggggk.',
    '....kkgggggkkk..',
    '.....kgggggk....',
    '...gkgggggkgk...',
    '.....kgggkk.....',
    '....kgk..kgk....',
    '...kkk....kkk...',
    '...o........o...',
    '....k......k....',
    '.....k....k.....',
    '....kkkkkkkk....',
    '...kgggggggggk..',
    '..kggwwkggwwkgk.',
    '..kggwkkggwkkgk.',
    '..kgggkkgggkkgk.',
    '..kgggggggggggk.',
    '...kgggggdggggk.',
    '....kkgggggkkk..',
    '..gk.kgggggk.kg.',
    '...gkgggggggkg..',
    '.....kgggggk....',
    '.....kgkkgkk....',
    '......kk..kk....',
    '......kkkk......',
    '.......kk.......',
    '...kkkkkkkkkk...',
    '..kssssssssssk..',
    '..kssrrssssssk..',
    '..kssrrssssssk..',
    '..kssssssssssk..',
    '..kSSSSSSSSSSk..',
    '...kkkkkkkkkk...',
    '....kssssssk....',
    '..kkkssssssk....',
    '....kssssssk....',
    '....kSSSSSSk....',
    '....kk....kk....',
    '...kok....kok...',
    '...kkk....kkk...',
    '......kkkk......',
    '.......kk.......',
    '...kkkkkkkkkk...',
    '..kssssssssssk..',
    '..kssrrssssssk..',
    '..kssrrssssssk..',
    '..kssssssssssk..',
    '..kSSSSSSSSSSk..',
    '...kkkkkkkkkk...',
    '....kssssssk....',
    '....kssssssk....',
    '....kssssssk.kk.',
    '....kSSSSSSkk...',
    '....kk....kk....',
    '..kok......kok..',
    '..kkk......kkk..',
    '................',
    '................',
    '................',
    '................',
    '.....kkkkkk.....',
    '...kkppppppkk...',
    '..kppppppppppk..',
    '..kppwkppwkppk..',
    '.kpppkkppkkpppk.',
    '.kpppppppppppPk.',
    '.kppppkkkppppPk.',
    '.kpppppppppppPk.',
    '..kPPpppppppPk..',
    '..kPPPPPPPPPPk..',
    '...kkkkkkkkkk...',
    '................',
    '................',
    '................',
    '................',
    '................',
    '................',
    '....kkkkkkkk....',
    '..kkppppppppkk..',
    '.kppppwkppwkppk.',
    '.kpppppkkppkkpk.',
    'kpppppppppppppPk',
    'kppppppkkkpppPPk',
    'kppppppppppppPPk',
    '.kPPPpppppppPPk.',
    '.kPPPPPPPPPPPPk.',
    '..kkkkkkkkkkkk..',
    '................',
    '................',
    'kk...........kk.',
    'kbk.........kbk.',
    '.kbk..kkk..kbk..',
    '..kbkkcccckbk...',
    '...kccccccck....',
    '..kccwkccwkcck..',
    '..kcckkcckkcck..',
    '..kccccccccccck.',
    '...kcccrrcccck..',
    '....kccccccck...',
    '.....kkkkkkk....',
    '......k...k.....',
    '.....k.....k....',
    '................',
    '................',
    '................',
    '................',
    '................',
    '......kkk.......',
    'kkkkkkccckkkkkk.',
    'kbbbkcccccckbbbk',
    '.kkkccwkccwkckk.',
    '...kcckkcckkck..',
    '...kccccccccck..',
    '...kcccrrcccck..',
    '....kccccccck...',
    '.....kkkkkkk....',
    '......k...k.....',
    '.....k.....k....',
    '................',
    '................');

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Back : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Tile, Dirty : Array[0..NCell - 1] Of LongInt;
  Level, StartX, StartY : LongInt;
  { le marsien (positions en 1/16 de point ; Y = les pieds) }
  PX, PY, PVX, PVY, POnGround, PFace, PAnim, PInv, PDead, PFireCD, PJumpCD : LongInt;
  { ennemis }
  ENum, EK, EX, EY, EVX, EVY, EOn, EGround, EFace, EAnim, ETimer, EAngry : Array[0..MaxEn - 1] Of LongInt;
  NEn, LeftEn : LongInt;
  { bulles : BEn = ennemi prisonnier (-1 : vide), BT : age }
  BOn, BX, BY, BVX, BT, BEn : Array[0..MaxBub - 1] Of LongInt;
  { bonus }
  IOn, IX, IY, IVY, IK, IT : Array[0..MaxIt - 1] Of LongInt;
  { soucoupe }
  UfoY, UfoBeam : LongInt;
  { partie }
  State, StT, LvT, Score, Best, Lives, NextLife, Speed, AutoAll, SoundOn, TestMode, Seed, Tick, Paused : LongInt;
  Modal, MenuUp, MenuStale, WasActive, LastMs, AccMs, BackDirty, AllDirty, InfoDirty, Frm, GodMode, Hurry : LongInt;
  Captured, Beamed : LongInt;
  KeyT : Array[0..1] Of LongInt;
  JumpReq, FireReq, InL, InR, InJump, InFire, FireT : LongInt;
  OldBX1, OldBY1, OldBX2, OldBY2 : LongInt;
  Msg, LastMsg, Banner, Banner2 : String;
  SndBuf : Array[0..29999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..15] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn : LongInt;
  MusicOn, FnStream, FnFeed, FnStop : LongInt;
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
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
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

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

{ montant avec espaces entre les milliers : 5 000 000 }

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

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx : LongInt;
  PadConn, PadPrev, PadPend, PadAsk, RumbleT, RumbleBig : LongInt;
  PadL, PadR, PadJ, PadF : LongInt;    { commandes tenues (lues par ReadControls) }
  PadIgn : LongInt;                    { boutons deja servis (reprise...) : ignores jusqu'au relachement }
  PadB1, PadB2 : String;               { bandeau de la pause (manette), sinon PAUSE }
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

{ vibration de T tics (30 ms) ; une petite (Big = 0) n'interrompt pas une
  grande ; aucune pendant la demonstration }
Procedure PadRumble(L, R, T, Big : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (AutoAll <> 0) Then Exit;
  If (RumbleT > 0) And (RumbleBig <> 0) And (Big = 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T; RumbleBig := Big;
End;

{ avant une boite de message : son ecrit d'avance (plus bas) }
Procedure SndAhead; Forward;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  SndAhead;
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
  SndAhead;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
End;
Procedure SetPal(I, C : LongInt);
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

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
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

Procedure FbMid(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  FbText(Cx - Length(S) * 4, Y, S, C, 1);
End;

{ chiffres etroits (colonnes 1 a 6 de la police, 7 points par chiffre) centres en Cx }
Procedure FbNarrow(Cx, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B, X : LongInt;
Begin
  If FontH = 0 Then Exit;
  X := Cx - (Length(S) * 7 - 1) Div 2;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 1 To 6 Do
        If (B And ($80 Shr K)) <> 0 Then Pix(X + (I - 1) * 7 + K - 1, Y + R, C);
    End;
End;

Procedure MdmInit;
Var H : LongInt; Fail : Array[0..63] Of Byte;
Begin
  MdmFn := 0; H := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  If DosQueryProcAddr(H, 0, Z('MDMPLAY'), LongInt(@MdmFn)) <> 0 Then MdmFn := 0;
  If DosQueryProcAddr(H, 0, Z('MDMSTREAM'), LongInt(@FnStream)) <> 0 Then FnStream := 0;
  If DosQueryProcAddr(H, 0, Z('MDMFEED'), LongInt(@FnFeed)) <> 0 Then FnFeed := 0;
  If DosQueryProcAddr(H, 0, Z('MDMSTOP'), LongInt(@FnStop)) <> 0 Then FnStop := 0;
  If FnFeed = 0 Then FnStream := 0;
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

{ ==================================================================== }
{ Flux de MDM.DLL : musique + bruitage melanges a chaque tic            }
{ ==================================================================== }

Var
  StreamOn, Fed, SndT0, StrRetry, LastL, LastR : LongInt;
  SRing : Array[0..RingBytes - 1] Of Byte;
  { bruitage en cours dans le flux }
  FxPos, FxEnd, FxPri : LongInt;
  { musique }
  SinT : Array[0..1023] Of LongInt;
  PInc : Array[0..127] Of LongInt;
  Dly : Array[0..8191] Of LongInt;
  MSmp, MStepN, DlyPos : LongInt;
  LPh, LPh2, LInc, LTgt, LEnv, LOn, LVib : LongInt;
  APh, AInc, AEnv : Array[0..1] Of LongInt;
  AVoice : LongInt;
  P1, P2, P3, PI1, PI3, PTg1, PTg3, PLfo : LongInt;
  BPh, BPh2, BInc, BEnv : LongInt;
  WSeed, WLp, WLp2 : LongInt;

{ appel d'une fonction de MDM.DLL par son adresse (cinq parametres au
  plus ; ceux en trop sont ignores) }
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

{ compteur de millisecondes du systeme (QSV_MS_COUNT) }
Function NowMs : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  NowMs := T;
End;

{ tables : sinus (amplitude 1024 sur 1024 pas) et pas de phase de chaque
  note MIDI (phase sur 26 bits : 1024 pas de 65536) }
Procedure MusInit;
Var K : LongInt; F : Real;
Begin
  For K := 0 To 1023 Do SinT[K] := Round(Sin(K * 6.2831853 / 1024.0) * 1024.0);
  For K := 0 To 127 Do
  Begin
    F := 440.0 * Exp((K - 69) / 12.0 * 0.69314718);
    If F > 4000.0 Then F := 4000.0;
    PInc[K] := Round(F * 67108864.0 / SndRate);
  End;
  For K := 0 To 8191 Do Dly[K] := 0;
  MSmp := 0; MStepN := 0; DlyPos := 0;
  LPh := 0; LPh2 := 0; LInc := 0; LTgt := 0; LEnv := 0; LOn := 0; LVib := 0;
  For K := 0 To 1 Do
  Begin
    APh[K] := 0; AInc[K] := 0; AEnv[K] := 0;
  End;
  AVoice := 0;
  P1 := 0; P2 := 0; P3 := 0; PI1 := PInc[38]; PI3 := PInc[45]; PTg1 := PI1; PTg3 := PI3; PLfo := 0;
  BPh := 0; BPh2 := 0; BInc := 0; BEnv := 0;
  WSeed := 777; WLp := 0; WLp2 := 0;
End;

{ debut d'une croche : arpege, melodie, nappe, cloche }
Procedure MusStep;
Var Bar, St, Rt, Third, Off, N, Ld : LongInt;
Begin
  Bar := (MStepN Div 8) Mod NBar;
  St := MStepN Mod 8;
  Rt := BarRoot[Bar];
  Case BarKind[Bar] Of
    1 : Third := 4;
    2 : Third := 5;
  Else
    Third := 3;
  End;
  Case ArpOrd[St] Of
    1 : Off := Third;
    2 : Off := 7;
    3 : Off := 14;
    4 : Off := 12;
  Else
    Off := 0;
  End;
  { arpege : deux voix qui se relaient (la note precedente s'eteint seule) }
  AVoice := 1 - AVoice;
  APh[AVoice] := 0;
  AInc[AVoice] := PInc[Rt + Off];
  AEnv[AVoice] := 65536;
  { nappe : fondamentale et quinte deux octaves plus bas, glissees }
  If St = 0 Then
  Begin
    PTg1 := PInc[Rt - 24];
    PTg3 := PInc[Rt - 17];
    { cloche au debut des phrases du theme et de la coda }
    If (Bar = 4) Or (Bar = 8) Or (Bar = 12) Or (Bar = 16) Or (Bar = 20) Then
    Begin
      BInc := PInc[Rt + 19];
      BPh := 0; BPh2 := 0; BEnv := 65536;
    End;
  End;
  { melodie (mesures 5 a 20) }
  Ld := -1;
  If (Bar >= 4) And (Bar < 20) Then Ld := LeadT[(Bar - 4) * 8 + St];
  If Ld > 0 Then
  Begin
    N := PInc[Ld];
    If LOn = 0 Then LInc := N;   { attaque apres un silence : sans glissando }
    LTgt := N; LOn := 1; LVib := 0;
  End
  Else If Ld < 0 Then LOn := 0;
  Inc(MStepN);
  If MStepN >= NBar * 8 Then MStepN := 0;
End;

{ un echantillon de musique (environ -48 a 48) ; E : echo rendu (pour la
  stereo) }
Function MusSample(Var E : LongInt) : LongInt;
Var V, D, Bar, Pos, W, Lead, Arp, Pad, Bell, Wind, K, Vi : LongInt;
Begin
  If MSmp = 0 Then MusStep;
  Inc(MSmp);
  If MSmp >= MStep Then MSmp := 0;
  { melodie sifflee : sinus + un peu d'harmonique 2, vibrato qui vient
    apres l'attaque, glissando vers la note visee }
  LInc := LInc + (LTgt - LInc) Div 256;
  If LOn <> 0 Then
  Begin
    If LEnv < 4096 Then LEnv := LEnv + 4;
    If LVib < 1024 Then Inc(LVib);
  End
  Else If LEnv > 0 Then
  Begin
    LEnv := LEnv - 3;
    If LEnv < 0 Then LEnv := 0;
  End;
  Lead := 0;
  If LEnv > 0 Then
  Begin
    { vibrato a 5,5 Hz (pas 511 / 2^20 par echantillon) }
    Vi := SinT[(MStepN * MStep + MSmp) * 511 Div 1024 And 1023];
    D := (LInc Div 1024) * Vi Div 1000 * 8 * LVib Div 1024;
    LPh := (LPh + LInc + D) And $3FFFFFF;
    LPh2 := (LPh2 + 2 * (LInc + D)) And $3FFFFFF;
    Lead := (SinT[LPh Shr 16] + SinT[LPh2 Shr 16] Div 6) * LEnv Div 4096;
  End;
  { arpeges de piano electrique : fondamentale + harmoniques 2 et 3,
    extinction exponentielle }
  Arp := 0;
  For K := 0 To 1 Do
    If AEnv[K] > 64 Then
    Begin
      APh[K] := (APh[K] + AInc[K]) And $3FFFFFF;
      V := SinT[APh[K] Shr 16] + SinT[(APh[K] * 2 And $3FFFFFF) Shr 16] Div 4 +
           SinT[(APh[K] * 3 And $3FFFFFF) Shr 16] Div 10;
      Arp := Arp + V * (AEnv[K] Shr 6) Div 1024;
      AEnv[K] := AEnv[K] - AEnv[K] Shr 11;
    End;
  { nappe grave : deux sinus legerement desaccordes + la quinte, qui
    respire lentement (0,3 Hz) }
  PI1 := PI1 + (PTg1 - PI1) Div 512;
  PI3 := PI3 + (PTg3 - PI3) Div 512;
  P1 := (P1 + PI1) And $3FFFFFF;
  P2 := (P2 + PI1 + PI1 Div 300) And $3FFFFFF;
  P3 := (P3 + PI3) And $3FFFFFF;
  PLfo := (PLfo + 1) And $FFFFF;
  W := 640 + SinT[(PLfo * 28 Div 1024) And 1023] * 3 Div 8;
  Pad := (SinT[P1 Shr 16] + SinT[P2 Shr 16] + SinT[P3 Shr 16] Div 2) * W Div 2048;
  { cloche : partiels 1 et 2,76 }
  Bell := 0;
  If BEnv > 64 Then
  Begin
    BPh := (BPh + BInc) And $3FFFFFF;
    BPh2 := (BPh2 + BInc * 276 Div 100) And $3FFFFFF;
    Bell := (SinT[BPh Shr 16] + SinT[BPh2 Shr 16] Div 2) * (BEnv Shr 6) Div 1024;
    BEnv := BEnv - BEnv Shr 13;
  End;
  { vent : bruit filtre qui enfle (mesures 1 a 2 et 21 a 24) }
  Wind := 0;
  Bar := ((MStepN + NBar * 8 - 1) Mod (NBar * 8)) Div 8;
  Pos := -1;
  If Bar < 2 Then Pos := Bar * MStep * 8 + ((MStepN + NBar * 8 - 1) Mod 8) * MStep + MSmp
  Else If Bar >= 20 Then Pos := (Bar - 20) * MStep * 8 + ((MStepN + NBar * 8 - 1) Mod 8) * MStep + MSmp;
  If Pos >= 0 Then
  Begin
    WSeed := (WSeed * 1103515245 + 12345) And $7FFFFFFF;
    V := ((WSeed Shr 16) And 2047) - 1024;
    WLp := WLp + (V - WLp) Div 12;
    WLp2 := WLp2 + (WLp - WLp2) Div 12;
    { enveloppe en cloche sur 2 mesures (introduction) ou 4 (coda) }
    If Bar < 2 Then K := MStep * 16 Else K := MStep * 32;
    W := SinT[(Pos * 512 Div K) And 1023];
    Wind := WLp2 * 12 * W Div 1024;
  End;
  { echo stereo a la croche pointee sur la melodie et les arpeges }
  D := Dly[(DlyPos + 8192 - DlyLen) And 8191];
  Dly[DlyPos] := Lead + Arp + D Div 2;
  DlyPos := (DlyPos + 1) And 8191;
  E := D * 5 Div 1024;
  MusSample := (Lead * 15 + Arp * 9 + Pad * 7 + Bell * 7 + Wind * 6) Div 1024;
End;

{ fabrique N echantillons a la position Fed de l'anneau }
Procedure Synth(N : LongInt);
Var K, M, E, L, R, Ph, P, A, B : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    M := 0; E := 0;
    If MusicOn <> 0 Then M := MusSample(E);
    If FxPos < FxEnd Then
    Begin
      M := M + (SndBuf[FxPos] - 128);
      Inc(FxPos);
    End;
    { echo a gauche un peu moins fort qu'a droite }
    L := M + E * 3 Div 4;
    R := M + E;
    If L > 127 Then L := 127;
    If L < -127 Then L := -127;
    If R > 127 Then R := 127;
    If R < -127 Then R := -127;
    L := L * 200; R := R * 200;
    P := LongInt(@SRing) + ((Fed + K) Mod RingS) * 16;
    For Ph := 1 To 4 Do
    Begin
      A := LastL + (L - LastL) * Ph Div 4;
      B := LastR + (R - LastR) * Ph Div 4;
      WrW(P, A And $FFFF); WrW(P + 2, B And $FFFF);
      P := P + 4;
    End;
    LastL := L; LastR := R;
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
  If ((SoundOn = 0) And (MusicOn = 0)) Or (TestMode <> 0) Or (FnStream = 0) Then Exit;
  FillChar(SRing, RingBytes, 0); LastL := 0; LastR := 0;
  { un peu de son d'avance avant de lancer le flux }
  Synth(SndLead);
  Fed := SndLead;
  SndT0 := NowMs;
  If DllCall5(FnStream, LongInt(@SRing), RingBytes, OutRate, 16, 2) = 0 Then
  Begin
    StreamOn := 1;
    Dummy := DllCall5(FnFeed, Fed * 16, 0, 0, 0, 0);
  End;
End;

{ a chaque tic : ecrire le son 0,22 s en avance (sur l'horloge, sans
  jamais recouvrir ce qui n'a pas ete joue), comme le Test de conduite.
  Want : le jeu veut du son maintenant (fenetre active, menu ou boite). }
Procedure SndPump(Want : Boolean);
Var Played, Target, N, Lim : LongInt;
Begin
  If FnStream = 0 Then Exit;
  If (Not Want) Or ((SoundOn = 0) And (MusicOn = 0)) Or (TestMode <> 0) Then
  Begin
    SndStop;
    Exit;
  End;
  If StreamOn = 0 Then
  Begin
    { flux arrete (autre fenetre, ou un autre programme a pris la carte) :
      on le relance, au plus une fois par seconde }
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
  Target := (NowMs - SndT0) * (SndRate Div 25) Div 40 + SndLead;
  If Target < Played + SndLead Then
  Begin
    Target := Played + SndLead;
    SndT0 := NowMs - (Target - SndLead) * 40 Div (SndRate Div 25);
  End;
  { ni trop en avance : MDM.DLL rend la position exacte (demande 167),
    l'horloge est recalee si elle devance la position jouee de plus de
    SndSlack (demarrage de la carte, derive), sinon le retard des
    bruitages grandirait }
  Lim := Played + SndLead + SndSlack;
  If Lim > Played + RingS - 256 Then Lim := Played + RingS - 256;
  If Target > Lim Then
  Begin
    Target := Lim;
    SndT0 := NowMs - (Target - SndLead) * 40 Div (SndRate Div 25);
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

{ avant d'ouvrir une boite de message : son ecrit presque un anneau
  d'avance (0,7 s), le temps que la boite se dessine sans que les tics
  arrivent ; les bruitages n'en ont pas besoin pendant la boite }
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
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (SndLen[N] = 0) Then Exit;
  If FnStream <> 0 Then
  Begin
    { dans le flux : un bruitage moins important n'interrompt pas l'autre }
    If (FxPos < FxEnd) And (SndPri[N] < FxPri) Then Exit;
    FxPri := SndPri[N];
    FxPos := SndOfs[N]; FxEnd := FxPos + SndLen[N];
    Exit;
  End;
  If MdmFn = 0 Then Exit;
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
{ Palette, sinus entier                                                 }
{ ==================================================================== }

Const
  C_IN = 46; C_IN2 = 47; C_WIN = 48; C_BEAM2 = 49; C_SKY3 = 50;

Procedure InitPal;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, BW); WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
  SetPal(C_SKY, $060A24); SetPal(C_SKY2, $101C48); SetPal(C_SKY3, $1C2C64); SetPal(C_STAR, $F0F0FF);
  SetPal(C_BLACK, $000000); SetPal(C_WHITE, $FFFFFF);
  SetPal(C_GREEN, $58D040); SetPal(C_GREEN2, $A0F070); SetPal(C_GREEN3, $1C5014); SetPal(C_ANT, $FFE040);
  SetPal(C_SILVER, $B8C0CC); SetPal(C_SILVER2, $788090); SetPal(C_RED, $F03030);
  SetPal(C_PURPLE, $C060E0); SetPal(C_PURPLE2, $7C2CA0); SetPal(C_CYAN, $40D8E8); SetPal(C_BLADE, $D0D0D0);
  SetPal(C_BUB, $90E8FF); SetPal(C_BUB2, $FFFFFF); SetPal(C_BUB3, $3C8CC0);
  SetPal(C_UFO, $A8B0BC); SetPal(C_UFO2, $E0E4EC); SetPal(C_UFO3, $5C6470);
  SetPal(C_DOME, $60C8F0); SetPal(C_DOME2, $C8F0FF);
  SetPal(C_LIGHT1, $FF4040); SetPal(C_LIGHT2, $FFE040); SetPal(C_LIGHT3, $40FF60);
  SetPal(C_BEAM, $A8F0A0); SetPal(C_BEAM2, $60C060);
  SetPal(C_GOLD, $F4C430); SetPal(C_GOLD2, $FFF0A0);
  SetPal(C_BAR, $1C2848); SetPal(C_BAR2, $3C5088); SetPal(C_TEXT, $E0E8FF); SetPal(C_YEL, $FFE060);
  SetPal(C_DIM, $8090C0); SetPal(C_MOON, $F0ECC8); SetPal(C_ANGRY, $FF5040); SetPal(C_ANGRY2, $A02018);
  SetPal(C_SHADOW, $000000); SetPal(C_HATCH, $303848);
End;

{ couleurs de l'immeuble selon le niveau }
Procedure LevelPal(N : LongInt);
Begin
  Case N Of
    0 :
      Begin
        SetPal(C_WALL, $A05038); SetPal(C_WALL2, $D07850); SetPal(C_WALL3, $582818);
        SetPal(C_PLAT, $C89838); SetPal(C_PLAT2, $F0D070); SetPal(C_PLAT3, $6C4C14);
        SetPal(C_IN, $201828); SetPal(C_IN2, $302438); SetPal(C_WIN, $0C1438);
      End;
    1 :
      Begin
        SetPal(C_WALL, $6C7890); SetPal(C_WALL2, $A0ACC4); SetPal(C_WALL3, $343C50);
        SetPal(C_PLAT, $3C8CC8); SetPal(C_PLAT2, $88C8F0); SetPal(C_PLAT3, $1C4064);
        SetPal(C_IN, $141E2C); SetPal(C_IN2, $1E2C40); SetPal(C_WIN, $0A1030);
      End;
    2 :
      Begin
        SetPal(C_WALL, $8C6C50); SetPal(C_WALL2, $BC9C78); SetPal(C_WALL3, $4C3420);
        SetPal(C_PLAT, $C05050); SetPal(C_PLAT2, $F08C80); SetPal(C_PLAT3, $642020);
        SetPal(C_IN, $201A14); SetPal(C_IN2, $30281E); SetPal(C_WIN, $0C1030);
      End;
    3 :
      Begin
        SetPal(C_WALL, $507048); SetPal(C_WALL2, $80A470); SetPal(C_WALL3, $263820);
        SetPal(C_PLAT, $D08830); SetPal(C_PLAT2, $F8C070); SetPal(C_PLAT3, $704010);
        SetPal(C_IN, $141C14); SetPal(C_IN2, $1E2A1E); SetPal(C_WIN, $0A1030);
      End;
  Else
    SetPal(C_WALL, $7C5490); SetPal(C_WALL2, $AC84C0); SetPal(C_WALL3, $3C2448);
    SetPal(C_PLAT, $40A890); SetPal(C_PLAT2, $90E0C8); SetPal(C_PLAT3, $185040);
    SetPal(C_IN, $1C1424); SetPal(C_IN2, $2A2034); SetPal(C_WIN, $0C1034);
  End;
End;

{ sinus entier (parabole) : A sur 256 pas par tour, resultat entre -256 et 256 }
Function SinW(A : LongInt) : LongInt;
Var T : LongInt;
Begin
  A := A And 255;
  T := A And 127;
  T := T * (128 - T) Div 16;
  If A >= 128 Then T := -T;
  SinW := T;
End;

{ ==================================================================== }
{ Bruitages                                                             }
{ ==================================================================== }

Const
  SN_BLOW = 0; SN_CATCH = 1; SN_BEAM = 2; SN_ITEM = 3; SN_DIE = 4; SN_JUMP = 5; SN_LAND = 6; SN_CLEAR = 7;
  SN_HURRY = 8; SN_1UP = 9;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 0; MakeTone(SN_BLOW, 400, 900, 90, 30);      { bulle }
  SndPrio := 2; MakeTone(SN_CATCH, 1200, 600, 180, 40);   { ennemi emprisonne }
  SndPrio := 3; MakeTone(SN_BEAM, 300, 1800, 400, 35);    { aspire par la soucoupe }
  SndPrio := 2; MakeTone(SN_ITEM, 1500, 2400, 120, 35);   { bonus }
  SndPrio := 4; MakeTone(SN_DIE, 900, 100, 900, 45);      { vie perdue }
  SndPrio := 0; MakeTone(SN_JUMP, 300, 600, 70, 25);      { saut }
  SndPrio := 3; MakeNoise(SN_LAND, 700, 40, 4);           { la soucoupe atterrit }
  SndPrio := 4; MakeTone(SN_CLEAR, 500, 1700, 700, 40);   { niveau termine }
  SndPrio := 3; MakeTone(SN_HURRY, 900, 900, 300, 40);    { les ennemis se fachent }
  SndPrio := 4; MakeTone(SN_1UP, 1000, 2000, 400, 40);    { vie de plus }
  SndPrio := 0;
End;

{ ==================================================================== }
{ Niveau, cases                                                         }
{ ==================================================================== }

Procedure SetBanner(A, B : String);
Begin
  Banner := A; Banner2 := B;
  AllDirty := 1;
End;

Function TileAt(Cx, Cy : LongInt) : LongInt;
Begin
  If (Cx < 0) Or (Cx >= MW) Or (Cy >= MH) Then TileAt := T_WALL
  Else If Cy < 0 Then TileAt := T_EMPTY
  Else TileAt := Tile[Cy * MW + Cx];
End;

Procedure MarkDirty(X, Y : LongInt);
Begin
  If (X >= 0) And (X < MW) And (Y >= 0) And (Y < MH) Then Dirty[Y * MW + X] := 1;
End;

Procedure LoadLevel(N : LongInt);
Var X, Y, C : LongInt; S : String; Ch : Char;
Begin
  Level := N; NEn := 0;
  For Y := 0 To MH - 1 Do
  Begin
    S := LevRow[N * MH + Y];
    For X := 0 To MW - 1 Do
    Begin
      C := Y * MW + X;
      Ch := S[X + 1];
      If Ch = 'W' Then Tile[C] := T_WALL Else If Ch = '#' Then Tile[C] := T_PLAT Else Tile[C] := T_EMPTY;
      If Ch = 'P' Then
      Begin
        StartX := X; StartY := Y;
      End;
      If ((Ch = 'r') Or (Ch = 'b') Or (Ch = 'v')) And (NEn < MaxEn) Then
      Begin
        If Ch = 'r' Then EK[NEn] := E_ROBOT Else If Ch = 'b' Then EK[NEn] := E_BLOB Else EK[NEn] := E_DRONE;
        EX[NEn] := (X * TS + TS Div 2) * F16; EY[NEn] := (Y * TS + TS) * F16;
        EVX[NEn] := 0; EVY[NEn] := 0; EOn[NEn] := 1; EGround[NEn] := 0; EAnim[NEn] := 0; EAngry[NEn] := 0;
        If X < 16 Then EFace[NEn] := 1 Else EFace[NEn] := -1;
        ETimer[NEn] := 20 + NEn * 7;
        If EK[NEn] = E_DRONE Then
        Begin
          EVX[NEn] := 20 * EFace[NEn]; EVY[NEn] := 14;
        End;
        Inc(NEn);
      End;
    End;
  End;
  BackDirty := 1;
End;

{ case solide sous les pieds (Y en points, multiple de 16) entre X1 et X2 (points) }
Function SolidBelow(X1, X2, Yp : LongInt) : Boolean;
Var R, C : LongInt;
Begin
  SolidBelow := False;
  R := Yp Div TS;
  For C := X1 Div TS To X2 Div TS Do
    If TileAt(C, R) <> T_EMPTY Then
    Begin
      SolidBelow := True;
      Exit;
    End;
End;

{ deplacement avec gravite : murs de cote, toit, plates-formes traversables par-dessous }
Procedure MoveBody(Var X, Y, Vx, Vy, Ground : LongInt; Hw : LongInt; Grav : Boolean);
Var Nx, Ny, Y0, Y1, T, Lo, Hi : LongInt;
Begin
  Lo := (2 * TS + Hw) * F16; Hi := ((MW - 2) * TS - Hw) * F16;
  Nx := X + Vx;
  If Nx < Lo Then
  Begin
    Nx := Lo; Vx := 0;
  End;
  If Nx > Hi Then
  Begin
    Nx := Hi; Vx := 0;
  End;
  X := Nx;
  If Not Grav Then Exit;
  If Ground <> 0 Then
  Begin
    If (Vy >= 0) And SolidBelow(X Div F16 - Hw + 1, X Div F16 + Hw - 1, Y Div F16) Then
    Begin
      Vy := 0;
      Exit;
    End;
    Ground := 0;
  End;
  Vy := Vy + 8;
  If Vy > 72 Then Vy := 72;
  Ny := Y + Vy;
  If Vy > 0 Then
  Begin
    Y0 := Y Div F16; Y1 := Ny Div F16;
    For T := Y0 To Y1 Do
      If (T Mod TS = 0) And (T > Y0 - 1) And (T > 4 * TS) Then
        If SolidBelow(X Div F16 - Hw + 1, X Div F16 + Hw - 1, T) Then
        Begin
          Y := T * F16; Vy := 0; Ground := 1;
          Exit;
        End;
  End
  Else
  Begin
    { la tete (15 points au-dessus des pieds) ne passe pas le toit }
    If Ny Div F16 - 15 < 4 * TS Then
    Begin
      Ny := (4 * TS + 15) * F16; Vy := 0;
    End;
  End;
  Y := Ny;
End;

{ ==================================================================== }
{ Le marsien, les bulles, les ennemis, les bonus                        }
{ ==================================================================== }

Function SprBase(E : LongInt) : LongInt;
Begin
  Case EK[E] Of
    E_ROBOT : SprBase := 3;
    E_BLOB : SprBase := 5;
  Else
    SprBase := 7;
  End;
End;

Procedure AddScore(N : LongInt);
Begin
  Score := Score + N;
  If (AutoAll = 0) And (Score > Best) Then Best := Score;
  While Score >= NextLife Do
  Begin
    If Lives < 9 Then Inc(Lives);
    NextLife := NextLife + 50000;
    PlaySnd(SN_1UP);
  End;
  InfoDirty := 1;
End;

Procedure PlacePlayer;
Begin
  PX := (StartX * TS + TS Div 2) * F16; PY := (StartY * TS + TS) * F16;
  PVX := 0; PVY := 0; POnGround := 1; PFace := 1; PAnim := 0; PDead := 0; PFireCD := 0; PJumpCD := 0;
End;

Procedure FireBubble;
Var K : LongInt;
Begin
  For K := 0 To MaxBub - 1 Do
    If BOn[K] = 0 Then
    Begin
      BOn[K] := 1; BX[K] := PX + PFace * 10 * F16; BY[K] := PY - 8 * F16; BVX[K] := PFace * 9 * F16; BT[K] := 0;
      BEn[K] := -1;
      PFireCD := 9;
      PlaySnd(SN_BLOW);
      Exit;
    End;
End;

Procedure DropItem;
Var K : LongInt;
Begin
  For K := 0 To MaxIt - 1 Do
    If IOn[K] = 0 Then
    Begin
      IOn[K] := 1; IX[K] := (UfoX + Rnd(9) - 4) * F16; IY[K] := (HatchY + 14) * F16; IVY[K] := 0; IK[K] := Rnd(3);
      IT[K] := 0;
      Exit;
    End;
End;

Procedure KillPlayer;
Begin
  If (PDead <> 0) Or (PInv > 0) Or (GodMode <> 0) Then Exit;
  PDead := 70;
  PlaySnd(SN_DIE);
  PadRumble(210, 160, 14, 1);
  SetBanner('OUPS !', '');
End;

Procedure StepPlayer;
Var Gr : LongInt;
Begin
  If PDead > 0 Then
  Begin
    Dec(PDead);
    If PDead = 0 Then
    Begin
      Dec(Lives); InfoDirty := 1;
      If Lives <= 0 Then
      Begin
        State := S_OVER; StT := 0;
        SetBanner('FIN DE LA PARTIE', 'Score : ' + IStr(Score));
        If PadReady Then Msg := 'Partie termin' + Chr(130) + 'e : F2, A ou Affichage pour rejouer.'
        Else Msg := 'Partie termin' + Chr(130) + 'e : F2 pour rejouer.';
        PadRumble(255, 200, 26, 1);
      End
      Else
      Begin
        PlacePlayer; PInv := 100;
        SetBanner('', '');
      End;
    End;
    Exit;
  End;
  If PInv > 0 Then Dec(PInv);
  If PFireCD > 0 Then Dec(PFireCD);
  If PJumpCD > 0 Then Dec(PJumpCD);
  If InL <> 0 Then
  Begin
    PVX := -32; PFace := -1;
  End
  Else If InR <> 0 Then
  Begin
    PVX := 32; PFace := 1;
  End
  Else PVX := 0;
  If (InJump <> 0) And (POnGround <> 0) And (PJumpCD = 0) Then
  Begin
    PVY := -142; POnGround := 0; PJumpCD := 6;
    PlaySnd(SN_JUMP);
  End;
  Gr := POnGround;
  MoveBody(PX, PY, PVX, PVY, Gr, 6, True);
  POnGround := Gr;
  If PVX <> 0 Then Inc(PAnim);
  If (InFire <> 0) And (PFireCD = 0) Then FireBubble;
End;

Procedure StepBubbles;
Var K, E, Dx, Dy, D, Sp : LongInt;
Begin
  For K := 0 To MaxBub - 1 Do
  Begin
    If BOn[K] = 0 Then Continue;
    Inc(BT[K]);
    If BT[K] < 16 Then
    Begin
      { lancee : file droit devant et ralentit ; emprisonne le premier ennemi touche }
      BX[K] := BX[K] + BVX[K]; BVX[K] := BVX[K] * 88 Div 100;
      If BX[K] < 40 * F16 Then BX[K] := 40 * F16;
      If BX[K] > (FW - 40) * F16 Then BX[K] := (FW - 40) * F16;
      If BEn[K] < 0 Then
        For E := 0 To NEn - 1 Do
          If (EOn[E] = 1) And (BEn[K] < 0) And (Abs(EX[E] - BX[K]) < 13 * F16) And
             (Abs(EY[E] - 8 * F16 - BY[K]) < 13 * F16) Then
          Begin
            BEn[K] := E; EOn[E] := 2;
            BT[K] := 16;
            AddScore(100);
            PlaySnd(SN_CATCH);
            PadRumble(0, 70, 3, 0);
          End;
    End
    Else
    Begin
      { flotte vers la trappe du toit et la soucoupe }
      Dx := UfoX * F16 - BX[K]; Dy := HatchY * F16 - BY[K];
      D := ISqrt((Dx Div 4) * (Dx Div 4) + (Dy Div 4) * (Dy Div 4)) * 4;
      If BEn[K] >= 0 Then Sp := 30 Else Sp := 22;
      If D <= Sp + 4 * F16 Then
      Begin
        BOn[K] := 0;
        If BEn[K] >= 0 Then
        Begin
          EOn[BEn[K]] := 0; Inc(Beamed);
          UfoBeam := 18;
          AddScore(1000);
          PlaySnd(SN_BEAM);
          PadRumble(60, 130, 6, 0);
          DropItem;
        End;
        Continue;
      End;
      { d'abord vers le haut, puis vers la trappe }
      If Abs(Dx) > 48 * F16 Then
      Begin
        BY[K] := BY[K] - Sp;
        If BY[K] < 70 * F16 Then BY[K] := 70 * F16;
        BX[K] := BX[K] + Dx Div Abs(Dx) * Sp Div 2;
      End
      Else
      Begin
        BX[K] := BX[K] + Dx * Sp Div D; BY[K] := BY[K] + Dy * Sp Div D;
      End;
      BX[K] := BX[K] + SinW(BT[K] * 6) Div 24;
    End;
  End;
End;

Function Speed_(E : LongInt) : LongInt;
Begin
  If (Hurry <> 0) Or (EAngry[E] <> 0) Then Speed_ := 26 Else Speed_ := 16;
End;

Procedure StepEnemies;
Var E, Gr, Ahead, Dir : LongInt;
Begin
  For E := 0 To NEn - 1 Do
  Begin
    If EOn[E] <> 1 Then Continue;
    Inc(EAnim[E]);
    Case EK[E] Of
      E_ROBOT :
        Begin
          EVX[E] := EFace[E] * Speed_(E);
          If EGround[E] <> 0 Then
          Begin
            { bord de la plate-forme : descendre vers le marsien, sinon demi-tour }
            Ahead := EX[E] Div F16 + EFace[E] * 8;
            If Not SolidBelow(Ahead, Ahead, EY[E] Div F16) Then
              If Not ((PY > EY[E] + 20 * F16) And (Rnd(3) > 0)) Then EFace[E] := -EFace[E];
            If (PY < EY[E] - 24 * F16) And (Abs(PX - EX[E]) < 90 * F16) And (Rnd(40) = 0) Then
            Begin
              EVY[E] := -142; EGround[E] := 0;
            End;
            If (Abs(PY - EY[E]) < 8 * F16) And (Rnd(60) = 0) Then
              If PX < EX[E] Then EFace[E] := -1 Else EFace[E] := 1;
          End;
          Gr := EGround[E];
          MoveBody(EX[E], EY[E], EVX[E], EVY[E], Gr, 6, True);
          EGround[E] := Gr;
          If EVX[E] = 0 Then EFace[E] := -EFace[E];
        End;
      E_BLOB :
        Begin
          If EGround[E] <> 0 Then
          Begin
            EVX[E] := 0;
            Dec(ETimer[E]);
            If ETimer[E] <= 0 Then
            Begin
              If PX < EX[E] Then Dir := -1 Else Dir := 1;
              If Rnd(4) = 0 Then Dir := -Dir;
              EFace[E] := Dir;
              EVX[E] := Dir * Speed_(E) * 3 Div 2;
              If (PY < EY[E] - 24 * F16) And (Rnd(2) = 0) Then EVY[E] := -146 Else EVY[E] := -96;
              EGround[E] := 0;
              ETimer[E] := 18 + Rnd(30);
              If (Hurry <> 0) Then ETimer[E] := ETimer[E] Div 2;
            End;
          End;
          Gr := EGround[E];
          MoveBody(EX[E], EY[E], EVX[E], EVY[E], Gr, 6, True);
          EGround[E] := Gr;
          If (EVX[E] = 0) And (EGround[E] = 0) Then EFace[E] := -EFace[E];
        End;
      E_DRONE :
        Begin
          If (Hurry <> 0) And (Abs(EVX[E]) < 30) Then
          Begin
            EVX[E] := EVX[E] * 3 Div 2; EVY[E] := EVY[E] * 3 Div 2;
          End;
          EX[E] := EX[E] + EVX[E]; EY[E] := EY[E] + EVY[E];
          If (EX[E] < 40 * F16) Or (EX[E] > (FW - 40) * F16) Then
          Begin
            EVX[E] := -EVX[E]; EX[E] := EX[E] + EVX[E];
          End;
          If (EY[E] < 84 * F16) Or (EY[E] > (20 * TS + 14) * F16) Then
          Begin
            EVY[E] := -EVY[E]; EY[E] := EY[E] + EVY[E];
          End;
          If EVX[E] > 0 Then EFace[E] := 1 Else EFace[E] := -1;
        End;
    End;
    { contact avec le marsien }
    If (PDead = 0) And (Abs(EX[E] - PX) < 11 * F16) And (Abs(EY[E] - PY) < 13 * F16) Then KillPlayer;
  End;
End;

Procedure StepItems;
Var K, Gr, Vx, Pts : LongInt;
Begin
  For K := 0 To MaxIt - 1 Do
  Begin
    If IOn[K] = 0 Then Continue;
    Inc(IT[K]);
    If IT[K] > 340 Then
    Begin
      IOn[K] := 0;
      Continue;
    End;
    Gr := 0; Vx := 0;
    If IVY[K] <> 999 Then
    Begin
      MoveBody(IX[K], IY[K], Vx, IVY[K], Gr, 5, True);
      If Gr <> 0 Then IVY[K] := 999;
    End;
    If (PDead = 0) And (Abs(IX[K] - PX) < 12 * F16) And (Abs(IY[K] - PY) < 14 * F16) Then
    Begin
      IOn[K] := 0;
      Case IK[K] Of
        0 : Pts := 500;
        1 : Pts := 300;
      Else
        Pts := 1000;
      End;
      AddScore(Pts);
      PlaySnd(SN_ITEM);
    End;
  End;
End;

{ ==================================================================== }
{ Pilote automatique (demonstration et essais)                          }
{ ==================================================================== }

Procedure DemoPilot;
Var E, Best_, Bd, D, Dx, Dy : LongInt;
Begin
  InL := 0; InR := 0; InJump := 0; InFire := 0;
  Best_ := -1; Bd := 999999;
  For E := 0 To NEn - 1 Do
    If EOn[E] = 1 Then
    Begin
      D := Abs(EX[E] - PX) Div F16 + Abs(EY[E] - PY) Div F16 * 2;
      If D < Bd Then
      Begin
        Bd := D; Best_ := E;
      End;
    End;
  If Best_ < 0 Then
  Begin
    { plus d'ennemi : ramasser un bonus }
    For E := 0 To MaxIt - 1 Do
      If (IOn[E] <> 0) And (Best_ < 0) Then Best_ := E;
    If Best_ >= 0 Then
    Begin
      If IX[Best_] < PX - 4 * F16 Then InL := 1 Else If IX[Best_] > PX + 4 * F16 Then InR := 1;
      If (IY[Best_] < PY - 20 * F16) And (Rnd(8) = 0) Then InJump := 1;
    End;
    Exit;
  End;
  Dx := EX[Best_] - PX; Dy := EY[Best_] - PY;
  If Abs(Dy) < 14 * F16 Then
  Begin
    { meme etage : se tourner vers lui et souffler }
    If (Dx < 0) And (PFace > 0) Then InL := 1
    Else If (Dx > 0) And (PFace < 0) Then InR := 1
    Else If Abs(Dx) > 90 * F16 Then
    Begin
      If Dx < 0 Then InL := 1 Else InR := 1;
    End;
    If Abs(Dx) < 120 * F16 Then InFire := 1;
  End
  Else If Dy < 0 Then
  Begin
    { plus haut : se placer dessous et sauter }
    If Abs(Dx) > 24 * F16 Then
    Begin
      If Dx < 0 Then InL := 1 Else InR := 1;
    End;
    If (POnGround <> 0) And (Rnd(6) = 0) Then InJump := 1;
    If (Rnd(10) = 0) And (InL + InR = 0) Then
      If Rnd(2) = 0 Then InL := 1 Else InR := 1;
  End
  Else
  Begin
    { plus bas : aller vers lui, tomber des bords }
    If Dx < 0 Then InL := 1 Else InR := 1;
    If Abs(Dx) < 12 * F16 Then
      If PX < 256 * F16 Then
      Begin
        InL := 0; InR := 1;
      End
      Else
      Begin
        InR := 0; InL := 1;
      End;
  End;
End;

Procedure ReadControls;
Begin
  If AutoAll <> 0 Then
  Begin
    DemoPilot;
    Exit;
  End;
  InL := Ord(KeyT[0] > 0); InR := Ord(KeyT[1] > 0);
  InJump := JumpReq; JumpReq := 0;
  InFire := FireReq; FireReq := 0;
  If KeyT[0] > 0 Then Dec(KeyT[0]);
  If KeyT[1] > 0 Then Dec(KeyT[1]);
  { manette : commandes tenues, en plus du clavier }
  If PadReady Then
  Begin
    If PadL <> 0 Then
    Begin
      InL := 1; InR := 0;
    End
    Else If PadR <> 0 Then
    Begin
      InR := 1; InL := 0;
    End;
    If PadJ <> 0 Then InJump := 1;
    If PadF <> 0 Then InFire := 1;
  End;
End;

{ ==================================================================== }
{ Deroulement                                                           }
{ ==================================================================== }

Procedure ClearObjects;
Var K : LongInt;
Begin
  For K := 0 To MaxBub - 1 Do BOn[K] := 0;
  For K := 0 To MaxIt - 1 Do IOn[K] := 0;
End;

Procedure StartLevel(N : LongInt);
Var K : LongInt;
Begin
  LoadLevel(N);
  ClearObjects;
  PlacePlayer; PInv := 0;
  UfoY := -40; UfoBeam := 0;
  State := S_LAND; StT := 0; LvT := 0; Hurry := 0; Captured := 0; Beamed := 0;
  For K := 0 To 1 Do KeyT[K] := 0;
  SetBanner('', '');
  Msg := 'Niveau ' + IStr(N + 1) + ' : ' + LevName[N] + '. La soucoupe atterrit...';
  PlaySnd(SN_LAND);
  AllDirty := 1; InfoDirty := 1;
End;

Procedure NewGame(N : LongInt);
Begin
  Score := 0; Lives := 3; NextLife := 30000; Paused := 0;
  StartLevel(N);
End;

Function EnemiesLeft : LongInt;
Var E, N : LongInt;
Begin
  N := 0;
  For E := 0 To NEn - 1 Do
    If EOn[E] <> 0 Then Inc(N);
  EnemiesLeft := N;
End;

Procedure GameStep;
Begin
  Inc(Frm); Inc(StT);
  If UfoBeam > 0 Then Dec(UfoBeam);
  ReadControls;
  Case State Of
    S_LAND :
      Begin
        UfoY := -40 + (UfoLandY + 40) * StT Div 70;
        If StT >= 70 Then
        Begin
          UfoY := UfoLandY;
          State := S_READY; StT := 0;
          SetBanner('NIVEAU ' + IStr(Level + 1), LevName[Level]);
        End;
      End;
    S_READY :
      If StT >= 45 Then
      Begin
        State := S_PLAY; StT := 0;
        SetBanner('', '');
        If PadReady Then Msg := 'Manette : stick ou croix (courir), A (sauter), B ou X (bulle).'
        Else Msg := 'Fl' + Chr(138) + 'ches : courir ; haut ou Z : sauter ; Espace ou X : bulle.';
      End;
    S_PLAY, S_CLEAR :
      Begin
        Inc(LvT);
        If (LvT = 1500) And (State = S_PLAY) Then
        Begin
          Hurry := 1;
          PlaySnd(SN_HURRY);
          SetBanner('ATTENTION !', 'Les ennemis se f' + Chr(131) + 'chent');
          Msg := 'Les ennemis se f' + Chr(131) + 'chent : ils sont plus rapides.';
        End;
        If (LvT = 1550) And (Banner = 'ATTENTION !') Then SetBanner('', '');
        StepPlayer;
        StepBubbles;
        StepEnemies;
        StepItems;
        If (State = S_PLAY) And (EnemiesLeft = 0) And (State <> S_OVER) Then
        Begin
          State := S_CLEAR; StT := 0;
          PlaySnd(SN_CLEAR);
          PadRumble(80, 140, 8, 0);
          SetBanner('NIVEAU TERMIN' + Chr(144), 'Tous les ennemis sont dans la soucoupe');
        End;
        If (State = S_CLEAR) And (StT >= 110) Then
        Begin
          State := S_TAKEOFF; StT := 0;
          SetBanner('', '');
        End;
      End;
    S_TAKEOFF :
      Begin
        UfoY := UfoLandY - (UfoLandY + 40) * StT Div 50;
        If StT >= 50 Then
        Begin
          If Level + 1 >= NLev Then
          Begin
            State := S_WIN; StT := 0;
            SetBanner('MISSION ACCOMPLIE', 'Score : ' + IStr(Score));
            Msg := 'Les cinq niveaux sont termin' + Chr(130) + 's ! F2 : nouvelle partie.';
          End
          Else StartLevel(Level + 1);
        End;
      End;
    S_OVER, S_WIN :
      If (AutoAll <> 0) And (StT > 120) Then NewGame(0);
  End;
End;

{ ==================================================================== }
{ Dessin : fond fixe (ciel, immeuble) dans Back, objets par-dessus      }
{ ==================================================================== }

Var
  PrevMark : Array[0..NCell - 1] Of Byte;

Procedure BPix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Back[(BH - 1 - Y) * BW + X] := C;
End;

Procedure BRect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do BPix(X, Y, C);
End;

{ mur de l'immeuble : briques }
Procedure DrawWall(X0, Y0, Cx, Cy : LongInt);
Var X, Y, Off : LongInt;
Begin
  For Y := 0 To TS - 1 Do
  Begin
    If (Y Mod 8) = 7 Then
    Begin
      For X := 0 To TS - 1 Do BPix(X0 + X, Y0 + Y, C_WALL3);
      Continue;
    End;
    If ((Y Div 8 + Cy) Mod 2) = 0 Then Off := 0 Else Off := 8;
    For X := 0 To TS - 1 Do
      If ((X + Off) Mod 16) = 15 Then BPix(X0 + X, Y0 + Y, C_WALL3)
      Else If (Y Mod 8) = 0 Then BPix(X0 + X, Y0 + Y, C_WALL2)
      Else BPix(X0 + X, Y0 + Y, C_WALL);
  End;
End;

{ plate-forme : poutrelle rivetee (la moitie du haut) }
Procedure DrawPlat(X0, Y0, Cx : LongInt);
Var X : LongInt;
Begin
  BRect(X0, Y0, X0 + TS - 1, Y0 + 7, C_PLAT);
  BRect(X0, Y0, X0 + TS - 1, Y0 + 1, C_PLAT2);
  BRect(X0, Y0 + 7, X0 + TS - 1, Y0 + 8, C_PLAT3);
  For X := 0 To TS - 1 Do
    If ((X + Cx * 16) Mod 8) = 3 Then BPix(X0 + X, Y0 + 4, C_PLAT3);
  If (TileAt(Cx - 1, Y0 Div TS) <> T_PLAT) Then BRect(X0, Y0, X0, Y0 + 8, C_PLAT3);
  If (TileAt(Cx + 1, Y0 Div TS) <> T_PLAT) Then BRect(X0 + TS - 1, Y0, X0 + TS - 1, Y0 + 8, C_PLAT3);
End;

Procedure BuildBack;
Var C, X, Y, X0, Y0, K, R : LongInt;
Begin
  LevelPal(Level);
  { ciel etoile au-dessus du toit }
  For Y := 0 To 3 * TS - 1 Do
  Begin
    If Y < 16 Then K := C_SKY Else If Y < 34 Then K := C_SKY2 Else K := C_SKY3;
    BRect(0, Y, FW - 1, Y, K);
  End;
  R := 777 + Level * 31;
  For K := 0 To 40 Do
  Begin
    R := (R * 1103515245 + 12345) And $7FFFFFFF;
    X := (R Shr 8) Mod FW; Y := (R Shr 4) Mod 40;
    If (X < 190) Or (X > 322) Then BPix(X, Y, C_STAR);
  End;
  { lune }
  For Y := -9 To 9 Do
    For X := -9 To 9 Do
      If (X * X + Y * Y <= 90) And ((X + 4) * (X + 4) + (Y - 2) * (Y - 2) > 60) Then BPix(440 + X, 18 + Y, C_MOON);
  { interieur : mur du fond avec des fenetres sur la ville }
  BRect(0, 3 * TS, FW - 1, FH - 1, C_IN);
  Y := 4 * TS + 10;
  While Y < FH - 40 Do
  Begin
    X := 48;
    While X < FW - 70 Do
    Begin
      BRect(X, Y, X + 27, Y + 21, C_IN2);
      BRect(X + 2, Y + 2, X + 25, Y + 19, C_WIN);
      BRect(X + 13, Y + 2, X + 14, Y + 19, C_IN2);
      BPix(X + 6 + (Y Mod 7), Y + 8, C_SKY3); BPix(X + 19, Y + 5 + (X Mod 9), C_SKY3);
      X := X + 72;
    End;
    Y := Y + 64;
  End;
  For C := 0 To NCell - 1 Do
  Begin
    X0 := (C Mod MW) * TS; Y0 := (C Div MW) * TS;
    Case Tile[C] Of
      T_WALL : DrawWall(X0, Y0, C Mod MW, C Div MW);
      T_PLAT : DrawPlat(X0, Y0, C Mod MW);
    End;
  End;
  { la trappe ouverte du toit : chambranle }
  BRect(14 * TS - 2, 3 * TS, 14 * TS - 1, 4 * TS - 1, C_HATCH);
  BRect(18 * TS, 3 * TS, 18 * TS + 1, 4 * TS - 1, C_HATCH);
  BRect(0, FH, BW - 1, BH - 1, C_BAR);
  BRect(0, FH, BW - 1, FH, C_BAR2);
  BackDirty := 0;
End;

{ ------------------------------------------------------------------- }

Procedure FPx(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < FH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Procedure Box(X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do FPx(X, Y, C);
End;

Procedure DrawCell(C : LongInt);
Var X0, Y0, Y, P : LongInt;
Begin
  X0 := (C Mod MW) * TS; Y0 := (C Div MW) * TS;
  For Y := 0 To TS - 1 Do
  Begin
    P := (BH - 1 - (Y0 + Y)) * BW + X0;
    Move(Back[P], Fb[P], TS);
  End;
End;

{ dessin 16 x 16 N ; Fl : miroir horizontal ; Up : la tete en bas ; Ang : couleurs fachees }
Procedure DrawSpr(X0, Y0, N : LongInt; Fl, Up, Ang : Boolean);
Var X, Y, Sx, Sy, C : LongInt; S : String[16]; Ch : Char;
Begin
  For Y := 0 To 15 Do
  Begin
    If Up Then Sy := 15 - Y Else Sy := Y;
    S := SprRow[N * 16 + Sy];
    For X := 0 To 15 Do
    Begin
      If Fl Then Sx := 15 - X Else Sx := X;
      Ch := S[Sx + 1];
      Case Ch Of
        'k' : C := C_BLACK;
        'g' : C := C_GREEN;
        'w' : C := C_WHITE;
        'o' : C := C_ANT;
        'd' : C := C_GREEN3;
        's' : If Ang Then C := C_ANGRY Else C := C_SILVER;
        'S' : If Ang Then C := C_ANGRY2 Else C := C_SILVER2;
        'r' : If Ang Then C := C_YEL Else C := C_RED;
        'p' : If Ang Then C := C_ANGRY Else C := C_PURPLE;
        'P' : If Ang Then C := C_ANGRY2 Else C := C_PURPLE2;
        'c' : If Ang Then C := C_ANGRY Else C := C_CYAN;
        'b' : C := C_BLADE;
      Else
        C := -1;
      End;
      If C >= 0 Then FPx(X0 + X, Y0 + Y, C);
    End;
  End;
End;

{ la soucoupe : coque, coupole, hublots clignotants, pieds, rayon }
Procedure DrawUfo;
Var X, Y, W, Yb, K, C : LongInt;
Begin
  Yb := UfoY;
  If Yb < -44 Then Exit;
  { rayon tracteur par la trappe }
  If (UfoBeam > 0) Or (State = S_LAND) Or (State = S_TAKEOFF) Then
    For Y := Yb + 1 To Yb + 40 Do
    Begin
      If (State = S_LAND) Or (State = S_TAKEOFF) Then W := 6 + (Y - Yb) Div 3
      Else W := 14 + (Y - Yb) Div 4;
      For X := UfoX - W To UfoX + W Do
        If ((X + Y + Frm) Mod 3) <> 0 Then
        Begin
          If ((Y + Frm) Mod 6) < 3 Then C := C_BEAM Else C := C_BEAM2;
          If (Y >= 3 * TS) Or (Y < 3 * TS) Then FPx(X, Y, C);
        End;
    End;
  { pieds }
  If UfoY >= UfoLandY - 10 Then
  Begin
    For K := 0 To 1 Do
    Begin
      X := UfoX - 34 + K * 68;
      For Y := Yb - 4 To Yb + 1 Do
      Begin
        FPx(X + (Y - Yb) * (1 - 2 * K) Div 2, Y, C_UFO3);
        FPx(X + 1 + (Y - Yb) * (1 - 2 * K) Div 2, Y, C_UFO3);
      End;
      Box(X - 3 + (1 - 2 * K), Yb + 1, X + 3 + (1 - 2 * K), Yb + 1, C_UFO3);
    End;
  End;
  { coupole }
  For Y := -10 To 0 Do
  Begin
    W := ISqrt(144 - Y * Y * 144 Div 100) + 2;
    For X := -W To W Do
      If (X < -W + 4) And (Y < -4) Then FPx(UfoX + X, Yb - 14 + Y, C_DOME2)
      Else FPx(UfoX + X, Yb - 14 + Y, C_DOME);
  End;
  { le pilote dans la coupole (petite tete verte) }
  Box(UfoX - 3, Yb - 21, UfoX + 3, Yb - 16, C_GREEN);
  FPx(UfoX - 2, Yb - 19, C_BLACK); FPx(UfoX + 2, Yb - 19, C_BLACK);
  { coque : disque aplati }
  For Y := -14 To -4 Do
  Begin
    K := Y + 9;
    W := 46 - K * K * 46 Div 30;
    If W < 8 Then W := 8;
    If Y <= -11 Then C := C_UFO2 Else If Y >= -6 Then C := C_UFO3 Else C := C_UFO;
    Box(UfoX - W, Yb + Y, UfoX + W, Yb + Y, C);
  End;
  Box(UfoX - 46, Yb - 9, UfoX + 46, Yb - 9, C_UFO3);
  { hublots }
  For K := 0 To 6 Do
  Begin
    X := UfoX - 36 + K * 12;
    Case (K + Frm Div 6) Mod 3 Of
      0 : C := C_LIGHT1;
      1 : C := C_LIGHT2;
    Else
      C := C_LIGHT3;
    End;
    Box(X - 1, Yb - 8, X + 1, Yb - 6, C);
  End;
  { trappe sous la coque }
  Box(UfoX - 10, Yb - 3, UfoX + 10, Yb - 2, C_UFO3);
End;

{ bulle : anneau, reflet, ennemi prisonnier }
Procedure DrawBubble(K : LongInt);
Var X, Y, R, E, Dx, Dy, D2 : LongInt;
Begin
  X := BX[K] Div F16; Y := BY[K] Div F16;
  E := BEn[K];
  If E >= 0 Then
  Begin
    R := 11;
    DrawSpr(X - 8, Y - 8, SprBase(E) + (Frm Div 8) Mod 2, EFace[E] < 0, False, False);
  End
  Else If BT[K] < 6 Then R := 4 + BT[K]
  Else R := 10;
  For Dy := -R To R Do
    For Dx := -R To R Do
    Begin
      D2 := Dx * Dx + Dy * Dy;
      If (D2 <= R * R + R) And (D2 > (R - 1) * (R - 1) + (R - 1)) Then FPx(X + Dx, Y + Dy, C_BUB)
      Else If (E < 0) And (D2 <= (R - 1) * (R - 1)) And (D2 > (R - 2) * (R - 2)) And (Dx > 0) And (Dy > 0) Then
        FPx(X + Dx, Y + Dy, C_BUB3);
    End;
  FPx(X - R Div 2, Y - R Div 2, C_BUB2); FPx(X - R Div 2 + 1, Y - R Div 2, C_BUB2);
  FPx(X - R Div 2, Y - R Div 2 + 1, C_BUB2);
End;

{ bonus : 0 cristal, 1 boulon, 2 etoile }
Procedure DrawItem(K : LongInt);
Var X, Y, D, W : LongInt;
Begin
  If (IT[K] > 280) And ((IT[K] Div 4) Mod 2 = 0) Then Exit;
  X := IX[K] Div F16; Y := IY[K] Div F16 - 6;
  Case IK[K] Of
    0 :
      For D := -5 To 5 Do
      Begin
        W := 5 - Abs(D);
        Box(X - W, Y + D, X + W, Y + D, C_CYAN);
        If D < 0 Then FPx(X - W, Y + D, C_WHITE);
      End;
    1 :
      Begin
        Box(X - 5, Y - 3, X + 5, Y + 3, C_SILVER); Box(X - 3, Y - 5, X + 3, Y + 5, C_SILVER);
        Box(X - 5, Y - 3, X + 5, Y - 3, C_WHITE);
        Box(X - 1, Y - 1, X + 1, Y + 1, C_SILVER2);
      End;
  Else
    For D := -5 To 5 Do
    Begin
      W := Abs(D) Div 2;
      Box(X - W, Y + D, X + W, Y + D, C_GOLD);
    End;
    Box(X - 5, Y - 1, X + 5, Y, C_GOLD);
    Box(X - 3, Y + 1, X + 3, Y + 2, C_GOLD);
    FPx(X, Y - 3, C_GOLD2);
  End;
End;

Procedure DrawPlayer;
Var X, Y, N : LongInt;
Begin
  X := PX Div F16 - 8; Y := PY Div F16 - 16;
  If PDead > 0 Then
  Begin
    { le marsien tourne et clignote }
    If (PDead Div 3) Mod 2 = 0 Then DrawSpr(X, Y - (70 - PDead) Div 6, 0, (PDead Div 6) Mod 2 = 0, True, False);
    Exit;
  End;
  If (PInv > 0) And ((PInv Div 3) Mod 2 = 0) Then Exit;
  If POnGround = 0 Then N := 2
  Else If PVX <> 0 Then N := (PAnim Div 4) Mod 2
  Else N := 0;
  DrawSpr(X, Y, N, PFace < 0, False, False);
End;

Procedure DrawEnemies;
Var E, X, Y : LongInt;
Begin
  For E := 0 To NEn - 1 Do
  Begin
    If EOn[E] <> 1 Then Continue;
    X := EX[E] Div F16 - 8; Y := EY[E] Div F16 - 16;
    DrawSpr(X, Y, SprBase(E) + (EAnim[E] Div 6) Mod 2, EFace[E] < 0, False, (Hurry <> 0) Or (EAngry[E] <> 0));
  End;
End;

{ ------------------------------------------------------------------- }

Procedure DrawInfo;
Var S : String; K : LongInt;
Begin
  Rect(0, FH + 1, BW - 1, BH - 1, C_BAR);
  FbText(8, FH + 4, 'SCORE', C_DIM, 1);
  S := IStr(Score);
  While Length(S) < 7 Do S := '0' + S;
  FbText(56, FH + 4, S, C_YEL, 1);
  FbText(128, FH + 4, 'RECORD', C_DIM, 1);
  S := IStr(Best);
  While Length(S) < 7 Do S := '0' + S;
  FbText(184, FH + 4, S, C_TEXT, 1);
  FbText(256, FH + 4, 'VIES', C_DIM, 1);
  For K := 0 To MinI(Lives, 6) - 1 Do
  Begin
    Rect(296 + K * 12, FH + 8, 304 + K * 12, FH + 15, C_GREEN);
    Pix(298 + K * 12, FH + 10, C_BLACK); Pix(302 + K * 12, FH + 10, C_BLACK);
    Pix(297 + K * 12, FH + 6, C_ANT); Pix(303 + K * 12, FH + 6, C_ANT);
  End;
  FbText(376, FH + 4, 'NIVEAU', C_DIM, 1);
  FbText(432, FH + 4, IStr(Level + 1) + '/' + IStr(NLev), C_YEL, 1);
  If Hurry <> 0 Then FbText(472, FH + 4, '!!', C_ANGRY, 1);
  InfoDirty := 0;
End;

Procedure DrawBanner;
Var W, X, Y, H : LongInt;
Begin
  If Banner = '' Then Exit;
  W := MaxI(Length(Banner) * 16, Length(Banner2) * 8) + 32;
  H := 48;
  If Banner2 <> '' Then H := 66;
  X := (FW - W) Div 2; Y := 150;
  Box(X + 4, Y + 4, X + W + 3, Y + H + 3, C_SHADOW);
  Box(X, Y, X + W - 1, Y + H - 1, C_BAR);
  Box(X, Y, X + W - 1, Y, C_BAR2); Box(X, Y + H - 1, X + W - 1, Y + H - 1, C_BAR2);
  Box(X, Y, X, Y + H - 1, C_BAR2); Box(X + W - 1, Y, X + W - 1, Y + H - 1, C_BAR2);
  FbTextSh(X + (W - Length(Banner) * 16) Div 2, Y + 10, Banner, C_YEL, 2);
  If Banner2 <> '' Then FbText(X + (W - Length(Banner2) * 8) Div 2, Y + 44, Banner2, C_TEXT, 1);
End;

{ marque les cases sous un rectangle (en points) pour cette image et la suivante }
Procedure MarkPix(X1, Y1, X2, Y2 : LongInt);
Var I, J, C : LongInt;
Begin
  X1 := MaxI(X1, 0) Div TS; Y1 := MaxI(Y1, 0) Div TS;
  X2 := MinI(X2, FW - 1) Div TS; Y2 := MinI(Y2, FH - 1) Div TS;
  For J := Y1 To Y2 Do
    For I := X1 To X2 Do
    Begin
      C := J * MW + I;
      Dirty[C] := 1; PrevMark[C] := 2;
    End;
End;

Procedure RenderFrame;
Var C, K, X, Y : LongInt;
Begin
  If BackDirty <> 0 Then
  Begin
    BuildBack;
    AllDirty := 1;
  End;
  If AllDirty <> 0 Then
  Begin
    For C := 0 To NCell - 1 Do Dirty[C] := 1;
    InfoDirty := 1;
  End;
  { les places de l'image precedente }
  For C := 0 To NCell - 1 Do
    If PrevMark[C] <> 0 Then
    Begin
      Dirty[C] := 1; PrevMark[C] := 0;
    End;
  { les places de cette image }
  MarkPix(UfoX - 50, 0, UfoX + 50, MaxI(UfoY + 42, 8));
  X := PX Div F16; Y := PY Div F16;
  MarkPix(X - 9, Y - 30, X + 9, Y);
  For K := 0 To NEn - 1 Do
    If EOn[K] = 1 Then MarkPix(EX[K] Div F16 - 9, EY[K] Div F16 - 17, EX[K] Div F16 + 9, EY[K] Div F16);
  For K := 0 To MaxBub - 1 Do
    If BOn[K] <> 0 Then MarkPix(BX[K] Div F16 - 12, BY[K] Div F16 - 12, BX[K] Div F16 + 12, BY[K] Div F16 + 12);
  For K := 0 To MaxIt - 1 Do
    If IOn[K] <> 0 Then MarkPix(IX[K] Div F16 - 7, IY[K] Div F16 - 13, IX[K] Div F16 + 7, IY[K] Div F16 + 1);
  If (Banner <> '') Or (Paused <> 0) Then MarkPix(0, 150, FW - 1, 224);
  For C := 0 To NCell - 1 Do
    If Dirty[C] <> 0 Then DrawCell(C);
  DrawUfo;
  For K := 0 To MaxIt - 1 Do
    If IOn[K] <> 0 Then DrawItem(K);
  DrawEnemies;
  If State <> S_LAND Then DrawPlayer;
  For K := 0 To MaxBub - 1 Do
    If BOn[K] <> 0 Then DrawBubble(K);
  If (Banner <> '') Or (Paused <> 0) Then
  Begin
    If Paused <> 0 Then
    Begin
      If PadB1 <> '' Then
      Begin
        Banner := PadB1; Banner2 := PadB2;
      End
      Else If PadReady Then
      Begin
        Banner := 'PAUSE'; Banner2 := 'P, Echap, Menu ou A pour reprendre';
      End
      Else
      Begin
        Banner := 'PAUSE'; Banner2 := 'P ou Echap pour reprendre';
      End;
      DrawBanner;
      Banner := ''; Banner2 := '';
    End
    Else DrawBanner;
  End;
  If InfoDirty <> 0 Then
  Begin
    Move(Back[0], Fb[0], BW * (BH - FH));
    DrawInfo;
    InfoDirty := 2;
  End;
End;

{ ==================================================================== }
{ Fenetre : recopie des cases changees, minuterie                       }
{ ==================================================================== }

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Copy(Msg, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

{ recopie les cases marquees, rangee par rangee, en morceaux contigus }
Procedure BlitDirty(H : LongInt);
Var X, Y, X1 : LongInt;
Begin
  For Y := 0 To MH - 1 Do
  Begin
    X := 0;
    While X < MW Do
    Begin
      If Dirty[Y * MW + X] <> 0 Then
      Begin
        X1 := X;
        While (X < MW) And (Dirty[Y * MW + X] <> 0) Do
        Begin
          Dirty[Y * MW + X] := 0;
          Inc(X);
        End;
        BlitRect(H, X1 * TS, Y * TS, X * TS - 1, Y * TS + TS - 1);
      End
      Else Inc(X);
    End;
  End;
  If InfoDirty <> 0 Then
  Begin
    BlitRect(H, 0, FH, BW - 1, BH - 1);
    InfoDirty := 0;
  End;
  AllDirty := 0;
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  AllDirty := 1;
  RenderFrame;
  BlitDirty(Hps);
  DrawStatus;
  LastMsg := Msg;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  AllDirty := 1;
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

Function StepMs : LongInt;
Begin
  Case Speed Of
    0 : StepMs := 42;
    1 : StepMs := 30;
  Else
    StepMs := 23;
  End;
End;

{ le jeu avance au temps reel : jusqu'a quatre pas de rattrapage }
Procedure TimerTick;
Var K, Now, Steps, N, Cap, Sm : LongInt;
Begin
  If (Modal <> 0) Or (Client = 0) Then Exit;
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  { PM ne decoupe pas le dessin par les fenetres qui recouvrent celle-ci : jeu suspendu pendant
    qu'un menu est ouvert ou qu'une autre fenetre est active, tout est redessine au retour }
  If (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Or (WinQueryActiveWindow(HWND_DESKTOP) <> Frame) Then
  Begin
    WasActive := 0;
    LastMs := SndNow;
    Exit;
  End;
  If WasActive = 0 Then
  Begin
    WasActive := 1;
    LastMs := SndNow;
    Redraw;
    Exit;
  End;
  Now := SndNow;
  K := Now - LastMs;
  LastMs := Now;
  If (K < 0) Or (K > 1000) Then K := 40;
  Sm := StepMs;
  AccMs := AccMs + K;
  Steps := AccMs Div Sm;
  AccMs := AccMs Mod Sm;
  If Steps > 4 Then Steps := 4;
  If Paused <> 0 Then Steps := 0;
  For N := 1 To Steps Do
  Begin
    Inc(Tick);
    GameStep;
  End;
  If Steps = 0 Then Exit;
  RenderFrame;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitDirty(Hps);
  If Msg <> LastMsg Then
  Begin
    LastMsg := Msg;
    DrawStatus;
  End;
  Dummy := WinReleasePS(Hps);
End;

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
  SetMark(CM_SPD0, Speed = 0); SetMark(CM_SPD1, Speed = 1); SetMark(CM_SPD2, Speed = 2);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_MUSIC, MusicOn <> 0); SetMark(CM_DEMO, AutoAll <> 0); SetMark(CM_PAUSE, Paused <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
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
         'clavier et ' + Chr(133) + ' la souris.');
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
  PadConn := 0; PadPend := 0; PadAsk := 0; PadPrev := 0; PadL := 0; PadR := 0; PadJ := 0; PadF := 0;
End;


Procedure ShowRules;
Begin
  LClr;
  LAdd('Un petit marsien vert explore un immeuble envahi de robots, de gel' + Chr(130) + 'es et de drones. ' +
       'Il est tr' + Chr(138) + 's faible : un ennemi qui le touche lui co' + Chr(150) + 'te une vie. Sa seule ' +
       'arme : les bulles.' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('Une bulle lanc' + Chr(130) + 'e qui touche un ennemi l''emprisonne (100 points). Les bulles flottent ' +
       'ensuite d''elles-m' + Chr(136) + 'mes vers la soucoupe pos' + Chr(130) + 'e sur le toit : chaque ' +
       'prisonnier est aspir' + Chr(130) + ' dans le vaisseau (1 000 points). ');
  LAdd('La soucoupe l' + Chr(131) + 'che alors un bonus : cristal 500, boulon 300, ' + Chr(130) + 'toile 1 000.' +
       Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('Le marsien saute ' + Chr(133) + ' travers les plates-formes par-dessous et retombe dessus. Quand tous ' +
       'les ennemis sont dans le vaisseau, la soucoupe red' + Chr(130) + 'colle vers le niveau suivant. ');
  LAdd('Apr' + Chr(138) + 's une minute, les ennemis se f' + Chr(131) + 'chent : ils deviennent rouges et plus ' +
       'rapides. Cinq niveaux, trois vies, une vie de plus ' + Chr(133) + ' 30 000 points puis tous les 50 000.');
  LAdd(Chr(13) + Chr(10) + Chr(13) + Chr(10) + 'Manette de jeu (menu Manette, avec GAMEPAD.DLL) : stick gauche ou ' +
       'croix : courir ; A ou croix haut : sauter ; B ou X : bulle ; Menu (Start) : pause ; Affichage ' +
       '(View/Back) : nouvelle partie, ');
  LAdd('confirm' + Chr(130) + 'e par A (B : non) si une partie est en cours. Vibrations quand un ennemi est ' +
       'pris ou aspir' + Chr(130) + ' et quand le marsien perd une vie. Une manette d' + Chr(130) + 'branch' +
       Chr(130) + 'e met la partie en pause.');
  Dummy := LMsgBox('Les bulles du marsien - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Fl' + Chr(138) + 'ches gauche et droite : courir' + Chr(13) + Chr(10));
  LAdd('Fl' + Chr(138) + 'che haut ou Z : sauter' + Chr(13) + Chr(10));
  LAdd('Espace ou X : souffler une bulle' + Chr(13) + Chr(10));
  LAdd('P ou Echap : pause' + Chr(13) + Chr(10));
  LAdd('F2 : nouvelle partie     F1 : r' + Chr(138) + 'gles' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('Manette de jeu (menu Manette) :' + Chr(13) + Chr(10));
  LAdd('Stick gauche ou croix : courir' + Chr(13) + Chr(10));
  LAdd('A ou croix haut : sauter ; B ou X : souffler une bulle' + Chr(13) + Chr(10));
  LAdd('Menu (Start) : pause ; Affichage (View) : nouvelle partie' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('Options -> Son : bruitages' + Chr(13) + Chr(10));
  LAdd('Options -> Musique : musique d''ambiance');
  Dummy := LMsgBox('Les bulles du marsien - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW :
      Begin
        AutoAll := 0;
        NewGame(0);
      End;
    CM_PAUSE :
      If (State <> S_OVER) And (State <> S_WIN) Then
      Begin
        Paused := 1 - Paused;
        LastMs := SndNow;
        AllDirty := 1;
        PadB1 := ''; PadB2 := ''; PadAsk := 0;
      End;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_SPD0 : Speed := 0;
    CM_SPD1 : Speed := 1;
    CM_SPD2 : Speed := 2;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_MUSIC : MusicOn := 1 - MusicOn;
    CM_DEMO :
      Begin
        AutoAll := 1 - AutoAll;
        Paused := 0;
        NewGame(0);
      End;
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        If PadUse <> 0 Then
        Begin
          PadUse := 0;
          Msg := 'Manette de jeu d' + Chr(130) + 'sactiv' + Chr(130) + 'e.';
        End
        Else
        Begin
          PadUse := 1;
          Msg := 'Manette de jeu activ' + Chr(130) + 'e.';
        End;
      End;
    CM_PADVIB :
      Begin
        If PadVib <> 0 Then PadVib := 0 Else PadVib := 1;
        PadQuiet;
      End;
    CM_PAD1, CM_PAD2, CM_PAD3, CM_PAD4 :
      If PadIdx <> Id - CM_PAD1 Then
      Begin
        PadReset;
        PadIdx := Id - CM_PAD1;
        Msg := 'Manette ' + IStr(PadIdx + 1) + ' choisie.';
      End;
    CM_PADINFO : PadStatus;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
    CM_ABOUT :
      Begin
        LClr;
        LAdd('Les bulles du marsien pour OS2-Zero' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
        LAdd('Jeu de plates-formes ' + Chr(133) + ' bulles : un petit marsien vert renvoie les ennemis dans sa ' +
             'soucoupe volante. ' + IStr(NLev) + ' niveaux, dessins et niveaux originaux.' +
             Chr(13) + Chr(10) + Chr(13) + Chr(10));
        LAdd('Sylvain Maltais - www.gladir.com/os2-0');
        Dummy := LMsgBox('A propos des Bulles du marsien', MB_OK Or MB_INFORMATION);
      End;
  End;
  SetMarks;
  Redraw;
End;

{ fleche gauche ou droite : tenue tant que la repetition arrive }
Procedure Arrow(K : LongInt);
Begin
  If KeyT[K] > 0 Then KeyT[K] := 6 Else KeyT[K] := 14;
  KeyT[K Xor 1] := 0;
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
    If ((Fl And KC_VIRTUALKEY) = 0) Or ((Vk <> VK_F1) And (Vk <> VK_F2)) Then
    Begin
      { une touche arrete la demonstration }
      Command(CM_NEW);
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
      VK_UP : Begin JumpReq := 1; Exit; End;
      VK_SPACE :
        Begin
          FireReq := 1;
          { l'Espace interrompt la repetition de la fleche : on la garde }
          If KeyT[0] > 0 Then KeyT[0] := 14;
          If KeyT[1] > 0 Then KeyT[1] := 14;
          Exit;
        End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      'Z', 'W' :
        Begin
          JumpReq := 1;
          If KeyT[0] > 0 Then KeyT[0] := 14;
          If KeyT[1] > 0 Then KeyT[1] := 14;
        End;
      'X', ' ' :
        Begin
          FireReq := 1;
          If KeyT[0] > 0 Then KeyT[0] := 14;
          If KeyT[1] > 0 Then KeyT[1] := 14;
        End;
      'P' : Command(CM_PAUSE);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

{ ==================================================================== }
{ Manette : lecture a chaque tic de la minuterie                        }
{ ==================================================================== }

{ partie commencee (une nouvelle partie demande alors confirmation) }
Function GameRunning : Boolean;
Begin
  GameRunning := (AutoAll = 0) And (State <> S_OVER) And (State <> S_WIN) And ((Score > 0) Or (Lives < 3));
End;

{ pause par la manette, avec son bandeau (A, B : textes du bandeau) }
Procedure PadPause(A, B : String);
Begin
  If Paused = 0 Then
  Begin
    Paused := 1;
    LastMs := SndNow;
    SetMarks;
  End;
  PadB1 := A; PadB2 := B;
  Redraw;
End;

Procedure PadPoll;
Var R, B, Nw, X, Cn : LongInt;
Begin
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
  { pause finie (clavier, menu) : plus de bandeau ni de question }
  If Paused = 0 Then
  Begin
    PadB1 := ''; PadB2 := ''; PadAsk := 0;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  { branchement, debranchement }
  If Cn <> PadConn Then
  Begin
    PadConn := Cn; PadL := 0; PadR := 0; PadJ := 0; PadF := 0;
    If Cn <> 0 Then
    Begin
      PadPend := 0; PadPrev := GpSt[1];
      If Paused <> 0 Then
      Begin
        Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e : Menu ou A pour reprendre.';
        If PadAsk = 0 Then
        Begin
          PadB1 := ''; PadB2 := '';
        End;
      End
      Else Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
    End
    Else
    Begin
      RumbleT := 0; RumbleBig := 0; PadAsk := 0;
      If (State <> S_OVER) And (State <> S_WIN) And (AutoAll = 0) Then PadPend := 1;
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    End;
    Redraw;
  End;
  If PadConn = 0 Then
  Begin
    { debranchee pendant la partie : pause avec un message }
    If (State = S_OVER) Or (State = S_WIN) Or (AutoAll <> 0) Then PadPend := 0;
    If PadPend <> 0 Then
    Begin
      PadPend := 0;
      Msg := 'Manette d' + Chr(130) + 'branch' + Chr(130) + 'e : pause (Menu, A ou P : reprendre).';
      PadPause('MANETTE D' + Chr(144) + 'BRANCH' + Chr(144) + 'E', 'Rebranchez-la, puis Menu, A ou P');
    End;
    Exit;
  End;
  B := GpSt[1];
  Nw := B And Not PadPrev;
  PadPrev := B;
  PadIgn := PadIgn And B;
  { demonstration : un bouton l'arrete, comme une touche }
  If AutoAll <> 0 Then
  Begin
    PadL := 0; PadR := 0; PadJ := 0; PadF := 0;
    If (Nw And (GB_A Or GB_B Or GB_X Or GB_MENU Or GB_VIEW)) <> 0 Then
    Begin
      PadIgn := B;
      AutoAll := 0; Paused := 0;
      NewGame(0);
      SetMarks;
      Redraw;
    End;
    Exit;
  End;
  { question "Nouvelle partie ?" }
  If PadAsk <> 0 Then
  Begin
    PadL := 0; PadR := 0; PadJ := 0; PadF := 0;
    If (Nw And (GB_A Or GB_VIEW)) <> 0 Then
    Begin
      PadIgn := B;
      PadAsk := 0; PadB1 := ''; PadB2 := '';
      NewGame(0);
      SetMarks;
      Redraw;
    End
    Else If (Nw And (GB_B Or GB_MENU)) <> 0 Then
    Begin
      PadIgn := B;
      PadAsk := 0; PadB1 := ''; PadB2 := '';
      Paused := 0;
      LastMs := SndNow;
      Msg := 'La partie continue.';
      SetMarks;
      Redraw;
    End;
    Exit;
  End;
  If Paused <> 0 Then
  Begin
    { en pause : Menu ou A reprend, Affichage pose la question }
    PadL := 0; PadR := 0; PadJ := 0; PadF := 0;
    If (Nw And (GB_A Or GB_MENU)) <> 0 Then
    Begin
      PadIgn := B;
      Paused := 0; PadB1 := ''; PadB2 := '';
      Msg := 'Manette : stick ou croix (courir), A (sauter), B ou X (bulle).';
      LastMs := SndNow;
      SetMarks;
      Redraw;
      Exit;
    End;
  End
  Else
  Begin
    { course : stick gauche (zone morte) ou croix ; saut : A ou croix
      haut ; bulle : B ou X (tenus, et l'appui est garde pour le pas
      suivant comme une touche) }
    X := GpSt[2];
    B := B And Not PadIgn;
    PadL := Ord((X < -GP_DZ) Or ((B And GB_LEFT) <> 0) Or ((GpSt[10] >= 5) And (GpSt[10] <= 7)));
    PadR := Ord((X > GP_DZ) Or ((B And GB_RIGHT) <> 0) Or ((GpSt[10] >= 1) And (GpSt[10] <= 3)));
    If (PadL <> 0) And (PadR <> 0) Then
    Begin
      PadL := 0; PadR := 0;
    End;
    PadJ := Ord((B And (GB_A Or GB_UP)) <> 0);
    PadF := Ord((B And (GB_B Or GB_X)) <> 0);
    If (Nw And (GB_A Or GB_UP)) <> 0 Then JumpReq := 1;
    If (Nw And (GB_B Or GB_X)) <> 0 Then FireReq := 1;
    If (Nw And GB_MENU) <> 0 Then
    Begin
      If (State <> S_OVER) And (State <> S_WIN) Then
      Begin
        PadL := 0; PadR := 0; PadJ := 0; PadF := 0;
        Msg := 'Pause.';
        PadPause('', '');
      End;
      Exit;
    End;
  End;
  { partie finie : A rejoue (apres un instant, pour voir le bandeau) }
  If ((State = S_OVER) Or (State = S_WIN)) And ((Nw And GB_A) <> 0) And (StT > 40) Then
  Begin
    PadIgn := B;
    Paused := 0; PadB1 := ''; PadB2 := '';
    NewGame(0);
    SetMarks;
    Redraw;
    Exit;
  End;
  { Affichage : nouvelle partie (confirmee si une partie est en cours) }
  If (Nw And GB_VIEW) <> 0 Then
  Begin
    If GameRunning Then
    Begin
      PadL := 0; PadR := 0; PadJ := 0; PadF := 0;
      PadAsk := 1;
      Msg := 'Abandonner la partie ? A : oui ; B ou Menu : non.';
      PadPause('NOUVELLE PARTIE ?', 'A ou Affichage : oui    B ou Menu : non');
    End
    Else
    Begin
      Paused := 0; PadB1 := ''; PadB2 := '';
      NewGame(0);
      SetMarks;
      Redraw;
    End;
  End;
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
    WM_TIMER :
      If Lo16(Mp1) = 1 Then
      Begin
        { manette lue seulement quand le jeu tourne (ni menu, ni boite, ni autre fenetre active) }
        If (Modal = 0) And (MenuUp = 0) And (Client <> 0) And (WinQueryActiveWindow(HWND_DESKTOP) = Frame) Then PadPoll
        Else PadQuiet;
        { musique et bruitages : tant que le jeu, un de ses menus ou une de ses boites est devant }
        SndPump((Modal <> 0) Or (MenuUp <> 0) Or (WinQueryActiveWindow(HWND_DESKTOP) = Frame));
        TimerTick;
      End;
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
  Reach : Array[0..NCell - 1] Of Byte;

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

{ surface ou l'on peut se tenir : case vide au-dessus d'une case pleine }
Function Surf(C, R : LongInt) : Boolean;
Begin
  Surf := (R >= 4) And (R <= MH - 2) And (C >= 2) And (C < MW - 2) And (TileAt(C, R) = T_EMPTY) And
          (TileAt(C, R + 1) <> T_EMPTY);
End;

{ cases de surface atteignables depuis le depart (courir, sauter de 4 rangees, tomber) }
Function ReachAll : LongInt;
Var C, R, C2, R2, N, Chg, D : LongInt;
Begin
  For C := 0 To NCell - 1 Do Reach[C] := 0;
  Reach[StartY * MW + StartX] := 1;
  Repeat
    Chg := 0;
    For R := 4 To MH - 2 Do
      For C := 2 To MW - 3 Do
        If Reach[R * MW + C] <> 0 Then
        Begin
          For D := -1 To 1 Do
          Begin
            C2 := C + D;
            If (C2 < 2) Or (C2 > MW - 3) Then Continue;
            { courir sur la meme rangee }
            If Surf(C2, R) And (Reach[R * MW + C2] = 0) Then
            Begin
              Reach[R * MW + C2] := 1; Chg := 1;
            End;
            { tomber du bord }
            If (D <> 0) And (TileAt(C2, R + 1) = T_EMPTY) Then
            Begin
              R2 := R + 1;
              While (R2 < MH - 1) And Not Surf(C2, R2) Do Inc(R2);
              If Surf(C2, R2) And (Reach[R2 * MW + C2] = 0) Then
              Begin
                Reach[R2 * MW + C2] := 1; Chg := 1;
              End;
            End;
          End;
          { sauter : jusqu'a 4 rangees plus haut, une case de cote }
          For R2 := R - 4 To R - 1 Do
            For D := -1 To 1 Do
              If Surf(C + D, R2) And (Reach[R2 * MW + C + D] = 0) Then
              Begin
                Reach[R2 * MW + C + D] := 1; Chg := 1;
              End;
        End;
  Until Chg = 0;
  N := 0;
  For C := 0 To NCell - 1 Do
    If Reach[C] <> 0 Then Inc(N);
  ReachAll := N;
End;

Procedure Steps(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do GameStep;
End;

{ mode d'essai : le niveau sans ennemis, en jeu }
Procedure Bare(N : LongInt);
Begin
  StartLevel(N);
  { un ennemi fantome (compte comme prisonnier) : le niveau ne se termine pas }
  NEn := 1; EOn[0] := 2; EX[0] := 0; EY[0] := 0;
  State := S_PLAY; StT := 0; UfoY := UfoLandY; Banner := '';
  ClearObjects;
End;

Procedure HoldKey(K, N : LongInt);
Var I : LongInt;
Begin
  For I := 1 To N Do
  Begin
    KeyT[0] := 0; KeyT[1] := 0;
    If K >= 0 Then KeyT[K] := 14;
    GameStep;
  End;
End;

Procedure RunTests;
Var N, K, C, R, Tot, Ne, Np, S0, Lv, Won, Cnt, Top, MaxSt, St, V, E, Mx, Mx2, Mx3, Nz, Sil, Run : LongInt;
  S : String;
Begin
  TOk := 0; TBad := 0; Mx2 := 0;
  Log('MARSIEN /TEST : Les bulles du marsien');
  InitPal;
  Seed := 1234; Speed := 1; AutoAll := 0; GodMode := 0; Lives := 3; Score := 0; NextLife := 30000;
  { TEST1 : les niveaux }
  Tot := 0; Ne := 0;
  For N := 0 To NLev - 1 Do
  Begin
    Np := 0;
    For R := 0 To MH - 1 Do
    Begin
      S := LevRow[N * MH + R];
      If Length(S) <> MW Then Bad('niveau ' + IStr(N + 1) + ' rangee ' + IStr(R) + ' de ' + IStr(Length(S)));
      For C := 1 To Length(S) Do
        If S[C] = 'P' Then Inc(Np);
    End;
    If Np <> 1 Then Bad('niveau ' + IStr(N + 1) + ' : ' + IStr(Np) + ' departs');
    LoadLevel(N);
    For R := 3 To MH - 1 Do
      If (Tile[R * MW] <> T_WALL) Or (Tile[R * MW + MW - 1] <> T_WALL) Then Bad('niveau ' + IStr(N + 1) + ' mur ouvert');
    For C := 0 To MW - 1 Do
    Begin
      If Tile[(MH - 1) * MW + C] <> T_WALL Then Bad('niveau ' + IStr(N + 1) + ' sol ouvert');
      If (Tile[3 * MW + C] <> T_WALL) <> ((C >= 14) And (C <= 17)) Then Bad('niveau ' + IStr(N + 1) + ' toit');
    End;
    If (NEn < 4) Or (NEn > MaxEn) Then Bad('niveau ' + IStr(N + 1) + ' : ' + IStr(NEn) + ' ennemis');
    Ne := Ne + NEn;
    K := ReachAll;
    Cnt := 0;
    For C := 0 To NCell - 1 Do
      If Surf(C Mod MW, C Div MW) Then Inc(Cnt);
    If K < Cnt Then Bad('niveau ' + IStr(N + 1) + ' : ' + IStr(Cnt - K) + ' cases de plate-forme hors d''atteinte');
    { chaque ennemi au sol se tient au-dessus d'une surface atteignable }
    For K := 0 To NEn - 1 Do
      If EK[K] <> E_DRONE Then
      Begin
        C := EX[K] Div F16 Div TS; R := EY[K] Div F16 Div TS - 1;
        While (R < MH - 1) And Not Surf(C, R) Do Inc(R);
        If Reach[R * MW + C] = 0 Then Bad('niveau ' + IStr(N + 1) + ' : ennemi ' + IStr(K) + ' hors d''atteinte');
      End;
    Tot := Tot + Cnt;
  End;
  Verdict(1, IStr(NLev) + ' niveaux 32 x 22, ' + IStr(Ne) + ' ennemis, ' + IStr(Tot) +
          ' cases de plate-forme toutes atteignables');
  { TEST2 : saut a travers une plate-forme, chute du bord, murs }
  Bare(0);
  If (PY <> 21 * TS * F16) Or (POnGround = 0) Then Bad('depart pas au sol : ' + IStr(PY Div F16));
  PX := (5 * TS + 8) * F16;
  JumpReq := 1; GameStep;
  Top := PY;
  For K := 1 To 60 Do
  Begin
    GameStep;
    If PY < Top Then Top := PY;
  End;
  If (21 * TS * F16 - Top) Div F16 < 66 Then Bad('saut trop bas : ' + IStr((21 * TS * F16 - Top) Div F16) + ' points');
  If PY <> 17 * TS * F16 Then Bad('pas pose sur la plate-forme : ' + IStr(PY Div F16));
  S0 := (21 * TS * F16 - Top) Div F16;
  { courir a droite : le bord de la plate-forme (colonne 9), chute au sol }
  HoldKey(1, 60);
  If PY <> 21 * TS * F16 Then Bad('pas retombe au sol : ' + IStr(PY Div F16));
  { contre le mur de gauche }
  HoldKey(0, 300);
  If PX <> (2 * TS + 6) * F16 Then Bad('mur de gauche : ' + IStr(PX Div F16));
  HoldKey(1, 400);
  If PX <> ((MW - 2) * TS - 6) * F16 Then Bad('mur de droite : ' + IStr(PX Div F16));
  { le toit arrete la tete }
  Bare(0);
  PX := 20 * TS * F16; PY := 6 * TS * F16; POnGround := 1;
  Tile[6 * MW + 20] := T_PLAT; Tile[6 * MW + 19] := T_PLAT;
  JumpReq := 1;
  Top := PY;
  For K := 1 To 40 Do
  Begin
    GameStep;
    If PY < Top Then Top := PY;
  End;
  If Top Div F16 - 15 < 4 * TS Then Bad('la tete passe le toit : ' + IStr(Top Div F16));
  Verdict(2, 'saut de ' + IStr(S0) + ' points a travers la plate-forme, chute du bord, murs et toit');
  { TEST3 : bulle, capture, soucoupe, bonus }
  Bare(0);
  Score := 0;
  NEn := 1; EK[0] := E_ROBOT; EOn[0] := 1; EX[0] := (8 * TS) * F16; EY[0] := 21 * TS * F16; EVX[0] := 0;
  EVY[0] := 0; EGround[0] := 1; EFace[0] := 1; EAngry[0] := 0; EAnim[0] := 0;
  PX := (5 * TS) * F16; PFace := 1;
  FireReq := 1; GameStep;
  K := 0;
  While (K < 20) And (EOn[0] = 1) Do
  Begin
    GameStep; Inc(K);
  End;
  If EOn[0] <> 2 Then Bad('robot pas emprisonne (EOn ' + IStr(EOn[0]) + ')');
  Ne := K;
  If Score <> 100 Then Bad('score de capture ' + IStr(Score));
  { fuir vers la gauche pendant que la bulle monte }
  PX := (3 * TS) * F16;
  K := 0;
  While (K < 600) And (Beamed = 0) Do
  Begin
    GameStep; Inc(K);
  End;
  If Beamed <> 1 Then Bad('prisonnier pas aspire par la soucoupe');
  If Score <> 1100 Then Bad('score apres la soucoupe ' + IStr(Score));
  If (State <> S_CLEAR) Then Bad('niveau pas termine (etat ' + IStr(State) + ')');
  St := K;
  Cnt := 0;
  For C := 0 To MaxIt - 1 Do
    If IOn[C] <> 0 Then Inc(Cnt);
  If Cnt <> 1 Then Bad(IStr(Cnt) + ' bonus lache(s)');
  Steps(60);
  Np := -1;
  For C := 0 To MaxIt - 1 Do
    If IOn[C] <> 0 Then Np := C;
  If Np < 0 Then Bad('bonus disparu')
  Else
  Begin
    If IVY[Np] <> 999 Then Bad('bonus pas pose : ' + IStr(IY[Np] Div F16));
    { le bonus tombe par la trappe sur la plate-forme de la rangee 6 }
    If IY[Np] <> 6 * TS * F16 Then Bad('bonus a la hauteur ' + IStr(IY[Np] Div F16));
    PX := IX[Np]; PY := IY[Np]; POnGround := 1;
    GameStep;
    If IOn[Np] <> 0 Then Bad('bonus pas ramasse');
    If Score <= 1100 Then Bad('bonus sans points');
  End;
  Verdict(3, 'capture en ' + IStr(Ne) + ' pas, soucoupe apres ' + IStr(St) + ' pas, score ' + IStr(Score));
  { TEST4 : contact avec un ennemi }
  Bare(0);
  Lives := 3;
  NEn := 1; EK[0] := E_BLOB; EOn[0] := 1; EX[0] := PX + 20 * F16; EY[0] := PY; EVX[0] := 0; EVY[0] := 0;
  EGround[0] := 1; EFace[0] := -1; ETimer[0] := 500; EAngry[0] := 0;
  HoldKey(1, 30);
  If PDead = 0 Then Bad('pas de contact');
  Steps(80);
  If Lives <> 2 Then Bad('vies : ' + IStr(Lives));
  If PInv = 0 Then Bad('pas d''invulnerabilite au retour');
  EX[0] := PX; EY[0] := PY;
  GameStep;
  If PDead <> 0 Then Bad('touche pendant l''invulnerabilite');
  Lives := 1; PInv := 0; EX[0] := PX; EY[0] := PY; ETimer[0] := 500;
  Steps(80);
  If State <> S_OVER Then Bad('pas de fin de partie (etat ' + IStr(State) + ')');
  Verdict(4, 'vie perdue au contact, retour protege, fin de partie a 0 vie');
  { TEST5 : la demonstration (invincible) termine les 5 niveaux }
  AutoAll := 1; GodMode := 1;
  NewGame(0);
  K := 0; Lv := 0; Won := 0; MaxSt := 0; S := '';
  While (K < 60000) And (State <> S_WIN) Do
  Begin
    GameStep; Inc(K);
    If K Mod 7 = 0 Then RenderFrame;
    If Level <> Lv Then
    Begin
      S := S + ' ' + IStr(K - MaxSt);
      MaxSt := K; Lv := Level;
    End;
  End;
  If State <> S_WIN Then Bad('niveau ' + IStr(Level + 1) + ' pas fini apres ' + IStr(K) + ' pas (' +
                             IStr(EnemiesLeft) + ' ennemis)')
  Else S := S + ' ' + IStr(K - MaxSt);
  Verdict(5, 'les 5 niveaux finis en ' + IStr(K) + ' pas (' + S + ' ), score ' + IStr(Score));
  AutoAll := 0; GodMode := 0;
  { 6 : musique : une boucle entiere de 24 mesures, niveaux, silences,
    retour au debut ; melange avec un bruitage dans l'anneau }
  MakeSounds;
  MusInit;
  MusicOn := 1;
  Mx := 0; Nz := 0; Sil := 0; Run := 0;
  For K := 0 To NBar * 8 * MStep - 1 Do
  Begin
    V := MusSample(E);
    If Abs(V) > Mx Then Mx := Abs(V);
    If Abs(E) > Mx2 Then Mx2 := Abs(E);
    If V <> 0 Then
    Begin
      Inc(Nz);
      Run := 0;
    End
    Else
    Begin
      Inc(Run);
      If Run > Sil Then Sil := Run;
    End;
  End;
  If (Mx < 20) Or (Mx > 120) Then Bad('niveau de la musique ' + IStr(Mx));
  If Nz < NBar * 8 * MStep * 9 Div 10 Then Bad('musique trop souvent muette (' + IStr(Nz) + ')');
  If Sil > SndRate Div 10 Then Bad('silence de ' + IStr(Sil) + ' echantillons');
  If (MStepN <> 0) Or (MSmp <> 0) Then Bad('la boucle ne revient pas au debut (' + IStr(MStepN) + ')');
  { bruitage dans le flux : rien n'est joue (TestMode), mais l'anneau se remplit sans debordement }
  FxPos := SndOfs[SN_DIE]; FxEnd := FxPos + SndLen[SN_DIE]; Fed := 0; LastL := 0; LastR := 0;
  Synth(4000);
  If FxPos <> SndOfs[SN_DIE] + 4000 Then Bad('bruitage non melange');
  Mx3 := 0;
  For K := 0 To 4000 * 8 - 1 Do
  Begin
    V := RdB(LongInt(@SRing) + K * 2) Or (RdB(LongInt(@SRing) + K * 2 + 1) Shl 8);
    If V > 32767 Then V := V - 65536;
    If Abs(V) > Mx3 Then Mx3 := Abs(V);
  End;
  If (Mx3 = 0) Or (Mx3 > 127 * 200) Then Bad('anneau : crete ' + IStr(Mx3));
  Verdict(6, 'musique : crete ' + IStr(Mx) + ', echo ' + IStr(Mx2) + ', plus long silence ' + IStr(Sil) +
          ' ech., anneau ' + IStr(Mx3));
  Log('MARSIEN /TEST : ' + IStr(TOk) + '/6');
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

Procedure MWd(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Procedure MenuOpen;
Begin
  MStk[MDepth] := MenuLen; MCnt[MDepth] := 0;
  Inc(MDepth);
  MWd(0); MWd(0); MWd(0);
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
  MWd(Style_); MWd(Attr); MWd(Id);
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
  MSep;
  MItem(MIS_TEXT, 0, CM_PAUSE, 'P~ause' + Chr(9) + 'P');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_SPD0, 'Jeu ~lent');
  MItem(MIS_TEXT, 0, CM_SPD1, 'Jeu ~normal');
  MItem(MIS_TEXT, 0, CM_SPD2, 'Jeu ~rapide');
  MSep;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_TEXT, 0, CM_MUSIC, '~Musique');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + 'm~onstration');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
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
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos des Bulles du marsien');
  MenuClose;
  MenuClose;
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
  Flg, Sw, Sh, FrW, FrH, M, K, E, X, Y, Lv0 : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '-'; Banner := ''; Banner2 := ''; Tick := 0; Client := 0; Frame := 0; Frm := 0;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Modal := 0; Paused := 0; AutoAll := 0; GodMode := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; Speed := 1; Best := 0;
  MdmFn := 0; FontH := 0; Lv0 := 0; JumpReq := 0; FireReq := 0;
  MusicOn := 1; FnStream := 0; FnFeed := 0; FnStop := 0; StreamOn := 0; StrRetry := 0;
  FxPos := 0; FxEnd := 0; FxPri := 0; Fed := 0;
  For K := 0 To 1 Do KeyT[K] := 0;
  For K := 0 To NCell - 1 Do PrevMark[K] := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If (Length(S) > 8) And (Copy(S, 1, 8) = '/NIVEAU:') Then
    Begin
      Val(Copy(S, 9, 20), Lv0, E);
      Lv0 := Lv0 - 1;
      If (Lv0 < 0) Or (Lv0 >= NLev) Then Lv0 := 0;
    End;
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then
    Begin
      SoundOn := 0;
      MusicOn := 0;
    End;
    If S = '/NOMUSIC' Then MusicOn := 0;
    If S = '/TEST' Then TestMode := 1;
  End;
  PadOk := 0; GpMod := 0; PadUse := 0; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0; PadPend := 0;
  PadAsk := 0; RumbleT := 0; RumbleBig := 0; PadL := 0; PadR := 0; PadJ := 0; PadF := 0; PadB1 := ''; PadB2 := '';
  PadIgn := 0;
  If TestMode <> 0 Then
  Begin
    SoundOn := 0;
    RunTests;
    Halt(0);
  End;
  PadUse := 1;
  PadLoad;
  If PadOk = 0 Then PadUse := 0
  Else
  Begin
    { manette deja branchee : les messages de la premiere partie la citent }
    FillChar(GpSt, SizeOf(GpSt), 0);
    If (GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0) = 0) And (GpSt[0] = 1) Then
    Begin
      PadConn := 1;
      PadPrev := GpSt[1];
    End;
  End;
  MakeSounds;
  MdmInit;
  MusInit;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitPal;
  Dummy := WinRegisterClass(Hab, Z('MARSIEN'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('MARSIEN'), Z2('Les bulles du marsien'), 0, 0, 0,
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
  NewGame(Lv0);
  SetMarks;
  LastMs := SndNow; AccMs := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 30);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  SndStop;
  Dummy := WinDestroyWindow(Frame);
END.
