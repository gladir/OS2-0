{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2022 (prototype), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: LODERUNN - Coureur de filons, jeu de plates-formes ou l'on
                creuse le sol, pour le Presentation Manager d'OS2-Zero
                (dossier Jeux du bureau).
}

Program LODERUNN;

{$R-,S-,I-}

{ Compilation : OS2PC LODERUNN.PAS   (produit LODERUNN.EXE)

  Realise a partir du prototype LODERUNN.PAS du depot 7iles (jeu en mode
  texte : murs, echelles, cordes, or, un coureur qui monte et descend).
  Le prototype ne permettait pas de creuser et ses gardiens ne bougeaient
  pas ; ses tableaux reprenaient ceux d'un jeu commercial : ils sont
  remplaces par 20 niveaux originaux. Les regles sont celles du genre :

  - Ramasser toutes les pepites d'or du niveau. Alors des echelles
    cachees apparaissent : grimper tout en haut de l'ecran pour passer au
    niveau suivant (un coureur de plus a chaque niveau reussi).
  - Le coureur court sur les sols, monte et descend les echelles, se
    deplace le long des cordes (bas : lacher la corde) et tombe dans le
    vide ; une corde rattrape une chute. Il ne saute pas.
  - Creuser (Z a gauche, X a droite) : le coureur perce la brique en bas a
    gauche ou a droite de lui, si la case a cote de lui est vide. Le beton
    (gris) ne se creuse pas. Le trou se referme tout seul apres quelques
    secondes : ce qui est dedans meurt.
  - Les gardiens poursuivent le coureur (ils cherchent le plus court
    chemin). Un gardien qui tombe dans un trou y reste pris un moment,
    lache l'or qu'il portait au-dessus du trou, puis remonte ; on peut lui
    marcher sur la tete. Si le trou se referme sur lui, il reapparait en
    haut de l'ecran. Toucher un gardien coute un coureur.
  - Certaines briques sont des pieges : elles ne portent rien.
  - Points : pepite 250, gardien pris dans un trou 75, gardien enseveli
    75, niveau reussi 1 500.

  Fenetre de Presentation Manager avec menus et apparence d'OS/2 : le
  tableau de 28 x 16 cases de 20 points (image en memoire, seules les
  cases qui changent sont recopiees par GpiDrawBits), bande d'etat en
  bas (score, coureurs, niveau, or), barre d'etat. Les personnages sont
  dessines en traits et animes (course, echelle, corde, chute, creusage).
  Chaque niveau a ete verifie par un solveur (le meme qu'en /TEST) :
  toutes les pepites puis la sortie sont atteignables.

  Clavier : fleches (courir, grimper, descendre, lacher la corde), Z et X
  (creuser a gauche, a droite), R (recommencer le niveau : coute un
  coureur), P ou Echap (pause), Pg.Prec et Pg.Suiv (niveau precedent ou
  suivant, sans points), F2 (nouvelle partie), F1 (regles). Le
  Presentation Manager n'envoie pas le relachement des touches : une
  fleche reste enfoncee tant que la repetition du clavier arrive.
  Options : vitesse du jeu, gardiens (lents, normaux, rapides), son,
  demonstration (l'ordinateur suit la solution du solveur ; les gardiens
  ne l'arretent pas).
  Parametres : /SEED:n ; /NIVEAU:n ; /AUTO (demonstration) ; /NOSOUND ;
  /TEST (niveaux resolus par le solveur, chaque solution rejouee par le
  moteur, creuser et trous, gardiens, corde, echelle et chute ; resultats
  sur le port serie COM1).

  Manette de jeu (menu Manette) : GAMEPAD.DLL est chargee au demarrage
  par DosLoadModule et ses fonctions sont cherchees par nom
  (DosQueryProcAddr : GpOpen, GpClose, GpCount, GpPoll, GpInfo, GpRumble,
  GpHostCount), puis appelees par GpCall (adresse dans un registre, comme
  au Casse-Brique). Sans la DLL, ou sans manette branchee, le jeu se joue
  comme avant au clavier (le menu Manette est alors grise, sauf "Etat de
  la manette..."). GpOpen est appele une fois, GpPoll a chaque tic de la
  minuterie (WM_TIMER, 30 ms) et GpClose en sortant. Commandes : stick
  gauche (zone morte, l'axe le plus incline l'emporte) ou croix : courir,
  monter et descendre les echelles, lacher la corde, comme les fleches ;
  le coureur s'arrete des que le stick est relache (pas d'attente de la
  repetition du clavier) ; en diagonale, si la direction principale est
  impossible (pas d'echelle), l'autre est essayee. X, LB ou gachette
  gauche : creuser a gauche (comme Z) ; B, RB ou gachette droite :
  creuser a droite (comme X) ; A : creuser du cote ou regarde le coureur.
  Un appui pendant un pas est retenu un court moment (le trou est creuse
  a l'arrivee sur la case) tant que le bouton est tenu. A reprend aussi
  une partie en pause et relance une partie finie. Menu (Start) : pause ;
  Affichage (View/Back) : nouvelle partie, confirmee dans le jeu par A ou
  Affichage (B ou Menu : non) si une partie est en cours. Vibrations :
  forte quand un coureur est perdu, moyenne pour un niveau reussi ou un
  gardien enseveli, courte pour un gardien pris dans un trou, tres courte
  pour une pepite. Une manette debranchee pendant la partie la met en
  pause avec un message ; rebranchee, Menu, A, P ou Echap reprend.
  Reglages (en memoire) : utiliser la manette, vibrations, manette 1 a 4
  (pas de sensibilite : le deplacement se fait case par case). Pendant
  une boite de message, la manette n'est pas lue (Modal) et les
  vibrations sont coupees. La manette n'agit pas tant qu'un menu est
  ouvert ou qu'une autre fenetre est active (le jeu est alors suspendu). }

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
  VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21; VK_PAUSE = $0D;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_RESTART = 102; CM_NEXTLV = 103; CM_PREVLV = 104; CM_PAUSE = 105; CM_QUIT = 106;
  CM_SPD0 = 201; CM_SPD1 = 202; CM_SPD2 = 203; CM_GD0 = 204; CM_GD1 = 205; CM_GD2 = 206; CM_SOUND = 207;
  CM_DEMO = 208;
  CM_RULES = 301; CM_KEYS = 302; CM_ABOUT = 303;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402;
  CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  MIA_DISABLED = $4000;
  { manette (GAMEPAD.DLL) : boutons de TGpState, zone morte du stick ; GB_LT et GB_RT
    sont les gachettes (LT, RT) rangees ici au-dessus des 16 boutons gardes }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000; GB_LT = $10000; GB_RT = $20000;
  GP_DZ = 12000;

  MW = 28; MH = 16; TS = 20; NCell = MW * MH;
  FW = MW * TS; FH = MH * TS;               { tableau : 560 x 320 }
  BW = 560; BH = 344; OX = 8; OY = 8;       { + bande d'etat de 24 points }
  CWant = 576; CHWant = 382;
  MaxGd = 8; MaxQ = 229999;

  { cases }
  T_EMPTY = 0; T_BRICK = 1; T_SOLID = 2; T_LADDER = 3; T_ROPE = 4; T_TRAP = 5; T_HIDDEN = 6;
  { trou : duree totale, creusage, remplissage (pas de 40 ms) }
  DigLen = 8; OpenLen = 170; FillLen = 24; HoleLen = DigLen + OpenLen + FillLen;
  { durees d'un deplacement d'une case }
  NWalk = 5; NFall = 4;
  { etats }
  S_READY = 0; S_PLAY = 1; S_DEAD = 2; S_WON = 3; S_OVER = 4; S_END = 5;
  { poses }
  P_STAND = 0; P_RUN = 1; P_CLIMB = 5; P_ROPE = 7; P_FALL = 9; P_DIG = 10; P_TRAP = 11;

  { couleurs }
  C_BG = 0; C_BRICK = 1; C_BRICK2 = 2; C_MORTAR = 3; C_SOLID = 4; C_SOLID2 = 5; C_SOLID3 = 6; C_LAD = 7;
  C_LAD2 = 8; C_ROPE = 9; C_GOLD = 10; C_GOLD2 = 11; C_GOLD3 = 12; C_PLAYER = 13; C_PLAYER2 = 14; C_GUARD = 15;
  C_GUARD2 = 16; C_WHITE = 17; C_BLACK = 18; C_BAR = 19; C_BAR2 = 20; C_TEXT = 21; C_YEL = 22; C_DIM = 23;
  C_HOLE = 24; C_DEBRIS = 25; C_SKIN = 26; C_RED = 27; C_SHADOW = 28; C_BG2 = 29; C_FLASH = 30;
  SndRate = 11025;
  NLev = 20;
  LevName : Array[0..19] Of String[30] = (
    'Premiers filons',
    'La corde du puits',
    'Creuser pour descendre',
    'Les deux tours',
    'Le pont suspendu',
    'Pi'#138'ges',
    'Les galeries',
    'Escaliers',
    'Le labyrinthe',
    'La chute',
    'Ligne de cr'#136'te',
    'Le coffre',
    'Promenade sur les cordes',
    'Le grand puits',
    'Trois '#130'tages',
    'Le march'#130' couvert',
    'Les oubliettes',
    'Le moulin',
    'L''usine',
    'Le tr'#130'sor du roi');
  LevRow : Array[0..319] Of String[28] = (
    { 1 : Premiers filons }
    '                    S       ',
    '                    S       ',
    '   $                S   $   ',
    '###H#####H##########H####H##',
    '   H     H          H    H  ',
    '   H     H   $      H    H  ',
    '   H     ######H######   H  ',
    '   H           H         H  ',
    '   H     E     H     $   H  ',
    '###########H######H#########',
    '           H      H         ',
    '     $     H------H     $   ',
    '   ######H##      ##H#####  ',
    '         H     P    H       ',
    '         H          H       ',
    '############################',
    { 2 : La corde du puits }
    ' S                        S ',
    ' S    $              $    S ',
    ' S#######H      H#######  S ',
    ' S       H------H         S ',
    ' S       H      H    $    S ',
    ' S  $    H      H  #####  S ',
    '######H###      ###H########',
    '      H            H        ',
    '   E  H      $     H   E    ',
    '###H######H####H#######H####',
    '   H      H    H       H    ',
    '   H  $   H----H   $   H    ',
    '   H#######    #########H   ',
    '   H         P          H   ',
    '   H                    H   ',
    '############################',
    { 3 : Creuser pour descendre }
    '              S             ',
    '              S             ',
    '   P          S         $   ',
    '################H###########',
    '                H           ',
    '     $          H           ',
    '###########     H   E       ',
    '          #     H#######    ',
    '   $      #     H           ',
    '######### #     H     $     ',
    '          #  ####H#####     ',
    '     E    #      H          ',
    '#H######  #  $   H          ',
    ' H        #######H######    ',
    ' H   $           H     $    ',
    '############################',
    { 4 : Les deux tours }
    '             S              ',
    '             S              ',
    '      $      S       E      ',
    '###H#####    S     #####H###',
    '   H         S          H   ',
    '   H         S          H   ',
    ' $ H  E  ----S-----     H $ ',
    '###H#####    S     #####H###',
    '   H         S          H   ',
    '   H         $          H   ',
    '   H  $   ########   $  H   ',
    '###H#####          #####H###',
    '   H                    H   ',
    '   H                    H   ',
    ' $ H      P             H $ ',
    '############################',
    { 5 : Le pont suspendu }
    '                         S  ',
    '                         S  ',
    ' $                    $  S  ',
    '######H------------H######  ',
    '      H            H        ',
    '      H     $      H        ',
    '      H   #####    H        ',
    '  $   H            H   $    ',
    '@@@@@@H@@@     @@@@H@@@@@@@ ',
    '      H    E       H        ',
    '      H  #######   H        ',
    '      H            H        ',
    '   P  H   $    $   H  $     ',
    '#######H##########H#########',
    '       H          H         ',
    '############################',
    { 6 : Pieges }
    '                         S  ',
    '                         S  ',
    '                         S  ',
    '     E      $     $      S  ',
    '##H#############X####H#  S  ',
    '  H                  H   S  ',
    '  H                  H   S  ',
    '  H  $               H$  S  ',
    '##H############XX#########H#',
    '  H                       H ',
    '  H                       H ',
    '  H          $      E   $ H ',
    '##H#######XX##############H#',
    '  H                       H ',
    '  H   $      P      $     H ',
    '############################',
    { 7 : Les galeries }
    '             S              ',
    '             S              ',
    ' $           S      E     $ ',
    '####H##################H####',
    '    H                  H    ',
    '    H                  H    ',
    '    H    $        $    H    ',
    '####H#######    #######H####',
    '    H                  H    ',
    '    H------------------H    ',
    '    H E $    $         H    ',
    '####H##################H####',
    '    H                  H    ',
    '    H                  H    ',
    '  $ H        P   $     H $  ',
    '############################',
    { 8 : Escaliers }
    '                          S ',
    '                          S ',
    '                        $ S ',
    '                    ##H#####',
    '                      H     ',
    '                  $  EH     ',
    '              ##H######     ',
    '                H           ',
    '            $  EH           ',
    '        ##H######           ',
    '          H                 ',
    '  $       H                 ',
    '#########H#                 ',
    '         H                  ',
    '     $   H   P      $     $ ',
    '############################',
    { 9 : Le labyrinthe }
    'S         $                 ',
    'S#######H###########H###### ',
    'S       H      $    H       ',
    'S   $   H#########  H   $   ',
    'S#####  H        #  H#####  ',
    'S    #  H   E    #  H       ',
    'S $  #  H######  #  H  $    ',
    'S##  #           #  H####   ',
    '     ####H###H####  H       ',
    '         H   H      H       ',
    ' $  E    H   H  $   H   E   ',
    '#####H####   ###########H## ',
    '     H                  H   ',
    '  P  H    $      $      H   ',
    '############################',
    '############################',
    { 10 : La chute }
    '       S            S       ',
    '       S  $      $  S       ',
    '        H####  ####H        ',
    '        H          H        ',
    ' $      H          H      $ ',
    '###H######        ######H###',
    '   H                    H   ',
    '   H        E$ E        H   ',
    '   H    ############    H   ',
    '   H                    H   ',
    '   H $     ------     $ H   ',
    '###H#######      #######H###',
    '   H                    H   ',
    '   H                    H   ',
    ' $ H         P          H   ',
    '############################',
    { 11 : Ligne de crete }
    '               S            ',
    '  $E           S        E $ ',
    '#####H@@@@@@@@@S@@@@@@H#####',
    '     H         S      H     ',
    '     H    $    S   $  H     ',
    '     H   ######H##### H     ',
    '     H         H      H     ',
    '     H         H      H     ',
    '     H         H      H     ',
    '     H   $     H    $ H     ',
    '#####H#########H######H#####',
    '     H         H      H     ',
    '     H         H      H     ',
    '  $  H   E$ P  H      H  $  ',
    '############################',
    '############################',
    { 12 : Le coffre }
    '             S              ',
    '      $      S       $E     ',
    '###H####################H###',
    '   H                    H   ',
    '###H####@@########@@####H###',
    '   H    @          @    H   ',
    '   H    @  $    $  @    H   ',
    '   H    @##########@    H   ',
    '   H    @          @    H   ',
    '   H    @    $     @    H   ',
    '   H    @@@@@H@@@@@@    H   ',
    '   H         H          H   ',
    ' $ H  E      H          H $ ',
    '###H####################H###',
    ' $ H         P          H   ',
    '############################',
    { 13 : Promenade sur les cordes }
    '              S             ',
    '              S             ',
    '              S             ',
    ' H------------H-----------H ',
    ' H    $             $     H ',
    ' H                        H ',
    ' H           $            H ',
    '-H-----------  -----------H-',
    ' H $         H          $ H ',
    ' H           H            H ',
    ' H           H            H ',
    ' H  ---------H----------  H ',
    ' H      $    H    E$      H ',
    ' H           H            H ',
    ' H  P $   E  H        $   H ',
    '############################',
    { 14 : Le grand puits }
    ' S                        S ',
    ' S $                    $ S ',
    ' SH######################HS ',
    '  H                      H  ',
    '  H  $    #######    $   H  ',
    '  H####   #  $  #   #####H  ',
    '  H       #  E  #        H  ',
    '  H   $   ###H###    $   H  ',
    '  H#######   H   ########H  ',
    '  H          H           H  ',
    '  H   E      H      E    H  ',
    '  H#####  ###H###  ######H  ',
    '  H    $     H      $    H  ',
    '  H          P           H  ',
    '############################',
    '############################',
    { 15 : Trois etages }
    '                           S',
    '  $                     $  S',
    '###H######H######H######H##S',
    '   H      H      H      H  S',
    '   H  E   H      H   E  H  H',
    ' $ H######H##  ##H######H $H',
    '####      H      H      ####',
    '   $      H      H     $    ',
    '#######H##########H######## ',
    '       H          H         ',
    '  E    H   $   $  H     E   ',
    '###H#######  ########H##### ',
    '   H                 H      ',
    ' $ H    P            H   $  ',
    '############################',
    '############################',
    { 16 : Le marche couvert }
    '              S             ',
    ' $            S           $ ',
    '###H##########S#########H###',
    '   H@@@@@@@@@@S@@@@@@@@@H   ',
    '   H          S         H   ',
    '   H  $  E    H   E  $  H   ',
    '   H######  ##H##  #####H   ',
    '   H          H         H   ',
    '   H    $     H     $   H   ',
    ' ###H#######  H  ######H### ',
    '    H         H        H    ',
    ' $  H   $  E  H  E  $  H   $',
    '#####H####### H #####H##### ',
    '     H        P      H      ',
    '     H               H      ',
    '############################',
    { 17 : Les oubliettes }
    'S                           ',
    'S  $       $       $      $ ',
    'S########################H# ',
    'S                        H  ',
    'S  E                  E  H  ',
    'H#####XX######XX######XXH#  ',
    'H                       H   ',
    'H  $      $      $      H   ',
    'H#########@@@@@@#########   ',
    'H                           ',
    'H   $   E        E    $     ',
    'H#########H##H########      ',
    '          H  H              ',
    '    P     H  H      $       ',
    '############################',
    '############################',
    { 18 : Le moulin }
    '              S             ',
    '  $           S           $ ',
    '##H###########S##########H##',
    '  H         --S--        H  ',
    '  H  $    --  H  --   $  H  ',
    '  H###  --    H    --  ###H ',
    '  H   --   E  H  E   --   H ',
    '  H --        H        -- H ',
    '  H-    $     H     $    -H ',
    '  H###########H###########H ',
    '  H                       H ',
    '  H   $   E       E   $   H ',
    '  H#######  #####  #######H ',
    '  H       P               H ',
    '############################',
    '############################',
    { 19 : L usine }
    '                          S ',
    '     E   $        $       S ',
    '###H########H########H######',
    '   H        H        H      ',
    ' $ H        H   $  E H      ',
    '###H###H#XX#H####H###H###H##',
    '   H   H    H    H   H   H  ',
    '   H   H----$----H   H   H  ',
    '   H $ H    H    H   H$  H  ',
    '###H###H####H##X#H##H####H##',
    '   H   H    H    H  H    H  ',
    '   H   H  E H $  H  H    H  ',
    '###H########H#######H#######',
    '   H        H       H       ',
    ' $ H    P   H       H     $ ',
    '############################',
    { 20 : Le tresor du roi }
    '             S              ',
    '             S              ',
    '    E$       S        $     ',
    '##H########H#############H##',
    '  H     @@@H@@@@@@@@     H  ',
    '  H     @  H       @     H  ',
    '  H     @  H $   $ @     H  ',
    '  H     @#######H##@     H  ',
    '  H     @       H  @     H  ',
    '  H     @       H  @     H  ',
    '  H     @ $   $EH  @     H  ',
    '  H  $  @@@@@@@@@@@@  $E H  ',
    '##H######################H##',
    '  H                      H  ',
    '  H          P           H  ',
    '############################');

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Back : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  { niveau courant }
  Tile, GoldAt, HoleT, Dirty, SeenT : Array[0..NCell - 1] Of LongInt;
  LevGold, GotGold, Revealed, Level, StartX, StartY, NGd : LongInt;
  GdStartX, GdStartY : Array[0..MaxGd - 1] Of LongInt;
  { acteurs : 0 = le coureur, 1..NGd = les gardiens }
  AX, AY, ADX, ADY, AProg, ALen, AFall, AFace, APose, AAnim, ATrap, ACarry, ACarryN, AEsc, ADead, ADig : Array[0..MaxGd] Of LongInt;
  OldPX, OldPY : Array[0..MaxGd] Of LongInt;
  { partie }
  State, StT, Score, Best, Lives, Practice, Paused, Speed, GdLevel, AutoAll, SoundOn, TestMode, Seed, Tick : LongInt;
  Modal, MenuUp, MenuStale, WasActive, LastMs, AccMs, BackDirty, AllDirty, InfoDirty, NoGuards, Frm : LongInt;
  KeyT : Array[0..3] Of LongInt;
  DigReq, InDir : LongInt;
  { solveur }
  Vis : Array[0..NCell * 1024 Div 8 - 1] Of Byte;
  Par : Array[0..MaxQ] Of LongInt;
  QSt : Array[0..MaxQ] Of LongInt;
  GoldIdx : Array[0..NCell - 1] Of LongInt;
  NGoldS, SolLen, SolStates : LongInt;
  Plan : Array[0..1023] Of Byte;
  NPlan, PlanPos : LongInt;
  { textes, sons, menus }
  Msg, LastMsg, Banner, Banner2 : String;
  SndBuf : Array[0..39999] Of Byte;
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
  PadConn, PadPrev, PadPend, PadMov, PadAsk, PadAskPend, PadOff, RumbleT, RumbleBig : LongInt;
  PadDir2, PadDig, PadDigT : LongInt;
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
  grande }
Procedure PadRumble(L, R, T, Big : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Then Exit;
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
{ Palette, niveau, cases                                                }
{ ==================================================================== }

Procedure InitPal;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, BW); WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
  SetPal(C_BG, $0A0E1E); SetPal(C_BG2, $10162C);
  SetPal(C_BRICK, $B4482C); SetPal(C_BRICK2, $D8683E); SetPal(C_MORTAR, $5C2418);
  SetPal(C_SOLID, $8C8C94); SetPal(C_SOLID2, $C4C4CC); SetPal(C_SOLID3, $54545C);
  SetPal(C_LAD, $D8B470); SetPal(C_LAD2, $8C6C34); SetPal(C_ROPE, $E8DCB4);
  SetPal(C_GOLD, $F4C430); SetPal(C_GOLD2, $FFF0A0); SetPal(C_GOLD3, $A07818);
  SetPal(C_PLAYER, $F0F4FF); SetPal(C_PLAYER2, $50B4F0); SetPal(C_GUARD, $F05048); SetPal(C_GUARD2, $FFB0A0);
  SetPal(C_WHITE, $FFFFFF); SetPal(C_BLACK, $000000); SetPal(C_BAR, $1C2848); SetPal(C_BAR2, $3C5088);
  SetPal(C_TEXT, $E0E8FF); SetPal(C_YEL, $FFE060); SetPal(C_DIM, $8090C0); SetPal(C_HOLE, $04060C);
  SetPal(C_DEBRIS, $7C3020); SetPal(C_SKIN, $F0C8A0); SetPal(C_RED, $FF4040); SetPal(C_SHADOW, $000000);
  SetPal(C_FLASH, $FFFFC0);
End;

Function CellOk(X, Y : LongInt) : Boolean;
Begin
  CellOk := (X >= 0) And (X < MW) And (Y >= 0) And (Y < MH);
End;

Function TileAt(X, Y : LongInt) : LongInt;
Begin
  If (X < 0) Or (X >= MW) Or (Y >= MH) Then TileAt := T_SOLID
  Else If Y < 0 Then TileAt := T_EMPTY
  Else TileAt := Tile[Y * MW + X];
End;

{ trou ouvert (creusage fini, pas encore rebouche) }
Function HoleOpen(X, Y : LongInt) : Boolean;
Var H : LongInt;
Begin
  HoleOpen := False;
  If Not CellOk(X, Y) Then Exit;
  H := HoleT[Y * MW + X];
  HoleOpen := (H > 0) And (H <= OpenLen + FillLen);
End;

{ la case arrete le passage : brique (sauf trou ouvert), beton }
Function Blocking(X, Y : LongInt) : Boolean;
Var T : LongInt;
Begin
  T := TileAt(X, Y);
  If T = T_SOLID Then Blocking := True
  Else If T = T_BRICK Then Blocking := Not HoleOpen(X, Y)
  Else Blocking := False;
End;

Function IsLadder(X, Y : LongInt) : Boolean;
Var T : LongInt;
Begin
  T := TileAt(X, Y);
  IsLadder := (T = T_LADDER) Or ((T = T_HIDDEN) And (Revealed <> 0));
End;

Function IsRope(X, Y : LongInt) : Boolean;
Begin
  IsRope := TileAt(X, Y) = T_ROPE;
End;

{ un gardien pris dans le trou (X, Y) : sa tete porte le coureur }
Function TrappedAt(X, Y : LongInt) : Boolean;
Var K : LongInt;
Begin
  TrappedAt := False;
  For K := 1 To NGd Do
    If (ADead[K] = 0) And (ATrap[K] > 0) And (AX[K] = X) And (AY[K] = Y) And (ADY[K] = 0) Then
    Begin
      TrappedAt := True;
      Exit;
    End;
End;

{ l'acteur K se tient en (X, Y) : echelle, corde, ou appui dessous }
Function Supported(K, X, Y : LongInt) : Boolean;
Begin
  If IsLadder(X, Y) Or IsRope(X, Y) Or (Y >= MH - 1) Then
  Begin
    Supported := True;
    Exit;
  End;
  If Blocking(X, Y + 1) Or IsLadder(X, Y + 1) Then
  Begin
    Supported := True;
    Exit;
  End;
  { un gardien dans un trou ne tient pas sur la tete d'un autre gardien du meme trou }
  Supported := TrappedAt(X, Y + 1) And Not ((K > 0) And HoleOpen(X, Y));
End;

Procedure MarkDirty(X, Y : LongInt);
Begin
  If CellOk(X, Y) Then Dirty[Y * MW + X] := 1;
End;

Procedure LoadLevel(N : LongInt);
Var X, Y, C : LongInt; S : String; Ch : Char;
Begin
  Level := N;
  NGd := 0; LevGold := 0; GotGold := 0; Revealed := 0;
  StartX := 0; StartY := 0;
  For Y := 0 To MH - 1 Do
  Begin
    S := LevRow[N * MH + Y];
    For X := 0 To MW - 1 Do
    Begin
      C := Y * MW + X;
      If X < Length(S) Then Ch := S[X + 1] Else Ch := ' ';
      GoldAt[C] := 0; HoleT[C] := 0;
      Case Ch Of
        '#' : Tile[C] := T_BRICK;
        '@' : Tile[C] := T_SOLID;
        'H' : Tile[C] := T_LADDER;
        '-' : Tile[C] := T_ROPE;
        'X' : Tile[C] := T_TRAP;
        'S' : Tile[C] := T_HIDDEN;
      Else
        Tile[C] := T_EMPTY;
      End;
      If Ch = '$' Then
      Begin
        GoldAt[C] := 1; Inc(LevGold);
      End;
      If Ch = 'P' Then
      Begin
        StartX := X; StartY := Y;
      End;
      If (Ch = 'E') And (NGd < MaxGd) Then
      Begin
        GdStartX[NGd] := X; GdStartY[NGd] := Y;
        Inc(NGd);
      End;
    End;
  End;
  If NoGuards <> 0 Then NGd := 0;
End;

{ acteur K a sa place de depart }
Procedure PlaceActor(K, X, Y : LongInt);
Begin
  AX[K] := X; AY[K] := Y; ADX[K] := 0; ADY[K] := 0; AProg[K] := 0; ALen[K] := NWalk; AFall[K] := 0;
  AFace[K] := 1; APose[K] := P_STAND; AAnim[K] := 0; ATrap[K] := 0; ACarry[K] := 0; ACarryN[K] := 0;
  AEsc[K] := 0; ADead[K] := 0; ADig[K] := 0;
  OldPX[K] := X * TS; OldPY[K] := Y * TS;
End;

Function PixX(K : LongInt) : LongInt;
Begin
  PixX := AX[K] * TS + ADX[K] * AProg[K] * TS Div ALen[K];
End;

Function PixY(K : LongInt) : LongInt;
Begin
  PixY := AY[K] * TS + ADY[K] * AProg[K] * TS Div ALen[K];
End;

Procedure ResetActors;
Var K : LongInt;
Begin
  PlaceActor(0, StartX, StartY);
  For K := 1 To NGd Do PlaceActor(K, GdStartX[K - 1], GdStartY[K - 1]);
End;

{ toutes les pepites ramassees : les echelles cachees apparaissent }
Procedure CheckReveal;
Var C : LongInt;
Begin
  If (Revealed = 0) And (GotGold >= LevGold) Then
  Begin
    Revealed := 1;
    For C := 0 To NCell - 1 Do
      If Tile[C] = T_HIDDEN Then Dirty[C] := 1;
    BackDirty := 1;
  End;
End;

{ ==================================================================== }
{ Solveur : le coureur seul (sans gardiens), largeur d'abord sur        }
{ (case, pepites ramassees) ; mouvements G, D, H, B, creuser G et D     }
{ ==================================================================== }

Const
  MV_L = 0; MV_R = 1; MV_U = 2; MV_D = 3; MV_ZL = 4; MV_ZR = 5;

Var
  SFull : LongInt;

Function SolTile(X, Y, M : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := TileAt(X, Y);
  If T = T_HIDDEN Then
  Begin
    If M = SFull Then T := T_LADDER Else T := T_EMPTY;
  End;
  SolTile := T;
End;

Function SPass(T : LongInt) : Boolean;
Begin
  SPass := (T <> T_BRICK) And (T <> T_SOLID);
End;

Function SSup(X, Y, M, HX, HY : LongInt) : Boolean;
Var T : LongInt;
Begin
  T := SolTile(X, Y, M);
  If (T = T_LADDER) Or (T = T_ROPE) Or (Y >= MH - 1) Then
  Begin
    SSup := True;
    Exit;
  End;
  If (X = HX) And (Y + 1 = HY) Then
  Begin
    SSup := False;
    Exit;
  End;
  T := SolTile(X, Y + 1, M);
  SSup := (T = T_BRICK) Or (T = T_SOLID) Or (T = T_LADDER);
End;

Procedure SFall(X : LongInt; Var Y, M : LongInt; HX, HY : LongInt);
Begin
  While True Do
  Begin
    If GoldIdx[Y * MW + X] >= 0 Then M := M Or (1 Shl GoldIdx[Y * MW + X]);
    If SSup(X, Y, M, HX, HY) Then Exit;
    Inc(Y);
  End;
End;

{ applique le mouvement Mv a l'etat (X, Y, M) ; faux s'il est impossible }
Function SMove(Mv : LongInt; Var X, Y, M : LongInt) : Boolean;
Var D, T : LongInt;
Begin
  SMove := False;
  Case Mv Of
    MV_L, MV_R :
      Begin
        If Mv = MV_L Then D := -1 Else D := 1;
        If (X + D < 0) Or (X + D >= MW) Then Exit;
        If Not SPass(SolTile(X + D, Y, M)) Then Exit;
        X := X + D;
        SFall(X, Y, M, -1, -1);
      End;
    MV_U :
      Begin
        If (Y <= 0) Or (SolTile(X, Y, M) <> T_LADDER) Or Not SPass(SolTile(X, Y - 1, M)) Then Exit;
        Dec(Y);
        SFall(X, Y, M, -1, -1);
      End;
    MV_D :
      Begin
        If Y + 1 >= MH Then Exit;
        T := SolTile(X, Y + 1, M);
        If Not SPass(T) Then Exit;
        If (SolTile(X, Y, M) <> T_LADDER) And (SolTile(X, Y, M) <> T_ROPE) And (T <> T_LADDER) Then Exit;
        Inc(Y);
        SFall(X, Y, M, -1, -1);
      End;
    MV_ZL, MV_ZR :
      Begin
        If Mv = MV_ZL Then D := -1 Else D := 1;
        If SolTile(X, Y, M) = T_ROPE Then Exit;
        If (X + D < 0) Or (X + D >= MW) Or (Y + 1 >= MH) Then Exit;
        If (SolTile(X + D, Y, M) <> T_EMPTY) Or (GoldIdx[Y * MW + X + D] >= 0) Then Exit;
        If SolTile(X + D, Y + 1, M) <> T_BRICK Then Exit;
        X := X + D;
        Inc(Y);
        SFall(X, Y, M, X, Y);
      End;
  End;
  SMove := True;
End;

{ resout le niveau charge (Tile, GoldAt, StartX/Y) depuis (X0, Y0) avec les pepites M0 ;
  la solution est dans Plan[0..NPlan-1] }
Function Solve(X0, Y0, M0 : LongInt) : Boolean;
Var C, X, Y, M, Head, Tail, S, Mv, Idx, K : LongInt;
Begin
  Solve := False;
  NGoldS := 0;
  For C := 0 To NCell - 1 Do
    If GoldAt[C] <> 0 Then
    Begin
      GoldIdx[C] := NGoldS; Inc(NGoldS);
    End
    Else GoldIdx[C] := -1;
  If NGoldS > 10 Then Exit;
  SFull := (1 Shl NGoldS) - 1;
  FillChar(Vis, SizeOf(Vis), 0);
  X := X0; Y := Y0; M := M0 And SFull;
  SFall(X, Y, M, -1, -1);
  Idx := (Y * MW + X) * 1024 + M;
  Vis[Idx Shr 3] := Vis[Idx Shr 3] Or (1 Shl (Idx And 7));
  QSt[0] := Idx; Par[0] := -1;
  Head := 0; Tail := 1;
  NPlan := 0; SolStates := 0;
  While Head < Tail Do
  Begin
    S := QSt[Head];
    M := S And 1023; C := S Shr 10; X := C Mod MW; Y := C Div MW;
    If (M = SFull) And (Y = 0) Then
    Begin
      { chemin : de la fin vers le debut }
      K := Head;
      While Par[K] >= 0 Do
      Begin
        If NPlan < 1024 Then
        Begin
          Plan[NPlan] := Par[K] And 7;
          Inc(NPlan);
        End;
        K := Par[K] Shr 3;
      End;
      For K := 0 To NPlan Div 2 - 1 Do
      Begin
        C := Plan[K]; Plan[K] := Plan[NPlan - 1 - K]; Plan[NPlan - 1 - K] := C;
      End;
      SolStates := Tail; SolLen := NPlan;
      Solve := NPlan < 1024;
      Exit;
    End;
    For Mv := 0 To 5 Do
    Begin
      X := C Mod MW; Y := C Div MW; M := S And 1023;
      If SMove(Mv, X, Y, M) Then
      Begin
        Idx := (Y * MW + X) * 1024 + M;
        If (Vis[Idx Shr 3] And (1 Shl (Idx And 7))) = 0 Then
        Begin
          Vis[Idx Shr 3] := Vis[Idx Shr 3] Or (1 Shl (Idx And 7));
          If Tail > MaxQ Then
          Begin
            SolStates := Tail;
            Exit;
          End;
          QSt[Tail] := Idx; Par[Tail] := Head * 8 + Mv;
          Inc(Tail);
        End;
      End;
    End;
    Inc(Head);
  End;
  SolStates := Tail;
End;

{ ==================================================================== }
{ Bruitages                                                             }
{ ==================================================================== }

Const
  SN_DIG = 0; SN_GOLD = 1; SN_TRAP = 2; SN_DIE = 3; SN_WIN = 4; SN_REVEAL = 5; SN_CRUSH = 6; SN_STEP = 7;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 1; MakeNoise(SN_DIG, 220, 70, 2);           { le coureur creuse }
  SndPrio := 2; MakeTone(SN_GOLD, 900, 1800, 160, 40);   { pepite }
  SndPrio := 2; MakeTone(SN_TRAP, 500, 250, 220, 40);    { gardien pris }
  SndPrio := 4; MakeTone(SN_DIE, 800, 90, 900, 50);      { coureur perdu }
  SndPrio := 4; MakeTone(SN_WIN, 400, 1600, 900, 45);    { niveau reussi }
  SndPrio := 3; MakeTone(SN_REVEAL, 1200, 2400, 500, 35);{ echelles de sortie }
  SndPrio := 2; MakeNoise(SN_CRUSH, 300, 90, 5);         { gardien enseveli }
  SndPrio := 0; MakeNoise(SN_STEP, 15, 25, 1);
  SndPrio := 0;
End;

{ ==================================================================== }
{ Deplacements                                                          }
{ ==================================================================== }

Const
  TrapLen = 90;          { un gardien reste pris dans un trou }

Procedure SetBanner(A, B : String);
Begin
  Banner := A; Banner2 := B;
  AllDirty := 1;
End;

Procedure StartMove(K, Dx, Dy, Len : LongInt);
Begin
  ADX[K] := Dx; ADY[K] := Dy; AProg[K] := 0; ALen[K] := Len;
  If Dx <> 0 Then AFace[K] := Dx;
End;

{ une case est occupee par un gardien (ou sa destination) }
Function GuardAt(X, Y, Except : LongInt) : Boolean;
Var K : LongInt;
Begin
  GuardAt := False;
  For K := 1 To NGd Do
    If (K <> Except) And (ADead[K] = 0) Then
      If ((AX[K] = X) And (AY[K] = Y)) Or ((AX[K] + ADX[K] = X) And (AY[K] + ADY[K] = Y)) Then
      Begin
        GuardAt := True;
        Exit;
      End;
End;

Procedure KillPlayer;
Begin
  If (State <> S_PLAY) Or (ADead[0] <> 0) Then Exit;
  ADead[0] := 1;
  State := S_DEAD; StT := 0;
  PlaySnd(SN_DIE);
  PadRumble(230, 170, 15, 1);
  SetBanner('COUREUR PERDU', '');
End;

Procedure LevelWon;
Begin
  If State <> S_PLAY Then Exit;
  State := S_WON; StT := 0;
  If Practice = 0 Then
  Begin
    Score := Score + 1500;
    If Lives < 99 Then Inc(Lives);
  End;
  If Score > Best Then Best := Score;
  PlaySnd(SN_WIN);
  PadRumble(90, 140, 9, 1);
  SetBanner('NIVEAU R' + Chr(144) + 'USSI', '+1 500 points, un coureur de plus');
  InfoDirty := 1;
End;

Procedure AddScore(N : LongInt);
Begin
  If Practice <> 0 Then Exit;
  Score := Score + N;
  If Score > Best Then Best := Score;
  InfoDirty := 1;
End;

{ arrivee de l'acteur K sur une case }
Procedure OnCell(K : LongInt);
Var C : LongInt;
Begin
  C := AY[K] * MW + AX[K];
  If K = 0 Then
  Begin
    If GoldAt[C] <> 0 Then
    Begin
      GoldAt[C] := 0; Inc(GotGold);
      MarkDirty(AX[K], AY[K]);
      AddScore(250);
      PlaySnd(SN_GOLD);
      PadRumble(0, 70, 2, 0);
      InfoDirty := 1;
      CheckReveal;
      If Revealed <> 0 Then
        If GotGold = LevGold Then
        Begin
          PlaySnd(SN_REVEAL);
          Msg := 'Toutes les p' + Chr(130) + 'pites ! Grimpez tout en haut par les ' + Chr(130) + 'chelles de sortie.';
        End;
    End;
    If (Revealed <> 0) And (AY[K] = 0) And (GotGold >= LevGold) Then LevelWon;
    Exit;
  End;
  { gardien : pris dans un trou ouvert }
  If HoleOpen(AX[K], AY[K]) And (ATrap[K] = 0) Then
  Begin
    ATrap[K] := TrapLen; AFall[K] := 0;
    AddScore(75);
    PlaySnd(SN_TRAP);
    PadRumble(0, 120, 3, 0);
    If (ACarry[K] <> 0) And CellOk(AX[K], AY[K] - 1) Then
      If (GoldAt[C - MW] = 0) And Not Blocking(AX[K], AY[K] - 1) And (TileAt(AX[K], AY[K] - 1) = T_EMPTY) Then
      Begin
        GoldAt[C - MW] := 1; ACarry[K] := 0;
        MarkDirty(AX[K], AY[K] - 1);
      End;
    Exit;
  End;
  { ramasse ou pose une pepite }
  If (ACarry[K] = 0) And (GoldAt[C] <> 0) And (AutoAll = 0) Then
  Begin
    If Rnd(3) > 0 Then
    Begin
      GoldAt[C] := 0; ACarry[K] := 1; ACarryN[K] := 4 + Rnd(16);
      MarkDirty(AX[K], AY[K]);
    End;
  End
  Else If ACarry[K] <> 0 Then
  Begin
    Dec(ACarryN[K]);
    If (ACarryN[K] <= 0) And (GoldAt[C] = 0) And (TileAt(AX[K], AY[K]) = T_EMPTY) And Supported(K, AX[K], AY[K]) And
       Not HoleOpen(AX[K], AY[K] + 1) Then
    Begin
      GoldAt[C] := 1; ACarry[K] := 0;
      MarkDirty(AX[K], AY[K]);
    End;
  End;
End;

Procedure Arrive(K : LongInt);
Begin
  AX[K] := AX[K] + ADX[K]; AY[K] := AY[K] + ADY[K];
  ADX[K] := 0; ADY[K] := 0; AProg[K] := 0;
  OnCell(K);
End;

{ le coureur peut creuser du cote D }
Function CanDig(D : LongInt) : Boolean;
Var X, Y, T : LongInt;
Begin
  CanDig := False;
  X := AX[0] + D; Y := AY[0];
  If (X < 0) Or (X >= MW) Or (Y + 1 >= MH) Then Exit;
  If IsRope(AX[0], Y) Or Not Supported(0, AX[0], Y) Then Exit;
  T := TileAt(X, Y);
  If Not ((T = T_EMPTY) Or ((T = T_HIDDEN) And (Revealed = 0))) Then Exit;
  If (GoldAt[Y * MW + X] <> 0) Or GuardAt(X, Y, -1) Then Exit;
  If (TileAt(X, Y + 1) <> T_BRICK) Or (HoleT[(Y + 1) * MW + X] <> 0) Then Exit;
  CanDig := True;
End;

{ deplacement voulu (1 gauche, 2 droite, 3 haut, 4 bas) : demarre si possible }
Function TryMove(K, Dir : LongInt) : Boolean;
Var X, Y : LongInt;
Begin
  TryMove := False;
  X := AX[K]; Y := AY[K];
  Case Dir Of
    1, 2 :
      Begin
        If Dir = 1 Then X := X - 1 Else X := X + 1;
        If (X < 0) Or (X >= MW) Or Blocking(X, Y) Then Exit;
        If (K > 0) And GuardAt(X, Y, K) Then Exit;
        StartMove(K, X - AX[K], 0, NWalk);
      End;
    3 :
      Begin
        If (Y <= 0) Or Not IsLadder(X, Y) Or Blocking(X, Y - 1) Then Exit;
        If (K > 0) And GuardAt(X, Y - 1, K) Then Exit;
        StartMove(K, 0, -1, NWalk);
      End;
    4 :
      Begin
        If (Y + 1 >= MH) Or Blocking(X, Y + 1) Then Exit;
        If Not (IsLadder(X, Y) Or IsRope(X, Y) Or IsLadder(X, Y + 1)) Then Exit;
        If (K > 0) And GuardAt(X, Y + 1, K) Then Exit;
        If IsLadder(X, Y) Or IsLadder(X, Y + 1) Then StartMove(K, 0, 1, NWalk)
        Else
        Begin
          StartMove(K, 0, 1, NFall); AFall[K] := 1;
        End;
      End;
  Else
    Exit;
  End;
  TryMove := True;
End;

{ ==================================================================== }
{ Gardiens : plus court chemin vers le coureur                          }
{ ==================================================================== }

Var
  GPrev, GFirst, GQ : Array[0..NCell - 1] Of LongInt;

{ case d'arrivee d'un pas (avec la chute) ou -1 }
Function GStep(C, Dir : LongInt) : LongInt;
Var X, Y : LongInt;
Begin
  GStep := -1;
  X := C Mod MW; Y := C Div MW;
  Case Dir Of
    1 : If (X > 0) And Not Blocking(X - 1, Y) Then X := X - 1 Else Exit;
    2 : If (X < MW - 1) And Not Blocking(X + 1, Y) Then X := X + 1 Else Exit;
    3 : If (Y > 0) And IsLadder(X, Y) And Not Blocking(X, Y - 1) Then Y := Y - 1 Else Exit;
    4 : If (Y < MH - 1) And Not Blocking(X, Y + 1) And (IsLadder(X, Y) Or IsRope(X, Y) Or IsLadder(X, Y + 1)) Then
          Y := Y + 1
        Else Exit;
  End;
  While (Y < MH - 1) And Not (IsLadder(X, Y) Or IsRope(X, Y) Or Blocking(X, Y + 1) Or IsLadder(X, Y + 1)) Do Inc(Y);
  GStep := Y * MW + X;
End;

Function PlayerCell : LongInt;
Var X, Y : LongInt;
Begin
  X := (PixX(0) + TS Div 2) Div TS; Y := (PixY(0) + TS Div 2) Div TS;
  PlayerCell := Y * MW + X;
End;

Function GuardDir(K : LongInt) : LongInt;
Var Src, Dst, Head, Tail, C, N, D, Best, BestD, Dd, R : LongInt;
Begin
  GuardDir := 0;
  { un peu de hasard : les gardiens ne sont pas parfaits }
  Case GdLevel Of
    0 : R := 22;
    1 : R := 10;
  Else
    R := 4;
  End;
  If Rnd(100) < R Then
  Begin
    D := 1 + Rnd(4);
    If GStep(AY[K] * MW + AX[K], D) >= 0 Then
    Begin
      GuardDir := D;
      Exit;
    End;
  End;
  Src := AY[K] * MW + AX[K]; Dst := PlayerCell;
  For C := 0 To NCell - 1 Do GPrev[C] := -2;
  GPrev[Src] := -1; GFirst[Src] := 0;
  GQ[0] := Src; Head := 0; Tail := 1;
  Best := Src; BestD := 999999;
  While Head < Tail Do
  Begin
    C := GQ[Head]; Inc(Head);
    { plus proche du coureur si on ne l'atteint pas : meme rangee d'abord }
    Dd := Abs(C Div MW - Dst Div MW) * 40 + Abs(C Mod MW - Dst Mod MW);
    If Dd < BestD Then
    Begin
      BestD := Dd; Best := C;
    End;
    If C = Dst Then Break;
    For D := 1 To 4 Do
    Begin
      N := GStep(C, D);
      If (N >= 0) And (GPrev[N] = -2) Then
      Begin
        GPrev[N] := C;
        If C = Src Then GFirst[N] := D Else GFirst[N] := GFirst[C];
        GQ[Tail] := N; Inc(Tail);
      End;
    End;
  End;
  If Best <> Src Then GuardDir := GFirst[Best]
  Else If (Dst Div MW = Src Div MW) Then
  Begin
    If Dst Mod MW < Src Mod MW Then GuardDir := 1 Else If Dst Mod MW > Src Mod MW Then GuardDir := 2;
  End;
End;

{ ==================================================================== }
{ Un pas de jeu (40 ms)                                                 }
{ ==================================================================== }

Procedure RespawnGuard(K : LongInt);
Var X, T, Tries : LongInt;
Begin
  For Tries := 0 To 60 Do
  Begin
    X := Rnd(MW);
    T := TileAt(X, 0);
    If ((T = T_EMPTY) Or (T = T_HIDDEN)) And Not GuardAt(X, 0, K) Then
    Begin
      PlaceActor(K, X, 0);
      Exit;
    End;
  End;
  PlaceActor(K, GdStartX[K - 1], GdStartY[K - 1]);
End;

Procedure StepHoles;
Var C, X, Y, K, H : LongInt;
Begin
  For C := 0 To NCell - 1 Do
  Begin
    H := HoleT[C];
    If H <= 0 Then Continue;
    Dec(H);
    HoleT[C] := H;
    X := C Mod MW; Y := C Div MW;
    If (H > OpenLen + FillLen) Or (H <= FillLen) Then MarkDirty(X, Y);
    If H = OpenLen + FillLen Then MarkDirty(X, Y);
    If H = 0 Then
    Begin
      MarkDirty(X, Y);
      { le trou se referme : ce qui est dedans meurt }
      If (ADead[0] = 0) And ((PixX(0) + TS Div 2) Div TS = X) And ((PixY(0) + TS Div 2) Div TS = Y) Then KillPlayer;
      For K := 1 To NGd Do
        If (ADead[K] = 0) And ((PixX(K) + TS Div 2) Div TS = X) And ((PixY(K) + TS Div 2) Div TS = Y) Then
        Begin
          ADead[K] := 30; ATrap[K] := 0;
          If ACarry[K] <> 0 Then
          Begin
            ACarry[K] := 0;
            Dec(LevGold);           { la pepite est ensevelie avec lui }
            CheckReveal;
          End;
          AddScore(75);
          PlaySnd(SN_CRUSH);
          PadRumble(140, 90, 6, 0);
        End;
    End;
  End;
End;

Function GuardTurn(K : LongInt) : Boolean;
Begin
  { demonstration : gardiens lents, pour que la solution ait le temps de se derouler }
  If AutoAll <> 0 Then
  Begin
    GuardTurn := (Frm + K) Mod 2 = 0;
    Exit;
  End;
  Case GdLevel Of
    0 : GuardTurn := (Frm + K) Mod 2 = 0;
    1 : GuardTurn := (Frm + K) Mod 4 <> 0;
  Else
    GuardTurn := (Frm + K) Mod 8 <> 0;
  End;
End;

Procedure StepGuard(K : LongInt);
Var D : LongInt;
Begin
  If ADead[K] > 0 Then
  Begin
    Dec(ADead[K]);
    If ADead[K] = 0 Then RespawnGuard(K) Else ADead[K] := MaxI(ADead[K], 1);
    Exit;
  End;
  If ATrap[K] > 0 Then
  Begin
    Dec(ATrap[K]);
    Inc(AAnim[K]);
    If ATrap[K] = 0 Then
    Begin
      { remonte au-dessus du trou }
      If Not Blocking(AX[K], AY[K] - 1) And Not GuardAt(AX[K], AY[K] - 1, K) Then
      Begin
        StartMove(K, 0, -1, NWalk * 2); AEsc[K] := 1;
      End
      Else ATrap[K] := 10;
    End;
    Exit;
  End;
  If Not GuardTurn(K) Then Exit;
  If (ADX[K] <> 0) Or (ADY[K] <> 0) Then
  Begin
    Inc(AProg[K]); Inc(AAnim[K]);
    If AProg[K] < ALen[K] Then Exit;
    Arrive(K);
    If ATrap[K] > 0 Then Exit;
  End;
  { a l'arret sur une case : tomber, sortir d'un trou, ou suivre le coureur }
  If AEsc[K] <> 0 Then
  Begin
    If PixX(0) < AX[K] * TS Then D := 1 Else D := 2;
    If Not TryMove(K, D) Then
      If Not TryMove(K, 3 - D) Then Exit;
    AEsc[K] := 0;
    Exit;
  End;
  If Not Supported(K, AX[K], AY[K]) Then
  Begin
    StartMove(K, 0, 1, NFall); AFall[K] := 1;
    Exit;
  End;
  AFall[K] := 0;
  D := GuardDir(K);
  If D <> 0 Then Dummy := Ord(TryMove(K, D));
End;

{ direction voulue par le joueur ou par le pilote automatique }
Procedure PlayerInput(Var Dir, Dig : LongInt);
Begin
  Dir := 0; Dig := 0;
  If KeyT[0] > 0 Then Dir := 1
  Else If KeyT[1] > 0 Then Dir := 2
  Else If KeyT[2] > 0 Then Dir := 3
  Else If KeyT[3] > 0 Then Dir := 4;
  Dig := DigReq; DigReq := 0;
End;

Var
  PlanSub : LongInt;    { pilote : 0 a faire, 1 creusage demande }

{ pilote automatique : suit Plan[] (solution du solveur) }
Procedure AutoInput(Var Dir, Dig : LongInt);
Var Mv : LongInt;
Begin
  Dir := 0; Dig := 0;
  If PlanPos >= NPlan Then Exit;
  Mv := Plan[PlanPos];
  { le solveur ne connait pas les trous : attendre qu'un ancien trou se referme avant d'y passer dessus }
  If (Mv = MV_L) Or (Mv = MV_R) Then
    If CellOk(AX[0] + 2 * Mv - 1, AY[0] + 1) Then
      If HoleT[(AY[0] + 1) * MW + AX[0] + 2 * Mv - 1] > 0 Then Exit;
  Case Mv Of
    MV_L : Dir := 1;
    MV_R : Dir := 2;
    MV_U : Dir := 3;
    MV_D : Dir := 4;
    MV_ZL, MV_ZR :
      If PlanSub = 0 Then
      Begin
        If Mv = MV_ZL Then Dig := -1 Else Dig := 1;
      End
      Else If HoleOpen(AX[0] + 2 * Mv - 9, AY[0] + 1) Then
      Begin
        If Mv = MV_ZL Then Dir := 1 Else Dir := 2;
      End;
  End;
End;

Procedure StepPlayer;
Var Dir, Dig, Started : LongInt;
Begin
  If ADead[0] <> 0 Then Exit;
  If ADig[0] > 0 Then
  Begin
    Dec(ADig[0]);
    Exit;
  End;
  If AutoAll <> 0 Then AutoInput(Dir, Dig) Else PlayerInput(Dir, Dig);
  If (ADX[0] <> 0) Or (ADY[0] <> 0) Then
  Begin
    { demi-tour en cours de pas (course et corde) }
    If (AutoAll = 0) And (ADY[0] = 0) And (((Dir = 1) And (ADX[0] > 0)) Or ((Dir = 2) And (ADX[0] < 0))) Then
    Begin
      AX[0] := AX[0] + ADX[0]; ADX[0] := -ADX[0]; AProg[0] := ALen[0] - AProg[0]; AFace[0] := ADX[0];
    End;
    Inc(AProg[0]); Inc(AAnim[0]);
    If AProg[0] < ALen[0] Then Exit;
    Arrive(0);
    { enchaine sans arret : chute ou pas suivant dans le meme pas de jeu }
    If (ADead[0] <> 0) Or (State <> S_PLAY) Then Exit;
    If AutoAll <> 0 Then AutoInput(Dir, Dig);
  End;
  If State <> S_PLAY Then Exit;
  If Not Supported(0, AX[0], AY[0]) Then
  Begin
    StartMove(0, 0, 1, NFall); AFall[0] := 1;
    Exit;
  End;
  AFall[0] := 0;
  If Dig <> 0 Then
  Begin
    AFace[0] := Dig;
    If CanDig(Dig) Then
    Begin
      HoleT[(AY[0] + 1) * MW + AX[0] + Dig] := HoleLen;
      ADig[0] := DigLen;
      MarkDirty(AX[0] + Dig, AY[0] + 1);
      PlaySnd(SN_DIG);
      If AutoAll <> 0 Then PlanSub := 1;
    End
    Else If AutoAll <> 0 Then Inc(PlanPos);
    Exit;
  End;
  If Dir <> 0 Then
  Begin
    Started := Ord(TryMove(0, Dir));
    { manette en diagonale : l'autre direction si la premiere est impossible }
    If (Started = 0) And (AutoAll = 0) And (PadDir2 <> 0) Then Started := Ord(TryMove(0, PadDir2));
    If (AutoAll <> 0) And (Started <> 0) Then
    Begin
      Inc(PlanPos); PlanSub := 0;
    End;
  End;
End;

Procedure CheckCatch;
Var K : LongInt;
Begin
  If (ADead[0] <> 0) Or (State <> S_PLAY) Then Exit;
  { demonstration : la solution du solveur ignore les gardiens, ils ne l'arretent pas }
  If AutoAll <> 0 Then Exit;
  For K := 1 To NGd Do
    If (ADead[K] = 0) And (Abs(PixX(K) - PixX(0)) < 14) And (Abs(PixY(K) - PixY(0)) < 14) Then
    Begin
      KillPlayer;
      Exit;
    End;
End;

Procedure StartLevel;
Var C, KK : LongInt;
Begin
  LoadLevel(Level);
  ResetActors;
  State := S_READY; StT := 0;
  For KK := 0 To 3 Do KeyT[KK] := 0;
  DigReq := 0; PlanPos := 0; PlanSub := 0;
  If AutoAll <> 0 Then
    If Not Solve(StartX, StartY, 0) Then NPlan := 0;
  BackDirty := 1; AllDirty := 1; InfoDirty := 1;
  For C := 0 To NCell - 1 Do Dirty[C] := 1;
  SetBanner('NIVEAU ' + IStr(Level + 1), LevName[Level]);
  If PadReady Then Msg := 'Niveau ' + IStr(Level + 1) + ' : ' + LevName[Level] + '. Fl' + Chr(138) + 'che ou stick pour commencer.'
  Else Msg := 'Niveau ' + IStr(Level + 1) + ' : ' + LevName[Level] + '. Une fl' + Chr(138) + 'che pour commencer.';
End;

Procedure NewGame(N : LongInt);
Begin
  Score := 0; Lives := 5; Practice := 0; Paused := 0;
  Level := N;
  StartLevel;
End;

Procedure GameStep;
Var K : LongInt;
Begin
  Inc(Frm); Inc(StT);
  For K := 0 To 3 Do
    If KeyT[K] > 0 Then Dec(KeyT[K]);
  Case State Of
    S_READY :
      Begin
        If (AutoAll <> 0) And (StT > 40) Then K := 1 Else K := 0;
        If (KeyT[0] > 0) Or (KeyT[1] > 0) Or (KeyT[2] > 0) Or (KeyT[3] > 0) Or (DigReq <> 0) Or (K <> 0) Then
        Begin
          State := S_PLAY; StT := 0;
          SetBanner('', '');
          Msg := 'Niveau ' + IStr(Level + 1) + ' : ' + LevName[Level] + '.';
        End;
      End;
    S_PLAY :
      Begin
        StepHoles;
        StepPlayer;
        For K := 1 To NGd Do StepGuard(K);
        CheckCatch;
      End;
    S_DEAD :
      Begin
        StepHoles;
        For K := 1 To NGd Do StepGuard(K);
        If StT >= 50 Then
        Begin
          If Practice = 0 Then Dec(Lives);
          InfoDirty := 1;
          If Lives <= 0 Then
          Begin
            State := S_OVER; StT := 0;
            SetBanner('FIN DE LA PARTIE', 'Score : ' + IStr(Score));
            If PadReady Then Msg := 'Partie termin' + Chr(130) + 'e. F2 ou A : nouvelle partie.'
            Else Msg := 'Partie termin' + Chr(130) + 'e. F2 : nouvelle partie.';
          End
          Else StartLevel;
        End;
      End;
    S_WON :
      If StT >= 60 Then
      Begin
        If Level + 1 >= NLev Then
        Begin
          State := S_END; StT := 0;
          SetBanner('BRAVO !', 'Les ' + IStr(NLev) + ' niveaux sont r' + Chr(130) + 'ussis');
          If PadReady Then Msg := 'Tous les niveaux sont r' + Chr(130) + 'ussis ! F2 ou A : nouvelle partie.'
          Else Msg := 'Tous les niveaux sont r' + Chr(130) + 'ussis ! F2 : nouvelle partie.';
        End
        Else
        Begin
          Inc(Level);
          StartLevel;
        End;
      End;
    S_OVER, S_END :
      If (AutoAll <> 0) And (StT > 100) Then NewGame(0);
  End;
End;

{ ==================================================================== }
{ Dessin : cases (fond fixe dans Back), or, trous, personnages          }
{ ==================================================================== }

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

Procedure DrawBrick(X0, Y0 : LongInt; Into : LongInt);
Var Y, X, Off : LongInt;
Begin
  For Y := 0 To TS - 1 Do
  Begin
    If (Y Mod 5) = 4 Then
    Begin
      For X := 0 To TS - 1 Do BPix(X0 + X, Y0 + Y, C_MORTAR);
      Continue;
    End;
    If ((Y Div 5) Mod 2) = 0 Then Off := 0 Else Off := 5;
    For X := 0 To TS - 1 Do
      If ((X + Off) Mod 10) = 9 Then BPix(X0 + X, Y0 + Y, C_MORTAR)
      Else If (Y Mod 5) = 0 Then BPix(X0 + X, Y0 + Y, C_BRICK2)
      Else BPix(X0 + X, Y0 + Y, C_BRICK);
  End;
End;

Procedure DrawSolid(X0, Y0 : LongInt);
Begin
  BRect(X0, Y0, X0 + TS - 1, Y0 + TS - 1, C_SOLID);
  BRect(X0, Y0, X0 + TS - 1, Y0 + 1, C_SOLID2); BRect(X0, Y0, X0 + 1, Y0 + TS - 1, C_SOLID2);
  BRect(X0, Y0 + TS - 2, X0 + TS - 1, Y0 + TS - 1, C_SOLID3); BRect(X0 + TS - 2, Y0, X0 + TS - 1, Y0 + TS - 1, C_SOLID3);
  BPix(X0 + 6, Y0 + 7, C_SOLID3); BPix(X0 + 13, Y0 + 12, C_SOLID3); BPix(X0 + 9, Y0 + 15, C_SOLID2);
End;

Procedure DrawLadder(X0, Y0 : LongInt);
Var Y : LongInt;
Begin
  BRect(X0 + 3, Y0, X0 + 4, Y0 + TS - 1, C_LAD); BRect(X0 + 15, Y0, X0 + 16, Y0 + TS - 1, C_LAD);
  BRect(X0 + 5, Y0, X0 + 5, Y0 + TS - 1, C_LAD2); BRect(X0 + 17, Y0, X0 + 17, Y0 + TS - 1, C_LAD2);
  Y := 2;
  While Y < TS Do
  Begin
    BRect(X0 + 5, Y0 + Y, X0 + 14, Y0 + Y, C_LAD);
    BRect(X0 + 5, Y0 + Y + 1, X0 + 14, Y0 + Y + 1, C_LAD2);
    Y := Y + 5;
  End;
End;

Procedure DrawRope(X0, Y0 : LongInt);
Var X : LongInt;
Begin
  BRect(X0, Y0 + 2, X0 + TS - 1, Y0 + 2, C_ROPE);
  For X := 0 To TS - 1 Do
    If X Mod 4 = 1 Then BPix(X0 + X, Y0 + 3, C_LAD2) Else BPix(X0 + X, Y0 + 3, C_ROPE);
End;

{ case C dans le fond fixe }
Procedure DrawCellBack(C : LongInt);
Var X0, Y0, T : LongInt;
Begin
  X0 := (C Mod MW) * TS; Y0 := (C Div MW) * TS;
  BRect(X0, Y0, X0 + TS - 1, Y0 + TS - 1, C_BG);
  T := Tile[C];
  Case T Of
    T_BRICK, T_TRAP : DrawBrick(X0, Y0, 0);
    T_SOLID : DrawSolid(X0, Y0);
    T_LADDER : DrawLadder(X0, Y0);
    T_ROPE : DrawRope(X0, Y0);
    T_HIDDEN : If Revealed <> 0 Then DrawLadder(X0, Y0);
  End;
End;

Procedure BuildBack;
Var C : LongInt;
Begin
  For C := 0 To NCell - 1 Do DrawCellBack(C);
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

{ trait epais (2 points) }
Procedure Line2(X1, Y1, X2, Y2, C : LongInt);
Var N, K, X, Y, D : LongInt;
Begin
  D := MaxI(Abs(X2 - X1), Abs(Y2 - Y1));
  If D = 0 Then D := 1;
  For K := 0 To D Do
  Begin
    X := X1 + (X2 - X1) * K Div D; Y := Y1 + (Y2 - Y1) * K Div D;
    FPx(X, Y, C); FPx(X + 1, Y, C);
  End;
  N := 0;
End;

Procedure DrawGold(X0, Y0, C : LongInt);
Begin
  { trois lingots en pyramide }
  Box(X0 + 3, Y0 + 15, X0 + 9, Y0 + 18, C_GOLD); Box(X0 + 10, Y0 + 15, X0 + 16, Y0 + 18, C_GOLD);
  Box(X0 + 6, Y0 + 11, X0 + 13, Y0 + 14, C_GOLD);
  Box(X0 + 3, Y0 + 15, X0 + 9, Y0 + 15, C_GOLD2); Box(X0 + 10, Y0 + 15, X0 + 16, Y0 + 15, C_GOLD2);
  Box(X0 + 6, Y0 + 11, X0 + 13, Y0 + 11, C_GOLD2);
  Box(X0 + 3, Y0 + 19, X0 + 16, Y0 + 19, C_GOLD3);
  If ((Frm Div 3 + C * 7) Mod 40) < 2 Then
  Begin
    FPx(X0 + 8, Y0 + 9, C_WHITE); FPx(X0 + 7, Y0 + 10, C_WHITE); FPx(X0 + 9, Y0 + 10, C_WHITE);
    FPx(X0 + 8, Y0 + 11, C_WHITE);
  End;
End;

{ case C de l'image : fond, trou, or }
Procedure DrawCell(C : LongInt);
Var X0, Y0, R, H, Y, P : LongInt;
Begin
  X0 := (C Mod MW) * TS; Y0 := (C Div MW) * TS;
  For Y := 0 To TS - 1 Do
  Begin
    P := (BH - 1 - (Y0 + Y)) * BW + X0;
    Move(Back[P], Fb[P], TS);
  End;
  H := HoleT[C];
  If H > 0 Then
  Begin
    If H > OpenLen + FillLen Then
    Begin
      { creusage : la brique disparait du haut vers le bas }
      R := (HoleLen - H + 1) * TS Div DigLen;
      Box(X0, Y0, X0 + TS - 1, Y0 + MinI(TS - 1, R), C_HOLE);
      FPx(X0 + 3 + (H * 5) Mod 14, Y0 - 2, C_DEBRIS); FPx(X0 + 6 + (H * 3) Mod 10, Y0 - 4, C_DEBRIS);
    End
    Else If H > FillLen Then Box(X0, Y0, X0 + TS - 1, Y0 + TS - 1, C_HOLE)
    Else
    Begin
      { la brique revient du bas vers le haut }
      R := (FillLen - H) * TS Div FillLen;
      Box(X0, Y0, X0 + TS - 1, Y0 + TS - 1 - R, C_HOLE);
    End;
  End;
  If GoldAt[C] <> 0 Then DrawGold(X0, Y0, C);
End;

{ personnage : traits relies (tete, cou, bassin, coudes, mains, genoux, pieds) en 20 x 20 }
Const
  PoseData : Array[0..12 * 22 - 1] Of LongInt = (
    { 0 debout }   10, 3, 10, 7, 10, 12, 7, 9, 7, 12, 13, 9, 13, 12, 8, 15, 8, 19, 12, 15, 12, 19,
    { 1 course }   11, 3, 11, 7, 10, 12, 8, 8, 5, 10, 14, 9, 16, 7, 7, 15, 4, 18, 13, 14, 14, 19,
    { 2 course }   11, 3, 11, 7, 10, 12, 9, 9, 9, 12, 12, 9, 12, 12, 9, 16, 8, 19, 12, 15, 11, 19,
    { 3 course }   11, 3, 11, 7, 10, 12, 14, 9, 16, 7, 8, 8, 5, 10, 13, 14, 14, 19, 7, 15, 4, 18,
    { 4 course }   11, 3, 11, 7, 10, 12, 12, 9, 12, 12, 9, 9, 9, 12, 12, 15, 11, 19, 9, 16, 8, 19,
    { 5 echelle }  10, 3, 10, 7, 10, 12, 6, 5, 6, 1, 14, 8, 15, 10, 7, 14, 7, 17, 13, 16, 13, 19,
    { 6 echelle }  10, 3, 10, 7, 10, 12, 6, 8, 5, 10, 14, 5, 14, 1, 7, 16, 7, 19, 13, 14, 13, 17,
    { 7 corde }    10, 6, 10, 9, 10, 14, 6, 5, 5, 2, 14, 5, 15, 2, 8, 17, 7, 19, 12, 17, 13, 19,
    { 8 corde }    10, 6, 10, 9, 10, 14, 5, 5, 3, 2, 13, 5, 13, 2, 9, 17, 9, 19, 12, 16, 14, 18,
    { 9 chute }    10, 4, 10, 8, 10, 13, 5, 6, 4, 2, 15, 6, 16, 2, 7, 16, 6, 19, 13, 16, 14, 19,
    { 10 creuse }  12, 6, 11, 9, 9, 14, 13, 11, 16, 14, 14, 12, 18, 16, 7, 17, 6, 19, 12, 17, 12, 19,
    { 11 pris }    10, 4, 10, 8, 10, 13, 6, 5, 4, 1, 14, 7, 17, 4, 8, 16, 8, 19, 12, 16, 12, 19);

Procedure DrawMan(X0, Y0, Pose, Face, Body, Head : LongInt);
Var B, K : LongInt; P : Array[0..21] Of LongInt;
Begin
  B := Pose * 22;
  For K := 0 To 21 Do P[K] := PoseData[B + K];
  If Face < 0 Then
    For K := 0 To 10 Do P[K * 2] := 19 - P[K * 2];
  For K := 0 To 21 Do
    If K Mod 2 = 0 Then P[K] := P[K] + X0 Else P[K] := P[K] + Y0;
  { corps, bras, jambes }
  Line2(P[2], P[3], P[4], P[5], Body);
  Line2(P[2], P[3], P[6], P[7], Body); Line2(P[6], P[7], P[8], P[9], Body);
  Line2(P[2], P[3], P[10], P[11], Body); Line2(P[10], P[11], P[12], P[13], Body);
  Line2(P[4], P[5], P[14], P[15], Body); Line2(P[14], P[15], P[16], P[17], Body);
  Line2(P[4], P[5], P[18], P[19], Body); Line2(P[18], P[19], P[20], P[21], Body);
  { tete }
  Box(P[0] - 2, P[1] - 2, P[0] + 2, P[1] + 2, Head);
  Box(P[0] - 1, P[1] - 3, P[0] + 1, P[1] + 3, Head);
  Box(P[0] - 3, P[1] - 1, P[0] + 3, P[1] + 1, Head);
End;

Function PoseOf(K : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := AAnim[K];
  If (K = 0) And (ADig[0] > 0) Then PoseOf := P_DIG
  Else If (K > 0) And (ATrap[K] > 0) Then PoseOf := P_TRAP
  Else If AFall[K] <> 0 Then PoseOf := P_FALL
  Else If (ADY[K] = 0) And IsRope(AX[K], AY[K]) And ((ADX[K] = 0) Or IsRope(AX[K] + ADX[K], AY[K])) Then
    PoseOf := P_ROPE + (A Div 3) Mod 2
  Else If (ADY[K] <> 0) Or ((ADX[K] = 0) And IsLadder(AX[K], AY[K])) Then PoseOf := P_CLIMB + (A Div 3) Mod 2
  Else If ADX[K] <> 0 Then PoseOf := P_RUN + (A Div 2) Mod 4
  Else PoseOf := P_STAND;
End;

Procedure MarkBox(X, Y : LongInt);
Var X1, Y1, X2, Y2, I, J : LongInt;
Begin
  X1 := X Div TS; Y1 := Y Div TS; X2 := (X + TS - 1) Div TS; Y2 := (Y + TS - 1) Div TS;
  For J := Y1 To Y2 Do
    For I := X1 To X2 Do MarkDirty(I, J);
End;

Procedure DrawActors;
Var K, X, Y, Bc, Hc : LongInt;
Begin
  For K := NGd DownTo 0 Do
  Begin
    If (K > 0) And (ADead[K] <> 0) Then Continue;
    X := PixX(K); Y := PixY(K);
    If K = 0 Then
    Begin
      If (ADead[0] <> 0) And ((StT Div 4) Mod 2 = 0) Then Continue;
      Bc := C_PLAYER; Hc := C_PLAYER2;
      If ADig[0] > 0 Then
      Begin
        { etincelles du creusage }
        FPx(X + AFace[0] * 14 + 9 + (Frm Mod 3), Y + 19, C_FLASH);
        FPx(X + AFace[0] * 16 + 10, Y + 17 - (Frm Mod 2), C_FLASH);
      End;
    End
    Else
    Begin
      Bc := C_GUARD;
      If ACarry[K] <> 0 Then Hc := C_GOLD Else Hc := C_GUARD2;
    End;
    DrawMan(X, Y, PoseOf(K), AFace[K], Bc, Hc);
  End;
End;

{ ------------------------------------------------------------------- }

Procedure DrawInfo;
Var S : String;
Begin
  Rect(0, FH + 1, BW - 1, BH - 1, C_BAR);
  FbText(8, FH + 4, 'SCORE', C_DIM, 1);
  S := IStr(Score);
  While Length(S) < 7 Do S := '0' + S;
  FbText(56, FH + 4, S, C_YEL, 1);
  FbText(128, FH + 4, 'COUREURS', C_DIM, 1);
  FbText(200, FH + 4, IStr(Lives), C_YEL, 1);
  FbText(232, FH + 4, 'NIVEAU', C_DIM, 1);
  S := IStr(Level + 1);
  If Length(S) < 2 Then S := '0' + S;
  FbText(288, FH + 4, S, C_YEL, 1);
  FbText(320, FH + 4, 'OR', C_DIM, 1);
  FbText(344, FH + 4, IStr(GotGold) + '/' + IStr(LevGold), C_YEL, 1);
  S := LevName[Level];
  If Practice <> 0 Then S := '(essai) ' + S;
  FbText(BW - 8 - Length(S) * 8, FH + 4, S, C_TEXT, 1);
  InfoDirty := 0;
End;

Procedure DrawBanner;
Var W, X, Y, H : LongInt;
Begin
  If Banner = '' Then Exit;
  W := MaxI(Length(Banner) * 16, Length(Banner2) * 8) + 32;
  H := 48;
  If Banner2 <> '' Then H := 66;
  X := (FW - W) Div 2; Y := 126;
  Box(X + 4, Y + 4, X + W + 3, Y + H + 3, C_SHADOW);
  Box(X, Y, X + W - 1, Y + H - 1, C_BAR);
  Box(X, Y, X + W - 1, Y, C_BAR2); Box(X, Y + H - 1, X + W - 1, Y + H - 1, C_BAR2);
  Box(X, Y, X, Y + H - 1, C_BAR2); Box(X + W - 1, Y, X + W - 1, Y + H - 1, C_BAR2);
  FbTextSh(X + (W - Length(Banner) * 16) Div 2, Y + 10, Banner, C_YEL, 2);
  If Banner2 <> '' Then FbText(X + (W - Length(Banner2) * 8) Div 2, Y + 44, Banner2, C_TEXT, 1);
End;

{ marque les cases sous la banniere }
Procedure MarkBanner;
Var I, J : LongInt;
Begin
  For J := 6 To 10 Do
    For I := 0 To MW - 1 Do MarkDirty(I, J);
End;

{ prepare l'image : cases changees, personnages, banniere }
Procedure RenderFrame;
Var C, K : LongInt;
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
  { les personnages : ancienne et nouvelle place }
  For K := 0 To NGd Do
  Begin
    MarkBox(OldPX[K], OldPY[K]);
    MarkBox(PixX(K), PixY(K));
    OldPX[K] := PixX(K); OldPY[K] := PixY(K);
  End;
  { scintillement de l'or }
  For C := 0 To NCell - 1 Do
    If (GoldAt[C] <> 0) And (((Frm Div 3 + C * 7) Mod 40) < 3) Then Dirty[C] := 1;
  If (Banner <> '') Or (Paused <> 0) Then MarkBanner;
  For C := 0 To NCell - 1 Do
    If Dirty[C] <> 0 Then DrawCell(C);
  DrawActors;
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
        Banner := 'MANETTE D' + Chr(144) + 'BRANCH' + Chr(144) + 'E'; Banner2 := 'Rebranchez-la, puis Menu, A, P ou Echap';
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
    0 : StepMs := 55;
    1 : StepMs := 42;
  Else
    StepMs := 32;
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
  SetMark(CM_SPD0, Speed = 0); SetMark(CM_SPD1, Speed = 1); SetMark(CM_SPD2, Speed = 2);
  SetMark(CM_GD0, GdLevel = 0); SetMark(CM_GD1, GdLevel = 1); SetMark(CM_GD2, GdLevel = 2);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, AutoAll <> 0); SetMark(CM_PAUSE, Paused <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Ramassez toutes les p' + Chr(130) + 'pites d''or du niveau : des ' + Chr(130) + 'chelles cach' + Chr(130) +
       'es apparaissent alors. Grimpez tout en haut de l''' + Chr(130) + 'cran pour passer au niveau suivant (un ' +
       'coureur de plus).' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('Le coureur court, grimpe aux ' + Chr(130) + 'chelles, se d' + Chr(130) + 'place le long des cordes (bas : ' +
       'l' + Chr(131) + 'cher) et tombe dans le vide ; il ne saute pas.' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('Z et X creusent la brique en bas ' + Chr(133) + ' gauche ou ' + Chr(133) + ' droite (pas le b' + Chr(130) +
       'ton gris). Le trou se referme apr' + Chr(138) + 's quelques secondes : ce qui est dedans meurt. ');
  LAdd('Un gardien tomb' + Chr(130) + ' dans un trou y reste pris, l' + Chr(131) + 'che son or, puis remonte ; ' +
       'on peut lui marcher sur la t' + Chr(136) + 'te. Enseveli, il r' + Chr(130) + 'appara' + Chr(140) +
       't en haut.' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('Toucher un gardien co' + Chr(150) + 'te un coureur. Certaines briques sont des pi' + Chr(138) +
       'ges. Points : p' + Chr(130) + 'pite 250, gardien pris 75, gardien enseveli 75, niveau 1 500.');
  LAdd(Chr(13) + Chr(10) + Chr(13) + Chr(10) + 'Manette (menu Manette) : stick ou croix : courir, grimper ; X ou LB : ' +
       'creuser ' + Chr(133) + ' gauche ; B ou RB : ' + Chr(133) + ' droite ; A : devant ; Menu : pause ; Affichage : ' +
       'nouvelle partie (d' + Chr(130) + 'tails : Aide, Commandes).');
  Dummy := LMsgBox('Coureur de filons - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Fl' + Chr(138) + 'ches : courir, grimper, descendre, l' + Chr(131) + 'cher la corde' + Chr(13) + Chr(10));
  LAdd('Z : creuser ' + Chr(133) + ' gauche      X : creuser ' + Chr(133) + ' droite' + Chr(13) + Chr(10));
  LAdd('R : recommencer le niveau (co' + Chr(150) + 'te un coureur)' + Chr(13) + Chr(10));
  LAdd('P ou Echap : pause' + Chr(13) + Chr(10));
  LAdd('Pg.Pr' + Chr(130) + 'c / Pg.Suiv : niveau pr' + Chr(130) + 'c' + Chr(130) + 'dent / suivant (essai, ' +
       'sans points)' + Chr(13) + Chr(10));
  LAdd('F2 : nouvelle partie     F1 : r' + Chr(138) + 'gles');
  LAdd(Chr(13) + Chr(10) + Chr(13) + Chr(10) + 'Manette de jeu (menu Manette) :' + Chr(13) + Chr(10));
  LAdd('Stick gauche ou croix : courir, grimper, descendre, l' + Chr(131) + 'cher la corde' + Chr(13) + Chr(10));
  LAdd('X, LB ou g' + Chr(131) + 'chette gauche : creuser ' + Chr(133) + ' gauche' + Chr(13) + Chr(10));
  LAdd('B, RB ou g' + Chr(131) + 'chette droite : creuser ' + Chr(133) + ' droite' + Chr(13) + Chr(10));
  LAdd('A : creuser du c' + Chr(147) + 't' + Chr(130) + ' o' + Chr(151) + ' regarde le coureur, reprendre, rejouer' +
       Chr(13) + Chr(10));
  LAdd('Menu (Start) : pause     Affichage (View) : nouvelle partie');
  Dummy := LMsgBox('Coureur de filons - Commandes', MB_OK Or MB_INFORMATION);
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

{ nom de la manette choisie, entre parentheses, ou rien }
Function PadName : String;
Var S : String;
Begin
  PadName := '';
  If (FnInfo = 0) Or (GpCall(FnInfo, PadIdx, LongInt(@GpInf), 0) <> 0) Then Exit;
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

{ relache les directions tenues par la manette }
Procedure PadRelease;
Begin
  If PadMov <> 0 Then
  Begin
    KeyT[0] := 0; KeyT[1] := 0; KeyT[2] := 0; KeyT[3] := 0;
  End;
  PadMov := 0; PadDir2 := 0; PadDigT := 0;
End;

{ changement de manette ou arret : on repart sans etat ni vibration }
Procedure PadReset;
Begin
  PadQuiet;
  PadRelease;
  PadConn := 0; PadPend := 0; PadAsk := 0; PadAskPend := 0; PadPrev := 0;
  PadOff := 0;           { une pause due au debranchement reste une pause ordinaire }
End;

Procedure GotoLevel(N : LongInt);
Begin
  If (N < 0) Or (N >= NLev) Then Exit;
  Level := N; Practice := 1; Paused := 0;
  StartLevel;
  InfoDirty := 1;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW :
      Begin
        AutoAll := 0;
        NewGame(0);
      End;
    CM_RESTART :
      If ((State = S_PLAY) Or (State = S_READY)) And (AutoAll = 0) Then
      Begin
        Paused := 0;
        State := S_PLAY; ADead[0] := 0;
        KillPlayer;
      End;
    CM_NEXTLV : GotoLevel(Level + 1);
    CM_PREVLV : GotoLevel(Level - 1);
    CM_PAUSE :
      If (State = S_PLAY) Or (State = S_READY) Then
      Begin
        Paused := 1 - Paused;
        PadAsk := 0; PadOff := 0;
        If Paused = 0 Then Msg := 'Niveau ' + IStr(Level + 1) + ' : ' + LevName[Level] + '.';
        LastMs := SndNow;
        AllDirty := 1;
      End;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_SPD0 : Speed := 0;
    CM_SPD1 : Speed := 1;
    CM_SPD2 : Speed := 2;
    CM_GD0 : GdLevel := 0;
    CM_GD1 : GdLevel := 1;
    CM_GD2 : GdLevel := 2;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_DEMO :
      Begin
        AutoAll := 1 - AutoAll;
        Paused := 0;
        If AutoAll <> 0 Then NewGame(Level) Else NewGame(0);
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
        LAdd('Coureur de filons pour OS2-Zero' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
        LAdd('Jeu de plates-formes o' + Chr(151) + ' l''on creuse le sol pour pi' + Chr(130) + 'ger les gardiens : ' +
             IStr(NLev) + ' niveaux originaux, tous v' + Chr(130) + 'rifi' + Chr(130) + 's par un solveur.' +
             Chr(13) + Chr(10) + Chr(13) + Chr(10));
        LAdd('D''apr' + Chr(138) + 's le prototype LODERUNN.PAS du d' + Chr(130) + 'p' + Chr(147) + 't 7iles.' +
             Chr(13) + Chr(10) + 'Sylvain Maltais - www.gladir.com/os2-0');
        Dummy := LMsgBox('A propos du Coureur de filons', MB_OK Or MB_INFORMATION);
      End;
  End;
  SetMarks;
  Redraw;
End;

Procedure Arrow(K : LongInt);
Begin
  If KeyT[K] > 0 Then KeyT[K] := 7 Else KeyT[K] := 14;
  KeyT[K Xor 1] := 0;
  If K < 2 Then
  Begin
    KeyT[2] := 0; KeyT[3] := 0;
  End
  Else
  Begin
    KeyT[0] := 0; KeyT[1] := 0;
  End;
End;

{ ==================================================================== }
{ Manette : lecture a chaque tic de la minuterie                        }
{ ==================================================================== }

{ partie commencee (une nouvelle partie demande alors confirmation) }
Function GameRunning : Boolean;
Begin
  GameRunning := Not ((State = S_OVER) Or (State = S_END) Or (AutoAll <> 0) Or
                      ((State = S_READY) And (Score = 0) And (Lives = 5) And (Practice = 0)));
End;

{ Affichage (View/Back) pendant une partie : pause et question dans le jeu,
  pour y repondre avec la manette (A ou Affichage : oui ; B ou Menu : non) }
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
  Else PadAskPend := 1;  { coureur perdu ou niveau reussi : la question attend le niveau suivant }
End;

Procedure PadPoll;
Var R, B, Nw, X, Y, H, Ho, Ve, D1, D2, Cn, Sd : LongInt;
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
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  { les 16 boutons de la manette et les deux gachettes (a mi-course) }
  B := GpSt[1] And $FFFF;
  If GpSt[6] >= 128 Then B := B Or GB_LT;
  If GpSt[7] >= 128 Then B := B Or GB_RT;
  { branchement, debranchement }
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    PadRelease;
    If Cn <> 0 Then
    Begin
      PadPend := 0; PadPrev := B;
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
      If Paused <> 0 Then Msg := Msg + ' Menu ou A : reprendre.';
    End
    Else
    Begin
      RumbleT := 0; RumbleBig := 0; PadAskPend := 0;
      If PadAsk <> 0 Then
      Begin
        PadAsk := 0; PadOff := 1;
      End;
      If (State <> S_OVER) And (State <> S_END) And (AutoAll = 0) Then PadPend := 1;
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    End;
    Redraw;
  End;
  If PadConn = 0 Then
  Begin
    { debranchee pendant la partie : pause avec un message }
    If (State = S_OVER) Or (State = S_END) Then PadPend := 0;
    If (PadPend <> 0) And ((State = S_PLAY) Or (State = S_READY)) Then
    Begin
      PadPend := 0;
      Paused := 1; PadOff := 1; PadAsk := 0; LastMs := SndNow;
      Msg := 'Manette d' + Chr(130) + 'branch' + Chr(130) + 'e : pause (Menu, A, P ou Echap : reprendre).';
      SetMarks;
      Redraw;
    End;
    Exit;
  End;
  Nw := B And Not PadPrev;
  PadPrev := B;
  { jeu suspendu (menu ouvert, autre fenetre active) : la manette n'agit pas }
  If (MenuUp <> 0) Or (WinQueryActiveWindow(HWND_DESKTOP) <> Frame) Then
  Begin
    PadRelease;
    Exit;
  End;
  { question "Nouvelle partie ?" }
  If (PadAsk <> 0) And (Paused = 0) Then PadAsk := 0;
  If PadAsk <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_VIEW)) <> 0 Then
    Begin
      PadAsk := 0;
      Command(CM_NEW);
    End
    Else If (Nw And (GB_B Or GB_MENU)) <> 0 Then Command(CM_PAUSE);
    Exit;
  End;
  If (State = S_OVER) Or (State = S_END) Then PadAskPend := 0;
  If (PadAskPend <> 0) And ((State = S_PLAY) Or (State = S_READY)) Then
  Begin
    PadRelease;
    PadAskNew;
    Exit;
  End;
  { pause : A ou Menu reprend, Affichage propose une nouvelle partie }
  If Paused <> 0 Then
  Begin
    PadRelease;
    If (Nw And (GB_A Or GB_MENU)) <> 0 Then Command(CM_PAUSE)
    Else If (Nw And GB_VIEW) <> 0 Then
    Begin
      If GameRunning Then PadAskNew Else Command(CM_NEW);
    End;
    Exit;
  End;
  { partie finie : A ou Affichage rejoue }
  If (State = S_OVER) Or (State = S_END) Then
  Begin
    PadRelease;
    If (Nw And (GB_A Or GB_VIEW)) <> 0 Then Command(CM_NEW);
    Exit;
  End;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    PadRelease;
    Command(CM_PAUSE);
    Exit;
  End;
  If (Nw And GB_VIEW) <> 0 Then
  Begin
    PadRelease;
    If GameRunning Then PadAskNew Else Command(CM_NEW);
    Exit;
  End;
  { demonstration : le pilote automatique joue seul }
  If AutoAll <> 0 Then Exit;
  { deplacement : la croix (boutons ou angle) l'emporte sur le stick ; en
    diagonale a la croix, la direction verticale est essayee d'abord (elle
    n'est possible qu'aux echelles et aux cordes), au stick l'axe le plus
    incline ; l'autre direction sert si la premiere est impossible }
  H := GpSt[10]; Ho := 0; Ve := 0; D1 := 0; D2 := 0;
  If ((B And GB_LEFT) <> 0) Or ((H >= 5) And (H <= 7)) Then Ho := 1
  Else If ((B And GB_RIGHT) <> 0) Or ((H >= 1) And (H <= 3)) Then Ho := 2;
  If ((B And GB_UP) <> 0) Or (H = 0) Or (H = 1) Or (H = 7) Then Ve := 3
  Else If ((B And GB_DOWN) <> 0) Or ((H >= 3) And (H <= 5)) Then Ve := 4;
  If (Ho <> 0) Or (Ve <> 0) Then
  Begin
    If Ve <> 0 Then
    Begin
      D1 := Ve; D2 := Ho;
    End
    Else D1 := Ho;
  End
  Else
  Begin
    X := GpSt[2]; Y := GpSt[3];
    If X < -GP_DZ Then Ho := 1 Else If X > GP_DZ Then Ho := 2;
    If Y > GP_DZ Then Ve := 3 Else If Y < -GP_DZ Then Ve := 4;
    If (Ve <> 0) And ((Ho = 0) Or (Abs(Y) > Abs(X))) Then
    Begin
      D1 := Ve; D2 := Ho;
    End
    Else If Ho <> 0 Then
    Begin
      D1 := Ho; D2 := Ve;
    End;
  End;
  If D1 <> 0 Then
  Begin
    KeyT[0] := 0; KeyT[1] := 0; KeyT[2] := 0; KeyT[3] := 0;
    KeyT[D1 - 1] := 6;
    PadMov := 1; PadDir2 := D2;
  End
  Else If PadMov <> 0 Then
  Begin
    { stick relache : le coureur s'arrete a la fin de son pas }
    KeyT[0] := 0; KeyT[1] := 0; KeyT[2] := 0; KeyT[3] := 0;
    PadMov := 0; PadDir2 := 0;
  End;
  { creuser (a l'appui) : X, LB, gachette gauche a gauche ; B, RB, gachette
    droite a droite ; A du cote ou regarde le coureur. Pendant un pas, la
    demande est renouvelee jusqu'a l'arrivee sur la case (le jeu ne la
    garde qu'un pas), au plus 10 tics }
  Sd := 0;
  If (State <> S_PLAY) And (State <> S_READY) Then
  Begin
    { coureur perdu ou niveau reussi : pas de demande gardee pour le niveau suivant }
    PadDigT := 0;
    Exit;
  End;
  If (Nw And (GB_X Or GB_LB Or GB_LT)) <> 0 Then Sd := -1
  Else If (Nw And (GB_B Or GB_RB Or GB_RT)) <> 0 Then Sd := 1
  Else If (Nw And GB_A) <> 0 Then
  Begin
    If AFace[0] < 0 Then Sd := -1 Else Sd := 1;
  End;
  If Sd <> 0 Then
  Begin
    PadDig := Sd; PadDigT := 10;
    DigReq := Sd;
  End
  Else If PadDigT > 0 Then
  Begin
    Dec(PadDigT);
    If ADig[0] <> 0 Then PadDigT := 0
    Else If (ADX[0] = 0) And (ADY[0] = 0) And (DigReq = 0) Then PadDigT := 0
    Else DigReq := PadDig;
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
      VK_PAGEUP : Begin Command(CM_PREVLV); Exit; End;
      VK_PAGEDOWN : Begin Command(CM_NEXTLV); Exit; End;
      VK_LEFT : Begin Arrow(0); Exit; End;
      VK_RIGHT : Begin Arrow(1); Exit; End;
      VK_UP : Begin Arrow(2); Exit; End;
      VK_DOWN : Begin Arrow(3); Exit; End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      'Z', 'W', ',' : DigReq := -1;
      'X', '.' : DigReq := 1;
      'R' : Command(CM_RESTART);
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

{ tableau vide avec un sol de brique en bas }
Procedure ClearMap;
Var C : LongInt;
Begin
  For C := 0 To NCell - 1 Do
  Begin
    Tile[C] := T_EMPTY; GoldAt[C] := 0; HoleT[C] := 0;
  End;
  For C := 0 To MW - 1 Do Tile[(MH - 1) * MW + C] := T_BRICK;
  NGd := 0; LevGold := 1; GotGold := 0; Revealed := 0;
  State := S_PLAY; StT := 0; Paused := 0;
End;

Procedure SetT(X, Y, T : LongInt);
Begin
  Tile[Y * MW + X] := T;
End;

Procedure Hold(Dir, N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do
  Begin
    KeyT[0] := 0; KeyT[1] := 0; KeyT[2] := 0; KeyT[3] := 0;
    If Dir > 0 Then KeyT[Dir - 1] := 14;
    GameStep;
  End;
End;

Procedure RunTests;
Var N, K, C, Steps, Tot, St, Won, X : LongInt; S : String;
Begin
  TOk := 0; TBad := 0;
  Log('LODERUNN /TEST : Coureur de filons');
  InitPal;
  Seed := 1234; GdLevel := 1; Speed := 1; AutoAll := 0; NoGuards := 0;
  { TEST1 : les niveaux : format et solution du solveur }
  Tot := 0; St := 0;
  For N := 0 To NLev - 1 Do
  Begin
    LoadLevel(N);
    K := 0;
    For C := 0 To NCell - 1 Do
      If Tile[C] = T_HIDDEN Then Inc(K);
    If K = 0 Then Bad('niveau ' + IStr(N + 1) + ' sans echelle de sortie');
    If (LevGold < 1) Or (LevGold > 10) Then Bad('niveau ' + IStr(N + 1) + ' : ' + IStr(LevGold) + ' pepites');
    If (NGd < 1) Or (NGd > 6) Then Bad('niveau ' + IStr(N + 1) + ' : ' + IStr(NGd) + ' gardiens');
    If Not Solve(StartX, StartY, 0) Then Bad('niveau ' + IStr(N + 1) + ' sans solution (' + IStr(SolStates) + ' etats)')
    Else
    Begin
      Tot := Tot + NPlan; St := St + SolStates;
    End;
  End;
  Verdict(1, IStr(NLev) + ' niveaux resolus : ' + IStr(Tot) + ' mouvements, ' + IStr(St) + ' etats explores');
  { TEST2 : chaque solution rejouee par le moteur (sans gardiens) }
  NoGuards := 1; AutoAll := 1; Won := 0; Steps := 0;
  For N := 0 To NLev - 1 Do
  Begin
    NewGame(N);
    K := 0;
    While (State <> S_WON) And (State <> S_DEAD) And (K < 8000) Do
    Begin
      GameStep; Inc(K);
    End;
    If State = S_WON Then Inc(Won)
    Else Bad('niveau ' + IStr(N + 1) + ' non reussi (etat ' + IStr(State) + ', pas ' + IStr(PlanPos) + '/' +
             IStr(NPlan) + ', or ' + IStr(GotGold) + '/' + IStr(LevGold) + ', case ' + IStr(AX[0]) + ',' +
             IStr(AY[0]) + ')');
    Steps := Steps + K;
  End;
  NoGuards := 0; AutoAll := 0;
  Verdict(2, IStr(Won) + '/' + IStr(NLev) + ' niveaux reussis par le moteur en ' + IStr(Steps) + ' pas');
  { TEST3 : creuser, trou qui se referme }
  LoadLevel(0); ClearMap; NGd := 0;
  PlaceActor(0, 5, 14);
  SetT(9, 15, T_SOLID);
  DigReq := 1; Hold(0, 1);
  If HoleT[15 * MW + 6] = 0 Then Bad('pas de trou a droite');
  Hold(0, DigLen + 1);
  If Not HoleOpen(6, 15) Then Bad('trou pas ouvert apres le creusage');
  PlaceActor(0, 8, 14); DigReq := 1; Hold(0, 2);
  If HoleT[15 * MW + 9] <> 0 Then Bad('le beton a ete creuse');
  PlaceActor(0, 3, 14); GoldAt[14 * MW + 2] := 1; DigReq := -1; Hold(0, 2);
  If HoleT[15 * MW + 2] <> 0 Then Bad('creuse sous une pepite');
  GoldAt[14 * MW + 2] := 0;
  { le coureur va dans le trou et y meurt quand il se referme }
  PlaceActor(0, 5, 14);
  Hold(2, 12);
  If (AX[0] <> 6) Or (AY[0] <> 15) Then Bad('le coureur n''est pas tombe dans le trou (' + IStr(AX[0]) + ',' + IStr(AY[0]) + ')');
  K := 0;
  While (State = S_PLAY) And (K < HoleLen + 10) Do
  Begin
    GameStep; Inc(K);
  End;
  If State <> S_DEAD Then Bad('le trou referme n''a pas tue le coureur');
  If HoleT[15 * MW + 6] <> 0 Then Bad('trou pas referme');
  Verdict(3, 'trou a droite, beton, pepite, chute dans le trou, trou referme en ' + IStr(K) + ' pas');
  { TEST4 : gardiens : poursuite, pris dans un trou (lache l'or), enseveli, contact }
  LoadLevel(0); ClearMap; Lives := 5; Practice := 0; Score := 0;
  NGd := 1; GdLevel := 2;
  For X := 0 To MW - 1 Do SetT(X, 11, T_BRICK);
  PlaceActor(0, 22, 10); PlaceActor(1, 4, 10); ACarry[1] := 1; ACarryN[1] := 999;
  HoleT[11 * MW + 12] := OpenLen + FillLen;
  K := 0;
  While (ATrap[1] = 0) And (K < 200) Do
  Begin
    GameStep; Inc(K);
  End;
  If (ATrap[1] = 0) Or (AX[1] <> 12) Or (AY[1] <> 11) Then Bad('gardien pas pris dans le trou');
  If GoldAt[10 * MW + 12] = 0 Then Bad('or pas lache au-dessus du trou');
  N := 0;
  While (ATrap[1] > 0) And (N < 200) Do
  Begin
    GameStep; Inc(N);
  End;
  Hold(0, 25);
  If AY[1] <> 10 Then Bad('gardien pas ressorti du trou');
  { enseveli : le trou se referme sur lui }
  HoleT[11 * MW + 16] := OpenLen + FillLen;
  PlaceActor(1, 14, 10);
  K := 0;
  While (ATrap[1] = 0) And (K < 200) Do
  Begin
    GameStep; Inc(K);
  End;
  HoleT[11 * MW + 16] := 3;
  Hold(0, 5);
  If ADead[1] = 0 Then Bad('gardien pas enseveli');
  K := 0;
  While (ADead[1] <> 0) And (K < 100) Do
  Begin
    GameStep; Inc(K);
  End;
  If (ADead[1] <> 0) Or (AY[1] > 1) Then Bad('gardien pas reapparu en haut');
  { contact : le gardien attrape le coureur }
  PlaceActor(1, 18, 10); PlaceActor(0, 22, 10);
  K := 0;
  While (State = S_PLAY) And (K < 400) Do
  Begin
    GameStep; Inc(K);
  End;
  If State <> S_DEAD Then Bad('le gardien n''attrape pas le coureur');
  Verdict(4, 'pris dans un trou en ' + IStr(N) + ' pas, or lache, enseveli et reapparu, contact, score ' + IStr(Score));
  { TEST5 : corde, echelle, piege, demi-tour }
  LoadLevel(0); ClearMap; NGd := 0;
  For X := 0 To 9 Do SetT(X, 8, T_ROPE);
  PlaceActor(0, 3, 2); Hold(0, 40);
  If (AY[0] <> 8) Or Not IsRope(AX[0], AY[0]) Then Bad('la corde ne rattrape pas la chute (' + IStr(AY[0]) + ')');
  Hold(2, 12);
  If (AX[0] <> 5) Or (AY[0] <> 8) Then Bad('deplacement sur la corde');
  Hold(4, 30);
  If AY[0] <> 14 Then Bad('lacher la corde (' + IStr(AY[0]) + ')');
  For X := 5 To 14 Do SetT(20, X, T_LADDER);
  PlaceActor(0, 20, 14); Hold(3, 80);
  If AY[0] <> 4 Then Bad('echelle : arrive en ' + IStr(AY[0]));
  For X := 10 To 20 Do SetT(X, 12, T_BRICK);
  SetT(15, 12, T_TRAP);
  PlaceActor(0, 12, 11); Hold(2, 30);
  If (AX[0] <> 15) Or (AY[0] <> 14) Then Bad('piege : (' + IStr(AX[0]) + ',' + IStr(AY[0]) + ')');
  PlaceActor(0, 3, 14); Hold(2, 3);
  X := PixX(0);
  Hold(1, 4);
  If (PixX(0) >= X) Or (AFace[0] <> -1) Then Bad('demi-tour (' + IStr(X) + ' -> ' + IStr(PixX(0)) + ')');
  Verdict(5, 'corde, lacher, echelle, piege, demi-tour');
  Log('LODERUNN /TEST : ' + IStr(TOk) + '/5 essais reussis');
  Log('LODERUNN /TEST : fin');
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
  MItem(MIS_TEXT, 0, CM_RESTART, '~Recommencer le niveau' + Chr(9) + 'R');
  MSep;
  MItem(MIS_TEXT, 0, CM_PREVLV, 'Niveau ~pr' + Chr(130) + 'c' + Chr(130) + 'dent' + Chr(9) + 'Pg.Pr' + Chr(130) + 'c');
  MItem(MIS_TEXT, 0, CM_NEXTLV, 'Niveau ~suivant' + Chr(9) + 'Pg.Suiv');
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
  MItem(MIS_TEXT, 0, CM_GD0, '~Gardiens lents');
  MItem(MIS_TEXT, 0, CM_GD1, 'G~ardiens normaux');
  MItem(MIS_TEXT, 0, CM_GD2, 'Ga~rdiens rapides');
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
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos du Coureur de filons');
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
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Modal := 0; Paused := 0; AutoAll := 0; NoGuards := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; Speed := 1; GdLevel := 1; Best := 0;
  MdmFn := 0; FontH := 0; Lv0 := 0; DigReq := 0; PadOk := 0; PadUse := 0; PadDir2 := 0; PadAsk := 0; PadOff := 0;
  For K := 0 To 3 Do KeyT[K] := 0;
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
  MakeSounds;
  MdmInit;
  PadUse := 1; PadVib := 1; PadIdx := 0;
  PadConn := 0; PadPrev := 0; PadPend := 0; PadMov := 0; PadAsk := 0; PadAskPend := 0; PadOff := 0;
  RumbleT := 0; RumbleBig := 0; PadDir2 := 0; PadDig := 0; PadDigT := 0;
  PadLoad;
  If PadOk = 0 Then PadUse := 0
  Else
  Begin
    { manette deja branchee : le message du premier niveau la cite }
    FillChar(GpSt, SizeOf(GpSt), 0);
    If (GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0) = 0) And (GpSt[0] = 1) Then
    Begin
      PadConn := 1;
      PadPrev := GpSt[1] And $FFFF;
    End;
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitPal;
  Dummy := WinRegisterClass(Hab, Z('LODERUNN'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('LODERUNN'), Z2('Coureur de filons'), 0, 0, 0,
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
  Dummy := WinDestroyWindow(Frame);
END.
