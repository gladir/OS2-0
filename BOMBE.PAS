{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: BOMBE - L'homme a la bombe, jeu d'action dans une grille
                (poser des bombes, casser des briques, trouver la sortie)
                pour le Presentation Manager d'OS2-Zero (dossier Jeux du
                bureau).
}

Program BOMBE;

{$R-,S-,I-}

{ Compilation : OS2PC BOMBE.PAS   (produit BOMBE.EXE)

  L'homme a la bombe (demande 407) reprend les regles des jeux de
  poseurs de bombes dans une grille, dans l'esprit du Bomberman de
  Hudson Soft, mais avec une apparence propre a OS2-Zero : l'artificier
  au casque de chantier jaune et a la salopette verte, les huit sortes
  d'ennemis (goutte, champignon, fantome, herisson, citrouille, meduse,
  tornade, spectre), les colonnes de pierre rondes, les bombes a ruban,
  les flammes, la trappe de sortie, les bonus, les quatre decors (pre,
  automne, neige, desert) et les sons sont dessines et composes par le
  programme (aucun fichier d'images ni de sons). Aucun personnage, dessin,
  niveau ni musique du jeu d'origine n'est repris.

  Le terrain : une grille de 15 x 13 cases de 28 points. La bordure est
  faite de blocs de pierre ; a l'interieur, une colonne de pierre sur
  deux cases paires (damier), indestructible. Les briques sont placees
  au hasard (jamais sur les trois cases du depart), avec sous l'une
  d'elles la sortie et sous d'autres les bonus.

  Regles (mode Aventure) :
  - Espace pose une bombe sur la case ou se trouve le milieu du joueur ;
    une seule au depart (le bonus Bombe en ajoute une). Elle eclate au
    bout de 3 secondes en croix ; la flamme va a une case au depart (le
    bonus Flamme l'allonge d'une case).
  - La flamme s'arrete a la premiere colonne ou au premier bloc ; elle
    detruit la premiere brique touchee (et s'y arrete), tue le joueur et
    les ennemis qu'elle touche, et fait eclater en chaine les bombes
    qu'elle atteint.
  - On ne traverse pas une bombe, sauf celle qu'on vient de poser tant
    qu'on ne l'a pas quittee (le bonus Passe-bombe permet de les
    traverser toutes). Les ennemis ne traversent pas les bombes.
  - Bonus caches sous les briques : Bombe (+1 bombe), Flamme (+1 case de
    portee), Vitesse, Detonateur (les bombes n'eclatent plus seules :
    Entree fait eclater la plus ancienne), Passe-muraille (traverser les
    briques), Passe-bombe, Ignifuge (les flammes ne brulent plus),
    Invincibilite (30 secondes : ni flammes ni ennemis), Vie
    supplementaire. Bonus pris : 1000 points.
  - La sortie (une trappe) est cachee sous une brique ; elle ne s'ouvre
    que quand tous les ennemis sont vaincus ; il faut alors marcher
    dessus. Faire eclater une bombe sur la sortie decouverte ou sur un
    bonus (qui est alors detruit) fait sortir de la trappe ou du bonus
    quatre ennemis d'une sorte plus forte que ceux du niveau.
  - Minuterie de niveau (200 secondes en Normal) : a zero, cinq spectres
    (rapides, ruses, qui traversent les briques) arrivent et tous les
    ennemis accelerent.
  - Toucher un ennemi ou une flamme coute une vie : le niveau recommence
    avec une nouvelle grille ; les bonus Detonateur, Passe-muraille,
    Passe-bombe, Ignifuge et Invincibilite sont perdus (le nombre de
    bombes, la portee et la vitesse sont gardes). Trois vies (cinq en
    Facile, deux en Difficile), une de plus tous les 50000 points.
  - Points : goutte 100, champignon 200, fantome 400, herisson 800,
    citrouille 1000, meduse 2000, tornade 4000, spectre 8000 ; les
    ennemis tues par une meme explosion (chaine comprise) valent deux
    fois plus chacun que le precedent. Brique : 10 points. Sortie
    atteinte : 10 points par seconde restante.
  - Niveaux : le nombre d'ennemis, leurs sortes (plus rapides, plus
    rusees, qui passent les briques) et le nombre de briques augmentent
    avec le niveau ; le decor change tous les cinq niveaux.

  Ennemis : vitesse et intelligence propres a chaque sorte. La goutte et
  le champignon vont au hasard ; le fantome et le herisson se dirigent
  une fois sur deux vers le joueur ; la citrouille et la meduse le
  suivent par le plus court chemin quand il est assez pres ; la tornade
  est tres rapide ; le fantome, la meduse et le spectre passent a
  travers les briques.

  Bataille (Partie -> Bataille) : deux artificiers dans une grille plus
  chargee de briques, sans ennemi ni sortie ; Joueur 2 au clavier
  partage (Z Q S D ou W A S D selon le clavier, E ou Ctrl gauche pour
  la bombe, R pour le detonateur) ou l'ordinateur. Le dernier debout
  gagne la manche ; deux joueurs brules ensemble : manche nulle. Au bout
  de 2 minutes, la mort subite : des blocs tombent en spirale depuis le
  bord. Le premier a trois manches gagne la bataille.

  Clavier : fleches (marcher ; le programme lit l'etat des touches par
  KrnKbdCtl 10 du noyau, comme Lorenzo Kart : on marche tant que la
  fleche est tenue, et les deux joueurs de la Bataille peuvent appuyer
  en meme temps ; sans cela, la repetition de la touche fait avancer),
  Espace (bombe), Entree ou Ctrl droit (detonateur), P ou Echap
  (pause), F2 ou N (nouvelle partie), F3 (bataille a deux), F4
  (bataille contre l'ordinateur), D (demonstration), F1 (regles).
  Souris : boutons Nouvelle partie et Pause du panneau. Le jeu s'arrete
  tant qu'un menu est ouvert et se met en pause quand sa fenetre n'est
  plus active.

  Manette de jeu (menu Manette) : GAMEPAD.DLL est chargee au demarrage
  par DosLoadModule (le menu Manette est grise sans elle). La croix, le
  chapeau ou le stick gauche font marcher le joueur 1 ; A pose une
  bombe, B fait eclater les bombes du detonateur ; Start : pause ;
  Affichage : nouvelle partie ; X : demonstration. Vibration quand le
  joueur 1 est brule.

  Demonstration (Partie -> Demonstration, D ou /AUTO) : l'ordinateur
  joue l'Aventure. Il calcule pour chaque case quand une flamme y
  passera (bombes et chaines), fuit vers une case sure, pose une bombe
  quand elle touche une brique ou un ennemi et qu'il a un chemin pour
  s'abriter, ramasse les bonus, va a la sortie ouverte, evite les
  ennemis et ne fait pas eclater de bombe sur la sortie ni sur un bonus.
  C'est le meme joueur que l'adversaire de la Bataille contre
  l'ordinateur. Un clic, une touche ou la manette arretent la
  demonstration.

  Sons : MDM.DLL (composant Multimedia) est chargee par DosLoadModule
  (MDMPLAY) ; sans elle, ou sans carte son, le jeu est muet. Les sons
  sont fabriques en memoire au demarrage (8 bits, 11025 Hz) et melanges
  dans une ligne de temps, comme dans l'Excavateur : bombe posee,
  explosion, brique qui s'effondre, bonus, ennemi vaincu, joueur brule,
  debut et fin de niveau, sortie ouverte, temps presque ecoule, temps
  ecoule, ennemis qui sortent, vie supplementaire, manche gagnee,
  detonateur, bloc de la mort subite, partie finie.

  GAMERS.DLL (Statistiques de jeu) : GmGameStart au debut d'une partie
  d'Aventure, GmGameEnd a la fin, trophee selon le niveau atteint (or au
  niveau 8, argent au niveau 5, bronze au niveau 3).

  Reglages et meilleurs scores : BOMBE.INI, a cote de BOMBE.EXE (sons,
  manette, vibrations, numero de la manette, vitesse, difficulte, cinq
  meilleurs scores avec le niveau atteint) ; sur le CD-ROM (lecture
  seule), l'ecriture echoue sans bruit.

  Parametres : /SEED:n ; /LEVEL:n (niveau de depart) ; /AUTO
  (demonstration) ; /BATAILLE (bataille contre l'ordinateur) ;
  /BATAILLE2 (bataille a deux joueurs) ; /NOSOUND ;
  /TEST (essais sans fenetre, resultat sur le port serie COM1 : grilles,
  flammes, chaines, briques, bombes traversees, detonateur, sortie,
  bonus, minuterie, parties jouees par l'ordinateur).

  Dessin : image en memoire de 420 x 396 points en 256 couleurs (palette
  en vraies couleurs) : bandeau du haut (temps, pointage, vies), grille ;
  le fond fixe (Back) recoit les cases quand elles changent, l'image
  affichee (Fb) est refaite a chaque tic depuis le fond avec les bombes,
  flammes, briques qui brulent, ennemis et joueurs ; seules les cases
  qui ont change sont recopiees par GpiDrawBits. Les dessins des objets
  sont faits une fois au demarrage dans une planche de 16 x 6 dessins de
  28 x 28 points, avec un contour sombre ajoute par le programme.
  Pendant une boite de message, la minuterie est arretee. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_BUTTON1DOWN = $0071; WM_CHAR = $007A; WM_INITMENU = $0033; WM_MENUEND = $0035;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
  VK_DOWN = $18; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  { commandes des menus }
  CM_NEW = 101; CM_PAUSE = 102; CM_BAT2 = 103; CM_BATAI = 104; CM_DEMO = 105; CM_SCORES = 106; CM_QUIT = 107;
  CM_EASY = 201; CM_NORMAL = 202; CM_HARD = 203; CM_SLOW = 211; CM_MEDIUM = 212; CM_FAST = 213; CM_SOUND = 221;
  CM_RULES = 301; CM_KEYS = 302; CM_FOES = 303; CM_ITEMS = 304; CM_ABOUT = 305;
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, stick (zone morte) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 12000;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025; MCIERR_NO_CARD = 5053; MaxSndTick = 3;
  SN_PLACE = 0; SN_BOOM = 1; SN_BRICK = 2; SN_BONUS = 3; SN_KILL = 4; SN_DIE = 5; SN_START = 6; SN_CLEAR = 7;
  SN_EXIT = 8; SN_WARN = 9; SN_TIMEUP = 10; SN_OVER = 11; SN_SPAWN = 12; SN_LIFE = 13; SN_WIN = 14;
  SN_REMOTE = 15; SN_BLOCK = 16;
  NSnd = 17;
  AccMax = 16000; LiveMax = 44100;
  { image : bandeau du haut puis grille ; panneau a droite }
  BW = 420; BH = 396; OX = 8; OY = 8; HudH = 32;
  PnX = 440; PW = 176;
  CWant = 624; CHWant = 436;
  { grille : 15 x 13 cases de 28 points }
  GC = 15; GR = 13; CS = 28; NCell = 195;
  { planche des dessins : 16 x 6 dessins de 28 x 28 }
  SW = 448; SH = 168;
  { cases }
  TL_EMPTY = 0; TL_WALL = 1; TL_PILLAR = 2; TL_BRICK = 3; TL_BURN = 4;
  { bonus }
  IT_BOMB = 1; IT_FIRE = 2; IT_SPEED = 3; IT_REMOTE = 4; IT_WALL = 5; IT_BOMBP = 6; IT_FLAME = 7; IT_INVINC = 8;
  IT_LIFE = 9; NItem = 9; HID_EXIT = 20;
  { directions }
  D_UP = 1; D_DOWN = 2; D_LEFT = 3; D_RIGHT = 4;
  { dessins de la planche }
  SP_GRASS = 0; SP_GRASSSH = 1; SP_WALL = 2; SP_PILLAR = 3; SP_BRICK = 4; SP_BURN = 5; SP_EXIT = 9;
  SP_EXITO = 10; SP_ITEM = 12; SP_BOMB = 21; SP_FL = 24; SP_FLS = 31; SP_PL = 38; SP_PDIE = 50; SP_MON = 54;
  SP_BLOCK = 70; SP_PILLARSH = 71; NSprite = 72;
  { formes de flamme : centre, milieu horizontal, milieu vertical, bouts }
  FK_C = 0; FK_H = 1; FK_V = 2; FK_L = 3; FK_R = 4; FK_U = 5; FK_D = 6;
  { objets }
  MaxBomb = 24; FakeB = 23; MaxMon = 24; MaxPop = 12;
  { durees (tics de 40 ms a la vitesse normale) }
  FuseT = 75; FlameDur = 14; BurnDur = 16; InvincDur = 750; TPS = 25;
  { etats }
  MD_ADV = 0; MD_BATTLE = 1;
  S_INTRO = 1; S_PLAY = 2; S_DIE = 3; S_CLEAR = 4; S_OVER = 5; S_PAUSE = 6; S_ROUND = 7; S_MATCH = 8;
  WinsNeeded = 3;
  { couleurs de l'image (palette en vraies couleurs) }
  C_NONE = 0; C_WHITE = 1; C_BLACK = 2; C_OUTL = 3;
  C_GR1 = 4; C_GR2 = 5; C_GR3 = 6; C_GR4 = 7;
  C_ST1 = 8; C_ST2 = 9; C_ST3 = 10; C_ST4 = 11;
  C_SL1 = 12; C_SL2 = 13; C_SL3 = 14; C_SL4 = 15;
  C_BR1 = 16; C_BR2 = 17; C_BR3 = 18; C_MORT = 19;
  C_F1 = 20; C_F2 = 21; C_F3 = 22; C_F4 = 23;
  C_BM1 = 24; C_BM2 = 25; C_BM3 = 26; C_FUSE = 27;
  C_SK = 28; C_SKD = 29; C_HAT1 = 30; C_HAT2 = 31; C_HATL = 32; C_OV1 = 33; C_OV2 = 34; C_SH = 35; C_BOOT = 36;
  C_HAIR = 37; C_LAMP = 38;
  C_HAT1B = 39; C_HAT2B = 40; C_HATLB = 41; C_OV1B = 42; C_OV2B = 43;
  C_DR1 = 44; C_DR2 = 45; C_DR3 = 46;
  C_MU1 = 47; C_MU2 = 48; C_MU3 = 49;
  C_GH1 = 50; C_GH2 = 51;
  C_HE1 = 52; C_HE2 = 53; C_HE3 = 54;
  C_PU1 = 55; C_PU2 = 56; C_PU3 = 57;
  C_JE1 = 58; C_JE2 = 59; C_JE3 = 60;
  C_TO1 = 61; C_TO2 = 62; C_TO3 = 63;
  C_SP1 = 64; C_SP2 = 65; C_SP3 = 66; C_RED = 67;
  C_EX1 = 68; C_EX2 = 69; C_EXG1 = 70; C_EXG2 = 71; C_EXG3 = 72;
  C_IT1 = 73; C_IT2 = 74; C_IT3 = 75; C_IT4 = 76; C_IT5 = 77; C_IT6 = 78;
  C_HUD1 = 79; C_HUD2 = 80; C_HUDT = 81; C_HUDR = 82; C_HUDE = 83;
  C_BAN = 84; C_BANE = 85; C_GREEN = 86; C_SMOKE = 87; C_SMOKED = 88; C_ASH = 89; C_HEART = 90; C_PINK = 91;
  C_SHADE = 92;
  NPal = 93;
  Pal : Array[0..NPal - 1] Of LongInt = (
    $000000, $FFFFFF, $101014, $1C1A22,
    $4FA33D, $3E8A31, $33752A, $6CBF55,
    $A4A4AE, $7C7C88, $52525C, $CDCDD6,
    $8A96AA, $627088, $3C465A, $B4C0D4,
    $B9663A, $8A4527, $DE9062, $CDBC98,
    $FFF6C0, $FFD23C, $FF8C1E, $D2461E,
    $283250, $46507A, $94A0D2, $A07840,
    $F4C49C, $C8946A, $F5C81E, $C8961E, $FFE89A, $3C9646, $28703A, $E8E8F0, $6A4428,
    $6E4628, $FFFFB4,
    $E04040, $A02828, $FF9C9C, $3C64C8, $284696,
    $5AB4F0, $2878C8, $C8F0FF,
    $D23C3C, $961E1E, $F0E6C8,
    $F0F0FA, $AAB0D2,
    $8C5A32, $5A3A1E, $E6C8A0,
    $F08C1E, $B45A0A, $50A030,
    $F08CC8, $C8509C, $FFD2EE,
    $B4BEC8, $7D8791, $E6F0FA,
    $9C50DC, $64289C, $D2A0FF, $F02020,
    $6E4A28, $3C2814, $50C8FF, $C8F4FF, $1E5AB4,
    $2850A0, $5A82DC, $142864, $7A2C96, $A85AC8, $4A145E,
    $1E2850, $324678, $FFE650, $FF5050, $8CA0DC,
    $1E1E3C, $FFD23C, $50DC78, $B4B4BE, $787882, $46464E, $F03C50, $FF8CB4,
    $000000);
  { decors (tous les cinq niveaux) : herbe, touffes, ombre, clair }
  Themes : Array[0..15] Of LongInt = (
    $4FA33D, $3E8A31, $33752A, $6CBF55,
    $A8A040, $8C8230, $6E6626, $C8BE5A,
    $D2DCE6, $AAB8C8, $8C9AAC, $F0F6FA,
    $D6B470, $BE9A58, $9C7C44, $EACB8A);

Type
  PByte = ^Byte;
  TImg = Array[0..BW * BH - 1] Of Byte;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Back : TImg;
  Sheet : Array[0..SW * SH - 1] Of Byte;
  SOX, SOY : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Remap : Array[0..4 * 256 - 1] Of Byte;
  { cases a recopier : ce tic (DirtyN), le tic d'avant (DirtyO) }
  DirtyN, DirtyO : Array[0..NCell - 1] Of Byte;
  HudDirtyN, HudDirtyO, FullBlit : LongInt;
  { grille }
  Tile, Hid, Item, Fallen : Array[0..NCell - 1] Of Byte;
  BurnT, Flame, FlKind, FlId, BombAt : Array[0..NCell - 1] Of LongInt;
  ExitC, ExitShown, ExitOpen, ExitSpawnT, Theme : LongInt;
  { bombes }
  BmA, BmC, BmT, BmOwn, BmRange, BmRem, BmSeq, BmId : Array[0..MaxBomb - 1] Of LongInt;
  BmIn : Array[0..MaxBomb * 2 - 1] Of Byte;
  BombSeq, ChainSeq : LongInt;
  ChainKills : Array[0..63] Of LongInt;
  { joueurs (0 et 1) }
  PA, PX, PY, PFace, PWalk, PAcc, PDieT, PBombs, PRange, PSpdL, PRemote, PWall, PBombP, PFlame, PInvT : Array[0..1] Of LongInt;
  PWins, PAI, PIn, PCur, PPrev, AiDir, AiGoal, AiStuck, AiLastX, AiLastY, AiDet, AiWander : Array[0..1] Of LongInt;
  Hold1, Hold2 : Array[1..4] Of LongInt;
  { ennemis : 1 vivant, 2 vaincu (animation), 3 en attente de sortir }
  MA, MT, MX, MY, MD, MAcc, MDieT, MWait, MPts : Array[0..MaxMon - 1] Of LongInt;
  { points affiches }
  PopX, PopY, PopT : Array[0..MaxPop - 1] Of LongInt;
  PopS : Array[0..MaxPop - 1] Of String[8];
  { partie }
  Mode, State, Wait, Level, Lives, Score, Best, NextLife, TimeT, TimeOut, Diff, SpeedMs, Tick, StartLevel0 : LongInt;
  Seed, AutoAll, TestMode, InDlg, Round, RoundWin, SdOn, SdIdx, SdT, KbdOk, KbdPrevBits, DemoWait : LongInt;
  MaxTypeLv, KillsLv, NDeaths, NLevels, NBricks, NItems, NKills, NBombs, NExplo, NSpawned : LongInt;
  GameTicks, PanelSig, BatP2AI : LongInt;
  SdOrder : Array[0..NCell - 1] Of LongInt;
  SdN : LongInt;
  Banner, Banner2, Msg : String;
  BannerC : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  FailBuf : Array[0..63] Of Byte;
  { meilleurs scores }
  TopS, TopL : Array[0..4] Of LongInt;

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
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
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
Var S : String; K : LongInt;
Begin
  S := ''; K := 0;
  While (K < 200) And (RdB(A + K) <> 0) Do
  Begin
    S := S + Chr(RdB(A + K));
    Inc(K);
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

{ nombre sur N chiffres (zeros devant) }
Function ZStr(V, N : LongInt) : String;
Var S : String;
Begin
  S := IStr(V);
  While Length(S) < N Do S := '0' + S;
  ZStr := S;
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

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 1 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
End;

Function MinX(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinX := A Else MinX := B;
End;

Function MaxX(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxX := A Else MaxX := B;
End;

{ journal : port serie COM1 (mode /TEST) }
Procedure ComLog(S : String);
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

{ appel d'une fonction d'une DLL par son adresse (quatre parametres
  empiles ; ESP remis en place apres l'appel) }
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
{ Sons : fabriques en memoire (8 bits, 11025 Hz), melanges, joues par   }
{ MDM.DLL                                                               }
{ ==================================================================== }

Var
  SndBuf : Array[0..119999] Of Byte;
  SndOfs, SndLen : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SoundOn, MdmFn, NoiseR, LpPrev : LongInt;
  Acc : Array[0..AccMax - 1] Of LongInt;
  AccLen : LongInt;
  Live : Array[0..LiveMax - 1] Of LongInt;
  LiveOut : Array[0..2 * LiveMax - 1] Of Byte;
  LiveEnd, LiveTicks, LivePend, LiveMin, LiveCur, LiveLen, LivePlays, LiveFresh : LongInt;
  SndTick, SndDrop : LongInt;
  SndCount : Array[0..NSnd - 1] Of LongInt;

Function Tri(Ph, Vol : LongInt) : LongInt;
Begin
  Ph := Ph And $FFFF;
  If Ph < 32768 Then Tri := Ph * Vol Div 16384 - Vol
  Else Tri := Vol - (Ph - 32768) * Vol Div 16384;
End;

Procedure AccClear(Ms : LongInt);
Var K : LongInt;
Begin
  AccLen := SndRate * Ms Div 1000;
  If AccLen > AccMax Then AccLen := AccMax;
  For K := 0 To AccLen - 1 Do Acc[K] := 0;
End;

{ note ou bruit ajoute a l'accumulateur, a AtMs, pendant Ms ; frequence
  de F1 a F2 ; Kind : 0 note percussive, 1 note tenue, 2 bruit
  percussif, 3 souffle (bruit filtre en cloche), 4 bruit filtre
  percussif (choc sourd) }
Procedure AccTone(AtMs, Ms, F1, F2, Vol, Kind : LongInt);
Var K, I, St, Len, F, Ph, V, Env, Rel : LongInt;
Begin
  St := SndRate * AtMs Div 1000; Len := SndRate * Ms Div 1000;
  If Len < 2 Then Exit;
  Ph := 0; Rel := Len * 65 Div 100;
  For K := 0 To Len - 1 Do
  Begin
    I := St + K;
    If I >= AccLen Then Break;
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If Kind = 1 Then
    Begin
      If K < 60 Then Env := K * 255 Div 60
      Else If K > Rel Then Env := 255 * (Len - K) Div (Len - Rel)
      Else Env := 255 - (K * 40 Div Len);
    End
    Else If Kind = 3 Then
    Begin
      If K < Len Div 2 Then Env := K * 510 Div Len Else Env := (Len - K) * 510 Div Len;
    End
    Else
    Begin
      Env := 255 * (Len - K) Div Len;
      Env := Env * Env Div 255;
      If K < 16 Then Env := Env * K Div 16;
    End;
    If Kind >= 2 Then
    Begin
      NoiseR := (NoiseR * 1103515245 + 12345) And $7FFFFFFF;
      V := (((NoiseR Shr 16) And 255) - 128) * Vol Div 128;
      If Kind >= 3 Then
      Begin
        LpPrev := (LpPrev * 3 + V * 2) Div 4;
        V := LpPrev;
      End;
    End
    Else V := Tri(Ph, Vol);
    Acc[I] := Acc[I] + V * Env Div 255;
  End;
End;

Procedure AccBake(N : LongInt);
Var K, V : LongInt;
Begin
  SndOfs[N] := NSndBuf; SndLen[N] := 0;
  If NSndBuf + AccLen > SizeOf(SndBuf) Then Exit;
  For K := 0 To AccLen - 1 Do
  Begin
    V := Acc[K];
    If V > 127 Then V := 127;
    If V < -127 Then V := -127;
    SndBuf[NSndBuf + K] := 128 + V;
  End;
  SndLen[N] := AccLen;
  NSndBuf := NSndBuf + AccLen;
End;

Procedure MakeSounds;
Var K : LongInt;
Begin
  NSndBuf := 0; NoiseR := 4211; LpPrev := 0;
  { bombe posee : petit choc sourd et note grave }
  AccClear(110);
  AccTone(0, 40, 0, 0, 70, 4);
  AccTone(0, 90, 240, 140, 75, 0);
  AccBake(SN_PLACE);
  { explosion : grondement filtre, craquement et note qui tombe }
  AccClear(520);
  AccTone(0, 480, 0, 0, 120, 4);
  AccTone(0, 70, 0, 0, 90, 2);
  AccTone(0, 320, 110, 38, 110, 0);
  AccTone(60, 260, 0, 0, 55, 3);
  AccBake(SN_BOOM);
  { brique qui s'effondre : quatre eboulis de plus en plus faibles }
  AccClear(300);
  For K := 0 To 3 Do AccTone(K * 55, 70, 0, 0, 80 - K * 14, 4);
  AccTone(0, 40, 0, 0, 40, 2);
  AccBake(SN_BRICK);
  { bonus : arpege montant (la, re, fa diese, la) }
  AccClear(380);
  AccTone(0, 70, 880, 880, 70, 0);
  AccTone(60, 70, 1175, 1175, 70, 0);
  AccTone(120, 70, 1480, 1480, 70, 0);
  AccTone(180, 190, 1760, 1760, 75, 1);
  AccTone(180, 190, 880, 880, 25, 1);
  AccBake(SN_BONUS);
  { ennemi vaincu : cri qui descend et petit eclat }
  AccClear(240);
  AccTone(0, 30, 0, 0, 60, 2);
  AccTone(0, 220, 1700, 380, 80, 1);
  AccBake(SN_KILL);
  { joueur brule : souffle, puis glissando qui descend en tremblant }
  AccClear(900);
  AccTone(0, 160, 0, 0, 90, 3);
  For K := 0 To 6 Do AccTone(60 + K * 110, 120, 880 - K * 100, 800 - K * 100, 70, 1);
  AccBake(SN_DIE);
  { debut de niveau : re, fa diese, la, re aigu, basse de re }
  AccClear(620);
  AccTone(0, 90, 587, 587, 60, 1);
  AccTone(110, 90, 740, 740, 60, 1);
  AccTone(220, 90, 880, 880, 60, 1);
  AccTone(330, 260, 1175, 1175, 65, 1);
  AccTone(330, 260, 294, 294, 45, 1);
  AccBake(SN_START);
  { niveau reussi : la, do diese, mi, la, puis accord tenu }
  AccClear(1250);
  AccTone(0, 120, 440, 440, 65, 1);
  AccTone(120, 120, 554, 554, 65, 1);
  AccTone(240, 120, 659, 659, 65, 1);
  AccTone(360, 180, 880, 880, 65, 1);
  AccTone(560, 650, 1109, 1109, 40, 1);
  AccTone(560, 650, 880, 880, 30, 1);
  AccTone(560, 650, 659, 659, 30, 1);
  AccBake(SN_CLEAR);
  { sortie ouverte : deux coups de cloche }
  AccClear(520);
  AccTone(0, 260, 1568, 1568, 65, 0);
  AccTone(0, 200, 3136, 3136, 20, 0);
  AccTone(220, 290, 2093, 2093, 65, 0);
  AccTone(220, 200, 4186, 4186, 18, 0);
  AccBake(SN_EXIT);
  { temps presque ecoule : bip }
  AccClear(90);
  AccTone(0, 80, 1046, 1046, 55, 1);
  AccBake(SN_WARN);
  { temps ecoule : sirene a deux tons }
  AccClear(1000);
  For K := 0 To 3 Do
  Begin
    AccTone(K * 240, 120, 988, 988, 60, 1);
    AccTone(K * 240 + 120, 120, 740, 740, 60, 1);
  End;
  AccBake(SN_TIMEUP);
  { partie finie : mi, re, do, si, puis la tenu }
  AccClear(1400);
  AccTone(0, 200, 659, 659, 60, 1);
  AccTone(220, 200, 587, 587, 60, 1);
  AccTone(440, 200, 523, 523, 60, 1);
  AccTone(660, 200, 494, 494, 60, 1);
  AccTone(880, 480, 440, 440, 65, 1);
  AccTone(880, 480, 220, 220, 35, 1);
  AccBake(SN_OVER);
  { ennemis qui sortent : grognement et souffle }
  AccClear(300);
  AccTone(0, 280, 80, 150, 60, 1);
  AccTone(0, 260, 0, 0, 40, 3);
  AccBake(SN_SPAWN);
  { vie supplementaire : quatre notes rapides }
  AccClear(420);
  AccTone(0, 80, 1319, 1319, 60, 1);
  AccTone(80, 80, 1568, 1568, 60, 1);
  AccTone(160, 80, 1976, 1976, 60, 1);
  AccTone(240, 170, 2637, 2637, 60, 1);
  AccBake(SN_LIFE);
  { manche gagnee : do mi sol do mi, tenu }
  AccClear(900);
  AccTone(0, 90, 523, 523, 60, 1);
  AccTone(90, 90, 659, 659, 60, 1);
  AccTone(180, 90, 784, 784, 60, 1);
  AccTone(270, 90, 1047, 1047, 60, 1);
  AccTone(360, 480, 1319, 1319, 60, 1);
  AccTone(360, 480, 523, 523, 35, 1);
  AccBake(SN_WIN);
  { detonateur : declic }
  AccClear(60);
  AccTone(0, 12, 0, 0, 60, 2);
  AccTone(0, 30, 2000, 1600, 45, 0);
  AccBake(SN_REMOTE);
  { bloc de la mort subite : choc lourd }
  AccClear(220);
  AccTone(0, 110, 0, 0, 100, 4);
  AccTone(0, 180, 95, 55, 100, 0);
  AccBake(SN_BLOCK);
End;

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

Function LiveNow : LongInt;
Begin
  LiveNow := LiveTicks * SpeedMs * SndRate Div 1000;
End;

Function SndSmall(N : LongInt) : Boolean;
Begin
  SndSmall := (N = SN_REMOTE) Or (N = SN_WARN) Or (N = SN_BLOCK) Or (N = SN_PLACE);
End;

{ place le son N dans le melange, DelayMs apres maintenant, au volume
  Vol (256 : plein) }
Procedure SndAt(N, DelayMs, Vol : LongInt);
Var K, At, I : LongInt;
Begin
  If (N < 0) Or (N >= NSnd) Then Exit;
  If (SoundOn = 0) Or ((MdmFn = 0) And (TestMode = 0)) Or (SndLen[N] = 0) Then Exit;
  If (AutoAll <> 0) And (TestMode <> 0) Then Exit;
  If (SndTick >= MaxSndTick) And SndSmall(N) Then
  Begin
    Inc(SndDrop);
    Exit;
  End;
  Inc(SndTick);
  Inc(SndCount[N]);
  If Vol > 256 Then Vol := 256;
  If Vol <= 0 Then Exit;
  If (LivePend = 0) And (LiveNow >= LiveEnd) Then
  Begin
    For K := 0 To LiveEnd - 1 Do Live[K] := 0;
    LiveEnd := 0; LiveTicks := 0; LiveFresh := 1;
  End;
  At := LiveNow + DelayMs * SndRate Div 1000;
  If (LivePend = 0) Or (At < LiveMin) Then LiveMin := At;
  LivePend := 1;
  For K := 0 To SndLen[N] - 1 Do
  Begin
    I := At + K;
    If I >= LiveMax Then Break;
    Live[I] := Live[I] + (SndBuf[SndOfs[N] + K] - 128) * Vol Div 256;
  End;
  I := At + SndLen[N];
  If I > LiveMax Then I := LiveMax;
  If I > LiveEnd Then LiveEnd := I;
End;

Procedure SndFlush;
Var S, K, V, L, Base : LongInt;
Begin
  If LivePend = 0 Then Exit;
  S := LiveNow;
  If LiveMin < S Then S := LiveMin;
  If S < 0 Then S := 0;
  If S > LiveEnd Then S := LiveEnd;
  L := LiveEnd - S;
  For K := 0 To L - 1 Do Live[K] := Live[K + S];
  For K := L To LiveEnd - 1 Do Live[K] := 0;
  LiveEnd := L; LiveTicks := 0; LivePend := 0; LiveFresh := 0;
  Base := LiveCur * LiveMax;
  For K := 0 To L - 1 Do
  Begin
    V := Live[K];
    If V > 127 Then V := 127;
    If V < -127 Then V := -127;
    LiveOut[Base + K] := 128 + V;
  End;
  LiveLen := L; Inc(LivePlays);
  If (TestMode = 0) And (MdmFn <> 0) And (L > 0) Then
  Begin
    If MdmPlay(LongInt(@LiveOut[Base]), L, SndRate, 8, 1) = MCIERR_NO_CARD Then MdmFn := 0;
    LiveCur := 1 - LiveCur;
  End;
End;

Procedure Snd(N : LongInt);
Begin
  SndAt(N, 0, 256);
End;

{ ==================================================================== }
{ Manette de jeu (GAMEPAD.DLL) et statistiques (GAMERS.DLL)             }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT, PadDir, PadBits : LongInt;
  GpSt : Array[0..15] Of LongInt;
  GpInf : Array[0..511] Of Byte;
  GmMod, FnGmStart, FnGmEnd, FnGmAward, FnGmBest, GmId, GmReported : LongInt;

Const
  GameName = 'L''homme a la bombe';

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
  RumbleT := 0;
End;

Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (AutoAll <> 0) Then Exit;
  Dummy := DllCall(FnRumble, PadIdx, L, R, 0);
  RumbleT := T;
End;

Procedure GmLoad;
Begin
  GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; FnGmBest := 0; GmId := -1;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMERS'), LongInt(@GmMod)) <> 0 Then
  Begin
    GmMod := 0;
    Exit;
  End;
  FnGmStart := ProcOf(GmMod, 'GmGameStart'); FnGmEnd := ProcOf(GmMod, 'GmGameEnd');
  FnGmAward := ProcOf(GmMod, 'GmAward'); FnGmBest := ProcOf(GmMod, 'GmBestScore');
End;

{ debut d'une partie d'Aventure (pas en demonstration ni en essai) }
Procedure GmStart;
Begin
  GmId := -1; GmReported := 0;
  If (FnGmStart = 0) Or (AutoAll <> 0) Or (TestMode <> 0) Then Exit;
  GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
End;

{ fin de la partie : Res 1 gagnee (trophee), 0 perdue ; trophee selon
  le niveau atteint }
Procedure GmEnd;
Var Medal, Res : LongInt;
Begin
  If (GmId < 0) Or (GmReported <> 0) Then Exit;
  GmReported := 1;
  If Level >= 8 Then Medal := 1
  Else If Level >= 5 Then Medal := 2
  Else If Level >= 3 Then Medal := 3
  Else Medal := 0;
  If Medal > 0 Then Res := 1 Else Res := 0;
  Dummy := DllCall(FnGmEnd, GmId, Score, Res, GameTicks Div TPS);
  If (Medal > 0) And (FnGmAward <> 0) Then
    Dummy := DllCall(FnGmAward, GmId, Medal, Z('Niveau ' + IStr(Level) + ' atteint'), Score);
End;

{ ==================================================================== }
{ Boites de message                                                     }
{ ==================================================================== }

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

{ la minuterie est arretee tant qu'une boite est ouverte }
Procedure DlgBegin;
Begin
  Inc(InDlg);
  PadQuiet;
  If (InDlg = 1) And (Client <> 0) Then Dummy := WinStopTimer(Hab, Client, 1);
End;

Procedure DlgEnd;
Begin
  Dec(InDlg);
  If (InDlg = 0) And (Client <> 0) Then Dummy := WinStartTimer(Hab, Client, 1, SpeedMs);
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  DlgBegin;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  DlgEnd;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  DlgBegin;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  DlgEnd;
End;

{ ==================================================================== }
{ Dessin dans la fenetre (panneau, barre d'etat)                        }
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

{ texte agrandi deux fois (police du VGA) }
Procedure BigText(X, Y : LongInt; S : String; C, Bg : LongInt);
Var I, R, K, B, Run : LongInt;
Begin
  If FontH = 0 Then
  Begin
    OutTxt(X, Y + 8, S, C, Bg);
    Exit;
  End;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      K := 0;
      While K < 8 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          Run := K;
          While (K < 8) And ((B And ($80 Shr K)) <> 0) Do Inc(K);
          FBar(X + (I - 1) * 16 + Run * 2, Y + R * 2, X + (I - 1) * 16 + K * 2 - 1, Y + R * 2 + 1, C);
        End
        Else Inc(K);
    End;
End;

Procedure Button(X, Y, W, H : LongInt; S : String);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY);
End;

{ ==================================================================== }
{ Image en memoire (8 bits, palette en vraies couleurs)                 }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Procedure InitBmi;
Var I : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
  For I := 0 To NPal - 1 Do SetPal(I, Pal[I]);
End;

{ decor : herbe du niveau (tous les cinq niveaux) }
Procedure SetTheme(T : LongInt);
Var K : LongInt;
Begin
  Theme := T And 3;
  For K := 0 To 3 Do SetPal(C_GR1 + K, Themes[Theme * 4 + K]);
End;

{ point et rectangle dans l'image affichee (Y vers le bas) }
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

{ rectangle dans le fond fixe }
Procedure BRect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    For X := X1 To X2 Do Back[B + X] := C;
  End;
End;

{ texte dans l'image ou le fond (police 8 x FontH du VGA ; Sc : 1 ou 2) }
Procedure ImgText(Var Buf : TImg; X, Y : LongInt; S : String; C, Sc : LongInt);
Var I, R, K, B, Px, Py, A, D : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      If B <> 0 Then
        For K := 0 To 7 Do
          If (B And ($80 Shr K)) <> 0 Then
            For D := 0 To Sc * Sc - 1 Do
            Begin
              Px := X + ((I - 1) * 8 + K) * Sc + D Mod Sc; Py := Y + R * Sc + D Div Sc;
              If (Px >= 0) And (Px < BW) And (Py >= 0) And (Py < BH) Then
              Begin
                A := (BH - 1 - Py) * BW + Px;
                Buf[A] := C;
              End;
            End;
    End;
End;

Procedure ImgTextSh(Var Buf : TImg; X, Y : LongInt; S : String; C, Shd, Sc : LongInt);
Begin
  ImgText(Buf, X + 1, Y + 1, S, Shd, Sc);
  ImgText(Buf, X, Y, S, C, Sc);
End;

{ dessin N de la planche a (X, Y) (coin haut gauche) ; Md : 0 tel quel,
  1 couleurs du joueur 2, 2 blanc (ennemi vaincu), 3 assombri ; Opaque :
  le 0 est recopie aussi }
Procedure PutSpr(Var Buf : TImg; N, X, Y, Md : LongInt; Opaque : Boolean);
Var I, J, V, Sx, Sy, Sb, Fr, Xx, Yy, Rb : LongInt;
Begin
  If (N < 0) Or (N >= NSprite) Then Exit;
  Sx := (N Mod 16) * CS; Sy := (N Div 16) * CS; Rb := Md * 256;
  For J := 0 To CS - 1 Do
  Begin
    Yy := Y + J;
    If (Yy >= 0) And (Yy < BH) Then
    Begin
      Fr := (BH - 1 - Yy) * BW; Sb := (Sy + J) * SW + Sx;
      For I := 0 To CS - 1 Do
      Begin
        Xx := X + I;
        If (Xx >= 0) And (Xx < BW) Then
        Begin
          V := Sheet[Sb + I];
          If (V <> 0) Or Opaque Then Buf[Fr + Xx] := Remap[Rb + V];
        End;
      End;
    End;
  End;
End;

{ dessin reduit (Pct pour cent, centre en Cx, Cy) : joueur et ennemis qui
  disparaissent }
Procedure PutSprSmall(N, Cx, Cy, Pct, Md : LongInt);
Var I, J, V, Sx, Sy, W, Tx, Ty : LongInt;
Begin
  If Pct <= 0 Then Exit;
  Sx := (N Mod 16) * CS; Sy := (N Div 16) * CS;
  W := CS * Pct Div 100;
  If W < 1 Then Exit;
  For J := 0 To W - 1 Do
    For I := 0 To W - 1 Do
    Begin
      Tx := I * CS Div W; Ty := J * CS Div W;
      V := Sheet[(Sy + Ty) * SW + Sx + Tx];
      If V <> 0 Then Pix(Cx - W Div 2 + I, Cy - W Div 2 + J, Remap[Md * 256 + V]);
    End;
End;

{ ==================================================================== }
{ Cases a recopier                                                      }
{ ==================================================================== }

{ un rectangle de l'image (coordonnees de l'image) : les cases touchees }
Procedure MarkRect(X1, Y1, X2, Y2 : LongInt);
Var C, R, C1, C2, R1, R2 : LongInt;
Begin
  If Y1 < HudH Then HudDirtyN := 1;
  If Y2 < HudH Then Exit;
  If Y1 < HudH Then Y1 := HudH;
  C1 := X1 Div CS; C2 := X2 Div CS; R1 := (Y1 - HudH) Div CS; R2 := (Y2 - HudH) Div CS;
  If C1 < 0 Then C1 := 0;
  If C2 > GC - 1 Then C2 := GC - 1;
  If R1 < 0 Then R1 := 0;
  If R2 > GR - 1 Then R2 := GR - 1;
  For R := R1 To R2 Do
    For C := C1 To C2 Do DirtyN[R * GC + C] := 1;
End;

Procedure MarkCell(K : LongInt);
Begin
  If (K >= 0) And (K < NCell) Then DirtyN[K] := 1;
End;

Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := OX + X1; P[1] := CH - OY - 1 - Y2; P[2] := OX + X2 + 1; P[3] := CH - OY - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ recopie des cases marquees ce tic ou au tic d'avant (suites de cases
  d'une meme rangee en un seul GpiDrawBits) }
Procedure BlitDirty(H : LongInt);
Var R, C, C0, K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NCell - 1 Do If (DirtyN[K] <> 0) Or (DirtyO[K] <> 0) Then Inc(N);
  If (FullBlit <> 0) Or (N > 120) Then
  Begin
    BlitRect(H, 0, 0, BW - 1, BH - 1);
    FullBlit := 0;
  End
  Else
  Begin
    If (HudDirtyN <> 0) Or (HudDirtyO <> 0) Then BlitRect(H, 0, 0, BW - 1, HudH - 1);
    For R := 0 To GR - 1 Do
    Begin
      C := 0;
      While C < GC Do
      Begin
        K := R * GC + C;
        If (DirtyN[K] <> 0) Or (DirtyO[K] <> 0) Then
        Begin
          C0 := C;
          While (C < GC) And ((DirtyN[R * GC + C] <> 0) Or (DirtyO[R * GC + C] <> 0)) Do Inc(C);
          BlitRect(H, C0 * CS, HudH + R * CS, C * CS - 1, HudH + R * CS + CS - 1);
        End
        Else Inc(C);
      End;
    End;
  End;
  For K := 0 To NCell - 1 Do
  Begin
    DirtyO[K] := DirtyN[K];
    DirtyN[K] := 0;
  End;
  HudDirtyO := HudDirtyN; HudDirtyN := 0;
End;

{ ==================================================================== }
{ Planche des dessins (faits une fois au demarrage)                     }
{ ==================================================================== }

Procedure SSlot(N : LongInt);
Begin
  SOX := (N Mod 16) * CS; SOY := (N Div 16) * CS;
End;

Procedure SP(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < CS) And (Y >= 0) And (Y < CS) Then Sheet[(SOY + Y) * SW + SOX + X] := C;
End;

Function SG(X, Y : LongInt) : LongInt;
Begin
  If (X >= 0) And (X < CS) And (Y >= 0) And (Y < CS) Then SG := Sheet[(SOY + Y) * SW + SOX + X]
  Else SG := 0;
End;

Procedure SR(X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do SP(X, Y, C);
End;

{ ellipse pleine }
Procedure SE(Cx, Cy, Rx, Ry, C : LongInt);
Var Dy, W : LongInt;
Begin
  If (Rx <= 0) Or (Ry <= 0) Then
  Begin
    SP(Cx, Cy, C);
    Exit;
  End;
  For Dy := -Ry To Ry Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) * Ry * Ry + Dy * Dy * Rx * Rx <= Rx * Rx * Ry * Ry + Rx * Ry Do Inc(W);
    SR(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

Procedure SL(X1, Y1, X2, Y2, C : LongInt);
Var N, K, Dx, Dy : LongInt;
Begin
  Dx := X2 - X1; Dy := Y2 - Y1;
  N := Abs(Dx);
  If Abs(Dy) > N Then N := Abs(Dy);
  If N = 0 Then
  Begin
    SP(X1, Y1, C);
    Exit;
  End;
  For K := 0 To N Do SP(X1 + (Dx * K) Div N, Y1 + (Dy * K) Div N, C);
End;

{ contour sombre autour de ce qui n'est pas transparent }
Procedure SOutline(N : LongInt);
Var T : Array[0..CS * CS - 1] Of Byte; X, Y, V : LongInt;
Begin
  SSlot(N);
  For Y := 0 To CS - 1 Do
    For X := 0 To CS - 1 Do
    Begin
      T[Y * CS + X] := 0;
      If SG(X, Y) = 0 Then
      Begin
        V := 0;
        If (SG(X - 1, Y) <> 0) And (SG(X - 1, Y) <> C_OUTL) Then V := 1;
        If (SG(X + 1, Y) <> 0) And (SG(X + 1, Y) <> C_OUTL) Then V := 1;
        If (SG(X, Y - 1) <> 0) And (SG(X, Y - 1) <> C_OUTL) Then V := 1;
        If (SG(X, Y + 1) <> 0) And (SG(X, Y + 1) <> C_OUTL) Then V := 1;
        T[Y * CS + X] := V;
      End;
    End;
  For Y := 0 To CS - 1 Do
    For X := 0 To CS - 1 Do
      If T[Y * CS + X] <> 0 Then SP(X, Y, C_OUTL);
End;

{ copie d'un dessin dans un autre, retourne de gauche a droite }
Procedure SMirror(Src, Dst : LongInt);
Var X, Y, Sx, Sy, Dx, Dy : LongInt;
Begin
  Sx := (Src Mod 16) * CS; Sy := (Src Div 16) * CS; Dx := (Dst Mod 16) * CS; Dy := (Dst Div 16) * CS;
  For Y := 0 To CS - 1 Do
    For X := 0 To CS - 1 Do Sheet[(Dy + Y) * SW + Dx + X] := Sheet[(Sy + Y) * SW + Sx + CS - 1 - X];
End;

Procedure SCopy(Src, Dst : LongInt);
Var X, Y, Sx, Sy, Dx, Dy : LongInt;
Begin
  Sx := (Src Mod 16) * CS; Sy := (Src Div 16) * CS; Dx := (Dst Mod 16) * CS; Dy := (Dst Div 16) * CS;
  For Y := 0 To CS - 1 Do
    For X := 0 To CS - 1 Do Sheet[(Dy + Y) * SW + Dx + X] := Sheet[(Sy + Y) * SW + Sx + X];
End;

{ herbe (avec ou sans l'ombre d'un bloc au-dessus) }
Procedure DrawGrass(N, Shadow : LongInt);
Var K, X, Y : LongInt;
Begin
  SSlot(N);
  SR(0, 0, CS - 1, CS - 1, C_GR1);
  For K := 0 To 8 Do
  Begin
    X := (K * 11 + 3) Mod 25 + 1; Y := (K * 7 + 5) Mod 24 + 2;
    SP(X, Y, C_GR2); SP(X + 2, Y, C_GR2); SP(X + 1, Y + 1, C_GR2);
    SP((X + 13) Mod 26 + 1, (Y + 11) Mod 26, C_GR4);
  End;
  If Shadow <> 0 Then
  Begin
    SR(0, 0, CS - 1, 4, C_GR3);
    For X := 0 To CS - 1 Do If X Mod 2 = 0 Then SP(X, 5, C_GR3);
  End;
End;

{ bloc de pierre de la bordure : deux assises de pierres }
Procedure DrawWall(N : LongInt);
Var X : LongInt;
Begin
  SSlot(N);
  SR(0, 0, CS - 1, CS - 1, C_ST2);
  SR(0, 0, CS - 1, 1, C_ST4); SR(0, 0, 1, CS - 1, C_ST1);
  SR(0, CS - 2, CS - 1, CS - 1, C_ST3); SR(CS - 2, 0, CS - 1, CS - 1, C_ST3);
  SR(2, 13, CS - 3, 13, C_ST3); SR(2, 14, CS - 3, 14, C_ST1);
  SR(14, 2, 14, 12, C_ST3); SR(15, 2, 15, 12, C_ST1);
  SR(7, 15, 7, CS - 3, C_ST3); SR(8, 15, 8, CS - 3, C_ST1);
  SR(21, 15, 21, CS - 3, C_ST3); SR(22, 15, 22, CS - 3, C_ST1);
  For X := 0 To 4 Do
  Begin
    SP(4 + X * 5, 5 + (X Mod 2) * 3, C_ST1);
    SP(3 + X * 5, 19 + (X Mod 3) * 2, C_ST3);
  End;
End;

{ colonne de pierre ronde vue de dessus, sur l'herbe }
Procedure DrawPillar(N, Shadow : LongInt);
Begin
  DrawGrass(N, Shadow);
  SE(15, 16, 12, 11, C_GR3);
  SE(14, 14, 13, 13, C_SL3);
  SE(13, 13, 12, 12, C_SL2);
  SE(11, 11, 8, 8, C_SL1);
  SE(10, 9, 4, 3, C_SL4);
  SE(14, 14, 5, 5, C_SL2);
  SE(14, 14, 3, 3, C_SL3);
  SL(14, 6, 14, 22, C_SL3); SL(6, 14, 22, 14, C_SL3);
  SE(14, 14, 1, 1, C_SL4);
End;

{ briques : quatre assises decalees }
Procedure DrawBrick(N : LongInt);
Var K, X, X0, Y0 : LongInt;
Begin
  SSlot(N);
  SR(0, 0, CS - 1, CS - 1, C_MORT);
  For K := 0 To 3 Do
  Begin
    Y0 := K * 7;
    If K Mod 2 = 0 Then X0 := 0 Else X0 := -7;
    X := X0;
    While X < CS Do
    Begin
      SR(X + 1, Y0 + 1, X + 13, Y0 + 6, C_BR1);
      SR(X + 1, Y0 + 1, X + 13, Y0 + 1, C_BR3);
      SR(X + 1, Y0 + 6, X + 13, Y0 + 6, C_BR2);
      SR(X + 13, Y0 + 1, X + 13, Y0 + 6, C_BR2);
      X := X + 14;
    End;
  End;
  SR(0, CS - 1, CS - 1, CS - 1, C_BR2);
End;

{ brique qui brule (4 images) : fissures et flammes, puis gravats }
Procedure DrawBurn(N, F : LongInt);
Var K : LongInt;
Begin
  If F < 3 Then
  Begin
    DrawBrick(N);
    SSlot(N);
    For K := 0 To 5 + F * 4 Do SL((K * 9) Mod 26 + 1, (K * 5) Mod 24, (K * 9 + 5) Mod 26 + 1, (K * 5 + 6) Mod 26, C_BM1);
    SE(14, 16, 5 + F * 3, 4 + F * 3, C_F4);
    SE(14, 17, 3 + F * 3, 3 + F * 2, C_F3);
    SE(14, 18, 1 + F * 2, 1 + F * 2, C_F2);
    If F = 2 Then SE(14, 18, 2, 2, C_F1);
  End
  Else
  Begin
    SSlot(N);
    SR(0, 0, CS - 1, CS - 1, 0);
    For K := 0 To 11 Do SE((K * 7) Mod 22 + 3, (K * 11) Mod 20 + 4, 1 + K Mod 2, 1, C_ASH);
    For K := 0 To 4 Do SP((K * 5) Mod 20 + 5, (K * 9) Mod 18 + 6, C_F3);
  End;
End;

{ trappe de sortie : anneau de pierre, trappe de bois fermee ou portail
  bleu qui tourne }
Procedure DrawExit(N, Open, F : LongInt);
Var K, A, X, Y : LongInt;
Begin
  DrawGrass(N, 0);
  SSlot(N);
  SE(14, 14, 12, 12, C_ST3);
  SE(14, 14, 11, 11, C_ST2);
  SE(13, 13, 10, 10, C_ST1);
  If Open = 0 Then
  Begin
    SE(14, 14, 8, 8, C_EX2);
    SE(14, 14, 7, 7, C_EX1);
    For K := -2 To 2 Do SL(14 + K * 3, 8, 14 + K * 3, 20, C_EX2);
    SR(7, 10, 21, 11, C_ST3); SR(7, 17, 21, 18, C_ST3);
    SR(13, 13, 15, 15, C_BLACK);
  End
  Else
  Begin
    SE(14, 14, 8, 8, C_EXG3);
    For K := 0 To 3 Do
    Begin
      A := (K * 2 + F) Mod 8;
      Case A Of
        0 : Begin X := 0; Y := -1; End;
        1 : Begin X := 1; Y := -1; End;
        2 : Begin X := 1; Y := 0; End;
        3 : Begin X := 1; Y := 1; End;
        4 : Begin X := 0; Y := 1; End;
        5 : Begin X := -1; Y := 1; End;
        6 : Begin X := -1; Y := 0; End;
      Else
        Begin X := -1; Y := -1; End;
      End;
      SL(14, 14, 14 + X * 7, 14 + Y * 7, C_EXG1);
      SL(14 + X * 7, 14 + Y * 7, 14 + X * 7 - Y * 3, 14 + Y * 7 + X * 3, C_EXG1);
    End;
    SE(14, 14, 3, 3, C_EXG1);
    SE(14, 14, 1, 1, C_EXG2);
  End;
End;

{ bonus : plaque a biseau et symbole }
Procedure DrawItem(N, It : LongInt);
Var K, C1, C2, C3 : LongInt;
Begin
  SSlot(N);
  If (It = IT_BOMB) Or (It = IT_FIRE) Or (It = IT_SPEED) Then
  Begin
    C1 := C_IT1; C2 := C_IT2; C3 := C_IT3;
  End
  Else
  Begin
    C1 := C_IT4; C2 := C_IT5; C3 := C_IT6;
  End;
  SR(1, 1, CS - 2, CS - 2, C1);
  SR(1, 1, CS - 2, 2, C2); SR(1, 1, 2, CS - 2, C2);
  SR(1, CS - 3, CS - 2, CS - 2, C3); SR(CS - 3, 1, CS - 2, CS - 2, C3);
  SR(0, 0, CS - 1, 0, C_OUTL); SR(0, CS - 1, CS - 1, CS - 1, C_OUTL);
  SR(0, 0, 0, CS - 1, C_OUTL); SR(CS - 1, 0, CS - 1, CS - 1, C_OUTL);
  Case It Of
    IT_BOMB :
      Begin
        SE(13, 15, 7, 7, C_BLACK); SE(13, 15, 6, 6, C_BM1); SE(11, 13, 2, 2, C_BM3);
        SR(8, 15, 18, 16, C_BM2);
        SL(17, 9, 20, 6, C_FUSE); SP(21, 5, C_F2); SP(22, 4, C_F1); SP(20, 4, C_F3);
      End;
    IT_FIRE :
      Begin
        SE(14, 17, 6, 6, C_F4); SE(14, 12, 4, 6, C_F4);
        SE(14, 18, 4, 4, C_F3); SE(14, 14, 3, 4, C_F3);
        SE(14, 19, 2, 2, C_F2); SE(14, 17, 1, 2, C_F1);
        SL(14, 4, 14, 7, C_F4);
      End;
    IT_SPEED :
      Begin
        For K := 0 To 2 Do
        Begin
          SL(16 - K, 4, 9 - K, 14, C_F2);
          SL(9 - K, 14, 18 - K, 14, C_F2);
          SL(18 - K, 14, 11 - K, 24, C_F2);
        End;
        SL(17, 4, 10, 13, C_F1);
      End;
    IT_REMOTE :
      Begin
        SR(7, 14, 20, 23, C_EX1); SR(7, 14, 20, 15, C_FUSE); SR(8, 22, 20, 23, C_EX2);
        SR(13, 6, 14, 13, C_ST4); SR(9, 5, 18, 7, C_ST1);
        SE(17, 19, 2, 2, C_RED); SP(16, 18, C_WHITE);
      End;
    IT_WALL :
      Begin
        SR(5, 6, 22, 22, C_MORT);
        SR(6, 7, 13, 11, C_BR1); SR(15, 7, 21, 11, C_BR1);
        SR(6, 13, 9, 16, C_BR1); SR(11, 13, 17, 16, C_BR1); SR(19, 13, 21, 16, C_BR1);
        SR(6, 18, 13, 21, C_BR1); SR(15, 18, 21, 21, C_BR1);
        For K := 0 To 1 Do SL(3, 13 + K, 24, 13 + K, C_WHITE);
        SL(21, 10, 24, 13, C_WHITE); SL(21, 17, 24, 14, C_WHITE);
      End;
    IT_BOMBP :
      Begin
        SE(13, 15, 6, 6, C_BLACK); SE(13, 15, 5, 5, C_BM1); SE(11, 13, 2, 1, C_BM3);
        For K := 0 To 1 Do SL(3, 15 + K, 24, 15 + K, C_WHITE);
        SL(21, 12, 24, 15, C_WHITE); SL(21, 19, 24, 16, C_WHITE);
      End;
    IT_FLAME :
      Begin
        SE(14, 12, 8, 7, C_ST4); SR(6, 12, 22, 16, C_ST4);
        SL(6, 17, 14, 24, C_ST4); SL(22, 17, 14, 24, C_ST4);
        For K := 0 To 6 Do SL(7 + K, 17 + K, 21 - K, 17 + K, C_ST4);
        SE(14, 13, 6, 5, C_ST1); SR(8, 13, 20, 16, C_ST1);
        For K := 0 To 5 Do SL(8 + K, 17 + K, 20 - K, 17 + K, C_ST1);
        SE(14, 16, 3, 3, C_F3); SE(14, 13, 2, 3, C_F3); SE(14, 17, 1, 1, C_F2);
      End;
    IT_INVINC :
      Begin
        For K := 0 To 4 Do
        Begin
          SL(14, 4, 11, 12, C_F2); SL(14, 4, 17, 12, C_F2);
        End;
        SR(5, 11, 23, 13, C_F2);
        For K := 0 To 5 Do SL(6 + K, 12 + K, 22 - K, 12 + K, C_F2);
        SL(11, 18, 7, 24, C_F2); SL(12, 18, 8, 24, C_F2); SL(17, 18, 21, 24, C_F2); SL(16, 18, 20, 24, C_F2);
        SR(11, 8, 17, 18, C_F2); SR(12, 11, 16, 15, C_F1);
      End;
    IT_LIFE :
      Begin
        SE(10, 11, 4, 4, C_HEART); SE(18, 11, 4, 4, C_HEART);
        For K := 0 To 9 Do SL(6 + K Div 2, 12 + K, 22 - K Div 2, 12 + K, C_HEART);
        SE(9, 10, 1, 1, C_WHITE);
      End;
  End;
End;

{ bombe a ruban (3 grosseurs) et meche qui crepite }
Procedure DrawBomb(N, F : LongInt);
Var R : LongInt;
Begin
  SSlot(N);
  SR(0, 0, CS - 1, CS - 1, 0);
  R := 8 + F;
  SE(14, 16, R, R, C_BM1);
  SE(14, 16 + R Div 2, R - 2, R Div 2 - 1, C_BM2);
  SE(14, 16, R, 1, C_BM2);
  SR(14 - R, 15, 14 + R, 17, C_BM2);
  SP(14 - R + 3, 16, C_BM3); SP(14, 16, C_BM3); SP(14 + R - 3, 16, C_BM3);
  SE(10, 11, 3, 2, C_BM3);
  SP(9, 10, C_WHITE);
  SR(13, 16 - R - 2, 15, 16 - R, C_ST2);
  SL(14, 16 - R - 3, 17, 16 - R - 6, C_FUSE);
  SL(17, 16 - R - 6, 19, 16 - R - 6, C_FUSE);
  Case F Of
    0 : Begin SP(20, 16 - R - 7, C_F2); SP(21, 16 - R - 6, C_F3); End;
    1 : Begin SP(20, 16 - R - 6, C_F1); SP(21, 16 - R - 8, C_F2); SP(19, 16 - R - 8, C_F3); End;
  Else
    Begin SP(20, 16 - R - 7, C_F1); SP(21, 16 - R - 7, C_F2); SP(20, 16 - R - 8, C_F2); SP(22, 16 - R - 6, C_F3); End;
  End;
  SOutline(N);
End;

{ flamme : forme K (centre, milieux, bouts), grande (Big) ou petite ;
  bord dentele qui depend de la position }
Procedure DrawFlame(N, K, Big : LongInt);
Var I, W, J, L1, L2, T, C : LongInt;
Begin
  SSlot(N);
  SR(0, 0, CS - 1, CS - 1, 0);
  If Big <> 0 Then W := 11 Else W := 7;
  For J := 0 To 3 Do
  Begin
    Case J Of
      0 : C := C_F4;
      1 : C := C_F3;
      2 : C := C_F2;
    Else
      C := C_F1;
    End;
    T := W - J * (W Div 4 + 1);
    If T < 1 Then T := 1;
    For I := 0 To CS - 1 Do
    Begin
      L1 := T + ((I * 7 + J * 3) Mod 5) Div 2 - 1;
      If L1 < 1 Then L1 := 1;
      { horizontal }
      If (K = FK_C) Or (K = FK_H) Or ((K = FK_L) And (I >= 6)) Or ((K = FK_R) And (I <= 21)) Then
      Begin
        L2 := L1;
        If (K = FK_L) And (I < 12) Then L2 := L1 * (I - 5) Div 6;
        If (K = FK_R) And (I > 15) Then L2 := L1 * (22 - I) Div 6;
        If L2 > 0 Then SR(I, 14 - L2, I, 13 + L2, C);
      End;
      { vertical }
      If (K = FK_C) Or (K = FK_V) Or ((K = FK_U) And (I >= 6)) Or ((K = FK_D) And (I <= 21)) Then
      Begin
        L2 := L1;
        If (K = FK_U) And (I < 12) Then L2 := L1 * (I - 5) Div 6;
        If (K = FK_D) And (I > 15) Then L2 := L1 * (22 - I) Div 6;
        If L2 > 0 Then SR(14 - L2, I, 13 + L2, I, C);
      End;
    End;
  End;
  If K = FK_C Then
  Begin
    SE(14, 14, W, W, C_F3);
    SE(14, 14, W * 2 Div 3, W * 2 Div 3, C_F2);
    SE(14, 14, W Div 3, W Div 3, C_F1);
  End;
End;

{ l'artificier : D 1 haut, 2 bas, 3 gauche, 4 droite ; F 0 debout, 1 et
  2 pas de marche }
Procedure DrawPlayer(N, D, F : LongInt);
Var Fy1, Fy2, A1, A2 : LongInt;
Begin
  SSlot(N);
  SR(0, 0, CS - 1, CS - 1, 0);
  Fy1 := 23; Fy2 := 23; A1 := 0; A2 := 0;
  If F = 1 Then
  Begin
    Fy1 := 22; Fy2 := 24; A1 := 1; A2 := -1;
  End
  Else If F = 2 Then
  Begin
    Fy1 := 24; Fy2 := 22; A1 := -1; A2 := 1;
  End;
  If (D = D_UP) Or (D = D_DOWN) Then
  Begin
    { jambes et bottes }
    SR(9, 20, 12, Fy1, C_OV2); SR(15, 20, 18, Fy2, C_OV2);
    SR(8, Fy1, 12, Fy1 + 2, C_BOOT); SR(15, Fy2, 19, Fy2 + 2, C_BOOT);
    { bras (chemise) et mains }
    SR(5, 14 + A1, 7, 18 + A1, C_SH); SR(20, 14 + A2, 22, 18 + A2, C_SH);
    SE(6, 20 + A1, 1, 1, C_SK); SE(21, 20 + A2, 1, 1, C_SK);
    { corps : chemise et salopette }
    SR(8, 14, 19, 21, C_SH);
    SR(8, 16, 19, 21, C_OV1);
    SR(10, 14, 17, 16, C_OV1);
    SR(8, 21, 19, 21, C_OV2);
    If D = D_DOWN Then
    Begin
      SP(10, 15, C_HAT1); SP(17, 15, C_HAT1);
      SR(12, 17, 15, 19, C_OV2);
      { visage }
      SE(14, 10, 6, 5, C_SK);
      SR(10, 10, 11, 12, C_BLACK); SR(16, 10, 17, 12, C_BLACK);
      SP(10, 10, C_WHITE); SP(16, 10, C_WHITE);
      SR(13, 13, 14, 13, C_SKD);
      SP(8, 12, C_SKD); SP(19, 12, C_SKD);
      { casque }
      SE(14, 5, 9, 5, C_HAT1);
      SR(4, 7, 23, 8, C_HAT2);
      SR(6, 2, 10, 3, C_HATL);
      SE(14, 4, 2, 2, C_LAMP); SP(14, 4, C_WHITE);
    End
    Else
    Begin
      { de dos : bretelles croisees, nuque, casque }
      SL(9, 14, 18, 21, C_OV2); SL(18, 14, 9, 21, C_OV2);
      SE(14, 10, 6, 5, C_HAIR);
      SR(11, 13, 16, 14, C_SKD);
      SE(14, 7, 9, 6, C_HAT1);
      SR(4, 10, 23, 10, C_HAT2);
      SR(7, 3, 12, 4, C_HATL);
      SR(13, 2, 14, 11, C_HAT2);
    End;
  End
  Else
  Begin
    { de profil, tourne vers la droite (la gauche : dessin retourne) }
    If F = 0 Then
    Begin
      SR(11, 20, 15, 23, C_OV2); SR(11, 23, 17, 25, C_BOOT);
    End
    Else
    Begin
      SR(9, 20, 12, 22 + A1, C_OV2); SR(15, 20, 18, 22 + A2, C_OV2);
      If F = 1 Then
      Begin
        SR(16, 22, 20, 24, C_BOOT); SR(7, 23, 11, 25, C_BOOT);
      End
      Else
      Begin
        SR(16, 23, 20, 25, C_BOOT); SR(7, 22, 11, 24, C_BOOT);
      End;
    End;
    SR(9, 14, 18, 21, C_SH);
    SR(9, 16, 18, 21, C_OV1);
    SR(12, 14, 17, 16, C_OV1);
    SR(9, 21, 18, 21, C_OV2);
    SL(12, 14, 10, 17, C_OV2);
    { bras qui balance }
    SR(12 + A1 * 2, 15, 14 + A1 * 2, 19, C_SH);
    SE(13 + A1 * 2, 20, 1, 1, C_SK);
    { tete }
    SE(14, 10, 6, 5, C_SK);
    SE(11, 10, 3, 4, C_HAIR);
    SR(17, 9, 18, 11, C_BLACK); SP(17, 9, C_WHITE);
    SR(20, 11, 21, 12, C_SKD);
    SR(16, 13, 18, 13, C_SKD);
    SE(13, 5, 9, 5, C_HAT1);
    SR(5, 7, 25, 8, C_HAT2);
    SR(7, 2, 11, 3, C_HATL);
    SE(21, 5, 1, 2, C_LAMP);
  End;
  SOutline(N);
End;

{ joueur brule : 4 images (surpris, noirci, fumee, dernier filet) }
Procedure DrawPlayerDie(N, F : LongInt);
Var K : LongInt;
Begin
  SSlot(N);
  SR(0, 0, CS - 1, CS - 1, 0);
  Case F Of
    0 :
      Begin
        SCopy(SP_PL + 3, N);
        SSlot(N);
        SR(10, 10, 11, 12, C_SK); SR(16, 10, 17, 12, C_SK);
        SL(9, 9, 12, 12, C_BLACK); SL(12, 9, 9, 12, C_BLACK);
        SL(15, 9, 18, 12, C_BLACK); SL(18, 9, 15, 12, C_BLACK);
        SE(14, 14, 1, 1, C_BLACK);
      End;
    1 :
      Begin
        SE(14, 18, 8, 7, C_ASH);
        SE(14, 11, 6, 5, C_SMOKED);
        SE(14, 6, 8, 4, C_ST3);
        SP(11, 11, C_WHITE); SP(16, 11, C_WHITE);
        For K := 0 To 3 Do SE(8 + K * 4, 3 - K Mod 2, 1, 1, C_SMOKE);
      End;
    2 :
      Begin
        SE(14, 16, 9, 7, C_SMOKED);
        SE(10, 12, 5, 5, C_SMOKE); SE(18, 11, 5, 5, C_SMOKE); SE(14, 8, 5, 4, C_SMOKE);
      End;
  Else
    Begin
      SE(14, 12, 4, 4, C_SMOKE); SE(17, 7, 2, 2, C_SMOKE); SE(12, 4, 1, 1, C_SMOKE);
    End;
  End;
  If F < 3 Then SOutline(N);
End;

{ ennemis : T 1 a 8, F image de marche }
Procedure DrawMon(N, T, F : LongInt);
Var K, Y, R, C : LongInt;
Begin
  SSlot(N);
  SR(0, 0, CS - 1, CS - 1, 0);
  Case T Of
    1 :
      Begin
        { goutte bleue qui rebondit }
        If F = 0 Then
        Begin
          SE(14, 17, 9, 8, C_DR2); SE(13, 16, 8, 7, C_DR1);
          For K := 0 To 7 Do SR(14 - K Div 2 - 1, 4 + K, 14 + K Div 2, 4 + K, C_DR1);
          SE(10, 13, 2, 3, C_DR3);
          SE(11, 17, 2, 2, C_WHITE); SE(17, 17, 2, 2, C_WHITE);
          SP(12, 17, C_BLACK); SP(18, 17, C_BLACK); SP(12, 18, C_BLACK); SP(18, 18, C_BLACK);
          SR(13, 21, 15, 21, C_DR2);
        End
        Else
        Begin
          SE(14, 19, 11, 7, C_DR2); SE(13, 18, 10, 6, C_DR1);
          For K := 0 To 6 Do SR(14 - K Div 2 - 1, 7 + K, 14 + K Div 2, 7 + K, C_DR1);
          SE(9, 15, 3, 2, C_DR3);
          SE(10, 19, 2, 2, C_WHITE); SE(18, 19, 2, 2, C_WHITE);
          SP(11, 19, C_BLACK); SP(19, 19, C_BLACK); SP(11, 20, C_BLACK); SP(19, 20, C_BLACK);
          SR(12, 23, 16, 23, C_DR2);
        End;
      End;
    2 :
      Begin
        { champignon rouge a pois qui trottine }
        SR(9, 14, 19, 23, C_MU3);
        SR(17, 14, 19, 23, C_HE3);
        SR(10, 17, 11, 19, C_BLACK); SR(16, 17, 17, 19, C_BLACK);
        SR(12, 21, 15, 21, C_MU2);
        If F = 0 Then
        Begin
          SR(8, 24, 12, 26, C_MU2); SR(16, 24, 20, 26, C_MU2);
        End
        Else
        Begin
          SR(7, 23, 11, 25, C_MU2); SR(17, 24, 21, 26, C_MU2);
        End;
        SE(14, 11, 13, 8, C_MU2); SE(14, 10, 12, 7, C_MU1);
        SR(1, 12, 27, 14, 0);
        SR(2, 11, 26, 12, C_MU2);
        SE(8, 7, 2, 2, C_MU3); SE(17, 5, 3, 2, C_MU3); SE(22, 9, 2, 1, C_MU3); SE(12, 10, 1, 1, C_MU3);
      End;
    3 :
      Begin
        { fantome blanc, bas ondule }
        SE(14, 11, 10, 9, C_GH1);
        SR(4, 11, 24, 21, C_GH1);
        SR(20, 8, 24, 21, C_GH2);
        For K := 0 To 4 Do
        Begin
          Y := 22 + ((K + F) Mod 2) * 2;
          SR(4 + K * 4, 21, 7 + K * 4, Y, C_GH1);
        End;
        SE(10, 11, 2, 3, C_BLACK); SE(17, 11, 2, 3, C_BLACK);
        SP(10, 10, C_WHITE); SP(17, 10, C_WHITE);
        SE(14, 17, 2, 1 + F, C_BLACK);
      End;
    4 :
      Begin
        { herisson brun aux piquants }
        For K := 0 To 6 Do
        Begin
          SL(5 + K * 3, 11, 3 + K * 3 + F, 3 + (K Mod 2) * 2, C_HE2);
          SL(6 + K * 3, 11, 4 + K * 3 + F, 3 + (K Mod 2) * 2, C_HE2);
        End;
        SE(14, 16, 11, 8, C_HE1);
        SE(13, 13, 9, 4, C_HE2);
        SE(19, 18, 6, 5, C_HE3);
        SR(21, 16, 22, 17, C_BLACK); SE(25, 19, 1, 1, C_BLACK);
        SR(18, 21, 21, 21, C_HE2);
        If F = 0 Then
        Begin
          SR(7, 23, 9, 25, C_HE2); SR(17, 23, 19, 25, C_HE2);
        End
        Else
        Begin
          SR(5, 23, 7, 25, C_HE2); SR(19, 23, 21, 25, C_HE2);
        End;
      End;
    5 :
      Begin
        { citrouille aux yeux qui luisent }
        SE(14, 16, 12, 10, C_PU1);
        SL(8, 8, 7, 24, C_PU2); SL(14, 6, 14, 26, C_PU2); SL(20, 8, 21, 24, C_PU2);
        SE(9, 12, 2, 2, C_PU3);
        SR(13, 2, 15, 6, C_PU3); SL(15, 3, 18, 2, C_PU3);
        If F = 0 Then C := C_F2 Else C := C_F1;
        For K := 0 To 3 Do
        Begin
          SR(8 + K Div 2, 12 + K, 11 - K Div 2, 12 + K, C);
          SR(17 + K Div 2, 12 + K, 20 - K Div 2, 12 + K, C);
        End;
        SR(8, 19, 20, 21, C);
        SR(10, 19, 11, 19, C_PU1); SR(14, 19, 15, 19, C_PU1); SR(18, 21, 19, 21, C_PU1);
      End;
    6 :
      Begin
        { meduse rose, tentacules qui ondulent }
        For K := 0 To 4 Do
          For Y := 13 To 25 Do
          Begin
            R := ((Y + K * 2 + F * 2) Div 3) Mod 2;
            SP(6 + K * 4 + R, Y, C_JE2);
            SP(7 + K * 4 + R, Y, C_JE2);
          End;
        SE(14, 11, 11, 8, C_JE2);
        SE(14, 10, 10, 7, C_JE1);
        SR(3, 14, 25, 15, C_JE2);
        SE(10, 7, 3, 2, C_JE3);
        SE(10, 11, 2, 2, C_BLACK); SE(18, 11, 2, 2, C_BLACK);
        SP(10, 10, C_WHITE); SP(18, 10, C_WHITE);
      End;
    7 :
      Begin
        { tornade grise qui tourne }
        For Y := 3 To 25 Do
        Begin
          R := 12 - (Y - 3) * 9 Div 22;
          K := ((Y + F * 3) Div 3) Mod 3;
          Case K Of
            0 : C := C_TO1;
            1 : C := C_TO2;
          Else
            C := C_TO3;
          End;
          SR(14 - R + (Y Mod 4) Div 2 - F, Y, 14 + R + (Y Mod 4) Div 2 - F, Y, C);
        End;
        SR(9, 8, 12, 10, C_WHITE); SR(16, 8, 19, 10, C_WHITE);
        SR(11, 9, 12, 10, C_BLACK); SR(16, 9, 17, 10, C_BLACK);
        SL(8, 6, 12, 7, C_BLACK); SL(20, 6, 16, 7, C_BLACK);
      End;
  Else
    Begin
      { spectre violet encapuchonne, yeux rouges }
      Y := F;
      SE(14, 9 + Y, 9, 8, C_SP1);
      For K := 0 To 14 Do SR(14 - 6 - K Div 2, 10 + K + Y, 14 + 6 + K Div 2, 10 + K + Y, C_SP1);
      SR(4, 24 + Y, 24, 25 + Y, C_SP2);
      For K := 0 To 3 Do SR(5 + K * 5, 25 + Y, 7 + K * 5, 26, 0);
      SE(14, 11 + Y, 6, 6, C_SP2);
      SE(14, 12 + Y, 5, 5, C_BLACK);
      SR(11, 11 + Y, 12, 12 + Y, C_RED); SR(16, 11 + Y, 17, 12 + Y, C_RED);
      SE(9, 6 + Y, 2, 2, C_SP3);
      SL(4, 14 + Y, 2, 20 + Y, C_SP1); SL(24, 14 + Y, 26, 20 + Y, C_SP1);
    End;
  End;
  SOutline(N);
End;

{ bloc de la mort subite : caisse de fer rivetee }
Procedure DrawBlock(N : LongInt);
Begin
  SSlot(N);
  SR(0, 0, CS - 1, CS - 1, C_ST1);
  SR(0, 0, CS - 1, 1, C_ST4); SR(0, 0, 1, CS - 1, C_ST4);
  SR(0, CS - 2, CS - 1, CS - 1, C_ST3); SR(CS - 2, 0, CS - 1, CS - 1, C_ST3);
  SL(3, 3, 24, 24, C_ST3); SL(3, 4, 23, 24, C_ST3); SL(24, 3, 3, 24, C_ST3); SL(24, 4, 4, 24, C_ST3);
  SR(3, 3, 4, 4, C_ST4); SR(23, 3, 24, 4, C_ST4); SR(3, 23, 4, 24, C_ST4); SR(23, 23, 24, 24, C_ST4);
End;

Procedure MakeSheet;
Var K, D, F : LongInt;
Begin
  FillChar(Sheet, SizeOf(Sheet), 0);
  DrawGrass(SP_GRASS, 0); DrawGrass(SP_GRASSSH, 1);
  DrawWall(SP_WALL); DrawPillar(SP_PILLAR, 0); DrawPillar(SP_PILLARSH, 1); DrawBrick(SP_BRICK);
  For K := 0 To 3 Do DrawBurn(SP_BURN + K, K);
  DrawExit(SP_EXIT, 0, 0); DrawExit(SP_EXITO, 1, 0); DrawExit(SP_EXITO + 1, 1, 1);
  For K := 1 To NItem Do DrawItem(SP_ITEM + K - 1, K);
  For K := 0 To 2 Do DrawBomb(SP_BOMB + K, K);
  For K := 0 To 6 Do
  Begin
    DrawFlame(SP_FL + K, K, 1);
    DrawFlame(SP_FLS + K, K, 0);
  End;
  For D := D_UP To D_RIGHT Do
    If D <> D_LEFT Then
      For F := 0 To 2 Do DrawPlayer(SP_PL + (D - 1) * 3 + F, D, F);
  For F := 0 To 2 Do SMirror(SP_PL + (D_RIGHT - 1) * 3 + F, SP_PL + (D_LEFT - 1) * 3 + F);
  For F := 0 To 3 Do DrawPlayerDie(SP_PDIE + F, F);
  For K := 1 To 8 Do
    For F := 0 To 1 Do DrawMon(SP_MON + (K - 1) * 2 + F, K, F);
  DrawBlock(SP_BLOCK);
End;

{ tables de couleurs : 0 telles quelles, 1 joueur 2 (casque rouge,
  salopette bleue), 2 blanc, 3 assombri }
Procedure MakeRemap;
Var K : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    Remap[K] := K;
    Remap[256 + K] := K;
    If K = 0 Then Remap[512 + K] := 0 Else Remap[512 + K] := C_WHITE;
    Remap[768 + K] := K;
  End;
  Remap[256 + C_HAT1] := C_HAT1B; Remap[256 + C_HAT2] := C_HAT2B; Remap[256 + C_HATL] := C_HATLB;
  Remap[256 + C_OV1] := C_OV1B; Remap[256 + C_OV2] := C_OV2B;
  Remap[512 + C_OUTL] := C_PINK;
End;

{ ==================================================================== }
{ Grille                                                                }
{ ==================================================================== }

Const
  { ennemis : points, vitesse (quarts de point par tic), intelligence
    (0 hasard, 1 vers le joueur une fois sur deux, 2 plus court chemin),
    traverse les briques, chance de tourner a un croisement (pour cent) }
  MonPtsT : Array[1..8] Of LongInt = (100, 200, 400, 800, 1000, 2000, 4000, 8000);
  MonSpdT : Array[1..8] Of LongInt = (3, 4, 3, 6, 5, 4, 8, 8);
  MonIntT : Array[1..8] Of LongInt = (0, 0, 1, 1, 2, 2, 1, 2);
  MonPassT : Array[1..8] Of LongInt = (0, 0, 1, 0, 0, 1, 0, 1);
  MonTurnT : Array[1..8] Of LongInt = (10, 35, 25, 25, 20, 20, 30, 15);
  { bonus principal de chaque niveau (par 16) }
  LvItemT : Array[0..15] Of LongInt = (IT_FIRE, IT_BOMB, IT_REMOTE, IT_SPEED, IT_BOMB, IT_BOMB, IT_FIRE,
                                       IT_REMOTE, IT_BOMBP, IT_WALL, IT_BOMB, IT_FIRE, IT_FLAME, IT_INVINC,
                                       IT_SPEED, IT_LIFE);

Function MonName(T : LongInt) : String;
Begin
  Case T Of
    1 : MonName := 'Goutte';
    2 : MonName := 'Champignon';
    3 : MonName := 'Fant' + Chr(147) + 'me';
    4 : MonName := 'H' + Chr(130) + 'risson';
    5 : MonName := 'Citrouille';
    6 : MonName := 'M' + Chr(130) + 'duse';
    7 : MonName := 'Tornade';
  Else
    MonName := 'Spectre';
  End;
End;

Function ItemName(It : LongInt) : String;
Begin
  Case It Of
    IT_BOMB : ItemName := 'Bombe';
    IT_FIRE : ItemName := 'Flamme';
    IT_SPEED : ItemName := 'Vitesse';
    IT_REMOTE : ItemName := 'D' + Chr(130) + 'tonateur';
    IT_WALL : ItemName := 'Passe-muraille';
    IT_BOMBP : ItemName := 'Passe-bombe';
    IT_FLAME : ItemName := 'Ignifug' + Chr(130);
    IT_INVINC : ItemName := 'Invincibilit' + Chr(130);
  Else
    ItemName := 'Vie suppl' + Chr(130) + 'mentaire';
  End;
End;

Function CI(C, R : LongInt) : LongInt;
Begin
  CI := R * GC + C;
End;

Function InGrid(C, R : LongInt) : Boolean;
Begin
  InGrid := (C >= 0) And (C < GC) And (R >= 0) And (R < GR);
End;

Function DirX(D : LongInt) : LongInt;
Begin
  If D = D_LEFT Then DirX := -1 Else If D = D_RIGHT Then DirX := 1 Else DirX := 0;
End;

Function DirY(D : LongInt) : LongInt;
Begin
  If D = D_UP Then DirY := -1 Else If D = D_DOWN Then DirY := 1 Else DirY := 0;
End;

Function RevDir(D : LongInt) : LongInt;
Begin
  Case D Of
    D_UP : RevDir := D_DOWN;
    D_DOWN : RevDir := D_UP;
    D_LEFT : RevDir := D_RIGHT;
    D_RIGHT : RevDir := D_LEFT;
  Else
    RevDir := 0;
  End;
End;

Function BitOfDir(D : LongInt) : LongInt;
Begin
  If (D >= 1) And (D <= 4) Then BitOfDir := 1 Shl (D - 1) Else BitOfDir := 0;
End;

Function DirOfBits(B : LongInt) : LongInt;
Begin
  If (B And 1) <> 0 Then DirOfBits := D_UP
  Else If (B And 2) <> 0 Then DirOfBits := D_DOWN
  Else If (B And 4) <> 0 Then DirOfBits := D_LEFT
  Else If (B And 8) <> 0 Then DirOfBits := D_RIGHT
  Else DirOfBits := 0;
End;

{ case ou se trouve le milieu d'un objet de coin (X, Y) }
Function CellAt(X, Y : LongInt) : LongInt;
Begin
  CellAt := CI((X + CS Div 2) Div CS, (Y + CS Div 2) Div CS);
End;

Function PlCell(P : LongInt) : LongInt;
Begin
  PlCell := CellAt(PX[P], PY[P]);
End;

Function Solid(K : LongInt) : Boolean;
Begin
  Solid := (Tile[K] = TL_WALL) Or (Tile[K] = TL_PILLAR) Or (Tile[K] = TL_BRICK) Or (Tile[K] = TL_BURN);
End;

{ une case du fond fixe (et son ombre sur la case du dessous) }
Procedure RenderCell(K : LongInt);
Var C, R, X, Y, Shd, S : LongInt;
Begin
  If (K < 0) Or (K >= NCell) Then Exit;
  C := K Mod GC; R := K Div GC; X := C * CS; Y := HudH + R * CS;
  Shd := 0;
  If R > 0 Then If (Tile[K - GC] = TL_WALL) Or (Tile[K - GC] = TL_PILLAR) Or (Tile[K - GC] = TL_BRICK) Then Shd := 1;
  Case Tile[K] Of
    TL_WALL :
      If Fallen[K] <> 0 Then S := SP_BLOCK Else S := SP_WALL;
    TL_PILLAR :
      If Shd <> 0 Then S := SP_PILLARSH Else S := SP_PILLAR;
    TL_BRICK : S := SP_BRICK;
  Else
    If Shd <> 0 Then S := SP_GRASSSH Else S := SP_GRASS;
  End;
  PutSpr(Back, S, X, Y, 0, True);
  If (Tile[K] = TL_EMPTY) Or (Tile[K] = TL_BURN) Then
  Begin
    If (K = ExitC) And (ExitShown <> 0) Then
    Begin
      If ExitOpen <> 0 Then S := SP_EXITO + (Tick Div 6) Mod 2 Else S := SP_EXIT;
      PutSpr(Back, S, X, Y, 0, False);
    End;
    If Item[K] <> 0 Then PutSpr(Back, SP_ITEM + Item[K] - 1, X, Y, 0, False);
  End;
  MarkCell(K);
End;

Procedure RenderCell2(K : LongInt);
Begin
  RenderCell(K);
  If K + GC < NCell Then RenderCell(K + GC);
End;

{ bandeau du haut : temps, niveau, pointage, vies (Aventure) ; manches et
  temps (Bataille) }
Procedure RenderHud;
Var S, S2 : String; Sec, C, K : LongInt;
Begin
  BRect(0, 0, BW - 1, HudH - 1, C_HUD1);
  BRect(0, 0, BW - 1, 1, C_HUD2); BRect(0, HudH - 3, BW - 1, HudH - 3, C_HUD2);
  BRect(0, HudH - 2, BW - 1, HudH - 1, C_BLACK);
  Sec := (TimeT + TPS - 1) Div TPS;
  If (Sec <= 30) Or (TimeOut <> 0) Or (SdOn <> 0) Then C := C_HUDR Else C := C_WHITE;
  If Mode = MD_ADV Then
  Begin
    ImgTextSh(Back, 8, 8, 'TEMPS', C_HUDT, C_BLACK, 1);
    ImgTextSh(Back, 56, 8, ZStr(Sec, 3), C, C_BLACK, 1);
    ImgTextSh(Back, 104, 8, 'NIVEAU', C_HUDT, C_BLACK, 1);
    ImgTextSh(Back, 160, 8, IStr(Level), C_WHITE, C_BLACK, 1);
    ImgTextSh(Back, 206, 8, ZStr(Score, 8), C_WHITE, C_BLACK, 1);
    ImgTextSh(Back, 298, 8, 'VIES', C_HUDT, C_BLACK, 1);
    ImgTextSh(Back, 338, 8, IStr(Lives), C_WHITE, C_BLACK, 1);
    PutSpr(Back, SP_PL + 3, 376, 2, 0, False);
  End
  Else
  Begin
    PutSpr(Back, SP_PL + 3, 4, 2, 0, False);
    S := '';
    For K := 1 To WinsNeeded Do If K <= PWins[0] Then S := S + '*' Else S := S + '.';
    ImgTextSh(Back, 38, 8, 'J1 ' + S, C_HUDT, C_BLACK, 1);
    If SdOn <> 0 Then S2 := 'MORT SUBITE'
    Else S2 := 'TEMPS ' + IStr(Sec Div 60) + ':' + ZStr(Sec Mod 60, 2);
    ImgTextSh(Back, (BW - Length(S2) * 8) Div 2, 8, S2, C, C_BLACK, 1);
    S := '';
    For K := 1 To WinsNeeded Do If K <= PWins[1] Then S := S + '*' Else S := S + '.';
    If PAI[1] <> 0 Then S2 := 'ORDI ' Else S2 := 'J2 ';
    ImgTextSh(Back, BW - 38 - Length(S2 + S) * 8, 8, S2 + S, C_HUDT, C_BLACK, 1);
    PutSpr(Back, SP_PL + 3, BW - 32, 2, 1, False);
  End;
  HudDirtyN := 1;
End;

Procedure RenderAll;
Var K : LongInt;
Begin
  For K := 0 To NCell - 1 Do RenderCell(K);
  RenderHud;
  FullBlit := 1;
End;

{ ==================================================================== }
{ Partie : pointage, messages                                           }
{ ==================================================================== }

Procedure Show(B1, B2 : String; C : LongInt);
Begin
  Banner := B1; Banner2 := B2; BannerC := C;
End;

Procedure Pop(X, Y : LongInt; S : String);
Var K, B : LongInt;
Begin
  B := 0;
  For K := 0 To MaxPop - 1 Do If PopT[K] < PopT[B] Then B := K;
  PopX[B] := X; PopY[B] := Y; PopT[B] := 40; PopS[B] := S;
End;

Procedure AddScore(N : LongInt);
Begin
  If Mode <> MD_ADV Then Exit;
  Score := Score + N;
  While Score >= NextLife Do
  Begin
    NextLife := NextLife + 50000;
    If Lives < 9 Then Inc(Lives);
    Msg := 'Vie suppl' + Chr(130) + 'mentaire !';
    SndAt(SN_LIFE, 80, 256);
  End;
  RenderHud;
End;

Function NumMon : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxMon - 1 Do If (MA[K] = 1) Or (MA[K] = 3) Then Inc(N);
  NumMon := N;
End;

{ ==================================================================== }
{ Construction des niveaux                                              }
{ ==================================================================== }

Procedure ClearGrid;
Var C, R, K : LongInt;
Begin
  For R := 0 To GR - 1 Do
    For C := 0 To GC - 1 Do
    Begin
      K := CI(C, R);
      If (C = 0) Or (R = 0) Or (C = GC - 1) Or (R = GR - 1) Then Tile[K] := TL_WALL
      Else If (C Mod 2 = 0) And (R Mod 2 = 0) Then Tile[K] := TL_PILLAR
      Else Tile[K] := TL_EMPTY;
      Hid[K] := 0; Item[K] := 0; Fallen[K] := 0; BurnT[K] := 0; Flame[K] := 0; FlKind[K] := 0; FlId[K] := 0;
      BombAt[K] := 0;
    End;
  For K := 0 To MaxBomb - 1 Do BmA[K] := 0;
  For K := 0 To MaxBomb * 2 - 1 Do BmIn[K] := 0;
  For K := 0 To MaxMon - 1 Do MA[K] := 0;
  For K := 0 To MaxPop - 1 Do PopT[K] := 0;
  ExitC := -1; ExitShown := 0; ExitOpen := 0; ExitSpawnT := 0; SdOn := 0; SdIdx := 0; SdT := 0; TimeOut := 0;
End;

Function StartZone(C, R : LongInt) : Boolean;
Begin
  StartZone := ((C >= 1) And (R >= 1) And (C + R <= 3));
  If Mode = MD_BATTLE Then
    If (C <= GC - 2) And (R <= GR - 2) And ((GC - 1 - C) + (GR - 1 - R) <= 3) Then StartZone := True;
End;

{ une brique au hasard qui ne cache rien (loin du depart si possible) }
Function FreeBrick(MinD : LongInt) : LongInt;
Var K, N, T, C, R : LongInt;
Begin
  FreeBrick := -1;
  N := 0;
  For K := 0 To NCell - 1 Do
  Begin
    C := K Mod GC; R := K Div GC;
    If (Tile[K] = TL_BRICK) And (Hid[K] = 0) And (C + R - 2 >= MinD) Then Inc(N);
  End;
  If N = 0 Then
  Begin
    If MinD > 0 Then FreeBrick := FreeBrick(0);
    Exit;
  End;
  T := Rnd(N);
  For K := 0 To NCell - 1 Do
  Begin
    C := K Mod GC; R := K Div GC;
    If (Tile[K] = TL_BRICK) And (Hid[K] = 0) And (C + R - 2 >= MinD) Then
    Begin
      If T = 0 Then
      Begin
        FreeBrick := K;
        Exit;
      End;
      Dec(T);
    End;
  End;
End;

{ case vide au hasard a au moins MinD cases (Manhattan) du joueur 1 }
Function FreeCell(MinD : LongInt; Bricks : Boolean) : LongInt;
Var K, N, T, C, R, Pc, Pr, Ok : LongInt;
Begin
  FreeCell := -1;
  Pc := (PX[0] + CS Div 2) Div CS; Pr := (PY[0] + CS Div 2) Div CS;
  For Ok := 0 To 1 Do
  Begin
    N := 0;
    For K := 0 To NCell - 1 Do
    Begin
      C := K Mod GC; R := K Div GC;
      If ((Tile[K] = TL_EMPTY) Or (Bricks And (Tile[K] = TL_BRICK))) And (Abs(C - Pc) + Abs(R - Pr) >= MinD) And
         (BombAt[K] = 0) Then Inc(N);
    End;
    If N > 0 Then
    Begin
      T := Rnd(N);
      For K := 0 To NCell - 1 Do
      Begin
        C := K Mod GC; R := K Div GC;
        If ((Tile[K] = TL_EMPTY) Or (Bricks And (Tile[K] = TL_BRICK))) And (Abs(C - Pc) + Abs(R - Pr) >= MinD) And
           (BombAt[K] = 0) Then
        Begin
          If T = 0 Then
          Begin
            FreeCell := K;
            Exit;
          End;
          Dec(T);
        End;
      End;
    End;
    MinD := MinD Div 2;
  End;
End;

Function LvCount(L : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 4 + (L + 1) Div 2;
  If N > 10 Then N := 10;
  If Diff = 0 Then N := N - 1 Else If Diff = 2 Then N := N + 2;
  If N < 2 Then N := 2;
  LvCount := N;
End;

Function LvMaxType(L : LongInt) : LongInt;
Begin
  LvMaxType := MinX(7, 1 + (L - 1) * 6 Div 11);
End;

Procedure NewMon(K, T, Cell, W : LongInt);
Begin
  MA[K] := 3; MT[K] := T; MX[K] := (Cell Mod GC) * CS; MY[K] := (Cell Div GC) * CS; MD[K] := 0; MAcc[K] := 0;
  MDieT[K] := 0; MWait[K] := W; MPts[K] := 0;
End;

Function FreeMonSlot : LongInt;
Var K : LongInt;
Begin
  FreeMonSlot := -1;
  For K := 0 To MaxMon - 1 Do
    If MA[K] = 0 Then
    Begin
      FreeMonSlot := K;
      Exit;
    End;
End;

{ niveau L de l'Aventure : briques, sortie, bonus, ennemis }
Procedure BuildAdventure(L : LongInt);
Var K, N, C, R, T, M, Mt, J : LongInt;
Begin
  ClearGrid;
  N := 44 + MinX(L * 2, 24);
  If Diff = 0 Then N := N - 6 Else If Diff = 2 Then N := N + 4;
  { briques au hasard, jamais au depart }
  M := 0;
  For K := 0 To NCell - 1 Do
  Begin
    C := K Mod GC; R := K Div GC;
    If (Tile[K] = TL_EMPTY) And Not StartZone(C, R) Then Inc(M);
  End;
  For K := 0 To NCell - 1 Do
  Begin
    C := K Mod GC; R := K Div GC;
    If (Tile[K] = TL_EMPTY) And Not StartZone(C, R) Then
    Begin
      If Rnd(M) < N Then
      Begin
        Tile[K] := TL_BRICK;
        Dec(N);
      End;
      Dec(M);
    End;
  End;
  { la sortie, puis les bonus }
  ExitC := FreeBrick(5);
  If ExitC >= 0 Then Hid[ExitC] := HID_EXIT;
  K := FreeBrick(2);
  If K >= 0 Then Hid[K] := LvItemT[(L - 1) Mod 16];
  K := FreeBrick(2);
  If K >= 0 Then
  Begin
    If L Mod 2 = 1 Then Hid[K] := IT_BOMB Else Hid[K] := IT_FIRE;
  End;
  If Diff = 0 Then
  Begin
    K := FreeBrick(2);
    If K >= 0 Then Hid[K] := IT_BOMB + Rnd(3);
  End;
  { le joueur au depart, puis les ennemis loin de lui }
  PX[0] := CS; PY[0] := CS;
  Mt := LvMaxType(L); MaxTypeLv := Mt;
  N := LvCount(L);
  For J := 0 To N - 1 Do
  Begin
    T := Mt - J Mod MinX(Mt, 3);
    K := FreeCell(6, False);
    If K >= 0 Then NewMon(J, T, K, 0);
  End;
  { decor : tous les cinq niveaux }
  SetTheme((L - 1) Div 5);
End;

{ ordre des blocs de la mort subite : spirale depuis le bord }
Procedure SdAdd(Cc, Rr : LongInt);
Var K : LongInt;
Begin
  K := CI(Cc, Rr);
  If Tile[K] <> TL_PILLAR Then
  Begin
    SdOrder[SdN] := K;
    Inc(SdN);
  End;
End;

Procedure MakeSpiral;
Var Top, Bot, Lf, Rt, C, R : LongInt;
Begin
  SdN := 0; Top := 1; Bot := GR - 2; Lf := 1; Rt := GC - 2;
  While (Top <= Bot) And (Lf <= Rt) Do
  Begin
    For C := Lf To Rt Do SdAdd(C, Top);
    For R := Top + 1 To Bot Do SdAdd(Rt, R);
    If Bot > Top Then For C := Rt - 1 DownTo Lf Do SdAdd(C, Bot);
    If Rt > Lf Then For R := Bot - 1 DownTo Top + 1 Do SdAdd(Lf, R);
    Inc(Top); Dec(Bot); Inc(Lf); Dec(Rt);
  End;
End;

{ manche de Bataille : plus de briques, des bonus, pas d'ennemi }
Procedure BuildBattle;
Var K, N, C, R, M, J, V : LongInt;
Begin
  ClearGrid;
  M := 0;
  For K := 0 To NCell - 1 Do
  Begin
    C := K Mod GC; R := K Div GC;
    If (Tile[K] = TL_EMPTY) And Not StartZone(C, R) Then Inc(M);
  End;
  N := M * 3 Div 4;
  For K := 0 To NCell - 1 Do
  Begin
    C := K Mod GC; R := K Div GC;
    If (Tile[K] = TL_EMPTY) And Not StartZone(C, R) Then
    Begin
      If Rnd(M) < N Then
      Begin
        Tile[K] := TL_BRICK;
        Dec(N);
      End;
      Dec(M);
    End;
  End;
  For J := 0 To 15 Do
  Begin
    K := FreeBrick(0);
    If K >= 0 Then
    Begin
      V := Rnd(100);
      If V < 36 Then Hid[K] := IT_BOMB
      Else If V < 72 Then Hid[K] := IT_FIRE
      Else If V < 86 Then Hid[K] := IT_SPEED
      Else If V < 93 Then Hid[K] := IT_REMOTE
      Else Hid[K] := IT_BOMBP;
    End;
  End;
  MakeSpiral;
  SetTheme(Round - 1);
End;

{ ==================================================================== }
{ Joueurs                                                               }
{ ==================================================================== }

Function PSpeed(P : LongInt) : LongInt;
Begin
  PSpeed := 8 + 2 * PSpdL[P];
End;

Procedure ResetStats(P : LongInt);
Begin
  PBombs[P] := 1; PRange[P] := 1; PSpdL[P] := 0;
  If Mode = MD_BATTLE Then PRange[P] := 2;
  PRemote[P] := 0; PWall[P] := 0; PBombP[P] := 0; PFlame[P] := 0; PInvT[P] := 0;
End;

{ les bonus perdus avec une vie }
Procedure LoseSpecials(P : LongInt);
Begin
  PRemote[P] := 0; PWall[P] := 0; PBombP[P] := 0; PFlame[P] := 0; PInvT[P] := 0;
End;

Procedure PlacePlayer(P, C, R : LongInt);
Begin
  PA[P] := 1; PX[P] := C * CS; PY[P] := R * CS; PFace[P] := D_DOWN; PWalk[P] := 0; PAcc[P] := 0; PDieT[P] := 0;
  PIn[P] := 0; PCur[P] := 0; PPrev[P] := 0; AiDir[P] := 0; AiStuck[P] := 0; AiDet[P] := 0; AiWander[P] := 0;
  AiLastX[P] := -1; AiLastY[P] := -1; AiGoal[P] := -1;
End;

{ le joueur P peut-il entrer dans la case (C, R) ? }
Function PassP(P, C, R : LongInt) : Boolean;
Var K, T, B : LongInt;
Begin
  PassP := False;
  If Not InGrid(C, R) Then Exit;
  K := CI(C, R); T := Tile[K];
  If (T = TL_WALL) Or (T = TL_PILLAR) Then Exit;
  If ((T = TL_BRICK) Or (T = TL_BURN)) And (PWall[P] = 0) Then Exit;
  B := BombAt[K];
  If B <> 0 Then
    If (PBombP[P] = 0) And (BmIn[(B - 1) * 2 + P] = 0) Then Exit;
  PassP := True;
End;

{ un pas d'un point dans la direction D (glisse vers la rangee ou la
  colonne la plus proche pour passer un coin) ; rend Vrai si le joueur a
  bouge }
Function PStep(P, D : LongInt) : Boolean;
Var X, Y, Ox, Oy, C, R, Dx, Dy, Tr, Tc : LongInt;
Begin
  PStep := False;
  X := PX[P]; Y := PY[P]; Ox := X Mod CS; Oy := Y Mod CS; C := X Div CS; R := Y Div CS;
  Dx := DirX(D); Dy := DirY(D);
  If Dx <> 0 Then
  Begin
    If Oy = 0 Then
    Begin
      If (Ox <> 0) Or PassP(P, C + Dx, R) Then
      Begin
        PX[P] := X + Dx;
        PStep := True;
      End;
    End
    Else
    Begin
      If Oy < CS Div 2 Then Tr := R Else Tr := R + 1;
      If PassP(P, C + Dx, Tr) Then
      Begin
        If Tr = R Then PY[P] := Y - 1 Else PY[P] := Y + 1;
        PStep := True;
      End;
    End;
  End
  Else If Dy <> 0 Then
  Begin
    If Ox = 0 Then
    Begin
      If (Oy <> 0) Or PassP(P, C, R + Dy) Then
      Begin
        PY[P] := Y + Dy;
        PStep := True;
      End;
    End
    Else
    Begin
      If Ox < CS Div 2 Then Tc := C Else Tc := C + 1;
      If PassP(P, Tc, R + Dy) Then
      Begin
        If Tc = C Then PX[P] := X - 1 Else PX[P] := X + 1;
        PStep := True;
      End;
    End;
  End;
End;

{ le joueur P recouvre-t-il la case K ? }
Function Overlap(P, K : LongInt) : Boolean;
Var Cx, Cy : LongInt;
Begin
  Cx := (K Mod GC) * CS; Cy := (K Div GC) * CS;
  Overlap := (PX[P] < Cx + CS) And (PX[P] + CS > Cx) And (PY[P] < Cy + CS) And (PY[P] + CS > Cy);
End;

{ deplacement d'un tic : direction choisie, sinon une autre touche tenue
  (PBitsOf) }
Var
  PBitsOf : Array[0..1] Of LongInt;

Procedure PlayerMove(P : LongInt);
Var N, S, D, Dd, B : LongInt; Moved : Boolean;
Begin
  If PA[P] <> 1 Then Exit;
  D := PIn[P];
  If D = 0 Then
  Begin
    PWalk[P] := 0;
    Exit;
  End;
  PFace[P] := D;
  PAcc[P] := PAcc[P] + PSpeed(P);
  N := PAcc[P] Div 4; PAcc[P] := PAcc[P] Mod 4;
  For S := 1 To N Do
  Begin
    Moved := PStep(P, D);
    If Not Moved Then
    Begin
      { autre direction tenue : tourner au coin suivant sans lacher }
      B := PBitsOf[P] And Not BitOfDir(D);
      Dd := DirOfBits(B);
      If Dd <> 0 Then Moved := PStep(P, Dd);
    End;
    If Moved Then Inc(PWalk[P]);
    { l'ordinateur s'arrete au milieu de chaque case pour reflechir }
    If Moved And (PAI[P] <> 0) And (PX[P] Mod CS = 0) And (PY[P] Mod CS = 0) Then
    Begin
      PAcc[P] := 0;
      Break;
    End;
  End;
End;

Function ActiveBombs(P : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxBomb - 2 Do If (BmA[K] <> 0) And (BmOwn[K] = P) Then Inc(N);
  ActiveBombs := N;
End;

Function CanPlace(P : LongInt) : Boolean;
Var K : LongInt;
Begin
  CanPlace := False;
  If (PA[P] <> 1) Or (State <> S_PLAY) Then Exit;
  K := PlCell(P);
  If (Tile[K] <> TL_EMPTY) Or (BombAt[K] <> 0) Or (Flame[K] > 0) Then Exit;
  If ActiveBombs(P) >= PBombs[P] Then Exit;
  CanPlace := True;
End;

Procedure PlaceBomb(P : LongInt);
Var K, B, Q : LongInt;
Begin
  If Not CanPlace(P) Then Exit;
  K := PlCell(P);
  B := -1;
  For Q := 0 To MaxBomb - 2 Do If (B < 0) And (BmA[Q] = 0) Then B := Q;
  If B < 0 Then Exit;
  BmA[B] := 1; BmC[B] := K; BmT[B] := FuseT; BmOwn[B] := P; BmRange[B] := PRange[P]; BmRem[B] := PRemote[P];
  Inc(BombSeq); BmSeq[B] := BombSeq;
  BombAt[K] := B + 1;
  For Q := 0 To 1 Do
    If (PA[Q] = 1) And Overlap(Q, K) Then BmIn[B * 2 + Q] := 1 Else BmIn[B * 2 + Q] := 0;
  Inc(NBombs);
  SndAt(SN_PLACE, 0, 200);
End;

{ ==================================================================== }
{ Explosions                                                            }
{ ==================================================================== }

Function NewChain : LongInt;
Begin
  Inc(ChainSeq);
  ChainKills[ChainSeq Mod 64] := 0;
  NewChain := ChainSeq Mod 64;
End;

Function IsH(K : LongInt) : Boolean;
Begin
  IsH := (K = FK_H) Or (K = FK_L) Or (K = FK_R);
End;

Function IsV(K : LongInt) : Boolean;
Begin
  IsV := (K = FK_V) Or (K = FK_U) Or (K = FK_D);
End;

Procedure SetFlame(K, Kd, Id : LongInt);
Var O : LongInt;
Begin
  If Flame[K] > 0 Then
  Begin
    O := FlKind[K];
    If O <> Kd Then
    Begin
      If IsH(O) And IsH(Kd) Then Kd := FK_H
      Else If IsV(O) And IsV(Kd) Then Kd := FK_V
      Else Kd := FK_C;
    End;
  End;
  FlKind[K] := Kd; Flame[K] := FlameDur; FlId[K] := Id;
  MarkCell(K);
End;

Var
  BoomTick : LongInt;

{ ennemis qui sortent de la trappe ou d'un bonus touche par une flamme }
Procedure SpawnFrom(K, N : LongInt);
Var J, M, T : LongInt;
Begin
  If Mode <> MD_ADV Then Exit;
  T := MinX(8, MaxTypeLv + 1);
  For J := 1 To N Do
  Begin
    M := FreeMonSlot;
    If M >= 0 Then
    Begin
      NewMon(M, T, K, FlameDur + 4 + J * 8);
      Inc(NSpawned);
    End;
  End;
  Msg := 'Des ennemis (' + MonName(T) + ') sortent !';
  SndAt(SN_SPAWN, 300, 256);
End;

Function SpawnN : LongInt;
Begin
  If Diff = 0 Then SpawnN := 3 Else If Diff = 2 Then SpawnN := 5 Else SpawnN := 4;
End;

{ la bombe B eclate (Id : explosion en chaine, pour le pointage) }
Procedure Explode(B, Id : LongInt);
Var K0, K, D, I, C, R, T, Kd, Rg : LongInt;
Begin
  If (B < 0) Or (B >= MaxBomb) Or (BmA[B] = 0) Then Exit;
  BmA[B] := 0; K0 := BmC[B]; BombAt[K0] := 0; Rg := BmRange[B];
  Inc(NExplo);
  If BoomTick = 0 Then
  Begin
    SndAt(SN_BOOM, 0, 256);
    BoomTick := 1;
    If BmOwn[B] = 0 Then PadRumble(120, 120, 5);
  End;
  SetFlame(K0, FK_C, Id);
  For D := 1 To 4 Do
  Begin
    C := K0 Mod GC; R := K0 Div GC;
    For I := 1 To Rg Do
    Begin
      C := C + DirX(D); R := R + DirY(D);
      If Not InGrid(C, R) Then Break;
      K := CI(C, R);
      T := Tile[K];
      If (T = TL_WALL) Or (T = TL_PILLAR) Then Break;
      If (D = D_LEFT) Or (D = D_RIGHT) Then
      Begin
        If I = Rg Then
        Begin
          If D = D_LEFT Then Kd := FK_L Else Kd := FK_R;
        End
        Else Kd := FK_H;
      End
      Else
      Begin
        If I = Rg Then
        Begin
          If D = D_UP Then Kd := FK_U Else Kd := FK_D;
        End
        Else Kd := FK_V;
      End;
      If T = TL_BRICK Then
      Begin
        Tile[K] := TL_BURN; BurnT[K] := BurnDur;
        Inc(NBricks);
        AddScore(10);
        RenderCell2(K);
        SndAt(SN_BRICK, 40, 180);
        Break;
      End;
      If T = TL_BURN Then Break;
      If BombAt[K] <> 0 Then
      Begin
        SetFlame(K, Kd, Id);
        Explode(BombAt[K] - 1, Id);
        Break;
      End;
      If Item[K] <> 0 Then
      Begin
        Item[K] := 0;
        RenderCell(K);
        SetFlame(K, Kd, Id);
        Inc(NItems);
        If Mode = MD_ADV Then SpawnFrom(K, SpawnN);
        Break;
      End;
      If (K = ExitC) And (ExitShown <> 0) And (ExitSpawnT = 0) And (Mode = MD_ADV) Then
      Begin
        SpawnFrom(K, SpawnN);
        ExitSpawnT := FlameDur + 4;
      End;
      SetFlame(K, Kd, Id);
    End;
  End;
End;

{ fait eclater la plus ancienne bombe du detonateur du joueur P }
Procedure Detonate(P : LongInt);
Var K, B : LongInt;
Begin
  If (PA[P] <> 1) Or (State <> S_PLAY) Or (PRemote[P] = 0) Then Exit;
  B := -1;
  For K := 0 To MaxBomb - 2 Do
    If (BmA[K] <> 0) And (BmOwn[K] = P) And (BmRem[K] <> 0) Then
      If (B < 0) Or (BmSeq[K] < BmSeq[B]) Then B := K;
  If B < 0 Then Exit;
  SndAt(SN_REMOTE, 0, 200);
  Explode(B, NewChain);
End;

Procedure BombsStep;
Var K, Q : LongInt;
Begin
  For K := 0 To MaxBomb - 2 Do
    If BmA[K] <> 0 Then
    Begin
      { detonateur d'un joueur qui n'est plus la : la bombe repart seule }
      If (BmRem[K] <> 0) And (PA[BmOwn[K]] <> 1) Then
      Begin
        BmRem[K] := 0; BmT[K] := 30;
      End;
      If BmRem[K] = 0 Then Dec(BmT[K]);
      For Q := 0 To 1 Do
        If (BmIn[K * 2 + Q] <> 0) And Not ((PA[Q] = 1) And Overlap(Q, BmC[K])) Then BmIn[K * 2 + Q] := 0;
      MarkCell(BmC[K]);
    End;
  For K := 0 To MaxBomb - 2 Do
    If (BmA[K] <> 0) And (BmRem[K] = 0) And (BmT[K] <= 0) Then Explode(K, NewChain);
End;

{ flammes qui s'eteignent ; briques qui finissent de bruler (ce qu'elles
  cachaient parait) }
Procedure FlameStep;
Var K, H : LongInt;
Begin
  If ExitSpawnT > 0 Then Dec(ExitSpawnT);
  For K := 0 To NCell - 1 Do
  Begin
    If Flame[K] > 0 Then
    Begin
      Dec(Flame[K]);
      MarkCell(K);
    End;
    If Tile[K] = TL_BURN Then
    Begin
      Dec(BurnT[K]);
      MarkCell(K);
      If BurnT[K] <= 0 Then
      Begin
        Tile[K] := TL_EMPTY;
        H := Hid[K]; Hid[K] := 0;
        If H = HID_EXIT Then
        Begin
          ExitShown := 1;
          If NumMon = 0 Then Msg := 'La sortie est ouverte : marchez dessus !'
          Else Msg := 'Vous avez trouv' + Chr(130) + ' la sortie ; elle s''ouvrira quand tous les ennemis seront vaincus.';
        End
        Else If (H >= 1) And (H <= NItem) Then
        Begin
          Item[K] := H;
          Msg := 'Un bonus : ' + ItemName(H) + ' !';
        End;
        RenderCell2(K);
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Ennemis                                                               }
{ ==================================================================== }

Var
  DistW, DistB, BQ : Array[0..NCell - 1] Of LongInt;

Function PassM(T, C, R : LongInt) : Boolean;
Var K, Tl : LongInt;
Begin
  PassM := False;
  If Not InGrid(C, R) Then Exit;
  K := CI(C, R); Tl := Tile[K];
  If (Tl = TL_WALL) Or (Tl = TL_PILLAR) Then Exit;
  If ((Tl = TL_BRICK) Or (Tl = TL_BURN)) And (MonPassT[T] = 0) Then Exit;
  If BombAt[K] <> 0 Then Exit;
  PassM := True;
End;

{ distances depuis le joueur 1 (ennemis qui marchent, qui passent les
  briques) : pour les ennemis qui le suivent par le plus court chemin }
Procedure MonDist;
Var K, H, T, U, D, C, R, V, Pass : LongInt;
Begin
  For Pass := 0 To 1 Do
  Begin
    For K := 0 To NCell - 1 Do If Pass = 0 Then DistW[K] := -1 Else DistB[K] := -1;
    If PA[0] <> 1 Then Continue;
    K := PlCell(0);
    If Pass = 0 Then DistW[K] := 0 Else DistB[K] := 0;
    H := 0; T := 1; BQ[0] := K;
    While H < T Do
    Begin
      U := BQ[H]; Inc(H);
      For D := 1 To 4 Do
      Begin
        C := U Mod GC + DirX(D); R := U Div GC + DirY(D);
        If Not InGrid(C, R) Then Continue;
        V := CI(C, R);
        If Pass = 0 Then
        Begin
          If (DistW[V] >= 0) Or Not PassM(1, C, R) Then Continue;
          DistW[V] := DistW[U] + 1;
        End
        Else
        Begin
          If (DistB[V] >= 0) Or Not PassM(8, C, R) Then Continue;
          DistB[V] := DistB[U] + 1;
        End;
        BQ[T] := V; Inc(T);
      End;
    End;
  End;
End;

Function MonSpeed(K : LongInt) : LongInt;
Var S : LongInt;
Begin
  S := MonSpdT[MT[K]];
  If Diff = 0 Then S := S - 1 Else If Diff = 2 Then S := S + 1;
  If TimeOut <> 0 Then S := S + 3;
  If S < 2 Then S := 2;
  MonSpeed := S;
End;

{ nouvelle direction a une case (le milieu de l'ennemi sur une case) }
Function MonChoose(K : LongInt) : LongInt;
Var C, R, D, N, Rev, T, Best, Bd, V, Pc, Pr, Dd : LongInt; Opt : Array[0..3] Of LongInt;
Begin
  C := MX[K] Div CS; R := MY[K] Div CS; T := MT[K];
  N := 0;
  For D := 1 To 4 Do
    If PassM(T, C + DirX(D), R + DirY(D)) Then
    Begin
      Opt[N] := D;
      Inc(N);
    End;
  MonChoose := 0;
  If N = 0 Then Exit;
  Rev := RevDir(MD[K]);
  { plus court chemin vers le joueur }
  If (MonIntT[T] = 2) And (PA[0] = 1) Then
  Begin
    Best := 0; Bd := 9999;
    For D := 0 To N - 1 Do
    Begin
      V := CI(C + DirX(Opt[D]), R + DirY(Opt[D]));
      If MonPassT[T] <> 0 Then Dd := DistB[V] Else Dd := DistW[V];
      If (Dd >= 0) And (Dd < 12) Then
      Begin
        If Opt[D] = Rev Then Dd := Dd + 1;
        If Dd < Bd Then
        Begin
          Bd := Dd; Best := Opt[D];
        End;
      End;
    End;
    If Best <> 0 Then
    Begin
      MonChoose := Best;
      Exit;
    End;
  End;
  { vers le joueur une fois sur deux (quand il n'est pas trop loin) }
  If (MonIntT[T] >= 1) And (PA[0] = 1) And (Rnd(2) = 0) Then
  Begin
    Pc := (PX[0] + CS Div 2) Div CS; Pr := (PY[0] + CS Div 2) Div CS;
    If Abs(Pc - C) + Abs(Pr - R) <= 10 Then
      For D := 0 To N - 1 Do
        If Opt[D] <> Rev Then
          If ((Opt[D] = D_LEFT) And (Pc < C)) Or ((Opt[D] = D_RIGHT) And (Pc > C)) Or
             ((Opt[D] = D_UP) And (Pr < R)) Or ((Opt[D] = D_DOWN) And (Pr > R)) Then
          Begin
            MonChoose := Opt[D];
            Exit;
          End;
  End;
  { au hasard : tout droit le plus souvent, pas de demi-tour sans raison }
  For D := 0 To N - 1 Do
    If (Opt[D] = MD[K]) And (Rnd(100) >= MonTurnT[T]) Then
    Begin
      MonChoose := MD[K];
      Exit;
    End;
  If N = 1 Then
  Begin
    MonChoose := Opt[0];
    Exit;
  End;
  Repeat
    D := Opt[Rnd(N)];
  Until D <> Rev;
  MonChoose := D;
End;

Procedure MonStep1(K : LongInt);
Var Tc, C, R : LongInt;
Begin
  If (MX[K] Mod CS = 0) And (MY[K] Mod CS = 0) Then
  Begin
    MD[K] := MonChoose(K);
    If MD[K] = 0 Then Exit;
  End
  Else
  Begin
    { entre deux cases : une bombe posee devant fait faire demi-tour }
    C := MX[K] Div CS; R := MY[K] Div CS;
    Case MD[K] Of
      D_RIGHT : Tc := CI(C + 1, R);
      D_DOWN : Tc := CI(C, R + 1);
    Else
      Tc := CI(C, R);
    End;
    If (Tc >= 0) And (Tc < NCell) And (BombAt[Tc] <> 0) Then MD[K] := RevDir(MD[K]);
  End;
  MX[K] := MX[K] + DirX(MD[K]); MY[K] := MY[K] + DirY(MD[K]);
End;

Procedure MonstersStep;
Var K, K0 : LongInt;
Begin
  MonDist;
  For K := 0 To MaxMon - 1 Do
    Case MA[K] Of
      1 :
        Begin
          MAcc[K] := MAcc[K] + MonSpeed(K);
          While MAcc[K] >= 4 Do
          Begin
            MAcc[K] := MAcc[K] - 4;
            MonStep1(K);
          End;
        End;
      2 :
        Begin
          Dec(MDieT[K]);
          If MDieT[K] <= 0 Then MA[K] := 0;
        End;
      3 :
        Begin
          If MWait[K] > 0 Then Dec(MWait[K]);
          K0 := CellAt(MX[K], MY[K]);
          If (MWait[K] = 0) And (Flame[K0] = 0) Then MA[K] := 1;
        End;
    End;
End;

{ ==================================================================== }
{ Coups : flammes, ennemis, bonus                                       }
{ ==================================================================== }

Var
  DieWhy, DieMon : LongInt;
  AiWhy : Array[0..1] Of LongInt;

Procedure KillPlayer(P : LongInt);
Begin
  If PA[P] <> 1 Then Exit;
  If (TestMode <> 0) And (Mode = MD_ADV) Then
    ComLog('      mort : cause ' + IStr(DieWhy) + ', tic ' + IStr(GameTicks) + ', case ' + IStr(PlCell(P) Mod GC) + ',' +
           IStr(PlCell(P) Div GC) + ', ennemis ' + IStr(NumMon) + ', temps ' + IStr(TimeT Div TPS) + ' ia ' + IStr(AiWhy[P]) +
           ' dir ' + IStr(PIn[P]) + ' pos ' + IStr(PX[P]) + ',' + IStr(PY[P]) + ' ennemi ' + IStr(MX[DieMon]) + ',' +
           IStr(MY[DieMon]) + ' d ' + IStr(MD[DieMon]));
  PA[P] := 2; PDieT[P] := 0; PIn[P] := 0;
  If Mode = MD_ADV Then Inc(NDeaths);
  SndAt(SN_DIE, 0, 256);
  If P = 0 Then PadRumble(255, 255, 14);
  If Mode = MD_ADV Then Msg := 'Vous avez ' + Chr(130) + 't' + Chr(130) + ' touch' + Chr(130) + ' !';
End;

Procedure KillMon(K, Id : LongInt);
Var Pts, N : LongInt;
Begin
  If MA[K] <> 1 Then Exit;
  MA[K] := 2; MDieT[K] := 36;
  Inc(ChainKills[Id]);
  N := ChainKills[Id] - 1;
  If N > 4 Then N := 4;
  Pts := MonPtsT[MT[K]] Shl N;
  MPts[K] := Pts;
  AddScore(Pts);
  Inc(NKills); Inc(KillsLv);
  Pop(MX[K] + 2, HudH + MY[K] + 6, IStr(Pts));
  SndAt(SN_KILL, 60, 230);
End;

Procedure ApplyItem(P, It : LongInt);
Begin
  Case It Of
    IT_BOMB : If PBombs[P] < 10 Then Inc(PBombs[P]);
    IT_FIRE : If PRange[P] < 10 Then Inc(PRange[P]);
    IT_SPEED : If PSpdL[P] < 3 Then Inc(PSpdL[P]);
    IT_REMOTE : PRemote[P] := 1;
    IT_WALL : PWall[P] := 1;
    IT_BOMBP : PBombP[P] := 1;
    IT_FLAME : PFlame[P] := 1;
    IT_INVINC : PInvT[P] := InvincDur;
    IT_LIFE : If (Mode = MD_ADV) And (Lives < 9) Then Inc(Lives);
  End;
End;

Procedure Pickups;
Var P, K, It : LongInt;
Begin
  For P := 0 To 1 Do
    If PA[P] = 1 Then
    Begin
      K := PlCell(P);
      It := Item[K];
      If (It <> 0) And (Tile[K] = TL_EMPTY) Then
      Begin
        Item[K] := 0;
        ApplyItem(P, It);
        RenderCell(K);
        AddScore(1000);
        Inc(NItems);
        If Mode = MD_ADV Then Pop(PX[P] - 4, HudH + PY[P], '1000');
        If (P = 0) Or (PAI[P] = 0) Then Msg := ItemName(It) + ' !';
        If It = IT_LIFE Then SndAt(SN_LIFE, 0, 256) Else SndAt(SN_BONUS, 0, 256);
      End;
    End;
End;

Procedure Hits;
Var P, K, C : LongInt;
Begin
  For P := 0 To 1 Do
    If PA[P] = 1 Then
    Begin
      C := PlCell(P);
      If (Flame[C] > 0) And (PFlame[P] = 0) And (PInvT[P] = 0) Then
      Begin
        DieWhy := 100 + FlId[C];
        KillPlayer(P);
      End;
    End;
  For K := 0 To MaxMon - 1 Do
    If MA[K] = 1 Then
    Begin
      C := CellAt(MX[K], MY[K]);
      If Flame[C] > 0 Then KillMon(K, FlId[C]);
    End;
  { ennemi qui touche le joueur }
  If Mode = MD_ADV Then
    For K := 0 To MaxMon - 1 Do
      If (MA[K] = 1) And (PA[0] = 1) And (PInvT[0] = 0) Then
        If (Abs(MX[K] - PX[0]) < 18) And (Abs(MY[K] - PY[0]) < 18) Then
        Begin
          DieWhy := MT[K]; DieMon := K;
          KillPlayer(0);
        End;
End;

{ temps ecoule (Aventure) : les spectres arrivent, tout accelere }
Procedure TimeUp;
Var J, K, M : LongInt;
Begin
  TimeOut := 1;
  For J := 0 To 4 Do
  Begin
    K := FreeCell(8, True);
    M := FreeMonSlot;
    If (K >= 0) And (M >= 0) Then
    Begin
      NewMon(M, 8, K, 10 + J * 10);
      Inc(NSpawned);
    End;
  End;
  Msg := 'Temps ' + Chr(130) + 'coul' + Chr(130) + ' : les spectres arrivent !';
  Snd(SN_TIMEUP);
  RenderHud;
End;

{ mort subite (Bataille) : un bloc tombe tous les six tics }
Procedure SuddenStep;
Var K, P, B : LongInt;
Begin
  If (SdOn = 0) Or (SdIdx >= SdN) Then Exit;
  Inc(SdT);
  If SdT < 6 Then Exit;
  SdT := 0;
  K := SdOrder[SdIdx]; Inc(SdIdx);
  B := BombAt[K];
  If B <> 0 Then
  Begin
    BmA[B - 1] := 0;
    BombAt[K] := 0;
  End;
  Tile[K] := TL_WALL; Fallen[K] := 1; Item[K] := 0; Hid[K] := 0; Flame[K] := 0; BurnT[K] := 0;
  RenderCell2(K);
  { un bloc ecrase qui est dessous, meme a moitie }
  For P := 0 To 1 Do
    If (PA[P] = 1) And Overlap(P, K) Then KillPlayer(P);
  SndAt(SN_BLOCK, 0, 160);
End;

{ ==================================================================== }
{ Joueur de l'ordinateur (demonstration, adversaire de la Bataille)     }
{ ==================================================================== }

Var
  Dgr, AQ, AD, AP, MonNear, AiBan : Array[0..NCell - 1] Of LongInt;
  Eff : Array[0..MaxBomb - 1] Of LongInt;
  SdRank : Array[0..NCell - 1] Of LongInt;
  AiMargin : LongInt;

{ cases de la flamme de la bombe B (Mode 0 : marque Dgr avec T ; 1 :
  propage T aux bombes touchees, rend Vrai si une a change) }
Function BlastWalk(B, T, Md : LongInt) : Boolean;
Var K0, K, D, I, C, R, Tl, B2 : LongInt; Ch : Boolean;
Begin
  Ch := False;
  K0 := BmC[B];
  If Md = 0 Then If T < Dgr[K0] Then Dgr[K0] := T;
  For D := 1 To 4 Do
  Begin
    C := K0 Mod GC; R := K0 Div GC;
    For I := 1 To BmRange[B] Do
    Begin
      C := C + DirX(D); R := R + DirY(D);
      If Not InGrid(C, R) Then Break;
      K := CI(C, R); Tl := Tile[K];
      If (Tl = TL_WALL) Or (Tl = TL_PILLAR) Then Break;
      If Md = 0 Then
      Begin
        If T < Dgr[K] Then Dgr[K] := T;
      End;
      If (Tl = TL_BRICK) Or (Tl = TL_BURN) Or (Item[K] <> 0) Then Break;
      B2 := BombAt[K];
      If B2 <> 0 Then
      Begin
        If (Md = 1) And (Eff[B2 - 1] > T) Then
        Begin
          Eff[B2 - 1] := T;
          Ch := True;
        End;
        Break;
      End;
    End;
  End;
  BlastWalk := Ch;
End;

{ Dgr : dans combien de tics une flamme passera sur chaque case (9999 :
  jamais ; 0 : flamme maintenant) ; bombes en chaine comprises ; les
  bombes du detonateur du joueur P comptent pour 9000 }
Procedure ComputeDanger(P : LongInt);
Var K, N : LongInt; Ch : Boolean;
Begin
  For K := 0 To NCell - 1 Do Dgr[K] := 9999;
  For K := 0 To MaxBomb - 1 Do
    If BmA[K] <> 0 Then
    Begin
      If BmRem[K] <> 0 Then
      Begin
        If BmOwn[K] = P Then Eff[K] := 9000 Else Eff[K] := 20;
      End
      Else Eff[K] := BmT[K];
    End;
  N := 0;
  Repeat
    Ch := False;
    For K := 0 To MaxBomb - 1 Do
      If BmA[K] <> 0 Then
        If BlastWalk(K, Eff[K], 1) Then Ch := True;
    Inc(N);
  Until (Not Ch) Or (N > 10);
  For K := 0 To MaxBomb - 1 Do If BmA[K] <> 0 Then Dummy := Ord(BlastWalk(K, Eff[K], 0));
  For K := 0 To NCell - 1 Do If Flame[K] > 0 Then Dgr[K] := 0;
  { mort subite : les prochains blocs qui tombent }
  If SdOn <> 0 Then
    For N := 0 To 5 Do
      If SdIdx + N < SdN Then
      Begin
        K := SdOrder[SdIdx + N];
        If N * 6 + 6 - SdT < Dgr[K] Then Dgr[K] := N * 6 + 6 - SdT;
      End;
End;

{ cases pres des ennemis (a eviter) : 2 sous l'ennemi (les cases qu'il
  touche), 1 autour et deux cases devant lui }
Procedure MarkMon(C, R, V : LongInt);
Var K : LongInt;
Begin
  If Not InGrid(C, R) Then Exit;
  K := CI(C, R);
  If MonNear[K] < V Then MonNear[K] := V;
End;

Procedure ComputeMonNear;
Var K, M, C, R, D, C1, R1, C2, R2, I : LongInt;
Begin
  For K := 0 To NCell - 1 Do MonNear[K] := 0;
  If Mode <> MD_ADV Then Exit;
  For M := 0 To MaxMon - 1 Do
    If (MA[M] = 1) Or ((MA[M] = 3) And (MWait[M] < 20)) Then
    Begin
      C1 := MX[M] Div CS; R1 := MY[M] Div CS;
      C2 := (MX[M] + CS - 1) Div CS; R2 := (MY[M] + CS - 1) Div CS;
      For C := C1 To C2 Do
        For R := R1 To R2 Do
        Begin
          MarkMon(C, R, 2);
          For D := 1 To 4 Do MarkMon(C + DirX(D), R + DirY(D), 1);
        End;
      { devant lui : deux cases de plus }
      If MD[M] <> 0 Then
      Begin
        K := CellAt(MX[M], MY[M]);
        For I := 1 To 2 Do MarkMon(K Mod GC + I * DirX(MD[M]), K Div GC + I * DirY(MD[M]), 1);
      End;
    End;
End;

Function TicksPerCell(P : LongInt) : LongInt;
Begin
  TicksPerCell := (CS * 4 + PSpeed(P) - 1) Div PSpeed(P) + 1;
End;

{ parcours en largeur depuis la case S : AD (distance), AP (premiere
  direction). Flee : on peut traverser une zone qui va bruler si on en
  sort avant la flamme ; sinon on n'y entre pas }
Procedure AiBfs(P, S : LongInt; Flee, AvoidMon : Boolean);
Var K, H, T, U, D, C, R, V, Arr, Tpc : LongInt;
Begin
  For K := 0 To NCell - 1 Do AD[K] := -1;
  Tpc := TicksPerCell(P);
  AD[S] := 0; AP[S] := 0; AQ[0] := S; H := 0; T := 1;
  While H < T Do
  Begin
    U := AQ[H]; Inc(H);
    For D := 1 To 4 Do
    Begin
      C := U Mod GC + DirX(D); R := U Div GC + DirY(D);
      If Not InGrid(C, R) Then Continue;
      V := CI(C, R);
      If AD[V] >= 0 Then Continue;
      If Not PassP(P, C, R) Then Continue;
      If Flame[V] > 0 Then Continue;
      If AvoidMon And (MonNear[V] <> 0) Then Continue;
      If MonNear[V] = 2 Then Continue;
      Arr := (AD[U] + 1) * Tpc;
      If Dgr[V] < 9000 Then
      Begin
        If Not Flee Then Continue;
        { le joueur est sur V d'une demi-case avant a une demi-case apres }
        If (Arr + Tpc Div 2 + AiMargin >= Dgr[V]) And (Arr - Tpc Div 2 <= Dgr[V] + FlameDur + AiMargin) Then Continue;
      End;
      AD[V] := AD[U] + 1;
      If U = S Then AP[V] := D Else AP[V] := AP[U];
      AQ[T] := V; Inc(T);
    End;
  End;
End;

Function SafeCell(K : LongInt) : Boolean;
Begin
  SafeCell := (Dgr[K] = 9999) And (Flame[K] = 0) And (MonNear[K] = 0);
End;

{ distance (en points) au plus proche ennemi si le joueur P va dans la
  direction D pendant quelques tics et que les ennemis continuent }
Function MonClear(P, D : LongInt) : LongInt;
Var M, X, Y, Mx2, My2, Dx, Dy, Dd, Best, Sp : LongInt;
Begin
  Best := 9999;
  X := PX[P] + DirX(D) * 10; Y := PY[P] + DirY(D) * 10;
  For M := 0 To MaxMon - 1 Do
    If (MA[M] = 1) Or ((MA[M] = 3) And (MWait[M] < 10)) Then
    Begin
      Sp := MonSpeed(M) * 2;
      Mx2 := MX[M]; My2 := MY[M];
      If MA[M] = 1 Then
      Begin
        Mx2 := Mx2 + DirX(MD[M]) * Sp; My2 := My2 + DirY(MD[M]) * Sp;
      End;
      Dx := Abs(Mx2 - X); Dy := Abs(My2 - Y);
      If Dx > Dy Then Dd := Dx Else Dd := Dy;
      { l'ennemi peut aussi tourner : la distance actuelle compte }
      Dx := Abs(MX[M] - X); Dy := Abs(MY[M] - Y);
      If (Dx < Dd) And (Dy < Dd) Then
      Begin
        If Dx > Dy Then Dd := Dx Else Dd := Dy;
      End;
      If Dd < Best Then Best := Dd;
    End;
  MonClear := Best;
End;

{ direction vers la case sure la plus proche (0 : rester) }
Function FleeDir(P, S : LongInt) : LongInt;
Var K, Best, Bd, Pass : LongInt;
Begin
  FleeDir := 0;
  For Pass := 0 To 1 Do
  Begin
    AiBfs(P, S, True, Pass = 0);
    Best := -1; Bd := 9999;
    For K := 0 To NCell - 1 Do
      If (AD[K] > 0) And SafeCell(K) And (AD[K] < Bd) Then
      Begin
        Bd := AD[K]; Best := K;
      End;
    If Best < 0 Then
      For K := 0 To NCell - 1 Do
        If (AD[K] > 0) And (Dgr[K] = 9999) And (Flame[K] = 0) And (AD[K] < Bd) Then
        Begin
          Bd := AD[K]; Best := K;
        End;
    If Best >= 0 Then
    Begin
      FleeDir := AP[Best];
      Exit;
    End;
  End;
  { pas de case sure : la case qui brulera le plus tard }
  Best := -1; Bd := -1;
  For K := 0 To NCell - 1 Do
    If (AD[K] > 0) And (Dgr[K] > Bd) Then
    Begin
      Bd := Dgr[K]; Best := K;
    End;
  If (Best >= 0) And (Bd > Dgr[S]) Then
  Begin
    FleeDir := AP[Best];
    Exit;
  End;
  { un ennemi tout pres et nulle part ou aller : s'en eloigner }
  If MonNear[S] <> 0 Then
  Begin
    Bd := MonClear(P, 0); Best := 0;
    For K := 1 To 4 Do
      If PassP(P, S Mod GC + DirX(K), S Div GC + DirY(K)) And (Flame[S + DirX(K) + DirY(K) * GC] = 0) Then
        If MonClear(P, K) > Bd Then
        Begin
          Bd := MonClear(P, K); Best := K;
        End;
    FleeDir := Best;
  End;
End;

{ une bombe posee en K par le joueur P servirait-elle ? (brique, ennemi,
  adversaire dans la flamme ; jamais sur la sortie ni sur un bonus) }
Function Useful(P, K : LongInt) : LongInt;
Var D, I, C, R, Kk, Tl, N, M, Q, Ext : LongInt; Bad : Boolean;
Begin
  N := 0; Bad := False;
  For D := 0 To 4 Do
  Begin
    C := K Mod GC; R := K Div GC;
    { Aventure : deux cases au-dela de la portee, un ennemi peut encore
      entrer dans la flamme (on ne peut pas attendre qu'il soit a cote) }
    If Mode = MD_ADV Then Ext := 2 Else Ext := 0;
    For I := 0 To PRange[P] + Ext Do
    Begin
      If (D = 0) And (I > 0) Then Break;
      If (D > 0) And (I = 0) Then Continue;
      C := K Mod GC + DirX(D) * I; R := K Div GC + DirY(D) * I;
      If Not InGrid(C, R) Then Break;
      Kk := CI(C, R); Tl := Tile[Kk];
      If (Tl = TL_WALL) Or (Tl = TL_PILLAR) Then Break;
      If I > PRange[P] Then
      Begin
        If (Tl <> TL_EMPTY) Or (BombAt[Kk] <> 0) Then Break;
        For M := 0 To MaxMon - 1 Do
          If (MA[M] = 1) And (CellAt(MX[M], MY[M]) = Kk) Then N := N + 1;
        Continue;
      End;
      If Tl = TL_BRICK Then
      Begin
        N := N + 1;
        Break;
      End;
      { brique qui brule : on ne sait pas ce qu'elle cache }
      If Tl = TL_BURN Then
      Begin
        Bad := True;
        Break;
      End;
      If (Item[Kk] <> 0) Or ((Kk = ExitC) And (ExitShown <> 0) And (Mode = MD_ADV)) Then
      Begin
        Bad := True;
        Break;
      End;
      If (BombAt[Kk] <> 0) And (I > 0) Then Break;
      For M := 0 To MaxMon - 1 Do
        If (MA[M] = 1) And (CellAt(MX[M], MY[M]) = Kk) Then N := N + 3;
      Q := 1 - P;
      If (Mode = MD_BATTLE) And (PA[Q] = 1) And (PlCell(Q) = Kk) Then N := N + 4;
    End;
  End;
  If Bad Then N := 0;
  Useful := N;
End;

{ apres une bombe en S, le joueur P pourrait-il s'abriter a temps ? }
Function EscapeOk(P, S : LongInt) : Boolean;
Var K, Tpc : LongInt; Ok : Boolean;
Begin
  BmA[FakeB] := 1; BmC[FakeB] := S; BmT[FakeB] := FuseT; BmRange[FakeB] := PRange[P]; BmRem[FakeB] := 0;
  BmOwn[FakeB] := P; BombAt[S] := FakeB + 1; BmIn[FakeB * 2 + P] := 1; BmIn[FakeB * 2 + 1 - P] := 0;
  ComputeDanger(P);
  { marge plus grande qu'a la fuite : le plan doit rester bon aux tics
    suivants }
  AiMargin := 12;
  AiBfs(P, S, True, Mode = MD_ADV);
  AiMargin := 3;
  Tpc := TicksPerCell(P);
  Ok := False;
  For K := 0 To NCell - 1 Do
    If (AD[K] > 0) And SafeCell(K) And (AD[K] * Tpc + 20 < FuseT) Then Ok := True;
  BmA[FakeB] := 0; BombAt[S] := 0; BmIn[FakeB * 2 + P] := 0;
  ComputeDanger(P);
  EscapeOk := Ok;
End;

{ but : sortie ouverte, bonus, case d'ou une bombe servirait, adversaire }
Function AiGoalCell(P, S : LongInt) : LongInt;
Var K, Best, Bs, V, Q, Qc, Dd, Bv, Bb : LongInt;
Begin
  Best := -1; Bs := 999999;
  { mort subite : gagner le centre de la spirale avant les blocs }
  If (Mode = MD_BATTLE) And (SdOn <> 0) Then
  Begin
    For K := 0 To NCell - 1 Do SdRank[K] := -1;
    For K := SdIdx To SdN - 1 Do SdRank[SdOrder[K]] := K;
    If SdRank[S] - SdIdx < 36 Then
    Begin
      Bv := -999999;
      For K := 0 To NCell - 1 Do
        If (AD[K] > 0) And (SdRank[K] >= 0) And (Dgr[K] = 9999) And (SdRank[K] - AD[K] * 3 > Bv) Then
        Begin
          Bv := SdRank[K] - AD[K] * 3; Best := K;
        End;
      If (Best >= 0) And (SdRank[Best] > SdRank[S]) Then
      Begin
        AiGoalCell := Best;
        Exit;
      End;
      Best := -1;
    End;
  End;
  For K := 0 To NCell - 1 Do
    If AD[K] >= 0 Then
    Begin
      V := -1;
      If (Mode = MD_ADV) And (ExitOpen <> 0) And (ExitShown <> 0) And (K = ExitC) Then V := AD[K]
      Else If Item[K] <> 0 Then V := 100 + AD[K]
      Else If (K <> S) And (AiBan[K] < Tick) And (Useful(P, K) > 0) Then V := 200 + AD[K] * 4 - Useful(P, K) * 3;
      If (V >= 0) And (V < Bs) Then
      Begin
        Bs := V; Best := K;
      End;
    End;
  { Bataille : apres 40 secondes, ou s'il ne reste rien a casser pres
    de soi, on va chercher l'adversaire }
  If (Mode = MD_BATTLE) And ((Best < 0) Or (TimeT < 80 * TPS) Or (Bs > 240)) Then
  Begin
    { vers l'adversaire }
    Q := 1 - P; Bv := 999999; Bb := -1;
    If PA[Q] = 1 Then
    Begin
      Qc := PlCell(Q);
      For K := 0 To NCell - 1 Do
        If (AD[K] > 0) And SafeCell(K) Then
        Begin
          Dd := Abs(K Mod GC - Qc Mod GC) + Abs(K Div GC - Qc Div GC);
          If (Dd * 10 + AD[K] < Bv) And (Dd >= 1) Then
          Begin
            Bv := Dd * 10 + AD[K]; Bb := K;
          End;
        End;
    End;
    If Bb >= 0 Then Best := Bb;
  End;
  AiGoalCell := Best;
End;

{ case au hasard pas trop loin (promenade quand il n'y a rien a faire) }
Function AiRandomCell : LongInt;
Var K, N, T : LongInt;
Begin
  AiRandomCell := -1;
  N := 0;
  For K := 0 To NCell - 1 Do If (AD[K] > 0) And (AD[K] <= 6) And SafeCell(K) Then Inc(N);
  If N = 0 Then Exit;
  T := Rnd(N);
  For K := 0 To NCell - 1 Do
    If (AD[K] > 0) And (AD[K] <= 6) And SafeCell(K) Then
    Begin
      If T = 0 Then
      Begin
        AiRandomCell := K;
        Exit;
      End;
      Dec(T);
    End;
End;

Function OwnRemote(P : LongInt) : Boolean;
Var K : LongInt;
Begin
  OwnRemote := False;
  For K := 0 To MaxBomb - 2 Do If (BmA[K] <> 0) And (BmOwn[K] = P) And (BmRem[K] <> 0) Then OwnRemote := True;
End;


{ entre deux cases, en allant vers D : la case devant brulera-t-elle
  pendant qu'on y sera ? (Dgr deja calcule) }
Function FlameRisk(P, D, Extra : LongInt) : Boolean;
Var B, Rem, Sp, Tb : LongInt;
Begin
  FlameRisk := False;
  If (PFlame[P] <> 0) Or (PInvT[P] > 0) Then Exit;
  Case D Of
    D_RIGHT : Begin B := CI(PX[P] Div CS + 1, PY[P] Div CS); Rem := CS - PX[P] Mod CS; End;
    D_LEFT : Begin B := CI(PX[P] Div CS, PY[P] Div CS); Rem := PX[P] Mod CS; End;
    D_DOWN : Begin B := CI(PX[P] Div CS, PY[P] Div CS + 1); Rem := CS - PY[P] Mod CS; End;
  Else
    Begin B := CI(PX[P] Div CS, PY[P] Div CS); Rem := PY[P] Mod CS; End;
  End;
  If (B < 0) Or (B >= NCell) Then Exit;
  Sp := PSpeed(P);
  Tb := (Rem * 4 + Sp - 1) Div Sp;
  If Flame[B] > 0 Then FlameRisk := True
  Else If (Dgr[B] < 9000) And (Dgr[B] <= Tb + (CS * 2 + Sp - 1) Div Sp + 3 + Extra) Then FlameRisk := True;
End;

Procedure AiThink(P : LongInt);
Var S, Sx, Sy, D, G, Sf, Sr : LongInt;
Begin
  PIn[P] := 0;
  If (PA[P] <> 1) Or (State <> S_PLAY) Then Exit;
  S := PlCell(P);
  Sx := (S Mod GC) * CS; Sy := (S Div GC) * CS;
  If (PX[P] <> Sx) Or (PY[P] <> Sy) Then
  Begin
    { entre deux cases : continuer, ou revenir au milieu de la case }
    If AiDir[P] <> 0 Then PIn[P] := AiDir[P]
    Else If PX[P] < Sx Then PIn[P] := D_RIGHT
    Else If PX[P] > Sx Then PIn[P] := D_LEFT
    Else If PY[P] < Sy Then PIn[P] := D_DOWN
    Else PIn[P] := D_UP;
    AiWhy[P] := 1;
    { flamme ou ennemi devant : rebrousser chemin si c'est plus sur }
    ComputeDanger(P);
    D := PIn[P]; G := RevDir(D);
    { revenir en arriere dans le souffle d'une bombe : il faut du temps pour en ressortir }
    Sf := Ord(Not FlameRisk(P, D, 0)) * 1000; Sr := Ord(Not FlameRisk(P, G, 3 * TicksPerCell(P) + 10)) * 1000 - 5;
    If (Mode = MD_ADV) And (PInvT[P] = 0) Then
    Begin
      Sf := Sf + MinX(MonClear(P, D), 60); Sr := Sr + MinX(MonClear(P, G), 60);
    End
    Else
    Begin
      Sf := Sf + 60; Sr := Sr + 60;
    End;
    If Sr > Sf Then
    Begin
      PIn[P] := G; AiDir[P] := G;
      AiWhy[P] := 4;
    End;
    Exit;
  End;
  { bloque depuis longtemps : promenade }
  If (AiLastX[P] = PX[P]) And (AiLastY[P] = PY[P]) Then Inc(AiStuck[P]) Else AiStuck[P] := 0;
  AiLastX[P] := PX[P]; AiLastY[P] := PY[P];
  ComputeDanger(P);
  ComputeMonNear;
  AiDir[P] := 0;
  { menace : fuir }
  If (Dgr[S] < 9999) Or (Flame[S] > 0) Or (MonNear[S] <> 0) Then
  Begin
    D := FleeDir(P, S);
    AiDir[P] := D; PIn[P] := D;
    AiWhy[P] := 2;
    If MonNear[S] <> 0 Then AiWhy[P] := 3;
    Exit;
  End;
  { a l'abri : detonateur }
  If (PRemote[P] <> 0) And OwnRemote(P) Then
  Begin
    Inc(AiDet[P]);
    If AiDet[P] >= 4 Then
    Begin
      AiDet[P] := 0;
      Detonate(P);
    End;
    Exit;
  End;
  { poser une bombe ici ? }
  If CanPlace(P) And (Useful(P, S) > 0) Then
  Begin
    If EscapeOk(P, S) Then
    Begin
      PlaceBomb(P);
      Exit;
    End;
    AiBan[S] := Tick + 120;
  End;
  { aller vers un but }
  AiBfs(P, S, False, Mode = MD_ADV);
  If (AiWander[P] > Tick) Or (AiStuck[P] > 100) Then
  Begin
    If AiStuck[P] > 100 Then
    Begin
      AiWander[P] := Tick + 50;
      AiStuck[P] := 0;
    End;
    G := AiRandomCell;
  End
  Else
  Begin
    G := AiGoalCell(P, S);
    If G < 0 Then G := AiRandomCell;
  End;
  AiGoal[P] := G;
  AiWhy[P] := 5;
  If G >= 0 Then
  Begin
    D := AP[G];
    AiDir[P] := D; PIn[P] := D;
  End;
End;

{ ==================================================================== }
{ Deroulement de la partie                                              }
{ ==================================================================== }

Procedure PlayMsg;
Begin
  If AutoAll <> 0 Then
    Msg := 'D' + Chr(130) + 'monstration : un clic, une touche ou la manette l''arr' + Chr(136) + 'te.'
  Else If Mode = MD_BATTLE Then
  Begin
    If PAI[1] <> 0 Then Msg := 'Bataille contre l''ordinateur : fl' + Chr(138) + 'ches et Espace.'
    Else Msg := 'J1 : fl' + Chr(138) + 'ches, Espace, Entr' + Chr(130) + 'e. J2 : Z Q S D (W A S D), E, R.';
  End
  Else Msg := 'Fl' + Chr(138) + 'ches : marcher, Espace : bombe. Trouvez la sortie !';
End;

Function TimeMax : LongInt;
Begin
  If Diff = 0 Then TimeMax := 250 * TPS Else If Diff = 2 Then TimeMax := 160 * TPS Else TimeMax := 200 * TPS;
End;

Procedure StartLevel;
Var K : LongInt;
Begin
  Mode := MD_ADV;
  BuildAdventure(Level);
  PlacePlayer(0, 1, 1);
  PA[1] := 0;
  For K := 0 To NCell - 1 Do AiBan[K] := 0;
  TimeT := TimeMax; KillsLv := 0;
  State := S_INTRO; Wait := 0;
  Show('Niveau ' + IStr(Level), IStr(NumMon) + ' ennemis : ' + MonName(MaxTypeLv) + ', ...', C_HUDT);
  PlayMsg;
  Snd(SN_START);
  RenderAll;
End;

Procedure NewGame;
Begin
  Mode := MD_ADV; PAI[0] := AutoAll; PAI[1] := 0;
  Score := 0; NextLife := 50000; GameTicks := 0;
  If Diff = 0 Then Lives := 5 Else If Diff = 2 Then Lives := 2 Else Lives := 3;
  Level := StartLevel0;
  ResetStats(0);
  { la bataille met la portee a 2 : en Aventure on part de 1 }
  PRange[0] := 1;
  GmStart;
  StartLevel;
End;

Procedure StartRound;
Var K : LongInt;
Begin
  Mode := MD_BATTLE;
  BuildBattle;
  ResetStats(0); ResetStats(1);
  PlacePlayer(0, 1, 1); PlacePlayer(1, GC - 2, GR - 2);
  PFace[1] := D_UP;
  For K := 0 To NCell - 1 Do AiBan[K] := 0;
  TimeT := 120 * TPS; RoundWin := 0;
  State := S_INTRO; Wait := 0;
  Show('Manche ' + IStr(Round), 'Premier ' + Chr(133) + ' ' + IStr(WinsNeeded) + ' manches', C_HUDT);
  PlayMsg;
  Snd(SN_START);
  RenderAll;
End;

Procedure NewBattle(Ai : LongInt);
Begin
  Mode := MD_BATTLE; PAI[0] := AutoAll; PAI[1] := Ai; BatP2AI := Ai;
  PWins[0] := 0; PWins[1] := 0; Round := 1;
  StartRound;
End;

{ fin de la partie d'Aventure : meilleurs scores, statistiques }
Procedure RecordScore;
Var K, J : LongInt;
Begin
  If (AutoAll <> 0) Or (TestMode <> 0) Or (Score <= 0) Then Exit;
  For K := 0 To 4 Do
    If Score > TopS[K] Then
    Begin
      For J := 4 DownTo K + 1 Do
      Begin
        TopS[J] := TopS[J - 1]; TopL[J] := TopL[J - 1];
      End;
      TopS[K] := Score; TopL[K] := Level;
      Exit;
    End;
End;

Procedure SaveIni; Forward;

Procedure GameOver;
Begin
  State := S_OVER; Wait := 0;
  If Score > Best Then Best := Score;
  RecordScore;
  GmEnd;
  If TestMode = 0 Then SaveIni;
  Show('Partie termin' + Chr(130) + 'e', 'Pointage : ' + IStr(Score) + '   F2 : nouvelle partie', C_HUDR);
  Msg := 'Partie termin' + Chr(130) + 'e au niveau ' + IStr(Level) + '. Pointage : ' + IStr(Score) + '.';
  Snd(SN_OVER);
  RenderHud;
End;

Procedure LevelClear;
Begin
  State := S_CLEAR; Wait := 0;
  Inc(NLevels);
  Show('Niveau ' + IStr(Level) + ' r' + Chr(130) + 'ussi !', 'Bonus de temps : 10 points par seconde', C_GREEN);
  Msg := 'Niveau ' + IStr(Level) + ' r' + Chr(130) + 'ussi !';
  Snd(SN_CLEAR);
End;

{ la sortie s'ouvre quand il ne reste plus d'ennemi }
Procedure CheckExit;
Var O, Ex, Ey : LongInt;
Begin
  If Mode <> MD_ADV Then Exit;
  If NumMon = 0 Then O := 1 Else O := 0;
  If O <> ExitOpen Then
  Begin
    ExitOpen := O;
    If ExitC >= 0 Then RenderCell(ExitC);
    If (O <> 0) And (ExitShown <> 0) Then
    Begin
      Msg := 'Tous les ennemis sont vaincus : la sortie est ouverte !';
      SndAt(SN_EXIT, 200, 256);
    End
    Else If O <> 0 Then Msg := 'Tous les ennemis sont vaincus : trouvez la sortie sous une brique !';
  End;
  If (ExitOpen <> 0) And (ExitShown <> 0) And (Tick Mod 6 = 0) Then RenderCell(ExitC);
  If (ExitOpen <> 0) And (ExitShown <> 0) And (PA[0] = 1) And (PlCell(0) = ExitC) Then
  Begin
    Ex := (ExitC Mod GC) * CS; Ey := (ExitC Div GC) * CS;
    If (Abs(PX[0] - Ex) <= 8) And (Abs(PY[0] - Ey) <= 8) Then LevelClear;
  End;
End;

{ fin d'une manche de Bataille }
Procedure CheckRound;
Var P, N, W : LongInt;
Begin
  If Mode <> MD_BATTLE Then Exit;
  N := 0; W := -1;
  For P := 0 To 1 Do If PA[P] = 1 Then
  Begin
    Inc(N);
    W := P;
  End;
  If N >= 2 Then Exit;
  Inc(RoundWin);
  { un court moment : les deux peuvent bruler dans la meme explosion }
  If RoundWin < 40 Then Exit;
  If (PA[0] = 2) Or (PA[1] = 2) Then Exit;
  State := S_ROUND; Wait := 0;
  If N = 1 Then
  Begin
    Inc(PWins[W]);
    If W = 0 Then Show('Joueur 1 gagne la manche', IStr(PWins[0]) + ' - ' + IStr(PWins[1]), C_HUDT)
    Else If PAI[1] <> 0 Then Show('L''ordinateur gagne la manche', IStr(PWins[0]) + ' - ' + IStr(PWins[1]), C_HUDR)
    Else Show('Joueur 2 gagne la manche', IStr(PWins[0]) + ' - ' + IStr(PWins[1]), C_HUDT);
    Snd(SN_WIN);
  End
  Else
  Begin
    Show('Manche nulle', IStr(PWins[0]) + ' - ' + IStr(PWins[1]), C_WHITE);
    Snd(SN_OVER);
  End;
  Msg := Banner + ' (' + Banner2 + ').';
  RenderHud;
End;

Procedure PlayersAnim;
Var P : LongInt;
Begin
  For P := 0 To 1 Do
  Begin
    If PA[P] = 2 Then
    Begin
      Inc(PDieT[P]);
      If PDieT[P] >= 44 Then PA[P] := 3;
    End;
    If (PA[P] = 1) And (PInvT[P] > 0) Then Dec(PInvT[P]);
  End;
End;

Procedure PopsStep;
Var K : LongInt;
Begin
  For K := 0 To MaxPop - 1 Do If PopT[K] > 0 Then Dec(PopT[K]);
End;

{ le monde : bombes, flammes, briques, ennemis, coups }
Procedure WorldStep;
Begin
  BombsStep;
  FlameStep;
  If Mode = MD_ADV Then MonstersStep;
  Hits;
  SuddenStep;
End;

Procedure ReadInputs; Forward;

Procedure Step;
Var P, Sec : LongInt;
Begin
  Inc(Tick); BoomTick := 0;
  PopsStep;
  PlayersAnim;
  Case State Of
    S_INTRO :
      Begin
        Inc(Wait);
        If Wait >= 60 Then
        Begin
          State := S_PLAY; Banner := '';
          FullBlit := 1;
        End;
      End;
    S_PLAY :
      Begin
        Inc(GameTicks);
        ReadInputs;
        For P := 0 To 1 Do If (PAI[P] <> 0) And (PA[P] = 1) Then AiThink(P);
        For P := 0 To 1 Do PlayerMove(P);
        Pickups;
        WorldStep;
        If State <> S_PLAY Then Exit;
        { minuterie }
        If TimeT > 0 Then
        Begin
          Dec(TimeT);
          If TimeT Mod TPS = 0 Then
          Begin
            RenderHud;
            Sec := TimeT Div TPS;
            If (Sec <= 10) And (Sec > 0) And (SdOn = 0) Then SndAt(SN_WARN, 0, 180);
          End;
          If TimeT = 0 Then
          Begin
            If Mode = MD_ADV Then TimeUp
            Else
            Begin
              SdOn := 1; SdIdx := 0; SdT := 0;
              Msg := 'Mort subite : les blocs tombent !';
              Snd(SN_TIMEUP);
              RenderHud;
            End;
          End;
        End;
        If Mode = MD_ADV Then
        Begin
          CheckExit;
          If (State = S_PLAY) And (PA[0] <> 1) Then
          Begin
            State := S_DIE; Wait := 0;
          End;
        End
        Else CheckRound;
      End;
    S_DIE :
      Begin
        BombsStep; FlameStep; MonstersStep; Hits;
        Inc(Wait);
        If (Wait > 70) And (PA[0] = 3) Then
        Begin
          Dec(Lives);
          If Lives <= 0 Then
          Begin
            Lives := 0;
            GameOver;
          End
          Else
          Begin
            LoseSpecials(0);
            StartLevel;
          End;
        End;
      End;
    S_CLEAR :
      Begin
        Inc(Wait);
        If Wait > 20 Then
        Begin
          If TimeT > 0 Then
          Begin
            { bonus de temps : deux secondes par tic, 10 points chacune }
            If TimeT >= 2 * TPS Then
            Begin
              TimeT := TimeT - 2 * TPS;
              AddScore(20);
            End
            Else
            Begin
              TimeT := 0;
              AddScore(10);
            End;
            RenderHud;
            Wait := 21;
          End
          Else If Wait > 110 Then
          Begin
            Inc(Level);
            StartLevel;
          End;
        End;
      End;
    S_ROUND :
      Begin
        BombsStep; FlameStep;
        Inc(Wait);
        If Wait > 110 Then
        Begin
          If (PWins[0] >= WinsNeeded) Or (PWins[1] >= WinsNeeded) Then
          Begin
            State := S_MATCH; Wait := 0;
            If PWins[0] >= WinsNeeded Then Show('Joueur 1 remporte la bataille !', 'F2 : Aventure   F3, F4 : bataille', C_GREEN)
            Else If PAI[1] <> 0 Then Show('L''ordinateur remporte la bataille', 'F2 : Aventure   F3, F4 : bataille', C_HUDR)
            Else Show('Joueur 2 remporte la bataille !', 'F2 : Aventure   F3, F4 : bataille', C_GREEN);
            Msg := Banner;
            Snd(SN_CLEAR);
          End
          Else
          Begin
            Inc(Round);
            StartRound;
          End;
        End;
      End;
    S_OVER, S_MATCH :
      If AutoAll <> 0 Then
      Begin
        Inc(Wait);
        If Wait > DemoWait Then NewGame;
      End;
  End;
End;

{ ==================================================================== }
{ Image de chaque tic                                                   }
{ ==================================================================== }

Procedure BannerDraw;
Var W, X, Y, Sc, H : LongInt;
Begin
  If Banner = '' Then Exit;
  If Length(Banner) * 16 <= BW - 32 Then Sc := 2 Else Sc := 1;
  W := Length(Banner) * 8 * Sc;
  If Length(Banner2) * 8 > W Then W := Length(Banner2) * 8;
  W := W + 28;
  If W > BW - 4 Then W := BW - 4;
  H := 24 + FontH * Sc;
  X := (BW - W) Div 2; Y := HudH + 150;
  Rect(X, Y, X + W - 1, Y + H - 1, C_BAN);
  Rect(X, Y, X + W - 1, Y, C_BANE); Rect(X, Y + H - 1, X + W - 1, Y + H - 1, C_BANE);
  Rect(X, Y, X, Y + H - 1, C_BANE); Rect(X + W - 1, Y, X + W - 1, Y + H - 1, C_BANE);
  Rect(X + 2, Y + 2, X + W - 3, Y + 2, C_HUD2);
  ImgTextSh(Fb, X + (W - Length(Banner) * 8 * Sc) Div 2, Y + 4, Banner, BannerC, C_BLACK, Sc);
  ImgText(Fb, X + (W - Length(Banner2) * 8) Div 2, Y + 6 + FontH * Sc, Banner2, C_WHITE, 1);
  MarkRect(X, Y, X + W - 1, Y + H - 1);
End;

Procedure Compose;
Var K, X, Y, F, S, P, Md : LongInt;
Begin
  Move(Back, Fb, SizeOf(Fb));
  { briques qui brulent }
  For K := 0 To NCell - 1 Do
    If Tile[K] = TL_BURN Then
    Begin
      F := (BurnDur - BurnT[K]) * 4 Div BurnDur;
      If F > 3 Then F := 3;
      If F < 0 Then F := 0;
      PutSpr(Fb, SP_BURN + F, (K Mod GC) * CS, HudH + (K Div GC) * CS, 0, False);
      MarkCell(K);
    End;
  { bombes : elles gonflent et degonflent }
  For K := 0 To MaxBomb - 2 Do
    If BmA[K] <> 0 Then
    Begin
      F := (Tick Div 5 + K) Mod 4;
      If F = 3 Then F := 1;
      If (BmRem[K] = 0) And (BmT[K] < 20) And (Tick Mod 4 < 2) Then Md := 2 Else Md := 0;
      PutSpr(Fb, SP_BOMB + F, (BmC[K] Mod GC) * CS, HudH + (BmC[K] Div GC) * CS, Md, False);
      MarkCell(BmC[K]);
    End;
  { flammes }
  For K := 0 To NCell - 1 Do
    If Flame[K] > 0 Then
    Begin
      If Flame[K] > FlameDur Div 2 - 2 Then S := SP_FL + FlKind[K] Else S := SP_FLS + FlKind[K];
      PutSpr(Fb, S, (K Mod GC) * CS, HudH + (K Div GC) * CS, 0, False);
      MarkCell(K);
    End;
  { ennemis }
  For K := 0 To MaxMon - 1 Do
  Begin
    X := MX[K]; Y := HudH + MY[K];
    S := SP_MON + (MT[K] - 1) * 2 + ((MX[K] + MY[K]) Div 7 + Tick Div 9) Mod 2;
    If MA[K] = 1 Then
    Begin
      PutSpr(Fb, S, X, Y, 0, False);
      MarkRect(X, Y, X + CS - 1, Y + CS - 1);
    End
    Else If MA[K] = 2 Then
    Begin
      If MDieT[K] > 22 Then
      Begin
        If (Tick Div 2) Mod 2 = 0 Then Md := 2 Else Md := 0;
        PutSpr(Fb, S, X, Y, Md, False);
      End
      Else PutSprSmall(S, X + CS Div 2, Y + CS Div 2, MDieT[K] * 100 Div 22, 2);
      MarkRect(X, Y, X + CS - 1, Y + CS - 1);
    End
    Else If (MA[K] = 3) And (MWait[K] < 12) And (Tick Mod 2 = 0) Then
    Begin
      PutSprSmall(S, X + CS Div 2, Y + CS Div 2, 100 - MWait[K] * 6, 0);
      MarkRect(X, Y, X + CS - 1, Y + CS - 1);
    End;
  End;
  { joueurs }
  For P := 0 To 1 Do
  Begin
    X := PX[P]; Y := HudH + PY[P];
    If PA[P] = 1 Then
    Begin
      If PIn[P] = 0 Then F := 0 Else F := 1 + (PWalk[P] Div 5) Mod 2;
      Md := P;
      If (PInvT[P] > 0) And ((PInvT[P] > 100) Or (Tick Mod 4 < 2)) And (Tick Mod 6 < 3) Then Md := 2;
      PutSpr(Fb, SP_PL + (PFace[P] - 1) * 3 + F, X, Y, Md, False);
      MarkRect(X, Y, X + CS - 1, Y + CS - 1);
    End
    Else If PA[P] = 2 Then
    Begin
      F := PDieT[P] Div 11;
      If F > 3 Then F := 3;
      PutSpr(Fb, SP_PDIE + F, X, Y, P, False);
      MarkRect(X, Y, X + CS - 1, Y + CS - 1);
    End;
  End;
  { points gagnes }
  For K := 0 To MaxPop - 1 Do
    If PopT[K] > 0 Then
    Begin
      X := PopX[K]; Y := PopY[K] - (40 - PopT[K]) Div 2;
      ImgTextSh(Fb, X, Y, PopS[K], C_WHITE, C_BLACK, 1);
      MarkRect(X - 1, Y - 1, X + Length(PopS[K]) * 8 + 1, Y + FontH + 10);
    End;
  BannerDraw;
End;

{ ==================================================================== }
{ Fenetre : panneau, barre d'etat                                       }
{ ==================================================================== }

Var
  LastSig, LastMsg : String;

Procedure LifeIcon(X, Y, P : LongInt);
Begin
  If P = 0 Then FBar(X, Y, X + 11, Y + 4, CLR_YELLOW) Else FBar(X, Y, X + 11, Y + 4, CLR_RED);
  FBar(X + 2, Y + 5, X + 9, Y + 8, CLR_PINK);
  If P = 0 Then FBar(X + 1, Y + 9, X + 10, Y + 12, CLR_DARKGREEN) Else FBar(X + 1, Y + 9, X + 10, Y + 12, CLR_BLUE);
End;

Function Specials(P : LongInt) : String;
Var S : String;
Begin
  S := '';
  If PRemote[P] <> 0 Then S := S + 'D';
  If PWall[P] <> 0 Then S := S + 'M';
  If PBombP[P] <> 0 Then S := S + 'B';
  If PFlame[P] <> 0 Then S := S + 'I';
  If PInvT[P] > 0 Then S := S + '*' + IStr((PInvT[P] + TPS - 1) Div TPS);
  Specials := S;
End;

Function PanelKey : String;
Begin
  PanelKey := IStr(Mode) + '/' + IStr(Score) + '/' + IStr(Level) + '/' + IStr(Lives) + '/' + IStr(NumMon) + '/' +
              IStr(Best) + '/' + IStr(PBombs[0]) + IStr(PRange[0]) + IStr(PSpdL[0]) + Specials(0) + '/' +
              IStr(PBombs[1]) + IStr(PRange[1]) + IStr(PSpdL[1]) + Specials(1) + '/' + IStr(PWins[0]) +
              IStr(PWins[1]) + IStr(Round) + '/' + IStr(PadConn) + IStr(PadUse);
End;

Procedure PlayerLines(Y, P : LongInt);
Var S : String; C : LongInt;
Begin
  If P = 0 Then C := CLR_DARKBLUE Else C := CLR_DARKRED;
  If Mode = MD_ADV Then S := 'Artificier'
  Else If P = 0 Then S := 'Joueur 1'
  Else If PAI[1] <> 0 Then S := 'Ordinateur'
  Else S := 'Joueur 2';
  LifeIcon(PnX, Y + 2, P);
  OutTxt(PnX + 16, Y, S, C, CLR_PALEGRAY);
  OutTxt(PnX, Y + 16, 'Bombes ' + IStr(PBombs[P]) + '  Port' + Chr(130) + 'e ' + IStr(PRange[P]), CLR_BLACK, CLR_PALEGRAY);
  OutTxt(PnX, Y + 32, 'Vitesse ' + IStr(PSpdL[P] + 1), CLR_BLACK, CLR_PALEGRAY);
  S := '';
  If PRemote[P] <> 0 Then S := S + 'D' + Chr(130) + 'ton. ';
  If PWall[P] <> 0 Then S := S + 'Mur ';
  If PBombP[P] <> 0 Then S := S + 'Bombe ';
  If PFlame[P] <> 0 Then S := S + 'Feu ';
  If PInvT[P] > 0 Then S := S + '*' + IStr((PInvT[P] + TPS - 1) Div TPS) + 's';
  If S <> '' Then OutTxt(PnX, Y + 48, Copy(S, 1, 22), CLR_DARKGREEN, CLR_PALEGRAY);
End;

Procedure DrawCounters;
Var S : String;
Begin
  LastSig := PanelKey;
  FBar(PnX + 2, 28, PnX + PW - 3, 66, CLR_WHITE);
  If Mode = MD_ADV Then S := IStr(Score) Else S := IStr(PWins[0]) + ' - ' + IStr(PWins[1]);
  BigText(PnX + PW - 8 - Length(S) * 16, 31, S, CLR_DARKBLUE, CLR_WHITE);
  FBar(PnX, 72, PnX + PW - 1, 260, CLR_PALEGRAY);
  If Mode = MD_ADV Then
  Begin
    OutTxt(PnX, 74, 'Niveau : ' + IStr(Level), CLR_DARKBLUE, CLR_PALEGRAY);
    OutTxt(PnX, 92, 'Vies : ' + IStr(Lives), CLR_BLACK, CLR_PALEGRAY);
    OutTxt(PnX, 110, 'Ennemis : ' + IStr(NumMon), CLR_BLACK, CLR_PALEGRAY);
    If Best > 0 Then OutTxt(PnX, 128, 'Record : ' + IStr(Best), CLR_DARKRED, CLR_PALEGRAY);
    PlayerLines(152, 0);
  End
  Else
  Begin
    OutTxt(PnX, 74, 'Manche : ' + IStr(Round), CLR_DARKBLUE, CLR_PALEGRAY);
    OutTxt(PnX, 92, 'En ' + IStr(WinsNeeded) + ' manches gagnantes', CLR_BLACK, CLR_PALEGRAY);
    PlayerLines(114, 0);
    PlayerLines(188, 1);
  End;
  FBar(PnX, 398, PnX + PW - 1, 413, CLR_PALEGRAY);
  If (PadOk = 0) Or (PadConn = 0) Then OutTxt(PnX, 398, 'Manette : aucune', CLR_DARKBLUE, CLR_PALEGRAY)
  Else If PadUse = 0 Then OutTxt(PnX, 398, 'Manette : coup' + Chr(130) + 'e', CLR_DARKBLUE, CLR_PALEGRAY)
  Else OutTxt(PnX, 398, 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te', CLR_DARKBLUE, CLR_PALEGRAY);
End;

Procedure DrawPanel;
Begin
  If Mode = MD_ADV Then OutTxt(PnX, 8, 'Pointage  ', CLR_BLACK, CLR_PALEGRAY)
  Else OutTxt(PnX, 8, 'Manches   ', CLR_BLACK, CLR_PALEGRAY);
  Edge(PnX, 26, PnX + PW - 1, 68, CLR_DARKGRAY, CLR_WHITE);
  Edge(PnX + 1, 27, PnX + PW - 2, 67, CLR_BLACK, CLR_PALEGRAY);
  DrawCounters;
  Button(PnX, 266, PW, 28, 'Nouvelle partie');
  Button(PnX, 300, PW, 28, 'Pause');
  OutTxt(PnX, 336, 'Fl' + Chr(138) + 'ches : marcher', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 352, 'Espace : bombe', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 368, 'Entr' + Chr(130) + 'e : d' + Chr(130) + 'tonateur', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 384, 'P : pause, F1 : r' + Chr(138) + 'gles', CLR_DARKGRAY, CLR_PALEGRAY);
End;

Procedure DrawStatus;
Begin
  LastMsg := Msg;
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Copy(Msg, 1, 76), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  Compose;
  BlitRect(Hps, 0, 0, BW - 1, BH - 1);
  FullBlit := 0;
  DrawPanel;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure Frame1;
Begin
  If Client = 0 Then Exit;
  Compose;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitDirty(Hps);
  If PanelKey <> LastSig Then
  Begin
    If Mode = MD_ADV Then OutTxt(PnX, 8, 'Pointage  ', CLR_BLACK, CLR_PALEGRAY)
    Else OutTxt(PnX, 8, 'Manches   ', CLR_BLACK, CLR_PALEGRAY);
    DrawCounters;
  End;
  If Msg <> LastMsg Then DrawStatus;
  Dummy := WinReleasePS(Hps);
End;

{ ==================================================================== }
{ Clavier, manette                                                      }
{ ==================================================================== }

Function KD(Sc : LongInt) : Boolean;
Begin
  KD := KrnKbdCtl(10, Sc) = 1;
End;

Var
  KPrev1D, KPrev9D : LongInt;

Procedure Choose(P, B : LongInt);
Var N : LongInt;
Begin
  N := B And Not PPrev[P];
  PPrev[P] := B; PBitsOf[P] := B;
  If N <> 0 Then PCur[P] := DirOfBits(N)
  Else If (PCur[P] = 0) Or ((B And BitOfDir(PCur[P])) = 0) Then PCur[P] := DirOfBits(B);
  PIn[P] := PCur[P];
End;

Function TwoHumans : Boolean;
Begin
  TwoHumans := (Mode = MD_BATTLE) And (PAI[1] = 0) And (AutoAll = 0);
End;

Procedure ReadInputs;
Var B1, B2, D, V : LongInt; Act : Boolean;
Begin
  Act := False;
  If (TestMode = 0) And (Client <> 0) And (InDlg = 0) Then Act := WinQueryActiveWindow(HWND_DESKTOP) = Frame;
  B1 := 0; B2 := 0;
  If Act Then
  Begin
    If KD($C8) Or KD($48) Then B1 := B1 Or 1;
    If KD($D0) Or KD($50) Then B1 := B1 Or 2;
    If KD($CB) Or KD($4B) Then B1 := B1 Or 4;
    If KD($CD) Or KD($4D) Then B1 := B1 Or 8;
    If TwoHumans Then
    Begin
      If KD($11) Then B2 := B2 Or 1;
      If KD($1F) Then B2 := B2 Or 2;
      If KD($1E) Then B2 := B2 Or 4;
      If KD($20) Then B2 := B2 Or 8;
      V := Ord(KD($1D));
      If (V <> 0) And (KPrev1D = 0) Then PlaceBomb(1);
      KPrev1D := V;
    End;
    V := Ord(KD($9D));
    If (V <> 0) And (KPrev9D = 0) Then Detonate(0);
    KPrev9D := V;
  End;
  For D := 1 To 4 Do
  Begin
    If Hold1[D] > 0 Then
    Begin
      B1 := B1 Or BitOfDir(D);
      Dec(Hold1[D]);
    End;
    If Hold2[D] > 0 Then
    Begin
      B2 := B2 Or BitOfDir(D);
      Dec(Hold2[D]);
    End;
  End;
  B1 := B1 Or PadBits;
  If PAI[0] = 0 Then Choose(0, B1);
  If TwoHumans Then Choose(1, B2);
End;

Procedure SetMark(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  If Frame = 0 Then Exit;
  M := WinWindowFromID(Frame, $8005);
  If M = 0 Then Exit;
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SetMarks;
Begin
  SetMark(CM_EASY, Diff = 0); SetMark(CM_NORMAL, Diff = 1); SetMark(CM_HARD, Diff = 2);
  SetMark(CM_SLOW, SpeedMs = 55); SetMark(CM_MEDIUM, SpeedMs = 40); SetMark(CM_FAST, SpeedMs = 30);
  SetMark(CM_DEMO, AutoAll <> 0); SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_PAUSE, State = S_PAUSE);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  SetMark(CM_PAD1, PadIdx = 0); SetMark(CM_PAD2, PadIdx = 1);
  SetMark(CM_PAD3, PadIdx = 2); SetMark(CM_PAD4, PadIdx = 3);
End;

Procedure SetSpeed(Ms : LongInt);
Begin
  SpeedMs := Ms;
  SetMarks;
  If (Client <> 0) And (InDlg = 0) Then Dummy := WinStartTimer(Hab, Client, 1, SpeedMs);
End;

Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If AutoAll <> 0 Then Dummy := WinSetWindowText(Frame, Z('L''homme ' + Chr(133) + ' la bombe - D' + Chr(130) + 'monstration'))
  Else If Mode = MD_BATTLE Then Dummy := WinSetWindowText(Frame, Z('L''homme ' + Chr(133) + ' la bombe - Bataille'))
  Else Dummy := WinSetWindowText(Frame, Z('L''homme ' + Chr(133) + ' la bombe'));
End;

Var
  PauseFrom : LongInt;
  PauseMsg : String;

Procedure TogglePause;
Begin
  If (State = S_PLAY) Or (State = S_INTRO) Then
  Begin
    PauseFrom := State; PauseMsg := Msg;
    State := S_PAUSE;
    Show('Pause', 'P ou Espace : reprendre', C_GREEN);
    Msg := 'Pause.';
  End
  Else If State = S_PAUSE Then
  Begin
    State := PauseFrom; Banner := '';
    If State = S_INTRO Then Wait := 59;
    Msg := PauseMsg;
  End;
  SetMarks;
  FullBlit := 1;
End;

Procedure StartDemo;
Begin
  If AutoAll <> 0 Then Exit;
  AutoAll := 1;
  PadDir := 0;
  SetMarks;
  NewGame;
  SetTitle;
  Redraw;
End;

Procedure StopDemo;
Begin
  If AutoAll = 0 Then Exit;
  AutoAll := 0;
  SetMarks;
  NewGame;
  SetTitle;
  Redraw;
End;

Procedure GoBattle(Ai : LongInt);
Begin
  If AutoAll <> 0 Then
  Begin
    AutoAll := 0;
    SetMarks;
  End;
  NewBattle(Ai);
  SetTitle;
  Redraw;
End;

Procedure GoNew;
Begin
  If AutoAll <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  NewGame;
  SetTitle;
  Redraw;
End;

{ etat de la manette -> joueur 1 et commandes ; appele a chaque tic }
Procedure PadApply(B, Hat, LX, LY : LongInt);
Var Nw, Dir : LongInt;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  Dir := 0;
  If ((B And GB_UP) <> 0) Or (Hat = 7) Or (Hat = 0) Or (Hat = 1) Then Dir := Dir Or 1;
  If ((B And GB_DOWN) <> 0) Or ((Hat >= 3) And (Hat <= 5)) Then Dir := Dir Or 2;
  If ((B And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Then Dir := Dir Or 4;
  If ((B And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Then Dir := Dir Or 8;
  If (Abs(LX) > PadStick) Or (Abs(LY) > PadStick) Then
  Begin
    If Abs(LX) >= Abs(LY) Then
    Begin
      If LX < 0 Then Dir := Dir Or 4 Else Dir := Dir Or 8;
    End
    Else If LY > 0 Then Dir := Dir Or 1 Else Dir := Dir Or 2;
  End;
  If AutoAll <> 0 Then
  Begin
    If (Nw <> 0) Or ((Dir And Not PadDir) <> 0) Then StopDemo;
    PadDir := Dir; PadBits := 0;
    Exit;
  End;
  PadDir := Dir; PadBits := Dir;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    If (State = S_OVER) Or (State = S_MATCH) Then GoNew Else TogglePause;
    Exit;
  End;
  If (Nw And GB_VIEW) <> 0 Then
  Begin
    GoNew;
    Exit;
  End;
  If (Nw And GB_X) <> 0 Then
  Begin
    StartDemo;
    Exit;
  End;
  If (Nw And GB_A) <> 0 Then
  Begin
    If State = S_PLAY Then PlaceBomb(0)
    Else If State = S_PAUSE Then TogglePause
    Else If State = S_OVER Then GoNew
    Else If State = S_MATCH Then GoBattle(BatP2AI);
  End;
  If (Nw And GB_B) <> 0 Then Detonate(0);
End;

Procedure PadPoll;
Var R, Cn : LongInt;
Begin
  PadBits := 0;
  If (PadOk = 0) Or (PadUse = 0) Or (TestMode <> 0) Then Exit;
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
    PadConn := Cn; PadDir := 0; RumbleT := 0;
    If Cn <> 0 Then
    Begin
      PadPrev := GpSt[1];
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e.';
    End
    Else Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
  End;
  If PadConn = 0 Then Exit;
  PadApply(GpSt[1], GpSt[10], GpSt[2], GpSt[3]);
End;

Procedure PadReset;
Begin
  PadQuiet;
  PadConn := 0; PadPrev := 0; PadDir := 0; PadBits := 0;
End;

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

Procedure PadStatus;
Var R, N, Cn : LongInt;
Begin
  LClr;
  If GpMod = 0 Then
  Begin
    LAdd('GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue au clavier.');
    Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If PadOk = 0 Then
  Begin
    If PadErr = -1000 Then LAdd('GAMEPAD.DLL est charg' + Chr(130) + 'e, mais il lui manque des fonctions.')
    Else LAdd('GAMEPAD.DLL est charg' + Chr(130) + 'e, mais GpOpen a ' + Chr(130) + 'chou' + Chr(130) +
              ' (code ' + IStr(PadErr) + ') : pas de contr' + Chr(147) + 'leur USB utilisable.');
    Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  N := DllCall(FnCount, 0, 0, 0, 0);
  LAdd('Manette choisie : ' + IStr(PadIdx + 1));
  If PadUse <> 0 Then LAdd(' (utilis' + Chr(130) + 'e par le jeu).' + Chr(10))
  Else LAdd(' (le jeu ne l''utilise pas : menu Manette).' + Chr(10));
  If Cn <> 0 Then LAdd('Connexion : branch' + Chr(130) + 'e et pr' + Chr(136) + 'te.' + Chr(10))
  Else LAdd('Connexion : aucune manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'tect' + Chr(130) + 'e.' + Chr(10));
  If (PadIdx < N) And (FnInfo <> 0) And (DllCall(FnInfo, PadIdx, LongInt(@GpInf), 0, 0) = 0) Then
  Begin
    LAdd('Nom : ' + GpZStr(192) + Chr(10));
    LAdd('Protocole : ' + GpZStr(320) + Chr(10));
  End;
  LAdd(Chr(10) + 'Manettes connues : ' + IStr(N) + '.');
  Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Reglages et meilleurs scores : BOMBE.INI                              }
{ ==================================================================== }

Var
  IniPath : String;
  IniBuf : Array[0..2047] Of Byte;
  IniLen : LongInt;

Procedure IniPathSet;
Var S : String; K : LongInt;
Begin
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, K) Else S := 'C:\';
  IniPath := S + 'BOMBE.INI';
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
  IniLen := 0;
  IniPut('[Bombe]');
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  IniPut('NumManette=' + IStr(PadIdx + 1));
  IniPut('Vitesse=' + IStr(SpeedMs));
  IniPut('Difficulte=' + IStr(Diff));
  For K := 0 To 4 Do IniPut('Score' + IStr(K + 1) + '=' + IStr(TopS[K]) + ',' + IStr(TopL[K]));
  If TestMode <> 0 Then Exit;
  H := 0; Act := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Dummy := DosWrite(H, LongInt(@IniBuf), IniLen, LongInt(@Act));
  Dummy := DosClose(H);
End;

Procedure IniLine(S : String);
Var Key, Rest : String; P, V, V2, E, K : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := Copy(S, 1, P - 1);
  For K := 1 To Length(Key) Do Key[K] := UpCase(Key[K]);
  Rest := Copy(S, P + 1, 40);
  If (Length(Key) = 6) And (Copy(Key, 1, 5) = 'SCORE') Then
  Begin
    K := Ord(Key[6]) - Ord('1');
    If (K < 0) Or (K > 4) Then Exit;
    P := Pos(',', Rest);
    If P = 0 Then Exit;
    Val(Copy(Rest, 1, P - 1), V, E);
    If E <> 0 Then Exit;
    Val(Copy(Rest, P + 1, 10), V2, E);
    If E <> 0 Then Exit;
    TopS[K] := V; TopL[K] := V2;
    Exit;
  End;
  Val(Rest, V, E);
  If E <> 0 Then Exit;
  If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0)
  Else If Key = 'NUMMANETTE' Then
  Begin
    If V < 1 Then V := 1;
    If V > 4 Then V := 4;
    PadIdx := V - 1;
  End
  Else If Key = 'VITESSE' Then
  Begin
    If (V = 55) Or (V = 40) Or (V = 30) Then SpeedMs := V;
  End
  Else If Key = 'DIFFICULTE' Then
  Begin
    If (V >= 0) And (V <= 2) Then Diff := V;
  End;
End;

Procedure IniParse;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To IniLen Do
    If (K = IniLen) Or (IniBuf[K] = 13) Or (IniBuf[K] = 10) Then
    Begin
      If S <> '' Then IniLine(S);
      S := '';
    End
    Else If Length(S) < 60 Then S := S + Chr(IniBuf[K]);
End;

Procedure LoadIni;
Var H, Act : LongInt;
Begin
  H := 0; Act := 0; IniLen := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  If DosRead(H, LongInt(@IniBuf), SizeOf(IniBuf), LongInt(@IniLen)) <> 0 Then IniLen := 0;
  Dummy := DosClose(H);
  If (IniLen < 0) Or (IniLen > SizeOf(IniBuf)) Then IniLen := 0;
  IniParse;
End;

{ ==================================================================== }
{ Aide                                                                  }
{ ==================================================================== }

Procedure ShowScores;
Var K : LongInt;
Begin
  LClr;
  LAdd('Meilleurs scores de l''Aventure (BOMBE.INI) :' + Chr(10) + Chr(10));
  For K := 0 To 4 Do
    If TopS[K] > 0 Then LAdd(IStr(K + 1) + '.  ' + IStr(TopS[K]) + ' points, niveau ' + IStr(TopL[K]) + Chr(10))
    Else LAdd(IStr(K + 1) + '.  -' + Chr(10));
  LAdd(Chr(10) + 'Difficult' + Chr(130) + ' : ');
  If Diff = 0 Then LAdd('facile.') Else If Diff = 2 Then LAdd('difficile.') Else LAdd('normale.');
  Dummy := LMsgBox('Meilleurs scores', MB_OK Or MB_INFORMATION);
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Posez des bombes (Espace) : au bout de 3 secondes, elles ' + Chr(130) + 'clatent en croix (une case au ' +
       'd' + Chr(130) + 'part). La flamme s''arr' + Chr(136) + 'te aux colonnes, d' + Chr(130) + 'truit la premi' +
       Chr(138) + 're brique, ');
  LAdd('br' + Chr(150) + 'le ennemis et joueurs et fait ' + Chr(130) + 'clater les autres bombes.' + Chr(10) + Chr(10));
  LAdd('On ne traverse pas une bombe, sauf celle qu''on vient de poser ; les ennemis non plus.' + Chr(10) + Chr(10));
  LAdd('Sous les briques : des bonus et la sortie, qui s''ouvre quand tous les ennemis sont vaincus. Une flamme ' +
       'sur la sortie ou sur un bonus en fait sortir des ennemis.' + Chr(10) + Chr(10));
  LAdd('Temps ' + Chr(130) + 'coul' + Chr(130) + ' : les spectres arrivent. Un ennemi ou une flamme co' + Chr(150) +
       'te une vie. Une vie de plus tous les 50000 points ; ennemis d''une m' + Chr(136) + 'me explosion : points ' +
       'doubl' + Chr(130) + 's.' + Chr(10) + Chr(10));
  LAdd('Bataille (F3 : ' + Chr(133) + ' deux, F4 : contre l''ordinateur) : le dernier debout gagne la manche ; ' +
       'mort subite apr' + Chr(138) + 's 2 minutes ; 3 manches pour gagner.');
  Dummy := LMsgBox('L''homme ' + Chr(133) + ' la bombe - R' + Chr(138) + 'gles du jeu', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Joueur 1 : fl' + Chr(138) + 'ches (marcher tant qu''elles sont tenues ; pour tourner, appuyez sur la ' +
       'nouvelle direction avant le coin), Espace (bombe), Entr' + Chr(130) + 'e ou Ctrl droit (d' + Chr(130) +
       'tonateur).' + Chr(10));
  LAdd('Joueur 2 (Bataille) : Z Q S D sur un clavier fran' + Chr(135) + 'ais, W A S D sur un clavier ' +
       'am' + Chr(130) + 'ricain, E ou Ctrl gauche (bombe), R (d' + Chr(130) + 'tonateur).' + Chr(10) + Chr(10));
  LAdd('P ou Echap : pause ; F2 ou N : nouvelle partie ; F3 : bataille ' + Chr(133) + ' deux ; F4 : bataille ' +
       'contre l''ordinateur ; D : d' + Chr(130) + 'monstration ; F1 : r' + Chr(138) + 'gles.' + Chr(10) + Chr(10));
  LAdd('Manette (GAMEPAD.DLL) : croix, chapeau ou stick gauche (marcher), A (bombe), B (d' + Chr(130) +
       'tonateur), Start (pause), Affichage (nouvelle partie), X (d' + Chr(130) + 'monstration).' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration : l''ordinateur joue seul ; un clic, une touche ou la manette l''arr' +
       Chr(136) + 'te.');
  Dummy := LMsgBox('L''homme ' + Chr(133) + ' la bombe - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure ShowFoes;
Var T : LongInt;
Begin
  LClr;
  LAdd('Les ennemis (points, vitesse, ruse) :' + Chr(10) + Chr(10));
  For T := 1 To 8 Do
  Begin
    LAdd(MonName(T) + ' : ' + IStr(MonPtsT[T]) + ' points, ');
    Case MonSpdT[T] Of
      3 : LAdd('lent');
      4 : LAdd('normal');
      5, 6 : LAdd('rapide');
    Else
      LAdd('tr' + Chr(138) + 's rapide');
    End;
    Case MonIntT[T] Of
      0 : LAdd(', va au hasard');
      1 : LAdd(', se dirige vers vous');
    Else
      LAdd(', vous suit par le plus court chemin');
    End;
    If MonPassT[T] <> 0 Then LAdd(', traverse les briques');
    If T = 8 Then LAdd(' (temps ' + Chr(130) + 'coul' + Chr(130) + ')');
    LAdd('.' + Chr(10));
  End;
  LAdd(Chr(10) + 'Les sortes plus fortes arrivent avec les niveaux.');
  Dummy := LMsgBox('L''homme ' + Chr(133) + ' la bombe - Les ennemis', MB_OK Or MB_INFORMATION);
End;

Procedure ShowItems;
Begin
  LClr;
  LAdd('Bonus cach' + Chr(130) + 's sous les briques (1000 points) :' + Chr(10) + Chr(10));
  LAdd('Bombe : une bombe de plus ' + Chr(133) + ' la fois (10 au plus).' + Chr(10));
  LAdd('Flamme : la flamme va une case plus loin (10 au plus).' + Chr(10));
  LAdd('Vitesse : marcher plus vite (trois fois au plus).' + Chr(10));
  LAdd('D' + Chr(130) + 'tonateur : les bombes n''' + Chr(130) + 'clatent plus seules ; Entr' + Chr(130) +
       'e fait ' + Chr(130) + 'clater la plus ancienne.' + Chr(10));
  LAdd('Passe-muraille : traverser les briques.' + Chr(10));
  LAdd('Passe-bombe : traverser les bombes.' + Chr(10));
  LAdd('Ignifug' + Chr(130) + ' : les flammes ne br' + Chr(150) + 'lent plus.' + Chr(10));
  LAdd('Invincibilit' + Chr(130) + ' : 30 secondes sans craindre ni flammes ni ennemis.' + Chr(10));
  LAdd('Vie suppl' + Chr(130) + 'mentaire.' + Chr(10) + Chr(10));
  LAdd('Les cinq bonus sp' + Chr(130) + 'ciaux (du d' + Chr(130) + 'tonateur ' + Chr(133) + ' l''invincibilit' +
       Chr(130) + ') sont perdus avec une vie.');
  Dummy := LMsgBox('L''homme ' + Chr(133) + ' la bombe - Les bonus', MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  LClr;
  LAdd('L''homme ' + Chr(133) + ' la bombe pour OS2-Zero (Presentation Manager) : posez des bombes, cassez ' +
       'les briques, trouvez la sortie.' + Chr(10) + Chr(10));
  LAdd('Aventure sans fin de niveaux, Bataille ' + Chr(133) + ' deux joueurs ou contre l''ordinateur, sons, ' +
       'manette de jeu, d' + Chr(130) + 'monstration et meilleurs scores.' + Chr(10) + Chr(10));
  LAdd('Dans l''esprit des jeux de poseurs de bombes ; dessins, ennemis, niveaux et sons originaux.' + Chr(10) +
       Chr(10));
  LAdd('Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) + ' par OS2PC.');
  Dummy := LMsgBox('A propos de L''homme ' + Chr(133) + ' la bombe', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  If (AutoAll <> 0) And ((Id = CM_NEW) Or (Id = CM_PAUSE)) Then
  Begin
    StopDemo;
    Exit;
  End;
  Case Id Of
    CM_NEW : GoNew;
    CM_PAUSE : TogglePause;
    CM_BAT2 : GoBattle(0);
    CM_BATAI : GoBattle(1);
    CM_DEMO : If AutoAll <> 0 Then StopDemo Else StartDemo;
    CM_SCORES : ShowScores;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_EASY, CM_NORMAL, CM_HARD :
      Begin
        Diff := Id - CM_EASY;
        SetMarks;
        SaveIni;
        Msg := 'Difficult' + Chr(130) + ' chang' + Chr(130) + 'e : elle vaut pour la prochaine partie.';
      End;
    CM_SLOW : Begin SetSpeed(55); SaveIni; End;
    CM_MEDIUM : Begin SetSpeed(40); SaveIni; End;
    CM_FAST : Begin SetSpeed(30); SaveIni; End;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        PadUse := 1 - PadUse;
        SetMarks;
        SaveIni;
        Redraw;
      End;
    CM_PADVIB :
      Begin
        PadVib := 1 - PadVib;
        PadQuiet;
        SetMarks;
        SaveIni;
      End;
    CM_PAD1, CM_PAD2, CM_PAD3, CM_PAD4 :
      If PadIdx <> Id - CM_PAD1 Then
      Begin
        PadReset;
        PadIdx := Id - CM_PAD1;
        SetMarks;
        SaveIni;
        Redraw;
      End;
    CM_PADINFO : PadStatus;
    CM_RULES :
      Begin
        If (State = S_PLAY) And (AutoAll = 0) Then TogglePause;
        ShowRules;
      End;
    CM_KEYS : ShowKeys;
    CM_FOES : ShowFoes;
    CM_ITEMS : ShowItems;
    CM_ABOUT : ShowAbout;
  End;
  SetMarks;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk, Sc, D : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2); Sc := (Mp1 Shr 24) And 255;
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If AutoAll <> 0 Then
  Begin
    If (Fl And KC_ALT) <> 0 Then KeyChar := False Else StopDemo;
    Exit;
  End;
  If (Fl And (KC_CTRL Or KC_ALT)) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  { joueur 2 de la Bataille : touches reperees par leur place (code de
    balayage), quel que soit le clavier }
  If TwoHumans And ((Fl And KC_VIRTUALKEY) = 0) Then
  Begin
    D := 0;
    Case Sc Of
      $11 : D := D_UP;
      $1F : D := D_DOWN;
      $1E : D := D_LEFT;
      $20 : D := D_RIGHT;
      $12 : Begin PlaceBomb(1); Exit; End;
      $13 : Begin Detonate(1); Exit; End;
    End;
    If D <> 0 Then
    Begin
      If Not KD(Sc) Then Hold2[D] := 2;
      Exit;
    End;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
      $22 : Begin Command(CM_BAT2); Exit; End;
      $23 : Begin Command(CM_BATAI); Exit; End;
      VK_PAUSE, VK_ESC : Begin TogglePause; Exit; End;
      VK_UP, VK_DOWN, VK_LEFT, VK_RIGHT :
        Begin
          Case Vk Of
            VK_UP : D := D_UP;
            VK_DOWN : D := D_DOWN;
            VK_LEFT : D := D_LEFT;
          Else
            D := D_RIGHT;
          End;
          If Not (KD(Sc) Or KD(Sc + 128)) Then Hold1[D] := 2;
          If State = S_PAUSE Then TogglePause;
          Exit;
        End;
      VK_SPACE :
        Begin
          Case State Of
            S_PLAY : PlaceBomb(0);
            S_PAUSE : TogglePause;
            S_INTRO : Wait := 59;
            S_OVER : GoNew;
            S_MATCH : GoBattle(BatP2AI);
          End;
          Exit;
        End;
      VK_ENTER, VK_NEWLINE :
        Begin
          Case State Of
            S_PLAY : Detonate(0);
            S_OVER : GoNew;
            S_MATCH : GoBattle(BatP2AI);
          End;
          Exit;
        End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      'P' : TogglePause;
      'N' : Command(CM_NEW);
      'D' : StartDemo;
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

Procedure Click(Mx, My : LongInt);
Var X, Y : LongInt;
Begin
  If AutoAll <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  If (X >= PnX) And (X < PnX + PW) Then
  Begin
    If (Y >= 266) And (Y < 294) Then Command(CM_NEW)
    Else If (Y >= 300) And (Y < 328) Then TogglePause;
    Exit;
  End;
  If (X >= OX) And (X < OX + BW) And (Y >= OY) And (Y < OY + BH) Then
  Begin
    If State = S_PAUSE Then TogglePause
    Else If State = S_OVER Then GoNew
    Else If State = S_MATCH Then GoBattle(BatP2AI);
  End;
End;

Var
  MenuUp, MenuStale, AwayT : LongInt;

{ tic de la minuterie : manette, jeu, image, sons ; le jeu s'arrete tant
  qu'un menu est ouvert, et se met en pause quand la fenetre n'est plus
  active }
Procedure GameTick;
Begin
  If LiveTicks < 1000000 Then Inc(LiveTicks);
  SndTick := 0;
  If (MenuUp <> 0) And (WinQueryCapture(HWND_DESKTOP) = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  If (AutoAll = 0) And ((State = S_PLAY) Or (State = S_INTRO)) And (MenuUp = 0) And
     (WinQueryActiveWindow(HWND_DESKTOP) <> Frame) Then
  Begin
    Inc(AwayT);
    If AwayT > 5 Then
    Begin
      TogglePause;
      Msg := 'Pause : la fen' + Chr(136) + 'tre n''est plus active.';
    End;
  End
  Else AwayT := 0;
  If InDlg = 0 Then PadPoll;
  If (State <> S_PAUSE) And (MenuUp = 0) Then Step;
  Frame1;
  If (LivePend <> 0) And ((LiveTicks >= 2) Or (LiveFresh <> 0)) Then SndFlush;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER : If (Lo16(Mp1) = 1) And (InDlg = 0) Then GameTick;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND :
      Begin
        MenuUp := 0;
        Command(Lo16(Mp1));
      End;
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ police 8 x 16 du VGA (VIOCALLS) pour les textes de l'image }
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
{ Essais (/TEST) : sans fenetre, resultat sur COM1                      }
{ ==================================================================== }

Var
  TOk, TBad : LongInt;

Procedure Verdict(Ok : Boolean; S : String);
Begin
  If Ok Then
  Begin
    Inc(TOk);
    ComLog('  ok    ' + S);
  End
  Else
  Begin
    Inc(TBad);
    ComLog('  ECHEC ' + S);
  End;
End;

{ grille vide (colonnes seulement), joueur 1 en (1, 1) }
Procedure TGrid;
Begin
  Mode := MD_ADV; AutoAll := 0; PAI[0] := 0; PAI[1] := 0;
  ClearGrid;
  ResetStats(0);
  PlacePlayer(0, 1, 1); PA[1] := 0;
  MaxTypeLv := 1; State := S_PLAY; TimeT := 9999; Score := 0; NextLife := 50000; Lives := 3;
End;

Procedure TBomb(C, R, Rg, T : LongInt);
Var B : LongInt;
Begin
  B := 0;
  While BmA[B] <> 0 Do Inc(B);
  BmA[B] := 1; BmC[B] := CI(C, R); BmT[B] := T; BmOwn[B] := 1; BmRange[B] := Rg; BmRem[B] := 0;
  BmIn[B * 2] := 0; BmIn[B * 2 + 1] := 0;
  Inc(BombSeq); BmSeq[B] := BombSeq;
  BombAt[CI(C, R)] := B + 1;
End;

Procedure TMon(K, T, C, R, W : LongInt);
Begin
  NewMon(K, T, CI(C, R), W);
  If W = 0 Then MA[K] := 1;
End;

Procedure TSteps(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do
    If State <> S_OVER Then Step;
End;

Function FlameAt(C, R : LongInt) : Boolean;
Begin
  FlameAt := Flame[CI(C, R)] > 0;
End;

Procedure TWalk(D, N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do
  Begin
    Hold1[D] := 2;
    Step;
  End;
  Hold1[D] := 0;
End;

Procedure RunTests;
Var L, K, C, R, N, E, It, Bad, Sd, G, Ticks, Lv, Sc, MaxLv, Tot, B0, Clr, Dth, Rounds : LongInt; Ok : Boolean;
Begin
  TOk := 0; TBad := 0;
  ComLog('BOMBE /TEST : L''homme a la bombe');
  LoadFont;
  MakeSheet; MakeRemap; InitBmi;
  { sons }
  MakeSounds;
  Ok := True;
  For K := 0 To NSnd - 1 Do If SndLen[K] < 200 Then Ok := False;
  Verdict(Ok, 'sons : ' + IStr(NSnd) + ' sons fabriques (' + IStr(NSndBuf) + ' octets)');
  { dessins : aucun vide }
  Ok := True;
  For K := 0 To NSprite - 1 Do
  Begin
    N := 0;
    For R := 0 To CS - 1 Do
      For C := 0 To CS - 1 Do If Sheet[((K Div 16) * CS + R) * SW + (K Mod 16) * CS + C] <> 0 Then Inc(N);
    If N < 20 Then
    Begin
      Ok := False;
      ComLog('    dessin vide : ' + IStr(K));
    End;
  End;
  Verdict(Ok, 'planche : ' + IStr(NSprite) + ' dessins de 28 x 28');

  { ---- grilles de l'Aventure ---- }
  Bad := 0;
  For Sd := 1 To 3 Do
    For L := 1 To 30 Do
    Begin
      Seed := Sd * 7717 + L * 31;
      Mode := MD_ADV;
      BuildAdventure(L);
      E := 0; It := 0;
      For K := 0 To NCell - 1 Do
      Begin
        C := K Mod GC; R := K Div GC;
        If (C = 0) Or (R = 0) Or (C = GC - 1) Or (R = GR - 1) Then
        Begin
          If Tile[K] <> TL_WALL Then Inc(Bad);
        End
        Else If (C Mod 2 = 0) And (R Mod 2 = 0) Then
        Begin
          If Tile[K] <> TL_PILLAR Then Inc(Bad);
        End;
        If (Hid[K] <> 0) And (Tile[K] <> TL_BRICK) Then Inc(Bad);
        If Hid[K] = HID_EXIT Then Inc(E);
        If (Hid[K] >= 1) And (Hid[K] <= NItem) Then Inc(It);
      End;
      If (Tile[CI(1, 1)] <> TL_EMPTY) Or (Tile[CI(2, 1)] <> TL_EMPTY) Or (Tile[CI(1, 2)] <> TL_EMPTY) Then Inc(Bad);
      If (E <> 1) Or (It < 2) Then Inc(Bad);
      N := 0;
      For K := 0 To MaxMon - 1 Do
        If MA[K] <> 0 Then
        Begin
          Inc(N);
          C := MX[K] Div CS; R := MY[K] Div CS;
          If (C - 1) + (R - 1) < 3 Then Inc(Bad);
          If Tile[CI(C, R)] <> TL_EMPTY Then Inc(Bad);
          If (MT[K] < 1) Or (MT[K] > LvMaxType(L)) Then Inc(Bad);
        End;
      If N <> LvCount(L) Then Inc(Bad);
    End;
  Verdict(Bad = 0, 'grilles : 90 niveaux (bordure, colonnes, depart libre, une sortie et des bonus sous des briques, ' +
          'ennemis loin du depart) ; ' + IStr(Bad) + ' defaut(s)');
  Bad := 0;
  For Sd := 1 To 10 Do
  Begin
    Seed := Sd * 913;
    Mode := MD_BATTLE; Round := Sd;
    BuildBattle;
    If (Tile[CI(1, 1)] <> TL_EMPTY) Or (Tile[CI(2, 1)] <> TL_EMPTY) Or (Tile[CI(1, 2)] <> TL_EMPTY) Then Inc(Bad);
    If (Tile[CI(13, 11)] <> TL_EMPTY) Or (Tile[CI(12, 11)] <> TL_EMPTY) Or (Tile[CI(13, 10)] <> TL_EMPTY) Then Inc(Bad);
    If SdN <> 13 * 11 - 30 Then Inc(Bad);
  End;
  Verdict(Bad = 0, 'grilles de la Bataille : deux coins libres, spirale de la mort subite (' + IStr(SdN) + ' cases)');

  { ---- flammes ---- }
  TGrid;
  Tile[CI(5, 3)] := TL_BRICK; Tile[CI(6, 3)] := TL_BRICK;
  TBomb(3, 3, 3, 1);
  TSteps(1);
  Verdict(FlameAt(3, 3) And FlameAt(4, 3) And (Tile[CI(5, 3)] = TL_BURN) And (Tile[CI(6, 3)] = TL_BRICK) And
          Not FlameAt(6, 3), 'flamme : la premiere brique brule, la suivante reste');
  Verdict(FlameAt(3, 4) And FlameAt(3, 5) And FlameAt(3, 6) And Not FlameAt(3, 7) And FlameAt(1, 3) And
          FlameAt(2, 3) And FlameAt(3, 1) And (FlKind[CI(3, 6)] = FK_D) And (FlKind[CI(3, 4)] = FK_V) And
          (FlKind[CI(3, 3)] = FK_C) And (FlKind[CI(4, 3)] = FK_H), 'flamme : croix de portee 3, bouts et milieux');
  TSteps(BurnDur + 1);
  Verdict((Tile[CI(5, 3)] = TL_EMPTY) And Not FlameAt(3, 3), 'flamme eteinte, brique detruite');
  TGrid;
  TBomb(2, 1, 3, 1);
  TSteps(1);
  Verdict(Not FlameAt(2, 2) And Not FlameAt(2, 3) And FlameAt(3, 1) And FlameAt(5, 1) And Not FlameAt(2, 0),
          'flamme : arretee par la colonne et par la bordure');
  { chaine }
  TGrid;
  TBomb(5, 5, 2, 1); TBomb(7, 5, 2, 70); TBomb(7, 7, 2, 70);
  TSteps(1);
  Verdict((BmA[1] = 0) And (BmA[2] = 0) And FlameAt(8, 5) And FlameAt(7, 9) And (NumMon = 0),
          'bombes en chaine : trois bombes, une seule explosion');
  { ennemis tues, points doubles }
  TGrid;
  TMon(0, 1, 5, 7, 0); TMon(1, 1, 3, 9, 0);
  TBomb(3, 7, 2, 1);
  TSteps(1);
  Verdict((MA[0] = 2) And (MA[1] = 2) And (Score = 300), 'ennemis touches par une flamme : 100 + 200 points (' +
          IStr(Score) + ')');
  { joueur brule }
  TGrid;
  PX[0] := CS; PY[0] := 5 * CS;
  TBomb(1, 3, 2, 1);
  TSteps(1);
  Verdict(PA[0] = 2, 'joueur touche par la flamme');
  { ennemi qui touche le joueur }
  TGrid;
  TMon(0, 1, 3, 1, 0);
  MX[0] := CS + 12;
  TSteps(2);
  Verdict(PA[0] <> 1, 'joueur touche par un ennemi');
  { bombe traversee }
  TGrid;
  PlaceBomb(0);
  K := BombAt[CI(1, 1)];
  Verdict((K <> 0) And (BmIn[(K - 1) * 2] = 1), 'bombe posee sous le joueur');
  TWalk(D_RIGHT, 30);
  Verdict(PX[0] >= 2 * CS, 'le joueur quitte sa bombe (' + IStr(PX[0]) + ')');
  Verdict(BmIn[(K - 1) * 2] = 0, 'bombe quittee : plus traversable');
  TWalk(D_LEFT, 20);
  Verdict(PX[0] = 2 * CS, 'la bombe arrete le joueur (' + IStr(PX[0]) + ')');
  PBombP[0] := 1;
  TWalk(D_LEFT, 20);
  Verdict(PX[0] < 2 * CS, 'passe-bombe : le joueur traverse (' + IStr(PX[0]) + ')');
  { une bombe seulement au depart }
  TGrid;
  PlaceBomb(0);
  TWalk(D_RIGHT, 30);
  PlaceBomb(0);
  Verdict(ActiveBombs(0) = 1, 'une seule bombe a la fois au depart');
  PBombs[0] := 2;
  PlaceBomb(0);
  Verdict(ActiveBombs(0) = 2, 'bonus Bombe : deux bombes');
  TSteps(FuseT + 2);
  Verdict((ActiveBombs(0) = 0) And (PA[0] = 2), 'les bombes eclatent apres 3 secondes (le joueur, reste pres, brule)');
  { coin : glisser }
  TGrid;
  PY[0] := CS + 9;
  TWalk(D_RIGHT, 20);
  Verdict((PY[0] = CS) And (PX[0] > CS), 'glissade au coin (' + IStr(PX[0]) + ', ' + IStr(PY[0]) + ')');
  { detonateur }
  TGrid;
  PRemote[0] := 1;
  PlaceBomb(0);
  TWalk(D_RIGHT, 60);
  TWalk(D_DOWN, 40);
  TSteps(200);
  Verdict(ActiveBombs(0) = 1, 'detonateur : la bombe n''eclate pas seule');
  Detonate(0);
  Verdict((ActiveBombs(0) = 0) And FlameAt(1, 1), 'detonateur : Entree la fait eclater');
  { passe-muraille }
  TGrid;
  Tile[CI(2, 1)] := TL_BRICK;
  Verdict(Not PassP(0, 2, 1), 'brique : le joueur ne passe pas');
  PWall[0] := 1;
  Verdict(PassP(0, 2, 1), 'passe-muraille : le joueur passe');
  { bonus pris }
  TGrid;
  Item[CI(2, 1)] := IT_FIRE;
  TWalk(D_RIGHT, 30);
  Verdict((PRange[0] = 2) And (Score = 1000) And (Item[CI(2, 1)] = 0), 'bonus Flamme pris : portee 2, 1000 points');
  { bonus brule : des ennemis en sortent }
  TGrid;
  Item[CI(3, 5)] := IT_BOMB; MaxTypeLv := 2;
  TBomb(3, 3, 3, 1);
  TSteps(1);
  N := NumMon;
  Verdict((Item[CI(3, 5)] = 0) And (N = SpawnN) And (MT[0] = 3), 'bonus touche : detruit, ' + IStr(N) +
          ' ennemis plus forts en sortent');
  TSteps(80);
  N := 0;
  For K := 0 To MaxMon - 1 Do If MA[K] = 1 Then Inc(N);
  Verdict(N = SpawnN, 'les ennemis sortis marchent apres la flamme');
  { sortie }
  TGrid;
  Tile[CI(5, 1)] := TL_BRICK; Hid[CI(5, 1)] := HID_EXIT; ExitC := CI(5, 1);
  TMon(0, 1, 13, 11, 30000);
  PX[0] := CS; PY[0] := 3 * CS;
  TBomb(3, 1, 2, 1);
  TSteps(BurnDur + 3);
  Verdict((ExitShown = 1) And (Tile[CI(5, 1)] = TL_EMPTY) And (ExitOpen = 0), 'sortie decouverte, fermee : un ' +
          'ennemi reste');
  MA[0] := 0;
  TSteps(1);
  Verdict(ExitOpen = 1, 'tous les ennemis vaincus : la sortie s''ouvre');
  PX[0] := 5 * CS; PY[0] := CS;
  TSteps(1);
  Verdict(State = S_CLEAR, 'le joueur sur la sortie ouverte : niveau reussi');
  { sortie touchee : des ennemis sortent }
  TGrid;
  ExitC := CI(5, 1); ExitShown := 1; MaxTypeLv := 4;
  TBomb(3, 1, 3, 1);
  PX[0] := CS; PY[0] := 5 * CS;
  TSteps(1);
  Verdict((NumMon = SpawnN) And (MT[0] = 5), 'flamme sur la sortie : ' + IStr(NumMon) + ' ennemis en sortent');
  { ennemi arrete par une bombe }
  TGrid;
  PX[0] := 13 * CS; PY[0] := 11 * CS;
  Tile[CI(3, 2)] := TL_PILLAR;
  TMon(0, 1, 1, 3, 0);
  For K := 0 To MaxMon - 1 Do;
  TBomb(1, 5, 1, 999); TBomb(3, 3, 1, 999);
  Tile[CI(2, 3)] := TL_EMPTY;
  Tile[CI(1, 2)] := TL_BRICK; Tile[CI(1, 1)] := TL_BRICK;
  Ok := True;
  For K := 1 To 300 Do
  Begin
    Step;
    C := CellAt(MX[0], MY[0]);
    If (C = CI(1, 5)) Or (C = CI(3, 3)) Then Ok := False;
  End;
  Verdict(Ok And (MA[0] = 1), 'les ennemis ne traversent pas les bombes');
  { temps ecoule }
  TGrid;
  TimeT := 1;
  TSteps(1);
  N := 0;
  For K := 0 To MaxMon - 1 Do If (MA[K] <> 0) And (MT[K] = 8) Then Inc(N);
  Verdict((TimeOut = 1) And (N = 5), 'temps ecoule : ' + IStr(N) + ' spectres arrivent');
  { mort subite }
  Mode := MD_BATTLE; Round := 1; PAI[0] := 0; PAI[1] := 0; AutoAll := 0;
  BuildBattle; ResetStats(0); ResetStats(1);
  PlacePlayer(0, 1, 1); PlacePlayer(1, 13, 11); State := S_PLAY; TimeT := 1; PWins[0] := 0; PWins[1] := 0;
  TSteps(14);
  Verdict((SdOn = 1) And (PA[0] <> 1) And (Fallen[CI(1, 1)] = 1) And (Fallen[CI(2, 1)] = 1) And (PA[1] = 1),
          'mort subite : les blocs tombent en spirale, le joueur 1 est pris');
  TSteps(200);
  Verdict((PWins[1] = 1) And (PWins[0] = 0) And (Round = 2), 'mort subite : le joueur 2 gagne la manche');

  { ---- parties jouees par l'ordinateur (Aventure) ---- }
  Tot := 0; MaxLv := 0; Clr := 0; Dth := 0; B0 := 0;
  For G := 1 To 6 Do
  Begin
    Seed := G * 1234567;
    AutoAll := 1; Diff := 1; StartLevel0 := 1; DemoWait := 100;
    NLevels := 0; NDeaths := 0; NBombs := 0; NBricks := 0; NKills := 0;
    NewGame;
    Ticks := 0;
    While (State <> S_OVER) And (Ticks < 25 * 60 * 20) Do
    Begin
      Step;
      Inc(Ticks);
    End;
    ComLog('    partie ' + IStr(G) + ' : niveau ' + IStr(Level) + ', ' + IStr(Score) + ' points, ' + IStr(NLevels) +
           ' niveau(x) reussi(s), ' + IStr(NDeaths) + ' vie(s) perdue(s), ' + IStr(NBombs) + ' bombes, ' +
           IStr(NBricks) + ' briques, ' + IStr(NKills) + ' ennemis, ' + IStr(Ticks Div TPS) + ' s');
    Tot := Tot + Score;
    If Level > MaxLv Then MaxLv := Level;
    Clr := Clr + NLevels; Dth := Dth + NDeaths; B0 := B0 + NBombs;
  End;
  Verdict((Clr >= 2) And (B0 > 40), 'demonstration : 6 parties, ' + IStr(Clr) + ' niveaux reussis, niveau ' +
          IStr(MaxLv) + ' au plus, ' + IStr(Tot Div 6) + ' points en moyenne, ' + IStr(Dth) + ' vies perdues');

  { ---- bataille : ordinateur contre ordinateur ---- }
  Rounds := 0; Sc := 0;
  For G := 1 To 2 Do
  Begin
    Seed := G * 4242;
    AutoAll := 0;
    NewBattle(1); PAI[0] := 1;
    Ticks := 0;
    K := 0; Lv := 0;
    While (State <> S_MATCH) And (Ticks < 25 * 60 * 40) Do
    Begin
      Step;
      Inc(Ticks);
      If State = S_PLAY Then Inc(Lv);
      If (State = S_ROUND) And (K = 0) Then
      Begin
        ComLog('      manche ' + IStr(Round) + ' : ' + IStr(Lv Div TPS) + ' s de jeu, blocs tombes ' + IStr(SdIdx) +
               ', etats ' + IStr(PA[0]) + IStr(PA[1]));
        If Lv > Sc Then Sc := Lv;
        Lv := 0;
      End;
      If State = S_ROUND Then K := 1 Else K := 0;
    End;
    ComLog('    bataille ' + IStr(G) + ' : ' + IStr(PWins[0]) + ' - ' + IStr(PWins[1]) + ' en ' + IStr(Round) +
           ' manches, ' + IStr(Ticks Div TPS) + ' s');
    If State = S_MATCH Then Inc(Rounds);
  End;
  Verdict((Rounds = 2) And (Sc <= 160 * TPS), 'bataille ordinateur contre ordinateur : deux batailles jusqu''au bout, ' +
          'manche la plus longue ' + IStr(Sc Div TPS) + ' s (mort subite a 120 s)');
  { image : dessin d'un tic sans erreur }
  Compose;
  Verdict(True, 'image composee');
  ComLog('BOMBE /TEST : ' + IStr(TOk) + ' reussi(s), ' + IStr(TBad) + ' echec(s)');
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

Var
  Fl, H0, H1, H2, H3, H4, ScrW, ScrH, Fw, Fh, M, K, E, X, Y, Dis, Bat : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919 + 1;
  Msg := ''; AutoAll := 0; Banner := ''; Banner2 := ''; Best := 0; Tick := 0; Bat := 0;
  Client := 0; Frame := 0; Lives := 3; Level := 1; StartLevel0 := 1; State := S_PLAY; SpeedMs := 40; Diff := 1;
  TestMode := 0; InDlg := 0; NDeaths := 0; NLevels := 0; NKills := 0; NBombs := 0; NBricks := 0; DemoWait := 150;
  Mode := MD_ADV; Round := 1; BatP2AI := 1; KPrev1D := 0; KPrev9D := 0; LastSig := ''; LastMsg := '';
  SoundOn := 1; MdmFn := 0; LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveMin := 0; LiveCur := 0;
  LiveLen := 0; LivePlays := 0; LiveFresh := 0; SndTick := 0; SndDrop := 0;
  For K := 0 To NSnd - 1 Do SndCount[K] := 0;
  For K := 0 To 4 Do
  Begin
    TopS[K] := 0; TopL[K] := 0;
  End;
  For K := 0 To 1 Do
  Begin
    PA[K] := 0; PAI[K] := 0; PWins[K] := 0;
  End;
  For K := 0 To MaxMon - 1 Do MA[K] := 0;
  AiMargin := 3; MenuUp := 0; MenuStale := 0; AwayT := 0; PauseMsg := '';
  For K := 0 To MaxBomb - 1 Do BmA[K] := 0;
  { manette : rien tant que GAMEPAD.DLL n'est pas chargee (pas en /TEST) }
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0;
  RumbleT := 0; PadDir := 0; PadBits := 0;
  IniPathSet;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If S = '/TEST' Then TestMode := 1;
  End;
  If TestMode = 0 Then LoadIni;
  For K := 0 To 4 Do If TopS[K] > Best Then Best := TopS[K];
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/LEVEL:') Then
    Begin
      Val(Copy(S, 8, 20), StartLevel0, E);
      If (StartLevel0 < 1) Or (StartLevel0 > 99) Then StartLevel0 := 1;
    End;
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/BATAILLE' Then Bat := 1;
    If S = '/BATAILLE2' Then Bat := 2;
    If S = '/NOSOUND' Then SoundOn := 0;
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MakeSounds;
  MdmInit;
  PadLoad;
  GmLoad;
  If PadOk <> 0 Then
  Begin
    { manette deja branchee }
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
  InitBmi;
  MakeSheet;
  MakeRemap;
  Dummy := WinRegisterClass(Hab, Z('BOMBE'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('BOMBE'), Z2('L''homme ' + Chr(133) + ' la bombe'),
                              0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_BAT2, '~Bataille ' + Chr(133) + ' deux joueurs' + Chr(9) + 'F3');
  MItem(MIS_TEXT, 0, CM_BATAI, 'Bataille contre l''~ordinateur' + Chr(9) + 'F4');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause' + Chr(9) + 'P');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + '~monstration' + Chr(9) + 'D');
  MItem(MIS_TEXT, 0, CM_SCORES, '~Meilleurs scores...');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  H3 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_EASY, '~Facile');
  MItem(MIS_TEXT, 0, CM_NORMAL, '~Normal');
  MItem(MIS_TEXT, 0, CM_HARD, '~Difficile');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SLOW, 'Vitesse ~lente');
  MItem(MIS_TEXT, 0, CM_MEDIUM, 'Vitesse nor~male');
  MItem(MIS_TEXT, 0, CM_FAST, 'Vitesse ~rapide');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MenuClose(H3, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, 'M~anette');
  H4 := MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MItem(MIS_SEPARATOR, 0, 0, '');
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_PADINFO, Chr(144) + 'tat de la ~manette...');
  MenuClose(H4, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + Chr(138) + 'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_FOES, 'Les ~ennemis');
  MItem(MIS_TEXT, 0, CM_ITEMS, 'Les ~bonus');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de L''homme ' + Chr(133) + ' la bombe');
  MenuClose(H2, 6);
  MenuClose(H0, 4);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  ScrW := WinQuerySysValue(HWND_DESKTOP, 20); ScrH := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (ScrW - Fw) Div 2; Y := (ScrH - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := ScrH - Fh;
  CW := CWant; CH := CHWant;
  If Bat = 0 Then NewGame Else NewBattle(2 - Bat);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  SetMarks;
  SetTitle;
  Dummy := WinStartTimer(Hab, Client, 1, SpeedMs);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  GmEnd;
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := DllCall(FnClose, 0, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
