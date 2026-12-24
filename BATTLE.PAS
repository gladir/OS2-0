{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: BATTLE - bataille navale pour le Presentation Manager
                d'OS/2-0 (dossier Jeux du bureau), en cinq langues
                (SET LANGUAGE=), avec sons, manette et demonstration.
}

Program BATTLE;

{$R-,S-,I-}

{ Compilation : OS2PC BATTLE.PAS   (produit BATTLE.EXE)

  Le jeu classique de la bataille navale, ecrit pour OS/2-0 (pas de
  prototype) : chaque joueur place en secret sa flotte sur une grille de
  10 x 10 (porte-avions 5 cases, cuirasse 4, croiseur 3, sous-marin 3,
  torpilleur 2), puis on tire a tour de role sur une case de la grille
  adverse : dans l'eau ou touche ; un navire dont toutes les cases sont
  touchees est coule ; le premier qui coule toute la flotte adverse gagne.
  Option tir en salve : autant de tirs par tour que de navires a flot.

  Modes : humain contre l'ordinateur (par defaut), deux joueurs (a tour de
  role devant l'ecran : un rideau cache la flotte de l'autre) ou
  demonstration (ordinateur contre ordinateur, voir plus bas). L'ordinateur
  Normal tire selon la densite des positions encore possibles des navires
  restants et acheve les navires touches ; Facile tire au hasard autour de
  ses coups au but.

  Langues : francais, anglais, espagnol, italien et allemand, d'apres la
  variable LANGUAGE de l'environnement (SET LANGUAGE= de CONFIG.SYS, comme
  le reste du systeme). Demande 196 : le menu Langue n'existe plus. Codes
  reconnus (LangOf) : FR (FRA, FRE), EN (ENG), ES ou SP (SPA, ESP), IT
  (ITA), DE ou GR (GER, DEU), en majuscules ou en minuscules ; FR_CA vaut
  FR. Sans LANGUAGE, le francais (langue par defaut d'OS2-Zero) ; une autre
  langue du systeme que le jeu n'a pas (PT, JP, RO...) donne l'anglais.
  Aucun reglage de langue n'est retenu dans BATTLE.INI. Le parametre
  /LANG:xx force une langue pour un lancement (essais).

  Souris : cliquer une case (placer un navire, le reprendre, tirer) ;
  bouton 2 : pivoter le navire a placer. Clavier : fleches, Entree ou
  Espace (placer ou tirer), R (pivoter), A (placement au hasard), F2
  (nouvelle partie), F1 (regles), D (demonstration).
  Parametres : /SEED:n ; /AUTO (demarre en demonstration) ; /NOSOUND
  (sans les sons) ; /LANG:xx ; /TEST (essais sans fenetre, resultat sur
  le port serie COM1).

  Sons (demande 196). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans
  Othello : sans elle, ou sans carte son, le jeu reste muet sans jamais
  attendre. Les sons sont fabriques en memoire au demarrage (8 bits,
  11025 Hz, aucun fichier) : notes en onde triangulaire, bruit blanc et
  grondement (bruit filtre), additionnes dans un accumulateur puis ramenes
  sur 8 bits (AccTone, AccBake). Tir : claquement et coup sourd du canon ;
  dans l'eau : plouf (gerbe d'eau, bulle qui descend, gouttes) ; touche :
  explosion ; coule : grosse explosion, la coque qui gemit en sombrant et
  des bulles ; navire pose : choc metallique ; pivoter ou reprendre un
  navire : petit clic ; refus : deux notes douces ; fin de partie :
  appel de clairon (victoire) ou notes qui descendent (defaite contre
  l'ordinateur). Un tir est assemble dans un tampon (ComposeShot : canon,
  resultat 280 ms plus tard, puis l'air de fin) ; comme MDM lit le son la
  ou il est, les deux tampons servent a tour de role. En ligne, le canon
  part avec notre tir et le resultat sonne a la reponse de l'adversaire.
  Partie -> Effets sonores coupe ou remet les sons (sans sons, un refus
  fait le bip de WinAlarm, comme avant).

  Manette de jeu (demande 196, menu Manette), comme Othello : GAMEPAD.DLL
  est chargee au demarrage par DosLoadModule et ses fonctions cherchees par
  nom (GpOpen, GpPoll, GpInfo, GpRumble...) ; sans elle, le menu Manette
  est grise (sauf "Etat de la manette..."). La minuterie bat a 50 ms :
  GpPoll a chaque tic, la partie un tic sur deux (100 ms, les attentes
  d'avant ne changent pas). PadApply traduit l'etat lu : croix, chapeau ou
  stick gauche deplacent le curseur de case (grille de gauche pendant le
  placement, grille ennemie pour tirer ; diagonales comprises ;
  repetition apres 300 ms, puis toutes les 150 ms) ; A pose le navire (ou
  le reprend, ou finit le placement quand la flotte est complete), tire,
  ou leve le rideau a deux joueurs ; B pivote ; X place la flotte au
  hasard ; Y l'efface ; Start (Menu) commence une nouvelle partie ;
  Affichage (View) lance la demonstration. Avec la manette, la fin de
  partie ne passe pas par une boite de message : le resultat est dans la
  barre d'etat et A ou Start commence une autre partie. Vibrations : un
  coup refuse, et un tir qui touche la flotte d'un joueur humain.

  Demonstration (demande 196, Partie -> Demonstration, D, /AUTO ou
  Affichage) : c'est l'ancien mode "ordinateur contre ordinateur" (menu
  remplace) ; l'ordinateur joue les deux flottes au niveau choisi, un tir
  environ toutes les 1,4 s (le resultat reste affiche 0,7 s, puis 0,5 s
  de visee), avec les sons ; une partie finie, la suivante commence 5 s
  plus tard. Un clic, une touche, un bouton (ou la croix) de la manette,
  ou une commande du menu Partie (sauf Effets sonores) arrete la
  demonstration : une nouvelle partie commence dans le mode choisi. Le
  titre devient "Bataille navale - Demonstration" (dans la langue du jeu).
  Pas de demonstration pendant une partie en ligne.

  Reglages : BATTLE.INI, a cote de BATTLE.EXE (mode, niveau, salve, sons,
  manette), lu au demarrage et ecrit a chaque changement ; sur le CD-ROM
  (lecture seule), l'ecriture echoue sans bruit.

  Jeu en ligne (Partie -> Jouer en ligne...) : a deux, par le Serveur de
  jeux d'OS2-Zero (GAMESRV.EXE, protocole GNP/1 sur TCP 7700, jeu
  BATTLE). GAMENET.DLL n'est chargee qu'a ce moment (DosLoadModule,
  fonctions cherchees par nom, appelees par NetCall) ; sa boite "Jouer en
  ligne" demande le serveur, le joueur et le mot de passe (ou un fichier
  de clef .GSK, ou rien pour un invite) et rend la main quand
  l'adversaire est la. Chacun place sa flotte, qui reste cachee : seul
  son proprietaire la connait, et c'est lui qui annonce le resultat des
  tirs. La place 0 du salon tire la premiere ; un tir par tour (pas de
  salve en ligne). Paquets (relayes tels quels par le serveur) :
    'R'                  flotte placee, pret
    'F' n c              tir numero n (modulo 256) sur la case c (0 a 99)
    'A' c r s p d        reponse : r = 0 dans l'eau, 1 touche, 2 coule ;
                         s = navire touche (0 a 4) ; p, d = position et
                         direction du navire coule (il n'est plus secret)
    'V' p0 d0 .. p4 d4   fin de partie : la flotte est devoilee
    'O'                  abandon
  Tout est verifie : numero du tir, tour, case pas encore visee, reponse
  a la case visee, compte des touches de chaque navire (un navire n'est
  coule qu'a sa derniere case, et toutes ses cases ont ete touchees) ; a
  la fin, la flotte devoilee doit etre d'accord avec toutes les reponses
  recues (sinon un message le signale). Un paquet incoherent arrete la
  partie. La reception (GnNext, 16 trames au plus par tic de la minuterie
  de 100 ms) ne bloque jamais ; un tir recu pendant l'affichage du
  resultat precedent attend son tour. Pendant le tour de l'adversaire, on
  ne peut pas tirer ; pas de demonstration en ligne ; Nouvelle partie, un
  autre mode ou le tir en salve demande d'abandonner (la partie est
  perdue). Fin : la flotte de chacun est devoilee, puis chacun envoie son
  resultat au serveur (GnResult : gagne ou perdu) ; un adversaire qui
  quitte perd par forfait ; une connexion perdue arrete la partie. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
  VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_QUIT = 104; CM_HVC = 111; CM_HVH = 112; CM_DEMO = 113;
  CM_EASY = 121; CM_NORMAL = 122; CM_SALVO = 131; CM_SOUND = 132;
  CM_RULES = 301; CM_ABOUT = 302; CM_KEYS = 303;
  CM_ONLINE = 105;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, stick (seuil d'une direction) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 16000;
  PadRep1 = 6; PadRep2 = 3;      { repetition du curseur : 300 ms, puis 150 ms (tics de 50 ms) }
  { minuterie : 50 ms ; la partie avance tous les deux tics (100 ms) }
  TickMs = 50; DemoWaitGame = 50;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025;
  SN_SHOT = 0; SN_SPLASH = 1; SN_HIT = 2; SN_SUNK = 3; SN_PLACE = 4; SN_TURN = 5; SN_DENY = 6; SN_WIN = 7;
  SN_LOSE = 8; NSnd = 9;
  AccMax = 16000; MixMax = 36000;
  NET_DATA = $A0; NET_PEERLEFT = $93;
  NShip = 5;
  { disposition (zone client, Y vers le bas) }
  Cs = 24; LX = 36; RX = 340; GY = 48; GW = 240;
  PanY = 298;
  CWant = 604; CHWant = 436;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Lang : LongInt;                   { 0 francais, 1 anglais, 2 espagnol, 3 italien, 4 allemand }
  SLen : Array[0..NShip - 1] Of LongInt;
  SPos, SDir, SHits : Array[0..2 * NShip - 1] Of LongInt;   { joueur * 5 + navire ; SPos -1 : pas place }
  Own : Array[0..199] Of LongInt;   { joueur * 100 + case : navire + 1 }
  Shot : Array[0..199] Of LongInt;  { tirs recus : 0 rien, 1 dans l'eau, 2 touche }
  NShots, NHits, LastShot, Kind : Array[0..1] Of LongInt;   { Kind : 0 humain, 1 ordinateur }
  Weight : Array[0..99] Of LongInt;
  Mode, Level, Salvo, Phase, Placer, Turn, ShotsLeft, CurShip, PDir, Hover, Cur, Curtain, Over, Winner : LongInt;
  Wait, Seed : LongInt;
  UMode : LongInt;                  { mode choisi (0 ou 1) ; Mode = 2 : demonstration }
  TestMode, HalfT, DenyN, NShotsAll, DemoWait : LongInt;
  Msg : String;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;

{ textes : 0 francais, 1 anglais, 2 espagnol, 3 italien, 4 allemand
  (T_MDEMO et T_MSOUND remplacent les anciens textes de "Ordinateur contre
  ordinateur" et du menu Langue ; T_MPAD et la suite : demande 196) }
Const
  T_TITLE = 1;
  T_MGAME = 2;
  T_MNEW = 3;
  T_MHVC = 4;
  T_MHVH = 5;
  T_MDEMO = 6;
  T_MEASY = 7;
  T_MNORMAL = 8;
  T_MSALVO = 9;
  T_MQUIT = 10;
  T_MSOUND = 11;
  T_MHELP = 12;
  T_MRULES = 13;
  T_MABOUT = 14;
  T_FLEETOF = 15;
  T_YOURFLEET = 16;
  T_ENEMYFLEET = 17;
  T_SHIP0 = 18;
  T_SHIP1 = 19;
  T_SHIP2 = 20;
  T_SHIP3 = 21;
  T_SHIP4 = 22;
  T_YOU = 23;
  T_COMPUTER = 24;
  T_COMPUTERN = 25;
  T_PLAYERN = 26;
  T_PLACE1 = 27;
  T_PLACE2 = 28;
  T_PLACE3 = 29;
  T_PLACE4 = 30;
  T_PLACE5 = 31;
  T_PLACEMSG = 32;
  T_BROTATE = 33;
  T_BRANDOM = 34;
  T_BCLEAR = 35;
  T_BDONE = 36;
  T_TOPLACE = 37;
  T_ALLPLACED = 38;
  T_NOTFIT = 39;
  T_YOURTURN = 40;
  T_AIMING = 41;
  T_MISS = 42;
  T_HIT = 43;
  T_SUNK = 44;
  T_ALREADY = 45;
  T_WINS = 46;
  T_NEWQ = 47;
  T_STATS = 48;
  T_CURT1 = 49;
  T_CURT2 = 50;
  T_CURT3 = 51;
  T_CURTPLACE = 52;
  T_SUNKW = 53;
  T_SALVOON = 54;
  T_GAMEOVER = 55;
  T_DEMO = 56;
  T_ACCURACY = 57;
  T_RULES1 = 58;
  T_RULES2 = 59;
  T_RULES3 = 60;
  T_RULES4 = 61;
  T_ABOUT1 = 62;
  T_ABOUT2 = 63;
  T_RULESCAP = 64;
  T_ABOUTCAP = 65;
  T_LEVEL = 66;
  T_EASY = 67;
  T_NORMAL = 68;
  T_MPAD = 69;
  T_MPADUSE = 70;
  T_MPADVIB = 71;
  T_MPADN = 72;
  T_MPADINFO = 73;
  T_MKEYS = 74;
  T_DEMOTITLE = 75;
  T_DEMOSTOP = 76;
  T_PLACEPAD = 77;
  T_FIREPAD = 78;
  T_GAMEOVERPAD = 79;
  T_PADON = 80;
  T_PADOFF = 81;
  T_PADCHOSEN = 82;
  T_PADPLUG = 83;
  T_PADUNPLUG = 84;
  T_PADCAP = 85;
  T_PADNODLL = 86;
  T_PADNOFN = 87;
  T_PADFAIL = 88;
  T_PADSEL = 89;
  T_PADUSED = 90;
  T_PADUNUSED = 91;
  T_PADREADY = 92;
  T_PADGONE = 93;
  T_PADNONE = 94;
  T_PADNAME = 95;
  T_PADMAKER = 96;
  T_PADPROTO = 97;
  T_PADUSB = 98;
  T_PADVIBY = 99;
  T_PADVIBN = 100;
  T_PADHOST = 101;
  T_PADCOUNT = 102;
  T_PADHOSTS = 103;
  T_KEYS1 = 104;
  T_KEYS2 = 105;
  T_KEYS3 = 106;
  T_KEYS4 = 107;
  T_KEYS5 = 108;
  T_KEYSCAP = 109;
  T_SNDINFO = 110;

Function Tx(N : LongInt) : String;
Begin
  Tx := '';
  Case N * 8 + Lang Of
    8 : Tx := 'Bataille navale';
    9 : Tx := 'Battleship';
    10 : Tx := 'Batalla naval';
    11 : Tx := 'Battaglia navale';
    12 : Tx := 'Schiffe versenken';
    16 : Tx := '~Partie';
    17 : Tx := '~Game';
    18 : Tx := '~Partida';
    19 : Tx := '~Partita';
    20 : Tx := '~Spiel';
    24 : Tx := '~Nouvelle partie';
    25 : Tx := '~New game';
    26 : Tx := '~Nueva partida';
    27 : Tx := '~Nuova partita';
    28 : Tx := '~Neues Spiel';
    32 : Tx := 'Humain contre l''~ordinateur';
    33 : Tx := 'Human vs ~computer';
    34 : Tx := 'Humano contra ~ordenador';
    35 : Tx := 'Umano contro ~computer';
    36 : Tx := 'Mensch gegen ~Computer';
    40 : Tx := '~Deux joueurs';
    41 : Tx := '~Two players';
    42 : Tx := '~Dos jugadores';
    43 : Tx := '~Due giocatori';
    44 : Tx := '~Zwei Spieler';
    48 : Tx := 'D' + Chr(130) + '~monstration';
    49 : Tx := 'De~monstration';
    50 : Tx := 'De~mostraci' + Chr(162) + 'n';
    51 : Tx := 'Di~mostrazione';
    52 : Tx := 'Vo~rf' + Chr(129) + 'hrung';
    56 : Tx := 'Ordinateur ~facile';
    57 : Tx := '~Easy computer';
    58 : Tx := 'Ordenador ~f' + Chr(160) + 'cil';
    59 : Tx := 'Computer ~facile';
    60 : Tx := '~Leichter Computer';
    64 : Tx := 'Ordinateur ~normal';
    65 : Tx := 'N~ormal computer';
    66 : Tx := 'Ordenador ~normal';
    67 : Tx := 'Computer ~normale';
    68 : Tx := '~Normaler Computer';
    72 : Tx := 'Tir en ~salve';
    73 : Tx := '~Salvo fire';
    74 : Tx := 'Disparo en ~salva';
    75 : Tx := 'Tiro a ~salve';
    76 : Tx := 'Sal~venfeuer';
    80 : Tx := '~Quitter';
    81 : Tx := '~Quit';
    82 : Tx := '~Salir';
    83 : Tx := '~Esci';
    84 : Tx := '~Beenden';
    88 : Tx := '~Effets sonores';
    89 : Tx := 'So~und effects';
    90 : Tx := '~Efectos de sonido';
    91 : Tx := 'Effe~tti sonori';
    92 : Tx := '~Toneffekte';
    96 : Tx := 'A~ide';
    97 : Tx := '~Help';
    98 : Tx := 'A~yuda';
    99 : Tx := 'A~iuto';
    100 : Tx := '~Hilfe';
    104 : Tx := '~R' + Chr(138) + 'gles du jeu';
    105 : Tx := 'Game ~rules';
    106 : Tx := '~Reglas del juego';
    107 : Tx := '~Regole del gioco';
    108 : Tx := 'Spiel~regeln';
    112 : Tx := '~A propos';
    113 : Tx := '~About';
    114 : Tx := '~Acerca de';
    115 : Tx := '~Informazioni';
    116 : Tx := '~' + Chr(154) + 'ber das Spiel';
    120 : Tx := 'Flotte : %';
    121 : Tx := 'Fleet: %';
    122 : Tx := 'Flota: %';
    123 : Tx := 'Flotta: %';
    124 : Tx := 'Flotte: %';
    128 : Tx := 'Votre flotte';
    129 : Tx := 'Your fleet';
    130 : Tx := 'Tu flota';
    131 : Tx := 'La tua flotta';
    132 : Tx := 'Deine Flotte';
    136 : Tx := 'Flotte ennemie';
    137 : Tx := 'Enemy fleet';
    138 : Tx := 'Flota enemiga';
    139 : Tx := 'Flotta nemica';
    140 : Tx := 'Feindliche Flotte';
    144 : Tx := 'Porte-avions';
    145 : Tx := 'Carrier';
    146 : Tx := 'Portaaviones';
    147 : Tx := 'Portaerei';
    148 : Tx := 'Flugzeugtr' + Chr(132) + 'ger';
    152 : Tx := 'Cuirass' + Chr(130);
    153 : Tx := 'Battleship';
    154 : Tx := 'Acorazado';
    155 : Tx := 'Corazzata';
    156 : Tx := 'Schlachtschiff';
    160 : Tx := 'Croiseur';
    161 : Tx := 'Cruiser';
    162 : Tx := 'Crucero';
    163 : Tx := 'Incrociatore';
    164 : Tx := 'Kreuzer';
    168 : Tx := 'Sous-marin';
    169 : Tx := 'Submarine';
    170 : Tx := 'Submarino';
    171 : Tx := 'Sommergibile';
    172 : Tx := 'U-Boot';
    176 : Tx := 'Torpilleur';
    177 : Tx := 'Destroyer';
    178 : Tx := 'Destructor';
    179 : Tx := 'Caccia';
    180 : Tx := 'Zerst' + Chr(148) + 'rer';
    184 : Tx := 'Vous';
    185 : Tx := 'You';
    186 : Tx := 'Usted';
    187 : Tx := 'Tu';
    188 : Tx := 'Du';
    192 : Tx := 'Ordinateur';
    193 : Tx := 'Computer';
    194 : Tx := 'Ordenador';
    195 : Tx := 'Computer';
    196 : Tx := 'Computer';
    200 : Tx := 'Ordinateur %';
    201 : Tx := 'Computer %';
    202 : Tx := 'Ordenador %';
    203 : Tx := 'Computer %';
    204 : Tx := 'Computer %';
    208 : Tx := 'Joueur %';
    209 : Tx := 'Player %';
    210 : Tx := 'Jugador %';
    211 : Tx := 'Giocatore %';
    212 : Tx := 'Spieler %';
    216 : Tx := 'Placez vos navires :';
    217 : Tx := 'Place your ships:';
    218 : Tx := 'Coloque sus barcos:';
    219 : Tx := 'Posiziona le navi:';
    220 : Tx := 'Schiffe aufstellen:';
    224 : Tx := 'cliquez sur votre grille ;';
    225 : Tx := 'click on your grid;';
    226 : Tx := 'clic en su cuadr' + Chr(161) + 'cula;';
    227 : Tx := 'clic sulla tua griglia;';
    228 : Tx := 'eigenes Raster anklicken;';
    232 : Tx := 'bouton 2 ou R : pivoter ;';
    233 : Tx := 'button 2 or R: rotate;';
    234 : Tx := 'bot' + Chr(162) + 'n 2 o R: girar;';
    235 : Tx := 'pulsante 2 o R: ruota;';
    236 : Tx := 'Taste 2 oder R: drehen;';
    240 : Tx := 'clic sur un navire plac' + Chr(130) + ' :';
    241 : Tx := 'click a placed ship:';
    242 : Tx := 'clic en un barco colocado:';
    243 : Tx := 'clic su una nave posata:';
    244 : Tx := 'gesetztes Schiff anklicken:';
    248 : Tx := 'le reprendre.';
    249 : Tx := 'pick it up again.';
    250 : Tx := 'recogerlo.';
    251 : Tx := 'riprenderla.';
    252 : Tx := 'wieder aufnehmen.';
    256 : Tx := 'Placez vos navires : clic sur votre grille, R ou bouton 2 pour pivoter.';
    257 : Tx := 'Place your ships: click your grid, R or button 2 to rotate.';
    258 : Tx := 'Coloque sus barcos: clic en su cuadr' + Chr(161) + 'cula, R o bot' + Chr(162) + 'n 2 para girar.';
    259 : Tx := 'Posiziona le navi: clic sulla griglia, R o pulsante 2 per ruotare.';
    260 : Tx := 'Schiffe setzen: aufs Raster klicken, R oder Taste 2 zum Drehen.';
    264 : Tx := 'Pivoter (R)';
    265 : Tx := 'Rotate (R)';
    266 : Tx := 'Girar (R)';
    267 : Tx := 'Ruota (R)';
    268 : Tx := 'Drehen (R)';
    272 : Tx := 'Au hasard (A)';
    273 : Tx := 'Random (A)';
    274 : Tx := 'Al azar (A)';
    275 : Tx := 'A caso (A)';
    276 : Tx := 'Zuf' + Chr(132) + 'llig (A)';
    280 : Tx := 'Effacer';
    281 : Tx := 'Clear';
    282 : Tx := 'Borrar';
    283 : Tx := 'Cancella';
    284 : Tx := 'L' + Chr(148) + 'schen';
    288 : Tx := 'Terminer';
    289 : Tx := 'Done';
    290 : Tx := 'Listo';
    291 : Tx := 'Fatto';
    292 : Tx := 'Fertig';
    296 : Tx := 'A placer : % (% cases)';
    297 : Tx := 'To place: % (% squares)';
    298 : Tx := 'A colocar: % (% casillas)';
    299 : Tx := 'Da posizionare: % (% caselle)';
    300 : Tx := 'Zu setzen: % (% Felder)';
    304 : Tx := 'Flotte en place : cliquez Terminer (ou Entr' + Chr(130) + 'e).';
    305 : Tx := 'Fleet ready: click Done (or Enter).';
    306 : Tx := 'Flota lista: pulse Listo (o Intro).';
    307 : Tx := 'Flotta pronta: clic su Fatto (o Invio).';
    308 : Tx := 'Flotte bereit: Fertig klicken (oder Eingabe).';
    312 : Tx := 'Le navire ne tient pas ici.';
    313 : Tx := 'The ship does not fit here.';
    314 : Tx := 'El barco no cabe aqu' + Chr(161) + '.';
    315 : Tx := 'La nave non entra qui.';
    316 : Tx := 'Das Schiff passt hier nicht.';
    320 : Tx := '% : tirez sur la grille ennemie (% tir(s)).';
    321 : Tx := '%: fire at the enemy grid (% shot(s)).';
    322 : Tx := '%: dispare a la cuadr' + Chr(161) + 'cula enemiga (% disparo(s)).';
    323 : Tx := '%: spara sulla griglia nemica (% colpo/i).';
    324 : Tx := '%: auf das feindliche Raster schie' + Chr(225) + 'en (% Schuss).';
    328 : Tx := '% vise...';
    329 : Tx := '% is aiming...';
    330 : Tx := '% apunta...';
    331 : Tx := '% mira...';
    332 : Tx := '% zielt...';
    336 : Tx := '% en % : dans l''eau.';
    337 : Tx := '% at %: miss.';
    338 : Tx := '% en %: agua.';
    339 : Tx := '% in %: acqua.';
    340 : Tx := '% auf %: Wasser.';
    344 : Tx := '% en % : touch' + Chr(130) + ' !';
    345 : Tx := '% at %: hit!';
    346 : Tx := '% en %: ' + Chr(173) + 'tocado!';
    347 : Tx := '% in %: colpito!';
    348 : Tx := '% auf %: Treffer!';
    352 : Tx := '% en % : touch' + Chr(130) + '-coul' + Chr(130) + ' (%) !';
    353 : Tx := '% at %: hit and sunk (%)!';
    354 : Tx := '% en %: ' + Chr(173) + 'tocado y hundido (%)!';
    355 : Tx := '% in %: colpito e affondato (%)!';
    356 : Tx := '% auf %: versenkt (%)!';
    360 : Tx := 'Vous avez d' + Chr(130) + 'j' + Chr(133) + ' tir' + Chr(130) + ' sur cette case.';
    361 : Tx := 'You already fired at this square.';
    362 : Tx := 'Ya dispar' + Chr(162) + ' a esta casilla.';
    363 : Tx := 'Hai gi' + Chr(133) + ' sparato su questa casella.';
    364 : Tx := 'Auf dieses Feld wurde schon geschossen.';
    368 : Tx := '% gagne : toute la flotte adverse est coul' + Chr(130) + 'e !';
    369 : Tx := '% wins: the whole enemy fleet is sunk!';
    370 : Tx := '' + Chr(173) + '% gana: toda la flota enemiga est' + Chr(160) + ' hundida!';
    371 : Tx := '% vince: tutta la flotta nemica ' + Chr(138) + ' affondata!';
    372 : Tx := '% gewinnt: die ganze feindliche Flotte ist versenkt!';
    376 : Tx := 'Une nouvelle partie ?';
    377 : Tx := 'A new game?';
    378 : Tx := '' + Chr(168) + 'Una nueva partida?';
    379 : Tx := 'Una nuova partita?';
    380 : Tx := 'Ein neues Spiel?';
    384 : Tx := 'Tirs : %  Touch' + Chr(130) + 's : %';
    385 : Tx := 'Shots: %  Hits: %';
    386 : Tx := 'Disparos: %  Aciertos: %';
    387 : Tx := 'Colpi: %  A segno: %';
    388 : Tx := 'Sch' + Chr(129) + 'sse: %  Treffer: %';
    392 : Tx := '% : ' + Chr(133) + ' vous !';
    393 : Tx := '%: your turn!';
    394 : Tx := '%: ' + Chr(173) + 'le toca!';
    395 : Tx := '%: tocca a te!';
    396 : Tx := '%: du bist dran!';
    400 : Tx := 'L''autre joueur ne regarde pas l''' + Chr(130) + 'cran.';
    401 : Tx := 'The other player looks away.';
    402 : Tx := 'El otro jugador no mira la pantalla.';
    403 : Tx := 'L''altro giocatore non guarda lo schermo.';
    404 : Tx := 'Der andere Spieler schaut weg.';
    408 : Tx := 'Cliquez ou appuyez sur Entr' + Chr(130) + 'e.';
    409 : Tx := 'Click or press Enter.';
    410 : Tx := 'Haga clic o pulse Intro.';
    411 : Tx := 'Fai clic o premi Invio.';
    412 : Tx := 'Klicken oder Eingabe dr' + Chr(129) + 'cken.';
    416 : Tx := '% : placez votre flotte.';
    417 : Tx := '%: place your fleet.';
    418 : Tx := '%: coloque su flota.';
    419 : Tx := '%: posiziona la tua flotta.';
    420 : Tx := '%: stelle deine Flotte auf.';
    424 : Tx := 'coul' + Chr(130);
    425 : Tx := 'sunk';
    426 : Tx := 'hundido';
    427 : Tx := 'affondato';
    428 : Tx := 'versenkt';
    432 : Tx := 'Tir en salve : un tir par navire ' + Chr(133) + ' flot.';
    433 : Tx := 'Salvo fire: one shot per ship afloat.';
    434 : Tx := 'Disparo en salva: un disparo por barco a flote.';
    435 : Tx := 'Tiro a salve: un colpo per nave a galla.';
    436 : Tx := 'Salvenfeuer: ein Schuss pro schwimmendem Schiff.';
    440 : Tx := 'Partie termin' + Chr(130) + 'e : % gagne.  F2 : nouvelle partie.';
    441 : Tx := 'Game over: % wins.  F2: new game.';
    442 : Tx := 'Fin de la partida: % gana.  F2: nueva partida.';
    443 : Tx := 'Partita finita: % vince.  F2: nuova partita.';
    444 : Tx := 'Spielende: % gewinnt.  F2: neues Spiel.';
    448 : Tx := 'D' + Chr(130) + 'monstration : l''ordinateur joue les deux flottes.';
    449 : Tx := 'Demonstration: the computer plays both fleets.';
    450 : Tx := 'Demostraci' + Chr(162) + 'n: el ordenador juega con las dos flotas.';
    451 : Tx := 'Dimostrazione: il computer gioca con le due flotte.';
    452 : Tx := 'Vorf' + Chr(129) + 'hrung: der Computer spielt beide Flotten.';
    456 : Tx := 'Pr' + Chr(130) + 'cision : % %';
    457 : Tx := 'Accuracy: % %';
    458 : Tx := 'Precisi' + Chr(162) + 'n: % %';
    459 : Tx := 'Precisione: % %';
    460 : Tx := 'Trefferquote: % %';
    464 : Tx := 'Chaque joueur place en secret sa flotte sur une grille de 10 x 10 : porte-avions (5 cases), cuirass' + Chr(130) + ' (4), croiseur (3), sous-marin (3) et torpilleur (2), ' + Chr(133) + ' l''horizontale ou ' + Chr(133) + ' la verticale, sans chevauchement. ';
    465 : Tx := 'Each player secretly places a fleet on a 10 x 10 grid: aircraft carrier (5 squares), battleship (4), cruiser (3), submarine (3) and destroyer (2), horizontally or vertically, without overlapping. ';
    466 : Tx := 'Cada jugador coloca en secreto su flota en una cuadr' + Chr(161) + 'cula de 10 x 10: portaaviones (5 casillas), acorazado (4), crucero (3), submarino (3) y destructor (2), en horizontal o en vertical, sin superponerse. ';
    467 : Tx := 'Ogni giocatore posiziona in segreto la sua flotta su una griglia di 10 x 10: portaerei (5 caselle), corazzata (4), incrociatore (3), sommergibile (3) e cacciatorpediniere (2), in orizzontale o in verticale, senza sovrapporle. ';
    468 : Tx := 'Jeder Spieler stellt seine Flotte geheim auf einem 10 x 10 Raster auf: Flugzeugtr' + Chr(132) + 'ger (5 Felder), Schlachtschiff (4), Kreuzer (3), U-Boot (3) und Zerst' + Chr(148) + 'rer (2), waagrecht oder senkrecht, ohne ' + Chr(154) + 'berlappung. ';
    472 : Tx := 'Puis chacun tire ' + Chr(133) + ' son tour sur une case de la grille adverse : dans l''eau (point blanc) ou touch' + Chr(130) + ' (feu). Un navire dont toutes les cases sont touch' + Chr(130) + 'es est coul' + Chr(130) + '. Le premier qui coule toute la flotte adverse gagne. ';
    473 : Tx := 'Then the players take turns firing at a square of the enemy grid: miss (white dot) or hit (fire). A ship whose squares are all hit is sunk. The first to sink the whole enemy fleet wins. ';
    474 : Tx := 'Luego cada uno dispara por turnos a una casilla de la cuadr' + Chr(161) + 'cula enemiga: agua (punto blanco) o tocado (fuego). Un barco con todas sus casillas tocadas est' + Chr(160) + ' hundido. Gana el primero que hunde toda la flota enemiga. ';
    475 : Tx := 'Poi ognuno spara a turno su una casella della griglia nemica: acqua (punto bianco) o colpito (fuoco). Una nave con tutte le caselle colpite ' + Chr(138) + ' affondata. Vince chi affonda per primo tutta la flotta nemica. ';
    476 : Tx := 'Dann schie' + Chr(225) + 't jeder abwechselnd auf ein Feld des feindlichen Rasters: Wasser (wei' + Chr(225) + 'er Punkt) oder Treffer (Feuer). Ein Schiff, dessen Felder alle getroffen sind, ist versenkt. Wer zuerst die ganze feindliche Flotte versenkt, gewinnt. ';
    480 : Tx := 'Tir en salve : autant de tirs par tour que de navires encore ' + Chr(133) + ' flot.';
    481 : Tx := 'Salvo fire: as many shots per turn as ships still afloat.';
    482 : Tx := 'Disparo en salva: tantos disparos por turno como barcos a flote.';
    483 : Tx := 'Tiro a salve: tanti colpi per turno quante navi ancora a galla.';
    484 : Tx := 'Salvenfeuer: so viele Sch' + Chr(129) + 'sse pro Zug wie Schiffe noch schwimmen.';
    488 : Tx := 'Souris : cliquer une case. Clavier : fl' + Chr(138) + 'ches, Entr' + Chr(130) + 'e ou Espace (placer ou tirer), R (pivoter), A (placement au hasard), F2 (nouvelle partie), D (d' + Chr(130) + 'monstration), F1 (r' + Chr(138) + 'gles). Manette : voir Aide, Commandes.';
    489 : Tx := 'Mouse: click a square. Keyboard: arrows, Enter or Space (place or fire), R (rotate), A (random placement), F2 (new game), D (demonstration), F1 (rules). Gamepad: see Help, Controls.';
    490 : Tx := 'Rat' + Chr(162) + 'n: clic en una casilla. Teclado: flechas, Intro o Espacio (colocar o disparar), R (girar), A (al azar), F2 (nueva partida), D (demostraci' + Chr(162) + 'n), F1 (reglas). Mando: ver Ayuda, Controles.';
    491 : Tx := 'Mouse: clic su una casella. Tastiera: frecce, Invio o Spazio (posizionare o sparare), R (ruotare), A (a caso), F2 (nuova partita), D (dimostrazione), F1 (regole). Gamepad: vedi Aiuto, Comandi.';
    492 : Tx := 'Maus: ein Feld anklicken. Tastatur: Pfeile, Eingabe oder Leertaste (setzen oder schie' + Chr(225) + 'en), R (drehen), A (zuf' + Chr(132) + 'llig), F2 (neues Spiel), D (Vorf' + Chr(129) + 'hrung), F1 (Regeln). Gamepad: siehe Hilfe, Steuerung.';
    496 : Tx := 'Bataille navale pour OS2-Zero (Presentation Manager) : contre l''ordinateur, ' + Chr(133) + ' deux joueurs ou en d' + Chr(130) + 'monstration, avec sons et manette de jeu ; en cinq langues, selon SET LANGUAGE= de CONFIG.SYS.';
    497 : Tx := 'Battleship for OS2-Zero (Presentation Manager): against the computer, two players or demonstration, with sounds and gamepad; in five languages, from SET LANGUAGE= in CONFIG.SYS.';
    498 : Tx := 'Batalla naval para OS2-Zero (Presentation Manager): contra el ordenador, dos jugadores o demostraci' + Chr(162) + 'n, con sonidos y mando; en cinco idiomas, seg' + Chr(163) + 'n SET LANGUAGE= de CONFIG.SYS.';
    499 : Tx := 'Battaglia navale per OS2-Zero (Presentation Manager): contro il computer, due giocatori o dimostrazione, con suoni e gamepad; in cinque lingue, secondo SET LANGUAGE= di CONFIG.SYS.';
    500 : Tx := 'Schiffe versenken f' + Chr(129) + 'r OS2-Zero (Presentation Manager): gegen den Computer, zu zweit oder als Vorf' + Chr(129) + 'hrung, mit T' + Chr(148) + 'nen und Gamepad; in f' + Chr(129) + 'nf Sprachen, nach SET LANGUAGE= in CONFIG.SYS.';
    504 : Tx := 'Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) + ' par OS2PC.';
    505 : Tx := 'Program written in Pascal and compiled by OS2PC.';
    506 : Tx := 'Programa escrito en Pascal y compilado por OS2PC.';
    507 : Tx := 'Programma scritto in Pascal e compilato da OS2PC.';
    508 : Tx := 'Programm in Pascal geschrieben und mit OS2PC ' + Chr(129) + 'bersetzt.';
    512 : Tx := 'Bataille navale - R' + Chr(138) + 'gles';
    513 : Tx := 'Battleship - Rules';
    514 : Tx := 'Batalla naval - Reglas';
    515 : Tx := 'Battaglia navale - Regole';
    516 : Tx := 'Schiffe versenken - Regeln';
    520 : Tx := 'A propos de la bataille navale';
    521 : Tx := 'About Battleship';
    522 : Tx := 'Acerca de la batalla naval';
    523 : Tx := 'Informazioni sulla battaglia navale';
    524 : Tx := '' + Chr(154) + 'ber Schiffe versenken';
    528 : Tx := 'Ordinateur : %';
    529 : Tx := 'Computer: %';
    530 : Tx := 'Ordenador: %';
    531 : Tx := 'Computer: %';
    532 : Tx := 'Computer: %';
    536 : Tx := 'facile';
    537 : Tx := 'easy';
    538 : Tx := 'f' + Chr(160) + 'cil';
    539 : Tx := 'facile';
    540 : Tx := 'leicht';
    544 : Tx := 'normal';
    545 : Tx := 'normal';
    546 : Tx := 'normal';
    547 : Tx := 'normale';
    548 : Tx := 'normal';
    552 : Tx := '~Manette';
    553 : Tx := 'Game~pad';
    554 : Tx := '~Mando';
    555 : Tx := '~Gamepad';
    556 : Tx := '~Gamepad';
    560 : Tx := '~Utiliser la manette de jeu';
    561 : Tx := '~Use the gamepad';
    562 : Tx := '~Usar el mando';
    563 : Tx := '~Usa il gamepad';
    564 : Tx := 'Gamepad ~benutzen';
    568 : Tx := '~Vibrations';
    569 : Tx := '~Vibration';
    570 : Tx := '~Vibraci' + Chr(162) + 'n';
    571 : Tx := '~Vibrazione';
    572 : Tx := '~Vibration';
    576 : Tx := 'Manette ~%';
    577 : Tx := 'Gamepad ~%';
    578 : Tx := 'Mando ~%';
    579 : Tx := 'Gamepad ~%';
    580 : Tx := 'Gamepad ~%';
    584 : Tx := '' + Chr(144) + 'tat de la ~manette...';
    585 : Tx := 'Gamepad ~status...';
    586 : Tx := '~Estado del mando...';
    587 : Tx := '~Stato del gamepad...';
    588 : Tx := 'Gamepad-~Status...';
    592 : Tx := '~Commandes';
    593 : Tx := '~Controls';
    594 : Tx := '~Controles';
    595 : Tx := '~Comandi';
    596 : Tx := '~Steuerung';
    600 : Tx := 'D' + Chr(130) + 'monstration';
    601 : Tx := 'Demonstration';
    602 : Tx := 'Demostraci' + Chr(162) + 'n';
    603 : Tx := 'Dimostrazione';
    604 : Tx := 'Vorf' + Chr(129) + 'hrung';
    608 : Tx := 'D' + Chr(130) + 'monstration : un clic, une touche ou un bouton l''arr' + Chr(136) + 'te.';
    609 : Tx := 'Demonstration: a click, a key or a button stops it.';
    610 : Tx := 'Demostraci' + Chr(162) + 'n: un clic, una tecla o un bot' + Chr(162) + 'n la detiene.';
    611 : Tx := 'Dimostrazione: un clic, un tasto o un pulsante la ferma.';
    612 : Tx := 'Vorf' + Chr(129) + 'hrung: ein Klick, eine Taste oder ein Knopf beendet sie.';
    616 : Tx := 'Croix : viser ; A : poser ; B : pivoter ; X : au hasard ; Y : effacer.';
    617 : Tx := 'D-pad: aim; A: place; B: rotate; X: random; Y: clear.';
    618 : Tx := 'Cruceta: apuntar; A: colocar; B: girar; X: al azar; Y: borrar.';
    619 : Tx := 'Croce: mirare; A: posare; B: ruotare; X: a caso; Y: cancella.';
    620 : Tx := 'Steuerkreuz: zielen; A: setzen; B: drehen; X: zuf' + Chr(132) + 'llig; Y: l' + Chr(148) + 'schen.';
    624 : Tx := '% : croix pour viser, A pour tirer (% tir(s)).';
    625 : Tx := '%: D-pad to aim, A to fire (% shot(s)).';
    626 : Tx := '%: cruceta para apuntar, A para disparar (% disparo(s)).';
    627 : Tx := '%: croce per mirare, A per sparare (% colpo/i).';
    628 : Tx := '%: Steuerkreuz zielt, A schie' + Chr(225) + 't (% Schuss).';
    632 : Tx := 'Partie termin' + Chr(130) + 'e : % gagne.  A ou Start : nouvelle partie.';
    633 : Tx := 'Game over: % wins.  A or Start: new game.';
    634 : Tx := 'Fin de la partida: % gana.  A o Start: nueva partida.';
    635 : Tx := 'Partita finita: % vince.  A o Start: nuova partita.';
    636 : Tx := 'Spielende: % gewinnt.  A oder Start: neues Spiel.';
    640 : Tx := 'Manette de jeu activ' + Chr(130) + 'e.';
    641 : Tx := 'Gamepad enabled.';
    642 : Tx := 'Mando activado.';
    643 : Tx := 'Gamepad attivato.';
    644 : Tx := 'Gamepad eingeschaltet.';
    648 : Tx := 'Manette de jeu d' + Chr(130) + 'sactiv' + Chr(130) + 'e.';
    649 : Tx := 'Gamepad disabled.';
    650 : Tx := 'Mando desactivado.';
    651 : Tx := 'Gamepad disattivato.';
    652 : Tx := 'Gamepad ausgeschaltet.';
    656 : Tx := 'Manette % choisie.';
    657 : Tx := 'Gamepad % selected.';
    658 : Tx := 'Mando % elegido.';
    659 : Tx := 'Gamepad % scelto.';
    660 : Tx := 'Gamepad % gew' + Chr(132) + 'hlt.';
    664 : Tx := 'Manette % branch' + Chr(130) + 'e%.';
    665 : Tx := 'Gamepad % connected%.';
    666 : Tx := 'Mando % conectado%.';
    667 : Tx := 'Gamepad % collegato%.';
    668 : Tx := 'Gamepad % angeschlossen%.';
    672 : Tx := 'Manette % d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    673 : Tx := 'Gamepad % disconnected.';
    674 : Tx := 'Mando % desconectado.';
    675 : Tx := 'Gamepad % scollegato.';
    676 : Tx := 'Gamepad % getrennt.';
    680 : Tx := '' + Chr(144) + 'tat de la manette';
    681 : Tx := 'Gamepad status';
    682 : Tx := 'Estado del mando';
    683 : Tx := 'Stato del gamepad';
    684 : Tx := 'Gamepad-Status';
    688 : Tx := 'GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue ' + Chr(133) + ' la souris et au clavier.';
    689 : Tx := 'GAMEPAD.DLL was not found: the gamepad cannot be used. The game is played with the mouse and the keyboard.';
    690 : Tx := 'No se encuentra GAMEPAD.DLL: el mando no se puede usar. El juego se juega con el rat' + Chr(162) + 'n y el teclado.';
    691 : Tx := 'GAMEPAD.DLL non trovata: il gamepad non si pu' + Chr(149) + ' usare. Si gioca con il mouse e la tastiera.';
    692 : Tx := 'GAMEPAD.DLL nicht gefunden: das Gamepad ist nicht nutzbar. Gespielt wird mit Maus und Tastatur.';
    696 : Tx := 'GAMEPAD.DLL est charg' + Chr(130) + 'e, mais il lui manque des fonctions (GpOpen, GpPoll ou GpClose).';
    697 : Tx := 'GAMEPAD.DLL is loaded, but functions are missing (GpOpen, GpPoll or GpClose).';
    698 : Tx := 'GAMEPAD.DLL est' + Chr(160) + ' cargada, pero le faltan funciones (GpOpen, GpPoll o GpClose).';
    699 : Tx := 'GAMEPAD.DLL ' + Chr(138) + ' caricata, ma mancano delle funzioni (GpOpen, GpPoll o GpClose).';
    700 : Tx := 'GAMEPAD.DLL ist geladen, aber es fehlen Funktionen (GpOpen, GpPoll oder GpClose).';
    704 : Tx := 'GAMEPAD.DLL est charg' + Chr(130) + 'e, mais GpOpen a ' + Chr(130) + 'chou' + Chr(130) + ' (code %) : pas de contr' + Chr(147) + 'leur USB utilisable.';
    705 : Tx := 'GAMEPAD.DLL is loaded, but GpOpen failed (code %): no usable USB controller.';
    706 : Tx := 'GAMEPAD.DLL est' + Chr(160) + ' cargada, pero GpOpen fall' + Chr(162) + ' (c' + Chr(162) + 'digo %): ning' + Chr(163) + 'n controlador USB utilizable.';
    707 : Tx := 'GAMEPAD.DLL ' + Chr(138) + ' caricata, ma GpOpen non ' + Chr(138) + ' riuscita (codice %): nessun controller USB utilizzabile.';
    708 : Tx := 'GAMEPAD.DLL ist geladen, aber GpOpen schlug fehl (Code %): kein nutzbarer USB-Controller.';
    712 : Tx := 'Manette choisie : %';
    713 : Tx := 'Selected gamepad: %';
    714 : Tx := 'Mando elegido: %';
    715 : Tx := 'Gamepad scelto: %';
    716 : Tx := 'Gew' + Chr(132) + 'hltes Gamepad: %';
    720 : Tx := ' (utilis' + Chr(130) + 'e par le jeu).';
    721 : Tx := ' (used by the game).';
    722 : Tx := ' (usado por el juego).';
    723 : Tx := ' (usato dal gioco).';
    724 : Tx := ' (vom Spiel benutzt).';
    728 : Tx := ' (le jeu ne l''utilise pas : menu Manette).';
    729 : Tx := ' (not used by the game: Gamepad menu).';
    730 : Tx := ' (el juego no lo usa: men' + Chr(163) + ' Mando).';
    731 : Tx := ' (il gioco non lo usa: menu Gamepad).';
    732 : Tx := ' (vom Spiel nicht benutzt: Men' + Chr(129) + ' Gamepad).';
    736 : Tx := 'Connexion : branch' + Chr(130) + 'e et pr' + Chr(136) + 'te (% rapports re' + Chr(135) + 'us).';
    737 : Tx := 'Connection: connected and ready (% reports received).';
    738 : Tx := 'Conexi' + Chr(162) + 'n: conectado y listo (% informes recibidos).';
    739 : Tx := 'Connessione: collegato e pronto (% rapporti ricevuti).';
    740 : Tx := 'Verbindung: angeschlossen und bereit (% Berichte empfangen).';
    744 : Tx := 'Connexion : d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    745 : Tx := 'Connection: disconnected.';
    746 : Tx := 'Conexi' + Chr(162) + 'n: desconectado.';
    747 : Tx := 'Connessione: scollegato.';
    748 : Tx := 'Verbindung: getrennt.';
    752 : Tx := 'Connexion : aucune manette % d' + Chr(130) + 'tect' + Chr(130) + 'e.';
    753 : Tx := 'Connection: no gamepad % detected.';
    754 : Tx := 'Conexi' + Chr(162) + 'n: ning' + Chr(163) + 'n mando % detectado.';
    755 : Tx := 'Connessione: nessun gamepad % rilevato.';
    756 : Tx := 'Verbindung: kein Gamepad % erkannt.';
    760 : Tx := 'Nom : %';
    761 : Tx := 'Name: %';
    762 : Tx := 'Nombre: %';
    763 : Tx := 'Nome: %';
    764 : Tx := 'Name: %';
    768 : Tx := 'Fabricant : %';
    769 : Tx := 'Manufacturer: %';
    770 : Tx := 'Fabricante: %';
    771 : Tx := 'Produttore: %';
    772 : Tx := 'Hersteller: %';
    776 : Tx := 'Protocole : %';
    777 : Tx := 'Protocol: %';
    778 : Tx := 'Protocolo: %';
    779 : Tx := 'Protocollo: %';
    780 : Tx := 'Protokoll: %';
    784 : Tx := 'Identifiant USB : %';
    785 : Tx := 'USB identifier: %';
    786 : Tx := 'Identificador USB: %';
    787 : Tx := 'Identificativo USB: %';
    788 : Tx := 'USB-Kennung: %';
    792 : Tx := ' ; vibreur : oui';
    793 : Tx := '; rumble: yes';
    794 : Tx := '; vibrador: s' + Chr(161);
    795 : Tx := '; vibrazione: s' + Chr(141);
    796 : Tx := '; Vibration: ja';
    800 : Tx := ' ; vibreur : non';
    801 : Tx := '; rumble: no';
    802 : Tx := '; vibrador: no';
    803 : Tx := '; vibrazione: no';
    804 : Tx := '; Vibration: nein';
    808 : Tx := 'Contr' + Chr(147) + 'leur : %, port %';
    809 : Tx := 'Controller: %, port %';
    810 : Tx := 'Controlador: %, puerto %';
    811 : Tx := 'Controller: %, porta %';
    812 : Tx := 'Controller: %, Anschluss %';
    816 : Tx := 'Manettes connues : %';
    817 : Tx := 'Known gamepads: %';
    818 : Tx := 'Mandos conocidos: %';
    819 : Tx := 'Gamepad noti: %';
    820 : Tx := 'Bekannte Gamepads: %';
    824 : Tx := ' ; contr' + Chr(147) + 'leurs USB : %';
    825 : Tx := '; USB controllers: %';
    826 : Tx := '; controladores USB: %';
    827 : Tx := '; controller USB: %';
    828 : Tx := '; USB-Controller: %';
    832 : Tx := 'Souris : cliquer une case (placer un navire, le reprendre, tirer) ; bouton 2 : pivoter ; boutons du panneau de placement (Pivoter, Au hasard, Effacer, Terminer).';
    833 : Tx := 'Mouse: click a square (place a ship, pick it up again, fire); button 2: rotate; buttons of the placement panel (Rotate, Random, Clear, Done).';
    834 : Tx := 'Rat' + Chr(162) + 'n: clic en una casilla (colocar un barco, recogerlo, disparar); bot' + Chr(162) + 'n 2: girar; botones del panel de colocaci' + Chr(162) + 'n (Girar, Al azar, Borrar, Listo).';
    835 : Tx := 'Mouse: clic su una casella (posare una nave, riprenderla, sparare); pulsante 2: ruotare; pulsanti del pannello (Ruota, A caso, Cancella, Fatto).';
    836 : Tx := 'Maus: ein Feld anklicken (Schiff setzen, wieder aufnehmen, schie' + Chr(225) + 'en); Taste 2: drehen; Kn' + Chr(148) + 'pfe der Aufstellung (Drehen, Zuf' + Chr(132) + 'llig, L' + Chr(148) + 'schen, Fertig).';
    840 : Tx := 'Clavier : fl' + Chr(138) + 'ches (curseur de case), Entr' + Chr(130) + 'e ou Espace (placer ou tirer), R (pivoter), A (au hasard), F2 (nouvelle partie), D (d' + Chr(130) + 'monstration), F1 (r' + Chr(138) + 'gles).';
    841 : Tx := 'Keyboard: arrows (square cursor), Enter or Space (place or fire), R (rotate), A (random), F2 (new game), D (demonstration), F1 (rules).';
    842 : Tx := 'Teclado: flechas (cursor de casilla), Intro o Espacio (colocar o disparar), R (girar), A (al azar), F2 (nueva partida), D (demostraci' + Chr(162) + 'n), F1 (reglas).';
    843 : Tx := 'Tastiera: frecce (cursore), Invio o Spazio (posare o sparare), R (ruotare), A (a caso), F2 (nuova partita), D (dimostrazione), F1 (regole).';
    844 : Tx := 'Tastatur: Pfeile (Feldcursor), Eingabe oder Leertaste (setzen oder schie' + Chr(225) + 'en), R (drehen), A (zuf' + Chr(132) + 'llig), F2 (neues Spiel), D (Vorf' + Chr(129) + 'hrung), F1 (Regeln).';
    848 : Tx := 'Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix, chapeau ou stick gauche (curseur de case), A (poser le navire, tirer, lever le rideau), B (pivoter), X (au hasard), Y (effacer la flotte), ';
    849 : Tx := 'Gamepad (Gamepad menu, with GAMEPAD.DLL): D-pad, hat or left stick (square cursor), A (place the ship, fire, lift the curtain), B (rotate), X (random), Y (clear the fleet), ';
    850 : Tx := 'Mando (men' + Chr(163) + ' Mando, con GAMEPAD.DLL): cruceta, sombrero o palanca izquierda (cursor), A (colocar el barco, disparar, levantar la cortina), B (girar), X (al azar), Y (borrar la flota), ';
    851 : Tx := 'Gamepad (menu Gamepad, con GAMEPAD.DLL): croce, cappello o levetta sinistra (cursore), A (posare la nave, sparare, alzare il sipario), B (ruotare), X (a caso), Y (cancella la flotta), ';
    852 : Tx := 'Gamepad (Men' + Chr(129) + ' Gamepad, mit GAMEPAD.DLL): Steuerkreuz, Hat oder linker Stick (Cursor), A (Schiff setzen, schie' + Chr(225) + 'en, Vorhang heben), B (drehen), X (zuf' + Chr(132) + 'llig), Y (Flotte l' + Chr(148) + 'schen), ';
    856 : Tx := 'Start (nouvelle partie), Affichage (d' + Chr(130) + 'monstration). En fin de partie, A ou Start recommence.';
    857 : Tx := 'Start (new game), View (demonstration). After a game, A or Start starts again.';
    858 : Tx := 'Start (nueva partida), Vista (demostraci' + Chr(162) + 'n). Al final, A o Start vuelve a empezar.';
    859 : Tx := 'Start (nuova partita), Visualizza (dimostrazione). A fine partita, A o Start ricomincia.';
    860 : Tx := 'Start (neues Spiel), Ansicht (Vorf' + Chr(129) + 'hrung). Nach dem Spiel startet A oder Start neu.';
    864 : Tx := 'D' + Chr(130) + 'monstration (menu Partie ou D) : l''ordinateur joue les deux flottes, un tir toutes les 1,4 s environ ; une autre partie suit la fin. Un clic, une touche, un bouton de la manette ou le menu Partie l''arr' + Chr(136) + 'te.';
    865 : Tx := 'Demonstration (Game menu or D): the computer plays both fleets, one shot about every 1.4 s; another game follows the end. A click, a key, a gamepad button or the Game menu stops it.';
    866 : Tx := 'Demostraci' + Chr(162) + 'n (men' + Chr(163) + ' Partida o D): el ordenador juega con las dos flotas, un disparo cada 1,4 s; otra partida sigue al final. Un clic, una tecla, un bot' + Chr(162) + 'n del mando o el men' + Chr(163) + ' Partida la detiene.';
    867 : Tx := 'Dimostrazione (menu Partita o D): il computer gioca con le due flotte, un colpo ogni 1,4 s circa; segue un''altra partita. Un clic, un tasto, un pulsante del gamepad o il menu Partita la ferma.';
    868 : Tx := 'Vorf' + Chr(129) + 'hrung (Men' + Chr(129) + ' Spiel oder D): der Computer spielt beide Flotten, etwa alle 1,4 s ein Schuss; danach folgt ein neues Spiel. Ein Klick, eine Taste, ein Gamepad-Knopf oder das Men' + Chr(129) + ' Spiel beendet sie.';
    872 : Tx := 'Bataille navale - Commandes';
    873 : Tx := 'Battleship - Controls';
    874 : Tx := 'Batalla naval - Controles';
    875 : Tx := 'Battaglia navale - Comandi';
    876 : Tx := 'Schiffe versenken - Steuerung';
    880 : Tx := 'Sons : tir, plouf dans l''eau, touch' + Chr(130) + ', coul' + Chr(130) + ', navire pos' + Chr(130) + ', victoire et d' + Chr(130) + 'faite (menu Partie, Effets sonores).';
    881 : Tx := 'Sounds: shot, splash, hit, sunk, ship placed, victory and defeat (Game menu, Sound effects).';
    882 : Tx := 'Sonidos: disparo, agua, tocado, hundido, barco colocado, victoria y derrota (men' + Chr(163) + ' Partida, Efectos de sonido).';
    883 : Tx := 'Suoni: colpo, tonfo in acqua, colpito, affondato, nave posata, vittoria e sconfitta (menu Partita, Effetti sonori).';
    884 : Tx := 'T' + Chr(148) + 'ne: Schuss, Platschen, Treffer, versenkt, Schiff gesetzt, Sieg und Niederlage (Men' + Chr(129) + ' Spiel, Toneffekte).';
  End;
End;


{ --- PMWIN.DLL, PMGPI.DLL, VIOCALLS.DLL, DOSCALLS.DLL --- }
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
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Type
  PByte = ^Byte;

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
  Rnd := (Seed Shr 8) Mod N;
End;

Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function DosScanEnv(PName, PVal : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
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

{ ==================================================================== }
{ Sons : fabriques en memoire (8 bits, 11025 Hz), joues par MDM         }
{ (demande 196)                                                         }
{ ==================================================================== }

Var
  SndBuf : Array[0..79999] Of Byte;     { les sons de base, a la suite }
  SndOfs, SndLen : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SoundOn, MdmFn, MixCur, NoiseR, LastSndLen, LastSndPeak, SndCount : LongInt;
  Acc : Array[0..AccMax - 1] Of LongInt; { accumulateur d'un son en fabrication }
  AccLen : LongInt;
  Mix : Array[0..MixMax - 1] Of LongInt; { assemblage d'un tir }
  MixOut : Array[0..2 * MixMax - 1] Of Byte;  { deux tampons joues a tour de role }

{ onde triangulaire : phase sur 16 bits, amplitude Vol }
Function Tri(Ph, Vol : LongInt) : LongInt;
Begin
  Ph := Ph And $FFFF;
  If Ph < 32768 Then Tri := Ph * Vol Div 16384 - Vol
  Else Tri := Vol - (Ph - 32768) * Vol Div 16384;
End;

Procedure AccClear(Ms : LongInt);
Var K : LongInt;
Begin
  AccLen := MinL(SndRate * Ms Div 1000, AccMax);
  For K := 0 To AccLen - 1 Do Acc[K] := 0;
End;

{ ajoute une note (ou un bruit) a l'accumulateur, a AtMs, pendant Ms ;
  frequence de F1 a F2 ; Kind : 0 percussion (decroissance rapide),
  1 note tenue (attaque, puis extinction sur le dernier tiers), 2 bruit
  percussif, 3 grondement (bruit filtre : F1 a F2 = filtre de 1 a 255,
  plus petit = plus grave ; decroissance lente : explosions, canon) }
Procedure AccTone(AtMs, Ms, F1, F2, Vol, Kind : LongInt);
Var K, I, St, Len, F, Ph, V, Env, Rel, Lp, W : LongInt;
Begin
  St := SndRate * AtMs Div 1000; Len := SndRate * Ms Div 1000;
  If Len < 2 Then Exit;
  Ph := 0; Rel := Len * 65 Div 100; Lp := 0;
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
      Env := 255 * (Len - K) Div Len;
      If K < 40 Then Env := Env * K Div 40;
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
      W := ((NoiseR Shr 16) And 255) - 128;
      If Kind = 3 Then
      Begin
        Lp := Lp + (W - Lp) * MaxL(F, 1) Div 256;
        V := Lp * Vol Div 40;
        If V > Vol Then V := Vol;
        If V < -Vol Then V := -Vol;
      End
      Else V := W * Vol Div 128;
    End
    Else V := Tri(Ph, Vol);
    Acc[I] := Acc[I] + V * Env Div 255;
  End;
End;

{ l'accumulateur devient le son N (8 bits non signes) }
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
  NSndBuf := 0; NoiseR := 1966;
  { tir : claquement sec, coup sourd du canon et grondement bref }
  AccClear(380);
  AccTone(0, 25, 0, 0, 80, 2);
  AccTone(0, 150, 150, 55, 95, 0);
  AccTone(0, 360, 70, 20, 110, 3);
  AccBake(SN_SHOT);
  { plouf : la gerbe d'eau (bruit qui retombe) et une bulle qui descend }
  AccClear(650);
  AccTone(0, 110, 950, 260, 75, 0);
  AccTone(10, 600, 0, 0, 55, 2);
  AccTone(20, 520, 160, 90, 45, 3);
  AccTone(300, 35, 1500, 1250, 25, 0);
  AccTone(390, 35, 1800, 1550, 20, 0);
  AccTone(470, 30, 1300, 1150, 18, 0);
  AccBake(SN_SPLASH);
  { touche : explosion (bruit grave qui s'eteint lentement) }
  AccClear(850);
  AccTone(0, 60, 0, 0, 90, 2);
  AccTone(0, 220, 110, 35, 95, 0);
  AccTone(0, 830, 90, 15, 125, 3);
  AccBake(SN_HIT);
  { coule : grosse explosion, la coque qui gemit en sombrant, des bulles }
  AccClear(1400);
  AccTone(0, 70, 0, 0, 95, 2);
  AccTone(0, 260, 100, 30, 100, 0);
  AccTone(0, 900, 80, 12, 125, 3);
  AccTone(350, 650, 210, 70, 55, 1);
  For K := 0 To 6 Do AccTone(800 + K * 80, 45, 260 + K * 45, 620 + K * 70, 38, 0);
  AccBake(SN_SUNK);
  { navire pose : choc metallique (deux notes inharmoniques) }
  AccClear(200);
  AccTone(0, 10, 0, 0, 55, 2);
  AccTone(0, 180, 523, 510, 60, 0);
  AccTone(0, 130, 1245, 1230, 35, 0);
  AccBake(SN_PLACE);
  { pivoter, reprendre : petit clic }
  AccClear(70);
  AccTone(0, 6, 0, 0, 35, 2);
  AccTone(0, 60, 1600, 1400, 50, 0);
  AccBake(SN_TURN);
  { refus : deux notes douces et graves }
  AccClear(270);
  AccTone(0, 115, 233, 233, 55, 1);
  AccTone(125, 140, 196, 196, 55, 1);
  AccBake(SN_DENY);
  { victoire : appel de clairon (sol do mi sol) et accord final }
  AccClear(1300);
  AccTone(0, 150, 392, 392, 70, 1);
  AccTone(160, 150, 523, 523, 70, 1);
  AccTone(320, 150, 659, 659, 70, 1);
  AccTone(480, 780, 784, 784, 60, 1);
  AccTone(480, 780, 523, 523, 30, 1);
  AccTone(480, 780, 659, 659, 30, 1);
  AccBake(SN_WIN);
  { defaite : notes qui descendent lentement (mi do la fa) }
  AccClear(1300);
  AccTone(0, 220, 330, 330, 70, 1);
  AccTone(230, 220, 262, 262, 70, 1);
  AccTone(460, 220, 220, 220, 70, 1);
  AccTone(690, 600, 175, 175, 75, 1);
  AccBake(SN_LOSE);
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

{ son de base N (pose d'un navire, clic, refus) }
Procedure PlaySnd(N : LongInt);
Begin
  Inc(SndCount);
  If (SoundOn = 0) Or (TestMode <> 0) Or (MdmFn = 0) Or (SndLen[N] = 0) Then Exit;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ajoute le son N au tir en assemblage, a l'echantillon At }
Procedure AddSnd(N, At, Tot : LongInt);
Var K : LongInt;
Begin
  For K := 0 To SndLen[N] - 1 Do
    If (At + K >= 0) And (At + K < Tot) Then Mix[At + K] := Mix[At + K] + SndBuf[SndOfs[N] + K] - 128;
End;

{ un tir : coup de canon (WithShot), puis 280 ms plus tard le resultat
  Res (SN_SPLASH, SN_HIT ou SN_SUNK ; -1 : aucun), puis le son After (fin
  de partie ; -1 : aucun). Rend la longueur et laisse le resultat dans le
  tampon MixCur }
Function ComposeShot(WithShot : Boolean; Res, After : LongInt) : LongInt;
Var K, A, B, Tot, V, Base, Pk : LongInt;
Begin
  A := 0; Tot := 0;
  If WithShot Then
  Begin
    A := SndRate * 280 Div 1000;
    Tot := SndLen[SN_SHOT];
  End;
  B := A;
  If Res >= 0 Then
  Begin
    Tot := MaxL(Tot, A + SndLen[Res]);
    B := A + SndLen[Res] - SndRate * 150 Div 1000;
  End;
  If After >= 0 Then Tot := MaxL(Tot, B + SndLen[After]);
  If Tot > MixMax Then Tot := MixMax;
  For K := 0 To Tot - 1 Do Mix[K] := 0;
  If WithShot Then AddSnd(SN_SHOT, 0, Tot);
  If Res >= 0 Then AddSnd(Res, A, Tot);
  If After >= 0 Then AddSnd(After, B, Tot);
  Base := MixCur * MixMax; Pk := 0;
  For K := 0 To Tot - 1 Do
  Begin
    V := Mix[K];
    If V > 127 Then V := 127;
    If V < -127 Then V := -127;
    If Abs(V) > Pk Then Pk := Abs(V);
    MixOut[Base + K] := 128 + V;
  End;
  LastSndLen := Tot; LastSndPeak := Pk;
  ComposeShot := Tot;
End;

Procedure PlayShot(WithShot : Boolean; Res, After : LongInt);
Var L : LongInt;
Begin
  Inc(SndCount);
  If (TestMode = 0) And ((SoundOn = 0) Or (MdmFn = 0)) Then Exit;
  L := ComposeShot(WithShot, Res, After);
  If (TestMode <> 0) Or (L <= 0) Then Exit;
  Dummy := MdmPlay(LongInt(@MixOut[MixCur * MixMax]), L, SndRate, 8, 1);
  MixCur := 1 - MixCur;
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la (demande 196)     }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT, PadRepD, PadRepT : LongInt;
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
  If (PadOk <> 0) And (RumbleT > 0) And (TestMode = 0) Then Dummy := GpCall(FnRumble, PadIdx, 0, 0);
  RumbleT := 0;
End;

{ vibration de T tics (50 ms) ; rien pendant la demonstration }
Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (Mode = 2) Then Exit;
  If TestMode = 0 Then Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T;
End;

Var
  InDlg : LongInt;                               { boite ouverte : la minuterie ne lit pas le reseau }

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

{ remplace le premier % de S par A }
Function Fmt1(S, A : String) : String;
Var K : LongInt;
Begin
  K := Pos('%', S);
  If K > 0 Then Fmt1 := Copy(S, 1, K - 1) + A + Copy(S, K + 1, 255) Else Fmt1 := S;
End;

Function Fmt2(S, A, B : String) : String;
Begin
  Fmt2 := Fmt1(Fmt1(S, A), B);
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

{ langue d'apres le code de SET LANGUAGE= (demande 196 : plus de menu
  Langue). Le code est lu sans les espaces, en majuscules, jusqu'au
  premier caractere qui n'est pas une lettre (FR_CA -> FR). Les cinq
  langues du jeu : FR (ou FRA, FRE), EN (ENG), ES ou SP (SPA, ESP), IT
  (ITA), DE ou GR (GER, DEU). Sans LANGUAGE (code vide), le francais,
  langue par defaut d'OS2-Zero ; une autre langue du systeme (PT, JP,
  RO...) que le jeu n'a pas donne l'anglais. }
Function LangOf(S : String) : LongInt;
Var K : LongInt; C : String;
Begin
  S := UpStr(S);
  C := '';
  K := 1;
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  While (K <= Length(S)) And (S[K] >= 'A') And (S[K] <= 'Z') Do
  Begin
    C := C + S[K];
    Inc(K);
  End;
  If (C = 'FR') Or (C = 'FRA') Or (C = 'FRE') Or (C = '') Then LangOf := 0
  Else If (C = 'ES') Or (C = 'SP') Or (C = 'SPA') Or (C = 'ESP') Then LangOf := 2
  Else If (C = 'IT') Or (C = 'ITA') Then LangOf := 3
  Else If (C = 'DE') Or (C = 'GR') Or (C = 'GER') Or (C = 'DEU') Then LangOf := 4
  Else LangOf := 1;
End;

{ variable LANGUAGE de l'environnement (SET LANGUAGE= de CONFIG.SYS) }
Function EnvLang : String;
Var P, K : LongInt; S : String; Q : ^Byte;
Begin
  EnvLang := '';
  P := 0;
  If DosScanEnv(Z('LANGUAGE'), LongInt(@P)) <> 0 Then Exit;
  If P = 0 Then Exit;
  S := '';
  K := 0;
  Repeat
    Q := Pointer(P + K);
    If Q^ <> 0 Then S := S + Chr(Q^);
    Inc(K);
  Until (Q^ = 0) Or (K > 15);
  EnvLang := S;
End;

Function ShipName(S : LongInt) : String;
Begin
  ShipName := Tx(T_SHIP0 + S);
End;

Function Opp(P : LongInt) : LongInt;
Begin
  Opp := 1 - P;
End;

{ ==================================================================== }
{ Jeu en ligne : GAMENET.DLL (Serveur de jeux, protocole GNP/1)         }
{ ==================================================================== }


Type
  TNetBuf = Array[0..1023] Of Byte;

Var
  NetMod, FnLobby, FnSend, FnNext, FnNInfo, FnResult, FnNClose, FnPeer : LongInt;
  Online, NetGame, NetH, NetSlot, MyP, NetPend, NetPendNo, NetGone : LongInt;
  OppName : String;
  NetBuf : TNetBuf;
  NetInf : Array[0..8] Of LongInt;

{ appel d'une fonction de GAMENET.DLL par son adresse (quatre parametres
  empiles, ESP remis en place apres l'appel) }
Function NetCall(F, P1, P2, P3, P4 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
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
      pop ebx
      mov R,eax
    end;
  NetCall := R;
End;

Function NetProc(S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosQueryProcAddr(NetMod, 0, Z(S), LongInt(@A)) <> 0 Then A := 0;
  NetProc := A;
End;

{ GAMENET.DLL n'est chargee qu'au premier "Jouer en ligne" }
Procedure NetLoad;
Var Fail : Array[0..63] Of Byte;
Begin
  NetMod := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('GAMENET'), LongInt(@NetMod)) <> 0 Then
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
  Dummy := NetCall(FnSend, NetH, 255, LongInt(@NetBuf), N);
End;

{ fin de la partie en ligne : resultat au serveur (0 perdu, 1 gagne,
  2 nul ; -1 : aucun), puis la connexion est fermee }
Procedure NetEnd(Score, Outcome : LongInt);
Begin
  If Online = 0 Then Exit;
  If (FnResult <> 0) And (Outcome >= 0) Then Dummy := NetCall(FnResult, NetH, Score, Outcome, 0);
  Dummy := NetCall(FnNClose, NetH, 0, 0, 0);
  NetH := 0; Online := 0;
End;

{ boite "Jouer en ligne" de GAMENET.DLL ; True quand l'adversaire est la }
Function NetOpen(Id, Title : String) : Boolean;
Var H, K : LongInt; B : Array[0..63] Of Byte;
Begin
  NetOpen := False;
  If Online <> 0 Then Exit;
  If NetMod = 0 Then NetLoad;
  If NetMod = 0 Then
  Begin
    Inc(InDlg);
    Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z('Le jeu en ligne demande GAMENET.DLL et le r' + Chr(130) +
                           'seau TCP/IP (composant R' + Chr(130) + 'seau de l''installation).'),
                           Z2('Jouer en ligne'), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
    Dec(InDlg);
    Exit;
  End;
  Inc(InDlg);
  H := NetCall(FnLobby, Frame, Z(Id), Z2(Title), 2);
  Dec(InDlg);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If H <= 0 Then Exit;
  FillChar(NetInf, SizeOf(NetInf), 0);
  Dummy := NetCall(FnNInfo, H, LongInt(@NetInf), 0, 0);
  NetH := H; Online := 1;
  NetSlot := NetInf[2] And 1;
  NetPend := -1; NetPendNo := 0; NetGone := 0;
  OppName := 'Adversaire';
  If FnPeer <> 0 Then
  Begin
    FillChar(B, SizeOf(B), 0);
    If NetCall(FnPeer, H, 1 - NetSlot, LongInt(@B), 40) > 0 Then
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
  NetOpen := True;
End;


Var
  NetNo, NetReady, NetOppReady, NetWaitShot, NetInShot, NetInNo, NetFinal, NetEndT : LongInt;

{ textes du jeu en ligne (memes langues que Tx) }
Function NTx(N : LongInt) : String;
Begin
  NTx := '';
  Case N * 8 + Lang Of
    8 : NTx := 'En ligne contre % : ' + Chr(133) + ' vous de tirer (grille de droite).';
    9 : NTx := 'Online against %: your turn to fire (right grid).';
    10 : NTx := 'En l' + Chr(161) + 'nea contra %: le toca disparar (cuadr' + Chr(161) + 'cula derecha).';
    11 : NTx := 'In linea contro %: tocca a te sparare (griglia di destra).';
    12 : NTx := 'Online gegen %: du schie' + Chr(225) + 't (rechtes Raster).';
    16 : NTx := 'En ligne : au tour de %...';
    17 : NTx := 'Online: %''s turn...';
    18 : NTx := 'En l' + Chr(161) + 'nea: turno de %...';
    19 : NTx := 'In linea: tocca a %...';
    20 : NTx := 'Online: % ist dran...';
    24 : NTx := 'En attente de % (placement de sa flotte)...';
    25 : NTx := 'Waiting for % (placing the fleet)...';
    26 : NTx := 'Esperando a % (colocando su flota)...';
    27 : NTx := 'In attesa di % (posiziona la flotta)...';
    28 : NTx := 'Warten auf % (stellt die Flotte auf)...';
    32 : NTx := 'Jouer en ~ligne...';
    33 : NTx := 'Play ~online...';
    34 : NTx := 'Jugar en ~l' + Chr(161) + 'nea...';
    35 : NTx := 'Gioca in ~linea...';
    36 : NTx := '~Online spielen...';
    40 : NTx := 'Tir en % : en attente de la r' + Chr(130) + 'ponse...';
    41 : NTx := 'Shot at %: waiting for the answer...';
    42 : NTx := 'Disparo a %: esperando la respuesta...';
    43 : NTx := 'Colpo su %: in attesa della risposta...';
    44 : NTx := 'Schuss auf %: warte auf die Antwort...';
    48 : NTx := 'Abandonner la partie en ligne contre % ? Elle sera perdue.';
    49 : NTx := 'Give up the online game against %? It will be lost.';
    50 : NTx := Chr(168) + 'Abandonar la partida en l' + Chr(161) + 'nea contra %? Se perder' + Chr(160) + '.';
    51 : NTx := 'Abbandonare la partita in linea contro %? Sar' + Chr(133) + ' persa.';
    52 : NTx := 'Online-Spiel gegen % aufgeben? Es gilt als verloren.';
    56 : NTx := 'Victoire en ligne par forfait : %';
    57 : NTx := 'Online win by forfeit: %';
    58 : NTx := 'Victoria en l' + Chr(161) + 'nea por abandono: %';
    59 : NTx := 'Vittoria in linea a tavolino: %';
    60 : NTx := 'Online-Sieg durch Aufgabe: %';
    64 : NTx := '% abandonne la partie.';
    65 : NTx := '% gives up.';
    66 : NTx := '% abandona la partida.';
    67 : NTx := '% abbandona la partita.';
    68 : NTx := '% gibt auf.';
    72 : NTx := '% a quitt' + Chr(130) + ' la partie.';
    73 : NTx := '% left the game.';
    74 : NTx := '% sali' + Chr(162) + ' de la partida.';
    75 : NTx := '% ha lasciato la partita.';
    76 : NTx := '% hat das Spiel verlassen.';
    80 : NTx := 'Connexion au serveur de jeux perdue : partie arr' + Chr(136) + 't' + Chr(130) + 'e.';
    81 : NTx := 'Connection to the game server lost: game stopped.';
    82 : NTx := 'Conexi' + Chr(162) + 'n con el servidor de juegos perdida: partida detenida.';
    83 : NTx := 'Connessione al server di gioco persa: partita interrotta.';
    84 : NTx := 'Verbindung zum Spielserver verloren: Spiel beendet.';
    88 : NTx := 'Paquet incoh' + Chr(130) + 'rent re' + Chr(135) + 'u de % : partie arr' + Chr(136) + 't' + Chr(130) + 'e.';
    89 : NTx := 'Inconsistent packet from %: game stopped.';
    90 : NTx := 'Paquete incoherente de %: partida detenida.';
    91 : NTx := 'Pacchetto incoerente da %: partita interrotta.';
    92 : NTx := 'Ung' + Chr(129) + 'ltiges Paket von %: Spiel beendet.';
    96 : NTx := 'Partie en ligne annul' + Chr(130) + 'e.';
    97 : NTx := 'Online game cancelled.';
    98 : NTx := 'Partida en l' + Chr(161) + 'nea cancelada.';
    99 : NTx := 'Partita in linea annullata.';
    100 : NTx := 'Online-Spiel abgebrochen.';
    104 : NTx := 'Bataille navale en ligne';
    105 : NTx := 'Online Battleship';
    106 : NTx := 'Batalla naval en l' + Chr(161) + 'nea';
    107 : NTx := 'Battaglia navale in linea';
    108 : NTx := 'Schiffe versenken online';
    112 : NTx := 'Victoire en ligne contre % : toute sa flotte est coul' + Chr(130) + 'e !';
    113 : NTx := 'Online win against %: the whole fleet is sunk!';
    114 : NTx := Chr(173) + 'Victoria en l' + Chr(161) + 'nea contra %: toda su flota est' + Chr(160) + ' hundida!';
    115 : NTx := 'Vittoria in linea contro %: tutta la flotta ' + Chr(138) + ' affondata!';
    116 : NTx := 'Online-Sieg gegen %: die ganze Flotte ist versenkt!';
    120 : NTx := 'D' + Chr(130) + 'faite en ligne : % a coul' + Chr(130) + ' toute votre flotte.';
    121 : NTx := 'Online defeat: % sank your whole fleet.';
    122 : NTx := 'Derrota en l' + Chr(161) + 'nea: % hundi' + Chr(162) + ' toda su flota.';
    123 : NTx := 'Sconfitta in linea: % ha affondato tutta la tua flotta.';
    124 : NTx := 'Online-Niederlage: % hat deine ganze Flotte versenkt.';
    128 : NTx := 'La flotte d' + Chr(130) + 'voil' + Chr(130) + 'e par % ne correspond pas ' + Chr(133) + ' ses r' + Chr(130) + 'ponses !';
    129 : NTx := 'The fleet revealed by % does not match the answers!';
    130 : NTx := Chr(173) + 'La flota revelada por % no corresponde a sus respuestas!';
    131 : NTx := 'La flotta svelata da % non corrisponde alle risposte!';
    132 : NTx := 'Die von % gezeigte Flotte passt nicht zu den Antworten!';
    136 : NTx := 'Pas de d' + Chr(130) + 'monstration dans une partie en ligne.';
    137 : NTx := 'No demonstration in an online game.';
    138 : NTx := 'Sin demostraci' + Chr(162) + 'n en una partida en l' + Chr(161) + 'nea.';
    139 : NTx := 'Nessuna dimostrazione in una partita in linea.';
    140 : NTx := 'Keine Vorf' + Chr(129) + 'hrung im Online-Spiel.';
  End;
End;

Function PName(P : LongInt) : String;
Begin
  If NetGame <> 0 Then
  Begin
    If P = 0 Then PName := Tx(T_YOU) Else PName := OppName;
  End
  Else If Mode = 0 Then
  Begin
    If P = 0 Then PName := Tx(T_YOU) Else PName := Tx(T_COMPUTER);
  End
  Else If Mode = 1 Then PName := Fmt1(Tx(T_PLAYERN), IStr(P + 1))
  Else PName := Fmt1(Tx(T_COMPUTERN), IStr(P + 1));
End;

Function SqName(C : LongInt) : String;
Begin
  SqName := Chr(65 + C Mod 10) + IStr(C Div 10 + 1);
End;

{ ==================================================================== }
{ Flottes                                                               }
{ ==================================================================== }

{ case K du navire place en C dans la direction D }
Function ShipCell(C, D, K : LongInt) : LongInt;
Begin
  If D = 0 Then ShipCell := C + K Else ShipCell := C + 10 * K;
End;

Function CanPlace(P, S, C, D : LongInt) : Boolean;
Var K, Q : LongInt;
Begin
  CanPlace := False;
  If (C < 0) Or (C > 99) Then Exit;
  If (D = 0) And (C Mod 10 + SLen[S] > 10) Then Exit;
  If (D = 1) And (C Div 10 + SLen[S] > 10) Then Exit;
  For K := 0 To SLen[S] - 1 Do
  Begin
    Q := ShipCell(C, D, K);
    If (Own[P * 100 + Q] <> 0) And (Own[P * 100 + Q] <> S + 1) Then Exit;
  End;
  CanPlace := True;
End;

Procedure Unplace(P, S : LongInt);
Var K : LongInt;
Begin
  If SPos[P * NShip + S] < 0 Then Exit;
  For K := 0 To SLen[S] - 1 Do Own[P * 100 + ShipCell(SPos[P * NShip + S], SDir[P * NShip + S], K)] := 0;
  SPos[P * NShip + S] := -1;
End;

Procedure Place(P, S, C, D : LongInt);
Var K : LongInt;
Begin
  Unplace(P, S);
  SPos[P * NShip + S] := C; SDir[P * NShip + S] := D;
  For K := 0 To SLen[S] - 1 Do Own[P * 100 + ShipCell(C, D, K)] := S + 1;
End;

Procedure ClearFleet(P : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 99 Do Own[P * 100 + K] := 0;
  For K := 0 To NShip - 1 Do
  Begin
    SPos[P * NShip + K] := -1; SDir[P * NShip + K] := 0; SHits[P * NShip + K] := 0;
  End;
End;

Procedure RandomFleet(P : LongInt);
Var S, C, D : LongInt;
Begin
  ClearFleet(P);
  For S := 0 To NShip - 1 Do
  Begin
    Repeat
      C := Rnd(100); D := Rnd(2);
    Until CanPlace(P, S, C, D);
    Place(P, S, C, D);
  End;
End;

Function NextUnplaced(P : LongInt) : LongInt;
Var S : LongInt;
Begin
  NextUnplaced := -1;
  For S := NShip - 1 DownTo 0 Do If SPos[P * NShip + S] < 0 Then NextUnplaced := S;
End;

Function Sunk(P, S : LongInt) : Boolean;
Begin
  Sunk := SHits[P * NShip + S] >= SLen[S];
End;

Function Afloat(P : LongInt) : LongInt;
Var S, N : LongInt;
Begin
  N := 0;
  For S := 0 To NShip - 1 Do If Not Sunk(P, S) Then Inc(N);
  Afloat := N;
End;

{ ==================================================================== }
{ Ordinateur : ou tirer sur la flotte de Q                              }
{ ==================================================================== }

{ case connue comme faisant partie d'un navire coule }
Function SunkCell(Q, C : LongInt) : Boolean;
Begin
  SunkCell := (Shot[Q * 100 + C] = 2) And (Own[Q * 100 + C] > 0) And Sunk(Q, Own[Q * 100 + C] - 1);
End;

Function CpuTarget(Q : LongInt) : LongInt;
Var S, C, D, K, H, Bad, Q2, W, Best, N, Any, Pick : LongInt; HasOpen : Boolean;
Begin
  For C := 0 To 99 Do Weight[C] := 0;
  { touches pas encore coules ? }
  HasOpen := False;
  For C := 0 To 99 Do
    If (Shot[Q * 100 + C] = 2) And Not SunkCell(Q, C) Then HasOpen := True;
  If Level = 0 Then
  Begin
    { facile : autour des coups au but, sinon au hasard }
    If HasOpen Then
      For C := 0 To 99 Do
        If (Shot[Q * 100 + C] = 2) And Not SunkCell(Q, C) Then
        Begin
          If (C Mod 10 > 0) And (Shot[Q * 100 + C - 1] = 0) Then Weight[C - 1] := 1;
          If (C Mod 10 < 9) And (Shot[Q * 100 + C + 1] = 0) Then Weight[C + 1] := 1;
          If (C >= 10) And (Shot[Q * 100 + C - 10] = 0) Then Weight[C - 10] := 1;
          If (C < 90) And (Shot[Q * 100 + C + 10] = 0) Then Weight[C + 10] := 1;
        End;
  End
  Else
  Begin
    { normal : densite des positions possibles des navires restants ;
      celles qui passent par des touches comptent beaucoup plus }
    For S := 0 To NShip - 1 Do
      If Not Sunk(Q, S) Then
        For D := 0 To 1 Do
          For C := 0 To 99 Do
            If ((D = 0) And (C Mod 10 + SLen[S] <= 10)) Or ((D = 1) And (C Div 10 + SLen[S] <= 10)) Then
            Begin
              H := 0; Bad := 0;
              For K := 0 To SLen[S] - 1 Do
              Begin
                Q2 := ShipCell(C, D, K);
                If (Shot[Q * 100 + Q2] = 1) Or SunkCell(Q, Q2) Then Bad := 1
                Else If Shot[Q * 100 + Q2] = 2 Then Inc(H);
              End;
              If (Bad = 0) And ((H > 0) Or Not HasOpen) Then
              Begin
                W := 1 + H * 40;
                For K := 0 To SLen[S] - 1 Do
                Begin
                  Q2 := ShipCell(C, D, K);
                  If Shot[Q * 100 + Q2] = 0 Then Weight[Q2] := Weight[Q2] + W;
                End;
              End;
            End;
  End;
  Best := 0;
  For C := 0 To 99 Do If (Shot[Q * 100 + C] = 0) And (Weight[C] > Best) Then Best := Weight[C];
  { au hasard parmi les meilleures cases (ou parmi les cases libres) }
  N := 0;
  For C := 0 To 99 Do
    If (Shot[Q * 100 + C] = 0) And ((Best = 0) Or (Weight[C] = Best)) Then Inc(N);
  Any := -1;
  If N > 0 Then
  Begin
    Pick := Rnd(N);
    For C := 0 To 99 Do
      If (Shot[Q * 100 + C] = 0) And ((Best = 0) Or (Weight[C] = Best)) Then
      Begin
        If Pick = 0 Then Any := C;
        Dec(Pick);
      End;
  End;
  CpuTarget := Any;
End;


{ messages de plus de 255 caracteres (limite des chaines) : texte cumule
  dans LBuf par LAdd, puis affiche par LMsgBox }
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
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;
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

{ disque plein de rayon R centre en (X, Y) }
Procedure Disc(X, Y, R, C : LongInt);
Var Dy, W, Rr : LongInt;
Begin
  Rr := R * R + R;
  For Dy := -R To R Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) + Dy * Dy <= Rr Do Inc(W);
    FBar(X - W, Y + Dy, X + W, Y + Dy, C);
  End;
End;

{ ==================================================================== }
{ Dessin (Y vers le bas)                                                }
{ ==================================================================== }

Var
  Pending : LongInt;                { fin de tour en attente (on voit d'abord le resultat) }

{ joueur dont la flotte est a gauche }
Function ViewP : LongInt;
Begin
  If Mode = 1 Then
  Begin
    If Phase = 0 Then ViewP := Placer Else ViewP := Turn;
  End
  Else ViewP := 0;
End;

Function Placing : Boolean;
Begin
  Placing := (Phase = 0) And (Kind[Placer] = 0) And (Curtain = 0) And ((NetGame = 0) Or (NetReady = 0));
End;

Function HumanFires : Boolean;
Begin
  HumanFires := (Phase = 1) And (Over = 0) And (Curtain = 0) And (Pending = 0) And (Kind[Turn] = 0) And (Wait = 0) And
                ((NetGame = 0) Or ((Online <> 0) And (NetWaitShot < 0)));
End;

Procedure Button(X, Y, W, H : LongInt; S : String; On : Boolean);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  If On Then OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY)
  Else OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_DARKGRAY, CLR_PALEGRAY);
End;

{ ---- navires vus de dessus (grille) : chaque type a sa silhouette ----
  repere du navire : A le long (0 a la poupe, la proue au bout), B en
  travers ; horizontal : proue a droite, vertical : proue en bas }
Var
  ShX1, ShY1, ShD : LongInt;

Procedure TB(A1, B1, A2, B2, Col : LongInt);
Begin
  If ShD = 0 Then FBar(ShX1 + A1, ShY1 + B1, ShX1 + A2, ShY1 + B2, Col)
  Else FBar(ShX1 + B1, ShY1 + A1, ShX1 + B2, ShY1 + A2, Col);
End;

Procedure TDisc(A, B, R, Col : LongInt);
Begin
  If ShD = 0 Then Disc(ShX1 + A, ShY1 + B, R, Col) Else Disc(ShX1 + B, ShY1 + A, R, Col);
End;

{ coque : demi-largeur Hw, proue effilee sur Bow points, poupe sur Stern }
Procedure Hull(Lp, Wd, Hw, Bow, Stern, Col, Edge0 : LongInt);
Var A, H, C : LongInt;
Begin
  C := Wd Div 2;
  For A := 0 To Lp - 1 Do
  Begin
    H := Hw;
    If (Bow > 0) And (A > Lp - 1 - Bow) Then H := Hw * (Lp - A) Div (Bow + 1);
    If (Stern > 0) And (A < Stern) Then H := Hw * (A + 1 + Stern) Div (2 * Stern + 1);
    If H < 1 Then H := 1;
    TB(A, C - H, A, C + H - 1, Edge0);
    If H > 1 Then TB(A, C - H + 1, A, C + H - 2, Col);
  End;
End;

{ navire S (type) de premiere case C, direction D ; Dark : coule }
Procedure DrawShip(X0, C, D, S : LongInt; Dark : Boolean; Bg : LongInt);
Var Lp, Wd, Cn, K, Hc, Dk, Lt : LongInt;
Begin
  ShX1 := X0 + (C Mod 10) * Cs + 3; ShY1 := GY + (C Div 10) * Cs + 3; ShD := D;
  Lp := SLen[S] * Cs - 6; Wd := Cs - 6; Cn := Wd Div 2;
  If Dark Then
  Begin
    Hc := CLR_DARKGRAY; Dk := CLR_BLACK; Lt := CLR_DARKGRAY;
  End
  Else
  Begin
    Hc := CLR_PALEGRAY; Dk := CLR_DARKGRAY; Lt := CLR_WHITE;
  End;
  Case S Of
    0 :
      Begin
        { porte-avions : pont d'envol large, piste, ilot sur le cote }
        Hull(Lp, Wd, Cn, 4, 0, Dk, CLR_BLACK);
        TB(2, 2, Lp - 4, Wd - 3, Dk);
        K := 6;
        While K < Lp - 8 Do
        Begin
          TB(K, Cn - 1, K + 3, Cn - 1, Lt);
          K := K + 7;
        End;
        TB(Lp * 6 Div 10, Wd - 6, Lp * 6 Div 10 + 10, Wd - 2, Hc);
        TB(Lp * 6 Div 10, Wd - 6, Lp * 6 Div 10 + 10, Wd - 6, Lt);
        TB(Lp * 6 Div 10 + 4, Wd - 5, Lp * 6 Div 10 + 6, Wd - 3, CLR_BLACK);
      End;
    1 :
      Begin
        { cuirasse : trois tourelles, superstructure }
        Hull(Lp, Wd, 7, 14, 3, Hc, CLR_BLACK);
        TB(Lp * 4 Div 10, Cn - 3, Lp * 6 Div 10, Cn + 2, Lt);
        TB(Lp * 4 Div 10 + 3, Cn - 2, Lp * 6 Div 10 - 3, Cn + 1, Dk);
        For K := 0 To 2 Do
        Begin
          Case K Of
            0 : Hc := Lp * 15 Div 100;
            1 : Hc := Lp * 70 Div 100;
          Else
            Hc := Lp * 82 Div 100;
          End;
          TDisc(Hc, Cn, 3, Dk);
          If K = 0 Then TB(Hc - 7, Cn - 1, Hc, Cn, Dk) Else TB(Hc, Cn - 1, Hc + 7, Cn, Dk);
        End;
      End;
    2 :
      Begin
        { croiseur : deux tourelles, cheminee }
        Hull(Lp, Wd, 6, 12, 3, Hc, CLR_BLACK);
        TB(Lp * 38 Div 100, Cn - 2, Lp * 60 Div 100, Cn + 1, Lt);
        TDisc(Lp * 48 Div 100, Cn, 2, CLR_BLACK);
        TDisc(Lp * 20 Div 100, Cn, 3, Dk);
        TB(Lp * 20 Div 100 - 6, Cn - 1, Lp * 20 Div 100, Cn - 1, Dk);
        TDisc(Lp * 78 Div 100, Cn, 3, Dk);
        TB(Lp * 78 Div 100, Cn - 1, Lp * 78 Div 100 + 6, Cn - 1, Dk);
      End;
    3 :
      Begin
        { sous-marin : coque etroite et sombre, arrondie aux deux bouts, kiosque }
        Hull(Lp, Wd, 5, 10, 8, Dk, CLR_BLACK);
        TB(Lp * 4 Div 10, Cn - 2, Lp * 52 Div 100, Cn + 1, CLR_BLACK);
        TB(Lp * 4 Div 10 + 1, Cn - 1, Lp * 52 Div 100 - 1, Cn, Hc);
        TB(4, Cn - 1, Lp * 4 Div 10 - 2, Cn - 1, CLR_BLACK);
      End;
  Else
    Begin
      { torpilleur : coque fine, une tourelle, cheminee }
      Hull(Lp, Wd, 5, 12, 2, Hc, CLR_BLACK);
      TB(Lp * 45 Div 100, Cn - 2, Lp * 62 Div 100, Cn + 1, Lt);
      TDisc(Lp * 35 Div 100, Cn, 2, CLR_BLACK);
      TDisc(Lp * 78 Div 100, Cn, 2, Dk);
      TB(Lp * 78 Div 100, Cn - 1, Lp * 78 Div 100 + 5, Cn - 1, Dk);
    End;
  End;
End;

{ ---- navires de profil (comme sur un ecran de placement) : ligne de
  flottaison en Yw, longueur W, hauteur H, de la poupe (gauche) a la
  proue (droite) ---- }
Procedure SB(X1, Y1, X2, Y2, Col : LongInt);
Begin
  If X2 < X1 Then Begin X2 := X2 + X1; X1 := X2 - X1; X2 := X2 - X1; End;
  If Y2 < Y1 Then Begin Y2 := Y2 + Y1; Y1 := Y2 - Y1; Y2 := Y2 - Y1; End;
  FBar(X1, Y1, X2, Y2, Col);
End;

Procedure SideShip(X, Yw, W, H, S : LongInt; Dark : Boolean);
Var Hb, K, X1, X2, Hc, Lt, Dk, Top : LongInt;
Begin
  If Dark Then
  Begin
    Hc := CLR_DARKGRAY; Lt := CLR_DARKGRAY; Dk := CLR_BLACK;
  End
  Else
  Begin
    Hc := CLR_PALEGRAY; Lt := CLR_WHITE; Dk := CLR_DARKGRAY;
  End;
  If S = 3 Then Hb := H * 2 Div 10 Else Hb := H * 35 Div 100;
  If Hb < 2 Then Hb := 2;
  Top := Yw - Hb;
  { coque : la proue avance au-dessus de l'eau, la poupe est arrondie }
  For K := 0 To Hb Do
  Begin
    X1 := X + K * (W Div 30) Div Hb + 1;
    X2 := X + W - 1 - K * (W Div 10) Div Hb;
    If S = 3 Then
    Begin
      X1 := X + Abs(2 * K - Hb) * (W Div 16) Div (Hb + 1);
      X2 := X + W - 1 - Abs(2 * K - Hb) * (W Div 10) Div (Hb + 1);
    End;
    If K = 0 Then SB(X1, Top + K, X2, Top + K, Lt) Else SB(X1, Top + K, X2, Top + K, Hc);
  End;
  SB(X + W Div 30, Yw, X + W - W Div 10, Yw, Dk);
  Case S Of
    0 :
      Begin
        { pont d'envol et ilot }
        SB(X - 2, Top - H Div 10, X + W + 2, Top - 1, Lt);
        SB(X - 2, Top - 1, X + W + 2, Top - 1, Dk);
        SB(X + W * 62 Div 100, Top - H * 45 Div 100, X + W * 72 Div 100, Top - H Div 10, Hc);
        SB(X + W * 62 Div 100, Top - H * 45 Div 100, X + W * 72 Div 100, Top - H * 45 Div 100, Lt);
        SB(X + W * 67 Div 100, Top - H * 65 Div 100, X + W * 67 Div 100, Top - H * 45 Div 100, Dk);
      End;
    1 :
      Begin
        { superstructure en gradins, mat, trois tourelles avec leurs canons }
        SB(X + W * 38 Div 100, Top - H * 28 Div 100, X + W * 62 Div 100, Top - 1, Hc);
        SB(X + W * 44 Div 100, Top - H * 50 Div 100, X + W * 56 Div 100, Top - H * 28 Div 100, Hc);
        SB(X + W * 44 Div 100, Top - H * 50 Div 100, X + W * 56 Div 100, Top - H * 50 Div 100, Lt);
        SB(X + W * 50 Div 100, Top - H * 80 Div 100, X + W * 50 Div 100, Top - H * 50 Div 100, Dk);
        SB(X + W * 14 Div 100, Top - H * 14 Div 100, X + W * 22 Div 100, Top - 1, Hc);
        SB(X + W * 6 Div 100, Top - H * 10 Div 100, X + W * 14 Div 100, Top - H * 10 Div 100, Dk);
        SB(X + W * 68 Div 100, Top - H * 14 Div 100, X + W * 76 Div 100, Top - 1, Hc);
        SB(X + W * 76 Div 100, Top - H * 10 Div 100, X + W * 84 Div 100, Top - H * 10 Div 100, Dk);
        SB(X + W * 78 Div 100, Top - H * 18 Div 100, X + W * 85 Div 100, Top - H * 14 Div 100 - 1, Hc);
        SB(X + W * 85 Div 100, Top - H * 16 Div 100, X + W * 92 Div 100, Top - H * 16 Div 100, Dk);
      End;
    2 :
      Begin
        { superstructure, cheminee, deux tourelles }
        SB(X + W * 36 Div 100, Top - H * 30 Div 100, X + W * 60 Div 100, Top - 1, Hc);
        SB(X + W * 36 Div 100, Top - H * 30 Div 100, X + W * 60 Div 100, Top - H * 30 Div 100, Lt);
        SB(X + W * 44 Div 100, Top - H * 50 Div 100, X + W * 50 Div 100, Top - H * 30 Div 100, Dk);
        SB(X + W * 56 Div 100, Top - H * 70 Div 100, X + W * 56 Div 100, Top - H * 30 Div 100, Dk);
        SB(X + W * 16 Div 100, Top - H * 13 Div 100, X + W * 24 Div 100, Top - 1, Hc);
        SB(X + W * 8 Div 100, Top - H * 9 Div 100, X + W * 16 Div 100, Top - H * 9 Div 100, Dk);
        SB(X + W * 70 Div 100, Top - H * 13 Div 100, X + W * 78 Div 100, Top - 1, Hc);
        SB(X + W * 78 Div 100, Top - H * 9 Div 100, X + W * 87 Div 100, Top - H * 9 Div 100, Dk);
      End;
    3 :
      Begin
        { kiosque et periscope }
        SB(X + W * 40 Div 100, Top - H * 40 Div 100, X + W * 54 Div 100, Top, Hc);
        SB(X + W * 40 Div 100, Top - H * 40 Div 100, X + W * 54 Div 100, Top - H * 40 Div 100, Lt);
        SB(X + W * 47 Div 100, Top - H * 65 Div 100, X + W * 47 Div 100, Top - H * 40 Div 100, Dk);
        SB(X + W * 47 Div 100, Top - H * 65 Div 100, X + W * 50 Div 100, Top - H * 65 Div 100, Dk);
      End;
  Else
    Begin
      { torpilleur : passerelle, cheminee, une tourelle avant }
      SB(X + W * 52 Div 100, Top - H * 30 Div 100, X + W * 66 Div 100, Top - 1, Hc);
      SB(X + W * 52 Div 100, Top - H * 30 Div 100, X + W * 66 Div 100, Top - H * 30 Div 100, Lt);
      SB(X + W * 38 Div 100, Top - H * 40 Div 100, X + W * 45 Div 100, Top - 1, Dk);
      SB(X + W * 60 Div 100, Top - H * 60 Div 100, X + W * 60 Div 100, Top - H * 30 Div 100, Dk);
      SB(X + W * 74 Div 100, Top - H * 12 Div 100, X + W * 80 Div 100, Top - 1, Hc);
      SB(X + W * 80 Div 100, Top - H * 9 Div 100, X + W * 87 Div 100, Top - H * 9 Div 100, Dk);
    End;
  End;
End;

Procedure CellXY(X0, C : LongInt; Var X, Y : LongInt);
Begin
  X := X0 + (C Mod 10) * Cs + Cs Div 2; Y := GY + (C Div 10) * Cs + Cs Div 2;
End;

Procedure Frame2(X0, C, Col : LongInt);
Var X, Y : LongInt;
Begin
  X := X0 + (C Mod 10) * Cs; Y := GY + (C Div 10) * Cs;
  Edge(X, Y, X + Cs - 1, Y + Cs - 1, Col, Col);
  Edge(X + 1, Y + 1, X + Cs - 2, Y + Cs - 2, Col, Col);
End;

{ grille de la flotte de P (Ships : navires visibles) }
Procedure DrawGrid(X0, P : LongInt; Ships, Target : Boolean);
Var K, S, X, Y, C, Q : LongInt; Ok : Boolean;
Begin
  FBar(X0 - 2, GY - 2, X0 + GW + 1, GY + GW + 1, CLR_PALEGRAY);
  Edge(X0 - 2, GY - 2, X0 + GW + 1, GY + GW + 1, CLR_DARKGRAY, CLR_WHITE);
  FBar(X0, GY, X0 + GW - 1, GY + GW - 1, CLR_DARKBLUE);
  For K := 1 To 9 Do
  Begin
    FBar(X0 + K * Cs, GY, X0 + K * Cs, GY + GW - 1, CLR_BLUE);
    FBar(X0, GY + K * Cs, X0 + GW - 1, GY + K * Cs, CLR_BLUE);
  End;
  For K := 0 To 9 Do
  Begin
    OutTxt(X0 + K * Cs + Cs Div 2 - 4, GY - 18, Chr(65 + K), CLR_BLACK, CLR_PALEGRAY);
    If K = 9 Then OutTxt(X0 - 22, GY + K * Cs + 4, '10', CLR_BLACK, CLR_PALEGRAY)
    Else OutTxt(X0 - 14, GY + K * Cs + 4, IStr(K + 1), CLR_BLACK, CLR_PALEGRAY);
  End;
  For S := 0 To NShip - 1 Do
    If SPos[P * NShip + S] >= 0 Then
      If Ships Or Sunk(P, S) Then
        DrawShip(X0, SPos[P * NShip + S], SDir[P * NShip + S], S, Sunk(P, S) And Not Ships, CLR_DARKBLUE);
  For C := 0 To 99 Do
  Begin
    CellXY(X0, C, X, Y);
    If Shot[P * 100 + C] = 1 Then
    Begin
      Disc(X, Y, 4, CLR_WHITE);
      Disc(X, Y, 2, CLR_CYAN);
    End
    Else If Shot[P * 100 + C] = 2 Then
    Begin
      Disc(X, Y, 7, CLR_RED);
      Disc(X, Y - 1, 4, CLR_YELLOW);
      Disc(X, Y - 2, 2, CLR_WHITE);
    End;
  End;
  If (LastShot[P] >= 0) And (Phase = 1) Then Frame2(X0, LastShot[P], CLR_YELLOW);
  { navire a placer (fantome) }
  If Placing And Not Target And (CurShip >= 0) And (Hover >= 0) Then
  Begin
    Ok := CanPlace(P, CurShip, Hover, PDir);
    For K := 0 To SLen[CurShip] - 1 Do
    Begin
      Q := ShipCell(Hover, PDir, K);
      If (PDir = 0) And (Q Div 10 <> Hover Div 10) Then Q := -1;
      If Q > 99 Then Q := -1;
      If Q >= 0 Then
      Begin
        If Ok Then Frame2(X0, Q, CLR_GREEN) Else Frame2(X0, Q, CLR_RED);
      End;
    End;
  End;
  { curseur du clavier }
  If ((Target And HumanFires) Or (Not Target And Placing)) And (Cur >= 0) Then
  Begin
    X := X0 + (Cur Mod 10) * Cs; Y := GY + (Cur Div 10) * Cs;
    Edge(X + 2, Y + 2, X + Cs - 3, Y + Cs - 3, CLR_PINK, CLR_PINK);
  End;
End;

{ liste des navires de P sous sa grille }
Procedure DrawPanel(X0, P : LongInt; Mine : Boolean);
Var S, K, Y, Col, W : LongInt; T : String;
Begin
  FBar(X0 - 30, PanY, X0 + GW + 1, PanY + 114, CLR_PALEGRAY);
  If Mine And (Mode = 0) Then T := Tx(T_YOURFLEET)
  Else If Mine Or (Mode <> 0) Or (NetGame <> 0) Then T := Fmt1(Tx(T_FLEETOF), PName(P))
  Else T := Tx(T_ENEMYFLEET);
  OutTxt(X0, PanY, T, CLR_DARKBLUE, CLR_PALEGRAY);
  FBar(X0, PanY + 17, X0 + Length(T) * 8, PanY + 17, CLR_DARKBLUE);
  For S := 0 To NShip - 1 Do
  Begin
    Y := PanY + 20 + S * 16;
    T := ShipName(S);
    If Placing And Mine And (S = CurShip) Then OutTxt(X0 - 14, Y, Chr(16), CLR_RED, CLR_PALEGRAY);
    If Sunk(P, S) Then Col := CLR_DARKGRAY Else Col := CLR_BLACK;
    OutTxt(X0, Y, T, Col, CLR_PALEGRAY);
    If Sunk(P, S) Then FBar(X0, Y + 8, X0 + Length(T) * 8 - 1, Y + 8, CLR_RED);
    { silhouette de profil sur l'eau ; touches en rouge }
    FBar(X0 + 130, Y, X0 + GW - 1, Y + 15, CLR_DARKBLUE);
    W := SLen[S] * 20 + 2;
    SideShip(X0 + 133, Y + 13, W, 14, S, Sunk(P, S));
    FBar(X0 + 130, Y + 14, X0 + GW - 1, Y + 15, CLR_BLUE);
    If Mine Or Sunk(P, S) Then
      For K := 0 To SHits[P * NShip + S] - 1 Do
        Disc(X0 + 133 + W * (2 * K + 1) Div (2 * SLen[S]), Y + 10, 2, CLR_RED);
    If Mine And (Phase = 0) And (SPos[P * NShip + S] >= 0) Then
      OutTxt(X0 + 114, Y, Chr(251), CLR_DARKGREEN, CLR_PALEGRAY);
  End;
  If Phase > 0 Then
    OutTxt(X0, PanY + 100, Fmt2(Tx(T_STATS), IStr(NShots[P]), IStr(NHits[P])), CLR_DARKGRAY, CLR_PALEGRAY);
End;

{ panneau de placement (a la place de la grille ennemie) }
Procedure DrawPlacePanel;
Var X0, Y : LongInt;
Begin
  X0 := RX;
  FBar(X0 - 2, GY - 20, X0 + GW + 1, GY + GW + 1, CLR_PALEGRAY);
  Edge(X0 - 2, GY - 2, X0 + GW + 1, GY + GW + 1, CLR_DARKGRAY, CLR_WHITE);
  FBar(X0, GY, X0 + GW - 1, GY + GW - 1, CLR_WHITE);
  Y := GY + 6;
  OutTxt(X0 + 6, Y, Tx(T_PLACE1), CLR_DARKBLUE, CLR_WHITE);
  OutTxt(X0 + 6, Y + 18, Tx(T_PLACE2), CLR_BLACK, CLR_WHITE);
  OutTxt(X0 + 6, Y + 34, Tx(T_PLACE3), CLR_BLACK, CLR_WHITE);
  OutTxt(X0 + 6, Y + 50, Tx(T_PLACE4), CLR_BLACK, CLR_WHITE);
  OutTxt(X0 + 6, Y + 66, Tx(T_PLACE5), CLR_BLACK, CLR_WHITE);
  If CurShip >= 0 Then
  Begin
    OutTxt(X0 + 6, Y + 84, Chr(16) + ' ' + ShipName(CurShip) + ' (' + IStr(SLen[CurShip]) + ')', CLR_RED, CLR_WHITE);
    { le navire de profil, sur l'eau }
    FBar(X0 + 6, GY + 108, X0 + GW - 7, GY + 160, CLR_DARKBLUE);
    FBar(X0 + 6, GY + 154, X0 + GW - 7, GY + 160, CLR_BLUE);
    SideShip(X0 + (GW - SLen[CurShip] * 42) Div 2, GY + 154, SLen[CurShip] * 42, 44, CurShip, False);
  End;
  Button(X0 + 4, GY + 166, 114, 30, Tx(T_BROTATE), CurShip >= 0);
  Button(X0 + 122, GY + 166, 114, 30, Tx(T_BRANDOM), True);
  Button(X0 + 4, GY + 202, 114, 30, Tx(T_BCLEAR), True);
  Button(X0 + 122, GY + 202, 114, 30, Tx(T_BDONE), CurShip < 0);
End;

{ rideau (deux joueurs : l'autre ne doit pas voir la flotte) }
Procedure DrawCurtain;
Var S : String; P : LongInt;
Begin
  FBar(10, 8, CW - 11, CH - 30, CLR_DARKBLUE);
  Edge(10, 8, CW - 11, CH - 30, CLR_BLUE, CLR_BLACK);
  If Phase = 0 Then
  Begin
    P := Placer;
    S := Fmt1(Tx(T_CURTPLACE), PName(P));
  End
  Else
  Begin
    P := Turn;
    S := Fmt1(Tx(T_CURT1), PName(P));
  End;
  BigText((CW - Length(S) * 16) Div 2, 150, S, CLR_YELLOW, CLR_DARKBLUE);
  S := Tx(T_CURT2);
  OutTxt((CW - Length(S) * 8) Div 2, 210, S, CLR_WHITE, CLR_DARKBLUE);
  S := Tx(T_CURT3);
  OutTxt((CW - Length(S) * 8) Div 2, 232, S, CLR_PALEGRAY, CLR_DARKBLUE);
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Msg, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure DrawAll;
Var V : LongInt;
Begin
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  If Curtain <> 0 Then DrawCurtain
  Else
  Begin
    V := ViewP;
    DrawGrid(LX, V, True, False);
    DrawPanel(LX, V, True);
    If Placing Then DrawPlacePanel
    Else
    Begin
      DrawGrid(RX, Opp(V), (Mode = 2) Or (Over <> 0), True);
      DrawPanel(RX, Opp(V), False);
    End;
  End;
  DrawStatus;
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  DrawAll;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client = 0 Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ redessine une grille sans effacer la fenetre (survol, curseur) }
Procedure ShowGrid(Right : Boolean);
Var V : LongInt;
Begin
  If (Client = 0) Or (Curtain <> 0) Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  V := ViewP;
  If Right Then DrawGrid(RX, Opp(V), (Mode = 2) Or (Over <> 0), True)
  Else DrawGrid(LX, V, True, False);
  Dummy := WinReleasePS(Hps);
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

{ police 8 x 16 du VGA (VIOCALLS) pour les textes agrandis }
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
{ Partie                                                                }
{ ==================================================================== }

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
Var K : LongInt;
Begin
  SetMark(CM_HVC, Mode = 0); SetMark(CM_HVH, Mode = 1); SetMark(CM_DEMO, Mode = 2);
  SetMark(CM_EASY, Level = 0); SetMark(CM_NORMAL, Level = 1);
  SetMark(CM_SALVO, Salvo <> 0); SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Mode = 2 Then Dummy := WinSetWindowText(Frame, Z(Tx(T_TITLE) + ' - ' + Tx(T_DEMOTITLE)))
  Else Dummy := WinSetWindowText(Frame, Z(Tx(T_TITLE)));
End;

{ coup refuse ou impossible : son doux (ou bip, sans les sons), courte
  vibration de la manette }
Procedure Deny;
Begin
  Inc(DenyN);
  If TestMode <> 0 Then Exit;
  If (SoundOn <> 0) And (MdmFn <> 0) Then PlaySnd(SN_DENY) Else Dummy := WinAlarm(HWND_DESKTOP, 0);
  PadRumble(0, 90, 3);
End;

Function ShotsFor(P : LongInt) : LongInt;
Begin
  If (Salvo <> 0) And (NetGame = 0) Then ShotsFor := Afloat(P) Else ShotsFor := 1;
End;

{ message de la barre d'etat selon l'etat de la partie }
Procedure StateMsg;
Begin
  If NetGame <> 0 Then
  Begin
    If Over <> 0 Then
    Begin
      If Winner = 0 Then Msg := Fmt1(NTx(14), OppName) Else Msg := Fmt1(NTx(15), OppName);
      Exit;
    End;
    If (Phase = 0) And (NetReady <> 0) Then
    Begin
      Msg := Fmt1(NTx(3), OppName);
      Exit;
    End;
    If Phase = 1 Then
    Begin
      If Turn = 0 Then Msg := Fmt1(NTx(1), OppName) Else Msg := Fmt1(NTx(2), OppName);
      Exit;
    End;
  End;
  If Over <> 0 Then
  Begin
    If PadReady And (Mode <> 2) Then Msg := Fmt1(Tx(T_GAMEOVERPAD), PName(Winner))
    Else Msg := Fmt1(Tx(T_GAMEOVER), PName(Winner));
  End
  Else If Phase = 0 Then
  Begin
    If CurShip < 0 Then Msg := Tx(T_ALLPLACED)
    Else If PadReady Then Msg := Tx(T_PLACEPAD)
    Else Msg := Tx(T_PLACEMSG);
  End
  Else If Kind[Turn] = 1 Then Msg := Fmt1(Tx(T_AIMING), PName(Turn))
  Else If PadReady Then Msg := Fmt2(Tx(T_FIREPAD), PName(Turn), IStr(ShotsLeft))
  Else Msg := Fmt2(Tx(T_YOURTURN), PName(Turn), IStr(ShotsLeft));
End;

Procedure StartBattle;
Begin
  Phase := 1; Turn := 0; Pending := 0; Cur := 44;
  If (NetGame <> 0) And (NetSlot = 1) Then Turn := 1;
  ShotsLeft := ShotsFor(Turn);
  If Mode = 1 Then Curtain := 1;
  If Kind[Turn] = 1 Then Wait := 6 Else Wait := 0;
  StateMsg;
  If (Mode = 2) And (NetGame = 0) Then Msg := Tx(T_DEMOSTOP);
  Redraw;
End;

Procedure StartPlacing(P : LongInt);
Begin
  Placer := P; Phase := 0;
  CurShip := NextUnplaced(P); PDir := 0; Hover := -1; Cur := 0;
  If Mode = 1 Then Curtain := 1;
  StateMsg;
  Redraw;
End;

Procedure NewGame;
Var P : LongInt;
Begin
  For P := 0 To 1 Do
  Begin
    ClearFleet(P);
    NShots[P] := 0; NHits[P] := 0; LastShot[P] := -1;
  End;
  For P := 0 To 199 Do Shot[P] := 0;
  Case Mode Of
    0 : Begin Kind[0] := 0; Kind[1] := 1; End;
    1 : Begin Kind[0] := 0; Kind[1] := 0; End;
  Else
    Begin Kind[0] := 1; Kind[1] := 1; End;
  End;
  Over := 0; Winner := 0; Curtain := 0; Pending := 0; Wait := 0; DemoWait := 0;
  NetGame := 0; NetReady := 0; NetOppReady := 0; NetWaitShot := -1; NetInShot := -1; NetNo := 0; NetFinal := -1;
  NetEndT := 0;
  For P := 0 To 1 Do If Kind[P] = 1 Then RandomFleet(P);
  If Kind[0] = 0 Then StartPlacing(0) Else StartBattle;
End;

{ fin du placement du joueur qui place }
Procedure PlaceDone;
Begin
  If CurShip >= 0 Then
  Begin
    Deny;
    Exit;
  End;
  If NetGame <> 0 Then
  Begin
    { en ligne : on annonce qu'on est pret ; la bataille commence quand
      l'adversaire l'est aussi }
    If Online = 0 Then Exit;
    NetBuf[0] := Ord('R');
    NetPut(1);
    NetReady := 1; Hover := -1;
    If NetOppReady <> 0 Then StartBattle
    Else
    Begin
      StateMsg;
      Redraw;
    End;
    Exit;
  End;
  If (Mode = 1) And (Placer = 0) Then StartPlacing(1) Else StartBattle;
End;

Procedure PlaceAt(C : LongInt);
Var S : LongInt;
Begin
  If Not Placing Or (C < 0) Then Exit;
  S := Own[Placer * 100 + C];
  If (S > 0) And ((CurShip < 0) Or Not CanPlace(Placer, CurShip, C, PDir)) Then
  Begin
    { reprendre ce navire }
    S := S - 1;
    PDir := SDir[Placer * NShip + S];
    Unplace(Placer, S);
    CurShip := S;
    PlaySnd(SN_TURN);
    StateMsg;
    Redraw;
    Exit;
  End;
  If CurShip < 0 Then Exit;
  If Not CanPlace(Placer, CurShip, C, PDir) Then
  Begin
    Deny;
    Msg := Tx(T_NOTFIT);
    Redraw;
    Exit;
  End;
  Place(Placer, CurShip, C, PDir);
  PlaySnd(SN_PLACE);
  CurShip := NextUnplaced(Placer);
  StateMsg;
  Redraw;
End;

Procedure Rotate;
Begin
  If Not Placing Or (CurShip < 0) Then Exit;
  PDir := 1 - PDir;
  PlaySnd(SN_TURN);
  ShowGrid(False);
End;

Procedure PlaceRandom;
Begin
  If Not Placing Then Exit;
  RandomFleet(Placer);
  CurShip := -1;
  PlaySnd(SN_PLACE);
  StateMsg;
  Redraw;
End;

Procedure PlaceClear;
Begin
  If Not Placing Then Exit;
  ClearFleet(Placer);
  CurShip := 0;
  PlaySnd(SN_TURN);
  StateMsg;
  Redraw;
End;

{ fin d'une partie en ligne : la flotte est devoilee ('V'), puis le
  resultat part au serveur un peu plus tard (NetEndT), pour recevoir
  aussi la flotte de l'adversaire }
Procedure NetReveal;
Var S : LongInt;
Begin
  NetBuf[0] := Ord('V');
  For S := 0 To NShip - 1 Do
  Begin
    NetBuf[1 + 2 * S] := SPos[S] And 255; NetBuf[2 + 2 * S] := SDir[S];
  End;
  NetPut(1 + 2 * NShip);
End;

Procedure GameOver(W : LongInt);
Var S : String; A : LongInt;
Begin
  Over := 1; Winner := W; Pending := 0; Curtain := 0; DemoWait := DemoWaitGame;
  If NetGame <> 0 Then
  Begin
    NetReveal;
    If W = 0 Then NetFinal := 1 Else NetFinal := 0;
    NetEndT := 15;
    NetInShot := -1; NetWaitShot := -1;
    StateMsg;
    Redraw;
    Exit;
  End;
  StateMsg;
  Redraw;
  { demonstration : la partie suivante viendra seule ; avec la manette, le
    resultat reste dans la barre d'etat (A ou Start : nouvelle partie) }
  If (Mode = 2) Or (TestMode <> 0) Or PadReady Then Exit;
  A := 0;
  If NShots[W] > 0 Then A := NHits[W] * 100 Div NShots[W];
  S := Fmt1(Tx(T_WINS), PName(W)) + Chr(10) + Fmt2(Tx(T_STATS), IStr(NShots[W]), IStr(NHits[W])) + '  ' +
       Fmt1(Tx(T_ACCURACY), IStr(A)) + Chr(10) + Chr(10) + Tx(T_NEWQ);
  If Ask(S, Tx(T_TITLE), MB_YESNO Or MB_QUERY) = MBID_YES Then NewGame;
End;

{ son de fin de partie gagnee par W : defaite si l'ordinateur bat un
  joueur humain (ou si l'adversaire en ligne gagne), victoire sinon }
Function EndSnd(W : LongInt) : LongInt;
Begin
  If ((NetGame <> 0) And (W = 1)) Or ((NetGame = 0) And (Mode = 0) And (Kind[W] = 1)) Then EndSnd := SN_LOSE
  Else EndSnd := SN_WIN;
End;

{ tir du joueur Turn sur la case C de la flotte adverse }
Procedure Fire(C : LongInt);
Var T, Q, S, Si : LongInt;
Begin
  T := Turn; Q := Opp(T);
  If (C < 0) Or (C > 99) Then Exit;
  If Shot[Q * 100 + C] <> 0 Then
  Begin
    If Kind[T] = 0 Then
    Begin
      Deny;
      Msg := Tx(T_ALREADY);
      Redraw;
    End;
    Exit;
  End;
  If (NetGame <> 0) And (T = 0) Then
  Begin
    { en ligne : le tir part ; le resultat vient de l'adversaire ('A') }
    If (Online = 0) Or (NetWaitShot >= 0) Then Exit;
    NetBuf[0] := Ord('F'); NetBuf[1] := NetNo And 255; NetBuf[2] := C;
    NetPut(3);
    Inc(NetNo);
    NetWaitShot := C;
    PlayShot(True, -1, -1);
    Msg := Fmt1(NTx(5), SqName(C));
    Redraw;
    Exit;
  End;
  If (NetGame <> 0) And (T = 1) Then
  Begin
    { tir de l'adversaire sur notre flotte : on lui annonce le resultat }
    S := Own[C];
    NetBuf[0] := Ord('A'); NetBuf[1] := C; NetBuf[2] := 0; NetBuf[3] := 0; NetBuf[4] := 0; NetBuf[5] := 0;
    If S > 0 Then
    Begin
      If SHits[S - 1] + 1 >= SLen[S - 1] Then
      Begin
        NetBuf[2] := 2; NetBuf[4] := SPos[S - 1]; NetBuf[5] := SDir[S - 1];
      End
      Else NetBuf[2] := 1;
      NetBuf[3] := S - 1;
    End;
    NetPut(6);
    Inc(NetNo);
  End;
  Inc(NShots[T]); Inc(NShotsAll);
  LastShot[Q] := C;
  S := Own[Q * 100 + C];
  If S > 0 Then
  Begin
    Shot[Q * 100 + C] := 2;
    Si := Q * NShip + S - 1;
    Inc(SHits[Si]);
    Inc(NHits[T]);
    { la flotte d'un joueur humain est touchee : la manette vibre }
    If Kind[Q] = 0 Then PadRumble(120, 200, 4);
    If Sunk(Q, S - 1) Then
    Begin
      Msg := Fmt1(Fmt2(Tx(T_SUNK), PName(T), SqName(C)), ShipName(S - 1));
      If Afloat(Q) = 0 Then
      Begin
        PlayShot(True, SN_SUNK, EndSnd(T));
        GameOver(T);
        Exit;
      End;
      PlayShot(True, SN_SUNK, -1);
    End
    Else
    Begin
      Msg := Fmt2(Tx(T_HIT), PName(T), SqName(C));
      PlayShot(True, SN_HIT, -1);
    End;
  End
  Else
  Begin
    Shot[Q * 100 + C] := 1;
    Msg := Fmt2(Tx(T_MISS), PName(T), SqName(C));
    PlayShot(True, SN_SPLASH, -1);
  End;
  Dec(ShotsLeft);
  If ShotsLeft <= 0 Then
  Begin
    { on voit le resultat un instant avant de passer la main }
    Pending := 1;
    If Mode = 1 Then Wait := 12 Else Wait := 7;
  End
  Else If Kind[T] = 1 Then Wait := 5
  Else Msg := Msg + '  (' + IStr(ShotsLeft) + ')';
  Redraw;
End;

Procedure SwitchTurn;
Begin
  Pending := 0;
  Turn := Opp(Turn);
  ShotsLeft := ShotsFor(Turn);
  If Mode = 1 Then Curtain := 1;
  If Kind[Turn] = 1 Then Wait := 5 Else Wait := 0;
  StateMsg;
  Redraw;
End;

{ --- jeu en ligne : reception, verification, abandon --- }

{ la partie en ligne s'arrete sans resultat (connexion perdue, paquet
  incoherent) }
Procedure NetStop(Why : String);
Begin
  NetEnd(0, -1);
  If Over = 0 Then Over := 1;
  NetInShot := -1; NetWaitShot := -1; NetFinal := -1; NetEndT := 0; Pending := 0;
  Msg := Why;
  Redraw;
End;

Procedure NetBad;
Begin
  NetStop(Fmt1(NTx(11), OppName));
End;

{ resultat au serveur et boite de fin (apres l'echange des flottes) }
Procedure NetFinish;
Var S : String; A, R : LongInt;
Begin
  R := NetFinal;
  NetFinal := -1; NetEndT := 0;
  If R < 0 Then Exit;
  NetEnd(NHits[0], R);
  A := 0;
  If NShots[0] > 0 Then A := NHits[0] * 100 Div NShots[0];
  StateMsg;
  S := Msg;
  Redraw;
  S := S + Chr(10) + Fmt2(Tx(T_STATS), IStr(NShots[0]), IStr(NHits[0])) + '  ' + Fmt1(Tx(T_ACCURACY), IStr(A));
  Dummy := Ask(S, NTx(13), MB_OK Or MB_INFORMATION);
End;

{ victoire par forfait (l'adversaire abandonne ou quitte) }
Procedure NetForfeit(Why : String);
Begin
  If Over <> 0 Then Exit;
  Over := 1; Winner := 0; Pending := 0; NetInShot := -1; NetWaitShot := -1;
  NetEnd(NHits[0], 1);
  Msg := Fmt1(NTx(7), Why);
  Redraw;
  Dummy := Ask(Msg, NTx(13), MB_OK Or MB_INFORMATION);
End;

{ abandon demande par le joueur (Nouvelle partie, mode, fermeture) ;
  True : la partie en ligne est finie, on peut continuer }
Function NetQuit(AskIt : Boolean) : Boolean;
Begin
  NetQuit := True;
  If NetGame = 0 Then Exit;
  If NetFinal >= 0 Then
  Begin
    { fin deja jouee : le resultat part maintenant }
    NetEnd(NHits[0], NetFinal);
    NetFinal := -1;
  End;
  If (Online <> 0) And (Over = 0) Then
  Begin
    If AskIt Then
      If Ask(Fmt1(NTx(6), OppName), NTx(13), MB_YESNO Or MB_QUERY) <> MBID_YES Then
      Begin
        NetQuit := False;
        Exit;
      End;
    If (Online <> 0) And (Over = 0) Then
    Begin
      NetBuf[0] := Ord('O');
      NetPut(1);
      NetEnd(NHits[0], 0);
    End;
  End;
  NetEnd(0, -1);
  NetGame := 0;
End;

{ reponse de l'adversaire a notre tir }
Procedure NetAnswer(C, R, S, P, D : LongInt);
Var K, Q : LongInt;
Begin
  If (Over <> 0) Or (Phase <> 1) Or (Turn <> 0) Or (NetWaitShot < 0) Or (C <> NetWaitShot) Or (R > 2) Or
     ((R > 0) And (S >= NShip)) Then
  Begin
    NetBad;
    Exit;
  End;
  NetWaitShot := -1;
  Inc(NShots[0]);
  LastShot[1] := C;
  If R = 0 Then
  Begin
    Shot[100 + C] := 1;
    Msg := Fmt2(Tx(T_MISS), PName(0), SqName(C));
    PlayShot(False, SN_SPLASH, -1);
  End
  Else
  Begin
    { un navire n'est coule qu'a sa derniere case }
    If ((R = 2) And (SHits[NShip + S] + 1 <> SLen[S])) Or ((R = 1) And (SHits[NShip + S] + 1 >= SLen[S])) Then
    Begin
      NetBad;
      Exit;
    End;
    Shot[100 + C] := 2; Own[100 + C] := S + 1;
    Inc(SHits[NShip + S]); Inc(NHits[0]);
    If R = 2 Then
    Begin
      { le navire coule est devoile : toutes ses cases doivent etre touchees }
      If (P > 99) Or (D > 1) Or ((D = 0) And (P Mod 10 + SLen[S] > 10)) Or ((D = 1) And (P Div 10 + SLen[S] > 10)) Then
      Begin
        NetBad;
        Exit;
      End;
      For K := 0 To SLen[S] - 1 Do
      Begin
        Q := ShipCell(P, D, K);
        If (Shot[100 + Q] <> 2) Or ((Own[100 + Q] <> 0) And (Own[100 + Q] <> S + 1)) Then
        Begin
          NetBad;
          Exit;
        End;
      End;
      Place(1, S, P, D);
      Msg := Fmt1(Fmt2(Tx(T_SUNK), PName(0), SqName(C)), ShipName(S));
      If Afloat(1) = 0 Then
      Begin
        PlayShot(False, SN_SUNK, SN_WIN);
        GameOver(0);
        Exit;
      End;
      PlayShot(False, SN_SUNK, -1);
    End
    Else
    Begin
      Msg := Fmt2(Tx(T_HIT), PName(0), SqName(C));
      PlayShot(False, SN_HIT, -1);
    End;
  End;
  Dec(ShotsLeft);
  Pending := 1; Wait := 7;
  Redraw;
End;

{ tir recu en attente : joue quand l'affichage du resultat precedent est
  fini }
Procedure NetApplyShot;
Var C, N : LongInt;
Begin
  C := NetInShot; N := NetInNo;
  NetInShot := -1;
  If Over <> 0 Then Exit;
  If (Turn <> 1) Or (N <> (NetNo And 255)) Or (C > 99) Or (Shot[C] <> 0) Then
  Begin
    NetBad;
    Exit;
  End;
  Fire(C);
End;

{ flotte devoilee par l'adversaire : elle doit etre d'accord avec ses
  reponses (cases dans l'eau, cases touchees et navire de chacune) }
Procedure NetShowFleet(Var B : TNetBuf);
Var S, C, P, D : LongInt; Ok : Boolean; Bak : Array[0..99] Of LongInt; BakP, BakD : Array[0..NShip - 1] Of LongInt;
Begin
  For C := 0 To 99 Do Bak[C] := Own[100 + C];
  For S := 0 To NShip - 1 Do
  Begin
    BakP[S] := SPos[NShip + S]; BakD[S] := SDir[NShip + S];
  End;
  For S := 0 To NShip - 1 Do Unplace(1, S);
  For C := 0 To 99 Do Own[100 + C] := 0;
  Ok := True;
  For S := 0 To NShip - 1 Do
  Begin
    P := B[1 + 2 * S]; D := B[2 + 2 * S];
    If (D > 1) Or Not CanPlace(1, S, P, D) Then Ok := False
    Else Place(1, S, P, D);
  End;
  If Ok Then
    For C := 0 To 99 Do
    Begin
      If (Shot[100 + C] = 1) And (Own[100 + C] <> 0) Then Ok := False;
      If (Shot[100 + C] = 2) And (Own[100 + C] <> Bak[C]) Then Ok := False;
    End;
  If Not Ok Then
  Begin
    { flotte refusee : on garde seulement ce que les reponses ont montre
      (cases touchees, navires coules) }
    For S := 0 To NShip - 1 Do
    Begin
      SPos[NShip + S] := BakP[S]; SDir[NShip + S] := BakD[S];
    End;
    For C := 0 To 99 Do Own[100 + C] := Bak[C];
    Msg := Fmt1(NTx(16), OppName);
    NetFinal := -1;
    If Online <> 0 Then
    Begin
      If Winner = 0 Then NetEnd(NHits[0], 1) Else NetEnd(NHits[0], 0);
    End;
    Dummy := Ask(Msg, NTx(13), MB_OK Or MB_INFORMATION);
  End;
  Redraw;
End;

Procedure NetRecv(Var B : TNetBuf; N : LongInt);
Begin
  Case Chr(B[0]) Of
    'R' :
      Begin
        If (Phase <> 0) Or (NetOppReady <> 0) Or (Over <> 0) Then
        Begin
          NetBad;
          Exit;
        End;
        NetOppReady := 1;
        If NetReady <> 0 Then StartBattle;
      End;
    'F' :
      Begin
        If (N < 3) Or (NetInShot >= 0) Or (Over <> 0) Then
        Begin
          NetBad;
          Exit;
        End;
        NetInShot := B[2]; NetInNo := B[1];
      End;
    'A' :
      If N < 6 Then NetBad Else NetAnswer(B[1], B[2], B[3], B[4], B[5]);
    'V' :
      If (N >= 1 + 2 * NShip) And (Over <> 0) Then NetShowFleet(B)
      Else If Over = 0 Then NetBad;
    'O' : NetForfeit(Fmt1(NTx(8), OppName));
  Else
    NetBad;
  End;
End;

{ trames recues (16 au plus par tic) ; l'appel ne bloque jamais }
Procedure NetPoll;
Var T, K : LongInt; Inf : Array[0..1] Of LongInt; B : TNetBuf;
Begin
  For K := 1 To 16 Do
  Begin
    If Online = 0 Then Exit;
    Inf[0] := 0; Inf[1] := -1;
    T := NetCall(FnNext, NetH, LongInt(@B), 1024, LongInt(@Inf));
    If T = 0 Then Exit;
    If T < 0 Then
    Begin
      If NetFinal >= 0 Then NetFinish Else NetStop(NTx(10));
      Exit;
    End;
    If (T = NET_DATA) And (Inf[0] >= 1) Then NetRecv(B, Inf[0])
    Else If T = NET_PEERLEFT Then
    Begin
      { un dernier tir de l'adversaire peut arriver juste avant : le
        forfait n'est compte qu'apres l'avoir joue }
      NetGone := 1;
      Exit;
    End;
    If NetInShot >= 0 Then Exit;
  End;
End;

{ Partie -> Jouer en ligne... }
Procedure NetStart;
Begin
  If (NetGame <> 0) And (Online <> 0) And (Over = 0) Then
  Begin
    Deny;
    Exit;
  End;
  Dummy := NetQuit(False);
  If Not NetOpen('BATTLE', Tx(T_TITLE)) Then
  Begin
    Msg := NTx(12);
    Redraw;
    Exit;
  End;
  If Mode <> 0 Then
  Begin
    { en ligne : humain contre l'adversaire au loin (la demonstration
      s'arrete) }
    Mode := 0; UMode := 0;
    SetMarks;
    SetTitle;
  End;
  NewGame;
  NetGame := 1;
  Kind[1] := 2;                                  { l'adversaire, au loin }
  ClearFleet(1);
  StateMsg;
  Redraw;
End;

{ un pas de la partie (toutes les 100 ms : un tic sur deux de la
  minuterie) }
Procedure GameTick;
Begin
  If NetGame <> 0 Then
  Begin
    If Online <> 0 Then NetPoll;
    If NetEndT > 0 Then
    Begin
      Dec(NetEndT);
      If NetEndT = 0 Then NetFinish;
      Exit;
    End;
    If (NetGone <> 0) And (NetInShot < 0) Then
    Begin
      NetGone := 0;
      If (Online <> 0) And (Over = 0) Then NetForfeit(Fmt1(NTx(9), OppName));
      Exit;
    End;
  End;
  If Over <> 0 Then
  Begin
    { demonstration : la partie suivante commence 5 s apres la fin }
    If (Mode = 2) And (NetGame = 0) And (DemoWait > 0) Then
    Begin
      Dec(DemoWait);
      If DemoWait = 0 Then NewGame;
    End;
    Exit;
  End;
  If (Phase <> 1) Or (Curtain <> 0) Then Exit;
  If Wait > 0 Then
  Begin
    Dec(Wait);
    Exit;
  End;
  If Pending <> 0 Then
  Begin
    SwitchTurn;
    Exit;
  End;
  If (NetGame <> 0) And (NetInShot >= 0) Then
  Begin
    NetApplyShot;
    Exit;
  End;
  If Kind[Turn] = 1 Then Fire(CpuTarget(Opp(Turn)));
End;

{ ==================================================================== }
{ Reglages : BATTLE.INI, a cote de BATTLE.EXE (demande 196)             }
{ ==================================================================== }

{ Mode (0 contre l'ordinateur, 1 deux joueurs), Niveau, Salve, Son,
  Manette, Vibrations et NumManette ; lus au demarrage, ecrits a chaque
  changement (sur le CD-ROM, en lecture seule, l'ecriture echoue sans
  bruit). La langue n'y est pas : elle vient toujours de SET LANGUAGE=
  (une ligne Langue= est ignoree). }

Var
  IniPath : String;
  IniBuf : Array[0..1023] Of Byte;
  IniLen : LongInt;

Procedure IniPathSet;
Var S : String; K : LongInt;
Begin
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, K) Else S := 'C:\';
  IniPath := S + 'BATTLE.INI';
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
Var H, Act : LongInt;
Begin
  If TestMode <> 0 Then Exit;
  IniLen := 0;
  IniPut('[Bataille navale]');
  IniPut('Mode=' + IStr(UMode));
  IniPut('Niveau=' + IStr(Level));
  IniPut('Salve=' + IStr(Salvo));
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  IniPut('NumManette=' + IStr(PadIdx + 1));
  H := 0; Act := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Dummy := DosWrite(H, LongInt(@IniBuf), IniLen, LongInt(@Act));
  Dummy := DosClose(H);
End;

Procedure IniLine(S : String);
Var Key : String; P, V, E : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := UpStr(Copy(S, 1, P - 1));
  Val(Copy(S, P + 1, 10), V, E);
  If E <> 0 Then Exit;
  If Key = 'MODE' Then UMode := Ord(V = 1)
  Else If Key = 'NIVEAU' Then Level := MaxL(0, MinL(V, 1))
  Else If Key = 'SALVE' Then Salvo := Ord(V <> 0)
  Else If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0)
  Else If Key = 'NUMMANETTE' Then PadIdx := MaxL(0, MinL(V - 1, 3));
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
    Else If Length(S) < 60 Then S := S + Chr(IniBuf[K]);
End;

{ ==================================================================== }
{ Modes, demonstration                                                  }
{ ==================================================================== }

Procedure SetMode(M : LongInt);
Begin
  UMode := M; Mode := M;
  SetMarks;
  SetTitle;
  SaveIni;
  NewGame;
End;

{ Partie -> Demonstration (ou D, /AUTO, bouton Affichage) : l'ordinateur
  joue les deux flottes ; une partie finie, la suivante commence seule }
Procedure StartDemo;
Begin
  If Mode = 2 Then Exit;
  If NetGame <> 0 Then
  Begin
    Msg := NTx(17);
    Redraw;
    Exit;
  End;
  Mode := 2; PadRepD := 0;
  PadQuiet;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ un clic, une touche, la manette ou le menu : fin de la demonstration,
  nouvelle partie dans le mode choisi }
Procedure StopDemo;
Begin
  If Mode <> 2 Then Exit;
  Mode := UMode;
  SetMarks;
  SetTitle;
  NewGame;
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
    LAdd(Tx(T_PADNODLL));
    Dummy := LMsgBox(Tx(T_PADCAP), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If PadOk = 0 Then
  Begin
    If PadErr = -1000 Then LAdd(Tx(T_PADNOFN))
    Else LAdd(Fmt1(Tx(T_PADFAIL), IStr(PadErr)));
    Dummy := LMsgBox(Tx(T_PADCAP), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  N := GpCall(FnCount, 0, 0, 0);
  LAdd(Fmt1(Tx(T_PADSEL), IStr(PadIdx + 1)));
  If PadUse <> 0 Then LAdd(Tx(T_PADUSED) + Chr(10)) Else LAdd(Tx(T_PADUNUSED) + Chr(10));
  If Cn <> 0 Then LAdd(Fmt1(Tx(T_PADREADY), IStr(GpSt[8])) + Chr(10))
  Else If PadIdx < N Then LAdd(Tx(T_PADGONE) + Chr(10))
  Else LAdd(Fmt1(Tx(T_PADNONE), IStr(PadIdx + 1)) + Chr(10));
  If (PadIdx < N) And (FnInfo <> 0) And (GpCall(FnInfo, PadIdx, LongInt(@GpInf), 0) = 0) Then
  Begin
    LAdd(Fmt1(Tx(T_PADNAME), GpZStr(192)) + Chr(10));
    If GpZStr(128) <> '' Then LAdd(Fmt1(Tx(T_PADMAKER), GpZStr(128)) + Chr(10));
    LAdd(Fmt1(Tx(T_PADPROTO), GpZStr(320)) + Chr(10));
    LAdd(Fmt1(Tx(T_PADUSB), Hex4(RdL(LongInt(@GpInf))) + ':' + Hex4(RdL(LongInt(@GpInf) + 4))));
    If RdL(LongInt(@GpInf) + 64) <> 0 Then LAdd(Tx(T_PADVIBY) + Chr(10)) Else LAdd(Tx(T_PADVIBN) + Chr(10));
    LAdd(Fmt2(Tx(T_PADHOST), GpZStr(384), IStr(RdL(LongInt(@GpInf) + 20))) + Chr(10));
  End;
  LAdd(Chr(10) + Fmt1(Tx(T_PADCOUNT), IStr(N)));
  If FnHosts <> 0 Then LAdd(Fmt1(Tx(T_PADHOSTS), IStr(GpCall(FnHosts, 0, 0, 0))));
  LAdd('.');
  Dummy := LMsgBox(Tx(T_PADCAP), MB_OK Or MB_INFORMATION);
End;

{ changement de manette ou arret : on repart sans etat ni vibration }
Procedure PadReset;
Begin
  PadQuiet;
  PadConn := 0; PadPrev := 0; PadRepD := 0; PadRepT := 0;
End;

{ Aide -> Commandes }
Procedure ShowKeys;
Begin
  LClr;
  LAdd(Tx(T_KEYS1) + Chr(10) + Chr(10));
  LAdd(Tx(T_KEYS2) + Chr(10) + Chr(10));
  LAdd(Tx(T_KEYS3)); LAdd(Tx(T_KEYS4) + Chr(10) + Chr(10));
  LAdd(Tx(T_KEYS5));
  Dummy := LMsgBox(Tx(T_KEYSCAP), MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Var
  MenuIds : Array[0..63] Of LongInt;   { articles du menu (pour /TEST) }
  NMenuIds : LongInt;

Procedure MAdd(Style, Attr, Id : LongInt; S : String);
Begin
  If (NMenuIds < 64) And ((Style And MIS_SEPARATOR) = 0) Then
  Begin
    MenuIds[NMenuIds] := Id;
    Inc(NMenuIds);
  End;
  MItem(Style, Attr, Id, S);
End;

{ menus Partie, Manette et Aide, dans la langue de SET LANGUAGE= (le menu
  Langue n'existe plus : demande 196) }
Procedure BuildMenu;
Var H0, H1, H2, H3, K, Dis : LongInt;
Begin
  MenuLen := 0; NMenuIds := 0;
  H0 := MenuOpen;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 0, 100, Tx(T_MGAME));
  H1 := MenuOpen;
  MAdd(MIS_TEXT, 0, CM_NEW, Tx(T_MNEW) + Chr(9) + 'F2');
  MAdd(MIS_TEXT, 0, CM_ONLINE, NTx(4));
  MAdd(MIS_SEPARATOR, 0, 0, '');
  MAdd(MIS_TEXT, 0, CM_HVC, Tx(T_MHVC));
  MAdd(MIS_TEXT, 0, CM_HVH, Tx(T_MHVH));
  MAdd(MIS_TEXT, 0, CM_DEMO, Tx(T_MDEMO) + Chr(9) + 'D');
  MAdd(MIS_SEPARATOR, 0, 0, '');
  MAdd(MIS_TEXT, 0, CM_EASY, Tx(T_MEASY));
  MAdd(MIS_TEXT, 0, CM_NORMAL, Tx(T_MNORMAL));
  MAdd(MIS_SEPARATOR, 0, 0, '');
  MAdd(MIS_TEXT, 0, CM_SALVO, Tx(T_MSALVO));
  MAdd(MIS_TEXT, 0, CM_SOUND, Tx(T_MSOUND));
  MAdd(MIS_SEPARATOR, 0, 0, '');
  MAdd(MIS_TEXT, 0, CM_QUIT, Tx(T_MQUIT));
  MenuClose(H1, 14);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 0, 400, Tx(T_MPAD));
  H3 := MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MAdd(MIS_TEXT, Dis, CM_PADUSE, Tx(T_MPADUSE));
  MAdd(MIS_TEXT, Dis, CM_PADVIB, Tx(T_MPADVIB));
  MAdd(MIS_SEPARATOR, 0, 0, '');
  For K := 0 To 3 Do MAdd(MIS_TEXT, Dis, CM_PAD1 + K, Fmt1(Tx(T_MPADN), IStr(K + 1)));
  MAdd(MIS_SEPARATOR, 0, 0, '');
  MAdd(MIS_TEXT, 0, CM_PADINFO, Tx(T_MPADINFO));
  MenuClose(H3, 9);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 0, 300, Tx(T_MHELP));
  H2 := MenuOpen;
  MAdd(MIS_TEXT, 0, CM_RULES, Tx(T_MRULES) + Chr(9) + 'F1');
  MAdd(MIS_TEXT, 0, CM_KEYS, Tx(T_MKEYS));
  MAdd(MIS_TEXT, 0, CM_ABOUT, Tx(T_MABOUT));
  MenuClose(H2, 3);
  MenuClose(H0, 3);
  If Frame <> 0 Then Dummy := WinCreateMenu(Frame, LongInt(@MenuT));
  SetMarks;
End;

Procedure Command(Id : LongInt);
Begin
  { une commande du menu Partie arrete la demonstration (sauf
    Demonstration, Effets sonores et Quitter) }
  If (Mode = 2) And (Id < 300) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_QUIT) Then StopDemo;
  If (NetGame <> 0) And ((Id = CM_NEW) Or (Id = CM_HVC) Or (Id = CM_HVH) Or (Id = CM_SALVO)) Then
    If Not NetQuit(True) Then Exit;
  Case Id Of
    CM_ONLINE : NetStart;
    CM_NEW : NewGame;
    CM_HVC : SetMode(0);
    CM_HVH : SetMode(1);
    CM_DEMO : If Mode = 2 Then StopDemo Else StartDemo;
    CM_EASY : Begin Level := 0; SetMarks; SaveIni; End;
    CM_NORMAL : Begin Level := 1; SetMarks; SaveIni; End;
    CM_SALVO :
      Begin
        Salvo := 1 - Salvo;
        SetMarks;
        SaveIni;
        If Salvo <> 0 Then Msg := Tx(T_SALVOON);
        NewGame;
        If Salvo <> 0 Then
        Begin
          Msg := Tx(T_SALVOON);
          Redraw;
        End;
      End;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        PadUse := 1 - PadUse;
        If PadUse <> 0 Then Msg := Tx(T_PADON) Else Msg := Tx(T_PADOFF);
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
        Msg := Fmt1(Tx(T_PADCHOSEN), IStr(PadIdx + 1));
        SetMarks;
        SaveIni;
        Redraw;
      End;
    CM_PADINFO : PadStatus;
    CM_RULES :
      Begin
        LClr;
        LAdd(Tx(T_RULES1)); LAdd(Tx(T_RULES2)); LAdd(Tx(T_RULES3));
        LAdd(Chr(10) + Chr(10)); LAdd(Tx(T_RULES4));
        LAdd(Chr(10) + Chr(10)); LAdd(Tx(T_SNDINFO));
        Dummy := LMsgBox(Tx(T_RULESCAP), MB_OK Or MB_INFORMATION);
      End;
    CM_KEYS : ShowKeys;
    CM_ABOUT :
      Begin
        LClr;
        LAdd(Tx(T_ABOUT1)); LAdd(Chr(10)); LAdd(Tx(T_ABOUT2));
        Dummy := LMsgBox(Tx(T_ABOUTCAP), MB_OK Or MB_INFORMATION);
      End;
  End;
End;

{ ==================================================================== }
{ Souris, clavier et manette                                            }
{ ==================================================================== }

Function CellAt(X0, X, Y : LongInt) : LongInt;
Begin
  CellAt := -1;
  If (X >= X0) And (X < X0 + GW) And (Y >= GY) And (Y < GY + GW) Then
    CellAt := ((Y - GY) Div Cs) * 10 + (X - X0) Div Cs;
End;

Procedure Click(Mx, My : LongInt);
Var X, Y, C : LongInt;
Begin
  { un clic arrete la demonstration (sans jouer) }
  If (Mode = 2) And (NetGame = 0) Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  If Curtain <> 0 Then
  Begin
    Curtain := 0;
    Redraw;
    Exit;
  End;
  If Placing Then
  Begin
    C := CellAt(LX, X, Y);
    If C >= 0 Then
    Begin
      Cur := C;
      PlaceAt(C);
      Exit;
    End;
    If (Y >= GY + 166) And (Y < GY + 196) Then
    Begin
      If (X >= RX + 4) And (X < RX + 118) Then Rotate
      Else If (X >= RX + 122) And (X < RX + 236) Then PlaceRandom;
    End
    Else If (Y >= GY + 202) And (Y < GY + 232) Then
    Begin
      If (X >= RX + 4) And (X < RX + 118) Then PlaceClear
      Else If (X >= RX + 122) And (X < RX + 236) Then PlaceDone;
    End;
    Exit;
  End;
  If HumanFires Then
  Begin
    C := CellAt(RX, X, Y);
    If C >= 0 Then
    Begin
      Cur := C;
      Fire(C);
    End;
  End;
End;

{ curseur de case : Dir = 1 gauche, 2 droite, 4 haut, 8 bas (cumulables) ;
  grille de gauche pendant le placement, grille ennemie pour tirer }
Procedure MoveDir(Dir : LongInt);
Var R, C : LongInt;
Begin
  If Not (Placing Or HumanFires) Then Exit;
  If (Cur < 0) Or (Cur > 99) Then Cur := 0;
  R := Cur Div 10; C := Cur Mod 10;
  If ((Dir And 1) <> 0) And (C > 0) Then Dec(C);
  If ((Dir And 2) <> 0) And (C < 9) Then Inc(C);
  If ((Dir And 4) <> 0) And (R > 0) Then Dec(R);
  If ((Dir And 8) <> 0) And (R < 9) Then Inc(R);
  Cur := R * 10 + C;
  If Placing Then
  Begin
    Hover := Cur;
    ShowGrid(False);
  End
  Else ShowGrid(True);
End;

{ Entree, Espace, bouton A : lever le rideau, poser le navire (ou finir le
  placement), tirer }
Procedure Action;
Begin
  If Curtain <> 0 Then
  Begin
    Curtain := 0;
    Redraw;
  End
  Else If Placing Then
  Begin
    If CurShip < 0 Then PlaceDone Else PlaceAt(Cur);
  End
  Else If HumanFires Then Fire(Cur);
End;

{ etat de la manette (boutons B, chapeau Hat, stick gauche SX, SY ; SY > 0
  vers le haut) -> curseur et commandes ; appele a chaque tic par PadPoll
  (et par les essais /TEST avec des etats fabriques) }
Procedure PadApply(B, Hat, SX, SY : LongInt);
Var Nw, Dir : LongInt;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  Dir := 0;
  If ((B And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Or (SX < -PadStick) Then Dir := Dir Or 1;
  If ((B And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Or (SX > PadStick) Then Dir := Dir Or 2;
  If ((B And GB_UP) <> 0) Or (Hat = 7) Or (Hat = 0) Or (Hat = 1) Or (SY > PadStick) Then Dir := Dir Or 4;
  If ((B And GB_DOWN) <> 0) Or ((Hat >= 3) And (Hat <= 5)) Or (SY < -PadStick) Then Dir := Dir Or 8;
  { demonstration : un bouton ou une nouvelle direction l'arrete }
  If (Mode = 2) And (NetGame = 0) Then
  Begin
    If (Nw <> 0) Or ((Dir <> 0) And (Dir <> PadRepD)) Then
    Begin
      StopDemo;
      PadRepD := Dir; PadRepT := PadRep1;
    End;
    Exit;
  End;
  { curseur : tout de suite, puis repetition }
  If Dir = 0 Then PadRepD := 0
  Else If Dir <> PadRepD Then
  Begin
    PadRepD := Dir; PadRepT := PadRep1;
    MoveDir(Dir);
  End
  Else
  Begin
    Dec(PadRepT);
    If PadRepT <= 0 Then
    Begin
      PadRepT := PadRep2;
      MoveDir(Dir);
    End;
  End;
  { boutons, a l'appui }
  If (Nw And GB_MENU) <> 0 Then Command(CM_NEW)
  Else If (Nw And GB_VIEW) <> 0 Then StartDemo
  Else If (Nw And GB_A) <> 0 Then
  Begin
    If (Over <> 0) And (NetGame = 0) Then NewGame Else Action;
  End
  Else If (Nw And GB_B) <> 0 Then Rotate
  Else If (Nw And GB_X) <> 0 Then PlaceRandom
  Else If (Nw And GB_Y) <> 0 Then PlaceClear;
End;

Procedure PadPoll;
Var R, Cn : LongInt;
Begin
  If (PadOk = 0) Or (PadUse = 0) Then Exit;
  If RumbleT > 0 Then
  Begin
    Dec(RumbleT);
    If RumbleT = 0 Then Dummy := GpCall(FnRumble, PadIdx, 0, 0);
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  { branchement, debranchement }
  If Cn <> PadConn Then
  Begin
    PadConn := Cn; PadRepD := 0; RumbleT := 0;
    If Cn <> 0 Then
    Begin
      PadPrev := GpSt[1];
      Msg := Fmt2(Tx(T_PADPLUG), IStr(PadIdx + 1), PadName);
    End
    Else Msg := Fmt1(Tx(T_PADUNPLUG), IStr(PadIdx + 1));
    Redraw;
  End;
  If PadConn = 0 Then Exit;
  PadApply(GpSt[1], GpSt[10], GpSt[2], GpSt[3]);
End;

{ tic de la minuterie (50 ms) : manette a chaque tic, partie un tic sur
  deux ; rien tant qu'une boite de message est ouverte }
Procedure Tick;
Begin
  If InDlg > 0 Then Exit;
  PadPoll;
  If InDlg > 0 Then Exit;
  Inc(HalfT);
  If (HalfT And 1) = 0 Then GameTick;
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
  { une touche arrete la demonstration (Alt reste aux menus) }
  If (Mode = 2) And (NetGame = 0) Then
  Begin
    If (Fl And KC_ALT) <> 0 Then KeyChar := False Else StopDemo;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_RULES); Exit; End;
    If Vk = VK_F2 Then Begin Command(CM_NEW); Exit; End;
    If Vk = VK_LEFT Then Begin MoveDir(1); Exit; End;
    If Vk = VK_RIGHT Then Begin MoveDir(2); Exit; End;
    If Vk = VK_UP Then Begin MoveDir(4); Exit; End;
    If Vk = VK_DOWN Then Begin MoveDir(8); Exit; End;
    If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Or (Vk = VK_SPACE) Then Begin Action; Exit; End;
  End;
  If ((Fl And KC_CHAR) = 0) Or ((Fl And (KC_ALT Or KC_CTRL)) <> 0) Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Ch = 82) Or (Ch = 114) Then Rotate
  Else If (Ch = 65) Or (Ch = 97) Then PlaceRandom
  Else If (Ch = 68) Or (Ch = 100) Then StartDemo           { D : demonstration }
  Else If Ch = 32 Then Action
  Else KeyChar := False;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; C : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER : If Lo16(Mp1) = 1 Then Tick;
    WM_MOUSEMOVE :
      Begin
        If Placing Then
        Begin
          C := CellAt(LX, S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
          If C <> Hover Then
          Begin
            Hover := C;
            ShowGrid(False);
          End;
        End;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_BUTTON2DOWN :
      Begin
        If (Mode = 2) And (NetGame = 0) Then StopDemo Else Rotate;
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        Dummy := NetQuit(False);
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST) : sans fenetre, resultat sur COM1 (demande 196)        }
{ ==================================================================== }

Var
  TOk, TBad, TN : LongInt;

Procedure Bad(S : String);
Begin
  Inc(TBad);
  ComLog('  erreur : ' + S);
End;

Procedure Verdict(S : String);
Begin
  Inc(TN);
  If TBad = 0 Then
  Begin
    Inc(TOk);
    ComLog('TEST' + IStr(TN) + ' OK ' + S);
  End
  Else ComLog('TEST' + IStr(TN) + ' ECHEC ' + S + ' (' + IStr(TBad) + ' erreurs)');
  TBad := 0;
End;

{ amplitude la plus forte du son N (ecart a 128) }
Function SndPeak(N : LongInt) : LongInt;
Var K, Pk, V : LongInt;
Begin
  Pk := 0;
  For K := 0 To SndLen[N] - 1 Do
  Begin
    V := Abs(SndBuf[SndOfs[N] + K] - 128);
    If V > Pk Then Pk := V;
  End;
  SndPeak := Pk;
End;

{ energie moyenne du tampon de tir entre A et B (echantillons) }
Function MixEnergy(A, B : LongInt) : LongInt;
Var K, S, Base : LongInt;
Begin
  S := 0; Base := MixCur * MixMax;
  If B > LastSndLen Then B := LastSndLen;
  For K := A To B - 1 Do S := S + Abs(MixOut[Base + K] - 128);
  If B > A Then MixEnergy := S Div (B - A) Else MixEnergy := 0;
End;

Procedure Pad(B, Hat, SX, SY : LongInt);
Begin
  PadApply(B, Hat, SX, SY);
End;

Procedure Ticks(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do Tick;
End;

Function KeyT(Fl, Mp2 : LongInt) : Boolean;
Begin
  KeyT := KeyChar(Fl, Mp2);
End;

Function HasMenu(Id : LongInt) : Boolean;
Var K : LongInt;
Begin
  HasMenu := False;
  For K := 0 To NMenuIds - 1 Do If MenuIds[K] = Id Then HasMenu := True;
End;

{ partie de demonstration complete ; rend le nombre de tics (50 ms) ;
  Gap : plus court ecart entre deux tirs, Mute : tirs sans son }
Function DemoGame(Var Shots, Gap, Mute : LongInt) : LongInt;
Var T, S0, Last, C0 : LongInt;
Begin
  Mode := UMode; StartDemo;
  T := 0; Shots := 0; Gap := -1; Last := 0; Mute := 0;
  While (Over = 0) And (T < 40000) Do
  Begin
    S0 := NShotsAll; C0 := SndCount;
    Tick; Inc(T);
    If NShotsAll <> S0 Then
    Begin
      If Shots > 0 Then
        If (Gap < 0) Or (T - Last < Gap) Then Gap := T - Last;
      Last := T;
      Inc(Shots);
      If (SndCount = C0) Or (LastSndPeak < 20) Then Inc(Mute);
    End;
  End;
  DemoGame := T;
End;

Procedure RunTests;
Var K, L, N, A, E, T, Sh, Gap, Mu, C : LongInt; S : String;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('BATTLE /TEST : Bataille navale (langue, sons, manette, demonstration)');
  Frame := 0; Client := 0; InDlg := 0;
  UMode := 0; Mode := 0; Level := 1; Salvo := 0; SoundOn := 1;
  CW := CWant; CH := CHWant;
  MakeSounds;

  { TEST1 : langue (SET LANGUAGE=), plus de menu Langue }
  S := EnvLang;
  ComLog('  LANGUAGE=' + S + ' -> langue ' + IStr(LangOf(S)) + ' (' + Tx(T_TITLE) + ')');
  If LangOf(S) <> Lang Then Bad('langue de depart : ' + IStr(Lang) + ' au lieu de ' + IStr(LangOf(S)));
  If (LangOf('FR') <> 0) Or (LangOf('fr') <> 0) Or (LangOf('') <> 0) Or (LangOf('FRA') <> 0) Or (LangOf('FR_CA') <> 0) Then
    Bad('codes du francais');
  If (LangOf('EN') <> 1) Or (LangOf('ENG') <> 1) Then Bad('codes de l''anglais');
  If (LangOf('ES') <> 2) Or (LangOf('SP') <> 2) Or (LangOf('sp') <> 2) Then Bad('codes de l''espagnol');
  If (LangOf('IT') <> 3) Or (LangOf(' it ') <> 3) Then Bad('codes de l''italien');
  If (LangOf('DE') <> 4) Or (LangOf('GR') <> 4) Or (LangOf('DEU') <> 4) Then Bad('codes de l''allemand');
  If (LangOf('JP') <> 1) Or (LangOf('PT') <> 1) Or (LangOf('RU') <> 1) Or (LangOf('ALB') <> 1) Then
    Bad('langue inconnue du jeu : pas l''anglais');
  L := Lang; N := 0;
  For K := 0 To 4 Do
  Begin
    Lang := K;
    For E := 1 To T_SNDINFO Do
      If Tx(E) = '' Then
      Begin
        Inc(N);
        If N < 6 Then Bad('texte ' + IStr(E) + ' absent en langue ' + IStr(K));
      End;
    BuildMenu;
    If NMenuIds <> 23 Then Bad('langue ' + IStr(K) + ' : ' + IStr(NMenuIds) + ' articles de menu');
    For E := 200 To 299 Do If HasMenu(E) Then Bad('menu Langue encore la (' + IStr(E) + ')');
    If Not (HasMenu(CM_DEMO) And HasMenu(CM_SOUND) And HasMenu(CM_PADINFO) And HasMenu(CM_KEYS)) Then
      Bad('articles Demonstration, Effets sonores, Manette ou Commandes absents');
    ComLog('  langue ' + IStr(K) + ' : ' + Tx(T_TITLE) + ' / ' + Tx(T_MDEMO) + ' / ' + Tx(T_MSOUND) + ' / ' + Tx(T_MPAD));
  End;
  Lang := L;
  BuildMenu;
  IniLine('Langue=EN'); IniLine('LANGUAGE=1'); IniLine('Lang=4');
  If Lang <> L Then Bad('une ligne de BATTLE.INI a change la langue');
  Verdict('langue (codes de SET LANGUAGE=, 5 langues, ' + IStr(T_SNDINFO) + ' textes chacune, sans menu Langue)');

  { TEST2 : sons fabriques et tirs assembles }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; cretes tir ' + IStr(SndPeak(SN_SHOT)) + ', plouf ' +
         IStr(SndPeak(SN_SPLASH)) + ', touche ' + IStr(SndPeak(SN_HIT)) + ', coule ' + IStr(SndPeak(SN_SUNK)) +
         ', pose ' + IStr(SndPeak(SN_PLACE)) + ', clic ' + IStr(SndPeak(SN_TURN)) + ', refus ' + IStr(SndPeak(SN_DENY)) +
         ', victoire ' + IStr(SndPeak(SN_WIN)) + ', defaite ' + IStr(SndPeak(SN_LOSE)));
  L := ComposeShot(True, SN_SPLASH, -1);
  A := SndRate * 280 Div 1000;
  If L <> A + SndLen[SN_SPLASH] Then Bad('longueur du tir dans l''eau : ' + IStr(L));
  If MixEnergy(0, A) < 4 Then Bad('coup de canon muet (' + IStr(MixEnergy(0, A)) + ')');
  If MixEnergy(A, A + SndRate * 300 Div 1000) < 4 Then Bad('plouf muet');
  L := ComposeShot(True, SN_SUNK, SN_WIN);
  E := MixEnergy(L - SndRate * 700 Div 1000, L);
  If E < 4 Then Bad('air de victoire muet apres le coule (' + IStr(E) + ')');
  If L >= MixMax Then Bad('tir coule + victoire tronque : ' + IStr(L));
  ComLog('  tir coule + victoire : ' + IStr(L) + ' echantillons (' + IStr(L * 1000 Div SndRate) + ' ms), crete ' +
         IStr(LastSndPeak));
  L := ComposeShot(False, SN_HIT, -1);
  If L <> SndLen[SN_HIT] Then Bad('resultat seul (en ligne) : ' + IStr(L));
  Verdict('sons (' + IStr(NSnd) + ' sons, tir + resultat + fin de partie)');

  { TEST3 : clavier : placement, tir, coup de l'ordinateur }
  PadOk := 0; PadUse := 0; PadConn := 0; Seed := 4242;
  SetMode(0);
  If Not Placing Or (CurShip <> 0) Or (Cur <> 0) Then Bad('placement au depart');
  Dummy := Ord(KeyT(KC_VIRTUALKEY, VK_RIGHT Shl 16)); Dummy := Ord(KeyT(KC_VIRTUALKEY, VK_DOWN Shl 16));
  If Cur <> 11 Then Bad('fleches : case ' + IStr(Cur));
  C := SndCount;
  Dummy := Ord(KeyT(KC_VIRTUALKEY, VK_ENTER Shl 16));
  If (Own[11] <> 1) Or (Own[15] <> 1) Or (CurShip <> 1) Then Bad('Entree n''a pas pose le porte-avions en B2');
  If SndCount <> C + 1 Then Bad('pas de son pour le navire pose');
  Dummy := Ord(KeyT(KC_CHAR, Ord('r')));
  If PDir <> 1 Then Bad('R n''a pas pivote');
  Dummy := Ord(KeyT(KC_VIRTUALKEY, VK_ENTER Shl 16));
  If (CurShip <> 0) Or (Own[11] <> 0) Or (PDir <> 0) Then Bad('Entree sur un navire pose ne l''a pas repris');
  Dummy := Ord(KeyT(KC_VIRTUALKEY, VK_ENTER Shl 16));
  If (Own[15] <> 1) Or (CurShip <> 1) Then Bad('porte-avions non repose');
  For K := 1 To 7 Do Dummy := Ord(KeyT(KC_VIRTUALKEY, VK_RIGHT Shl 16));
  C := DenyN;
  Dummy := Ord(KeyT(KC_VIRTUALKEY, VK_ENTER Shl 16));
  If (Cur <> 18) Or (DenyN <> C + 1) Or (CurShip <> 1) Then Bad('cuirasse hors de la grille : pas de refus');
  Dummy := Ord(KeyT(KC_CHAR, Ord('a')));
  If CurShip >= 0 Then Bad('A n''a pas place la flotte');
  Dummy := Ord(KeyT(KC_VIRTUALKEY, VK_SPACE Shl 16));
  If (Phase <> 1) Or Not HumanFires Then Bad('Espace n''a pas fini le placement');
  If Cur <> 44 Then Bad('curseur de tir : ' + IStr(Cur));
  Dummy := Ord(KeyT(KC_VIRTUALKEY, VK_LEFT Shl 16)); Dummy := Ord(KeyT(KC_VIRTUALKEY, VK_UP Shl 16));
  Dummy := Ord(KeyT(KC_VIRTUALKEY, VK_ENTER Shl 16));
  If (NShots[0] <> 1) Or (Shot[133] = 0) Then Bad('Entree n''a pas tire en D4');
  If LastSndLen < SndLen[SN_SHOT] Then Bad('tir sans son');
  T := 0;
  While (NShots[1] = 0) And (T < 200) Do Begin Tick; Inc(T); End;
  If NShots[1] <> 1 Then Bad('l''ordinateur n''a pas tire')
  Else ComLog('  l''ordinateur tire ' + IStr(T) + ' tics (' + IStr(T * TickMs) + ' ms) apres le joueur');
  If (T < 20) Or (T > 40) Then Bad('attente de l''ordinateur : ' + IStr(T) + ' tics');
  Verdict('clavier (fleches, Entree, R, A, Espace, tir, coup de l''ordinateur)');

  { TEST4 : manette (etats fabriques passes a PadApply) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 0; PadPrev := 0; PadRepD := 0;
  NewGame;
  StateMsg;
  If Msg <> Tx(T_PLACEPAD) Then Bad('message de placement a la manette');
  Pad(GB_RIGHT, -1, 0, 0);
  If Cur <> 1 Then Bad('croix droite : ' + IStr(Cur));
  For K := 1 To PadRep1 - 1 Do Pad(GB_RIGHT, -1, 0, 0);
  If Cur <> 1 Then Bad('repetition trop tot : ' + IStr(Cur));
  Pad(GB_RIGHT, -1, 0, 0);
  If Cur <> 2 Then Bad('premiere repetition (300 ms) : ' + IStr(Cur));
  For K := 1 To PadRep2 Do Pad(GB_RIGHT, -1, 0, 0);
  If Cur <> 3 Then Bad('repetition (150 ms) : ' + IStr(Cur));
  Pad(0, -1, 0, 0);
  Pad(0, 4, 0, 0); Pad(0, -1, 0, 0);
  If Cur <> 13 Then Bad('chapeau bas : ' + IStr(Cur));
  Pad(0, -1, 0, -30000); Pad(0, -1, 0, 0);
  If Cur <> 23 Then Bad('stick bas : ' + IStr(Cur));
  Pad(0, -1, -30000, 0); Pad(0, -1, 0, 0);
  If Cur <> 22 Then Bad('stick gauche : ' + IStr(Cur));
  Pad(0, -1, 5000, -5000); Pad(0, -1, 0, 0);
  If Cur <> 22 Then Bad('zone morte du stick : ' + IStr(Cur));
  Pad(0, 3, 0, 0); Pad(0, -1, 0, 0);
  If Cur <> 33 Then Bad('diagonale bas-droite : ' + IStr(Cur));
  Pad(GB_B, -1, 0, 0); Pad(0, -1, 0, 0);
  If PDir <> 1 Then Bad('B n''a pas pivote');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Own[33] <> 1) Or (Own[73] <> 1) Or (CurShip <> 1) Then Bad('A n''a pas pose le porte-avions (vertical, D4)');
  Pad(GB_Y, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Own[33] <> 0) Or (CurShip <> 0) Then Bad('Y n''a pas efface la flotte');
  Pad(GB_X, -1, 0, 0); Pad(0, -1, 0, 0);
  If CurShip >= 0 Then Bad('X : placement au hasard');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Phase <> 1) Or Not HumanFires Then Bad('A n''a pas fini le placement');
  StateMsg;
  If Msg <> Fmt2(Tx(T_FIREPAD), PName(0), '1') Then Bad('message de tir a la manette');
  Pad(0, 0, 0, 0); Pad(0, -1, 0, 0); Pad(0, 6, 0, 0); Pad(0, -1, 0, 0);
  If Cur <> 33 Then Bad('chapeau haut puis gauche : ' + IStr(Cur));
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (NShots[0] <> 1) Or (Shot[133] = 0) Then Bad('A n''a pas tire en D4');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If NShots[0] <> 1 Then Bad('A a tire pendant le tour de l''ordinateur');
  Pad(GB_MENU, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Phase <> 0) Or (NShots[0] <> 0) Then Bad('Start : nouvelle partie');
  Over := 1; Winner := 0;
  StateMsg;
  If Msg <> Fmt1(Tx(T_GAMEOVERPAD), PName(0)) Then Bad('fin de partie a la manette : message');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If Over <> 0 Then Bad('A en fin de partie : nouvelle partie');
  SetMode(1);
  If Curtain = 0 Then Bad('deux joueurs : pas de rideau');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If Curtain <> 0 Then Bad('A n''a pas leve le rideau');
  SetMode(0);
  Pad(GB_VIEW, -1, 0, 0); Pad(0, -1, 0, 0);
  If Mode <> 2 Then Bad('Affichage : demonstration');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Mode <> 0) Or (Phase <> 0) Or (NShots[0] <> 0) Then Bad('A n''a pas arrete la demonstration');
  Pad(GB_VIEW, -1, 0, 0); Pad(0, -1, 0, 0);
  Pad(0, 2, 0, 0); Pad(0, -1, 0, 0);
  If Mode <> 0 Then Bad('la croix n''a pas arrete la demonstration');
  Verdict('manette (croix, chapeau, stick, repetition, A, B, X, Y, Start, Affichage, rideau)');

  { TEST5 : demonstration (minuterie simulee, deux niveaux) }
  PadOk := 0; PadUse := 0; PadConn := 0;
  For N := 0 To 1 Do
  Begin
    Level := N; Seed := 777 + N;
    T := DemoGame(Sh, Gap, Mu);
    ComLog('  niveau ' + IStr(N) + ' : ' + IStr(Sh) + ' tirs, ' + IStr(T) + ' tics (' + IStr(T * TickMs Div 1000) +
           ' s), plus court ecart ' + IStr(Gap) + ' tics, gagnant ' + PName(Winner));
    If Over = 0 Then Bad('niveau ' + IStr(N) + ' : partie non finie');
    If Afloat(Opp(Winner)) <> 0 Then Bad('fin de partie avec des navires a flot');
    If Gap <> 28 Then Bad('ecart entre deux tirs : ' + IStr(Gap) + ' tics');
    If Mu <> 0 Then Bad(IStr(Mu) + ' tirs sans son');
    If (Sh < 34) Or (Sh > 200) Then Bad('nombre de tirs : ' + IStr(Sh));
    Ticks(2 * DemoWaitGame - 2);
    If Over = 0 Then Bad('partie suivante trop tot');
    Ticks(2);
    If (Over <> 0) Or (Mode <> 2) Then Bad('la partie suivante n''a pas commence');
    If (NShots[0] <> 0) Or (NShots[1] <> 0) Then Bad('partie suivante : tirs deja joues');
    Ticks(40);
    If NShots[0] + NShots[1] = 0 Then Bad('premier tir de la partie suivante');
  End;
  Dummy := Ord(KeyT(KC_CHAR, Ord('x')));
  If Mode <> UMode Then Bad('une touche n''a pas arrete la demonstration');
  StartDemo; Ticks(30);
  Click(400, 200);
  If (Mode <> UMode) Or (NShots[0] <> 0) Then Bad('un clic n''a pas arrete la demonstration (ou a tire)');
  StartDemo;
  Command(CM_EASY);
  If (Mode = 2) Or (Level <> 0) Then Bad('le menu Partie n''a pas arrete la demonstration');
  Level := 1;
  StartDemo; Command(CM_SOUND);
  If (Mode <> 2) Or (SoundOn <> 0) Then Bad('Effets sonores pendant la demonstration');
  Command(CM_SOUND); Command(CM_DEMO);
  If Mode = 2 Then Bad('Partie -> Demonstration (decocher)');
  Verdict('demonstration (2 parties completes, 1,4 s par tir, reprise, arret)');

  { TEST6 : reglages (BATTLE.INI) et sons de fin de partie }
  IniLine('Son=0'); IniLine('Niveau=0'); IniLine('Mode=1'); IniLine('Salve=1'); IniLine('NumManette=3');
  IniLine('Manette=0'); IniLine('Vibrations=0');
  If (SoundOn <> 0) Or (Level <> 0) Or (UMode <> 1) Or (Salvo <> 1) Or (PadIdx <> 2) Or (PadUse <> 0) Or (PadVib <> 0) Then
    Bad('lecture des reglages');
  IniLine('niveau=x'); IniLine('Son=z');
  If (Level <> 0) Or (SoundOn <> 0) Then Bad('reglage invalide accepte');
  SoundOn := 1; Level := 1; Salvo := 0; PadIdx := 0; PadUse := 1; PadVib := 1;
  SetMode(0);
  If (EndSnd(0) <> SN_WIN) Or (EndSnd(1) <> SN_LOSE) Then Bad('sons de fin contre l''ordinateur');
  SetMode(1);
  If (EndSnd(0) <> SN_WIN) Or (EndSnd(1) <> SN_WIN) Then Bad('sons de fin a deux joueurs');
  SetMode(0);
  Verdict('reglages (BATTLE.INI, sans la langue) et sons de fin de partie');

  ComLog('BATTLE /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
End;

Var
  FcF, ScrW, ScrH, Fw, Fh, K, E, X, Y, Auto : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  SLen[0] := 5; SLen[1] := 4; SLen[2] := 3; SLen[3] := 3; SLen[4] := 2;
  Msg := ''; Mode := 0; UMode := 0; Level := 1; Salvo := 0; Phase := 0; Curtain := 0; Over := 0; Pending := 0;
  Client := 0; Frame := 0; Auto := 0; HalfT := 0; DenyN := 0; NShotsAll := 0; DemoWait := 0; TestMode := 0;
  Online := 0; NetGame := 0; NetMod := 0; NetH := 0; InDlg := 0; NetPend := -1; MyP := 0; OppName := '';
  NetInShot := -1; NetWaitShot := -1; NetFinal := -1; NetEndT := 0; NetReady := 0; NetOppReady := 0; NetNo := 0;
  SoundOn := 1; MdmFn := 0; MixCur := 0; LastSndLen := 0; LastSndPeak := 0; SndCount := 0;
  { manette : rien tant que GAMEPAD.DLL n'est pas chargee (pas en /TEST) }
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0;
  RumbleT := 0; PadRepD := 0; PadRepT := 0;
  { langue : toujours SET LANGUAGE= (plus de menu Langue) }
  Lang := LangOf(EnvLang);
  IniPathSet;
  For K := 1 To ParamCount Do
    If UpStr(ParamStr(K)) = '/TEST' Then TestMode := 1;
  If TestMode = 0 Then LoadIni;
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/LANG:') Then Lang := LangOf(Copy(S, 7, 8));
    If S = '/AUTO' Then Auto := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
  End;
  Mode := UMode;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  If Auto <> 0 Then Mode := 2;
  MakeSounds;
  MdmInit;
  PadLoad;
  If PadOk <> 0 Then
  Begin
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
  Dummy := WinRegisterClass(Hab, Z('BATTLE'), LongInt(@MainProc), 0, 0);
  FcF := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@FcF), Z('BATTLE'), Z2(Tx(T_TITLE)), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  SetTitle;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  ScrW := WinQuerySysValue(HWND_DESKTOP, 20); ScrH := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (ScrW - Fw) Div 2; Y := (ScrH - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := ScrH - Fh;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  NewGame;
  Dummy := WinStartTimer(Hab, Client, 1, TickMs);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
