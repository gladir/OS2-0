{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026 (OS/2-0)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: EXCAVAT - Excavateur (jeu d'action : creuser des galeries)
                pour le Presentation Manager d'OS/2-0 (dossier Jeux du
                bureau).
}

Program EXCAVAT;

{$R-,S-,I-}

{ Compilation : OS2PC EXCAVAT.PAS   (produit EXCAVAT.EXE)

  Jeu du genre des creuseurs de galeries, ecrit pour OS/2-0 a partir des
  regles d'un clone en Turbo Pascal (DigMan In the Rock, de l'equipe
  dark-cloud : MDIGGER.PAS et RMDIGGER.PAS, mode 320 x 200, fichiers de
  niveaux et d'images a part). Les dessins, les huit niveaux, les
  creatures et l'apparence sont propres a ce programme : fenetre de
  Presentation Manager avec menus, image en memoire (GpiDrawBits, seules
  les parties qui changent sont recopiees), ciel et chevalement de la
  mine, terre en couches avec cailloux, galeries creusees au pixel pres,
  excavatrice jaune a foret, taupes et foreuses, pierres precieuses
  taillees (une couleur par niveau), sacs d'or, panneau du pointage et
  barre d'etat.

  Regles : l'excavatrice creuse ou elle va et ramasse les pierres
  precieuses (25 points ; huit a la suite : 250 de plus). Un sac d'or que
  plus rien ne soutient se balance puis tombe ; tombe de deux etages ou
  plus, il s'ouvre et l'or vaut 500 points ; il ecrase ce qui est
  dessous (250 points par creature). Un sac se pousse a gauche ou a
  droite. Les taupes sortent du repaire (en bas a droite) et suivent les
  galeries ; certaines deviennent des foreuses qui creusent et mangent
  les pierres. Le tir (Espace) part dans la galerie et se recharge. La
  lanterne, qui parait au repaire quand la moitie des creatures sont
  vaincues, les effraie un moment : on peut alors les attraper (200,
  400, 800, 1600). Le niveau est fini quand toutes les pierres sont
  prises ou toutes les creatures vaincues. Trois vies, une de plus tous
  les 20000 points.

  Clavier : fleches (creuser), Espace (tirer), P (pause), F2 (nouvelle
  partie), F1 (regles).
  Parametres : /SEED:n ; /AUTO (l'excavatrice joue seule : demonstration) ;
  /LEVEL:n (niveau de depart).

  Parametres (demande 203) : /AUTO demarre en mode Demonstration ;
  /NOSOUND (sans les sons) ; /TEST (essais sans fenetre, resultat sur le
  port serie COM1).

  Sons (demande 203). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans le
  Billard et Othello : sans elle, ou sans carte son (MDMPLAY rend 5053,
  et le jeu cesse alors de l'appeler), le jeu reste muet et rien
  n'attend. Les sons sont fabriques en memoire au demarrage (8 bits,
  11025 Hz, aucun fichier) : notes en onde triangulaire et bruit
  (percussif ou filtre), additionnes dans un accumulateur puis ramenes
  sur 8 bits. Creuser (grattement de terre et note sourde, au plus un
  toutes les quatre tics tant que le foret entame la terre), chenilles
  dans une galerie deja creusee (petit cliquetis, un tous les cinq
  tics), tir (souffle qui monte), tir eteint contre la paroi, creature
  touchee par le tir (eclat et cri qui descend), creature ecrasee par un
  sac (choc sourd), sac qui se balance (grincements), sac qui tombe
  (sifflement qui descend), sac pose (choc), sac qui s'ouvre (choc et
  pieces), pierre ramassee (deux notes claires), huit pierres de suite
  (arpege), or ramasse (pieces), creature qui sort du repaire
  (grognement), lanterne qui parait, lanterne prise (carillon),
  creature attrapee sous la lanterne (note qui monte), vie
  supplementaire, debut de niveau, vie perdue (explosion et glissando),
  niveau fini (fanfare), partie finie (arpege descendant). Melange : les
  sons d'un tic sont places dans une ligne de temps (Live) et rejoues
  avec la fin des sons deja partis (MDM ne joue qu'un son a la fois ; au
  plus un depart tous les deux tics, tout de suite si rien ne jouait ;
  les deux tampons de sortie servent a tour de role) ; au plus trois sons
  par tic, les petits sons (creuser, chenilles, grincements, repaire,
  tir eteint) passant apres les autres. Partie -> Sons coupe ou remet
  les sons.

  Manette de jeu (demande 203, menu Manette) : GAMEPAD.DLL est chargee
  au demarrage par DosLoadModule et ses fonctions cherchees par nom ;
  sans elle, le menu Manette est grise (sauf "Etat de la manette...").
  GpPoll est appele a chaque tic. La croix, le chapeau ou le stick
  gauche (zone morte au centre ; l'axe le plus incline l'emporte)
  conduisent l'excavatrice tant qu'ils sont tenus : contrairement au
  clavier (Presentation Manager ne signale pas le relachement des
  touches), elle s'arrete a la case suivante quand on les lache ; une
  direction nouvellement poussee l'emporte sur celle deja tenue (pour
  tourner a un croisement). A ou B maintenu : tirer (un tir des qu'il
  est recharge) ; Start (Menu) : pause ; Affichage (View) : nouvelle
  partie ; X : demonstration ; A apres la fin : nouvelle partie.
  Vibration quand l'excavatrice est detruite (option Vibrations).

  Demonstration (demande 203, Partie -> Demonstration, ou D ; /AUTO) :
  l'excavatrice joue seule, au rythme du jeu : elle tire sur une
  creature dans l'axe d'une galerie, cherche le plus court chemin (en
  creusant) vers une pierre, l'or ou la lanterne en evitant les cases
  voisines d'une creature et celles sous un sac (sous un sac qui se
  balance ou tombe : toujours), poursuit les creatures effrayees par la
  lanterne, sinon s'eloigne des creatures. La partie finie, la suivante
  commence 4 s plus tard. Le titre devient "Excavateur - Demonstration"
  et la barre d'etat le rappelle. Un clic, une touche, un bouton (la
  croix ou le stick) de la manette, ou une commande du menu Partie
  l'arrete : une nouvelle partie commence.

  Reglages : EXCAVAT.INI, a cote de EXCAVAT.EXE (sons, manette,
  vibrations, numero de la manette, vitesse), lu au demarrage et ecrit a
  chaque changement ; sur le CD-ROM (lecture seule), l'ecriture echoue
  sans bruit. Pendant une boite de message, la minuterie est arretee. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_SPACE = $10; VK_LEFT = $15; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  VK_UP = $16; VK_PAUSE = $0D;
  CM_NEW = 101; CM_PAUSE = 102; CM_QUIT = 104;
  CM_SLOW = 201; CM_NORMAL = 202; CM_FAST = 203;
  CM_RULES = 301; CM_ABOUT = 302;
  { demande 203 : demonstration, sons, manette, commandes }
  CM_DEMO = 105; CM_SOUND = 106; CM_KEYS = 303;
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, stick (seuil : zone morte) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 12000;
  { demonstration : partie suivante apres 100 tics (4 s a la vitesse normale) }
  DemoWaitGame = 100;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025; MCIERR_NO_CARD = 5053; MaxSndTick = 3;
  SN_DIG = 0; SN_STEP = 1; SN_FIRE = 2; SN_FIZZ = 3; SN_HIT = 4; SN_CRUSH = 5; SN_WOBBLE = 6; SN_FALL = 7;
  SN_THUD = 8; SN_OPEN = 9; SN_GEM = 10; SN_CHAIN = 11; SN_GOLD = 12; SN_SPAWN = 13; SN_LAMPON = 14;
  SN_LAMP = 15; SN_EAT = 16; SN_LIFE = 17; SN_START = 18; SN_DIE = 19; SN_LEVEL = 20; SN_OVER = 21;
  NSnd = 22;
  AccMax = 16000; LiveMax = 44100;
  BW = 456; BH = 400; OX = 8; OY = 8;
  PnX = 472; PW = 146;
  CWant = 624; CHWant = 436;
  MaxDirty = 200; MaxSpr = 100;
  { grille : 15 x 11 cases de 30 pixels, sous la surface }
  GC = 15; GR = 11; CS = 30; FX0 = 3; FY0 = 52; NCell = 165;
  MaxMon = 8; MaxBag = 16; MaxPart = 90;
  D_UP = 1; D_DOWN = 2; D_LEFT = 3; D_RIGHT = 4;
  B_NONE = 0; B_REST = 1; B_WOB = 2; B_FALL = 3; B_SLIDE = 4; B_GOLD = 5;
  S_PLAY = 1; S_DIE = 2; S_PAUSE = 3; S_OVER = 4; S_LEVEL = 5;
  { couleurs de l'image (palette en vraies couleurs) }
  C_BLACK = 0; C_WHITE = 1; C_SKY1 = 2; C_SKY2 = 3; C_SKY3 = 4; C_SUN = 5; C_SUNL = 6; C_HILL = 7; C_HILL2 = 8;
  C_GRASS = 9; C_GRASSD = 10; C_GRASSL = 11; C_E1 = 12; C_E1D = 13; C_E1L = 14; C_E2 = 15; C_E2D = 16;
  C_E2L = 17; C_E3 = 18; C_E3D = 19; C_E3L = 20; C_E4 = 21; C_E4D = 22; C_E4L = 23; C_ROCK = 24; C_ROCKD = 25;
  C_ROCKL = 26; C_BED = 27; C_BEDD = 28; C_BEDL = 29; C_TUN = 30; C_TUN2 = 31; C_RIM = 32; C_WOOD = 33;
  C_WOODD = 34; C_WOODL = 35; C_GEML = 36; C_GEM = 37; C_GEMD = 38; C_GEMW = 39; C_SACK = 40; C_SACKD = 41;
  C_SACKL = 42; C_ROPE = 43; C_GOLD = 44; C_GOLDD = 45; C_GOLDL = 46; C_YEL = 47; C_YELD = 48; C_YELL = 49;
  C_TREAD = 50; C_TREADL = 51; C_STEEL = 52; C_STEELD = 53; C_STEELL = 54; C_GLASS = 55; C_BEACON = 56;
  C_FUR = 57; C_FURD = 58; C_FURL = 59; C_NOSE = 60; C_EYE = 61; C_HELM = 62; C_HELMD = 63; C_SCARE = 64;
  C_SCARED = 65; C_SCAREL = 66; C_FIRE = 67; C_FIREC = 68; C_FIRED = 69; C_LAMP = 70; C_BANNER = 71;
  C_BANNERE = 72; C_RED = 73; C_GREEN = 74; C_YELLOW = 75; C_CAVE = 76; C_CAVEE = 77; C_DUST = 78;
  C_SHADOW = 79;
  NPal = 80;
  Pal : Array[0..NPal - 1] Of LongInt = (
    $000000, $FFFFFF, $7DB4E6, $9CCAF0, $C4E2F6, $FFE680, $FFF6CC, $6E9A6E, $557F58, $3CA03C,
    $2A7A2E, $74CC5E, $C8A064, $AE8850, $DCB884, $A8784A, $8E643C, $BE9062, $8C5A3C, $744830,
    $A26E4C, $6A5040, $564034, $806452, $8C8C8C, $646464, $B4B4B4, $50505A, $3C3C46, $6E6E78,
    $2A1C12, $34241A, $4A3020, $8B5A2B, $5E3A1A, $B07840, $78F0A0, $28C864, $148C46, $FFFFFF,
    $C8A46E, $9C7A48, $E6C88C, $6E4A28, $FFD23C, $C8962A, $FFF08C, $F5C81E, $C8961E, $FFE678,
    $28282D, $5A5A64, $A0A5AF, $6E737D, $D2D7E1, $64B4DC, $FF3C28, $7D7068, $5A4E48, $9C8E84,
    $FF8CA0, $101010, $D23C28, $961E14, $78A0FF, $4664C8, $B4C8FF, $FFB43C, $FFF0B4, $FF6414,
    $50C8FF, $1E1E3C, $FFD23C, $FF5050, $50DC78, $FFE650, $140E0C, $8C4628, $C8B496, $1E140C);
  { lutins de 24 x 24 (index de la palette ; 0 : transparent) : excavatrice, taupe (deux pas),
    foreuse, pierre precieuse, sac d'or }
  SP_DIG = 0; SP_MOLE1 = 1; SP_MOLE2 = 2; SP_DRILL = 3; SP_GEM = 4; SP_SACK = 5; NSprite = 6;
  SprB : Array[0..NSprite * 576 - 1] Of Byte = (
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,56,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,47,47,47,47,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,47,55,55,55,1,47,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,47,55,55,55,55,47,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,47,55,55,55,55,47,0,0,0,0,0,0,0,0,0,0,53,0,0,0,0,0,0,0,47,47,47,47,47,47,47,47,47,47,47,
    47,47,48,0,53,52,53,0,0,0,0,0,49,49,49,49,49,49,49,49,49,49,49,49,49,49,47,48,53,52,54,53,0,0,0,0,
    47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,48,53,52,54,52,53,0,0,0,47,47,47,47,47,47,47,47,47,47,47,47,
    47,47,47,48,53,52,54,52,52,53,0,0,47,48,48,48,48,48,48,48,48,48,48,48,48,48,47,48,53,52,54,52,52,52,53,0,
    47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,48,53,52,54,52,52,52,52,53,48,48,48,48,48,48,48,48,48,48,48,48,
    48,48,48,48,53,52,54,52,52,52,53,0,0,53,52,52,52,52,52,52,52,52,52,52,52,52,53,0,53,52,54,52,52,53,0,0,
    0,50,50,50,50,50,50,50,50,50,50,50,50,50,50,50,0,53,52,52,53,0,0,0,50,51,50,50,51,50,50,51,50,50,51,50,
    50,51,50,50,50,0,53,53,0,0,0,0,50,51,51,51,51,51,51,51,51,51,51,51,51,51,51,51,50,0,0,0,0,0,0,0,
    50,50,51,50,50,51,50,50,51,50,50,51,50,50,51,50,50,0,0,0,0,0,0,0,0,50,50,50,50,50,50,50,50,50,50,50,
    50,50,50,50,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,58,58,58,58,58,58,58,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,58,58,57,57,57,57,57,57,57,58,58,0,0,0,0,0,0,0,0,0,0,0,0,58,57,57,59,57,57,57,
    57,57,57,57,57,58,0,0,0,0,0,0,0,0,0,0,58,57,59,59,57,57,57,57,57,57,57,57,57,57,58,0,0,0,0,0,
    0,0,0,58,57,59,57,57,57,57,57,57,57,57,57,57,1,61,57,58,0,0,0,0,0,0,0,58,57,57,57,57,57,57,57,57,
    57,57,57,57,61,61,57,57,58,0,0,0,0,0,58,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,60,60,0,
    0,0,58,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,60,60,60,0,0,58,57,57,57,57,57,57,57,57,57,
    57,57,57,57,57,57,57,57,57,58,60,0,0,0,58,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,58,0,0,
    0,0,0,58,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,58,0,0,0,0,0,0,0,58,58,57,57,57,57,57,57,
    57,57,57,57,57,57,58,58,0,0,0,0,0,0,0,0,0,60,60,0,58,58,58,58,58,58,58,58,0,60,60,0,0,0,0,0,
    0,0,0,0,60,0,60,0,0,0,0,0,0,0,0,0,60,0,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,58,58,58,58,58,58,58,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,58,58,57,57,57,57,57,57,57,58,58,0,0,0,0,0,0,0,0,0,0,0,0,58,57,57,59,57,57,57,
    57,57,57,57,57,58,0,0,0,0,0,0,0,0,0,0,58,57,59,59,57,57,57,57,57,57,57,57,57,57,58,0,0,0,0,0,
    0,0,0,58,57,59,57,57,57,57,57,57,57,57,57,57,1,61,57,58,0,0,0,0,0,0,0,58,57,57,57,57,57,57,57,57,
    57,57,57,57,61,61,57,57,58,0,0,0,0,0,58,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,60,60,0,
    0,0,58,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,60,60,60,0,0,58,57,57,57,57,57,57,57,57,57,
    57,57,57,57,57,57,57,57,57,58,60,0,0,0,58,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,58,0,0,
    0,0,0,58,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,58,0,0,0,0,0,0,0,58,58,57,57,57,57,57,57,
    57,57,57,57,57,57,58,58,0,0,0,0,0,0,0,0,0,0,0,60,60,0,58,58,58,58,58,58,0,60,60,0,0,0,0,0,
    0,0,0,0,0,0,60,0,60,0,0,0,0,0,0,0,60,0,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,63,62,62,62,62,62,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,62,62,62,62,
    62,62,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,62,62,62,62,62,62,62,70,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,63,63,63,63,63,63,63,63,63,70,70,0,0,0,0,0,0,0,0,0,0,0,0,0,58,58,57,57,57,57,
    57,57,57,58,58,0,0,0,0,0,0,0,0,0,0,0,0,58,57,57,59,57,57,57,57,57,57,57,57,58,0,0,0,0,0,0,
    0,0,0,0,58,57,59,59,57,57,57,57,57,57,57,57,57,57,58,0,0,0,0,0,0,0,0,58,57,59,57,57,57,57,57,57,
    57,57,57,57,1,61,57,58,0,0,0,0,0,0,0,58,57,57,57,57,57,57,57,57,57,57,57,57,61,61,57,57,58,53,53,0,
    0,0,58,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,53,52,54,0,0,58,57,57,57,57,57,57,57,57,57,
    57,57,57,57,57,57,57,57,57,52,54,52,0,0,58,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,53,52,54,
    0,0,58,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,57,58,53,53,0,0,0,58,57,57,57,57,57,57,57,57,
    57,57,57,57,57,57,57,57,58,0,0,0,0,0,0,0,58,58,57,57,57,57,57,57,57,57,57,57,57,57,58,58,0,0,0,0,
    0,0,0,0,0,60,60,0,58,58,58,58,58,58,58,58,0,60,60,0,0,0,0,0,0,0,0,0,60,0,60,0,0,0,0,0,
    0,0,0,0,60,0,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,36,36,36,36,36,36,
    36,36,36,36,36,36,0,0,0,0,0,0,0,0,0,0,0,36,36,39,36,36,36,36,36,36,36,36,36,36,37,0,0,0,0,0,
    0,0,0,0,36,36,39,39,36,36,36,36,36,36,36,36,36,36,37,37,0,0,0,0,0,0,0,36,36,36,36,36,37,37,37,37,
    37,37,37,37,37,36,36,36,38,0,0,0,0,0,36,36,36,36,37,37,37,37,37,37,37,37,37,37,37,37,37,36,36,38,38,0,
    0,0,38,36,36,37,37,37,37,37,37,37,37,37,37,37,37,37,37,37,37,38,38,0,0,0,0,38,38,37,37,37,37,37,37,37,
    37,37,37,37,37,37,37,37,37,38,0,0,0,0,0,0,38,38,37,37,37,37,37,37,37,37,37,37,37,37,37,38,38,0,0,0,
    0,0,0,0,0,38,38,38,37,37,37,37,37,37,37,37,37,38,38,38,0,0,0,0,0,0,0,0,0,0,0,38,38,38,38,37,
    37,37,37,38,38,38,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,38,38,38,38,38,38,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,43,43,0,0,43,43,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,43,43,43,43,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,41,40,
    40,40,40,41,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,43,43,43,43,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,41,42,40,40,40,41,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,41,40,42,40,
    40,40,40,40,41,0,0,0,0,0,0,0,0,0,0,0,0,0,41,41,42,42,40,40,40,40,40,40,40,41,41,0,0,0,0,0,
    0,0,0,0,0,41,40,42,42,40,40,40,40,40,40,40,40,40,40,41,0,0,0,0,0,0,0,0,41,40,42,40,40,40,40,44,
    44,44,44,40,40,40,40,40,41,0,0,0,0,0,0,0,41,40,42,40,40,40,44,46,44,44,44,45,40,40,40,40,41,0,0,0,
    0,0,0,41,40,42,40,40,40,40,44,46,44,45,45,44,40,40,40,40,40,41,0,0,0,0,0,41,40,42,40,40,40,40,44,46,
    44,40,40,40,40,40,40,40,40,41,0,0,0,0,0,41,40,40,40,40,40,40,44,46,44,45,45,44,40,40,40,40,41,41,0,0,
    0,0,0,41,40,40,40,40,40,40,40,44,44,44,44,45,40,40,40,40,41,41,0,0,0,0,0,0,41,40,40,40,40,40,40,40,
    45,45,45,45,40,40,40,41,41,0,0,0,0,0,0,0,41,41,40,40,40,40,40,40,40,40,40,40,40,40,41,41,41,0,0,0,
    0,0,0,0,0,41,41,41,40,40,40,40,40,40,40,40,41,41,41,41,0,0,0,0,0,0,0,0,0,0,0,41,41,41,41,41,
    41,41,41,41,41,41,41,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0);
  { niveaux (15 x 11) : 0 terre, 1 galerie, 2 pierre precieuse, 3 sac d'or, 4 depart, 5 repaire }
  NLev = 8;
  LevB : Array[0..NLev * 165 - 1] Of Byte = (
    4,1,1,1,1,0,0,3,0,0,0,0,3,0,0,0,0,0,1,0,2,2,0,0,2,2,0,0,0,0,0,3,0,1,0,2,2,0,0,2,2,0,0,3,0,
    0,0,0,1,0,2,2,0,0,2,2,0,0,0,0,0,0,0,1,1,1,1,1,1,0,0,0,0,0,0,0,0,3,0,0,0,0,1,0,0,2,2,2,0,0,
    0,2,2,2,0,0,0,1,0,0,2,2,2,0,3,0,2,2,2,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,3,0,0,1,1,1,1,1,1,0,0,
    0,0,2,2,0,0,0,0,0,0,3,0,1,0,0,0,0,2,2,0,0,0,0,0,0,0,0,1,1,5,4,1,1,1,1,1,0,0,0,3,0,0,2,2,0,
    0,0,0,0,0,1,0,0,2,2,2,0,2,2,0,0,3,0,0,0,1,0,0,2,2,2,0,0,0,0,0,0,2,2,0,1,0,0,0,0,0,3,0,0,0,
    0,0,2,2,0,1,1,1,1,1,1,1,0,0,0,0,0,2,2,0,0,0,0,3,0,0,1,0,0,0,0,0,0,0,0,0,0,2,2,2,0,1,0,3,0,
    0,0,3,0,0,0,0,2,2,2,0,1,0,0,0,0,2,2,0,0,0,0,2,2,2,0,1,0,0,0,0,2,2,0,0,3,0,0,0,0,0,1,1,1,1,
    0,0,0,0,0,0,0,0,0,0,0,0,0,1,5,4,1,0,0,0,0,0,3,0,0,0,0,0,3,0,0,1,0,2,2,0,0,0,0,0,2,2,0,0,0,
    0,1,0,2,2,0,0,3,0,0,2,2,0,0,0,0,1,0,2,2,0,0,0,0,0,2,2,0,0,0,0,1,1,1,1,1,1,0,1,1,1,1,1,0,0,
    0,0,0,0,3,0,1,0,1,0,0,0,1,0,0,0,0,2,2,2,0,1,0,1,0,3,0,1,0,0,0,0,2,2,2,0,1,1,1,0,0,0,1,0,0,
    0,0,2,2,2,0,0,0,3,0,0,0,1,0,0,0,3,0,0,0,0,0,0,2,2,2,0,1,0,0,0,0,0,0,0,0,0,0,2,2,2,0,1,1,5,
    4,1,1,1,3,0,0,2,2,0,0,3,0,0,0,0,0,0,1,0,0,0,2,2,0,0,0,0,0,0,0,2,2,1,0,3,0,2,2,0,0,2,2,2,0,
    0,2,2,1,0,0,0,0,0,0,0,2,2,2,0,0,2,2,1,1,1,1,1,0,3,0,0,0,0,0,0,0,0,0,3,0,0,1,0,0,0,3,0,0,0,
    0,0,2,2,0,0,0,1,0,0,2,2,0,0,0,0,0,2,2,0,0,0,1,1,1,1,1,1,0,0,0,0,2,2,0,3,0,0,0,0,0,0,1,0,0,
    0,0,0,0,0,0,2,2,2,2,0,0,1,0,3,0,0,3,0,0,0,2,2,2,2,0,0,1,1,5,4,1,1,1,1,1,1,1,1,1,1,0,0,0,0,
    0,2,0,2,0,2,0,2,0,2,1,0,3,0,0,0,0,3,0,0,0,3,0,0,0,1,0,0,0,0,0,2,0,2,0,2,0,2,0,2,1,0,2,2,0,
    0,0,0,0,0,0,0,0,0,0,1,0,2,2,0,0,3,0,0,2,2,2,0,0,0,1,0,0,0,0,0,0,0,0,2,2,2,0,0,3,1,0,0,3,0,
    0,0,0,0,2,2,2,0,0,0,1,0,0,0,0,0,0,3,0,0,0,0,0,0,0,1,0,2,2,0,0,2,2,0,0,3,0,0,2,2,1,0,2,2,0,
    0,2,2,0,0,0,0,0,2,2,1,1,1,1,5,4,1,0,0,3,0,0,0,3,0,0,0,3,0,0,0,1,0,2,2,2,0,2,2,2,0,2,2,2,0,
    0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,1,1,0,1,1,1,1,1,1,0,0,0,0,0,0,0,1,0,1,0,0,0,0,1,0,
    0,3,0,2,2,0,1,0,1,0,2,2,0,1,0,0,0,0,2,2,0,1,0,1,0,2,2,0,1,0,0,0,0,2,2,0,1,1,1,0,2,2,0,1,0,
    0,3,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,2,2,2,0,0,3,0,0,2,2,2,1,0,0,0,2,2,2,0,0,0,0,0,2,2,2,1,5,
    4,1,0,0,0,0,2,2,2,0,0,0,0,3,0,0,1,0,3,0,0,2,2,2,0,3,0,0,0,0,0,1,0,0,0,0,2,2,2,0,0,0,0,0,0,
    0,1,0,2,2,0,0,0,0,0,2,2,0,3,0,0,1,0,2,2,0,3,0,3,0,2,2,0,0,0,0,1,0,2,2,0,0,0,0,0,2,2,0,0,0,
    0,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,3,0,0,0,0,0,0,1,0,0,0,2,2,0,2,2,2,2,0,2,2,0,1,0,
    0,0,2,2,0,2,2,2,2,0,2,2,0,1,0,0,3,0,0,0,0,0,0,0,0,0,0,0,1,5,4,1,1,1,0,3,0,0,3,0,0,3,0,0,0,
    0,0,0,1,0,0,0,0,0,0,0,0,0,2,2,0,2,0,1,0,2,2,2,2,2,0,0,0,2,2,0,2,0,1,0,0,0,0,0,0,0,0,0,2,2,
    0,2,0,1,1,1,1,1,0,3,0,0,0,0,0,0,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,2,2,2,0,0,1,0,0,2,2,2,0,0,
    0,0,2,2,2,0,0,1,0,0,2,2,2,0,3,0,0,3,0,0,0,0,1,1,1,1,1,1,0,0,0,2,2,0,0,3,0,0,0,0,0,0,1,0,0,
    0,2,2,0,0,0,0,0,0,0,0,0,1,1,5);
  { pierres de chaque niveau : claire, moyenne, sombre }
  GemSet : Array[0..14] Of LongInt = (
    $78F0A0, $28C864, $148C46,
    $FF8CA0, $DC2846, $961432,
    $8CB4FF, $2864DC, $143C96,
    $D2A0FF, $9650DC, $64289C,
    $FFE08C, $F0A028, $B46E14);

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Back, Ground : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  DX1, DY1, DX2, DY2 : Array[0..MaxDirty - 1] Of LongInt;
  SX1, SY1, SX2, SY2 : Array[0..MaxSpr - 1] Of LongInt;
  NDirty, NSpr : LongInt;
  { grille : pierres, cases creusees, passages ouverts (vers la droite,
    vers le bas) }
  Gem, Dug, EH, EV : Array[0..NCell - 1] Of Byte;
  Dist, Que, Par : Array[0..NCell - 1] Of LongInt;
  { sacs d'or }
  BagX, BagY, BagS, BagT, BagF, BagD : Array[0..MaxBag - 1] Of LongInt;
  NBag : LongInt;
  { creatures : 1 taupe, 2 foreuse ; vivante 1, sortant du repaire 2 }
  MonX, MonY, MonD, MonK, MonA, MonT, MonAcc, MonF, MonLc, MonLr : Array[0..MaxMon - 1] Of LongInt;
  { excavatrice }
  PlX, PlY, PDir, PFace, PWant, PLc, PLr, Pushing, StartC, StartR, LairC, LairR : LongInt;
  { tir }
  FirX, FirY, FirD, FirOn, FireCool, FireMax : LongInt;
  LampOn, LampT, LampDone, BonusT, BonusMax, EatChain : LongInt;
  { eclats }
  QX, QY, QVX, QVY, QLife, QCol : Array[0..MaxPart - 1] Of LongInt;
  Level, Lives, Score, Best, NextLife, MonLeft, MonTotal, MonKilled, SpawnT, GemsLeft, Chain, ChainT : LongInt;
  State, Wait, Seed, AutoAll, Tick, SpeedMs, KeyDir, KeyNew, StartLevel0 : LongInt;
  { demande 203 : essais, boites de message, creuser / rouler (sons),
    compteurs des essais }
  TestMode, InDlg, CarveCnt, PDug, PMoved, DigCool, StepCool, LastEnd, RumbleN, NDeaths, NLevels : LongInt;
  NShots, NKills, PadLock : LongInt;
  Banner, Banner2, Msg : String;
  BannerC : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..1023] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;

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
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';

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
{ Sons : fabriques en memoire (8 bits, 11025 Hz), melanges, joues par   }
{ MDM.DLL (demande 203)                                                 }
{ ==================================================================== }

Var
  SndBuf : Array[0..119999] Of Byte;    { les sons de base, a la suite }
  SndOfs, SndLen : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SoundOn, MdmFn, NoiseR, LpPrev : LongInt;
  Acc : Array[0..AccMax - 1] Of LongInt; { accumulateur d'un son en fabrication }
  AccLen : LongInt;
  { ligne de temps du melange : l'indice 0 est le dernier depart de MDM
    (LiveTicks tics plus tot) ; LiveEnd : fin des sons places }
  Live : Array[0..LiveMax - 1] Of LongInt;
  LiveOut : Array[0..2 * LiveMax - 1] Of Byte;  { deux tampons joues a tour de role }
  LiveEnd, LiveTicks, LivePend, LiveMin, LiveCur, LiveLen, LivePeak, LivePlays, LiveFresh : LongInt;
  SndTick, SndDrop : LongInt;                  { sons places pendant ce tic ; petits sons refuses }
  SndCount : Array[0..NSnd - 1] Of LongInt;    { sons places (essais) }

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
  AccLen := SndRate * Ms Div 1000;
  If AccLen > AccMax Then AccLen := AccMax;
  For K := 0 To AccLen - 1 Do Acc[K] := 0;
End;

{ ajoute une note (ou un bruit) a l'accumulateur, a AtMs, pendant Ms ;
  frequence de F1 a F2 ; Kind : 0 note percussive (decroissance rapide),
  1 note tenue (attaque, puis extinction sur le dernier tiers), 2 bruit
  percussif, 3 souffle (bruit filtre qui monte puis descend), 4 bruit
  filtre percussif (choc sourd, terre) }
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
      { souffle : enveloppe en cloche }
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
        { filtre passe-bas (moyenne glissante) : bruit plus doux }
        LpPrev := (LpPrev * 3 + V * 2) Div 4;
        V := LpPrev;
      End;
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

{ une piece qui tinte }
Procedure Coin(At, F, Vol : LongInt);
Begin
  AccTone(At, 30, F, F, Vol, 0);
  AccTone(At, 22, F * 3 Div 2, F * 3 Div 2, Vol Div 2, 0);
End;

Procedure MakeSounds;
Var K : LongInt;
Begin
  NSndBuf := 0; NoiseR := 7919; LpPrev := 0;
  { creuser : grattement de terre (bruit filtre), note sourde, second grain }
  AccClear(120);
  AccTone(0, 70, 0, 0, 85, 4);
  AccTone(0, 80, 150, 95, 60, 0);
  AccTone(55, 55, 0, 0, 60, 4);
  AccBake(SN_DIG);
  { chenilles dans une galerie : petit cliquetis }
  AccClear(50);
  AccTone(0, 10, 0, 0, 40, 2);
  AccTone(0, 30, 330, 270, 55, 0);
  AccTone(22, 20, 300, 260, 35, 0);
  AccBake(SN_STEP);
  { tir : souffle qui monte et note qui s'eleve }
  AccClear(230);
  AccTone(0, 200, 0, 0, 60, 3);
  AccTone(0, 150, 320, 1400, 75, 1);
  AccTone(60, 120, 640, 2400, 30, 0);
  AccBake(SN_FIRE);
  { tir eteint contre la paroi : petite bouffee }
  AccClear(80);
  AccTone(0, 70, 0, 0, 55, 3);
  AccTone(0, 40, 260, 180, 40, 0);
  AccBake(SN_FIZZ);
  { creature touchee : eclat, cri qui descend }
  AccClear(280);
  AccTone(0, 60, 0, 0, 95, 4);
  AccTone(0, 50, 1500, 1800, 60, 0);
  AccTone(30, 220, 950, 260, 85, 1);
  AccBake(SN_HIT);
  { creature ecrasee : choc sourd, petit cri etouffe }
  AccClear(320);
  AccTone(0, 120, 0, 0, 115, 4);
  AccTone(0, 220, 130, 55, 110, 0);
  AccTone(25, 70, 1250, 800, 50, 0);
  AccBake(SN_CRUSH);
  { sac qui se balance : trois grincements }
  AccClear(320);
  For K := 0 To 2 Do
  Begin
    AccTone(K * 100, 70, 560 - (K Mod 2) * 80, 500 - (K Mod 2) * 80, 45, 1);
    AccTone(K * 100, 12, 0, 0, 30, 2);
  End;
  AccBake(SN_WOBBLE);
  { sac qui tombe : sifflement qui descend }
  AccClear(320);
  AccTone(0, 310, 950, 320, 55, 1);
  AccTone(0, 300, 0, 0, 25, 3);
  AccBake(SN_FALL);
  { sac pose : choc }
  AccClear(220);
  AccTone(0, 90, 0, 0, 105, 4);
  AccTone(0, 180, 115, 70, 110, 0);
  AccBake(SN_THUD);
  { sac qui s'ouvre : choc, puis des pieces qui roulent }
  AccClear(460);
  AccTone(0, 70, 0, 0, 100, 4);
  AccTone(0, 130, 105, 70, 100, 0);
  For K := 0 To 6 Do Coin(60 + K * 50, 2500 + (K Mod 3) * 380, 60 - K * 6);
  AccBake(SN_OPEN);
  { pierre ramassee : deux notes claires (mi, si) }
  AccClear(220);
  AccTone(0, 70, 1319, 1319, 80, 0);
  AccTone(50, 160, 1976, 1976, 85, 0);
  AccTone(50, 90, 3951, 3951, 25, 0);
  AccBake(SN_GEM);
  { huit pierres de suite : arpege de do }
  AccClear(520);
  AccTone(0, 90, 1047, 1047, 65, 1);
  AccTone(85, 90, 1319, 1319, 65, 1);
  AccTone(170, 90, 1568, 1568, 65, 1);
  AccTone(255, 260, 2093, 2093, 70, 1);
  AccTone(255, 260, 1047, 1047, 30, 1);
  AccBake(SN_CHAIN);
  { or ramasse : pieces qui tintent en montant }
  AccClear(380);
  For K := 0 To 7 Do Coin(K * 40, 2200 + K * 160, 70 - K * 4);
  AccTone(0, 30, 0, 0, 30, 2);
  AccBake(SN_GOLD);
  { creature qui sort du repaire : grognement }
  AccClear(180);
  AccTone(0, 170, 85, 135, 55, 1);
  AccTone(0, 160, 0, 0, 35, 3);
  AccBake(SN_SPAWN);
  { lanterne qui parait : deux notes de cloche }
  AccClear(260);
  AccTone(0, 120, 1175, 1175, 60, 0);
  AccTone(110, 150, 1568, 1568, 60, 0);
  AccBake(SN_LAMPON);
  { lanterne prise : carillon et note tenue }
  AccClear(520);
  For K := 0 To 3 Do AccTone(K * 60, 140, 1568 + K * 523, 1568 + K * 523, 55, 0);
  AccTone(0, 500, 784, 784, 35, 1);
  AccBake(SN_LAMP);
  { creature attrapee sous la lanterne : note qui monte, puis aigue }
  AccClear(220);
  AccTone(0, 120, 400, 1600, 75, 1);
  AccTone(115, 90, 1600, 1600, 60, 0);
  AccBake(SN_EAT);
  { vie supplementaire : sol si re sol }
  AccClear(420);
  AccTone(0, 90, 784, 784, 65, 1);
  AccTone(90, 90, 988, 988, 65, 1);
  AccTone(180, 90, 1175, 1175, 65, 1);
  AccTone(270, 140, 1568, 1568, 65, 1);
  AccBake(SN_LIFE);
  { debut de niveau : do mi sol }
  AccClear(260);
  AccTone(0, 80, 523, 523, 65, 0);
  AccTone(75, 80, 659, 659, 65, 0);
  AccTone(150, 110, 784, 784, 65, 0);
  AccBake(SN_START);
  { vie perdue : explosion, glissando qui descend en tremblant }
  AccClear(820);
  AccTone(0, 220, 0, 0, 120, 4);
  AccTone(0, 120, 0, 0, 60, 2);
  For K := 0 To 5 Do AccTone(80 + K * 120, 120, 620 - K * 90, 560 - K * 90, 75, 1);
  AccBake(SN_DIE);
  { niveau fini : sol do mi sol, puis accord de do tenu }
  AccClear(1200);
  AccTone(0, 110, 392, 392, 70, 1);
  AccTone(110, 110, 523, 523, 70, 1);
  AccTone(220, 110, 659, 659, 70, 1);
  AccTone(330, 160, 784, 784, 70, 1);
  AccTone(500, 680, 1047, 1047, 45, 1);
  AccTone(500, 680, 784, 784, 28, 1);
  AccTone(500, 680, 523, 523, 28, 1);
  AccBake(SN_LEVEL);
  { partie finie : arpege descendant, plus lent }
  AccClear(1300);
  AccTone(0, 200, 523, 523, 65, 1);
  AccTone(210, 200, 440, 440, 65, 1);
  AccTone(420, 200, 349, 349, 65, 1);
  AccTone(630, 200, 294, 294, 65, 1);
  AccTone(840, 440, 196, 196, 70, 1);
  AccBake(SN_OVER);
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

{ temps ecoule depuis le dernier depart de MDM (echantillons ; un tic
  dure SpeedMs) }
Function LiveNow : LongInt;
Begin
  LiveNow := LiveTicks * SpeedMs * SndRate Div 1000;
End;

{ petit son : refuse quand le tic en a deja trois }
Function SndSmall(N : LongInt) : Boolean;
Begin
  SndSmall := (N = SN_DIG) Or (N = SN_STEP) Or (N = SN_WOBBLE) Or (N = SN_SPAWN) Or (N = SN_FIZZ);
End;

{ place le son N dans le melange, DelayMs apres maintenant, au volume
  Vol (256 : plein) ; SndFlush le fait entendre }
Procedure SndAt(N, DelayMs, Vol : LongInt);
Var K, At, I : LongInt;
Begin
  If (N < 0) Or (N >= NSnd) Then Exit;
  If (SoundOn = 0) Or ((MdmFn = 0) And (TestMode = 0)) Or (SndLen[N] = 0) Then Exit;
  If (SndTick >= MaxSndTick) And SndSmall(N) Then
  Begin
    Inc(SndDrop);
    Exit;
  End;
  Inc(SndTick);
  Inc(SndCount[N]);
  If Vol > 256 Then Vol := 256;
  If Vol <= 0 Then Exit;
  { plus rien ne joue : la ligne de temps repart de maintenant }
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

{ joue le melange a partir de maintenant (avec la fin des sons deja
  partis) ; l'indice 0 devient maintenant }
Procedure SndFlush;
Var S, K, V, L, Base, Pk : LongInt;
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
  Base := LiveCur * LiveMax; Pk := 0;
  For K := 0 To L - 1 Do
  Begin
    V := Live[K];
    If V > 127 Then V := 127;
    If V < -127 Then V := -127;
    If Abs(V) > Pk Then Pk := Abs(V);
    LiveOut[Base + K] := 128 + V;
  End;
  LiveLen := L; LivePeak := Pk; Inc(LivePlays);
  If (TestMode = 0) And (MdmFn <> 0) And (L > 0) Then
  Begin
    { sans carte son, MDM rend 5053 : on cesse de l'appeler }
    If MdmPlay(LongInt(@LiveOut[Base]), L, SndRate, 8, 1) = MCIERR_NO_CARD Then MdmFn := 0;
    LiveCur := 1 - LiveCur;
  End;
End;

{ un son au plein volume, joue au plus tard au tic suivant }
Procedure Snd(N : LongInt);
Begin
  SndAt(N, 0, 256);
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la (demande 203)     }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT, PadDir, PadMove, PadOwn : LongInt;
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

{ coupe les vibrations en cours }
Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) Then Dummy := GpCall(FnRumble, PadIdx, 0, 0);
  RumbleT := 0;
End;

{ vibration de T tics ; rien pendant la demonstration }
Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (AutoAll <> 0) Then Exit;
  Inc(RumbleN);
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T;
End;



Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';

Procedure WrL(A, V : LongInt);
Begin
  WrW(A, V And $FFFF);
  WrW(A + 2, (V Shr 16) And $FFFF);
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

{ boite de message : la minuterie est arretee pendant qu'elle est
  ouverte (sinon PM redessine sans arret), les vibrations coupees }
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
{ Image en memoire (8 bits, palette en vraies couleurs) : fond fixe     }
{ (Back), image affichee (Fb), rectangles a recopier (GpiDrawBits)      }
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

{ ellipse pleine de centre (Cx, Cy) }
Procedure Ell(Cx, Cy, Rx, Ry, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -Ry To Ry Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) * Ry * Ry + Dy * Dy * Rx * Rx <= Rx * Rx * Ry * Ry + Rx * Ry Do Inc(W);
    Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

Procedure FDisc(Cx, Cy, R, C : LongInt);
Begin
  If R <= 0 Then Pix(Cx, Cy, C) Else Ell(Cx, Cy, R, R, C);
End;

Procedure DLine(X1, Y1, X2, Y2, C : LongInt);
Var N, K, Dx, Dy : LongInt;
Begin
  Dx := X2 - X1; Dy := Y2 - Y1;
  N := Abs(Dx);
  If Abs(Dy) > N Then N := Abs(Dy);
  If N = 0 Then
  Begin
    Pix(X1, Y1, C);
    Exit;
  End;
  For K := 0 To N Do Pix(X1 + (Dx * K) Div N, Y1 + (Dy * K) Div N, C);
End;

{ trait epais (carre de cote 2T + 1 le long du trait) }
Procedure TLine(X1, Y1, X2, Y2, T, C : LongInt);
Var N, K, Dx, Dy, X, Y : LongInt;
Begin
  Dx := X2 - X1; Dy := Y2 - Y1;
  N := Abs(Dx);
  If Abs(Dy) > N Then N := Abs(Dy);
  If N = 0 Then N := 1;
  For K := 0 To N Do
  Begin
    X := X1 + (Dx * K) Div N; Y := Y1 + (Dy * K) Div N;
    Rect(X - T, Y - T, X + T, Y + T, C);
  End;
End;

{ texte dans l'image (police 8 x FontH du VGA ; Sc : 1 ou 2) }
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
          Else Rect(X + (I - 1) * 16 + K * 2, Y + R * 2, X + (I - 1) * 16 + K * 2 + 1, Y + R * 2 + 1, C);
        End;
    End;
End;

{ texte avec une ombre d'un pixel }
Procedure FbTextSh(X, Y : LongInt; S : String; C, Sh, Sc : LongInt);
Begin
  FbText(X + 1, Y + 1, S, Sh, Sc);
  FbText(X, Y, S, C, Sc);
End;

{ --- fond fixe --- }
Procedure SaveBack;
Begin
  Move(Fb, Back, SizeOf(Fb));
End;

Procedure RestoreRect(X1, Y1, X2, Y2 : LongInt);
Var Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW + X1;
    Move(Back[B], Fb[B], X2 - X1 + 1);
  End;
End;

{ --- rectangles a recopier --- }
Procedure AddDirty(X1, Y1, X2, Y2 : LongInt);
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  If NDirty >= MaxDirty Then
  Begin
    NDirty := 1;
    DX1[0] := 0; DY1[0] := 0; DX2[0] := BW - 1; DY2[0] := BH - 1;
    Exit;
  End;
  DX1[NDirty] := X1; DY1[NDirty] := Y1; DX2[NDirty] := X2; DY2[NDirty] := Y2;
  Inc(NDirty);
End;

Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := OX + X1; P[1] := CH - OY - 1 - Y2; P[2] := OX + X2 + 1; P[3] := CH - OY - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ --- objets mobiles : effaces (fond fixe) puis redessines --- }
Procedure SprBegin;
Var K : LongInt;
Begin
  For K := 0 To NSpr - 1 Do
  Begin
    RestoreRect(SX1[K], SY1[K], SX2[K], SY2[K]);
    AddDirty(SX1[K], SY1[K], SX2[K], SY2[K]);
  End;
  NSpr := 0;
End;

Procedure SprRect(X1, Y1, X2, Y2 : LongInt);
Begin
  If NSpr >= MaxSpr Then Exit;
  SX1[NSpr] := X1; SY1[NSpr] := Y1; SX2[NSpr] := X2; SY2[NSpr] := Y2;
  Inc(NSpr);
  AddDirty(X1, Y1, X2, Y2);
End;


Function MinX(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinX := A Else MinX := B;
End;

Function MaxX(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxX := A Else MaxX := B;
End;

{ ==================================================================== }
{ Grille                                                                }
{ ==================================================================== }

Function CI(C, R : LongInt) : LongInt;
Begin
  CI := R * GC + C;
End;

Function CellX(C : LongInt) : LongInt;
Begin
  CellX := FX0 + C * CS + 15;
End;

Function CellY(R : LongInt) : LongInt;
Begin
  CellY := FY0 + R * CS + 15;
End;

Function ColOf(X : LongInt) : LongInt;
Begin
  ColOf := (X - FX0) Div CS;
End;

Function RowOf(Y : LongInt) : LongInt;
Begin
  RowOf := (Y - FY0) Div CS;
End;

Function OnCenter(X, Y : LongInt) : Boolean;
Begin
  OnCenter := ((X - FX0 - 15) Mod CS = 0) And ((Y - FY0 - 15) Mod CS = 0);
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

{ passage ouvert de la case (C, R) vers la direction D }
Function EdgeOpen(C, R, D : LongInt) : Boolean;
Begin
  EdgeOpen := False;
  Case D Of
    D_UP : If R > 0 Then EdgeOpen := EV[CI(C, R - 1)] <> 0;
    D_DOWN : If R < GR - 1 Then EdgeOpen := EV[CI(C, R)] <> 0;
    D_LEFT : If C > 0 Then EdgeOpen := EH[CI(C - 1, R)] <> 0;
    D_RIGHT : If C < GC - 1 Then EdgeOpen := EH[CI(C, R)] <> 0;
  End;
End;

Procedure OpenBetween(C1, R1, C2, R2 : LongInt);
Begin
  If Not InGrid(C1, R1) Or Not InGrid(C2, R2) Then Exit;
  Dug[CI(C1, R1)] := 1; Dug[CI(C2, R2)] := 1;
  If (R1 = R2) And (Abs(C1 - C2) = 1) Then EH[CI(MinX(C1, C2), R1)] := 1
  Else If (C1 = C2) And (Abs(R1 - R2) = 1) Then EV[CI(C1, MinX(R1, R2))] := 1;
End;

{ sac (pas l'or) dans la case (C, R), sauf Skip ; -1 s'il n'y en a pas }
Function BagAt(C, R, Skip : LongInt) : LongInt;
Var K, S : LongInt;
Begin
  BagAt := -1;
  For K := 0 To NBag - 1 Do
  Begin
    S := BagS[K];
    If (K <> Skip) And (S <> B_NONE) And (S <> B_GOLD) Then
      If ((ColOf(BagX[K] - 14) = C) Or (ColOf(BagX[K] + 14) = C)) And
         ((RowOf(BagY[K] - 14) = R) Or (RowOf(BagY[K] + 14) = R)) Then
      Begin
        BagAt := K;
        Exit;
      End;
  End;
End;

Function GoldAt(C, R : LongInt) : LongInt;
Var K : LongInt;
Begin
  GoldAt := -1;
  For K := 0 To NBag - 1 Do
    If (BagS[K] = B_GOLD) And (ColOf(BagX[K]) = C) And (RowOf(BagY[K]) = R) Then
    Begin
      GoldAt := K;
      Exit;
    End;
End;

{ ==================================================================== }
{ Decor : ciel, chevalement, terre en couches (dessines une fois)       }
{ ==================================================================== }

Var
  RndS : LongInt;

Function NextR(N : LongInt) : LongInt;
Begin
  RndS := (RndS * 1103515245 + 12345) And $7FFFFFFF;
  NextR := (RndS Shr 8) Mod N;
End;

Procedure RenderGround;
Var X, Y, K, H1, H2, L, C, R, B1, B2, B3, Rx, Ry : LongInt;
    Wa, Wb : Array[0..BW - 1] Of LongInt;
Begin
  RndS := 4242;
  For X := 0 To BW - 1 Do
  Begin
    Wa[X] := Round(6 * Sin(X / 23.0) + 4 * Sin(X / 9.0 + 1));
    Wb[X] := Round(7 * Sin(X / 31.0 + 2) + 3 * Sin(X / 11.0));
  End;
  { ciel en trois teintes, tramees aux limites }
  For Y := 0 To 43 Do
    For X := 0 To BW - 1 Do
    Begin
      If Y < 12 Then C := C_SKY1
      Else If Y < 15 Then Begin If (X + Y) Mod 2 = 0 Then C := C_SKY1 Else C := C_SKY2; End
      Else If Y < 26 Then C := C_SKY2
      Else If Y < 29 Then Begin If (X + Y) Mod 2 = 0 Then C := C_SKY2 Else C := C_SKY3; End
      Else C := C_SKY3;
      Fb[(BH - 1 - Y) * BW + X] := C;
    End;
  { soleil }
  FDisc(418, 15, 10, C_SUN);
  FDisc(416, 13, 5, C_SUNL);
  { collines au loin }
  For X := 0 To BW - 1 Do
  Begin
    H1 := 30 - Round(6 * Sin(X / 41.0) + 4 * Sin(X / 17.0 + 2));
    H2 := 37 - Round(4 * Sin(X / 29.0 + 1) + 2 * Sin(X / 7.0));
    For Y := H1 To 43 Do Pix(X, Y, C_HILL);
    For Y := H2 To 43 Do Pix(X, Y, C_HILL2);
  End;
  { herbe }
  For X := 0 To BW - 1 Do
  Begin
    For Y := 44 To 51 Do
      If Y >= 50 Then Pix(X, Y, C_GRASSD) Else Pix(X, Y, C_GRASS);
    Pix(X, 44, C_GRASSL);
    K := NextR(5);
    If K = 0 Then Begin Pix(X, 43, C_GRASS); Pix(X, 42, C_GRASSL); End
    Else If K = 1 Then Pix(X, 43, C_GRASSD);
  End;
  { terre : quatre couches aux limites ondulees, grain, cailloux }
  For Y := 52 To FY0 + GR * CS - 1 Do
    For X := 0 To BW - 1 Do
    Begin
      If Y < 122 + Wa[X] Then L := 0
      Else If Y < 204 + Wb[X] Then L := 1
      Else If Y < 292 + Wa[(X + 150) Mod BW] Then L := 2
      Else L := 3;
      B1 := C_E1 + L * 3;
      R := NextR(100);
      If R < 13 Then C := B1 + 1 Else If R < 22 Then C := B1 + 2 Else C := B1;
      { petites mottes plus sombres }
      If ((X Div 5 + Y Div 4) Mod 23 = 0) And (R < 50) Then C := B1 + 1;
      Fb[(BH - 1 - Y) * BW + X] := C;
    End;
  { racines sous l'herbe }
  For K := 0 To 13 Do
  Begin
    X := 20 + NextR(BW - 40);
    Y := 52;
    L := 6 + NextR(14);
    For R := 0 To L Do
    Begin
      Pix(X, Y + R, C_E1D);
      If NextR(3) = 0 Then X := X + NextR(3) - 1;
    End;
  End;
  For K := 0 To 85 Do
  Begin
    X := 6 + NextR(BW - 12);
    Y := 58 + NextR(FY0 + GR * CS - 64);
    Rx := 2 + NextR(3); Ry := 1 + NextR(2);
    Ell(X, Y, Rx, Ry, C_ROCK);
    Pix(X - Rx + 1, Y - Ry + 1, C_ROCKL);
    Pix(X - Rx + 2, Y - Ry + 1, C_ROCKL);
    Rect(X - Rx + 1, Y + Ry, X + Rx - 1, Y + Ry, C_ROCKD);
  End;
  { roche du fond }
  For Y := FY0 + GR * CS To BH - 1 Do
    For X := 0 To BW - 1 Do
    Begin
      R := NextR(100);
      If R < 15 Then C := C_BEDD Else If R < 25 Then C := C_BEDL Else C := C_BED;
      Fb[(BH - 1 - Y) * BW + X] := C;
    End;
  Rect(0, FY0 + GR * CS, BW - 1, FY0 + GR * CS, C_BEDD);
  { chevalement en bois au-dessus du puits de depart (case 0, 0) }
  B2 := CellX(0);
  TLine(B2 - 15, 44, B2 - 5, 6, 1, C_WOOD);
  TLine(B2 + 15, 44, B2 + 5, 6, 1, C_WOODD);
  TLine(B2 - 12, 32, B2 + 12, 32, 0, C_WOODL);
  TLine(B2 - 9, 20, B2 + 9, 20, 0, C_WOODL);
  DLine(B2 - 12, 32, B2 + 9, 20, C_WOODD);
  DLine(B2 + 12, 32, B2 - 9, 20, C_WOODD);
  Ell(B2, 7, 6, 6, C_STEELD);
  Ell(B2, 7, 4, 4, C_SKY2);
  DLine(B2 - 4, 7, B2 + 4, 7, C_STEELD);
  DLine(B2, 3, B2, 11, C_STEELD);
  Rect(B2 - 7, 5, B2 - 7, 44, C_ROPE);
  { petite cabane }
  B3 := CellX(2);
  Rect(B3 - 10, 32, B3 + 12, 44, C_WOOD);
  For X := B3 - 10 To B3 + 12 Do If (X - B3) Mod 4 = 0 Then Rect(X, 32, X, 44, C_WOODD);
  For K := 0 To 8 Do Rect(B3 - 12 + K, 32 - K Div 2, B3 + 14 - K, 32 - K Div 2, C_RED);
  Rect(B3 - 2, 37, B3 + 4, 44, C_WOODD);
  { titre }
  FbTextSh(150, 8, 'EXCAVATEUR', C_YEL, C_WOODD, 2);
  Move(Fb, Ground, SizeOf(Fb));
End;

{ ==================================================================== }
{ Lutins et galeries                                                     }
{ ==================================================================== }

{ couleurs d'une creature effrayee }
Function Scared(V : LongInt) : LongInt;
Begin
  Case V Of
    C_FUR : Scared := C_SCARE;
    C_FURD : Scared := C_SCARED;
    C_FURL : Scared := C_SCAREL;
    C_NOSE : Scared := C_WHITE;
    C_HELM : Scared := C_SCARE;
    C_HELMD : Scared := C_SCARED;
  Else
    Scared := V;
  End;
End;

{ lutin Id centre en (Cx, Cy) ; Orient : 0 droite, 1 gauche, 2 haut, 3 bas }
Procedure DrawSpr(Id, Cx, Cy, Orient, Mode : LongInt; Reg : Boolean);
Var X, Y, V, Base, Tx, Ty : LongInt;
Begin
  Base := Id * 576;
  For Y := 0 To 23 Do
    For X := 0 To 23 Do
    Begin
      V := SprB[Base + Y * 24 + X];
      If V <> 0 Then
      Begin
        If Mode = 1 Then V := Scared(V);
        Case Orient Of
          0 : Begin Tx := X; Ty := Y; End;
          1 : Begin Tx := 23 - X; Ty := Y; End;
          2 : Begin Tx := Y; Ty := 23 - X; End;
        Else
          Begin Tx := 23 - Y; Ty := X; End;
        End;
        Pix(Cx - 12 + Tx, Cy - 12 + Ty, V);
      End;
    End;
  If Reg Then SprRect(Cx - 12, Cy - 12, Cx + 11, Cy + 11);
End;

Function OrientOf(D : LongInt) : LongInt;
Begin
  Case D Of
    D_LEFT : OrientOf := 1;
    D_UP : OrientOf := 2;
    D_DOWN : OrientOf := 3;
  Else
    OrientOf := 0;
  End;
End;

{ creuser autour du point (Cx, Cy) : carre arrondi de 25 pixels, bord
  sombre dans la terre ; le fond fixe (Back) et l'image sont modifies }
Procedure Carve(Cx, Cy : LongInt);
Var X, Y, Dx, Dy, Ax, Ay, B, V, Ytop, Ybot : LongInt;
Begin
  Ytop := FY0 + 1; Ybot := FY0 + GR * CS - 1;
  For Dy := -14 To 14 Do
  Begin
    Y := Cy + Dy;
    If (Y >= Ytop) And (Y <= Ybot) Then
      For Dx := -14 To 14 Do
      Begin
        X := Cx + Dx;
        If (X >= FX0) And (X < FX0 + GC * CS) Then
        Begin
          Ax := Abs(Dx); Ay := Abs(Dy);
          B := (BH - 1 - Y) * BW + X;
          V := Back[B];
          If (Ax <= 12) And (Ay <= 12) And Not ((Ax > 8) And (Ay > 8) And (Sqr(Ax - 8) + Sqr(Ay - 8) > 16)) Then
          Begin
            If (V <> C_TUN) And (V <> C_TUN2) And (V <> C_CAVE) Then
            Begin
              If (X * 7 + Y * 13) Mod 11 = 0 Then Back[B] := C_TUN2 Else Back[B] := C_TUN;
              Inc(CarveCnt);
            End;
          End
          Else If (V >= C_E1) And (V <= C_ROCKL) Then Back[B] := C_RIM;
        End;
      End;
  End;
  RestoreRect(Cx - 14, Cy - 14, Cx + 14, Cy + 14);
  AddDirty(Cx - 14, Cy - 14, Cx + 14, Cy + 14);
End;

{ pierre ramassee : ses pixels redeviennent de la terre }
Procedure RemoveGem(C, R : LongInt);
Var X, Y, B, X0, Y0 : LongInt;
Begin
  X0 := CellX(C); Y0 := CellY(R);
  For Y := Y0 - 13 To Y0 + 12 Do
    For X := X0 - 13 To X0 + 12 Do
    Begin
      B := (BH - 1 - Y) * BW + X;
      If (Back[B] >= C_GEML) And (Back[B] <= C_GEMW) Then Back[B] := Ground[B];
    End;
  RestoreRect(X0 - 13, Y0 - 13, X0 + 12, Y0 + 12);
  AddDirty(X0 - 13, Y0 - 13, X0 + 12, Y0 + 12);
End;

{ copier une partie de l'image dans le fond fixe }
Procedure FbToBack(X1, Y1, X2, Y2 : LongInt);
Var Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW + X1;
    Move(Fb[B], Back[B], X2 - X1 + 1);
  End;
End;

{ repaire des creatures : caverne entouree de pierres ; puits de depart }
Procedure DrawLair;
Var X, Y, K, A : LongInt;
Begin
  X := CellX(LairC); Y := CellY(LairR);
  Ell(X, Y + 2, 12, 10, C_CAVE);
  For K := 0 To 8 Do
  Begin
    A := K * 180 Div 8;
    FDisc(X + Round(15 * Cos(A * Pi / 180)), Y + 2 - Round(13 * Sin(A * Pi / 180)), 3, C_ROCKD);
    Pix(X + Round(15 * Cos(A * Pi / 180)) - 1, Y + 1 - Round(13 * Sin(A * Pi / 180)), C_ROCKL);
  End;
  Pix(X - 4, Y, C_CAVEE); Pix(X - 2, Y, C_CAVEE);
  Pix(X + 3, Y + 2, C_CAVEE); Pix(X + 5, Y + 2, C_CAVEE);
  FbToBack(X - 20, Y - 15, X + 20, Y + 15);
  { puits de depart : galerie jusqu'a l'herbe, boisage }
  X := CellX(StartC);
  Rect(X - 11, 44, X + 11, FY0 + 2, C_TUN);
  Rect(X - 13, 44, X - 12, FY0 + 8, C_WOOD);
  Rect(X + 12, 44, X + 13, FY0 + 8, C_WOODD);
  Rect(X - 13, 46, X + 13, 47, C_WOODL);
  FbToBack(X - 14, 40, X + 14, FY0 + 9);
  RestoreRect(0, 0, BW - 1, BH - 1);
End;

{ ==================================================================== }
{ Niveau                                                                }
{ ==================================================================== }

Procedure BuildLevel;
Var L, C, R, V, I, K : LongInt;
Begin
  L := (Level - 1) Mod NLev;
  I := ((Level - 1) Mod 5) * 3;
  SetPal(C_GEML, GemSet[I]); SetPal(C_GEM, GemSet[I + 1]); SetPal(C_GEMD, GemSet[I + 2]);
  Move(Ground, Fb, SizeOf(Fb));
  FillChar(Gem, SizeOf(Gem), 0); FillChar(Dug, SizeOf(Dug), 0);
  FillChar(EH, SizeOf(EH), 0); FillChar(EV, SizeOf(EV), 0);
  NBag := 0; GemsLeft := 0;
  StartC := 0; StartR := 0; LairC := GC - 1; LairR := GR - 1;
  For R := 0 To GR - 1 Do
    For C := 0 To GC - 1 Do
    Begin
      V := LevB[L * NCell + CI(C, R)];
      Case V Of
        1 : Dug[CI(C, R)] := 1;
        2 : Begin Gem[CI(C, R)] := 1; Inc(GemsLeft); End;
        3 : If NBag < MaxBag Then
            Begin
              BagX[NBag] := CellX(C); BagY[NBag] := CellY(R); BagS[NBag] := B_REST; BagT[NBag] := 0;
              Inc(NBag);
            End;
        4 : Begin Dug[CI(C, R)] := 1; StartC := C; StartR := R; End;
        5 : Begin Dug[CI(C, R)] := 1; LairC := C; LairR := R; End;
      End;
    End;
  For R := 0 To GR - 1 Do
    For C := 0 To GC - 1 Do
      If Dug[CI(C, R)] <> 0 Then
      Begin
        If (C < GC - 1) And (Dug[CI(C + 1, R)] <> 0) Then EH[CI(C, R)] := 1;
        If (R < GR - 1) And (Dug[CI(C, R + 1)] <> 0) Then EV[CI(C, R)] := 1;
      End;
  For R := 0 To GR - 1 Do
    For C := 0 To GC - 1 Do
      If Gem[CI(C, R)] <> 0 Then DrawSpr(SP_GEM, CellX(C), CellY(R) + 1, 0, 0, False);
  Move(Fb, Back, SizeOf(Fb));
  { galeries du niveau }
  For R := 0 To GR - 1 Do
    For C := 0 To GC - 1 Do
      If Dug[CI(C, R)] <> 0 Then
      Begin
        Carve(CellX(C), CellY(R));
        If EH[CI(C, R)] <> 0 Then For K := 1 To CS - 1 Do Carve(CellX(C) + K, CellY(R));
        If EV[CI(C, R)] <> 0 Then For K := 1 To CS - 1 Do Carve(CellX(C), CellY(R) + K);
      End;
  DrawLair;
  NDirty := 0;
End;

{ ==================================================================== }
{ Dessin des objets mobiles                                              }
{ ==================================================================== }

Procedure DrawGold(X, Y, T : LongInt);
Begin
  If (T < 60) And (Tick Mod 6 < 3) Then Exit;
  FDisc(X - 6, Y + 6, 4, C_GOLDD);
  FDisc(X + 5, Y + 7, 4, C_GOLDD);
  FDisc(X, Y + 3, 5, C_GOLD);
  FDisc(X - 7, Y + 5, 3, C_GOLD);
  FDisc(X + 6, Y + 5, 3, C_GOLD);
  FDisc(X + 1, Y - 3, 3, C_GOLD);
  Pix(X - 1, Y + 1, C_GOLDL); Pix(X, Y + 1, C_GOLDL); Pix(X, Y - 5, C_GOLDL);
  Pix(X - 8, Y + 4, C_GOLDL); Pix(X + 5, Y + 3, C_GOLDL);
  If Tick Mod 10 < 5 Then Pix(X + 3, Y - 1, C_WHITE) Else Pix(X - 4, Y + 2, C_WHITE);
  SprRect(X - 11, Y - 7, X + 10, Y + 12);
End;

Procedure DrawLamp(X, Y : LongInt);
Begin
  If Tick Mod 8 < 4 Then FDisc(X, Y + 2, 11, C_FIRED);
  DLine(X - 4, Y - 8, X, Y - 11, C_STEELD);
  DLine(X + 4, Y - 8, X, Y - 11, C_STEELD);
  Rect(X - 6, Y - 8, X + 6, Y - 6, C_STEELD);
  Rect(X - 5, Y - 5, X + 5, Y + 7, C_LAMP);
  Rect(X - 2, Y - 3, X + 2, Y + 5, C_FIREC);
  Rect(X - 5, Y - 5, X - 5, Y + 7, C_STEELD); Rect(X + 5, Y - 5, X + 5, Y + 7, C_STEELD);
  Rect(X - 7, Y + 8, X + 7, Y + 10, C_STEELD);
  SprRect(X - 12, Y - 12, X + 12, Y + 14);
End;

Procedure DrawFire;
Var Bx, By : LongInt;
Begin
  If FirOn = 0 Then Exit;
  Bx := FirX - DirX(FirD) * 7; By := FirY - DirY(FirD) * 7;
  FDisc(Bx, By, 2, C_FIRED);
  FDisc(FirX, FirY, 5, C_FIRED);
  FDisc(FirX, FirY, 3, C_FIRE);
  FDisc(FirX, FirY, 1, C_FIREC);
  SprRect(MinX(FirX, Bx) - 6, MinX(FirY, By) - 6, MaxX(FirX, Bx) + 6, MaxX(FirY, By) + 6);
End;

Procedure BannerDraw;
Var W, X, Y : LongInt;
Begin
  If Banner = '' Then Exit;
  W := Length(Banner) * 16;
  If Length(Banner2) * 8 > W Then W := Length(Banner2) * 8;
  W := W + 28;
  X := (BW - W) Div 2; Y := 170;
  Rect(X, Y, X + W - 1, Y + 58, C_BANNER);
  Rect(X, Y, X + W - 1, Y, C_BANNERE); Rect(X, Y + 58, X + W - 1, Y + 58, C_BANNERE);
  Rect(X, Y, X, Y + 58, C_BANNERE); Rect(X + W - 1, Y, X + W - 1, Y + 58, C_BANNERE);
  FbTextSh(X + (W - Length(Banner) * 16) Div 2, Y + 6, Banner, BannerC, C_BLACK, 2);
  FbText(X + (W - Length(Banner2) * 8) Div 2, Y + 38, Banner2, C_WHITE, 1);
  SprRect(X, Y, X + W - 1, Y + 58);
End;

Procedure DrawSprites;
Var K, X, Y, Sp, Md : LongInt;
Begin
  SprBegin;
  For K := 0 To NBag - 1 Do
    Case BagS[K] Of
      B_REST, B_SLIDE, B_FALL : DrawSpr(SP_SACK, BagX[K], BagY[K], 0, 0, True);
      B_WOB : DrawSpr(SP_SACK, BagX[K] + (BagT[K] Div 2) Mod 3 - 1, BagY[K], 0, 0, True);
      B_GOLD : DrawGold(BagX[K], BagY[K], BagT[K]);
    End;
  If LampOn <> 0 Then DrawLamp(CellX(LairC), CellY(LairR));
  For K := 0 To MaxMon - 1 Do
    If MonA[K] <> 0 Then
      If (MonA[K] = 1) Or ((Tick Div 3) Mod 2 = 0) Then
      Begin
        If MonK[K] = 2 Then Sp := SP_DRILL
        Else If ((MonX[K] + MonY[K]) Div 6) Mod 2 = 0 Then Sp := SP_MOLE1 Else Sp := SP_MOLE2;
        Md := 0;
        If (BonusT > 0) And ((BonusT > 50) Or (Tick Mod 8 < 4)) Then Md := 1;
        DrawSpr(Sp, MonX[K], MonY[K], MonF[K], Md, True);
      End;
  If (State = S_PLAY) Or (State = S_PAUSE) Or (State = S_LEVEL) Or ((State = S_DIE) And (Wait < 24) And (Tick Mod 4 < 2)) Then
    DrawSpr(SP_DIG, PlX, PlY, OrientOf(PFace), 0, True);
  DrawFire;
  For K := 0 To MaxPart - 1 Do
    If QLife[K] > 0 Then
    Begin
      X := QX[K] Div 16; Y := QY[K] Div 16;
      Rect(X, Y, X + 1, Y + 1, QCol[K]);
      SprRect(X, Y, X + 1, Y + 1);
    End;
  BannerDraw;
End;

Procedure BlitAll(H : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NDirty - 1 Do BlitRect(H, DX1[K], DY1[K], DX2[K], DY2[K]);
  NDirty := 0;
End;

{ ==================================================================== }
{ Fenetre                                                               }
{ ==================================================================== }

Procedure Button(X, Y, W, H : LongInt; S : String);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY);
End;

{ petite excavatrice (vies) }
Procedure LifeIcon(X, Y : LongInt);
Begin
  FBar(X + 1, Y, X + 4, Y + 3, CLR_YELLOW);
  FBar(X, Y + 4, X + 11, Y + 7, CLR_YELLOW);
  FBar(X + 12, Y + 4, X + 14, Y + 7, CLR_DARKGRAY);
  FBar(X, Y + 8, X + 11, Y + 10, CLR_BLACK);
End;

Procedure Gauge(Y, V, VMax, C : LongInt);
Var W : LongInt;
Begin
  Edge(PnX + 72, Y + 2, PnX + PW - 1, Y + 13, CLR_DARKGRAY, CLR_WHITE);
  FBar(PnX + 73, Y + 3, PnX + PW - 2, Y + 12, CLR_WHITE);
  If VMax <= 0 Then Exit;
  W := (PW - 75) * V Div VMax;
  If W > PW - 75 Then W := PW - 75;
  If W > 0 Then FBar(PnX + 73, Y + 3, PnX + 73 + W - 1, Y + 12, C);
End;

Procedure DrawCounters;
Var S : String; K, N : LongInt;
Begin
  FBar(PnX + 2, 30, PnX + PW - 3, 64, CLR_WHITE);
  S := IStr(Score);
  BigText(PnX + PW - 8 - Length(S) * 16, 31, S, CLR_DARKBLUE, CLR_WHITE);
  FBar(PnX, 72, PnX + PW - 1, 206, CLR_PALEGRAY);
  OutTxt(PnX, 72, 'Niveau : ' + IStr(Level), CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(PnX, 90, 'Vies :', CLR_BLACK, CLR_PALEGRAY);
  For K := 0 To Lives - 1 Do If K < 5 Then LifeIcon(PnX + 52 + K * 18, 93);
  OutTxt(PnX, 108, 'Pierres : ' + IStr(GemsLeft), CLR_BLACK, CLR_PALEGRAY);
  N := 0;
  For K := 0 To MaxMon - 1 Do If MonA[K] <> 0 Then Inc(N);
  OutTxt(PnX, 126, 'Cr' + Chr(130) + 'atures : ' + IStr(MonLeft + N), CLR_BLACK, CLR_PALEGRAY);
  If Best > 0 Then OutTxt(PnX, 144, 'Record : ' + IStr(Best), CLR_DARKRED, CLR_PALEGRAY);
  OutTxt(PnX, 166, 'Tir', CLR_BLACK, CLR_PALEGRAY);
  If (FirOn = 0) And (FireCool = 0) Then Gauge(166, 1, 1, CLR_DARKGREEN)
  Else Gauge(166, FireMax - FireCool, FireMax, CLR_RED);
  If BonusT > 0 Then
  Begin
    OutTxt(PnX, 186, 'Lanterne', CLR_DARKBLUE, CLR_PALEGRAY);
    Gauge(186, BonusT, BonusMax, CLR_BLUE);
  End;
End;

Procedure DrawPanel;
Begin
  OutTxt(PnX, 8, 'Pointage', CLR_BLACK, CLR_PALEGRAY);
  Edge(PnX, 26, PnX + PW - 1, 68, CLR_DARKGRAY, CLR_WHITE);
  Edge(PnX + 1, 27, PnX + PW - 2, 67, CLR_BLACK, CLR_PALEGRAY);
  FBar(PnX + 2, 28, PnX + PW - 3, 66, CLR_WHITE);
  DrawCounters;
  Button(PnX, 214, PW, 28, 'Nouvelle partie');
  Button(PnX, 248, PW, 28, 'Pause');
  OutTxt(PnX, 292, 'Fl' + Chr(138) + 'ches : creuser', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 308, 'Espace : tirer', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 324, 'P : pause', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 340, 'F2 : nouvelle', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 356, 'F1 : r' + Chr(138) + 'gles', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 372, 'D : d' + Chr(130) + 'monstration', CLR_DARKGRAY, CLR_PALEGRAY);
  { manette (demande 203) }
  FBar(PnX, 392, PnX + PW - 1, 407, CLR_PALEGRAY);
  If (PadOk = 0) Or (PadConn = 0) Then OutTxt(PnX, 392, 'Manette : aucune', CLR_DARKBLUE, CLR_PALEGRAY)
  Else If PadUse = 0 Then OutTxt(PnX, 392, 'Manette : coup' + Chr(130) + 'e', CLR_DARKBLUE, CLR_PALEGRAY)
  Else OutTxt(PnX, 392, 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te', CLR_DARKBLUE, CLR_PALEGRAY);
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Msg, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  DrawSprites;
  NDirty := 0;
  BlitRect(Hps, 0, 0, BW - 1, BH - 1);
  DrawPanel;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure Frame1(Counters : Boolean);
Begin
  If Client = 0 Then Exit;
  DrawSprites;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitAll(Hps);
  If Counters Then
  Begin
    DrawCounters;
    DrawStatus;
  End;
  Dummy := WinReleasePS(Hps);
End;

{ ==================================================================== }
{ Partie                                                                }
{ ==================================================================== }

Procedure Show(B1, B2 : String; C : LongInt);
Begin
  Banner := B1; Banner2 := B2; BannerC := C;
End;

Procedure Burst(X, Y, N, C1, C2 : LongInt);
Var K, M : LongInt;
Begin
  M := 0;
  For K := 0 To MaxPart - 1 Do
    If (QLife[K] <= 0) And (M < N) Then
    Begin
      QX[K] := X * 16; QY[K] := Y * 16;
      QVX[K] := Rnd(49) - 24; QVY[K] := Rnd(49) - 30;
      QLife[K] := 8 + Rnd(14);
      If Rnd(2) = 0 Then QCol[K] := C1 Else QCol[K] := C2;
      Inc(M);
    End;
End;

Procedure AddScore(N : LongInt);
Begin
  Score := Score + N;
  If Score >= NextLife Then
  Begin
    NextLife := NextLife + 20000;
    If Lives < 6 Then Inc(Lives);
    Msg := 'Vie suppl' + Chr(130) + 'mentaire !';
    Snd(SN_LIFE);
  End;
End;

Function GemName : String;
Begin
  Case (Level - 1) Mod 5 Of
    0 : GemName := Chr(130) + 'meraudes';
    1 : GemName := 'rubis';
    2 : GemName := 'saphirs';
    3 : GemName := 'am' + Chr(130) + 'thystes';
  Else
    GemName := 'topazes';
  End;
End;

Procedure PlayMsg;
Begin
  If AutoAll <> 0 Then
    Msg := 'D' + Chr(130) + 'monstration : un clic, une touche ou la manette l''arr' + Chr(136) + 'te.'
  Else Msg := 'Fl' + Chr(138) + 'ches : creuser, Espace : tirer. Ramassez les ' + GemName + ' !';
End;

Procedure ClearMonsters;
Var K : LongInt;
Begin
  For K := 0 To MaxMon - 1 Do MonA[K] := 0;
End;

Procedure PlacePlayer;
Begin
  PlX := CellX(StartC); PlY := CellY(StartR);
  PLc := StartC; PLr := StartR;
  PDir := 0; PFace := D_RIGHT; Pushing := -1; FirOn := 0; KeyDir := 0; KeyNew := 0;
End;

Procedure StartLevel;
Begin
  BuildLevel;
  ClearMonsters;
  PlacePlayer;
  MonTotal := 5 + Level;
  If MonTotal > 12 Then MonTotal := 12;
  MonLeft := MonTotal; MonKilled := 0; SpawnT := 70;
  FireCool := 0; FireMax := 45 + Level * 5;
  If FireMax > 90 Then FireMax := 90;
  BonusT := 0; LampOn := 0; LampDone := 0;
  BonusMax := 260 - Level * 15;
  If BonusMax < 120 Then BonusMax := 120;
  Chain := 0; ChainT := 0; EatChain := 0;
  State := S_PLAY;
  Show('Niveau ' + IStr(Level), 'Ramassez les ' + GemName + ' !', C_YELLOW);
  Wait := 45;
  PlayMsg;
  Snd(SN_START);
  Redraw;
End;

Procedure NewGame;
Var K : LongInt;
Begin
  For K := 0 To MaxPart - 1 Do QLife[K] := 0;
  Score := 0; Lives := 3; NextLife := 20000; KeyDir := 0; KeyNew := 0;
  Level := StartLevel0;
  StartLevel;
End;

Procedure GameOver;
Begin
  State := S_OVER;
  If Score > Best Then Best := Score;
  Show('Partie termin' + Chr(130) + 'e', 'Pointage : ' + IStr(Score) + '   F2 : nouvelle partie', C_RED);
  Msg := 'Partie termin' + Chr(130) + 'e. Pointage : ' + IStr(Score) + '. F2 : nouvelle partie.';
  Wait := 0;
  Snd(SN_OVER); LastEnd := SN_OVER;
  Redraw;
End;

Procedure PlayerDie;
Begin
  If State <> S_PLAY Then Exit;
  Burst(PlX, PlY, 26, C_YEL, C_STEEL);
  Burst(PlX, PlY, 14, C_FIRE, C_FIRED);
  Dec(Lives);
  Inc(NDeaths);
  State := S_DIE; Wait := 0;
  Msg := 'L''excavatrice est d' + Chr(130) + 'truite !';
  Snd(SN_DIE); LastEnd := SN_DIE;
  PadRumble(255, 255, 14);
End;

{ apres la perte d'une vie : creatures au repaire, excavatrice au depart }
Procedure ResetAfterDeath;
Var K : LongInt;
Begin
  For K := 0 To MaxMon - 1 Do
    If MonA[K] <> 0 Then
    Begin
      MonA[K] := 0;
      Inc(MonLeft);
    End;
  For K := 0 To NBag - 1 Do
    If BagS[K] = B_SLIDE Then
    Begin
      BagX[K] := CellX(ColOf(BagX[K]));
      BagS[K] := B_REST;
    End;
  PlacePlayer;
  BonusT := 0; SpawnT := 60;
  State := S_PLAY; Banner := '';
  PlayMsg;
End;

Procedure KillMonster(K, Pts : LongInt);
Begin
  If MonA[K] = 0 Then Exit;
  MonA[K] := 0;
  Inc(MonKilled); Inc(NKills);
  AddScore(Pts);
  Burst(MonX[K], MonY[K], 18, C_FUR, C_NOSE);
  If (LampDone = 0) And (MonKilled >= MonTotal Div 2) Then
  Begin
    LampOn := 1; LampT := 320; LampDone := 1;
    Msg := 'Une lanterne est apparue au repaire !';
    SndAt(SN_LAMPON, 120, 220);
  End;
End;

Procedure Fire;
Begin
  If (State <> S_PLAY) Or (FirOn <> 0) Or (FireCool > 0) Then Exit;
  FirOn := 1; FirX := PlX; FirY := PlY;
  If PDir <> 0 Then FirD := PDir Else FirD := PFace;
  FireCool := FireMax;
  Inc(NShots);
  SndAt(SN_FIRE, 0, 220);
End;

{ case (C, R) atteinte par l'excavatrice : pierre ou or }
Procedure EnterCell(C, R : LongInt);
Var K : LongInt;
Begin
  If Not InGrid(C, R) Then Exit;
  If Gem[CI(C, R)] <> 0 Then
  Begin
    Gem[CI(C, R)] := 0;
    Dec(GemsLeft);
    RemoveGem(C, R);
    AddScore(25);
    Burst(CellX(C), CellY(R), 6, C_GEML, C_WHITE);
    Snd(SN_GEM);
    If ChainT > 0 Then Inc(Chain) Else Chain := 1;
    ChainT := 40;
    If Chain >= 8 Then
    Begin
      AddScore(250);
      Chain := 0;
      Msg := 'Huit pierres de suite : 250 points de plus !';
      SndAt(SN_CHAIN, 140, 256);
      Burst(CellX(C), CellY(R), 16, C_YELLOW, C_WHITE);
    End;
  End;
  K := GoldAt(C, R);
  If K >= 0 Then
  Begin
    BagS[K] := B_NONE;
    AddScore(500);
    Burst(BagX[K], BagY[K], 14, C_GOLD, C_GOLDL);
    Msg := 'Or ramass' + Chr(130) + ' : 500 points.';
    Snd(SN_GOLD);
  End;
End;

{ l'excavatrice peut-elle aller de (C, R) vers D (en poussant un sac) ? }
Function CanGo(C, R, D : LongInt) : Boolean;
Var Nc, Nr, Fc, K : LongInt;
Begin
  CanGo := False;
  Nc := C + DirX(D); Nr := R + DirY(D);
  If Not InGrid(Nc, Nr) Then Exit;
  K := BagAt(Nc, Nr, -1);
  If K < 0 Then
  Begin
    CanGo := True;
    Exit;
  End;
  If ((D = D_LEFT) Or (D = D_RIGHT)) And ((BagS[K] = B_REST) Or (BagS[K] = B_WOB)) Then
  Begin
    Fc := Nc + DirX(D);
    If InGrid(Fc, Nr) And (BagAt(Fc, Nr, K) < 0) And (Gem[CI(Fc, Nr)] = 0) And ((Fc <> LairC) Or (Nr <> LairR)) Then
    Begin
      BagS[K] := B_SLIDE; BagD[K] := D; Pushing := K;
      CanGo := True;
    End;
  End;
End;

Procedure PlayerPx;
Var C, R, Oc, Or2, K : LongInt;
Begin
  If OnCenter(PlX, PlY) Then
  Begin
    C := ColOf(PlX); R := RowOf(PlY);
    If (C <> PLc) Or (R <> PLr) Then
    Begin
      OpenBetween(PLc, PLr, C, R);
      PLc := C; PLr := R;
    End;
    Dug[CI(C, R)] := 1;
    Pushing := -1;
    { Presentation Manager ne signale pas le relachement des touches :
      chaque appui fait avancer d'une case, la repetition automatique
      d'une touche tenue fait continuer }
    If PWant <> 0 Then
    Begin
      PFace := PWant;
      If (AutoAll = 0) And (KeyNew = 0) Then PDir := 0
      Else
      Begin
        KeyNew := 0;
        If CanGo(C, R, PWant) Then PDir := PWant Else PDir := 0;
      End;
    End
    Else PDir := 0;
  End
  Else If (PWant <> 0) And (PWant = RevDir(PDir)) And (Pushing < 0) Then
  Begin
    PDir := PWant; PFace := PWant;
  End;
  If PDir = 0 Then Exit;
  Oc := ColOf(PlX); Or2 := RowOf(PlY);
  PlX := PlX + DirX(PDir); PlY := PlY + DirY(PDir);
  If Pushing >= 0 Then
  Begin
    K := Pushing;
    BagX[K] := BagX[K] + DirX(PDir);
    Carve(BagX[K], BagY[K]);
    If OnCenter(BagX[K], BagY[K]) Then
    Begin
      OpenBetween(ColOf(BagX[K]) - DirX(PDir), RowOf(BagY[K]), ColOf(BagX[K]), RowOf(BagY[K]));
      BagS[K] := B_REST;
      Pushing := -1;
    End;
  End;
  K := CarveCnt;
  Carve(PlX, PlY);
  If CarveCnt > K + 2 Then PDug := 1 Else PMoved := 1;
  If (ColOf(PlX) <> Oc) Or (RowOf(PlY) <> Or2) Then EnterCell(ColOf(PlX), RowOf(PlY));
End;

{ sac sans appui : la case du dessous est creusee et vide }
Function BagLoose(K : LongInt) : Boolean;
Var C, R : LongInt;
Begin
  BagLoose := False;
  C := ColOf(BagX[K]); R := RowOf(BagY[K]);
  If R >= GR - 1 Then Exit;
  If Dug[CI(C, R + 1)] = 0 Then Exit;
  If BagAt(C, R + 1, K) >= 0 Then Exit;
  BagLoose := True;
End;

Procedure BagFallPx(K : LongInt);
Var C, R, J : LongInt;
Begin
  BagY[K] := BagY[K] + 1;
  Carve(BagX[K], BagY[K]);
  For J := 0 To MaxMon - 1 Do
    If MonA[J] <> 0 Then
      If (Abs(MonX[J] - BagX[K]) < 20) And (MonY[J] - BagY[K] >= 0) And (MonY[J] - BagY[K] < 26) Then
      Begin
        KillMonster(J, 250);
        Msg := 'Une cr' + Chr(130) + 'ature est ' + Chr(130) + 'cras' + Chr(130) + 'e : 250 points.';
        Snd(SN_CRUSH);
      End;
  If (State = S_PLAY) And (Abs(PlX - BagX[K]) < 20) And (PlY - BagY[K] >= 0) And (PlY - BagY[K] < 26) Then
  Begin
    PlayerDie;
    Msg := 'L''excavatrice est ' + Chr(130) + 'cras' + Chr(130) + 'e par un sac !';
  End;
  If OnCenter(BagX[K], BagY[K]) Then
  Begin
    C := ColOf(BagX[K]); R := RowOf(BagY[K]);
    OpenBetween(C, R - 1, C, R);
    If (R >= GR - 1) Or (Dug[CI(C, R + 1)] = 0) Or (BagAt(C, R + 1, K) >= 0) Then
    Begin
      If R - BagF[K] >= 2 Then
      Begin
        BagS[K] := B_GOLD; BagT[K] := 240;
        Burst(BagX[K], BagY[K] + 6, 12, C_GOLD, C_DUST);
        Snd(SN_OPEN);
      End
      Else
      Begin
        BagS[K] := B_REST;
        Burst(BagX[K], BagY[K] + 10, 6, C_DUST, C_SACKD);
        Snd(SN_THUD);
      End;
    End;
  End;
End;

Procedure BagsStep;
Var K, J, C, R : LongInt;
Begin
  For K := 0 To NBag - 1 Do
    Case BagS[K] Of
      B_REST :
        If (K <> Pushing) And BagLoose(K) Then
        Begin
          BagS[K] := B_WOB; BagT[K] := 22;
          Snd(SN_WOBBLE);
        End;
      B_WOB :
        If Not BagLoose(K) Then BagS[K] := B_REST
        Else
        Begin
          Dec(BagT[K]);
          { il ne tombe pas tant que l'excavatrice est juste dessous }
          C := ColOf(BagX[K]); R := RowOf(BagY[K]);
          If (ColOf(PlX) = C) And (RowOf(PlY) = R + 1) And (BagT[K] < 8) Then BagT[K] := 8;
          If BagT[K] <= 0 Then
          Begin
            BagS[K] := B_FALL; BagF[K] := R;
            Snd(SN_FALL);
          End;
        End;
      B_FALL :
        For J := 1 To 5 Do If BagS[K] = B_FALL Then BagFallPx(K);
      B_GOLD :
        Begin
          Dec(BagT[K]);
          If BagT[K] <= 0 Then BagS[K] := B_NONE;
        End;
    End;
End;

{ distances (en cases, par les galeries) de chaque case a l'excavatrice }
Procedure ComputeDist;
Var H, T, I, C, R, D, Nc, Nr, N : LongInt;
Begin
  For I := 0 To NCell - 1 Do Dist[I] := 9999;
  C := ColOf(PlX); R := RowOf(PlY);
  H := 0; T := 0;
  Dist[CI(C, R)] := 0; Que[T] := CI(C, R); Inc(T);
  While H < T Do
  Begin
    I := Que[H]; Inc(H);
    C := I Mod GC; R := I Div GC;
    For D := 1 To 4 Do
      If EdgeOpen(C, R, D) Then
      Begin
        Nc := C + DirX(D); Nr := R + DirY(D);
        N := CI(Nc, Nr);
        If (Dist[N] = 9999) And (BagAt(Nc, Nr, -1) < 0) Then
        Begin
          Dist[N] := Dist[I] + 1;
          Que[T] := N; Inc(T);
        End;
      End;
  End;
End;

Function NumAlive : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxMon - 1 Do If MonA[K] <> 0 Then Inc(N);
  NumAlive := N;
End;

Function NumDrill : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxMon - 1 Do If (MonA[K] <> 0) And (MonK[K] = 2) Then Inc(N);
  NumDrill := N;
End;

{ direction d'une taupe : par les galeries, vers l'excavatrice (ou loin
  d'elle quand la lanterne effraie les creatures) }
Function MoleChoose(K, C, R : LongInt) : LongInt;
Var D, N, Best0, Bd, V, Rev : LongInt; Cand : Array[0..3] Of LongInt;
Begin
  N := 0;
  For D := 1 To 4 Do
    If EdgeOpen(C, R, D) And (BagAt(C + DirX(D), R + DirY(D), -1) < 0) Then
    Begin
      Cand[N] := D; Inc(N);
    End;
  MoleChoose := 0;
  If N = 0 Then Exit;
  Rev := RevDir(MonD[K]);
  If N > 1 Then
  Begin
    D := 0;
    While D < N Do
      If Cand[D] = Rev Then
      Begin
        Cand[D] := Cand[N - 1]; Dec(N);
      End
      Else Inc(D);
  End;
  If Rnd(100) < 15 Then
  Begin
    MoleChoose := Cand[Rnd(N)];
    Exit;
  End;
  Best0 := Cand[0];
  If BonusT > 0 Then Bd := -1 Else Bd := 99999;
  For D := 0 To N - 1 Do
  Begin
    V := Dist[CI(C + DirX(Cand[D]), R + DirY(Cand[D]))];
    If BonusT > 0 Then
    Begin
      If V = 9999 Then V := 500;
      If V > Bd Then Begin Bd := V; Best0 := Cand[D]; End;
    End
    Else If V < Bd Then Begin Bd := V; Best0 := Cand[D]; End;
  End;
  If (BonusT = 0) And (Bd >= 9999) Then Best0 := Cand[Rnd(N)];
  MoleChoose := Best0;
End;

{ direction d'une foreuse : tout droit vers l'excavatrice, en creusant }
Function DrillChoose(K, C, R : LongInt) : LongInt;
Var Dx, Dy, D1, D2, I, D, Nc, Nr : LongInt; Ord0 : Array[0..3] Of LongInt;
Begin
  Dx := ColOf(PlX) - C; Dy := RowOf(PlY) - R;
  If BonusT > 0 Then Begin Dx := -Dx; Dy := -Dy; End;
  If Dx < 0 Then D1 := D_LEFT Else D1 := D_RIGHT;
  If Dy < 0 Then D2 := D_UP Else D2 := D_DOWN;
  If Abs(Dx) >= Abs(Dy) Then
  Begin
    Ord0[0] := D1; Ord0[1] := D2; Ord0[2] := RevDir(D2); Ord0[3] := RevDir(D1);
  End
  Else
  Begin
    Ord0[0] := D2; Ord0[1] := D1; Ord0[2] := RevDir(D1); Ord0[3] := RevDir(D2);
  End;
  If Dx = 0 Then Ord0[1] := Ord0[0];
  DrillChoose := 0;
  For I := 0 To 3 Do
  Begin
    D := Ord0[I];
    Nc := C + DirX(D); Nr := R + DirY(D);
    If InGrid(Nc, Nr) And (BagAt(Nc, Nr, -1) < 0) Then
    Begin
      DrillChoose := D;
      Exit;
    End;
  End;
End;

Procedure MonPx(K : LongInt);
Var C, R, Oc, Or2 : LongInt;
Begin
  If OnCenter(MonX[K], MonY[K]) Then
  Begin
    C := ColOf(MonX[K]); R := RowOf(MonY[K]);
    If (C <> MonLc[K]) Or (R <> MonLr[K]) Then
    Begin
      If MonK[K] = 2 Then OpenBetween(MonLc[K], MonLr[K], C, R);
      MonLc[K] := C; MonLr[K] := R;
    End;
    { une taupe devient foreuse un moment (a partir du niveau 2), ou
      quand aucune galerie ne la mene a l'excavatrice }
    If (MonK[K] = 1) And (BonusT = 0) And
       (((Dist[CI(C, R)] >= 9999) And (MonT[K] > 100)) Or
        ((Level >= 2) And (MonT[K] > 150) And (NumDrill = 0) And (Rnd(90) = 0))) Then
    Begin
      MonK[K] := 2; MonT[K] := 0;
    End
    Else If (MonK[K] = 2) And (MonT[K] > 170) And (Dist[CI(C, R)] < 9999) Then
    Begin
      MonK[K] := 1; MonT[K] := 0;
    End;
    If MonK[K] = 2 Then
    Begin
      Dug[CI(C, R)] := 1;
      MonD[K] := DrillChoose(K, C, R);
    End
    Else MonD[K] := MoleChoose(K, C, R);
  End;
  If MonD[K] = 0 Then Exit;
  Oc := ColOf(MonX[K]); Or2 := RowOf(MonY[K]);
  MonX[K] := MonX[K] + DirX(MonD[K]); MonY[K] := MonY[K] + DirY(MonD[K]);
  If MonD[K] = D_LEFT Then MonF[K] := 1 Else If MonD[K] = D_RIGHT Then MonF[K] := 0;
  If MonK[K] = 2 Then
  Begin
    Carve(MonX[K], MonY[K]);
    C := ColOf(MonX[K]); R := RowOf(MonY[K]);
    If ((C <> Oc) Or (R <> Or2)) And (Gem[CI(C, R)] <> 0) Then
    Begin
      Gem[CI(C, R)] := 0;
      Dec(GemsLeft);
      RemoveGem(C, R);
    End;
  End;
End;

Procedure MonstersStep;
Var K, Spd, MaxAlive : LongInt;
Begin
  { sorties du repaire }
  MaxAlive := 2 + Level Div 2;
  If MaxAlive > 5 Then MaxAlive := 5;
  If SpawnT > 0 Then Dec(SpawnT);
  If (MonLeft > 0) And (SpawnT <= 0) And (NumAlive < MaxAlive) And (BagAt(LairC, LairR, -1) < 0) Then
  Begin
    K := 0;
    While (K < MaxMon) And (MonA[K] <> 0) Do Inc(K);
    If K < MaxMon Then
    Begin
      MonX[K] := CellX(LairC); MonY[K] := CellY(LairR);
      MonA[K] := 2; MonT[K] := 0; MonK[K] := 1; MonD[K] := 0; MonAcc[K] := 0; MonF[K] := 1;
      MonLc[K] := LairC; MonLr[K] := LairR;
      Dec(MonLeft);
      SndAt(SN_SPAWN, 0, 160);
      SpawnT := 80 - Level * 5;
      If SpawnT < 30 Then SpawnT := 30;
    End;
  End;
  For K := 0 To MaxMon - 1 Do
    If MonA[K] <> 0 Then
    Begin
      Inc(MonT[K]);
      If MonA[K] = 2 Then
      Begin
        If MonT[K] > 30 Then Begin MonA[K] := 1; MonT[K] := 0; End;
      End
      Else
      Begin
        Spd := 8 + Level;
        If Spd > 13 Then Spd := 13;
        If MonK[K] = 2 Then Spd := Spd - 2;
        If BonusT > 0 Then Spd := Spd - 3;
        MonAcc[K] := MonAcc[K] + Spd;
        While (MonAcc[K] >= 4) And (MonA[K] <> 0) Do
        Begin
          MonAcc[K] := MonAcc[K] - 4;
          MonPx(K);
        End;
      End;
    End;
End;

Procedure FireStep;
Var J, K, C, R : LongInt;
Begin
  If FirOn = 0 Then Exit;
  For J := 1 To 6 Do
  Begin
    If OnCenter(FirX, FirY) Then
    Begin
      C := ColOf(FirX); R := RowOf(FirY);
      If Not EdgeOpen(C, R, FirD) Or (BagAt(C + DirX(FirD), R + DirY(FirD), -1) >= 0) Then
      Begin
        FirOn := 0;
        Burst(FirX, FirY, 6, C_FIRE, C_FIRED);
        SndAt(SN_FIZZ, 0, 200);
        Exit;
      End;
    End;
    FirX := FirX + DirX(FirD); FirY := FirY + DirY(FirD);
    For K := 0 To MaxMon - 1 Do
      If (MonA[K] = 1) And (Abs(MonX[K] - FirX) + Abs(MonY[K] - FirY) < 18) Then
      Begin
        KillMonster(K, 250);
        FirOn := 0;
        Burst(FirX, FirY, 8, C_FIRE, C_FIREC);
        Snd(SN_HIT);
        Exit;
      End;
  End;
End;

Procedure Collide;
Var K, Pts : LongInt;
Begin
  For K := 0 To MaxMon - 1 Do
    If (State = S_PLAY) And (MonA[K] = 1) And (Abs(MonX[K] - PlX) + Abs(MonY[K] - PlY) < 20) Then
    Begin
      If BonusT > 0 Then
      Begin
        Pts := 200 Shl MinX(EatChain, 3);
        Inc(EatChain);
        KillMonster(K, Pts);
        Msg := 'Cr' + Chr(130) + 'ature attrap' + Chr(130) + 'e : ' + IStr(Pts) + ' points.';
        Snd(SN_EAT);
        If EatChain >= 3 Then SndAt(SN_EAT, 110, 200);
      End
      Else
      Begin
        PlayerDie;
        Msg := 'L''excavatrice a ' + Chr(130) + 't' + Chr(130) + ' attrap' + Chr(130) + 'e !';
      End;
    End;
  If (LampOn <> 0) And (State = S_PLAY) And (Abs(CellX(LairC) - PlX) + Abs(CellY(LairR) - PlY) < 20) Then
  Begin
    LampOn := 0;
    BonusT := BonusMax; EatChain := 0;
    AddScore(100);
    Show('Lanterne !', 'Les cr' + Chr(130) + 'atures ont peur : attrapez-les !', C_LAMP);
    Snd(SN_LAMP);
    Wait := 40;
    Msg := 'Lanterne : attrapez les cr' + Chr(130) + 'atures !';
  End;
End;

Procedure CheckLevel;
Begin
  If State <> S_PLAY Then Exit;
  If (GemsLeft <= 0) Or ((MonLeft = 0) And (NumAlive = 0) And (MonKilled >= MonTotal)) Then
  Begin
    AddScore(500);
    State := S_LEVEL; Wait := 0;
    Show('Niveau ' + IStr(Level) + ' termin' + Chr(130), 'Bonus : 500 points', C_GREEN);
    Msg := 'Niveau termin' + Chr(130) + ' !';
    Snd(SN_LEVEL); LastEnd := SN_LEVEL;
    Inc(NLevels);
  End;
End;

{ ==================================================================== }
{ Demonstration (/AUTO, Partie -> Demonstration, D)                    }
{ ==================================================================== }

Function NearMonster(C, R, Dm : LongInt) : Boolean;
Var K : LongInt;
Begin
  NearMonster := False;
  For K := 0 To MaxMon - 1 Do
    If MonA[K] <> 0 Then
      If Abs(ColOf(MonX[K]) - C) + Abs(RowOf(MonY[K]) - R) <= Dm Then
      Begin
        NearMonster := True;
        Exit;
      End;
End;

{ case sous un sac qui se balance ou qui tombe (trois cases au plus) }
Function UnderLoose(C, R : LongInt) : Boolean;
Var K, Br : LongInt;
Begin
  UnderLoose := False;
  For K := 0 To NBag - 1 Do
    If ((BagS[K] = B_WOB) Or (BagS[K] = B_FALL)) And (ColOf(BagX[K]) = C) Then
    Begin
      Br := RowOf(BagY[K]);
      If (R > Br) And (R - Br <= 3) Then
      Begin
        UnderLoose := True;
        Exit;
      End;
    End;
End;

{ creature effrayee (lanterne) dans la case (C, R), assez de temps pour
  l'attraper }
Function PreyAt(C, R : LongInt) : Boolean;
Var K : LongInt;
Begin
  PreyAt := False;
  If BonusT < 40 Then Exit;
  For K := 0 To MaxMon - 1 Do
    If (MonA[K] = 1) And (ColOf(MonX[K]) = C) And (RowOf(MonY[K]) = R) Then
    Begin
      PreyAt := True;
      Exit;
    End;
End;

Function IsTarget(C, R : LongInt) : Boolean;
Begin
  IsTarget := (Gem[CI(C, R)] <> 0) Or (GoldAt(C, R) >= 0) Or ((LampOn <> 0) And (C = LairC) And (R = LairR)) Or
              PreyAt(C, R);
End;

{ chemin le plus court (en creusant) vers une pierre, de l'or ou la
  lanterne ; Strict : eviter aussi les cases sous un sac }
Function AutoPath(C0, R0 : LongInt; Strict : Boolean) : LongInt;
Var H, T, I, C, R, D, Nc, Nr, N, Found : LongInt; Ok : Boolean;
Begin
  AutoPath := 0;
  For I := 0 To NCell - 1 Do Par[I] := -1;
  H := 0; T := 0;
  Par[CI(C0, R0)] := CI(C0, R0); Que[T] := CI(C0, R0); Inc(T);
  Found := -1;
  While (H < T) And (Found < 0) Do
  Begin
    I := Que[H]; Inc(H);
    C := I Mod GC; R := I Div GC;
    For D := 1 To 4 Do
    Begin
      Nc := C + DirX(D); Nr := R + DirY(D);
      If InGrid(Nc, Nr) And (Found < 0) Then
      Begin
        N := CI(Nc, Nr);
        Ok := (Par[N] < 0) And (BagAt(Nc, Nr, -1) < 0) And Not UnderLoose(Nc, Nr);
        If Ok And (BonusT = 0) And Strict And NearMonster(Nc, Nr, 2) Then Ok := False;
        If Ok And (BonusT = 0) And NearMonster(Nc, Nr, 1) Then Ok := False;
        If Ok And Strict And (Nr > 0) And (BagAt(Nc, Nr - 1, -1) >= 0) Then Ok := False;
        If Ok Then
        Begin
          Par[N] := I;
          Que[T] := N; Inc(T);
          If IsTarget(Nc, Nr) Then Found := N;
        End;
      End;
    End;
  End;
  If Found < 0 Then Exit;
  N := Found;
  While Par[N] <> CI(C0, R0) Do N := Par[N];
  C := N Mod GC; R := N Div GC;
  If C < C0 Then AutoPath := D_LEFT
  Else If C > C0 Then AutoPath := D_RIGHT
  Else If R < R0 Then AutoPath := D_UP
  Else AutoPath := D_DOWN;
End;

Procedure AutoPlay;
Var C, R, D, K, N, Cc, Rr, Best0, Bd, V : LongInt; Hit : Boolean;
Begin
  If Not OnCenter(PlX, PlY) Then Exit;
  C := ColOf(PlX); R := RowOf(PlY);
  { tirer sur une creature dans l'axe d'une galerie }
  If (FirOn = 0) And (FireCool = 0) Then
    For D := 1 To 4 Do
    Begin
      Cc := C; Rr := R; Hit := False;
      For N := 1 To 6 Do
        If Not Hit And EdgeOpen(Cc, Rr, D) Then
        Begin
          Cc := Cc + DirX(D); Rr := Rr + DirY(D);
          For K := 0 To MaxMon - 1 Do
            If (MonA[K] = 1) And (ColOf(MonX[K]) = Cc) And (RowOf(MonY[K]) = Rr) Then Hit := True;
        End;
      If Hit And (FirOn = 0) Then
      Begin
        PFace := D; PDir := 0;
        Fire;
      End;
    End;
  D := AutoPath(C, R, True);
  If D = 0 Then D := AutoPath(C, R, False);
  If D = 0 Then
  Begin
    { rien a atteindre sans danger : s'eloigner des creatures }
    Best0 := 0; Bd := -1;
    For K := 1 To 4 Do
      If InGrid(C + DirX(K), R + DirY(K)) And (BagAt(C + DirX(K), R + DirY(K), -1) < 0) And
         Not UnderLoose(C + DirX(K), R + DirY(K)) Then
      Begin
        V := 99;
        For N := 0 To MaxMon - 1 Do
          If MonA[N] <> 0 Then
            V := MinX(V, Abs(ColOf(MonX[N]) - C - DirX(K)) + Abs(RowOf(MonY[N]) - R - DirY(K)));
        If V > Bd Then Begin Bd := V; Best0 := K; End;
      End;
    D := Best0;
  End;
  PWant := D;
End;

{ ==================================================================== }
{ Pas de jeu                                                            }
{ ==================================================================== }

Procedure Step;
Var K : LongInt;
Begin
  Inc(Tick);
  For K := 0 To MaxPart - 1 Do
    If QLife[K] > 0 Then
    Begin
      Dec(QLife[K]);
      QX[K] := QX[K] + QVX[K]; QY[K] := QY[K] + QVY[K];
      QVY[K] := QVY[K] + 3;
    End;
  If State = S_DIE Then
  Begin
    BagsStep;
    Exit;
  End;
  If State <> S_PLAY Then Exit;
  If FireCool > 0 Then Dec(FireCool);
  If ChainT > 0 Then Dec(ChainT);
  If BonusT > 0 Then
  Begin
    Dec(BonusT);
    If BonusT = 0 Then PlayMsg;
  End;
  If LampOn <> 0 Then
  Begin
    Dec(LampT);
    If LampT <= 0 Then LampOn := 0;
  End;
  ComputeDist;
  If AutoAll <> 0 Then AutoPlay Else PWant := KeyDir;
  PDug := 0; PMoved := 0;
  If DigCool > 0 Then Dec(DigCool);
  If StepCool > 0 Then Dec(StepCool);
  For K := 1 To 3 Do If State = S_PLAY Then PlayerPx;
  { sons : le foret entame la terre, ou les chenilles roulent dans une
    galerie }
  If (PDug <> 0) And (DigCool = 0) Then
  Begin
    SndAt(SN_DIG, 0, 160);
    DigCool := 4; StepCool := 3;
  End
  Else If (PDug = 0) And (PMoved <> 0) And (StepCool = 0) Then
  Begin
    SndAt(SN_STEP, 0, 120);
    StepCool := 5;
  End;
  If State <> S_PLAY Then Exit;
  BagsStep;
  If State <> S_PLAY Then Exit;
  MonstersStep;
  FireStep;
  Collide;
  CheckLevel;
End;

Procedure TimerTick;
Var C : Boolean;
Begin
  If State = S_PAUSE Then Exit;
  C := False;
  Step;
  Case State Of
    S_PLAY :
      If Wait > 0 Then
      Begin
        Dec(Wait);
        If Wait = 0 Then Banner := '';
      End;
    S_DIE :
      Begin
        Inc(Wait);
        If Wait > 50 Then
        Begin
          If Lives <= 0 Then
          Begin
            Lives := 0;
            GameOver;
          End
          Else ResetAfterDeath;
          C := True;
        End;
      End;
    S_LEVEL :
      Begin
        Inc(Wait);
        If Wait > 60 Then
        Begin
          Inc(Level);
          StartLevel;
          Exit;
        End;
      End;
    S_OVER :
      If AutoAll <> 0 Then
      Begin
        { demonstration : la partie suivante 4 s plus tard }
        Inc(Wait);
        If Wait > DemoWaitGame Then NewGame;
      End;
  End;
  If Tick Mod 5 = 0 Then C := True;
  Frame1(C);
End;

Procedure TogglePause;
Begin
  If State = S_PLAY Then
  Begin
    State := S_PAUSE;
    Show('Pause', 'P ou Espace : reprendre', C_GREEN);
    Msg := 'Pause.';
    Frame1(True);
  End
  Else If State = S_PAUSE Then
  Begin
    State := S_PLAY; Banner := '';
    PlayMsg;
    Frame1(True);
  End;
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
  SetMark(CM_SLOW, SpeedMs = 55); SetMark(CM_NORMAL, SpeedMs = 40); SetMark(CM_FAST, SpeedMs = 30);
  SetMark(CM_DEMO, AutoAll <> 0); SetMark(CM_SOUND, SoundOn <> 0);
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

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If AutoAll <> 0 Then Dummy := WinSetWindowText(Frame, Z('Excavateur - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Excavateur'));
End;

{ ==================================================================== }
{ Reglages : EXCAVAT.INI, a cote de EXCAVAT.EXE (sinon C:\)             }
{ ==================================================================== }

{ Le fichier est lu et ecrit par DosOpen / DosRead / DosWrite : sur le
  CD-ROM (lecture seule) l'ecriture echoue sans bruit et la lecture d'un
  fichier absent rend une erreur franche (reglages par defaut). }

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
  IniPath := S + 'EXCAVAT.INI';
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

{ IniBuf recoit les reglages ; ils ne sont pas ecrits pendant les essais }
Procedure SaveIni;
Var H, Act : LongInt;
Begin
  IniLen := 0;
  IniPut('[Excavateur]');
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  IniPut('NumManette=' + IStr(PadIdx + 1));
  IniPut('Vitesse=' + IStr(SpeedMs));
  If TestMode <> 0 Then Exit;
  H := 0; Act := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Dummy := DosWrite(H, LongInt(@IniBuf), IniLen, LongInt(@Act));
  Dummy := DosClose(H);
End;

Procedure IniLine(S : String);
Var Key : String; P, V, E, K : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := Copy(S, 1, P - 1);
  For K := 1 To Length(Key) Do Key[K] := UpCase(Key[K]);
  Val(Copy(S, P + 1, 10), V, E);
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
  End;
End;

{ les lignes de IniBuf (IniLen octets) }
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
{ Demonstration                                                         }
{ ==================================================================== }

{ Partie -> Demonstration, D, X de la manette : l'excavatrice joue seule }
Procedure StartDemo;
Begin
  If AutoAll <> 0 Then Exit;
  AutoAll := 1;
  PadQuiet;
  PadMove := 0; PadOwn := 0;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ un clic, une touche, la manette ou le menu Partie : fin de la
  demonstration, une nouvelle partie commence }
Procedure StopDemo;
Begin
  If AutoAll = 0 Then Exit;
  AutoAll := 0; PadLock := 1;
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
  PadConn := 0; PadPrev := 0; PadDir := 0; PadMove := 0;
  If PadOwn <> 0 Then KeyDir := 0;
  PadOwn := 0;
End;

{ Aide -> Commandes }
Procedure ShowKeys;
Begin
  LClr;
  LAdd('Clavier : fl' + Chr(138) + 'ches (creuser ; une case par appui, la r' + Chr(130) + 'p' + Chr(130) +
       'tition de la touche fait continuer), Espace (tirer), P (pause), F2 ou N (nouvelle partie), D (d' +
       Chr(130) + 'monstration), F1 (r' + Chr(138) + 'gles).' + Chr(10));
  LAdd('Souris : un clic dans le terrain tire (ou reprend apr' + Chr(138) + 's une pause) ; boutons Nouvelle ' +
       'partie et Pause du panneau.' + Chr(10) + Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix, chapeau ou stick gauche (conduire tant qu''ils ' +
       'sont tenus ; l''excavatrice s''arr' + Chr(136) + 'te ' + Chr(133) + ' la case suivante quand on les l' +
       Chr(131) + 'che), ');
  LAdd('A ou B maintenu (tirer d' + Chr(138) + 's que le tir est recharg' + Chr(130) + '), Start (pause), ' +
       'Affichage (nouvelle partie), X (d' + Chr(130) + 'monstration), A apr' + Chr(138) + 's la fin (nouvelle ' +
       'partie). Vibration quand l''excavatrice est d' + Chr(130) + 'truite.' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : l''excavatrice joue seule ; une autre partie suit la fin. ' +
       'Un clic, une touche, un bouton de la manette ou le menu Partie l''arr' + Chr(136) + 'te.');
  Dummy := LMsgBox('Excavateur - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  { Nouvelle partie ou Pause du menu Partie arretent la demonstration
    (une nouvelle partie commence) }
  If (AutoAll <> 0) And ((Id = CM_NEW) Or (Id = CM_PAUSE)) Then
  Begin
    StopDemo;
    Exit;
  End;
  Case Id Of
    CM_NEW : NewGame;
    CM_PAUSE : TogglePause;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_SLOW : Begin SetSpeed(55); SaveIni; End;
    CM_NORMAL : Begin SetSpeed(40); SaveIni; End;
    CM_FAST : Begin SetSpeed(30); SaveIni; End;
    CM_DEMO : If AutoAll <> 0 Then StopDemo Else StartDemo;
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
        If PadUse <> 0 Then Msg := 'Manette de jeu activ' + Chr(130) + 'e.'
        Else Msg := 'Manette de jeu d' + Chr(130) + 'sactiv' + Chr(130) + 'e.';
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
        Msg := 'Manette ' + IStr(PadIdx + 1) + ' choisie.';
        SetMarks;
        SaveIni;
        Redraw;
      End;
    CM_PADINFO : PadStatus;
    CM_KEYS : ShowKeys;
    CM_RULES :
      Begin
        If (State = S_PLAY) And (AutoAll = 0) Then TogglePause;
        LClr;
        LAdd('Votre excavatrice creuse des galeries l' + Chr(133) + ' o' + Chr(151) + ' elle va et ramasse les ' +
             'pierres pr' + Chr(130) + 'cieuses (25 points ; huit ' + Chr(133) + ' la suite : 250 de plus). ');
        LAdd('Le niveau est fini quand toutes les pierres sont prises, ou toutes les cr' + Chr(130) + 'atures ' +
             'vaincues.' + Chr(10) + Chr(10));
        LAdd('Un sac d''or que plus rien ne soutient se balance puis tombe ; s''il tombe de deux ' + Chr(130) +
             'tages ou plus, il s''ouvre : l''or vaut 500 points. ');
        LAdd('Un sac qui tombe ' + Chr(130) + 'crase ce qui est dessous (250 points par cr' + Chr(130) +
             'ature). Un sac se pousse ' + Chr(133) + ' gauche ou ' + Chr(133) + ' droite.' + Chr(10) + Chr(10));
        LAdd('Les taupes sortent du repaire et suivent les galeries ; certaines deviennent des foreuses qui ' +
             'creusent et mangent les pierres. ');
        LAdd('Le tir (Espace) part dans la galerie (250 points) et doit se recharger. ');
        LAdd('La lanterne, qui para' + Chr(140) + 't au repaire quand la moiti' + Chr(130) + ' des ' +
             'cr' + Chr(130) + 'atures sont vaincues, les effraie un moment : attrapez-les (200, 400, 800, ' +
             '1600 points).' + Chr(10) + Chr(10));
        LAdd('Trois vies, une de plus tous les 20000 points. Clavier : fl' + Chr(138) + 'ches (creuser), ' +
             'Espace (tirer), P (pause), F2 (nouvelle partie), D (d' + Chr(130) + 'monstration). Menu Options : ' +
             'vitesse du jeu.' + Chr(10));
        LAdd('Manette : croix ou stick (conduire), A ou B (tirer). D' + Chr(130) + 'tails : Aide, Commandes. ' +
             'Sons : menu Partie, Sons.');
        Dummy := LMsgBox('Excavateur - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
      End;
    CM_ABOUT : Dummy := Ask('Excavateur pour OS/2-0 (Presentation Manager) : creusez, ramassez les pierres ' +
                            'pr' + Chr(130) + 'cieuses et l''or, ' + Chr(130) + 'chappez aux taupes ; sons, ' +
                            'manette de jeu et d' + Chr(130) + 'monstration.' + Chr(10) +
                            'Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) + ' par OS2PC.',
                            'A propos d''Excavateur', MB_OK Or MB_INFORMATION);
  End;
End;

{ ==================================================================== }
{ Manette : lecture et commandes                                        }
{ ==================================================================== }

{ premiere direction des bits Dir (1 gauche, 2 droite, 4 haut, 8 bas) }
Function DirOfBits(Dir : LongInt) : LongInt;
Begin
  If (Dir And 1) <> 0 Then DirOfBits := D_LEFT
  Else If (Dir And 2) <> 0 Then DirOfBits := D_RIGHT
  Else If (Dir And 4) <> 0 Then DirOfBits := D_UP
  Else If (Dir And 8) <> 0 Then DirOfBits := D_DOWN
  Else DirOfBits := 0;
End;

Function BitOfDir(D : LongInt) : LongInt;
Begin
  Case D Of
    D_LEFT : BitOfDir := 1;
    D_RIGHT : BitOfDir := 2;
    D_UP : BitOfDir := 4;
    D_DOWN : BitOfDir := 8;
  Else
    BitOfDir := 0;
  End;
End;

{ etat de la manette (boutons B, chapeau Hat, stick gauche LX, LY ; LY > 0
  vers le haut) -> deplacement, tir, commandes ; appele a chaque tic par
  PadPoll (et par les essais /TEST avec des etats fabriques) }
Procedure PadApply(B, Hat, LX, LY : LongInt);
Var Nw, Dir, Nd, D : LongInt;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  Dir := 0;
  If ((B And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Then Dir := Dir Or 1;
  If ((B And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Then Dir := Dir Or 2;
  If ((B And GB_UP) <> 0) Or (Hat = 7) Or (Hat = 0) Or (Hat = 1) Then Dir := Dir Or 4;
  If ((B And GB_DOWN) <> 0) Or ((Hat >= 3) And (Hat <= 5)) Then Dir := Dir Or 8;
  { stick gauche : hors de la zone morte, l'axe le plus incline }
  If (Abs(LX) > PadStick) Or (Abs(LY) > PadStick) Then
  Begin
    If Abs(LX) >= Abs(LY) Then
    Begin
      If LX < 0 Then Dir := Dir Or 1 Else Dir := Dir Or 2;
    End
    Else If LY > 0 Then Dir := Dir Or 4 Else Dir := Dir Or 8;
  End;
  Nd := Dir And Not PadDir;
  PadDir := Dir;
  { demonstration : un bouton ou une nouvelle direction l'arrete }
  If AutoAll <> 0 Then
  Begin
    If (Nw <> 0) Or (Nd <> 0) Then StopDemo;
    Exit;
  End;
  If (B And (GB_A Or GB_B)) = 0 Then PadLock := 0;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    If State = S_OVER Then NewGame Else TogglePause;
    PadLock := 1;
    Exit;
  End;
  If (Nw And GB_VIEW) <> 0 Then
  Begin
    NewGame;
    PadLock := 1;
    Exit;
  End;
  If (Nw And GB_X) <> 0 Then
  Begin
    StartDemo;
    Exit;
  End;
  If State = S_OVER Then
  Begin
    If (Nw And GB_A) <> 0 Then
    Begin
      NewGame;
      PadLock := 1;
    End;
    Exit;
  End;
  If State = S_PAUSE Then
  Begin
    If (Nw And GB_A) <> 0 Then
    Begin
      TogglePause;
      PadLock := 1;
    End;
    Exit;
  End;
  { direction : une direction nouvellement poussee l'emporte sur celle
    deja tenue (tourner a un croisement) }
  If Nd <> 0 Then D := DirOfBits(Nd)
  Else If (PadMove <> 0) And ((Dir And BitOfDir(PadMove)) <> 0) Then D := PadMove
  Else D := DirOfBits(Dir);
  PadMove := D;
  If D <> 0 Then
  Begin
    { tenue : l'excavatrice continue (KeyNew a chaque tic) }
    KeyDir := D; KeyNew := 1; PadOwn := 1;
  End
  Else If PadOwn <> 0 Then
  Begin
    { lachee : elle s'arrete a la case suivante }
    KeyDir := 0; KeyNew := 0; PadOwn := 0;
  End;
  { A ou B maintenu : un tir des qu'il est recharge }
  If ((B And (GB_A Or GB_B)) <> 0) And (PadLock = 0) And (State = S_PLAY) Then Fire;
End;

Procedure PadPoll;
Var R, Cn : LongInt;
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (TestMode <> 0) Then Exit;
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
    PadConn := Cn; PadDir := 0; PadMove := 0; RumbleT := 0;
    If PadOwn <> 0 Then KeyDir := 0;
    PadOwn := 0;
    If Cn <> 0 Then
    Begin
      PadPrev := GpSt[1];
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
    End
    Else Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    Redraw;
  End;
  If PadConn = 0 Then Exit;
  PadApply(GpSt[1], GpSt[10], GpSt[2], GpSt[3]);
End;

{ tic de la minuterie : manette, jeu, sons (au plus un depart de MDM tous
  les deux tics, tout de suite si rien ne jouait) }
Procedure GameTick;
Begin
  If LiveTicks < 1000000 Then Inc(LiveTicks);
  SndTick := 0;
  If InDlg = 0 Then PadPoll;
  TimerTick;
  If (LivePend <> 0) And ((LiveTicks >= 2) Or (LiveFresh <> 0)) Then SndFlush;
End;

Function KeyDirOf(Vk : LongInt) : LongInt;
Begin
  Case Vk Of
    VK_LEFT : KeyDirOf := D_LEFT;
    VK_RIGHT : KeyDirOf := D_RIGHT;
    VK_UP : KeyDirOf := D_UP;
    VK_DOWN : KeyDirOf := D_DOWN;
  Else
    KeyDirOf := 0;
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk, D : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  { une touche arrete la demonstration (Alt reste aux menus) }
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
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_RULES); Exit; End;
    If Vk = VK_F2 Then Begin Command(CM_NEW); Exit; End;
    If Vk = VK_PAUSE Then Begin TogglePause; Exit; End;
    D := KeyDirOf(Vk);
    If D <> 0 Then
    Begin
      KeyDir := D; KeyNew := 1; PadOwn := 0;
      If State = S_PAUSE Then TogglePause;
      Exit;
    End;
    If Vk = VK_SPACE Then
    Begin
      If State = S_PLAY Then Fire
      Else If State = S_PAUSE Then TogglePause
      Else If State = S_OVER Then NewGame;
      Exit;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      'P' : TogglePause;
      'N' : NewGame;
      'D' : StartDemo;
      ' ' : If State = S_PLAY Then Fire Else If State = S_PAUSE Then TogglePause;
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
  { un clic arrete la demonstration }
  If AutoAll <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  If (X >= PnX) And (X < PnX + PW) Then
  Begin
    If (Y >= 214) And (Y < 242) Then NewGame
    Else If (Y >= 248) And (Y < 276) Then TogglePause;
    Exit;
  End;
  If (X >= OX) And (X < OX + BW) And (Y >= OY) And (Y < OY + BH) Then
  Begin
    If State = S_PLAY Then Fire
    Else If State = S_PAUSE Then TogglePause
    Else If State = S_OVER Then NewGame;
  End;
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
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST) : sans fenetre, resultat sur COM1                      }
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

{ energie moyenne du dernier melange entre A et B ms }
Function MixEnergy(A, B : LongInt) : LongInt;
Var K, S, Base, I1, I2 : LongInt;
Begin
  I1 := A * SndRate Div 1000; I2 := B * SndRate Div 1000;
  If I2 > LiveLen Then I2 := LiveLen;
  Base := LiveCur * LiveMax; S := 0;
  For K := I1 To I2 - 1 Do S := S + Abs(LiveOut[Base + K] - 128);
  If I2 > I1 Then MixEnergy := S Div (I2 - I1) Else MixEnergy := 0;
End;

{ melange vide (rien ne joue) }
Procedure LiveReset;
Var K : LongInt;
Begin
  For K := 0 To LiveMax - 1 Do Live[K] := 0;
  LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveLen := 0; LivePeak := 0; LiveFresh := 0; SndTick := 0;
End;

Procedure SndZero;
Var K : LongInt;
Begin
  For K := 0 To NSnd - 1 Do SndCount[K] := 0;
  SndDrop := 0;
End;

Procedure Pad(B, Hat, LX, LY : LongInt);
Begin
  PadApply(B, Hat, LX, LY);
End;

Procedure Press(B : LongInt);
Begin
  PadApply(B, -1, 0, 0);
  PadApply(0, -1, 0, 0);
End;

Procedure Ticks(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do GameTick;
End;

{ une touche tenue (repetition) pendant N tics }
Procedure KeyHold(Vk, N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do
  Begin
    Dummy := Ord(KeyChar(KC_VIRTUALKEY, Vk Shl 16));
    GameTick;
  End;
End;

{ terrain d'essai : terre vierge, excavatrice en (2, 2), une pierre au
  loin (le niveau ne finit pas), pas de creature }
Procedure TClear;
Var K : LongInt;
Begin
  FillChar(Gem, SizeOf(Gem), 0); FillChar(Dug, SizeOf(Dug), 0);
  FillChar(EH, SizeOf(EH), 0); FillChar(EV, SizeOf(EV), 0);
  Move(Ground, Back, SizeOf(Back));
  NBag := 0;
  For K := 0 To MaxMon - 1 Do MonA[K] := 0;
  MonLeft := 0; MonTotal := 6; MonKilled := 0; SpawnT := 30000;
  GemsLeft := 1; Gem[CI(14, 10)] := 1;
  LampOn := 0; LampDone := 0; BonusT := 0; FirOn := 0; FireCool := 0; Chain := 0; ChainT := 0; EatChain := 0;
  StartC := 2; StartR := 2; LairC := 12; LairR := 8;
  Dug[CI(2, 2)] := 1;
  Carve(CellX(2), CellY(2));
  PlacePlayer;
  State := S_PLAY; Wait := 0; Banner := '';
  PadMove := 0; PadOwn := 0; PadDir := 0; PadPrev := 0; PadLock := 0;
End;

{ galerie horizontale de (C1, R) a (C2, R) }
Procedure TTunnel(C1, C2, R : LongInt);
Var C : LongInt;
Begin
  For C := C1 To C2 Do
  Begin
    Dug[CI(C, R)] := 1;
    Carve(CellX(C), CellY(R));
    If C < C2 Then EH[CI(C, R)] := 1;
  End;
End;

{ creature K en (C, R) ; A : 1 vivante, 2 sortant du repaire (immobile
  pendant -T + 30 tics) }
Procedure TMon(K, C, R, A, T : LongInt);
Begin
  MonX[K] := CellX(C); MonY[K] := CellY(R); MonA[K] := A; MonT[K] := T; MonK[K] := 1; MonD[K] := 0;
  MonAcc[K] := 0; MonF[K] := 1; MonLc[K] := C; MonLr[K] := R;
End;

Procedure TBag(C, R, S : LongInt);
Begin
  BagX[NBag] := CellX(C); BagY[NBag] := CellY(R); BagS[NBag] := S; BagT[NBag] := 200; BagF[NBag] := R;
  Inc(NBag);
End;

Procedure RunTests;
Var K, A, E, P1, P2, T, Games, L, S0, X0, Y0, MaxMv, Over0, Lv0, Gm0, Kl0, Dt0, Sc0, Wt : LongInt;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('EXCAVAT /TEST : Excavateur (sons, manette, demonstration)');
  Frame := 0; Client := 0; InDlg := 0; AutoAll := 0; SoundOn := 1; SpeedMs := 40; CH := CHWant; CW := CWant;
  MakeSounds;
  InitBmi;
  RenderGround;

  { TEST1 : sons fabriques, aucun muet ; limite par tic ; melange }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSnd) + ' sons, ' + IStr(NSndBuf) + ' octets ; cretes creuser ' + IStr(SndPeak(SN_DIG)) +
         ', chenilles ' + IStr(SndPeak(SN_STEP)) + ', tir ' + IStr(SndPeak(SN_FIRE)) + ', touche ' +
         IStr(SndPeak(SN_HIT)) + ', ecrase ' + IStr(SndPeak(SN_CRUSH)) + ', sac ' + IStr(SndPeak(SN_FALL)) + '/' +
         IStr(SndPeak(SN_THUD)) + ', pierre ' + IStr(SndPeak(SN_GEM)) + ', or ' + IStr(SndPeak(SN_GOLD)) +
         ', vie perdue ' + IStr(SndPeak(SN_DIE)));
  For K := 0 To NSnd - 1 Do
    If SndLen[K] * 1000 Div SndRate > 1300 Then Bad('son ' + IStr(K) + ' trop long');
  { au plus trois sons par tic : les petits sons sont refuses ensuite }
  LiveReset; SndZero;
  For K := 1 To 6 Do SndAt(SN_DIG, 0, 200);
  If (SndCount[SN_DIG] <> 3) Or (SndDrop <> 3) Then Bad('limite par tic : ' + IStr(SndCount[SN_DIG]) + ' places, ' +
    IStr(SndDrop) + ' refuses');
  SndAt(SN_GEM, 0, 256);
  If SndCount[SN_GEM] <> 1 Then Bad('son important refuse apres trois petits sons');
  SndFlush;
  P1 := LivePeak;
  LiveReset; SndAt(SN_DIG, 0, 200); SndFlush; P2 := LivePeak;
  If P1 <= P2 Then Bad('melange : ' + IStr(P1) + ' pas plus fort qu''un son seul (' + IStr(P2) + ')');
  { la fin de la vie perdue reste quand une pierre arrive trois tics plus
    tard }
  LiveReset; SndAt(SN_DIE, 0, 256); SndFlush;
  LiveTicks := 3; SndAt(SN_GEM, 0, 200); SndFlush;
  E := SndLen[SN_DIE] - 3 * SpeedMs * SndRate Div 1000;
  If Abs(LiveLen - E) > 2 Then Bad('fin du son precedent perdue : ' + IStr(LiveLen) + ' au lieu de ' + IStr(E));
  E := MixEnergy(300, 600);
  LiveReset; SndAt(SN_GEM, 0, 200); SndFlush;
  If (E < 1) Or (E <= MixEnergy(300, 600)) Then Bad('fin de la vie perdue muette apres la pierre (' + IStr(E) + ')');
  { au plus un depart tous les deux tics (sauf si rien ne jouait) }
  State := S_PAUSE; LiveReset; A := LivePlays;
  Snd(SN_THUD); GameTick;
  If LivePlays <> A + 1 Then Bad('premier son pas joue tout de suite');
  Snd(SN_GEM); GameTick;
  If LivePlays <> A + 1 Then Bad('deux departs en un tic');
  GameTick;
  If LivePlays <> A + 2 Then Bad('son en attente pas joue au tic suivant');
  SoundOn := 0; SndZero; Snd(SN_GEM);
  If SndCount[SN_GEM] <> 0 Then Bad('son joue sans les sons');
  SoundOn := 1;
  Verdict('sons (' + IStr(NSnd) + ' sons, au plus trois par tic, melange, un depart tous les deux tics)');

  { TEST2 : le jeu et ses sons (terrain d'essai) }
  StartLevel0 := 1; NewGame; TClear; SndZero;
  X0 := PlX;
  KeyHold(VK_RIGHT, 30);
  ComLog('  creuser 3 cases : ' + IStr(SndCount[SN_DIG]) + ' sons de terre, ' + IStr(SndCount[SN_STEP]) +
         ' de chenilles ; excavatrice ' + IStr(PlX - X0) + ' pixels plus loin');
  If PlX <> CellX(5) Then Bad('l''excavatrice n''a pas creuse 3 cases (' + IStr(PlX - X0) + ' pixels)');
  If (SndCount[SN_DIG] < 6) Or (SndCount[SN_DIG] > 9) Then Bad('sons de terre : ' + IStr(SndCount[SN_DIG]));
  If SndCount[SN_STEP] <> 0 Then Bad('chenilles en creusant');
  A := SndCount[SN_DIG];
  KeyHold(VK_LEFT, 30);
  ComLog('  retour par la galerie : ' + IStr(SndCount[SN_DIG] - A) + ' sons de terre, ' + IStr(SndCount[SN_STEP]) +
         ' de chenilles');
  If PlX <> CellX(2) Then Bad('retour par la galerie');
  If SndCount[SN_DIG] <> A Then Bad('terre dans une galerie deja creusee');
  If SndCount[SN_STEP] < 4 Then Bad('chenilles dans la galerie : ' + IStr(SndCount[SN_STEP]));
  { pierre, huit de suite, or }
  Gem[CI(2, 3)] := 1; Inc(GemsLeft); S0 := Score;
  KeyHold(VK_DOWN, 10);
  If (SndCount[SN_GEM] <> 1) Or (Score <> S0 + 25) Then Bad('pierre ramassee (son ' + IStr(SndCount[SN_GEM]) + ')');
  Chain := 7; ChainT := 10; Gem[CI(3, 3)] := 1; Inc(GemsLeft);
  EnterCell(3, 3);
  If SndCount[SN_CHAIN] <> 1 Then Bad('huit pierres de suite sans son');
  TBag(4, 4, B_GOLD); S0 := Score;
  EnterCell(4, 4);
  If (SndCount[SN_GOLD] <> 1) Or (Score <> S0 + 500) Then Bad('or ramasse');
  { tir : une creature touchee, puis un tir contre la paroi }
  TClear; TTunnel(2, 6, 2); TMon(0, 6, 2, 1, 0);
  PFace := D_RIGHT; L := Lives; A := NShots;
  Fire;
  T := 0;
  While (FirOn <> 0) And (T < 40) Do
  Begin
    GameTick; Inc(T);
  End;
  If (MonKilled <> 1) Or (SndCount[SN_FIRE] <> 1) Or (SndCount[SN_HIT] <> 1) Or (Lives <> L) Then
    Bad('tir sur une creature (tues ' + IStr(MonKilled) + ', tir ' + IStr(SndCount[SN_FIRE]) + ', touche ' +
        IStr(SndCount[SN_HIT]) + ')');
  FireCool := 0; FirOn := 0; PFace := D_LEFT; PDir := 0;
  Fire; Ticks(3);
  If (FirOn <> 0) Or (SndCount[SN_FIZZ] <> 1) Then Bad('tir contre la paroi');
  { sacs : un etage (pose), deux etages (ouvert) sur une creature }
  TClear; SndZero;
  TBag(8, 1, B_REST); Dug[CI(8, 2)] := 1;
  TBag(10, 0, B_REST); Dug[CI(10, 1)] := 1; Dug[CI(10, 2)] := 1;
  TMon(0, 10, 2, 2, -60);
  Ticks(70);
  ComLog('  sacs : ' + IStr(SndCount[SN_WOBBLE]) + ' balancements, ' + IStr(SndCount[SN_FALL]) + ' chutes, ' +
         IStr(SndCount[SN_THUD]) + ' pose, ' + IStr(SndCount[SN_OPEN]) + ' ouvert, ' + IStr(SndCount[SN_CRUSH]) +
         ' creature ecrasee');
  If (BagS[0] <> B_REST) Or (RowOf(BagY[0]) <> 2) Or (SndCount[SN_THUD] <> 1) Then Bad('sac tombe d''un etage');
  If (BagS[1] <> B_GOLD) Or (SndCount[SN_OPEN] <> 1) Then Bad('sac tombe de deux etages');
  If (SndCount[SN_WOBBLE] <> 2) Or (SndCount[SN_FALL] <> 2) Then Bad('balancements ou chutes');
  If (MonA[0] <> 0) Or (SndCount[SN_CRUSH] <> 1) Then Bad('creature ecrasee');
  { lanterne, creature attrapee, vie supplementaire }
  TClear; SndZero; MonTotal := 2;
  TMon(0, 12, 8, 2, 0);
  KillMonster(0, 250);
  If (LampOn = 0) Or (SndCount[SN_LAMPON] <> 1) Then Bad('lanterne qui parait');
  MonTotal := 6;   { le niveau ne finit pas quand la creature est attrapee }
  LairC := 2; LairR := 2;
  GameTick;
  If (BonusT = 0) Or (SndCount[SN_LAMP] <> 1) Then Bad('lanterne prise');
  TMon(1, 2, 2, 1, 0); L := Lives;
  GameTick;
  If (MonA[1] <> 0) Or (SndCount[SN_EAT] <> 1) Or (Lives <> L) Then Bad('creature attrapee sous la lanterne');
  Score := 19990; NextLife := 20000; L := Lives;
  AddScore(25);
  If (Lives <> L + 1) Or (SndCount[SN_LIFE] <> 1) Then Bad('vie supplementaire');
  { vie perdue, niveau fini, partie finie }
  BonusT := 0; LairC := 12; LairR := 8;
  TMon(2, 2, 2, 1, 0); L := Lives;
  GameTick;
  If (State <> S_DIE) Or (Lives <> L - 1) Or (SndCount[SN_DIE] <> 1) Then
    Bad('vie perdue (etat ' + IStr(State) + ', vies ' + IStr(Lives) + ' au lieu de ' + IStr(L - 1) + ', son ' +
        IStr(SndCount[SN_DIE]) + ')');
  Ticks(55);
  If State <> S_PLAY Then Bad('pas de reprise apres la vie perdue');
  GemsLeft := 0; Lv0 := Level;
  GameTick;
  If (State <> S_LEVEL) Or (SndCount[SN_LEVEL] <> 1) Then Bad('niveau fini');
  A := SndCount[SN_START];
  Ticks(62);
  If (Level <> Lv0 + 1) Or (State <> S_PLAY) Or (SndCount[SN_START] <> A + 1) Then Bad('niveau suivant');
  Lives := 1; PlayerDie;
  Ticks(55);
  If (State <> S_OVER) Or (SndCount[SN_OVER] <> 1) Or (LastEnd <> SN_OVER) Then Bad('partie finie');
  Verdict('jeu et sons (creuser, chenilles, pierres, or, tir, sacs, lanterne, vie, niveau, fin)');

  { TEST3 : manette (etats fabriques passes a PadApply) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 1; PadPrev := 0; PadDir := 0; RumbleN := 0;
  AutoAll := 0; NewGame; TClear;
  Pad(GB_RIGHT, -1, 0, 0);
  If (KeyDir <> D_RIGHT) Or (KeyNew <> 1) Then Bad('croix droite');
  Pad(0, -1, 0, 0);
  If KeyDir <> 0 Then Bad('croix lachee');
  Pad(0, 2, 0, 0);
  If KeyDir <> D_RIGHT Then Bad('chapeau droite');
  Pad(0, 4, 0, 0);
  If KeyDir <> D_DOWN Then Bad('chapeau bas');
  Pad(0, 6, 0, 0);
  If KeyDir <> D_LEFT Then Bad('chapeau gauche');
  Pad(0, 0, 0, 0);
  If KeyDir <> D_UP Then Bad('chapeau haut');
  Pad(0, -1, 0, 0);
  Pad(0, -1, 30000, 0);
  If KeyDir <> D_RIGHT Then Bad('stick droite');
  Pad(0, -1, 8000, -9000);
  If KeyDir <> 0 Then Bad('zone morte du stick');
  Pad(0, -1, 0, -30000);
  If KeyDir <> D_DOWN Then Bad('stick bas');
  Pad(0, -1, 20000, 25000);
  If KeyDir <> D_UP Then Bad('stick : l''axe le plus incline');
  Pad(0, -1, 0, 0);
  Pad(GB_RIGHT, -1, 0, 0); Pad(GB_RIGHT Or GB_UP, -1, 0, 0);
  If KeyDir <> D_UP Then Bad('la direction nouvellement poussee ne l''emporte pas');
  Pad(GB_RIGHT Or GB_UP, -1, 0, 0);
  If KeyDir <> D_UP Then Bad('direction tenue perdue');
  Pad(GB_RIGHT, -1, 0, 0);
  If KeyDir <> D_RIGHT Then Bad('retour a la direction encore tenue');
  Pad(0, -1, 0, 0);
  { conduite : tenue 25 tics (75 pixels), lachee : arret a la case
    suivante }
  TClear; X0 := PlX;
  For K := 1 To 25 Do
  Begin
    Pad(GB_RIGHT, -1, 0, 0); GameTick;
  End;
  If PlX <> X0 + 75 Then Bad('conduite a la manette : ' + IStr(PlX - X0) + ' pixels en 25 tics');
  For K := 1 To 15 Do
  Begin
    Pad(0, -1, 0, 0); GameTick;
  End;
  If PlX <> CellX(5) Then Bad('arret a la case suivante : ' + IStr(PlX - X0) + ' pixels');
  { A maintenu : un tir des qu'il est recharge ; B aussi }
  TClear; A := NShots;
  Pad(GB_A, -1, 0, 0);
  If NShots <> A + 1 Then Bad('A : tir');
  Pad(GB_A, -1, 0, 0);
  If NShots <> A + 1 Then Bad('A tenu : deux tirs sans recharge');
  FirOn := 0; FireCool := 0;
  Pad(GB_A, -1, 0, 0);
  If NShots <> A + 2 Then Bad('A tenu : pas de tir apres la recharge');
  Pad(0, -1, 0, 0); FirOn := 0; FireCool := 0;
  Press(GB_B);
  If NShots <> A + 3 Then Bad('B : tir');
  { Start : pause ; Affichage : nouvelle partie }
  Press(GB_MENU);
  If State <> S_PAUSE Then Bad('Start : pause');
  Press(GB_MENU);
  If State <> S_PLAY Then Bad('Start : reprise');
  Score := 1234;
  Press(GB_VIEW);
  If (Score <> 0) Or (State <> S_PLAY) Then Bad('Affichage : nouvelle partie');
  { vibrations : vie perdue (pas sans l'option, pas en demonstration) }
  TClear; L := RumbleN;
  PlayerDie;
  If RumbleN <> L + 1 Then Bad('pas de vibration a la vie perdue');
  PadVib := 0; State := S_PLAY;
  PlayerDie;
  If RumbleN <> L + 1 Then Bad('vibration sans l''option');
  PadVib := 1;
  { X : demonstration ; A l'arrete sans tirer }
  Press(GB_X);
  If AutoAll <> 1 Then Bad('X : demonstration');
  State := S_PLAY; PlayerDie;
  If RumbleN <> L + 1 Then Bad('vibration pendant la demonstration');
  NewGame; A := NShots;
  Pad(GB_A, -1, 0, 0);
  If (AutoAll <> 0) Or (NShots <> A) Then Bad('A n''a pas arrete la demonstration (ou a tire)');
  Pad(GB_A, -1, 0, 0);
  If NShots <> A Then Bad('A encore tenu apres l''arret : tir');
  Pad(0, -1, 0, 0); Press(GB_A);
  If NShots <> A + 1 Then Bad('A apres l''arret de la demonstration');
  Press(GB_X); Pad(0, -1, 0, 30000); Pad(0, -1, 0, 0);
  If AutoAll <> 0 Then Bad('le stick n''a pas arrete la demonstration');
  Press(GB_X); Pad(0, 2, 0, 0); Pad(0, -1, 0, 0);
  If AutoAll <> 0 Then Bad('la croix n''a pas arrete la demonstration');
  { A apres la fin : nouvelle partie }
  GameOver; Score := 77;
  Press(GB_A);
  If (State <> S_PLAY) Or (Score <> 0) Then Bad('A apres la fin');
  PadOk := 0; PadUse := 0; PadConn := 0;
  Verdict('manette (croix, chapeau, stick et zone morte, priorite, conduite, A/B tenus, Start, Affichage, X, ' +
          'vibrations)');

  { TEST4 : demonstration (minuterie simulee, trois parties completes) }
  Seed := 4321; StartLevel0 := 1;
  StartDemo; SndZero;
  NLevels := 0; NDeaths := 0; NKills := 0; NShots := 0;
  T := 0; Games := 0; MaxMv := 0; Over0 := 0; Wt := 99999;
  Lv0 := 0; Gm0 := 0; Kl0 := 0; Dt0 := 0; Sc0 := 0;
  While (Games < 3) And (T < 200000) Do
  Begin
    X0 := PlX; Y0 := PlY; S0 := State;
    GameTick; Inc(T);
    If (S0 = S_PLAY) And (State = S_PLAY) And (Abs(PlX - X0) + Abs(PlY - Y0) > MaxMv) Then
      MaxMv := Abs(PlX - X0) + Abs(PlY - Y0);
    If (Over0 = 0) And (State = S_OVER) Then
    Begin
      Inc(Games);
      ComLog('  partie ' + IStr(Games) + ' : ' + IStr(Score) + ' points, niveau ' + IStr(Level) + ', ' +
             IStr(NLevels - Lv0) + ' niveaux finis, ' + IStr(SndCount[SN_GEM] - Gm0) + ' pierres, ' +
             IStr(NKills - Kl0) + ' creatures vaincues, ' + IStr(NDeaths - Dt0) + ' vies perdues, ' +
             IStr(T - Sc0) + ' tics');
      Lv0 := NLevels; Gm0 := SndCount[SN_GEM]; Kl0 := NKills; Dt0 := NDeaths; Sc0 := T;
      If LastEnd <> SN_OVER Then Bad('son de fin de la demonstration');
      E := 0;
      While (State = S_OVER) And (E < DemoWaitGame + 10) Do
      Begin
        GameTick; Inc(E); Inc(T);
      End;
      If (E < DemoWaitGame) Or (State = S_OVER) Then Bad('partie suivante apres ' + IStr(E) + ' tics');
      If AutoAll = 0 Then Bad('la demonstration s''est arretee seule');
      Sc0 := T;
    End;
    If State = S_OVER Then Over0 := 1 Else Over0 := 0;
  End;
  ComLog('  demonstration : ' + IStr(Games) + ' parties, ' + IStr(T) + ' tics (' + IStr(T * SpeedMs Div 1000) +
         ' s), ' + IStr(NLevels) + ' niveaux finis, ' + IStr(SndCount[SN_GEM]) + ' pierres, ' + IStr(NKills) +
         ' creatures, ' + IStr(NShots) + ' tirs ; au plus ' + IStr(MaxMv) + ' pixels par tic');
  ComLog('  sons de la demonstration : creuser ' + IStr(SndCount[SN_DIG]) + ', chenilles ' + IStr(SndCount[SN_STEP]) +
         ', tir ' + IStr(SndCount[SN_FIRE]) + ', touche ' + IStr(SndCount[SN_HIT]) + ', sacs ' +
         IStr(SndCount[SN_FALL]) + ', or ' + IStr(SndCount[SN_GOLD]) + ', refuses ' + IStr(SndDrop));
  If Games < 3 Then Bad('trois parties de demonstration non finies');
  If NLevels < 1 Then Bad('aucun niveau fini en demonstration');
  If MaxMv > 3 Then Bad('plus vite que le jeu : ' + IStr(MaxMv) + ' pixels par tic');
  If (SndCount[SN_DIG] = 0) Or (SndCount[SN_GEM] < 20) Or (SndCount[SN_FIRE] = 0) Then Bad('sons de la demonstration');
  If NKills = 0 Then Bad('aucune creature vaincue');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('x')));
  If AutoAll <> 0 Then Bad('une touche n''a pas arrete la demonstration');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('d')));
  If AutoAll <> 1 Then Bad('D : demonstration');
  Ticks(3);
  Click(100, 100);
  If AutoAll <> 0 Then Bad('un clic n''a pas arrete la demonstration');
  StartDemo; Command(CM_SOUND);
  If (AutoAll <> 1) Or (SoundOn <> 0) Then Bad('Sons pendant la demonstration');
  Command(CM_SOUND);
  Command(CM_NEW);
  If (AutoAll <> 0) Or (State <> S_PLAY) Then Bad('Nouvelle partie n''a pas arrete la demonstration');
  StartDemo; Command(CM_DEMO);
  If AutoAll <> 0 Then Bad('Partie -> Demonstration ne l''arrete pas');
  Verdict('demonstration (3 parties completes, rythme du jeu, partie suivante apres 4 s, arret)');

  { TEST5 : reglages (EXCAVAT.INI) }
  SoundOn := 0; PadUse := 0; PadVib := 0; PadIdx := 2; SpeedMs := 55;
  SaveIni;
  SoundOn := 1; PadUse := 1; PadVib := 1; PadIdx := 0; SpeedMs := 40;
  IniParse;
  If (SoundOn <> 0) Or (PadUse <> 0) Or (PadVib <> 0) Or (PadIdx <> 2) Or (SpeedMs <> 55) Then
    Bad('reglages ecrits puis relus');
  IniLine('Vitesse=12'); IniLine('Son=x'); IniLine('son=1'); IniLine('NumManette=9');
  If (SpeedMs <> 55) Or (SoundOn <> 1) Or (PadIdx <> 3) Then Bad('reglage invalide accepte (ou minuscules refusees)');
  SpeedMs := 40;
  Verdict('reglages (EXCAVAT.INI)');

  ComLog('EXCAVAT /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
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


Var
  Fl, H0, H1, H2, H3, H4, Sw, Sh, Fw, Fh, M, K, E, X, Y, Dis : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; AutoAll := 0; Banner := ''; Banner2 := ''; NSpr := 0; NDirty := 0; Best := 0; Tick := 0;
  Client := 0; Frame := 0; Lives := 3; Level := 1; StartLevel0 := 1; State := S_PLAY; SpeedMs := 40; KeyDir := 0;
  TestMode := 0; InDlg := 0; CarveCnt := 0; PDug := 0; PMoved := 0; DigCool := 0; StepCool := 0; LastEnd := -1;
  RumbleN := 0; NDeaths := 0; NLevels := 0; NShots := 0; NKills := 0; PadLock := 0;
  SoundOn := 1; MdmFn := 0; LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveMin := 0; LiveCur := 0;
  LiveLen := 0; LivePeak := 0; LivePlays := 0; LiveFresh := 0; SndTick := 0; SndDrop := 0;
  For K := 0 To NSnd - 1 Do SndCount[K] := 0;
  { manette : rien tant que GAMEPAD.DLL n'est pas chargee (pas en /TEST) }
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0;
  RumbleT := 0; PadDir := 0; PadMove := 0; PadOwn := 0;
  IniPathSet;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If S = '/TEST' Then TestMode := 1;
  End;
  If TestMode = 0 Then LoadIni;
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
    If S = '/NOSOUND' Then SoundOn := 0;
  End;
  For K := 0 To MaxPart - 1 Do QLife[K] := 0;
  For K := 0 To MaxMon - 1 Do MonA[K] := 0;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MakeSounds;
  MdmInit;
  PadLoad;
  If PadOk <> 0 Then
  Begin
    { manette deja branchee }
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
  InitBmi;
  RenderGround;
  Dummy := WinRegisterClass(Hab, Z('EXCAVAT'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('EXCAVAT'), Z2('Excavateur'),
                              0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause' + Chr(9) + 'P');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + '~monstration' + Chr(9) + 'D');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  H3 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_SLOW, 'Vitesse ~lente');
  MItem(MIS_TEXT, 0, CM_NORMAL, 'Vitesse ~normale');
  MItem(MIS_TEXT, 0, CM_FAST, 'Vitesse ~rapide');
  MenuClose(H3, 3);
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
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos d''Excavateur');
  MenuClose(H2, 3);
  MenuClose(H0, 4);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - Fh;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  SetMarks;
  SetTitle;
  NewGame;
  Dummy := WinStartTimer(Hab, Client, 1, SpeedMs);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
