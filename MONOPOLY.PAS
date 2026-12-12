{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: MONOPOLY - Immopolis, jeu de proprietes immobilieres pour le
                Presentation Manager d'OS2-Zero (dossier Jeux du bureau),
                d'apres le prototype MONOPOLY.PAS du depot 7iles.
}

Program IMMOPOLIS;

{$R-,S-,I-}

{ Compilation : OS2PC MONOPOLY.PAS   (produit MONOPOLY.EXE)

  Immopolis est un jeu de proprietes immobilieres de 2 a 6 joueurs
  (humains ou ordinateur), porte du prototype MONOPOLY.PAS du depot 7iles
  (Turbo Pascal et BGI, 4 joueurs, achats et loyers simples) vers le
  Presentation Manager d'OS2-Zero et complete : toutes les regles
  classiques, boites de dialogue de PM, ordinateur a trois niveaux,
  sauvegarde. Les noms des 40 cases, le texte des cartes, les pions et
  tous les dessins sont originaux : rues, quais, places et boulevards
  inventes dans le gout des villes francophones, du plus modeste (Ruelle
  des Potiers) au plus prestigieux (Terrasse du Chateau).

  Le plateau
  ----------
  40 cases : Depart, 22 terrains en 8 groupes de couleur (brun, bleu ciel,
  rose, orange, rouge, jaune, vert, bleu marine), 4 gares (Gare du Palais,
  Gare Centrale, Gare Maritime, Gare des Cantons), 2 compagnies
  (Hydro-Cite, Societe des Eaux Vives), 3 cases Hasard, 3 cases Coffre
  commun, 2 impots (Impot foncier 200, Taxe de prestige 100), la Prison
  (simple visite), le Stationnement gratuit et Allez en prison.

  Regles (classiques)
  -------------------
  - Chaque joueur recoit 1 500 $. On lance deux des et on avance. Un
    double fait rejouer ; au troisieme double de suite, on va en prison.
  - Passer par le Depart (ou s'y arreter) rapporte 200 $.
  - Une propriete libre peut etre achetee au prix indique ; si le joueur
    refuse, elle est mise aux encheres entre tous les joueurs.
  - Loyer d'un terrain : loyer de base, double si le proprietaire a tout
    le groupe et que le terrain est nu, puis selon les maisons (1 a 4) ou
    l'hotel. Gares : 25, 50, 100 ou 200 $ selon le nombre de gares du
    proprietaire. Compagnies : 4 fois les des (une compagnie) ou 10 fois
    (les deux). Pas de loyer sur une propriete hypothequee.
  - Construction : seulement sur un groupe complet sans hypotheque, de
    facon egale (un terrain n'a jamais deux maisons de plus qu'un autre du
    groupe) ; l'hotel remplace quatre maisons (qui retournent a la
    banque). La banque n'a que 32 maisons et 12 hotels. Les batiments se
    revendent a moitie prix, de facon egale aussi.
  - Hypotheque : la banque prete la moitie du prix ; pour lever
    l'hypotheque, on rembourse ce montant plus 10 %. On ne peut pas
    hypothequer un terrain dont le groupe porte des batiments. Celui qui
    recoit une propriete hypothequee (echange, faillite) paie tout de
    suite les 10 %.
  - Prison : on y va par la case Allez en prison, une carte ou trois
    doubles. Pour sortir : payer 50 $, utiliser une carte de sortie, ou
    faire un double (on avance alors du resultat, sans rejouer). Apres le
    troisieme essai manque, on paie 50 $ et on avance. En prison, on
    touche quand meme ses loyers.
  - Impots : Impot foncier 200 $, Taxe de prestige 100 $.
  - Cartes : 16 cartes Hasard et 16 cartes Coffre commun, melangees au
    debut ; les cartes de sortie de prison sont gardees jusqu'a leur
    usage, puis remises sous le paquet.
  - Echanges entre joueurs : proprietes (sans batiments dans leur groupe),
    argent et cartes de sortie de prison.
  - Faillite : un joueur qui ne peut pas payer, meme en vendant ses
    batiments et en hypothequant tout, est elimine. Ses biens vont a son
    creancier (un joueur) ; envers la banque, ses proprietes sont remises
    aux encheres. Le dernier joueur en lice gagne.
  - Partie limitee (menu Options ou boite Nouvelle partie) : en minutes ou
    en tours ; a la limite, le joueur le plus riche (argent, proprietes
    au prix d'achat, hypothequees a moitie, batiments au prix de
    construction) gagne.

  L'ordinateur
  ------------
  Trois niveaux (facile, normal, difficile) par joueur. L'ordinateur
  achete selon son argent et la valeur du terrain pour lui (groupe a
  completer, groupe a bloquer), encherit jusqu'a sa valeur, construit
  sur ses groupes complets en gardant une reserve (le niveau difficile la
  calcule d'apres les loyers les plus dangereux du plateau et garde des
  maisons quand la banque en manque), hypotheque et vend pour payer,
  leve ses hypotheques quand il est riche, choisit de sortir de prison ou
  d'y rester (fin de partie), juge les echanges (il refuse de donner un
  groupe complet sans contrepartie) et en propose : echange de terrains
  qui complete un groupe pour chacun, ou achat d'un terrain contre
  argent. Au fil des tours (toutes les 25), il devient plus conciliant
  dans les echanges et rachete les terrains isoles d'un groupe partage,
  pour qu'une partie bloquee finisse par se denouer.

  Fenetre
  -------
  A gauche, le plateau carre (408 x 408 points, image en memoire montree
  par GpiDrawBits) : bandes de couleur, noms abreges en petits
  caracteres (police de 5 points dessinee dans le programme), prix,
  maisons et hotels sur les bandes, marque de couleur du proprietaire,
  hachures des proprietes hypothequees, pions (voilier, coeur, etoile,
  feuille d'erable, couronne, montgolfiere). Au centre : le nom du jeu,
  les deux paquets de cartes, les des (animes) et les derniers evenements
  du journal ; la fiche de titre de propriete (comme une vraie carte) d'une
  case cliquee, la carte tiree. Une info-bulle donne le nom complet de la
  case sous le pointeur. A droite, le panneau des joueurs (pion, nom,
  argent, carte des proprietes possedees, prison), les boutons d'action
  et la case choisie. En bas, la barre d'etat.

  Boites de dialogue de PM (WinCreateDlg, modeles construits en memoire) :
  Nouvelle partie (2 a 6 joueurs, type, nom, pion, limite), achat,
  enchere, construction, hypotheques, echange, prison, dette, journal,
  regles et cartes.

  Commandes : Espace (lancer les des, continuer), Entree (terminer le
  tour), C (construire), H (hypotheques), E (echanger), J (journal),
  fleches (choisir une case), Echap (fermer la fiche), F1 (regles), F2
  (nouvelle partie), F3 (ouvrir), F4 (enregistrer). Souris : boutons du
  panneau, clic sur une case (fiche).

  GAMERS.DLL (chargee par DosLoadModule ; le jeu s'en passe si elle
  manque) : GmGameStart au debut d'une partie avec au moins un humain,
  GmGameEnd a la fin (pointage : fortune finale du meilleur joueur
  humain), GmAward a la victoire (or contre un ordinateur difficile,
  argent contre normal, bronze sinon).

  Sauvegarde : C:\IMMOPOLI.SAV (fichier texte), menu Partie.

  Parametres : /SEED:n ; /AUTO (demonstration : quatre ordinateurs
  jouent, partie limitee a 200 tours, puis une autre commence) ; /NOSOUND ; /TEST (essais des regles sans fenetre, resultats
  sur le port serie COM1 : plateau, loyers, groupes, construction egale,
  banque limitee, hypotheques, prison, cartes, encheres, echanges,
  faillite, sauvegarde et parties automatiques completes). }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_INITMENU = $0033; WM_MENUEND = $0035; WM_INITDLG = $003B;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A;
  WM_USER = $1000; WM_STARTUP = $1001;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  FS_DLGBORDER = $80;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_ERROR = $40;
  MB_MOVEABLE = $4000;
  MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = 8; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
  VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F4 = $23;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  { controles et dialogues }
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000; WS_DISABLED = $40000000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2; DT_CENTER = $100; DT_WORDBREAK = $4000; DT_VCENTER = $400;
  CBS_DROPDOWNLIST = 4; ES_MARGIN = 8; ES_AUTOSCROLL = 4;
  EM_SETTEXTLIMIT = $0143; BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162; LM_SELECTITEM = $0164;
  LM_QUERYSELECTION = $0165; LM_SETITEMTEXT = $0166; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5; BN_CLICKED = 1;
  DID_OK = 1; DID_CANCEL = 2;
  WCC_FRAME = 1; WCC_COMBO = 2; WCC_BUTTON = 3; WCC_STATIC = 5; WCC_ENTRY = 6; WCC_LIST = 7;

  { commandes des menus }
  CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_STATS = 104; CM_QUIT = 105; CM_JOURNAL = 106;
  CM_ONLINE = 107; CM_CHAT = 108;
  CM_ROLL = 151; CM_END = 152; CM_BUILD = 153; CM_MORT = 154; CM_TRADE = 155; CM_GIVEUP = 156;
  CM_SPD0 = 201; CM_SPD1 = 202; CM_SPD2 = 203; CM_SOUND = 211; CM_DEMO = 212; CM_ANIM = 213;
  CM_LIM0 = 221; { CM_LIM0 + 0..6 }
  CM_RULES = 301; CM_KEYS = 302; CM_CARDS = 303; CM_ABOUT = 304;

  { fenetre et images }
  CWant = 624; CHWant = 434;
  BW = 408; BH = 408; OX = 4; OY = 2;
  PW = 204; PH = 408; PX0 = 416;
  CC = 51; CS = 34;            { taille d'un coin et largeur d'une case }
  SndRate = 11025;

  { sortes de cases }
  SK_GO = 0; SK_LOT = 1; SK_RAIL = 2; SK_UTIL = 3; SK_CHANCE = 4; SK_CHEST = 5; SK_TAX = 6; SK_JAIL = 7;
  SK_PARK = 8; SK_GOJAIL = 9;
  MaxP = 6;
  { phases du tour }
  PH_NONE = 0; PH_START = 1; PH_ROLL = 2; PH_MOVE = 3; PH_CARD = 4; PH_END = 5; PH_OVER = 6;
  { types de joueur }
  PT_HUMAN = 0; PT_EASY = 1; PT_NORMAL = 2; PT_HARD = 3;
  { effets des cartes }
  E_GOTO = 1; E_NEARUTIL = 2; E_NEARRAIL = 3; E_CASH = 4; E_PAY = 5; E_JAILFREE = 6; E_BACK3 = 7;
  E_JAIL = 8; E_REPAIRS = 9; E_PAYEACH = 10; E_COLLECT = 11;

  { couleurs de la palette des images }
  C_BLACK = 0; C_WHITE = 1; C_GRAY = 2; C_DGRAY = 3; C_LGRAY = 4; C_PAPER = 5; C_CENTER = 6; C_CENTER2 = 7;
  C_LINE = 8; C_TEXT = 9; C_GRP = 10;           { 10..17 : groupes }
  C_PL = 20;                                     { 20..25 : joueurs, 26..31 clairs, 32..37 fonces }
  C_HOUSE = 40; C_HOUSE2 = 41; C_HOTEL = 42; C_HOTEL2 = 43; C_HATCH = 44; C_SEL = 45; C_HILITE = 46;
  C_HEAD = 47; C_HEADT = 48; C_GOLD = 49; C_NAVY = 50; C_RED = 51; C_GREEN = 52; C_ORANGE = 53; C_SKY = 54;
  C_BROWN = 55; C_TIP = 56; C_SHADOW = 57; C_CARD = 58; C_PARCH = 59; C_DIE = 60; C_PIP = 61; C_SKYL = 62;
  C_SKYL2 = 63; C_WIN = 64; C_JAIL = 65; C_JAIL2 = 66; C_BLUE = 67; C_DRED = 68; C_DGREEN = 69; C_YEL = 70;
  C_ORANGE2 = 71; C_SKY2 = 72; C_BTN = 73; C_BTNL = 74; C_BTND = 75; C_PANEL = 76; C_MID = 77;

  { le plateau : sorte, groupe, prix (ou montant de l'impot) }
  SqKind : Array[0..39] Of Byte = (
    0, 1, 5, 1, 6, 2, 1, 4, 1, 1, 7, 1, 3, 1, 1, 2, 1, 5, 1, 1,
    8, 1, 4, 1, 1, 2, 1, 1, 3, 1, 9, 1, 1, 5, 1, 2, 4, 1, 6, 1);
  SqGrp : Array[0..39] Of Byte = (
    0, 1, 0, 1, 0, 9, 2, 0, 2, 2, 0, 3, 10, 3, 3, 9, 4, 0, 4, 4,
    0, 5, 0, 5, 5, 9, 6, 6, 10, 6, 0, 7, 7, 0, 7, 9, 0, 8, 0, 8);
  SqPrice : Array[0..39] Of LongInt = (
    0, 60, 0, 60, 200, 200, 100, 0, 100, 120, 0, 140, 150, 140, 160, 200, 180, 0, 180, 200,
    0, 220, 0, 220, 240, 200, 260, 260, 150, 280, 0, 300, 300, 0, 320, 200, 0, 350, 100, 400);
  GrpHouse : Array[1..8] Of LongInt = (50, 50, 100, 100, 150, 150, 200, 200);
  GrpSize : Array[1..10] Of LongInt = (2, 3, 3, 3, 3, 3, 3, 2, 4, 2);
  GrpName : Array[1..10] Of String[12] = ('brun', 'bleu ciel', 'rose', 'orange', 'rouge', 'jaune', 'vert',
    'bleu marine', 'gares', 'compagnies');
  RailRent : Array[1..4] Of LongInt = (25, 50, 100, 200);
  { loyers des terrains : nu, 1 a 4 maisons, hotel }
  RentT : Array[0..239] Of LongInt = (
       0,    0,    0,    0,    0,    0,   {  0 }
       2,   10,   30,   90,  160,  250,   {  1 }
       0,    0,    0,    0,    0,    0,   {  2 }
       4,   20,   60,  180,  320,  450,   {  3 }
       0,    0,    0,    0,    0,    0,   {  4 }
       0,    0,    0,    0,    0,    0,   {  5 }
       6,   30,   90,  270,  400,  550,   {  6 }
       0,    0,    0,    0,    0,    0,   {  7 }
       6,   30,   90,  270,  400,  550,   {  8 }
       8,   40,  100,  300,  450,  600,   {  9 }
       0,    0,    0,    0,    0,    0,   { 10 }
      10,   50,  150,  450,  625,  750,   { 11 }
       0,    0,    0,    0,    0,    0,   { 12 }
      10,   50,  150,  450,  625,  750,   { 13 }
      12,   60,  180,  500,  700,  900,   { 14 }
       0,    0,    0,    0,    0,    0,   { 15 }
      14,   70,  200,  550,  750,  950,   { 16 }
       0,    0,    0,    0,    0,    0,   { 17 }
      14,   70,  200,  550,  750,  950,   { 18 }
      16,   80,  220,  600,  800, 1000,   { 19 }
       0,    0,    0,    0,    0,    0,   { 20 }
      18,   90,  250,  700,  875, 1050,   { 21 }
       0,    0,    0,    0,    0,    0,   { 22 }
      18,   90,  250,  700,  875, 1050,   { 23 }
      20,  100,  300,  750,  925, 1100,   { 24 }
       0,    0,    0,    0,    0,    0,   { 25 }
      22,  110,  330,  800,  975, 1150,   { 26 }
      22,  110,  330,  800,  975, 1150,   { 27 }
       0,    0,    0,    0,    0,    0,   { 28 }
      24,  120,  360,  850, 1025, 1200,   { 29 }
       0,    0,    0,    0,    0,    0,   { 30 }
      26,  130,  390,  900, 1100, 1275,   { 31 }
      26,  130,  390,  900, 1100, 1275,   { 32 }
       0,    0,    0,    0,    0,    0,   { 33 }
      28,  150,  450, 1000, 1200, 1400,   { 34 }
       0,    0,    0,    0,    0,    0,   { 35 }
       0,    0,    0,    0,    0,    0,   { 36 }
      35,  175,  500, 1100, 1300, 1500,   { 37 }
       0,    0,    0,    0,    0,    0,   { 38 }
      50,  200,  600, 1400, 1700, 2000);  { 39 }

  { noms complets (CP850) }
  SqName : Array[0..39] Of String[30] = (
    'D'#130'part', 'Ruelle des Potiers', 'Coffre commun', 'Impasse du Vieux-Puits', 'Imp'#147't foncier',
    'Gare du Palais', 'Rue des Cordiers', 'Hasard', 'Rue des Cerisiers', 'Place du March'#130'-Neuf',
    'Prison', 'Rue des Orf'#138'vres', 'Hydro-Cit'#130, 'Quai des Mariniers', 'Place des Drapiers',
    'Gare Centrale', 'Rue du Carillon', 'Coffre commun', 'Boulevard des '#144'rables', 'Place de la Fonderie',
    'Stationnement gratuit', 'Avenue des Tilleuls', 'Hasard', 'Quai des P'#136'cheurs', 'Place du Beffroi',
    'Gare Maritime', 'Rue des Jardins', 'Avenue du Lac', 'Soci'#130't'#130' des Eaux Vives', 'Cour du Pressoir',
    'Allez en prison', 'Avenue des Consuls', 'Quai des Cygnes', 'Coffre commun', 'Boulevard du Belv'#130'd'#138're',
    'Gare des Cantons', 'Hasard', 'Esplanade des Remparts', 'Taxe de prestige', 'Terrasse du Ch'#131'teau');
  { noms abreges du plateau (petits caracteres, lignes separees par |) }
  SqAbbr : Array[0..39] Of String[30] = (
    '', 'RUELLE|DES|POTIERS', 'COFFRE|COMMUN', 'IMPASSE|VIEUX-|PUITS', 'IMPOT|FONCIER',
    'GARE DU|PALAIS', 'RUE DES|CORDIERS', 'HASARD', 'RUE DES|CERISIERS', 'PLACE DU|MARCHE-|NEUF',
    '', 'RUE DES|ORFEVRES', 'HYDRO-|CITE', 'QUAI DES|MARINIERS', 'PLACE DES|DRAPIERS',
    'GARE|CENTRALE', 'RUE DU|CARILLON', 'COFFRE|COMMUN', 'BOULEVARD|DES|ERABLES', 'PL. DE LA|FONDERIE',
    '', 'AVENUE|DES|TILLEULS', 'HASARD', 'QUAI DES|PECHEURS', 'PLACE DU|BEFFROI',
    'GARE|MARITIME', 'RUE DES|JARDINS', 'AVENUE|DU LAC', 'EAUX|VIVES', 'COUR DU|PRESSOIR',
    '', 'AVENUE|DES|CONSULS', 'QUAI DES|CYGNES', 'COFFRE|COMMUN', 'BOULEVARD|DU|BELVEDERE',
    'GARE DES|CANTONS', 'HASARD', 'ESPLANADE|DES|REMPARTS', 'TAXE DE|PRESTIGE', 'TERRASSE|DU|CHATEAU');

  { cartes Hasard : effet, parametre, second parametre }
  HzEff : Array[0..15] Of Byte = (E_GOTO, E_GOTO, E_GOTO, E_NEARUTIL, E_NEARRAIL, E_NEARRAIL, E_CASH, E_JAILFREE,
    E_BACK3, E_JAIL, E_REPAIRS, E_PAY, E_GOTO, E_GOTO, E_PAYEACH, E_CASH);
  HzPar : Array[0..15] Of LongInt = (0, 24, 11, 0, 0, 0, 50, 0, 0, 0, 25, 15, 5, 39, 50, 150);
  HzPar2 : Array[0..15] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0);
  { cartes Coffre commun }
  CfEff : Array[0..15] Of Byte = (E_GOTO, E_CASH, E_PAY, E_CASH, E_JAILFREE, E_JAIL, E_CASH, E_CASH, E_COLLECT,
    E_CASH, E_PAY, E_PAY, E_CASH, E_REPAIRS, E_CASH, E_CASH);
  CfPar : Array[0..15] Of LongInt = (0, 200, 50, 50, 0, 0, 100, 20, 10, 100, 100, 50, 25, 40, 10, 100);
  CfPar2 : Array[0..15] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 115, 0, 0);
  { texte des cartes (deux morceaux de 120 caracteres au plus) }
  HzText : Array[0..31] Of String[120] = (
    'Avancez jusqu''au D'#130'part.', 'Recevez 200 $.',
    'Rendez-vous '#133' la Place du Beffroi.', 'Si vous passez par le D'#130'part, recevez 200 $.',
    'Allez faire vos emplettes Rue des Orf'#138'vres.', 'Si vous passez par le D'#130'part, recevez 200 $.',
    'Avancez jusqu'''#133' la compagnie la plus proche.',
    'Libre : vous pouvez l''acheter. Sinon, lancez les d'#130's et payez au propri'#130'taire 10 fois le r'#130'sultat.',
    'Avancez jusqu'''#133' la gare la plus proche.',
    'Libre : vous pouvez l''acheter. Sinon, payez au propri'#130'taire le double du loyer.',
    'Avancez jusqu'''#133' la gare la plus proche.',
    'Libre : vous pouvez l''acheter. Sinon, payez au propri'#130'taire le double du loyer.',
    'La banque vous verse un dividende.', 'Recevez 50 $.',
    'Vous '#136'tes lib'#130'r'#130' de prison.', 'Gardez cette carte jusqu'''#133' ce qu''elle vous serve.',
    'Un d'#130'tour impr'#130'vu :', 'reculez de trois cases.',
    'Allez directement en prison.', 'Ne passez pas par le D'#130'part ; ne recevez pas 200 $.',
    'Ravalement de vos fa'#135'ades :', 'payez 25 $ par maison et 100 $ par h'#147'tel.',
    'Amende pour exc'#138's de vitesse.', 'Payez 15 $.',
    'Prenez le train '#133' la Gare du Palais.', 'Si vous passez par le D'#130'part, recevez 200 $.',
    'Promenez-vous sur la Terrasse du Ch'#131'teau.', '',
    'Vous pr'#130'sidez le conseil de quartier :', 'versez 50 $ '#133' chaque joueur.',
    'Votre placement immobilier arrive '#133' terme.', 'Recevez 150 $.');
  CfText : Array[0..31] Of String[120] = (
    'Avancez jusqu''au D'#130'part.', 'Recevez 200 $.',
    'Erreur de la banque en votre faveur.', 'Recevez 200 $.',
    'Visite chez le m'#130'decin.', 'Payez 50 $.',
    'Vous vendez quelques actions.', 'Recevez 50 $.',
    'Vous '#136'tes lib'#130'r'#130' de prison.', 'Gardez cette carte jusqu'''#133' ce qu''elle vous serve.',
    'Allez directement en prison.', 'Ne passez pas par le D'#130'part ; ne recevez pas 200 $.',
    'Votre fonds de vacances arrive '#133' '#130'ch'#130'ance.', 'Recevez 100 $.',
    'Remboursement d''imp'#147't sur le revenu.', 'Recevez 20 $.',
    'C''est votre anniversaire !', 'Chaque joueur vous offre 10 $.',
    'Votre assurance-vie vous rapporte un capital.', 'Recevez 100 $.',
    'Frais d''h'#147'pital.', 'Payez 100 $.',
    'Frais de scolarit'#130'.', 'Payez 50 $.',
    'Honoraires de consultation.', 'Recevez 25 $.',
    'Travaux de voirie dans votre rue :', 'payez 40 $ par maison et 115 $ par h'#147'tel.',
    'Deuxi'#138'me prix au concours de jardinage.', 'Recevez 10 $.',
    'Vous h'#130'ritez d''un vieil oncle.', 'Recevez 100 $.');

  { pions }
  PawnName : Array[0..5] Of String[20] = ('Voilier', 'Coeur', #144'toile', 'Feuille d'''#130'rable', 'Couronne',
    'Montgolfi'#138're');
  { pions dessines en 14 x 14 : . vide, k contour, c couleur, l clair, d fonce, w blanc }
  PawnArt : Array[0..83] Of String[14] = (
    { voilier }
    '......k.......', '......kk......', '......kwk.....', '......kwwk....', '.....kkwwwk...', '....klkwwwwk..',
    '...kllkwwwwwk.', '..kcccckkkkkk.', '......k.......', 'kkkkkkkkkkkkkk', 'kllllllllllllk', '.kccccccccddk.',
    '..kcccccddddk.', '...kkkkkkkkk..',
    { coeur }
    '..............', '..kkk....kkk..', '.kcllk..kccck.', 'kcllcckkccccdk', 'kclccccccccddk', 'kcccccccccccdk',
    'kcccccccccccdk', '.kcccccccccdk.', '..kcccccccdk..', '...kcccccdk...', '....kcccdk....', '.....kcdk.....',
    '......kk......', '..............',
    { etoile }
    '......kk......', '......kk......', '.....kllk.....', '.....kllk.....', 'kkkkkkclkkkkkk', 'kllllcccccccdk',
    '.kclcccccccdk.', '..kccccccccdk.', '...kcccccdk...', '..kcccdkccdk..', '..kccdk.kcdk..', '.kcdk....kdk..',
    '.kdk......kk..', '.kk...........',
    { feuille d'erable }
    '......kk......', '.....kclk.....', '..k..kclk..k..', '.kck.kcck.kck.', '.kcckkccckkcck', 'kkccccccccccdk',
    '.kcccccccccdk.', 'kccccccccccddk', '.kkccccccccdk.', '...kccccdkk...', '....kkckkk....', '......kk......',
    '......kk......', '......kk......',
    { couronne }
    '..............', '.k....k.....k.', 'kwk..kwk...kwk', '.k....k.....k.', '.kk..kck...kk.', '.kck.kcck.kck.',
    '.kcckcclckcck.', '.kcccclccccdk.', '.kccccccccddk.', '.kwkwkwkwkwdk.', '.kccccccccddk.', '.kkkkkkkkkkkk.',
    '..............', '..............',
    { montgolfiere }
    '....kkkkkk....', '..kkllcccckk..', '.kllcccccccdk.', '.klccccccccdk.', 'kllcccccccccdk', 'kcccccccccccdk',
    '.kcccccccccdk.', '.kcccccccccdk.', '..kcccccccdk..', '...kk.kk.kk...', '....k.k.k.....', '....kkkkkk....',
    '....kddddk....', '....kkkkkk....');

  { police de 5 points (caracteres 32 a 95) : largeur et dessin (5 lignes de 5 bits) }
  SmW : Array[32..95] Of Byte = (
    2, 1, 3, 5, 3, 3, 4, 1, 2, 2, 3, 3, 1, 3, 1, 3,
    3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 1, 1, 3, 3, 3, 3,
    4, 3, 3, 3, 3, 3, 3, 3, 3, 1, 3, 3, 3, 5, 4, 4,
    3, 4, 3, 3, 3, 3, 3, 5, 3, 3, 3, 2, 3, 2, 3, 3);
  SmB : Array[32..95] Of LongInt = (
    0, 1049633, 165, 11512810, 3344486, 5277829, 10651810, 33,
    2130978, 1116225, 166048, 72768, 1081344, 7168, 1048576, 1083524,
    7509159, 7407714, 7374979, 3278979, 4332709, 3279911, 7511078, 2164871,
    7511207, 3284135, 32800, 1081376, 4260932, 229600, 1118273, 2099331,
    6337830, 5414050, 3312803, 6325286, 3314851, 7375911, 1084455, 6460454,
    5414053, 1082401, 2265220, 5409957, 7373857, 18405233, 9745769, 6595878,
    1084579, 10659110, 5409955, 3278886, 2164807, 7509157, 2266277, 18732593,
    5408933, 2164901, 7374983, 3179555, 4327457, 3213379, 162, 7340032);

  { noms des joueurs de l'ordinateur }
  AiNames : Array[0..7] Of String[16] = ('Gaston', 'Rosalie', 'Edmond', 'Cl'#130'mence', 'Hector', 'Odile',
    'Firmin', 'Ad'#138'le');
  LimName : Array[0..6] Of String[20] = ('Sans limite', '30 minutes', '60 minutes', '90 minutes', '50 tours',
    '100 tours', '200 tours');
  LimKind : Array[0..6] Of LongInt = (0, 1, 1, 1, 2, 2, 2);
  LimVal : Array[0..6] Of LongInt = (0, 30, 60, 90, 50, 100, 200);

Type
  PByte = ^Byte;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  { etat de la partie }
  Owner, Bld, Mort : Array[0..39] Of LongInt;
  NP, Cur, Phase, PhT, Dice1, Dice2, LastRoll, Again, RentMode, Rounds, GameMs, Winner : LongInt;
  PName : Array[0..MaxP - 1] Of String[16];
  PType, PPawn, PCash, PPos, PDisp, PJail, PJailT, PCardH, PCardC, PBroke, PDbl, PRank, PLastTrade : Array[0..MaxP - 1] Of LongInt;
  PRefuse : Array[0..MaxP - 1] Of LongInt;
  HzDeck, CfDeck : Array[0..15] Of LongInt;
  HzPtr, CfPtr, HzHeld, CfHeld, HouseBank, HotelBank, NBroke : LongInt;
  CardDeck, CardNo, MoveLeft, MoveDir, JailAsked, RollReq, EndReq, CardAck, Limit, LimitHit : LongInt;
  { journal }
  LogT : Array[0..299] Of String[100];
  NLog : LongInt;
  { echange }
  TrA, TrB, TrCashA, TrCashB, TrCardA, TrCardB : LongInt;
  TrGive, TrGet : Array[0..39] Of LongInt;
  { interface }
  Fb, BBack : Array[0..BW * BH - 1] Of Byte;
  Pb : Array[0..PW * PH - 1] Of Byte;
  Bmi, BmiP : Array[0..16 + 256 * 4 - 1] Of Byte;
  Pal : Array[0..255] Of LongInt;
  TgtA, TgtW, TgtH : LongInt;
  SelCell, HoverCell, ShowCard, BtnHot, DiceAnim, AnimD1, AnimD2 : LongInt;
  Speed, SoundOn, AutoAll, TestMode, Seed, Modal, MenuUp, MenuStale, AnimOn, Fast : LongInt;
  Msg, LastMsg, PlayerNm : String;
  StartMs, LastMs : LongInt;
  { sons }
  SndBuf : Array[0..47999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..15] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..4095] Of Byte;
  MenuLen, MDepth : LongInt;
  MStk, MCnt : Array[0..7] Of LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..8191] Of Byte;
  LLen : LongInt;
  { GAMERS.DLL }
  GmMod, FnGmStart, FnGmEnd, FnGmAward, FnGmBest, FnGmPlayer, GmId, Reported : LongInt;
  FailBuf : Array[0..127] Of Byte;
  ArgBuf : Array[0..511] Of Byte;
  { nouvelle partie (choix de la boite) }
  NgType, NgPawn : Array[0..MaxP - 1] Of LongInt;
  NgName : Array[0..MaxP - 1] Of String[16];
  NgLimit : LongInt;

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
Function WinCreateDlg(HPar, HOwn, Proc, P, PCr : LongInt) : LongInt; External 'PMWIN';
Function WinProcessDlg(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefDlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinDismissDlg(H, R : LongInt) : LongInt; External 'PMWIN';
Function WinSetDlgItemText(H, Id, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryDlgItemText(H, Id, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSendDlgItemMsg(H, Id, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, F : LongInt) : LongInt; External 'PMWIN';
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

{ montant : 1 500 $ }
Function MStr(V : LongInt) : String;
Begin
  MStr := NStr(V) + ' $';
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

Function S16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= 32768 Then V := V - 65536;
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

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

{ valeur entiere d'une chaine (les espaces et le $ sont ignores) ; -1 si vide ou fausse }
Function NumOf(S : String) : LongInt;
Var K, V, Any : LongInt;
Begin
  V := 0; Any := 0;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      If V < 10000000 Then V := V * 10 + Ord(S[K]) - 48;
      Any := 1;
    End
    Else If (S[K] <> ' ') And (S[K] <> '$') Then
    Begin
      NumOf := -1;
      Exit;
    End;
  End;
  If Any = 0 Then NumOf := -1 Else NumOf := V;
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
    If LLen < SizeOf(LBuf) - 2 Then
    Begin
      LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Var Sv : LongInt;
Begin
  Sv := Modal;
  Modal := 1;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := Sv;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Var Sv : LongInt;
Begin
  Sv := Modal;
  Modal := 1;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := Sv;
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
{ Jeu en ligne : GAMENET.DLL (couche basse : paquets)                   }
{ ==================================================================== }

Const
  NET_DENIED = $83; NET_BYE = $8F; NET_START = $94; NET_PEERLEFT = $93; NET_DATA = $A0; NET_CHAT = $A3;
  NetGameId = 'IMMOPOLI';
  NetMaxPl = 6;
  { demandes de l'hote a un joueur distant (paquet 'A') }
  AK_BUY = 1; AK_BID = 2; AK_RAISE = 3; AK_TRADE = 4; AK_JAIL = 5;
  { actions d'un joueur distant (paquet 'a') }
  AC_ROLL = 1; AC_END = 2; AC_CARD = 3; AC_GIVEUP = 4;
  { reponse quand le joueur interroge est parti }
  NA_GONE = -999;
  { operations de gestion (paquets 'm' et 'R') }
  OP_BUILD = 1; OP_SELL = 2; OP_MORT = 3; OP_LIFT = 4;

Type
  TNetB = Array[0..1023] Of Byte;

Var
  NetMod, NfLobby, NfSend, NfNext, NfInfo, NfResult, NfClose, NfPeer, NfChat, NfPoll : LongInt;
  { NetOn : partie en ligne ; NetHost : ce poste fait autorite ; NetMe : ma
    place dans le salon ; NetHS : place de l'hote }
  NetH, NetOn, NetHost, NetMe, NetHS, NetIn, NetStarted, NetResSent, NetSawStart, NetStopped : LongInt;
  NetBusy, NetLostMsg, NetCfgN : LongInt;
  PNet, PLeft : Array[0..MaxP - 1] Of LongInt;   { place de chaque joueur (-1 : ordinateur ou local) }
  NetNm : Array[0..MaxP - 1] Of String[16];      { noms des places du salon }
  NetCfgSl : Array[0..MaxP - 1] Of LongInt;
  NetOB, NetLast, NetRB : TNetB;                 { paquet a envoyer, dernier etat envoye, paquet lu }
  NetOL, NetLastL, NetLastMs, NetRL, NetRP : LongInt;
  NetRBad : Boolean;
  NetOpN : LongInt;                              { operations de gestion d'un joueur distant }
  NetOpK, NetOpS : Array[0..63] Of LongInt;
  NetSeq, NetWSeq, NetWP, NetGot, NetAns : LongInt;
  NetChatTxt : String;

{ --- ecriture d'un paquet dans NetOB --- }
Procedure NOInit(C : Char);
Begin
  NetOB[0] := Ord(C);
  NetOL := 1;
End;

Procedure NOB(V : LongInt);
Begin
  If NetOL < 1023 Then
  Begin
    NetOB[NetOL] := V And 255;
    Inc(NetOL);
  End;
End;

Procedure NO32(V : LongInt);
Begin
  NOB(V); NOB(V Shr 8); NOB(V Shr 16); NOB(V Shr 24);
End;

Procedure NOStr(S : String);
Var K : LongInt;
Begin
  NOB(Length(S));
  For K := 1 To Length(S) Do NOB(Ord(S[K]));
End;

{ --- lecture du paquet recu (NetRB, NetRL octets) --- }
Procedure NRInit(N : LongInt);
Begin
  NetRL := N; NetRP := 1; NetRBad := False;
End;

Function NRB : LongInt;
Begin
  If NetRP >= NetRL Then
  Begin
    NetRBad := True;
    NRB := 0;
    Exit;
  End;
  NRB := NetRB[NetRP];
  Inc(NetRP);
End;

Function NR32 : LongInt;
Var A, B, C, D : LongInt;
Begin
  A := NRB; B := NRB; C := NRB; D := NRB;
  NR32 := A Or (B Shl 8) Or (C Shl 16) Or (D Shl 24);
End;

Function NRStr : String;
Var N, K : LongInt; S : String;
Begin
  S := '';
  N := NRB;
  For K := 1 To N Do S := S + Chr(NRB);
  NRStr := S;
End;

{ envoi du paquet NetOB a une place (255 : tous les autres) }
Procedure NetSend(Dst : LongInt);
Begin
  If (NetH = 0) Or (NfSend = 0) Or (NetOL <= 0) Then Exit;
  Dummy := DllCall(NfSend, NetH, Dst, LongInt(@NetOB), NetOL);
End;

{ l'hote diffuse une ligne du journal et un son ; un poste invite ne les
  produit pas lui-meme (il les recoit de l'hote) }
Procedure NetLogOut(S : String);
Begin
  NOInit('L'); NOStr(S);
  NetSend(255);
End;

Procedure NetSndOut(N : LongInt);
Begin
  NOInit('S'); NOB(N);
  NetSend(255);
End;

{ ==================================================================== }
{ GAMERS.DLL : statistiques du joueur                                   }
{ ==================================================================== }

Const
  GameName = 'Immopolis';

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
{ Sons (MDM.DLL)                                                        }
{ ==================================================================== }

Const
  SN_DICE = 0; SN_BUY = 1; SN_PAY = 2; SN_CASH = 3; SN_CARD = 4; SN_JAIL = 5; SN_BUILD = 6; SN_BROKE = 7;
  SN_WIN = 8; SN_START = 9; SN_DOUBLE = 10; SN_STEP = 11; SN_CLICK = 12; SN_OVER = 13;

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

{ silence ajoute a la suite du son N }
Procedure AddRest(N, Ms : LongInt);
Var K, Len : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  If SndLen[N] = 0 Then
  Begin
    SndOfs[N] := NSndBuf; SndPri[N] := SndPrio;
  End;
  For K := 0 To Len - 1 Do SndBuf[NSndBuf + K] := 128;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

Procedure MakeSounds;
Var K : LongInt;
Begin
  NSndBuf := 0;
  For K := 0 To 15 Do SndLen[K] := 0;
  { des : trois chocs sur la table }
  SndPrio := 2; AddNoise(SN_DICE, 35, 70, 2); AddRest(SN_DICE, 40); AddNoise(SN_DICE, 30, 60, 2);
  AddRest(SN_DICE, 55); AddNoise(SN_DICE, 25, 45, 3);
  SndPrio := 3; AddTone(SN_BUY, 660, 660, 70, 50); AddTone(SN_BUY, 990, 990, 120, 55);
  SndPrio := 3; AddTone(SN_PAY, 520, 380, 90, 45); AddTone(SN_PAY, 380, 300, 110, 40);
  SndPrio := 2; AddTone(SN_CASH, 1320, 1320, 50, 40); AddTone(SN_CASH, 1760, 1760, 90, 40);
  SndPrio := 2; AddTone(SN_CARD, 880, 1100, 60, 40); AddTone(SN_CARD, 1100, 1320, 80, 40);
  SndPrio := 4; AddTone(SN_JAIL, 300, 300, 120, 60); AddTone(SN_JAIL, 220, 220, 120, 60);
  AddTone(SN_JAIL, 160, 140, 260, 60);
  SndPrio := 2; AddNoise(SN_BUILD, 25, 80, 5); AddRest(SN_BUILD, 50); AddNoise(SN_BUILD, 25, 80, 5);
  SndPrio := 5; AddTone(SN_BROKE, 440, 440, 160, 60); AddTone(SN_BROKE, 370, 370, 160, 60);
  AddTone(SN_BROKE, 311, 311, 160, 60); AddTone(SN_BROKE, 262, 200, 420, 65);
  SndPrio := 5;
  AddTone(SN_WIN, 523, 523, 120, 60); AddTone(SN_WIN, 659, 659, 120, 60); AddTone(SN_WIN, 784, 784, 120, 60);
  AddTone(SN_WIN, 1047, 1047, 360, 70);
  SndPrio := 4; AddTone(SN_START, 392, 392, 90, 50); AddTone(SN_START, 523, 523, 90, 50);
  AddTone(SN_START, 659, 659, 160, 55);
  SndPrio := 3; AddTone(SN_DOUBLE, 784, 784, 60, 45); AddTone(SN_DOUBLE, 784, 784, 60, 45);
  SndPrio := 0; AddTone(SN_STEP, 1500, 1400, 12, 20);
  SndPrio := 1; AddTone(SN_CLICK, 1200, 1200, 15, 30);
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
  { en ligne : l'hote fait entendre ses sons aux autres postes ; un invite
    ne joue que ceux de l'hote (et ses clics) }
  If (NetOn <> 0) And (TestMode = 0) Then
  Begin
    If NetHost <> 0 Then
    Begin
      If (NetIn = 0) And (N <> SN_CLICK) Then NetSndOut(N);
    End
    Else If (NetIn = 0) And (N <> SN_CLICK) Then Exit;
  End;
  If (SoundOn = 0) Or (TestMode <> 0) Or (AutoAll <> 0) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := NowMs;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ==================================================================== }
{ Regles : proprietes, loyers, construction, hypotheques                }
{ ==================================================================== }

Var
  NeedDraw, PanelDirty, TLog, Overdone : LongInt;
  TmpOwn : Array[0..39] Of LongInt;
  AuOut, AuMax : Array[0..MaxP - 1] Of LongInt;

{ fonctions de l'interface appelees par les regles (decisions des humains) }
Function HumanBuy(P, Sq : LongInt) : Boolean; Forward;
Function HumanBid(P, Sq, Bid, Lead : LongInt) : LongInt; Forward;
Procedure HumanRaise(P, Amt, Cred : LongInt); Forward;
Function HumanTradeAnswer(Q : LongInt) : Boolean; Forward;

Function IsHuman(P : LongInt) : Boolean;
Begin
  IsHuman := (PType[P] = PT_HUMAN) And (TestMode = 0) And (AutoAll = 0);
End;

{ en ligne : joueur humain d'un autre poste (ses decisions arrivent par
  le reseau) }
Function IsRemote(P : LongInt) : Boolean;
Begin
  IsRemote := (NetOn <> 0) And (P >= 0) And (P < MaxP) And (PNet[P] >= 0) And (PNet[P] <> NetMe);
End;

{ en ligne : le joueur de ce poste (-1 : aucun) }
Function LocalP : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  If NetOn <> 0 Then
    For K := 0 To NP - 1 Do
      If PNet[K] = NetMe Then R := K;
  LocalP := R;
End;

{ en ligne, sur un poste invite : les regles sont appliquees par l'hote }
Function NetGuest : Boolean;
Begin
  NetGuest := (NetOn <> 0) And (NetHost = 0);
End;

Function IsProp(Sq : LongInt) : Boolean;
Begin
  IsProp := (SqKind[Sq] = SK_LOT) Or (SqKind[Sq] = SK_RAIL) Or (SqKind[Sq] = SK_UTIL);
End;

Function HouseCost(Sq : LongInt) : LongInt;
Begin
  If SqKind[Sq] = SK_LOT Then HouseCost := GrpHouse[SqGrp[Sq]] Else HouseCost := 0;
End;

{ valeur d'hypotheque, frais de levee (+10 %), frais de transfert (10 %) }
Function MortVal(Sq : LongInt) : LongInt;
Begin
  MortVal := SqPrice[Sq] Div 2;
End;

Function UnmortCost(Sq : LongInt) : LongInt;
Begin
  UnmortCost := (MortVal(Sq) * 11 + 9) Div 10;
End;

Function MortFee(Sq : LongInt) : LongInt;
Begin
  MortFee := (MortVal(Sq) + 9) Div 10;
End;

Procedure AddLog(S : String);
Var K : LongInt;
Begin
  { en ligne : le journal est celui de l'hote, diffuse ligne par ligne }
  If NetOn <> 0 Then
  Begin
    If NetHost <> 0 Then
    Begin
      If NetIn = 0 Then NetLogOut(S);
    End
    Else If NetIn = 0 Then Exit;
  End;
  If NLog >= 300 Then
  Begin
    For K := 0 To 248 Do LogT[K] := LogT[K + 50];
    NLog := 250;
  End;
  LogT[NLog] := Copy(S, 1, 100);
  Inc(NLog);
  NeedDraw := 1;
  If TLog <> 0 Then Log('      ' + S);
End;

Function PlayerHas(P, G : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To 39 Do
    If (SqGrp[K] = G) And (Owner[K] = P) Then Inc(N);
  PlayerHas := N;
End;

{ le joueur P possede tout le groupe G }
Function OwnsAll(P, G : LongInt) : Boolean;
Begin
  OwnsAll := (G >= 1) And (PlayerHas(P, G) = GrpSize[G]);
End;

Function GroupBld(G : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To 39 Do
    If (SqGrp[K] = G) And (SqKind[K] = SK_LOT) Then N := N + Bld[K];
  GroupBld := N;
End;

Function GroupMort(G : LongInt) : Boolean;
Var K : LongInt;
Begin
  GroupMort := False;
  For K := 0 To 39 Do
    If (SqGrp[K] = G) And (Mort[K] <> 0) Then GroupMort := True;
End;

Function GroupMin(G : LongInt) : LongInt;
Var K, M : LongInt;
Begin
  M := 9;
  For K := 0 To 39 Do
    If (SqGrp[K] = G) And (SqKind[K] = SK_LOT) And (Bld[K] < M) Then M := Bld[K];
  GroupMin := M;
End;

Function GroupMax(G : LongInt) : LongInt;
Var K, M : LongInt;
Begin
  M := 0;
  For K := 0 To 39 Do
    If (SqGrp[K] = G) And (SqKind[K] = SK_LOT) And (Bld[K] > M) Then M := Bld[K];
  GroupMax := M;
End;

Function CountKind(P, Kd : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To 39 Do
    If (SqKind[K] = Kd) And (Owner[K] = P) Then Inc(N);
  CountKind := N;
End;

{ loyer de la case Sq pour un lancer de Roll (0 si hypothequee ou libre) }
Function RentOf(Sq, Roll : LongInt) : LongInt;
Var O, R : LongInt;
Begin
  RentOf := 0;
  O := Owner[Sq];
  If (O < 0) Or (Mort[Sq] <> 0) Then Exit;
  Case SqKind[Sq] Of
    SK_LOT :
      Begin
        If Bld[Sq] = 0 Then
        Begin
          R := RentT[Sq * 6];
          If OwnsAll(O, SqGrp[Sq]) Then R := R * 2;
        End
        Else R := RentT[Sq * 6 + Bld[Sq]];
      End;
    SK_RAIL : R := RailRent[MaxI(1, CountKind(O, SK_RAIL))];
    SK_UTIL : If CountKind(O, SK_UTIL) >= 2 Then R := 10 * Roll Else R := 4 * Roll;
  Else
    R := 0;
  End;
  RentOf := R;
End;

Procedure CountBuildings(P : LongInt; Var H, Ht : LongInt);
Var K : LongInt;
Begin
  H := 0; Ht := 0;
  For K := 0 To 39 Do
    If Owner[K] = P Then
    Begin
      If Bld[K] = 5 Then Inc(Ht) Else H := H + Bld[K];
    End;
End;

{ fortune : argent, proprietes au prix (hypothequees a moitie), batiments au prix de construction }
Function NetWorth(P : LongInt) : LongInt;
Var K, V : LongInt;
Begin
  V := PCash[P];
  For K := 0 To 39 Do
    If Owner[K] = P Then
    Begin
      If Mort[K] <> 0 Then V := V + MortVal(K) Else V := V + SqPrice[K];
      V := V + Bld[K] * HouseCost(K);
    End;
  NetWorth := V;
End;

{ argent que le joueur peut reunir : batiments a moitie prix, hypotheques }
Function LiquidValue(P : LongInt) : LongInt;
Var K, V : LongInt;
Begin
  V := PCash[P];
  For K := 0 To 39 Do
    If Owner[K] = P Then
    Begin
      V := V + Bld[K] * (HouseCost(K) Div 2);
      If Mort[K] = 0 Then V := V + MortVal(K);
    End;
  LiquidValue := V;
End;

Function ActiveCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NP - 1 Do
    If PBroke[K] = 0 Then Inc(N);
  ActiveCount := N;
End;

{ construction d'une maison (ou de l'hotel) : groupe complet sans hypotheque,
  construction egale, stock de la banque, argent }
Function BuildWhy(P, Sq : LongInt) : LongInt;
Var G : LongInt;
Begin
  BuildWhy := 0;
  If (Owner[Sq] <> P) Or (SqKind[Sq] <> SK_LOT) Then BuildWhy := 1
  Else
  Begin
    G := SqGrp[Sq];
    If Not OwnsAll(P, G) Then BuildWhy := 2
    Else If GroupMort(G) Then BuildWhy := 3
    Else If Bld[Sq] >= 5 Then BuildWhy := 4
    Else If Bld[Sq] > GroupMin(G) Then BuildWhy := 5
    Else If (Bld[Sq] = 4) And (HotelBank <= 0) Then BuildWhy := 6
    Else If (Bld[Sq] < 4) And (HouseBank <= 0) Then BuildWhy := 7
    Else If PCash[P] < HouseCost(Sq) Then BuildWhy := 8;
  End;
End;

Function CanBuild(P, Sq : LongInt) : Boolean;
Begin
  CanBuild := BuildWhy(P, Sq) = 0;
End;

Function BuildWhyText(W : LongInt) : String;
Begin
  Case W Of
    1 : BuildWhyText := 'On ne construit que sur ses propres terrains.';
    2 : BuildWhyText := 'Il faut poss'#130'der tout le groupe de couleur.';
    3 : BuildWhyText := 'Un terrain du groupe est hypoth'#130'qu'#130'.';
    4 : BuildWhyText := 'Ce terrain a d'#130'j'#133' son h'#147'tel.';
    5 : BuildWhyText := 'Construction '#130'gale : b'#131'tissez d''abord les autres terrains du groupe.';
    6 : BuildWhyText := 'La banque n''a plus d''h'#147'tel.';
    7 : BuildWhyText := 'La banque n''a plus de maison.';
    8 : BuildWhyText := 'Pas assez d''argent.';
  Else
    BuildWhyText := '';
  End;
End;

Procedure DoBuild(P, Sq : LongInt);
Begin
  If Not CanBuild(P, Sq) Then Exit;
  PCash[P] := PCash[P] - HouseCost(Sq);
  If Bld[Sq] = 4 Then
  Begin
    Dec(HotelBank);
    HouseBank := HouseBank + 4;
    Bld[Sq] := 5;
  End
  Else
  Begin
    Dec(HouseBank);
    Inc(Bld[Sq]);
  End;
  NeedDraw := 1;
End;

{ vente d'un batiment : de facon egale (depuis le terrain le plus bati) }
Function CanSell(P, Sq : LongInt) : Boolean;
Begin
  CanSell := (Owner[Sq] = P) And (SqKind[Sq] = SK_LOT) And (Bld[Sq] > 0) And (Bld[Sq] >= GroupMax(SqGrp[Sq]));
End;

Procedure DoSell(P, Sq : LongInt);
Begin
  If Not CanSell(P, Sq) Then Exit;
  If Bld[Sq] = 5 Then
  Begin
    Inc(HotelBank);
    If HouseBank >= 4 Then
    Begin
      HouseBank := HouseBank - 4;
      Bld[Sq] := 4;
      PCash[P] := PCash[P] + HouseCost(Sq) Div 2;
    End
    Else
    Begin
      { pas assez de maisons a la banque : l'hotel est vendu avec ses quatre maisons }
      Bld[Sq] := 0;
      PCash[P] := PCash[P] + 5 * (HouseCost(Sq) Div 2);
    End;
  End
  Else
  Begin
    Inc(HouseBank);
    Dec(Bld[Sq]);
    PCash[P] := PCash[P] + HouseCost(Sq) Div 2;
  End;
  NeedDraw := 1;
End;

Function CanMortgage(P, Sq : LongInt) : Boolean;
Begin
  CanMortgage := (Owner[Sq] = P) And IsProp(Sq) And (Mort[Sq] = 0) And
                 ((SqKind[Sq] <> SK_LOT) Or (GroupBld(SqGrp[Sq]) = 0));
End;

Procedure DoMortgage(P, Sq : LongInt);
Begin
  If Not CanMortgage(P, Sq) Then Exit;
  Mort[Sq] := 1;
  PCash[P] := PCash[P] + MortVal(Sq);
  NeedDraw := 1;
End;

Function CanUnmort(P, Sq : LongInt) : Boolean;
Begin
  CanUnmort := (Owner[Sq] = P) And (Mort[Sq] <> 0) And (PCash[P] >= UnmortCost(Sq));
End;

Procedure DoUnmort(P, Sq : LongInt);
Begin
  If Not CanUnmort(P, Sq) Then Exit;
  Mort[Sq] := 0;
  PCash[P] := PCash[P] - UnmortCost(Sq);
  NeedDraw := 1;
End;

{ une operation de gestion (boite Constructions / Hypotheques, ou recue
  d'un joueur distant) : verifiee, appliquee, notee au journal. Sur un
  poste invite, elle est aussi retenue (NetOp*) pour etre envoyee a
  l'hote, qui la refait sur la partie de reference. }
Function ManageOp(P, Op, Sq : LongInt) : Boolean;
Var Ok : Boolean;
Begin
  ManageOp := False;
  If (P < 0) Or (P >= NP) Or (Sq < 0) Or (Sq > 39) Then Exit;
  Ok := False;
  Case Op Of
    OP_BUILD :
      If CanBuild(P, Sq) Then
      Begin
        DoBuild(P, Sq);
        If Bld[Sq] = 5 Then AddLog(PName[P] + ' construit un h'#147'tel : ' + SqName[Sq] + '.')
        Else AddLog(PName[P] + ' construit une maison : ' + SqName[Sq] + '.');
        PlaySnd(SN_BUILD);
        Ok := True;
      End;
    OP_SELL :
      If CanSell(P, Sq) Then
      Begin
        DoSell(P, Sq);
        AddLog(PName[P] + ' vend un b'#131'timent : ' + SqName[Sq] + '.');
        PlaySnd(SN_CASH);
        Ok := True;
      End;
    OP_MORT :
      If CanMortgage(P, Sq) Then
      Begin
        DoMortgage(P, Sq);
        AddLog(PName[P] + ' hypoth'#138'que ' + SqName[Sq] + ' (+' + MStr(MortVal(Sq)) + ').');
        PlaySnd(SN_CASH);
        Ok := True;
      End;
    OP_LIFT :
      If CanUnmort(P, Sq) Then
      Begin
        DoUnmort(P, Sq);
        AddLog(PName[P] + ' l'#138've l''hypoth'#138'que de ' + SqName[Sq] + '.');
        PlaySnd(SN_PAY);
        Ok := True;
      End;
  End;
  If Ok And NetGuest And (NetOpN < 64) Then
  Begin
    NetOpK[NetOpN] := Op; NetOpS[NetOpN] := Sq;
    Inc(NetOpN);
  End;
  If Ok Then PanelDirty := 1;
  ManageOp := Ok;
End;

{ ==================================================================== }
{ Cartes                                                                }
{ ==================================================================== }

Procedure ShuffleDecks;
Var K, J, T : LongInt;
Begin
  For K := 0 To 15 Do
  Begin
    HzDeck[K] := K; CfDeck[K] := K;
  End;
  For K := 15 DownTo 1 Do
  Begin
    J := Rnd(K + 1);
    T := HzDeck[K]; HzDeck[K] := HzDeck[J]; HzDeck[J] := T;
    J := Rnd(K + 1);
    T := CfDeck[K]; CfDeck[K] := CfDeck[J]; CfDeck[J] := T;
  End;
  HzPtr := 0; CfPtr := 0; HzHeld := 0; CfHeld := 0;
End;

{ tirer une carte (Deck 0 = Hasard, 1 = Coffre commun) ; la carte de
  sortie de prison gardee par un joueur n'est pas dans le paquet }
Function DrawCard(Deck : LongInt) : LongInt;
Var C, N : LongInt;
Begin
  N := 0;
  Repeat
    If Deck = 0 Then
    Begin
      C := HzDeck[HzPtr]; HzPtr := (HzPtr + 1) Mod 16;
      If (HzEff[C] = E_JAILFREE) And (HzHeld <> 0) Then C := -1;
    End
    Else
    Begin
      C := CfDeck[CfPtr]; CfPtr := (CfPtr + 1) Mod 16;
      If (CfEff[C] = E_JAILFREE) And (CfHeld <> 0) Then C := -1;
    End;
    Inc(N);
  Until (C >= 0) Or (N > 20);
  If C < 0 Then C := 0;
  DrawCard := C;
End;

Function CardEff(Deck, C : LongInt) : LongInt;
Begin
  If Deck = 0 Then CardEff := HzEff[C] Else CardEff := CfEff[C];
End;

Function CardPar(Deck, C : LongInt) : LongInt;
Begin
  If Deck = 0 Then CardPar := HzPar[C] Else CardPar := CfPar[C];
End;

Function CardPar2(Deck, C : LongInt) : LongInt;
Begin
  If Deck = 0 Then CardPar2 := HzPar2[C] Else CardPar2 := CfPar2[C];
End;

Function CardText(Deck, C, Part : LongInt) : String;
Begin
  If Deck = 0 Then CardText := HzText[C * 2 + Part] Else CardText := CfText[C * 2 + Part];
End;

Function DeckName(Deck : LongInt) : String;
Begin
  If Deck = 0 Then DeckName := 'Hasard' Else DeckName := 'Coffre commun';
End;

Function JailCards(P : LongInt) : LongInt;
Begin
  JailCards := PCardH[P] + PCardC[P];
End;

Procedure UseJailCard(P : LongInt);
Begin
  If PCardH[P] > 0 Then
  Begin
    PCardH[P] := 0; HzHeld := 0;
  End
  Else If PCardC[P] > 0 Then
  Begin
    PCardC[P] := 0; CfHeld := 0;
  End;
  PJail[P] := 0; PJailT[P] := 0;
  AddLog(PName[P] + ' utilise sa carte et sort de prison.');
End;

{ ==================================================================== }
{ Ordinateur : valeurs, decisions                                       }
{ ==================================================================== }

Function Level(P : LongInt) : LongInt;
Begin
  If PType[P] = PT_HUMAN Then Level := PT_NORMAL Else Level := PType[P];
End;

Function UnownedCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To 39 Do
    If IsProp(K) And (Owner[K] < 0) Then Inc(N);
  UnownedCount := N;
End;

{ valeur d'une propriete pour P (groupe a completer, a bloquer) }
Function AiValue(P, Sq : LongInt) : LongInt;
Var V, G, N, Q : LongInt;
Begin
  V := SqPrice[Sq];
  G := SqGrp[Sq];
  Case SqKind[Sq] Of
    SK_LOT :
      Begin
        N := PlayerHas(P, G);
        If Owner[Sq] = P Then Dec(N);
        If N = GrpSize[G] - 1 Then V := V * 2
        Else If N >= 1 Then V := V * 13 Div 10
        Else
          For Q := 0 To NP - 1 Do
            If (Q <> P) And (PBroke[Q] = 0) And (PlayerHas(Q, G) = GrpSize[G] - 1) Then V := SqPrice[Sq] * 15 Div 10;
      End;
    SK_RAIL : V := V * (10 + 2 * CountKind(P, SK_RAIL)) Div 10;
    SK_UTIL : If CountKind(P, SK_UTIL) >= 1 Then V := V * 13 Div 10 Else V := V * 9 Div 10;
  End;
  AiValue := V;
End;

{ loyer le plus dangereux des adversaires (lancer de 7) }
Function MaxThreat(P : LongInt) : LongInt;
Var K, M, R : LongInt;
Begin
  M := 0;
  For K := 0 To 39 Do
    If (Owner[K] >= 0) And (Owner[K] <> P) Then
    Begin
      R := RentOf(K, 7);
      If R > M Then M := R;
    End;
  MaxThreat := M;
End;

Function AiReserve(P : LongInt) : LongInt;
Var R : LongInt;
Begin
  Case Level(P) Of
    PT_EASY : R := 50;
    PT_NORMAL :
      If UnownedCount > 0 Then R := 150 Else R := 200;
  Else
    Begin
      R := MaxThreat(P) Div 2 + 60;
      If R < 100 Then R := 100;
      If R > 450 Then R := 450;
    End;
  End;
  AiReserve := R;
End;

Function AiWantBuy(P, Sq : LongInt) : Boolean;
Var Pr, C, V : LongInt;
Begin
  Pr := SqPrice[Sq]; C := PCash[P];
  V := AiValue(P, Sq);
  If C < Pr Then
  Begin
    AiWantBuy := False;
    Exit;
  End;
  Case Level(P) Of
    PT_EASY : AiWantBuy := Rnd(10) < 8;
    PT_NORMAL : AiWantBuy := (C - Pr >= AiReserve(P)) Or (V >= Pr * 2);
  Else
    AiWantBuy := (C - Pr >= AiReserve(P) Div 2) Or (V >= Pr * 14 Div 10);
  End;
End;

Function AiMaxBid(P, Sq : LongInt) : LongInt;
Var V, Lim : LongInt;
Begin
  V := AiValue(P, Sq);
  Case Level(P) Of
    PT_EASY :
      Begin
        V := SqPrice[Sq] * 7 Div 10 + Rnd(SqPrice[Sq] Div 5 + 1);
        Lim := PCash[P] - 50;
      End;
    PT_NORMAL : Lim := PCash[P] - 80;
  Else
    Begin
      V := V * 11 Div 10;
      Lim := PCash[P] - AiReserve(P) Div 3;
    End;
  End;
  If V > Lim Then V := Lim;
  If V < 0 Then V := 0;
  AiMaxBid := V;
End;

{ reunir de l'argent : vendre les batiments, puis hypothequer }
Procedure AiRaise(P, Need : LongInt);
Var K, Best, BV, V, N : LongInt;
Begin
  N := 0;
  While (PCash[P] < Need) And (N < 200) Do
  Begin
    Inc(N);
    Best := -1; BV := 0;
    { vendre : terrain le plus bati du groupe le moins cher }
    For K := 0 To 39 Do
      If CanSell(P, K) Then
      Begin
        V := 10000 - SqPrice[K] * 10 + Bld[K];
        If (Best < 0) Or (V > BV) Then
        Begin
          Best := K; BV := V;
        End;
      End;
    If Best >= 0 Then
    Begin
      DoSell(P, Best);
      Continue;
    End;
    { hypothequer : d'abord ce qui ne fait pas partie d'un groupe complet, le moins cher }
    For K := 0 To 39 Do
      If CanMortgage(P, K) Then
      Begin
        V := 10000 - SqPrice[K];
        If (SqKind[K] = SK_LOT) And OwnsAll(P, SqGrp[K]) Then V := V - 5000;
        If SqKind[K] = SK_UTIL Then V := V + 300;
        If (Best < 0) Or (V > BV) Then
        Begin
          Best := K; BV := V;
        End;
      End;
    If Best >= 0 Then DoMortgage(P, Best) Else Break;
  End;
End;

Procedure RaiseCash(P, Amt, Cred : LongInt);
Begin
  If IsHuman(P) Then HumanRaise(P, Amt, Cred) Else AiRaise(P, Amt);
End;

{ ==================================================================== }
{ Paiements, faillite, encheres                                         }
{ ==================================================================== }

Procedure GameOver(W : LongInt);
Begin
  Phase := PH_OVER; PhT := 0;
  Winner := W;
  If W >= 0 Then AddLog(PName[W] + ' gagne la partie avec ' + MStr(NetWorth(W)) + ' de fortune.');
  NeedDraw := 1; PanelDirty := 1;
End;

Procedure CheckOver;
Var K : LongInt;
Begin
  If (Phase = PH_OVER) Or (ActiveCount > 1) Then Exit;
  For K := 0 To NP - 1 Do
    If PBroke[K] = 0 Then GameOver(K);
End;

Procedure Auction(Sq : LongInt); Forward;

Procedure GoBankrupt(P, Cred : LongInt);
Var K, N : LongInt; List : Array[0..39] Of LongInt;
Begin
  If PBroke[P] <> 0 Then Exit;
  { les batiments retournent a la banque a moitie prix }
  For K := 0 To 39 Do
    If (Owner[K] = P) And (Bld[K] > 0) Then
    Begin
      If Bld[K] = 5 Then Inc(HotelBank) Else HouseBank := HouseBank + Bld[K];
      PCash[P] := PCash[P] + Bld[K] * (HouseCost(K) Div 2);
      Bld[K] := 0;
    End;
  N := 0;
  If Cred >= 0 Then
  Begin
    AddLog(PName[P] + ' fait faillite envers ' + PName[Cred] + ', qui re'#135'oit tous ses biens.');
    PCash[Cred] := PCash[Cred] + PCash[P];
    For K := 0 To 39 Do
      If Owner[K] = P Then
      Begin
        Owner[K] := Cred;
        If (Mort[K] <> 0) And (PCash[Cred] >= MortFee(K)) Then PCash[Cred] := PCash[Cred] - MortFee(K);
      End;
    PCardH[Cred] := PCardH[Cred] + PCardH[P]; PCardC[Cred] := PCardC[Cred] + PCardC[P];
  End
  Else
  Begin
    AddLog(PName[P] + ' fait faillite envers la banque : ses propri'#130't'#130's sont mises aux ench'#138'res.');
    For K := 0 To 39 Do
      If Owner[K] = P Then
      Begin
        Owner[K] := -1; Mort[K] := 0;
        List[N] := K; Inc(N);
      End;
    If PCardH[P] > 0 Then HzHeld := 0;
    If PCardC[P] > 0 Then CfHeld := 0;
  End;
  PCardH[P] := 0; PCardC[P] := 0;
  PCash[P] := 0; PBroke[P] := 1; PJail[P] := 0;
  Inc(NBroke);
  PRank[P] := NP - NBroke + 1;
  PlaySnd(SN_BROKE);
  NeedDraw := 1; PanelDirty := 1;
  If ActiveCount > 1 Then
    For K := 0 To N - 1 Do Auction(List[K]);
  CheckOver;
End;

{ payer Amt a Cred (-1 : la banque) ; False si faillite }
Function PayTo(P, Amt, Cred : LongInt) : Boolean;
Begin
  PayTo := True;
  If (Amt <= 0) Or (PBroke[P] <> 0) Then Exit;
  If PCash[P] < Amt Then RaiseCash(P, Amt, Cred);
  If PCash[P] < Amt Then
  Begin
    GoBankrupt(P, Cred);
    PayTo := False;
    Exit;
  End;
  PCash[P] := PCash[P] - Amt;
  If Cred >= 0 Then PCash[Cred] := PCash[Cred] + Amt;
  PanelDirty := 1;
End;

Procedure Credit(P, Amt : LongInt);
Begin
  PCash[P] := PCash[P] + Amt;
  PanelDirty := 1;
End;

{ enchere : les ordinateurs encherissent par procuration (chacun jusqu'a
  son maximum ; le meilleur paie le second maximum plus 10 $) ; chaque
  humain repond par une boite de dialogue, et les ordinateurs repondent
  a chaque offre d'un humain }
Procedure Auction(Sq : LongInt);
Var K, Bid, Lead, M1, A1, M2, Nb, Loops, V : LongInt; Raised : Boolean;
Begin
  If (Owner[Sq] >= 0) Or (ActiveCount < 1) Then Exit;
  For K := 0 To MaxP - 1 Do
  Begin
    AuOut[K] := 1; AuMax[K] := 0;
  End;
  For K := 0 To NP - 1 Do
    If PBroke[K] = 0 Then
    Begin
      AuOut[K] := 0;
      If Not IsHuman(K) Then AuMax[K] := AiMaxBid(K, Sq);
    End;
  Bid := 0; Lead := -1; Loops := 0;
  Repeat
    Inc(Loops);
    { les ordinateurs entre eux (le meneur ordinateur compris) }
    M1 := -1; A1 := -1; M2 := -1;
    For K := 0 To NP - 1 Do
      If (AuOut[K] = 0) And Not IsHuman(K) Then
      Begin
        If (K <> Lead) And (AuMax[K] < MaxI(10, Bid + 10)) Then AuOut[K] := 1
        Else If AuMax[K] > M1 Then
        Begin
          M2 := M1; M1 := AuMax[K]; A1 := K;
        End
        Else If AuMax[K] > M2 Then M2 := AuMax[K];
      End;
    If A1 >= 0 Then
    Begin
      If (Lead >= 0) And IsHuman(Lead) Then
      Begin
        V := Bid + 10;
        If M2 + 10 > V Then V := MinI(M1, M2 + 10);
        If V < Bid + 10 Then V := Bid + 10;
      End
      Else
      Begin
        If M2 >= 0 Then V := MinI(M1, M2 + 10) Else V := Bid;
        If V < Bid Then V := Bid;
        If V < 10 Then V := 10;
      End;
      If V <= M1 Then
      Begin
        Bid := V; Lead := A1;
      End;
      For K := 0 To NP - 1 Do
        If (AuOut[K] = 0) And Not IsHuman(K) And (K <> Lead) Then AuOut[K] := 1;
    End;
    { les humains }
    Raised := False;
    For K := 0 To NP - 1 Do
      If (AuOut[K] = 0) And IsHuman(K) And (K <> Lead) And Not Raised Then
      Begin
        Nb := HumanBid(K, Sq, Bid, Lead);
        If (Nb > Bid) And (Nb <= PCash[K]) And (Nb >= 10) Then
        Begin
          Bid := Nb; Lead := K; Raised := True;
          { les ordinateurs qui peuvent encore surencherir reviennent }
          For V := 0 To NP - 1 Do
            If (PBroke[V] = 0) And Not IsHuman(V) And (AuMax[V] >= Bid + 10) Then AuOut[V] := 0;
        End
        Else AuOut[K] := 1;
      End;
  Until (Not Raised) Or (Loops > 400);
  If (Lead >= 0) And (Bid > 0) And (PCash[Lead] >= Bid) Then
  Begin
    PCash[Lead] := PCash[Lead] - Bid;
    Owner[Sq] := Lead;
    AddLog(PName[Lead] + ' remporte l''ench'#138're : ' + SqName[Sq] + ' pour ' + MStr(Bid) + '.');
    PlaySnd(SN_BUY);
  End
  Else AddLog('Aucune offre : ' + SqName[Sq] + ' reste '#133' la banque.');
  NeedDraw := 1; PanelDirty := 1;
End;

{ ==================================================================== }
{ Echanges                                                              }
{ ==================================================================== }

Procedure TradeClear;
Var K : LongInt;
Begin
  For K := 0 To 39 Do
  Begin
    TrGive[K] := 0; TrGet[K] := 0;
  End;
  TrCashA := 0; TrCashB := 0; TrCardA := 0; TrCardB := 0;
End;

{ une propriete peut-elle etre echangee (aucun batiment dans son groupe) }
Function Tradable(Sq : LongInt) : Boolean;
Begin
  Tradable := IsProp(Sq) And ((SqKind[Sq] <> SK_LOT) Or (GroupBld(SqGrp[Sq]) = 0));
End;

{ frais d'hypotheque (10 %) que paiera X pour ce qu'il recoit }
Function TradeFees(X : LongInt) : LongInt;
Var K, F : LongInt;
Begin
  F := 0;
  For K := 0 To 39 Do
    If Mort[K] <> 0 Then
    Begin
      If (X = TrB) And (TrGive[K] <> 0) Then F := F + MortFee(K);
      If (X = TrA) And (TrGet[K] <> 0) Then F := F + MortFee(K);
    End;
  TradeFees := F;
End;

{ verification de l'echange : '' si valable }
Function TradeCheck : String;
Var K, N : LongInt;
Begin
  TradeCheck := '';
  N := 0;
  For K := 0 To 39 Do
  Begin
    If TrGive[K] <> 0 Then
    Begin
      Inc(N);
      If (Owner[K] <> TrA) Or Not Tradable(K) Then
      Begin
        TradeCheck := SqName[K] + ' ne peut pas '#136'tre '#130'chang'#130'e (b'#131'timents dans le groupe).';
        Exit;
      End;
    End;
    If TrGet[K] <> 0 Then
    Begin
      Inc(N);
      If (Owner[K] <> TrB) Or Not Tradable(K) Then
      Begin
        TradeCheck := SqName[K] + ' ne peut pas '#136'tre '#130'chang'#130'e (b'#131'timents dans le groupe).';
        Exit;
      End;
    End;
  End;
  If (N = 0) And (TrCashA = 0) And (TrCashB = 0) And (TrCardA = 0) And (TrCardB = 0) Then
  Begin
    TradeCheck := 'L'''#130'change est vide.';
    Exit;
  End;
  If (TrCashA < 0) Or (TrCashB < 0) Then TradeCheck := 'Montant incorrect.'
  Else If TrCashA + TradeFees(TrA) > PCash[TrA] + TrCashB Then
    TradeCheck := PName[TrA] + ' n''a pas assez d''argent (frais d''hypoth'#138'que compris).'
  Else If TrCashB + TradeFees(TrB) > PCash[TrB] + TrCashA Then
    TradeCheck := PName[TrB] + ' n''a pas assez d''argent (frais d''hypoth'#138'que compris).'
  Else If TrCardA > JailCards(TrA) Then TradeCheck := PName[TrA] + ' n''a pas cette carte de sortie de prison.'
  Else If TrCardB > JailCards(TrB) Then TradeCheck := PName[TrB] + ' n''a pas cette carte de sortie de prison.';
End;

Function TradeText : String;
Var K : LongInt; A, B : String;
Begin
  A := ''; B := '';
  For K := 0 To 39 Do
  Begin
    If TrGive[K] <> 0 Then
    Begin
      If A <> '' Then A := A + ', ';
      A := A + SqName[K];
    End;
    If TrGet[K] <> 0 Then
    Begin
      If B <> '' Then B := B + ', ';
      B := B + SqName[K];
    End;
  End;
  If TrCashA > 0 Then
  Begin
    If A <> '' Then A := A + ', ';
    A := A + MStr(TrCashA);
  End;
  If TrCardA > 0 Then
  Begin
    If A <> '' Then A := A + ', ';
    A := A + 'carte de sortie';
  End;
  If TrCashB > 0 Then
  Begin
    If B <> '' Then B := B + ', ';
    B := B + MStr(TrCashB);
  End;
  If TrCardB > 0 Then
  Begin
    If B <> '' Then B := B + ', ';
    B := B + 'carte de sortie';
  End;
  If A = '' Then A := 'rien';
  If B = '' Then B := 'rien';
  TradeText := Copy(PName[TrA] + ' donne ' + A + ' ; ' + PName[TrB] + ' donne ' + B + '.', 1, 255);
End;

Procedure MoveCards(X, Y, N : LongInt);
Begin
  While (N > 0) And (JailCards(X) > 0) Do
  Begin
    If PCardH[X] > 0 Then
    Begin
      Dec(PCardH[X]); Inc(PCardH[Y]);
    End
    Else
    Begin
      Dec(PCardC[X]); Inc(PCardC[Y]);
    End;
    Dec(N);
  End;
End;

Procedure TradeExecute;
Var K : LongInt;
Begin
  AddLog('Echange : ' + TradeText);
  PCash[TrA] := PCash[TrA] - TrCashA + TrCashB;
  PCash[TrB] := PCash[TrB] - TrCashB + TrCashA;
  For K := 0 To 39 Do
  Begin
    If TrGive[K] <> 0 Then
    Begin
      Owner[K] := TrB;
      If Mort[K] <> 0 Then PCash[TrB] := PCash[TrB] - MortFee(K);
    End;
    If TrGet[K] <> 0 Then
    Begin
      Owner[K] := TrA;
      If Mort[K] <> 0 Then PCash[TrA] := PCash[TrA] - MortFee(K);
    End;
  End;
  MoveCards(TrA, TrB, TrCardA);
  MoveCards(TrB, TrA, TrCardB);
  NeedDraw := 1; PanelDirty := 1;
  PlaySnd(SN_BUY);
End;

{ valeur des groupes complets de P (proprietes de TmpOwn si UseTmp) }
Function MonoValue(P, UseTmp : LongInt) : LongInt;
Var G, K, N, V, S : LongInt;
Begin
  V := 0;
  For G := 1 To 8 Do
  Begin
    N := 0; S := 0;
    For K := 0 To 39 Do
      If SqGrp[K] = G Then
      Begin
        S := S + SqPrice[K];
        If ((UseTmp <> 0) And (TmpOwn[K] = P)) Or ((UseTmp = 0) And (Owner[K] = P)) Then Inc(N);
      End;
    If N = GrpSize[G] Then V := V + S + GrpHouse[G] * 4;
  End;
  MonoValue := V;
End;

{ avancement de la partie : l'ordinateur devient plus conciliant avec
  le temps, pour qu'une partie bloquee (groupes partages) se denoue }
Function LateLevel : LongInt;
Begin
  LateLevel := MinI(Rounds Div 25, 4);
End;

{ valeur de l'echange pour X (TrA ou TrB) selon son niveau }
Function TradeValue(X : LongInt) : LongInt;
Var K, V, O, Dx, Do_, Kx, Ko : LongInt;
Begin
  If X = TrA Then O := TrB Else O := TrA;
  V := 0;
  If X = TrB Then V := TrCashA - TrCashB + 60 * (TrCardA - TrCardB)
  Else V := TrCashB - TrCashA + 60 * (TrCardB - TrCardA);
  For K := 0 To 39 Do
  Begin
    TmpOwn[K] := Owner[K];
    If (TrGive[K] <> 0) Or (TrGet[K] <> 0) Then
    Begin
      If Mort[K] <> 0 Then Dx := MortVal(K) - MortFee(K) Else Dx := SqPrice[K];
      If ((X = TrB) And (TrGive[K] <> 0)) Or ((X = TrA) And (TrGet[K] <> 0)) Then V := V + Dx
      Else
      Begin
        V := V - Dx;
        { ceder un terrain d'un groupe presque complet coute plus cher }
        If (SqKind[K] = SK_LOT) And (PlayerHas(X, SqGrp[K]) = GrpSize[SqGrp[K]] - 1) Then V := V - SqPrice[K];
      End;
      If TrGive[K] <> 0 Then TmpOwn[K] := TrB Else TmpOwn[K] := TrA;
    End;
  End;
  Dx := MonoValue(X, 1) - MonoValue(X, 0);
  Do_ := MonoValue(O, 1) - MonoValue(O, 0);
  Case Level(X) Of
    PT_EASY : Begin Kx := 10; Ko := 4; End;
    PT_NORMAL : Begin Kx := 10; Ko := 13; End;
  Else
    Begin Kx := 12; Ko := 18; End;
  End;
  Ko := MaxI(Ko - 3 * LateLevel, 4);
  TradeValue := V + Dx * Kx Div 10 - Do_ * Ko Div 10;
End;

Function AiTradeAccept(X : LongInt) : Boolean;
Var V, Thr : LongInt;
Begin
  V := TradeValue(X);
  Case Level(X) Of
    PT_EASY : Thr := -20;
    PT_NORMAL : Thr := 30;
  Else
    Thr := 80;
  End;
  Thr := Thr - 25 * LateLevel;
  AiTradeAccept := (TradeCheck = '') And (V >= Thr);
End;

{ proposer l'echange prepare (TrA = P, TrB = Q) ; True si une proposition a ete faite }
Function AiPropose(P, Q, Key : LongInt) : Boolean;
Var Ok : Boolean;
Begin
  AiPropose := False;
  If TradeCheck <> '' Then Exit;
  If (PRefuse[P] = Key) And (Rounds - PLastTrade[P] < 10) Then Exit;
  AiPropose := True;
  PLastTrade[P] := Rounds;
  If IsHuman(Q) Then Ok := HumanTradeAnswer(Q) Else Ok := AiTradeAccept(Q);
  If Ok Then TradeExecute
  Else
  Begin
    PRefuse[P] := Key;
    AddLog(PName[Q] + ' refuse un '#130'change propos'#130' par ' + PName[P] + '.');
  End;
End;

{ l'ordinateur P cherche un echange qui lui complete un groupe (ou, en fin
  de partie, qui rassemble un groupe partage) }
Procedure AiTryTrade(P : LongInt);
Var G, G2, K, Q, Q2, Have, Offer, Key, SGet, SGive, Mul, Late : LongInt; Multi, Bank, Ok2 : Boolean;
Begin
  If PBroke[P] <> 0 Then Exit;
  Late := LateLevel;
  If (Level(P) = PT_EASY) And (Late < 2) Then Exit;
  For G := 1 To 8 Do
  Begin
    Have := PlayerHas(P, G);
    If (Have = 0) Or (Have = GrpSize[G]) Then Continue;
    Q := -1; Multi := False; Bank := False;
    For K := 0 To 39 Do
      If (SqGrp[K] = G) And (Owner[K] <> P) Then
      Begin
        If Owner[K] < 0 Then Bank := True
        Else If Q < 0 Then Q := Owner[K]
        Else If Owner[K] <> Q Then Multi := True;
      End;
    If Bank Or (Q < 0) Then Continue;
    If PBroke[Q] <> 0 Then Continue;
    TrA := P;
    TradeClear;
    If Not Multi Then
    Begin
      If (Have < GrpSize[G] - 1) And (Late = 0) Then Continue;
      TrB := Q;
      Ok2 := True;
      SGet := 0;
      For K := 0 To 39 Do
        If (SqGrp[K] = G) And (Owner[K] = Q) Then
        Begin
          If Not Tradable(K) Then Ok2 := False;
          TrGet[K] := 1; SGet := SGet + SqPrice[K];
        End;
      If Not Ok2 Then Continue;
      { echange de terrains : Q completerait aussi un groupe avec ceux de P }
      SGive := 0;
      For G2 := 1 To 8 Do
        If (G2 <> G) And (SGive = 0) And (PlayerHas(Q, G2) > 0) And (PlayerHas(Q, G2) < GrpSize[G2]) Then
        Begin
          Ok2 := True;
          For K := 0 To 39 Do
            If (SqGrp[K] = G2) And (Owner[K] <> Q) And ((Owner[K] <> P) Or Not Tradable(K)) Then Ok2 := False;
          If Ok2 Then
            For K := 0 To 39 Do
              If (SqGrp[K] = G2) And (Owner[K] = P) Then
              Begin
                TrGive[K] := 1; SGive := SGive + SqPrice[K];
              End;
        End;
      If SGive > 0 Then
      Begin
        If SGet > SGive Then TrCashA := SGet - SGive + 20;
        If TrCashA > PCash[P] - 100 Then TrCashA := MaxI(0, PCash[P] - 100);
      End
      Else
      Begin
        Mul := 15 + 2 * Late;
        If Level(P) = PT_HARD Then Mul := Mul + 2;
        Offer := (SGet * Mul Div 10 + 9) Div 10 * 10;
        If PCash[P] - Offer < 150 Then Continue;
        TrCashA := Offer;
      End;
    End
    Else
    Begin
      { groupe partage entre plusieurs joueurs : racheter un terrain isole }
      If Late = 0 Then Continue;
      Q2 := -1;
      For K := 0 To 39 Do
        If (SqGrp[K] = G) And (Owner[K] >= 0) And (Owner[K] <> P) And (PlayerHas(Owner[K], G) <= Have) And
           (PBroke[Owner[K]] = 0) And Tradable(K) And (Q2 < 0) Then
        Begin
          Q2 := K;
        End;
      If Q2 < 0 Then Continue;
      TrB := Owner[Q2];
      TrGet[Q2] := 1;
      Offer := (SqPrice[Q2] * (16 + 2 * Late) Div 10 + 9) Div 10 * 10;
      If PCash[P] - Offer < 150 Then Continue;
      TrCashA := Offer;
    End;
    Key := G * 7 + TrB * 101 + TrCashA * 4096;
    For K := 0 To 39 Do
      If TrGive[K] <> 0 Then Key := Key + K * 13;
    If AiPropose(P, TrB, Key) Then Exit;
  End;
End;

{ gestion de fin de tour : lever les hypotheques, construire, echanger }
Procedure AiManage(P : LongInt);
Var K, Best, BV, V, R, N, Lv, G : LongInt;
Begin
  If PBroke[P] <> 0 Then Exit;
  Lv := Level(P);
  R := AiReserve(P);
  { lever les hypotheques (groupes complets d'abord) }
  N := 0;
  Repeat
    Best := -1; BV := -1;
    For K := 0 To 39 Do
      If (Owner[K] = P) And (Mort[K] <> 0) And (PCash[P] - UnmortCost(K) >= R + 100) Then
      Begin
        V := SqPrice[K];
        If (SqKind[K] = SK_LOT) And OwnsAll(P, SqGrp[K]) Then V := V + 1000;
        If V > BV Then
        Begin
          Best := K; BV := V;
        End;
      End;
    If Best >= 0 Then DoUnmort(P, Best);
    Inc(N);
  Until (Best < 0) Or (N > 30);
  { echanges }
  If ((Rounds + P) Mod 3 = 0) Or (LateLevel >= 2) Then AiTryTrade(P);
  { construire }
  If (Lv = PT_EASY) And (Rnd(2) = 0) Then Exit;
  N := 0;
  Repeat
    Best := -1; BV := -1;
    For K := 0 To 39 Do
      If CanBuild(P, K) And (PCash[P] - HouseCost(K) >= R) Then
      Begin
        G := SqGrp[K];
        V := (RentT[K * 6 + Bld[K] + 1] - RentOf(K, 7)) * 100 Div HouseCost(K);
        If Bld[K] < 3 Then V := V + 300;
        If (Lv = PT_HARD) And ((G = 4) Or (G = 5)) Then V := V + 150;
        If (Lv = PT_HARD) And (Bld[K] = 4) And (HouseBank < 8) And (PCash[P] < 1500) Then V := -1;
        If Lv = PT_EASY Then V := Rnd(100);
        If V > BV Then
        Begin
          Best := K; BV := V;
        End;
      End;
    If Best >= 0 Then
    Begin
      DoBuild(P, Best);
      If Bld[Best] = 5 Then AddLog(PName[P] + ' construit un h'#147'tel : ' + SqName[Best] + '.')
      Else AddLog(PName[P] + ' construit une maison : ' + SqName[Best] + '.');
      PlaySnd(SN_BUILD);
    End;
    Inc(N);
    If (Lv = PT_EASY) And (N >= 2) Then Best := -1;
  Until (Best < 0) Or (N > 40);
End;

{ prison : 0 tenter un double, 1 payer, 2 carte }
Function AiJailChoice(P : LongInt) : LongInt;
Var U, D, K : LongInt; Out_ : Boolean;
Begin
  AiJailChoice := 0;
  U := UnownedCount;
  D := 0;
  For K := 0 To 39 Do
    If (Owner[K] >= 0) And (Owner[K] <> P) And (Bld[K] >= 3) Then Inc(D);
  Case Level(P) Of
    PT_EASY : Out_ := True;
    PT_NORMAL : Out_ := (U > 8) And (PCash[P] > 200);
  Else
    Out_ := (U > 4) And (D = 0) And (PCash[P] > 150);
  End;
  If Not Out_ Then Exit;
  If JailCards(P) > 0 Then AiJailChoice := 2
  Else If PCash[P] >= 50 + 20 Then AiJailChoice := 1;
End;

{ ==================================================================== }
{ Deroulement d'un tour                                                 }
{ ==================================================================== }

Procedure StartTurn;
Begin
  PDbl[Cur] := 0; Again := 0; JailAsked := 0; RollReq := 0; EndReq := 0; RentMode := 0;
  Phase := PH_START; PhT := 0;
  NeedDraw := 1; PanelDirty := 1;
End;

Procedure StartRoll;
Begin
  Dice1 := Rnd(6) + 1; Dice2 := Rnd(6) + 1;
  Phase := PH_ROLL; PhT := 0;
  RollReq := 0;
  PlaySnd(SN_DICE);
End;

Procedure MoveSteps(P, N : LongInt);
Var Old : LongInt;
Begin
  Old := PPos[P];
  PPos[P] := (Old + N) Mod 40;
  If (PPos[P] < Old) Or (N >= 40) Then
  Begin
    Credit(P, 200);
    If PPos[P] = 0 Then AddLog(PName[P] + ' s''arr'#136'te au D'#130'part : +200 $.')
    Else AddLog(PName[P] + ' passe par le D'#130'part : +200 $.');
  End;
  MoveLeft := N; MoveDir := 1;
  Phase := PH_MOVE; PhT := 0;
  If Fast <> 0 Then
  Begin
    PDisp[P] := PPos[P]; MoveLeft := 0;
  End;
End;

Procedure MoveBack(P, N : LongInt);
Begin
  PPos[P] := (PPos[P] + 40 - N) Mod 40;
  MoveLeft := N; MoveDir := -1;
  Phase := PH_MOVE; PhT := 0;
  If Fast <> 0 Then
  Begin
    PDisp[P] := PPos[P]; MoveLeft := 0;
  End;
End;

Procedure SendToJail(P : LongInt);
Begin
  PPos[P] := 10; PDisp[P] := 10;
  PJail[P] := 1; PJailT[P] := 0; PDbl[P] := 0;
  If P = Cur Then Again := 0;
  AddLog(PName[P] + ' va en prison.');
  PlaySnd(SN_JAIL);
  NeedDraw := 1; PanelDirty := 1;
End;

Procedure AfterLand(P : LongInt);
Begin
  If Phase = PH_OVER Then Exit;
  PhT := 0;
  If PBroke[P] <> 0 Then Phase := PH_END
  Else If (Again <> 0) And (PJail[P] = 0) Then
  Begin
    AddLog('Double : ' + PName[P] + ' rejoue.');
    Phase := PH_START; RollReq := 0;
    PlaySnd(SN_DOUBLE);
  End
  Else Phase := PH_END;
  NeedDraw := 1; PanelDirty := 1;
End;

Procedure OfferBuy(P, Sq : LongInt);
Var Buy : Boolean;
Begin
  If IsHuman(P) Then Buy := HumanBuy(P, Sq) Else Buy := AiWantBuy(P, Sq);
  If Buy And (PCash[P] >= SqPrice[Sq]) And (Owner[Sq] < 0) Then
  Begin
    PCash[P] := PCash[P] - SqPrice[Sq];
    Owner[Sq] := P;
    AddLog(PName[P] + ' ach'#138'te ' + SqName[Sq] + ' pour ' + MStr(SqPrice[Sq]) + '.');
    PlaySnd(SN_BUY);
  End
  Else
  Begin
    AddLog(PName[P] + ' n''ach'#138'te pas ' + SqName[Sq] + ' : ench'#138'res.');
    Auction(Sq);
  End;
  NeedDraw := 1; PanelDirty := 1;
End;

{ arrivee sur la case (fin du deplacement) }
Procedure LandOn(P : LongInt);
Var Sq, O, R, D1, D2 : LongInt;
Begin
  Sq := PPos[P];
  PDisp[P] := Sq;
  Case SqKind[Sq] Of
    SK_LOT, SK_RAIL, SK_UTIL :
      Begin
        O := Owner[Sq];
        If O < 0 Then OfferBuy(P, Sq)
        Else If O = P Then AddLog(PName[P] + ' est sur sa propri'#130't'#130' : ' + SqName[Sq] + '.')
        Else If Mort[Sq] <> 0 Then AddLog(SqName[Sq] + ' est hypoth'#130'qu'#130'e : pas de loyer.')
        Else
        Begin
          If (SqKind[Sq] = SK_UTIL) And (RentMode = 2) Then
          Begin
            D1 := Rnd(6) + 1; D2 := Rnd(6) + 1;
            R := 10 * (D1 + D2);
            AddLog(PName[P] + ' lance les d'#130's : ' + IStr(D1 + D2) + ' x 10.');
          End
          Else
          Begin
            R := RentOf(Sq, LastRoll);
            If (SqKind[Sq] = SK_RAIL) And (RentMode = 1) Then R := R * 2;
          End;
          If PayTo(P, R, O) Then
          Begin
            AddLog(PName[P] + ' paie ' + MStr(R) + ' de loyer '#133' ' + PName[O] + ' (' + SqName[Sq] + ').');
            PlaySnd(SN_PAY);
          End;
        End;
      End;
    SK_CHANCE, SK_CHEST :
      Begin
        If SqKind[Sq] = SK_CHANCE Then CardDeck := 0 Else CardDeck := 1;
        CardNo := DrawCard(CardDeck);
        AddLog(PName[P] + ' tire une carte ' + DeckName(CardDeck) + ' : ' + CardText(CardDeck, CardNo, 0) + ' ' +
               CardText(CardDeck, CardNo, 1));
        Phase := PH_CARD; PhT := 0; CardAck := 0;
        RentMode := 0;
        PlaySnd(SN_CARD);
        NeedDraw := 1;
        Exit;
      End;
    SK_TAX :
      If PayTo(P, SqPrice[Sq], -1) Then
      Begin
        AddLog(PName[P] + ' paie ' + MStr(SqPrice[Sq]) + ' (' + SqName[Sq] + ').');
        PlaySnd(SN_PAY);
      End;
    SK_GOJAIL : SendToJail(P);
    SK_JAIL : AddLog(PName[P] + ' visite la prison.');
    SK_PARK : AddLog(PName[P] + ' se gare au Stationnement gratuit.');
  End;
  RentMode := 0;
  AfterLand(P);
End;

{ effet de la carte tiree }
Procedure ApplyCard(P : LongInt);
Var E, A, B, K, Sq, H, Ht : LongInt;
Begin
  E := CardEff(CardDeck, CardNo); A := CardPar(CardDeck, CardNo); B := CardPar2(CardDeck, CardNo);
  Case E Of
    E_GOTO :
      Begin
        MoveSteps(P, (A - PPos[P] + 40) Mod 40);
        Exit;
      End;
    E_NEARUTIL :
      Begin
        Sq := PPos[P];
        Repeat Sq := (Sq + 1) Mod 40 Until SqKind[Sq] = SK_UTIL;
        MoveSteps(P, (Sq - PPos[P] + 40) Mod 40);
        RentMode := 2;
        Exit;
      End;
    E_NEARRAIL :
      Begin
        Sq := PPos[P];
        Repeat Sq := (Sq + 1) Mod 40 Until SqKind[Sq] = SK_RAIL;
        MoveSteps(P, (Sq - PPos[P] + 40) Mod 40);
        RentMode := 1;
        Exit;
      End;
    E_BACK3 :
      Begin
        MoveBack(P, 3);
        Exit;
      End;
    E_CASH :
      Begin
        Credit(P, A);
        PlaySnd(SN_CASH);
      End;
    E_PAY : Dummy := Ord(PayTo(P, A, -1));
    E_JAILFREE :
      If CardDeck = 0 Then
      Begin
        PCardH[P] := 1; HzHeld := 1;
      End
      Else
      Begin
        PCardC[P] := 1; CfHeld := 1;
      End;
    E_JAIL : SendToJail(P);
    E_REPAIRS :
      Begin
        CountBuildings(P, H, Ht);
        If H * A + Ht * B > 0 Then
        Begin
          AddLog(PName[P] + ' paie ' + MStr(H * A + Ht * B) + ' (' + IStr(H) + ' maison(s), ' + IStr(Ht) + ' h'#147'tel(s)).');
          Dummy := Ord(PayTo(P, H * A + Ht * B, -1));
        End;
      End;
    E_PAYEACH :
      For K := 0 To NP - 1 Do
        If (K <> P) And (PBroke[K] = 0) And (PBroke[P] = 0) Then Dummy := Ord(PayTo(P, A, K));
    E_COLLECT :
      Begin
        For K := 0 To NP - 1 Do
          If (K <> P) And (PBroke[K] = 0) Then Dummy := Ord(PayTo(K, A, P));
        PlaySnd(SN_CASH);
      End;
  End;
  NeedDraw := 1; PanelDirty := 1;
  AfterLand(P);
End;

{ lancer termine : prison, doubles, deplacement }
Procedure ResolveRoll;
Var P, S : LongInt; Dbl : Boolean;
Begin
  P := Cur;
  S := Dice1 + Dice2; LastRoll := S;
  Dbl := Dice1 = Dice2;
  AddLog(PName[P] + ' lance les d'#130's : ' + IStr(Dice1) + ' + ' + IStr(Dice2) + ' = ' + IStr(S) + '.');
  Again := 0;
  If PJail[P] <> 0 Then
  Begin
    If Dbl Then
    Begin
      PJail[P] := 0; PJailT[P] := 0;
      AddLog(PName[P] + ' fait un double et sort de prison.');
      MoveSteps(P, S);
    End
    Else
    Begin
      Inc(PJailT[P]);
      If PJailT[P] >= 3 Then
      Begin
        AddLog(PName[P] + ' a manqu'#130' trois fois : il paie 50 $ et sort.');
        If PayTo(P, 50, -1) Then
        Begin
          PJail[P] := 0; PJailT[P] := 0;
          MoveSteps(P, S);
        End
        Else AfterLand(P);
      End
      Else
      Begin
        AddLog(PName[P] + ' reste en prison.');
        Phase := PH_END; PhT := 0;
      End;
    End;
    Exit;
  End;
  If Dbl Then
  Begin
    Inc(PDbl[P]);
    If PDbl[P] >= 3 Then
    Begin
      AddLog('Troisi'#138'me double de suite !');
      SendToJail(P);
      Phase := PH_END; PhT := 0;
      Exit;
    End;
    Again := 1;
  End;
  MoveSteps(P, S);
End;

{ fin de partie a la limite : le plus riche gagne }
Procedure EndByLimit;
Var K, B, BV : LongInt;
Begin
  B := -1; BV := -1;
  For K := 0 To NP - 1 Do
    If (PBroke[K] = 0) And (NetWorth(K) > BV) Then
    Begin
      B := K; BV := NetWorth(K);
    End;
  LimitHit := 1;
  AddLog('Limite de la partie atteinte : le plus riche l''emporte.');
  GameOver(B);
End;

Function LimitReached : Boolean;
Begin
  LimitReached := False;
  If (LimKind[Limit] = 1) And (GameMs >= LimVal[Limit] * 60000) Then LimitReached := True;
  If (LimKind[Limit] = 2) And (Rounds >= LimVal[Limit]) Then LimitReached := True;
End;

Procedure NextPlayer;
Var N, K : LongInt;
Begin
  CheckOver;
  If Phase = PH_OVER Then Exit;
  N := Cur; K := 0;
  Repeat
    N := (N + 1) Mod NP;
    If N = 0 Then Inc(Rounds);
    Inc(K);
  Until (PBroke[N] = 0) Or (K > NP);
  If LimitReached Then
  Begin
    EndByLimit;
    Exit;
  End;
  Cur := N;
  StartTurn;
End;

{ l'ordinateur avant de lancer : prison }
Procedure AiPreRoll(P : LongInt);
Var C : LongInt;
Begin
  If PJail[P] = 0 Then Exit;
  If PJailT[P] >= 2 Then Exit;
  C := AiJailChoice(P);
  If C = 2 Then UseJailCard(P)
  Else If C = 1 Then
  Begin
    If PayTo(P, 50, -1) Then
    Begin
      PJail[P] := 0; PJailT[P] := 0;
      AddLog(PName[P] + ' paie 50 $ et sort de prison.');
    End;
  End;
End;

{ une etape de la partie sans attente (essais, demonstration rapide) }
Procedure SimStep;
Begin
  Case Phase Of
    PH_START :
      If Not IsHuman(Cur) Then
      Begin
        AiPreRoll(Cur);
        If PBroke[Cur] <> 0 Then AfterLand(Cur) Else StartRoll;
      End;
    PH_ROLL : ResolveRoll;
    PH_MOVE :
      Begin
        PDisp[Cur] := PPos[Cur]; MoveLeft := 0;
        LandOn(Cur);
      End;
    PH_CARD : ApplyCard(Cur);
    PH_END :
      Begin
        If Not IsHuman(Cur) Then AiManage(Cur);
        NextPlayer;
      End;
  End;
End;

{ nouvelle partie avec les choix NgType / NgName / NgPawn / NgLimit }
Procedure SetupGame;
Var K : LongInt;
Begin
  NP := 0;
  For K := 0 To MaxP - 1 Do
    If NgType[K] >= 0 Then
    Begin
      PName[NP] := NgName[K]; PType[NP] := NgType[K]; PPawn[NP] := NgPawn[K];
      Inc(NP);
    End;
  For K := 0 To MaxP - 1 Do
  Begin
    PCash[K] := 1500; PPos[K] := 0; PDisp[K] := 0; PJail[K] := 0; PJailT[K] := 0; PCardH[K] := 0; PCardC[K] := 0;
    PBroke[K] := 0; PDbl[K] := 0; PRank[K] := 0; PLastTrade[K] := -10; PRefuse[K] := -1; PLeft[K] := 0;
    If K >= NP Then PBroke[K] := 1;
  End;
  For K := 0 To 39 Do
  Begin
    Owner[K] := -1; Bld[K] := 0; Mort[K] := 0;
  End;
  HouseBank := 32; HotelBank := 12; NBroke := 0;
  ShuffleDecks;
  Limit := NgLimit;
  Rounds := 0; GameMs := 0; Winner := -1; LimitHit := 0;
  Dice1 := 5; Dice2 := 2; LastRoll := 7;
  NLog := 0;
  Cur := 0;
  AddLog('Nouvelle partie : ' + IStr(NP) + ' joueurs, 1 500 $ chacun.');
  StartTurn;
End;

{ ==================================================================== }
{ Palette et dessin dans les images en memoire                          }
{ ==================================================================== }

Var
  Blink : LongInt;

Procedure SetPal(I, C : LongInt);
Begin
  Pal[I] := C;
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

Const
  GrpCol : Array[1..8] Of LongInt = ($8B4A2B, $86CDEE, $D2479A, $F3921E, $DD2A2F, $F4DD1E, $1E9F52, $1F4CA6);
  PlCol : Array[0..5] Of LongInt = ($2E6FD8, $D8283A, $F0C419, $EE7A14, $8A3FC0, $2EA84A);

Function Mix(C1, C2, N, D : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  R := ((C1 Shr 16) And 255) + (((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * N Div D;
  G := ((C1 Shr 8) And 255) + (((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * N Div D;
  B := (C1 And 255) + ((C2 And 255) - (C1 And 255)) * N Div D;
  Mix := (R Shl 16) Or (G Shl 8) Or B;
End;

Procedure InitPal;
Var K : LongInt;
Begin
  For K := 0 To 255 Do Pal[K] := 0;
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, BW); WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
  FillChar(BmiP, SizeOf(BmiP), 0);
  WrL(LongInt(@BmiP), 16); WrL(LongInt(@BmiP) + 4, PW); WrL(LongInt(@BmiP) + 8, PH);
  WrW(LongInt(@BmiP) + 12, 1); WrW(LongInt(@BmiP) + 14, 8);
  SetPal(C_BLACK, $000000); SetPal(C_WHITE, $FFFFFF); SetPal(C_GRAY, $CCCCCC); SetPal(C_DGRAY, $808080);
  SetPal(C_LGRAY, $E4E4E4); SetPal(C_PAPER, $FBF6E4); SetPal(C_CENTER, $CFE8D2); SetPal(C_CENTER2, $B6D9BB);
  SetPal(C_LINE, $1C1C1C); SetPal(C_TEXT, $101010);
  For K := 1 To 8 Do SetPal(C_GRP + K - 1, GrpCol[K]);
  For K := 0 To 5 Do
  Begin
    SetPal(C_PL + K, PlCol[K]);
    SetPal(C_PL + 6 + K, Mix(PlCol[K], $FFFFFF, 5, 10));
    SetPal(C_PL + 12 + K, Mix(PlCol[K], $000000, 4, 10));
  End;
  SetPal(C_HOUSE, $1F9A3A); SetPal(C_HOUSE2, $0C4A1A); SetPal(C_HOTEL, $D2201F); SetPal(C_HOTEL2, $5A0A0A);
  SetPal(C_HATCH, $8C8C8C); SetPal(C_SEL, $FFD400); SetPal(C_HILITE, $FFF1B8); SetPal(C_HEAD, $203A8C);
  SetPal(C_HEADT, $FFFFFF); SetPal(C_GOLD, $F2C230); SetPal(C_NAVY, $14285E); SetPal(C_RED, $C81E1E);
  SetPal(C_GREEN, $1E8C3A); SetPal(C_ORANGE, $F39A1E); SetPal(C_SKY, $4FAEE6); SetPal(C_BROWN, $7A4A22);
  SetPal(C_TIP, $FFFFC8); SetPal(C_SHADOW, $3A3A3A); SetPal(C_CARD, $FFFFFF); SetPal(C_PARCH, $F6EED2);
  SetPal(C_DIE, $FFFFFF); SetPal(C_PIP, $101010); SetPal(C_SKYL, $5E7F8C); SetPal(C_SKYL2, $47646F);
  SetPal(C_WIN, $FFE27A); SetPal(C_JAIL, $F5A64A); SetPal(C_JAIL2, $5A3A1A); SetPal(C_BLUE, $1F5FCF);
  SetPal(C_DRED, $8A1010); SetPal(C_DGREEN, $0E5A22); SetPal(C_YEL, $FFE400); SetPal(C_ORANGE2, $C46A08);
  SetPal(C_SKY2, $1F78B4); SetPal(C_BTN, $CCCCCC); SetPal(C_BTNL, $FFFFFF); SetPal(C_BTND, $808080);
  SetPal(C_PANEL, $CCCCCC); SetPal(C_MID, $A8A8A8);
  PalToBmi;
End;

{ cible du dessin : 0 plateau (Fb), 1 panneau (Pb), 2 fond du plateau (BBack) }
Procedure Target(N : LongInt);
Begin
  Case N Of
    0 : Begin TgtA := LongInt(@Fb); TgtW := BW; TgtH := BH; End;
    1 : Begin TgtA := LongInt(@Pb); TgtW := PW; TgtH := PH; End;
  Else
    Begin TgtA := LongInt(@BBack); TgtW := BW; TgtH := BH; End;
  End;
End;

{ remplir N octets a l'adresse A }
Procedure FillB(A, N, C : LongInt);
Begin
  If N <= 0 Then Exit;
  asm
    push edi
    mov edi,A
    mov ecx,N
    mov eax,C
    cld
    rep stosb
    pop edi
  end;
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < TgtW) And (Y >= 0) And (Y < TgtH) Then WrB(TgtA + (TgtH - 1 - Y) * TgtW + X, C);
End;

Function GetPix(X, Y : LongInt) : LongInt;
Begin
  If (X >= 0) And (X < TgtW) And (Y >= 0) And (Y < TgtH) Then GetPix := RdB(TgtA + (TgtH - 1 - Y) * TgtW + X)
  Else GetPix := 0;
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > TgtW - 1 Then X2 := TgtW - 1;
  If Y2 > TgtH - 1 Then Y2 := TgtH - 1;
  If X2 < X1 Then Exit;
  For Y := Y1 To Y2 Do FillB(TgtA + (TgtH - 1 - Y) * TgtW + X1, X2 - X1 + 1, C);
End;

Procedure Box(X1, Y1, X2, Y2, C : LongInt);
Begin
  Rect(X1, Y1, X2, Y1, C); Rect(X1, Y2, X2, Y2, C);
  Rect(X1, Y1, X1, Y2, C); Rect(X2, Y1, X2, Y2, C);
End;

{ relief : clair en haut a gauche, fonce en bas a droite }
Procedure Bevel(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  Rect(X1, Y1, X2, Y1, Lt); Rect(X1, Y1, X1, Y2, Lt);
  Rect(X1, Y2, X2, Y2, Dk); Rect(X2, Y1, X2, Y2, Dk);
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
Var N, K, Dx, Dy : LongInt;
Begin
  Dx := X2 - X1; Dy := Y2 - Y1;
  N := MaxI(Abs(Dx), Abs(Dy));
  If N = 0 Then
  Begin
    Pix(X1, Y1, C);
    Exit;
  End;
  For K := 0 To N Do Pix(X1 + (Dx * K + N Div 2 * Ord(Dx >= 0) - N Div 2 * Ord(Dx < 0)) Div N,
                         Y1 + (Dy * K + N Div 2 * Ord(Dy >= 0) - N Div 2 * Ord(Dy < 0)) Div N, C);
End;

{ triangle plein (sommets entiers) }
Procedure Tri(X1, Y1, X2, Y2, X3, Y3, C : LongInt);
Var Y, Ya, Yb, Xa, Xb, X, T : LongInt;
  Procedure Edge(Ax, Ay, Bx, By : LongInt);
  Begin
    If (Y >= MinI(Ay, By)) And (Y <= MaxI(Ay, By)) And (Ay <> By) Then
    Begin
      X := Ax + (Bx - Ax) * (Y - Ay) Div (By - Ay);
      If X < Xa Then Xa := X;
      If X > Xb Then Xb := X;
    End;
  End;
Begin
  Ya := MinI(Y1, MinI(Y2, Y3)); Yb := MaxI(Y1, MaxI(Y2, Y3));
  For Y := Ya To Yb Do
  Begin
    Xa := 9999; Xb := -9999;
    Edge(X1, Y1, X2, Y2); Edge(X2, Y2, X3, Y3); Edge(X3, Y3, X1, Y1);
    If Y = Y1 Then Begin If X1 < Xa Then Xa := X1; If X1 > Xb Then Xb := X1; End;
    If Y = Y2 Then Begin If X2 < Xa Then Xa := X2; If X2 > Xb Then Xb := X2; End;
    If Y = Y3 Then Begin If X3 < Xa Then Xa := X3; If X3 > Xb Then Xb := X3; End;
    If Xa <= Xb Then Rect(Xa, Y, Xb, Y, C);
  End;
  T := 0;
End;

{ police 8 x 16 du VGA (VIOCALLS) }
Procedure FbText(X, Y : LongInt; S : String; C, Sc : LongInt);
Var I, R, K, B : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      If B <> 0 Then
        For K := 0 To 7 Do
          If (B And ($80 Shr K)) <> 0 Then
          Begin
            If Sc = 1 Then Pix(X + (I - 1) * 8 + K, Y + R, C)
            Else Rect(X + ((I - 1) * 8 + K) * Sc, Y + R * Sc, X + ((I - 1) * 8 + K) * Sc + Sc - 1, Y + R * Sc + Sc - 1, C);
          End;
    End;
End;

Procedure FbCenter(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  FbText(Cx - Length(S) * 4, Y, S, C, 1);
End;

{ texte gras (decale d'un point) }
Procedure FbBold(X, Y : LongInt; S : String; C : LongInt);
Begin
  FbText(X, Y, S, C, 1);
  FbText(X + 1, Y, S, C, 1);
End;

{ petite police de 5 points : majuscules, chiffres, ponctuation }
Function SmCode(Ch : Char) : LongInt;
Var C : LongInt;
Begin
  C := Ord(Ch);
  If (C >= 97) And (C <= 122) Then C := C - 32;
  Case C Of
    128, 135 : C := Ord('C');
    130, 136, 137, 138, 144 : C := Ord('E');
    131, 132, 133, 134, 142, 143, 160 : C := Ord('A');
    139, 140, 141, 161 : C := Ord('I');
    147, 148, 149, 153, 162 : C := Ord('O');
    129, 150, 151, 154, 163 : C := Ord('U');
  End;
  If (C < 32) Or (C > 95) Then C := 32;
  SmCode := C;
End;

Function SmWidth(S : String) : LongInt;
Var K, W : LongInt;
Begin
  W := 0;
  For K := 1 To Length(S) Do W := W + SmW[SmCode(S[K])] + 1;
  If W > 0 Then Dec(W);
  SmWidth := W;
End;

Procedure SmText(X, Y : LongInt; S : String; C, Sc : LongInt);
Var K, Cd, R, Q, B : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    Cd := SmCode(S[K]);
    B := SmB[Cd];
    For R := 0 To 4 Do
      For Q := 0 To SmW[Cd] - 1 Do
        If (B And (1 Shl (R * 5 + Q))) <> 0 Then
        Begin
          If Sc = 1 Then Pix(X + Q, Y + R, C) Else Rect(X + Q * Sc, Y + R * Sc, X + Q * Sc + Sc - 1, Y + R * Sc + Sc - 1, C);
        End;
    X := X + (SmW[Cd] + 1) * Sc;
  End;
End;

Procedure SmCenter(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  SmText(Cx - SmWidth(S) Div 2, Y, S, C, 1);
End;

{ petite police verticale (lue de bas en haut) }
Procedure SmTextUp(X, Y : LongInt; S : String; C : LongInt);
Var K, Cd, R, Q, B : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    Cd := SmCode(S[K]);
    B := SmB[Cd];
    For R := 0 To 4 Do
      For Q := 0 To SmW[Cd] - 1 Do
        If (B And (1 Shl (R * 5 + Q))) <> 0 Then Pix(X + R, Y - Q, C);
    Y := Y - SmW[Cd] - 1;
  End;
End;

{ n-ieme morceau (0, 1, 2) d'une chaine separee par | }
Function Part(S : String; N : LongInt) : String;
Var P : LongInt;
Begin
  While N > 0 Do
  Begin
    P := Pos('|', S);
    If P = 0 Then
    Begin
      Part := '';
      Exit;
    End;
    Delete(S, 1, P);
    Dec(N);
  End;
  P := Pos('|', S);
  If P > 0 Then S := Copy(S, 1, P - 1);
  Part := S;
End;

Function PartCount(S : String) : LongInt;
Var K, N : LongInt;
Begin
  If S = '' Then N := 0 Else N := 1;
  For K := 1 To Length(S) Do
    If S[K] = '|' Then Inc(N);
  PartCount := N;
End;

{ ==================================================================== }
{ Geometrie du plateau                                                  }
{ ==================================================================== }

{ rectangle d'une case (lignes communes avec les voisines) }
Procedure CellRect(I : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Begin
  If I = 0 Then Begin X1 := 357; Y1 := 357; X2 := 407; Y2 := 407; End
  Else If I < 10 Then Begin X1 := 357 - I * CS; X2 := X1 + CS; Y1 := 357; Y2 := 407; End
  Else If I = 10 Then Begin X1 := 0; Y1 := 357; X2 := 51; Y2 := 407; End
  Else If I < 20 Then Begin X1 := 0; X2 := 51; Y1 := 357 - (I - 10) * CS; Y2 := Y1 + CS; End
  Else If I = 20 Then Begin X1 := 0; Y1 := 0; X2 := 51; Y2 := 51; End
  Else If I < 30 Then Begin X1 := 51 + (I - 21) * CS; X2 := X1 + CS; Y1 := 0; Y2 := 51; End
  Else If I = 30 Then Begin X1 := 357; Y1 := 0; X2 := 407; Y2 := 51; End
  Else Begin X1 := 357; X2 := 407; Y1 := 51 + (I - 31) * CS; Y2 := Y1 + CS; End;
End;

{ cote : 0 bas, 1 gauche, 2 haut, 3 droite, -1 coin }
Function Side(I : LongInt) : LongInt;
Begin
  If (I Mod 10) = 0 Then Side := -1 Else Side := I Div 10;
End;

Function CellAt(X, Y : LongInt) : LongInt;
Var K, X1, Y1, X2, Y2 : LongInt;
Begin
  CellAt := -1;
  For K := 0 To 39 Do
  Begin
    CellRect(K, X1, Y1, X2, Y2);
    If (X > X1) And (X < X2) And (Y > Y1) And (Y < Y2) Then CellAt := K;
  End;
End;

{ centre de la zone de texte d'une case }
Procedure CellMid(I : LongInt; Var Cx, Cy : LongInt);
Var X1, Y1, X2, Y2 : LongInt;
Begin
  CellRect(I, X1, Y1, X2, Y2);
  Cx := (X1 + X2) Div 2; Cy := (Y1 + Y2) Div 2;
  Case Side(I) Of
    0 : Cy := Cy + 4;
    1 : Cx := Cx - 4;
    2 : Cy := Cy - 4;
    3 : Cx := Cx + 4;
  End;
End;

{ ==================================================================== }
{ Petits dessins                                                        }
{ ==================================================================== }

Procedure DrawHouse(X, Y : LongInt);
Begin
  Rect(X + 2, Y, X + 3, Y, C_HOUSE2);
  Rect(X + 1, Y + 1, X + 4, Y + 1, C_HOUSE2);
  Rect(X, Y + 2, X + 5, Y + 2, C_HOUSE2);
  Rect(X + 2, Y + 1, X + 3, Y + 1, C_HOUSE);
  Rect(X + 1, Y + 2, X + 4, Y + 2, C_HOUSE);
  Rect(X, Y + 3, X + 5, Y + 6, C_HOUSE2);
  Rect(X + 1, Y + 3, X + 4, Y + 5, C_HOUSE);
  Pix(X + 2, Y + 5, C_HOUSE2);
End;

Procedure DrawHotel(X, Y, W, H : LongInt);
Begin
  Rect(X, Y, X + W - 1, Y + H - 1, C_HOTEL2);
  Rect(X + 1, Y + 1, X + W - 2, Y + H - 2, C_HOTEL);
  Rect(X + W Div 2 - 2, Y + 2, X + W Div 2 - 2, Y + H - 3, C_WHITE);
  Rect(X + W Div 2 + 1, Y + 2, X + W Div 2 + 1, Y + H - 3, C_WHITE);
  Rect(X + W Div 2 - 1, Y + H Div 2, X + W Div 2, Y + H Div 2, C_WHITE);
End;

Procedure DrawLoco(X, Y, C : LongInt);
Begin
  Rect(X, Y + 3, X + 13, Y + 8, C);           { chaudiere }
  Rect(X + 14, Y, X + 19, Y + 8, C);          { cabine }
  Rect(X + 15, Y + 1, X + 18, Y + 3, C_WIN);  { fenetre }
  Rect(X + 2, Y, X + 4, Y + 2, C);            { cheminee }
  Rect(X + 1, Y - 1, X + 5, Y - 1, C);
  Rect(X - 2, Y + 8, X, Y + 9, C);            { chasse-pierres }
  Disc(X + 4, Y + 10, 2, C); Disc(X + 10, Y + 10, 2, C); Disc(X + 16, Y + 10, 2, C);
  Pix(X + 4, Y + 10, C_WHITE); Pix(X + 10, Y + 10, C_WHITE); Pix(X + 16, Y + 10, C_WHITE);
End;

Procedure DrawBulb(X, Y : LongInt);
Begin
  Disc(X, Y, 6, C_BLACK);
  Disc(X, Y, 5, C_YEL);
  Pix(X - 2, Y - 2, C_WHITE); Pix(X - 3, Y - 1, C_WHITE);
  Rect(X - 3, Y + 6, X + 3, Y + 10, C_DGRAY);
  Rect(X - 3, Y + 7, X + 3, Y + 7, C_BLACK); Rect(X - 3, Y + 9, X + 3, Y + 9, C_BLACK);
  Rect(X - 1, Y + 11, X + 1, Y + 11, C_BLACK);
End;

Procedure DrawDrop(X, Y : LongInt);
Var K : LongInt;
Begin
  Disc(X, Y + 4, 6, C_BLACK);
  For K := 0 To 7 Do Rect(X - K Div 2 - 1, Y - 6 + K, X + K Div 2 + 1, Y - 6 + K, C_BLACK);
  Disc(X, Y + 4, 5, C_SKY);
  For K := 0 To 7 Do Rect(X - K Div 2, Y - 5 + K, X + K Div 2, Y - 5 + K, C_SKY);
  Pix(X - 2, Y + 2, C_WHITE); Pix(X - 2, Y + 3, C_WHITE); Pix(X - 3, Y + 4, C_WHITE);
End;

Procedure DrawChest(X, Y : LongInt);
Begin
  Rect(X, Y + 4, X + 17, Y + 13, C_BLACK);
  Rect(X + 1, Y + 5, X + 16, Y + 12, C_BROWN);
  Rect(X + 1, Y, X + 16, Y + 4, C_BLACK);
  Rect(X + 2, Y + 1, X + 15, Y + 4, C_ORANGE2);
  Rect(X + 1, Y + 6, X + 16, Y + 6, C_GOLD);
  Rect(X + 7, Y + 4, X + 10, Y + 8, C_GOLD);
  Pix(X + 8, Y + 6, C_BLACK); Pix(X + 9, Y + 6, C_BLACK);
End;

Procedure DrawQMark(X, Y, Sc, C : LongInt);
Begin
  FbText(X + 1, Y + 1, '?', C_SHADOW, Sc);
  FbText(X, Y, '?', C, Sc);
End;

{ pion N en (X, Y), echelle Sc (1 ou 2), couleur du joueur K }
Procedure DrawPawn(X, Y, N, K, Sc : LongInt);
Var R, Q, C : LongInt; S : String[14];
Begin
  For R := 0 To 13 Do
  Begin
    S := PawnArt[N * 14 + R];
    For Q := 1 To 14 Do
    Begin
      Case S[Q] Of
        'k' : C := C_BLACK;
        'c' : C := C_PL + K;
        'l' : C := C_PL + 6 + K;
        'd' : C := C_PL + 12 + K;
        'w' : C := C_WHITE;
      Else
        C := -1;
      End;
      If C >= 0 Then
      Begin
        If Sc = 1 Then Pix(X + Q - 1, Y + R, C)
        Else Rect(X + (Q - 1) * Sc, Y + R * Sc, X + Q * Sc - 1, Y + R * Sc + Sc - 1, C);
      End;
    End;
  End;
End;

Procedure DrawDie(X, Y, V, Sz : LongInt);
Var A, B, Cc, R : LongInt;
Begin
  Rect(X + 2, Y + Sz, X + Sz + 1, Y + Sz + 1, C_SHADOW);
  Rect(X + Sz, Y + 2, X + Sz + 1, Y + Sz + 1, C_SHADOW);
  Rect(X + 1, Y, X + Sz - 2, Y + Sz - 1, C_BLACK);
  Rect(X, Y + 1, X + Sz - 1, Y + Sz - 2, C_BLACK);
  Rect(X + 1, Y + 1, X + Sz - 2, Y + Sz - 2, C_DIE);
  Rect(X + 2, Y + Sz - 3, X + Sz - 3, Y + Sz - 3, C_LGRAY);
  A := X + Sz Div 4 + 1; B := X + Sz - Sz Div 4 - 2; Cc := X + Sz Div 2;
  R := Sz Div 12;
  If R < 1 Then R := 1;
  If (V = 1) Or (V = 3) Or (V = 5) Then Disc(Cc, Y + Sz Div 2, R + 1, C_PIP);
  If V >= 2 Then
  Begin
    Disc(A, Y + Sz Div 4 + 1, R, C_PIP); Disc(B, Y + Sz - Sz Div 4 - 2, R, C_PIP);
  End;
  If V >= 4 Then
  Begin
    Disc(B, Y + Sz Div 4 + 1, R, C_PIP); Disc(A, Y + Sz - Sz Div 4 - 2, R, C_PIP);
  End;
  If V = 6 Then
  Begin
    Disc(A, Y + Sz Div 2, R, C_PIP); Disc(B, Y + Sz Div 2, R, C_PIP);
  End;
End;

{ ==================================================================== }
{ Le plateau : fond fixe                                                }
{ ==================================================================== }

{ zone de texte d'une case de cote : X1..X2, Y1..Y2 }
Procedure TextArea(I : LongInt; Var Tx1, Ty1, Tx2, Ty2 : LongInt);
Var X1, Y1, X2, Y2 : LongInt;
Begin
  CellRect(I, X1, Y1, X2, Y2);
  Tx1 := X1 + 1; Ty1 := Y1 + 1; Tx2 := X2 - 1; Ty2 := Y2 - 1;
  Case Side(I) Of
    0 : Begin Ty1 := Y1 + 12; Ty2 := Y2 - 4; End;
    1 : Begin Tx1 := X1 + 4; Tx2 := X2 - 11; End;
    2 : Begin Ty1 := Y1 + 4; Ty2 := Y2 - 12; End;
    3 : Begin Tx1 := X1 + 11; Tx2 := X2 - 4; End;
  End;
End;

{ bande de couleur d'un terrain }
Procedure BandRect(I : LongInt; Var Bx1, By1, Bx2, By2 : LongInt);
Var X1, Y1, X2, Y2 : LongInt;
Begin
  CellRect(I, X1, Y1, X2, Y2);
  Case Side(I) Of
    0 : Begin Bx1 := X1 + 1; Bx2 := X2 - 1; By1 := Y1 + 1; By2 := Y1 + 9; End;
    1 : Begin Bx1 := X2 - 9; Bx2 := X2 - 1; By1 := Y1 + 1; By2 := Y2 - 1; End;
    2 : Begin Bx1 := X1 + 1; Bx2 := X2 - 1; By1 := Y2 - 9; By2 := Y2 - 1; End;
  Else
    Begin Bx1 := X1 + 1; Bx2 := X1 + 9; By1 := Y1 + 1; By2 := Y2 - 1; End;
  End;
End;

Function PriceText(I : LongInt) : String;
Begin
  PriceText := IStr(SqPrice[I]) + '$';
End;

Procedure DrawCellBack(I : LongInt);
Var X1, Y1, X2, Y2, Tx1, Ty1, Tx2, Ty2, Bx1, By1, Bx2, By2, N, K, Cx, H, Y, Ic : LongInt; S : String;
Begin
  CellRect(I, X1, Y1, X2, Y2);
  Rect(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_PAPER);
  TextArea(I, Tx1, Ty1, Tx2, Ty2);
  If SqKind[I] = SK_LOT Then
  Begin
    BandRect(I, Bx1, By1, Bx2, By2);
    Rect(Bx1, By1, Bx2, By2, C_GRP + SqGrp[I] - 1);
    Case Side(I) Of
      0 : Rect(Bx1, By2 + 1, Bx2, By2 + 1, C_LINE);
      1 : Rect(Bx1 - 1, By1, Bx1 - 1, By2, C_LINE);
      2 : Rect(Bx1, By1 - 1, Bx2, By1 - 1, C_LINE);
      3 : Rect(Bx2 + 1, By1, Bx2 + 1, By2, C_LINE);
    End;
  End;
  S := SqAbbr[I];
  N := PartCount(S);
  Cx := (Tx1 + Tx2) Div 2;
  { icone eventuelle (hauteur Ic) }
  Ic := 0;
  Case SqKind[I] Of
    SK_RAIL : Ic := 14;
    SK_UTIL : Ic := 15;
    SK_CHANCE : Ic := 17;
    SK_CHEST : Ic := 15;
    SK_TAX : Ic := 0;
  End;
  If (Side(I) = 1) Or (Side(I) = 3) Then
  Begin
    { cases de cote : texte en haut, petite icone, prix en bas }
    Case SqKind[I] Of
      SK_LOT, SK_TAX :
        Begin
          H := N * 6 - 1 + 8;
          Y := Ty1 + (Ty2 - Ty1 + 1 - H) Div 2;
          For K := 0 To N - 1 Do
          Begin
            SmCenter(Cx, Y, Part(S, K), C_TEXT);
            Y := Y + 6;
          End;
          SmCenter(Cx, Y + 2, PriceText(I), C_TEXT);
        End;
      SK_RAIL, SK_UTIL :
        Begin
          Y := Ty1 + 1;
          For K := 0 To N - 1 Do
          Begin
            SmCenter(Cx, Y, Part(S, K), C_TEXT);
            Y := Y + 6;
          End;
          If SqKind[I] = SK_RAIL Then DrawLoco(Cx - 9, Y + 1, C_BLACK)
          Else
          Begin
            Disc(Cx, Y + 5, 4, C_BLACK); Disc(Cx, Y + 5, 3, C_YEL);
            Rect(Cx - 2, Y + 9, Cx + 2, Y + 11, C_DGRAY);
            Pix(Cx - 1, Y + 4, C_WHITE);
          End;
          SmCenter(Cx, Ty2 - 5, PriceText(I), C_TEXT);
        End;
      SK_CHEST :
        Begin
          Y := Ty1 + 2;
          For K := 0 To N - 1 Do
          Begin
            SmCenter(Cx, Y, Part(S, K), C_TEXT);
            Y := Y + 6;
          End;
          DrawChest(Cx - 9, Y + 2);
        End;
      SK_CHANCE :
        Begin
          Y := Ty1 + 4;
          SmCenter(Cx, Y, Part(S, 0), C_TEXT);
          DrawQMark(Cx - 4, Y + 8, 1, C_ORANGE);
        End;
    End;
  End
  Else
  Begin
    { cases du haut et du bas }
    H := N * 6 - 1;
    If Ic > 0 Then H := H + Ic + 3;
    If SqKind[I] In [SK_LOT, SK_RAIL, SK_UTIL, SK_TAX] Then
    Begin
      Y := Ty1 + 1;
      For K := 0 To N - 1 Do
      Begin
        SmCenter(Cx, Y, Part(S, K), C_TEXT);
        Y := Y + 6;
      End;
      Case SqKind[I] Of
        SK_RAIL : DrawLoco(Cx - 9, Y + 1, C_BLACK);
        SK_UTIL : If I = 12 Then DrawBulb(Cx, Y + 6) Else DrawDrop(Cx, Y + 7);
        SK_TAX :
          Begin
            Disc(Cx, Y + 9, 5, C_BLACK); Disc(Cx, Y + 9, 4, C_GOLD);
            SmCenter(Cx + 1, Y + 7, '$', C_BROWN);
          End;
      End;
      SmCenter(Cx, Ty2 - 5, PriceText(I), C_TEXT);
    End
    Else
    Begin
      Y := Ty1 + 1;
      For K := 0 To N - 1 Do
      Begin
        SmCenter(Cx, Y, Part(S, K), C_TEXT);
        Y := Y + 6;
      End;
      If SqKind[I] = SK_CHANCE Then DrawQMark(Cx - 8, Y + 2, 2, C_ORANGE)
      Else If SqKind[I] = SK_CHEST Then DrawChest(Cx - 9, Y + 8);
    End;
  End;
End;

Procedure DrawCorners;
Var X1, Y1, X2, Y2, K : LongInt;
Begin
  { Depart }
  CellRect(0, X1, Y1, X2, Y2);
  Rect(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_PAPER);
  SmText(X1 + 4, Y1 + 4, 'DEPART', C_RED, 2);
  SmCenter((X1 + X2) Div 2, Y1 + 17, 'RECEVEZ', C_TEXT);
  SmCenter((X1 + X2) Div 2, Y1 + 23, '200$', C_TEXT);
  Tri(X1 + 6, Y1 + 38, X1 + 16, Y1 + 31, X1 + 16, Y1 + 45, C_RED);
  Rect(X1 + 16, Y1 + 35, X1 + 43, Y1 + 41, C_RED);
  Rect(X1 + 17, Y1 + 36, X1 + 42, Y1 + 36, C_ORANGE);
  { Prison }
  CellRect(10, X1, Y1, X2, Y2);
  Rect(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_PAPER);
  Rect(X1 + 14, Y1 + 1, X2 - 1, Y1 + 36, C_JAIL);
  Rect(X1 + 13, Y1 + 1, X1 + 13, Y1 + 37, C_LINE);
  Rect(X1 + 13, Y1 + 37, X2 - 1, Y1 + 37, C_LINE);
  For K := 0 To 5 Do Rect(X1 + 17 + K * 6, Y1 + 9, X1 + 18 + K * 6, Y1 + 33, C_JAIL2);
  Rect(X1 + 15, Y1 + 9, X2 - 2, Y1 + 9, C_JAIL2);
  SmCenter(X1 + 32, Y1 + 2, 'PRISON', C_BLACK);
  SmCenter(X1 + 30, Y1 + 41, 'VISITE', C_TEXT);
  SmTextUp(X1 + 4, Y1 + 34, 'SIMPLE', C_TEXT);
  { Stationnement gratuit }
  CellRect(20, X1, Y1, X2, Y2);
  Rect(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_PAPER);
  Rect(X1 + 16, Y1 + 4, X1 + 35, Y1 + 23, C_WHITE);
  Rect(X1 + 17, Y1 + 5, X1 + 34, Y1 + 22, C_BLUE);
  FbText(X1 + 22, Y1 + 6, 'P', C_WHITE, 1);
  FbText(X1 + 23, Y1 + 6, 'P', C_WHITE, 1);
  SmCenter((X1 + X2) Div 2, Y1 + 27, 'STATION-', C_TEXT);
  SmCenter((X1 + X2) Div 2, Y1 + 33, 'NEMENT', C_TEXT);
  SmCenter((X1 + X2) Div 2, Y1 + 39, 'GRATUIT', C_TEXT);
  { Allez en prison : menottes }
  CellRect(30, X1, Y1, X2, Y2);
  Rect(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_PAPER);
  SmCenter((X1 + X2) Div 2, Y1 + 4, 'ALLEZ EN', C_TEXT);
  SmCenter((X1 + X2) Div 2, Y1 + 10, 'PRISON', C_RED);
  Ring(X1 + 16, Y1 + 30, 8, 3, C_DGRAY); Ring(X1 + 34, Y1 + 30, 8, 3, C_DGRAY);
  Ring(X1 + 16, Y1 + 30, 9, 1, C_BLACK); Ring(X1 + 34, Y1 + 30, 9, 1, C_BLACK);
  Rect(X1 + 22, Y1 + 29, X1 + 28, Y1 + 31, C_BLACK);
  Rect(X1 + 23, Y1 + 30, X1 + 27, Y1 + 30, C_LGRAY);
End;

{ silhouette de la ville au centre }
Procedure DrawSkyline(X0, Yb : LongInt);
Const
  BxW : Array[0..12] Of LongInt = (14, 10, 18, 12, 9, 16, 22, 12, 10, 17, 11, 15, 13);
  BxH : Array[0..12] Of LongInt = (22, 34, 28, 44, 30, 38, 52, 36, 26, 42, 30, 24, 33);
Var K, X, Y, Wx, Wy, C : LongInt;
Begin
  X := X0;
  For K := 0 To 12 Do
  Begin
    If Odd(K) Then C := C_SKYL Else C := C_SKYL2;
    Rect(X, Yb - BxH[K], X + BxW[K] - 1, Yb, C);
    If K = 6 Then
    Begin
      Tri(X + 4, Yb - BxH[K], X + 11, Yb - BxH[K] - 12, X + 17, Yb - BxH[K], C);
      Rect(X + 10, Yb - BxH[K] - 18, X + 11, Yb - BxH[K] - 10, C);
    End;
    Wy := Yb - BxH[K] + 4;
    While Wy < Yb - 5 Do
    Begin
      Wx := X + 2;
      While Wx < X + BxW[K] - 3 Do
      Begin
        If ((Wx + Wy * 3 + K) Mod 5) <> 0 Then Rect(Wx, Wy, Wx + 1, Wy + 2, C_WIN);
        Wx := Wx + 4;
      End;
      Wy := Wy + 6;
    End;
    X := X + BxW[K] + 1;
  End;
  Rect(X0 - 6, Yb + 1, X - 1 + 6, Yb + 2, C_SKYL2);
  Y := 0;
End;

{ paquet de cartes }
Procedure DrawDeck(X, Y, Deck : LongInt);
Var K, C, C2 : LongInt;
Begin
  If Deck = 0 Then
  Begin
    C := C_ORANGE; C2 := C_ORANGE2;
  End
  Else
  Begin
    C := C_SKY; C2 := C_SKY2;
  End;
  For K := 2 DownTo 0 Do
  Begin
    Rect(X + K * 2, Y + K * 2, X + K * 2 + 63, Y + K * 2 + 39, C_BLACK);
    Rect(X + K * 2 + 1, Y + K * 2 + 1, X + K * 2 + 62, Y + K * 2 + 38, C);
  End;
  Box(X + 3, Y + 3, X + 60, Y + 36, C2);
  If Deck = 0 Then
  Begin
    DrawQMark(X + 24, Y + 4, 1, C_WHITE);
    SmCenter(X + 32, Y + 25, 'HASARD', C_WHITE);
  End
  Else
  Begin
    DrawChest(X + 23, Y + 6);
    SmCenter(X + 32, Y + 24, 'COFFRE', C_WHITE);
    SmCenter(X + 32, Y + 30, 'COMMUN', C_WHITE);
  End;
End;

Procedure RenderBack;
Var K, Cx : LongInt;
Begin
  Target(2);
  Rect(0, 0, BW - 1, BH - 1, C_LINE);
  { centre }
  Rect(52, 52, 356, 356, C_CENTER);
  Box(58, 58, 350, 350, C_CENTER2);
  Box(59, 59, 349, 349, C_WHITE);
  For K := 0 To 39 Do
    If (K Mod 10) <> 0 Then DrawCellBack(K);
  DrawCorners;
  Cx := 204;
  DrawSkyline(Cx - 112, 104);
  { bandeau du nom }
  Rect(Cx - 118, 108, Cx + 118, 146, C_BLACK);
  Rect(Cx - 117, 109, Cx + 117, 145, C_NAVY);
  Box(Cx - 114, 112, Cx + 114, 142, C_GOLD);
  FbText(Cx - 72 + 2, 112 + 2, 'IMMOPOLIS', C_BLACK, 2);
  FbText(Cx - 72, 111, 'IMMOPOLIS', C_GOLD, 2);
  FbCenter(Cx, 150, 'Le jeu des quartiers', C_DGREEN);
  DrawDeck(72, 176, 0);
  DrawDeck(270, 176, 1);
  { journal }
  Rect(64, 232, 344, 344, C_SHADOW);
  Rect(62, 230, 342, 342, C_BLACK);
  Rect(63, 231, 341, 341, C_PARCH);
End;

{ ==================================================================== }
{ Le plateau : elements mobiles                                         }
{ ==================================================================== }

Procedure DrawOwnership(I : LongInt);
Var X1, Y1, X2, Y2, Tx1, Ty1, Tx2, Ty2, Bx1, By1, Bx2, By2, C, K, X, Y : LongInt;
Begin
  CellRect(I, X1, Y1, X2, Y2);
  If Owner[I] >= 0 Then
  Begin
    C := C_PL + PPawn[Owner[I]];
    Case Side(I) Of
      0 : Rect(X1 + 1, Y2 - 3, X2 - 1, Y2 - 1, C);
      1 : Rect(X1 + 1, Y1 + 1, X1 + 3, Y2 - 1, C);
      2 : Rect(X1 + 1, Y1 + 1, X2 - 1, Y1 + 3, C);
      3 : Rect(X2 - 3, Y1 + 1, X2 - 1, Y2 - 1, C);
    End;
  End;
  If Mort[I] <> 0 Then
  Begin
    TextArea(I, Tx1, Ty1, Tx2, Ty2);
    For Y := Ty1 To Ty2 Do
      For X := Tx1 To Tx2 Do
        If ((X + Y) And 3) = 0 Then Pix(X, Y, C_HATCH);
    X := (Tx1 + Tx2) Div 2; Y := (Ty1 + Ty2) Div 2 - 3;
    Rect(X - 9, Y - 1, X + 9, Y + 5, C_WHITE);
    SmCenter(X, Y, 'HYP.', C_RED);
  End;
  If (SqKind[I] = SK_LOT) And (Bld[I] > 0) Then
  Begin
    BandRect(I, Bx1, By1, Bx2, By2);
    If Bld[I] = 5 Then
    Begin
      If (Side(I) = 0) Or (Side(I) = 2) Then DrawHotel((Bx1 + Bx2) Div 2 - 7, By1 + 1, 14, 7)
      Else DrawHotel(Bx1 + 1, (By1 + By2) Div 2 - 6, 7, 13);
    End
    Else
      For K := 0 To Bld[I] - 1 Do
      Begin
        If (Side(I) = 0) Or (Side(I) = 2) Then DrawHouse(Bx1 + 1 + K * 8, By1 + 1)
        Else DrawHouse(Bx1 + 1, By1 + 1 + K * 8);
      End;
  End;
End;

{ position d'un pion dans sa case }
Procedure PawnSpot(P : LongInt; Var X, Y : LongInt);
Var Sq, N, K, Ix, Cx, Cy, X1, Y1, X2, Y2, Cols : LongInt; InJail : Boolean;
Begin
  Sq := PDisp[P];
  InJail := (Sq = 10) And (PJail[P] <> 0) And (PDisp[P] = PPos[P]);
  N := 0; Ix := 0;
  For K := 0 To NP - 1 Do
    If (PBroke[K] = 0) And (PDisp[K] = Sq) And (((Sq = 10) And (PJail[K] <> 0) And (PDisp[K] = PPos[K])) = InJail) Then
    Begin
      If K = P Then Ix := N;
      Inc(N);
    End;
  CellRect(Sq, X1, Y1, X2, Y2);
  If Sq = 10 Then
  Begin
    If InJail Then
    Begin
      Cx := 32; Cy := 357 + 21;
    End
    Else
    Begin
      If Ix < 3 Then
      Begin
        X := 0; Y := 357 + 2 + Ix * 12;
      End
      Else
      Begin
        X := 14 + (Ix - 3) * 12; Y := 407 - 15;
      End;
      Exit;
    End;
  End
  Else CellMid(Sq, Cx, Cy);
  If (Side(Sq) = 1) Or (Side(Sq) = 3) Then Cols := 3 Else Cols := 2;
  If (Sq Mod 10) = 0 Then Cols := 3;
  If N <= 1 Then
  Begin
    X := Cx - 7; Y := Cy - 7;
  End
  Else
  Begin
    K := (N + Cols - 1) Div Cols;
    If (Side(Sq) = 1) Or (Side(Sq) = 3) Then
    Begin
      X := Cx - (MinI(N, Cols) * 12) Div 2 + (Ix Mod Cols) * 12 - 1;
      Y := Cy - K * 6 + (Ix Div Cols) * 11 - 2;
    End
    Else
    Begin
      X := Cx - (MinI(N, Cols) * 13) Div 2 + (Ix Mod Cols) * 13;
      Y := Cy - K * 7 + (Ix Div Cols) * 12 - 1;
    End;
  End;
End;

Procedure DrawPawns;
Var K, X, Y : LongInt;
Begin
  For K := 0 To NP - 1 Do
    If (PBroke[K] = 0) And (K <> Cur) Then
    Begin
      PawnSpot(K, X, Y);
      DrawPawn(X, Y, PPawn[K], PPawn[K], 1);
    End;
  If (Cur < NP) And (PBroke[Cur] = 0) Then
  Begin
    PawnSpot(Cur, X, Y);
    If (Phase <> PH_OVER) And ((Blink Div 10) Mod 2 = 0) And (Phase <> PH_MOVE) Then Box(X - 2, Y - 2, X + 15, Y + 15, C_SEL);
    DrawPawn(X, Y, PPawn[Cur], PPawn[Cur], 1);
  End;
End;

Procedure HiliteCell(I, C, T : LongInt);
Var X1, Y1, X2, Y2, K : LongInt;
Begin
  If (I < 0) Or (I > 39) Then Exit;
  CellRect(I, X1, Y1, X2, Y2);
  For K := 0 To T - 1 Do Box(X1 + K, Y1 + K, X2 - K, Y2 - K, C);
End;

{ decoupe d'un texte en lignes de N caracteres au plus }
Var
  WrapL : Array[0..39] Of String[80];
  NWrap : LongInt;

Procedure Wrap(S : String; N : LongInt);
Var P, K : LongInt;
Begin
  NWrap := 0;
  While (S <> '') And (NWrap < 40) Do
  Begin
    If Length(S) <= N Then
    Begin
      WrapL[NWrap] := S; Inc(NWrap);
      S := '';
    End
    Else
    Begin
      P := 0;
      For K := 2 To N + 1 Do
        If (S[K] = ' ') And (K < Length(S)) Then
          If (S[K + 1] <> '$') And Not ((S[K - 1] In ['0'..'9']) And (S[K + 1] In ['0'..'9'])) Then P := K;
      If P <= 1 Then P := N + 1;
      WrapL[NWrap] := Copy(S, 1, P - 1); Inc(NWrap);
      Delete(S, 1, P);
      While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
    End;
  End;
End;

Procedure DrawJournal;
Var K, N, Y, First : LongInt; L : Array[0..6] Of String[40];
Begin
  { les dernieres lignes du journal, coupees a 34 caracteres }
  N := 0;
  K := NLog - 1;
  While (K >= 0) And (N < 7) Do
  Begin
    Wrap(LogT[K], 34);
    First := NWrap - 1;
    While (First >= 0) And (N < 7) Do
    Begin
      L[N] := WrapL[First]; Inc(N);
      Dec(First);
    End;
    Dec(K);
  End;
  Y := 233 + (N - 1) * 15;
  For K := 0 To N - 1 Do
  Begin
    If K = 0 Then FbText(68, Y, L[K], C_BLACK, 1) Else FbText(68, Y, L[K], C_SHADOW, 1);
    Y := Y - 15;
  End;
End;

Function FitText(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then FitText := Copy(S, 1, N - 1) + '.' Else FitText := S;
End;

{ fiche de titre de propriete en (X, Y), 196 x 250 }
Procedure DrawDeed(I, X, Y : LongInt);
Var K, C, Tc, Yy, Cur_, R : LongInt; S, S2 : String;
  Procedure Row(L : String; V : LongInt; Hi : Boolean);
  Var T : String;
  Begin
    T := MStr(V);
    If Hi Then Rect(X + 6, Yy - 1, X + 189, Yy + 15, C_HILITE);
    FbText(X + 10, Yy, L, C_TEXT, 1);
    FbText(X + 186 - Length(T) * 8, Yy, T, C_TEXT, 1);
    Yy := Yy + 16;
  End;
Begin
  Rect(X + 4, Y + 4, X + 199, Y + 253, C_SHADOW);
  Rect(X, Y, X + 195, Y + 249, C_BLACK);
  Rect(X + 1, Y + 1, X + 194, Y + 248, C_CARD);
  Box(X + 4, Y + 4, X + 191, Y + 245, C_BLACK);
  Tc := C_BLACK;
  If SqKind[I] = SK_LOT Then
  Begin
    C := C_GRP + SqGrp[I] - 1;
    If (SqGrp[I] = 1) Or (SqGrp[I] = 3) Or (SqGrp[I] = 5) Or (SqGrp[I] = 7) Or (SqGrp[I] = 8) Then Tc := C_WHITE;
  End
  Else If SqKind[I] = SK_RAIL Then
  Begin
    C := C_BLACK; Tc := C_WHITE;
  End
  Else If SqKind[I] = SK_UTIL Then C := C_LGRAY
  Else If SqKind[I] = SK_CHANCE Then C := C_ORANGE
  Else If SqKind[I] = SK_CHEST Then C := C_SKY
  Else C := C_LGRAY;
  Rect(X + 6, Y + 6, X + 189, Y + 55, C);
  Box(X + 6, Y + 6, X + 189, Y + 55, C_BLACK);
  If IsProp(I) Then SmCenter(X + 98, Y + 10, 'TITRE DE PROPRIETE', Tc)
  Else SmCenter(X + 98, Y + 10, 'CASE DU PLATEAU', Tc);
  S := SqName[I];
  If Length(S) <= 22 Then FbCenter(X + 98, Y + 24, S, Tc)
  Else
  Begin
    Wrap(S, 22);
    FbCenter(X + 98, Y + 18, WrapL[0], Tc);
    If NWrap > 1 Then FbCenter(X + 98, Y + 34, WrapL[1], Tc);
  End;
  Yy := Y + 62;
  Case SqKind[I] Of
    SK_LOT :
      Begin
        If Owner[I] >= 0 Then Cur_ := Bld[I] Else Cur_ := -1;
        If (Cur_ = 0) And OwnsAll(Owner[I], SqGrp[I]) Then Cur_ := 9;
        Row('Loyer', RentT[I * 6], Cur_ = 0);
        Row('Groupe complet', RentT[I * 6] * 2, Cur_ = 9);
        Row('Avec 1 maison', RentT[I * 6 + 1], Cur_ = 1);
        For K := 2 To 4 Do Row('Avec ' + IStr(K) + ' maisons', RentT[I * 6 + K], Cur_ = K);
        Row('Avec un h'#147'tel', RentT[I * 6 + 5], Cur_ = 5);
        Rect(X + 10, Yy, X + 185, Yy, C_DGRAY);
        Yy := Yy + 3;
        FbText(X + 10, Yy, 'Maison : ' + MStr(HouseCost(I)), C_TEXT, 1); Yy := Yy + 16;
        FbText(X + 10, Yy, 'Hypoth'#138'que : ' + MStr(MortVal(I)), C_TEXT, 1); Yy := Yy + 16;
      End;
    SK_RAIL :
      Begin
        DrawLoco(X + 86, Yy, C_BLACK);
        Yy := Yy + 18;
        If Owner[I] >= 0 Then Cur_ := CountKind(Owner[I], SK_RAIL) Else Cur_ := 0;
        Row('1 gare', 25, Cur_ = 1);
        Row('2 gares', 50, Cur_ = 2);
        Row('3 gares', 100, Cur_ = 3);
        Row('4 gares', 200, Cur_ = 4);
        Rect(X + 10, Yy, X + 185, Yy, C_DGRAY);
        Yy := Yy + 4;
        FbText(X + 10, Yy, 'Hypoth'#138'que : ' + MStr(MortVal(I)), C_TEXT, 1); Yy := Yy + 34;
      End;
    SK_UTIL :
      Begin
        If I = 12 Then DrawBulb(X + 98, Yy + 6) Else DrawDrop(X + 98, Yy + 8);
        Yy := Yy + 22;
        FbText(X + 10, Yy, 'Une compagnie :', C_TEXT, 1); Yy := Yy + 16;
        FbText(X + 18, Yy, '4 fois les d'#130's', C_TEXT, 1); Yy := Yy + 20;
        FbText(X + 10, Yy, 'Les deux compagnies :', C_TEXT, 1); Yy := Yy + 16;
        FbText(X + 18, Yy, '10 fois les d'#130's', C_TEXT, 1); Yy := Yy + 20;
        Rect(X + 10, Yy, X + 185, Yy, C_DGRAY);
        Yy := Yy + 4;
        FbText(X + 10, Yy, 'Hypoth'#138'que : ' + MStr(MortVal(I)), C_TEXT, 1); Yy := Yy + 22;
      End;
  Else
    Begin
      Case SqKind[I] Of
        SK_GO : S := 'Chaque passage par le D'#130'part rapporte 200 $.';
        SK_CHANCE : S := 'Tirez une carte Hasard et suivez ses instructions.';
        SK_CHEST : S := 'Tirez une carte Coffre commun et suivez ses instructions.';
        SK_TAX : S := 'Payez ' + MStr(SqPrice[I]) + ' ' + #133 + ' la banque.';
        SK_JAIL : S := 'Simple visite, ou prison : payez 50 $, utilisez une carte ou faites un double pour sortir.';
        SK_PARK : S := 'Repos : il ne se passe rien sur cette case.';
        SK_GOJAIL : S := 'Allez directement en prison, sans passer par le D'#130'part.';
      End;
      Wrap(S, 22);
      For K := 0 To NWrap - 1 Do
      Begin
        FbText(X + 12, Yy + 8, WrapL[K], C_TEXT, 1);
        Yy := Yy + 17;
      End;
    End;
  End;
  { proprietaire }
  If IsProp(I) Then
  Begin
    Yy := Y + 211;
    Rect(X + 6, Yy - 1, X + 189, Yy + 32, C_LGRAY);
    If Owner[I] >= 0 Then
    Begin
      DrawPawn(X + 10, Yy + 1, PPawn[Owner[I]], PPawn[Owner[I]], 1);
      FbText(X + 30, Yy, FitText(PName[Owner[I]], 19), C_TEXT, 1);
      If Mort[I] <> 0 Then S2 := 'HYPOTH'#144'QU'#144'E'
      Else If (SqKind[I] = SK_UTIL) Then S2 := 'Loyer : ' + IStr(RentOf(I, 1)) + ' x d'#130's'
      Else S2 := 'Loyer : ' + MStr(RentOf(I, 7));
      If Mort[I] <> 0 Then R := C_RED Else R := C_TEXT;
      FbText(X + 30, Yy + 16, S2, R, 1);
    End
    Else
    Begin
      FbText(X + 12, Yy, ' ' + #133 + ' vendre', C_TEXT, 1);
      FbText(X + 12, Yy + 16, ' Prix : ' + MStr(SqPrice[I]), C_TEXT, 1);
    End;
  End;
End;

{ carte Hasard ou Coffre commun tiree }
Procedure DrawDrawnCard(X, Y : LongInt);
Var K, C, C2, Yy : LongInt; S : String;
Begin
  If CardDeck = 0 Then
  Begin
    C := C_ORANGE; C2 := C_ORANGE2;
  End
  Else
  Begin
    C := C_SKY; C2 := C_SKY2;
  End;
  Rect(X + 4, Y + 4, X + 243, Y + 163, C_SHADOW);
  Rect(X, Y, X + 239, Y + 159, C_BLACK);
  Rect(X + 1, Y + 1, X + 238, Y + 158, C_CARD);
  Rect(X + 4, Y + 4, X + 235, Y + 31, C);
  Box(X + 4, Y + 4, X + 235, Y + 31, C2);
  If CardDeck = 0 Then
  Begin
    DrawQMark(X + 12, Y + 9, 1, C_WHITE);
    FbCenter(X + 120, Y + 10, 'HASARD', C_WHITE);
  End
  Else
  Begin
    DrawChest(X + 10, Y + 10);
    FbCenter(X + 120, Y + 10, 'COFFRE COMMUN', C_WHITE);
  End;
  S := CardText(CardDeck, CardNo, 0) + ' ' + CardText(CardDeck, CardNo, 1);
  Wrap(S, 27);
  Yy := Y + 40;
  For K := 0 To NWrap - 1 Do
    If K < 6 Then
    Begin
      FbCenter(X + 120, Yy, WrapL[K], C_TEXT);
      Yy := Yy + 16;
    End;
  If IsHuman(Cur) Then SmCenter(X + 120, Y + 148, 'CLIQUEZ OU APPUYEZ SUR ESPACE', C_DGRAY);
End;

{ info-bulle : nom complet de la case survolee }
Procedure DrawTip(I : LongInt);
Var X1, Y1, X2, Y2, W, H, X, Y : LongInt; S, S2 : String;
Begin
  CellRect(I, X1, Y1, X2, Y2);
  S := SqName[I];
  S2 := '';
  If IsProp(I) Then
  Begin
    If Owner[I] < 0 Then S2 := 'Prix ' + MStr(SqPrice[I]) + ' - ' + #133 + ' vendre'
    Else If Mort[I] <> 0 Then S2 := PName[Owner[I]] + ' - hypoth'#130'qu'#130'e'
    Else If SqKind[I] = SK_UTIL Then S2 := PName[Owner[I]] + ' - ' + IStr(RentOf(I, 1)) + ' x d'#130's'
    Else S2 := PName[Owner[I]] + ' - loyer ' + MStr(RentOf(I, 7));
  End
  Else If SqKind[I] = SK_TAX Then S2 := 'Payez ' + MStr(SqPrice[I]);
  W := MaxI(Length(S), Length(S2)) * 8 + 10;
  If S2 <> '' Then H := 38 Else H := 22;
  Case Side(I) Of
    0 : Begin X := (X1 + X2) Div 2 - W Div 2; Y := Y1 - H - 4; End;
    1 : Begin X := X2 + 4; Y := (Y1 + Y2) Div 2 - H Div 2; End;
    2 : Begin X := (X1 + X2) Div 2 - W Div 2; Y := Y2 + 4; End;
    3 : Begin X := X1 - W - 4; Y := (Y1 + Y2) Div 2 - H Div 2; End;
  Else
    Begin
      If X1 < 100 Then X := X2 + 4 Else X := X1 - W - 4;
      If Y1 < 100 Then Y := Y2 + 4 Else Y := Y1 - H - 4;
    End;
  End;
  If X < 54 Then X := 54;
  If X + W > 354 Then X := 354 - W;
  If Y < 54 Then Y := 54;
  If Y + H > 354 Then Y := 354 - H;
  Rect(X + 2, Y + 2, X + W + 1, Y + H + 1, C_SHADOW);
  Rect(X, Y, X + W - 1, Y + H - 1, C_BLACK);
  Rect(X + 1, Y + 1, X + W - 2, Y + H - 2, C_TIP);
  FbText(X + 5, Y + 3, S, C_BLACK, 1);
  If S2 <> '' Then FbText(X + 5, Y + 19, S2, C_SHADOW, 1);
End;

Procedure RenderBoard;
Var K, Dx, Dy, X, Y : LongInt; S : String;
Begin
  Move(BBack, Fb, SizeOf(Fb));
  Target(0);
  For K := 0 To 39 Do
    If IsProp(K) Then DrawOwnership(K);
  If (HoverCell >= 0) And (HoverCell <> SelCell) Then HiliteCell(HoverCell, C_WHITE, 1);
  If SelCell >= 0 Then HiliteCell(SelCell, C_SEL, 2);
  DrawPawns;
  { des }
  If Phase = PH_ROLL Then
  Begin
    Dx := Rnd(5) - 2; Dy := Rnd(5) - 2;
    DrawDie(160 + Dx, 186 + Dy, AnimD1, 32);
    DrawDie(214 - Dx, 186 - Dy, AnimD2, 32);
  End
  Else
  Begin
    DrawDie(160, 186, Dice1, 32);
    DrawDie(214, 186, Dice2, 32);
  End;
  DrawJournal;
  { fiche, carte tiree, fin de partie }
  If (Phase = PH_CARD) And (ShowCard = 0) Then DrawDrawnCard(84, 126)
  Else If SelCell >= 0 Then DrawDeed(SelCell, 106, 79)
  Else If Phase = PH_OVER Then
  Begin
    Rect(86, 168, 326, 240, C_BLACK);
    Rect(87, 169, 325, 239, C_NAVY);
    Box(90, 172, 322, 236, C_GOLD);
    If NetStopped <> 0 Then FbCenter(206, 178, 'PARTIE INTERROMPUE', C_GOLD)
    Else FbCenter(206, 178, 'PARTIE TERMIN'#144'E', C_GOLD);
    If (Winner >= 0) And (Winner < NP) Then
    Begin
      S := 'Gagnant : ' + PName[Winner];
      DrawPawn(100, 199, PPawn[Winner], PPawn[Winner], 2);
      FbText(136, 198, S, C_WHITE, 1);
      FbText(136, 216, 'Fortune : ' + MStr(NetWorth(Winner)), C_WHITE, 1);
    End;
  End;
  If (HoverCell >= 0) And (HoverCell <> SelCell) And Not ((Phase = PH_CARD) And (ShowCard = 0)) Then DrawTip(HoverCell);
  X := 0; Y := 0;
End;

{ ==================================================================== }
{ Le panneau des joueurs                                                }
{ ==================================================================== }

Const
  NBtn = 5;
  BtnX : Array[0..4] Of LongInt = (2, 2, 104, 2, 104);
  BtnY : Array[0..4] Of LongInt = (269, 295, 295, 321, 321);
  BtnW : Array[0..4] Of LongInt = (199, 97, 97, 97, 97);
  BtnCap : Array[0..4] Of String[16] = ('Lancer les d'#130's', 'Fin du tour', 'Construire', 'Hypoth'#138'ques',
    #144'changer');
  RowH = 38; RowY0 = 20;

Function HumanTurn : Boolean;
Begin
  HumanTurn := (Phase <> PH_NONE) And (Phase <> PH_OVER) And (Cur < NP) And IsHuman(Cur) And (PBroke[Cur] = 0) And
               Not IsRemote(Cur);
End;

Function BtnOn(B : LongInt) : Boolean;
Begin
  Case B Of
    0 : BtnOn := HumanTurn And (Phase = PH_START);
    1 : BtnOn := HumanTurn And (Phase = PH_END);
  Else
    BtnOn := HumanTurn And ((Phase = PH_START) Or (Phase = PH_END));
  End;
End;

Procedure PanelButton(B : LongInt);
Var X, Y, C, W : LongInt;
Begin
  X := BtnX[B]; Y := BtnY[B]; W := BtnW[B];
  Rect(X, Y, X + W, Y + 22, C_BTN);
  If BtnHot = B Then
  Begin
    Bevel(X, Y, X + W, Y + 22, C_BTND, C_BTNL);
    Box(X - 1, Y - 1, X + W + 1, Y + 23, C_BLACK);
  End
  Else
  Begin
    Bevel(X, Y, X + W, Y + 22, C_BTNL, C_BLACK);
    Bevel(X + 1, Y + 1, X + W - 1, Y + 21, C_BTN, C_BTND);
  End;
  If BtnOn(B) Then C := C_BLACK Else C := C_BTND;
  If (B = 0) And BtnOn(0) And (PJail[Cur] <> 0) Then
    FbCenter(X + W Div 2 + 1, Y + 4, 'Tenter un double', C)
  Else FbCenter(X + W Div 2 + 1, Y + 4, BtnCap[B], C);
End;

Procedure RenderPanel;
Var K, Y, X, Q, C, I, N : LongInt; S : String;
Begin
  Target(1);
  Rect(0, 0, PW - 1, PH - 1, C_PANEL);
  { titre }
  Rect(0, 0, PW - 1, 17, C_HEAD);
  FbText(6, 1, 'Joueurs', C_HEADT, 1);
  S := 'Tour ' + IStr(Rounds + 1);
  If LimKind[Limit] = 2 Then S := S + '/' + IStr(LimVal[Limit]);
  FbText(PW - 6 - Length(S) * 8, 1, S, C_HEADT, 1);
  For K := 0 To MaxP - 1 Do
  Begin
    Y := RowY0 + K * RowH;
    If K >= NP Then
    Begin
      Rect(2, Y + 1, PW - 3, Y + RowH - 2, C_MID);
      Continue;
    End;
    If PBroke[K] <> 0 Then C := C_MID
    Else If (K = Cur) And (Phase <> PH_OVER) Then C := C_HILITE
    Else C := C_LGRAY;
    Rect(2, Y + 1, PW - 3, Y + RowH - 2, C);
    Bevel(2, Y + 1, PW - 3, Y + RowH - 2, C_WHITE, C_DGRAY);
    If (K = Cur) And (Phase <> PH_OVER) And (PBroke[K] = 0) Then Box(1, Y, PW - 2, Y + RowH - 1, C_BLACK);
    DrawPawn(4, Y + 5, PPawn[K], PPawn[K], 2);
    If PBroke[K] <> 0 Then
    Begin
      FbText(36, Y + 2, FitText(PName[K], 13), C_DGRAY, 1);
      SmText(36, Y + 22, 'FAILLITE - ' + IStr(PRank[K]) + 'E PLACE', C_DRED, 1);
      Continue;
    End;
    FbText(36, Y + 2, FitText(PName[K], 12), C_BLACK, 1);
    S := MStr(PCash[K]);
    If PCash[K] < 100 Then C := C_RED Else C := C_DGREEN;
    FbText(PW - 6 - Length(S) * 8, Y + 2, S, C, 1);
    { carte des proprietes (dans l'ordre du plateau) }
    X := 36; N := 0;
    For I := 0 To 39 Do
      If IsProp(I) Then
      Begin
        If SqKind[I] = SK_LOT Then Q := C_GRP + SqGrp[I] - 1
        Else If SqKind[I] = SK_RAIL Then Q := C_BLACK
        Else Q := C_DGRAY;
        If Owner[I] = K Then
        Begin
          Rect(X, Y + 19, X + 4, Y + 25, Q);
          If Mort[I] <> 0 Then
          Begin
            Pix(X + 1, Y + 20, C_WHITE); Pix(X + 3, Y + 20, C_WHITE); Pix(X + 2, Y + 22, C_WHITE);
            Pix(X + 1, Y + 24, C_WHITE); Pix(X + 3, Y + 24, C_WHITE);
          End;
          If Bld[I] = 5 Then Rect(X, Y + 26, X + 4, Y + 27, C_HOTEL)
          Else If Bld[I] > 0 Then Rect(X + 1, Y + 26, X + 3, Y + 27, C_HOUSE);
        End
        Else
        Begin
          Box(X, Y + 19, X + 4, Y + 25, C_MID);
        End;
        X := X + 6; Inc(N);
      End;
    { type de joueur, prison, cartes }
    Case PType[K] Of
      PT_HUMAN : S := 'HUMAIN';
      PT_EASY : S := 'ORDINATEUR FACILE';
      PT_NORMAL : S := 'ORDINATEUR NORMAL';
    Else
      S := 'ORDINATEUR DIFFICILE';
    End;
    If (NetOn <> 0) And (PNet[K] >= 0) Then
    Begin
      If PNet[K] = NetMe Then S := 'VOUS - EN LIGNE' Else S := 'EN LIGNE';
    End
    Else If PLeft[K] <> 0 Then S := 'PARTI - ORDINATEUR';
    SmText(36, Y + 30, S, C_DGRAY, 1);
    X := PW - 6;
    If PJail[K] <> 0 Then
    Begin
      X := X - SmWidth('PRISON');
      SmText(X, Y + 30, 'PRISON', C_RED, 1);
      X := X - 4;
    End;
    If JailCards(K) > 0 Then
    Begin
      Rect(X - 9, Y + 28, X - 1, Y + 35, C_BLACK);
      Rect(X - 8, Y + 29, X - 2, Y + 34, C_ORANGE);
      SmText(X - 6, Y + 30, 'S', C_WHITE, 1);
    End;
  End;
  { actions }
  Y := RowY0 + MaxP * RowH;
  Rect(0, Y, PW - 1, Y, C_DGRAY);
  If (Phase = PH_OVER) Then S := 'Partie termin'#130'e'
  Else If Phase = PH_NONE Then S := ''
  Else If HumanTurn And (NetOn <> 0) Then S := 'A vous de jouer !'
  Else If HumanTurn Then S := 'Votre tour, ' + PName[Cur]
  Else S := 'Au tour de ' + PName[Cur];
  FbText(4, Y + 2, FitText(S, 25), C_BLACK, 1);
  For K := 0 To NBtn - 1 Do PanelButton(K);
  { case choisie ou survolee }
  Y := 349;
  Rect(2, Y, PW - 3, PH - 2, C_WHITE);
  Bevel(2, Y, PW - 3, PH - 2, C_DGRAY, C_WHITE);
  I := HoverCell;
  If I < 0 Then I := SelCell;
  If I < 0 Then I := PPos[Cur];
  If (I >= 0) And (I < 40) Then
  Begin
    If SqKind[I] = SK_LOT Then Rect(4, Y + 2, 9, PH - 4, C_GRP + SqGrp[I] - 1);
    FbText(12, Y + 3, FitText(SqName[I], 23), C_BLACK, 1);
    If IsProp(I) Then
    Begin
      S := 'Prix ' + MStr(SqPrice[I]);
      If SqKind[I] = SK_LOT Then S := S + ' (m. ' + MStr(HouseCost(I)) + ')';
      FbText(12, Y + 20, FitText(S, 23), C_SHADOW, 1);
      If Owner[I] < 0 Then S := #133' vendre'
      Else
      Begin
        S := PName[Owner[I]];
        If Mort[I] <> 0 Then S := S + ' (hyp.)'
        Else If Bld[I] = 5 Then S := S + ', h'#147'tel'
        Else If Bld[I] > 0 Then S := S + ', ' + IStr(Bld[I]) + ' m.';
      End;
      FbText(12, Y + 37, FitText(S, 23), C_SHADOW, 1);
    End
    Else If SqKind[I] = SK_TAX Then FbText(12, Y + 20, 'Payez ' + MStr(SqPrice[I]), C_SHADOW, 1);
  End;
End;

Function BtnAt(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  BtnAt := -1;
  For K := 0 To NBtn - 1 Do
    If (X >= BtnX[K]) And (X <= BtnX[K] + BtnW[K]) And (Y >= BtnY[K]) And (Y <= BtnY[K] + 22) Then BtnAt := K;
End;

{ ==================================================================== }
{ Fenetre : affichage                                                   }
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

Procedure BlitBoard(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := OX; P[1] := CH - OY - BH; P[2] := OX + BW; P[3] := CH - OY;
  P[4] := 0; P[5] := 0; P[6] := BW; P[7] := BH;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure BlitPanel(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := PX0; P[1] := CH - OY - PH; P[2] := PX0 + PW; P[3] := CH - OY;
  P[4] := 0; P[5] := 0; P[6] := PW; P[7] := PH;
  Dummy := GpiDrawBits(H, LongInt(@Pb), LongInt(@BmiP), 4, LongInt(@P), $CC, 0);
End;

Function StatusText : String;
Var S : String;
Begin
  S := Msg;
  If (Phase <> PH_NONE) And (LimKind[Limit] = 1) And (Phase <> PH_OVER) Then
    S := S + '   [' + TimeStr(MaxI(0, LimVal[Limit] * 60000 - GameMs)) + ' restantes]';
  StatusText := S;
End;

Procedure DrawStatus;
Var S : String;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  S := StatusText;
  LastMsg := S;
  OutTxt(8, CH - 19, Copy(S, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 23, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  Edge(PX0 - 2, OY - 2, PX0 + PW + 1, OY + PH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(PX0 - 1, OY - 1, PX0 + PW, OY + PH, CLR_BLACK, CLR_PALEGRAY);
  RenderBoard;
  RenderPanel;
  BlitBoard(Hps);
  BlitPanel(Hps);
  DrawStatus;
  NeedDraw := 0; PanelDirty := 0;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ mise a jour hors de WM_PAINT : plateau, panneau, barre d'etat }
Procedure Refresh;
Begin
  If (Client = 0) Or (TestMode <> 0) Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  RenderBoard;
  BlitBoard(Hps);
  RenderPanel;
  BlitPanel(Hps);
  If StatusText <> LastMsg Then DrawStatus;
  NeedDraw := 0; PanelDirty := 0;
  Dummy := WinReleasePS(Hps);
End;


{ ==================================================================== }
{ Boites de dialogue (modeles DLGTEMPLATE construits en memoire)        }
{ ==================================================================== }

Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';

Const
  DK_NEW = 1; DK_BUY = 2; DK_AUCT = 3; DK_MANAGE = 4; DK_TRADE = 5; DK_JAIL = 6; DK_DEBT = 7; DK_VIEW = 8;
  DK_CHAT = 9;
  MaxDI = 64;
  { identificateurs des controles }
  ID_TYPE = 200; ID_NAME = 210; ID_PAWN = 220; ID_LIMIT = 230;
  ID_BUYMORT = 300;
  ID_BID = 400; ID_P10 = 401; ID_P50 = 402; ID_P100 = 403; ID_AUINFO = 404;
  ID_MLIST = 500; ID_MINFO = 501; ID_MCASH = 502; ID_MBUILD = 510; ID_MSELL = 511; ID_MMORT = 512; ID_MLIFT = 513;
  ID_TPART = 600; ID_TLA = 610; ID_TCA = 611; ID_TTA = 612; ID_TKA = 613;
  ID_TLB = 620; ID_TCB = 621; ID_TTB = 622; ID_TKB = 623; ID_TSTAT = 630; ID_THEADB = 631; ID_TEVAL = 632;
  ID_JPAY = 700; ID_JCARD = 701;
  ID_DMANAGE = 800; ID_DBROKE = 801;
  ID_VLIST = 900;
  ID_CHAT = 950;

Var
  DtB : Array[0..16383] Of Byte;
  DN, DlgKind, DlgHw, DlgPX, DlgPY, DlgP, DlgSq, DlgAmt, DlgCred, DlgBid, DlgLead, DlgRes : LongInt;
  DCls, DSt, DX, DY, DW, DH, DId, DLim : Array[0..MaxDI - 1] Of LongInt;
  DTxt : Array[0..MaxDI - 1] Of String;
  { liste de la boite de gestion et de l'echange }
  LstSq, LstA, LstB : Array[0..39] Of LongInt;
  LstN, LstNA, LstNB : LongInt;
  TrPart : Array[0..MaxP - 1] Of LongInt;
  NTrPart : LongInt;
  { visionneuse de texte }
  ViewL : Array[0..399] Of String[80];
  NView : LongInt;
  TmpZ : Array[0..299] Of Byte;

Procedure DlgNew(T : String; W, H : LongInt);
Begin
  DN := 1;
  DCls[0] := WCC_FRAME; DTxt[0] := T; DW[0] := W; DH[0] := H; DId[0] := 100;
  DSt[0] := WS_VISIBLE Or FS_DLGBORDER; DLim[0] := 0;
  DlgPX := -1; DlgPY := -1;
End;

Procedure DlgAdd(Cls : LongInt; T : String; St, X, Y, W, H, Id : LongInt);
Begin
  If DN >= MaxDI Then Exit;
  DCls[DN] := Cls; DTxt[DN] := T; DSt[DN] := St Or WS_VISIBLE;
  DX[DN] := X; DY[DN] := Y; DW[DN] := W; DH[DN] := H; DId[DN] := Id; DLim[DN] := 0;
  Inc(DN);
End;

Procedure DText(T : String; X, Y, W, H, Id : LongInt);
Begin
  DlgAdd(WCC_STATIC, T, SS_TEXT Or DT_WORDBREAK, X, Y, W, H, Id);
End;

Procedure DButton(T : String; X, Y, W, Id : LongInt; Def : Boolean);
Var St : LongInt;
Begin
  St := WS_TABSTOP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  DlgAdd(WCC_BUTTON, T, St, X, Y, W, 26, Id);
End;

Procedure DEntry(T : String; X, Y, W, Id, Lim : LongInt);
Begin
  DlgAdd(WCC_ENTRY, T, WS_TABSTOP Or ES_MARGIN Or ES_AUTOSCROLL, X, Y, W, 20, Id);
  DLim[DN - 1] := Lim;
End;

Procedure DCombo(X, Y, W, Id : LongInt);
Begin
  DlgAdd(WCC_COMBO, '', WS_TABSTOP Or CBS_DROPDOWNLIST, X, Y, W, 22, Id);
End;

Procedure DList(X, Y, W, H, Id : LongInt);
Begin
  DlgAdd(WCC_LIST, '', WS_TABSTOP, X, Y, W, H, Id);
End;

Procedure DCheck(T : String; X, Y, W, Id : LongInt);
Begin
  DlgAdd(WCC_BUTTON, T, WS_TABSTOP Or BS_AUTOCHECKBOX, X, Y, W, 20, Id);
End;

Procedure DGroup(T : String; X, Y, W, H : LongInt);
Begin
  DlgAdd(WCC_STATIC, T, SS_GROUPBOX, X, Y, W, H, 99);
End;

{ ecriture du modele ; position de la boite a l'ecran (unites de 2 points) }
Procedure DlgBuild;
Var A, K, Off, FcOff, L, Sx, Sy, Wt, Ht, Fx, Fy, Fw, Fh : LongInt; Swp : Array[0..8] Of LongInt; S : String;
  Procedure It(K, NCh, Cls, TOff, TLen, St, X, Y, Cx, Cy, Id, Ctl : LongInt);
  Begin
    A := LongInt(@DtB) + 14 + K * 30;
    WrW(A, 0); WrW(A + 2, NCh); WrW(A + 4, 0); WrW(A + 6, Cls); WrW(A + 8, TLen); WrW(A + 10, TOff);
    WrL(A + 12, St); WrW(A + 16, X); WrW(A + 18, Y); WrW(A + 20, Cx); WrW(A + 22, Cy); WrW(A + 24, Id);
    WrW(A + 26, $FFFF); WrW(A + 28, Ctl);
  End;
Begin
  FillChar(DtB, SizeOf(DtB), 0);
  Off := 14 + DN * 30;
  FcOff := Off;
  WrW(LongInt(@DtB) + Off, 10); WrL(LongInt(@DtB) + Off + 2, FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER);
  Off := Off + 10;
  { position : centree sur la fenetre principale, ou a un point du client }
  Sx := WinQuerySysValue(HWND_DESKTOP, 20); Sy := WinQuerySysValue(HWND_DESKTOP, 21);
  Wt := DW[0] + 6; Ht := DH[0] + 26;
  For K := 0 To 8 Do Swp[K] := 0;
  Dummy := WinQueryWindowPos(Frame, LongInt(@Swp));
  Fx := Swp[4]; Fy := Swp[3]; Fw := Swp[2]; Fh := Swp[1];
  If Fw <= 0 Then
  Begin
    Fx := 0; Fy := 0; Fw := Sx; Fh := Sy;
  End;
  If DlgPX < 0 Then
  Begin
    Fx := Fx + (Fw - Wt) Div 2;
    Fy := Fy + (Fh - Ht) Div 2;
  End
  Else
  Begin
    Fx := Fx + 3 + DlgPX;
    Fy := Fy + 3 + CH - DlgPY - Ht;
  End;
  If Fx + Wt > Sx Then Fx := Sx - Wt;
  If Fy + Ht > Sy Then Fy := Sy - Ht;
  If Fx < 0 Then Fx := 0;
  If Fy < 0 Then Fy := 0;
  It(0, DN - 1, WCC_FRAME, 0, 0, DSt[0], Fx Div 2, Fy Div 2, Wt Div 2, Ht Div 2, DId[0], FcOff);
  For K := 1 To DN - 1 Do
  Begin
    L := $FFFF;
    If DCls[K] = WCC_ENTRY Then
    Begin
      L := Off;
      WrW(LongInt(@DtB) + Off, 8); WrW(LongInt(@DtB) + Off + 2, MaxI(DLim[K], 1));
      Off := Off + 8;
    End;
    It(K, 0, DCls[K], 0, 0, DSt[K], (3 + DX[K]) Div 2, (3 + DH[0] - DY[K] - DH[K]) Div 2, DW[K] Div 2, DH[K] Div 2,
       DId[K], L);
  End;
  { textes }
  For K := 0 To DN - 1 Do
  Begin
    S := DTxt[K];
    A := LongInt(@DtB) + 14 + K * 30;
    WrW(A + 8, Length(S)); WrW(A + 10, Off);
    PutZ(LongInt(@DtB) + Off, S);
    Off := Off + Length(S) + 1;
  End;
  WrW(LongInt(@DtB), Off); WrW(LongInt(@DtB) + 2, 0); WrW(LongInt(@DtB) + 4, 850); WrW(LongInt(@DtB) + 6, 14);
  { focus initial : le bouton par defaut, s'il y en a un }
  L := $FFFF;
  For K := DN - 1 DownTo 1 Do
    If (DCls[K] = WCC_BUTTON) And ((DSt[K] And BS_DEFAULT) <> 0) Then L := K;
  WrW(LongInt(@DtB) + 8, 1); WrW(LongInt(@DtB) + 10, L); WrW(LongInt(@DtB) + 12, 0);
End;

{ outils pour les controles de la boite ouverte }
Procedure SetTxt(Id : LongInt; S : String);
Begin
  PutZ(LongInt(@TmpZ), S);
  Dummy := WinSetDlgItemText(DlgHw, Id, LongInt(@TmpZ));
End;

Function GetTxt(Id : LongInt) : String;
Begin
  TmpZ[0] := 0;
  Dummy := WinQueryDlgItemText(DlgHw, Id, 255, LongInt(@TmpZ));
  GetTxt := GetZ(LongInt(@TmpZ));
End;

Procedure Enable(Id : LongInt; On : Boolean);
Begin
  Dummy := WinEnableWindow(WinWindowFromID(DlgHw, Id), Ord(On));
End;

Procedure DLIns(Id : LongInt; S : String);
Begin
  PutZ(LongInt(@TmpZ), S);
  Dummy := WinSendDlgItemMsg(DlgHw, Id, LM_INSERTITEM, -1, LongInt(@TmpZ));
End;

Procedure DLSet(Id, Ix : LongInt; S : String);
Begin
  PutZ(LongInt(@TmpZ), S);
  Dummy := WinSendDlgItemMsg(DlgHw, Id, LM_SETITEMTEXT, Ix, LongInt(@TmpZ));
End;

Function DLSel(Id : LongInt) : LongInt;
Begin
  DLSel := WinSendDlgItemMsg(DlgHw, Id, LM_QUERYSELECTION, -1, 0);
End;

Procedure DLPick(Id, Ix : LongInt);
Begin
  If Ix >= 0 Then Dummy := WinSendDlgItemMsg(DlgHw, Id, LM_SELECTITEM, Ix, 1);
End;

Procedure DLClr(Id : LongInt);
Begin
  Dummy := WinSendDlgItemMsg(DlgHw, Id, LM_DELETEALL, 0, 0);
End;

Function Checked(Id : LongInt) : Boolean;
Begin
  Checked := WinSendDlgItemMsg(DlgHw, Id, BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure SetCheck(Id : LongInt; On : Boolean);
Begin
  Dummy := WinSendDlgItemMsg(DlgHw, Id, BM_SETCHECK, Ord(On), 0);
End;

Function DMsg(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  DMsg := WinMessageBox(HWND_DESKTOP, DlgHw, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

{ ---------- textes des listes ---------- }

Function ShortName(Sq, N : LongInt) : String;
Begin
  ShortName := FitText(SqName[Sq], N);
End;

Function BldText(Sq : LongInt) : String;
Begin
  If Bld[Sq] = 5 Then BldText := 'h'#147'tel'
  Else If Bld[Sq] = 1 Then BldText := '1 maison'
  Else If Bld[Sq] > 1 Then BldText := IStr(Bld[Sq]) + ' maisons'
  Else BldText := '';
End;

Function ManageLine(Sq : LongInt) : String;
Var S : String;
Begin
  S := ShortName(Sq, 24);
  While Length(S) < 25 Do S := S + ' ';
  If Mort[Sq] <> 0 Then S := S + 'hypoth.'
  Else If Bld[Sq] > 0 Then S := S + BldText(Sq)
  Else If (SqKind[Sq] = SK_LOT) And OwnsAll(Owner[Sq], SqGrp[Sq]) Then S := S + 'groupe'
  Else S := S + '-';
  ManageLine := S;
End;

Procedure ManageInfo;
Var Ix, Sq, W : LongInt; S : String;
Begin
  Ix := DLSel(ID_MLIST);
  SetTxt(ID_MCASH, 'Argent : ' + MStr(PCash[DlgP]) + '. Banque : ' + IStr(HouseBank) + ' maisons, ' +
         IStr(HotelBank) + ' h'#147'tels.');
  If (Ix < 0) Or (Ix >= LstN) Then
  Begin
    SetTxt(ID_MINFO, 'Choisissez une propri'#130't'#130' dans la liste.');
    Enable(ID_MBUILD, False); Enable(ID_MSELL, False); Enable(ID_MMORT, False); Enable(ID_MLIFT, False);
    Exit;
  End;
  Sq := LstSq[Ix];
  S := SqName[Sq] + '. ';
  If SqKind[Sq] = SK_LOT Then
  Begin
    S := S + 'Maison : ' + MStr(HouseCost(Sq)) + ' (revente ' + MStr(HouseCost(Sq) Div 2) + '). ';
    W := BuildWhy(DlgP, Sq);
    If W <> 0 Then S := S + BuildWhyText(W) + ' ';
  End;
  If Mort[Sq] <> 0 Then S := S + 'Lever l''hypoth'#138'que : ' + MStr(UnmortCost(Sq)) + '.'
  Else S := S + 'Hypoth'#138'que : ' + MStr(MortVal(Sq)) + '.';
  SetTxt(ID_MINFO, S);
  Enable(ID_MBUILD, CanBuild(DlgP, Sq));
  Enable(ID_MSELL, CanSell(DlgP, Sq));
  Enable(ID_MMORT, CanMortgage(DlgP, Sq));
  Enable(ID_MLIFT, CanUnmort(DlgP, Sq));
  If SelCell <> Sq Then
  Begin
    SelCell := Sq;
    Refresh;
  End;
End;

Procedure ManageFill;
Var K, Ix : LongInt;
Begin
  Ix := DLSel(ID_MLIST);
  DLClr(ID_MLIST);
  LstN := 0;
  For K := 0 To 39 Do
    If (Owner[K] = DlgP) And IsProp(K) Then
    Begin
      LstSq[LstN] := K; Inc(LstN);
      DLIns(ID_MLIST, ManageLine(K));
    End;
  If (Ix < 0) And (LstN > 0) Then Ix := 0;
  If Ix >= LstN Then Ix := LstN - 1;
  DLPick(ID_MLIST, Ix);
  ManageInfo;
End;

Procedure ManageRefresh;
Var K : LongInt;
Begin
  For K := 0 To LstN - 1 Do DLSet(ID_MLIST, K, ManageLine(LstSq[K]));
  ManageInfo;
  PanelDirty := 1;
  Refresh;
End;

{ ---------- echange ---------- }

Function TrLine(Sq : LongInt; On : Boolean) : String;
Var S : String;
Begin
  If On Then S := '[X] ' Else S := '[ ] ';
  S := S + ShortName(Sq, 24);
  If Mort[Sq] <> 0 Then S := S + ' (h)';
  TrLine := S;
End;

Procedure TradeFillA;
Var K : LongInt;
Begin
  DLClr(ID_TLA);
  LstNA := 0;
  For K := 0 To 39 Do
    If (Owner[K] = TrA) And Tradable(K) Then
    Begin
      LstA[LstNA] := K; Inc(LstNA);
      DLIns(ID_TLA, TrLine(K, TrGive[K] <> 0));
    End;
  If LstNA = 0 Then DLIns(ID_TLA, '(aucune propri'#130't'#130')');
  Enable(ID_TKA, JailCards(TrA) > 0);
End;

Procedure TradeFillB;
Var K : LongInt;
Begin
  DLClr(ID_TLB);
  LstNB := 0;
  For K := 0 To 39 Do
  Begin
    TrGet[K] := 0;
    If (Owner[K] = TrB) And Tradable(K) Then
    Begin
      LstB[LstNB] := K; Inc(LstNB);
      DLIns(ID_TLB, TrLine(K, False));
    End;
  End;
  If LstNB = 0 Then DLIns(ID_TLB, '(aucune propri'#130't'#130')');
  SetCheck(ID_TKB, False);
  Enable(ID_TKB, JailCards(TrB) > 0);
  SetTxt(ID_THEADB, PName[TrB] + ' donne (' + MStr(PCash[TrB]) + ') :');
End;

Procedure TradeToggle(Side : LongInt);
Var Ix, Sq : LongInt;
Begin
  If Side = 0 Then
  Begin
    Ix := DLSel(ID_TLA);
    If (Ix < 0) Or (Ix >= LstNA) Then Exit;
    Sq := LstA[Ix];
    TrGive[Sq] := 1 - TrGive[Sq];
    DLSet(ID_TLA, Ix, TrLine(Sq, TrGive[Sq] <> 0));
  End
  Else
  Begin
    Ix := DLSel(ID_TLB);
    If (Ix < 0) Or (Ix >= LstNB) Then Exit;
    Sq := LstB[Ix];
    TrGet[Sq] := 1 - TrGet[Sq];
    DLSet(ID_TLB, Ix, TrLine(Sq, TrGet[Sq] <> 0));
  End;
End;

{ lire les montants et les cartes de la boite d'echange }
Function TradeRead : Boolean;
Var A, B : LongInt;
Begin
  TradeRead := False;
  A := NumOf(GetTxt(ID_TCA)); B := NumOf(GetTxt(ID_TCB));
  If GetTxt(ID_TCA) = '' Then A := 0;
  If GetTxt(ID_TCB) = '' Then B := 0;
  If (A < 0) Or (B < 0) Then Exit;
  TrCashA := A; TrCashB := B;
  TrCardA := Ord(Checked(ID_TKA)); TrCardB := Ord(Checked(ID_TKB));
  TradeRead := True;
End;

{ ---------- procedure commune des boites ---------- }

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Id, Cd, K, V : LongInt; S : String;
Begin
  DlgProc := 0;
  DlgHw := H;
  Case Msg Of
    WM_INITDLG :
      Begin
        Case DlgKind Of
          DK_NEW :
            Begin
              For K := 0 To MaxP - 1 Do
              Begin
                DLIns(ID_TYPE + K, 'Absent'); DLIns(ID_TYPE + K, 'Humain');
                DLIns(ID_TYPE + K, 'Ordinateur facile'); DLIns(ID_TYPE + K, 'Ordinateur normal');
                DLIns(ID_TYPE + K, 'Ordinateur difficile');
                DLPick(ID_TYPE + K, NgType[K] + 1);
                For V := 0 To 5 Do DLIns(ID_PAWN + K, PawnName[V]);
                DLPick(ID_PAWN + K, NgPawn[K]);
                SetTxt(ID_NAME + K, NgName[K]);
              End;
              For K := 0 To 6 Do DLIns(ID_LIMIT, LimName[K]);
              DLPick(ID_LIMIT, NgLimit);
              { en ligne : les places des joueurs du salon sont fixees }
              If NetOn <> 0 Then
                For K := 0 To NetCfgN - 1 Do
                Begin
                  Enable(ID_TYPE + K, False);
                  Enable(ID_NAME + K, False);
                End;
            End;
          DK_BUY :
            Begin
              Enable(1, PCash[DlgP] >= SqPrice[DlgSq]);
            End;
          DK_AUCT :
            SetTxt(ID_BID, IStr(MinI(PCash[DlgP], DlgBid + 10)));
          DK_MANAGE : ManageFill;
          DK_TRADE :
            Begin
              For K := 0 To NTrPart - 1 Do DLIns(ID_TPART, PName[TrPart[K]] + ' (' + MStr(PCash[TrPart[K]]) + ')');
              TradeClear;
              TradeFillA;
              DLPick(ID_TPART, 0);
              TrB := TrPart[0];
              TradeFillB;
              SetTxt(ID_TCA, '0'); SetTxt(ID_TCB, '0');
              SetTxt(ID_TSTAT, 'Cochez ce que vous donnez et ce que vous demandez, puis Proposer.');
            End;
          DK_JAIL :
            Begin
              Enable(ID_JCARD, JailCards(DlgP) > 0);
            End;
          DK_DEBT :
            Enable(1, PCash[DlgP] >= DlgAmt);
          DK_VIEW :
            Begin
              For K := 0 To NView - 1 Do DLIns(ID_VLIST, ViewL[K]);
            End;
          DK_CHAT :
            Begin
              Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgHw, ID_CHAT));
              DlgProc := 1;
              Exit;
            End;
        End;
        DlgProc := 0;
        Exit;
      End;
    WM_CONTROL :
      Begin
        Id := Lo16(Mp1); Cd := Hi16(Mp1);
        Case DlgKind Of
          DK_MANAGE :
            If Id = ID_MLIST Then
            Begin
              If Cd = LN_SELECT Then ManageInfo
              Else If Cd = LN_ENTER Then
              Begin
                K := DLSel(ID_MLIST);
                If (K >= 0) And (K < LstN) Then
                Begin
                  If ManageOp(DlgP, OP_BUILD, LstSq[K]) Then ManageRefresh;
                End;
              End;
            End;
          DK_TRADE :
            Begin
              If (Id = ID_TLA) And (Cd = LN_ENTER) Then TradeToggle(0);
              If (Id = ID_TLB) And (Cd = LN_ENTER) Then TradeToggle(1);
              If (Id = ID_TPART) And ((Cd = LN_SELECT) Or (Cd = 3)) Then
              Begin
                K := DLSel(ID_TPART);
                If (K >= 0) And (K < NTrPart) And (TrPart[K] <> TrB) Then
                Begin
                  TrB := TrPart[K];
                  TradeFillB;
                End;
              End;
            End;
        End;
        Exit;
      End;
    WM_COMMAND :
      Begin
        Id := Lo16(Mp1);
        Case DlgKind Of
          DK_NEW :
            If Id = DID_OK Then
            Begin
              V := 0;
              For K := 0 To MaxP - 1 Do
              Begin
                NgType[K] := DLSel(ID_TYPE + K) - 1;
                If NgType[K] < -1 Then NgType[K] := -1;
                NgPawn[K] := MaxI(0, DLSel(ID_PAWN + K));
                S := GetTxt(ID_NAME + K);
                While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
                If S = '' Then
                Begin
                  If NgType[K] = PT_HUMAN Then S := 'Joueur ' + IStr(K + 1) Else S := AiNames[K];
                End;
                NgName[K] := Copy(S, 1, 16);
                If NgType[K] >= 0 Then Inc(V);
              End;
              NgLimit := MaxI(0, DLSel(ID_LIMIT));
              If NetOn <> 0 Then
                For K := 0 To NetCfgN - 1 Do
                Begin
                  If NgType[K] < 0 Then Inc(V);
                  NgType[K] := PT_HUMAN; NgName[K] := NetNm[NetCfgSl[K]];
                End;
              If V < 2 Then
              Begin
                Dummy := DMsg('Il faut au moins deux joueurs.', 'Nouvelle partie', MB_OK Or MB_WARNING);
                Exit;
              End;
              For K := 0 To MaxP - 1 Do
                For V := K + 1 To MaxP - 1 Do
                  If (NgType[K] >= 0) And (NgType[V] >= 0) And (NgPawn[K] = NgPawn[V]) Then
                  Begin
                    Dummy := DMsg('Deux joueurs ont le m'#136'me pion (' + PawnName[NgPawn[K]] +
                      ') : choisissez un pion diff'#130'rent pour chacun.', 'Nouvelle partie', MB_OK Or MB_WARNING);
                    Exit;
                  End;
            End;
          DK_AUCT :
            Begin
              If (Id = ID_P10) Or (Id = ID_P50) Or (Id = ID_P100) Then
              Begin
                V := NumOf(GetTxt(ID_BID));
                If V < DlgBid Then V := DlgBid;
                If Id = ID_P10 Then V := V + 10 Else If Id = ID_P50 Then V := V + 50 Else V := V + 100;
                If V > PCash[DlgP] Then V := PCash[DlgP];
                SetTxt(ID_BID, IStr(V));
                Exit;
              End;
              If Id = DID_OK Then
              Begin
                V := NumOf(GetTxt(ID_BID));
                If (V <= DlgBid) Or (V < 10) Then
                Begin
                  Dummy := DMsg('Votre offre doit d'#130'passer ' + MStr(MaxI(DlgBid, 9)) + '.', 'Ench'#138'res',
                                MB_OK Or MB_WARNING);
                  Exit;
                End;
                If V > PCash[DlgP] Then
                Begin
                  Dummy := DMsg('Vous n''avez que ' + MStr(PCash[DlgP]) + '.', 'Ench'#138'res', MB_OK Or MB_WARNING);
                  Exit;
                End;
                DlgRes := V;
              End;
            End;
          DK_MANAGE :
            If (Id >= ID_MBUILD) And (Id <= ID_MLIFT) Then
            Begin
              K := DLSel(ID_MLIST);
              If (K >= 0) And (K < LstN) Then
              Begin
                V := LstSq[K];
                Case Id Of
                  ID_MBUILD : Dummy := Ord(ManageOp(DlgP, OP_BUILD, V));
                  ID_MSELL : Dummy := Ord(ManageOp(DlgP, OP_SELL, V));
                  ID_MMORT : Dummy := Ord(ManageOp(DlgP, OP_MORT, V));
                  ID_MLIFT : Dummy := Ord(ManageOp(DlgP, OP_LIFT, V));
                End;
                ManageRefresh;
              End;
              Exit;
            End;
          DK_CHAT :
            If Id = DID_OK Then NetChatTxt := GetTxt(ID_CHAT);
          DK_TRADE :
            Begin
              If Id = ID_TTA Then
              Begin
                TradeToggle(0);
                Exit;
              End;
              If Id = ID_TTB Then
              Begin
                TradeToggle(1);
                Exit;
              End;
              If Id = ID_TEVAL Then
              Begin
                If Not TradeRead Then SetTxt(ID_TSTAT, 'Montant incorrect.')
                Else
                Begin
                  S := TradeCheck;
                  If S = '' Then S := TradeText;
                  SetTxt(ID_TSTAT, S);
                End;
                Exit;
              End;
              If Id = DID_OK Then
              Begin
                If Not TradeRead Then
                Begin
                  Dummy := DMsg('Montant incorrect : tapez un nombre de dollars.', #144'change', MB_OK Or MB_WARNING);
                  Exit;
                End;
                S := TradeCheck;
                If S <> '' Then
                Begin
                  Dummy := DMsg(S, #144'change', MB_OK Or MB_WARNING);
                  Exit;
                End;
              End;
            End;
        End;
        DlgProc := WinDefDlgProc(H, Msg, Mp1, Mp2);
        Exit;
      End;
  End;
  DlgProc := WinDefDlgProc(H, Msg, Mp1, Mp2);
End;

{ executer la boite construite ; rend le bouton qui l'a fermee }
Function DlgRun : LongInt;
Var H, R, Sv : LongInt;
Begin
  DlgBuild;
  Sv := Modal;
  Modal := 1;
  DlgRes := 0;
  H := WinCreateDlg(HWND_DESKTOP, Frame, LongInt(@DlgProc), LongInt(@DtB), 0);
  If H = 0 Then
  Begin
    Modal := Sv;
    DlgRun := DID_CANCEL;
    Exit;
  End;
  DlgHw := H;
  R := WinProcessDlg(H);
  Dummy := WinDestroyWindow(H);
  DlgHw := 0;
  Modal := Sv;
  If Client <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Client);
  DlgRun := R;
End;

{ ==================================================================== }
{ Les boites du jeu                                                     }
{ ==================================================================== }

{ position des petites boites : a droite, sur le panneau des joueurs }
Procedure AtRight(W : LongInt);
Begin
  DlgPX := CW - (W + 6) - 2; DlgPY := 150;
End;

Procedure ManageDlg(P, Mode : LongInt);
Var Sv : LongInt;
Begin
  Sv := SelCell;
  DlgP := P;
  If Mode = 0 Then DlgNew('Constructions - ' + PName[P], 470, 312)
  Else DlgNew('Hypoth'#138'ques et ventes - ' + PName[P], 470, 312);
  DText('Vos propri'#130't'#130's :', 8, 6, 280, 16, 98);
  DList(8, 24, 290, 212, ID_MLIST);
  DText('', 306, 24, 156, 132, ID_MINFO);
  DButton('~Construire', 306, 162, 156, ID_MBUILD, False);
  DButton('~Vendre un b'#131'timent', 306, 192, 156, ID_MSELL, False);
  DButton('~Hypoth'#130'quer', 306, 222, 156, ID_MMORT, False);
  DButton('~Lever l''hypoth'#138'que', 306, 252, 156, ID_MLIFT, False);
  DText('', 8, 240, 290, 34, ID_MCASH);
  DButton('Fermer', 186, 282, 100, DID_OK, True);
  DlgKind := DK_MANAGE;
  Dummy := DlgRun;
  SelCell := Sv;
  NeedDraw := 1; PanelDirty := 1;
End;

{ demande de l'hote a un joueur distant (plus bas, Jeu en ligne) }
Function NetAsk(P, Kind, A, B, C : LongInt) : LongInt; Forward;

Function HumanBuy(P, Sq : LongInt) : Boolean;
Var R, Sv : LongInt; S : String;
Begin
  HumanBuy := False;
  If IsRemote(P) Then
  Begin
    R := NetAsk(P, AK_BUY, Sq, 0, 0);
    If R = NA_GONE Then HumanBuy := AiWantBuy(P, Sq)
    Else HumanBuy := (R = 1) And (PCash[P] >= SqPrice[Sq]);
    Exit;
  End;
  Sv := SelCell;
  SelCell := Sq;
  Refresh;
  Repeat
    DlgP := P; DlgSq := Sq;
    DlgNew('Achat - ' + PName[P], 300, 172);
    AtRight(300);
    S := SqName[Sq] + ' est '#133' vendre pour ' + MStr(SqPrice[Sq]) + '. Vous avez ' + MStr(PCash[P]) + '.';
    DText(S, 10, 8, 280, 50, 98);
    If PCash[P] >= SqPrice[Sq] Then S := 'Si vous ne l''achetez pas, la propri'#130't'#130' est mise aux ench'#138'res.'
    Else S := 'Il vous manque ' + MStr(SqPrice[Sq] - PCash[P]) + ' : hypoth'#130'quez, ou laissez partir aux ench'#138'res.';
    DText(S, 10, 60, 280, 50, 97);
    If PCash[P] >= SqPrice[Sq] Then
    Begin
      DButton('~Acheter', 10, 132, 86, DID_OK, True);
      DButton('~Ench'#138'res', 104, 132, 86, DID_CANCEL, False);
      DButton('~G'#130'rer...', 198, 132, 92, ID_BUYMORT, False);
    End
    Else
    Begin
      DButton('~Acheter', 10, 132, 86, DID_OK, False);
      DButton('~Ench'#138'res', 104, 132, 86, DID_CANCEL, True);
      DButton('~G'#130'rer...', 198, 132, 92, ID_BUYMORT, False);
    End;
    DlgKind := DK_BUY;
    R := DlgRun;
    If R = ID_BUYMORT Then ManageDlg(P, 1);
  Until R <> ID_BUYMORT;
  HumanBuy := (R = DID_OK) And (PCash[P] >= SqPrice[Sq]);
  SelCell := Sv;
End;

Function HumanBid(P, Sq, Bid, Lead : LongInt) : LongInt;
Var R, Sv : LongInt; S : String;
Begin
  HumanBid := 0;
  If PCash[P] < MaxI(10, Bid + 1) Then
  Begin
    AddLog(PName[P] + ' n''a pas assez d''argent pour ench'#130'rir.');
    Exit;
  End;
  If IsRemote(P) Then
  Begin
    R := NetAsk(P, AK_BID, Sq, Bid, Lead);
    If R = NA_GONE Then
    Begin
      R := MaxI(10, Bid + 10);
      If AiMaxBid(P, Sq) >= R Then HumanBid := R;
    End
    Else HumanBid := R;
    Exit;
  End;
  Sv := SelCell;
  SelCell := Sq;
  Refresh;
  DlgP := P; DlgSq := Sq; DlgBid := Bid; DlgLead := Lead;
  DlgNew('Ench'#138'res - ' + PName[P], 300, 204);
  AtRight(300);
  DText(SqName[Sq] + ' (prix ' + MStr(SqPrice[Sq]) + ')', 10, 6, 280, 34, 98);
  If Lead >= 0 Then S := 'Offre actuelle : ' + MStr(Bid) + ' par ' + PName[Lead] + '.'
  Else S := 'Aucune offre pour l''instant.';
  DText(S, 10, 42, 280, 34, ID_AUINFO);
  DText('Vous avez ' + MStr(PCash[P]) + '. Votre offre :', 10, 80, 280, 16, 97);
  DEntry('', 10, 100, 100, ID_BID, 6);
  DButton('+10', 120, 98, 50, ID_P10, False);
  DButton('+50', 176, 98, 50, ID_P50, False);
  DButton('+100', 232, 98, 58, ID_P100, False);
  DButton('~Ench'#130'rir', 40, 164, 100, DID_OK, True);
  DButton('~Passer', 160, 164, 100, DID_CANCEL, False);
  DlgKind := DK_AUCT;
  R := DlgRun;
  If R = DID_OK Then HumanBid := DlgRes;
  SelCell := Sv;
End;

Procedure HumanRaise(P, Amt, Cred : LongInt);
Var R, K : LongInt; S, W : String;
Begin
  If IsRemote(P) Then
  Begin
    { le joueur distant vend ou hypotheque chez lui (operations renvoyees
      avec la reponse) ; 0 : il declare faillite }
    For K := 1 To 3 Do
    Begin
      R := NetAsk(P, AK_RAISE, Amt, Cred, 0);
      If R = NA_GONE Then
      Begin
        AiRaise(P, Amt);
        Exit;
      End;
      If (R = 0) Or (PCash[P] >= Amt) Then Exit;
    End;
    Exit;
  End;
  If Cred >= 0 Then W := PName[Cred] Else W := 'la banque';
  Repeat
    DlgP := P; DlgAmt := Amt; DlgCred := Cred;
    DlgNew('Paiement - ' + PName[P], 340, 196);
    S := 'Vous devez payer ' + MStr(Amt) + ' '#133' ' + W + ', mais vous n''avez que ' + MStr(PCash[P]) + '.';
    DText(S, 10, 8, 320, 50, 98);
    If LiquidValue(P) >= Amt Then S := 'Vendez des b'#131'timents ou hypoth'#130'quez des propri'#130't'#130's pour r'#130'unir la somme.'
    Else S := 'M'#136'me en vendant tout, vous ne pourrez pas payer : vous pouvez d'#130'clarer faillite.';
    DText(S, 10, 62, 320, 50, 97);
    DButton('~Payer', 10, 156, 96, DID_OK, PCash[P] >= Amt);
    DButton('~G'#130'rer...', 120, 156, 96, ID_DMANAGE, PCash[P] < Amt);
    DButton('~Faillite', 230, 156, 100, ID_DBROKE, False);
    DlgKind := DK_DEBT;
    R := DlgRun;
    If R = ID_DMANAGE Then ManageDlg(P, 1)
    Else If R = ID_DBROKE Then
    Begin
      If Ask('D'#130'clarer faillite ? Vous quittez la partie et vos biens vont '#133' ' + W + '.', 'Faillite',
             MB_YESNO Or MB_QUERY) = MBID_YES Then Exit;
    End;
  Until (R = DID_OK) And (PCash[P] >= Amt);
End;

Function HumanTradeAnswer(Q : LongInt) : Boolean;
Var R : LongInt;
Begin
  HumanTradeAnswer := False;
  If PBroke[Q] <> 0 Then Exit;
  If IsRemote(Q) Then
  Begin
    R := NetAsk(Q, AK_TRADE, 0, 0, 0);
    If R = NA_GONE Then HumanTradeAnswer := AiTradeAccept(Q) Else HumanTradeAnswer := R = 1;
    Exit;
  End;
  Refresh;
  HumanTradeAnswer := Ask(PName[Q] + ', ' + PName[TrA] + ' vous propose un '#130'change : ' + TradeText +
                          ' Acceptez-vous ?', #144'change propos'#130, MB_YESNO Or MB_QUERY) = MBID_YES;
End;

{ choix en prison (humain) : 0 tenter un double, 1 payer, 2 carte }
Function JailDlg(P : LongInt) : LongInt;
Var R : LongInt; S : String;
Begin
  If IsRemote(P) Then
  Begin
    R := NetAsk(P, AK_JAIL, 0, 0, 0);
    If R = NA_GONE Then R := AiJailChoice(P);
    If (R = 2) And (JailCards(P) = 0) Then R := 0;
    If (R < 0) Or (R > 2) Then R := 0;
    JailDlg := R;
    Exit;
  End;
  DlgP := P;
  DlgNew('Prison - ' + PName[P], 330, 154);
  AtRight(330);
  If PJailT[P] >= 2 Then S := 'Dernier essai : sans double, vous paierez 50 $ et avancerez.'
  Else S := 'Essai ' + IStr(PJailT[P] + 1) + ' sur 3 pour sortir avec un double.';
  DText('Vous '#136'tes en prison. ' + S, 10, 8, 310, 52, 98);
  DText('Payez 50 $, utilisez une carte de sortie, ou tentez un double.', 10, 62, 310, 40, 97);
  DButton('Payer ~50 $', 10, 114, 96, ID_JPAY, False);
  DButton('~Carte', 116, 114, 90, ID_JCARD, False);
  DButton('~Double', 216, 114, 104, DID_OK, True);
  DlgKind := DK_JAIL;
  R := DlgRun;
  If R = ID_JPAY Then JailDlg := 1
  Else If (R = ID_JCARD) And (JailCards(P) > 0) Then JailDlg := 2
  Else JailDlg := 0;
End;

{ echange propose par l'humain P ; False si annule }
Function TradeDlg(P : LongInt) : Boolean;
Var K, R : LongInt;
Begin
  TradeDlg := False;
  NTrPart := 0;
  For K := 0 To NP - 1 Do
    If (K <> P) And (PBroke[K] = 0) Then
    Begin
      TrPart[NTrPart] := K; Inc(NTrPart);
    End;
  If NTrPart = 0 Then Exit;
  TrA := P; TrB := TrPart[0];
  DlgP := P;
  DlgNew(#144'change - ' + PName[P], 600, 384);
  DText('Partenaire :', 10, 10, 96, 16, 98);
  DCombo(110, 6, 260, ID_TPART);
  DText('Double-cliquez sur une propri'#130't'#130' pour la cocher.', 10, 34, 580, 16, 97);
  DText('Vous donnez (' + MStr(PCash[P]) + ') :', 10, 56, 284, 16, 96);
  DList(10, 74, 284, 164, ID_TLA);
  DButton('Cocher / d'#130'cocher', 10, 242, 150, ID_TTA, False);
  DText('Argent :', 10, 278, 70, 16, 95);
  DEntry('', 84, 276, 90, ID_TCA, 6);
  DCheck('Carte de sortie', 10, 302, 200, ID_TKA);
  DText('', 306, 56, 284, 16, ID_THEADB);
  DList(306, 74, 284, 164, ID_TLB);
  DButton('Cocher / d'#130'cocher', 306, 242, 150, ID_TTB, False);
  DText('Argent :', 306, 278, 70, 16, 94);
  DEntry('', 380, 276, 90, ID_TCB, 6);
  DCheck('Carte de sortie', 306, 302, 200, ID_TKB);
  DText('', 10, 326, 470, 34, ID_TSTAT);
  DButton('~R'#130'sum'#130, 486, 322, 104, ID_TEVAL, False);
  DButton('~Proposer', 380, 352, 100, DID_OK, True);
  DButton('Annuler', 490, 352, 100, DID_CANCEL, False);
  DlgKind := DK_TRADE;
  R := DlgRun;
  TradeDlg := (R = DID_OK) And (TradeCheck = '');
End;

{ visionneuse : texte en lignes (ViewL) dans une liste }
Procedure ViewClr;
Begin
  NView := 0;
End;

Procedure ViewAdd(S : String);
Var K : LongInt;
Begin
  If S = '' Then
  Begin
    If NView < 400 Then
    Begin
      ViewL[NView] := ''; Inc(NView);
    End;
    Exit;
  End;
  Wrap(S, 62);
  For K := 0 To NWrap - 1 Do
    If NView < 400 Then
    Begin
      If K = 0 Then ViewL[NView] := WrapL[K] Else ViewL[NView] := '  ' + WrapL[K];
      Inc(NView);
    End;
End;

Procedure ViewRun(T : String);
Begin
  DlgNew(T, 560, 372);
  DList(8, 8, 544, 320, ID_VLIST);
  DButton('Fermer', 230, 338, 100, DID_OK, True);
  DlgKind := DK_VIEW;
  Dummy := DlgRun;
End;

{ nouvelle partie : rend True si confirmee }
Function NewGameDlg : Boolean;
Var K, R : LongInt;
Begin
  If NetOn <> 0 Then DlgNew('Partie en ligne d''Immopolis - places et pions', 520, 330)
  Else DlgNew('Nouvelle partie d''Immopolis', 520, 330);
  DText('Type de joueur', 36, 8, 160, 16, 91);
  DText('Nom', 208, 8, 100, 16, 92);
  DText('Pion', 344, 8, 100, 16, 93);
  For K := 0 To MaxP - 1 Do
  Begin
    DText(IStr(K + 1) + '.', 10, 32 + K * 30, 20, 16, 80 + K);
    DCombo(34, 28 + K * 30, 164, ID_TYPE + K);
    DEntry('', 208, 29 + K * 30, 128, ID_NAME + K, 16);
    DCombo(344, 28 + K * 30, 168, ID_PAWN + K);
  End;
  DText('Limite :', 10, 216, 70, 16, 94);
  DCombo(84, 212, 160, ID_LIMIT);
  If NetOn <> 0 Then
    DText('Les joueurs du salon ont les premi'#138'res places ; l''ordinateur peut tenir les places libres. ' +
          'Chacun re'#135'oit 1 500 $.', 10, 244, 500, 40, 95)
  Else
    DText('Chaque joueur re'#135'oit 1 500 $. Avec une limite, le joueur le plus riche gagne quand elle est atteinte.',
          10, 244, 500, 40, 95);
  DButton('~Commencer', 148, 294, 100, DID_OK, True);
  DButton('Annuler', 272, 294, 100, DID_CANCEL, False);
  DlgKind := DK_NEW;
  R := DlgRun;
  NewGameDlg := R = DID_OK;
End;

{ ==================================================================== }
{ Deroulement dans la fenetre (minuterie)                               }
{ ==================================================================== }

Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';

Const
  SaveName = 'C:\IMMOPOLI.SAV';
  { delais selon la vitesse (lente, normale, rapide) en ms }
  StepMsT : Array[0..2] Of LongInt = (210, 120, 55);
  DiceMsT : Array[0..2] Of LongInt = (900, 620, 260);
  ThinkMsT : Array[0..2] Of LongInt = (1100, 600, 180);
  CardMsT : Array[0..2] Of LongInt = (2600, 1700, 700);

Var
  AccMs, WasActive, OverMs, BtnT, Started, RollT : LongInt;

{ ---------- GAMERS.DLL ---------- }

Function HasHuman : Boolean;
Var K : LongInt;
Begin
  HasHuman := False;
  For K := 0 To NP - 1 Do
    If PType[K] = PT_HUMAN Then HasHuman := True;
End;

Function BestHuman : LongInt;
Var K, B : LongInt;
Begin
  If NetOn <> 0 Then
  Begin
    BestHuman := LocalP;
    Exit;
  End;
  B := -1;
  For K := 0 To NP - 1 Do
    If PType[K] = PT_HUMAN Then
      If (B < 0) Or (NetWorth(K) > NetWorth(B)) Then B := K;
  BestHuman := B;
End;

Function HumanScore : LongInt;
Var B : LongInt;
Begin
  B := BestHuman;
  If B < 0 Then HumanScore := 0 Else HumanScore := NetWorth(B);
End;

Procedure GmStartGame;
Begin
  GmId := -1; Reported := 1;
  If (FnGmStart <> 0) And (AutoAll = 0) And (TestMode = 0) And HasHuman Then
  Begin
    GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
    If GmId >= 0 Then Reported := 0;
  End;
End;

Procedure Report(Res : LongInt);
Begin
  If (Reported <> 0) Or (GmId < 0) Or (FnGmEnd = 0) Then Exit;
  Reported := 1;
  Dummy := DllCall(FnGmEnd, GmId, HumanScore, Res, GameMs Div 1000);
End;

{ fin de partie : classement, trophee }
Procedure GameEnded;
Var K, J, N, Medal, Hard, Q : LongInt; Ord_ : Array[0..MaxP - 1] Of LongInt; Won : Boolean; S : String;
Begin
  If OverDone <> 0 Then Exit;
  OverDone := 1; OverMs := 0;
  { classement : les joueurs restants par fortune, puis les faillis }
  N := 0;
  For K := 0 To NP - 1 Do
    If PBroke[K] = 0 Then
    Begin
      Ord_[N] := K; Inc(N);
    End;
  For K := 0 To N - 1 Do
    For J := K + 1 To N - 1 Do
      If NetWorth(Ord_[J]) > NetWorth(Ord_[K]) Then
      Begin
        Q := Ord_[K]; Ord_[K] := Ord_[J]; Ord_[J] := Q;
      End;
  If (Winner >= 0) And (N > 0) And (Ord_[0] <> Winner) Then
    For K := 1 To N - 1 Do
      If Ord_[K] = Winner Then
      Begin
        Ord_[K] := Ord_[0]; Ord_[0] := Winner;
      End;
  For J := 2 To NP Do
    For K := 0 To NP - 1 Do
      If (PBroke[K] <> 0) And (PRank[K] = J) Then
      Begin
        Ord_[N] := K; Inc(N);
      End;
  For K := 0 To N - 1 Do PRank[Ord_[K]] := K + 1;
  Won := (Winner >= 0) And (PType[Winner] = PT_HUMAN);
  { en ligne : resultat de ce poste au Serveur de jeux (classement) }
  If NetOn <> 0 Then
  Begin
    Q := LocalP;
    Won := (Winner >= 0) And (Winner = Q);
    If (NetResSent = 0) And (NetH <> 0) And (Q >= 0) And (NfResult <> 0) Then
    Begin
      NetResSent := 1;
      Dummy := DllCall(NfResult, NetH, MaxI(0, NetWorth(Q)), Ord(Won), 0);
    End;
  End;
  PlaySnd(SN_WIN);
  If (GmId >= 0) And (Reported = 0) Then
  Begin
    If Won And (FnGmAward <> 0) Then
    Begin
      Hard := 0;
      For K := 0 To NP - 1 Do
        If PType[K] > Hard Then Hard := PType[K];
      Case Hard Of
        PT_HARD : Medal := 1;
        PT_NORMAL : Medal := 2;
      Else
        Medal := 3;
      End;
      Dummy := DllCall(FnGmAward, GmId, Medal, Z('Victoire '#133' Immopolis'), HumanScore);
    End;
    Report(Ord(Won));
  End;
  If (AutoAll <> 0) Or (TestMode <> 0) Then Exit;
  NeedDraw := 1; PanelDirty := 1;
  Refresh;
  LClr;
  If LimitHit <> 0 Then LAdd('La limite de la partie est atteinte.' + #13#10);
  If Winner >= 0 Then LAdd(PName[Winner] + ' gagne la partie !' + #13#10 + #13#10);
  LAdd('Classement final (fortune) :' + #13#10);
  For K := 0 To N - 1 Do
  Begin
    S := IStr(K + 1) + '. ' + PName[Ord_[K]];
    If PBroke[Ord_[K]] <> 0 Then S := S + ' - faillite'
    Else S := S + ' - ' + MStr(NetWorth(Ord_[K]));
    LAdd(S + #13#10);
  End;
  LAdd(#13#10 + 'Dur'#130'e : ' + TimeStr(GameMs) + ', ' + IStr(Rounds + 1) + ' tours.');
  If GmId >= 0 Then
  Begin
    LAdd(#13#10 + 'Score enregistr'#130' : ' + MStr(HumanScore));
    If Won Then LAdd(' (troph'#130'e gagn'#130')');
  End;
  Dummy := LMsgBox('Immopolis - Fin de la partie', MB_OK Or MB_INFORMATION);
End;

{ ---------- nouvelle partie ---------- }

Procedure NgDefaults;
Var K : LongInt;
Begin
  For K := 0 To MaxP - 1 Do
  Begin
    NgPawn[K] := K;
    NgName[K] := AiNames[K];
    If K = 0 Then NgType[K] := PT_HUMAN
    Else If K < 4 Then NgType[K] := PT_NORMAL
    Else NgType[K] := -1;
  End;
  If PlayerNm <> '' Then NgName[0] := Copy(PlayerNm, 1, 16) Else NgName[0] := 'Joueur';
  NgLimit := 0;
End;

Procedure StartGame;
Begin
  SetupGame;
  GmStartGame;
  OverDone := 0; Started := 1;
  SelCell := -1; HoverCell := -1; ShowCard := 0;
  AccMs := 0; LastMs := NowMs;
  PlaySnd(SN_START);
  NeedDraw := 1; PanelDirty := 1;
  Redraw;
End;

Function GameRunning : Boolean;
Begin
  GameRunning := (Started <> 0) And (Phase <> PH_OVER) And (Phase <> PH_NONE);
End;

Procedure StartDemo;
Var K : LongInt;
Begin
  AutoAll := 1;
  For K := 0 To MaxP - 1 Do
  Begin
    NgPawn[K] := K; NgName[K] := AiNames[K + 2];
    NgType[K] := -1;
  End;
  NgType[0] := PT_HARD; NgType[1] := PT_NORMAL; NgType[2] := PT_EASY; NgType[3] := PT_NORMAL;
  NgLimit := 6;
  StartGame;
End;

Procedure SetMarks; Forward;

Procedure AskNewGame;
Var SvT, SvP, SvN : Array[0..MaxP - 1] Of LongInt;
Begin
  If GameRunning And (AutoAll = 0) Then
    If Ask('Abandonner la partie en cours ?', 'Immopolis', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  If NewGameDlg Then
  Begin
    If GameRunning Then Report(2);
    AutoAll := 0;
    StartGame;
    SetMarks;
  End
  Else If Started = 0 Then
  Begin
    { premiere partie : les choix par defaut }
    NgDefaults;
    AutoAll := 0;
    StartGame;
    SetMarks;
  End;
  SvT[0] := 0; SvP[0] := 0; SvN[0] := 0;
End;

{ ---------- enregistrement ---------- }

Function SaveGame(FN : String) : Boolean;
Var F : Text; K : LongInt;
Begin
  SaveGame := False;
  {$I-}
  Assign(F, FN);
  Rewrite(F);
  {$I+}
  If IOResult <> 0 Then Exit;
  WriteLn(F, 'IMMOPOLIS 1');
  WriteLn(F, NP); WriteLn(F, Cur); WriteLn(F, Phase); WriteLn(F, Rounds); WriteLn(F, GameMs); WriteLn(F, Limit);
  WriteLn(F, HouseBank); WriteLn(F, HotelBank); WriteLn(F, NBroke); WriteLn(F, HzPtr); WriteLn(F, CfPtr);
  WriteLn(F, HzHeld); WriteLn(F, CfHeld); WriteLn(F, Dice1); WriteLn(F, Dice2); WriteLn(F, LastRoll);
  WriteLn(F, Again); WriteLn(F, Seed);
  For K := 0 To MaxP - 1 Do
  Begin
    WriteLn(F, PName[K]);
    WriteLn(F, PType[K]); WriteLn(F, PPawn[K]); WriteLn(F, PCash[K]); WriteLn(F, PPos[K]); WriteLn(F, PJail[K]);
    WriteLn(F, PJailT[K]); WriteLn(F, PCardH[K]); WriteLn(F, PCardC[K]); WriteLn(F, PBroke[K]); WriteLn(F, PDbl[K]);
    WriteLn(F, PRank[K]);
  End;
  For K := 0 To 39 Do
  Begin
    WriteLn(F, Owner[K]); WriteLn(F, Bld[K]); WriteLn(F, Mort[K]);
  End;
  For K := 0 To 15 Do
  Begin
    WriteLn(F, HzDeck[K]); WriteLn(F, CfDeck[K]);
  End;
  WriteLn(F, 'FIN');
  {$I-}
  Close(F);
  {$I+}
  SaveGame := IOResult = 0;
End;

Var
  LdF : Text;
  LdBad : Boolean;

Function LdNum(Lo, Hi : LongInt) : LongInt;
Var S : String; V, E : LongInt;
Begin
  LdNum := Lo;
  If LdBad Or Eof(LdF) Then
  Begin
    LdBad := True;
    Exit;
  End;
  ReadLn(LdF, S);
  Val(S, V, E);
  If (E <> 0) Or (V < Lo) Or (V > Hi) Then
  Begin
    LdBad := True;
    Exit;
  End;
  LdNum := V;
End;

Function LoadGame(FN : String) : Boolean;
Var K : LongInt; S : String;
Begin
  LoadGame := False;
  {$I-}
  Assign(LdF, FN);
  Reset(LdF);
  {$I+}
  If IOResult <> 0 Then Exit;
  S := '';
  If Not Eof(LdF) Then ReadLn(LdF, S);
  If S <> 'IMMOPOLIS 1' Then
  Begin
    {$I-}
    Close(LdF);
    {$I+}
    K := IOResult;
    Exit;
  End;
  LdBad := False;
  NP := LdNum(2, MaxP); Cur := LdNum(0, MaxP - 1); Phase := LdNum(PH_START, PH_END); Rounds := LdNum(0, 1000000);
  GameMs := LdNum(0, 2000000000); Limit := LdNum(0, 6); HouseBank := LdNum(0, 32); HotelBank := LdNum(0, 12);
  NBroke := LdNum(0, MaxP); HzPtr := LdNum(0, 15); CfPtr := LdNum(0, 15); HzHeld := LdNum(0, 1); CfHeld := LdNum(0, 1);
  Dice1 := LdNum(1, 6); Dice2 := LdNum(1, 6); LastRoll := LdNum(2, 12); Again := LdNum(0, 1);
  Seed := LdNum(-2147483647, 2147483647);
  For K := 0 To MaxP - 1 Do
  Begin
    If Not LdBad Then
    Begin
      If Eof(LdF) Then LdBad := True Else ReadLn(LdF, S);
      PName[K] := Copy(S, 1, 16);
    End;
    PType[K] := LdNum(0, 3); PPawn[K] := LdNum(0, 5); PCash[K] := LdNum(-1000000, 100000000); PPos[K] := LdNum(0, 39);
    PJail[K] := LdNum(0, 1); PJailT[K] := LdNum(0, 3); PCardH[K] := LdNum(0, 1); PCardC[K] := LdNum(0, 1);
    PBroke[K] := LdNum(0, 1); PDbl[K] := LdNum(0, 3); PRank[K] := LdNum(0, MaxP);
    PDisp[K] := PPos[K]; PLastTrade[K] := -10; PRefuse[K] := -1;
  End;
  For K := 0 To 39 Do
  Begin
    Owner[K] := LdNum(-1, MaxP - 1); Bld[K] := LdNum(0, 5); Mort[K] := LdNum(0, 1);
  End;
  For K := 0 To 15 Do
  Begin
    HzDeck[K] := LdNum(0, 15); CfDeck[K] := LdNum(0, 15);
  End;
  {$I-}
  Close(LdF);
  {$I+}
  K := IOResult;
  If LdBad Or (PBroke[Cur] <> 0) Then
  Begin
    { fichier abime : partie neuve par defaut }
    NgDefaults;
    SetupGame;
    Exit;
  End;
  Winner := -1; LimitHit := 0;
  JailAsked := 0; RollReq := 0; EndReq := 0; CardAck := 0; RentMode := 0; MoveLeft := 0;
  PhT := 0;
  NLog := 0;
  AddLog('Partie charg'#130'e : tour ' + IStr(Rounds + 1) + ', au tour de ' + PName[Cur] + '.');
  LoadGame := True;
End;

Procedure CmSave;
Begin
  If Not GameRunning Then
  Begin
    Dummy := Ask('Aucune partie en cours '#133' enregistrer.', 'Immopolis', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If AutoAll <> 0 Then
  Begin
    Dummy := Ask('La d'#130'monstration ne s''enregistre pas.', 'Immopolis', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If (Phase <> PH_START) And (Phase <> PH_END) Then
  Begin
    Dummy := Ask('Attendez la fin du d'#130'placement pour enregistrer.', 'Immopolis', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If SaveGame(SaveName) Then
  Begin
    AddLog('Partie enregistr'#130'e dans ' + SaveName + '.');
    Msg := 'Partie enregistr'#130'e dans ' + SaveName + '.';
  End
  Else Dummy := Ask('Impossible d'''#130'crire ' + SaveName + '.', 'Immopolis', MB_OK Or MB_ERROR);
  NeedDraw := 1;
End;

Procedure CmOpen;
Begin
  If GameRunning And (AutoAll = 0) Then
    If Ask('Remplacer la partie en cours par la partie enregistr'#130'e ?', 'Immopolis', MB_YESNO Or MB_QUERY) <> MBID_YES
    Then Exit;
  If GameRunning Then Report(2);
  AutoAll := 0;
  If LoadGame(SaveName) Then
  Begin
    GmStartGame;
    OverDone := 0; Started := 1;
    SelCell := -1; HoverCell := -1;
    LastMs := NowMs;
    SetMarks;
  End
  Else
  Begin
    Dummy := Ask('Aucune partie enregistr'#130'e valable (' + SaveName + ').', 'Immopolis', MB_OK Or MB_WARNING);
    If Started = 0 Then StartGame;
  End;
  NeedDraw := 1; PanelDirty := 1;
  Redraw;
End;

{ ==================================================================== }
{ Jeu en ligne : la partie de reference est chez l'hote                 }
{ ==================================================================== }

{ Partie -> Jouer en ligne... ouvre la boite de GAMENET.DLL (jeu
  "IMMOPOLI", salon de 2 a 6 joueurs). Le premier joueur du salon est
  l'hote : quand tout le monde est la, il clique Commencer (ou la partie
  part d'elle-meme quand le salon est plein), puis choisit dans la boite
  Nouvelle partie qui tient les places libres (l'ordinateur ou personne),
  les pions et la limite. Le poste de l'hote fait autorite : il tire les
  des, applique les regles et diffuse l'etat ; les autres postes
  affichent l'etat recu et envoient les actions de leur joueur.

  Paquets de jeu (GnSend ; premier octet = sorte) :
    hote -> tous      'T' etat complet : temps de jeu, joueurs, tour,
                          phase, des, banque, cartes, 40 cases (proprietaire,
                          batiments, hypotheque), argent, positions, prison,
                          places des joueurs (GnInfo) et noms
                      'L' ligne du journal ; 'S' son
    hote -> un poste  'A' demande : numero, sorte (achat, enchere, dette,
                          echange propose, prison), joueur, 3 parametres
                          (+ l'echange) ; 'I' message a afficher
    poste -> hote     'R' reponse : numero, valeur, operations de gestion
                          faites pendant la demande (construire, vendre,
                          hypothequer, lever)
                      'a' action : lancer, fin du tour, carte lue, abandon
                      'm' operations de gestion (Constructions, Hypotheques)
                      't' echange propose (partenaire, argent, cartes,
                          proprietes en deux champs de 40 bits)
  Une action n'est acceptee que du joueur dont c'est le tour, dans la
  bonne phase ; les operations sont reverifiees par l'hote (CanBuild...).
  Pendant une demande, l'hote attend la reponse dans une boucle de
  messages (la fenetre reste vivante). Un joueur qui part est remplace
  par l'ordinateur (normal) ; si l'hote part, la partie s'arrete sur les
  autres postes. A la fin, chaque poste envoie son resultat (fortune,
  gagne ou perdu) au Serveur de jeux et ses statistiques a GAMERS.DLL. }

Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';

Var
  NetLostTxt : String;

{ etat complet (paquet 'T') ; le temps de jeu (octets 1 a 4) n'entre pas
  dans la comparaison avec le dernier etat envoye }
Procedure NetEncState;
Var K : LongInt;
Begin
  NOInit('T');
  NO32(GameMs);
  NOB(NP); NOB(Cur); NOB(Phase); NOB(Dice1 + Dice2 * 16); NOB(Winner + 1); NO32(Rounds);
  NOB(HouseBank); NOB(HotelBank); NOB(HzHeld + CfHeld * 2 + LimitHit * 4 + RentMode * 8);
  NOB(CardDeck); NOB(CardNo); NOB(Limit); NOB(NetHS); NOB(LastRoll); NOB(MoveLeft);
  For K := 0 To 39 Do
  Begin
    NOB(Owner[K] + 1); NOB(Bld[K] + Mort[K] * 8);
  End;
  For K := 0 To NP - 1 Do
  Begin
    NO32(PCash[K]); NOB(PPos[K]); NOB(PDisp[K]); NOB(PJail[K] + PJailT[K] * 2);
    NOB(PCardH[K] + PCardC[K] * 4 + PBroke[K] * 16); NOB(PRank[K]); NOB(PType[K]); NOB(PPawn[K]);
    NOB(PNet[K] + 1); NOB(PLeft[K]); NOB(PDbl[K]); NOStr(PName[K]);
  End;
End;

{ applique l'etat recu (NetRB, NetRL octets) ; False s'il est invalide
  (l'en-tete est verifie avant de toucher a la partie) }
Function NetDecState : Boolean;
Var K, N, V, Gm, C, Ph, Dc, W, Rd : LongInt;
Begin
  NetDecState := False;
  NRInit(NetRL);
  If (NetRL < 1) Or (NetRB[0] <> Ord('T')) Then Exit;
  Gm := NR32; N := NRB; C := NRB; Ph := NRB; Dc := NRB; W := NRB - 1; Rd := NR32;
  If NetRBad Or (N < 2) Or (N > MaxP) Or (C >= N) Or (Ph > PH_OVER) Or (W >= N) Then Exit;
  If ((Dc And 15) < 1) Or ((Dc And 15) > 6) Or ((Dc Shr 4) < 1) Or ((Dc Shr 4) > 6) Then Exit;
  If NetRL < 23 + 80 + N * 14 Then Exit;
  If Ph <> Phase Then PhT := 0;
  GameMs := Gm; NP := N; Cur := C; Phase := Ph; Dice1 := Dc And 15; Dice2 := Dc Shr 4; Winner := W; Rounds := Rd;
  HouseBank := NRB; HotelBank := NRB;
  V := NRB;
  HzHeld := V And 1; CfHeld := (V Shr 1) And 1; LimitHit := (V Shr 2) And 1; RentMode := (V Shr 3) And 3;
  CardDeck := NRB And 1; CardNo := NRB And 15;
  V := NRB;
  If V <= 6 Then Limit := V;
  V := NRB;
  LastRoll := NRB; MoveLeft := NRB;
  For K := 0 To 39 Do
  Begin
    V := NRB - 1;
    If V >= N Then V := -1;
    Owner[K] := V;
    V := NRB;
    Bld[K] := V And 7; Mort[K] := (V Shr 3) And 1;
  End;
  For K := 0 To N - 1 Do
  Begin
    PCash[K] := NR32; PPos[K] := NRB Mod 40; PDisp[K] := NRB Mod 40;
    V := NRB;
    PJail[K] := V And 1; PJailT[K] := V Shr 1;
    V := NRB;
    PCardH[K] := V And 3; PCardC[K] := (V Shr 2) And 3; PBroke[K] := (V Shr 4) And 1;
    PRank[K] := NRB;
    PType[K] := NRB;
    If PType[K] > PT_HARD Then PType[K] := PT_NORMAL;
    PPawn[K] := NRB Mod 6;
    PNet[K] := NRB - 1;
    If PNet[K] >= MaxP Then PNet[K] := -1;
    PLeft[K] := NRB And 1; PDbl[K] := NRB;
    PName[K] := Copy(NRStr, 1, 16);
  End;
  For K := N To MaxP - 1 Do
  Begin
    PBroke[K] := 1; PNet[K] := -1; PLeft[K] := 0;
  End;
  NeedDraw := 1; PanelDirty := 1;
  NetDecState := Not NetRBad;
End;

{ echange : joueurs, argent, cartes, proprietes (2 x 40 bits) }
Procedure NOTrade;
Var K, J, V : LongInt;
Begin
  NOB(TrA); NOB(TrB); NO32(TrCashA); NO32(TrCashB); NOB(TrCardA); NOB(TrCardB);
  For K := 0 To 4 Do
  Begin
    V := 0;
    For J := 0 To 7 Do If TrGive[K * 8 + J] <> 0 Then V := V Or (1 Shl J);
    NOB(V);
  End;
  For K := 0 To 4 Do
  Begin
    V := 0;
    For J := 0 To 7 Do If TrGet[K * 8 + J] <> 0 Then V := V Or (1 Shl J);
    NOB(V);
  End;
End;

Procedure NRTrade;
Var K, J, V : LongInt;
Begin
  TrA := NRB; TrB := NRB; TrCashA := NR32; TrCashB := NR32; TrCardA := NRB And 1; TrCardB := NRB And 1;
  For K := 0 To 4 Do
  Begin
    V := NRB;
    For J := 0 To 7 Do TrGive[K * 8 + J] := (V Shr J) And 1;
  End;
  For K := 0 To 4 Do
  Begin
    V := NRB;
    For J := 0 To 7 Do TrGet[K * 8 + J] := (V Shr J) And 1;
  End;
End;

{ l'hote diffuse l'etat : s'il a change (au plus un envoi toutes les
  120 ms), toutes les 3 s sinon, ou tout de suite (Force) }
Procedure NetSendState(Force : Boolean);
Var K, T, Same : LongInt;
Begin
  If (NetOn = 0) Or (NetHost = 0) Or (NetH = 0) Or (NP < 2) Then Exit;
  NetEncState;
  T := NowMs - NetLastMs;
  If T < 0 Then T := 100000;
  If Not Force Then
  Begin
    If T < 120 Then Exit;
    Same := Ord(NetOL = NetLastL);
    If Same <> 0 Then
      For K := 5 To NetOL - 1 Do
        If NetOB[K] <> NetLast[K] Then Same := 0;
    If (Same <> 0) And (T < 3000) Then Exit;
  End;
  NetSend(255);
  Move(NetOB, NetLast, NetOL);
  NetLastL := NetOL; NetLastMs := NowMs;
End;

Function NetPlayerOf(Sl : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  If Sl >= 0 Then
    For K := 0 To NP - 1 Do
      If PNet[K] = Sl Then R := K;
  NetPlayerOf := R;
End;

Function NetSlotName(Sl : LongInt) : String;
Var P : LongInt;
Begin
  P := NetPlayerOf(Sl);
  If P >= 0 Then NetSlotName := PName[P]
  Else If (Sl >= 0) And (Sl < MaxP) And (NetNm[Sl] <> '') Then NetSlotName := NetNm[Sl]
  Else NetSlotName := 'Joueur ' + IStr(Sl + 1);
End;

Procedure NetTitle;
Var S : String;
Begin
  If Frame = 0 Then Exit;
  S := 'Immopolis';
  If NetOn <> 0 Then
  Begin
    S := S + ' - en ligne : ' + NetSlotName(NetMe);
    If NetHost <> 0 Then S := S + ' (h'#147'te)';
  End;
  Dummy := WinSetWindowText(Frame, Z2(S));
End;

{ demande a un joueur distant (achat, enchere, dette, echange, prison) :
  l'etat part d'abord, puis la demande ; on attend la reponse sans
  bloquer la fenetre. NA_GONE si le joueur part (l'ordinateur decide). }
Function NetAsk(P, Kind, A, B, C : LongInt) : LongInt;
Var Sv, Dst : LongInt; Q : Array[0..7] Of LongInt;
Begin
  NetAsk := NA_GONE;
  If Not IsRemote(P) Or (NetH = 0) Or (NetWSeq <> 0) Then Exit;
  Dst := PNet[P];
  NetSendState(True);
  Inc(NetSeq);
  If NetSeq > 250 Then NetSeq := 1;
  NOInit('A'); NOB(NetSeq); NOB(Kind); NOB(P); NO32(A); NO32(B); NO32(C);
  If Kind = AK_TRADE Then NOTrade;
  NetSend(Dst);
  NetWSeq := NetSeq; NetWP := P; NetGot := 0; NetAns := 0;
  Sv := Modal;
  Modal := 1;
  Msg := 'En attente de ' + PName[P] + ' (en ligne)...';
  NeedDraw := 1; PanelDirty := 1;
  Refresh;
  While (NetGot = 0) And (NetOn <> 0) And (NetH <> 0) And (PNet[P] = Dst) Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      Dummy := WinPostMsg(Client, WM_QUIT, 0, 0);
      Break;
    End;
    Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  Modal := Sv;
  NetWSeq := 0;
  If NetGot <> 0 Then NetAsk := NetAns;
  Msg := '';
  NeedDraw := 1; PanelDirty := 1;
  LastMs := NowMs;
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
  NfLobby := ProcOf(NetMod, 'GNLOBBY'); NfSend := ProcOf(NetMod, 'GNSEND'); NfNext := ProcOf(NetMod, 'GNNEXT');
  NfInfo := ProcOf(NetMod, 'GNINFO'); NfResult := ProcOf(NetMod, 'GNRESULT'); NfClose := ProcOf(NetMod, 'GNCLOSE');
  NfPeer := ProcOf(NetMod, 'GNPEERNAME'); NfChat := ProcOf(NetMod, 'GNCHAT'); NfPoll := ProcOf(NetMod, 'GNPOLL');
  If (NfLobby = 0) Or (NfSend = 0) Or (NfNext = 0) Or (NfInfo = 0) Or (NfClose = 0) Then NetMod := 0;
End;

{ l'hote se retrouve seul (depart volontaire, connexion perdue) : les
  joueurs distants deviennent des joueurs de l'ordinateur }
Procedure NetDropRemotes;
Var K : LongInt;
Begin
  For K := 0 To NP - 1 Do
    If IsRemote(K) Then
    Begin
      PNet[K] := -1; PLeft[K] := 1;
      If PType[K] = PT_HUMAN Then PType[K] := PT_NORMAL;
    End;
End;

{ quitter la partie en ligne (connexion fermee) ; l'hote garde sa partie,
  un invite voit la sienne arretee }
Procedure NetLeave;
Var K : LongInt;
Begin
  If NetOn = 0 Then Exit;
  If NetHost <> 0 Then NetDropRemotes
  Else If (Phase <> PH_OVER) And (Phase <> PH_NONE) Then
  Begin
    Phase := PH_OVER; Winner := -1; OverDone := 1; NetStopped := 1;
  End;
  If (NetH <> 0) And (NfClose <> 0) Then Dummy := DllCall(NfClose, NetH, 0, 0, 0);
  NetH := 0; NetOn := 0; NetHost := 0; NetWSeq := 0; NetBusy := 0;
  For K := 0 To MaxP - 1 Do PNet[K] := -1;
  NetTitle;
  NeedDraw := 1; PanelDirty := 1;
End;

{ connexion perdue ou hote parti : message montre des que possible }
Procedure NetLost(Why : String);
Var Host : Boolean;
Begin
  Host := NetHost <> 0;
  NetLeave;
  If Host And (Phase <> PH_OVER) And (Phase <> PH_NONE) Then
    AddLog('Partie hors ligne : l''ordinateur remplace les joueurs distants.');
  Msg := Why;
  NetLostTxt := Why;
  NetLostMsg := 1;
End;

Procedure NetPeerLeft(Sl : LongInt);
Var P : LongInt; Nm : String;
Begin
  Nm := NetSlotName(Sl);
  If NetHost <> 0 Then
  Begin
    P := NetPlayerOf(Sl);
    If (Sl >= 0) And (Sl < MaxP) Then NetNm[Sl] := '';
    If P < 0 Then Exit;
    PNet[P] := -1; PLeft[P] := 1;
    If PType[P] = PT_HUMAN Then PType[P] := PT_NORMAL;
    If (Phase <> PH_OVER) And (Phase <> PH_NONE) Then
      AddLog(PName[P] + ' a quitt'#130' la partie : l''ordinateur joue '#133' sa place.');
    NeedDraw := 1; PanelDirty := 1;
  End
  Else If Sl = NetHS Then
  Begin
    If Phase = PH_OVER Then NetLeave
    Else NetLost('L''h'#147'te (' + Nm + ') a quitt'#130' la partie en ligne : elle s''arr'#136'te.');
  End;
End;

{ message court a afficher sur un poste }
Procedure NetInfo(Sl : LongInt; S : String);
Begin
  NOInit('I'); NOStr(S);
  NetSend(Sl);
End;

{ action du joueur de ce poste : directe hors ligne et chez l'hote,
  envoyee a l'hote depuis un poste invite }
Procedure NetReq(Kd : LongInt);
Begin
  If NetGuest Then
  Begin
    NOInit('a'); NOB(Kd);
    NetSend(NetHS);
    Exit;
  End;
  Case Kd Of
    AC_ROLL : RollReq := 1;
    AC_END : EndReq := 1;
    AC_CARD : CardAck := 1;
  End;
End;

{ operations de gestion faites sur un poste invite (NetOp*) : a l'hote }
Procedure NetOpsOut;
Var K : LongInt;
Begin
  NOB(NetOpN);
  For K := 0 To NetOpN - 1 Do
  Begin
    NOB(NetOpK[K]); NOB(NetOpS[K]);
  End;
End;

Procedure NetOpsIn(P : LongInt);
Var K, N, Op, Sq : LongInt;
Begin
  N := NRB;
  For K := 1 To N Do
  Begin
    Op := NRB; Sq := NRB;
    If Not NetRBad Then Dummy := Ord(ManageOp(P, Op, Sq));
  End;
End;

{ chez l'hote : paquet d'un poste (place Sl). Wait : l'hote attend une
  reponse ; seules la reponse et les actions simples sont traitees. }
Procedure NetHostData(Sl : LongInt; Wait : Boolean);
Var P, Kd, Sq, V : LongInt; Ok : Boolean;
Begin
  P := NetPlayerOf(Sl);
  If (P < 0) Or (NetRL < 1) Then Exit;
  NRInit(NetRL);
  Case Chr(NetRB[0]) Of
    'R' :
      Begin
        Sq := NRB; V := NR32;
        If NetRBad Or (NetWSeq = 0) Or (Sq <> NetWSeq) Or (P <> NetWP) Then Exit;
        NetOpsIn(P);
        NetAns := V; NetGot := 1;
      End;
    'a' :
      Begin
        Kd := NRB;
        If NetRBad Or (P <> Cur) Or (PBroke[P] <> 0) Or (Phase = PH_OVER) Or (Phase = PH_NONE) Then Exit;
        Case Kd Of
          AC_ROLL : If Phase = PH_START Then RollReq := 1;
          AC_END : If Phase = PH_END Then EndReq := 1;
          AC_CARD : If Phase = PH_CARD Then CardAck := 1;
          AC_GIVEUP :
            If Not Wait And ((Phase = PH_START) Or (Phase = PH_END)) Then
            Begin
              AddLog(PName[P] + ' abandonne.');
              GoBankrupt(P, -1);
              If Phase <> PH_OVER Then
              Begin
                Phase := PH_END; PhT := 0; EndReq := 1;
              End;
            End;
        End;
      End;
    'm' :
      If Not Wait And (P = Cur) And ((Phase = PH_START) Or (Phase = PH_END)) Then NetOpsIn(P);
    't' :
      If Not Wait And (P = Cur) And ((Phase = PH_START) Or (Phase = PH_END)) Then
      Begin
        NRTrade;
        TrA := P;
        If NetRBad Or (TrB < 0) Or (TrB >= NP) Or (TrB = P) Then Exit;
        If PBroke[TrB] <> 0 Then Exit;
        If TradeCheck <> '' Then
        Begin
          NetInfo(Sl, #144'change impossible : ' + TradeCheck);
          Exit;
        End;
        If IsHuman(TrB) Then Ok := HumanTradeAnswer(TrB) Else Ok := AiTradeAccept(TrB);
        If Ok Then
        Begin
          TradeExecute;
          NetInfo(Sl, PName[TrB] + ' accepte l'''#130'change.');
        End
        Else
        Begin
          AddLog(PName[TrB] + ' refuse un '#130'change propos'#130' par ' + PName[TrA] + '.');
          NetInfo(Sl, PName[TrB] + ' refuse l'''#130'change.');
        End;
      End;
  End;
  NeedDraw := 1; PanelDirty := 1;
End;

{ sur un poste invite : paquet de l'hote }
Procedure NetGuestData(Sl : LongInt);
Var Sq, Kd, P, A, B, C, V : LongInt; S : String;
Begin
  If (Sl <> NetHS) Or (NetRL < 1) Then Exit;
  NRInit(NetRL);
  Case Chr(NetRB[0]) Of
    'T' :
      If NetDecState And (NetStarted = 0) Then
      Begin
        NetStarted := 1; Started := 1; OverDone := 0; NetResSent := 0; NetStopped := 0;
        SelCell := -1; HoverCell := -1; ShowCard := 0;
        GmStartGame;
        NetTitle;
      End;
    'L' :
      Begin
        S := NRStr;
        NetIn := 1;
        AddLog(S);
        NetIn := 0;
      End;
    'S' :
      Begin
        V := NRB;
        If V <= SN_OVER Then
        Begin
          NetIn := 1;
          PlaySnd(V);
          NetIn := 0;
        End;
      End;
    'I' :
      Begin
        S := NRStr;
        Refresh;
        Dummy := Ask(S, 'Immopolis en ligne', MB_OK Or MB_INFORMATION);
      End;
    'A' :
      Begin
        Sq := NRB; Kd := NRB; P := NRB; A := NR32; B := NR32; C := NR32;
        If Kd = AK_TRADE Then NRTrade;
        If NetRBad Or (P >= NP) Or (PNet[P] <> NetMe) Then Exit;
        NetOpN := 0; V := 0;
        Refresh;
        Case Kd Of
          AK_BUY : If (A >= 0) And (A <= 39) Then V := Ord(HumanBuy(P, A));
          AK_BID : If (A >= 0) And (A <= 39) Then V := HumanBid(P, A, B, C);
          AK_RAISE :
            Begin
              HumanRaise(P, A, B);
              V := Ord(PCash[P] >= A);
            End;
          AK_TRADE : If (TrA >= 0) And (TrA < NP) Then V := Ord(HumanTradeAnswer(P));
          AK_JAIL : V := JailDlg(P);
        End;
        NOInit('R'); NOB(Sq); NO32(V); NetOpsOut;
        NetSend(NetHS);
        NetOpN := 0;
        NeedDraw := 1; PanelDirty := 1;
      End;
  End;
End;

{ trames recues (a chaque tic, jamais d'attente) }
Procedure NetPoll;
Var T, K, N, Fr, J : LongInt; Inf : Array[0..1] Of LongInt; Wait : Boolean; S : String;
Begin
  If (NetOn = 0) Or (NetH = 0) Then Exit;
  Wait := NetWSeq <> 0;
  If Not Wait And ((Modal <> 0) Or (NetBusy <> 0)) Then
  Begin
    { une boite est ouverte : on repond seulement au serveur (ping) }
    If NfPoll <> 0 Then Dummy := DllCall(NfPoll, NetH, 0, 0, 0);
    Exit;
  End;
  If Not Wait Then NetBusy := 1;
  For K := 1 To 24 Do
  Begin
    If (NetOn = 0) Or (NetH = 0) Then Break;
    If Wait And (NetGot <> 0) Then Break;
    Inf[0] := 0; Inf[1] := -1;
    T := DllCall(NfNext, NetH, LongInt(@NetRB), 1024, LongInt(@Inf));
    If T = 0 Then Break;
    If (T < 0) Or (T = NET_BYE) Or (T = NET_DENIED) Then
    Begin
      If NetHost <> 0 Then
        NetLost('Connexion au serveur de jeux perdue : la partie continue sur ce poste, l''ordinateur remplace les ' +
                'joueurs distants.')
      Else NetLost('Connexion au serveur de jeux perdue : la partie en ligne s''arr'#136'te.');
      Break;
    End;
    N := Inf[0]; Fr := Inf[1];
    If N > 1024 Then N := 1024;
    If N < 0 Then N := 0;
    NetRL := N;
    If T = NET_START Then NetSawStart := 1
    Else If (T = NET_DATA) And (N >= 1) Then
    Begin
      If NetHost <> 0 Then NetHostData(Fr, Wait) Else NetGuestData(Fr);
    End
    Else If (T = NET_CHAT) And (N >= 1) Then
    Begin
      S := '';
      For J := 1 To NetRB[0] Do
        If J < N Then S := S + Chr(NetRB[J]);
      NetIn := 1;
      AddLog('[' + NetSlotName(Fr) + '] ' + S);
      NetIn := 0;
      PlaySnd(SN_CLICK);
    End
    Else If (T = NET_PEERLEFT) And (N >= 1) And (NetSawStart <> 0) Then NetPeerLeft(NetRB[0]);
  End;
  If Not Wait Then NetBusy := 0;
End;

{ l'hote : les joueurs du salon prennent les premieres places ; la boite
  Nouvelle partie donne les places libres a l'ordinateur }
Procedure NetHostSetup;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxP - 1 Do
    If NetNm[K] <> '' Then
    Begin
      NetCfgSl[N] := K;
      Inc(N);
    End;
  NetCfgN := N;
  For K := 0 To MaxP - 1 Do
  Begin
    NgPawn[K] := K;
    If K < N Then
    Begin
      NgType[K] := PT_HUMAN; NgName[K] := NetNm[NetCfgSl[K]];
    End
    Else
    Begin
      NgType[K] := -1; NgName[K] := AiNames[K];
    End;
  End;
  If N < 2 Then NgType[N] := PT_NORMAL;
  NgLimit := 0;
  Msg := 'Choisissez qui tient les places libres, puis Commencer.';
  Refresh;
  If Not NewGameDlg Then
  Begin
    { boite annulee : les joueurs du salon seuls }
    For K := 0 To MaxP - 1 Do
    Begin
      NgPawn[K] := K;
      If K < N Then
      Begin
        NgType[K] := PT_HUMAN; NgName[K] := NetNm[NetCfgSl[K]];
      End
      Else NgType[K] := -1;
    End;
    If N < 2 Then NgType[N] := PT_NORMAL;
  End;
  For K := 0 To MaxP - 1 Do
  Begin
    PNet[K] := -1; PLeft[K] := 0;
  End;
  StartGame;
  For K := 0 To N - 1 Do PNet[K] := NetCfgSl[K];
  SetMarks;
  NetSendState(True);
  NeedDraw := 1; PanelDirty := 1;
End;

{ Partie -> Jouer en ligne... }
Procedure NetStart;
Var H, K, Sv : LongInt; Inf : Array[0..8] Of LongInt; B : Array[0..63] Of Byte;
Begin
  If NetOn <> 0 Then Exit;
  If NetMod = 0 Then NetLoad;
  If NetMod = 0 Then
  Begin
    Dummy := Ask('Le jeu en ligne demande GAMENET.DLL et le r'#130'seau TCP/IP (composant R'#130'seau de ' +
                 'l''installation).', 'Jouer en ligne', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If GameRunning And (AutoAll = 0) Then
    If Ask('Abandonner la partie en cours pour jouer en ligne ?', 'Immopolis', MB_YESNO Or MB_QUERY) <> MBID_YES Then
      Exit;
  Sv := Modal;
  Modal := 1;
  H := DllCall(NfLobby, Frame, Z(NetGameId), Z2('Immopolis'), NetMaxPl);
  Modal := Sv;
  If Client <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Client);
  LastMs := NowMs;
  If H <= 0 Then
  Begin
    Msg := 'Partie en ligne annul'#130'e.';
    Exit;
  End;
  If GameRunning Then Report(2);
  AutoAll := 0;
  FillChar(Inf, SizeOf(Inf), 0);
  Dummy := DllCall(NfInfo, H, LongInt(@Inf), 0, 0);
  NetH := H; NetOn := 1;
  NetMe := Inf[2]; NetHS := Inf[7];
  If (NetMe < 0) Or (NetMe >= MaxP) Then NetMe := 0;
  If (NetHS < 0) Or (NetHS >= MaxP) Then NetHS := 0;
  NetHost := Ord(NetMe = NetHS);
  NetStarted := 0; NetResSent := 0; NetSawStart := 0; NetStopped := 0; NetWSeq := 0; NetSeq := 0; NetBusy := 0;
  NetLastL := 0; NetLastMs := 0; NetOpN := 0; NetLostMsg := 0;
  For K := 0 To MaxP - 1 Do
  Begin
    NetNm[K] := '';
    FillChar(B, SizeOf(B), 0);
    If (NfPeer <> 0) And (K < Inf[4]) Then
      If DllCall(NfPeer, H, K, LongInt(@B), 40) > 0 Then NetNm[K] := Copy(GetZ(LongInt(@B)), 1, 16);
    PNet[K] := -1; PLeft[K] := 0;
  End;
  If NetNm[NetMe] = '' Then NetNm[NetMe] := 'Joueur';
  NetTitle;
  If NetHost <> 0 Then NetHostSetup
  Else
  Begin
    { invite : l'etat de l'hote arrive quand il a choisi les places }
    NP := 0; Phase := PH_NONE; Started := 0; NLog := 0; Cur := 0; Winner := -1; OverDone := 1;
    SelCell := -1; HoverCell := -1;
    For K := 0 To MaxP - 1 Do PBroke[K] := 1;
    For K := 0 To 39 Do
    Begin
      Owner[K] := -1; Bld[K] := 0; Mort[K] := 0;
    End;
    NetIn := 1;
    AddLog('En ligne : vous ' + #136'tes ' + NetNm[NetMe] + '. L''h'#147'te est ' + NetSlotName(NetHS) + '.');
    NetIn := 0;
  End;
  NeedDraw := 1; PanelDirty := 1;
  Redraw;
End;

{ Partie -> Message aux joueurs... }
Procedure NetChatDlg;
Begin
  If (NetOn = 0) Or (NetH = 0) Or (NfChat = 0) Then
  Begin
    Msg := 'Les messages servent en ligne (Partie -> Jouer en ligne).';
    Exit;
  End;
  NetChatTxt := '';
  DlgNew('Message aux joueurs', 380, 100);
  DText('Votre message, envoy'#130' '#133' tout le salon :', 10, 8, 360, 16, 98);
  DEntry('', 10, 30, 360, ID_CHAT, 60);
  DButton('~Envoyer', 80, 64, 100, DID_OK, True);
  DButton('Annuler', 200, 64, 100, DID_CANCEL, False);
  DlgKind := DK_CHAT;
  If (DlgRun = DID_OK) And (NetChatTxt <> '') And (NetOn <> 0) And (NetH <> 0) Then
    Dummy := DllCall(NfChat, NetH, Z(NetChatTxt), 0, 0);
End;

{ ---------- actions du joueur humain ---------- }

Function MyTurn(Quiet : Boolean) : Boolean;
Begin
  MyTurn := HumanTurn And ((Phase = PH_START) Or (Phase = PH_END));
  If Not Quiet And Not (HumanTurn And ((Phase = PH_START) Or (Phase = PH_END))) Then
  Begin
    If Phase = PH_OVER Then Msg := 'La partie est termin'#130'e : Partie -> Nouvelle partie (F2).'
    Else Msg := 'Attendez votre tour.';
  End;
End;

Procedure CmRoll;
Begin
  If HumanTurn And (Phase = PH_CARD) Then
  Begin
    NetReq(AC_CARD);
    Exit;
  End;
  If HumanTurn And (Phase = PH_START) Then NetReq(AC_ROLL)
  Else If HumanTurn And (Phase = PH_END) Then Msg := 'Vous avez d'#130'j'#133' lanc'#130' : terminez le tour (Entr'#130'e).'
  Else Dummy := MyTurn(False);
End;

Procedure CmEnd;
Begin
  If HumanTurn And (Phase = PH_CARD) Then
  Begin
    NetReq(AC_CARD);
    Exit;
  End;
  If HumanTurn And (Phase = PH_END) Then NetReq(AC_END)
  Else If HumanTurn And (Phase = PH_START) Then Msg := 'Lancez d''abord les d'#130's (Espace).'
  Else Dummy := MyTurn(False);
End;

Procedure CmManage(Mode : LongInt);
Var K, N : LongInt;
Begin
  If Not MyTurn(False) Then Exit;
  N := 0;
  For K := 0 To 39 Do
    If Owner[K] = Cur Then Inc(N);
  If N = 0 Then
  Begin
    Msg := 'Vous ne poss'#130'dez encore aucune propri'#130't'#130'.';
    Exit;
  End;
  NetOpN := 0;
  ManageDlg(Cur, Mode);
  { poste invite : les operations faites sur la copie partent a l'hote }
  If NetGuest And (NetOpN > 0) Then
  Begin
    NOInit('m'); NetOpsOut;
    NetSend(NetHS);
    NetOpN := 0;
  End;
  Refresh;
End;

Procedure CmTrade;
Var Ok : Boolean; S : String;
Begin
  If Not MyTurn(False) Then Exit;
  If Not TradeDlg(Cur) Then
  Begin
    NeedDraw := 1;
    Exit;
  End;
  S := TradeText;
  If NetGuest Then
  Begin
    { poste invite : la proposition part a l'hote, qui la fait juger }
    NOInit('t'); NOTrade;
    NetSend(NetHS);
    Msg := 'Proposition d'''#130'change envoy'#130'e '#133' ' + PName[TrB] + '...';
    NeedDraw := 1;
    Exit;
  End;
  If IsRemote(TrB) Then
  Begin
    Ok := HumanTradeAnswer(TrB);
    If Ok Then Dummy := Ask(PName[TrB] + ' accepte l'''#130'change.', #144'change', MB_OK Or MB_INFORMATION)
    Else Dummy := Ask(PName[TrB] + ' refuse l'''#130'change.', #144'change', MB_OK Or MB_INFORMATION);
  End
  Else If IsHuman(TrB) Then Ok := HumanTradeAnswer(TrB)
  Else
  Begin
    Ok := AiTradeAccept(TrB);
    If Ok Then Dummy := Ask(PName[TrB] + ' accepte l'''#130'change.', #144'change', MB_OK Or MB_INFORMATION)
    Else Dummy := Ask(PName[TrB] + ' refuse l'''#130'change.', #144'change', MB_OK Or MB_INFORMATION);
  End;
  If Ok Then TradeExecute
  Else AddLog(PName[TrB] + ' refuse un '#130'change propos'#130' par ' + PName[TrA] + '.');
  NeedDraw := 1; PanelDirty := 1;
  Refresh;
  S := '';
End;

Procedure CmGiveUp;
Begin
  If Not MyTurn(False) Then Exit;
  If Ask(PName[Cur] + ', abandonner la partie ? Vos propri'#130't'#130's iront aux ench'#138'res.', 'Abandonner',
         MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  If NetGuest Then
  Begin
    NetReq(AC_GIVEUP);
    Exit;
  End;
  AddLog(PName[Cur] + ' abandonne.');
  GoBankrupt(Cur, -1);
  If Phase <> PH_OVER Then
  Begin
    Phase := PH_END; PhT := 0; EndReq := 1;
  End;
  NeedDraw := 1; PanelDirty := 1;
End;

{ ---------- textes d'aide ---------- }

Procedure ShowRules;
Begin
  ViewClr;
  ViewAdd('R'#138'gles du jeu d''Immopolis');
  ViewAdd('');
  ViewAdd('But : rester le dernier joueur solvable, ou '#136'tre le plus riche quand la limite choisie (temps ou tours) est atteinte.');
  ViewAdd('');
  ViewAdd('D'#130'part : chaque joueur re'#135'oit 1 500 $. On lance deux d'#130's et on avance son pion. Chaque passage par le D'#130'part rapporte 200 $.');
  ViewAdd('Doubles : un double fait rejouer ; au troisi'#138'me double de suite, on va directement en prison.');
  ViewAdd('');
  ViewAdd('Propri'#130't'#130's : sur un terrain, une gare ou une compagnie libre, on peut l''acheter au prix indiqu'#130'. Sinon, elle est mise aux ench'#138'res entre tous les joueurs.');
  ViewAdd('Loyers : le visiteur paie le loyer au propri'#130'taire. Il est doubl'#130' sur un terrain nu si le propri'#130'taire poss'#138'de tout le groupe de couleur.');
  ViewAdd('Gares : 25, 50, 100 ou 200 $ selon le nombre de gares du propri'#130'taire.');
  ViewAdd('Compagnies (Hydro-Cit'#130', Soci'#130't'#130' des Eaux Vives) : 4 fois les d'#130's avec une compagnie, 10 fois avec les deux.');
  ViewAdd('');
  ViewAdd('Constructions : avec tout un groupe de couleur sans hypoth'#138'que, on construit des maisons, puis un h'#147'tel (apr'#138's 4 maisons). La construction est '#130'gale : un terrain ne peut avoir plus d''une maison de plus que les autres du groupe ; la vente aussi se fait de fa'#135'on '#130'gale.');
  ViewAdd('La banque n''a que 32 maisons et 12 h'#147'tels. Un b'#131'timent se revend '#133' la banque pour la moiti'#130' de son prix.');
  ViewAdd('');
  ViewAdd('Hypoth'#138'ques : une propri'#130't'#130' sans b'#131'timent dans son groupe s''hypoth'#138'que pour la moiti'#130' de son prix. Elle ne rapporte plus de loyer. On l''en l'#138've en payant la valeur plus 10 %.');
  ViewAdd('');
  ViewAdd('Prison : on y va par la case Allez en prison, une carte ou trois doubles. Pour sortir : payer 50 $ avant de lancer, utiliser une carte de sortie, ou faire un double. Au troisi'#138'me essai manqu'#130', on paie 50 $ et on avance.');
  ViewAdd('Sur la case Prison sans y '#136'tre envoy'#130', on est en simple visite.');
  ViewAdd('');
  ViewAdd('Cartes : Hasard et Coffre commun ont chacune 16 cartes (d'#130'placements, gains, paiements, r'#130'parations, sortie de prison).');
  ViewAdd('Taxes : Imp'#147't foncier 200 $, Taxe de prestige 100 $. Le Stationnement gratuit est un simple repos.');
  ViewAdd('');
  ViewAdd(#144'changes : pendant son tour, on peut proposer '#133' un autre joueur un '#130'change de propri'#130't'#130's (sans b'#131'timent dans leur groupe), d''argent et de cartes de sortie. Une propri'#130't'#130' hypoth'#130'qu'#130'e re'#135'ue co'#150'te 10 % de frais.');
  ViewAdd('');
  ViewAdd('Faillite : un joueur qui ne peut pas payer, m'#136'me en vendant et en hypoth'#130'quant, fait faillite. Ses biens vont '#133' son cr'#130'ancier ; envers la banque, ses propri'#130't'#130's sont mises aux ench'#138'res.');
  ViewAdd('');
  ViewAdd('Ordinateur : niveau facile, normal ou difficile. Il ach'#138'te, ench'#130'rit, construit, hypoth'#138'que et propose des '#130'changes.');
  ViewRun('R'#138'gles d''Immopolis');
End;

Procedure ShowKeys;
Begin
  ViewClr;
  ViewAdd('Commandes d''Immopolis');
  ViewAdd('');
  ViewAdd('Espace : lancer les d'#130's, ou continuer apr'#138's une carte.');
  ViewAdd('Entr'#130'e : terminer le tour.');
  ViewAdd('C : constructions (maisons et h'#147'tels).');
  ViewAdd('H : hypoth'#138'ques et ventes de b'#131'timents.');
  ViewAdd('E : proposer un '#130'change.');
  ViewAdd('J : journal de la partie.');
  ViewAdd('Fl'#138'ches : choisir une case et voir sa fiche ; '#144'chap : fermer la fiche.');
  ViewAdd('F1 : r'#138'gles ; F2 : nouvelle partie ; F3 : ouvrir ; F4 : enregistrer.');
  ViewAdd('');
  ViewAdd('Souris : un clic sur une case montre son titre de propri'#130't'#130' ; le survol donne son nom complet. Les boutons du panneau de droite font les m'#136'mes actions que le menu Joueur.');
  ViewAdd('');
  ViewAdd('Param'#138'tres : /SEED:n (tirages reproductibles), /AUTO (d'#130'monstration, tous les joueurs sont l''ordinateur), /NOSOUND (sans son), /TEST (essais sur COM1).');
  ViewAdd('');
  ViewAdd('Enregistrement : ' + SaveName + ' (au d'#130'but ou '#133' la fin d''un tour).');
  ViewRun('Commandes d''Immopolis');
End;

Procedure ShowCards;
Var D, K : LongInt;
Begin
  ViewClr;
  For D := 0 To 1 Do
  Begin
    ViewAdd('Cartes ' + DeckName(D) + ' (16)');
    ViewAdd('');
    For K := 0 To 15 Do ViewAdd(IStr(K + 1) + '. ' + CardText(D, K, 0) + ' ' + CardText(D, K, 1));
    ViewAdd('');
  End;
  ViewRun('Cartes Hasard et Coffre commun');
End;

Procedure ShowJournal;
Var K : LongInt;
Begin
  ViewClr;
  For K := 0 To NLog - 1 Do ViewAdd(LogT[K]);
  If NView = 0 Then ViewAdd('(journal vide)');
  ViewRun('Journal de la partie');
End;

Procedure ShowAbout;
Begin
  LClr;
  LAdd('Immopolis' + #13#10 + 'Jeu de propri'#130't'#130's immobili'#138'res pour OS2-Zero' + #13#10 + #13#10);
  LAdd('Quarante cases, vingt-deux terrains en huit quartiers, quatre gares, deux compagnies, ');
  LAdd('les cartes Hasard et Coffre commun ; de 2 '#133' 6 joueurs, humains ou ordinateur (trois niveaux).' + #13#10 + #13#10);
  LAdd('D''apr'#138's un prototype du d'#130'p'#147't 7iles, adapt'#130' '#133' Presentation Manager.' + #13#10);
  LAdd('Sylvain Maltais - www.gladir.com/os2-0' + #13#10);
  If GmMod <> 0 Then LAdd(#13#10 + 'Meilleur score : ' + MStr(GmBest));
  Dummy := LMsgBox('A propos d''Immopolis', MB_OK Or MB_INFORMATION);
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
  If Rc <> 0 Then Dummy := Ask('Statistiques de jeu (GAMESTAT.EXE) introuvable.', 'Immopolis', MB_OK Or MB_WARNING);
End;

{ ---------- menus ---------- }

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
Var K : LongInt;
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie...' + #9 + 'F2');
  MItem(MIS_TEXT, 0, CM_ONLINE, 'Jouer en ~ligne...');
  MItem(MIS_TEXT, 0, CM_CHAT, '~Message aux joueurs...' + #9 + 'M');
  MItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir' + #9 + 'F3');
  MItem(MIS_TEXT, 0, CM_SAVE, '~Enregistrer' + #9 + 'F4');
  MSep;
  MItem(MIS_TEXT, 0, CM_JOURNAL, '~Journal...' + #9 + 'J');
  MItem(MIS_TEXT, 0, CM_STATS, '~Statistiques de jeu...');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 110, '~Joueur');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_ROLL, '~Lancer les d'#130's' + #9 + 'Espace');
  MItem(MIS_TEXT, 0, CM_END, '~Terminer le tour' + #9 + 'Entr'#130'e');
  MSep;
  MItem(MIS_TEXT, 0, CM_BUILD, '~Constructions...' + #9 + 'C');
  MItem(MIS_TEXT, 0, CM_MORT, '~Hypoth'#138'ques et ventes...' + #9 + 'H');
  MItem(MIS_TEXT, 0, CM_TRADE, #144'~changer...' + #9 + 'E');
  MSep;
  MItem(MIS_TEXT, 0, CM_GIVEUP, '~Abandonner');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 120, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_SPD0, 'Vitesse ~lente');
  MItem(MIS_TEXT, 0, CM_SPD1, 'Vitesse ~normale');
  MItem(MIS_TEXT, 0, CM_SPD2, 'Vitesse ~rapide');
  MSep;
  MItem(MIS_TEXT, 0, CM_ANIM, '~Animations');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MSep;
  For K := 0 To 6 Do
    If K = 0 Then MItem(MIS_TEXT, 0, CM_LIM0, 'Sans ~limite')
    Else MItem(MIS_TEXT, 0, CM_LIM0 + K, 'Limite : ' + LimName[K]);
  MSep;
  MItem(MIS_TEXT, 0, CM_DEMO, '~D'#130'monstration');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 130, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R'#138'gles du jeu' + #9 + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_CARDS, 'Les c~artes');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, 'A ~propos d''Immopolis');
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
Var K : LongInt;
Begin
  If Frame = 0 Then Exit;
  SetMark(CM_SPD0, Speed = 0); SetMark(CM_SPD1, Speed = 1); SetMark(CM_SPD2, Speed = 2);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_ANIM, AnimOn <> 0); SetMark(CM_DEMO, AutoAll <> 0);
  For K := 0 To 6 Do SetMark(CM_LIM0 + K, Limit = K);
End;

Procedure Command(Id : LongInt);
Begin
  { en ligne : ce qui toucherait a la partie de reference est refuse }
  If NetOn <> 0 Then
  Begin
    If (Id = CM_OPEN) Or (Id = CM_SAVE) Or (Id = CM_DEMO) Or (NetGuest And (Id >= CM_LIM0) And (Id <= CM_LIM0 + 6))
    Then
    Begin
      If NetGuest And (Id >= CM_LIM0) Then Msg := 'La limite de la partie en ligne est choisie par l''h'#147'te.'
      Else Msg := 'Indisponible pendant une partie en ligne.';
      SetMarks;
      Refresh;
      Exit;
    End;
    If (Id = CM_NEW) Or (Id = CM_ONLINE) Then
    Begin
      If Ask('Quitter la partie en ligne ?', 'Immopolis en ligne', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
      If GameRunning Then Report(2);
      NetLeave;
      Phase := PH_NONE; Started := 0;
    End;
  End;
  Case Id Of
    CM_NEW : AskNewGame;
    CM_ONLINE : NetStart;
    CM_CHAT : NetChatDlg;
    CM_OPEN : CmOpen;
    CM_SAVE : CmSave;
    CM_JOURNAL : ShowJournal;
    CM_STATS : RunStats;
    CM_QUIT : Dummy := WinPostMsg(Frame, WM_CLOSE, 0, 0);
    CM_ROLL : CmRoll;
    CM_END : CmEnd;
    CM_BUILD : CmManage(0);
    CM_MORT : CmManage(1);
    CM_TRADE : CmTrade;
    CM_GIVEUP : CmGiveUp;
    CM_SPD0, CM_SPD1, CM_SPD2 : Speed := Id - CM_SPD0;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_ANIM :
      Begin
        AnimOn := 1 - AnimOn;
        Fast := 1 - AnimOn;
      End;
    CM_DEMO :
      If AutoAll <> 0 Then
      Begin
        AutoAll := 0;
        NgDefaults;
        StartGame;
      End
      Else
      Begin
        If GameRunning Then
          If Ask('Arr'#136'ter la partie en cours et lancer la d'#130'monstration ?', 'Immopolis', MB_YESNO Or MB_QUERY) <> MBID_YES
          Then Exit;
        If GameRunning Then Report(2);
        StartDemo;
      End;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
    CM_CARDS : ShowCards;
    CM_ABOUT : ShowAbout;
  Else
    If (Id >= CM_LIM0) And (Id <= CM_LIM0 + 6) Then
    Begin
      Limit := Id - CM_LIM0;
      AddLog('Limite de la partie : ' + LimName[Limit] + '.');
      If GameRunning And LimitReached And (Phase = PH_END) Then
      Begin
        { la limite deja atteinte s'applique a la fin du tour }
      End;
    End;
  End;
  SetMarks;
  NeedDraw := 1; PanelDirty := 1;
  Refresh;
End;

{ ---------- minuterie ---------- }

Function StatusFor : String;
Var S : String;
Begin
  S := '';
  If (NetOn <> 0) And (NetHost = 0) And (NetStarted = 0) Then
    S := 'En ligne : ' + NetSlotName(NetHS) + ' (h'#147'te) pr'#130'pare la partie...'
  Else If (Phase = PH_OVER) And (NetStopped <> 0) Then
    S := 'Partie en ligne arr'#136't'#130'e. Partie -> Nouvelle partie (F2) ou Jouer en ligne.'
  Else If Phase = PH_OVER Then
  Begin
    If AutoAll <> 0 Then S := 'D'#130'monstration termin'#130'e : une nouvelle commence bient'#147't.'
    Else S := 'Partie termin'#130'e. Partie -> Nouvelle partie (F2) pour rejouer.';
  End
  Else If AutoAll <> 0 Then S := 'D'#130'monstration : appuyez sur une touche pour jouer.'
  Else If HumanTurn Then
  Begin
    Case Phase Of
      PH_START :
        If PJail[Cur] <> 0 Then S := PName[Cur] + ' (en prison) : Espace pour tenter un double.'
        Else S := PName[Cur] + ' : lancez les d'#130's (Espace).';
      PH_CARD : S := PName[Cur] + ' : Espace pour appliquer la carte.';
      PH_END : S := 'Fin du tour : Entr'#130'e.  C : construire, H : hypoth'#130'quer, E : '#130'changer.';
    Else
      S := PName[Cur] + ' joue...';
    End;
    If NetOn <> 0 Then S := 'A vous : ' + S;
  End
  Else If (Phase <> PH_NONE) And IsRemote(Cur) Then S := PName[Cur] + ' (en ligne) joue...'
  Else If Phase <> PH_NONE Then S := PName[Cur] + ' (ordinateur) joue...';
  StatusFor := S;
End;

Procedure TimerTick;
Var Now, Dt, Cap, C, Ob : LongInt;
Begin
  If (Modal <> 0) Or (Client = 0) Then Exit;
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  { hors ligne, la partie attend quand la fenetre n'est pas active ; en
    ligne, les autres joueurs n'attendent pas }
  If (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Or
     ((NetOn = 0) And (WinQueryActiveWindow(HWND_DESKTOP) <> Frame)) Then
  Begin
    WasActive := 0;
    LastMs := NowMs;
    Exit;
  End;
  Now := NowMs;
  Dt := Now - LastMs;
  LastMs := Now;
  If (Dt < 0) Or (Dt > 1000) Then Dt := 30;
  If WasActive = 0 Then
  Begin
    WasActive := 1;
    Dt := 0;
  End;
  Ob := Blink Div 10;
  Inc(Blink);
  If Blink Div 10 <> Ob Then NeedDraw := 1;
  If BtnHot >= 0 Then
  Begin
    Inc(BtnT);
    If BtnT > 4 Then
    Begin
      BtnHot := -1;
      PanelDirty := 1;
    End;
  End;
  If NetLostMsg <> 0 Then
  Begin
    NetLostMsg := 0;
    Msg := NetLostTxt;
    Refresh;
    Dummy := Ask(NetLostTxt, 'Immopolis en ligne', MB_OK Or MB_INFORMATION);
    LastMs := NowMs;
    Exit;
  End;
  { poste invite : l'etat vient de l'hote ; ici, seulement les des qui
    roulent, la fin de partie et la barre d'etat }
  If NetGuest Then
  Begin
    PhT := PhT + Dt;
    If (Phase = PH_ROLL) And ((PhT Div 70) <> RollT) Then
    Begin
      RollT := PhT Div 70;
      AnimD1 := Rnd(6) + 1; AnimD2 := Rnd(6) + 1;
      NeedDraw := 1;
    End;
    If (Phase = PH_OVER) And (OverDone = 0) And (NetStarted <> 0) Then
    Begin
      Refresh;
      GameEnded;
      LastMs := NowMs;
    End;
    Msg := StatusFor;
    If (NeedDraw <> 0) Or (PanelDirty <> 0) Or (StatusText <> LastMsg) Then Refresh;
    Exit;
  End;
  If (Phase <> PH_OVER) And (Phase <> PH_NONE) Then GameMs := GameMs + Dt;
  PhT := PhT + Dt;
  Fast := 1 - AnimOn;
  Case Phase Of
    PH_START :
      If IsHuman(Cur) Then
      Begin
        If (PJail[Cur] <> 0) And (JailAsked = 0) Then
        Begin
          JailAsked := 1;
          Refresh;
          C := JailDlg(Cur);
          If C = 1 Then
          Begin
            If PayTo(Cur, 50, -1) Then
            Begin
              PJail[Cur] := 0; PJailT[Cur] := 0;
              AddLog(PName[Cur] + ' paie 50 $ et sort de prison.');
              PlaySnd(SN_PAY);
            End
            Else AfterLand(Cur);
          End
          Else If C = 2 Then UseJailCard(Cur);
          LastMs := NowMs;
          NeedDraw := 1; PanelDirty := 1;
        End
        Else If RollReq <> 0 Then StartRoll;
      End
      Else If PhT >= ThinkMsT[Speed] Then
      Begin
        AiPreRoll(Cur);
        If PBroke[Cur] <> 0 Then AfterLand(Cur) Else StartRoll;
        NeedDraw := 1; PanelDirty := 1;
      End;
    PH_ROLL :
      Begin
        If (PhT Div 70) <> RollT Then
        Begin
          RollT := PhT Div 70;
          AnimD1 := Rnd(6) + 1; AnimD2 := Rnd(6) + 1;
          NeedDraw := 1;
        End;
        If (PhT >= DiceMsT[Speed]) Or (Fast <> 0) Then
        Begin
          RollT := -1;
          ResolveRoll;
          NeedDraw := 1; PanelDirty := 1;
        End;
      End;
    PH_MOVE :
      If (Fast <> 0) Or (MoveLeft <= 0) Then
      Begin
        PDisp[Cur] := PPos[Cur]; MoveLeft := 0;
        LandOn(Cur);
        NeedDraw := 1; PanelDirty := 1;
      End
      Else If PhT >= StepMsT[Speed] Then
      Begin
        PhT := 0;
        PDisp[Cur] := (PDisp[Cur] + MoveDir + 40) Mod 40;
        Dec(MoveLeft);
        PlaySnd(SN_STEP);
        NeedDraw := 1;
        If (MoveLeft <= 0) Or (PDisp[Cur] = PPos[Cur]) Then
        Begin
          PDisp[Cur] := PPos[Cur]; MoveLeft := 0;
          LandOn(Cur);
          PanelDirty := 1;
        End;
      End;
    PH_CARD :
      If (IsHuman(Cur) And (CardAck <> 0)) Or (Not IsHuman(Cur) And (PhT >= CardMsT[Speed])) Then
      Begin
        CardAck := 0;
        ApplyCard(Cur);
        NeedDraw := 1; PanelDirty := 1;
      End;
    PH_END :
      If PBroke[Cur] <> 0 Then
      Begin
        If PhT >= 300 Then NextPlayer;
      End
      Else If IsHuman(Cur) Then
      Begin
        If EndReq <> 0 Then
        Begin
          EndReq := 0;
          NextPlayer;
          NeedDraw := 1; PanelDirty := 1;
        End;
      End
      Else If PhT >= ThinkMsT[Speed] Then
      Begin
        AiManage(Cur);
        NextPlayer;
        NeedDraw := 1; PanelDirty := 1;
      End;
    PH_OVER :
      Begin
        If OverDone = 0 Then
        Begin
          NetSendState(True);
          Refresh;
          GameEnded;
          LastMs := NowMs;
        End;
        OverMs := OverMs + Dt;
        If (AutoAll <> 0) And (OverMs > 8000) Then StartDemo;
      End;
  End;
  If (Phase <> PH_OVER) And (Phase <> PH_NONE) Then
    If LimitReached And (Phase = PH_START) And (LimKind[Limit] = 1) Then EndByLimit;
  If (NetOn <> 0) And (NetHost <> 0) Then NetSendState(False);
  Msg := StatusFor;
  If (NeedDraw <> 0) Or (PanelDirty <> 0) Or (StatusText <> LastMsg) Then Refresh;
End;

{ ---------- clavier et souris ---------- }

Procedure SelMove(D : LongInt);
Begin
  If SelCell < 0 Then SelCell := PPos[Cur]
  Else SelCell := (SelCell + D + 40) Mod 40;
  NeedDraw := 1; PanelDirty := 1;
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
      AutoAll := 0;
      Report(2);
      NgDefaults;
      StartGame;
      SetMarks;
      Exit;
    End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
      VK_F3 : Begin Command(CM_OPEN); Exit; End;
      VK_F4 : Begin Command(CM_SAVE); Exit; End;
      VK_SPACE : Begin Command(CM_ROLL); Exit; End;
      VK_ENTER, VK_NEWLINE : Begin Command(CM_END); Exit; End;
      VK_ESC :
        Begin
          If HumanTurn And (Phase = PH_CARD) Then NetReq(AC_CARD)
          Else
          Begin
            SelCell := -1;
            NeedDraw := 1; PanelDirty := 1;
          End;
          Exit;
        End;
      VK_LEFT : Begin SelMove(1); Exit; End;
      VK_RIGHT : Begin SelMove(-1); Exit; End;
      VK_UP : Begin SelMove(1); Exit; End;
      VK_DOWN : Begin SelMove(-1); Exit; End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case Chr(Ch) Of
      ' ' : Command(CM_ROLL);
      'c', 'C' : Command(CM_BUILD);
      'h', 'H' : Command(CM_MORT);
      'e', 'E' : Command(CM_TRADE);
      'j', 'J' : Command(CM_JOURNAL);
      'm', 'M' : Command(CM_CHAT);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

Procedure MouseDown(X, Y : LongInt);
Var Bx, By, C, B : LongInt;
Begin
  If AutoAll <> 0 Then Exit;
  Bx := X - OX; By := Y - OY;
  If (Bx >= 0) And (Bx < BW) And (By >= 0) And (By < BH) Then
  Begin
    If HumanTurn And (Phase = PH_CARD) Then
    Begin
      NetReq(AC_CARD);
      Exit;
    End;
    C := CellAt(Bx, By);
    If (C < 0) Or (C = SelCell) Then SelCell := -1 Else SelCell := C;
    PlaySnd(SN_CLICK);
    NeedDraw := 1; PanelDirty := 1;
    Refresh;
    Exit;
  End;
  Bx := X - PX0;
  If (Bx >= 0) And (Bx < PW) And (By >= 0) And (By < PH) Then
  Begin
    B := BtnAt(Bx, By);
    If B < 0 Then Exit;
    BtnHot := B; BtnT := 0;
    PanelDirty := 1;
    Refresh;
    If Not BtnOn(B) Then
    Begin
      Dummy := MyTurn(False);
      Exit;
    End;
    PlaySnd(SN_CLICK);
    Case B Of
      0 : Command(CM_ROLL);
      1 : Command(CM_END);
      2 : Command(CM_BUILD);
      3 : Command(CM_MORT);
      4 : Command(CM_TRADE);
    End;
  End;
End;

Procedure MouseMove(X, Y : LongInt);
Var Bx, By, C : LongInt;
Begin
  Bx := X - OX; By := Y - OY;
  C := -1;
  If (Bx >= 0) And (Bx < BW) And (By >= 0) And (By < BH) Then C := CellAt(Bx, By);
  If C <> HoverCell Then
  Begin
    HoverCell := C;
    NeedDraw := 1; PanelDirty := 1;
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
        NetPoll;
        TimerTick;
      End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        If Modal = 0 Then MouseDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        If Modal = 0 Then MouseMove(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
      End;
    WM_COMMAND : If Modal = 0 Then Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_STARTUP :
      Begin
        If AutoAll <> 0 Then StartDemo Else AskNewGame;
        SetMarks;
      End;
    WM_CHAR :
      If (Modal <> 0) Or Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2)
      Else MainProc := 1;
    WM_CLOSE :
      Begin
        If GameRunning Then Report(2);
        NetLeave;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST) : resultats sur COM1                                    }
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

{ partie d'essai : N joueurs de l'ordinateur, sans argent ni propriete }
Procedure TSetup(N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxP - 1 Do
  Begin
    NgPawn[K] := K; NgName[K] := AiNames[K];
    If K < N Then NgType[K] := PT_NORMAL Else NgType[K] := -1;
  End;
  NgLimit := 0;
  SetupGame;
  Fast := 1;
End;

Procedure Give(P, Sq : LongInt);
Begin
  Owner[Sq] := P; Bld[Sq] := 0; Mort[Sq] := 0;
End;

{ invariants : banque, construction egale, argent }
Function Invariants(Var Why : String) : Boolean;
Var K, H, Ht, G : LongInt;
Begin
  Invariants := False;
  H := 0; Ht := 0;
  For K := 0 To 39 Do
  Begin
    If Bld[K] = 5 Then Inc(Ht) Else H := H + Bld[K];
    If (Bld[K] > 0) And ((Owner[K] < 0) Or (SqKind[K] <> SK_LOT) Or (Mort[K] <> 0)) Then
    Begin
      Why := 'batiment sans proprietaire ou hypotheque : case ' + IStr(K);
      Exit;
    End;
    If (Owner[K] >= 0) And (PBroke[Owner[K]] <> 0) Then
    Begin
      Why := 'propriete d''un joueur en faillite : case ' + IStr(K);
      Exit;
    End;
  End;
  If (H + HouseBank <> 32) Or (Ht + HotelBank <> 12) Then
  Begin
    Why := 'maisons ' + IStr(H) + '+' + IStr(HouseBank) + ', hotels ' + IStr(Ht) + '+' + IStr(HotelBank);
    Exit;
  End;
  For G := 1 To 8 Do
    If GroupMax(G) - GroupMin(G) > 1 Then
    Begin
      Why := 'construction inegale dans le groupe ' + IStr(G);
      Exit;
    End;
  For K := 0 To NP - 1 Do
    If (PBroke[K] = 0) And (PCash[K] < 0) Then
    Begin
      Why := 'argent negatif : ' + PName[K];
      Exit;
    End;
  Why := '';
  Invariants := True;
End;

{ une partie complete de l'ordinateur ; rend le nombre de tours (-1 si elle ne finit pas) }
Function AutoGame(N, Lim : LongInt; Var Why : String) : LongInt;
Var K, Steps : LongInt;
Begin
  For K := 0 To MaxP - 1 Do
  Begin
    NgPawn[K] := K; NgName[K] := AiNames[K];
    If K < N Then NgType[K] := 1 + (K + Seed) Mod 3 Else NgType[K] := -1;
  End;
  NgLimit := Lim;
  SetupGame;
  Fast := 1;
  Steps := 0;
  Why := '';
  While (Phase <> PH_OVER) And (Steps < 400000) Do
  Begin
    SimStep;
    Inc(Steps);
    If (Steps Mod 50) = 0 Then
      If Not Invariants(Why) Then
      Begin
        AutoGame := -2;
        Exit;
      End;
  End;
  If Phase <> PH_OVER Then AutoGame := -1 Else AutoGame := Rounds;
End;

Function StateSum : LongInt;
Var K, S : LongInt;
Begin
  S := NP * 7 + Cur * 13 + Rounds * 17 + HouseBank * 19 + HotelBank * 23 + HzPtr * 29 + CfPtr * 31 + Limit;
  For K := 0 To MaxP - 1 Do
    S := S + (PCash[K] + PPos[K] * 3 + PJail[K] * 5 + PCardH[K] * 7 + PCardC[K] * 11 + PBroke[K] * 13 + PPawn[K]) * (K + 1)
         + Length(PName[K]);
  For K := 0 To 39 Do S := S + (Owner[K] + 2) * (K + 1) + Bld[K] * 37 * K + Mort[K] * 41;
  For K := 0 To 15 Do S := S + HzDeck[K] * K + CfDeck[K] * K * 3;
  StateSum := S;
End;

{ somme de ce que transporte l'etat en ligne (paquet 'T') }
Function NetSumT : LongInt;
Var K, S : LongInt;
Begin
  S := NP * 7 + Cur * 13 + Phase * 3 + Dice1 * 5 + Dice2 * 11 + (Winner + 1) * 17 + Rounds * 19 + HouseBank * 23 +
       HotelBank * 29 + Limit * 31 + CardDeck + CardNo * 37 + HzHeld * 41 + CfHeld * 43 + LastRoll;
  For K := 0 To NP - 1 Do
    S := S + (PCash[K] + PPos[K] * 3 + PDisp[K] * 5 + PJail[K] * 7 + PJailT[K] * 11 + PCardH[K] * 13 + PCardC[K] * 17 +
         PBroke[K] * 19 + PRank[K] * 23 + PType[K] * 29 + PPawn[K] * 31 + PNet[K] * 37 + PLeft[K] * 41 +
         PDbl[K] * 43 + Length(PName[K])) * (K + 1);
  For K := 0 To 39 Do S := S + (Owner[K] + 2) * (K + 1) + Bld[K] * 37 * K + Mort[K] * 41;
  NetSumT := S;
End;

Procedure RunTests;
Var K, J, N, G, P, C, V, R, Bad_, Wins, Sum, X1, Y1, X2, Y2, Cash0, D, E, Total : LongInt;
    S, Why : String; Ok : Boolean;
Begin
  TOk := 0; TBad := 0; TLog := 0;
  Log('IMMOPOLIS /TEST');
  { --- plateau --- }
  N := 0; J := 0; C := 0; V := 0; P := 0; E := 0;
  For K := 0 To 39 Do
    Case SqKind[K] Of
      SK_LOT : Inc(N);
      SK_RAIL : Inc(J);
      SK_UTIL : Inc(C);
      SK_CHANCE : Inc(V);
      SK_CHEST : Inc(P);
      SK_TAX : Inc(E);
    End;
  Verdict((N = 22) And (J = 4) And (C = 2) And (V = 3) And (P = 3) And (E = 2),
          'plateau : 22 terrains, 4 gares, 2 compagnies, 3 Hasard, 3 Coffre commun, 2 taxes');
  Bad_ := 0;
  For G := 1 To 10 Do
  Begin
    N := 0;
    For K := 0 To 39 Do
      If IsProp(K) And (SqGrp[K] = G) Then Inc(N);
    If N <> GrpSize[G] Then Inc(Bad_);
  End;
  Verdict(Bad_ = 0, 'groupes : tailles 2, 3, 3, 3, 3, 3, 3, 2 ; 4 gares ; 2 compagnies');
  Bad_ := 0; V := 0;
  For K := 0 To 39 Do
    If SqKind[K] = SK_LOT Then
    Begin
      If SqPrice[K] < V Then Inc(Bad_);
      V := SqPrice[K];
      For J := 1 To 5 Do
        If RentT[K * 6 + J] <= RentT[K * 6 + J - 1] Then Inc(Bad_);
    End;
  Verdict(Bad_ = 0, 'prix croissants du modeste au prestigieux, loyers croissants avec les batiments');
  Bad_ := 0;
  For K := 0 To 39 Do
    If (K Mod 10) <> 0 Then
    Begin
      TextArea(K, X1, Y1, X2, Y2);
      For J := 0 To PartCount(SqAbbr[K]) - 1 Do
        If SmWidth(Part(SqAbbr[K], J)) > X2 - X1 + 1 Then
        Begin
          Inc(Bad_);
          Log('    trop large : ' + Part(SqAbbr[K], J) + ' (' + IStr(SmWidth(Part(SqAbbr[K], J))) + ' > ' +
              IStr(X2 - X1 + 1) + ')');
        End;
      If (Side(K) = 1) Or (Side(K) = 3) Then
        If SmWidth(PriceText(K)) > X2 - X1 + 1 Then Inc(Bad_);
    End;
  Verdict(Bad_ = 0, 'noms abreges : chaque ligne tient dans sa case');
  Bad_ := 0;
  For K := 0 To 39 Do
    If Pos('MONO' + 'POL', UpStr(SqName[K])) > 0 Then Inc(Bad_);
  For K := 0 To 15 Do
    For J := 0 To 1 Do
      If (Pos('MONO' + 'POL', UpStr(CardText(J, K, 0) + CardText(J, K, 1))) > 0) Then Inc(Bad_);
  Verdict(Bad_ = 0, 'aucun nom d''une edition commerciale dans les cases et les cartes');
  { --- loyers --- }
  TSetup(3);
  Give(0, 1);
  Verdict(RentOf(1, 7) = RentT[6], 'loyer d''un terrain nu : ' + MStr(RentOf(1, 7)));
  Give(0, 3);
  Verdict(RentOf(1, 7) = 2 * RentT[6], 'groupe complet : loyer double (' + MStr(RentOf(1, 7)) + ')');
  Mort[3] := 1;
  Verdict(RentOf(1, 7) = 2 * RentT[6], 'loyer double meme si un autre terrain du groupe est hypotheque');
  Mort[3] := 0;
  Bld[1] := 3;
  Verdict(RentOf(1, 7) = RentT[6 + 3], 'loyer avec 3 maisons : ' + MStr(RentOf(1, 7)));
  Bld[1] := 5;
  Verdict(RentOf(1, 7) = RentT[6 + 5], 'loyer avec un hotel : ' + MStr(RentOf(1, 7)));
  Bld[1] := 0;
  Bad_ := 0;
  For K := 1 To 4 Do
  Begin
    Give(1, 5 + (K - 1) * 10);
    If RentOf(5, 7) <> RailRent[K] Then Inc(Bad_);
  End;
  Verdict(Bad_ = 0, 'gares : 25, 50, 100, 200 $');
  Give(2, 12);
  Verdict(RentOf(12, 9) = 36, 'une compagnie : 4 fois les des (9 -> 36 $)');
  Give(2, 28);
  Verdict(RentOf(12, 9) = 90, 'deux compagnies : 10 fois les des (9 -> 90 $)');
  { --- construction egale, banque --- }
  TSetup(3);
  Give(0, 6); Give(0, 8);
  Verdict(Not CanBuild(0, 6) And (BuildWhy(0, 6) = 2), 'pas de maison sans tout le groupe');
  Give(0, 9);
  PCash[0] := 5000;
  Verdict(CanBuild(0, 6), 'groupe complet : construction permise');
  DoBuild(0, 6);
  Verdict((Bld[6] = 1) And Not CanBuild(0, 6) And (BuildWhy(0, 6) = 5) And CanBuild(0, 8),
          'construction egale : pas de 2e maison avant les autres terrains');
  DoBuild(0, 8); DoBuild(0, 9);
  For K := 1 To 3 Do
  Begin
    DoBuild(0, 6); DoBuild(0, 8); DoBuild(0, 9);
  End;
  Verdict((Bld[6] = 4) And (Bld[8] = 4) And (Bld[9] = 4) And (HouseBank = 32 - 12), '12 maisons, banque 20');
  DoBuild(0, 6);
  Verdict((Bld[6] = 5) And (HotelBank = 11) And (HouseBank = 24), 'hotel : 4 maisons rendues a la banque');
  Verdict(Not CanSell(0, 8) And CanSell(0, 6), 'vente egale : d''abord le terrain le plus bati');
  Cash0 := PCash[0];
  DoSell(0, 6);
  Verdict((Bld[6] = 4) And (PCash[0] = Cash0 + HouseCost(6) Div 2) And (HotelBank = 12),
          'vente de l''hotel a moitie prix (' + MStr(HouseCost(6) Div 2) + ')');
  Verdict(Not CanMortgage(0, 6), 'pas d''hypotheque avec des batiments dans le groupe');
  Give(1, 16); Give(1, 18); Give(1, 19); PCash[1] := 5000;
  HouseBank := 0;
  Verdict(BuildWhy(1, 16) = 7, 'banque sans maison : construction impossible');
  HouseBank := 24;
  { --- hypotheques --- }
  TSetup(3);
  Give(0, 39);
  Cash0 := PCash[0];
  DoMortgage(0, 39);
  Verdict((Mort[39] = 1) And (PCash[0] = Cash0 + 200), 'hypotheque : moitie du prix (200 $)');
  Verdict(UnmortCost(39) = 220, 'lever l''hypotheque : 110 % (220 $)');
  PPos[1] := 39; Cur := 1; Cash0 := PCash[1];
  LandOn(1);
  Verdict(PCash[1] = Cash0, 'propriete hypothequee : pas de loyer');
  Cash0 := PCash[0];
  DoUnmort(0, 39);
  Verdict((Mort[39] = 0) And (PCash[0] = Cash0 - 220), 'hypotheque levee');
  Give(0, 37);
  PPos[1] := 39; Cash0 := PCash[1]; Cur := 1;
  LandOn(1);
  Verdict(PCash[1] = Cash0 - 2 * RentT[39 * 6], 'loyer double du groupe complet paye : ' + MStr(2 * RentT[39 * 6]));
  { --- prison --- }
  TSetup(3);
  Cur := 0;
  SendToJail(0);
  Verdict((PPos[0] = 10) And (PJail[0] = 1), 'aller en prison');
  Dice1 := 2; Dice2 := 5; ResolveRoll;
  Verdict((PJail[0] = 1) And (PJailT[0] = 1) And (PPos[0] = 10), 'prison : sans double, on reste');
  StartTurn; Dice1 := 3; Dice2 := 3; ResolveRoll;
  Verdict((PJail[0] = 0) And (PPos[0] = 16), 'prison : un double fait sortir et avancer');
  SimStep;
  SendToJail(0); PJailT[0] := 2; Cash0 := PCash[0];
  StartTurn; Dice1 := 1; Dice2 := 4; ResolveRoll;
  Verdict((PJail[0] = 0) And (PCash[0] = Cash0 - 50) And (PPos[0] = 15), 'troisieme essai manque : 50 $ et on avance');
  SimStep;
  SendToJail(0);
  PCardC[0] := 1; CfHeld := 1;
  UseJailCard(0);
  Verdict((PJail[0] = 0) And (PCardC[0] = 0) And (CfHeld = 0), 'carte de sortie de prison');
  TSetup(3);
  Cur := 0; PDbl[0] := 2;
  Dice1 := 4; Dice2 := 4; ResolveRoll;
  Verdict((PJail[0] = 1) And (PPos[0] = 10), 'troisieme double de suite : prison');
  TSetup(3);
  Cur := 0; PPos[0] := 28; PDisp[0] := 28; Cash0 := PCash[0];
  Dice1 := 1; Dice2 := 1; ResolveRoll;
  SimStep;
  Verdict((PJail[0] = 1) And (PPos[0] = 10) And (PCash[0] = Cash0), 'case Allez en prison : pas de 200 $');
  { --- cartes --- }
  Bad_ := 0;
  For D := 0 To 1 Do
    For K := 0 To 15 Do
    Begin
      TSetup(3);
      If D = 1 Then J := 2 Else J := 7;
      Cur := 0; PPos[0] := J; PDisp[0] := J;
      Give(0, 1); Give(0, 3); Bld[1] := 2; Bld[3] := 5; HouseBank := 30; HotelBank := 11;
      Cash0 := PCash[0];
      CardDeck := D; CardNo := K;
      E := CardEff(D, K); V := CardPar(D, K);
      ApplyCard(0);
      P := PPos[0];
      Case E Of
        E_GOTO :
          Begin
            Ok := P = V;
            If V < J Then Ok := Ok And (PCash[0] = Cash0 + 200) Else Ok := Ok And (PCash[0] = Cash0);
          End;
        E_NEARUTIL : Ok := SqKind[P] = SK_UTIL;
        E_NEARRAIL : Ok := SqKind[P] = SK_RAIL;
        E_CASH : Ok := PCash[0] = Cash0 + V;
        E_PAY : Ok := PCash[0] = Cash0 - V;
        E_JAILFREE : Ok := JailCards(0) = 1;
        E_BACK3 : Ok := P = (J + 37) Mod 40;
        E_JAIL : Ok := (PJail[0] = 1) And (P = 10);
        E_REPAIRS : Ok := PCash[0] = Cash0 - 2 * V - CardPar2(D, K);
        E_PAYEACH : Ok := PCash[0] = Cash0 - 2 * V;
        E_COLLECT : Ok := PCash[0] = Cash0 + 2 * V;
      Else
        Ok := False;
      End;
      If Not Ok Then
      Begin
        Inc(Bad_);
        Log('    carte ' + DeckName(D) + ' ' + IStr(K + 1) + ' : effet ' + IStr(E) + ' incorrect');
      End;
    End;
  Verdict(Bad_ = 0, 'les 32 cartes Hasard et Coffre commun ont leur effet');
  TSetup(3);
  Bad_ := 0;
  For K := 0 To 15 Do
    For J := K + 1 To 15 Do
      If (HzDeck[K] = HzDeck[J]) Or (CfDeck[K] = CfDeck[J]) Then Inc(Bad_);
  Verdict(Bad_ = 0, 'paquets melanges : 16 cartes differentes chacun');
  { --- encheres --- }
  TSetup(4);
  Auction(39);
  V := Owner[39];
  If V >= 0 Then
    Verdict((1500 - PCash[V] >= 10) And (1500 - PCash[V] <= 1500), 'encheres : ' + SqName[39] + ' vendue ' +
            MStr(1500 - PCash[V]) + ' a ' + PName[V])
  Else Verdict(False, 'encheres : personne n''a achete');
  { --- echanges --- }
  TSetup(3);
  Give(0, 11); Give(0, 13); Give(1, 14); Give(1, 1); Mort[1] := 1;
  TrA := 0; TrB := 1; TradeClear;
  TrGet[14] := 1; TrGet[1] := 1; TrCashA := 100;
  Verdict(TradeCheck = '', 'echange valable');
  Cash0 := PCash[0];
  TradeExecute;
  Verdict((Owner[14] = 0) And (Owner[1] = 0) And (PCash[0] = Cash0 - 100 - MortFee(1)) And (PCash[1] = 1600),
          'echange : proprietes, argent et 10 % sur l''hypotheque');
  Bld[11] := 1;
  TrA := 0; TrB := 1; TradeClear; TrGive[13] := 1;
  Verdict(TradeCheck <> '', 'pas d''echange d''un terrain dont le groupe est bati');
  { --- faillite --- }
  TSetup(3);
  Give(0, 39); Give(0, 37); Bld[39] := 5; Bld[37] := 4; HouseBank := 28; HotelBank := 11;
  Give(1, 5); PCash[1] := 100;
  PPos[1] := 39; PDisp[1] := 39; Cur := 1;
  LandOn(1);
  Verdict((PBroke[1] = 1) And (Owner[5] = 0) And (PCash[0] > 1500), 'faillite envers un joueur : ses biens vont au creancier');
  Verdict(Invariants(Why), 'invariants apres la faillite ' + Why);
  TSetup(3);
  Give(2, 1); PCash[2] := 20;
  PPos[2] := 38; PDisp[2] := 38; Cur := 2;
  LandOn(2);
  Verdict((PBroke[2] = 1) And (Owner[1] <> 2), 'faillite envers la banque : proprietes aux encheres');
  { --- enregistrement --- }
  TSetup(4);
  For K := 1 To 300 Do SimStep;
  If (Phase <> PH_START) And (Phase <> PH_END) Then
    While (Phase <> PH_START) And (Phase <> PH_END) And (Phase <> PH_OVER) Do SimStep;
  Sum := StateSum;
  Ok := SaveGame('C:\IMMOTEST.SAV');
  Verdict(Ok, 'enregistrement dans C:\IMMOTEST.SAV');
  If Ok Then
  Begin
    TSetup(2);
    Ok := LoadGame('C:\IMMOTEST.SAV');
    Verdict(Ok And (StateSum = Sum), 'relecture : la partie est identique');
  End;
  { --- parties completes --- }
  Wins := 0; Total := 0; Bad_ := 0;
  For K := 1 To 10 Do
  Begin
    Seed := 1000 + K * 7919;
    N := 2 + K Mod 5;
    R := AutoGame(N, 0, Why);
    If R >= 0 Then
    Begin
      Inc(Wins);
      Total := Total + R;
      Log('    partie ' + IStr(K) + ' : ' + IStr(N) + ' joueurs, ' + IStr(R + 1) + ' tours, gagnant ' + PName[Winner] +
          ' (' + MStr(NetWorth(Winner)) + ')');
    End
    Else
    Begin
      Inc(Bad_);
      Log('    partie ' + IStr(K) + ' : ' + IStr(N) + ' joueurs, code ' + IStr(R) + ' ' + Why + ' (tour ' + IStr(Rounds) + ')');
    End;
  End;
  Verdict(Bad_ = 0, 'parties automatiques completes : ' + IStr(Wins) + '/10 terminees par faillites');
  TSetup(3);
  Limit := 4; Rounds := 49; Cur := 2; Phase := PH_END;
  PCash[1] := 3000;
  SimStep;
  Verdict((Phase = PH_OVER) And (LimitHit <> 0) And (Rounds = 50) And (Winner = 1), 'limite de 50 tours : le plus riche gagne');
  TSetup(3);
  Limit := 1; GameMs := 30 * 60000; Cur := 0; Phase := PH_END;
  PCash[2] := 3000;
  SimStep;
  Verdict((Phase = PH_OVER) And (LimitHit <> 0) And (Winner = 2), 'limite de 30 minutes : le plus riche gagne');
  TLog := 1;
  Log('    une partie complete au journal :');
  Seed := 77;
  R := AutoGame(3, 0, Why);
  TLog := 0;
  Verdict(R >= 0, 'partie au journal terminee en ' + IStr(R + 1) + ' tours');
  { --- jeu en ligne : paquets de l'hote et des postes invites --- }
  NetOn := 1; NetHost := 1; NetMe := 0; NetHS := 0; NetH := 0;
  TSetup(4);
  For K := 1 To 150 Do SimStep;
  PNet[0] := 0; PNet[1] := 3; PNet[2] := -1; PNet[3] := 5; PLeft[2] := 1;
  PName[1] := 'Joueuse distante';
  NetEncState;
  Sum := NetSumT;
  N := NetOL;
  Move(NetOB, NetRB, NetOL);
  NetRL := NetOL;
  TSetup(2);
  PCash[0] := 9999; Owner[1] := 1; Bld[3] := 2;
  Ok := NetDecState;
  Verdict(Ok And (NetSumT = Sum) And (PName[1] = 'Joueuse distante') And (PNet[3] = 5) And (PLeft[2] = 1),
          'en ligne : etat code (' + IStr(N) + ' octets) puis applique, partie identique');
  TSetup(6);
  For K := 0 To 5 Do PName[K] := 'ABCDEFGHIJKLMNOP';
  NetEncState;
  Verdict(NetOL <= 1023, 'en ligne : etat a 6 joueurs en une trame (' + IStr(NetOL) + ' octets sur 1023)');
  Move(NetOB, NetRB, NetOL);
  NetRL := 20;
  Ok := Not NetDecState;
  NetRL := NetOL; NetRB[6] := 9;
  Verdict(Ok And Not NetDecState, 'en ligne : etat tronque ou invalide refuse');
  { echange }
  TSetup(3);
  TradeClear;
  TrA := 2; TrB := 1; TrCashA := 1234; TrCashB := 70000; TrCardA := 1; TrCardB := 0;
  TrGive[1] := 1; TrGive[39] := 1; TrGet[5] := 1; TrGet[24] := 1;
  NOInit('t'); NOTrade;
  Move(NetOB, NetRB, NetOL);
  TradeClear; TrA := 0; TrB := 0;
  NRInit(NetOL); NRTrade;
  Verdict((TrA = 2) And (TrB = 1) And (TrCashA = 1234) And (TrCashB = 70000) And (TrCardA = 1) And (TrCardB = 0) And
          (TrGive[1] = 1) And (TrGive[39] = 1) And (TrGet[5] = 1) And (TrGet[24] = 1) And (TrGive[3] = 0) And
          (TrGet[6] = 0) And Not NetRBad, 'en ligne : echange code puis decode');
  { operations d'un joueur distant chez l'hote }
  TSetup(3);
  PNet[0] := 0; PNet[1] := 3; PNet[2] := 4;
  Give(1, 1); Give(1, 3); Give(1, 5);
  Cur := 1; Phase := PH_END; PCash[1] := 2000;
  NOInit('m'); NOB(4); NOB(OP_BUILD); NOB(1); NOB(OP_BUILD); NOB(1); NOB(OP_BUILD); NOB(3); NOB(OP_BUILD); NOB(1);
  Move(NetOB, NetRB, NetOL); NetRL := NetOL;
  NetHostData(3, False);
  Verdict((Bld[1] = 2) And (Bld[3] = 1) And (PCash[1] = 2000 - 3 * 50),
          'en ligne : constructions recues reverifiees (construction egale)');
  NOInit('m'); NOB(1); NOB(OP_BUILD); NOB(3);
  Move(NetOB, NetRB, NetOL); NetRL := NetOL;
  NetHostData(4, False);
  Phase := PH_START; RollReq := 0;
  NOInit('a'); NOB(AC_ROLL);
  Move(NetOB, NetRB, NetOL); NetRL := NetOL;
  NetHostData(4, False);
  Ok := (RollReq = 0) And (Bld[3] = 1);
  NetHostData(3, False);
  Verdict(Ok And (RollReq = 1), 'en ligne : seul le joueur dont c''est le tour peut agir');
  NetWSeq := 7; NetWP := 1; NetGot := 0; NetAns := 0;
  NOInit('R'); NOB(6); NO32(1); NOB(0);
  Move(NetOB, NetRB, NetOL); NetRL := NetOL;
  NetHostData(3, True);
  Ok := NetGot = 0;
  NOInit('R'); NOB(7); NO32(1); NOB(1); NOB(OP_MORT); NOB(5);
  Move(NetOB, NetRB, NetOL); NetRL := NetOL;
  NetHostData(3, True);
  Verdict(Ok And (NetGot = 1) And (NetAns = 1) And (Mort[5] = 1) And (PCash[1] = 1850 + 100),
          'en ligne : reponse a une demande (avec hypotheque) acceptee, mauvais numero ignore');
  NetWSeq := 0;
  { poste invite : etat et journal recus de l'hote }
  TSetup(4);
  For K := 1 To 80 Do SimStep;
  PNet[0] := 0; PNet[1] := 3; PNet[2] := -1; PNet[3] := -1;
  NetEncState;
  Sum := NetSumT;
  Move(NetOB, NetRB, NetOL); NetRL := NetOL;
  TSetup(2);
  NetHost := 0; NetMe := 3; NetHS := 0; NetStarted := 0; NLog := 0;
  NetGuestData(0);
  Ok := (NetStarted = 1) And (NetSumT = Sum) And (LocalP = 1) And Not IsRemote(1) And IsRemote(0);
  NOInit('L'); NOStr('Ligne du journal de l''h'#147'te');
  Move(NetOB, NetRB, NetOL); NetRL := NetOL;
  NetGuestData(0);
  NetGuestData(2);
  Verdict(Ok And (NLog = 1) And (LogT[0] = 'Ligne du journal de l''h'#147'te'),
          'en ligne : poste invite, etat et journal de l''hote appliques');
  NetOn := 0; NetHost := 0; NetMe := 0; NetStarted := 0;
  For K := 0 To MaxP - 1 Do
  Begin
    PNet[K] := -1; PLeft[K] := 0;
  End;
  Log('IMMOPOLIS /TEST : ' + IStr(TOk) + ' bons, ' + IStr(TBad) + ' echecs.');
  S := ''; G := 0;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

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
  Msg := ''; LastMsg := '-'; PlayerNm := '';
  Client := 0; Frame := 0; Hps := 0;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Modal := 0; AutoAll := 0; AnimOn := 1; Fast := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; Speed := 1;
  MdmFn := 0; FontH := 0; GmId := -1; GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0;
  FnGmBest := 0; FnGmPlayer := 0; Reported := 1;
  Phase := PH_NONE; NP := 0; Cur := 0; Started := 0; Overdone := 0; OverMs := 0; TLog := 0; NLog := 0;
  SelCell := -1; HoverCell := -1; ShowCard := 0; BtnHot := -1; BtnT := 0; Blink := 0; RollT := -1;
  Dice1 := 5; Dice2 := 2; AnimD1 := 1; AnimD2 := 1; Limit := 0; Rounds := 0; GameMs := 0; Winner := -1;
  NeedDraw := 1; PanelDirty := 1; DlgHw := 0;
  For K := 0 To 39 Do
  Begin
    Owner[K] := -1; Bld[K] := 0; Mort[K] := 0;
  End;
  For K := 0 To MaxP - 1 Do
  Begin
    PBroke[K] := 1; PCash[K] := 0; PPos[K] := 0; PDisp[K] := 0; PName[K] := ''; PJail[K] := 0;
    PNet[K] := -1; PLeft[K] := 0; NetNm[K] := '';
  End;
  NetMod := 0; NetH := 0; NetOn := 0; NetHost := 0; NetMe := 0; NetHS := 0; NetIn := 0; NetStarted := 0;
  NetResSent := 0; NetSawStart := 0; NetStopped := 0; NetBusy := 0; NetLostMsg := 0; NetCfgN := 0; NetOpN := 0;
  NetSeq := 0; NetWSeq := 0; NetWP := 0; NetGot := 0; NetAns := 0; NetLastL := 0; NetLastMs := 0;
  NfLobby := 0; NfSend := 0; NfNext := 0; NfInfo := 0; NfResult := 0; NfClose := 0; NfPeer := 0; NfChat := 0;
  NfPoll := 0;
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
    InitPal;
    RunTests;
    Halt(0);
  End;
  GmLoad;
  NgDefaults;
  MakeSounds;
  MdmInit;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitPal;
  RenderBack;
  Dummy := WinRegisterClass(Hab, Z('IMMOPOLIS'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('IMMOPOLIS'), Z2('Immopolis'), 0, 0, 0,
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
  SetMarks;
  LastMs := NowMs; AccMs := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 30);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinPostMsg(Client, WM_STARTUP, 0, 0);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
