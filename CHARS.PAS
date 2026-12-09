{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CHARS - Bataille de chars, jeu de chars d'assaut vus de
                dessus pour le Presentation Manager d'OS2-Zero (dossier
                Jeux du bureau), seul contre l'ordinateur ou a deux en
                ligne par le Serveur de jeux.
}

Program CHARS;

{$R-,S-,I-}

{ Compilation : OS2PC CHARS.PAS   (produit CHARS.EXE)

  Realisation originale d'OS2-Zero dans le genre des jeux de chars en
  labyrinthe des consoles 8 bits : les dessins (chars, briques, acier,
  eau, buissons, glace, quartier general au drapeau, bonus), les 24
  niveaux, la carte du duel et les sons sont propres a ce jeu et ecrits
  dans ce source.

  Le terrain
  ----------
  - Carte de 13 x 13 tuiles ; chaque tuile est faite de 2 x 2 quarts de
    7 x 7 points (26 x 26 quarts, 182 x 182 points, affiches deux fois
    plus grands : 364 x 364). Un quart est vide, brique, acier, eau,
    buissons, glace ou quartier general.
  - Briques : un obus les casse quart par quart (les deux quarts qu'il
    touche de front). Acier : arrete les obus, sauf ceux d'un char dont
    l'arme est au niveau 3. Eau : infranchissable pour les chars, les
    obus passent dessus. Buissons : chars et obus passent dessous (les
    buissons sont dessines par-dessus les chars). Glace : le char du
    joueur glisse encore un peu apres avoir lache la direction.
  - Le quartier general (QG, un bunker au drapeau) est en bas au milieu,
    entoure d'un mur de briques. Un obus qui le touche (meme un obus du
    joueur) le detruit : la partie est perdue.
  - Les niveaux sont ecrits plus bas (LevMap) : 13 chaines de 13
    caracteres par niveau ; '.' vide, '#' brique, 'n' 'u' '[' ']'
    demi-tuile de briques (haut, bas, gauche, droite), '@' acier, 'N'
    'U' et les deux accolades demi-tuile d'acier, '~' eau, '%' buissons, '-' glace. Le
    QG, son mur et les points d'apparition sont ajoutes par le jeu.

  Les chars
  ---------
  - Le joueur (char dore) se deplace dans les quatre directions et tire
    un obus a la fois. En tournant, le char se cale sur la grille des
    quarts (7 points), ce qui lui permet de passer entre les murs.
  - 20 chars ennemis par niveau, au plus 4 a l'ecran (5 au niveau
    difficile), qui apparaissent tour a tour aux trois points du haut
    (une etincelle annonce leur arrivee). Le compteur du panneau montre
    ceux qui restent a venir. Quatre sortes : char leger (gris, 100
    points), char rapide (bleu, 200), char a tir rapide (orange, obus
    rapides, 300) et char blinde (4 coups, sa couleur change a chaque
    coup, 400). La composition de chaque niveau est dans LevFoe.
  - Les 4e, 11e et 18e chars ennemis clignotent en rouge : les toucher
    fait apparaitre un bonus.
  - Les ennemis roulent au hasard, avec une preference pour le QG et
    pour le joueur ; bloques par des briques, ils tirent pour se frayer
    un chemin.
  - Le joueur a 3 vies (5 au niveau facile) et une vie de plus tous les
    20 000 points ; en reapparaissant, il est protege 3 secondes.

  Les bonus (ils clignotent ; on les prend en roulant dessus, 500 points)
  ---------
    Etoile    l'arme monte d'un niveau : 1 obus rapides, 2 deux obus a la
              fois, 3 les obus cassent l'acier (perdu avec la vie)
    Bouclier  le char est invulnerable 10 secondes
    Rempart   le mur du QG devient d'acier pendant 20 secondes (il
              clignote avant de redevenir de briques, entier)
    Bombe     detruit tous les chars ennemis de l'ecran
    Sablier   les ennemis sont figes 10 secondes
    Char      une vie de plus

  Fin de niveau : quand les 20 chars sont detruits, un tableau compte
  les chars de chaque sorte et leurs points, puis le niveau suivant
  commence. Apres le 24e niveau, la partie est gagnee.

  Jeu en ligne (Partie -> Jouer en ligne...)
  ------------------------------------------
  Duel a deux par le Serveur de jeux d'OS2-Zero (GAMESRV.EXE, protocole
  GNP/1, TCP 7700). GAMENET.DLL n'est chargee qu'a ce moment
  (DosLoadModule, fonctions par nom appelees par DllCall) ; sa boite
  "Jouer en ligne" (GnLobby, identifiant 'CHARS', 2 places) demande le
  serveur, le joueur et le mot de passe (ou une clef .GSK, ou rien pour
  un invite) et rend la main quand l'adversaire est la ; la minuterie du
  jeu ne fait rien pendant la boite.
  - Carte de duel (DuelMap) a symetrie centrale : un QG en bas (place 0,
    char dore) et un en haut (place 1, char vert). Chaque joueur voit son
    propre QG en bas : l'image de la place 1 est tournee d'un demi-tour
    (ses fleches aussi).
  - On gagne en detruisant le QG adverse ou en detruisant 5 fois le char
    adverse (5 vies chacun ; 1 000 points par char touche, 5 000 pour le
    QG). Un bonus apparait au milieu toutes les 16 secondes (Rempart :
    protege le QG de celui qui le prend ; Sablier : fige l'adversaire 5
    secondes ; Bombe : touche l'adversaire s'il n'est pas protege).
  - Modele autoritaire : la place 0 (l'hote) fait toute la partie.
    L'invite envoie ses commandes, l'hote envoie l'etat. Paquets (donnees
    de GnSend, premier octet = sorte) :
      'I' invite -> hote, a chaque changement et au moins tous les 4 pas
          (160 ms) : [1] direction (0 haut, 1 droite, 2 bas, 3 gauche,
          255 aucune), [2] tir (0/1).
      'S' hote -> invite, a chaque pas (25 par seconde) : [1..2] numero,
          [3] etat, [4] vies 0, [5] vies 1, [6..9] points 0, [10..13]
          points 1, [14] arme 0, [15] arme 1, [16] QG (bit 0 : QG 0
          detruit, bit 1 : QG 1 detruit, bits 2 et 3 : remparts),
          [17..18] evenements (un bit par son), [19] bonus (255 aucun),
          [20] x, [21] y, [22] gagnant (255 aucun), [23] raison, puis les
          chars (nombre, puis 7 octets : numero, x, y, direction + 4 *
          roule + 8 * image des chenilles, sorte, drapeaux (1 bouclier, 2
          porteur de bonus, 4 fige, 8 apparition), blindage ou age de
          l'etincelle), les obus (nombre, puis x, y, direction), les
          explosions (nombre, puis x, y, age, grande) et les quarts
          changes depuis le paquet precedent (nombre sur 2 octets, puis 3
          octets : numero du quart sur 2 octets, valeur) ; un paquet
          depasse rarement 300 octets et jamais 900 (le reste des quarts
          part au paquet suivant).
      'O' fin : [1] gagnant (0, 1 ou 2 pour nul), [2] raison (0 QG, 1
          vies, 2 abandon). L'invite qui abandonne envoie 'O' (gagnant 0,
          raison 2).
    La trame $93 (adversaire parti) donne la victoire. La reception
    (GnNext) ne bloque jamais : 16 trames au plus par tic. A la fin,
    chacun envoie son resultat (GnResult : 0 perdu, 1 gagne, 2 nul) puis
    ferme (GnClose). Pas de pause en ligne ; F2 propose d'abandonner. Si
    la fenetre de l'hote n'est pas active ou qu'une boite est ouverte, la
    partie continue (rien n'est dessine).

  Fenetre de Presentation Manager avec les menus et l'apparence d'OS/2
  (Partie, Options, Manette, Aide) : le terrain (image en memoire de
  182 x 182 points agrandie deux fois, recopiee par GpiDrawBits) et a
  droite un panneau gris d'OS/2 (points, record, niveau, vies, chars a
  venir, arme, bonus en cours ; en ligne : les deux joueurs), barre
  d'etat en bas. Le jeu avance au temps reel : un pas = 40 ms (minuterie
  de PM), jusqu'a 4 pas de rattrapage ; rien ne bloque la fenetre.

  Clavier : fleches (rouler ; le char s'arrete quand la fleche est
  relachee, et une minuterie suit aussi la repetition du clavier si le
  relachement n'arrive pas), Espace ou Ctrl (tirer), Entree (commencer), P ou
  Echap (pause), F2 (nouvelle partie ; en ligne : abandonner), F1
  (regles).
  Options : niveau facile, normal, difficile ; son ; demonstration
  (l'ordinateur conduit le char du joueur).

  Manette de jeu (menu Manette) : GAMEPAD.DLL est chargee au demarrage
  par DosLoadModule (fonctions cherchees par nom : GpOpen, GpClose,
  GpCount, GpPoll, GpInfo, GpRumble, GpHostCount) ; sans elle, ou sans
  manette branchee, le jeu se joue au clavier (menu Manette grise, sauf
  "Etat de la manette..."). Croix ou stick gauche : rouler (le char
  roule sur une grille : pas de reglage de sensibilite) ; A ou gachette
  droite : tirer ; Menu (Start) : pause, ou commencer ; A : commencer ou
  rejouer ; Affichage (View/Back) : nouvelle partie (confirmee par A ;
  B ou Menu : non). Vibrations : forte quand le char du joueur est
  detruit ou le QG touche, petite pour un char ennemi detruit, legere
  pour un bonus. Manette debranchee pendant la partie : pause (pas en
  ligne). Reglages : utiliser la manette, vibrations, manette 1 a 4.

  GAMERS.DLL (statistiques du joueur, dossier Jeux) est chargee par
  DosLoadModule (le jeu s'en passe si elle manque) : GmGameStart au debut
  d'une partie, GmGameEnd a la fin (gagnee, perdue, abandonnee), GmAward
  (trophee : or pour les 24 niveaux, argent a partir du niveau 12, bronze
  a partir du niveau 6 ; en ligne, une victoire donne l'or sans char
  perdu, l'argent avec 2 au plus, le bronze sinon), GmBestScore pour le
  record affiche. Rien n'est compte pendant la demonstration.

  Parametres : /SEED:n ; /NIVEAU:n (commencer au niveau n) ; /AUTO
  (demonstration) ; /NOSOUND ; /TEST (essais sans fenetre, resultats sur
  le port serie COM1 : les 24 niveaux et la carte du duel, collisions,
  glace, briques cassees par quart, acier, QG, chars ennemis et
  blindage, bonus, fin de niveau, paquets du jeu en ligne, parties
  conduites par l'ordinateur). Sans MDM.DLL, le jeu est muet. }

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
  VK_NEWLINE = $08; VK_CTRL = $0A; VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_PAUSE = 102; CM_QUIT = 103; CM_ONLINE = 104;
  CM_LV0 = 201; CM_LV1 = 202; CM_LV2 = 203; CM_SOUND = 205; CM_DEMO = 206;
  CM_RULES = 301; CM_KEYS = 302; CM_ABOUT = 303;
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, zone morte du stick }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 12000;
  { jeu en ligne }
  NET_DATA = $A0; NET_PEERLEFT = $93;

  { terrain : 26 x 26 quarts de 7 points }
  NC = 26; CS = 7; LW = 182;
  FW = 364; FH = 364;            { terrain affiche (deux fois plus grand) }
  PX0 = 372; PW = 152;           { panneau a droite du terrain }
  BW = 524; BH = 364; OX = 8; OY = 8;
  CWant = 540; CHWant = 404;
  NLev = 24;
  { quarts }
  CL_EMPTY = 0; CL_BRICK = 1; CL_STEEL = 2; CL_WATER = 3; CL_BUSH = 4; CL_ICE = 5; CL_BASE = 6;
  { sortes de chars }
  K_P1 = 0; K_P2 = 1; K_BASIC = 2; K_FAST = 3; K_RAPID = 4; K_ARMOR = 5;
  MaxT = 8; MaxS = 24; MaxXp = 24; MaxPop = 8; MaxChg = 700;
  { etats }
  S_TITLE = 0; S_INTRO = 1; S_PLAY = 2; S_TALLY = 3; S_OVER = 4; S_WIN = 5;
  { bonus }
  B_STAR = 0; B_SHIELD = 1; B_WALL = 2; B_BOMB = 3; B_FREEZE = 4; B_LIFE = 5;
  DuelLives = 5;

  { palette }
  C_GND = 0; C_BRK = 1; C_BRKH = 2; C_BRKD = 3; C_MORT = 4;
  C_STL = 5; C_STLH = 6; C_STLD = 7; C_STLC = 8;
  C_WAT = 9; C_WATH = 10; C_WATD = 11; C_BUSH = 12; C_BUSHD = 13; C_BUSHH = 14;
  C_ICE = 15; C_ICEH = 16; C_ICED = 17;
  C_BLACK = 18; C_WHITE = 19; C_RED = 20; C_YEL = 21; C_ORA = 22; C_BLUE = 23; C_GRN = 24; C_GRAY = 25;
  C_DGRAY = 26; C_LGRAY = 27; C_TRD = 28; C_TRL = 29;
  C_TK = 30;                     { 10 jeux de 3 couleurs (a, b, c) des chars }
  C_EXP1 = 60; C_EXP2 = 61; C_EXP3 = 62; C_EXP4 = 63; C_SHELL = 64; C_SPARK = 65; C_GND2 = 66;
  C_PANEL = 70; C_PDARK = 71; C_PWHITE = 72; C_PBLACK = 73; C_PNAVY = 74; C_PLCD = 75; C_PRED = 76;
  C_PGREEN = 77; C_GOLD = 78; C_SHADOW = 79;

  SndRate = 11025;
  SN_FIRE = 0; SN_BRICK = 1; SN_STEEL = 2; SN_SMALL = 3; SN_BIG = 4; SN_BONUS = 5; SN_TAKE = 6; SN_LIFE = 7;
  SN_START = 8; SN_OVER = 9; SN_PAUSE = 10; SN_WIN = 11; SN_HQ = 12;

  { directions : 0 haut, 1 droite, 2 bas, 3 gauche }
  DX : Array[0..3] Of LongInt = (0, 1, 0, -1);
  DY : Array[0..3] Of LongInt = (-1, 0, 1, 0);

  { dessins des chars (pointes vers le haut, 14 x 14) : a couleur, b ombre,
    c clair, k noir, t chenille (rayee selon l'avance) }
  NSpr = 5;
  TankRow : Array[0..69] Of String[14] = (
    '......cb......',      { 0 : char du joueur (dore ou vert) }
    '......cb......',
    'ttt...cb...ttt',
    'tttcaacbaabttt',
    'tttcbbcbbbbttt',
    'tttcbccccbbttt',
    'tttcbcaaabbttt',
    'tttcbcaaabbttt',
    'tttcbcaabbbttt',
    'tttcbbbbbbbttt',
    'tttcaaaaaabttt',
    'tttcaaaaaabttt',
    'tttbbbbbbbbttt',
    'ttt........ttt',
    '......cb......',      { 1 : char leger }
    '......cb......',
    'ttt...cb...ttt',
    'tttcccccccbttt',
    'tttckkcbkkbttt',
    'tttckccccbbttt',
    'tttckcaaakbttt',
    'tttckcaaakbttt',
    'tttckbbbbkbttt',
    'tttckkkkkkbttt',
    'tttcaaaaaabttt',
    'tttcababaabttt',
    'tttbbbbbbbbttt',
    'ttt........ttt',
    '......cb......',      { 2 : char rapide }
    '......cb......',
    'tt....cb....tt',
    'tt..ccbcbb..tt',
    'tt.caacbaab.tt',
    'ttcaabcbbaabtt',
    'ttcabcaaababtt',
    'ttcabcaaababtt',
    'ttcaabbbbbabtt',
    'ttcaaaaaaaabtt',
    'tt.baaaaaab.tt',
    'tt..bbbbbb..tt',
    'tt..........tt',
    'tt..........tt',
    '.....kcbk.....',      { 3 : char a tir rapide }
    '......cb......',
    'ttt...cb...ttt',
    'tttcaacbaabttt',
    'tttcbbcbbbbttt',
    'tttcbkcckbbttt',
    'tttcbcaaabbttt',
    'tttcbcaaabbttt',
    'tttcbkaakbbttt',
    'tttcbbbbbbbttt',
    'tttcaaaaaabttt',
    'tttcbabababttt',
    'tttbbbbbbbbttt',
    'ttt........ttt',
    '.....cbcb.....',      { 4 : char blinde, double canon }
    '.....cbcb.....',
    'ttt..cbcb..ttt',
    'tttcacbcbabttt',
    'tttcbbbbbbbttt',
    'tttcbccccbbttt',
    'tttcbcaaabbttt',
    'tttcbcaaabbttt',
    'tttcbbbbbbbttt',
    'tttcacacaabttt',
    'tttcaaaaaabttt',
    'tttcacacaabttt',
    'tttbbbbbbbbttt',
    'ttt........ttt');

  { quartier general : bunker au drapeau, puis en ruine (14 x 14) ; k noir,
    w blanc, r rouge, d gris fonce, g gris clair, s gris moyen }
  BaseRow : Array[0..27] Of String[14] = (
    '.....k........',
    '.....kwwrr....',
    '.....kwrrrr...',
    '.....krrrrrr..',
    '.....krrr.....',
    '.....k........',
    '..ddddkdddd...',
    '.dggggggggggd.',
    '.dgkkgggkkggd.',
    'dggggggggggggd',
    'dgsgsgsgsgsgsd',
    'dssssssssssssd',
    'dsdssdssdssdsd',
    '.dddddddddddd.',
    '..............',
    '..............',
    '..............',
    '..............',
    '..............',
    '.....k........',
    '......k.......',
    '....r..k......',
    '..d.rr..d.....',
    '.dsd..ds.d.d..',
    'dsgsddsgdsdsd.',
    'dssgsdssgsssd.',
    'dsdsssdsdssgsd',
    '.dddddddddddd.');

  { bonus (12 x 12, dans un cadre de 14 x 14) : y jaune, o orange, u bleu,
    w blanc, k noir, d gris fonce, g gris clair, n vert, r rouge }
  BonRow : Array[0..71] Of String[12] = (
    '.....yy.....',        { etoile }
    '.....yy.....',
    '....yooy....',
    'yyyyyooyyyyy',
    '.yooooooooy.',
    '..yooooooy..',
    '...yooooy...',
    '...yooooy...',
    '..yooyyooy..',
    '..yoy..yoy..',
    '.yy......yy.',
    '............',
    '.uuuuuuuuuu.',        { bouclier }
    'uwwwwwwwwwwu',
    'uwwwwuuwwwwu',
    'uwwwwuuwwwwu',
    'uwuuuuuuuuwu',
    'uwuuuuuuuuwu',
    'uwwwwuuwwwwu',
    '.uwwwuuwwwu.',
    '.uwwwuuwwwu.',
    '..uwwuuwwu..',
    '...uwwwwu...',
    '....uuuu....',
    '.d.dd.dd.d..',        { rempart }
    '.dddddddddd.',
    '.dggggggggd.',
    '.dgwggggwgd.',
    '.dggggggggd.',
    '.dddddddddd.',
    '.dggdggdggd.',
    '.dggdggdggd.',
    '.dddddddddd.',
    '.dgdggdggdd.',
    '.dgdggdggdd.',
    '.dddddddddd.',
    '........ry..',        { bombe }
    '.......r.y..',
    '......k.....',
    '.....kk.....',
    '...kkkkkk...',
    '..kkkkkkkk..',
    '.kkwkkkkkkk.',
    '.kwkkkkkkkk.',
    '.kkkkkkkkkk.',
    '.kkkkkkkkkk.',
    '..kkkkkkkk..',
    '...kkkkkk...',
    '.dddddddddd.',        { sablier }
    '..d......d..',
    '..dyyyyyyd..',
    '...dyyyyd...',
    '....dyyd....',
    '.....dd.....',
    '.....dd.....',
    '....d..d....',
    '...d.yy.d...',
    '..d.yyyy.d..',
    '..dyyyyyyd..',
    '.dddddddddd.',
    '.....kk.....',        { char (une vie) }
    '.....kk.....',
    'dd...kk...dd',
    'ddnnnkknnndd',
    'ddnwwnnnnndd',
    'ddnwnnnnnndd',
    'ddnnnnnnnndd',
    'ddnnnnnnnndd',
    'ddnnnnnnnndd',
    'ddnnnnnnnndd',
    'dd........dd',
    '............');

  { composition des 20 chars ennemis de chaque niveau : legers, rapides,
    tir rapide, blindes }
  LevFoe : Array[0..NLev * 4 - 1] Of LongInt = (
    18, 2, 0, 0,   14, 4, 2, 0,   12, 4, 2, 2,   10, 5, 3, 2,   8, 6, 3, 3,   6, 6, 4, 4,
    6, 4, 6, 4,    4, 6, 6, 4,    4, 4, 6, 6,    2, 6, 6, 6,    10, 4, 4, 2,  6, 8, 2, 4,
    4, 6, 4, 6,    2, 8, 4, 6,    2, 4, 8, 6,    0, 6, 8, 6,    4, 4, 4, 8,   2, 6, 4, 8,
    0, 6, 6, 8,    0, 4, 6, 10,   2, 8, 2, 8,    0, 8, 4, 8,    0, 4, 8, 8,   0, 2, 6, 12);

  { les 24 niveaux (13 x 13 tuiles) }
  LevMap : Array[0..NLev * 13 - 1] Of String[13] = (
    '.............',   { niveau 1 }
    '.#n#.#.#.#n#.',
    '.n.#.#.#.#.n.',
    '.#.#..#..#.#.',
    '.............',
    '.#.#.#.#.#.#.',
    '.nn..n.n..nn.',
    '.#...n#n...#.',
    '.#.#.].[.#.#.',
    '.#.#]#.#[#.#.',
    '.#.#.#.#.#.#.',
    '.............',
    '.............',
    '.............',   { niveau 2 }
    'n#...#.#...#n',
    '.....n.n.....',
    '..#nn.#.nn#..',
    '..{#.#.#.#}..',
    '.nu.......un.',
    '...#]#.#[#...',
    'n#.nnn#nnn.#n',
    '...#.....#...',
    '.u#..n.n..#u.',
    '...#]...[#...',
    '.............',
    '.............',
    '.............',   { niveau 3 }
    '..@..n.~~....',
    '.%.....~~~...',
    '#......~~.#..',
    '.%..~~~~~.%..',
    '....~~~...n%.',
    '...~~~.....#.',
    '..#.~~~......',
    '..%.~~~n..@..',
    '.%n........%.',
    '.#..........#',
    '.............',
    '.............',
    '.............',   { niveau 4 }
    '.............',
    '[#.........#]',
    '...#[.#.]#...',
    '..%%]...[%%..',
    '..%%%...%%%..',
    '@%[%%...%%]%@',
    '.%..][%][..%.',
    '[%#].....[#%]',
    '.............',
    '].[.......].[',
    '.............',
    '.............',
    '.............',   { niveau 5 }
    '.n.........n.',
    '..@.n...n.@..',
    '--.-@-#-@-.--',
    '------.------',
    '---#-u.u-#---',
    'u.-.@-.-@.-.u',
    '----n.#.n----',
    '.-.---.---.-.',
    '-.-.--.--.-.-',
    'n...........n',
    '.............',
    '.............',
    '.............',   { niveau 6 }
    '..#@u.....##.',
    '..@@....U.#@[',
    '..##..#.##@#u',
    '.@#.....@#...',
    '.##..........',
    ']@#.U........',
    'u#@##.#......',
    '...#@...u@#..',
    '.........@@..',
    '.........##..',
    '.............',
    '.............',
    '.............',   { niveau 7 }
    '.-...n.n...-.',
    '.............',
    '....%[#]%....',
    '.....%.%.....',
    '...#.-.-.#...',
    '--.........--',
    '~~.-~%#%~-.~~',
    '.............',
    '...un...nu...',
    '..#-%...%-#..',
    '.............',
    '.............',
    '.............',   { niveau 8 }
    '.[.u.....u.].',
    '#.[.#...#.].#',
    '...n.u#u.n...',
    ']...#n.n#...[',
    '...[u...u]...',
    'u.u.......u.u',
    '[#...n#n...#]',
    '..#.......#..',
    '.u.].].[.[.u.',
    '..].......[..',
    '.............',
    '.............',
    '.............',   { niveau 9 }
    '.#.#.#.#.#.#.',
    '.#.#.#.#n#.#.',
    '.#.#.##n.@.#.',
    '.#.#.#.#n....',
    '.#.#.#.#...#.',
    '.#.#n#.u.#.#.',
    '.#.@.n#......',
    '....n#.#.#.#.',
    '.#...#.#.#.#.',
    '.#.#.u.#.#.#.',
    '.............',
    '.............',
    '.............',   { niveau 10 }
    '.#n#n...n#n#.',
    '.@[.......]@.',
    '.##n#.#.#n##.',
    '.u.@nn.nn@.u.',
    '..uu##.##uu..',
    '.............',
    '.n{uuu#uuu}n.',
    '...#.....#...',
    '##.........##',
    '.#...u.u...#.',
    '.............',
    '.............',
    '.............',   { niveau 11 }
    '.............',
    '#..{.....}..#',
    '.]...].[...[.',
    '..%.~~~~~.%..',
    '.%..~~~~~..%.',
    '#%.~~~.~~~.%#',
    '..#.~~~~~.#..',
    '....~~~~~....',
    '%.#.......#.%',
    '%....U.U....%',
    '.............',
    '.............',
    '.............',   { niveau 12 }
    '.%%[.%%%%..]%',
    '.]..%%%.#.%%%',
    '.{..%[#....%%',
    '.]@.%%%...].]',
    '%[..%%%.#[..n',
    '%%%.#..}...[.',
    '%%....#......',
    '[.[....%.]%%U',
    'n..]#..%%..[.',
    '.]...{.]%..}.',
    '.............',
    '.............',
    '.............',   { niveau 13 }
    '.............',
    '....U@.@U....',
    '.--n@]#[@n--.',
    '-n---n.n---n-',
    'nn--.-.-.--nn',
    '..----.----..',
    '---.--#--.---',
    '.----n.n----.',
    '---.][.][.---',
    '....@...@....',
    '.............',
    '.............',
    '.............',   { niveau 14 }
    '.##@@...@@##.',
    '#]###...###[#',
    '@@...[#]...@@',
    '#@.........@#',
    'n...........n',
    '..U.N...N.U..',
    '......#......',
    '...[.....]...',
    '..u[.....]u..',
    '.............',
    '.............',
    '.............',
    '.............',   { niveau 15 }
    '..@Uu.....%..',
    '-#.....~%#~#~',
    '.[....#.N....',
    '[.#..-.......',
    '..%.....#....',
    '~#~#%~.......',
    '....N.#......',
    '........uU@..',
    '....#......#-',
    '...........].',
    '.............',
    '.............',
    '.............',   { niveau 16 }
    '.............',
    'n.#.[...].#.n',
    '...]..#..[...',
    'u....].[....u',
    '.#.#.].[.#.#.',
    '..[.[...].]..',
    '...[.[#].]...',
    '[n].......[n]',
    '.].n.n.n.n.[.',
    ']]].......[[[',
    '.............',
    '.............',
    '.............',   { niveau 17 }
    '.#.#.#.#.#.#.',
    '.#...#.#...#.',
    '.n.#.###.#.n.',
    '...#.#.#.#...',
    'N@.#]#.#[#.@N',
    '.#n.#...#.n#.',
    '.#.#.###.#.#.',
    '.#.U.#.#.U.#.',
    '[#.#.....#.#]',
    '.#...#.#...#.',
    '.............',
    '.............',
    '.............',   { niveau 18 }
    '].n#un.#n###.',
    '.......#.#...',
    '.#n#nn#.#.@n.',
    '...[[..#.#...',
    '.###n#....#u.',
    '...#.#...#.[.',
    '.n@.#.#......',
    '...#.#.nu#n.[',
    '.u#..........',
    '.].#...nn#n#.',
    '.............',
    '.............',
    '.............',   { niveau 19 }
    '..@.......@..',
    '.].........[.',
    '%...........%',
    ']..n~~~~~n..[',
    '....~~~~~....',
    '...~~.~.~~...',
    'N%..~~~~~..%N',
    '..].~~~~~.[..',
    '..#..{.}..#..',
    '..#..u.u..#..',
    '.............',
    '.............',
    '.............',   { niveau 20 }
    '.....%%%.....',
    '.[u..%%%..u].',
    '[...#%%%#...]',
    '.....u%u.....',
    '.............',
    '.]...[.]...[.',
    '...[.%%%.]...',
    '.}..n%%%n..{.',
    '..]]u...u[[..',
    '.}..[...]..{.',
    '.............',
    '.............',
    '.............',   { niveau 21 }
    '.....@.--.-]-',
    '@......-n.---',
    'N.@-.-#.-----',
    '-n-.-[..#.-.-',
    '-[-.--.---#.-',
    '---.n-.N....@',
    '-----.#......',
    '-.-.#..@.....',
    '-.#---......@',
    '@....N.-.-@.N',
    '.............',
    '.............',
    '.............',   { niveau 22 }
    '.............',
    '...[@n.n@]...',
    '@#..#####..#@',
    '#@.........@#',
    '....@#.#@....',
    '.N}.@@.@@.{N.',
    '..u...#...u..',
    '.............',
    '....[...]....',
    'U...]...[...U',
    '.............',
    '.............',
    '.............',   { niveau 23 }
    '.............',
    '.-.........-.',
    '..u..]#[..u..',
    '%-~-@-.-@-~-%',
    '...%.....%...',
    '...@.....@...',
    '.[....#....].',
    '..-.......-..',
    '[...nu.un...]',
    '....-...-....',
    '.............',
    '.............',
    '.............',   { niveau 24 }
    '...[.].[.].[.',
    '...n]...].]..',
    '.u..nN#....n.',
    'u.n.]....[..n',
    '.].[.].#.[.n.',
    '..[.[...u.#N.',
    '.n....#......',
    'n..]...[.]...',
    '.n.].#..[n...',
    '.N#.u..Nn..u.',
    '.............',
    '.............');
  { carte du duel en ligne (symetrie centrale ; QG en haut et en bas) }
  DuelMap : Array[0..12] Of String[13] = (
    '.............',
    '.............',
    '.]n.[..#-.[[.',
    '.#....[...@#-',
    '.........-.#-',
    '..]....n...-.',
    'n#%%.....%%#u',
    '.-...u....[..',
    '-#.-.........',
    '-#@...]....#.',
    '.]].-#..].u[.',
    '.............',
    '.............');

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb : Array[0..BW * BH - 1] Of Byte;              { image de la fenetre (terrain agrandi + panneau) }
  Lg : Array[0..LW * LW - 1] Of Byte;              { terrain, a sa taille (182 x 182) }
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  TankPix : Array[0..NSpr * 12 * 196 - 1] Of Byte; { chars : sorte, direction, image de chenille }
  BasePix : Array[0..2 * 196 - 1] Of Byte;
  BonPix : Array[0..6 * 144 - 1] Of Byte;

  { terrain }
  Mp : Array[0..NC * NC - 1] Of Byte;
  ChgMark : Array[0..NC * NC - 1] Of Byte;
  ChgList : Array[0..MaxChg - 1] Of LongInt;
  NChg, TrackChg : LongInt;

  { chars : 0 et 1 les joueurs, 2..7 les ennemis }
  TOn, TK, TX, TY, TD, THp, TSh, TAp, TMv, TAn, TBon, TAi, TBlk, TRel, TAcc, TSl, TFz : Array[0..MaxT - 1] Of LongInt;
  TWant, TFire, TWp : Array[0..MaxT - 1] Of LongInt;
  { obus }
  SOn, SX, SY, SD, SSp, SOw, SPw : Array[0..MaxS - 1] Of LongInt;
  { explosions, points affiches }
  XOn, XX, XY, XT, XBig : Array[0..MaxXp - 1] Of LongInt;
  PopOn, PopX, PopY, PopV, PopT : Array[0..MaxPop - 1] Of LongInt;
  { bonus }
  BnOn, BnK, BnX, BnY, BnT : LongInt;
  { joueurs }
  Lives, PScore, Respawn : Array[0..1] Of LongInt;
  BaseDead : Array[0..1] Of LongInt;
  NextLife, Best, LostLives : LongInt;
  { niveau }
  Lev, FirstLev, FoeNext, SpawnT, SpawnSlot, FreezeT, LevDoneT, StT, Winner, WinWhy : LongInt;
  FoeQ : Array[0..19] Of LongInt;
  Kills : Array[0..5] Of LongInt;
  State, Paused, Diff, Duel, DuelBonT, Events, GameMs : LongInt;
  { commandes }
  KeyT : Array[0..3] Of LongInt;
  KeyLast, FireT, InDir, InFire, RemDir, RemFire : LongInt;
  { divers }
  AutoAll, SoundOn, TestMode, Seed, Tick, Modal, MenuUp, MenuStale, WasActive, InDlg : LongInt;
  LastMs, AccMs, PanelDirty, Games, Flip, GodMode : LongInt;
  Msg, LastMsg, Banner, Banner2 : String;
  BannerT, BannerC : LongInt;
  SndBuf : Array[0..95999] Of Byte;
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
  FailBuf : Array[0..63] Of Byte;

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
  While Length(S) < 60 Do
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
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx : LongInt;
  PadConn, PadPrev, PadPend, PadAsk, PadOff, RumbleT, RumbleBig : LongInt;
  PadDir, PadFire, PadNoteT : LongInt;
  PadNote : String;
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  GpInf : Array[0..511] Of Byte;       { TGpInfo }

{ chargement de GAMEPAD.DLL et GpOpen (une seule fois, au demarrage) ;
  sans la DLL, PadOk reste a 0 et le jeu se passe de la manette }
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

{ vibration de T pas (40 ms) ; une petite (Big = 0) n'interrompt pas une
  grande ; rien pendant la demonstration }
Procedure PadRumble(L, R, T, Big : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (AutoAll <> 0) Or (TestMode <> 0) Then Exit;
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
  LastMs := 0;
End;

{ ==================================================================== }
{ GAMERS.DLL : statistiques du joueur                                   }
{ ==================================================================== }

Const
  GameName = 'Bataille de chars';

Var
  GmMod, FnGmStart, FnGmEnd, FnGmAward, FnGmBest, GmId, GmReported : LongInt;

Procedure GmLoad;
Begin
  GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; FnGmBest := 0; GmId := -1; GmReported := 1;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMERS'), LongInt(@GmMod)) <> 0 Then
  Begin
    GmMod := 0;
    Exit;
  End;
  FnGmStart := ProcOf(GmMod, 'GmGameStart'); FnGmEnd := ProcOf(GmMod, 'GmGameEnd');
  FnGmAward := ProcOf(GmMod, 'GmAward'); FnGmBest := ProcOf(GmMod, 'GmBestScore');
End;

Function GmBest : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If FnGmBest <> 0 Then R := DllCall(FnGmBest, Z(GameName), 0, 0, 0);
  If R < 0 Then R := 0;
  GmBest := R;
End;

Procedure GmStart;
Begin
  GmId := -1; GmReported := 1;
  If (FnGmStart <> 0) And (AutoAll = 0) And (TestMode = 0) Then
  Begin
    GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
    If GmId >= 0 Then GmReported := 0;
  End;
End;

{ fin de partie : Res 1 gagnee, 0 perdue, 2 abandonnee ; Medal 0 : aucun trophee }
Procedure GmFinish(Score, Res, Medal : LongInt; Why : String);
Begin
  If (GmReported <> 0) Or (GmId < 0) Or (AutoAll <> 0) Then Exit;
  GmReported := 1;
  If (Medal > 0) And (FnGmAward <> 0) Then Dummy := DllCall(FnGmAward, GmId, Medal, Z(Why), Score);
  If FnGmEnd <> 0 Then Dummy := DllCall(FnGmEnd, GmId, Score, Res, GameMs Div 1000);
End;

{ ==================================================================== }
{ Image : palette, points, texte                                        }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Const
  TkCol : Array[0..29] Of LongInt = (
    $D2AA28, $7A5A0A, $FAE678,     { 0 joueur 1 : dore }
    $46AA46, $1E5A1E, $96E68C,     { 1 joueur 2 : vert }
    $A0A0AA, $5A5A64, $DCDCE6,     { 2 leger : gris }
    $50AADC, $1E5A82, $A0DCF5,     { 3 rapide : bleu }
    $E6823C, $8C3C14, $F5BE82,     { 4 tir rapide : orange }
    $8C5AC8, $46286E, $BE9BEB,     { 5 blinde, 4 coups : violet }
    $C8648C, $6E2846, $EBA0BE,     { 6 blinde, 3 coups : rose }
    $B4A05A, $645528, $DCD296,     { 7 blinde, 2 coups : kaki }
    $A0A0AA, $5A5A64, $DCDCE6,     { 8 blinde, 1 coup : gris }
    $DC3228, $821410, $FA8C78);    { 9 porteur de bonus : rouge }

Procedure InitPal;
Var I : LongInt;
Begin
  For I := 0 To 255 Do SetPal(I, 0);
  SetPal(C_GND, $161614); SetPal(C_GND2, $1E1E1A);
  SetPal(C_BRK, $B4502A); SetPal(C_BRKH, $DC7C4E); SetPal(C_BRKD, $78301A); SetPal(C_MORT, $A49C8C);
  SetPal(C_STL, $A8A8B0); SetPal(C_STLH, $ECECF0); SetPal(C_STLD, $60606A); SetPal(C_STLC, $CCCCD4);
  SetPal(C_WAT, $2850BE); SetPal(C_WATH, $82AAF0); SetPal(C_WATD, $183488);
  SetPal(C_BUSH, $2C8C30); SetPal(C_BUSHD, $165A1A); SetPal(C_BUSHH, $64C450);
  SetPal(C_ICE, $C4DCEC); SetPal(C_ICEH, $FFFFFF); SetPal(C_ICED, $94B8D2);
  SetPal(C_BLACK, $101010); SetPal(C_WHITE, $FFFFFF); SetPal(C_RED, $DC2828); SetPal(C_YEL, $FFDC28);
  SetPal(C_ORA, $F08C1E); SetPal(C_BLUE, $2850DC); SetPal(C_GRN, $28A03C); SetPal(C_GRAY, $A0A0A0);
  SetPal(C_DGRAY, $505050); SetPal(C_LGRAY, $DCDCDC); SetPal(C_TRD, $383838); SetPal(C_TRL, $8C8C8C);
  For I := 0 To 29 Do SetPal(C_TK + I, TkCol[I]);
  SetPal(C_EXP1, $FFFAC8); SetPal(C_EXP2, $FFD23C); SetPal(C_EXP3, $F0781E); SetPal(C_EXP4, $B43214);
  SetPal(C_SHELL, $F0F0E6); SetPal(C_SPARK, $FFFFA0);
  SetPal(C_PANEL, $CCCCCC); SetPal(C_PDARK, $808080); SetPal(C_PWHITE, $FFFFFF); SetPal(C_PBLACK, $000000);
  SetPal(C_PNAVY, $000080); SetPal(C_PLCD, $FFFFFF); SetPal(C_PRED, $AA0000); SetPal(C_PGREEN, $006E00);
  SetPal(C_GOLD, $FFD700); SetPal(C_SHADOW, $000000);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, BW); WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
End;

{ image de la fenetre (Fb, de bas en haut) }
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

{ terrain (Lg, de haut en bas, 182 x 182) }
Procedure LPix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < LW) And (Y >= 0) And (Y < LW) Then Lg[Y * LW + X] := C;
End;

Procedure LRect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > LW - 1 Then X2 := LW - 1;
  If Y2 > LW - 1 Then Y2 := LW - 1;
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do Lg[Y * LW + X] := C;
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

{ ajoute une note au son en cours de fabrication (carre adouci, glissando
  de F1 a F2) }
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

{ sons du jeu, fabriques au demarrage (priorite : un son plus important
  n'est pas coupe par un moins important) }
Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 1; SndBegin(SN_FIRE); AddTone(900, 300, 70, 40); SndEndOf(SN_FIRE);
  SndPrio := 2; SndBegin(SN_BRICK); AddNoise(90, 70, 3); SndEndOf(SN_BRICK);
  SndPrio := 2; SndBegin(SN_STEEL); AddTone(1800, 1500, 60, 34); SndEndOf(SN_STEEL);
  SndPrio := 3; SndBegin(SN_SMALL); AddNoise(220, 90, 5); SndEndOf(SN_SMALL);
  SndPrio := 5; SndBegin(SN_BIG); AddNoise(520, 110, 8); SndEndOf(SN_BIG);
  SndPrio := 4; SndBegin(SN_BONUS); AddTone(660, 660, 70, 36); AddTone(990, 990, 70, 36); AddTone(1320, 1320, 90, 36);
  SndEndOf(SN_BONUS);
  SndPrio := 4; SndBegin(SN_TAKE); AddTone(520, 1560, 160, 40); SndEndOf(SN_TAKE);
  SndPrio := 6; SndBegin(SN_LIFE); AddTone(784, 784, 90, 40); AddTone(988, 988, 90, 40); AddTone(1175, 1175, 90, 40);
  AddTone(1568, 1568, 200, 40); SndEndOf(SN_LIFE);
  { petite marche du debut de niveau (melodie propre au jeu) }
  SndPrio := 7; SndBegin(SN_START);
  AddTone(392, 392, 140, 38); AddTone(523, 523, 140, 38); AddTone(659, 659, 140, 38); AddTone(0, 0, 40, 0);
  AddTone(587, 587, 140, 38); AddTone(698, 698, 140, 38); AddTone(880, 880, 140, 38); AddTone(0, 0, 40, 0);
  AddTone(784, 784, 120, 38); AddTone(659, 659, 120, 38); AddTone(784, 784, 360, 38);
  SndEndOf(SN_START);
  SndPrio := 8; SndBegin(SN_OVER);
  AddTone(523, 523, 220, 38); AddTone(466, 466, 220, 38); AddTone(415, 415, 220, 38); AddTone(392, 330, 600, 38);
  SndEndOf(SN_OVER);
  SndPrio := 6; SndBegin(SN_PAUSE); AddTone(1046, 1046, 60, 30); AddTone(0, 0, 40, 0); AddTone(1046, 1046, 60, 30);
  SndEndOf(SN_PAUSE);
  SndPrio := 8; SndBegin(SN_WIN);
  AddTone(523, 523, 120, 38); AddTone(659, 659, 120, 38); AddTone(784, 784, 120, 38); AddTone(1046, 1046, 240, 38);
  AddTone(784, 784, 120, 38); AddTone(1046, 1046, 480, 38);
  SndEndOf(SN_WIN);
  SndPrio := 7; SndBegin(SN_HQ); AddNoise(700, 120, 10); AddTone(220, 110, 300, 40); SndEndOf(SN_HQ);
End;

Function SndNow : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  SndNow := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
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

{ evenement sonore : joue ici et, en ligne, transmis a l'invite }
Procedure Ev(N : LongInt);
Begin
  Events := Events Or (1 Shl N);
  PlaySnd(N);
End;

{ ==================================================================== }
{ Dessin dans la fenetre (hors image)                                   }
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

{ ==================================================================== }
{ Dessins : chars, QG, bonus (decodes au demarrage)                     }
{ ==================================================================== }

Var
  WallTm : Array[0..1] Of LongInt;   { rempart d'acier de chaque QG (pas restants) }
  OverT, MaxOn, Online, NetHost, NetSlot, DuelDone, BaseBy : LongInt;
  OppName : String[40];

Function PalOf(Ch : Char) : LongInt;
Begin
  Case Ch Of
    'k' : PalOf := C_BLACK;
    'w' : PalOf := C_WHITE;
    'r' : PalOf := C_RED;
    'd' : PalOf := C_DGRAY;
    'g' : PalOf := C_LGRAY;
    's' : PalOf := C_GRAY;
    'y' : PalOf := C_YEL;
    'o' : PalOf := C_ORA;
    'u' : PalOf := C_BLUE;
    'n' : PalOf := C_GRN;
  Else
    PalOf := 255;
  End;
End;

Procedure InitGraphics;
Var S, D, F, X, Y, SX, SY, C : LongInt; Ch : Char;
Begin
  For S := 0 To NSpr - 1 Do
    For D := 0 To 3 Do
      For F := 0 To 2 Do
        For Y := 0 To 13 Do
          For X := 0 To 13 Do
          Begin
            Case D Of
              0 : Begin SX := X; SY := Y; End;
              1 : Begin SX := Y; SY := 13 - X; End;
              2 : Begin SX := 13 - X; SY := 13 - Y; End;
            Else
              Begin SX := 13 - Y; SY := X; End;
            End;
            Ch := TankRow[S * 14 + SY][SX + 1];
            Case Ch Of
              'a' : C := 1;
              'b' : C := 2;
              'c' : C := 3;
              'k' : C := 4;
              't' : If (SY + 3 - F) Mod 3 = 0 Then C := 6 Else C := 5;
            Else
              C := 0;
            End;
            TankPix[((S * 4 + D) * 3 + F) * 196 + Y * 14 + X] := C;
          End;
  For S := 0 To 1 Do
    For Y := 0 To 13 Do
      For X := 0 To 13 Do BasePix[S * 196 + Y * 14 + X] := PalOf(BaseRow[S * 14 + Y][X + 1]);
  For S := 0 To 5 Do
    For Y := 0 To 11 Do
      For X := 0 To 11 Do BonPix[S * 144 + Y * 12 + X] := PalOf(BonRow[S * 12 + Y][X + 1]);
End;

{ ==================================================================== }
{ Terrain                                                               }
{ ==================================================================== }

Const
  { mur de briques autour du QG du bas (quarts) ; celui du haut est son
    symetrique par rapport au centre }
  WallX : Array[0..7] Of LongInt = (11, 12, 13, 14, 11, 11, 14, 14);
  WallY : Array[0..7] Of LongInt = (23, 23, 23, 23, 24, 25, 24, 25);

Function Solid(V : LongInt) : Boolean;
Begin
  Solid := (V = CL_BRICK) Or (V = CL_STEEL) Or (V = CL_WATER) Or (V = CL_BASE);
End;

{ change un quart ; en ligne, l'hote note le changement pour l'invite }
Procedure SetCell(I, V : LongInt);
Begin
  If (I < 0) Or (I >= NC * NC) Then Exit;
  If Mp[I] = V Then Exit;
  Mp[I] := V;
  If (TrackChg <> 0) And (ChgMark[I] = 0) And (NChg < MaxChg) Then
  Begin
    ChgMark[I] := 1;
    ChgList[NChg] := I;
    Inc(NChg);
  End;
End;

Function WallCell(B, K : LongInt) : LongInt;
Begin
  If B = 0 Then WallCell := WallY[K] * NC + WallX[K]
  Else WallCell := (25 - WallY[K]) * NC + 25 - WallX[K];
End;

{ un char (vivant ou qui apparait) recouvre-t-il le rectangle ? }
Function TankOver(X, Y, W, H : LongInt) : Boolean;
Var J : LongInt;
Begin
  TankOver := False;
  For J := 0 To MaxT - 1 Do
    If (TOn[J] <> 0) And (TX[J] < X + W) And (TX[J] + 14 > X) And (TY[J] < Y + H) And (TY[J] + 14 > Y) Then
      TankOver := True;
End;

{ mur du QG B : briques ou acier (un quart occupe par un char est laisse) }
Procedure SetWall(B, V : LongInt);
Var K, C : LongInt;
Begin
  If BaseDead[B] <> 0 Then Exit;
  For K := 0 To 7 Do
  Begin
    C := WallCell(B, K);
    If Not TankOver((C Mod NC) * CS, (C Div NC) * CS, CS, CS) Then SetCell(C, V);
  End;
End;

Procedure Clear2(CX, CY : LongInt);
Begin
  Mp[CY * NC + CX] := CL_EMPTY; Mp[CY * NC + CX + 1] := CL_EMPTY;
  Mp[(CY + 1) * NC + CX] := CL_EMPTY; Mp[(CY + 1) * NC + CX + 1] := CL_EMPTY;
End;

Procedure PutBase(B : LongInt);
Var K, CY : LongInt;
Begin
  If B = 0 Then CY := 24 Else CY := 0;
  Mp[CY * NC + 12] := CL_BASE; Mp[CY * NC + 13] := CL_BASE;
  Mp[(CY + 1) * NC + 12] := CL_BASE; Mp[(CY + 1) * NC + 13] := CL_BASE;
  For K := 0 To 7 Do Mp[WallCell(B, K)] := CL_BRICK;
End;

{ carte du niveau L (0..23), ou du duel (L < 0) }
Procedure LoadMap(L : LongInt);
Var R, C, Q, QX, QY, V : LongInt; S : String[13]; Ch : Char; On : Boolean;
Begin
  For C := 0 To NC * NC - 1 Do
  Begin
    Mp[C] := CL_EMPTY;
    ChgMark[C] := 0;
  End;
  NChg := 0;
  For R := 0 To 12 Do
  Begin
    If L < 0 Then S := DuelMap[R] Else S := LevMap[L * 13 + R];
    For C := 0 To 12 Do
    Begin
      Ch := S[C + 1];
      For Q := 0 To 3 Do
      Begin
        QX := Q And 1; QY := Q Shr 1;
        V := CL_EMPTY; On := True;
        Case Ch Of
          '#', 'n', 'u', '[', ']' : V := CL_BRICK;
          '@', 'N', 'U', '{', '}' : V := CL_STEEL;
          '~' : V := CL_WATER;
          '%' : V := CL_BUSH;
          '-' : V := CL_ICE;
        End;
        Case Ch Of
          'n', 'N' : On := QY = 0;
          'u', 'U' : On := QY = 1;
          '[', '{' : On := QX = 0;
          ']', '}' : On := QX = 1;
        End;
        If On Then Mp[(R * 2 + QY) * NC + C * 2 + QX] := V;
      End;
    End;
  End;
  Clear2(8, 24);
  If L < 0 Then
  Begin
    Clear2(16, 0);
    PutBase(0); PutBase(1);
  End
  Else
  Begin
    Clear2(0, 0); Clear2(12, 0); Clear2(24, 0);
    PutBase(0);
  End;
End;

{ ==================================================================== }
{ Chars                                                                 }
{ ==================================================================== }

Function Speed(I : LongInt) : LongInt;
Begin
  Case TK[I] Of
    K_P1, K_P2 : Speed := 22;
    K_FAST : Speed := 26;
    K_RAPID : Speed := 16;
  Else
    Speed := 12;
  End;
End;

{ camp : 0 et 1 les joueurs, 2 les ennemis }
Function Team(I : LongInt) : LongInt;
Begin
  If I < 2 Then Team := I Else Team := 2;
End;

Function TankFree(I, X, Y : LongInt) : Boolean;
Var CX, CY, J : LongInt;
Begin
  TankFree := False;
  If (X < 0) Or (Y < 0) Or (X > LW - 14) Or (Y > LW - 14) Then Exit;
  For CY := Y Div CS To (Y + 13) Div CS Do
    For CX := X Div CS To (X + 13) Div CS Do
      If Solid(Mp[CY * NC + CX]) Then Exit;
  For J := 0 To MaxT - 1 Do
    If (J <> I) And (TOn[J] = 1) Then
      If (AbsI(X - TX[J]) < 14) And (AbsI(Y - TY[J]) < 14) Then
        If Not ((AbsI(TX[I] - TX[J]) < 14) And (AbsI(TY[I] - TY[J]) < 14)) Then Exit;
  TankFree := True;
End;

Function OnIce(I : LongInt) : Boolean;
Var CX, CY : LongInt;
Begin
  OnIce := False;
  For CY := (TY[I] + 3) Div CS To (TY[I] + 10) Div CS Do
    For CX := (TX[I] + 3) Div CS To (TX[I] + 10) Div CS Do
      If Mp[CY * NC + CX] = CL_ICE Then OnIce := True;
End;

{ le char I roule vers W (-1 : aucune direction) ; en tournant d'un quart
  de tour, il se cale sur la grille des quarts ; sur la glace, le char
  d'un joueur glisse encore un peu }
Procedure MoveTank(I, W : LongInt);
Var N, K, Go : LongInt;
Begin
  TMv[I] := 0; Go := 0;
  If W >= 0 Then
  Begin
    If W <> TD[I] Then
    Begin
      If ((W Xor TD[I]) And 1) <> 0 Then
      Begin
        If (W And 1) <> 0 Then TY[I] := ((TY[I] + 3) Div CS) * CS
        Else TX[I] := ((TX[I] + 3) Div CS) * CS;
      End;
      TD[I] := W;
    End;
    Go := 1;
    If I < 2 Then
      If OnIce(I) Then TSl[I] := 10 Else TSl[I] := 0;
  End
  Else If (I < 2) And (TSl[I] > 0) Then
  Begin
    Dec(TSl[I]);
    If OnIce(I) Then Go := 1 Else TSl[I] := 0;
  End;
  If Go = 0 Then
  Begin
    TAcc[I] := 0;
    Exit;
  End;
  TAcc[I] := TAcc[I] + Speed(I);
  N := TAcc[I] Div 16;
  TAcc[I] := TAcc[I] Mod 16;
  For K := 1 To N Do
    If TankFree(I, TX[I] + DX[TD[I]], TY[I] + DY[TD[I]]) Then
    Begin
      TX[I] := TX[I] + DX[TD[I]];
      TY[I] := TY[I] + DY[TD[I]];
      TMv[I] := 1;
    End
    Else
    Begin
      TBlk[I] := 1;
      TSl[I] := 0;
      Break;
    End;
  If TMv[I] <> 0 Then TAn[I] := (TAn[I] + 1) Mod 3;
End;

{ ==================================================================== }
{ Effets : explosions, points affiches                                  }
{ ==================================================================== }

Procedure AddXp(X, Y, Big : LongInt);
Var K, Old, OldT : LongInt;
Begin
  Old := 0; OldT := -1;
  For K := 0 To MaxXp - 1 Do
  Begin
    If XOn[K] = 0 Then
    Begin
      Old := K;
      OldT := 1000;
      Break;
    End;
    If XT[K] > OldT Then
    Begin
      Old := K;
      OldT := XT[K];
    End;
  End;
  XOn[Old] := 1; XX[Old] := X; XY[Old] := Y; XT[Old] := 0; XBig[Old] := Big;
End;

Procedure AddPop(X, Y, V : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxPop - 1 Do
    If PopOn[K] = 0 Then
    Begin
      PopOn[K] := 1; PopX[K] := X; PopY[K] := Y; PopV[K] := V; PopT[K] := 30;
      Exit;
    End;
End;

Procedure AgeFx;
Var K, L : LongInt;
Begin
  For K := 0 To MaxXp - 1 Do
    If XOn[K] <> 0 Then
    Begin
      Inc(XT[K]);
      If XBig[K] <> 0 Then L := 18 Else L := 8;
      If XT[K] >= L Then XOn[K] := 0;
    End;
  For K := 0 To MaxPop - 1 Do
    If PopOn[K] <> 0 Then
    Begin
      Dec(PopT[K]);
      If PopT[K] <= 0 Then PopOn[K] := 0;
    End;
End;

Procedure Show(B1, B2 : String; C, T : LongInt);
Begin
  Banner := B1; Banner2 := B2; BannerC := C; BannerT := T;
End;

{ ==================================================================== }
{ Points, vies, fin de partie                                           }
{ ==================================================================== }

{ joueur de cet ordinateur (0 hors ligne et pour l'hote, 1 pour l'invite) }
Function LocalP : LongInt;
Begin
  If Duel <> 0 Then LocalP := NetSlot Else LocalP := 0;
End;

Procedure AddScore(P, V : LongInt);
Begin
  If (P < 0) Or (P > 1) Then Exit;
  PScore[P] := PScore[P] + V;
  If Duel = 0 Then
  Begin
    If (AutoAll = 0) And (PScore[0] > Best) Then Best := PScore[0];
    While PScore[0] >= NextLife Do
    Begin
      Inc(Lives[0]);
      NextLife := NextLife + 20000;
      Ev(SN_LIFE);
      Show('Un char de plus !', '', C_GOLD, 40);
    End;
  End;
  PanelDirty := 1;
End;

{ partie perdue (QG detruit ou plus de char) : la scene continue 4 secondes }
Procedure GameLost;
Begin
  If OverT > 0 Then Exit;
  OverT := 100;
  PanelDirty := 1;
End;

{ fin du duel : W gagnant, Why 0 QG detruit, 1 plus de char, 2 abandon }
Procedure EndDuel(W, Why : LongInt);
Begin
  If Winner >= 0 Then Exit;
  Winner := W; WinWhy := Why;
  OverT := 75;
  PanelDirty := 1;
End;

Procedure DestroyBase(B : LongInt);
Begin
  If BaseDead[B] <> 0 Then Exit;
  BaseDead[B] := 1;
  If B = 0 Then AddXp(91, 175, 1) Else AddXp(91, 7, 1);
  Ev(SN_HQ);
  If B = LocalP Then PadRumble(255, 255, 30, 1);
  If Duel <> 0 Then
  Begin
    AddScore(1 - B, 5000);
    EndDuel(1 - B, 0);
  End
  Else GameLost;
End;

Procedure PlaceP(P : LongInt);
Begin
  If P = 0 Then
  Begin
    TX[P] := 56; TY[P] := 168; TD[P] := 0;
  End
  Else
  Begin
    TX[P] := 112; TY[P] := 0; TD[P] := 2;
  End;
  TOn[P] := 2; TAn[P] := 0; TK[P] := P; TAcc[P] := 0; TSl[P] := 0; TSh[P] := 0; TRel[P] := 0;
  TBlk[P] := 0; TFz[P] := 0; THp[P] := 1; TBon[P] := 0; TMv[P] := 0;
  Respawn[P] := 0;
End;

Procedure KillPlayer(J, By : LongInt);
Begin
  If GodMode <> 0 Then Exit;
  TOn[J] := 0;
  AddXp(TX[J] + 7, TY[J] + 7, 1);
  Ev(SN_BIG);
  If J = LocalP Then PadRumble(255, 220, 18, 1);
  TWp[J] := 0; TSl[J] := 0;
  If Lives[J] > 0 Then Dec(Lives[J]);
  If Duel <> 0 Then
  Begin
    If (By >= 0) And (By < 2) And (By <> J) Then AddScore(By, 1000);
    If Lives[J] <= 0 Then EndDuel(1 - J, 1) Else Respawn[J] := 40;
  End
  Else If Lives[J] <= 0 Then GameLost
  Else Respawn[J] := 40;
  PanelDirty := 1;
End;

Procedure KillEnemy(J, By, Pts : LongInt);
Var P : LongInt;
Begin
  TOn[J] := 0;
  AddXp(TX[J] + 7, TY[J] + 7, 1);
  Ev(SN_SMALL);
  If Pts <> 0 Then
  Begin
    Inc(Kills[TK[J] - K_BASIC]);
    P := (TK[J] - K_BASIC + 1) * 100;
    AddScore(By, P);
    AddPop(TX[J] + 7, TY[J] + 7, P);
    PadRumble(90, 140, 5, 0);
  End;
  PanelDirty := 1;
End;

{ ==================================================================== }
{ Bonus                                                                 }
{ ==================================================================== }

Procedure SpawnBonus;
Var K, X, Y : LongInt;
Begin
  If Duel <> 0 Then
  Begin
    BnK := Rnd(5);
    X := 84; Y := 84;
  End
  Else
  Begin
    BnK := Rnd(6);
    K := 0;
    Repeat
      X := Rnd(24) * CS; Y := Rnd(23) * CS;
      Inc(K);
    Until (K > 20) Or Not ((X > 60) And (X < 112) And (Y > 140));
  End;
  BnOn := 1; BnX := X; BnY := Y; BnT := 600;
  Ev(SN_BONUS);
End;

Procedure TakeBonus(P : LongInt);
Var J, B : LongInt;
Begin
  BnOn := 0;
  AddScore(P, 500);
  AddPop(BnX + 7, BnY + 7, 500);
  Ev(SN_TAKE);
  If P = LocalP Then PadRumble(0, 90, 4, 0);
  Case BnK Of
    B_STAR : If TWp[P] < 3 Then Inc(TWp[P]);
    B_SHIELD : TSh[P] := 250;
    B_WALL :
      Begin
        If Duel <> 0 Then B := P Else B := 0;
        WallTm[B] := 500;
        SetWall(B, CL_STEEL);
      End;
    B_BOMB :
      If Duel = 0 Then
      Begin
        For J := 2 To MaxT - 1 Do If TOn[J] = 1 Then KillEnemy(J, P, 0);
      End
      Else If (TOn[1 - P] = 1) And (TSh[1 - P] = 0) Then KillPlayer(1 - P, P);
    B_FREEZE :
      If Duel = 0 Then FreezeT := 250 Else TFz[1 - P] := 125;
    B_LIFE :
      Begin
        Inc(Lives[P]);
        Ev(SN_LIFE);
      End;
  End;
  PanelDirty := 1;
End;

Procedure Pickups;
Var P : LongInt;
Begin
  If BnOn = 0 Then Exit;
  For P := 0 To 1 Do
    If (BnOn <> 0) And (TOn[P] = 1) And (AbsI(TX[P] - BnX) < 12) And (AbsI(TY[P] - BnY) < 12) Then TakeBonus(P);
End;

{ ==================================================================== }
{ Obus                                                                  }
{ ==================================================================== }

Function ShellsOf(I : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxS - 1 Do If (SOn[K] <> 0) And (SOw[K] = I) Then Inc(N);
  ShellsOf := N;
End;

Procedure Fire(I : LongInt);
Var K, Mx : LongInt;
Begin
  If (TOn[I] <> 1) Or (TRel[I] > 0) Then Exit;
  Mx := 1;
  If (I < 2) And (TWp[I] >= 2) Then Mx := 2;
  If ShellsOf(I) >= Mx Then Exit;
  For K := 0 To MaxS - 1 Do
    If SOn[K] = 0 Then
    Begin
      SOn[K] := 1; SOw[K] := I; SD[K] := TD[I];
      SX[K] := TX[I] + 7 + DX[TD[I]] * 6;
      SY[K] := TY[I] + 7 + DY[TD[I]] * 6;
      If I < 2 Then
      Begin
        If TWp[I] >= 1 Then SSp[K] := 6 Else SSp[K] := 4;
        If TWp[I] >= 3 Then SPw[K] := 1 Else SPw[K] := 0;
        TRel[I] := 4;
        Ev(SN_FIRE);
      End
      Else
      Begin
        If TK[I] = K_RAPID Then SSp[K] := 5 Else SSp[K] := 3;
        SPw[K] := 0;
        TRel[I] := 10;
      End;
      Exit;
    End;
End;

Procedure HitTank(J, By : LongInt);
Begin
  If TSh[J] > 0 Then Exit;
  If J < 2 Then
  Begin
    KillPlayer(J, By);
    Exit;
  End;
  If TBon[J] <> 0 Then
  Begin
    TBon[J] := 0;
    SpawnBonus;
  End;
  Dec(THp[J]);
  If THp[J] > 0 Then
  Begin
    Ev(SN_STEEL);
    Exit;
  End;
  KillEnemy(J, By, 1);
End;

{ l'obus K est en (X, Y) : touche-t-il le terrain ? (vrai : il s'arrete).
  De front, il couvre 4 points : les deux quarts qu'il touche sont
  casses (briques, et acier pour l'arme de niveau 3) }
Function ShellMap(K, X, Y : LongInt) : Boolean;
Var C0, C1, N, C, V, Hit, Brk, Stl : LongInt;
Begin
  If (SD[K] And 1) = 0 Then
  Begin
    C0 := (Y Div CS) * NC + MaxI(0, X - 2) Div CS;
    C1 := (Y Div CS) * NC + MinI(LW - 1, X + 1) Div CS;
  End
  Else
  Begin
    C0 := (MaxI(0, Y - 2) Div CS) * NC + X Div CS;
    C1 := (MinI(LW - 1, Y + 1) Div CS) * NC + X Div CS;
  End;
  Hit := 0; Brk := 0; Stl := 0;
  For N := 0 To 1 Do
  Begin
    If N = 0 Then C := C0 Else C := C1;
    If (N = 0) Or (C1 <> C0) Then
    Begin
      V := Mp[C];
      If V = CL_BRICK Then
      Begin
        SetCell(C, CL_EMPTY);
        Hit := 1; Brk := 1;
      End
      Else If V = CL_STEEL Then
      Begin
        Hit := 1;
        If SPw[K] <> 0 Then
        Begin
          SetCell(C, CL_EMPTY);
          Brk := 1;
        End
        Else Stl := 1;
      End
      Else If V = CL_BASE Then
      Begin
        Hit := 1;
        BaseBy := SOw[K];
        If C Div NC < 13 Then DestroyBase(1) Else DestroyBase(0);
      End;
    End;
  End;
  If Hit <> 0 Then
  Begin
    AddXp(X, Y, 0);
    If SOw[K] < 2 Then
      If Brk <> 0 Then Ev(SN_BRICK)
      Else If Stl <> 0 Then Ev(SN_STEEL);
  End;
  ShellMap := Hit <> 0;
End;

Function ShellTanks(K, X, Y : LongInt) : Boolean;
Var J : LongInt;
Begin
  ShellTanks := False;
  For J := 0 To MaxT - 1 Do
    If (TOn[J] = 1) And (J <> SOw[K]) And (Team(J) <> Team(SOw[K])) Then
      If (X >= TX[J]) And (X <= TX[J] + 13) And (Y >= TY[J]) And (Y <= TY[J] + 13) Then
      Begin
        ShellTanks := True;
        AddXp(X, Y, 0);
        HitTank(J, SOw[K]);
        Exit;
      End;
End;

Procedure MoveShells;
Var K, J, N, X, Y : LongInt;
Begin
  For K := 0 To MaxS - 1 Do
    If SOn[K] <> 0 Then
    Begin
      N := 0;
      While (SOn[K] <> 0) And (N < SSp[K]) Do
      Begin
        Inc(N);
        X := SX[K] + DX[SD[K]]; Y := SY[K] + DY[SD[K]];
        If (X < 0) Or (Y < 0) Or (X >= LW) Or (Y >= LW) Then
        Begin
          SOn[K] := 0;
          AddXp(MaxI(1, MinI(LW - 2, X)), MaxI(1, MinI(LW - 2, Y)), 0);
          If SOw[K] < 2 Then Ev(SN_STEEL);
        End
        Else
        Begin
          SX[K] := X; SY[K] := Y;
          If ShellMap(K, X, Y) Then SOn[K] := 0
          Else If ShellTanks(K, X, Y) Then SOn[K] := 0;
        End;
      End;
    End;
  { deux obus de camps differents qui se croisent s'annulent }
  For K := 0 To MaxS - 2 Do
    If SOn[K] <> 0 Then
      For J := K + 1 To MaxS - 1 Do
        If (SOn[J] <> 0) And (SOn[K] <> 0) And (Team(SOw[K]) <> Team(SOw[J])) Then
          If (AbsI(SX[K] - SX[J]) <= 5) And (AbsI(SY[K] - SY[J]) <= 5) Then
          Begin
            SOn[K] := 0; SOn[J] := 0;
            AddXp((SX[K] + SX[J]) Div 2, (SY[K] + SY[J]) Div 2, 0);
          End;
End;

{ ==================================================================== }
{ Ennemis                                                               }
{ ==================================================================== }

Function DirTo(J, X, Y : LongInt) : LongInt;
Var Ex, Ey : LongInt;
Begin
  Ex := X - TX[J]; Ey := Y - TY[J];
  If ((AbsI(Ex) > AbsI(Ey)) And (Rnd(3) <> 0)) Or (Ey = 0) Then
  Begin
    If Ex > 0 Then DirTo := 1 Else DirTo := 3;
  End
  Else If Ey > 0 Then DirTo := 2
  Else DirTo := 0;
End;

{ le char J vise-t-il (X, Y) en ligne droite ? }
Function Aims(J, X, Y : LongInt) : Boolean;
Begin
  Aims := False;
  Case TD[J] Of
    0 : Aims := (AbsI(TX[J] + 7 - X) < 6) And (Y < TY[J]);
    1 : Aims := (AbsI(TY[J] + 7 - Y) < 6) And (X > TX[J] + 13);
    2 : Aims := (AbsI(TX[J] + 7 - X) < 6) And (Y > TY[J] + 13);
    3 : Aims := (AbsI(TY[J] + 7 - Y) < 6) And (X < TX[J]);
  End;
End;

Function AreaFree(X, Y : LongInt) : Boolean;
Begin
  AreaFree := Not TankOver(X, Y, 14, 14);
End;

Procedure SpawnEnemies;
Var J, K, N, S, X : LongInt;
Begin
  If (Duel <> 0) Or (FoeNext >= 20) Or (OverT > 0) Then Exit;
  If SpawnT > 0 Then
  Begin
    Dec(SpawnT);
    Exit;
  End;
  N := 0;
  For J := 2 To MaxT - 1 Do If TOn[J] <> 0 Then Inc(N);
  If N >= MaxOn Then Exit;
  J := 2;
  While (J < MaxT) And (TOn[J] <> 0) Do Inc(J);
  If J >= MaxT Then Exit;
  For K := 0 To 2 Do
  Begin
    S := (SpawnSlot + K) Mod 3;
    X := S * 84;
    If AreaFree(X, 0) Then
    Begin
      SpawnSlot := (S + 1) Mod 3;
      TOn[J] := 2; TAn[J] := 0; TX[J] := X; TY[J] := 0; TD[J] := 2; TK[J] := FoeQ[FoeNext];
      If TK[J] = K_ARMOR Then THp[J] := 4 Else THp[J] := 1;
      If (FoeNext = 3) Or (FoeNext = 10) Or (FoeNext = 17) Then
      Begin
        TBon[J] := 1;
        BnOn := 0;
      End
      Else TBon[J] := 0;
      TSh[J] := 0; TAcc[J] := 0; TAi[J] := 0; TBlk[J] := 0; TRel[J] := 20; TFz[J] := 0; TWant[J] := 2; TMv[J] := 0;
      Inc(FoeNext);
      SpawnT := MaxI(25, 80 - (Lev + 1) * 2 - Diff * 10);
      PanelDirty := 1;
      Exit;
    End;
  End;
  SpawnT := 4;
End;

Procedure EnemyAI(J : LongInt);
Var R, N, Blk : LongInt;
Begin
  If FreezeT > 0 Then
  Begin
    TMv[J] := 0;
    Exit;
  End;
  Blk := TBlk[J]; TBlk[J] := 0;
  Dec(TAi[J]);
  If (Blk <> 0) And (Rnd(4) = 0) Then TAi[J] := 0;
  If TAi[J] <= 0 Then
  Begin
    R := Rnd(16);
    If R < 2 + Diff Then TWant[J] := DirTo(J, 84, 168)
    Else If (R < 8) And (TOn[0] = 1) Then TWant[J] := DirTo(J, TX[0], TY[0])
    Else TWant[J] := Rnd(4);
    TAi[J] := 16 + Rnd(48);
  End;
  MoveTank(J, TWant[J]);
  N := 50 - Diff * 12;
  If TK[J] = K_RAPID Then N := N Div 2;
  If Blk <> 0 Then N := 6;
  { vise le QG de pres, ou un joueur : tire plus souvent }
  If (Aims(J, 91, 175) And (TY[J] >= 98)) Or ((TOn[0] = 1) And Aims(J, TX[0] + 7, TY[0] + 7)) Then N := MinI(N, 10);
  If Rnd(N) = 0 Then Fire(J);
End;

{ ==================================================================== }
{ Demonstration : l'ordinateur conduit le char du joueur                }
{ ==================================================================== }

Procedure AutoPlayer;
Var J, D, Bd, Bj, Gx, Gy, Ex, Ey : LongInt;
Begin
  InDir := -1; InFire := 0;
  If TOn[0] <> 1 Then Exit;
  Bj := -1; Bd := 99999;
  For J := 2 To MaxT - 1 Do
    If TOn[J] = 1 Then
    Begin
      { le plus menacant : proche du QG ou du joueur }
      D := AbsI(TX[J] - TX[0]) + AbsI(TY[J] - TY[0]);
      D := MinI(D, (AbsI(TX[J] - 84) + AbsI(TY[J] - 168)) Div 2 + 20);
      If D < Bd Then
      Begin
        Bd := D; Bj := J;
      End;
    End;
  If (BnOn <> 0) And (AbsI(BnX - TX[0]) + AbsI(BnY - TY[0]) < 70) Then
  Begin
    Gx := BnX; Gy := BnY; Bj := -2;
  End
  Else If Bj >= 0 Then
  Begin
    Gx := TX[Bj]; Gy := TY[Bj];
  End
  Else
  Begin
    Gx := 84; Gy := 126;
  End;
  Ex := Gx - TX[0]; Ey := Gy - TY[0];
  Dec(TAi[0]);
  If (Bj >= 0) And (AbsI(Ex) < 5) Then
  Begin
    If Ey > 0 Then D := 2 Else D := 0;
    If TD[0] <> D Then InDir := D
    Else
    Begin
      InFire := 1;
      If AbsI(Ey) > 40 Then InDir := D;
    End;
  End
  Else If (Bj >= 0) And (AbsI(Ey) < 5) Then
  Begin
    If Ex > 0 Then D := 1 Else D := 3;
    If TD[0] <> D Then InDir := D
    Else
    Begin
      InFire := 1;
      If AbsI(Ex) > 40 Then InDir := D;
    End;
  End
  Else
  Begin
    If (TAi[0] <= 0) Or (TBlk[0] <> 0) Then
    Begin
      If (TBlk[0] <> 0) And (Rnd(2) = 0) Then InFire := 1
      Else If Rnd(4) = 0 Then TWant[0] := Rnd(4)
      Else If AbsI(Ex) > AbsI(Ey) Then
      Begin
        If Ex > 0 Then TWant[0] := 1 Else TWant[0] := 3;
      End
      Else If Ey > 0 Then TWant[0] := 2
      Else TWant[0] := 0;
      TAi[0] := 10 + Rnd(30);
      TBlk[0] := 0;
    End;
    InDir := TWant[0];
    If Rnd(3) = 0 Then InFire := 1;
  End;
  { ne jamais tirer vers son propre QG (direction prise a ce pas) }
  If InDir >= 0 Then D := InDir Else D := TD[0];
  If (D = 2) And (TX[0] > 63) And (TX[0] < 106) Then InFire := 0;
  If (TY[0] >= 140) And (((D = 1) And (TX[0] < 84)) Or ((D = 3) And (TX[0] > 84))) Then InFire := 0;
End;

{ ==================================================================== }
{ Deroulement de la partie                                              }
{ ==================================================================== }

Procedure ClearActors;
Var K : LongInt;
Begin
  For K := 0 To MaxT - 1 Do
  Begin
    TOn[K] := 0; TSh[K] := 0; TFz[K] := 0; TBon[K] := 0; TMv[K] := 0; TAn[K] := 0; TSl[K] := 0; TRel[K] := 0;
  End;
  For K := 0 To MaxS - 1 Do SOn[K] := 0;
  For K := 0 To MaxXp - 1 Do XOn[K] := 0;
  For K := 0 To MaxPop - 1 Do PopOn[K] := 0;
  BnOn := 0;
End;

Procedure StartLevel;
Var K, J, A : LongInt;
Begin
  LoadMap(Lev);
  ClearActors;
  K := 0;
  For J := 0 To 3 Do
    For A := 1 To LevFoe[Lev * 4 + J] Do
      If K < 20 Then
      Begin
        FoeQ[K] := K_BASIC + J;
        Inc(K);
      End;
  While K < 20 Do
  Begin
    FoeQ[K] := K_BASIC;
    Inc(K);
  End;
  { melange : les blindes restent plutot vers la fin }
  For J := 19 DownTo 1 Do
  Begin
    A := Rnd(J + 1);
    If (FoeQ[J] <> K_ARMOR) Or (Rnd(2) = 0) Then
    Begin
      K := FoeQ[J]; FoeQ[J] := FoeQ[A]; FoeQ[A] := K;
    End;
  End;
  FoeNext := 0; SpawnT := 20; SpawnSlot := 1;
  For J := 0 To 5 Do Kills[J] := 0;
  FreezeT := 0; WallTm[0] := 0; WallTm[1] := 0; BaseDead[0] := 0; BaseDead[1] := 0;
  LevDoneT := 0; OverT := 0; Winner := -1; WinWhy := 0;
  PlaceP(0);
  State := S_INTRO; StT := 50;
  Show('Niveau ' + IStr(Lev + 1), '20 chars ennemis', C_GOLD, 50);
  Ev(SN_START);
  PanelDirty := 1;
End;

Procedure NewGame;
Begin
  Duel := 0; Flip := 0; TrackChg := 0; NetHost := 0; NetSlot := 0;
  Lev := FirstLev - 1;
  PScore[0] := 0; PScore[1] := 0;
  If Diff = 0 Then Lives[0] := 5 Else Lives[0] := 3;
  Lives[1] := 0; NextLife := 20000; LostLives := 0; GameMs := 0;
  TWp[0] := 0; TWp[1] := 0;
  If Diff = 2 Then MaxOn := 5 Else MaxOn := 4;
  Paused := 0; Events := 0;
  StartLevel;
  GmStart;
  Inc(Games);
End;

Function Medal : LongInt;
Begin
  If Lev + 1 >= 12 Then Medal := 2
  Else If Lev + 1 >= 6 Then Medal := 3
  Else Medal := 0;
End;

{ partie perdue : apres la scene du QG detruit (ou du dernier char) }
Procedure GoOver;
Begin
  State := S_OVER; StT := 0;
  Ev(SN_OVER);
  If (AutoAll = 0) And (PScore[0] > Best) Then Best := PScore[0];
  If Medal > 0 Then GmFinish(PScore[0], 0, Medal, 'Niveau ' + IStr(Lev + 1) + ' atteint')
  Else GmFinish(PScore[0], 0, 0, '');
  If BaseDead[0] <> 0 Then Show('Partie perdue', 'Le QG est d' + Chr(130) + 'truit', C_RED, 0)
  Else Show('Partie perdue', 'Plus de char', C_RED, 0);
  PanelDirty := 1;
End;

Procedure WinGame;
Begin
  State := S_WIN; StT := 0;
  Ev(SN_WIN);
  If (AutoAll = 0) And (PScore[0] > Best) Then Best := PScore[0];
  GmFinish(PScore[0], 1, 1, 'Les 24 niveaux');
  Show('Victoire !', 'Les 24 niveaux sont gagn' + Chr(130) + 's', C_GOLD, 0);
  PanelDirty := 1;
End;

Procedure DuelResult; Forward;

{ fin du duel (des deux cotes, une seule fois) }
Procedure FinishDuel;
Begin
  If DuelDone <> 0 Then Exit;
  DuelDone := 1;
  State := S_OVER; OverT := 0; StT := 0;
  DuelResult;
  PanelDirty := 1;
End;

Procedure EnterTally;
Begin
  State := S_TALLY; StT := 150; LevDoneT := 0;
  Banner := ''; BannerT := 0;
  PanelDirty := 1;
End;

Procedure NextLevel;
Begin
  If Lev >= NLev - 1 Then WinGame
  Else
  Begin
    Inc(Lev);
    StartLevel;
  End;
End;

Procedure Appear;
Var J : LongInt;
Begin
  For J := 0 To MaxT - 1 Do
    If TOn[J] = 2 Then
    Begin
      Inc(TAn[J]);
      If TAn[J] >= 25 Then
      Begin
        TOn[J] := 1; TAn[J] := 0;
        If J < 2 Then TSh[J] := 75;
      End;
    End;
End;

Procedure Respawns;
Var P, X, Y : LongInt;
Begin
  For P := 0 To 1 Do
    If (TOn[P] = 0) And (Respawn[P] > 0) And (Lives[P] > 0) And (OverT = 0) Then
    Begin
      Dec(Respawn[P]);
      If Respawn[P] = 0 Then
      Begin
        If P = 0 Then
        Begin
          X := 56; Y := 168;
        End
        Else
        Begin
          X := 112; Y := 0;
        End;
        If AreaFree(X, Y) Then PlaceP(P) Else Respawn[P] := 3;
      End;
    End;
End;

Procedure PlayerStep(P, W, F : LongInt);
Begin
  If TOn[P] <> 1 Then Exit;
  If (TFz[P] > 0) Or (OverT > 0) Then
  Begin
    TMv[P] := 0;
    Exit;
  End;
  MoveTank(P, W);
  If F <> 0 Then Fire(P);
End;

Procedure UpdWalls;
Var B : LongInt;
Begin
  For B := 0 To 1 Do
    If WallTm[B] > 0 Then
    Begin
      Dec(WallTm[B]);
      If WallTm[B] = 0 Then SetWall(B, CL_BRICK)
      Else If WallTm[B] <= 75 Then
      Begin
        If WallTm[B] Mod 16 = 0 Then SetWall(B, CL_BRICK)
        Else If WallTm[B] Mod 16 = 8 Then SetWall(B, CL_STEEL);
      End;
    End;
End;

Procedure Timers;
Var J : LongInt;
Begin
  For J := 0 To MaxT - 1 Do
  Begin
    If TSh[J] > 0 Then Dec(TSh[J]);
    If TRel[J] > 0 Then Dec(TRel[J]);
    If TFz[J] > 0 Then Dec(TFz[J]);
  End;
  If FreezeT > 0 Then Dec(FreezeT);
  If BnOn <> 0 Then
  Begin
    Dec(BnT);
    If BnT <= 0 Then BnOn := 0;
  End;
  If BannerT > 0 Then
  Begin
    Dec(BannerT);
    If BannerT = 0 Then Banner := '';
  End;
End;

Function EnemiesLeft : LongInt;
Var J, N : LongInt;
Begin
  N := 0;
  For J := 2 To MaxT - 1 Do If TOn[J] <> 0 Then Inc(N);
  EnemiesLeft := N;
End;

Procedure PlayStep;
Var J : LongInt;
Begin
  GameMs := GameMs + 40;
  Appear;
  Respawns;
  If Duel = 0 Then
  Begin
    If AutoAll <> 0 Then AutoPlayer;
    PlayerStep(0, InDir, InFire);
    SpawnEnemies;
    For J := 2 To MaxT - 1 Do If TOn[J] = 1 Then EnemyAI(J);
  End
  Else
  Begin
    PlayerStep(0, InDir, InFire);
    PlayerStep(1, RemDir, RemFire);
    If (BnOn = 0) And (OverT = 0) Then
    Begin
      Dec(DuelBonT);
      If DuelBonT <= 0 Then
      Begin
        SpawnBonus;
        DuelBonT := 400;
      End;
    End;
  End;
  MoveShells;
  Pickups;
  UpdWalls;
  Timers;
  AgeFx;
  If OverT > 0 Then
  Begin
    Dec(OverT);
    If OverT = 0 Then
      If Duel <> 0 Then FinishDuel Else GoOver;
    Exit;
  End;
  If (Duel = 0) And (FoeNext >= 20) And (EnemiesLeft = 0) Then
  Begin
    Inc(LevDoneT);
    If LevDoneT >= 60 Then EnterTally;
  End;
End;

Procedure GameStep;
Begin
  Case State Of
    S_INTRO :
      Begin
        AgeFx;
        If BannerT > 0 Then Dec(BannerT);
        Dec(StT);
        If StT <= 0 Then
        Begin
          State := S_PLAY; Banner := ''; BannerT := 0;
        End;
      End;
    S_PLAY : PlayStep;
    S_TALLY :
      Begin
        Dec(StT);
        If StT <= 0 Then NextLevel;
      End;
    S_OVER, S_WIN :
      Begin
        AgeFx;
        Inc(StT);
        { demonstration : une autre partie }
        If (AutoAll <> 0) And (StT >= 125) Then NewGame;
      End;
  End;
End;

{ ==================================================================== }
{ Rendu du terrain (Lg, 182 x 182)                                      }
{ ==================================================================== }

{ couleurs assombries (100 + c) pour les cadres poses sur le terrain }
Procedure InitDark;
Var I, A, B : LongInt;
Begin
  For I := 0 To 79 Do
  Begin
    A := LongInt(@Bmi) + 16 + I * 4;
    B := LongInt(@Bmi) + 16 + (100 + I) * 4;
    WrB(B, RdB(A) * 2 Div 5); WrB(B + 1, RdB(A + 1) * 2 Div 5); WrB(B + 2, RdB(A + 2) * 2 Div 5);
  End;
End;

Procedure Dim(X1, Y1, X2, Y2 : LongInt);
Var X, Y, B, C : LongInt;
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
      C := Fb[B + X];
      If C < 80 Then Fb[B + X] := 100 + C;
    End;
  End;
End;

Procedure DrawCell(CX, CY, V : LongInt);
Var X, Y, GX, GY, C, O, H, B : LongInt;
Begin
  For Y := 0 To CS - 1 Do
  Begin
    GY := CY * CS + Y;
    B := GY * LW + CX * CS;
    For X := 0 To CS - 1 Do
    Begin
      GX := CX * CS + X;
      Case V Of
        CL_BRICK :
          Begin
            O := ((GY Div 4) And 1) * 4;
            If GY Mod 4 = 3 Then C := C_MORT
            Else If (GX + O) Mod 8 = 7 Then C := C_MORT
            Else If GY Mod 4 = 0 Then C := C_BRKH
            Else If (GX + O) Mod 8 = 6 Then C := C_BRKD
            Else C := C_BRK;
          End;
        CL_STEEL :
          Begin
            If (X = 0) Or (Y = 0) Then C := C_STLH
            Else If (X = CS - 1) Or (Y = CS - 1) Then C := C_STLD
            Else If (X >= 2) And (X <= 4) And (Y >= 2) And (Y <= 4) Then C := C_STLC
            Else C := C_STL;
          End;
        CL_WATER :
          Begin
            H := (GX + (GY Div 3) * 5 + Tick Div 4) Mod 12;
            If (GY Mod 3 = 0) And (H < 3) Then C := C_WATH
            Else If (GY Mod 3 = 2) And (H > 8) Then C := C_WATD
            Else C := C_WAT;
          End;
        CL_ICE :
          Begin
            If (GX + GY) Mod 9 = 0 Then C := C_ICEH
            Else If (GX + 2 * GY) Mod 13 = 0 Then C := C_ICED
            Else C := C_ICE;
          End;
      Else
        If ((GX * 7 + GY * 13) Mod 29) = 0 Then C := C_GND2 Else C := C_GND;
      End;
      Lg[B + X] := C;
    End;
  End;
End;

Procedure DrawBush(CX, CY : LongInt);
Var X, Y, GX, GY, H, C : LongInt;
Begin
  For Y := 0 To CS - 1 Do
    For X := 0 To CS - 1 Do
    Begin
      GX := CX * CS + X; GY := CY * CS + Y;
      H := ((GX * 37) Xor (GY * 91) Xor (GX * GY)) And 15;
      If H = 15 Then C := -1
      Else If H < 4 Then C := C_BUSHD
      Else If H < 6 Then C := C_BUSHH
      Else C := C_BUSH;
      If C >= 0 Then Lg[GY * LW + GX] := C;
    End;
End;

{ QG : le bas tel quel, celui du haut tourne d'un demi-tour (l'invite voit
  son propre QG a l'endroit) }
Procedure DrawBase(B : LongInt);
Var X, Y, C, X0, Y0, S : LongInt;
Begin
  X0 := 84;
  If B = 0 Then Y0 := 168 Else Y0 := 0;
  S := BaseDead[B] * 196;
  For Y := 0 To 13 Do
    For X := 0 To 13 Do
    Begin
      If B = 0 Then C := BasePix[S + Y * 14 + X] Else C := BasePix[S + (13 - Y) * 14 + 13 - X];
      If C = 255 Then C := C_GND;
      LPix(X0 + X, Y0 + Y, C);
    End;
End;

Function TankSet(J : LongInt) : LongInt;
Begin
  Case TK[J] Of
    K_P1 : TankSet := 0;
    K_P2 : TankSet := 1;
    K_BASIC : TankSet := 2;
    K_FAST : TankSet := 3;
    K_RAPID : TankSet := 4;
  Else
    TankSet := 9 - MinI(4, MaxI(1, THp[J]));
  End;
  If (TBon[J] <> 0) And ((Tick Div 4) Mod 2 = 0) Then TankSet := 9;
End;

Function TankSpr(K : LongInt) : LongInt;
Begin
  Case K Of
    K_P1, K_P2 : TankSpr := 0;
    K_BASIC : TankSpr := 1;
    K_FAST : TankSpr := 2;
    K_RAPID : TankSpr := 3;
  Else
    TankSpr := 4;
  End;
End;

{ etincelle d'apparition (etoile qui grossit et retrecit) }
Procedure Sparkle(X0, Y0, A : LongInt);
Var R, K : LongInt;
Begin
  R := A Mod 8;
  If R > 4 Then R := 8 - R;
  R := R + 2;
  For K := -R To R Do
  Begin
    LPix(X0 + 7 + K, Y0 + 7, C_SPARK);
    LPix(X0 + 7, Y0 + 7 + K, C_SPARK);
    If AbsI(K) < R - 1 Then
    Begin
      LPix(X0 + 7 + K, Y0 + 7 + K, C_YEL);
      LPix(X0 + 7 + K, Y0 + 7 - K, C_YEL);
    End;
  End;
  LPix(X0 + 7, Y0 + 7, C_WHITE);
End;

Procedure DrawTank(J : LongInt);
Var X, Y, C, O, Base_, K : LongInt;
Begin
  If TOn[J] = 2 Then
  Begin
    Sparkle(TX[J], TY[J], TAn[J]);
    Exit;
  End;
  O := ((TankSpr(TK[J]) * 4 + TD[J]) * 3 + TAn[J] Mod 3) * 196;
  Base_ := C_TK + TankSet(J) * 3;
  For Y := 0 To 13 Do
    For X := 0 To 13 Do
    Begin
      C := TankPix[O + Y * 14 + X];
      If C <> 0 Then
      Begin
        Case C Of
          1, 2, 3 : C := Base_ + C - 1;
          4 : C := C_BLACK;
          5 : C := C_TRD;
        Else
          C := C_TRL;
        End;
        LPix(TX[J] + X, TY[J] + Y, C);
      End;
    End;
  { bouclier : points qui tournent autour du char }
  If TSh[J] > 0 Then
    For K := 0 To 59 Do
      If (K + Tick) Mod 4 = 0 Then
      Begin
        If K < 15 Then LPix(TX[J] - 1 + K, TY[J] - 1, C_WHITE)
        Else If K < 30 Then LPix(TX[J] + 14, TY[J] - 1 + K - 15, C_WHITE)
        Else If K < 45 Then LPix(TX[J] + 14 - (K - 30), TY[J] + 14, C_WHITE)
        Else LPix(TX[J] - 1, TY[J] + 14 - (K - 45), C_WHITE);
      End;
End;

Procedure LDisc(Cx, Cy, R, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := -R To R Do
    For X := -R To R Do
      If X * X + Y * Y <= R * R + R Then LPix(Cx + X, Cy + Y, C);
End;

Procedure DrawXp(K : LongInt);
Var A, R : LongInt;
Begin
  A := XT[K];
  If XBig[K] = 0 Then
  Begin
    R := 1 + A Div 2;
    If R > 3 Then R := 7 - R;
    If R < 1 Then R := 1;
    LDisc(XX[K], XY[K], R + 1, C_EXP3);
    LDisc(XX[K], XY[K], R, C_EXP2);
    LPix(XX[K], XY[K], C_EXP1);
  End
  Else
  Begin
    If A < 10 Then R := 3 + A Else R := 13 - (A - 10);
    LDisc(XX[K], XY[K], R, C_EXP4);
    If R > 3 Then LDisc(XX[K] + (A Mod 3) - 1, XY[K], R - 3, C_EXP3);
    If R > 6 Then LDisc(XX[K], XY[K] + (A Mod 2), R - 6, C_EXP2);
    If R > 8 Then LDisc(XX[K], XY[K], R - 8, C_EXP1);
  End;
End;

Procedure DrawShell(K : LongInt);
Begin
  If (SD[K] And 1) = 0 Then
  Begin
    LRect(SX[K] - 1, SY[K] - 1, SX[K], SY[K] + 1, C_SHELL);
    LPix(SX[K] - 1 + Ord(SD[K] = 0), SY[K] + DY[SD[K]] * 2, C_SPARK);
  End
  Else
  Begin
    LRect(SX[K] - 1, SY[K] - 1, SX[K] + 1, SY[K], C_SHELL);
    LPix(SX[K] + DX[SD[K]] * 2, SY[K], C_SPARK);
  End;
End;

Procedure DrawBonus;
Var X, Y, C : LongInt;
Begin
  If (BnOn = 0) Or ((Tick Div 5) Mod 3 = 0) Then Exit;
  LRect(BnX, BnY, BnX + 13, BnY + 13, C_WHITE);
  LRect(BnX + 1, BnY + 1, BnX + 12, BnY + 12, C_DGRAY);
  For Y := 0 To 11 Do
    For X := 0 To 11 Do
    Begin
      C := BonPix[BnK * 144 + Y * 12 + X];
      If C <> 255 Then LPix(BnX + 1 + X, BnY + 1 + Y, C);
    End;
End;

Procedure RenderLg;
Var CX, CY, V, K : LongInt;
Begin
  For CY := 0 To NC - 1 Do
    For CX := 0 To NC - 1 Do
    Begin
      V := Mp[CY * NC + CX];
      If (V = CL_BUSH) Or (V = CL_BASE) Then DrawCell(CX, CY, CL_EMPTY) Else DrawCell(CX, CY, V);
    End;
  DrawBase(0);
  If Duel <> 0 Then DrawBase(1);
  If State <> S_TITLE Then
  Begin
    For K := 0 To MaxT - 1 Do If TOn[K] <> 0 Then DrawTank(K);
    For K := 0 To MaxS - 1 Do If SOn[K] <> 0 Then DrawShell(K);
  End;
  For CY := 0 To NC - 1 Do
    For CX := 0 To NC - 1 Do
      If Mp[CY * NC + CX] = CL_BUSH Then DrawBush(CX, CY);
  DrawBonus;
  For K := 0 To MaxXp - 1 Do If XOn[K] <> 0 Then DrawXp(K);
End;

{ terrain agrandi deux fois dans l'image de la fenetre (retourne d'un
  demi-tour pour l'invite) }
Procedure Upscale;
Var X, Y, C, A, B, LY : LongInt;
Begin
  For Y := 0 To LW - 1 Do
  Begin
    If Flip <> 0 Then LY := LW - 1 - Y Else LY := Y;
    A := (BH - 1 - Y * 2) * BW;
    B := A - BW;
    For X := 0 To LW - 1 Do
    Begin
      If Flip <> 0 Then C := Lg[LY * LW + LW - 1 - X] Else C := Lg[LY * LW + X];
      Fb[A + X * 2] := C; Fb[A + X * 2 + 1] := C;
      Fb[B + X * 2] := C; Fb[B + X * 2 + 1] := C;
    End;
  End;
End;

Function ScrX(X : LongInt) : LongInt;
Begin
  If Flip <> 0 Then ScrX := (LW - 1 - X) * 2 Else ScrX := X * 2;
End;

Function ScrY(Y : LongInt) : LongInt;
Begin
  If Flip <> 0 Then ScrY := (LW - 1 - Y) * 2 Else ScrY := Y * 2;
End;

Procedure Frame3(X1, Y1, X2, Y2, C : LongInt);
Begin
  Dim(X1, Y1, X2, Y2);
  Rect(X1, Y1, X2, Y1, C); Rect(X1, Y2, X2, Y2, C);
  Rect(X1, Y1, X1, Y2, C); Rect(X2, Y1, X2, Y2, C);
End;

Function PadReadyF : Boolean;
Begin
  PadReadyF := PadReady And (AutoAll = 0);
End;

{ char agrandi deux fois dans l'image de la fenetre (tableau de fin de niveau) }
Procedure BigTank(X0, Y0, Spr, S : LongInt);
Var T, C : LongInt;
Begin
  For T := 0 To 195 Do
  Begin
    C := TankPix[Spr * 12 * 196 + T];
    If C <> 0 Then
    Begin
      Case C Of
        1, 2, 3 : C := C_TK + S * 3 + C - 1;
        4 : C := C_BLACK;
        5 : C := C_TRD;
      Else
        C := C_TRL;
      End;
      Rect(X0 + (T Mod 14) * 2, Y0 + (T Div 14) * 2, X0 + (T Mod 14) * 2 + 1, Y0 + (T Div 14) * 2 + 1, C);
    End;
  End;
End;

Procedure DrawTally;
Var K, Y, N, P : LongInt; S : String;
Begin
  Rect(0, 0, FW - 1, FH - 1, C_BLACK);
  FbCenter(FW Div 2, 24, 'NIVEAU ' + IStr(Lev + 1) + ' GAGN' + Chr(144), C_GOLD, 2);
  FbCenter(FW Div 2, 70, 'Points : ' + NStr(PScore[0]), C_WHITE, 1);
  For K := 0 To 3 Do
  Begin
    Y := 106 + K * 44;
    N := Kills[K];
    P := (K + 1) * 100;
    BigTank(230, Y - 6, TankSpr(K_BASIC + K), K + 2);
    If StT <= 150 - 15 * (K + 1) Then
    Begin
      S := NStr(N * P);
      While Length(S) < 6 Do S := ' ' + S;
      FbTextSh(48, Y, S + ' pts', C_WHITE, 1);
      S := IStr(N);
      While Length(S) < 2 Do S := ' ' + S;
      FbTextSh(166, Y, S + ' x', C_WHITE, 1);
    End;
  End;
  If StT <= 75 Then
  Begin
    N := 0;
    For K := 0 To 3 Do N := N + Kills[K];
    Rect(48, 290, FW - 49, 291, C_WHITE);
    FbTextSh(48, 302, 'Total : ' + IStr(N) + ' chars d' + Chr(130) + 'truits', C_YEL, 1);
  End;
End;

Procedure DrawOverlay;
Var K, X, Y : LongInt; S : String;
Begin
  { points des chars detruits }
  For K := 0 To MaxPop - 1 Do
    If PopOn[K] <> 0 Then
    Begin
      S := IStr(PopV[K]);
      X := ScrX(PopX[K]) - Length(S) * 4;
      Y := ScrY(PopY[K]) - 8 - (30 - PopT[K]) Div 3;
      FbTextSh(X, Y, S, C_WHITE, 1);
    End;
  If State = S_TITLE Then
  Begin
    Frame3(24, 56, FW - 25, 304, C_BRK);
    FbCenter(FW Div 2, 72, 'BATAILLE', C_BRKH, 3);
    FbCenter(FW Div 2, 126, 'DE CHARS', C_BRKH, 3);
    FbCenter(FW Div 2, 190, '24 niveaux - 20 chars par niveau', C_WHITE, 1);
    FbCenter(FW Div 2, 210, 'Duel en ligne : menu Partie', C_LGRAY, 1);
    If (Tick Div 12) Mod 2 = 0 Then
    Begin
      If PadReadyF Then FbCenter(FW Div 2, 256, 'Entr' + Chr(130) + 'e ou A : jouer', C_YEL, 1)
      Else FbCenter(FW Div 2, 256, 'Entr' + Chr(130) + 'e : nouvelle partie', C_YEL, 1);
    End;
    Exit;
  End;
  If State = S_TALLY Then
  Begin
    DrawTally;
    Exit;
  End;
  If (State = S_OVER) Or (State = S_WIN) Then
  Begin
    Frame3(20, 120, FW - 21, 262, C_WHITE);
    If Duel <> 0 Then
    Begin
      If Winner = LocalP Then FbCenter(FW Div 2, 132, 'VICTOIRE', C_GOLD, 3)
      Else If Winner < 0 Then FbCenter(FW Div 2, 132, 'INTERROMPU', C_LGRAY, 3)
      Else FbCenter(FW Div 2, 132, 'D' + Chr(144) + 'FAITE', C_RED, 3);
      Case WinWhy Of
        0 : S := 'QG d' + Chr(130) + 'truit';
        1 : S := 'Plus de char';
      Else
        S := 'Abandon';
      End;
      If Winner < 0 Then S := 'Connexion perdue';
      FbCenter(FW Div 2, 192, S, C_WHITE, 1);
      FbCenter(FW Div 2, 212, 'Vous : ' + NStr(PScore[LocalP]) + '   ' + OppName + ' : ' + NStr(PScore[1 - LocalP]),
               C_WHITE, 1);
    End
    Else
    Begin
      If State = S_OVER Then FbCenter(FW Div 2, 132, 'PERDU', C_RED, 3)
      Else FbCenter(FW Div 2, 132, 'VICTOIRE', C_GOLD, 3);
      FbCenter(FW Div 2, 192, Banner2, C_WHITE, 1);
      FbCenter(FW Div 2, 212, 'Points : ' + NStr(PScore[0]), C_WHITE, 1);
    End;
    If (AutoAll = 0) And ((Tick Div 12) Mod 2 = 0) Then
    Begin
      If PadReadyF Then FbCenter(FW Div 2, 238, 'Entr' + Chr(130) + 'e ou A : rejouer', C_YEL, 1)
      Else FbCenter(FW Div 2, 238, 'Entr' + Chr(130) + 'e : rejouer', C_YEL, 1);
    End;
    Exit;
  End;
  If State = S_INTRO Then
  Begin
    Frame3(60, 140, FW - 61, 222, C_GOLD);
    If Duel <> 0 Then
    Begin
      FbCenter(FW Div 2, 152, 'DUEL', C_GOLD, 3);
      FbCenter(FW Div 2, 200, 'contre ' + OppName, C_WHITE, 1);
    End
    Else
    Begin
      FbCenter(FW Div 2, 152, 'NIVEAU ' + IStr(Lev + 1), C_GOLD, 3);
      FbCenter(FW Div 2, 200, '20 chars ennemis', C_WHITE, 1);
    End;
    Exit;
  End;
  If Paused <> 0 Then
  Begin
    Frame3(60, 150, FW - 61, 230, C_WHITE);
    FbCenter(FW Div 2, 160, 'PAUSE', C_WHITE, 3);
    If PadAsk <> 0 Then FbCenter(FW Div 2, 206, 'Nouvelle partie ? A : oui  B : non', C_YEL, 1)
    Else If PadOff <> 0 Then FbCenter(FW Div 2, 206, 'Manette d' + Chr(130) + 'branch' + Chr(130) + 'e', C_YEL, 1);
    Exit;
  End;
  If (Banner <> '') And (BannerT > 0) Then FbCenter(FW Div 2, 40, Banner, BannerC, 2);
  If (State = S_PLAY) And (OverT > 0) And (Duel = 0) Then
  Begin
    Y := 160 + OverT;
    Frame3(100, Y - 6, FW - 101, Y + 38, C_RED);
    FbCenter(FW Div 2, Y, 'PERDU', C_RED, 2);
  End;
End;

Procedure RenderField;
Begin
  RenderLg;
  Upscale;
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

{ char du panneau, taille reelle (14 x 14), couleur S }
Procedure PTank(X0, Y0, Spr, S : LongInt);
Var X, Y, C, O : LongInt;
Begin
  O := Spr * 12 * 196;
  For Y := 0 To 13 Do
    For X := 0 To 13 Do
    Begin
      C := TankPix[O + Y * 14 + X];
      If C <> 0 Then
      Begin
        Case C Of
          1, 2, 3 : C := C_TK + S * 3 + C - 1;
          4 : C := C_PBLACK;
          5 : C := C_TRD;
        Else
          C := C_TRL;
        End;
        Pix(X0 + X, Y0 + Y, C);
      End;
    End;
End;

{ petit char gris des ennemis a venir (7 x 7) }
Procedure PFoe(X0, Y0 : LongInt);
Begin
  Rect(X0, Y0 + 1, X0 + 1, Y0 + 6, C_PDARK);
  Rect(X0 + 5, Y0 + 1, X0 + 6, Y0 + 6, C_PDARK);
  Rect(X0 + 2, Y0 + 2, X0 + 4, Y0 + 5, C_PBLACK);
  Rect(X0 + 3, Y0, X0 + 3, Y0 + 2, C_PBLACK);
End;

Procedure Star(X0, Y0, C : LongInt);
Begin
  Rect(X0 + 4, Y0, X0 + 5, Y0 + 9, C);
  Rect(X0, Y0 + 3, X0 + 9, Y0 + 4, C);
  Rect(X0 + 2, Y0 + 5, X0 + 7, Y0 + 6, C);
  Rect(X0 + 1, Y0 + 7, X0 + 2, Y0 + 9, C);
  Rect(X0 + 7, Y0 + 7, X0 + 8, Y0 + 9, C);
End;

Function DiffName : String;
Begin
  Case Diff Of
    0 : DiffName := 'facile';
    1 : DiffName := 'normal';
  Else
    DiffName := 'difficile';
  End;
End;

Procedure PanelLives(Y, P, S : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MinI(Lives[P], 9) - 1 Do PTank(PX0 + 8 + K * 15, Y, 0, S);
  If Lives[P] <= 0 Then FbText(PX0 + 8, Y, '(aucun)', C_PDARK, 1);
End;

Procedure PanelSolo;
Var K, Y : LongInt;
Begin
  Field(28, 'Points', NStr(PScore[0]));
  Field(70, 'Record', NStr(Best));
  Field(112, 'Niveau', IStr(Lev + 1) + ' / ' + IStr(NLev));
  FbText(PX0 + 8, 154, 'Chars', C_PBLACK, 1);
  PanelLives(172, 0, 0);
  FbText(PX0 + 8, 192, 'Ennemis ' + Chr(133) + ' venir', C_PBLACK, 1);
  Sunken(PX0 + 8, 210, PX0 + PW - 9, 236);
  For K := 0 To 19 - FoeNext Do PFoe(PX0 + 12 + (K Mod 10) * 13, 213 + (K Div 10) * 11);
  FbText(PX0 + 8, 244, 'Arme', C_PBLACK, 1);
  For K := 0 To 2 Do
    If K < TWp[0] Then Star(PX0 + 56 + K * 14, 246, C_GOLD) Else Star(PX0 + 56 + K * 14, 246, C_PDARK);
  Y := 266;
  If TSh[0] > 0 Then
  Begin
    FbText(PX0 + 8, Y, 'Bouclier ' + IStr((TSh[0] + 24) Div 25) + ' s', C_PNAVY, 1);
    Y := Y + 16;
  End;
  If FreezeT > 0 Then
  Begin
    FbText(PX0 + 8, Y, 'Sablier ' + IStr((FreezeT + 24) Div 25) + ' s', C_PNAVY, 1);
    Y := Y + 16;
  End;
  If WallTm[0] > 0 Then
  Begin
    FbText(PX0 + 8, Y, 'Rempart ' + IStr((WallTm[0] + 24) Div 25) + ' s', C_PNAVY, 1);
    Y := Y + 16;
  End;
  FbText(PX0 + 8, 342, 'Jeu ' + DiffName, C_PDARK, 1);
End;

Procedure PanelDuel;
Var P, Y, K, Q : LongInt; S : String;
Begin
  For K := 0 To 1 Do
  Begin
    If K = 0 Then P := LocalP Else P := 1 - LocalP;
    Y := 30 + K * 118;
    If K = 0 Then S := 'Vous' Else S := Copy(OppName, 1, 14);
    PTank(PX0 + 8, Y, 0, P);
    FbText(PX0 + 28, Y - 1, S, C_PBLACK, 1);
    Field(Y + 16, 'Points', NStr(PScore[P]));
    PanelLives(Y + 60, P, P);
    For Q := 0 To 2 Do
      If Q < TWp[P] Then Star(PX0 + 8 + Q * 14, Y + 80, C_GOLD) Else Star(PX0 + 8 + Q * 14, Y + 80, C_PDARK);
    If BaseDead[P] <> 0 Then FbText(PX0 + 56, Y + 78, 'QG d' + Chr(130) + 'truit', C_PRED, 1)
    Else If WallTm[P] > 0 Then FbText(PX0 + 56, Y + 78, 'Rempart', C_PNAVY, 1)
    Else If TFz[P] > 0 Then FbText(PX0 + 56, Y + 78, 'Fig' + Chr(130), C_PNAVY, 1);
  End;
  FbText(PX0 + 8, 272, 'Duel en ligne', C_PNAVY, 1);
  FbText(PX0 + 8, 290, 'QG ennemi ou', C_PDARK, 1);
  FbText(PX0 + 8, 306, IStr(DuelLives) + ' coups au but', C_PDARK, 1);
  If Online = 0 Then FbText(PX0 + 8, 342, 'Termin' + Chr(130), C_PDARK, 1)
  Else If NetHost <> 0 Then FbText(PX0 + 8, 342, 'H' + Chr(147) + 'te', C_PDARK, 1)
  Else FbText(PX0 + 8, 342, 'Invit' + Chr(130), C_PDARK, 1);
End;

Procedure RenderPanel;
Begin
  Rect(PX0, 0, PX0 + PW - 1, BH - 1, C_PANEL);
  Rect(PX0, 0, PX0 + PW - 1, 0, C_PWHITE); Rect(PX0, 0, PX0, BH - 1, C_PWHITE);
  Rect(PX0, BH - 1, PX0 + PW - 1, BH - 1, C_PDARK); Rect(PX0 + PW - 1, 0, PX0 + PW - 1, BH - 1, C_PDARK);
  FbText(PX0 + (PW - 17 * 8) Div 2, 5, 'Bataille de chars', C_PNAVY, 1);
  Rect(PX0 + 6, 24, PX0 + PW - 7, 24, C_PDARK); Rect(PX0 + 6, 25, PX0 + PW - 7, 25, C_PWHITE);
  If Duel <> 0 Then PanelDuel Else PanelSolo;
  PanelDirty := 0;
End;

{ ==================================================================== }
{ Jeu en ligne : GAMENET.DLL (chargee a la demande)                     }
{ ==================================================================== }

Var
  NetMod, FnLobby, FnSend, FnNext, FnNInfo, FnResult, FnNClose, FnPeer : LongInt;
  NetH, NetSeq, NetInT, NetEnded, NetRx, LastSentDir, LastSentFire : LongInt;
  NetBuf, RxB : Array[0..1023] Of Byte;
  NetInf : Array[0..8] Of LongInt;

Function NetProc(S : String) : LongInt;
Begin
  NetProc := ProcOf(NetMod, S);
End;

{ GAMENET.DLL n'est chargee qu'au premier "Jouer en ligne" : le jeu hors
  ligne ne charge pas la pile TCP/IP }
Procedure NetLoad;
Begin
  NetMod := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMENET'), LongInt(@NetMod)) <> 0 Then
  Begin
    NetMod := 0;
    Exit;
  End;
  FnLobby := NetProc('GNLOBBY'); FnSend := NetProc('GNSEND'); FnNext := NetProc('GNNEXT');
  FnNInfo := NetProc('GNINFO'); FnResult := NetProc('GNRESULT'); FnNClose := NetProc('GNCLOSE');
  FnPeer := NetProc('GNPEERNAME');
  If (FnLobby = 0) Or (FnSend = 0) Or (FnNext = 0) Or (FnNInfo = 0) Or (FnNClose = 0) Then NetMod := 0;
End;

Procedure NetPut(N : LongInt);
Begin
  If (Online = 0) Or (NetH = 0) Then Exit;
  Dummy := DllCall(FnSend, NetH, 255, LongInt(@NetBuf), N);
End;

Procedure Put32(Ofs, V : LongInt);
Begin
  NetBuf[Ofs] := V And 255; NetBuf[Ofs + 1] := (V Shr 8) And 255;
  NetBuf[Ofs + 2] := (V Shr 16) And 255; NetBuf[Ofs + 3] := (V Shr 24) And 255;
End;

Function Get32(Ofs : LongInt) : LongInt;
Begin
  Get32 := RxB[Ofs] Or (RxB[Ofs + 1] Shl 8) Or (RxB[Ofs + 2] Shl 16) Or (RxB[Ofs + 3] Shl 24);
End;

{ etat de la partie ('S', hote -> invite) dans NetBuf ; rend sa taille }
Function EncodeState : LongInt;
Var N, J, Cnt, F, M, K, C : LongInt;
Begin
  NetBuf[0] := Ord('S');
  Inc(NetSeq);
  NetBuf[1] := NetSeq And 255; NetBuf[2] := (NetSeq Shr 8) And 255;
  NetBuf[3] := State; NetBuf[4] := Lives[0]; NetBuf[5] := Lives[1];
  Put32(6, PScore[0]); Put32(10, PScore[1]);
  NetBuf[14] := TWp[0]; NetBuf[15] := TWp[1];
  NetBuf[16] := BaseDead[0] Or (BaseDead[1] Shl 1) Or (Ord(WallTm[0] > 0) Shl 2) Or (Ord(WallTm[1] > 0) Shl 3);
  NetBuf[17] := Events And 255; NetBuf[18] := (Events Shr 8) And 255;
  Events := 0;
  If BnOn <> 0 Then NetBuf[19] := BnK Else NetBuf[19] := 255;
  NetBuf[20] := BnX; NetBuf[21] := BnY;
  If Winner < 0 Then NetBuf[22] := 255 Else NetBuf[22] := Winner;
  NetBuf[23] := WinWhy;
  N := 24;
  { chars }
  Cnt := N; NetBuf[N] := 0; Inc(N);
  For J := 0 To MaxT - 1 Do
    If TOn[J] <> 0 Then
    Begin
      NetBuf[N] := J; NetBuf[N + 1] := TX[J]; NetBuf[N + 2] := TY[J];
      NetBuf[N + 3] := TD[J] Or (TMv[J] Shl 2) Or ((TAn[J] Mod 3) Shl 3);
      NetBuf[N + 4] := TK[J];
      F := 0;
      If TSh[J] > 0 Then F := F Or 1;
      If TBon[J] <> 0 Then F := F Or 2;
      If TFz[J] > 0 Then F := F Or 4;
      If TOn[J] = 2 Then F := F Or 8;
      NetBuf[N + 5] := F;
      If TOn[J] = 2 Then NetBuf[N + 6] := TAn[J] Else NetBuf[N + 6] := THp[J];
      N := N + 7;
      Inc(NetBuf[Cnt]);
    End;
  { obus }
  Cnt := N; NetBuf[N] := 0; Inc(N);
  For K := 0 To MaxS - 1 Do
    If SOn[K] <> 0 Then
    Begin
      NetBuf[N] := SX[K]; NetBuf[N + 1] := SY[K]; NetBuf[N + 2] := SD[K];
      N := N + 3;
      Inc(NetBuf[Cnt]);
    End;
  { explosions }
  Cnt := N; NetBuf[N] := 0; Inc(N);
  For K := 0 To MaxXp - 1 Do
    If XOn[K] <> 0 Then
    Begin
      NetBuf[N] := XX[K]; NetBuf[N + 1] := XY[K]; NetBuf[N + 2] := XT[K]; NetBuf[N + 3] := XBig[K];
      N := N + 4;
      Inc(NetBuf[Cnt]);
    End;
  { quarts changes (le reste part au paquet suivant) }
  M := MinI(NChg, (900 - N - 2) Div 3);
  NetBuf[N] := M And 255; NetBuf[N + 1] := M Shr 8;
  N := N + 2;
  For K := 0 To M - 1 Do
  Begin
    C := ChgList[K];
    ChgMark[C] := 0;
    NetBuf[N] := C And 255; NetBuf[N + 1] := C Shr 8; NetBuf[N + 2] := Mp[C];
    N := N + 3;
  End;
  For K := M To NChg - 1 Do ChgList[K - M] := ChgList[K];
  NChg := NChg - M;
  EncodeState := N;
End;

Procedure NetState;
Begin
  NetPut(EncodeState);
End;

{ invite : applique un paquet 'S' recu (dans RxB, N octets) }
Procedure ApplyState(N : LongInt);
Var P, K, J, M, F, Evs, C, OldLives : LongInt;
Begin
  If N < 29 Then Exit;
  OldLives := Lives[NetSlot];
  State := RxB[3]; Lives[0] := RxB[4]; Lives[1] := RxB[5];
  PScore[0] := Get32(6); PScore[1] := Get32(10);
  TWp[0] := RxB[14]; TWp[1] := RxB[15];
  BaseDead[0] := RxB[16] And 1; BaseDead[1] := (RxB[16] Shr 1) And 1;
  WallTm[0] := (RxB[16] Shr 2) And 1; WallTm[1] := (RxB[16] Shr 3) And 1;
  Evs := RxB[17] Or (RxB[18] Shl 8);
  If RxB[19] = 255 Then BnOn := 0
  Else
  Begin
    BnOn := 1; BnK := RxB[19] Mod 6; BnX := RxB[20]; BnY := RxB[21];
  End;
  If RxB[22] = 255 Then Winner := -1 Else Winner := RxB[22];
  WinWhy := RxB[23];
  P := 24;
  For J := 0 To MaxT - 1 Do TOn[J] := 0;
  M := RxB[P]; Inc(P);
  For K := 1 To M Do
  Begin
    If P + 7 > N Then Exit;
    J := RxB[P] Mod MaxT;
    TOn[J] := 1; TX[J] := MinI(RxB[P + 1], LW - 14); TY[J] := MinI(RxB[P + 2], LW - 14);
    TD[J] := RxB[P + 3] And 3; TMv[J] := (RxB[P + 3] Shr 2) And 1; TAn[J] := ((RxB[P + 3] Shr 3) And 3) Mod 3;
    TK[J] := RxB[P + 4] Mod 6;
    F := RxB[P + 5];
    TSh[J] := F And 1; TBon[J] := (F Shr 1) And 1; TFz[J] := (F Shr 2) And 1;
    If (F And 8) <> 0 Then
    Begin
      TOn[J] := 2; TAn[J] := RxB[P + 6];
    End
    Else THp[J] := RxB[P + 6];
    P := P + 7;
  End;
  For K := 0 To MaxS - 1 Do SOn[K] := 0;
  If P >= N Then Exit;
  M := RxB[P]; Inc(P);
  For K := 0 To M - 1 Do
  Begin
    If (P + 3 > N) Or (K >= MaxS) Then Exit;
    SOn[K] := 1; SX[K] := MinI(RxB[P], LW - 2); SY[K] := MinI(RxB[P + 1], LW - 2); SD[K] := RxB[P + 2] And 3;
    P := P + 3;
  End;
  For K := 0 To MaxXp - 1 Do XOn[K] := 0;
  If P >= N Then Exit;
  M := RxB[P]; Inc(P);
  For K := 0 To M - 1 Do
  Begin
    If (P + 4 > N) Or (K >= MaxXp) Then Exit;
    XOn[K] := 1; XX[K] := RxB[P]; XY[K] := RxB[P + 1]; XT[K] := RxB[P + 2]; XBig[K] := RxB[P + 3] And 1;
    P := P + 4;
  End;
  If P + 2 > N Then Exit;
  M := RxB[P] Or (RxB[P + 1] Shl 8);
  P := P + 2;
  For K := 1 To M Do
  Begin
    If P + 3 > N Then Exit;
    C := RxB[P] Or (RxB[P + 1] Shl 8);
    If C < NC * NC Then Mp[C] := RxB[P + 2] Mod 7;
    P := P + 3;
  End;
  { sons et vibrations de l'hote }
  For K := 0 To 15 Do
    If (Evs And (1 Shl K)) <> 0 Then PlaySnd(K);
  If Lives[NetSlot] < OldLives Then PadRumble(255, 220, 18, 1)
  Else If (Evs And (1 Shl SN_HQ)) <> 0 Then PadRumble(255, 255, 30, 1);
  PanelDirty := 1;
End;

{ resultat au serveur (0 perdu, 1 gagne, 2 nul) puis fermeture }
Procedure NetDone(Outcome : LongInt);
Begin
  If Online = 0 Then Exit;
  If FnResult <> 0 Then Dummy := DllCall(FnResult, NetH, PScore[NetSlot], Outcome, 0);
  Dummy := DllCall(FnNClose, NetH, 0, 0, 0);
  NetH := 0; Online := 0;
End;

{ statistiques de fin de duel (GAMERS.DLL) et message }
Procedure DuelResult;
Var Me, Lost, Med : LongInt;
Begin
  Me := LocalP;
  Lost := DuelLives - Lives[Me];
  If Lost < 0 Then Lost := 0;
  If Winner = Me Then
  Begin
    If Lost = 0 Then Med := 1 Else If Lost <= 2 Then Med := 2 Else Med := 3;
    GmFinish(PScore[Me], 1, Med, 'Victoire en ligne contre ' + OppName);
    PlaySnd(SN_WIN);
    Msg := 'Victoire contre ' + OppName + ' !';
  End
  Else If Winner < 0 Then
  Begin
    GmFinish(PScore[Me], 2, 0, '');
    Msg := 'Connexion au serveur de jeux perdue : partie interrompue.';
  End
  Else If WinWhy = 2 Then
  Begin
    GmFinish(PScore[Me], 2, 0, '');
    PlaySnd(SN_OVER);
    Msg := 'Partie en ligne abandonn' + Chr(130) + 'e.';
  End
  Else
  Begin
    GmFinish(PScore[Me], 0, 0, '');
    PlaySnd(SN_OVER);
    Msg := 'D' + Chr(130) + 'faite en ligne contre ' + OppName + '.';
  End;
End;

{ fin annoncee par le reseau : 'O' de l'adversaire ou depart ($93) }
Procedure NetOver(W, Why : LongInt);
Begin
  If Winner < 0 Then
  Begin
    Winner := W; WinWhy := Why;
  End;
  If Winner = LocalP Then NetDone(1) Else NetDone(0);
  If (State = S_PLAY) And (Why <> 2) Then OverT := 60 Else FinishDuel;
  PanelDirty := 1;
End;

Procedure NetLost;
Begin
  Dummy := DllCall(FnNClose, NetH, 0, 0, 0);
  NetH := 0; Online := 0;
  If DuelDone = 0 Then
  Begin
    Winner := -1;
    FinishDuel;
    Winner := -1;
  End;
  PanelDirty := 1;
End;

{ abandon (F2, nouvelle partie, fermeture de la fenetre) }
Procedure NetAbandon;
Begin
  If Online = 0 Then Exit;
  If Winner < 0 Then
  Begin
    Winner := 1 - NetSlot; WinWhy := 2;
  End;
  If NetHost <> 0 Then NetState;
  NetBuf[0] := Ord('O'); NetBuf[1] := Winner; NetBuf[2] := WinWhy;
  NetPut(3);
  NetDone(0);
  FinishDuel;
End;

{ trames recues (16 au plus par tic) ; l'appel ne bloque jamais }
Procedure NetPoll;
Var T, K, N : LongInt; Inf : Array[0..1] Of LongInt;
Begin
  For K := 1 To 16 Do
  Begin
    If Online = 0 Then Exit;
    Inf[0] := 0; Inf[1] := -1;
    T := DllCall(FnNext, NetH, LongInt(@RxB), 1024, LongInt(@Inf));
    If T = 0 Then Exit;
    If T < 0 Then
    Begin
      NetLost;
      Exit;
    End;
    N := Inf[0];
    If (T = NET_DATA) And (N >= 1) Then
    Begin
      Inc(NetRx);
      Case Chr(RxB[0]) Of
        'I' :
          If (NetHost <> 0) And (N >= 3) Then
          Begin
            If RxB[1] < 4 Then RemDir := RxB[1] Else RemDir := -1;
            RemFire := Ord(RxB[2] <> 0);
          End;
        'S' : If NetHost = 0 Then ApplyState(N);
        'O' :
          If N >= 3 Then
          Begin
            If RxB[1] > 1 Then NetOver(-1, RxB[2]) Else NetOver(RxB[1], RxB[2]);
            Exit;
          End;
      End;
    End
    Else If T = NET_PEERLEFT Then
    Begin
      NetOver(LocalP, 2);
      Exit;
    End;
  End;
End;

{ invite : commandes vers l'hote, a chaque changement et au moins tous les
  4 pas (direction deja tournee d'un demi-tour : l'image l'est aussi) }
Procedure GuestSend;
Var D : LongInt;
Begin
  If InDir >= 0 Then D := (InDir + 2) Mod 4 Else D := 255;
  Inc(NetInT);
  If (D = LastSentDir) And (InFire = LastSentFire) And (NetInT < 4) Then Exit;
  NetBuf[0] := Ord('I'); NetBuf[1] := D; NetBuf[2] := InFire;
  NetPut(3);
  LastSentDir := D; LastSentFire := InFire; NetInT := 0;
End;

{ hote : etat a chaque pas ; a la fin, dernier etat, 'O', resultat }
Procedure HostSend;
Begin
  If Online = 0 Then Exit;
  NetState;
  If (Winner >= 0) And (NetEnded = 0) Then
  Begin
    NetEnded := 1;
    NetBuf[0] := Ord('O'); NetBuf[1] := Winner; NetBuf[2] := WinWhy;
    NetPut(3);
    If Winner = 0 Then NetDone(1) Else NetDone(0);
  End;
End;

Procedure DuelNew;
Begin
  Duel := 1; Flip := NetSlot;
  LoadMap(-1);
  ClearActors;
  TrackChg := NetHost; NChg := 0;
  PScore[0] := 0; PScore[1] := 0; Lives[0] := DuelLives; Lives[1] := DuelLives; TWp[0] := 0; TWp[1] := 0;
  BaseDead[0] := 0; BaseDead[1] := 0; WallTm[0] := 0; WallTm[1] := 0; FreezeT := 0;
  Winner := -1; WinWhy := 0; OverT := 0; LostLives := 0; GameMs := 0; DuelDone := 0; Paused := 0;
  PlaceP(0); PlaceP(1);
  DuelBonT := 200; Banner := ''; BannerT := 0;
  State := S_INTRO; StT := 50;
  RemDir := -1; RemFire := 0; NetSeq := 0; NetEnded := 0; NetInT := 0; NetRx := 0;
  LastSentDir := -2; LastSentFire := -1;
  PlaySnd(SN_START);
  Events := 0;
  GmStart;
  Inc(Games);
  PanelDirty := 1;
End;

{ ==================================================================== }
{ Fenetre : barre d'etat, dessin, minuterie                             }
{ ==================================================================== }

Var
  PadLast : LongInt;

Procedure SetMsg;
Begin
  If PadNoteT > 0 Then
  Begin
    Msg := PadNote;
    Exit;
  End;
  If (Duel <> 0) And (Online = 0) And (DuelDone <> 0) Then
  Begin
    { message de fin du duel (DuelResult), suivi de la suite }
    If Pos('F2', Msg) = 0 Then Msg := Msg + ' Entr' + Chr(130) + 'e ou F2 : nouvelle partie.';
    Exit;
  End;
  If Online <> 0 Then
  Begin
    If State = S_INTRO Then Msg := 'Duel en ligne contre ' + OppName + ' : d' + Chr(130) + 'part...'
    Else If PadReadyF Then Msg := 'En ligne contre ' + OppName + ' : croix, A tirer. F2 : abandonner.'
    Else Msg := 'En ligne contre ' + OppName + ' : fl' + Chr(138) + 'ches, Espace. F2 : abandonner.';
    Exit;
  End;
  If (Paused <> 0) And (PadOff <> 0) Then
  Begin
    Msg := 'Manette d' + Chr(130) + 'branch' + Chr(130) + 'e : pause (Menu, A ou P).';
    Exit;
  End;
  If AutoAll <> 0 Then Msg := 'D' + Chr(130) + 'monstration : l''ordinateur conduit (F2 : jouer).'
  Else If State = S_TITLE Then Msg := 'Entr' + Chr(130) + 'e : nouvelle partie   F1 : r' + Chr(138) + 'gles du jeu'
  Else If (State = S_OVER) Or (State = S_WIN) Then
    Msg := 'Partie termin' + Chr(130) + 'e : Entr' + Chr(130) + 'e pour rejouer.'
  Else If State = S_TALLY Then Msg := 'Niveau gagn' + Chr(130) + ' ! Entr' + Chr(130) + 'e : niveau suivant.'
  Else If (Paused <> 0) And (PadAsk <> 0) Then Msg := 'Nouvelle partie ? A : oui ; B ou Menu : non.'
  Else If Paused <> 0 Then Msg := 'Pause : P ou Echap pour reprendre.'
  Else If PadReadyF Then Msg := 'Manette : croix ou stick, A : tirer, Menu : pause'
  Else Msg := 'Fl' + Chr(138) + 'ches : rouler   Espace : tirer   P : pause';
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

Procedure PadPoll; Forward;

{ commandes du joueur pour ce pas : clavier (fleches tenues : repetition
  du clavier), manette, ou l'ordinateur (demonstration) }
Procedure ReadInput(Vis : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 3 Do If KeyT[K] > 0 Then Dec(KeyT[K]);
  If FireT > 0 Then Dec(FireT);
  InDir := -1; InFire := 0;
  If Vis = 0 Then Exit;
  If (KeyLast >= 0) And (KeyT[KeyLast] > 0) Then InDir := KeyLast
  Else
    For K := 0 To 3 Do If KeyT[K] > 0 Then InDir := K;
  If PadDir >= 0 Then InDir := PadDir;
  If (FireT > 0) Or (PadFire <> 0) Then InFire := 1;
End;

{ le jeu avance au temps reel (un pas = 40 ms), jusqu'a 4 pas de
  rattrapage. Hors ligne, il est suspendu quand un menu est ouvert ou que
  la fenetre n'est pas active ; en ligne, la partie continue (rien n'est
  dessine) }
Procedure TimerTick;
Var K, Now, Steps, N, Cap, Vis, Hidden : LongInt;
Begin
  If (InDlg > 0) Or (Client = 0) Then Exit;
  If (Modal <> 0) And (Online = 0) Then Exit;
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  Hidden := Ord((Modal <> 0) Or (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Or
                (WinQueryActiveWindow(HWND_DESKTOP) <> Frame));
  Vis := 1;
  If Hidden <> 0 Then
  Begin
    WasActive := 0;
    If Online = 0 Then
    Begin
      LastMs := SndNow;
      PadQuiet;
      Exit;
    End;
    Vis := 0;
  End
  Else If WasActive = 0 Then
  Begin
    WasActive := 1;
    Redraw;
    If Online = 0 Then
    Begin
      LastMs := SndNow;
      Exit;
    End;
  End;
  If Vis <> 0 Then PadPoll
  Else
  Begin
    PadDir := -1; PadFire := 0;
  End;
  Now := SndNow;
  K := Now - LastMs;
  LastMs := Now;
  If (K < 0) Or (K > 1000) Then K := 40;
  AccMs := AccMs + K;
  Steps := AccMs Div 40;
  AccMs := AccMs Mod 40;
  If Steps > 4 Then Steps := 4;
  If (Paused <> 0) And (Online = 0) Then Steps := 0;
  If Online <> 0 Then NetPoll;
  For N := 1 To Steps Do
  Begin
    Inc(Tick);
    ReadInput(Vis);
    If (Duel <> 0) And (NetHost = 0) Then
    Begin
      { invite : l'hote fait la partie ; ici, la fin de la scene }
      If OverT > 0 Then
      Begin
        Dec(OverT);
        If OverT = 0 Then FinishDuel;
      End;
    End
    Else
    Begin
      GameStep;
      If (Online <> 0) And (NetHost <> 0) Then HostSend;
    End;
  End;
  If (Online <> 0) And (NetHost = 0) And (Steps > 0) Then GuestSend;
  If PadNoteT > 0 Then Dec(PadNoteT);
  If (Vis = 0) Or (Steps = 0) Then Exit;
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
{ Commandes                                                             }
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
  SetMark(CM_LV0, Diff = 0); SetMark(CM_LV1, Diff = 1); SetMark(CM_LV2, Diff = 2);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, AutoAll <> 0);
  SetMark(CM_PAUSE, Paused <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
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

Function PadName : String;
Var S : String;
Begin
  PadName := '';
  If (FnInfo = 0) Or (DllCall(FnInfo, PadIdx, LongInt(@GpInf), 0, 0) <> 0) Then Exit;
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
    LAdd('GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue au clavier.');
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
  R := DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  N := DllCall(FnCount, 0, 0, 0, 0);
  LAdd('Manette choisie : ' + IStr(PadIdx + 1));
  If PadUse <> 0 Then LAdd(' (utilis' + Chr(130) + 'e par le jeu).' + Chr(10))
  Else LAdd(' (le jeu ne l''utilise pas : menu Manette).' + Chr(10));
  If Cn <> 0 Then LAdd('Connexion : branch' + Chr(130) + 'e et pr' + Chr(136) + 'te (' + IStr(GpSt[8]) +
                       ' rapports re' + Chr(135) + 'us).' + Chr(10))
  Else If PadIdx < N Then LAdd('Connexion : d' + Chr(130) + 'branch' + Chr(130) + 'e.' + Chr(10))
  Else LAdd('Connexion : aucune manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'tect' + Chr(130) + 'e.' + Chr(10));
  If (PadIdx < N) And (FnInfo <> 0) And (DllCall(FnInfo, PadIdx, LongInt(@GpInf), 0, 0) = 0) Then
  Begin
    LAdd('Nom : ' + GpZStr(192) + Chr(10));
    If GpZStr(128) <> '' Then LAdd('Fabricant : ' + GpZStr(128) + Chr(10));
    LAdd('Protocole : ' + GpZStr(320) + Chr(10));
    LAdd('Identifiant USB : ' + Hex4(RdL(LongInt(@GpInf))) + ':' + Hex4(RdL(LongInt(@GpInf) + 4)));
    If RdL(LongInt(@GpInf) + 64) <> 0 Then LAdd(' ; vibreur : oui' + Chr(10)) Else LAdd(' ; vibreur : non' + Chr(10));
    LAdd('Contr' + Chr(147) + 'leur : ' + GpZStr(384) + ', port ' + IStr(RdL(LongInt(@GpInf) + 20)) + Chr(10));
  End;
  LAdd(Chr(10) + 'Manettes connues : ' + IStr(N));
  If FnHosts <> 0 Then LAdd(' ; contr' + Chr(147) + 'leurs USB : ' + IStr(DllCall(FnHosts, 0, 0, 0, 0)));
  LAdd('.');
  Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
End;

Procedure PadReset;
Begin
  PadQuiet;
  PadConn := 0; PadPend := 0; PadAsk := 0; PadPrev := 0;
  PadDir := -1; PadFire := 0;
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Prot' + Chr(130) + 'gez votre quartier g' + Chr(130) + 'n' + Chr(130) + 'ral (le bunker au drapeau, en bas) et ' +
       'd' + Chr(130) + 'truisez les 20 chars ennemis de chaque niveau ; ils arrivent par le haut, 4 ' + Chr(133) +
       ' la fois au plus. 24 niveaux.' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('Briques : un obus les casse par quarts. Acier : seule l''arme au niveau 3 le casse. Eau : ' +
       'infranchissable (les obus passent). Buissons : ils cachent les chars. Glace : on glisse.' + Chr(13) + Chr(10) +
       Chr(13) + Chr(10));
  LAdd('Ennemis : l' + Chr(130) + 'ger (gris, 100 points), rapide (bleu, 200), tir rapide (orange, 300), ' +
       'blind' + Chr(130) + ' (4 coups, 400). Les chars rouges qui clignotent laissent un bonus.' + Chr(13) + Chr(10) +
       Chr(13) + Chr(10));
  LAdd('Bonus (500 points) : ' + Chr(130) + 'toile (arme : obus rapides, deux obus, obus qui cassent l''acier), ' +
       'bouclier (10 s), rempart (mur d''acier autour du QG, 20 s), bombe (d' + Chr(130) + 'truit les ennemis), ');
  LAdd('sablier (ennemis fig' + Chr(130) + 's 10 s), char (une vie). Une vie de plus tous les 20 000 points.' +
       Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('En ligne (Partie, Jouer en ligne) : duel ' + Chr(133) + ' deux, chacun son QG ; on gagne en d' + Chr(130) +
       'truisant le QG adverse ou en touchant 5 fois le char adverse.');
  Dummy := LMsgBox('R' + Chr(138) + 'gles de Bataille de chars', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Fl' + Chr(138) + 'ches : rouler (haut, bas, gauche, droite)' + Chr(13) + Chr(10));
  LAdd('Espace ou Ctrl : tirer' + Chr(13) + Chr(10));
  LAdd('Entr' + Chr(130) + 'e : commencer une partie, passer le tableau de fin de niveau' + Chr(13) + Chr(10));
  LAdd('P ou Echap : pause (pas en ligne)' + Chr(13) + Chr(10));
  LAdd('F2 : nouvelle partie (en ligne : abandonner)     F1 : r' + Chr(138) + 'gles' + Chr(13) + Chr(10) + Chr(13) +
       Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix ou stick gauche : rouler ; A ou g' + Chr(131) +
       'chette droite : tirer ; Menu (Start) : pause ou commencer ; A : commencer ou rejouer ; ');
  LAdd('Affichage (View/Back) : nouvelle partie, confirm' + Chr(130) + 'e par A (B : non). Vibrations quand le ' +
       'char ou le QG est d' + Chr(130) + 'truit, petites pour un ennemi d' + Chr(130) + 'truit ou un bonus. ');
  LAdd('Une manette d' + Chr(130) + 'branch' + Chr(130) + 'e met la partie en pause (hors ligne).');
  Dummy := LMsgBox('Commandes', MB_OK Or MB_INFORMATION);
End;

Function GameRunning : Boolean;
Begin
  GameRunning := (AutoAll = 0) And (Duel = 0) And ((State = S_INTRO) Or (State = S_PLAY) Or (State = S_TALLY));
End;

Function CanPause : Boolean;
Begin
  CanPause := (AutoAll = 0) And (Online = 0) And (Duel = 0) And ((State = S_INTRO) Or (State = S_PLAY));
End;

Procedure StartHuman;
Begin
  If GameRunning Then GmFinish(PScore[0], 2, 0, '');
  AutoAll := 0; PadAsk := 0; PadOff := 0;
  NewGame;
  SetMarks;
  Redraw;
End;

{ Partie -> Jouer en ligne... : boite de GAMENET.DLL (serveur, joueur,
  mot de passe ou clef) ; le duel commence quand l'adversaire est la }
Procedure NetStart;
Var H, K, WasP : LongInt; B : Array[0..63] Of Byte;
Begin
  If Online <> 0 Then
  Begin
    Dummy := Ask('Un duel en ligne est d' + Chr(130) + 'j' + Chr(133) + ' en cours.', 'Jouer en ligne',
                 MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If NetMod = 0 Then NetLoad;
  If NetMod = 0 Then
  Begin
    Dummy := Ask('Le jeu en ligne demande GAMENET.DLL et le r' + Chr(130) + 'seau TCP/IP (composant R' + Chr(130) +
                 'seau de l''installation).', 'Jouer en ligne', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  WasP := Paused;
  If CanPause Then Paused := 1;
  Inc(InDlg);
  PadQuiet;
  H := DllCall(FnLobby, Frame, Z('CHARS'), Z2('Bataille de chars'), 2);
  Dec(InDlg);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  LastMs := SndNow;
  If H <= 0 Then
  Begin
    Paused := WasP;
    Msg := 'Partie en ligne annul' + Chr(130) + 'e.';
    PadNote := Msg; PadNoteT := 75;
    Redraw;
    Exit;
  End;
  { la partie seule en cours est abandonnee }
  If GameRunning Then GmFinish(PScore[0], 2, 0, '');
  FillChar(NetInf, SizeOf(NetInf), 0);
  Dummy := DllCall(FnNInfo, H, LongInt(@NetInf), 0, 0);
  NetH := H; Online := 1;
  NetSlot := NetInf[2] And 1;
  If NetSlot = 0 Then NetHost := 1 Else NetHost := 0;
  OppName := 'Adversaire';
  If FnPeer <> 0 Then
  Begin
    FillChar(B, SizeOf(B), 0);
    If DllCall(FnPeer, H, 1 - NetSlot, LongInt(@B), 40) > 0 Then
    Begin
      OppName := '';
      K := 0;
      While (K < 40) And (B[K] <> 0) Do
      Begin
        OppName := OppName + Chr(B[K]);
        Inc(K);
      End;
      If OppName = '' Then OppName := 'Adversaire';
    End;
  End;
  Seed := (NetInf[5] And $7FFFFFFF) Or 1;
  AutoAll := 0; PadAsk := 0; PadOff := 0;
  DuelNew;
  If NetHost <> 0 Then HostSend Else GuestSend;
  SetMarks;
  Redraw;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW :
      If Online <> 0 Then
      Begin
        If Ask('Abandonner le duel en ligne contre ' + OppName + ' ?', 'Bataille de chars',
               MB_YESNO Or MB_QUERY) = MBID_YES Then NetAbandon;
        Redraw;
      End
      Else StartHuman;
    CM_ONLINE : NetStart;
    CM_PAUSE :
      If CanPause Then
      Begin
        Paused := 1 - Paused;
        PadAsk := 0; PadOff := 0;
        PlaySnd(SN_PAUSE);
        LastMs := SndNow;
        SetMarks;
        Redraw;
      End;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_LV0, CM_LV1, CM_LV2 :
      Begin
        Diff := Id - CM_LV0;
        If Diff = 2 Then MaxOn := 5 Else MaxOn := 4;
        SetMarks; PanelDirty := 1;
        Redraw;
      End;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
      End;
    CM_DEMO :
      If Online = 0 Then
      Begin
        If GameRunning Then GmFinish(PScore[0], 2, 0, '');
        AutoAll := 1 - AutoAll;
        Paused := 0; PadAsk := 0; PadOff := 0;
        If AutoAll <> 0 Then NewGame
        Else
        Begin
          NewGame;
          State := S_TITLE; Banner := '';
        End;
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
        LAdd('Bataille de chars pour OS2-Zero' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
        LAdd('Jeu de chars d''assaut en labyrinthe, vus de dessus : 24 niveaux, 4 sortes de chars ennemis, ' +
             '6 bonus, duel en ligne par le Serveur de jeux. Dessins, niveaux et sons propres ' + Chr(133) +
             ' OS2-Zero.' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
        LAdd('Sylvain Maltais - www.gladir.com/os2-0');
        Dummy := LMsgBox('A propos de Bataille de chars', MB_OK Or MB_INFORMATION);
      End;
  End;
End;

{ fleche : une seule direction a la fois (la derniere appuyee) }
Procedure Arrow(D : LongInt);
Var J : LongInt;
Begin
  If KeyT[D] > 0 Then KeyT[D] := 6 Else KeyT[D] := 14;
  For J := 0 To 3 Do If J <> D Then KeyT[J] := 0;
  KeyLast := D;
  If (FireT > 0) And (FireT < 6) Then FireT := 6;
End;

Procedure KeyEnter;
Begin
  If Online <> 0 Then Exit;
  If State = S_TALLY Then
  Begin
    If StT < 120 Then StT := 1;
    Exit;
  End;
  If (AutoAll <> 0) Or (State = S_TITLE) Or (State = S_OVER) Or (State = S_WIN) Then StartHuman;
End;

{ ==================================================================== }
{ Manette : lecture a chaque tic de la minuterie (jeu actif)            }
{ ==================================================================== }

Procedure PadAskNew;
Begin
  If Not CanPause Then Exit;
  Paused := 1; PadAsk := 1; PadOff := 0;
  LastMs := SndNow;
  SetMarks;
  Redraw;
End;

Procedure PadPoll;
Var R, B, Nw, Cn, Hat, Ax, Ay : LongInt; U, Dn, L, Rt : Boolean;
Begin
  PadDir := -1; PadFire := 0;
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
    If Cn <> 0 Then
    Begin
      PadPend := 0; PadPrev := GpSt[1]; PadOff := 0;
      PadNote := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
    End
    Else
    Begin
      RumbleT := 0; RumbleBig := 0;
      If PadAsk <> 0 Then
      Begin
        PadAsk := 0; PadOff := 1;
      End;
      If CanPause Then PadPend := 1;
      PadNote := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    End;
    PadNoteT := 75;
    PanelDirty := 1;
  End;
  If PadConn = 0 Then
  Begin
    { debranchee pendant la partie : pause (pas en ligne) }
    If (PadPend <> 0) And CanPause And (Paused = 0) Then
    Begin
      Paused := 1; PadAsk := 0; PadOff := 1; PadNoteT := 0;
      LastMs := SndNow;
      SetMarks;
      Redraw;
    End;
    PadPend := 0;
    Exit;
  End;
  B := GpSt[1];
  Nw := B And Not PadPrev;
  PadPrev := B;
  If (PadAsk <> 0) And (Paused = 0) Then PadAsk := 0;
  If PadAsk <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_VIEW)) <> 0 Then StartHuman
    Else If (Nw And (GB_B Or GB_MENU)) <> 0 Then Command(CM_PAUSE);
    Exit;
  End;
  { direction : croix, chapeau ou stick gauche (axe le plus incline) ; la
    direction tenue reste choisie tant qu'elle est appuyee }
  Hat := GpSt[10];
  Ax := GpSt[2]; Ay := GpSt[3];
  L := ((B And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7));
  Rt := ((B And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3));
  U := ((B And GB_UP) <> 0) Or (Hat = 7) Or (Hat = 0) Or (Hat = 1);
  Dn := ((B And GB_DOWN) <> 0) Or ((Hat >= 3) And (Hat <= 5));
  If (AbsI(Ax) > GP_DZ) Or (AbsI(Ay) > GP_DZ) Then
  Begin
    If AbsI(Ax) > AbsI(Ay) Then
    Begin
      If Ax > 0 Then Rt := True Else L := True;
    End
    Else If Ay > 0 Then U := True
    Else Dn := True;
  End;
  If U And (PadLast = 0) Then PadDir := 0
  Else If Rt And (PadLast = 1) Then PadDir := 1
  Else If Dn And (PadLast = 2) Then PadDir := 2
  Else If L And (PadLast = 3) Then PadDir := 3
  Else If U Then PadDir := 0
  Else If Dn Then PadDir := 2
  Else If L Then PadDir := 3
  Else If Rt Then PadDir := 1;
  If PadDir >= 0 Then PadLast := PadDir;
  If ((B And GB_A) <> 0) Or (GpSt[7] > 100) Then PadFire := 1;
  If (Nw And GB_A) <> 0 Then
  Begin
    If (AutoAll <> 0) Or (State = S_TITLE) Or (State = S_OVER) Or (State = S_WIN) Or (State = S_TALLY) Then KeyEnter
    Else If Paused <> 0 Then Command(CM_PAUSE);
  End
  Else If (Nw And GB_MENU) <> 0 Then
  Begin
    If (AutoAll <> 0) Or (State = S_TITLE) Or (State = S_OVER) Or (State = S_WIN) Then KeyEnter
    Else Command(CM_PAUSE);
  End
  Else If (Nw And GB_VIEW) <> 0 Then
  Begin
    If Online <> 0 Then Command(CM_NEW)
    Else If GameRunning Then PadAskNew
    Else StartHuman;
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    { fleche relachee : le char s'arrete tout de suite (sinon la minuterie
      de la fleche s'en charge) }
    KeyChar := False;
    If (Fl And KC_VIRTUALKEY) <> 0 Then
      Case Vk Of
        VK_UP : KeyT[0] := 0;
        VK_RIGHT : KeyT[1] := 0;
        VK_DOWN : KeyT[2] := 0;
        VK_LEFT : KeyT[3] := 0;
      End;
    Exit;
  End;
  { Ctrl seule : tirer }
  If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_CTRL) Then
  Begin
    FireT := 8;
    Exit;
  End;
  If (Fl And (KC_CTRL Or KC_ALT)) <> 0 Then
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
      VK_UP : Begin Arrow(0); Exit; End;
      VK_RIGHT : Begin Arrow(1); Exit; End;
      VK_DOWN : Begin Arrow(2); Exit; End;
      VK_LEFT : Begin Arrow(3); Exit; End;
      VK_SPACE : Begin FireT := 8; Exit; End;
      VK_NEWLINE, VK_ENTER : Begin KeyEnter; Exit; End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      ' ' : FireT := 8;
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
    WM_CLOSE :
      Begin
        If Online <> 0 Then NetAbandon
        Else If GameRunning Then GmFinish(PScore[0], 2, 0, '');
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
  TOk, TBad : LongInt;
  SaveMp, GMp, HMp : Array[0..NC * NC - 1] Of Byte;
  SvX, SvY, SvD, SvK, SvOn : Array[0..MaxT - 1] Of LongInt;

Procedure Bad(S : String);
Begin
  Inc(TBad);
  If TBad <= 12 Then Log('  erreur : ' + S);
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

Procedure ResetTest;
Var K : LongInt;
Begin
  AutoAll := 0; GodMode := 0; Diff := 1; FirstLev := 1; Duel := 0; Online := 0; NetHost := 0; NetSlot := 0;
  Flip := 0; FireT := 0; InDir := -1; InFire := 0; RemDir := -1; RemFire := 0; Paused := 0;
  For K := 0 To 3 Do KeyT[K] := 0;
End;

{ partie seule, terrain vide (QG compris), sans ennemi a venir, le char du
  joueur en (X, Y) tourne vers D }
Procedure EmptyField(X, Y, D : LongInt);
Var K : LongInt;
Begin
  ResetTest;
  NewGame;
  For K := 0 To NC * NC - 1 Do Mp[K] := CL_EMPTY;
  PutBase(0);
  ClearActors;
  State := S_PLAY; FoeNext := 0; SpawnT := 1000000;
  TOn[0] := 1; TK[0] := K_P1; TX[0] := X; TY[0] := Y; TD[0] := D; TSh[0] := 0; TWp[0] := 0; TRel[0] := 0;
  TAcc[0] := 0; TSl[0] := 0; TFz[0] := 0;
End;

Procedure PutCells(X1, Y1, X2, Y2, V : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do Mp[Y * NC + X] := V;
End;

Function CountV(V : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NC * NC - 1 Do If Mp[K] = V Then Inc(N);
  CountV := N;
End;

{ fait voler les obus jusqu'a ce qu'il n'y en ait plus (au plus N pas) }
Procedure FlyShells(N : LongInt);
Var K, J, Any : LongInt;
Begin
  For K := 1 To N Do
  Begin
    Any := 0;
    For J := 0 To MaxS - 1 Do If SOn[J] <> 0 Then Any := 1;
    If Any = 0 Then Exit;
    MoveShells;
    Timers;
  End;
End;

{ le joueur tire maintenant (rechargement remis a zero) }
Procedure Shoot(I : LongInt);
Begin
  TRel[I] := 0;
  Fire(I);
End;

{ chemin d'un char (2 x 2 quarts) entre deux places, les briques
  comptent comme passables (elles se cassent) }
Var
  Seen : Array[0..NC * NC - 1] Of Byte;
  Qu : Array[0..NC * NC - 1] Of LongInt;

Function HardAt(CX, CY : LongInt) : Boolean;
Var V : LongInt;
Begin
  HardAt := True;
  If (CX < 0) Or (CY < 0) Or (CX > NC - 2) Or (CY > NC - 2) Then Exit;
  V := Mp[CY * NC + CX];
  If (V = CL_STEEL) Or (V = CL_WATER) Or (V = CL_BASE) Then Exit;
  V := Mp[CY * NC + CX + 1];
  If (V = CL_STEEL) Or (V = CL_WATER) Or (V = CL_BASE) Then Exit;
  V := Mp[(CY + 1) * NC + CX];
  If (V = CL_STEEL) Or (V = CL_WATER) Or (V = CL_BASE) Then Exit;
  V := Mp[(CY + 1) * NC + CX + 1];
  If (V = CL_STEEL) Or (V = CL_WATER) Or (V = CL_BASE) Then Exit;
  HardAt := False;
End;

Function Reach(SX_, SY_, GX, GY : LongInt) : Boolean;
Var H, T, C, CX, CY, D, NX, NY : LongInt;
Begin
  For C := 0 To NC * NC - 1 Do Seen[C] := 0;
  H := 0; T := 0;
  Qu[T] := SY_ * NC + SX_; Inc(T); Seen[SY_ * NC + SX_] := 1;
  While H < T Do
  Begin
    C := Qu[H]; Inc(H);
    CX := C Mod NC; CY := C Div NC;
    For D := 0 To 3 Do
    Begin
      NX := CX + DX[D]; NY := CY + DY[D];
      If Not HardAt(NX, NY) Then
        If Seen[NY * NC + NX] = 0 Then
        Begin
          Seen[NY * NC + NX] := 1;
          Qu[T] := NY * NC + NX; Inc(T);
        End;
    End;
  End;
  Reach := Seen[GY * NC + GX] <> 0;
End;

{ aucun char ne doit etre dans un quart plein ni hors du terrain }
Function TanksOk : Boolean;
Var J, CX, CY : LongInt;
Begin
  TanksOk := False;
  For J := 0 To MaxT - 1 Do
    If TOn[J] = 1 Then
    Begin
      If (TX[J] < 0) Or (TY[J] < 0) Or (TX[J] > LW - 14) Or (TY[J] > LW - 14) Then Exit;
      For CY := TY[J] Div CS To (TY[J] + 13) Div CS Do
        For CX := TX[J] Div CS To (TX[J] + 13) Div CS Do
          If Solid(Mp[CY * NC + CX]) Then Exit;
    End;
  TanksOk := True;
End;

{ en ligne : les paquets de l'hote sont rejoues sur la carte de l'invite
  (GMp) jusqu'a ce que tous les changements soient partis ; rend la
  taille du plus long paquet }
Function SyncGuest : LongInt;
Var I, K, Mx, Rounds : LongInt;
Begin
  Mx := 0; Rounds := 0;
  Repeat
    NetHost := 1; NetSlot := 0;
    I := EncodeState;
    If I > Mx Then Mx := I;
    For K := 0 To I - 1 Do RxB[K] := NetBuf[K];
    For K := 0 To NC * NC - 1 Do
    Begin
      HMp[K] := Mp[K];
      Mp[K] := GMp[K];
    End;
    NetHost := 0; NetSlot := 1;
    ApplyState(I);
    For K := 0 To NC * NC - 1 Do
    Begin
      GMp[K] := Mp[K];
      Mp[K] := HMp[K];
    End;
    Inc(Rounds);
  Until (NChg = 0) Or (Rounds > 20);
  NetHost := 1; NetSlot := 0;
  SyncGuest := Mx;
End;

Procedure RunTests;
Var K, N, I, J, L, A, B, C, X, Y, Sc, Lv, Gm, Mx, Kl, Bq, Bo : LongInt;
Begin
  TOk := 0; TBad := 0;
  Log('CHARS /TEST : Bataille de chars');
  InitGraphics;
  { 1. les 24 niveaux }
  For L := 0 To NLev - 1 Do
  Begin
    LoadMap(L);
    N := 0;
    For K := 0 To 3 Do N := N + LevFoe[L * 4 + K];
    If N <> 20 Then Bad('niveau ' + IStr(L + 1) + ' : ' + IStr(N) + ' ennemis');
    If (Mp[24 * NC + 12] <> CL_BASE) Or (Mp[25 * NC + 13] <> CL_BASE) Then Bad('niveau ' + IStr(L + 1) + ' : QG');
    For K := 0 To 7 Do If Mp[WallCell(0, K)] <> CL_BRICK Then Bad('niveau ' + IStr(L + 1) + ' : mur du QG');
    If HardAt(0, 0) Or HardAt(12, 0) Or HardAt(24, 0) Or HardAt(8, 24) Then Bad('niveau ' + IStr(L + 1) + ' : apparition');
    If Not (Reach(8, 24, 0, 0) And Reach(8, 24, 12, 0) And Reach(8, 24, 24, 0)) Then
      Bad('niveau ' + IStr(L + 1) + ' : points d''apparition hors d''atteinte');
    If CountV(CL_EMPTY) > NC * NC - 40 Then Bad('niveau ' + IStr(L + 1) + ' : presque vide');
    Log('  niveau ' + IStr(L + 1) + ' : briques ' + IStr(CountV(CL_BRICK)) + ', acier ' + IStr(CountV(CL_STEEL)) +
        ', eau ' + IStr(CountV(CL_WATER)) + ', buissons ' + IStr(CountV(CL_BUSH)) + ', glace ' + IStr(CountV(CL_ICE)));
  End;
  LoadMap(-1);
  For K := 0 To NC * NC - 1 Do
    If Mp[K] <> Mp[NC * NC - 1 - K] Then Bad('duel : quart ' + IStr(K) + ' sans symetrique');
  If (Mp[0 * NC + 12] <> CL_BASE) Or (Mp[25 * NC + 13] <> CL_BASE) Then Bad('duel : QG');
  If Not Reach(8, 24, 16, 0) Then Bad('duel : les deux joueurs ne se rejoignent pas');
  If Not Reach(8, 24, 12, 2) Then Bad('duel : QG du haut hors d''atteinte');
  Verdict(1, '24 niveaux et carte du duel (QG, mur, apparitions, chemins, symetrie)');

  { 2. collisions : briques, acier, eau, buissons, bords, glace, grille }
  EmptyField(70, 120, 0);
  PutCells(10, 10, 11, 11, CL_BRICK);
  For K := 1 To 100 Do MoveTank(0, 0);
  If TY[0] <> 84 Then Bad('brique : y = ' + IStr(TY[0]) + ' (84 attendu)');
  EmptyField(70, 120, 0);
  PutCells(10, 10, 11, 11, CL_STEEL);
  For K := 1 To 100 Do MoveTank(0, 0);
  If TY[0] <> 84 Then Bad('acier : y = ' + IStr(TY[0]));
  EmptyField(70, 120, 0);
  PutCells(10, 10, 11, 11, CL_WATER);
  For K := 1 To 100 Do MoveTank(0, 0);
  If TY[0] <> 84 Then Bad('eau : y = ' + IStr(TY[0]));
  EmptyField(70, 120, 0);
  PutCells(10, 10, 11, 11, CL_BUSH);
  For K := 1 To 100 Do MoveTank(0, 0);
  If TY[0] <> 0 Then Bad('buissons : y = ' + IStr(TY[0]) + ' (0 attendu)');
  EmptyField(70, 101, 0);
  MoveTank(0, 1);
  If (TY[0] Mod CS <> 0) Or (TY[0] <> 98) Then Bad('virage : y = ' + IStr(TY[0]) + ' (98 attendu)');
  EmptyField(70, 101, 0);
  For K := 1 To 300 Do MoveTank(0, 1);
  If TX[0] <> LW - 14 Then Bad('bord droit : x = ' + IStr(TX[0]));
  { glace : le char glisse apres le relachement }
  EmptyField(14, 98, 1);
  For K := 1 To 10 Do MoveTank(0, 1);
  X := TX[0];
  For K := 1 To 10 Do MoveTank(0, -1);
  If TX[0] <> X Then Bad('sans glace, le char glisse');
  EmptyField(14, 98, 1);
  PutCells(0, 13, 25, 17, CL_ICE);
  For K := 1 To 10 Do MoveTank(0, 1);
  X := TX[0];
  For K := 1 To 10 Do MoveTank(0, -1);
  If TX[0] <= X + 4 Then Bad('glace : pas de glissade (' + IStr(TX[0] - X) + ' points)');
  { deux chars ne se traversent pas }
  EmptyField(70, 120, 0);
  TOn[2] := 1; TK[2] := K_BASIC; TX[2] := 70; TY[2] := 60; TD[2] := 2; THp[2] := 1;
  For K := 1 To 100 Do MoveTank(0, 0);
  If TY[0] <> 74 Then Bad('char contre char : y = ' + IStr(TY[0]) + ' (74 attendu)');
  Verdict(2, 'collisions (briques, acier, eau, buissons, bords, virage sur la grille, glace, chars)');

  { 3. briques cassees par quart }
  EmptyField(70, 120, 0);
  PutCells(9, 10, 12, 11, CL_BRICK);
  Shoot(0); FlyShells(60);
  If (Mp[11 * NC + 10] <> CL_EMPTY) Or (Mp[11 * NC + 11] <> CL_EMPTY) Then Bad('1er obus : les deux quarts touches restent');
  If (Mp[11 * NC + 9] <> CL_BRICK) Or (Mp[11 * NC + 12] <> CL_BRICK) Then Bad('1er obus : quarts voisins casses');
  If (Mp[10 * NC + 10] <> CL_BRICK) Or (Mp[10 * NC + 11] <> CL_BRICK) Then Bad('1er obus : la rangee suivante est cassee');
  If CountV(CL_BRICK) <> 6 + 8 Then Bad('1er obus : ' + IStr(CountV(CL_BRICK)) + ' quarts de briques (6 + 8 du mur du QG attendus)');
  Shoot(0); FlyShells(60);
  If CountV(CL_BRICK) <> 4 + 8 Then Bad('2e obus : ' + IStr(CountV(CL_BRICK)) + ' quarts de briques');
  { tir horizontal }
  EmptyField(14, 70, 1);
  PutCells(8, 9, 8, 12, CL_BRICK);
  Shoot(0); FlyShells(60);
  If (Mp[10 * NC + 8] <> CL_EMPTY) Or (Mp[11 * NC + 8] <> CL_EMPTY) Or (Mp[9 * NC + 8] <> CL_BRICK) Or
     (Mp[12 * NC + 8] <> CL_BRICK) Then Bad('tir vers la droite : mauvais quarts');
  Verdict(3, 'briques cassees quart par quart (deux quarts de front)');

  { 4. acier : arme 0 puis arme 3 }
  EmptyField(70, 120, 0);
  PutCells(10, 11, 11, 11, CL_STEEL);
  Shoot(0); FlyShells(60);
  If CountV(CL_STEEL) <> 2 Then Bad('arme 0 : acier casse');
  TWp[0] := 3;
  Shoot(0); FlyShells(60);
  If CountV(CL_STEEL) <> 0 Then Bad('arme 3 : acier intact (' + IStr(CountV(CL_STEEL)) + ')');
  TWp[0] := 2; TRel[0] := 0;
  Fire(0); TRel[0] := 0; Fire(0); TRel[0] := 0; Fire(0);
  If ShellsOf(0) <> 2 Then Bad('arme 2 : ' + IStr(ShellsOf(0)) + ' obus (2 attendus)');
  TWp[0] := 0; FlyShells(80); TRel[0] := 0;
  Fire(0); TRel[0] := 0; Fire(0);
  If ShellsOf(0) <> 1 Then Bad('arme 0 : ' + IStr(ShellsOf(0)) + ' obus (1 attendu)');
  Verdict(4, 'acier (arme 0 et 3), nombre d''obus selon l''arme');

  { 5. le QG touche : partie perdue }
  EmptyField(14, 14, 0);
  Mp[WallCell(0, 1)] := CL_EMPTY; Mp[WallCell(0, 2)] := CL_EMPTY;
  TOn[2] := 1; TK[2] := K_BASIC; TX[2] := 84; TY[2] := 130; TD[2] := 2; THp[2] := 1; TRel[2] := 0;
  FreezeT := 100000;
  Fire(2); FlyShells(60);
  If BaseDead[0] = 0 Then Bad('QG intact');
  If OverT = 0 Then Bad('la partie continue');
  For K := 1 To 120 Do GameStep;
  If State <> S_OVER Then Bad('etat ' + IStr(State) + ' (perdu attendu)');
  { obus du joueur sur son propre QG : perdu aussi }
  EmptyField(84, 120, 2);
  Mp[WallCell(0, 1)] := CL_EMPTY; Mp[WallCell(0, 2)] := CL_EMPTY;
  Shoot(0); FlyShells(60);
  If BaseDead[0] = 0 Then Bad('QG intact sous l''obus du joueur');
  { plus de char : perdu }
  EmptyField(84, 60, 2);
  Lives[0] := 1;
  KillPlayer(0, 2);
  For K := 1 To 120 Do GameStep;
  If State <> S_OVER Then Bad('plus de char : etat ' + IStr(State));
  Verdict(5, 'QG detruit et dernier char : partie perdue');

  { 6. ennemis : blindage, porteur de bonus, points }
  EmptyField(70, 120, 0);
  TOn[2] := 1; TK[2] := K_ARMOR; TX[2] := 70; TY[2] := 40; TD[2] := 2; THp[2] := 4; TRel[2] := 100; TBon[2] := 1;
  FreezeT := 100000;
  Sc := PScore[0];
  For K := 1 To 3 Do
  Begin
    Shoot(0); FlyShells(80);
  End;
  If (TOn[2] <> 1) Or (THp[2] <> 1) Then Bad('blinde apres 3 coups : ' + IStr(TOn[2]) + '/' + IStr(THp[2]));
  If BnOn = 0 Then Bad('le porteur n''a pas laisse de bonus');
  Shoot(0); FlyShells(80);
  If TOn[2] <> 0 Then Bad('blinde vivant apres 4 coups');
  If PScore[0] - Sc <> 400 Then Bad('points : ' + IStr(PScore[0] - Sc) + ' (400 attendus)');
  If Kills[3] <> 1 Then Bad('tableau : blindes = ' + IStr(Kills[3]));
  For K := 0 To 2 Do
  Begin
    EmptyField(70, 120, 0);
    TOn[2] := 1; TK[2] := K_BASIC + K; TX[2] := 70; TY[2] := 40; TD[2] := 2; THp[2] := 1; TRel[2] := 100;
    FreezeT := 100000;
    Shoot(0); FlyShells(80);
    If (TOn[2] <> 0) Or (PScore[0] <> (K + 1) * 100) Then Bad('sorte ' + IStr(K) + ' : ' + IStr(PScore[0]) + ' points');
  End;
  { les obus ennemis ne touchent pas les ennemis }
  EmptyField(14, 14, 0);
  TOn[2] := 1; TK[2] := K_BASIC; TX[2] := 70; TY[2] := 40; TD[2] := 2; THp[2] := 1; TRel[2] := 0;
  TOn[3] := 1; TK[3] := K_BASIC; TX[3] := 70; TY[3] := 100; TD[3] := 0; THp[3] := 1; TRel[3] := 100;
  FreezeT := 100000;
  Fire(2); FlyShells(80);
  If TOn[3] <> 1 Then Bad('un ennemi a detruit un ennemi');
  { obus contre obus }
  EmptyField(70, 140, 0);
  TOn[2] := 1; TK[2] := K_BASIC; TX[2] := 70; TY[2] := 0; TD[2] := 2; THp[2] := 1; TRel[2] := 0;
  FreezeT := 100000;
  Fire(2); Shoot(0); FlyShells(80);
  If (TOn[0] <> 1) Or (TOn[2] <> 1) Then Bad('les obus ne se sont pas annules');
  Verdict(6, 'ennemis (blindage 4 coups, porteur de bonus, points, obus)');

  { 7. bonus }
  EmptyField(70, 120, 0);
  BnK := B_STAR; TakeBonus(0);
  If TWp[0] <> 1 Then Bad('etoile');
  BnK := B_SHIELD; TakeBonus(0);
  If TSh[0] <> 250 Then Bad('bouclier');
  HitTank(0, 2);
  If TOn[0] <> 1 Then Bad('bouclier : char detruit');
  BnK := B_WALL; TakeBonus(0);
  For K := 0 To 7 Do If Mp[WallCell(0, K)] <> CL_STEEL Then Bad('rempart : quart ' + IStr(K));
  For K := 1 To 499 Do UpdWalls;
  If WallTm[0] <> 1 Then Bad('rempart : temps');
  UpdWalls;
  For K := 0 To 7 Do If Mp[WallCell(0, K)] <> CL_BRICK Then Bad('rempart : fin, quart ' + IStr(K));
  TOn[2] := 1; TK[2] := K_FAST; TX[2] := 0; TY[2] := 0; THp[2] := 1;
  TOn[3] := 1; TK[3] := K_ARMOR; TX[3] := 84; TY[3] := 0; THp[3] := 4;
  Sc := PScore[0];
  BnK := B_BOMB; TakeBonus(0);
  If (TOn[2] <> 0) Or (TOn[3] <> 0) Then Bad('bombe');
  If PScore[0] - Sc <> 500 Then Bad('bombe : points ' + IStr(PScore[0] - Sc));
  BnK := B_FREEZE; TakeBonus(0);
  If FreezeT <> 250 Then Bad('sablier');
  N := Lives[0];
  BnK := B_LIFE; TakeBonus(0);
  If Lives[0] <> N + 1 Then Bad('vie');
  BnOn := 1; BnK := B_STAR; BnX := TX[0] + 3; BnY := TY[0] - 2;
  Pickups;
  If BnOn <> 0 Then Bad('bonus non ramasse en roulant dessus');
  Verdict(7, 'bonus (etoile, bouclier, rempart, bombe, sablier, char, ramassage)');

  { 8. fin de niveau : tableau puis niveau suivant ; 24e : victoire }
  ResetTest;
  NewGame;
  State := S_PLAY; ClearActors; TOn[0] := 1; FoeNext := 20; Kills[0] := 12; Kills[3] := 8;
  N := Lives[0];
  For K := 1 To 61 Do GameStep;
  If State <> S_TALLY Then Bad('pas de tableau (etat ' + IStr(State) + ')');
  For K := 1 To 151 Do GameStep;
  If (State <> S_INTRO) Or (Lev <> 1) Then Bad('niveau suivant : etat ' + IStr(State) + ', niveau ' + IStr(Lev + 1));
  If Lives[0] <> N Then Bad('vies perdues au changement de niveau');
  For K := 1 To 51 Do GameStep;
  If State <> S_PLAY Then Bad('le niveau 2 ne commence pas');
  Lev := NLev - 1;
  State := S_PLAY; ClearActors; TOn[0] := 1; FoeNext := 20;
  For K := 1 To 220 Do GameStep;
  If State <> S_WIN Then Bad('apres le 24e niveau : etat ' + IStr(State));
  Verdict(8, 'fin de niveau, tableau, niveau suivant, victoire apres 24 niveaux');

  { 9. apparition des ennemis : 4 a l'ecran au plus, porteurs 4, 11, 18 }
  ResetTest;
  NewGame;
  GodMode := 1; FreezeT := 1000000;
  For K := 0 To NC * NC - 1 Do Mp[K] := CL_EMPTY;
  PutBase(0);
  For K := 1 To 1500 Do
  Begin
    GameStep;
    { les ennemis sortis vont se ranger plus bas : les places d'entree restent libres }
    For J := 2 To MaxT - 1 Do
      If TOn[J] = 1 Then
      Begin
        TX[J] := (J - 2) * 28; TY[J] := 84;
      End;
  End;
  N := 0;
  For J := 2 To MaxT - 1 Do If TOn[J] = 1 Then Inc(N);
  If (N <> 4) Or (FoeNext <> 4) Then Bad('ennemis : ' + IStr(N) + ' a l''ecran, ' + IStr(FoeNext) + ' sortis');
  N := 0;
  For J := 2 To MaxT - 1 Do If TBon[J] <> 0 Then Inc(N);
  If N <> 1 Then Bad('porteurs : ' + IStr(N) + ' (1 attendu parmi les 4 premiers)');
  Diff := 2; MaxOn := 5;
  For K := 1 To 300 Do
  Begin
    GameStep;
    For J := 2 To MaxT - 1 Do
      If TOn[J] = 1 Then
      Begin
        TX[J] := (J - 2) * 28; TY[J] := 84;
      End;
  End;
  N := 0;
  For J := 2 To MaxT - 1 Do If TOn[J] = 1 Then Inc(N);
  If N <> 5 Then Bad('difficile : ' + IStr(N) + ' a l''ecran (5 attendus)');
  GodMode := 0;
  Verdict(9, 'apparition des ennemis (4 a l''ecran, 5 au niveau difficile, porteurs de bonus)');

  { 10. paquets du jeu en ligne : l'etat de l'hote rejoue chez l'invite }
  For Kl := 0 To 1 Do
  Begin
    ResetTest;
    NetSlot := 0; NetHost := 1;
    DuelNew;
    For K := 0 To NC * NC - 1 Do GMp[K] := Mp[K];
    For K := 1 To 51 Do GameStep;
    For K := 1 To 400 Do
    Begin
      InDir := Rnd(5) - 1; InFire := Ord(Rnd(2) = 0);
      RemDir := Rnd(5) - 1; RemFire := Ord(Rnd(2) = 0);
      GameStep;
    End;
    { deuxieme essai : beaucoup de quarts changes d'un coup }
    If Kl = 1 Then
      For K := 0 To 399 Do SetCell(Rnd(NC * 10) + NC * 8, Rnd(3));
    BnOn := 1; BnK := B_FREEZE; BnX := 84; BnY := 84;
    For J := 0 To MaxT - 1 Do
    Begin
      SvOn[J] := TOn[J]; SvX[J] := TX[J]; SvY[J] := TY[J]; SvD[J] := TD[J]; SvK[J] := TK[J];
    End;
    A := PScore[0]; B := PScore[1]; C := Lives[0] * 16 + Lives[1]; Sc := ShellsOf(0) + ShellsOf(1);
    N := NChg;
    For K := 0 To NC * NC - 1 Do SaveMp[K] := Mp[K];
    Mx := SyncGuest;
    For K := 0 To NC * NC - 1 Do
      If GMp[K] <> SaveMp[K] Then Bad('quart ' + IStr(K) + ' : ' + IStr(GMp[K]) + ' / ' + IStr(SaveMp[K]));
    For J := 0 To MaxT - 1 Do
      If (TOn[J] <> SvOn[J]) Or ((TOn[J] <> 0) And ((TX[J] <> SvX[J]) Or (TY[J] <> SvY[J]) Or (TD[J] <> SvD[J]) Or
         (TK[J] <> SvK[J]))) Then Bad('char ' + IStr(J));
    If (PScore[0] <> A) Or (PScore[1] <> B) Or (Lives[0] * 16 + Lives[1] <> C) Then Bad('points ou vies');
    If (BnOn = 0) Or (BnK <> B_FREEZE) Then Bad('bonus');
    J := 0;
    For K := 0 To MaxS - 1 Do If SOn[K] <> 0 Then Inc(J);
    If J <> Sc Then Bad('obus : ' + IStr(J) + ' / ' + IStr(Sc));
    If Mx > 1000 Then Bad('paquet trop long : ' + IStr(Mx));
    Log('  duel de 400 pas : ' + IStr(N) + ' quarts changes, paquet le plus long ' + IStr(Mx) + ' octets, points ' +
        IStr(A) + ' / ' + IStr(B) + ', vies ' + IStr(C Div 16) + ' / ' + IStr(C Mod 16));
  End;
  { paquets abimes : l'invite ne doit pas planter }
  For K := 1 To 300 Do
  Begin
    N := Rnd(1024);
    For J := 0 To 1023 Do RxB[J] := Rnd(256);
    RxB[0] := Ord('S');
    NetHost := 0; NetSlot := 1;
    ApplyState(N);
  End;
  NetHost := 1; NetSlot := 0;
  Verdict(10, 'paquets du jeu en ligne (etat rejoue chez l''invite, decoupage, paquets abimes)');

  { 12. regles du duel }
  ResetTest;
  NetSlot := 0; NetHost := 1;
  DuelNew;
  For K := 1 To 51 Do GameStep;
  For I := 1 To DuelLives Do
  Begin
    For K := 1 To 80 Do GameStep;
    If TOn[1] <> 1 Then Bad('le joueur 2 ne reapparait pas (' + IStr(I) + ')');
    TSh[1] := 0;
    HitTank(1, 0);
  End;
  If (Winner <> 0) Or (WinWhy <> 1) Then Bad('5 coups : gagnant ' + IStr(Winner) + ', raison ' + IStr(WinWhy));
  If PScore[0] <> DuelLives * 1000 Then Bad('points du duel : ' + IStr(PScore[0]));
  For K := 1 To 80 Do GameStep;
  If (State <> S_OVER) Or (DuelDone = 0) Then Bad('fin du duel : etat ' + IStr(State));
  ResetTest;
  NetSlot := 0; NetHost := 1;
  DuelNew;
  For K := 1 To 51 Do GameStep;
  K := 0;
  While (TOn[1] <> 1) And (K < 300) Do
  Begin
    GameStep; Inc(K);
  End;
  { obus du joueur 2 sur le QG du bas, mur ouvert }
  Mp[WallCell(0, 1)] := CL_EMPTY; Mp[WallCell(0, 2)] := CL_EMPTY;
  For K := 0 To NC * NC - 1 Do If (K Mod NC >= 12) And (K Mod NC <= 13) And (K Div NC < 23) And (K Div NC > 1) Then Mp[K] := CL_EMPTY;
  TX[1] := 84; TY[1] := 60; TD[1] := 2; TRel[1] := 0;
  Fire(1); FlyShells(80);
  If (Winner <> 1) Or (WinWhy <> 0) Then Bad('QG du bas : gagnant ' + IStr(Winner));
  If PScore[1] <> 5000 Then Bad('QG : points ' + IStr(PScore[1]));
  NetHost := 0;
  Verdict(11, 'duel (5 coups, QG adverse, fin de partie)');

  { 13. dessin de toutes les scenes (sans fenetre) }
  ResetTest;
  NewGame;
  For K := 1 To 200 Do
  Begin
    GameStep;
    RenderField; RenderPanel;
  End;
  State := S_TALLY; StT := 50; RenderField;
  State := S_OVER; RenderField;
  State := S_TITLE; RenderField; RenderPanel;
  Flip := 1; Duel := 1; State := S_PLAY; RenderField; RenderPanel;
  Flip := 0; Duel := 0;
  Verdict(12, 'dessin du terrain, du tableau, des fins et du panneau');

  { 14. parties conduites par l'ordinateur }
  ResetTest;
  AutoAll := 1;
  NewGame;
  Lv := 0; Gm := 0; Kl := 0; N := 0; Bq := 0; Bo := 0;
  For K := 1 To 40000 Do
  Begin
    A := Lev;
    B := State;
    GameStep;
    If (State = S_INTRO) And (B = S_TALLY) Then Inc(Lv);
    If (State = S_OVER) And (B <> S_OVER) Then
    Begin
      Inc(Gm);
      If BaseDead[0] <> 0 Then Inc(Bq);
      If (BaseDead[0] <> 0) And (BaseBy < 2) Then Inc(Bo);
      Kl := Kl + Kills[0] + Kills[1] + Kills[2] + Kills[3];
    End;
    If Not TanksOk Then
    Begin
      Inc(N);
      If N < 4 Then Bad('char dans un mur au pas ' + IStr(K));
    End;
  End;
  Log('  40 000 pas (27 min) : ' + IStr(Lv) + ' niveaux gagnes, ' + IStr(Gm) + ' parties perdues, niveau ' +
      IStr(Lev + 1) + ', points ' + IStr(PScore[0]));
  Log('  pertes par le QG : ' + IStr(Bq) + ' (dont ' + IStr(Bo) + ' par le joueur), ennemis detruits ' + IStr(Kl));
  If Lv = 0 Then Bad('aucun niveau gagne par l''ordinateur');
  AutoAll := 0;
  Verdict(13, 'parties conduites par l''ordinateur (aucun char dans un mur)');

  Log('CHARS /TEST : ' + IStr(TOk) + ' essais reussis sur 13');
  Log('FIN');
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
  MItem(MIS_TEXT, 0, CM_ONLINE, 'Jouer en ~ligne...');
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause' + Chr(9) + 'P');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_LV0, 'Niveau ~facile (5 chars)');
  MItem(MIS_TEXT, 0, CM_LV1, 'Niveau ~normal');
  MItem(MIS_TEXT, 0, CM_LV2, 'Niveau ~difficile');
  MSep;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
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
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Bataille de chars');
  MenuClose;
  MenuClose;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Flg, Sw, Sh, FrW, FrH, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '-'; AutoAll := 0; Banner := ''; Banner2 := ''; BannerT := 0; BannerC := C_GOLD;
  Tick := 0; Client := 0; Frame := 0;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Modal := 0; Paused := 0; InDlg := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant;
  MdmFn := 0; FontH := 0; Diff := 1; Best := 0; Games := 0; GodMode := 0;
  FirstLev := 1; PanelDirty := 1; FireT := 0; KeyLast := -1; InDir := -1; InFire := 0;
  Online := 0; NetMod := 0; NetH := 0; NetSlot := 0; NetHost := 0; Duel := 0; Flip := 0; DuelDone := 0;
  OppName := 'Adversaire'; Winner := -1; Events := 0; TrackChg := 0; NChg := 0; MaxOn := 4;
  GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; FnGmBest := 0; GmId := -1; GmReported := 1;
  For K := 0 To 3 Do KeyT[K] := 0;
  For K := 0 To 15 Do SndLen[K] := 0;
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 0; PadVib := 1; PadIdx := 0;
  PadConn := 0; PadPrev := 0; PadPend := 0; PadAsk := 0; PadOff := 0; PadLast := -1;
  RumbleT := 0; RumbleBig := 0; PadDir := -1; PadFire := 0;
  PadNote := ''; PadNoteT := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If (Length(S) > 8) And (Copy(S, 1, 8) = '/NIVEAU:') Then
    Begin
      Val(Copy(S, 9, 20), FirstLev, E);
      If (FirstLev < 1) Or (FirstLev > NLev) Then FirstLev := 1;
    End;
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MakeSounds;
  MdmInit;
  GmLoad;
  Best := GmBest;
  PadLoad;
  If PadOk <> 0 Then
  Begin
    PadUse := 1;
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
  InitDark;
  InitGraphics;
  Dummy := WinRegisterClass(Hab, Z('CHARS'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('CHARS'), Z2('Bataille de chars'), 0, 0, 0,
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
  Else
  Begin
    Lev := FirstLev - 1;
    LoadMap(Lev);
    ClearActors;
    State := S_TITLE;
  End;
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
    Dummy := DllCall(FnClose, 0, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
