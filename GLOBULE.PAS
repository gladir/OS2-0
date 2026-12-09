{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: GLOBULE - Globule blanc, jeu de poursuite dans les vaisseaux
                sanguins du corps humain, pour le Presentation Manager
                d'OS2-Zero (dossier Jeux du bureau).
}

Program GLOBULE;

{$R-,S-,I-}

{ Compilation : OS2PC GLOBULE.PAS   (produit GLOBULE.EXE)

  Jeu de poursuite dans le genre des jeux de labyrinthe ou l'on mange tout
  ce qu'on croise (realisation originale d'OS2-Zero, dessins, regles et
  carte originaux) : le joueur est un globule blanc (un leucocyte, avec son
  noyau a plusieurs lobes) qui se promene dans les vaisseaux sanguins du
  corps humain et mange les virus et les mechantes bacteries.

  Le corps
  --------
  Le reseau sanguin est un graphe de 47 points (coeur, crosse de l'aorte,
  carotides, cerveau, bras, mains, poumons, foie, estomac, reins, jambes,
  pieds, veines caves...) relies par 64 vaisseaux. Chaque vaisseau est une
  courbe continue (courbe de Bezier du second degre plus une ondulation
  sinusoidale) echantillonnee tous les 8 points ; son rayon va de 20
  (petites arteres) a 40 points (aorte). Les parois ne sont donc pas des
  lignes droites : elles suivent la courbe du vaisseau, comme dans le
  corps. Au demarrage, chaque echantillon "tamponne" un disque dans une
  grille de profondeur (un point de grille tous les 8 points du monde de
  1920 x 4032) : la profondeur est la distance a la paroi (positive dans le
  vaisseau, negative dans le tissu). Le dessin interpole cette grille
  (interpolation bilineaire, faite par increments le long de chaque ligne)
  : le bord des vaisseaux est lisse, avec le tissu (cellules roses),
  l'epaisseur de la paroi (degrade de rose), l'endothelium (liseré clair)
  et le plasma (rose pale) ; les couleurs du plasma battent au rythme du
  coeur. Les vaisseaux sont roses, pas rouges ni bleus.

  La fenetre ne montre qu'une petite partie du corps (400 x 352 points) :
  le globule blanc est toujours au centre et c'est le corps qui defile
  sous lui (on ne recalcule que les bandes qui apparaissent ; le reste est
  deplace dans l'image en memoire). A droite, le corps humain complet
  (silhouette et reseau des vaisseaux) avec un rectangle qui montre la
  partie affichee ; il suit le globule. On y voit aussi les virus (points
  verts), les mechantes bacteries (magenta), les cellules infectees
  (rouge) et le plomb (gris).

  La circulation
  --------------
  Le sang circule : chaque vaisseau a un sens (du coeur vers les organes
  par les arteres, retour au coeur par les veines). Les globules rouges,
  le plomb, le sel, les mineraux et le sucre suivent le courant ; a chaque
  embranchement ils prennent au hasard un des vaisseaux qui partent. Les
  virus et les bacteries nagent aussi a contre-courant de temps en temps.
  Tous se deplacent aussi en travers du vaisseau.

  Regles
  ------
  - Virus : 100 points. Bacterie mechante : 200 points. Cellule infectee
    mangee avant qu'elle n'eclate : 250 points.
  - Globule rouge mange : -50 points ; bonne bacterie (flore utile) : -150.
  - Plomb : le globule blanc qui en mange un en meurt (une vie de moins).
    Les morceaux de plomb se deplacent tres lentement avec le sang.
  - Sel, mineraux, sucre : peu d'effet (10 points ; le sucre donne un peu
    d'energie : le globule va plus vite pendant trois secondes).
  - Un virus qui passe pres d'une cellule de la paroi peut l'infecter :
    apres l'incubation, la cellule eclate et libere trois virus de plus.
    Les mechantes bacteries se divisent de temps en temps.
  - Indicateur de contamination : (2 x virus + 3 x bacteries + 4 x
    cellules infectees) sur 200. A 0 %, le corps est gueri : la partie est
    gagnee (bonus de victoire). A 100 %, ou sans vie, elle est perdue.
  - Trophee a la victoire : or (aucune vie perdue et moins de 8 minutes),
    argent (au plus une vie perdue, ou moins de 12 minutes), bronze sinon ;
    en Facile, un rang de moins. Il est inscrit dans GAMERS.DLL avec le
    pointage (meilleur pointage, parties jouees, gagnees, temps de jeu).
  - Trois niveaux de difficulte (nombre de virus, de bacteries et de
    plomb, vitesse, incubation) ; trois vitesses de jeu.

  Commandes : fleches (le globule garde sa direction, comme dans les jeux
  de labyrinthe, et glisse le long des parois courbes), Espace (s'arreter),
  P ou Echap (pause), F1 (regles), F2 (nouvelle partie), F3 (legende).
  Manette de jeu (menu Manette, GAMEPAD.DLL chargee par DosLoadModule) :
  stick gauche ou croix (direction), A (s'arreter), Menu (pause),
  Affichage (nouvelle partie) ; vibrations quand le globule mange une
  mauvaise chose et quand il meurt.

  GAMERS.DLL (statistiques du joueur) est chargee au demarrage par
  DosLoadModule (le jeu s'en passe si elle manque) : GmGameStart au debut
  d'une partie, GmGameEnd a la fin (gagnee, perdue ou abandonnee), GmAward
  pour le trophee, GmBestScore pour le record affiche.

  Parametres : /SEED:n ; /AUTO (demonstration : l'ordinateur joue, par
  une recherche en largeur dans la grille vers le virus le plus proche) ;
  /NOSOUND ; /TEST (essais sans fenetre, resultats sur le port serie
  COM1 : reseau, parois, deplacements, regles, infection, victoire,
  GAMERS.DLL, parties jouees par l'ordinateur). }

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
  VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_F1 = $20;
  VK_F2 = $21; VK_F3 = $22; VK_PAUSE = $0D;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_PAUSE = 102; CM_QUIT = 103; CM_STATS = 104;
  CM_EASY = 201; CM_NORMAL = 202; CM_HARD = 203; CM_SPD0 = 211; CM_SPD1 = 212; CM_SPD2 = 213;
  CM_SOUND = 221; CM_DEMO = 222; CM_PULSE = 223;
  CM_RULES = 301; CM_KEYS = 302; CM_LEGEND = 303; CM_ABOUT = 304;
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 9000;

  { monde, grille de profondeur, vue, panneau }
  WW = 1920; WH = 4032; GS = 8; GW = 241; GH = 505; NGrid = GW * GH;
  VW = 400; VH = 352; OX = 8; OY = 8;
  PW = 192; PH = 352; PX0 = 416;
  CWant = 616; CHWant = 390;
  MapX = 4; MapY = 4; MapW = 120; MapH = 252;
  MaxPt = 9000; NNode = 47; NEdge = 64;
  MaxE = 280; MaxTC = 160;
  PR = 13;                       { rayon du globule blanc }
  WALLW = 28;                    { epaisseur de la paroi dessinee (demi-points) }
  { sortes }
  K_VIRUS = 1; K_BAD = 2; K_GOOD = 3; K_RED = 4; K_LEAD = 5; K_SALT = 6; K_MIN = 7; K_SUGAR = 8;
  { etats }
  S_READY = 0; S_PLAY = 1; S_DYING = 2; S_WIN = 3; S_OVER = 4;
  CapBurden = 240;
  SndRate = 11025;

  { couleurs (palette de l'image en memoire) }
  C_T0 = 0; C_W0 = 4; C_E0 = 12; C_L0 = 14; C_LS = 17;
  C_BLACK = 20; C_WHITE = 21; C_CELL = 22; C_CELL2 = 23; C_CELL3 = 24; C_NUC = 25; C_NUC2 = 26; C_GRAN = 27;
  C_VIR = 28; C_VIR2 = 29; C_VIR3 = 30; C_SPIKE = 31; C_BAD = 32; C_BAD2 = 33; C_BAD3 = 34;
  C_GOOD = 35; C_GOOD2 = 36; C_GOOD3 = 37; C_RBC = 38; C_RBC2 = 39; C_RBC3 = 40;
  C_LEAD = 41; C_LEAD2 = 42; C_LEAD3 = 43; C_SALT2 = 45; C_SUGAR = 46; C_SUGAR2 = 47; C_MIN1 = 48; C_MIN2 = 49;
  C_TC = 50; C_TC2 = 51; C_TCN = 52; C_INF = 53; C_INF2 = 54; C_DEAD = 55; C_DEAD2 = 56;
  C_YEL = 57; C_TEXT = 58; C_DIM = 59; C_PANEL = 60; C_PANEL2 = 61; C_SKIN = 62; C_SKIN2 = 63; C_MAPV = 64;
  C_RED = 65; C_GREEN = 66; C_SHADOW = 67; C_GAUGE0 = 68; C_GAUGE1 = 69; C_GAUGE2 = 70; C_MAGENTA = 71;
  C_ORANGE = 72; C_GRAYD = 73; C_HEART = 74;

  { reseau sanguin : points (unites de la carte ; monde = x 16) }
  NodeX : Array[0..NNode - 1] Of LongInt = (
    64, 58, 52, 68, 45, 60, 75, 60, 36, 25, 16, 84, 95, 104, 44, 41, 82, 85, 55, 56, 78, 40, 44, 76,
    58, 47, 73, 44, 77, 42, 80, 64, 66, 49, 51, 53, 73, 70, 67, 23, 31, 42, 97, 89, 78, 67, 60);
  NodeY : Array[0..NNode - 1] Of LongInt = (
    82, 62, 48, 48, 25, 8, 25, 32, 60, 100, 140, 60, 100, 140, 74, 106, 72, 106, 100, 124, 120, 122, 142, 142,
    158, 172, 172, 206, 206, 240, 240, 156, 118, 238, 204, 170, 238, 204, 170, 136, 98, 63, 136, 98, 63, 68, 46);
  NodeName : Array[0..NNode - 1] Of String[26] = (
    'Coeur', 'Crosse de l''aorte', 'Carotide gauche', 'Carotide droite', 'Cerveau (gauche)', 'Cerveau',
    'Cerveau (droite)', 'Cerveau (centre)', 'Epaule droite', 'Coude droit', 'Main droite', 'Epaule gauche',
    'Coude gauche', 'Main gauche', 'Poumon droit', 'Poumon droit (base)', 'Poumon gauche',
    'Poumon gauche (base)', 'Aorte thoracique', 'Tronc coeliaque', 'Foie', 'Estomac', 'Rein droit',
    'Rein gauche', 'Bifurcation aortique', 'Hanche droite', 'Hanche gauche', 'Genou droit', 'Genou gauche',
    'Cheville droite', 'Cheville gauche', 'Veine cave inferieure', 'Veine cave (foie)', 'Pied droit',
    'Genou droit (veine)', 'Hanche droite (veine)', 'Pied gauche', 'Genou gauche (veine)',
    'Hanche gauche (veine)', 'Poignet droit', 'Coude droit (veine)', 'Epaule droite (veine)',
    'Poignet gauche', 'Coude gauche (veine)', 'Epaule gauche (veine)', 'Veine cave superieure',
    'Veine jugulaire');
  { vaisseaux : origine -> destination (sens du sang), rayon (points),
    courbure et ondulation (points), nombre de demi-ondes }
  EdA : Array[0..NEdge - 1] Of LongInt = (
    0, 1, 1, 2, 4, 3, 6, 5, 4, 6, 7, 46, 45, 1, 8, 9, 10, 39, 40, 41, 1, 11, 12, 13, 42, 43, 44,
    0, 14, 15, 0, 16, 17, 1, 18, 19, 19, 21, 20, 19, 22, 19, 23, 19, 31, 32,
    24, 25, 27, 29, 33, 34, 35, 24, 26, 28, 30, 36, 37, 38, 9, 12, 27, 28);
  EdB : Array[0..NEdge - 1] Of LongInt = (
    1, 2, 3, 4, 5, 6, 5, 7, 7, 7, 46, 45, 0, 8, 9, 10, 39, 40, 41, 45, 11, 12, 13, 42, 43, 44, 45,
    14, 15, 0, 16, 17, 0, 18, 19, 20, 21, 20, 32, 22, 31, 23, 31, 24, 32, 0,
    25, 27, 29, 33, 34, 35, 31, 26, 28, 30, 36, 37, 38, 31, 40, 43, 34, 37);
  EdR : Array[0..NEdge - 1] Of LongInt = (
    40, 28, 28, 24, 22, 24, 22, 20, 20, 20, 24, 28, 34, 28, 24, 22, 20, 22, 24, 28, 28, 24, 22, 20, 22, 24, 28,
    30, 24, 28, 30, 24, 28, 36, 34, 24, 24, 20, 26, 22, 22, 22, 22, 32, 34, 36,
    28, 26, 22, 20, 22, 24, 26, 28, 26, 22, 20, 22, 24, 26, 20, 20, 20, 20);
  EdBend : Array[0..NEdge - 1] Of LongInt = (
    30, -20, 20, -24, -30, 24, 30, 20, 10, -10, 0, -20, 10, -24, 20, -16, 30, -16, 20, 20, 24, -20, 16, -30,
    16, -20, -20, -30, -40, 30, 30, 40, -30, -30, 16, -20, 20, 50, 16, -16, 20, 16, -20, 0, 10, -16,
    -16, 20, -16, 30, 16, -20, -16, 16, -20, 16, -30, -16, 20, 16, 0, 0, 0, 0);
  EdWave : Array[0..NEdge - 1] Of LongInt = (
    0, 8, 8, 0, 6, 0, 6, 10, 6, 6, 10, 6, 0, 6, 10, 8, 0, 8, 10, 6, 6, 10, 8, 0, 8, 10, 6,
    0, 12, 8, 0, 12, 8, 0, 8, 8, 8, 10, 6, 6, 6, 6, 6, 12, 8, 6,
    0, 12, 10, 0, 10, 12, 0, 0, 12, 10, 0, 10, 12, 0, 6, 6, 6, 6);
  EdK : Array[0..NEdge - 1] Of LongInt = (
    1, 2, 2, 1, 2, 1, 2, 3, 2, 2, 2, 1, 1, 2, 3, 2, 1, 2, 3, 2, 2, 3, 2, 1, 2, 3, 2,
    1, 3, 2, 1, 3, 2, 1, 2, 2, 2, 3, 2, 2, 2, 2, 2, 3, 2, 2,
    1, 3, 3, 1, 3, 3, 1, 1, 3, 3, 1, 3, 3, 1, 2, 2, 2, 2);

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  { grille de profondeur (demi-points, + 128), textures, table des couleurs }
  Grid : Array[0..NGrid - 1] Of Byte;
  PassG : Array[0..NGrid - 1] Of Byte;
  TexT, TexL : Array[0..4095] Of Byte;
  Lut : Array[0..1023] Of Byte;
  SqrtH : Array[0..9999] Of Word;
  { vaisseaux echantillonnes }
  NPt : LongInt;
  PtX, PtY, PtNX, PtNY, PtE : Array[0..MaxPt - 1] Of LongInt;
  EP0, ENP, ELen : Array[0..NEdge - 1] Of LongInt;
  { images : vue (Back : fond, Fb : fond + objets), panneau }
  Back, Fb : Array[0..VW * VH - 1] Of Byte;
  Pb, PbBack : Array[0..PW * PH - 1] Of Byte;
  RowTmp : Array[0..VW - 1] Of Byte;
  Bmi, BmiP : Array[0..16 + 256 * 4 - 1] Of Byte;
  Pal : Array[0..255] Of LongInt;
  TgtW, TgtH, TgtA : LongInt;
  CamX, CamY, CamOk : LongInt;
  { cellules de la paroi : 0 saine, 1 infectee, 2 morte ; minuterie }
  NTC : LongInt;
  TcX, TcY, TcE, TcSt, TcT : Array[0..MaxTC - 1] Of LongInt;
  { objets qui circulent }
  EOn, EK, EEd, EPos, EDir, ELat, ELatV, ESpd, EX, EY, EAnim, ETimer, EVx, EVy : Array[0..MaxE - 1] Of LongInt;
  { globule blanc (positions en 1/16 de point) }
  PX, PY, PDir, PWant, PVx, PVy, PMouth, PInv, PBoost, PDead : LongInt;
  { partie }
  State, StT, Score, Best, Lives, LivesLost, Diff, Speed, SoundOn, AutoAll, TestMode, Seed, Tick, Paused : LongInt;
  GameMs, Contam, NVir, NBad, NInf, Beat, PulseOn, Reported, Medal, StartBurden : LongInt;
  Modal, MenuUp, MenuStale, WasActive, LastMs, AccMs, PanelDirty, MsgT : LongInt;
  DivT, AiT, AiDir, Frm, EatV, EatB, EatC, NInfect, NBurst, PathLen, Stuck : LongInt;
  Msg, LastMsg, Banner, Banner2, Region, PlayerNm : String;
  { sons }
  SndBuf : Array[0..39999] Of Byte;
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
  { recherche en largeur (demonstration) }
  BfsQ : Array[0..NGrid - 1] Of LongInt;
  BfsFrom, BfsTgt : Array[0..NGrid - 1] Of Byte;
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

Function TimeStr(Ms : LongInt) : String;
Var S : LongInt; T : String;
Begin
  S := Ms Div 1000;
  T := IStr(S Mod 60);
  If Length(T) < 2 Then T := '0' + T;
  TimeStr := IStr(S Div 60) + ':' + T;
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

{ sinus entier : A sur 256 pas par tour, resultat entre -256 et 256 }
Function SinW(A : LongInt) : LongInt;
Var T : LongInt;
Begin
  A := A And 255;
  T := A And 127;
  T := T * (128 - T) Div 16;
  If A >= 128 Then T := -T;
  SinW := T;
End;

Function CosW(A : LongInt) : LongInt;
Begin
  CosW := SinW(A + 64);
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
  GameName = 'Globule blanc';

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
  SN_VIRUS = 0; SN_BACT = 1; SN_BAD = 2; SN_NUT = 3; SN_DIE = 4; SN_INFECT = 5; SN_BURST = 6; SN_WIN = 7;
  SN_START = 8; SN_CELL = 9; SN_OVER = 10;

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

Procedure AddNoise(N, Ms, Vol, Hold : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  If SndLen[N] = 0 Then
  Begin
    SndOfs[N] := NSndBuf; SndPri[N] := SndPrio;
  End;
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
  SndLen[N] := SndLen[N] + Len;
End;

Procedure MakeSounds;
Var K : LongInt;
Begin
  NSndBuf := 0;
  For K := 0 To 15 Do SndLen[K] := 0;
  SndPrio := 1; AddTone(SN_NUT, 1500, 1700, 25, 40);
  SndPrio := 2; AddTone(SN_VIRUS, 700, 1400, 45, 60);
  SndPrio := 2; AddNoise(SN_BACT, 40, 70, 3); AddTone(SN_BACT, 500, 900, 40, 50);
  SndPrio := 2; AddTone(SN_CELL, 400, 1200, 70, 60);
  SndPrio := 3; AddTone(SN_BAD, 260, 150, 160, 70);
  SndPrio := 1; AddTone(SN_INFECT, 220, 180, 60, 35);
  SndPrio := 2; AddNoise(SN_BURST, 140, 80, 6);
  SndPrio := 5; AddTone(SN_DIE, 640, 90, 700, 80);
  SndPrio := 5;
  AddTone(SN_WIN, 523, 523, 120, 60); AddTone(SN_WIN, 659, 659, 120, 60); AddTone(SN_WIN, 784, 784, 120, 60);
  AddTone(SN_WIN, 1047, 1047, 320, 70);
  SndPrio := 4; AddTone(SN_START, 392, 392, 90, 50); AddTone(SN_START, 523, 523, 90, 50);
  AddTone(SN_START, 659, 659, 160, 55);
  SndPrio := 5; AddTone(SN_OVER, 392, 392, 200, 60); AddTone(SN_OVER, 330, 330, 200, 60);
  AddTone(SN_OVER, 262, 200, 500, 70);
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

Function Mix(C1, C2, N, D : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  R := ((C1 Shr 16) And 255) + (((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * N Div D;
  G := ((C1 Shr 8) And 255) + (((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * N Div D;
  B := (C1 And 255) + ((C2 And 255) - (C1 And 255)) * N Div D;
  Mix := (R Shl 16) Or (G Shl 8) Or B;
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

{ couleurs du sang : Lv de 0 (diastole) a 8 (systole) }
Procedure BloodPal(Lv : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 7 Do SetPal(C_W0 + K, Mix(Mix($7A2A42, $D2587C, K, 7), $FF7AA0, Lv, 40));
  SetPal(C_E0, Mix($F08AAA, $FFA8C4, Lv, 10)); SetPal(C_E0 + 1, Mix($FFB4CA, $FFC8DA, Lv, 10));
  SetPal(C_L0, Mix($F4C0D0, $FAC8D8, Lv, 8)); SetPal(C_L0 + 1, Mix($F9D0DE, $FDD8E4, Lv, 8));
  SetPal(C_L0 + 2, Mix($FCDDE8, $FFE6EE, Lv, 8));
  SetPal(C_LS, Mix($EBB2C4, $F2BACC, Lv, 8)); SetPal(C_LS + 1, Mix($F0BED0, $F6C6D6, Lv, 8));
  SetPal(C_LS + 2, Mix($F4CCDA, $F9D4E0, Lv, 8));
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
  { tissu (cellules roses), paroi, endothelium, plasma }
  SetPal(C_T0, $8E3C52); SetPal(C_T0 + 1, $9A4860); SetPal(C_T0 + 2, $5E1E34); SetPal(C_T0 + 3, $702A50);
  BloodPal(0);
  SetPal(C_BLACK, $000000); SetPal(C_WHITE, $FFFFFF);
  SetPal(C_CELL, $F6F6FF); SetPal(C_CELL2, $CFCFEA); SetPal(C_CELL3, $8486B4);
  SetPal(C_NUC, $9C5CCC); SetPal(C_NUC2, $63308E); SetPal(C_GRAN, $DCB6F2);
  SetPal(C_VIR, $54C444); SetPal(C_VIR2, $A6F07C); SetPal(C_VIR3, $2A6A1E); SetPal(C_SPIKE, $E2F25C);
  SetPal(C_BAD, $8A38A0); SetPal(C_BAD2, $C474D8); SetPal(C_BAD3, $4C1666);
  SetPal(C_GOOD, $38A4D8); SetPal(C_GOOD2, $9ADCF8); SetPal(C_GOOD3, $1A5A88);
  SetPal(C_RBC, $C81C28); SetPal(C_RBC2, $EA5260); SetPal(C_RBC3, $820E18);
  SetPal(C_LEAD, $5A6068); SetPal(C_LEAD2, $A0A8B2); SetPal(C_LEAD3, $2C3036);
  SetPal(C_SALT2, $C4CCD6); SetPal(C_SUGAR, $FFF2CC); SetPal(C_SUGAR2, $D8BC80);
  SetPal(C_MIN1, $F2C23C); SetPal(C_MIN2, $3CB4A0);
  SetPal(C_TC, $F2C6A6); SetPal(C_TC2, $CC9274); SetPal(C_TCN, $8A4660);
  SetPal(C_INF, $A6BE68); SetPal(C_INF2, $668A3A); SetPal(C_DEAD, $7A6870); SetPal(C_DEAD2, $4E4248);
  SetPal(C_YEL, $FFE060); SetPal(C_TEXT, $E8ECFF); SetPal(C_DIM, $8C9CC4); SetPal(C_PANEL, $0E1630);
  SetPal(C_PANEL2, $24305A); SetPal(C_SKIN, $E6D2C4); SetPal(C_SKIN2, $A88C80); SetPal(C_MAPV, $E2628C);
  SetPal(C_RED, $FF3C3C); SetPal(C_GREEN, $5CE45C); SetPal(C_SHADOW, $000000); SetPal(C_GAUGE0, $3CC43C);
  SetPal(C_GAUGE1, $E8C43C); SetPal(C_GAUGE2, $E83C3C); SetPal(C_MAGENTA, $E45CE4); SetPal(C_ORANGE, $FF9430);
  SetPal(C_GRAYD, $3A4250); SetPal(C_HEART, $D8203C);
  PalToBmi;
End;

{ cible du dessin : 0 = vue (Fb), 1 = panneau (Pb) }
Procedure Target(N : LongInt);
Begin
  If N = 0 Then
  Begin
    TgtA := LongInt(@Fb); TgtW := VW; TgtH := VH;
  End
  Else
  Begin
    TgtA := LongInt(@Pb); TgtW := PW; TgtH := PH;
  End;
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < TgtW) And (Y >= 0) And (Y < TgtH) Then WrB(TgtA + (TgtH - 1 - Y) * TgtW + X, C);
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > TgtW - 1 Then X2 := TgtW - 1;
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

Procedure Line(X1, Y1, X2, Y2, C : LongInt);
Var N, K : LongInt;
Begin
  N := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  If N = 0 Then
  Begin
    Pix(X1, Y1, C);
    Exit;
  End;
  For K := 0 To N Do Pix(X1 + (X2 - X1) * K Div N, Y1 + (Y2 - Y1) * K Div N, C);
End;

{ capsule (segment epais) de (X1, Y1) a (X2, Y2), demi-largeur R }
Procedure Capsule(X1, Y1, X2, Y2, R, C : LongInt);
Var X, Y, Dx, Dy, L2, T, Px_, Py_, D2, Xa, Xb, Ya, Yb : LongInt;
Begin
  Xa := MinI(X1, X2) - R; Xb := MaxI(X1, X2) + R; Ya := MinI(Y1, Y2) - R; Yb := MaxI(Y1, Y2) + R;
  Dx := X2 - X1; Dy := Y2 - Y1; L2 := Dx * Dx + Dy * Dy;
  For Y := Ya To Yb Do
    For X := Xa To Xb Do
    Begin
      If L2 = 0 Then T := 0
      Else
      Begin
        T := ((X - X1) * Dx + (Y - Y1) * Dy) * 256 Div L2;
        If T < 0 Then T := 0;
        If T > 256 Then T := 256;
      End;
      Px_ := X1 + Dx * T Div 256 - X; Py_ := Y1 + Dy * T Div 256 - Y;
      D2 := Px_ * Px_ + Py_ * Py_;
      If D2 <= R * R + R Then Pix(X, Y, C);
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

{ ==================================================================== }
{ Le corps : vaisseaux, grille de profondeur, textures                  }
{ ==================================================================== }

{ un echantillon (Sx, Sy) de rayon R : disque dans la grille (la
  profondeur gardee est la plus grande : union des disques) }
Procedure Stamp(Sx, Sy, R : LongInt);
Var Gx, Gy, Gx1, Gx2, Gy1, Gy2, Dx, Dy, D2, V, M, M2, Idx : LongInt;
Begin
  M := R + 40;
  M2 := M * M;
  Gx1 := MaxI(0, (Sx - M) Div GS); Gx2 := MinI(GW - 1, (Sx + M) Div GS + 1);
  Gy1 := MaxI(0, (Sy - M) Div GS); Gy2 := MinI(GH - 1, (Sy + M) Div GS + 1);
  For Gy := Gy1 To Gy2 Do
  Begin
    Dy := Gy * GS - Sy;
    For Gx := Gx1 To Gx2 Do
    Begin
      Dx := Gx * GS - Sx;
      D2 := Dx * Dx + Dy * Dy;
      If D2 < M2 Then
      Begin
        If D2 > 9999 Then D2 := 9999;
        V := 2 * R - SqrtH[D2];
        If V > 127 Then V := 127;
        If V < -127 Then V := -127;
        Idx := Gy * GW + Gx;
        If V + 128 > Grid[Idx] Then Grid[Idx] := V + 128;
      End;
    End;
  End;
End;

{ echantillonnage du vaisseau E (tous les 8 points environ) }
Procedure SampleEdge(E : LongInt);
Var Ax, Ay, Bx, By, Dx, Dy, L, N, I, Nx, Ny, Off, X, Y : LongInt;
Begin
  Ax := NodeX[EdA[E]] * 16; Ay := NodeY[EdA[E]] * 16;
  Bx := NodeX[EdB[E]] * 16; By := NodeY[EdB[E]] * 16;
  Dx := Bx - Ax; Dy := By - Ay;
  L := ISqrt(Dx * Dx + Dy * Dy);
  If L < 1 Then L := 1;
  N := L Div 8;
  If N < 2 Then N := 2;
  { normale unitaire (x 256) }
  Nx := -Dy * 256 Div L; Ny := Dx * 256 Div L;
  EP0[E] := NPt; ENP[E] := 0;
  For I := 0 To N Do
  Begin
    If NPt >= MaxPt Then Break;
    Off := EdBend[E] * 4 * I * (N - I) Div (N * N) + EdWave[E] * SinW(EdK[E] * 128 * I Div N) Div 256;
    X := Ax + Dx * I Div N + Nx * Off Div 256;
    Y := Ay + Dy * I Div N + Ny * Off Div 256;
    PtX[NPt] := X; PtY[NPt] := Y; PtE[NPt] := E;
    Inc(NPt);
    Inc(ENP[E]);
  End;
  { normales locales (x 256) }
  For I := 0 To ENP[E] - 1 Do
  Begin
    If I = 0 Then
    Begin
      Dx := PtX[EP0[E] + 1] - PtX[EP0[E]]; Dy := PtY[EP0[E] + 1] - PtY[EP0[E]];
    End
    Else If I = ENP[E] - 1 Then
    Begin
      Dx := PtX[EP0[E] + I] - PtX[EP0[E] + I - 1]; Dy := PtY[EP0[E] + I] - PtY[EP0[E] + I - 1];
    End
    Else
    Begin
      Dx := PtX[EP0[E] + I + 1] - PtX[EP0[E] + I - 1]; Dy := PtY[EP0[E] + I + 1] - PtY[EP0[E] + I - 1];
    End;
    L := ISqrt(Dx * Dx + Dy * Dy);
    If L < 1 Then L := 1;
    PtNX[EP0[E] + I] := -Dy * 256 Div L; PtNY[EP0[E] + I] := Dx * 256 Div L;
  End;
  ELen[E] := ENP[E] * 8;
End;

{ textures 64 x 64 : tissu (cellules : interieur, membrane, noyau) et
  plasma (petites taches) }
Procedure MakeTextures;
Var K, X, Y, J, Dx, Dy, D, D1, D2, B1 : LongInt; Sx, Sy : Array[0..13] Of LongInt;
Begin
  For K := 0 To 13 Do
  Begin
    Sx[K] := Rnd(64); Sy[K] := Rnd(64);
  End;
  For Y := 0 To 63 Do
    For X := 0 To 63 Do
    Begin
      D1 := 99999; D2 := 99999; B1 := 0;
      For J := 0 To 13 Do
      Begin
        Dx := AbsI(X - Sx[J]); Dy := AbsI(Y - Sy[J]);
        If Dx > 32 Then Dx := 64 - Dx;
        If Dy > 32 Then Dy := 64 - Dy;
        D := Dx * Dx + Dy * Dy;
        If D < D1 Then
        Begin
          D2 := D1; D1 := D; B1 := J;
        End
        Else If D < D2 Then D2 := D;
      End;
      If ISqrt(D2) - ISqrt(D1) < 2 Then K := 2
      Else If D1 < 7 Then K := 3
      Else K := B1 And 1;
      TexT[Y * 64 + X] := K;
      K := 0;
      If Rnd(100) < 4 Then K := 3;
      TexL[Y * 64 + X] := K;
    End;
  { taches du plasma un peu plus grosses (2 x 2) }
  For Y := 0 To 62 Do
    For X := 0 To 62 Do
      If (TexL[Y * 64 + X] = 3) And (Rnd(3) = 0) Then
      Begin
        TexL[Y * 64 + X + 1] := 3; TexL[(Y + 1) * 64 + X] := 3;
      End;
End;

{ table des couleurs : profondeur (demi-points + 128) x texture }
Procedure MakeLut;
Var H, T, C, G : LongInt;
Begin
  For H := 0 To 255 Do
    For T := 0 To 3 Do
    Begin
      If H - 128 < -WALLW Then C := C_T0 + T
      Else If H - 128 < 0 Then C := C_W0 + (H - 128 + WALLW) * 8 Div WALLW
      Else If H - 128 < 10 Then
      Begin
        If H - 128 < 4 Then C := C_E0 + 1 Else C := C_E0;
      End
      Else
      Begin
        G := (H - 128 - 10) Div 22;
        If G > 2 Then G := 2;
        If T = 3 Then C := C_LS + G Else C := C_L0 + G;
      End;
      If (C >= C_W0) And (C > C_W0 + 7) And (C < C_E0) Then C := C_W0 + 7;
      Lut[H * 4 + T] := C;
    End;
End;

{ profondeur en 1/16 de point au point (X, Y) du monde (interpolation
  bilineaire de la grille) ; hors du monde : tissu profond }
Function D16(X, Y : LongInt) : LongInt;
Var Gx, Gy, Fx, Fy, I, A, B, C, D, T, U : LongInt;
Begin
  If (X < 0) Or (Y < 0) Or (X >= WW - GS) Or (Y >= WH - GS) Then
  Begin
    D16 := -127 * 8;
    Exit;
  End;
  Gx := X Div GS; Gy := Y Div GS; Fx := X Mod GS; Fy := Y Mod GS;
  I := Gy * GW + Gx;
  A := Grid[I] - 128; B := Grid[I + 1] - 128; C := Grid[I + GW] - 128; D := Grid[I + GW + 1] - 128;
  T := A * (GS - Fx) + B * Fx;
  U := C * (GS - Fx) + D * Fx;
  D16 := (T * (GS - Fy) + U * Fy) Div 8;
End;

{ le centre du globule peut-il etre en (X16, Y16) ? }
Function CanBe(X16, Y16 : LongInt) : Boolean;
Begin
  CanBe := D16(X16 Div 16, Y16 Div 16) >= PR * 16;
End;

{ cellules de la paroi : une tous les 112 points environ, d'un cote puis
  de l'autre, la ou la paroi est bien a sa place (pas dans un autre
  vaisseau) }
Procedure PlaceCells;
Var E, I, Side, P, X, Y, D, K, Ok : LongInt;
Begin
  NTC := 0;
  For E := 0 To NEdge - 1 Do
  Begin
    Side := 1 - 2 * (E And 1);
    I := 7;
    While I < ENP[E] - 7 Do
    Begin
      P := EP0[E] + I;
      X := PtX[P] + PtNX[P] * Side * (EdR[E] + 3) Div 256;
      Y := PtY[P] + PtNY[P] * Side * (EdR[E] + 3) Div 256;
      D := D16(X, Y);
      Ok := Ord((D > -8 * 16) And (D < 5 * 16));
      For K := 0 To NTC - 1 Do
        If AbsI(TcX[K] - X) + AbsI(TcY[K] - Y) < 60 Then Ok := 0;
      If (Ok <> 0) And (NTC < MaxTC) Then
      Begin
        TcX[NTC] := X; TcY[NTC] := Y; TcE[NTC] := E; TcSt[NTC] := 0; TcT[NTC] := 0;
        Inc(NTC);
      End;
      Side := -Side;
      I := I + 14;
    End;
  End;
End;

Procedure BuildWorld;
Var K, E : LongInt;
Begin
  For K := 0 To 9999 Do SqrtH[K] := ISqrt(K * 4);
  FillChar(Grid, SizeOf(Grid), 1);
  NPt := 0;
  For E := 0 To NEdge - 1 Do SampleEdge(E);
  For K := 0 To NPt - 1 Do Stamp(PtX[K], PtY[K], EdR[PtE[K]]);
  { cases ou le centre du globule peut passer (demonstration) }
  For K := 0 To NGrid - 1 Do
    If Grid[K] >= 128 + 2 * PR + 2 Then PassG[K] := 1 Else PassG[K] := 0;
  MakeTextures;
  MakeLut;
  PlaceCells;
End;

{ ==================================================================== }
{ Carte du corps (panneau de droite)                                    }
{ ==================================================================== }

Const
  NShape = 20;
  ShX1 : Array[0..NShape - 1] Of LongInt = (60, 60, 38, 60, 50, 36, 25, 16, 84, 95, 104, 50, 46, 43, 70, 75, 78, 60, 52, 68);
  ShY1 : Array[0..NShape - 1] Of LongInt = (22, 34, 62, 62, 156, 62, 100, 148, 62, 100, 148, 158, 206, 244, 158, 206, 244, 40, 150, 150);
  ShX2 : Array[0..NShape - 1] Of LongInt = (60, 60, 82, 60, 70, 25, 17, 16, 95, 103, 104, 46, 44, 37, 75, 79, 84, 60, 52, 68);
  ShY2 : Array[0..NShape - 1] Of LongInt = (22, 54, 62, 150, 156, 100, 140, 148, 100, 140, 148, 206, 240, 248, 206, 240, 248, 40, 150, 150);
  ShRad : Array[0..NShape - 1] Of LongInt = (19, 10, 11, 26, 18, 9, 8, 8, 9, 8, 8, 12, 9, 5, 12, 9, 5, 0, 0, 0);

Function InBody(X, Y : LongInt) : Boolean;
Var K, Dx, Dy, L2, T, Px_, Py_ : LongInt;
Begin
  InBody := False;
  For K := 0 To NShape - 1 Do
    If ShRad[K] > 0 Then
    Begin
      Dx := ShX2[K] - ShX1[K]; Dy := ShY2[K] - ShY1[K]; L2 := Dx * Dx + Dy * Dy;
      If L2 = 0 Then T := 0
      Else
      Begin
        T := ((X - ShX1[K]) * Dx + (Y - ShY1[K]) * Dy) * 256 Div L2;
        If T < 0 Then T := 0;
        If T > 256 Then T := 256;
      End;
      Px_ := ShX1[K] + Dx * T Div 256 - X; Py_ := ShY1[K] + Dy * T Div 256 - Y;
      If Px_ * Px_ + Py_ * Py_ <= ShRad[K] * ShRad[K] Then
      Begin
        InBody := True;
        Exit;
      End;
    End;
End;

Procedure BuildPanelBack;
Var X, Y, K, R, In_, Up, Dn, Lf, Rt : LongInt;
Begin
  Target(1);
  Rect(0, 0, PW - 1, PH - 1, C_PANEL);
  { ecran de la carte }
  Rect(MapX - 2, MapY - 2, MapX + MapW + 1, MapY + MapH + 1, C_PANEL2);
  Rect(MapX, MapY, MapX + MapW - 1, MapY + MapH - 1, C_BLACK);
  For Y := 0 To MapH - 1 Do
    For X := 0 To MapW - 1 Do
    Begin
      In_ := Ord(InBody(X, Y));
      If In_ <> 0 Then
      Begin
        Up := Ord(InBody(X, Y - 1)); Dn := Ord(InBody(X, Y + 1)); Lf := Ord(InBody(X - 1, Y)); Rt := Ord(InBody(X + 1, Y));
        If (Up = 0) Or (Dn = 0) Or (Lf = 0) Or (Rt = 0) Then Pix(MapX + X, MapY + Y, C_SKIN2)
        Else Pix(MapX + X, MapY + Y, C_SKIN);
      End
      Else If ((X + Y) And 7) = 0 Then Pix(MapX + X, MapY + Y, C_PANEL2);
    End;
  { vaisseaux }
  For K := 0 To NPt - 1 Do
  Begin
    R := EdR[PtE[K]] Div 18;
    If R < 1 Then R := 1;
    If (K And 1) = 0 Then Disc(MapX + PtX[K] Div 16, MapY + PtY[K] Div 16, R - 1, C_MAPV)
    Else Pix(MapX + PtX[K] Div 16, MapY + PtY[K] Div 16, C_MAPV);
  End;
  { le coeur }
  X := MapX + NodeX[0]; Y := MapY + NodeY[0];
  Disc(X - 2, Y - 1, 2, C_HEART); Disc(X + 2, Y - 1, 2, C_HEART);
  For K := 0 To 3 Do Rect(X - 4 + K, Y + K, X + 4 - K, Y + K, C_HEART);
  Frame2(MapX - 2, MapY - 2, MapX + MapW + 1, MapY + MapH + 1, C_DIM);
  Move(Pb, PbBack, SizeOf(Pb));
End;

{ ==================================================================== }
{ Objets qui circulent                                                  }
{ ==================================================================== }

Function KindRad(K : LongInt) : LongInt;
Begin
  Case K Of
    K_VIRUS : KindRad := 8;
    K_BAD, K_GOOD : KindRad := 10;
    K_RED : KindRad := 10;
    K_LEAD : KindRad := 9;
  Else
    KindRad := 5;
  End;
End;

{ vitesse de base en 1/16 de point par pas }
Function KindSpd(K : LongInt) : LongInt;
Var S : LongInt;
Begin
  Case K Of
    K_VIRUS : S := 15;
    K_BAD : S := 11;
    K_GOOD : S := 10;
    K_RED : S := 19;
    K_LEAD : S := 4;
  Else
    S := 16;
  End;
  Case Diff Of
    0 : S := S * 4 Div 5;
    2 : S := S * 6 Div 5;
  End;
  If S < 2 Then S := 2;
  KindSpd := S;
End;

{ position (monde) de l'objet I d'apres son vaisseau, son avance et son ecart }
Procedure PlaceObj(I : LongInt);
Var E, P, F, P0, P1, X, Y, Nx, Ny : LongInt;
Begin
  E := EEd[I];
  P := EPos[I];
  If P < 0 Then P := 0;
  If P > (ENP[E] - 1) * 256 Then P := (ENP[E] - 1) * 256;
  P0 := EP0[E] + P Div 256; F := P Mod 256;
  P1 := P0;
  If P0 < EP0[E] + ENP[E] - 1 Then P1 := P0 + 1;
  X := PtX[P0] * 16 + (PtX[P1] - PtX[P0]) * F Div 16;
  Y := PtY[P0] * 16 + (PtY[P1] - PtY[P0]) * F Div 16;
  Nx := PtNX[P0]; Ny := PtNY[P0];
  EVx[I] := X + Nx * ELat[I] Div 256 - EX[I];
  EVy[I] := Y + Ny * ELat[I] Div 256 - EY[I];
  EX[I] := X + Nx * ELat[I] Div 256;
  EY[I] := Y + Ny * ELat[I] Div 256;
End;

Function LatMax(I : LongInt) : LongInt;
Var M : LongInt;
Begin
  M := (EdR[EEd[I]] - KindRad(EK[I]) - 3) * 16;
  If M < 0 Then M := 0;
  LatMax := M;
End;

Function FreeObj : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  For K := 0 To MaxE - 1 Do
    If (EOn[K] = 0) And (ETimer[K] = 0) Then
    Begin
      R := K;
      Break;
    End;
  FreeObj := R;
End;

{ un vaisseau au hasard (selon sa longueur), loin du globule si Far }
Procedure RandomSpot(Var E, P : LongInt; Far : Boolean);
Var T, K, N, X, Y, Tries : LongInt;
Begin
  Tries := 0;
  Repeat
    T := Rnd(NPt);
    E := PtE[T]; P := (T - EP0[E]) * 256;
    X := PtX[T]; Y := PtY[T];
    Inc(Tries);
  Until (Not Far) Or (Tries > 40) Or (AbsI(X - PX Div 16) + AbsI(Y - PY Div 16) > 420);
  K := 0; N := 0;
End;

Function Spawn(Kd, E, P : LongInt) : LongInt;
Var I : LongInt;
Begin
  Spawn := -1;
  I := FreeObj;
  If I < 0 Then Exit;
  EOn[I] := 1; EK[I] := Kd; EEd[I] := E; EPos[I] := P; EDir[I] := 1;
  If (Kd = K_VIRUS) Or (Kd = K_BAD) Or (Kd = K_GOOD) Then
    If Rnd(4) = 0 Then EDir[I] := -1;
  ESpd[I] := KindSpd(Kd) + Rnd(4);
  ELat[I] := 0;
  ELat[I] := Rnd(2 * LatMax(I) + 1) - LatMax(I);
  ELatV[I] := Rnd(9) - 4;
  EAnim[I] := Rnd(256); ETimer[I] := 0;
  EX[I] := 0; EY[I] := 0;
  PlaceObj(I);
  EVx[I] := 0; EVy[I] := 0;
  Spawn := I;
End;

Procedure SpawnRandom(Kd : LongInt; Far : Boolean);
Var E, P : LongInt;
Begin
  RandomSpot(E, P, Far);
  Dummy := Spawn(Kd, E, P);
End;

{ fin d'un vaisseau : on prend un des vaisseaux qui partent du noeud }
Procedure NextEdge(I : LongInt);
Var Nd, K, N, Pick, Back_, Sw : LongInt; Cand, CDir : Array[0..15] Of LongInt;
Begin
  If EDir[I] > 0 Then Nd := EdB[EEd[I]] Else Nd := EdA[EEd[I]];
  N := 0;
  Sw := Ord((EK[I] = K_VIRUS) Or (EK[I] = K_BAD) Or (EK[I] = K_GOOD));
  For K := 0 To NEdge - 1 Do
  Begin
    If (EdA[K] = Nd) And (N < 16) And (K <> EEd[I]) Then
    Begin
      Cand[N] := K; CDir[N] := 1; Inc(N);
    End;
    If (Sw <> 0) And (EdB[K] = Nd) And (N < 16) And (K <> EEd[I]) And (Rnd(3) = 0) Then
    Begin
      Cand[N] := K; CDir[N] := -1; Inc(N);
    End;
  End;
  If N = 0 Then
  Begin
    { cul-de-sac : demi-tour }
    EDir[I] := -EDir[I];
    Exit;
  End;
  Pick := Rnd(N);
  Back_ := 0;
  EEd[I] := Cand[Pick]; EDir[I] := CDir[Pick];
  If EDir[I] > 0 Then EPos[I] := 0 Else EPos[I] := (ENP[EEd[I]] - 1) * 256;
  If AbsI(ELat[I]) > LatMax(I) Then ELat[I] := ELat[I] * LatMax(I) Div MaxI(1, AbsI(ELat[I]));
  Back_ := Back_;
End;

Procedure MoveObj(I : LongInt);
Var M, P0, Dt, Dn : LongInt;
Begin
  EPos[I] := EPos[I] + EDir[I] * ESpd[I] * 2;
  If (EPos[I] > (ENP[EEd[I]] - 1) * 256) Or (EPos[I] < 0) Then NextEdge(I);
  { derive en travers du vaisseau }
  If Rnd(16) = 0 Then ELatV[I] := Rnd(9) - 4;
  ELat[I] := ELat[I] + ELatV[I];
  M := LatMax(I);
  If ELat[I] > M Then
  Begin
    ELat[I] := M; ELatV[I] := -AbsI(ELatV[I]);
  End;
  If ELat[I] < -M Then
  Begin
    ELat[I] := -M; ELatV[I] := AbsI(ELatV[I]);
  End;
  { virus et bacteries changent parfois de sens }
  If ((EK[I] = K_VIRUS) Or (EK[I] = K_BAD)) And (Rnd(600) = 0) Then EDir[I] := -EDir[I];
  Inc(EAnim[I]);
  PlaceObj(I);
  { chimiotactisme : virus et bacteries mechantes tout pres du globule
    blanc sont attires vers lui (le long du vaisseau et en travers) }
  If ((EK[I] = K_VIRUS) Or (EK[I] = K_BAD)) And (State = S_PLAY) And (AbsI(EX[I] - PX) < 72 * 16) And
     (AbsI(EY[I] - PY) < 72 * 16) Then
  Begin
    P0 := EP0[EEd[I]] + MinI(ENP[EEd[I]] - 1, MaxI(0, EPos[I] Div 256));
    Dt := ((PX - EX[I]) Div 16 * PtNY[P0] - (PY - EY[I]) Div 16 * PtNX[P0]) Div 256;
    Dn := ((PX - EX[I]) Div 16 * PtNX[P0] + (PY - EY[I]) Div 16 * PtNY[P0]) Div 256;
    If Dt > 2 Then Dt := 2;
    If Dt < -2 Then Dt := -2;
    If Dn > 2 Then Dn := 2;
    If Dn < -2 Then Dn := -2;
    EPos[I] := MinI((ENP[EEd[I]] - 1) * 256, MaxI(0, EPos[I] + Dt * 32));
    M := LatMax(I);
    ELat[I] := MinI(M, MaxI(-M, ELat[I] + Dn * 16));
    PlaceObj(I);
  End;
  { globules rouges et bonnes bacteries : ecart devant le globule blanc }
  If ((EK[I] = K_RED) Or (EK[I] = K_GOOD)) And (AbsI(EX[I] - PX) < 52 * 16) And (AbsI(EY[I] - PY) < 52 * 16) Then
  Begin
    P0 := EP0[EEd[I]] + MinI(ENP[EEd[I]] - 1, MaxI(0, EPos[I] Div 256));
    If (EX[I] - PX) Div 16 * PtNX[P0] + (EY[I] - PY) Div 16 * PtNY[P0] >= 0 Then ELatV[I] := 7 Else ELatV[I] := -7;
  End;
End;

Procedure CountAll;
Var K : LongInt;
Begin
  NVir := 0; NBad := 0; NInf := 0;
  For K := 0 To MaxE - 1 Do
    If EOn[K] <> 0 Then
      Case EK[K] Of
        K_VIRUS : Inc(NVir);
        K_BAD : Inc(NBad);
      End;
  For K := 0 To NTC - 1 Do
    If TcSt[K] = 1 Then Inc(NInf);
  Contam := (2 * NVir + 3 * NBad + 4 * NInf) * 100 Div CapBurden;
  If (Contam = 0) And (NVir + NBad + NInf > 0) Then Contam := 1;
  If Contam > 100 Then Contam := 100;
End;

{ ==================================================================== }
{ Partie                                                                }
{ ==================================================================== }

Procedure SetMsg(S : String);
Begin
  Msg := S; MsgT := 120;
End;

Procedure AddScore(N : LongInt);
Begin
  Score := Score + N;
  If Score < 0 Then Score := 0;
  PanelDirty := 1;
End;

Procedure PlacePlayer;
Begin
  PX := NodeX[0] * 256; PY := NodeY[0] * 256;
  PDir := 0; PWant := 0; PVx := 16; PVy := 0; PInv := 90; PBoost := 0; PDead := 0;
  CamOk := 0;
End;

Function Incubation : LongInt;
Begin
  Case Diff Of
    0 : Incubation := 900;
    1 : Incubation := 650;
  Else
    Incubation := 480;
  End;
End;

Procedure Report(Res : LongInt);
Var Sec : LongInt;
Begin
  If (Reported <> 0) Or (GmId < 0) Or (AutoAll <> 0) Then Exit;
  Reported := 1;
  Sec := GameMs Div 1000;
  Dummy := DllCall(FnGmEnd, GmId, Score, Res, Sec);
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

{ victoire : bonus, trophee }
Procedure Victory;
Var Sec, Bonus, F : LongInt; R : String;
Begin
  State := S_WIN; StT := 0;
  Sec := GameMs Div 1000;
  Case Diff Of
    0 : F := 2;
    1 : F := 3;
  Else
    F := 4;
  End;
  Bonus := (5000 + MaxI(0, 900 - Sec) * 5 + Lives * 1500) * F Div 2;
  AddScore(Bonus);
  If (LivesLost = 0) And (Sec <= 480) Then Medal := 1
  Else If (LivesLost <= 1) Or (Sec <= 720) Then Medal := 2
  Else Medal := 3;
  If (Diff = 0) And (Medal < 3) Then Inc(Medal);
  Banner := 'CORPS GU' + #144 + 'RI !';
  Banner2 := 'Troph' + #130 + 'e ' + MedalName(Medal) + '  -  bonus ' + NStr(Bonus);
  SetMsg('Victoire : contamination ' + #133 + ' 0 % en ' + TimeStr(GameMs) + '. Troph' + #130 + 'e ' +
         MedalName(Medal) + ' ; F2 : nouvelle partie.');
  If Score > Best Then Best := Score;
  If (GmId >= 0) And (AutoAll = 0) And (Reported = 0) Then
  Begin
    R := 'Victoire en ' + IStr(Sec Div 60) + ' min ' + IStr(Sec Mod 60) + ' s, ';
    If LivesLost = 0 Then R := R + 'aucune vie perdue' Else R := R + IStr(LivesLost) + ' vie(s) perdue(s)';
    R := R + ' (' + DiffName + ')';
    Dummy := DllCall(FnGmAward, GmId, Medal, Z(R), Score);
  End;
  Report(1);
  PlaySnd(SN_WIN);
  PadRumble(30000, 30000, 20);
End;

Procedure Defeat(Why : String);
Begin
  State := S_OVER; StT := 0;
  Banner := 'PARTIE PERDUE';
  Banner2 := Why;
  SetMsg(Why + ' Pointage : ' + NStr(Score) + ' ; F2 : nouvelle partie.');
  If Score > Best Then Best := Score;
  Report(0);
  PlaySnd(SN_OVER);
End;

Procedure NewGame;
Var K, NV, NB, NL : LongInt;
Begin
  { partie en cours abandonnee }
  If (State = S_PLAY) Or (State = S_READY) Or (State = S_DYING) Then
    If (GameMs > 5000) Or (Score > 0) Then Report(2);
  For K := 0 To MaxE - 1 Do
  Begin
    EOn[K] := 0; ETimer[K] := 0;
  End;
  For K := 0 To NTC - 1 Do
  Begin
    TcSt[K] := 0; TcT[K] := 0;
  End;
  Score := 0; Lives := 3; LivesLost := 0; GameMs := 0; Tick := 0; Medal := 0; Reported := 0;
  Paused := 0; DivT := 0; AiT := 0; AiDir := 0; EatV := 0; EatB := 0; EatC := 0; NInfect := 0; NBurst := 0; PathLen := 0; Stuck := 0;
  PlacePlayer;
  Case Diff Of
    0 : Begin NV := 12; NB := 4; NL := 3; End;
    1 : Begin NV := 20; NB := 6; NL := 5; End;
  Else
    NV := 26; NB := 8; NL := 7;
  End;
  For K := 1 To NV Do SpawnRandom(K_VIRUS, True);
  For K := 1 To NB Do SpawnRandom(K_BAD, True);
  For K := 1 To NL Do SpawnRandom(K_LEAD, True);
  For K := 1 To 8 Do SpawnRandom(K_GOOD, False);
  For K := 1 To 30 Do SpawnRandom(K_RED, False);
  For K := 1 To 10 Do SpawnRandom(K_SALT, False);
  For K := 1 To 10 Do SpawnRandom(K_MIN, False);
  For K := 1 To 10 Do SpawnRandom(K_SUGAR, False);
  { quelques cellules deja infectees en Difficile }
  If Diff = 2 Then
    For K := 1 To 3 Do
    Begin
      NV := Rnd(NTC);
      TcSt[NV] := 1; TcT[NV] := Incubation;
    End;
  CountAll;
  StartBurden := Contam;
  State := S_READY; StT := 0;
  Banner := 'PR' + #210 + 'T ?';
  Banner := 'EN ROUTE !';
  Banner2 := 'Mangez les virus et les m' + #130 + 'chantes bact' + #130 + 'ries';
  GmId := -1;
  If (FnGmStart <> 0) And (AutoAll = 0) And (TestMode = 0) Then GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
  If GmMod <> 0 Then Best := MaxI(Best, GmBest);
  If AutoAll <> 0 Then SetMsg('D' + #130 + 'monstration : une touche pour jouer.')
  Else SetMsg('Contamination : ' + IStr(Contam) + ' %. Fl' + #138 + 'ches : diriger le globule blanc ; F1 : r' + #138 +
              'gles ; F3 : l' + #130 + 'gende.');
  PlaySnd(SN_START);
  PanelDirty := 1; CamOk := 0;
End;

Procedure KillPlayer;
Begin
  If (State <> S_PLAY) Or (PInv > 0) Then Exit;
  State := S_DYING; StT := 0;
  PDead := 1;
  Dec(Lives); Inc(LivesLost);
  SetMsg('Le globule blanc a mang' + #130 + ' du plomb : il en meurt.');
  PlaySnd(SN_DIE);
  PadRumble(50000, 50000, 25);
  PanelDirty := 1;
End;

{ le globule mange l'objet I }
Procedure EatObj(I : LongInt);
Var K : LongInt;
Begin
  K := EK[I];
  If K = K_LEAD Then
  Begin
    If PInv > 0 Then Exit;
    EOn[I] := 0; ETimer[I] := 300;           { le plomb revient ailleurs }
    KillPlayer;
    Exit;
  End;
  EOn[I] := 0;
  Case K Of
    K_VIRUS :
      Begin
        AddScore(100); PlaySnd(SN_VIRUS); Inc(EatV);
      End;
    K_BAD :
      Begin
        AddScore(200); PlaySnd(SN_BACT); Inc(EatB);
        SetMsg('Bact' + #130 + 'rie m' + #130 + 'chante d' + #130 + 'truite : 200 points.');
      End;
    K_GOOD :
      Begin
        AddScore(-150); PlaySnd(SN_BAD); ETimer[I] := 400;
        SetMsg('Oups ! Une bonne bact' + #130 + 'rie (flore utile) : -150 points.');
        PadRumble(12000, 12000, 6);
      End;
    K_RED :
      Begin
        AddScore(-50); PlaySnd(SN_BAD); ETimer[I] := 200;
        SetMsg('Un globule rouge ne se mange pas : -50 points.');
        PadRumble(8000, 8000, 5);
      End;
    K_SALT :
      Begin
        AddScore(10); PlaySnd(SN_NUT); ETimer[I] := 250;
        SetMsg('Sel : peu d''effet sur le globule blanc (10 points).');
      End;
    K_MIN :
      Begin
        AddScore(10); PlaySnd(SN_NUT); ETimer[I] := 250;
        SetMsg('Min' + #130 + 'raux : peu d''effet sur le globule blanc (10 points).');
      End;
    K_SUGAR :
      Begin
        AddScore(10); PlaySnd(SN_NUT); ETimer[I] := 250;
        PBoost := 100;
        SetMsg('Sucre : un peu d''' + #130 + 'nergie, le globule va plus vite (10 points).');
      End;
  End;
  { ce qui doit rester dans le sang revient plus tard (ETimer) }
  EK[I] := K;
End;

{ dessin de la direction D : 1 droite, 2 haut, 3 gauche, 4 bas }
Procedure DirVec(D : LongInt; Var Dx, Dy : LongInt);
Begin
  Dx := 0; Dy := 0;
  Case D Of
    1 : Dx := 1;
    2 : Dy := -1;
    3 : Dx := -1;
    4 : Dy := 1;
  End;
End;

{ pente de la profondeur (vers l'interieur du vaisseau), x 256 }
Procedure Gradient(X16, Y16 : LongInt; Var Gx, Gy : LongInt);
Var X, Y, L : LongInt;
Begin
  X := X16 Div 16; Y := Y16 Div 16;
  Gx := D16(X + 3, Y) - D16(X - 3, Y);
  Gy := D16(X, Y + 3) - D16(X, Y - 3);
  L := ISqrt(Gx * Gx + Gy * Gy);
  If L < 1 Then
  Begin
    Gx := 0; Gy := 0;
    Exit;
  End;
  Gx := Gx * 256 Div L; Gy := Gy * 256 Div L;
End;

{ essai de deplacement dans la direction D (1 a 4) avec glissement le long
  de la paroi courbe ; vrai si le globule avance d'au moins un quart du
  pas dans cette direction }
Function TryMove(D, Sp : LongInt) : Boolean;
Var Dx, Dy, Nx, Ny, Gx, Gy, Tx, Ty, Dot : LongInt;
Begin
  TryMove := False;
  DirVec(D, Dx, Dy);
  Nx := PX + Dx * Sp; Ny := PY + Dy * Sp;
  If Not CanBe(Nx, Ny) Then
  Begin
    { glissement : composante tangente a la paroi }
    Gradient(PX, PY, Gx, Gy);
    Tx := -Gy; Ty := Gx;
    Dot := Tx * Dx + Ty * Dy;
    If Dot < 0 Then
    Begin
      Tx := -Tx; Ty := -Ty; Dot := -Dot;
    End;
    If Dot < 50 Then Exit;
    Nx := PX + Tx * Sp Div 256; Ny := PY + Ty * Sp Div 256;
    If Not CanBe(Nx, Ny) Then
    Begin
      { paroi concave : un peu vers l'interieur du vaisseau }
      Nx := PX + Tx * Sp Div 320 + Gx * Sp Div 640; Ny := PY + Ty * Sp Div 320 + Gy * Sp Div 640;
      If Not CanBe(Nx, Ny) Then Exit;
    End;
  End;
  If ((Nx - PX) * Dx + (Ny - PY) * Dy) * 4 < Sp Then Exit;
  PX := Nx; PY := Ny;
  TryMove := True;
End;

{ deplacement du globule : direction gardee (comme dans les jeux de
  labyrinthe), virage des que la direction voulue est possible }
Procedure StepPlayer;
Var Sp, Gx, Gy, K, Ox, Oy : LongInt;
Begin
  Ox := PX; Oy := PY;
  Sp := 72;
  If PBoost > 0 Then
  Begin
    Sp := 96;
    Dec(PBoost);
  End;
  If (PWant <> 0) And (PWant <> PDir) And TryMove(PWant, Sp) Then PDir := PWant
  Else If PDir <> 0 Then
  Begin
    If Not TryMove(PDir, Sp) Then
      If (PWant <> 0) And (PWant <> PDir) Then
      Begin
        { bloque : on essaie a demi-vitesse la direction voulue }
        If TryMove(PWant, Sp Div 2) Then PDir := PWant;
      End;
  End;
  { toujours dans le vaisseau : repousse vers l'interieur }
  K := 0;
  While (K < 6) And Not CanBe(PX, PY) Do
  Begin
    Gradient(PX, PY, Gx, Gy);
    If (Gx = 0) And (Gy = 0) Then Break;
    PX := PX + Gx * 16 Div 256; PY := PY + Gy * 16 Div 256;
    Inc(K);
  End;
  { orientation de la bouche (vitesse lissee) }
  PathLen := PathLen + (AbsI(PX - Ox) + AbsI(PY - Oy)) Div 16;
  If (PX = Ox) And (PY = Oy) And (PDir <> 0) Then Inc(Stuck);
  If (PX <> Ox) Or (PY <> Oy) Then
  Begin
    PVx := (PVx * 3 + (PX - Ox)) Div 4; PVy := (PVy * 3 + (PY - Oy)) Div 4;
    If (PVx = 0) And (PVy = 0) Then PVx := PX - Ox;
    Inc(PMouth);
  End;
  If PInv > 0 Then Dec(PInv);
End;


Procedure EatAll;
Var K, Dx, Dy, R, Px_, Py_ : LongInt;
Begin
  Px_ := PX Div 16; Py_ := PY Div 16;
  For K := 0 To MaxE - 1 Do
    If EOn[K] <> 0 Then
    Begin
      Dx := EX[K] Div 16 - Px_; Dy := EY[K] Div 16 - Py_;
      { les globules rouges et les bonnes bacteries s'ecartent : il faut
        foncer dessus pour les manger }
      If (EK[K] = K_RED) Or (EK[K] = K_GOOD) Then R := PR + 2
      Else R := PR + KindRad(EK[K]) + 1;
      If Dx * Dx + Dy * Dy < R * R Then EatObj(K);
      If State <> S_PLAY Then Exit;
    End;
  For K := 0 To NTC - 1 Do
    If TcSt[K] = 1 Then
    Begin
      Dx := TcX[K] - Px_; Dy := TcY[K] - Py_;
      If Dx * Dx + Dy * Dy < (PR + 8) * (PR + 8) Then
      Begin
        TcSt[K] := 2; TcT[K] := 900;
        AddScore(250); Inc(EatC);
        PlaySnd(SN_CELL);
        SetMsg('Cellule infect' + #130 + 'e d' + #130 + 'truite avant d''' + #130 + 'clater : 250 points.');
      End;
    End;
End;

{ chance (1 sur N par pas) qu'un virus colle a une cellule voisine l'infecte }
Function InfRate : LongInt;
Begin
  Case Diff Of
    0 : InfRate := 1300;
    1 : InfRate := 850;
  Else
    InfRate := 550;
  End;
End;

{ virus pres des cellules de la paroi : infection ; incubation, eclatement }
Procedure StepCells;
Var K, J, Dx, Dy, N, E, P, Best_, Bd, D : LongInt;
Begin
  For K := 0 To NTC - 1 Do
    Case TcSt[K] Of
      1 :
        Begin
          Dec(TcT[K]);
          If TcT[K] <= 0 Then
          Begin
            { la cellule eclate : trois nouveaux virus dans le vaisseau voisin }
            TcSt[K] := 2; TcT[K] := 900; Inc(NBurst);
            E := TcE[K];
            Best_ := 0; Bd := $7FFFFFFF;
            For J := 0 To ENP[E] - 1 Do
            Begin
              D := AbsI(PtX[EP0[E] + J] - TcX[K]) + AbsI(PtY[EP0[E] + J] - TcY[K]);
              If D < Bd Then
              Begin
                Bd := D; Best_ := J;
              End;
            End;
            For N := 1 To 3 Do
            Begin
              P := Spawn(K_VIRUS, E, Best_ * 256);
              If P >= 0 Then
              Begin
                ELat[P] := 0;
                PlaceObj(P);
              End;
            End;
            If AbsI(TcX[K] - PX Div 16) + AbsI(TcY[K] - PY Div 16) < 500 Then PlaySnd(SN_BURST);
            SetMsg('Une cellule infect' + #130 + 'e a ' + #130 + 'clat' + #130 + ' : trois virus de plus !');
          End;
        End;
      2 :
        Begin
          Dec(TcT[K]);
          If TcT[K] <= 0 Then TcSt[K] := 0;      { la cellule se regenere }
        End;
    End;
  For J := 0 To MaxE - 1 Do
    If (EOn[J] <> 0) And (EK[J] = K_VIRUS) Then
      For K := 0 To NTC - 1 Do
        If TcSt[K] = 0 Then
        Begin
          Dx := EX[J] Div 16 - TcX[K]; Dy := EY[J] Div 16 - TcY[K];
          If (Dx * Dx + Dy * Dy < 22 * 22) And (Rnd(InfRate) = 0) Then
          Begin
            TcSt[K] := 1; TcT[K] := Incubation + Rnd(120); Inc(NInfect);
            EOn[J] := 0;
            If AbsI(TcX[K] - PX Div 16) + AbsI(TcY[K] - PY Div 16) < 400 Then PlaySnd(SN_INFECT);
            Break;
          End;
        End;
End;

{ bacteries mechantes : division de temps en temps }
Procedure StepBacteria;
Var K, P, Per, Pct, Cap : LongInt;
Begin
  Case Diff Of
    0 : Begin Per := 1300; Pct := 15; Cap := 14; End;
    1 : Begin Per := 1000; Pct := 20; Cap := 18; End;
  Else
    Per := 800; Pct := 25; Cap := 22;
  End;
  Inc(DivT);
  If DivT < Per Then Exit;
  DivT := 0;
  For K := 0 To MaxE - 1 Do
    If (EOn[K] <> 0) And (EK[K] = K_BAD) And (NBad < Cap) And (Rnd(100) < Pct) Then
    Begin
      P := Spawn(K_BAD, EEd[K], EPos[K]);
      If P >= 0 Then
      Begin
        EDir[P] := -EDir[K];
        Inc(NBad);
      End;
    End;
End;

Procedure StepObjects;
Var K : LongInt;
Begin
  For K := 0 To MaxE - 1 Do
    If EOn[K] <> 0 Then MoveObj(K)
    Else If ETimer[K] > 0 Then
    Begin
      Dec(ETimer[K]);
      If ETimer[K] = 0 Then
      Begin
        { retour dans le sang (loin du globule) }
        ETimer[K] := 0;
        SpawnRandom(EK[K], True);
      End;
    End;
End;

{ ==================================================================== }
{ Demonstration : recherche en largeur vers la cible la plus proche      }
{ ==================================================================== }

Procedure AiThink;
Var K, J, C, Start, Head, Tail, Gx, Gy, N, Nb, Found, Dd, Lim, X, Y, Dx, Dy : LongInt;
    Marked : Array[0..399] Of LongInt; NM : LongInt;
Begin
  AiDir := 0;
  NM := 0;
  { cibles : virus, bacteries, cellules infectees ; le plomb est evite }
  For K := 0 To MaxE - 1 Do
    If (EOn[K] <> 0) And ((EK[K] = K_VIRUS) Or (EK[K] = K_BAD) Or (EK[K] = K_LEAD)) Then
    Begin
      Gx := EX[K] Div 16 Div GS; Gy := EY[K] Div 16 Div GS;
      For Dy := -3 To 3 Do
        For Dx := -3 To 3 Do
          If (Gx + Dx >= 0) And (Gx + Dx < GW) And (Gy + Dy >= 0) And (Gy + Dy < GH) And (NM < 400) Then
          Begin
            C := (Gy + Dy) * GW + Gx + Dx;
            If EK[K] = K_LEAD Then
            Begin
              BfsTgt[C] := 2;
            End
            Else If (AbsI(Dx) <= 1) And (AbsI(Dy) <= 1) And (BfsTgt[C] = 0) Then BfsTgt[C] := 1;
            Marked[NM] := C; Inc(NM);
          End;
    End;
  For K := 0 To NTC - 1 Do
    If (TcSt[K] = 1) And (NM < 400) Then
    Begin
      C := (TcY[K] Div GS) * GW + TcX[K] Div GS;
      If BfsTgt[C] = 0 Then BfsTgt[C] := 1;
      Marked[NM] := C; Inc(NM);
    End;
  Gx := PX Div 16 Div GS; Gy := PY Div 16 Div GS;
  Start := Gy * GW + Gx;
  Head := 0; Tail := 0; Found := -1;
  BfsQ[Tail] := Start; Inc(Tail); BfsFrom[Start] := 9;
  Lim := 25000;
  While (Head < Tail) And (Head < Lim) Do
  Begin
    C := BfsQ[Head]; Inc(Head);
    If (BfsTgt[C] = 1) And (C <> Start) Then
    Begin
      Found := C;
      Break;
    End;
    For Nb := 1 To 4 Do
    Begin
      Case Nb Of
        1 : N := C + 1;
        2 : N := C - GW;
        3 : N := C - 1;
      Else
        N := C + GW;
      End;
      If (N >= 0) And (N < NGrid) And (BfsFrom[N] = 0) And (PassG[N] <> 0) And (BfsTgt[N] <> 2) Then
      Begin
        BfsFrom[N] := Nb;
        BfsQ[Tail] := N; Inc(Tail);
      End;
    End;
  End;
  { remonte jusqu'au premier pas }
  If Found >= 0 Then
  Begin
    C := Found; Dd := 0; J := 0;
    While (C <> Start) And (J < 30000) Do
    Begin
      Dd := BfsFrom[C];
      Case Dd Of
        1 : C := C - 1;
        2 : C := C + GW;
        3 : C := C + 1;
      Else
        C := C - GW;
      End;
      Inc(J);
    End;
    AiDir := Dd;
  End
  Else AiDir := -1;
  For K := 0 To Tail - 1 Do BfsFrom[BfsQ[K]] := 0;
  BfsFrom[Start] := 0;
  For K := 0 To NM - 1 Do BfsTgt[Marked[K]] := 0;
  X := 0; Y := 0;
End;

{ aucun chemin sans plomb : s'eloigner du plomb le plus proche }
Procedure AiFlee;
Var K, Bd, B, D, Dx, Dy, Best_, Bv, V, Sx, Sy : LongInt;
Begin
  Bd := $7FFFFFFF; B := -1;
  For K := 0 To MaxE - 1 Do
    If (EOn[K] <> 0) And (EK[K] = K_LEAD) Then
    Begin
      D := AbsI(EX[K] - PX) + AbsI(EY[K] - PY);
      If D < Bd Then
      Begin
        Bd := D; B := K;
      End;
    End;
  If (B < 0) Or (Bd > 120 * 16) Then Exit;
  Best_ := 0; Bv := -$7FFFFFFF;
  For K := 1 To 4 Do
  Begin
    DirVec(K, Dx, Dy);
    Sx := PX + Dx * 160; Sy := PY + Dy * 160;
    If CanBe(Sx, Sy) Then
    Begin
      V := AbsI(Sx - EX[B]) + AbsI(Sy - EY[B]);
      If V > Bv Then
      Begin
        Bv := V; Best_ := K;
      End;
    End;
  End;
  PWant := Best_;
  If Best_ = 0 Then PDir := 0;
End;

Procedure DemoPilot;
Begin
  Inc(AiT);
  If (AiT Mod 3) = 1 Then
  Begin
    AiThink;
    If AiDir > 0 Then PWant := AiDir
    Else If AiDir < 0 Then AiFlee;
  End;
End;

{ nom de la region (point du reseau le plus proche) }
Procedure FindRegion;
Var K, D, Bd, B, X, Y : LongInt;
Begin
  X := PX Div 16; Y := PY Div 16;
  Bd := $7FFFFFFF; B := 0;
  For K := 0 To NNode - 1 Do
  Begin
    D := AbsI(NodeX[K] * 16 - X) + AbsI(NodeY[K] * 16 - Y);
    If D < Bd Then
    Begin
      Bd := D; B := K;
    End;
  End;
  If NodeName[B] <> Region Then
  Begin
    Region := NodeName[B];
    PanelDirty := 1;
  End;
End;

Procedure GameStep;
Begin
  Inc(StT);
  Inc(Frm);
  If MsgT > 0 Then Dec(MsgT);
  Case State Of
    S_READY :
      Begin
        StepObjects;
        If StT >= 60 Then
        Begin
          State := S_PLAY; StT := 0;
          Banner := ''; Banner2 := '';
        End;
      End;
    S_PLAY :
      Begin
        GameMs := GameMs + 30;
        If AutoAll <> 0 Then DemoPilot;
        StepPlayer;
        StepObjects;
        EatAll;
        If State = S_PLAY Then
        Begin
          StepCells;
          CountAll;
          StepBacteria;
          CountAll;
          If (Frm Mod 15) = 0 Then FindRegion;
          If (NVir + NBad + NInf) = 0 Then Victory
          Else If Contam >= 100 Then Defeat('Le corps est submerg' + #130 + ' par l''infection.');
        End;
      End;
    S_DYING :
      Begin
        StepObjects;
        If StT >= 50 Then
        Begin
          If Lives <= 0 Then Defeat('Plus de globule blanc : l''infection gagne.')
          Else
          Begin
            PlacePlayer;
            State := S_READY; StT := 20;
            Banner := 'NOUVEAU GLOBULE BLANC'; Banner2 := 'Attention au plomb !';
          End;
        End;
      End;
    S_WIN, S_OVER :
      Begin
        StepObjects;
        If (AutoAll <> 0) And (StT > 150) Then NewGame;
      End;
  End;
  { battement du coeur (environ 70 par minute) }
  Inc(Beat);
  If Beat >= 28 Then Beat := 0;
  PanelDirty := 1;
End;

{ ==================================================================== }
{ Dessin de la vue                                                      }
{ ==================================================================== }

{ fond de la vue : lignes Y1..Y2, colonnes X1..X2 (coordonnees de la vue) }
Procedure RenderBack(X1, Y1, X2, Y2 : LongInt);
Var Vx, Vy, Wx, Wy, Gx, Gy, Fy, R0, Base, Val, Stp, A, B, C, D, Lf, Rt, Idx, T, Row : LongInt;
Begin
  For Vy := Y1 To Y2 Do
  Begin
    Wy := CamY + Vy;
    Base := (VH - 1 - Vy) * VW;
    If (Wy < 0) Or (Wy >= WH - GS) Then
    Begin
      For Vx := X1 To X2 Do
      Begin
        Wx := CamX + Vx;
        Back[Base + Vx] := Lut[1 * 4 + TexT[((Wy And 63) Shl 6) + (Wx And 63)]];
      End;
    End
    Else
    Begin
      Gy := Wy Div GS; Fy := Wy Mod GS;
      R0 := Gy * GW;
      Row := (Wy And 63) Shl 6;
      Val := 0; Stp := 0;
      Vx := X1;
      While Vx <= X2 Do
      Begin
        Wx := CamX + Vx;
        If (Wx < 0) Or (Wx >= WW - GS) Then
        Begin
          Back[Base + Vx] := Lut[1 * 4 + TexT[Row + (Wx And 63)]];
          Inc(Vx);
        End
        Else
        Begin
          Gx := Wx Div GS;
          A := Grid[R0 + Gx]; B := Grid[R0 + Gx + 1]; C := Grid[R0 + GW + Gx]; D := Grid[R0 + GW + Gx + 1];
          Lf := A * (GS - Fy) + C * Fy;
          Rt := B * (GS - Fy) + D * Fy;
          { valeur x 64 (8 x 8) ; + 128 deja compris }
          Val := Lf * GS + (Rt - Lf) * (Wx Mod GS);
          Stp := Rt - Lf;
          Repeat
            Idx := Val Shr 6;
            If Idx < 128 - WALLW Then T := TexT[Row + (Wx And 63)] Else T := TexL[Row + (Wx And 63)];
            Back[Base + Vx] := Lut[Idx * 4 + T];
            Val := Val + Stp;
            Inc(Vx); Inc(Wx);
          Until (Vx > X2) Or ((Wx Mod GS) = 0);
        End;
      End;
    End;
  End;
End;

{ camera centree sur le globule : on deplace l'image et on ne dessine que
  les bandes qui apparaissent }
Procedure UpdateCamera;
Var Nx, Ny, Dx, Dy, Y, Src, Dst, W, Sx, Dx0 : LongInt;
Begin
  Nx := PX Div 16 - VW Div 2; Ny := PY Div 16 - VH Div 2;
  If (CamOk = 0) Or (AbsI(Nx - CamX) >= VW) Or (AbsI(Ny - CamY) >= VH) Then
  Begin
    CamX := Nx; CamY := Ny; CamOk := 1;
    RenderBack(0, 0, VW - 1, VH - 1);
    Exit;
  End;
  Dx := Nx - CamX; Dy := Ny - CamY;
  If (Dx = 0) And (Dy = 0) Then Exit;
  W := VW - AbsI(Dx);
  If Dx > 0 Then
  Begin
    Sx := Dx; Dx0 := 0;
  End
  Else
  Begin
    Sx := 0; Dx0 := -Dx;
  End;
  { nouvelle ligne Y = ancienne ligne Y + Dy }
  If Dy >= 0 Then
  Begin
    For Y := 0 To VH - 1 - Dy Do
    Begin
      Src := (VH - 1 - (Y + Dy)) * VW + Sx; Dst := (VH - 1 - Y) * VW + Dx0;
      Move(Back[Src], RowTmp, W);
      Move(RowTmp, Back[Dst], W);
    End;
  End
  Else
  Begin
    For Y := VH - 1 DownTo -Dy Do
    Begin
      Src := (VH - 1 - (Y + Dy)) * VW + Sx; Dst := (VH - 1 - Y) * VW + Dx0;
      Move(Back[Src], RowTmp, W);
      Move(RowTmp, Back[Dst], W);
    End;
  End;
  CamX := Nx; CamY := Ny;
  If Dy > 0 Then RenderBack(0, VH - Dy, VW - 1, VH - 1)
  Else If Dy < 0 Then RenderBack(0, 0, VW - 1, -Dy - 1);
  If Dx > 0 Then RenderBack(VW - Dx, MaxI(0, -Dy), VW - 1, MinI(VH - 1, VH - 1 - Dy))
  Else If Dx < 0 Then RenderBack(0, MaxI(0, -Dy), -Dx - 1, MinI(VH - 1, VH - 1 - Dy));
End;

{ ----- objets ----- }

Procedure DrawVirus(X, Y, A : LongInt);
Var K, Ang, Sx, Sy : LongInt;
Begin
  For K := 0 To 7 Do
  Begin
    Ang := A * 2 + K * 32;
    Sx := X + CosW(Ang) * 12 Div 256; Sy := Y + SinW(Ang) * 12 Div 256;
    Line(X + CosW(Ang) * 7 Div 256, Y + SinW(Ang) * 7 Div 256, Sx, Sy, C_VIR3);
    Rect(Sx - 1, Sy - 1, Sx + 1, Sy + 1, C_SPIKE);
  End;
  Disc(X, Y, 7, C_VIR3);
  Disc(X, Y, 6, C_VIR);
  Disc(X - 2, Y - 2, 2, C_VIR2);
  Pix(X + 2, Y + 1, C_VIR3); Pix(X - 1, Y + 3, C_VIR3); Pix(X + 3, Y - 2, C_VIR3);
End;

{ bacterie : batonnet oriente selon son deplacement }
Procedure DrawRod(X, Y, Vx, Vy, A, C1, C2, C3 : LongInt; Flag : Boolean);
Var L, Ux, Uy, K, Tx, Ty, W : LongInt;
Begin
  L := ISqrt(Vx * Vx + Vy * Vy);
  If L < 1 Then
  Begin
    Ux := 256; Uy := 0;
  End
  Else
  Begin
    Ux := Vx * 256 Div L; Uy := Vy * 256 Div L;
  End;
  { flagelles (queue ondulante) }
  If Flag Then
    For K := 0 To 2 Do
      For W := 0 To 9 Do
      Begin
        Tx := X - Ux * (12 + W) Div 256 + (-Uy) * (SinW(A * 8 + W * 26 + K * 85) * 3 Div 256 + (K - 1) * 3) Div 256;
        Ty := Y - Uy * (12 + W) Div 256 + Ux * (SinW(A * 8 + W * 26 + K * 85) * 3 Div 256 + (K - 1) * 3) Div 256;
        Pix(Tx, Ty, C3);
      End;
  Capsule(X - Ux * 8 Div 256, Y - Uy * 8 Div 256, X + Ux * 8 Div 256, Y + Uy * 8 Div 256, 6, C3);
  Capsule(X - Ux * 8 Div 256, Y - Uy * 8 Div 256, X + Ux * 8 Div 256, Y + Uy * 8 Div 256, 5, C1);
  Capsule(X - Ux * 6 Div 256 - Uy * 2 Div 256, Y - Uy * 6 Div 256 + Ux * 2 Div 256,
          X + Ux * 4 Div 256 - Uy * 2 Div 256, Y + Uy * 4 Div 256 + Ux * 2 Div 256, 1, C2);
  If Not Flag Then
  Begin
    { bonne bacterie : petits cils tout autour }
    For K := 0 To 11 Do
      Pix(X + CosW(K * 21 + A) * 9 Div 256, Y + SinW(K * 21 + A) * 9 Div 256, C2);
  End
  Else
  Begin
    Pix(X + Ux * 3 Div 256, Y + Uy * 3 Div 256, C3); Pix(X - Ux * 2 Div 256 + 1, Y - Uy * 2 Div 256, C3);
  End;
End;

Procedure DrawRed(X, Y : LongInt);
Begin
  Disc(X, Y, 10, C_RBC3);
  Disc(X, Y, 9, C_RBC);
  Ring(X, Y, 5, 2, C_RBC3);
  Disc(X, Y, 3, C_RBC2);
  Pix(X - 6, Y - 4, C_RBC2); Pix(X - 5, Y - 5, C_RBC2);
End;

Procedure DrawLead(X, Y, A : LongInt);
Begin
  Disc(X - 2, Y + 1, 7, C_LEAD3);
  Disc(X + 3, Y - 1, 6, C_LEAD3);
  Disc(X - 2, Y + 1, 6, C_LEAD);
  Disc(X + 3, Y - 1, 5, C_LEAD);
  Disc(X + 1, Y + 4, 4, C_LEAD);
  Rect(X - 4, Y - 3, X - 1, Y - 2, C_LEAD2);
  Rect(X + 2, Y - 4, X + 4, Y - 4, C_LEAD2);
  Pix(X + 5, Y + 2, C_LEAD3); Pix(X - 6, Y + 4, C_LEAD3);
  If (A And 32) = 0 Then Pix(X - 3, Y - 4, C_WHITE);
End;

Procedure DrawSalt(X, Y, C1, C2 : LongInt);
Begin
  Rect(X - 3, Y - 3, X + 3, Y + 3, C1);
  Rect(X - 3, Y + 2, X + 3, Y + 3, C2);
  Rect(X + 2, Y - 3, X + 3, Y + 3, C2);
  Frame2(X - 4, Y - 4, X + 4, Y + 4, C_DIM);
End;

Procedure DrawMineral(X, Y, A : LongInt);
Var C : LongInt;
Begin
  If (A And 1) = 0 Then C := C_MIN1 Else C := C_MIN2;
  Line(X, Y - 5, X + 4, Y, C); Line(X + 4, Y, X, Y + 5, C); Line(X, Y + 5, X - 4, Y, C); Line(X - 4, Y, X, Y - 5, C);
  Rect(X - 2, Y - 1, X + 2, Y + 1, C); Rect(X - 1, Y - 3, X + 1, Y + 3, C);
  Pix(X - 1, Y - 2, C_WHITE);
End;

{ cellule de la paroi (demi-cercle visible depuis le vaisseau) }
Procedure DrawTissueCell(K, X, Y : LongInt);
Var C1, C2, Cn, R : LongInt;
Begin
  R := 10;
  Case TcSt[K] Of
    1 :
      Begin
        C1 := C_INF; C2 := C_INF2; Cn := C_VIR3;
        If (TcT[K] < 120) And ((Frm And 4) <> 0) Then R := 11;
      End;
    2 :
      Begin
        C1 := C_DEAD; C2 := C_DEAD2; Cn := C_DEAD2; R := 7;
      End;
  Else
    C1 := C_TC; C2 := C_TC2; Cn := C_TCN;
  End;
  Disc(X, Y, R, C2);
  Disc(X, Y, R - 1, C1);
  Disc(X + 1, Y + 1, 3, Cn);
  If TcSt[K] = 1 Then
  Begin
    Disc(X - 4, Y - 3, 1, C_VIR); Disc(X + 4, Y - 2, 1, C_VIR); Disc(X - 2, Y + 4, 1, C_VIR);
    Disc(X + 5, Y + 4, 1, C_VIR);
  End;
End;

{ le globule blanc : corps clair, pseudopodes, noyau a lobes, bouche }
Procedure DrawPlayer;
Var X, Y, R, Ux, Uy, L, Dx, Dy, D2, Dot, Crs, Op, K, C, Ang, Rr : LongInt;
Begin
  X := PX Div 16 - CamX; Y := PY Div 16 - CamY;
  If (PInv > 0) And ((Frm And 4) <> 0) And (State = S_PLAY) Then Exit;
  R := PR;
  If State = S_DYING Then R := PR - StT * PR Div 60;
  If R < 2 Then R := 2;
  L := ISqrt(PVx * PVx + PVy * PVy);
  If L < 1 Then
  Begin
    Ux := 256; Uy := 0;
  End
  Else
  Begin
    Ux := PVx * 256 Div L; Uy := PVy * 256 Div L;
  End;
  { ouverture de la bouche (pente de la demi-ouverture x 256) }
  Op := AbsI(((PMouth * 3) Mod 40) - 20) * 14;
  If (State <> S_PLAY) And (State <> S_READY) Then Op := 0;
  { pseudopodes (petites bosses qui tournent lentement) }
  For K := 0 To 4 Do
  Begin
    Ang := K * 51 + Frm;
    Rr := R + 1 + (SinW(Frm * 6 + K * 50) + 256) * 2 Div 512;
    Dx := CosW(Ang) * Rr Div 256; Dy := SinW(Ang) * Rr Div 256;
    If Dx * Ux + Dy * Uy < Rr * 150 Then Disc(X + Dx, Y + Dy, 3, C_CELL3);
  End;
  For Dy := -R - 1 To R + 1 Do
    For Dx := -R - 1 To R + 1 Do
    Begin
      D2 := Dx * Dx + Dy * Dy;
      If D2 <= R * R + R Then
      Begin
        Dot := Dx * Ux + Dy * Uy;
        Crs := AbsI(Dx * Uy - Dy * Ux);
        If (Op > 0) And (Dot > 0) And (Crs * 256 < Dot * Op) Then Continue;
        If D2 > (R - 1) * (R - 1) Then C := C_CELL3
        Else If D2 > (R - 3) * (R - 3) Then C := C_CELL2
        Else C := C_CELL;
        If State = S_DYING Then
        Begin
          If C = C_CELL Then C := C_DEAD Else C := C_DEAD2;
        End;
        Pix(X + Dx, Y + Dy, C);
      End;
    End;
  If R >= 8 Then
  Begin
    { noyau a trois lobes, en arriere de la bouche }
    Dx := -Ux * 4 Div 256; Dy := -Uy * 4 Div 256;
    Disc(X + Dx - Uy * 4 Div 256, Y + Dy + Ux * 4 Div 256, 3, C_NUC2);
    Disc(X + Dx + Uy * 4 Div 256, Y + Dy - Ux * 4 Div 256, 3, C_NUC2);
    Disc(X + Dx - Ux * 3 Div 256, Y + Dy - Uy * 3 Div 256, 3, C_NUC2);
    Disc(X + Dx - Uy * 4 Div 256, Y + Dy + Ux * 4 Div 256, 2, C_NUC);
    Disc(X + Dx + Uy * 4 Div 256, Y + Dy - Ux * 4 Div 256, 2, C_NUC);
    Disc(X + Dx - Ux * 3 Div 256, Y + Dy - Uy * 3 Div 256, 2, C_NUC);
    { granules }
    Pix(X + Uy * 7 Div 256, Y - Ux * 7 Div 256, C_GRAN); Pix(X - Uy * 8 Div 256, Y + Ux * 8 Div 256, C_GRAN);
    Pix(X + Ux * 2 Div 256 + 3, Y + Uy * 2 Div 256 - 6, C_GRAN);
    { reflet }
    Pix(X - 5, Y - 7, C_WHITE); Pix(X - 6, Y - 6, C_WHITE);
  End;
End;

Procedure DrawObjects;
Var K, X, Y, Pass_ : LongInt;
Begin
  { cellules de la paroi }
  For K := 0 To NTC - 1 Do
  Begin
    X := TcX[K] - CamX; Y := TcY[K] - CamY;
    If (X > -16) And (X < VW + 16) And (Y > -16) And (Y < VH + 16) Then DrawTissueCell(K, X, Y);
  End;
  { des plus inoffensifs aux plus dangereux (le plomb par-dessus) }
  For Pass_ := 0 To 3 Do
    For K := 0 To MaxE - 1 Do
      If EOn[K] <> 0 Then
      Begin
        X := EX[K] Div 16 - CamX; Y := EY[K] Div 16 - CamY;
        If (X < -24) Or (X > VW + 24) Or (Y < -24) Or (Y > VH + 24) Then Continue;
        Case EK[K] Of
          K_RED : If Pass_ = 0 Then DrawRed(X, Y);
          K_SALT : If Pass_ = 0 Then DrawSalt(X, Y, C_WHITE, C_SALT2);
          K_SUGAR : If Pass_ = 0 Then DrawSalt(X, Y, C_SUGAR, C_SUGAR2);
          K_MIN : If Pass_ = 0 Then DrawMineral(X, Y, K);
          K_GOOD : If Pass_ = 1 Then DrawRod(X, Y, EVx[K] * EDir[K] + 1, EVy[K] * EDir[K], EAnim[K], C_GOOD, C_GOOD2, C_GOOD3, False);
          K_BAD : If Pass_ = 2 Then DrawRod(X, Y, EVx[K], EVy[K], EAnim[K], C_BAD, C_BAD2, C_BAD3, True);
          K_VIRUS : If Pass_ = 2 Then DrawVirus(X, Y, EAnim[K]);
          K_LEAD : If Pass_ = 3 Then DrawLead(X, Y, EAnim[K]);
        End;
      End;
End;

Procedure DrawBanner;
Begin
  If Banner <> '' Then FbCenter(VW Div 2, VH Div 2 - 60, Banner, C_YEL, 2);
  If Banner2 <> '' Then FbCenter(VW Div 2, VH Div 2 - 20, Banner2, C_WHITE, 1);
  If Paused <> 0 Then
  Begin
    FbCenter(VW Div 2, VH Div 2 + 30, 'PAUSE', C_YEL, 2);
    FbCenter(VW Div 2, VH Div 2 + 66, 'P ou ' + #144 + 'chap : reprendre', C_WHITE, 1);
  End;
End;

Procedure RenderView;
Begin
  If State <> S_DYING Then UpdateCamera Else If CamOk = 0 Then UpdateCamera;
  Move(Back, Fb, SizeOf(Fb));
  Target(0);
  DrawObjects;
  If (State = S_PLAY) Or (State = S_READY) Or (State = S_DYING) Then DrawPlayer;
  DrawBanner;
End;

{ ----- panneau de droite ----- }

Procedure SmallVirus(X, Y : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 7 Do Pix(X + CosW(K * 32) * 8 Div 256, Y + SinW(K * 32) * 8 Div 256, C_SPIKE);
  Disc(X, Y, 5, C_VIR);
  Pix(X - 2, Y - 2, C_VIR2);
End;

Procedure RenderPanel;
Var K, X, Y, W, C, Mx, My : LongInt; S : String;
Begin
  Move(PbBack, Pb, SizeOf(Pb));
  Target(1);
  { objets sur la carte }
  For K := 0 To NTC - 1 Do
    If (TcSt[K] = 1) And ((Frm And 8) <> 0) Then Rect(MapX + TcX[K] Div 16 - 1, MapY + TcY[K] Div 16 - 1,
                                                     MapX + TcX[K] Div 16, MapY + TcY[K] Div 16, C_RED);
  For K := 0 To MaxE - 1 Do
    If EOn[K] <> 0 Then
    Begin
      Mx := MapX + EX[K] Div 256; My := MapY + EY[K] Div 256;
      Case EK[K] Of
        K_VIRUS : Pix(Mx, My, C_GREEN);
        K_BAD : Rect(Mx, My, Mx + 1, My, C_MAGENTA);
        K_LEAD : Pix(Mx, My, C_GRAYD);
      End;
    End;
  { partie visible : rectangle (vue de 400 x 352 = 25 x 22 sur la carte) }
  X := MapX + CamX Div 16; Y := MapY + CamY Div 16;
  Frame2(X, Y, X + VW Div 16, Y + VH Div 16, C_YEL);
  If (Frm And 8) <> 0 Then Rect(MapX + PX Div 256 - 1, MapY + PY Div 256 - 1, MapX + PX Div 256 + 1,
                                 MapY + PY Div 256 + 1, C_WHITE);
  { colonne de droite : compteurs }
  X := MapX + MapW + 8;
  SmallVirus(X + 8, 18);
  FbText(X + 20, 10, IStr(NVir), C_TEXT, 1);
  DrawRod(X + 8, 48, 16, -6, Frm, C_BAD, C_BAD2, C_BAD3, False);
  FbText(X + 20, 40, IStr(NBad), C_TEXT, 1);
  Disc(X + 8, 78, 7, C_INF2); Disc(X + 8, 78, 6, C_INF); Disc(X + 9, 79, 2, C_VIR3);
  FbText(X + 20, 70, IStr(NInf), C_TEXT, 1);
  FbText(X, 100, 'Vies', C_DIM, 1);
  For K := 0 To 2 Do
  Begin
    If K < Lives Then C := C_CELL Else C := C_PANEL2;
    Disc(X + 8 + K * 16 - (K Div 3) * 48, 128, 6, C);
    If K < Lives Then Disc(X + 7 + K * 16, 128, 2, C_NUC);
  End;
  FbText(X, 150, 'Temps', C_DIM, 1);
  FbText(X, 168, TimeStr(GameMs), C_TEXT, 1);
  FbText(X, 192, 'Niveau', C_DIM, 1);
  S := DiffName;
  If Length(S) > 7 Then S := Copy(S, 1, 6) + '.';
  FbText(X, 210, S, C_TEXT, 1);
  { contamination }
  Y := 262;
  S := 'Contamination ' + IStr(Contam) + ' %';
  FbText(6, Y, S, C_TEXT, 1);
  Rect(6, Y + 19, PW - 7, Y + 30, C_PANEL2);
  W := (PW - 16) * Contam Div 100;
  If Contam < 34 Then C := C_GAUGE0 Else If Contam < 67 Then C := C_GAUGE1 Else C := C_GAUGE2;
  If W > 0 Then Rect(8, Y + 21, 8 + W - 1, Y + 28, C);
  Frame2(6, Y + 19, PW - 7, Y + 30, C_DIM);
  FbText(6, Y + 36, 'Pointage', C_DIM, 1);
  S := NStr(Score);
  FbText(PW - 6 - Length(S) * 8, Y + 36, S, C_YEL, 1);
  FbText(6, Y + 54, 'Record', C_DIM, 1);
  S := NStr(MaxI(Best, Score));
  FbText(PW - 6 - Length(S) * 8, Y + 54, S, C_TEXT, 1);
  If PlayerNm <> '' Then S := 'Joueur : ' + PlayerNm Else S := Region;
  If Length(S) > 23 Then S := Copy(S, 1, 23);
  FbText(6, Y + 72, S, C_DIM, 1);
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
Var S : String;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  S := Msg;
  If (MsgT = 0) And (State = S_PLAY) And (Region <> '') Then S := 'R' + #130 + 'gion : ' + Region;
  LastMsg := S;
  OutTxt(8, CH - 19, Copy(S, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Function StatusText : String;
Begin
  If (MsgT = 0) And (State = S_PLAY) And (Region <> '') Then StatusText := 'R' + #130 + 'gion : ' + Region
  Else StatusText := Msg;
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

{ battement : le plasma s'eclaircit brievement a chaque systole }
Procedure Pulse;
Var Lv : LongInt;
Begin
  If PulseOn = 0 Then Exit;
  Case Beat Of
    0 : Lv := 8;
    1 : Lv := 6;
    2 : Lv := 3;
    3 : Lv := 1;
  Else
    Lv := 0;
  End;
  BloodPal(Lv);
  PalToBmi;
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
  If (K < 0) Or (K > 1000) Then K := 40;
  AccMs := AccMs + K;
  Steps := AccMs Div StepMs;
  AccMs := AccMs Mod StepMs;
  If Steps > 3 Then Steps := 3;
  If Paused <> 0 Then Steps := 0;
  For N := 1 To Steps Do GameStep;
  If Steps = 0 Then Exit;
  Pulse;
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
  If StatusText <> LastMsg Then DrawStatus;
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
  SetMark(CM_PULSE, PulseOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

Function GameRunning : Boolean;
Begin
  GameRunning := (AutoAll = 0) And ((State = S_PLAY) Or (State = S_DYING) Or (State = S_READY)) And
                 ((Score > 0) Or (GameMs > 5000));
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Vous ' + #136 + 'tes un globule blanc qui patrouille dans les vaisseaux sanguins du corps humain. ' +
       'Mangez les virus (100 points) et les m' + #130 + 'chantes bact' + #130 + 'ries (200 points). ' +
       'Une cellule infect' + #130 + 'e de la paroi mang' + #130 + 'e avant qu''elle n''' + #130 + 'clate rapporte ');
  LAdd('250 points.' + #13#10#13#10 + 'Ne mangez pas les globules rouges (-50) ni les bonnes bact' + #130 +
       'ries de la flore (-150). Le plomb est mortel : un morceau de plomb mang' + #130 + ' co' + #150 +
       'te une vie. Il se d' + #130 + 'place tr' + #138 + 's lentement avec le sang. ');
  LAdd('Le sel, les min' + #130 + 'raux et le sucre ont peu d''effet (10 points ; le sucre fait aller un ' +
       'peu plus vite).' + #13#10#13#10 + 'Un virus qui passe pr' + #138 + 's d''une cellule peut l''infecter : ' +
       'apr' + #138 + 's l''incubation, elle ' + #130 + 'clate et lib' + #138 + 're trois virus. ');
  LAdd('Les bact' + #130 + 'ries se divisent de temps en temps. L''indicateur de contamination compte les ' +
       'virus, les bact' + #130 + 'ries et les cellules infect' + #130 + 'es : ' + #133 + ' 0 %, le corps est ' +
       'gu' + #130 + 'ri et vous gagnez ; ' + #133 + ' 100 %, ou sans globule blanc, la partie est perdue.');
  LAdd(#13#10#13#10 + 'Troph' + #130 + 'e ' + #133 + ' la victoire : or (aucune vie perdue, moins de 8 minutes), ' +
       'argent (au plus une vie perdue ou moins de 12 minutes), bronze sinon ; un rang de moins en Facile. ' +
       'Les troph' + #130 + 'es et les pointages sont gard' + #130 + 's par GAMERS.DLL (dossier Jeux).');
  Dummy := LMsgBox('Globule blanc - R' + #138 + 'gles', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Fl' + #138 + 'ches : direction du globule blanc (il la garde et glisse le long des parois)' + #13#10);
  LAdd('Espace : s''arr' + #136 + 'ter' + #13#10);
  LAdd('P ou ' + #144 + 'chap : pause' + #13#10);
  LAdd('F1 : r' + #138 + 'gles   F2 : nouvelle partie   F3 : l' + #130 + 'gende' + #13#10#13#10);
  LAdd('Manette de jeu (menu Manette) :' + #13#10);
  LAdd('Stick gauche ou croix : direction ; A : s''arr' + #136 + 'ter' + #13#10);
  LAdd('Menu (Start) : pause ; Affichage (View) : nouvelle partie');
  Dummy := LMsgBox('Globule blanc - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure ShowLegend;
Begin
  LClr;
  LAdd('Virus : boule verte ' + #133 + ' pointes jaunes (100 points)' + #13#10);
  LAdd('Bact' + #130 + 'rie m' + #130 + 'chante : b' + #131 + 'tonnet violet avec des flagelles (200 points)' + #13#10);
  LAdd('Cellule infect' + #130 + 'e : cellule verd' + #131 + 'tre de la paroi (250 points)' + #13#10);
  LAdd('Bonne bact' + #130 + 'rie : b' + #131 + 'tonnet bleu cili' + #130 + ' (-150 points)' + #13#10);
  LAdd('Globule rouge : disque rouge creus' + #130 + ' (-50 points)' + #13#10);
  LAdd('Plomb : morceau gris m' + #130 + 'tallique (mortel)' + #13#10);
  LAdd('Sel : cube blanc ; sucre : cube cr' + #138 + 'me ; min' + #130 + 'raux : cristaux jaunes ou verts ' +
       '(10 points)' + #13#10#13#10);
  LAdd('Carte du corps : rectangle jaune = partie affich' + #130 + 'e ; point blanc = globule blanc ; ' +
       'points verts = virus ; magenta = bact' + #130 + 'ries ; rouge = cellules infect' + #130 + 'es ; ' +
       'gris = plomb.');
  Dummy := LMsgBox('Globule blanc - L' + #130 + 'gende', MB_OK Or MB_INFORMATION);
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
  If Rc <> 0 Then Dummy := Ask('Statistiques de jeu (GAMESTAT.EXE) introuvable.', 'Globule blanc',
                               MB_OK Or MB_WARNING);
End;

Procedure StartNew;
Begin
  If GameRunning Then
    If Ask('Abandonner la partie en cours ?', 'Globule blanc', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  NewGame;
End;

Procedure PadStatus;
Var R, N : LongInt; S : String; K : LongInt;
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
      If (State <> S_OVER) And (State <> S_WIN) Then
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
          If Ask('Changer de niveau commence une nouvelle partie. Continuer ?', 'Globule blanc',
                 MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
        Diff := Id - CM_EASY;
        NewGame;
      End;
    CM_SPD0 : Speed := 0;
    CM_SPD1 : Speed := 1;
    CM_SPD2 : Speed := 2;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_PULSE :
      Begin
        PulseOn := 1 - PulseOn;
        If PulseOn = 0 Then
        Begin
          BloodPal(0);
          PalToBmi;
        End;
      End;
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
        LAdd('Globule blanc pour OS2-Zero' + #13#10#13#10);
        LAdd('Un globule blanc mange les virus et les m' + #130 + 'chantes bact' + #130 + 'ries dans les ' +
             'vaisseaux sanguins du corps humain. Jeu, dessins et carte du corps originaux.' + #13#10#13#10);
        LAdd('Sylvain Maltais - www.gladir.com/os2-0');
        Dummy := LMsgBox('A propos de Globule blanc', MB_OK Or MB_INFORMATION);
      End;
  End;
  SetMarks;
  Redraw;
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
      VK_RIGHT : Begin PWant := 1; Exit; End;
      VK_UP : Begin PWant := 2; Exit; End;
      VK_LEFT : Begin PWant := 3; Exit; End;
      VK_DOWN : Begin PWant := 4; Exit; End;
      VK_SPACE : Begin PWant := 0; PDir := 0; Exit; End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      'P' : Command(CM_PAUSE);
      ' ' :
        Begin
          PWant := 0; PDir := 0;
        End;
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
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
  X := GpSt[2]; Y := GpSt[3];
  If ((B And GB_RIGHT) <> 0) Or (X > GP_DZ) And (AbsI(X) >= AbsI(Y)) Then PWant := 1
  Else If ((B And GB_LEFT) <> 0) Or (X < -GP_DZ) And (AbsI(X) >= AbsI(Y)) Then PWant := 3
  Else If ((B And GB_UP) <> 0) Or (Y > GP_DZ) Then PWant := 2
  Else If ((B And GB_DOWN) <> 0) Or (Y < -GP_DZ) Then PWant := 4;
  If (Nw And GB_A) <> 0 Then
  Begin
    PWant := 0; PDir := 0;
  End;
  If ((State = S_OVER) Or (State = S_WIN)) And ((Nw And GB_A) <> 0) And (StT > 40) Then NewGame;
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

Procedure RunSteps(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do
    If (State = S_PLAY) Or (State = S_READY) Or (State = S_DYING) Then GameStep;
End;

Procedure RunTests;
Var K, J, E, N, Reach, NoOut, Bad_, S0, X0, Y0, V0, I, Head, Tail, C, Nb, Nd, St, Wins, Dt, Gm0, Tr0, F : LongInt;
    S : String; B : Array[0..63] Of Byte;
Begin
  TOk := 0; TBad := 0;
  Log('GLOBULE /TEST : Globule blanc');
  BuildWorld;
  Log('Reseau : ' + IStr(NNode) + ' points, ' + IStr(NEdge) + ' vaisseaux, ' + IStr(NPt) + ' echantillons, ' +
      IStr(NTC) + ' cellules de paroi.');
  { chaque point a un vaisseau qui en part (circulation) }
  Bad_ := 0;
  For K := 0 To NNode - 1 Do
  Begin
    N := 0;
    For E := 0 To NEdge - 1 Do
      If EdA[E] = K Then Inc(N);
    If N = 0 Then
    Begin
      Inc(Bad_);
      Log('    sans sortie : ' + NodeName[K]);
    End;
  End;
  Verdict(Bad_ = 0, 'circulation : chaque point du reseau a un vaisseau qui en part');
  { coeur : le globule peut y etre }
  PlacePlayer;
  Verdict(CanBe(PX, PY), 'le globule blanc tient dans le coeur (profondeur ' + IStr(D16(PX Div 16, PY Div 16) Div 16) + ')');
  { tous les vaisseaux sont accessibles depuis le coeur }
  Head := 0; Tail := 0;
  C := (PY Div 16 Div GS) * GW + PX Div 16 Div GS;
  BfsQ[Tail] := C; Inc(Tail); BfsFrom[C] := 9;
  While Head < Tail Do
  Begin
    C := BfsQ[Head]; Inc(Head);
    For Nb := 1 To 4 Do
    Begin
      Case Nb Of
        1 : Nd := C + 1;
        2 : Nd := C - GW;
        3 : Nd := C - 1;
      Else
        Nd := C + GW;
      End;
      If (Nd >= 0) And (Nd < NGrid) And (BfsFrom[Nd] = 0) And (PassG[Nd] <> 0) Then
      Begin
        BfsFrom[Nd] := Nb;
        BfsQ[Tail] := Nd; Inc(Tail);
      End;
    End;
  End;
  Reach := 0; N := 0;
  For E := 0 To NEdge - 1 Do
  Begin
    I := EP0[E] + ENP[E] Div 2;
    C := (PtY[I] Div GS) * GW + PtX[I] Div GS;
    Inc(N);
    If BfsFrom[C] <> 0 Then Inc(Reach)
    Else Log('    vaisseau ' + IStr(E) + ' (' + NodeName[EdA[E]] + ' -> ' + NodeName[EdB[E]] + ') hors d''atteinte');
  End;
  For K := 0 To Tail - 1 Do BfsFrom[BfsQ[K]] := 0;
  Verdict(Reach = N, 'tous les vaisseaux sont accessibles depuis le coeur (' + IStr(Reach) + '/' + IStr(N) + ')');
  { parois courbes : la profondeur varie continument }
  Bad_ := 0;
  For K := 0 To NPt - 1 Do
    If D16(PtX[K], PtY[K]) < (EdR[PtE[K]] - 6) * 16 Then Inc(Bad_);
  Verdict(Bad_ = 0, 'axe des vaisseaux : profondeur proche du rayon, a 6 points pres (' + IStr(Bad_) + ' ecart)');
  { deplacements : le globule ne sort jamais des vaisseaux }
  Diff := 1; Seed := 777;
  NewGame;
  State := S_PLAY; PInv := 100000;
  NoOut := 0; S0 := 0;
  For K := 0 To 3999 Do
  Begin
    If (K Mod 120) = 0 Then PWant := 1 + Rnd(4);
    X0 := PX; Y0 := PY;
    StepPlayer;
    If D16(PX Div 16, PY Div 16) < (PR - 1) * 16 Then Inc(NoOut);
    S0 := S0 + AbsI(PX - X0) + AbsI(PY - Y0);
  End;
  Verdict(NoOut = 0, 'globule toujours dans un vaisseau (4 000 pas au hasard, ' + IStr(NoOut) + ' sortie)');
  Verdict(S0 > 4000 * 10, 'le globule avance et glisse le long des parois (' + IStr(S0 Div 16) + ' points parcourus)');
  { regles : chaque sorte mangee }
  NewGame;
  State := S_PLAY; PInv := 0;
  For K := 0 To MaxE - 1 Do EOn[K] := 0;
  Score := 1000;
  I := Spawn(K_VIRUS, 0, 0); EX[I] := PX; EY[I] := PY; EatObj(I);
  Verdict(Score = 1100, 'virus : +100 (' + IStr(Score) + ')');
  I := Spawn(K_BAD, 0, 0); EatObj(I);
  Verdict(Score = 1300, 'bacterie mechante : +200 (' + IStr(Score) + ')');
  I := Spawn(K_RED, 0, 0); EatObj(I);
  Verdict(Score = 1250, 'globule rouge : -50 (' + IStr(Score) + ')');
  I := Spawn(K_GOOD, 0, 0); EatObj(I);
  Verdict(Score = 1100, 'bonne bacterie : -150 (' + IStr(Score) + ')');
  I := Spawn(K_SALT, 0, 0); EatObj(I);
  I := Spawn(K_MIN, 0, 0); EatObj(I);
  I := Spawn(K_SUGAR, 0, 0); EatObj(I);
  Verdict((Score = 1130) And (PBoost > 0), 'sel, mineraux, sucre : +10 chacun, le sucre accelere (' + IStr(Score) + ')');
  V0 := Lives;
  I := Spawn(K_LEAD, 0, 0); EatObj(I);
  Verdict((Lives = V0 - 1) And (State = S_DYING), 'plomb : le globule blanc meurt (vies ' + IStr(Lives) + ')');
  RunSteps(60);
  Verdict(State = S_READY, 'nouveau globule blanc apres la mort');
  { le plomb se deplace tres lentement avec le sang }
  I := Spawn(K_LEAD, 0, 0); X0 := EPos[I];
  For K := 1 To 100 Do MoveObj(I);
  J := Spawn(K_RED, 0, 0); Y0 := EPos[J];
  For K := 1 To 100 Do MoveObj(J);
  Verdict((EOn[I] <> 0) And (AbsI(EPos[I] - X0) < 1500) And ((EPos[J] <> Y0) Or (EEd[J] <> 0)),
          'plomb lent (' + IStr((EPos[I] - X0) Div 256) + ' echantillons en 100 pas) ; globule rouge plus rapide');
  { infection : virus contre une cellule, incubation, eclatement }
  For K := 0 To MaxE - 1 Do EOn[K] := 0;
  For K := 0 To NTC - 1 Do TcSt[K] := 0;
  State := S_PLAY; PX := 0; PY := 0;
  C := 0;
  I := Spawn(K_VIRUS, TcE[C], 0);
  For K := 1 To 8000 Do
  Begin
    EX[I] := TcX[C] * 16; EY[I] := TcY[C] * 16;
    If (EOn[I] <> 0) And (TcSt[C] = 0) Then StepCells;
  End;
  Verdict(TcSt[C] = 1, 'un virus pres d''une cellule l''infecte');
  CountAll; V0 := NVir;
  TcT[C] := 1;
  StepCells;
  CountAll;
  Verdict((TcSt[C] = 2) And (NVir = V0 + 3), 'la cellule infectee eclate : trois virus de plus (' + IStr(NVir) + ')');
  { contamination et victoire }
  Diff := 1;
  NewGame;
  CountAll;
  Verdict((Contam > 20) And (Contam < 60), 'contamination au depart (Normal) : ' + IStr(Contam) + ' %');
  State := S_PLAY;
  For K := 0 To MaxE - 1 Do
    If (EOn[K] <> 0) And ((EK[K] = K_VIRUS) Or (EK[K] = K_BAD)) Then EOn[K] := 0;
  For K := 0 To NTC - 1 Do TcSt[K] := 0;
  GameMs := 300000; LivesLost := 0;
  PX := NodeX[0] * 256; PY := NodeY[0] * 256;
  GameStep;
  Verdict((State = S_WIN) And (Medal = 1), 'contamination a 0 % : victoire, trophee d''or (5 min, aucune vie perdue)');
  NewGame;
  State := S_PLAY; GameMs := 660000; LivesLost := 2;
  For K := 0 To MaxE - 1 Do
    If (EOn[K] <> 0) And ((EK[K] = K_VIRUS) Or (EK[K] = K_BAD)) Then EOn[K] := 0;
  For K := 0 To NTC - 1 Do TcSt[K] := 0;
  GameStep;
  Verdict((State = S_WIN) And (Medal = 2), 'victoire en 11 min avec deux vies perdues : argent');
  NewGame;
  State := S_PLAY;
  For K := 1 To 110 Do SpawnRandom(K_VIRUS, True);
  GameStep;
  Verdict(State = S_OVER, 'contamination a 100 % : partie perdue (' + IStr(Contam) + ' %)');
  { GAMERS.DLL }
  GmLoad;
  If GmMod = 0 Then Log('  (GAMERS.DLL absente : essais de la DLL sautes)')
  Else
  Begin
    TestMode := 0;
    N := ProcOf(GmMod, 'GmTrophies');
    Tr0 := DllCall(N, 1, 0, 0, 0);
    Gm0 := GmBest;
    AutoAll := 0; Diff := 1;
    NewGame;
    Verdict(GmId >= 0, 'GmGameStart : identifiant ' + IStr(GmId) + ' (joueur ' + PlayerNm + ')');
    State := S_PLAY; GameMs := 200000; LivesLost := 0;
    Score := Gm0 + 12345;
    For K := 0 To MaxE - 1 Do
      If (EOn[K] <> 0) And ((EK[K] = K_VIRUS) Or (EK[K] = K_BAD)) Then EOn[K] := 0;
    For K := 0 To NTC - 1 Do TcSt[K] := 0;
    GameStep;
    Verdict(State = S_WIN, 'partie gagnee');
    Verdict(DllCall(N, 1, 0, 0, 0) = Tr0 + 1, 'GmAward : un trophee d''or de plus (' + IStr(DllCall(N, 1, 0, 0, 0)) + ')');
    Verdict(GmBest >= Gm0 + 12345, 'GmGameEnd : meilleur pointage ' + IStr(GmBest));
    TestMode := 1;
  End;
  { evolution de l'infection sans globule blanc (10 minutes) }
  For J := 0 To 2 Do
  Begin
    Seed := 4242; Diff := J; AutoAll := 0;
    NewGame;
    State := S_PLAY;
    S := '    sans globule (' + DiffName + ') :';
    For St := 1 To 20000 Do
    Begin
      PX := -160000; PY := -160000; PDir := 0; PWant := 0;
      If State = S_PLAY Then GameStep;
      If (St Mod 2000) = 0 Then S := S + ' ' + IStr(Contam);
    End;
    Log(S + ' % (infections ' + IStr(NInfect) + ', eclatements ' + IStr(NBurst) + ')');
  End;
  { parties jouees par l'ordinateur }
  Wins := 0;
  For J := 1 To 2 Do
  Begin
    Seed := 1000 + J * 37; Diff := 0; AutoAll := 1;
    NewGame;
    St := 0;
    S := '      contamination :';
    While (St < 30000) And (State <> S_WIN) And (State <> S_OVER) Do
    Begin
      GameStep;
      Inc(St);
      If (St Mod 1000) = 0 Then S := S + ' ' + IStr(Contam);
      If Length(S) > 200 Then
      Begin
        Log(S); S := '      ';
      End;
    End;
    Log(S);
    If State = S_WIN Then Inc(Wins);
    Log('    partie ' + IStr(J) + ' (Facile, ordinateur) : ' + IStr(St) + ' pas, pointage ' + IStr(Score) +
        ', contamination ' + IStr(Contam) + ' %, vies ' + IStr(Lives) + ', virus ' + IStr(NVir) + ', bacteries ' +
        IStr(NBad) + ', infectees ' + IStr(NInf));
    Log('      parcours ' + IStr(PathLen) + ' points, bloque ' + IStr(Stuck) + ' pas');
    Log('      manges : virus ' + IStr(EatV) + ', bacteries ' + IStr(EatB) + ', cellules ' + IStr(EatC) +
        ' ; infections ' + IStr(NInfect) + ', eclatements ' + IStr(NBurst));
  End;
  AutoAll := 0;
  Verdict(Wins >= 1, 'l''ordinateur gagne au moins une partie en Facile (' + IStr(Wins) + '/2)');
  Log('GLOBULE /TEST : ' + IStr(TOk) + ' bons, ' + IStr(TBad) + ' echecs.');
  S := ''; F := 0; Dt := 0; B[0] := 0;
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
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + #9 + 'F2');
  MSep;
  MItem(MIS_TEXT, 0, CM_PAUSE, 'P~ause' + #9 + 'P');
  MSep;
  MItem(MIS_TEXT, 0, CM_STATS, '~Statistiques de jeu...');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_EASY, '~Facile');
  MItem(MIS_TEXT, 0, CM_NORMAL, '~Normal');
  MItem(MIS_TEXT, 0, CM_HARD, '~Difficile');
  MSep;
  MItem(MIS_TEXT, 0, CM_SPD0, 'Jeu ~lent');
  MItem(MIS_TEXT, 0, CM_SPD1, 'Jeu n~ormal');
  MItem(MIS_TEXT, 0, CM_SPD2, 'Jeu ~rapide');
  MSep;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_TEXT, 0, CM_PULSE, '~Battement du coeur');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + #130 + 'm~onstration');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MSep;
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MSep;
  MItem(MIS_TEXT, 0, CM_PADINFO, #144 + 'tat de la ~manette...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + #138 + 'gles du jeu' + #9 + 'F1');
  MItem(MIS_TEXT, 0, CM_LEGEND, '~L' + #130 + 'gende' + #9 + 'F3');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Globule blanc');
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
  Flg, Sw, Sh, FrW, FrH, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '-'; Banner := ''; Banner2 := ''; Region := ''; PlayerNm := '';
  Tick := 0; Client := 0; Frame := 0; Frm := 0; Beat := 0; PulseOn := 1;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Modal := 0; Paused := 0; AutoAll := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; Speed := 1; Best := 0; Diff := 1;
  MdmFn := 0; FontH := 0; State := S_OVER; GmId := -1; GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0;
  FnGmBest := 0; FnGmPlayer := 0; Reported := 1; CamOk := 0; MsgT := 0; PanelDirty := 1;
  PadOk := 0; GpMod := 0; PadUse := 0; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0; RumbleT := 0;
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
  BuildWorld;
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
  BuildPanelBack;
  Dummy := WinRegisterClass(Hab, Z('GLOBULE'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('GLOBULE'), Z2('Globule blanc'), 0, 0, 0,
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
  LastMs := NowMs; AccMs := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 30);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := DllCall(FnClose, 0, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
