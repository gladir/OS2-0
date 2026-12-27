{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: VOITURE - Test de conduite, simulateur de conduite
                automobile vu du poste du conducteur (pare-brise, route
                et paysage en haut, tableau de bord en bas) pour le
                Presentation Manager d'OS2-Zero (dossier Loisirs du
                bureau).
}

Program VOITURE;

{$R-,S-,I-}
{ optimiseur d'OS2PC (demande 278) : variables des boucles dans les
  registres ESI, EDI, EBX, optimisations a lucarne ; les petites routines
  appelees sans arret portent la directive Register }
{$OPTIMIZATION REGVAR,PEEPHOLE}

{ Compilation : OS2PC VOITURE.PAS   (produit VOITURE.EXE)

  Realisation originale d'OS2-Zero dans le genre des jeux d'essai routier
  des annees 1980-1990 : les six voitures (Strada 2.0, Mistral RS, Lince
  Turbo, Vento GT, Aquila V10, Condor V12) sont imaginaires, comme la
  route, les dessins et les sons, tous fabriques par ce source.

  L'essai
  -------
  - On choisit une voiture dans la salle d'exposition (Partie -> Choisir
    la voiture...) puis on part sur une route de montagne de 24 km
    (virages, cotes et descentes, forets, champs, village), a deux voies :
    on roule a droite, la circulation vient en face sur la voie de gauche
    et des voitures plus lentes roulent devant sur la voie de droite.
  - L'essai n'est pas illimite : il dispose d'un credit en kilometres (10,
    20 ou 40 km, menu Options), qui diminue avec la distance parcourue ;
    le reste est affiche au tableau de bord ("ESSAI : 12,4 km"). A 0,
    l'essai est termine et un bilan s'affiche : distance, temps, vitesses
    moyenne et maximale, accidents, contraventions, essence consommee.
    Une panne seche termine aussi l'essai : le reservoir n'est pas plein
    au depart (jauge d'essence).
  - Collisions : une voiture touchee (ou un arbre, un poteau, une maison
    quand on sort de la route) fait un choc : la voiture ralentit
    brutalement (ou s'arrete), le pare-brise se fele un moment et le
    compteur d'accidents augmente. Hors de la route, l'herbe freine et
    secoue la voiture.
  - Police (option) : des voitures de police guettent au bord de la route
    avec un radar ; le detecteur du tableau de bord s'allume a l'approche.
    Passer devant a plus de 130 km/h declenche une poursuite (on la voit
    arriver dans le retroviseur, gyrophares allumes) ; rattrape, on est
    arrete et verbalise (le credit d'essai perd 1 km). Semee sur 1,2 km,
    la police abandonne.

  La voiture (physique en virgule fixe, un pas = 40 ms)
  ---------------------------------------------------
  - Chaque modele a sa puissance, son couple, sa masse, 5 ou 6 rapports
    (rapports de boite et de pont), son regime maximal, son reservoir, sa
    consommation, sa couleur et son tableau de bord. Le moteur suit une
    courbe de couple ; la force aux roues (couple x rapport / rayon de la
    roue) est limitee par l'adherence (patinage : crissement des pneus).
    S'y opposent la resistance de l'air (calculee pour que la voiture
    atteigne sa vitesse de pointe), le roulement et la pente.
  - Regime = vitesse x rapport x pont / circonference de la roue : au
    passage d'un rapport superieur, le regime chute ; a la retrogradation
    il monte (refusee si le moteur depasserait son regime maximal). Le
    changement de rapport prend 0,2 s (embrayage). Limiteur de regime au
    regime maximal. L'aiguille du compte-tours suit le regime avec un peu
    d'inertie.
  - Boite manuelle (A ou Maj : monter, Z ou Ctrl : descendre) ou
    automatique (menu Options).
  - Virages : la force centrifuge pousse la voiture vers l'exterieur ;
    trop vite, elle glisse et les pneus crissent.

  Le rendu
  --------
  Pseudo-3D logiciel par segments de route projetes (6 m par segment, 150
  segments visibles, soit 900 m), dessine dans une image en memoire de
  576 x 376 points (256 couleurs) recopiee par GpiDrawBits :
  - ciel en degrade avec nuages et montagnes enneigees (panorama de 1024
    points de large), collines plus proches qui defilent plus vite
    (parallaxe), selon le cap de la voiture dans les virages ;
  - route a deux voies avec bandes rouges et blanches, lignes, bas-cotes,
    herbe en bandes alternees, cotes et descentes (une colline cache ce
    qui est derriere elle), brouillard de distance (8 niveaux) ;
  - au bord de la route : sapins, arbres, buissons, rochers, maisons,
    poteaux de telephone, balises, panneaux de virage et de limitation de
    vitesse, panneaux publicitaires, bornes kilometriques, et la police ;
  - circulation dans les deux sens (berlines, fourgons, camions) ;
  - retroviseur : la route derriere est rendue reellement vers l'arriere
    (second rendu dans le cadre du retroviseur, image d'un miroir : ce qui
    est a droite derriere apparait a droite), avec les voitures qui
    suivent (vues de face) et celles qu'on a croisees (vues de dos) ;
  - tableau de bord propre a chaque modele (cadrans, aiguilles, garniture
    de bois, d'aluminium, de cuir ou de carbone, couleur de l'afficheur) :
    compte-tours (zone rouge) et indicateur de vitesse a aiguilles, jauge
    d'essence, compteur kilometrique, afficheur central (credit d'essai,
    rapport engage), voyants (radar, reserve), levier de vitesses dont la
    position suit le rapport, et volant qui tourne avec la direction
    (rayons, moyeu et reperes dessines avec une rotation).

  Choix du rendu : OpenGL ou logiciel (mesures dans QEMU, sans KVM)
  ----------------------------------------------------------------
  OPENGL.DLL (OpenGL 1.1 en rendu logiciel, interface PGL) a ete essaye
  par un programme de mesure : une route de 60 segments (herbe, route,
  bandes, ligne, arbres : environ 650 triangles) dans une fenetre de 528 x
  300, plus le retroviseur par un second glViewport :
    - avec tampon Z et brouillard : 20 images en 4,0 a 5,0 s, soit 4 a 5
      images par seconde ;
    - sans tampon Z ni brouillard : 20 images en 3,0 a 4,0 s (5 a 6,6).
  Le meme decor en logiciel (8 bits par point) : 50 images en 3,5 s (14
  images par seconde), dont 0,8 ms de dessin par image : presque tout le
  temps est la recopie par GpiDrawBits (59 ms pour 528 x 300 points en 8
  bits, 80 ms en 24 bits). OpenGL est donc deux a trois fois trop lent
  pour une conduite fluide (une dizaine d'images par seconde au moins,
  dans QEMU sans KVM) : le jeu dessine
  en logiciel, en 256 couleurs, et ne recopie a chaque image que ce qui
  change (la vue de 576 x 223 points, les cadrans dont l'aiguille a bouge,
  le volant s'il a tourne, l'afficheur) : 10 a 15 images par seconde
  dans QEMU sans KVM (parametre /BENCH : mesure sur COM1), dont 4 a 5 ms
  de dessin par image (mesure par /TEST).

  Sons (MDM.DLL, chargee par DosLoadModule ; sans elle le jeu est muet)
  ------------------------------------------------------------------
  Le son est un flux (MDMSTREAM, MDMFEED) fabrique a 11 025 Hz et joue
  a 44 100 Hz, 16 bits, stereo (chaque echantillon donne 4 trames,
  interpolees) : c'est le format ou l'anneau de la carte (64 Ko pour la
  Sound Blaster 16) dure le moins (0,37 s), donc ou le son suit le mieux
  le regime. Il est ecrit environ 0,2 s en avance, d'apres l'horloge du
  systeme (la position jouee de MDM ne compte pas le silence des
  manques et reste en arriere au debut du flux). On entend le moteur
  (frequence des allumages = regime x cylindres / 120, timbre propre a
  chaque moteur,
  4 a 12 cylindres, plus fort sous l'acceleration), le crissement des
  pneus (patinage, freinage brutal, glissade en virage), le gravier hors
  de la route, le klaxon (K), la sirene de la police, le choc d'un
  accident et le cliquetis d'un changement de rapport.

  Manette de jeu (GAMEPAD.DLL, chargee par DosLoadModule comme dans
  CHARS.PAS ; sans elle ou sans manette, le clavier suffit)
  ---------------------------------------------------------
  Stick gauche (direction proportionnelle) ou croix : direction ;
  gachette droite ou A : accelerer ; gachette gauche ou B : freiner ;
  RB ou Y : monter un rapport ; LB ou X : descendre ; Menu : pause ;
  Affichage : nouvel essai ; stick droit vers le haut : klaxon. Vibrations
  au choc. Manette debranchee pendant l'essai : pause.

  Clavier : fleches gauche et droite (diriger), haut (accelerer), bas
  (freiner) ; A ou Maj (monter un rapport), Z ou Ctrl (descendre) ; K
  (klaxon) ; P, Pause ou Echap (pause) ; Entree (commencer) ; F2 (nouvel
  essai) ; F3 (choisir la voiture) ; F1 (commandes).

  Parametres : /SEED:n ; /VOITURE:n (modele 1 a 6) ; /KM:n (credit d'essai
  en km) ; /AUTO (demonstration :
  l'ordinateur conduit, pour les captures) ; /NOSOUND ; /BENCH (cadence
  sur COM1) ; /BENCH:n (sans fenetre : n images de l'ordinateur au
  volant, graine 12345 sauf /SEED:n ; temps de la simulation, de la vue
  avant, de l'habitacle, du retroviseur et du tableau de bord, et
  empreinte de l'image qui doit rester la meme d'une version a l'autre) ;
  /TEST (essais sans fenetre, resultats sur le port serie
  COM1 : modeles, acceleration, vitesse de pointe, rapports et regime,
  boite automatique, distance, credit et fin de l'essai, collisions,
  sortie de route, police, essence, rendu de la vue, du retroviseur, du
  volant et des cadrans, conduite par l'ordinateur).

  Optimisations (demande 278)
  ---------------------------
  La directive $OPTIMIZATION REGVAR,PEEPHOLE : variables des boucles dans
  ESI, EDI et EBX. 33 petites routines portent la directive Register
  (parametres dans EAX, EDX, ECX) : MinI, MaxI, AbsI, Clamp, Rnd, ISin,
  ICos, ISqrt, RGB, Mix, RowA, Pix, GetPix, SegOfZ, RoadY, DZ, GX, GY,
  GAng, TorqueAt, WheelRpm... Algorithmes, sans changer l'image : ISqrt
  lit une table de 64 Ko pour N < 65536 (disques des cadrans et du
  volant) ; chaque ligne de la route est remplie une seule fois, bande
  par bande (herbe, bas-cote, bordure, route), au lieu de quatre
  remplissages superposes ; le retroviseur calcule la colonne du
  panorama une fois par colonne ; Text a l'echelle 1 dessine rangee par
  rangee ; RingG sort ses carres des boucles. Mesure (/BENCH:1500, QEMU
  -icount shift=1, mediane de 3) : 1500 images 20,1 -> 11,1 s (vue
  avant 10,6 -> 6,1 s, tableau de bord 7,2 -> 3,7 s), total 25,6 ->
  14,5 s, meme empreinte. }

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_CONTROL = $0030; WM_PAINT = $0023;
  WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A; WM_ERASEBACKGROUND = $004F;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_BUTTON = $FFFF0003; BS_PUSHBUTTON = 0; BS_DEFAULT = $0400;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_SHIFT = $09; VK_CTRL = $0A; VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21;
  VK_F3 = $22;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKBLUE = 9; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;

  { commandes des menus }
  CM_NEW = 101; CM_CAR = 102; CM_PAUSE = 103; CM_QUIT = 104;
  CM_MANUAL = 201; CM_AUTO = 202; CM_SOUND = 203; CM_PAD = 204; CM_PADVIB = 205;
  CM_TR0 = 211; CM_TR1 = 212; CM_TR2 = 213; CM_POLICE = 214;
  CM_KM10 = 221; CM_KM20 = 222; CM_KM40 = 223; CM_DEMO = 231;
  CM_KEYS = 301; CM_RULES = 302; CM_ABOUT = 303;
  { boutons de la salle d'exposition }
  ID_OK = 1; ID_CANCEL = 2; ID_PREV = 11; ID_NEXT = 12;

  { manette (GAMEPAD.DLL) : indices de TGpState et boutons }
  GS_CONN = 0; GS_BTN = 1; GS_LX = 2; GS_LY = 3; GS_RX = 4; GS_RY = 5; GS_LT = 6; GS_RT = 7; GS_HAT = 10;
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 6000;

  { image de la fenetre }
  BW = 576; BH = 376;            { image (vue + tableau de bord) }
  STH = 22;                      { barre d'etat (sous l'image) }
  CWant = BW; CHWant = BH + STH;

  { vue : horizon, centre, focale ; SB : derniere ligne de la vue }
  SB = 222; HZ = 100; VCX = 288; FK = 400;
  { retroviseur : cadre et image }
  MFX1 = 204; MFY1 = 5; MFX2 = 372; MFY2 = 53;
  MX1 = 211; MY1 = 10; MX2 = 365; MY2 = 47;
  MCX = 288; MHZ = 24; MK = 150;
  { cadrans, volant, afficheur, levier }
  TCX = 92; TCY = 296; SCX = 484; SCY = 296; GR = 60;
  WCX = 288; WCY = 366; WR1 = 116; WR2 = 99;
  LX1 = 226; LY1 = 210; LX2 = 350; LY2 = 236;
  GX1 = 190; GY1 = 206; GX2 = 220; GY2 = 240;
  KX1 = 356; KY1 = 206; KX2 = 392; KY2 = 240;
  LVX = 434; LVY = 344;

  { route : 6 m par segment, demi-largeur 4,5 m, 4000 segments (24 km) }
  NSeg = 4000; SEGL = 600; RW = 450; CAMH = 125;
  DD = 150;                      { segments visibles devant }
  DDM = 60;                      { segments visibles dans le retroviseur }
  TrackLen = NSeg * SEGL;
  MaxCar = 16;
  NModel = 6;

  { palette }
  P_BLACK = 1; P_SKY = 2; P_CLOUD = 34; P_MTN = 38; P_HILL = 46; P_FOG = 54;
  FB_GRASS1 = 0; FB_GRASS2 = 1; FB_ROAD1 = 2; FB_ROAD2 = 3; FB_RUMR = 4; FB_RUMW = 5; FB_LINE = 6;
  FB_SHL1 = 7; FB_SHL2 = 8;
  C_TREED = 126; C_TREEM = 127; C_TREEL = 128; C_TREEH = 129; C_PINED = 130; C_PINEM = 131; C_PINEL = 132;
  C_TRUNKD = 133; C_TRUNKL = 134; C_WHITE = 135; C_LGRAY = 136; C_GRAY = 137; C_DGRAY = 138; C_NBLACK = 139;
  C_RED = 140; C_DRED = 141; C_YEL = 142; C_ORA = 143; C_BLUE = 144; C_GREEN = 145;
  C_ROCKL = 146; C_ROCKM = 147; C_ROCKD = 148; C_WALL = 149; C_WALLD = 150; C_ROOF = 151; C_ROOFD = 152;
  C_WIN = 153; C_WINL = 154; C_GLASS = 155; C_GLASSH = 156; C_TYRE = 157; C_CHROME = 158; C_CHROMED = 159;
  C_TAIL = 160; C_TAILL = 161; C_HEAD = 162; C_PLATE = 163; C_POLB = 164; C_POLR = 165; C_BUSHD = 166;
  C_BUSHL = 167; C_FENCE = 168; C_BILL = 169; C_AMBER = 170; C_GOLD = 171; C_SAND = 172; C_SANDD = 173;
  C_POLE = 174; C_POLED = 175; C_FLOOR1 = 176; C_FLOOR2 = 177; C_WALLS1 = 178; C_WALLS2 = 179;
  C_SPOT = 180; C_TURN = 181;
  P_BODY = 182;                  { 8 couleurs de carrosserie x 3 nuances }
  P_INT = 206; P_DASH = 214; P_TRIM = 218; P_BEZ = 222;
  C_FACE = 226; C_FACED = 227; C_NUM = 228; C_REDL = 229; C_NEEDLE = 230; C_NEEDLED = 231; C_HUB = 232;
  C_LCDBG = 233; C_LCD = 234; C_LCDDIM = 235; P_RIM = 236; P_SPOKE = 240; C_EMBLEM = 243; C_MARK = 244;
  C_LAMPA = 245; C_LAMPOFF = 246; C_LAMPR = 247; C_LAMPG = 248; C_CRACK = 249; C_MIRD = 250; C_MIRL = 251;
  C_SHADOW = 252; C_BANY = 253; C_BANR = 254; C_PWHITE = 255;

  { decor au bord de la route }
  SP_NONE = 0; SP_PINE = 1; SP_TREE = 2; SP_BUSH = 3; SP_POST = 4; SP_CHEVL = 5; SP_CHEVR = 6;
  SP_LIMIT = 7; SP_KM = 8; SP_ROCK = 9; SP_HOUSE = 10; SP_BILL = 11; SP_POLE = 12; SP_POLICE = 13;
  SP_BILL2 = 14;
  { voitures (lutins : de dos, de face) }
  CK_SEDAN = 0; CK_VAN = 1; CK_TRUCK = 2; CK_POLICE = 3;
  NSpr = 24;

  { etats }
  S_TITLE = 0; S_DRIVE = 1; S_CAUGHT = 2; S_OVER = 3;

  SndRate = 11025;               { sons fabriques a 11 025 Hz... }
  OutRate = 44100;               { ...joues a 44 100 Hz, 16 bits, stereo }
  RingS = 8192;                  { anneau : 8192 echantillons (0,74 s) }
  RingBytes = RingS * 16;        { 4 trames de 4 octets par echantillon }

  { manuelle / automatique }
  BX_MANUAL = 0; BX_AUTO = 1;

  { ------------------------------------------------------------------ }
  { Les six voitures (imaginaires)                                      }
  { ------------------------------------------------------------------ }
  ModName : Array[0..NModel - 1] Of String[12] = ('Strada 2.0', 'Mistral RS', 'Lince Turbo', 'Vento GT',
    'Aquila V10', 'Condor V12');
  ModEngine : Array[0..NModel - 1] Of String[30] = ('4 cyl., 2,0 l', 'V6, 3,0 l',
    '6 cyl., 3,3 l, turbo', 'V8, 5,0 l', 'V10, 5,2 l', 'V12, 6,0 l');
  ModPower : Array[0..NModel - 1] Of LongInt = (150, 235, 300, 340, 420, 480);          { ch }
  ModPRpm : Array[0..NModel - 1] Of LongInt = (6000, 6500, 5800, 6000, 7600, 7000);
  ModTorque : Array[0..NModel - 1] Of LongInt = (190, 270, 420, 450, 450, 560);         { N.m }
  ModTRpm : Array[0..NModel - 1] Of LongInt = (4500, 5000, 3500, 4200, 6000, 5200);
  ModMaxRpm : Array[0..NModel - 1] Of LongInt = (6800, 7200, 6800, 6600, 8600, 7800);
  ModMass : Array[0..NModel - 1] Of LongInt = (1080, 1240, 1370, 1460, 1390, 1580);     { kg }
  ModGears : Array[0..NModel - 1] Of LongInt = (5, 5, 5, 5, 6, 6);
  ModTop : Array[0..NModel - 1] Of LongInt = (212, 246, 268, 274, 308, 322);            { km/h }
  ModCyl : Array[0..NModel - 1] Of LongInt = (4, 6, 6, 8, 10, 12);
  ModTank : Array[0..NModel - 1] Of LongInt = (50, 60, 70, 80, 85, 100);                { l }
  ModCons : Array[0..NModel - 1] Of LongInt = (22, 28, 32, 36, 42, 48);                 { l/100 km, conduite sportive }
  ModColor : Array[0..NModel - 1] Of LongInt = (0, 1, 2, 3, 4, 5);
  ModFinal : Array[0..NModel - 1] Of LongInt = (390, 365, 350, 340, 350, 345);          { pont x 100 }
  ModCirc : Array[0..NModel - 1] Of LongInt = (1960, 1980, 2000, 2010, 2020, 2030);     { roue, mm }
  { rapports de boite x 100 (6 par modele, 0 : pas de 6e) }
  ModRatio : Array[0..NModel * 6 - 1] Of LongInt = (
    340, 205, 140, 110, 88, 0,
    330, 210, 150, 118, 94, 0,
    300, 185, 135, 105, 84, 0,
    290, 180, 130, 100, 80, 0,
    310, 210, 160, 128, 106, 88,
    280, 190, 145, 118, 98, 82);
  { tableau de bord : fond des cadrans, chiffres, aiguilles, garniture
    (3 nuances), planche de bord, afficheur, volant (jante, rayons) }
  ModFace : Array[0..NModel - 1] Of LongInt = ($101010, $1C2838, $0C140C, $ECE6D2, $202024, $E8DEC0);
  ModNum : Array[0..NModel - 1] Of LongInt = ($F0F0F0, $E8F0FF, $8CF07C, $181818, $FF5A3C, $281C14);
  ModNeedle : Array[0..NModel - 1] Of LongInt = ($FF7814, $F0F0FF, $FFD21E, $DC1E1E, $F0F0F0, $C81414);
  ModTrim : Array[0..NModel * 3 - 1] Of LongInt = (
    $3C3C40, $5A5A60, $7C7C84,            { Strada : plastique gris }
    $8C9098, $B8BCC4, $E0E4EA,            { Mistral : aluminium brosse }
    $5A1414, $821E1E, $A83232,            { Lince : cuir rouge }
    $5A3214, $8A5428, $B47A44,            { Vento : bois }
    $1A1A1C, $303034, $4A4A50,            { Aquila : carbone }
    $5A3214, $8A5428, $B47A44);           { Condor : bois }
  ModDash : Array[0..NModel - 1] Of LongInt = ($2E2E30, $34363C, $2A2624, $3A3028, $202022, $30241C);
  ModLcd : Array[0..NModel - 1] Of LongInt = ($FFA028, $50C8FF, $78FF50, $FF3C28, $FFB43C, $FFA028);
  ModRim : Array[0..NModel - 1] Of LongInt = ($2A2A2A, $242424, $3C1A14, $5A3214, $1E1E20, $5A3214);
  ModSpoke : Array[0..NModel - 1] Of LongInt = ($505058, $B4B8C0, $404044, $C8C8D0, $303034, $A0A0A8);
  ModTrimName : Array[0..NModel - 1] Of String[20] = ('plastique', 'aluminium', 'cuir rouge', 'bois',
    'carbone', 'bois et cuir');

  { couleurs de carrosserie : sombre, moyenne, claire }
  BodyRGB : Array[0..23] Of LongInt = (
    $8C0C0C, $D21E1E, $FF6A5A,            { 0 rouge }
    $A08000, $F0C814, $FFF08C,            { 1 jaune }
    $0C4A28, $1E7A44, $5AB87C,            { 2 vert }
    $0C2870, $1E50C0, $6496F0,            { 3 bleu }
    $A04000, $F07814, $FFB46E,            { 4 orange }
    $6E7078, $B4B8C0, $F0F2F8,            { 5 argent }
    $3C1450, $6E288C, $AA6EC8,            { 6 violet }
    $D2D2C8, $F0F0E6, $FFFFFF);           { 7 blanc }
  BodyName : Array[0..7] Of String[8] = ('rouge', 'jaune', 'vert', 'bleu', 'orange', 'argent', 'violet', 'blanc');

  { silhouettes de profil (salle d'exposition) : points (x, y) dans une
    boite de 200 x 64 (y vers le haut), carrosserie puis vitres }
  ProfN : Array[0..NModel - 1] Of LongInt = (11, 10, 10, 10, 9, 9);
  ProfP : Array[0..NModel * 24 - 1] Of LongInt = (
    3, 9, 2, 33, 8, 38, 44, 41, 64, 57, 112, 58, 132, 43, 186, 39, 197, 33, 198, 17, 194, 9, 0, 0,
    3, 9, 3, 30, 10, 35, 52, 37, 80, 53, 118, 54, 150, 38, 197, 30, 199, 22, 195, 9, 0, 0, 0, 0,
    4, 10, 1, 24, 6, 34, 30, 40, 70, 55, 106, 56, 140, 41, 184, 34, 199, 24, 197, 10, 0, 0, 0, 0,
    3, 10, 2, 30, 14, 37, 44, 40, 62, 54, 98, 55, 116, 42, 190, 36, 199, 28, 197, 10, 0, 0, 0, 0,
    3, 10, 2, 32, 20, 37, 70, 52, 110, 52, 150, 34, 198, 24, 198, 12, 194, 10, 0, 0, 0, 0, 0, 0,
    2, 10, 2, 34, 30, 38, 66, 53, 112, 53, 152, 34, 199, 26, 198, 12, 195, 10, 0, 0, 0, 0, 0, 0);
  WinP : Array[0..NModel * 8 - 1] Of LongInt = (
    48, 41, 66, 54, 110, 55, 127, 43,
    56, 37, 82, 51, 116, 52, 144, 38,
    40, 41, 72, 53, 104, 54, 132, 41,
    48, 40, 64, 52, 96, 53, 110, 41,
    62, 41, 74, 50, 108, 50, 138, 36,
    60, 42, 70, 50, 110, 50, 146, 35);
  { roues : x arriere, x avant, rayon ; aileron (0/1/2) ; prises d'air }
  WheelR : Array[0..NModel - 1] Of LongInt = (14, 15, 15, 16, 16, 17);
  WheelXR : Array[0..NModel - 1] Of LongInt = (36, 38, 36, 40, 40, 40);
  WheelXF : Array[0..NModel - 1] Of LongInt = (164, 162, 160, 166, 164, 166);
  ModWing : Array[0..NModel - 1] Of LongInt = (0, 1, 0, 0, 1, 2);
  ModIntake : Array[0..NModel - 1] Of LongInt = (0, 0, 1, 0, 1, 1);
  ModStripe : Array[0..NModel - 1] Of LongInt = (0, 0, 0, 1, 0, 0);

  { courbe de couple du moteur : rien a regler ici, elle est construite
    a partir des valeurs de chaque modele (TorqueAt) }

  { petite police 5 x 7 (chiffres et lettres des cadrans) }
  MiniChars = '0123456789kmh/xtrinEF.,-RNDPAMl';
  MiniFont : Array[0..31 * 7 - 1] Of String[5] = (
    '.###.', '#...#', '#..##', '#.#.#', '##..#', '#...#', '.###.',   { 0 }
    '..#..', '.##..', '..#..', '..#..', '..#..', '..#..', '.###.',   { 1 }
    '.###.', '#...#', '....#', '...#.', '..#..', '.#...', '#####',   { 2 }
    '####.', '....#', '....#', '.###.', '....#', '....#', '####.',   { 3 }
    '...#.', '..##.', '.#.#.', '#..#.', '#####', '...#.', '...#.',   { 4 }
    '#####', '#....', '####.', '....#', '....#', '#...#', '.###.',   { 5 }
    '..##.', '.#...', '#....', '####.', '#...#', '#...#', '.###.',   { 6 }
    '#####', '....#', '...#.', '..#..', '.#...', '.#...', '.#...',   { 7 }
    '.###.', '#...#', '#...#', '.###.', '#...#', '#...#', '.###.',   { 8 }
    '.###.', '#...#', '#...#', '.####', '....#', '...#.', '.##..',   { 9 }
    '#....', '#....', '#..#.', '#.#..', '##...', '#.#..', '#..#.',   { k }
    '.....', '.....', '##.#.', '#.#.#', '#.#.#', '#.#.#', '#.#.#',   { m }
    '#....', '#....', '#.##.', '##..#', '#...#', '#...#', '#...#',   { h }
    '....#', '....#', '...#.', '..#..', '.#...', '#....', '#....',   { / }
    '.....', '.....', '#...#', '.#.#.', '..#..', '.#.#.', '#...#',   { x }
    '.#...', '.#...', '###..', '.#...', '.#...', '.#..#', '..##.',   { t }
    '.....', '.....', '#.##.', '##..#', '#....', '#....', '#....',   { r }
    '..#..', '.....', '.##..', '..#..', '..#..', '..#..', '.###.',   { i }
    '.....', '.....', '#.##.', '##..#', '#...#', '#...#', '#...#',   { n }
    '#####', '#....', '#....', '####.', '#....', '#....', '#####',   { E }
    '#####', '#....', '#....', '####.', '#....', '#....', '#....',   { F }
    '.....', '.....', '.....', '.....', '.....', '.##..', '.##..',   { . }
    '.....', '.....', '.....', '.....', '.##..', '..#..', '.#...',   { , }
    '.....', '.....', '.....', '#####', '.....', '.....', '.....',   { - }
    '####.', '#...#', '#...#', '####.', '#.#..', '#..#.', '#...#',   { R }
    '#...#', '##..#', '#.#.#', '#..##', '#...#', '#...#', '#...#',   { N }
    '####.', '#...#', '#...#', '#...#', '#...#', '#...#', '####.',   { D }
    '####.', '#...#', '#...#', '####.', '#....', '#....', '#....',   { P }
    '.###.', '#...#', '#...#', '#####', '#...#', '#...#', '#...#',   { A }
    '#...#', '##.##', '#.#.#', '#.#.#', '#...#', '#...#', '#...#',   { M }
    '.##..', '..#..', '..#..', '..#..', '..#..', '..#..', '.###.');   { l }

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb : Array[0..BW * BH - 1] Of Byte;               { image de la fenetre (de bas en haut) }
  Cock : Array[0..BW * BH - 1] Of Byte;             { habitacle fixe (toit, montants, tableau de bord) }
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Pal : Array[0..255] Of LongInt;
  Dark : Array[0..255] Of Byte;                     { couleur assombrie (reflets, ombres) }
  { parties opaques de l'habitacle sur la vue, ligne par ligne (4 au plus) }
  SpS, SpE : Array[0..(SB + 1) * 12 - 1] Of LongInt;   { 12 morceaux opaques par rangee }
  SpN : Array[0..SB] Of LongInt;
  { panoramas : ciel, nuages et montagnes ; collines (0 : transparent) }
  Pan1 : Array[0..1024 * (HZ + 8) - 1] Of Byte;
  Pan2 : Array[0..1024 * 48 - 1] Of Byte;
  BgAng : LongInt;                                  { cap (points du panorama x 256) }
  { lutins : decor et voitures }
  SprBuf : Array[0..199999] Of Byte;
  SprOfs, SprW, SprH, SprWW, SprWH, SprHit : Array[0..NSpr * 2 - 1] Of LongInt;
  NSprBuf : LongInt;

  { route }
  SegCurve : Array[0..NSeg - 1] Of LongInt;         { courbure (cm par segment au carre) }
  SegY : Array[0..NSeg] Of LongInt;                 { altitude du debut du segment (cm) }
  SegZone : Array[0..NSeg - 1] Of Byte;
  { segments projetes (rendu) : decalage x, hauteurs, profondeur, ecrans }
  RsX1, RsDX, RsY1, RsY2, RsZ1, RsSeg, RsClip, RsSX1, RsSY1, RsSW1 : Array[0..DD] Of LongInt;
  RsN : LongInt;

  { la voiture du joueur }
  Model, Gear, ShiftT, ShiftTo, GearBox, Throttle, Brake, Steer, SteerDisp : LongInt;
  Vmm, Rpm, RpmDisp, SpdDisp, PZ, PX, PosRem, Screech, Spin, OffRoad, Bump : LongInt;
  FuelUl, FuelMax, CreditKm, CreditCm, DistCm, MaxV, TimeMs, Accidents, Tickets, FuelUsed : LongInt;
  CrashT, CrashCool, CrackT, CrackX, CrackY, HornT, ClunkT, OverReason, LimitT : LongInt;
  Kd, ForceK, RpmK : Array[0..6] Of LongInt;
  KdMilli, TrMax, TrPeak, TqIdle, TqPeak, TqEnd : LongInt;
  { circulation }
  CarOn, CarZ, CarX, CarV, CarK, CarCol, CarTX, CarHit : Array[0..MaxCar - 1] Of LongInt;
  { police }
  PolZ : Array[0..7] Of LongInt;
  NPol, PolCar, PolChase, PolLost, PolSiren, RadarOn, PolDone : LongInt;

  { etat du jeu }
  State, Paused, Traffic, PoliceOn, AutoAll, DemoOn, SoundOn, TestMode, BenchOn, Seed, Tick : LongInt;
  Modal, MenuUp, MenuStale, WasActive, InDlg, LastMs, AccMs, OverT, StartT : LongInt;
  Frames, FpsT0, FpsN : LongInt;
  KeyT : Array[0..5] Of LongInt;      { 0 gauche, 1 droite, 2 haut, 3 bas, 4 klaxon }
  Msg, LastMsg, Banner, Banner2 : String;
  BannerT, BannerC : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
  FailBuf : Array[0..63] Of Byte;
  SinT : Array[0..1023] Of LongInt;   { sinus x 16384, 1024 pas par tour }
  { morceaux de l'image a recopier }
  DirtyWheel, DirtyGauges, DirtyLcd, DirtyLever, LastWheelA, LastTachA, LastSpdA, LastGear, LastFuel : LongInt;
  LastLcd : String;
  ForceAll : LongInt;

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
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, F : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';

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

{ nombre avec un espace entre les milliers : 12 500 }
Function NStr(V : LongInt) : String;
Var S, R : String; K : LongInt;
Begin
  S := IStr(V); R := '';
  For K := 1 To Length(S) Do
  Begin
    R := R + S[K];
    If ((Length(S) - K) Mod 3 = 0) And (K < Length(S)) And (S[K] <> '-') Then R := R + ' ';
  End;
  NStr := R;
End;

{ V en dixiemes : "12,4" }
Function DStr(V : LongInt) : String;
Begin
  If V < 0 Then V := 0;
  DStr := IStr(V Div 10) + ',' + IStr(V Mod 10);
End;

{ duree en secondes : "3 min 05 s" }
Function TStr(S : LongInt) : String;
Var R : String;
Begin
  R := IStr(S Mod 60);
  If Length(R) < 2 Then R := '0' + R;
  TStr := IStr(S Div 60) + ' min ' + R + ' s';
End;

Function Lo16(V : LongInt) : LongInt; Register;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt; Register;
Begin
  Hi16 := (V Shr 16) And $FFFF;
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

{ racine carree entiere (arrondie par defaut) ; de 0 a 65535 elle est lue
  dans une table (demande 278 : les disques et les ellipses en demandent
  une par ligne), au-dela calculee par la methode de Newton }
Var
  RacT : Array[0..65535] Of Byte;     { pas SqrT : ce serait Sqrt }

Procedure InitSqrt;
Var N, R : LongInt;
Begin
  R := 0;
  For N := 0 To 65535 Do
  Begin
    While (R + 1) * (R + 1) <= N Do Inc(R);
    RacT[N] := R;
  End;
End;

Function ISqrt(N : LongInt) : LongInt; Register;
Var X, Y : LongInt;
Begin
  If N <= 0 Then
  Begin
    ISqrt := 0;
    Exit;
  End;
  If N < 65536 Then
  Begin
    ISqrt := RacT[N];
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

{ sinus et cosinus x 16384 (A : 1024 pas par tour) }
Function ISin(A : LongInt) : LongInt; Register;
Begin
  ISin := SinT[A And 1023];
End;

Function ICos(A : LongInt) : LongInt; Register;
Begin
  ICos := SinT[(A + 256) And 1023];
End;

Procedure InitSin;
Var K : LongInt;
Begin
  For K := 0 To 1023 Do SinT[K] := Round(Sin(K * 2.0 * Pi / 1024.0) * 16384.0);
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

{ meme chose avec cinq parametres (MDMSTREAM) }
Function DllCall5(F, P1, P2, P3, P4, P5 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
      mov ebx,esp
      mov eax,P5
      push eax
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
  DllCall5 := R;
End;

Function ProcOf(M : LongInt; S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If (M = 0) Or (DosQueryProcAddr(M, 0, Z(S), LongInt(@A)) <> 0) Then A := 0;
  ProcOf := A;
End;

{ compteur de millisecondes du systeme (QSV_MS_COUNT) }
Function NowMs : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  NowMs := T;
End;

{ journal : port serie COM1 (mode /TEST, /BENCH) }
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

Procedure LLine(S : String);
Begin
  LAdd(S + Chr(10));
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnPoll, FnRumble : LongInt;
  PadOk, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT : LongInt;
  PadSteer, PadThr, PadBrk, PadHorn, PadActive : LongInt;
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }

{ chargement de GAMEPAD.DLL et GpOpen (une seule fois, au demarrage) ;
  sans la DLL, PadOk reste a 0 et le jeu se passe de la manette }
Procedure PadLoad;
Begin
  PadOk := 0; GpMod := 0;
  FnOpen := 0; FnClose := 0; FnPoll := 0; FnRumble := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := ProcOf(GpMod, 'GpOpen'); FnClose := ProcOf(GpMod, 'GpClose');
  FnPoll := ProcOf(GpMod, 'GpPoll'); FnRumble := ProcOf(GpMod, 'GpRumble');
  If (FnOpen = 0) Or (FnClose = 0) Or (FnPoll = 0) Then Exit;
  If DllCall(FnOpen, 0, 0, 0, 0) < 0 Then Exit;
  PadOk := 1;
End;

Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) And (FnRumble <> 0) Then Dummy := DllCall(FnRumble, PadIdx, 0, 0, 0);
  RumbleT := 0;
End;

{ vibration de T pas (40 ms) ; rien pendant la demonstration }
Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (AutoAll <> 0) Or (TestMode <> 0) Then Exit;
  If FnRumble = 0 Then Exit;
  Dummy := DllCall(FnRumble, PadIdx, L, R, 0);
  RumbleT := T;
End;

{ ==================================================================== }
{ Sons : flux de MDM.DLL fabrique a chaque pas                          }
{ ==================================================================== }

Var
  MdmMod, FnStream, FnFeed, FnStop : LongInt;
  StreamOn, Fed, SndErr, LastS : LongInt;   { Fed : echantillons ecrits (11 025 Hz) }
  Ring : Array[0..RingBytes - 1] Of Byte;
  CrashBuf : Array[0..7999] Of ShortInt;
  CrashPos, CrashLen, ClunkPos, ClunkLen : LongInt;
  ClunkBuf : Array[0..1199] Of ShortInt;
  EngPh, EngPh2, EngF, ScrPh, HornPh1, HornPh2, SirPh, SirT, NzSeed, NzHold, NzVal, GrvVal : LongInt;
  SirenVol, GravelVol : LongInt;

Procedure MdmLoad;
Begin
  MdmMod := 0; FnStream := 0; FnFeed := 0; FnStop := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('MDM'), LongInt(@MdmMod)) <> 0 Then
  Begin
    MdmMod := 0;
    Exit;
  End;
  FnStream := ProcOf(MdmMod, 'MDMSTREAM'); FnFeed := ProcOf(MdmMod, 'MDMFEED'); FnStop := ProcOf(MdmMod, 'MDMSTOP');
  If (FnStream = 0) Or (FnFeed = 0) Then
  Begin
    FnStream := 0; FnFeed := 0;
  End;
End;

Function Noise : LongInt;
Begin
  NzSeed := (NzSeed * 1103515245 + 12345) And $7FFFFFFF;
  Noise := ((NzSeed Shr 16) And 255) - 128;
End;

{ sons fabriques une fois : choc (bruit qui decroit, avec un fracas de
  verre) et cliquetis du levier }
Procedure MakeSounds;
Var K, Env, V, H, W : LongInt;
Begin
  NzSeed := 12345;
  CrashLen := 7600; H := 0; V := 0;
  For K := 0 To CrashLen - 1 Do
  Begin
    Env := 255 - K * 255 Div CrashLen;
    If H <= 0 Then
    Begin
      V := Noise;
      H := 1 + K Div 1500;
    End;
    Dec(H);
    W := V * Env Div 255;
    { fracas de verre : bruit aigu au debut }
    If K < 2500 Then W := W + Noise * (2500 - K) Div 5000;
    If K < 600 Then W := W + ((K Div 9) Mod 2) * 120 - 60;
    CrashBuf[K] := Clamp(W, -127, 127);
  End;
  ClunkLen := 900;
  For K := 0 To ClunkLen - 1 Do
  Begin
    Env := 255 - K * 255 Div ClunkLen;
    If ((K * 140 Div SndRate) Mod 2) = 0 Then V := 50 Else V := -50;
    W := Noise;
    ClunkBuf[K] := Clamp((V + W Div 4) * Env Div 255, -127, 127);
  End;
  CrashPos := -1; ClunkPos := -1;
End;

Procedure SndStop;
Begin
  If (StreamOn <> 0) And (FnStop <> 0) Then Dummy := DllCall(FnStop, 0, 0, 0, 0);
  StreamOn := 0;
End;

Procedure PlayCrash;
Begin
  CrashPos := 0;
End;

Procedure PlayClunk;
Begin
  ClunkPos := 0;
End;

{ fabrique N echantillons a partir de la position Fed de l'anneau }
Procedure Synth(N : LongInt);
Var K, P, F, F0, Fi, S, E, Thr, Cyl, A1, A2, Nz, Vol, Sq, Ph, ScrF, ScrV, HornV, SirF : LongInt;
Begin
  If N <= 0 Then Exit;
  Cyl := ModCyl[Model];
  { frequence des allumages : regime x cylindres / 120 (glissement d'une
    tranche a l'autre) }
  F := RpmDisp * Cyl Div 120;
  If State = S_OVER Then F := 0;
  F0 := EngF;
  If F0 = 0 Then F0 := F;
  EngF := F;
  Thr := Throttle;
  If (ShiftT > 0) Or (State <> S_DRIVE) Then Thr := 0;
  { timbre : les petits moteurs grondent (sous-harmonique), les gros sont
    plus lisses et plus aigus }
  A2 := 24 - Cyl * 3 Div 2;
  If A2 < 4 Then A2 := 4;
  A1 := 30 + Thr * 22 Div 1024;
  Nz := 4 + Thr * 10 Div 1024;
  ScrV := 0;
  If Screech > 0 Then ScrV := MinI(34, 10 + Screech Div 4);
  HornV := 0;
  If HornT > 0 Then HornV := 20;
  SirF := 0;
  If SirenVol > 0 Then
  Begin
    If (SirT Div 4000) Mod 2 = 0 Then SirF := 720 Else SirF := 960;
  End;
  For K := 0 To N - 1 Do
  Begin
    Fi := F0 + (F - F0) * K Div N;
    S := 0;
    If Fi > 0 Then
    Begin
      EngPh := (EngPh + Fi * 65536 Div SndRate) And $FFFF;
      EngPh2 := (EngPh2 + Fi * 32768 Div SndRate) And $FFFF;
      { dent de scie qui retombe a chaque allumage + sous-harmonique }
      E := (32768 - EngPh) Div 512;
      If EngPh2 < 32768 Then Sq := A2 Else Sq := -A2;
      If NzHold <= 0 Then
      Begin
        NzVal := Noise;
        NzHold := 3;
      End;
      Dec(NzHold);
      S := E * A1 Div 64 + Sq + NzVal * Nz Div 128;
    End;
    If ScrV > 0 Then
    Begin
      ScrF := 1900 + (Noise * 3);
      ScrPh := (ScrPh + ScrF * 65536 Div SndRate) And $FFFF;
      If ScrPh < 32768 Then S := S + ScrV Else S := S - ScrV;
      S := S + Noise * ScrV Div 256;
    End;
    If GravelVol > 0 Then
    Begin
      If (K And 7) = 0 Then GrvVal := Noise;
      S := S + GrvVal * GravelVol Div 128;
    End;
    If HornV > 0 Then
    Begin
      HornPh1 := (HornPh1 + 392 * 65536 Div SndRate) And $FFFF;
      HornPh2 := (HornPh2 + 494 * 65536 Div SndRate) And $FFFF;
      If HornPh1 < 32768 Then S := S + HornV Else S := S - HornV;
      If HornPh2 < 32768 Then S := S + HornV Else S := S - HornV;
    End;
    If SirF > 0 Then
    Begin
      SirPh := (SirPh + SirF * 65536 Div SndRate) And $FFFF;
      If SirPh < 32768 Then S := S + SirenVol Else S := S - SirenVol;
    End;
    Inc(SirT);
    If CrashPos >= 0 Then
    Begin
      S := S + CrashBuf[CrashPos];
      Inc(CrashPos);
      If CrashPos >= CrashLen Then CrashPos := -1;
    End;
    If ClunkPos >= 0 Then
    Begin
      S := S + ClunkBuf[ClunkPos];
      Inc(ClunkPos);
      If ClunkPos >= ClunkLen Then ClunkPos := -1;
    End;
    { 4 trames stereo 16 bits par echantillon (interpolation lineaire) }
    S := Clamp(S, -127, 127) * 200;
    P := LongInt(@Ring) + ((Fed + K) Mod RingS) * 16;
    For Ph := 1 To 4 Do
    Begin
      E := LastS + (S - LastS) * Ph Div 4;
      WrW(P, E And $FFFF); WrW(P + 2, E And $FFFF);
      P := P + 4;
    End;
    LastS := S;
  End;
End;

{ a chaque pas : ecrire le son 0,22 s en avance. L'avance se compte sur
  l'horloge (millisecondes depuis le debut du flux) et non sur la seule
  position jouee : MDM ne compte pas le silence des manques dans cette
  position, qui reste donc en arriere au debut ; sans l'horloge, le flux
  attendrait une position qui n'avance pas. On n'ecrit jamais par-dessus
  ce qui n'a pas ete joue (au plus RingS - 256 echantillons d'avance).
  Les positions de MDM sont en octets (16 par echantillon). }
Var
  SndT0 : LongInt;

Procedure SndPump;
Var Played, Target, N, Lim : LongInt;
Begin
  If StreamOn = 0 Then Exit;
  Played := DllCall(FnFeed, Fed * 16, 0, 0, 0);
  If Played < 0 Then
  Begin
    If BenchOn <> 0 Then Log('VOITURE : flux arrete apres ' + IStr(Fed) + ' octets');
    StreamOn := 0;
    Exit;
  End;
  Played := Played Div 16;
  Target := (NowMs - SndT0) * (SndRate Div 25) Div 40 + 4800;
  If Target < Played + 2400 Then
  Begin
    { la carte va plus vite que l'horloge : on se recale aussi }
    Target := Played + 2400;
    SndT0 := NowMs - (Target - 4800) * 40 Div (SndRate Div 25);
  End;
  Lim := Played + RingS - 256;
  If Target > Lim Then
  Begin
    { l'horloge va plus vite que la carte : on se recale }
    Target := Lim;
    SndT0 := NowMs - (Target - 4800) * 40 Div (SndRate Div 25);
  End;
  N := Target - Fed;
  If N > 0 Then
  Begin
    Synth(N);
    Fed := Fed + N;
    Dummy := DllCall(FnFeed, Fed * 16, 0, 0, 0);
  End;
End;

Procedure SndStart;
Begin
  StreamOn := 0; Fed := 0;
  If (SoundOn = 0) Or (TestMode <> 0) Or (FnStream = 0) Then Exit;
  FillChar(Ring, RingBytes, 0); LastS := 0;
  { un peu de son d'avance avant de lancer le flux }
  Synth(2400);
  Fed := 2400;
  SndT0 := NowMs;
  SndErr := DllCall5(FnStream, LongInt(@Ring), RingBytes, OutRate, 16, 2);
  If SndErr = 0 Then
  Begin
    StreamOn := 1;
    Dummy := DllCall(FnFeed, Fed * 16, 0, 0, 0);
  End;
  If BenchOn <> 0 Then Log('VOITURE : son ' + IStr(Ord(MdmMod <> 0)) + ', flux ' + IStr(SndErr));
End;

{ ==================================================================== }
{ Palette                                                               }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt); Register;
Var A : LongInt;
Begin
  Pal[I] := C;
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255); WrB(A + 3, 0);
End;

Function RGB(R, G, B : LongInt) : LongInt; Register;
Begin
  RGB := (Clamp(R, 0, 255) Shl 16) Or (Clamp(G, 0, 255) Shl 8) Or Clamp(B, 0, 255);
End;

{ melange de deux couleurs : T sur 256 }
Function Mix(A, B, T : LongInt) : LongInt; Register;
Begin
  Mix := RGB(((A Shr 16) And 255) + (((B Shr 16) And 255) - ((A Shr 16) And 255)) * T Div 256,
             ((A Shr 8) And 255) + (((B Shr 8) And 255) - ((A Shr 8) And 255)) * T Div 256,
             (A And 255) + ((B And 255) - (A And 255)) * T Div 256);
End;

Const
  FogBase : Array[0..8] Of LongInt = ($4CA040, $3E9036, $6E6E74, $64646A, $C81E1E, $F0F0F0, $F4F4F4,
    $9A8C6E, $8C7E62);
  FogCol = $B4C8DC;
  FixCol : Array[0..55] Of LongInt = (
    $1E4A22, $2E6E30, $4A9640, $78C058,    { arbres }
    $143C22, $1E5A30, $347C44,             { sapins }
    $4A2E18, $7A5030,                      { troncs }
    $F4F4F4, $C8C8CC, $8C8C94, $4A4A50, $1C1C20,
    $D21E1E, $7A1010, $F0C814, $F08C1E, $1E50B4, $1E8C3C,
    $A8A098, $847C74, $5A544E,             { rochers }
    $EAD8B4, $B4A07C, $B43C28, $782416, $4A6E96, $9CC4E6,
    $1E2838, $7896B4, $141414, $DCDCE0, $7C7C84, $B41414, $FF3C28, $FFF6C8, $F0F0DC,
    $1E3CFF, $FF1E1E, $2E5A22, $5A8C3C, $8C6E46, $FAFAF0,
    $FFB428, $E6BE3C, $D2BE8C, $A08C64, $6E5034, $463220,
    $6E6E78, $50505A, $C8C8D2, $A0A0AA, $FFFFF0, $3C3C44);

Procedure InitPal;
Var I, K, T : LongInt;
Begin
  For I := 0 To 255 Do SetPal(I, 0);
  SetPal(P_BLACK, $0C0C0C);
  { ciel : du bleu profond au voile clair de l'horizon }
  For I := 0 To 31 Do
  Begin
    T := I * I * 256 Div (31 * 31);
    SetPal(P_SKY + I, Mix(Mix($1A46A0, $3C78D2, I * 256 Div 31), $C8DCF0, T));
  End;
  SetPal(P_CLOUD, $FFFFFF); SetPal(P_CLOUD + 1, $E6ECF6); SetPal(P_CLOUD + 2, $C8D2E2); SetPal(P_CLOUD + 3, $A8B6CC);
  SetPal(P_MTN, $5A6E8E); SetPal(P_MTN + 1, $6C809E); SetPal(P_MTN + 2, $7E92AE); SetPal(P_MTN + 3, $4A5C7A);
  SetPal(P_MTN + 4, $90A2BC); SetPal(P_MTN + 5, $3E4E6A); SetPal(P_MTN + 6, $F2F6FC); SetPal(P_MTN + 7, $C4D0E4);
  SetPal(P_HILL, $3C6E3C); SetPal(P_HILL + 1, $4A7E46); SetPal(P_HILL + 2, $2E5A30); SetPal(P_HILL + 3, $5C8E52);
  SetPal(P_HILL + 4, $244A28); SetPal(P_HILL + 5, $6E9E5E); SetPal(P_HILL + 6, $1E3C22); SetPal(P_HILL + 7, $78A86A);
  { rampes de brouillard : 9 couleurs x 8 niveaux }
  For I := 0 To 8 Do
    For K := 0 To 7 Do
      SetPal(P_FOG + I * 8 + K, Mix(FogBase[I], FogCol, K * K * 220 Div 49));
  For I := 0 To 55 Do SetPal(C_TREED + I, FixCol[I]);
  For I := 0 To 23 Do SetPal(P_BODY + I, BodyRGB[I]);
  For I := 0 To 7 Do SetPal(P_INT + I, Mix($141416, $6A6A70, I * 256 Div 7));
  SetPal(C_CRACK, $E6F0FA); SetPal(C_MIRD, $1A1A1C); SetPal(C_MIRL, $5A5A60); SetPal(C_SHADOW, $000000);
  SetPal(C_BANY, $FFDC28); SetPal(C_BANR, $E62828); SetPal(C_PWHITE, $FFFFFF);
  SetPal(P_BEZ, $5A5A62); SetPal(P_BEZ + 1, $9696A0); SetPal(P_BEZ + 2, $D2D2DC); SetPal(P_BEZ + 3, $F8F8FF);
  SetPal(C_LAMPOFF, $3A3A30); SetPal(C_LAMPA, $FFB41E); SetPal(C_LAMPR, $FF2814); SetPal(C_LAMPG, $28E650);
  SetPal(C_HUB, $2A2A2E); SetPal(C_MARK, $E6C83C); SetPal(C_EMBLEM, $D2B45A);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, BW); WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
End;

{ couleurs du tableau de bord propres au modele }
Procedure ModelPal;
Var I, C : LongInt;
Begin
  SetPal(C_FACE, ModFace[Model]);
  SetPal(C_FACED, Mix(ModFace[Model], $000000, 70));
  SetPal(C_NUM, ModNum[Model]);
  SetPal(C_REDL, $E61E1E);
  SetPal(C_NEEDLE, ModNeedle[Model]);
  SetPal(C_NEEDLED, Mix(ModNeedle[Model], $000000, 110));
  For I := 0 To 2 Do SetPal(P_TRIM + I, ModTrim[Model * 3 + I]);
  SetPal(P_TRIM + 3, Mix(ModTrim[Model * 3 + 2], $FFFFFF, 90));
  C := ModDash[Model];
  SetPal(P_DASH, Mix(C, $000000, 90)); SetPal(P_DASH + 1, C); SetPal(P_DASH + 2, Mix(C, $FFFFFF, 30));
  SetPal(P_DASH + 3, Mix(C, $FFFFFF, 70));
  SetPal(C_LCDBG, Mix(ModLcd[Model], $080808, 236));
  SetPal(C_LCD, ModLcd[Model]);
  SetPal(C_LCDDIM, Mix(ModLcd[Model], $080808, 205));
  C := ModRim[Model];
  SetPal(P_RIM, Mix(C, $000000, 120)); SetPal(P_RIM + 1, C); SetPal(P_RIM + 2, Mix(C, $FFFFFF, 40));
  SetPal(P_RIM + 3, Mix(C, $FFFFFF, 110));
  C := ModSpoke[Model];
  SetPal(P_SPOKE, Mix(C, $000000, 100)); SetPal(P_SPOKE + 1, C); SetPal(P_SPOKE + 2, Mix(C, $FFFFFF, 90));
End;

{ table des couleurs assombries : la plus proche de 45 % de la couleur }
Procedure InitDark;
Var I, J, Best, D, BestD, R, G, B, R2, G2, B2 : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    R := ((Pal[I] Shr 16) And 255) * 45 Div 100; G := ((Pal[I] Shr 8) And 255) * 45 Div 100;
    B := (Pal[I] And 255) * 45 Div 100;
    Best := P_BLACK; BestD := $7FFFFFFF;
    For J := 1 To 205 Do
    Begin
      R2 := (Pal[J] Shr 16) And 255; G2 := (Pal[J] Shr 8) And 255; B2 := Pal[J] And 255;
      D := (R - R2) * (R - R2) * 3 + (G - G2) * (G - G2) * 4 + (B - B2) * (B - B2) * 2;
      If D < BestD Then
      Begin
        BestD := D; Best := J;
      End;
    End;
    Dark[I] := Best;
  End;
End;

{ ==================================================================== }
{ Dessin : cible (Fb, Cock, lutins, salle d'exposition), decoupage     }
{ ==================================================================== }

Var
  TgA, TgW, TgH : LongInt;            { cible : adresse, largeur, hauteur (lignes de bas en haut) }
  ClX1, ClY1, ClX2, ClY2 : LongInt;   { decoupage (inclus) }
  PolyX, PolyY : Array[0..63] Of LongInt;
  PolyN : LongInt;

Procedure Target(A, W, H : LongInt);
Begin
  TgA := A; TgW := W; TgH := H;
  ClX1 := 0; ClY1 := 0; ClX2 := W - 1; ClY2 := H - 1;
End;

Procedure SetClip(X1, Y1, X2, Y2 : LongInt);
Begin
  ClX1 := MaxI(0, X1); ClY1 := MaxI(0, Y1); ClX2 := MinI(TgW - 1, X2); ClY2 := MinI(TgH - 1, Y2);
End;

Function RowA(Y : LongInt) : LongInt; Register;
Begin
  RowA := TgA + (TgH - 1 - Y) * TgW;
End;

Procedure Pix(X, Y, C : LongInt); Register;
Var Q : PByte;
Begin
  If (X >= ClX1) And (X <= ClX2) And (Y >= ClY1) And (Y <= ClY2) Then
  Begin
    Q := Pointer(TgA + (TgH - 1 - Y) * TgW + X);
    Q^ := C;
  End;
End;

Function GetPix(X, Y : LongInt) : LongInt; Register;
Var Q : PByte;
Begin
  GetPix := 0;
  If (X >= 0) And (X < TgW) And (Y >= 0) And (Y < TgH) Then
  Begin
    Q := Pointer(TgA + (TgH - 1 - Y) * TgW + X);
    GetPix := Q^;
  End;
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Var Q : PByte;
Begin
  If (Y < ClY1) Or (Y > ClY2) Then Exit;
  If X1 < ClX1 Then X1 := ClX1;
  If X2 > ClX2 Then X2 := ClX2;
  If X2 < X1 Then Exit;
  Q := Pointer(TgA + (TgH - 1 - Y) * TgW + X1);
  FillChar(Q^, X2 - X1 + 1, C);
End;

Procedure Bar(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  For Y := MaxI(Y1, ClY1) To MinI(Y2, ClY2) Do HLine(X1, X2, Y, C);
End;

{ cadre en relief : clair en haut a gauche, sombre en bas a droite }
Procedure Bevel(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  HLine(X1, X2, Y1, Lt); Bar(X1, Y1, X1, Y2, Lt);
  HLine(X1, X2, Y2, Dk); Bar(X2, Y1, X2, Y2, Dk);
End;

Procedure Line(X1, Y1, X2, Y2, C : LongInt);
Var Dx, Dy, Sx, Sy, E, E2 : LongInt;
Begin
  Dx := AbsI(X2 - X1); Dy := -AbsI(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy;
  While True Do
  Begin
    Pix(X1, Y1, C);
    If (X1 = X2) And (Y1 = Y2) Then Break;
    E2 := 2 * E;
    If E2 >= Dy Then
    Begin
      E := E + Dy; X1 := X1 + Sx;
    End;
    If E2 <= Dx Then
    Begin
      E := E + Dx; Y1 := Y1 + Sy;
    End;
  End;
End;

Procedure PBegin;
Begin
  PolyN := 0;
End;

Procedure PAdd(X, Y : LongInt);
Begin
  If PolyN < 64 Then
  Begin
    PolyX[PolyN] := X; PolyY[PolyN] := Y;
    Inc(PolyN);
  End;
End;

{ remplissage du polygone (pair-impair, coordonnees x 16) }
Procedure PFill16(C : LongInt);
Var Y, I, J, K, N, Y0, Y1, Ya, Yb, Xa, Xb, T, Yc : LongInt; Xs : Array[0..63] Of LongInt;
Begin
  If PolyN < 3 Then Exit;
  Y0 := PolyY[0]; Y1 := PolyY[0];
  For I := 1 To PolyN - 1 Do
  Begin
    If PolyY[I] < Y0 Then Y0 := PolyY[I];
    If PolyY[I] > Y1 Then Y1 := PolyY[I];
  End;
  Y0 := MaxI(Y0 Div 16, ClY1); Y1 := MinI(Y1 Div 16 + 1, ClY2);
  For Y := Y0 To Y1 Do
  Begin
    Yc := Y * 16 + 8;
    N := 0;
    J := PolyN - 1;
    For I := 0 To PolyN - 1 Do
    Begin
      Ya := PolyY[J]; Yb := PolyY[I];
      If ((Ya <= Yc) And (Yb > Yc)) Or ((Yb <= Yc) And (Ya > Yc)) Then
      Begin
        Xa := PolyX[J]; Xb := PolyX[I];
        If N < 64 Then
        Begin
          Xs[N] := Xa + (Xb - Xa) * (Yc - Ya) Div (Yb - Ya);
          Inc(N);
        End;
      End;
      J := I;
    End;
    { tri par insertion }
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
      HLine((Xs[I] + 8) Div 16, (Xs[I + 1] + 7) Div 16 - 1, Y, C);
      I := I + 2;
    End;
  End;
End;

{ polygone en points entiers }
Procedure PFill(C : LongInt);
Var I : LongInt;
Begin
  For I := 0 To PolyN - 1 Do
  Begin
    PolyX[I] := PolyX[I] * 16; PolyY[I] := PolyY[I] * 16;
  End;
  PFill16(C);
End;

Procedure Disc(Cx, Cy, R, C : LongInt);
Var Y, W : LongInt;
Begin
  For Y := -R To R Do
  Begin
    W := ISqrt(R * R - Y * Y + R);
    HLine(Cx - W, Cx + W, Cy + Y, C);
  End;
End;

Procedure Ellipse(Cx, Cy, Rx, Ry, C : LongInt);
Var Y, W : LongInt;
Begin
  If Ry <= 0 Then Exit;
  For Y := -Ry To Ry Do
  Begin
    W := Rx * ISqrt(Ry * Ry - Y * Y + Ry) Div Ry;
    HLine(Cx - W, Cx + W, Cy + Y, C);
  End;
End;

{ quadrilatere tourne : segment de (cx,cy) a la distance R1..R2 dans la
  direction A (1024 pas par tour, 0 = en haut, sens des aiguilles d'une
  montre), largeur W1 (interieur) et W2 (exterieur), coordonnees x 16 }
Procedure RotQuad(Cx, Cy, A, R1, R2, W1, W2, C : LongInt);
Var Sx, Sy, Px, Py : LongInt;
Begin
  Sx := ISin(A); Sy := -ICos(A);              { direction }
  Px := -Sy; Py := Sx;                        { perpendiculaire }
  PBegin;
  PAdd(Cx * 16 + (Sx * R1 + Px * W1) Div 1024, Cy * 16 + (Sy * R1 + Py * W1) Div 1024);
  PAdd(Cx * 16 + (Sx * R2 + Px * W2) Div 1024, Cy * 16 + (Sy * R2 + Py * W2) Div 1024);
  PAdd(Cx * 16 + (Sx * R2 - Px * W2) Div 1024, Cy * 16 + (Sy * R2 - Py * W2) Div 1024);
  PAdd(Cx * 16 + (Sx * R1 - Px * W1) Div 1024, Cy * 16 + (Sy * R1 - Py * W1) Div 1024);
  PFill16(C);
End;

{ texte avec la police 8 x 16 du VGA ; a l'echelle 1, la ligne et le
  decoupage vertical sont calcules une fois par rangee (demande 278) }
Procedure Text(X, Y : LongInt; S : String; C, Sc : LongInt);
Var I, R, K, B, Yr, Ra, Px : LongInt; Q : PByte;
Begin
  If FontH = 0 Then Exit;
  If Sc = 1 Then
  Begin
    For R := 0 To FontH - 1 Do
    Begin
      Yr := Y + R;
      If (Yr < ClY1) Or (Yr > ClY2) Then Continue;
      Ra := TgA + (TgH - 1 - Yr) * TgW;
      For I := 1 To Length(S) Do
      Begin
        B := Font[Ord(S[I]) * FontH + R];
        If B <> 0 Then
          For K := 0 To 7 Do
            If (B And ($80 Shr K)) <> 0 Then
            Begin
              Px := X + (I - 1) * 8 + K;
              If (Px >= ClX1) And (Px <= ClX2) Then
              Begin
                Q := Pointer(Ra + Px);
                Q^ := C;
              End;
            End;
      End;
    End;
    Exit;
  End;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      If B <> 0 Then
        For K := 0 To 7 Do
          If (B And ($80 Shr K)) <> 0 Then
          Begin
            If Sc = 1 Then Pix(X + (I - 1) * 8 + K, Y + R, C)
            Else Bar(X + ((I - 1) * 8 + K) * Sc, Y + R * Sc, X + ((I - 1) * 8 + K) * Sc + Sc - 1, Y + R * Sc + Sc - 1, C);
          End;
    End;
End;

Procedure TextSh(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  Text(X + Sc, Y + Sc, S, C_SHADOW, Sc);
  Text(X, Y, S, C, Sc);
End;

Procedure TextC(Cx, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  TextSh(Cx - Length(S) * 4 * Sc, Y, S, C, Sc);
End;

{ petite police 5 x 7 }
Procedure MiniT(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, G : LongInt; Ln : String[5];
Begin
  For I := 1 To Length(S) Do
  Begin
    G := Pos(S[I], MiniChars) - 1;
    If G >= 0 Then
      For R := 0 To 6 Do
      Begin
        Ln := MiniFont[G * 7 + R];
        For K := 1 To 5 Do If Ln[K] = '#' Then Pix(X + (I - 1) * 6 + K - 1, Y + R, C);
      End;
  End;
End;

Procedure MiniC(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  MiniT(Cx - (Length(S) * 6 - 1) Div 2, Y, S, C);
End;

{ ==================================================================== }
{ La route : virages, cotes, decor (fabriques a partir de la graine)   }
{ ==================================================================== }

Var
  SegSp : Array[0..NSeg * 4 - 1] Of Byte;          { decor : 0 pres a gauche, 1 pres a droite, 2 loin a gauche, 3 loin a droite }
  SegOf : Array[0..NSeg * 4 - 1] Of LongInt;       { position laterale (cm, < 0 a gauche) }
  TrackSeed : LongInt;

{ lissage : T sur 1024 -> 0..1024 (debut et fin en douceur) }
Function Smooth(T : LongInt) : LongInt; Register;
Begin
  Smooth := T * T Div 1024 * (3072 - 2 * T) Div 1024;
End;

Procedure PutSp(S, Slot, K, Ofs : LongInt);
Begin
  If (S < 0) Or (S >= NSeg) Then Exit;
  If SegSp[S * 4 + Slot] <> 0 Then Exit;
  SegSp[S * 4 + Slot] := K;
  SegOf[S * 4 + Slot] := Ofs;
End;

Procedure BuildTrack;
Var S, L, I, C, E, H0, H1, N0, N1, Z, K, Side, Zn, Sv : LongInt;
Begin
  Sv := Seed;
  Seed := TrackSeed;
  FillChar(SegSp, SizeOf(SegSp), 0);
  For S := 0 To NSeg - 1 Do
  Begin
    SegCurve[S] := 0; SegZone[S] := 0; SegOf[S * 4] := 0;
  End;
  { virages : entree, tenue, sortie }
  S := 40;
  While S < NSeg - 60 Do
  Begin
    L := 30 + Rnd(110);
    If S + L > NSeg - 40 Then L := NSeg - 40 - S;
    If Rnd(10) < 4 Then C := 0
    Else
    Begin
      C := 3 + Rnd(19);
      If Rnd(100) < 25 Then C := C + Rnd(6);
      If Rnd(2) = 0 Then C := -C;
    End;
    E := L Div 4;
    For I := 0 To L - 1 Do
    Begin
      If I < E Then SegCurve[S + I] := C * Smooth(I * 1024 Div E) Div 1024
      Else If I >= L - E Then SegCurve[S + I] := C * Smooth((L - I) * 1024 Div E) Div 1024
      Else SegCurve[S + I] := C;
    End;
    S := S + L;
  End;
  { cotes et descentes : altitudes de passage, pente de 6 % au plus }
  For S := 0 To NSeg Do SegY[S] := 0;
  N0 := 50; H0 := 0;
  While N0 < NSeg - 1 Do
  Begin
    L := 40 + Rnd(140);
    N1 := N0 + L;
    If N1 > NSeg - 30 Then
    Begin
      N1 := NSeg;
      H1 := 0;
    End
    Else
    Begin
      H1 := H0 + (Rnd(2 * L * 24) - L * 24);
      If H1 > 9000 Then H1 := 9000 - Rnd(2000);
      If H1 < -4000 Then H1 := -4000 + Rnd(2000);
      If Rnd(5) = 0 Then H1 := H0;
    End;
    For I := N0 To N1 - 1 Do SegY[I] := H0 + (H1 - H0) * Smooth((I - N0) * 1024 Div (N1 - N0)) Div 1024;
    N0 := N1; H0 := H1;
  End;
  SegY[NSeg] := SegY[0];
  { paysages : 0 foret, 1 champs, 2 montagne, 3 village }
  S := 0; Zn := 1;
  While S < NSeg Do
  Begin
    L := 160 + Rnd(260);
    For I := S To MinI(NSeg - 1, S + L - 1) Do SegZone[I] := Zn;
    S := S + L;
    Zn := (Zn + 1 + Rnd(3)) Mod 4;
  End;
  { balises tous les 48 m, des deux cotes }
  For S := 0 To NSeg - 1 Do
    If S Mod 8 = 0 Then
    Begin
      PutSp(S, 0, SP_POST, -(RW + 90));
      PutSp(S, 1, SP_POST, RW + 90);
    End;
  { panneaux de virage a l'exterieur des virages serres }
  For S := 2 To NSeg - 1 Do
    If (AbsI(SegCurve[S]) >= 12) And (S Mod 3 = 0) Then
    Begin
      If SegCurve[S] > 0 Then PutSp(S, 2, SP_CHEVR, -(RW + 160))
      Else PutSp(S, 3, SP_CHEVL, RW + 160);
    End;
  { bornes kilometriques et limitations de vitesse }
  For S := 1 To NSeg - 1 Do
  Begin
    If S Mod 167 = 0 Then PutSp(S, 3, SP_KM, RW + 140);
    If S Mod 420 = 60 Then PutSp(S, 3, SP_LIMIT, RW + 170);
  End;
  { decor selon le paysage }
  For S := 4 To NSeg - 1 Do
  Begin
    Zn := SegZone[S];
    For Side := 0 To 1 Do
    Begin
      If Side = 0 Then Z := -1 Else Z := 1;
      K := Rnd(100);
      Case Zn Of
        0 :
          Begin
            If K < 55 Then PutSp(S, 2 + Side, SP_PINE, Z * (RW + 420 + Rnd(1800)))
            Else If K < 80 Then PutSp(S, 2 + Side, SP_TREE, Z * (RW + 600 + Rnd(2000)));
            If Rnd(100) < 20 Then PutSp(S, Side, SP_PINE, Z * (RW + 2400 + Rnd(2500)));
          End;
        1 :
          Begin
            If K < 12 Then PutSp(S, 2 + Side, SP_TREE, Z * (RW + 700 + Rnd(3000)))
            Else If K < 24 Then PutSp(S, 2 + Side, SP_BUSH, Z * (RW + 350 + Rnd(900)))
            Else If (K < 26) And (S Mod 9 = 0) Then PutSp(S, 2 + Side, SP_BILL, Z * (RW + 900))
            Else If (K < 28) And (S Mod 9 = 0) Then PutSp(S, 2 + Side, SP_BILL2, Z * (RW + 900));
          End;
        2 :
          Begin
            If K < 25 Then PutSp(S, 2 + Side, SP_ROCK, Z * (RW + 380 + Rnd(1200)))
            Else If K < 50 Then PutSp(S, 2 + Side, SP_PINE, Z * (RW + 600 + Rnd(2500)));
          End;
        3 :
          Begin
            If (K < 22) And (S Mod 4 = 0) Then PutSp(S, 2 + Side, SP_HOUSE, Z * (RW + 1100 + Rnd(900)))
            Else If K < 34 Then PutSp(S, 2 + Side, SP_TREE, Z * (RW + 500 + Rnd(1500)))
            Else If K < 44 Then PutSp(S, 2 + Side, SP_BUSH, Z * (RW + 300 + Rnd(500)));
            If (Side = 1) And (S Mod 10 = 5) Then PutSp(S, 1, SP_POLE, RW + 260);
          End;
      End;
    End;
  End;
  { police : 4 radars sur le parcours, a droite }
  NPol := 0;
  For I := 0 To 3 Do
  Begin
    S := 500 + I * 900 + Rnd(300);
    While (S < NSeg - 1) And (AbsI(SegCurve[S]) > 6) Do Inc(S);
    If S < NSeg - 1 Then
    Begin
      SegSp[S * 4 + 3] := SP_POLICE; SegOf[S * 4 + 3] := RW + 380;
      SegSp[S * 4 + 1] := 0;
      PolZ[NPol] := S;
      Inc(NPol);
    End;
  End;
  { pas de decor sur la ligne de depart }
  For S := 0 To 3 Do
  Begin
    SegSp[S * 4 + 2] := 0; SegSp[S * 4 + 3] := 0;
  End;
  Seed := Sv;
End;

{ numero du radar de police du segment S }
Function PoliceIx(S : LongInt) : LongInt; Register;
Var I : LongInt;
Begin
  PoliceIx := 0;
  For I := 0 To NPol - 1 Do If PolZ[I] = S Then PoliceIx := I;
End;

Function SegOfZ(Z : LongInt) : LongInt; Register;
Begin
  Z := Z Mod TrackLen;
  If Z < 0 Then Z := Z + TrackLen;
  SegOfZ := Z Div SEGL;
End;

{ altitude de la route a Z (cm) }
Function RoadY(Z : LongInt) : LongInt; Register;
Var S, F : LongInt;
Begin
  Z := Z Mod TrackLen;
  If Z < 0 Then Z := Z + TrackLen;
  S := Z Div SEGL; F := Z Mod SEGL;
  RoadY := SegY[S] + (SegY[S + 1] - SegY[S]) * F Div SEGL;
End;

{ ecart de Z a Z0 sur la boucle : -TrackLen/2 .. TrackLen/2 }
Function DZ(Z, Z0 : LongInt) : LongInt; Register;
Var D : LongInt;
Begin
  D := (Z - Z0) Mod TrackLen;
  If D < 0 Then D := D + TrackLen;
  If D > TrackLen Div 2 Then D := D - TrackLen;
  DZ := D;
End;

{ ==================================================================== }
{ Panoramas : ciel, nuages, montagnes, collines                         }
{ ==================================================================== }

Procedure P1Pix(X, Y, C : LongInt); Register;
Begin
  If (Y >= 0) And (Y < HZ + 8) Then Pan1[Y * 1024 + (X And 1023)] := C;
End;

Procedure Cloud(Cx, Cy, W : LongInt);
Var K, Bx, By, R, X, Y, D, C : LongInt;
Begin
  For K := 0 To 6 + W Div 12 Do
  Begin
    Bx := Cx + Rnd(W) - W Div 2; By := Cy + Rnd(6) - 3;
    R := 5 + Rnd(7);
    If AbsI(Bx - Cx) < W Div 4 Then R := R + 3;
    For Y := -R To R Do
      For X := -R * 2 To R * 2 Do
      Begin
        D := (X * X) Div 4 + Y * Y;
        If D <= R * R Then
        Begin
          If Y < -R Div 3 Then C := P_CLOUD
          Else If Y < R Div 3 Then C := P_CLOUD + 1
          Else If Y < R * 2 Div 3 Then C := P_CLOUD + 2
          Else C := P_CLOUD + 3;
          If (Y >= 2) And (By + Y > Cy + 4) Then C := P_CLOUD + 3;
          P1Pix(Bx + X, By + Y, C);
        End;
      End;
  End;
End;

Procedure BuildPanoramas;
Var X, Y, H, H2, C, K, Sv, Sl, Top, D : LongInt; Hm, Hh : Array[0..1023] Of LongInt;
Begin
  Sv := Seed;
  Seed := TrackSeed + 77;
  { ciel en degrade }
  For Y := 0 To HZ + 7 Do
  Begin
    If Y >= HZ Then C := P_SKY + 31 Else C := P_SKY + Y * 31 Div HZ;
    FillChar(Pan1[Y * 1024], 1024, C);
  End;
  { nuages }
  For K := 0 To 9 Do Cloud(K * 103 + Rnd(60), 14 + Rnd(34), 40 + Rnd(70));
  { montagnes : somme de sinusoides periodiques + bruit }
  For X := 0 To 1023 Do
    Hm[X] := 34 + (ISin(X * 2) * 12 + ISin(X * 3 + 100) * 9 + ISin(X * 7 + 40) * 6 + ISin(X * 11 + 300) * 3) Div 16384;
  For K := 0 To 2 Do
    For X := 0 To 1023 Do
      Hm[X] := Hm[X] + (Rnd(5) - 2) * 0 + (ISin(X * (13 + K * 6) + K * 91) * (3 - K)) Div 16384;
  For X := 0 To 1023 Do
  Begin
    H := Hm[X];
    If H < 10 Then H := 10;
    Sl := Hm[(X + 1) And 1023] - Hm[(X + 1023) And 1023];
    Top := HZ + 6 - H;
    For Y := Top To HZ + 7 Do
    Begin
      D := Y - Top;
      { versant eclaire (a gauche) ou a l'ombre, voile vers le bas }
      If Sl > 0 Then C := P_MTN + 4 Else If Sl < 0 Then C := P_MTN + 3 Else C := P_MTN + 1;
      If D > 14 Then
      Begin
        If Sl > 0 Then C := P_MTN + 2 Else C := P_MTN;
      End;
      If D > 26 Then C := P_MTN + 1;
      { neige sur les sommets }
      If (H > 42) And (D < (H - 40) Div 2 + 2) Then
      Begin
        If Sl < 0 Then C := P_MTN + 7 Else C := P_MTN + 6;
      End;
      If ((X * 7 + Y * 13) Mod 23 = 0) And (D > 3) Then C := P_MTN + 5;
      P1Pix(X, Y, C);
    End;
  End;
  { collines (plus proches) : lisiere d'arbres }
  FillChar(Pan2, SizeOf(Pan2), 0);
  For X := 0 To 1023 Do
    Hh[X] := 12 + (ISin(X * 3 + 500) * 8 + ISin(X * 5 + 211) * 5 + ISin(X * 9 + 17) * 3) Div 16384;
  For X := 0 To 1023 Do
  Begin
    H := Hh[X];
    If H < 3 Then H := 3;
    { couronnes d'arbres sur la crete }
    H2 := H + (ISin(X * 64 + Rnd(40)) * 2 + 16384 * 2) Div 16384 + Rnd(2);
    Sl := Hh[(X + 1) And 1023] - Hh[(X + 1023) And 1023];
    For Y := 40 - H2 To 47 Do
    Begin
      D := Y - (40 - H2);
      If D < 3 Then C := P_HILL + 6
      Else If D < 6 Then C := P_HILL + 4
      Else If Sl > 0 Then C := P_HILL + 3
      Else C := P_HILL;
      If (D > 8) And (((X * 5 + Y * 3) Mod 11) = 0) Then C := P_HILL + 2;
      If Y >= 44 Then C := P_HILL + 1;
      If Y >= 0 Then Pan2[Y * 1024 + X] := C;
    End;
  End;
  Seed := Sv;
End;

{ ==================================================================== }
{ Lutins : decor et voitures, dessines au demarrage                     }
{ ==================================================================== }

Procedure SprBegin(K, W, H, WW, WH, Hit : LongInt);
Begin
  SprOfs[K] := NSprBuf; SprW[K] := W; SprH[K] := H; SprWW[K] := WW; SprWH[K] := WH; SprHit[K] := Hit;
  FillChar(SprBuf[NSprBuf], W * H, 0);
  Target(LongInt(@SprBuf[NSprBuf]), W, H);
  NSprBuf := NSprBuf + W * H;
End;

{ y vers le bas dans les lutins aussi (Pix retourne les lignes) }
Procedure Speckle(X1, Y1, X2, Y2, From, To_, N : LongInt);
Var K, X, Y : LongInt;
Begin
  For K := 1 To N Do
  Begin
    X := X1 + Rnd(X2 - X1 + 1); Y := Y1 + Rnd(Y2 - Y1 + 1);
    If GetPix(X, Y) = From Then Pix(X, Y, To_);
  End;
End;

Procedure DrawPine;
Var L, Y, W, Cy : LongInt;
Begin
  SprBegin(SP_PINE, 40, 96, 520, 1250, 90);
  Bar(18, 82, 21, 95, C_TRUNKD); Bar(18, 82, 19, 95, C_TRUNKL);
  For L := 0 To 4 Do
  Begin
    Cy := 6 + L * 16;
    For Y := 0 To 22 Do
    Begin
      W := (Y + 2) * (8 + L * 3) Div 24;
      HLine(20 - W, 20 + W, Cy + Y, C_PINEM);
      HLine(20 - W, 20 - W + W Div 2, Cy + Y, C_PINEL);
      HLine(20 + W - W Div 2, 20 + W, Cy + Y, C_PINED);
      If Y > 18 Then HLine(20 - W, 20 + W, Cy + Y, C_PINED);
    End;
  End;
  Speckle(0, 0, 39, 88, C_PINEM, C_PINED, 260);
  Speckle(0, 0, 39, 88, C_PINEL, C_PINEM, 120);
End;

Procedure DrawTree;
Var K, X, Y, R : LongInt;
Begin
  SprBegin(SP_TREE, 64, 80, 760, 1000, 70);
  Bar(29, 48, 35, 79, C_TRUNKD); Bar(29, 48, 31, 79, C_TRUNKL);
  Line(32, 56, 22, 44, C_TRUNKD); Line(33, 54, 44, 42, C_TRUNKD);
  For K := 0 To 13 Do
  Begin
    X := 14 + Rnd(36); Y := 12 + Rnd(30); R := 8 + Rnd(8);
    Disc(X, Y, R, C_TREED);
  End;
  For K := 0 To 11 Do
  Begin
    X := 12 + Rnd(34); Y := 10 + Rnd(26); R := 6 + Rnd(7);
    Disc(X, Y, R, C_TREEM);
  End;
  For K := 0 To 8 Do
  Begin
    X := 12 + Rnd(26); Y := 8 + Rnd(18); R := 3 + Rnd(5);
    Disc(X, Y, R, C_TREEL);
  End;
  Speckle(0, 0, 63, 56, C_TREEM, C_TREED, 300);
  Speckle(0, 0, 63, 56, C_TREEL, C_TREEH, 120);
  Speckle(0, 0, 63, 56, C_TREED, C_TREEM, 120);
End;

Procedure DrawBush;
Var K : LongInt;
Begin
  SprBegin(SP_BUSH, 40, 22, 300, 160, 0);
  For K := 0 To 6 Do Disc(6 + K * 5, 13 + Rnd(3), 6 + Rnd(3), C_BUSHD);
  For K := 0 To 5 Do Disc(7 + K * 5, 10 + Rnd(3), 4 + Rnd(2), C_BUSHL);
  Speckle(0, 0, 39, 21, C_BUSHL, C_TREEL, 40);
End;

Procedure DrawPost;
Begin
  SprBegin(SP_POST, 6, 26, 22, 100, 0);
  Bar(0, 0, 5, 25, C_WHITE); Bar(4, 0, 5, 25, C_LGRAY);
  Bar(0, 3, 5, 7, C_NBLACK);
  Bar(1, 4, 3, 6, C_ORA);
End;

Procedure DrawChevron(K, Dir : LongInt);
Var I, X : LongInt;
Begin
  SprBegin(K, 28, 40, 140, 210, 20);
  Bar(13, 18, 14, 39, C_GRAY);
  Bar(0, 0, 27, 19, C_DRED); Bar(1, 1, 26, 18, C_RED);
  For I := 0 To 2 Do
  Begin
    X := 4 + I * 8;
    PBegin;
    If Dir > 0 Then
    Begin
      PAdd(X, 3); PAdd(X + 4, 3); PAdd(X + 9, 10); PAdd(X + 4, 17); PAdd(X, 17); PAdd(X + 5, 10);
    End
    Else
    Begin
      PAdd(X + 9, 3); PAdd(X + 5, 3); PAdd(X, 10); PAdd(X + 5, 17); PAdd(X + 9, 17); PAdd(X + 4, 10);
    End;
    PFill(C_WHITE);
  End;
End;

Procedure DrawLimit;
Begin
  SprBegin(SP_LIMIT, 24, 46, 90, 230, 20);
  Bar(11, 20, 12, 45, C_GRAY);
  Disc(12, 11, 11, C_RED);
  Disc(12, 11, 8, C_WHITE);
  MiniT(7, 8, '90', C_NBLACK);
End;

Procedure DrawKm;
Begin
  SprBegin(SP_KM, 12, 24, 40, 90, 0);
  Bar(0, 4, 11, 23, C_WHITE); Bar(9, 4, 11, 23, C_LGRAY);
  Bar(0, 0, 11, 5, C_RED); Bar(1, 0, 10, 0, C_DRED);
  Bar(2, 10, 9, 15, C_NBLACK);
  Bar(3, 11, 8, 14, C_YEL);
End;

Procedure DrawRock;
Begin
  SprBegin(SP_ROCK, 48, 28, 420, 230, 160);
  PBegin; PAdd(2, 27); PAdd(4, 14); PAdd(12, 5); PAdd(24, 1); PAdd(36, 4); PAdd(45, 13); PAdd(47, 27); PFill(C_ROCKM);
  PBegin; PAdd(4, 20); PAdd(8, 10); PAdd(16, 5); PAdd(24, 3); PAdd(20, 12); PAdd(12, 22); PFill(C_ROCKL);
  PBegin; PAdd(30, 27); PAdd(36, 12); PAdd(45, 14); PAdd(47, 27); PFill(C_ROCKD);
  Speckle(0, 0, 47, 27, C_ROCKM, C_ROCKD, 90);
  Speckle(0, 0, 47, 27, C_ROCKL, C_ROCKM, 40);
  Bar(0, 26, 47, 27, C_ROCKD);
End;

Procedure DrawHouse;
Var X : LongInt;
Begin
  SprBegin(SP_HOUSE, 96, 72, 1100, 820, 520);
  { toit }
  PBegin; PAdd(4, 30); PAdd(22, 6); PAdd(74, 6); PAdd(92, 30); PFill(C_ROOF);
  PBegin; PAdd(48, 30); PAdd(66, 6); PAdd(74, 6); PAdd(92, 30); PFill(C_ROOFD);
  For X := 0 To 9 Do Line(22 + X * 5, 6, 8 + X * 8, 30, C_ROOFD);
  Bar(64, 0, 69, 12, C_WALLD); Bar(63, 0, 70, 1, C_DGRAY);
  { murs }
  Bar(8, 30, 88, 71, C_WALL); Bar(60, 30, 88, 71, C_WALLD);
  Bar(8, 30, 88, 32, C_WALLD);
  { fenetres et porte }
  Bar(16, 40, 28, 52, C_LGRAY); Bar(17, 41, 27, 51, C_WIN); Bar(17, 41, 21, 45, C_WINL); Bar(22, 41, 22, 51, C_LGRAY);
  Bar(36, 40, 48, 52, C_LGRAY); Bar(37, 41, 47, 51, C_WIN); Bar(37, 41, 41, 45, C_WINL); Bar(42, 41, 42, 51, C_LGRAY);
  Bar(66, 40, 76, 52, C_LGRAY); Bar(67, 41, 75, 51, C_WIN);
  Bar(30, 56, 38, 71, C_TRUNKD); Bar(31, 57, 37, 71, C_TRUNKL); Pix(36, 64, C_GOLD);
  Bar(14, 53, 30, 54, C_RED); Bar(34, 53, 50, 54, C_RED);
  Bar(0, 70, 95, 71, C_DGRAY);
End;

Procedure DrawBill(K : LongInt);
Begin
  SprBegin(K, 96, 60, 900, 560, 420);
  Bar(14, 38, 17, 59, C_POLED); Bar(78, 38, 81, 59, C_POLED);
  Bar(0, 0, 95, 39, C_DGRAY);
  If K = SP_BILL Then
  Begin
    Bar(2, 2, 93, 37, C_BLUE);
    Bar(2, 28, 93, 37, C_WHITE);
    Text(16, 6, 'OS2-ZERO', C_WHITE, 1);
    MiniT(6, 30, 'P', C_BLUE);
    MiniT(16, 30, 'Rl', C_BLUE);
  End
  Else
  Begin
    Bar(2, 2, 93, 37, C_ORA);
    Bar(4, 4, 91, 35, C_YEL);
    Text(20, 4, 'VULCAIN', C_DRED, 1);
    Text(16, 19, 'huile', C_NBLACK, 1);
    Disc(80, 26, 6, C_RED);
  End;
End;

Procedure DrawPole;
Begin
  SprBegin(SP_POLE, 16, 120, 60, 1050, 40);
  Bar(7, 0, 9, 119, C_POLE); Bar(7, 0, 7, 119, C_POLED);
  Bar(0, 6, 15, 7, C_POLE);
  Bar(1, 3, 2, 5, C_WHITE); Bar(13, 3, 14, 5, C_WHITE); Bar(7, 3, 8, 5, C_WHITE);
End;

{ voiture vue de dos (Dir = 0) ou de face (Dir = 1) ; Body = indice de la
  premiere nuance de carrosserie (remplacee au dessin) }
Procedure DrawCar(K, Kind, Dir : LongInt);
Var W, H, Top, Cab, L, R, B0, B1, B2 : LongInt;
Begin
  B0 := P_BODY; B1 := P_BODY + 1; B2 := P_BODY + 2;
  If Kind = CK_POLICE Then
  Begin
    B0 := C_LGRAY; B1 := C_WHITE; B2 := C_PWHITE;
  End;
  Case Kind Of
    CK_VAN : Begin W := 64; H := 62; End;
    CK_TRUCK : Begin W := 72; H := 92; End;
  Else
    Begin W := 64; H := 46; End;
  End;
  Case Kind Of
    CK_VAN : SprBegin(K, W, H, 200, 205, 100);
    CK_TRUCK : SprBegin(K, W, H, 250, 360, 125);
    CK_POLICE : SprBegin(K, W, H, 182, 150, 92);
  Else
    SprBegin(K, W, H, 178, 132, 90);
  End;
  { ombre et pneus }
  Bar(1, H - 4, W - 2, H - 1, C_NBLACK);
  Bar(4, H - 10, 11, H - 1, C_TYRE); Bar(W - 12, H - 10, W - 5, H - 1, C_TYRE);
  If Kind = CK_TRUCK Then
  Begin
    If Dir = 0 Then
    Begin
      { caisse vue de dos : portes, barre anti-encastrement, feux }
      Bar(2, 0, W - 3, H - 16, B1); Bar(2, 0, W - 3, 3, B2); Bar(W - 6, 0, W - 3, H - 16, B0);
      Bar(W Div 2, 6, W Div 2, H - 18, B0);
      Bar(6, 6, W - 7, 6, B0);
      Bar(20, 30, 22, 46, C_CHROMED); Bar(W - 23, 30, W - 21, 46, C_CHROMED);
      Bar(2, H - 16, W - 3, H - 11, C_DGRAY);
      Bar(4, H - 15, 11, H - 12, C_TAIL); Bar(W - 12, H - 15, W - 5, H - 12, C_TAIL);
      Bar(28, H - 15, 43, H - 12, C_PLATE);
      Bar(6, H - 8, W - 7, H - 7, C_CHROMED);
    End
    Else
    Begin
      { cabine de face, caisse au-dessus derriere }
      Bar(4, 0, W - 5, 30, B1); Bar(4, 0, W - 5, 2, B2);
      Bar(6, 30, W - 7, H - 12, C_WHITE); Bar(W - 12, 30, W - 7, H - 12, C_LGRAY);
      Bar(10, 34, W - 11, 54, C_GLASS); Bar(12, 36, 26, 44, C_GLASSH);
      Bar(10, 58, W - 11, 74, C_DGRAY);
      For L := 0 To 3 Do Bar(14, 60 + L * 4, W - 15, 61 + L * 4, C_CHROMED);
      Bar(7, 62, 13, 70, C_HEAD); Bar(W - 14, 62, W - 8, 70, C_HEAD);
      Bar(6, H - 12, W - 7, H - 9, C_CHROME);
    End;
    Exit;
  End;
  If Kind = CK_VAN Then Top := 2 Else Top := 4;
  If Kind = CK_VAN Then Cab := 30 Else Cab := 20;
  { pavillon (cabine) }
  PBegin;
  If Kind = CK_VAN Then
  Begin
    PAdd(5, Top); PAdd(W - 6, Top); PAdd(W - 4, Cab); PAdd(4, Cab);
  End
  Else
  Begin
    PAdd(14, Top); PAdd(W - 15, Top); PAdd(W - 6, Cab); PAdd(5, Cab);
  End;
  PFill(B1);
  If Kind = CK_VAN Then HLine(5, W - 6, Top, B2) Else HLine(14, W - 15, Top, B2);
  { vitre (lunette arriere ou pare-brise) }
  PBegin;
  If Kind = CK_VAN Then
  Begin
    If Dir = 0 Then
    Begin
      PAdd(8, Top + 4); PAdd(W Div 2 - 2, Top + 4); PAdd(W Div 2 - 2, Cab - 6); PAdd(8, Cab - 6); PFill(C_GLASS);
      PBegin; PAdd(W Div 2 + 2, Top + 4); PAdd(W - 9, Top + 4); PAdd(W - 9, Cab - 6); PAdd(W Div 2 + 2, Cab - 6);
    End
    Else
    Begin
      PAdd(8, Top + 8); PAdd(W - 9, Top + 8); PAdd(W - 7, Cab - 2); PAdd(7, Cab - 2);
    End;
  End
  Else
  Begin
    PAdd(17, Top + 3); PAdd(W - 18, Top + 3); PAdd(W - 10, Cab - 1); PAdd(9, Cab - 1);
  End;
  PFill(C_GLASS);
  If Kind = CK_VAN Then Bar(10, Top + 6, 18, Top + 9, C_GLASSH) Else Bar(19, Top + 5, 28, Top + 7, C_GLASSH);
  { caisse }
  Bar(2, Cab, W - 3, H - 9, B1);
  Bar(2, Cab, W - 3, Cab + 2, B2);
  Bar(W - 5, Cab, W - 3, H - 9, B0);
  If Kind = CK_POLICE Then
  Begin
    Bar(2, Cab + 8, W - 3, Cab + 11, C_NBLACK);
    { rampe de gyrophares }
    Bar(18, 0, W - 19, 3, C_DGRAY);
    Bar(19, 0, 30, 2, C_POLB); Bar(W - 31, 0, W - 20, 2, C_POLR);
  End;
  L := 4; R := W - 5;
  If Dir = 0 Then
  Begin
    { feux arriere, plaque, pare-chocs }
    Bar(L, Cab + 4, L + 10, Cab + 9, C_TAIL); Bar(L + 1, Cab + 5, L + 4, Cab + 7, C_TAILL);
    Bar(R - 10, Cab + 4, R, Cab + 9, C_TAIL); Bar(R - 4, Cab + 5, R - 1, Cab + 7, C_TAILL);
    Bar(W Div 2 - 8, Cab + 6, W Div 2 + 7, Cab + 11, C_PLATE);
    Bar(2, H - 12, W - 3, H - 9, C_DGRAY);
    Bar(8, H - 10, 12, H - 9, C_NBLACK);
  End
  Else
  Begin
    { phares, calandre, pare-chocs }
    Bar(L, Cab + 4, L + 11, Cab + 9, C_CHROME); Bar(L + 1, Cab + 5, L + 10, Cab + 8, C_HEAD);
    Bar(R - 11, Cab + 4, R, Cab + 9, C_CHROME); Bar(R - 10, Cab + 5, R - 1, Cab + 8, C_HEAD);
    Bar(L + 15, Cab + 4, R - 15, Cab + 10, C_NBLACK);
    For L := 0 To 2 Do HLine(19, W - 20, Cab + 5 + L * 2, C_DGRAY);
    Bar(W Div 2 - 8, H - 15, W Div 2 + 7, H - 12, C_PLATE);
    Bar(2, H - 12, W - 3, H - 9, C_CHROMED);
  End;
  { retroviseurs }
  Bar(0, Cab - 4, 2, Cab, B0); Bar(W - 3, Cab - 4, W - 1, Cab, B0);
End;

Procedure BuildSprites;
Var Sv, K : LongInt;
Begin
  Sv := Seed;
  Seed := 4242;
  NSprBuf := 0;
  For K := 0 To NSpr * 2 - 1 Do
  Begin
    SprW[K] := 0; SprH[K] := 0; SprHit[K] := 0;
  End;
  DrawPine; DrawTree; DrawBush; DrawPost; DrawChevron(SP_CHEVL, -1); DrawChevron(SP_CHEVR, 1);
  DrawLimit; DrawKm; DrawRock; DrawHouse; DrawBill(SP_BILL); DrawBill(SP_BILL2); DrawPole;
  For K := 0 To 3 Do
  Begin
    DrawCar(16 + K * 2, K, 0);
    DrawCar(17 + K * 2, K, 1);
  End;
  { police garee au bord de la route : vue de face }
  SprOfs[SP_POLICE] := SprOfs[17 + CK_POLICE * 2]; SprW[SP_POLICE] := SprW[17 + CK_POLICE * 2];
  SprH[SP_POLICE] := SprH[17 + CK_POLICE * 2]; SprWW[SP_POLICE] := SprWW[17 + CK_POLICE * 2];
  SprWH[SP_POLICE] := SprWH[17 + CK_POLICE * 2]; SprHit[SP_POLICE] := 100;
  Seed := Sv;
End;

{ ==================================================================== }
{ Rendu de la vue : decor de fond, route projetee, lutins               }
{ ==================================================================== }

Var
  VX1, VY1, VX2, VY2, VCtr, VHz, VK, VDD, VBack : LongInt;   { vue en cours (Fb) }
  CamX, CamY, BasePct, BaseSeg : LongInt;
  Remap : Array[0..255] Of Byte;
  CarN, CarF : Array[0..MaxCar - 1] Of LongInt;
  FlashPh : LongInt;

Procedure RowFill(Y, X1, X2, C : LongInt);
Begin
  If X1 < VX1 Then X1 := VX1;
  If X2 > VX2 Then X2 := VX2;
  If X2 >= X1 Then FillChar(Fb[(BH - 1 - Y) * BW + X1], X2 - X1 + 1, C);
End;

{ fond de la vue avant : ciel, nuages, montagnes, collines }
Procedure DrawSky;
Var Y, O1, O2, X, N1, R, C, Q : LongInt;
Begin
  O1 := ((BgAng Div 256) Mod 1024 + 1024) Mod 1024;
  O2 := ((BgAng * 3 Div 512) Mod 1024 + 1024) Mod 1024;
  For Y := VY1 To MinI(HZ + 7, VY2) Do
  Begin
    R := (BH - 1 - Y) * BW;
    N1 := 1024 - O1;
    If N1 >= BW Then Move(Pan1[Y * 1024 + O1], Fb[R], BW)
    Else
    Begin
      Move(Pan1[Y * 1024 + O1], Fb[R], N1);
      Move(Pan1[Y * 1024], Fb[R + N1], BW - N1);
    End;
  End;
  For Y := HZ - 40 To HZ + 7 Do
  Begin
    If (Y < VY1) Or (Y > VY2) Then Continue;
    R := (BH - 1 - Y) * BW;
    Q := (Y - (HZ - 40)) * 1024;
    For X := 0 To BW - 1 Do
    Begin
      C := Pan2[Q + ((O2 + X) And 1023)];
      If C <> 0 Then Fb[R + X] := C;
    End;
  End;
  C := P_FOG + FB_GRASS1 * 8 + 7;
  For Y := HZ + 8 To VY2 Do FillChar(Fb[(BH - 1 - Y) * BW], BW, C);
End;

{ fond du retroviseur : panorama vu vers l'arriere, inverse par le miroir }
Var
  MPx : Array[0..BW - 1] Of LongInt;

Procedure DrawMirrorSky;
Var Y, X, Py, Px, O1, O2, R, C, Cx, Hy : LongInt;
Begin
  O1 := ((BgAng Div 256) Mod 1024 + 1024) Mod 1024;
  O2 := ((BgAng * 3 Div 512) Mod 1024 + 1024) Mod 1024;
  Cx := O1 + 288 + 1257;
  { demande 278 : la colonne du panorama ne depend que de X : calculee
    une fois par colonne au lieu d'une fois par point }
  For X := VX1 To VX2 Do MPx[X] := Cx - (X - VCtr) * FK Div VK;
  For Y := VY1 To VY2 Do
  Begin
    R := (BH - 1 - Y) * BW;
    Py := HZ + (Y - VHz) * FK Div VK;
    If Py < 0 Then Py := 0;
    If Py > HZ + 7 Then
    Begin
      FillChar(Fb[R + VX1], VX2 - VX1 + 1, P_FOG + FB_GRASS1 * 8 + 7);
      Continue;
    End;
    Hy := Py - (HZ - 40);
    For X := VX1 To VX2 Do
    Begin
      Px := MPx[X];
      C := 0;
      If Hy >= 0 Then C := Pan2[Hy * 1024 + ((Px - O1 + O2) And 1023)];
      If C = 0 Then C := Pan1[Py * 1024 + (Px And 1023)];
      Fb[R + X] := C;
    End;
  End;
End;

{ lignes d'un segment de route entre le bord proche (Y1, X1, W1) et le
  bord lointain (Y2, X2, W2), sous la ligne Lim (exclue) }
Procedure DrawSeg(S, N, Y1, X1, W1, Y2, X2, W2, Lim : LongInt);
Var Y, Ya, Yb, T, Xc, W, Rb, Sh, Lw, Fg, CGr, CRu, CRo, CSh, CLn, Dash : LongInt;
Begin
  If Y1 <= Y2 Then Exit;
  Fg := N * 8 Div VDD;
  If Fg > 7 Then Fg := 7;
  If ((S Div 3) And 1) = 0 Then CGr := P_FOG + FB_GRASS1 * 8 + Fg Else CGr := P_FOG + FB_GRASS2 * 8 + Fg;
  If (S And 1) = 0 Then CRu := P_FOG + FB_RUMR * 8 + Fg Else CRu := P_FOG + FB_RUMW * 8 + Fg;
  If ((S Div 2) And 1) = 0 Then CRo := P_FOG + FB_ROAD1 * 8 + Fg Else CRo := P_FOG + FB_ROAD2 * 8 + Fg;
  If ((S Div 3) And 1) = 0 Then CSh := P_FOG + FB_SHL1 * 8 + Fg Else CSh := P_FOG + FB_SHL2 * 8 + Fg;
  CLn := P_FOG + FB_LINE * 8 + Fg;
  Dash := Ord((S Mod 4) < 2);
  Ya := MaxI(Y2, VY1); Yb := MinI(Y1, Lim - 1);
  If Yb > VY2 Then Yb := VY2;
  For Y := Ya To Yb Do
  Begin
    T := (Y - Y2) * 1024 Div (Y1 - Y2);
    Xc := X2 + (X1 - X2) * T Div 1024;
    W := W2 + (W1 - W2) * T Div 1024;
    Rb := W Div 8 + 1; Sh := W Div 4; Lw := W Div 40;
    If W >= 0 Then
    Begin
      { demande 278 : les bandes sont emboitees (herbe, bas-cote, bordure,
        route) : chaque point est ecrit une fois, de gauche a droite, au
        lieu de quatre remplissages superposes ; meme image }
      RowFill(Y, VX1, Xc - W - Rb - Sh - 1, CGr);
      RowFill(Y, Xc - W - Rb - Sh, Xc - W - Rb - 1, CSh);
      RowFill(Y, Xc - W - Rb, Xc - W - 1, CRu);
      RowFill(Y, Xc - W, Xc + W, CRo);
      RowFill(Y, Xc + W + 1, Xc + W + Rb, CRu);
      RowFill(Y, Xc + W + Rb + 1, Xc + W + Rb + Sh, CSh);
      RowFill(Y, Xc + W + Rb + Sh + 1, VX2, CGr);
    End
    Else
    Begin
      RowFill(Y, VX1, VX2, CGr);
      RowFill(Y, Xc - W - Rb - Sh, Xc + W + Rb + Sh, CSh);
      RowFill(Y, Xc - W - Rb, Xc + W + Rb, CRu);
      RowFill(Y, Xc - W, Xc + W, CRo);
    End;
    If W > 6 Then
    Begin
      RowFill(Y, Xc - W + Lw + 1, Xc - W + Lw * 2 + 1, CLn);
      RowFill(Y, Xc + W - Lw * 2 - 1, Xc + W - Lw - 1, CLn);
    End;
    If Dash <> 0 Then RowFill(Y, Xc - Lw Div 2, Xc + Lw Div 2, CLn);
  End;
End;

{ lutin K, centre en bas a (Sx, Sy), profondeur Dz, cache sous la ligne
  Lim ; Remap donne les couleurs }
Procedure DrawSpr(K, Sx, Sy, Dz, Lim : LongInt);
Var W, H, X1, Y1, X, Y, Xa, Xb, Ya, Yb, Step, Sx0, Fx, Src, Dst, C, Sr, Ofs, SW_ : LongInt;
Begin
  If (Dz < 60) Or (SprW[K] = 0) Then Exit;
  W := SprWW[K] * VK Div Dz; H := SprWH[K] * VK Div Dz;
  If (W < 1) Or (H < 1) Or (H > 900) Or (W > 900) Then Exit;
  X1 := Sx - W Div 2; Y1 := Sy - H;
  Xa := MaxI(X1, VX1); Xb := MinI(X1 + W - 1, VX2);
  Ya := MaxI(Y1, VY1); Yb := MinI(Sy - 1, MinI(Lim - 1, VY2));
  If (Xa > Xb) Or (Ya > Yb) Then Exit;
  SW_ := SprW[K];
  Step := SW_ * 65536 Div W;
  Sx0 := (Xa - X1) * Step;
  Ofs := SprOfs[K];
  For Y := Ya To Yb Do
  Begin
    Sr := (Y - Y1) * SprH[K] Div H;
    If Sr >= SprH[K] Then Sr := SprH[K] - 1;
    Src := Ofs + (SprH[K] - 1 - Sr) * SW_;
    Dst := (BH - 1 - Y) * BW;
    Fx := Sx0;
    For X := Xa To Xb Do
    Begin
      C := SprBuf[Src + (Fx Shr 16)];
      If C <> 0 Then Fb[Dst + X] := Remap[C];
      Fx := Fx + Step;
    End;
  End;
End;

Procedure CarRemap(I : LongInt; On : Boolean);
Var K : LongInt;
Begin
  If On Then
  Begin
    For K := 0 To 2 Do Remap[P_BODY + K] := P_BODY + CarCol[I] * 3 + K;
    If CarK[I] = CK_POLICE Then
    Begin
      If (PolChase <> 0) And (FlashPh <> 0) Then
      Begin
        Remap[C_POLB] := C_POLB; Remap[C_POLR] := C_DRED;
      End
      Else If PolChase <> 0 Then
      Begin
        Remap[C_POLB] := C_BLUE; Remap[C_POLR] := C_POLR;
      End
      Else
      Begin
        Remap[C_POLB] := C_BLUE; Remap[C_POLR] := C_DRED;
      End;
    End;
  End
  Else
  Begin
    For K := 0 To 2 Do Remap[P_BODY + K] := P_BODY + K;
    Remap[C_POLB] := C_POLB; Remap[C_POLR] := C_POLR;
  End;
End;

{ voiture I dans le segment projete N : Back <> 0 si on la voit de dos }
Procedure DrawCarAt(I, N, Dz, Back : LongInt);
Var F, Xw, Yw, Sx, Sy, K : LongInt;
Begin
  F := CarF[I];
  Xw := RsX1[N] + RsDX[N] * F Div SEGL + CarX[I];
  Yw := RsY1[N] + (RsY2[N] - RsY1[N]) * F Div SEGL;
  If Dz < 60 Then Exit;
  Sx := VCtr + (Xw - CamX) * VK Div Dz;
  Sy := VHz - Yw * VK Div Dz;
  If Back <> 0 Then K := 16 + CarK[I] * 2 Else K := 17 + CarK[I] * 2;
  CarRemap(I, True);
  DrawSpr(K, Sx, Sy, Dz, RsClip[N]);
  CarRemap(I, False);
End;

Procedure DrawProps(N : LongInt);
Var Slot, K, S, Sx, Sy, Dz : LongInt;
Begin
  S := RsSeg[N];
  Dz := RsZ1[N];
  If Dz < 100 Then Exit;
  For Slot := 3 DownTo 0 Do
  Begin
    K := SegSp[S * 4 + Slot];
    If K = 0 Then Continue;
    Sx := VCtr + (RsX1[N] + SegOf[S * 4 + Slot] - CamX) * VK Div Dz;
    Sy := VHz - RsY1[N] * VK Div Dz;
    If K = SP_POLICE Then
    Begin
      If (PoliceOn = 0) Or (PolDone And (1 Shl PoliceIx(S)) <> 0) Then Continue;
      Remap[C_POLB] := C_BLUE; Remap[C_POLR] := C_DRED;
      DrawSpr(K, Sx, Sy, Dz, RsClip[N]);
      Remap[C_POLB] := C_POLB; Remap[C_POLR] := C_POLR;
    End
    Else DrawSpr(K, Sx, Sy, Dz, RsClip[N]);
  End;
End;

{ vue avant : segments du plus proche au plus lointain (une colline cache
  ce qui est derriere elle), puis lutins du plus lointain au plus proche }
Procedure RenderFront;
Var N, S, X, Dx, Z1, Z2, Z1c, MaxY, Sx1, Sy1, Sw1, Sx2, Sy2, Sw2, I, D, Back : LongInt;
Begin
  VX1 := 0; VY1 := 0; VX2 := BW - 1; VY2 := SB; VCtr := VCX; VHz := HZ; VK := FK; VDD := DD; VBack := 0;
  DrawSky;
  BaseSeg := SegOfZ(PZ); BasePct := PZ Mod SEGL;
  CamY := RoadY(PZ) + CAMH + Bump; CamX := PX;
  X := 0; Dx := -(SegCurve[BaseSeg] * BasePct Div SEGL);
  MaxY := VY2 + 1;
  For N := 0 To DD - 1 Do
  Begin
    S := (BaseSeg + N) Mod NSeg;
    Z1 := N * SEGL - BasePct; Z2 := Z1 + SEGL;
    RsSeg[N] := S; RsX1[N] := X; RsDX[N] := Dx; RsZ1[N] := Z1;
    RsY1[N] := SegY[S] - CamY; RsY2[N] := SegY[S + 1] - CamY;
    RsClip[N] := MaxY;
    X := X + Dx; Dx := Dx + SegCurve[S];
    Z1c := MaxI(Z1, 30);
    Sx1 := VCtr + (RsX1[N] - CamX) * VK Div Z1c; Sy1 := VHz - RsY1[N] * VK Div Z1c; Sw1 := RW * VK Div Z1c;
    Sx2 := VCtr + (RsX1[N] + RsDX[N] - CamX) * VK Div Z2; Sy2 := VHz - RsY2[N] * VK Div Z2; Sw2 := RW * VK Div Z2;
    If Sy1 > 4000 Then Sy1 := 4000;
    If (Sy2 < MaxY) Then
    Begin
      DrawSeg(S, N, Sy1, Sx1, Sw1, Sy2, Sx2, Sw2, MaxY);
      MaxY := Sy2;
    End;
  End;
  { voitures : segment et fraction }
  For I := 0 To MaxCar - 1 Do
  Begin
    CarN[I] := -1;
    If CarOn[I] = 0 Then Continue;
    D := DZ(CarZ[I], PZ) + BasePct;
    If (D < SEGL) Or (D >= DD * SEGL) Then Continue;
    CarN[I] := D Div SEGL; CarF[I] := D Mod SEGL;
  End;
  For N := DD - 1 DownTo 1 Do
  Begin
    DrawProps(N);
    For I := 0 To MaxCar - 1 Do
      If CarN[I] = N Then
      Begin
        If CarV[I] >= 0 Then Back := 1 Else Back := 0;
        DrawCarAt(I, N, RsZ1[N] + CarF[I], Back);
      End;
  End;
End;

{ retroviseur : la route derriere, rendue vers l'arriere ; l'image d'un
  miroir garde a droite ce qui est a droite derriere la voiture }
Procedure RenderMirror;
Var N, S, X, Dx, Z1, Z2, Z1c, MaxY, Sx1, Sy1, Sw1, Sx2, Sy2, Sw2, I, D, Back, Y1w, Y2w : LongInt;
Begin
  VX1 := MX1; VY1 := MY1; VX2 := MX2; VY2 := MY2; VCtr := MCX; VHz := MHZ; VK := MK; VDD := DDM; VBack := 1;
  DrawMirrorSky;
  BaseSeg := SegOfZ(PZ); BasePct := PZ Mod SEGL;
  CamY := RoadY(PZ) + CAMH + Bump; CamX := PX;
  X := 0; Dx := 0;
  MaxY := VY2 + 1;
  For N := 0 To DDM - 1 Do
  Begin
    S := (BaseSeg - N + NSeg) Mod NSeg;
    If N = 0 Then
    Begin
      Z1 := 0; Z2 := BasePct; Y1w := RoadY(PZ); Y2w := SegY[S];
    End
    Else
    Begin
      Z1 := BasePct + (N - 1) * SEGL; Z2 := Z1 + SEGL; Y1w := SegY[S + 1]; Y2w := SegY[S];
    End;
    RsSeg[N] := S; RsX1[N] := X; RsDX[N] := Dx; RsZ1[N] := Z1;
    RsY1[N] := Y1w - CamY; RsY2[N] := Y2w - CamY;
    RsClip[N] := MaxY;
    X := X + Dx; Dx := Dx + SegCurve[S];
    If Z2 < 40 Then Continue;
    Z1c := MaxI(Z1, 30);
    Sx1 := VCtr + (RsX1[N] - CamX) * VK Div Z1c; Sy1 := VHz - RsY1[N] * VK Div Z1c; Sw1 := RW * VK Div Z1c;
    Sx2 := VCtr + (RsX1[N] + RsDX[N] - CamX) * VK Div Z2; Sy2 := VHz - RsY2[N] * VK Div Z2; Sw2 := RW * VK Div Z2;
    If Sy1 > 4000 Then Sy1 := 4000;
    If Sy2 < MaxY Then
    Begin
      DrawSeg(S, N, Sy1, Sx1, Sw1, Sy2, Sx2, Sw2, MaxY);
      MaxY := Sy2;
    End;
  End;
  { voitures derriere : celles qui suivent sont vues de face, celles qu'on
    a croisees de dos }
  For I := 0 To MaxCar - 1 Do
  Begin
    CarN[I] := -1;
    If CarOn[I] = 0 Then Continue;
    D := -DZ(CarZ[I], PZ);
    If (D < 300) Or (D >= (DDM - 1) * SEGL) Then Continue;
    If D < BasePct Then Continue;
    CarN[I] := (D - BasePct) Div SEGL + 1;
    CarF[I] := (D - BasePct) Mod SEGL;
  End;
  For N := DDM - 1 DownTo 1 Do
  Begin
    S := RsSeg[N];
    For I := 0 To 3 Do
    Begin
      D := SegSp[S * 4 + I];
      If (D = SP_POST) Or (D = SP_PINE) Or (D = SP_TREE) Or (D = SP_POLE) Or (D = SP_HOUSE) Then
      Begin
        If RsZ1[N] + SEGL > 100 Then
          DrawSpr(D, VCtr + (RsX1[N] + RsDX[N] + SegOf[S * 4 + I] - CamX) * VK Div (RsZ1[N] + SEGL),
                  VHz - RsY2[N] * VK Div (RsZ1[N] + SEGL), RsZ1[N] + SEGL, RsClip[N]);
      End;
    End;
    For I := 0 To MaxCar - 1 Do
      If CarN[I] = N Then
      Begin
        If CarV[I] >= 0 Then Back := 0 Else Back := 1;
        DrawCarAt(I, N, RsZ1[N] + CarF[I], Back);
      End;
  End;
End;

{ ==================================================================== }
{ Habitacle : toit, montants, retroviseur, planche de bord, cadrans    }
{ ==================================================================== }

Const
  TrimStyle : Array[0..NModel - 1] Of LongInt = (0, 1, 2, 3, 4, 3);
  WRWd = WR1 * 2 + 3;                 { image de la jante du volant }
  WRH = BH - (WCY - WR1 - 1);

Var
  WheelRim : Array[0..WRWd * WRH - 1] Of Byte;
  TachMax, SpdMax : LongInt;

Function DashTop(X : LongInt) : LongInt; Register;
Begin
  DashTop := 200 + (X - 288) * (X - 288) * 22 Div 82944;
End;

{ angle d'une aiguille : -120 a +120 degres (1024 pas par tour) }
Function GAng(V, Mx : LongInt) : LongInt; Register;
Begin
  V := Clamp(V, 0, Mx);
  GAng := -341 + V * 682 Div Mx;
End;

Function GX(Cx, A, R : LongInt) : LongInt; Register;
Begin
  GX := Cx + ISin(A) * R Div 16384;
End;

Function GY(Cy, A, R : LongInt) : LongInt; Register;
Begin
  GY := Cy - ICos(A) * R Div 16384;
End;

Procedure RingG(Cx, Cy, R1, R2 : LongInt; Lt : Boolean);
Var X, Y, D, C, Q1, Q2, Dv : LongInt;
Begin
  Q1 := R1 * R1; Q2 := R2 * R2; Dv := R2 * 2;       { hors des boucles (demande 278) }
  For Y := -R2 To R2 Do
    For X := -R2 To R2 Do
    Begin
      D := X * X + Y * Y;
      If (D <= Q2) And (D >= Q1) Then
      Begin
        { chrome : clair en haut a gauche, sombre en bas a droite }
        C := (Y + X Div 2) * 4 Div Dv;
        If Lt Then C := P_BEZ + Clamp(2 - C, 0, 3) Else C := P_DASH + Clamp(1 - C, 0, 3);
        Pix(Cx + X, Cy + Y, C);
      End;
    End;
End;

{ cadran : Mx = fin de l'echelle, Step = graduation, Lbl = chiffres tous
  les Lbl, Div_ = diviseur des chiffres, Red = debut de la zone rouge }
Procedure Dial(Cx, Cy, Mx, Step, Lbl, Div_, Red : LongInt);
Var V, A, K : LongInt;
Begin
  Disc(Cx, Cy, GR + 11, P_INT);
  RingG(Cx, Cy, GR + 1, GR + 6, True);
  Disc(Cx, Cy, GR, C_FACED);
  Disc(Cx, Cy, GR - 3, C_FACE);
  { zone rouge }
  If Red > 0 Then
  Begin
    A := GAng(Red, Mx);
    While A <= 341 Do
    Begin
      RotQuad(Cx, Cy, A, GR - 8, GR - 3, 2, 3, C_REDL);
      A := A + 3;
    End;
  End;
  { graduations }
  V := 0;
  While V <= Mx Do
  Begin
    A := GAng(V, Mx);
    If V Mod Lbl = 0 Then
    Begin
      If (Red > 0) And (V >= Red) Then K := C_PWHITE Else K := C_NUM;
      RotQuad(Cx, Cy, A, GR - 13, GR - 3, 1, 1, K);
      MiniC(GX(Cx, A, GR - 22), GY(Cy, A, GR - 22) - 3, IStr(V Div Div_), C_NUM);
    End
    Else If V Mod (Step * 2) = 0 Then RotQuad(Cx, Cy, A, GR - 9, GR - 3, 1, 1, C_NUM)
    Else Line(GX(Cx, A, GR - 7), GY(Cy, A, GR - 7), GX(Cx, A, GR - 3), GY(Cy, A, GR - 3), C_NUM);
    V := V + Step;
  End;
End;

Procedure Trim(Y1, Y2 : LongInt);
Var X, Y, C, St, K_ : LongInt;
Begin
  St := TrimStyle[Model];
  For Y := Y1 To Y2 Do
    For X := 0 To BW - 1 Do
    Begin
      C := P_TRIM + 1;
      Case St Of
        1 : If ((X * 7 + Y * 131 + (X Div 37) * 5) Mod 13) < 3 Then C := P_TRIM + 2
            Else If ((X * 3 + Y * 17) Mod 29) = 0 Then C := P_TRIM;
        2 : If ((X + Y * 3) Mod 5) = 0 Then C := P_TRIM;
        3 : Begin
              K_ := (Y * 8 + ISin(X * 9) * 3 Div 16384 + ISin(X * 2 + Y * 40) * 2 Div 16384) Mod 6;
              If K_ < 0 Then K_ := K_ + 6;
              If K_ = 0 Then C := P_TRIM Else If K_ = 3 Then C := P_TRIM + 2;
            End;
        4 : If (((X Div 2) + (Y Div 2)) And 1) = 0 Then C := P_TRIM Else C := P_TRIM + 1;
      End;
      If Y = Y1 Then C := P_TRIM + 3;
      If Y = Y2 Then C := P_TRIM;
      If (St = 2) And ((Y = Y1 + 2) Or (Y = Y2 - 2)) And ((X Mod 4) < 2) Then C := P_TRIM + 3;
      Pix(X, Y, C);
    End;
End;

Procedure Lamp(X1, Y1, X2, Y2, C : LongInt; S : String);
Begin
  Bar(X1 - 1, Y1 - 1, X2 + 1, Y2 + 1, P_INT);
  Bar(X1, Y1, X2, Y2, C);
  MiniC((X1 + X2) Div 2, (Y1 + Y2) Div 2 - 3, S, P_INT + 1);
End;

Procedure BuildCockpit;
Var X, Y, T, C, K, N, Inside, A : LongInt;
Begin
  ModelPal;
  FillChar(Cock, SizeOf(Cock), 0);
  Target(LongInt(@Cock), BW, BH);
  { planche de bord }
  For X := 0 To BW - 1 Do
  Begin
    T := DashTop(X);
    For Y := T To BH - 1 Do
    Begin
      If Y - T < 2 Then C := P_DASH + 3
      Else If Y - T < 6 Then C := P_DASH + 2
      Else If Y < 320 Then C := P_DASH + 1
      Else C := P_DASH;
      If ((X * 13 + Y * 7) Mod 17 = 0) And (Y - T > 6) Then C := P_DASH;
      Pix(X, Y, C);
    End;
  End;
  Trim(262, 274);
  { cadrans }
  TachMax := (ModMaxRpm[Model] Div 1000 + 1) * 1000;
  SpdMax := ((ModTop[Model] + 30) Div 20 + 1) * 20;
  Dial(TCX, TCY, TachMax, 250, 1000, 1000, ModMaxRpm[Model] - 400);
  If SpdMax <= 260 Then K := 20
  Else If SpdMax <= 300 Then K := 40
  Else
  Begin
    { au-dela de 300 km/h : une valeur tous les 60 km/h (sinon les nombres se touchent) }
    K := 60; SpdMax := (SpdMax + 59) Div 60 * 60;
  End;
  Dial(SCX, SCY, SpdMax, 5, K, 1, 0);
  MiniC(TCX, TCY + 12, 'x1000', C_NUM); MiniC(TCX, TCY + 20, 'tr/min', C_NUM);
  MiniC(SCX, SCY + 14, 'km/h', C_NUM);
  { jauge d'essence (dans le bas du compte-tours) }
  MiniT(TCX - 30, TCY + 35, 'E', C_NUM); MiniT(TCX + 26, TCY + 35, 'F', C_NUM);
  Bar(TCX - 22, TCY + 35, TCX + 22, TCY + 41, C_FACED);
  Bevel(TCX - 22, TCY + 35, TCX + 22, TCY + 41, P_BLACK, P_BEZ + 1);
  { compteur kilometrique (dans le bas de l'indicateur de vitesse) }
  Bar(SCX - 22, SCY + 32, SCX + 22, SCY + 43, P_BLACK);
  Bevel(SCX - 23, SCY + 31, SCX + 23, SCY + 44, P_BEZ, P_BEZ + 2);
  { afficheur central, rapport, voyants }
  Bar(LX1 - 3, LY1 - 3, LX2 + 3, LY2 + 3, P_INT);
  Bevel(LX1 - 3, LY1 - 3, LX2 + 3, LY2 + 3, P_DASH, P_DASH + 3);
  Bar(LX1, LY1, LX2, LY2, C_LCDBG);
  Text(LX1 + 3, LY1 + 5, '888888888888888', C_LCDDIM, 1);
  Bar(GX1 - 3, GY1 - 3, GX2 + 3, GY2 + 3, P_INT);
  Bevel(GX1 - 3, GY1 - 3, GX2 + 3, GY2 + 3, P_DASH, P_DASH + 3);
  Bar(GX1, GY1, GX2, GY2, C_LCDBG);
  Bar(KX1 - 3, KY1 - 3, KX2 + 3, KY2 + 3, P_INT);
  Bevel(KX1 - 3, KY1 - 3, KX2 + 3, KY2 + 3, P_DASH, P_DASH + 3);
  Lamp(KX1 + 1, KY1 + 1, KX2 - 1, KY1 + 14, C_LAMPOFF, 'RADAR');
  Lamp(KX1 + 1, KY1 + 19, KX2 - 1, KY2 - 1, C_LAMPOFF, 'E');
  { colonne de direction et console du levier }
  PBegin; PAdd(262, BH - 1); PAdd(270, 318); PAdd(306, 318); PAdd(314, BH - 1); PFill(P_INT + 1);
  Line(270, 318, 306, 318, P_INT + 3);
  Ellipse(LVX, LVY + 24, 20, 9, P_TRIM + 1);
  Ellipse(LVX, LVY + 24, 16, 7, P_INT);
  Ellipse(LVX, LVY + 23, 10, 4, P_INT + 1);
  { montants du pare-brise }
  For K := 0 To 1 Do
  Begin
    PBegin;
    If K = 0 Then
    Begin
      PAdd(0, 0); PAdd(84, 0); PAdd(30, SB + 8); PAdd(0, SB + 8);
    End
    Else
    Begin
      PAdd(BW, 0); PAdd(BW - 84, 0); PAdd(BW - 30, SB + 8); PAdd(BW, SB + 8);
    End;
    PFill(P_INT + 1);
    PBegin;
    If K = 0 Then
    Begin
      PAdd(30, 0); PAdd(70, 0); PAdd(22, SB + 8); PAdd(8, SB + 8);
    End
    Else
    Begin
      PAdd(BW - 30, 0); PAdd(BW - 70, 0); PAdd(BW - 22, SB + 8); PAdd(BW - 8, SB + 8);
    End;
    PFill(P_INT + 2);
    If K = 0 Then
    Begin
      Line(84, 0, 30, SB + 8, P_INT + 4); Line(85, 0, 31, SB + 8, P_BLACK); Line(86, 0, 32, SB + 8, P_BLACK);
    End
    Else
    Begin
      Line(BW - 85, 0, BW - 31, SB + 8, P_INT + 4); Line(BW - 86, 0, BW - 32, SB + 8, P_BLACK);
      Line(BW - 87, 0, BW - 33, SB + 8, P_BLACK);
    End;
  End;
  { toit et pare-soleil }
  For Y := 0 To 8 Do HLine(0, BW - 1, Y, P_INT + 5 - Y Div 3);
  HLine(0, BW - 1, 9, P_INT + 1);
  For K := 0 To 1 Do
  Begin
    If K = 0 Then X := 92 Else X := BW - 92 - 138;
    PBegin; PAdd(X, 0); PAdd(X + 138, 0); PAdd(X + 132, 16); PAdd(X + 6, 16); PFill(P_INT + 4);
    HLine(X + 6, X + 132, 16, P_INT + 2); HLine(X + 7, X + 131, 17, P_INT + 1);
    For N := 0 To 20 Do Pix(X + 10 + N * 6, 13, P_INT + 6);
  End;
  { retroviseur : tige et cadre }
  Bar(284, 0, 292, MFY1, P_INT + 1); Bar(285, 0, 286, MFY1, P_INT + 3);
  Bar(MFX1 + 3, MFY1, MFX2 - 3, MFY2, C_MIRD); Bar(MFX1, MFY1 + 3, MFX2, MFY2 - 3, C_MIRD);
  Bar(MFX1 + 1, MFY1 + 1, MFX2 - 1, MFY2 - 1, C_MIRD);
  HLine(MFX1 + 3, MFX2 - 3, MFY1, C_MIRL); HLine(MFX1 + 4, MFX2 - 4, MFY2, P_BLACK);
  Bar(MX1, MY1, MX2, MY2, P_BLACK);
  { jante du volant (ne change pas en tournant : seuls les rayons, le
    moyeu et les reperes tournent) }
  FillChar(WheelRim, SizeOf(WheelRim), 0);
  For Y := 0 To WRH - 1 Do
    For X := 0 To WRWd - 1 Do
    Begin
      A := (X - WR1 - 1) * (X - WR1 - 1) + (Y - WR1 - 1) * (Y - WR1 - 1);
      If (A <= WR1 * WR1) And (A >= WR2 * WR2) Then
      Begin
        T := (ISqrt(A) - WR2) * 16 Div (WR1 - WR2);
        If (T < 2) Or (T > 13) Then C := P_RIM
        Else If (T >= 4) And (T <= 8) And (Y < WR1 - 30) Then C := P_RIM + 3
        Else If (T >= 3) And (T <= 10) Then C := P_RIM + 2
        Else C := P_RIM + 1;
        If (Y > WR1 + 10) And (C = P_RIM + 2) Then C := P_RIM + 1;
        WheelRim[Y * WRWd + X] := C;
      End;
    End;
  { parties opaques de la vue (rangees de l'habitacle) }
  For Y := 0 To SB Do
  Begin
    N := 0; Inside := 0;
    For X := 0 To BW - 1 Do
    Begin
      C := Cock[(BH - 1 - Y) * BW + X];
      If (C <> 0) And (Inside = 0) Then
      Begin
        If N < 12 Then SpS[Y * 12 + N] := X;
        Inside := 1;
      End
      Else If (C = 0) And (Inside <> 0) Then
      Begin
        If N < 12 Then
        Begin
          SpE[Y * 12 + N] := X - 1;
          Inc(N);
        End;
        Inside := 0;
      End;
    End;
    If (Inside <> 0) And (N < 12) Then
    Begin
      SpE[Y * 12 + N] := BW - 1;
      Inc(N);
    End;
    SpN[Y] := N;
  End;
  ForceAll := 1;
End;

{ l'habitacle par-dessus la vue }
Procedure Overlay;
Var Y, K, R : LongInt;
Begin
  For Y := 0 To SB Do
  Begin
    R := (BH - 1 - Y) * BW;
    For K := 0 To SpN[Y] - 1 Do Move(Cock[R + SpS[Y * 12 + K]], Fb[R + SpS[Y * 12 + K]], SpE[Y * 12 + K] - SpS[Y * 12 + K] + 1);
  End;
End;

{ remet le fond de l'habitacle dans un rectangle }
Procedure Restore(X1, Y1, X2, Y2 : LongInt);
Var Y, R : LongInt;
Begin
  X1 := MaxI(0, X1); X2 := MinI(BW - 1, X2); Y1 := MaxI(0, Y1); Y2 := MinI(BH - 1, Y2);
  For Y := Y1 To Y2 Do
  Begin
    R := (BH - 1 - Y) * BW;
    Move(Cock[R + X1], Fb[R + X1], X2 - X1 + 1);
  End;
End;

Procedure Needle(Cx, Cy, A : LongInt);
Begin
  RotQuad(Cx + 1, Cy + 2, A, -12, GR - 9, 3, 1, C_FACED);
  RotQuad(Cx, Cy, A, -12, GR - 9, 3, 1, C_NEEDLE);
  RotQuad(Cx, Cy, A, -12, GR - 12, 1, 0, C_NEEDLED);
  Disc(Cx, Cy, 6, C_HUB);
  Disc(Cx - 1, Cy - 1, 2, P_BEZ + 1);
End;

{ volant tourne de A (1024 pas par tour) }
Procedure DrawWheel(A : LongInt);
Var X, Y, K, X0, Y0, C, B, Ri, Ag : LongInt;
Begin
  Restore(WCX - WR1 - 1, WCY - WR1 - 1, WCX + WR1 + 1, BH - 1);
  Target(LongInt(@Fb), BW, BH);
  { rayons (3 et 9 heures, 6 heures) }
  For K := 0 To 2 Do
  Begin
    Case K Of
      0 : Ag := A + 256;
      1 : Ag := A + 768;
    Else
      Ag := A + 512;
    End;
    RotQuad(WCX, WCY, Ag, 20, WR2 + 6, 11, 7, P_SPOKE);
    RotQuad(WCX, WCY, Ag, 20, WR2 + 4, 9, 5, P_SPOKE + 1);
    RotQuad(WCX, WCY - 1, Ag, 24, WR2 + 2, 2, 1, P_SPOKE + 2);
  End;
  { moyeu et embleme }
  Disc(WCX, WCY, 33, P_SPOKE);
  Disc(WCX, WCY, 30, C_HUB);
  Disc(WCX - 5, WCY - 9, 10, P_SPOKE);
  Disc(WCX, WCY, 30, C_HUB);
  RingG(WCX, WCY, 28, 30, False);
  Disc(WCX, WCY, 10, C_EMBLEM);
  RotQuad(WCX, WCY, A, -6, 8, 5, 0, C_HUB);
  { jante }
  X0 := WCX - WR1 - 1; Y0 := WCY - WR1 - 1;
  For Y := 0 To WRH - 1 Do
  Begin
    If Y0 + Y > BH - 1 Then Break;
    B := (BH - 1 - (Y0 + Y)) * BW + X0;
    For X := 0 To WRWd - 1 Do
    Begin
      C := WheelRim[Y * WRWd + X];
      If C <> 0 Then Fb[B + X] := C;
    End;
  End;
  { coutures (tournent avec le volant) et repere du haut }
  Ri := (WR1 + WR2) Div 2;
  For K := 0 To 23 Do
  Begin
    Ag := A + K * 1024 Div 24;
    If (K Mod 6) <> 0 Then
    Begin
      X := GX(WCX, Ag, Ri); Y := GY(WCY, Ag, Ri);
      Pix(X, Y, P_RIM); Pix(X + 1, Y, P_RIM);
    End;
  End;
  RotQuad(WCX, WCY, A, WR2, WR1 + 1, 5, 6, C_MARK);
End;

Function GearChar : String;
Begin
  If Gear <= 0 Then GearChar := 'N' Else GearChar := IStr(Gear);
End;

Procedure DrawLever;
Var Gx_, Gy_, Col, Rw_, K : LongInt;
Begin
  Restore(LVX - 22, LVY - 22, LVX + 22, LVY + 34);
  Target(LongInt(@Fb), BW, BH);
  If GearBox = BX_AUTO Then
  Begin
    Gx_ := LVX; Gy_ := LVY - 4;
  End
  Else
  Begin
    K := MaxI(1, Gear) - 1;
    Col := K Div 2; Rw_ := K Mod 2;
    Gx_ := LVX - 9 + Col * 9; Gy_ := LVY - 8 + Rw_ * 14;
  End;
  { soufflet, tige, pommeau }
  RotQuad(LVX, LVY + 23, 0, 0, 1, 6, 6, P_INT);
  PBegin; PAdd(LVX - 2, LVY + 23); PAdd(LVX + 2, LVY + 23); PAdd(Gx_ + 2, Gy_); PAdd(Gx_ - 2, Gy_); PFill(P_BEZ);
  Line(LVX - 1, LVY + 22, Gx_ - 1, Gy_, P_BEZ + 2);
  Disc(Gx_, Gy_, 8, P_INT);
  Disc(Gx_, Gy_, 7, P_TRIM + 1);
  Disc(Gx_ - 2, Gy_ - 3, 3, P_TRIM + 3);
  Pix(Gx_ - 3, Gy_ - 4, C_PWHITE);
End;

{ partie mobile du tableau de bord ; met les indicateurs Dirty* }
Procedure DrawDash;
Var A, B, F, W, S : LongInt; L : String;
Begin
  Target(LongInt(@Fb), BW, BH);
  { compte-tours et jauge }
  A := GAng(RpmDisp, TachMax);
  F := FuelUl Div 1000;
  If (A <> LastTachA) Or (F <> LastFuel) Or (ForceAll <> 0) Then
  Begin
    Restore(TCX - GR - 7, TCY - GR - 7, TCX + GR + 7, TCY + GR + 7);
    W := 0;
    If FuelMax > 0 Then W := Clamp(FuelUl Div 1000 * 42 Div (FuelMax Div 1000), 0, 42);
    If W > 0 Then
    Begin
      If FuelUl < 3000000 Then B := C_REDL Else B := C_NUM;
      Bar(TCX - 21, TCY + 36, TCX - 21 + W, TCY + 40, B);
    End;
    Needle(TCX, TCY, A);
    LastTachA := A; LastFuel := F;
    DirtyGauges := DirtyGauges Or 1;
  End;
  { vitesse et compteur }
  S := Vmm * 36 Div 10000;
  A := GAng(SpdDisp, SpdMax);
  If (A <> LastSpdA) Or (ForceAll <> 0) Or ((Tick And 7) = 0) Then
  Begin
    Restore(SCX - GR - 7, SCY - GR - 7, SCX + GR + 7, SCY + GR + 7);
    L := IStr((DistCm Div 10000) Mod 10000);
    While Length(L) < 5 Do L := '0' + L;
    L := Copy(L, 1, 4) + ',' + Copy(L, 5, 1);
    MiniT(SCX - 17, SCY + 34, L, C_PWHITE);
    Needle(SCX, SCY, A);
    LastSpdA := A;
    DirtyGauges := DirtyGauges Or 2;
  End;
  { afficheur : credit d'essai ; rapport ; voyants }
  If State = S_OVER Then L := 'ESSAI TERMIN'#144
  Else If State = S_CAUGHT Then L := 'CONTRAVENTION'
  Else L := 'ESSAI : ' + DStr((CreditCm - DistCm + 9999) Div 10000) + ' km';
  L := L + IStr(GearBox) + GearChar + IStr(RadarOn) + IStr(Ord(FuelUl < 3000000)) + IStr(Ord(ShiftT > 0));
  { le haut des afficheurs est dans la vue (redessinee a chaque image) :
    on les redessine toujours, mais on ne recopie le bas que s'il change }
  Begin
    If (L <> LastLcd) Or (ForceAll <> 0) Then DirtyLcd := 1;
    LastLcd := L;
    Restore(LX1, LY1, LX2, LY2);
    L := Copy(L, 1, Length(L) - 5);
    Text((LX1 + LX2) Div 2 - Length(L) * 4 + 1, LY1 + 5, L, C_LCD, 1);
    Restore(GX1, GY1, GX2, GY2);
    If ShiftT > 0 Then Text(GX1 + 7, GY1 + 1, '-', C_LCD, 2)
    Else Text(GX1 + 7, GY1 + 1, GearChar, C_LCD, 2);
    If GearBox = BX_AUTO Then MiniT(GX2 - 5, GY1 + 1, 'A', C_LCDDIM) Else MiniT(GX2 - 5, GY1 + 1, 'M', C_LCDDIM);
    If RadarOn <> 0 Then Lamp(KX1 + 1, KY1 + 1, KX2 - 1, KY1 + 14, C_LAMPA, 'RADAR')
    Else Lamp(KX1 + 1, KY1 + 1, KX2 - 1, KY1 + 14, C_LAMPOFF, 'RADAR');
    If FuelUl < 3000000 Then Lamp(KX1 + 1, KY1 + 19, KX2 - 1, KY2 - 1, C_LAMPR, 'E')
    Else Lamp(KX1 + 1, KY1 + 19, KX2 - 1, KY2 - 1, C_LAMPOFF, 'E');
  End;
  If (Gear <> LastGear) Or (ForceAll <> 0) Then
  Begin
    DrawLever;
    LastGear := Gear;
    DirtyLever := 1;
  End;
  A := SteerDisp * 300 Div 1024;
  If (A <> LastWheelA) Or (ForceAll <> 0) Then
  Begin
    DrawWheel(A);
    LastWheelA := A;
    DirtyWheel := 1;
  End;
End;

{ ==================================================================== }
{ Pare-brise fele, bandeaux, bilan                                      }
{ ==================================================================== }

Procedure DrawCrack;
Var K, A, R, X, Y, X2, Y2, J : LongInt;
Begin
  Target(LongInt(@Fb), BW, BH);
  SetClip(30, 12, BW - 31, SB);
  For K := 0 To 11 Do
  Begin
    A := K * 1024 Div 12 + (K * 37) Mod 40;
    X := CrackX; Y := CrackY;
    For J := 1 To 5 Do
    Begin
      R := 14 + J * 13 + (K * J * 7) Mod 11;
      X2 := GX(CrackX, A + (J * K * 13) Mod 30 - 15, R); Y2 := GY(CrackY, A + (J * K * 13) Mod 30 - 15, R);
      Line(X, Y, X2, Y2, C_CRACK);
      X := X2; Y := Y2;
    End;
  End;
  For K := 1 To 3 Do
    For A := 0 To 63 Do
      Pix(GX(CrackX, A * 16, K * 9 + 4), GY(CrackY, A * 16, K * 9 + 4), C_CRACK);
  Target(LongInt(@Fb), BW, BH);
End;

Procedure Panel(X1, Y1, X2, Y2 : LongInt; Title : String);
Begin
  Bar(X1 + 4, Y1 + 4, X2 + 4, Y2 + 4, C_SHADOW);
  Bar(X1, Y1, X2, Y2, C_LGRAY);
  Bevel(X1, Y1, X2, Y2, C_WHITE, C_DGRAY);
  Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_WHITE, C_GRAY);
  Bar(X1 + 3, Y1 + 3, X2 - 3, Y1 + 20, P_BODY + 3 * 3);
  Text((X1 + X2) Div 2 - Length(Title) * 4, Y1 + 4, Title, C_PWHITE, 1);
End;

Procedure PLine(X, Y : LongInt; A, B : String);
Begin
  Text(X, Y, A, C_NBLACK, 1);
  Text(X + 200, Y, B, C_NBLACK, 1);
End;

Procedure DrawBilan;
Var T, Av, Y : LongInt;
Begin
  Target(LongInt(@Fb), BW, BH);
  T := TimeMs Div 1000;
  If T > 0 Then Av := DistCm Div 100 * 36 Div 10 Div T Else Av := 0;
  Panel(118, 34, 458, 194, 'Bilan de l''essai');
  Y := 61;
  PLine(132, Y, 'Voiture', ModName[Model]);
  PLine(132, Y + 16, 'Distance', DStr(DistCm Div 10000) + ' km');
  PLine(132, Y + 32, 'Temps', TStr(T));
  PLine(132, Y + 48, 'Vitesse moyenne', IStr(Av) + ' km/h');
  PLine(132, Y + 64, 'Vitesse maximale', IStr(MaxV * 36 Div 10000) + ' km/h');
  PLine(132, Y + 80, 'Accidents', IStr(Accidents));
  PLine(132, Y + 96, 'Contraventions', IStr(Tickets));
  PLine(132, Y + 112, 'Essence consomm'#130'e', DStr(FuelUsed Div 100000) + ' l');
End;

Procedure DrawBanners;
Begin
  Target(LongInt(@Fb), BW, BH);
  If State = S_TITLE Then
  Begin
    TextC(288, 70, 'TEST DE CONDUITE', C_BANY, 2);
    TextC(288, 108, ModName[Model] + ' - ' + IStr(ModPower[Model]) + ' ch', C_PWHITE, 1);
    TextC(288, 128, 'Cr'#130'dit d''essai : ' + IStr(CreditKm) + ' km', C_PWHITE, 1);
    If (Tick Div 12) Mod 2 = 0 Then TextC(288, 160, 'Entr'#130'e : commencer l''essai', C_BANY, 1);
    TextC(288, 180, 'F3 : choisir la voiture', C_PWHITE, 1);
  End;
  If State = S_OVER Then DrawBilan;
  If (BannerT > 0) And (Banner <> '') Then
  Begin
    TextC(288, 76, Banner, BannerC, 2);
    If Banner2 <> '' Then TextC(288, 112, Banner2, C_PWHITE, 1);
  End;
  If Paused <> 0 Then
  Begin
    TextC(288, 86, 'PAUSE', C_BANY, 2);
    TextC(288, 122, 'P : reprendre', C_PWHITE, 1);
  End;
End;

{ image complete : vue, habitacle, retroviseur, tableau de bord }
Procedure ComposeFrame;
Begin
  FlashPh := (Tick Div 3) And 1;
  RenderFront;
  Overlay;
  RenderMirror;
  If CrackT > 0 Then DrawCrack;
  DrawBanners;
  DrawDash;
End;

{ ==================================================================== }
{ Salle d'exposition : la voiture de profil                             }
{ ==================================================================== }

Const
  SHW = 496; SHH = 168;

Var
  ShowBuf, CarBuf : Array[0..SHW * SHH - 1] Of Byte;
  BmiS : Array[0..16 + 256 * 4 - 1] Of Byte;
  ShowModel : LongInt;

Procedure ProfPoly(M, X0, Gy, Cnt, Base : LongInt);
Var K : LongInt;
Begin
  PBegin;
  For K := 0 To Cnt - 1 Do PAdd(X0 + ProfP[M * 24 + K * 2] * 2, Gy - ProfP[M * 24 + K * 2 + 1] * 2);
End;

Procedure WheelSide(Cx, Cy, R : LongInt);
Var K : LongInt;
Begin
  Disc(Cx, Cy, R + 4, P_BLACK);
  Disc(Cx, Cy, R, C_TYRE);
  Disc(Cx, Cy, R - 2, C_NBLACK);
  Disc(Cx, Cy, R * 64 Div 100, C_CHROMED);
  Disc(Cx, Cy, R * 58 Div 100, C_CHROME);
  For K := 0 To 4 Do RotQuad(Cx, Cy, K * 1024 Div 5 + 40, 4, R * 56 Div 100, 3, 2, C_CHROMED);
  Disc(Cx, Cy, 4, C_DGRAY);
  Pix(Cx - 1, Cy - 1, C_PWHITE);
End;

Procedure DrawProfile(M : LongInt);
Var X0, Gy, Col, B0, B1, B2, K, X, Y, C, S, R : LongInt;
Begin
  FillChar(CarBuf, SizeOf(CarBuf), 0);
  Target(LongInt(@CarBuf), SHW, SHH);
  X0 := 48; Gy := 140;
  Col := ModColor[M];
  B0 := P_BODY + Col * 3; B1 := B0 + 1; B2 := B0 + 2;
  { ailerons }
  If ModWing[M] = 1 Then
  Begin
    PBegin; PAdd(X0 + 0, Gy - 76); PAdd(X0 + 30, Gy - 74); PAdd(X0 + 30, Gy - 68); PAdd(X0 + 4, Gy - 66); PFill(B0);
  End;
  If ModWing[M] = 2 Then
  Begin
    Bar(X0 + 14, Gy - 90, X0 + 18, Gy - 74, C_NBLACK);
    Bar(X0 + 40, Gy - 90, X0 + 44, Gy - 74, C_NBLACK);
    PBegin; PAdd(X0 - 4, Gy - 98); PAdd(X0 + 58, Gy - 96); PAdd(X0 + 56, Gy - 90); PAdd(X0 - 2, Gy - 89); PFill(B0);
    HLine(X0 - 3, X0 + 56, Gy - 97, B2);
  End;
  { caisse : moyenne, bas de caisse sombre, ligne de caisse claire }
  ProfPoly(M, X0, Gy, ProfN[M], 0); PFill(B1);
  SetClip(0, Gy - 26, SHW - 1, Gy); ProfPoly(M, X0, Gy, ProfN[M], 0); PFill(B0);
  SetClip(0, Gy - 62, SHW - 1, Gy - 56); ProfPoly(M, X0, Gy, ProfN[M], 0); PFill(B2);
  Target(LongInt(@CarBuf), SHW, SHH);
  { bande de course }
  If ModStripe[M] <> 0 Then
  Begin
    SetClip(0, Gy - 46, SHW - 1, Gy - 42); ProfPoly(M, X0, Gy, ProfN[M], 0); PFill(C_PWHITE);
    SetClip(0, Gy - 38, SHW - 1, Gy - 37); ProfPoly(M, X0, Gy, ProfN[M], 0); PFill(C_PWHITE);
    Target(LongInt(@CarBuf), SHW, SHH);
  End;
  { vitres }
  PBegin;
  For K := 0 To 3 Do PAdd(X0 + WinP[M * 8 + K * 2] * 2, Gy - WinP[M * 8 + K * 2 + 1] * 2);
  PFill(C_NBLACK);
  PBegin;
  X := 0; Y := 0;
  For K := 0 To 3 Do
  Begin
    X := X + WinP[M * 8 + K * 2] * 2; Y := Y + WinP[M * 8 + K * 2 + 1] * 2;
  End;
  X := X Div 4; Y := Y Div 4;
  For K := 0 To 3 Do
  Begin
    C := WinP[M * 8 + K * 2] * 2; R := WinP[M * 8 + K * 2 + 1] * 2;
    PAdd(X0 + C - (C - X) * 2 Div 25, Gy - (R - (R - Y) * 2 Div 9));
  End;
  PFill(C_GLASS);
  { reflet sur la vitre }
  X := X0 + WinP[M * 8 + 4] * 2; Y := Gy - WinP[M * 8 + 5] * 2;
  PBegin; PAdd(X - 30, Y + 3); PAdd(X - 18, Y + 3); PAdd(X - 34, Y + 22); PAdd(X - 46, Y + 22); PFill(C_GLASSH);
  { montant milieu, porte, poignee }
  X := X0 + (WinP[M * 8 + 2] + WinP[M * 8 + 4]) Div 2 * 2;
  Bar(X - 1, Gy - WinP[M * 8 + 3] * 2 + 2, X + 1, Gy - WinP[M * 8 + 1] * 2 + 1, C_NBLACK);
  Line(X0 + WinP[M * 8] * 2 + 4, Gy - WinP[M * 8 + 1] * 2 + 2, X0 + WinP[M * 8] * 2 + 2, Gy - 20, B0);
  Line(X + 22, Gy - WinP[M * 8 + 1] * 2 + 2, X + 24, Gy - 20, B0);
  Bar(X + 10, Gy - 54, X + 20, Gy - 52, C_CHROMED);
  { prise d'air }
  If ModIntake[M] <> 0 Then
  Begin
    PBegin; PAdd(X0 + 62, Gy - 58); PAdd(X0 + 92, Gy - 54); PAdd(X0 + 92, Gy - 40); PAdd(X0 + 70, Gy - 40); PFill(C_NBLACK);
    For K := 0 To 3 Do HLine(X0 + 72, X0 + 90, Gy - 52 + K * 3, B0);
  End;
  { retroviseur exterieur }
  X := X0 + WinP[M * 8 + 6] * 2;
  Bar(X - 10, Gy - WinP[M * 8 + 7] * 2 - 4, X - 2, Gy - WinP[M * 8 + 7] * 2 + 3, B0);
  { feux }
  Bar(X0 + ProfP[M * 24] * 2, Gy - 62, X0 + ProfP[M * 24] * 2 + 8, Gy - 52, C_TAIL);
  Bar(X0 + 380, Gy - 58, X0 + 394, Gy - 52, C_HEAD);
  Bar(X0 + 382, Gy - 51, X0 + 394, Gy - 49, C_ORA);
  { roues }
  R := WheelR[M] * 2;
  WheelSide(X0 + WheelXR[M] * 2, Gy - R, R);
  WheelSide(X0 + WheelXF[M] * 2, Gy - R, R);
  { embleme sur l'aile avant }
  MiniT(X0 + WheelXF[M] * 2 - 50, Gy - 34, Copy(ModName[M], 1, 1), C_CHROME);
  Target(LongInt(@CarBuf), SHW, SHH);
End;

{ salle d'exposition : mur, projecteurs, sol brillant, plateau tournant,
  la voiture et son reflet }
Procedure DrawShowroom(M : LongInt);
Var X, Y, C, K, D, Gy : LongInt;
Begin
  DrawProfile(M);
  Target(LongInt(@ShowBuf), SHW, SHH);
  For Y := 0 To 109 Do
  Begin
    C := P_INT + Clamp(Y * 6 Div 110, 0, 5);
    HLine(0, SHW - 1, Y, C);
  End;
  { projecteurs }
  For K := 0 To 2 Do
  Begin
    X := 90 + K * 158;
    For Y := 0 To 109 Do
    Begin
      D := 8 + Y * 2 Div 3;
      HLine(X - D, X + D, Y, P_INT + Clamp(Y * 6 Div 110 + 2, 0, 7));
    End;
    Bar(X - 6, 0, X + 6, 3, C_DGRAY); Bar(X - 3, 4, X + 3, 5, C_SPOT);
  End;
  For Y := 110 To SHH - 1 Do HLine(0, SHW - 1, Y, C_FLOOR1 + ((Y - 110) Div 18) Mod 2);
  For X := 0 To 9 Do Line(SHW Div 2 + (X - 5) * 24, 110, SHW Div 2 + (X - 5) * 90, SHH - 1, C_FLOOR2);
  HLine(0, SHW - 1, 110, C_WALLS2);
  Ellipse(SHW Div 2, 148, 230, 16, C_TURN);
  Ellipse(SHW Div 2, 146, 226, 13, C_FLOOR2);
  Gy := 140;
  { reflet de la voiture sur le sol, puis la voiture }
  For Y := 1 To 24 Do
    For X := 0 To SHW - 1 Do
    Begin
      If Gy + Y >= SHH Then Break;
      C := CarBuf[(SHH - 1 - (Gy - Y)) * SHW + X];
      If (C <> 0) And ((Y < 12) Or (((X + Y) And 1) = 0)) Then ShowBuf[(SHH - 1 - (Gy + Y)) * SHW + X] := Dark[C];
    End;
  For K := 0 To SHW * SHH - 1 Do
    If CarBuf[K] <> 0 Then ShowBuf[K] := CarBuf[K];
  Text(10, 6, ModName[M], C_PWHITE, 1);
  Text(SHW - 10 - Length(BodyName[ModColor[M]]) * 8, 6, BodyName[ModColor[M]], C_LGRAY, 1);
  Text(10, SHH - 20, IStr(M + 1) + ' / ' + IStr(NModel), C_LGRAY, 1);
  ShowModel := M;
End;

{ ==================================================================== }
{ La voiture : moteur, boite, adherence, resistances (virgule fixe)    }
{ ==================================================================== }

Const
  IdleRpm = 900;

Var
  Acc100 : Array[0..NModel - 1] Of LongInt;   { 0 a 100 km/h, dixiemes de seconde }

{ couple a un regime (N.m) : courbe passant par le ralenti, le couple
  maximal, la puissance maximale, le regime maximal }
Function TorqueAt(R : LongInt) : LongInt; Register;
Var Tr, Pr, Mr : LongInt;
Begin
  Tr := ModTRpm[Model]; Pr := ModPRpm[Model]; Mr := ModMaxRpm[Model];
  If R <= IdleRpm Then TorqueAt := TqIdle
  Else If R <= Tr Then TorqueAt := TqIdle + (TrMax - TqIdle) * (R - IdleRpm) Div (Tr - IdleRpm)
  Else If R <= Pr Then TorqueAt := TrMax + (TqPeak - TrMax) * (R - Tr) Div (Pr - Tr)
  Else If R <= Mr Then TorqueAt := TqPeak + (TqEnd - TqPeak) * (R - Pr) Div (Mr - Pr + 1)
  Else TorqueAt := TqEnd * 6 Div 10;
End;

Function WheelRpm(G : LongInt) : LongInt; Register;
Begin
  If (G < 1) Or (G > ModGears[Model]) Then WheelRpm := 0
  Else WheelRpm := (Vmm Div 64) * RpmK[G] Div 1024;
End;

{ constantes du modele : rapports, courbe de couple, resistance de l'air
  (calculee pour que la voiture atteigne sa vitesse de pointe) }
Procedure InitModel;
Var G, R, M : LongInt; Ov, Circ, Pw, Tp, V, Rt, Pt, Fr : Double;
Begin
  M := Model;
  Circ := ModCirc[M] / 1000.0;
  For G := 0 To 6 Do
  Begin
    RpmK[G] := 0; ForceK[G] := 0;
  End;
  For G := 1 To ModGears[M] Do
  Begin
    Ov := ModRatio[M * 6 + G - 1] / 100.0 * ModFinal[M] / 100.0;
    RpmK[G] := Round(60.0 * Ov / ModCirc[M] * 65536.0);
    ForceK[G] := Round(Ov * 0.9 / (Circ / (2.0 * Pi)) * 1024.0);
  End;
  Pw := ModPower[M] * 735.5;
  Tp := Pw * 60.0 / (2.0 * Pi * ModPRpm[M]);
  TrMax := ModTorque[M]; TqPeak := Round(Tp); TqIdle := TrMax * 55 Div 100; TqEnd := TqPeak * 84 Div 100;
  { vitesse de pointe sur le dernier rapport }
  V := ModTop[M] / 3.6;
  G := ModGears[M];
  Ov := ModRatio[M * 6 + G - 1] / 100.0 * ModFinal[M] / 100.0;
  Rt := V / Circ * 60.0 * Ov;
  R := Round(Rt);
  Pt := TorqueAt(R) * Rt * 2.0 * Pi / 60.0 * 0.9;
  Fr := ModMass[M] * 0.118;
  KdMilli := Round((Pt - Fr * V) / (V * V * V) * 1000.0);
  If KdMilli < 50 Then KdMilli := 50;
End;

Procedure ShiftUp;
Begin
  If (ShiftT = 0) And (Gear < ModGears[Model]) And (State <> S_OVER) Then
  Begin
    ShiftTo := Gear + 1; ShiftT := 5;
    PlayClunk;
  End;
End;

Procedure ShiftDown;
Begin
  If (ShiftT = 0) And (Gear > 1) And (State <> S_OVER) Then
  Begin
    If WheelRpm(Gear - 1) > ModMaxRpm[Model] + 150 Then
    Begin
      If TestMode = 0 Then
      Begin
        Banner := 'R'#130'gime trop '#130'lev'#130; Banner2 := ''; BannerT := 20; BannerC := C_BANR;
      End;
      Exit;
    End;
    ShiftTo := Gear - 1; ShiftT := 5;
    PlayClunk;
  End;
End;

{ boite automatique : monte pres du regime maximal en pleine charge (plus
  tot en douceur), descend a bas regime, retrograde a fond (kick-down) }
Procedure AutoGear;
Var Mx : LongInt;
Begin
  If (ShiftT > 0) Or (Gear < 1) Then Exit;
  Mx := ModMaxRpm[Model];
  If (Gear < ModGears[Model]) And (((Throttle > 600) And (Rpm > Mx * 94 Div 100)) Or
     ((Throttle <= 600) And (Throttle > 0) And (Rpm > Mx * 62 Div 100))) Then ShiftUp
  Else If (Gear > 1) And (Rpm < Mx * 36 Div 100) And (WheelRpm(Gear - 1) < Mx * 85 Div 100) Then ShiftDown
  Else If (Gear > 1) And (Throttle > 900) And (Rpm < Mx * 55 Div 100) And (WheelRpm(Gear - 1) < Mx * 80 Div 100) Then
    ShiftDown;
End;

{ un pas de 40 ms : regime, couple, forces, vitesse, position }
Procedure CarStep;
Var Wr, T, F, Fmax, Fd, Fr, Fg, Fo, Fb, A, Vdm, S, Gm, D, Pw, Cap, Cen, Lat, Thr, Mass : LongInt;
Begin
  Mass := ModMass[Model];
  Thr := Throttle;
  If FuelUl <= 0 Then Thr := 0;
  If ShiftT > 0 Then
  Begin
    Dec(ShiftT);
    If ShiftT = 0 Then Gear := ShiftTo;
  End;
  Wr := WheelRpm(Gear);
  Spin := 0;
  T := 0;
  If ShiftT > 0 Then
  Begin
    { embrayage debraye : le moteur rejoint le regime du rapport suivant }
    D := WheelRpm(ShiftTo);
    If D < IdleRpm Then D := IdleRpm;
    Rpm := Rpm + (D - Rpm) Div 3;
  End
  Else
  Begin
    If Wr < IdleRpm + Thr * 2600 Div 1024 Then
    Begin
      { embrayage qui patine au demarrage }
      Rpm := IdleRpm + Thr * 2600 Div 1024;
      If Rpm < Wr Then Rpm := Wr;
    End
    Else Rpm := Wr;
    If FuelUl <= 0 Then Rpm := MaxI(Wr, 0);
    If Rpm >= ModMaxRpm[Model] Then
    Begin
      { limiteur : coupure de l'allumage }
      T := 0;
      If (Tick And 1) = 0 Then Rpm := ModMaxRpm[Model] + 60 Else Rpm := ModMaxRpm[Model] - 120;
    End
    Else If Thr > 30 Then T := TorqueAt(Rpm) * Thr Div 1024
    Else If Wr > IdleRpm + 200 Then T := -(TqPeak * 12 Div 100) * Rpm Div ModMaxRpm[Model];
  End;
  F := 0;
  If (Gear >= 1) And (ShiftT = 0) Then F := T * ForceK[Gear] Div 1024;
  { adherence des roues motrices }
  Fmax := Mass * 981 * 60 Div 10000;
  If OffRoad <> 0 Then Fmax := Fmax * 6 Div 10;
  If F > Fmax Then
  Begin
    F := Fmax;
    If Vmm < 33000 Then Spin := 1;
  End;
  Vdm := Vmm Div 100;
  Fd := KdMilli * Vdm * Vdm Div 100000;
  Fr := 0;
  If Vmm > 0 Then Fr := Mass * 118 Div 1000;
  S := SegOfZ(PZ);
  Gm := (SegY[S + 1] - SegY[S]) * 1000 Div SEGL;
  Fg := Mass * 981 * Gm Div 100000;
  Fo := 0;
  If OffRoad <> 0 Then Fo := Mass * 16 Div 10 + Vdm * Mass Div 300;
  Fb := 0;
  If Vmm > 0 Then Fb := Mass * 9 * Brake Div 1024;
  A := (F - Fd - Fr - Fg - Fo - Fb) * 1000 Div Mass;
  Vmm := Vmm + A * 40 Div 1000;
  If Vmm < 0 Then Vmm := 0;
  If (Vmm = 0) And (A < 0) And (Fg > 0) Then Vmm := 0;
  { crissements : patinage, freinage brutal }
  If Screech > 0 Then Screech := Screech - 8;
  If Screech < 0 Then Screech := 0;
  If Spin <> 0 Then Screech := MinI(120, Screech + 30);
  If (Brake > 700) And (Vmm > 16000) Then Screech := MinI(120, Screech + 24);
  { avance }
  PosRem := PosRem + Vmm * 40;
  D := PosRem Div 10000;
  PosRem := PosRem Mod 10000;
  PZ := (PZ + D) Mod TrackLen;
  If State = S_DRIVE Then DistCm := DistCm + D;
  { cap (panorama) dans les virages }
  BgAng := BgAng + D * SegCurve[S] * 284 Div 1000;
  { essence : 0,4 l par kWh fourni par le moteur, 2,5 kW au ralenti }
  If FuelUl > 0 Then
  Begin
    If T > 0 Then Pw := T * Rpm Div 1000 * 105 Else Pw := 0;
    If Pw < 2500 Then Pw := 2500;
    Pw := Pw * 444 Div 100000;
    FuelUl := FuelUl - Pw;
    If State = S_DRIVE Then FuelUsed := FuelUsed + Pw;
    If FuelUl < 0 Then FuelUl := 0;
  End;
  { direction : la voiture se deplace sur le cote ; la force centrifuge
    la pousse vers l'exterieur du virage }
  Cap := MinI(Vmm Div 10 * 30 Div 100, 900);
  Cen := Vdm * Vdm Div 100 * SegCurve[S] Div 36;
  Lat := Steer * Cap Div 1024 - Cen;
  PX := PX + Lat * 40 Div 1000;
  If (AbsI(Cen) > Cap * 3 Div 4) And (Vmm > 15000) Then Screech := MinI(120, Screech + 20);
  If PX > RW * 3 Then PX := RW * 3;
  If PX < -RW * 3 Then PX := -RW * 3;
  OffRoad := Ord(AbsI(PX) > RW + 60);
  Bump := 0; GravelVol := 0;
  If (OffRoad <> 0) And (Vmm > 1000) Then
  Begin
    Bump := Rnd(MinI(12, Vmm Div 4000) + 1);
    GravelVol := MinI(40, Vmm Div 800);
  End;
  If Vmm > MaxV Then MaxV := Vmm;
End;

{ ==================================================================== }
{ Circulation, police, collisions                                       }
{ ==================================================================== }

Var
  CarW : Array[0..MaxCar - 1] Of LongInt;   { vitesse voulue (mm/s) }

Procedure SpawnCar(I, Ahead : LongInt);
Var K : LongInt;
Begin
  CarOn[I] := 1; CarHit[I] := 0;
  K := Rnd(100);
  If K < 58 Then CarK[I] := CK_SEDAN Else If K < 82 Then CarK[I] := CK_VAN Else CarK[I] := CK_TRUCK;
  CarCol[I] := Rnd(8);
  If Rnd(100) < 55 Then
  Begin
    { meme sens, voie de droite }
    CarX[I] := RW Div 2; CarTX[I] := CarX[I];
    CarV[I] := 18000 + Rnd(12000);
    If CarK[I] = CK_TRUCK Then CarV[I] := 16000 + Rnd(6000);
    If Ahead <> 0 Then CarZ[I] := (PZ + 60000 + Rnd(110000)) Mod TrackLen
    Else CarZ[I] := (PZ - 30000 - Rnd(20000) + TrackLen) Mod TrackLen;
  End
  Else
  Begin
    { en face, voie de gauche }
    CarX[I] := -(RW Div 2); CarTX[I] := CarX[I];
    CarV[I] := -(19000 + Rnd(12000));
    If CarK[I] = CK_TRUCK Then CarV[I] := -(16000 + Rnd(6000));
    CarZ[I] := (PZ + 50000 + Rnd(120000)) Mod TrackLen;
  End;
  CarW[I] := CarV[I];
End;

Function NCars : LongInt;
Begin
  Case Traffic Of
    0 : NCars := 5;
    2 : NCars := 14;
  Else
    NCars := 9;
  End;
End;

Procedure InitTraffic;
Var I : LongInt;
Begin
  For I := 0 To MaxCar - 1 Do CarOn[I] := 0;
  For I := 0 To NCars - 1 Do
  Begin
    SpawnCar(I, 1);
    { au depart, certaines voitures sont deja plus pres }
    CarZ[I] := (PZ + 8000 + Rnd(150000)) Mod TrackLen;
  End;
  PolCar := -1;
End;

Procedure Crash(Hard : LongInt; Why : String);
Begin
  If CrashCool > 0 Then Exit;
  Inc(Accidents);
  CrashCool := 30; CrashT := 40; CrackT := 70;
  CrackX := 150 + Rnd(280); CrackY := 40 + Rnd(120);
  If TestMode = 0 Then
  Begin
    Banner := 'CHOC !'; Banner2 := Why; BannerT := 45; BannerC := C_BANR;
  End;
  If TestMode <> 0 Then Log('  choc : ' + Why + ' a ' + IStr(Vmm * 36 Div 10000) + ' km/h, km ' + DStr(DistCm Div 10000));
  PlayCrash;
  PadRumble(255, 255, 15);
  Screech := 0;
  If Hard <> 0 Then Vmm := 0;
End;

{ voitures : avance, suivi de la voiture de devant, evitement, collisions }
Procedure TrafficStep;
Var I, J, D, Dj, Best, BestV, Lim, V, Sg : LongInt;
Begin
  For I := 0 To MaxCar - 1 Do
  Begin
    If CarOn[I] = 0 Then Continue;
    If I = PolCar Then Continue;
    If CarHit[I] > 0 Then
    Begin
      Dec(CarHit[I]);
      CarV[I] := 0;
      If CarHit[I] = 0 Then SpawnCar(I, 1);
      Continue;
    End;
    { on travaille sur la vitesse sans signe ; le sens est celui de CarW }
    V := AbsI(CarV[I]);
    If CarW[I] >= 0 Then Sg := 1 Else Sg := -1;
    { ne pas rentrer dans la voiture de devant (meme voie, meme sens) }
    Best := 99999999; BestV := 0;
    For J := 0 To MaxCar - 1 Do
      If (J <> I) And (CarOn[J] <> 0) And (AbsI(CarX[J] - CarX[I]) < 200) And ((CarW[J] >= 0) = (Sg > 0)) Then
      Begin
        Dj := DZ(CarZ[J], CarZ[I]) * Sg;
        If (Dj > 0) And (Dj < Best) Then
        Begin
          Best := Dj; BestV := AbsI(CarV[J]);
        End;
      End;
    { le joueur devant, dans la meme voie }
    D := DZ(PZ, CarZ[I]);
    If (Sg > 0) And (D > 0) And (D < Best) And (AbsI(PX - CarX[I]) < 230) Then
    Begin
      Best := D; BestV := MaxI(0, Vmm);
    End;
    { suivre a distance (freinage de 6 m/s2 au plus), puis reprendre sa vitesse }
    Lim := AbsI(CarW[I]);
    If Best < 6000 Then Lim := MinI(Lim, BestV + (Best - 2200) * 2);
    If Best < 1500 Then Lim := 0;
    Lim := MaxI(0, Lim);
    If V > Lim Then V := MaxI(Lim, V - 240)
    Else If V < Lim Then V := MinI(Lim, V + 120);
    V := V * Sg;
    CarV[I] := V;
    { en face : s'ecarter si le joueur est dans sa voie }
    If V < 0 Then
    Begin
      D := DZ(CarZ[I], PZ);
      If (D > 0) And (D < 9000) And (PX < 0) Then CarTX[I] := -(RW - 70)
      Else CarTX[I] := -(RW Div 2);
    End;
    If CarX[I] < CarTX[I] Then CarX[I] := MinI(CarTX[I], CarX[I] + 8);
    If CarX[I] > CarTX[I] Then CarX[I] := MaxI(CarTX[I], CarX[I] - 8);
    CarZ[I] := (CarZ[I] + CarV[I] * 4 Div 1000 + TrackLen) Mod TrackLen;
    { trop loin : la voiture revient devant }
    D := DZ(CarZ[I], PZ);
    If (D > 190000) Or (D < -60000) Then SpawnCar(I, 1);
  End;
End;

Procedure CheckCollisions;
Var I, D, Lx, Rel : LongInt;
Begin
  If CrashCool > 0 Then Dec(CrashCool);
  For I := 0 To MaxCar - 1 Do
  Begin
    If (CarOn[I] = 0) Or (I = PolCar) Then Continue;
    D := DZ(CarZ[I], PZ);
    If CarK[I] = CK_TRUCK Then Lx := 650 Else Lx := 430;
    If (D > -Lx) And (D < Lx) And (AbsI(CarX[I] - PX) < 185) And (CrashCool = 0) Then
    Begin
      If CarV[I] < 0 Then
      Begin
        { choc frontal }
        Crash(1, 'Collision frontale');
        CarHit[I] := 60;
      End
      Else If D > 0 Then
      Begin
        { par l'arriere : on rattrape une voiture }
        Rel := Vmm - CarV[I];
        Crash(Ord(Rel > 15000), 'Voiture percut'#130'e');
        Vmm := MinI(Vmm, CarV[I]) * 6 Div 10;
        CarHit[I] := 40;
        { la voiture heurtee part sur le bas-cote }
        CarX[I] := RW + 150; CarTX[I] := CarX[I];
        If PX > RW - 40 Then PX := RW - 40;
      End
      Else
      Begin
        Crash(0, 'Percut'#130' par l''arri'#138're');
        CarV[I] := Vmm * 7 Div 10;
        CarZ[I] := (PZ - Lx - 50 + TrackLen) Mod TrackLen;
      End;
      If PX > CarX[I] Then PX := PX + 60 Else PX := PX - 60;
    End;
  End;
End;

{ sortie de route : arbres, poteaux, maisons, rochers, panneaux }
Procedure CheckRoadside;
Var S, K, Slot, Sp, Ofs, N : LongInt;
Begin
  If AbsI(PX) < RW + 80 Then Exit;
  For N := 0 To 1 Do
  Begin
    S := (SegOfZ(PZ) + N) Mod NSeg;
    For Slot := 0 To 3 Do
    Begin
      Sp := SegSp[S * 4 + Slot];
      If (Sp = 0) Or (SprHit[Sp] = 0) Then Continue;
      If (Sp = SP_POLICE) And (PoliceOn = 0) Then Continue;
      Ofs := SegOf[S * 4 + Slot];
      If AbsI(PX - Ofs) < SprHit[Sp] + 80 Then
      Begin
        K := 1;
        Case Sp Of
          SP_PINE, SP_TREE : Crash(K, 'Dans un arbre');
          SP_HOUSE : Crash(K, 'Dans une maison');
          SP_ROCK : Crash(K, 'Contre un rocher');
          SP_POLE : Crash(K, 'Contre un poteau');
          SP_POLICE : Crash(K, 'Contre la voiture de police');
        Else
          Crash(K, 'Contre un panneau');
        End;
        If PX > 0 Then PX := RW - 120 Else PX := -(RW - 120);
        Exit;
      End;
    End;
  End;
End;

{ police : radar au bord de la route, poursuite, arrestation }
Procedure PoliceStep;
Var I, D, Pz_, Tv : LongInt;
Begin
  RadarOn := 0; SirenVol := 0;
  If PoliceOn = 0 Then Exit;
  For I := 0 To NPol - 1 Do
  Begin
    If (PolDone And (1 Shl I)) <> 0 Then Continue;
    Pz_ := PolZ[I] * SEGL;
    D := DZ(Pz_, PZ);
    If (D > 0) And (D < 50000) Then RadarOn := 1;
    { on passe devant le radar }
    If (D <= 0) And (D > -800) And (State = S_DRIVE) And (PolChase = 0) Then
    Begin
      PolDone := PolDone Or (1 Shl I);
      If Vmm > 36111 Then
      Begin
        { poursuite : la voiture garee part derriere le joueur }
        PolChase := 1; PolLost := 0;
        PolCar := MaxCar - 1;
        CarOn[PolCar] := 1; CarK[PolCar] := CK_POLICE; CarCol[PolCar] := 7; CarHit[PolCar] := 0;
        CarZ[PolCar] := Pz_; CarX[PolCar] := RW Div 2; CarTX[PolCar] := RW Div 2; CarV[PolCar] := 8000;
        CarW[PolCar] := 76000;
        If TestMode = 0 Then
        Begin
          Banner := 'RADAR !'; Banner2 := 'La police vous poursuit'; BannerT := 50; BannerC := C_BANR;
        End;
      End;
    End;
  End;
  If (PolChase <> 0) And (PolCar >= 0) Then
  Begin
    D := DZ(PZ, CarZ[PolCar]);
    { la police accelere (6 m/s2) jusqu'a la vitesse du joueur + 25 km/h }
    Tv := MinI(MaxI(Vmm + 7000, 55000), 76000);
    If State = S_CAUGHT Then Tv := 0;
    If CarV[PolCar] < Tv Then CarV[PolCar] := MinI(Tv, CarV[PolCar] + 240)
    Else CarV[PolCar] := MaxI(Tv, CarV[PolCar] - 360);
    { elle suit la voie du joueur }
    If D < 6000 Then CarTX[PolCar] := Clamp(PX, -RW, RW) Else CarTX[PolCar] := RW Div 2;
    If CarX[PolCar] < CarTX[PolCar] Then CarX[PolCar] := MinI(CarTX[PolCar], CarX[PolCar] + 10);
    If CarX[PolCar] > CarTX[PolCar] Then CarX[PolCar] := MaxI(CarTX[PolCar], CarX[PolCar] - 10);
    If (State = S_CAUGHT) And (D < 900) Then CarV[PolCar] := 0;
    CarZ[PolCar] := (CarZ[PolCar] + CarV[PolCar] * 4 Div 1000 + TrackLen) Mod TrackLen;
    D := DZ(PZ, CarZ[PolCar]);
    If D < 60000 Then SirenVol := 4 + (60000 - D) * 18 Div 60000;
    Inc(PolLost);
    If (State = S_DRIVE) And (D < 1100) And (D > -300) And (PolLost > 40) Then
    Begin
      { arrete et verbalise }
      State := S_CAUGHT; StartT := 110;
      Inc(Tickets);
      CreditCm := CreditCm - 100000;
      If TestMode = 0 Then
      Begin
        Banner := 'ARR'#210'T'#144' PAR LA POLICE'; Banner2 := 'Exc'#138's de vitesse : 1 km d''essai en moins';
        BannerT := 100; BannerC := C_BANR;
      End;
    End
    Else If (State = S_DRIVE) And ((D > 120000) Or (PolLost > 2500)) Then
    Begin
      PolChase := 0; CarOn[PolCar] := 0; PolCar := -1;
      If TestMode = 0 Then
      Begin
        Banner := 'POLICE SEM'#144'E'; Banner2 := ''; BannerT := 50; BannerC := C_BANY;
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Conduite par l'ordinateur (demonstration, /AUTO, essais)              }
{ ==================================================================== }

Var
  AiLane, AiPass, AiNPass, AiFol, AiOnc, AiCurv, AiSlw : LongInt;

Procedure AutoDrive;
Var N, S, C, Vs, Va, Target, D, I, Slow, SlowV, SlowD, Onc, Beside, Tx, Cap, Cen, Want, Sc, Vdm : LongInt;
Begin
  { vitesse possible d'apres les virages a venir (7 m/s2 en travers) }
  Target := ModTop[Model] * 10000 Div 36;
  For N := 0 To 60 Do
  Begin
    S := (SegOfZ(PZ) + N) Mod NSeg;
    C := AbsI(SegCurve[S]);
    If C > 0 Then
    Begin
      Vs := ISqrt(22000 Div C);
      Va := ISqrt(Vs * Vs + 12 * N * 6) * 1000;
      If Va < Target Then Target := Va;
    End;
  End;
  { voiture plus lente devant dans la voie de droite, voitures en face }
  Slow := -1; SlowV := 0; SlowD := 99999999; Onc := 0; Beside := 0;
  For I := 0 To MaxCar - 1 Do
  Begin
    If (CarOn[I] = 0) Or (I = PolCar) Then Continue;
    D := DZ(CarZ[I], PZ);
    If CarV[I] >= 0 Then
    Begin
      If AbsI(CarX[I] - RW Div 2) < 200 Then
      Begin
        If (D > -1200) And (D < 600 + MaxI(0, Vmm - CarV[I]) Div 8) Then Beside := 1;
        If (D > 0) And (D < 14000) And (D < SlowD) Then
        Begin
          Slow := I; SlowV := CarV[I]; SlowD := D;
        End;
      End;
    End
    Else If (D > -800) And (D < MinI(50000, (Vmm - CarV[I]) * 7 Div 10 + 5000)) Then Onc := 1;
  End;
  If AiPass <> 0 Then
  Begin
    { depassement en cours : revenir quand la voie de droite est libre a cote }
    If (Beside = 0) And ((Slow < 0) Or (Onc <> 0) Or (SlowD > 9000)) Then AiPass := 0;
  End
  Else If (Slow >= 0) And (Onc = 0) And (SlowD < 9000) And (SlowV < Target - 3000) And (Beside = 0) Then
  Begin
    { depasser si rien ne vient en face et pas de virage serre }
    C := 0;
    For N := 0 To 35 Do C := MaxI(C, AbsI(SegCurve[(SegOfZ(PZ) + N) Mod NSeg]));
    If C < 24 Then
    Begin
      AiPass := 1; Inc(AiNPass);
    End
    Else Inc(AiCurv);
  End;
  { statistiques pour les essais : temps passe derriere une voiture }
  If (AiPass = 0) And (Slow >= 0) And (SlowD < 3000) Then
  Begin
    Inc(AiFol);
    If Onc <> 0 Then Inc(AiOnc);
    If SlowV >= Target - 3000 Then Inc(AiSlw);
  End;
  If AiPass <> 0 Then Tx := -(RW Div 2) Else Tx := RW Div 2;
  If (AiPass = 0) And (Slow >= 0) Then
  Begin
    { freiner a temps (6 m/s2) pour rester 14 m derriere }
    Va := ISqrt(Sqr(SlowV Div 10) + 1200 * MaxI(0, SlowD - 1400)) * 10;
    If SlowD < 1200 Then Va := SlowV - 2000;
    If Va < Target Then Target := Va;
  End;
  If State <> S_DRIVE Then Target := 0;
  Throttle := 0; Brake := 0;
  If Vmm < Target - 800 Then Throttle := 1024
  Else If Vmm < Target Then Throttle := 500;
  If Vmm > Target + 2500 Then Brake := Clamp((Vmm - Target) Div 12, 200, 1024);
  { direction : erreur laterale + compensation de la force centrifuge }
  Vdm := Vmm Div 100;
  Cap := MinI(Vmm Div 10 * 30 Div 100, 900);
  S := SegOfZ(PZ);
  Cen := Vdm * Vdm Div 100 * SegCurve[S] Div 36;
  Want := Clamp((Tx - PX) * 2, -450, 450) + Cen;
  If Cap > 50 Then Sc := Clamp(Want * 1024 Div Cap, -1024, 1024) Else Sc := 0;
  Steer := Steer + (Sc - Steer) Div 2;
  AiLane := Tx;
End;

{ ==================================================================== }
{ Deroulement de l'essai                                                }
{ ==================================================================== }

Procedure SetModel(M : LongInt);
Begin
  Model := M;
  InitModel;
  If TestMode = 0 Then BuildCockpit;
End;

Procedure ResetCar;
Begin
  PZ := 3 * SEGL; PX := RW Div 2; PosRem := 0; Vmm := 0; Gear := 1; ShiftT := 0; ShiftTo := 1;
  Rpm := IdleRpm; RpmDisp := IdleRpm; SpdDisp := 0; Steer := 0; SteerDisp := 0; Throttle := 0; Brake := 0;
  Screech := 0; Spin := 0; OffRoad := 0; Bump := 0; BgAng := 0;
  CreditCm := CreditKm * 100000; DistCm := 0; MaxV := 0; TimeMs := 0; Accidents := 0; Tickets := 0;
  FuelMax := ModTank[Model] * 1000000;
  FuelUl := MinI(FuelMax, (CreditKm * ModCons[Model] * 250 Div 10000 + 4) * 1000000);
  FuelUsed := 0;
  CrashT := 0; CrashCool := 0; CrackT := 0; HornT := 0; OverReason := 0; OverT := 0; StartT := 0;
  PolDone := 0; PolChase := 0; PolCar := -1; PolLost := 0; RadarOn := 0; SirenVol := 0; GravelVol := 0;
  AiPass := 0;
  ForceAll := 1;
End;

Procedure NewTest(Go : Boolean);
Begin
  Seed := Seed Xor (NowMs * 31);
  ResetCar;
  InitTraffic;
  Paused := 0;
  If Go Then
  Begin
    State := S_DRIVE;
    If TestMode = 0 Then
    Begin
      Banner := 'BONNE ROUTE !'; Banner2 := ModName[Model] + ' - ' + IStr(CreditKm) + ' km d''essai';
      BannerT := 60; BannerC := C_BANY;
    End;
  End
  Else State := S_TITLE;
End;

Procedure EndTest(Why : LongInt);
Begin
  If State = S_OVER Then Exit;
  State := S_OVER; OverReason := Why; OverT := 0;
  Throttle := 0;
  If TestMode = 0 Then
  Begin
    If Why = 1 Then Banner := 'PANNE S'#138'CHE' Else Banner := '';
    Banner2 := ''; BannerT := 60; BannerC := C_BANR;
  End;
  PolChase := 0;
  If PolCar >= 0 Then CarOn[PolCar] := 0;
  PolCar := -1;
End;

Procedure ReadInput; Forward;

{ un pas de jeu (40 ms) }
Procedure GameStep;
Var K, Kmh : LongInt;
Begin
  Inc(Tick);
  ReadInput;
  If State = S_TITLE Then
  Begin
    Throttle := 0; Brake := 1024; Steer := 0;
  End
  Else If (State = S_CAUGHT) Or (State = S_OVER) Then
  Begin
    Throttle := 0; Brake := 700; Steer := Steer * 8 Div 10;
    If (GearBox = BX_AUTO) Or (AutoAll <> 0) Then AutoGear;
  End
  Else If (GearBox = BX_AUTO) Or (AutoAll <> 0) Then AutoGear;
  CarStep;
  TrafficStep;
  PoliceStep;
  If State = S_DRIVE Then
  Begin
    CheckCollisions;
    CheckRoadside;
    TimeMs := TimeMs + 40;
    If CreditCm - DistCm <= 0 Then EndTest(0)
    Else If (FuelUl <= 0) And (Vmm < 300) Then EndTest(1);
  End
  Else If CrashCool > 0 Then Dec(CrashCool);
  If State = S_CAUGHT Then
  Begin
    Dec(StartT);
    If StartT <= 0 Then
    Begin
      State := S_DRIVE;
      PolChase := 0;
      If PolCar >= 0 Then CarOn[PolCar] := 0;
      PolCar := -1;
      If CreditCm - DistCm <= 0 Then EndTest(0);
    End;
  End;
  If State = S_OVER Then
  Begin
    Inc(OverT);
    { demonstration : un autre essai avec la voiture suivante }
    If (AutoAll <> 0) And (OverT > 200) Then
    Begin
      SetModel((Model + 1) Mod NModel);
      NewTest(True);
    End;
  End;
  { affichage : aiguilles et volant avec un peu d'inertie }
  RpmDisp := RpmDisp + (Rpm - RpmDisp) * 6 Div 10;
  Kmh := Vmm * 36 Div 10000;
  SpdDisp := SpdDisp + (Kmh - SpdDisp + 1) Div 2;
  SteerDisp := SteerDisp + (Steer - SteerDisp) Div 2;
  If BannerT > 0 Then Dec(BannerT);
  If CrashT > 0 Then Dec(CrashT);
  If CrackT > 0 Then Dec(CrackT);
  If HornT > 0 Then Dec(HornT);
  If RumbleT > 0 Then
  Begin
    Dec(RumbleT);
    If RumbleT = 0 Then PadQuiet;
  End;
  For K := 0 To 4 Do If KeyT[K] > 0 Then Dec(KeyT[K]);
End;

{ ==================================================================== }
{ Commandes du joueur : clavier, manette, ou l'ordinateur               }
{ ==================================================================== }

Var
  PadUpPrev, PadDnPrev : LongInt;

Procedure PadPoll;
Var R, B, Nw, Ax, St, Rt, Lt : LongInt;
Begin
  PadActive := 0; PadSteer := 0; PadThr := 0; PadBrk := 0; PadHorn := 0;
  If (PadOk = 0) Or (PadUse = 0) Then Exit;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0);
  If (R = 0) And (GpSt[GS_CONN] = 1) Then
  Begin
    If PadConn = 0 Then PadPrev := GpSt[GS_BTN];
    PadConn := 1;
  End
  Else
  Begin
    { manette debranchee pendant l'essai : pause }
    If (PadConn <> 0) And (State = S_DRIVE) And (Paused = 0) And (AutoAll = 0) Then Paused := 1;
    PadConn := 0;
    Exit;
  End;
  B := GpSt[GS_BTN];
  Nw := B And Not PadPrev;
  PadPrev := B;
  Ax := GpSt[GS_LX];
  St := 0;
  If AbsI(Ax) > GP_DZ Then
  Begin
    If Ax > 0 Then St := (Ax - GP_DZ) * 1024 Div (32767 - GP_DZ) Else St := (Ax + GP_DZ) * 1024 Div (32768 - GP_DZ);
  End;
  If (B And GB_LEFT) <> 0 Then St := -1024;
  If (B And GB_RIGHT) <> 0 Then St := 1024;
  Rt := GpSt[GS_RT] * 4; Lt := GpSt[GS_LT] * 4;
  If (B And GB_A) <> 0 Then Rt := 1024;
  If (B And GB_B) <> 0 Then Lt := 1024;
  PadSteer := Clamp(St, -1024, 1024); PadThr := Clamp(Rt, 0, 1024); PadBrk := Clamp(Lt, 0, 1024);
  If GpSt[GS_RY] > 20000 Then PadHorn := 1;
  If (St <> 0) Or (Rt > 40) Or (Lt > 40) Then PadActive := 1;
  If (Nw And (GB_RB Or GB_Y)) <> 0 Then ShiftUp;
  If (Nw And (GB_LB Or GB_X)) <> 0 Then ShiftDown;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    If State = S_TITLE Then NewTest(True)
    Else If State = S_OVER Then NewTest(True)
    Else Paused := 1 - Paused;
  End;
  If (Nw And GB_VIEW) <> 0 Then NewTest(True);
  If ((Nw And GB_A) <> 0) And ((State = S_TITLE) Or ((State = S_OVER) And (OverT > 25))) Then NewTest(True);
End;

Procedure ReadInput;
Var Ts : LongInt;
Begin
  If AutoAll <> 0 Then
  Begin
    AutoDrive;
    Exit;
  End;
  { direction au clavier : le volant tourne progressivement }
  Ts := 0;
  If KeyT[0] > 0 Then Ts := -1024;
  If KeyT[1] > 0 Then Ts := 1024;
  If PadActive <> 0 Then Ts := PadSteer;
  If Ts > Steer Then Steer := MinI(Ts, Steer + 150)
  Else If Ts < Steer Then Steer := MaxI(Ts, Steer - 150);
  If KeyT[2] > 0 Then Throttle := MinI(1024, Throttle + 300) Else Throttle := 0;
  If KeyT[3] > 0 Then Brake := 1024 Else Brake := 0;
  If PadActive <> 0 Then
  Begin
    Throttle := MaxI(Throttle, PadThr);
    Brake := MaxI(Brake, PadBrk);
  End;
  If (KeyT[4] > 0) Or (PadHorn <> 0) Then HornT := 3;
End;

{ ==================================================================== }
{ Fenetre : recopie de l'image, barre d'etat                            }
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

Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  P[0] := X1; P[1] := CH - 1 - Y2; P[2] := X2 + 1; P[3] := CH - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ recopie de la vue et des morceaux du tableau de bord qui ont change }
Procedure Present(H : LongInt);
Begin
  BlitRect(H, 0, 0, BW - 1, SB);
  If (ForceAll <> 0) Then BlitRect(H, 0, SB + 1, BW - 1, BH - 1)
  Else
  Begin
    If (DirtyGauges And 1) <> 0 Then BlitRect(H, TCX - GR - 7, TCY - GR - 7, TCX + GR + 7, TCY + GR + 7);
    If (DirtyGauges And 2) <> 0 Then BlitRect(H, SCX - GR - 7, SCY - GR - 7, SCX + GR + 7, SCY + GR + 7);
    If DirtyLcd <> 0 Then BlitRect(H, GX1 - 3, SB + 1, KX2 + 3, KY2 + 3);
    If DirtyLever <> 0 Then BlitRect(H, LVX - 22, LVY - 22, LVX + 22, LVY + 34);
    If DirtyWheel <> 0 Then BlitRect(H, WCX - WR1 - 1, WCY - WR1 - 1, WCX + WR1 + 1, BH - 1);
  End;
  DirtyGauges := 0; DirtyLcd := 0; DirtyLever := 0; DirtyWheel := 0; ForceAll := 0;
End;

Function GearBoxName : String;
Begin
  If GearBox = BX_AUTO Then GearBoxName := 'automatique' Else GearBoxName := 'manuelle';
End;

Procedure SetMsg;
Begin
  If Paused <> 0 Then Msg := 'Pause - P : reprendre'
  Else If State = S_TITLE Then Msg := 'Entr'#130'e : commencer l''essai   F3 : choisir la voiture   F1 : commandes'
  Else If State = S_OVER Then Msg := 'Essai termin'#130' - Entr'#130'e : nouvel essai   F3 : autre voiture'
  Else If AutoAll <> 0 Then Msg := 'D'#130'monstration : l''ordinateur conduit la ' + ModName[Model] + ' - '#144'chap : arr'#136'ter'
  Else Msg := ModName[Model] + ', bo'#140'te ' + GearBoxName + ' - accidents : ' + IStr(Accidents) +
              ' - contraventions : ' + IStr(Tickets);
End;

Procedure DrawStatus;
Begin
  FBar(0, BH, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, BH + 2, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, BH + 4, Copy(Msg, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  ComposeFrame;
  ForceAll := 1;
  Present(Hps);
  SetMsg;
  DrawStatus;
  LastMsg := Msg;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ le jeu avance au temps reel (un pas = 40 ms), jusqu'a 4 pas de
  rattrapage ; suspendu quand un menu ou une boite est ouverte ou que la
  fenetre n'est pas active }
Procedure TimerTick;
Var K, Now, Steps, N, Cap, Hidden : LongInt;
Begin
  If (InDlg > 0) Or (Client = 0) Or (Modal <> 0) Then Exit;
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  Hidden := Ord((MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Or (WinQueryActiveWindow(HWND_DESKTOP) <> Frame));
  If (Hidden <> 0) And (AutoAll = 0) Then
  Begin
    WasActive := 0;
    LastMs := NowMs;
    PadQuiet;
    For K := 0 To 4 Do KeyT[K] := 0;
    Exit;
  End
  Else If WasActive = 0 Then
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
  Steps := AccMs Div 40;
  AccMs := AccMs Mod 40;
  If Steps > 4 Then Steps := 4;
  If Paused <> 0 Then Steps := 0;
  For N := 1 To Steps Do GameStep;
  If Steps > 0 Then SndPump;
  If Steps = 0 Then Exit;
  ComposeFrame;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  Present(Hps);
  SetMsg;
  If Msg <> LastMsg Then
  Begin
    LastMsg := Msg;
    DrawStatus;
  End;
  Dummy := WinReleasePS(Hps);
  { cadence (parametre /BENCH) }
  Inc(FpsN);
  If FpsT0 = 0 Then FpsT0 := Now;
  If Now - FpsT0 >= 5000 Then
  Begin
    If BenchOn <> 0 Then Log('VOITURE /BENCH : ' + IStr(FpsN * 10000 Div (Now - FpsT0) Div 10) + ',' +
                             IStr(FpsN * 10000 Div (Now - FpsT0) Mod 10) + ' images/s, ' + IStr(Vmm * 36 Div 10000) + ' km/h, reste ' + DStr((CreditCm - DistCm + 9999) Div 10000) + ' km, son ' + IStr(Fed) + ' echantillons');
    FpsN := 0; FpsT0 := Now;
  End;
End;

{ ==================================================================== }
{ Boites de message, aide                                               }
{ ==================================================================== }

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
  LastMs := NowMs;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
  LastMs := NowMs;
End;

Procedure ShowKeys;
Begin
  LClr;
  LLine('Fl'#138'ches gauche et droite : tourner le volant');
  LLine('Fl'#138'che haut : acc'#130'l'#130'rer     Fl'#138'che bas : freiner');
  LLine('A ou Maj : monter un rapport');
  LLine('Z ou Ctrl : descendre un rapport');
  LLine('K : klaxon');
  LLine('P, Pause ou '#144'chap : pause');
  LLine('Entr'#130'e : commencer l''essai');
  LLine('F2 : nouvel essai     F3 : choisir la voiture');
  LLine('');
  LLine('Manette : stick gauche ou croix (direction), g'#131'chette droite');
  LLine('ou A (acc'#130'l'#130'rer), g'#131'chette gauche ou B (freiner), RB ou Y');
  LLine('(monter), LB ou X (descendre), Menu (pause), stick droit');
  LAdd('vers le haut (klaxon).');
  Dummy := LMsgBox('Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure ShowRules;
Begin
  LClr;
  LLine('Prenez le volant d''une des six voitures de la salle');
  LLine('d''exposition, sur une route de montagne '#133' deux voies.');
  LLine('');
  LLine('L''essai a un cr'#130'dit en kilom'#138'tres (menu Options) qui');
  LLine('diminue avec la distance. Quand il arrive '#133' 0, l''essai');
  LLine('est termin'#130' et le bilan s''affiche. Le r'#130'servoir n''est');
  LLine('pas plein : surveillez la jauge d''essence.');
  LLine('');
  LLine('Roulez '#133' droite : on vous croise sur la voie de gauche.');
  LLine('Un choc ralentit ou arr'#136'te la voiture (un accident).');
  LLine('Hors de la route, l''herbe freine ; arbres, poteaux et');
  LLine('maisons arr'#136'tent net.');
  LLine('');
  LLine('Police : '#133' plus de 130 km/h devant un radar (voyant');
  LLine('RADAR), elle vous poursuit. Rattrap'#130' : 1 km d''essai');
  LLine('en moins. Semez-la sur 1,2 km.');
  LLine('');
  LLine('Bo'#140'te manuelle : passez le rapport sup'#130'rieur avant la');
  LAdd('zone rouge (A ou Maj) ; le r'#130'gime chute alors.');
  Dummy := LMsgBox('R'#138'gles', MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  LClr;
  LLine('Test de conduite');
  LLine('Simulateur de conduite automobile pour OS2-Zero.');
  LLine('');
  LLine('Six voitures imaginaires, une route de 24 km, la');
  LLine('circulation, la police, le r'#130'troviseur et le tableau');
  LLine('de bord propre '#133' chaque mod'#138'le. Rendu pseudo-3D');
  LLine('logiciel, sons par MDM.DLL, manette par GAMEPAD.DLL.');
  LLine('');
  LAdd('Sylvain Maltais - www.gladir.com/os2-0');
  Dummy := LMsgBox('A propos de Test de conduite', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Salle d'exposition (boite de dialogue)                                }
{ ==================================================================== }

Var
  DlgFrm, DlgWnd, DlgRes, DlgW, DlgH : LongInt;
  DlgDone : Boolean;

Procedure DOut(H, X, Y : LongInt; S : String);
Var Rc : Array[0..3] Of LongInt;
Begin
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := DlgH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := DlgH - Y;
  Dummy := WinDrawText(H, Length(S), LongInt(@TxtBuf), LongInt(@Rc), CLR_BLACK, CLR_PALEGRAY, 0);
End;

Procedure DFill(H, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := DlgH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := DlgH - Y1;
  Dummy := WinFillRect(H, LongInt(@Rc), C);
End;

Function ShowProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var P : Array[0..7] Of LongInt; Hp, M, Fl, Vk : LongInt;
Begin
  ShowProc := 0;
  Case Msg_ Of
    WM_PAINT :
      Begin
        Hp := WinBeginPaint(H, 0, 0);
        DFill(Hp, 0, 0, DlgW - 1, DlgH - 1, CLR_PALEGRAY);
        { image (cadre en creux) }
        DFill(Hp, 10, 8, 12 + SHW, 8, CLR_DARKGRAY); DFill(Hp, 10, 8, 10, 10 + SHH, CLR_DARKGRAY);
        DFill(Hp, 10, 11 + SHH, 12 + SHW, 11 + SHH, CLR_WHITE); DFill(Hp, 12 + SHW, 8, 12 + SHW, 11 + SHH, CLR_WHITE);
        Move(Bmi, BmiS, SizeOf(Bmi));
        WrL(LongInt(@BmiS) + 4, SHW); WrL(LongInt(@BmiS) + 8, SHH);
        P[0] := 11; P[1] := DlgH - 10 - SHH; P[2] := 11 + SHW; P[3] := DlgH - 10;
        P[4] := 0; P[5] := 0; P[6] := SHW; P[7] := SHH;
        Dummy := GpiDrawBits(Hp, LongInt(@ShowBuf), LongInt(@BmiS), 4, LongInt(@P), $CC, 0);
        M := ShowModel;
        DOut(Hp, 14, 186, 'Moteur : ' + ModEngine[M]);
        DOut(Hp, 264, 186, 'Masse : ' + NStr(ModMass[M]) + ' kg');
        DOut(Hp, 14, 204, 'Puissance : ' + IStr(ModPower[M]) + ' ch ' + #133 + ' ' + IStr(ModPRpm[M]));
        DOut(Hp, 264, 204, 'Bo'#140'te : ' + IStr(ModGears[M]) + ' rapports');
        DOut(Hp, 14, 222, 'Couple : ' + IStr(ModTorque[M]) + ' N.m ' + #133 + ' ' + IStr(ModTRpm[M]));
        DOut(Hp, 264, 222, 'R'#130'gime maximal : ' + IStr(ModMaxRpm[M]) + ' tr/min');
        DOut(Hp, 14, 240, 'Vitesse de pointe : ' + IStr(ModTop[M]) + ' km/h');
        DOut(Hp, 264, 240, '0 ' + #133 + ' 100 km/h : ' + DStr(Acc100[M]) + ' s');
        DOut(Hp, 14, 258, 'R'#130'servoir : ' + IStr(ModTank[M]) + ' l');
        DOut(Hp, 264, 258, 'Tableau de bord : ' + ModTrimName[M]);
        DFill(Hp, 8, 282, DlgW - 9, 282, CLR_DARKGRAY); DFill(Hp, 8, 283, DlgW - 9, 283, CLR_WHITE);
        Dummy := WinEndPaint(Hp);
      End;
    WM_ERASEBACKGROUND : ShowProc := 0;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_OK : Begin DlgRes := 1; DlgDone := True; End;
        ID_CANCEL : Begin DlgRes := 2; DlgDone := True; End;
        ID_PREV :
          Begin
            DrawShowroom((ShowModel + NModel - 1) Mod NModel);
            Dummy := WinInvalidateRect(H, 0, 0);
          End;
        ID_NEXT :
          Begin
            DrawShowroom((ShowModel + 1) Mod NModel);
            Dummy := WinInvalidateRect(H, 0, 0);
          End;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        ShowProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then ShowProc := WinDefWindowProc(H, Msg_, Mp1, Mp2)
        Else If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then
        Begin
          DlgRes := 1; DlgDone := True;
        End
        Else If Vk = VK_ESC Then
        Begin
          DlgRes := 2; DlgDone := True;
        End
        Else If Vk = VK_LEFT Then Dummy := WinPostMsg(H, WM_COMMAND, ID_PREV, 0)
        Else If Vk = VK_RIGHT Then Dummy := WinPostMsg(H, WM_COMMAND, ID_NEXT, 0)
        Else ShowProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        DlgRes := 2; DlgDone := True;
      End;
  Else
    ShowProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

Function DMake(T : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  DMake := WinCreateWindow(DlgWnd, WC_BUTTON, Z(T), WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgWnd, HWND_TOP,
                           Id, 0, 0);
End;

{ choix de la voiture : rend vrai si une voiture a ete choisie }
Function ChooseCar : Boolean;
Var Rc : Array[0..3] Of LongInt; Fl, Fw, Fh, Q : LongInt;
Begin
  ChooseCar := False;
  DlgW := 520; DlgH := 340; DlgDone := False; DlgRes := 2;
  DrawShowroom(Model);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0;
  DlgFrm := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z2('VoitShow'), Z('Salle d''exposition'), 0, 0, 0,
                               LongInt(@DlgWnd));
  If DlgFrm = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := DlgW; Rc[3] := DlgH;
  Dummy := WinCalcFrameRect(DlgFrm, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := DMake('< ~Pr'#130'c'#130'dente', BS_PUSHBUTTON Or WS_TABSTOP, 12, DlgH - 38, 120, 28, ID_PREV);
  Dummy := DMake('~Suivante >', BS_PUSHBUTTON Or WS_TABSTOP, 140, DlgH - 38, 120, 28, ID_NEXT);
  Dummy := DMake('OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, DlgW - 196, DlgH - 38, 88, 28, ID_OK);
  Dummy := DMake('Annuler', BS_PUSHBUTTON Or WS_TABSTOP, DlgW - 100, DlgH - 38, 88, 28, ID_CANCEL);
  Dummy := WinSetWindowPos(DlgFrm, HWND_TOP, MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Modal := 1;
  PadQuiet;
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgWnd);
  Q := 0;
  While Not DlgDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
    Begin
      Q := 1;
      Break;
    End;
    Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  End;
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinDestroyWindow(DlgFrm);
  DlgFrm := 0; DlgWnd := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Modal := 0;
  LastMs := NowMs;
  If Q <> 0 Then Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
  If DlgRes = 1 Then
  Begin
    ChooseCar := True;
    SetModel(ShowModel);
  End;
  ForceAll := 1;
End;

{ ==================================================================== }
{ Menus et commandes                                                    }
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

Procedure BuildMenu;
Var Dis : LongInt;
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvel essai' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_CAR, '~Choisir la voiture...' + Chr(9) + 'F3');
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause' + Chr(9) + 'P');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_MANUAL, 'Bo'#140'te ~manuelle');
  MItem(MIS_TEXT, 0, CM_AUTO, 'Bo'#140'te ~automatique');
  MSep;
  MItem(MIS_TEXT, 0, CM_TR0, 'Circulation ~faible');
  MItem(MIS_TEXT, 0, CM_TR1, 'Circulation ~normale');
  MItem(MIS_TEXT, 0, CM_TR2, 'Circulation ~dense');
  MItem(MIS_TEXT, 0, CM_POLICE, 'P~olice et radars');
  MSep;
  MItem(MIS_TEXT, 0, CM_KM10, 'Essai de ~10 km');
  MItem(MIS_TEXT, 0, CM_KM20, 'Essai de ~20 km');
  MItem(MIS_TEXT, 0, CM_KM40, 'Essai de ~40 km');
  MSep;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PAD, 'Ma~nette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D'#130'mons~tration');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_RULES, '~R'#138'gles');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Test de conduite');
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
Begin
  SetMark(CM_MANUAL, GearBox = BX_MANUAL); SetMark(CM_AUTO, GearBox = BX_AUTO);
  SetMark(CM_TR0, Traffic = 0); SetMark(CM_TR1, Traffic = 1); SetMark(CM_TR2, Traffic = 2);
  SetMark(CM_POLICE, PoliceOn <> 0);
  SetMark(CM_KM10, CreditKm = 10); SetMark(CM_KM20, CreditKm = 20); SetMark(CM_KM40, CreditKm = 40);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_PAD, (PadOk <> 0) And (PadUse <> 0));
  SetMark(CM_PADVIB, (PadOk <> 0) And (PadVib <> 0)); SetMark(CM_DEMO, AutoAll <> 0);
End;

Function Running : Boolean;
Begin
  Running := ((State = S_DRIVE) Or (State = S_CAUGHT)) And (AutoAll = 0) And (DistCm > 0);
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW :
      If (Not Running) Or (Ask('Abandonner l''essai en cours et recommencer ?', 'Nouvel essai',
                               MB_YESNO Or MB_QUERY) = MBID_YES) Then
      Begin
        AutoAll := 0;
        NewTest(True);
      End;
    CM_CAR :
      If (Not Running) Or (Ask('Abandonner l''essai en cours pour changer de voiture ?', 'Choisir la voiture',
                               MB_YESNO Or MB_QUERY) = MBID_YES) Then
        If ChooseCar Then
        Begin
          AutoAll := 0;
          NewTest(False);
        End;
    CM_PAUSE : If (State <> S_TITLE) And (State <> S_OVER) Then Paused := 1 - Paused;
    CM_QUIT : Dummy := WinPostMsg(Frame, WM_CLOSE, 0, 0);
    CM_MANUAL : GearBox := BX_MANUAL;
    CM_AUTO : GearBox := BX_AUTO;
    CM_TR0, CM_TR1, CM_TR2 :
      Begin
        Traffic := Id - CM_TR0;
        InitTraffic;
      End;
    CM_POLICE : PoliceOn := 1 - PoliceOn;
    CM_KM10, CM_KM20, CM_KM40 :
      If (Not Running) Or (Ask('Le cr'#130'dit d''essai change au prochain essai. Recommencer maintenant ?',
                               'Cr'#130'dit d''essai', MB_YESNO Or MB_QUERY) = MBID_YES) Then
      Begin
        Case Id Of
          CM_KM10 : CreditKm := 10;
          CM_KM40 : CreditKm := 40;
        Else
          CreditKm := 20;
        End;
        NewTest(State <> S_TITLE);
      End;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        If SoundOn <> 0 Then SndStart Else SndStop;
      End;
    CM_PAD : PadUse := 1 - PadUse;
    CM_PADVIB : PadVib := 1 - PadVib;
    CM_DEMO :
      Begin
        AutoAll := 1 - AutoAll;
        If AutoAll <> 0 Then NewTest(True) Else NewTest(False);
      End;
    CM_KEYS : ShowKeys;
    CM_RULES : ShowRules;
    CM_ABOUT : ShowAbout;
  End;
  SetMarks;
  ForceAll := 1;
  Redraw;
End;

Procedure KeyEnter;
Begin
  If State = S_TITLE Then NewTest(True)
  Else If (State = S_OVER) And (OverT > 10) Then NewTest(True);
End;

{ une touche enfoncee reste active jusqu'a son relachement (KC_KEYUP) :
  le clavier ne repete que la derniere touche, et on tient souvent la
  fleche du haut en tournant. Par securite (relachement perdu), elle
  s'eteint d'elle-meme apres 3 s sans repetition. }
Const
  KeyHold = 75;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    { touche relachee : la commande s'arrete tout de suite }
    KeyChar := False;
    If (Fl And KC_VIRTUALKEY) <> 0 Then
      Case Vk Of
        VK_LEFT : KeyT[0] := 0;
        VK_RIGHT : KeyT[1] := 0;
        VK_UP : KeyT[2] := 0;
        VK_DOWN : KeyT[3] := 0;
      End;
    If (Fl And KC_CHAR) <> 0 Then
      If UpCase(Chr(Ch)) = 'K' Then KeyT[4] := 0;
    Exit;
  End;
  If AutoAll <> 0 Then
  Begin
    { demonstration : Echap ou Entree reprend la main }
    If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ESC) Or (Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
    Begin
      AutoAll := 0;
      NewTest(False);
      SetMarks;
      Exit;
    End;
  End;
  If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_SHIFT) Then
  Begin
    If GearBox = BX_MANUAL Then ShiftUp;
    Exit;
  End;
  If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_CTRL) Then
  Begin
    If GearBox = BX_MANUAL Then ShiftDown;
    Exit;
  End;
  If (Fl And KC_ALT) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_KEYS); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
      VK_F3 : Begin Command(CM_CAR); Exit; End;
      VK_PAUSE, VK_ESC : Begin Command(CM_PAUSE); Exit; End;
      VK_LEFT : Begin KeyT[0] := KeyHold; KeyT[1] := 0; Exit; End;
      VK_RIGHT : Begin KeyT[1] := KeyHold; KeyT[0] := 0; Exit; End;
      VK_UP : Begin KeyT[2] := KeyHold; Exit; End;
      VK_DOWN : Begin KeyT[3] := KeyHold; Exit; End;
      VK_NEWLINE, VK_ENTER : Begin KeyEnter; Exit; End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      'A' : If GearBox = BX_MANUAL Then ShiftUp;
      'Z', 'W' : If GearBox = BX_MANUAL Then ShiftDown;
      'K' : KeyT[4] := KeyHold;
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
    WM_ERASEBACKGROUND : MainProc := 0;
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
{ Simulation sans fenetre : performances et essais (/TEST)              }
{ ==================================================================== }

Var
  SvCurve, SvY : Array[0..NSeg] Of LongInt;
  TOk, TBad, TNum : LongInt;

{ route droite et plate (essais de la voiture seule) }
Procedure FlatTrack;
Var S : LongInt;
Begin
  For S := 0 To NSeg - 1 Do
  Begin
    SvCurve[S] := SegCurve[S]; SegCurve[S] := 0;
  End;
  For S := 0 To NSeg Do
  Begin
    SvY[S] := SegY[S]; SegY[S] := 0;
  End;
End;

Procedure RealTrack;
Var S : LongInt;
Begin
  For S := 0 To NSeg - 1 Do SegCurve[S] := SvCurve[S];
  For S := 0 To NSeg Do SegY[S] := SvY[S];
End;

{ voiture seule, a l'arret, sur la route }
Procedure SimReset(M : LongInt);
Var I : LongInt;
Begin
  Model := M;
  InitModel;
  ResetCar;
  For I := 0 To MaxCar - 1 Do CarOn[I] := 0;
  State := S_DRIVE; Paused := 0;
End;

{ un pas de la voiture seule (sans circulation ni collisions) }
Procedure SimStep;
Begin
  Inc(Tick);
  If GearBox = BX_AUTO Then AutoGear;
  CarStep;
  If State = S_DRIVE Then TimeMs := TimeMs + 40;
End;

{ 0 a 100 km/h a fond, boite automatique : dixiemes de seconde }
Function SimAccel(M : LongInt) : LongInt;
Var N, Gb, Sm : LongInt;
Begin
  Gb := GearBox; Sm := Model;
  GearBox := BX_AUTO;
  SimReset(M);
  Throttle := 1024; Brake := 0; Steer := 0;
  N := 0;
  While (Vmm < 27778) And (N < 1500) Do
  Begin
    SimStep;
    Inc(N);
  End;
  SimAccel := N * 4 Div 10;
  GearBox := Gb;
  Model := Sm;
  InitModel;
End;

Procedure ComputeAccel;
Var M : LongInt;
Begin
  FlatTrack;
  For M := 0 To NModel - 1 Do Acc100[M] := SimAccel(M);
  RealTrack;
End;

Procedure Bad(S : String);
Begin
  Inc(TBad);
  If TBad <= 10 Then Log('  erreur : ' + S);
End;

Procedure Verdict(S : String);
Begin
  Inc(TNum);
  If TBad = 0 Then
  Begin
    Inc(TOk);
    Log('TEST' + IStr(TNum) + ' OK ' + S);
  End
  Else Log('TEST' + IStr(TNum) + ' ECHEC ' + S + ' (' + IStr(TBad) + ' erreurs)');
  TBad := 0;
End;

{ somme de controle d'un rectangle de Fb }
Function Sum(X1, Y1, X2, Y2 : LongInt) : LongInt;
Var X, Y, S : LongInt;
Begin
  S := 0;
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do S := (S * 31 + Fb[(BH - 1 - Y) * BW + X] + 7) And $FFFFFF;
  Sum := S;
End;

Function FbAt(X, Y : LongInt) : LongInt;
Begin
  FbAt := Fb[(BH - 1 - Y) * BW + X];
End;

{ nombre de points de la couleur de carrosserie Col dans un rectangle }
Function BodyPix(X1, Y1, X2, Y2, Col : LongInt) : LongInt;
Var X, Y, N, C : LongInt;
Begin
  N := 0;
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
    Begin
      C := FbAt(X, Y);
      If (C >= P_BODY + Col * 3) And (C <= P_BODY + Col * 3 + 2) Then Inc(N);
    End;
  BodyPix := N;
End;

Procedure RunTests;
Var M, N, K, R1, R2, V, T, S, Mx, Ok, A, B, Off, D0, T0, Ms, I : LongInt; L : String;
Begin
  TOk := 0; TBad := 0; TNum := 0;
  Log('VOITURE /TEST : debut (' + IStr(NModel) + ' voitures, route de ' + IStr(NSeg * SEGL Div 100000) + ' km)');

  { 1. modeles }
  For M := 0 To NModel - 1 Do
  Begin
    Model := M;
    InitModel;
    If (ModGears[M] < 5) Or (ModGears[M] > 6) Then Bad(ModName[M] + ' : nombre de rapports');
    For K := 1 To ModGears[M] Do
    Begin
      If RpmK[K] <= 0 Then Bad(ModName[M] + ' : rapport ' + IStr(K));
      If (K > 1) And (ModRatio[M * 6 + K - 1] >= ModRatio[M * 6 + K - 2]) Then Bad(ModName[M] + ' : rapports non decroissants');
    End;
    If (KdMilli < 150) Or (KdMilli > 1500) Then Bad(ModName[M] + ' : resistance de l''air ' + IStr(KdMilli));
    If TqPeak > TrMax Then Bad(ModName[M] + ' : couple a la puissance maximale');
    Log('  ' + ModName[M] + ' : ' + IStr(ModPower[M]) + ' ch, ' + IStr(ModMass[M]) + ' kg, ' + IStr(ModGears[M]) +
        ' rapports, Cx.S x rho/2 = ' + IStr(KdMilli) + ' / 1000');
  End;
  Verdict('six modeles (rapports, couple, resistance de l''air)');

  { 2. acceleration 0 a 100 km/h }
  ComputeAccel;
  For M := 0 To NModel - 1 Do
  Begin
    Log('  ' + ModName[M] + ' : 0 a 100 km/h en ' + DStr(Acc100[M]) + ' s');
    If (Acc100[M] < 30) Or (Acc100[M] > 120) Then Bad(ModName[M] + ' : 0 a 100 km/h invraisemblable');
  End;
  If Acc100[0] <= Acc100[5] Then Bad('la Strada 2.0 devrait etre plus lente que la Condor V12');
  If Acc100[0] <= Acc100[4] Then Bad('la Strada 2.0 devrait etre plus lente que l''Aquila V10');
  Verdict('acceleration de 0 a 100 km/h (entre 3 et 12 s, dans l''ordre des puissances)');

  { 3. vitesse de pointe }
  FlatTrack;
  GearBox := BX_AUTO;
  For M := 0 To NModel - 1 Do
  Begin
    SimReset(M);
    Throttle := 1024;
    For N := 1 To 4500 Do SimStep;
    V := Vmm * 36 Div 10000;
    Log('  ' + ModName[M] + ' : ' + IStr(V) + ' km/h (annoncee ' + IStr(ModTop[M]) + '), ' + IStr(Gear) + 'e, ' +
        IStr(Rpm) + ' tr/min');
    If (V * 100 < ModTop[M] * 92) Or (V * 100 > ModTop[M] * 108) Then Bad(ModName[M] + ' : vitesse de pointe ' + IStr(V));
    If Gear <> ModGears[M] Then Bad(ModName[M] + ' : pas sur le dernier rapport');
  End;
  Verdict('vitesse de pointe (a 8 % pres, dernier rapport)');

  { 4. changement de rapport : le regime suit le rapport }
  GearBox := BX_MANUAL;
  For M := 0 To NModel - 1 Do
  Begin
    SimReset(M);
    Throttle := 1024;
    Mx := ModMaxRpm[M];
    While (Rpm < Mx * 85 Div 100) And (TimeMs < 30000) Do SimStep;
    ShiftUp; While ShiftT > 0 Do SimStep;
    While (Rpm < Mx * 85 Div 100) And (TimeMs < 60000) Do SimStep;
    { en 2e : monter en 3e }
    Throttle := 0;
    R1 := Rpm;
    ShiftUp;
    While ShiftT > 0 Do SimStep;
    SimStep;
    R2 := Rpm;
    A := R1 * ModRatio[M * 6 + 2] Div ModRatio[M * 6 + 1];
    If AbsI(R2 - A) * 100 > A * 6 Then Bad(ModName[M] + ' : 2e -> 3e ' + IStr(R1) + ' -> ' + IStr(R2) + ' (attendu ' + IStr(A) + ')');
    { redescendre en 2e : le regime remonte }
    R1 := Rpm;
    ShiftDown;
    While ShiftT > 0 Do SimStep;
    SimStep;
    R2 := Rpm;
    If R2 <= R1 Then Bad(ModName[M] + ' : le regime ne remonte pas en 2e');
    If M = 5 Then Log('  Condor V12 : 2e -> 3e ' + IStr(R1 * ModRatio[M * 6 + 1] Div ModRatio[M * 6 + 2]) + ' -> ' +
                      IStr(R1) + ' tr/min, 3e -> 2e ' + IStr(R1) + ' -> ' + IStr(R2) + ' tr/min');
    { retrogradation refusee a haute vitesse }
    Vmm := 50000; Gear := 4; ShiftT := 0;
    SimStep;
    ShiftDown; While ShiftT > 0 Do SimStep;
    ShiftDown; While ShiftT > 0 Do SimStep;
    ShiftDown; While ShiftT > 0 Do SimStep;
    If Gear < 2 Then Bad(ModName[M] + ' : retrogradation en 1re a 180 km/h acceptee');
    If Rpm > Mx + 200 Then Bad(ModName[M] + ' : regime ' + IStr(Rpm) + ' au-dela du maximum');
  End;
  Verdict('rapports : le regime chute au passage superieur et remonte en retrogradant');

  { 5. limiteur et boite automatique }
  For M := 0 To NModel - 1 Do
  Begin
    GearBox := BX_MANUAL;
    SimReset(M);
    Throttle := 1024;
    Mx := 0;
    For N := 1 To 250 Do
    Begin
      SimStep;
      If Rpm > Mx Then Mx := Rpm;
    End;
    If Gear <> 1 Then Bad(ModName[M] + ' : la boite manuelle a change de rapport seule');
    If Mx > ModMaxRpm[M] + 100 Then Bad(ModName[M] + ' : limiteur depasse (' + IStr(Mx) + ')');
    If Vmm * 36 Div 10000 > 130 Then Bad(ModName[M] + ' : trop vite en 1re');
    GearBox := BX_AUTO;
    SimReset(M);
    Throttle := 1024;
    Mx := 0;
    For N := 1 To 2500 Do
    Begin
      SimStep;
      If Rpm > Mx Then Mx := Rpm;
    End;
    If Gear <> ModGears[M] Then Bad(ModName[M] + ' : boite automatique en ' + IStr(Gear) + 'e');
    If Mx > ModMaxRpm[M] + 100 Then Bad(ModName[M] + ' : boite automatique au-dela du limiteur');
    { lever le pied : elle redescend }
    Throttle := 0; Brake := 1024;
    For N := 1 To 600 Do SimStep;
    If Gear > 2 Then Bad(ModName[M] + ' : la boite automatique ne redescend pas (' + IStr(Gear) + 'e)');
  End;
  Verdict('limiteur de regime, boite automatique (monte et redescend)');

  { 6. distance et credit d'essai }
  GearBox := BX_MANUAL;
  CreditKm := 20;
  SimReset(1);
  Gear := 5;
  For N := 1 To 900 Do
  Begin
    Vmm := 27778;
    SimStep;
  End;
  Log('  36 s a 100 km/h : ' + IStr(DistCm) + ' cm ; reste ' + DStr((CreditCm - DistCm + 9999) Div 10000) + ' km');
  If AbsI(DistCm - 100000) > 1000 Then Bad('distance ' + IStr(DistCm) + ' cm au lieu de 100 000');
  If AbsI((CreditCm - DistCm) - 1900000) > 1500 Then Bad('credit restant ' + IStr(CreditCm - DistCm));
  If DStr((CreditCm - DistCm + 9999) Div 10000) <> '19,1' Then Bad('affichage du credit');
  Verdict('distance parcourue et credit d''essai (1 km a 100 km/h en 36 s)');

  { 7. fin de l'essai et bilan }
  CreditKm := 10;
  SimReset(3);
  Gear := 5; T0 := 0;
  While (State = S_DRIVE) And (T0 < 20000) Do
  Begin
    Vmm := 55556;
    Inc(T0);
    SimStep;
    If CreditCm - DistCm <= 0 Then EndTest(0);
  End;
  Log('  essai de 10 km a 200 km/h : fin apres ' + IStr(TimeMs Div 1000) + ' s, ' + DStr(DistCm Div 10000) + ' km, ' +
      'vitesse maxi ' + IStr(MaxV * 36 Div 10000) + ' km/h');
  If State <> S_OVER Then Bad('l''essai ne se termine pas');
  If (DistCm < 1000000) Or (DistCm > 1006000) Then Bad('distance a la fin : ' + IStr(DistCm));
  If AbsI(TimeMs - 180000) > 1000 Then Bad('temps : ' + IStr(TimeMs));
  If MaxV < 55000 Then Bad('vitesse maximale');
  { apres la fin, la voiture s'arrete et rien n'est plus compte }
  D0 := DistCm;
  For N := 1 To 300 Do
  Begin
    Throttle := 0; Brake := 700;
    SimStep;
  End;
  If DistCm <> D0 Then Bad('distance comptee apres la fin');
  If Vmm > 0 Then Bad('la voiture ne s''arrete pas apres la fin');
  Verdict('fin de l''essai quand le credit est epuise, bilan (distance, temps, vitesse maxi)');
  RealTrack;

  { 8. collisions avec la circulation }
  CreditKm := 20;
  FlatTrack;
  SimReset(2);
  Gear := 4; Vmm := 41667;
  CarOn[0] := 1; CarK[0] := CK_SEDAN; CarCol[0] := 3; CarX[0] := RW Div 2; CarTX[0] := CarX[0]; CarV[0] := 15000; CarW[0] := CarV[0];
  CarZ[0] := PZ + 3000; CarHit[0] := 0;
  N := 0;
  While (Accidents = 0) And (N < 200) Do
  Begin
    Throttle := 1024; Brake := 0; Steer := 0;
    CarStep; TrafficStep; CheckCollisions;
    Inc(N);
  End;
  Log('  par l''arriere : choc apres ' + IStr(N * 40) + ' ms, vitesse apres ' + IStr(Vmm * 36 Div 10000) + ' km/h');
  If Accidents <> 1 Then Bad('choc par l''arriere non detecte');
  If Vmm > 15000 Then Bad('vitesse apres le choc par l''arriere : ' + IStr(Vmm));
  { choc frontal : une voiture en face dans notre voie }
  SimReset(2);
  Gear := 4; Vmm := 27778;
  CarOn[0] := 1; CarK[0] := CK_VAN; CarCol[0] := 0; CarX[0] := RW Div 2 - 20; CarTX[0] := CarX[0]; CarV[0] := -25000; CarW[0] := CarV[0];
  CarZ[0] := PZ + 4000; CarHit[0] := 0;
  N := 0;
  While (Accidents = 0) And (N < 200) Do
  Begin
    Throttle := 600; Brake := 0; Steer := 0;
    CarStep; TrafficStep; CheckCollisions;
    Inc(N);
  End;
  Log('  frontal : choc apres ' + IStr(N * 40) + ' ms, vitesse apres ' + IStr(Vmm * 36 Div 10000) + ' km/h');
  If Accidents <> 1 Then Bad('choc frontal non detecte');
  If Vmm <> 0 Then Bad('la voiture ne s''arrete pas au choc frontal');
  If CrackT = 0 Then Bad('pare-brise non fele');
  { une voiture dans l'autre voie : pas de choc }
  SimReset(2);
  Gear := 4; Vmm := 27778;
  CarOn[0] := 1; CarK[0] := CK_SEDAN; CarCol[0] := 0; CarX[0] := -(RW Div 2); CarTX[0] := CarX[0]; CarV[0] := -25000; CarW[0] := CarV[0];
  CarZ[0] := PZ + 4000; CarHit[0] := 0;
  For N := 1 To 200 Do
  Begin
    Throttle := 600; Brake := 0; Steer := 0;
    CarStep; TrafficStep; CheckCollisions;
  End;
  If Accidents <> 0 Then Bad('choc avec une voiture croisee dans l''autre voie');
  Verdict('collisions : par l''arriere, frontale (arret, pare-brise fele), croisement sans choc');

  { 9. sortie de route : un arbre }
  SimReset(0);
  S := SegOfZ(PZ) + 6;
  SegSp[S * 4 + 3] := SP_TREE; SegOf[S * 4 + 3] := RW + 600;
  PX := RW + 600; Gear := 2; Vmm := 22222;
  N := 0;
  While (Accidents = 0) And (N < 100) Do
  Begin
    Throttle := 500; Steer := 0;
    CarStep; CheckRoadside;
    Inc(N);
  End;
  If Accidents <> 1 Then Bad('arbre non touche');
  If Vmm <> 0 Then Bad('la voiture ne s''arrete pas contre l''arbre');
  If AbsI(PX) > RW Then Bad('la voiture n''est pas remise sur la route');
  SegSp[S * 4 + 3] := 0;
  { l'herbe freine }
  SimReset(0);
  PX := RW + 400; Gear := 3; Vmm := 30000;
  For N := 1 To 50 Do
  Begin
    Throttle := 0; Steer := 0;
    CarStep;
  End;
  If OffRoad = 0 Then Bad('hors de la route non detecte');
  V := Vmm;
  SimReset(0);
  Gear := 3; Vmm := 30000;
  For N := 1 To 50 Do
  Begin
    Throttle := 0; Steer := 0;
    CarStep;
  End;
  If V >= Vmm Then Bad('l''herbe ne freine pas (' + IStr(V) + ' contre ' + IStr(Vmm) + ')');
  Verdict('sortie de route : arbre (arret, remise sur la route), herbe qui freine');
  RealTrack;

  { 10. police : radar, poursuite, arrestation }
  FlatTrack;
  SimReset(4);
  PoliceOn := 1; NPol := 1; PolZ[0] := SegOfZ(PZ) + 30; PolDone := 0;
  Gear := 5; Vmm := 50000;
  R1 := 0; N := 0;
  While (PolChase = 0) And (N < 200) Do
  Begin
    Vmm := 50000;
    CarStep; PoliceStep;
    If RadarOn <> 0 Then R1 := 1;
    Inc(N);
  End;
  For N := 1 To 30 Do
  Begin
    Vmm := 50000;
    CarStep; PoliceStep;
  End;
  If State <> S_DRIVE Then Bad('arrete alors que la police est loin derriere');
  If R1 = 0 Then Bad('detecteur de radar eteint');
  If PolChase = 0 Then Bad('pas de poursuite a 180 km/h');
  N := 0;
  While (State = S_DRIVE) And (N < 3000) Do
  Begin
    Throttle := 0; Brake := 300;
    If Vmm < 14000 Then Brake := 0;
    CarStep; PoliceStep;
    Inc(N);
  End;
  Log('  poursuite : arrete apres ' + IStr(N * 40 Div 1000) + ' s, contraventions ' + IStr(Tickets) + ', credit ' +
      DStr(CreditCm Div 10000) + ' km');
  If State <> S_CAUGHT Then Bad('pas arrete par la police');
  If Tickets <> 1 Then Bad('contravention non comptee');
  If CreditCm <> 1900000 Then Bad('credit non diminue de 1 km');
  For N := 1 To 200 Do
  Begin
    Throttle := 0; Brake := 700;
    CarStep; PoliceStep;
    Dec(StartT);
    If (State = S_CAUGHT) And (StartT <= 0) Then
    Begin
      State := S_DRIVE; PolChase := 0;
      If PolCar >= 0 Then CarOn[PolCar] := 0;
      PolCar := -1;
    End;
  End;
  If State <> S_DRIVE Then Bad('l''essai ne reprend pas apres la contravention');
  { lentement devant le radar : rien }
  SimReset(4);
  PoliceOn := 1; NPol := 1; PolZ[0] := SegOfZ(PZ) + 30; PolDone := 0;
  Gear := 3; Vmm := 25000;
  For N := 1 To 150 Do
  Begin
    Vmm := 25000;
    CarStep; PoliceStep;
  End;
  If PolChase <> 0 Then Bad('poursuite a 90 km/h');
  Verdict('police : detecteur de radar, poursuite au-dela de 130 km/h, arrestation et contravention');
  PoliceOn := 1;
  RealTrack;

  { 11. essence }
  FlatTrack;
  GearBox := BX_AUTO;
  SimReset(5);
  K := FuelUl;
  Throttle := 1024;
  While (DistCm < 500000) And (TimeMs < 600000) Do SimStep;
  A := FuelUsed;
  Log('  Condor V12 a fond sur 5 km : ' + DStr(A Div 100000) + ' l (' + IStr(A Div 50000) + ' l/100 km), depart ' +
      DStr(K Div 100000) + ' l');
  If (A < 400000) Or (A > 4000000) Then Bad('consommation invraisemblable : ' + IStr(A) + ' ul');
  If FuelUl + A <> K Then Bad('jauge et consommation');
  SimReset(0);
  Throttle := 600; Gear := 2;
  T := 0;
  For N := 1 To 1500 Do
  Begin
    SimStep;
    T := T + 4;
  End;
  A := FuelUsed;
  Log('  Strada 2.0 a 1/2 sur 60 s : ' + DStr(A Div 100000) + ' l');
  { panne seche }
  SimReset(1);
  Throttle := 1024; FuelUl := 30000;
  N := 0;
  While (State = S_DRIVE) And (N < 5000) Do
  Begin
    SimStep;
    If (FuelUl <= 0) And (Vmm < 300) Then EndTest(1);
    Inc(N);
  End;
  If (State <> S_OVER) Or (OverReason <> 1) Then Bad('pas de panne seche');
  Verdict('essence : consommation selon la puissance, panne seche');
  GearBox := BX_MANUAL;
  RealTrack;

  { 12. rendu : vue, retroviseur, volant, cadrans }
  If FontH = 0 Then Log('  (police VGA absente : textes non dessines)');
  Ok := 0;
  For M := 0 To NModel - 1 Do
  Begin
    Model := M;
    InitModel;
    BuildCockpit;
  End;
  Model := 3; InitModel; BuildCockpit;
  FlatTrack;
  SimReset(3);
  Target(LongInt(@Fb), BW, BH);
  ComposeFrame;
  A := FbAt(440, 40);
  If (A < P_SKY) Or (A > P_HILL + 7) Then Bad('ciel : couleur ' + IStr(A));
  A := FbAt(288, 190);
  If (A < P_FOG) Or (A > P_FOG + 71) Then Bad('route : couleur ' + IStr(A));
  A := FbAt(288, 42);
  If (A < P_SKY) Or (A > P_FOG + 71) Then Bad('retroviseur : couleur ' + IStr(A));
  A := FbAt(20, 100);
  If (A < P_INT) Or (A > P_INT + 7) Then Bad('montant du pare-brise : couleur ' + IStr(A));
  For K := 12 To SB Do
  Begin
    A := FbAt(BW - 3, K);
    If ((A < P_INT) Or (A > P_INT + 7)) And (A <> P_BLACK) Then Bad('montant droit, rangee ' + IStr(K) + ' : couleur ' + IStr(A));
    A := FbAt(2, K);
    If ((A < P_INT) Or (A > P_INT + 7)) And (A <> P_BLACK) Then Bad('montant gauche, rangee ' + IStr(K) + ' : couleur ' + IStr(A));
  End;
  { une voiture derriere : dans le retroviseur, pas devant }
  CarOn[0] := 1; CarK[0] := CK_SEDAN; CarCol[0] := 6; CarX[0] := RW Div 2; CarV[0] := 20000; CarW[0] := CarV[0]; CarHit[0] := 0;
  CarZ[0] := (PZ - 2500 + TrackLen) Mod TrackLen;
  ComposeFrame;
  R1 := BodyPix(MX1, MY1, MX2, MY2, 6); R2 := BodyPix(0, 0, BW - 1, SB, 6) - R1;
  Log('  voiture violette 25 m derriere : ' + IStr(R1) + ' points dans le retroviseur, ' + IStr(R2) + ' ailleurs');
  If R1 < 20 Then Bad('voiture qui suit absente du retroviseur');
  If R2 > 0 Then Bad('voiture qui suit visible devant');
  { meme voiture devant : dans la vue, pas dans le retroviseur }
  CarZ[0] := (PZ + 2500) Mod TrackLen;
  ComposeFrame;
  R1 := BodyPix(MX1, MY1, MX2, MY2, 6); R2 := BodyPix(0, 0, BW - 1, SB, 6) - R1;
  Log('  voiture violette 25 m devant : ' + IStr(R2) + ' points dans la vue, ' + IStr(R1) + ' dans le retroviseur');
  If R2 < 100 Then Bad('voiture devant absente de la vue');
  If R1 > 0 Then Bad('voiture devant visible dans le retroviseur');
  { voiture derriere a droite : a droite dans le retroviseur (miroir) }
  CarZ[0] := (PZ - 2000 + TrackLen) Mod TrackLen; CarX[0] := PX + 330;
  ComposeFrame;
  R1 := BodyPix(MX1, MY1, MCX, MY2, 6); R2 := BodyPix(MCX + 1, MY1, MX2, MY2, 6);
  If R2 <= R1 Then Bad('retroviseur : voiture de droite pas a droite (' + IStr(R1) + '/' + IStr(R2) + ')');
  CarOn[0] := 0;
  { volant : il tourne }
  SteerDisp := 0; ForceAll := 1; ComposeFrame;
  A := Sum(WCX - WR1, WCY - WR1, WCX + WR1, BH - 1);
  SteerDisp := 700; ComposeFrame;
  B := Sum(WCX - WR1, WCY - WR1, WCX + WR1, BH - 1);
  SteerDisp := 0; ComposeFrame;
  If A = B Then Bad('le volant ne tourne pas');
  If Sum(WCX - WR1, WCY - WR1, WCX + WR1, BH - 1) <> A Then Bad('volant : retour au centre different');
  { repere du volant : a droite du centre quand on tourne a droite }
  SteerDisp := 300; ComposeFrame;
  R1 := 0; R2 := 0;
  For K := WCY - WR1 - 1 To BH - 1 Do
    For N := WCX - WR1 - 1 To WCX + WR1 + 1 Do
      If FbAt(N, K) = C_MARK Then
      Begin
        If N < WCX Then Inc(R1) Else Inc(R2);
      End;
  If R2 <= R1 Then Bad('volant tourne du mauvais cote');
  SteerDisp := 0;
  { aiguilles }
  RpmDisp := 1000; ComposeFrame;
  A := Sum(TCX - GR, TCY - GR, TCX + GR, TCY + GR);
  RpmDisp := 6000; ComposeFrame;
  B := Sum(TCX - GR, TCY - GR, TCX + GR, TCY + GR);
  If A = B Then Bad('l''aiguille du compte-tours ne bouge pas');
  SpdDisp := 0; ComposeFrame;
  A := Sum(SCX - GR, SCY - GR, SCX + GR, SCY + GR);
  SpdDisp := 180; ComposeFrame;
  B := Sum(SCX - GR, SCY - GR, SCX + GR, SCY + GR);
  If A = B Then Bad('l''aiguille de vitesse ne bouge pas');
  RealTrack;
  { 400 images sur la vraie route, avec la circulation dense }
  Traffic := 2;
  SimReset(5);
  InitTraffic;
  T0 := NowMs;
  For N := 1 To 400 Do
  Begin
    PZ := (PZ + 1700) Mod TrackLen;
    PX := ISin(N * 20) * RW Div 16384;
    Steer := ISin(N * 37) Div 16; SteerDisp := Steer; RpmDisp := 1000 + N * 15; SpdDisp := N Div 2;
    Gear := 1 + N Mod 5; FuelUl := FuelMax * (400 - N) Div 400;
    If N Mod 50 = 0 Then
    Begin
      CrackT := 10; CrackX := 200; CrackY := 100;
    End
    Else CrackT := 0;
    TrafficStep;
    ComposeFrame;
  End;
  Ms := NowMs - T0;
  Log('  400 images en ' + IStr(Ms) + ' ms (dessin seul, sans recopie : ' + IStr(Ms Div 400) + ' ms par image)');
  Traffic := 1;
  { bilan et salle d'exposition }
  State := S_OVER; ComposeFrame;
  For M := 0 To NModel - 1 Do DrawShowroom(M);
  K := 0;
  For N := 0 To SHW * SHH - 1 Do If (ShowBuf[N] >= P_BODY + 3 * 5) And (ShowBuf[N] <= P_BODY + 3 * 5 + 2) Then Inc(K);
  If K < 3000 Then Bad('salle d''exposition : carrosserie argent absente (' + IStr(K) + ')');
  CrackT := 0;
  Verdict('rendu : ciel, route, montants, retroviseur vers l''arriere (miroir), volant, aiguilles, 400 images');

  { 13. conduite par l'ordinateur sur la vraie route }
  GearBox := BX_AUTO; AutoAll := 1; PoliceOn := 0; Traffic := 1; CreditKm := 20;
  Model := 3; InitModel;
  NewTest(True);
  Off := 0; N := 0; AiNPass := 0; AiFol := 0; AiOnc := 0; AiCurv := 0; AiSlw := 0;
  While (DistCm < 600000) And (N < 15000) Do
  Begin
    GameStep;
    If OffRoad <> 0 Then Inc(Off);
    Inc(N);
  End;
  Log('  Vento GT conduite par l''ordinateur : ' + DStr(DistCm Div 10000) + ' km en ' + TStr(TimeMs Div 1000) +
      ', moyenne ' + IStr(DistCm Div 100 * 36 Div 10 Div MaxI(1, TimeMs Div 1000)) + ' km/h, maxi ' +
      IStr(MaxV * 36 Div 10000) + ' km/h, accidents ' + IStr(Accidents) + ', hors route ' + IStr(Off * 4 Div 100) + ' s');
  Log('  depassements ' + IStr(AiNPass) + ', derriere une voiture ' + IStr(AiFol * 4 Div 100) + ' s (en face ' + IStr(AiOnc * 4 Div 100) + ' s, virage ' + IStr(AiCurv * 4 Div 100) + ' s, lente ' + IStr(AiSlw * 4 Div 100) + ' s)');
  If DistCm < 600000 Then Bad('6 km non parcourus');
  If Accidents > 2 Then Bad('trop d''accidents : ' + IStr(Accidents));
  If Off * 100 > N * 3 Then Bad('trop souvent hors de la route');
  If DistCm Div 100 * 36 Div 10 Div MaxI(1, TimeMs Div 1000) < 70 Then Bad('trop lent');
  Verdict('conduite par l''ordinateur : 6 km sur la route avec la circulation');
  AutoAll := 0;

  Log('VOITURE /TEST : ' + IStr(TOk) + ' essais reussis sur ' + IStr(TNum));
  Log('FIN');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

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
{ Mesure du calcul (/BENCH:n) : resultats sur COM1                      }
{ ==================================================================== }
{ Sans fenetre ni attente : l'ordinateur conduit la Vento GT (boite
  automatique, circulation et police, graine fixe) pendant N pas de jeu ;
  chaque pas est suivi du dessin complet de l'image (vue avant, habitacle,
  retroviseur, tableau de bord). Le programme ecrit le temps de chaque
  partie et une empreinte des images : deux versions du programme
  doivent donner la meme empreinte. (/BENCH seul mesure la cadence dans
  la fenetre, recopie comprise.) }

Function HexL(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 7 DownTo 0 Do S := S + Hx[((V Shr (K * 4)) And 15) + 1];
  HexL := S;
End;

Function FbSum : LongInt;
Var I, S : LongInt; P : PLong;
Begin
  S := 0;
  P := @Fb;
  For I := 0 To SizeOf(Fb) Div 4 - 1 Do
  Begin
    S := S * 31 + P^;
    P := Pointer(LongInt(P) + 4);
  End;
  FbSum := S;
End;

Procedure RunBench(N : LongInt);
Var K, T, TAll, TSim, TFront, TCock, TMir, TDash, Sum : LongInt;
Begin
  TAll := NowMs;
  Log('VOITURE /BENCH:' + IStr(N) + ' : mesure du calcul (graine ' + IStr(Seed) + ')');
  If FontH = 0 Then Log('  (police VGA absente : textes non dessines)');
  T := NowMs;
  ComputeAccel;
  GearBox := BX_AUTO; AutoAll := 1; PoliceOn := 1; Traffic := 1; CreditKm := 40;
  SetModel(3);
  Target(LongInt(@Fb), BW, BH);
  ResetCar;
  InitTraffic;
  Paused := 0; State := S_DRIVE;
  Log('BENCH preparation : ' + IStr(NowMs - T) + ' ms');
  TSim := 0; TFront := 0; TCock := 0; TMir := 0; TDash := 0; Sum := 0;
  For K := 1 To N Do
  Begin
    T := NowMs;
    GameStep;
    TSim := TSim + NowMs - T;
    T := NowMs;
    FlashPh := (Tick Div 3) And 1;
    RenderFront;
    TFront := TFront + NowMs - T;
    T := NowMs;
    Overlay;
    TCock := TCock + NowMs - T;
    T := NowMs;
    RenderMirror;
    TMir := TMir + NowMs - T;
    T := NowMs;
    If CrackT > 0 Then DrawCrack;
    DrawBanners;
    DrawDash;
    TDash := TDash + NowMs - T;
    Sum := Sum * 7 + FbSum;
  End;
  Log('BENCH ' + IStr(N) + ' images : ' + IStr(TSim + TFront + TCock + TMir + TDash) + ' ms (simulation ' + IStr(TSim) +
      ', vue avant ' + IStr(TFront) + ', habitacle ' + IStr(TCock) + ', retroviseur ' + IStr(TMir) + ', tableau de bord ' +
      IStr(TDash) + ')');
  Log('BENCH ' + DStr(DistCm Div 10000) + ' km, ' + IStr(Vmm * 36 Div 10000) + ' km/h, accidents ' + IStr(Accidents) +
      ', contraventions ' + IStr(Tickets) + ', empreinte ' + HexL(Sum));
  Log('VOITURE /BENCH : total ' + IStr(NowMs - TAll) + ' ms');
End;

Var
  Flg, Sw, Sh, FrW, FrH, M, K, E, X, Y, BenchN : LongInt;
  SeedArg : Boolean;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  TrackSeed := 20261209;
  Msg := ''; LastMsg := '-'; Banner := ''; Banner2 := ''; BannerT := 0; BannerC := C_BANY; LastLcd := '';
  Tick := 0; Client := 0; Frame := 0; Model := 3; GearBox := BX_MANUAL; Traffic := 1; PoliceOn := 1; CreditKm := 20;
  SoundOn := 1; TestMode := 0; BenchOn := 0; AutoAll := 0; Modal := 0; Paused := 0; InDlg := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; FontH := 0;
  StreamOn := 0; Fed := 0; CrashPos := -1; ClunkPos := -1; EngPh := 0; EngPh2 := 0; EngF := 0; NzSeed := 99;
  NzHold := 0; SirT := 0; SirenVol := 0; GravelVol := 0; FnStream := 0; FnFeed := 0; FnStop := 0;
  GpMod := 0; PadOk := 0; PadUse := 0; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0; RumbleT := 0;
  PadActive := 0; PadSteer := 0; PadThr := 0; PadBrk := 0; PadHorn := 0;
  FpsN := 0; FpsT0 := 0; ForceAll := 1; LastWheelA := -9999; LastTachA := -9999; LastSpdA := -9999; LastGear := -1;
  LastFuel := -1; DirtyWheel := 0; DirtyGauges := 0; DirtyLcd := 0; DirtyLever := 0;
  PolCar := -1; NPol := 0; BenchN := 0; SeedArg := False;
  For K := 0 To 4 Do KeyT[K] := 0;
  For K := 0 To 255 Do Remap[K] := K;
  For K := 0 To MaxCar - 1 Do CarOn[K] := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then
    Begin
      Val(Copy(S, 7, 20), Seed, E);
      SeedArg := True;
    End;
    If (Length(S) > 9) And (Copy(S, 1, 9) = '/VOITURE:') Then
    Begin
      Val(Copy(S, 10, 20), M, E);
      If (E = 0) And (M >= 1) And (M <= NModel) Then Model := M - 1;
    End;
    If (Length(S) > 4) And (Copy(S, 1, 4) = '/KM:') Then
    Begin
      Val(Copy(S, 5, 20), M, E);
      If (E = 0) And (M >= 1) And (M <= 99) Then CreditKm := M;
    End;
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/BENCH' Then BenchOn := 1;
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/BENCH:') Then
    Begin
      Val(Copy(S, 8, 20), BenchN, E);
      If (E <> 0) Or (BenchN < 1) Then BenchN := 1000;
    End;
    If S = '/TEST' Then TestMode := 1;
  End;
  If (BenchN > 0) And Not SeedArg Then Seed := 12345;
  InitSin;
  InitSqrt;
  LoadFont;
  InitPal;
  InitDark;
  BuildTrack;
  BuildPanoramas;
  BuildSprites;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  If BenchN > 0 Then
  Begin
    SoundOn := 0;
    RunBench(BenchN);
    Halt(0);
  End;
  ComputeAccel;
  MakeSounds;
  MdmLoad;
  PadLoad;
  If PadOk <> 0 Then PadUse := 1;
  SetModel(Model);
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('VOITURE'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('VoitShow'), LongInt(@ShowProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('VOITURE'), Z2('Test de conduite'), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  FrW := Rc[2] - Rc[0]; FrH := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  X := (Sw - FrW) Div 2; Y := (Sh - FrH) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - FrH;
  If AutoAll <> 0 Then NewTest(True) Else NewTest(False);
  SetMarks;
  SndStart;
  LastMs := NowMs; AccMs := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 40);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinStopTimer(Hab, Client, 1);
  SndStop;
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := DllCall(FnClose, 0, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
