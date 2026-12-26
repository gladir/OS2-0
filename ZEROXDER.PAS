{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ZEROXDER - Zeroxder, jeu d'action a defilement : le
                vehicule d'assaut ZX-1, robot qui se transforme en avion
                a reaction, explore les 16 regions du Monde interdit
                (Presentation Manager d'OS2-Zero, dossier Jeux).
}

{ ZEROXDER est un jeu d'action a defilement dans le genre des jeux de
  robots transformables des ordinateurs japonais des annees 1980 : on
  pilote le Zeroxder ZX-1, un hyper transformeur Robot-Jet a double
  armure, arme de lasers a recherche de chaleur. Il n'y en a qu'un seul :
  si une catastrophe tombe sur le vehicule, il n'y a pas de remplacement
  et la mission est terminee.

  Le Monde interdit
  -----------------
  Une terre enveloppee de mystere, avec 16 regions differentes a
  explorer : des cavernes de basalte aux vastes cales de chargement, des
  galeries de cristal a la fonderie, des serres mortes au reacteur,
  jusqu'au Noyau ou attend son gardien. Chaque region a son decor (ses
  tuiles et ses couleurs), ses dangers (acide, magma, portes fragiles,
  puits et conduits etroits) et ses habitants ; une seule sortie par
  region.

  Propriete intellectuelle
  ------------------------
  Les regles sont celles du genre (robot qui marche et saute, avion qui
  vole dans les huit directions, laser qui se dirige seul vers l'ennemi
  le plus proche, energie, bouclier, ENMAX), mais tout le reste est
  propre a Zeroxder : le vehicule, les ennemis (Rampeur, Meduse,
  Tourelle, Essaim, Cristal-mine, Sentinelle et le Gardien du Noyau),
  les dessins (tableaux de lettres faits pour ce jeu, ArtR), les decors
  (dessines par programme, DrawTile), la police "ordinateur" (FontB),
  les 16 regions (fabriquees par GenRegion a partir de leurs parametres,
  tableau Reg*) et les bruitages (MakeSounds). Aucune image, aucun niveau
  et aucun son d'un autre jeu n'est repris.

  Regles
  ------
  - Mode robot : marche, saut (environ cinq cases), chute ; le laser
    vise tout seul l'ennemi le plus proche (laser a recherche de
    chaleur ; un ennemi derriere le robot compte pour plus loin) ; sans
    cible, il tire droit devant et casse les portes fragiles. Seul le
    robot ramasse les capsules d'energie. Un ennemi touche rebondit.
  - Mode avion : vol dans les huit directions, rapide ; le laser tire
    droit dans la direction du vol. L'avion est plus fragile : les
    coups lui coutent une fois et demie plus, et un choc contre un mur a pleine
    vitesse lui coute de l'energie. Les puits trop hauts pour un saut
    et les conduits d'une seule case obligent a voler ; l'avion ne
    redevient robot que s'il a la place.
  - Energie : le tir (une unite tous les quatre tirs) et le bouclier
    (10 unites, 9 secondes d'invulnerabilite) en consomment ; chaque
    ennemi detruit en redonne un peu. ENMAX est l'energie maximale :
    elle augmente de 10 a chaque Sentinelle detruite et de 5 a chaque
    region terminee. Energie a 0 : fin de la mission.
  - Score : points par ennemi, bonus d'energie a chaque sortie.

  Fonctionnement
  --------------
  - La simulation (SimStep) avance a pas fixe, un pas par tic de la
    minuterie (30 ms en vitesse normale), en nombres entiers (positions
    en 1/16 de point). Une region est une grille de salles de 16 x 12
    cases : GenRegion trace un chemin de salles (vers la droite, vers le
    haut ou vers le bas), creuse les salles et leurs passages (passage
    normal, porte fragile, conduit d'avion, puits a corniches ou puits
    d'avion), ajoute les obstacles, l'acide, les salles annexes (capsule
    ou Sentinelle), les ennemis et la sortie. Les regions sont fixes (une
    graine par region) : on les retrouve d'une partie a l'autre.
  - L'image (576 x 368 points : vue de 576 x 320 et tableau de bord) est
    dessinee en 256 couleurs dans une memoire a marges, puis convertie
    en 24 bits par une petite boucle en assembleur (ConvRows) et copiee
    d'un coup par GpiDrawBits (chemin rapide de PMGPI vers l'ecran VESA).
  - Clavier : PM ne signale pas les touches relachees ; une fleche est
    tenue tant que la repetition du clavier arrive (KeyHold). Ctrl et
    Maj (tir) sont lus directement par KrnKbdCtl 0. Manette : GAMEPAD.DLL
    si elle est presente (menu Manette).
  - Demonstration : un pilote automatique (DemoAI) suit le chemin des
    salles en avion et tire.

  Parametres : /REGION:n (commencer a la region n), /DEMO, /NOSOUND,
  /NOINI, /SEED:n, /ENERGIE:n, /TEST (les 16 regions sont fabriquees et
  traversees par le pilote automatique ; resultat sur COM1, derniere
  ligne "ZEROXDER /TEST : n essais, n OK, 0 ECHEC").
  Meilleurs scores et options : ZEROXDER.INI, a cote du programme.

  Sous Linux (essais) : fpc -Mtp -O2 -ozx ZEROXDER.PAS, puis
  zx CARTE n (plan d'une region), zx ESSAI (pilote automatique dans les
  16 regions), zx IMAGE n pas fichier.ppm (image du jeu).
}

Program ZEROXDER;

{$R-,S-,I-}

