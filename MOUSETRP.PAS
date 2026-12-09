{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2025 (prototype), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: MOUSETRP - Trappe de souris, jeu de labyrinthe ou une
                souris mange le fromage et ferme des portes au nez des
                chats, pour le Presentation Manager d'OS2-Zero (dossier
                Jeux du bureau), d'apres le prototype MOUSETRP.PAS du
                depot 7iles.
}

Program MOUSETRP;

{$R-,S-,I-}

{ Compilation : OS2PC MOUSETRP.PAS   (produit MOUSETRP.EXE)

  Porte du prototype MOUSETRP.PAS du depot 7iles (Turbo Pascal et BGI,
  640 x 480) : une souris mange les miettes d'un labyrinthe de 28 x 20
  cases, ramasse cinq fromages places au hasard et echappe a trois chats
  en basculant des portes. Le jeu garde le labyrinthe du prototype, la
  place de depart de la souris et des chats, les huit portes, les points
  (miette 10, fromage 50), les trois vies, le message "LA SOURIS EST
  ATTRAPEE !" et l'ecran titre ou la souris traverse l'ecran.

  Ce qui etait faux ou incomplet dans le prototype, et corrige ici :
  - Le labyrinthe : sept rangees de la constante MAZE n'avaient que 26 ou
    27 caracteres au lieu de 28 (Turbo Pascal refuse la constante, et le
    mur de droite restait ouvert) : elles sont completees par des murs.
    Les espaces a l'interieur des blocs etaient des cases ou l'on pouvait
    marcher (Grid <> '#') : ce sont maintenant l'interieur des murs.
  - La troisieme porte etait dans un mur (21,5) : elle est placee au
    carrefour voisin (22,6).
  - Les portes : IsDoorClosed faisait de la case d'une porte un mur pour
    les chats, quelle que soit sa position (un chat ne passait jamais par
    une porte), et IsDoorBlocking ne regardait que les pas qui quittent la
    case de la porte (la souris entrait par une porte fermee en venant de
    l'autre cote). Une porte tourne maintenant sur son pivot (coin en bas
    a droite de sa case) : couchee, elle ferme le passage du bas ; debout,
    celui de droite. Elle arrete les chats et la souris dans les deux sens.
    Basculer une porte rapportait un point (on pouvait en accumuler sans
    fin en appuyant sur Espace) : ce point est retire.
  - Les collisions n'etaient verifiees que si la souris et un chat
    finissaient sur la meme case : ils pouvaient se croiser sans se
    toucher. Elles sont verifiees a chaque pas, sur la distance.
  - Il n'y avait ni fin de niveau ni fin de partie dans le jeu (le
    pointage s'ecrivait apres CloseGraph) : quand miettes et fromages sont
    tous manges, on passe au niveau suivant ; sans vie, la partie finit.
  - Les dessins : la souris etait un carre jaune et les chats des carres
    gris, a peine differents ; le pointage etait ecrit par-dessus la
    premiere rangee du labyrinthe. Les personnages sont maintenant des
    images dessinees point par point dans les tableaux SprRow (20 x 20
    points, deux pas de marche, de profil vers la gauche ou la droite,
    vus de dessus vers le haut ou le bas) et le pointage est dans un
    panneau a droite.
  - Un fromage pouvait tomber sur la case de depart de la souris ou d'un
    chat, et compter avec la miette de sa case : il remplace la miette et
    ne tombe ni sur un depart, ni sur un os.

  Ajouts qui completent le jeu, dans l'esprit du genre :
  - Les portes ont trois couleurs (rouges, jaunes, vertes) : une touche
    bascule toutes les portes d'une couleur, ou qu'elles soient. Espace
    bascule la porte la plus proche (a moins de trois cases), comme dans
    le prototype.
  - Deux os : la souris qui en mange un devient un chien pendant
    quelques secondes. Les chats prennent peur (ils bleuissent et fuient)
    et le chien peut les attraper : 200, 400, 800 puis 1 600 points ; un
    chat attrape retourne a sa place et y attend un moment. Le chien
    clignote quand l'effet va finir.
  - Dix niveaux, les pieces d'une maison (cuisine, cellier, cave...),
    avec chacune sa couleur de murs : les chats vont plus vite et
    poursuivent mieux la souris ; un quatrieme chat arrive au niveau 4 ;
    le chien dure moins longtemps. Niveau reussi : 1 000 points. Une vie
    de plus tous les 10 000 points. Apres le dixieme niveau, la partie
    est gagnee.
  - Record, statistiques et trophees par GAMERS.DLL.

  Les chats : a chaque case, un chat choisit une direction sans faire
  demi-tour (sauf cul-de-sac). Selon le niveau, son caractere et
  l'option Chats (calmes, normaux, feroces), il prend le plus souvent le
  chemin le plus court vers la souris (recherche en largeur dans le
  labyrinthe, portes comprises : une porte fermee l'oblige a faire le
  tour), sinon une direction au hasard (le prototype n'avait que le
  hasard). Quand la souris est un chien, ils prennent le chemin qui les
  eloigne le plus d'elle.

  Les dessins (tableaux SprRow, un caractere par point) : la souris est
  grise, avec de grandes oreilles rondes roses, un museau pointu, des
  moustaches et une longue queue fine ; elle est plus petite que les
  chats. Les chats ont des oreilles pointues, des yeux en amande verts,
  des moustaches et la queue relevee ; leurs couleurs sont donnees par le
  jeu : roux tigre, noir et blanc, blanc et roux, creme (siamois). Le
  chien est fauve, avec des oreilles tombantes, une truffe noire et un
  collier rouge.

  Fenetre de Presentation Manager a l'apparence d'OS/2 : menus Partie,
  Options, Manette et Aide ; labyrinthe de 28 x 20 cases de 18 points
  dans une image en memoire (seules les cases qui changent sont recopiees
  par GpiDrawBits) ; panneau gris a droite (pointage, record, niveau,
  vies, fromages, miettes, chien, portes et leurs touches) ; barre d'etat
  en bas. Le jeu est suspendu pendant qu'un menu est ouvert, qu'une boite
  de message est affichee ou qu'une autre fenetre est active.

  Clavier : fleches (la souris garde sa direction jusqu'au prochain mur
  et prend le virage demande des qu'il est possible), Espace (porte la
  plus proche), R ou 1 (portes rouges), J ou 2 (jaunes), V ou 3
  (vertes) ; sur un clavier francais, & e " (les chiffres sans Maj)
  marchent aussi. P ou Echap : pause ; F1 : regles ; F2 : nouvelle
  partie ; Entree : commencer.

  Manette de jeu (menu Manette) : GAMEPAD.DLL est chargee au demarrage
  par DosLoadModule et ses fonctions sont cherchees par nom (GpOpen,
  GpClose, GpCount, GpPoll, GpInfo, GpRumble, GpHostCount), puis appelees
  par DllCall. Sans la DLL ou sans manette branchee, le jeu se joue au
  clavier. Stick gauche ou croix : diriger la souris ; B (rouge) : portes
  rouges ; Y (jaune) : portes jaunes ; A (vert) : portes vertes ; X, LB
  ou RB : porte la plus proche ; Menu : pause (A ou Menu reprend) ;
  Affichage : nouvelle partie (confirmee par A). Vibrations : forte quand
  la souris est attrapee, moyenne pour un chat attrape ou un niveau
  reussi. Une manette debranchee pendant la partie la met en pause.

  GAMERS.DLL (statistiques du joueur) est chargee au demarrage par
  DosLoadModule (le jeu s'en passe si elle manque) : GmGameStart au debut
  d'une partie, GmGameEnd a la fin (gagnee, perdue ou abandonnee),
  GmAward pour le trophee, GmBestScore pour le record. Trophee : partie
  gagnee (dix niveaux) : or avec au plus une vie perdue, argent avec au
  plus trois, bronze sinon (un rang de moins avec les chats calmes) ;
  partie perdue apres le niveau 5 (chats normaux ou feroces) : bronze.

  Parametres : /SEED:n (hasard reproductible : places des fromages,
  choix des chats) ; /NIVEAU:n (commencer au niveau n) ; /AUTO
  (demonstration : l'ordinateur joue, en cherchant la miette la plus
  proche loin des chats, en fermant les portes devant eux et en
  chassant les chats quand il est chien) ; /NOSOUND ; /TEST (essais sans
  fenetre, resultats sur le port serie COM1 : labyrinthe, portes,
  deplacements, regles, chats, niveaux, dessins, demonstration,
  GAMERS.DLL). }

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
  VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21; VK_PAUSE = $0D;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_PAUSE = 102; CM_STATS = 103; CM_QUIT = 104;
  CM_SPD0 = 201; CM_SPD1 = 202; CM_SPD2 = 203; CM_CAT0 = 204; CM_CAT1 = 205; CM_CAT2 = 206; CM_SOUND = 207;
  CM_DEMO = 208;
  CM_RULES = 301; CM_KEYS = 302; CM_CAST = 303; CM_ABOUT = 304;
  CM_PADUSE = 401; CM_PADVIB = 402;
  CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState ; GB_LT et GB_RT sont les
    gachettes, rangees ici au-dessus des 16 boutons }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000; GB_LT = $10000; GB_RT = $20000;
  GP_DZ = 12000;

  { labyrinthe : 28 x 20 cases de 18 points ; panneau a droite }
  MW = 28; MH = 20; TS = 18; NCell = MW * MH;
  FW = MW * TS; FH = MH * TS;               { 504 x 360 }
  PX0 = FW + 8; PW = 100;                   { panneau : 100 x 360 }
  BW = PX0 + PW; BH = FH;                   { image : 612 x 360 }
  OX = 8; OY = 8;
  CWant = BW + 16; CHWant = FH + 16 + 22;   { zone client : 628 x 398 }
  SPR = 20; NSpr = 14;
  MaxCat = 4; NDoor = 8; NCheese = 5; NBone = 2; NLev = 10;

  { cases, objets, etats }
  T_FLOOR = 0; T_WALL = 1; T_INNER = 2;
  I_NONE = 0; I_CRUMB = 1; I_CHEESE = 2; I_BONE = 3;
  S_TITLE = 0; S_READY = 1; S_PLAY = 2; S_DEAD = 3; S_WON = 4; S_OVER = 5; S_END = 6;
  { images des personnages }
  SP_MSIDE = 0; SP_MTOP = 2; SP_CSIDE = 4; SP_CTOP = 6; SP_DSIDE = 8; SP_DTOP = 10; SP_CHEESE = 12; SP_BONE = 13;
  { vitesses (pas de jeu par case) }
  MouseLen = 6; DogStepLen = 5; ScaredLen = 12;

  { couleurs (palette de l'image en memoire) }
  C_FLOOR = 0; C_FLOOR2 = 1; C_WALL = 2; C_WALLHI = 3; C_WALLLO = 4; C_WALLIN = 5; C_CRUMB = 6; C_CRUMB2 = 7;
  C_OUT = 8; C_BLACK = 9; C_WHITE = 10; C_MG = 11; C_MGD = 12; C_MGL = 13; C_PINK = 14; C_PINKD = 15;
  C_DOG = 16; C_DOGD = 17; C_RED = 18; C_CHE = 19; C_CHED = 20; C_CHEH = 21; C_BONE = 22; C_BONED = 23;
  C_EYE = 24; C_CAT = 25; { 4 chats x 4 : fourrure, rayures, plastron, contour (25 a 40) }
  C_SCF = 41; C_SCS = 42; C_SCC = 43; C_SCW = 44;
  C_DOOR = 45; C_DOORD = 48; C_DOORL = 51; C_PIVOT = 54;
  C_PANEL = 55; C_PANELHI = 56; C_PANELLO = 57; C_TEXT = 58; C_LCD = 59; C_DIM = 60; C_SHADOW = 61;
  C_BAR = 62; C_BAR2 = 63; C_YEL = 64; C_GAUGE = 65; C_TBG = 66; C_TBG2 = 67; C_LCDT = 68; C_GREEN = 69;
  SndRate = 11025;

  DirX : Array[0..3] Of LongInt = (1, -1, 0, 0);
  DirY : Array[0..3] Of LongInt = (0, 0, 1, -1);

  { le labyrinthe du prototype (rangees completees a 28 caracteres) }
  Maze : Array[0..19] Of String[28] = (
    '############################',
    '#..........................#',
    '#.####.####.#####.####.#####',
    '#.#  #.#  #.#   #.#  #.# ###',
    '#.####.####.#####.####.#####',
    '#..........................#',
    '#.####.##.########.##.####.#',
    '#.#  #.##.#  ##  #.##.#  #.#',
    '#.####.##.########.##.####.#',
    '#..........................#',
    '#.####.####.#####.####.#####',
    '#.#  #.#  #.#   #.#  #.# ###',
    '#.####.####.#####.####.#####',
    '#..........................#',
    '#.##.####.########.####.##.#',
    '#.##.#  #.#  ##  #.#  #.##.#',
    '#.##.####.########.####.##.#',
    '#..........................#',
    '#.####.####.#####.####.#####',
    '############################');

  { portes (cases comptees a partir de 0 ; prototype + 1) et leur couleur :
    0 rouge, 1 jaune, 2 verte }
  DoorX0 : Array[0..NDoor - 1] Of LongInt = (6, 14, 21, 6, 14, 20, 6, 20);
  DoorY0 : Array[0..NDoor - 1] Of LongInt = (5, 5, 5, 9, 9, 9, 13, 13);
  DoorC0 : Array[0..NDoor - 1] Of LongInt = (0, 1, 2, 1, 0, 2, 1, 0);
  { depart des chats (le quatrieme arrive au niveau 4), des os }
  CatX0 : Array[0..MaxCat - 1] Of LongInt = (24, 24, 24, 24);
  CatY0 : Array[0..MaxCat - 1] Of LongInt = (1, 9, 17, 13);
  CatPers : Array[0..MaxCat - 1] Of LongInt = (15, 0, -10, 5);
  BoneX0 : Array[0..NBone - 1] Of LongInt = (1, 26);
  BoneY0 : Array[0..NBone - 1] Of LongInt = (17, 5);
  StartX = 1; StartY = 1;

  { les niveaux : pieces de la maison, couleur des murs, vitesse des chats }
  LevName : Array[0..NLev - 1] Of String[12] = (
    'La cuisine', 'Le cellier', 'La cave', 'Le salon', 'Le grenier',
    'La chambre', 'La buanderie', 'Le garage', 'La grange', 'Le moulin');
  LevWall : Array[0..NLev - 1] Of LongInt = (
    $2848C8, $7848B8, $20908C, $A06830, $3C8C3C, $A83838, $5868A0, $8C8C30, $4830A8, $A03888);
  LevCatLen : Array[0..NLev - 1] Of LongInt = (9, 9, 8, 8, 7, 7, 7, 6, 6, 6);

  { couleurs des chats : fourrure, rayures ou taches, plastron, contour }
  CatPal : Array[0..15] Of LongInt = (
    $F08C28, $B85A14, $FFDCAA, $101010,      { roux tigre }
    $1E1E22, $1E1E22, $F5F5F5, $545460,      { noir et blanc }
    $F5F5F0, $E68C32, $F5F5F0, $101010,      { blanc et roux }
    $EBDCBE, $6E4632, $EBDCBE, $101010);     { creme (siamois) }
  CatColName : Array[0..MaxCat - 1] Of String[14] = ('roux', 'noir et blanc', 'blanc et roux', 'siamois');

  { codes des points des images : '.' transparent, k contour, K noir,
    W blanc, G g L gris (souris), P p rose, F S C fourrure du chat,
    E oeil du chat, D d chien, R collier, Y y h fromage, B b os }
  CodeCh : String[21] = '.kKWGgLPpFSCEDdRYyhBb';

  { les images, 20 x 20 points, dessinees point par point : profil tourne
    vers la droite (retourne pour la gauche), vue de dessus tournee vers
    le haut (retournee pour le bas) ; deux pas de marche chacune }
  SprRow : Array[0..279] Of String[20] = (
    { 0 : souris de profil, pas 1 }
    '....................',
    '....................',
    '....................',
    '....................',
    '............kk......',
    '...........kggk.....',
    '..........kggPgk....',
    '.........kggPPPgk...',
    '.k.......kgPPPPgk...',
    'kpk......kkgPPgkkkWW',
    'pk....kkkGGkggGKGWk.',
    'pk...kGGGGGGGGGGGGkk',
    'pk..kGGGGGGGGGGGGGPP',
    'kpkkGGGGGGGGGGGGGGkk',
    '.kpppGLLLLLLLLGGkWW.',
    '..kkkkLLLLLLLLkk...W',
    '....kPPkkGGkPPk.....',
    '.....kk..kk.kk......',
    '....................',
    '....................',
    { 1 : souris de profil, pas 2 }
    '....................',
    '....................',
    '....................',
    '....................',
    '............kk......',
    '...........kggk.....',
    '..........kggPgk....',
    '.........kggPPPgk...',
    '.........kgPPPPgk...',
    '.........kkgPPgkkkWW',
    'k.....kkkGGkggGKGWk.',
    'pk...kGGGGGGGGGGGGkk',
    'pk..kGGGGGGGGGGGGGPP',
    'pk.kGGGGGGGGGGGGGGkk',
    'pkkkpGLLLLLLLLGGkWW.',
    'kpppkkLLLLLLLLkk...W',
    '.kkk..kPPGGPkkPk....',
    '.......kkkkk..k.....',
    '....................',
    '....................',
    { 2 : souris vue de dessus, pas 1 }
    '.........kk.........',
    '.....W..kPPk..W.....',
    '......WWkGGkWW......',
    '....kkkkkGGkkkkk....',
    '...kggggKGGKggggk...',
    '...kgPPPgGGgPPPgk...',
    '...kgPPPgGGgPPPgk...',
    '....kgggGGGGgggk....',
    '.....kkkGGGGkkk.....',
    '....kPkGGGGGGkk.....',
    '.....kkGGLLGGkPk....',
    '......kGGLLGGkk.....',
    '......kGLLLLGkk.....',
    '.....kkGLLLLGkPk....',
    '....kPkGGLLGGkk.....',
    '.....k.kGLLGk.......',
    '........kGGk........',
    '.........kpk........',
    '.........kpkk.......',
    '..........kppk......',
    { 3 : souris vue de dessus, pas 2 }
    '.........kk.........',
    '.....W..kPPk..W.....',
    '......WWkGGkWW......',
    '....kkkkkGGkkkkk....',
    '...kggggKGGKggggk...',
    '...kgPPPgGGgPPPgk...',
    '...kgPPPgGGgPPPgk...',
    '....kgggGGGGgggk....',
    '.....kkkGGGGkkk.....',
    '.....kkGGGGGGkPk....',
    '....kPkGGLLGGkk.....',
    '.....kkGGLLGGk......',
    '.....kkGLLLLGk......',
    '....kPkGLLLLGkk.....',
    '.....kkGGLLGGkPk....',
    '.......kGLLGk.k.....',
    '........kGGk........',
    '........kpk.........',
    '.......kkpk.........',
    '......kppk..........',
    { 4 : chat de profil, pas 1 }
    '.............k....k.',
    '............kFk..kFk',
    '..kk........kFk..kFk',
    '.kSSk.......kPFkkPFk',
    '.kFFk.......kPFkkPFk',
    '.kFFk.......kFFFFFFk',
    'kFFk........kFFFFFFk',
    'kFFk........kFFEKEFk',
    'kFFk..kkkkkkkFFFFFFP',
    'kFFkkkSFFSFFSFFFFCCW',
    '.kFFFFSFFSFFSFFFFCCW',
    '..kFFFSFFSFFSCCCkkk.',
    '..kFFFFFFFFFFCCCk...',
    '..kFFFFFFFFFFCCCk...',
    '...kFFFFFFFFFCCCk...',
    '...kFFkFFFFFFkFFk...',
    '...kFFkFFkkFFkFFk...',
    '...kFFkFFkkFFkFFk...',
    '...kCCkCCkkCCkCCk...',
    '....kk.kk..kk.kk....',
    { 5 : chat de profil, pas 2 }
    '.............k....k.',
    '............kFk..kFk',
    'kk..........kFk..kFk',
    'SSk.........kPFkkPFk',
    'FFk.........kPFkkPFk',
    'FFk.........kFFFFFFk',
    'FFk.........kFFFFFFk',
    'kFFk........kFFEKEFk',
    'kFFk..kkkkkkkFFFFFFP',
    '.kFFkkSFFSFFSFFFFCCW',
    '.kFFFFSFFSFFSFFFFCCW',
    '..kFFFSFFSFFSCCCkkk.',
    '..kFFFFFFFFFFCCCk...',
    '..kFFFFFFFFFFCCCk...',
    '..kFFFFFFFFFFCCCFk..',
    '..kFFkFFFFFFFFkFFk..',
    '..kFFkFFkkkkFFkFFk..',
    '..kFFkFFk..kFFkFFk..',
    '...kCCCk....kCCCk...',
    '....kkk......kkk....',
    { 6 : chat vu de dessus, pas 1 }
    '.....kFk....kFk.....',
    '.....kPFk..kFPk.....',
    '.....kPFkkkkFPk.....',
    '.....kFFFFFFFFk.....',
    '......kFFFFFFk......',
    '.....kFEKFFKEFk.....',
    '....WkFFFFFFFFkW....',
    '...W.kkFCPPCFk..W...',
    '....kFkFFCCFFk......',
    '....kFFSSFFSSFk.....',
    '.....kFFFFFFFFk.....',
    '.....kFFFFFFFFFk....',
    '.....kFSSFFSSFFk....',
    '.....kFFFFFFFFk.....',
    '....kFFFFFFFFFFk....',
    '....kFkSSFFSSkFk....',
    '.....k.kFFFFkkSk....',
    '........kkFkkFk.....',
    '..........kFFk......',
    '...........kk.......',
    { 7 : chat vu de dessus, pas 2 }
    '.....kFk....kFk.....',
    '.....kPFk..kFPk.....',
    '.....kPFkkkkFPk.....',
    '.....kFFFFFFFFk.....',
    '......kFFFFFFk......',
    '.....kFEKFFKEFk.....',
    '....WkFFFFFFFFkW....',
    '...W..kFCPPCFkk.W...',
    '......kFFCCFFkFk....',
    '.....kFSSFFSSFFk....',
    '.....kFFFFFFFFk.....',
    '....kFFFFFFFFFk.....',
    '....kFFSSFFSSFk.....',
    '....kFFFFFFFFFk.....',
    '....kFFFFFFFFFk.....',
    '.....kkSSFFSSkFk....',
    '....kSkkFFFFkkFk....',
    '.....kFkkFkk..k.....',
    '......kFFk..........',
    '.......kk...........',
    { 8 : chien de profil, pas 1 }
    '....................',
    '....................',
    '....................',
    '....................',
    '............kkkkk...',
    'kk.........kddDDDk..',
    'DDk........kddDKDDkk',
    'DDk........kddDDDDKK',
    'kDDk.kkkkkkRddDDDDDK',
    'kDDkkDDDDDRRddDDDDDk',
    '.kDDDdddddRRdDDkDDDk',
    '..kDDdddddDRDDDkkPPk',
    '.kDDDDDDDDDDDDDDkkk.',
    '..kDDDDDDDDDDDDk....',
    '..kDDDDDDDDDDDDDk...',
    '..kDDkDDDDDDDkDDk...',
    '..kDDkDDkkkDDkDDk...',
    '..kDDkDDk.kDDkDDk...',
    '..kddkddk.kddkddk...',
    '...kk.kk...kk.kk....',
    { 9 : chien de profil, pas 2 }
    '....................',
    '....................',
    '....................',
    '....................',
    '............kkkkk...',
    '...kk......kddDDDk..',
    '..kDDk.....kddDKDDkk',
    '.kDDk......kddDDDDKK',
    '.kDDkkkkkkkRddDDDDDK',
    '.kDDkDDDDDRRddDDDDDk',
    '.kDDDdddddRRdDDkDDDk',
    '..kDDdddddDRDDDkkPPk',
    '.kDDDDDDDDDDDDDDkkk.',
    '..kDDDDDDDDDDDDkk...',
    '.kDDDDDDDDDDDDkDDk..',
    '.kDDkkDDDDDDDkkDDk..',
    '.kDDkkDDkkkDDkkDDk..',
    '.kDDkkDDk.kDDkkDDk..',
    '..kddddk...kddddk...',
    '...kkkk.....kkkk....',
    { 10 : chien vu de dessus, pas 1 }
    '........kKKk........',
    '.......kDKKDk.......',
    '......kkDDDDkk......',
    '.....kdkDDDDkdk.....',
    '....kdkDKDDKDkdk....',
    '...kddkDDDDDDkddk...',
    '...kddkDDDDDDkddk...',
    '...kddkDDDDDDkddk...',
    '...kdkRRRRRRRRkdk...',
    '....kdDDDDDDDDkk....',
    '.....kDDDDDDDDk.....',
    '....kDDDDDDDDDdk....',
    '....kDDDDDDDDDDk....',
    '.....kDdddDDDDk.....',
    '.....kDdddDDDDdk....',
    '....kdDDDDDDDDk.....',
    '.....kkDDDDDDk......',
    '.......kkDkkk.......',
    '.........kDk........',
    '..........kDk.......',
    { 11 : chien vu de dessus, pas 2 }
    '........kKKk........',
    '.......kDKKDk.......',
    '......kkDDDDkk......',
    '.....kdkDDDDkdk.....',
    '....kdkDKDDKDkdk....',
    '...kddkDDDDDDkddk...',
    '...kddkDDDDDDkddk...',
    '...kddkDDDDDDkddk...',
    '...kdkRRRRRRRRkdk...',
    '....kkDDDDDDDDdk....',
    '.....kDDDDDDDDk.....',
    '....kdDDDDDDDDDk....',
    '....kDDDDDDDDDDk....',
    '.....kDdddDDDDk.....',
    '....kdDdddDDDDk.....',
    '.....kDDDDDDDDdk....',
    '......kDDDDDDkk.....',
    '.......kkkDkk.......',
    '........kDk.........',
    '.......kDk..........',
    { 12 : fromage }
    '....................',
    '....................',
    '....................',
    '....................',
    '....................',
    '................Y...',
    '...............YY...',
    '..............YYY...',
    '............YYYYY...',
    '...........hYYYYY...',
    '.........YYYYYYYY...',
    '........YhYYYYYYY...',
    '...YYYYYYYYYYYYYYy..',
    '...YYYhhYYYYYhhYYy..',
    '...YYYYYYYhYYYhYYy..',
    '..YYYYYYYYYYYYYYYy..',
    '...yyyyyyyyyyyyyy...',
    '....................',
    '....................',
    '....................',
    { 13 : os }
    '....................',
    '....................',
    '....................',
    '....................',
    '....................',
    '....................',
    '.....b........b.....',
    '....bBb......bBb....',
    '...bBBBbbbbbbBBBb...',
    '...bBBBBBBBBBBBBb...',
    '...bBBBBBBBBBBBBb...',
    '...bBBBBBBBBBBBBb...',
    '...bBBBbbbbbbBBBb...',
    '...bBBBb....bBBBb...',
    '....bBb......bBb....',
    '.....b........b.....',
    '....................',
    '....................',
    '....................',
    '....................');

Type
  PByte = ^Byte;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Back : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  { labyrinthe }
  Tile, Item, DoorAt, Dirty : Array[0..NCell - 1] Of LongInt;
  DistM, DistC, Bfs, FirstD, BfsQ : Array[0..NCell - 1] Of LongInt;
  DoorX, DoorY, DoorH, DoorC : Array[0..NDoor - 1] Of LongInt;
  NLeft, NCheeseGot, NCat, Level : LongInt;
  { acteurs : 0 la souris, 1..NCat les chats }
  AX, AY, ADX, ADY, AProg, ALen, AFace, AStep, AWait, ACaught, AKind, OldPX, OldPY : Array[0..MaxCat] Of LongInt;
  AutoTgt, AutoIdle, AutoLeft, DistOk, Want, CurD, DogT, DogLen, Chain, PopT, PopX, PopY, AutoDoorT, TitleT : LongInt;
  PopS : String;
  { partie }
  State, StT, Score, Best, Lives, LivesLost, Paused, Speed, CatLevel, AutoAll, SoundOn, TestMode, Seed, Tick : LongInt;
  NextLife, GameMs, Reported, Medal, Frm, Lv0 : LongInt;
  Modal, MenuUp, MenuStale, WasActive, LastMs, AccMs, AllDirty, PanelDirty, BackDirty : LongInt;
  ClX1, ClY1, ClX2, ClY2 : LongInt;
  Msg, LastMsg, Banner, Banner2, PlayerNm : String;
  { images decodees, couleurs d'un personnage }
  SprPx : Array[0..NSpr * SPR * SPR - 1] Of Byte;
  CMap : Array[0..31] Of LongInt;
  { sons }
  SndBuf : Array[0..64999] Of Byte;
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
  { GAMERS.DLL }
  GmMod, FnGmStart, FnGmEnd, FnGmAward, FnGmBest, FnGmPlayer, GmId : LongInt;
  { GAMEPAD.DLL }
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx, PadConn, PadPrev, PadPend, PadAsk, PadAskPend, PadOff : LongInt;
  RumbleT, RumbleBig : LongInt;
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
Var S, R : String; N : LongInt;
Begin
  S := IStr(V); R := '';
  N := 0;
  While Length(S) > 0 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) Then R := ' ' + R;
    R := S[Length(S)] + R;
    Delete(S, Length(S), 1);
    Inc(N);
  End;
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

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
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

{ ==================================================================== }
{ GAMERS.DLL : statistiques du joueur                                   }
{ ==================================================================== }

Const
  GameName = 'Trappe de souris';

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
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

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

{ vibration de T tics ; une petite (Big = 0) n'interrompt pas une grande }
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

{ ==================================================================== }
{ Image en memoire : palette, points, textes                            }
{ ==================================================================== }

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

{ zone ou l'on dessine (decoupage) }
Procedure SetClip(X1, Y1, X2, Y2 : LongInt);
Begin
  ClX1 := MaxI(X1, 0); ClY1 := MaxI(Y1, 0); ClX2 := MinI(X2, BW - 1); ClY2 := MinI(Y2, BH - 1);
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= ClX1) And (X <= ClX2) And (Y >= ClY1) And (Y <= ClY2) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < ClX1 Then X1 := ClX1;
  If Y1 < ClY1 Then Y1 := ClY1;
  If X2 > ClX2 Then X2 := ClX2;
  If Y2 > ClY2 Then Y2 := ClY2;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    For X := X1 To X2 Do Fb[B + X] := C;
  End;
End;

Procedure BRect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, B : LongInt;
Begin
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    For X := X1 To X2 Do Back[B + X] := C;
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
          Else Rect(X + ((I - 1) * 8 + K) * Sc, Y + R * Sc, X + ((I - 1) * 8 + K) * Sc + Sc - 1,
                    Y + R * Sc + Sc - 1, C);
        End;
    End;
End;

Procedure FbTextSh(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  FbText(X + 1, Y + 1, S, C_SHADOW, Sc);
  If Sc > 1 Then FbText(X + 2, Y + 2, S, C_SHADOW, Sc);
  FbText(X, Y, S, C, Sc);
End;

{ decodage des images (une seule fois) }
Procedure DecodeSprites;
Var N, R, Q, K, V : LongInt; S : String;
Begin
  For N := 0 To NSpr - 1 Do
    For R := 0 To SPR - 1 Do
    Begin
      S := SprRow[N * SPR + R];
      For Q := 0 To SPR - 1 Do
      Begin
        V := 0;
        If Q < Length(S) Then
          For K := 1 To Length(CodeCh) Do
            If CodeCh[K] = S[Q + 1] Then V := K - 1;
        SprPx[(N * SPR + R) * SPR + Q] := V;
      End;
    End;
End;

{ couleurs : 0 souris, 1 chien, 2 objets ; Cat >= 0 : chat (Scared :
  0 normal, 1 effraye, 2 effraye qui clignote) }
Procedure MapBase;
Begin
  CMap[0] := -1; CMap[1] := C_OUT; CMap[2] := C_BLACK; CMap[3] := C_WHITE; CMap[4] := C_MG; CMap[5] := C_MGD;
  CMap[6] := C_MGL; CMap[7] := C_PINK; CMap[8] := C_PINKD; CMap[9] := C_CAT; CMap[10] := C_CAT + 1;
  CMap[11] := C_CAT + 2; CMap[12] := C_EYE; CMap[13] := C_DOG; CMap[14] := C_DOGD; CMap[15] := C_RED;
  CMap[16] := C_CHE; CMap[17] := C_CHED; CMap[18] := C_CHEH; CMap[19] := C_BONE; CMap[20] := C_BONED;
End;

Procedure MapCat(K, Scared : LongInt);
Begin
  MapBase;
  If Scared = 0 Then
  Begin
    CMap[9] := C_CAT + K * 4; CMap[10] := C_CAT + K * 4 + 1; CMap[11] := C_CAT + K * 4 + 2;
    CMap[1] := C_CAT + K * 4 + 3;
  End
  Else If Scared = 1 Then
  Begin
    CMap[9] := C_SCF; CMap[10] := C_SCS; CMap[11] := C_SCC; CMap[12] := C_WHITE;
  End
  Else
  Begin
    CMap[9] := C_SCW; CMap[10] := C_SCC; CMap[11] := C_SCW; CMap[12] := C_SCF;
  End;
End;

{ image N en (X, Y), agrandie Z fois ; Flip : 1 retournee de gauche a
  droite, 2 de haut en bas }
Procedure DrawSpr(N, X, Y, Zm, Flip : LongInt);
Var R, Q, SX, SY, V, Cl, B : LongInt;
Begin
  B := N * SPR * SPR;
  For R := 0 To SPR - 1 Do
    For Q := 0 To SPR - 1 Do
    Begin
      SX := Q; SY := R;
      If Flip = 1 Then SX := SPR - 1 - Q
      Else If Flip = 2 Then SY := SPR - 1 - R;
      V := SprPx[B + SY * SPR + SX];
      If V = 0 Then Continue;
      Cl := CMap[V];
      If Cl < 0 Then Continue;
      If Zm = 1 Then Pix(X + Q, Y + R, Cl)
      Else Rect(X + Q * Zm, Y + R * Zm, X + Q * Zm + Zm - 1, Y + R * Zm + Zm - 1, Cl);
    End;
End;

{ ==================================================================== }
{ Sons (MDM.DLL)                                                        }
{ ==================================================================== }

Procedure MdmInit;
Var H : LongInt;
Begin
  MdmFn := 0; H := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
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

Const
  SN_CRUMB = 0; SN_CHEESE = 1; SN_BONE = 2; SN_CAT = 3; SN_DIE = 4; SN_WIN = 5; SN_DOOR = 6; SN_LIFE = 7;
  SN_NODOOR = 8; SN_OVER = 9; SN_START = 10;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 0; MakeTone(SN_CRUMB, 1300, 1500, 28, 18);   { miette }
  SndPrio := 2; MakeTone(SN_CHEESE, 700, 1500, 150, 38);  { fromage }
  SndPrio := 3; MakeTone(SN_BONE, 300, 900, 380, 45);     { os : la souris devient un chien }
  SndPrio := 3; MakeTone(SN_CAT, 1600, 400, 260, 45);     { chat attrape par le chien }
  SndPrio := 4; MakeTone(SN_DIE, 900, 100, 900, 50);      { souris attrapee }
  SndPrio := 4; MakeTone(SN_WIN, 400, 1600, 800, 45);     { niveau reussi }
  SndPrio := 1; MakeNoise(SN_DOOR, 70, 80, 3);            { porte }
  SndPrio := 3; MakeTone(SN_LIFE, 1000, 2000, 450, 40);   { vie de plus }
  SndPrio := 1; MakeTone(SN_NODOOR, 220, 160, 90, 30);    { aucune porte a portee }
  SndPrio := 4; MakeTone(SN_OVER, 500, 80, 1100, 50);     { fin de la partie }
  SndPrio := 2; MakeTone(SN_START, 600, 1200, 280, 38);   { depart }
  SndPrio := 0;
End;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := SndNow;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ==================================================================== }
{ Labyrinthe, portes, recherche en largeur                              }
{ ==================================================================== }

Procedure MarkDirty(X, Y : LongInt);
Begin
  If (X >= 0) And (X < MW) And (Y >= 0) And (Y < MH) Then Dirty[Y * MW + X] := 1;
End;

{ cases sous une image de 20 x 20 points dont le coin est (X, Y) }
Procedure MarkBox(X, Y, W, H : LongInt);
Var X1, Y1, X2, Y2, I, J : LongInt;
Begin
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  X1 := X Div TS; Y1 := Y Div TS; X2 := (X + W - 1) Div TS; Y2 := (Y + H - 1) Div TS;
  For J := Y1 To Y2 Do
    For I := X1 To X2 Do MarkDirty(I, J);
End;

Procedure MarkDoor(I : LongInt);
Begin
  MarkDirty(DoorX[I], DoorY[I]); MarkDirty(DoorX[I] + 1, DoorY[I]);
  MarkDirty(DoorX[I], DoorY[I] + 1); MarkDirty(DoorX[I] + 1, DoorY[I] + 1);
End;

Function IsFloor(X, Y : LongInt) : Boolean;
Begin
  IsFloor := (X >= 0) And (X < MW) And (Y >= 0) And (Y < MH) And (Tile[Y * MW + X] = T_FLOOR);
End;

{ le pas de (X, Y) dans la direction D (0 droite, 1 gauche, 2 bas, 3 haut)
  est arrete par un mur ou par une porte : une porte couchee (DoorH = 1)
  ferme le bord du bas de sa case, debout (0) le bord de droite }
Function Blocked(X, Y, D : LongInt) : Boolean;
Var NX, NY, K : LongInt;
Begin
  Blocked := True;
  NX := X + DirX[D]; NY := Y + DirY[D];
  If Not IsFloor(NX, NY) Then Exit;
  Case D Of
    0 : K := DoorAt[Y * MW + X];
    1 : K := DoorAt[Y * MW + NX];
    2 : K := DoorAt[Y * MW + X];
  Else
    K := DoorAt[NY * MW + X];
  End;
  If K > 0 Then
  Begin
    If (D <= 1) And (DoorH[K - 1] = 0) Then Exit;
    If (D >= 2) And (DoorH[K - 1] <> 0) Then Exit;
  End;
  Blocked := False;
End;

{ case occupee par l'acteur K (la case d'arrivee des la mi-chemin) }
Function CellOf(K : LongInt) : LongInt;
Begin
  If ((ADX[K] <> 0) Or (ADY[K] <> 0)) And (AProg[K] * 2 >= ALen[K]) Then
    CellOf := (AY[K] + ADY[K]) * MW + AX[K] + ADX[K]
  Else CellOf := AY[K] * MW + AX[K];
End;

{ recherche en largeur : Bfs (distance) et FirstD (premiere direction
  prise depuis une source) ; Avoid : n'entrer que dans les cases ou la
  souris arrive nettement avant le chat le plus proche (DistC, AvML pas
  par case pour la souris, AvCL pour les chats) }
Var
  BfsHead, BfsTail, AvML, AvCL : LongInt;

Procedure BfsInit;
Var C : LongInt;
Begin
  For C := 0 To NCell - 1 Do
  Begin
    Bfs[C] := 9999; FirstD[C] := -1;
  End;
  BfsHead := 0; BfsTail := 0;
End;

Procedure BfsAdd(C : LongInt);
Begin
  If Bfs[C] = 0 Then Exit;
  Bfs[C] := 0; FirstD[C] := -1;
  BfsQ[BfsTail] := C;
  Inc(BfsTail);
End;

Procedure BfsGo(Avoid : LongInt);
Var C, N, D, X, Y : LongInt;
Begin
  While BfsHead < BfsTail Do
  Begin
    C := BfsQ[BfsHead];
    Inc(BfsHead);
    X := C Mod MW; Y := C Div MW;
    For D := 0 To 3 Do
      If Not Blocked(X, Y, D) Then
      Begin
        N := C + DirY[D] * MW + DirX[D];
        If Bfs[N] <= Bfs[C] + 1 Then Continue;
        If (Avoid <> 0) And ((Bfs[C] + 1) * AvML + 10 >= DistC[N] * AvCL) Then Continue;
        Bfs[N] := Bfs[C] + 1;
        If FirstD[C] < 0 Then FirstD[N] := D Else FirstD[N] := FirstD[C];
        BfsQ[BfsTail] := N;
        Inc(BfsTail);
      End;
  End;
End;

{ distance de chaque case a la souris (pour les chats) }
Procedure MouseDist;
Begin
  BfsInit;
  BfsAdd(CellOf(0));
  BfsGo(0);
  Move(Bfs, DistM, SizeOf(DistM));
End;

{ distance de chaque case au chat dangereux le plus proche }
Procedure CatDist;
Var K : LongInt;
Begin
  BfsInit;
  For K := 1 To NCat Do
    If (ACaught[K] = 0) Or (DogT <= 0) Then BfsAdd(CellOf(K));
  BfsGo(0);
  Move(Bfs, DistC, SizeOf(DistC));
End;

{ porte la plus proche de la souris, a moins de trois cases (prototype) }
Function NearestDoor : LongInt;
Var I, D, Best, BestD, X, Y : LongInt;
Begin
  X := CellOf(0) Mod MW; Y := CellOf(0) Div MW;
  Best := -1; BestD := 999;
  For I := 0 To NDoor - 1 Do
  Begin
    D := Abs(X - DoorX[I]) + Abs(Y - DoorY[I]);
    If (D < 3) And (D < BestD) Then
    Begin
      BestD := D; Best := I;
    End;
  End;
  NearestDoor := Best;
End;

{ bascule de la porte I : un acteur qui traversait le bord qu'elle ferme
  et n'en avait pas fait la moitie revient sur ses pas }
Procedure ToggleDoor(I : LongInt);
Var K, X1, Y1, X2, Y2 : LongInt;
Begin
  DoorH[I] := 1 - DoorH[I];
  MarkDoor(I);
  X1 := DoorX[I]; Y1 := DoorY[I];
  If DoorH[I] <> 0 Then
  Begin
    X2 := X1; Y2 := Y1 + 1;
  End
  Else
  Begin
    X2 := X1 + 1; Y2 := Y1;
  End;
  For K := 0 To NCat Do
    If ((ADX[K] <> 0) Or (ADY[K] <> 0)) And (AProg[K] * 2 < ALen[K]) Then
      If ((AX[K] = X1) And (AY[K] = Y1) And (AX[K] + ADX[K] = X2) And (AY[K] + ADY[K] = Y2)) Or
         ((AX[K] = X2) And (AY[K] = Y2) And (AX[K] + ADX[K] = X1) And (AY[K] + ADY[K] = Y1)) Then
      Begin
        AX[K] := AX[K] + ADX[K]; AY[K] := AY[K] + ADY[K];
        ADX[K] := -ADX[K]; ADY[K] := -ADY[K];
        AProg[K] := ALen[K] - AProg[K];
        AFace[K] := AFace[K] Xor 1;
        If K = 0 Then
        Begin
          CurD := AFace[0]; Want := -1;
        End;
      End;
End;

Procedure ToggleColor(Col : LongInt);
Var I : LongInt;
Begin
  For I := 0 To NDoor - 1 Do
    If DoorC[I] = Col Then ToggleDoor(I);
  PlaySnd(SN_DOOR);
End;

Procedure ToggleNear;
Var I : LongInt;
Begin
  I := NearestDoor;
  If I < 0 Then
  Begin
    PlaySnd(SN_NODOOR);
    Msg := 'Aucune porte ' + #133 + ' moins de trois cases de la souris.';
    Exit;
  End;
  ToggleDoor(I);
  PlaySnd(SN_DOOR);
End;

{ ==================================================================== }
{ Partie : niveaux, regles                                              }
{ ==================================================================== }

Procedure SetBanner(A, B : String);
Begin
  Banner := A; Banner2 := B;
  AllDirty := 1;
End;

Function LevelLabel : String;
Begin
  LevelLabel := 'Niveau ' + IStr(Level + 1) + ' : ' + LevName[Level];
End;

{ couleurs des murs du niveau }
Procedure SetWallPal;
Var C : LongInt;
Begin
  C := LevWall[Level Mod NLev];
  SetPal(C_WALL, C);
  SetPal(C_WALLHI, Mix(C, $FFFFFF, 1, 2));
  SetPal(C_WALLLO, Mix(C, $000000, 1, 2));
  SetPal(C_WALLIN, Mix(C, $000000, 7, 10));
End;

Procedure StartMove(K, D, Len : LongInt);
Begin
  ADX[K] := DirX[D]; ADY[K] := DirY[D]; AProg[K] := 0; ALen[K] := Len;
  AFace[K] := D;
End;

Procedure PlaceActor(K, X, Y : LongInt);
Begin
  AX[K] := X; AY[K] := Y; ADX[K] := 0; ADY[K] := 0; AProg[K] := 0; ALen[K] := 1;
End;

{ souris et chats a leur place de depart (prototype : ResetCatPositions) }
Procedure ResetActors;
Var K : LongInt;
Begin
  PlaceActor(0, StartX, StartY);
  AFace[0] := 0; AStep[0] := 0; AWait[0] := 0; ACaught[0] := 0;
  Want := -1; CurD := -1; DogT := 0; Chain := 0;
  For K := 1 To NCat Do
  Begin
    PlaceActor(K, CatX0[K - 1], CatY0[K - 1]);
    AFace[K] := Rnd(4); AStep[K] := Rnd(8);
    AWait[K] := (K - 1) * 25;     { les chats partent l'un apres l'autre }
    ACaught[K] := 0;
    AKind[K] := K - 1;
  End;
  PopT := -1;
End;

{ niveau : labyrinthe, miettes, fromages au hasard, os, portes }
Procedure LoadLevel;
Var X, Y, C, I, N : LongInt; Ch : Char;
Begin
  NLeft := 0; NCheeseGot := 0;
  For Y := 0 To MH - 1 Do
    For X := 0 To MW - 1 Do
    Begin
      C := Y * MW + X;
      Ch := Maze[Y][X + 1];
      DoorAt[C] := 0; Item[C] := I_NONE;
      If Ch = '#' Then Tile[C] := T_WALL
      Else If Ch = ' ' Then Tile[C] := T_INNER
      Else
      Begin
        Tile[C] := T_FLOOR;
        Item[C] := I_CRUMB;
      End;
    End;
  For I := 0 To NDoor - 1 Do
  Begin
    DoorX[I] := DoorX0[I]; DoorY[I] := DoorY0[I]; DoorC[I] := DoorC0[I];
    DoorH[I] := 1;           { couchees au depart, comme dans le prototype }
    DoorAt[DoorY[I] * MW + DoorX[I]] := I + 1;
  End;
  Item[StartY * MW + StartX] := I_NONE;
  For I := 0 To NBone - 1 Do Item[BoneY0[I] * MW + BoneX0[I]] := I_BONE;
  { fromages : sur une miette, loin des departs }
  For I := 1 To NCheese Do
  Begin
    N := 0;
    Repeat
      X := 1 + Rnd(MW - 2); Y := 1 + Rnd(MH - 2);
      C := Y * MW + X;
      Inc(N);
    Until ((Item[C] = I_CRUMB) And (Abs(X - StartX) + Abs(Y - StartY) > 3) And (X < 22)) Or (N > 5000);
    Item[C] := I_CHEESE;
  End;
  For C := 0 To NCell - 1 Do
    If (Item[C] = I_CRUMB) Or (Item[C] = I_CHEESE) Then Inc(NLeft);
  If Level >= 3 Then NCat := 4 Else NCat := 3;
  DogLen := 260 - Level * 14;
  SetWallPal;
End;

Function CatLenOf(K : LongInt) : LongInt;
Var L : LongInt;
Begin
  If DogT > 0 Then
  Begin
    CatLenOf := ScaredLen;
    Exit;
  End;
  L := LevCatLen[Level Mod NLev];
  If CatLevel = 0 Then Inc(L, 2)
  Else If CatLevel = 2 Then Dec(L);
  If L < 5 Then L := 5;
  CatLenOf := L;
End;

Function ChasePct(K : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 30 + Level * 6 + CatPers[K - 1];
  If CatLevel = 0 Then Dec(P, 25)
  Else If CatLevel = 2 Then Inc(P, 15);
  If P < 5 Then P := 5;
  If P > 95 Then P := 95;
  ChasePct := P;
End;

Procedure StartLevel;
Begin
  LoadLevel;
  ResetActors;
  State := S_READY; StT := 0;
  BackDirty := 1; AllDirty := 1; PanelDirty := 1;
  SetBanner('NIVEAU ' + IStr(Level + 1), LevName[Level]);
  If PadReady Then Msg := LevelLabel + '. Fl' + #138 + 'che ou stick pour commencer.'
  Else Msg := LevelLabel + '. Une fl' + #138 + 'che pour commencer.';
End;

Procedure AddScore(N : LongInt);
Begin
  Score := Score + N;
  If Score > Best Then Best := Score;
  If Score >= NextLife Then
  Begin
    NextLife := NextLife + 10000;
    If Lives < 9 Then Inc(Lives);
    PlaySnd(SN_LIFE);
    Msg := 'Une vie de plus !';
  End;
  PanelDirty := 1;
End;

Procedure Report(Res : LongInt);
Begin
  If (Reported <> 0) Or (GmId < 0) Or (AutoAll <> 0) Then Exit;
  Reported := 1;
  Dummy := DllCall(FnGmEnd, GmId, Score, Res, GameMs Div 1000);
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

Function CatLevelName : String;
Begin
  Case CatLevel Of
    0 : CatLevelName := 'chats calmes';
    1 : CatLevelName := 'chats normaux';
  Else
    CatLevelName := 'chats f' + #130 + 'roces';
  End;
End;

Procedure Award(Why : String);
Begin
  If (Medal = 0) Or (GmId < 0) Or (AutoAll <> 0) Or (Reported <> 0) Then Exit;
  Dummy := DllCall(FnGmAward, GmId, Medal, Z(Why + ' (' + CatLevelName + ')'), Score);
End;

Procedure GameOver;
Begin
  State := S_OVER; StT := 0;
  Medal := 0;
  If (Level >= 4) And (CatLevel >= 1) Then Medal := 3;
  SetBanner('PARTIE TERMIN' + #144 + 'E', 'Pointage : ' + NStr(Score));
  If Score > Best Then Best := Score;
  If Medal <> 0 Then
  Begin
    Award('Niveau ' + IStr(Level + 1) + ' atteint');
    Msg := 'Partie termin' + #130 + 'e au niveau ' + IStr(Level + 1) + ' : troph' + #130 + 'e bronze. F2 : nouvelle partie.';
  End
  Else Msg := 'Partie termin' + #130 + 'e au niveau ' + IStr(Level + 1) + '. F2 : nouvelle partie.';
  Report(0);
  PlaySnd(SN_OVER);
  PanelDirty := 1;
End;

Procedure Victory;
Begin
  State := S_END; StT := 0;
  AddScore(Lives * 2000);
  If LivesLost <= 1 Then Medal := 1
  Else If LivesLost <= 3 Then Medal := 2
  Else Medal := 3;
  If (CatLevel = 0) And (Medal < 3) Then Inc(Medal);
  SetBanner('BRAVO !', 'Maison visit' + #130 + 'e - troph' + #130 + 'e ' + MedalName(Medal));
  Msg := 'Les ' + IStr(NLev) + ' pi' + #138 + 'ces sont vid' + #130 + 'es ! Bonus ' + NStr(Lives * 2000) +
         ', troph' + #130 + 'e ' + MedalName(Medal) + '. F2 : nouvelle partie.';
  If LivesLost = 0 Then Award('Partie gagn' + #130 + 'e sans perdre de vie')
  Else Award('Partie gagn' + #130 + 'e, ' + IStr(LivesLost) + ' vie(s) perdue(s)');
  Report(1);
  PlaySnd(SN_WIN);
  PadRumble(120, 160, 20, 1);
End;

Procedure NewGame(N : LongInt);
Begin
  { partie en cours abandonnee }
  If (State = S_PLAY) Or (State = S_READY) Or (State = S_DEAD) Or (State = S_WON) Then
    If (Score > 0) Or (GameMs > 5000) Then Report(2);
  Score := 0; Lives := 3; LivesLost := 0; Paused := 0; GameMs := 0; Medal := 0; Reported := 0;
  NextLife := 10000; AutoDoorT := 0; AutoIdle := 0; AutoLeft := -1; AutoTgt := -1;
  Level := N;
  GmId := -1;
  If (FnGmStart <> 0) And (AutoAll = 0) And (TestMode = 0) Then GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
  If GmMod <> 0 Then Best := MaxI(Best, GmBest);
  StartLevel;
  PlaySnd(SN_START);
End;

Procedure LevelWon;
Begin
  If State <> S_PLAY Then Exit;
  State := S_WON; StT := 0;
  AddScore(1000);
  PlaySnd(SN_WIN);
  PadRumble(90, 140, 9, 1);
  SetBanner('NIVEAU R' + #144 + 'USSI', '+1 000 points');
  Msg := LevelLabel + ' : r' + #130 + 'ussi !';
End;

Procedure KillMouse;
Begin
  If State <> S_PLAY Then Exit;
  State := S_DEAD; StT := 0;
  PlaySnd(SN_DIE);
  PadRumble(230, 170, 15, 1);
  SetBanner('LA SOURIS EST ATTRAP' + #144 + 'E !', '');
  Msg := 'Un chat a attrap' + #130 + ' la souris.';
End;

{ le chien attrape le chat K : 200, 400, 800, 1 600 points }
Procedure CatCaught(K : LongInt);
Var P : LongInt;
Begin
  If Chain < 4 Then Inc(Chain);
  P := 100 Shl Chain;
  AddScore(P);
  PopS := IStr(P); PopT := 40;
  PopX := AX[K] * TS + ADX[K] * AProg[K] * TS Div ALen[K] + TS Div 2 - Length(PopS) * 4;
  PopY := AY[K] * TS + ADY[K] * AProg[K] * TS Div ALen[K] + 1;
  PlaceActor(K, CatX0[K - 1], CatY0[K - 1]);
  AWait[K] := 160; ACaught[K] := 1;
  PlaySnd(SN_CAT);
  PadRumble(120, 90, 6, 0);
  Msg := 'Le chien a chass' + #130 + ' le chat ' + CatColName[AKind[K]] + ' : ' + IStr(P) + ' points.';
End;

{ la souris arrive sur une case }
Procedure MouseArrive;
Var C : LongInt;
Begin
  C := AY[0] * MW + AX[0];
  Case Item[C] Of
    I_CRUMB :
      Begin
        Item[C] := I_NONE; Dec(NLeft);
        AddScore(10);
        PlaySnd(SN_CRUMB);
      End;
    I_CHEESE :
      Begin
        Item[C] := I_NONE; Dec(NLeft); Inc(NCheeseGot);
        AddScore(50);
        PlaySnd(SN_CHEESE);
        PadRumble(40, 40, 2, 0);
        Msg := 'Fromage ! (' + IStr(NCheeseGot) + ' sur ' + IStr(NCheese) + ')';
      End;
    I_BONE :
      Begin
        Item[C] := I_NONE;
        AddScore(100);
        DogT := DogLen; Chain := 0;
        PlaySnd(SN_BONE);
        PadRumble(80, 80, 5, 0);
        Msg := 'Un os : la souris devient un chien. Chassez les chats !';
      End;
  End;
  MarkDirty(AX[0], AY[0]);
  If NLeft <= 0 Then LevelWon;
End;

{ un pas de la souris : elle garde sa direction et prend le virage demande
  (Want) des qu'il est possible ; demi-tour immediat }
Procedure StepMouse;
Var D, Len : LongInt;
Begin
  If DogT > 0 Then Len := DogStepLen Else Len := MouseLen;
  If (ADX[0] <> 0) Or (ADY[0] <> 0) Then
  Begin
    If (Want >= 0) And (Want = (AFace[0] Xor 1)) Then
    Begin
      AX[0] := AX[0] + ADX[0]; AY[0] := AY[0] + ADY[0];
      ADX[0] := -ADX[0]; ADY[0] := -ADY[0];
      AProg[0] := ALen[0] - AProg[0];
      AFace[0] := Want; CurD := Want;
    End;
    Inc(AProg[0]); Inc(AStep[0]);
    If AProg[0] >= ALen[0] Then
    Begin
      AX[0] := AX[0] + ADX[0]; AY[0] := AY[0] + ADY[0];
      ADX[0] := 0; ADY[0] := 0; AProg[0] := 0;
      MouseArrive;
      If State <> S_PLAY Then Exit;
    End;
  End;
  If (ADX[0] = 0) And (ADY[0] = 0) Then
  Begin
    D := -1;
    If (Want >= 0) And Not Blocked(AX[0], AY[0], Want) Then D := Want
    Else If (CurD >= 0) And Not Blocked(AX[0], AY[0], CurD) Then D := CurD;
    If D >= 0 Then
    Begin
      StartMove(0, D, Len);
      CurD := D;
      If D = Want Then Want := -1;
    End
    Else CurD := -1;
  End;
End;

{ choix d'un chat a un carrefour : pas de demi-tour (sauf cul-de-sac) ;
  poursuite par le plus court chemin, ou fuite si la souris est un chien }
Function CatChoose(K : LongInt) : LongInt;
Var D, Rev, N, I, V, BestV, Best, C, Pct : LongInt; Opt : Array[0..3] Of LongInt;
Begin
  Rev := AFace[K] Xor 1;
  N := 0;
  For D := 0 To 3 Do
    If (D <> Rev) And Not Blocked(AX[K], AY[K], D) Then
    Begin
      Opt[N] := D; Inc(N);
    End;
  If (N = 0) And Not Blocked(AX[K], AY[K], Rev) Then
  Begin
    Opt[0] := Rev; N := 1;
  End;
  If N = 0 Then
  Begin
    CatChoose := -1;
    Exit;
  End;
  If N = 1 Then
  Begin
    CatChoose := Opt[0];
    Exit;
  End;
  If DistOk = 0 Then
  Begin
    MouseDist;
    DistOk := 1;
  End;
  If DogT > 0 Then Pct := 85 Else Pct := ChasePct(K);
  If Rnd(100) >= Pct Then
  Begin
    CatChoose := Opt[Rnd(N)];
    Exit;
  End;
  Best := Opt[0]; BestV := 999999;
  For I := 0 To N - 1 Do
  Begin
    C := (AY[K] + DirY[Opt[I]]) * MW + AX[K] + DirX[Opt[I]];
    V := DistM[C];
    If DogT > 0 Then V := 10000 - V;
    V := V * 4 + Rnd(4);
    If V < BestV Then
    Begin
      BestV := V; Best := Opt[I];
    End;
  End;
  CatChoose := Best;
End;

Procedure StepCat(K : LongInt);
Var D : LongInt;
Begin
  If AWait[K] > 0 Then
  Begin
    Dec(AWait[K]);
    If AWait[K] = 0 Then ACaught[K] := 0;
    Exit;
  End;
  If (ADX[K] <> 0) Or (ADY[K] <> 0) Then
  Begin
    Inc(AProg[K]); Inc(AStep[K]);
    If AProg[K] >= ALen[K] Then
    Begin
      AX[K] := AX[K] + ADX[K]; AY[K] := AY[K] + ADY[K];
      ADX[K] := 0; ADY[K] := 0; AProg[K] := 0;
    End;
  End;
  If (ADX[K] = 0) And (ADY[K] = 0) Then
  Begin
    D := CatChoose(K);
    If D >= 0 Then StartMove(K, D, CatLenOf(K));
  End;
End;

Function PixX(K : LongInt) : LongInt;
Begin
  PixX := AX[K] * TS + ADX[K] * AProg[K] * TS Div ALen[K] - 1;
End;

Function PixY(K : LongInt) : LongInt;
Begin
  PixY := AY[K] * TS + ADY[K] * AProg[K] * TS Div ALen[K] - 1;
End;

{ contacts entre la souris et les chats, a chaque pas }
Procedure CheckContacts;
Var K : LongInt;
Begin
  For K := 1 To NCat Do
  Begin
    If State <> S_PLAY Then Exit;
    If ACaught[K] <> 0 Then Continue;
    If Abs(PixX(K) - PixX(0)) + Abs(PixY(K) - PixY(0)) < 12 Then
    Begin
      If DogT > 0 Then CatCaught(K) Else KillMouse;
    End;
  End;
End;

{ ==================================================================== }
{ Demonstration : l'ordinateur dirige la souris                         }
{ ==================================================================== }

{ culs-de-sac (portes comprises) : on retire tour a tour les cases qui
  n'ont qu'une sortie ; DeadD est ensuite le nombre de pas jusqu'a la
  sortie (0 pour une case d'une boucle) }
Var
  DeadD, DegA : Array[0..NCell - 1] Of LongInt;

Procedure CalcDead;
Var C, D, N, It, NC, K : LongInt;
Begin
  For C := 0 To NCell - 1 Do
  Begin
    DeadD[C] := 0; DegA[C] := 0;
    If Tile[C] = T_FLOOR Then
      For D := 0 To 3 Do
        If Not Blocked(C Mod MW, C Div MW, D) Then Inc(DegA[C]);
  End;
  It := 0;
  Repeat
    Inc(It);
    NC := 0;
    For C := 0 To NCell - 1 Do
      If (Tile[C] = T_FLOOR) And (DeadD[C] = 0) And (DegA[C] <= 1) Then
      Begin
        BfsQ[NC] := C;
        Inc(NC);
      End;
    For K := 0 To NC - 1 Do
    Begin
      C := BfsQ[K];
      DeadD[C] := It;
      For D := 0 To 3 Do
        If Not Blocked(C Mod MW, C Div MW, D) Then
        Begin
          N := C + DirY[D] * MW + DirX[D];
          If DeadD[N] = 0 Then Dec(DegA[N]);
        End;
    End;
  Until (NC = 0) Or (It > 80);
  { distance a la sortie du cul-de-sac (la case de boucle la plus proche) }
  BfsInit;
  For C := 0 To NCell - 1 Do
    If (Tile[C] = T_FLOOR) And (DeadD[C] = 0) Then BfsAdd(C);
  BfsGo(0);
  For C := 0 To NCell - 1 Do
    If Tile[C] = T_FLOOR Then DeadD[C] := MinI(Bfs[C], 12);
End;

{ place sure autour de la souris : nombre de cases qu'elle atteint bien
  avant les chats (recherche en largeur avec Avoid) }
Function SafeRoom(P : LongInt) : LongInt;
Var C, N : LongInt;
Begin
  CatDist;
  BfsInit; BfsAdd(P); BfsGo(1);
  N := 0;
  For C := 0 To NCell - 1 Do
    If Bfs[C] < 9999 Then Inc(N);
  SafeRoom := N;
End;

{ une miette, un fromage ou un os atteignable depuis P (portes comprises) }
Function FoodReach(P : LongInt) : Boolean;
Var C : LongInt;
Begin
  FoodReach := True;
  BfsInit; BfsAdd(P); BfsGo(0);
  For C := 0 To NCell - 1 Do
    If (Item[C] <> I_NONE) And (Bfs[C] < 9999) Then Exit;
  FoodReach := False;
End;

{ essai d'une bascule (Opt 0..2 : une couleur, 3 : la porte la plus
  proche), annulee ensuite ; rend la place sure obtenue }
Function TryDoors(P, Opt : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  If Opt = 3 Then
  Begin
    I := NearestDoor;
    If I < 0 Then
    Begin
      TryDoors := -1;
      Exit;
    End;
    DoorH[I] := 1 - DoorH[I];
    R := SafeRoom(P);
    DoorH[I] := 1 - DoorH[I];
  End
  Else
  Begin
    For I := 0 To NDoor - 1 Do
      If DoorC[I] = Opt Then DoorH[I] := 1 - DoorH[I];
    R := SafeRoom(P);
    For I := 0 To NDoor - 1 Do
      If DoorC[I] = Opt Then DoorH[I] := 1 - DoorH[I];
  End;
  TryDoors := R;
End;

Procedure AutoThink;
Var P, C, K, D, Bd, Bv, V, Tgt, TD, Old, Near, X, Y, R0, R, BestO, BestR : LongInt; Moving : Boolean;
Begin
  Moving := (ADX[0] <> 0) Or (ADY[0] <> 0);
  If Moving And (AProg[0] + 1 < ALen[0]) And (AProg[0] <> ALen[0] Div 2) Then Exit;
  If Moving Then P := (AY[0] + ADY[0]) * MW + AX[0] + ADX[0] Else P := AY[0] * MW + AX[0];
  If DogT > 0 Then AvML := DogStepLen Else AvML := MouseLen;
  AvCL := LevCatLen[Level Mod NLev];
  If CatLevel = 0 Then Inc(AvCL, 2) Else If CatLevel = 2 Then Dec(AvCL);
  CatDist;
  Near := DistC[P];
  { en chemin : un chat arrive sur la case visee, demi-tour }
  If Moving And (DogT <= 0) And (Near <= 1) Then
  Begin
    Want := AFace[0] Xor 1;
    Exit;
  End;
  If Moving And (AProg[0] + 1 < ALen[0]) Then Exit;
  X := P Mod MW; Y := P Div MW;
  { les portes : si un chat approche, la bascule qui laisse le plus de
    place sure a la souris (une couleur, ou la porte la plus proche) }
  If AutoDoorT > 0 Then Dec(AutoDoorT, ALen[0]);
  If (DogT <= 0) And (Near <= 7) And (AutoDoorT <= 0) Then
  Begin
    R0 := SafeRoom(P);
    BestO := -1; BestR := R0;
    For K := 0 To 3 Do
    Begin
      R := TryDoors(P, K);
      If R > BestR Then
      Begin
        BestR := R; BestO := K;
      End;
    End;
    If (BestO >= 0) And (BestR >= R0 + 6) And ((BestR >= R0 * 3 Div 2) Or (R0 < 25)) Then
    Begin
      If BestO = 3 Then ToggleDoor(NearestDoor) Else
        For K := 0 To NDoor - 1 Do
          If DoorC[K] = BestO Then ToggleDoor(K);
      PlaySnd(SN_DOOR);
      AutoDoorT := 40;
    End;
    CatDist;
    Near := DistC[P];
  End;
  { plus rien a manger de ce cote : rouvrir un passage }
  If NLeft <> AutoLeft Then
  Begin
    AutoLeft := NLeft; AutoIdle := 0;
  End
  Else If AutoIdle < 1200 Then Inc(AutoIdle, ALen[0]);
  If (AutoIdle Mod 300 = 299) And (DogT <= 0) Then
  Begin
    If Not FoodReach(P) Then
      For K := 0 To 2 Do
      Begin
        For C := 0 To NDoor - 1 Do
          If DoorC[C] = K Then DoorH[C] := 1 - DoorH[C];
        V := Ord(FoodReach(P));
        For C := 0 To NDoor - 1 Do
          If DoorC[C] = K Then DoorH[C] := 1 - DoorH[C];
        If V <> 0 Then
        Begin
          ToggleColor(K);
          Break;
        End;
      End;
    CatDist;
    Near := DistC[P];
  End;
  Tgt := -1; TD := -1;
  If DogT > 30 Then
  Begin
    { chien : vers le chat le plus proche }
    BfsInit; BfsAdd(P); BfsGo(0);
    Bv := 9999;
    For K := 1 To NCat Do
      If ACaught[K] = 0 Then
      Begin
        C := CellOf(K);
        If (Bfs[C] < Bv) And (Bfs[C] > 0) Then
        Begin
          Bv := Bfs[C]; Tgt := C;
        End;
      End;
    If (Tgt >= 0) And (Bv * DogStepLen < DogT) Then TD := FirstD[Tgt];
  End;
  If TD < 0 Then
  Begin
    { souris : l'objet le plus proche par un chemin sur, avec une marge a
      l'arrivee (pour ressortir d'un cul-de-sac) ; l'os d'abord si un chat
      approche ; sans objet sur, la case la plus sure }
    CalcDead;
    BfsInit; BfsAdd(P); BfsGo(1);
    Bv := 9999; Bd := -1; Old := -999999;
    For C := 0 To NCell - 1 Do
      If (Bfs[C] > 0) And (Bfs[C] < 9999) Then
      Begin
        V := MinI(DistC[C], 40) * AvCL - Bfs[C] * AvML;
        If V - DeadD[C] * 3 * AvML > Old Then
        Begin
          Old := V - DeadD[C] * 3 * AvML; Bd := C;
        End;
        If (Item[C] <> I_NONE) And ((V >= MaxI((4 + 2 * DeadD[C]) * AvML - AutoIdle Div 16, (2 + 2 * DeadD[C]) * AvML + 8)) Or
                                    (Item[C] = I_BONE)) Then
        Begin
          V := Bfs[C];
          If (Item[C] = I_BONE) And (Near <= 7) Then V := V Div 3
          Else If (Item[C] = I_BONE) And (DogT > 0) Then V := V + 40;
          If V < Bv Then
          Begin
            Bv := V; Tgt := C;
          End;
        End;
      End;
    { la cible choisie avant est gardee tant qu'elle reste assez sure }
    C := AutoTgt;
    If (C >= 0) And (C <> Tgt) And (Item[C] <> I_NONE) And (Bfs[C] > 0) And (Bfs[C] < 9999) Then
      If MinI(DistC[C], 40) * AvCL - Bfs[C] * AvML >= (2 + 2 * DeadD[C]) * AvML + 8 Then Tgt := C;
    AutoTgt := Tgt;
    If Tgt >= 0 Then TD := FirstD[Tgt]
    Else If Bd >= 0 Then TD := FirstD[Bd];
  End;
  If TD < 0 Then
  Begin
    { pas de chemin sur : s'eloigner du chat le plus proche }
    Bd := -1; Bv := -1;
    For D := 0 To 3 Do
      If Not Blocked(X, Y, D) Then
      Begin
        V := DistC[P + DirY[D] * MW + DirX[D]] * 4 + Rnd(4);
        If V > Bv Then
        Begin
          Bv := V; Bd := D;
        End;
      End;
    TD := Bd;
  End;
  { un demi-tour prevu pour l'arrivee : s'arreter d'abord sur la case
    (sinon la souris ferait demi-tour tout de suite, sans l'atteindre) }
  If Moving And (TD >= 0) And (TD = (AFace[0] Xor 1)) Then
  Begin
    Want := -1; CurD := -1;
  End
  Else If TD >= 0 Then Want := TD;
End;

{ ==================================================================== }
{ Un pas de jeu                                                         }
{ ==================================================================== }

Procedure GameStep;
Var K : LongInt;
Begin
  Inc(Frm); Inc(StT);
  If PopT > 0 Then Dec(PopT);
  Case State Of
    S_TITLE :
      Inc(TitleT);
    S_READY :
      Begin
        If AutoAll <> 0 Then K := 30 Else K := 0;
        If (Want >= 0) Or ((K > 0) And (StT > K)) Then
        Begin
          State := S_PLAY; StT := 0;
          SetBanner('', '');
          Msg := LevelLabel + '.';
        End;
      End;
    S_PLAY :
      Begin
        GameMs := GameMs + 32;
        If AutoAll <> 0 Then AutoThink;
        StepMouse;
        If State = S_PLAY Then
        Begin
          DistOk := 0;
          For K := 1 To NCat Do StepCat(K);
          CheckContacts;
        End;
        If DogT > 0 Then
        Begin
          Dec(DogT);
          If DogT Mod 8 = 0 Then PanelDirty := 1;
          If DogT = 0 Then
          Begin
            Chain := 0;
            Msg := 'La souris redevient une souris.';
            PanelDirty := 1;
          End;
        End;
      End;
    S_DEAD :
      If StT >= 75 Then
      Begin
        Dec(Lives); Inc(LivesLost);
        PanelDirty := 1;
        If Lives <= 0 Then GameOver
        Else
        Begin
          ResetActors;
          State := S_READY; StT := 0;
          If Lives = 1 Then SetBanner('PR' + #210 + 'TE ?', 'Derni' + #138 + 're vie')
          Else SetBanner('PR' + #210 + 'TE ?', IStr(Lives) + ' vies');
          If PadReady Then Msg := LevelLabel + '. Fl' + #138 + 'che ou stick pour repartir.'
          Else Msg := LevelLabel + '. Une fl' + #138 + 'che pour repartir.';
        End;
      End;
    S_WON :
      If StT >= 80 Then
      Begin
        If Level + 1 >= NLev Then Victory
        Else
        Begin
          Inc(Level);
          StartLevel;
        End;
      End;
    S_OVER, S_END :
      If (AutoAll <> 0) And (StT > 120) Then NewGame(0)
      Else If StT > 500 Then
      Begin
        State := S_TITLE; StT := 0; TitleT := 0;
        SetBanner('', '');
        AllDirty := 1;
      End;
  End;
End;

{ ==================================================================== }
{ Dessin : fond (murs), cases, portes, personnages, panneau             }
{ ==================================================================== }

Procedure InitPal;
Var K : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, BW); WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
  SetPal(C_FLOOR, $0C0C18); SetPal(C_FLOOR2, $181828); SetPal(C_CRUMB, $F0D890); SetPal(C_CRUMB2, $B09040);
  SetPal(C_OUT, $101010); SetPal(C_BLACK, $000000); SetPal(C_WHITE, $EBEBEB);
  SetPal(C_MG, $96969E); SetPal(C_MGD, $606068); SetPal(C_MGL, $CDCDD4);
  SetPal(C_PINK, $FA96B4); SetPal(C_PINKD, $DC7896);
  SetPal(C_DOG, $D6A864); SetPal(C_DOGD, $825028); SetPal(C_RED, $DC1E1E);
  SetPal(C_CHE, $FAD23C); SetPal(C_CHED, $BE8C14); SetPal(C_CHEH, $AA7814);
  SetPal(C_BONE, $F0EBD7); SetPal(C_BONED, $786E5A); SetPal(C_EYE, $96E63C);
  For K := 0 To 15 Do SetPal(C_CAT + K, CatPal[K]);
  SetPal(C_SCF, $7890FF); SetPal(C_SCS, $4458D0); SetPal(C_SCC, $B4C8FF); SetPal(C_SCW, $F0F0FF);
  SetPal(C_DOOR, $E03C30); SetPal(C_DOOR + 1, $F0D030); SetPal(C_DOOR + 2, $40C040);
  SetPal(C_DOORD, $701810); SetPal(C_DOORD + 1, $806810); SetPal(C_DOORD + 2, $186018);
  SetPal(C_DOORL, $FF9080); SetPal(C_DOORL + 1, $FFF4A0); SetPal(C_DOORL + 2, $A0F0A0);
  SetPal(C_PIVOT, $E8E8E8);
  SetPal(C_PANEL, $CCCCCC); SetPal(C_PANELHI, $FFFFFF); SetPal(C_PANELLO, $808080); SetPal(C_TEXT, $000000);
  SetPal(C_LCD, $101820); SetPal(C_DIM, $000080); SetPal(C_SHADOW, $000000); SetPal(C_BAR, $1C2848);
  SetPal(C_BAR2, $5C78C0); SetPal(C_YEL, $FFE060); SetPal(C_GAUGE, $D6A864); SetPal(C_TBG, $101020);
  SetPal(C_TBG2, $202040); SetPal(C_LCDT, $60F060); SetPal(C_GREEN, $40C040);
  SetWallPal;
End;

{ murs : bloc a bord clair (haut, gauche) et sombre (bas, droite) ;
  l'interieur des blocs est plus fonce }
Procedure BuildBack;
Var C, X, Y, X0, Y0, T : LongInt;
Begin
  For C := 0 To NCell - 1 Do
  Begin
    X := C Mod MW; Y := C Div MW;
    X0 := X * TS; Y0 := Y * TS;
    T := Tile[C];
    If T = T_FLOOR Then
    Begin
      BRect(X0, Y0, X0 + TS - 1, Y0 + TS - 1, C_FLOOR);
      BRect(X0, Y0, X0, Y0, C_FLOOR2);
    End
    Else If T = T_INNER Then BRect(X0, Y0, X0 + TS - 1, Y0 + TS - 1, C_WALLIN)
    Else
    Begin
      BRect(X0, Y0, X0 + TS - 1, Y0 + TS - 1, C_WALL);
      If IsFloor(X, Y - 1) Then BRect(X0, Y0, X0 + TS - 1, Y0 + 1, C_WALLHI);
      If IsFloor(X - 1, Y) Then BRect(X0, Y0, X0 + 1, Y0 + TS - 1, C_WALLHI);
      If IsFloor(X, Y + 1) Then BRect(X0, Y0 + TS - 2, X0 + TS - 1, Y0 + TS - 1, C_WALLLO);
      If IsFloor(X + 1, Y) Then BRect(X0 + TS - 2, Y0, X0 + TS - 1, Y0 + TS - 1, C_WALLLO);
    End;
  End;
End;

{ porte I : barre de la couleur de la porte, pivot au coin en bas a droite
  de sa case (decoupee par SetClip) }
Procedure DrawDoor(I : LongInt);
Var PX, PY, X1, Y1, X2, Y2, Cl : LongInt;
Begin
  PX := DoorX[I] * TS + TS; PY := DoorY[I] * TS + TS;
  If DoorH[I] <> 0 Then
  Begin
    X1 := PX - TS - 1; X2 := PX + 1; Y1 := PY - 2; Y2 := PY + 1;
  End
  Else
  Begin
    X1 := PX - 2; X2 := PX + 1; Y1 := PY - TS - 1; Y2 := PY + 1;
  End;
  If (X2 < ClX1) Or (X1 > ClX2) Or (Y2 < ClY1) Or (Y1 > ClY2) Then Exit;
  Cl := DoorC[I];
  Rect(X1, Y1, X2, Y2, C_DOORD + Cl);
  Rect(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_DOOR + Cl);
  If DoorH[I] <> 0 Then Rect(X1 + 1, Y1 + 1, X2 - 1, Y1 + 1, C_DOORL + Cl)
  Else Rect(X1 + 1, Y1 + 1, X1 + 1, Y2 - 1, C_DOORL + Cl);
  Rect(PX - 2, PY - 1, PX + 2, PY + 1, C_OUT);
  Rect(PX - 1, PY - 2, PX + 1, PY + 2, C_OUT);
  Rect(PX - 1, PY - 1, PX + 1, PY + 1, C_PIVOT);
End;

Procedure DrawCell(C : LongInt);
Var X0, Y0, Y, K : LongInt;
Begin
  X0 := (C Mod MW) * TS; Y0 := (C Div MW) * TS;
  For Y := Y0 To Y0 + TS - 1 Do Move(Back[(BH - 1 - Y) * BW + X0], Fb[(BH - 1 - Y) * BW + X0], TS);
  SetClip(X0, Y0, X0 + TS - 1, Y0 + TS - 1);
  Case Item[C] Of
    I_CRUMB :
      Begin
        Rect(X0 + 7, Y0 + 8, X0 + 10, Y0 + 9, C_CRUMB);
        Rect(X0 + 8, Y0 + 7, X0 + 9, Y0 + 7, C_CRUMB);
        Pix(X0 + 10, Y0 + 9, C_CRUMB2); Pix(X0 + 9, Y0 + 9, C_CRUMB2);
      End;
    I_CHEESE :
      Begin
        MapBase;
        DrawSpr(SP_CHEESE, X0 - 1, Y0 - 1, 1, 0);
      End;
    I_BONE :
      Begin
        MapBase;
        If (Frm Div 10) Mod 4 = 0 Then CMap[19] := C_WHITE;
        DrawSpr(SP_BONE, X0 - 1, Y0 - 1, 1, 0);
      End;
  End;
  For K := 0 To NDoor - 1 Do DrawDoor(K);
End;

{ image d'un acteur selon sa direction : de profil a gauche ou a droite,
  vu de dessus en haut ou en bas ; deux pas de marche }
Procedure DrawActorAt(Base, X, Y, Face, Step : LongInt);
Var Fr : LongInt;
Begin
  Fr := (Step Div 3) Mod 2;
  Case Face Of
    0 : DrawSpr(Base + Fr, X, Y, 1, 0);
    1 : DrawSpr(Base + Fr, X, Y, 1, 1);
    2 : DrawSpr(Base + 2 + Fr, X, Y, 1, 2);
  Else
    DrawSpr(Base + 2 + Fr, X, Y, 1, 0);
  End;
End;

Procedure DrawActors;
Var K, Sc : LongInt;
Begin
  SetClip(0, 0, FW - 1, FH - 1);
  For K := 1 To NCat Do
  Begin
    If (ACaught[K] <> 0) And ((Frm Div 4) Mod 2 = 0) Then Continue;
    Sc := 0;
    If (DogT > 0) And (ACaught[K] = 0) Then
    Begin
      Sc := 1;
      If (DogT < 70) And ((Frm Div 5) Mod 2 = 0) Then Sc := 2;
    End;
    MapCat(AKind[K], Sc);
    DrawActorAt(SP_CSIDE, PixX(K), PixY(K), AFace[K], AStep[K]);
  End;
  If (State = S_DEAD) And ((StT Div 5) Mod 2 = 0) Then Exit;
  MapBase;
  If (DogT > 0) And Not ((DogT < 70) And ((Frm Div 5) Mod 2 = 0)) Then
    DrawActorAt(SP_DSIDE, PixX(0), PixY(0), AFace[0], AStep[0])
  Else DrawActorAt(SP_MSIDE, PixX(0), PixY(0), AFace[0], AStep[0]);
End;

{ ------------------------------------------------------------------- }
{ panneau gris a droite                                                }

Procedure Bevel(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  Rect(X1, Y1, X2, Y1, Lt); Rect(X1, Y1, X1, Y2, Lt);
  Rect(X1, Y2, X2, Y2, Dk); Rect(X2, Y1, X2, Y2, Dk);
End;

Procedure LcdBox(Y : LongInt; S : String; Cl : LongInt);
Begin
  Rect(PX0 + 6, Y, PX0 + PW - 7, Y + 19, C_LCD);
  Bevel(PX0 + 5, Y - 1, PX0 + PW - 6, Y + 20, C_PANELLO, C_PANELHI);
  FbText(PX0 + PW - 9 - Length(S) * 8, Y + 2, S, Cl, 1);
End;

Function Pad7(V : LongInt) : String;
Var S : String;
Begin
  S := IStr(V);
  While Length(S) < 7 Do S := '0' + S;
  Pad7 := S;
End;

Procedure DrawPanel;
Var K, X, Y, W : LongInt;
Begin
  SetClip(PX0, 0, BW - 1, BH - 1);
  Rect(PX0, 0, BW - 1, BH - 1, C_PANEL);
  Bevel(PX0, 0, BW - 1, BH - 1, C_PANELHI, C_PANELLO);
  FbText(PX0 + 6, 4, 'POINTS', C_DIM, 1);
  LcdBox(21, Pad7(Score), C_YEL);
  FbText(PX0 + 6, 44, 'RECORD', C_DIM, 1);
  LcdBox(61, Pad7(Best), C_LCDT);
  FbText(PX0 + 6, 86, 'NIVEAU', C_DIM, 1);
  FbText(PX0 + PW - 6 - Length(IStr(Level + 1) + '/' + IStr(NLev)) * 8, 86, IStr(Level + 1) + '/' + IStr(NLev), C_TEXT, 1);
  FbText(PX0 + 6, 102, LevName[Level], C_TEXT, 1);
  FbText(PX0 + 6, 124, 'VIES', C_DIM, 1);
  MapBase;
  For K := 0 To MinI(Lives, 4) - 1 Do DrawSpr(SP_MSIDE, PX0 + 4 + K * 22, 138, 1, 0);
  If Lives > 4 Then FbText(PX0 + PW - 22, 142, '+' + IStr(Lives - 4), C_TEXT, 1);
  FbText(PX0 + 6, 162, 'FROMAGES', C_DIM, 1);
  For K := 0 To NCheese - 1 Do
  Begin
    X := PX0 + 2 + K * 19;
    If K < NCheeseGot Then
    Begin
      MapBase;
      DrawSpr(SP_CHEESE, X, 174, 1, 0);
    End
    Else Rect(X + 8, 186, X + 10, 188, C_PANELLO);
  End;
  FbText(PX0 + 6, 196, 'MIETTES', C_DIM, 1);
  FbText(PX0 + PW - 8 - 24, 196, IStr(MaxI(NLeft - (NCheese - NCheeseGot), 0)), C_TEXT, 1);
  { chien : jauge du temps qui reste }
  FbText(PX0 + 6, 216, 'CHIEN', C_DIM, 1);
  Rect(PX0 + 6, 234, PX0 + PW - 7, 241, C_LCD);
  Bevel(PX0 + 5, 233, PX0 + PW - 6, 242, C_PANELLO, C_PANELHI);
  If (DogT > 0) And (DogLen > 0) Then
  Begin
    W := (PW - 14) * DogT Div DogLen;
    Rect(PX0 + 7, 235, PX0 + 7 + W, 240, C_GAUGE);
    MapBase;
    DrawSpr(SP_DSIDE, PX0 + PW - 26, 212, 1, 0);
  End;
  { portes : couleur et touches }
  FbText(PX0 + 6, 252, 'PORTES', C_DIM, 1);
  For K := 0 To 2 Do
  Begin
    Y := 272 + K * 18;
    Rect(PX0 + 6, Y + 4, PX0 + 29, Y + 9, C_DOORD + K);
    Rect(PX0 + 7, Y + 5, PX0 + 28, Y + 8, C_DOOR + K);
    Rect(PX0 + 7, Y + 5, PX0 + 28, Y + 5, C_DOORL + K);
    Case K Of
      0 : FbText(PX0 + 36, Y, 'R  1', C_TEXT, 1);
      1 : FbText(PX0 + 36, Y, 'J  2', C_TEXT, 1);
    Else
      FbText(PX0 + 36, Y, 'V  3', C_TEXT, 1);
    End;
  End;
  FbText(PX0 + 4, 330, 'Esp.: proche', C_TEXT, 1);
  PanelDirty := 2;
End;

{ ------------------------------------------------------------------- }
{ bandeau au milieu du labyrinthe                                      }

Procedure Box(X1, Y1, X2, Y2, C : LongInt);
Begin
  Rect(X1, Y1, X2, Y2, C);
End;

Const
  BanY = 138;

Procedure DrawBanner;
Var W, X, Y, H : LongInt;
Begin
  If Banner = '' Then Exit;
  SetClip(0, 0, FW - 1, FH - 1);
  W := MaxI(Length(Banner) * 16, Length(Banner2) * 8) + 32;
  If W > FW - 8 Then W := FW - 8;
  H := 48;
  If Banner2 <> '' Then H := 68;
  X := (FW - W) Div 2; Y := BanY;
  Box(X + 4, Y + 4, X + W + 3, Y + H + 3, C_SHADOW);
  Box(X, Y, X + W - 1, Y + H - 1, C_BAR);
  Bevel(X, Y, X + W - 1, Y + H - 1, C_BAR2, C_BAR2);
  FbTextSh(X + (W - Length(Banner) * 16) Div 2, Y + 10, Banner, C_YEL, 2);
  If Banner2 <> '' Then FbText(X + (W - Length(Banner2) * 8) Div 2, Y + 46, Banner2, C_WHITE, 1);
End;

Procedure MarkBanner;
Var I, J : LongInt;
Begin
  For J := BanY Div TS To (BanY + 75) Div TS Do
    For I := 0 To MW - 1 Do MarkDirty(I, J);
End;

{ ------------------------------------------------------------------- }
{ ecran titre : le titre, la parade (la souris poursuivie par les chats,
  puis le chien qui chasse les chats), les personnages et les objets    }

Const
  ParY = 92; ParH = 44;

Procedure TitleLine(X, Y : LongInt; S : String);
Begin
  FbText(X, Y, S, C_WHITE, 1);
End;

Procedure DrawTitle;
Var K : LongInt;
Begin
  SetClip(0, 0, FW - 1, FH - 1);
  Rect(0, 0, FW - 1, FH - 1, C_TBG);
  Rect(0, ParY - 4, FW - 1, ParY + ParH + 3, C_TBG2);
  FbTextSh((FW - 16 * 24) Div 2, 12, 'TRAPPE DE SOURIS', C_YEL, 3);
  FbText((FW - 48 * 8) Div 2, 66, 'Mangez le fromage, fermez les portes aux chats !', C_SCC, 1);
  { personnages et objets, agrandis deux fois }
  MapBase;
  DrawSpr(SP_MSIDE, 14, 150, 2, 0);
  TitleLine(60, 162, 'La souris : vous');
  For K := 0 To 2 Do
  Begin
    MapCat(K, 0);
    DrawSpr(SP_CSIDE, 4 + K * 42, 196, 2, 1);
  End;
  TitleLine(134, 208, 'les chats');
  MapBase;
  DrawSpr(SP_DSIDE, 14, 242, 2, 0);
  TitleLine(60, 248, 'Le chien chasse');
  TitleLine(60, 264, 'les chats');
  DrawSpr(SP_CHEESE, 258, 146, 2, 0);
  TitleLine(304, 162, 'Fromage : 50 points');
  Rect(279, 208, 283, 211, C_CRUMB); Rect(280, 206, 282, 207, C_CRUMB);
  TitleLine(304, 200, 'Miette : 10 points');
  DrawSpr(SP_BONE, 258, 228, 2, 0);
  TitleLine(304, 236, 'Os : la souris devient');
  TitleLine(304, 252, 'un chien (100 points)');
  For K := 0 To 2 Do
  Begin
    Rect(262 + K * 12, 284, 270 + K * 12, 312, C_DOORD + K);
    Rect(263 + K * 12, 285, 269 + K * 12, 311, C_DOOR + K);
  End;
  TitleLine(304, 284, 'Portes : R J V (1 2 3)');
  TitleLine(304, 300, 'Espace : la plus proche');
End;

Procedure DrawParade;
Var T, X, K, Dir : LongInt;
Begin
  SetClip(0, ParY - 4, FW - 1, ParY + ParH + 3);
  Rect(0, ParY - 4, FW - 1, ParY + ParH + 3, C_TBG2);
  T := TitleT Mod 520;
  If T < 260 Then
  Begin
    { la souris file vers la droite, les chats la suivent }
    X := -40 + T * 3;
    For K := 1 To 3 Do
    Begin
      MapCat(K - 1, 0);
      DrawSpr(SP_CSIDE + (TitleT Div 3) Mod 2, X - 30 - K * 50, ParY + 2, 2, 0);
    End;
    MapBase;
    DrawSpr(SP_MSIDE + (TitleT Div 2) Mod 2, X, ParY + 2, 2, 0);
  End
  Else
  Begin
    { retour : le chien chasse les chats effrayes vers la gauche }
    Dir := 1;
    X := FW + 40 - (T - 260) * 3;
    For K := 1 To 3 Do
    Begin
      MapCat(K - 1, 1);
      DrawSpr(SP_CSIDE + (TitleT Div 3) Mod 2, X - 30 + (K - 1) * 50 - 160, ParY + 2, 2, Dir);
    End;
    MapBase;
    DrawSpr(SP_DSIDE + (TitleT Div 3) Mod 2, X + 10, ParY + 2, 2, Dir);
  End;
End;

Procedure RenderTitle;
Var I, J : LongInt;
Begin
  If AllDirty <> 0 Then DrawTitle;
  DrawParade;
  For J := (ParY - 4) Div TS To (ParY + ParH + 3) Div TS Do
    For I := 0 To MW - 1 Do MarkDirty(I, J);
  SetClip(0, 0, FW - 1, FH - 1);
  Rect(0, 330, FW - 1, 349, C_TBG);
  If (TitleT Div 16) Mod 3 <> 0 Then
  Begin
    If PadReady Then FbText((FW - 50 * 8) Div 2, 332, 'Fl' + #138 + 'che, Entr' + #130 + 'e ou A : jouer       F1 : r' +
                            #138 + 'gles', C_YEL, 1)
    Else FbText((FW - 46 * 8) Div 2, 332, 'Fl' + #138 + 'che ou Entr' + #130 + 'e : jouer       F1 : r' + #138 + 'gles',
                C_YEL, 1);
  End;
  For I := 0 To MW - 1 Do
  Begin
    MarkDirty(I, 18); MarkDirty(I, 19);
  End;
End;

{ prepare l'image : cases changees, personnages, bandeau, panneau }
Procedure RenderFrame;
Var C, K : LongInt;
Begin
  If BackDirty <> 0 Then
  Begin
    BuildBack;
    BackDirty := 0;
    AllDirty := 1;
  End;
  If AllDirty <> 0 Then
  Begin
    For C := 0 To NCell - 1 Do Dirty[C] := 1;
    PanelDirty := 1;
  End;
  If State = S_TITLE Then RenderTitle
  Else
  Begin
    For K := 0 To NCat Do
    Begin
      MarkBox(OldPX[K], OldPY[K], SPR, SPR);
      MarkBox(PixX(K), PixY(K), SPR, SPR);
      OldPX[K] := PixX(K); OldPY[K] := PixY(K);
    End;
    { os qui brille, porte des chats qui attendent }
    For C := 0 To NCell - 1 Do
      If Item[C] = I_BONE Then Dirty[C] := 1;
    If PopT >= 0 Then
    Begin
      MarkBox(PopX - 1, PopY - 1, Length(PopS) * 8 + 2, 18);
      If PopT = 0 Then PopT := -1;
    End;
    If (Banner <> '') Or (Paused <> 0) Then MarkBanner;
    For C := 0 To NCell - 1 Do
      If Dirty[C] <> 0 Then DrawCell(C);
    DrawActors;
    If PopT > 0 Then
    Begin
      SetClip(0, 0, FW - 1, FH - 1);
      FbText(PopX + 1, PopY + 1, PopS, C_SHADOW, 1);
      FbText(PopX, PopY, PopS, C_YEL, 1);
    End;
    If (Banner <> '') Or (Paused <> 0) Then
    Begin
      If Paused <> 0 Then
      Begin
        If PadAsk <> 0 Then
        Begin
          Banner := 'NOUVELLE PARTIE ?'; Banner2 := 'A ou Affichage : oui    B ou Menu : non';
        End
        Else If PadOff <> 0 Then
        Begin
          Banner := 'MANETTE D' + #144 + 'BRANCH' + #144 + 'E'; Banner2 := 'Rebranchez-la, puis Menu, A, P ou Echap';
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
  End;
  If PanelDirty = 1 Then DrawPanel;
End;

{ ==================================================================== }
{ Fenetre : recopie des cases changees, minuterie                       }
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
  P[0] := OX + X1; P[1] := CH - OY - 1 - Y2; P[2] := OX + X2 + 1; P[3] := CH - OY - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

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
  If PanelDirty = 2 Then
  Begin
    BlitRect(H, PX0, 0, BW - 1, BH - 1);
    PanelDirty := 0;
  End;
  AllDirty := 0;
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + FW + 1, OY + FH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + FW, OY + FH, CLR_BLACK, CLR_PALEGRAY);
  Edge(OX + PX0 - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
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
    1 : StepMs := 32;
  Else
    StepMs := 25;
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
  { jeu suspendu pendant qu'un menu est ouvert ou qu'une autre fenetre
    est active ; tout est redessine au retour }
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
  If (Steps = 0) And (PanelDirty = 0) And (AllDirty = 0) Then Exit;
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
  If TestMode <> 0 Then Exit;
  SetMark(CM_SPD0, Speed = 0); SetMark(CM_SPD1, Speed = 1); SetMark(CM_SPD2, Speed = 2);
  SetMark(CM_CAT0, CatLevel = 0); SetMark(CM_CAT1, CatLevel = 1); SetMark(CM_CAT2, CatLevel = 2);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, AutoAll <> 0); SetMark(CM_PAUSE, Paused <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

Const
  NL = #13#10;

Procedure ShowRules;
Begin
  LClr;
  LAdd('La souris doit manger toutes les miettes et les cinq fromages de la pi' + #138 + 'ce pour passer ' +
       #133 + ' la suivante. Trois chats la poursuivent : s''ils la touchent, elle perd une vie.' + NL + NL);
  LAdd('Les portes de couleur tournent sur leur pivot (le rond blanc) : couch' + #130 + 'e, une porte ferme ' +
       'le passage du bas ; debout, celui de droite. Elles arr' + #136 + 'tent la souris et les chats. ');
  LAdd('R (ou 1), J (ou 2) et V (ou 3) basculent toutes les portes rouges, jaunes ou vertes ; Espace ' +
       'bascule la porte la plus proche (' + #133 + ' moins de trois cases).' + NL + NL);
  LAdd('Os : la souris devient un chien pendant quelques secondes. Les chats bleuissent et fuient ; ' +
       'le chien les attrape (200, 400, 800, 1 600 points) et ils retournent ' + #133 + ' leur place.' + NL + NL);
  LAdd('Points : miette 10, fromage 50, os 100, niveau r' + #130 + 'ussi 1 000. Une vie de plus tous les ' +
       '10 000 points. Dix pi' + #138 + 'ces ' + #133 + ' visiter : les chats sont de plus en plus ' +
       'rapides et rus' + #130 + 's, un quatri' + #138 + 'me chat arrive au niveau 4.');
  Dummy := LMsgBox('Trappe de souris - R' + #138 + 'gles', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Fl' + #138 + 'ches : diriger la souris (elle garde sa direction)' + NL);
  LAdd('R ou 1 : portes rouges     J ou 2 : portes jaunes' + NL);
  LAdd('V ou 3 : portes vertes     Espace : porte la plus proche' + NL);
  LAdd('(clavier fran' + #135 + 'ais : & ' + #130 + ' " sans Maj marchent aussi)' + NL);
  LAdd('P ou Echap : pause     F1 : r' + #138 + 'gles     F2 : nouvelle partie' + NL);
  LAdd('Entr' + #130 + 'e : commencer (' + #130 + 'cran titre)' + NL + NL);
  LAdd('Manette de jeu (menu Manette) :' + NL);
  LAdd('Stick gauche ou croix : diriger la souris' + NL);
  LAdd('B : portes rouges   Y : jaunes   A : vertes' + NL);
  LAdd('X, LB ou RB : porte la plus proche' + NL);
  LAdd('Menu : pause (A ou Menu reprend)   Affichage : nouvelle partie');
  Dummy := LMsgBox('Trappe de souris - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure ShowCast;
Begin
  LClr;
  LAdd('La souris (vous) : grise, grandes oreilles rondes roses, longue queue fine.' + NL + NL);
  LAdd('Les chats : roux tigr' + #130 + ', noir et blanc, blanc et roux, et un siamois ' + #133 + ' partir ' +
       'du niveau 4 ; oreilles pointues, yeux verts, queue relev' + #130 + 'e. Bleus quand ils ont peur ' +
       'du chien.' + NL + NL);
  LAdd('Le chien : fauve, oreilles tombantes, collier rouge. C''est la souris apr' + #138 + 's un os.' + NL + NL);
  LAdd('Miette : 10 points. Fromage (cinq par pi' + #138 + 'ce) : 50 points. Os : 100 points et le chien.' + NL + NL);
  LAdd('Portes : rouges, jaunes, vertes ; le pivot est le rond blanc.');
  Dummy := LMsgBox('Trappe de souris - Personnages et objets', MB_OK Or MB_INFORMATION);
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
  If Rc <> 0 Then Dummy := Ask('Statistiques de jeu (GAMESTAT.EXE) introuvable.', 'Trappe de souris',
                               MB_OK Or MB_WARNING);
End;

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

Function PadName : String;
Var S : String;
Begin
  PadName := '';
  If (FnInfo = 0) Or (DllCall(FnInfo, PadIdx, LongInt(@GpInf), 0, 0) <> 0) Then Exit;
  S := GpZStr(192);
  If Length(S) > 24 Then S := Copy(S, 1, 24);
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
    LAdd('GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue au clavier.');
    Dummy := LMsgBox(#144 + 'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If PadOk = 0 Then
  Begin
    If PadErr = -1000 Then LAdd('GAMEPAD.DLL est charg' + #130 + 'e, mais il lui manque des fonctions ' +
                               '(GpOpen, GpPoll ou GpClose).')
    Else LAdd('GAMEPAD.DLL est charg' + #130 + 'e, mais GpOpen a ' + #130 + 'chou' + #130 + ' (code ' + IStr(PadErr) +
              ') : pas de contr' + #147 + 'leur USB utilisable.');
    Dummy := LMsgBox(#144 + 'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  N := DllCall(FnCount, 0, 0, 0, 0);
  LAdd('Manette choisie : ' + IStr(PadIdx + 1));
  If PadUse <> 0 Then LAdd(' (utilis' + #130 + 'e par le jeu).' + #10)
  Else LAdd(' (le jeu ne l''utilise pas : menu Manette).' + #10);
  If Cn <> 0 Then LAdd('Connexion : branch' + #130 + 'e et pr' + #136 + 'te (' + IStr(GpSt[8]) + ' rapports re' + #135 +
                       'us).' + #10)
  Else If PadIdx < N Then LAdd('Connexion : d' + #130 + 'branch' + #130 + 'e.' + #10)
  Else LAdd('Connexion : aucune manette ' + IStr(PadIdx + 1) + ' d' + #130 + 'tect' + #130 + 'e.' + #10);
  If (PadIdx < N) And (FnInfo <> 0) And (DllCall(FnInfo, PadIdx, LongInt(@GpInf), 0, 0) = 0) Then
  Begin
    LAdd('Nom : ' + GpZStr(192) + #10);
    If GpZStr(128) <> '' Then LAdd('Fabricant : ' + GpZStr(128) + #10);
    LAdd('Protocole : ' + GpZStr(320) + #10);
    LAdd('Identifiant USB : ' + Hex4(RdL(LongInt(@GpInf))) + ':' + Hex4(RdL(LongInt(@GpInf) + 4)));
    If RdL(LongInt(@GpInf) + 64) <> 0 Then LAdd(' ; vibreur : oui' + #10) Else LAdd(' ; vibreur : non' + #10);
    LAdd('Contr' + #147 + 'leur : ' + GpZStr(384) + ', port ' + IStr(RdL(LongInt(@GpInf) + 20)) + #10);
  End;
  LAdd(#10 + 'Manettes connues : ' + IStr(N));
  If FnHosts <> 0 Then LAdd(' ; contr' + #147 + 'leurs USB : ' + IStr(DllCall(FnHosts, 0, 0, 0, 0)));
  LAdd('.');
  Dummy := LMsgBox(#144 + 'tat de la manette', MB_OK Or MB_INFORMATION);
End;

Procedure PadReset;
Begin
  PadQuiet;
  PadConn := 0; PadPend := 0; PadAsk := 0; PadAskPend := 0; PadPrev := 0;
  PadOff := 0;
End;

{ partie commencee (une nouvelle partie demande alors confirmation) }
Function GameRunning : Boolean;
Begin
  GameRunning := ((State = S_READY) Or (State = S_PLAY) Or (State = S_DEAD) Or (State = S_WON)) And
                 (AutoAll = 0) And ((Score > 0) Or (Level > Lv0));
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW :
      Begin
        If GameRunning Then
          If Ask('Abandonner la partie en cours ?', 'Trappe de souris', MB_YESNO Or MB_QUERY) <> MBID_YES Then
          Begin
            SetMarks;
            Redraw;
            Exit;
          End;
        AutoAll := 0;
        NewGame(Lv0);
      End;
    CM_PAUSE :
      If (State = S_PLAY) Or (State = S_READY) Then
      Begin
        Paused := 1 - Paused;
        PadAsk := 0; PadOff := 0;
        If Paused = 0 Then Msg := LevelLabel + '.' Else Msg := 'Pause.';
        LastMs := SndNow;
        AllDirty := 1;
      End;
    CM_STATS : RunStats;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_SPD0 : Speed := 0;
    CM_SPD1 : Speed := 1;
    CM_SPD2 : Speed := 2;
    CM_CAT0 : CatLevel := 0;
    CM_CAT1 : CatLevel := 1;
    CM_CAT2 : CatLevel := 2;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_DEMO :
      Begin
        If (AutoAll = 0) And GameRunning Then Report(2);
        AutoAll := 1 - AutoAll;
        Paused := 0;
        If AutoAll <> 0 Then
        Begin
          NewGame(0);
          Msg := 'D' + #130 + 'monstration : l''ordinateur joue (Options, D' + #130 + 'monstration pour arr' + #136 +
                 'ter).';
        End
        Else
        Begin
          State := S_TITLE; StT := 0; TitleT := 0;
          SetBanner('', '');
          Msg := 'Fl' + #138 + 'che ou Entr' + #130 + 'e : nouvelle partie.';
        End;
      End;
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        If PadUse <> 0 Then
        Begin
          PadUse := 0;
          Msg := 'Manette de jeu d' + #130 + 'sactiv' + #130 + 'e.';
        End
        Else
        Begin
          PadUse := 1;
          Msg := 'Manette de jeu activ' + #130 + 'e.';
        End;
      End;
    CM_PADVIB :
      Begin
        PadVib := 1 - PadVib;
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
    CM_CAST : ShowCast;
    CM_ABOUT :
      Begin
        LClr;
        LAdd('Trappe de souris pour OS2-Zero' + NL + NL);
        LAdd('Jeu de labyrinthe : la souris mange le fromage et ferme les portes de couleur au nez des ' +
             'chats. Un os la change en chien, qui chasse les chats. Dix pi' + #138 + 'ces de la maison.' + NL + NL);
        LAdd('D''apr' + #138 + 's le prototype MOUSETRP.PAS du d' + #130 + 'p' + #147 + 't 7iles.' + NL +
             'Sylvain Maltais - www.gladir.com/os2-0');
        Dummy := LMsgBox('A propos de Trappe de souris', MB_OK Or MB_INFORMATION);
      End;
  End;
  SetMarks;
  Redraw;
End;

{ fleche ou stick : direction voulue ; sur l'ecran titre ou en fin de
  partie, commence une partie }
Procedure Arrow(D : LongInt);
Begin
  If State = S_TITLE Then
  Begin
    AutoAll := 0;
    NewGame(Lv0);
    SetMarks;
    Exit;
  End;
  If (State = S_OVER) Or (State = S_END) Then Exit;
  If AutoAll <> 0 Then Exit;
  Want := D;
End;

Procedure DoorKey(Col : LongInt);
Begin
  If (State <> S_PLAY) Or (Paused <> 0) Or (AutoAll <> 0) Then Exit;
  If Col < 0 Then ToggleNear Else ToggleColor(Col);
End;

{ ==================================================================== }
{ Manette : lecture a chaque tic de la minuterie                        }
{ ==================================================================== }

Procedure PadAskNew;
Begin
  If (State = S_PLAY) Or (State = S_READY) Then
  Begin
    PadAskPend := 0; PadAsk := 1; PadOff := 0;
    Paused := 1; LastMs := SndNow;
    Msg := 'Abandonner la partie en cours ? A : oui ; B ou Menu : non.';
    SetMarks;
    Redraw;
  End
  Else PadAskPend := 1;
End;

Procedure PadPoll;
Var R, B, Nw, X, Y, H, D, Cn : LongInt;
Begin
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
  B := GpSt[1] And $FFFF;
  If GpSt[6] >= 128 Then B := B Or GB_LT;
  If GpSt[7] >= 128 Then B := B Or GB_RT;
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    If Cn <> 0 Then
    Begin
      PadPend := 0; PadPrev := B;
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + #130 + 'e' + PadName + '.';
      If Paused <> 0 Then Msg := Msg + ' Menu ou A : reprendre.';
    End
    Else
    Begin
      RumbleT := 0; RumbleBig := 0; PadAskPend := 0;
      If PadAsk <> 0 Then
      Begin
        PadAsk := 0; PadOff := 1;
      End;
      If (State = S_PLAY) Or (State = S_READY) Then PadPend := 1;
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + #130 + 'branch' + #130 + 'e.';
    End;
    Redraw;
  End;
  If PadConn = 0 Then
  Begin
    If (PadPend <> 0) And ((State = S_PLAY) Or (State = S_READY)) And (AutoAll = 0) Then
    Begin
      PadPend := 0;
      Paused := 1; PadOff := 1; PadAsk := 0; LastMs := SndNow;
      Msg := 'Manette d' + #130 + 'branch' + #130 + 'e : pause (Menu, A, P ou Echap : reprendre).';
      SetMarks;
      Redraw;
    End;
    Exit;
  End;
  Nw := B And Not PadPrev;
  PadPrev := B;
  If (MenuUp <> 0) Or (WinQueryActiveWindow(HWND_DESKTOP) <> Frame) Then Exit;
  { question "Nouvelle partie ?" }
  If (PadAsk <> 0) And (Paused = 0) Then PadAsk := 0;
  If PadAsk <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_VIEW)) <> 0 Then
    Begin
      PadAsk := 0; Paused := 0;
      AutoAll := 0;
      Report(2);
      NewGame(Lv0);
      SetMarks;
      Redraw;
    End
    Else If (Nw And (GB_B Or GB_MENU)) <> 0 Then Command(CM_PAUSE);
    Exit;
  End;
  If (PadAskPend <> 0) And ((State = S_PLAY) Or (State = S_READY)) Then
  Begin
    PadAskNew;
    Exit;
  End;
  If Paused <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_MENU)) <> 0 Then Command(CM_PAUSE)
    Else If (Nw And GB_VIEW) <> 0 Then PadAskNew;
    Exit;
  End;
  { ecran titre ou partie finie : A, Menu ou Affichage commence }
  If (State = S_TITLE) Or (State = S_OVER) Or (State = S_END) Then
  Begin
    If (Nw And (GB_A Or GB_VIEW Or GB_MENU)) <> 0 Then
    Begin
      AutoAll := 0;
      NewGame(Lv0);
      SetMarks;
      Redraw;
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
    If GameRunning Then PadAskNew
    Else
    Begin
      AutoAll := 0;
      NewGame(Lv0);
      SetMarks;
      Redraw;
    End;
    Exit;
  End;
  If AutoAll <> 0 Then Exit;
  { portes : B rouge, Y jaune, A vert ; X, LB, RB la plus proche }
  If (Nw And GB_B) <> 0 Then DoorKey(0);
  If (Nw And GB_Y) <> 0 Then DoorKey(1);
  If (Nw And GB_A) <> 0 Then DoorKey(2);
  If (Nw And (GB_X Or GB_LB Or GB_RB)) <> 0 Then DoorKey(-1);
  { direction : croix d'abord, puis stick (l'axe le plus incline) }
  H := GpSt[10]; D := -1;
  If ((B And GB_LEFT) <> 0) Or ((H >= 5) And (H <= 7)) Then D := 1
  Else If ((B And GB_RIGHT) <> 0) Or ((H >= 1) And (H <= 3)) Then D := 0;
  If ((B And GB_UP) <> 0) Or (H = 0) Then D := 3
  Else If ((B And GB_DOWN) <> 0) Or (H = 4) Then D := 2;
  If D < 0 Then
  Begin
    X := GpSt[2]; Y := GpSt[3];
    If (Abs(X) > GP_DZ) Or (Abs(Y) > GP_DZ) Then
    Begin
      If Abs(X) >= Abs(Y) Then
      Begin
        If X < 0 Then D := 1 Else D := 0;
      End
      Else If Y > 0 Then D := 3 Else D := 2;
    End;
  End;
  If D >= 0 Then Arrow(D);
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
      VK_LEFT : Begin Arrow(1); Exit; End;
      VK_RIGHT : Begin Arrow(0); Exit; End;
      VK_UP : Begin Arrow(3); Exit; End;
      VK_DOWN : Begin Arrow(2); Exit; End;
      VK_NEWLINE, VK_ENTER :
        Begin
          If (State = S_TITLE) Or (State = S_OVER) Or (State = S_END) Then
          Begin
            AutoAll := 0;
            NewGame(Lv0);
            SetMarks;
          End;
          Exit;
        End;
      VK_SPACE :
        Begin
          If State = S_TITLE Then Arrow(0) Else DoorKey(-1);
          Exit;
        End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case Chr(Ch) Of
      'r', 'R', '1', '&' : DoorKey(0);
      'j', 'J', '2', #130 : DoorKey(1);
      'v', 'V', '3', '"' : DoorKey(2);
      ' ' : If State = S_TITLE Then Arrow(0) Else DoorKey(-1);
      'p', 'P' : Command(CM_PAUSE);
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
    WM_TIMER :
      If Lo16(Mp1) = 1 Then
      Begin
        If Modal = 0 Then PadPoll;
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
  TOk, TBad, TNum : LongInt;

Procedure Bad(S : String);
Begin
  Inc(TBad);
  Log('  erreur : ' + S);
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

{ partie d'essai : niveau N, pas de chats en route }
Procedure TestStart(N : LongInt);
Var K : LongInt;
Begin
  AutoAll := 0;
  NewGame(N);
  State := S_PLAY; StT := 0;
  For K := 1 To NCat Do
  Begin
    AWait[K] := 30000; ACaught[K] := 1;
  End;
End;

{ un chat d'essai entre en jeu }
Procedure Wake(K : LongInt);
Begin
  AWait[K] := 0; ACaught[K] := 0;
End;

Procedure Steps(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do GameStep;
End;

{ la souris marche dans la direction D jusqu'a s'arreter (N pas au plus) }
Procedure Walk(D, N : LongInt);
Var K : LongInt;
Begin
  Want := D;
  For K := 1 To N Do
  Begin
    GameStep;
    If (State <> S_PLAY) Or ((ADX[0] = 0) And (ADY[0] = 0) And (K > 1)) Then Break;
  End;
End;

Procedure RunTests;
Var K, C, N, X, Y, Reach, Crumbs, S0, Games, MaxLv, Tot, Gm0, Tr0, FnTr, Px1, Px2 : LongInt; S : String;
Begin
  Log('MOUSETRP /TEST : Trappe de souris');
  TOk := 0; TBad := 0; TNum := 0;
  DecodeSprites;
  { 1. labyrinthe }
  For Y := 0 To MH - 1 Do
    If Length(Maze[Y]) <> MW Then Bad('rangee ' + IStr(Y) + ' : ' + IStr(Length(Maze[Y])) + ' caracteres');
  Level := 0; LoadLevel; ResetActors;
  For X := 0 To MW - 1 Do
    If (Tile[X] = T_FLOOR) Or (Tile[(MH - 1) * MW + X] = T_FLOOR) Then Bad('bord ouvert en haut ou en bas');
  For Y := 0 To MH - 1 Do
    If (Tile[Y * MW] = T_FLOOR) Or (Tile[Y * MW + MW - 1] = T_FLOOR) Then Bad('bord ouvert a gauche ou a droite');
  For K := 0 To NDoor - 1 Do DoorH[K] := 1;
  BfsInit; BfsAdd(StartY * MW + StartX); BfsGo(0);
  Reach := 0; Crumbs := 0;
  For C := 0 To NCell - 1 Do
    If Tile[C] = T_FLOOR Then
    Begin
      If Bfs[C] < 9999 Then Inc(Reach) Else Bad('case ' + IStr(C Mod MW) + ',' + IStr(C Div MW) + ' isolee');
      If Item[C] = I_CRUMB Then Inc(Crumbs);
    End;
  If NLeft <> Crumbs + NCheese Then Bad('compte des miettes ' + IStr(NLeft));
  For K := 0 To NCat - 1 Do
    If Not IsFloor(CatX0[K], CatY0[K]) Then Bad('depart du chat ' + IStr(K + 1));
  For K := 0 To NBone - 1 Do
    If Item[BoneY0[K] * MW + BoneX0[K]] <> I_BONE Then Bad('os ' + IStr(K + 1));
  Verdict('labyrinthe 28 x 20 ferme, ' + IStr(Reach) + ' cases atteintes, ' + IStr(Crumbs) + ' miettes, ' +
          IStr(NCheese) + ' fromages, ' + IStr(NBone) + ' os');
  { 2. portes }
  N := 0;
  For K := 0 To NDoor - 1 Do
  Begin
    X := DoorX[K]; Y := DoorY[K];
    If Not IsFloor(X, Y) Then Bad('porte ' + IStr(K + 1) + ' dans un mur');
    If Not (IsFloor(X + 1, Y) Or IsFloor(X, Y + 1)) Then Bad('porte ' + IStr(K + 1) + ' inutile');
    If IsFloor(X + 1, Y) And IsFloor(X, Y + 1) Then Inc(N);
  End;
  { porte 1 (7,6 du prototype) couchee : ferme le bas, dans les deux sens }
  If Not Blocked(6, 5, 2) Then Bad('porte couchee : le bas reste ouvert');
  If Not Blocked(6, 6, 3) Then Bad('porte couchee : on entre par dessous');
  If Blocked(6, 5, 0) Or Blocked(7, 5, 1) Then Bad('porte couchee : la droite est fermee');
  ToggleDoor(0);
  If Blocked(6, 5, 2) Or Blocked(6, 6, 3) Then Bad('porte debout : le bas reste ferme');
  If Not Blocked(6, 5, 0) Or Not Blocked(7, 5, 1) Then Bad('porte debout : la droite reste ouverte');
  ToggleDoor(0);
  S0 := 0;
  For K := 0 To NDoor - 1 Do S0 := S0 + DoorH[K];
  ToggleColor(0);
  N := 0;
  For K := 0 To NDoor - 1 Do
    If (DoorC[K] = 0) And (DoorH[K] <> 0) Then Bad('porte rouge ' + IStr(K + 1) + ' pas basculee')
    Else If (DoorC[K] <> 0) And (DoorH[K] = 0) Then Bad('porte ' + IStr(K + 1) + ' basculee a tort');
  ToggleColor(0);
  PlaceActor(0, 1, 1);
  If NearestDoor <> -1 Then Bad('porte a portee depuis le depart');
  PlaceActor(0, 5, 5);
  If NearestDoor <> 0 Then Bad('porte la plus proche de (5,5) : ' + IStr(NearestDoor));
  { demi-tour d'un chat qui traversait le bord qu'une porte ferme }
  ToggleDoor(0);              { debout : le bas est ouvert }
  PlaceActor(1, 6, 6); StartMove(1, 3, 8); AProg[1] := 2;
  ToggleDoor(0);              { couchee : le bas se ferme }
  If (AY[1] <> 5) Or (ADY[1] <> 1) Or (AProg[1] <> 6) Then Bad('chat pas renvoye par la porte');
  Verdict('portes : pivot, deux sens, couleurs, la plus proche, demi-tour');
  { 3. deplacements et regles }
  TestStart(0);
  S0 := Score;
  Walk(0, 300);
  If (AX[0] <> 26) Or (AY[0] <> 1) Then Bad('la souris s''arrete en ' + IStr(AX[0]) + ',' + IStr(AY[0]));
  If Score - S0 < 250 Then Bad('miettes : ' + IStr(Score - S0) + ' points');
  TestStart(0);
  C := 2 * MW + 1; Item[C] := I_CHEESE;
  S0 := Score; Want := 2; Steps(MouseLen + 1);
  If Score - S0 <> 50 Then Bad('fromage : ' + IStr(Score - S0));
  TestStart(0);
  PlaceActor(0, 1, 16); Want := 2;
  Steps(MouseLen + 1);
  If DogT <= 0 Then Bad('l''os ne change pas la souris en chien');
  PlaceActor(0, 1, 17); Want := -1; CurD := -1;
  For K := 1 To NCat Do PlaceActor(K, 2 + K * 3, 17);
  Wake(1);
  PlaceActor(1, AX[0], AY[0]);
  S0 := Score; GameStep;
  If (ACaught[1] = 0) Or (Score - S0 < 200) Then Bad('le chien n''attrape pas le chat (' + IStr(Score - S0) + ')');
  Wake(2); PlaceActor(2, AX[0], AY[0]);
  S0 := Score; GameStep;
  If Score - S0 < 400 Then Bad('deuxieme chat : ' + IStr(Score - S0));
  DogT := 0; Chain := 0;
  Wake(3); PlaceActor(3, AX[0], AY[0]);
  N := Lives;
  GameStep;
  If State <> S_DEAD Then Bad('le chat n''attrape pas la souris');
  Steps(80);
  If (Lives <> N - 1) Or (State <> S_READY) Then Bad('vie perdue : ' + IStr(Lives) + ' etat ' + IStr(State));
  If (AX[0] <> StartX) Or (AY[0] <> StartY) Then Bad('la souris ne revient pas au depart');
  Verdict('souris, miettes, fromage, os, chien, chats attrapes, vie perdue');
  { 4. passage en sens contraire : un chat et la souris qui se croisent se touchent }
  TestStart(0);
  PlaceActor(0, 5, 1); StartMove(0, 0, MouseLen); CurD := 0;
  Wake(1); PlaceActor(1, 7, 1); AFace[1] := 1; StartMove(1, 1, 9);
  For K := 1 To 10 Do
    If State = S_PLAY Then GameStep;
  If State <> S_DEAD Then Bad('la souris et le chat se croisent sans se toucher');
  { fin de partie }
  TestStart(0);
  Lives := 1; Wake(1); PlaceActor(1, AX[0], AY[0]);
  GameStep; Steps(80);
  If State <> S_OVER Then Bad('pas de fin de partie sans vie (etat ' + IStr(State) + ')');
  Verdict('collisions en se croisant, fin de partie');
  { 5. les chats poursuivent la souris, une porte les arrete }
  CatLevel := 2;
  TestStart(9);
  Wake(1); N := 0;
  For K := 1 To 1500 Do
  Begin
    GameStep;
    If State <> S_PLAY Then
    Begin
      N := K;
      Break;
    End;
  End;
  If N = 0 Then Bad('un chat feroce n''attrape pas une souris immobile');
  TestStart(0);
  CatLevel := 1;
  { une porte (fictive) couchee en (1,11) ferme la colonne 1 : le chat qui
    poursuit la souris ne passe jamais de (1,11) a (1,12) }
  PlaceActor(0, 1, 13); Want := -1; CurD := -1;
  Wake(1); PlaceActor(1, 1, 10); AFace[1] := 2;
  DoorAt[11 * MW + 1] := 1; DoorH[0] := 1;
  X := CellOf(1);
  For K := 1 To 400 Do
  Begin
    GameStep;
    If State <> S_PLAY Then Break;
    Y := CellOf(1);
    If ((X = 11 * MW + 1) And (Y = 12 * MW + 1)) Or ((X = 12 * MW + 1) And (Y = 11 * MW + 1)) Then
      Bad('le chat passe une porte fermee');
    X := Y;
  End;
  DoorAt[11 * MW + 1] := 0;
  Verdict('poursuite (attrapee en ' + IStr(N) + ' pas), porte fermee infranchissable');
  CatLevel := 1;
  { 6. niveaux }
  TestStart(0);
  For C := 0 To NCell - 1 Do
    If (Item[C] = I_CRUMB) Or (Item[C] = I_CHEESE) Then Item[C] := I_NONE;
  Item[1 * MW + 2] := I_CRUMB; NLeft := 1;
  S0 := Score; Walk(0, 8);
  If State <> S_WON Then Bad('niveau pas reussi (etat ' + IStr(State) + ')');
  Steps(90);
  If (Level <> 1) Or (State <> S_READY) Or (Score - S0 < 1010) Then Bad('passage au niveau 2');
  If NCat <> 3 Then Bad('trois chats au niveau 2');
  TestStart(9);
  If NCat <> 4 Then Bad('quatre chats au niveau 10');
  For C := 0 To NCell - 1 Do
    If (Item[C] = I_CRUMB) Or (Item[C] = I_CHEESE) Then Item[C] := I_NONE;
  Item[1 * MW + 2] := I_CRUMB; NLeft := 1; LivesLost := 0;
  Walk(0, 8); Steps(90);
  If (State <> S_END) Or (Medal <> 1) Then Bad('victoire apres le niveau 10 (etat ' + IStr(State) + ', medaille ' +
                                                IStr(Medal) + ')');
  Verdict('niveau reussi, niveau suivant, quatre chats, victoire et trophee d''or');
  { 7. dessins : souris plus petite que les chats, couleurs distinctes }
  Px1 := 0; Px2 := 0;
  For K := 0 To SPR * SPR - 1 Do
  Begin
    If SprPx[SP_MSIDE * SPR * SPR + K] <> 0 Then Inc(Px1);
    If SprPx[SP_CSIDE * SPR * SPR + K] <> 0 Then Inc(Px2);
  End;
  If Px1 >= Px2 Then Bad('la souris n''est pas plus petite que le chat');
  For K := 0 To NSpr * SPR - 1 Do
    If Length(SprRow[K]) <> SPR Then Bad('image ' + IStr(K Div SPR) + ' rangee ' + IStr(K Mod SPR));
  N := 0;
  For K := 0 To SPR * SPR - 1 Do
    If SprPx[SP_MSIDE * SPR * SPR + K] = 7 Then Inc(N);
  If N < 6 Then Bad('oreille rose de la souris');
  Verdict('dessins : souris ' + IStr(Px1) + ' points, chat ' + IStr(Px2) + ' points, ' + IStr(N) + ' points roses');
  { 8. demonstration : l'ordinateur joue trois parties }
  Games := 0; MaxLv := 0; Tot := 0;
  For N := 1 To 2 Do
  Begin
    Seed := 1000 + N * 77;
    AutoAll := 1; CatLevel := 1;
    NewGame(0);
    K := 0;
    While (K < 12000) And (State <> S_OVER) And (State <> S_END) Do
    Begin
      GameStep;
      Inc(K);
    End;
    Inc(Games);
    Tot := Tot + Score;
    If Level + 1 > MaxLv Then MaxLv := Level + 1;
    Log('  partie ' + IStr(N) + ' : ' + IStr(Score) + ' points, niveau ' + IStr(Level + 1) + ', ' + IStr(K) + ' pas');
  End;
  AutoAll := 0;
  If MaxLv < 2 Then Bad('la demonstration ne passe aucun niveau');
  Verdict('demonstration : ' + IStr(Games) + ' parties, ' + IStr(Tot Div Games) + ' points en moyenne, niveau ' +
          IStr(MaxLv) + ' atteint');
  { 9. GAMERS.DLL }
  GmLoad;
  If GmMod = 0 Then Log('  (GAMERS.DLL absente : essais de la DLL sautes)')
  Else
  Begin
    TestMode := 0; SoundOn := 0;
    FnTr := ProcOf(GmMod, 'GmTrophies');
    Tr0 := DllCall(FnTr, 1, 0, 0, 0);
    Gm0 := GmBest;
    CatLevel := 1;
    NewGame(9);
    If GmId < 0 Then Bad('GmGameStart');
    State := S_PLAY;
    For K := 1 To NCat Do AWait[K] := 30000;
    For C := 0 To NCell - 1 Do
      If (Item[C] = I_CRUMB) Or (Item[C] = I_CHEESE) Then Item[C] := I_NONE;
    Item[1 * MW + 2] := I_CRUMB; NLeft := 1; LivesLost := 0;
    Score := Gm0 + 12345;
    Walk(0, 8); Steps(90);
    If State <> S_END Then Bad('partie gagnee');
    If DllCall(FnTr, 1, 0, 0, 0) <> Tr0 + 1 Then Bad('GmAward : trophee d''or');
    If GmBest < Gm0 + 12345 Then Bad('GmGameEnd : record ' + IStr(GmBest));
    TestMode := 1;
    Verdict('GAMERS.DLL : partie, trophee d''or, record ' + NStr(GmBest) + ' (joueur ' + PlayerNm + ')');
  End;
  S := IStr(TOk) + '/' + IStr(TNum);
  Log('MOUSETRP /TEST : ' + S + ' essais reussis');
  Log('MOUSETRP /TEST : fin');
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
  MItem(MIS_TEXT, 0, CM_PAUSE, 'P~ause' + #9 + 'P');
  MSep;
  MItem(MIS_TEXT, 0, CM_STATS, '~Statistiques de jeu...');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_SPD0, 'Jeu ~lent');
  MItem(MIS_TEXT, 0, CM_SPD1, 'Jeu ~normal');
  MItem(MIS_TEXT, 0, CM_SPD2, 'Jeu ~rapide');
  MSep;
  MItem(MIS_TEXT, 0, CM_CAT0, 'Chats ~calmes');
  MItem(MIS_TEXT, 0, CM_CAT1, 'Chats n~ormaux');
  MItem(MIS_TEXT, 0, CM_CAT2, 'Chats ~f' + #130 + 'roces');
  MSep;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_TEXT, 0, CM_DEMO, '~D' + #130 + 'monstration');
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
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_CAST, '~Personnages et objets');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Trappe de souris');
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
  Msg := ''; LastMsg := '-'; Banner := ''; Banner2 := ''; Tick := 0; Client := 0; Frame := 0; Frm := 0;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Modal := 0; Paused := 0; AutoAll := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; Speed := 1; CatLevel := 1; Best := 0;
  MdmFn := 0; FontH := 0; Lv0 := 0; PadOk := 0; PadUse := 0; PadAsk := 0; PadOff := 0; PadConn := 0;
  GmId := -1; GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; FnGmBest := 0; FnGmPlayer := 0;
  Reported := 1; State := S_TITLE; TitleT := 0; PopT := -1; NCat := 3; Level := 0; Lives := 3; Score := 0;
  PanelDirty := 1; AllDirty := 1; BackDirty := 1; NLeft := 0; NCheeseGot := 0; DogT := 0; DogLen := 1;
  SetClip(0, 0, BW - 1, BH - 1);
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
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
  End;
  If TestMode <> 0 Then
  Begin
    SoundOn := 0;
    RunTests;
    Halt(0);
  End;
  DecodeSprites;
  MakeSounds;
  MdmInit;
  GmLoad;
  If GmMod <> 0 Then Best := GmBest;
  PadUse := 1; PadVib := 1; PadIdx := 0;
  PadConn := 0; PadPrev := 0; PadPend := 0; PadAsk := 0; PadAskPend := 0; PadOff := 0;
  RumbleT := 0; RumbleBig := 0;
  PadLoad;
  If PadOk = 0 Then PadUse := 0
  Else
  Begin
    FillChar(GpSt, SizeOf(GpSt), 0);
    If (DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0) = 0) And (GpSt[0] = 1) Then
    Begin
      PadConn := 1;
      PadPrev := GpSt[1] And $FFFF;
    End;
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  Level := Lv0;
  LoadLevel;
  InitPal;
  Dummy := WinRegisterClass(Hab, Z('MOUSETRP'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('MOUSETRP'), Z2('Trappe de souris'), 0, 0, 0,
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
  If AutoAll <> 0 Then
  Begin
    NewGame(Lv0);
    Msg := 'D' + #130 + 'monstration : l''ordinateur joue (Options, D' + #130 + 'monstration pour arr' + #136 + 'ter).';
  End
  Else Msg := 'Fl' + #138 + 'che ou Entr' + #130 + 'e : nouvelle partie ; F1 : r' + #138 + 'gles du jeu.';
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
    Dummy := DllCall(FnClose, 0, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