Const
  { ---- la vue et l'image ---- }
  TS = 16;                                   { une case : 16 x 16 points }
  FX = 16;                                   { positions : 1/16 de point }
  VW = 576; VH = 320;                        { vue du jeu }
  HudH = 48;
  BW = 576; BH = 368;                        { image complete }
  MG = 32;                                   { marge de l'image de travail }
  FW = BW + 2 * MG; FH = BH + 2 * MG;
  MaxMW = 256; MaxMH = 64;
  CWd = 16; CHt = 12;                        { salle : 16 x 12 cases }
  MaxCX = 16; MaxCY = 5;
  NReg = 16;
  { ---- cases ---- }
  T_EMPTY = 0; T_WALL = 1; T_WALL2 = 2; T_FRAG = 3; T_ACID = 4; T_EXIT = 5; T_PLAT = 6; T_FIELD = 7;
  { ---- vehicule ---- }
  M_ROBOT = 0; M_JET = 1; M_TRANS = 2; M_DEAD = 3;
  RobW = 18; RobH = 30; JetW = 24; JetH = 12;
  WalkV = 40; GravV = 7; JumpV = 136; FallMax = 144; JetV = 64; JetAcc = 8;
  ShieldTime = 300; ShieldCost = 10; FireRange = 260;
  { ---- personnages et objets ---- }
  MaxE = 96;
  EK_CRAWL = 1; EK_FLOAT = 2; EK_TURRET = 3; EK_SWARM = 4; EK_MINE = 5; EK_SENT = 6; EK_BOSS = 7;
  EK_SHOT = 10; EK_CAPS = 11; EK_BOOM = 12; EK_SPARK = 13;
  { ---- entrees d'un pas (bits tenus, evenements) ---- }
  IB_L = 1; IB_R = 2; IB_FIRE = 4;
  EV_JUMP = 1; EV_TRANS = 2; EV_SHIELD = 4;
  { ---- etat de la partie ---- }
  ST_PLAY = 1; ST_DYING = 2; ST_CLEAR = 3;
  OUT_NONE = 0; OUT_DEAD = 1; OUT_CLEAR = 2;
  { ---- sons (numeros) ---- }
  SND_LASER = 0; SND_HIT = 1; SND_BOOM = 2; SND_BIGBOOM = 3; SND_JUMP = 4; SND_TRANS = 5; SND_TRANSB = 6;
  SND_SHIELD = 7; SND_HURT = 8; SND_BUMP = 9; SND_CAPS = 10; SND_ENMAX = 11; SND_ALARM = 12; SND_CLEAR = 13;
  SND_OVER = 14; SND_START = 15; SND_DENY = 16; SND_PAUSE = 17; SND_ESHOT = 18; SND_FRAG = 19; SND_WIN = 20;
  NSnd = 21;
  { vibrations de la manette }
  RB_HURT = 1; RB_BOOM = 2; RB_DIE = 3; RB_TRANS = 4; RB_CLEAR = 5;
  { ---- couleurs de l'image (index de la palette) ---- }
  C_BLACK = 0; C_WHITE = 1; C_G1 = 2;        { 2..9 : gris du plus fonce au plus clair }
  C_HUDBG = 10; C_HUDLN = 11; C_HUDLB = 12; C_HUDV = 13; C_HUDR = 14; C_HUDB = 15;
  C_SPR = 16;                                { 16..39 : lettres des dessins }
  C_WA = 48; C_WB = 56; C_BG = 64; C_AC = 72; C_EX = 76;
  C_BEAMW = 80; C_BEAMC = 81; C_BEAMB = 82; C_BOOMY = 83; C_BOOMO = 84; C_BOOMR = 85; C_BOOMD = 86;
  C_SMOKE = 87; C_SHI1 = 88; C_SHI2 = 89; C_PLASP = 90; C_PLASW = 91; C_GREEN = 92; C_DGREEN = 93;
  C_JBEAM = 94; C_YEL = 95;
  C_TI = 96;                                 { 96..127 : ecran titre }
  C_TRANS = 255;

  SinQ : Array[0..64] Of LongInt = (
    0, 6, 13, 19, 25, 31, 38, 44, 50, 56, 62, 68, 74, 80, 86, 92, 98, 104, 109, 115, 121, 126, 132, 137,
    142, 147, 152, 157, 162, 167, 172, 177, 181, 185, 190, 194, 198, 202, 206, 209, 213, 216, 220, 223,
    226, 229, 231, 234, 237, 239, 241, 243, 245, 247, 248, 250, 251, 252, 253, 254, 255, 255, 256, 256, 256);

  { ---- les 16 regions ---- }
  { styles des murs : 0 roche, 1 cristal, 2 plaques de metal, 3 briques,
    4 matiere vivante, 5 glace, 6 grille, 7 circuits, 8 caisses, 9 alveoles, 10 os }
  { fonds : 0 caverne, 1 tuyaux, 2 panneaux, 3 alveoles, 4 abime etoile, 5 briques, 6 circuits }
  RegName : Array[1..NReg] Of String[28] = (
    'CAVERNES DE BASALTE', 'GALERIES DE CRISTAL', 'CALES DE CHARGEMENT', 'FONDERIE',
    'PUITS DE MAGMA', 'SERRES MORTES', 'CONDUITS GLAC'#144'S', 'R'#144'SERVOIRS',
    'OSSUAIRE', 'SALLE DES MACHINES', 'LA RUCHE', 'CENTRALE DE DONN'#144'ES',
    'L''ABIME', 'ARSENAL', 'R'#144'ACTEUR', 'LE NOYAU');
  RegNCX : Array[1..NReg] Of LongInt = (8, 9, 10, 10, 9, 11, 11, 12, 12, 13, 13, 13, 14, 14, 15, 12);
  RegNCY : Array[1..NReg] Of LongInt = (2, 3, 2, 3, 4, 3, 3, 3, 4, 3, 4, 4, 5, 4, 4, 4);
  RegVert : Array[1..NReg] Of LongInt = (25, 35, 25, 30, 50, 35, 35, 35, 40, 40, 45, 45, 55, 45, 50, 50);
  RegNarrow : Array[1..NReg] Of LongInt = (10, 15, 20, 15, 15, 20, 30, 25, 20, 25, 25, 30, 30, 30, 30, 30);
  RegAcid : Array[1..NReg] Of LongInt = (0, 0, 0, 25, 35, 20, 0, 30, 15, 10, 20, 10, 20, 15, 30, 20);
  RegFrag : Array[1..NReg] Of LongInt = (15, 15, 25, 15, 10, 15, 20, 20, 20, 25, 20, 30, 20, 35, 30, 25);
  RegDens : Array[1..NReg] Of LongInt = (1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 4, 4, 4, 4, 5, 4);
  RegSpawn : Array[1..NReg] Of LongInt = (420, 380, 360, 340, 320, 320, 300, 290, 280, 270, 240, 240, 220, 220, 200, 220);
  RegEn : Array[1..NReg] Of String[6] = (
    'cf', 'mfs', 'ct', 'tsc', 'sf', 'fc', 'mcf', 'tfc', 'cs', 'tsm', 'sf', 'mt', 'fm', 'tcs', 'cftsm', 'fsm');
  RegStA : Array[1..NReg] Of LongInt = (0, 1, 2, 3, 0, 4, 5, 2, 10, 6, 9, 7, 0, 2, 6, 1);
  RegStB : Array[1..NReg] Of LongInt = (0, 0, 8, 2, 0, 4, 5, 6, 4, 2, 4, 2, 1, 8, 2, 7);
  RegBgS : Array[1..NReg] Of LongInt = (0, 0, 2, 5, 0, 3, 1, 1, 3, 2, 3, 6, 4, 2, 6, 4);
  { couleurs : mur A, mur B, fond, acide ou lueur, teinte des ennemis }
  RegCol : Array[0..NReg * 5 - 1] Of LongInt = (
    $5A6E8C, $7A6A5A, $1A2232, $60E040, $5AD84A,
    $3AA6B8, $4A5A70, $0E2030, $80FFF0, $5A9AF0,
    $8A8A6A, $9A6A3A, $22221A, $FFC040, $D8A030,
    $9A4A3A, $6A6A70, $2A1410, $FF7020, $E05A3A,
    $7A4234, $3A3036, $240C08, $FF5010, $F08A2A,
    $4A7A3A, $6A4A7A, $121C10, $B0F040, $9AD040,
    $9AC8E8, $6A8AB0, $0E1A2A, $C0F0FF, $70C0F0,
    $3A7A7A, $5A6A7A, $0C1A1A, $60FF60, $40C8A0,
    $C8B48A, $8A7A60, $1C1410, $E0E060, $C8C070,
    $5A6A8A, $7A5A3A, $121624, $FFB030, $A0A0C0,
    $B08A2A, $6A4A1A, $201406, $FFE040, $F0C020,
    $2A6A4A, $3A4A5A, $06120C, $40FF80, $40E0A0,
    $4A3A6A, $2A2A40, $0A0812, $C060FF, $A070F0,
    $6A7A4A, $8A8A8A, $14160E, $FF4030, $C0C060,
    $8A6A2A, $AA8A3A, $1C1004, $FFF060, $FF9030,
    $8A3A8A, $3A3A6A, $120616, $FF60E0, $F050C0);
  RegText : Array[1..NReg] Of String[60] = (
    'DES GALERIES DE PIERRE NOIRE SOUS LA SURFACE.',
    'LA LUMI'#212'RE SE BRISE SUR DES CRISTAUX VIVANTS.',
    'DE VASTES CALES ABANDONN'#144'ES ET LEURS CAISSES.',
    'LES CREUSETS BRULENT ENCORE : ATTENTION AU M'#144'TAL.',
    'LE MAGMA MONTE DANS DES PUITS SANS FOND.',
    'DES PLANTES MORTES QUI BOUGENT ENCORE...',
    'UN R'#144'SEAU DE CONDUITS COUVERTS DE GIVRE.',
    'DES CUVES D''ACIDE ET LEURS GARDIENS.',
    'ICI REPOSENT LES MACHINES DES ANCIENS.',
    'LES ENGRENAGES TOURNENT DEPUIS DES SI'#212'CLES.',
    'DES ALV'#144'OLES ET UN BOURDONNEMENT SOURD.',
    'LA M'#144'MOIRE DU MONDE INTERDIT.',
    'UN GOUFFRE NOIR, SANS HAUT NI BAS.',
    'LES ARMES DU MONDE INTERDIT VEILLENT.',
    'LE COEUR BRULANT DE LA MACHINE.',
    'LE GARDIEN DU NOYAU VOUS ATTEND.');
  RegSeed : Array[1..NReg] Of LongInt = (
    1987, 3141, 2718, 1618, 4242, 5150, 6006, 7331, 8086, 6502, 1701, 2600, 6809, 8080, 3270, 9999);

Type
  {$IFNDEF OS2PC}
  PByte = ^Byte;
  {$ENDIF}
  TStr8 = String[8];

Var
  { ---- carte de la region ---- }
  Map : Array[0..MaxMH - 1, 0..MaxMW - 1] Of Byte;
  MW, MH, NCX, NCY, CurReg : LongInt;
  CellOn : Array[0..MaxCY - 1, 0..MaxCX - 1] Of Byte;   { 1 chemin, 2 annexe }
  PathN : LongInt;
  PathCX, PathCY : Array[0..95] Of LongInt;
  StartX, StartY : LongInt;                             { pieds du robot au depart (points) }
  { ---- personnages ---- }
  EK, EX, EY, EVX, EVY, EHP, ET, EA, EB, EW, EH, EDir, EFl : Array[0..MaxE - 1] Of LongInt;
  { ---- vehicule ---- }
  PX, PY, PVX, PVY, PMode, PFace, PGnd, TransT, TransTo, Hx, Hy, JetSpd : LongInt;
  Energy, EnMax, ShieldT, InvT, Score, FireT, FireAcc, AcidT, BumpT, WalkFr, DeadT : LongInt;
  ClearBonus, St, GOut, StT, Steps, Kills, AlarmT, SpawnT, BossOn, BossHP, FragN : LongInt;
  { ---- entrees du pas ---- }
  InB, InEv, InHx, InHy : LongInt;
  { ---- rayons du laser (pour l'image) ---- }
  BeamN, BeamT : LongInt;
  BeamX1, BeamY1, BeamX2, BeamY2, BeamK : Array[0..7] Of LongInt;
  { ---- divers ---- }
  Seed, CSeed, SimMode, Cheat, TestMode, DemoOn, DemoT, AiStuck, AiLastX, AiLastY, AiWp, AiTr : LongInt;
  Pal : Array[0..255] Of LongInt;
  Dummy0 : LongInt;

{ ==================================================================== }
{ Outils                                                                }
{ ==================================================================== }

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function ZStr(V, N : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  While Length(S) < N Do S := '0' + S;
  ZStr := S;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function Clamp(V, A, B : LongInt) : LongInt;
Begin
  If V < A Then V := A;
  If V > B Then V := B;
  Clamp := V;
End;

Function Sgn(A : LongInt) : LongInt;
Begin
  If A > 0 Then Sgn := 1 Else If A < 0 Then Sgn := -1 Else Sgn := 0;
End;

{ hasard du jeu (graine fixe par region) }
Function GRnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then GRnd := 0 Else GRnd := (Seed Shr 8) Mod N;
End;

{ hasard de l'affichage (etincelles, etoiles) }
Function CRnd(N : LongInt) : LongInt;
Begin
  CSeed := (CSeed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then CRnd := 0 Else CRnd := (CSeed Shr 8) Mod N;
End;

{ sinus d'un angle 0..255 (x 256) }
Function SinA(A : LongInt) : LongInt;
Begin
  A := A And 255;
  If A < 64 Then SinA := SinQ[A]
  Else If A < 128 Then SinA := SinQ[128 - A]
  Else If A < 192 Then SinA := -SinQ[A - 128]
  Else SinA := -SinQ[256 - A];
End;

Function CosA(A : LongInt) : LongInt;
Begin
  CosA := SinA(A + 64);
End;

{ distance approchee (octogone) }
Function Dist(Dx, Dy : LongInt) : LongInt;
Begin
  Dx := Abs(Dx); Dy := Abs(Dy);
  If Dx > Dy Then Dist := Dx + Dy * 3 Div 8 Else Dist := Dy + Dx * 3 Div 8;
End;

Procedure SetPal(I, C : LongInt);
Begin
  Pal[I And 255] := C And $FFFFFF;
End;

Function Mix(C1, C2, N, D : LongInt) : LongInt;
Var R, Gr, B : LongInt;
Begin
  If D <= 0 Then D := 1;
  R := ((C1 Shr 16) And 255) + (((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * N Div D;
  Gr := ((C1 Shr 8) And 255) + (((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * N Div D;
  B := (C1 And 255) + ((C2 And 255) - (C1 And 255)) * N Div D;
  Mix := (Clamp(R, 0, 255) Shl 16) Or (Clamp(Gr, 0, 255) Shl 8) Or Clamp(B, 0, 255);
End;

{ crochets vers le son et la manette (programme PM ou outil hote) }
Procedure SndHook(N : LongInt); Forward;
Procedure RumbleHook(N : LongInt); Forward;

Procedure Snd(N : LongInt);
Begin
  If SimMode = 0 Then SndHook(N);
End;

Procedure Rumble(N : LongInt);
Begin
  If SimMode = 0 Then RumbleHook(N);
End;

Const
  A_RS = 0;
  A_RW1 = 1;
  A_RW2 = 2;
  A_RW3 = 3;
  A_T1 = 4;
  A_T2 = 5;
  A_JL = 6;
  A_JU = 7;
  A_JD = 8;
  A_CR0 = 9;
  A_CR1 = 10;
  A_FL0 = 11;
  A_FL1 = 12;
  A_TU0 = 13;
  A_TU1 = 14;
  A_SW0 = 15;
  A_SW1 = 16;
  A_MI0 = 17;
  A_MI1 = 18;
  A_SE0 = 19;
  A_CA0 = 20;
  NArt = 21;
  ArtLet : String[24] = 'kwlgdDcCoOyrRGhpPmbBsnet';
  ArtRGB : Array[0..23] Of LongInt = (
    $101018, $F8F8F8, $C4CAD8, $8890A8, $4C5268, $2A2E3E, $70F4FF, $1C8EC0, $FFA43A, $C05A14, $FFEC6A, $F04434, $901C1C, $68E468, $208A3A, $C478F4, $6A2AA4, $FF64C4, $4C7CF4, $203A94, $E8CCA4, $8A5A30, $B8FFFF, $3A7A7A);
  ArtS : Array[0..NArt - 1] Of LongInt = (0, 32, 64, 96, 128, 160, 182, 202, 222, 242, 258, 274, 292, 310, 326, 342, 354, 366, 382, 398, 430);
  ArtW : Array[0..NArt - 1] Of LongInt = (24, 24, 24, 24, 24, 32, 32, 32, 32, 24, 24, 16, 16, 16, 16, 14, 14, 16, 16, 32, 12);
  ArtH : Array[0..NArt - 1] Of LongInt = (32, 32, 32, 32, 32, 22, 20, 20, 20, 16, 16, 18, 18, 16, 16, 12, 12, 16, 16, 32, 12);
  ArtR : Array[0..441] Of String[32] = (
    '.........kkkkkk.........',
    '........kllllllk........',
    '.......klwwwwwllk.......',
    '.......klwllllllgk......',
    '.......kldDDDDccek......',
    '.......kldCcccccck......',
    '.......kgglllllggk......',
    '....kkk.kgdddddgk.......',
    '...koookkkdgggdkkk......',
    '..koyyyollllllllggk.....',
    '..koyyoOOlwwwwlgggdkkkk.',
    '..kooOOOdlwrrlgdddddddck',
    '...kOOOdlwryylgdllllllck',
    '...kdddglwrrlggdgggggCek',
    '....kdgglllllgdddddddck.',
    '....kdgglgggggdkkkkkkk..',
    '....kdgggdddgdk.........',
    '.....kdDDDDDDDk.........',
    '.....kgllgdlllgk........',
    '.....kglllddlllgk.......',
    '.....kgllgdglllgk.......',
    '.....kdggdkdgggdk.......',
    '......kdDdkkdDDdk.......',
    '.....kgllgkkglllgk......',
    '.....kglgdkkgllgdk......',
    '.....kglgdkkglggdk......',
    '.....kgggdkkggggdk......',
    '.....kdggdkkdgggdkk.....',
    '....kdlllgdkdlllgddk....',
    '...kdlllllgdllllllgdk...',
    '...kDDDDDDDDDDDDDDDDk...',
    '....kkkkkkkkkkkkkkkk....',
    '.........kkkkkk.........',
    '........kllllllk........',
    '.......klwwwwwllk.......',
    '.......klwllllllgk......',
    '.......kldDDDDccek......',
    '.......kldCcccccck......',
    '.......kgglllllggk......',
    '....kkk.kgdddddgk.......',
    '...koookkkdgggdkkk......',
    '..koyyyollllllllggk.....',
    '..koyyoOOlwwwwlgggdkkkk.',
    '..kooOOOdlwrrlgdddddddck',
    '...kOOOdlwryylgdllllllck',
    '...kdddglwrrlggdgggggCek',
    '....kdgglllllgdddddddck.',
    '....kdgglgggggdkkkkkkk..',
    '....kdgggdddgdk.........',
    '.....kdDDDDDDDk.........',
    '.....kgllgdlllgk........',
    '.....kglllddlllgk.......',
    '.....kgllgdglllgk.......',
    '.....kdgdkkkdgggdk......',
    '....kdDdk...kdDDdkk.....',
    '...kgllgk....kglllgk....',
    '...kglgdk.....kgllgdk...',
    '..kglgdk.......kglggdk..',
    '..kggdk.........kgggdk..',
    '.kdggdk.........kdgggdk.',
    'kdlllgdk........kdlllgdk',
    'dlllllgdk......kdllllllg',
    'DDDDDDDDk......kDDDDDDDD',
    'kkkkkkkk........kkkkkkkk',
    '.........kkkkkk.........',
    '........kllllllk........',
    '.......klwwwwwllk.......',
    '.......klwllllllgk......',
    '.......kldDDDDccek......',
    '.......kldCcccccck......',
    '.......kgglllllggk......',
    '....kkk.kgdddddgk.......',
    '...koookkkdgggdkkk......',
    '..koyyyollllllllggk.....',
    '..koyyoOOlwwwwlgggdkkkk.',
    '..kooOOOdlwrrlgdddddddck',
    '...kOOOdlwryylgdllllllck',
    '...kdddglwrrlggdgggggCek',
    '....kdgglllllgdddddddck.',
    '....kdgglgggggdkkkkkkk..',
    '....kdgggdddgdk.........',
    '.....kdDDDDDDDk.........',
    '.....kgllgdlllgk........',
    '.....kglllddlllgk.......',
    '.....kgllgdglllgk.......',
    '.....kdggdgggdkk........',
    '......kdDDDDdk..........',
    '......kglllllgk.........',
    '......kgllllgdk.........',
    '......kglggggdk.........',
    '......kggggggdk.........',
    '......kdgggggdk.........',
    '.....kdlllllgddk........',
    '....kdllllllllgdk.......',
    '....kDDDDDDDDDDDk.......',
    '.....kkkkkkkkkkk........',
    '.........kkkkkk.........',
    '........kllllllk........',
    '.......klwwwwwllk.......',
    '.......klwllllllgk......',
    '.......kldDDDDccek......',
    '.......kldCcccccck......',
    '.......kgglllllggk......',
    '....kkk.kgdddddgk.......',
    '...koookkkdgggdkkk......',
    '..koyyyollllllllggk.....',
    '..koyyoOOlwwwwlgggdkkkk.',
    '..kooOOOdlwrrlgdddddddck',
    '...kOOOdlwryylgdllllllck',
    '...kdddglwrrlggdgggggCek',
    '....kdgglllllgdddddddck.',
    '....kdgglgggggdkkkkkkk..',
    '....kdgggdddgdk.........',
    '.....kdDDDDDDDk.........',
    '.....kgllgdlllgk........',
    '.....kglllddlllgk.......',
    '.....kgllgdglllgk.......',
    '......kdgdkdggdk........',
    '.....kdDdk.kdDdk........',
    '.....kglgk.kgllgk.......',
    '....kglgdk..kgllgk......',
    '...kglgdk....kgllgk.....',
    '..kgggdk......kgggdk....',
    '.kdggdk.......kdgggdkk..',
    'kdlllgdk......kdlllgddkk',
    'dlllllgdk.....kdllllllgd',
    'DDDDDDDDk.....kDDDDDDDDD',
    'kkkkkkkk.......kkkkkkkkk',
    '........................',
    '........................',
    '........................',
    '........................',
    '........................',
    '........................',
    '........................',
    '........................',
    '.........kkkkkk.........',
    '........kllllllk........',
    '.......klwwwwwllk.......',
    '.......klwllllllgk......',
    '.......kldDDDDccek......',
    '.......kldCcccccck......',
    '.......kgglllllggk......',
    '....kkk.kgdddddgk.......',
    '...koookkkdgggdkkk......',
    '..koyyyollllllllggk.....',
    '..koyyoOOlwwwwlgggdkkkk.',
    '..kooOOOdlwrrlgdddddddck',
    '...kOOOdlwryylgdllllllck',
    '...kdddglwrrlggdgggggCek',
    '....kdgglllllgdddddddck.',
    '....kdgglgggggdkkkkkkk..',
    '....kdgggdddgdk.........',
    '....kdDDDDDDDDdkk.......',
    '...kglllgdglllllgkk.....',
    '..kgllllgdgllllllgdk....',
    '..kdggggdddggggggddk....',
    '.kdllllllgdlllllllgdk...',
    '.kDDDDDDDDDDDDDDDDDDk...',
    '..kkkkkkkkkkkkkkkkkk....',
    '................................',
    '................................',
    '................................',
    '................................',
    '................................',
    '................................',
    '................................',
    '................................',
    '................................',
    '..kkk.....kkkkkk................',
    '.koook...kllllllk...............',
    'koyyyok.klwwwwwllk..............',
    'koyyyoOkklwllllllgk.............',
    '.kooOOOOdldDDDDccekkkk..........',
    '..kdgggglllCcccccllgggkk........',
    '.kdlllllwwwwwwwwwwllllggkk......',
    'korglllllllllllllllllllggdk.....',
    'yyrgdggggggoooooooggggddkk......',
    'korgdddddoyyyyyyyOddddkk........',
    '.kkkkkkkkOOOOOOOOOkkkk..........',
    '.........kkkkkkkkk..............',
    '................................',
    '................................',
    '................................',
    '................................',
    '..kk............................',
    '.kook...........................',
    '.koyok..........................',
    '.koyyok..........kkk............',
    '..koyyok.......kkccckk..........',
    '..kdglllkkkkkkkccCCCcckkkkk.....',
    '.kkdlllllllllllcCCCCCcclgggkkk..',
    'korglwwwwwwwwwwwwwwwwwwwwllllgk.',
    'yyrglllllllllllllllllllllllggddk',
    'korgdggggggoooooooogggggggdddkk.',
    '.kkddddddoyyyyyyyOddddddkkkkk...',
    '...kkkkkkkkOOOOOOOkkkkkk........',
    '...........kkkkkkk..............',
    '................................',
    '................................',
    '................................',
    '................................',
    '................................',
    '................................',
    '................................',
    '................................',
    '................................',
    '...k..............kk............',
    '..kok............kcckk.kkkk.kk..',
    '.koyok.........kkcCCccklgggklgk.',
    '.koyyok......kkccCCCCccwwlllgddk',
    '.kooyyokkkkkkllcCCwwwwwllllgdkk.',
    '..kdgllllllllwwwwwlllllgggddk...',
    '..kdllllwwwwwllllloggggdkkkk....',
    '.kkglwwwlllllooooodddddk........',
    'korgllllgggooyyyyOkkkkk.........',
    'yyrgdgggdoyyyOOOOOk.............',
    'kordddddkkkOOkkkkk..............',
    '.kkkkkkk...kk...................',
    '................................',
    '................................',
    '................................',
    '..k.............................',
    '.kok............................',
    '.kook...........................',
    '.koyok..........................',
    '..kyyok.........................',
    '..koyyok........................',
    '.kkdglllk........k..............',
    'kordllllkkkkk..kkckk............',
    'yyrglwwwlllllkkccCcckk..........',
    'korgllllwwwwwllcCCCCcck.........',
    '.kkgdggglllllwwwwwCCCcckkkk.....',
    '..kdddddgggoolllllwwwwwlgggk....',
    '...kkkkkdoyyyooooolllllwwlllkk..',
    '........kkkOOyyyyOoggggllllglgk.',
    '...........kkOOOOOdddddgggddgddk',
    '.............kkkkkkkkkkdkkkkdkk.',
    '.......................k....k...',
    '................................',
    '................................',
    '................................',
    '........................',
    '........kkkkkkk.........',
    '......kkhhhhhhhkk.......',
    '.....khhGGGGGGGhhk......',
    '....khGGGyGGGGGGGhk.....',
    '...khGGGGGGGGGGGGGhk....',
    '..khGGGGGGGGGGGrrGGhk...',
    '..khhhhhhhhhhhhrRhhhk...',
    '..kdgdgdgdgdgdgdgdgdk...',
    '...kddkddkddkddkddkk....',
    '..kdkkdkkdkkdkkdkkdk....',
    '.kdkkdkkdkkdkkdkkdk.....',
    '..k..k..k..k..k..k......',
    '........................',
    '........................',
    '........................',
    '........................',
    '........................',
    '........kkkkkkk.........',
    '......kkhhhhhhhkk.......',
    '.....khhGGGGGGGhhk......',
    '....khGGGyGGGGGGGhk.....',
    '...khGGGGGGGGGGGGGhk....',
    '..khGGGGGGGGGGGrrGGhk...',
    '..khhhhhhhhhhhhrRhhhk...',
    '..kdgdgdgdgdgdgdgdgdk...',
    '...kdkkdkkdkkdkkdkkdk...',
    '....kdkkdkkdkkdkkdkkdk..',
    '.....k..k..k..k..k..k...',
    '........................',
    '........................',
    '........................',
    '.....kkkkkk.....',
    '...kkppppppkk...',
    '..kppmmmmmmppk..',
    '.kpmmwmmmmmmmpk.',
    '.kpmwmmmmmmmmpk.',
    'kpmmmmmmmmmmmmpk',
    'kpmmmPPPPPPmmmpk',
    'kpPPPyyPPyyPPPpk',
    '.kPPPPPPPPPPPPk.',
    '..kpkpkppkpkpk..',
    '..kpkpkppkpkpk..',
    '.kpkkpkkpkkpkpk.',
    '.kpkpkkpkkpkkpk.',
    '..kpk.kpk.kpkk..',
    '...k...k...k....',
    '................',
    '................',
    '................',
    '................',
    '.....kkkkkk.....',
    '...kkppppppkk...',
    '..kppmmmmmmppk..',
    '.kpmmwmmmmmmmpk.',
    '.kpmwmmmmmmmmpk.',
    'kpmmmmmmmmmmmmpk',
    'kpmmmPPPPPPmmmpk',
    'kpPPPyyPPyyPPPpk',
    '.kPPPPPPPPPPPPk.',
    '.kpkpkpkkpkpkpk.',
    '..kpkkpkkpkkpk..',
    '..kpkpkkkpkpk...',
    '...kpkkpkkpkpk..',
    '....kpkk..kpk...',
    '.....k.....k....',
    '................',
    '................',
    '................',
    '................',
    '................',
    '................',
    '.......kkkkkkk..',
    '.....kkdddddddk.',
    '....kddrrdkkkk..',
    '...kdgggggdk....',
    '..kdglllllgdk...',
    '..kglwwlllggk...',
    '.kdglllllllgdk..',
    '.kDDDDDDDDDDDk..',
    'kdgggggggggggdk.',
    'kdlllllllllllgdk',
    'kDDDDDDDDDDDDDDk',
    '.kkkkkkkkkkkkkk.',
    '................',
    '................',
    '................',
    '................',
    '.......kkkkkkk..',
    '.....kkdddddddk.',
    '....kddyydkkkk..',
    '...kdgggggdk....',
    '..kdglllllgdk...',
    '..kglwwlllggk...',
    '.kdglllllllgdk..',
    '.kDDDDDDDDDDDk..',
    'kdgggggggggggdk.',
    'kdlllllllllllgdk',
    'kDDDDDDDDDDDDDDk',
    '.kkkkkkkkkkkkkk.',
    '.kk.......kk..',
    'kllk.....kllk.',
    'klwlk...klwlk.',
    '.klwlkkklwlk..',
    '..klyyyyylk...',
    '..kyoooooyyk..',
    '.kyorrorrooyk.',
    '..kyoooooyyk..',
    '...kykykykk...',
    '..kykkykkyk...',
    '...k..k..k....',
    '..............',
    '..............',
    '..............',
    '..............',
    '...kkkkkkk....',
    '.kklyyyyylkk..',
    'kllyoooooyllk.',
    'klyorrorrooylk',
    '.klyoooooylkk.',
    '..kkykykykk...',
    '..kykkykkyk...',
    '...k..k..k....',
    '..............',
    '......kck.......',
    '......kck.......',
    '.....kceck......',
    '..k.kcCeCck.k...',
    '.kckkCCeCCkkck..',
    '..kcCCbeCCCck...',
    'kkkkCbbebbCkkkk.',
    'ccceeeeyeeeeccck',
    'kkkkCbbebbCkkkk.',
    '..kcCCbeCCCck...',
    '.kckkCCeCCkkck..',
    '..k.kcCeCck.k...',
    '.....kceck......',
    '......kck.......',
    '......kck.......',
    '.......k........',
    '................',
    '.......k........',
    '......kck.......',
    '.....kceck......',
    '....kcCeCck.....',
    '...kCCbeCCCk....',
    '..kkCbbebbCkk...',
    '.kceeeeweeeeck..',
    '..kkCbbebbCkk...',
    '...kCCbeCCCk....',
    '....kcCeCck.....',
    '.....kceck......',
    '......kck.......',
    '.......k........',
    '................',
    '................',
    '...........kkkkkkkkkk...........',
    '.........kkRRRRRRRRRRkk.........',
    '.......kkRRrrrrrrrrrrRRkkk......',
    '......kRRrrooooooooooorrRRkk....',
    '.....kRrroooyyyyyyyyyooorrkRk...',
    '....kRrooyyywwwwwwwwyyyoorrk....',
    '...kRroyywwwddddddddwwyyorrk....',
    '..kRroyywwdddrrrrrrdddwwyorrk...',
    '..kRroywwddrrrRRRRrrrddwwyoRk...',
    '.kRroywwddrrRRRkkRRRrrddwyorRk..',
    '.kRroywddrrRRkkkkkkRRrrddwyoRk..',
    '.kRroywddrRRkkwwkkkkRRrddwyoRk..',
    '.kRroywddrRRkkwkkkkkRRrddwyoRk..',
    '.kRroywddrRRkkkkkkkkRRrddwyoRk..',
    '.kRroywddrrRRkkkkkkRRrrddwyoRk..',
    '.kRroywwddrrRRRkkRRRrrddwwyoRk..',
    '..kRroywwddrrrRRRRrrrddwwyoRk...',
    '..kRroyywwdddrrrrrrdddwwyorrk...',
    '...kRroyywwwddddddddwwyyorrk....',
    '....kRrooyyywwwwwwwwyyyoorrk....',
    '.....kRrroooyyyyyyyyyooorrk.....',
    '....kkkRRrrooooooooooorrRRkk....',
    '...kddkkkRRrrrrrrrrrrRRkkkddk...',
    '..kdlldkkkkRRRRRRRRRRkkkkdlldkk.',
    '.kdllllddddddddddddddddddllllgdk',
    '.kdgggggggggggggggggggggggggggdk',
    '..kddddddddddddddddddddddddddkk.',
    '...kkkkkkkkkkkkkkkkkkkkkkkkkk...',
    '................................',
    '................................',
    '................................',
    '................................',
    '....kkkk....',
    '...kooook...',
    '..koyyyyok..',
    '.koywwwwyok.',
    '.koywcceyok.',
    '.koywcceyok.',
    '.koywwwwyok.',
    '.koyyyyyyok.',
    '..kooooook..',
    '...kOOOOk...',
    '....kkkk....',
    '............');
  { police "ordinateur" : 6 x 7 points par lettre, une rangee par octet }
  FontCh : String[58] = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,:!?-/'#39'()%+><=#'#144#212#210#183#128;
  FontB : Array[0..405] Of Byte = (
    63, 33, 33, 63, 33, 33, 33, 62, 34, 34, 63, 33, 33, 63, 63, 32, 32, 32, 32, 32, 63,
    62, 33, 33, 33, 33, 33, 62, 63, 32, 32, 62, 32, 32, 63, 63, 32, 32, 62, 32, 32, 32,
    63, 32, 32, 39, 33, 33, 63, 33, 33, 33, 63, 33, 33, 33, 30, 12, 12, 12, 12, 12, 30,
    1, 1, 1, 1, 33, 33, 63, 33, 34, 36, 60, 34, 33, 33, 32, 32, 32, 32, 32, 32, 63,
    63, 45, 45, 45, 33, 33, 33, 49, 41, 37, 35, 33, 33, 33, 63, 33, 33, 33, 33, 33, 63,
    63, 33, 33, 63, 32, 32, 32, 63, 33, 33, 33, 37, 34, 61, 63, 33, 33, 63, 34, 33, 33,
    63, 32, 32, 63, 1, 1, 63, 63, 12, 12, 12, 12, 12, 12, 33, 33, 33, 33, 33, 33, 63,
    33, 33, 33, 33, 18, 18, 12, 33, 33, 33, 45, 45, 45, 63, 33, 18, 12, 12, 18, 33, 33,
    33, 33, 18, 12, 12, 12, 12, 63, 1, 2, 12, 16, 32, 63, 63, 35, 37, 41, 49, 33, 63,
    12, 28, 12, 12, 12, 12, 30, 63, 1, 1, 63, 32, 32, 63, 63, 1, 1, 31, 1, 1, 63,
    33, 33, 33, 63, 1, 1, 1, 63, 32, 32, 63, 1, 1, 63, 63, 32, 32, 63, 33, 33, 63,
    63, 1, 1, 2, 4, 8, 8, 63, 33, 33, 63, 33, 33, 63, 63, 33, 33, 63, 1, 1, 63,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24, 24, 0, 0, 0, 0, 24, 8, 16,
    0, 24, 24, 0, 24, 24, 0, 12, 12, 12, 12, 12, 0, 12, 63, 1, 1, 15, 8, 0, 8,
    0, 0, 0, 30, 0, 0, 0, 1, 2, 2, 4, 8, 16, 32, 12, 12, 8, 0, 0, 0, 0,
    6, 8, 16, 16, 16, 8, 6, 24, 4, 2, 2, 2, 4, 24, 49, 50, 4, 8, 16, 35, 3,
    0, 12, 12, 63, 12, 12, 0, 16, 8, 4, 2, 4, 8, 16, 2, 4, 8, 16, 8, 4, 2,
    0, 0, 63, 0, 63, 0, 0, 0, 30, 30, 30, 30, 30, 0, 6, 63, 32, 62, 32, 32, 63,
    24, 63, 32, 62, 32, 32, 63, 30, 63, 32, 62, 32, 32, 63, 24, 63, 33, 63, 33, 33, 33,
    63, 32, 32, 32, 32, 63, 12);
{ ==================================================================== }
{ Carte : acces aux cases                                               }
{ ==================================================================== }

Function TileAt(C, R : LongInt) : LongInt;
Begin
  If (C < 0) Or (R < 0) Or (C >= MW) Or (R >= MH) Then TileAt := T_WALL
  Else TileAt := Map[R, C];
End;

Function SolidT(T : LongInt) : Boolean;
Begin
  SolidT := (T <> T_EMPTY) And (T <> T_EXIT);
End;

Function SolidAt(C, R : LongInt) : Boolean;
Begin
  SolidAt := SolidT(TileAt(C, R));
End;

Procedure SetT(C, R, T : LongInt);
Begin
  If (C >= 0) And (R >= 0) And (C < MW) And (R < MH) Then Map[R, C] := T;
End;

{ boite libre (coordonnees en points) }
Function BoxFree(X, Y, W, H : LongInt) : Boolean;
Var C, R, C1, C2, R1, R2 : LongInt;
Begin
  BoxFree := False;
  If (X < 0) Or (Y < 0) Then Exit;
  C1 := X Div TS; C2 := (X + W - 1) Div TS; R1 := Y Div TS; R2 := (Y + H - 1) Div TS;
  For R := R1 To R2 Do
    For C := C1 To C2 Do
      If SolidAt(C, R) Then Exit;
  BoxFree := True;
End;

{ une case de genre T touche la boite (avec une marge M) }
Function BoxTouch(X, Y, W, H, M, T : LongInt) : Boolean;
Var C, R, C1, C2, R1, R2 : LongInt;
Begin
  BoxTouch := True;
  X := X - M; Y := Y - M; W := W + 2 * M; H := H + 2 * M;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  C1 := X Div TS; C2 := (X + W - 1) Div TS; R1 := Y Div TS; R2 := (Y + H - 1) Div TS;
  For R := R1 To R2 Do
    For C := C1 To C2 Do
      If TileAt(C, R) = T Then Exit;
  BoxTouch := False;
End;

{ ==================================================================== }
{ Fabrication d'une region                                              }
{ ==================================================================== }

Var
  Res : Array[0..MaxMH - 1, 0..MaxMW - 1] Of Byte;     { cases a garder libres }
  HR, HRRow : Array[0..MaxCY - 1, 0..MaxCX - 1] Of LongInt;   { passage vers la droite }
  VD, VDCol : Array[0..MaxCY - 1, 0..MaxCX - 1] Of LongInt;   { passage vers le bas }
  FillL, FillR : Array[0..MaxCY - 1, 0..MaxCX - 1] Of LongInt;
  LastCX, LastCY, ExitX, ExitY, FirstCX, FirstCY : LongInt;

Procedure Fill(C1, R1, C2, R2, T : LongInt);
Var C, R : LongInt;
Begin
  For R := R1 To R2 Do
    For C := C1 To C2 Do SetT(C, R, T);
End;

Procedure Reserve(C1, R1, C2, R2 : LongInt);
Var C, R : LongInt;
Begin
  For R := MaxI(R1, 0) To MinI(R2, MH - 1) Do
    For C := MaxI(C1, 0) To MinI(C2, MW - 1) Do Res[R, C] := 1;
End;

Function FreeZone(C1, R1, C2, R2 : LongInt) : Boolean;
Var C, R : LongInt;
Begin
  FreeZone := False;
  If (C1 < 0) Or (R1 < 0) Or (C2 >= MW) Or (R2 >= MH) Then Exit;
  For R := R1 To R2 Do
    For C := C1 To C2 Do
      If (Res[R, C] <> 0) Or (Map[R, C] <> T_EMPTY) Then Exit;
  FreeZone := True;
End;

{ colonnes c1..c2 de la salle (cx, cy) utilisables pour un trou : ni
  le mur d'un conduit d'avion, ni la sortie }
Function HoleOK(CX, CY, C1, C2 : LongInt) : Boolean;
Var X0 : LongInt;
Begin
  X0 := CX * CWd;
  HoleOK := False;
  If (C1 < X0 + 1) Or (C2 > X0 + 14) Then Exit;
  If (FillL[CY, CX] <> 0) And (C1 <= X0 + 3) Then Exit;
  If (FillR[CY, CX] <> 0) And (C2 >= X0 + 12) Then Exit;
  If (CX = LastCX) And (CY = LastCY) And (C2 >= X0 + 9) Then Exit;
  If (CX = FirstCX) And (CY = FirstCY) And (C1 <= X0 + 3) Then Exit;
  HoleOK := True;
End;

{ ---- personnages ---- }

Procedure ClearEnt(I : LongInt);
Begin
  EK[I] := 0; EX[I] := 0; EY[I] := 0; EVX[I] := 0; EVY[I] := 0; EHP[I] := 0; ET[I] := 0;
  EA[I] := 0; EB[I] := 0; EW[I] := 0; EH[I] := 0; EDir[I] := 1; EFl[I] := 0;
End;

Function FreeEnt(Fx : Boolean) : LongInt;
Var I : LongInt;
Begin
  FreeEnt := -1;
  { les effets prennent les dernieres places, les ennemis les premieres }
  If Fx Then
  Begin
    For I := MaxE - 1 DownTo 0 Do
      If EK[I] = 0 Then
      Begin
        FreeEnt := I;
        Exit;
      End;
  End
  Else
    For I := 0 To MaxE - 1 Do
      If EK[I] = 0 Then
      Begin
        FreeEnt := I;
        Exit;
      End;
End;

Procedure EntSize(K : LongInt; Var W, H : LongInt);
Begin
  Case K Of
    EK_CRAWL : Begin W := 22; H := 12; End;
    EK_FLOAT : Begin W := 14; H := 14; End;
    EK_TURRET : Begin W := 14; H := 11; End;
    EK_SWARM : Begin W := 12; H := 8; End;
    EK_MINE : Begin W := 12; H := 12; End;
    EK_SENT : Begin W := 30; H := 26; End;
    EK_BOSS : Begin W := 56; H := 56; End;
    EK_SHOT : Begin W := 6; H := 6; End;
    EK_CAPS : Begin W := 10; H := 10; End;
  Else
    Begin W := 4; H := 4; End;
  End;
End;

Function EntHP(K : LongInt) : LongInt;
Begin
  Case K Of
    EK_CRAWL : EntHP := 2 + CurReg Div 6;
    EK_FLOAT : EntHP := 2 + CurReg Div 8;
    EK_TURRET : EntHP := 3 + CurReg Div 5;
    EK_SWARM : EntHP := 1;
    EK_MINE : EntHP := 3;
    EK_SENT : EntHP := 14 + CurReg;
    EK_BOSS : EntHP := 160;
  Else
    EntHP := 1;
  End;
End;

{ nouveau personnage : (X, Y) = coin haut gauche, en points }
Function NewEnt(K, X, Y : LongInt) : LongInt;
Var I, W, H : LongInt;
Begin
  I := FreeEnt(K >= EK_SHOT);
  NewEnt := I;
  If I < 0 Then Exit;
  ClearEnt(I);
  EntSize(K, W, H);
  EK[I] := K; EX[I] := X * FX; EY[I] := Y * FX; EW[I] := W; EH[I] := H; EHP[I] := EntHP(K);
  EA[I] := Y * FX;
End;

{ personnage pose sur le sol de la colonne C (salle de rangees y0..y0+11) }
Function FloorRowAt(C, Y0 : LongInt) : LongInt;
Var R : LongInt;
Begin
  FloorRowAt := -1;
  For R := Y0 + 10 DownTo Y0 + 1 Do
    If (TileAt(C, R) = T_EMPTY) And (TileAt(C + 1, R) = T_EMPTY) And SolidAt(C, R + 1) And SolidAt(C + 1, R + 1) Then
    Begin
      If (TileAt(C, R - 1) = T_EMPTY) And (TileAt(C + 1, R - 1) = T_EMPTY) Then
      Begin
        FloorRowAt := R;
        Exit;
      End;
    End;
End;

Function PlaceEnemy(K, CX, CY : LongInt) : Boolean;
Var Try, C, R, X0, Y0, I, W, H, X, Y : LongInt;
Begin
  PlaceEnemy := False;
  X0 := CX * CWd; Y0 := CY * CHt;
  EntSize(K, W, H);
  For Try := 1 To 30 Do
  Begin
    C := X0 + 2 + GRnd(11);
    If (K = EK_CRAWL) Or (K = EK_TURRET) Or (K = EK_SENT) Or (K = EK_CAPS) Then
    Begin
      R := FloorRowAt(C, Y0);
      If (R > 0) And (TileAt(C, R + 1) <> T_ACID) Then
      Begin
        X := C * TS + 16 - W Div 2; Y := (R + 1) * TS - H;
        { tourelle au plafond, une fois sur trois }
        If (K = EK_TURRET) And (GRnd(3) = 0) Then
          For R := Y0 + 1 To Y0 + 6 Do
            If SolidAt(C, R - 1) And SolidAt(C + 1, R - 1) And (TileAt(C, R) = T_EMPTY) And
               (TileAt(C + 1, R) = T_EMPTY) And (TileAt(C, R + 1) = T_EMPTY) Then
            Begin
              Y := R * TS;
              I := NewEnt(K, X, Y);
              If I >= 0 Then EB[I] := 1;
              PlaceEnemy := I >= 0;
              Exit;
            End;
        If (Abs(X - StartX) > 140) Or (Abs(Y - StartY) > 100) Then
        Begin
          I := NewEnt(K, X, Y);
          PlaceEnemy := I >= 0;
          Exit;
        End;
      End;
    End
    Else
    Begin
      R := Y0 + 2 + GRnd(7);
      If (TileAt(C, R) = T_EMPTY) And (TileAt(C + 1, R) = T_EMPTY) And (TileAt(C, R + 1) = T_EMPTY) And
         (TileAt(C + 1, R + 1) = T_EMPTY) And (TileAt(C, R - 1) = T_EMPTY) Then
      Begin
        X := C * TS + 16 - W Div 2; Y := R * TS + 16 - H Div 2;
        If (Abs(X - StartX) > 160) Or (Abs(Y - StartY) > 120) Then
        Begin
          I := NewEnt(K, X, Y);
          PlaceEnemy := I >= 0;
          Exit;
        End;
      End;
    End;
  End;
End;

Function KindOf(Ch : Char) : LongInt;
Begin
  Case Ch Of
    'c' : KindOf := EK_CRAWL;
    'f' : KindOf := EK_FLOAT;
    't' : KindOf := EK_TURRET;
    's' : KindOf := EK_SWARM;
    'm' : KindOf := EK_MINE;
  Else
    KindOf := EK_FLOAT;
  End;
End;

{ obstacles d'une salle du chemin }
Procedure RoomFeatures(CX, CY : LongInt);
Var X0, Y0, N, K, C, R, W, H, Try : LongInt;
Begin
  X0 := CX * CWd; Y0 := CY * CHt;
  { piliers }
  N := GRnd(3);
  For K := 1 To N Do
    For Try := 1 To 8 Do
    Begin
      C := X0 + 2 + GRnd(11); W := 1 + GRnd(2); H := 1 + GRnd(3);
      If FreeZone(C - 1, Y0 + 11 - H - 2, C + W, Y0 + 10) Then
      Begin
        Fill(C, Y0 + 11 - H, C + W - 1, Y0 + 10, T_WALL2);
        Break;
      End;
    End;
  { stalactites }
  N := GRnd(3);
  For K := 1 To N Do
    For Try := 1 To 8 Do
    Begin
      C := X0 + 2 + GRnd(11); W := 1 + GRnd(2); H := 1 + GRnd(3);
      If FreeZone(C - 1, Y0 + 1, C + W, Y0 + H + 1) And FreeZone(C, Y0 + 8, C + W - 1, Y0 + 10) Then
      Begin
        Fill(C, Y0 + 1, C + W - 1, Y0 + H, T_WALL2);
        Break;
      End;
    End;
  { plate-forme suspendue }
  If GRnd(100) < 40 Then
    For Try := 1 To 8 Do
    Begin
      C := X0 + 2 + GRnd(9); R := Y0 + 4 + GRnd(3); W := 3 + GRnd(2);
      If FreeZone(C - 1, R - 2, C + W, R + 1) Then
      Begin
        Fill(C, R, C + W - 1, R, T_PLAT);
        Break;
      End;
    End;
  { acide (ou magma) dans le sol }
  If GRnd(100) < RegAcid[CurReg] Then
    For Try := 1 To 8 Do
    Begin
      C := X0 + 3 + GRnd(9); W := 2 + GRnd(2);
      If FreeZone(C - 1, Y0 + 7, C + W, Y0 + 10) Then
      Begin
        Fill(C, Y0 + 11, C + W - 1, Y0 + 11, T_ACID);
        Reserve(C - 1, Y0 + 7, C + W, Y0 + 10);
        Break;
      End;
    End;
End;

{ trou vertical : choix de la colonne dans [A, B] (3 ou 2 de large) }
Function PickHole(CX, CYa, CYb, A, B, Wd : LongInt) : LongInt;
Var Try, C : LongInt;
Begin
  PickHole := -1;
  For Try := 1 To 24 Do
  Begin
    C := CX * CWd + A + GRnd(B - A + 1);
    If HoleOK(CX, CYa, C - 1, C + Wd) And HoleOK(CX, CYb, C - 1, C + Wd) Then
    Begin
      PickHole := C;
      Exit;
    End;
  End;
  { a defaut : la premiere colonne qui convient }
  For C := CX * CWd + 2 To CX * CWd + 11 Do
    If HoleOK(CX, CYa, C - 1, C + Wd) And HoleOK(CX, CYb, C - 1, C + Wd) Then
    Begin
      PickHole := C;
      Exit;
    End;
End;

{ passage vertical entre (cx, cy) et (cx, cy + 1) : T = 1 chute (vers le bas),
  2 puits a corniches (on monte du bas), 3 puits d'avion }
Procedure MakeVert(CX, CY, T : LongInt);
Var Hc, YL, X0, Right, K : LongInt;
Begin
  X0 := CX * CWd; YL := (CY + 1) * CHt;
  VD[CY, CX] := T;
  If T = 1 Then
  Begin
    Hc := PickHole(CX, CY, CY + 1, 3, 10, 3);
    If Hc < 0 Then Hc := X0 + 6;
    VDCol[CY, CX] := Hc;
    Reserve(Hc - 1, YL - 11, Hc + 3, YL + 10);
  End
  Else If T = 2 Then
  Begin
    Right := GRnd(2);
    Hc := -1;
    For K := 1 To 2 Do
      If Hc < 0 Then
      Begin
        If Right = 1 Then Hc := PickHole(CX, CY, CY + 1, 2, 5, 9)
        Else
        Begin
          Hc := PickHole(CX, CY, CY + 1, 9, 11, 3);
          If (Hc >= 0) And Not HoleOK(CX, CY + 1, Hc - 8, Hc + 3) Then Hc := -1;
        End;
        If Hc < 0 Then Right := 1 - Right;
      End;
    If Hc < 0 Then
    Begin
      { pas de place pour les corniches : puits d'avion }
      MakeVert(CX, CY, 3);
      Exit;
    End;
    If Right = 1 Then Reserve(Hc - 1, YL + 1, Hc + 9, YL + 10) Else Reserve(Hc - 8, YL + 1, Hc + 3, YL + 10);
    Reserve(Hc - 1, YL - 4, Hc + 3, YL - 2);
    VDCol[CY, CX] := Hc + 1000 * Right;
  End
  Else
  Begin
    Hc := PickHole(CX, CY, CY + 1, 3, 10, 2);
    If Hc < 0 Then Hc := X0 + 6;
    VDCol[CY, CX] := Hc;
    Reserve(Hc - 2, YL + 1, Hc + 3, YL + 10);
    Reserve(Hc - 2, YL - 4, Hc + 3, YL - 2);
  End;
End;

Procedure CarveVert(CX, CY : LongInt);
Var Hc, YL, X0, Right, T : LongInt;
Begin
  T := VD[CY, CX];
  If T = 0 Then Exit;
  X0 := CX * CWd; YL := (CY + 1) * CHt;
  Hc := VDCol[CY, CX]; Right := 0;
  If Hc >= 1000 Then
  Begin
    Right := 1;
    Hc := Hc - 1000;
  End;
  If T = 1 Then Fill(Hc, YL - 1, Hc + 2, YL, T_EMPTY)
  Else If T = 2 Then
  Begin
    Fill(Hc, YL - 1, Hc + 2, YL, T_EMPTY);
    Fill(Hc - 1, YL + 3, Hc + 3, YL + 3, T_PLAT);
    If Right = 1 Then Fill(Hc + 5, YL + 7, Hc + 8, YL + 7, T_PLAT)
    Else Fill(Hc - 8, YL + 7, Hc - 5, YL + 7, T_PLAT);
    Fill(Hc, YL + 1, Hc + 2, YL + 2, T_EMPTY);
  End
  Else
  Begin
    Fill(X0 + 1, YL + 1, X0 + 14, YL + 3, T_WALL);
    Fill(Hc, YL - 1, Hc + 1, YL + 3, T_EMPTY);
  End;
End;

{ passage vers la droite depuis (cx, cy) }
Procedure CarveHor(CX, CY : LongInt);
Var X0, Y0, R : LongInt;
Begin
  X0 := CX * CWd; Y0 := CY * CHt;
  Case HR[CY, CX] Of
    1 : Fill(X0 + 15, Y0 + 8, X0 + 16, Y0 + 10, T_EMPTY);
    3 :
      Begin
        Fill(X0 + 15, Y0 + 8, X0 + 15, Y0 + 10, T_FRAG);
        Fill(X0 + 16, Y0 + 8, X0 + 16, Y0 + 10, T_EMPTY);
      End;
    2 :
      Begin
        R := HRRow[CY, CX];
        Fill(X0 + 13, R, X0 + 18, R, T_EMPTY);
      End;
  End;
End;

Procedure GenRegion(R : LongInt);
Var I, J, CX, CY, Dir, LastV, Ok, T, X0, Y0, K, N, Try, C, X, Y : LongInt; S : String[8];
Begin
  CurReg := R;
  Seed := RegSeed[R];
  NCX := RegNCX[R]; NCY := RegNCY[R];
  MW := NCX * CWd; MH := NCY * CHt;
  For I := 0 To MaxMH - 1 Do
    For J := 0 To MaxMW - 1 Do
    Begin
      Map[I, J] := T_WALL; Res[I, J] := 0;
    End;
  For I := 0 To MaxCY - 1 Do
    For J := 0 To MaxCX - 1 Do
    Begin
      CellOn[I, J] := 0; HR[I, J] := 0; HRRow[I, J] := 0; VD[I, J] := 0; VDCol[I, J] := 0;
      FillL[I, J] := 0; FillR[I, J] := 0;
    End;
  For I := 0 To MaxE - 1 Do ClearEnt(I);
  { ---- chemin des salles ---- }
  CY := GRnd(NCY); CX := 0; PathN := 0; LastV := 0;
  PathCX[0] := 0; PathCY[0] := CY; PathN := 1; CellOn[CY, 0] := 1;
  While (CX < NCX - 1) And (PathN < 95) Do
  Begin
    Ok := 0;
    If (GRnd(100) < RegVert[R]) And (LastV < 2) And (CX > 0) Then
    Begin
      If GRnd(2) = 0 Then Dir := -1 Else Dir := 1;
      For K := 1 To 2 Do
      Begin
        If (Ok = 0) And (CY + Dir >= 0) And (CY + Dir < NCY) Then
          If CellOn[CY + Dir, CX] = 0 Then
          Begin
            If Dir = 1 Then VD[CY, CX] := 1 Else VD[CY - 1, CX] := 2 + Ord(GRnd(100) < 45 + RegNarrow[R]);
            CY := CY + Dir; Ok := 1; Inc(LastV);
          End;
        Dir := -Dir;
      End;
    End;
    If Ok = 0 Then
    Begin
      T := GRnd(100);
      If (T < RegNarrow[R]) And (PathN > 1) Then
      Begin
        HR[CY, CX] := 2;
        HRRow[CY, CX] := CY * CHt + 5 + GRnd(6);
        FillR[CY, CX] := 1; FillL[CY, CX + 1] := 1;
      End
      Else If (T < RegNarrow[R] + RegFrag[R]) And (PathN > 1) Then HR[CY, CX] := 3
      Else HR[CY, CX] := 1;
      Inc(CX); LastV := 0;
    End;
    CellOn[CY, CX] := 1;
    PathCX[PathN] := CX; PathCY[PathN] := CY;
    Inc(PathN);
  End;
  FirstCX := PathCX[0]; FirstCY := PathCY[0];
  LastCX := PathCX[PathN - 1]; LastCY := PathCY[PathN - 1];
  { ---- salles annexes (au-dessus ou au-dessous d'une salle du chemin) ---- }
  For I := 1 To PathN - 2 Do
    If GRnd(100) < 35 Then
    Begin
      CX := PathCX[I]; CY := PathCY[I];
      If GRnd(2) = 0 Then Dir := -1 Else Dir := 1;
      For K := 1 To 2 Do
      Begin
        If (CY + Dir >= 0) And (CY + Dir < NCY) Then
          If (CellOn[CY + Dir, CX] = 0) And ((Dir = 1) And (VD[CY, CX] = 0) Or (Dir = -1) And (VD[CY - 1, CX] = 0)) Then
          Begin
            CellOn[CY + Dir, CX] := 2;
            If Dir = 1 Then VD[CY, CX] := 2 Else VD[CY - 1, CX] := 2;
            Dir := 0;
          End;
        If Dir = 0 Then Break;
        Dir := -Dir;
      End;
    End;
  { ---- interieurs ---- }
  For CY := 0 To NCY - 1 Do
    For CX := 0 To NCX - 1 Do
      If CellOn[CY, CX] <> 0 Then
        Fill(CX * CWd + 1, CY * CHt + 1, CX * CWd + 14, CY * CHt + 10, T_EMPTY);
  { murs des conduits d'avion }
  For CY := 0 To NCY - 1 Do
    For CX := 0 To NCX - 1 Do
      If HR[CY, CX] = 2 Then
        Fill(CX * CWd + 13, CY * CHt + 1, CX * CWd + 18, CY * CHt + 10, T_WALL);
  { ---- depart et sortie ---- }
  X0 := FirstCX * CWd; Y0 := FirstCY * CHt;
  StartX := (X0 + 3) * TS; StartY := (Y0 + 11) * TS;
  Reserve(X0 + 1, Y0 + 1, X0 + 5, Y0 + 10);
  X0 := LastCX * CWd; Y0 := LastCY * CHt;
  Reserve(X0 + 9, Y0 + 1, X0 + 14, Y0 + 10);
  { ---- zones des passages ---- }
  For CY := 0 To NCY - 1 Do
    For CX := 0 To NCX - 1 Do
      If HR[CY, CX] <> 0 Then
      Begin
        X0 := CX * CWd; Y0 := CY * CHt;
        If HR[CY, CX] = 2 Then Reserve(X0 + 11, HRRow[CY, CX] - 1, X0 + 20, HRRow[CY, CX] + 1)
        Else Reserve(X0 + 11, Y0 + 6, X0 + 20, Y0 + 10);
      End;
  For CY := 0 To NCY - 1 Do
    For CX := 0 To NCX - 1 Do
      If VD[CY, CX] <> 0 Then MakeVert(CX, CY, VD[CY, CX]);
  { ---- obstacles ---- }
  For I := 1 To PathN - 1 Do RoomFeatures(PathCX[I], PathCY[I]);
  { ---- passages ---- }
  For CY := 0 To NCY - 1 Do
    For CX := 0 To NCX - 1 Do CarveVert(CX, CY);
  For CY := 0 To NCY - 1 Do
    For CX := 0 To NCX - 1 Do CarveHor(CX, CY);
  { ---- sortie (ou champ de force du Gardien) ---- }
  X0 := LastCX * CWd; Y0 := LastCY * CHt;
  ExitX := X0 + 12; ExitY := Y0 + 8;
  If R = NReg Then Fill(ExitX, ExitY, ExitX + 1, ExitY + 2, T_FIELD)
  Else Fill(ExitX, ExitY, ExitX + 1, ExitY + 2, T_EXIT);
  Fill(ExitX - 1, Y0 + 11, ExitX + 2, Y0 + 11, T_WALL);
  { ---- ennemis ---- }
  S := RegEn[R];
  For I := 1 To PathN - 1 Do
  Begin
    N := RegDens[R] + GRnd(2);
    If I = 1 Then N := MaxI(1, N - 1);
    For K := 1 To N Do Dummy0 := Ord(PlaceEnemy(KindOf(S[1 + GRnd(Length(S))]), PathCX[I], PathCY[I]));
  End;
  { annexes : capsule d'energie ou Sentinelle }
  For CY := 0 To NCY - 1 Do
    For CX := 0 To NCX - 1 Do
      If CellOn[CY, CX] = 2 Then
      Begin
        If (GRnd(100) < 55) Or (R = 1) Then
        Begin
          Dummy0 := Ord(PlaceEnemy(EK_CAPS, CX, CY));
          If GRnd(2) = 0 Then Dummy0 := Ord(PlaceEnemy(EK_CAPS, CX, CY));
        End
        Else Dummy0 := Ord(PlaceEnemy(EK_SENT, CX, CY));
        Dummy0 := Ord(PlaceEnemy(KindOf(S[1 + GRnd(Length(S))]), CX, CY));
      End;
  { gardien de la sortie }
  X0 := LastCX * CWd; Y0 := LastCY * CHt;
  If R = NReg Then
  Begin
    I := NewEnt(EK_BOSS, (X0 + 6) * TS, (Y0 + 2) * TS);
    BossOn := 1;
  End
  Else If R > 1 Then
  Begin
    I := NewEnt(EK_SENT, (X0 + 9) * TS - 15, (Y0 + 11) * TS - 26);
    If (I >= 0) And Not BoxFree(EX[I] Div FX, EY[I] Div FX, 30, 26) Then ClearEnt(I);
  End;
  { capsule a mi-chemin, pour les longues regions }
  If PathN > 8 Then Dummy0 := Ord(PlaceEnemy(EK_CAPS, PathCX[PathN Div 2], PathCY[PathN Div 2]));
  FragN := 0;
End;

{ ==================================================================== }
{ Le vehicule ZX-1                                                      }
{ ==================================================================== }

Function PWd : LongInt;
Begin
  If PMode = M_JET Then PWd := JetW Else PWd := RobW;
End;

Function PHt : LongInt;
Begin
  If PMode = M_JET Then PHt := JetH Else PHt := RobH;
End;

{ centre du vehicule (points) }
Function PCX : LongInt;
Begin
  PCX := PX Div FX + PWd Div 2;
End;

Function PCY : LongInt;
Begin
  PCY := PY Div FX + PHt Div 2;
End;

{ deplacement de la boite sur X (1/16 de point) ; False : un mur arrete }
Function MoveX(D : LongInt) : Boolean;
Var Np, X0, X1, Sp : LongInt;
Begin
  MoveX := True;
  Np := PX + D;
  If Np < 0 Then Np := 0;
  X0 := PX Div FX; X1 := Np Div FX;
  Sp := Sgn(X1 - X0);
  While X0 <> X1 Do
  Begin
    If Not BoxFree(X0 + Sp, PY Div FX, PWd, PHt) Then
    Begin
      If Sp > 0 Then PX := X0 * FX + FX - 1 Else PX := X0 * FX;
      MoveX := False;
      Exit;
    End;
    X0 := X0 + Sp;
  End;
  PX := Np;
End;

Function MoveY(D : LongInt) : Boolean;
Var Np, Y0, Y1, Sp : LongInt;
Begin
  MoveY := True;
  Np := PY + D;
  If Np < 0 Then Np := 0;
  Y0 := PY Div FX; Y1 := Np Div FX;
  Sp := Sgn(Y1 - Y0);
  While Y0 <> Y1 Do
  Begin
    If Not BoxFree(PX Div FX, Y0 + Sp, PWd, PHt) Then
    Begin
      If Sp > 0 Then PY := Y0 * FX + FX - 1 Else PY := Y0 * FX;
      MoveY := False;
      Exit;
    End;
    Y0 := Y0 + Sp;
  End;
  PY := Np;
End;

{ l'avion glisse dans un passage etroit : s'il est arrete de peu, il se
  decale d'un point vers l'ouverture }
Procedure Nudge(Horiz : Boolean; Sp : LongInt);
Var X, Y, D : LongInt;
Begin
  X := PX Div FX; Y := PY Div FX;
  For D := 1 To 7 Do
    If Horiz Then
    Begin
      If BoxFree(X + Sp, Y - D, JetW, JetH) And BoxFree(X, Y - 1, JetW, JetH) Then
      Begin
        PY := PY - FX;
        Exit;
      End;
      If BoxFree(X + Sp, Y + D, JetW, JetH) And BoxFree(X, Y + 1, JetW, JetH) Then
      Begin
        PY := PY + FX;
        Exit;
      End;
    End
    Else
    Begin
      If BoxFree(X - D, Y + Sp, JetW, JetH) And BoxFree(X - 1, Y, JetW, JetH) Then
      Begin
        PX := PX - FX;
        Exit;
      End;
      If BoxFree(X + D, Y + Sp, JetW, JetH) And BoxFree(X + 1, Y, JetW, JetH) Then
      Begin
        PX := PX + FX;
        Exit;
      End;
    End;
End;

Function OnGround : Boolean;
Begin
  OnGround := Not BoxFree(PX Div FX, PY Div FX + 1, PWd, PHt);
End;

Procedure Explode(X, Y, Big : LongInt); Forward;

Procedure Hurt(N : LongInt);
Begin
  If (ShieldT > 0) Or (InvT > 0) Or (St <> ST_PLAY) Then Exit;
  If PMode = M_JET Then N := (N * 3 + 1) Div 2;
  InvT := 36;
  Snd(SND_HURT);
  Rumble(RB_HURT);
  If Cheat <> 0 Then Exit;
  Energy := Energy - N;
  If Energy <= 0 Then
  Begin
    Energy := 0;
    St := ST_DYING; StT := 0;
    PMode := M_DEAD;
    Explode(PCX, PCY, 2);
    Snd(SND_BIGBOOM);
    Rumble(RB_DIE);
  End;
End;

Procedure AddEnergy(N : LongInt);
Begin
  Energy := MinI(EnMax, Energy + N);
End;

{ transformation robot -> avion ou avion -> robot }
Procedure Transform;
Var Cx, Bot, Dx, Dy, Nx, Ny, K : LongInt; Found : Boolean;
Begin
  If (TransT > 0) Or (St <> ST_PLAY) Then Exit;
  If PMode = M_ROBOT Then
  Begin
    Nx := PCX - JetW Div 2; Ny := PY Div FX + RobH - JetH - 6;
    If Not BoxFree(Nx, Ny, JetW, JetH) Then Ny := PY Div FX + (RobH - JetH) Div 2;
    If Not BoxFree(Nx, Ny, JetW, JetH) Then
    Begin
      Nx := PX Div FX; Ny := PY Div FX + RobH - JetH - 1;
      If Not BoxFree(Nx, Ny, JetW, JetH) Then
      Begin
        Snd(SND_DENY);
        Exit;
      End;
    End;
    PMode := M_JET; PX := Nx * FX; PY := Ny * FX;
    Hx := PFace; Hy := 0; JetSpd := 0; PVX := 0; PVY := 0;
    TransT := 9; TransTo := M_JET;
    Snd(SND_TRANS);
    Rumble(RB_TRANS);
  End
  Else If PMode = M_JET Then
  Begin
    Cx := PCX; Bot := PY Div FX + JetH;
    Found := False;
    For K := 0 To 24 Do
      If Not Found Then
      Begin
        Dy := (K Div 5) * 4; Dx := ((K Mod 5) - 2) * 4;
        If (K Div 5) Mod 2 = 1 Then Dy := -Dy;
        Nx := Cx - RobW Div 2 + Dx; Ny := Bot - RobH + Dy + 2;
        If (Nx >= 0) And (Ny >= 0) And BoxFree(Nx, Ny, RobW, RobH) Then Found := True;
      End;
    If Not Found Then
    Begin
      Snd(SND_DENY);
      Exit;
    End;
    PMode := M_ROBOT; PX := Nx * FX; PY := Ny * FX;
    If Hx <> 0 Then PFace := Hx;
    PVX := 0; PVY := 0; JetSpd := 0;
    TransT := 9; TransTo := M_ROBOT;
    Snd(SND_TRANSB);
    Rumble(RB_TRANS);
  End;
End;

{ ==================================================================== }
{ Effets, ennemis detruits                                             }
{ ==================================================================== }

Procedure Explode(X, Y, Big : LongInt);
Var I, K, N, A, V : LongInt;
Begin
  I := NewEnt(EK_BOOM, X, Y);
  If I >= 0 Then
  Begin
    EA[I] := Big;
    EX[I] := X * FX; EY[I] := Y * FX;
  End;
  N := 6 + Big * 8;
  For K := 1 To N Do
  Begin
    I := NewEnt(EK_SPARK, X, Y);
    If I >= 0 Then
    Begin
      A := CRnd(256); V := 16 + CRnd(24 + Big * 16);
      EVX[I] := CosA(A) * V Div 256; EVY[I] := SinA(A) * V Div 256 - 12;
      EX[I] := X * FX; EY[I] := Y * FX;
      ET[I] := 14 + CRnd(14 + Big * 10);
      EA[I] := CRnd(4);
    End;
  End;
End;

Procedure KillEnt(I : LongInt);
Var K, Cx, Cy, P, E : LongInt;
Begin
  K := EK[I];
  Cx := EX[I] Div FX + EW[I] Div 2; Cy := EY[I] Div FX + EH[I] Div 2;
  P := 0; E := 0;
  Case K Of
    EK_CRAWL : Begin P := 50; E := 2; End;
    EK_FLOAT : Begin P := 80; E := 3; End;
    EK_TURRET : Begin P := 120; E := 3; End;
    EK_SWARM : Begin P := 40; E := 1; End;
    EK_MINE : Begin P := 60; E := 2; End;
    EK_SENT : Begin P := 500; E := 20; End;
    EK_BOSS : Begin P := 10000; E := 60; End;
  End;
  Score := Score + P;
  Inc(Kills);
  ClearEnt(I);
  If K = EK_SENT Then
  Begin
    EnMax := MinI(500, EnMax + 10);
    Explode(Cx, Cy, 1);
    Snd(SND_ENMAX);
    Rumble(RB_BOOM);
  End
  Else If K = EK_BOSS Then
  Begin
    EnMax := MinI(500, EnMax + 20);
    Explode(Cx, Cy, 2);
    Explode(Cx - 20, Cy - 14, 1);
    Explode(Cx + 18, Cy + 12, 1);
    BossOn := 0;
    { le champ de force s'eteint : la sortie s'ouvre }
    For P := 0 To MH - 1 Do
      For K := 0 To MW - 1 Do
        If Map[P, K] = T_FIELD Then Map[P, K] := T_EXIT;
    Snd(SND_BIGBOOM);
    Rumble(RB_DIE);
  End
  Else
  Begin
    Explode(Cx, Cy, 0);
    Snd(SND_BOOM);
  End;
  AddEnergy(E);
End;

{ porte fragile : toute la colonne de blocs fragiles tombe }
Procedure BreakFrag(C, R : LongInt);
Var R1, R2, Y : LongInt;
Begin
  R1 := R; R2 := R;
  While TileAt(C, R1 - 1) = T_FRAG Do Dec(R1);
  While TileAt(C, R2 + 1) = T_FRAG Do Inc(R2);
  For Y := R1 To R2 Do
  Begin
    SetT(C, Y, T_EMPTY);
    Explode(C * TS + 8, Y * TS + 8, 0);
  End;
  Inc(FragN);
  Score := Score + 30;
  Snd(SND_FRAG);
End;

{ ==================================================================== }
{ Laser                                                                 }
{ ==================================================================== }

Function LineClear(X1, Y1, X2, Y2 : LongInt) : Boolean;
Var N, K, D : LongInt;
Begin
  LineClear := False;
  D := Dist(X2 - X1, Y2 - Y1);
  N := D Div 4 + 1;
  For K := 1 To N Do
    If SolidAt((X1 + (X2 - X1) * K Div N) Div TS, (Y1 + (Y2 - Y1) * K Div N) Div TS) Then
      If (K < N) Or SolidAt(X2 Div TS, Y2 Div TS) Then Exit;
  LineClear := True;
End;

Function IsFoe(K : LongInt) : Boolean;
Begin
  IsFoe := (K >= EK_CRAWL) And (K <= EK_BOSS);
End;

Procedure AddBeam(X1, Y1, X2, Y2, K : LongInt);
Begin
  If BeamN >= 8 Then Exit;
  BeamX1[BeamN] := X1; BeamY1[BeamN] := Y1; BeamX2[BeamN] := X2; BeamY2[BeamN] := Y2; BeamK[BeamN] := K;
  Inc(BeamN);
End;

Procedure HitFoe(I : LongInt);
Begin
  Dec(EHP[I]);
  EFl[I] := 3;                         { eclair blanc a l'image }
  If EHP[I] <= 0 Then KillEnt(I) Else Snd(SND_HIT);
End;

{ rayon droit depuis (X, Y) dans la direction (Dx, Dy) ; s'arrete sur le
  premier ennemi ou le premier mur }
Procedure StraightBeam(X, Y, Dx, Dy, Kd : LongInt);
Var K, Bx, By, I, Ln, Hit : LongInt;
Begin
  Ln := FireRange;
  If (Dx <> 0) And (Dy <> 0) Then Ln := Ln * 3 Div 4;
  Bx := X; By := Y; Hit := -1;
  K := 0;
  While K < Ln Do
  Begin
    K := K + 3;
    Bx := X + Dx * K; By := Y + Dy * K;
    If SolidAt(Bx Div TS, By Div TS) Then
    Begin
      If TileAt(Bx Div TS, By Div TS) = T_FRAG Then BreakFrag(Bx Div TS, By Div TS);
      Break;
    End;
    For I := 0 To MaxE - 1 Do
      If IsFoe(EK[I]) Then
        If (Bx >= EX[I] Div FX) And (Bx < EX[I] Div FX + EW[I]) And (By >= EY[I] Div FX) And
           (By < EY[I] Div FX + EH[I]) Then
        Begin
          Hit := I;
          Break;
        End;
    If Hit >= 0 Then Break;
  End;
  AddBeam(X, Y, Bx, By, Kd);
  If Hit >= 0 Then HitFoe(Hit);
End;

Procedure FirePulse;
Var Gx, Gy, I, Best, BD, D, Cx, Cy, Dx, Dy : LongInt;
Begin
  BeamN := 0; BeamT := 3;
  Inc(FireAcc);
  If FireAcc >= 4 Then
  Begin
    FireAcc := 0;
    If (Energy > 1) And (Cheat = 0) Then Dec(Energy);
  End;
  If FireT Mod 2 = 0 Then Snd(SND_LASER);
  If PMode = M_ROBOT Then
  Begin
    { laser a recherche de chaleur : l'ennemi le plus proche devant le robot }
    If PFace > 0 Then Gx := PX Div FX + RobW + 3 Else Gx := PX Div FX - 4;
    Gy := PY Div FX + 13;
    Best := -1; BD := FireRange + 1;
    For I := 0 To MaxE - 1 Do
      If IsFoe(EK[I]) Then
      Begin
        Cx := EX[I] Div FX + EW[I] Div 2; Cy := EY[I] Div FX + EH[I] Div 2;
        Dx := Cx - Gx; Dy := Cy - Gy;
        D := Dist(Dx, Dy);
        { derriere le robot : la cible compte pour plus loin }
        If Dx * PFace < -6 Then D := D + 48;
        If (D < BD) And LineClear(Gx, Gy, Cx, Cy) Then
        Begin
          Best := I; BD := D;
        End;
      End;
    If Best >= 0 Then
    Begin
      Cx := EX[Best] Div FX + EW[Best] Div 2; Cy := EY[Best] Div FX + EH[Best] Div 2;
      If (Cx - Gx) * PFace < -6 Then
      Begin
        If PFace > 0 Then Gx := PX Div FX - 4 Else Gx := PX Div FX + RobW + 3;
      End;
      AddBeam(Gx, Gy, Cx, Cy, 1);
      HitFoe(Best);
    End
    Else StraightBeam(Gx, Gy, PFace, 0, 0);
  End
  Else
  Begin
    Gx := PCX + Hx * 14; Gy := PCY + Hy * 6 + 1;
    If (Hx = 0) And (Hy = 0) Then Hx := PFace;
    StraightBeam(Gx, Gy, Hx, Hy, 2);
  End;
End;

{ ==================================================================== }
{ Ennemis                                                               }
{ ==================================================================== }

{ deplacement d'un personnage ; rend 1 (arrete sur X), 2 (sur Y), 3 }
Function EMove(I, Dx, Dy : LongInt) : LongInt;
Var R, X0, X1, Y0, Y1, Sp, W, H : LongInt;
Begin
  R := 0; W := EW[I]; H := EH[I];
  X0 := EX[I] Div FX; X1 := (EX[I] + Dx) Div FX;
  Sp := Sgn(X1 - X0);
  While X0 <> X1 Do
  Begin
    If Not BoxFree(X0 + Sp, EY[I] Div FX, W, H) Then
    Begin
      R := 1;
      Break;
    End;
    X0 := X0 + Sp;
  End;
  If R = 0 Then EX[I] := EX[I] + Dx Else EX[I] := X0 * FX + (FX Div 2);
  Y0 := EY[I] Div FX; Y1 := (EY[I] + Dy) Div FX;
  Sp := Sgn(Y1 - Y0);
  While Y0 <> Y1 Do
  Begin
    If Not BoxFree(EX[I] Div FX, Y0 + Sp, W, H) Then
    Begin
      R := R Or 2;
      Break;
    End;
    Y0 := Y0 + Sp;
  End;
  If (R And 2) = 0 Then EY[I] := EY[I] + Dy Else EY[I] := Y0 * FX + (FX Div 2);
  EMove := R;
End;

Procedure EShoot(X, Y, Tx, Ty, Sp : LongInt);
Var I, D : LongInt;
Begin
  I := NewEnt(EK_SHOT, X - 3, Y - 3);
  If I < 0 Then Exit;
  D := Dist(Tx - X, Ty - Y);
  If D < 1 Then D := 1;
  EVX[I] := (Tx - X) * Sp Div D; EVY[I] := (Ty - Y) * Sp Div D;
  ET[I] := 0;
End;

Procedure EShootA(X, Y, A, Sp : LongInt);
Var I : LongInt;
Begin
  I := NewEnt(EK_SHOT, X - 3, Y - 3);
  If I < 0 Then Exit;
  EVX[I] := CosA(A) * Sp Div 256; EVY[I] := SinA(A) * Sp Div 256;
  ET[I] := 0;
End;

Function Overlap(I, X, Y, W, H : LongInt) : Boolean;
Var Qx, Qy : LongInt;
Begin
  Qx := EX[I] Div FX; Qy := EY[I] Div FX;
  Overlap := (Qx < X + W) And (Qx + EW[I] > X) And (Qy < Y + H) And (Qy + EH[I] > Y);
End;

Procedure StepEnt(I : LongInt);
Var K, Cx, Cy, Dx, Dy, D, R, Fx0, Px0, Py0, C, Row, A, Sp : LongInt;
Begin
  K := EK[I];
  Inc(ET[I]);
  If EFl[I] > 0 Then Dec(EFl[I]);
  Cx := EX[I] Div FX + EW[I] Div 2; Cy := EY[I] Div FX + EH[I] Div 2;
  Px0 := PCX; Py0 := PCY;
  Dx := Px0 - Cx; Dy := Py0 - Cy;
  D := Dist(Dx, Dy);
  Case K Of
    EK_CRAWL :
      Begin
        Sp := 14 + CurReg;
        R := EMove(I, EDir[I] * Sp, 0);
        { bord du vide ou mur : demi-tour }
        If EDir[I] > 0 Then C := (EX[I] Div FX + EW[I] + 1) Div TS Else C := (EX[I] Div FX - 2) Div TS;
        Row := (EY[I] Div FX + EH[I] + 2) Div TS;
        If ((R And 1) <> 0) Or Not SolidAt(C, Row) Then EDir[I] := -EDir[I];
        If BoxFree(EX[I] Div FX, EY[I] Div FX + 1, EW[I], EH[I]) Then
        Begin
          EVY[I] := MinI(EVY[I] + GravV, FallMax);
          If (EMove(I, 0, EVY[I]) And 2) <> 0 Then EVY[I] := 0;
        End;
      End;
    EK_FLOAT :
      Begin
        Sp := 18 + CurReg * 2;
        If D < 340 Then
        Begin
          EVX[I] := Clamp(EVX[I] + Sgn(Dx), -Sp, Sp);
          EVY[I] := Clamp(EVY[I] + Sgn(Dy - 10), -Sp, Sp);
        End
        Else
        Begin
          EVX[I] := EVX[I] * 7 Div 8;
          EVY[I] := SinA(ET[I] * 3) Div 32;
        End;
        R := EMove(I, EVX[I], EVY[I] + SinA(ET[I] * 4) Div 40);
        If (R And 1) <> 0 Then EVX[I] := -EVX[I] Div 2;
        If (R And 2) <> 0 Then EVY[I] := -EVY[I] Div 2;
      End;
    EK_TURRET :
      Begin
        If Dx > 0 Then EDir[I] := 1 Else EDir[I] := -1;
        A := 110 - CurReg * 3;
        If ET[I] Mod A = (I * 7) Mod A Then
          If (D < 300) And LineClear(Cx, Cy, Px0, Py0) Then
          Begin
            EShoot(Cx + EDir[I] * 8, Cy, Px0, Py0, 40 + CurReg * 2);
            Snd(SND_ESHOT);
          End;
      End;
    EK_SWARM :
      Begin
        Sp := 36 + CurReg * 2;
        If D < 420 Then EVX[I] := Clamp(EVX[I] + Sgn(Dx) * 3, -Sp, Sp)
        Else EVX[I] := Clamp(EVX[I] + EDir[I] * 2, -Sp Div 2, Sp Div 2);
        If D < 420 Then EA[I] := EA[I] + Sgn(Py0 * FX - EA[I]) * 6;
        Fx0 := EA[I] + SinA(ET[I] * 9) * 3 - EY[I];
        R := EMove(I, EVX[I], Clamp(Fx0, -40, 40));
        If (R And 1) <> 0 Then
        Begin
          EVX[I] := -EVX[I];
          EDir[I] := -EDir[I];
        End;
        If (R And 2) <> 0 Then EA[I] := EY[I];
      End;
    EK_MINE :
      Begin
        Fx0 := EA[I] + SinA(ET[I] * 2) * 2 - EY[I];
        R := EMove(I, 0, Fx0);
      End;
    EK_SENT :
      Begin
        A := 95 - CurReg * 2;
        If ET[I] Mod A = 0 Then
          If (D < 320) And LineClear(Cx, Cy - 4, Px0, Py0) Then
          Begin
            EShoot(Cx, Cy - 4, Px0, Py0, 44);
            EShoot(Cx, Cy - 4, Px0, Py0 - 40, 44);
            EShoot(Cx, Cy - 4, Px0, Py0 + 40, 44);
            Snd(SND_ESHOT);
          End;
      End;
    EK_BOSS :
      Begin
        { le Gardien flotte au milieu de sa salle }
        A := ET[I] And $FFFF;
        EX[I] := ((LastCX * CWd + 6) * TS + SinA(A) * 40 Div 256) * FX;
        EY[I] := ((LastCY * CHt + 2) * TS + 8 + SinA(A * 2) * 14 Div 256) * FX;
        If A Mod 70 = 0 Then
        Begin
          For R := 0 To 7 Do EShootA(Cx, Cy, R * 32 + (A Div 70) * 11, 34);
          Snd(SND_ESHOT);
        End;
        If (A Mod 35 = 17) And (D < 400) Then EShoot(Cx, Cy, Px0, Py0, 52);
      End;
    EK_SHOT :
      Begin
        EX[I] := EX[I] + EVX[I]; EY[I] := EY[I] + EVY[I];
        If SolidAt((EX[I] Div FX + 3) Div TS, (EY[I] Div FX + 3) Div TS) Or (ET[I] > 240) Then
        Begin
          ClearEnt(I);
          Exit;
        End;
      End;
    EK_CAPS :
      Begin
        EY[I] := EA[I] + SinA(ET[I] * 5) * 2 Div 16;
        If (PMode = M_ROBOT) And (St = ST_PLAY) And Overlap(I, PX Div FX, PY Div FX, PWd, PHt) Then
        Begin
          AddEnergy(40);
          Score := Score + 100;
          ClearEnt(I);
          Snd(SND_CAPS);
          Exit;
        End;
      End;
    EK_BOOM :
      If ET[I] > 18 + EA[I] * 10 Then ClearEnt(I);
    EK_SPARK :
      Begin
        EX[I] := EX[I] + EVX[I]; EY[I] := EY[I] + EVY[I];
        EVY[I] := EVY[I] + 2;
        Dec(ET[I], 2);
        If ET[I] <= 1 Then ClearEnt(I);
      End;
  End;
  { contact avec le vehicule }
  If (EK[I] <> 0) And (St = ST_PLAY) And (PMode <> M_DEAD) Then
    If (IsFoe(EK[I]) Or (EK[I] = EK_SHOT)) And Overlap(I, PX Div FX, PY Div FX, PWd, PHt) Then
    Begin
      Case EK[I] Of
        EK_CRAWL :
          Begin
            Hurt(3);
            If Dx <> 0 Then EDir[I] := -Sgn(Dx);
          End;
        EK_FLOAT :
          Begin
            { la meduse rebondit sur le vehicule }
            Hurt(3);
            EVX[I] := -Sgn(Dx) * 40; EVY[I] := -Sgn(Dy) * 30;
          End;
        EK_TURRET : Hurt(3);
        EK_SWARM :
          Begin
            Hurt(2);
            EVX[I] := -Sgn(Dx) * 48;
          End;
        EK_MINE : Hurt(6);
        EK_SENT : Hurt(8);
        EK_BOSS : Hurt(10);
        EK_SHOT :
          Begin
            Hurt(4);
            ClearEnt(I);
          End;
      End;
    End;
End;

{ ennemis qui arrivent d'en dehors de l'ecran }
Procedure Spawner;
Var I, N, Lim, Try, X, Y, K, S, Side, J : LongInt; Ks : String[8];
Begin
  If SpawnT > 0 Then
  Begin
    Dec(SpawnT);
    Exit;
  End;
  SpawnT := RegSpawn[CurReg] + GRnd(120);
  N := 0;
  For I := 0 To MaxE - 1 Do
    If (EK[I] = EK_FLOAT) Or (EK[I] = EK_SWARM) Then
      If Dist(EX[I] Div FX - PCX, EY[I] Div FX - PCY) < 640 Then Inc(N);
  Lim := 2 + CurReg Div 5;
  If N >= Lim Then Exit;
  Ks := '';
  For I := 1 To Length(RegEn[CurReg]) Do
    If (RegEn[CurReg][I] = 'f') Or (RegEn[CurReg][I] = 's') Then Ks := Ks + RegEn[CurReg][I];
  If Ks = '' Then Ks := 'f';
  K := KindOf(Ks[1 + GRnd(Length(Ks))]);
  For Try := 1 To 16 Do
  Begin
    If GRnd(2) = 0 Then Side := -1 Else Side := 1;
    X := PCX + Side * (VW Div 2 + 30 + GRnd(90));
    Y := PCY - 100 + GRnd(200);
    If (X > 16) And (Y > 16) And (X < MW * TS - 32) And (Y < MH * TS - 32) And BoxFree(X - 8, Y - 8, 28, 24) Then
    Begin
      If K = EK_SWARM Then S := 3 Else S := 1;
      For J := 1 To S Do
      Begin
        I := NewEnt(K, X + (J - 1) * 14, Y + (J - 1) * 6);
        If I >= 0 Then
        Begin
          EDir[I] := -Side;
          If Not BoxFree(EX[I] Div FX, EY[I] Div FX, EW[I], EH[I]) Then ClearEnt(I);
        End;
      End;
      Exit;
    End;
  End;
End;

{ ==================================================================== }
{ Un pas de la simulation                                               }
{ ==================================================================== }

Procedure StepPlayer;
Var Bx, By : Boolean; V, Vx, Vy : LongInt;
Begin
  If TransT > 0 Then
  Begin
    Dec(TransT);
    Exit;
  End;
  If (InEv And EV_SHIELD) <> 0 Then
  Begin
    If (ShieldT = 0) And (Energy > ShieldCost) Then
    Begin
      If Cheat = 0 Then Energy := Energy - ShieldCost;
      ShieldT := ShieldTime;
      Snd(SND_SHIELD);
    End
    Else Snd(SND_DENY);
  End;
  If (InEv And EV_TRANS) <> 0 Then
  Begin
    Transform;
    If TransT > 0 Then Exit;
  End;
  If PMode = M_ROBOT Then
  Begin
    If (InB And IB_L) <> 0 Then
    Begin
      PVX := -WalkV; PFace := -1;
    End
    Else If (InB And IB_R) <> 0 Then
    Begin
      PVX := WalkV; PFace := 1;
    End
    Else PVX := 0;
    PGnd := Ord(OnGround);
    If ((InEv And EV_JUMP) <> 0) And (PGnd <> 0) Then
    Begin
      PVY := -JumpV;
      Snd(SND_JUMP);
    End;
    PVY := MinI(PVY + GravV, FallMax);
    If PVX <> 0 Then
    Begin
      If MoveX(PVX) And (PGnd <> 0) Then Inc(WalkFr);
    End;
    If Not MoveY(PVY) Then PVY := 0;
    PGnd := Ord(OnGround);
    If PGnd = 0 Then WalkFr := 0;
  End
  Else If PMode = M_JET Then
  Begin
    If (InHx <> 0) Or (InHy <> 0) Then
    Begin
      If (InHx = -Hx) And (InHx <> 0) Or (InHy = -Hy) And (InHy <> 0) Then JetSpd := JetSpd Div 2;
      Hx := InHx; Hy := InHy;
    End;
    If Hx <> 0 Then PFace := Hx;
    V := JetSpd;
    JetSpd := MinI(JetSpd + JetAcc, JetV);
    Vx := Hx * JetSpd; Vy := Hy * JetSpd;
    If (Hx <> 0) And (Hy <> 0) Then
    Begin
      Vx := Vx * 3 Div 4; Vy := Vy * 3 Div 4;
    End;
    Bx := True; By := True;
    If Vx <> 0 Then
    Begin
      Bx := MoveX(Vx);
      If Not Bx And (Hy = 0) Then Nudge(True, Hx);
    End;
    If Vy <> 0 Then
    Begin
      By := MoveY(Vy);
      If Not By And (Hx = 0) Then Nudge(False, Hy);
    End;
    If ((Not Bx) Or (Hx = 0)) And ((Not By) Or (Hy = 0)) Then
    Begin
      { arret complet contre un mur }
      If (V >= JetV * 3 Div 4) And (BumpT = 0) Then
      Begin
        Snd(SND_BUMP);
        BumpT := 20;
        If (ShieldT = 0) And (Cheat = 0) And (Energy > 1) Then Dec(Energy);
      End;
      JetSpd := 0;
    End;
  End;
  { tir }
  If ((InB And IB_FIRE) <> 0) And (PMode <> M_DEAD) Then
  Begin
    If FireT <= 0 Then
    Begin
      FirePulse;
      FireT := 3;
    End;
  End;
  If FireT > 0 Then Dec(FireT);
End;

Procedure StartRegion(R : LongInt);
Var I : LongInt;
Begin
  GenRegion(R);
  PMode := M_ROBOT; PFace := 1;
  PX := (StartX - RobW Div 2) * FX; PY := (StartY - RobH) * FX;
  PVX := 0; PVY := 0; PGnd := 1; TransT := 0; Hx := 1; Hy := 0; JetSpd := 0;
  ShieldT := 0; InvT := 40; FireT := 0; FireAcc := 0; AcidT := 0; BumpT := 0; WalkFr := 0; DeadT := 0;
  St := ST_PLAY; GOut := OUT_NONE; StT := 0; Steps := 0; AlarmT := 0; SpawnT := RegSpawn[R] Div 2;
  BeamN := 0; BeamT := 0;
  InB := 0; InEv := 0; InHx := 0; InHy := 0;
  If R <> NReg Then BossOn := 0;
  For I := 0 To MaxE - 1 Do
    If EK[I] = EK_BOSS Then BossHP := EHP[I];
End;

Procedure SimStep;
Var I, Cx, Cy : LongInt;
Begin
  Inc(Steps);
  If BeamT > 0 Then
  Begin
    Dec(BeamT);
    If BeamT = 0 Then BeamN := 0;
  End;
  If St = ST_PLAY Then
  Begin
    StepPlayer;
    If InvT > 0 Then Dec(InvT);
    If ShieldT > 0 Then Dec(ShieldT);
    If BumpT > 0 Then Dec(BumpT);
    { acide }
    If (PMode <> M_DEAD) And BoxTouch(PX Div FX, PY Div FX, PWd, PHt, 1, T_ACID) Then
    Begin
      If AcidT > 0 Then Dec(AcidT)
      Else
      Begin
        AcidT := 12;
        Hurt(3);
      End;
    End
    Else AcidT := 0;
    { sortie }
    If (St = ST_PLAY) And BoxTouch(PX Div FX, PY Div FX, PWd, PHt, 0, T_EXIT) Then
    Begin
      St := ST_CLEAR; StT := 0;
      BeamN := 0;
      ClearBonus := Energy * 10 + CurReg * 500;
      Score := Score + ClearBonus;
      Snd(SND_CLEAR);
      Rumble(RB_CLEAR);
    End;
    { energie basse }
    If (Energy < 25) And (St = ST_PLAY) Then
    Begin
      If AlarmT > 0 Then Dec(AlarmT)
      Else
      Begin
        AlarmT := 50;
        Snd(SND_ALARM);
      End;
    End;
    Spawner;
  End
  Else Inc(StT);
  { personnages proches }
  Cx := PCX; Cy := PCY;
  For I := 0 To MaxE - 1 Do
    If EK[I] <> 0 Then
      If (EK[I] >= EK_SHOT) Or ((Abs(EX[I] Div FX - Cx) < 520) And (Abs(EY[I] Div FX - Cy) < 360)) Then
        StepEnt(I);
  BossHP := 0;
  For I := 0 To MaxE - 1 Do
    If EK[I] = EK_BOSS Then BossHP := EHP[I];
  If (St = ST_DYING) And (StT > 110) Then GOut := OUT_DEAD;
  If (St = ST_CLEAR) And (StT > 150) Then GOut := OUT_CLEAR;
End;

{ ==================================================================== }
{ Pilote automatique (demonstration et /TEST) : chemin le plus court    }
{ pour l'avion, par une recherche en largeur sur les cases              }
{ ==================================================================== }

Var
  BfD : Array[0..MaxMH * MaxMW - 1] Of LongInt;
  BfQ : Array[0..MaxMH * MaxMW - 1] Of LongInt;
  AiPath : Array[0..1023] Of LongInt;
  AiN, AiI, AiPlanT : LongInt;

Function NodeOK(C, R : LongInt) : Boolean;
Var A, B : LongInt;
Begin
  NodeOK := False;
  If (C < 0) Or (R < 0) Or (C + 1 >= MW) Or (R >= MH) Then Exit;
  A := Map[R, C]; B := Map[R, C + 1];
  NodeOK := ((A = T_EMPTY) Or (A = T_EXIT) Or (A = T_FRAG) Or (A = T_FIELD)) And
            ((B = T_EMPTY) Or (B = T_EXIT) Or (B = T_FRAG) Or (B = T_FIELD));
End;

{ distance (en cases) de la case de depart a la sortie, -1 : aucun chemin }
Function AiPlan(C0, R0 : LongInt) : LongInt;
Var Qh, Qt, N, C, R, K, Nc, Nr, Goal, Cur : LongInt;
Begin
  AiPlan := -1; AiN := 0; AiI := 0;
  For K := 0 To MW * MH - 1 Do BfD[K] := -1;
  If Not NodeOK(C0, R0) Then
  Begin
    If NodeOK(C0 - 1, R0) Then C0 := C0 - 1 Else If NodeOK(C0, R0 - 1) Then R0 := R0 - 1
    Else If NodeOK(C0, R0 + 1) Then R0 := R0 + 1 Else Exit;
  End;
  Goal := (ExitY + 1) * MW + ExitX;
  Qh := 0; Qt := 0;
  BfD[R0 * MW + C0] := R0 * MW + C0;
  BfQ[Qt] := R0 * MW + C0; Inc(Qt);
  While Qh < Qt Do
  Begin
    N := BfQ[Qh]; Inc(Qh);
    If N = Goal Then Break;
    C := N Mod MW; R := N Div MW;
    For K := 0 To 3 Do
    Begin
      Nc := C; Nr := R;
      Case K Of
        0 : Inc(Nc);
        1 : Dec(Nc);
        2 : Inc(Nr);
        3 : Dec(Nr);
      End;
      If NodeOK(Nc, Nr) Then
        If BfD[Nr * MW + Nc] < 0 Then
        Begin
          BfD[Nr * MW + Nc] := N;
          BfQ[Qt] := Nr * MW + Nc; Inc(Qt);
        End;
    End;
  End;
  If BfD[Goal] < 0 Then Exit;
  { chemin a l'envers }
  Cur := Goal; K := 0;
  While (Cur <> R0 * MW + C0) And (K < 1024) Do
  Begin
    BfQ[K] := Cur; Inc(K);
    Cur := BfD[Cur];
  End;
  AiN := 0;
  While (K > 0) And (AiN < 1024) Do
  Begin
    Dec(K);
    AiPath[AiN] := BfQ[K]; Inc(AiN);
  End;
  AiPlan := AiN;
End;

Procedure DemoAI;
Var Cx, Cy, Tx, Ty, Dx, Dy, N, I, D, K, BossNear : LongInt;
Begin
  InB := 0; InEv := 0; InHx := 0; InHy := 0;
  If (St <> ST_PLAY) Or (TransT > 0) Then Exit;
  Cx := PCX; Cy := PCY;
  { le Gardien : le robot s'arrete et tire (laser a recherche de chaleur) }
  BossNear := 0; Dx := 0;
  For I := 0 To MaxE - 1 Do
    If EK[I] = EK_BOSS Then
    Begin
      Dx := EX[I] Div FX + 28 - Cx;
      D := Dist(Dx, EY[I] Div FX + 28 - Cy);
      If ((D < 300) Or (D < 420) And (PMode = M_ROBOT)) And LineClear(Cx, Cy, EX[I] Div FX + 28, EY[I] Div FX + 28) Then
        BossNear := 1;
    End;
  If BossNear <> 0 Then
  Begin
    If PMode = M_JET Then
    Begin
      InEv := EV_TRANS;
      InHx := 0; InHy := 1;
      Exit;
    End;
    InB := IB_FIRE;
    If Dx > 60 Then InB := InB Or IB_R
    Else If Dx < -60 Then InB := InB Or IB_L
    Else If Dx * PFace < 0 Then
    Begin
      If Dx > 0 Then InB := InB Or IB_R Else InB := InB Or IB_L;
    End;
    If (ShieldT = 0) And (Energy > 40) Then InEv := EV_SHIELD;
    Exit;
  End;
  If PMode = M_ROBOT Then
  Begin
    InEv := EV_TRANS;
    Exit;
  End;
  { replanifier de temps en temps }
  If (AiPlanT <= 0) Or (AiI >= AiN) Then
  Begin
    N := AiPlan((Cx - 8) Div TS, Cy Div TS);
    AiPlanT := 40;
  End
  Else Dec(AiPlanT);
  If AiI < AiN Then
  Begin
    { viser le noeud le plus loin encore en vue (quelques noeuds) }
    K := AiPath[AiI];
    Tx := (K Mod MW) * TS + 16; Ty := (K Div MW) * TS + 8;
    Dx := Tx - Cx; Dy := Ty - Cy;
    If (Abs(Dx) <= 3) And (Abs(Dy) <= 3) Then
    Begin
      Inc(AiI);
      If AiI < AiN Then
      Begin
        K := AiPath[AiI];
        Tx := (K Mod MW) * TS + 16; Ty := (K Div MW) * TS + 8;
        Dx := Tx - Cx; Dy := Ty - Cy;
      End;
    End;
    If Abs(Dx) > 2 Then InHx := Sgn(Dx);
    If Abs(Dy) > 2 Then InHy := Sgn(Dy);
    If (InHx = 0) And (InHy = 0) Then InHx := Hx;
    { porte fragile devant }
    If TileAt((Cx + InHx * 20) Div TS, (Cy + InHy * 12) Div TS) = T_FRAG Then InB := InB Or IB_FIRE;
  End
  Else
  Begin
    InHx := Hx; InHy := Hy;
  End;
  { tirer sur les ennemis proches devant }
  For I := 0 To MaxE - 1 Do
    If IsFoe(EK[I]) Then
    Begin
      D := Dist(EX[I] Div FX - Cx, EY[I] Div FX - Cy);
      If D < 200 Then InB := InB Or IB_FIRE;
    End;
  { coince : un ecart au hasard }
  If (Abs(Cx - AiLastX) < 1) And (Abs(Cy - AiLastY) < 1) Then Inc(AiStuck) Else AiStuck := 0;
  AiLastX := Cx; AiLastY := Cy;
  If AiStuck > 12 Then
  Begin
    InHx := GRnd(3) - 1; InHy := GRnd(3) - 1;
    If (InHx = 0) And (InHy = 0) Then InHy := -1;
    AiPlanT := 0;
    If AiStuck > 20 Then AiStuck := 0;
  End;
End;

{ ==================================================================== }
{ Image : palette, cases, dessins, police                               }
{ ==================================================================== }

Const
  NAtl = 48;
  AT_WA = 0; AT_WB = 16; AT_FRAG = 32; AT_ACID = 33; AT_PLAT = 35; AT_FIELD = 36; AT_EXIT = 38;

Var
  Fb : Array[0..FW * FH - 1] Of Byte;            { image de travail (avec marges) }
  Atl : Array[0..NAtl * 256 - 1] Of Byte;         { cases 16 x 16 de la region }
  BgP : Array[0..64 * 128 - 1] Of Byte;           { fond 64 x 64 (double en largeur) }
  TB : Array[0..255] Of Byte;                     { case en cours (nuances 0..7) }
  SprP : Array[0..20000] Of Byte;                 { dessins decodes }
  SprO, SprX1, SprX2, SprY1, SprY2 : Array[0..NArt - 1] Of LongInt;
  CamX, CamY, Frame, StarN, AtlReg, NoBanner : LongInt;
  StarX, StarY, StarC : Array[0..95] Of LongInt;

{ ---- points de l'image (coordonnees de l'image, 0..BW-1, 0..BH-1) ---- }

Procedure PPix(X, Y, C : LongInt);
Begin
  If (X >= -MG) And (X < BW + MG) And (Y >= -MG) And (Y < BH + MG) Then Fb[(Y + MG) * FW + X + MG] := C;
End;

Procedure PRect(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If X1 < -MG Then X1 := -MG;
  If Y1 < -MG Then Y1 := -MG;
  If X2 > BW + MG - 1 Then X2 := BW + MG - 1;
  If Y2 > BH + MG - 1 Then Y2 := BH + MG - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  For Y := Y1 To Y2 Do FillChar(Fb[(Y + MG) * FW + X1 + MG], X2 - X1 + 1, C);
End;

{ ombre : une case sur deux en noir (fond des boites, pause) }
Procedure PShade(X1, Y1, X2, Y2 : LongInt);
Var X, Y, B : LongInt;
Begin
  X1 := MaxI(X1, 0); Y1 := MaxI(Y1, 0); X2 := MinI(X2, BW - 1); Y2 := MinI(Y2, BH - 1);
  For Y := Y1 To Y2 Do
  Begin
    B := (Y + MG) * FW + MG;
    X := X1 + ((X1 + Y) And 1);
    While X <= X2 Do
    Begin
      Fb[B + X] := C_BLACK;
      X := X + 2;
    End;
  End;
End;

Procedure PLine(X1, Y1, X2, Y2, C : LongInt);
Var N, K, D : LongInt;
Begin
  D := MaxI(Abs(X2 - X1), Abs(Y2 - Y1));
  If D = 0 Then
  Begin
    PPix(X1, Y1, C);
    Exit;
  End;
  For K := 0 To D Do
  Begin
    N := K;
    PPix(X1 + (X2 - X1) * N Div D, Y1 + (Y2 - Y1) * N Div D, C);
  End;
End;

{ cadre en relief (boites du jeu) }
Procedure PFrame(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  PRect(X1, Y1, X2, Y1, Lt); PRect(X1, Y1, X1, Y2, Lt);
  PRect(X1, Y2, X2, Y2, Dk); PRect(X2, Y1, X2, Y2, Dk);
End;

Procedure PDisc(Cx, Cy, R, C : LongInt);
Var Y, W : LongInt;
Begin
  For Y := -R To R Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) + Y * Y <= R * R Do Inc(W);
    PRect(Cx - W, Cy + Y, Cx + W, Cy + Y, C);
  End;
End;

Procedure PRing(Cx, Cy, R, C, Step : LongInt);
Var A : LongInt;
Begin
  A := 0;
  While A < 256 Do
  Begin
    PPix(Cx + CosA(A) * R Div 256, Cy + SinA(A) * R Div 256, C);
    A := A + Step;
  End;
End;

{ ---- police "ordinateur" ---- }

Function GlyphOf(Ch : Char) : LongInt;
Var P : LongInt;
Begin
  Case Ord(Ch) Of
    130, 138, 136, 144, 212, 210 : Ch := 'E';
    133, 183 : Ch := 'A';
    135, 128 : Ch := 'C';
    147 : Ch := 'O';
  End;
  Ch := UpCase(Ch);
  P := Pos(Ch, FontCh);
  If P = 0 Then P := Pos('?', FontCh);
  GlyphOf := P - 1;
End;

{ accent d'une lettre : deux rangees de 6 points au-dessus (ou au-dessous
  pour la cedille) de la lettre de base }
Function AccOf(Ch : Char; R : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  Case Ord(Ch) Of
    130, 144 : If R = 0 Then A := 4 Else A := 8;            { aigu }
    138, 212, 133, 183 : If R = 0 Then A := 16 Else A := 8; { grave }
    136, 210, 147 : If R = 0 Then A := 12 Else A := 18;     { circonflexe }
  End;
  AccOf := A;
End;

{ une lettre ; Cg <> 0 : degrade (rangee R : couleur C + R) }
Procedure DCh(X, Y : LongInt; Ch : Char; C, Sc, Cg : LongInt);
Var R, K, B, G, Rr, Cc : LongInt;
Begin
  G := GlyphOf(Ch);
  For Rr := -3 To 8 Do
  Begin
    B := 0;
    If (Rr >= 0) And (Rr <= 6) Then B := FontB[G * 7 + Rr]
    Else If (Rr = -3) Or (Rr = -2) Then B := AccOf(Ch, Rr + 3)
    Else If (Rr = 7) And ((Ord(Ch) = 135) Or (Ord(Ch) = 128)) Then B := 8
    Else If (Rr = 8) And ((Ord(Ch) = 135) Or (Ord(Ch) = 128)) Then B := 24;
    If B <> 0 Then
    Begin
      R := Rr;
      If Cg <> 0 Then Cc := C + Clamp(R, 0, 6) Else Cc := C;
      For K := 0 To 5 Do
        If (B And (32 Shr K)) <> 0 Then
        Begin
          If Sc = 1 Then PPix(X + K, Y + R, Cc)
          Else PRect(X + K * Sc, Y + R * Sc, X + K * Sc + Sc - 1, Y + R * Sc + Sc - 1, Cc);
        End;
    End;
  End;
End;

{ texte ; Sc : taille d'un point de la lettre ; cellule de 7 x 9 points }
Procedure DText(X, Y : LongInt; S : String; C, Sc : LongInt);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If S[I] <> ' ' Then DCh(X + (I - 1) * 7 * Sc, Y, S[I], C, Sc, 0);
End;

{ texte en degrade : la rangee R de la lettre prend la couleur C0 + R }
Procedure DTextG(X, Y : LongInt; S : String; C0, Sc : LongInt);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If S[I] <> ' ' Then DCh(X + (I - 1) * 7 * Sc, Y, S[I], C0, Sc, 1);
End;

Function TextW(S : String; Sc : LongInt) : LongInt;
Begin
  TextW := (Length(S) * 7 - 1) * Sc;
End;

Procedure DTextSh(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  DText(X + Sc, Y + Sc, S, C_BLACK, Sc);
  DText(X, Y, S, C, Sc);
End;

Procedure CText(Y : LongInt; S : String; C, Sc : LongInt);
Begin
  DTextSh((BW - TextW(S, Sc)) Div 2, Y, S, C, Sc);
End;

{ ---- palette ---- }

Procedure Ramp(Base, C : LongInt);
Begin
  SetPal(Base + 0, Mix(0, C, 22, 100));
  SetPal(Base + 1, Mix(0, C, 42, 100));
  SetPal(Base + 2, Mix(0, C, 62, 100));
  SetPal(Base + 3, Mix(0, C, 82, 100));
  SetPal(Base + 4, C);
  SetPal(Base + 5, Mix(C, $FFFFFF, 22, 100));
  SetPal(Base + 6, Mix(C, $FFFFFF, 45, 100));
  SetPal(Base + 7, Mix(C, $FFFFFF, 70, 100));
End;

Procedure InitPal;
Var I : LongInt;
Begin
  For I := 0 To 255 Do Pal[I] := 0;
  SetPal(C_BLACK, $000000); SetPal(C_WHITE, $FFFFFF);
  For I := 0 To 7 Do SetPal(C_G1 + I, Mix($101018, $E8E8F0, I, 7));
  SetPal(C_HUDBG, $0C1020); SetPal(C_HUDLN, $34406A); SetPal(C_HUDLB, $5CF08C); SetPal(C_HUDV, $FFF4C0);
  SetPal(C_HUDR, $FF4A3A); SetPal(C_HUDB, $4AA8FF);
  For I := 1 To Length(ArtLet) Do SetPal(C_SPR + I - 1, ArtRGB[I - 1]);
  SetPal(C_BEAMW, $FFFFFF); SetPal(C_BEAMC, $5AF0FF); SetPal(C_BEAMB, $2A70FF);
  SetPal(C_BOOMY, $FFF27A); SetPal(C_BOOMO, $FFA030); SetPal(C_BOOMR, $E8401E); SetPal(C_BOOMD, $7A1A10);
  SetPal(C_SMOKE, $5A5A66); SetPal(C_SHI1, $7AE8FF); SetPal(C_SHI2, $3A7AFF); SetPal(C_PLASP, $FF4AC8);
  SetPal(C_PLASW, $FFD8F4); SetPal(C_GREEN, $5AF05A); SetPal(C_DGREEN, $1A6A2A); SetPal(C_JBEAM, $FFE85A);
  SetPal(C_YEL, $FFD23A);
  { ecran titre : degrade du logo (7 rangees), ombre, grille, etoiles }
  SetPal(C_TI + 0, $FFFFFF); SetPal(C_TI + 1, $C8FAFF); SetPal(C_TI + 2, $7AE6FF); SetPal(C_TI + 3, $3AB4FF);
  SetPal(C_TI + 4, $3A78F0); SetPal(C_TI + 5, $6A48D8); SetPal(C_TI + 6, $9A3AC0);
  SetPal(C_TI + 7, $10143A); SetPal(C_TI + 8, $1A2A6A); SetPal(C_TI + 9, $2A4AAA); SetPal(C_TI + 10, $C83A9A);
  SetPal(C_TI + 11, $060814); SetPal(C_TI + 12, $0A1028); SetPal(C_TI + 13, $FFB43A); SetPal(C_TI + 14, $8A8AA0);
  SetPal(C_TI + 15, $FF5A3A); SetPal(C_TI + 16, $FFE07A); SetPal(C_TI + 17, $3A1A10);
  For I := 0 To 6 Do SetPal(C_TI + 18 + I, Mix($FFE07A, $FF5A2A, I, 6));
  For I := 0 To 6 Do SetPal(C_TI + 25 + I, Mix($FF8A6A, $A01A1A, I, 6));
  For I := 0 To 15 Do SetPal(128 + I, Mix($04040E, $2A1448, I, 15));
End;

{ couleurs de la region (murs, fond, acide, ennemis teintes) }
Procedure RegionPal(R : LongInt);
Var B, I : LongInt;
Begin
  B := (R - 1) * 5;
  Ramp(C_WA, RegCol[B]);
  Ramp(C_WB, RegCol[B + 1]);
  For I := 0 To 7 Do SetPal(C_BG + I, Mix(Mix(RegCol[B + 2], 0, 45, 100), Mix(RegCol[B + 2], RegCol[B], 40, 100), I, 7));
  SetPal(C_AC + 0, Mix(RegCol[B + 3], 0, 55, 100)); SetPal(C_AC + 1, Mix(RegCol[B + 3], 0, 25, 100));
  SetPal(C_AC + 2, RegCol[B + 3]); SetPal(C_AC + 3, Mix(RegCol[B + 3], $FFFFFF, 55, 100));
  SetPal(C_EX + 0, $1A4A8A); SetPal(C_EX + 1, $3A9AFF); SetPal(C_EX + 2, $9AE8FF); SetPal(C_EX + 3, $FFFFFF);
  { Rampeur (G, h) et Meduse (m, p, P) prennent la teinte de la region }
  I := Pos('G', ArtLet); SetPal(C_SPR + I - 1, RegCol[B + 4]);
  I := Pos('h', ArtLet); SetPal(C_SPR + I - 1, Mix(RegCol[B + 4], 0, 50, 100));
  I := Pos('m', ArtLet); SetPal(C_SPR + I - 1, Mix(RegCol[B + 4], $FF60C0, 60, 100));
  I := Pos('p', ArtLet); SetPal(C_SPR + I - 1, Mix(RegCol[B + 4], $C070F0, 50, 100));
  I := Pos('P', ArtLet); SetPal(C_SPR + I - 1, Mix(Mix(RegCol[B + 4], $6A2AA0, 50, 100), 0, 30, 100));
End;

{ ---- dessin des cases ---- }

Function Hash(X, Y, S : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := (X * 374761393 + Y * 668265263 + S * 1442695041) And $7FFFFFFF;
  H := ((H Xor (H Shr 13)) * 1274126177) And $7FFFFFFF;
  Hash := (H Shr 8) And 255;
End;

Procedure TPut(X, Y, V : LongInt);
Begin
  If (X >= 0) And (X < 16) And (Y >= 0) And (Y < 16) Then TB[Y * 16 + X] := Clamp(V, 0, 7);
End;

{ motif de mur, nuances 0..7 ; V : variante }
Procedure PaintWall(Sty, V : LongInt);
Var X, Y, H, D, A, B : LongInt;
Begin
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      H := Hash(X, Y, V + Sty * 17);
      Case Sty Of
        0 :                                              { roche }
          Begin
            D := 4 + Ord(H < 50) - Ord(H > 215);
            If (Hash(X Div 4, Y Div 4, V) < 80) Then D := D - 1;
            If (Hash(X Div 2, Y Div 2, V + 3) < 30) Then D := D + 1;
            If ((X + V * 3) Mod 11 = Y Mod 7) And (H < 140) Then D := 1;
            TB[Y * 16 + X] := Clamp(D, 1, 6);
          End;
        1 :                                              { cristal }
          Begin
            A := (X + Y + V * 5) Mod 16; B := (X - Y + 32 + V * 3) Mod 16;
            If A < 8 Then D := 3 + A Div 3 Else D := 5 - (A - 8) Div 3;
            If B < 2 Then D := D + 2;
            If (A = 0) Or (B = 8) Then D := 1;
            TB[Y * 16 + X] := Clamp(D, 1, 7);
          End;
        2 :                                              { plaques de metal }
          Begin
            D := 4;
            If (Y Mod 8 = 0) Then D := 5;
            If (Y Mod 8 = 7) Then D := 2;
            If (H < 30) Then D := D - 1;
            If ((X = 2) Or (X = 13)) And ((Y = 2) Or (Y = 10)) Then D := 7;
            If ((X = 3) Or (X = 14)) And ((Y = 3) Or (Y = 11)) Then D := 1;
            TB[Y * 16 + X] := D;
          End;
        3 :                                              { briques }
          Begin
            A := (X + Ord((Y Div 8) Mod 2 = 1) * 8) Mod 16;
            If (Y Mod 8 = 7) Or (A = 15) Then D := 1
            Else If (Y Mod 8 = 0) Or (A = 0) Then D := 5
            Else D := 3 + Ord(H < 50) - Ord(H > 220);
            TB[Y * 16 + X] := D;
          End;
        4, 10 :                                          { matiere vivante, os }
          Begin
            A := (X - 5 - V Mod 4) * (X - 5 - V Mod 4) + (Y - 6) * (Y - 6);
            B := (X - 12) * (X - 12) + (Y - 12 + V Mod 3) * (Y - 12 + V Mod 3);
            D := 2;
            If A < 20 Then D := 5 - A Div 6 Else If B < 14 Then D := 5 - B Div 5
            Else If H < 40 Then D := 1;
            If (A < 4) Or (B < 3) Then D := 6;
            If Sty = 10 Then D := D + 1;
            TB[Y * 16 + X] := Clamp(D, 1, 7);
          End;
        5 :                                              { glace }
          Begin
            D := 4 + (15 - Y) Div 6;
            If (X + Y + V * 4) Mod 13 = 0 Then D := 7
            Else If (X + Y + V * 4) Mod 13 = 1 Then D := 6;
            If H < 12 Then D := 3;
            TB[Y * 16 + X] := D;
          End;
        6 :                                              { grille }
          Begin
            A := (X + Y) Mod 8; B := (X - Y + 16) Mod 8;
            If (A = 0) Or (B = 0) Then D := 5 Else If (A = 1) Or (B = 1) Then D := 3 Else D := 1;
            TB[Y * 16 + X] := D;
          End;
        7 :                                              { circuits }
          Begin
            D := 1;
            If ((Y = 4 + V Mod 3) And (X < 11)) Or ((X = 10) And (Y >= 4) And (Y < 13)) Or
               ((Y = 12) And (X >= 10)) Or ((X = 3 + V Mod 5) And (Y > 6)) Then D := 5;
            If ((X = 10) And (Y = 4 + V Mod 3)) Or ((X = 3 + V Mod 5) And (Y = 14)) Then D := 7;
            If (D = 1) And (H < 25) Then D := 2;
            TB[Y * 16 + X] := D;
          End;
        8 :                                              { caisses }
          Begin
            D := 3;
            If (X = Y) Or (X = 15 - Y) Then D := 4;
            If (Y Mod 5 = 0) Then D := 2;
            If (X < 2) Or (X > 13) Or (Y < 2) Or (Y > 13) Then D := 5;
            If ((X = 1) Or (X = 14)) And ((Y = 1) Or (Y = 14)) Then D := 7;
            TB[Y * 16 + X] := D;
          End;
        9 :                                              { alveoles }
          Begin
            A := X Mod 8; B := (Y + Ord((X Div 8) Mod 2 = 1) * 4) Mod 8;
            If (A = 0) Or (B = 0) Or (A + B = 8) Then D := 1 Else D := 3 + (B * 2 + A) Div 8;
            TB[Y * 16 + X] := Clamp(D, 1, 6);
          End;
      Else
        TB[Y * 16 + X] := 3;
      End;
    End;
End;

{ bords eclaires ou ombres selon les cases vides voisines (Mk : 1 haut,
  2 bas, 4 gauche, 8 droite) }
Procedure WallEdges(Mk : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 15 Do
  Begin
    TB[I] := MinI(TB[I] + 1, 6); TB[I * 16] := MinI(TB[I * 16] + 1, 6);
    TB[15 * 16 + I] := MaxI(TB[15 * 16 + I] - 2, 0); TB[I * 16 + 15] := MaxI(TB[I * 16 + 15] - 2, 0);
  End;
  For I := 0 To 15 Do
  Begin
    If (Mk And 1) <> 0 Then
    Begin
      TB[I] := 7; TB[16 + I] := MaxI(TB[16 + I], 6); TB[32 + I] := MaxI(TB[32 + I], 5);
    End;
    If (Mk And 2) <> 0 Then
    Begin
      TB[15 * 16 + I] := 0; TB[14 * 16 + I] := MinI(TB[14 * 16 + I], 1);
    End;
    If (Mk And 4) <> 0 Then
    Begin
      TB[I * 16] := MaxI(TB[I * 16], 6); TB[I * 16 + 1] := MaxI(TB[I * 16 + 1], 4);
    End;
    If (Mk And 8) <> 0 Then
    Begin
      TB[I * 16 + 15] := 0; TB[I * 16 + 14] := MinI(TB[I * 16 + 14], 2);
    End;
  End;
  If (Mk And 5) = 5 Then TB[0] := 7;
End;

Procedure StoreTile(Id, Base : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 255 Do Atl[Id * 256 + K] := Base + TB[K];
End;

Procedure BuildAtlas(R : LongInt);
Var Mk, X, Y, K, H, A : LongInt;
Begin
  RegionPal(R);
  For Mk := 0 To 15 Do
  Begin
    PaintWall(RegStA[R], Mk And 3);
    WallEdges(Mk);
    StoreTile(AT_WA + Mk, C_WA);
    PaintWall(RegStB[R], Mk And 3);
    WallEdges(Mk);
    StoreTile(AT_WB + Mk, C_WB);
  End;
  { porte fragile : bloc fendu, bord clair }
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      K := 4;
      If (X = 0) Or (Y = 0) Then K := 6;
      If (X = 15) Or (Y = 15) Then K := 1;
      If ((X = Y) Or (X + Y = 15) Or (X = 7) And (Y Mod 4 < 2)) And (X > 1) And (X < 14) Then K := 0;
      If (X = Y + 1) And (X > 1) And (X < 14) Then K := 6;
      TB[Y * 16 + X] := K;
    End;
  StoreTile(AT_FRAG, C_WB);
  For K := 0 To 255 Do
    If (Atl[AT_FRAG * 256 + K] = C_WB + 4) And (K Mod 5 = 0) Then Atl[AT_FRAG * 256 + K] := C_AC + 1;
  { acide (deux images) }
  For A := 0 To 1 Do
    For Y := 0 To 15 Do
      For X := 0 To 15 Do
      Begin
        H := (SinA(X * 32 + A * 64) * 2) Div 256;
        If Y < 2 + H Then K := C_AC + 3
        Else If Y < 5 + H Then K := C_AC + 2
        Else If Hash(X, Y, A) < 40 Then K := C_AC + 2
        Else If Y > 11 Then K := C_AC + 0
        Else K := C_AC + 1;
        Atl[(AT_ACID + A) * 256 + Y * 16 + X] := K;
      End;
  { plate-forme : poutre en treillis }
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      If Y < 2 Then K := 7 Else If Y < 4 Then K := 5 Else If Y > 13 Then K := 2
      Else If ((X + Y) Mod 8 = 0) Or ((X - Y + 16) Mod 8 = 0) Then K := 4 Else K := 0;
      If (K = 0) Then Atl[AT_PLAT * 256 + Y * 16 + X] := C_BG + 1 Else Atl[AT_PLAT * 256 + Y * 16 + X] := C_WB + K;
    End;
  { champ de force (deux images) }
  For A := 0 To 1 Do
    For Y := 0 To 15 Do
      For X := 0 To 15 Do
      Begin
        If ((X + A * 2) Mod 4 = 0) Or (Hash(X, Y + A * 16, 9) < 30) Then K := C_PLASW
        Else If (X + A * 2) Mod 4 = 1 Then K := C_PLASP Else K := C_BG + 2;
        Atl[(AT_FIELD + A) * 256 + Y * 16 + X] := K;
      End;
  { porte de sortie (quatre images) : bandes de lumiere qui montent }
  For A := 0 To 3 Do
    For Y := 0 To 15 Do
      For X := 0 To 15 Do
      Begin
        K := (Y + A * 4) Mod 16;
        If K < 3 Then H := 3 Else If K < 6 Then H := 2 Else If K < 10 Then H := 1 Else H := 0;
        If Hash(X, Y + A * 16, 5) < 18 Then H := 3;
        Atl[(AT_EXIT + A) * 256 + Y * 16 + X] := C_EX + H;
      End;
  { fond : motif 64 x 64 }
  For Y := 0 To 63 Do
    For X := 0 To 63 Do
    Begin
      H := Hash(X, Y, R * 31);
      Case RegBgS[R] Of
        0 :
          Begin
            K := 2;
            If Hash(X Div 8, Y Div 8, R) < 90 Then K := 1;
            If Hash(X Div 3, Y Div 3, R + 7) < 30 Then K := 3;
            If H < 6 Then K := 4;
          End;
        1 :
          Begin
            A := X Mod 32;
            If A < 2 Then K := 1 Else If A < 4 Then K := 4 Else If A < 9 Then K := 3 Else If A < 11 Then K := 1 Else K := 2;
            If (Y Mod 32 = 4) And (A < 11) Then K := 5;
            If (A >= 11) And (H < 10) Then K := 1;
          End;
        2 :
          Begin
            K := 2;
            If (X Mod 32 = 0) Or (Y Mod 32 = 0) Then K := 4;
            If (X Mod 32 = 31) Or (Y Mod 32 = 31) Then K := 0;
            If ((X Mod 32 = 4) Or (X Mod 32 = 27)) And ((Y Mod 32 = 4) Or (Y Mod 32 = 27)) Then K := 5;
          End;
        3 :
          Begin
            A := X Mod 16; Mk := (Y + Ord((X Div 16) Mod 2 = 1) * 8) Mod 16;
            If (A = 0) Or (Mk = 0) Then K := 3 Else K := 1 + Ord(H < 40);
          End;
        4 :
          Begin
            K := 0;
            If H < 3 Then K := 6 Else If H < 7 Then K := 3;
          End;
        5 :
          Begin
            A := (X + Ord((Y Div 16) Mod 2 = 1) * 16) Mod 32;
            If (Y Mod 16 = 15) Or (A = 31) Then K := 0 Else If (Y Mod 16 = 0) Then K := 3 Else K := 2;
          End;
        6 :
          Begin
            K := 1;
            If ((Y Mod 16 = 5) And (X Mod 32 < 20)) Or ((X Mod 32 = 20) And (Y Mod 16 >= 5)) Then K := 3;
            If H < 5 Then K := 2;
          End;
      Else
        K := 1;
      End;
      BgP[Y * 128 + X] := C_BG + K;
      BgP[Y * 128 + X + 64] := C_BG + K;
    End;
  AtlReg := R;
End;

{ ---- dessins (personnages) ---- }

Procedure DecodeArt;
Var I, R, C, Ch, P, Col : LongInt; S : String[32];
Begin
  P := 0;
  For I := 0 To NArt - 1 Do
  Begin
    SprO[I] := P;
    SprX1[I] := 99; SprX2[I] := -1; SprY1[I] := 99; SprY2[I] := -1;
    For R := 0 To ArtH[I] - 1 Do
    Begin
      S := ArtR[ArtS[I] + R];
      For C := 0 To ArtW[I] - 1 Do
      Begin
        Ch := Pos(S[C + 1], ArtLet);
        If Ch > 0 Then
        Begin
          Col := C_SPR + Ch - 1;
          If C < SprX1[I] Then SprX1[I] := C;
          If C > SprX2[I] Then SprX2[I] := C;
          If R < SprY1[I] Then SprY1[I] := R;
          If R > SprY2[I] Then SprY2[I] := R;
        End
        Else Col := C_TRANS;
        SprP[P] := Col;
        Inc(P);
      End;
    End;
  End;
End;

{ dessin Id, coin haut gauche (X, Y) de son cadre ; Mir : miroir,
  Flip : a l'envers, Fl : 1 tout blanc (coup recu) }
Procedure DrawArt(Id, X, Y, Mir, Flip, Fl : LongInt);
Var W, H, R, C, Sr, Col, B, Xa, Xb : LongInt;
Begin
  W := ArtW[Id]; H := ArtH[Id];
  If (X + W < -MG) Or (X >= BW + MG) Or (Y + H < -MG) Or (Y >= BH + MG) Then Exit;
  Xa := 0; Xb := W - 1;
  If X < -MG Then Xa := -MG - X;
  If X + W > BW + MG Then Xb := BW + MG - 1 - X;
  For R := 0 To H - 1 Do
    If (Y + R >= -MG) And (Y + R < BH + MG) Then
    Begin
      If Flip <> 0 Then Sr := SprO[Id] + (H - 1 - R) * W Else Sr := SprO[Id] + R * W;
      B := (Y + R + MG) * FW + X + MG;
      For C := Xa To Xb Do
      Begin
        If Mir <> 0 Then Col := SprP[Sr + W - 1 - C] Else Col := SprP[Sr + C];
        If Col <> C_TRANS Then
        Begin
          If Fl = 1 Then Col := C_WHITE
          Else If Fl = 2 Then Col := C_SHI1;
          Fb[B + C] := Col;
        End;
      End;
    End;
End;

{ dessin agrandi (titre) }
Procedure DrawArt2(Id, X, Y, Mir, Sc : LongInt);
Var W, H, R, C, Col : LongInt;
Begin
  W := ArtW[Id]; H := ArtH[Id];
  For R := 0 To H - 1 Do
    For C := 0 To W - 1 Do
    Begin
      If Mir <> 0 Then Col := SprP[SprO[Id] + R * W + W - 1 - C] Else Col := SprP[SprO[Id] + R * W + C];
      If Col <> C_TRANS Then PRect(X + C * Sc, Y + R * Sc, X + C * Sc + Sc - 1, Y + R * Sc + Sc - 1, Col);
    End;
End;

{ dessin centre sur une boite (Bx, By, Bw, Bh en points de l'image) ;
  Bot : pieds sur le bas de la boite }
Procedure ArtBox(Id, Bx, By, Bw, Bh, Mir, Flip, Bot, Fl : LongInt);
Var X1, X2, X, Y : LongInt;
Begin
  If Mir <> 0 Then
  Begin
    X1 := ArtW[Id] - 1 - SprX2[Id]; X2 := ArtW[Id] - 1 - SprX1[Id];
  End
  Else
  Begin
    X1 := SprX1[Id]; X2 := SprX2[Id];
  End;
  X := Bx + Bw Div 2 - (X1 + X2 + 1) Div 2;
  If Bot <> 0 Then
  Begin
    If Flip <> 0 Then Y := By - (ArtH[Id] - 1 - SprY2[Id]) Else Y := By + Bh - 1 - SprY2[Id];
  End
  Else Y := By + Bh Div 2 - (SprY1[Id] + SprY2[Id] + 1) Div 2;
  DrawArt(Id, X, Y, Mir, Flip, Fl);
End;

{ ==================================================================== }
{ Image du jeu                                                          }
{ ==================================================================== }

Function WallId(C, R : LongInt) : LongInt;
Var Mk, T : LongInt;
Begin
  Mk := 0;
  T := TileAt(C, R - 1); If (T = T_EMPTY) Or (T = T_EXIT) Then Mk := Mk Or 1;
  T := TileAt(C, R + 1); If (T = T_EMPTY) Or (T = T_EXIT) Then Mk := Mk Or 2;
  T := TileAt(C - 1, R); If (T = T_EMPTY) Or (T = T_EXIT) Then Mk := Mk Or 4;
  T := TileAt(C + 1, R); If (T = T_EMPTY) Or (T = T_EXIT) Then Mk := Mk Or 8;
  WallId := Mk;
End;

Procedure CamSnap;
Begin
  CamX := Clamp(PCX - VW Div 2, 0, MaxI(0, MW * TS - VW));
  CamY := Clamp(PCY - VH Div 2, 0, MaxI(0, MH * TS - VH));
End;

Procedure CamFollow;
Var Tx, Ty, D : LongInt;
Begin
  Tx := Clamp(PCX - VW Div 2 + PFace * 48, 0, MaxI(0, MW * TS - VW));
  Ty := Clamp(PCY - VH Div 2 + 8, 0, MaxI(0, MH * TS - VH));
  D := Tx - CamX;
  If Abs(D) > 2 Then CamX := CamX + D Div 6 + Sgn(D) Else CamX := Tx;
  D := Ty - CamY;
  If Abs(D) > 2 Then CamY := CamY + D Div 5 + Sgn(D) Else CamY := Ty;
  { le vehicule reste toujours dans la vue }
  CamX := Clamp(CamX, PCX - VW + 64, PCX - 64);
  CamY := Clamp(CamY, PCY - VH + 48, PCY - 48);
  CamX := Clamp(CamX, 0, MaxI(0, MW * TS - VW));
  CamY := Clamp(CamY, 0, MaxI(0, MH * TS - VH));
End;

Procedure DrawTiles;
Var C, R, C1, C2, R1, R2, Sx, Sy, T, Id, Y, Src, Dst, Bx, By : LongInt;
Begin
  C1 := CamX Div TS; C2 := (CamX + VW - 1) Div TS; R1 := CamY Div TS; R2 := (CamY + VH - 1) Div TS;
  Bx := CamX Div 2; By := CamY Div 2;
  For R := R1 To R2 Do
    For C := C1 To C2 Do
    Begin
      Sx := C * TS - CamX; Sy := R * TS - CamY;
      T := TileAt(C, R);
      Dst := (Sy + MG) * FW + Sx + MG;
      If T = T_EMPTY Then
      Begin
        Src := (Sx + Bx + 6400) Mod 64;
        For Y := 0 To 15 Do
          Move(BgP[((Sy + Y + By + 6400) Mod 64) * 128 + Src], Fb[Dst + Y * FW], 16);
      End
      Else
      Begin
        Case T Of
          T_WALL : Id := AT_WA + WallId(C, R);
          T_WALL2 : Id := AT_WB + WallId(C, R);
          T_FRAG : Id := AT_FRAG;
          T_ACID : Id := AT_ACID + (Frame Div 8 + C) Mod 2;
          T_PLAT : Id := AT_PLAT;
          T_FIELD : Id := AT_FIELD + (Frame Div 3) Mod 2;
          T_EXIT : Id := AT_EXIT + (Frame Div 4) Mod 4;
        Else
          Id := AT_WA;
        End;
        Src := Id * 256;
        For Y := 0 To 15 Do Move(Atl[Src + Y * 16], Fb[Dst + Y * FW], 16);
      End;
    End;
End;

{ position d'un personnage dans l'image }
Function SXp(X : LongInt) : LongInt;
Begin
  SXp := X - CamX;
End;

Function SYp(Y : LongInt) : LongInt;
Begin
  SYp := Y - CamY;
End;

Procedure DrawBoss(I : LongInt);
Var Cx, Cy, K, A, R, C : LongInt;
Begin
  Cx := SXp(EX[I] Div FX + 28); Cy := SYp(EY[I] Div FX + 28);
  If EFl[I] > 0 Then C := C_WHITE Else C := C_SPR + Pos('P', ArtLet) - 1;
  PDisc(Cx, Cy, 26, C_SPR + Pos('D', ArtLet) - 1);
  PRing(Cx, Cy, 26, C_SPR + Pos('g', ArtLet) - 1, 2);
  PRing(Cx, Cy, 25, C_SPR + Pos('l', ArtLet) - 1, 3);
  { plaques qui tournent }
  For K := 0 To 7 Do
  Begin
    A := K * 32 + ET[I] * 2;
    PDisc(Cx + CosA(A) * 22 Div 256, Cy + SinA(A) * 22 Div 256, 5, C_SPR + Pos('g', ArtLet) - 1);
    PDisc(Cx + CosA(A) * 22 Div 256, Cy + SinA(A) * 22 Div 256, 3, C_SPR + Pos('l', ArtLet) - 1);
  End;
  { coeur }
  R := 11 + SinA(ET[I] * 8) * 2 Div 256;
  PDisc(Cx, Cy, R, C);
  PDisc(Cx, Cy, R - 4, C_PLASP);
  PDisc(Cx, Cy, R - 8, C_PLASW);
  PDisc(Cx + (PCX - (EX[I] Div FX + 28)) Div 40, Cy + (PCY - (EY[I] Div FX + 28)) Div 40, 2, C_BLACK);
End;

Procedure DrawEnt(I : LongInt);
Var K, X, Y, Fl, A, Fr, R, C : LongInt;
Begin
  K := EK[I];
  X := SXp(EX[I] Div FX); Y := SYp(EY[I] Div FX);
  If (X < -80) Or (X > VW + 80) Or (Y < -80) Or (Y > VH + 80) Then Exit;
  If EFl[I] > 0 Then Fl := 1 Else Fl := 0;
  Fr := (ET[I] Div 8) Mod 2;
  Case K Of
    EK_CRAWL : ArtBox(A_CR0 + Fr, X, Y, EW[I], EH[I], Ord(EDir[I] < 0), 0, 1, Fl);
    EK_FLOAT : ArtBox(A_FL0 + (ET[I] Div 10) Mod 2, X, Y, EW[I], EH[I], 0, 0, 0, Fl);
    EK_TURRET : ArtBox(A_TU0 + (ET[I] Div 16) Mod 2, X, Y, EW[I], EH[I], Ord(EDir[I] < 0), EB[I], 1, Fl);
    EK_SWARM : ArtBox(A_SW0 + (ET[I] Div 3) Mod 2, X, Y, EW[I], EH[I], Ord(EVX[I] < 0), 0, 0, Fl);
    EK_MINE : ArtBox(A_MI0 + (ET[I] Div 12) Mod 2, X, Y, EW[I], EH[I], 0, 0, 0, Fl);
    EK_SENT : ArtBox(A_SE0, X, Y, EW[I], EH[I], 0, 0, 1, Fl);
    EK_BOSS : DrawBoss(I);
    EK_CAPS : ArtBox(A_CA0, X, Y, EW[I], EH[I], 0, 0, 0, 0);
    EK_SHOT :
      Begin
        If (ET[I] Div 2) Mod 2 = 0 Then C := C_PLASP Else C := C_BOOMO;
        PDisc(X + 3, Y + 3, 3, C);
        PDisc(X + 3, Y + 3, 1, C_PLASW);
      End;
    EK_BOOM :
      Begin
        A := ET[I]; R := A * (3 + EA[I] * 2) Div 2 + 3;
        If A < 4 Then C := C_WHITE Else If A < 8 Then C := C_BOOMY Else If A < 12 Then C := C_BOOMO
        Else If A < 16 Then C := C_BOOMR Else C := C_BOOMD;
        X := SXp(EX[I] Div FX); Y := SYp(EY[I] Div FX);
        If A < 10 Then PDisc(X, Y, R Div 2, C);
        PRing(X, Y, R, C, 4);
        PRing(X, Y, R - 2, C_BOOMR, 6);
        If EA[I] > 0 Then PRing(X, Y, R Div 2 + 4, C_BOOMY, 5);
      End;
    EK_SPARK :
      Begin
        Case EA[I] Of
          0 : C := C_BOOMY;
          1 : C := C_BOOMO;
          2 : C := C_WHITE;
        Else
          C := C_BOOMR;
        End;
        X := SXp(EX[I] Div FX); Y := SYp(EY[I] Div FX);
        PRect(X, Y, X + 1, Y + 1, C);
      End;
  End;
End;

{ rayon : coeur blanc, bords colores ; le laser du robot fait un coude }
Procedure DrawBeams;
Var I, X1, Y1, X2, Y2, Mx, My, C : LongInt;
Begin
  For I := 0 To BeamN - 1 Do
  Begin
    X1 := SXp(BeamX1[I]); Y1 := SYp(BeamY1[I]); X2 := SXp(BeamX2[I]); Y2 := SYp(BeamY2[I]);
    If BeamK[I] = 2 Then C := C_JBEAM Else C := C_BEAMC;
    If BeamK[I] = 1 Then
    Begin
      { laser a recherche de chaleur : part droit puis tourne vers la cible }
      Mx := X1 + Sgn(X2 - X1 + PFace) * MinI(24, Abs(X2 - X1) Div 2);
      My := Y1 + CRnd(5) - 2;
      PLine(Mx, My - 1, X2, Y2 - 1, C_BEAMB); PLine(Mx, My + 1, X2, Y2 + 1, C_BEAMB);
      PLine(X1, Y1 - 1, Mx, My - 1, C); PLine(X1, Y1 + 1, Mx, My + 1, C);
      PLine(X1, Y1, Mx, My, C_BEAMW); PLine(Mx, My, X2, Y2, C_BEAMW);
      PDisc(X2, Y2, 3, C_BEAMC); PDisc(X2, Y2, 1, C_WHITE);
    End
    Else
    Begin
      If Abs(X2 - X1) >= Abs(Y2 - Y1) Then
      Begin
        PLine(X1, Y1 - 1, X2, Y2 - 1, C); PLine(X1, Y1 + 1, X2, Y2 + 1, C);
      End
      Else
      Begin
        PLine(X1 - 1, Y1, X2 - 1, Y2, C); PLine(X1 + 1, Y1, X2 + 1, Y2, C);
      End;
      PLine(X1, Y1, X2, Y2, C_BEAMW);
      PDisc(X2, Y2, 2, C);
    End;
  End;
End;

Procedure DrawPlayer;
Var X, Y, Bx, By, Mir, Id, Fl, A, K, Cx, Cy : LongInt;
Begin
  If PMode = M_DEAD Then Exit;
  Bx := SXp(PX Div FX); By := SYp(PY Div FX);
  If (InvT > 0) And (ShieldT = 0) And ((InvT Div 3) Mod 2 = 1) Then Fl := 1 Else Fl := 0;
  Mir := Ord(PFace < 0);
  If TransT > 0 Then
  Begin
    If TransTo = M_JET Then
    Begin
      If TransT > 6 Then K := 0 Else If TransT > 3 Then K := 1 Else K := 2;
    End
    Else
    Begin
      If TransT > 6 Then K := 2 Else If TransT > 3 Then K := 1 Else K := 0;
    End;
    Case K Of
      0 :
        If PMode = M_JET Then ArtBox(A_T1, Bx - 4, By + JetH + 6 - 32, 32, 32, Mir, 0, 1, Fl)
        Else ArtBox(A_T1, Bx, By, RobW, RobH, Mir, 0, 1, Fl);
      1 :
        If PMode = M_JET Then ArtBox(A_T2, Bx, By, JetW, JetH, Mir, 0, 0, Fl)
        Else ArtBox(A_T2, Bx, By + 8, RobW, RobH - 8, Mir, 0, 0, Fl);
      2 :
        If PMode = M_JET Then ArtBox(A_JL, Bx, By, JetW, JetH, Mir, 0, 0, Fl)
        Else ArtBox(A_RS, Bx, By, RobW, RobH, Mir, 0, 1, Fl);
    End;
  End
  Else If PMode = M_ROBOT Then
  Begin
    If PGnd = 0 Then Id := A_RW1
    Else If (WalkFr = 0) Or (PVX = 0) Then Id := A_RS
    Else Id := A_RW1 + (WalkFr Div 5) Mod 3;
    { le corps est a gauche du dessin (le canon depasse a droite) }
    If Mir = 0 Then X := Bx - 2 Else X := Bx + 2;
    ArtBox(Id, X, By, RobW, RobH, Mir, 0, 1, Fl);
  End
  Else
  Begin
    If Hy < 0 Then Id := A_JU Else If Hy > 0 Then Id := A_JD Else Id := A_JL;
    If Hx = 0 Then
    Begin
      If Hy < 0 Then Id := A_JU Else Id := A_JD;
    End;
    ArtBox(Id, Bx, By, JetW, JetH, Mir, 0, 0, Fl);
    { flamme du reacteur }
    If (Frame Mod 2 = 0) And (JetSpd > 16) Then
    Begin
      If Mir = 0 Then X := Bx - 7 Else X := Bx + JetW + 4;
      Y := By + JetH Div 2 - Hy * 3;
      PRect(X, Y, X + 2, Y + 1, C_BOOMY);
      PPix(X - 2 + Mir * 5, Y, C_BOOMO);
    End;
  End;
  { bouclier }
  If (ShieldT > 0) And ((ShieldT > 60) Or ((ShieldT Div 4) Mod 2 = 0)) Then
  Begin
    Cx := Bx + PWd Div 2; Cy := By + PHt Div 2;
    A := Frame * 6;
    For K := 0 To 47 Do
    Begin
      X := Cx + CosA(A + K * 16 Div 3) * (PWd Div 2 + 10) Div 256;
      Y := Cy + SinA(A + K * 16 Div 3) * (PHt Div 2 + 10) Div 256;
      If K Mod 3 = 0 Then PPix(X, Y, C_WHITE) Else If K Mod 2 = 0 Then PPix(X, Y, C_SHI1) Else PPix(X, Y, C_SHI2);
    End;
  End;
End;

{ ---- tableau de bord ---- }

Procedure DrawBar(X, Y, W, H, V, Mx, C, Bk : LongInt);
Var F : LongInt;
Begin
  PRect(X - 1, Y - 1, X + W, Y + H, C_HUDLN);
  PRect(X, Y, X + W - 1, Y + H - 1, Bk);
  If Mx <= 0 Then Mx := 1;
  F := Clamp(V * W Div Mx, 0, W);
  If F > 0 Then
  Begin
    PRect(X, Y, X + F - 1, Y + H - 1, C);
    PRect(X, Y, X + F - 1, Y, C_WHITE);
  End;
End;

Procedure DrawHud;
Var Y0, C : LongInt; S : String;
Begin
  Y0 := VH;
  PRect(0, Y0, BW - 1, BH - 1, C_HUDBG);
  PRect(0, Y0, BW - 1, Y0, C_HUDLN);
  PRect(0, Y0 + 1, BW - 1, Y0 + 1, C_G1 + 1);
  { energie }
  DText(8, Y0 + 7, #144'NERGIE', C_HUDLB, 2);
  If Energy * 4 < EnMax Then C := C_HUDR Else If Energy * 2 < EnMax Then C := C_YEL Else C := C_GREEN;
  If (Energy < 25) And ((Frame Div 6) Mod 2 = 0) Then C := C_WHITE;
  DrawBar(112, Y0 + 8, 200, 12, Energy, EnMax, C, C_G1);
  DText(330, Y0 + 7, ZStr(Energy, 3), C_HUDV, 2);
  { score }
  DText(386, Y0 + 7, 'SCORE', C_HUDLB, 2);
  DText(470, Y0 + 7, ZStr(Score, 7), C_HUDV, 2);
  { bouclier, ENMAX, region }
  DText(8, Y0 + 28, 'BOUCLIER', C_HUDLB, 2);
  DrawBar(126, Y0 + 29, 112, 12, ShieldT, ShieldTime, C_HUDB, C_G1);
  DText(252, Y0 + 28, 'ENMAX', C_HUDLB, 2);
  DText(330, Y0 + 28, ZStr(EnMax, 3), C_HUDV, 2);
  DText(386, Y0 + 28, 'R'#144'GION', C_HUDLB, 2);
  DText(476, Y0 + 28, ZStr(CurReg, 2), C_HUDV, 2);
  If PMode = M_JET Then S := 'AVION' Else S := 'ROBOT';
  PRect(515, Y0 + 27, 569, Y0 + 43, C_HUDLN);
  PRect(516, Y0 + 28, 568, Y0 + 42, C_G1);
  DText(525, Y0 + 32, S, C_HUDV, 1);
End;

{ boite au milieu de la vue }
Procedure DrawBox(X1, Y1, X2, Y2 : LongInt);
Begin
  PShade(X1, Y1, X2, Y2);
  PFrame(X1, Y1, X2, Y2, C_HUDLB, C_DGREEN);
  PFrame(X1 + 2, Y1 + 2, X2 - 2, Y2 - 2, C_DGREEN, C_HUDLB);
End;

Procedure RenderPlay;
Var I, K : LongInt; S : String;
Begin
  If AtlReg <> CurReg Then BuildAtlas(CurReg);
  Inc(Frame);
  CamFollow;
  DrawTiles;
  For K := 0 To 1 Do
    For I := 0 To MaxE - 1 Do
      If EK[I] <> 0 Then
        If (K = 0) = ((EK[I] < EK_SHOT) Or (EK[I] = EK_CAPS)) Then DrawEnt(I);
  DrawPlayer;
  DrawBeams;
  DrawHud;
  If (St = ST_CLEAR) And (NoBanner = 0) Then
  Begin
    DrawBox(128, 100, 447, 200);
    CText(116, 'R'#144'GION ' + ZStr(CurReg, 2) + ' TERMIN'#144'E', C_HUDV, 2);
    CText(146, 'BONUS ' + IStr(ClearBonus), C_HUDLB, 2);
    If CurReg < NReg Then S := 'ENMAX +5' Else S := 'LE MONDE INTERDIT EST LIBRE';
    CText(174, S, C_HUDB, 1);
  End;
End;

{ ---- ecrans ---- }

Procedure InitStars;
Var I : LongInt;
Begin
  StarN := 90;
  For I := 0 To StarN - 1 Do
  Begin
    StarX[I] := CRnd(BW); StarY[I] := CRnd(BH); StarC[I] := CRnd(3);
  End;
End;

Procedure DrawStars(Sp : LongInt);
Var I, X, C : LongInt;
Begin
  For I := 0 To StarN - 1 Do
  Begin
    X := (StarX[I] - Frame * (StarC[I] + 1) * Sp Div 4 + BW * 64) Mod BW;
    Case StarC[I] Of
      0 : C := C_G1 + 3;
      1 : C := C_G1 + 5;
    Else
      C := C_WHITE;
    End;
    PPix(X, StarY[I], C);
  End;
End;

{ fond de l'ecran titre : ciel etoile et grille en perspective }
Procedure DrawGridBg;
Var Y, K, X, Z, Yh : LongInt;
Begin
  For Y := 0 To 235 Do
    PRect(0, Y, BW - 1, Y, 128 + Y * 15 Div 235);
  DrawStars(1);
  Yh := 236;
  PRect(0, Yh, BW - 1, BH - 1, C_TI + 7);
  PRect(0, Yh, BW - 1, Yh, C_TI + 10);
  { lignes qui fuient vers l'horizon }
  For K := -12 To 12 Do PLine(BW Div 2 + K * 18, Yh, BW Div 2 + K * 110, BH - 1, C_TI + 9);
  { lignes horizontales qui avancent }
  For K := 0 To 9 Do
  Begin
    Z := (K * 16 + (Frame Mod 16)) ;
    Y := Yh + Z * Z Div 120;
    If Y < BH Then PRect(0, Y, BW - 1, Y, C_TI + 8 + Ord(Z > 80));
  End;
  { soleil couchant derriere l'horizon }
  For Y := 0 To 30 Do
  Begin
    X := 0;
    While (X + 1) * (X + 1) + (30 - Y) * (30 - Y) <= 900 Do Inc(X);
    If (Y Mod 6) < 4 Then PRect(BW Div 2 - X, Yh - 31 + Y, BW Div 2 + X, Yh - 31 + Y, C_TI + 18 + Y Div 5);
  End;
End;

Var
  HsS, HsR : Array[0..4] Of LongInt;
  HsD : Array[0..4] Of LongInt;
  TitleSel : LongInt;

Procedure DrawTitle;
Var I, X, Y : LongInt; S : String;
Begin
  Inc(Frame);
  DrawGridBg;
  { logo : ombre puis degrade }
  X := (BW - TextW('ZEROXDER', 6)) Div 2;
  DText(X + 5, 34 + 5, 'ZEROXDER', C_TI + 7, 6);
  DText(X + 3, 34 + 3, 'ZEROXDER', C_TI + 5, 6);
  DTextG(X, 34, 'ZEROXDER', C_TI, 6);
  CText(86, 'LE MONDE INTERDIT', C_TI + 13, 2);
  { le ZX-1 : robot et avion }
  DrawArt2(A_RS, 40, 118, 0, 2);
  DrawArt2(A_JL, 462, 130 + SinA(Frame * 4) * 6 Div 256, 1, 2);
  DText(48, 186, 'ROBOT', C_TI + 2, 1);
  DText(478, 186, 'AVION', C_TI + 2, 1);
  { meilleurs pilotes }
  CText(120, 'MEILLEURS PILOTES', C_HUDLB, 1);
  For I := 0 To 4 Do
  Begin
    If HsS[I] > 0 Then S := IStr(I + 1) + '.  ' + ZStr(HsS[I], 7) + '   R'#144'GION ' + ZStr(HsR[I], 2)
    Else S := IStr(I + 1) + '.  -------   ---------';
    DText((BW - TextW(S, 1)) Div 2, 136 + I * 12, S, C_HUDV, 1);
  End;
  If (Frame Div 20) Mod 2 = 0 Then CText(270, 'ENTR'#144'E : NOUVELLE PARTIE', C_WHITE, 2);
  CText(298, 'D : D'#144'MONSTRATION    F1 : R'#212'GLES', C_TI + 2, 1);
  S := 'R'#144'GION DE D'#144'PART : ' + ZStr(TitleSel, 2) + '  ' + RegName[TitleSel];
  CText(314, S, C_TI + 14, 1);
  CText(346, 'OS2-ZERO  -  2026', C_TI + 14, 1);
End;

Procedure DrawIntro(T : LongInt);
Var S : String;
Begin
  Inc(Frame);
  PRect(0, 0, BW - 1, BH - 1, C_TI + 11);
  DrawStars(2);
  CText(70, 'R'#144'GION ' + ZStr(CurReg, 2), C_WHITE, 4);
  BuildAtlas(CurReg);
  CText(130, RegName[CurReg], C_AC + 3, 2);
  CText(166, RegText[CurReg], C_HUDV, 1);
  DrawArt(A_RS, BW Div 2 - 12, 196, 0, 0, 0);
  PRect(BW Div 2 - 60, 228, BW Div 2 + 60, 231, C_WA + 5);
  PRect(BW Div 2 - 60, 232, BW Div 2 + 60, 238, C_WA + 2);
  S := #144'NERGIE ' + ZStr(Energy, 3) + '   ENMAX ' + ZStr(EnMax, 3);
  CText(258, S, C_HUDLB, 2);
  If (T Div 12) Mod 2 = 0 Then CText(300, 'PR'#144'PAREZ-VOUS...', C_WHITE, 2);
End;

Procedure DrawOverlay(Win : Boolean);
Begin
  DrawBox(64, 70, 511, 250);
  If Win Then
  Begin
    CText(88, 'MISSION ACCOMPLIE', C_HUDLB, 3);
    CText(128, 'LE GARDIEN DU NOYAU EST D'#144'TRUIT.', C_HUDV, 1);
    CText(142, 'LE MONDE INTERDIT EST LIBRE.', C_HUDV, 1);
  End
  Else
  Begin
    CText(88, 'MISSION TERMIN'#144'E', C_HUDR, 3);
    CText(128, 'LE ZEROXDER ZX-1 EST D'#144'TRUIT.', C_HUDV, 1);
    CText(142, 'IL N''Y AURA PAS DE REMPLACEMENT.', C_HUDV, 1);
  End;
  CText(170, 'SCORE ' + ZStr(Score, 7) + '    R'#144'GION ' + ZStr(CurReg, 2), C_WHITE, 2);
  CText(206, 'ENTR'#144'E : RETOUR AU TITRE', C_TI + 2, 1);
  CText(222, 'F2 : NOUVELLE PARTIE', C_TI + 2, 1);
End;

Procedure DrawPause;
Begin
  DrawBox(188, 120, 387, 196);
  CText(134, 'PAUSE', C_WHITE, 3);
  CText(172, 'ENTR'#144'E OU P : REPRENDRE', C_HUDLB, 1);
End;

{$IFDEF OS2PC}
{ ==================================================================== }
{ Presentation Manager : fenetre, image, sons, manette (OS2PC)          }
{ ==================================================================== }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035;
  WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_TAB = $06; VK_NEWLINE = $08; VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  { commandes des menus }
  CM_NEW = 101; CM_PAUSE = 102; CM_DEMO = 103; CM_SCORES = 104; CM_QUIT = 105;
  CM_SOUND = 201; CM_SPD1 = 211; CM_SPD2 = 212; CM_SPD3 = 213; CM_REG1 = 221;   { 221..236 }
  CM_RULES = 301; CM_KEYS = 302; CM_WORLD = 303; CM_ABOUT = 304;
  CM_PADUSE = 401; CM_PADVIB = 402;
  CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, zone morte du stick }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 9000;
  { fenetre }
  OX = 8; OY = 6; StatH = 22;
  CWant = BW + 2 * OX; CHWant = BH + 2 * OY + StatH;
  { ecrans }
  SC_TITLE = 1; SC_INTRO = 2; SC_PLAY = 3; SC_OVER = 4; SC_WIN = 5;

Var
  InDlg, MenuOn : LongInt;
  Hab, Hmq, Frm, Client, Dummy, CW, CH, Hps : LongInt;
  F24 : Array[0..BW * BH * 3 + 7] Of Byte;
  Bmi24 : Array[0..15] Of Byte;
  Lut : Array[0..255] Of LongInt;
  Qmsg : Array[0..7] Of LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Msg, LastMsg : String;
  { options et etat du programme }
  SoundOn, SpeedOpt, MaxReached, Scr, ScrT, Paused, OptReg, OptEnergy, NoIni, Tick, StepAcc, LastMs : LongInt;
  IniPath : String;
  IniBuf : Array[0..2047] Of Byte;
  IniLen : LongInt;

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
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function KrnKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function MdmPlay(PData, Bytes, Rate, Bits, Ch : LongInt) : LongInt; External 'MDM' Name 'MDMPLAY';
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
  WrB(A, V And 255); WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt);
Begin
  WrW(A, V And $FFFF); WrW(A + 2, (V Shr 16) And $FFFF);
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

{ journal : port serie COM1 (/TEST) }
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

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx : LongInt;
  PadConn, PadPrev, PadMsgT, RumbleT, RumbleBig : LongInt;
  PadB, PadHx, PadHy, PadEv : LongInt;
  PadMsg : String;
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  GpInf : Array[0..511] Of Byte;       { TGpInfo }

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

Procedure PadLoad;
Var Fail : Array[0..63] Of Byte; R : LongInt;
Begin
  PadOk := 0; PadErr := 0; GpMod := 0;
  FnOpen := 0; FnClose := 0; FnCount := 0; FnPoll := 0; FnInfo := 0; FnRumble := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := GpProc('GpOpen'); FnClose := GpProc('GpClose'); FnCount := GpProc('GpCount');
  FnPoll := GpProc('GpPoll'); FnInfo := GpProc('GpInfo'); FnRumble := GpProc('GpRumble');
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

Function PadReady : Boolean;
Begin
  PadReady := (PadOk <> 0) And (PadUse <> 0) And (PadConn <> 0);
End;

Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) Then Dummy := GpCall(FnRumble, PadIdx, 0, 0);
  RumbleT := 0; RumbleBig := 0;
End;

Procedure PadRumble(L, R, T, Big : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Then Exit;
  If (DemoOn <> 0) Or (TestMode <> 0) Then Exit;
  If (RumbleT > 0) And (RumbleBig <> 0) And (Big = 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T; RumbleBig := Big;
End;

Procedure PadSay(S : String);
Begin
  PadMsg := S; PadMsgT := 100;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frm, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

{ messages de plus de 255 caracteres }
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
  Inc(InDlg);
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frm, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

{ ==================================================================== }
{ Sons (MDM.DLL)                                                        }
{ ==================================================================== }

Const
  SndRate = 11025;

Var
  SndBuf : Array[0..99999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd : LongInt;

Procedure SndBegin(N : LongInt);
Begin
  SndOfs[N] := NSndBuf; SndLen[N] := 0; SndPri[N] := SndPrio;
End;

{ note carree (F1 -> F2 Hz), Ms millisecondes }
Procedure AddTone(N, F1, F2, Ms, Vol, Duty : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If K < 30 Then Env := K * 255 Div 30 Else Env := 255 * (Len - K) Div (Len - 30 + 1);
    If Env > 255 Then Env := 255;
    If Ph < Duty Then V := Vol Else V := -Vol;
    SndBuf[NSndBuf + K] := 128 + V * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

Procedure AddRest(N, Ms : LongInt);
Var K, Len : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  For K := 0 To Len - 1 Do SndBuf[NSndBuf + K] := 128;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

{ bruit (Hold : echantillons tenus, plus grand = plus grave) }
Procedure AddNoise(N, Ms, Vol, Hold : LongInt);
Var K, Len, V, Env, S, Cnt : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  S := 12345 + N * 77; V := 0; Cnt := 0;
  For K := 0 To Len - 1 Do
  Begin
    If Cnt <= 0 Then
    Begin
      S := (S * 1103515245 + 12345) And $7FFFFFFF;
      V := ((S Shr 16) Mod (2 * Vol + 1)) - Vol;
      Cnt := Hold + K * Hold Div Len;
    End;
    Dec(Cnt);
    Env := 255 * (Len - K) Div Len;
    SndBuf[NSndBuf + K] := 128 + V * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

{ suite de notes : paires (note, duree) ; 'a'..'z' = demi-tons a partir
  de do 4 (262 Hz), 'A'.. au-dessus, '-' : silence ; duree en unites de Un ms }
Procedure AddTune(N : LongInt; S : String; Un, Vol : LongInt);
Var I, F, D, K, M : LongInt;
Begin
  I := 1;
  While I < Length(S) Do
  Begin
    D := (Ord(S[I + 1]) - 48) * Un;
    If S[I] = '-' Then AddRest(N, D)
    Else
    Begin
      F := 262;
      If S[I] >= 'a' Then M := Ord(S[I]) - 97 Else M := Ord(S[I]) - 65 + 26;
      For K := 1 To M Do F := F * 1059 Div 1000;
      AddTone(N, F, F, D, Vol, 24576);
    End;
    I := I + 2;
  End;
End;

Function SndNow : LongInt;
Begin
  SndNow := KTicks;
End;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (N < 0) Or (N >= NSnd) Then Exit;
  If (DemoOn <> 0) And (N <> SND_START) Then Exit;
  If SndLen[N] = 0 Then Exit;
  T := SndNow;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 0; SndBegin(SND_LASER); AddTone(SND_LASER, 2400, 900, 45, 14, 32768);
  SndBegin(SND_HIT); AddTone(SND_HIT, 1400, 1100, 25, 16, 16384);
  SndBegin(SND_JUMP); AddTone(SND_JUMP, 220, 520, 110, 20, 24576);
  SndBegin(SND_BUMP); AddNoise(SND_BUMP, 70, 50, 12);
  SndBegin(SND_ESHOT); AddTone(SND_ESHOT, 600, 300, 80, 16, 16384);
  SndPrio := 1; SndBegin(SND_BOOM); AddNoise(SND_BOOM, 220, 70, 5);
  SndBegin(SND_DENY); AddTone(SND_DENY, 180, 160, 120, 22, 32768);
  SndBegin(SND_FRAG); AddNoise(SND_FRAG, 260, 70, 9);
  SndPrio := 2; SndBegin(SND_TRANS); AddTone(SND_TRANS, 300, 1500, 260, 20, 16384);
  SndBegin(SND_TRANSB); AddTone(SND_TRANSB, 1500, 300, 260, 20, 16384);
  SndBegin(SND_SHIELD); AddTone(SND_SHIELD, 800, 1200, 80, 18, 32768); AddTone(SND_SHIELD, 1200, 1800, 120, 18, 32768);
  SndBegin(SND_HURT); AddTone(SND_HURT, 700, 200, 200, 26, 24576);
  SndBegin(SND_CAPS); AddTune(SND_CAPS, 'm1q1t1y2', 60, 22);
  SndBegin(SND_ALARM); AddTone(SND_ALARM, 1800, 1800, 70, 18, 32768); AddRest(SND_ALARM, 50);
  AddTone(SND_ALARM, 1800, 1800, 70, 18, 32768);
  SndPrio := 3; SndBegin(SND_BIGBOOM); AddNoise(SND_BIGBOOM, 700, 90, 14);
  SndBegin(SND_ENMAX); AddTune(SND_ENMAX, 'h1l1o1t1o1t1y3', 60, 22);
  SndBegin(SND_PAUSE); AddTune(SND_PAUSE, 't1o1t2', 50, 18);
  SndBegin(SND_START); AddTune(SND_START, 'h2h1l1o2l1o1t4', 80, 20);
  SndPrio := 4; SndBegin(SND_CLEAR); AddTune(SND_CLEAR, 'h1l1o1t1-1o1t1y4', 90, 22);
  SndBegin(SND_OVER); AddTune(SND_OVER, 't3o3l3h2g2f2e6', 120, 24);
  SndBegin(SND_WIN); AddTune(SND_WIN, 'h2l2o2t3o1t2y2t2y6', 110, 22);
  SndPrio := 0;
End;

Procedure SndHook(N : LongInt);
Begin
  PlaySnd(N);
End;

Procedure RumbleHook(N : LongInt);
Begin
  Case N Of
    RB_DIE : PadRumble(65535, 65535, 20, 1);
    RB_HURT : PadRumble(40000, 50000, 8, 1);
    RB_BOOM : PadRumble(30000, 20000, 6, 0);
    RB_TRANS : PadRumble(10000, 30000, 4, 0);
    RB_CLEAR : PadRumble(30000, 30000, 10, 1);
  End;
End;

{ ==================================================================== }
{ Options et meilleurs scores (ZEROXDER.INI)                            }
{ ==================================================================== }

Procedure IniPathSet;
Var S : String; K : LongInt;
Begin
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, K) Else S := 'C:\';
  IniPath := S + 'ZEROXDER.INI';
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
  IniPut('[Zeroxder]');
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Vitesse=' + IStr(SpeedOpt));
  IniPut('Region=' + IStr(TitleSel));
  IniPut('Atteinte=' + IStr(MaxReached));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  For K := 0 To 4 Do
    If HsS[K] > 0 Then IniPut('Score' + IStr(K + 1) + '=' + IStr(HsS[K]) + ',' + IStr(HsR[K]) + ',' + IStr(HsD[K]));
  H := 0; Act := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Dummy := DosWrite(H, LongInt(@IniBuf), IniLen, LongInt(@Act));
  Dummy := DosClose(H);
End;

Procedure IniLine(S : String);
Var Key, V1 : String; P, V, Er, K, Q, A, B : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := Copy(S, 1, P - 1);
  For K := 1 To Length(Key) Do Key[K] := UpCase(Key[K]);
  V1 := Copy(S, P + 1, 60);
  If (Copy(Key, 1, 5) = 'SCORE') And (Length(Key) = 6) Then
  Begin
    K := Ord(Key[6]) - 49;
    If (K < 0) Or (K > 4) Then Exit;
    Q := Pos(',', V1);
    If Q = 0 Then Exit;
    Val(Copy(V1, 1, Q - 1), V, Er);
    If Er <> 0 Then Exit;
    V1 := Copy(V1, Q + 1, 60);
    Q := Pos(',', V1);
    If Q = 0 Then Exit;
    Val(Copy(V1, 1, Q - 1), A, Er);
    If Er <> 0 Then Exit;
    Val(Copy(V1, Q + 1, 20), B, Er);
    If Er <> 0 Then Exit;
    HsS[K] := MaxI(V, 0); HsR[K] := Clamp(A, 1, NReg); HsD[K] := B;
    Exit;
  End;
  Val(V1, V, Er);
  If Er <> 0 Then Exit;
  If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'VITESSE' Then SpeedOpt := Clamp(V, 0, 2)
  Else If Key = 'REGION' Then TitleSel := Clamp(V, 1, NReg)
  Else If Key = 'ATTEINTE' Then MaxReached := Clamp(V, 1, NReg)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0);
End;

Procedure LoadIni;
Var H, Act, K : LongInt; S : String;
Begin
  H := 0; Act := 0; IniLen := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  If DosRead(H, LongInt(@IniBuf), SizeOf(IniBuf), LongInt(@IniLen)) <> 0 Then IniLen := 0;
  Dummy := DosClose(H);
  If (IniLen < 0) Or (IniLen > SizeOf(IniBuf)) Then IniLen := 0;
  S := '';
  For K := 0 To IniLen Do
    If (K = IniLen) Or (IniBuf[K] = 13) Or (IniBuf[K] = 10) Then
    Begin
      If S <> '' Then IniLine(S);
      S := '';
    End
    Else If Length(S) < 80 Then S := S + Chr(IniBuf[K]);
  If TitleSel > MaxReached Then TitleSel := MaxReached;
End;

{ partie finie : place dans les meilleurs scores }
Procedure AddHigh;
Var K, J : LongInt; T : Array[0..15] Of Byte;
Begin
  If (DemoOn <> 0) Or (Score <= 0) Or (Cheat <> 0) Then Exit;
  K := 0;
  While (K < 5) And (HsS[K] >= Score) Do Inc(K);
  If K >= 5 Then Exit;
  For J := 4 DownTo K + 1 Do
  Begin
    HsS[J] := HsS[J - 1]; HsR[J] := HsR[J - 1]; HsD[J] := HsD[J - 1];
  End;
  FillChar(T, SizeOf(T), 0);
  Dummy := DosGetDateTime(LongInt(@T));
  HsS[K] := Score; HsR[K] := CurReg;
  HsD[K] := (T[6] + T[7] * 256) * 10000 + T[5] * 100 + T[4];
  SaveIni;
End;

{ ==================================================================== }
{ Deroulement de la partie                                              }
{ ==================================================================== }

Var
  KeyHold : Array[0..1] Of LongInt;
  FireHold, Latch, FirstHold, RepHold, TypeOld, TypeOn : LongInt;
  EvPend, KHx, KHy, KHSet, FirePrev : LongInt;

Procedure ClearKeys;
Begin
  KeyHold[0] := 0; KeyHold[1] := 0; FireHold := 0; Latch := 0;
  EvPend := 0; KHSet := 0; FirePrev := 0;
End;

Procedure GoTitle;
Begin
  Scr := SC_TITLE; ScrT := 0; Paused := 0;
  DemoOn := 0; Cheat := 0;
  If TitleSel > MaxReached Then TitleSel := MaxReached;
End;

Procedure GoIntro;
Begin
  Scr := SC_INTRO; ScrT := 0; Paused := 0;
  StartRegion(CurReg);
  If CurReg > MaxReached Then
  Begin
    MaxReached := CurReg;
    SaveIni;
  End;
  Snd(SND_START);
End;

Procedure StartPlay;
Begin
  Scr := SC_PLAY; ScrT := 0;
  CamSnap;
  ClearKeys;
  StepAcc := 0; LastMs := KTicks;
End;

Procedure NewGame;
Begin
  DemoOn := 0; Cheat := 0;
  Score := 0; Kills := 0;
  If OptReg > 0 Then
  Begin
    CurReg := OptReg;
    OptReg := 0;
  End
  Else CurReg := TitleSel;
  EnMax := 100 + (CurReg - 1) * 5;
  Energy := EnMax;
  If OptEnergy > 0 Then
  Begin
    Energy := MinI(OptEnergy, EnMax);
    OptEnergy := 0;
  End;
  GoIntro;
End;

Procedure StartDemo;
Begin
  DemoOn := 1; Cheat := 1; DemoT := 0;
  Score := 0; Kills := 0; EnMax := 100; Energy := 100;
  CurReg := 1 + CRnd(MinI(4, MaxI(MaxReached, 3)));
  StartRegion(CurReg);
  AiPlanT := 0; AiStuck := 0; AiTr := 0;
  StartPlay;
End;

Procedure StopDemo;
Begin
  If DemoOn = 0 Then Exit;
  GoTitle;
End;

Procedure GameOut;
Begin
  If DemoOn <> 0 Then
  Begin
    GoTitle;
    Exit;
  End;
  If GOut = OUT_CLEAR Then
  Begin
    If CurReg >= NReg Then
    Begin
      AddHigh;
      Scr := SC_WIN; ScrT := 0;
      Snd(SND_WIN);
      Exit;
    End;
    EnMax := MinI(500, EnMax + 5);
    Energy := MinI(EnMax, Energy + EnMax Div 2);
    Inc(CurReg);
    GoIntro;
  End
  Else
  Begin
    AddHigh;
    Scr := SC_OVER; ScrT := 0;
    Snd(SND_OVER);
  End;
End;

{ entrees du joueur pour le pas suivant }
Procedure PlayerIn;
Var Ks, Fire : LongInt;
Begin
  InB := 0; InEv := 0; InHx := 0; InHy := 0;
  If TestMode <> 0 Then Ks := 0 Else Ks := KrnKbdCtl(0, 0);
  { Ctrl ou Maj : tir }
  If ((Ks And 7) <> 0) Or (FireHold > 0) Then Fire := 1 Else Fire := 0;
  { tir au clavier pendant la marche : la fleche ne se repete plus, la
    direction est gardee tant que le tir dure }
  If (Fire <> 0) And (FirePrev = 0) And ((Ks And 7) <> 0) Then
  Begin
    If KeyHold[1] > 0 Then Latch := 1 Else If KeyHold[0] > 0 Then Latch := -1;
  End;
  If Fire = 0 Then Latch := 0;
  FirePrev := Fire;
  If Fire <> 0 Then InB := InB Or IB_FIRE;
  If (KeyHold[1] > 0) Or (Latch = 1) Then InB := InB Or IB_R
  Else If (KeyHold[0] > 0) Or (Latch = -1) Then InB := InB Or IB_L;
  InEv := EvPend;
  EvPend := 0;
  If KHSet <> 0 Then
  Begin
    InHx := KHx; InHy := KHy;
    KHSet := 0;
  End;
  { manette }
  InB := InB Or PadB;
  InEv := InEv Or PadEv;
  PadEv := 0;
  If (PadHx <> 0) Or (PadHy <> 0) Then
  Begin
    InHx := PadHx; InHy := PadHy;
  End;
  If KeyHold[0] > 0 Then Dec(KeyHold[0]);
  If KeyHold[1] > 0 Then Dec(KeyHold[1]);
  If FireHold > 0 Then Dec(FireHold);
End;

Procedure GameStep;
Begin
  If DemoOn <> 0 Then
  Begin
    DemoAI;
    Inc(DemoT);
  End
  Else PlayerIn;
  SimStep;
  If GOut <> OUT_NONE Then GameOut
  Else If (DemoOn <> 0) And (DemoT > 1800) Then GoTitle;
End;

{ ==================================================================== }
{ Fenetre : conversion en 24 bits et recopie de l'image                 }
{ ==================================================================== }

Procedure InitBmi;
Begin
  FillChar(Bmi24, SizeOf(Bmi24), 0);
  WrL(LongInt(@Bmi24), 16);
  WrL(LongInt(@Bmi24) + 4, BW);
  WrL(LongInt(@Bmi24) + 8, BH);
  WrW(LongInt(@Bmi24) + 12, 1);
  WrW(LongInt(@Bmi24) + 14, 24);
End;

{ image en 256 couleurs -> 24 bits (rangees du bas vers le haut) ; une
  rangee : un octet lu, quatre ecrits (le quatrieme est recouvert par le
  point suivant) }
Procedure ConvRows;
Var Y, Src, Dst, Cnt, LA : LongInt;
Begin
  For Y := 0 To 255 Do Lut[Y] := Pal[Y];
  LA := LongInt(@Lut);
  For Y := BH - 1 DownTo 0 Do
  Begin
    Src := LongInt(@Fb[(Y + MG) * FW + MG]);
    Dst := LongInt(@F24[(BH - 1 - Y) * BW * 3]);
    Cnt := BW;
    asm
      push esi
      push edi
      push ebx
      mov esi,Src
      mov edi,Dst
      mov ecx,Cnt
      mov ebx,LA
    @l:
      movzx eax,byte ptr [esi]
      mov eax,[ebx+eax*4]
      mov [edi],eax
      inc esi
      add edi,3
      dec ecx
      jnz @l
      pop ebx
      pop edi
      pop esi
    end;
  End;
End;

Procedure Blit(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := OX; P[1] := CH - OY - BH; P[2] := OX + BW; P[3] := CH - OY;
  P[4] := 0; P[5] := 0; P[6] := BW; P[7] := BH;
  Dummy := GpiDrawBits(H, LongInt(@F24), LongInt(@Bmi24), 4, LongInt(@P), $CC, 0);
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

Procedure OutTxt(X, Y : LongInt; S : String; Fg0, Bg0 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg0, Bg0, 0);
End;

Procedure SetMsg;
Begin
  If PadMsgT > 0 Then Msg := PadMsg
  Else If DemoOn <> 0 Then Msg := 'D'#130'monstration : le ZX-1 vole seul (une touche : retour au titre).'
  Else If Paused <> 0 Then Msg := 'Pause : Entr'#130'e ou P pour reprendre.'
  Else If Scr = SC_TITLE Then Msg := 'Entr'#130'e : jouer   '#27' '#26' : r'#130'gion de d'#130'part   D : d'#130'mo   F1 : r'#138'gles'
  Else If Scr = SC_INTRO Then Msg := 'Entr'#130'e : commencer tout de suite.'
  Else If (Scr = SC_OVER) Or (Scr = SC_WIN) Then Msg := 'Entr'#130'e : retour au titre   F2 : nouvelle partie'
  Else If PadReady Then
    Msg := 'Manette : stick  A saut  B tir  X transformation  Y bouclier'
  Else If PMode = M_JET Then
    Msg := 'Avion : fl'#138'ches : direction  Ctrl : tir  Espace : robot  B : bouclier'
  Else Msg := 'Robot : '#27' '#26' marche  '#24' saut  Ctrl : tir  Espace : avion  B : bouclier';
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - StatH, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - StatH + 1, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - StatH + 3, Msg, CLR_BLACK, CLR_PALEGRAY);
  LastMsg := Msg;
End;

{ image de l'ecran courant dans Fb }
Procedure RenderScreen;
Begin
  Case Scr Of
    SC_TITLE : DrawTitle;
    SC_INTRO : DrawIntro(ScrT);
    SC_PLAY :
      Begin
        RenderPlay;
        If Paused <> 0 Then DrawPause;
      End;
    SC_OVER, SC_WIN :
      Begin
        NoBanner := 1;
        RenderPlay;
        NoBanner := 0;
        DrawOverlay(Scr = SC_WIN);
      End;
  End;
End;

{ rendu et recopie (hors de WM_PAINT) }
Procedure Frame1;
Begin
  If (Client = 0) Or (TestMode <> 0) Then Exit;
  RenderScreen;
  ConvRows;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  Blit(Hps);
  SetMsg;
  If Msg <> LastMsg Then DrawStatus;
  Dummy := WinReleasePS(Hps);
End;

Procedure PaintAll(H : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  FBar(0, 0, OX - 3, CH - 1, CLR_PALEGRAY);
  FBar(OX + BW + 2, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  FBar(0, 0, CW - 1, OY - 3, CLR_PALEGRAY);
  FBar(0, OY + BH + 2, CW - 1, CH - StatH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  Blit(Hps);
  SetMsg;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

{ ==================================================================== }
{ Menus, clavier, manette                                               }
{ ==================================================================== }

Procedure SetMark(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  M := WinWindowFromID(Frm, $8005);
  If M = 0 Then Exit;
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SetDis(Id : LongInt; Off : Boolean);
Var M : LongInt;
Begin
  M := WinWindowFromID(Frm, $8005);
  If M = 0 Then Exit;
  If Off Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (MIA_DISABLED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED);
End;

Procedure SetMarks;
Var K : LongInt;
Begin
  SetMark(CM_DEMO, DemoOn <> 0); SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_PAUSE, Paused <> 0);
  For K := 0 To 2 Do SetMark(CM_SPD1 + K, SpeedOpt = K);
  For K := 0 To NReg - 1 Do
  Begin
    SetMark(CM_REG1 + K, TitleSel = K + 1);
    SetDis(CM_REG1 + K, K + 1 > MaxReached);
  End;
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

Function TimerMs : LongInt;
Begin
  Case SpeedOpt Of
    0 : TimerMs := 40;
    2 : TimerMs := 24;
  Else
    TimerMs := 30;
  End;
End;

{ cadence de repetition du clavier : rapide pendant le jeu, rendue ensuite }
Procedure TypeSet(On : Boolean);
Var V : LongInt;
Begin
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

Procedure TogglePause;
Begin
  If (Scr <> SC_PLAY) Or (DemoOn <> 0) Then Exit;
  If Paused <> 0 Then Paused := 0 Else Paused := 1;
  StepAcc := 0; LastMs := KTicks;
  Snd(SND_PAUSE);
  PadQuiet;
  SetMarks;
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Le Monde interdit : 16 r'#130'gions ' + Chr(133) + ' traverser, des cavernes souterraines aux ' +
       'vastes cales de chargement, aux commandes du Zeroxder ZX-1, transformeur Robot-Jet ' + Chr(133) +
       ' double armure.' + Chr(10) + Chr(10));
  LAdd('Robot : il marche, saute et tombe. Son laser ' + Chr(133) + ' recherche de chaleur vise seul ' +
       'l''ennemi le plus proche ; sans cible, il tire droit et casse les portes fragiles. Lui seul ' +
       'ramasse les capsules d'''#130'nergie.' + Chr(10) + Chr(10));
  LAdd('Avion : il vole dans huit directions et tire droit devant, mais les coups lui co'#150'tent plus ' +
       'cher. Puits trop hauts et conduits d''une case : il faut voler.' + Chr(10) + Chr(10));
  LAdd('Le tir et le bouclier (10 unit'#130's, 9 s) consomment de l'''#130'nergie ; les ennemis ' +
       'd'#130'truits en rendent. ENMAX monte avec chaque Sentinelle et chaque r'#130'gion.' + Chr(10) + Chr(10));
  LAdd('Un seul ZX-1 : '#130'nergie ' + Chr(133) + ' z'#130'ro, mission termin'#130'e. Trouvez la sortie ' +
       'de chaque r'#130'gion ; au Noyau, d'#130'truisez le Gardien.');
  Dummy := LMsgBox('Zeroxder - R'#138'gles du jeu', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Clavier :' + Chr(10) +
       '  Gauche, droite : marcher (robot) ; Haut : sauter' + Chr(10) +
       '  Fl'#138'ches : diriger l''avion (un appui : diagonale,' + Chr(10) +
       '    deux appuis : direction droite)' + Chr(10));
  LAdd('  Espace, T ou Bas (robot) : transformation' + Chr(10) +
       '  Ctrl ou Maj (tenue), X : laser ; B : bouclier' + Chr(10) +
       '  Entr'#130'e, P, '#144'chap : pause ; F2 : nouvelle partie' + Chr(10) +
       '  F1 : r'#138'gles ; D (titre) : d'#130'monstration' + Chr(10) + Chr(10));
  LAdd('Manette (menu Manette) :' + Chr(10) +
       '  Stick ou croix : marcher, diriger l''avion' + Chr(10) +
       '  A : sauter ; B ou RB : laser' + Chr(10) +
       '  X : transformation ; Y : bouclier' + Chr(10) +
       '  Menu : pause ; Affichage : nouvelle partie');
  Dummy := LMsgBox('Zeroxder - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure ShowWorld;
Var K : LongInt;
Begin
  LClr;
  LAdd('Habitants du Monde interdit :' + Chr(10) +
       '  Rampeur : carapace sur pattes, suit le sol.' + Chr(10) +
       '  M'#130'duse : flotte et poursuit le v'#130'hicule.' + Chr(10) +
       '  Tourelle : au sol ou au plafond, tire des boules de plasma.' + Chr(10));
  LAdd('  Essaim : petits volants rapides, en groupe.' + Chr(10) +
       '  Cristal-mine : immobile, tr'#138's dangereux au contact.' + Chr(10) +
       '  Sentinelle : grand oeil blind'#130' ; d'#130'truite, ENMAX +10.' + Chr(10) +
       '  Gardien du Noyau : le dernier adversaire.' + Chr(10) + Chr(10));
  LAdd('Les 16 r'#130'gions :' + Chr(10));
  For K := 1 To NReg Do
  Begin
    LAdd(IStr(K) + '. ' + RegName[K]);
    If K Mod 2 = 0 Then LAdd(Chr(10)) Else LAdd('   ');
  End;
  Dummy := LMsgBox('Zeroxder - Le Monde interdit', MB_OK Or MB_INFORMATION);
End;

Procedure ShowScores;
Var K : LongInt; S : String;
Begin
  LClr;
  For K := 0 To 4 Do
  Begin
    If HsS[K] > 0 Then
    Begin
      S := IStr(K + 1) + '. ' + IStr(HsS[K]) + ' points, r'#130'gion ' + IStr(HsR[K]);
      If HsD[K] > 0 Then S := S + ', le ' + ZStr(HsD[K] Mod 100, 2) + '/' + ZStr((HsD[K] Div 100) Mod 100, 2) +
                              '/' + IStr(HsD[K] Div 10000);
      LAdd(S + Chr(10));
    End
    Else LAdd(IStr(K + 1) + '. -' + Chr(10));
  End;
  Dummy := LMsgBox('Zeroxder - Meilleurs scores', MB_OK Or MB_INFORMATION);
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
    Dummy := LMsgBox(#144'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If PadOk = 0 Then
  Begin
    If PadErr = -1000 Then LAdd('GAMEPAD.DLL est charg'#130'e, mais il lui manque des fonctions.')
    Else LAdd('GAMEPAD.DLL est charg'#130'e, mais GpOpen a '#130'chou'#130' (code ' + IStr(PadErr) +
              ') : pas de contr'#147'leur USB utilisable.');
    Dummy := LMsgBox(#144'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  N := GpCall(FnCount, 0, 0, 0);
  LAdd('Manette choisie : ' + IStr(PadIdx + 1));
  If PadUse <> 0 Then LAdd(' (utilis'#130'e par le jeu).' + Chr(10))
  Else LAdd(' (le jeu ne l''utilise pas : menu Manette).' + Chr(10));
  If Cn <> 0 Then LAdd('Connexion : branch'#130'e et pr'#136'te.' + Chr(10))
  Else LAdd('Connexion : aucune manette ' + IStr(PadIdx + 1) + ' branch'#130'e.' + Chr(10));
  If (PadIdx < N) And (FnInfo <> 0) And (GpCall(FnInfo, PadIdx, LongInt(@GpInf), 0) = 0) Then
  Begin
    LAdd('Nom : ' + GpZStr(192) + Chr(10));
    LAdd('Protocole : ' + GpZStr(320) + Chr(10));
  End;
  LAdd(Chr(10) + 'Manettes connues : ' + IStr(N) + '.');
  Dummy := LMsgBox(#144'tat de la manette', MB_OK Or MB_INFORMATION);
End;

Procedure PadReset;
Begin
  PadQuiet;
  PadConn := 0; PadPrev := 0; PadB := 0; PadHx := 0; PadHy := 0; PadEv := 0;
End;

Procedure Command(Id : LongInt);
Begin
  If (Id >= CM_REG1) And (Id <= CM_REG1 + NReg - 1) Then
    If Id - CM_REG1 + 1 <= MaxReached Then
    Begin
      TitleSel := Id - CM_REG1 + 1;
      SaveIni;
    End;
  Case Id Of
    CM_NEW : NewGame;
    CM_PAUSE : TogglePause;
    CM_DEMO :
      If DemoOn <> 0 Then StopDemo Else StartDemo;
    CM_SCORES : ShowScores;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SaveIni;
      End;
    CM_SPD1, CM_SPD2, CM_SPD3 :
      Begin
        SpeedOpt := Id - CM_SPD1;
        Dummy := WinStartTimer(Hab, Client, 1, TimerMs);
        SaveIni;
      End;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
    CM_WORLD : ShowWorld;
    CM_ABOUT : Dummy := Ask('Zeroxder pour OS2-Zero (Presentation Manager) : jeu d''action ' + Chr(133) +
                            ' d'#130'filement, 16 r'#130'gions, un robot qui se transforme en avion.' + Chr(10) +
                            'R'#130'gions, dessins, police, ennemis et bruitages originaux. Programme '#130'crit en ' +
                            'Pascal et compil'#130' par OS2PC.', 'A propos de Zeroxder', MB_OK Or MB_INFORMATION);
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        PadUse := 1 - PadUse;
        If PadUse <> 0 Then PadSay('Manette de jeu activ'#130'e.') Else PadSay('Manette de jeu d'#130'sactiv'#130'e.');
        SaveIni;
      End;
    CM_PADVIB :
      Begin
        PadVib := 1 - PadVib;
        PadQuiet;
        SaveIni;
      End;
    CM_PAD1, CM_PAD2, CM_PAD3, CM_PAD4 :
      If PadIdx <> Id - CM_PAD1 Then
      Begin
        PadReset;
        PadIdx := Id - CM_PAD1;
        PadSay('Manette ' + IStr(PadIdx + 1) + ' choisie.');
      End;
    CM_PADINFO : PadStatus;
  End;
  SetMarks;
  Frame1;
End;

{ fleche gauche ou droite (robot) }
Procedure Arrow(K : LongInt);
Begin
  If KeyHold[K] > 0 Then KeyHold[K] := MaxI(KeyHold[K], RepHold) Else KeyHold[K] := FirstHold;
  KeyHold[1 - K] := 0;
  If Latch <> 0 Then
  Begin
    If K = 1 Then Latch := 1 Else Latch := -1;
  End;
End;

{ fleche en avion : un appui ajoute la direction (diagonale), un second
  appui (ou la repetition) la rend droite }
Procedure JetKey(Dx, Dy : LongInt);
Var Cx, Cy : LongInt;
Begin
  If KHSet <> 0 Then
  Begin
    Cx := KHx; Cy := KHy;
  End
  Else
  Begin
    Cx := Hx; Cy := Hy;
  End;
  If Dx <> 0 Then
  Begin
    If Cx = Dx Then Cy := 0 Else Cx := Dx;
  End
  Else
  Begin
    If Cy = Dy Then Cx := 0 Else Cy := Dy;
  End;
  KHx := Cx; KHy := Cy; KHSet := 1;
End;

{ touche qui fait commencer (titre, fin) ou quitter la demonstration }
Function AnyStart : Boolean;
Begin
  AnyStart := True;
  If DemoOn <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  If Scr = SC_TITLE Then
  Begin
    NewGame;
    Exit;
  End;
  If Scr = SC_INTRO Then
  Begin
    If ScrT > 10 Then StartPlay;
    Exit;
  End;
  If (Scr = SC_OVER) Or (Scr = SC_WIN) Then
  Begin
    If ScrT > 20 Then GoTitle;
    Exit;
  End;
  AnyStart := False;
End;

Procedure TransKey;
Begin
  If (Scr = SC_PLAY) And (Paused = 0) Then EvPend := EvPend Or EV_TRANS;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then
    Begin
      Command(CM_RULES);
      Exit;
    End;
    If Vk = VK_F2 Then
    Begin
      Command(CM_NEW);
      Exit;
    End;
    If (Fl And KC_ALT) <> 0 Then
    Begin
      KeyChar := False;
      Exit;
    End;
    If (Scr = SC_TITLE) And (DemoOn = 0) And ((Vk = VK_LEFT) Or (Vk = VK_RIGHT)) Then
    Begin
      If Vk = VK_LEFT Then TitleSel := TitleSel - 1 Else TitleSel := TitleSel + 1;
      If TitleSel < 1 Then TitleSel := MaxReached;
      If TitleSel > MaxReached Then TitleSel := 1;
      SetMarks;
      Exit;
    End;
    If (Scr <> SC_PLAY) Or (DemoOn <> 0) Then
    Begin
      If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Or (Vk = VK_SPACE) Or (DemoOn <> 0) Then
        If AnyStart Then Exit;
      If Scr <> SC_PLAY Then Exit;
    End;
    Case Vk Of
      VK_LEFT : If PMode = M_JET Then JetKey(-1, 0) Else Arrow(0);
      VK_RIGHT : If PMode = M_JET Then JetKey(1, 0) Else Arrow(1);
      VK_UP :
        If PMode = M_JET Then JetKey(0, -1)
        Else EvPend := EvPend Or EV_JUMP;
      VK_DOWN :
        If PMode = M_JET Then JetKey(0, 1)
        Else
        Begin
          KeyHold[0] := 0; KeyHold[1] := 0; Latch := 0;
          TransKey;
        End;
      VK_SPACE : TransKey;
      VK_PAUSE, VK_ENTER, VK_NEWLINE : TogglePause;
      VK_ESC : If Paused = 0 Then TogglePause;
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    If (Fl And KC_ALT) <> 0 Then
    Begin
      KeyChar := False;
      Exit;
    End;
    Case UpCase(Chr(Ch)) Of
      'P' : TogglePause;
      'D' : If (Scr = SC_TITLE) Or (DemoOn <> 0) Then Command(CM_DEMO);
      'T' : TransKey;
      'B' : If (Scr = SC_PLAY) And (Paused = 0) Then EvPend := EvPend Or EV_SHIELD;
      'X', 'F' :
        If FireHold > 0 Then FireHold := MaxI(FireHold, RepHold) Else FireHold := FirstHold;
    Else
      If DemoOn <> 0 Then StopDemo Else KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

{ manette : lue a chaque tic }
Procedure PadPoll;
Var R, B, Nw, X, Y, Cn : LongInt;
Begin
  If PadMsgT > 0 Then Dec(PadMsgT);
  PadB := 0; PadHx := 0; PadHy := 0;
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
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    PadPrev := GpSt[1];
    If Cn <> 0 Then PadSay('Manette ' + IStr(PadIdx + 1) + ' branch'#130'e.')
    Else
    Begin
      PadSay('Manette ' + IStr(PadIdx + 1) + ' d'#130'branch'#130'e.');
      RumbleT := 0;
      If (Scr = SC_PLAY) And (Paused = 0) And (DemoOn = 0) Then TogglePause;
    End;
    Exit;
  End;
  If PadConn = 0 Then Exit;
  B := GpSt[1];
  Nw := B And Not PadPrev;
  PadPrev := B;
  X := GpSt[2]; Y := GpSt[3];
  If (Scr = SC_TITLE) And (DemoOn = 0) Then
  Begin
    If (Nw And (GB_LEFT Or GB_RIGHT)) <> 0 Then
    Begin
      If (Nw And GB_LEFT) <> 0 Then Dec(TitleSel) Else Inc(TitleSel);
      If TitleSel < 1 Then TitleSel := MaxReached;
      If TitleSel > MaxReached Then TitleSel := 1;
    End;
  End;
  If (Nw And (GB_A Or GB_MENU Or GB_VIEW Or GB_B)) <> 0 Then
  Begin
    If DemoOn <> 0 Then
    Begin
      StopDemo;
      Exit;
    End;
    If (Scr <> SC_PLAY) And ((Nw And (GB_A Or GB_MENU)) <> 0) Then
    Begin
      If AnyStart Then Exit;
    End;
  End;
  If Scr <> SC_PLAY Then Exit;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    TogglePause;
    Exit;
  End;
  If (Nw And GB_VIEW) <> 0 Then
  Begin
    If Ask('Abandonner la partie et en commencer une nouvelle ?', 'Zeroxder', MB_YESNO Or MB_QUERY) = MBID_YES Then
      Command(CM_NEW);
    Exit;
  End;
  If Paused <> 0 Then
  Begin
    If (Nw And GB_A) <> 0 Then TogglePause;
    Exit;
  End;
  { tenue : direction ; appuis : saut, transformation, bouclier }
  If (X > GP_DZ) Or ((B And GB_RIGHT) <> 0) Then PadHx := 1;
  If (X < -GP_DZ) Or ((B And GB_LEFT) <> 0) Then PadHx := -1;
  If (Y > GP_DZ) Or ((B And GB_UP) <> 0) Then PadHy := -1;
  If (Y < -GP_DZ) Or ((B And GB_DOWN) <> 0) Then PadHy := 1;
  If PMode <> M_JET Then
  Begin
    If PadHx > 0 Then PadB := PadB Or IB_R;
    If PadHx < 0 Then PadB := PadB Or IB_L;
    PadHx := 0; PadHy := 0;
  End;
  If (B And (GB_B Or GB_RB)) <> 0 Then PadB := PadB Or IB_FIRE;
  If (Nw And GB_A) <> 0 Then PadEv := PadEv Or EV_JUMP;
  If (Nw And GB_X) <> 0 Then PadEv := PadEv Or EV_TRANS;
  If (Nw And GB_Y) <> 0 Then PadEv := PadEv Or EV_SHIELD;
  If (PadB <> 0) Or (PadHx <> 0) Then Latch := 0;
End;

{ un tic de la minuterie }
Procedure TimerTick;
Var Act, N, K : LongInt;
Begin
  If (InDlg > 0) Or (MenuOn > 0) Then Exit;
  Act := Ord(WinQueryActiveWindow(HWND_DESKTOP) = Frm);
  TypeSet((Act <> 0) And (Scr = SC_PLAY) And (DemoOn = 0));
  If (Act = 0) And (DemoOn = 0) Then
  Begin
    If (Scr = SC_PLAY) And (Paused = 0) Then
    Begin
      Paused := 1;
      SetMarks;
      Frame1;
    End;
    Exit;
  End;
  Inc(Tick);
  PadPoll;
  Inc(ScrT);
  Case Scr Of
    SC_TITLE :
      If ScrT > 700 Then StartDemo;
    SC_INTRO :
      If ScrT > 90 Then StartPlay;
    SC_PLAY :
      If Paused = 0 Then
      Begin
        K := KTicks;
        StepAcc := StepAcc + MinI(K - LastMs, 3 * TimerMs);
        LastMs := K;
        N := StepAcc Div TimerMs;
        If N < 1 Then N := 1;
        If N > 3 Then N := 3;
        StepAcc := StepAcc - N * TimerMs;
        If StepAcc < -TimerMs Then StepAcc := -TimerMs;
        For K := 1 To N Do
          If (Scr = SC_PLAY) And (Paused = 0) Then GameStep;
      End
      Else If ScrT Mod 8 <> 0 Then Exit;
    SC_OVER :
      If ScrT > 400 Then GoTitle;
    SC_WIN :
      If ScrT > 600 Then GoTitle;
  End;
  Frame1;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER :
      If Lo16(Mp1) = 1 Then TimerTick;
    WM_INITMENU :
      Begin
        Inc(MenuOn);
        If MenuOn = 1 Then SetMarks;
        MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_MENUEND :
      Begin
        { PMWIN envoie un WM_INITMENU par sous-menu ouvert mais un seul
          WM_MENUEND a la fermeture : le menu est ferme pour de bon (le
          compteur ne revenait jamais a 0 et le jeu restait fige apres
          Echap, demande 216) }
        MenuOn := 0;
        MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        MainProc := 1;
      End;
    WM_COMMAND :
      Begin
        MenuOn := 0;
        Command(Lo16(Mp1));
      End;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST) : le pilote automatique traverse les 16 regions        }
{ ==================================================================== }

Procedure RunTests;
Var R, K, Ok, Nb, N, T0, T1 : LongInt; S : String;
Begin
  Ok := 0; Nb := 0;
  Log('ZEROXDER /TEST : debut');
  InitPal; DecodeArt;
  For R := 1 To NReg Do
  Begin
    Inc(Nb);
    StartRegion(R);
    Cheat := 1; Energy := 100; EnMax := 100; AiPlanT := 0; AiStuck := 0; AiTr := 0;
    N := AiPlan((StartX - 8) Div TS, (StartY - 8) Div TS);
    K := 0;
    While (K < 12000) And (GOut = OUT_NONE) Do
    Begin
      DemoAI;
      SimStep;
      Inc(K);
    End;
    { une image de la region (dessin et conversion) }
    T0 := KTicks;
    CamSnap; RenderPlay; ConvRows;
    T1 := KTicks - T0;
    If GOut = OUT_CLEAR Then
    Begin
      Inc(Ok);
      S := 'OK';
    End
    Else S := 'ECHEC';
    Log('Region ' + IStr(R) + ' (' + RegName[R] + ') : ' + IStr(MW) + ' x ' + IStr(MH) + ' cases, chemin ' +
        IStr(N) + ', sortie en ' + IStr(K) + ' pas, image ' + IStr(T1) + ' ms : ' + S);
  End;
  Log('ZEROXDER /TEST : ' + IStr(Nb) + ' essais, ' + IStr(Ok) + ' OK, ' + IStr(Nb - Ok) + ' ECHEC');
End;

{ ==================================================================== }
{ Menus et programme principal                                          }
{ ==================================================================== }

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW2(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Function MenuOpen : LongInt;
Begin
  MenuOpen := MenuLen;
  MW2(0); MW2(0); MW2(0);
End;

Procedure MenuClose(H, Count : LongInt);
Begin
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW2(Style); MW2(Attr); MW2(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Var
  Flg, H0, H1, H2, H3, H4, H5, Dis, Sw, Sh, FrW, FrH, M, K, Er, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  InDlg := 0; MenuOn := 0; Tick := 0; SimMode := 0;
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0;
  PadConn := 0; PadPrev := 0; PadB := 0; PadHx := 0; PadHy := 0; PadEv := 0;
  RumbleT := 0; RumbleBig := 0; PadMsgT := 0; PadMsg := '';
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  CSeed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '';
  Client := 0; Frm := 0; SoundOn := 1; SndCur := 0; SndEnd := 0; SpeedOpt := 1;
  TestMode := 0; DemoOn := 0; Cheat := 0; OptReg := 0; OptEnergy := 0; NoIni := 0; Paused := 0; Scr := 0; ScrT := 0;
  TitleSel := 1; MaxReached := 1;
  CW := CWant; CH := CHWant;
  TypeOn := 0; FirstHold := 19; RepHold := 5;
  ClearKeys;
  For K := 0 To 4 Do
  Begin
    HsS[K] := 0; HsR[K] := 0; HsD[K] := 0;
  End;
  AtlReg := 0; Frame := 0; CurReg := 1; NoBanner := 0;
  IniPathSet;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For Er := 1 To Length(S) Do S[Er] := UpCase(S[Er]);
    If S = '/NOINI' Then NoIni := 1;
  End;
  If NoIni = 0 Then LoadIni;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For Er := 1 To Length(S) Do S[Er] := UpCase(S[Er]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), CSeed, Er);
    If (Length(S) > 8) And (Copy(S, 1, 8) = '/REGION:') Then
    Begin
      Val(Copy(S, 9, 20), X, Er);
      If (Er = 0) And (X >= 1) And (X <= NReg) Then OptReg := X;
    End;
    If (Length(S) > 9) And (Copy(S, 1, 9) = '/ENERGIE:') Then
    Begin
      Val(Copy(S, 10, 20), X, Er);
      If (Er = 0) And (X >= 1) Then OptEnergy := X;
    End;
    If S = '/DEMO' Then DemoOn := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
  End;
  If TestMode <> 0 Then
  Begin
    SimMode := 1;
    RunTests;
    Halt(0);
  End;
  PadLoad;
  If PadOk = 0 Then PadUse := 0;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  InitPal;
  DecodeArt;
  InitStars;
  InitBmi;
  MakeSounds;
  Dummy := WinRegisterClass(Hab, Z('ZEROXDER'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frm := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('ZEROXDER'), Z2('Zeroxder'), 0, 0, 0,
                            LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause' + Chr(9) + 'Entr'#130'e');
  MItem(MIS_TEXT, 0, CM_DEMO, '~D'#130'monstration' + Chr(9) + 'D');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SCORES, '~Meilleurs scores...');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  H3 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SPD1, 'Vitesse ~lente');
  MItem(MIS_TEXT, 0, CM_SPD2, 'Vitesse ~normale');
  MItem(MIS_TEXT, 0, CM_SPD3, 'Vitesse ~rapide');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 220, '~R'#130'gion de d'#130'part');
  H5 := MenuOpen;
  For K := 0 To NReg - 1 Do
  Begin
    S := IStr(K + 1) + '. ' + RegName[K + 1];
    X := Pos('.', S) + 3;
    For Er := X To Length(S) Do
      If (S[Er] >= 'A') And (S[Er] <= 'Z') And (S[Er - 1] <> '''') Then
        S[Er] := Chr(Ord(S[Er]) + 32);
    For Er := 1 To Length(S) Do
      If S[Er] = #144 Then S[Er] := #130;
    If K < 9 Then S := '~' + S Else S := S;
    MItem(MIS_TEXT, 0, CM_REG1 + K, S);
  End;
  MenuClose(H5, NReg);
  MenuClose(H3, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, 'Ma~nette');
  H4 := MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MItem(MIS_SEPARATOR, 0, 0, '');
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_PADINFO, #144'tat de la ~manette...');
  MenuClose(H4, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R'#138'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_WORLD, '~Le Monde interdit');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Zeroxder');
  MenuClose(H2, 5);
  MenuClose(H0, 4);
  M := WinCreateMenu(Frm, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frm, LongInt(@Rc), 0);
  FrW := Rc[2] - Rc[0]; FrH := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - FrW) Div 2; Y := (Sh - FrH) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - FrH;
  If Y < 0 Then Y := 0;
  If DemoOn <> 0 Then StartDemo
  Else If OptReg > 0 Then
  Begin
    NewGame;
    StartPlay;
  End
  Else GoTitle;
  RenderScreen;
  ConvRows;
  SetMarks;
  Dummy := WinSetWindowPos(Frm, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, TimerMs);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  TypeSet(False);
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frm);
END.
{$ENDIF}

{$IFNDEF OS2PC}
{ ==================================================================== }
{ Outil hote (Free Pascal) : essais des regions                         }
{ ==================================================================== }

Procedure SndHook(N : LongInt);
Begin
End;

Procedure RumbleHook(N : LongInt);
Begin
End;

Procedure DoMap(R : LongInt);
Var X, Y, I : LongInt; S : String;
Begin
  StartRegion(R);
  WriteLn('Region ', R, ' : ', RegName[R], ' ', MW, ' x ', MH, ' salles ', PathN);
  For Y := 0 To MH - 1 Do
  Begin
    S := '';
    For X := 0 To MW - 1 Do
      Case Map[Y, X] Of
        T_EMPTY : S := S + ' ';
        T_WALL : S := S + '#';
        T_WALL2 : S := S + 'X';
        T_FRAG : S := S + '%';
        T_ACID : S := S + '~';
        T_EXIT : S := S + 'E';
        T_PLAT : S := S + '=';
        T_FIELD : S := S + 'F';
      Else S := S + '?';
      End;
    For I := 0 To MaxE - 1 Do
      If EK[I] <> 0 Then
        If (EY[I] Div FX Div TS = Y) And (EX[I] Div FX Div TS < MW) Then
          S[EX[I] Div FX Div TS + 1] := Chr(Ord('a') + EK[I] - 1);
    If Y = StartY Div TS - 1 Then S[StartX Div TS + 1] := '@';
    WriteLn(S);
  End;
End;

{ le pilote automatique traverse chaque region (vehicule invincible) }
Function RunAi(R, MaxSteps : LongInt; Verbose : Boolean) : Boolean;
Var K, N : LongInt;
Begin
  StartRegion(R);
  Cheat := 1; Energy := 100; EnMax := 100;
  N := AiPlan((StartX - 8) Div TS, (StartY - 8) Div TS);
  K := 0;
  While (K < MaxSteps) And (GOut = OUT_NONE) Do
  Begin
    DemoAI;
    SimStep;
    Inc(K);
    If Verbose And (K Mod 100 = 0) Then
      WriteLn(K : 6, ' x=', PCX, ' y=', PCY, ' mode=', PMode, ' ai=', AiI, '/', AiN, ' st=', St, ' boss=', BossHP);
  End;
  WriteLn('Region ', R : 2, ' ', RegName[R] : 24, ' plan=', N : 4, ' pas=', K : 6, ' sortie=', GOut = OUT_CLEAR,
          ' tues=', Kills, ' x=', PCX, ' y=', PCY);
  RunAi := GOut = OUT_CLEAR;
End;

Procedure SavePPM(Fn : String);
Var F : File; X, Y, C : LongInt; Hd : String; Row : Array[0..BW * 3 - 1] Of Byte;
Begin
  Assign(F, Fn); Rewrite(F, 1);
  Hd := 'P6' + Chr(10) + IStr(BW) + ' ' + IStr(BH) + Chr(10) + '255' + Chr(10);
  BlockWrite(F, Hd[1], Length(Hd));
  For Y := 0 To BH - 1 Do
  Begin
    For X := 0 To BW - 1 Do
    Begin
      C := Pal[Fb[(Y + MG) * FW + X + MG]];
      Row[X * 3] := (C Shr 16) And 255; Row[X * 3 + 1] := (C Shr 8) And 255; Row[X * 3 + 2] := C And 255;
    End;
    BlockWrite(F, Row, BW * 3);
  End;
  Close(F);
End;

{ image apres N pas du pilote automatique (M : 1 robot qui marche) }
Procedure DoImage(R, N, M : LongInt; Fn : String);
Var K : LongInt;
Begin
  InitPal; DecodeArt; AtlReg := 0; NoBanner := 0;
  CSeed := 77; InitStars;
  If R = 0 Then
  Begin
    TitleSel := 1;
    HsS[0] := 123450; HsR[0] := 7;
    For K := 1 To N Do DrawTitle;
    SavePPM(Fn);
    Exit;
  End;
  If R < 0 Then
  Begin
    StartRegion(-R); Energy := 100; EnMax := 100;
    DrawIntro(0);
    SavePPM(Fn);
    Exit;
  End;
  StartRegion(R);
  Cheat := 1; Energy := 87; EnMax := 120; Score := 4560;
  CamSnap;
  For K := 1 To N Do
  Begin
    If M = 1 Then
    Begin
      InB := IB_R Or IB_FIRE; InEv := 0;
      If K Mod 40 = 0 Then InEv := EV_JUMP;
    End
    Else DemoAI;
    SimStep;
    If K > N - 30 Then RenderPlay;
  End;
  If N = 0 Then RenderPlay;
  SavePPM(Fn);
End;

Var
  P1 : String;
  V1, V2, Er, Ok, I : LongInt;

Begin
  SimMode := 1;
  P1 := ParamStr(1);
  If P1 = 'CARTE' Then
  Begin
    Val(ParamStr(2), V1, Er);
    DoMap(V1);
  End
  Else If P1 = 'ESSAI' Then
  Begin
    Ok := 0;
    If ParamCount >= 2 Then
    Begin
      Val(ParamStr(2), V1, Er);
      If RunAi(V1, 12000, ParamCount >= 3) Then Inc(Ok);
    End
    Else
    Begin
      For I := 1 To NReg Do
        If RunAi(I, 12000, False) Then Inc(Ok);
      WriteLn(Ok, ' regions sur 16 traversees');
    End;
  End
  Else If P1 = 'IMAGE' Then
  Begin
    Val(ParamStr(2), V1, Er); Val(ParamStr(3), V2, Er);
    I := 0;
    If ParamCount >= 5 Then Val(ParamStr(5), I, Er);
    DoImage(V1, V2, I, ParamStr(4));
  End
  Else WriteLn('zx CARTE n | zx ESSAI [n [v]] | zx IMAGE n pas fichier.ppm');
End.
{$ENDIF}
